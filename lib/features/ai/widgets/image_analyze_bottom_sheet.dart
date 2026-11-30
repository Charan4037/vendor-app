import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/features/ai/controllers/ai_controller.dart';
import 'package:sixam_mart_store/features/ai/widgets/ai_action_button.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/util/styles.dart';

class ImageAnalyzeBottomSheet extends StatefulWidget {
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
  const ImageAnalyzeBottomSheet({super.key, this.nameControllerList, this.descriptionControllerList, this.priceController, this.discountController, this.stockController,
    this.maxOrderQuantityController, this.metaTitleController, this.metaDescriptionController, this.maxSnippetController, this.maxVideoPreviewController,
    this.languageList, this.tabController, this.onGeneratedDiscountTypeSelected, this.onImageDataApplied});

  @override
  State<ImageAnalyzeBottomSheet> createState() => _ImageAnalyzeBottomSheetState();
}

class _ImageAnalyzeBottomSheetState extends State<ImageAnalyzeBottomSheet> {

  @override
  void initState() {
    super.initState();
    Get.find<AiController>().setRequestType('', willUpdate: false);
    Get.find<StoreController>().pickImage(false, true);
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: context.width,
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: GetBuilder<StoreController>(builder: (storeController) {
        return GetBuilder<AiController>(builder: (aiController) {
          return SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 14, 0),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const SizedBox(width: 36),

                    Container(
                      height: 4, width: 40,
                      decoration: BoxDecoration(color: t.cardBorder, borderRadius: BorderRadius.circular(4)),
                    ),

                    InkWell(
                      onTap: () {
                        Get.back();
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 36, width: 36,
                        decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.neutralTileBorder)),
                        child: Icon(Icons.close_rounded, color: t.neutralIcon, size: 20),
                      ),
                    ),
                  ]),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                    Text('upload_image'.tr, style: robotoBold.copyWith(fontSize: 19, color: t.text)),
                    const SizedBox(height: 6),

                    Text('please_give_proper_image_to_generate_full_data_for_your_food'.tr, style: robotoRegular.copyWith(color: t.textMuted, fontSize: 13.5, height: 1.4)),
                    const SizedBox(height: 12),

                    _Bullet(text: 'try_to_use_a_clean_and_avoid_blur_image'.tr),
                    const SizedBox(height: 8),

                    _Bullet(text: 'use_as_close_as_your_product_image'.tr),
                    const SizedBox(height: 20),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: t.page,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: t.cardBorder),
                      ),
                      child: Align(alignment: Alignment.center, child: Stack(children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: storeController.rawLogo != null ? GetPlatform.isWeb ? Image.network(
                            storeController.rawLogo!.path, width: 150, height: 150, fit: BoxFit.cover,
                          ) : Image.file(
                            File(storeController.rawLogo!.path), width: 150, height: 150, fit: BoxFit.cover,
                          ) : SizedBox(
                            width: 150, height: 150,
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Icon(CupertinoIcons.camera_fill, color: t.brandDark, size: 38),
                              const SizedBox(height: 6),

                              Text('upload_image'.tr, style: robotoBold.copyWith(color: t.brandDark, fontSize: 12)),

                            ]),
                          ),
                        ),
                        Positioned(
                          bottom: 0, right: 0, top: 0, left: 0,
                          child: InkWell(
                            onTap: () => storeController.pickImage(true, false),
                            child: DottedBorder(
                              options: RoundedRectDottedBorderOptions(
                                color: t.brand.withValues(alpha: 0.55),
                                strokeWidth: 1.2,
                                strokeCap: StrokeCap.butt,
                                dashPattern: const [5, 5],
                                padding: const EdgeInsets.all(0),
                                radius: const Radius.circular(14),
                              ),
                              child: Center(
                                child: Visibility(
                                  visible: storeController.rawLogo != null ? true : false,
                                  child: Container(
                                    padding: const EdgeInsets.all(25),
                                    decoration: BoxDecoration(
                                      border: Border.all(width: 2, color: Colors.white),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.camera_alt, color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ])),
                    ),
                    const SizedBox(height: 24),

                    AiActionButton(
                      icon: Icons.auto_awesome,
                      isLoading: aiController.imageLoading,
                      onPressed: () async {
                        if(storeController.rawLogo == null) {
                          showCustomSnackBar('please_upload_an_image'.tr);
                        }else {
                          widget.onGeneratedDiscountTypeSelected?.call();
                          final bool isGenerated = await storeController.generateAndSetDataFromImage(
                            languageList: widget.languageList,
                            tabController: widget.tabController,
                            nameControllerList: widget.nameControllerList,
                            descriptionControllerList: widget.descriptionControllerList,
                            priceController: widget.priceController,
                            discountController: widget.discountController,
                            stockController: widget.stockController,
                            maxOrderQuantityController: widget.maxOrderQuantityController,
                          );
                          if(isGenerated) {
                            widget.onImageDataApplied?.call();
                          }
                        }
                      },
                      text: 'analyze_and_generate_content'.tr,
                    ),

                  ]),
                ),

              ]),
            ),
          );
        });
      }),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  const _Bullet({required this.text});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(top: 7),
        child: CircleAvatar(backgroundColor: t.brand, radius: 3),
      ),
      const SizedBox(width: 10),

      Expanded(child: Text(text, style: robotoRegular.copyWith(color: t.textSecondary, fontSize: 13.5, height: 1.4))),
    ]);
  }
}
