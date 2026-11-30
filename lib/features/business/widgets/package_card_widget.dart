import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/business/domain/models/package_model.dart';
import 'package:sixam_mart_store/features/business/widgets/package_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// A plan in the sliding list of plans. The chosen (centred) one is a green card with white text, the others are white cards with
/// a thin border. Shows the plan name, the price, how many days it lasts and what it includes.
class PackageCardWidget extends StatelessWidget {
  final int? currentIndex;
  final Packages package;
  final bool fromChangePlan;
  final bool isRental;
  const PackageCardWidget({super.key, this.currentIndex, required this.package, this.fromChangePlan = false, this.isRental = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool isCommission = package.id == -1;
    final bool chosen = currentIndex != null;
    final Color titleColor = chosen ? Colors.white : t.brandDark;
    final Color mutedColor = chosen ? Colors.white.withValues(alpha: 0.8) : t.textMuted;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Container(
        height: fromChangePlan ? 480 : 420,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: chosen ? t.brand : t.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: chosen ? t.brand : t.cardBorder, width: chosen ? 1.6 : 1),
          boxShadow: chosen ? [BoxShadow(color: t.brand.withValues(alpha: 0.28), blurRadius: 16, offset: const Offset(0, 6))] : t.cardShadow,
        ),
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          /// room for the button the "change plan" sheet puts over the bottom of the card
          padding: EdgeInsets.fromLTRB(18, 24, 18, fromChangePlan ? 96 : 20),
          child: Column(children: [

            Text(
              package.packageName ?? '', textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: 18, height: 1.25, color: titleColor),
            ),
            const SizedBox(height: 10),

            FittedBox(fit: BoxFit.scaleDown, child: Text(
              isCommission ? '${package.price} %' : PriceConverterHelper.convertPrice(package.price),
              style: robotoBold.copyWith(fontSize: 32, color: chosen ? Colors.white : t.text),
            )),

            if(!isCommission) ...[
              const SizedBox(height: 6),
              Text('${package.validity} ' '${'days'.tr}', style: robotoMedium.copyWith(fontSize: 13.5, color: mutedColor)),
            ],
            const SizedBox(height: 14),

            Divider(height: 1, color: chosen ? Colors.white.withValues(alpha: 0.25) : t.divider),
            const SizedBox(height: 12),

            isCommission ? Text(
              package.description ?? '', textAlign: TextAlign.center,
              style: robotoRegular.copyWith(fontSize: 14, height: 1.45, color: mutedColor),
            ) : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              PackageWidget(title: '${isRental ? 'max_trip'.tr : 'max_order'.tr} (${package.maxOrder?.tr})', isSelect: chosen),

              PackageWidget(title: '${isRental ? 'max_vehicle'.tr : 'max_product'.tr} (${package.maxProduct?.tr})', isSelect: chosen),

              package.pos != 0 ? PackageWidget(title: 'pos'.tr, isSelect: chosen) : const SizedBox(),

              package.mobileApp != 0 ? PackageWidget(title: 'mobile_app'.tr, isSelect: chosen) : const SizedBox(),

              package.chat != 0 ? PackageWidget(title: 'chat'.tr, isSelect: chosen) : const SizedBox(),

              package.review != 0 ? PackageWidget(title: 'review'.tr, isSelect: chosen) : const SizedBox(),

              package.selfDelivery != 0 ? PackageWidget(title: 'self_delivery'.tr, isSelect: chosen) : const SizedBox(),

            ]),

          ]),
        ),
      ),
    );
  }
}
