import 'package:flutter/material.dart';
import '../../models/booking_model.dart';
import '../../models/payment_model.dart';
import '../../services/payment_service.dart';
import '../../services/booking_service.dart';
import '../../core/colors.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'payment_success_screen.dart';

class PaymentScreen extends StatefulWidget {
  final BookingModel booking;

  const PaymentScreen({super.key, required this.booking});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final PaymentService _paymentService = PaymentService();
  final BookingService _bookingService = BookingService();
  bool isProcessing = false;

  void _processPayment() async {
    setState(() => isProcessing = true);

    try {
      // 1. Create Payment Record
      final payment = PaymentModel(
        id: '',
        bookingId: widget.booking.id,
        customerId: widget.booking.customerId,
        amount: widget.booking.price,
        status: 'Completed',
        paymentMethod: 'UPI/QR',
        timestamp: DateTime.now(),
      );

      final paymentId = await _paymentService.createPayment(payment);
      final confirmedPayment = PaymentModel(
        id: paymentId,
        bookingId: payment.bookingId,
        customerId: payment.customerId,
        amount: payment.amount,
        status: payment.status,
        paymentMethod: payment.paymentMethod,
        timestamp: payment.timestamp,
      );

      // 2. Update Booking Status
      await _bookingService.updateBookingStatus(widget.booking.id, 'Paid');

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentSuccessScreen(
            booking: widget.booking,
            payment: confirmedPayment,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Payment failed: $e')));
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background, // Ensure solid background
      appBar: AppBar(
        title: const Text(
          'Secure Payment',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'Scan to Pay',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '₹${widget.booking.price}',
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF800020),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // QR Container with explicit size to prevent jumps
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.grey.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: QrImageView(
                      data:
                          'upi://pay?pa=zenglow@upi&pn=ZenGlow&am=${widget.booking.price}&cu=INR',
                      version: QrVersions.auto,
                      size: 180.0,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Scan this QR using any UPI app like GPay, PhonePe, or Paytm',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            _buildActionButtons(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 60,
          child: ElevatedButton(
            onPressed: isProcessing ? null : _processPayment,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF800020),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              elevation: 4,
              shadowColor: const Color(0xFF800020).withOpacity(0.4),
            ),
            child: isProcessing
                ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Confirm Payment',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Cancel Payment',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
