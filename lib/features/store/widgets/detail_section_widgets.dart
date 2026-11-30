import 'package:flutter/material.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/store/widgets/title_tag_widget.dart';

/// A white rounded card for the details pages: an optional bold [title], then the [children] one under the other,
/// separated by hairlines.
class DetailSectionCard extends StatelessWidget {
  final String? title;
  final List<Widget> children;
  final EdgeInsetsGeometry margin;
  const DetailSectionCard({super.key, this.title, required this.children, this.margin = const EdgeInsets.only(bottom: 12)});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: double.infinity,
      margin: margin,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if(title != null) TitleTagWidget(title: title!),
        for(int i = 0; i < children.length; i++) ...[
          if(i != 0) Divider(height: 1, thickness: 1, indent: 16, endIndent: 16, color: t.divider),
          children[i],
        ],
      ]),
    );
  }
}
