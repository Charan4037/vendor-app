import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// "Want to get highlighted?" promo card.
///
/// No fixed height and no positioned children: the text column and the illustration
/// share the row by flex, so the card grows with its text and a narrow phone or a
/// longer translation can never overflow it.
class AdsSectionWidget extends StatelessWidget {
  const AdsSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color textColor = theme.textTheme.bodyLarge!.color!;

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        gradient: LinearGradient(
          begin: Alignment.centerLeft, end: Alignment.centerRight,
          colors: isDark
              ? [theme.primaryColor.withValues(alpha: 0.2), theme.primaryColor.withValues(alpha: 0.06)]
              : [const Color(0xFFE3F5EA), const Color(0xFFF4FBF7)],
        ),
        border: Border.all(color: theme.primaryColor.withValues(alpha: 0.16)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      padding: const EdgeInsets.only(left: Dimensions.paddingSizeDefault, top: Dimensions.paddingSizeSmall + 2, bottom: Dimensions.paddingSizeSmall + 2),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [

        Expanded(
          flex: 12,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [

            Text(
              'want_to_get_highlighted'.tr,
              maxLines: 3, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: 16, height: 1.25, color: textColor),
            ),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),

            Text(
              'in_the_customer_app_and_websites'.tr,
              maxLines: 3, overflow: TextOverflow.ellipsis,
              style: robotoRegular.copyWith(fontSize: 12.5, height: 1.3, color: textColor.withValues(alpha: 0.85)),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            _PillButton(
              label: 'create_ads'.tr,
              onTap: () => Get.toNamed(RouteHelper.getCreateAdvertisementRoute()),
            ),

          ]),
        ),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        /// Sized by the row, scales to the card. Aspect ratio keeps the artwork undistorted.
        Expanded(
          flex: 9,
          child: AspectRatio(
            aspectRatio: 422 / 204,
            child: Image.asset(Images.refAdsArt, fit: BoxFit.contain, alignment: Alignment.centerRight, filterQuality: FilterQuality.medium),
          ),
        ),

      ]),
    );
  }
}

class _PillButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _PillButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    /// The visible pill is compact (as in the design); the transparent padding around it
    /// keeps a comfortable touch target.
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: 6),
          decoration: BoxDecoration(
            color: theme.primaryColor,
            borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(fontSize: 13, color: Colors.white),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_forward_rounded, size: 14, color: Colors.white),
          ]),
        ),
      ),
    );
  }
}
