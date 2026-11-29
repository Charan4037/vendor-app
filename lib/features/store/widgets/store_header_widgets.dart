import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/stroke_icon_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_icons.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// Colour family of a stat card (soft tinted background, matching border and icon colour).
enum StoreStatTone { green, blue, amber }

class _ToneColors {
  final Color bg;
  final Color border;
  final Color icon;
  const _ToneColors(this.bg, this.border, this.icon);

  static _ToneColors of(StoreStatTone tone, bool dark) {
    switch(tone) {
      case StoreStatTone.green:
        return dark ? _ToneColors(const Color(0xFF1F7A45).withValues(alpha: 0.18), const Color(0xFF1F7A45).withValues(alpha: 0.45), const Color(0xFF5FD08D))
            : const _ToneColors(Color(0xFFE9F5EE), Color(0xFFC3E0CE), Color(0xFF1F7A45));
      case StoreStatTone.blue:
        return dark ? _ToneColors(const Color(0xFF4C6EF5).withValues(alpha: 0.18), const Color(0xFF4C6EF5).withValues(alpha: 0.45), const Color(0xFF9DB1FF))
            : const _ToneColors(Color(0xFFEAF0FD), Color(0xFFC9D7F7), Color(0xFF3556C9));
      case StoreStatTone.amber:
        return dark ? _ToneColors(const Color(0xFFF5C451).withValues(alpha: 0.15), const Color(0xFFF5C451).withValues(alpha: 0.4), const Color(0xFFF5C451))
            : const _ToneColors(Color(0xFFFFF3DC), Color(0xFFF4DCA8), Color(0xFFB86A00));
    }
  }
}

/// Stat card of the shop header: icon chip on top, the number, then the label.
class StoreStatTile extends StatelessWidget {
  final ProfileTokens t;
  final String label;
  final String icon;
  final StoreStatTone tone;
  final Widget value;
  final VoidCallback? onTap;
  const StoreStatTile({super.key, required this.t, required this.label, required this.icon, required this.tone, required this.value, this.onTap});

  @override
  Widget build(BuildContext context) {
    final _ToneColors c = _ToneColors.of(tone, t.dark);

    return Semantics(
      button: onTap != null, label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            color: c.bg, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.border),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            Row(children: [
              Container(
                height: 30, width: 30,
                decoration: BoxDecoration(
                  color: t.dark ? Colors.black.withValues(alpha: 0.25) : Colors.white, borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: c.border),
                ),
                child: Center(child: StrokeIconWidget(icon, size: 16, color: c.icon, strokeWidth: 2.1)),
              ),
              if(onTap != null) ...[
                const Spacer(),
                Icon(Icons.arrow_forward_ios_rounded, size: 12, color: c.icon.withValues(alpha: 0.7)),
              ],
            ]),
            const SizedBox(height: 10),

            value,
            const SizedBox(height: 1),

            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, color: t.textSecondary)),

          ]),
        ),
      ),
    );
  }
}

/// Small "Open for orders" / "Closed" pill that sits on the cover photo.
class StoreStatusPill extends StatelessWidget {
  final bool open;
  const StoreStatusPill({super.key, required this.open});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.95), borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(height: 8, width: 8, decoration: BoxDecoration(color: open ? const Color(0xFF1F9D55) : const Color(0xFF8A948E), shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(
          open ? 'store_open_for_orders'.tr : 'store_closed'.tr,
          style: robotoBold.copyWith(fontSize: 12, color: const Color(0xFF0F1A14)),
        ),
      ]),
    );
  }
}

/// "Make an announcement" card: warm tint, icon tile, text, and the Create button.
class StoreAnnouncementCard extends StatelessWidget {
  final ProfileTokens t;
  final VoidCallback onCreate;
  const StoreAnnouncementCard({super.key, required this.t, required this.onCreate});

  @override
  Widget build(BuildContext context) {
    final Color bg = t.dark ? t.badgeWarnBg : const Color(0xFFFFF4E0);
    final Color border = t.dark ? t.badgeWarnText.withValues(alpha: 0.3) : const Color(0xFFF3D9A4);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18), border: Border.all(color: border)),
      child: Row(children: [

        Container(
          height: 42, width: 42,
          decoration: BoxDecoration(
            color: t.dark ? Colors.black.withValues(alpha: 0.2) : Colors.white, borderRadius: BorderRadius.circular(13),
            border: Border.all(color: border, width: 1.5),
          ),
          child: Center(child: StrokeIconWidget(ProfileIcons.advertisements, size: 21, color: t.badgeWarnText, strokeWidth: 2)),
        ),
        const SizedBox(width: 12),

        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('make_announcement'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15, color: t.text)),
            const SizedBox(height: 2),
            Text(
              'This Will be Shown in the user app/web.'.tr, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: robotoRegular.copyWith(fontSize: 12.5, color: t.textSecondary),
            ),
          ]),
        ),
        const SizedBox(width: 10),

        Material(
          color: t.brand, borderRadius: BorderRadius.circular(11),
          child: InkWell(
            onTap: onCreate, borderRadius: BorderRadius.circular(11),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text('create'.tr, style: robotoBold.copyWith(fontSize: 13.5, color: Colors.white)),
            ),
          ),
        ),

      ]),
    );
  }
}
