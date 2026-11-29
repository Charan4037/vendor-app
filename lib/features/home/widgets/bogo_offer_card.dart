part of '../screens/home_screen.dart';

class BogoOfferCard extends StatelessWidget {
  const BogoOfferCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    const Color offerColor = Color(0xFF6D55D9);
    final Color textColor = theme.textTheme.bodyLarge!.color!;

    /// No background of its own: the card sits straight on the scaffold, and the
    /// rounded container below is the only surface (an opaque colour here left square
    /// corners showing outside the radius, as four black notches in dark mode).
    /// No fixed height either, so the card grows with its text instead of overflowing.
    return LayoutBuilder(builder: (context, constraints) {
      /// Narrow phones (or large text sizes) get a round arrow instead of the "Grab Offer"
      /// pill, so the text keeps enough room; wider screens get the full pill and the sparkles.
      final bool roomy = constraints.maxWidth >= 380 && MediaQuery.textScalerOf(context).scale(1) <= 1.15;

      /// The gradient is drawn by a plain Container, INSIDE the scrolling list, so it moves with its text
      /// (Flutter's `Ink` paints on a layer outside the list and lags behind while scrolling).
      return Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
              gradient: LinearGradient(
                begin: Alignment.centerLeft, end: Alignment.centerRight,
                colors: isDark
                    ? [offerColor.withValues(alpha: 0.28), offerColor.withValues(alpha: 0.1)]
                    : [const Color(0xFFEDE8FD), const Color(0xFFF6F3FF)],
              ),
              border: Border.all(color: offerColor.withValues(alpha: 0.18)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4))],
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                onTap: () => Get.toNamed(RouteHelper.getBogoOfferRoute()),
                child: Stack(children: [
              if(roomy) Positioned(right: 96, top: 0, bottom: 0, child: Center(child: Image.asset(Images.refSparkles, height: 30, filterQuality: FilterQuality.medium))),
              Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall + 2, vertical: Dimensions.paddingSizeDefault - 3),
              child: Row(children: [
                Image.asset(Images.refGift, height: 44, filterQuality: FilterQuality.medium),
                const SizedBox(width: Dimensions.paddingSizeSmall + 2),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'hurry_up_bogo_offer_is_live'.tr,
                        maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: robotoBold.copyWith(fontSize: 13.5, height: 1.25, color: textColor),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                      Text(
                        'buy_more_and_enjoy_exclusive_free_items'.tr,
                        maxLines: 3, overflow: TextOverflow.ellipsis,
                        style: robotoRegular.copyWith(fontSize: 12, height: 1.3, color: textColor.withValues(alpha: 0.85)),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: Dimensions.paddingSizeSmall),

                if(roomy)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
                      border: Border.all(color: offerColor, width: 1.2),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('grab_offer'.tr, maxLines: 1, style: robotoMedium.copyWith(fontSize: 12, color: isDark ? const Color(0xFFB7A6F5) : offerColor)),
                      const SizedBox(width: 4),
                      // Not swapped by hand: Icons.arrow_forward carries matchTextDirection, so
                      // Flutter already mirrors it under an RTL Directionality.
                      Icon(Icons.arrow_forward, color: isDark ? const Color(0xFFB7A6F5) : offerColor, size: 14),
                    ]),
                  )
                else
                  Container(
                    height: 30, width: 30,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: offerColor, width: 1.2)),
                    child: Icon(Icons.arrow_forward, color: isDark ? const Color(0xFFB7A6F5) : offerColor, size: 16),
                  ),
              ]),
            ),
            ]),
          ),
        ),
      );
    });
  }
}
