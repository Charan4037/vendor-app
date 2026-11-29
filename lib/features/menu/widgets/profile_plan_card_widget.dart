import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/stroke_icon_widget.dart';
import 'package:sixam_mart_store/features/menu/domain/models/menu_model.dart';
import 'package:sixam_mart_store/features/menu/helper/menu_action_helper.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_icons.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// "My business plan" - the dark card with a gold crown and a gold "Manage" pill.
class ProfilePlanCardWidget extends StatelessWidget {
  /// e.g. "Premium · renews 12 Dec 2026" or "Commission based".
  final String subtitle;
  const ProfilePlanCardWidget({super.key, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Semantics(
      button: true, label: 'my_business_plan'.tr,
      /// The background is a plain Container so it is drawn INSIDE the scrolling list and moves with its
      /// text. (Flutter's `Ink` paints it on a layer outside the list, which lags behind while scrolling.)
      child: Container(
        decoration: BoxDecoration(color: t.planCard, borderRadius: BorderRadius.circular(18)),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => MenuActionHelper.open(MenuModel(icon: '', title: 'my_business_plan'.tr, route: RouteHelper.getMySubscriptionRoute())),
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [

            Container(
              height: 44, width: 44,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
              child: Center(child: StrokeIconWidget(ProfileIcons.crown, size: 22, color: t.planAccent, strokeWidth: 1.8)),
            ),
            const SizedBox(width: 14),

            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('my_business_plan'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15, color: Colors.white)),
                if(subtitle.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 13, color: t.planSubtitle)),
                ],
              ]),
            ),
            const SizedBox(width: 14),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(color: t.planAccent, borderRadius: BorderRadius.circular(16)),
              child: Text('manage'.tr, maxLines: 1, style: robotoBold.copyWith(fontSize: 13, color: const Color(0xFF14201A))),
            ),

              ]),
            ),
          ),
        ),
      ),
    );
  }
}
