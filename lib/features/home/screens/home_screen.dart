import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sixam_mart_store/common/widgets/order_shimmer_widget.dart';
import 'package:sixam_mart_store/common/widgets/order_widget.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/home/widgets/ads_section_widget.dart';
import 'package:sixam_mart_store/features/home/widgets/business_analytics_widget.dart';
import 'package:sixam_mart_store/features/home/widgets/home_app_bar_widget.dart';
import 'package:sixam_mart_store/features/home/widgets/order_button_widget.dart';
import 'package:sixam_mart_store/features/notification/controllers/notification_controller.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/helper/bogo_offer_action_helper.dart';
import 'package:sixam_mart_store/helper/happy_hour_action_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

part '../widgets/permission_warning_widget.dart';
part '../widgets/bogo_offer_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final AppLifecycleListener _listener;
  bool _isNotificationPermissionGranted = true;
  bool _isBatteryOptimizationGranted = true;

  @override
  void initState() {
    super.initState();

    _checkSystemNotification();

    _listener = AppLifecycleListener(
      onStateChange: _onStateChanged,
    );

    _loadData();

    Future.delayed(const Duration(milliseconds: 200), () {
      checkPermission();
    });
  }

  Future<void> _loadData() async {
    await Get.find<ProfileController>().getProfile();
    await Get.find<OrderController>().getCurrentOrders();
    await Get.find<NotificationController>().getNotificationList();
    HappyHourActionHelper.showAdminRequest();
    BogoOfferActionHelper.showAdminRequest();
  }

  Future<void> _checkSystemNotification() async {
    if(await Permission.notification.status.isDenied || await Permission.notification.status.isPermanentlyDenied) {
      await Get.find<AuthController>().setNotificationActive(false);
    }
  }

  void _onStateChanged(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.detached:
        break;
      case AppLifecycleState.resumed:
        Future.delayed(const Duration(milliseconds: 200), () {
          checkPermission();
        });
        break;
      case AppLifecycleState.inactive:
        break;
      case AppLifecycleState.hidden:
        break;
      case AppLifecycleState.paused:
        break;
    }
  }

  Future<void> checkPermission() async {
    var notificationStatus = await Permission.notification.status;
    var batteryStatus = await Permission.ignoreBatteryOptimizations.status;

    if(notificationStatus.isDenied || notificationStatus.isPermanentlyDenied) {
      setState(() {
        _isNotificationPermissionGranted = false;
        _isBatteryOptimizationGranted = true;
      });

      await Get.find<AuthController>().setNotificationActive(!notificationStatus.isDenied);

    } else if(batteryStatus.isDenied) {
      setState(() {
        _isBatteryOptimizationGranted = false;
        _isNotificationPermissionGranted = true;
      });
    } else {
      setState(() {
        _isNotificationPermissionGranted = true;
        _isBatteryOptimizationGranted = true;
      });
      Get.find<ProfileController>().setBackgroundNotificationActive(true);
    }

    if(batteryStatus.isDenied) {
      Get.find<ProfileController>().setBackgroundNotificationActive(false);
    }
  }

  Future<void> requestNotificationPermission() async {

    if (await Permission.notification.request().isGranted) {
      return;
    } else {
      await openAppSettings();
    }

    checkPermission();
  }

  void requestBatteryOptimization() async {
    var status = await Permission.ignoreBatteryOptimizations.status;

    if (status.isGranted) {
      return;
    } else if(status.isDenied) {
      await Permission.ignoreBatteryOptimizations.request();
    } else {
      openAppSettings();
    }

    checkPermission();
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  /// Widest the Home content gets. On phones the screen is narrower than this so nothing
  /// changes; on tablets and the web build the column stays centred and readable instead
  /// of stretching edge to edge.
  static const double _maxContentWidth = 760;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(

      appBar: const HomeAppBarWidget(),

      body: RefreshIndicator(
        onRefresh: () async {
          await _loadData();
        },
        child: GetBuilder<ProfileController>(builder: (profileController) {
          /// OrderController notifies the running orders with ids only, so this
          /// builder has to carry one or it never sees the loaded orders.
          return GetBuilder<OrderController>(id: 'running_header', builder: (orderController) {
            List<OrderModel> orderList = [];
            if(orderController.runningOrders != null) {
              orderList = orderController.runningOrders![orderController.orderIndex].orderList;
            }

            final bool hasWallet = profileController.modulePermission != null && profileController.modulePermission!.wallet!;
            final bool hasAds = profileController.modulePermission != null && profileController.modulePermission!.advertisement!;
            final bool hasBogo = BogoOfferActionHelper.isSupportedModule;

            return LayoutBuilder(builder: (context, constraints) {
              /// Side gutter: 15 on phones, grows on wide screens to centre the content.
              final double sidePadding = constraints.maxWidth > _maxContentWidth + 2 * Dimensions.paddingSizeDefault
                  ? (constraints.maxWidth - _maxContentWidth) / 2 : Dimensions.paddingSizeDefault;

              return CustomScrollView(
                /// Always scrollable so pull-to-refresh also works when the content is short.
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [

                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(sidePadding, Dimensions.paddingSizeDefault - 3, sidePadding, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                        if(GetPlatform.isAndroid && !_isNotificationPermissionGranted)
                          PermissionWarningWidget(isBatteryPermission: false, onTap: requestNotificationPermission, closeOnTap: () {
                            setState(() {
                              _isNotificationPermissionGranted = true;
                            });
                          }),

                        if(GetPlatform.isAndroid && !_isBatteryOptimizationGranted)
                          PermissionWarningWidget(isBatteryPermission: true, onTap: requestBatteryOptimization, closeOnTap: () {
                            setState(() {
                              _isBatteryOptimizationGranted = true;
                            });
                          }),

                        if(hasWallet) ...[
                          BusinessAnalyticsWidget(profileController: profileController),
                          const SizedBox(height: Dimensions.paddingSizeLarge),
                        ],

                        if(hasAds) ...[
                          const AdsSectionWidget(),
                          const SizedBox(height: Dimensions.paddingSizeDefault - 1),
                        ],

                        /// Hidden for rental and service stores, where buy-one-get-one
                        /// has no meaning - the same rule the menu entry uses.
                        if(hasBogo) ...[
                          const BogoOfferCard(),
                          const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                        ],

                      ]),
                    ),
                  ),

                  if(profileController.modulePermission != null && profileController.modulePermission!.order!) ...[
                    SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: sidePadding),
                      sliver: SliverToBoxAdapter(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                          /// Wrap (not Row) so a long translation drops the campaign toggle onto
                          /// its own line instead of overflowing.
                          SizedBox(width: double.infinity, child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: Dimensions.paddingSizeSmall, runSpacing: Dimensions.paddingSizeExtraSmall,
                            children: [

                              Text('ongoing_orders'.tr, style: robotoBold.copyWith(fontSize: 18)),

                              if(orderController.runningOrders != null)
                                InkWell(
                                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                  onTap: () => orderController.toggleCampaignOnly(),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeExtraSmall),
                                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                                      SizedBox(
                                        height: 20, width: 20,
                                        child: Checkbox(
                                          side: BorderSide(color: theme.textTheme.bodyLarge!.color!.withValues(alpha: 0.55), width: 1.4),
                                          activeColor: theme.primaryColor,
                                          value: orderController.campaignOnly,
                                          onChanged: (isActive) => orderController.toggleCampaignOnly(),
                                        ),
                                      ),
                                      const SizedBox(width: Dimensions.paddingSizeSmall),

                                      Text(
                                        'campaign_orders_only'.tr,
                                        style: robotoMedium.copyWith(fontSize: 12.5, color: theme.textTheme.bodyLarge!.color!.withValues(alpha: 0.9)),   // dark enough to read clearly
                                      ),
                                    ]),
                                  ),
                                ),

                            ],
                          )),
                          const SizedBox(height: Dimensions.paddingSizeDefault - 3),

                          if(orderController.runningOrders != null)
                            SizedBox(
                              height: 52,
                              child: ListView.builder(
                                clipBehavior: Clip.none,   // the selected chip's glow may spill past the list edge
                                scrollDirection: Axis.horizontal,
                                itemCount: orderController.visibleRunningTabs.length,
                                itemBuilder: (context, position) {
                                  final int index = orderController.visibleRunningTabs[position];   // "Confirmed" only while it holds an order
                                  return OrderButtonWidget(
                                    title: orderController.runningOrders![index].status.tr, index: index,
                                    orderController: orderController, fromHistory: false,
                                  );
                                },
                              ),
                            ),

                          const SizedBox(height: Dimensions.paddingSizeDefault + 1),
                        ]),
                      ),
                    ),

                    if(orderController.runningOrders == null)
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: sidePadding),
                        sliver: SliverList.builder(
                          itemCount: 10,
                          itemBuilder: (context, index) {
                            return OrderShimmerWidget(isEnabled: orderController.runningOrders == null);
                          },
                        ),
                      )
                    else if(orderList.isEmpty)
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: sidePadding),
                        sliver: SliverToBoxAdapter(child: EmptyOrdersWidget(status: orderController.runningOrders![orderController.orderIndex].status.tr)),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: sidePadding),
                        sliver: SliverList.builder(
                          itemCount: orderList.length,
                          itemBuilder: (context, index) {
                            return OrderWidget(key: ValueKey(orderList[index].id), orderModel: orderList[index], hasDivider: index != orderList.length-1, isRunning: true, showActions: true);
                          },
                        ),
                      ),
                  ] else if(profileController.modulePermission != null) ...[
                    SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: sidePadding),
                      sliver: SliverToBoxAdapter(
                        child: Center(child: Padding(
                          padding: const EdgeInsets.only(top: 60),
                          child: Text('you_have_no_permission_to_access_this_feature'.tr, textAlign: TextAlign.center, style: robotoMedium),
                        )),
                      ),
                    ),
                  ] else ...[
                    SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: sidePadding),
                      sliver: SliverList.builder(
                        itemCount: 10,
                        itemBuilder: (context, index) {
                          return OrderShimmerWidget(isEnabled: orderController.runningOrders == null);
                        },
                      ),
                    ),
                  ],

                  /// Breathing room under the last card.
                  const SliverToBoxAdapter(child: SizedBox(height: Dimensions.paddingSizeLarge)),

                ],
              );
            });
          });
        }),
      ),

    );
  }

}

class EmptyOrdersWidget extends StatelessWidget {
  final String status;
  const EmptyOrdersWidget({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: Dimensions.paddingSizeDefault, bottom: Dimensions.paddingSizeLarge),
      child: Column(mainAxisSize: MainAxisSize.min, children: [

        /// Bounded by both width and height so it scales down on short or narrow screens.
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 190, maxHeight: 90),
          child: AspectRatio(
            aspectRatio: 276 / 124,
            child: Image.asset(Images.refEmptyOrders, fit: BoxFit.contain, filterQuality: FilterQuality.medium),
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),

        Text(
          'no_status_orders'.trParams({'status': status}), textAlign: TextAlign.center,
          style: robotoBold.copyWith(fontSize: 15, color: theme.textTheme.bodyLarge!.color),
        ),
        const SizedBox(height: 2),

        Text(
          'new_orders_will_appear_here'.tr, textAlign: TextAlign.center,
          style: robotoRegular.copyWith(fontSize: 12.5, color: theme.textTheme.bodyLarge!.color!.withValues(alpha: 0.7)),
        ),

      ]),
    );
  }
}
