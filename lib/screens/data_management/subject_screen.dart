// Author: Gamze Erkan
// Subject Management - CRUD operations for thesis subjects
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/soft_card.dart';

class SubjectScreen extends StatefulWidget {
  const SubjectScreen({super.key});

  @override
  State<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen> {
  final ApiService _api = ApiService();
  List<SubjectTopic> _subjects = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      _subjects = await _api.getSubjects();
    } catch (e) {
      _showError('Veriler yüklenemedi: $e');
    }
    setState(() => _isLoading = false);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: AppColors.softRed, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: AppColors.softGreen, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
  }

  Future<void> _showAddDialog() async {
    final controller = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Yeni Konu'),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Konu Adı', hintText: 'Örn: Computer Science'), autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Ekle')),
        ],
      ),
    );

    if (result == true && controller.text.isNotEmpty) {
      try {
        await _api.createSubject(controller.text);
        _showSuccess('Konu eklendi');
        _loadData();
      } catch (e) {
        _showError('Eklenemedi: $e');
      }
    }
  }

  Future<void> _showEditDialog(SubjectTopic subject) async {
    final controller = TextEditingController(text: subject.topicName);
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konuyu Düzenle'),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Konu Adı')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Kaydet')),
        ],
      ),
    );

    if (result == true && controller.text.isNotEmpty) {
      try {
        await _api.updateSubject(subject.topicId, controller.text);
        _showSuccess('Güncellendi');
        _loadData();
      } catch (e) {
        _showError('Güncellenemedi: $e');
      }
    }
  }

  Future<void> _delete(SubjectTopic subject) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Silme Onayı'),
        content: Text('${subject.topicName} silinecek. Emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: AppColors.softRed), onPressed: () => Navigator.pop(context, true), child: const Text('Sil')),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _api.deleteSubject(subject.topicId);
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
      appBar: AppBar(title: const Text('Konular'), backgroundColor: AppColors.background),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _subjects.isEmpty
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.topic_rounded, size: 64, color: AppColors.textLight), const SizedBox(height: 16), const Text('Henüz konu eklenmemiş', style: TextStyle(color: AppColors.textSecondary))]))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _subjects.length,
                  itemBuilder: (context, index) {
                    final subject = _subjects[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SoftCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: AppColors.softRed.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                              child: const Icon(Icons.topic_rounded, color: AppColors.softRed, size: 24),
                            ),
                            const SizedBox(width: 16),
                            Expanded(child: Text(subject.topicName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.textPrimary))),
                            IconButton(icon: const Icon(Icons.edit_rounded), color: AppColors.softBlue, onPressed: () => _showEditDialog(subject)),
                            IconButton(icon: const Icon(Icons.delete_rounded), color: AppColors.softRed, onPressed: () => _delete(subject)),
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
