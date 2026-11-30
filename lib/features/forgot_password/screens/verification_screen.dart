import 'dart:async';
import 'package:sixam_mart_store/features/forgot_password/controllers/forgot_password_controller.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/features/auth/widgets/flow_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_snackbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class VerificationScreen extends StatefulWidget {
  final String? email;
  const VerificationScreen({super.key, required this.email});

  @override
  VerificationScreenState createState() => VerificationScreenState();
}

class VerificationScreenState extends State<VerificationScreen> {
  Timer? _timer;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();

    _startTimer();
  }

  void _startTimer() {
    _seconds = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _seconds = _seconds - 1;
      if(_seconds == 0) {
        timer.cancel();
        _timer?.cancel();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    super.dispose();

    _timer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: 'otp_verification'.tr),
      body: SafeArea(child: Center(child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: GetBuilder<ForgotPasswordController>(builder: (forgotPasswordController) {
          return Column(children: [

            FlowCard(
              radius: 20,
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: Column(children: [

                const FlowIconTile(icon: Icons.mark_email_read_outlined, size: 68, round: true),
                const SizedBox(height: 16),

                Get.find<SplashController>().configModel!.demo! ? Text(
                  'for_demo_purpose'.tr, textAlign: TextAlign.center, style: robotoMedium.copyWith(fontSize: 15, color: t.textSecondary),
                ) : Text.rich(
                  textAlign: TextAlign.center,
                  TextSpan(children: [
                    TextSpan(text: 'enter_the_verification_sent_to'.tr, style: robotoRegular.copyWith(fontSize: 15, height: 1.45, color: t.textMuted)),
                    TextSpan(text: ' ${widget.email}', style: robotoBold.copyWith(fontSize: 15, height: 1.45, color: t.text)),
                  ]),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 26),
                  child: PinCodeTextField(
                    length: 4,
                    appContext: context,
                    keyboardType: TextInputType.number,
                    animationType: AnimationType.slide,
                    pinTheme: PinTheme(
                      shape: PinCodeFieldShape.box,
                      fieldHeight: 60,
                      fieldWidth: 54,
                      borderWidth: 1,
                      activeBorderWidth: 1.6,
                      selectedBorderWidth: 1.6,
                      inactiveBorderWidth: 1,
                      borderRadius: BorderRadius.circular(14),
                      selectedColor: t.brand,
                      selectedFillColor: t.card,
                      inactiveFillColor: t.neutralTileBg,
                      inactiveColor: t.neutralTileBorder,
                      activeColor: t.brand,
                      activeFillColor: t.tileBg,
                    ),
                    textStyle: robotoBold.copyWith(fontSize: 22, color: t.text),
                    animationDuration: const Duration(milliseconds: 300),
                    backgroundColor: Colors.transparent,
                    enableActiveFill: true,
                    onChanged: forgotPasswordController.updateVerificationCode,
                    beforeTextPaste: (text) => true,
                  ),
                ),

                Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Text(
                    'did_not_receive_the_code'.tr,
                    style: robotoRegular.copyWith(fontSize: 14, color: t.textMuted),
                  ),
                  TextButton(
                    onPressed: _seconds < 1 ? () {
                      forgotPasswordController.forgetPassword(widget.email).then((value) {
                        if (value.isSuccess) {
                          _startTimer();
                          showCustomSnackBar('resend_code_successful'.tr, isError: false);
                        } else {
                          showCustomSnackBar(value.message);
                        }
                      });
                    } : null,
                    child: Text('${'resend'.tr}${_seconds > 0 ? ' ($_seconds)' : ''}', style: robotoBold.copyWith(fontSize: 14)),
                  ),
                ]),

              ]),
            ),

            forgotPasswordController.verificationCode.length == 4 ? const SizedBox(height: 20) : const SizedBox.shrink(),

            forgotPasswordController.verificationCode.length == 4 ? !forgotPasswordController.isLoading ? CustomButtonWidget(
              buttonText: 'verify'.tr,
              onPressed: () {
                forgotPasswordController.verifyToken(widget.email).then((value) {
                  if(value.isSuccess) {
                    Get.toNamed(RouteHelper.getResetPasswordRoute(widget.email, forgotPasswordController.verificationCode, 'reset-password'));
                  }else {
                    showCustomSnackBar(value.message);
                  }
                });
              },
            ) : Center(child: CircularProgressIndicator(color: t.brand)) : const SizedBox.shrink(),

          ]);
        })),
      ))),
    );
  }
}
