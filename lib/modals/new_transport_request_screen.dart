// screens/new_transport_request_screen.dart

import 'package:flutter/material.dart';

class NewTransportRequestScreen extends StatefulWidget {
  const NewTransportRequestScreen({super.key});

  @override
  State<NewTransportRequestScreen> createState() => _NewTransportRequestScreenState();
}

class _NewTransportRequestScreenState extends State<NewTransportRequestScreen> {
  // 📝 Phase 1: Données de la marchandise et du client
  final TextEditingController _clientController = TextEditingController();
  final TextEditingController _itemDescriptionController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _pickupLocationController = TextEditingController();
  final TextEditingController _deliveryLocationController = TextEditingController();

  // 📝 Phase 2: Données de responsabilité (Conducteur et Véhicule)
  String? _selectedDriver;
  String? _selectedVehicle;

  // 📝 Phase 3: Données de planification et de suivi
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  final TextEditingController _trackingNotesController = TextEditingController();

  // Données factices pour la sélection (🇫🇷 noms traduits)
  final List<String> _drivers = ['Jean Dubois', 'Youssef Karim', 'Farès Ali', 'Amine'];
  final List<String> _vehicles = ['Camion A450 (capacité 20T)', 'Camion B120 (capacité 10T)', 'Camion C300 (réfrigéré)'];

  // Pour gérer l'état de soumission
  bool _isSubmitting = false;

  @override
  void dispose() {
    _clientController.dispose();
    _itemDescriptionController.dispose();
    _quantityController.dispose();
    _weightController.dispose();
    _pickupLocationController.dispose();
    _deliveryLocationController.dispose();
    _trackingNotesController.dispose();
    super.dispose();
  }

