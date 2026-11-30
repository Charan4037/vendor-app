import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/features/auth/widgets/flow_widgets.dart';
import 'package:sixam_mart_store/features/business/controllers/business_controller.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/util/styles.dart';

class BusinessPaymentMethodBottomSheetWidget extends StatefulWidget {
  const BusinessPaymentMethodBottomSheetWidget({super.key});

  @override
  State<BusinessPaymentMethodBottomSheetWidget> createState() => _PaymentMethodBottomSheetState();
}

class _PaymentMethodBottomSheetState extends State<BusinessPaymentMethodBottomSheetWidget> {

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 550, maxHeight: MediaQuery.of(context).size.height * 0.9),
        child: GetBuilder<BusinessController>(builder: (businessController) {
          return FlowSheet(
            child: Column(mainAxisSize: MainAxisSize.min, children: [

              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Align(alignment: Alignment.center, child: Text('payment_method'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 20, color: t.text))),
                      const SizedBox(height: 18),

                      Text('pay_via_online'.tr, style: robotoBold.copyWith(fontSize: 16, color: t.text)),
                      const SizedBox(height: 2),
                      Text(
                        'faster_and_secure_way_to_pay_bill'.tr,
                        style: robotoRegular.copyWith(fontSize: 13.5, height: 1.35, color: t.textMuted),
                      ),
                      const SizedBox(height: 12),

                      ListView.builder(
                          itemCount: Get.find<SplashController>().configModel!.activePaymentMethodList!.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          itemBuilder: (context, index){
                            bool isSelected = businessController.paymentIndex == 1 && Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWay! == businessController.digitalPaymentName;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: FlowChoiceTile(
                                selected: isSelected,
                                onTap: (){
                                  businessController.setPaymentIndex(1);
                                  businessController.changeDigitalPaymentName(Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWay!);
                                },
                                child: Row(children: [
                                  CustomImageWidget(
                                    height: 24, width: 40, fit: BoxFit.contain,
                                    image: '${Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWayImageFullUrl}',
                                  ),
                                  const SizedBox(width: 10),

                                  Expanded(child: Text(
                                    Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWayTitle ?? '',
                                    maxLines: 2, overflow: TextOverflow.ellipsis,
                                    style: robotoMedium.copyWith(fontSize: 15, height: 1.25, color: isSelected ? t.brandDark : t.text),
                                  )),
                                ]),
                              ),
                            );
                          }),

                    ],
                  ),
                ),
              ),

              FlowActionBar(
                child: FlowButton(
                  label: 'select'.tr,
                  onPressed: () => Get.back(),
                ),
              ),
            ]),
          );
        }),
      ),
    );
  }
}
