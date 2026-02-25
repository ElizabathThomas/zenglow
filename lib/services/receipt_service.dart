import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/booking_model.dart';
import '../models/payment_model.dart';
import 'package:intl/intl.dart';

class ReceiptService {
  Future<void> generateAndPrintReceipt(
    BookingModel booking,
    PaymentModel payment,
  ) async {
    final pdf = pw.Document();

    final fontBold = await PdfGoogleFonts.interBold();
    final fontRegular = await PdfGoogleFonts.interRegular();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(24),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300, width: 0.5),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header Logo and Info
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'ZENGLOW',
                          style: pw.TextStyle(
                            font: fontBold,
                            fontSize: 32,
                            color: PdfColor.fromHex('#6B1C3D'),
                            letterSpacing: 2,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'Beauty & Wellness Sanctuary',
                          style: pw.TextStyle(
                            font: fontRegular,
                            fontSize: 10,
                            color: PdfColors.grey700,
                            fontStyle: pw.FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: pw.BoxDecoration(
                            color: PdfColor.fromHex('#6B1C3D'),
                            borderRadius: pw.BorderRadius.circular(4),
                          ),
                          child: pw.Text(
                            'INVOICE',
                            style: pw.TextStyle(
                              font: fontBold,
                              fontSize: 16,
                              color: PdfColors.white,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          '#${(payment.id != null && payment.id!.isNotEmpty) ? payment.id!.substring(payment.id!.length - 8).toUpperCase() : "TEMP"}',
                          style: pw.TextStyle(font: fontBold, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 32),
                pw.Divider(color: PdfColors.grey300),
                pw.SizedBox(height: 16),

                // Customer & Business Details
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'BILL TO:',
                          style: pw.TextStyle(
                            font: fontBold,
                            fontSize: 10,
                            color: PdfColors.grey600,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          booking.customerName,
                          style: pw.TextStyle(font: fontBold, fontSize: 13),
                        ),
                        pw.Text(
                          booking.customerPhone,
                          style: pw.TextStyle(
                            font: fontRegular,
                            fontSize: 11,
                            color: PdfColors.grey800,
                          ),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'DATE:',
                          style: pw.TextStyle(
                            font: fontBold,
                            fontSize: 10,
                            color: PdfColors.grey600,
                          ),
                        ),
                        pw.Text(
                          DateFormat('dd MMM, yyyy').format(payment.timestamp),
                          style: pw.TextStyle(font: fontRegular, fontSize: 11),
                        ),
                        pw.SizedBox(height: 12),
                        pw.Text(
                          'PAYMENT METHOD:',
                          style: pw.TextStyle(
                            font: fontBold,
                            fontSize: 10,
                            color: PdfColors.grey600,
                          ),
                        ),
                        pw.Text(
                          payment.paymentMethod,
                          style: pw.TextStyle(font: fontRegular, fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 40),

                // Table Header
                pw.Container(
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(color: PdfColors.grey100),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        child: pw.Text(
                          'SERVICE DESCRIPTION',
                          style: pw.TextStyle(font: fontBold, fontSize: 10),
                        ),
                      ),
                      pw.Container(
                        width: 80,
                        alignment: pw.Alignment.centerRight,
                        child: pw.Text(
                          'PRICE',
                          style: pw.TextStyle(font: fontBold, fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                ),

                // Table Body
                pw.Padding(
                  padding: const pw.EdgeInsets.all(8),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              booking.serviceName,
                              style: pw.TextStyle(font: fontBold, fontSize: 12),
                            ),
                            pw.SizedBox(height: 2),
                            pw.Text(
                              'Scheduled for ${DateFormat('dd MMM').format(booking.date)} at ${booking.time}',
                              style: pw.TextStyle(
                                font: fontRegular,
                                fontSize: 9,
                                color: PdfColors.grey600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      pw.Container(
                        width: 80,
                        alignment: pw.Alignment.centerRight,
                        child: pw.Text(
                          'INR ${booking.price.toStringAsFixed(2)}',
                          style: pw.TextStyle(font: fontBold, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                pw.Divider(color: PdfColors.grey300),

                // Summary
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Container(
                      width: 200,
                      child: pw.Column(
                        children: [
                          pw.SizedBox(height: 12),
                          pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text(
                                'SUBTOTAL',
                                style: pw.TextStyle(
                                  font: fontRegular,
                                  fontSize: 10,
                                ),
                              ),
                              pw.Text(
                                'INR ${booking.price.toStringAsFixed(2)}',
                                style: pw.TextStyle(
                                  font: fontRegular,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                          pw.SizedBox(height: 4),
                          pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text(
                                'TAX (0%)',
                                style: pw.TextStyle(
                                  font: fontRegular,
                                  fontSize: 10,
                                ),
                              ),
                              pw.Text(
                                'INR 0.00',
                                style: pw.TextStyle(
                                  font: fontRegular,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                          pw.SizedBox(height: 8),
                          pw.Divider(color: PdfColors.grey400),
                          pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text(
                                'TOTAL PAID',
                                style: pw.TextStyle(
                                  font: fontBold,
                                  fontSize: 14,
                                  color: PdfColor.fromHex('#6B1C3D'),
                                ),
                              ),
                              pw.Text(
                                'INR ${payment.amount.toStringAsFixed(2)}',
                                style: pw.TextStyle(
                                  font: fontBold,
                                  fontSize: 14,
                                  color: PdfColor.fromHex('#6B1C3D'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                pw.Spacer(),

                // Footer
                pw.Divider(color: PdfColors.grey300),
                pw.SizedBox(height: 16),
                pw.Center(
                  child: pw.Column(
                    children: [
                      pw.Text(
                        'Thank you for your business!',
                        style: pw.TextStyle(
                          font: fontBold,
                          fontSize: 12,
                          color: PdfColor.fromHex('#6B1C3D'),
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'This is a digitally generated receipt. No signature required.',
                        style: pw.TextStyle(
                          font: fontRegular,
                          fontSize: 8,
                          color: PdfColors.grey500,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'ZenGlow Sanctuary | 123 Wellness St, Beauty City, Glow State',
                        style: pw.TextStyle(
                          font: fontRegular,
                          fontSize: 8,
                          color: PdfColors.grey500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'ZenGlow_Receipt_${booking.id}.pdf',
    );
  }
}
