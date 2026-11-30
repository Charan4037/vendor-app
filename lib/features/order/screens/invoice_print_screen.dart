import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_esc_pos_utils/flutter_esc_pos_utils.dart';
import 'package:get/get.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:screenshot/screenshot.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/widgets/invoice_dialog_widget.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_details_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:image/image.dart' as img;

class InVoicePrintScreen extends StatefulWidget {
  final OrderModel? order;
  final List<OrderDetailsModel>? orderDetails;
  final bool? isPrescriptionOrder;
  final double dmTips;
  const InVoicePrintScreen({super.key, required this.order, required this.orderDetails, this.isPrescriptionOrder = false, required this.dmTips});

  @override
  State<InVoicePrintScreen> createState() => _InVoicePrintScreenState();
}

class _InVoicePrintScreenState extends State<InVoicePrintScreen> {
  bool connected = false;
  List<BluetoothInfo>? availableBluetoothDevices;
  bool _isLoading = false;
  final List<int> _paperSizeList = [80, 58];
  int _selectedSize = 80;
  ScreenshotController screenshotController = ScreenshotController();
  String? _warningMessage;

  Future<void> getBluetooth() async {
    setState(() {
      _isLoading = true;
    });

    final List<BluetoothInfo> bluetoothDevices = await PrintBluetoothThermal.pairedBluetooths;
    if (kDebugMode) {
      print("Bluetooth list: $bluetoothDevices");
    }
    connected = await PrintBluetoothThermal.connectionStatus;

    if(!connected) {
      _warningMessage = null;
      Get.find<OrderController>().setBluetoothMacAddress('');
    } else {
      _warningMessage = 'please_enable_your_location_and_bluetooth_in_your_system'.tr;
    }

    setState(() {
      availableBluetoothDevices = bluetoothDevices;
      _isLoading = false;
    });

  }

  Future<void> setConnect(String mac) async {
    final bool result = await PrintBluetoothThermal.connect(macPrinterAddress: mac);

    if (result) {
      setState(() {
        connected = true;
      });
    }
  }

