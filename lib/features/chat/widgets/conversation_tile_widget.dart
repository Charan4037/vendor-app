import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// "1:48 PM" for today, "Yesterday", or "28 Nov" / "19 Sep 2025" for older chats. Empty when the time cannot be read.
String conversationTimeLabel(String? serverTime, {DateTime? now}) {
  if(serverTime == null || serverTime.isEmpty) {
    return '';
  }
  try {
    final DateTime moment = DateConverterHelper.dateTimeStringToDate(serverTime);
    final DateTime today = now ?? DateTime.now();
    final int gap = DateTime(today.year, today.month, today.day).difference(DateTime(moment.year, moment.month, moment.day)).inDays;
    if(gap == 0) {
      return DateFormat('h:mm a').format(moment);
    }
    if(gap == 1) {
      return 'yesterday'.tr;
    }
    return DateFormat(moment.year == today.year ? 'd MMM' : 'd MMM yyyy').format(moment);
  }catch(_) {
    return '';
  }
}

/// One chat as its own card. A big round picture (or the person's first letter), the name with the time on the same line, the
/// latest message in one line, and a small row at the bottom with the role and - when something is new - a green count.
/// Chats with something new have a soft green card and a green ring around the picture.
class ConversationTile extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final String roleLabel;
  final String preview;
  final bool previewIsImage;
  final String timeLabel;
  final int unreadCount;
  final bool showUnreadNumber;
  final VoidCallback onTap;
  const ConversationTile({
    super.key, required this.name, required this.imageUrl, required this.roleLabel, required this.preview, this.previewIsImage = false,
    required this.timeLabel, required this.unreadCount, this.showUnreadNumber = true, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool unread = unreadCount > 0;
    final BorderRadius radius = BorderRadius.circular(22);
    final Color cardColor = unread ? (t.dark ? t.brand.withValues(alpha: 0.12) : const Color(0xFFF1F9F4)) : t.card;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: cardColor, borderRadius: radius,
        child: InkWell(
          onTap: onTap, borderRadius: radius,
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
            decoration: BoxDecoration(
              color: cardColor, borderRadius: radius,
              border: Border.all(color: unread ? t.brand.withValues(alpha: 0.35) : t.cardBorder),
              boxShadow: unread ? null : t.cardShadow,
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

              _Avatar(name: name, imageUrl: imageUrl, ring: unread),
              const SizedBox(width: 14),

              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                /// name and time
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  Expanded(child: Text(
                    name, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: robotoBold.copyWith(fontSize: 16.5, height: 1.2, color: t.text),
                  )),
                  const SizedBox(width: 8),
                  Text(timeLabel, maxLines: 1, style: robotoMedium.copyWith(fontSize: 12, color: unread ? t.brand : t.textMuted)),
                ]),
                const SizedBox(height: 6),

                /// the latest message
                Row(children: [
                  if(previewIsImage) ...[
                    Icon(Icons.image_outlined, size: 17, color: unread ? t.text : t.textMuted),
                    const SizedBox(width: 6),
                  ],
                  Expanded(child: Text(
                    preview.isNotEmpty ? preview : ' ', maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: (unread ? robotoMedium : robotoRegular).copyWith(fontSize: 14, height: 1.25, color: unread ? t.text : t.textMuted),
                  )),
                ]),
                const SizedBox(height: 10),

                /// role on the left, the new-messages count on the right
                Row(children: [
                  if(roleLabel.isNotEmpty) Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.tileBorder)),
                    child: Text(roleLabel, maxLines: 1, style: robotoMedium.copyWith(fontSize: 11.5, height: 1.2, color: t.brandDark)),
                  ),
                  const Spacer(),
                  if(unread) (showUnreadNumber ? Container(
                    constraints: const BoxConstraints(minWidth: 24),
                    height: 24, padding: const EdgeInsets.symmetric(horizontal: 7),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: t.brand, borderRadius: BorderRadius.circular(12)),
                    child: Text(unreadCount > 99 ? '99+' : '$unreadCount', style: robotoBold.copyWith(fontSize: 12.5, height: 1.1, color: Colors.white)),
                  ) : Container(height: 12, width: 12, margin: const EdgeInsets.only(right: 6), decoration: BoxDecoration(color: t.brand, shape: BoxShape.circle)))
                  else SizedBox(height: roleLabel.isEmpty ? 24 : 0),
                ]),

              ])),

            ]),
          ),
        ),
      ),
    );
  }
}

/// Round picture; the person's first letter on a soft green circle when there is no picture (or it cannot be loaded).
class _Avatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final bool ring;
  const _Avatar({required this.name, required this.imageUrl, required this.ring});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final String initial = name.trim().isNotEmpty ? name.trim().characters.first.toUpperCase() : '?';

    final Widget letter = Container(
      color: t.tileBg, alignment: Alignment.center,
      child: Text(initial, style: robotoBold.copyWith(fontSize: 24, color: t.brandDark)),
    );

    return Container(
      height: 62, width: 62, padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: ring ? t.brand : t.tileBorder, width: ring ? 2 : 1.2)),
      child: ClipOval(
        child: (imageUrl == null || imageUrl!.isEmpty) ? letter : Image.network(
          imageUrl!, fit: BoxFit.cover,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) => (frame == null && !wasSynchronouslyLoaded) ? letter : child,
          errorBuilder: (context, error, stack) => letter,
        ),
      ),
    );
  }
}
