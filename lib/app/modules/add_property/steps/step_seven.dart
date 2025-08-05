import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:muhammed_dilshan_k/app/utils/app_color.dart';

import '../../../widgets/custom_text.dart';
import '../controllers/add_property_controller.dart';
import 'step_eight.dart';

class StepSeven extends StatefulWidget {
  final String propertyId;

  const StepSeven({Key? key, required this.propertyId}) : super(key: key);

  @override
  State<StepSeven> createState() => _StepSevenState();
}

class _StepSevenState extends State<StepSeven> {
  final RxBool isLoading = true.obs;
  final RxBool isPublishing = false.obs;
  final RxBool agreedToTerms = false.obs;
  final RxMap<String, dynamic> propertyData = <String, dynamic>{}.obs;

  @override
  void initState() {
    super.initState();
    _loadPropertyData();
  }

  Future<void> _loadPropertyData() async {
    try {
      isLoading.value = true;
      final doc = await FirebaseFirestore.instance
          .collection('properties')
          .doc(widget.propertyId)
          .get();

      if (doc.exists) {
        propertyData.value = doc.data() ?? {};
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load property data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _publishProperty() async {
    if (!agreedToTerms.value) {
      Get.snackbar('Agreement Required', 'Please agree to iQaama\'s listing terms');
      return;
    }

    try {
      isPublishing.value = true;

      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      await FirebaseFirestore.instance
          .collection('properties')
          .doc(widget.propertyId)
          .set({
        'status': 'published',
        'publishedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      Get.back(); // Close loading dialog

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => StepEight(propertyId: widget.propertyId),
        ),
      );
    } catch (e) {
      Get.back(); // Close loading dialog
      Get.snackbar('Error', 'Failed to publish property: $e');
    } finally {
      isPublishing.value = false;
    }
  }

  String _formatAvailableDate(dynamic date) {
    if (date == null) return '';

    try {
      if (date is Timestamp) {
        return DateFormat('MMM d, yyyy').format(date.toDate());
      } else if (date is String) {
        DateTime parsedDate = DateFormat('dd/MM/yyyy').parse(date);
        return DateFormat('MMM d, yyyy').format(parsedDate);
      }
    } catch (e) {
      return date.toString();
    }
    return '';
  }

  Widget _buildSectionHeaderInsideContainer(String title, String actionText, VoidCallback onEditTap) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomText(
            text: title,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1F2937),
          ),
          GestureDetector(
            onTap: onEditTap,
            child: CustomText(
              text: actionText,
              fontSize: 14,
              color: AppColors.primaryBlue,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmenityChip(String label) {
    IconData getAmenityIcon(String amenity) {
      switch (amenity.toLowerCase()) {
        case 'parking':
          return Icons.directions_car;
        case 'pool':
        case 'swimming pool':
          return Icons.pool;
        case 'gym':
        case 'gym/fitness center':
          return Icons.fitness_center;
        case 'ac/wifi':
        case 'ac conditioning':
          return Icons.ac_unit;
        case 'internet/wifi':
        case 'wifi':
          return Icons.wifi;
        default:
          return Icons.check;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            getAmenityIcon(label),
            size: 14,
            color: const Color(0xFF6B7280),
          ),
          const SizedBox(width: 4),
          CustomText(
            text: label,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF6B7280),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Obx(() {
          if (isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (propertyData.isEmpty) {
            return const Center(child: CustomText(text: 'No property data found'));
          }

          final data = propertyData.value;
          final pricing = data['pricing'] ?? {};
          final amenities = List<String>.from(data['amenities'] ?? []);
          final photoUrls = List<String>.from(data['photoUrls'] ?? []);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    CustomText(
                      text: 'iQaama',
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1F2937),
                    ),
                  ],
                ),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: CustomText(
                    text: 'Review & Confirm',
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Property Overview
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FA),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionHeaderInsideContainer(
                                'Property Overview',
                                'Edit',
                                    () {
                                  // Edit property overview handler
                                },
                              ),
                              const SizedBox(height: 6),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 7,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        CustomText(
                                          text: data['title'] ?? '',
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF1F2937),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        CustomText(
                                          text: '${data['addressLine1'] ?? ''}${data['addressLine1'] != null && data['city'] != null ? ', ' : ''}${data['city'] ?? ''}',
                                          fontSize: 14,
                                          color: const Color(0xFF6B7280),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 6),
                                        CustomText(
                                          text: pricing['monthlyRent'] != null ? 'AED ${pricing['monthlyRent']}/month' : '',
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(0xFF1F2937),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    flex: 3,
                                    child: Container(
                                      height: 90,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: const Color(0xFFE5E7EB)),
                                        color: const Color(0xFFE5E7EB),
                                      ),
                                      child: const Center(
                                        child: Icon(
                                          Icons.map,
                                          size: 40,
                                          color: Color(0xFF1E3A8A),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Photo Gallery with horizontal scrolling images
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FA),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionHeaderInsideContainer(
                                'Photo Gallery',
                                'Edit',
                                    () {
                                  // Edit photos handler
                                },
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 60,
                                child: photoUrls.isNotEmpty
                                    ? ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: photoUrls.length,
                                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                                  itemBuilder: (context, index) {
                                    return ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        photoUrls[index],
                                        width: 60,
                                        height: 60,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            width: 60,
                                            height: 60,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE5E7EB),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: const Icon(Icons.image, color: Color(0xFF9CA3AF)),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                )
                                    : Row(
                                  children: List.generate(3, (index) {
                                    return Padding(
                                      padding: EdgeInsets.only(right: index < 2 ? 8 : 0),
                                      child: Container(
                                        width: 60,
                                        height: 60,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE5E7EB),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Icon(Icons.image, color: Color(0xFF9CA3AF)),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Amenities chips container
                        Container(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FA),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionHeaderInsideContainer(
                                'Amenities',
                                'Edit',
                                    () {
                                  // Edit amenities handler
                                },
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: amenities.isNotEmpty
                                    ? amenities.map((amenity) => _buildAmenityChip(amenity)).toList()
                                    : [
                                  _buildAmenityChip('Parking'),
                                  _buildAmenityChip('Pool'),
                                  _buildAmenityChip('Gym'),
                                  _buildAmenityChip('AC/WiFi'),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Lease Terms container
                        Container(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FA),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionHeaderInsideContainer(
                                'Lease Terms',
                                'Edit',
                                    () {
                                  // Edit lease terms handler
                                },
                              ),
                              const SizedBox(height: 12),
                              if (pricing.isNotEmpty) ...[
                                Row(
                                  children: [
                                    CustomText(
                                      text: pricing['securityDeposit'] ?? '',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF1F2937),
                                    ),
                                    const SizedBox(width: 20),
                                    const CustomText(
                                      text: 'Security Deposit',
                                      fontSize: 14,
                                      color: Color(0xFF6B7280),
                                    ),
                                    const Spacer(),
                                    CustomText(
                                      text: pricing['securityDepositValue'] != null
                                          ? 'AED ${pricing['securityDepositValue']}'
                                          : '',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF1F2937),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                CustomText(
                                  text: 'Available from: ${_formatAvailableDate(pricing['availableFrom'])}',
                                  fontSize: 14,
                                  color: const Color(0xFF6B7280),
                                ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Terms agreement checkbox row
                        Obx(() => Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: Checkbox(
                                value: agreedToTerms.value,
                                onChanged: (bool? value) {
                                  agreedToTerms.value = value ?? false;
                                },
                                activeColor: const Color(0xFF1E3A8A),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: CustomText(
                                text: 'I agree to iQaama\'s listing terms',
                                fontSize: 14,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        )),

                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom publish button and step count
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const CustomText(
                      text: 'Step 7 of 7 - Review',
                      fontSize: 14,
                      color: Color(0xFF6B7280),
                    ),
                    Obx(() => SizedBox(
                      width: 150,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD4AF37),
                          foregroundColor: const Color(0xFF1F2937),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        onPressed: isPublishing.value ? null : _publishProperty,
                        child: CustomText(
                          text: isPublishing.value ? 'Publishing...' : 'Publish Property',
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    )),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
