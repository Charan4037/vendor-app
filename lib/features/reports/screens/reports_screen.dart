import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/reports/widgets/report_card_widget.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: 'reports'.tr),

      body: GetBuilder<ProfileController>(builder: (profileController) {
        final bool canSeeEarnings = profileController.modulePermission!.expenseReport!;
        final bool canSeeTax = profileController.modulePermission!.vatReport!;

        final List<Widget> cards = [
          if(canSeeEarnings) ReportCardWidget(
            title: 'earning_report'.tr, subtitle: 'revenue_overview'.tr,
            icon: Icons.trending_up_rounded, tone: ReportTone.green,
            onTap: () => Get.toNamed(RouteHelper.getEarningRoute()),
          ),
          if(canSeeEarnings) ReportCardWidget(
            title: 'expense_report'.tr, subtitle: 'view_and_track_your_business_expenses_in_detail'.tr,
            icon: Icons.receipt_long_rounded, tone: ReportTone.amber,
            onTap: () => Get.toNamed(RouteHelper.getExpenseRoute()),
          ),
          if(canSeeTax) ReportCardWidget(
            title: 'tax_report'.tr, subtitle: 'view_detailed_tax_calculations_and_payment_records'.tr,
            icon: Icons.percent_rounded, tone: ReportTone.blue,
            onTap: () => Get.toNamed(RouteHelper.getTaxReportRoute()),
          ),
        ];

        return Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            itemCount: cards.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, index) => cards[index],
          ),
        ));
      }),
    );
  }
}
