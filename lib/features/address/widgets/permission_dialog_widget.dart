import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/util/styles.dart';

class PermissionDialogWidget extends StatelessWidget {
  const PermissionDialogWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AppDialogShell(
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          const AppDialogIconBubble(icon: Icons.add_location_alt_rounded),
          const SizedBox(height: 18),

          Text(
            'you_denied_location_permission'.tr, textAlign: TextAlign.center,
            style: robotoBold.copyWith(fontSize: 17, height: 1.35, color: AppDialogColors.of(context).text),
          ),
          const SizedBox(height: 24),

          Row(children: [
            Expanded(
              child: AppDialogButton(
                label: 'close'.tr,
                kind: AppDialogButtonKind.quiet,
                onTap: () => Navigator.pop(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: AppDialogButton(label: 'settings'.tr, onTap: () async {
              await Geolocator.openAppSettings();
              Get.back();
            })),
          ]),

        ]),
      ),
    );
  }
}
