import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../routes/app_routes.dart';
import 'customer_chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  final GlobalKey homeKey = GlobalKey();
  final GlobalKey servicesKey = GlobalKey();
  final GlobalKey aboutKey = GlobalKey();
  final GlobalKey contactKey = GlobalKey();

  bool _isSearching = false;
  bool _isAboutFlipped = false;

  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;
  late AnimationController _glitterController;
  late Animation<double> _glitterAnimation;

  /// Luxury Theme Colors (Beige + Burgundy)
  static const Color burgundy = Color(0xFF800020);
  static const Color beige = Color(0xFFF5F5DC);
  static const Color lightBeige = Color(0xFFFAF8F3);
  static const Color darkBrown = Color(0xFF4A2C2A);
  static const Color gold = Color(0xFFD4AF37);
  // Unused color removed

  /// Hero Slides (Images Only)
  final List<String> _heroSlides = [
    'assets/images/women.jpg',
    'assets/images/home_nail.png',
    'assets/images/relax.jpg',
    'assets/images/style.jpg',
  ];

  /// MAIN SERVICE CATEGORIES
  final List<Map<String, String>> mainCategories = [
    {"title": "Hair Services", "image": "assets/images/hair_service.jpg"},
    {
      "title": "Facial & Skin Care Services",
      "image": "assets/images/facial.jpg",
    },
    {"title": "Spa & Relaxation Services", "image": "assets/images/spa.jpg"},
    {"title": "Grooming Services", "image": "assets/images/grooming.jpg"},
    {"title": "Makeup & Styling Services", "image": "assets/images/makeup.jpg"},
    {
      "title": "Nail & Hand Care Services",
      "image": "assets/images/hand_care.jpg",
    },
    {
      "title": "Special & Premium Services",
      "image": "assets/images/special.jpg",
    },
  ];

  List<Map<String, String>> _filteredCategories = [];
  Stream<DocumentSnapshot>? _chatStream;
  String? _userName;

  void scrollTo(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: lightBeige,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: burgundy.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.logout, color: burgundy, size: 24),
            ),
            const SizedBox(width: 12),
            const Text(
              "Confirm Logout",
              style: TextStyle(
                fontFamily: 'Playfair Display',
                fontWeight: FontWeight.bold,
                color: darkBrown,
              ),
            ),
          ],
        ),
        content: const Text(
          "Are you sure you want to logout?",
          style: TextStyle(fontFamily: 'Lato', color: darkBrown, fontSize: 15),
        ),
        actions: [
          TextButton(
            child: Text(
              "Cancel",
              style: TextStyle(
                color: darkBrown.withOpacity(0.7),
                fontFamily: 'Lato',
                fontWeight: FontWeight.w600,
              ),
            ),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: burgundy,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text(
              "Logout",
              style: TextStyle(fontFamily: 'Lato', fontWeight: FontWeight.bold),
            ),
            onPressed: () async {
              if (context.mounted) {
                // Close the dialog first
                Navigator.pop(context);

                // Sign out
                await FirebaseAuth.instance.signOut();

                // Then navigate
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
    );
  }

  void _filterServices(String query) {
    setState(() {
      if (query.isEmpty) {
        // If in search mode, empty query means no results shown (professional approach)
        // If not in search mode, show all categories
        _filteredCategories = _isSearching ? [] : List.from(mainCategories);
      } else {
        _filteredCategories = mainCategories
            .where(
              (category) => category['title']!.toLowerCase().contains(
                query.toLowerCase(),
              ),
            )
            .toList();
      }
    });
  }

  void _initAnimations() {}

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      _currentPage = (_currentPage + 1) % _heroSlides.length;
      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Precache images for smoother transition
    for (String image in _heroSlides) {
      precacheImage(AssetImage(image), context);
    }
  }

  @override
  void initState() {
    super.initState();
    _filteredCategories = List.from(mainCategories);

    _glitterController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _glitterAnimation = Tween<double>(begin: -2.0, end: 2.0).animate(
      CurvedAnimation(parent: _glitterController, curve: Curves.linear),
    );

    _initAnimations();

    // Defer heavy start-up logic to avoid blocking the transition animation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId != null) {
        _chatStream = FirebaseFirestore.instance
            .collection('user_chats')
            .doc(userId)
            .snapshots();

        // Fetch user name
        FirebaseFirestore.instance.collection('users').doc(userId).get().then((
          doc,
        ) {
          if (doc.exists && mounted) {
            setState(() {
              _userName = doc.data()?['name'];
            });
          }
        });

        if (mounted) setState(() {});
      }

      _startTimer();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    _glitterController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // final isMobile = screenWidth < 600; // isMobile is no longer used directly in the new build structure

    return Scaffold(
      backgroundColor: beige,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(screenWidth),

          /// 0. Welcome Section
          if (_userName != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(left: 20, top: 10, bottom: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Welcome, $_userName ✨",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Playfair Display',
                        color: darkBrown,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Glow • Care • Shine",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: burgundy.withOpacity(0.6),
                        fontFamily: 'Lato',
                        letterSpacing: 2.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          /// 1. Hero Section
          SliverToBoxAdapter(child: _buildAnimatedHero(screenWidth)),

          const SliverToBoxAdapter(child: SizedBox(height: 15)),

          /// 3. Glitter Sentence
          SliverToBoxAdapter(child: _buildGlitterSentence(screenWidth)),

          const SliverToBoxAdapter(child: SizedBox(height: 15)),

          /// 4. Services Grid / Messages
          _buildServiceSliver(screenWidth),

          /// 5. About Section
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
          SliverToBoxAdapter(child: _buildAboutFlipSection(screenWidth)),

          /// 6. Contact Section
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
          SliverToBoxAdapter(child: _buildContactSection(screenWidth)),

          const SliverToBoxAdapter(child: SizedBox(height: 60)),
        ],
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildSliverAppBar(double screenWidth) {
    return SliverAppBar(
      backgroundColor: beige,
      elevation: 0,
      expandedHeight: 80,
      floating: true,
      pinned: true,
      centerTitle: false,
      title: _isSearching ? _buildSearchField() : _buildGlitterTitle(),
      actions: _isSearching ? [] : _buildAppBarActions(),
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: burgundy.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              autofocus: true,
              onChanged: _filterServices,
              style: const TextStyle(fontFamily: 'Lato', fontSize: 15),
              decoration: InputDecoration(
                hintText: "Search services...",
                hintStyle: TextStyle(color: darkBrown.withOpacity(0.4)),
                prefixIcon: const Icon(Icons.search, color: burgundy, size: 22),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: burgundy, size: 22),
            onPressed: () {
              setState(() {
                _isSearching = false;
                _searchController.clear();
                _filterServices("");
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGlitterTitle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/logo.png',
          height: 60,
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.spa, color: burgundy, size: 45),
        ),
        const SizedBox(width: 12),
        AnimatedBuilder(
          animation: _glitterAnimation,
          builder: (context, child) {
            return ShaderMask(
              shaderCallback: (bounds) {
                return LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: const [burgundy, burgundy, gold, burgundy, burgundy],
                  stops: [
                    0.0,
                    (_glitterAnimation.value - 0.3).clamp(0.0, 1.0),
                    _glitterAnimation.value.clamp(0.0, 1.0),
                    (_glitterAnimation.value + 0.3).clamp(0.0, 1.0),
                    1.0,
                  ],
                ).createShader(bounds);
              },
              child: const Text(
                "ZenGlow",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 36,
                  fontFamily: 'Playfair Display',
                  letterSpacing: 1.5,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  List<Widget> _buildAppBarActions() {
    return [
      IconButton(
        icon: const Icon(Icons.search, color: burgundy),
        onPressed: () => setState(() => _isSearching = true),
      ),
      StreamBuilder<DocumentSnapshot>(
        stream: _chatStream,
        builder: (context, snapshot) {
          bool hasNewMessage = false;
          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            if (data['lastMessageSender'] == 'support') {
              hasNewMessage = true;
            }
          }
          return Stack(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: burgundy,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CustomerChatScreen(),
                    ),
                  );
                },
              ),
              if (hasNewMessage)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      IconButton(
        icon: const Icon(Icons.logout_rounded, color: burgundy),
        onPressed: () => _confirmLogout(context),
      ),
    ];
  }

  Widget _buildGlitterSentence(double screenWidth) {
    return AnimatedBuilder(
      animation: _glitterAnimation,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: const [burgundy, burgundy, gold, burgundy, burgundy],
              stops: [
                0.0,
                (_glitterAnimation.value - 0.3).clamp(0.0, 1.0),
                _glitterAnimation.value.clamp(0.0, 1.0),
                (_glitterAnimation.value + 0.3).clamp(0.0, 1.0),
                1.0,
              ],
            ).createShader(bounds);
          },
          child: Center(
            child: Text(
              "Our Premium Services",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: screenWidth < 600 ? 26 : 32,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                fontFamily: 'Playfair Display',
                fontStyle: FontStyle.italic,
                letterSpacing: 1.2,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAboutFlipSection(double screenWidth) {
    final isMobile = screenWidth < 600;
    return Container(
      key: aboutKey,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 24 : 80),
      child: Column(
        children: [
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [burgundy, darkBrown],
            ).createShader(bounds),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                _isAboutFlipped ? "Our Story" : "About Us",
                key: ValueKey(_isAboutFlipped),
                style: TextStyle(
                  fontSize: isMobile ? 36 : 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Playfair Display',
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),
          GestureDetector(
            onTap: () => setState(() => _isAboutFlipped = !_isAboutFlipped),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 600),
              transitionBuilder: (Widget child, Animation<double> animation) {
                final rotate = Tween(
                  begin: 3.1415,
                  end: 0.0,
                ).animate(animation);
                return AnimatedBuilder(
                  animation: rotate,
                  child: child,
                  builder: (context, child) {
                    final isBack = child?.key == const ValueKey('back');
                    // New child (animation 0->1, rotate 180->0)
                    // If front: we want it to end at 0.
                    // If back: we want it to end at -180 (so combined with its internal 180 it's 0).
                    final value = isBack ? rotate.value - 3.1415 : rotate.value;
                    return Transform(
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(value),
                      alignment: Alignment.center,
                      child: child,
                    );
                  },
                );
              },
              child: _isAboutFlipped
                  ? _buildStoryBack(isMobile, key: const ValueKey('back'))
                  : _buildAboutFront(isMobile, key: const ValueKey('front')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutFront(bool isMobile, {Key? key}) {
    return Container(
      key: key,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: burgundy.withOpacity(0.12),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.spa, color: burgundy, size: 40),
              SizedBox(width: 16),
              Icon(Icons.auto_awesome, color: gold, size: 36),
            ],
          ),
          const SizedBox(height: 30),
          const Text(
            "ZenGlow is your premier destination for luxury beauty and wellness. We combine traditional techniques with modern innovation to deliver unparalleled experiences.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkBrown,
              fontSize: 16,
              height: 1.8,
              fontFamily: 'Lato',
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "(Tap to see our story)",
            style: TextStyle(
              color: gold,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              fontFamily: 'Lato',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoryBack(bool isMobile, {Key? key}) {
    // Reverse the horizontal flip for child text
    return Transform(
      key: key,
      alignment: Alignment.center,
      transform: Matrix4.identity()..rotateY(3.1415),
      child: Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: burgundy,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: burgundy.withOpacity(0.3),
              blurRadius: 30,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: const Column(
          children: [
            SizedBox(height: 20),
            Text(
              "ZenGlow was born from a vision to create a sanctuary where beauty meets wellness. Our journey began with a simple mission: to provide world-class beauty services that nurture both body and soul. Today, we stand as a premier destination for those seeking the finest professional care.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                height: 1.8,
                color: Colors.white,
                fontFamily: 'Lato',
              ),
            ),
            SizedBox(height: 20),
            Text(
              "(Tap to return)",
              style: TextStyle(
                color: gold,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                fontFamily: 'Lato',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Helper Widgets ---

  // Placeholder for _buildAnimatedHero
  Widget _buildAnimatedHero(double screenWidth) {
    final isMobile = screenWidth < 600;
    return Container(
      key: homeKey,
      height: isMobile ? 500 : 700,
      width: double.infinity,
      margin: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 40,
        vertical: 20,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: burgundy.withOpacity(0.3),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: _heroSlides.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemBuilder: (context, index) {
                final imagePath = _heroSlides[index];
                return _buildHeroSlide(imagePath, isMobile);
              },
            ),

            /// Enhanced Page Indicators
            Positioned(
              bottom: 30,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _heroSlides.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == index ? 40 : 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _currentPage == index
                          ? gold
                          : Colors.white.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceSliver(double screenWidth) {
    final isMobile = screenWidth < 600;

    if (_isSearching && _searchController.text.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 100),
          child: Column(
            children: [
              Icon(Icons.search, size: 80, color: burgundy.withOpacity(0.15)),
              const SizedBox(height: 20),
              Text(
                "Type to search services...",
                style: TextStyle(
                  fontSize: 18,
                  color: darkBrown.withOpacity(0.4),
                  fontFamily: 'Playfair Display',
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_filteredCategories.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(
                Icons.search_off,
                size: 80,
                color: burgundy.withOpacity(0.3),
              ),
              const SizedBox(height: 20),
              Text(
                "No services found",
                style: TextStyle(
                  fontSize: 18,
                  color: darkBrown.withOpacity(0.6),
                  fontFamily: 'Lato',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 40),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isMobile ? 2 : (screenWidth > 1200 ? 4 : 3),
          crossAxisSpacing: isMobile ? 20 : 40,
          mainAxisSpacing: isMobile ? 30 : 50,
          childAspectRatio: 0.85,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          return _buildCircleCategory(_filteredCategories[index], index);
        }, childCount: _filteredCategories.length),
      ),
    );
  }

  /// Build Individual Hero Slide
  Widget _buildHeroSlide(String imagePath, bool isMobile) {
    return Stack(
      children: [
        /// Background Image
        Positioned.fill(
          child: Image.asset(
            imagePath,
            fit: BoxFit.cover,
            cacheWidth: 800, // Optimize memory for large assets
            errorBuilder: (_, __, ___) => Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [burgundy.withOpacity(0.2), beige.withOpacity(0.5)],
                ),
              ),
              child: Icon(
                Icons.spa,
                size: 120,
                color: burgundy.withOpacity(0.3),
              ),
            ),
          ),
        ),

        /// Subtle Gradient Bottom Fade (Better for Indicators)
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.center,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.4)],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// ================= Enhanced Circle Category Card =================
  Widget _buildCircleCategory(Map<String, String> category, int index) {
    return _CategoryCard(category: category, index: index);
  }

  /// ================= CONTACT SECTION =================
  Widget _buildContactSection(double screenWidth) {
    final isMobile = screenWidth < 600;
    return Container(
      key: contactKey,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 24 : 80),
      child: Column(
        children: [
          const _SectionHeader(title: "Get In Touch"),
          const SizedBox(height: 40),

          /// Contact Cards - Horizontal Compact Layout
          Container(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: _buildCompactContactCard(
                    Icons.email_rounded,
                    "Email",
                    "support@zenglow.com",
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildCompactContactCard(
                    Icons.phone_rounded,
                    "Call",
                    "+91 98765 43210",
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildCompactContactCard(
                    Icons.location_on_rounded,
                    "Visit",
                    "123 Beauty Street",
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Removed unused _buildContactCard

  // Removed unused _buildChatFAB

  Widget _buildCompactContactCard(IconData icon, String title, String info) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: burgundy.withOpacity(0.2), width: 2),
        boxShadow: [
          BoxShadow(
            color: burgundy.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: burgundy.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: burgundy, size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: burgundy,
              fontFamily: 'Playfair Display',
            ),
          ),
          const SizedBox(height: 6),
          Text(
            info,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: darkBrown,
              fontFamily: 'Lato',
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatefulWidget {
  final Map<String, String> category;
  final int index;

  const _CategoryCard({required this.category, required this.index});

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  bool isHovered = false;
  bool isPressed = false;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (widget.index * 50)),
      curve: Curves.easeOutCubic,
      builder: (_, double value, child) {
        return Transform.scale(
          scale: 0.7 + (value * 0.3),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => isHovered = true),
        onExit: (_) => setState(() => isHovered = false),
        child: GestureDetector(
          onTapDown: (_) => setState(() => isPressed = true),
          onTapUp: (_) => setState(() => isPressed = false),
          onTapCancel: () => setState(() => isPressed = false),
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRoutes.subServices,
              arguments: widget.category['title']!,
            );
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            transform: Matrix4.identity()
              ..scale(isPressed ? 0.95 : (isHovered ? 1.05 : 1.0)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Enhanced Circle Image with Gradient Overlay
                RepaintBoundary(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _HomeScreenState.burgundy.withOpacity(
                            isHovered ? 0.5 : 0.35,
                          ),
                          blurRadius: isHovered ? 30 : 25,
                          offset: Offset(0, isHovered ? 15 : 12),
                        ),
                        BoxShadow(
                          color: _HomeScreenState.gold.withOpacity(
                            isHovered ? 0.35 : 0.25,
                          ),
                          blurRadius: isHovered ? 25 : 20,
                          spreadRadius: isHovered ? 5 : 3,
                        ),
                      ],
                      border: Border.all(
                        color: _HomeScreenState.gold.withOpacity(
                          isHovered ? 0.8 : 0.6,
                        ),
                        width: 4,
                      ),
                    ),
                    child: ClipOval(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Base Image
                          Image.asset(
                            widget.category['image']!,
                            fit: BoxFit.cover,
                            cacheWidth: 300,
                          ),

                          // Gradient Overlay
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withOpacity(0.3),
                                  _HomeScreenState.burgundy.withOpacity(
                                    isHovered ? 0.7 : 0.6,
                                  ),
                                ],
                                stops: const [0.0, 0.5, 1.0],
                              ),
                            ),
                          ),

                          // "Explore" Button Overlay
                          Positioned(
                            bottom: 12,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 200),
                                opacity: isHovered ? 1.0 : 0.9,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeOutBack,
                                  transform: Matrix4.identity()
                                    ..translate(0.0, isHovered ? -3.0 : 0.0),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _HomeScreenState.burgundy
                                            .withOpacity(0.4),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Explore',
                                        style: TextStyle(
                                          color: _HomeScreenState.burgundy,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.arrow_forward,
                                        color: _HomeScreenState.burgundy,
                                        size: 14,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                /// Title
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      widget.category['title']!,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: isHovered
                            ? _HomeScreenState.burgundy.withOpacity(0.9)
                            : _HomeScreenState.burgundy,
                        fontFamily: 'Lato',
                        height: 1.3,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 40,
        vertical: 20,
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: isMobile ? 24 : 32,
          fontWeight: FontWeight.bold,
          color: _HomeScreenState.burgundy,
          fontFamily: 'Playfair Display',
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
