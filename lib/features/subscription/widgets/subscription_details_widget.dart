import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:sixam_mart_store/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/auth/widgets/flow_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/subscription/controllers/subscription_controller.dart';
import 'package:sixam_mart_store/features/subscription/widgets/billing_info_widget.dart';
import 'package:sixam_mart_store/features/subscription/widgets/change_subscription_plan_bottom_sheet.dart';
import 'package:sixam_mart_store/features/subscription/widgets/commission_plan_card_widget.dart';
import 'package:sixam_mart_store/features/subscription/widgets/subscription_dialog_widget.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

class SubscriptionDetailsWidget extends StatefulWidget {
  final SubscriptionController subscriptionController;
  const SubscriptionDetailsWidget({super.key, required this.subscriptionController});

  @override
  State<SubscriptionDetailsWidget> createState() => _SubscriptionDetailsWidgetState();
}

class _SubscriptionDetailsWidgetState extends State<SubscriptionDetailsWidget> {

  final JustTheController tooltipController = JustTheController();

  double _getCommissionPercentage() {
    final stores = widget.subscriptionController.profileModel?.stores;
    final storeCommission = stores?.comission;

    if(storeCommission != null && storeCommission > 0) {
      return storeCommission;
    }

    return Get.find<SplashController>().configModel?.adminCommission ?? 0;
  }

  String _formatCommissionPercentage(double commission) {
    return commission == commission.roundToDouble() ? commission.toStringAsFixed(0) : commission.toString();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    bool businessIsCommission = widget.subscriptionController.profileModel!.stores!.storeBusinessModel == 'commission';
    int remainingDays = widget.subscriptionController.profileModel!.subscription != null ? DateConverterHelper.differenceInDaysIgnoringTime(DateTime.parse(widget.subscriptionController.profileModel!.subscription!.expiryDate!), null) : 0;
    bool isRental = Get.find<AuthController>().getModuleType() == 'rental';
    final String commissionPercentageText = _formatCommissionPercentage(_getCommissionPercentage());

    return Column(children: [

      Expanded(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: businessIsCommission ? Column(children: [

              CommissionPlanCardWidget(commissionPercentageText: commissionPercentageText),

            ]) : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              Row(children: [
                Flexible(child: Text('package_overview'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 17, color: t.text))),
                const SizedBox(width: 8),

                widget.subscriptionController.profileModel!.subscription!.status == 0 ? FlowPill(label: 'expired'.tr, tone: FlowTone.red) : const SizedBox(),

                widget.subscriptionController.profileModel!.subscription!.status == 0 ? widget.subscriptionController.profileModel!.subscription!.isCanceled == true ? Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: FlowPill(label: 'canceled'.tr, tone: FlowTone.red),
                ) : const SizedBox() : const SizedBox(),
              ]),
              const SizedBox(height: 12),

              FlowCard(
                radius: 20,
                padding: const EdgeInsets.all(16),
                child: Column(children: [

                  Align(alignment: Alignment.centerLeft, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(widget.subscriptionController.profileModel?.subscription?.package?.packageName ?? '',
                      style: robotoBold.copyWith(color: t.brandDark, fontSize: 18, height: 1.25),
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    Text(widget.subscriptionController.profileModel?.subscription?.package?.text ?? '',
                      style: robotoRegular.copyWith(color: t.textMuted, fontSize: 13.5, height: 1.4),
                      maxLines: 3, overflow: TextOverflow.ellipsis,
                    ),
                  ])),
                  const SizedBox(height: 14),

                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: t.tileBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: t.tileBorder),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    child: Center(
                      child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.end, children: [
                        Text('${PriceConverterHelper.convertPrice(widget.subscriptionController.profileModel!.subscription!.package!.price)} /', style: robotoBold.copyWith(fontSize: 24, color: t.brandDark)),

                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text(' ${widget.subscriptionController.profileModel!.subscription!.package!.validity} ${'days'.tr}', style: robotoMedium.copyWith(color: t.textSecondary)),
                        ),
                      ]),
                    ),
                  ),

                  const SizedBox(height: 12),

