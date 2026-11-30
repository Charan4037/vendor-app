import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/store/domain/models/review_model.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/common/widgets/rating_bar_widget.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

class ReviewCardWidget extends StatelessWidget {
  final ReviewModel review;
  const ReviewCardWidget({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool replyEnabled = Get.find<SplashController>().configModel!.storeReviewReply ?? false;

    return Container(
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.cardBorder),
        boxShadow: t.cardShadow,
      ),
      child: Column(children: [

        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: CustomImageWidget(
                image: '${review.itemImageFullUrl}',
                height: 58, width: 58, fit: BoxFit.cover,
                placeholder: Images.placeholder,
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(review.itemName ?? '', style: robotoBold.copyWith(fontSize: 15, color: t.text), overflow: TextOverflow.ellipsis, maxLines: 2),
                const SizedBox(height: 6),
                RatingBarWidget(rating: (review.rating ?? 0).toDouble(), ratingCount: null, size: 16),
              ]),
            ),

          ]),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Align(alignment: AlignmentDirectional.centerStart, child: Wrap(spacing: 8, runSpacing: 6, children: [
            if(review.reviewId != null) _Pill(
              text: "${'review_id'.tr} # ${review.reviewId}", background: t.tileBg, border: t.tileBorder, color: t.brandDark,
            ),
            _Pill(
              text: DateConverterHelper.utcToDateTime(review.createdAt!), background: t.neutralTileBg, border: t.neutralTileBorder, color: t.textMuted,
            ),
          ])),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Divider(height: 0, thickness: 1, color: t.divider),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          child: Row(children: [

            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('reviewer'.tr, style: robotoRegular.copyWith(fontSize: 12.5, color: t.textMuted)),
              const SizedBox(height: 4),
              Text(review.customerName ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14.5, color: t.text)),
            ])),
            const SizedBox(width: 10),

            // Reply Button
            replyEnabled ? _ReplyButton(
              onTap: () => Get.toNamed(RouteHelper.getReviewReplyRoute(isGiveReply: review.reply != null ? false : true, review: review,  storeReviewReplyStatus: Get.find<SplashController>().configModel!.storeReviewReply!)),
              label: review.reply != null ? 'view_reply'.tr : 'give_reply'.tr,
              soft: review.reply != null,
            ) : _ReplyButton(
              onTap: () => Get.toNamed(RouteHelper.getReviewReplyRoute(isGiveReply: review.reply != null ? false : true, review: review, storeReviewReplyStatus: Get.find<SplashController>().configModel!.storeReviewReply!)),
              label: 'view'.tr,
              soft: false,
            ),
          ]),
        ),

      ]),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color background;
  final Color border;
  final Color color;
  const _Pill({required this.text, required this.background, required this.border, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20), border: Border.all(color: border)),
      child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 11.5, color: color)),
    );
  }
}

/// The small action on a review card: solid green to answer, soft green to look at an answer already given.
class _ReplyButton extends StatelessWidget {
  final VoidCallback onTap;
  final String label;
  final bool soft;
  const _ReplyButton({required this.onTap, required this.label, required this.soft});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius radius = BorderRadius.circular(12);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap, borderRadius: radius,
        child: Container(
          constraints: const BoxConstraints(minHeight: 42, minWidth: 96, maxWidth: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: soft ? t.tileBg : t.brand, borderRadius: radius,
            border: soft ? Border.all(color: t.tileBorder) : null,
          ),
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(
            label, maxLines: 1,
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: soft ? t.brandDark : Colors.white),
          )),
        ),
      ),
    );
  }
}
