// Author: Gamze Erkan
// Thesis Detail Screen - Display full thesis information
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/soft_card.dart';

class ThesisDetailScreen extends StatefulWidget {
  final int thesisNo;

  const ThesisDetailScreen({super.key, required this.thesisNo});

  @override
  State<ThesisDetailScreen> createState() => _ThesisDetailScreenState();
}

class _ThesisDetailScreenState extends State<ThesisDetailScreen> {
  final ApiService _api = ApiService();
  Thesis? _thesis;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadThesis();
  }

  Future<void> _loadThesis() async {
    try {
      _thesis = await _api.getThesis(widget.thesisNo);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Tez yüklenemedi: $e'), backgroundColor: AppColors.softRed));
      }
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _thesis == null
              ? const Center(child: Text('Tez bulunamadı'))
              : CustomScrollView(
                  slivers: [
                    // Header
                    SliverAppBar(
                      expandedHeight: 200,
                      pinned: true,
                      backgroundColor: AppColors.softPurple,
                      flexibleSpace: FlexibleSpaceBar(
                        background: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: _thesis!.type == 'PhD' ? [AppColors.softPink, AppColors.softPurple] : [AppColors.softBlue, AppColors.softPurple],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                                    child: Text('${_thesis!.type} Tezi', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(_thesis!.title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold), maxLines: 3, overflow: TextOverflow.ellipsis),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Content
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Info Cards
                            Row(
                              children: [
                                Expanded(child: _buildInfoChip(Icons.calendar_today_rounded, '${_thesis!.year}', AppColors.softPurple)),
                                const SizedBox(width: 8),
                                Expanded(child: _buildInfoChip(Icons.pages_rounded, '${_thesis!.numOfPages} sayfa', AppColors.softBlue)),
                                const SizedBox(width: 8),
                                Expanded(child: _buildInfoChip(Icons.translate_rounded, _thesis!.languageName ?? '', AppColors.softGreen)),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // People Section
                            _buildSectionTitle('Kişiler'),
                            const SizedBox(height: 12),
                            SoftCard(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  _buildPersonRow(Icons.person_rounded, 'Yazar', _thesis!.authorFullName, AppColors.softGreen),
                                  const Divider(height: 24),
                                  _buildPersonRow(Icons.supervisor_account_rounded, 'Danışman', _thesis!.supervisorFullName, AppColors.softBlue),
                                  if (_thesis!.coSupervisorFullName != null) ...[
                                    const Divider(height: 24),
                                    _buildPersonRow(Icons.people_rounded, 'Yardımcı Danışman', _thesis!.coSupervisorFullName!, AppColors.softOrange),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Institution Section
                            _buildSectionTitle('Kurum Bilgileri'),
                            const SizedBox(height: 12),
                            SoftCard(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  _buildInfoRow(Icons.school_rounded, 'Üniversite', _thesis!.universityName ?? '-'),
                                  const Divider(height: 24),
                                  _buildInfoRow(Icons.business_rounded, 'Enstitü', _thesis!.instituteName ?? '-'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Abstract Section
                            _buildSectionTitle('Özet'),
                            const SizedBox(height: 12),
                            SoftCard(
                              padding: const EdgeInsets.all(16),
                              child: Text(_thesis!.abstract_, style: const TextStyle(height: 1.6, color: AppColors.textPrimary)),
                            ),
                            const SizedBox(height: 24),

                            // Keywords
                            if (_thesis!.keywords != null && _thesis!.keywords!.isNotEmpty) ...[
                              _buildSectionTitle('Anahtar Kelimeler'),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _thesis!.keywords!.map((kw) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(color: AppColors.softPink.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.key_rounded, size: 16, color: AppColors.softPink),
                                      const SizedBox(width: 6),
                                      Text(kw.keywordText, style: const TextStyle(color: AppColors.softPink, fontWeight: FontWeight.w500)),
                                    ],
                                  ),
                                )).toList(),
                              ),
                              const SizedBox(height: 24),
                            ],

                            // Subjects
                            if (_thesis!.subjects != null && _thesis!.subjects!.isNotEmpty) ...[
                              _buildSectionTitle('Konular'),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _thesis!.subjects!.map((sub) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(color: AppColors.softPurple.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.topic_rounded, size: 16, color: AppColors.softPurple),
                                      const SizedBox(width: 6),
                                      Text(sub.topicName, style: const TextStyle(color: AppColors.softPurple, fontWeight: FontWeight.w500)),
                                    ],
                                  ),
                                )).toList(),
                              ),
                              const SizedBox(height: 24),
                            ],

                            // Thesis Number
                            Center(
                              child: Text('Tez No: ${_thesis!.thesisNo}', style: const TextStyle(color: AppColors.textLight, fontStyle: FontStyle.italic)),
                            ),
                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary));
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildPersonRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: AppColors.textPrimary)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 20),
        const SizedBox(width: 12),
        Text('$label:', style: const TextStyle(color: AppColors.textSecondary)),
        const Spacer(),
        Expanded(flex: 2, child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary), textAlign: TextAlign.end)),
      ],
    );
  }
}
