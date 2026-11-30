import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_drop_down_button.dart.dart';
import 'package:sixam_mart_store/features/address/controllers/address_controller.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';

class PickupZoneWidget extends StatelessWidget {
  const PickupZoneWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<AddressController>(builder: (addressController) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CustomDropdownButton(
          dropdownMenuItems: addressController.zoneList?.map((e) {
            bool isInPickupZoneList = addressController.pickupZoneList.contains(e.name);
            return DropdownMenuItem<String>(
              value: e.name,
              child: Row(
                children: [
                  Text(e.name!, style: robotoRegular),
                  const Spacer(),
                  if (isInPickupZoneList)
                    Icon(Icons.check_rounded, color: t.brand),
                ],
              ),
            );
          }).toList(),
          showTitle: false,
          hintText:  'select_pick_zone'.tr,
          onChanged: (String? value) {
            final selectedZone = addressController.zoneList?.firstWhere((zone) => zone.name == value);
            if (selectedZone != null) {
              addressController.setSelectedPickupZone(selectedZone.name, selectedZone.id);
            }
          },
          selectedValue: addressController.selectedPickupZone,
        ),
        SizedBox(height: addressController.pickupZoneList.isNotEmpty ? Dimensions.paddingSizeSmall : 0),

        Wrap(
          runSpacing: 8,
          children: List.generate(addressController.pickupZoneList.length, (index) {
            final zoneName = addressController.pickupZoneList[index];
            final zoneId = addressController.pickupZoneIdList[index];
            return Padding(
              padding: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
              child: Stack(clipBehavior: Clip.none, children: [
                FilterChip(
                  label: Text(zoneName, style: robotoMedium.copyWith(color: t.brandDark)),
                  selected: false,
                  backgroundColor: t.tileBg,
                  side: BorderSide(color: t.tileBorder),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  onSelected: (bool value) {},
                ),

                Positioned(
                  right: -5,
                  top: 0,
                  child: InkWell(
                    onTap: () {
                      addressController.removePickupZone(zoneName, zoneId);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        color: t.card,
                        shape: BoxShape.circle,
                        border: Border.all(color: t.danger, width: 1),
                      ),
                      child: Icon(Icons.close, size: 15, color: t.danger),
                    ),
                  ),
                ),
              ]),
            );
          }),
        ),
      ]);
    });
  }
}