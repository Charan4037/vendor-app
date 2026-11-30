import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_details_model.dart';
import 'package:sixam_mart_store/features/order_edit/controllers/order_edit_controller.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// Item details + variation / add-on selection sheet shown when adding a new item
/// to an order, or editing an item already in the order ([orderDetails] +
/// [editIndex] set). Supports both the new `foodVariations` system and the old
/// `variations`/choice-option system. Variation validation mirrors stackfood.
class ItemDetailsBottomSheetWidget extends StatefulWidget {
  final Item item;
  final OrderDetailsModel? orderDetails;
  final int? editIndex;
  const ItemDetailsBottomSheetWidget({super.key, required this.item, this.orderDetails, this.editIndex});

  @override
  State<ItemDetailsBottomSheetWidget> createState() => _ItemDetailsBottomSheetWidgetState();
}

class _ItemDetailsBottomSheetWidgetState extends State<ItemDetailsBottomSheetWidget> {
  late final bool _isNewVariation;
  late final List<FoodVariation> _foodVariations;
  late final List<List<bool>> _foodSelected;

  late final List<Variation> _variations;
  late final List<ChoiceOptions> _choiceOptions;
  late final List<int> _selectedChoiceIndex;
  int _selectedVariationIndex = 0;

  late final List<AddOns> _addOns;
  late final List<bool> _addOnSelected;
  late final List<int> _addOnQty;

  int _quantity = 1;

  /// In add mode, the index of an order line whose item + variation matches the
  /// current selection (so we update its quantity instead of adding a duplicate).
  int _matchedIndex = -1;

  @override
  void initState() {
    super.initState();
    _foodVariations = widget.item.foodVariations ?? [];
    _isNewVariation = _foodVariations.isNotEmpty;
    _foodSelected = _foodVariations.map((fv) => List<bool>.filled(fv.variationValues?.length ?? 0, false)).toList();

    _variations = widget.item.variations ?? [];
    _choiceOptions = widget.item.choiceOptions ?? [];
    _selectedChoiceIndex = List<int>.filled(_choiceOptions.length, 0);

    _addOns = widget.item.addOns ?? [];
    _addOnSelected = List<bool>.filled(_addOns.length, false);
    _addOnQty = List<int>.filled(_addOns.length, 1);

    if(widget.orderDetails != null) _prefillFromOrderItem(widget.orderDetails!);
    _updateMatch();
  }

  bool get _isEditMode => widget.editIndex != null;
  bool get _showUpdate => _isEditMode || _matchedIndex != -1;

  /// Pre-selects the variations / add-ons / quantity of an item already in the order.
  void _prefillFromOrderItem(OrderDetailsModel orderItem) {
    _quantity = orderItem.quantity ?? 1;

    if(_isNewVariation) {
      /// an existing item may store its selected values either as foodVariation
      /// (a line added in this edit session) or as a flat variation list of level
      /// names (a line loaded back from the order API) — handle both.
      final Set<String> selectedLevels = {};
      for(final fv in orderItem.foodVariation ?? []) {
        for(final v in fv.variationValues ?? []) {
          if(v.level != null) selectedLevels.add(v.level!);
        }
      }
      for(final v in orderItem.variation ?? []) {
        if(v.type != null) selectedLevels.add(v.type!);
      }
      for(int i = 0; i < _foodVariations.length; i++) {
        for(int j = 0; j < _foodSelected[i].length; j++) {
          final String? level = _foodVariations[i].variationValues?[j].level;
          _foodSelected[i][j] = level != null && selectedLevels.contains(level);
        }
      }
    } else {
      final Variation? selectedVar = (orderItem.variation != null && orderItem.variation!.isNotEmpty) ? orderItem.variation!.first : null;
      if(selectedVar != null) {
        if(_choiceOptions.isNotEmpty) {
          final List<String> parts = (selectedVar.type ?? '').split('-');
          for(int i = 0; i < _choiceOptions.length && i < parts.length; i++) {
            final int idx = (_choiceOptions[i].options ?? []).indexOf(parts[i]);
            if(idx >= 0) _selectedChoiceIndex[i] = idx;
          }
        } else if(_variations.isNotEmpty) {
          final int idx = _variations.indexWhere((v) => v.type == selectedVar.type);
          if(idx >= 0) _selectedVariationIndex = idx;
        }
      }
    }

    final List<AddOn> selectedAddOns = orderItem.addOns ?? [];
    for(int i = 0; i < _addOns.length; i++) {
      _addOnSelected[i] = false;
      _addOnQty[i] = 1;
      for(final sel in selectedAddOns) {
        if(sel.name == _addOns[i].name) {
          _addOnSelected[i] = true;
          _addOnQty[i] = sel.quantity ?? 1;
          break;
        }
      }
    }
  }

