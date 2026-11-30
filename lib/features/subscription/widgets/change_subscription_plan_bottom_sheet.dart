import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/business/domain/models/package_model.dart';
import 'package:sixam_mart_store/features/business/widgets/package_card_widget.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/subscription/controllers/subscription_controller.dart';
import 'package:sixam_mart_store/features/subscription/widgets/renew_subscription_plan_bottom_sheet.dart';
import 'package:sixam_mart_store/features/subscription/widgets/subscription_dialog_widget.dart';
import 'package:sixam_mart_store/features/auth/widgets/flow_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

class ChangeSubscriptionPlanBottomSheet extends StatefulWidget {
  final bool businessIsCommission;
  const ChangeSubscriptionPlanBottomSheet({super.key, required this.businessIsCommission});

  @override
  State<ChangeSubscriptionPlanBottomSheet> createState() => _ChangeSubscriptionPlanBottomSheetState();
}

class _ChangeSubscriptionPlanBottomSheetState extends State<ChangeSubscriptionPlanBottomSheet> {

  SwiperController swiperController = SwiperController();
  int activePackageIndex = -1;
  bool isFirstTime = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_){
      _fetchPackages();
    });
  }

  Future<void> _fetchPackages() async {
    if(Get.find<SubscriptionController>().packageList == null) {
      isFirstTime = true;
    }
    await Get.find<SubscriptionController>().getPackageList().then((value) {
      if(Get.find<SubscriptionController>().packageList!.isNotEmpty){
        Future.delayed(Duration(seconds: isFirstTime ? 1 : 0), () {
          swiperController.move(activePackageIndex);
        });
      }
    });
    Get.find<SubscriptionController>().initializeRenew();
  }


  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<SubscriptionController>(builder: (subscriptionController) {

      bool businessIsCommission = subscriptionController.profileModel!.stores!.storeBusinessModel == 'commission';
      bool businessIsUnsubscribed = subscriptionController.profileModel!.stores!.storeBusinessModel == 'unsubscribed';
      bool businessIsNone = subscriptionController.profileModel!.stores!.storeBusinessModel == 'none';
      bool isRentalModule = Get.find<AuthController>().getModuleType() == 'rental';

      if(subscriptionController.packageList != null){
        for (var element in subscriptionController.packageList!) {
          if(subscriptionController.profileModel!.subscription != null){
            if(subscriptionController.profileModel!.subscription!.package!.id == element.id){
              activePackageIndex = subscriptionController.packageList!.indexOf(element);
              if (kDebugMode) {
                print('active package : $activePackageIndex');
              }
            }
          }
        }
      }

      return  subscriptionController.packageList != null ? FlowSheet(
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [

          const SizedBox(height: 12),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              (businessIsNone || (businessIsUnsubscribed && (subscriptionController.profileModel?.subscription == null))) ? 'chose_a_business'.tr : 'change_subscription_plan'.tr,
              textAlign: TextAlign.center,
              style: robotoBold.copyWith(fontSize: 20, height: 1.25, color: t.text),
            ),
          ),
          const SizedBox(height: 6),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              (businessIsNone || (businessIsUnsubscribed && (subscriptionController.profileModel?.subscription == null))) ? 'chose_a_business_plan_to_get_better_experience'.tr : 'renew_or_shift_your_plan_to_get_better_experience'.tr,
              textAlign: TextAlign.center,
              style: robotoRegular.copyWith(fontSize: 14, height: 1.4, color: t.textMuted),
            ),
          ),
          const SizedBox(height: 12),

           SizedBox(
             height: 500,
             child: subscriptionController.packageList!.isNotEmpty ? Swiper(
               itemCount: subscriptionController.packageList!.length,
               viewportFraction: 0.60,
               controller: swiperController,
               onIndexChanged: (index) {
                 subscriptionController.selectSubscriptionCard(index);
                 subscriptionController.activePackage(activePackageIndex == index);
               },
               itemBuilder: (context, index) {

                 Packages package = subscriptionController.packageList![index];
                 bool isCommission = package.id == -1;

                 return Stack(children: [

                   PackageCardWidget(
                     currentIndex: subscriptionController.activeSubscriptionIndex == index ? index : null,
                     package: package, fromChangePlan: true, isRental: isRentalModule,
                   ),

                   Positioned(
                     bottom: 0, left: 0, right: 0,
                     child: Padding(
                       padding: const EdgeInsets.fromLTRB(26, 0, 26, 26),
                       child: !subscriptionController.isLoading ? FlowButton(
                         /// on the chosen (green) card the button is white, on the others it is green
                         color: subscriptionController.activeSubscriptionIndex == index ? Colors.white : null,
                         textColor: subscriptionController.activeSubscriptionIndex == index ? t.brandDark : null,
                         label: (subscriptionController.isActivePackage != null && subscriptionController.isActivePackage! && activePackageIndex != -1 && (!isCommission && !widget.businessIsCommission))
                             ? 'renew'.tr : (isCommission && widget.businessIsCommission) ? 'current_plan'.tr : (businessIsNone || (businessIsUnsubscribed && (subscriptionController.profileModel?.subscription == null))) ? 'purchase'.tr : 'shift_this_plan'.tr,
                         onPressed: (isCommission && widget.businessIsCommission) ? null : () {

                           if(((subscriptionController.isActivePackage! && activePackageIndex != -1) && (businessIsUnsubscribed || businessIsNone))
                               || (businessIsUnsubscribed && (subscriptionController.profileModel!.subscription == null)
                                   && (Get.find<SplashController>().configModel!.subscriptionBusinessModel != 0) && (Get.find<AuthController>().packageModel != null && Get.find<AuthController>().packageModel!.data!.isNotEmpty)) || businessIsNone) {
                             showCustomBottomSheet(
                               child: RenewSubscriptionPlanBottomSheet(
                                 isRenew: true,
                                 package: package,
                                 checkProductLimitModel: null,
                                 nonSubscription: businessIsNone || (businessIsUnsubscribed && (subscriptionController.profileModel?.subscription == null)),
                               ),
                             );
                           }else if((isCommission && (businessIsUnsubscribed || businessIsNone)) || isCommission) {
                             Get.dialog(SubscriptionDialogWidget(
                               icon: Images.support,
                               title: 'are_you_sure'.tr,
                               description: 'you_want_to_migrate_to_commission'.tr,
                               onYesPressed: () {
                                 subscriptionController.renewBusinessPlan(storeId: subscriptionController.profileModel!.stores!.id.toString(), isCommission: true);
                               },
                             ), useSafeArea: false);
                           } else {
                             subscriptionController.getProductLimit(
                               storeId: subscriptionController.profileModel!.stores!.id!,
                               packageId: package.id!,
                               activePackage: subscriptionController.packageList![businessIsCommission ? subscriptionController.activeSubscriptionIndex : activePackageIndex],
                               package: package,
                             );
                           }
                         },
                       ) : Center(child: SizedBox(height: 35, width: 35, child: CircularProgressIndicator(color: subscriptionController.activeSubscriptionIndex == index ? Colors.white : t.brand))),
                     ),
                   ),

                 ]);
               },
              ) : Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  height: 84, width: 84,
                  decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle),
                  child: Icon(Icons.inventory_2_outlined, size: 38, color: t.brandDark),
                ),
                const SizedBox(height: 16),
                Text('no_package_available'.tr, style: robotoBold.copyWith(fontSize: 16, color: t.text)),
              ])),
           ),

          const SizedBox(height: 24),

        ]),
        ),
      ) : Center(child: CircularProgressIndicator(color: t.brand));
    });
  }
}
