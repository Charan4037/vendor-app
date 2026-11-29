import 'package:sixam_mart_store/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/payment/controllers/payment_controller.dart';
import 'package:sixam_mart_store/features/payment/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/features/payment/widgets/payment_method_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/payment/widgets/wallet_attention_alert_widget.dart';
import 'package:sixam_mart_store/features/payment/widgets/withdraw_request_bottom_sheet_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {

  @override
  void initState() {
    Get.find<PaymentController>().getWithdrawList();
    Get.find<PaymentController>().getWithdrawMethodList();
    Get.find<PaymentController>().getWalletPaymentList();
    if(Get.find<ProfileController>().profileModel == null) {
      Get.find<ProfileController>().getProfile();
    }
    super.initState();
  }

  /// "Adjust payments": asks first, then settles cash in hand against the balance.
  void _showAdjustmentDialog(PaymentController bankController) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return GetBuilder<PaymentController>(builder: (paymentController) {
          return AlertDialog(
            title: Center(child: Text('cash_adjustment'.tr)),
            content: Text('cash_adjustment_description'.tr, textAlign: TextAlign.center),
            actions: [

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(children: [

                  Expanded(
                    child: CustomButtonWidget(
                      onPressed: () => Get.back(),
                      color: Theme.of(context).disabledColor.withValues(alpha: 0.5),
                      buttonText: 'cancel'.tr,
                    ),
                  ),
                  const SizedBox(width: Dimensions.paddingSizeExtraLarge),

                  Expanded(
                    child: InkWell(
                      onTap: () {
                        bankController.makeWalletAdjustment();
                      },
                      child: Container(
                        height: 45,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                          color: Theme.of(context).primaryColor,
                        ),
                        child: !paymentController.adjustmentLoading ? Text('ok'.tr, style: robotoBold.copyWith(color: Theme.of(context).cardColor, fontSize: Dimensions.fontSizeLarge),)
                            : const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white)),
                      ),
                    ),
                  ),

                ]),
              ),

            ],
          );
        });
      },
    );
  }

  /// "Pay now": opens the payment methods, or says why it cannot be done yet.
  void _onPayNow(ProfileController profileController) {
    if(profileController.profileModel!.showPayNowButton!) {
      showCustomBottomSheet(
        child: const PaymentMethodBottomSheetWidget(isWalletPayment: true),
      );
    } else {
      if(Get.find<SplashController>().configModel!.activePaymentMethodList!.isEmpty || !Get.find<SplashController>().configModel!.digitalPayment!){
        showCustomSnackBar('currently_there_are_no_payment_options_available_please_contact_admin_regarding_any_payment_process_or_queries'.tr);
      }else if(Get.find<SplashController>().configModel!.minAmountToPayStore! > profileController.profileModel!.cashInHands!){
        showCustomSnackBar('${'you_do_not_have_sufficient_balance_to_pay_the_minimum_payable_balance_is'.tr} ${PriceConverterHelper.convertPrice(Get.find<SplashController>().configModel!.minAmountToPayStore)}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,

      appBar: CustomAppBarWidget(title: 'wallet'.tr, isBackButtonExist: false),

      body: GetBuilder<ProfileController>(builder: (profileController) {
        return profileController.modulePermission!.wallet! ? GetBuilder<PaymentController>(builder: (bankController) {
          if(profileController.profileModel == null || bankController.withdrawList == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final profile = profileController.profileModel!;
          final bool canWithdraw = profile.balance! > 0 && profile.balance! > profile.cashInHands! && Get.find<SplashController>().configModel!.disbursementType == 'manual';
          final bool canPay = profile.cashInHands != 0 && profile.balance! < profile.cashInHands!;

          final int withdrawShown = bankController.withdrawList!.length > 10 ? 10 : bankController.withdrawList!.length;
          final int paymentsShown = (bankController.transactions?.length ?? 0) > 25 ? 25 : (bankController.transactions?.length ?? 0);
          final bool hasRows = (bankController.selectedIndex == 0 && bankController.withdrawList!.isNotEmpty)
              || (bankController.selectedIndex == 1 && (bankController.transactions != null && bankController.transactions!.isNotEmpty));

          return RefreshIndicator(
            onRefresh: () async {
              await Get.find<ProfileController>().getProfile();
              await Get.find<PaymentController>().getWithdrawList();
            },
            child: Column(children: [

              Expanded(
                child: LayoutBuilder(builder: (context, box) => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                    /// Balance and what can be done with it
                    WalletHeroCard(
                      label: profile.dynamicBalanceType?.tr ?? '',
                      amount: profile.dynamicBalance,
                      actions: [
                        if(profile.adjustable!)
                          WalletHeroButton(label: 'adjust_payments'.tr, icon: Icons.sync_alt_rounded, onTap: () => _showAdjustmentDialog(bankController)),
                        if(canWithdraw)
                          WalletHeroButton(
                            label: 'withdraw'.tr, icon: Icons.north_east_rounded, primary: true,
                            onTap: () => Get.bottomSheet(const WithdrawRequestBottomSheetWidget(), isScrollControlled: true),
                          ),
                        if(canPay)
                          WalletHeroButton(
                            label: 'pay_now'.tr, icon: Icons.payments_rounded, primary: true, dimmed: !profile.showPayNowButton!,
                            onTap: () => _onPayNow(profileController),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    /// The money at a glance (each pair is as tall as its taller tile)
                    IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Expanded(child: WalletStatTile(label: 'cash_in_hand'.tr, value: profile.cashInHands, icon: Icons.payments_outlined, tone: WalletTone.amber)),
                      const SizedBox(width: 12),
                      Expanded(child: WalletStatTile(label: 'withdrawable_balance'.tr, value: profile.balance, icon: Icons.account_balance_wallet_outlined, tone: WalletTone.green)),
                    ])),
                    const SizedBox(height: 12),
                    IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Expanded(child: WalletStatTile(label: 'pending_withdraw'.tr, value: profile.pendingWithdraw, icon: Icons.hourglass_top_rounded, tone: WalletTone.blue)),
                      const SizedBox(width: 12),
                      Expanded(child: WalletStatTile(label: 'already_withdrawn'.tr, value: profile.alreadyWithdrawn, icon: Icons.check_circle_outline_rounded, tone: WalletTone.purple)),
                    ])),
                    const SizedBox(height: 12),
                    WalletStatTile(label: 'total_earning'.tr, value: profile.totalEarning, icon: Icons.trending_up_rounded, tone: WalletTone.green, wide: true),
                    const SizedBox(height: 22),

                    /// History
                    WalletSegmented(
                      labels: ['withdraw_request'.tr, 'payment_history'.tr],
                      selected: bankController.selectedIndex,
                      onChanged: (int index) {
                        if(bankController.selectedIndex != index) {
                          bankController.setIndex(index);
                        }
                      },
                    ),
                    const SizedBox(height: 16),

                    /// The list area is never shorter than the screen, so switching to a shorter list cannot pull the page up
                    /// under the seller's finger (the tab switch stays exactly where it was tapped).
                    ConstrainedBox(
                      constraints: BoxConstraints(minHeight: (box.maxHeight - 66).clamp(0.0, double.infinity)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                        /// fixed height, so "View all" appearing or not never shifts the list
                        SizedBox(height: 34, child: Row(children: [
                          Expanded(child: Text('transaction_history'.tr, style: robotoBold.copyWith(fontSize: 17, color: t.text))),
                          if(hasRows) InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () {
                              if(bankController.selectedIndex == 0) {
                                Get.toNamed(RouteHelper.getWithdrawHistoryRoute());
                              }
                              if(bankController.selectedIndex == 1) {
                                Get.toNamed(RouteHelper.getPaymentHistoryRoute());
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(999), border: Border.all(color: t.tileBorder)),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                Text('view_all'.tr, style: robotoBold.copyWith(fontSize: 12.5, color: t.brandDark)),
                                const SizedBox(width: 2),
                                Icon(Icons.chevron_right_rounded, size: 16, color: t.brandDark),
                              ]),
                            ),
                          ),
                        ])),
                        const SizedBox(height: 12),

                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          layoutBuilder: (Widget? current, List<Widget> previous) => Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
                          child: KeyedSubtree(
                            key: ValueKey<int>(bankController.selectedIndex),
                            child: bankController.selectedIndex == 0
                                ? (bankController.withdrawList!.isNotEmpty ? WalletListCard(children: [
                                    for(int index = 0; index < withdrawShown; index++)
                                      WalletTxnRow(
                                        moneyOut: true, amount: bankController.withdrawList![index].amount,
                                        subtitle: '${'transferred_to'.tr} ${bankController.withdrawList![index].bankName}',
                                        date: DateConverterHelper.dateTimeStringToDateTime(bankController.withdrawList![index].requestedAt!),
                                        status: bankController.withdrawList![index].status,
                                        showDivider: index != withdrawShown - 1,
                                      ),
                                  ]) : WalletListCard(children: [WalletEmpty(text: 'no_transaction_found'.tr)]))
                                : (bankController.transactions == null ? const Center(child: Padding(padding: EdgeInsets.only(top: 40), child: CircularProgressIndicator()))
                                    : bankController.transactions!.isNotEmpty ? WalletListCard(children: [
                                        for(int index = 0; index < paymentsShown; index++)
                                          WalletTxnRow(
                                            moneyOut: false, amount: bankController.transactions![index].amount,
                                            subtitle: '${'paid_via'.tr} ${bankController.transactions![index].method?.replaceAll('_', ' ').capitalize ?? ''}',
                                            date: bankController.transactions![index].paymentTime.toString(),
                                            showDivider: index != paymentsShown - 1,
                                          ),
                                      ]) : WalletListCard(children: [WalletEmpty(text: 'no_transaction_found'.tr)])),
                          ),
                        ),

                      ]),
                    ),

                  ]),
                )),
              ),

              (profile.overFlowWarning! || profile.overFlowBlockWarning!)
                ? WalletAttentionAlertWidget(isOverFlowBlockWarning: profile.overFlowBlockWarning!) : const SizedBox(),

            ]),
          );
        }) : Center(child: Text('you_have_no_permission_to_access_this_feature'.tr, style: robotoMedium));
      }),
    );
  }
}
