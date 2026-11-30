import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// Small building blocks shared by the "offers" pages (coupons, banners, campaigns, BOGO, happy hour, advertisements), so all of
/// them look like the finished pages: white rounded cards with a thin border on the light page, soft green tiles, tinted pills,
/// sliding switches, rounded bottom sheets with a drag handle.

/// The white rounded card. Pass [onTap] to make the whole card tappable.
class OfferSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? color;
  final Clip clipBehavior;
  const OfferSurface({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.radius = 20, this.onTap, this.color, this.clipBehavior = Clip.none});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius border = BorderRadius.circular(radius);

    final Widget body = Container(
      width: double.infinity,
      padding: padding,
      clipBehavior: clipBehavior,
      decoration: BoxDecoration(color: color ?? t.card, borderRadius: border, border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
      child: child,
    );

    if(onTap == null) {
      return body;
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(borderRadius: border, onTap: onTap, child: body),
    );
  }
}

/// A form section: a card with a bold [title], a muted [subtitle] and the fields underneath.
class OfferSectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool required;
  final Widget child;
  const OfferSectionCard({super.key, required this.title, this.subtitle, this.required = false, required this.child});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return OfferSurface(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text.rich(
          TextSpan(text: title, children: required ? [TextSpan(text: ' *', style: robotoBold.copyWith(color: t.danger))] : null),
          style: robotoBold.copyWith(fontSize: 16.5, height: 1.25, color: t.text),
        ),
        if(subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(subtitle!, style: robotoRegular.copyWith(fontSize: 13, height: 1.35, color: t.textMuted)),
        ],
        const SizedBox(height: 16),
        child,
      ]),
    );
  }
}

/// A rounded square with an icon (or any [child]) on a soft tile. Green by default, grey when [neutral].
class OfferIconTile extends StatelessWidget {
  final IconData? icon;
  final Widget? child;
  final double size;
  final bool neutral;
  final Color? iconColor;
  const OfferIconTile({super.key, this.icon, this.child, this.size = 44, this.neutral = false, this.iconColor});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      height: size, width: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: neutral ? t.neutralTileBg : t.tileBg,
        borderRadius: BorderRadius.circular(size * 0.32),
        border: Border.all(color: neutral ? t.neutralTileBorder : t.tileBorder),
      ),
      child: child ?? Icon(icon, size: size * 0.5, color: iconColor ?? (neutral ? t.neutralIcon : t.brandDark)),
    );
  }
}

enum OfferPillKind { success, info, warning, danger, neutral }

/// The pill kind a status word belongs to (approved / running = green, pending = blue, paused = amber, denied / rejected = red,
/// expired and anything else = grey).
OfferPillKind offerPillKindOf(String? status) {
  switch(status) {
    case 'approved': case 'running': case 'confirmed': case 'joined': case 'active': case 'running_now':
      return OfferPillKind.success;
    case 'pending': case 'admin_requested': case 'new':
      return OfferPillKind.info;
    case 'paused': case 'on_hold':
      return OfferPillKind.warning;
    case 'denied': case 'rejected': case 'cancelled': case 'canceled':
      return OfferPillKind.danger;
    default:
      return OfferPillKind.neutral;
  }
}

/// A small tinted pill for a status or a count.
class OfferPill extends StatelessWidget {
  final String text;
  final OfferPillKind kind;
  final IconData? icon;
  final bool dot;
  final double fontSize;
  const OfferPill({super.key, required this.text, this.kind = OfferPillKind.neutral, this.icon, this.dot = false, this.fontSize = 12});

  static (Color bg, Color border, Color fg) colors(ProfileTokens t, OfferPillKind kind) {
    switch(kind) {
      case OfferPillKind.success:
        return (t.tileBg, t.tileBorder, t.brandDark);
      case OfferPillKind.info:
        return t.dark
            ? (const Color(0xFF5C8FFC).withValues(alpha: 0.16), const Color(0xFF5C8FFC).withValues(alpha: 0.4), const Color(0xFF9DBCFF))
            : (const Color(0xFFE8F0FE), const Color(0xFFC5D7F7), const Color(0xFF245BD1));
      case OfferPillKind.warning:
        return (t.badgeWarnBg, t.planAccent.withValues(alpha: t.dark ? 0.4 : 0.55), t.badgeWarnText);
      case OfferPillKind.danger:
        return t.dark
            ? (t.danger.withValues(alpha: 0.16), t.dangerBorder, t.danger)
            : (const Color(0xFFFEF2F2), t.dangerBorder, t.danger);
      case OfferPillKind.neutral:
        return (t.neutralTileBg, t.neutralTileBorder, t.textMuted);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final (Color bg, Color border, Color fg) = colors(t, kind);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20), border: Border.all(color: border)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if(dot) ...[
          Container(height: 7, width: 7, decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
          const SizedBox(width: 6),
        ],
        if(icon != null) ...[
          Icon(icon, size: fontSize + 2, color: fg),
          const SizedBox(width: 4),
        ],
        Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: fontSize, color: fg))),
      ]),
    );
  }
}

