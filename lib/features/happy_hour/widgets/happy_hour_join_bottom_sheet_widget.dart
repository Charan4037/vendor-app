import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/happy_hour/domain/models/happy_hour_model.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Confirmation sheet shown before the store joins or approves a happy
/// hour, spelling out what joining costs them.
class HappyHourJoinBottomSheetWidget extends StatelessWidget {
  final HappyHourModel happyHourModel;
  final Function()? onConfirm;
  const HappyHourJoinBottomSheetWidget({super.key, required this.happyHourModel, this.onConfirm});

  static Future<T?> show<T>({required HappyHourModel happyHourModel, Function()? onConfirm}) {
    return showModalBottomSheet<T>(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HappyHourJoinBottomSheetWidget(happyHourModel: happyHourModel, onConfirm: onConfirm),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return OfferSheetFrame(
      onClose: () => Get.back(),
      footer: OfferButtonRow(
        secondary: CustomButtonWidget(
          buttonText: 'reset'.tr,
          color: t.neutralTileBg,
          textColor: t.text,
          isBorder: true,
          borderColor: t.neutralTileBorder,
          onPressed: () => Get.back(),
        ),
        primary: CustomButtonWidget(
          buttonText: 'okay'.tr,
          onPressed: () {
            Get.back();
            onConfirm?.call();
          },
        ),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [

        const OfferBubble(image: Images.warning),
        const SizedBox(height: 18),

        Text(
          'join_happy_hour_campaign'.tr, textAlign: TextAlign.center,
          style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: t.text),
        ),
        const SizedBox(height: 16),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.neutralTileBorder)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            _buildBullet(t, 'happy_hour_replaces_other_offers'.tr),
            const SizedBox(height: 10),

            _buildBullet(t, 'pro_member_discount_will_stay'.tr),
            const SizedBox(height: 14),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: t.badgeWarnBg.withValues(alpha: t.dark ? 1 : 0.6),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: t.planAccent.withValues(alpha: t.dark ? 0.4 : 0.55)),
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

                Icon(Icons.info_outline_rounded, size: 18, color: t.badgeWarnText),
                const SizedBox(width: 8),

                Expanded(child: Text(
                  'you_will_bear_full_happy_hour_cost'.tr,
                  style: robotoMedium.copyWith(fontSize: 13.5, height: 1.4, color: t.badgeWarnText),
                )),

              ]),
            ),

          ]),
        ),

      ]),
    );
  }

  Widget _buildBullet(ProfileTokens t, String text) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

      Padding(
        padding: const EdgeInsets.only(top: 7),
        child: Container(
          height: 6, width: 6,
          decoration: BoxDecoration(color: t.brand, shape: BoxShape.circle),
        ),
      ),
      const SizedBox(width: 10),

      Expanded(child: Text(
        text,
        style: robotoRegular.copyWith(fontSize: 14, height: 1.45, color: t.textSecondary),
      )),

    ]);
  }
}
