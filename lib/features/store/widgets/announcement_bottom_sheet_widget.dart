import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/app_dialog_widgets.dart';
import '../../../common/widgets/custom_bottom_sheet_widget.dart';
import '../../../common/widgets/custom_snackbar_widget.dart';
import '../../../common/widgets/custom_text_field_widget.dart';
import '../../../util/styles.dart';
import '../../menu/widgets/profile_tokens.dart';
import '../controllers/store_controller.dart';
import 'announcement_status_bottom_sheet.dart';
import 'store_settings_widgets.dart';

void showAnnouncementBottomSheet({
  required BuildContext context,
  required int announcementStatus,
  required String announcementMessage,
}) {
  final TextEditingController announcementController = TextEditingController(text: announcementMessage);

  final bool initialStatus = announcementStatus == 1;

  final storeController = Get.find<StoreController>();
  storeController.setAnnouncementStatus(initialStatus, willUpdate: false);

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      final ProfileTokens t = ProfileTokens.of(context);

      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: GetBuilder<StoreController>(
              builder: (storeController) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    Center(child: Container(
                      height: 4, width: 40,
                      decoration: BoxDecoration(color: t.cardBorder, borderRadius: BorderRadius.circular(4)),
                    )),
                    const SizedBox(height: 14),

                    Row(children: [
                      Expanded(child: Text('make_announcement'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 19, color: t.text))),
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 36, width: 36,
                          decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.neutralTileBorder)),
                          child: Icon(Icons.close_rounded, size: 20, color: t.neutralIcon),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 16),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: t.page, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.cardBorder)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('announcement_visibility'.tr, style: robotoBold.copyWith(fontSize: 15, color: t.text)),
                        const SizedBox(height: 2),
                        Text('announcement_notice'.tr, style: robotoRegular.copyWith(fontSize: 12.5, height: 1.4, color: t.textMuted)),
                        const SizedBox(height: 12),

                        Container(
                          padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
                          decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.cardBorder)),
                          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Expanded(child: Text('status'.tr, style: robotoMedium.copyWith(fontSize: 14.5, color: t.text))),
                            ConfigSwitch(
                              t: t,
                              value: storeController.announcementStatus,
                              onChanged: (value) {
                                showCustomBottomSheet(
                                  child: AnnouncementStatusBottomSheet(),
                                );
                              },
                            ),
                          ]),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 12),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: t.page, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.cardBorder)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text("announcement_content".tr, style: robotoBold.copyWith(fontSize: 15, color: t.text)),
                        const SizedBox(height: 12),
                        CustomTextFieldWidget(hintText: "type_announcement".tr, showLabelText: false, controller: announcementController, maxLines: 5, maxLength: 100),
                      ]),
                    ),
                    const SizedBox(height: 18),

                    !storeController.isLoading
                        ? Row(children: [
                            Expanded(child: AppDialogButton(
                                onTap: () {announcementController.text = announcementMessage; storeController.setAnnouncementStatus(initialStatus, willUpdate: true);},
                                label: 'reset'.tr, kind: AppDialogButtonKind.quiet,
                            )),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppDialogButton(onTap: () {
                                if (announcementController.text.isEmpty) {
                                  showCustomSnackBar('enter_announcement'.tr);
                                } else {
                                  storeController.updateAnnouncement(
                                    storeController.announcementStatus ? 1 : 0,
                                    announcementController.text,
                                  );
                                  Navigator.pop(context);
                                }},
                                label: 'submit'.tr),
                            ),
                          ],
                        )
                        : const AppDialogBusy(),
                  ],
                );
              },
            ),
          ),
        ),
      );
    },
  );
}
