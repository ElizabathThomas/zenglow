import 'package:flutter/material.dart';
import '../theme/admin_colors.dart';
import '../theme/admin_textstyle.dart';
import '../widgets/loading_widget.dart';
import '../widgets/admin_header.dart';
import '../../services/payment_service.dart';
import '../../models/payment_model.dart';
import 'package:intl/intl.dart';

class AdminPaymentsScreen extends StatefulWidget {
  const AdminPaymentsScreen({super.key});

  @override
  State<AdminPaymentsScreen> createState() => _AdminPaymentsScreenState();
}

class _AdminPaymentsScreenState extends State<AdminPaymentsScreen> {
  final PaymentService _paymentService = PaymentService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AdminHeader(title: 'Payments'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    StreamBuilder<List<PaymentModel>>(
                      stream: _paymentService.getAllPayments(),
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

                        final payments = snapshot.data ?? [];
                        if (payments.isEmpty) {
                          return _buildEmptyState();
                        }

                        return Container(
                          decoration: BoxDecoration(
                            color: AdminColors.cardBackground,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.all(20),
                                child: Text(
                                  'Payments Log',
                                  style: AdminTextStyle.subheadline,
                                ),
                              ),
                              const Divider(height: 1),
                              // Header Row
                              Container(
                                color: AdminColors.background.withOpacity(0.5),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'TX ID',
                                        style: AdminTextStyle.tableHeader,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'BOOK ID',
                                        style: AdminTextStyle.tableHeader,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'DATE',
                                        style: AdminTextStyle.tableHeader,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'STATUS',
                                        style: AdminTextStyle.tableHeader,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Text(
                                        'AMOUNT',
                                        style: AdminTextStyle.tableHeader,
                                        textAlign: TextAlign.right,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: payments.length,
                                separatorBuilder: (context, index) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final payment = payments[index];
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            '#${(payment.id ?? "").substring(0, (payment.id ?? "").length < 6 ? (payment.id ?? "").length : 6).toUpperCase()}',
                                            style: AdminTextStyle.bodyBold
                                                .copyWith(fontSize: 12),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            '#${payment.bookingId.substring(0, payment.bookingId.length < 5 ? payment.bookingId.length : 5)}',
                                            style: AdminTextStyle.bodyMain
                                                .copyWith(fontSize: 12),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            DateFormat(
                                              'MMM dd',
                                            ).format(payment.timestamp),
                                            style: AdminTextStyle.bodySecondary
                                                .copyWith(fontSize: 12),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: _buildStatusBadge(
                                            payment.status,
                                          ),
                                        ),
                                        Expanded(
                                          flex: 1,
                                          child: Text(
                                            '₹${payment.amount.toStringAsFixed(0)}',
                                            textAlign: TextAlign.right,
                                            style: AdminTextStyle.bodyBold
                                                .copyWith(
                                                  color: AdminColors.primary,
                                                  fontSize: 12,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'completed':
        color = AdminColors.success;
        break;
      case 'pending':
        color = AdminColors.warning;
        break;
      case 'failed':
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
          fontSize: 10,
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
            Icons.receipt_long_outlined,
            size: 64,
            color: AdminColors.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'No transactions recorded yet.',
            style: AdminTextStyle.bodySecondary,
          ),
        ],
      ),
    );
  }
}
