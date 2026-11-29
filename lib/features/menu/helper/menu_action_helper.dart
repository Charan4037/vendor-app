import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/language/controllers/language_controller.dart';
import 'package:sixam_mart_store/features/language/widgets/language_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/menu/domain/models/menu_model.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/subscription/controllers/subscription_controller.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';

/// What happens when a menu entry is tapped. This is the logic the old menu bottom sheet
/// had, with one difference: the menu is now a page inside the Dashboard, not a sheet on
/// top of it, so nothing here may pop or replace the current route (the old code did
/// `Get.back()` / `Get.offNamed`, which would close the Dashboard itself).
class MenuActionHelper {
  MenuActionHelper._();

  static Future<void> open(MenuModel menu) async {
    if(menu.isBlocked) {
      showCustomSnackBar('this_feature_is_blocked_by_admin'.tr);
    } else if(menu.isNotSubscribe) {
      showCustomSnackBar('you_have_no_available_subscription'.tr);
    } else if(menu.isLanguage) {
      _manageLanguage();
    } else if(menu.isLogout) {
      await _logout();
    } else if(menu.route == RouteHelper.mySubscription) {
      Get.toNamed(menu.route);
    } else if(!Get.find<SubscriptionController>().isTrialEndModalShown) {
      Get.find<SubscriptionController>().trialEndBottomSheet().then((trialEnd) {
        if(trialEnd) {
          Get.toNamed(menu.route);
        } else {
          Get.find<SubscriptionController>().setTrialEndModalShown(true);
        }
      });
    }
  }

  static Future<void> _logout() async {
    if(Get.find<AuthController>().isLoggedIn()) {
      Get.dialog(ConfirmationDialogWidget(icon: Images.support, description: 'are_you_sure_to_logout'.tr, isLogOut: true, onYesPressed: () async {
        Get.find<AuthController>().clearSharedData();
        await Get.find<ProfileController>().trialWidgetShow(route: RouteHelper.payment);
        Get.offAllNamed(RouteHelper.getSignInRoute());
      }), useSafeArea: false);
    } else {
      await Get.find<ProfileController>().trialWidgetShow(route: RouteHelper.payment);
      Get.find<AuthController>().clearSharedData();
      Get.toNamed(RouteHelper.getSignInRoute());
    }
  }

  static void _manageLanguage() {
    Get.find<LocalizationController>().saveCacheLanguage(null);
    Get.find<LocalizationController>().searchSelectedLanguage();

    showModalBottomSheet(
      isScrollControlled: true, useRootNavigator: true, context: Get.context!,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(Dimensions.radiusExtraLarge), topRight: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      builder: (context) {
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
          child: const LanguageBottomSheetWidget(),
        );
      },
    ).then((value) => Get.find<LocalizationController>().setLanguage(Get.find<LocalizationController>().getCacheLocaleFromSharedPref()));
  }
}
