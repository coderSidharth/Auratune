import 'package:flutter/material.dart';
import 'package:auratune/src/blocs/global.dart';
import 'package:auratune/src/common/empty_screen.dart';
import 'package:auratune/src/models/song.dart';
import 'package:auratune/src/models/playerstate.dart';
import 'package:auratune/src/ui/all_songs/song_tile.dart';
import 'package:provider/provider.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalBloc globalBloc = Provider.of<GlobalBloc>(context);
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: StreamBuilder<List<Song>>(
        stream: globalBloc.musicPlayerBloc.favorites$,
        builder: (BuildContext context, AsyncSnapshot<List<Song>> snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00D4FF)),
              ),
            );
          }
          final List<Song> songs = snapshot.data!;
          if (songs.isEmpty) {
            return const EmptyScreen(
              text: "You do not have any songs as your favorites.",
            );
          }
          return ListView.builder(
            key: const PageStorageKey<String>("Favorites"),
            padding: const EdgeInsets.only(bottom: 150.0),
            physics: const BouncingScrollPhysics(),
            itemCount: songs.length,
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
                  final bool isSelectedSong = currentSong == songs[index];
                  return GestureDetector(
                    onTap: () {
                      globalBloc.musicPlayerBloc.updatePlaylist(songs);
                      switch (state) {
                        case PlayerState.playing:
                          if (isSelectedSong) {
                            globalBloc.musicPlayerBloc
                                .pauseMusic(currentSong);
                          } else {
                            globalBloc.musicPlayerBloc.stopMusic();
                            globalBloc.musicPlayerBloc.playMusic(
                              songs[index],
                            );
                          }
                          break;
                        case PlayerState.paused:
                          if (isSelectedSong) {
                            globalBloc.musicPlayerBloc
                                .playMusic(songs[index]);
                          } else {
                            globalBloc.musicPlayerBloc.stopMusic();
                            globalBloc.musicPlayerBloc.playMusic(
                              songs[index],
                            );
                          }
                          break;
                        case PlayerState.stopped:
                          globalBloc.musicPlayerBloc.playMusic(songs[index]);
                          break;
                      }
                    },
                    child: SongTile(
                      song: songs[index],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
