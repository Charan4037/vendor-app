import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/disbursement/controllers/disbursement_controller.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/disbursement/domain/models/disbursement_report_model.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/features/disbursement/widgets/disbursement_status_card_widget.dart';
import 'package:sixam_mart_store/features/disbursement/widgets/payment_information_dialog_widget.dart';

class DisbursementScreen extends StatefulWidget {
  const DisbursementScreen({super.key});

  @override
  State<DisbursementScreen> createState() => _DisbursementScreenState();
}

class _DisbursementScreenState extends State<DisbursementScreen> {
  final JustTheController pendingToolTip = JustTheController();
  final JustTheController completedToolTip = JustTheController();
  final JustTheController cancelToolTip = JustTheController();

  @override
  void initState() {
    super.initState();

    Get.find<DisbursementController>().getDisbursementReport(1);
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(
        title: 'disbursement'.tr,
        isBackButtonExist: true,
        menuWidget: Container(
          height: 35, width: 35,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: t.brand,
            ),
          child: GetBuilder<ProfileController>(builder: (profileController) {
            return Container(
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(width: 2, color: Theme.of(context).cardColor)),
              margin: const EdgeInsets.all(1),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(200),
                child: CustomImageWidget(
                  image: (profileController.profileModel != null && Get.find<AuthController>().isLoggedIn()) ? profileController.profileModel!.imageFullUrl ?? '' : '',
                  width: 35, height: 35, fit: BoxFit.cover,
                ),
              ),
            );
          }),
        ),
      ),

      body: GetBuilder<DisbursementController>(builder: (disbursementController) {
        return disbursementController.disbursementReportModel != null ? SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            const SizedBox(height: 16),
            SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  DisbursementStatusCardWidget(
                    amount: disbursementController.disbursementReportModel!.pending!,
                    text: 'pending_disbursements'.tr,
                    isPending: true,
                    pendingToolTip: pendingToolTip,
                  ),
                  DisbursementStatusCardWidget(
                    amount: disbursementController.disbursementReportModel!.completed!,
                    text: 'completed_disbursements'.tr,
                    isCompleted: true,
                    completeToolTip: completedToolTip,
                  ),
                  DisbursementStatusCardWidget(
                    amount: disbursementController.disbursementReportModel!.canceled!,
                    text: 'canceled_transactions'.tr,
                    isCanceled: true,
                    canceledToolTip: cancelToolTip,
                  ),
                ])),
              ),
            const SizedBox(height: 22),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "disbursement_history".tr,
                style: robotoBold.copyWith(fontSize: 18, color: t.text),
              ),
            ),
            const SizedBox(height: 12),

            (disbursementController.disbursementReportModel!.disbursements != null && disbursementController.disbursementReportModel!.disbursements!.isNotEmpty) ? Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              decoration: BoxDecoration(
                color: t.card, borderRadius: BorderRadius.circular(18),
                border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
              ),
              clipBehavior: Clip.antiAlias,
              child: ListView.separated(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: disbursementController.disbursementReportModel!.disbursements!.length,
                separatorBuilder: (_, _) => Divider(height: 1, thickness: 1, color: t.divider),
                itemBuilder: (context, index) {
                  Disbursements disbursement = disbursementController.disbursementReportModel!.disbursements![index];
                  final Color statusColor = disbursement.status == 'completed' ? (t.dark ? const Color(0xFF5FD08D) : const Color(0xFF1F7A45))
                      : disbursement.status == 'canceled' ? t.danger : (t.dark ? const Color(0xFF9DB1FF) : const Color(0xFF3556C9));

                  return InkWell(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return PaymentInformationDialogWidget(disbursement: disbursement);
                        }
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(children: [

                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(
                            PriceConverterHelper.convertPrice(disbursement.disbursementAmount), textDirection: TextDirection.ltr,
                            style: robotoBold.copyWith(fontSize: 16, color: t.text),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            disbursement.withdrawMethod != null ? '${"payment_method".tr} : ${disbursement.withdrawMethod!.methodName}' : 'payment_method_deleted'.tr,
                            maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: robotoRegular.copyWith(fontSize: 12.5, height: 1.3, color: t.textMuted),
                          ),
                        ])),
                        const SizedBox(width: 10),

                        Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.center, children: [

                          Text(
                            DateConverterHelper.dateTimeStringForDisbursement(disbursement.createdAt!),
                            style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted),
                          ),
                          const SizedBox(height: 6),

                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: statusColor.withValues(alpha: 0.12),
                              border: Border.all(color: statusColor.withValues(alpha: 0.35)),
                            ),
                            child: Text(disbursement.status!.tr, style: robotoBold.copyWith(fontSize: 11.5, color: statusColor)),
                          ),

                        ]),
                      ]),
                    ),
                  );
                },
              ),
            ) : Padding(padding: const EdgeInsets.only(top: 80, left: 32, right: 32), child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                height: 84, width: 84,
                decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
                child: Icon(Icons.receipt_long_rounded, size: 38, color: t.brandDark),
              ),
              const SizedBox(height: 18),
              Text('no_history_available'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 17, color: t.text)),
            ]))),

          ]),
          ) : const Center(child: CircularProgressIndicator());
        }
      ),

    );
  }
}