import 'package:sixam_mart_store/features/auth/widgets/flow_widgets.dart';
import 'package:sixam_mart_store/features/forgot_password/controllers/forgot_password_controller.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_text_field_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgetPassScreen extends StatefulWidget {
  const ForgetPassScreen({super.key});

  @override
  State<ForgetPassScreen> createState() => _ForgetPassScreenState();
}

class _ForgetPassScreenState extends State<ForgetPassScreen> {
  final TextEditingController _emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: 'forgot_password'.tr),
      body: SafeArea(child: Center(child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(children: [

          FlowCard(
            radius: 20,
            padding: const EdgeInsets.fromLTRB(18, 24, 18, 22),
            child: Column(children: [

              const FlowIconTile(icon: Icons.lock_reset_rounded, size: 68, round: true),
              const SizedBox(height: 16),

              Text('please_enter_email'.tr, style: robotoMedium.copyWith(fontSize: 15, height: 1.45, color: t.textSecondary), textAlign: TextAlign.center),
              const SizedBox(height: 24),

              CustomTextFieldWidget(
                controller: _emailController,
                inputType: TextInputType.emailAddress,
                inputAction: TextInputAction.done,
                hintText: 'enter_email'.tr,
                labelText: 'email'.tr,
                prefixImage: Images.mail,
                onSubmit: (text) => GetPlatform.isWeb ? _forgetPass() : null,
              ),

            ]),
          ),
          const SizedBox(height: 20),

          GetBuilder<ForgotPasswordController>(builder: (forgotPasswordController) {
            return CustomButtonWidget(
              isLoading: forgotPasswordController.isLoading,
              buttonText: 'next'.tr,
              onPressed: () => _forgetPass(),
            );
          }),

        ])),
      ))),
    );
  }

  void _forgetPass() {
    String email = _emailController.text.trim();
    if (email.isEmpty) {
      showCustomSnackBar('enter_email_address'.tr);
    }else if (!GetUtils.isEmail(email)) {
      showCustomSnackBar('enter_a_valid_email_address'.tr);
    }else {
      Get.find<ForgotPasswordController>().forgetPassword(email).then((status) async {
        if (status.isSuccess) {
          Get.toNamed(RouteHelper.getVerificationRoute(email));
        }else {
          showCustomSnackBar(status.message);
        }
      });
    }
  }
}
