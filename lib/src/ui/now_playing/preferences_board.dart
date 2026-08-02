import 'package:flutter/material.dart';
import 'package:auratune/src/blocs/global.dart';
import 'package:auratune/src/models/song.dart';
import 'package:auratune/src/models/playback.dart';
import 'package:auratune/src/models/playerstate.dart';
import 'package:provider/provider.dart';
import 'package:rxdart/rxdart.dart';

class PreferencesBoard extends StatelessWidget {
  const PreferencesBoard({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalBloc globalBloc = Provider.of<GlobalBloc>(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        StreamBuilder<MapEntry<MapEntry<PlayerState, Song>, List<Song>>>(
          stream: Rx.combineLatest2(
            globalBloc.musicPlayerBloc.playerState$,
            globalBloc.musicPlayerBloc.favorites$,
            (a, b) => MapEntry(a, b),
          ),
          builder: (BuildContext context,
              AsyncSnapshot<MapEntry<MapEntry<PlayerState, Song>, List<Song>>>
                  snapshot) {
            if (!snapshot.hasData) {
              return const Icon(
                Icons.favorite,
                size: 35,
                color: Color(0xFF4A4A6A),
              );
            }
            final PlayerState state = snapshot.data!.key.key;
            if (state == PlayerState.stopped) {
              return const Icon(
                Icons.favorite,
                size: 35,
                color: Color(0xFF4A4A6A),
              );
            }
            final Song currentSong = snapshot.data!.key.value;
            final List<Song> favorites = snapshot.data!.value;
            final bool isFavorited = favorites.contains(currentSong);
            return IconButton(
              onPressed: () {
                if (isFavorited) {
                  globalBloc.musicPlayerBloc.removeFromFavorites(currentSong);
                } else {
                  globalBloc.musicPlayerBloc.addToFavorites(currentSong);
                }
              },
              icon: Icon(
                Icons.favorite,
                size: 35,
                color: !isFavorited
                    ? const Color(0xFF4A4A6A)
                    : const Color(0xFF00D4FF),
              ),
            );
          },
        ),
        StreamBuilder<List<Playback>>(
          stream: globalBloc.musicPlayerBloc.playback$,
          builder:
              (BuildContext context, AsyncSnapshot<List<Playback>> snapshot) {
            if (!snapshot.hasData) {
              return const Icon(
                Icons.loop,
                size: 35,
                color: Color(0xFF4A4A6A),
              );
            }
            final List<Playback> playbackList = snapshot.data!;
            final bool isSelected =
                playbackList.contains(Playback.repeatSong);
            return IconButton(
              onPressed: () {
                if (!isSelected) {
                  globalBloc.musicPlayerBloc
                      .updatePlayback(Playback.repeatSong);
                } else {
                  globalBloc.musicPlayerBloc
                      .removePlayback(Playback.repeatSong);
                }
              },
              icon: Icon(
                Icons.loop,
                size: 35,
                color: !isSelected
                    ? const Color(0xFF4A4A6A)
                    : const Color(0xFF00D4FF),
              ),
            );
          },
        ),
        StreamBuilder<List<Playback>>(
          stream: globalBloc.musicPlayerBloc.playback$,
          builder:
              (BuildContext context, AsyncSnapshot<List<Playback>> snapshot) {
            if (!snapshot.hasData) {
              return const Icon(
                Icons.shuffle,
                size: 35,
                color: Color(0xFF4A4A6A),
              );
            }
            final List<Playback> playbackList = snapshot.data!;
            final bool isSelected = playbackList.contains(Playback.shuffle);
            return IconButton(
              onPressed: () {
                if (!isSelected) {
                  globalBloc.musicPlayerBloc.updatePlayback(Playback.shuffle);
                } else {
                  globalBloc.musicPlayerBloc.removePlayback(Playback.shuffle);
                }
              },
              icon: Icon(
                Icons.shuffle,
                size: 35,
                color: !isSelected
                    ? const Color(0xFF4A4A6A)
                    : const Color(0xFF00D4FF),
              ),
            );
          },
        ),
      ],
    );
  }
}
