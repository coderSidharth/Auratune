import 'package:on_audio_query/on_audio_query.dart';
import 'package:audioplayers/audioplayers.dart' hide PlayerState;
import 'package:auratune/src/models/song.dart';
import 'package:auratune/src/models/album.dart';
import 'package:auratune/src/models/playback.dart';
import 'package:auratune/src/models/playerstate.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';

class MusicPlayerBloc {
  late BehaviorSubject<List<Song>> _songs$;
  late BehaviorSubject<List<Album>> _albums$;
  late BehaviorSubject<MapEntry<PlayerState, Song>> _playerState$;
  late BehaviorSubject<MapEntry<List<Song>, List<Song>>>
      _playlist$; //key is normal, value is shuffle
  late BehaviorSubject<Duration> _position$;
  late BehaviorSubject<List<Playback>> _playback$;
  late BehaviorSubject<List<Song>> _favorites$;
  late BehaviorSubject<bool> _isAudioSeeking$;
  late AudioPlayer _audioPlayer;
  late OnAudioQuery _audioQuery;
  late Song _defaultSong;

  StreamSubscription? _positionSubscription;
  StreamSubscription? _completionSubscription;

  BehaviorSubject<List<Song>> get songs$ => _songs$;
  BehaviorSubject<List<Album>> get albums$ => _albums$;
  BehaviorSubject<MapEntry<PlayerState, Song>> get playerState$ =>
      _playerState$;
  BehaviorSubject<Duration> get position$ => _position$;
  BehaviorSubject<List<Playback>> get playback$ => _playback$;
  BehaviorSubject<List<Song>> get favorites$ => _favorites$;

  MusicPlayerBloc() {
    _initDefaultSong();
    _initStreams();
    _initObservers();
    _initAudioPlayer();
  }

  Future<void> fetchSongs() async {
    List<SongModel> deviceSongs = await _audioQuery.querySongs(
      sortType: SongSortType.TITLE,
      orderType: OrderType.ASC_OR_SMALLER,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );

    List<Song> songs = deviceSongs.map((s) {
      return Song(
        id: s.id,
        artist: s.artist ?? 'Unknown',
        title: s.title,
        album: s.album ?? 'Unknown',
        albumId: s.albumId ?? 0,
        duration: s.duration ?? 0,
        uri: s.uri,
        albumArt: null, // on_audio_query uses QueryArtworkWidget instead of file paths
      );
    }).toList();

    _songs$.add(songs);
  }

  void playMusic(Song song) async {
    if (song.uri == null) return;
    await _audioPlayer.stop();
    await _audioPlayer.play(DeviceFileSource(song.uri!));
    updatePlayerState(PlayerState.playing, song);
  }

  void pauseMusic(Song song) {
    _audioPlayer.pause();
    updatePlayerState(PlayerState.paused, song);
  }

  void stopMusic() {
    _audioPlayer.stop();
  }

  void updatePlayerState(PlayerState state, Song song) {
    _playerState$.add(MapEntry(state, song));
  }

  void updatePosition(Duration duration) {
    _position$.add(duration);
  }

  void updatePlaylist(List<Song> normalPlaylist) {
    List<Song> shufflePlaylist = []..addAll(normalPlaylist);
    shufflePlaylist.shuffle();
    _playlist$.add(MapEntry(normalPlaylist, shufflePlaylist));
  }

  void _updateAlbums(List<Song> songs) {
    Map<int, Album> albumsMap = {};
    for (Song song in songs) {
      if (albumsMap[song.albumId] == null) {
        albumsMap[song.albumId] = Album.fromSong(song);
      }
    }
    final List<Album> albums = albumsMap.values.toList();
    _albums$.add(albums);
  }

  void playNextSong() {
    if (_playerState$.value.key == PlayerState.stopped) {
      return;
    }
    final Song currentSong = _playerState$.value.value;
    final bool isShuffle = _playback$.value.contains(Playback.shuffle);
    final List<Song> playlist =
        isShuffle ? _playlist$.value.value : _playlist$.value.key;
    int index = playlist.indexOf(currentSong);
    if (index == playlist.length - 1) {
      index = 0;
    } else {
      index++;
    }
    stopMusic();
    playMusic(playlist[index]);
  }

  void playPreviousSong() {
    if (_playerState$.value.key == PlayerState.stopped) {
      return;
    }
    final Song currentSong = _playerState$.value.value;
    final bool isShuffle = _playback$.value.contains(Playback.shuffle);
    final List<Song> playlist =
        isShuffle ? _playlist$.value.value : _playlist$.value.key;
    int index = playlist.indexOf(currentSong);
    if (index == 0) {
      index = playlist.length - 1;
    } else {
      index--;
    }
    stopMusic();
    playMusic(playlist[index]);
  }

