import 'package:flutter/material.dart';
import 'services/music_service.dart';
import 'models/song.dart';
import 'services/player_service.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/favorites_service.dart';
import 'screens/queue_screen.dart';
import '../services/media_store_service.dart';

void main() {
  runApp(const ZenovaPlayer());
}

class ZenovaPlayer extends StatelessWidget {
  const ZenovaPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Zenova',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0B0F),
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;

  final screens = const [
    HomeScreen(),
    SongsScreen(),
    AlbumsScreen(),
    PlaylistsScreen(),
    ArtistsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: screens,
      ),

      bottomSheet: Container(
        height: 70,
        decoration: BoxDecoration(
          color: Colors.grey.shade900,
          border: const Border(
            top: BorderSide(color: Colors.white12),
          ),
        ),
        child: ListTile(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PlayerScreen(
                  title: PlayerService.instance.currentTitle,
                  artist: PlayerService.instance.currentArtist,
                ),
              ),
            );
          },
          leading: const Icon(Icons.music_note),
          title: ValueListenableBuilder(
            valueListenable: PlayerService.instance.songNotifier,
            builder: (context, _, __) {
              return Text(
                PlayerService.instance.currentTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              );
            },
          ),

          subtitle: ValueListenableBuilder(
            valueListenable: PlayerService.instance.songNotifier,
            builder: (context, _, __) {
              return Text(
                PlayerService.instance.currentArtist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              );
            },
          ),
          trailing: StreamBuilder<bool>(
            stream: PlayerService.instance.player.playingStream,
            builder: (context, snapshot) {
              final isPlaying = snapshot.data ?? false;

              return IconButton(
                icon: Icon(
                  isPlaying ? Icons.pause : Icons.play_arrow,
                ),
                onPressed: () async {
                  if (isPlaying) {
                    await PlayerService.instance.pause();
                  } else {
                    await PlayerService.instance.resume();
                  }
                },
              );
            },
          ),
        ),
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.music_note_outlined),
            selectedIcon: Icon(Icons.music_note),
            label: 'Songs',
          ),
          NavigationDestination(
            icon: Icon(Icons.album_outlined),
            selectedIcon: Icon(Icons.album),
            label: 'Albums',
          ),
          NavigationDestination(
            icon: Icon(Icons.playlist_play_outlined),
            selectedIcon: Icon(Icons.playlist_play),
            label: 'Playlists',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Artists',
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              "Zenova",
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              "Good Evening 🎵",
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Quick Picks",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2.8,
              children: const [
                MusicCard("Liked Songs"),
                MusicCard("Recently Played"),
                MusicCard("Workout Mix"),
                MusicCard("Favorites"),
              ],
            ),

            const SizedBox(height: 30),

            const Text(
              "Recently Played",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            const SongTile(
              title: "Tum Hi Ho",
              artist: "Arijit Singh",
              path: "/music/tum_hi_ho.mp3",
            ),

            const SongTile(
              title: "Kesariya",
              artist: "Arijit Singh",
              path: "/music/kesariya.mp3",
            ),

            const SongTile(
              title: "Tere Hawaale",
              artist: "A.R. Rahman",
              path: "/music/tere_hawaale.mp3",
            ),
          ],
        ),
      ),
    );
  }
}


class SongsScreen extends StatefulWidget {
  
  const SongsScreen({super.key});
  

  @override
  State<SongsScreen> createState() => _SongsScreenState();
}

class _SongsScreenState extends State<SongsScreen> {

  static List<Song>? cachedSongs;

  List<Song> songs = [];

  bool isLoading = false;

  final MusicService musicService = MusicService();

  @override
  void initState() {
    super.initState();
    if (cachedSongs != null) {
      songs = cachedSongs!;
    } else {
      loadSongs();
    }
  }
  
  Future<void> loadSongs() async {
    print("LOAD SONGS CALLED");

    setState(() {
      isLoading = true;
    });

    final permissionGranted =
        await MediaStoreService().requestPermission();

    print("Permission granted: $permissionGranted");

    if (!permissionGranted) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    final loadedSongs = await musicService.getSongs();

    print("Songs loaded: ${loadedSongs.length}");

    if (!mounted) return;

    setState(() {
      songs = loadedSongs;
      cachedSongs = loadedSongs;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Songs"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadSongs,
          ),
        ],
      ),
      body: isLoading
        ? const Center(
          child: CircularProgressIndicator(),
        )
      : songs.isEmpty
        ? const Center(
            child: Text(
              "No songs found",
            ),
          )
          : ListView.builder(
              itemCount: songs.length,
              
              itemBuilder: (context, index) {
                final song = songs[index];

                return ListTile(
                  leading: const Icon(Icons.music_note),
                  title: Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(song.artist),

                  trailing: FutureBuilder<bool>(
                    future: FavoritesService().isFavorite(song.path),
                    builder: (context, snapshot) {
                      final isFavorite = snapshot.data ?? false;

                      return IconButton(
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.red : null,
                        ),
                        onPressed: () async {
                          await FavoritesService().toggleFavorite(song.path);

                          if (mounted) {
                            setState(() {});
                          }
                        },
                      );
                    },
                  ),
                  onTap: () async {

                    if (song.path.isNotEmpty) {
                      await PlayerService.instance.playQueue(
                        songs,
                        index,
                      );
                      setState(() {});
                    }
                    if (!context.mounted) return;

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PlayerScreen(
                          title: song.title,
                          artist: song.artist,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}



class AlbumsScreen extends StatelessWidget {
  const AlbumsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ScreenTemplate(
      title: "Albums",
      subtitle: "Your Albums",
    );
  }
}

class PlaylistsScreen extends StatelessWidget {
  const PlaylistsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ScreenTemplate(
      title: "Playlists",
      subtitle: "Your Playlists",
    );
  }
}

class ArtistsScreen extends StatelessWidget {
  const ArtistsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ScreenTemplate(
      title: "Artists",
      subtitle: "Your Artists",
    );
  }
}

class ScreenTemplate extends StatelessWidget {
  final String title;
  final String subtitle;

