import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../menu/widgets/profile_tokens.dart';
import '../../../util/styles.dart';
import '../controllers/store_controller.dart';

void showFilterPopup({
  required BuildContext context,
  required Offset offset,
  required String? selectedType,
  required Function(String value) onSelected,
}) {
  final storeController = Get.find<StoreController>();
  final ProfileTokens t = ProfileTokens.of(context);

  showMenu(
    context: context,
    position: RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx + 1, offset.dy + 1),
    color: t.card,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: t.cardBorder)),
    elevation: 8,
    items: storeController.itemTypeList.map((type) {
      final bool isSelected = type == selectedType;
      return PopupMenuItem<String>(
        value: type,
        onTap: () => onSelected(type),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(type == 'all'
              ? 'all_foods'.tr
              : type == 'veg'
              ? 'veg_foods'.tr
              : type == 'non_veg' ?'non_veg_foods'.tr : 'campaign_foods'.tr,
              style: (isSelected ? robotoBold : robotoMedium).copyWith(fontSize: 14, color: isSelected ? t.brand : t.text)),
        ),
      );
    }).toList(),
  );
}