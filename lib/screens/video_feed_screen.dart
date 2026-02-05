import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import '../models/data_model.dart';

class VideoFeedScreen extends StatefulWidget {
  final List<ContentItem> allItems;
  final int initialIndex;

  const VideoFeedScreen({
    super.key,
    required this.allItems,
    required this.initialIndex,
  });

  @override
  State<VideoFeedScreen> createState() => _VideoFeedScreenState();
}

class _VideoFeedScreenState extends State<VideoFeedScreen> {
  late PageController _pageController;
  late List<VideoPlayerController> _controllers;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Immersive for full screen but keep nav buttons accessible
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
    _controllers = [];

    for (final item in widget.allItems) {
      final videoName = _getSafeVideoName(item.videoFile);
      final controller = VideoPlayerController.asset('assets/videos/$videoName');
      _controllers.add(controller);
    }

    _initializeControllers();
    _pageController.addListener(_onPageChanged);
  }

  String _getSafeVideoName(String? videoFile) {
    const valid = [
      '1_Ghante_mein_800_Daily_Kamao.mp4',
      '2_Ghante_Deke_Daily_3000_Kamao.mp4',
      'aapki_monthly_income_80k_to_ye_schemes_aapke_liye_hai.mp4',
      'AI_Cartoon_Banao_Roz_5000_Kamao.mp4',
      'Dont_Miss_These_5_Documents.mp4',
      'Download_PAN_card_copy.mp4',
      'Earnzy_Se_500_Daily_income.mp4',
      'FREE_TREATMENT_Ayushman_Card.mp4',
      'GALAT_GHADI_Rokegi_Aapka_Success.mp4',
      'Instagram_Trending_AI_Videos.mp4',
      'Internet_Becho_1200_Mahina_Kamao.mp4',
      'Karz_Mukti_Ka_BEEJ_MANTRA.mp4',
      'Mulank_7_2026_Kaisa_Hoga.mp4',
      'No_Exam_Seedhi_Bharti.mp4',
      'Seedhi_Naukri_IOCL_BPCL_HPCL.mp4',
      'SHOP101_Se_Daily_800.mp4',
      'Trending_Youtube_Shorts_using_AI.mp4',
      'UPSC_Exam_Kya_hai_IAS_ki_Asli_Power.mp4',
    ];
    String name = videoFile ?? valid.first;
    if (!valid.contains(name)) name = valid.first;
    return name;
  }

  Future<void> _initializeControllers() async {
    for (int i = 0; i < _controllers.length; i++) {
      await _controllers[i].initialize();
      _controllers[i].addListener(() => _videoListener(i));
      _controllers[i].addListener(() {
        if (mounted) setState(() {});
      });
    }
    _controllers[_currentIndex].play();
    if (mounted) setState(() {});
  }

  void _videoListener(int index) {
    final controller = _controllers[index];
    if (controller.value.isInitialized &&
        controller.value.position >= controller.value.duration &&
        controller.value.duration != Duration.zero) {
      // Loop to first on end
      if (index == _controllers.length - 1) {
        _pageController.animateToPage(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  void _onPageChanged() {
    if (!_pageController.hasClients) return;
    final page = _pageController.page?.round() ?? 0;
    if (page != _currentIndex) {
      _controllers[_currentIndex].pause();
      _currentIndex = page;
      _controllers[_currentIndex].play();
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    _pageController.dispose();
    // Restore system UI (nav buttons)
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        // Enable PiP on back if current playing (Android)
        if (Platform.isAndroid && _controllers[_currentIndex].value.isPlaying) {
          // video_player + manifest enables background/PiP continue
          // (native PiP triggered by system on back for video activity)
          return; // keep playing in PiP
        }
        // Pause all on back
        for (final c in _controllers) {
          c.pause();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: PageView.builder(
          scrollDirection: Axis.vertical,
          itemCount: widget.allItems.length,
          controller: _pageController,
          onPageChanged: (index) => setState(() => _currentIndex = index),
          itemBuilder: (context, index) {
            final item = widget.allItems[index];
            final controller = _controllers[index];
            return GestureDetector(
              onTap: () {
                // Toggle play/pause on tap
                controller.value.isPlaying ? controller.pause() : controller.play();
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (controller.value.isInitialized)
                    AspectRatio(
                      aspectRatio: controller.value.aspectRatio,
                      child: VideoPlayer(controller),
                    )
                  else
                    const Center(child: CircularProgressIndicator()),
                  // Top bar with share
                  Positioned(
                    top: 40,
                    left: 16,
                    right: 16,
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.txt ?? 'Video',
                            style: const TextStyle(color: Colors.white, fontSize: 18),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Share button (video file + text)
                        IconButton(
                          icon: const Icon(Icons.share, color: Colors.white),
                          onPressed: () async {
                            final videoName = _getSafeVideoName(item.videoFile);
                            final xFile = XFile('assets/videos/$videoName');
                            await Share.shareXFiles(
                              [xFile],
                              text: 'Check out this video: ${item.txt ?? "Video"}\nFrom Master Kids app!',
                              subject: item.txt ?? 'Video',
                            );
                          },
                        ),
                        const Icon(Icons.more_vert, color: Colors.white),
                      ],
                    ),
                  ),
                  // Bottom info
                  Positioned(
                    bottom: 40,
                    left: 16,
                    right: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.txt ?? '',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.favorite, color: Colors.white, size: 24),
                            const SizedBox(width: 8),
                            const Text('Like', style: TextStyle(color: Colors.white)),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.volume_up, color: Colors.white),
                              onPressed: () {
                                controller.setVolume(controller.value.volume == 0 ? 1.0 : 0.0);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Center play indicator
                  if (!controller.value.isPlaying)
                    const Center(
                      child: Icon(Icons.play_circle_filled, color: Colors.white, size: 80),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
