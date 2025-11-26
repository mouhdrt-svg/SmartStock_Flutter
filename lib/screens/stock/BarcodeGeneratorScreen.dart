import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:barcode_widget/barcode_widget.dart'; // 👈 استيراد مكتبة الباركود

class BarcodeGeneratorScreen extends StatefulWidget {
  const BarcodeGeneratorScreen({super.key});

  @override
  State<BarcodeGeneratorScreen> createState() => _BarcodeGeneratorScreenState();
}

class _BarcodeGeneratorScreenState extends State<BarcodeGeneratorScreen> {
  final TextEditingController _textController = TextEditingController();
  // النص الذي سيتم تحويله
  String _encodedData = 'Ex: 1234567890';

  final Color cardColor = const Color(0xFF282C3E);
  final Color primaryAccent = const Color(0xFF00BCD4);
  final Color textColor = Colors.white;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  // دالة لتحديث الأكواد (QR والباركود)
  void _generateCodes() {
    setState(() {
      // نستخدم النص المدخل أو نصاً افتراضياً إذا كان فارغاً
      _encodedData = _textController.text.isNotEmpty
          ? _textController.text
          : 'Ex: 1234567890';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40.0),
      color: const Color(0xFF1E2734), // خلفية داكنة متناسقة
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- العنوان ---
          Text(
            "GÉNÉRATEUR DE CODES QR & BARCODES",
            style: TextStyle(
              color: textColor,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "Convertissez rapidement du texte ou des identifiants en codes scannables.",
            style: TextStyle(color: textColor.withOpacity(0.7), fontSize: 16),
          ),
          const SizedBox(height: 30),

          // --- بطاقة الإدخال والتوليد ---
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                )
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. حقل الإدخال وزر التوليد
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Texte/Données à Encoder",
                        style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _textController,
                        maxLines: 5,
                        style: TextStyle(color: textColor, fontSize: 16),
                        decoration: InputDecoration(
                          hintText: "Ex: Numéro de produit, Code-barres, URL...",
                          hintStyle: TextStyle(color: textColor.withOpacity(0.5)),
                          fillColor: Colors.white.withOpacity(0.05),
                          filled: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: _generateCodes,
                        icon: const Icon(Icons.qr_code_2_rounded, color: Colors.black),
                        label: const Text(
                          "Générer les Codes",
                          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryAccent,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 40),

                // 2. شاشة عرض الأكواد (QR + Barcode)
                Expanded(
                  flex: 3,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- عرض كود QR ---
                      _buildCodeDisplay(
                        child: QrImageView(
                          data: _encodedData,
                          version: QrVersions.auto,
                          size: 150.0,
                          backgroundColor: Colors.white,
                          padding: EdgeInsets.zero,
                        ),
                        title: "Code QR",
                      ),
                      const SizedBox(width: 20),
                      // --- عرض الباركود (Code 128) ---
                      _buildCodeDisplay(
                        child: BarcodeWidget(
                          data: _encodedData,
                          barcode: Barcode.code128(), // 👈 توليد باركود 128
                          color: Colors.black,
                          width: 200,
                          height: 150,
                          backgroundColor: Colors.white,
                          padding: EdgeInsets.zero,
                          // textStyle: const TextStyle(fontSize: 14, color: Colors.black), // 👈 قم بحذف هذا السطر
                        ),
                        title: "Code-Barres 128",
                        width: 220.0,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // دالة مساعدة لإنشاء حاوية عرض الكود
  Widget _buildCodeDisplay({required Widget child, required String title, double width = 180.0}) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(color: cardColor, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          child,
          const SizedBox(height: 10),
          Text(
            _encodedData,
            textAlign: TextAlign.center,
            style: TextStyle(color: cardColor.withOpacity(0.8), fontSize: 12),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}