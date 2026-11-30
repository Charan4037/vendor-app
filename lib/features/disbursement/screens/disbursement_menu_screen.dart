import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';

class DisbursementMenuScreen extends StatelessWidget {
  const DisbursementMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: 'disbursement'.tr),

      body: SingleChildScrollView(
        child: GetBuilder<ProfileController>(builder: (profileController) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [

              profileController.modulePermission!.disbursementReport! ? SubMenuCardWidget(title: 'view_disbursement_history'.tr, image: Images.disbursementIcon, route: () => Get.toNamed(RouteHelper.getDisbursementRoute())) : const SizedBox(),
              SizedBox(height: profileController.modulePermission!.disbursementReport! ? 14 : 0),

              profileController.modulePermission!.walletMethod! ? SubMenuCardWidget(title: 'disbursement_method_setup'.tr, image: Images.transactionIcon, route: () => Get.toNamed(RouteHelper.getWithdrawMethodRoute())) : const SizedBox(),

            ]),
          );
        }),
      ),
    );
  }
}

class SubMenuCardWidget extends StatelessWidget {
  final String title;
  final String image;
  final void Function() route;
  const SubMenuCardWidget({super.key, required this.title, required this.image, required this.route});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Semantics(
      button: true, label: title,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: route,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: context.width,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: t.card, borderRadius: BorderRadius.circular(20),
              border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
            ),
            child: Row(children: [

              Container(
                height: 56, width: 56, alignment: Alignment.center,
                decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(17), border: Border.all(color: t.tileBorder, width: 1.5)),
                child: Image.asset(image, width: 28, height: 28, color: t.brandDark),
              ),
              const SizedBox(width: 14),

              Expanded(child: Text(title, maxLines: 3, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, height: 1.25, color: t.text))),
              const SizedBox(width: 10),

              Container(
                height: 36, width: 36,
                decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder)),
                child: Icon(Icons.arrow_forward_rounded, size: 19, color: t.brandDark),
              ),

            ]),
          ),
        ),
      ),
    );
  }
}