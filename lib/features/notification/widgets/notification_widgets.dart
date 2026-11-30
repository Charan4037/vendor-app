import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/notification/domain/models/notification_model.dart';
import 'package:sixam_mart_store/features/order/helper/eta_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// When a notification came, in the phone's own time zone (the server sends UTC). Null when the time cannot be read.
DateTime? notificationMoment(NotificationModel n) => EtaHelper.parseServerTime(n.createdAt);

/// "Today", "Yesterday" or "28 Nov 2026".
String notificationDayLabel(DateTime day, {DateTime? now}) {
  final DateTime today = now ?? DateTime.now();
  final int gap = DateTime(today.year, today.month, today.day).difference(DateTime(day.year, day.month, day.day)).inDays;
  if(gap == 0) {
    return 'today'.tr;
  }
  if(gap == 1) {
    return 'yesterday'.tr;
  }
  return DateFormat(day.year == today.year ? 'd MMM' : 'd MMM yyyy').format(day);
}

/// The little round icon of a notification: a receipt for an order alert, a bell for anything else.
IconData notificationIcon(NotificationModel n) {
  final String text = '${n.title ?? ''} ${n.description ?? ''}'.toLowerCase();
  return text.contains('order') ? Icons.receipt_long_rounded : Icons.notifications_rounded;
}

/// "Today" / "Yesterday" / a date, above the notifications of that day.
class NotificationDayHeader extends StatelessWidget {
  final String label;
  const NotificationDayHeader({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      child: Text(label, style: robotoBold.copyWith(fontSize: 13.5, letterSpacing: 0.2, color: t.textMuted)),
    );
  }
}

/// One notification: a round icon (or its picture), the title, two lines of text and the time. A green dot and a soft
/// green tint mark the ones the seller has not seen yet.
class NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final bool unread;
  final VoidCallback onTap;
  const NotificationTile({super.key, required this.notification, required this.unread, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final DateTime? moment = notificationMoment(notification);
    final bool hasImage = notification.imageFullUrl != null && notification.imageFullUrl!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Material(
        color: unread ? (t.dark ? t.brand.withValues(alpha: 0.12) : const Color(0xFFF1F9F4)) : t.card,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap, borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: unread ? (t.dark ? t.brand.withValues(alpha: 0.12) : const Color(0xFFF1F9F4)) : t.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: unread ? t.brand.withValues(alpha: 0.35) : t.cardBorder),
              boxShadow: unread ? null : t.cardShadow,
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

              /// the picture, or a round icon
              hasImage ? ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: CustomImageWidget(isNotification: true, height: 46, width: 46, fit: BoxFit.cover, image: '${notification.imageFullUrl}'),
              ) : Container(
                height: 46, width: 46,
                decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.tileBorder)),
                child: Icon(notificationIcon(notification), size: 23, color: t.brandDark),
              ),
              const SizedBox(width: 12),

              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: Text(
                    notification.title ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: (unread ? robotoBold : robotoMedium).copyWith(fontSize: 15, height: 1.25, color: t.text),
                  )),
                  if(unread) Container(
                    margin: const EdgeInsetsDirectional.only(start: 8, top: 5),
                    height: 9, width: 9, decoration: BoxDecoration(color: t.brand, shape: BoxShape.circle),
                  ),
                ]),
                if((notification.description ?? '').isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(notification.description!, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 13.5, height: 1.35, color: t.textSecondary)),
                ],
                if(moment != null) ...[
                  const SizedBox(height: 8),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.access_time_rounded, size: 13, color: t.textMuted),
                    const SizedBox(width: 4),
                    Text(DateFormat('h:mm a').format(moment), style: robotoMedium.copyWith(fontSize: 12, color: t.textMuted)),
                  ]),
                ],
              ])),

            ]),
          ),
        ),
      ),
    );
  }
}

/// "No notifications yet": a calm empty state.
class NotificationEmpty extends StatelessWidget {
  final String text;
  const NotificationEmpty({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 120, 32, 40),
      child: Column(children: [
        Container(
          height: 84, width: 84,
          decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
          child: Icon(Icons.notifications_none_rounded, size: 40, color: t.brandDark),
        ),
        const SizedBox(height: 18),
        Text(text, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 17, color: t.text)),
      ]),
    );
  }
}
