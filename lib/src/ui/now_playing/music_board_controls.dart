import 'package:flutter/material.dart';
import 'package:auratune/src/blocs/global.dart';
import 'package:auratune/src/models/song.dart';
import 'package:auratune/src/models/playerstate.dart';
import 'package:provider/provider.dart';

class MusicBoardControls extends StatelessWidget {
  const MusicBoardControls({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalBloc globalBloc = Provider.of<GlobalBloc>(context);
    return SizedBox(
      height: 100,
      width: double.infinity,
      child: Stack(
        children: <Widget>[
          Align(
            alignment: Alignment.center,
            child: Container(
              width: 245,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                color: const Color(0xFF1A1A2E),
                border: Border.all(
                  color: const Color(0xFF2A2A4A),
                  width: 1,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF00D4FF).withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(left: 16.0),
                    child: GestureDetector(
                      onTap: () =>
                          globalBloc.musicPlayerBloc.playPreviousSong(),
                      child: const Icon(
                        Icons.fast_rewind,
                        color: Color(0xFF00D4FF),
                        size: 40,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: GestureDetector(
                      onTap: () => globalBloc.musicPlayerBloc.playNextSong(),
                      child: const Icon(
                        Icons.fast_forward,
                        color: Color(0xFF00D4FF),
                        size: 40,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: StreamBuilder<MapEntry<PlayerState, Song>>(
                stream: globalBloc.musicPlayerBloc.playerState$,
                builder: (BuildContext context,
                    AsyncSnapshot<MapEntry<PlayerState, Song>> snapshot) {
                  if (!snapshot.hasData) {
                    return Container();
                  }
                  final PlayerState state = snapshot.data!.key;
                  final Song currentSong = snapshot.data!.value;
                  return GestureDetector(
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
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF00D4FF),
                            Color(0xFF9B59FF),
                          ],
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: const Color(0xFF00D4FF).withOpacity(0.3),
                            blurRadius: 25,
                            offset: const Offset(0, 4),
                          ),
                          BoxShadow(
                            color: const Color(0xFF9B59FF).withOpacity(0.2),
                            blurRadius: 25,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: AnimatedCrossFade(
                          duration: const Duration(milliseconds: 200),
                          crossFadeState: state == PlayerState.playing
                              ? CrossFadeState.showFirst
                              : CrossFadeState.showSecond,
                          firstChild: const Icon(
                            Icons.pause,
                            size: 50,
                            color: Colors.white,
                          ),
                          secondChild: const Icon(
                            Icons.play_arrow,
                            size: 50,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
          ),
        ],
      ),
    );
  }
}
