import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/features/subscription/controllers/subscription_controller.dart';
import 'package:sixam_mart_store/features/subscription/domain/models/subscription_transaction_model.dart';
import 'package:sixam_mart_store/features/subscription/widgets/transaction_details_bottom_sheet.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/helper/string_extensions.dart';
import 'package:sixam_mart_store/features/auth/widgets/flow_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

class TransactionWidget extends StatefulWidget {
  const TransactionWidget({super.key});

  @override
  State<TransactionWidget> createState() => _TransactionWidgetState();
}

class _TransactionWidgetState extends State<TransactionWidget> {

  final TextEditingController _searchController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    scrollController.addListener(() {
      if (scrollController.position.pixels == scrollController.position.maxScrollExtent
          && Get.find<SubscriptionController>().transactions != null
          && !Get.find<SubscriptionController>().isLoading) {
        int pageSize = (Get.find<SubscriptionController>().pageSize! / 10).ceil();
        if (Get.find<SubscriptionController>().offset < pageSize) {
          Get.find<SubscriptionController>().setOffset(Get.find<SubscriptionController>().offset+1);
          debugPrint('end of the page');
          Get.find<SubscriptionController>().showBottomLoader();
          Get.find<SubscriptionController>().getSubscriptionTransactionList(
            offset: Get.find<SubscriptionController>().offset.toString(),
            from: Get.find<SubscriptionController>().from, to: Get.find<SubscriptionController>().to,
            searchText: Get.find<SubscriptionController>().searchText,
          );
        }
      }
    });
  }

  Future<void> _onRefresh() async {
    Get.find<SubscriptionController>().initSetDate();
    Get.find<SubscriptionController>().setOffset(1);

    await Get.find<SubscriptionController>().getSubscriptionTransactionList(
      offset: Get.find<SubscriptionController>().offset.toString(),
      from: Get.find<SubscriptionController>().from, to: Get.find<SubscriptionController>().to,
      searchText: Get.find<SubscriptionController>().searchText,
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color lineColor = t.dark ? Colors.white.withValues(alpha: 0.18) : const Color(0xFFCBD3CE);
    final OutlineInputBorder searchBorder = OutlineInputBorder(
      borderSide: BorderSide(width: 1, color: lineColor),
      borderRadius: BorderRadius.circular(14),
    );

    return GetBuilder<SubscriptionController>(builder: (subscriptionController) {
      return Column(children: [

        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: Row(children: [

            Expanded(
              child: TextField(
                controller: _searchController,
                style: robotoRegular.copyWith(fontSize: 15, color: t.text),
                decoration: InputDecoration(
                  hintText: '${'search'.tr}...',
                  hintStyle: robotoRegular.copyWith(fontSize: 15, color: Theme.of(context).disabledColor),
                  filled: true, fillColor: t.card,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  enabledBorder: searchBorder,
                  border: searchBorder,
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(width: 1.6, color: t.brand),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(subscriptionController.searchMode ? Icons.clear : CupertinoIcons.search, color: t.textMuted),
                    onPressed: (){
                      if(!subscriptionController.searchMode){
                        if(_searchController.text.isNotEmpty){
                          subscriptionController.setSearchText(offset: '1', from: subscriptionController.from, to: subscriptionController.to, searchText: _searchController.text);
                        }else{
                          showCustomSnackBar('your_search_box_is_empty'.tr);
                        }
                      }else if(subscriptionController.searchMode){
                        _searchController.text = '';
                        subscriptionController.setSearchText(offset: '1', from: subscriptionController.from, to: subscriptionController.to, searchText: _searchController.text);
                      }
                    },
                  ),
                ),
                onSubmitted: (value){
                  if(value.isNotEmpty){
                    subscriptionController.setSearchText(offset: '1', from: subscriptionController.from, to: subscriptionController.to, searchText: value);
                  }else{
                    showCustomSnackBar('your_search_box_is_empty'.tr);
                  }
                },
              ),
            ),
            const SizedBox(width: 10),

            Semantics(
              button: true,
              child: Material(
                color: t.tileBg, borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: () => subscriptionController.showDatePicker(context),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    height: 50, width: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: t.tileBorder),
                    ),
                    child: Icon(Icons.calendar_today_outlined, color: t.brandDark, size: 21),
                  ),
                ),
              ),
            ),

          ]),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 6, children: [
            Text('from'.tr, style: robotoMedium.copyWith(color: t.textMuted)),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: t.neutralTileBg,
                border: Border.all(color: t.neutralTileBorder),
              ),
              child: Text(DateConverterHelper.convertDateToDate(subscriptionController.from!), style: robotoMedium.copyWith(color: t.text)),
            ),

            Text('to'.tr, style: robotoMedium.copyWith(color: t.textMuted)),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: t.neutralTileBg,
                border: Border.all(color: t.neutralTileBorder),
              ),
              child: Text(DateConverterHelper.convertDateToDate(subscriptionController.to!), style: robotoMedium.copyWith(color: t.text)),
            ),

          ]),
        ),

        Expanded(
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            child: subscriptionController.transactions != null ? subscriptionController.transactions!.isNotEmpty ? ListView.builder(
              controller: scrollController,
              shrinkWrap: true,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: subscriptionController.transactions?.length,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              itemBuilder: (context, index) {

                Transactions transactions = subscriptionController.transactions![index];
                final bool renewed = transactions.planType == 'renew';
                final bool migrated = transactions.planType == 'new_plan';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: t.card, borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        showCustomBottomSheet(
                          child: TransactionDetailsBottomSheet(transactions: transactions),
                        );
                      },
                      child: Container(
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: t.card,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: t.cardBorder),
                          boxShadow: t.cardShadow,
                        ),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

                                  Expanded(child: Text.rich(TextSpan(children: [
                                    TextSpan(text: '${'transaction_id'.tr} # ', style: robotoRegular.copyWith(color: t.textMuted)),
                                    TextSpan(text: transactions.id!, style: robotoBold.copyWith(color: t.text)),
                                  ]), maxLines: 2, overflow: TextOverflow.ellipsis)),
                                  const SizedBox(width: 8),

                                  FlowPill(
                                    label: renewed ? 'renewed'.tr : migrated ? 'migrated'.tr : transactions.planType == 'free_trial' ? 'free_trial'.tr : 'purchased'.tr,
                                    tone: renewed ? FlowTone.green : migrated ? FlowTone.blue : FlowTone.amber,
                                  ),

                                ]),
                                const SizedBox(height: 4),

                                Text(DateConverterHelper.utcToDateTime(transactions.createdAt!), style: robotoRegular.copyWith(fontSize: 13.5, color: t.textMuted)),

                                Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: t.divider)),

                                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

                                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text('subscription_plan'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 13, color: t.textMuted)),
                                    const SizedBox(height: 3),
                                    Text(transactions.package?.packageName ?? '', style: robotoBold.copyWith(color: t.brandDark), overflow: TextOverflow.ellipsis, maxLines: 2),
                                  ])),
                                  const SizedBox(width: 12),

                                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                    Text('validation'.tr, style: robotoRegular.copyWith(fontSize: 13, color: t.textMuted), overflow: TextOverflow.ellipsis, maxLines: 1),
                                    const SizedBox(height: 3),
                                    Text('${transactions.validity} ${'days'.tr}', style: robotoBold.copyWith(color: t.text), overflow: TextOverflow.ellipsis, maxLines: 1),
                                  ]),

                                ]),

                              ]),
                            ),

                            Container(
                              decoration: BoxDecoration(
                                color: t.neutralTileBg,
                                border: Border(top: BorderSide(color: t.divider)),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              child: Row(children: [

                                Expanded(child: Text.rich(TextSpan(children: [
                                  TextSpan(text: '${'paid_by'.tr} - ', style: robotoRegular.copyWith(color: t.textMuted)),
                                  TextSpan(text: transactions.paymentMethod?.replaceAll('_', ' ').toTitleCase() ?? '', style: robotoMedium.copyWith(color: t.brandDark)),
                                ]), maxLines: 2, overflow: TextOverflow.ellipsis)),
                                const SizedBox(width: 8),

                                Text(PriceConverterHelper.convertPrice(transactions.paidAmount), style: robotoBold.copyWith(fontSize: 17, color: t.text)),

                              ]),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ) : SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: context.height * 0.6,
                child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    height: 84, width: 84,
                    decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle),
                    child: Icon(Icons.receipt_long_rounded, size: 40, color: t.brandDark),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text('no_transaction_found'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 16, color: t.text)),
                  ),
                ])),
              ),
            ) : SizedBox(
              height: context.height * 0.6,
              child: Center(child: CircularProgressIndicator(color: t.brand)),
            ),
          ),
        ),

      ]);
    });
  }
}
