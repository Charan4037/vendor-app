import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:flutter/material.dart';

/// Placeholder shaped like the item card while the list loads.
class ItemShimmerWidget extends StatelessWidget {
  final bool isEnabled;
  final bool hasDivider;
  const ItemShimmerWidget({super.key, required this.isEnabled, required this.hasDivider});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color block = t.neutralTileBg;

    return Container(
      height: 104,
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
      ),
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(children: [

        Shimmer(
          child: Container(
            width: 84,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: block),
          ),
        ),
        const SizedBox(width: 12),

        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            Shimmer(child: Container(height: 14, width: double.maxFinite, decoration: BoxDecoration(color: block, borderRadius: BorderRadius.circular(4)))),
            Shimmer(child: Container(height: 10, width: 90, decoration: BoxDecoration(color: block, borderRadius: BorderRadius.circular(4)))),
            Shimmer(child: Container(height: 14, width: 70, decoration: BoxDecoration(color: block, borderRadius: BorderRadius.circular(4)))),
          ]),
        ),
        const SizedBox(width: 12),

        Shimmer(child: Container(height: 36, width: 36, decoration: BoxDecoration(color: block, borderRadius: BorderRadius.circular(11)))),

      ]),
    );
  }
}
