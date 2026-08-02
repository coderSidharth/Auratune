import 'package:flutter/material.dart';
import 'package:auratune/src/models/album.dart';
import 'package:auratune/src/ui/now_playing/empty_album_art.dart';
import 'package:on_audio_query/on_audio_query.dart';

class AlbumTile extends StatelessWidget {
  final Album _album;

  const AlbumTile({super.key, required Album album}) : _album = album;

  @override
  Widget build(BuildContext context) {
    final double tileHeight = MediaQuery.of(context).size.height / 3;
    const double radius = 10;

    return Stack(
      children: <Widget>[
        _album.id != null
            ? Container(
                height: tileHeight,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  color: const Color(0xFF1A1A2E),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(radius),
                  child: QueryArtworkWidget(
                    id: _album.id!,
                    type: ArtworkType.ALBUM,
                    nullArtworkWidget: Center(
                      child: Icon(
                        Icons.album,
                        size: tileHeight / 2,
                        color: const Color(0xFF00D4FF).withOpacity(0.4),
                      ),
                    ),
                  ),
                ),
              )
            : EmptyAlbumArtContainer(
                albumArtSize: tileHeight,
                iconSize: tileHeight / 2,
                radius: radius,
              ),
        Container(
          height: tileHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              stops: const [0.0, 0.45],
              colors: [
                Colors.black.withOpacity(0.8),
                Colors.transparent,
              ],
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Flexible(
                flex: 9,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: SizedBox(
                    height: 50.0,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _album.name,
                          style: const TextStyle(
                            fontSize: 14.0,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Divider(
                          height: 5,
                          color: Colors.transparent,
                        ),
                        Text(
                          parseArtists().toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white,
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
              const Flexible(
                flex: 2,
                child: Padding(
                  padding: EdgeInsets.only(right: 8, top: 8.0),
                  child: SizedBox(
                    height: 50.0,
                    child: Icon(
                      Icons.play_arrow,
                      color: Colors.white,
                      size: 24.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String parseArtists() {
    return _album.artist.split(";").reduce((String a, String b) {
      return "$a & $b";
    });
  }
}
