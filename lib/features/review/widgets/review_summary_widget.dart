import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/rating_bar_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';

class ReviewSummaryWidget extends StatelessWidget {
  final double avgRating;
  final int totalReviews;
  final List<int> ratingBreakdown;

  const ReviewSummaryWidget({
    super.key,
    required this.avgRating,
    required this.totalReviews,
    required this.ratingBreakdown,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.cardBorder),
        boxShadow: t.cardShadow,
      ),
      child: Row(children: [

        // Avg Rating
        Expanded(
          flex: 4,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            decoration: BoxDecoration(
              color: t.tileBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: t.tileBorder),
            ),
            child: Column(children: [
              FittedBox(fit: BoxFit.scaleDown, child: Text(avgRating.toStringAsFixed(1), style: robotoBold.copyWith(fontSize: 38, height: 1.1, color: t.text))),
              FittedBox(fit: BoxFit.scaleDown, child: RatingBarWidget(rating: avgRating, ratingCount: null, size: 18)),
              const SizedBox(height: 4),
              Text(
                '$totalReviews ${'reviews'.tr}', maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted),
              ),
            ]),
          ),
        ),
        const SizedBox(width: 14),


        // Progress Bars
        Expanded(
          flex: 6,
          child: Column(children: [
            _buildProgressBar(context, 'excellent'.tr, 5, ratingBreakdown[0], totalReviews),
            SizedBox(height: Dimensions.paddingSizeExtraSmall),
            _buildProgressBar(context, 'good'.tr, 4, ratingBreakdown[1], totalReviews),
            SizedBox(height: Dimensions.paddingSizeExtraSmall),
            _buildProgressBar(context, 'average'.tr, 3, ratingBreakdown[2], totalReviews),
            SizedBox(height: Dimensions.paddingSizeExtraSmall),
            _buildProgressBar(context, 'below_average'.tr, 2, ratingBreakdown[3], totalReviews),
            SizedBox(height: Dimensions.paddingSizeExtraSmall),
            _buildProgressBar(context, 'poor'.tr, 1, ratingBreakdown[4], totalReviews),
          ]),
        ),

      ]),
    );
  }

  Widget _buildProgressBar(BuildContext context, String title, int star, int count, int total) {
    final ProfileTokens t = ProfileTokens.of(context);
    double percentage = total == 0 ? 0 : (count / total);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [
        Expanded(
          flex: 4,
          child: Text(
            title,
            style: robotoMedium.copyWith(fontSize: 12.5, color: t.textSecondary),
            maxLines: 1, overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
        Expanded(
          flex: 5,
          child: LinearProgressIndicator(
            value: percentage,
            backgroundColor: t.neutralTileBg,
            color: t.brand,
            minHeight: 6,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
        Expanded(
          flex: 2,
          child: Text(
            '${(percentage * 100).toInt()}%',
            style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: t.textMuted),
            textAlign: TextAlign.end,
          ),
        ),
      ]),
    );
  }
}
