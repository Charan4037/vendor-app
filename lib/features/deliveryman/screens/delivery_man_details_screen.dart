import 'package:sixam_mart_store/features/deliveryman/controllers/deliveryman_controller.dart';
import 'package:sixam_mart_store/features/deliveryman/domain/models/delivery_man_model.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/features/deliveryman/widgets/amount_card_widget.dart';
import 'package:sixam_mart_store/common/widgets/rating_bar_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/store/domain/models/review_model.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DeliveryManDetailsScreen extends StatelessWidget {
  final DeliveryManModel deliveryMan;
  const DeliveryManDetailsScreen({super.key, required this.deliveryMan});

  @override
  Widget build(BuildContext context) {
    Get.find<DeliveryManController>().setSuspended(!deliveryMan.status!);
    Get.find<DeliveryManController>().getDeliveryManReviewList(deliveryMan.id);

    final ProfileTokens t = ProfileTokens.of(context);
    final bool online = deliveryMan.active == 1;
    final Color statusColor = online ? (t.dark ? const Color(0xFF5FD08D) : const Color(0xFF1F7A45)) : t.danger;

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: 'delivery_man_details'.tr),
      body: GetBuilder<DeliveryManController>(builder: (dmController) {
        return Column(children: [

          Expanded(child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            physics: const BouncingScrollPhysics(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: t.card, borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
                ),
                child: Row(children: [
                  Container(
                    decoration: BoxDecoration(border: Border.all(color: statusColor, width: 2.5), shape: BoxShape.circle),
                    padding: const EdgeInsets.all(3),
                    child: ClipOval(child: CustomImageWidget(
                      image: '${deliveryMan.imageFullUrl}',
                      height: 68, width: 68, fit: BoxFit.cover,
                    )),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      '${deliveryMan.fName} ${deliveryMan.lName}', style: robotoBold.copyWith(fontSize: 18, height: 1.2, color: t.text),
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: statusColor.withValues(alpha: 0.35)),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Container(height: 7, width: 7, decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
                        const SizedBox(width: 5),
                        Flexible(child: Text(
                          online ? 'online'.tr : 'offline'.tr, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: robotoBold.copyWith(fontSize: 11.5, color: statusColor),
                        )),
                      ]),
                    ),
                    const SizedBox(height: 8),
                    Row(children: [
                      const Icon(Icons.star_rounded, color: Color(0xFFF5A623), size: 20),
                      const SizedBox(width: 3),
                      Text(deliveryMan.avgRating!.toStringAsFixed(1), style: robotoBold.copyWith(color: t.text)),
                      const SizedBox(width: 8),
                      Flexible(child: Text(
                        '${deliveryMan.ratingCount} ${'ratings'.tr}', maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: robotoRegular.copyWith(fontSize: 13, color: t.textMuted),
                      )),
                    ]),
                  ])),
                ]),
              ),
              const SizedBox(height: 14),

              IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                AmountCardWidget(
                  title: 'total_delivered_order'.tr,
                  value: deliveryMan.ordersCount.toString(),
                  color: const Color(0xFF377DFF),
                  icon: Icons.local_shipping_rounded,
                ),
                const SizedBox(width: 12),
                AmountCardWidget(
                  title: 'cash_in_hand'.tr,
                  value: PriceConverterHelper.convertPrice(deliveryMan.cashInHands),
                  color: const Color(0xFF132144),
                  icon: Icons.payments_rounded,
                ),
              ])),
              const SizedBox(height: 22),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('reviews'.tr, style: robotoBold.copyWith(fontSize: 17, color: t.text)),
                  const SizedBox(height: 12),
                  dmController.dmReviewList != null ? dmController.dmReviewList!.isNotEmpty ? ListView.separated(
                    itemCount: dmController.dmReviewList!.length,
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) => _DmReviewTile(review: dmController.dmReviewList![index]),
                  ) : Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Center(child: Column(children: [
                      Container(
                        height: 72, width: 72,
                        decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
                        child: Icon(Icons.rate_review_outlined, size: 32, color: t.brandDark),
                      ),
                      const SizedBox(height: 14),
                      Text('no_review_found'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 15.5, color: t.text)),
                    ])),
                  ) : const Padding(
                    padding: EdgeInsets.only(top: Dimensions.paddingSizeLarge),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              ),

            ]),
          )),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: t.card, border: Border(top: BorderSide(color: t.cardBorder))),
            child: SafeArea(top: false, child: CustomButtonWidget(
              onPressed: () {
                Get.dialog(ConfirmationDialogWidget(
                  icon: Images.warning,
                  description: dmController.isSuspended ? 'are_you_sure_want_to_un_suspend_this_delivery_man'.tr
                      : 'are_you_sure_want_to_suspend_this_delivery_man'.tr,
                  onYesPressed: () => dmController.toggleSuspension(deliveryMan.id),
                ));
              },
              buttonText: dmController.isSuspended ? 'un_suspend_this_delivery_man'.tr : 'suspend_this_delivery_man'.tr,
              color: dmController.isSuspended ? t.brand : (t.dark ? const Color(0xFFD64545) : t.danger),
            )),
          ),

        ]);
      }),
    );
  }
}

/// One customer review of the delivery man, in a soft card.
class _DmReviewTile extends StatelessWidget {
  final ReviewModel review;
  const _DmReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Text(
          review.customer != null ? '${review.customer!.fName} ${review.customer!.lName}' : 'customer_not_found'.tr,
          maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15, color: t.text),
        ),
        const SizedBox(height: 6),

        Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 10, runSpacing: 4, children: [
          RatingBarWidget(rating: review.rating!.toDouble(), ratingCount: null),
          Text(
            DateConverterHelper.convertDateToDate(review.createdAt!),
            style: robotoRegular.copyWith(color: t.textMuted, fontSize: 12.5),
          ),
        ]),

        if((review.comment ?? '').isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(review.comment!, style: robotoRegular.copyWith(color: t.textSecondary, fontSize: 13.5, height: 1.4)),
        ],

      ]),
    );
  }
}
