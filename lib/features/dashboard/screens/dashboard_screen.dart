import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/dashboard/widgets/bottom_nav_item_widget.dart';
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

  @override
  void initState() {
    super.initState();
    AuthController authController = Get.find<AuthController>();

    _pageIndex = widget.pageIndex;
    _pageController = PageController(initialPage: widget.pageIndex);

    final String moduleType = authController.getModuleType();
    _screens = [
      _homeScreen(moduleType),
      _orderScreen(moduleType),
      _storeScreen(moduleType),
      const WalletScreen(),
      Container(),
    ];

    Future.delayed(const Duration(seconds: 1), () {
      setState(() {});
    });

    showDisbursementWarningMessage();

    if(Get.find<SubscriptionController>().isTrialEndModalShown){
      Get.find<SubscriptionController>().trialEndBottomSheet();
    }

    outOfStockBottomSheet();

  }

  @override
  void dispose() {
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

    bool keyboardVisible = MediaQuery.of(context).viewInsets.bottom != 0;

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
      child: SafeArea(
        top: false,
        child: Scaffold(

          floatingActionButton: keyboardVisible ? null : GetBuilder<ProfileController>(
            builder: (profileController) {
              bool isDisabled = profileController.profileModel == null || profileController.modulePermission == null;
              final bool isRental = Get.find<AuthController>().getModuleType() == 'rental';
              return Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).cardColor, width: 5),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 12, spreadRadius: 1)],
                ),
                child: Opacity(
                  opacity: isDisabled ? 0.5 : 1.0,
                  child: FloatingActionButton(
                    heroTag: 'dashboard_fab',
                    elevation: 0, focusElevation: 0, hoverElevation: 0, highlightElevation: 0,
                    backgroundColor: isDisabled ? Theme.of(context).disabledColor : Theme.of(context).primaryColor,
                    onPressed: isDisabled ? null : () {
                      _setPage(2);
                    },
                    child: isRental
                        ? Image.asset(Images.taxiHome, height: 22, width: 22, color: Colors.white)
                        : Image.asset(Images.refFabStore, height: 26, width: 28, fit: BoxFit.contain, filterQuality: FilterQuality.medium),
                  ),
                ),
              );
            }
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

          bottomNavigationBar: GetBuilder<ProfileController>(
            builder: (profileController) {
              final ThemeData theme = Theme.of(context);
              final String moduleType = Get.find<AuthController>().getModuleType();
              final bool navDisabled = profileController.profileModel == null || profileController.modulePermission == null;

              return Container(
                height: 64,
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge)),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, -4))],
                ),
                /// On the web build the bar spans the whole window, so its items are kept in a
                /// centred, phone-width strip instead of spreading across a wide screen.
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall, vertical: Dimensions.paddingSizeExtraSmall),
                      child: Row(children: [
                        BottomNavItemWidget(
                          title: 'home'.tr,
                          selectedIcon: Images.refNavHome,
                          unSelectedIcon: Images.refNavHome,
                          isSelected: _pageIndex == 0,
                          onTap: () => _setPage(0),
                        ),
                        BottomNavItemWidget(
                          title: moduleType == 'rental' ? 'trips'.tr
                              : moduleType == 'service' ? 'bookings'.tr
                              : 'orders'.tr,
                          selectedIcon: Images.refNavOrders,
                          unSelectedIcon: Images.refNavOrders,
                          isSelected: _pageIndex == 1,
                          onTap: navDisabled ? null : () => _setPage(1),
                        ),
                        const Expanded(child: SizedBox()),
                        BottomNavItemWidget(
                          title: 'wallet'.tr,
                          selectedIcon: Images.refNavWallet,
                          unSelectedIcon: Images.refNavWallet,
                          isSelected: _pageIndex == 3,
                          onTap: navDisabled ? null : () => _setPage(3),
                        ),
                        BottomNavItemWidget(
                            title: 'menu'.tr,
                            selectedIcon: Images.refNavMenu,
                            unSelectedIcon: Images.refNavMenu,
                            isSelected: _pageIndex == 4,
                            onTap: () {
                              Get.bottomSheet(_menuScreen(moduleType), backgroundColor: Colors.transparent, isScrollControlled: true);
                            }
                        ),
                      ]),
                    ),
                  ),
                ),
              );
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
      ),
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
