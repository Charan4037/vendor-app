import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// What the app needs from the phone before a seller can use it: new-order alerts (notifications) and, on Android, permission to
/// keep running in the background (otherwise the phone silences the alerts when the app is closed). A small layer over the phone's
/// permission system so the gate can be tested.
abstract class RequiredPermissions {
  /// Whether the "run in the background" permission applies on this phone (Android only).
  bool get needsBackground;
  Future<bool> notificationsAllowed();
  Future<bool> backgroundAllowed();
  /// Whether the phone will no longer show its own question for notifications / background (the seller must use the settings).
  Future<bool> notificationsBlocked();
  Future<bool> backgroundBlocked();
  /// Shows the phone's own question.
  Future<void> requestNotifications();
  Future<void> requestBackground();
  Future<void> openSettings();
}

/// The real thing, on top of the permission_handler package.
class PhonePermissions implements RequiredPermissions {
  const PhonePermissions();

  @override
  bool get needsBackground => GetPlatform.isAndroid;

  bool _granted(PermissionStatus status) => status.isGranted || status.isProvisional;

  @override
  Future<bool> notificationsAllowed() async => _granted(await Permission.notification.status);

  @override
  Future<bool> backgroundAllowed() async => !needsBackground || (await Permission.ignoreBatteryOptimizations.status).isGranted;

  @override
  Future<bool> notificationsBlocked() async => (await Permission.notification.status).isPermanentlyDenied;

  @override
  Future<bool> backgroundBlocked() async => needsBackground && (await Permission.ignoreBatteryOptimizations.status).isPermanentlyDenied;

  @override
  Future<void> requestNotifications() async {
    await Permission.notification.request();
  }

  @override
  Future<void> requestBackground() async {
    await Permission.ignoreBatteryOptimizations.request();
  }

  @override
  Future<void> openSettings() async {
    await openAppSettings();
  }
}

/// Keeps the app locked behind a full-screen "please allow" page until the seller has allowed what the app needs to bring in orders
/// (the way food-delivery apps do). The page cannot be dismissed, it re-checks every time the seller comes back to the app (e.g.
/// from the phone's settings) and goes away by itself once everything is allowed - and it comes back if a permission is switched
/// off later. Only phones are gated (Android, iOS); the web build is not.
class RequiredPermissionGate extends StatefulWidget {
  final Widget child;
  /// Overrides the platform check (tests).
  final bool? enforced;
  final RequiredPermissions permissions;
  const RequiredPermissionGate({super.key, required this.child, this.enforced, this.permissions = const PhonePermissions()});

  @override
  State<RequiredPermissionGate> createState() => _RequiredPermissionGateState();
}

class _RequiredPermissionGateState extends State<RequiredPermissionGate> with WidgetsBindingObserver {
  bool _checked = false;
  bool _notifications = true;
  bool _background = true;
  bool _notificationsBlocked = false;
  bool _backgroundBlocked = false;
  bool _busy = false;

  bool get _enforced => widget.enforced ?? (!kIsWeb && (GetPlatform.isAndroid || GetPlatform.isIOS));
  bool get _allAllowed => _notifications && _background;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if(_enforced) {
      _refresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if(state == AppLifecycleState.resumed && _enforced) {
      _refresh();
    }
  }

  /// Asks the phone what is allowed now.
  Future<void> _refresh() async {
    final RequiredPermissions p = widget.permissions;
    final bool notifications = await p.notificationsAllowed();
    final bool background = await p.backgroundAllowed();
    final bool notificationsBlocked = !notifications && await p.notificationsBlocked();
    final bool backgroundBlocked = !background && await p.backgroundBlocked();
    if(!mounted) {
      return;
    }
    setState(() {
      _checked = true;
      _notifications = notifications;
      _background = background;
      _notificationsBlocked = notificationsBlocked;
      _backgroundBlocked = backgroundBlocked;
    });
  }

  /// The big button: the first missing permission.
  Future<void> _onAllow() => _ask(notificationsStep: !_notifications);

