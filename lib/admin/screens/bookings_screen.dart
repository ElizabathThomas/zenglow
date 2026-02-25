import 'package:flutter/material.dart';
import '../../services/booking_service.dart';
import '../../models/booking_model.dart';
import '../theme/admin_colors.dart';
import '../theme/admin_textstyle.dart';
import '../widgets/loading_widget.dart';
import '../widgets/admin_header.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  final BookingService _bookingService = BookingService();
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AdminHeader(title: 'All Bookings'),
            Expanded(
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  // Filter chips removed as requested
                  const SizedBox(height: 24),
                  Expanded(
                    child: StreamBuilder<List<BookingModel>>(
                      stream: _bookingService.getBookings(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const LoadingWidget();
                        }

                        if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              'Error: ${snapshot.error}',
                              style: const TextStyle(color: AdminColors.error),
                            ),
                          );
                        }

                        List<BookingModel> bookings = snapshot.data ?? [];
                        if (_selectedFilter != 'All') {
                          bookings = bookings
                              .where((b) => b.status == _selectedFilter)
                              .toList();
                        }

                        if (bookings.isEmpty) {
                          return _buildEmptyState();
                        }

                        return ListView.separated(
                          padding: const EdgeInsets.all(16),
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemCount: bookings.length,
                          itemBuilder: (context, index) {
                            final booking = bookings[index];
                            return Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Theme(
                                data: Theme.of(context).copyWith(
                                  dividerColor:
                                      Colors.transparent, // Remove divider
                                ),
                                child: ExpansionTile(
                                  tilePadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  childrenPadding: const EdgeInsets.fromLTRB(
                                    16,
                                    0,
                                    16,
                                    16,
                                  ),
                                  // --- HEADER (Always Visible) ---
                                  title: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              booking.customerName,
                                              style: AdminTextStyle.bodyBold
                                                  .copyWith(fontSize: 15),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              booking.serviceName,
                                              style: AdminTextStyle.bodyMain
                                                  .copyWith(
                                                    color: AdminColors
                                                        .textSecondary,
                                                    fontSize: 13,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '₹${booking.price.toStringAsFixed(0)}',
                                        style: AdminTextStyle.bodyBold.copyWith(
                                          color: AdminColors.primary,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      _buildStatusBadge(booking.status),
                                    ],
                                  ),
                                  // --- EXPANDED DETAILS ---
                                  children: [
                                    const Divider(),
                                    const SizedBox(height: 8),
                                    _buildDetailRow(
                                      Icons.numbers,
                                      'Booking ID',
                                      '#${booking.id.toUpperCase()}',
                                    ),
                                    const SizedBox(height: 8),
                                    _buildDetailRow(
                                      Icons.calendar_today,
                                      'Date & Time',
                                      '${booking.date.day}/${booking.date.month}/${booking.date.year} • ${booking.time}',
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.person_outline,
                                          size: 16,
                                          color: AdminColors.textSecondary,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Staff: ',
                                          style: AdminTextStyle.bodySecondary,
                                        ),
                                        Text(
                                          booking.staffName.isEmpty
                                              ? 'Unassigned'
                                              : booking.staffName,
                                          style: AdminTextStyle.bodyMain
                                              .copyWith(
                                                fontWeight: FontWeight.w600,
                                                color: AdminColors.textPrimary,
                                              ),
                                        ),
                                        const Spacer(),
                                        TextButton.icon(
                                          onPressed: () =>
                                              _showAssignDialog(booking),
                                          icon: const Icon(
                                            Icons.edit,
                                            size: 14,
                                          ),
                                          label: const Text(
                                            'Change',
                                            style: TextStyle(fontSize: 12),
                                          ),
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            minimumSize: Size.zero,
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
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

  // Filter chips logic removed to simplify UI

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status) {
      case 'Pending':
        color = AdminColors.warning;
        break;
      case 'Assigned':
        color = AdminColors.info;
        break;
      case 'In Progress': // Added In Progress
        color = Colors.blue;
        break;
      case 'Completed':
        color = AdminColors.success;
        break;
      case 'Cancelled':
        color = AdminColors.error;
        break;
      default:
        color = AdminColors.textSecondary;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bookmark_border,
            size: 64,
            color: AdminColors.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          const Text('No bookings found.', style: AdminTextStyle.bodySecondary),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AdminColors.textSecondary),
        const SizedBox(width: 8),
        Text('$label: ', style: AdminTextStyle.bodySecondary),
        Expanded(
          child: Text(
            value,
            style: AdminTextStyle.bodyMain.copyWith(
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _showAssignDialog(BookingModel booking) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assign Staff'),
        content: SizedBox(
          width: 400,
          height: 300,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .where('role', isEqualTo: 'staff')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting)
                return const Center(child: CircularProgressIndicator());
              final staff = snapshot.data?.docs ?? [];
              if (staff.isEmpty)
                return const Center(child: Text('No staff members found'));
              return ListView.builder(
                itemCount: staff.length,
                itemBuilder: (context, index) {
                  final data = staff[index].data() as Map<String, dynamic>;
                  return ListTile(
                    title: Text(data['name'] ?? 'Unknown Staff'),
                    onTap: () {
                      _bookingService.assignStaff(
                        booking.id,
                        data['staffId'], // Use custom ID
                        data['name'] ?? 'Unknown',
                      );
                      Navigator.pop(context);
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
