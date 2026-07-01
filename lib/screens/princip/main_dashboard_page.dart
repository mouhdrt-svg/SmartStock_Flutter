import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// 🛑 Importation de toutes les pages
import 'package:drm_ai/screens/stock/stock_main_page.dart';
import '../interface/transport_screen.dart';
import '../interface/ventes_screen.dart';
import '../interface/achats_screen.dart';
import '../interface/rapports_screen.dart';
import '../interface/litiges_screen.dart';
import '../interface/parametres_screen.dart';
import '../interface/factures_screen.dart';
import '../interface/crm_dashboard_screen.dart';
import '../interface/rh_screen.dart';
import '../interface/maintenance_screen.dart';
import '../interface/sav_screen.dart';
import '../interface/gestion_des_risques_screen.dart';
import '../interface/finance_et_comptabilite_screen.dart';
import '../interface/QualityDashboardScreen.dart';
import '../interface/StrategicReportingScreen.dart';
import '../interface/detail/profile.dart';
import '../interface/production_screen.dart';

// ─── Design Tokens ────────────────────────────────────────────────────────────
class _C {
  static const bg       = Color(0xFF0D1627);
  static const surface  = Color(0xFF152035);
  static const surface2 = Color(0xFF1A2740);
  static const border   = Color(0x12FFFFFF);
  static const text     = Color(0xFFE8EDF5);
  static const muted    = Color(0xFF6B7FA3);
}

// ─── Breakpoints & Helpers ───────────────────────────────────────────────────
class _Screen {
  static bool isMobile(BuildContext ctx) => MediaQuery.of(ctx).size.width < 700;
  static bool isTablet(BuildContext ctx) => MediaQuery.of(ctx).size.width >= 700 && MediaQuery.of(ctx).size.width < 1100;

  static int moduleColumns(BuildContext ctx) {
    double w = MediaQuery.of(ctx).size.width;
    if (w < 400) return 2;
    if (w < 700) return 3;
    if (w < 1000) return 4;
    return 6;
  }

  static int statColumns(BuildContext ctx) {
    double w = MediaQuery.of(ctx).size.width;
    if (w < 550) return 1;
    if (w < 950) return 2;
    return 4;
  }
}

class MainDashboardPage extends StatefulWidget {
  const MainDashboardPage({super.key});
  @override
  State<MainDashboardPage> createState() => _MainDashboardPageState();
}

