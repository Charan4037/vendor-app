import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';

class PaymentSuccessfulScreen extends StatefulWidget {
  final bool success;
  final bool isWalletPayment;
  const PaymentSuccessfulScreen({super.key, required this.success, required this.isWalletPayment});

  @override
  State<PaymentSuccessfulScreen> createState() => _PaymentSuccessfulScreenState();
}

class _PaymentSuccessfulScreenState extends State<PaymentSuccessfulScreen> {

  @override
  void initState() {
    _loadTrialWidgetShow();
    super.initState();
  }

  Future<void> _loadTrialWidgetShow() async {
    await Get.find<ProfileController>().trialWidgetShow(route: RouteHelper.success);
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color tone = widget.success ? (t.dark ? const Color(0xFF5FD08D) : const Color(0xFF1F7A45)) : t.danger;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        Get.find<ProfileController>().trialWidgetShow(route: '');
      },
      child: Scaffold(
        backgroundColor: t.page,

        appBar: const CustomAppBarWidget(title: '', isBackButtonExist: false),

        body: SafeArea(child: Center(child: SingleChildScrollView(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [

          Container(
            height: 132, width: 132, alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.12), shape: BoxShape.circle,
              border: Border.all(color: tone.withValues(alpha: 0.35), width: 1.5),
            ),
            child: Image.asset(widget.success ? Images.checked : Images.warning, width: 64, height: 64, color: tone),
          ),
          const SizedBox(height: Dimensions.paddingSizeLarge),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              widget.success ? 'your_payment_is_successfully_placed'.tr : 'your_payment_is_not_done'.tr,
              textAlign: TextAlign.center,
              style: robotoBold.copyWith(fontSize: 19, height: 1.3, color: t.text),
            ),
          ),

          const SizedBox(height: 30),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: CustomButtonWidget(buttonText: 'okay'.tr, onPressed: () {

              Get.find<ProfileController>().trialWidgetShow(route: '');

              if(widget.isWalletPayment) {
                Get.offAllNamed(RouteHelper.getInitialRoute());
              }else {
                Get.offAllNamed(RouteHelper.getSignInRoute());
              }
            }),
          ),

        ])))),

      ),
    );
  }
}
