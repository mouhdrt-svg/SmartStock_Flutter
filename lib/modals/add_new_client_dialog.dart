import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // ✅ الاستيراد الصحيح لفايربيس

class AddNewClientDialog extends StatefulWidget {
  const AddNewClientDialog({super.key});

  @override
  State<AddNewClientDialog> createState() => _AddNewClientDialogState();
}

class _AddNewClientDialogState extends State<AddNewClientDialog> {
  final _formKey = GlobalKey<FormState>();

  String _clientName = '';
  String _clientPhone = '';
  String _clientCity = '';
  String _clientType = 'Individuel';
  bool _isLoading = false; // لحالة التحميل

  final List<String> _clientTypes = ['Individuel', 'Entreprise', 'VIP'];

  // ✅ الدالة المصلحة للحفظ في Firebase Firestore
  Future<void> _saveClientData() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      setState(() => _isLoading = true);

      try {
        // الحفظ في مجموعة 'clients'
        await FirebaseFirestore.instance.collection('clients').add({
          'name': _clientName,
          'phone': _clientPhone,
          'city': _clientCity,
          'type de client': _clientType, // ✅ التأكد من مطابقة الاسم لما يتوقعه جدول العرض
          'created_at': FieldValue.serverTimestamp(),
        });

        if (mounted) {
          Navigator.of(context).pop(); // إغلاق النافذة
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Client ajouté مع النجاح !'), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur Firebase: $e'), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildInputField({
    required String label,
    required IconData icon,
    required FormFieldSetter<String> onSaved,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: TextFormField(
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFF4CAF50)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
        ),
        validator: (value) => (value == null || value.isEmpty) ? 'Ce champ est requis' : null,
        onSaved: onSaved,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Center(
        child: Text(
          'Ajouter un Nouveau Client',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
      content: SizedBox(
        width: 500,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Divider(),
                const SizedBox(height: 15),
                _buildInputField(
                  label: 'Nom du client',
                  icon: Icons.person_outline,
                  onSaved: (value) => _clientName = value!,
                ),
                _buildInputField(
                  label: 'Numéro de Téléphone',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  onSaved: (value) => _clientPhone = value!,
                ),
                _buildInputField(
                  label: 'Ville',
                  icon: Icons.location_city_outlined,
                  onSaved: (value) => _clientCity = value!,
                ),
                DropdownButtonFormField<String>(
                  value: _clientType,
                  decoration: InputDecoration(
                    labelText: 'Type de Client',
                    prefixIcon: const Icon(Icons.category_outlined, color: Color(0xFF4CAF50)),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  items: _clientTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                  onChanged: (value) => setState(() => _clientType = value!),
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isLoading ? null : () => Navigator.pop(context),
                      child: const Text('Annuler', style: TextStyle(color: Colors.red)),
                    ),
                    const SizedBox(width: 15),
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _saveClientData,
                      icon: _isLoading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.save, color: Colors.white),
                      label: Text(_isLoading ? 'Chargement...' : 'Sauvegarder', style: const TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}