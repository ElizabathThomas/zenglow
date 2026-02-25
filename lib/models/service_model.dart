import 'package:cloud_firestore/cloud_firestore.dart';

class SubService {
  final String id;
  final String name;
  final String image;
  final String duration;
  final double price;
  final String category;
  final String description;

  SubService({
    required this.id,
    required this.name,
    required this.image,
    required this.duration,
    required this.price,
    required this.category,
    this.description = '',
  });

  factory SubService.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SubService(
      id: doc.id,
      name: data['name'] ?? '',
      image: data['image'] ?? 'assets/images/placeholder.png', // Fallback
      duration: data['duration'] ?? '30 min',
      price: (data['price'] ?? 0).toDouble(),
      category: data['category'] ?? 'General',
      description: data['description'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'image': image,
      'duration': duration,
      'price': price,
      'category': category,
      'description': description,
    };
  }
}
