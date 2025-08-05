import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:muhammed_dilshan_k/app/modules/register/controllers/register_controller.dart';
import 'package:muhammed_dilshan_k/app/utils/app_color.dart';
import 'package:muhammed_dilshan_k/app/widgets/custom_button.dart';
import 'package:muhammed_dilshan_k/app/widgets/custom_text_field.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.25,
              width: double.infinity,
              child: Image.asset(
                'assets/images/img.png',
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                "Create an account",
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textBlack,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 30),
            CustomTextField(
              label: "Email",
              hintText: "Enter your email",
              controller: controller.emailController,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 10),
            CustomTextField(
              label: "Password",
              hintText: "Enter your password",
              controller: controller.passwordController,
              obscureText: true,
            ),
            const SizedBox(height: 10),
            CustomTextField(
              label: "Confirm Password",
              hintText: "Re-enter your password",
              controller: controller.confirmPasswordController,
              obscureText: true,
            ),
            const SizedBox(height: 30),
            Obx(() {
              if (controller.errorMessage.value != null) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    controller.errorMessage.value!,
                    style: const TextStyle(color: Colors.red),
                  ),
                );
              }
              return const SizedBox.shrink();
            }),
            Obx(() {
              return controller.isLoading.value
                  ? const CircularProgressIndicator()
                  : CustomButton(
                text: "Register",
                onPressed: () async {
                  await controller.register();
                  if (controller.isRegistered.value) {
                    // Get.off(() => HomePage(token: controller.token.value!));
                    Get.snackbar(
                      "Success",
                      "Registration Successful!",
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  }
                },
              );
            }),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w300,
                    color: Colors.black,
                  ),
                  children: [
                    const TextSpan(
                        text:
                        'By creating or logging into an account you are agreeing with our '),
                    TextSpan(
                      text: 'Terms and Conditions',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: Colors.blue,
                      ),
                    ),
                    const TextSpan(text: ' and '),
                    TextSpan(
                      text: 'Privacy Policy.',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
