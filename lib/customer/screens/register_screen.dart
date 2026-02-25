import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zenglow/routes/app_routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool hidePassword = true;
  bool hideConfirmPassword = true;

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();

  final RegExp nameRegex = RegExp(r'^[a-zA-Z ]{3,}$');
  final RegExp emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  final RegExp phoneRegex = RegExp(r'^[0-9]{10}$');

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = Tween(begin: 0.0, end: 1.0).animate(_fadeController);
    _slideAnimation = Tween(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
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
                const SizedBox(height: 20),

                SlideTransition(
                  position: _slideAnimation,
                  child: const Text(
                    'Create Account',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF7A1E2D),
                      letterSpacing: 1.1,
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                SlideTransition(
                  position: _slideAnimation,
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7A1E2D), Color(0xFF8B2639)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF7A1E2D).withOpacity(0.35),
                          blurRadius: 25,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          _hoverField(
                            child: _field(
                              nameController,
                              'Full Name',
                              _nameFocus,
                              validator: (v) {
                                if (v == null || v.isEmpty)
                                  return 'Name is required';
                                if (!nameRegex.hasMatch(v))
                                  return 'Minimum 3 letters';
                                return null;
                              },
                            ),
                          ),
                          _hoverField(
                            child: _field(
                              emailController,
                              'Email Address',
                              _emailFocus,
                              validator: (v) {
                                if (v == null || v.isEmpty)
                                  return 'Email is required';
                                if (!emailRegex.hasMatch(v))
                                  return 'Invalid email';
                                return null;
                              },
                            ),
                          ),
                          _hoverField(
                            child: _field(
                              phoneController,
                              'Phone Number',
                              _phoneFocus,
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                              validator: (v) {
                                if (v == null || v.isEmpty)
                                  return 'Phone is required';
                                if (!phoneRegex.hasMatch(v)) {
                                  return 'Enter 10 digit number';
                                }
                                return null;
                              },
                            ),
                          ),
                          _hoverField(
                            child: _passwordField(
                              passwordController,
                              'Password',
                              _passwordFocus,
                              () =>
                                  setState(() => hidePassword = !hidePassword),
                              hidePassword,
                              (v) {
                                if (v == null || v.isEmpty)
                                  return 'Password required';
                                if (v.length < 6) return 'Minimum 6 characters';
                                return null;
                              },
                            ),
                          ),
                          _hoverField(
                            child: _passwordField(
                              confirmPasswordController,
                              'Confirm Password',
                              _confirmFocus,
                              () => setState(
                                () =>
                                    hideConfirmPassword = !hideConfirmPassword,
                              ),
                              hideConfirmPassword,
                              (v) {
                                if (v != passwordController.text) {
                                  return 'Passwords do not match';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: 28),
                          _RegisterButton(onPressed: _handleRegister),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                GestureDetector(
                  onTap: () =>
                      Navigator.pushReplacementNamed(context, AppRoutes.login),
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        color: Color(0xFF7A1E2D),
                        fontSize: 15,
                        letterSpacing: 0.3,
                      ),
                      children: [
                        TextSpan(text: 'Already have an account? '),
                        TextSpan(
                          text: 'Login',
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

  // ================= FIREBASE REGISTER =================
  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final authService = AuthService();
      final userModel = await authService.registerUser(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
      );

      if (userModel == null) {
        throw FirebaseAuthException(
          code: 'unknown',
          message: 'Registration failed',
        );
      }

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.check_circle, size: 64, color: Color(0xFF7A1E2D)),
                SizedBox(height: 20),
                Text(
                  'Registered Successfully',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7A1E2D),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      // Removed artificial 2s delay
      if (!mounted) return;
      Navigator.pop(context); // Close dialog
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    } on FirebaseAuthException catch (e) {
      String msg = 'Registration failed';
      if (e.code == 'email-already-in-use') {
        msg = 'Email already registered';
      } else if (e.code == 'weak-password') {
        msg = 'Password too weak';
      } else if (e.message != null) {
        msg = e.message!;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: const Color(0xFF7A1E2D)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: const Color(0xFF7A1E2D),
        ),
      );
    }
  }

  // ================= UI HELPERS =================

  Widget _hoverField({required Widget child}) {
    return MouseRegion(
      onEnter: (_) => setState(() {}),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 18),
        child: child,
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String l,
    FocusNode f, {
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: c,
      focusNode: f,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: const TextStyle(color: Color(0xFFF1E6DC), letterSpacing: 0.4),
      decoration: _decoration(l),
      validator: validator,
    );
  }

  Widget _passwordField(
    TextEditingController c,
    String l,
    FocusNode f,
    VoidCallback toggle,
    bool hide,
    String? Function(String?) validator,
  ) {
    return TextFormField(
      controller: c,
      focusNode: f,
      obscureText: hide,
      style: const TextStyle(color: Color(0xFFF1E6DC), letterSpacing: 0.4),
      decoration: _decoration(l).copyWith(
        suffixIcon: IconButton(
          icon: Icon(
            hide ? Icons.visibility_off : Icons.visibility,
            color: const Color(0xFFF1E6DC),
          ),
          onPressed: toggle,
        ),
      ),
      validator: validator,
    );
  }

  InputDecoration _decoration(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Color(0xFFF1E6DC)),
    filled: true,
    fillColor: Colors.white.withOpacity(0.08),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFF1E6DC)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFF1E6DC), width: 2),
    ),
    errorStyle: const TextStyle(color: Color(0xFFE6A8A8)),
  );
}

class _RegisterButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _RegisterButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 56,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFF1E6DC),
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: const Text(
          'REGISTER',
          style: TextStyle(
            color: Color(0xFF7A1E2D),
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
