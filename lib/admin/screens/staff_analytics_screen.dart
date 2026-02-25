import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StaffAnalyticsScreen extends StatefulWidget {
  final String staffId;
  final String staffName;

  const StaffAnalyticsScreen({
    super.key,
    required this.staffId,
    required this.staffName,
  });

  @override
  State<StaffAnalyticsScreen> createState() => _StaffAnalyticsScreenState();
}

class _StaffAnalyticsScreenState extends State<StaffAnalyticsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.staffName} Analytics'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildKeyMetrics(),
            const SizedBox(height: 24),
            _buildPerformanceGraph(),
            const SizedBox(height: 24),
            _buildReviewsList(),
          ],
        ),
      ),
    );
  }

  Widget _buildKeyMetrics() {
    return FutureBuilder(
      future: Future.wait([
        _firestore
            .collection('reviews')
            .where('staffId', isEqualTo: widget.staffId)
            .get(),
        _firestore
            .collection('bookings')
            .where('staffId', isEqualTo: widget.staffId)
            .count()
            .get(),
      ]),
      builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());

        final reviewsSnapshot = snapshot.data![0] as QuerySnapshot;
        final bookingsCount =
            (snapshot.data![1] as AggregateQuerySnapshot).count ?? 0;

        final reviews = reviewsSnapshot.docs;
        double totalRating = 0;
        for (var doc in reviews) {
          totalRating += (doc['rating'] ?? 0);
        }
        final avgRating = reviews.isNotEmpty
            ? totalRating / reviews.length
            : 0.0;

        return Row(
          children: [
            _buildStatCard(
              "Rating",
              avgRating.toStringAsFixed(1),
              Icons.star,
              Colors.amber,
              "${reviews.length} reviews",
            ),
            const SizedBox(width: 16),
            _buildStatCard(
              "Served",
              bookingsCount.toString(),
              Icons.people,
              Colors.blue,
              "Total Customers",
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
    String subtitle,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            Text(
              title,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Patient Feedback",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        StreamBuilder<QuerySnapshot>(
          stream: _firestore
              .collection('reviews')
              .where('staffId', isEqualTo: widget.staffId)
              .orderBy('date', descending: true)
              .limit(10)
              .snapshots(),

          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return const CircularProgressIndicator();
            final docs = snapshot.data?.docs ?? [];

            if (docs.isEmpty) return const Text("No reviews yet.");

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: docs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final data = docs[index].data() as Map<String, dynamic>;
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[100]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            data['customerName'] ?? 'Anonymous',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Row(
                            children: List.generate(
                              5,
                              (i) => Icon(
                                Icons.star,
                                size: 14,
                                color: i < (data['rating'] ?? 0)
                                    ? Colors.amber
                                    : Colors.grey[300],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        data['feedback'] ?? '',
                        style: const TextStyle(color: Colors.black87),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildPerformanceGraph() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('bookings')
          .where('staffId', isEqualTo: widget.staffId)
          .where(
            'date',
            isGreaterThan: DateTime.now().subtract(const Duration(days: 180)),
          )
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        final docs = snapshot.data!.docs;

        // Initialize counts for last 6 months
        // Map key format: "YYYY-M"
        Map<String, int> monthlyCounts = {};
        List<String> monthLabels = [];

        DateTime now = DateTime.now();
        for (int i = 5; i >= 0; i--) {
          // get month i months ago
          // Handle year rollover logic implicitly by DateTime constructor
          DateTime d = DateTime(now.year, now.month - i, 1);
          String key = "${d.year}-${d.month}";
          monthlyCounts[key] = 0;
          monthLabels.add(_getMonthName(d.month));
        }

        for (var doc in docs) {
          final date = (doc['date'] as Timestamp).toDate();
          String key = "${date.year}-${date.month}";
          if (monthlyCounts.containsKey(key)) {
            monthlyCounts[key] = monthlyCounts[key]! + 1;
          }
        }

        List<int> values = monthlyCounts.values.toList();

        // Check if we have any data to show
        bool hasData = values.any((c) => c > 0);

        int maxCount = hasData
            ? values.reduce((curr, next) => curr > next ? curr : next)
            : 1;
        if (maxCount == 0) maxCount = 1;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Performance (Last 6 Months)",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 16),
              hasData
                  ? SizedBox(
                      height: 150,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(6, (index) {
                          final count = values[index];
                          final height =
                              (count / maxCount) * 120; // Max height 120
                          final label = monthLabels[index];

                          return Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                width: 30, // Wider bars for months
                                height: height < 10 ? 10 : height, // Min height
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.7),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                label,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    )
                  : const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Text(
                          "No bookings in last 6 months",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
            ],
          ),
        );
      },
    );
  }

  String _getMonthName(int month) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return months[month - 1];
  }
}
