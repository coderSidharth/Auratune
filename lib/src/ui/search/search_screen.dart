import 'package:flutter/material.dart';
import 'package:auratune/src/blocs/global.dart';
import 'package:auratune/src/models/song.dart';
import 'package:auratune/src/models/playerstate.dart';
import 'package:auratune/src/ui/all_songs/song_tile.dart';
import 'package:auratune/src/ui/search/search_screen_bloc.dart';
import 'package:provider/provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late TextEditingController _textEditingController;
  late SearchScreenBloc _searchScreenBloc;

  @override
  void initState() {
    _textEditingController = TextEditingController();
    _searchScreenBloc = SearchScreenBloc();
    super.initState();
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    _searchScreenBloc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GlobalBloc globalBloc = Provider.of<GlobalBloc>(context);
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFF0D0D1A),
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back,
              color: Colors.white,
              size: 35,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: StreamBuilder<List<Song>>(
            stream: globalBloc.musicPlayerBloc.songs$,
            builder: (BuildContext context, AsyncSnapshot snapshot) {
              final List<Song>? songs = snapshot.data;
              return TextField(
                controller: _textEditingController,
                cursorColor: const Color(0xFF00D4FF),
                decoration: const InputDecoration(
                  disabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Color(0xFF2A2A4A),
                    ),
                  ),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Color(0xFF2A2A4A),
                    ),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Color(0xFF00D4FF),
                    ),
                  ),
                ),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22.0,
                ),
                autofocus: true,
                onChanged: (String value) {
                  if (songs != null) {
                    _searchScreenBloc.updateFilteredSongs(value, songs);
                  }
                },
              );
            },
          ),
        ),
        body: StreamBuilder<List<Song>?>(
          stream: _searchScreenBloc.filteredSongs$,
          builder: (BuildContext context, AsyncSnapshot snapshot) {
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor:
                      AlwaysStoppedAnimation<Color>(Color(0xFF00D4FF)),
                ),
              );
            }
            final List<Song>? filteredSongs = snapshot.data;

            if (filteredSongs == null || filteredSongs.isEmpty) {
              return const Center(
                child: Text(
                  "Enter proper keywords to start searching",
                  style: TextStyle(
                    fontSize: 22.0,
                    color: Color(0xFF8B8BA3),
                  ),
                  textAlign: TextAlign.center,
                ),
              );
            }

            return ListView.builder(
              key: UniqueKey(),
              padding: const EdgeInsets.only(bottom: 30.0),
              physics: const BouncingScrollPhysics(),
              itemCount: filteredSongs.length,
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
                        currentSong == filteredSongs[index];
                    return GestureDetector(
                      onTap: () {
                        globalBloc.musicPlayerBloc
                            .updatePlaylist(filteredSongs);
                        switch (state) {
                          case PlayerState.playing:
                            if (isSelectedSong) {
                              globalBloc.musicPlayerBloc
                                  .pauseMusic(currentSong);
                            } else {
                              globalBloc.musicPlayerBloc.stopMusic();
                              globalBloc.musicPlayerBloc.playMusic(
                                filteredSongs[index],
                              );
                            }
                            break;
                          case PlayerState.paused:
                            if (isSelectedSong) {
                              globalBloc.musicPlayerBloc
                                  .playMusic(filteredSongs[index]);
                            } else {
                              globalBloc.musicPlayerBloc.stopMusic();
                              globalBloc.musicPlayerBloc.playMusic(
                                filteredSongs[index],
                              );
                            }
                            break;
                          case PlayerState.stopped:
                            globalBloc.musicPlayerBloc
                                .playMusic(filteredSongs[index]);
                            break;
                        }
                      },
                      child: SongTile(
                        song: filteredSongs[index],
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
