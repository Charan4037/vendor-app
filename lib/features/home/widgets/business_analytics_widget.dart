import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_popup_menu_button.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

class BusinessAnalyticsWidget extends StatefulWidget {
  final ProfileController profileController;
  const BusinessAnalyticsWidget({super.key, required this.profileController});

  @override
  State<BusinessAnalyticsWidget> createState() => _BusinessAnalyticsWidgetState();
}

class _BusinessAnalyticsWidgetState extends State<BusinessAnalyticsWidget> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<MenuItem> items = [
      MenuItem('all'.tr, null, 0, Colors.blue),
      MenuItem('today'.tr, null, 1, Colors.blue),
      MenuItem('this_week'.tr, null, 2, Colors.indigoAccent),
      MenuItem('this_month'.tr, null, 3, Colors.orange),
    ];
    double totalEarning =  0.0;
    int totalOrders = 0;
    if(widget.profileController.profileModel != null){
      switch(index){
        case 0:
          totalEarning = widget.profileController.profileModel!.totalEarning??0;
          totalOrders = widget.profileController.profileModel!.orderCount??0;
          break;
        case 1:
          totalEarning = widget.profileController.profileModel!.todaysEarning??0;
          totalOrders = widget.profileController.profileModel!.todaysOrderCount??0;
          break;
        case 2:
          totalEarning = widget.profileController.profileModel!.thisWeekEarning??0;
          totalOrders = widget.profileController.profileModel!.thisWeekOrderCount??0;
          break;
        case 3:
          totalEarning = widget.profileController.profileModel!.thisMonthEarning??0;
          totalOrders = widget.profileController.profileModel!.thisMonthOrderCount??0;
          break;
      }
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      Row(children: [
        Expanded(
          child: Text(
            'business_analytics'.tr,
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: 18),
          ),
        ),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        /// Capped so a long translated label can never push the title off screen.
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 130),
          child: CustomPopupMenuButton(
            items: items,
            onSelected: (int value) {
              setState(() {
                index = value;
              });
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
                color: theme.cardColor,
                border: Border.all(color: theme.hintColor.withValues(alpha: 0.25)),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3))],
              ),
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall + 2, vertical: 6),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.calendar_today_outlined, size: 14, color: theme.textTheme.bodyLarge!.color),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    items[index].title,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: robotoMedium.copyWith(fontSize: 13),
                  ),
                ),
                Icon(Icons.keyboard_arrow_down_rounded, size: 17, color: theme.textTheme.bodyLarge!.color),
              ]),
            ),
          ),
        ),
      ]),
      const SizedBox(height: Dimensions.paddingSizeDefault - 2),

      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Expanded(child: _StatCard(
          icon: Images.refWalletGlyph,
          accent: theme.primaryColor,
          tintStart: const Color(0xFFE6F7EE), tintEnd: const Color(0xFFF6FCF9),
          chart: Images.vStatSparkline,
          label: 'total_earning'.tr,
          value: PriceConverterHelper.convertPrice(totalEarning),
          caption: items[index].title,
        )),
        const SizedBox(width: Dimensions.paddingSizeSmall + 2),

        Expanded(child: _StatCard(
          icon: Images.refClocheGlyph,
          accent: const Color(0xFFF6A623),
          tintStart: const Color(0xFFFFEEDC), tintEnd: const Color(0xFFFFF8F1),
          chart: Images.vStatBars,
          label: 'total_bookings'.tr,
          value: '$totalOrders',
          caption: items[index].title,
        )),

      ]),
    ]);
  }
}

class _StatCard extends StatelessWidget {
  final String icon;
  final Color accent;
  final Color tintStart;
  final Color tintEnd;
  final String chart;
  final String label;
  final String value;
  final String caption;
  const _StatCard({
    required this.icon, required this.accent, required this.tintStart, required this.tintEnd,
    required this.chart, required this.label, required this.value, required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color textColor = theme.textTheme.bodyLarge!.color!;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: isDark
              ? [accent.withValues(alpha: 0.22), accent.withValues(alpha: 0.06)]
              : [tintStart, tintEnd],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.14)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [

        /// Soft trend graphic in the bottom-right corner, behind the text. Purely decorative:
        /// it does not plot the numbers.
        Positioned(
          right: 8, bottom: 8,
          child: Opacity(
            opacity: 0.75,
            child: SvgPicture.asset(chart, width: 46, height: 24, fit: BoxFit.contain),
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall + 2),
          /// Icon on the left, label / value / period stacked on its right - as in the design.
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

            Container(
              height: 38, width: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
              child: SizedBox(height: 22, width: 22, child: Image.asset(icon, fit: BoxFit.contain, filterQuality: FilterQuality.medium)),
            ),
            const SizedBox(width: Dimensions.paddingSizeSmall),

            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [

                SizedBox(
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(label, maxLines: 1, style: robotoMedium.copyWith(fontSize: 12, color: textColor.withValues(alpha: 0.85))),
                  ),
                ),
                const SizedBox(height: 2),

                /// Shrinks long amounts instead of overflowing or wrapping.
                SizedBox(
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      value,
                      maxLines: 1,
                      textDirection: TextDirection.ltr,
                      style: robotoBold.copyWith(fontSize: 20, height: 1.2, color: textColor),
                    ),
                  ),
                ),
                const SizedBox(height: 4),

                Text(
                  caption,
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: robotoMedium.copyWith(fontSize: 11, color: accent),
                ),
                const SizedBox(height: 2),

              ]),
            ),

          ]),
        ),

      ]),
    );
  }
}
