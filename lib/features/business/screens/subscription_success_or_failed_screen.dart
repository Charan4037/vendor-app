import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/auth/widgets/flow_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

class SubscriptionSuccessOrFailedScreen extends StatefulWidget {
  final bool success;
  final bool fromSubscription;
  final int? storeId;
  final int? packageId;
  const SubscriptionSuccessOrFailedScreen({super.key, required this.success, required this.fromSubscription, this.storeId, this.packageId});

  @override
  State<SubscriptionSuccessOrFailedScreen> createState() => _SubscriptionSuccessOrFailedScreenState();
}

class _SubscriptionSuccessOrFailedScreenState extends State<SubscriptionSuccessOrFailedScreen> {
  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color bubbleBg = widget.success ? t.tileBg : t.danger.withValues(alpha: t.dark ? 0.16 : 0.08);
    final Color bubbleBorder = widget.success ? t.tileBorder : t.dangerBorder;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async{
        if(widget.success) {
          Get.find<AuthController>().saveIsStoreRegistrationSharedPref(true);
          Get.offAllNamed(RouteHelper.getSignInRoute());
        } else {
          Get.offAllNamed(RouteHelper.getSubscriptionPaymentRoute(storeId: widget.storeId, packageId: widget.packageId));
        }
      },
      child: Scaffold(
        backgroundColor: t.page,
        body: Column(children: [

          Container(
            width: double.infinity,
            decoration: BoxDecoration(color: t.card, border: Border(bottom: BorderSide(color: t.cardBorder))),
            child: SafeArea(bottom: false, child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                Text('vendor_registration'.tr, style: robotoBold.copyWith(fontSize: 21, height: 1.2, color: t.text)),
                const SizedBox(height: 4),

                Text(
                  widget.success ? 'registration_success'.tr : 'transaction_failed'.tr,
                  style: robotoRegular.copyWith(fontSize: 14, height: 1.35, color: t.textMuted),
                ),
                const SizedBox(height: 14),

                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    backgroundColor: t.tileBg, color: widget.success ? t.brand : t.danger, minHeight: 6,
                    value: widget.success ? 1 : 0.75,
                  ),
                ),

              ]),
            )),
          ),

          Expanded(
            child: Center(child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: FlowCard(
                  radius: 22,
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [

                    Container(
                      height: 124, width: 124, alignment: Alignment.center,
                      decoration: BoxDecoration(color: bubbleBg, shape: BoxShape.circle, border: Border.all(color: bubbleBorder)),
                      child: CustomAssetImageWidget(widget.success ? Images.checkGif : Images.cancelGif, height: 80),
                    ),
                    const SizedBox(height: 20),

                    Text(
                      widget.success ? '${'congratulations'.tr}!' : '${'transaction_failed'.tr}!',
                      textAlign: TextAlign.center,
                      style: robotoBold.copyWith(fontSize: 23, height: 1.25, color: t.text),
                    ),
                    const SizedBox(height: 10),

                    Text(
                      widget.success
                          ? (widget.fromSubscription ? 'subscription_success_message'.tr : 'commission_base_success_message'.tr)
                          : 'sorry_your_transaction_can_not_be_completed_please_choose_another_payment_method_or_try_again'.tr,
                      textAlign: TextAlign.center,
                      style: robotoRegular.copyWith(fontSize: 14.5, height: 1.55, color: t.textMuted),
                    ),

                  ]),
                ),
              ),
            )),
          ),

          FlowActionBar(
            child: CustomButtonWidget(
              buttonText: widget.success ? 'continue_to_home_page'.tr : 'try_again'.tr,
              onPressed: () {
                if(widget.success) {
                  Get.find<AuthController>().saveIsStoreRegistrationSharedPref(true);
                  Get.offAllNamed(RouteHelper.getSignInRoute());
                } else {
                  Get.offAllNamed(RouteHelper.getSubscriptionPaymentRoute(storeId: widget.storeId, packageId: widget.packageId));
                }
              },
            ),
          ),

        ]),
      ),
    );
  }
}
