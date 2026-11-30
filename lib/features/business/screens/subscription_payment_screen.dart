import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/features/business/controllers/business_controller.dart';
import 'package:sixam_mart_store/features/business/widgets/payment_cart_widget.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/helper/responsive_helper.dart';
import 'package:sixam_mart_store/features/auth/widgets/flow_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

class SubscriptionPaymentScreen extends StatefulWidget {
  final int storeId;
  final int packageId;
  const SubscriptionPaymentScreen({super.key, required this.storeId, required this.packageId});

  @override
  State<SubscriptionPaymentScreen> createState() => _SubscriptionPaymentScreenState();
}

class _SubscriptionPaymentScreenState extends State<SubscriptionPaymentScreen> {

  bool canBack = false;

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<BusinessController>(builder: (businessController) {
      return PopScope(
        canPop: Navigator.canPop(context),
        onPopInvokedWithResult: (didPop, result) async{
          if(canBack) {
          }else {
            _showBackPressedDialogue('your_business_plan_not_setup_yet'.tr);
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
                    'you_are_one_step_away_choose_your_business_plan'.tr,
                    style: robotoRegular.copyWith(fontSize: 14, height: 1.35, color: t.textMuted),
                  ),
                  const SizedBox(height: 14),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(backgroundColor: t.tileBg, color: t.brand, minHeight: 6, value: 0.75),
                  ),
                ]),
              )),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  Get.find<SplashController>().configModel!.subscriptionFreeTrialStatus! ? PaymentCartWidget(
                    title: '${'continue_with'.tr} ${Get.find<SplashController>().configModel!.subscriptionFreeTrialDays} '
                        '${Get.find<SplashController>().configModel!.subscriptionFreeTrialType} ${'days_free_trial'.tr}',
                    index: 0,
                    onTap: () {
                      businessController.setPaymentIndex(0);
                    },
                  ) : const SizedBox(),

                  SizedBox(height: Get.find<SplashController>().configModel!.subscriptionFreeTrialStatus! ? 24 : 0),

                  Text('${'pay_via_online'.tr} ', style: robotoBold.copyWith(fontSize: 17, color: t.text)),
                  const SizedBox(height: 2),
                  Text(
                    'faster_and_secure_way_to_pay_bill'.tr,
                    style: robotoRegular.copyWith(fontSize: 13.5, height: 1.35, color: t.textMuted),
                  ),
                  const SizedBox(height: 12),

                  GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: ResponsiveHelper.isTab(context) ? 2 : 1,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 66,
                    ),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: Get.find<SplashController>().configModel!.activePaymentMethodList!.length,
                    itemBuilder: (context, index) {
                      bool isSelected = businessController.paymentIndex == 1 && Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWay! == businessController.digitalPaymentName;

                      return FlowChoiceTile(
                        selected: isSelected,
                        onTap: (){
                          businessController.setPaymentIndex(1);
                          businessController.changeDigitalPaymentName(Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWay);
                        },
                        trailing: CustomImageWidget(
                          height: 36, width: 50, fit: BoxFit.contain,
                          image: '${Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWayImageFullUrl}',
                        ),
                        child: Text(
                          Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWayTitle!,
                          maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: robotoMedium.copyWith(fontSize: 15, height: 1.25, color: isSelected ? t.brandDark : t.text),
                        ),
                      );
                    },
                  ),

                ]))),
              ),
            ),

            GetBuilder<BusinessController>(builder: (busController) {
              return FlowActionBar(
                child: !busController.isLoading ? CustomButtonWidget(
                  buttonText: 'confirm'.tr,
                  onPressed: () {
                    busController.submitBusinessPlan(storeId: widget.storeId, packageId: widget.packageId);
                  },
                ) : SizedBox(height: 52, child: Center(child: CircularProgressIndicator(color: t.brand))),
              );
            }),

          ]),
        ),
      );
    });
  }

  void _showBackPressedDialogue(String title){
    Get.dialog(ConfirmationDialogWidget(icon: Images.support,
      title: title,
      description: 'are_you_sure_to_go_back'.tr, isLogOut: true,
      onYesPressed: () {
        if(Get.isDialogOpen!){
          Get.back();
        }
        Get.back();
      },
    ), useSafeArea: false);
  }
}
