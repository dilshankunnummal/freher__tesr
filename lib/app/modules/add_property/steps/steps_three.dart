import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:muhammed_dilshan_k/app/modules/add_property/steps/step_five.dart';
import 'package:muhammed_dilshan_k/app/modules/add_property/steps/steps_four.dart';
import 'package:muhammed_dilshan_k/app/widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
import '../controllers/add_property_controller.dart';
import '../controllers/step_controller.dart';

class StepsThree extends StatelessWidget {
  const StepsThree({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StepController());
    final screenWidth = MediaQuery.of(context).size.width;
    final isSaving = false.obs; // Track saving state

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(screenWidth < 500 ? 16 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 16),

                  const Text(
                    'Property Type',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1F2937)),
                  ),
                  const SizedBox(height: 8),
                  Obx(
                        () => SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: controller.propertyTypes.map((type) {
                          final isSelected = controller.selectedPropertyType.value == type;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: ChoiceChip(
                              label: Text(type),
                              selected: isSelected,
                              selectedColor: const Color(0xFFB8860B),
                              backgroundColor: const Color(0xFFF9FAFB),
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : const Color(0xFF1F2937),
                              ),
                              onSelected: (selected) {
                                if (selected) controller.selectPropertyType(type);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Property Title',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1F2937)),
                  ),
                  const SizedBox(height: 8),
                  CustomTextField(
                    controller: controller.titleController,
                    hintText: "e.g. Spacious 2BR Apartment in Marina",
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Bedrooms', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            Obx(() => _buildCounterSection(
                              controller.bedrooms.value,
                              controller.decrementBedrooms,
                              controller.incrementBedrooms,
                            )),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Bathrooms', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            Obx(() => _buildCounterSection(
                              controller.bathrooms.value,
                              controller.decrementBathrooms,
                              controller.incrementBathrooms,
                            )),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Total Area',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1F2937)),
                  ),
                  const SizedBox(height: 8),
                  CustomTextField(
                    controller: controller.areaController,
                    hintText: "Enter area",
                  ),

                  const SizedBox(height: 8),

                  screenWidth < 500
                      ? Column(
                    children: [
                      _buildFloorSelector(controller),
                      const SizedBox(height: 12),
                      _buildFurnishedSwitch(controller),
                    ],
                  )
                      : Row(
                    children: [
                      Expanded(child: _buildFloorSelector(controller)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildFurnishedSwitch(controller)),
                    ],
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Property Description',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1F2937)),
                  ),
                  const SizedBox(height: 8),
                  CustomTextField(
                    controller: controller.descriptionController,
                    hintText: "Describe the property...",
                  ),

                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Step 3 of 7 - Details',
                        style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
                      ),
                      // Replace the Next button logic in StepsThree with this:
                      Obx(() => CustomButton(
                        width: 100,
                        text: isSaving.value ? "Saving..." : "Next",
                        onPressed: () async {
                          if (!_validateInputs(controller)) return;

                          try {
                            isSaving.value = true;

                            // Save property to Firestore
                            final docRef = await FirebaseFirestore.instance.collection('properties').add({
                              'propertyType': controller.selectedPropertyType.value,
                              'title': controller.titleController.text.trim(),
                              'bedrooms': controller.bedrooms.value,
                              'bathrooms': controller.bathrooms.value,
                              'area': controller.areaController.text.trim(),
                              'floorLevel': controller.selectedFloor.value,
                              'isFurnished': controller.isFurnished.value,
                              'description': controller.descriptionController.text.trim(),
                              'timestamp': FieldValue.serverTimestamp(),
                            });

                            print("Property saved with ID: ${docRef.id}");

                            // Get or create AddPropertyController and set the property ID
                            AddPropertyController addPropertyController;
                            if (Get.isRegistered<AddPropertyController>()) {
                              addPropertyController = Get.find<AddPropertyController>();
                            } else {
                              addPropertyController = Get.put(AddPropertyController());
                            }

                            // Set the property ID in the controller
                            addPropertyController.setCurrentPropertyId(docRef.id);

                            // Navigate to step 4
                            addPropertyController.goToStep(4);

                          } catch (e) {
                            print("Error saving property: $e");
                            Get.snackbar(
                              "Error",
                              "Failed to save property: $e",
                              backgroundColor: Colors.red,
                              colorText: Colors.white,
                            );
                          } finally {
                            isSaving.value = false;
                          }
                        },
                      ))
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool _validateInputs(StepController controller) {
    if (controller.selectedPropertyType.value.isEmpty) {
      Get.snackbar("Validation Error", "Please select a property type",
          backgroundColor: Colors.orange, colorText: Colors.white);
      return false;
    }
    if (controller.titleController.text.trim().isEmpty) {
      Get.snackbar("Validation Error", "Please enter property title",
          backgroundColor: Colors.orange, colorText: Colors.white);
      return false;
    }
    if (controller.bedrooms.value <= 0) {
      Get.snackbar("Validation Error", "Please select bedrooms",
          backgroundColor: Colors.orange, colorText: Colors.white);
      return false;
    }
    if (controller.bathrooms.value <= 0) {
      Get.snackbar("Validation Error", "Please select bathrooms",
          backgroundColor: Colors.orange, colorText: Colors.white);
      return false;
    }
    if (controller.areaController.text.trim().isEmpty) {
      Get.snackbar("Validation Error", "Please enter total area",
          backgroundColor: Colors.orange, colorText: Colors.white);
      return false;
    }
    if (controller.selectedFloor.value == "Select") {
      Get.snackbar("Validation Error", "Please select floor level",
          backgroundColor: Colors.orange, colorText: Colors.white);
      return false;
    }
    if (controller.descriptionController.text.trim().isEmpty) {
      Get.snackbar("Validation Error", "Please enter property description",
          backgroundColor: Colors.orange, colorText: Colors.white);
      return false;
    }
    return true;
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFF1E3A8A),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(width: 8),
        const Text(
          'iQaama',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E3A8A)),
        ),
        const Spacer(),
        const Text(
          'Property Details',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
        ),
      ],
    );
  }

  Widget _buildCounterSection(int count, VoidCallback onDecrement, VoidCallback onIncrement) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          _buildCounterButton(Icons.remove, onDecrement),
          Expanded(
            child: Center(
              child: Text(
                count.toString(),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1F2937)),
              ),
            ),
          ),
          _buildCounterButton(Icons.add, onIncrement),
        ],
      ),
    );
  }

  Widget _buildCounterButton(IconData icon, VoidCallback onPressed) {
    return SizedBox(
      width: 40,
      height: 40,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: const Color(0xFF6B7280), size: 18),
      ),
    );
  }

  Widget _buildFloorSelector(StepController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Floor Level', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Obx(
                () => DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: controller.selectedFloor.value,
                isExpanded: true,
                style: const TextStyle(fontSize: 14, color: Color(0xFF1F2937)),
                items: ['Select', 'Ground Floor', '1st Floor', '2nd Floor', '3rd Floor']
                    .map((value) => DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) controller.setFloor(value);
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFurnishedSwitch(StepController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Furnished/Unfurnished', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: [
            const Text('Unfurnished', style: TextStyle(fontSize: 14, color: Color(0xFF1F2937))),
            const Spacer(),
            Obx(
                  () => Switch(
                value: controller.isFurnished.value,
                onChanged: controller.toggleFurnished,
                activeColor: const Color(0xFF10B981),
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: const Color(0xFFD1D5DB),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
