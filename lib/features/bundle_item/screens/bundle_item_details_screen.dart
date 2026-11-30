import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_popup_menu_button.dart';
import 'package:sixam_mart_store/features/bundle_item/controllers/bundle_item_controller.dart';
import 'package:sixam_mart_store/features/bundle_item/domain/models/bundle_item_model.dart';
import 'package:sixam_mart_store/features/bundle_item/widgets/custom_switch_button.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// One bundle package, read-only apart from the activity switch that takes it
/// on and off the customer app.
class BundleItemDetailsScreen extends StatefulWidget {
  final int bundleId;
  const BundleItemDetailsScreen({super.key, required this.bundleId});

  @override
  State<BundleItemDetailsScreen> createState() => _BundleItemDetailsScreenState();
}

class _BundleItemDetailsScreenState extends State<BundleItemDetailsScreen> {
  @override
  void initState() {
    super.initState();
    Get.find<BundleItemController>().getBundleDetails(widget.bundleId, isUpdate: false);
  }

  /// Bumped to rebuild the activity switch when a toggle does not land.
  int _statusResetCount = 0;

  Future<void> _toggleStatus(BundleItemController bundleItemController, int bundleId, bool value) async {
    if(bundleItemController.isStatusLoading) {
      setState(() => _statusResetCount++);
      return;
    }
    final bool isSuccess = await bundleItemController.changeBundleStatus(bundleId, value ? 1 : 0);
    if(!isSuccess && mounted) {
      setState(() => _statusResetCount++);
    }
  }

  /// Reopens this bundle in the setup form. A successful save writes the
  /// server's copy straight into the controller, so the refetch on return only
  /// covers the case where the vendor backed out mid-edit.
  Future<void> _openEdit() async {
    await Get.toNamed(RouteHelper.getCreateBundlePackageRoute(id: widget.bundleId));
    if(mounted) {
      Get.find<BundleItemController>().getBundleDetails(widget.bundleId, isUpdate: false);
    }
  }

  /// Same confirmation the list screen asks for, but this screen is showing the
  /// package being deleted — so it leaves once the delete lands.
  void _confirmDelete() {
    Get.dialog(ConfirmationDialogWidget(
      icon: Images.warning,
      title: 'delete_bundle_package'.tr,
      description: 'are_you_sure_to_delete_this_bundle_package'.tr,
      onYesPressed: () async {
        Get.back();
        final bool isSuccess = await Get.find<BundleItemController>().deleteBundle(widget.bundleId);
        if(isSuccess) {
          Get.back();
        }
      },
    ), barrierDismissible: false);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(
        title: '${'bundle_item'.tr} #${widget.bundleId}',
        menuWidget: CustomPopupMenuButton(
          items: [
            MenuItem('edit'.tr, Icons.edit, 0, theme.primaryColor),
            MenuItem('delete'.tr, Icons.delete, 1, theme.colorScheme.error),
          ],
          onSelected: (value) => value == 0 ? _openEdit() : _confirmDelete(),
          child: Padding(
            padding: const EdgeInsets.only(right: Dimensions.paddingSizeDefault),
            child: Icon(Icons.more_vert_rounded, color: t.neutralIcon),
          ),
        ),
      ),

      body: GetBuilder<BundleItemController>(builder: (bundleItemController) {
        final BundlePackage? bundle = bundleItemController.bundleDetails;

        if(bundle == null || bundle.id != widget.bundleId) {
          return const Center(child: CircularProgressIndicator());
        }

        final List<BundleItem> items = bundle.items ?? const <BundleItem>[];

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            _Card(child: Row(children: [
              Container(
                height: 40, width: 40,
                decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(13), border: Border.all(color: t.tileBorder)),
                child: Icon(Icons.power_settings_new_rounded, size: 21, color: t.brandDark),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text('bundle_activity_status'.tr, style: robotoBold.copyWith(fontSize: 15, color: t.text))),
              const SizedBox(width: 8),
              CustomSwitchButton(
                /// The switch flips itself on tap, so a rejected or ignored toggle
                /// needs a fresh instance to fall back to the server's status.
                key: ValueKey('bundle_status_${bundle.status}_$_statusResetCount'),
                value: bundle.isActive,
                activeColor: theme.primaryColor,
                onChanged: (value) => _toggleStatus(bundleItemController, bundle.id!, value),
              ),
            ])),
            const SizedBox(height: 14),

            _Card(child: Column(children: [

              Row(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: CustomImageWidget(image: bundle.imageFullUrl ?? '', height: 64, width: 64, fit: BoxFit.cover),
                ),
                const SizedBox(width: 12),

                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    bundle.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: robotoBold.copyWith(fontSize: 16.5, height: 1.2, color: t.text),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${'after_discount'.tr} : ${PriceConverterHelper.convertPrice(bundle.price)}',
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: robotoMedium.copyWith(fontSize: 13.5, color: t.brandDark),
                  ),
                  if((bundle.visibilityStatus ?? '').isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: _VisibilityBadge(status: bundle.visibilityStatus!),
                    ),
                ])),
              ]),
              Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Divider(height: 0, color: t.divider)),

              _InfoRow(title: 'base_price'.tr, value: PriceConverterHelper.convertPrice(bundle.basePrice ?? 0)),
              const SizedBox(height: 10),

              _InfoRow(title: 'discount'.tr, value: '${_trimZeros(bundle.discountPercentage ?? 0)}%'),
              const SizedBox(height: 10),

              _InfoRow(title: 'validity'.tr, value: bundle.validity),

              if(bundle.isCreatedByAdmin) ...[
                const SizedBox(height: 10),
                _InfoRow(title: 'created_by'.tr, value: 'admin'.tr),
              ],
            ])),
            const SizedBox(height: 14),

            if(items.isNotEmpty) _Card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              Text('items'.tr, style: robotoBold.copyWith(fontSize: 16, color: t.text)),
              const SizedBox(height: 12),

              ...List.generate(items.length, (index) => Column(children: [
                _BundleItemRow(item: items[index]),

                /// Between rows only — a trailing rule would read as the start
                /// of another item that is not there.
                if(index != items.length - 1)
                  Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Divider(height: 0, color: t.divider, thickness: 1)),
              ])),
            ])),

          ]),
        );
      }),
    );
  }

  static String _trimZeros(double value) => value % 1 == 0 ? value.toInt().toString() : value.toString();
}

