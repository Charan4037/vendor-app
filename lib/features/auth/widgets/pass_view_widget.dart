import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// The password rules under a password field, as small pills: green with a tick once a rule is met, soft red with a cross until then.
class PassViewWidget extends StatelessWidget {
  const PassViewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuthController>(builder: (authController) {
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Wrap(spacing: 6, runSpacing: 6, children: [

          view(context, '8_or_more_character'.tr, authController.lengthCheck),

          view(context, '1_number'.tr, authController.numberCheck),

          view(context, '1_upper_case'.tr, authController.uppercaseCheck),

          view(context, '1_lower_case'.tr, authController.lowercaseCheck),

          view(context, '1_special_character'.tr, authController.spatialCheck),

        ]),
      );
    });
  }

  Widget view(BuildContext context, String title, bool done) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color fg = done ? t.brandDark : t.danger;
    final Color bg = done ? t.tileBg : t.danger.withValues(alpha: t.dark ? 0.16 : 0.08);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(done ? Icons.check_rounded : Icons.close_rounded, color: fg, size: 14),
        const SizedBox(width: 3),
        Flexible(child: Text(title, style: robotoMedium.copyWith(color: fg, fontSize: 12))),
      ]),
    );
  }
}
