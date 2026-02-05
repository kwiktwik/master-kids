import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../models/data_model.dart';
import '../screens/video_feed_screen.dart';

// Valid videos from assets/videos/ (fallback if data.json references missing ones)
const List<String> _validVideos = [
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

class CarouselSection extends StatefulWidget {
  final Section section;

  const CarouselSection({super.key, required this.section});

  @override
  State<CarouselSection> createState() => _CarouselSectionState();
}

class _CarouselSectionState extends State<CarouselSection> {
  late PageController _pageController;
  late List<VideoPlayerController> _controllers;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.9);
    _controllers = [];

    for (final item in widget.section.cnt) {
      String videoName = item.videoFile ?? _validVideos.first;
      if (!_validVideos.contains(videoName)) {
        videoName = _validVideos.first;
      }
      final controller = VideoPlayerController.asset(
        'assets/videos/$videoName',
      );
      _controllers.add(controller);
    }

    _initializeControllers();
    _pageController.addListener(_onPageChanged);
  }

  Future<void> _initializeControllers() async {
    for (int i = 0; i < _controllers.length; i++) {
      await _controllers[i].initialize();
      _controllers[i].addListener(() => _videoListener(i));
      _controllers[i].addListener(() {
        if (mounted) setState(() {});
      });
      if (i == 0) {
        _controllers[i].play();
      }
    }
    if (mounted) setState(() {});
  }

  void _videoListener(int index) {
    final controller = _controllers[index];
    if (controller.value.isInitialized &&
        controller.value.position >= controller.value.duration &&
        controller.value.duration != Duration.zero) {
      controller.pause();
      if (index < _controllers.length - 1) {
        _pageController.animateToPage(
          index + 1,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  void _onPageChanged() {
    if (!_pageController.hasClients) return;
    final page = _pageController.page?.round() ?? 0;
    if (page != _currentPage) {
      _controllers[_currentPage].pause();
      _currentPage = page;
      _controllers[_currentPage].play();
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 400, // taller for vertical video feel
      child: PageView.builder(
        itemCount: widget.section.cnt.length,
        controller: _pageController,
        padEnds: false,
        itemBuilder: (context, index) {
          final item = widget.section.cnt[index];
          final controller = _controllers[index];
          return GestureDetector(
            onTap: () {
              // Open Instagram-like vertical feed starting from this item (loops)
              final items = widget.section.cnt;
              final startIndex = items.indexOf(item);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VideoFeedScreen(
                    allItems: items,
                    initialIndex: startIndex,
                  ),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(right: 10, top: 10, bottom: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey[200],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (controller.value.isInitialized)
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final videoAspect = controller.value.aspectRatio;
                        final videoWidth = constraints.maxWidth;
                        final videoHeight = videoWidth / videoAspect;
                        return FittedBox(
                          fit: BoxFit.cover,
                          child: SizedBox(
                            width: videoWidth,
                            height: videoHeight,
                            child: VideoPlayer(controller),
                          ),
                        );
                      },
                    )
                  else
                    const Center(child: CircularProgressIndicator()),
                  if (item.txt != null)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.8),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          item.txt!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  if (controller.value.isInitialized)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            controller.value.isPlaying
                                ? controller.pause()
                                : controller.play();
                          });
                        },
                        child: Icon(
                          controller.value.isPlaying
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_filled,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ),
                  if (controller.value.isInitialized)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            controller.setVolume(
                                controller.value.volume == 0 ? 1.0 : 0.0);
                          });
                        },
                        child: Icon(
                          controller.value.volume == 0
                              ? Icons.volume_off
                              : Icons.volume_up,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
