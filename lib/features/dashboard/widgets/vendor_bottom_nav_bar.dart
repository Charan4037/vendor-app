import 'package:flutter/material.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// The Vendor app's bottom bar (design file "vendor_bottom_nav_bar"):
///
///   Home · Orders (badge) · [ My store - raised round button with a white ring ] · Wallet · Settings
///
/// The selected tab is shown only by colour: a dark-green icon and a dark-green bold name (no pill, box or outline); the centre has its own "My store" label inside the bar. Index map:
/// 0 Home, 1 Orders, 2 My store, 3 Wallet, 4 Settings.
///
/// The round store button itself is [VendorStoreButton]: the dashboard puts it in the Scaffold's floating-button slot, with
/// [VendorStoreButtonLocation], so it floats 24 px above the bar over the page - the bar then needs no see-through strip on top
/// and there is no gap between the page and the bar.
/// Colours come from the app theme: the design's greens in the light theme, the app's own green on a dark bar in dark mode.
class VendorBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  /// The number shown on the Orders tab (pending orders). 0 hides it.
  final int ordersBadge;
  /// Tabs that cannot be used yet (e.g. while the profile is loading): dimmed and not tappable.
  final Set<int> disabledTabs;
  /// Name of the Orders tab ("Orders", "Trips" or "Bookings" depending on the kind of store).
  final String ordersLabel;
  final String homeLabel;
  final String storeLabel;
  final String walletLabel;
  final String settingsLabel;

  const VendorBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.homeLabel,
    required this.ordersLabel,
    required this.storeLabel,
    required this.walletLabel,
    required this.settingsLabel,
    this.ordersBadge = 0,
    this.disabledTabs = const <int>{},
  });

  static const double barHeight = 76;

  @override
  Widget build(BuildContext context) {
    final _NavColors c = _NavColors.of(context);
    final double safeBottom = MediaQuery.of(context).padding.bottom;

    return Container(
      height: barHeight + safeBottom,
      padding: EdgeInsets.only(bottom: safeBottom),
      decoration: BoxDecoration(
        color: c.bar,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        border: c.dark ? Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.08))) : null,
        boxShadow: c.dark ? null : const [BoxShadow(color: Color(0x14101814), blurRadius: 12, offset: Offset(0, -4))],
      ),
      /// On the web build the bar spans the whole window, so its items are kept in a centred, phone-width strip.
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Row(children: [
            _NavItem(label: homeLabel, icon: Icons.home_outlined, activeIcon: Icons.home_rounded, selected: currentIndex == 0,
              enabled: !disabledTabs.contains(0), onTap: () => onTap(0)),
            _NavItem(label: ordersLabel, icon: Icons.receipt_outlined, activeIcon: Icons.receipt_rounded, selected: currentIndex == 1,
              badge: ordersBadge, enabled: !disabledTabs.contains(1), onTap: () => onTap(1)),
            _StoreLabel(label: storeLabel, selected: currentIndex == 2, enabled: !disabledTabs.contains(2), onTap: () => onTap(2)),
            _NavItem(label: walletLabel, icon: Icons.account_balance_wallet_outlined, activeIcon: Icons.account_balance_wallet_rounded, selected: currentIndex == 3,
              enabled: !disabledTabs.contains(3), onTap: () => onTap(3)),
            _NavItem(label: settingsLabel, icon: Icons.settings_outlined, activeIcon: Icons.settings_rounded, selected: currentIndex == 4,
              enabled: !disabledTabs.contains(4), onTap: () => onTap(4)),
          ]),
        ),
      ),
    );
  }
}

/// Puts the store button horizontally in the middle and [rise] px above the top of the bottom bar.
class VendorStoreButtonLocation extends FloatingActionButtonLocation {
  const VendorStoreButtonLocation();
  static const double rise = 24;

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry geometry) {
    return Offset((geometry.scaffoldSize.width - geometry.floatingActionButtonSize.width) / 2, geometry.contentBottom - rise);
  }
}

/// Colours of the bar for the current theme.
class _NavColors {
  final bool dark;
  final Color bar;
  final Color brand;
  final Color brandLight;
  final Color selected;     // the dark green of the selected tab's icon and name (no background shape)
  final Color inactive;
  final Color ring;       // the ring round the centre button
  final Color badge = const Color(0xFFD92D20);

  const _NavColors._({required this.dark, required this.bar, required this.brand, required this.brandLight, required this.selected, required this.inactive, required this.ring});

