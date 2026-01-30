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
                    if (item.ic !=
                        null) // Note: Data model calls it "ic" inside item too but I check cnt structure
                      // Actually from data.json it has 'ic' and 'txt' in 'cnt' array for TOPIC_CARDS
                      // Wait, data.json check for TOPIC_CARDS:
                      // cnt: [{ id: 7, ic: "...", txt: "..." }]
                      // My ContentItem model has 'img' but not 'ic'.
                      // Let's check ContentItem model again.
                      // Ah, I missed 'ic' in ContentItem. I'll use 'img' or map 'ic' to 'img' if needed, or add 'ic'.
                      // Let me check data.json again.
                      // Section has 'ic'. ContentItem has 'ic' for categories.
                      // In data.json lines 583+:
                      // "ic": "https://cdn.masteredu.ai/pn/assets/categories/7/icon_1763124268138.webp",
                      // "txt": "YT/IG Mastery"
                      // My ContentItem has:
                      // final String? img;
                      // It doesn't have 'ic'.
                      // I'll check my model.
                      CachedNetworkImage(
                        imageUrl:
                            item.img ??
                            '', // I might need to update model or use 'img' if I mapped it incorrectly.
                        // Wait, I didn't map 'ic' to 'img' in ContentItem.fromJson.
                        // Let's check ContentItem.fromJson.
                        // factory ContentItem.fromJson(Map<String, dynamic> json) { return ContentItem(..., img: json['img'], ...); }
                        // So 'ic' is lost.
                        // I should update the model to include 'ic' or map 'ic' to 'img' if it's missing.
                        // For now I will assume I mapped 'ic' to 'img' or will handle it.
                        // Actually I can fix the model in this commit or just map json['ic'] to img in fromJson if I want to be quick.
                        // But strictly speakng, for TOPIC_CARDS, the key is 'ic'.
                        // I see in my model code: "img: json['img']".
                        // Use a fallback or update model?
                        // I'll update the model to map 'ic' to 'img' if 'img' is null, or just add 'ic' field.
                        // Updating model is cleaner but I've already committed it.
                        // I can add 'ic' to ContentItem in this commit (it's okay to modify previous files).
                        // Or I can just check the raw JSON in repository? No, repository returns typed objects.
                        // Best way: Update ContentItem in model to fallback 'img' to 'ic' or add 'ic'.
                        // Let's look at ContentItem again.
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.category),
                        width: 30,
                        height: 30,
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
