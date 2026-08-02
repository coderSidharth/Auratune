import 'package:auratune/src/models/song.dart';
import 'package:rxdart/rxdart.dart';

class SearchScreenBloc {
  late BehaviorSubject<List<Song>?> _filteredSongs$;

  BehaviorSubject<List<Song>?> get filteredSongs$ => _filteredSongs$;

  SearchScreenBloc() {
    _filteredSongs$ = BehaviorSubject<List<Song>?>.seeded([]);
  }

  void updateFilteredSongs(String filter, List<Song> songs) {
    final phrase = filter.replaceAll(" ", "").toLowerCase();
    List<Song> filteredSongs = [];
    if (phrase.isEmpty) {
      _filteredSongs$.add(filteredSongs);
      return;
    }
    for (Song song in songs) {
      final songName = song.title.replaceAll(" ", "").toLowerCase();
      final albumName = song.album.replaceAll(" ", "").toLowerCase();
      final artistNames =
          song.artist.replaceAll(" ", "").replaceAll(";", "").toLowerCase();
      final songString = songName + albumName + artistNames;

      if (songString.contains(phrase)) {
        filteredSongs.add(song);
      }
    }

    if (filteredSongs.isEmpty) {
      _filteredSongs$.add(null);
      return;
    }

    _filteredSongs$.add(filteredSongs);
  }

  void dispose() {
    _filteredSongs$.close();
  }
}
