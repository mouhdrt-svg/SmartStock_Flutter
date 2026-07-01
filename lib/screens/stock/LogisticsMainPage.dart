import 'package:flutter/material.dart';

// ----------------------------------------------------------------------
// 1. Définition du menu de la barre latérale (Sidebar Menu Items)
// Contient les 7 sections requises
// ----------------------------------------------------------------------

class LogisticsMenuItem {
  final String title;
  final IconData icon;
  final Widget screen;

  const LogisticsMenuItem({required this.title, required this.icon, required this.screen});
}

// ----------------------------------------------------------------------
// 2. Définition des écrans de contenu (Screens for each of the 7 sections)
// ----------------------------------------------------------------------

// 1. 📥 Gestion des commandes
class OrderManagementScreen extends StatelessWidget {
  const OrderManagementScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Écran de gestion et réception des commandes (tableau des commandes, statut)',
        style: TextStyle(fontSize: 18, color: Color(0xFF3498DB)),
      ),
    );
  }
}

// 2. 📦 Préparation des produits
class PreparationScreen extends StatelessWidget {
  const PreparationScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Écran de préparation des marchandises (sélection du stock, mise à jour des quantités, bon de préparation)',
        style: TextStyle(fontSize: 18, color: Color(0xFF3498DB)),
      ),
    );
  }
}

// 3. 🚛 Gestion des chargements
class ChargementLoadScreen extends StatelessWidget {
  const ChargementLoadScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Écran de chargement des marchandises (identification du camion, poids, création du bon de chargement)',
        style: TextStyle(fontSize: 18, color: Color(0xFF3498DB)),
      ),
    );
  }
}

// 4. 🗺️ Gestion des expéditions
class ExpeditionScreen extends StatelessWidget {
  const ExpeditionScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Écran d\'expédition et de livraison (suivi de l\'état de livraison, signature électronique)',
        style: TextStyle(fontSize: 18, color: Color(0xFF3498DB)),
      ),
    );
  }
}

// 5. 🧾 Gestion documentaire
class DocumentScreen extends StatelessWidget {
  const DocumentScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Écran de gestion des documents (impression des bons de préparation, chargement et livraison)',
        style: TextStyle(fontSize: 18, color: Color(0xFF3498DB)),
      ),
    );
  }
}

// 6. 📊 Tableau de bord
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Écran du tableau de bord (statistiques de performance, retards, taux d\'achèvement)',
        style: TextStyle(fontSize: 18, color: Color(0xFF3498DB)),
      ),
    );
  }
}

// 7. 👤 Gestion des utilisateurs
class UserManagementScreen extends StatelessWidget {
  const UserManagementScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Écran de gestion des utilisateurs et des permissions (attribution des rôles : Agent, Chauffeur, Admin)',
        style: TextStyle(fontSize: 18, color: Color(0xFF3498DB)),
      ),
    );
  }
}

// ----------------------------------------------------------------------
// 3. Page principale de la logistique (LogisticsMainPage) - Point d'entrée
// ----------------------------------------------------------------------

class LogisticsMainPage extends StatefulWidget {
  const LogisticsMainPage({super.key});

  @override
  State<LogisticsMainPage> createState() => _LogisticsMainPageState();
}

class _LogisticsMainPageState extends State<LogisticsMainPage> {
  // Liste complète basée sur les 7 exigences
  final List<LogisticsMenuItem> _menuItems = [
    LogisticsMenuItem(
      title: '1. Gestion des commandes 📥',
      icon: Icons.receipt_long,
      screen: const OrderManagementScreen(),
    ),
    LogisticsMenuItem(
      title: '2. Préparation marchandises 📦',
      icon: Icons.inventory_2_rounded,
      screen: const PreparationScreen(),
    ),
    LogisticsMenuItem(
      title: '3. Gestion des chargements 🚛',
      icon: Icons.local_shipping_rounded,
      screen: const ChargementLoadScreen(),
    ),
    LogisticsMenuItem(
      title: '4. Expédition et livraison 🗺️',
      icon: Icons.delivery_dining_rounded,
      screen: const ExpeditionScreen(),
    ),
    LogisticsMenuItem(
      title: '5. Gestion documentaire 🧾',
      icon: Icons.description_rounded,
      screen: const DocumentScreen(),
    ),
    LogisticsMenuItem(
      title: '6. Tableau de bord 📊',
      icon: Icons.dashboard_rounded,
      screen: const DashboardScreen(),
    ),
    // 7. Gestion des utilisateurs
    LogisticsMenuItem(
      title: '7. Gestion des utilisateurs 👤',
      icon: Icons.people_alt_rounded,
      screen: const UserManagementScreen(),
    ),
  ];

  int _selectedIndex = 2; // L'onglet par défaut est "Gestion des chargements"

  @override
  Widget build(BuildContext context) {
    // La direction du texte est changée en LTR pour s'adapter aux titres français
    return Directionality(
      textDirection: TextDirection.ltr, // Changé à LTR pour le français
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        body: Row(
          children: [
            // 1. Barre latérale (Sidebar)
            Container(
              width: 290, // تم زيادة العرض إلى 290 لتجنب التجاوز
              decoration: const BoxDecoration(
                color: Color(0xFF2C3E50), // Couleur de fond sombre
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(4, 0),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo/Titre du système
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 30.0, horizontal: 20.0),
                    child: Text(
                      'Système de Logistique',
                      style: TextStyle(
                        color: Color(0xFF3498DB), // Couleur bleue distinctive
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const Divider(color: Colors.white24, height: 1),

                  // عناصر القائمة
                  Expanded(
                    child: ListView.builder(
                      itemCount: _menuItems.length,
                      itemBuilder: (context, index) {
                        final item = _menuItems[index];
                        final isSelected = _selectedIndex == index;

                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF3498DB).withOpacity(0.9) : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: isSelected ? Border.all(color: Colors.white, width: 1) : null,
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _selectedIndex = index;
                                });
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 20.0),
                                child: Row(
                                  children: [
                                    Icon(
                                      item.icon,
                                      color: isSelected ? Colors.white : Colors.white70,
                                      size: 26,
                                    ),
                                    const SizedBox(width: 15),
                                    Text(
                                      item.title,
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : Colors.white70,
                                        fontSize: 13.0,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // 2. منطقة المحتوى الرئيسية
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // شريط العنوان العلوي (AppBar)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(bottom: BorderSide(color: Colors.black12, width: 1)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _menuItems[_selectedIndex].title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C3E50),
                          ),
                        ),
                        // زر إجراء سريع أو إشعارات
                        IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.notifications_active_rounded, color: Color(0xFF3498DB), size: 30)),
                      ],
                    ),
                  ),

                  // المحتوى النشط للتبويب المختار
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(25.0),
                      color: Colors.grey[50], // خلفية المحتوى خفيفة
                      child: Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: _menuItems[_selectedIndex].screen,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}