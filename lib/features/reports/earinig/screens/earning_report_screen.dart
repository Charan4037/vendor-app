import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/reports/controllers/report_controller.dart';
import 'package:sixam_mart_store/features/reports/domain/enum/filter_type.dart';
import 'package:sixam_mart_store/features/reports/domain/models/earning_report_model.dart';
import 'package:sixam_mart_store/features/reports/earinig/widgets/earning_card_widget.dart';
import 'package:sixam_mart_store/features/reports/earinig/widgets/earning_sources_bottom_sheet.dart';
import 'package:sixam_mart_store/features/reports/earinig/widgets/earning_trend_chart.dart';
import 'package:sixam_mart_store/features/reports/earinig/widgets/transaction_menu_button_widget.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';


class EarningReportScreen extends StatefulWidget {
  const EarningReportScreen({super.key});

  @override
  State<EarningReportScreen> createState() => _EarningReportScreenState();
}

class _EarningReportScreenState extends State<EarningReportScreen> {
  final ScrollController scrollController = ScrollController();
  final ValueNotifier<int> selectedTransactionNotifier  = ValueNotifier<int>(0);
  final List<GlobalKey> _transactionCategoryKeys = List<GlobalKey>.generate(3, (_) => GlobalKey());
  final Color earningColor = Color(0xFF04BB7B);
  final Color expenseColor = Color(0xFFE6A832);
  final Color profitColor = Color(0xFF245BD1);

  String _getTransactionType(int index) {
    switch (index) {
      case 1:
        return 'expense';
      case 2:
        return 'subscription';
      default:
        return 'earning';
    }
  }

  List<ChartData> _buildTrendData(ReportController reportController) {
    final categories = reportController.getEarningReportModel?.trends?.categories ?? [];
    final earningSeries = reportController.getEarningReportModel?.trends?.earningSeries ?? [];
    final int itemCount = categories.length < earningSeries.length ? categories.length : earningSeries.length;

    if (itemCount == 0) {
      return [];
    }

    final List<ChartData> chartData = [];

    if (itemCount == 1) {
      chartData.add(const ChartData(0, '0', 0));
    }

    for (int index = 0; index < itemCount; index++) {
      chartData.add(ChartData(
        chartData.length,
        categories[index],
        earningSeries[index],
      ));
    }

    return chartData;
  }

