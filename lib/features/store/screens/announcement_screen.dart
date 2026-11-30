import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:sixam_mart_store/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/store/widgets/announcement_status_bottom_sheet.dart';
import 'package:sixam_mart_store/features/store/widgets/store_settings_widgets.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_text_field_widget.dart';

class AnnouncementScreen extends StatefulWidget {
  final int announcementStatus;
  final String announcementMessage;
  const AnnouncementScreen({super.key, required this.announcementStatus, required this.announcementMessage});

  @override
  State<AnnouncementScreen> createState() => _AnnouncementScreenState();
}
class _AnnouncementScreenState extends State<AnnouncementScreen> {

  final tooltipController = JustTheController();
  final TextEditingController _announcementController = TextEditingController();

  @override
  void initState() {
    Get.find<StoreController>().setAnnouncementStatus(widget.announcementStatus == 1 ? true : false, willUpdate: false);
    _announcementController.text = widget.announcementMessage;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<StoreController>(builder: (storeController) {
        return Scaffold(
          backgroundColor: t.page,
          appBar: CustomAppBarWidget(
            title: 'announcement'.tr,
            menuWidget: Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ConfigSwitch(
                t: t,
                value: storeController.announcementStatus,
                onChanged: (value) {
                  showCustomBottomSheet(child: AnnouncementStatusBottomSheet());
                },
              ),
            ),
          ),

          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(children: [

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  Row(children: [
                    Container(
                      height: 36, width: 36,
                      decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.tileBorder)),
                      child: Icon(Icons.campaign_outlined, size: 20, color: t.brandDark),
                    ),
                    const SizedBox(width: 10),

                    Flexible(child: Text("announcement_content".tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, color: t.text))),
                    const SizedBox(width: 8),

                    JustTheTooltip(
                      backgroundColor: Get.isDarkMode ? Colors.white : Colors.black87,
                      controller: tooltipController,
                      preferredDirection: AxisDirection.down,
                      tailLength: 14,
                      tailBaseWidth: 20,
                      content: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text('this_feature_is_for_sharing_important_information_or_announcements_related_to_the_vendor'.tr,style: robotoRegular.copyWith(color: Theme.of(context).cardColor)),
                      ),
                      child: InkWell(
                        onTap: () => tooltipController.showTooltip(),
                        child: Icon(Icons.info_outline_rounded, size: 18, color: t.textMuted),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 14),

                  CustomTextFieldWidget(
                    hintText: "type_announcement".tr,
                    showLabelText: false,
                    controller: _announcementController,
                    maxLines: 5,
                  ),

                ]),
              ),
              const SizedBox(height: 20),

              !storeController.isLoading ? CustomButtonWidget(
                onPressed: () {
                  if(_announcementController.text.isEmpty) {
                    showCustomSnackBar('enter_announcement'.tr);
                  }else {
                    storeController.updateAnnouncement(storeController.announcementStatus ? 1 : 0, _announcementController.text);
                  }
                },
                buttonText: 'publish'.tr,
              ) : Center(child: CircularProgressIndicator(color: t.brand)),

            ]),
          ),
        );
      }
    );
  }
}
