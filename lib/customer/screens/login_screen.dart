import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import '../../routes/app_routes.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final staffIdController =
      TextEditingController(); // Added Staff ID controller

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool hidePassword = true;
  bool isLoading = false;
  bool _isStaff = false; // Track if staff email isActive

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  final RegExp emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    // Listen for staff email to show/hide Staff ID field
    emailController.addListener(_checkEmail);
  }

  void _checkEmail() {
    final email = emailController.text.trim().toLowerCase();
    final isStaffNow = email == "staff@zenglow.com";
    if (isStaffNow != _isStaff) {
      if (mounted) setState(() => _isStaff = isStaffNow);
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    emailController.removeListener(_checkEmail);
    emailController.dispose();
    passwordController.dispose();
    staffIdController.dispose();
    super.dispose();
  }

  // 🔐 LOGIC UPDATED TO USE AUTH SERVICE
  void validateAndLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => isLoading = true);

    // 👷 STAFF LOGIN BYPASS (Updated for Unique ID)
    if (emailController.text.trim() == "staff@zenglow.com" &&
        passwordController.text.trim() == "Staff@123") {
      final staffId = staffIdController.text.trim();

      if (staffId.isEmpty) {
        _showError("Please enter your unique Staff ID.");
        setState(() => isLoading = false);
        return;
      }

      try {
        final staffDoc = await _firestore
            .collection('users')
            .where('role', isEqualTo: 'staff')
            .where('staffId', isEqualTo: staffId)
            .get();

        if (staffDoc.docs.isEmpty) {
          _showError("Invalid Staff ID. Please contact your administrator.");
          setState(() => isLoading = false);
          return;
        }

        if (!mounted) return;
        Navigator.pushReplacementNamed(
          context,
          AppRoutes.staffDashboard,
          arguments: staffDoc.docs.first.data(),
        );
        return;
      } catch (e) {
        _showError("Error verifying Staff ID: $e");
        setState(() => isLoading = false);
        return;
      }
    }

    try {
      final authService = AuthService();

      final userModel = await authService.loginUser(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (userModel == null) {
        _showError("Login failed. Please check your credentials.");
        return;
      }

      if (!mounted) return;

      // ✅ ROLE BASED NAVIGATION
      if (userModel.role == 'admin') {
        Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
      } else if (userModel.role == 'customer') {
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      } else {
        await authService.signOut();
        _showError("Invalid user role assigned.");
      }
    } on FirebaseAuthException catch (e) {
      String errorMsg = "Login failed";
      if (e.code == 'user-not-found' || e.code == 'wrong-password') {
        errorMsg = "Invalid email or password";
      } else if (e.code == 'invalid-email') {
        errorMsg = "Invalid email format";
      } else if (e.code == 'too-many-requests') {
        errorMsg = "Too many attempts. Try again later.";
      }
      _showError(errorMsg);
    } catch (e) {
      _showError("An unexpected error occurred: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text("Login Failed"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EFE7),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 50),

                Text(
                  "ZenGlow",
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 52,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF7A1E2D),
                  ),
                ),

                const SizedBox(height: 40),

                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7A1E2D), Color(0xFF8B2639)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(color: Colors.white),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return "Email is required";
                            }
                            if (!emailRegex.hasMatch(v)) {
                              return "Enter a valid email";
                            }
                            return null;
                          },
                          decoration: _decoration("Email"),
                        ),

                        const SizedBox(height: 18),

                        if (_isStaff) ...[
                          TextFormField(
                            controller: staffIdController,
                            style: const TextStyle(color: Colors.white),
                            decoration: _decoration("Staff ID (Required)")
                                .copyWith(
                                  hintText: "Enter your unique ID (e.g.,101)",
                                  hintStyle: TextStyle(
                                    color: Colors.white.withOpacity(0.5),
                                  ),
                                ),
                          ),
                          const SizedBox(height: 18),
                        ],

                        TextFormField(
                          controller: passwordController,
                          obscureText: hidePassword,
                          style: const TextStyle(color: Colors.white),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return "Password is required";
                            }
                            if (v.length < 6) {
                              return "Minimum 6 characters";
                            }
                            return null;
                          },
                          decoration: _decoration("Password").copyWith(
                            suffixIcon: IconButton(
                              icon: Icon(
                                hidePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.white,
                              ),
                              onPressed: () =>
                                  setState(() => hidePassword = !hidePassword),
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: validateAndLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF1E6DC),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: isLoading
                                ? const CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor: AlwaysStoppedAnimation(
                                      Color(0xFF7A1E2D),
                                    ),
                                  )
                                : const Text(
                                    "LOGIN",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF7A1E2D),
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                GestureDetector(
                  onTap: () => Navigator.pushReplacementNamed(
                    context,
                    AppRoutes.register,
                  ),
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(color: Color(0xFF7A1E2D), fontSize: 15),
                      children: [
                        TextSpan(text: "Don’t have an account? "),
                        TextSpan(
                          text: "Create Account",
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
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

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white),
      filled: true,
      fillColor: Colors.white.withOpacity(0.08),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.white),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.white, width: 2),
      ),
      errorStyle: const TextStyle(color: Colors.yellow),
    );
  }
}
