// screens/transport_screen.dart

import 'package:flutter/material.dart';
// 💡 Assurez-vous que ce chemin est correct. Nous supposons qu'il se trouve dans le dossier modals.
// Le fichier NewTransportRequestScreen doit exister à ce chemin pour que la navigation fonctionne.
import 'package:smartstock/modals/new_transport_request_screen.dart';

// --- Modèle de données de l'expédition/transport ---
class TransportItem {
  final String id;
  final String clientName;
  final String destination;
  final String status;
  final String date;
  final Color statusColor;

  TransportItem({
    required this.id,
    required this.clientName,
    required this.destination,
    required this.status,
    required this.date,
    required this.statusColor,
  });
}

class TransportScreen extends StatefulWidget {
  const TransportScreen({super.key});

  @override
  State<TransportScreen> createState() => _TransportScreenState();
}

class _TransportScreenState extends State<TransportScreen> {
  // Données factices pour les expéditions
  final List<TransportItem> _shipments = [
    TransportItem(id: 'TR001', clientName: 'SARL Essalem', destination: 'Alger', status: 'En Cours', date: '2025-10-25', statusColor: Colors.blue.shade600),
    TransportItem(id: 'TR002', clientName: 'Magasin El Anouar', destination: 'Oran', status: 'Livrée', date: '2025-10-24', statusColor: Colors.green.shade600),
    TransportItem(id: 'TR003', clientName: 'Établissement Zaytoun', destination: 'Constantine', status: 'En Préparation', date: '2025-10-26', statusColor: Colors.amber.shade700),
    TransportItem(id: 'TR004', clientName: 'Particulier (Ahmed)', destination: 'Tlemcen', status: 'Annulée', date: '2025-10-23', statusColor: Colors.red.shade600),
    TransportItem(id: 'TR005', clientName: 'Société Bâtiment', destination: 'Annaba', status: 'En Cours', date: '2025-10-27', statusColor: Colors.blue.shade600),
    TransportItem(id: 'TR006', clientName: 'Boutique El Amal', destination: 'Skikda', status: 'En Préparation', date: '2025-10-27', statusColor: Colors.amber.shade700),
  ];

  // État pour afficher le champ de recherche
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  // Liste des expéditions à afficher en fonction du filtre
  List<TransportItem> _displayedShipments = [];

