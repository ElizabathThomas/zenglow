import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/service_model.dart'; // Keep for SubService type if needed
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';
import '../../services/auth_service.dart';
import '../../models/service_data.dart'; // New static data
import 'package:uuid/uuid.dart';
import 'payment_screen.dart';

class BookingScreen extends StatefulWidget {
  final SubService? service; // Make optional

  const BookingScreen({super.key, this.service});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final BookingService _bookingService = BookingService();
  final AuthService _authService = AuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController addressCtrl = TextEditingController();

  // Selection State
  String? selectedCategory;
  String? selectedSubService;

  TimeOfDay? selectedTime;
  DateTime? selectedDate;
  bool isLoading = false;

  // Advanced Booking State
  String? selectedStaffId;
  String? selectedStaffName;
  bool _isTimeSlotAvailable = false;
  List<Map<String, dynamic>>? _dayBookingsCache;
  late Future<QuerySnapshot> _staffFuture; // Cache the future
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Luxury Theme Colors
  static const Color burgundy = Color(0xFF800020);
  static const Color beige = Color(0xFFF5F5DC);
  static const Color darkBrown = Color(0xFF4A2C2A);
  static const Color gold = Color(0xFFD4AF37);

  @override
  void initState() {
    super.initState();
    _fillUserData();

    // Pre-fill if service passed
    if (widget.service != null) {
      // We need to find which category this subservice belongs to
      // heuristic: search in ServiceData
      selectedSubService = widget.service!.name;
      for (var entry in ServiceData.services.entries) {
        if (entry.value.contains(selectedSubService)) {
          selectedCategory = entry.key;
          break;
        }
      }
    }

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _staffFuture = _firestore
        .collection('users')
        .where('role', isEqualTo: 'staff')
        .get();
  }

  void _fillUserData() async {
    final user = await _authService.getUserDetails();
    if (user != null) {
      if (mounted) {
        setState(() {
          nameCtrl.text = user.name;
          phoneCtrl.text = user.phone;
          addressCtrl.text = user.address; // FETCH ADDRESS FROM BACKEND
        });
      }
    }
  }

  Future<void> _checkBookingConflict() async {
    if (selectedDate == null ||
        selectedTime == null ||
        selectedSubService == null)
      return;

    setState(() => isLoading = true);

    // 1. Time Constraint Check (9:00 AM - 5:30 PM)
    final startTime = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );
    final durationMins = ServiceData.getDuration(selectedSubService!);
    final endTime = startTime.add(Duration(minutes: durationMins));

