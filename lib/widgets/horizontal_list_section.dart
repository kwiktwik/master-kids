import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/data_model.dart';
import '../screens/video_feed_screen.dart';

class HorizontalListSection extends StatelessWidget {
  final Section section;

  const HorizontalListSection({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (section.txt != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                if (section.ic != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: CachedNetworkImage(
                      imageUrl: section.ic!,
                      width: 24,
                      height: 24,
                    ),
                  ),
                Expanded(
                  child: Text(
                    section.txt!,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        SizedBox(
          height: section.lyt == 'CONTINUE_WATCHING' ? 140 : 180,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: section.cnt.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = section.cnt[index];
              return GestureDetector(
                onTap: () {
                  // Open Instagram-like vertical feed starting from this item (loops)
                  final items = section.cnt;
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
                child: SizedBox(
                  width: section.lyt == 'CONTINUE_WATCHING' ? 200 : 120,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (item.img != null)
                                CachedNetworkImage(
                                  imageUrl: item.img!,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) =>
                                      Container(color: Colors.grey[200]),
                                  errorWidget: (context, url, error) =>
                                      const Icon(Icons.error),
                                ),
                              if (section.lyt == 'CONTINUE_WATCHING' &&
                                  item.wtcDur != null &&
                                  item.videoDuration != null)
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  child: LinearProgressIndicator(
                                    value: item.wtcDur! / item.videoDuration!,
                                    color: Colors.red,
                                    backgroundColor: Colors.grey[800],
                                    minHeight: 3,
                                  ),
                                ),
                              const Positioned(
                                bottom: 8,
                                right: 8,
                                child: Icon(
                                  Icons.play_circle_outline,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.txt ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
