import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/cloudinary_service.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';
import 'customer_chat_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen>
    with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final AuthService _authService = AuthService();
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;
  late AnimationController _animationController;
  late AnimationController _glitterController;
  Stream<QuerySnapshot>? _recentBookingStream;

  /// Luxury Theme Colors
  static const Color burgundy = Color(0xFF800020);
  static const Color beige = Color(0xFFF5F5DC);
  static const Color lightBeige = Color(0xFFFAF8F3);
  static const Color darkBrown = Color(0xFF4A2C2A);
  static const Color gold = Color(0xFFD4AF37);

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    _glitterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _initStreams();
  }

  void _initStreams() {
    final user = _auth.currentUser;
    if (user != null) {
      // Simplified query to avoid the need for a composite index for now.
      // Composite indexes must be manually created in Firebase Console.
      _recentBookingStream = _firestore
          .collection('bookings')
          .where('userId', isEqualTo: user.uid)
          .limit(1)
          .snapshots();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _glitterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildElegantHeader(context),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  _buildRecentBookingSection(),
                  const SizedBox(height: 12),

                  const SizedBox(height: 24),
                  _buildSectionLabel("SUPPORT & FEEDBACK"),
                  _buildProfessionalActionCard(
                    title: "Help Desk",
                    subtitle: "24/7 Support Team",
                    icon: Icons.support_agent,
                    color: Colors.blueAccent,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CustomerChatScreen(),
                      ),
                    ),
                    delay: 200,
                  ),
                  const SizedBox(height: 16),
                  _buildProfessionalActionCard(
                    title: "Rate Experience",
                    subtitle: "Share your feedback",
                    icon: Icons.star_rate_rounded,
                    color: Colors.amber,
                    onTap: () => _showPendingReviews(context),
                    delay: 400,
                  ),
                  const SizedBox(height: 24),
                  _buildSectionLabel("ACCOUNT SETTINGS"),
                  _buildProfessionalActionCard(
                    title: "Logout",
                    subtitle: "Securely sign out",
                    icon: Icons.logout_rounded,
                    color: Colors.redAccent,
                    onTap: _handleLogout,
                    delay: 600,
                    isLogout: true,
                  ),
                  const SizedBox(height: 40),
                  Center(
                    child: Column(
                      children: [
                        Text(
                          "ZENGLOW v1.0.0",
                          style: TextStyle(
                            color: darkBrown.withOpacity(0.3),
                            fontSize: 12,
                            letterSpacing: 2,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Icon(Icons.spa, color: gold.withOpacity(0.3), size: 24),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildElegantHeader(BuildContext context) {
    final user = _auth.currentUser;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: burgundy,
        gradient: LinearGradient(
          colors: [burgundy, darkBrown],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: burgundy.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 30),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "MY ACCOUNT",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 20,
                          fontFamily: 'serif',
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              /// Profile Card
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        /// Profile Image
                        TweenAnimationBuilder(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 1000),
                          curve: Curves.elasticOut,
                          builder: (context, double value, child) {
                            return Transform.scale(scale: value, child: child);
                          },
                          child: AnimatedBuilder(
                            animation: _glitterController,
                            builder: (context, child) {
                              return Stack(
                                children: [
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: gold.withOpacity(
                                          0.4 + _glitterController.value * 0.3,
                                        ),
                                        width: 2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: gold.withOpacity(0.2),
                                          blurRadius: 10,
                                        ),
                                      ],
                                    ),
                                    child: CircleAvatar(
                                      radius: 38,
                                      backgroundColor: beige,
                                      backgroundImage: user?.photoURL != null
                                          ? NetworkImage(user!.photoURL!)
                                          : null,
                                      child: user?.photoURL == null
                                          ? Text(
                                              user?.email?[0].toUpperCase() ??
                                                  "U",
                                              style: const TextStyle(
                                                fontSize: 30,
                                                color: burgundy,
                                                fontWeight: FontWeight.bold,
                                                fontFamily: 'serif',
                                              ),
                                            )
                                          : null,
                                    ),
                                  ),
                                  if (_isUploading)
                                    const Positioned.fill(
                                      child: CircularProgressIndicator(
                                        color: burgundy,
                                      ),
                                    ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: GestureDetector(
                                      onTap: _pickAndUploadImage,
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: burgundy,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.camera_alt,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 20),

                        /// Name and Role
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.displayName ?? "Dear Customer",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: darkBrown,
                                  fontFamily: 'serif',
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Valued Member",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: darkBrown.withOpacity(0.6),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    size: 14,
                                    color: burgundy.withOpacity(0.7),
                                  ),
                                  const SizedBox(width: 4),
                                  FutureBuilder<UserModel?>(
                                    future: _authService.getUserDetails(),
                                    builder: (context, snap) {
                                      final addr =
                                          snap.data?.address ??
                                          "Update Address";
                                      return Text(
                                        addr, // DYNAMIC ADDRESS
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: darkBrown.withOpacity(0.5),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Divider(color: beige),
                    const SizedBox(height: 20),

                    /// Edit Profile Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _showEditProfileDialog(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: burgundy,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          "Edit Profile",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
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

  Widget _buildRecentBookingSection() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return const SizedBox.shrink();

    return StreamBuilder<QuerySnapshot>(
      stream: _recentBookingStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const SizedBox.shrink();
        }

        final doc = snapshot.data!.docs.first;
        final data = doc.data() as Map<String, dynamic>;
        final serviceName = data['serviceName'] ?? 'Service';
        final category = data['category'] ?? 'General';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionLabel("RECENTLY BOOKED"),
            Container(
              margin: const EdgeInsets.only(bottom: 24),
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [burgundy, burgundy.withOpacity(0.9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: burgundy.withOpacity(0.3),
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          "Your Last Service",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.history,
                        color: Colors.white.withOpacity(0.5),
                        size: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    serviceName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'serif',
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          '/sub-services',
                          arguments: category,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: gold,
                        foregroundColor: darkBrown,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        "Book Again",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        text,
        style: TextStyle(
          color: darkBrown.withOpacity(0.4),
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Future<void> _handleLogout() async {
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
              child: const Icon(Icons.logout, color: burgundy, size: 24),
            ),
            const SizedBox(width: 12),
            const Text(
              "Confirm Logout",
              style: TextStyle(
                fontFamily: 'serif',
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
              await _auth.signOut();
              if (mounted) {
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

  void _showPendingReviews(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: beige,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: darkBrown.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "Rate Your Experience",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                fontFamily: 'serif',
                color: burgundy,
              ),
            ),
            const SizedBox(height: 24),
            Expanded(child: _buildFeedbackList()),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedbackList() {
    final user = _auth.currentUser;
    if (user == null) return const SizedBox();

    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('bookings')
          .where('customerId', isEqualTo: user.uid)
          .where('isRated', isEqualTo: false)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(
            child: CircularProgressIndicator(color: burgundy),
          );

        final docs = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final date = (data['date'] as Timestamp).toDate();
          return date.isBefore(DateTime.now());
        }).toList();

        if (docs.isEmpty) {
          return Center(
            child: Text(
              "No pending reviews. Thank you!",
              style: TextStyle(color: darkBrown.withOpacity(0.5)),
            ),
          );
        }

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: burgundy.withOpacity(0.1)),
              ),
              child: ListTile(
                title: Text(
                  data['serviceName'] ?? "Service",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text("Stylist: ${data['staffName'] ?? 'N/A'}"),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: burgundy,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => _showRatingDialog(context, doc.id, data),
                  child: const Text(
                    "Rate",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showRatingDialog(
    BuildContext context,
    String bookingId,
    Map<String, dynamic> data,
  ) {
    int currentRating = 5;
    final TextEditingController feedbackCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: beige,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                "Rate Service",
                style: TextStyle(
                  fontFamily: 'serif',
                  fontWeight: FontWeight.bold,
                  color: burgundy,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "How was your experience?",
                    style: TextStyle(color: darkBrown),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final isSelected = index < currentRating;
                      return GestureDetector(
                        onTap: () => setState(() => currentRating = index + 1),
                        child: TweenAnimationBuilder(
                          tween: Tween(begin: 1.0, end: isSelected ? 1.2 : 1.0),
                          duration: const Duration(milliseconds: 300),
                          builder: (context, double scale, child) {
                            return Transform.scale(
                              scale: scale,
                              child: Icon(
                                isSelected ? Icons.star : Icons.star_border,
                                color: isSelected
                                    ? gold
                                    : darkBrown.withOpacity(0.2),
                                size: 42,
                              ),
                            );
                          },
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: feedbackCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: "Review (Optional)",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    "CANCEL",
                    style: TextStyle(color: darkBrown.withOpacity(0.5)),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: burgundy),
                  onPressed: () async {
                    final staffId = data['staffId'] ?? '';
                    if (staffId.isNotEmpty) {
                      await _firestore.collection('reviews').add({
                        'staffId': staffId,
                        'rating': currentRating,
                        'feedback': feedbackCtrl.text,
                        'customerId': _auth.currentUser?.uid,
                        'customerName':
                            _auth.currentUser?.displayName ?? "Customer",
                        'date': FieldValue.serverTimestamp(),
                      });
                    }
                    await _firestore
                        .collection('bookings')
                        .doc(bookingId)
                        .update({'isRated': true});
                    if (context.mounted) {
                      Navigator.pop(context);
                      Navigator.pop(context); // Close bottom sheet too
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Thank you for your feedback!"),
                        ),
                      );
                    }
                  },
                  child: const Text(
                    "SUBMIT",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _pickAndUploadImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      setState(() => _isUploading = true);

      final String? imageUrl = await CloudinaryService.uploadImage(image);

      if (imageUrl != null) {
        await _authService.updateUserProfile(photoUrl: imageUrl);
        setState(() {}); // Refresh UI
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Profile picture updated!")),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error uploading image: $e")));
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _showEditProfileDialog(BuildContext context) async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Fetch latest data from Firestore for phone
    final userDoc = await _firestore.collection('users').doc(user.uid).get();
    final userData = userDoc.data();
    final currentPhone = userData?['phone'] ?? '';

    final nameCtrl = TextEditingController(text: user.displayName);
    final phoneCtrl = TextEditingController(text: currentPhone);
    final emailCtrl = TextEditingController(text: user.email);
    final currentPasswordCtrl =
        TextEditingController(); // For re-auth if email changes

    bool isLoading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final bool isEmailChanged = emailCtrl.text != user.email;

          return AlertDialog(
            backgroundColor: beige,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              "Edit Profile",
              style: TextStyle(
                fontFamily: 'serif',
                fontWeight: FontWeight.bold,
                color: burgundy,
              ),
            ),
            content: SingleChildScrollView(
              child: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isLoading)
                      const LinearProgressIndicator(color: burgundy),
                    const SizedBox(height: 10),
                    // Name
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: "Full Name",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person, color: burgundy),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Phone
                    TextField(
                      controller: phoneCtrl,
                      decoration: const InputDecoration(
                        labelText: "Phone Number",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.phone, color: burgundy),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),
                    // Email
                    TextField(
                      controller: emailCtrl,
                      decoration: const InputDecoration(
                        labelText: "Email Address",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.email, color: burgundy),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),

                    if (isEmailChanged) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.red.withOpacity(0.3),
                          ),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              "Security Check Required",
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              "To change email, please enter your current password.",
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: currentPasswordCtrl,
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: "Current Password",
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(
                                  Icons.lock_outline,
                                  color: Colors.red,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: isLoading ? null : () => Navigator.pop(context),
                child: const Text("CANCEL"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: burgundy),
                onPressed: isLoading
                    ? null
                    : () async {
                        setDialogState(() => isLoading = true);
                        try {
                          // 1. General Updates (Name, Phone)
                          if (nameCtrl.text != user.displayName ||
                              phoneCtrl.text != currentPhone) {
                            await _authService.updateUserProfile(
                              name: nameCtrl.text,
                              phone: phoneCtrl.text,
                            );
                          }

                          // 2. Email Update
                          if (isEmailChanged) {
                            if (currentPasswordCtrl.text.isEmpty) {
                              throw Exception(
                                "Current password is required to change email.",
                              );
                            }

                            // Re-authenticate
                            await _authService.reauthenticateUser(
                              currentPasswordCtrl.text,
                            );

                            // Update Email
                            await _authService.updateEmail(emailCtrl.text);

                            // Force Logout
                            if (context.mounted) {
                              Navigator.pop(context); // Close dialog
                              await _authService.signOut();
                              Navigator.pushNamedAndRemoveUntil(
                                context,
                                '/login',
                                (route) => false,
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "Email changed. Please login again.",
                                  ),
                                  backgroundColor: Colors.green,
                                ),
                              );
                              return;
                            }
                          }

                          if (context.mounted) {
                            Navigator.pop(context);
                            setState(() {}); // Refresh parent
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Profile updated successfully!"),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Update failed: $e"),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        } finally {
                          if (context.mounted) {
                            // Check if still mounted before setting state
                            // Logic handled by StatefulBuilder mostly, but careful with async
                            setDialogState(() => isLoading = false);
                          }
                        }
                      },
                child: const Text(
                  "SAVE",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProfessionalActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    required int delay,
    bool isLogout = false,
  }) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 600 + delay),
      curve: Curves.easeOutBack,
      builder: (context, double value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(opacity: value.clamp(0.0, 1.0), child: child),
        );
      },
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.1),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
            border: Border.all(
              color: isLogout
                  ? Colors.red.withOpacity(0.1)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isLogout ? Colors.red : darkBrown,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: darkBrown.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: darkBrown.withOpacity(0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
