import 'package:auratune/src/models/song.dart';

class Album {
  final int? id;
  final String name;
  final String? art;
  final String artist;

  Album(this.id, this.name, this.art, this.artist);

  factory Album.fromSong(Song song) {
    return Album(song.albumId, song.album, song.albumArt, song.artist);
  }
}
