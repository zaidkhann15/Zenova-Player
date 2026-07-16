import 'dart:io';

import '../models/song.dart';

class MusicService {
  Future<List<Song>> getSongs() async {
    List<Song> songs = [];

    List<String> folders = [
      "/storage/emulated/0/Music",
      "/storage/emulated/0/Download",
    ];

    print("Scanning started");

    for (String folderPath in folders) {
      final dir = Directory(folderPath);

      if (!dir.existsSync()) continue;

      final files = await dir.list(recursive: true).toList();

      for (var file in files) {
        if (file is File) {
          final path = file.path.toLowerCase();

          if (path.endsWith('.mp3') ||
              path.endsWith('.flac') ||
              path.endsWith('.m4a') ||
              path.endsWith('.wav') ||
              path.endsWith('.aac')) {
            songs.add(
              Song(
                title: file.path.split('/').last,
                artist: "Unknown Artist",
                album: "Unknown Album",
                path: file.path,
              ),
            );
          }
        }
      }
    }

    songs.sort(
      (a, b) => a.title.toLowerCase().compareTo(
            b.title.toLowerCase(),
          ),
    );

    print("Songs found: ${songs.length}");
    print("Scanning completed");

    return songs;
  }
}