  /// The phone's own question for one permission - or, when the phone no longer asks, its settings. Used by the big button (the
  /// first missing one) and by each row of the page (the seller can tap either one directly).
  Future<void> _ask({required bool notificationsStep}) async {
    if(_busy) {
      return;
    }
    setState(() => _busy = true);
    final RequiredPermissions p = widget.permissions;
    try {
      if(notificationsStep) {
        _notificationsBlocked ? await p.openSettings() : await p.requestNotifications();
      }else {
        _backgroundBlocked ? await p.openSettings() : await p.requestBackground();
      }
    } finally {
      if(mounted) {
        setState(() => _busy = false);
      }
      await _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    if(!_enforced) {
      return widget.child;
    }
    final bool locked = !_checked || !_allAllowed;

    return Stack(children: [

      /// The app stays built underneath (so it keeps loading), but while the gate is up it cannot be reached or read out.
      Positioned.fill(child: ExcludeSemantics(excluding: locked, child: IgnorePointer(ignoring: locked, child: widget.child))),

      if(locked)
        Positioned.fill(
          child: _checked
              ? _GatePage(
                  notifications: _notifications, background: _background, needsBackground: widget.permissions.needsBackground,
                  notificationsBlocked: _notificationsBlocked, backgroundBlocked: _backgroundBlocked,
                  busy: _busy, onAllow: _onAllow, onOpenSettings: widget.permissions.openSettings,
                  onAskNotifications: () => _ask(notificationsStep: true), onAskBackground: () => _ask(notificationsStep: false),
                )
              /// first look at the phone's settings: a plain page, so the app behind never flashes
              : ColoredBox(color: Theme.of(context).scaffoldBackgroundColor),
        ),
    ]);
  }
}

/// The page that locks the app.
class _GatePage extends StatelessWidget {
  final bool notifications;
  final bool background;
  final bool needsBackground;
  final bool notificationsBlocked;
  final bool backgroundBlocked;
  final bool busy;
  final VoidCallback onAllow;
  final VoidCallback onOpenSettings;
  final VoidCallback onAskNotifications;
  final VoidCallback onAskBackground;
  const _GatePage({
    required this.notifications, required this.background, required this.needsBackground, required this.notificationsBlocked,
    required this.backgroundBlocked, required this.busy, required this.onAllow, required this.onOpenSettings,
    required this.onAskNotifications, required this.onAskBackground,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color text = theme.textTheme.bodyLarge!.color!;
    final Color green = isDark ? theme.primaryColor : const Color(0xFF1F7A45);
    final bool blocked = (!notifications && notificationsBlocked) || (notifications && !background && backgroundBlocked);

    return Material(
      color: theme.scaffoldBackgroundColor,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                Center(child: Container(
                  width: 112, height: 112, alignment: Alignment.center,
                  decoration: BoxDecoration(color: green.withValues(alpha: isDark ? 0.18 : 0.10), shape: BoxShape.circle),
                  child: Image.asset(Images.refBannerMegaphone, height: 62, filterQuality: FilterQuality.medium),
                )),
                const SizedBox(height: 24),

                Text(
                  'permission_required_title'.tr, textAlign: TextAlign.center,
                  style: robotoBold.copyWith(fontSize: 22, height: 1.25, color: text),
                ),
                const SizedBox(height: 10),
                Text(
                  'permission_required_message'.tr, textAlign: TextAlign.center,
                  style: robotoRegular.copyWith(fontSize: 14.5, height: 1.45, color: text.withValues(alpha: 0.7)),
                ),
                const SizedBox(height: 26),

                _StepRow(
                  key: const ValueKey('permission_row_notifications'),
                  icon: Icons.notifications_active_rounded, title: 'permission_notifications_title'.tr,
                  description: 'permission_notifications_desc'.tr, done: notifications, green: green,
                  actionLabel: notificationsBlocked ? 'settings'.tr : 'allow'.tr, onTap: busy ? null : onAskNotifications,
                ),
                if(needsBackground) ...[
                  const SizedBox(height: 12),
                  _StepRow(
                    key: const ValueKey('permission_row_background'),
                    icon: Icons.bolt_rounded, title: 'permission_background_title'.tr,
                    description: 'permission_background_desc'.tr, done: background, green: green,
                    actionLabel: backgroundBlocked ? 'settings'.tr : 'allow'.tr, onTap: busy ? null : onAskBackground,
                  ),
                ],
                const SizedBox(height: 28),

                /// the big button
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    key: const ValueKey('permission_allow_button'),
                    onPressed: busy ? null : onAllow,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: green, foregroundColor: Colors.white, disabledBackgroundColor: green.withValues(alpha: 0.5),
                      elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: busy
                        ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                        : Text(blocked ? 'permission_open_settings'.tr : 'allow'.tr, style: robotoBold.copyWith(fontSize: 16, color: Colors.white)),
                  ),
                ),

                if(blocked) ...[
                  const SizedBox(height: 14),
                  Text(
                    'permission_blocked_hint'.tr, textAlign: TextAlign.center,
                    style: robotoRegular.copyWith(fontSize: 13, height: 1.4, color: text.withValues(alpha: 0.65)),
                  ),
                ] else ...[
                  const SizedBox(height: 6),
                  /// always there: some phones do not show the question, then the seller switches it on in the settings
                  TextButton(
                    onPressed: onOpenSettings,
                    child: Text('permission_open_settings'.tr, style: robotoMedium.copyWith(fontSize: 14, color: green)),
                  ),
                ],

              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// One thing the app needs: icon, name, why - and a tick once it is allowed. While it is not allowed the whole row can be tapped
/// and it has its own small button ([actionLabel]: "Allow", or "Settings" when the phone no longer asks).
class _StepRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool done;
  final Color green;
  final String actionLabel;
  final VoidCallback? onTap;
  const _StepRow({super.key, required this.icon, required this.title, required this.description, required this.done, required this.green, required this.actionLabel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color text = theme.textTheme.bodyLarge!.color!;
    final BorderRadius radius = BorderRadius.circular(16);

    return Container(
      decoration: BoxDecoration(
        color: done ? green.withValues(alpha: isDark ? 0.14 : 0.07) : (isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFF3F5F4)),
        borderRadius: radius,
        border: Border.all(color: done ? green.withValues(alpha: 0.5) : (isDark ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFE3E9E5))),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: done ? null : onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Container(
                width: 44, height: 44, alignment: Alignment.center,
                decoration: BoxDecoration(color: green.withValues(alpha: isDark ? 0.2 : 0.12), borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, size: 24, color: green),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: robotoBold.copyWith(fontSize: 15, color: text)),
                const SizedBox(height: 2),
                Text(description, style: robotoRegular.copyWith(fontSize: 12.5, height: 1.35, color: text.withValues(alpha: 0.65))),
              ])),
              const SizedBox(width: 10),
              done
                  ? Icon(Icons.check_circle_rounded, size: 26, color: green)
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(20)),
                      child: Text(actionLabel, style: robotoBold.copyWith(fontSize: 13, color: Colors.white)),
                    ),
            ]),
          ),
        ),
      ),
    );
  }
}
