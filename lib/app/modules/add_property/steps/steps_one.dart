import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:muhammed_dilshan_k/app/modules/add_property/steps/steps_two.dart';
import 'package:muhammed_dilshan_k/app/utils/app_color.dart';
import 'package:muhammed_dilshan_k/app/widgets/custom_button.dart';
import '../../../widgets/custom_text.dart';

class StepOne extends StatelessWidget {
  const StepOne({Key? key}) : super(key: key);

  Future<void> _startAddingProperty(BuildContext context) async {
    try {
      final docRef =
      await FirebaseFirestore.instance.collection('properties').add({
        'createdAt': FieldValue.serverTimestamp(),
      });
      final propertyId = docRef.id;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => StepTwo(),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to start adding property: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenPadding = MediaQuery.of(context).size.width > 600 ? 32.0 : 16.0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(screenPadding),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CustomText(
                          text: "Iqaama",
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                        const SizedBox(height: 20),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.blueShade,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(Icons.home_outlined,
                                  size: 80, color: AppColors.primaryBlue),
                              const SizedBox(height: 20),
                              const CustomText(
                                text: "Add New Property",
                                fontSize: 24,
                                color: AppColors.primaryBlue,
                                fontWeight: FontWeight.bold,
                              ),
                              const SizedBox(height: 6),
                              const Align(
                                alignment: Alignment.center,
                                child: CustomText(
                                  text:
                                  "Exact location can be added through mobile phone for GPS accuracy",
                                  fontSize: 14,
                                  color: AppColors.primaryBlue,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 15),
                              CustomButton(
                                text: 'Start Adding Property',
                                onPressed: () =>
                                    _startAddingProperty(context),
                              ),
                              const SizedBox(height: 10),
                              const CustomText(
                                text: "Step 1 of 7",
                                fontSize: 14,
                                color: AppColors.primaryBlue,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.blueShade,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              CustomText(
                                text: "Quick Tips",
                                color: AppColors.primaryBlue,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              SizedBox(height: 8),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("• ", style: TextStyle(fontSize: 14)),
                                  Expanded(
                                    child: CustomText(
                                      text: "Have your property photos ready",
                                      fontSize: 14,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("• ", style: TextStyle(fontSize: 14)),
                                  Expanded(
                                    child: CustomText(
                                      text: "Ensure GPS enabled",
                                      fontSize: 14,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
