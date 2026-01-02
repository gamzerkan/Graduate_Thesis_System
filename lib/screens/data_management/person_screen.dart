// Author: Gamze Erkan
// Person Management - CRUD operations for persons (authors, supervisors)
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/soft_card.dart';

class PersonScreen extends StatefulWidget {
  const PersonScreen({super.key});

  @override
  State<PersonScreen> createState() => _PersonScreenState();
}

class _PersonScreenState extends State<PersonScreen> {
  final ApiService _api = ApiService();
  List<Person> _persons = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      _persons = await _api.getPersons();
    } catch (e) {
      _showError('Veriler yüklenemedi: $e');
    }
    setState(() => _isLoading = false);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.softRed, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.softGreen, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    );
  }

  Future<void> _showAddDialog() async {
    final firstNameController = TextEditingController();
    final lastNameController = TextEditingController();
    
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Yeni Kişi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: firstNameController, decoration: const InputDecoration(labelText: 'Ad'), autofocus: true),
            const SizedBox(height: 16),
            TextField(controller: lastNameController, decoration: const InputDecoration(labelText: 'Soyad')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Ekle')),
        ],
      ),
    );

    if (result == true && firstNameController.text.isNotEmpty && lastNameController.text.isNotEmpty) {
      try {
        await _api.createPerson(firstNameController.text, lastNameController.text);
        _showSuccess('Kişi eklendi');
        _loadData();
      } catch (e) {
        _showError('Eklenemedi: $e');
      }
    }
  }

  Future<void> _showEditDialog(Person person) async {
    final firstNameController = TextEditingController(text: person.firstName);
    final lastNameController = TextEditingController(text: person.lastName);
    
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kişiyi Düzenle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: firstNameController, decoration: const InputDecoration(labelText: 'Ad')),
            const SizedBox(height: 16),
            TextField(controller: lastNameController, decoration: const InputDecoration(labelText: 'Soyad')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Kaydet')),
        ],
      ),
    );

    if (result == true && firstNameController.text.isNotEmpty && lastNameController.text.isNotEmpty) {
      try {
        await _api.updatePerson(person.personId, firstNameController.text, lastNameController.text);
        _showSuccess('Güncellendi');
        _loadData();
      } catch (e) {
        _showError('Güncellenemedi: $e');
      }
    }
  }

  Future<void> _delete(Person person) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Silme Onayı'),
        content: Text('${person.fullName} silinecek. Emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: AppColors.softRed), onPressed: () => Navigator.pop(context, true), child: const Text('Sil')),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _api.deletePerson(person.personId);
        _showSuccess('Silindi');
        _loadData();
      } catch (e) {
        _showError('Silinemedi: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Kişiler'), backgroundColor: AppColors.background),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _persons.isEmpty
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.people_rounded, size: 64, color: AppColors.textLight), const SizedBox(height: 16), const Text('Henüz kişi eklenmemiş', style: TextStyle(color: AppColors.textSecondary))]))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _persons.length,
                  itemBuilder: (context, index) {
                    final person = _persons[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SoftCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 44, height: 44,
                              decoration: BoxDecoration(gradient: AppColors.accentGradient, borderRadius: BorderRadius.circular(12)),
                              child: Center(child: Text(person.firstName[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18))),
                            ),
                            const SizedBox(width: 16),
                            Expanded(child: Text(person.fullName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.textPrimary))),
                            IconButton(icon: const Icon(Icons.edit_rounded), color: AppColors.softBlue, onPressed: () => _showEditDialog(person)),
                            IconButton(icon: const Icon(Icons.delete_rounded), color: AppColors.softRed, onPressed: () => _delete(person)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: Container(
        decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: AppColors.softPurple.withValues(alpha: 0.4), blurRadius: 12, offset: const Offset(0, 4))]),
        child: FloatingActionButton.extended(onPressed: _showAddDialog, backgroundColor: Colors.transparent, elevation: 0, icon: const Icon(Icons.add_rounded, color: Colors.white), label: const Text('Ekle', style: TextStyle(color: Colors.white))),
      ),
    );
  }
}
