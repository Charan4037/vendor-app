part of '../../screens/bogo_offer_setup_screen.dart';

class _ItemDropdownOverlay extends StatelessWidget {
  final ThemeData theme;
  final LayerLink layerLink;
  final double width;
  final bool showAbove;
  final double maxHeight;
  final BogoOfferController bogoOfferController;
  final TextEditingController searchController;
  final ScrollController scrollController;
  final String searchQuery;
  final Set<int> selectedIds;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onDismiss;
  final Future<void> Function(BuildContext context, Item item) onItemTap;

  const _ItemDropdownOverlay({
    required this.theme, required this.layerLink, required this.width, required this.showAbove, required this.maxHeight,
    required this.bogoOfferController, required this.searchController, required this.scrollController, required this.searchQuery,
    required this.selectedIds, required this.onSearchChanged, required this.onDismiss, required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    final List<Item>? productList = bogoOfferController.bogoItems;
    final List<Item> filteredItems = productList == null ? [] : searchQuery.isEmpty
        ? productList
        : productList.where((item) => (item.name ?? '').toLowerCase().contains(searchQuery)).toList();

    return Stack(children: [

      Positioned.fill(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: onDismiss,
        ),
      ),

      CompositedTransformFollower(
        link: layerLink,
        showWhenUnlinked: false,
        targetAnchor: showAbove ? Alignment.topLeft : Alignment.bottomLeft,
        followerAnchor: showAbove ? Alignment.bottomLeft : Alignment.topLeft,
        offset: Offset(0, showAbove ? -4 : 4),
        child: Material(
          elevation: 8,
          shadowColor: Colors.black.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(18),
          color: ProfileTokens.of(context).card,
          surfaceTintColor: Colors.transparent,
          child: Container(
            width: width,
            constraints: BoxConstraints(maxHeight: maxHeight),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: ProfileTokens.of(context).cardBorder),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [

              TextField(
                controller: searchController,
                autofocus: false,
                onChanged: onSearchChanged,
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault),
                decoration: InputDecoration(
                  hintText: 'search_by_item_name'.tr,
                  hintStyle: robotoRegular.copyWith(color: theme.hintColor),
                  prefixIcon: Icon(Icons.search_rounded, color: theme.hintColor, size: 22),
                  isDense: true,
                  filled: true,
                  fillColor: ProfileTokens.of(context).neutralTileBg,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: ProfileTokens.of(context).neutralTileBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: ProfileTokens.of(context).neutralTileBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: theme.primaryColor, width: 1.6),
                  ),
                ),
              ),

              const SizedBox(height: 12),
              Flexible(
                child: productList == null ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
                  child: Center(child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))),
                ) : filteredItems.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
                        child: Text('no_item_found'.tr, style: robotoMedium.copyWith(color: ProfileTokens.of(context).textMuted)),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.zero,
                        controller: scrollController,
                        itemCount: filteredItems.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final Item item = filteredItems[index];
                          // Already picked once doesn't block re-selection — the vendor can add the
                          // same food again with a different size/add-ons combination. Exact-duplicate
                          // combinations are rejected after the variation picker, not here.
                          final bool isAlreadyAdded = item.id != null && selectedIds.contains(item.id);
                          final ProfileTokens t = ProfileTokens.of(context);
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: isAlreadyAdded ? t.tileBg : t.card,
                              borderRadius: BorderRadius.circular(14),
                              border:  Border.all(color: isAlreadyAdded ? t.tileBorder : t.cardBorder, width: 1),
                            ),
                            child: ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: CustomImageWidget(image: item.imageFullUrl ?? '', height: 40, width: 40, fit: BoxFit.cover),
                              ),
                              title: Text(
                                item.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: robotoBold.copyWith(fontSize: 14.5, color: t.text),
                              ),
                              subtitle: Text(item.storeCategoryName ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 12.5, color: t.textMuted)),
                              trailing: isAlreadyAdded ? Icon(Icons.check_circle_rounded, color: t.brand, size: 20) : null,
                              onTap: () => onItemTap(context, item),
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