  const ScreenTemplate({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class MusicCard extends StatelessWidget {
  final String title;

  const MusicCard(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          const Icon(Icons.music_note, size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class SongTile extends StatelessWidget {
  final String title;
  final String artist;
  final String path;

  const SongTile({
    super.key,
    required this.title,
    required this.artist,
    required this.path,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const CircleAvatar(
        child: Icon(Icons.music_note),
      ),

      title: Text(title),

      subtitle: Text(artist),

      trailing: FutureBuilder<bool>(
        future: FavoritesService().isFavorite(path),
        builder: (context, snapshot) {
          final isFavorite = snapshot.data ?? false;

          return IconButton(
            icon: Icon(
              isFavorite
                  ? Icons.favorite
                  : Icons.favorite_border,
            ),
            onPressed: () async {
              await FavoritesService().toggleFavorite(path);

              // won't refresh automatically yet
            },
          );
        },
      ),

      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PlayerScreen(
              title: PlayerService.instance.currentTitle,
              artist: PlayerService.instance.currentArtist,
            ),
          ),
        );
      },
    );
  }
}

class PlayerScreen extends StatefulWidget {
  final String title;
  final String artist;

  const PlayerScreen({
    super.key,
    required this.title,
    required this.artist,
  });

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');

    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));

    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ValueListenableBuilder(
          valueListenable: PlayerService.instance.songNotifier,
          builder: (context, _, __) {
            return Text(
              PlayerService.instance.currentTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            );
          },
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),

            Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                color: Colors.deepPurple,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.music_note,
                size: 120,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 30),

            ValueListenableBuilder(
              valueListenable: PlayerService.instance.songNotifier,
              builder: (context, _, __) {
                return Column(
                  children: [
                    Text(
                      PlayerService.instance.currentTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      PlayerService.instance.currentArtist,
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                );
              },
            ),

            const Spacer(),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [

              // Shuffle
                ValueListenableBuilder(
                  valueListenable: PlayerService.instance.songNotifier,
                  builder: (context, _, __) {
                    return IconButton(
                      iconSize: 30,
                      icon: Icon(
                        Icons.shuffle,
                        color: PlayerService.instance.isShuffleEnabled ? Colors.deepPurple : Colors.grey,
                      ),
                      onPressed: () {
                        PlayerService.instance.toggleShuffle();
                      },
                    );
                  },
                ),

                // Previous
                IconButton(
                  iconSize: 40,
                  onPressed: () async {
                    await PlayerService.instance.playPrevious();
                  },
                  icon: const Icon(Icons.skip_previous),
                ),

                // Play Pause
                StreamBuilder<bool>(
                  stream: PlayerService.instance.player.playingStream,
                  builder: (context, snapshot) {
                    final isPlaying = snapshot.data ?? false;

                    return IconButton(
                      iconSize: 80,
                      icon: Icon(
                        isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                      ),
                      onPressed: () async {
                        if (isPlaying) {
                          await PlayerService.instance.pause();
                        } else {
                          await PlayerService.instance.resume();
                        }
                      },
                    );
                  },
                ),

              // Next
                IconButton(
                  iconSize: 40,
                  onPressed: () async {
                    await PlayerService.instance.playNext();
                  },
                  icon: const Icon(Icons.skip_next),
                ),

                IconButton(
                  iconSize: 30,
                  icon: const Icon(Icons.queue_music),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const QueueScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 20),

            StreamBuilder<Duration>(
              stream: PlayerService.instance.positionStream,
              builder: (context, snapshot) {
                final position = snapshot.data ?? Duration.zero;

                final duration =
                    PlayerService.instance.duration ?? Duration.zero;

                return Column(
                  children: [
                    Slider(
                      value: position.inSeconds.toDouble(),
                      max: duration.inSeconds > 0
                          ? duration.inSeconds.toDouble()
                          : 1,
                      onChanged: (value) async {
                        await PlayerService.instance.seek(
                          Duration(seconds: value.toInt()),
                        );
                      },
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            formatDuration(position),
                          ),
                          Text(
                            formatDuration(duration),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}