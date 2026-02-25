import 'package:cloud_firestore/cloud_firestore.dart';

class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ADD SERVICE
  Future<void> addService({
    required String name,
    required double price,
    required String description,
    required String category,
    required String duration,
    required String image,
  }) async {
    await _firestore.collection('services').add({
      'name': name,
      'price': price,
      'description': description,
      'category': category,
      'duration': duration,
      'image': image,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // GET ALL SERVICES
  Stream<QuerySnapshot> getServices() {
    return _firestore
        .collection('services')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // GET SERVICES BY CATEGORY
  Stream<QuerySnapshot> getServicesByCategory(String category) {
    return _firestore
        .collection('services')
        .where('category', isEqualTo: category)
        .snapshots();
  }

  // DELETE SERVICE
  Future<void> deleteService(String serviceId) async {
    await _firestore.collection('services').doc(serviceId).delete();
  }

  // UPDATE SERVICE
  Future<void> updateService(
    String serviceId,
    Map<String, dynamic> data,
  ) async {
    await _firestore.collection('services').doc(serviceId).update(data);
  }

  // GET ALL CUSTOMERS
  Stream<QuerySnapshot> getCustomers() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'customer')
        .snapshots();
  }

  // UPDATE CUSTOMER
  Future<void> updateCustomer(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(uid).update(data);
  }

  // DELETE CUSTOMER
  Future<void> deleteCustomerDoc(String uid) async {
    await _firestore.collection('users').doc(uid).delete();
  }

  // GET BUSINESS STATS (Optimized with Aggregations)
  Stream<Map<String, dynamic>> getBusinessStats() {
    return _firestore.collection('bookings').snapshots().asyncMap((
      bookingSnapshot,
    ) async {
      try {
        final results = await Future.wait([
          _firestore
              .collection('users')
              .where('role', isEqualTo: 'customer')
              .count()
              .get(),
          _firestore
              .collection('users')
              .where('role', isEqualTo: 'staff')
              .count()
              .get(),
          _firestore.collection('services').count().get(),
          _firestore.collection('user_chats').count().get(),
          _firestore.collection('bookings').count().get(),
          _firestore
              .collection('bookings')
              .where('status', isEqualTo: 'Pending')
              .count()
              .get(),
          _firestore
              .collection('bookings')
              .where('status', isEqualTo: 'Completed')
              .count()
              .get(),
          _firestore
              .collection('payments')
              .count()
              .get(), // Added missing 8th query
        ]);

        final paymentsSnapshot = await _firestore.collection('payments').get();

        double totalRevenue = 0;
        for (var doc in paymentsSnapshot.docs) {
          final data = doc.data();
          final status = (data['status'] ?? '').toString().toLowerCase();
          if (status == 'completed' ||
              status == 'paid' ||
              status == 'success') {
            totalRevenue += (data['amount'] ?? 0).toDouble();
          }
        }

        return {
          'totalRevenue': totalRevenue,
          'totalPaymentsCount': results[7].count,
          'totalCustomers': results[0].count,
          'totalStaff': results[1].count,
          'totalServices': results[2].count,
          'totalChats': results[3].count,
          'totalBookings': results[4].count,
          'pendingBookings': results[5].count,
          'completedBookings': results[6].count,
        };
      } catch (e) {
        return {
          'totalRevenue': 0.0,
          'totalPaymentsCount': 0,
          'totalCustomers': 0,
          'totalServices': 0,
          'totalStaff': 0,
          'totalChats': 0,
          'pendingBookings': 0,
          'completedBookings': 0,
          'totalBookings': 0,
        };
      }
    });
  }

  // GET MONTHLY STATS
  Stream<Map<String, dynamic>> getMonthlyStats() {
    return _firestore
        .collection('payments')
        .where('status', whereIn: ['completed', 'paid', 'success', 'Completed'])
        .snapshots()
        .map((snapshot) {
          double currentMonthRevenue = 0;
          double lastMonthRevenue = 0;
          final now = DateTime.now();

          for (var doc in snapshot.docs) {
            final data = doc.data();
            final timestamp =
                (data['timestamp'] ?? data['createdAt']) as Timestamp?;
            if (timestamp == null) continue;

            final date = timestamp.toDate();
            final amount = (data['amount'] ?? 0).toDouble();

            if (date.year == now.year && date.month == now.month) {
              currentMonthRevenue += amount;
            }
            final lastMonthDate = DateTime(now.year, now.month - 1);
            if (date.year == lastMonthDate.year &&
                date.month == lastMonthDate.month) {
              lastMonthRevenue += amount;
            }
          }

          double growth = 0;
          if (lastMonthRevenue > 0) {
            growth =
                ((currentMonthRevenue - lastMonthRevenue) / lastMonthRevenue) *
                100;
          } else if (currentMonthRevenue > 0) {
            growth = 100;
          }

          return {'currentMonthRevenue': currentMonthRevenue, 'growth': growth};
        });
  }

  // GET YEARLY REVENUE GRAPH
  Stream<List<Map<String, dynamic>>> getYearlyRevenueGraph() {
    return _firestore
        .collection('payments')
        .where('status', whereIn: ['completed', 'paid', 'success', 'Completed'])
        .snapshots()
        .map((snapshot) {
          final now = DateTime.now();
          Map<int, double> monthlyRevenue = {};
          for (int i = 1; i <= 12; i++) monthlyRevenue[i] = 0.0;

          for (var doc in snapshot.docs) {
            final data = doc.data();
            final timestamp =
                (data['timestamp'] ?? data['createdAt']) as Timestamp?;
            if (timestamp == null) continue;
            final date = timestamp.toDate();
            if (date.year == now.year) {
              monthlyRevenue[date.month] =
                  (monthlyRevenue[date.month] ?? 0) +
                  (data['amount'] ?? 0).toDouble();
            }
          }

          List<Map<String, dynamic>> chartData = [];
          List<String> months = [
            'Jan',
            'Feb',
            'Mar',
            'Apr',
            'May',
            'Jun',
            'Jul',
            'Aug',
            'Sep',
            'Oct',
            'Nov',
            'Dec',
          ];
          for (int i = 1; i <= 12; i++) {
            chartData.add({
              'month': months[i - 1],
              'revenue': monthlyRevenue[i] ?? 0.0,
              'index': i,
            });
          }
          return chartData;
        });
  }

  // GET SERVICE POPULARITY
  Stream<List<Map<String, dynamic>>> getServicePopularity() {
    return _firestore.collection('bookings').snapshots().asyncMap((
      snapshot,
    ) async {
      Map<String, int> popularity = {};
      Map<String, double> revenue = {};
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final serviceName = data['serviceName'] ?? 'Unknown';
        popularity[serviceName] = (popularity[serviceName] ?? 0) + 1;
        final status = (data['status'] ?? '').toString().toLowerCase();
        if (status == 'completed' || status == 'paid') {
          revenue[serviceName] =
              (revenue[serviceName] ?? 0) + (data['price'] ?? 0).toDouble();
        }
      }
      final services = popularity.entries
          .map(
            (e) => {
              'name': e.key,
              'bookings': e.value,
              'revenue': revenue[e.key] ?? 0.0,
            },
          )
          .toList();
      services.sort(
        (a, b) => (b['bookings'] as int).compareTo(a['bookings'] as int),
      );
      return services.take(5).toList();
    });
  }

  // GET ALL STAFF
  Stream<QuerySnapshot> getStaff() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'staff')
        .snapshots();
  }

  Future<void> updateStaff(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(uid).update(data);
  }

  Future<void> deleteStaffDoc(String uid) async {
    await _firestore.collection('users').doc(uid).delete();
  }

  // CATEGORIES
  Stream<QuerySnapshot> getCategories() {
    return _firestore.collection('categories').orderBy('name').snapshots();
  }

  Future<void> addCategory({
    required String name,
    required int iconCode,
  }) async {
    await _firestore.collection('categories').add({
      'name': name,
      'iconCode': iconCode,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateCategory(String id, Map<String, dynamic> data) async {
    await _firestore.collection('categories').doc(id).update(data);
  }

  Future<void> deleteCategory(String id) async {
    await _firestore.collection('categories').doc(id).delete();
  }
}
