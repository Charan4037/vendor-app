import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/payment/controllers/payment_controller.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';

class PaymentMethodBottomSheetWidget extends StatefulWidget {
  final bool isWalletPayment;
  const PaymentMethodBottomSheetWidget({super.key, this.isWalletPayment = false});

  @override
  State<PaymentMethodBottomSheetWidget> createState() => _PaymentMethodBottomSheetWidgetState();
}

class _PaymentMethodBottomSheetWidgetState extends State<PaymentMethodBottomSheetWidget> {
  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      padding: const EdgeInsets.only(top: 10, left: 20, right: 20),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: GetBuilder<PaymentController>(builder: (paymentController) {
        return Column(mainAxisSize: MainAxisSize.min, children: [

          Container(
            height: 4, width: 40,
            decoration: BoxDecoration(
              color: t.neutralTileBorder,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 16),

          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            Align(alignment: Alignment.center, child: Text('payment_method'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 19, color: t.text))),
            const SizedBox(height: 14),

            Text.rich(
              TextSpan(children: [
                TextSpan(text: 'pay_via_online'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.text)),
                TextSpan(
                  text: '  (${'faster_and_secure_way_to_pay_bill'.tr})',
                  style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: t.textMuted),
                ),
              ]),
              maxLines: 3, overflow: TextOverflow.ellipsis,
            ),

          ]),

          const SizedBox(height: 14),

          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ListView.builder(
                itemCount: Get.find<SplashController>().configModel!.activePaymentMethodList!.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index){
                  bool isSelected = paymentController.paymentIndex == 1 && Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWay! == paymentController.digitalPaymentName;
                  return InkWell(
                    onTap: (){
                      paymentController.setPaymentIndex(1);
                      paymentController.changeDigitalPaymentName(Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWay!);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? t.tileBg : t.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isSelected ? t.brand : t.neutralTileBorder, width: isSelected ? 1.5 : 1),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                      child: Row(children: [
                        Container(
                          height: 22, width: 22,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle, color: isSelected ? t.brand : Colors.transparent,
                              border: Border.all(color: isSelected ? t.brand : t.neutralTileBorder, width: 1.5)
                          ),
                          child: isSelected ? const Icon(Icons.check_rounded, color: Colors.white, size: 15) : null,
                        ),
                        const SizedBox(width: 12),

                        Expanded(child: Text(
                          Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWayTitle!,
                          maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.text),
                        )),
                        const SizedBox(width: 10),

                        CustomImageWidget(
                          height: 20, fit: BoxFit.contain,
                          image: '${Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWayImageFullUrl}',
                        ),

                      ]),
                    ),
                  );
                },
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: CustomButtonWidget(
                buttonText: 'select'.tr,
                onPressed: () {
                  if(widget.isWalletPayment) {
                    double amount = Get.find<ProfileController>().profileModel!.cashInHands!;
                    Get.find<PaymentController>().makeCollectCashPayment(amount, Get.find<PaymentController>().digitalPaymentName!);
                  }else {
                    Get.back();
                  }
                }
              ),
            ),
          ),

        ]);
      }),
    );
  }
}
