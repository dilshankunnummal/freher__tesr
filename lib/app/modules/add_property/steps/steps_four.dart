import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:muhammed_dilshan_k/app/modules/add_property/steps/step_five.dart';
import 'package:muhammed_dilshan_k/app/widgets/custom_button.dart';
import '../controllers/add_property_controller.dart';

class StepsFour extends StatefulWidget {
  final String propertyId;
  const StepsFour({super.key, required this.propertyId});

  @override
  _StepsFourState createState() => _StepsFourState();
}

class _StepsFourState extends State<StepsFour> {
  Set<String> selectedAmenities = {'Balcony', 'Pet Friendly'};
  bool isSaving = false;

  final List<AmenityItem> amenities = [
    AmenityItem('Parking', Icons.directions_car),
    AmenityItem('Swimming\nPool', Icons.pool),
    AmenityItem('Gym/Fitness\nCenter', Icons.fitness_center),
    AmenityItem('Laundry', Icons.local_laundry_service),
    AmenityItem('Balcony', Icons.balcony),
    AmenityItem('AC\nConditioning', Icons.ac_unit),
    AmenityItem('Internet/\nWiFi', Icons.wifi),
    AmenityItem('Security', Icons.security),
    AmenityItem('Elevator', Icons.elevator),
    AmenityItem('Garden', Icons.park),
    AmenityItem('Maid\'s\nRoom', Icons.home),
    AmenityItem('Storage\nRoom', Icons.door_front_door),
    AmenityItem('Pet Friendly', Icons.pets),
    AmenityItem('Furnished', Icons.chair),
    AmenityItem('Kitchen\nAppliances', Icons.kitchen),
    AmenityItem('Concierge', Icons.person),
  ];

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double iconSize = screenWidth < 350 ? 28 : screenWidth < 600 ? 30 : 34;
    double textSize = screenWidth < 350 ? 11 : screenWidth < 600 ? 12 : 13;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildHeader(screenWidth),
              const SizedBox(height: 20),
              Text(
                'Property Amenities',
                style: TextStyle(
                  fontSize: screenWidth < 400 ? 24 : 32,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E3A8A),
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 120,
                    childAspectRatio: 0.85,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: amenities.length,
                  itemBuilder: (context, index) {
                    final amenity = amenities[index];
                    final isSelected =
                    selectedAmenities.contains(amenity.name);

                    return GestureDetector(
                      onTap: () {
                        if (isSaving) return;
                        setState(() {
                          if (isSelected) {
                            selectedAmenities.remove(amenity.name);
                          } else {
                            selectedAmenities.add(amenity.name);
                          }
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFFB8860B)
                                : const Color(0xFFE5E7EB),
                            width: isSelected ? 2 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _getCustomIcon(amenity.name),
                                    size: iconSize,
                                    color: const Color(0xFF1E3A8A),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    amenity.name,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: textSize,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF1F2937),
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              Positioned(
                                bottom: 8,
                                right: 8,
                                child: Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFB8860B),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Step 4 of 7 – Amenities',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF6B7280),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                    if (selectedAmenities.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please select at least one amenity.'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                      return;
                    }

                    setState(() => isSaving = true);

                    try {
                      await FirebaseFirestore.instance
                          .collection('properties')
                          .doc(widget.propertyId)
                          .update({
                        'amenities': selectedAmenities.toList(),
                        'updatedAt': FieldValue.serverTimestamp(),
                      });

                      if (context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                StepFive(propertyId: widget.propertyId),
                          ),
                        );
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Failed to save amenities: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    } finally {
                      if (mounted) setState(() => isSaving = false);
                    }
                  },
                  child: Text(
                    isSaving ? 'Saving...' : 'Next',
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              )

            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(double screenWidth) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFF1E3A8A),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 12,
                top: 8,
                child: SizedBox(
                  width: 26,
                  height: 20,
                  child: CustomPaint(painter: HousePainter()),
                ),
              ),
              Positioned(
                left: 15,
                bottom: 8,
                child: Container(
                  width: 6,
                  height: 10,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB8860B),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
              Positioned(
                left: 22,
                bottom: 8,
                child: Container(
                  width: 6,
                  height: 8,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB8860B),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
              Positioned(
                left: 29,
                bottom: 8,
                child: Container(
                  width: 6,
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB8860B),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'iQaama',
          style: TextStyle(
            fontSize: screenWidth < 400 ? 22 : 28,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1E3A8A),
          ),
        ),
      ],
    );
  }

  IconData _getCustomIcon(String amenityName) {
    switch (amenityName) {
      case 'Parking':
        return Icons.directions_car;
      case 'Swimming\nPool':
        return Icons.pool;
      case 'Gym/Fitness\nCenter':
        return Icons.fitness_center;
      case 'Laundry':
        return Icons.local_laundry_service;
      case 'Balcony':
        return Icons.balcony;
      case 'AC\nConditioning':
        return Icons.ac_unit;
      case 'Internet/\nWiFi':
        return Icons.wifi;
      case 'Security':
        return Icons.security;
      case 'Elevator':
        return Icons.elevator;
      case 'Garden':
        return Icons.park;
      case 'Maid\'s\nRoom':
        return Icons.home;
      case 'Storage\nRoom':
        return Icons.door_front_door;
      case 'Pet Friendly':
        return Icons.pets;
      case 'Furnished':
        return Icons.chair;
      case 'Kitchen\nAppliances':
        return Icons.kitchen;
      case 'Concierge':
        return Icons.person;
      default:
        return Icons.home;
    }
  }
}

class AmenityItem {
  final String name;
  final IconData icon;
  AmenityItem(this.name, this.icon);
}

class HousePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(size.width * 0.5, 0);
    path.lineTo(size.width, size.height * 0.4);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.lineTo(0, size.height * 0.4);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
