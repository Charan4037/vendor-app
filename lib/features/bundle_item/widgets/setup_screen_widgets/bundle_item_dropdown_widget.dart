part of '../../screens/create_bundle_package_screen.dart';

/// The searchable item list that drops out of the "Select Bundle Item" field.
class _BundleItemDropdownOverlay extends StatelessWidget {
  final ThemeData theme;
  final LayerLink layerLink;
  final double width;
  final bool showAbove;
  final double maxHeight;
  final BundleItemController bundleItemController;
  final TextEditingController searchController;
  final ScrollController scrollController;
  final String searchQuery;
  final Set<int> selectedIds;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onDismiss;
  final Future<void> Function(BuildContext context, BundleCatalogueItem row) onItemTap;

  const _BundleItemDropdownOverlay({
    required this.theme, required this.layerLink, required this.width, required this.showAbove, required this.maxHeight,
    required this.bundleItemController, required this.searchController, required this.scrollController, required this.searchQuery,
    required this.selectedIds, required this.onSearchChanged, required this.onDismiss, required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final List<BundleCatalogueItem>? itemList = bundleItemController.bundleItems;
    final List<BundleCatalogueItem> filteredItems = itemList == null ? [] : searchQuery.isEmpty
        ? itemList
        : itemList.where((row) => (row.item.name ?? '').toLowerCase().contains(searchQuery)).toList();

    return Stack(children: [

      Positioned.fill(child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: onDismiss,
      )),

      CompositedTransformFollower(
        link: layerLink,
        showWhenUnlinked: false,
        targetAnchor: showAbove ? Alignment.topLeft : Alignment.bottomLeft,
        followerAnchor: showAbove ? Alignment.bottomLeft : Alignment.topLeft,
        offset: Offset(0, showAbove ? -4 : 4),
        child: Material(
          elevation: t.dark ? 0 : 8,
          shadowColor: Colors.black.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(18),
          color: t.card,
          child: Container(
            width: width,
            constraints: BoxConstraints(maxHeight: maxHeight),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: t.cardBorder)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [

              TextField(
                controller: searchController,
                autofocus: false,
                onChanged: onSearchChanged,
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.text),
                decoration: InputDecoration(
                  hintText: 'search_by_item_name'.tr,
                  hintStyle: robotoRegular.copyWith(color: t.textMuted),
                  prefixIcon: Icon(Icons.search_rounded, color: t.textMuted, size: 21),
                  filled: true, fillColor: t.neutralTileBg,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: t.neutralTileBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: t.neutralTileBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: t.brand, width: 1.4),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Flexible(
                child: itemList == null ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
                  child: Center(child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))),
                ) : filteredItems.isEmpty ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
                  child: Text('no_item_found'.tr, textAlign: TextAlign.center, style: robotoMedium.copyWith(color: t.textMuted)),
                ) : ListView.separated(
                  padding: EdgeInsets.zero,
                  controller: scrollController,
                  itemCount: filteredItems.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final BundleCatalogueItem row = filteredItems[index];
                    final Item item = row.item;
                    /// Already in the bundle doesn't block re-selection — the same item can be
                    /// added again with a different size or add-ons. Identical combinations are
                    /// merged after the picker, not blocked here.
                    final bool isAlreadyAdded = item.id != null && selectedIds.contains(item.id);
                    /// The endpoint returns unavailable items rather than hiding them, so that a
                    /// vendor who cannot find one can tell it is ineligible rather than missing.
                    final bool isAvailable = row.isAvailable;

                    return Opacity(
                      opacity: isAvailable ? 1 : 0.5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: isAlreadyAdded ? t.tileBg : null,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: isAlreadyAdded ? t.tileBorder : t.cardBorder, width: 1),
                        ),
                        child: ListTile(
                          dense: true,
                          enabled: isAvailable,
                          contentPadding: EdgeInsets.zero,
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: CustomImageWidget(image: item.imageFullUrl ?? '', height: 42, width: 42, fit: BoxFit.cover),
                          ),
                          title: Text(
                            item.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: robotoBold.copyWith(fontSize: 14.5, color: t.text),
                          ),
                          subtitle: Text(
                            isAvailable ? (item.storeCategoryName ?? '') : 'currently_unavailable'.tr,
                            maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: robotoRegular.copyWith(
                              fontSize: Dimensions.fontSizeSmall,
                              color: isAvailable ? t.textMuted : t.danger,
                            ),
                          ),
                          trailing: isAlreadyAdded ? Icon(Icons.check_circle_rounded, color: t.brand, size: 20) : null,
                          onTap: isAvailable ? () => onItemTap(context, row) : null,
                        ),
                      ),
                    );
                  },
                ),
              ),

            ]),
          ),
        ),
      ),

    ]);
  }
}
