import 'package:flutter/material.dart';

import '../models/song.dart';
import '../services/player_service.dart';

class QueueScreen extends StatefulWidget {
  const QueueScreen({super.key});

  @override
  State<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends State<QueueScreen> {

  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    final queue = List<Song>.from(
      PlayerService.instance.currentQueue,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Queue"),
      ),
      body: queue.isEmpty ? const Center(
        child: Text("Queue is empty"),
      )
      : Column(
        children: [

          _CurrentPlayingCard(

            onTap: () {
              _scrollController.animateTo(
                PlayerService.instance.currentIndex * 72,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
              );
            },
          ),

          const Divider(height: 1),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text(
              "UP NEXT",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: queue.length,
              itemBuilder: (context, index) {
                final song = queue[index];
                final isCurrent =
                  index == PlayerService.instance.currentIndex;
                return Container(
                  color: isCurrent
                      ? Colors.deepPurple.withValues(alpha: 0.15)
                      : null,
                  child: ListTile(
                    leading: Icon(
                      isCurrent
                          ? Icons.play_circle_fill
                          : Icons.music_note,
                    ),

                    title: Text(song.title),

                    subtitle: Text(song.artist),

                    trailing: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () async {
                        final player = PlayerService.instance;

                      // Removing currently playing song
                        if (index == player.currentIndex) {

                        // Remove it first
                          player.currentQueue.removeAt(index);

                        // Queue became empty
                          if (player.currentQueue.isEmpty) {
                            await player.pause();

                            player.currentIndex = -1;
                            player.currentTitle = "No song playing";
                            player.currentArtist = "Aurora Player";

                            player.songNotifier.value++;

                            setState(() {});
                            return;
                          }

                          if (player.currentIndex >= player.currentQueue.length) {
                            await player.pause();

                            player.currentIndex = -1;
                            player.currentTitle = "No song playing";
                            player.currentArtist = "Aurora Player";

                            player.songNotifier.value++;

                            setState(() {});
                            return;
                          }

                          await player.playQueue(
                          player.currentQueue,
                          player.currentIndex,
                          );
                        }

                        // Removing song before current song
                        else if (index < player.currentIndex) {
                          player.currentQueue.removeAt(index);
                          player.currentIndex--;
                        }

                        // Removing song after current song
                        else {
                          player.currentQueue.removeAt(index);
                        }

                        player.songNotifier.value++;

                        setState(() {});
                      },
                    ),

                    onTap: () async {
                      await PlayerService.instance.playQueue(
                        queue,
                        index,
                      );

                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    }, 

                  ),              
                );
              },
            ),
          ),
        ],
      ), 
    );
  }
}

class _CurrentPlayingCard extends StatelessWidget {

  final VoidCallback onTap;

  const _CurrentPlayingCard({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    final player = PlayerService.instance;

    if (player.currentIndex < 0 ||
        player.currentIndex >= player.currentQueue.length) {
      return const SizedBox();
    }

    final song = player.currentQueue[player.currentIndex];

    return InkWell(
      onTap: onTap,

      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            const Text(
              "NOW PLAYING",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 12),

            ListTile(
              leading: const Icon(
                Icons.play_circle_fill,
                size: 40,
              ),

              title: Text(song.title),

              subtitle: Text(
                "${song.artist}\nPosition ${player.currentIndex + 1}",
              ),

              trailing: const Icon(
                Icons.keyboard_arrow_down,
              ),

              isThreeLine: true,
            ),
          ],
        ),
      ),
    );
  }
}