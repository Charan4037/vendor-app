import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/reports/controllers/report_controller.dart';
import 'package:sixam_mart_store/features/reports/expense/widgets/expense_card_widget.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    Get.find<ReportController>().initSetDate();
    Get.find<ReportController>().setOffset(1);

    Get.find<ReportController>().getExpenseList(
      offset: Get.find<ReportController>().offset.toString(),
      from: Get.find<ReportController>().from, to: Get.find<ReportController>().to,
      searchText: Get.find<ReportController>().searchText,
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
          Get.find<ReportController>().getExpenseList(
            offset: Get.find<ReportController>().offset.toString(),
            from: Get.find<ReportController>().from, to: Get.find<ReportController>().to,
            searchText: Get.find<ReportController>().searchText,
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: 'expense_report'.tr),
      body: GetBuilder<ReportController>(builder: (expenseController) {
        return Column(children: [

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(children: [

              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: t.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: t.cardBorder),
                    boxShadow: t.cardShadow,
                  ),
                  padding: const EdgeInsets.only(left: 16),
                  child: GetBuilder<ReportController>(builder: (expenseController) {
                    return TextField(
                      controller: _searchController,
                      style: robotoRegular.copyWith(color: t.text),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        hintText: 'search_with_order_id'.tr,
                        hintStyle: robotoRegular.copyWith(color: t.textMuted),
                        suffixIcon: IconButton(
                          icon: Icon(expenseController.searchMode ? Icons.clear_rounded : Icons.search_rounded, color: t.textMuted),
                          onPressed: (){
                            if(!expenseController.searchMode){
                              if(_searchController.text.isNotEmpty){
                                expenseController.setSearchText(offset: '1', from: Get.find<ReportController>().from, to: Get.find<ReportController>().to, searchText: _searchController.text);
                              }else{
                                showCustomSnackBar('your_search_box_is_empty'.tr);
                              }
                            }else if(expenseController.searchMode){
                              _searchController.text = '';
                              expenseController.setSearchText(offset: '1', from: Get.find<ReportController>().from, to: Get.find<ReportController>().to, searchText: _searchController.text);
                            }
                          },
                        ),
                      ),
                      onSubmitted: (value){
                        if(value.isNotEmpty){
                          expenseController.setSearchText(offset: '1', from: Get.find<ReportController>().from, to: Get.find<ReportController>().to, searchText: value);
                        }else{
                          showCustomSnackBar('your_search_box_is_empty'.tr);
                        }
                      },
                    );
                  }),
                ),
              ),
              const SizedBox(width: 10),

              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => expenseController.showDatePicker(context, isTaxReport: false),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    height: 50, width: 50,
                    decoration: BoxDecoration(
                      color: t.brand,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.calendar_today_rounded, color: Colors.white, size: 21),
                  ),
                ),
              ),

            ]),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 6, children: [
              Text('from'.tr, style: robotoMedium.copyWith(color: t.textMuted)),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: t.tileBg, border: Border.all(color: t.tileBorder),
                ),
                child: Text(DateConverterHelper.convertDateToDate(expenseController.from!), style: robotoBold.copyWith(fontSize: 13, color: t.brandDark)),
              ),

              Text('to'.tr, style: robotoMedium.copyWith(color: t.textMuted)),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: t.tileBg, border: Border.all(color: t.tileBorder),
                ),
                child: Text(DateConverterHelper.convertDateToDate(expenseController.to!), style: robotoBold.copyWith(fontSize: 13, color: t.brandDark)),
              ),

            ]),
          ),

          Expanded(
            child: expenseController.expenses != null ? expenseController.expenses!.isNotEmpty ? ListView.builder(
              controller: scrollController,
              itemCount: expenseController.expenses!.length,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                shrinkWrap: true,
                itemBuilder: (context, index){
              return ExpenseCardWidget(expense: expenseController.expenses![index]);
            }) : Center(child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  height: 84, width: 84,
                  decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
                  child: Icon(Icons.receipt_long_rounded, size: 38, color: t.brandDark),
                ),
                const SizedBox(height: 18),
                Text('no_expense_found'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 17, color: t.text)),
              ]),
            )) : const Center(child: CircularProgressIndicator()),
          ),

          expenseController.isLoading ? Center(child: Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor)),
          )) : const SizedBox(),

        ]);
      }),
    );
  }
}