  /// Recomputes whether the current selection is exactly the same variation as an
  /// existing order line (add mode only). Only an exact match counts — selecting
  /// fewer or different values is treated as a new combination (Add). On an exact
  /// match the line's quantity is used; otherwise the quantity stays initial.
  void _updateMatch() {
    if(_isEditMode) return;
    final List<OrderDetailsModel> list = Get.find<OrderEditController>().editOrderItemList ?? [];
    final Set<String> current = _selectedVariationSet();
    int found = -1;
    if(current.isNotEmpty) {
      for(int i = 0; i < list.length; i++) {
        if(list[i].itemId != widget.item.id) continue;
        final Set<String> lineSet = _lineVariationSet(list[i]);
        if(lineSet.length == current.length && current.every(lineSet.contains)) {
          found = i;
          break;
        }
      }
    }
    if(found != _matchedIndex) {
      _matchedIndex = found;
      if(found != -1) {
        /// same variation already in the order — mirror its quantity / add-ons
        _prefillFromOrderItem(list[found]);
      } else {
        /// a different / partial selection — start a fresh quantity
        _quantity = 1;
      }
    }
  }

  /// Set of the currently selected variation values (by level / type name).
  Set<String> _selectedVariationSet() {
    Set<String> set = {};
    if(_isNewVariation) {
      for(int i = 0; i < _foodVariations.length; i++) {
        for(int j = 0; j < (_foodVariations[i].variationValues?.length ?? 0); j++) {
          if(_foodSelected[i][j]) set.add(_foodVariations[i].variationValues![j].level ?? '');
        }
      }
    } else {
      final Variation? matched = _getMatchedVariation();
      if(matched != null) set.add(matched.type ?? '');
    }
    return set;
  }

