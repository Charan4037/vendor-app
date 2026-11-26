part of '../screens/home_screen.dart';

class PermissionWarningWidget extends StatelessWidget {
  final bool isBatteryPermission;
  final VoidCallback onTap;
  final VoidCallback closeOnTap;
  const PermissionWarningWidget({super.key, required this.isBatteryPermission, required this.onTap, required this.closeOnTap});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color textColor = theme.textTheme.bodyLarge!.color!;
    final String message = isBatteryPermission ? 'for_better_performance_allow_notification_to_run_in_background'.tr
        : 'notification_is_disabled_please_allow_notification'.tr;

    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault - 1),
      child: LayoutBuilder(builder: (context, constraints) {
        /// On narrow phones the button drops under the text so the message keeps its width.
        final bool stacked = constraints.maxWidth < 340;
        final Widget allowButton = _AllowButton(onTap: onTap);

        return Container(
          padding: const EdgeInsets.only(left: Dimensions.paddingSizeSmall, top: 6, bottom: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
            color: isDark ? theme.primaryColor.withValues(alpha: 0.16) : const Color(0xFFE6F7EE),
            border: Border.all(color: theme.primaryColor.withValues(alpha: 0.2)),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
          ),
          child: Row(crossAxisAlignment: stacked ? CrossAxisAlignment.start : CrossAxisAlignment.center, children: [

            Image.asset(Images.refBannerMegaphone, height: 28, filterQuality: FilterQuality.medium),
            const SizedBox(width: Dimensions.paddingSizeSmall - 2),

            Expanded(
              child: stacked ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(message, maxLines: 4, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, height: 1.3, color: textColor.withValues(alpha: 0.9))),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                allowButton,
              ]) : Text(message, maxLines: 4, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, height: 1.3, color: textColor.withValues(alpha: 0.9))),
            ),

            if(!stacked) ...[
              const SizedBox(width: Dimensions.paddingSizeSmall),
              allowButton,
            ],

            InkWell(
              onTap: closeOnTap,
              customBorder: const CircleBorder(),
              child: Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeSmall - 1),
                child: Icon(Icons.close_rounded, color: textColor, size: 16),
              ),
            ),

          ]),
        );
      }),
    );
  }
}

class _AllowButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AllowButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    /// Compact pill as in the design, with extra transparent padding as the touch target.
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Container(
          padding: const EdgeInsets.only(left: Dimensions.paddingSizeSmall + 4, right: Dimensions.paddingSizeSmall, top: 6, bottom: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text('allow'.tr, maxLines: 1, style: robotoMedium.copyWith(fontSize: 13, color: Colors.white)),
            const Icon(Icons.chevron_right_rounded, size: 17, color: Colors.white),
          ]),
        ),
      ),
    );
  }
}
