import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_text_field_widget.dart';
import 'package:sixam_mart_store/features/ai/controllers/ai_controller.dart';
import 'package:sixam_mart_store/features/ai/widgets/ai_action_button.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

class GenerateTitleBottomSheet extends StatefulWidget {
  final List<Language>? languageList;
  final TabController? tabController;
  final List<TextEditingController>? nameControllerList;
  const GenerateTitleBottomSheet({super.key, this.nameControllerList, this.languageList, this.tabController});

  @override
  State<GenerateTitleBottomSheet> createState() => _GenerateTitleBottomSheetState();
}

class _GenerateTitleBottomSheetState extends State<GenerateTitleBottomSheet> {

  final TextEditingController _titleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Get.find<AiController>().initializeKeyWords();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      child: Container(
        width: context.width,
        decoration: BoxDecoration(
          color: t.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: GetBuilder<AiController>(builder: (aiController) {
          final bool hasSuggestions = aiController.titleSuggestionModel?.data?.titles != null && aiController.titleSuggestionModel!.data!.titles!.isNotEmpty;

          return Column(mainAxisSize: MainAxisSize.min, children: [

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

            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  Text('great'.tr, style: robotoMedium.copyWith(fontSize: 14, color: t.textMuted)),
                  const SizedBox(height: 4),

                  Text('now_tell_me_which_product_you_want_to_create_just_type_it_simply_like'.tr, style: robotoBold.copyWith(fontSize: 18, height: 1.3, color: t.text)),
                  const SizedBox(height: 12),

                  _Bullet(text: 'enter_some_keywords_you_want_in_the_name'.tr),
                  const SizedBox(height: 8),

                  _Bullet(text: 'or_you_can_give_related_title_we_will_generate_some_new_title_for_you'.tr),
                  const SizedBox(height: 10),

                  Text('feel_free_to_describe_it_your_own_way'.tr, style: robotoRegular.copyWith(color: t.textMuted, fontSize: 13.5)),
                  const SizedBox(height: 20),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: t.page,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: t.cardBorder),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

                        Expanded(
                          child: CustomTextFieldWidget(
                            hintText: 'enter_sample_keyword'.tr,
                            labelText: 'keyword'.tr,
                            showTitle: false,
                            controller: _titleController,
                            inputAction: TextInputAction.done,
                            onSubmit: (name){
                              if(name.isNotEmpty) {
                                aiController.setKeyWord(name);
                                _titleController.text = '';
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),

                        CustomButtonWidget(
                          buttonText: 'add'.tr, takeMinimumWidth: true, fontSize: 15,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          onPressed: (){
                            if(_titleController.text.isNotEmpty) {
                              aiController.setKeyWord(_titleController.text.trim());
                              _titleController.text = '';
                            }
                          },
                        ),

                      ]),

                      if(aiController.keyWordList.isNotEmpty) ...[
                        const SizedBox(height: 12),

                        Wrap(spacing: 8, runSpacing: 8, children: List.generate(aiController.keyWordList.length, (index) {
                          return Container(
                            padding: const EdgeInsets.fromLTRB(12, 5, 6, 5),
                            decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.tileBorder)),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [

                              Flexible(child: Text(aiController.keyWordList[index]!, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 13, color: t.brandDark))),
                              const SizedBox(width: 6),

                              InkWell(onTap: () => aiController.removeKeyWord(index), child: Icon(Icons.close_rounded, size: 18, color: t.brandDark)),

                            ]),
                          );
                        })),
                      ],

                    ]),
                  ),
                  const SizedBox(height: 20),

                  AiActionButton(
                    icon: Icons.auto_awesome,
                    isLoading: aiController.isLoading,
                    onPressed: () {
                      if(aiController.keyWordList.isEmpty){
                        showCustomSnackBar('please_add_a_keyword_to_generate_food_name'.tr);
                      }else{
                        aiController.generateTitleSuggestions();
                      }
                    },
                    text: 'generate_food_name'.tr,
                  ),

                  if(aiController.isLoading) ...[
                    const SizedBox(height: 18),

                    Center(child: Shimmer(
                      duration: const Duration(seconds: 2),
                      color: t.brand,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.auto_awesome, color: t.brand),
                        const SizedBox(width: 6),

                        Text('${'generating'.tr}...', style: robotoBold.copyWith(color: t.brand)),
                      ]),
                    )),
                  ],

                  if(hasSuggestions) ...[
                    const SizedBox(height: 22),

                    Text('suggested_food_name'.tr, style: robotoBold.copyWith(fontSize: 17, color: t.text)),
                    const SizedBox(height: 10),

                    ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: aiController.titleSuggestionModel?.data?.titles?.length,
                      itemBuilder: (context, index) {

                        bool isUse = widget.nameControllerList![widget.tabController!.index].text == aiController.titleSuggestionModel!.data!.titles![index];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                          decoration: BoxDecoration(
                            color: isUse ? t.tileBg : t.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: isUse ? t.tileBorder : t.cardBorder),
                            boxShadow: isUse ? null : t.cardShadow,
                          ),
                          child: Row(children: [

                            Expanded(child: Text(
                              aiController.titleSuggestionModel?.data?.titles?[index] ?? '',
                              style: robotoMedium.copyWith(fontSize: 14.5, height: 1.3, color: t.text),
                            )),
                            const SizedBox(width: 10),

                            InkWell(
                              onTap: () {
                                widget.nameControllerList![widget.tabController!.index].text = aiController.titleSuggestionModel!.data!.titles![index];
                                Get.back();
                                Get.back();
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isUse ? t.card : t.brand,
                                  border: Border.all(color: t.brand, width: 1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(mainAxisSize: MainAxisSize.min, children: [

                                  Icon(CupertinoIcons.checkmark_alt, color: isUse ? t.brand : Colors.white, size: 16),
                                  const SizedBox(width: 4),

                                  Text(isUse ? 'used'.tr : 'use'.tr, style: robotoBold.copyWith(color: isUse ? t.brandDark : Colors.white, fontSize: 13)),

                                ]),
                              ),
                            ),

                          ]),
                        );
                      },
                    ),
                  ],

                ]),
              ),
            ),

          ]);
        }),
      ),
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