/// A soft tinted circle with an icon (or [child]) and a bold line of text, for a list with nothing in it.
class OfferEmptyState extends StatelessWidget {
  final IconData? icon;
  final Widget? image;
  final String text;
  final String? subText;
  final Widget? action;
  const OfferEmptyState({super.key, this.icon, this.image, required this.text, this.subText, this.action});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 80, 32, 40),
      child: SizedBox(width: double.infinity, child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          height: 84, width: 84,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
          child: image ?? Icon(icon ?? Icons.inbox_outlined, size: 38, color: t.brandDark),
        ),
        const SizedBox(height: 18),
        Text(text, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 17, height: 1.3, color: t.text)),
        if(subText != null && subText!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(subText!, textAlign: TextAlign.center, style: robotoRegular.copyWith(fontSize: 14, height: 1.45, color: t.textMuted)),
        ],
        if(action != null) ...[
          const SizedBox(height: 24),
          action!,
        ],
      ])),
    );
  }
}

/// The green round "add" button on the lists.
class OfferAddButton extends StatelessWidget {
  final String heroTag;
  final VoidCallback onPressed;
  const OfferAddButton({super.key, required this.heroTag, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return FloatingActionButton(
      heroTag: heroTag,
      elevation: t.dark ? 0 : 4,
      backgroundColor: t.brand,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      onPressed: onPressed,
      child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
    );
  }
}

/// A small round-cornered square button with an icon (the "more" menu, edit, delete on the cards).
class OfferSquareIcon extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final Color? background;
  final Color? border;
  final double size;
  final double iconSize;
  const OfferSquareIcon({super.key, required this.icon, this.color, this.background, this.border, this.size = 40, this.iconSize = 22});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      height: size, width: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background ?? t.neutralTileBg, borderRadius: BorderRadius.circular(size * 0.32),
        border: Border.all(color: border ?? t.neutralTileBorder),
      ),
      child: Icon(icon, size: iconSize, color: color ?? t.neutralIcon),
    );
  }
}

/// One row of a popup menu: a small tile with an icon and the label.
class OfferMenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool danger;
  final Widget? trailing;
  const OfferMenuRow({super.key, required this.icon, required this.label, this.danger = false, this.trailing});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color color = danger ? t.danger : t.text;

    return Row(children: [
      Container(
        height: 30, width: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: danger ? t.danger.withValues(alpha: t.dark ? 0.16 : 0.08) : t.neutralTileBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 17, color: danger ? t.danger : t.neutralIcon),
      ),
      const SizedBox(width: 12),
      Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14, color: color))),
      if(trailing != null) ...[const SizedBox(width: 10), trailing!],
    ]);
  }
}

/// A small on/off switch that only draws the state (the tap is handled by whatever wraps it, e.g. a popup menu entry).
class OfferMiniSwitch extends StatelessWidget {
  final bool value;
  const OfferMiniSwitch({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 24, width: 42,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: value ? t.brand : t.switchOff, borderRadius: BorderRadius.circular(20)),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 200),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(height: 18, width: 18, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
      ),
    );
  }
}

/// A sliding switch for a few choices (like the languages of a form): all of them are in a soft pill and a white chip slides to the
/// chosen one. With many or long choices the pill scrolls sideways instead of squeezing them.
class OfferSlidingTabs extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final double height;
  const OfferSlidingTabs({super.key, required this.labels, required this.selectedIndex, required this.onChanged, this.height = 48});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final int n = labels.length;

    return LayoutBuilder(builder: (context, constraints) {
      const double inner = 4;
      final double available = (constraints.maxWidth.isFinite ? constraints.maxWidth : 320) - inner * 2 - 2;
      final double segment = math.max(available / math.max(n, 1), n > 1 ? 104 : 0);
      final double total = segment * n;
      final bool scrolls = total > available + 0.5;
      final double segmentWidth = scrolls ? segment : available / math.max(n, 1);

      final Widget track = SizedBox(
        width: segmentWidth * n, height: height - inner * 2 - 2,
        child: Stack(children: [

          AnimatedPositioned(
            duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic,
            left: segmentWidth * selectedIndex, top: 0, bottom: 0, width: segmentWidth,
            child: Container(
              decoration: BoxDecoration(
                color: t.brand, borderRadius: BorderRadius.circular(14),
                boxShadow: t.segmentChipShadow,
              ),
            ),
          ),

          Row(children: [
            for(int i = 0; i < n; i++)
              SizedBox(width: segmentWidth, child: Semantics(
                button: true, selected: i == selectedIndex, label: labels[i],
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(i),
                  child: Center(child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 220),
                        style: (i == selectedIndex ? robotoBold : robotoMedium).copyWith(fontSize: 14, color: i == selectedIndex ? Colors.white : t.textSecondary),
                        child: Text(labels[i], maxLines: 1),
                      ),
                    ),
                  )),
                ),
              )),
          ]),

        ]),
      );

      return Container(
        height: height, padding: const EdgeInsets.all(inner),
        decoration: BoxDecoration(color: t.segmentTrack, borderRadius: BorderRadius.circular(18)),
        child: scrolls ? SingleChildScrollView(scrollDirection: Axis.horizontal, child: track) : track,
      );
    });
  }
}