  @override
  void initState() {
    super.initState();

    getBluetooth();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future _printReceipt(Uint8List screenshot) async {
    bool connectionStatus = await PrintBluetoothThermal.connectionStatus;
    if (connectionStatus) {
      List<int> ticket = await testTicket(screenshot);
      final result = await PrintBluetoothThermal.writeBytes(ticket);
      if (kDebugMode) {
        print("print result: $result");
      }
    } else {
      showCustomSnackBar('no_thermal_printer_connected'.tr);
    }
  }

  Future<List<int>> testTicket(Uint8List screenshot) async {
    List<int> bytes = [];
    final img.Image? image = img.decodeImage(screenshot);
    img.Image resized = img.copyResize(image!, width: _selectedSize == 80 ? 500 : 365);
    final profile = await CapabilityProfile.load();
    final generator = Generator(_selectedSize == 80 ? PaperSize.mm80 : PaperSize.mm58, profile);

    // Using `ESC *`
    bytes += generator.image(resized);

    bytes += generator.feed(2);
    // bytes += generator.cut();
    return bytes;
  }

  /// 58 mm / 80 mm paper: two small pills, the chosen one in green.
  Widget _paperSizePicker(ProfileTokens t) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(999), border: Border.all(color: t.neutralTileBorder)),
      child: Row(mainAxisSize: MainAxisSize.min, children: _paperSizeList.map((int size) {
        final bool selected = size == _selectedSize;
        return InkWell(
          onTap: () => setState(() => _selectedSize = size),
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: selected ? t.brand : Colors.transparent, borderRadius: BorderRadius.circular(999)),
            child: Text('${size}mm', style: robotoBold.copyWith(fontSize: 12.5, color: selected ? Colors.white : t.textSecondary)),
          ),
        );
      }).toList()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Column(
      children: [

        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: Row(children: [
            Expanded(child: Text('paired_bluetooth'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, color: t.text))),
            const SizedBox(width: 6),
            InkWell(
              onTap: _isLoading ? null : () => getBluetooth(),
              customBorder: const CircleBorder(),
              child: Container(
                height: 34, width: 34,
                decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder)),
                child: _isLoading ? Padding(
                  padding: const EdgeInsets.all(8),
                  child: CircularProgressIndicator(strokeWidth: 2.4, color: t.brand),
                ) : Icon(Icons.refresh_rounded, color: t.brandDark, size: 19),
              ),
            ),
            const SizedBox(width: 10),
            _paperSizePicker(t),
          ]),
        ),

        Expanded(
          child: SingleChildScrollView(
            child: Column(children: [
              availableBluetoothDevices != null && (availableBluetoothDevices?.length ?? 0) > 0 ? ListView.builder(
                itemCount: availableBluetoothDevices?.length,
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  return GetBuilder<OrderController>(
                      builder: (orderController) {
                        bool isConnected = connected &&  availableBluetoothDevices![index].macAdress == orderController.getBluetoothMacAddress();
                        final bool isChosen = availableBluetoothDevices?[index].macAdress == orderController.getBluetoothMacAddress();
                        final BorderRadius radius = BorderRadius.circular(16);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: isChosen ? t.tileBg : t.card, borderRadius: radius,
                            border: Border.all(color: isChosen ? t.brand : t.cardBorder, width: isChosen ? 1.4 : 1),
                          ),
                          child: Material(
                            type: MaterialType.transparency,
                            child: InkWell(
                              borderRadius: radius,
                              onTap: () {
                                if(availableBluetoothDevices?[index].macAdress.isNotEmpty ?? false) {
                                  if(!connected) {
                                    orderController.setBluetoothMacAddress(availableBluetoothDevices?[index].macAdress);
                                  }
                                  setConnect(availableBluetoothDevices?[index].macAdress ?? '');
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                child: Row(children: [
                                  Container(
                                    height: 36, width: 36,
                                    decoration: BoxDecoration(
                                      color: isChosen ? t.card : t.neutralTileBg, borderRadius: BorderRadius.circular(11),
                                      border: Border.all(color: isChosen ? t.tileBorder : t.neutralTileBorder),
                                    ),
                                    child: Icon(Icons.print_rounded, size: 19, color: isChosen ? t.brandDark : t.neutralIcon),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(availableBluetoothDevices?[index].name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14, color: t.text)),
                                    const SizedBox(height: 2),
                                    Text(
                                      isConnected ? 'connected'.tr : "click_to_connect".tr, maxLines: 1, overflow: TextOverflow.ellipsis,
                                      style: robotoMedium.copyWith(color: isConnected || isChosen ? t.brandDark : t.textMuted, fontSize: 12.5),
                                    ),
                                  ])),
                                  if(isChosen) ...[
                                    const SizedBox(width: 8),
                                    Icon(Icons.check_circle_rounded, color: t.brand, size: 22),
                                  ],
                                ]),
                              ),
                            ),
                          ),
                        );
                      }
                  );
                }) : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _warningMessage?? '',
                  style: robotoRegular.copyWith(color: t.danger),
                ),
              ),

              InvoiceDialogWidget(
                order: widget.order, orderDetails: widget.orderDetails, isPrescriptionOrder: widget.isPrescriptionOrder,
                paper80MM: _selectedSize == 80, dmTips: widget.dmTips,
                screenshotController: screenshotController,
              ),
            ]),
          ),
        ),

        Container(
          decoration: BoxDecoration(border: Border(top: BorderSide(color: t.divider))),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: CustomButtonWidget(
            buttonText: 'print_invoice'.tr,
            onPressed: () {
              screenshotController.capture(delay: const Duration(milliseconds: 10)).then((Uint8List? capturedImage) {
                //Capture Done
                if (kDebugMode) {
                  print('Captured Image:  $capturedImage');
                }
                _printReceipt(capturedImage!);

              }).catchError((onError) {
                if (kDebugMode) {
                  print(onError);
                }
              });
            },
          ),
        ),

      ],
    );
  }
}
