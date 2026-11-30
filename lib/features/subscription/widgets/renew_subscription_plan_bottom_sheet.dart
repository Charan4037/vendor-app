import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/features/business/domain/models/package_model.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/subscription/controllers/subscription_controller.dart';
import 'package:sixam_mart_store/features/subscription/domain/models/check_product_limit_model.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/helper/responsive_helper.dart';
import 'package:sixam_mart_store/features/auth/widgets/flow_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

class RenewSubscriptionPlanBottomSheet extends StatelessWidget {
  final bool isRenew;
  final Packages package;
  final Packages? activePackage;
  final CheckProductLimitModel? checkProductLimitModel;
  final bool nonSubscription;
  const RenewSubscriptionPlanBottomSheet({super.key, this.isRenew = false, required this.package, this.activePackage, required this.checkProductLimitModel, this.nonSubscription = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<SubscriptionController>(builder: (subscriptionController) {

      double? price = Get.find<ProfileController>().profileModel?.subscriptionOtherData?.pendingBill != null ?
        (Get.find<ProfileController>().profileModel!.subscriptionOtherData!.pendingBill! + package.price!) : package.price;

      bool businessIsCommission = subscriptionController.profileModel!.stores!.storeBusinessModel == 'commission';

      final bool walletSelected = subscriptionController.isSelect && subscriptionController.paymentIndex == 0;

      return FlowSheet(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    isRenew && (nonSubscription == false) ? 'renew_subscription_plan'.tr : (isRenew && nonSubscription) ? 'choose_subscription_plan'.tr : businessIsCommission ? 'shift_to_new_business_plan'.tr : 'shift_to_new_subscription_plan'.tr,
                    textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 20, height: 1.25, color: t.text),
                  ),
                ),
                const SizedBox(height: 16),

                IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisAlignment: MainAxisAlignment.center, children: [

                  isRenew ? const SizedBox() : Expanded(
                    child: _PlanBox(
                      chosen: false,
                      name: businessIsCommission ? 'commission_base_plan'.tr : activePackage?.packageName ?? '',
                      price: businessIsCommission ? '${Get.find<SplashController>().configModel!.adminCommission}%' : PriceConverterHelper.convertPrice(activePackage?.price ?? 0),
                      days: businessIsCommission ? null : '${activePackage?.validity} ' 'days'.tr,
                    ),
                  ),

                  isRenew ? const SizedBox() : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Center(child: Image.asset(Images.changeIcon, height: 28, width: 28)),
                  ),

                  isRenew ? SizedBox(
                    width: 190,
                    child: _PlanBox(chosen: true, name: package.packageName ?? '', price: PriceConverterHelper.convertPrice(package.price), days: '${package.validity} ' 'days'.tr),
                  ) : Expanded(
                    child: _PlanBox(chosen: true, name: package.packageName ?? '', price: PriceConverterHelper.convertPrice(package.price), days: '${package.validity} ' 'days'.tr),
                  ),

                ])),
                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: t.neutralTileBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: t.neutralTileBorder),
                  ),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

                    Expanded(child: _SummaryItem(label: 'validity'.tr, value: '${package.validity} ' 'days'.tr)),

                    Expanded(child: _SummaryItem(label: 'price'.tr, value: PriceConverterHelper.convertPrice(price))),

                    Expanded(child: _SummaryItem(label: 'bill_status'.tr, value: isRenew ? 'renew'.tr : 'migrate'.tr)),

                  ]),
                ),
                SizedBox(height: (checkProductLimitModel != null && checkProductLimitModel!.backAmount != null && checkProductLimitModel!.backAmount! > 0) ? 12 : 0),

                (checkProductLimitModel != null && checkProductLimitModel!.backAmount != null && checkProductLimitModel!.backAmount! > 0) ? Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.tileBorder)),
                  child: Text(
                    '${'you_will_get'.tr} ${PriceConverterHelper.convertPrice(checkProductLimitModel!.backAmount)} ${'to_your_wallet_for_remaining'.tr} ${checkProductLimitModel!.days} ${'days_subscription_plan'.tr}',
                    textAlign: TextAlign.center,
                    style: robotoMedium.copyWith(fontSize: 14, height: 1.4, color: t.brandDark),
                  ),
                ) : const SizedBox(),

                const SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text('${'pay_via_online'.tr} ', style: robotoBold.copyWith(fontSize: 16, color: t.text)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 2, 4, 12),
                  child: Text(
                    'faster_and_secure_way_to_pay_bill'.tr,
                    style: robotoRegular.copyWith(fontSize: 13.5, height: 1.35, color: t.textMuted),
                  ),
                ),

                FlowChoiceTile(
                  selected: walletSelected,
                  onTap: () {
                    subscriptionController.setPaymentIndex(0);
                    subscriptionController.isSelectChange(subscriptionController.paymentIndex == 0);
                  },
                  child: Row(children: [
                    Image.asset(Images.walletIcon, height: 22, width: 22, fit: BoxFit.contain),
                    const SizedBox(width: 10),

                    Expanded(child: Text(
                      'wallet'.tr, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: robotoMedium.copyWith(fontSize: 15, color: walletSelected ? t.brandDark : t.text),
                    )),
                    const SizedBox(width: 8),

                    Text(
                      PriceConverterHelper.convertPrice(subscriptionController.profileModel!.balance),
                      style: robotoBold.copyWith(fontSize: 15, color: t.text),
                    ),
                  ]),
                ),
                const SizedBox(height: 12),

                Get.find<SplashController>().configModel!.digitalPayment! ? GridView.builder(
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

                    bool isSelected = subscriptionController.paymentIndex == 1 && Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWay! == subscriptionController.digitalPaymentName;

                    return FlowChoiceTile(
                      selected: isSelected,
                      onTap: (){
                        subscriptionController.setPaymentIndex(1);
                        subscriptionController.changeDigitalPaymentName(Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWay!);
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
                ) : const SizedBox(),

              ]),
            ),
          ),

          FlowActionBar(
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [

              Expanded(
                flex: 1,
                child: FlowButton(
                  onPressed: () => Get.back(),
                  label: 'cancel'.tr,
                  fontSize: 15,
                  color: t.neutralTileBg,
                  textColor: t.textSecondary,
                  bordered: true, borderColor: t.neutralTileBorder,
                ),
              ),
              const SizedBox(width: 12),

              Expanded(
                flex: 2,
                child: !subscriptionController.isLoading ? FlowButton(
                  onPressed: () {
                    if(!subscriptionController.isSelect && !subscriptionController.isDigitalPaymentSelect){
                      showCustomSnackBar('please_select_payment_method'.tr);
                    }else {
                      subscriptionController.renewBusinessPlan(storeId: subscriptionController.profileModel!.stores!.id.toString(), isCommission: package.id == -1);
                    }
                  },
                  label: isRenew ? 'renew_subscription_plan'.tr : 'shift_subscription_plan'.tr,
                  fontSize: 15,
                ) : SizedBox(height: 52, child: Center(child: CircularProgressIndicator(color: t.brand))),
              ),

            ]),
          ),
        ]),
      );
    });
  }
}

