import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:sixam_mart_store/helper/notification_helper.dart';
import 'package:sixam_mart_store/main.dart' as app_main;
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/dashboard/widgets/new_request_dialog_widget.dart';
import 'package:sixam_mart_store/features/dashboard/widgets/required_permission_gate.dart';
import 'package:sixam_mart_store/features/dashboard/widgets/vendor_bottom_nav_bar.dart';
import 'package:sixam_mart_store/features/dashboard/widgets/out_of_stock_warning_bottom_sheet.dart';
import 'package:sixam_mart_store/features/disbursement/helper/disbursement_helper.dart';
import 'package:sixam_mart_store/features/home/screens/home_screen.dart';
import 'package:sixam_mart_store/features/menu/screens/menu_screen.dart';
import 'package:sixam_mart_store/features/order/screens/order_history_screen.dart';
import 'package:sixam_mart_store/features/payment/screens/wallet_screen.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/rental_module/home/screens/taxi_home_screen.dart';
import 'package:sixam_mart_store/features/rental_module/menu/screens/taxi_menu_screen.dart';
import 'package:sixam_mart_store/features/rental_module/provider/screens/provider_screen.dart';
import 'package:sixam_mart_store/features/rental_module/trips/screens/trip_history_screen.dart';
import 'package:sixam_mart_store/features/store/screens/store_screen.dart';
import 'package:sixam_mart_store/features/subscription/controllers/subscription_controller.dart';
import 'package:sixam_mart_store/features/service_module/home/screens/service_home_screen.dart';
import 'package:sixam_mart_store/features/service_module/menu/screens/service_menu_screen.dart';
import 'package:sixam_mart_store/features/service_module/order/screens/service_booking_history_screen.dart';
import 'package:sixam_mart_store/features/service_module/store/screens/service_store_screen.dart';
import 'package:sixam_mart_store/util/app_constants.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';

class DashboardScreen extends StatefulWidget {
  final int pageIndex;
  const DashboardScreen({super.key, required this.pageIndex});

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  PageController? _pageController;
  int _pageIndex = 0;
  late List<Widget> _screens;
  FlutterLocalNotificationsPlugin? flutterLocalNotificationsPlugin;
  DisbursementHelper disbursementHelper = DisbursementHelper();
  bool _canExit = false;
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();

    /// A new order that arrives while the app is in the background only rings the alarm. When the seller opens the app (by the
    /// notification or by hand) - or when it starts - the waiting order is put on the full page.
    _lifecycleListener = AppLifecycleListener(onResume: _showWaitingOrder);
    Future.delayed(const Duration(milliseconds: 1500), _showWaitingOrder);

    AuthController authController = Get.find<AuthController>();

    _pageIndex = widget.pageIndex;
    _pageController = PageController(initialPage: widget.pageIndex);

    final String moduleType = authController.getModuleType();
    _screens = [
      _homeScreen(moduleType),
      _orderScreen(moduleType),
      _storeScreen(moduleType),
      const WalletScreen(),
      /// Menu tab: a real page for the standard store; rental and service stores keep their
      /// own menu sheet, which is opened on tap (see the nav bar below).
      _menuUsesSheet(moduleType) ? Container() : _menuScreen(moduleType),
    ];

    Future.delayed(const Duration(seconds: 1), () {
      setState(() {});
    });

    showDisbursementWarningMessage();

    if(Get.find<SubscriptionController>().isTrialEndModalShown){
      Get.find<SubscriptionController>().trialEndBottomSheet();
    }

    outOfStockBottomSheet();

