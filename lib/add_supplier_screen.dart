import 'package:flutter/material.dart';

class AddSupplierScreen extends StatefulWidget {
  const AddSupplierScreen({super.key});

  @override
  State<AddSupplierScreen> createState() => _AddSupplierScreenState();
}

class _AddSupplierScreenState extends State<AddSupplierScreen> {
  final _formKey = GlobalKey<FormState>(); // Clé pour la validation du formulaire

  // Contrôleurs pour les champs de texte
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _contactNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _taxIdController = TextEditingController();
  final TextEditingController _activityCodeController = TextEditingController();
  final TextEditingController _initialBalanceController = TextEditingController(text: '0.00'); // Valeur par défaut
  final TextEditingController _ribController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  // Valeurs sélectionnées pour les listes déroulantes
  String? _supplierType;
  String? _currency = 'DZD'; // Valeur par défaut
  String? _defaultPaymentMethod;
  String? _paymentTerms;
  bool _isActive = true; // Commutateur

  // Liste des options
  final List<String> _supplierTypes = ['Particulier', 'Société']; // الترجمة
  final List<String> _currencies = ['DZD', 'EUR', 'USD'];
  final List<String> _paymentMethods = ['Virement bancaire', 'Espèces', 'Chèque']; // الترجمة
  final List<String> _paymentTermsOptions = ['Paiement à la livraison', 'Paiement à 30 jours', 'Paiement à 60 jours']; // الترجمة

  @override
  void dispose() {
    _nameController.dispose();
    _contactNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _taxIdController.dispose();
    _activityCodeController.dispose();
    _initialBalanceController.dispose();
    _ribController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveSupplier() {
    if (_formKey.currentState!.validate()) {
      // Si le formulaire est valide, les données peuvent être enregistrées
      final supplierData = {
        'name': _nameController.text,
        'type': _supplierType,
        'contactName': _contactNameController.text,
        'phone': _phoneController.text,
        'email': _emailController.text,
        'address': _addressController.text,
        'taxId': _taxIdController.text,
        'activityCode': _activityCodeController.text,
        'initialBalance': double.parse(_initialBalanceController.text),
        'currency': _currency,
        'defaultPaymentMethod': _defaultPaymentMethod,
        'paymentTerms': _paymentTerms,
        'rib': _ribController.text,
        'isActive': _isActive,
        'notes': _notesController.text,
      };
      print('Données du fournisseur: $supplierData'); // الترجمة
      // TODO: Ici, vous pouvez envoyer les données à Firebase ou à votre API
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fournisseur enregistré avec succès!')), // الترجمة
      );
      Navigator.pop(context); // Retour à l'écran précédent
    }
  }

