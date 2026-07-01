import 'package:flutter/material.dart';

class LitigesScreen extends StatelessWidget {
  const LitigesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // قائمة بيانات وهمية للنزاعات
    final List<Map<String, dynamic>> litiges = [
      {
        "titre": "Produit défectueux",
        "description": "Pompe reçue ne fonctionne pas",
        "statut": "En attente",
        "priorite": "Haute",
        "date": "Aujourd'hui",
        "color": const Color(0xFFF44336),
        "icon": Icons.report_problem_rounded
      },
      {
        "titre": "Livraison incomplète",
        "description": "Manque 10 unités de tuyaux",
        "statut": "En cours",
        "priorite": "Moyenne",
        "date": "Hier",
        "color": const Color(0xFFFF9800),
        "icon": Icons.local_shipping_rounded
      },
      {
        "titre": "Erreur de facturation",
        "description": "Prix incorrect sur facture #1234",
        "statut": "Résolu",
        "priorite": "Basse",
        "date": "Il y a 2 jours",
        "color": const Color(0xFF4CAF50),
        "icon": Icons.receipt_long_rounded
      },
      {
        "titre": "Retard de livraison",
        "description": "Commande en retard de 5 jours",
        "statut": "En cours",
        "priorite": "Haute",
        "date": "Il y a 3 jours",
        "color": const Color(0xFFFF9800),
        "icon": Icons.schedule_rounded
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF2C3E50)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Litiges",
          style: TextStyle(
            color: Color(0xFF2C3E50),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_rounded, color: Color(0xFFFF5722)),
            onPressed: () {
              // TODO: Implement add new litige functionality
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // --- بداية البطاقة العلوية ---
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF5722), Color(0xFFE64A19)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF5722).withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.report_problem_rounded, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Total Réclamations",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        // استخدام طول القائمة لعرض العدد ديناميكياً
                        "${litiges.length} Litiges",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // --- نهاية البطاقة العلوية ---

          // --- بداية قائمة النزاعات ---
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: litiges.length,
              itemBuilder: (context, index) {
                final litige = litiges[index];
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: (litige['color'] as Color).withOpacity(0.1),
                      child: Icon(
                        litige['icon'] as IconData,
                        color: litige['color'] as Color,
                      ),
                    ),
                    title: Text(
                      litige['titre'] as String,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(litige['description'] as String),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          litige['statut'] as String,
                          style: TextStyle(
                            color: litige['color'] as Color,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          litige['date'] as String,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // --- نهاية قائمة النزاعات ---
        ],
      ),
    );
  }
}
