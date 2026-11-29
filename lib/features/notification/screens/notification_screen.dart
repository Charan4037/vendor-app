import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/notification/controllers/notification_controller.dart';
import 'package:sixam_mart_store/features/notification/widgets/notification_widgets.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/features/notification/widgets/notification_dialog_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotificationScreen extends StatefulWidget {
  final bool fromNotification;
  const NotificationScreen({super.key, this.fromNotification = false});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {

  /// How many notifications the seller had already seen when this page was opened. The newest ones beyond that are
  /// "new" and are highlighted (the count is saved as soon as the page shows them, so it has to be read first).
  late final int _seenBefore;

  @override
  void initState() {
    super.initState();

    _seenBefore = Get.find<NotificationController>().getSeenNotificationCount() ?? 0;
    Get.find<NotificationController>().getNotificationList();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return PopScope(
      canPop: Navigator.canPop(context),
      onPopInvokedWithResult: (didPop, result) {
        if(widget.fromNotification && !didPop) {
          Get.offAllNamed(RouteHelper.getInitialRoute());
        } else {
          return;
        }
      },
      child: Scaffold(
        backgroundColor: t.page,
        appBar: CustomAppBarWidget(title: 'notification'.tr, onTap: (){
          if(widget.fromNotification){
            Get.offAllNamed(RouteHelper.getInitialRoute());
          }else{
            Get.back();
          }
        }),
        body: GetBuilder<NotificationController>(builder: (notificationController) {
          if(notificationController.notificationList == null) {
            return const Center(child: CircularProgressIndicator());
          }
          notificationController.saveSeenNotificationCount(notificationController.notificationList!.length);

          final list = notificationController.notificationList!;

          /// pulling down works on a short list and on an empty page too
          if(list.isEmpty) {
            return RefreshIndicator(
              color: t.brand,
              onRefresh: () async => await notificationController.getNotificationList(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [NotificationEmpty(text: 'no_notification_found'.tr)],
              ),
            );
          }

          /// day headings ("Today", "Yesterday", "27 Nov") between the notifications, newest first
          final List<Object> rows = [];
          DateTime? lastDay;
          for(int index = 0; index < list.length; index++) {
            final DateTime? moment = notificationMoment(list[index]);
            final DateTime? day = moment == null ? null : DateTime(moment.year, moment.month, moment.day);
            if(day != null && day != lastDay) {
              rows.add(notificationDayLabel(day));
              lastDay = day;
            } else if(day == null && lastDay == null && index == 0) {
              rows.add(DateConverterHelper.dateTimeStringToDateOnly(list[index].createdAt!));
            }
            rows.add(index);
          }
          final int unreadCount = (list.length - _seenBefore).clamp(0, list.length);

          return RefreshIndicator(
            color: t.brand,
            onRefresh: () async => await notificationController.getNotificationList(),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 28),
              itemCount: rows.length,
              itemBuilder: (context, position) {
                final Object row = rows[position];
                if(row is String) {
                  return NotificationDayHeader(label: row);
                }
                final int index = row as int;
                return NotificationTile(
                  notification: list[index],
                  unread: index < unreadCount,
                  onTap: () {
                    showDialog(context: context, builder: (BuildContext context) {
                      return NotificationDialogWidget(notificationModel: list[index]);
                    });
                  },
                );
              },
            ),
          );
        }),
      ),
    );
  }
}
