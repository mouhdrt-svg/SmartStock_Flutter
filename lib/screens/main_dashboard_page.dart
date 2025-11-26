import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// 🛑 Importation de toutes les pages des modules
import 'package:smartstock/stock_main_page.dart';
import '../screens/transport_screen.dart';
import '../screens/ventes_screen.dart';
import '../screens/achats_screen.dart';
import '../screens/rapports_screen.dart';
import '../screens/litiges_screen.dart';
import '../screens/parametres_screen.dart';
import '../screens/factures_screen.dart';
import '../screens/crm_dashboard_screen.dart';
import '../screens/rh_screen.dart';
import '../screens/maintenance_screen.dart';
import '../screens/sav_screen.dart';
import '../screens/gestion_des_risques_screen.dart';
import '../screens/finance_et_comptabilite_screen.dart';
import '../screens/QualityDashboardScreen.dart';
import '../screens/StrategicReportingScreen.dart';
import '../screens/detail/profile.dart';

// ✅ إضافة استيراد صفحة الإنتاج الجديدة هنا
import '../screens/production_screen.dart';

// 🛑 Classes temporaires pour les modules non encore séparés (au cas où)
class RisquesScreen_Mock extends StatelessWidget {
  const RisquesScreen_Mock({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text("Page Gestion des Risques")));
}

class MainDashboardPage extends StatefulWidget {
  const MainDashboardPage({super.key});

  @override
  State<MainDashboardPage> createState() => _MainDashboardPageState();
}

