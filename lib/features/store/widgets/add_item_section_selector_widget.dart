import 'package:flutter/material.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// The steps of the item form (General Info / Price & Variation / Other Setup) as one switch in a soft pill. All the
/// steps are always visible (none is cut off at the edge), and the raised white chip slides to the chosen one.
class AddItemSectionSelectorWidget extends StatelessWidget {
  final List<String> sectionTitles;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const AddItemSectionSelectorWidget({
    super.key,
    required this.sectionTitles,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final int n = sectionTitles.length;

    return Container(
      height: 52, padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: t.segmentTrack, borderRadius: BorderRadius.circular(18)),
      child: Stack(children: [

        /// the chip under the chosen step
        AnimatedAlign(
          duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic,
          alignment: Alignment(n < 2 ? 0 : -1 + 2 * selectedIndex / (n - 1), 0),
          child: FractionallySizedBox(
            widthFactor: 1 / n, heightFactor: 1,
            child: Container(
              decoration: BoxDecoration(
                color: t.brand, borderRadius: BorderRadius.circular(14),
                boxShadow: t.segmentChipShadow,
              ),
            ),
          ),
        ),

        Row(children: [
          for(int i = 0; i < n; i++)
            Expanded(child: Semantics(
              button: true, selected: i == selectedIndex, label: sectionTitles[i],
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(i),
                child: Center(child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 220),
                      style: (i == selectedIndex ? robotoBold : robotoMedium).copyWith(fontSize: 14, color: i == selectedIndex ? Colors.white : t.textSecondary),
                      child: Text(sectionTitles[i], maxLines: 1),
                    ),
                  ),
                )),
              ),
            )),
        ]),

      ]),
    );
  }
}
