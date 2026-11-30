import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';

/// Placeholder shaped like the order card (tinted header, two item rows, total panel) while the orders load.
class OrderShimmerWidget extends StatelessWidget {
  final bool isEnabled;
  const OrderShimmerWidget({super.key, required this.isEnabled});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color block = t.neutralTileBg;

    Widget bar(double height, {double? width, double radius = 6}) => Shimmer(
      child: Container(
        height: height, width: width,
        decoration: BoxDecoration(color: block, borderRadius: BorderRadius.circular(radius)),
      ),
    );

    Widget itemRow() => Row(children: [
      bar(46, width: 46, radius: 12),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        bar(13),
        const SizedBox(height: 8),
        bar(10, width: 80),
      ])),
      const SizedBox(width: 12),
      bar(13, width: 50),
    ]);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        /// header band
        Container(
          color: t.page,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              bar(16, width: 120),
              const Spacer(),
              bar(24, width: 78, radius: 999),
            ]),
            const SizedBox(height: 10),
            bar(11, width: 190),
            const SizedBox(height: 10),
            bar(13, width: 140),
          ]),
        ),

        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            itemRow(),
            const SizedBox(height: 14),
            itemRow(),
            const SizedBox(height: 16),
            Shimmer(child: Container(height: 58, decoration: BoxDecoration(color: block, borderRadius: BorderRadius.circular(14)))),
          ]),
        ),

      ]),
    );
  }
}