  @override
  Widget build(BuildContext context) {
    // Couleur de fond moderne pour les systèmes ERP
    final Color erpBackgroundColor = Colors.grey.shade100; // Blanc tirant sur le gris très clair
    final Color primaryColor = const Color(0xFF4CAF50); // Votre couleur verte distinctive

    return Directionality(
      textDirection: TextDirection.ltr, // لغة فرنسية من اليسار لليمين (LTR)
      child: Scaffold(
        backgroundColor: erpBackgroundColor,
        appBar: AppBar(
          title: const Text('Ajouter un nouveau fournisseur', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), // الترجمة
          centerTitle: true,
          backgroundColor: primaryColor,
          iconTheme: const IconThemeData(color: Colors.white), // Couleur de l'icône de retour
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Informations d'identification de base
                _buildSectionCard(
                  title: 'Informations d\'identification de base', // الترجمة
                  icon: Icons.info_outline,
                  children: [
                    _buildTextField(_nameController, 'Nom du fournisseur', Icons.business_outlined, isRequired: true), // الترجمة
                    _buildDropdownField(
                      value: _supplierType,
                      items: _supplierTypes,
                      hint: 'Type de fournisseur', // الترجمة
                      icon: Icons.category_outlined,
                      onChanged: (value) => setState(() => _supplierType = value),
                      validator: (value) => value == null ? 'Veuillez sélectionner le type de fournisseur' : null, // الترجمة
                    ),
                    _buildTextField(_taxIdController, 'ID Fiscal / Commercial', Icons.article_outlined), // الترجمة
                    _buildTextField(_activityCodeController, 'Code d\'activité', Icons.code), // الترجمة
                  ],
                ),
                const SizedBox(height: 20),

                // 2. Informations de contact
                _buildSectionCard(
                  title: 'Informations de contact', // الترجمة
                  icon: Icons.contact_mail_outlined,
                  children: [
                    _buildTextField(_contactNameController, 'Nom du contact responsable', Icons.person_outline, isRequired: true), // الترجمة
                    _buildTextField(_phoneController, 'Numéro de téléphone principal', Icons.phone_outlined, isRequired: true, keyboardType: TextInputType.phone, // الترجمة
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Veuillez entrer le numéro de téléphone'; // الترجمة
                        if (!RegExp(r'^\+?[0-9]{8,15}$').hasMatch(value)) return 'Veuillez entrer un numéro de téléphone valide'; // الترجمة
                        return null;
                      },
                    ),
                    _buildTextField(_emailController, 'Adresse e-mail', Icons.email_outlined, isRequired: true, keyboardType: TextInputType.emailAddress, // الترجمة
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Veuillez entrer l\'adresse e-mail'; // الترجمة
                        if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) return 'Veuillez entrer une adresse e-mail valide'; // الترجمة
                        return null;
                      },
                    ),
                    _buildTextField(_addressController, 'Adresse complète', Icons.location_on_outlined, maxLines: 2), // الترجمة
                  ],
                ),
                const SizedBox(height: 20),

                // 3. Informations financières et comptables
                _buildSectionCard(
                  title: 'Informations financières et comptables', // الترجمة
                  icon: Icons.account_balance_wallet_outlined,
                  children: [
                    _buildTextField(_initialBalanceController, 'Solde d\'ouverture', Icons.money_rounded, keyboardType: TextInputType.number, // الترجمة
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Veuillez entrer le solde d\'ouverture'; // الترجمة
                        if (double.tryParse(value) == null) return 'Veuillez entrer une valeur numérique valide'; // الترجمة
                        return null;
                      },
                    ),
                    _buildDropdownField(
                      value: _currency,
                      items: _currencies,
                      hint: 'Devise', // الترجمة
                      icon: Icons.attach_money_outlined,
                      onChanged: (value) => setState(() => _currency = value),
                    ),
                    _buildDropdownField(
                      value: _defaultPaymentMethod,
                      items: _paymentMethods,
                      hint: 'Méthode de paiement par défaut', // الترجمة
                      icon: Icons.payment_outlined,
                      onChanged: (value) => setState(() => _defaultPaymentMethod = value),
                    ),
                    _buildDropdownField(
                      value: _paymentTerms,
                      items: _paymentTermsOptions,
                      hint: 'Conditions de paiement', // الترجمة
                      icon: Icons.calendar_today_outlined,
                      onChanged: (value) => setState(() => _paymentTerms = value),
                    ),
                    _buildTextField(_ribController, 'Numéro de compte bancaire (RIB)', Icons.credit_card_outlined), // الترجمة
                  ],
                ),
                const SizedBox(height: 20),

                // 4. Paramètres opérationnels et notes
                _buildSectionCard(
                  title: 'Paramètres et notes', // الترجمة
                  icon: Icons.settings_outlined,
                  children: [
                    SwitchListTile(
                      title: const Text('Statut du fournisseur (Actif/Inactif)', textAlign: TextAlign.left), // الترجمة
                      value: _isActive,
                      onChanged: (bool value) {
                        setState(() {
                          _isActive = value;
                        });
                      },
                      activeColor: primaryColor,
                      // LTR: Changer direction المحاذاة لليسار
                      contentPadding: const EdgeInsets.symmetric(horizontal: 0),
                    ),
                    const SizedBox(height: 10),
                    _buildTextField(_notesController, 'Notes internes', Icons.note_alt_outlined, maxLines: 3), // الترجمة
                  ],
                ),
                const SizedBox(height: 30),

                // Bouton Enregistrer
                ElevatedButton.icon(
                  onPressed: _saveSupplier,
                  icon: const Icon(Icons.save_outlined, color: Colors.white),
                  label: const Text('Enregistrer le fournisseur', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)), // الترجمة
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // === Éléments auxiliaires pour construire l'interface ===

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    // Note: Theme.of(context).primaryColor sera le primaryColor défini (vert)
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ExpansionTile(
        initiallyExpanded: true, // Ouvre la section par défaut
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          textAlign: TextAlign.left, // Titre de section aligné à gauche
        ),
        childrenPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller,
      String label,
      IconData icon, {
        bool isRequired = false,
        TextInputType keyboardType = TextInputType.text,
        int maxLines = 1,
        String? Function(String?)? validator,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        textAlign: TextAlign.left, // المحاذاة لليسار (LTR)
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: isRequired ? 'Obligatoire*' : '', // الترجمة
          labelStyle: const TextStyle(color: Colors.black54),
          prefixIcon: Icon(icon, color: Theme.of(context).primaryColor),
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
          ),
        ),
        validator: validator ?? (value) {
          if (isRequired && (value == null || value.isEmpty)) {
            return 'Veuillez entrer $label'; // الترجمة
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDropdownField({
    required String? value,
    required List<String> items,
    required String hint,
    required IconData icon,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: hint,
          labelStyle: const TextStyle(color: Colors.black54),
          prefixIcon: Icon(icon, color: Theme.of(context).primaryColor),
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
          ),
        ),
        icon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
        onChanged: onChanged,
        validator: validator,
        items: items.map<DropdownMenuItem<String>>((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item, textAlign: TextAlign.left), // محاذاة النص لليسار (LTR)
          );
        }).toList(),
      ),
    );
  }
}