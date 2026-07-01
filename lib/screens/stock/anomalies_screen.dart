import 'package:flutter/material.dart';

class AnomaliesScreen extends StatelessWidget {
  const AnomaliesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> anomalies = [
      {
        "type": "Stock insuffisant",
        "produit": "Tuyau PVC 16mm",
        "etat": "Urgent",
        "date": "Aujourd'hui",
        "color": const Color(0xFFF44336),
        "icon": Icons.error_rounded
      },
      {
        "type": "Erreur de saisie",
        "produit": "Pompe à eau",
        "etat": "Résolu",
        "date": "Hier",
        "color": const Color(0xFF4CAF50),
        "icon": Icons.check_circle_rounded
      },
      {
        "type": "Produit endommagé",
        "produit": "Filtre à sable",
        "etat": "En cours",
        "date": "Il y a 2 jours",
        "color": const Color(0xFFFF9800),
        "icon": Icons.warning_rounded
      },
      {
        "type": "Péremption proche",
        "produit": "Goutteur",
        "etat": "À traiter",
        "date": "Il y a 3 jours",
        "color": const Color(0xFF2196F3),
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
          "Anomalies",
          style: TextStyle(
            color: Color(0xFF2C3E50),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded, color: Color(0xFF2C3E50)),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF44336), Color(0xFFD32F2F)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF44336).withOpacity(0.3),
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
                  child: const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Alertes Actives",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "4 anomalies",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: anomalies.length,
              itemBuilder: (context, index) {
                final a = anomalies[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            (a['color'] as Color).withOpacity(0.8),
                            a['color'] as Color,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        a['icon'] as IconData,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    title: Text(
                      a["type"] as String,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 6),
                        Text(
                          a["produit"] as String,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: (a['color'] as Color).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                a["etat"] as String,
                                style: TextStyle(
                                  color: a['color'] as Color,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(Icons.access_time_rounded, size: 14, color: Colors.grey[400]),
                            const SizedBox(width: 4),
                            Text(
                              a["date"] as String,
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFF95A5A6)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}