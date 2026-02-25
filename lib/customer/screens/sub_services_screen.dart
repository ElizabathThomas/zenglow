import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/service_model.dart';
import '../../routes/app_routes.dart';

class SubServicesScreen extends StatefulWidget {
  final String category;

  const SubServicesScreen({super.key, required this.category});

  @override
  State<SubServicesScreen> createState() => _SubServicesScreenState();
}

class _SubServicesScreenState extends State<SubServicesScreen>
    with TickerProviderStateMixin {
  late AnimationController _glitterController;
  late Stream<QuerySnapshot> _servicesStream;

  /// Luxury Theme Colors
  static const Color burgundy = Color(0xFF800020);
  static const Color beige = Color(0xFFF5F5DC);
  static const Color darkBrown = Color(0xFF4A2C2A);
  static const Color gold = Color(0xFFD4AF37);

  @override
  void initState() {
    super.initState();

    _glitterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _servicesStream = FirebaseFirestore.instance
        .collection('services')
        .where('category', isEqualTo: widget.category.trim())
        .snapshots();
  }

  @override
  void dispose() {
    _glitterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: burgundy,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.category.toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            fontFamily: 'Playfair Display',
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          _buildHeader(isMobile),
          const SizedBox(height: 20),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _servicesStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _buildErrorState(snapshot.error.toString());
                }

                final docs = snapshot.data?.docs ?? [];
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: snapshot.connectionState == ConnectionState.waiting
                      ? _buildLoadingState()
                      : docs.isEmpty
                      ? _buildEmptyState()
                      : GridView.builder(
                          key: const ValueKey('grid'),
                          padding: EdgeInsets.all(isMobile ? 20 : 40),
                          itemCount: docs.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: isMobile
                                    ? 2
                                    : (screenWidth < 1024 ? 3 : 4),
                                mainAxisSpacing: 40,
                                crossAxisSpacing: 40,
                                childAspectRatio: isMobile ? 0.75 : 0.85,
                              ),
                          itemBuilder: (context, index) {
                            final service = SubService.fromDocument(
                              docs[index],
                            );
                            return _buildServiceCircle(
                              service,
                              index,
                              isMobile,
                            );
                          },
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ================= BACK BUTTON =================

  Widget _buildHeader(bool isMobile) {
    return Column(
      children: [
        Text(
          "CUSTOMIZABLE",
          style: TextStyle(color: darkBrown.withOpacity(0.5), letterSpacing: 4),
        ),
        const SizedBox(height: 10),

        /// Glitter Header
        AnimatedBuilder(
          animation: _glitterController,
          builder: (_, __) {
            return ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: [
                  gold.withOpacity(0.4 + _glitterController.value * 0.6),
                  Colors.white,
                  gold.withOpacity(0.4 + _glitterController.value * 0.6),
                ],
              ).createShader(bounds),
              child: Text(
                "CHOOSE YOUR SERVICE",
                style: TextStyle(
                  fontSize: isMobile ? 24 : 32,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Playfair Display',
                  color: Colors.white,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // ================= SERVICE CIRCLE =================

  Widget _buildServiceCircle(SubService service, int index, bool isMobile) {
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 200 + (index % 10) * 30),
      builder: (_, double value, child) {
        return Transform.scale(
          scale: 0.7 + (value * 0.3),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: GestureDetector(
        onTap: () {
          Navigator.pushNamed(context, AppRoutes.booking, arguments: service);
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            /// BURGUNDY CIRCLE AVATAR
            RepaintBoundary(
              child: Container(
                width: isMobile ? 120 : 160,
                height: isMobile ? 120 : 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: burgundy,
                  boxShadow: [
                    BoxShadow(color: burgundy.withOpacity(0.6), blurRadius: 25),
                    BoxShadow(color: gold.withOpacity(0.3), blurRadius: 20),
                  ],
                ),

                /// GOLD GLITTER TEXT
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: AnimatedBuilder(
                      animation: _glitterController,
                      builder: (_, __) {
                        return ShaderMask(
                          shaderCallback: (bounds) => LinearGradient(
                            colors: [
                              gold.withOpacity(
                                0.5 + _glitterController.value * 0.5,
                              ),
                              Colors.white,
                              gold.withOpacity(
                                0.5 + _glitterController.value * 0.5,
                              ),
                            ],
                          ).createShader(bounds),
                          child: Text(
                            service.name,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: isMobile ? 13 : 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Playfair Display',
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            /// PRICE BADGE
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: beige,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: gold, width: 1.5),
              ),
              child: Text(
                "₹${service.price}",
                style: const TextStyle(
                  color: burgundy,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 6),

            /// Duration
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.access_time,
                  size: 14,
                  color: burgundy.withOpacity(0.8),
                ),
                const SizedBox(width: 4),
                Text(
                  service.duration,
                  style: TextStyle(
                    color: darkBrown.withOpacity(0.8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ================= STATES =================

  Widget _buildLoadingState() {
    return Center(
      key: const ValueKey('loading'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _glitterController,
            builder: (context, child) {
              return Transform.scale(
                scale: 1.0 + (_glitterController.value * 0.1),
                child: Opacity(
                  opacity: 0.5 + (_glitterController.value * 0.5),
                  child: const Icon(Icons.spa, color: gold, size: 60),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          const Text(
            "Discovering Services...",
            style: TextStyle(
              color: burgundy,
              fontFamily: 'Playfair Display',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      key: const ValueKey('empty'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.spa_outlined, size: 80, color: burgundy.withOpacity(0.2)),
          const SizedBox(height: 20),
          const Text(
            "No services available at this moment.",
            style: TextStyle(
              color: burgundy,
              fontFamily: 'Playfair Display',
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      key: const ValueKey('error'),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 60),
            const SizedBox(height: 16),
            const Text(
              "Something went wrong",
              style: TextStyle(
                color: burgundy,
                fontWeight: FontWeight.bold,
                fontSize: 18,
                fontFamily: 'Playfair Display',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(color: darkBrown.withOpacity(0.6), fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
