import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../widgets/custom_text.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/custom_button.dart';
import 'package:muhammed_dilshan_k/app/utils/app_color.dart';
import '../controllers/add_property_controller.dart';
import '../controllers/step_controller.dart';
import 'steps_three.dart';

class StepTwo extends StatelessWidget {
  final AddPropertyController addPropertyController = Get.find();
  final StepController controller = Get.put(StepController());

  final TextEditingController address1Controller = TextEditingController();
  final TextEditingController address2Controller = TextEditingController();
  final TextEditingController cityController = TextEditingController();

  final RxBool isSaving = false.obs;

  StepTwo({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          } else if (controller.currentPosition.value == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _showLocationDialog(context);
            });
            return _manualAddressForm(context);
          } else {
            return _locationWithMapForm(context);
          }
        }),
      ),
    );
  }

  void _showLocationDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Get Accurate Location?'),
        content: const Text(
            'Would you like to get your current accurate location using GPS? Or enter address manually?'),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              try {
                await controller.determinePosition();
              } catch (e) {
                _showErrorSnackbar("Unable to get location: $e");
              }
            },
            child: const Text('Get Location'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Enter Manually'),
          ),
        ],
      ),
    );
  }

  Widget _manualAddressForm(BuildContext context) {
    return _addressForm(
      context,
      onSave: () => _saveManualAddress(context),
    );
  }

  Widget _locationWithMapForm(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(),
            const SizedBox(height: 12),
            _accuracyInfo(),
            const SizedBox(height: 12),
            Center(
              child: CustomButton(
                text: "Use Current Location",
                onPressed: () async {
                  try {
                    await controller.determinePosition();
                  } catch (e) {
                    _showErrorSnackbar("Unable to refresh location: $e");
                  }
                },
              ),
            ),
            const SizedBox(height: 12),
            _mapWidget(),
            const SizedBox(height: 8),
            _addressForm(
              context,
              onSave: () => _saveLocationWithMap(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Column(
      children: [
        Center(
          child: CustomText(
            text: "Iqaama",
            color: AppColors.primaryBlue,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        CustomText(
          text: "Add Property Location",
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryBlue,
        ),
      ],
    );
  }

  Widget _accuracyInfo() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.blueShade,
          borderRadius: BorderRadius.circular(8),
        ),
        child: CustomText(
          text: "Accuracy: ${controller.accuracy.value.toStringAsFixed(1)} meters",
          fontSize: 16,
          color: AppColors.primaryBlue,
        ),
      ),
    );
  }

  Widget _mapWidget() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 200,
        child: GoogleMap(
          initialCameraPosition: CameraPosition(
            target: controller.currentPosition.value!,
            zoom: 16,
          ),
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          onMapCreated: controller.onMapCreated,
          markers: {
            Marker(
              markerId: const MarkerId('currentLocation'),
              position: controller.currentPosition.value!,
              infoWindow: const InfoWindow(title: "Your Location"),
            ),
          },
        ),
      ),
    );
  }

  Widget _addressForm(BuildContext context, {required VoidCallback onSave}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        CustomTextField(
          controller: address1Controller,
          label: "Address Line 1",
          hintText: "Enter address line 1",
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: address2Controller,
          label: "Address Line 2",
          hintText: "Enter address line 2",
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: cityController,
          label: "City",
          hintText: "Enter city",
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomText(
              text: "Step 2 of 7 - Location",
              fontSize: 14,
              color: AppColors.primaryBlue,
            ),
            Obx(() => SizedBox(
              height: 40,
              child: CustomButton(
                  width: 100,
                  text: isSaving.value ? "Saving..." : "Next",
                  onPressed: () {
                    if (!isSaving.value) {
                      onSave();
                    }
                  }
              ),
            )),
          ],
        ),
      ],
    );
  }

  bool _validateForm() {
    if (address1Controller.text.trim().isEmpty) {
      _showErrorSnackbar("Please enter Address Line 1");
      return false;
    }
    if (cityController.text.trim().isEmpty) {
      _showErrorSnackbar("Please enter City");
      return false;
    }
    return true;
  }

  Future<void> _saveManualAddress(BuildContext context) async {
    if (!_validateForm()) return;

    try {
      isSaving.value = true;

      final docRef = await FirebaseFirestore.instance.collection('properties').add({
        'addressLine1': address1Controller.text.trim(),
        'addressLine2': address2Controller.text.trim(),
        'city': cityController.text.trim(),
        'latitude': null,
        'longitude': null,
        'accuracy': null,
        'timestamp': FieldValue.serverTimestamp(),
      });

      final newPropertyId = docRef.id;

      // Navigate to StepsThree passing newPropertyId internally
      Get.to(() => StepsThree());
    } catch (e) {
      _showErrorSnackbar("Failed to save property: $e");
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> _saveLocationWithMap(BuildContext context) async {
    if (!_validateForm()) return;

    final pos = controller.currentPosition.value;
    if (pos == null) {
      _showErrorSnackbar("No GPS location found. Try again.");
      return;
    }

    try {
      isSaving.value = true;

      // Create new property doc with geolocation info
      final docRef = await FirebaseFirestore.instance.collection('properties').add({
        'addressLine1': address1Controller.text.trim(),
        'addressLine2': address2Controller.text.trim(),
        'city': cityController.text.trim(),
        'latitude': pos.latitude,
        'longitude': pos.longitude,
        'accuracy': controller.accuracy.value,
        'timestamp': FieldValue.serverTimestamp(),
      });

      final newPropertyId = docRef.id;

      // Navigate to StepsThree with this newPropertyId
      Get.to(() => StepsThree());
    } catch (e) {
      _showErrorSnackbar("Failed to save property: $e");
    } finally {
      isSaving.value = false;
    }
  }

  void _showErrorSnackbar(String message) {
    Get.snackbar(
      "Error",
      message,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
