// lib/screens/detail/amdec_export_screen.dart

import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:excel/excel.dart' as excel;
import 'dart:io' show Platform;
import 'package:universal_html/html.dart' as html;

// ========================================================================
// 📊 بيانات AMDEC للاستخدام في التصدير
// ========================================================================

final List<List<dynamic>> amdecData = [
  ['Panne Serveur', 9, 5, 6, 270, 'Mise en place de Redondance', 'Done'],
  ['Erreur Stock (AI)', 6, 7, 4, 168, 'Audit & Formation', 'Done'],
  ['Fuite Données', 10, 3, 7, 210, 'Cryptage / Sécurité', 'Pending'],
  ['Mauvaise Livraison', 7, 4, 3, 84, 'Vérification 2 étapes', 'Done'],
];

final List<String> headers = ['Mode Défaillance', 'Gravité', 'Occur.', 'Détec.', 'RPN', 'Action Corrective', 'Statut'];


// ========================================================================
// 🖥️ واجهة التصدير
// ========================================================================

class AmdecExportScreen extends StatefulWidget {
  const AmdecExportScreen({super.key});

  @override
  State<AmdecExportScreen> createState() => _AmdecExportScreenState();
}

class _AmdecExportScreenState extends State<AmdecExportScreen> {
  bool _isLoadingPdf = false;
  bool _isLoadingExcel = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 1. زر تصدير PDF
          ElevatedButton.icon(
            onPressed: _isLoadingPdf ? null : _exportPdf,
            icon: _isLoadingPdf
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                : const Icon(Icons.picture_as_pdf),
            label: Text(_isLoadingPdf ? "Génération PDF..." : "Export PDF"),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15)),
          ),
          const SizedBox(height: 30),

          // 2. زر تصدير Excel
          ElevatedButton.icon(
            onPressed: _isLoadingExcel ? null : _exportExcel,
            icon: _isLoadingExcel
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                : const Icon(Icons.grid_on),
            label: Text(_isLoadingExcel ? "Génération Excel..." : "Export Excel"),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15)),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------------
  // ⚙️ وظيفة تصدير PDF (تم التعديل)
  // ----------------------------------------------------------------------
  Future<void> _exportPdf() async {
    setState(() { _isLoadingPdf = true; });

    // ✅ التعديل: لا حاجة لاستخدام await هنا لتقليل الزمن
    final pdf = pw.Document();

    // بناء جدول البيانات في الـ PDF
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Analyse AMDEC - Tableau de Risques', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                headers: headers,
                data: amdecData,
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey700),
                cellStyle: const pw.TextStyle(fontSize: 10),
                cellAlignment: pw.Alignment.centerLeft,
                columnWidths: {
                  0: const pw.FractionColumnWidth(0.30),
                  4: const pw.FractionColumnWidth(0.10),
                },
              ),
            ],
          );
        },
      ),
    );

    // ✅ التعديل: استخدم Future.microtask لضمان أن العملية السريعة تحدث في وقت مبكر
    await Future.microtask(() async {
      final bytes = await pdf.save();
      _downloadFile(bytes, 'AMDEC_Rapport.pdf', 'application/pdf');
    });

    setState(() { _isLoadingPdf = false; });
  }

  // ----------------------------------------------------------------------
  // ⚙️ وظيفة تصدير Excel (تم التعديل)
  // ----------------------------------------------------------------------
  Future<void> _exportExcel() async {
    setState(() { _isLoadingExcel = true; });

    final excelFile = excel.Excel.createExcel();
    final sheet = excelFile['AMDEC Risques'];

    // إضافة رأس الجدول
    for (var i = 0; i < headers.length; i++) {
      sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
          .value = headers[i];
    }

    // إضافة البيانات
    for (var row = 0; row < amdecData.length; row++) {
      for (var col = 0; col < amdecData[row].length; col++) {
        var cell = sheet.cell(excel.CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row + 1));
        cell.value = amdecData[row][col];
      }
    }

    // ✅ التعديل: استخدم Future.microtask لضمان أن العملية السريعة تحدث في وقت مبكر
    await Future.microtask(() async {
      final bytes = await excelFile.encode();
      if (bytes != null) {
        _downloadFile(bytes, 'AMDEC_Tableau.xlsx', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
      }
    });

    setState(() { _isLoadingExcel = false; });
  }

  // ----------------------------------------------------------------------
  // 📥 دالة مساعدة لتنزيل الملف في بيئة الويب (Flutter Web)
  // ----------------------------------------------------------------------
  void _downloadFile(List<int> bytes, String fileName, String mimeType) {
    // هذه هي الدالة التي تقوم بالتنزيل الفعلي
    if (identical(0, 0.0) && (Platform.isIOS || Platform.isAndroid)) {
      // Logic for Native Mobile
    } else {
      // Web Environment
      final blob = html.Blob([bytes], mimeType);
      final url = html.Url.createObjectUrlFromBlob(blob);

      // ✅ التعديل: يجب أن يتم استدعاء .click() مباشرة في سياق المتصفح.
      final anchor = html.AnchorElement(href: url)
        ..setAttribute("download", fileName)
        ..click(); // 💡 هذا هو الاستدعاء الحساس لحظر النوافذ المنبثقة

      html.Url.revokeObjectUrl(url);

      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تم تصدير الملف: $fileName بنجاح!'))
      );
    }
  }
}