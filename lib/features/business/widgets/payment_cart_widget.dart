import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/auth/widgets/flow_widgets.dart';
import 'package:sixam_mart_store/features/business/controllers/business_controller.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// The "continue with free trial" choice on the business-plan payment page: a card with a radio mark that turns green when chosen.
class PaymentCartWidget extends StatelessWidget {
  final String title;
  final int index;
  final Function onTap;
  const PaymentCartWidget({super.key, required this.title, required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<BusinessController>(builder: (businessController) {
      final bool selected = businessController.paymentIndex == index;

      return FlowChoiceTile(
        selected: selected,
        onTap: onTap as void Function(),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
        child: Text(title, style: robotoBold.copyWith(fontSize: 15, height: 1.3, color: selected ? t.brandDark : t.text)),
      );
    });
  }
}
