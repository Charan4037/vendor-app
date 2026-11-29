import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sixam_mart_store/common/widgets/stroke_icon_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// A small heading and a white rounded card holding the rows (same look as the Profile page).
class SettingSectionCard extends StatelessWidget {
  final String title;
  final ProfileTokens t;
  final List<Widget> rows;
  const SettingSectionCard({super.key, required this.title, required this.t, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          title.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis,
          style: robotoBold.copyWith(fontSize: 13, letterSpacing: 0.4, color: t.textSecondary),
        ),
      ),
      const SizedBox(height: 8),

      Container(
        decoration: BoxDecoration(
          color: t.card, borderRadius: BorderRadius.circular(18),
          border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          for(int i = 0; i < rows.length; i++) ...[
            rows[i],
            if(i != rows.length - 1)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 66),
                child: Container(height: 1, color: t.divider),
              ),
          ],
        ]),
      ),

    ]);
  }
}

/// Green icon tile, label, and a switch or a value on the right.
class SettingRow extends StatelessWidget {
  final ProfileTokens t;
  final String icon;
  final String title;
  final Widget trailing;
  final VoidCallback onTap;
  /// A risky action (delete account): red icon tile and red text.
  final bool danger;
  const SettingRow({super.key, required this.t, required this.icon, required this.title, required this.trailing, required this.onTap, this.danger = false});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true, label: title,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(children: [

              Container(
                height: 36, width: 36,
                decoration: BoxDecoration(
                  color: danger ? t.danger.withValues(alpha: t.dark ? 0.16 : 0.08) : t.tileBg, borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: danger ? t.dangerBorder : t.tileBorder, width: 1.5),
                ),
                child: Center(child: StrokeIconWidget(icon, size: 19, color: danger ? t.danger : t.brandDark, strokeWidth: 2.1)),
              ),
              const SizedBox(width: 14),

              Expanded(
                child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15, color: danger ? t.danger : t.text)),
              ),
              const SizedBox(width: 8),

              trailing,

            ]),
          ),
        ),
      ),
    );
  }
}

class SettingSwitch extends StatelessWidget {
  final ProfileTokens t;
  final bool value;
  final VoidCallback onChanged;
  const SettingSwitch({super.key, required this.t, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: 0.85,
      child: CupertinoSwitch(
        value: value,
        activeTrackColor: t.brand,
        inactiveTrackColor: t.switchOff,
        onChanged: (_) => onChanged(),
      ),
    );
  }
}

/// Current language with a chevron, shown on the right of the Language row.
class SettingLanguagePill extends StatelessWidget {
  final ProfileTokens t;
  final String name;
  const SettingLanguagePill({super.key, required this.t, required this.name});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 140),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: t.neutralTileBg, borderRadius: BorderRadius.circular(20),
          border: Border.all(color: t.neutralTileBorder),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Flexible(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 13, color: t.text))),
          const SizedBox(width: 4),
          Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: t.chevron),
        ]),
      ),
    );
  }
}

/// The small arrow on the right of a row that opens something.
class SettingChevron extends StatelessWidget {
  final ProfileTokens t;
  const SettingChevron({super.key, required this.t});

  @override
  Widget build(BuildContext context) => Icon(Icons.chevron_right_rounded, size: 24, color: t.chevron);
}
