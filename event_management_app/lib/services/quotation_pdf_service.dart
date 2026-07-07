import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/quotation.dart';

/// Renders a [Quotation] into branded, shareable PDF bytes.
/// Pure/stateless — no Firestore or platform dependency, so it's easy to
/// preview, print, or unit test independently of storage.
class QuotationPdfService {
  static Future<Uint8List> build({
    required Quotation quotation,
    required String companyName,
  }) async {
    final doc = pw.Document();
    final currency = NumberFormat.currency(symbol: '\$');
    final dateFmt = DateFormat.yMMMd();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  companyName,
                  style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(
                  'QUOTATION',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.deepPurple700,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 4),
            pw.Text('Generated ${dateFmt.format(quotation.createdAt)}',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
            pw.Divider(height: 20, color: PdfColors.grey400),
          ],
        ),
        footer: (context) => pw.Column(
          children: [
            pw.Divider(height: 12, color: PdfColors.grey400),
            pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
            ),
          ],
        ),
        build: (context) => [
          // Client + event details
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Prepared For',
                        style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 2),
                    pw.Text(quotation.clientName),
                    if (quotation.clientContact.isNotEmpty) pw.Text(quotation.clientContact),
                  ],
                ),
              ),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Event Details',
                        style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 2),
                    pw.Text('Type: ${quotation.eventType}'),
                    pw.Text('Date: ${dateFmt.format(quotation.eventDate)}'),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 20),

          // Line items table
          pw.TableHelper.fromTextArray(
            headerDecoration: const pw.BoxDecoration(color: PdfColors.deepPurple50),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
            cellStyle: const pw.TextStyle(fontSize: 10),
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.centerLeft,
              2: pw.Alignment.centerRight,
              3: pw.Alignment.centerRight,
              4: pw.Alignment.centerRight,
            },
            headers: ['Item', 'Category', 'Qty', 'Unit Price', 'Total'],
            data: quotation.items
                .map((item) => [
                      item.title,
                      item.category,
                      item.quantity.toStringAsFixed(item.quantity % 1 == 0 ? 0 : 2),
                      currency.format(item.unitPrice),
                      currency.format(item.total),
                    ])
                .toList(),
          ),
          pw.SizedBox(height: 16),

          // Totals
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.SizedBox(
              width: 220,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  _totalRow('Subtotal', currency.format(quotation.subtotal)),
                  if (quotation.discountPercent > 0)
                    _totalRow('Discount (${quotation.discountPercent.toStringAsFixed(0)}%)',
                        '- ${currency.format(quotation.discountAmount)}'),
                  if (quotation.taxPercent > 0)
                    _totalRow('Tax (${quotation.taxPercent.toStringAsFixed(0)}%)',
                        currency.format(quotation.taxAmount)),
                  pw.Divider(color: PdfColors.grey400),
                  _totalRow(
                    'Total',
                    currency.format(quotation.total),
                    bold: true,
                  ),
                ],
              ),
            ),
          ),

          if (quotation.notes.isNotEmpty) ...[
            pw.SizedBox(height: 24),
            pw.Text('Notes', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 4),
            pw.Text(quotation.notes, style: const pw.TextStyle(fontSize: 10)),
          ],

          pw.SizedBox(height: 24),
          pw.Text(
            'This quotation is valid for 30 days from the date generated above.',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _totalRow(String label, String value, {bool bold = false}) {
    final style = pw.TextStyle(
      fontSize: bold ? 12 : 10,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
    );
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: style),
          pw.Text(value, style: style),
        ],
      ),
    );
  }
}