    final businessStart = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      9,
      0,
    );
    final businessEnd = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      17,
      30,
    );

    if (startTime.isBefore(businessStart) || endTime.isAfter(businessEnd)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bookings only allowed between 9:00 AM and 5:30 PM.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      setState(() {
        _isTimeSlotAvailable = false;
        isLoading = false;
      });
      return;
    }

    try {
      // 2. Capacity Check
      final settingsDoc = await _firestore
          .collection('settings')
          .doc('service_capacities')
          .get();
      final settings = settingsDoc.data() ?? {};
      final maxCapacity = settings[selectedSubService] ?? 999;

      final startOfDay = DateTime(
        selectedDate!.year,
        selectedDate!.month,
        selectedDate!.day,
      );
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final dayBookingsSnapshot = await _firestore
          .collection('bookings')
          .where('date', isGreaterThanOrEqualTo: startOfDay)
          .where('date', isLessThan: endOfDay)
          .get();

      final dayBookings = dayBookingsSnapshot.docs
          .map((d) => d.data())
          .toList();

      final serviceBookingsCount = dayBookings
          .where((b) => b['serviceName'] == selectedSubService)
          .length;

      if (serviceBookingsCount >= maxCapacity) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Daily limit reached for $selectedSubService. Please choose another date.',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        setState(() {
          _isTimeSlotAvailable = false;
          isLoading = false;
        });
        return;
      }

      // 3. Prepare for Staff Availability Check
      setState(() {
        _isTimeSlotAvailable = true;
        _dayBookingsCache = dayBookings;
        selectedStaffId = null; // Reset staff selection on time change
      });
    } catch (e) {
      debugPrint("Error checking conflict: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  bool _isStaffAvailable(String staffId, DateTime newStart, int durationMins) {
    if (_dayBookingsCache == null) return true;

    final newEnd = newStart.add(Duration(minutes: durationMins));

    for (var booking in _dayBookingsCache!) {
      // Check if booking belongs to this staff
      // Note: We need to make sure we save staffId in bookings.
      // If old bookings don't have staffId, we assume no conflict or skip them.
      if (booking['staffId'] != staffId) continue;
      if (booking['status'] == 'Cancelled') continue;

      final existingStart = (booking['date'] as Timestamp).toDate();
      // Assume existing bookings use standard duration if not saved
      // Or use a default. Ideally booking should save 'duration' or 'endTime'.
      // We will look up duration from service name again.
      final existingService = booking['serviceName'] ?? '';
      final existingDuration = ServiceData.getDuration(existingService);
      final existingEnd = existingStart.add(
        Duration(minutes: existingDuration),
      );

      // Overlap check
      if (newStart.isBefore(existingEnd) && newEnd.isAfter(existingStart)) {
        return false;
      }
    }
    return true;
  }

  void _handleBooking() async {
    if (_formKey.currentState!.validate() &&
        selectedDate != null &&
        selectedTime != null &&
        selectedSubService != null) {
      setState(() => isLoading = true);

      try {
        // 1. Check if allowed
        if (!_isTimeSlotAvailable || selectedStaffId == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Please select a time and a stylist.'),
                backgroundColor: Colors.red,
              ),
            );
          }
          setState(() => isLoading = false);
          return;
        }

        final user = await _authService.getUserDetails();

        // Profile Update (Name, Phone, Address)
        if (user != null) {
          await _authService.updateUserProfile(
            name: user.name.isEmpty ? nameCtrl.text.trim() : null,
            phone: user.phone.isEmpty ? phoneCtrl.text.trim() : null,
            address: addressCtrl.text.trim(), // PERSIST ADDRESS
          );
        }

        final customerId = user?.uid ?? 'guest_${const Uuid().v4()}';

        final booking = BookingModel(
          id: '',
          customerId: customerId,
          customerName: nameCtrl.text.trim(),
          customerPhone: phoneCtrl.text.trim(),
          serviceId:
              widget.service?.id ??
              'custom_id', // Only fallback if manual select
          serviceName: selectedSubService!,
          date: DateTime(
            selectedDate!.year,
            selectedDate!.month,
            selectedDate!.day,
            selectedTime!.hour,
            selectedTime!.minute,
          ),
          time: selectedTime!.format(context),
          price:
              widget.service?.price ??
              ServiceData.getPrice(selectedSubService!), // USE DYNAMIC PRICE
          status: 'Pending',
          staffId: selectedStaffId ?? '',
          staffName: selectedStaffName ?? 'Not Assigned',
          category: selectedCategory ?? 'Uncategorized',
        );

        // Create booking using BookingService
        // This returns the doc ID. BookingController takes care of adding to Firestore.
        // NOTE: We rely on 'serviceName' being the key for filtering in StaffDashboard.
        final bookingId = await _bookingService.createBooking(booking);

        if (!mounted) return;

        // Create updated booking with ID
        final confirmedBooking = booking.copyWith(id: bookingId);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentScreen(booking: confirmedBooking),
          ),
        );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Booking failed: $e')));
        }
      } finally {
        if (mounted) setState(() => isLoading = false);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all fields (Service, Date, Time)'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Scaffold(
      backgroundColor: beige, // Explicit solid color
      appBar: AppBar(
        title: const Text(
          "Book Appointment",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'Playfair Display',
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: burgundy,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [burgundy.withOpacity(0.05), beige],
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 20 : screenWidth * 0.1,
            vertical: 24,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Label
                _buildAnimatedHeader("RESIDENTIAL SERVICES"),
                const SizedBox(height: 24),

                // 1. Service Selection Section
                _buildSectionCard(
                  title: "1. Select Service",
                  index: 0,
                  child: Column(
                    children: [
                      if (widget.service == null) _buildServiceSelection(),
                      if (selectedSubService != null) _buildServiceDisplay(),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 2. Personal Details Section
                _buildSectionCard(
                  title: "2. Personal Details",
                  index: 1,
                  child: Column(
                    children: [
                      _buildTextField(
                        controller: nameCtrl,
                        label: "Full Name",
                        icon: Icons.person,
                        validator: (v) => v!.isEmpty ? "Enter name" : null,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: phoneCtrl,
                        label: "Phone Number",
                        icon: Icons.phone,
                        keyboardType: TextInputType.phone,
                        validator: (v) =>
                            v!.length < 10 ? "Invalid phone" : null,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: addressCtrl,
                        label: "Address (Optional)",
                        icon: Icons.location_on,
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 3. Date & Time Section
                _buildSectionCard(
                  title: "3. Schedule",
                  index: 2,
                  child: Column(
                    children: [
                      _buildSelectorTile(
                        icon: Icons.calendar_today,
                        label: selectedDate == null
                            ? "Select Date"
                            : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(
                              const Duration(days: 30),
                            ),
                            initialDate: DateTime.now(),
                            builder: (context, child) => Theme(
                              data: _getDatePickerTheme(),
                              child: child!,
                            ),
                          );
                          if (date != null) setState(() => selectedDate = date);
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildSelectorTile(
                        icon: Icons.access_time,
                        label: selectedTime == null
                            ? "Select Time"
                            : selectedTime!.format(context),
                        onTap: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                            builder: (context, child) => Theme(
                              data: _getTimePickerTheme(),
                              child: child!,
                            ),
                          );
                          if (time != null) {
                            setState(() => selectedTime = time);
                            _checkBookingConflict();
                          }
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 4. Stylist Selection
                if (selectedSubService != null && _isTimeSlotAvailable)
                  _buildSectionCard(
                    title: "4. Choose Stylist",
                    index: 3,
                    child: _buildStaffSelection(),
                  ),

                const SizedBox(height: 40),

                // Confirm Button
                ScaleTransition(
                  scale: _pulseAnimation,
                  child: _buildConfirmButton(),
                ),
                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= UI HELPER WIDGETS =================

  Widget _buildAnimatedHeader(String text) {
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      builder: (context, double value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: darkBrown.withOpacity(0.5),
            letterSpacing: 4,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required Widget child,
    required int index,
  }) {
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 600 + (index * 150)),
      builder: (context, double value, widget) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: widget,
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: burgundy.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: burgundy,
                fontFamily: 'Playfair Display',
              ),
            ),
            const SizedBox(height: 20),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(fontFamily: 'Lato', fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: darkBrown.withOpacity(0.6)),
        prefixIcon: Icon(icon, color: burgundy, size: 22),
        filled: true,
        fillColor: beige.withOpacity(0.3),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: burgundy.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: burgundy, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildSelectorTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: beige.withOpacity(0.3),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: burgundy.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Icon(icon, color: burgundy, size: 22),
            const SizedBox(width: 16),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Lato',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: darkBrown,
              ),
            ),
            const Spacer(),
            Icon(Icons.chevron_right, color: burgundy.withOpacity(0.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceDisplay() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: burgundy.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gold.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: burgundy,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.spa, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedSubService!,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: burgundy,
                    fontFamily: 'Playfair Display',
                  ),
                ),
                Text(
                  "₹${widget.service?.price ?? ServiceData.getPrice(selectedSubService!)} • Duration: ${ServiceData.getDuration(selectedSubService!)}m",
                  style: TextStyle(
                    fontSize: 14,
                    color: darkBrown.withOpacity(0.7),
                    fontFamily: 'Lato',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffSelection() {
    return FutureBuilder<QuerySnapshot>(
      future: _staffFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: burgundy),
          );
        }

        final staffList = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;

          // 1. Category Filtering
          final staffSpecialty = data['specialty'] ?? '';
          final serviceCategory = selectedCategory ?? '';

          bool matchesCategory =
              staffSpecialty == 'All Services' ||
              staffSpecialty == serviceCategory;

          if (!matchesCategory) return false;

          // 2. Availability Filtering
          if (selectedDate == null || selectedTime == null) return true;
          final start = DateTime(
            selectedDate!.year,
            selectedDate!.month,
            selectedDate!.day,
            selectedTime!.hour,
            selectedTime!.minute,
          );
          final duration = ServiceData.getDuration(selectedSubService!);
          return _isStaffAvailable(doc.id, start, duration);
        }).toList();

        if (staffList.isEmpty) {
          return const Text(
            "No staff available for this time.",
            style: TextStyle(color: Colors.red, fontFamily: 'Lato'),
          );
        }

        return SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: staffList.length,
            itemBuilder: (context, index) {
              final doc = staffList[index];
              final data = doc.data() as Map<String, dynamic>;
              // Fix: Compare selectedStaffId (custom ID) with data['staffId']
              final isSelected = selectedStaffId == data['staffId'];

              return GestureDetector(
                onTap: () => setState(() {
                  selectedStaffId = data['staffId']; // Use custom ID
                  selectedStaffName = data['name'];
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(right: 20),
                  curve: Curves.easeInOut,
                  transform: Matrix4.identity()..scale(isSelected ? 1.05 : 1.0),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? gold : Colors.transparent,
                            width: 2.5,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: gold.withOpacity(0.3),
                                    blurRadius: 10,
                                  ),
                                ]
                              : null,
                        ),
                        child: CircleAvatar(
                          radius: 35,
                          backgroundColor: burgundy.withOpacity(0.1),
                          backgroundImage: data['profileImage'] != null
                              ? NetworkImage(data['profileImage'])
                              : const AssetImage(
                                      'assets/images/user_placeholder.png',
                                    )
                                    as ImageProvider,
                          child: data['profileImage'] == null
                              ? const Icon(Icons.person, color: burgundy)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        data['name'] ?? 'Staff',
                        style: TextStyle(
                          fontFamily: 'Lato',
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected ? burgundy : darkBrown,
                          fontSize: 14,
                        ),
                      ),
                      if (isSelected)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: gold,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildConfirmButton() {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: burgundy.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: burgundy,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 0,
        ),
        onPressed: isLoading ? null : _handleBooking,
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "CONFIRM BOOKING",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      fontFamily: 'Lato',
                    ),
                  ),
                  SizedBox(width: 12),
                  Icon(Icons.check_circle_outline, size: 20),
                ],
              ),
      ),
    );
  }

  ThemeData _getDatePickerTheme() {
    return ThemeData.light().copyWith(
      colorScheme: const ColorScheme.light(
        primary: burgundy,
        onPrimary: Colors.white,
        onSurface: darkBrown,
      ),
      dialogBackgroundColor: beige,
    );
  }

  ThemeData _getTimePickerTheme() {
    return ThemeData.light().copyWith(
      colorScheme: const ColorScheme.light(
        primary: burgundy,
        onSurface: darkBrown,
      ),
      dialogBackgroundColor: beige,
    );
  }

  Widget _buildServiceSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Category",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'Playfair Display',
            color: burgundy,
          ),
        ),
        const SizedBox(height: 10),
        _buildDropdown(
          value: selectedCategory,
          items: ServiceData.services.keys.toList(),
          onChanged: (val) {
            setState(() {
              selectedCategory = val;
              selectedSubService = null;
            });
          },
        ),
        const SizedBox(height: 20),
        const Text(
          "Service",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'Playfair Display',
            color: burgundy,
          ),
        ),
        const SizedBox(height: 10),
        _buildDropdown(
          value: selectedSubService,
          items: selectedCategory == null
              ? []
              : ServiceData.services[selectedCategory]!,
          onChanged: (val) {
            setState(() {
              selectedSubService = val;
            });
          },
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: beige.withOpacity(0.3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: burgundy.withOpacity(0.1)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          hint: Text(
            "Select...",
            style: TextStyle(color: darkBrown.withOpacity(0.4)),
          ),
          icon: const Icon(Icons.arrow_drop_down, color: burgundy),
          items: items.map((cat) {
            return DropdownMenuItem(
              value: cat,
              child: Text(
                cat,
                style: const TextStyle(fontFamily: 'Lato', fontSize: 15),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
