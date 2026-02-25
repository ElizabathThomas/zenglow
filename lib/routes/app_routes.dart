import 'package:flutter/material.dart';
import 'package:zenglow/customer/screens/welcome.dart';

// ================= CUSTOMER SCREENS =================
import '../customer/screens/login_screen.dart';
import '../customer/screens/register_screen.dart';
import '../customer/screens/customer_main_screen.dart';
import '../customer/screens/sub_services_screen.dart';
import '../customer/screens/booking_screen.dart';

// ================= ADMIN SCREENS =================
import '../admin/screens/admin_dashboard.dart';
import '../admin/screens/bookings_screen.dart';
import '../admin/screens/staff_management_screen.dart';
import '../admin/screens/services_management_screen.dart';
import '../admin/screens/customers_screen.dart';
import '../admin/screens/reports_screen.dart';

// ================= MODELS =================
import '../models/service_model.dart';
// ================= STAFF SCREENS =================
import '../staff/screens/staff_dashboard.dart';

class AppRoutes {
  // ================= BASIC =================
  static const String welcome = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';

  // ================= CUSTOMER =================
  static const String subServices = '/subServices';
  static const String booking = '/booking';

  // ================= ADMIN =================
  static const String adminDashboard = '/adminDashboard';
  static const String adminBookings = '/adminBookings';
  static const String adminStaff = '/adminStaff';
  static const String adminServices = '/adminServices';
  static const String adminCustomers = '/adminCustomers';
  static const String adminReports = '/adminReports';

  // ================= STAFF =================
  static const String staffDashboard = '/staff_dashboard';

  // ================= ROUTE HANDLER =================
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      // ---------- WELCOME ----------
      case welcome:
        return MaterialPageRoute(builder: (_) => const WelcomePage());

      // ---------- BASIC ----------
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());

      case home:
        return MaterialPageRoute(builder: (_) => const CustomerMainScreen());

      // ---------- CUSTOMER ----------
      case subServices:
        final String category = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => SubServicesScreen(category: category),
        );

      case booking:
        final SubService subService = settings.arguments as SubService;
        return MaterialPageRoute(
          builder: (_) => BookingScreen(service: subService),
        );

      // ---------- ADMIN ----------
      case adminDashboard:
        return MaterialPageRoute(builder: (_) => AdminDashboard());

      case adminBookings:
        return MaterialPageRoute(builder: (_) => AdminBookingsScreen());

      case adminStaff:
        return MaterialPageRoute(builder: (_) => AdminStaffScreen());

      case adminServices:
        return MaterialPageRoute(builder: (_) => AdminServicesScreen());

      case adminCustomers:
        return MaterialPageRoute(builder: (_) => AdminCustomersScreen());

      case adminReports:
        return MaterialPageRoute(builder: (_) => const ReportsScreen());

      // ---------- STAFF ----------
      case staffDashboard:
        final staffData = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => StaffDashboard(staffData: staffData),
        );

      // ---------- FALLBACK ----------
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Route not found', style: TextStyle(fontSize: 16)),
            ),
          ),
        );
    }
  }
}
