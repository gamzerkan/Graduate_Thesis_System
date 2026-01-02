// Author: Gamze Erkan
// Institute Management - CRUD operations for institutes
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/soft_card.dart';

class InstituteScreen extends StatefulWidget {
  const InstituteScreen({super.key});

  @override
  State<InstituteScreen> createState() => _InstituteScreenState();
}

class _InstituteScreenState extends State<InstituteScreen> {
  final ApiService _api = ApiService();
  List<Institute> _institutes = [];
  List<University> _universities = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      _institutes = await _api.getInstitutes();
      _universities = await _api.getUniversities();
    } catch (e) {
      _showError('Veriler yüklenemedi: $e');
    }
    setState(() => _isLoading = false);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.softRed,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.softGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _showAddDialog() async {
    final nameController = TextEditingController();
    int? selectedUniversityId = _universities.isNotEmpty ? _universities.first.universityId : null;
    
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Yeni Enstitü'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Enstitü Adı',
                  hintText: 'Örn: Fen Bilimleri Enstitüsü',
                ),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'Üniversite'),
                value: selectedUniversityId,
                items: _universities.map((u) => DropdownMenuItem(
                  value: u.universityId,
                  child: Text(u.universityName),
                )).toList(),
                onChanged: (v) => setDialogState(() => selectedUniversityId = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('İptal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Ekle'),
            ),
          ],
        ),
      ),
    );

    if (result == true && nameController.text.isNotEmpty && selectedUniversityId != null) {
      try {
        await _api.createInstitute(nameController.text, selectedUniversityId!);
        _showSuccess('Enstitü eklendi');
        _loadData();
      } catch (e) {
        _showError('Eklenemedi: $e');
      }
    }
  }

  Future<void> _showEditDialog(Institute institute) async {
    final nameController = TextEditingController(text: institute.instituteName);
    int? selectedUniversityId = institute.universityId;
    
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Enstitüyü Düzenle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Enstitü Adı'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'Üniversite'),
                value: selectedUniversityId,
                items: _universities.map((u) => DropdownMenuItem(
                  value: u.universityId,
                  child: Text(u.universityName),
                )).toList(),
                onChanged: (v) => setDialogState(() => selectedUniversityId = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('İptal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );

    if (result == true && nameController.text.isNotEmpty && selectedUniversityId != null) {
      try {
        await _api.updateInstitute(institute.instituteId, nameController.text, selectedUniversityId!);
        _showSuccess('Güncellendi');
        _loadData();
      } catch (e) {
        _showError('Güncellenemedi: $e');
      }
    }
  }

  Future<void> _delete(Institute institute) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Silme Onayı'),
        content: Text('${institute.instituteName} silinecek. Emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.softRed),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _api.deleteInstitute(institute.instituteId);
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
      appBar: AppBar(
        title: const Text('Enstitüler'),
        backgroundColor: AppColors.background,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _institutes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.business_rounded, size: 64, color: AppColors.textLight),
                      const SizedBox(height: 16),
                      const Text('Henüz enstitü eklenmemiş', style: TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _institutes.length,
                  itemBuilder: (context, index) {
                    final institute = _institutes[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SoftCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.softBlue.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.business_rounded, color: AppColors.softBlue, size: 24),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    institute.instituteName,
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.textPrimary),
                                  ),
                                  if (institute.universityName != null)
                                    Text(
                                      institute.universityName!,
                                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_rounded),
                              color: AppColors.softBlue,
                              onPressed: () => _showEditDialog(institute),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_rounded),
                              color: AppColors.softRed,
                              onPressed: () => _delete(institute),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: AppColors.softPurple.withValues(alpha: 0.4), blurRadius: 12, offset: const Offset(0, 4)),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: _showAddDialog,
          backgroundColor: Colors.transparent,
          elevation: 0,
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: const Text('Ekle', style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}
