import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_time_picker_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// One weekday of the opening hours: the day name, a chip for every time slot (tap the cross to
/// remove it), an "Off day" chip when there is none, and a green + button to add a slot.
class DailyTimeWidget extends StatelessWidget {
  final int weekDay;
  final Store store;
  const DailyTimeWidget({super.key, required this.weekDay, required this.store});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    List<Schedules> scheduleList = [];
    for (var schedule in Get.find<StoreController>().scheduleList!) {
      if(schedule.day == weekDay) {
        scheduleList.add(schedule);
      }
    }
    final String dayString = weekDay == 1 ? 'monday' : weekDay == 2 ? 'tuesday' : weekDay == 3 ? 'wednesday' : weekDay == 4
        ? 'thursday' : weekDay == 5 ? 'friday' : weekDay == 6 ? 'saturday' : 'sunday';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

        SizedBox(
          width: 84,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(dayString.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14, color: t.text)),
          ),
        ),

        Expanded(
          child: LayoutBuilder(builder: (context, box) => Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [

            if(scheduleList.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: t.neutralTileBorder)),
                child: Text('off_day'.tr, style: robotoMedium.copyWith(fontSize: 13, color: t.textSecondary)),
              ),

            for(final Schedules schedule in scheduleList)
              Container(
                constraints: BoxConstraints(maxWidth: box.maxWidth),
                padding: const EdgeInsetsDirectional.only(start: 10, end: 4, top: 4, bottom: 4),
                decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: t.tileBorder)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Flexible(child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${DateConverterHelper.convertStringTimeToTime(schedule.openingTime!.substring(0, 5))} '
                          '- ${DateConverterHelper.convertStringTimeToTime(schedule.closingTime!.substring(0, 5))}',
                      style: robotoBold.copyWith(fontSize: 12, color: t.brandDark),
                    ),
                  )),
                  const SizedBox(width: 2),
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      Get.dialog(
                        Builder(
                          builder: (dialogContext) => ConfirmationDialogWidget(
                            icon: Images.warning,
                            description: 'are_you_sure_to_delete_this_schedule'.tr,
                            onYesPressed: () {
                              Navigator.of(dialogContext).pop();
                              Get.find<StoreController>().deleteSchedule(schedule.id, store);
                            },
                          ),
                        ),
                        barrierDismissible: false,
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: Icon(Icons.close_rounded, size: 16, color: t.danger),
                    ),
                  ),
                ]),
              ),

          ])),
        ),
        const SizedBox(width: 8),

        Semantics(
          button: true, label: 'add'.tr,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _showAddDialog(context, t, dayString, scheduleList),
            child: Container(
              height: 34, width: 34,
              decoration: BoxDecoration(color: t.brand, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
            ),
          ),
        ),

      ]),
    );
  }

  void _showAddDialog(BuildContext context, ProfileTokens t, String dayString, List<Schedules> scheduleList) {
    String? openingTime;
    String? closingTime;

    Get.dialog(Dialog(
      backgroundColor: t.card, surfaceTintColor: t.card,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [

          Row(children: [
            Container(
              height: 38, width: 38,
              decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.tileBorder)),
              child: Icon(Icons.schedule_rounded, size: 20, color: t.brandDark),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(
              '${'schedule_for'.tr} ${dayString.tr}', maxLines: 2, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: 16, color: t.text),
            )),
          ]),
          const SizedBox(height: 24),

          Row(children: [
            Expanded(child: CustomTimePickerWidget(
              title: 'open_time'.tr, time: openingTime,
              onTimeChanged: (time) => openingTime = time,
            )),
            const SizedBox(width: 12),

            Expanded(child: CustomTimePickerWidget(
              title: 'close_time'.tr, time: closingTime,
              onTimeChanged: (time) => closingTime = time,
            )),
          ]),
          const SizedBox(height: 24),

          GetBuilder<StoreController>(builder: (storeController) {
            return storeController.scheduleLoading ? const Center(child: CircularProgressIndicator()) : Row(children: [

              Expanded(child: CustomButtonWidget(
                buttonText: 'cancel'.tr,
                color: t.neutralTileBg, textColor: t.text,
                isBorder: true, borderColor: t.neutralTileBorder,
                height: 44, radius: 12,
                onPressed: () => Get.back(),
              )),
              const SizedBox(width: 12),

              Expanded(child: CustomButtonWidget(
                buttonText: 'add'.tr,
                height: 44, radius: 12,
                onPressed: () {
                  bool overlapped = false;
                  if(openingTime != null && closingTime != null) {
                    for(int index=0; index<scheduleList.length; index++) {
                      if(_isUnderTime(scheduleList[index].openingTime!, openingTime!, closingTime)
                          || _isUnderTime(scheduleList[index].closingTime!, openingTime!, closingTime)
                          || _isUnderTime(openingTime!, scheduleList[index].openingTime!, scheduleList[index].closingTime)
                          || _isUnderTime(closingTime!, scheduleList[index].openingTime!, scheduleList[index].closingTime)) {
                        overlapped = true;
                        break;
                      }
                    }
                  }
                  if(openingTime == null) {
                    showCustomSnackBar('pick_start_time'.tr);
                  }else if(closingTime == null) {
                    showCustomSnackBar('pick_end_time'.tr);
                  }else if(DateConverterHelper.convertTimeToDateTime(openingTime!).isAfter(DateConverterHelper.convertTimeToDateTime(openingTime!))) {
                    showCustomSnackBar('closing_time_must_be_after_the_opening_time'.tr);
                  }else if(overlapped) {
                    showCustomSnackBar('this_schedule_is_overlapped'.tr);
                  }else {
                    storeController.addSchedule(Schedules(
                      day: weekDay, openingTime: openingTime, closingTime: closingTime,
                    ), store);
                  }
                },
              )),

            ]);
          }),

        ]),
      ),
    ), barrierDismissible: false);
  }

  bool _isUnderTime(String time, String startTime, String? endTime) {
    return DateConverterHelper.convertTimeToDateTime(time).isAfter(DateConverterHelper.convertTimeToDateTime(startTime))
        && DateConverterHelper.convertTimeToDateTime(time).isBefore(DateConverterHelper.convertTimeToDateTime(endTime!));
  }
}
