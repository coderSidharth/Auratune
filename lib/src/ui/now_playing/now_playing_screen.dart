import 'package:flutter/material.dart';
import 'package:auratune/src/blocs/global.dart';
import 'package:auratune/src/common/music_icons.dart';
import 'package:auratune/src/models/song.dart';
import 'package:auratune/src/models/playerstate.dart';
import 'package:auratune/src/ui/now_playing/empty_album_art.dart';
import 'package:auratune/src/ui/now_playing/music_board_controls.dart';
import 'package:auratune/src/ui/now_playing/now_playing_slider.dart';
import 'package:auratune/src/ui/now_playing/preferences_board.dart';
import 'package:provider/provider.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';

class NowPlayingScreen extends StatelessWidget {
  final PanelController _controller;

  const NowPlayingScreen({super.key, required PanelController controller})
      : _controller = controller;

  @override
  Widget build(BuildContext context) {
    final GlobalBloc globalBloc = Provider.of<GlobalBloc>(context);
    const double radius = 25.0;
    final double screenHeight = MediaQuery.of(context).size.height;
    final double albumArtSize = screenHeight / 2.1;
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: double.infinity,
            height: albumArtSize + 50,
            child: Stack(
              children: <Widget>[
                StreamBuilder<MapEntry<PlayerState, Song>>(
                  stream: globalBloc.musicPlayerBloc.playerState$,
                  builder: (BuildContext context,
                      AsyncSnapshot<MapEntry<PlayerState, Song>> snapshot) {
                    // on_audio_query doesn't provide albumArt as file path,
                    // so we always use EmptyAlbumArtContainer with a gradient
                    return EmptyAlbumArtContainer(
                      radius: radius,
                      albumArtSize: albumArtSize,
                      iconSize: albumArtSize / 2,
                    );
                  },
                ),
                const Align(
                  alignment: Alignment.bottomCenter,
                  child: MusicBoardControls(),
                ),
              ],
            ),
          ),
          Divider(
            color: Colors.transparent,
            height: screenHeight / 15,
          ),
          const PreferencesBoard(),
          Divider(
            color: Colors.transparent,
            height: screenHeight / 15,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Flexible(
                  flex: 12,
                  child: StreamBuilder<MapEntry<PlayerState, Song>>(
                    stream: globalBloc.musicPlayerBloc.playerState$,
                    builder: (BuildContext context,
                        AsyncSnapshot<MapEntry<PlayerState, Song>> snapshot) {
                      if (!snapshot.hasData) {
                        return Container();
                      }
                      if (snapshot.data!.key == PlayerState.stopped) {
                        return Container();
                      }
                      final Song currentSong = snapshot.data!.value;

                      final String artists = currentSong.artist
                          .split(";")
                          .reduce((String a, String b) {
                        return "$a & $b";
                      });
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            "${currentSong.album.toUpperCase()} • ${artists.toUpperCase()}",
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF8B8BA3),
                              letterSpacing: 1,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Divider(
                            height: 5,
                            color: Colors.transparent,
                          ),
                          Text(
                            currentSong.title,
                            style: const TextStyle(
                              fontSize: 30,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Flexible(
                  flex: 2,
                  child: GestureDetector(
                    onTap: () => _controller.close(),
                    child: const HideIcon(
                      color: Color(0xFF00D4FF),
                    ),
                  ),
                )
              ],
            ),
          ),
          Divider(
            color: Colors.transparent,
            height: screenHeight / 22,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: StreamBuilder<MapEntry<PlayerState, Song>>(
                        stream: globalBloc.musicPlayerBloc.playerState$,
                        builder: (BuildContext context,
                            AsyncSnapshot<MapEntry<PlayerState, Song>>
                                snapshot) {
                          if (!snapshot.hasData) {
                            return const Text(
                              "0:00",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF8B8BA3),
                                letterSpacing: 1,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            );
                          }
                          final Song currentSong = snapshot.data!.value;
                          final PlayerState state = snapshot.data!.key;
                          if (state == PlayerState.stopped) {
                            return const Text(
                              "0:00",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF8B8BA3),
                                letterSpacing: 1,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            );
                          }
                          return Text(
                            getDuration(currentSong),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF8B8BA3),
                              letterSpacing: 1,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          );
                        }),
                  ),
                ),
                const NowPlayingSlider(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String getDuration(Song song) {
    final double temp = song.duration / 1000;
    final int minutes = (temp / 60).floor();
    final int seconds = (((temp / 60) - minutes) * 60).round();
    if (seconds.toString().length != 1) {
      return "$minutes:$seconds";
    } else {
      return "$minutes:0$seconds";
    }
  }
}