  /// Set of an order line's variation values (handles both representations).
  Set<String> _lineVariationSet(OrderDetailsModel line) {
    Set<String> set = {};
    for(final fv in line.foodVariation ?? []) {
      for(final v in fv.variationValues ?? []) {
        if(v.level != null) set.add(v.level!);
      }
    }
    for(final v in line.variation ?? []) {
      if(v.type != null) set.add(v.type!);
    }
    return set;
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final double basePrice = widget.item.price ?? 0;
    final double discountedBase = _getDiscountedBasePrice();

    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [

        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Container(height: 4, width: 40, decoration: BoxDecoration(color: t.divider, borderRadius: BorderRadius.circular(999))),
        ),

        Flexible(child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          physics: const BouncingScrollPhysics(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            /// Header: image + name + rating + price
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: CustomImageWidget(image: widget.item.imageFullUrl ?? '', height: 84, width: 84, fit: BoxFit.cover),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.item.name ?? '', style: robotoBold.copyWith(fontSize: 17, height: 1.25, color: t.text), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),

                Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 4, children: [
                  if((widget.item.avgRating ?? 0) > 0) Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.star_rounded, size: 16, color: t.brand),
                    const SizedBox(width: 3),
                    Text('${widget.item.avgRating!.toStringAsFixed(1)} (${widget.item.ratingCount ?? 0})', maxLines: 1, style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted)),
                  ]),
                  if(widget.item.veg != null) _vegBadge(context),
                ]),
                const SizedBox(height: 6),

                Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, children: [
                  if(basePrice > discountedBase)
                    Text(PriceConverterHelper.convertPrice(basePrice), maxLines: 1, style: robotoRegular.copyWith(fontSize: 13, color: t.textMuted, decoration: TextDecoration.lineThrough)),
                  Text(PriceConverterHelper.convertPrice(discountedBase), maxLines: 1, softWrap: false, style: robotoBold.copyWith(color: t.brandDark, fontSize: 17)),
                ]),
              ])),
            ]),

            /// Description
            if(widget.item.description != null && widget.item.description!.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text('description'.tr, style: robotoBold.copyWith(fontSize: 14.5, color: t.text)),
              const SizedBox(height: 4),
              Text(widget.item.description!, style: robotoRegular.copyWith(fontSize: 13.5, height: 1.4, color: t.textMuted)),
            ],

            /// Nutrition
            if(widget.item.nutrition != null && widget.item.nutrition!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('nutrition_details'.tr, style: robotoBold.copyWith(fontSize: 14.5, color: t.text)),
              const SizedBox(height: 4),
              Text(widget.item.nutrition!.join(', '), style: robotoRegular.copyWith(fontSize: 13.5, height: 1.4, color: t.textMuted)),
            ],

            /// Allergies
            if(widget.item.allergies != null && widget.item.allergies!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('allergic_ingredients'.tr, style: robotoBold.copyWith(fontSize: 14.5, color: t.text)),
              const SizedBox(height: 4),
              Text(widget.item.allergies!.join(', '), style: robotoRegular.copyWith(fontSize: 13.5, height: 1.4, color: t.textMuted)),
            ],

            /// Variations
            if(_isNewVariation) ..._buildFoodVariations(context)
            else ..._buildOldVariations(context),

            /// Add-ons
            if(_addOns.isNotEmpty) ..._buildAddOns(context),

          ]),
        )),

        /// Footer: total + quantity + add to cart
        Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          decoration: BoxDecoration(
            color: t.card,
            border: Border(top: BorderSide(color: t.divider)),
          ),
          child: SafeArea(top: false, child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('total'.tr, style: robotoBold.copyWith(fontSize: 16, color: t.text)),
              Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(PriceConverterHelper.convertPrice(_getTotalPrice()), maxLines: 1, style: robotoBold.copyWith(fontSize: 20, color: t.brandDark)))),
            ]),
            const SizedBox(height: 12),

            Row(children: [
              _quantityButton(context, Icons.remove_rounded, () {
                if(_quantity > 1) setState(() => _quantity--);
              }),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(_quantity.toString(), style: robotoBold.copyWith(fontSize: 17, color: t.text)),
              ),
              _quantityButton(context, Icons.add_rounded, () => setState(() => _quantity++), filled: true),
              const SizedBox(width: 14),
              Expanded(child: CustomButtonWidget(
                buttonText: _showUpdate ? 'update'.tr : 'add_to_cart'.tr, height: 50,
                onPressed: _showUpdate ? _onUpdate : _onAddToCart,
              )),
            ]),
          ])),
        ),
      ]),
    );
  }

  Widget _vegBadge(BuildContext context) {
    final bool isVeg = widget.item.veg == 1;
    final Color color = isVeg ? const Color(0xFF2E8B3E) : Theme.of(context).colorScheme.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), color: color.withValues(alpha: 0.1), border: Border.all(color: color.withValues(alpha: 0.5), width: 1)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.circle, size: 8, color: color),
        const SizedBox(width: 4),
        Text(isVeg ? 'veg'.tr : 'non_veg'.tr, style: robotoMedium.copyWith(fontSize: 11, color: color)),
      ]),
    );
  }

  /// ----- New (food) variation system -----

  List<Widget> _buildFoodVariations(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    List<Widget> widgets = [];
    for(int i = 0; i < _foodVariations.length; i++) {
      final FoodVariation foodVariation = _foodVariations[i];
      final bool isMulti = foodVariation.type == 'multi';
      final bool isRequired = _isRequired(foodVariation.required);
      final int min = int.tryParse(foodVariation.min ?? '') ?? 0;
      final int max = int.tryParse(foodVariation.max ?? '') ?? 0;
      final int selectedCount = _foodSelected[i].where((s) => s).length;
      final bool completed = isRequired && (isMulti ? (min > 0 ? min : 1) : 1) <= selectedCount;

      widgets.add(Container(
        padding: const EdgeInsets.all(14),
        margin: const EdgeInsets.only(top: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: completed ? t.tileBg : t.card,
          border: Border.all(width: 1, color: completed ? t.tileBorder : t.cardBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Flexible(child: Text(foodVariation.name ?? '', style: robotoBold.copyWith(fontSize: 15, color: t.text), maxLines: 1, overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 8),
            _statusBadge(context, isRequired: isRequired, completed: completed),
          ]),
          const SizedBox(height: 3),
          Text(
            isMulti ? '${'select_minimum'.tr} $min ${'and_up_to'.tr} $max ${'options'.tr}' : 'select_one'.tr,
            style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted),
          ),
          const SizedBox(height: 6),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: foodVariation.variationValues?.length ?? 0,
            itemBuilder: (context, j) {
              final VariationValue value = foodVariation.variationValues![j];
              return _selectableRow(
                context,
                selected: _foodSelected[i][j],
                isMulti: isMulti,
                title: value.level ?? '',
                price: double.tryParse(value.optionPrice ?? '0') ?? 0,
                onTap: () => _onFoodVariationTap(i, j, isMulti, max),
              );
            },
          ),
        ]),
      ));
    }
    return widgets;
  }

  Widget _statusBadge(BuildContext context, {required bool isRequired, required bool completed}) {
    final ProfileTokens t = ProfileTokens.of(context);
    final String text = isRequired ? (completed ? 'completed'.tr : 'required'.tr) : 'optional'.tr;
    final Color color = isRequired ? (completed ? t.brandDark : t.danger) : t.textMuted;
    final Color background = isRequired ? (completed ? t.tileBg : t.danger.withValues(alpha: 0.1)) : t.neutralTileBg;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), color: background),
      child: Text(text, style: robotoBold.copyWith(fontSize: 11, color: color)),
    );
  }

  /// ----- Old (choice-option) variation system -----

  List<Widget> _buildOldVariations(BuildContext context) {
    List<Widget> widgets = [];
    if(_choiceOptions.isNotEmpty) {
      print('DEBUG: Building choice options, count: ${_choiceOptions.length}');
      for(int i = 0; i < _choiceOptions.length; i++) {
        final ChoiceOptions choice = _choiceOptions[i];
        print('DEBUG: Choice $i: title=${choice.title}, options=${choice.options}');
        widgets.add(_oldVariationHeader(context, choice.title ?? ''));
        for(int j = 0; j < (choice.options?.length ?? 0); j++) {
          widgets.add(_selectableRow(
            context,
            selected: _selectedChoiceIndex[i] == j,
            isMulti: false,
            title: choice.options![j],
            price: null,
            onTap: () {
              print('DEBUG: Selected choice $i, index $j: ${choice.options![j]}');
              setState(() { _selectedChoiceIndex[i] = j; _updateMatch(); });
            },
          ));
        }
      }
    } else if(_variations.isNotEmpty) {
      widgets.add(_oldVariationHeader(context, 'variations'.tr));
      for(int i = 0; i < _variations.length; i++) {
        widgets.add(_selectableRow(
          context,
          selected: _selectedVariationIndex == i,
          isMulti: false,
          title: _variations[i].type ?? '',
          price: _variations[i].price,
          onTap: () => setState(() { _selectedVariationIndex = i; _updateMatch(); }),
        ));
      }
    }
    return widgets;
  }

  Widget _oldVariationHeader(BuildContext context, String title) {
    final ProfileTokens t = ProfileTokens.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 4),
      child: Row(children: [
        Flexible(child: Text(title, style: robotoBold.copyWith(fontSize: 15, color: t.text), maxLines: 1, overflow: TextOverflow.ellipsis)),
        const SizedBox(width: 8),
        _statusBadge(context, isRequired: true, completed: true),
        const Spacer(),
        Text('select_one'.tr, style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted)),
      ]),
    );
  }

  /// ----- Add-ons -----

  List<Widget> _buildAddOns(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    List<Widget> widgets = [Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 4),
      child: Row(children: [
        Text('addons'.tr, style: robotoBold.copyWith(fontSize: 15, color: t.text)),
        const SizedBox(width: 8),
        _statusBadge(context, isRequired: false, completed: false),
      ]),
    )];
    for(int i = 0; i < _addOns.length; i++) {
      final AddOns addOn = _addOns[i];
      widgets.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          InkWell(
            onTap: () => setState(() => _addOnSelected[i] = !_addOnSelected[i]),
            child: Icon(
              _addOnSelected[i] ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
              color: _addOnSelected[i] ? t.brand : t.chevron, size: 24,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(addOn.name ?? '', style: (_addOnSelected[i] ? robotoBold : robotoMedium).copyWith(fontSize: 14, color: t.text))),
          const SizedBox(width: 6),
          Text((addOn.price ?? 0) > 0 ? '+ ${PriceConverterHelper.convertPrice(addOn.price)}' : 'free'.tr, style: robotoMedium.copyWith(fontSize: 13, color: t.brandDark)),

          if(_addOnSelected[i]) Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              _quantityButton(context, Icons.remove_rounded, () {
                if(_addOnQty[i] > 1) setState(() => _addOnQty[i]--);
              }, small: true),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text(_addOnQty[i].toString(), style: robotoBold.copyWith(fontSize: 14, color: t.text))),
              _quantityButton(context, Icons.add_rounded, () => setState(() => _addOnQty[i]++), small: true, filled: true),
            ]),
          ),
        ]),
      ));
    }
    return widgets;
  }

  Widget _selectableRow(BuildContext context, {required bool selected, required bool isMulti, required String title, double? price, required VoidCallback onTap}) {
    final ProfileTokens t = ProfileTokens.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [
          Icon(
            isMulti
                ? (selected ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded)
                : (selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded),
            color: selected ? t.brand : t.chevron, size: 24,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: (selected ? robotoBold : robotoMedium).copyWith(fontSize: 14, color: t.text))),
          if(price != null && price > 0) Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Text('+ ${PriceConverterHelper.convertPrice(price)}', style: robotoMedium.copyWith(fontSize: 13, color: t.brandDark)),
          ),
        ]),
      ),
    );
  }

  Widget _quantityButton(BuildContext context, IconData icon, VoidCallback onTap, {bool filled = false, bool small = false}) {
    final ProfileTokens t = ProfileTokens.of(context);
    final double size = small ? 26 : 34;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        height: size, width: size, alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: filled ? t.brand : t.neutralTileBg,
          border: Border.all(color: filled ? t.brand : t.neutralTileBorder),
        ),
        child: Icon(icon, size: small ? 17 : 20, color: filled ? Colors.white : t.neutralIcon),
      ),
    );
  }

  void _onFoodVariationTap(int i, int j, bool isMulti, int max) {
    setState(() {
      if(isMulti) {
        if(!_foodSelected[i][j]) {
          final int selectedCount = _foodSelected[i].where((s) => s).length;
          if(max > 0 && selectedCount >= max) return;
        }
        _foodSelected[i][j] = !_foodSelected[i][j];
      } else {
        /// single select: tapping the already-selected option unselects it
        final bool wasSelected = _foodSelected[i][j];
        for(int k = 0; k < _foodSelected[i].length; k++) {
          _foodSelected[i][k] = false;
        }
        if(!wasSelected) _foodSelected[i][j] = true;
      }
      _updateMatch();
    });
  }

  bool _isRequired(String? required) {
    return required == 'on' || required == '1' || required == 'true' || required == 'yes';
  }

  double _getDiscountedBasePrice() {
    final double price = widget.item.price ?? 0;
    final double? discount = (widget.item.storeDiscount == 0 || widget.item.storeDiscount == null) ? widget.item.discount : widget.item.storeDiscount;
    final String? discountType = (widget.item.storeDiscount == 0 || widget.item.storeDiscount == null) ? widget.item.discountType : 'percent';
    return PriceConverterHelper.convertWithDiscount(price, discount, discountType) ?? price;
  }

  double _getUnitPrice() {
    final double discounted = _getDiscountedBasePrice();
    if(_isNewVariation) {
      double variationSum = 0;
      for(int i = 0; i < _foodVariations.length; i++) {
        for(int j = 0; j < (_foodVariations[i].variationValues?.length ?? 0); j++) {
          if(_foodSelected[i][j]) {
            variationSum += double.tryParse(_foodVariations[i].variationValues![j].optionPrice ?? '0') ?? 0;
          }
        }
      }
      return discounted + variationSum;
    } else {
      final Variation? matched = _getMatchedVariation();
      return matched?.price ?? discounted;
    }
  }

  double _getAddOnTotal() {
    double sum = 0;
    for(int i = 0; i < _addOns.length; i++) {
      if(_addOnSelected[i]) sum += (_addOns[i].price ?? 0) * _addOnQty[i];
    }
    return sum;
  }

  double _getTotalPrice() => (_getUnitPrice() + _getAddOnTotal()) * _quantity;

  Variation? _getMatchedVariation() {
    if(_variations.isEmpty) return null;
    if(_choiceOptions.isNotEmpty) {
      List<String> selected = [];
      for(int i = 0; i < _choiceOptions.length; i++) {
        final options = _choiceOptions[i].options ?? [];
        if(_selectedChoiceIndex[i] < options.length) {
          String option = options[_selectedChoiceIndex[i]].trim().replaceAll(' ', '');
          selected.add(option);
        }
      }
      final String type = selected.join('-');
      for(final variation in _variations) {
        if(variation.type == type) return variation;
      }
      return null;
    } else {
      if(_selectedVariationIndex < _variations.length) return _variations[_selectedVariationIndex];
      return null;
    }
  }

  /// Validates the selected variations the same way stackfood does (required /
  /// min / max). Returns false and shows a snackbar when invalid.
  bool _validate() {
    if(_isNewVariation) {
      for(int i = 0; i < _foodVariations.length; i++) {
        final FoodVariation fv = _foodVariations[i];
        final bool isMulti = fv.type == 'multi';
        final bool isRequired = _isRequired(fv.required);
        final int min = int.tryParse(fv.min ?? '') ?? 0;
        final int max = int.tryParse(fv.max ?? '') ?? 0;
        final int selectedCount = _foodSelected[i].where((s) => s).length;

        if(!isMulti && isRequired && selectedCount == 0) {
          showCustomSnackBar('${'choose_a_variation_from'.tr} ${fv.name}');
          return false;
        } else if(isMulti && (isRequired || selectedCount > 0) && selectedCount < min) {
          showCustomSnackBar('${'you_need_to_select_minimum'.tr} $min ${'to_maximum'.tr} $max ${'options_from'.tr} ${fv.name} ${'variation'.tr}');
          return false;
        }
      }
    } else if(_variations.isNotEmpty && _getMatchedVariation() == null) {
      showCustomSnackBar('please_select_required_variations'.tr);
      return false;
    }
    return true;
  }

  /// Builds the order item from the current selections. [id] / [itemId] are kept
  /// when editing an existing item so the backend updates that line.
  OrderDetailsModel _buildSelectedItem({int? id, int? itemId}) {
    List<Variation>? variationList;
    List<FoodVariation>? foodVariationList;

    if(_isNewVariation) {
      foodVariationList = [];
      for(int i = 0; i < _foodVariations.length; i++) {
        List<VariationValue> selectedValues = [];
        for(int j = 0; j < (_foodVariations[i].variationValues?.length ?? 0); j++) {
          if(_foodSelected[i][j]) selectedValues.add(_foodVariations[i].variationValues![j]);
        }
        if(selectedValues.isNotEmpty) {
          foodVariationList.add(FoodVariation(
            name: _foodVariations[i].name, type: _foodVariations[i].type, min: _foodVariations[i].min,
            max: _foodVariations[i].max, required: _foodVariations[i].required, variationValues: selectedValues,
          ));
        }
      }
    } else {
      final Variation? matched = _getMatchedVariation();
      if(matched != null) {
        variationList = [Variation(type: matched.type, price: matched.price, stock: matched.stock)];
      }
    }

    List<AddOn> selectedAddOns = [];
    for(int i = 0; i < _addOns.length; i++) {
      if(_addOnSelected[i]) {
        selectedAddOns.add(AddOn(id: _addOns[i].id, name: _addOns[i].name, price: _addOns[i].price, quantity: _addOnQty[i]));
      }
    }

    return OrderDetailsModel(
      id: id,
      itemId: itemId ?? widget.item.id,
      price: _getUnitPrice(),
      quantity: _quantity,
      itemDetails: widget.item,
      variation: variationList,
      foodVariation: foodVariationList,
      addOns: selectedAddOns,
      totalAddOnPrice: _getAddOnTotal(),
      isEditable: true,
    );
  }

  void _onAddToCart() {
    if(!_validate()) return;
    Get.find<OrderEditController>().addItemToEditOrder(_buildSelectedItem());
    Get.back();
    Get.back();
    showCustomSnackBar('item_added_to_cart'.tr, isError: false);
  }

  void _onUpdate() {
    if(!_validate()) return;
    final OrderEditController controller = Get.find<OrderEditController>();

    if(_isEditMode) {
      /// editing an existing line opened from the edit-order screen
      controller.updateEditItem(
        widget.editIndex!,
        _buildSelectedItem(id: widget.orderDetails!.id, itemId: widget.orderDetails!.itemId),
      );
      Get.back();
    } else {
      /// the selection matched a line already in the order — update its quantity
      /// instead of adding a duplicate line
      final OrderDetailsModel matched = (controller.editOrderItemList ?? [])[_matchedIndex];
      controller.updateEditItem(_matchedIndex, _buildSelectedItem(id: matched.id, itemId: matched.itemId));
      Get.back();
      Get.back();
    }
    showCustomSnackBar('item_updated'.tr, isError: false);
  }
}
