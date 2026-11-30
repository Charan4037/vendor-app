import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_text_field_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/util/styles.dart';

class UpdateStockBottomSheet extends StatefulWidget {
  final Item item;
  final Function(bool success) onSuccess;
  const UpdateStockBottomSheet({super.key, required this.item, required this.onSuccess});

  @override
  State<UpdateStockBottomSheet> createState() => _UpdateStockBottomSheetState();
}

class _UpdateStockBottomSheetState extends State<UpdateStockBottomSheet> {

  TextEditingController mainStockController = TextEditingController();
  late List<TextEditingController> variationStockControllers;
  late List<TextEditingController> priceControllers;

  int totalStock = 0;

  @override
  void initState() {
    super.initState();
    totalStock = widget.item.stock ?? 0;

    mainStockController.text = totalStock.toString();
    variationStockControllers = widget.item.variations!.map((variation) => TextEditingController(
      text: variation.stock.toString(),
    )).toList();
    priceControllers = widget.item.variations!.map((variation) => TextEditingController(
      text: variation.price.toString(),
    )).toList();
  }

  void _setTotalStock() {
    totalStock = 0;
    for (TextEditingController stockController in variationStockControllers) {
      totalStock = stockController.text.trim().isNotEmpty ? totalStock + int.parse(stockController.text.trim()) : totalStock;
    }
    mainStockController.text = totalStock.toString();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return AnimatedPadding(
      duration: const Duration(milliseconds: 150),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        width: context.width,
        constraints: BoxConstraints(maxHeight: context.height * 0.8, minHeight: 0.3),
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          const SizedBox(height: 10),
          Container(
            height: 4, width: 40,
            decoration: BoxDecoration(color: t.cardBorder, borderRadius: BorderRadius.circular(4)),
          ),
          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              Text(widget.item.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: t.text)),
              const SizedBox(height: 16),

              Text('total_quantity'.tr, style: robotoBold.copyWith(fontSize: 15, color: t.textSecondary)),
              const SizedBox(height: 10),

              CustomTextFieldWidget(
                hintText: 'enter_stock'.tr,
                controller: mainStockController,
                inputType: TextInputType.number,
                isNumber: true,
                isEnabled: variationStockControllers.isEmpty,
              ),
            ]),
          ),
          SizedBox(height: variationStockControllers.isNotEmpty ? 14 : 20),

          variationStockControllers.isNotEmpty ? Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Container(
                width: context.width,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: t.page,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: t.cardBorder),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  Text('variation'.tr, style: robotoBold.copyWith(fontSize: 15, color: t.textSecondary)),
                  const SizedBox(height: 12),

                  ListView.builder(
                    itemCount: variationStockControllers.length,
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: EdgeInsets.only(bottom: index == variationStockControllers.length - 1 ? 0 : 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.cardBorder)),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                          Text(widget.item.variations![index].type!, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14.5, color: t.text)),
                          const SizedBox(height: 10),

                          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('price'.tr, style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted)),
                                const SizedBox(height: 6),
                                CustomTextFieldWidget(
                                  hintText: 'enter_price'.tr,
                                  controller: priceControllers[index],
                                  inputType: TextInputType.number,
                                  isAmount: true,
                                ),
                              ]),
                            ),
                            const SizedBox(width: 10),

                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('stock'.tr, style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted)),
                                const SizedBox(height: 6),
                                CustomTextFieldWidget(
                                  hintText: 'enter_stock'.tr,
                                  controller: variationStockControllers[index],
                                  inputType: TextInputType.number,
                                  isNumber: true,
                                  onChanged: (String text) => _setTotalStock(),
                                ),
                              ]),
                            ),

                          ]),

                        ]),
                      );
                    },
                  ),

                ]),
              ),
            ),
          ) : const SizedBox(),

          Container(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + MediaQuery.of(context).padding.bottom),
            decoration: BoxDecoration(
              color: t.card,
              border: Border(top: BorderSide(color: t.cardBorder)),
            ),
            child: Row(children: [

              Expanded(
                child: CustomButtonWidget(
                  buttonText: 'cancel'.tr,
                  color: t.neutralTileBg,
                  textColor: t.text,
                  isBorder: true,
                  borderColor: t.neutralTileBorder,
                  fontSize: 15,
                  onPressed: () {
                    Get.back();
                  },
                ),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: GetBuilder<StoreController>(
                  builder: (storeController) {
                    return !storeController.isLoading ? CustomButtonWidget(
                      buttonText: 'update'.tr,
                      fontSize: 15,
                      onPressed: () {
                        if(mainStockController.text == '0' || variationStockControllers.any((element) => element.text == '0')){
                          showCustomSnackBar('stock_cannot_be_zero'.tr);
                        }else{
                          _updateStock(storeController);
                        }
                      },
                    ) : Center(child: CircularProgressIndicator(color: t.brand));
                  }
                ),
              ),
            ]),
          ),

        ]),
      ),
    );
  }

  void _updateStock(StoreController storeController) {
    Map<String, String> data = {};
    data.addAll({"_method": 'put'});
    data.addAll({"product_id": widget.item.id.toString()});
    data.addAll({"current_stock": mainStockController.text.trim()});
    for (var variation in widget.item.variations!) {
      data.addAll({"price_${widget.item.variations!.indexOf(variation)}_${variation.type}": priceControllers[widget.item.variations!.indexOf(variation)].text.trim()});
    }
    List<String> types = [];
    for (var variation in widget.item.variations!) {
      types.add(variation.type!);
    }
    data.addAll({"type": jsonEncode(types)});
    for (var variation in widget.item.variations!) {
      data.addAll({"stock_${widget.item.variations!.indexOf(variation)}_${variation.type}": variationStockControllers[widget.item.variations!.indexOf(variation)].text.trim()});
    }

    storeController.stockUpdate(data, widget.item.id!).then((isSuccess) {
      widget.onSuccess(isSuccess);
    });
  }

}
