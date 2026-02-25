import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../screens/admin_capacity_screen.dart';
import '../screens/admin_chat_list_screen.dart';
import '../screens/customers_screen.dart';
import '../screens/admin_service_categories_screen.dart'; // Updated
import '../screens/staff_management_screen.dart';
import '../screens/bookings_screen.dart';
import '../screens/payments_screen.dart';
import '../screens/reports_screen.dart';

class DashboardContent extends StatefulWidget {
  final Function(int)? onTabSwitch;
  const DashboardContent({super.key, this.onTabSwitch});

  @override
  State<DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<DashboardContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Stream<Map<String, dynamic>> _statsStream;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();
    _statsStream = AdminService().getBusinessStats();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, dynamic>>(
      stream: _statsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF800020)),
          );
        }
        final stats = snapshot.data ?? {};

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildModernHeader(),
              const SizedBox(height: 24),
              _buildPremiumGrid(context, stats),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModernHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WELCOME BACK,',
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 3,
              color: Color(0xFFD4AF37), // Gold accent
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Admin',
            style: TextStyle(
              fontSize: 42,
              fontFamily: 'Playfair Display',
              fontWeight: FontWeight.bold,
              color: Color(0xFFF5F5DC), // Beige
              letterSpacing: -1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumGrid(BuildContext context, Map<String, dynamic> stats) {
    final items = [
      {
        'title': 'CUSTOMERS',
        'value': stats['totalCustomers']?.toString() ?? '...',
        'icon': Icons.people_outline_rounded,
        'screen': const AdminCustomersScreen(),
        'color': const Color(0xFF800020),
      },
      {
        'title': 'SERVICES',
        'value': stats['totalServices']?.toString() ?? '...',
        'icon': Icons.auto_awesome_outlined,
        'screen': const AdminServiceCategoriesScreen(),
        'color': const Color(0xFFD4AF37),
      },
      {
        'title': 'STAFF',
        'value': stats['totalStaff']?.toString() ?? '...',
        'icon': Icons.badge_outlined,
        'screen': const AdminStaffScreen(),
        'color': const Color(0xFF4A2C2A),
      },
      {
        'title': 'BOOKINGS',
        'value': stats['totalBookings']?.toString() ?? '...',
        'icon': Icons.calendar_month_outlined,
        'screen': const AdminBookingsScreen(),
        'color': const Color(0xFF800020),
      },
      {
        'title': 'PAYMENTS',
        'value': '${stats['totalPaymentsCount'] ?? 0}',
        'icon': Icons.account_balance_wallet_outlined,
        'screen': const AdminPaymentsScreen(),
        'color': const Color(0xFFD4AF37),
      },
      {
        'title': 'CHATS',
        'value': stats['totalChats']?.toString() ?? '...',
        'icon': Icons.chat_bubble_outline_rounded,
        'screen': const AdminChatListScreen(),
        'color': const Color(0xFF4A2C2A),
      },
      {
        'title': 'LIMITS',
        'value': 'Active',
        'icon': Icons.speed_rounded,
        'screen': const AdminCapacityScreen(),
        'color': const Color(0xFF800020),
      },
      {
        'title': 'REPORTS',
        'value': 'View',
        'icon': Icons.bar_chart_rounded,
        'screen': const ReportsScreen(),
        'color': const Color(0xFFD4AF37),
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.25,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            final delay = index * 0.1;
            final animValue = Curves.easeOutBack.transform(
              (_animationController.value - delay).clamp(0.0, 1.0),
            );

            return Transform.translate(
              offset: Offset(0, 50 * (1 - animValue)),
              child: Opacity(
                opacity: animValue.clamp(0.0, 1.0),
                child: _PremiumAdminCard(
                  title: item['title'] as String,
                  value: item['value'] as String,
                  icon: item['icon'] as IconData,
                  onTap: () {
                    // Switch tab if it's a primary tab
                    if (item['title'] == 'SERVICES' &&
                        widget.onTabSwitch != null) {
                      widget.onTabSwitch!(1);
                    } else if (item['title'] == 'CUSTOMERS' &&
                        widget.onTabSwitch != null) {
                      // We don't have a tab for customers yet, but we could add one.
                      // For now, keep as push if no tab exists.
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => item['screen'] as Widget,
                        ),
                      );
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => item['screen'] as Widget,
                        ),
                      );
                    }
                  },
                  baseColor: item['color'] as Color,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _PremiumAdminCard extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final Color baseColor;

  const _PremiumAdminCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.onTap,
    required this.baseColor,
  });

  @override
  State<_PremiumAdminCard> createState() => _PremiumAdminCardState();
}

class _PremiumAdminCardState extends State<_PremiumAdminCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: widget.baseColor.withOpacity(0.12),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            clipBehavior: Clip.antiAlias,
            children: [
              // Shimmer layer
              const Positioned.fill(
                child: IgnorePointer(child: _GlimmerEffect()),
              ),

              // Animated Background Accents
              AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  return Stack(
                    children: [
                      // Top Right Pulsing Circle
                      Positioned(
                        top: -30 * _scaleAnimation.value,
                        right: -30 * _scaleAnimation.value,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                const Color(0xFFD4AF37).withOpacity(0.15),
                                const Color(0xFFD4AF37).withOpacity(0),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Bottom Right Pulsing Circle
                      Positioned(
                        bottom: -40 * (2 - _scaleAnimation.value),
                        right: -20,
                        child: IgnorePointer(
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  widget.baseColor.withOpacity(0.1),
                                  widget.baseColor.withOpacity(0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: widget.baseColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        widget.icon,
                        color: widget.baseColor,
                        size: 28,
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.value,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: widget.baseColor,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.title,
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w900,
                            color: widget.baseColor.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlimmerEffect extends StatefulWidget {
  const _GlimmerEffect();

  @override
  State<_GlimmerEffect> createState() => _GlimmerEffectState();
}

class _GlimmerEffectState extends State<_GlimmerEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return CustomPaint(painter: _ShimmerPainter(_shimmerController.value));
      },
    );
  }
}

class _ShimmerPainter extends CustomPainter {
  final double progress;
  _ShimmerPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withOpacity(0),
          Colors.white.withOpacity(0.15),
          Colors.white.withOpacity(0),
        ],
        stops: const [0.0, 0.5, 1.0],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        transform: GradientRotation(progress * 6.28),
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(28),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_ShimmerPainter oldDelegate) => true;
}
