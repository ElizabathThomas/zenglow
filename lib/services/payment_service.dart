import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/payment_model.dart';

class PaymentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create Payment Record
  Future<String> createPayment(PaymentModel payment) async {
    final docRef = await _firestore.collection('payments').add(payment.toMap());
    return docRef.id;
  }

  // Get Payment by Booking ID
  Future<PaymentModel?> getPaymentByBooking(String bookingId) async {
    final snapshot = await _firestore
        .collection('payments')
        .where('bookingId', isEqualTo: bookingId)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      return PaymentModel.fromDocument(snapshot.docs.first);
    }
    return null;
  }

  // Update Payment Status
  Future<void> updatePaymentStatus(String paymentId, String status) async {
    await _firestore.collection('payments').doc(paymentId).update({
      'status': status,
    });
  }

  // Get All Payments (Admin)
  Stream<List<PaymentModel>> getAllPayments() {
    return _firestore
        .collection('payments')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PaymentModel.fromDocument(doc))
              .toList(),
        );
  }
}
