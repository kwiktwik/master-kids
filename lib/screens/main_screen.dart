import 'dart:math';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../models/data_model.dart';
import '../repositories/data_repository.dart';
import 'home_screen.dart';
import 'video_feed_screen.dart';

// Shared app state for watched videos, recs, and premium status (minimal global)
class AppState {
  static final AppState _instance = AppState._internal();
  factory AppState() => _instance;
  AppState._internal();

  final List<ContentItem> watched = [];
  bool isPremium = false;

  List<ContentItem> getRecommendations(List<ContentItem> allItems) {
    final random = Random();
    final shuffled = List<ContentItem>.from(allItems)..shuffle(random);
    return shuffled.take(5).toList();
  }
}

class MainScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  const MainScreen({super.key, required this.toggleTheme});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  late Future<ApiResponse> _dataFuture;
  final DataRepository _repository = DataRepository();
  final AppState _appState = AppState();
  late VideoPlayerController _premiumController;

  @override
  void initState() {
    super.initState();
    _dataFuture = _repository.loadData();
    _premiumController = VideoPlayerController.asset(
      'assets/videos/1_Ghante_mein_800_Daily_Kamao.mp4',
    )..initialize().then((_) {
      if (_selectedIndex == 3) _premiumController.play(); // auto if on tab
    })..setLooping(true);
  }

  @override
  void dispose() {
    _premiumController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    if (index == 3 && _premiumController.value.isInitialized) {
      _premiumController.play();
    }
  }

  void _markWatched(ContentItem item) {
    if (!_appState.watched.any((w) => w.id == item.id)) {
      setState(() {
        _appState.watched.insert(0, item); // recent first
      });
    }
  }

  void _togglePremium() {
    setState(() {
      _appState.isPremium = !_appState.isPremium;
    });
  }

  void _showSettings() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Settings'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: const Text('Theme'),
                  trailing: IconButton(
                    icon: const Icon(Icons.brightness_6),
                    onPressed: () {
                      widget.toggleTheme();
                      Navigator.pop(context);
                    },
                  ),
                ),
                ListTile(
                  title: const Text('Premium Status (dev toggle)'),
                  trailing: Switch(
                    value: _appState.isPremium,
                    onChanged: (val) {
                      _togglePremium();
                      setDialogState(() {}); // rebuild dialog UI
                    },
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Master Kids'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showSettings,
            tooltip: 'Settings',
          ),
        ],
      ),
      body: FutureBuilder<ApiResponse>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No data found'));
          }

          final data = snapshot.data!.data;
          final allItems = data.expand((s) => s.cnt).toList();

          final List<Widget> screens = [
            // Home: existing feed
            HomeScreen(data: data), // pass data to avoid reload
            // New: new videos (show all as horizontal grid for demo)
            _buildNewScreen(allItems),
            // Library
            _buildLibraryScreen(allItems),
            // Premium: placeholder
            _buildPremiumScreen(),
          ];

          return screens[_selectedIndex];
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.new_releases),
            label: 'New',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.library_books),
            label: 'Library',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star),
            label: 'Premium',
          ),
        ],
      ),
    );
  }

  Widget _buildNewScreen(List<ContentItem> allItems) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'New Videos',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: allItems.length,
              itemBuilder: (context, index) {
                final item = allItems[index];
                return GestureDetector(
                  onTap: () {
                    _markWatched(item);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => VideoFeedScreen(
                          allItems: allItems,
                          initialIndex: index,
                        ),
                      ),
                    );
                  },
                  child: Column(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (item.img != null)
                                Image.network(
                                  item.img!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.error),
                                ),
                              const Positioned(
                                bottom: 8,
                                right: 8,
                                child: Icon(Icons.play_circle_outline,
                                    color: Colors.white, size: 24),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.txt ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLibraryScreen(List<ContentItem> allItems) {
    final recs = _appState.getRecommendations(allItems);
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Previously Watched'),
              Tab(text: 'Recommendations'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                // Previously watched
                _appState.watched.isEmpty
                    ? const Center(child: Text('No videos watched yet'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _appState.watched.length,
                        itemBuilder: (context, index) {
                          final item = _appState.watched[index];
                          return ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: SizedBox(
                                width: 80,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    if (item.img != null)
                                      Image.network(
                                        item.img!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) =>
                                            const Icon(Icons.error),
                                      ),
                                    const Icon(Icons.play_circle_outline,
                                        color: Colors.white, size: 24),
                                  ],
                                ),
                              ),
                            ),
                            title: Text(item.txt ?? ''),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => VideoFeedScreen(
                                    allItems: allItems,
                                    initialIndex: _appState.watched.indexOf(item),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                // Recommendations: 5 random
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: recs.length,
                    itemBuilder: (context, index) {
                      final item = recs[index];
                      return GestureDetector(
                        onTap: () {
                          _markWatched(item);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => VideoFeedScreen(
                                allItems: allItems,
                                initialIndex: allItems.indexOf(item),
                              ),
                            ),
                          );
                        },
                        child: Column(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    if (item.img != null)
                                      Image.network(
                                        item.img!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) =>
                                            const Icon(Icons.error),
                                      ),
                                    const Positioned(
                                      bottom: 8,
                                      right: 8,
                                      child: Icon(Icons.play_circle_outline,
                                          color: Colors.white, size: 24),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.txt ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumScreen() {
    return Column(
      children: [
        // Paywall video header (explainer demo)
        SizedBox(
          height: 250,
          child: _premiumController.value.isInitialized
              ? AspectRatio(
                  aspectRatio: _premiumController.value.aspectRatio,
                  child: VideoPlayer(_premiumController),
                )
              : const Center(child: CircularProgressIndicator()),
        ),
        // Benefits section
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'What are the benefits if you take a subscription?',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                const Text('• Unlimited access to all videos and courses'),
                const Text('• Ad-free experience'),
                const Text('• Offline downloads'),
                const Text('• Early access to new content'),
                const Text('• Exclusive community features'),
                const SizedBox(height: 24),
                if (_appState.isPremium)
                  const Center(
                    child: Text(
                      'You are a Premium user! 🎉',
                      style: TextStyle(fontSize: 18, color: Colors.green),
                    ),
                  ),
              ],
            ),
          ),
        ),
        // Sticky Buy Now button
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // Demo: toggle premium
                _togglePremium();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Subscription activated! (demo)')),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.deepPurple,
              ),
              child: const Text(
                'Buy Now - Unlock Premium',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
