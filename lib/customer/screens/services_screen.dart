import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../common_widgets/service_card.dart';
import 'sub_services_screen.dart';

class ServiceScreen extends StatelessWidget {
  final GlobalKey sectionKey;

  ServiceScreen({super.key, required this.sectionKey});

  final Map<String, String> categoryImages = {
    'Hair Services': 'assets/images/hair.jpg',
    'Facial & Skin Care': 'assets/images/skincare.jpg',
    'Spa & Relaxation': 'assets/images/spa.jpg',
    'Grooming Services': 'assets/images/salon.jpg',
    'Makeup & Styling': 'assets/images/make_up.jpg',
    'Nail & Hand Care': 'assets/images/nail.jpg',
    'Special & Premium Services': 'assets/images/special.jpg',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      key: sectionKey,
      padding: const EdgeInsets.all(24),
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('services').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Extract unique categories
          final docs = snapshot.data?.docs ?? [];
          final Set<String> uniqueCategories = docs
              .map(
                (doc) =>
                    (doc.data() as Map<String, dynamic>)['category'] as String,
              )
              .toSet();

          // If no services exist yet, show a placeholder or the default list
          if (uniqueCategories.isEmpty) {
            return const Center(
              child: Text(
                "No services available yet.",
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          final List<String> categories = uniqueCategories.toList();

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return ServiceCard(
                service: {
                  'title': category,
                  'image':
                      categoryImages[category] ??
                      'assets/images/placeholder.png',
                },
                onView: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SubServicesScreen(category: category),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
