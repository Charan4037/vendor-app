part of '../../screens/bogo_offer_setup_screen.dart';

/// App bar for an already-submitted BOGO offer: "BOGO Offer #id" plus a
/// colored status pill (pending / approved / rejected).
class _StatusAppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  final int? offerId;
  final String status;
  final VoidCallback? onBackPressed;
  const _StatusAppBarWidget({required this.offerId, required this.status, this.onBackPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      title: Row(mainAxisSize: MainAxisSize.min, children: [
        Flexible(
          child: Text(
            offerId != null ? '${'bogo_offer'.tr} #$offerId' : 'bogo_offer'.tr,
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: 18, height: 1.2, color: theme.textTheme.bodyLarge!.color),
          ),
        ),
        const SizedBox(width: Dimensions.paddingSizeSmall),
        _StatusPill(status: status),
      ]),
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        color: theme.textTheme.bodyLarge!.color,
        onPressed: onBackPressed ?? () => Navigator.pop(context),
      ),
      backgroundColor: theme.cardColor,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black.withValues(alpha: Get.isDarkMode ? 0.0 : 0.10),
      shape: Border(bottom: BorderSide(color: Get.isDarkMode ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFE3E9E5))),
      elevation: 1,
      scrolledUnderElevation: 1,
    );
  }

  @override
  Size get preferredSize => Size(1170, GetPlatform.isDesktop ? 70 : 60);
}

class _StatusPill extends StatelessWidget {
  final String status;
  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    return OfferPill(text: status.tr, kind: offerPillKindOf(status), fontSize: 11.5);
  }
}
