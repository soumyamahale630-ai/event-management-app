import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../models/quotation.dart';
import '../services/quotation_pdf_service.dart';

/// Shows a live PDF preview with built-in print / share / save actions
/// (provided by the `printing` package) for the given [quotation].
class QuotationPreviewScreen extends StatelessWidget {
  final Quotation quotation;
  final String companyName;

  const QuotationPreviewScreen({
    super.key,
    required this.quotation,
    this.companyName = 'Your Event Company',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Quotation · ${quotation.clientName}')),
      body: PdfPreview(
        build: (format) => QuotationPdfService.build(
          quotation: quotation,
          companyName: companyName,
        ),
        canChangePageFormat: false,
        canChangeOrientation: false,
        pdfFileName:
            'quotation_${quotation.clientName.replaceAll(RegExp(r'\s+'), '_')}.pdf',
      ),
    );
  }
}
