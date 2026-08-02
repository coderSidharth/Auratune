import 'package:flutter/material.dart';
import 'package:auratune/src/blocs/global.dart';
import 'package:auratune/src/common/empty_screen.dart';
import 'package:auratune/src/models/album.dart';
import 'package:auratune/src/ui/albums/album_tile.dart';
import 'package:auratune/src/ui/albums/specific_album_screen.dart';
import 'package:provider/provider.dart';

class AlbumsScreen extends StatelessWidget {
  const AlbumsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    GlobalBloc globalBloc = Provider.of<GlobalBloc>(context);
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: StreamBuilder<List<Album>>(
        stream: globalBloc.musicPlayerBloc.albums$,
        builder: (BuildContext context, AsyncSnapshot<List<Album>> snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00D4FF)),
              ),
            );
          }

          final List<Album> albums = snapshot.data!;
          if (albums.isEmpty) {
            return const EmptyScreen(
              text: "You do not have any albums on your device.",
            );
          }

          return GridView.builder(
            key: const PageStorageKey<String>("Albums Screen"),
            padding: const EdgeInsets.only(
                left: 16.0, right: 16.0, top: 16.0, bottom: 150),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 8.0,
              crossAxisSpacing: 8.0,
            ),
            physics: const BouncingScrollPhysics(),
            itemCount: albums.length,
            itemBuilder: (BuildContext context, int index) {
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Provider<Album>.value(
                          value: albums[index],
                          child: const SpecificAlbumScreen(),
                        ),
                      ));
                },
                child: AlbumTile(
                  album: albums[index],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
