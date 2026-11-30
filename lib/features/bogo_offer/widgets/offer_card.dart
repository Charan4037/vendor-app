part of "../screens/bogo_campaign_list_screen.dart";

class _OfferCard extends StatefulWidget {
  final BogoOffer offer;
  const _OfferCard({required this.offer});

  @override
  State<_OfferCard> createState() => _OfferCardState();
}

class _OfferCardState extends State<_OfferCard> {
  bool _isLeaving = false;
  bool _isApproving = false;

  Future<void> _leaveOffer() async {
    final BogoOfferController bogoOfferController = Get.find<BogoOfferController>();
    setState(() => _isLeaving = true);

    final bool isSuccess = await bogoOfferController.leaveBogoOffer(widget.offer.id!);
    if(isSuccess) {
      bogoOfferController.getBogoOfferList(offset: '1');
    }
    if(mounted) {
      setState(() => _isLeaving = false);
    }
  }

  Future<void> _approveOffer() async {
    final BogoOfferController bogoOfferController = Get.find<BogoOfferController>();
    setState(() => _isApproving = true);

    final bool isSuccess = await bogoOfferController.respondToBogoOffer(widget.offer.id!, status: BogoOfferStatus.approved);
    if(isSuccess) {
      bogoOfferController.getBogoOfferList(offset: '1');
    }
    if(mounted) {
      setState(() => _isApproving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BogoOffer offer = widget.offer;
    final bool isExpired = offer.isExpired ?? false;
    final bool isJoined = offer.enrollmentState != 'not_joined';
    final int buyQuantity = offer.buyQty ?? 0;
    final int getQuantity = offer.getQty ?? 0;
    final String dateRange = '${offer.startDate != null ? DateConverterHelper.convertDateToDate(offer.startDate!) : ''} - ${offer.endDate != null ? DateConverterHelper.convertDateToDate(offer.endDate!) : ''}';

    final BogoOfferActions actions = offer.actions ?? BogoOfferActions();
    final bool canRespond = actions.canRespond ?? false;
    final bool canJoin = actions.canJoin ?? false;
    final bool canCancel = actions.canCancel ?? false;
    final bool canLeave = actions.canLeave ?? false;
    final bool canResubmit = actions.canResubmit ?? false;
    final bool hasAction = canRespond || canJoin || canCancel || canLeave || canResubmit;
    final bool isDanger = canCancel || canLeave;
    final bool isLoadingAction = canRespond ? _isApproving : (canCancel || canLeave) && _isLeaving;

    return OfferSurface(
      padding: const EdgeInsets.all(12),
      onTap: () {
        Get.to(() => BogoOfferSetupScreen(
          buyQuantity: buyQuantity, getQuantity: getQuantity, isExpired: isExpired,
          offerId: offer.id, status: offer.enrollmentState == 'not_joined' ? null : offer.enrollmentState,
        ));
      },
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: AspectRatio(aspectRatio: 3/1, child: CustomImageWidget(image: offer.imageFullUrl ?? '',width: double.infinity, height: double.infinity, fit: BoxFit.cover)),
        ),
        const SizedBox(height: 12),

        Row(children: [
          Flexible(
            child: Text(offer.title ?? '', style: robotoBold.copyWith(fontSize: 15.5, height: 1.25, color: t.text), maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 8),

          if(offer.isNotVisibleToCustomers)
            _VisibilityWarningTooltip(reasons: offer.visibilityReasons ?? const []),

          if(isJoined)
            OfferPill(text: (offer.enrollmentState ?? '').tr, kind: offerPillKindOf(offer.enrollmentState), fontSize: 11.5),
        ]),
        const SizedBox(height: 10),

        Row(children: [
          Icon(Icons.calendar_today_outlined, size: 14, color: t.textMuted),
          const SizedBox(width: 6),

          Expanded(
            child: Text(
              dateRange, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoMedium.copyWith(fontSize: 13, color: t.textSecondary),
            ),
          ),
          const SizedBox(width: 8),

          if(isExpired)
            OfferPill(text: 'expired'.tr, kind: OfferPillKind.neutral, fontSize: 12)
          else if(hasAction)
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: isLoadingAction ? null : () {
                if(canRespond) {
                  _approveOffer();
                } else if(canCancel || canLeave) {
                  showCustomBottomSheet(child: LeaveBogoOfferConfirmationBottomSheet(onConfirm: _leaveOffer));
                } else {
                  Get.to(() => BogoOfferSetupScreen(
                    buyQuantity: buyQuantity, getQuantity: getQuantity, isExpired: isExpired,
                    offerId: offer.id, status: canJoin ? null : offer.enrollmentState,
                  ));
                }
              },
              child: Container(
                height: 36, constraints: const BoxConstraints(minWidth: 84), alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: isDanger ? (t.dark ? t.danger.withValues(alpha: 0.16) : const Color(0xFFFEF2F2)) : t.brand,
                  borderRadius: BorderRadius.circular(12),
                  border: isDanger ? Border.all(color: t.dangerBorder) : null,
                ),
                child: isLoadingAction ? SizedBox(
                  height: 16, width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: isDanger ? t.danger : Colors.white),
                ) : Text(
                  canRespond ? 'approve'.tr : canJoin ? 'join'.tr
                      : canCancel ? 'cancel_request'.tr : canLeave ? 'leave'.tr : 'resubmit'.tr,
                  maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                  style: robotoBold.copyWith(fontSize: 13, color: isDanger ? t.danger : Colors.white),
                ),
              ),
            ),
        ]),

      ]),
    );
  }
}


class _VisibilityWarningTooltip extends StatefulWidget {
  final List<String> reasons;
  const _VisibilityWarningTooltip({required this.reasons});

  @override
  State<_VisibilityWarningTooltip> createState() => _VisibilityWarningTooltipState();
}

class _VisibilityWarningTooltipState extends State<_VisibilityWarningTooltip> {
  final GlobalKey<TooltipState> _tooltipKey = GlobalKey<TooltipState>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ProfileTokens t = ProfileTokens.of(context);

    final String message = widget.reasons.isEmpty
        ? 'offer_not_visible_to_customers'.tr
        : '${'reasons_the_bogo_offer_is_on_hold'.tr}\n${widget.reasons.map((reason) => '•  $reason').join('\n')}';

    return Tooltip(
      key: _tooltipKey,
      message: message,
      triggerMode: TooltipTriggerMode.manual,
      preferBelow: false,
      verticalOffset: 15,
      showDuration: const Duration(seconds: 8),
      margin: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.textTheme.bodyLarge!.color,
        borderRadius: BorderRadius.circular(14),
      ),
      textStyle: robotoRegular.copyWith(fontSize: 12.5, height: 1.4, color: theme.cardColor),
      child: GestureDetector(
        onTap: () => _tooltipKey.currentState?.ensureTooltipVisible(),
        child: Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Container(
            height: 28, width: 28, alignment: Alignment.center,
            decoration: BoxDecoration(
              color: t.badgeWarnBg, shape: BoxShape.circle,
              border: Border.all(color: t.planAccent.withValues(alpha: t.dark ? 0.4 : 0.55)),
            ),
            child: Icon(Icons.warning_amber_rounded, size: 17, color: t.badgeWarnText),
          ),
        ),
      ),
    );
  }
}
