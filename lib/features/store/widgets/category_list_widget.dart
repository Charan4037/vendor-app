part of '../screens/all_items_screen.dart';

class _CategoryListWidget extends StatelessWidget {
  final StoreController storeController;
  final ScrollController categoryScrollController;
  const _CategoryListWidget({required this.storeController, required this.categoryScrollController});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    if (storeController.categoryNameList != null) {
      return ListView.builder(
        controller: categoryScrollController,
        scrollDirection: Axis.horizontal,
        itemCount: storeController.categoryNameList!.length,
        itemBuilder: (context, index) {
          final bool selected = index == storeController.categoryIndex;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => storeController.setCategory(index: index, foodType: 'all'),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: selected ? t.brand : t.card,
                    border: Border.all(color: selected ? t.brand : t.cardBorder),
                  ),
                  child: Text(index == 0 ? 'all'.tr : storeController.categoryNameList![index],
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: (selected ? robotoBold : robotoMedium).copyWith(fontSize: 13.5, color: selected ? Colors.white : t.textSecondary),
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: 5,
      itemBuilder: (_, _) => Container(
        width: 70,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: t.neutralTileBg,
          border: Border.all(color: t.neutralTileBorder),
        ),
      ),
    );
  }
}


