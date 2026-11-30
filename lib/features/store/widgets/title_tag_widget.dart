import 'package:flutter/material.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// The heading at the top of a details card: a soft green band with a green accent bar and the bold title.
class TitleTagWidget extends StatelessWidget {
  final String title;
  const TitleTagWidget({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: double.infinity,
      alignment: AlignmentDirectional.centerStart,
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
      color: t.dark ? t.brand.withValues(alpha: 0.10) : const Color(0xFFF1F9F4),
      child: Row(children: [
        Container(height: 20, width: 5, decoration: BoxDecoration(color: t.brand, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 10),
        Expanded(child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16.5, height: 1.2, color: t.text))),
      ]),
    );
  }
}
