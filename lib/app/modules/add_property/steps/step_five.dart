import 'dart:io';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:muhammed_dilshan_k/app/utils/app_color.dart';
import '../../../widgets/custom_text.dart';
import '../controllers/add_property_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StepFive extends StatefulWidget {
  final String propertyId;

  const StepFive({Key? key, required this.propertyId}) : super(key: key);

  @override
  _StepFiveState createState() => _StepFiveState();
}

class _StepFiveState extends State<StepFive> {
  final ImagePicker _picker = ImagePicker();
  final CloudinaryPublic cloudinary = CloudinaryPublic('dls5vxo49', 'story_upload', cache: false);

  List<XFile> photoFiles = [];
  List<String> uploadedPhotoUrls = [];
  int maxPhotos = 10;

  Future<void> _pickImage(ImageSource source) async {
    if (source == ImageSource.camera) {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.camera, maxWidth: 800);
      if (pickedFile != null && photoFiles.length < maxPhotos) {
        setState(() => photoFiles.add(pickedFile));
      }
    } else {
      final List<XFile>? pickedFiles = await _picker.pickMultiImage(maxWidth: 800);
      if (pickedFiles != null && pickedFiles.isNotEmpty) {
        final availableSlots = maxPhotos - photoFiles.length;
        setState(() => photoFiles.addAll(pickedFiles.take(availableSlots)));
      }
    }
  }

  Future<bool> _uploadAllPhotos() async {
    if (photoFiles.isEmpty) {
      Get.snackbar('No Photos', 'Please add photos before uploading.');
      return false;
    }
    try {
      Get.dialog(const Center(child: CircularProgressIndicator()), barrierDismissible: false);
      uploadedPhotoUrls.clear();
      for (var photo in photoFiles) {
        CloudinaryResponse response = await cloudinary.uploadFile(
          CloudinaryFile.fromFile(photo.path, folder: 'property_photos'),
        );
        uploadedPhotoUrls.add(response.secureUrl);
      }
      await FirebaseFirestore.instance
          .collection('properties')
          .doc(widget.propertyId)
          .set({'photoUrls': uploadedPhotoUrls, 'updatedAt': FieldValue.serverTimestamp()},
          SetOptions(merge: true));
      Get.back();
      return true;
    } catch (e) {
      Get.back();
      Get.snackbar('Upload Failed', 'Error uploading photos: $e');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isLargeScreen = width > 600;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Icon(Icons.home, size: isLargeScreen ? 40 : 30, color: AppColors.primaryBlue),
                      // const SizedBox(width: 8),
                      CustomText(
                        text: "iQaama",
                        fontSize: isLargeScreen ? 28 : 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryBlue,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CustomText(
                    text: "Property Photos",
                    fontSize: isLargeScreen ? 26 : 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryBlue,
                  ),
                  const SizedBox(height: 16),

                  // Take Photos button
                  GestureDetector(
                    onTap: () => _pickImage(ImageSource.camera),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          CircleAvatar(
                            backgroundColor: const Color(0xFFB8860B),
                            radius: 28,
                            child: Icon(Icons.camera_alt, color: AppColors.primaryBlue, size: 28),
                          ),
                          const SizedBox(height: 8),
                          const CustomText(
                            text: "Take Photos",
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Photo list
                  if (photoFiles.isNotEmpty)
                    SizedBox(
                      height: 100,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: photoFiles.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final file = photoFiles[index];
                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(File(file.path), width: 100, height: 100, fit: BoxFit.cover),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () => setState(() => photoFiles.removeAt(index)),
                                  child: const CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Colors.white,
                                    child: Icon(Icons.close, size: 16, color: Colors.black),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 12),

                  // Add More Photos
                  Center(
                    child: SizedBox(
                      width: 350,
                      child: OutlinedButton(
                        onPressed: photoFiles.length < maxPhotos ? () => _pickImage(ImageSource.gallery) : null,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppColors.primaryBlue, width: 2),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const CustomText(
                          text: "Add More Photos",
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Camera / Gallery buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _pickImage(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt),
                          label: const Text("Use Camera"),
                          style: ElevatedButton.styleFrom(backgroundColor: Color(
                              0xFFF3F7FD), foregroundColor: Colors.black),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _pickImage(ImageSource.gallery),
                          icon: const Icon(Icons.photo),
                          label: const Text("Choose from Gallery"),
                          style: ElevatedButton.styleFrom(backgroundColor: Color(
                              0xFFF3F7FD), foregroundColor: Colors.black),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Guidelines
                  const CustomText(
                    text: "Photo Guidelines",
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryBlue,
                  ),
                  const SizedBox(height: 8),
                  const Text("• Take well-lit photos"),
                  const Text("• Show property features"),
                  const Text("• Include all rooms"),
                  const SizedBox(height: 16),

                  // Progress
                  Text("${photoFiles.length} of $maxPhotos photos added",
                      style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 16),

                  // Next button
                  Center(
                    child: SizedBox(
                      width: 350,
                      child: ElevatedButton(
                        onPressed: () async {
                          bool success = await _uploadAllPhotos();
                          if (success) {
                            Get.find<AddPropertyController>().goToStep(6);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text("Next"),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
