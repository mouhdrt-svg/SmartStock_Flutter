import 'package:flutter/material.dart';
import 'stock_home.dart'; // ✅ استيراد واجهة stock الجديدة

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final List<Map<String, dynamic>> modules = [
    {"title": "Stock", "icon": Icons.inventory, "color": Colors.teal},
    {"title": "Ventes", "icon": Icons.shopping_cart, "color": Colors.blue},
    {"title": "Achats", "icon": Icons.attach_money, "color": Colors.green},
    {"title": "Livraison", "icon": Icons.local_shipping, "color": Colors.lightBlue},
    {"title": "Factures", "icon": Icons.receipt_long, "color": Colors.orange},
    {"title": "Rapports", "icon": Icons.bar_chart, "color": Colors.purple},
    {"title": "Litiges", "icon": Icons.report_problem, "color": Colors.redAccent},
    {"title": "Paramètres", "icon": Icons.settings, "color": Colors.grey},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: const Color(0xFFF7FAFC),

        // ✅ AppBar رمادي فاتح
        appBar: AppBar(
          backgroundColor: const Color(0xFFEDEDED),
          elevation: 0,
          title: Row(
            children: [
              Image.asset(
                'assets/images/profile.png', // شعار صغير
                height: 28,
              ),
              const SizedBox(width: 8),
              const Text(
                "SmartStock",
                style: TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 16.0),
              child: Icon(Icons.notifications, color: Colors.black54),
            ),
          ],
        ),

        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
              children: [
          // 🔹 بطاقة البروفايل
          Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.15),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 35,
                backgroundImage: AssetImage('assets/images/profile.png'),
              ),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "Mohammed Boumellal",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    "Responsable Logistique",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        // 🔹 شبكة الوحدات
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: modules.length,gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
          itemBuilder: (context, index) {
            final module = modules[index];
            return GestureDetector(
              onTap: () {
                // ✅ هنا نربط فقط زر Stock
                if (module['title'] == "Stock") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const StockHomeScreen()),
                  );
                } else {
// 🔹 عند الضغط على أي Module
                  onTap: () {
                    switch (modules[index]['title']) {
                      case "Stock":
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const StockListScreen()),
                        );
                        break;
                      case "Ventes":
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const VentesScreen()),
                        );
                        break;
                      case "Achats":
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const AchatsScreen()),
                        );
                        break;
                      case "Livraison":
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const LivraisonScreen()),
                        );
                        break;
                      case "Factures":
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const FacturesScreen()),
                        );
                        break;
                      case "Rapports":
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const RapportsScreen()),
                        );
                        break;
                      case "Litiges":
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const LitigesScreen()),
                        );
                        break;
                      case "Paramètres":
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const ParametresScreen()),
                        );
                        break;
                    }
                  },
              child: Container(
                decoration: BoxDecoration(
                  color: module['color'].withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: module['color'].withOpacity(0.4),
                    width: 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(module['icon'], size: 50, color: module['color']),
                    const SizedBox(height: 10),
                    Text(
                      module['title'],
                      style: TextStyle(
                        fontSize: 18,
                        color: module['color'].shade700,
                        fontWeight: FontWeight.bold,
                      ),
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

      // 🔹 الشريط السفلي
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Accueil"),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: "Employés"),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: "Recherche"),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: "Alertes"),
          BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: "Plus"),
        ],
      ),
    );
  }
}