                  PackageFeatureItem(
                    title: widget.subscriptionController.profileModel!.subscription!.maxOrder == 'unlimited' ? isRental ? 'max_trip'.tr : 'max_order'.tr : '${widget.subscriptionController.profileModel!.subscription?.package?.maxOrder} ${isRental ? 'trip'.tr : 'order'.tr}',
                    leftValue: widget.subscriptionController.profileModel!.subscription!.maxOrder == 'unlimited' ? widget.subscriptionController.profileModel!.subscription!.maxOrder.toString().tr : '${widget.subscriptionController.profileModel!.subscription!.maxOrder} ${'left'.tr}',
                  ),

                  PackageFeatureItem(
                    title: widget.subscriptionController.profileModel!.subscription!.maxProduct == 'unlimited' ? isRental ? 'max_vehicle'.tr : 'max_product'.tr : '${widget.subscriptionController.profileModel!.subscription?.package?.maxProduct} ${isRental ? 'vehicle_upload'.tr : 'products_upload'.tr}',
                    leftValue: widget.subscriptionController.profileModel!.subscription!.maxProduct == 'unlimited' ? widget.subscriptionController.profileModel!.subscription!.maxProduct.toString().tr
                        : '${widget.subscriptionController.profileModel!.subscriptionOtherData != null ? widget.subscriptionController.profileModel!.subscriptionOtherData!.maxProductUpload : 0} ${'left'.tr}',
                  ),

                  widget.subscriptionController.profileModel!.subscription!.pos == 1 ? PackageFeatureItem(title: 'pos_access'.tr) : const SizedBox(),

                  widget.subscriptionController.profileModel!.subscription!.mobileApp == 1 ? PackageFeatureItem(title: 'mobile_app_access'.tr) : const SizedBox(),

                  widget.subscriptionController.profileModel!.subscription!.chat == 1 ? PackageFeatureItem(title: 'chat'.tr) : const SizedBox(),

                  widget.subscriptionController.profileModel!.subscription!.review == 1 ? PackageFeatureItem(title: 'review'.tr) : const SizedBox(),

