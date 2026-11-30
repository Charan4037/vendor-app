import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart_store/features/ai/widgets/ai_action_button.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/features/ai/widgets/generate_title_bottom_sheet.dart';
import 'package:sixam_mart_store/features/ai/widgets/image_analyze_bottom_sheet.dart';

class AiGeneratorBottomSheet extends StatelessWidget {
  final List<Language>? languageList;
  final TabController? tabController;
  final List<TextEditingController>? nameControllerList;
  final List<TextEditingController>? descriptionControllerList;
  final TextEditingController? priceController;
  final TextEditingController? discountController;
  final TextEditingController? stockController;
  final TextEditingController? maxOrderQuantityController;
  final TextEditingController? metaTitleController;
  final TextEditingController? metaDescriptionController;
  final TextEditingController? maxSnippetController;
  final TextEditingController? maxVideoPreviewController;
  final VoidCallback? onGeneratedDiscountTypeSelected;
  final VoidCallback? onImageDataApplied;
  const AiGeneratorBottomSheet({super.key, required this.nameControllerList, required this.descriptionControllerList, this.priceController, this.discountController,
    this.stockController, this.maxOrderQuantityController, this.metaTitleController, this.metaDescriptionController, this.maxSnippetController, this.maxVideoPreviewController,
    this.languageList, this.tabController, this.onGeneratedDiscountTypeSelected, this.onImageDataApplied});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: context.width,
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [

            Container(
              height: 4, width: 40,
              decoration: BoxDecoration(color: t.cardBorder, borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(height: 22),

            Container(
              height: 96, width: 96,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
              child: CustomAssetImageWidget(Images.aiAssistance, height: 56, width: 56),
            ),
            const SizedBox(height: 16),

            Text('hi_there'.tr, style: robotoMedium.copyWith(fontSize: 15, color: t.textMuted), textAlign: TextAlign.center),
            const SizedBox(height: 4),

            Text('i_am_here_to_help_you'.tr, style: robotoBold.copyWith(fontSize: 19, color: t.text), textAlign: TextAlign.center),
            const SizedBox(height: 8),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text('ai_assistance_description'.tr, style: robotoRegular.copyWith(fontSize: 14, height: 1.45, color: t.textMuted), textAlign: TextAlign.center),
            ),
            const SizedBox(height: 28),

            AiActionButton(
              text: 'upload_image'.tr,
              icon: Icons.image_outlined,
              outlined: true,
              onPressed: (){
                Get.bottomSheet(
                  isScrollControlled: true, useRootNavigator: true,
                  backgroundColor: Colors.transparent,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  ImageAnalyzeBottomSheet(
                    languageList: languageList,
                    tabController: tabController,
                    nameControllerList: nameControllerList,
                    descriptionControllerList: descriptionControllerList,
                    priceController: priceController,
                    discountController: discountController,
                    stockController: stockController,
                    maxOrderQuantityController: maxOrderQuantityController,
                    metaTitleController: metaTitleController,
                    metaDescriptionController: metaDescriptionController,
                    maxSnippetController: maxSnippetController,
                    maxVideoPreviewController: maxVideoPreviewController,
                    onGeneratedDiscountTypeSelected: onGeneratedDiscountTypeSelected,
                    onImageDataApplied: onImageDataApplied,
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            AiActionButton(
              icon: CupertinoIcons.textbox,
              outlined: true,
              text: 'generate_food_name'.tr,
              onPressed: (){
                Get.bottomSheet(
                  isScrollControlled: true, useRootNavigator: true,
                  backgroundColor: Colors.transparent,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  GenerateTitleBottomSheet(
                    languageList: languageList,
                    tabController: tabController,
                    nameControllerList: nameControllerList,
                  ),
                );
              },
            ),

          ]),
        ),
      ),
    );
  }
}
