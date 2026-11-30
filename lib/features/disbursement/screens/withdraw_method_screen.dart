import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/disbursement/controllers/disbursement_controller.dart';
import 'package:sixam_mart_store/features/disbursement/domain/models/disbursement_method_model.dart';
import 'package:sixam_mart_store/features/disbursement/helper/disbursement_helper.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/payment/controllers/payment_controller.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/helper/string_extensions.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/features/disbursement/widgets/confirm_dialog_widget.dart';

class WithdrawMethodScreen extends StatefulWidget {
  final bool isFromDashboard;
  const WithdrawMethodScreen({super.key, required this.isFromDashboard});

  @override
  State<WithdrawMethodScreen> createState() => _WithdrawMethodScreenState();
}

class _WithdrawMethodScreenState extends State<WithdrawMethodScreen> {

  DisbursementHelper disbursementHelper = DisbursementHelper();

  @override
  void initState() {
    super.initState();
    initCall();
  }

  void initCall() async{

    Get.find<PaymentController>().getWithdrawMethodList();
    disbursementHelper.enableDisbursementWarningMessage(false, canShowDialog: !widget.isFromDashboard);
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: 'withdraw_methods'.tr),

      floatingActionButton: FloatingActionButton(
        heroTag: 'withdraw_method_fab',
        onPressed: () => Get.toNamed(RouteHelper.getAddWithdrawMethodRoute()),
        backgroundColor: t.brand,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),

      body: GetBuilder<DisbursementController>(
        builder: (disbursementController) {
          return disbursementController.disbursementMethodBody != null ? disbursementController.disbursementMethodBody!.methods!.isNotEmpty ? ListView.builder(
            itemCount: disbursementController.disbursementMethodBody!.methods!.length,
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemBuilder: (context, index) {
              Methods method = disbursementController.disbursementMethodBody!.methods![index];
              return Container(
                width: context.width,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: t.card,
                  border: Border.all(color: t.cardBorder),
                  boxShadow: t.cardShadow,
                ),
                child: Column(children: [

                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [

                      Container(
                        height: 38, width: 38,
                        decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.tileBorder)),
                        child: Icon(Icons.account_balance_wallet_rounded, size: 20, color: t.brandDark),
                      ),
                      const SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          '${'payment_method'.tr} : ${method.methodName}' ,
                          maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: robotoBold.copyWith(fontSize: 15.5, height: 1.25, color: t.text),
                        ),
                      ),
                      const SizedBox(width: 8),

                      method.isDefault == true ?  Container(
                        decoration: BoxDecoration(
                          color: t.tileBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: t.tileBorder),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: Text('default_method'.tr, style: robotoBold.copyWith(fontSize: 12, color: t.brandDark),),
                      ) : InkWell(
                        onTap: () {
                          disbursementController.makeDefaultMethod({'id': '${method.id}', 'is_default': '1'}, index);
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          decoration: BoxDecoration(
                            color: t.brand,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: !(disbursementController.isLoading && (index == disbursementController.index))
                              ? Text(
                            'make_default'.tr, style: robotoBold.copyWith(fontSize: 12, color: Colors.white),
                          ) : const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                        ),
                      ),

                    ]),
                  ),

                  Divider(height: 1, thickness: 1, color: t.divider),

                  Padding(
                    padding: const EdgeInsets.only(left: 14, right: 14, top: 14),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Expanded(
                        child: ListView.builder(
                          itemCount: method.methodFields!.length,
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(children: [
                                Expanded(
                                  child: Text(method.methodFields![index].userInput!.replaceAll('_', ' ').toTitleCase(),
                                    style: robotoRegular.copyWith(color: t.textMuted)),
                                ),
                                Text(' :  ', style: robotoRegular.copyWith(color: t.textMuted)),

                                Expanded(
                                  child: Text('${method.methodFields![index].userData}',
                                  style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.text),
                                    maxLines: 1, overflow: TextOverflow.ellipsis,),
                                ),

                              ]),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),

                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () {
                            Get.dialog(ConfirmDialogWidget(id: method.id!));
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 38, width: 38,
                            decoration: BoxDecoration(color: t.danger.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: t.dangerBorder)),
                            child: Icon(Icons.delete_outline_rounded, color: t.danger, size: 20),
                          ),
                        ),
                      )
                    ]),
                  ),

                ]),

              );
            },
          ) : Center(child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                height: 84, width: 84,
                decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
                child: Icon(Icons.account_balance_wallet_outlined, size: 38, color: t.brandDark),
              ),
              const SizedBox(height: 18),
              Text('no_method_found'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 17, color: t.text)),
            ]),
          )) : const Center(child: CircularProgressIndicator());
        }
      ),
    );
  }
}
