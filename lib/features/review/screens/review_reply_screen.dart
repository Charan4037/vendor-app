import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_text_field_widget.dart';
import 'package:sixam_mart_store/common/widgets/rating_bar_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/store/domain/models/review_model.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';

class ReviewReplyScreen extends StatefulWidget {
  final bool isGiveReply;
  final ReviewModel review;
  final bool? storeReviewReplyStatus;
  const ReviewReplyScreen({super.key, required this.isGiveReply, required this.review, this.storeReviewReplyStatus = false});

  @override
  State<ReviewReplyScreen> createState() => _ReviewReplyScreenState();
}

class _ReviewReplyScreenState extends State<ReviewReplyScreen> {

  final TextEditingController _replyController = TextEditingController();
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();

    if(widget.isGiveReply) {
      _replyController.text = widget.review.reply ?? '';
    }

  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(
        titleWidget: Column(mainAxisSize: MainAxisSize.min, children: [

          Text(!widget.storeReviewReplyStatus! ? 'review'.tr : widget.storeReviewReplyStatus! && widget.isGiveReply ? 'review_reply'.tr : 'update_reply'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 17, height: 1.15, color: t.text)),

          Text('# ${widget.review.reviewId}', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(color: t.textMuted, fontSize: 12.5, height: 1.2)),

        ]),
      ),
      body: GetBuilder<StoreController>(builder: (storeController) {
        return Column(children: [

          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: t.card, borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  Row(children: [

                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: CustomImageWidget(
                        image: '${widget.review.itemImageFullUrl}',
                        height: 60, width: 60, fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                        Text(widget.review.itemName ?? '', style: robotoBold.copyWith(fontSize: 15.5, color: t.text), overflow: TextOverflow.ellipsis, maxLines: 2),
                        const SizedBox(height: 6),

                        RatingBarWidget(rating: widget.review.rating?.toDouble(), ratingCount: null, size: 20),
                      ]),
                    ),

                  ]),
                  const SizedBox(height: 14),
                  Divider(height: 0, color: t.divider),
                  const SizedBox(height: 14),

                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      widget.review.comment ?? '',
                      style: robotoRegular.copyWith(fontSize: 14.5, height: 1.45, color: t.text),
                      maxLines: _isExpanded ? null : 3,
                      overflow: _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                    ),

                    LayoutBuilder(
                      builder: (context, constraints) {
                        final textSpan = TextSpan(text: widget.review.comment ?? '', style: robotoRegular.copyWith(fontSize: 14.5, height: 1.45));
                        final textPainter = TextPainter(
                          text: textSpan,
                          maxLines: 3,
                          textDirection: TextDirection.ltr,
                        )..layout(maxWidth: constraints.maxWidth);

                        if (!textPainter.didExceedMaxLines) return const SizedBox();

                        return GestureDetector(
                          onTap: () => setState(() => _isExpanded = !_isExpanded),
                          child: Padding(
                            padding: const EdgeInsets.only(top: Dimensions.paddingSizeExtraSmall),
                            child: Text(
                              _isExpanded ? 'view_less'.tr : 'view_more'.tr,
                              style: robotoBold.copyWith(color: t.brandDark, fontSize: Dimensions.fontSizeSmall),
                            ),
                          ),
                        );
                      },
                    ),
                  ]),

                    ]),
                  ),

                  const SizedBox(height: 18),

                  widget.storeReviewReplyStatus! ? widget.isGiveReply ? CustomTextFieldWidget(
                    controller: _replyController,
                    hintText: 'write_your_reply_here'.tr,
                    showLabelText: false,
                    borderColor: t.neutralTileBorder,
                    maxLines: 4,
                  ) : Container(
                    width: context.width,
                    constraints: const BoxConstraints(minHeight: 80),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: t.tileBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: t.tileBorder),
                    ),
                    child: Text(widget.review.reply ?? '', style: robotoRegular.copyWith(fontSize: 14.5, height: 1.45, color: t.text), maxLines: 8, overflow: TextOverflow.ellipsis),
                  ) : const SizedBox(),

                ]),
              ),
            ),
          ),

          widget.storeReviewReplyStatus! ? Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: t.card, border: Border(top: BorderSide(color: t.cardBorder))),
            child: !storeController.isLoading ? CustomButtonWidget(
              onPressed: () {
                if(widget.isGiveReply) {
                  storeController.updateReply(widget.review.id!, _replyController.text);
                }else {
                  Get.offNamed(RouteHelper.getReviewReplyRoute(isGiveReply: true, review: widget.review, storeReviewReplyStatus: Get.find<SplashController>().configModel!.storeReviewReply!));
                }
              },
              buttonText: widget.isGiveReply ? 'send_reply'.tr : 'update_review'.tr,
            ) : const SizedBox(height: 52, child: Center(child: CircularProgressIndicator())),
          ) : const SizedBox(),

        ]);
      }),
    );
  }
}
