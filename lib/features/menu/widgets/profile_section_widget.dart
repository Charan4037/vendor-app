import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/stroke_icon_widget.dart';
import 'package:sixam_mart_store/features/language/controllers/language_controller.dart';
import 'package:sixam_mart_store/features/menu/domain/models/menu_model.dart';
import 'package:sixam_mart_store/features/menu/helper/menu_action_helper.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_icons.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/app_constants.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// A heading in small capitals and a white card of rows (36px icon tile, label, chevron).
/// [neutral] gives the grey tiles the Account list uses; the others use the brand green.
class ProfileSectionWidget extends StatelessWidget {
  final String title;
  final List<MenuModel> items;
  final bool neutral;
  const ProfileSectionWidget({super.key, required this.title, required this.items, this.neutral = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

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
          for(int i = 0; i < items.length; i++) ...[
            _Row(menu: items[i], t: t, neutral: neutral),
            if(i != items.length - 1)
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

class _Row extends StatelessWidget {
  final MenuModel menu;
  final ProfileTokens t;
  final bool neutral;
  const _Row({required this.menu, required this.t, required this.neutral});

  @override
  Widget build(BuildContext context) {
    final bool locked = menu.isBlocked || menu.isNotSubscribe;
    final Color iconColor = neutral ? t.neutralIcon : t.brandDark;

    return Semantics(
      button: true, label: menu.title,
      child: InkWell(
        onTap: () => MenuActionHelper.open(menu),
        child: Opacity(
          opacity: locked ? 0.55 : 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(children: [

                Container(
                  height: 36, width: 36,
                  decoration: BoxDecoration(
                    color: neutral ? t.neutralTileBg : t.tileBg, borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: neutral ? t.neutralTileBorder : t.tileBorder, width: 1.5),
                  ),
                  child: Center(child: StrokeIconWidget(menu.iconShapes ?? ProfileIcons.addons, size: 19, color: iconColor, strokeWidth: 2.1)),
                ),
                const SizedBox(width: 14),

                Expanded(
                  child: Text(
                    menu.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: robotoBold.copyWith(fontSize: 15, color: t.text),
                  ),
                ),

                /// The Language row shows the language in use.
                if(menu.isLanguage && Get.isRegistered<LocalizationController>()) ...[
                  const SizedBox(width: 8),
                  /// Not Flexible: next to the label's Expanded it would split the free space evenly and stop
                  /// halfway across the row. A width cap keeps a long language name from squeezing the label.
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 130),
                    child: GetBuilder<LocalizationController>(builder: (localization) {
                      String? name;
                      for(final language in AppConstants.languages) {
                        if(language.languageCode == localization.locale.languageCode) {
                          name = language.languageName;
                        }
                      }
                      return Text(
                        name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: robotoMedium.copyWith(fontSize: 14, color: t.textSecondary),
                      );
                    }),
                  ),
                ],
                const SizedBox(width: 8),

                if(locked)
                  Icon(Icons.lock_outline_rounded, size: 18, color: t.chevron)
                else
                  /// Mirrors itself in right-to-left languages.
                  Directionality.of(context) == TextDirection.rtl
                      ? Transform.flip(flipX: true, child: StrokeIconWidget(ProfileIcons.chevron, size: 18, color: t.chevron, strokeWidth: 2.2))
                      : StrokeIconWidget(ProfileIcons.chevron, size: 18, color: t.chevron, strokeWidth: 2.2),

              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Quiet "Log out" row and the app version underneath.
class ProfileLogoutWidget extends StatelessWidget {
  final VoidCallback onLogout;
  const ProfileLogoutWidget({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Column(children: [

      Semantics(
        button: true, label: 'logout'.tr,
        /// Plain Container background (not `Ink`), so it scrolls together with the text.
        child: Container(
          height: 52, width: double.infinity,
          decoration: BoxDecoration(
            color: t.card, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.dangerBorder), boxShadow: t.cardShadow,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onLogout,
              borderRadius: BorderRadius.circular(16),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                StrokeIconWidget(ProfileIcons.logout, size: 18, color: t.danger, strokeWidth: 1.9),
                const SizedBox(width: 10),
                Flexible(child: Text('logout'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15, color: t.danger))),
              ]),
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),

      Text('${'version'.tr} ${AppConstants.appVersion}', style: robotoRegular.copyWith(fontSize: 12, color: t.versionText)),

    ]);
  }
}
