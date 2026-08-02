import 'package:flutter/material.dart';
import 'package:auratune/src/blocs/global.dart';
import 'package:auratune/src/models/song.dart';
import 'package:auratune/src/models/playerstate.dart';
import 'package:provider/provider.dart';
import 'package:rxdart/rxdart.dart';

class NowPlayingSlider extends StatelessWidget {
  const NowPlayingSlider({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalBloc globalBloc = Provider.of<GlobalBloc>(context);

    return StreamBuilder<MapEntry<Duration, MapEntry<PlayerState, Song>>>(
      stream: Rx.combineLatest2(globalBloc.musicPlayerBloc.position$,
          globalBloc.musicPlayerBloc.playerState$, (a, b) => MapEntry(a, b)),
      builder: (BuildContext context,
          AsyncSnapshot<MapEntry<Duration, MapEntry<PlayerState, Song>>>
              snapshot) {
        if (!snapshot.hasData) {
          return Slider(
            value: 0,
            onChanged: (double value) => null,
            activeColor: const Color(0xFF00D4FF),
            inactiveColor: const Color(0xFF2A2A4A),
          );
        }
        if (snapshot.data!.value.key == PlayerState.stopped) {
          return Slider(
            value: 0,
            onChanged: (double value) => null,
            activeColor: const Color(0xFF00D4FF),
            inactiveColor: const Color(0xFF2A2A4A),
          );
        }
        final Duration currentDuration = snapshot.data!.key;
        final Song currentSong = snapshot.data!.value.value;
        final int milliseconds = currentDuration.inMilliseconds;
        final int songDurationInMilliseconds = currentSong.duration;
        return Slider(
          min: 0,
          max: songDurationInMilliseconds.toDouble(),
          value: songDurationInMilliseconds > milliseconds
              ? milliseconds.toDouble()
              : songDurationInMilliseconds.toDouble(),
          onChangeStart: (double value) =>
              globalBloc.musicPlayerBloc.invertSeekingState(),
          onChanged: (double value) {
            final Duration duration = Duration(
              milliseconds: value.toInt(),
            );
            globalBloc.musicPlayerBloc.updatePosition(duration);
          },
          onChangeEnd: (double value) {
            globalBloc.musicPlayerBloc.invertSeekingState();
            globalBloc.musicPlayerBloc.audioSeek(value / 1000);
          },
          activeColor: const Color(0xFF00D4FF),
          inactiveColor: const Color(0xFF2A2A4A),
        );
      },
    );
  }
}
