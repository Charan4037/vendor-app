import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/subscription/controllers/subscription_controller.dart';
import 'package:sixam_mart_store/features/subscription/widgets/change_subscription_plan_bottom_sheet.dart';
import 'package:sixam_mart_store/features/subscription/widgets/subscription_details_widget.dart';
import 'package:sixam_mart_store/features/subscription/widgets/transaction_widget.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/features/auth/widgets/flow_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/store/widgets/add_item_section_selector_widget.dart';
import 'package:sixam_mart_store/features/subscription/widgets/commission_plan_card_widget.dart';
import 'package:sixam_mart_store/util/styles.dart';

class MySubscriptionScreen extends StatefulWidget {
  final bool fromNotification;
  const MySubscriptionScreen({super.key, this.fromNotification = false});

  @override
  State<MySubscriptionScreen> createState() => _MySubscriptionScreenState();
}

class _MySubscriptionScreenState extends State<MySubscriptionScreen> with TickerProviderStateMixin {

  late final TabController _tabController;

  double _getCommissionPercentage(SubscriptionController subscriptionController) {
    final stores = subscriptionController.profileModel?.stores;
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
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    initCall();
  }

  Future<void> initCall() async {
    if(Get.find<AuthController>().isLoggedIn()) {
      if(Get.find<ProfileController>().profileModel == null) {
       await Get.find<ProfileController>().getProfile();
      }
      Get.find<SubscriptionController>().getProfile(Get.find<ProfileController>().profileModel);
    } else {
      Get.find<SubscriptionController>().getProfile(Get.find<AuthController>().profileModel);
    }

    Get.find<SubscriptionController>().initSetDate();
    Get.find<SubscriptionController>().setOffset(1);

    Get.find<SubscriptionController>().getSubscriptionTransactionList(
      offset: Get.find<SubscriptionController>().offset.toString(),
      from: Get.find<SubscriptionController>().from, to: Get.find<SubscriptionController>().to,
      searchText: Get.find<SubscriptionController>().searchText,
    );
    _loadTrialWidgetShow();
  }

  Future<void> _loadTrialWidgetShow() async {
    await Get.find<ProfileController>().trialWidgetShow(route: RouteHelper.mySubscription);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<SubscriptionController>(builder: (subscriptionController) {

      bool businessIsCommission = subscriptionController.profileModel != null ? subscriptionController.profileModel!.stores!.storeBusinessModel == 'commission' : false;
      bool businessIsNone = subscriptionController.profileModel != null ?  subscriptionController.profileModel!.stores!.storeBusinessModel == 'none' : false;
      bool businessIsUnsubscribed = subscriptionController.profileModel != null ?  subscriptionController.profileModel!.stores!.storeBusinessModel == 'unsubscribed' : false;
      final String commissionPercentageText = _formatCommissionPercentage(_getCommissionPercentage(subscriptionController));

      return PopScope(
        canPop: Navigator.canPop(context),
        onPopInvokedWithResult: (didPop, result) {
          Get.find<ProfileController>().trialWidgetShow(route: '');
          if(widget.fromNotification && !didPop) {
            Get.offAllNamed(RouteHelper.getInitialRoute());
          } else {
            return;
          }
        },
        child: Scaffold(
          backgroundColor: t.page,
          appBar: CustomAppBarWidget(title: 'my_business_plan'.tr, onTap: () {
            Get.find<ProfileController>().trialWidgetShow(route: '');
            if(widget.fromNotification){
              Get.offAllNamed(RouteHelper.getInitialRoute());
            }else{
              Get.back();
            }
          }),
          body: subscriptionController.profileModel != null ? (businessIsCommission && !subscriptionController.profileModel!.subscriptionTransactions!) ? Column(children: [

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: CommissionPlanCardWidget(commissionPercentageText: commissionPercentageText),
              ),
            ),

            FlowActionBar(
              child: FlowButton(
                label: 'change_business_plan'.tr,
                onPressed: () {
                  showCustomBottomSheet(
                    child: ChangeSubscriptionPlanBottomSheet(businessIsCommission: businessIsCommission),
                  );
                },
              ),
            ),

          ]) : (businessIsNone || (businessIsUnsubscribed && (subscriptionController.profileModel?.subscription == null))) ? Column(children: [

            Expanded(
              child: Center(child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [

                  Container(
                    height: 96, width: 96,
                    decoration: BoxDecoration(color: t.danger.withValues(alpha: t.dark ? 0.16 : 0.08), shape: BoxShape.circle),
                    child: Icon(Icons.workspace_premium_rounded, size: 46, color: t.danger),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'you_have_no_business_plan'.tr, textAlign: TextAlign.center,
                    style: robotoBold.copyWith(color: t.text, fontSize: 20, height: 1.25),
                  ),
                  const SizedBox(height: 10),

                  Text(
                    "chose_a_business_plan_from_the_list_so_that_you_get_more_options_to_join_the_business_for_the_growth_and_success".tr,
                    style: robotoRegular.copyWith(fontSize: 14.5, color: t.textMuted, height: 1.55), textAlign: TextAlign.center,
                  ),

                ]),
              )),
            ),

            FlowActionBar(
              child: FlowButton(
                label: (businessIsNone || (businessIsUnsubscribed && (subscriptionController.profileModel?.subscription == null))) ? 'chose_business_plan'.tr : 'change_business_plan'.tr,
                onPressed: () {
                  showCustomBottomSheet(
                    child: ChangeSubscriptionPlanBottomSheet(businessIsCommission: businessIsCommission),
                  );
                },
              ),
            ),

          ]) : Column(children: [

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: AnimatedBuilder(
                animation: _tabController,
                builder: (context, child) {
                  return AddItemSectionSelectorWidget(
                    sectionTitles: [businessIsCommission ? 'plan_details'.tr : 'subscription_details'.tr, 'transaction'.tr],
                    selectedIndex: _tabController.index,
                    onSelect: (int index) => _tabController.animateTo(index),
                  );
                },
              ),
            ),

            Expanded(child: TabBarView(
              controller: _tabController,
              children: [
                SubscriptionDetailsWidget(subscriptionController: subscriptionController),
                const TransactionWidget(),
              ],
            )),

          ]) : Center(child: CircularProgressIndicator(color: t.brand)),
        ),
      );
    });
  }
}
