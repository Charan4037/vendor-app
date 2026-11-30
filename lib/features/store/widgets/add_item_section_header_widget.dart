import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart_store/common/widgets/custom_ink_well_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';

class AddItemSectionHeaderWidget extends StatelessWidget {
  final String title;
  final String? subTitle;
  final bool isRequired;
  final String? requiredText;
  final String actionText;
  final VoidCallback? onTap;
  final bool isLoading;
  final bool showAction;
  final IconData actionIcon;
  final Color actionColor;
  final Widget child;

  const AddItemSectionHeaderWidget({
    super.key,
    required this.title,
    this.subTitle,
    this.isRequired = false,
    this.requiredText,
    this.actionText = 'Generate',
    this.onTap,
    this.isLoading = false,
    this.showAction = false,
    this.actionIcon = Icons.auto_awesome,
    this.actionColor = Colors.blue,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [

        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text.rich(
              TextSpan(
                text: title,
                children: isRequired ? [
                  TextSpan(
                    text: ' ${requiredText ?? '*'}',
                    style: robotoBold.copyWith(color: Theme.of(context).colorScheme.error, fontSize: Dimensions.fontSizeSmall),
                  ),
                ] : null,
              ),
              style: robotoBold.copyWith(fontSize: 16.5, height: 1.25, color: t.text),
            ),
            if(subTitle != null) ...[
              const SizedBox(height: 3),
              Text(subTitle!, style: robotoRegular.copyWith(fontSize: 13, height: 1.35, color: t.textMuted)),
            ],
          ])),

          /// the AI "Generate" button, as a small soft pill
          if(showAction) ...[
            const SizedBox(width: Dimensions.paddingSizeSmall),
            CustomInkWellWidget(
              radius: 20,
              onTap: onTap ?? () {},
              highlightColor: Colors.transparent,
              child: Shimmer(
                enabled: isLoading,
                color: actionColor,
                duration: const Duration(seconds: 2),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(
                    color: actionColor.withValues(alpha: t.dark ? 0.18 : 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: actionColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(actionIcon, size: 14, color: actionColor),
                    const SizedBox(width: 5),
                    Text(isLoading ? 'Generating' : actionText, style: robotoBold.copyWith(fontSize: 12.5, color: actionColor)),
                  ]),
                ),
              ),
            ),
          ],

        ]),
        const SizedBox(height: 16),

        child,
      ],
    );
  }
}

class AiGenerateWrapper extends StatelessWidget {
  final String? title;
  final String actionText;
  final VoidCallback? onTap;
  final bool isLoading;
  final bool showAction;
  final IconData actionIcon;
  final Color actionColor;
  final Widget child;

  const AiGenerateWrapper({
    super.key,
    this.title,
    this.actionText = 'Generate',
    this.onTap,
    this.isLoading = false,
    this.showAction = true,
    this.actionIcon = Icons.auto_awesome,
    this.actionColor = Colors.blue,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
       if(title != null || showAction) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title??'',
                            style: robotoSemiBold.copyWith(
                              fontSize: Dimensions.fontSizeLarge,
                            ),
                          ),
                        ),

                        if(showAction) ...[
                          const SizedBox(width: Dimensions.paddingSizeSmall),
                          CustomInkWellWidget(
                            radius: Dimensions.radiusDefault,
                            onTap: onTap ?? () {},
                            highlightColor: Colors.transparent,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Shimmer(
                                  enabled: isLoading,
                                  color: Colors.blue,
                                  duration: Duration(seconds: 2),
                                  child: Row(
                                    children: [
                                      Icon(
                                        actionIcon,
                                        size: Dimensions.fontSizeSmall,
                                        color: actionColor,
                                      ),
                                      const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                                      Text(
                                        isLoading ? 'Generating' : actionText,
                                        style: robotoMedium.copyWith(
                                          fontSize: Dimensions.fontSizeSmall,
                                          color: actionColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: Dimensions.paddingSizeSmall,),
        ],

        child,
      ],
    );
  }
}
