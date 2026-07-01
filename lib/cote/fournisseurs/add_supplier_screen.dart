import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // ✅ إضافة مكتبة فيربايز

class AddSupplierScreen extends StatefulWidget {
  const AddSupplierScreen({super.key});

  @override
  State<AddSupplierScreen> createState() => _AddSupplierScreenState();
}

class _AddSupplierScreenState extends State<AddSupplierScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false; // ✅ متغير لمتابعة حالة الحفظ

  // Contrôleurs
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _contactNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _taxIdController = TextEditingController();
  final TextEditingController _activityCodeController = TextEditingController();
  final TextEditingController _initialBalanceController = TextEditingController(text: '0.00');
  final TextEditingController _ribController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String? _supplierType;
  String? _currency = 'DZD';
  String? _defaultPaymentMethod;
  String? _paymentTerms;
  bool _isActive = true;

  final List<String> _supplierTypes = ['Particulier', 'Société'];
  final List<String> _currencies = ['DZD', 'EUR', 'USD'];
  final List<String> _paymentMethods = ['Virement bancaire', 'Espèces', 'Chèque'];
  final List<String> _paymentTermsOptions = ['Paiement à la livraison', 'Paiement à 30 jours', 'Paiement à 60 jours'];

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

  // ✅ الدالة الحقيقية لحفظ البيانات في Firestore
  Future<void> _saveSupplier() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true); // إظهار مؤشر التحميل

      try {
        // تجهيز البيانات
        final supplierData = {
          'nom': _nameController.text.trim(),
          'type': _supplierType,
          'Nom du responsable': _contactNameController.text.trim(),
          'telephone': _phoneController.text.trim(),
          'email': _emailController.text.trim(),
          'adresse': _addressController.text.trim(),
          'id_fiscal': _taxIdController.text.trim(),
          'code_activite': _activityCodeController.text.trim(),
          'Solde initial': double.tryParse(_initialBalanceController.text) ?? 0.0,
          'devise': _currency,
          'methode_paiement': _defaultPaymentMethod,
          'conditions': _paymentTerms,
          'RIB bancaire': _ribController.text.trim(),
          'isActive': _isActive,
          'notes': _notesController.text.trim(),
          'createdAt': FieldValue.serverTimestamp(), // تاريخ الإضافة
        };

        // ✅ حفظ البيانات في مجموعة "fournisseurs"
        await FirebaseFirestore.instance.collection('fournisseurs').add(supplierData);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fournisseur enregistré avec succès !'), backgroundColor: Colors.green),
        );

        Navigator.pop(context); // العودة للشاشة السابقة بعد النجاح
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      } finally {
        if (mounted) setState(() => _isLoading = false); // إخفاء مؤشر التحميل
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color erpBackgroundColor = Colors.grey.shade100;
    final Color primaryColor = const Color(0xFF4CAF50);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: erpBackgroundColor,
        appBar: AppBar(
          title: const Text('Ajouter un nouveau fournisseur', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: primaryColor,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator()) // ✅ إظهار تحميل عند الحفظ
            : Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionCard(
                  title: 'Informations d\'identification de base',
                  icon: Icons.info_outline,
                  children: [
                    _buildTextField(_nameController, 'Nom du fournisseur', Icons.business_outlined, isRequired: true),
                    _buildDropdownField(
                      value: _supplierType,
                      items: _supplierTypes,
                      hint: 'Type de fournisseur',
                      icon: Icons.category_outlined,
                      onChanged: (value) => setState(() => _supplierType = value),
                      validator: (value) => value == null ? 'Veuillez sélectionner le type' : null,
                    ),
                    _buildTextField(_taxIdController, 'ID Fiscal / Commercial', Icons.article_outlined),
                    _buildTextField(_activityCodeController, 'Code d\'activité', Icons.code),
                  ],
                ),
                const SizedBox(height: 20),
                _buildSectionCard(
                  title: 'Informations de contact',
                  icon: Icons.contact_mail_outlined,
                  children: [
                    _buildTextField(_contactNameController, 'Nom du contact responsable', Icons.person_outline, isRequired: true),
                    _buildTextField(_phoneController, 'Numéro de téléphone', Icons.phone_outlined, isRequired: true, keyboardType: TextInputType.phone),
                    _buildTextField(_emailController, 'Adresse e-mail', Icons.email_outlined, isRequired: true, keyboardType: TextInputType.emailAddress),
                    _buildTextField(_addressController, 'Adresse complète', Icons.location_on_outlined, maxLines: 2),
                  ],
                ),
                const SizedBox(height: 20),
                _buildSectionCard(
                  title: 'Informations financières',
                  icon: Icons.account_balance_wallet_outlined,
                  children: [
                    _buildTextField(_initialBalanceController, 'Solde d\'ouverture', Icons.money_rounded, keyboardType: TextInputType.number),
                    _buildDropdownField(
                      value: _currency,
                      items: _currencies,
                      hint: 'Devise',
                      icon: Icons.attach_money_outlined,
                      onChanged: (value) => setState(() => _currency = value),
                    ),
                    _buildDropdownField(
                      value: _defaultPaymentMethod,
                      items: _paymentMethods,
                      hint: 'Méthode de paiement',
                      icon: Icons.payment_outlined,
                      onChanged: (value) => setState(() => _defaultPaymentMethod = value),
                    ),
                    _buildTextField(_ribController, 'RIB bancaire', Icons.credit_card_outlined),
                  ],
                ),
                const SizedBox(height: 20),
                _buildSectionCard(
                  title: 'Paramètres et notes',
                  icon: Icons.settings_outlined,
                  children: [
                    SwitchListTile(
                      title: const Text('Statut Actif'),
                      value: _isActive,
                      onChanged: (bool value) => setState(() => _isActive = value),
                      activeColor: primaryColor,
                    ),
                    _buildTextField(_notesController, 'Notes internes', Icons.note_alt_outlined, maxLines: 3),
                  ],
                ),
                const SizedBox(height: 30),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveSupplier, // ✅ تعطيل الزر أثناء التحميل
                  icon: const Icon(Icons.save_outlined, color: Colors.white),
                  label: const Text('Enregistrer le fournisseur', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  // الـ Widgets المساعدة (نفس الشكل السابق مع تحسينات بسيطة)
  Widget _buildSectionCard({required String title, required IconData icon, required List<Widget> children}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ExpansionTile(
        initiallyExpanded: true,
        leading: Icon(icon, color: const Color(0xFF4CAF50)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        childrenPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        children: children,
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isRequired = false, TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFF4CAF50)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: (value) => (isRequired && (value == null || value.isEmpty)) ? 'Veuillez entrer $label' : null,
      ),
    );
  }

  Widget _buildDropdownField({required String? value, required List<String> items, required String hint, required IconData icon, required void Function(String?) onChanged, String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: hint,
          prefixIcon: Icon(icon, color: const Color(0xFF4CAF50)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onChanged: onChanged,
        validator: validator,
        items: items.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
      ),
    );
  }
}