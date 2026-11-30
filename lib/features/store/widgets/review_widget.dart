import 'package:sixam_mart_store/common/widgets/rating_bar_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/store/domain/models/review_model.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReviewWidget extends StatelessWidget {
  final ReviewModel review;
  final bool hasDivider;
  final bool fromStore;
  const ReviewWidget({super.key, required this.review, required this.hasDivider, required this.fromStore});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Container(
        width: context.width * 0.7,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: t.page,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: t.cardBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          Text(
            fromStore ? review.itemName! : review.customer != null ?'${ review.customer!.fName} ${ review.customer!.lName}' : 'customer_not_found'.tr,
            maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14.5, color: t.text),
          ),
          const SizedBox(height: 4),

          RatingBarWidget(rating: review.rating!.toDouble(), ratingCount: null),
          const SizedBox(height: 4),

          Text(DateConverterHelper.convertDateToDate(review.createdAt!), style: robotoRegular.copyWith(color: t.textMuted, fontSize: 12.5)),
          const SizedBox(height: 4),

          Text(
            review.comment ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
            style: robotoRegular.copyWith(color: t.textSecondary, fontSize: 13.5, height: 1.35),
          ),

        ]),
      ),
    );
  }
}