/// `visibility_status` folds the on/off switch and the schedule window into one
/// label — the API guide asks for it to be rendered, not recomputed.
class _VisibilityBadge extends StatelessWidget {
  final String status;
  const _VisibilityBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color color = switch(status) {
      'running' => t.dark ? const Color(0xFF5FD08D) : const Color(0xFF1F7A45),
      'scheduled' => t.dark ? const Color(0xFF9DB1FF) : const Color(0xFF3556C9),
      'ended' => t.textMuted,
      _ => t.danger,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(status.tr, style: robotoBold.copyWith(fontSize: 11.5, color: color)),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.cardBorder),
        boxShadow: t.cardShadow,
      ),
      child: child,
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String title;
  final String value;
  const _InfoRow({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: robotoRegular.copyWith(fontSize: 13.5, color: t.textMuted)),
      const SizedBox(width: 12),
      Expanded(child: Text(
        value, textAlign: TextAlign.end,
        style: robotoBold.copyWith(fontSize: 13.5, color: t.text),
      )),
    ]);
  }
}

class _BundleItemRow extends StatelessWidget {
  final BundleItem item;
  const _BundleItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final int quantity = item.quantity ?? 1;
    final String variationSummary = item.variationSummary ?? '';
    final String addOnSummary = item.addOnSummary ?? '';

    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [

      ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: CustomImageWidget(image: item.imageFullUrl ?? '', height: 46, width: 46, fit: BoxFit.cover),
      ),
      const SizedBox(width: 12),

      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Text(
          item.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
          style: robotoBold.copyWith(fontSize: 14, color: t.text),
        ),

        if(variationSummary.isNotEmpty)
          Text(
            '${'variation'.tr} : $variationSummary', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted),
          ),

        if(addOnSummary.isNotEmpty)
          Text(
            '${'add_on'.tr} : $addOnSummary', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted),
          ),

        Text(
          PriceConverterHelper.convertPrice((item.unitPrice ?? 0) * quantity),
          style: robotoBold.copyWith(fontSize: 13.5, color: t.brandDark),
        ),
      ])),
      const SizedBox(width: 10),

      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: t.tileBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.tileBorder),
        ),
        child: Text('x$quantity', style: robotoBold.copyWith(fontSize: 12.5, color: t.brandDark)),
      ),
    ]);
  }
}