  @override
  void initState() {
    super.initState();
    _displayedShipments = _shipments; // Afficher tout au début
    // Écouter les changements du champ de recherche pour mettre à jour la liste automatiquement
    _searchController.addListener(_filterShipments);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterShipments);
    _searchController.dispose();
    super.dispose();
  }

  // Fonction de filtrage des expéditions en fonction du champ de recherche
  void _filterShipments() {
    // Convertir le texte de recherche en minuscules pour une recherche insensible à la casse
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _displayedShipments = _shipments;
      } else {
        // Filtrer les expéditions qui contiennent le texte de recherche dans l'un des champs suivants
        _displayedShipments = _shipments.where((item) {
          return item.id.toLowerCase().contains(query) ||
              item.clientName.toLowerCase().contains(query) ||
              item.destination.toLowerCase().contains(query) ||
              item.status.toLowerCase().contains(query);
        }).toList();
      }
    });
  }


  // Fonction de retour à l'écran principal (supposons DashboardScreen)
  void _goBackToDashboard(BuildContext context) {
    // Peut être remplacé par Navigator.pop() uniquement si cet écran a été ouvert avec push
    Navigator.of(context).pop();
  }

  // --- 🔗 Section de Suivi en Temps Réel et Actions Immédiates (Contact et Résolution de Problèmes) ---
  Widget _buildRealTimeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "📍 Suivi en Temps Réel et Actions Immédiates",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A202C)),
        ),
        const SizedBox(height: 15),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Carte de la Carte (Live Map) - Contact Immédiat
            Expanded(
              flex: 2,
              child: Container(
                height: 350,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
                  border: Border.all(color: Colors.blue.shade100, width: 2),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.map_outlined, size: 60, color: Colors.grey.shade400),
                      const SizedBox(height: 10),
                      const Text("Carte de suivi en temps réel des véhicules actifs", style: TextStyle(color: Colors.grey, fontSize: 16)),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () {
                          // Fonction de mise à jour des données de suivi en temps réel
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Chargement des données de suivi en temps réel...")),
                          );
                        },
                        icon: const Icon(Icons.refresh, color: Colors.white),
                        label: const Text("Mettre à Jour le Statut de la Flotte", style: TextStyle(color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 20),
            // Carte des Actions Rapides (Résolution de Problèmes et Contact)
            Expanded(
              flex: 1,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Outils de Communication Rapide", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const Divider(height: 25),
                    _buildQuickActionButton("Appel d'Urgence au Chauffeur", Icons.phone_in_talk_outlined, Colors.red, context),
                    const SizedBox(height: 15),
                    _buildQuickActionButton("Ouvrir Conversation avec Client", Icons.message_outlined, Colors.blue, context),
                    const SizedBox(height: 15),
                    _buildQuickActionButton("Gestion des Litiges", Icons.report_problem_outlined, Colors.orange, context),
                    const SizedBox(height: 15),
                    _buildQuickActionButton("Mettre à Jour le Statut", Icons.update_outlined, Colors.purple, context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Le Widget Assistant pour le bouton d'action rapide
  Widget _buildQuickActionButton(String title, IconData icon, Color color, BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        // Exécuter l'action requise (appel, ouvrir conversation, etc.)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Activation de la fonction : $title")),
        );
      },
      icon: Icon(icon, color: Colors.white),
      label: Text(title, style: const TextStyle(color: Colors.white, fontSize: 13)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        minimumSize: const Size(double.infinity, 45), // Pour que le bouton remplisse la largeur
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  // --- 📊 Construction de la Ligne de Statistiques de Transport Optimisée (Amélioration et Coût) ---
  Widget _buildStatsRow() {
    return Row(
      children: [
        // 1. Optimisation des Coûts (Moindre Coût)
        _buildStatCard("Coûts Totaux", "1.2M DZD", Icons.paid_outlined, Colors.orange.shade400, "Coût de Transport Estimé"),
        const SizedBox(width: 20),
        // 2. Optimisation du Temps (Optimisation du Temps)
        _buildStatCard("Temps de Livraison Moyen", "14 Heures", Icons.timer_outlined, Colors.teal.shade400, "Notre Objectif : 12 Heures"),
        const SizedBox(width: 20),
        // 3. Expéditions Complétées (Transport Assuré)
        _buildStatCard("Expéditions Complétées", "98%", Icons.check_circle_outline, Colors.green.shade400, "avec succès ce mois-ci"),
        const SizedBox(width: 20),
        // 4. Problèmes/Contact Immédiat (Résolution des problèmes)
        _buildStatCard("Tâches en Cours de Résolution", "2", Icons.report_problem_outlined, Colors.red.shade400, "Litiges Ouverts"),
      ],
    );
  }

  // Fonction de construction d'une carte de statistique individuelle
  Widget _buildStatCard(String title, String value, IconData icon, Color color, String subtitle) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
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
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                Text(
                  title,
                  style: const TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              value,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A202C)),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: color),
            ),
          ],
        ),
      ),
    );
  }

  // --- 🏗️ Fonction de Construction (Build) Principale ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Arrière-plan clair
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            // Le champ de recherche apparaît ou disparaît en fonction de l'état _isSearching
            if (_isSearching)
              Padding(
                padding: const EdgeInsets.only(top: 15.0, bottom: 15.0),
                child: TextField(
                  controller: _searchController,
                  textAlign: TextAlign.right, // Alignement du texte à droite (RTL)
                  decoration: InputDecoration(
                    hintText: "Rechercher par numéro de commande, client ou destination...",
                    hintStyle: const TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    // Bouton d'effacement du champ de recherche
                    prefixIcon: IconButton(
                      icon: const Icon(Icons.clear, color: Colors.red),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _isSearching = false;
                          _displayedShipments = _shipments; // Réafficher toutes les expéditions
                        });
                      },
                    ),
                    suffixIcon: const Icon(Icons.search, color: Colors.blue),
                  ),
                ),
              ),
            const SizedBox(height: 20),

            // 1. Section des Métriques et Amélioration
            _buildStatsRow(),

            const SizedBox(height: 30),

            // 2. Section de Suivi et Contact Immédiat
            _buildRealTimeSection(),

            const SizedBox(height: 30),

            // 3. Tableau de Gestion des Expéditions
            _buildShipmentList(),
          ],
        ),
      ),
    );
  }

  // --- ⚙️ Reste des Composants ---

  // Construction de l'en-tête de la page (Titre et Boutons)
  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            // 1. Bouton de retour aux modules principaux
            IconButton(
              icon: const Icon(Icons.arrow_back_rounded, size: 28, color: Color(0xFF1A202C)),
              onPressed: () => _goBackToDashboard(context),
              tooltip: "Retour aux modules principaux",
            ),
            const SizedBox(width: 15),
            const Text(
              "Gestion du Transport et de la Logistique",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A202C),
              ),
            ),
          ],
        ),
        Row(
          children: [
            // 2. Bouton de Recherche
            IconButton(
              icon: Icon(_isSearching ? Icons.close : Icons.search, size: 28, color: const Color(0xFF1A202C)),
              onPressed: () {
                setState(() {
                  _isSearching = !_isSearching;
                  if (!_isSearching) {
                    _searchController.clear();
                  }
                });
              },
              tooltip: "Rechercher des expéditions",
            ),
            const SizedBox(width: 15),
            // 3. Bouton d'Ajout de Demande de Transport
            ElevatedButton.icon(
              onPressed: () {
                // 🚀 Ouvrir le nouvel écran de saisie comme Modale ou Page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NewTransportRequestScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add_location_alt_outlined, color: Colors.white),
              label: const Text(
                "Ajouter une Demande de Transport",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50), // Couleur verte principale
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 5,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Construction de la liste des expéditions
  Widget _buildShipmentList() {
    final List<TransportItem> displayedShipments = _displayedShipments;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text(
              displayedShipments.isNotEmpty ? "Liste des Demandes de Transport Récentes (${displayedShipments.length})" : "Aucun résultat correspondant",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A202C)),
            ),
          ),
          const Divider(height: 1, color: Colors.grey),
          if (displayedShipments.isNotEmpty)
            _buildTableHeader(),
          // Utiliser ListView.builder pour afficher les lignes
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(), // Empêcher le défilement à l'intérieur du tableau
            itemCount: displayedShipments.length,
            itemBuilder: (context, index) {
              return _buildShipmentRow(displayedShipments[index]);
            },
          ),
          // Message en cas d'absence de résultats de recherche
          if (displayedShipments.isEmpty && _searchController.text.isNotEmpty)
            const Padding(
              padding: EdgeInsets.all(20.0),
              child: Center(
                child: Text("Veuillez modifier le terme de recherche.", style: TextStyle(color: Colors.black54)),
              ),
            ),
        ],
      ),
    );
  }

  // Construction de l'en-tête du tableau des expéditions
  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(0),
          bottomRight: Radius.circular(0),
        ),
      ),
      child: const Row(
        children: [
          Expanded(flex: 1, child: Text("N° de Demande", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87))),
          Expanded(flex: 2, child: Text("Client", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87))),
          Expanded(flex: 2, child: Text("Destination", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87))),
          Expanded(flex: 1, child: Text("Date", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87))),
          Expanded(flex: 1, child: Text("Statut", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87), textAlign: TextAlign.center)),
          Expanded(flex: 1, child: Text("Actions", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87), textAlign: TextAlign.center)),
        ],
      ),
    );
  }

  // Construction d'une seule ligne de données d'expédition
  Widget _buildShipmentRow(TransportItem item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200, width: 1)),
      ),
      child: Row(
        children: [
          Expanded(flex: 1, child: Text(item.id, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black))),
          Expanded(flex: 2, child: Text(item.clientName, style: const TextStyle(color: Colors.black87))),
          Expanded(flex: 2, child: Text(item.destination, style: const TextStyle(color: Colors.black87))),
          Expanded(flex: 1, child: Text(item.date, style: const TextStyle(color: Colors.black54))),
          Expanded(
            flex: 1,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: item.statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  item.status,
                  style: TextStyle(color: item.statusColor, fontSize: 12, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: Icon(Icons.edit_outlined, color: Colors.grey.shade600, size: 20),
                  onPressed: () {
                    // Action de Modification
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Modification de la demande ${item.id}")),
                    );
                  },
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: Colors.red.shade400, size: 20),
                  onPressed: () {
                    // Action de Suppression
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Suppression de la demande ${item.id}")),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}