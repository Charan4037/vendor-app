import 'package:flutter/material.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// One line of a details card: a muted label on the left, the value on the right.
class InformationTextWidget extends StatelessWidget {
  final String title;
  final String value;
  const InformationTextWidget({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          flex: 4,
          child: Text(title, style: robotoRegular.copyWith(fontSize: 13.5, height: 1.3, color: t.textMuted)),
        ),
        const SizedBox(width: 12),

        Expanded(
          flex: 6,
          child: Text(value, textAlign: TextAlign.end, style: robotoBold.copyWith(fontSize: 14, height: 1.3, color: t.text)),
        ),
      ]),
    );
  }
}
