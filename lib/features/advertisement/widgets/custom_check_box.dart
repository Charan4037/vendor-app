import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

class CustomCheckBox extends StatelessWidget {
  final String title;
  final Function()? onTap;
  final bool? value;
  const CustomCheckBox({super.key, required this.title, this.onTap, this.value});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: 24, height: 24,
            child: Checkbox(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              activeColor: Theme.of(context).colorScheme.primary,
              value: value,
              side: BorderSide(width: 1.5, color: t.chevron),
              onChanged: (bool? isActive) => onTap!(),
            ),
          ),
          const SizedBox(width: 10),

          Flexible(child: Text(title.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: (value! ? robotoBold : robotoMedium).copyWith(fontSize: 14.5, color: value! ? t.text : t.textSecondary))),
        ]),
      ),
    );
  }
}
