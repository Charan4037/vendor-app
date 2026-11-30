import 'package:flutter/material.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// One of the two business models on the registration page ("Commission base" / "Subscription base"). The chosen one gets a soft
/// green fill, a green border and a tick.
class BaseCardWidget extends StatelessWidget {
  final AuthController authController;
  final String title;
  final String? description;
  final int index;
  final Function onTap;
  const BaseCardWidget({super.key, required this.authController, required this.title, required this.index, required this.onTap, this.description});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool selected = authController.businessIndex == index;
    final BorderRadius radius = BorderRadius.circular(16);
    final Color bg = selected ? (t.dark ? t.brand.withValues(alpha: 0.12) : const Color(0xFFF1F9F4)) : t.card;

    return Semantics(
      button: true, selected: selected, label: title,
      child: Material(
        color: bg, borderRadius: radius,
        child: InkWell(
          onTap: onTap as void Function()?,
          borderRadius: radius,
          child: Container(
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: bg, borderRadius: radius,
              border: Border.all(color: selected ? t.brand : t.cardBorder, width: selected ? 1.6 : 1),
              boxShadow: selected ? null : t.cardShadow,
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [

              if(selected) ...[
                Icon(Icons.check_circle_rounded, size: 20, color: t.brand),
                const SizedBox(width: 6),
              ],

              Flexible(child: Text(
                title, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: (selected ? robotoBold : robotoMedium).copyWith(fontSize: 14.5, height: 1.2, color: selected ? t.brandDark : t.textSecondary),
              )),

            ]),
          ),
        ),
      ),
    );
  }
}
