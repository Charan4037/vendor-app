import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/banner/controllers/banner_controller.dart';
import 'package:sixam_mart_store/features/campaign/controllers/campaign_controller.dart';
import 'package:sixam_mart_store/features/deliveryman/controllers/deliveryman_controller.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/service_module/order/controllers/booking_controller.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// The "Are you sure?" dialog used all over the app. Same look as the Home page: a rounded sheet, a soft tinted badge with
/// the [icon], a bold title, a softer description, and two 46 px buttons (quiet on the left, main on the right).
/// For the log-out style ([isLogOut]) the left button is the action ("Yes", pale red) and the right one is "No".
class ConfirmationDialogWidget extends StatelessWidget {
  final String icon;
  final String? title;
  final String description;
  final String? adminText;
  final Function onYesPressed;
  final Function? onNoPressed;
  final bool isLogOut;
  final bool isOnNoPressedShow;
  final String? onYesButtonText;
  final String? onNoButtonText;
  const ConfirmationDialogWidget({super.key,
    required this.icon, this.title, required this.description, this.adminText, required this.onYesPressed,
    this.onNoPressed, this.isLogOut = false, this.isOnNoPressedShow = true, this.onYesButtonText, this.onNoButtonText
  });

  /// True while any of the controllers this dialog can act on is saving something.
  static bool _anyBusy() {
    return (Get.isRegistered<DeliveryManController>() && Get.find<DeliveryManController>().isLoading)
        || (Get.isRegistered<StoreController>() && Get.find<StoreController>().isLoading)
        || (Get.isRegistered<CampaignController>() && Get.find<CampaignController>().isLoading)
        || (Get.isRegistered<OrderController>() && Get.find<OrderController>().isLoading)
        || (Get.isRegistered<BannerController>() && Get.find<BannerController>().isLoading)
        || (Get.isRegistered<AuthController>() && Get.find<AuthController>().isLoading)
        || (Get.isRegistered<BookingController>() && Get.find<BookingController>().isLoading);
  }

  /// Rebuilds [child] whenever the controller [T] changes (only if that controller exists).
  static Widget _watch<T extends GetxController>(Widget Function() child) {
    return Get.isRegistered<T>() ? GetBuilder<T>(builder: (_) => child()) : child();
  }

  /// Rebuilds [child] whenever any of the controllers above changes.
  static Widget _watchAll(Widget Function() child) {
    final List<Widget Function(Widget Function())> watchers = [
      _watch<DeliveryManController>, _watch<StoreController>, _watch<CampaignController>, _watch<OrderController>,
      _watch<BannerController>, _watch<AuthController>, _watch<BookingController>,
    ];
    Widget Function() built = child;
    for(final Widget Function(Widget Function()) watcher in watchers) {
      final Widget Function() inner = built;
      built = () => watcher(inner);
    }
    return built();
  }

  @override
  Widget build(BuildContext context) {
    return AppDialogShell(
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          AppDialogIconBubble(image: icon),
          const SizedBox(height: 18),

          AppDialogTexts(title: title, description: description, note: adminText),
          const SizedBox(height: 24),

          _watchAll(() {
            if(_anyBusy()) {
              return const AppDialogBusy();
            }
            return Row(children: [

              if(isOnNoPressedShow) ...[
                Expanded(child: AppDialogButton(
                  label: onNoButtonText ?? (isLogOut ? 'yes'.tr : 'no'.tr),
                  kind: isLogOut ? AppDialogButtonKind.dangerQuiet : AppDialogButtonKind.quiet,
                  onTap: () => isLogOut ? onYesPressed() : onNoPressed != null ? onNoPressed!() : Get.back(),
                )),
                const SizedBox(width: 12),
              ],

              Expanded(child: AppDialogButton(
                label: onYesButtonText ?? (isLogOut ? 'no'.tr : 'yes'.tr),
                onTap: () => isLogOut ? Get.back() : onYesPressed(),
              )),

            ]);
          }),

        ]),
      ),
    );
  }
}
