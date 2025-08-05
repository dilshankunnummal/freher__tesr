import 'package:get/get.dart';
import 'package:muhammed_dilshan_k/app/modules/home/views/home_view.dart';
import 'package:muhammed_dilshan_k/app/modules/login/bindings/login_binding.dart';
import 'package:muhammed_dilshan_k/app/modules/login/views/login_view.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    Future.delayed(const Duration(seconds: 2), () => _navigate());
  }

  void _navigate() {
    Get.offAll(() => LoginView(), binding: LoginBinding());
  }
}
