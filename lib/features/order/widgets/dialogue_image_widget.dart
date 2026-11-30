import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/features/order/widgets/camera_button_sheet_widget.dart';

/// "Take a picture": the standard dialog with a close button in the corner and one large soft-green camera tile to tap.
class DialogImageWidget extends StatelessWidget {
  const DialogImageWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius radius = BorderRadius.circular(18);

    return AppDialogShell(
      maxWidth: 380,
      padding: EdgeInsets.zero,
      child: Stack(children: [

        Padding(
          padding: const EdgeInsets.fromLTRB(22, 30, 22, 26),
          child: Column(mainAxisSize: MainAxisSize.min, children: [

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Text(
                'take_a_picture'.tr, textAlign: TextAlign.center,
                style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: t.text),
              ),
            ),
            const SizedBox(height: 20),

            GetBuilder<OrderController>(builder: (orderController) {
              return Container(
                width: double.infinity, height: 120,
                decoration: BoxDecoration(color: t.tileBg, borderRadius: radius, border: Border.all(color: t.tileBorder)),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    borderRadius: radius,
                    onTap: () {
                      // orderController.changeDeliveryImageStatus();
                      if(GetPlatform.isIOS) {
                        Get.find<OrderController>().pickPrescriptionImage(isRemove: false, isCamera: false);
                      }else {
                        Get.bottomSheet(const CameraButtonSheetWidget());
                      }
                    },
                    child: Center(child: Container(
                      height: 60, width: 60,
                      decoration: BoxDecoration(color: t.card, shape: BoxShape.circle, border: Border.all(color: t.tileBorder)),
                      child: Icon(Icons.camera_alt_rounded, color: t.brandDark, size: 28),
                    )),
                  ),
                ),
              );
            }),

          ]),
        ),

        Positioned(
          top: 10, right: 10,
          child: InkWell(
            onTap: () => Get.back(),
            customBorder: const CircleBorder(),
            child: Container(
              height: 32, width: 32,
              decoration: BoxDecoration(color: t.neutralTileBg, shape: BoxShape.circle),
              child: Icon(Icons.close_rounded, size: 18, color: t.neutralIcon),
            ),
          ),
        ),

      ]),
    );
  }
}
