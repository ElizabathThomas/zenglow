import 'package:flutter/material.dart';
import '../theme/admin_colors.dart';
import '../theme/admin_theme.dart';
import '../../services/auth_service.dart';
import '../../routes/app_routes.dart';
import '../widgets/dashboard_content.dart';
// import 'admin_settings_screen.dart'; // Removed
import 'admin_service_categories_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;
  final List<Widget> _screens = [];

  @override
  void initState() {
    super.initState();
    _screens.addAll([
      DashboardContent(
        onTabSwitch: (index) => setState(() => _selectedIndex = index),
      ),
      const AdminServiceCategoriesScreen(),
      const SizedBox(),
    ]);
  }

  final List<String> _titles = ['Dashboard', 'Service Categories', 'Logout'];

  Future<void> _onBottomNavTap(int index) async {
    if (index == 2) {
      await _showLogoutDialog();
    } else {
      setState(() => _selectedIndex = index);
    }
  }

  Future<void> _showLogoutDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text('Are you sure you want to end your session?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.primary,
            ),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      AuthService().signOut(); // Assuming singleton or static if used elsewhere
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.login,
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AdminTheme.lightTheme,
      child: Scaffold(
        backgroundColor: _selectedIndex == 0
            ? AdminColors.dashboardBackground
            : AdminColors.background,
        appBar: AppBar(
          title: _selectedIndex == 0
              ? _GlimmerTitle(text: _titles[_selectedIndex])
              : Text(
                  _titles[_selectedIndex],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: AdminColors.textPrimary,
                  ),
                ),
          backgroundColor: _selectedIndex == 0
              ? AdminColors.dashboardBackground
              : AdminColors.background,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(
            color: _selectedIndex == 0
                ? AdminColors.secondary
                : AdminColors.textPrimary,
          ),
        ),
        body: SafeArea(child: _screens[_selectedIndex]),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onBottomNavTap,
          selectedItemColor: AdminColors.accent,
          unselectedItemColor: _selectedIndex == 0
              ? AdminColors.secondary.withOpacity(0.6)
              : Colors.grey,
          backgroundColor: _selectedIndex == 0
              ? AdminColors.dashboardBackground
              : Colors.white,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          elevation: 10,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.category_rounded),
              label: 'Services',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.logout_rounded, color: Colors.grey),
              label: 'Logout',
            ),
          ],
        ),
      ),
    );
  }
}

class _GlimmerTitle extends StatefulWidget {
  final String text;
  const _GlimmerTitle({required this.text});

  @override
  State<_GlimmerTitle> createState() => _GlimmerTitleState();
}

class _GlimmerTitleState extends State<_GlimmerTitle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: [
                AdminColors.secondary, // Beige sparkle base
                const Color(0xFFD4AF37), // Gold
                Colors.white, // Brilliant highlight
                const Color(0xFFD4AF37), // Gold
                AdminColors.secondary, // Beige sparkle base
              ],
              stops: [
                (_controller.value - 0.3).clamp(0.0, 1.0),
                (_controller.value - 0.15).clamp(0.0, 1.0),
                _controller.value,
                (_controller.value + 0.15).clamp(0.0, 1.0),
                (_controller.value + 0.3).clamp(0.0, 1.0),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(bounds);
          },
          child: Text(
            widget.text,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 2,
            ),
          ),
        );
      },
    );
  }
}
