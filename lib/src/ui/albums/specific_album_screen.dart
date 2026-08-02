import 'package:flutter/material.dart';
import 'package:auratune/src/blocs/global.dart';
import 'package:auratune/src/models/song.dart';
import 'package:auratune/src/models/album.dart';
import 'package:auratune/src/models/playerstate.dart';
import 'package:auratune/src/ui/all_songs/song_tile.dart';
import 'package:provider/provider.dart';

class SpecificAlbumScreen extends StatelessWidget {
  const SpecificAlbumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Album album = Provider.of<Album>(context);
    final GlobalBloc globalBloc = Provider.of<GlobalBloc>(context);

    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFF0D0D1A),
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back,
              color: Colors.white,
              size: 35,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            album.name,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(2),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Container(
                width: double.infinity,
                height: 2,
                color: const Color(0xFF2A2A4A),
              ),
            ),
          ),
          elevation: 0.0,
          backgroundColor: Colors.transparent,
        ),
        body: StreamBuilder<List<Song>>(
          stream: globalBloc.musicPlayerBloc.songs$,
          builder: (BuildContext context, AsyncSnapshot<List<Song>> snapshot) {
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor:
                      AlwaysStoppedAnimation<Color>(Color(0xFF00D4FF)),
                ),
              );
            }
            final List<Song> allSongs = snapshot.data!;
            List<Song> albumSongs = [];
            for (var song in allSongs) {
              if (song.albumId == album.id) {
                albumSongs.add(song);
              }
            }

            return ListView.builder(
              key: UniqueKey(),
              padding: const EdgeInsets.only(bottom: 16.0),
              physics: const BouncingScrollPhysics(),
              itemCount: albumSongs.length,
              itemExtent: 110,
              itemBuilder: (BuildContext context, int index) {
                return StreamBuilder<MapEntry<PlayerState, Song>>(
                  stream: globalBloc.musicPlayerBloc.playerState$,
                  builder: (BuildContext context,
                      AsyncSnapshot<MapEntry<PlayerState, Song>> snapshot) {
                    if (!snapshot.hasData) {
                      return Container();
                    }
                    final PlayerState state = snapshot.data!.key;
                    final Song currentSong = snapshot.data!.value;
                    final bool isSelectedSong =
                        currentSong == albumSongs[index];
                    return GestureDetector(
                      onTap: () {
                        globalBloc.musicPlayerBloc.updatePlaylist(albumSongs);
                        switch (state) {
                          case PlayerState.playing:
                            if (isSelectedSong) {
                              globalBloc.musicPlayerBloc
                                  .pauseMusic(currentSong);
                            } else {
                              globalBloc.musicPlayerBloc.stopMusic();
                              globalBloc.musicPlayerBloc.playMusic(
                                albumSongs[index],
                              );
                            }
                            break;
                          case PlayerState.paused:
                            if (isSelectedSong) {
                              globalBloc.musicPlayerBloc
                                  .playMusic(albumSongs[index]);
                            } else {
                              globalBloc.musicPlayerBloc.stopMusic();
                              globalBloc.musicPlayerBloc.playMusic(
                                albumSongs[index],
                              );
                            }
                            break;
                          case PlayerState.stopped:
                            globalBloc.musicPlayerBloc
                                .playMusic(albumSongs[index]);
                            break;
                        }
                      },
                      child: SongTile(
                        song: albumSongs[index],
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
