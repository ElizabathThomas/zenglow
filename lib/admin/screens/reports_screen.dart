import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../theme/admin_colors.dart';
import '../theme/admin_textstyle.dart';
import '../../services/admin_service.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final AdminService _adminService = AdminService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        title: const Text(
          'Business Reports',
          style: TextStyle(
            color: AdminColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AdminColors.primary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Native Staggered Animations
            _buildAnimatedItem(index: 1, child: _buildMonthlyStats()),
            const SizedBox(height: 24),

            _buildAnimatedItem(
              index: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Yearly Performance',
                    style: AdminTextStyle.headline,
                  ),
                  const SizedBox(height: 16),
                  _buildYearlyChart(),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _buildAnimatedItem(
              index: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Top Performing Services',
                    style: AdminTextStyle.headline,
                  ),
                  const SizedBox(height: 16),
                  _buildPopularityList(),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _buildAnimatedItem(
              index: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: Color(0xFFD4AF37),
                        size: 28,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Customer Ratings & Feedback',
                        style: AdminTextStyle.headline,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildRatingsSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper for native staggered entry animations
  Widget _buildAnimatedItem({required int index, required Widget child}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 500 + (index * 100)),
      curve: Curves.easeOutQuart,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 40 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  Widget _buildMonthlyStats() {
    return StreamBuilder<Map<String, dynamic>>(
      stream: _adminService.getMonthlyStats(),
      builder: (context, snapshot) {
        final data = snapshot.data ?? {};
        final revenue = (data['currentMonthRevenue'] ?? 0).toDouble();
        final growth = (data['growth'] ?? 0).toDouble();
        final isPositive = growth >= 0;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AdminColors.primary, Color(0xFF600015)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AdminColors.primary.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.calendar_month,
                      color: Colors.white,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isPositive
                          ? Colors.green.withOpacity(0.2)
                          : Colors.red.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isPositive ? Colors.green : Colors.red,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isPositive ? Icons.trending_up : Icons.trending_down,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${growth.abs().toStringAsFixed(1)}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'This Month\'s Income',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '₹${revenue.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Playfair Display',
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildYearlyChart() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _adminService.getYearlyRevenueGraph(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final data = snapshot.data!;
        List<FlSpot> spots = [];
        double maxY = 0;
        for (var i = 0; i < data.length; i++) {
          final rev = (data[i]['revenue'] as double);
          if (rev > maxY) maxY = rev;
          spots.add(FlSpot(i.toDouble(), rev));
        }
        maxY = maxY * 1.2;
        if (maxY == 0) maxY = 10000;

        return Container(
          height: 300,
          padding: const EdgeInsets.fromLTRB(20, 30, 20, 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: maxY / 5,
                getDrawingHorizontalLine: (value) =>
                    FlLine(color: Colors.grey.withOpacity(0.1), strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      int index = value.toInt();
                      if (index >= 0 && index < data.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            data[index]['month'].toString().substring(0, 3),
                            style: TextStyle(
                              color: AdminColors.textSecondary.withOpacity(0.7),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      }
                      return const SizedBox();
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              minX: 0,
              maxX: 11,
              minY: 0,
              maxY: maxY,
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  gradient: const LinearGradient(
                    colors: [AdminColors.primary, AdminColors.accent],
                  ),
                  barWidth: 4,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, barData, index) {
                      return FlDotCirclePainter(
                        radius: 4,
                        color: Colors.white,
                        strokeWidth: 2,
                        strokeColor: AdminColors.primary,
                      );
                    },
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [
                        AdminColors.primary.withOpacity(0.3),
                        AdminColors.primary.withOpacity(0.0),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPopularityList() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _adminService.getServicePopularity(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        final services = snapshot.data!;

        if (services.isEmpty) {
          return const Center(child: Text('No data available'));
        }

        return Column(
          children: services.asMap().entries.map((entry) {
            final index = entry.key;
            final s = entry.value;

            // Jewelry Colors for Top Rankings
            final List<Color> jewelryColors = [
              const Color(0xFFD4AF37), // Gold
              const Color(0xFFC0C0C0), // Silver
              const Color(0xFFCD7F32), // Bronze
              const Color(0xFF50C878), // Emerald
              const Color(0xFF4A90E2), // Sapphire
            ];

            final color = jewelryColors[index % jewelryColors.length];

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  _UniqueRankShape(index: index, color: color),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s['name'], style: AdminTextStyle.bodyBold),
                        const SizedBox(height: 4),
                        Text(
                          '${s['bookings']} total bookings',
                          style: AdminTextStyle.bodySecondary.copyWith(
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '₹${(s['revenue'] as double).toStringAsFixed(0)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: index == 0
                          ? AdminColors.primary
                          : AdminColors.textPrimary,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildRatingsSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('reviews')
          .orderBy('date', descending: true)
          .limit(20)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 200,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: CircularProgressIndicator(color: AdminColors.primary),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  Icons.rate_review_outlined,
                  size: 64,
                  color: AdminColors.textSecondary.withOpacity(0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'No reviews yet',
                  style: AdminTextStyle.bodyBold.copyWith(
                    color: AdminColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Customer feedback will appear here',
                  style: AdminTextStyle.bodySecondary.copyWith(fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        final reviews = snapshot.data!.docs;

        return Column(
          children: reviews.asMap().entries.map((entry) {
            final index = entry.key;
            final doc = entry.value;
            final data = doc.data() as Map<String, dynamic>;
            final rating = data['rating'] ?? 0;
            final feedback = data['feedback'] ?? '';
            final customerName = data['customerName'] ?? 'Anonymous';
            final timestamp = data['date'] as Timestamp?;
            final timeAgo = timestamp != null
                ? timeago.format(timestamp.toDate())
                : 'Recently';

            // Color coding based on rating
            Color ratingColor;
            Color bgColor;
            String badge;
            IconData badgeIcon;

            if (rating == 5) {
              ratingColor = const Color(0xFF10B981); // Green
              bgColor = const Color(0xFFECFDF5);
              badge = 'Excellent';
              badgeIcon = Icons.emoji_events;
            } else if (rating == 4) {
              ratingColor = const Color(0xFF3B82F6); // Blue
              bgColor = const Color(0xFFEFF6FF);
              badge = 'Great';
              badgeIcon = Icons.thumb_up;
            } else if (rating == 3) {
              ratingColor = const Color(0xFFF59E0B); // Amber
              bgColor = const Color(0xFFFEF3C7);
              badge = 'Good';
              badgeIcon = Icons.sentiment_satisfied;
            } else {
              ratingColor = const Color(0xFFEF4444); // Red
              bgColor = const Color(0xFFFEE2E2);
              badge = 'Needs Attention';
              badgeIcon = Icons.flag;
            }

            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: Duration(milliseconds: 300 + (index * 80)),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 20 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: ratingColor.withOpacity(0.2),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: ratingColor.withOpacity(0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Customer Avatar
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                ratingColor,
                                ratingColor.withOpacity(0.7),
                              ],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              customerName[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                customerName,
                                style: AdminTextStyle.bodyBold.copyWith(
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                timeAgo,
                                style: AdminTextStyle.bodySecondary.copyWith(
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Rating Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: ratingColor.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(badgeIcon, size: 14, color: ratingColor),
                              const SizedBox(width: 4),
                              Text(
                                badge,
                                style: TextStyle(
                                  color: ratingColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Star Rating Display
                    Row(
                      children: List.generate(5, (i) {
                        return Icon(
                          i < rating ? Icons.star : Icons.star_border,
                          color: const Color(0xFFD4AF37), // Gold
                          size: 20,
                        );
                      }),
                    ),
                    if (feedback.isNotEmpty) const SizedBox(height: 12),
                    if (feedback.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AdminColors.background,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          feedback,
                          style: AdminTextStyle.bodyMain.copyWith(
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

// Custom Shape Widget for Rankings
class _UniqueRankShape extends StatelessWidget {
  final int index;
  final Color color;

  const _UniqueRankShape({required this.index, required this.color});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Widget shape;

    switch (index) {
      case 0:
        icon = Icons.emoji_events;
        shape = _CircleShape(color: color, icon: icon);
        break;
      case 1:
        icon = Icons.workspace_premium;
        shape = _SquareShape(color: color, icon: icon);
        break;
      case 2:
        icon = Icons.military_tech;
        shape = _RoundedShape(color: color, icon: icon);
        break;
      case 3:
        icon = Icons.diamond;
        shape = _DiamondShape(color: color, icon: icon);
        break;
      case 4:
        icon = Icons.auto_awesome;
        shape = _SquircleShape(color: color, icon: icon);
        break;
      default:
        icon = Icons.star;
        shape = _CircleShape(color: color, icon: icon);
    }

    return shape;
  }
}

class _CircleShape extends StatelessWidget {
  final Color color;
  final IconData icon;
  const _CircleShape({required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}

class _SquareShape extends StatelessWidget {
  final Color color;
  final IconData icon;
  const _SquareShape({required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}

class _RoundedShape extends StatelessWidget {
  final Color color;
  final IconData icon;
  const _RoundedShape({required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}

class _DiamondShape extends StatelessWidget {
  final Color color;
  final IconData icon;
  const _DiamondShape({required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.785, // 45 degrees
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Transform.rotate(
          angle: -0.785,
          child: Icon(icon, color: color, size: 20),
        ),
      ),
    );
  }
}

class _SquircleShape extends StatelessWidget {
  final Color color;
  final IconData icon;
  const _SquircleShape({required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}
