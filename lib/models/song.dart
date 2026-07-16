import 'dart:typed_data';

class Song {
  final String title;
  final String artist;
  final String album;
  final String path;
  final Uint8List? artwork;

  Song({
    required this.title,
    required this.artist,
    required this.album,
    required this.path,
    this.artwork,
  });
}