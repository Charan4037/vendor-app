import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_card.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/reports/controllers/report_controller.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

class TaxReportScreen extends StatefulWidget {
  const TaxReportScreen({super.key});

  @override
  State<TaxReportScreen> createState() => _TaxReportScreenState();
}

class _TaxReportScreenState extends State<TaxReportScreen> {
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    Get.find<ReportController>().initTaxReportDate();
    Get.find<ReportController>().setOffset(1);

    Get.find<ReportController>().getTaxReport(
      offset: Get.find<ReportController>().offset.toString(),
      from: Get.find<ReportController>().from, to: Get.find<ReportController>().to,
    );

    scrollController.addListener(() {
      if (scrollController.position.pixels == scrollController.position.maxScrollExtent
          && Get.find<ReportController>().expenses != null
          && !Get.find<ReportController>().isLoading) {
        int pageSize = (Get.find<ReportController>().pageSize! / 10).ceil();
        if (Get.find<ReportController>().offset < pageSize) {
          Get.find<ReportController>().setOffset(Get.find<ReportController>().offset+1);
          debugPrint('end of the page');
          Get.find<ReportController>().showBottomLoader();
          Get.find<ReportController>().getTaxReport(
            offset: Get.find<ReportController>().offset.toString(),
            from: Get.find<ReportController>().from, to: Get.find<ReportController>().to,
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    /// soft amber and blue families of the two small stat tiles (background, border, strong colour)
    final Color amberBg = t.dark ? const Color(0xFFF5C451).withValues(alpha: 0.15) : const Color(0xFFFFF3DC);
    final Color amberBorder = t.dark ? const Color(0xFFF5C451).withValues(alpha: 0.4) : const Color(0xFFF4DCA8);
    final Color amber = t.dark ? const Color(0xFFF5C451) : const Color(0xFFB86A00);
    final Color blueBg = t.dark ? const Color(0xFF4C6EF5).withValues(alpha: 0.18) : const Color(0xFFEAF0FD);
    final Color blueBorder = t.dark ? const Color(0xFF4C6EF5).withValues(alpha: 0.45) : const Color(0xFFC9D7F7);
    final Color blue = t.dark ? const Color(0xFF9DB1FF) : const Color(0xFF3556C9);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(
        title: 'tax_report'.tr,
        menuWidget: Padding(
          padding: const EdgeInsets.only(right: 16, left: 8),
          child: InkWell(
            onTap: () => Get.find<ReportController>().showDatePicker(context, isTaxReport: true),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 38, width: 38,
              decoration: BoxDecoration(
                color: t.tileBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: t.tileBorder),
              ),
              child: Icon(Icons.filter_list_rounded, color: t.brandDark, size: 21),
            ),
          ),
        ),
      ),

      body: GetBuilder<ReportController>(builder: (reportController) {
        return reportController.taxReportModel != null && reportController.orders != null ? SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(16),
          child: Column(children: [

            CustomCard(
              padding: const EdgeInsets.all(12),
              child: Column(children: [

                IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: amberBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: amberBorder),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                        const CustomAssetImageWidget(Images.taxOrderIcon, height: 30, width: 30),
                        const SizedBox(height: 10),

                        FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Text(reportController.taxReportModel!.totalOrders.toString(), style: robotoBold.copyWith(color: amber, fontSize: 20))),
                        const SizedBox(height: 2),

                        Text('total_orders'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted)),

                      ]),
                    ),
                  ),
                  const SizedBox(width: 10),

                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: blueBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: blueBorder),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                        const CustomAssetImageWidget(Images.taxAmountIcon, height: 30, width: 30),
                        const SizedBox(height: 10),

                        FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Text(PriceConverterHelper.convertPrice(reportController.taxReportModel?.totalOrderAmount), textDirection: TextDirection.ltr, style: robotoBold.copyWith(color: blue, fontSize: 20))),
                        const SizedBox(height: 2),

                        Text('total_order_amount'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted)),

                      ]),
                    ),
                  ),

                ])),
                const SizedBox(height: 10),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: t.tileBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: t.tileBorder),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                    Row(children: [
                      const CustomAssetImageWidget(Images.taxReportIcon, height: 50, width: 50),
                      const SizedBox(width: 12),

                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                        FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Text(PriceConverterHelper.convertPrice(reportController.taxReportModel?.totalTax), textDirection: TextDirection.ltr, style: robotoBold.copyWith(color: t.brandDark, fontSize: 22))),
                        const SizedBox(height: 2),

                        Text('total_tax_amount'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted)),

                      ])),

                    ]),
                    if((reportController.taxReportModel?.taxSummary?.length ?? 0) > 0) ...[
                    const SizedBox(height: 14),

                    SizedBox(
                      height: 46,
                      child: ListView.builder(
                        itemCount: reportController.taxReportModel?.taxSummary?.length,
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            margin: EdgeInsets.only(right: index == (reportController.taxReportModel?.taxSummary?.length ?? 0) - 1 ? 0 : 10),
                            width: 240,
                            decoration: BoxDecoration(
                              color: t.card,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: t.cardBorder),
                            ),
                            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [

                              Expanded(child: Text(
                                '${reportController.taxReportModel!.taxSummary?[index].taxName} '
                                    '(${(double.parse(reportController.taxReportModel?.taxSummary?[index].taxLabel ?? '0')).toStringAsFixed(1)}%)',
                                maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: robotoMedium.copyWith(
                                  color: t.textMuted,
                                  fontSize: 12.5,
                                ),
                              )),
                              const SizedBox(width: 8),
                              Text(PriceConverterHelper.convertPrice(reportController.taxReportModel!.taxSummary?[index].totalTax), textDirection: TextDirection.ltr, style: robotoBold.copyWith(color: t.text, fontSize: 13.5)),

                            ]),
                          );
                        },
                      ),
                    ),
                    ],

                  ]),
                )

              ]),
            ),

            reportController.orders!.isNotEmpty ? ListView.builder(
              padding: const EdgeInsets.only(top: 16),
              itemCount: reportController.orders?.length,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemBuilder: (context, index) {
                return CustomCard(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                        Text('${'order_id'.tr} #${reportController.orders?[index].id}', style: robotoMedium.copyWith(fontSize: 13.5, color: t.textMuted)),
                        const SizedBox(height: 4),

                        Text(PriceConverterHelper.convertPrice(reportController.orders?[index].orderAmount), textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 17, color: t.text)),
                        const SizedBox(height: 4),

                        Text('${'tax'.tr}: ${PriceConverterHelper.convertPrice(reportController.orders?[index].totalTaxAmount)}', style: robotoBold.copyWith(color: t.brandDark, fontSize: 14.5)),

                      ]),
                    ),
                    const SizedBox(width: 8),

                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [

                        Text(DateConverterHelper.utcToDateTime(reportController.orders![index].createdAt!), textAlign: TextAlign.end, style: robotoRegular.copyWith(fontSize: 12.5, color: t.textMuted)),
                        const SizedBox(height: 6),

                        reportController.orders![index].orderTaxes!.isNotEmpty ? Wrap(
                          alignment: WrapAlignment.end,
                          children: List.generate(
                          reportController.orders![index].orderTaxes?.length ?? 0,
                          (i) => Padding(
                            padding: EdgeInsets.only(right: i == (reportController.orders![index].orderTaxes?.length ?? 0) - 1 ? 0 : Dimensions.paddingSizeSmall),
                            child: Text(
                              '${reportController.orders![index].orderTaxes?[i].taxName} ${i == (reportController.orders![index].orderTaxes?.length ?? 0) - 1 ? '' : ','}',
                              style: robotoMedium.copyWith(color: t.textSecondary, fontSize: 12.5),
                            ),
                          ),
                        ),
                        ) : Text('no_tax'.tr, style: robotoMedium.copyWith(color: t.textMuted, fontSize: 12.5), textAlign: TextAlign.end),
                      ]),

                    ),

                  ]),
                );
              },
            ) : Padding(
              padding: EdgeInsets.only(top: context.height * 0.12),
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    height: 84, width: 84,
                    decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
                    child: Icon(Icons.percent_rounded, size: 38, color: t.brandDark),
                  ),
                  const SizedBox(height: 18),
                  Text('no_tax_report_found'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 17, color: t.text)),
                ]),
              ),
            ),

          ]),
        ) : const Center(child: CircularProgressIndicator());
      }),
    );
  }
}