class _MainDashboardPageState extends State<MainDashboardPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode             _searchFocusNode  = FocusNode();
  List<Map<String, dynamic>>  _searchResults    = [];
  final GlobalKey             _searchKey        = GlobalKey();
  OverlayEntry?               _searchOverlay;

  final List<Map<String, dynamic>> allModules = [
    { "title": "Stock",                    "icon": Icons.inventory_2_rounded,           "color": const Color(0xFF2DD4BF), "page": const StockMainPage(),              "keywords": ["stock","inventaire"] },
    { "title": "Production",               "icon": Icons.factory_rounded,               "color": const Color(0xFFFBBF24), "page": const ProductionScreen(),            "keywords": ["production","fabrication"] },
    { "title": "Ventes",                   "icon": Icons.point_of_sale_rounded,         "color": const Color(0xFF60A5FA), "page": const VentesScreen(),                "keywords": ["ventes","commande"] },
    { "title": "Achats",                   "icon": Icons.shopping_basket_rounded,       "color": const Color(0xFF4ADE80), "page": const AchatsScreen(),                "keywords": ["achats","fournisseur"] },
    { "title": "Transport",                "icon": Icons.local_shipping_rounded,        "color": const Color(0xFF22D3EE), "page": const TransportScreen(),             "keywords": ["transport","livraison"] },
    { "title": "Rapports",                 "icon": Icons.bar_chart_rounded,             "color": const Color(0xFFC084FC), "page": const RapportsScreen(),              "keywords": ["rapports","analyse"] },
    { "title": "RH",                       "icon": Icons.groups_rounded,                "color": const Color(0xFF818CF8), "page": const RhScreen(),                    "keywords": ["rh","employé"] },
    { "title": "CRM",                      "icon": Icons.support_agent_rounded,         "color": const Color(0xFFF87171), "page": const CrmDashboardScreen(),          "keywords": ["crm","client"] },
    { "title": "Maintenance",              "icon": Icons.build_rounded,                 "color": const Color(0xFFFB923C), "page": const MaintenanceScreen(),           "keywords": ["maintenance"] },
    { "title": "SAV",                      "icon": Icons.miscellaneous_services_rounded,"color": const Color(0xFF94A3B8), "page": const SAVScreen(),                   "keywords": ["sav","garantie"] },
    { "title": "Factures",                 "icon": Icons.receipt_long_rounded,          "color": const Color(0xFFA78BFA), "page": const FacturesScreen(),              "keywords": ["factures"] },
    { "title": "Litiges",                  "icon": Icons.gavel_rounded,                 "color": const Color(0xFFA78BFA), "page": const LitigesScreen(),               "keywords": ["litiges"] },
    { "title": "Paramètres",               "icon": Icons.settings,                      "color": const Color(0xFF9CA3AF), "page": const ParametersScreen(),            "keywords": ["paramètres"] },
    { "title": "Gestion des Risques",      "icon": Icons.security_rounded,              "color": const Color(0xFFFB7185), "page": const GestionDesRisquesScreen(),     "keywords": ["risques"] },
    { "title": "Finance",                  "icon": Icons.account_balance_rounded,       "color": const Color(0xFF86EFAC), "page": const FinanceEtComptabiliteScreen(), "keywords": ["finance"] },
    { "title": "Qualité",                  "icon": Icons.verified_user_rounded,         "color": const Color(0xFFF9A8D4), "page": const QualityDashboardScreen(),      "keywords": ["qualité"] },
    { "title": "Reporting",                "icon": Icons.data_usage_rounded,            "color": const Color(0xFFA5B4FC), "page": const StrategicReportingScreen(),    "keywords": ["reporting"] },
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _hideSearchOverlay();
    super.dispose();
  }

  void _onSearchChanged() {
    final q = _searchController.text.toLowerCase().trim();
    if (q.isEmpty) { setState(() => _searchResults = []); _hideSearchOverlay(); return; }
    final results = allModules.where((m) =>
    m['title'].toString().toLowerCase().contains(q) ||
        (m['keywords'] as List<String>).any((k) => k.toLowerCase().contains(q))
    ).toList();
    setState(() => _searchResults = results);
    if (results.isNotEmpty) _showSearchOverlay(); else _hideSearchOverlay();
  }

  void _showSearchOverlay() {
    _hideSearchOverlay();
    final rb = _searchKey.currentContext?.findRenderObject() as RenderBox?;
    if (rb == null) return;
    final offset = rb.localToGlobal(Offset.zero);
    _searchOverlay = OverlayEntry(
      builder: (_) => Positioned(
        top: offset.dy + rb.size.height + 8,
        left: offset.dx,
        width: rb.size.width,
        child: Material(
          color: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(maxHeight: 250),
            decoration: BoxDecoration(
              color: _C.surface2,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _C.border),
              boxShadow: [BoxShadow(color: Colors.black45, blurRadius: 15)],
            ),
            child: ListView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: _searchResults.length,
              itemBuilder: (_, i) {
                final m = _searchResults[i];
                return ListTile(
                  leading: Icon(m['icon'], color: m['color'], size: 20),
                  title: Text(m['title'], style: const TextStyle(color: _C.text, fontSize: 13)),
                  onTap: () { _hideSearchOverlay(); _navigateTo(m['page']); },
                );
              },
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_searchOverlay!);
  }

  void _hideSearchOverlay() { _searchOverlay?.remove(); _searchOverlay = null; }
  void _navigateTo(Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 1200), // تحديد عرض أقصى للكمبيوتر
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 20),
                        _buildStatCards(context),
                        const SizedBox(height: 24),
                        _buildErpBanner(context),
                        const SizedBox(height: 24),
                        _buildChartsSection(context),
                        const SizedBox(height: 32),
                        const Text('Tous les Modules',
                            style: TextStyle(color: _C.text, fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        _buildModulesGrid(context),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(color: _C.surface, border: Border(bottom: BorderSide(color: _C.border))),
      child: Row(
        children: [
          const Expanded(
            child: Text('Dashboard',
                style: TextStyle(color: _C.text, fontSize: 18, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis),
          ),
          if (!_Screen.isMobile(context)) ...[
            _buildSearchField(),
            const SizedBox(width: 15),
          ],
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_outlined, color: _C.text)),
          _buildAvatarMenu(context),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return SizedBox(
      key: _searchKey,
      width: 250,
      height: 40,
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        style: const TextStyle(color: _C.text, fontSize: 13),
        decoration: InputDecoration(
          hintText: 'Rechercher...',
          hintStyle: const TextStyle(color: _C.muted),
          prefixIcon: const Icon(Icons.search, color: _C.muted, size: 18),
          filled: true,
          fillColor: _C.bg,
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final name = FirebaseAuth.instance.currentUser?.displayName ?? 'Admin';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bienvenue, $name! 👋', style: const TextStyle(color: _C.text, fontSize: 22, fontWeight: FontWeight.bold)),
        const Text('Voici un aperçu de votre activité aujourd\'hui.', style: TextStyle(color: _C.muted, fontSize: 13)),
      ],
    );
  }

  Widget _buildStatCards(BuildContext context) {
    int cols = _Screen.statColumns(context);
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: cols,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: _Screen.isMobile(context) ? 2.5 : 1.8,
      children: [
        _statCard('Produits', '1,234', Icons.inventory_2, const Color(0xFF60A5FA)),
        _statCard('Alertes', '45', Icons.warning_amber, const Color(0xFFFB923C)),
        _statCard('Ventes', '\$45k', Icons.attach_money, const Color(0xFF4ADE80)),
        _statCard('Rotation', '87%', Icons.trending_up, const Color(0xFFC084FC)),
      ],
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: _C.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: _C.border)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(value, style: const TextStyle(color: _C.text, fontSize: 16, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                Text(title, style: const TextStyle(color: _C.muted, fontSize: 11), overflow: TextOverflow.ellipsis),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildErpBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1E4D8C), Color(0xFF3A86FF)]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text('ERP SYSTEM', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 5)),
          Text('Enterprise Resource Planning', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildChartsSection(BuildContext context) {
    if (_Screen.isMobile(context)) {
      return Column(children: [_buildChartCard(), const SizedBox(height: 16), _buildProductsCard()]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 2, child: _buildChartCard()),
        const SizedBox(width: 16),
        Expanded(child: _buildProductsCard()),
      ],
    );
  }

  Widget _buildChartCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      height: 260,
      decoration: BoxDecoration(color: _C.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: _C.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Statistiques Mensuelles', style: TextStyle(color: _C.text, fontWeight: FontWeight.bold)),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _bar(120, "Stock", const Color(0xFF67E8F9)),
              _bar(80, "Ventes", const Color(0xFF4ADE80)),
              _bar(150, "Achats", const Color(0xFFFBBF24)),
              _bar(60, "Retours", const Color(0xFFF87171)),
            ],
          )
        ],
      ),
    );
  }

  Widget _bar(double h, String label, Color c) {
    return Column(
      children: [
        Container(width: 30, height: h, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(4))),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: _C.muted, fontSize: 10)),
      ],
    );
  }

  Widget _buildProductsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      height: 260,
      decoration: BoxDecoration(color: _C.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: _C.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Alertes Stock', style: TextStyle(color: _C.text, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              children: [
                _prodItem('Produit Alpha', 'Rupture', Colors.redAccent),
                _prodItem('Produit Beta', 'Faible', Colors.orangeAccent),
                _prodItem('Produit Gamma', 'Limité', Colors.orangeAccent),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _prodItem(String n, String s, Color c) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(n, style: const TextStyle(color: _C.text, fontSize: 13)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
            child: Text(s, style: TextStyle(color: c, fontSize: 10, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Widget _buildModulesGrid(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _Screen.moduleColumns(context),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.1,
      ),
      itemCount: allModules.length,
      itemBuilder: (_, i) {
        final m = allModules[i];
        return InkWell(
          onTap: () => _navigateTo(m['page']),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: _C.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: (m['color'] as Color).withOpacity(0.2)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(m['icon'], color: m['color'], size: 28),
                const SizedBox(height: 8),
                Text(m['title'],
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: _C.text, fontSize: 12, fontWeight: FontWeight.w500),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatarMenu(BuildContext context) {
    return PopupMenuButton(
      color: _C.surface2,
      offset: const Offset(0, 50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      icon: const CircleAvatar(radius: 16, backgroundColor: Colors.blueAccent, child: Icon(Icons.person, size: 18, color: Colors.white)),
      itemBuilder: (_) => [
        PopupMenuItem(child: const Text('Profil', style: TextStyle(color: _C.text)), onTap: () => _navigateTo(const ProfileScreen())),
        PopupMenuItem(child: const Text('Déconnexion', style: TextStyle(color: Colors.redAccent)), onTap: () => FirebaseAuth.instance.signOut()),
      ],
    );
  }
}