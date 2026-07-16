import 'dart:math';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song.dart';

class PlayerService {
  static final PlayerService instance = PlayerService._();

  PlayerService._() {
    player.playerStateStream.listen((state) async {
      if (state.processingState == ProcessingState.completed) {
        await playNext();
      }
    });
  }

  final AudioPlayer player = AudioPlayer();

  final ValueNotifier<int> songNotifier = ValueNotifier(0);

  List<Song> queue = [];

  int currentIndex = -1;

  String currentTitle = "No song playing";
  String currentArtist = "Aurora Player";

  bool isShuffleEnabled = false;

  List<Song> get currentQueue => queue;

  Song? get currentSong {
    if (currentIndex < 0 || currentIndex >= queue.length) {
      return null;
    }

    return queue[currentIndex];
  }

  bool get isPlaying => player.playing;

  Duration get position => player.position;

  Duration? get duration => player.duration;

  Stream<Duration> get positionStream => player.positionStream;

  Stream<Duration?> get durationStream => player.durationStream;

  Future<void> pause() async {
    await player.pause();
  }

  Future<void> resume() async {
    await player.play();
  }

  void toggleShuffle() {
    isShuffleEnabled = !isShuffleEnabled;
    songNotifier.value++;
  }

  Future<void> seek(Duration position) async {
    await player.seek(position);
  }

  Future<void> playQueue(
    List<Song> songs,
    int startIndex,
  ) async {
    queue = List<Song>.from(songs);
    currentIndex = startIndex;

    await _playCurrentSong();
  }

  Future<void> _playCurrentSong() async {
    if (currentIndex < 0 || currentIndex >= queue.length) return;

    final song = queue[currentIndex];

    currentTitle = song.title;
    currentArtist = song.artist;

    songNotifier.value++;

    await player.setFilePath(song.path);
    await player.play();
  }

  Future<void> playNext() async {
    if (queue.isEmpty) return;

    // SHUFFLE MODE
    if (isShuffleEnabled) {
      final random = Random();

      currentIndex = random.nextInt(queue.length);

      await _playCurrentSong();

      return;
    }

    // NORMAL MODE
    if (currentIndex < queue.length - 1) {
      currentIndex++;

      await _playCurrentSong();
    }
  }

  Future<void> playPrevious() async {
    if (queue.isEmpty) return;

    if (isShuffleEnabled) {
      final random = Random();

      currentIndex = random.nextInt(queue.length);

      await _playCurrentSong();

      return;
    }

    if (currentIndex > 0) {
      currentIndex--;

      await _playCurrentSong();
    }
  }
}