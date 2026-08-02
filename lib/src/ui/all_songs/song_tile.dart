import 'package:flutter/material.dart';
import 'package:auratune/src/blocs/global.dart';
import 'package:auratune/src/common/music_icons.dart';
import 'package:auratune/src/models/song.dart';
import 'package:auratune/src/models/playerstate.dart';
import 'package:provider/provider.dart';

class SongTile extends StatelessWidget {
  final Song _song;
  late String _artists;
  late String _duration;

  SongTile({super.key, required Song song}) : _song = song;

  @override
  Widget build(BuildContext context) {
    final GlobalBloc globalBloc = Provider.of<GlobalBloc>(context);
    parseArtists();
    parseDuration();
    return StreamBuilder<MapEntry<PlayerState, Song>>(
        stream: globalBloc.musicPlayerBloc.playerState$,
        builder: (BuildContext context,
            AsyncSnapshot<MapEntry<PlayerState, Song>> snapshot) {
          if (!snapshot.hasData) {
            return Container();
          }

          final PlayerState state = snapshot.data!.key;
          final Song currentSong = snapshot.data!.value;
          final bool isSelectedSong = _song == currentSong;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: 110,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: isSelectedSong
                  ? const LinearGradient(
                      colors: [
                        Color(0xFF1A1A2E),
                        Color(0xFF0D0D1A),
                      ],
                    )
                  : null,
              border: isSelectedSong
                  ? const Border(
                      left: BorderSide(
                        color: Color(0xFF00D4FF),
                        width: 3,
                      ),
                    )
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Divider(
                    color: Colors.transparent,
                    height: 5,
                  ),
                  Row(
                    children: <Widget>[
                      Flexible(
                        flex: 2,
                        child: Container(
                          width: double.infinity,
                          alignment: Alignment.centerLeft,
                          child: AnimatedCrossFade(
                            duration: const Duration(milliseconds: 150),
                            firstChild: const PauseIcon(
                              color: Color(0xFF00D4FF),
                            ),
                            secondChild: const PlayIcon(
                              color: Color(0xFF4A4A6A),
                            ),
                            crossFadeState:
                                isSelectedSong && state == PlayerState.playing
                                    ? CrossFadeState.showFirst
                                    : CrossFadeState.showSecond,
                          ),
                        ),
                      ),
                      Flexible(
                        flex: 8,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: SizedBox(
                            width: double.infinity,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  _song.title,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const Divider(
                                  height: 10,
                                  color: Colors.transparent,
                                ),
                                Text(
                                  _artists.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Color(0xFF8B8BA3),
                                    letterSpacing: 1,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Flexible(
                        flex: 2,
                        child: Container(
                          width: double.infinity,
                          alignment: Alignment.centerRight,
                          child: Text(
                            _duration,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF8B8BA3),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                  isSelectedSong
                      ? Row(
                          children: <Widget>[
                            const Flexible(
                              flex: 2,
                              child: SizedBox(width: double.infinity),
                            ),
                            Flexible(
                              flex: 14,
                              child: StreamBuilder<Duration>(
                                stream: globalBloc.musicPlayerBloc.position$,
                                builder: (BuildContext context,
                                    AsyncSnapshot<Duration> snapshot) {
                                  if (!snapshot.hasData) {
                                    return Slider(
                                      value: 0,
                                      onChanged: (double value) => null,
                                      activeColor: Colors.transparent,
                                      inactiveColor: Colors.transparent,
                                    );
                                  }
                                  final Duration currentDuration =
                                      snapshot.data!;
                                  final int milliseconds =
                                      currentDuration.inMilliseconds;
                                  final int songDurationInMilliseconds =
                                      currentSong.duration;
                                  return Slider(
                                    min: 0,
                                    max: songDurationInMilliseconds.toDouble(),
                                    value: songDurationInMilliseconds >
                                            milliseconds
                                        ? milliseconds.toDouble()
                                        : songDurationInMilliseconds
                                            .toDouble(),
                                    onChangeStart: (double value) => globalBloc
                                        .musicPlayerBloc
                                        .invertSeekingState(),
                                    onChanged: (double value) {
                                      final Duration duration = Duration(
                                        milliseconds: value.toInt(),
                                      );
                                      globalBloc.musicPlayerBloc
                                          .updatePosition(duration);
                                    },
                                    onChangeEnd: (double value) {
                                      globalBloc.musicPlayerBloc
                                          .invertSeekingState();
                                      globalBloc.musicPlayerBloc
                                          .audioSeek(value / 1000);
                                    },
                                    activeColor: const Color(0xFF00D4FF),
                                    inactiveColor: const Color(0xFF2A2A4A),
                                  );
                                },
                              ),
                            ),
                          ],
                        )
                      : Container(),
                ],
              ),
            ),
          );
        });
  }

  void parseDuration() {
    final double temp = _song.duration / 1000;
    final int minutes = (temp / 60).floor();
    final int seconds = (((temp / 60) - minutes) * 60).round();
    if (seconds.toString().length != 1) {
      _duration = "$minutes:$seconds";
    } else {
      _duration = "$minutes:0$seconds";
    }
  }

  void parseArtists() {
    _artists = _song.artist.split(";").reduce((String a, String b) {
      return "$a & $b";
    });
  }
}
