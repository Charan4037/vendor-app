import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/rental_module/provider/controllers/provider_controller.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// Dropdown-style field for the reel "order now" item with a locally searchable
/// list. The item list and its loading state are owned by the caller.
class ReelItemSelectorWidget extends StatelessWidget {
  final List<Item> items;
  final int? selectedItemId;
  final bool isLoading;
  final ValueChanged<int?> onSelected;

  const ReelItemSelectorWidget({
    super.key,
    required this.items,
    required this.selectedItemId,
    required this.isLoading,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {

    final String moduleType = Get.find<AuthController>().getModuleType();
    bool isRental = moduleType == 'rental';
    bool isService = moduleType == 'service';
    final Item? selected = selectedItemId == null
        ? null
        : items.cast<Item?>().firstWhere((i) => i?.id == selectedItemId, orElse: () => null);

    final ProfileTokens t = ProfileTokens.of(context);
    final Color line = t.dark ? Colors.white.withValues(alpha: 0.18) : const Color(0xFFCBD3CE);
    return Container(
      decoration: BoxDecoration(
        color: t.card,
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: isLoading ? null : () => _openSearchSheet(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(children: [
            Expanded(child: _buildFieldContent(context, selected, isRental: isRental, isService: isService)),
            const SizedBox(width: Dimensions.paddingSizeSmall),
            isLoading
                ? SizedBox(
                    height: 18, width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: t.brand),
                  )
                : Icon(Icons.keyboard_arrow_down_rounded, color: t.textMuted),
          ]),
        ),
      ),
    );
  }

  Widget _buildFieldContent(BuildContext context, Item? selected, {required bool isRental, required bool isService}) {
    if (isLoading) {
      return Text('loading'.tr, style: robotoRegular.copyWith(color: Theme.of(context).hintColor));
    }
    if (selected != null) {
      return Text(
        selected.name ?? '',
        maxLines: 1, overflow: TextOverflow.ellipsis,
        style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: ProfileTokens.of(context).text),
      );
    }
    final String hintText = isRental ? 'Select_vehicle'.tr : isService ? 'select_service'.tr : 'select_item'.tr;
    return RichText(
      text: TextSpan(
        text: hintText,
        style: robotoRegular.copyWith(color: Theme.of(context).hintColor),
        children: [
          TextSpan(text: ' *', style: robotoRegular.copyWith(color: Theme.of(context).colorScheme.error)),
        ],
      ),
    );
  }

  void _openSearchSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ItemSearchSheet(
        items: items,
        selectedItemId: selectedItemId,
        onSelected: onSelected,
      ),
    );
  }
}

class _ItemSearchSheet extends StatefulWidget {
  final List<Item> items;
  final int? selectedItemId;
  final ValueChanged<int?> onSelected;

  const _ItemSearchSheet({
    required this.items,
    required this.selectedItemId,
    required this.onSelected,
  });

  @override
  State<_ItemSearchSheet> createState() => _ItemSearchSheetState();
}

class _ItemSearchSheetState extends State<_ItemSearchSheet> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late List<Item> _filteredItems;

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;

    final bool isRental = Get.find<AuthController>().getModuleType() == 'rental';
    if (isRental) {
      _scrollController.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      final providerController = Get.find<ProviderController>();
      if (!providerController.isLoading && providerController.vehicleList != null && providerController.vehiclePageSize != null && providerController.vehiclePageSize! > 0) {
        int nextPage = (providerController.vehicleList!.length ~/ providerController.vehiclePageSize!) + 1;
        providerController.getVehicleList(offset: nextPage.toString(), search: _searchController.text.trim()).then((_) {
          setState(() {});
        });
      }
    }
  }

  void _onSearchChanged(String value) {
    final String query = value.trim().toLowerCase();
    setState(() {
      _filteredItems = query.isEmpty
          ? widget.items
          : widget.items.where((i) => (i.name ?? '').toLowerCase().contains(query)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final String moduleType = Get.find<AuthController>().getModuleType();
    bool isRental = moduleType == 'rental';
    bool isService = moduleType == 'service';
    final ProfileTokens t = ProfileTokens.of(context);
    final Color line = t.dark ? Colors.white.withValues(alpha: 0.18) : const Color(0xFFCBD3CE);
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(children: [
          Container(
            height: 4, width: 40,
            decoration: BoxDecoration(
              color: t.divider,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 16),

          isRental ? const SizedBox.shrink() : TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            textInputAction: TextInputAction.search,
            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.text),
            decoration: InputDecoration(
              hintText: isService ? 'search_service'.tr : 'search_item'.tr,
              hintStyle: robotoRegular.copyWith(color: t.textMuted),
              prefixIcon: Icon(Icons.search_rounded, color: t.textMuted),
              isDense: true,
              filled: true, fillColor: t.card,
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
              border: border(line, 1),
              enabledBorder: border(line, 1),
              focusedBorder: border(t.brand, 1.6),
            ),
          ),
          SizedBox(height: isRental ? 0 : 12),

          Expanded(
            child: isRental
                ? GetBuilder<ProviderController>(builder: (providerController) {
                    return widget.items.isEmpty
                        ? Center(child: Text('no_vehicle_found'.tr, style: robotoMedium.copyWith(color: t.textMuted)))
                        : Stack(
                            children: [
                              ListView.separated(
                                controller: _scrollController,
                                itemCount: widget.items.length,
                                separatorBuilder: (context, index) => Divider(height: 1, color: t.divider),
                                itemBuilder: (context, index) {
                                  final Item item = widget.items[index];
                                  final bool isSelected = item.id == widget.selectedItemId;
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(
                                      item.name ?? '',
                                      maxLines: 1, overflow: TextOverflow.ellipsis,
                                      style: (isSelected ? robotoBold : robotoMedium).copyWith(
                                        fontSize: Dimensions.fontSizeDefault,
                                        color: isSelected ? t.brandDark : t.text,
                                      ),
                                    ),
                                    trailing: isSelected ? Icon(Icons.check_circle_rounded, color: t.brand, size: 22) : null,
                                    onTap: () {
                                      widget.onSelected(item.id);
                                      Navigator.pop(context);
                                    },
                                  );
                                },
                              ),
                              if (providerController.isLoading)
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                                    color: t.card,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: t.brand,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                  })
                : _filteredItems.isEmpty
                    ? Center(child: Text(isService ? 'no_service_found'.tr : 'no_item_found'.tr, style: robotoMedium.copyWith(color: t.textMuted)))
                    : ListView.separated(
                        controller: _scrollController,
                        itemCount: _filteredItems.length,
                        separatorBuilder: (context, index) => Divider(height: 1, color: t.divider),
                        itemBuilder: (context, index) {
                          final Item item = _filteredItems[index];
                          final bool isSelected = item.id == widget.selectedItemId;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              item.name ?? '',
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: (isSelected ? robotoBold : robotoMedium).copyWith(
                                fontSize: Dimensions.fontSizeDefault,
                                color: isSelected ? t.brandDark : t.text,
                              ),
                            ),
                            trailing: isSelected ? Icon(Icons.check_circle_rounded, color: t.brand, size: 22) : null,
                            onTap: () {
                              widget.onSelected(item.id);
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
          ),
        ]),
      ),
    );
  }
}
