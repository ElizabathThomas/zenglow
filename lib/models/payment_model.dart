import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentModel {
  final String? id;
  final String bookingId;
  final String customerId;
  final double amount;
  final String status; // 'pending', 'completed', 'failed'
  final String paymentMethod; // 'qr_scanner', 'cash', etc.
  final DateTime timestamp;

  PaymentModel({
    this.id,
    required this.bookingId,
    required this.customerId,
    required this.amount,
    required this.status,
    required this.paymentMethod,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'customerId': customerId,
      'amount': amount,
      'status': status,
      'paymentMethod': paymentMethod,
      'timestamp': timestamp,
    };
  }

  factory PaymentModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PaymentModel(
      id: doc.id,
      bookingId: data['bookingId'] ?? '',
      customerId: data['customerId'] ?? '',
      amount: (data['amount'] ?? 0).toDouble(),
      status: data['status'] ?? 'pending',
      paymentMethod: data['paymentMethod'] ?? '',
      timestamp: data['timestamp'] != null
          ? (data['timestamp'] as Timestamp).toDate()
          : (data['createdAt'] != null
                ? (data['createdAt'] as Timestamp).toDate()
                : DateTime.now()),
    );
  }
}
