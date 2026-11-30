part of "../../screens/bogo_offer_setup_screen.dart";

class _ItemQuantitySection extends StatelessWidget {
  final String label;
  final int quantity;
  final String hintSuffixKey;
  final GlobalKey<_SelectItemFieldState> selectItemKey;
  final bool allowRemoveSelection;
  final List<BogoSelectedItemResult> initialItems;
  final VoidCallback? onChanged;
  const _ItemQuantitySection({
    required this.label, required this.quantity, required this.hintSuffixKey,
    required this.selectItemKey, required this.allowRemoveSelection, this.initialItems = const [], this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return OfferSurface(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Text(label, style: robotoBold.copyWith(fontSize: 16.5, height: 1.25, color: t.text)),
        const SizedBox(height: 3),

        Text(
          'customers_must_buy_the_selected_items_with_the_specific_quantities_to_qualify_for_the_bogo_offer'.tr,
          style: robotoRegular.copyWith(fontSize: 13, height: 1.35, color: t.textMuted),
        ),
        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: t.badgeWarnBg.withValues(alpha: t.dark ? 1 : 0.6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.planAccent.withValues(alpha: t.dark ? 0.4 : 0.55)),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              height: 24, width: 24,
              decoration: BoxDecoration(color: t.planAccent, shape: BoxShape.circle),
              child: Icon(Icons.priority_high_rounded, color: t.dark ? const Color(0xFF3A2A06) : Colors.white, size: 16),
            ),
            const SizedBox(width: 10),

            Expanded(
              child: Text(
                '${'you_must_add'.tr} $quantity ${quantity == 1 ? 'item'.tr : 'items'.tr} ${hintSuffixKey.tr}',
                style: robotoMedium.copyWith(fontSize: 13, height: 1.4, color: t.badgeWarnText),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 14),

        _SelectItemField(
          key: selectItemKey, maxCount: quantity, allowRemoveSelection: allowRemoveSelection,
          initialItems: initialItems, onChanged: onChanged,
        ),

      ]),
    );
  }
}

class _SelectItemField extends StatefulWidget {
  final int maxCount;
  final bool allowRemoveSelection;
  final List<BogoSelectedItemResult> initialItems;
  final VoidCallback? onChanged;
  const _SelectItemField({
    super.key, required this.maxCount, required this.allowRemoveSelection, this.initialItems = const [], this.onChanged,
  });

  @override
  State<_SelectItemField> createState() => _SelectItemFieldState();
}

class _SelectItemFieldState extends State<_SelectItemField> {
  final OverlayPortalController _overlayController = OverlayPortalController();
  final LayerLink _layerLink = LayerLink();
  final GlobalKey _fieldKey = GlobalKey();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _dropdownScrollController = ScrollController();
  late final List<BogoSelectedItemResult> _selectedItems = List.of(widget.initialItems);
  String _searchQuery = '';

  bool get _isFull => _selectedItems.length >= widget.maxCount;
  List<BogoSelectedItemResult> get selectedItems => _selectedItems;

  @override
  void dispose() {
    _dropdownScrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => _searchQuery = value.trim().toLowerCase());
  }

  void _toggleOverlay() {
    if(_isFull) return;

    if(_overlayController.isShowing) {
      _overlayController.hide();
    } else {
      setState(() {
        _searchController.clear();
        _searchQuery = '';
      });
      _overlayController.show();
    }
  }

  Future<void> _openItemDetails(BuildContext context, Item item) async {
    final BogoSelectedItemResult? result = await showModalBottomSheet<BogoSelectedItemResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BogoItemDetailsBottomSheet(item: item),
    );

    if(result == null) return;

    setState(() => _selectedItems.add(result));
    _overlayController.hide();
    widget.onChanged?.call();
  }

  void _removeSelectedItem(int index) {
    setState(() => _selectedItems.removeAt(index));
    widget.onChanged?.call();
  }

  void reset() {
    if(_overlayController.isShowing) {
      _overlayController.hide();
    }
    setState(() {
      _selectedItems.clear();
      _selectedItems.addAll(widget.initialItems);
    });
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      GetBuilder<BogoOfferController>(builder: (bogoOfferController) {
        return CompositedTransformTarget(
          link: _layerLink,
          child: OverlayPortal(
            controller: _overlayController,
            overlayChildBuilder: (overlayContext) {
              final RenderBox? fieldBox = _fieldKey.currentContext?.findRenderObject() as RenderBox?;
              final double width = fieldBox?.size.width ?? 280;
              final double fieldHeight = fieldBox?.size.height ?? 0;
              final double fieldTop = fieldBox?.localToGlobal(Offset.zero).dy ?? 0;
              final double screenHeight = MediaQuery.of(context).size.height;

              const double preferredDropdownHeight = 280;
              final double spaceBelow = screenHeight - (fieldTop + fieldHeight);
              final double spaceAbove = fieldTop;
              final bool showAbove = spaceBelow < preferredDropdownHeight && spaceAbove > spaceBelow;
              final double maxDropdownHeight = (showAbove ? spaceAbove : spaceBelow) - Dimensions.paddingSizeDefault;

              return _ItemDropdownOverlay(
                theme: theme,
                layerLink: _layerLink,
                width: width,
                showAbove: showAbove,
                maxHeight: maxDropdownHeight.clamp(150, preferredDropdownHeight),
                bogoOfferController: bogoOfferController,
                searchController: _searchController,
                scrollController: _dropdownScrollController,
                searchQuery: _searchQuery,
                selectedIds: _selectedItems.map((e) => e.item.id).whereType<int>().toSet(),
                onSearchChanged: _onSearchChanged,
                onDismiss: _overlayController.hide,
                onItemTap: _openItemDetails,
              );
            },
            child: Opacity(
              opacity: _isFull ? 0.5 : 1,
              child: Container(
                key: _fieldKey,
                decoration: BoxDecoration(
                  color: ProfileTokens.of(context).card,
                  border: Border.all(color: ProfileTokens.of(context).neutralTileBorder),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _toggleOverlay,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                    child: Row(children: [
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            text: 'select_item'.tr,
                            style: robotoRegular.copyWith(color: theme.hintColor),
                            children: [
                              TextSpan(text: ' *', style: robotoRegular.copyWith(color: theme.colorScheme.error)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: Dimensions.paddingSizeSmall),
                      Icon(Icons.keyboard_arrow_down_rounded, color: theme.hintColor),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
      SizedBox(height: Dimensions.paddingSizeExtraSmall),

      if(_selectedItems.isNotEmpty)
        ...List.generate(_selectedItems.length * 2 - 1, (i) {
          if(i.isOdd) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
              child: Row(children: [
                Expanded(child: Divider(color: ProfileTokens.of(context).divider)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                  child: Text('and'.tr.toUpperCase(), style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: ProfileTokens.of(context).textMuted)),
                ),
                Expanded(child: Divider(color: ProfileTokens.of(context).divider)),
              ]),
            );
          }

          final int index = i ~/ 2;
          return Padding(
            padding: EdgeInsets.only(top: index == 0 ? Dimensions.paddingSizeSmall : 0),
            child: _SelectedItemCardWidget(
              result: _selectedItems[index],
              onRemove: widget.allowRemoveSelection ? () => _removeSelectedItem(index) : null,
            ),
          );
        }),

    ]);
  }
}
