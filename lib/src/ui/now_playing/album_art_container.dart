import 'package:flutter/material.dart';
import 'package:auratune/src/models/song.dart';
import 'package:on_audio_query/on_audio_query.dart';

class AlbumArtContainer extends StatelessWidget {
  const AlbumArtContainer({
    super.key,
    required double radius,
    required double albumArtSize,
    required Song currentSong,
  })  : _radius = radius,
        _albumArtSize = albumArtSize,
        _currentSong = currentSong;

  final double _radius;
  final double _albumArtSize;
  final Song _currentSong;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(_radius),
      child: Stack(
        children: <Widget>[
          Container(
            width: double.infinity,
            height: _albumArtSize,
            color: const Color(0xFF1A1A2E),
            child: QueryArtworkWidget(
              id: _currentSong.id,
              type: ArtworkType.AUDIO,
              nullArtworkWidget: Center(
                child: Icon(
                  Icons.music_note,
                  size: _albumArtSize / 2,
                  color: const Color(0xFF00D4FF).withOpacity(0.4),
                ),
              ),
            ),
          ),
          Opacity(
            opacity: 0.55,
            child: Container(
              width: double.infinity,
              height: _albumArtSize,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                  stops: [0.0, 0.85],
                  colors: [
                    Color(0xFF00D4FF),
                    Color(0xFF9B59FF),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
