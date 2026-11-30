import 'package:sixam_mart_store/features/deliveryman/controllers/deliveryman_controller.dart';
import 'package:sixam_mart_store/features/deliveryman/domain/models/delivery_man_model.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// A small rounded square button on a delivery man's row (edit, delete).
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final Color border;
  final VoidCallback onTap;
  const _ActionTile({required this.icon, required this.color, required this.background, required this.border, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(12);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap, borderRadius: radius,
        child: Container(
          height: 38, width: 38,
          decoration: BoxDecoration(color: background, borderRadius: radius, border: Border.all(color: border)),
          child: Icon(icon, size: 20, color: color),
        ),
      ),
    );
  }
}

class DeliveryManScreen extends StatefulWidget {
  const DeliveryManScreen({super.key});

  @override
  State<DeliveryManScreen> createState() => _DeliveryManScreenState();
}

class _DeliveryManScreenState extends State<DeliveryManScreen> {

  @override
  void initState() {
    super.initState();
    Get.find<DeliveryManController>().getDeliveryManList();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<ProfileController>(builder: (profileController) {
      return Scaffold(
        backgroundColor: t.page,
        appBar: CustomAppBarWidget(title: 'delivery_man'.tr),

        floatingActionButton: profileController.modulePermission!.deliveryman! ? FloatingActionButton(
          heroTag: 'delivery_man_fab',
          onPressed: () => Get.toNamed(RouteHelper.getAddDeliveryManRoute(null)),
          backgroundColor: t.brand,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        ) : null,

        body: profileController.modulePermission!.deliverymanList! ? GetBuilder<DeliveryManController>(builder: (dmController) {
          return dmController.deliveryManList != null ? dmController.deliveryManList!.isNotEmpty ? ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: dmController.deliveryManList!.length,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemBuilder: (context, index) {
              DeliveryManModel deliveryMan = dmController.deliveryManList![index];
              final bool online = deliveryMan.active == 1;
              final Color statusColor = online ? (t.dark ? const Color(0xFF5FD08D) : const Color(0xFF1F7A45)) : t.danger;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Get.toNamed(RouteHelper.getDeliveryManDetailsRoute(deliveryMan)),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: t.card, borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
                      ),
                      child: Row(children: [

                        Container(
                          decoration: BoxDecoration(border: Border.all(color: statusColor, width: 2), shape: BoxShape.circle),
                          padding: const EdgeInsets.all(2),
                          child: ClipOval(child: CustomImageWidget(
                            image: deliveryMan.imageFullUrl ?? '',
                            height: 50, width: 50, fit: BoxFit.cover,
                          )),
                        ),
                        const SizedBox(width: 12),

                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(
                            '${deliveryMan.fName} ${deliveryMan.lName}', maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: robotoBold.copyWith(fontSize: 15.5, height: 1.2, color: t.text),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: statusColor.withValues(alpha: 0.35)),
                            ),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              Container(height: 7, width: 7, decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
                              const SizedBox(width: 5),
                              Flexible(child: Text(
                                online ? 'online'.tr : 'offline'.tr, maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: robotoBold.copyWith(fontSize: 11.5, color: statusColor),
                              )),
                            ]),
                          ),
                        ])),
                        const SizedBox(width: 8),

                        _ActionTile(
                          icon: Icons.edit_rounded, color: t.brandDark, background: t.tileBg, border: t.tileBorder,
                          onTap: () => Get.toNamed(RouteHelper.getAddDeliveryManRoute(deliveryMan)),
                        ),
                        const SizedBox(width: 8),

                        _ActionTile(
                          icon: Icons.delete_outline_rounded, color: t.danger, background: t.danger.withValues(alpha: 0.1), border: t.dangerBorder,
                          onTap: () {
                            Get.dialog(ConfirmationDialogWidget(
                              icon: Images.warning, description: 'are_you_sure_want_to_delete_this_delivery_man'.tr,
                              onYesPressed: () => Get.find<DeliveryManController>().deleteDeliveryMan(deliveryMan.id),
                            ));
                          },
                        ),

                      ]),
                    ),
                  ),
                ),
              );
            },
          ) : Center(child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                height: 84, width: 84,
                decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
                child: Icon(Icons.delivery_dining_rounded, size: 40, color: t.brandDark),
              ),
              const SizedBox(height: 18),
              Text('no_delivery_man_found'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 17, color: t.text)),
            ]),
          )) : const Center(child: CircularProgressIndicator());
        }) : Center(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text('you_have_no_permission_to_access_this_feature'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 16, color: t.text)),
        )),
      );
    });
  }
}
