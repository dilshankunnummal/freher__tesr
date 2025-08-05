import 'package:get/get.dart';
import 'package:muhammed_dilshan_k/app/modules/add_property/controllers/add_property_controller.dart';

import '../../add_property/views/add_property_view.dart';

class HomeController extends GetxController {
  //TODO: Implement HomeController

  void goToAddPropertyStepOne() {
    // Put StepController and set step to 1
    final stepController = Get.put(AddPropertyController());
    stepController.goToStep(1);

    // Navigate to AddPropertyView
    Get.to(() => const AddPropertyView());
  }
}
