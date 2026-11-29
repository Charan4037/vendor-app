import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/common/widgets/stroke_icon_widget.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_icons.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// The profile card, centred top to bottom:
///
///   banner (soft green, two faint circles)
///          ( round store photo, half on the banner )
///          Royal chicken  [Food]
///          address (shown here only)
///          [ Edit Restaurant ]
///   [ open / closed box with its switch ]
///   ----------------------------------------------
///   phone / email  (icon, then text, the same on every line)
class ProfileCardWidget extends StatefulWidget {
  final Store store;
  /// Whether this vendor may change store settings (store photo, restaurant edit, open / closed).
  final bool canEditStore;
  const ProfileCardWidget({super.key, required this.store, required this.canEditStore});

  @override
  State<ProfileCardWidget> createState() => _ProfileCardWidgetState();
}

class _ProfileCardWidgetState extends State<ProfileCardWidget> {
  static const double _bannerHeight = 96;
  static const double _avatarSize = 88;
  static const double _side = 20;

  /// The state the vendor just asked for, shown at once while the server answers.
  bool? _pendingOpen;

  bool get _isOpen => _pendingOpen ?? widget.store.active ?? true;

  static String _initials(String? name) {
    final List<String> words = (name ?? '').trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if(words.isEmpty) {
      return '';
    }
    final String first = String.fromCharCode(words.first.runes.first);
    final String second = words.length > 1 ? String.fromCharCode(words[1].runes.first) : '';
    return (first + second).toUpperCase();
  }

  void _openStoreEdit() => Get.toNamed(RouteHelper.getStoreEditRoute(widget.store));

  void _toggleOpen(bool open) {
    final bool restaurant = Get.find<SplashController>().configModel?.moduleConfig?.module?.showRestaurantText ?? false;

    /// Same question, and the same call, as the Store Settings screen.
    Get.dialog(ConfirmationDialogWidget(
      icon: Images.warning,
      description: open
          ? (restaurant ? 'are_you_sure_to_open_restaurant'.tr : 'are_you_sure_to_open_store'.tr)
          : (restaurant ? 'are_you_sure_to_close_restaurant'.tr : 'are_you_sure_to_close_store'.tr),
      onYesPressed: () {
        Get.back();
        setState(() => _pendingOpen = open);
        Get.find<ProfileController>().setStoreStatus(open);
        _applyStatus(open);
      },
    ));
  }

  /// The server only offers a toggle, so after it answers the reloaded profile is the truth. If that is not
  /// what the vendor asked for (or the call failed) the switch goes back to the real state and says so.
  Future<void> _applyStatus(bool open) async {
    final ProfileController profile = Get.find<ProfileController>();
    final bool success = await Get.find<AuthController>().toggleStoreClosedStatus();
    final bool real = profile.profileModel?.stores?.active ?? open;
    profile.setStoreStatus(real);
    if(!success || real != open) {
      showCustomSnackBar('store_status_not_changed'.tr);
    }
    if(mounted) {
      setState(() => _pendingOpen = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Store store = widget.store;
    final String logo = store.logoFullUrl ?? '';
    final String? storeType = store.module?.moduleName;
    final bool open = _isOpen;
    final bool restaurant = Get.isRegistered<SplashController>() && (Get.find<SplashController>().configModel?.moduleConfig?.module?.showRestaurantText ?? false);

    final String address = (store.address ?? '').trim();

    final List<({String icon, String text})> details = [
      if((store.phone ?? '').trim().isNotEmpty) (icon: ProfileIcons.phone, text: store.phone!.trim()),
      if((store.email ?? '').trim().isNotEmpty) (icon: ProfileIcons.mail, text: store.email!.trim()),
    ];

    return Container(
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      /// stretch: the banner area must span the whole card (a centred Column would shrink it to the photo's width).
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        /// Banner + the round photo, centred on the banner's lower edge. Only the banner has a fixed height (it
        /// is just colour); the photo is an ordinary child, so the area is exactly as tall as it needs to be.
        Stack(alignment: Alignment.topCenter, children: [
          const Positioned(left: 0, right: 0, top: 0, height: _bannerHeight, child: _Banner()),

          Padding(
            padding: const EdgeInsets.only(top: _bannerHeight - _avatarSize / 2),
            child: _Avatar(
              t: t, size: _avatarSize, logo: logo, initials: _initials(store.name),
              canChange: widget.canEditStore, onChange: _openStoreEdit,
            ),
          ),
        ]),

        Padding(
          padding: const EdgeInsets.fromLTRB(_side, 14, _side, 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            /// Name + store type, centred
            SizedBox(
              width: double.infinity,
              child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 6, children: [
                Text(
                  store.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                  /// Only as wide as the text itself; centred text otherwise stretches over the whole line and pushes the tag below it.
                  textWidthBasis: TextWidthBasis.longestLine,
                  style: robotoBold.copyWith(fontSize: 22, height: 1.2, color: t.text),
                ),
                if((storeType ?? '').trim().isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: t.tileBg, borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: t.tileBorder),
                    ),
                    child: Text(storeType!.trim(), maxLines: 1, style: robotoBold.copyWith(fontSize: 12, color: t.brandDark)),
                  ),
              ]),
            ),

            /// The address: directly under the name, centred, and nowhere else on the card.
            if(address.isNotEmpty) ...[
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: Text(
                  address, maxLines: 3, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                  style: robotoRegular.copyWith(fontSize: 13, height: 1.4, color: t.textMuted),
                ),
              ),
            ],

            if(widget.canEditStore) ...[
              const SizedBox(height: 14),
              Center(child: _EditButton(t: t, label: restaurant ? 'edit_restaurant'.tr : 'edit_store'.tr, onTap: _openStoreEdit)),
            ],
            const SizedBox(height: 18),

            /// Open / closed
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(color: open ? t.statusOpenBg : t.statusClosedBg, borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 10, width: 10,
                  decoration: BoxDecoration(color: open ? t.statusOpenDot : t.statusClosedDot, shape: BoxShape.circle),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      open ? 'store_open_for_orders'.tr : 'store_closed'.tr, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: robotoBold.copyWith(fontSize: 14, color: t.text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      open ? 'store_open_hint'.tr : 'store_closed_hint'.tr, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted),
                    ),
                  ]),
                ),
                if(widget.canEditStore) ...[
                  const SizedBox(width: 12),
                  _StoreSwitch(t: t, value: open, label: 'store_open_for_orders'.tr, onChanged: _toggleOpen),
                ],
              ]),
            ),

            /// Phone and email: one icon column, one text column.
            if(details.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.only(top: 6),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: t.divider))),
                child: Column(children: [
                  for(int i = 0; i < details.length; i++) ...[
                    if(i != 0) const SizedBox(height: 4),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 40),
                      child: Row(children: [
                        SizedBox(width: 22, child: Center(child: StrokeIconWidget(details[i].icon, size: 18, color: t.neutralIcon))),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            details[i].text, maxLines: 3, overflow: TextOverflow.ellipsis,
                            style: robotoMedium.copyWith(fontSize: 14, height: 1.3, color: t.text),
                          ),
                        ),
                      ]),
                    ),
                  ],
                ]),
              ),
            ],

          ]),
        ),

      ]),
    );
  }
}

