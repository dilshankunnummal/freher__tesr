import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muhammed_dilshan_k/app/modules/add_property/steps/step_eight.dart';
import 'package:muhammed_dilshan_k/app/modules/add_property/steps/step_five.dart';
import 'package:muhammed_dilshan_k/app/modules/add_property/steps/steps_four.dart';
import 'package:muhammed_dilshan_k/app/modules/add_property/steps/steps_three.dart';
import 'package:muhammed_dilshan_k/app/modules/add_property/steps/steps_two.dart';
import 'package:muhammed_dilshan_k/app/modules/add_property/steps/step_six.dart';

import '../controllers/add_property_controller.dart';
import '../steps/step_seven.dart';
import '../steps/steps_one.dart';

class AddPropertyView extends GetView<AddPropertyController> {
  const AddPropertyView({super.key});

  Widget _getStepWidget(int step) {
    final propertyId = controller.currentPropertyId ?? '';

    switch (step) {
      case 1:
        return StepOne();
      case 2:
        return StepTwo();
      case 3:
        return StepsThree();
      case 4:
        return StepsFour(propertyId: propertyId);
      case 5:
        return StepFive(propertyId: propertyId);
      case 6:
        return StepSix(propertyId: propertyId);
      case 7:
        return StepSeven(propertyId: propertyId);
      case 8:
        return StepEight(propertyId: propertyId);
      default:
        return StepOne();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _getStepWidget(controller.currentStep.value),
          ),
        );
      }),
    );
  }
}
