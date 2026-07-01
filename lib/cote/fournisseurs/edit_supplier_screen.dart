import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditSupplierScreen extends StatefulWidget {
  final String supplierId;
  final Map<String, dynamic> initialData;

  const EditSupplierScreen({super.key, required this.supplierId, required this.initialData});

  @override
  State<EditSupplierScreen> createState() => _EditSupplierScreenState();
}

class _EditSupplierScreenState extends State<EditSupplierScreen> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _responsableController;
  late TextEditingController _emailController;
  late TextEditingController _soldeController;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    // تعبئة الحقول بالبيانات الحالية للمورد
    _nameController = TextEditingController(text: widget.initialData['nom']);
    _phoneController = TextEditingController(text: widget.initialData['telephone']);
    _responsableController = TextEditingController(text: widget.initialData['Nom du responsable']);
    _emailController = TextEditingController(text: widget.initialData['email']);
    _soldeController = TextEditingController(text: widget.initialData['Solde initial'].toString());
    _isActive = widget.initialData['isActive'] ?? true;
  }

  Future<void> _updateSupplier() async {
    await FirebaseFirestore.instance.collection('fournisseurs').doc(widget.supplierId).update({
      'nom': _nameController.text,
      'telephone': _phoneController.text,
      'Nom du responsable': _responsableController.text,
      'email': _emailController.text,
      'Solde initial': double.tryParse(_soldeController.text) ?? 0.0,
      'isActive': _isActive,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Modifier le Fournisseur"), backgroundColor: Colors.blue),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ListView(
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: "Nom du fournisseur")),
            const SizedBox(height: 15),
            TextField(controller: _responsableController, decoration: const InputDecoration(labelText: "Nom du responsable")),
            const SizedBox(height: 15),
            TextField(controller: _phoneController, decoration: const InputDecoration(labelText: "Téléphone")),
            const SizedBox(height: 15),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: "Email")),
            const SizedBox(height: 15),
            TextField(controller: _soldeController, decoration: const InputDecoration(labelText: "Solde initial"), keyboardType: TextInputType.number),
            const SizedBox(height: 20),
            SwitchListTile(
              title: const Text("Fournisseur Actif"),
              value: _isActive,
              onChanged: (val) => setState(() => _isActive = val),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _updateSupplier,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white, padding: const EdgeInsets.all(15)),
              child: const Text("Enregistrer les modifications"),
            )
          ],
        ),
      ),
    );
  }
}