                  widget.subscriptionController.profileModel!.subscription!.selfDelivery == 1 ? PackageFeatureItem(title: 'self_delivery'.tr) : const SizedBox(),

                ]),
              ),

              const SizedBox(height: 22),


              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [

                Text('billing_details'.tr, style: robotoBold.copyWith(fontSize: 17, color: t.text)),

                (DateConverterHelper.differenceInDaysIgnoringTime(DateTime.parse(widget.subscriptionController.profileModel!.subscription!.expiryDate!), null) <= Get.find<SplashController>().configModel!.subscriptionDeadlineWarningDays!
                    && widget.subscriptionController.profileModel!.id != null /*&& Get.find<SplashController>().configModel!.businessPlan!.subscription != 0*/) ? JustTheTooltip(
                  backgroundColor: const Color(0xffFF6D6D),
                  controller: tooltipController,
                  preferredDirection: AxisDirection.down,
                  tailLength: 14,
                  tailBaseWidth: 20,
                  margin: const EdgeInsets.only(left: Dimensions.paddingSizeLarge, right: Dimensions.paddingSizeLarge),
                  content: Padding(
                    padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [

                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [

                        Text('${'attention'.tr} !!!', style: robotoMedium.copyWith(color: Colors.white, fontSize: Dimensions.fontSizeLarge)),

                        InkWell(
                          onTap: () {
                            tooltipController.hideTooltip();
                          },
                          child: const Icon(Icons.close, size: 22, color: Colors.white),
                        ),

                      ]),

                      Text(
                        '${'attention_text_1'.tr} ${DateConverterHelper.localDateToMonthDateSince(DateTime.parse(widget.subscriptionController.profileModel!.subscription!.expiryDate!))} ${'attention_text_2'.tr}',
                        style: robotoRegular.copyWith(color: Colors.white, fontSize: Dimensions.fontSizeSmall),
                      ),

                    ]),
                  ),
                  child: InkWell(
                    splashColor: Colors.transparent,
                    onTap: () async {
                      tooltipController.showTooltip();
                      widget.subscriptionController.showAlert(willUpdate: true);
                    },
                    child: const Icon(Icons.info, size: 24, color: Color(0xffFF6D6D)),
                  ),
                ) : const SizedBox(),

              ]),
              const SizedBox(height: 12),

              FlowCard(
                radius: 20,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  widget.subscriptionController.profileModel!.subscription!.status == 1 ? BillingInfoWidget(
                    imageIcon: Images.nextBillingDateIcon,
                    title: 'next_billing_date'.tr,
                    value: DateConverterHelper.localDateToMonthDateSince(DateTime.parse(widget.subscriptionController.profileModel!.subscription!.expiryDate!)),
                  ) : BillingInfoWidget(
                    imageIcon: Images.nextBillingDateIcon,
                    title: 'package_expired'.tr,
                    value: DateConverterHelper.localDateToMonthDateSince(DateTime.parse(widget.subscriptionController.profileModel!.subscription!.expiryDate!)),
                  ),
                  Divider(height: 28, color: t.divider),

                  BillingInfoWidget(
                    imageIcon: Images.totalBillIcon,
                    title: 'total_bill'.tr,
                    value: (widget.subscriptionController.profileModel!.subscriptionOtherData != null && widget.subscriptionController.profileModel!.subscriptionOtherData!.totalBill != null)
                        ? PriceConverterHelper.convertPrice(widget.subscriptionController.profileModel!.subscriptionOtherData!.totalBill) : '0',
                  ),
                  Divider(height: 28, color: t.divider),

                  BillingInfoWidget(
                    imageIcon: Images.numberOfUsesIcon,
                    title: 'number_of_uses'.tr,
                    value: '${widget.subscriptionController.profileModel!.subscription!.totalPackageRenewed! + 1}',
                  ),

                ]),
              ),

            ]),
          ),
        ),
      ),

      FlowActionBar(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          FlowButton(
            label: businessIsCommission ? 'change_business_plan'.tr : 'change_or_renew_subscription_plan'.tr,
            onPressed: () {
              showCustomBottomSheet(
                child: ChangeSubscriptionPlanBottomSheet(businessIsCommission: businessIsCommission),
              );
            },
          ),
          SizedBox(height: !businessIsCommission ? 10 : 0),

          !businessIsCommission && widget.subscriptionController.profileModel!.subscription!.isCanceled == false ? Material(
            color: t.card, borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                Get.dialog(SubscriptionDialogWidget(
                  icon: Images.support,
                  title: 'are_you_sure'.tr,
                  description: '${'if_you_cancel_the_subscription_after'.tr} $remainingDays ${'days_you_will_no_longer_be_able_to_run_the_business_before_subscribe_to_a_new_plan'.tr}',
                  onYesPressed: () {
                    widget.subscriptionController.cancelSubscription(widget.subscriptionController.profileModel!.stores!.id!, widget.subscriptionController.profileModel!.subscription!.id!);
                  },
                ), useSafeArea: false);
              },
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 52),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: t.dangerBorder, width: 1.2),
                ),
                child: Text('cancel_subscription'.tr, style: robotoBold.copyWith(color: t.danger, fontSize: Dimensions.fontSizeLarge), textAlign: TextAlign.center),
              ),
            ),
          ) : const SizedBox(),

        ]),
      ),

    ]);
  }
}

/// One thing the plan includes: a tick in a soft round chip, the feature, and (when there is one) how much is left in grey.
class PackageFeatureItem extends StatelessWidget {
  final String title;
  final String? leftValue;
  const PackageFeatureItem({super.key, required this.title, this.leftValue});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Container(
          height: 22, width: 22,
          decoration: BoxDecoration(shape: BoxShape.circle, color: t.tileBg),
          child: Icon(Icons.check_rounded, color: t.brandDark, size: 15),
        ),
        const SizedBox(width: 12),

        Expanded(child: Text.rich(TextSpan(children: [
          TextSpan(text: title, style: robotoMedium.copyWith(fontSize: 15, height: 1.3, color: t.text)),
          if(leftValue != null) TextSpan(text: '  ($leftValue)', style: robotoRegular.copyWith(color: t.textMuted, fontSize: 13.5)),
        ]))),

      ]),
    );
  }
}
