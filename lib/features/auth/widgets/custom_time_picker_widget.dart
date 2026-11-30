import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/address/controllers/address_controller.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/features/auth/widgets/min_max_time_picker_widget.dart';

class CustomTimePickerWidget extends StatelessWidget {
  const CustomTimePickerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    List<String> time = [];
    for(int i = 1; i <= 60 ; i++){
      time.add(i.toString());
    }
    List<String> unit = ['minute'.tr, 'hours'.tr, 'days'.tr];

    AddressController addressController = Get.find<AddressController>();

    bool isRental = addressController.moduleList != null && addressController.selectedModuleIndex != -1 &&
        addressController.moduleList![addressController.selectedModuleIndex!].moduleType == 'rental';

    bool isService = addressController.moduleList != null && addressController.selectedModuleIndex != -1 &&
        addressController.moduleList![addressController.selectedModuleIndex!].moduleType == 'service';

    final AppDialogColors c = AppDialogColors.of(context);
    Widget columnLabel(String text) => Expanded(child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, maxLines: 1, textAlign: TextAlign.center, style: robotoMedium.copyWith(fontSize: 13.5, color: c.muted)),
    ));

    return AppDialogShell(
      child: SingleChildScrollView(
        child: GetBuilder<AuthController>(builder: (authController) {

          return Column(mainAxisSize: MainAxisSize.min, children: [

            Text(
              isService ? 'estimated_service_time'.tr : (isRental ? 'estimated_pickup_time_time'.tr : 'estimated_delivery_time'.tr),
              textAlign: TextAlign.center,
              style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: c.text),
            ),
            const SizedBox(height: 8),

            Text(
              (isService ? 'this_service_will_be_shown_in_the_user_app_website' : 'this_item_will_be_shown_in_the_user_app_website').tr,
              style: robotoRegular.copyWith(fontSize: 14, height: 1.4, color: c.muted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            Row(children: [
              columnLabel('minimum'.tr),
              const SizedBox(width: 14),
              columnLabel('maximum'.tr),
              const SizedBox(width: 10),
              columnLabel('unit'.tr),
            ]),
            const SizedBox(height: 8),

            Row(children: [

              Expanded(child: MinMaxTimePickerWidget(
                times: time, onChanged: (int index)=> authController.minTimeChange(time[index]),
                initialPosition: 10,
              )),

              SizedBox(width: 14, child: Center(child: Text(':', style: robotoBold.copyWith(color: c.text)))),

              Expanded(child: MinMaxTimePickerWidget(
                times: time, onChanged: (int index)=> authController.maxTimeChange(time[index]),
                initialPosition: 10,
              )),
              const SizedBox(width: 10),

              Expanded(child: MinMaxTimePickerWidget(
                times: unit, onChanged: (int index) => authController.timeUnitChange(unit[index]),
                initialPosition: 1,
              )),

            ]),

            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.line)),
                child: Text(
                  '${authController.storeMinTime} - ${authController.storeMaxTime} ${authController.storeTimeUnit}',
                  textAlign: TextAlign.center,
                  style: robotoBold.copyWith(fontSize: 18, color: c.green),
                ),
              ),
            ),

            CustomButtonWidget(
              buttonText: 'save'.tr,
              onPressed: (){
                int? min;
                int? max;
                try{
                  min = int.parse(authController.storeMinTime);
                  max = int.parse(authController.storeMaxTime);
                }catch(e){
                  log(e.toString());
                }

                if(min == null){
                  showCustomSnackBar((isService ? 'minimum_service_time_can_not_be_empty' : (isRental ? 'minimum_pickup_time_can_not_be_empty' : 'minimum_delivery_time_can_not_be_empty')).tr);
                }else if(max == null){
                  showCustomSnackBar((isService ? 'maximum_service_time_can_not_be_empty' : (isRental ? 'maximum_pickup_time_can_not_be_empty' : 'maximum_delivery_time_can_not_be_empty')).tr);
                }else if(authController.storeTimeUnit.isEmpty){
                  showCustomSnackBar('time_unit_can_not_be_empty'.tr);
                }else if(min < max){
                  Get.back();
                }else{
                  showCustomSnackBar((isService ? 'maximum_service_time_can_not_be_smaller_then_minimum_service_time' : (isRental ? 'maximum_pickup_time_can_not_be_smaller_then_minimum_pickup_time' : 'maximum_delivery_time_can_not_be_smaller_then_minimum_delivery_time')).tr);
                }
              },
            ),

          ]);
        }),
      ),
    );
  }
}
