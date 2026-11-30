part of '../../screens/create_bundle_package_screen.dart';

/// One line of the bundle under construction: the item, the combination it was
/// picked with, its price, and a remove action.
///
/// Quantity is fixed at 1 — a bundle line is always one copy of the item, so
/// there is no stepper to edit it.
class _SelectedBundleItemCard extends StatelessWidget {
  final BundleSelectedItem selectedItem;
  final VoidCallback onRemove;

  const _SelectedBundleItemCard({required this.selectedItem, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Item item = selectedItem.item;

    final String addOnSummary = selectedItem.addOnSummary;
    final List<String> subtitleParts = [
      if((item.storeCategoryName ?? '').isNotEmpty) item.storeCategoryName!,
      if(selectedItem.variationSummary.isNotEmpty) selectedItem.variationSummary,
    ];

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CustomImageWidget(image: item.imageFullUrl ?? '', height: 46, width: 46, fit: BoxFit.cover),
          ),
          const SizedBox(width: 12),

          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            Text(
              item.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: 14, color: t.text),
            ),

            if(subtitleParts.isNotEmpty)
              Text(
                subtitleParts.join(' | '), maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted),
              ),

            if(addOnSummary.isNotEmpty)
              Text(
                '${'add_on'.tr} : $addOnSummary',
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted),
              ),
          ])),

        ]),
        const SizedBox(height: 10),

        Row(children: [

          Expanded(child: Text(
            PriceConverterHelper.convertPrice(selectedItem.lineTotal),
            style: robotoBold.copyWith(fontSize: 15, color: t.brandDark),
          )),

          _RemoveButton(onTap: onRemove),

        ]),

    ]);
  }
}


class _RemoveButton extends StatelessWidget {
  final VoidCallback onTap;
  const _RemoveButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius radius = BorderRadius.circular(12);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          height: 36, width: 36,
          decoration: BoxDecoration(
            color: t.danger.withValues(alpha: 0.1), borderRadius: radius,
            border: Border.all(color: t.dangerBorder),
          ),
          child: Icon(Icons.delete_outline_rounded, size: 19, color: t.danger),
        ),
      ),
    );
  }
}
