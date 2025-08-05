import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../widgets/custom_text.dart';
import '../controllers/splash_controller.dart';

class SplashView extends StatelessWidget {

  SplashView({super.key}) {
    Get.put(SplashController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const Center(
        child: CustomText(
          text: 'Iqaama',
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
