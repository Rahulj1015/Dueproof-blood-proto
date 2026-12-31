import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/due.dart';

class PdfService {
  Future<void> shareDueBill(Due due, String shopName) async {
    final document = pw.Document();
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Padding(
          padding: const pw.EdgeInsets.all(32),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                shopName.isEmpty ? 'DueProof' : shopName,
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 24),
              pw.Text('Customer: ${due.partyName}'),
              pw.Text('Phone: ${due.phone}'),
              pw.Text('Amount: Rs. ${due.amount.toStringAsFixed(2)}'),
              pw.Text(
                'Due date: ${due.dueDate.toLocal().toString().substring(0, 10)}',
              ),
              pw.SizedBox(height: 16),
              pw.Text(
                due.status == DueStatus.paid
                    ? 'Status: Paid'
                    : 'Balance: Rs. ${due.remainingAmount.toStringAsFixed(2)}',
              ),
            ],
          ),
        ),
      ),
    );
    final bytes = await document.save();
    await Printing.sharePdf(
      bytes: Uint8List.fromList(bytes),
      filename: 'due_${due.id ?? 'bill'}.pdf',
    );
  }
}
