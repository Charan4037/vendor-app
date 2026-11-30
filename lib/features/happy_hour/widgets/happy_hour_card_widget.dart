import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_tool_tip_widget.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/happy_hour/domain/models/happy_hour_model.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/happy_hour_helper.dart';
import 'package:sixam_mart_store/helper/responsive_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HappyHourCardWidget extends StatelessWidget {
  final HappyHourModel happyHourModel;
  final Function()? onTap;
  final Function()? onActionPressed;
  final bool isActionLoading;
  const HappyHourCardWidget({super.key, required this.happyHourModel, this.onTap, this.onActionPressed, this.isActionLoading = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    /// The card opens the details screen; the action button keeps its own tap,
    /// so pressing it runs the action instead of navigating away from it.
    return OfferSurface(
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Stack(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: CustomImageWidget(
              image: '${happyHourModel.imageFullUrl}',
              height: ResponsiveHelper.isDesktop(context) ? 200 : 140,
              width: double.infinity, fit: BoxFit.cover,
            ),
          ),

          (happyHourModel.isRunningNow ?? false) ? Positioned(
            top: 10, left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xff019463),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(height: 7, width: 7, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Text(
                  'running_now'.tr,
                  style: robotoBold.copyWith(fontSize: 11.5, color: Colors.white),
                ),
              ]),
            ),
          ) : const SizedBox(),
        ]),
        const SizedBox(height: 12),

        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [

          Expanded(child: Text(
            happyHourModel.title ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: 15.5, height: 1.25, color: t.text),
          )),
          const SizedBox(width: 8),

          happyHourModel.enrollmentState != null ? OfferPill(
            text: happyHourModel.enrollmentState!.tr, kind: offerPillKindOf(happyHourModel.enrollmentState), fontSize: 11.5,
          ) : const SizedBox(),

        ]),
        const SizedBox(height: 6),

        Row(children: [
          Icon(Icons.local_offer_outlined, size: 15, color: t.brandDark),
          const SizedBox(width: 5),
          Expanded(child: Text(
            '${'discount'.tr}: ${_getDiscount()}', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: 13.5, color: t.brandDark),
          )),
        ]),
        const SizedBox(height: 10),

        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [

          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            Row(children: [

              Icon(Icons.calendar_today_outlined, size: 13, color: t.textMuted),
              const SizedBox(width: 5),
              Flexible(child: Text(
                _getRepeatText(), maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted),
              )),

              /// A weekly rule does not say which days on its own, so they
              /// hang off an info icon instead of widening the card.
              HappyHourHelper.hasWeeklyDays(happyHourModel) ? Padding(
                padding: const EdgeInsets.only(left: 5),
                child: CustomToolTip(
                  message: HappyHourHelper.weeklyDays(happyHourModel),
                  child: Icon(Icons.info_outline_rounded, size: 15, color: t.brand),
                ),
              ) : const SizedBox(),
              const SizedBox(width: 10),

              /// A custom schedule keeps its times per occurrence, so there is
              /// no single window to show here.
              if(_getTimeRange().isNotEmpty) ...[
                Icon(Icons.access_time_rounded, size: 13, color: t.textMuted),
                const SizedBox(width: 5),
                Flexible(child: Text(
                  _getTimeRange(), maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted),
                )),
              ],

            ]),
            const SizedBox(height: 6),

            Row(children: [

              Icon(Icons.date_range_outlined, size: 13, color: t.textMuted),
              const SizedBox(width: 5),
              Flexible(child: Text(
                _getDateRange(), maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted),
              )),

            ]),

          ])),
          const SizedBox(width: 10),

          /// The spinner sits where the button is, so this card is the only
          /// one that waits and it swaps straight to its new action.
          isActionLoading ? Container(
            height: 36, width: 84, alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _buttonColor(context).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: SizedBox(
              height: 16, width: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: _buttonColor(context)),
            ),
          ) : CustomButtonWidget(
            margin: const EdgeInsets.all(0),
            buttonText: _actionKey.tr,
            radius: 12,
            fontSize: 13, height: 36, width: 84,
            color: _buttonColor(context),
            onPressed: onActionPressed,
            takeMinimumWidth: true,
          ),

        ]),

      ]),
    );
  }

  String _getDiscount() => HappyHourHelper.discount(happyHourModel);

  String _getRepeatText() => HappyHourHelper.repeatText(happyHourModel);

  String _getTimeRange() => HappyHourHelper.timeRange(happyHourModel);

  String _getDateRange() => HappyHourHelper.dateRange(happyHourModel);

  String get _actionKey => HappyHourHelper.actionKey(happyHourModel);

  Color _buttonColor(BuildContext context) => HappyHourHelper.actionColor(context, _actionKey);
}
