import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/admin_colors.dart';
import '../theme/admin_textstyle.dart';
import '../../models/service_data.dart';
import '../widgets/admin_header.dart'; // Add import

class AdminCapacityScreen extends StatefulWidget {
  const AdminCapacityScreen({super.key});

  @override
  State<AdminCapacityScreen> createState() => _AdminCapacityScreenState();
}

class _AdminCapacityScreenState extends State<AdminCapacityScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Map<String, TextEditingController> _controllers = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCapacities();
  }

  Future<void> _loadCapacities() async {
    try {
      final doc = await _firestore
          .collection('settings')
          .doc('service_capacities')
          .get();
      final data = doc.data() ?? {};

      for (var category in ServiceData.services.keys) {
        _controllers[category] = TextEditingController(
          text: (data[category] ?? 10).toString(), // Default 10 per category
        );
      }
    } catch (e) {
      debugPrint("Error loading capacities: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveCapacity(String subService) async {
    final value = int.tryParse(_controllers[subService]?.text ?? '') ?? 0;
    try {
      await _firestore.collection('settings').doc('service_capacities').set({
        subService: value,
      }, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Capacity for $subService updated to $value'),
            backgroundColor: AdminColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AdminColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AdminHeader(title: 'Booking Limits'),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: ServiceData.services.keys.length,
                      itemBuilder: (context, index) {
                        final category = ServiceData.services.keys.elementAt(
                          index,
                        );

                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          elevation: 0,
                          color: AdminColors.cardBackground,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.grey.shade200),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        category,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "${ServiceData.services[category]?.length} Services included",
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  flex: 1,
                                  child: TextField(
                                    controller: _controllers[category],
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Max/Day',
                                      border: OutlineInputBorder(),
                                      isDense: true,
                                    ),
                                    onSubmitted: (_) => _saveCapacity(category),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.save,
                                    color: AdminColors.primary,
                                  ),
                                  onPressed: () => _saveCapacity(category),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
