class Song {
  final int id;
  final String artist;
  final String title;
  final String album;
  final int albumId;
  final int duration;
  final String? uri;
  final String? albumArt;

  Song({
    required this.id,
    required this.artist,
    required this.title,
    required this.album,
    required this.albumId,
    required this.duration,
    this.uri,
    this.albumArt,
  });

  factory Song.fromMap(Map<String, dynamic> map) {
    return Song(
      id: map['id'] ?? 0,
      artist: map['artist'] ?? 'Unknown',
      title: map['title'] ?? 'Unknown',
      album: map['album'] ?? 'Unknown',
      albumId: map['albumId'] ?? 0,
      duration: map['duration'] ?? 0,
      uri: map['uri'],
      albumArt: map['albumArt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'artist': artist,
      'title': title,
      'album': album,
      'albumId': albumId,
      'duration': duration,
      'uri': uri,
      'albumArt': albumArt,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Song && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
