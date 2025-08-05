import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StepEight extends StatefulWidget {
  final String propertyId;
  const StepEight({Key? key, required this.propertyId}) : super(key: key);

  @override
  _StepEightState createState() => _StepEightState();
}

class _StepEightState extends State<StepEight> {
  bool isLoading = true;
  Map<String, dynamic>? propertyData;

  @override
  void initState() {
    super.initState();
    _loadPropertyData();
  }

  Future<void> _loadPropertyData() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('properties')
          .doc(widget.propertyId)
          .get();
      setState(() {
        propertyData = doc.data();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        propertyData = null;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: SafeArea(child: Center(child: CircularProgressIndicator())),
      );
    }
    if (propertyData == null) {
      return const Scaffold(
        body: SafeArea(child: Center(child: Text('Property data not found'))),
      );
    }

    final overview = propertyData!['overview'] ?? {};
    final pricing = propertyData!['pricing'] ?? {};
    final images = List<String>.from(propertyData!['images'] ?? []);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const Text('iQaama',
                    style:
                    TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Success!',
                    style:
                    TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Container(
                  decoration: const BoxDecoration(
                      color: Color(0xFFD4AF37), shape: BoxShape.circle),
                  padding: const EdgeInsets.all(12),
                  child:
                  const Icon(Icons.check, color: Colors.white, size: 30),
                ),
                const SizedBox(height: 12),
                const Text('Property Added Successfully!',
                    style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  'Your property listing is now live.',
                  style: TextStyle(color: Colors.grey[700], fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: images.isNotEmpty
                            ? Image.network(images.first,
                            width: 60, height: 60, fit: BoxFit.cover)
                            : Container(
                          width: 60,
                          height: 60,
                          color: const Color(0xFFE5E7EB),
                          child: const Icon(Icons.image,
                              size: 30, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              propertyData!['title'] ??
                                  overview['title'] ??
                                  'Untitled Property',
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              overview['location'] ?? '',
                              style: TextStyle(
                                  color: Colors.grey[600], fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'AED ${pricing['monthlyRent'] ?? ''}/month',
                              style: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E3A8A),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text("View Listing",
                            style:
                            TextStyle(fontSize: 14, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                                color: Color(0xFFD4AF37), width: 1.5),
                            padding: const EdgeInsets.symmetric(vertical: 12)),
                        child: const Text("Add Another",
                            style: TextStyle(
                                fontSize: 14, color: Color(0xFFD4AF37))),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: const [
                    Icon(Icons.people, color: Color(0xFF1E3A8A), size: 18),
                    SizedBox(width: 6),
                    Expanded(
                        child: Text(
                            'Visible to 10,000+ active users',
                            style: TextStyle(fontSize: 14))),
                  ],
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerLeft,
                  child: const Text('Next Steps',
                      style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 8),
                stepItem('Respond to inquiries quickly'),
                stepItem('Keep photos updated'),
                stepItem('Monitor your listing performance'),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.of(context).popUntil((r) => r.isFirst),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    minimumSize: const Size(double.infinity, 45),
                  ),
                  child: const Text('Done',
                      style: TextStyle(
                          color: Color(0xFF1F2937),
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget stepItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          const Icon(Icons.check, color: Color(0xFF10B981), size: 16),
          const SizedBox(width: 6),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}