  void _playSameSong() {
    final Song currentSong = _playerState$.value.value;
    stopMusic();
    playMusic(currentSong);
  }

  void _onSongComplete() {
    final List<Playback> playback = _playback$.value;
    if (playback.contains(Playback.repeatSong)) {
      _playSameSong();
      return;
    }
    playNextSong();
  }

  void audioSeek(double seconds) {
    _audioPlayer.seek(Duration(milliseconds: (seconds * 1000).toInt()));
  }

  void addToFavorites(Song song) async {
    List<Song> favorites = _favorites$.value;
    favorites.add(song);
    _favorites$.add(favorites);
    await saveFavorites();
  }

  void removeFromFavorites(Song song) async {
    List<Song> favorites = _favorites$.value;
    favorites.remove(song);
    _favorites$.add(favorites);
    await saveFavorites();
  }

  void invertSeekingState() {
    final value = _isAudioSeeking$.value;
    _isAudioSeeking$.add(!value);
  }

  void updatePlayback(Playback playback) {
    List<Playback> value = _playback$.value;
    if (playback == Playback.shuffle) {
      final List<Song> normalPlaylist = _playlist$.value.key;
      updatePlaylist(normalPlaylist);
    }
    value.add(playback);
    _playback$.add(value);
  }

  void removePlayback(Playback playback) {
    List<Playback> value = _playback$.value;
    value.remove(playback);
    _playback$.add(value);
  }

  Future<void> saveFavorites() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<Song> favorites = _favorites$.value;
    List<String> encodedStrings = [];
    for (Song song in favorites) {
      encodedStrings.add(_encodeSongToJson(song));
    }
    prefs.setStringList("favorites", encodedStrings);
  }

  void retrieveFavorites() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<Song> fetchedSongs = _songs$.value;
    List<String> savedStrings = prefs.getStringList("favorites") ?? [];
    List<Song> favorites = [];
    for (String data in savedStrings) {
      final Song song = _decodeSongFromJson(data);
      for (var fetchedSong in fetchedSongs) {
        if (song.id == fetchedSong.id) {
          favorites.add(fetchedSong);
        }
      }
    }
    _favorites$.add(favorites);
  }

  String _encodeSongToJson(Song song) {
    final songMap = song.toMap();
    final data = json.encode(songMap);
    return data;
  }

  Song _decodeSongFromJson(String encodedSong) {
    final songMap = json.decode(encodedSong);
    final Song song = Song.fromMap(Map<String, dynamic>.from(songMap));
    return song;
  }

  void _initDefaultSong() {
    _defaultSong = Song(
      id: 0,
      artist: " ",
      title: " ",
      album: " ",
      albumId: 0,
      duration: 0,
      uri: null,
      albumArt: null,
    );
  }

  void _initObservers() {
    _songs$.listen(
      (List<Song> songs) {
        _updateAlbums(songs);
      },
    );
  }

  void _initStreams() {
    _isAudioSeeking$ = BehaviorSubject<bool>.seeded(false);
    _songs$ = BehaviorSubject<List<Song>>();
    _albums$ = BehaviorSubject<List<Album>>();
    _position$ = BehaviorSubject<Duration>();
    _playlist$ = BehaviorSubject<MapEntry<List<Song>, List<Song>>>();
    _playback$ = BehaviorSubject<List<Playback>>.seeded([]);
    _favorites$ = BehaviorSubject<List<Song>>.seeded([]);
    _playerState$ = BehaviorSubject<MapEntry<PlayerState, Song>>.seeded(
      MapEntry(
        PlayerState.stopped,
        _defaultSong,
      ),
    );
  }

  void _initAudioPlayer() {
    _audioPlayer = AudioPlayer();
    _audioQuery = OnAudioQuery();

    _positionSubscription = _audioPlayer.onPositionChanged.listen(
      (Duration duration) {
        final bool isAudioSeeking = _isAudioSeeking$.value;
        if (!isAudioSeeking) {
          updatePosition(duration);
        }
      },
    );

    _completionSubscription = _audioPlayer.onPlayerComplete.listen(
      (_) {
        _onSongComplete();
      },
    );
  }

  void dispose() {
    stopMusic();
    _positionSubscription?.cancel();
    _completionSubscription?.cancel();
    _audioPlayer.dispose();
    _isAudioSeeking$.close();
    _songs$.close();
    _albums$.close();
    _playerState$.close();
    _playlist$.close();
    _position$.close();
    _playback$.close();
    _favorites$.close();
  }
}
