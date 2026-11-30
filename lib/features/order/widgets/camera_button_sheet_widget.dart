import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// "From camera / From gallery": a rounded sheet with two big soft-green choices side by side.
class CameraButtonSheetWidget extends StatelessWidget {
  const CameraButtonSheetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    Widget choice({required IconData icon, required String label, required bool camera}) {
      final BorderRadius radius = BorderRadius.circular(18);
      return Expanded(
        child: Container(
          decoration: BoxDecoration(color: t.tileBg, borderRadius: radius, border: Border.all(color: t.tileBorder)),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              onTap: () {
                if(Get.isBottomSheetOpen!) {
                  Get.back();
                }
                Get.find<OrderController>().pickPrescriptionImage(isRemove: false, isCamera: camera);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    height: 64, width: 64,
                    decoration: BoxDecoration(color: t.card, shape: BoxShape.circle, border: Border.all(color: t.tileBorder)),
                    child: Icon(icon, size: 30, color: t.brandDark),
                  ),
                  const SizedBox(height: 12),
                  Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 14, color: t.text)),
                ]),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      width: 500,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        color: t.card,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              height: 4, width: 40,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), color: t.divider),
            ),
            const SizedBox(height: 22),

            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                choice(icon: Icons.camera_alt_rounded, label: 'from_camera'.tr, camera: true),
                const SizedBox(width: 14),
                choice(icon: Icons.photo_library_rounded, label: 'from_gallery'.tr, camera: false),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
