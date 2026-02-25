import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create Booking
  Future<String> createBooking(BookingModel booking) async {
    final docRef = await _firestore.collection('bookings').add(booking.toMap());
    return docRef.id;
  }

  // Get Bookings (Realtime Stream)
  Stream<List<BookingModel>> getBookings() {
    return _firestore
        .collection('bookings')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => BookingModel.fromDocument(doc))
              .toList();
        });
  }

  // Get Bookings for Specific Staff (Schedule: Earliest First)
  Stream<List<BookingModel>> getStaffBookings(String staffId) {
    return _firestore
        .collection('bookings')
        .where('staffId', isEqualTo: staffId)
        .snapshots()
        .map((snapshot) {
          final bookings = snapshot.docs
              .map((doc) => BookingModel.fromDocument(doc))
              .toList();
          // Sort by date ASCENDING (Earliest first) for schedule view
          bookings.sort((a, b) => a.date.compareTo(b.date));
          return bookings;
        });
  }

  // Get Bookings for Specific Customer
  Stream<List<BookingModel>> getCustomerBookings(String customerId) {
    return _firestore
        .collection('bookings')
        .where('customerId', isEqualTo: customerId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => BookingModel.fromDocument(doc))
              .toList();
        });
  }

  // Update Booking Status
  Future<void> updateBookingStatus(String bookingId, String status) async {
    await _firestore.collection('bookings').doc(bookingId).update({
      'status': status,
    });
  }

  // Assign Staff
  Future<void> assignStaff(
    String bookingId,
    String staffId,
    String staffName,
  ) async {
    await _firestore.collection('bookings').doc(bookingId).update({
      'staffId': staffId,
      'staffName': staffName,
      'status': 'Assigned',
    });
  }

  // Check if slot is available for specific service
  Future<bool> isSlotAvailable(
    String serviceId,
    DateTime date,
    String time,
  ) async {
    // We check for bookings that are not cancelled and match the service, date and time
    final query = await _firestore
        .collection('bookings')
        .where('serviceId', isEqualTo: serviceId)
        .where(
          'date',
          isEqualTo: Timestamp.fromDate(
            DateTime(date.year, date.month, date.day),
          ),
        )
        .where('time', isEqualTo: time)
        .get();

    // Filter out cancelled bookings
    final activeBookings = query.docs.where((doc) {
      final status = doc.get('status') as String;
      return status != 'Cancelled';
    });

    return activeBookings.isEmpty;
  }
}