class _MainDashboardPageState extends State<MainDashboardPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  final FocusNode _searchFocusNode = FocusNode();

  // 📋 القائمة الرئيسية للوحدات (Modules)
  final List<Map<String, dynamic>> allModules = <Map<String, dynamic>>[
    {
      "title": "Stock",
      "icon": Icons.inventory_2_rounded,
      "color": Colors.teal,
      "page": const StockMainPage(),
      "keywords": ["stock", "produit", "inventaire", "liste", "مخزون", "منتج", "جرد"]
    },
    // ✅ تمت إضافة وحدة الإنتاج (Production) هنا لتكون قريبة من المخزون
    {
      "title": "Production",
      "icon": Icons.factory_rounded, // أيقونة المصنع مناسبة جداً
      "color": Colors.amber.shade700, // لون مميز (كهرماني)
      "page": const ProductionScreen(), // التأكد من أن اسم الكلاس في ملفك هو ProductionScreen
      "keywords": ["production", "fabrication", "usine", "entaj", "tasni3", "sinaa", "صناعة", "إنتاج"]
    },
    {
      "title": "Ventes",
      "icon": Icons.point_of_sale_rounded,
      "color": Colors.blue,
      "page": const VentesScreen(),
      "keywords": ["ventes", "commande", "facture", "client", "mabiat", "fatoura", "amil", "talab"]
    },
    {
      "title": "Achats",
      "icon": Icons.shopping_basket_rounded,
      "color": Colors.green,
      "page": const AchatsScreen(),
      "keywords": ["achats", "fournisseur", "bon de commande", "mochtariat", "mouaride"]
    },
    {
      "title": "Transport",
      "icon": Icons.local_shipping_rounded,
      "color": Colors.cyan,
      "page": const TransportScreen(),
      "keywords": ["transport", "livraison", "expédition", "tawsil", "chahne"]
    },
    {
      "title": "Rapports",
      "icon": Icons.bar_chart_rounded,
      "color": Colors.purple,
      "page": const RapportsScreen(),
      "keywords": ["rapports", "analyse", "statistiques", "taqarir", "tahlil"]
    },
    {
      "title": "RH",
      "icon": Icons.groups_rounded,
      "color": Colors.indigo,
      "page": const RhScreen(),
      "keywords": ["rh", "employé", "personnel", "paie", "mowazzafin", "rawatib"]
    },
    {
      "title": "CRM",
      "icon": Icons.support_agent_rounded,
      "color": Colors.red,
      "page": const CrmDashboardScreen(),
      "keywords": ["crm", "client", "prospect", "contact", "oumalà", "alaqat"]
    },
    {
      "title": "Maintenance",
      "icon": Icons.build_rounded,
      "color": Colors.orange,
      "page": const MaintenanceScreen(),
      "keywords": ["maintenance", "panne", "réparation", "siyana", "attal"]
    },
    {
      "title": "SAV",
      "icon": Icons.miscellaneous_services_rounded,
      "color": Colors.blueGrey,
      "page": const SAVScreen(),
      "keywords": ["sav", "service après vente", "garantie", "retour", "daman", "irjaa"]
    },
    {
      'title': 'Factures',
      'icon': Icons.receipt_long_rounded,
      'color': Colors.brown,
      'page': const FacturesScreen(),
      "keywords": ["factures", "fawatir"]
    },
    {
      "title": "Litiges",
      "icon": Icons.gavel_rounded,
      "color": Colors.deepPurple,
      "page": const LitigesScreen(),
      "keywords": ["litiges", "conflits", "réclamations", "mounaazaat", "ta3aoud", "chikayat"]
    },
    {
      "title": "Paramètres",
      "icon": Icons.settings,
      "color": Colors.grey,
      "page": const ParametersScreen(),
      "keywords": ["paramètres", "configuration", "réglage", "options", "iadadat"]
    },
    {
      "title": "Gestion des Risques",
      "icon": Icons.security_rounded,
      "color": Colors.deepOrange,
      "page": const GestionDesRisquesScreen(),
      "keywords": ["risques", "sécurité", "conformité", "makhatir", "amn"]
    },
    {
      "title": "Finance et Comptabilité",
      "icon": Icons.account_balance_rounded,
      "color": Colors.lightGreen,
      "page": const FinanceEtComptabiliteScreen(),
      "keywords": ["finance", "comptabilité", "budget", "maliya", "mouhasaba", "mizaniya"]
    },
    {
      "title": "Qualité et Certification",
      "icon": Icons.verified_user_rounded,
      "color": Colors.pink,
      "page": const QualityDashboardScreen(),
      "keywords": ["qualité", "certificat", "audit", "jawda", "chahadat", "tadqiq"]
    },
    {
      "title": "Reporting Stratégique",
      "icon": Icons.data_usage_rounded,
      "color": Colors.indigo,
      "page": const StrategicReportingScreen(),
      "keywords": ["reporting", "stratégie", "KPI", "taqarir", "istratiji"]
    },
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _searchFocusNode.addListener(() {
      if (!_searchFocusNode.hasFocus) {
        setState(() => _searchResults = []);
      }
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    final results = allModules.where((module) =>
    module['title'].toString().toLowerCase().contains(query) ||
        (module['keywords'] as List<String>).join(' ').toLowerCase().contains(query)
    ).toList();
    setState(() => _searchResults = results);
  }

  void _navigateToModule(Widget page, String title, IconData icon, Color color) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => page,
      ),
    );
  }

  // Widget Profile & Notifications
  Widget _buildProfileAndNotificationsIcons(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_none, color: Colors.white, size: 28),
          onPressed: () {
            // TODO: Notifications
          },
        ),
        const SizedBox(width: 8),
        PopupMenuButton<String>(
          offset: const Offset(0, 50),
          color: const Color(0xFF283A59),
          elevation: 10,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          icon: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.green.shade400,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 20),
          ),
          onSelected: (value) {
            if (value == 'profile') {
              Navigator.push(context, MaterialPageRoute(builder: (context) => ProfileScreen()));
            } else if (value == 'logout') {
              FirebaseAuth.instance.signOut();
            }
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            PopupMenuItem<String>(
              enabled: false,
              child: Text(
                'Connecté en tant que: ${FirebaseAuth.instance.currentUser?.displayName ?? 'Admin'}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white70),
              ),
            ),
            const PopupMenuDivider(height: 0),
            const PopupMenuItem<String>(
              value: 'profile',
              child: ListTile(
                tileColor: Color(0xFF283A59),
                contentPadding: EdgeInsets.zero,
                leading: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: Colors.transparent,
                    child: Icon(Icons.person_outline, color: Colors.blueGrey, size: 20),
                  ),
                ),
                title: Text('Mon Profil', style: TextStyle(color: Colors.white)),
              ),
            ),
            const PopupMenuItem<String>(
              value: 'password',
              child: ListTile(
                tileColor: Color(0xFF283A59),
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.lock_outline, color: Colors.blueGrey),
                title: Text('Changer Mot de Passe', style: TextStyle(color: Colors.white)),
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem<String>(
              value: 'logout',
              child: ListTile(
                tileColor: Color(0xFF283A59),
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.logout, color: Colors.redAccent),
                title: Text('Se Déconnecter', style: TextStyle(color: Colors.redAccent)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color dashboardBackgroundColor = Color(0xFF1B263B);

    return Scaffold(
      backgroundColor: dashboardBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header & Search
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                        "Modules Principaux",
                        style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white
                        )
                    ),
                    const SizedBox(height: 5),
                    Text(
                        "Bienvenue à nouveau, ${FirebaseAuth.instance.currentUser?.displayName ?? 'Admin'}!",
                        style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14
                        )
                    ),
                  ],
                ),
                const Spacer(),
                SizedBox(
                  width: 300,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: constraints.maxWidth,
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            decoration: BoxDecoration(
                                color: Colors.white10,
                                borderRadius: BorderRadius.circular(25),
                                border: Border.all(color: Colors.blueGrey.shade700)
                            ),
                            child: TextField(
                              focusNode: _searchFocusNode,
                              controller: _searchController,
                              textAlign: TextAlign.right,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                  hintText: "Rechercher un module...",
                                  hintStyle: TextStyle(color: Colors.blueGrey.shade300),
                                  border: InputBorder.none,
                                  icon: const Icon(Icons.search, color: Colors.blueGrey)
                              ),
                            ),
                          ),
                          if (_searchResults.isNotEmpty)
                            Container(
                              width: constraints.maxWidth,
                              margin: const EdgeInsets.only(top: 8),
                              constraints: const BoxConstraints(maxHeight: 250),
                              decoration: BoxDecoration(
                                color: const Color(0xFF283A59),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10)],
                              ),
                              child: ListView.builder(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                itemCount: _searchResults.length,
                                itemBuilder: (context, index) {
                                  final module = _searchResults[index];
                                  return ListTile(
                                    leading: Icon(module['icon'], color: module['color']),
                                    title: Text(module['title'], style: const TextStyle(color: Colors.white)),
                                    onTap: () => _navigateToModule(module['page'], module['title'], module['icon'], module['color']),
                                  );
                                },
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(width: 25),
                _buildProfileAndNotificationsIcons(context),
              ],
            ),
            const SizedBox(height: 25),

            // Stats Cards
            Row(
              children: [
                _buildStatCard("Total des Produits", "1,234", "+12% par rapport au mois dernier", Icons.inventory_2, Colors.blue, true),
                const SizedBox(width: 15),
                _buildStatCard("Alertes Niveau Bas", "45", "-8% par rapport au mois dernier", Icons.warning_amber, Colors.orange, false),
                const SizedBox(width: 15),
                _buildStatCard("Valeur Totale", "\$45,231", "+23% par rapport au mois dernier", Icons.attach_money, Colors.green, true),
                const SizedBox(width: 15),
                _buildStatCard("Taux de Rotation", "87%", "+5% par rapport au mois dernier", Icons.trending_up, Colors.purple, true),
              ],
            ),
            const SizedBox(height: 25),

            // ERP Banner
            Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.7,
                height: 180,
                margin: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2D6A4F), Color(0xFF3A86FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3A86FF).withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "ERP",
                      style: TextStyle(
                        fontSize: 65,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 2,
                        shadows: [
                          Shadow(
                            blurRadius: 10.0,
                            color: Colors.black45,
                            offset: Offset(3.0, 3.0),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "Enterprise Resource Planning",
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.white.withOpacity(0.9),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Graphs
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                    flex: 2,
                    child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                            color: const Color(0xFF283A59),
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))]
                        ),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                  "Évolution du Stock et des Ventes",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white
                                  )
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                  height: 200,
                                  child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        _buildBar(4000, Colors.lightBlue, "Stock"),
                                        _buildBar(2400, Colors.lightGreen, "Ventes")
                                      ]
                                  )
                              ),
                              const SizedBox(height: 20),
                              const Center(
                                  child: Text(
                                      "Graphique de Stock et de Ventes",
                                      style: TextStyle(color: Colors.blueGrey)
                                  )
                              )
                            ]
                        )
                    )
                ),
                const SizedBox(width: 20),
                Expanded(
                    child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                            color: const Color(0xFF283A59),
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))]
                        ),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                  "Produits Récents",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white
                                  )
                              ),
                              const SizedBox(height: 15),
                              _buildProductItem("Produit A", "45", "Critique", Colors.red),
                              _buildProductItem("Produit B", "12", "Faible", Colors.orange),
                              _buildProductItem("Produit C", "0", "Rupture de Stock", Colors.red),
                              _buildProductItem("Produit D", "89", "Bon", Colors.lightBlue)
                            ]
                        )
                    )
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Modules Title
            const Text(
                "Tous les Modules",
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white
                )
            ),
            const SizedBox(height: 15),

            // GridView des Modules
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 1
              ),
              itemCount: allModules.length,
              itemBuilder: (context, index) {
                final module = allModules[index];
                return GestureDetector(
                  onTap: () => _navigateToModule(module['page'], module['title'], module['icon'], module['color']),
                  child: Container(
                    decoration: BoxDecoration(
                        color: const Color(0xFF283A59),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: module['color'].withOpacity(0.4), width: 1),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))]
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                                color: module['color'].withOpacity(0.15),
                                borderRadius: BorderRadius.circular(10)
                            ),
                            child: Icon(module['icon'], size: 30, color: module['color'])
                        ),
                        const SizedBox(height: 8),
                        Text(
                          module['title'],
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white70
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Helper Methods for Widgets
  Widget _buildStatCard(String title, String value, String subtitle, IconData icon, Color color, bool isPositive) {
    return Expanded(
        child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: const Color(0xFF283A59),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))]
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12)
                            ),
                            child: Icon(icon, color: color, size: 28)
                        ),
                        Expanded( // Added Expanded to prevent overflow
                          child: Text(
                            title,
                            style: const TextStyle(
                                color: Colors.blueGrey,
                                fontSize: 13
                            ),
                            textAlign: TextAlign.right,
                            overflow: TextOverflow.ellipsis,
                          ),
                        )
                      ]
                  ),
                  const SizedBox(height: 15),
                  Text(
                      value,
                      style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white
                      )
                  ),
                  const SizedBox(height: 8),
                  Text(
                      subtitle,
                      style: TextStyle(
                          fontSize: 12,
                          color: isPositive ? Colors.lightGreen : Colors.redAccent
                      )
                  )
                ]
            )
        )
    );
  }

  Widget _buildBar(int value, Color color, String label) {
    return Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(value.toString(), style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 18)),
          const SizedBox(height: 8),
          Container(width: 80, height: (value / 50).clamp(50, 150), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8))),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.blueGrey))
        ]
    );
  }

  Widget _buildProductItem(String name, String stock, String status, Color statusColor) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: statusColor.withOpacity(0.8), borderRadius: BorderRadius.circular(12)),
                  child: Text(status, style: const TextStyle(color: Colors.white, fontSize: 11))
              ),
              Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
                    Text("Stock: $stock", style: const TextStyle(color: Colors.blueGrey, fontSize: 12))
                  ]
              )
            ]
        )
    );
  }
}