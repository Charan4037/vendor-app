part of '../../screens/bogo_offer_setup_screen.dart';

class _SelectedItemCardWidget extends StatelessWidget {
  const _SelectedItemCardWidget({required this.result, required this.onRemove});

  final BogoSelectedItemResult result;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Item item = result.item;

    final List<BogoVariationSummaryLine> sizeLines = result.variationSummaries
        .where((line) => line.groupName.trim().toLowerCase() == 'size').toList();
    final BogoVariationSummaryLine? sizeLine = sizeLines.isEmpty ? null : sizeLines.first;
    final List<BogoVariationSummaryLine> otherLines = result.variationSummaries
        .where((line) => line.groupName.trim().toLowerCase() != 'size').toList();

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: CustomImageWidget(image: item.imageFullUrl ?? '', height: 56, width: 56, fit: BoxFit.cover),
      ),
      const SizedBox(width: 12),

      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(
            item.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: 14.5, color: t.text),
          ),

          if(sizeLine != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                '${sizeLine.groupName} : ${sizeLine.selectedLabels}', maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoRegular.copyWith(fontSize: 12.5, color: t.textMuted),
              ),
            ),

          if(otherLines.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: ReadMoreText.rich(
                TextSpan(children: [
                  for(int i = 0; i < otherLines.length; i++) ...[
                    TextSpan(
                      text: '${otherLines[i].groupName}: ',
                      style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted),
                    ),
                    TextSpan(
                      text: otherLines[i].selectedLabels,
                      style: robotoRegular.copyWith(fontSize: 12.5, color: t.textMuted),
                    ),
                    if(i != otherLines.length - 1) const TextSpan(text: '   '),
                  ],
                ]),
                trimLines: sizeLine != null ? 1 : 2,
                trimMode: TrimMode.Line,
                colorClickableText: t.brand,
                trimCollapsedText: 'see_more'.tr,
                trimExpandedText: ' ${'see_less'.tr}',
                moreStyle: robotoBold.copyWith(fontSize: 12.5, color: t.brand),
                lessStyle: robotoBold.copyWith(fontSize: 12.5, color: t.brand),
              ),
            ),
        ]),
      ),
      const SizedBox(width: 10),

      Column(children: [
        if(onRemove != null) ...[
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onRemove,
            child: Container(
              height: 26, width: 26, alignment: Alignment.center,
              decoration: BoxDecoration(color: t.neutralTileBg, shape: BoxShape.circle, border: Border.all(color: t.neutralTileBorder)),
              child: Icon(Icons.close_rounded, size: 15, color: t.neutralIcon),
            ),
          ),
          const SizedBox(height: 8),
        ],

        Container(
          constraints: const BoxConstraints(minWidth: 34),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.tileBorder)),
          child: Text('${result.quantity}', style: robotoBold.copyWith(fontSize: 14, color: t.brandDark)),
        ),
      ]),
    ]);
  }
}
