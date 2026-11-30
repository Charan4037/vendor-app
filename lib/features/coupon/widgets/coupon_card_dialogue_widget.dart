import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/features/coupon/controllers/coupon_controller.dart';
import 'package:sixam_mart_store/features/coupon/domain/models/coupon_body_model.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_loader_widget.dart';
import 'package:sixam_mart_store/features/coupon/screens/add_coupon_screen.dart';
import 'package:dotted_border/dotted_border.dart';

/// The coupon sheet: its picture, name and dates, the on / off switch and delete, the discount and the code (tap to copy), the
/// numbers (uses, limits, minimum order) and the Cancel / Edit buttons.
class CouponCardDialogueWidget extends StatelessWidget {
  final CouponBodyModel couponBody;
  final int index;
  const CouponCardDialogueWidget({super.key, required this.couponBody, required this.index});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: OfferSheetFrame(
          footer: GetBuilder<CouponController>(
            builder: (couponController) {
              return OfferButtonRow(
                secondary: CustomButtonWidget(
                  onPressed: () {
                    Get.back();
                  },
                  buttonText: 'cancel'.tr,
                  color: t.neutralTileBg,
                  textColor: t.text,
                  isBorder: true,
                  borderColor: t.neutralTileBorder,
                ),
                primary: CustomButtonWidget(
                  onPressed: () {
                    Get.back();
                    Get.dialog(const CustomLoaderWidget());
                    couponController.getCouponDetails(couponController.coupons![index].id!).then((couponDetails) {
                      Get.back();
                      if(couponDetails != null) {
                        Get.to(() => AddCouponScreen(coupon: couponDetails));
                      }
                    });
                  },
                  buttonText: 'edit'.tr,
                ),
              );
            }
          ),
          child: GetBuilder<CouponController>(builder: (couponController) {
            return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [

              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                OfferIconTile(size: 56, child: Image.asset(couponBody.discountType == 'percent' ? Images.fire : Images.cashIcon, height: 32, width: 32)),
                const SizedBox(width: 14),

                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    '${couponBody.title}', maxLines: 2, overflow: TextOverflow.ellipsis, textDirection: TextDirection.ltr,
                    style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: t.text),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${DateConverterHelper.stringToLocalDateOnly(couponBody.startDate!)} - ${DateConverterHelper.stringToLocalDateOnly(couponBody.expireDate!)}',
                    style: robotoMedium.copyWith(fontSize: 13, color: t.textMuted),
                  ),
                ])),

                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Get.back(),
                  child: Padding(padding: const EdgeInsets.all(4), child: Icon(Icons.close_rounded, color: t.textMuted, size: 22)),
                ),
              ]),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.neutralTileBorder)),
                child: Row(children: [
                  Text('status'.tr, style: robotoBold.copyWith(fontSize: 14, color: t.text)),
                  const SizedBox(width: 6),
                  Transform.scale(
                    scale: 0.8,
                    child: CupertinoSwitch(
                      activeTrackColor: t.brand,
                      value: couponController.coupons![index].status == 1 ? true : false,
                      onChanged: (bool status){
                        couponController.changeStatus(couponController.coupons![index].id, status).then((success) {
                          if(success){
                            couponController.getCouponList();
                          }
                        });
                      },
                    ),
                  ),
                  const Spacer(),

                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Get.back();
                      Get.dialog(ConfirmationDialogWidget(
                        icon: Images.warning, title: 'are_you_sure_to_delete'.tr, description: 'you_want_to_delete_this_coupon'.tr,
                        onYesPressed: () {
                          couponController.deleteCoupon(couponBody.id);
                        },
                      ), barrierDismissible: false);
                    },
                    child: OfferSquareIcon(
                      icon: CupertinoIcons.trash, size: 40, iconSize: 19, color: t.danger,
                      background: t.dark ? t.danger.withValues(alpha: 0.16) : const Color(0xFFFEF2F2), border: t.dangerBorder,
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 14),

              IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(color: t.tileBg, border: Border.all(color: t.tileBorder), borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.all(12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('discount'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted)),
                      const SizedBox(height: 4),

                      Text('${'${couponBody.couponType == 'free_delivery' ? 'free_delivery'.tr : couponBody.discountType != 'percent' ?
                      PriceConverterHelper.convertPrice(double.parse(couponBody.discount.toString())) :
                      couponBody.discountText}'} ${couponBody.couponType == 'free_delivery' ? '' : couponBody.discountType == 'percent' ? '% ' : ''}'
                          '${couponBody.couponType == 'free_delivery' ? '' : 'off'.tr}',
                        maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: robotoBold.copyWith(fontSize: 16, color: t.brandDark), textDirection: TextDirection.ltr,
                      ),
                    ]),
                  ),
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: DottedBorder(
                    options: RoundedRectDottedBorderOptions(
                      color: t.neutralTileBorder,
                      strokeWidth: 1.2,
                      strokeCap: StrokeCap.butt,
                      dashPattern: const [5, 4],
                      padding: const EdgeInsets.all(0),
                      radius: const Radius.circular(16),
                    ),
                    child: Container(
                      decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('coupon_code'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted)),
                            const SizedBox(height: 4),

                            Text(
                              '${couponBody.code}',
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: robotoBold.copyWith(fontSize: 16, color: t.text), textDirection: TextDirection.ltr,
                            ),
                          ]),
                        ),

                        GestureDetector(
                          onTap: (){
                            Clipboard.setData(ClipboardData(text: couponBody.code!)).then((value) {
                              showCustomSnackBar('coupon_code_copied'.tr, isError: false);
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Icon(Icons.copy_rounded, color: t.brand, size: 20),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
              ])),
              const SizedBox(height: 14),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: t.card, border: Border.all(color: t.cardBorder), borderRadius: BorderRadius.circular(16)),
                child: Column(children: [
                  OfferInfoRow(label: 'total_user'.tr, value: '${couponBody.totalUses??0}'),
                  OfferInfoRow(label: 'limit_for_same_user'.tr, value: '${couponBody.limit??0}'),
                  OfferInfoRow(label: 'maximum_discount'.tr, value: PriceConverterHelper.convertPrice(double.parse(couponBody.maxDiscount.toString())), valueDirection: TextDirection.ltr),
                  OfferInfoRow(label: 'minimum_order_amount'.tr, value: PriceConverterHelper.convertPrice(double.parse(couponBody.minPurchase.toString())), valueDirection: TextDirection.ltr, showDivider: false),
                ]),
              ),

            ]);
          }),
        ),
    );
  }
}
