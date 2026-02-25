import 'package:flutter/material.dart';
import 'package:zenglow/routes/app_routes.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with TickerProviderStateMixin {
  late AnimationController _bgFadeController;
  late AnimationController _bgScaleController;
  late AnimationController _buttonsController;
  late AnimationController _exitButtController;
  late AnimationController _exitBgController;

  late Animation<double> _bgFadeAnimation;
  late Animation<double> _bgScaleAnimation;
  late Animation<Offset> _buttonsSlideAnimation;
  late Animation<double> _buttonsFadeAnimation;

  late Animation<Offset> _exitButtSlideAnimation;
  late Animation<double> _exitButtFadeAnimation;
  late Animation<double> _exitBgFadeAnimation;

  bool _checkingAuth = true;
  bool _isExiting = false;

  @override
  void initState() {
    super.initState();

    _bgFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _bgScaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _bgFadeAnimation = CurvedAnimation(
      parent: _bgFadeController,
      curve: Curves.easeIn,
    );
    _bgScaleAnimation = Tween<double>(begin: 1.05, end: 1.0).animate(
      CurvedAnimation(parent: _bgScaleController, curve: Curves.easeOut),
    );

    _buttonsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _buttonsSlideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.6), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _buttonsController,
            curve: Curves.easeOutCubic,
          ),
        );
    _buttonsFadeAnimation = CurvedAnimation(
      parent: _buttonsController,
      curve: Curves.easeIn,
    );

    _exitButtController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _exitButtSlideAnimation =
        Tween<Offset>(begin: Offset.zero, end: const Offset(0, 0.5)).animate(
          CurvedAnimation(
            parent: _exitButtController,
            curve: Curves.easeInCubic,
          ),
        );
    _exitButtFadeAnimation = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _exitButtController, curve: Curves.easeIn),
    );

    _exitBgController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _exitBgFadeAnimation = Tween<double>(
      begin: 1,
      end: 0,
    ).animate(CurvedAnimation(parent: _exitBgController, curve: Curves.easeIn));

    _startAnimations();
    _checkAuth();
  }

  Future<void> _startAnimations() async {
    _bgFadeController.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    _bgScaleController.forward();
  }

  Future<void> _exitTo(String route) async {
    if (_isExiting) return;
    setState(() => _isExiting = true);

    _exitButtController.forward();
    await Future.delayed(const Duration(milliseconds: 100));
    _exitBgController.forward();

    await Future.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;

    Navigator.pushReplacementNamed(context, route);
  }

  Future<void> _checkAuth() async {
    // Reduced delay from 1s to 200ms
    await Future.delayed(const Duration(milliseconds: 200));
    setState(() => _checkingAuth = false);
    _buttonsController.forward();
  }

  @override
  void dispose() {
    _bgFadeController.dispose();
    _bgScaleController.dispose();
    _buttonsController.dispose();
    _exitButtController.dispose();
    _exitBgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: FadeTransition(
              opacity: _bgFadeAnimation,
              child: ScaleTransition(
                scale: _bgScaleAnimation,
                child: AnimatedBuilder(
                  animation: _exitBgFadeAnimation,
                  builder: (_, child) => Opacity(
                    opacity: _exitBgFadeAnimation.value,
                    child: child,
                  ),
                  child: Image.asset(
                    'assets/images/welcome.png',
                    fit: BoxFit.cover,
                    cacheWidth: 1000, // Optimize memory for large 3.2MB image
                  ),
                ),
              ),
            ),
          ),

          Positioned.fill(
            child: AnimatedBuilder(
              animation: _exitBgFadeAnimation,
              builder: (_, child) =>
                  Opacity(opacity: _exitBgFadeAnimation.value, child: child),
              child: Container(color: Colors.black.withOpacity(0.35)),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                const Spacer(),

                if (!_checkingAuth)
                  FadeTransition(
                    opacity: _buttonsFadeAnimation,
                    child: SlideTransition(
                      position: _buttonsSlideAnimation,
                      child: AnimatedBuilder(
                        animation: _exitButtController,
                        builder: (_, child) => Opacity(
                          opacity: _exitButtFadeAnimation.value,
                          child: SlideTransition(
                            position: _exitButtSlideAnimation,
                            child: child,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Row(
                            children: [
                              Expanded(
                                child: _LuxuryGoldButton(
                                  text: 'LOGIN',
                                  onTap: () => _exitTo(AppRoutes.login),
                                ),
                              ),
                              const SizedBox(width: 22),
                              Expanded(
                                child: _LuxuryGoldButton(
                                  text: 'REGISTER',
                                  onTap: () => _exitTo(AppRoutes.register),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 60),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ================= FINAL MICRO-POP BUTTON =================

class _LuxuryGoldButton extends StatefulWidget {
  final String text;
  final VoidCallback onTap;

  const _LuxuryGoldButton({required this.text, required this.onTap});

  @override
  State<_LuxuryGoldButton> createState() => _LuxuryGoldButtonState();
}

class _LuxuryGoldButtonState extends State<_LuxuryGoldButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          transform: Matrix4.identity()
            ..translate(0.0, _hovered ? -4.0 : 0.0)
            ..scale(_hovered ? 1.04 : 1.0),
          curve: Curves.easeOut,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFD4AF37), width: 2),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: const Color(0xFFD4AF37).withOpacity(0.30),
                      blurRadius: 14,
                      spreadRadius: 1,
                    ),
                  ]
                : [],
          ),
          child: ShaderMask(
            shaderCallback: (bounds) {
              return const LinearGradient(
                colors: [
                  Color(0xFF9C6B1E),
                  Color(0xFFD4AF37),
                  Color(0xFFF5E6A8),
                ],
              ).createShader(bounds);
            },
            child: Text(
              widget.text,
              style: const TextStyle(
                fontSize: 16,
                letterSpacing: 3,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
