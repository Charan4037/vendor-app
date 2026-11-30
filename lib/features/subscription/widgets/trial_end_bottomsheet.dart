import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/auth/widgets/flow_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

class TrialEndBottomSheet extends StatelessWidget {
  final bool isTrial;
  const TrialEndBottomSheet({super.key, this.isTrial = true});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return FlowSheet(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: SafeArea(top: false, child: Column(mainAxisSize: MainAxisSize.min, children: [

          Image.asset(Images.trial, width: 140),
          const SizedBox(height: 16),

          Text(
            isTrial ? 'your_free_trial_has_been_ended'.tr : 'your_package_is_expired'.tr,
            textAlign: TextAlign.center,
            style: robotoBold.copyWith(fontSize: 20, height: 1.25, color: t.text),
          ),
          const SizedBox(height: 10),

          Text(
            isTrial ? 'purchase_subscription_message'.tr : 'renew_or_change_your_subscription_plan_to_unblock_the_access_to_service'.tr,
            textAlign: TextAlign.center,
            style: robotoRegular.copyWith(fontSize: 14.5, height: 1.5, color: t.textMuted),
          ),
          const SizedBox(height: 20),

          FlowButton(
            label: 'choose_plan'.tr,
            onPressed: () => Get.toNamed(RouteHelper.getMySubscriptionRoute()),
          ),
          const SizedBox(height: 16),

          Container(
            decoration: BoxDecoration(
              color: t.danger.withValues(alpha: t.dark ? 0.16 : 0.07),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: t.dangerBorder),
            ),
            padding: const EdgeInsets.all(14),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(CupertinoIcons.news, color: t.danger),
              const SizedBox(width: 12),

              Flexible(
                child: Text(
                  'all_access_to_service_has_been_blocked_due_to_no_active_subscription'.tr, textAlign: TextAlign.start,
                  style: robotoMedium.copyWith(fontSize: 14, height: 1.4, color: t.danger),
                ),
              ),
            ]),
          ),

        ])),
      ),
    );
  }
}
