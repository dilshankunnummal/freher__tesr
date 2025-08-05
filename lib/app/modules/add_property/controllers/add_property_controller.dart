import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:muhammed_dilshan_k/app/modules/add_property/steps/step_five.dart';
import 'package:muhammed_dilshan_k/app/modules/add_property/steps/steps_four.dart';

import '../steps/step_seven.dart';
import '../steps/step_six.dart';

class AddPropertyController extends GetxController {
  var currentStep = 1.obs;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Store the current property ID
  String? currentPropertyId;

  // Store property data
  Map<String, dynamic> propertyData = {};

  void nextStep() {
    if (currentStep < 8) {
      currentStep++;
      _navigateToStep(currentStep.value);
    }
    update();
  }

  void prevStep() {
    if (currentStep > 1) {
      currentStep--;
      _navigateToStep(currentStep.value);
    }
    update();
  }

  void goToStep(int step) {
    if (step >= 1 && step <= 8) {
      currentStep.value = step; // Fix: Don't create new obs, just set value
      _navigateToStep(step);
      update();
    }
  }

  // Method to set property ID when created in Step 3
  void setCurrentPropertyId(String id) {
    currentPropertyId = id;
    fetchPropertyDetails();
    update();
  }

  void fetchPropertyDetails() {
    if (currentPropertyId == null || currentPropertyId!.isEmpty) return;

    _firestore.collection('properties').doc(currentPropertyId).snapshots().listen((doc) {
      if (doc.exists) {
        propertyData = doc.data() ?? {};
        update();
      }
    });
  }

  // Private method to handle navigation
  void _navigateToStep(int step) {
    switch (step) {
      case 4:
        Get.to(() => StepsFour(propertyId: currentPropertyId ?? ''));
        break;
      case 5:
        Get.to(() => StepFive(propertyId: currentPropertyId ?? ''));
        break;
      case 6:
        Get.to(() => StepSix(propertyId: currentPropertyId ?? ''));
        break;
      case 7:
        Get.to(() => StepSeven(propertyId: currentPropertyId ?? ''));
        break;
      case 8:
      // Add your final step widget here
      // Get.to(() => StepEight(propertyId: currentPropertyId ?? ''));
        break;
      default:
        break;
    }
  }

  @override
  void onClose() {
    // Clean up when controller is disposed
    super.onClose();
  }
}