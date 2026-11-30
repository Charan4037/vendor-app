part of '../../screens/bogo_offer_setup_screen.dart';

class _OfferDetailsView extends StatelessWidget {
  final BogoOfferInfo info;
  const _OfferDetailsView({required this.info});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        _OfferSummaryCard(info: info),

        // if(info.rejectionReason != null) ...[
        //   const SizedBox(height: Dimensions.paddingSizeDefault),
        //   _RejectionReasonBanner(reason: info.rejectionReason!),
        // ],
        const SizedBox(height: 14),

        _OfferItemsCard(label: 'buy_item'.tr, items: info.buyItems),
        const SizedBox(height: 14),

        _OfferItemsCard(label: 'get_item'.tr, items: info.getItems),

      ]),
    );
  }
}

class _OfferSummaryCard extends StatelessWidget {
  final BogoOfferInfo info;
  const _OfferSummaryCard({required this.info});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return OfferSurface(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: CustomImageWidget(image: info.bannerImage, height: 120, width: double.infinity, fit: BoxFit.cover),
        ),
        const SizedBox(height: 14),

        Text(info.title, style: robotoBold.copyWith(fontSize: 17, height: 1.25, color: t.text)),
        const SizedBox(height: 6),

        ReadMoreText(
          info.description,
          style: robotoRegular.copyWith(fontSize: 13.5, height: 1.45, color: t.textMuted),
          trimMode: TrimMode.Line,
          trimLines: 2,
          colorClickableText: t.brand,
          lessStyle: robotoBold.copyWith(fontSize: 13.5, color: t.brand),
          moreStyle: robotoBold.copyWith(fontSize: 13.5, color: t.brand),
          trimCollapsedText: 'see_more'.tr,
          trimExpandedText: ' ${'see_less'.tr}',
        ),
        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.neutralTileBorder)),
          child: Column(children: [
            _InfoRow(label: 'offer_created'.tr, value: info.createdAt),
            _InfoRow(label: 'usage_limit'.tr, value: '${'per_person'.tr} ${info.usageLimitPerPerson} ${'order'.tr}'),
            _InfoRow(label: 'usage_limit_total'.tr, value: '${info.usageLimitTotal} ${'order'.tr}'),
            _InfoRow(label: 'validity'.tr, value: info.validity, showDivider: false),
          ]),
        ),

      ]),
    );
  }
}

// class _RejectionReasonBanner extends StatelessWidget {
//   final String reason;
//   const _RejectionReasonBanner({required this.reason});

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall, horizontal: 12),
//       decoration: BoxDecoration(
//         color: theme.colorScheme.error.withValues(alpha: 0.1),
//         borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
//       ),
//       child: Text.rich(
//         TextSpan(children: [
//           TextSpan(text: '${'rejection_reason'.tr}: ', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: theme.colorScheme.error)),
//           TextSpan(text: reason, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: theme.colorScheme.error)),
//         ]),
//       ),
//     );
//   }
// }

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showDivider;
  const _InfoRow({required this.label, required this.value, this.showDivider = true});

  @override
  Widget build(BuildContext context) {
    return OfferInfoRow(label: label, value: value, showDivider: showDivider);
  }
}

class _OfferItemsCard extends StatelessWidget {
  final String label;
  final List<BogoSelectedItemResult> items;
  const _OfferItemsCard({required this.label, required this.items});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return OfferSectionCard(
      title: label,
      subtitle: 'customers_must_buy_the_selected_items_with_the_specific_quantities_to_qualify_for_the_bogo_offer'.tr,
      child: Column(children: [

        ...List.generate(items.length * 2 - 1, (i) {
          if(i.isOdd) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1, color: t.divider),
            );
          }
          return _SelectedItemCardWidget(result: items[i ~/ 2], onRemove: null);
        }),

      ]),
    );
  }
}