  void _ensureTransactionCategoryVisible(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? itemContext = _transactionCategoryKeys[index].currentContext;
      if (itemContext != null) {
        Scrollable.ensureVisible(
          itemContext,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          alignment: 0.5,
        );
      }
    });
  }

  @override
  void initState() {
    super.initState();

    Get.find<ReportController>().setOffset(1);
    Get.find<ReportController>().setType('earning');
    Get.find<ReportController>().initSetDate();
    Get.find<ReportController>().setFilter(FilterType.all.name, isEarningReport : true);

    scrollController.addListener(() {
      if (scrollController.position.pixels == scrollController.position.maxScrollExtent
          && Get.find<ReportController>().getEarningReportModel?.transactions?.data != null && !Get.find<ReportController>().isLoading) {
        int pageSize = (Get.find<ReportController>().pageSize! / 10).ceil();
        if (Get.find<ReportController>().offset < pageSize) {
          Get.find<ReportController>().setOffset(Get.find<ReportController>().offset+1);
          debugPrint('end of the page');
          Get.find<ReportController>().showBottomLoader();
          Get.find<ReportController>().getEarningReport(offset: Get.find<ReportController>().offset.toString(), from: Get.find<ReportController>().from, to: Get.find<ReportController>().to, type: Get.find<ReportController>().type);
        }
      }
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    selectedTransactionNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<ReportController>(builder: (reportController) {
      return Scaffold(
        backgroundColor: t.page,
        appBar: CustomAppBarWidget(
          title: 'earning_reports'.tr,
          menuWidget: Padding(
            padding: const EdgeInsets.only(right: 16, left: 8),
            child: PopupMenuButton(
              position: PopupMenuPosition.under,
              itemBuilder: (context) { return <PopupMenuEntry>[
                PopupMenuItem(
                  value: FilterType.all, child: SizedBox(width: 100, child: Text('all_time'.tr, style: robotoRegular)),
                ),
                PopupMenuItem(
                  value: FilterType.thisYear, child: Text('this_year'.tr, style: robotoRegular),
                ),
                PopupMenuItem(
                  value: FilterType.previousYear, child: Text('previous_year'.tr, style: robotoRegular),
                ),
                PopupMenuItem(
                  value: FilterType.thisMonth, child: Text('this_month'.tr, style: robotoRegular),
                ),
                PopupMenuItem(
                  value: FilterType.thisWeek, child: Text('this_week'.tr, style: robotoRegular),
                ),
                PopupMenuItem(
                  value: FilterType.custom, child: Text('custom'.tr, style: robotoRegular),
                ),
              ];},
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: GetBuilder<ReportController>(
                builder: (reportController) {
                  final bool isFiltered = reportController.filterType != FilterType.all.name;
            
                  return Stack(clipBehavior: Clip.none, children: [
                    Container(
                      height: 38, width: 38,
                      decoration: BoxDecoration(
                        color: t.tileBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isFiltered ? t.brand : t.tileBorder, width: isFiltered ? 1.5 : 1),
                      ),
                      child: Icon(Icons.tune_rounded, color: t.brandDark, size: 20),
                    ),
            
                    if (isFiltered) Positioned(top: -3, right: -3,
                      child: Container(width: 12, height: 12,
                        decoration: BoxDecoration(
                          color: t.danger,
                          shape: BoxShape.circle,
                          border: Border.all(color: t.card, width: 1.5),
                        ),
                      ),
                    ),
                  ]);
                },
              ),
              onSelected: (dynamic value) {
                if (value == FilterType.all) {
                  reportController.setFilter(FilterType.all.name, isEarningReport : true);
                }else if (value == FilterType.thisYear) {
                  reportController.setFilter(FilterType.thisYear.name, isEarningReport : true);
                }else if (value == FilterType.previousYear) {
                  reportController.setFilter(FilterType.previousYear.name, isEarningReport : true);
                }else if (value == FilterType.thisMonth) {
                  reportController.setFilter(FilterType.thisMonth.name, isEarningReport : true);
                }else if (value == FilterType.thisWeek) {
                  reportController.setFilter(FilterType.thisWeek.name, isEarningReport : true);
                } else{
                  reportController.showDatePicker(context, isEarningReport: true);
                }
              },
            ),
          ),
        ),

        body: reportController.getEarningReportModel != null ? SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(16),
          child: Column(children: [

            // summary
            Column(children: [

              /// total earning
              EarningCardWidget(
                cardColor: earningColor.withAlpha(30),
                icon: Images.dollerIcon,
                iconColor: earningColor,
                title: 'total_earnings_with_admin_commission'.tr,
                amount:reportController.getEarningReportModel?.summary?.totalEarningsWithAdminCommission?.toDouble() ?? 0.0,
                data: reportController.getEarningData(),
              ),
              const SizedBox(height: 14),

              /// Total Expenses
              EarningCardWidget(
                  cardColor: expenseColor.withAlpha(30),
                  icon: Images.dollerIcon,
                  iconColor: expenseColor,
                  title: 'total_expenses'.tr,
                  amount:reportController.getEarningReportModel?.summary?.totalExpenses?.toDouble() ?? 0.0,
                  data: reportController.getExpenseData()
              ),
              const SizedBox(height: 14),


              /// Net Profit
              EarningCardWidget(
                cardColor: profitColor.withAlpha(30),
                icon: Images.walletIconSign,
                iconColor: profitColor,
                title: 'net_profit'.tr,
                amount:reportController.getEarningReportModel?.summary?.netProfit?.toDouble() ?? 0.0,
                profitText : "${'net_profit'.tr} = ${'total_earnings'.tr} - ${'total_expenses'.tr}",
              ),
              const SizedBox(height: 22),

            ]),

            // Earnings Trend
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text("earnings_trend".tr, style: robotoBold.copyWith(fontSize: 18, color: t.text),),
                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: t.card, borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
                  ),
                  child: (reportController.getEarningReportModel?.trends?.categories.length ?? 0) < 1 ?

                  SizedBox(
                    width: double.infinity,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 36),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Container(
                            height: 64, width: 64,
                            decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
                            child: Icon(Icons.show_chart_rounded, size: 30, color: t.brandDark),
                          ),
                          const SizedBox(height: 12),
                          Text('no_data_available'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 15.5, color: t.text)),
                        ]),
                      ),
                    ),
                  ) :  showTrendFit(_buildTrendData(reportController).length)? TrendChart(data: _buildTrendData(reportController)) : SingleChildScrollView(scrollDirection: Axis.horizontal,  child: Row(
                    children: [
                      SizedBox(width: 600, child: TrendChart(data: _buildTrendData(reportController))),
                    ],
                  )),
                ),
                const SizedBox(height: 22),

              ],
            ),

            // Recent Transactions
            ValueListenableBuilder(
              valueListenable: selectedTransactionNotifier,
              builder: (context, value, child) {
                final String selectedType = _getTransactionType(value);
                final bool isEarning = selectedType == 'earning';
                final bool isExpense = selectedType == 'expense';
                final int transactionCount = reportController.getEarningReportModel?.transactions?.data.length ?? 0;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("recent_transactions".tr, style: robotoBold.copyWith(fontSize: 18, color: t.text),),
                    const SizedBox(height: 12),

                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        spacing: 10,
                        children: [
                          KeyedSubtree(
                            key: _transactionCategoryKeys[0],
                            child: TransactionsMenuButton(
                              label: 'earnings'.tr, count: reportController.getEarningReportModel?.summary?.totalTransactionEarningCount ?? 0, isSelected: value == 0, onTap: () {
                              reportController.setType('earning');
                              selectedTransactionNotifier.value = 0;
                              _ensureTransactionCategoryVisible(0);
                              reportController.setEarningReportModelTransactions();
                              reportController.getEarningReport(offset: '1', from: reportController.from, to: reportController.to, type: reportController.type, onlyTransaction: true);
                            },
                            ),
                          ),
                          KeyedSubtree(
                            key: _transactionCategoryKeys[1],
                            child: TransactionsMenuButton(
                              label: 'expenses'.tr, count: reportController.getEarningReportModel?.summary?.totalTransactionExpenseCount ?? 0, isSelected: value == 1, onTap: () {
                              reportController.setType('expense');
                              selectedTransactionNotifier.value = 1;
                              _ensureTransactionCategoryVisible(1);
                              reportController.setEarningReportModelTransactions();
                              reportController.getEarningReport(offset: '1', from: reportController.from, to: reportController.to, type: reportController.type, onlyTransaction: true);
                            },
                            ),
                          ),
                          KeyedSubtree(
                            key: _transactionCategoryKeys[2],
                            child: TransactionsMenuButton(
                              label: 'subscription'.tr, count: reportController.getEarningReportModel?.summary?.totalTransactionSubscriptionCount ?? 0, isSelected: value == 2, onTap: () {
                              reportController.setType('subscription');
                              selectedTransactionNotifier.value = 2;
                              _ensureTransactionCategoryVisible(2);
                              reportController.setEarningReportModelTransactions();
                              reportController.getEarningReport(offset: '1', from: reportController.from, to: reportController.to, type: reportController.type, onlyTransaction: true);
                            },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),


                    (reportController.getEarningReportModel?.transactions?.data.isEmpty ?? false) ? Padding(
                      padding: EdgeInsets.symmetric(vertical: context.height * 0.06),
                      child: Center(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Container(
                            height: 72, width: 72,
                            decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
                            child: Icon(Icons.receipt_long_rounded, size: 32, color: t.brandDark),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            isEarning ? 'no_earning_found'.tr : isExpense ? 'no_expense_found'.tr : 'no_subscription_found'.tr,
                            textAlign: TextAlign.center,
                            style: robotoBold.copyWith(fontSize: 16, color: t.text),
                          ),
                        ]),
                      ),
                    ) : reportController.getEarningReportModel?.transactions != null ?  ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: transactionCount,
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        TransactionModel data = reportController.getEarningReportModel!.transactions!.data[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () {
                                showCustomBottomSheet(child: EarningSourcesBottomSheet(index: index,));
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: t.card,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: t.cardBorder),
                                  boxShadow: t.cardShadow,
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Column(children: [

                                  Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

                                      Expanded(
                                        child: RichText(
                                          textAlign: TextAlign.start,
                                          text: TextSpan(
                                            style: robotoBold.copyWith(fontSize: 14, color: t.text),
                                            children: [
                                              TextSpan(
                                                text: 'TXN',
                                                style: robotoRegular.copyWith(color: t.textMuted),
                                              ),
                                              TextSpan(
                                                text: ' #${data.transactionId!.split(' ').last}',
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),

                                      // reportController.orderList![index].createdAt!
                                      Flexible(child: Text(data.date!, style: robotoRegular.copyWith(color: t.textMuted, fontSize: 12), textAlign: TextAlign.end)),

                                    ]),
                                  ),
                                  Divider(height: 1, thickness: 1, color: t.divider),

                                  Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [

                                      Expanded(
                                        child: Text(
                                          isEarning ? 'earning_source'.tr : isExpense ? 'expense_source'.tr : 'subscription'.tr,
                                          style: robotoRegular.copyWith(fontSize: 13.5, color: t.textMuted),
                                        ),
                                      ),
                                      const SizedBox(width: 8),

                                      Flexible(child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          if(isExpense) ...[
                                            Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                                decoration: BoxDecoration(
                                                    color: t.danger.withValues(alpha: 0.12),
                                                    borderRadius:  BorderRadius.circular(20),
                                                    border: Border.all(color: t.danger.withValues(alpha: 0.35)),
                                                ),
                                                child: Text(
                                                  data.badge!,
                                                  style: robotoBold.copyWith(color: t.danger, fontSize: 11.5),)
                                            ),
                                            const SizedBox(height: 4),
                                          ],


                                          Text(
                                            data.reference ?? '',
                                            textAlign: TextAlign.end,
                                            style: robotoMedium.copyWith(fontSize: 13.5, color: t.textSecondary),
                                          ),
                                        ],
                                      )),

                                    ]),
                                  ),

                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    color: t.neutralTileBg,
                                    child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [

                                      Expanded(
                                        child: Text(
                                          'transaction_amount'.tr,
                                          style: robotoRegular.copyWith(fontSize: 13.5, color: t.textMuted),
                                        ),
                                      ),
                                      const SizedBox(width: 8),

                                      Text(PriceConverterHelper.convertPrice(data.amount,), textDirection: TextDirection.ltr, style: robotoBold.copyWith(color: t.brandDark, fontSize: 16), textAlign: TextAlign.end),

                                    ]),
                                  ),

                                ]),
                              ),
                            ),
                          ),
                        );
                      },
                    )  : SizedBox(height:200, child: const Center(child: CircularProgressIndicator())),

                    const SizedBox(height: Dimensions.paddingSizeDefault,),

                  ],
                );
              },
            ),

          ]),
        ) : const Center(child: CircularProgressIndicator()),
      );
    });
  }
}