  factory _NavColors.of(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if(theme.brightness == Brightness.dark) {
      return _NavColors._(
        dark: true, bar: theme.cardColor, brand: theme.primaryColor, brandLight: Color.lerp(theme.primaryColor, Colors.white, 0.18)!,
        selected: theme.primaryColor,
        inactive: (theme.textTheme.bodyMedium?.color ?? Colors.white).withValues(alpha: 0.7), ring: theme.cardColor,
      );
    }
    return const _NavColors._(
      dark: false, bar: Colors.white, brand: Color(0xFF1F7A45), brandLight: Color(0xFF2E9A5B),
      selected: Color(0xFF16683B), inactive: Color(0xFF5B6B62), ring: Colors.white,
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;
  final int badge;
  const _NavItem({required this.label, required this.icon, required this.activeIcon, required this.selected, required this.onTap, this.enabled = true, this.badge = 0});

  @override
  Widget build(BuildContext context) {
    final _NavColors c = _NavColors.of(context);
    final Color color = !enabled ? Theme.of(context).disabledColor : (selected ? c.selected : c.inactive);

    return Expanded(
      child: Semantics(
        button: true, selected: selected, enabled: enabled,
        label: badge > 0 ? '$label, $badge new' : label,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: InkResponse(
            onTap: enabled ? onTap : null,
            /// no ripple, highlight box or focus outline: the dark-green pill is the only mark of the selected tab
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            focusColor: Colors.transparent,
            overlayColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
            canRequestFocus: false,
            radius: 36,
            highlightShape: BoxShape.rectangle,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Stack(clipBehavior: Clip.none, children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    width: 60, height: 34,
                    alignment: Alignment.center,
                    child: Icon(selected ? activeIcon : icon, size: 27, color: color),
                  ),
                  if(badge > 0) Positioned(top: -4, right: 6, child: _Badge(count: badge, ringColor: c.bar)),
                ]),
                const SizedBox(height: 5),
                ExcludeSemantics(
                  child: Text(
                    label, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: (selected ? robotoBold : robotoMedium).copyWith(fontSize: 11.5, height: 1.2, color: color),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// The centre slot inside the bar: only the "My store" label, lined up with the other tab labels.
/// The circle itself is drawn by [_StoreButton].
class _StoreLabel extends StatelessWidget {
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;
  const _StoreLabel({required this.label, required this.selected, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final _NavColors c = _NavColors.of(context);
    return SizedBox(
      width: 86,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.only(top: 12 + 34 + 5),   // lines up with the other labels (12 + pill 34 + 5)
          child: ExcludeSemantics(
            child: Opacity(
              opacity: enabled ? 1 : 0.5,
              child: Text(
                label, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: (selected ? robotoBold : robotoMedium).copyWith(fontSize: 11.5, height: 1.2, color: selected ? c.selected : c.inactive),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The raised green circle with a ring in the colour of the bar. Goes in the Scaffold's floating-button slot.
class VendorStoreButton extends StatelessWidget {
  final String label;
  final bool selected;
  final bool enabled;
  final String? image;
  final VoidCallback onTap;
  const VendorStoreButton({super.key, required this.label, required this.selected, required this.enabled, required this.onTap, this.image});

  @override
  Widget build(BuildContext context) {
    final _NavColors c = _NavColors.of(context);
    return Semantics(
      button: true, selected: selected, enabled: enabled, label: label,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: GestureDetector(
          onTap: enabled ? onTap : null,
          child: Container(
            width: 62, height: 62,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: c.ring, width: 5),
              gradient: enabled ? LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c.brandLight, c.brand]) : null,
              color: enabled ? null : Theme.of(context).disabledColor,
              boxShadow: enabled ? [BoxShadow(color: c.brand.withValues(alpha: 0.38), blurRadius: 18, offset: const Offset(0, 8))] : null,
            ),
            child: image != null
                ? Image.asset(image!, width: 26, height: 26, color: Colors.white)
                : Image.asset(Images.refFabStore, width: 32, height: 30, fit: BoxFit.contain, filterQuality: FilterQuality.medium),   // the store picture of the home design
          ),
        ),
      ),
    );
  }
}

/// The red count on the Orders tab.
class _Badge extends StatelessWidget {
  final int count;
  final Color ringColor;
  const _Badge({required this.count, required this.ringColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFD92D20),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: ringColor, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(count > 99 ? '99+' : '$count', style: robotoBlack.copyWith(color: Colors.white, fontSize: 9, height: 1)),
    );
  }
}
