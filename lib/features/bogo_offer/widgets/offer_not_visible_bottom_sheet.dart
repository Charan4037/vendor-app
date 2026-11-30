import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// Shown for an approved BOGO offer the customer app is still holding back, listing
/// the server's reasons so the vendor knows what to fix rather than assuming a bug.
class OfferNotVisibleBottomSheet extends StatelessWidget {
  final List<String> reasons;
  const OfferNotVisibleBottomSheet({super.key, required this.reasons});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return OfferSheetFrame(
      onClose: () => Get.back(),
      footer: CustomButtonWidget(
        buttonText: 'okay'.tr,
        onPressed: () => Get.back(),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [

        const OfferBubble(image: Images.warning),
        const SizedBox(height: 18),

        AppDialogTexts(
          title: 'offer_not_visible_to_customers'.tr,
          description: 'this_bogo_offer_is_approved_but_customers_can_not_see_or_order_it_right_now'.tr,
        ),

        if(reasons.isNotEmpty) ...[
          const SizedBox(height: 18),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: t.badgeWarnBg.withValues(alpha: t.dark ? 1 : 0.6),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: t.planAccent.withValues(alpha: t.dark ? 0.4 : 0.55)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              Text(
                'reasons_the_bogo_offer_is_on_hold'.tr,
                style: robotoBold.copyWith(fontSize: 14.5, color: t.badgeWarnText),
              ),
              const SizedBox(height: 10),

              ...reasons.map((reason) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  Padding(
                    padding: const EdgeInsets.only(top: 7, right: 10),
                    child: Container(
                      height: 5, width: 5,
                      decoration: BoxDecoration(color: t.badgeWarnText, shape: BoxShape.circle),
                    ),
                  ),

                  Expanded(child: Text(
                    reason,
                    style: robotoMedium.copyWith(fontSize: 14, height: 1.4, color: t.badgeWarnText),
                  )),

                ]),
              )),

            ]),
          ),
        ],
        const SizedBox(height: 16),

        Text(
          'the_bogo_offer_returns_to_the_customer_app_automatically_once_these_are_resolved'.tr,
          textAlign: TextAlign.center,
          style: robotoRegular.copyWith(fontSize: 13.5, height: 1.45, color: t.textMuted),
        ),

      ]),
    );
  }
}
