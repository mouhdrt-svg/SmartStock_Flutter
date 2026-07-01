// location_management_screen.dart
import 'package:flutter/material.dart';

// نموذج مبسط لبيانات الموقع
class Location {
  final String id;
  final String name; // مثل: الرف A1، منطقة الشحن، ممر C
  final String description;
  final int capacity; // سعة التخزين (اختياري)

  Location({
    required this.id,
    required this.name,
    this.description = '',
    this.capacity = 0,
  });
}

class LocationManagementScreen extends StatefulWidget {
  const LocationManagementScreen({super.key});

  @override
  State<LocationManagementScreen> createState() => _LocationManagementScreenState();
}

class _LocationManagementScreenState extends State<LocationManagementScreen> {
  // قائمة تجريبية للمواقع (ستستبدلها بالبيانات الحقيقية من API/DB)
  List<Location> _locations = [
    Location(id: 'LOC001', name: 'Étagère A1-1', description: 'Dédié aux petits articles', capacity: 100), // ترجمة للعربية: الرف A1-1، مخصص للأصناف الصغيرة
    Location(id: 'LOC002', name: 'Zone d\'expédition 1', description: 'Zone d\'attente pour les expéditions sortantes', capacity: 500), // ترجمة للعربية: منطقة الشحن 1، منطقة انتظار الشحنات الصادرة
    Location(id: 'LOC003', name: 'Allée B3', description: 'Étagères moyennes', capacity: 250), // ترجمة للعربية: ممر B3، أرفف متوسطة
  ];

  // دالة وهمية لإضافة موقع جديد
  void _addLocation() {
    // في التطبيق الحقيقي: ستفتح نافذة منبثقة (Dialog) لأخذ تفاصيل الموقع
    // ثم تستدعي API لإضافة الموقع وتحديث القائمة.
    final newLocation = Location(
      id: 'LOC${_locations.length + 1}',
      name: 'Nouvel Emplacement ${_locations.length + 1}', // موقع جديد
    );
    setState(() {
      _locations.add(newLocation);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('L\'emplacement ${newLocation.name} a été ajouté avec succès')), // تمت إضافة الموقع بنجاح
    );
  }

  // دالة وهمية لحذف موقع
  void _deleteLocation(String locationId) {
    setState(() {
      _locations.removeWhere((loc) => loc.id == locationId);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Emplacement supprimé avec succès'), backgroundColor: Colors.red), // تم حذف الموقع بنجاح
    );
  }

  @override
  Widget build(BuildContext context) {
    // استخدم Scaffold لتوفير شاشة كاملة مع شريط علوي
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Emplacements 📍'), // إدارة مواقع التخزين
        backgroundColor: Theme.of(context).primaryColor, // يمكنك تغيير اللون ليتناسب مع تصميمك
        elevation: 0,
      ),
      body: Column(
        children: <Widget>[
          // 1. شريط البحث والفرز
          _buildSearchBar(),

          // 2. قائمة عرض المواقع (الجزء الرئيسي)
          Expanded(
            child: _locations.isEmpty
                ? const Center(
              child: Text(
                'Aucun emplacement n\'est encore stocké. Appuyez sur + pour ajouter.', // لا توجد مواقع مخزنة بعد. اضغط على + للإضافة.
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
                : ListView.builder(
              itemCount: _locations.length,
              itemBuilder: (context, index) {
                return LocationCard(
                  location: _locations[index],
                  onEdit: () {
                    // TODO: تنفيذ وظيفة التعديل
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Modification de ${_locations[index].name}')), // تعديل اسم الموقع
                    );
                  },
                  onDelete: () => _deleteLocation(_locations[index].id),
                );
              },
            ),
          ),
        ],
      ),
      // 3. زر الإضافة العائم (FAB)
      floatingActionButton: FloatingActionButton(
        onPressed: _addLocation,
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
        tooltip: 'Ajouter un nouvel emplacement', // إضافة موقع جديد
      ),
    );
  }

  // Widget لبناء شريط البحث
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Rechercher par code ou nom d\'emplacement...', // ابحث برقم الموقع أو اسمه...
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // TODO: فتح خيارات التصفية (Filter Options)
            },
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15.0),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[100],
          contentPadding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 15.0),
        ),
        onChanged: (query) {
          // TODO: تنفيذ منطق البحث وتحديث القائمة
        },
      ),
    );
  }
}

// Card مخصص لعرض تفاصيل كل موقع
class LocationCard extends StatelessWidget {
  final Location location;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const LocationCard({
    required this.location,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
          child: const Icon(Icons.location_on, color: Colors.blueAccent),
        ),
        title: Text(
          location.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Code: ${location.id}'), // الكود
            if (location.description.isNotEmpty)
              Text(
                location.description,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // زر التعديل
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.orange),
              onPressed: onEdit,
              tooltip: 'Modifier l\'emplacement', // تعديل الموقع
            ),
            // زر الحذف
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _confirmDelete(context),
              tooltip: 'Supprimer l\'emplacement', // حذف الموقع
            ),
          ],
        ),
        onTap: onEdit, // يمكن استخدام النقر لعرض التفاصيل الكاملة
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la Suppression'), // تأكيد الحذف
        content: Text('Êtes-vous sûr de vouloir supprimer l\'emplacement "${location.name}"?'), // هل أنت متأكد من حذف الموقع؟
        actions: <Widget>[
          TextButton(
            child: const Text('Annuler'), // إلغاء
            onPressed: () {
              Navigator.of(ctx).pop();
            },
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer', style: TextStyle(color: Colors.white)), // حذف
            onPressed: () {
              Navigator.of(ctx).pop();
              onDelete();
            },
          ),
        ],
      ),
    );
  }
}