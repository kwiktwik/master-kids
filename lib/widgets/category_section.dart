import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/data_model.dart';

class CategorySection extends StatelessWidget {
  final Section section;

  const CategorySection({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (section.txt != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              section.txt!,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        Container(
          height: 120, // Height for two rows
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.35, // Adjust width to height ratio
            ),
            itemCount: section.cnt.length,
            itemBuilder: (context, index) {
              final item = section.cnt[index];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.deepPurple.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.deepPurple.shade100),
                ),
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    if (item.img != null)
                      CachedNetworkImage(
                        imageUrl: item.img!,
                        width: 30,
                        height: 30,
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.category),
                      ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.txt ?? '',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
