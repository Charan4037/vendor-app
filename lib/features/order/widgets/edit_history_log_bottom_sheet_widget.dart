import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/edit_history_log_model.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';

class EditHistoryLogBottomSheetWidget extends StatefulWidget {
  final int orderId;
  const EditHistoryLogBottomSheetWidget({super.key, required this.orderId});

  @override
  State<EditHistoryLogBottomSheetWidget> createState() => _EditHistoryLogBottomSheetWidgetState();
}

class _EditHistoryLogBottomSheetWidgetState extends State<EditHistoryLogBottomSheetWidget> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<OrderController>().getEditHistoryLog(widget.orderId, 1, reload: true);
    });

    _scrollController.addListener(() {
      final OrderController controller = Get.find<OrderController>();
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent
          && controller.editLogList != null && !controller.editLogPaginating) {
        int pageSize = (controller.editLogTotalSize / 10).ceil();
        if (controller.editLogOffset < pageSize) {
          controller.showEditLogBottomLoader();
          controller.getEditHistoryLog(widget.orderId, controller.editLogOffset + 1);
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [

        /// drag handle
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Container(
            height: 4, width: 40,
            decoration: BoxDecoration(color: t.divider, borderRadius: BorderRadius.circular(999)),
          ),
        ),

        /// title, the order number and a close button
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 14, 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('edit_history_log'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: t.text)),
              const SizedBox(height: 3),
              Text('${'order_id'.tr}: # ${widget.orderId}', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 13.5, color: t.textMuted)),
            ])),
            const SizedBox(width: 8),
            InkWell(
              onTap: () => Get.back(),
              customBorder: const CircleBorder(),
              child: Container(
                height: 34, width: 34,
                decoration: BoxDecoration(color: t.neutralTileBg, shape: BoxShape.circle),
                child: Icon(Icons.close_rounded, size: 19, color: t.neutralIcon),
              ),
            ),
          ]),
        ),
        Divider(height: 1, thickness: 1, color: t.divider),

        Flexible(child: GetBuilder<OrderController>(builder: (controller) {
          if (controller.editLogList == null) {
            return Padding(
              padding: const EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator(strokeWidth: 3, color: t.brand)),
            );
          }
          if (controller.editLogList!.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
              child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  height: 64, width: 64,
                  decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder)),
                  child: Icon(Icons.history_rounded, size: 30, color: t.brandDark),
                ),
                const SizedBox(height: 14),
                Text('no_data_found'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 15, color: t.text)),
              ])),
            );
          }
          return SingleChildScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(children: [
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.editLogList!.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) => _logCard(t, controller.editLogList![index], index + 1),
              ),
              if (controller.editLogPaginating) Padding(
                padding: const EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator(strokeWidth: 3, color: t.brand)),
              ),
            ]),
          );
        })),
      ]),
    );
  }

  /// One edit: a numbered green tile, what changed, who did it, and when (under the text, so it never squeezes it).
  Widget _logCard(ProfileTokens t, EditLog log, int number) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Container(
          height: 30, width: 30, alignment: Alignment.center,
          decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: t.tileBorder)),
          child: Text('$number', style: robotoBold.copyWith(fontSize: 12.5, color: t.brandDark)),
        ),
        const SizedBox(width: 12),

        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(log.remark ?? '', style: robotoBold.copyWith(fontSize: 14, height: 1.3, color: t.text)),

          if ((log.editedByLabel ?? '').isNotEmpty) Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              '${'edit_by'.tr} ${log.editedByLabel}',
              style: robotoMedium.copyWith(color: t.brandDark, fontSize: 12.5),
            ),
          ),

          if (log.createdAt != null) Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(children: [
              Icon(Icons.schedule_rounded, size: 13, color: t.textMuted),
              const SizedBox(width: 4),
              Flexible(child: Text(
                DateConverterHelper.orderEditLogDateTime(log.createdAt!), maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoRegular.copyWith(color: t.textMuted, fontSize: 12),
              )),
            ]),
          ),
        ])),

      ]),
    );
  }
}