/// A row of pill chips that scrolls sideways (status filters). The chosen one is filled green, the others are outlined; an optional
/// count sits in a small badge.
class OfferChipTabs extends StatelessWidget {
  final List<String> labels;
  final List<int?>? counts;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final EdgeInsetsGeometry padding;
  const OfferChipTabs({super.key, required this.labels, this.counts, required this.selectedIndex, required this.onChanged, this.padding = const EdgeInsets.symmetric(horizontal: 16)});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final bool selected = index == selectedIndex;
          final int? count = (counts != null && index < counts!.length) ? counts![index] : null;

          return Semantics(
            button: true, selected: selected, label: labels[index],
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: selected ? t.brand : t.card, borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: selected ? t.brand : t.cardBorder),
                  boxShadow: selected ? null : t.cardShadow,
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(labels[index], maxLines: 1, style: (selected ? robotoBold : robotoMedium).copyWith(fontSize: 13.5, color: selected ? Colors.white : t.textSecondary)),
                  if(count != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: selected ? Colors.white.withValues(alpha: 0.22) : t.neutralTileBg, borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('$count', maxLines: 1, style: robotoBold.copyWith(fontSize: 12, color: selected ? Colors.white : t.textMuted)),
                    ),
                  ],
                ]),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A round tinted badge for the top of a sheet, with an asset [image] or an [icon] inside.
class OfferBubble extends StatelessWidget {
  final String? image;
  final Widget? imageWidget;
  final IconData? icon;
  final bool positive;
  final double size;
  const OfferBubble({super.key, this.image, this.imageWidget, this.icon, this.positive = false, this.size = 72});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      height: size, width: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: positive ? t.tileBg : (t.dark ? t.danger.withValues(alpha: 0.16) : const Color(0xFFFFEFEA)),
        shape: BoxShape.circle,
        border: positive ? Border.all(color: t.tileBorder, width: 1.5) : null,
      ),
      child: imageWidget ?? (image != null
          ? Image.asset(image!, width: size * 0.5, height: size * 0.5, fit: BoxFit.contain)
          : Icon(icon ?? Icons.priority_high_rounded, size: size * 0.46, color: positive ? t.brandDark : t.danger)),
    );
  }
}

/// The look of every bottom sheet: white, rounded at the top (24), a small grey drag handle, 20 px padding. The [child] scrolls when
/// the screen is short (or the keyboard is open); an optional [footer] (the buttons) stays at the bottom.
class OfferSheetFrame extends StatelessWidget {
  final Widget child;
  final Widget? footer;
  final String? title;
  final VoidCallback? onClose;
  final bool showHandle;
  const OfferSheetFrame({super.key, required this.child, this.footer, this.title, this.onClose, this.showHandle = true});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final double keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: t.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: keyboard),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [

            if(showHandle) Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 6),
              child: Center(child: Container(
                height: 4, width: 40,
                decoration: BoxDecoration(color: t.dark ? Colors.white.withValues(alpha: 0.25) : const Color(0xFFCBD3CE), borderRadius: BorderRadius.circular(2)),
              )),
            ),

            if(title != null || onClose != null) Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
              child: Row(children: [
                Expanded(child: Text(title ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 18, height: 1.25, color: t.text))),
                if(onClose != null) IconButton(
                  onPressed: onClose, visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.close_rounded, size: 22, color: t.textMuted),
                ),
              ]),
            ),

            Flexible(child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: child,
            )),

            if(footer != null) Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: t.divider))),
              child: footer,
            ),

          ]),
        ),
      ),
    );
  }
}

/// Two buttons side by side for a sheet or dialog: a quiet one (grey) and a main one.
class OfferButtonRow extends StatelessWidget {
  final Widget secondary;
  final Widget primary;
  const OfferButtonRow({super.key, required this.secondary, required this.primary});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: secondary),
      const SizedBox(width: 12),
      Expanded(child: primary),
    ]);
  }
}

/// One "label ... value" line inside a card, with a thin divider under it.
class OfferInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showDivider;
  final Color? valueColor;
  final TextDirection? valueDirection;
  const OfferInfoRow({super.key, required this.label, required this.value, this.showDivider = true, this.valueColor, this.valueDirection});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Flexible(flex: 5, child: Text(label, style: robotoRegular.copyWith(fontSize: 13.5, height: 1.3, color: t.textMuted))),
          const SizedBox(width: 12),
          Expanded(flex: 6, child: Text(
            value, textAlign: TextAlign.end, textDirection: valueDirection,
            style: robotoBold.copyWith(fontSize: 13.5, height: 1.3, color: valueColor ?? t.text),
          )),
        ]),
      ),
      if(showDivider) Divider(height: 1, thickness: 1, color: t.divider),
    ]);
  }
}