/// One of the two plans shown side by side at the top of the renew / shift sheet: the current plan on a white card, the new plan on a
/// green card.
class _PlanBox extends StatelessWidget {
  final bool chosen;
  final String name;
  final String price;
  final String? days;
  const _PlanBox({required this.chosen, required this.name, required this.price, this.days});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color mainColor = chosen ? Colors.white : t.text;
    final Color mutedColor = chosen ? Colors.white.withValues(alpha: 0.8) : t.textMuted;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: chosen ? t.brand : t.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: chosen ? t.brand : t.cardBorder),
        boxShadow: chosen ? [BoxShadow(color: t.brand.withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 4))] : t.cardShadow,
      ),
      child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [

        Text(name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15, height: 1.25, color: chosen ? Colors.white : t.brandDark)),
        const SizedBox(height: 8),

        FittedBox(fit: BoxFit.scaleDown, child: Text(price, style: robotoBold.copyWith(fontSize: 24, color: mainColor))),

        if(days != null) ...[
          const SizedBox(height: 4),
          Text(days!, textAlign: TextAlign.center, style: robotoMedium.copyWith(fontSize: 13, color: mutedColor)),
        ],

      ]),
    );
  }
}

/// A small label with its value under it, in the grey strip of the renew / shift sheet.
class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted)),
      const SizedBox(height: 4),
      FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, maxLines: 1, style: robotoBold.copyWith(fontSize: 16, color: t.text))),
    ]);
  }
}