    /// If this phone still has the alert sound switched off, say so once and offer the shortcut to turn it on.
    Future.delayed(const Duration(seconds: 3), () => NotificationHelper.askToTurnOnAlertSound(app_main.flutterLocalNotificationsPlugin));

  }

  void _showWaitingOrder() {
    if(mounted) {
      NewRequestDialogWidget.showWaitingOrder();
    }
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _pageController?.dispose();
    super.dispose();
  }

  Widget _homeScreen(String moduleType) {
    switch (moduleType) {
      case 'rental':
        return const TaxiHomeScreen();
      case AppConstants.service:
        return const ServiceHomeScreen();
      default:
        return const HomeScreen();
    }
  }

  Widget _orderScreen(String moduleType) {
    switch (moduleType) {
      case 'rental':
        return const TripHistoryScreen();
      case AppConstants.service:
        return const ServiceOrderHistoryScreen();
      default:
        return const OrderHistoryScreen();
    }
  }

  Widget _storeScreen(String moduleType) {
    switch (moduleType) {
      case 'rental':
        return const ProviderScreen();
      case AppConstants.service:
        return const ServiceStoreScreen();
      default:
        return const StoreScreen();
    }
  }

  /// Rental and service modules still show their menu as a bottom sheet.
  bool _menuUsesSheet(String moduleType) => moduleType == 'rental' || moduleType == AppConstants.service;

  Widget _menuScreen(String moduleType) {
    switch (moduleType) {
      case 'rental':
        return const TaxiMenuScreen();
      case AppConstants.service:
        return const ServiceMenuScreen();
      default:
        return const MenuScreen();
    }
  }

  Future<void> showDisbursementWarningMessage() async{
    disbursementHelper.enableDisbursementWarningMessage(true);
  }

  Future<void> outOfStockBottomSheet() async {
    Future.delayed(const Duration(seconds: 1), () {
      if(Get.find<ProfileController>().profileModel != null && Get.find<ProfileController>().profileModel!.outOfStockCount! > 0 && Get.find<ProfileController>().showLowStockWarning) {
        showModalBottomSheet(
          context: Get.context!, isScrollControlled: true, backgroundColor: Colors.transparent,
          builder: (con) => const OutOfStockWarningBottomSheet(),
        ).then((v) {
          Get.find<ProfileController>().hideLowStockWarning();
        });
      }
    });
  }



  @override
  Widget build(BuildContext context) {

    final bool keyboardVisible = MediaQuery.of(context).viewInsets.bottom != 0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async{
        if(_pageIndex != 0) {
          _setPage(0);
        }else {
          if(_canExit) {
            if (GetPlatform.isAndroid) {
              SystemNavigator.pop();
            } else if (GetPlatform.isIOS) {
              exit(0);
            }
          }
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('back_press_again_to_exit'.tr, style: const TextStyle(color: Colors.white)),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
            margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          ));
          _canExit = true;

          Timer(const Duration(seconds: 2), () {
            _canExit = false;
          });
        }
      },
      /// the whole app is locked behind the "please allow notifications" page until the phone's permissions are given
      child: RequiredPermissionGate(child: SafeArea(
        top: false,
        child: Scaffold(

          /// the round store button floats 24 px above the bar, over the page (so there is no gap above the bar)
          floatingActionButton: keyboardVisible ? null : GetBuilder<ProfileController>(builder: (profileController) {
            final String moduleType = Get.find<AuthController>().getModuleType();
            final bool disabled = profileController.profileModel == null || profileController.modulePermission == null;
            return VendorStoreButton(
              label: 'my_store'.tr, selected: _pageIndex == 2, enabled: !disabled,
              image: moduleType == 'rental' ? Images.taxiHome : null,
              onTap: () => _setPage(2),
            );
          }),
          floatingActionButtonLocation: const VendorStoreButtonLocation(),

          bottomNavigationBar: GetBuilder<ProfileController>(
            builder: (profileController) {
              final String moduleType = Get.find<AuthController>().getModuleType();
              final bool navDisabled = profileController.profileModel == null || profileController.modulePermission == null;

              /// the number on the Orders tab is the pending orders; it follows the running-orders list
              return GetBuilder<OrderController>(id: 'running_header', builder: (orderController) {
                return VendorBottomNavBar(
                  currentIndex: _pageIndex,
                  ordersBadge: orderController.pendingOrderCount,
                  homeLabel: 'home'.tr,
                  ordersLabel: moduleType == 'rental' ? 'trips'.tr : moduleType == 'service' ? 'bookings'.tr : 'orders'.tr,
                  storeLabel: 'my_store'.tr,
                  walletLabel: 'wallet'.tr,
                  settingsLabel: 'settings'.tr,
                  /// Orders, My store and Wallet wait until the profile has loaded
                  disabledTabs: navDisabled ? const <int>{1, 2, 3} : const <int>{},
                  onTap: (index) {
                    if(index == 4 && _menuUsesSheet(moduleType)) {
                      Get.bottomSheet(_menuScreen(moduleType), backgroundColor: Colors.transparent, isScrollControlled: true);
                    } else {
                      _setPage(index);
                    }
                  },
                );
              });
            }
          ),
          body: PageView.builder(
            controller: _pageController,
            itemCount: _screens.length,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              return _screens[index];
            },
          ),
        ),
      )),
    );
  }

  void _setPage(int pageIndex) {
    if (!Get.find<SubscriptionController>().isTrialEndModalShown) {
      Get.find<SubscriptionController>().trialEndBottomSheet().then((trialEnd) {
        if (trialEnd) {
          setState(() {
            _pageController!.jumpToPage(pageIndex);
            _pageIndex = pageIndex;
          });
        } else {
          Get.find<SubscriptionController>().setTrialEndModalShown(true);
        }
      });
    }
  }
}
