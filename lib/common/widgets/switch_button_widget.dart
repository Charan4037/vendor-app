import 'package:flutter/material.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// A rounded card row: soft icon tile, title (and a muted description) and either an on/off switch or the chosen language.
class SwitchButtonWidget extends StatelessWidget {
  final IconData? icon;
  final String title;
  final bool? isButtonActive;
  final Function onTap;
  final String? description;
  final String? languageName;
  const SwitchButtonWidget({super.key, this.icon, required this.title, required this.onTap, this.isButtonActive, this.description, this.languageName});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius radius = BorderRadius.circular(18);

    return Container(
      decoration: BoxDecoration(color: t.card, borderRadius: radius, border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap as void Function()?,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.fromLTRB(14, isButtonActive != null ? 10 : 14, 14, isButtonActive != null ? 10 : 14),
            child: Row(children: [

              if(icon != null) ...[
                Container(
                  height: 40, width: 40,
                  decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.tileBorder)),
                  child: Icon(icon, size: 21, color: t.brandDark),
                ),
                const SizedBox(width: 12),
              ],

              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15, color: t.text)),

                  if(description != null) Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(description!, maxLines: 3, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 12.5, height: 1.35, color: t.textMuted)),
                  ),

                ]),
              ),

              if(isButtonActive != null) ...[
                const SizedBox(width: 8),
                Switch(
                  value: isButtonActive!,
                  onChanged: (bool? value) => onTap(),
                ),
              ] else if(languageName != null) ...[
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: t.neutralTileBg, borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: t.neutralTileBorder),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(languageName!, style: robotoMedium.copyWith(fontSize: 12.5, color: t.text)),
                    const SizedBox(width: 6),
                    Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: t.neutralIcon),
                  ]),
                ),
              ],

            ]),
          ),
        ),
      ),
    );
  }
}
