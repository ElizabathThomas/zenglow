import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// ONE-TIME SCRIPT TO ADD ALL SERVICES TO FIRESTORE
/// Run this once from admin panel to populate all services
class BulkServiceImporter {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> importAllServices(BuildContext context) async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      int count = 0;

      // Add all services
      for (var service in _allServices) {
        await _firestore.collection('services').add(service);
        count++;
      }

      // Close loading dialog
      if (context.mounted) Navigator.pop(context);

      // Show success
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Successfully added $count services!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      // Close loading dialog
      if (context.mounted) Navigator.pop(context);

      // Show error
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  static final List<Map<String, dynamic>> _allServices = [
    // ==================== HAIR SERVICES ====================
    {
      'name': 'Haircut',
      'category': 'Hair Services',
      'price': 500,
      'duration': '30 mins',
      'description': 'Professional haircut service',
      'image': 'assets/images/hair.jpg',
      'isActive': true,
    },
    {
      'name': 'Hair Styling',
      'category': 'Hair Services',
      'price': 800,
      'duration': '45 mins',
      'description': 'Expert hair styling for any occasion',
      'image': 'assets/images/hair.jpg',
      'isActive': true,
    },
    {
      'name': 'Hair Wash & Blow Dry',
      'category': 'Hair Services',
      'price': 400,
      'duration': '30 mins',
      'description': 'Refreshing hair wash and blow dry',
      'image': 'assets/images/hair.jpg',
      'isActive': true,
    },
    {
      'name': 'Hair Spa',
      'category': 'Hair Services',
      'price': 1500,
      'duration': '60 mins',
      'description': 'Relaxing hair spa treatment',
      'image': 'assets/images/hair.jpg',
      'isActive': true,
    },
    {
      'name': 'Hair Coloring',
      'category': 'Hair Services',
      'price': 2500,
      'duration': '90 mins',
      'description': 'Professional hair coloring service',
      'image': 'assets/images/hair.jpg',
      'isActive': true,
    },
    {
      'name': 'Hair Highlights / Balayage',
      'category': 'Hair Services',
      'price': 3500,
      'duration': '120 mins',
      'description': 'Trendy highlights and balayage',
      'image': 'assets/images/hair.jpg',
      'isActive': true,
    },
    {
      'name': 'Hair Smoothening',
      'category': 'Hair Services',
      'price': 4000,
      'duration': '120 mins',
      'description': 'Smooth and silky hair treatment',
      'image': 'assets/images/hair.jpg',
      'isActive': true,
    },
    {
      'name': 'Hair Straightening',
      'category': 'Hair Services',
      'price': 3500,
      'duration': '120 mins',
      'description': 'Permanent hair straightening',
      'image': 'assets/images/hair.jpg',
      'isActive': true,
    },
    {
      'name': 'Hair Curling',
      'category': 'Hair Services',
      'price': 1000,
      'duration': '45 mins',
      'description': 'Beautiful curls and waves',
      'image': 'assets/images/hair.jpg',
      'isActive': true,
    },
    {
      'name': 'Hair Fall Treatment',
      'category': 'Hair Services',
      'price': 1800,
      'duration': '60 mins',
      'description': 'Effective hair fall control treatment',
      'image': 'assets/images/hair.jpg',
      'isActive': true,
    },
    {
      'name': 'Anti-Dandruff Treatment',
      'category': 'Hair Services',
      'price': 1200,
      'duration': '45 mins',
      'description': 'Get rid of dandruff permanently',
      'image': 'assets/images/hair.jpg',
      'isActive': true,
    },

    // ==================== FACIAL & SKIN CARE SERVICES ====================
    {
      'name': 'Basic Facial',
      'category': 'Facial & Skin Care Services',
      'price': 800,
      'duration': '45 mins',
      'description': 'Classic facial for glowing skin',
      'image': 'assets/images/facial.jpg',
      'isActive': true,
    },
    {
      'name': 'Clean-Up Facial',
      'category': 'Facial & Skin Care Services',
      'price': 600,
      'duration': '30 mins',
      'description': 'Quick skin cleanup and refresh',
      'image': 'assets/images/facial.jpg',
      'isActive': true,
    },
    {
      'name': 'Anti-Aging Facial',
      'category': 'Facial & Skin Care Services',
      'price': 2000,
      'duration': '60 mins',
      'description': 'Reduce wrinkles and fine lines',
      'image': 'assets/images/facial.jpg',
      'isActive': true,
    },
    {
      'name': 'Acne Treatment Facial',
      'category': 'Facial & Skin Care Services',
      'price': 1500,
      'duration': '60 mins',
      'description': 'Clear acne and prevent breakouts',
      'image': 'assets/images/facial.jpg',
      'isActive': true,
    },
    {
      'name': 'Sensitive Skin Facial',
      'category': 'Facial & Skin Care Services',
      'price': 1800,
      'duration': '60 mins',
      'description': 'Gentle facial for sensitive skin',
      'image': 'assets/images/facial.jpg',
      'isActive': true,
    },
    {
      'name': 'Gold / Diamond Facial',
      'category': 'Facial & Skin Care Services',
      'price': 3500,
      'duration': '90 mins',
      'description': 'Luxury facial with gold/diamond extracts',
      'image': 'assets/images/facial.jpg',
      'isActive': true,
    },
    {
      'name': 'Hydrating Facial',
      'category': 'Facial & Skin Care Services',
      'price': 1200,
      'duration': '45 mins',
      'description': 'Deep hydration for dry skin',
      'image': 'assets/images/facial.jpg',
      'isActive': true,
    },
    {
      'name': 'Skin Brightening Treatment',
      'category': 'Facial & Skin Care Services',
      'price': 2500,
      'duration': '75 mins',
      'description': 'Brighten and even skin tone',
      'image': 'assets/images/facial.jpg',
      'isActive': true,
    },

    // ==================== SPA & RELAXATION SERVICES ====================
    {
      'name': 'Full Body Spa',
      'category': 'Spa & Relaxation Services',
      'price': 3500,
      'duration': '120 mins',
      'description': 'Complete body relaxation spa',
      'image': 'assets/images/spa.jpg',
      'isActive': true,
    },
    {
      'name': 'Head Massage',
      'category': 'Spa & Relaxation Services',
      'price': 500,
      'duration': '30 mins',
      'description': 'Relaxing head massage',
      'image': 'assets/images/spa.jpg',
      'isActive': true,
    },
    {
      'name': 'Foot Reflexology',
      'category': 'Spa & Relaxation Services',
      'price': 800,
      'duration': '45 mins',
      'description': 'Therapeutic foot massage',
      'image': 'assets/images/spa.jpg',
      'isActive': true,
    },
    {
      'name': 'Body Polishing',
      'category': 'Spa & Relaxation Services',
      'price': 2500,
      'duration': '90 mins',
      'description': 'Exfoliate and polish your skin',
      'image': 'assets/images/spa.jpg',
      'isActive': true,
    },
    {
      'name': 'Aromatherapy',
      'category': 'Spa & Relaxation Services',
      'price': 2000,
      'duration': '60 mins',
      'description': 'Healing aromatherapy session',
      'image': 'assets/images/spa.jpg',
      'isActive': true,
    },
    {
      'name': 'Stress Relief Therapy',
      'category': 'Spa & Relaxation Services',
      'price': 1800,
      'duration': '60 mins',
      'description': 'Release stress and tension',
      'image': 'assets/images/spa.jpg',
      'isActive': true,
    },

    // ==================== GROOMING SERVICES ====================
    {
      'name': 'Beard Trim',
      'category': 'Grooming Services',
      'price': 200,
      'duration': '15 mins',
      'description': 'Professional beard trimming',
      'image': 'assets/images/grooming.jpg',
      'isActive': true,
    },
    {
      'name': 'Beard Styling',
      'category': 'Grooming Services',
      'price': 400,
      'duration': '30 mins',
      'description': 'Expert beard styling',
      'image': 'assets/images/grooming.jpg',
      'isActive': true,
    },
    {
      'name': 'Shaving',
      'category': 'Grooming Services',
      'price': 300,
      'duration': '20 mins',
      'description': 'Clean and smooth shaving',
      'image': 'assets/images/grooming.jpg',
      'isActive': true,
    },
    {
      'name': 'Eyebrow Shaping',
      'category': 'Grooming Services',
      'price': 150,
      'duration': '15 mins',
      'description': 'Perfect eyebrow shaping',
      'image': 'assets/images/grooming.jpg',
      'isActive': true,
    },
    {
      'name': 'Upper Lip / Face Threading',
      'category': 'Grooming Services',
      'price': 100,
      'duration': '10 mins',
      'description': 'Quick and painless threading',
      'image': 'assets/images/grooming.jpg',
      'isActive': true,
    },
    {
      'name': 'Nose & Ear Grooming',
      'category': 'Grooming Services',
      'price': 150,
      'duration': '15 mins',
      'description': 'Clean nose and ear grooming',
      'image': 'assets/images/grooming.jpg',
      'isActive': true,
    },

    // ==================== MAKEUP & STYLING SERVICES ====================
    {
      'name': 'Party Makeup',
      'category': 'Makeup & Styling Services',
      'price': 2500,
      'duration': '60 mins',
      'description': 'Glamorous party makeup',
      'image': 'assets/images/makeup.jpg',
      'isActive': true,
    },
    {
      'name': 'Bridal Makeup',
      'category': 'Makeup & Styling Services',
      'price': 8000,
      'duration': '120 mins',
      'description': 'Complete bridal makeup package',
      'image': 'assets/images/makeup.jpg',
      'isActive': true,
    },
    {
      'name': 'Engagement Makeup',
      'category': 'Makeup & Styling Services',
      'price': 5000,
      'duration': '90 mins',
      'description': 'Beautiful engagement makeup',
      'image': 'assets/images/makeup.jpg',
      'isActive': true,
    },
    {
      'name': 'Photoshoot Makeup',
      'category': 'Makeup & Styling Services',
      'price': 3500,
      'duration': '75 mins',
      'description': 'Camera-ready photoshoot makeup',
      'image': 'assets/images/makeup.jpg',
      'isActive': true,
    },
    {
      'name': 'Hairstyling for Events',
      'category': 'Makeup & Styling Services',
      'price': 1500,
      'duration': '45 mins',
      'description': 'Elegant hairstyling for events',
      'image': 'assets/images/makeup.jpg',
      'isActive': true,
    },
    {
      'name': 'Saree Draping',
      'category': 'Makeup & Styling Services',
      'price': 800,
      'duration': '30 mins',
      'description': 'Professional saree draping',
      'image': 'assets/images/makeup.jpg',
      'isActive': true,
    },

    // ==================== NAIL & HAND CARE SERVICES ====================
    {
      'name': 'Manicure',
      'category': 'Nail & Hand Care Services',
      'price': 500,
      'duration': '30 mins',
      'description': 'Classic manicure service',
      'image': 'assets/images/nails.jpg',
      'isActive': true,
    },
    {
      'name': 'Pedicure',
      'category': 'Nail & Hand Care Services',
      'price': 600,
      'duration': '45 mins',
      'description': 'Relaxing pedicure service',
      'image': 'assets/images/nails.jpg',
      'isActive': true,
    },
    {
      'name': 'Gel Nails',
      'category': 'Nail & Hand Care Services',
      'price': 1500,
      'duration': '60 mins',
      'description': 'Long-lasting gel nails',
      'image': 'assets/images/nails.jpg',
      'isActive': true,
    },
    {
      'name': 'Nail Art',
      'category': 'Nail & Hand Care Services',
      'price': 800,
      'duration': '45 mins',
      'description': 'Creative nail art designs',
      'image': 'assets/images/nails.jpg',
      'isActive': true,
    },
    {
      'name': 'Nail Extension',
      'category': 'Nail & Hand Care Services',
      'price': 2000,
      'duration': '90 mins',
      'description': 'Beautiful nail extensions',
      'image': 'assets/images/nails.jpg',
      'isActive': true,
    },

    // ==================== SPECIAL & PREMIUM SERVICES ====================
    {
      'name': 'Express Services',
      'category': 'Special & Premium Services',
      'price': 1000,
      'duration': '20 mins',
      'description': 'Quick express beauty services',
      'image': 'assets/images/premium.jpg',
      'isActive': true,
    },
    {
      'name': 'Organic / Herbal Treatments',
      'category': 'Special & Premium Services',
      'price': 2500,
      'duration': '75 mins',
      'description': 'Natural organic treatments',
      'image': 'assets/images/premium.jpg',
      'isActive': true,
    },
    {
      'name': 'Customized Service Packages',
      'category': 'Special & Premium Services',
      'price': 5000,
      'duration': '150 mins',
      'description': 'Personalized service package',
      'image': 'assets/images/premium.jpg',
      'isActive': true,
    },
    {
      'name': 'Subscription-Based Salon Care',
      'category': 'Special & Premium Services',
      'price': 10000,
      'duration': 'Monthly',
      'description': 'Monthly salon care subscription',
      'image': 'assets/images/premium.jpg',
      'isActive': true,
    },
    {
      'name': 'Pre-Service Digital Consultation',
      'category': 'Special & Premium Services',
      'price': 500,
      'duration': '30 mins',
      'description': 'Online consultation before service',
      'image': 'assets/images/premium.jpg',
      'isActive': true,
    },
    {
      'name': 'Wellness Therapy Programs',
      'category': 'Special & Premium Services',
      'price': 8000,
      'duration': '180 mins',
      'description': 'Complete wellness therapy',
      'image': 'assets/images/premium.jpg',
      'isActive': true,
    },
  ];
}
