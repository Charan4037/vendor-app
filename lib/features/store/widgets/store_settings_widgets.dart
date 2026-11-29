import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/stroke_icon_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// Section of the shop-settings page: a small green icon tile and bold title, then one white card.
class ConfigSection extends StatelessWidget {
  final ProfileTokens t;
  final String icon;
  final String title;
  final List<Widget> children;
  /// Draw a thin line between the children.
  final bool divided;
  const ConfigSection({super.key, required this.t, required this.icon, required this.title, required this.children, this.divided = true});

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = [];
    for(int i = 0; i < children.length; i++) {
      if(i > 0 && divided) {
        rows.add(Divider(height: 1, thickness: 1, color: t.divider));
      }
      rows.add(children[i]);
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
        child: Row(children: [
          Container(
            height: 30, width: 30,
            decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: t.tileBorder)),
            child: Center(child: StrokeIconWidget(icon, size: 16, color: t.brandDark, strokeWidth: 2.1)),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, color: t.text))),
        ]),
      ),

      ConfigCard(t: t, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows)),

    ]);
  }
}

/// The white rounded card every group sits on.
class ConfigCard extends StatelessWidget {
  final ProfileTokens t;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? borderColor;
  const ConfigCard({super.key, required this.t, required this.child, this.padding, this.color, this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, padding: padding,
      decoration: BoxDecoration(
        color: color ?? t.card, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor ?? t.cardBorder), boxShadow: t.cardShadow,
      ),
      child: child,
    );
  }
}

/// A setting with a title, a one line explanation and an on/off switch. The whole row can be tapped.
class ConfigToggleRow extends StatelessWidget {
  final ProfileTokens t;
  final String title;
  final String? description;
  final bool value;
  final VoidCallback onTap;
  /// Switch colour when it is on (the brand green by default).
  final Color? activeColor;
  const ConfigToggleRow({super.key, required this.t, required this.title, this.description, required this.value, required this.onTap, this.activeColor});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value, label: title, container: true,
      child: InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: robotoBold.copyWith(fontSize: 15, color: t.text)),
                if(description != null && description!.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(description!, style: robotoRegular.copyWith(fontSize: 12.5, height: 1.35, color: t.textSecondary)),
                ],
              ]),
            ),
            const SizedBox(width: 8),
            ConfigSwitch(t: t, value: value, onChanged: (_) => onTap(), activeColor: activeColor),
          ]),
        ),
      ),
    );
  }
}

class ConfigSwitch extends StatelessWidget {
  final ProfileTokens t;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color? activeColor;
  const ConfigSwitch({super.key, required this.t, required this.value, required this.onChanged, this.activeColor});

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: 0.85,
      child: CupertinoSwitch(
        value: value, onChanged: onChanged,
        activeTrackColor: activeColor ?? t.brand, inactiveTrackColor: t.switchOff,
      ),
    );
  }
}

/// A toggle row that opens a text box underneath while it is on (GST, extra packaging).
class ConfigToggleWithField extends StatelessWidget {
  final ProfileTokens t;
  final String title;
  final String? description;
  final bool value;
  final VoidCallback onTap;
  final Widget field;
  const ConfigToggleWithField({super.key, required this.t, required this.title, this.description, required this.value, required this.onTap, required this.field});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ConfigToggleRow(t: t, title: title, description: description, value: value, onTap: onTap),
      Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), child: field),
    ]);
  }
}

/// Top card: is the shop taking orders right now, and the switch to open / close it.
///
/// Same meaning as the switch on the Profile page: ON = open for orders.
class StoreAvailabilityCard extends StatelessWidget {
  final ProfileTokens t;
  final String title;
  final String notice;
  final bool isOpen;
  /// Null while the profile is still loading (shows a placeholder); the switch is hidden when the seller may not change it.
  final bool? canChange;
  final bool loading;
  final ValueChanged<bool> onOpenChanged;
  const StoreAvailabilityCard({super.key, required this.t, required this.title, required this.notice, required this.isOpen,
    required this.canChange, required this.loading, required this.onOpenChanged});

  @override
  Widget build(BuildContext context) {
    final Color openColor = t.statusOpenDot;
    final Color stateColor = isOpen ? openColor : const Color(0xFFD9822B);
    final Color bg = isOpen ? t.statusOpenBg : (t.dark ? t.badgeWarnBg : const Color(0xFFFFF4E0));
    final Color border = isOpen ? t.tileBorder : (t.dark ? t.badgeWarnText.withValues(alpha: 0.3) : const Color(0xFFF3D9A4));

    return ConfigCard(
      t: t, color: bg, borderColor: border, padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Row(children: [
          Container(
            height: 44, width: 44,
            decoration: BoxDecoration(
              color: t.dark ? Colors.black.withValues(alpha: 0.25) : Colors.white, borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border, width: 1.5),
            ),
            child: Icon(Icons.storefront_rounded, size: 24, color: stateColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, color: t.text)),
              const SizedBox(height: 3),
              Row(children: [
                Container(height: 8, width: 8, decoration: BoxDecoration(color: stateColor, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Flexible(child: Text(
                  isOpen ? 'store_open_for_orders'.tr : 'currently_unavailable'.tr, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: 13, color: stateColor),
                )),
              ]),
            ]),
          ),
          if(canChange == true) ...[
            const SizedBox(width: 8),
            loading ? Container(height: 30, width: 50, decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(15)))
                : ConfigSwitch(t: t, value: isOpen, onChanged: onOpenChanged),
          ],
        ]),
        const SizedBox(height: 12),

        Text(notice, style: robotoRegular.copyWith(fontSize: 12.5, height: 1.4, color: t.textSecondary)),

      ]),
    );
  }
}

/// The Reset / Update bar pinned to the bottom of the page.
class ConfigBottomBar extends StatelessWidget {
  final ProfileTokens t;
  final Widget reset;
  final Widget update;
  const ConfigBottomBar({super.key, required this.t, required this.reset, required this.update});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: t.card, border: Border(top: BorderSide(color: t.cardBorder)),
        boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x1214201A), blurRadius: 12, offset: Offset(0, -3))],
      ),
      child: SafeArea(top: false, child: Row(children: [
        Expanded(flex: 2, child: reset),
        const SizedBox(width: 12),
        Expanded(flex: 3, child: update),
      ])),
    );
  }
}
