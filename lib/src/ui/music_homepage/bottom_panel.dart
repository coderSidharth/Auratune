import 'package:flutter/material.dart';
import 'package:auratune/src/blocs/global.dart';
import 'package:auratune/src/common/music_icons.dart';
import 'package:auratune/src/models/song.dart';
import 'package:auratune/src/models/playerstate.dart';
import 'package:provider/provider.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';

class BottomPanel extends StatelessWidget {
  final PanelController _controller;

  const BottomPanel({super.key, required PanelController controller})
      : _controller = controller;

  @override
  Widget build(BuildContext context) {
    final GlobalBloc globalBloc = Provider.of<GlobalBloc>(context);
    return Container(
      height: double.infinity,
      width: double.infinity,
      alignment: Alignment.bottomCenter,
      child: StreamBuilder<MapEntry<PlayerState, Song>>(
        stream: globalBloc.musicPlayerBloc.playerState$,
        builder: (BuildContext context,
            AsyncSnapshot<MapEntry<PlayerState, Song>> snapshot) {
          if (!snapshot.hasData) {
            return Container();
          }

          final PlayerState state = snapshot.data!.key;
          final Song currentSong = snapshot.data!.value;
          final String artists = getArtists(currentSong);

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Flexible(
                      flex: 2,
                      child: GestureDetector(
                        onTap: () {
                          if (currentSong.uri == null) {
                            return;
                          }
                          if (PlayerState.paused == state) {
                            globalBloc.musicPlayerBloc.playMusic(currentSong);
                          } else {
                            globalBloc.musicPlayerBloc.pauseMusic(currentSong);
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          alignment: Alignment.centerLeft,
                          child: state == PlayerState.playing
                              ? const PauseIcon(color: Colors.white)
                              : const PlayIcon(color: Colors.white),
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
                                currentSong.title,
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
                                artists.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white.withOpacity(0.8),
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
                      flex: 1,
                      child: Container(
                        width: double.infinity,
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () => _controller.open(),
                          child: const ShowIcon(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: <Widget>[
                    const Flexible(
                      flex: 2,
                      child: SizedBox(width: double.infinity),
                    ),
                    Flexible(
                      flex: 12,
                      child: StreamBuilder<Duration>(
                          stream: globalBloc.musicPlayerBloc.position$,
                          builder: (BuildContext context,
                              AsyncSnapshot<Duration> snapshot) {
                            if (state == PlayerState.stopped ||
                                !snapshot.hasData) {
                              return Slider(
                                value: 0,
                                onChanged: (double value) => null,
                                activeColor: Colors.transparent,
                                inactiveColor: Colors.transparent,
                              );
                            }
                            final Duration currentDuration = snapshot.data!;
                            final int milliseconds =
                                currentDuration.inMilliseconds;
                            final int songDurationInMilliseconds =
                                currentSong.duration;
                            return Slider(
                              min: 0,
                              max: songDurationInMilliseconds.toDouble(),
                              value: songDurationInMilliseconds > milliseconds
                                  ? milliseconds.toDouble()
                                  : songDurationInMilliseconds.toDouble(),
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
                              activeColor: Colors.white,
                              inactiveColor: Colors.white.withOpacity(0.4),
                            );
                          }),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String getArtists(Song song) {
    return song.artist.split(";").reduce((String a, String b) {
      return "$a & $b";
    });
  }
}
