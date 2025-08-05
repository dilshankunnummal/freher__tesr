import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

class StepController extends GetxController {
  var isLoading = true.obs;
  var currentPosition = Rxn<LatLng>();
  var accuracy = 0.0.obs;
  GoogleMapController? mapController;

  @override
  void onInit() {
    super.onInit();
    determinePosition();
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  Future<void> determinePosition() async {
    isLoading.value = true;

    // 1️⃣ Check if location services are enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings(); // Opens device location settings
      isLoading.value = false;
      return;
    }

    // 2️⃣ Check and request permission
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        isLoading.value = false;
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings(); // Opens app settings
      isLoading.value = false;
      return;
    }

    // 3️⃣ Get the current position
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    currentPosition.value = LatLng(position.latitude, position.longitude);
    accuracy.value = position.accuracy;

    isLoading.value = false;
  }
  var propertyTypes = [
    'Apartment',
    'Villa',
    'Studio',
    'Townhouse',
    'Penthouse',
  ].obs;
  var selectedPropertyType = 'Apartment'.obs;
  var bedrooms = 0.obs;
  var bathrooms = 0.obs;
  var isFurnished = false.obs;
  var selectedFloor = 'Select'.obs;

  TextEditingController titleController = TextEditingController();
  TextEditingController areaController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();

  // @override
  // void onInit() {
  //   super.onInit();
  //   titleController.text = 'e.g. Spacious 2BR Apartment in Marina';
  // }

  void selectPropertyType(String type) {
    selectedPropertyType.value = type;
  }

  void incrementBedrooms() => bedrooms.value++;
  void decrementBedrooms() {
    if (bedrooms.value > 0) bedrooms.value--;
  }

  void incrementBathrooms() => bathrooms.value++;
  void decrementBathrooms() {
    if (bathrooms.value > 0) bathrooms.value--;
  }

  void setFloor(String floor) {
    selectedFloor.value = floor;
  }

  void toggleFurnished(bool value) {
    isFurnished.value = value;
  }

  // step5

  final ImagePicker picker = ImagePicker();
  final RxList<XFile> photoFiles = <XFile>[].obs;
  final int maxPhotos = 10;

  int get totalPhotos => photoFiles.length;

  Future<void> pickImageFromCamera() async {
    final XFile? pickedFile =
    await picker.pickImage(source: ImageSource.camera, maxWidth: 800);
    if (pickedFile != null && totalPhotos < maxPhotos) {
      photoFiles.add(pickedFile);
    }
  }

  Future<void> pickImageFromGallery() async {
    final List<XFile>? pickedFiles =
    await picker.pickMultiImage(maxWidth: 800);
    if (pickedFiles != null && pickedFiles.isNotEmpty) {
      final availableSlots = maxPhotos - totalPhotos;
      final filesToAdd = pickedFiles.take(availableSlots);
      photoFiles.addAll(filesToAdd);
    }
  }

  void removePhoto(int index) {
    if (index >= 0 && index < photoFiles.length) {
      photoFiles.removeAt(index);
    }
  }
}
