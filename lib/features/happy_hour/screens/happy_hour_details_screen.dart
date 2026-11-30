import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/readmore_widget.dart';
import 'package:sixam_mart_store/features/coupon/widgets/offer_ui_widgets.dart';
import 'package:sixam_mart_store/features/happy_hour/controllers/happy_hour_controller.dart';
import 'package:sixam_mart_store/features/happy_hour/domain/models/happy_hour_model.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/happy_hour_action_helper.dart';
import 'package:sixam_mart_store/helper/happy_hour_helper.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/helper/responsive_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HappyHourDetailsScreen extends StatefulWidget {
  final int happyHourId;

  final bool fromNotification;
  const HappyHourDetailsScreen({super.key, required this.happyHourId, this.fromNotification = false});

  @override
  State<HappyHourDetailsScreen> createState() => _HappyHourDetailsScreenState();
}

class _HappyHourDetailsScreenState extends State<HappyHourDetailsScreen> {

  bool _descriptionExpanded = false;

  late final TapGestureRecognizer _descriptionTapRecognizer = TapGestureRecognizer()
    ..onTap = () => setState(() => _descriptionExpanded = !_descriptionExpanded);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<HappyHourController>().getHappyHourDetails(widget.happyHourId);
    });
  }

  @override
  void dispose() {
    _descriptionTapRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<HappyHourController>(builder: (happyHourController) {
      final HappyHourModel? happyHour = happyHourController.happyHourDetails;

      return PopScope(
        canPop: !widget.fromNotification,
        onPopInvokedWithResult: (didPop, result) {
          if(!didPop && widget.fromNotification) {
            Get.offAllNamed(RouteHelper.getInitialRoute());
          }
        },
        child: Scaffold(
          backgroundColor: t.page,

          appBar: CustomAppBarWidget(
            title: happyHour == null ? 'happy_hour'.tr : happyHour.title ?? '',
            titleWidget: happyHour == null ? null : _buildTitle(context, happyHour),
            onTap: widget.fromNotification ? () => Get.offAllNamed(RouteHelper.getInitialRoute()) : null,
          ),

          body: happyHour == null ? happyHourController.happyHourNotFound
              ? _buildNotFound(context) : const Center(child: CircularProgressIndicator()) : Column(children: [

            Expanded(child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Center(child: SizedBox(
                width: Dimensions.webMaxWidth,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  OfferSurface(
                    padding: const EdgeInsets.all(12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: CustomImageWidget(
                              image: '${happyHour.imageFullUrl}', placeholder: Images.restaurantCover,
                              height: ResponsiveHelper.isDesktop(context) ? 200 : 150,
                              width: double.infinity, fit: BoxFit.cover,
                            ),
                          ),
                          (happyHour.isRunningNow ?? false) ? Positioned(
                            top: 10, left: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(color: t.card.withValues(alpha: 0.94), borderRadius: BorderRadius.circular(20)),
                              child: Row(
                                mainAxisSize: MainAxisSize.min, spacing: 6,
                                children: [
                                  Container(height:8, width: 8, decoration: const BoxDecoration( color: Color(0xff019463), shape: BoxShape.circle,),),

                                  Text(
                                    'running'.tr,
                                    style: robotoBold.copyWith(fontSize: 12, color: const Color(0xff019463)),
                                  ),
                                ],
                              ),
                            ),
                          ) : const SizedBox(),
                        ],
                      ),
                      const SizedBox(height: 14),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                          Text(
                            happyHour.title ?? '',
                            style: robotoBold.copyWith(fontSize: 17, height: 1.25, color: t.text),
                          ),
                          const SizedBox(height: 6),

                          _buildDescription(context, happyHour),
                          const SizedBox(height: 4),

                        ]),
                      ),

                    ]),
                  ),
                  const SizedBox(height: 14),

                  OfferSurface(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        _buildInfoRow(context, 'discount'.tr, HappyHourHelper.discount(happyHour), highlight: true),
                        _buildInfoRow(context, 'minimum_order_amount'.tr, PriceConverterHelper.convertPrice(happyHour.minOrderAmount ?? 0)),
                        /// A custom schedule keeps its window per occurrence, so
                        /// there is no single one to state here.
                        if(HappyHourHelper.timeRange(happyHour).isNotEmpty)
                          _buildInfoRow(context, 'offer_active'.tr, HappyHourHelper.timeRange(happyHour)),
                        _buildInfoRow(context, 'repeat'.tr, HappyHourHelper.repeatText(happyHour)),
                        if(HappyHourHelper.hasWeeklyDays(happyHour))
                          _buildInfoRow(context, 'weekly'.tr, HappyHourHelper.weeklyDays(happyHour)),
                        _buildInfoRow(context, 'validity'.tr, HappyHourHelper.dateRange(happyHour), isLast: true),
                      ],
                    ),
                  ),

                  _buildRejectionReason(context, happyHour),

                  _buildIneligibleNote(context, happyHour),

                  _buildSchedule(context, happyHour),

                ]),
              )),
            )),

            _buildActionBar(context, happyHourController, happyHour),

          ]),
        ),
      );
    });
  }

  /// The happy hour has been deleted, so there is nothing to show and no action
  /// to offer — only a way out, back to wherever the screen was opened from.
  Widget _buildNotFound(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Center(child: SingleChildScrollView(child: Padding(
      padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [

        Container(
          height: 84, width: 84, alignment: Alignment.center,
          decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
          child: Icon(Icons.event_busy_rounded, size: 38, color: t.brandDark),
        ),
        const SizedBox(height: 18),

        Text(
          'happy_hour_no_longer_available'.tr, textAlign: TextAlign.center,
          style: robotoBold.copyWith(fontSize: 17, height: 1.3, color: t.text),
        ),
        const SizedBox(height: 8),

        Text(
          'this_happy_hour_has_been_removed'.tr, textAlign: TextAlign.center,
          style: robotoRegular.copyWith(fontSize: 14, height: 1.45, color: t.textMuted),
        ),
        const SizedBox(height: 24),

        SizedBox(width: 200, child: CustomButtonWidget(
          buttonText: 'back'.tr,
          onPressed: () => widget.fromNotification ? Get.offAllNamed(RouteHelper.getInitialRoute()) : Get.back(),
        )),

      ]),
    )));
  }

  /// Title row for the app bar: the happy hour name, its id, and a status chip
  /// tinted the same way the list card badge is. mart's app bar takes the whole
  /// title area as one widget, so the badge is composed in here rather than
  /// passed alongside the title.
  Widget? _buildTitle(BuildContext context, HappyHourModel happyHour) {
    final ProfileTokens t = ProfileTokens.of(context);

    final Text title = Text(
      happyHour.title ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
      style: robotoBold.copyWith(fontSize: 18, height: 1.2, color: t.text),
    );

    if(happyHour.enrollmentState == null || happyHour.enrollmentState!.isEmpty) {
      return title;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Dimensions.paddingSizeSmall, children: [
        Flexible(child: title),
        Text( '#${happyHour.id ?? ''}', style: robotoBold.copyWith(fontSize: 16, color: t.textMuted),),
        OfferPill(text: happyHour.enrollmentState!.tr, kind: offerPillKindOf(happyHour.enrollmentState), fontSize: 11.5),
      ],
    );
  }

  /// Who refused and why, so a rejected store is not left guessing. Either
  /// side can have said no, and a refusal carries no reason of its own when the
  /// store is the one that declined — so the two are shown independently.
  Widget _buildRejectionReason(BuildContext context, HappyHourModel happyHour) {
    final ProfileTokens t = ProfileTokens.of(context);
    final String? rejectedBy = HappyHourHelper.rejectedByText(happyHour);
    final String? reason = happyHour.enrollment?.rejectionReason;
    final bool hasReason = reason != null && reason.isNotEmpty;

    if(rejectedBy == null && !hasReason) {
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: t.dark ? t.danger.withValues(alpha: 0.16) : const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: t.dangerBorder),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

          Icon(Icons.block_rounded, size: 20, color: t.danger),
          const SizedBox(width: 10),

          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            if(rejectedBy != null) Text(
              rejectedBy,
              style: robotoBold.copyWith(fontSize: 14, color: t.danger),
            ),

            if(rejectedBy != null && hasReason) const SizedBox(height: 4),

            if(hasReason) Text(
              '${'rejection_reason'.tr}: $reason',
              style: robotoRegular.copyWith(fontSize: 13.5, height: 1.4, color: t.danger),
            ),

          ])),

        ]),
      ),
    );
  }

  /// The server's own words for why this store cannot join, shown instead
  /// of letting the join button fail with a 403.
  Widget _buildIneligibleNote(BuildContext context, HappyHourModel happyHour) {
    final ProfileTokens t = ProfileTokens.of(context);

    if((happyHour.isEligible ?? true) || happyHour.ineligibleReason == null || happyHour.ineligibleReason!.isEmpty) {
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: t.badgeWarnBg.withValues(alpha: t.dark ? 1 : 0.6),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: t.planAccent.withValues(alpha: t.dark ? 0.4 : 0.55)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

          Icon(Icons.info_outline_rounded, size: 20, color: t.badgeWarnText),
          const SizedBox(width: 10),

          Expanded(child: Text(
            happyHour.ineligibleReason!,
            style: robotoMedium.copyWith(fontSize: 13.5, height: 1.4, color: t.badgeWarnText),
          )),

        ]),
      ),
    );
  }

  /// Every occurrence from today onward. A permanent weekly rule returns none
  /// and is already described by the weekly row above.
  Widget _buildSchedule(BuildContext context, HappyHourModel happyHour) {
    final ProfileTokens t = ProfileTokens.of(context);

    if(happyHour.dates == null || happyHour.dates!.isEmpty) {
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: OfferSurface(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          Text('upcoming_schedule'.tr, style: robotoBold.copyWith(fontSize: 16.5, color: t.text)),
          const SizedBox(height: 12),

          ...happyHour.dates!.map((date) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.neutralTileBorder)),
              child: Row(children: [

                Icon(Icons.event_rounded, size: 16, color: t.brandDark),
                const SizedBox(width: 8),

                Expanded(child: Text(
                  HappyHourHelper.formatDate(date.applicableDate),
                  style: robotoMedium.copyWith(fontSize: 13.5, color: t.text),
                )),
                const SizedBox(width: 8),

                Text(
                  '${HappyHourHelper.formatTime(date.startTime)} - ${HappyHourHelper.formatTime(date.endTime)}',
                  style: robotoMedium.copyWith(
                    fontSize: 13,
                    color: (date.status ?? true) ? t.textMuted : Theme.of(context).disabledColor,
                  ),
                ),

              ]),
            ),
          )),

        ]),
      ),
    );
  }

  Widget _buildDescription(BuildContext context, HappyHourModel happyHour) {
    final ProfileTokens t = ProfileTokens.of(context);
    final String description = happyHour.shortDescription ?? '';

    final TextStyle descriptionStyle = robotoRegular.copyWith(fontSize: 13.5, height: 1.45, color: t.textMuted);
    final TextStyle linkStyle = robotoBold.copyWith(fontSize: 13.5, color: t.brand);

    return ReadMoreText(
      description,
      style: descriptionStyle,
      trimMode: TrimMode.Line,
      trimLines: 2,
      colorClickableText: t.brand,
      lessStyle: linkStyle,
      moreStyle: linkStyle,
      trimCollapsedText: 'see_more'.tr,
      trimExpandedText: ' ${'see_less'.tr}',
    );
  }

  Widget _buildInfoRow(BuildContext context, String title, String value, {bool isLast = false, bool highlight = false}) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

          Text(title, style: robotoRegular.copyWith(fontSize: 13.5, color: t.textMuted)),
          const SizedBox(width: Dimensions.paddingSizeDefault),

          /// The value stays on one line — a long one (the validity span) is
          /// scaled down to fit rather than wrapping under its own label.
          /// `scaleDown` only ever shrinks, so a short value like "21%" keeps its
          /// normal size instead of being blown up to fill the row.
          Expanded(child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              value, maxLines: 1,
              style: robotoBold.copyWith(fontSize: 13.5, color: highlight ? t.brandDark : t.text),
            ),
          )),

        ]),
      ),
      if(!isLast) Divider(height: 1, thickness: 1, color: t.divider),
    ]);
  }

  Widget _buildActionBar(BuildContext context, HappyHourController happyHourController, HappyHourModel happyHour) {
    final ProfileTokens t = ProfileTokens.of(context);
    final String actionKey = HappyHourHelper.actionKey(happyHour);
    final bool canRespond = happyHour.actions?.canRespond ?? false;

    final bool isActionLoading = happyHourController.isActionLoadingFor(happyHour.id);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: t.card, border: Border(top: BorderSide(color: t.cardBorder))),
      child: SafeArea(
        top: false,
        /// The bar keeps its buttons while the action runs — the primary one
        /// carries the spinner itself, so it swaps straight to the action it
        /// has become instead of the bar disappearing and coming back.
        child: Row(children: [

            Expanded(child: canRespond ? CustomButtonWidget(
              buttonText: 'deny'.tr,
              color: t.dark ? t.danger.withValues(alpha: 0.16) : const Color(0xFFFEF2F2),
              textColor: t.danger,
              isBorder: true,
              borderColor: t.dangerBorder,
              onPressed: isActionLoading ? null : () => HappyHourActionHelper.deny(happyHour),
            ) : CustomButtonWidget(
              buttonText: actionKey == 'cancel' ? 'close'.tr : 'cancel'.tr,
              color: t.neutralTileBg,
              textColor: t.text,
              isBorder: true,
              borderColor: t.neutralTileBorder,
              onPressed: () => widget.fromNotification ? Get.offAllNamed(RouteHelper.getInitialRoute()) : Get.back(),
            )),
            const SizedBox(width: 12),

            Expanded(child: CustomButtonWidget(
              buttonText: actionKey.tr,
              isLoading: isActionLoading,
              color: HappyHourHelper.actionColor(context, actionKey),
              onPressed: actionKey == 'view' ? null : () => HappyHourActionHelper.run(happyHour, actionKey: actionKey),
            )),

        ]),
      ),
    );
  }

}
