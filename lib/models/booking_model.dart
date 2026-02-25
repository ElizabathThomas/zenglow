import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class BookingModel {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String serviceId;
  final String serviceName;
  final DateTime date;
  final String time;
  final String staffId;
  final String staffName;
  final String category; // Added for category-level logic
  final String status; // 'Pending', 'Assigned', 'Completed', 'Cancelled'
  final bool isRated; // New field for feedback
  final double price;
  final DateTime? createdAt;

  BookingModel({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.serviceId,
    required this.serviceName,
    required this.date,
    required this.time,
    this.staffId = '',
    this.staffName = 'Not Assigned',
    this.category = 'Uncategorized', // Default
    this.status = 'Pending',
    this.isRated = false,
    required this.price,
    this.createdAt,
  });

  factory BookingModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    // Safety check for date
    DateTime bookingDate = DateTime.now();
    if (data['date'] is Timestamp) {
      bookingDate = (data['date'] as Timestamp).toDate();
    } else if (data['date'] is String) {
      bookingDate = DateTime.tryParse(data['date']) ?? DateTime.now();
    }

    return BookingModel(
      id: doc.id,
      customerId: data['customerId'] ?? '',
      customerName: data['customerName'] ?? 'Unknown',
      customerPhone: data['customerPhone'] ?? '',
      serviceId: data['serviceId'] ?? '',
      serviceName: data['serviceName'] ?? '',
      date: bookingDate,
      time: data['time'] ?? '',
      staffId: data['staffId'] ?? '',
      staffName: data['staffName'] ?? 'Not Assigned',
      category: data['category'] ?? 'Uncategorized',
      status: data['status'] ?? 'Pending',
      isRated: data['isRated'] ?? false,
      price: (data['price'] ?? 0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'date': Timestamp.fromDate(date),
      'time': time,
      'staffId': staffId,
      'staffName': staffName,
      'category': category,
      'status': status,
      'isRated': isRated,
      'price': price,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  BookingModel copyWith({
    String? id,
    String? customerId,
    String? customerName,
    String? customerPhone,
    String? serviceId,
    String? serviceName,
    DateTime? date,
    String? time,
    String? staffId,
    String? staffName,
    String? category,
    String? status,
    bool? isRated,
    double? price,
    DateTime? createdAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      date: date ?? this.date,
      time: time ?? this.time,
      staffId: staffId ?? this.staffId,
      staffName: staffName ?? this.staffName,
      category: category ?? this.category,
      status: status ?? this.status,
      isRated: isRated ?? this.isRated,
      price: price ?? this.price,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // UI Helpers
  Color getStatusColor() {
    switch (status) {
      case 'Pending':
        return const Color(0xFFFFA726); // Amber
      case 'Assigned':
        return Colors.blue;
      case 'Completed':
        return Colors.green;
      case 'Cancelled':
        return Colors.red;
      case 'Paid':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  IconData getStatusIcon() {
    switch (status) {
      case 'Pending':
        return Icons.timer_outlined;
      case 'Assigned':
        return Icons.person_pin_circle_outlined;
      case 'Completed':
        return Icons.check_circle_outline;
      case 'Cancelled':
        return Icons.cancel_outlined;
      case 'Paid':
        return Icons.payments_outlined;
      default:
        return Icons.help_outline;
    }
  }
}