  // Fonction de sélection de la date
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: _selectedDate ?? DateTime.now(),
        firstDate: DateTime.now(),
        lastDate: DateTime(2030));
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // Fonction de sélection de l'heure
  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  // Fonction de soumission de la demande (où les données sont enregistrées dans Firebase/BD)
  void _submitRequest() {
    if (_clientController.text.isEmpty || _selectedDriver == null || _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Veuillez remplir les champs obligatoires (Client, Conducteur et Date).", textAlign: TextAlign.left)),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    // Simulation de l'envoi des données
    Future.delayed(const Duration(seconds: 2), () {
      setState(() => _isSubmitting = false);

      // Afficher un message de succès
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Demande de transport créée et envoyée au chauffeur avec succès.", textAlign: TextAlign.left),
          backgroundColor: Color(0xFF4CAF50),
        ),
      );

      // Retour à l'écran précédent
      Navigator.of(context).pop();
    });
  }

  // --- Construction du titre de section ---
  Widget _buildSectionTitle(String title, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(top: 25.0, bottom: 10.0),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF1A202C), size: 24),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A202C)),
          ),
        ],
      ),
    );
  }

  // Construction d'un champ de saisie réutilisable
  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isNumeric = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: TextField(
        controller: controller,
        keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
        textAlign: TextAlign.left, // Alignement à gauche pour le français
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.black54),
          prefixIcon: Icon(icon, color: const Color(0xFF4CAF50)),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        // 🇫🇷 Titre de l'écran
        title: const Text("Créer une nouvelle demande de transport", style: TextStyle(color: Color(0xFF1A202C), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Color(0xFF1A202C)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ------------------------------------------------
            // Phase 1: Données de la marchandise et du client (Quantités)
            // ------------------------------------------------
            _buildSectionTitle("📦 Détails de l'expédition et du client", icon: Icons.inventory_2_outlined),

            // Client
            _buildTextField(_clientController, "Nom du Client/Entité responsable de l'expédition", Icons.person_outline),

            // Description
            _buildTextField(_itemDescriptionController, "Description des marchandises transportées", Icons.description_outlined),

            Row(
              children: [
                // Quantité
                Expanded(child: _buildTextField(_quantityController, "Quantité (unités)", Icons.format_list_numbered, isNumeric: true)),
                const SizedBox(width: 15),
                // Poids
                Expanded(child: _buildTextField(_weightController, "Poids (kg)", Icons.scale_outlined, isNumeric: true)),
              ],
            ),

            // Points de ramassage et de livraison (Suivi important)
            Row(
              children: [
                Expanded(child: _buildTextField(_pickupLocationController, "Point de Ramassage (Départ)", Icons.place_outlined)),
                const SizedBox(width: 15),
                Expanded(child: _buildTextField(_deliveryLocationController, "Point de Livraison (Destination)", Icons.location_on_outlined)),
              ],
            ),


            // ------------------------------------------------
            // Phase 2: Données de responsabilité et allocation des ressources (Chauffeur et Camion)
            // ------------------------------------------------
            _buildSectionTitle("👨‍✈️ Allocation de la Responsabilité et du Véhicule", icon: Icons.assignment_ind_outlined),

            // Qui est responsable ? (Chauffeur)
            _buildDropdownField(
              "Conducteur responsable du transport",
              Icons.directions_car_filled_outlined,
              _drivers,
              _selectedDriver,
                  (String? newValue) {
                setState(() => _selectedDriver = newValue);
              },
            ),

            // Quel camion est assigné ?
            _buildDropdownField(
              "Camion assigné",
              Icons.local_shipping_outlined,
              _vehicles,
              _selectedVehicle,
                  (String? newValue) {
                setState(() => _selectedVehicle = newValue);
              },
            ),


            // ------------------------------------------------
            // Phase 3: Planification et Suivi (Heure et Date)
            // ------------------------------------------------
            _buildSectionTitle("📅 Planification et Points de Suivi", icon: Icons.timeline_outlined),

            // Heure et Date
            Row(
              children: [
                // Sélection de la Date
                Expanded(child: _buildDateButton(context)),
                const SizedBox(width: 15),
                // Sélection de l'Heure
                Expanded(child: _buildTimeButton(context)),
              ],
            ),

            // Notes de suivi importantes
            _buildTextField(_trackingNotesController, "Notes de suivi supplémentaires (ex: points de contrôle)", Icons.notes_outlined),

            const SizedBox(height: 40),

            // Bouton de soumission final
            Center(
              child: _isSubmitting
                  ? const CircularProgressIndicator(color: Color(0xFF4CAF50))
                  : ElevatedButton.icon(
                onPressed: _submitRequest,
                icon: const Icon(Icons.send, color: Colors.white),
                // 🇫🇷 Texte du bouton
                label: const Text("Soumettre la Demande de Transport et Commencer le Suivi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 50),
                  elevation: 5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Construction du champ de liste déroulante
  Widget _buildDropdownField(
      String label,
      IconData icon,
      List<String> items,
      String? currentValue,
      ValueChanged<String?> onChanged,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: DropdownButtonFormField<String>(
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(color: Colors.black54),
            prefixIcon: Icon(icon, color: const Color(0xFF4CAF50)),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 0),
          ),
          value: currentValue,
          // 🇫🇷 Hint pour la liste déroulante
          hint: Text(label, textAlign: TextAlign.left),
          isExpanded: true,
          items: items.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              // 🇫🇷 Alignement à gauche
              child: Text(value, textAlign: TextAlign.left),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // Construction du bouton de sélection de la date
  Widget _buildDateButton(BuildContext context) {
    return InkWell(
      onTap: () => _selectDate(context),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Icon(Icons.calendar_today_outlined, color: Color(0xFF4CAF50)),
            const SizedBox(width: 10),
            Text(
              // 🇫🇷 Texte par défaut
              _selectedDate == null
                  ? "Date de transport requise"
                  : "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}", // Format de date FR
              style: TextStyle(color: _selectedDate == null ? Colors.black54 : Colors.black87, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  // Construction du bouton de sélection de l'heure
  Widget _buildTimeButton(BuildContext context) {
    return InkWell(
      onTap: () => _selectTime(context),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Icon(Icons.access_time_outlined, color: Color(0xFF4CAF50)),
            const SizedBox(width: 10),
            Text(
              // 🇫🇷 Texte par défaut
              _selectedTime == null
                  ? "Heure de transport requise"
                  : _selectedTime!.format(context),
              style: TextStyle(color: _selectedTime == null ? Colors.black54 : Colors.black87, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}