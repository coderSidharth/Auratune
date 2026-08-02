import 'package:flutter/material.dart';

class EmptyAlbumArtContainer extends StatelessWidget {
  const EmptyAlbumArtContainer({
    super.key,
    required double radius,
    required double albumArtSize,
    required double iconSize,
  })  : _radius = radius,
        _albumArtSize = albumArtSize,
        _iconSize = iconSize;

  final double _radius;
  final double _albumArtSize;
  final double _iconSize;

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
            child: Center(
              child: Icon(
                Icons.music_note,
                size: _iconSize,
                color: const Color(0xFF00D4FF).withOpacity(0.4),
              ),
            ),
          ),
          Opacity(
            opacity: 0.45,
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
