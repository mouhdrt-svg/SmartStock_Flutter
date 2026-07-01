import 'package:flutter/material.dart';
import '../stock_home.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final List<Map<String, dynamic>> modules = [
    {"title": "Stock", "icon": Icons.inventory, "color": Colors.cyan},
    {"title": "Ventes", "icon": Icons.shopping_cart, "color": Colors.orangeAccent},
    {"title": "Achats", "icon": Icons.attach_money, "color": Colors.greenAccent},
    {"title": "Livraison", "icon": Icons.local_shipping, "color": Colors.blueAccent},
    {"title": "Factures", "icon": Icons.receipt_long, "color": Colors.amber},
    {"title": "Rapports", "icon": Icons.bar_chart, "color": Colors.purpleAccent},
    {"title": "Litiges", "icon": Icons.report_problem, "color": Colors.redAccent},
    {"title": "Paramètres", "icon": Icons.settings, "color": Colors.blueGrey},
  ];

  @override
  Widget build(BuildContext context) {
    const Color primaryDark = Color(0xFF2D3436);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFEEF2F3),
              Color(0xFFE0EAFC),
            ],
          ),
        ),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              floating: true,
              centerTitle: false,
              title: const Text(
                "DRM-AI SmartStock",
                style: TextStyle(
                  color: primaryDark,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_none_rounded, color: primaryDark, size: 24),
                  onPressed: () {},
                ),
              ],
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blueGrey.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 30,
                            backgroundColor: Color(0xFFE0EAFC),
                            child: Icon(Icons.person, color: Colors.blueAccent, size: 30),
                          ),
                          const SizedBox(width: 15),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Mohammed Boumellal",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: primaryDark,
                                ),
                              ),
                              const Text(
                                "Responsable Logistique",
                                style: TextStyle(color: Colors.black45, fontSize: 14),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.1,
                ),
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final module = modules[index];
                    return GestureDetector(
                      onTap: () {
                        if (module['title'] == "Stock") {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const StockHomeScreen()));
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: module['color'].withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(module['icon'], size: 28, color: module['color']),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              module['title'],
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: primaryDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: modules.length,
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey.shade400,
        elevation: 10,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        iconSize: 24,
        showSelectedLabels: true,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: "Accueil"),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2_rounded), label: "Stock"),
          BottomNavigationBarItem(icon: Icon(Icons.notifications_rounded), label: "Alertes"),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: "Profil"),
        ],
      ),
    );
  }
}