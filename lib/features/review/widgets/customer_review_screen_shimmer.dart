import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';

/// Placeholder cards shown while the reviews load: the same white rounded card as a real review, with grey bars.
class CustomerReviewScreenShimmer extends StatelessWidget {
  const CustomerReviewScreenShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    Widget bar(double height, double? width, {double radius = 8}) => ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Shimmer(child: Container(
        height: height, width: width,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius), color: t.neutralTileBg),
      )),
    );

    return ListView.builder(
      itemCount: 6,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: t.card, borderRadius: BorderRadius.circular(18),
              border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              Row(children: [
                bar(58, 58, radius: 14),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  bar(14, 140),
                  const SizedBox(height: 10),
                  bar(12, 90),
                ])),
              ]),
              const SizedBox(height: 14),

              Divider(height: 0, thickness: 1, color: t.divider),
              const SizedBox(height: 14),

              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  bar(10, 60),
                  const SizedBox(height: 8),
                  bar(14, 110),
                ])),
                const SizedBox(width: 12),
                bar(42, 100, radius: 12),
              ]),

            ]),
          ),
        );
      },
    );
  }
}
