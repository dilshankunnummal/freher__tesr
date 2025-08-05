  import 'package:flutter/material.dart';
  import 'package:get/get.dart';
  import 'package:cloud_firestore/cloud_firestore.dart';
  import 'package:muhammed_dilshan_k/app/widgets/custom_button.dart';

  import '../controllers/add_property_controller.dart';

  class StepSix extends StatefulWidget {
    final String propertyId;

    const StepSix({Key? key, required this.propertyId}) : super(key: key);

    @override
    _StepSixState createState() => _StepSixState();
  }

  class _StepSixState extends State<StepSix> {
    TextEditingController rentController = TextEditingController(text: '6,500');
    String selectedSecurityDeposit = '1 year';
    TextEditingController dateController = TextEditingController(text: '01/06/2024');
    bool electricityIncluded = true;
    bool waterIncluded = false;
    bool internetIncluded = false;
    bool maintenanceIncluded = false;
    String selectedPaymentTerm = 'Monthly';
    TextEditingController commissionController = TextEditingController();

    Future<void> _savePricingAndAvailability() async {
      final rent = rentController.text.trim();
      if (rent.isEmpty) {
        Get.snackbar('Validation Error', 'Please enter monthly rent.');
        return;
      }
      // You can add more validation here if needed

      try {
        Get.dialog(
          Center(child: CircularProgressIndicator()),
          barrierDismissible: false,
        );

        await FirebaseFirestore.instance
            .collection('properties')
            .doc(widget.propertyId)
            .set({
          'pricing': {
            'monthlyRent': rent,
            'securityDeposit': selectedSecurityDeposit,
            'availableFrom': dateController.text,
            'utilities': {
              'electricityIncluded': electricityIncluded,
              'waterIncluded': waterIncluded,
              'internetIncluded': internetIncluded,
              'maintenanceIncluded': maintenanceIncluded,
            },
            'paymentTerm': selectedPaymentTerm,
            'commission': commissionController.text.trim(),
          },
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        Get.back(); // close loading

        Get.find<AddPropertyController>().goToStep(7);
      } catch (e) {
        Get.back();
        Get.snackbar('Error', 'Failed to save data: $e');
      }
    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                // Header
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Get.back();
                      },
                      icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1F2937), size: 18),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E3A8A),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.home, color: Colors.white, size: 16),
                        ),
                        const SizedBox(width: 6),
                        const Text('iQaama', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const Spacer(),
                    const SizedBox(width: 36),
                  ],
                ),

                const SizedBox(height: 12),

                // Title
                const Text(
                  'Pricing & Availability',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 16),

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionLabel('Monthly Rent'),
                        _currencyInput(rentController),

                        _sectionLabel('Security Deposit'),
                        _chipWrap(['6 months', '1 year', '2 years', 'Flexible'], selectedSecurityDeposit, (val) {
                          setState(() => selectedSecurityDeposit = val);
                        }),

                        _sectionLabel('Available From'),
                        GestureDetector(
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );

                            if (pickedDate != null) {
                              setState(() {
                                dateController.text =
                                "${pickedDate.day.toString().padLeft(2, '0')}/${pickedDate.month.toString().padLeft(2, '0')}/${pickedDate.year}";
                              });
                            }
                          },
                          child: AbsorbPointer(
                            child: _inputField(
                              dateController,
                              icon: Icons.calendar_today_outlined,
                            ),
                          ),
                        ),


                        _sectionLabel('Utilities'),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _utilityCheckbox('Electricity Included', electricityIncluded, (v) => setState(() => electricityIncluded = v)),
                            _utilityCheckbox('Water Included', waterIncluded, (v) => setState(() => waterIncluded = v)),
                            _utilityCheckbox('Internet Included', internetIncluded, (v) => setState(() => internetIncluded = v)),
                            _utilityCheckbox('Maintenance Included', maintenanceIncluded, (v) => setState(() => maintenanceIncluded = v)),
                          ],
                        ),

                        _sectionLabel('Payment Terms'),
                        _chipWrap(['Monthly', 'Quarterly', 'Annually'], selectedPaymentTerm, (val) {
                          setState(() => selectedPaymentTerm = val);
                        }),

                        _sectionLabel('Commission'),
                        _inputField(commissionController),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),

                // Bottom Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Step 6 of 7 - Pricing', style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
                    CustomButton(
                      width: 100,
                      text: 'Next',
                      onPressed: _savePricingAndAvailability,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    Widget _sectionLabel(String text) {
      return Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 6),
        child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      );
    }

    Widget _currencyInput(TextEditingController controller) {
      return Container(
        decoration: _inputBoxDecoration(),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              color: const Color(0xFFF9FAFB),
              child: const Text('AED', style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
            ),
            Expanded(
              child: TextField(
                controller: controller,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 12)),
              ),
            ),
          ],
        ),
      );
    }

    Widget _chipWrap(List<String> options, String selected, Function(String) onSelect) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: options.map((opt) {
            final isSelected = opt == selected;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(
                  opt,
                  style: TextStyle(
                    fontSize: 13,
                    color: isSelected ? Colors.white : const Color(0xFF374151),
                  ),
                ),
                selected: isSelected,
                onSelected: (_) => onSelect(opt),
                selectedColor: const Color(0xFF1E3A8A),
                backgroundColor: const Color(0xFFF9FAFB),
                side: BorderSide(
                  color: isSelected ? const Color(0xFF1E3A8A) : const Color(0xFFE5E7EB),
                ),
              ),
            );
          }).toList(),
        ),
      );
    }

    Widget _inputField(TextEditingController controller, {IconData? icon}) {
      return Container(
        decoration: _inputBoxDecoration(),
        child: TextField(
          controller: controller,
          style: const TextStyle(fontSize: 14, height: 1.4), //
          decoration: InputDecoration(
            border: InputBorder.none,
            prefixIcon: icon != null
                ? Icon(icon, size: 18, color: const Color(0xFF6B7280))
                : null,
            prefixIconConstraints: const BoxConstraints(
              minWidth: 40,
              minHeight: 20,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      );
    }

    Widget _utilityCheckbox(String title, bool value, Function(bool) onChanged) {
      return GestureDetector(
        onTap: () => onChanged(!value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: value ? const Color(0xFF1E3A8A) : const Color(0xFFD1D5DB)),
            color: value ? const Color(0xFF1E3A8A) : Colors.white,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.check, size: 12, color: value ? Colors.white : Colors.transparent),
            const SizedBox(width: 6),
            Text(title, style: TextStyle(fontSize: 12, color: value ? Colors.white : const Color(0xFF374151))),
          ]),
        ),
      );
    }

    BoxDecoration _inputBoxDecoration() {
      return BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      );
    }
  }
