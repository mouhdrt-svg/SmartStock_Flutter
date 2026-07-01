import 'package:flutter/material.dart';

class MarketingAiScreen extends StatefulWidget {
  const MarketingAiScreen({super.key});

  @override
  State<MarketingAiScreen> createState() => _MarketingAiScreenState();
}

class _MarketingAiScreenState extends State<MarketingAiScreen> {
  String selectedPlatform = "Instagram";
  bool isGenerating = false;

  // قائمة المنصات المدعومة
  final List<Map<String, dynamic>> platforms = [
    {"name": "Instagram", "icon": Icons.camera_alt, "color": Colors.pink},
    {"name": "Facebook", "icon": Icons.facebook, "color": Colors.blue},
    {"name": "WhatsApp", "icon": Icons.chat, "color": Colors.green},
    {"name": "TikTok", "icon": Icons.music_note, "color": Colors.black},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Marketing AI Studio", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.indigo.shade900,
        elevation: 0.5,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildIntroduction(),
            const SizedBox(height: 30),
            const Text("1. Choisir la plateforme", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            _buildPlatformSelector(),
            const SizedBox(height: 30),
            const Text("2. Image du Produit", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            _buildUploadZone(),
            const SizedBox(height: 40),
            _buildGenerateButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildIntroduction() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.indigo.shade700, Colors.indigo.shade400]),
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Row(
        children: [
          Icon(Icons.auto_awesome, color: Colors.white, size: 40),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Transformez vos produits", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                Text("L'IA crée des visuels professionnels pour vos réseaux sociaux en un clic.", style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlatformSelector() {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: platforms.length,
        itemBuilder: (context, index) {
          bool isSelected = selectedPlatform == platforms[index]['name'];
          return GestureDetector(
            onTap: () => setState(() => selectedPlatform = platforms[index]['name']),
            child: Container(
              width: 100,
              margin: const EdgeInsets.only(right: 15),
              decoration: BoxDecoration(
                color: isSelected ? platforms[index]['color'] : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isSelected ? platforms[index]['color'] : Colors.grey.shade300),
                boxShadow: isSelected ? [BoxShadow(color: platforms[index]['color'].withOpacity(0.3), blurRadius: 8)] : [],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(platforms[index]['icon'], color: isSelected ? Colors.white : Colors.grey, size: 30),
                  const SizedBox(height: 8),
                  Text(platforms[index]['name'], style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildUploadZone() {
    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.indigo.shade100, style: BorderStyle.solid),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_upload_outlined, size: 50, color: Colors.indigo.shade200),
          const SizedBox(height: 10),
          const Text("Cliquez لإضافة صورة المنتج", style: TextStyle(fontWeight: FontWeight.bold)),
          const Text("PNG, JPG (Max 5MB)", style: TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildGenerateButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton.icon(
        onPressed: () {
          setState(() => isGenerating = true);
          // تأخير وهمي لمحاكاة المعالجة
          Future.delayed(const Duration(seconds: 3), () {
            if (mounted) setState(() => isGenerating = false);
          });
        },
        icon: isGenerating
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Icon(Icons.auto_awesome),
        label: Text(isGenerating ? "Génération en cours..." : "Générer la publicité $selectedPlatform"),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.indigo.shade900,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
} // <--- تأكد من وجود هذا القوس لإغلاق الكلاس