/// Soft green banner with two faint circles in its right corner (white at 6%).
class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    /// A deeper green in the dark theme, where the light brand green would glare.
    final Color color = t.dark ? Color.lerp(t.brand, Colors.black, 0.45)! : t.brand;
    return CustomPaint(painter: _BannerPainter(color));
  }
}

class _BannerPainter extends CustomPainter {
  final Color color;
  _BannerPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    final Paint circle = Paint()..color = Colors.white.withValues(alpha: 0.06);
    canvas.drawCircle(Offset(size.width - 36, 12), 66, circle);
    canvas.drawCircle(Offset(24, size.height - 6), 44, circle);
  }

  @override
  bool shouldRepaint(_BannerPainter old) => old.color != color;
}

/// The restaurant / store edit button: soft green pill, pencil + label.
class _EditButton extends StatelessWidget {
  final ProfileTokens t;
  final String label;
  final VoidCallback onTap;
  const _EditButton({required this.t, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true, label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: t.tileBg, borderRadius: BorderRadius.circular(20),
            border: Border.all(color: t.tileBorder, width: 1.5),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            StrokeIconWidget(ProfileIcons.pencil, size: 16, color: t.brandDark),
            const SizedBox(width: 8),
            Flexible(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14, color: t.brandDark)),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Round store photo (or initials) with a white ring and soft shadow; an optional camera badge on its edge.
class _Avatar extends StatelessWidget {
  final ProfileTokens t;
  final double size;
  final String logo;
  final String initials;
  final bool canChange;
  final VoidCallback onChange;
  const _Avatar({required this.t, required this.size, required this.logo, required this.initials, required this.canChange, required this.onChange});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size, width: size,
      child: Stack(children: [

        Container(
          height: size, width: size,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: t.card, shape: BoxShape.circle,
            boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x2214201A), blurRadius: 10, offset: Offset(0, 3))],
          ),
          child: ClipOval(
            child: logo.isNotEmpty
                ? CustomImageWidget(image: logo, height: size - 8, width: size - 8, fit: BoxFit.cover)
                : Container(
                    color: t.dark ? t.tileBg : const Color(0xFFE7F2EB),
                    alignment: Alignment.center,
                    child: Text(initials, style: robotoBold.copyWith(fontSize: 28, color: t.brandDark)),
                  ),
          ),
        ),

        /// On the circle's lower-right edge, inside the photo's own bounds.
        if(canChange)
          Positioned(
            right: 2, bottom: 2,
            child: Semantics(
              button: true, label: 'edit'.tr,
              child: InkWell(
                onTap: onChange,
                customBorder: const CircleBorder(),
                child: Container(
                  height: 28, width: 28,
                  decoration: BoxDecoration(
                    color: t.dark ? const Color(0xFF2A332E) : const Color(0xFF14201A), shape: BoxShape.circle,
                    border: Border.all(color: t.card, width: 2),
                  ),
                  child: const Center(child: StrokeIconWidget(ProfileIcons.camera, size: 13, color: Colors.white)),
                ),
              ),
            ),
          ),

      ]),
    );
  }
}

/// 48 x 28 switch from the design (track in the brand green, white knob).
class _StoreSwitch extends StatelessWidget {
  final ProfileTokens t;
  final bool value;
  final String label;
  final ValueChanged<bool> onChanged;
  const _StoreSwitch({required this.t, required this.value, required this.label, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value, label: label, button: true,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 28, width: 48,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(color: value ? t.brand : t.switchOff, borderRadius: BorderRadius.circular(14)),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            height: 22, width: 22,
            decoration: const BoxDecoration(
              color: Colors.white, shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 2, offset: Offset(0, 1))],
            ),
          ),
        ),
      ),
    );
  }
}
