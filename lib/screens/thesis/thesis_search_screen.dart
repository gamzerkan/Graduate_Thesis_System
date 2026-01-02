// Author: Gamze Erkan
// Thesis Search Screen - Search theses with filters
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/gradient_button.dart';
import 'thesis_detail_screen.dart';

class ThesisSearchScreen extends StatefulWidget {
  const ThesisSearchScreen({super.key});

  @override
  State<ThesisSearchScreen> createState() => _ThesisSearchScreenState();
}

class _ThesisSearchScreenState extends State<ThesisSearchScreen> {
  final ApiService _api = ApiService();
  bool _isLoading = true;
  bool _isSearching = false;
  bool _showFilters = true;

  List<Thesis> _results = [];

  final _titleController = TextEditingController();
  RangeValues _yearRange = RangeValues(2015, DateTime.now().year.toDouble());
  String? _selectedType;
  int? _selectedAuthorId;
  int? _selectedSupervisorId;
  int? _selectedUniversityId;
  int? _selectedInstituteId;
  int? _selectedLanguageId;
  List<int> _selectedKeywordIds = [];
  List<int> _selectedSubjectIds = [];

  List<Person> _persons = [];
  List<University> _universities = [];
  List<Institute> _institutes = [];
  List<Language> _languages = [];
  List<Keyword> _keywords = [];
  List<SubjectTopic> _subjects = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      _persons = await _api.getPersons();
      _universities = await _api.getUniversities();
      _institutes = await _api.getInstitutes();
      _languages = await _api.getLanguages();
      _keywords = await _api.getKeywords();
      _subjects = await _api.getSubjects();
      _results = await _api.getTheses();
    } catch (e) {
      _showError('Veriler yüklenemedi: $e');
    }
    setState(() => _isLoading = false);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: AppColors.softRed, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
  }

  Future<void> _search() async {
    setState(() => _isSearching = true);

    final filters = <String, dynamic>{};
    if (_titleController.text.isNotEmpty) filters['title'] = _titleController.text;
    if (_selectedAuthorId != null) filters['author_id'] = _selectedAuthorId;
    if (_selectedSupervisorId != null) filters['supervisor_id'] = _selectedSupervisorId;
    filters['year_from'] = _yearRange.start.toInt();
    filters['year_to'] = _yearRange.end.toInt();
    if (_selectedType != null) filters['type'] = _selectedType;
    if (_selectedUniversityId != null) filters['university_id'] = _selectedUniversityId;
    if (_selectedInstituteId != null) filters['institute_id'] = _selectedInstituteId;
    if (_selectedLanguageId != null) filters['language_id'] = _selectedLanguageId;
    if (_selectedKeywordIds.isNotEmpty) filters['keyword_ids'] = _selectedKeywordIds;
    if (_selectedSubjectIds.isNotEmpty) filters['subject_ids'] = _selectedSubjectIds;

    try {
      _results = await _api.searchTheses(filters);
      setState(() => _showFilters = false);
    } catch (e) {
      _showError('Arama yapılamadı: $e');
    }

    setState(() => _isSearching = false);
  }

  void _clearFilters() {
    setState(() {
      _titleController.clear();
      _yearRange = RangeValues(2015, DateTime.now().year.toDouble());
      _selectedType = null;
      _selectedAuthorId = null;
      _selectedSupervisorId = null;
      _selectedUniversityId = null;
      _selectedInstituteId = null;
      _selectedLanguageId = null;
      _selectedKeywordIds = [];
      _selectedSubjectIds = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Tez Ara'),
        backgroundColor: AppColors.background,
        actions: [
          IconButton(
            icon: Icon(_showFilters ? Icons.filter_list_off_rounded : Icons.filter_list_rounded),
            onPressed: () => setState(() => _showFilters = !_showFilters),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_showFilters)
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _titleController,
                            decoration: const InputDecoration(labelText: 'Başlık Ara', prefixIcon: Icon(Icons.search_rounded)),
                          ),
                          const SizedBox(height: 20),
                          Text('Yıl: ${_yearRange.start.toInt()} - ${_yearRange.end.toInt()}', style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          RangeSlider(
                            values: _yearRange,
                            min: 2000,
                            max: DateTime.now().year.toDouble(),
                            divisions: DateTime.now().year - 2000,
                            activeColor: AppColors.softPurple,
                            labels: RangeLabels(_yearRange.start.toInt().toString(), _yearRange.end.toInt().toString()),
                            onChanged: (values) => setState(() => _yearRange = values),
                          ),
                          const SizedBox(height: 16),
                          const Text('Tez Türü', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              ChoiceChip(label: const Text('Tümü'), selected: _selectedType == null, selectedColor: AppColors.softPurple.withValues(alpha: 0.2), onSelected: (s) => setState(() => _selectedType = null)),
                              ChoiceChip(label: const Text('Master'), selected: _selectedType == 'Master', selectedColor: AppColors.softBlue.withValues(alpha: 0.2), onSelected: (s) => setState(() => _selectedType = s ? 'Master' : null)),
                              ChoiceChip(label: const Text('PhD'), selected: _selectedType == 'PhD', selectedColor: AppColors.softPink.withValues(alpha: 0.2), onSelected: (s) => setState(() => _selectedType = s ? 'PhD' : null)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<int?>(
                            decoration: const InputDecoration(labelText: 'Yazar'),
                            value: _selectedAuthorId,
                            items: [const DropdownMenuItem(value: null, child: Text('Tümü')), ..._persons.map((p) => DropdownMenuItem(value: p.personId, child: Text(p.fullName)))],
                            onChanged: (v) => setState(() => _selectedAuthorId = v),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<int?>(
                            decoration: const InputDecoration(labelText: 'Üniversite'),
                            value: _selectedUniversityId,
                            items: [const DropdownMenuItem(value: null, child: Text('Tümü')), ..._universities.map((u) => DropdownMenuItem(value: u.universityId, child: Text(u.universityName)))],
                            onChanged: (v) => setState(() => _selectedUniversityId = v),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<int?>(
                            decoration: const InputDecoration(labelText: 'Dil'),
                            value: _selectedLanguageId,
                            items: [const DropdownMenuItem(value: null, child: Text('Tümü')), ..._languages.map((l) => DropdownMenuItem(value: l.languageId, child: Text(l.languageName)))],
                            onChanged: (v) => setState(() => _selectedLanguageId = v),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(child: OutlinedButton.icon(onPressed: _clearFilters, icon: const Icon(Icons.clear_rounded), label: const Text('Temizle'))),
                              const SizedBox(width: 12),
                              Expanded(child: GradientButton(text: 'Ara', icon: Icons.search_rounded, isLoading: _isSearching, onPressed: _search)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                if (!_showFilters)
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${_results.length} tez bulundu', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                              TextButton.icon(onPressed: () => setState(() => _showFilters = true), icon: const Icon(Icons.filter_list_rounded), label: const Text('Filtrele')),
                            ],
                          ),
                        ),
                        Expanded(
                          child: _results.isEmpty
                              ? const Center(child: Text('Sonuç bulunamadı', style: TextStyle(color: AppColors.textSecondary)))
                              : ListView.builder(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  itemCount: _results.length,
                                  itemBuilder: (context, index) {
                                    final thesis = _results[index];
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: SoftCard(
                                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ThesisDetailScreen(thesisNo: thesis.thesisNo))),
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: thesis.type == 'PhD' ? AppColors.softPink.withValues(alpha: 0.15) : AppColors.softBlue.withValues(alpha: 0.15),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: Text(thesis.type, style: TextStyle(color: thesis.type == 'PhD' ? AppColors.softPink : AppColors.softBlue, fontWeight: FontWeight.bold, fontSize: 12)),
                                                ),
                                                const Spacer(),
                                                Text('${thesis.year}', style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                                              ],
                                            ),
                                            const SizedBox(height: 12),
                                            Text(thesis.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                const Icon(Icons.person_rounded, size: 16, color: AppColors.textSecondary),
                                                const SizedBox(width: 4),
                                                Text(thesis.authorFullName, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                const Icon(Icons.school_rounded, size: 16, color: AppColors.textLight),
                                                const SizedBox(width: 4),
                                                Expanded(child: Text('${thesis.universityName ?? ''}', style: const TextStyle(color: AppColors.textLight, fontSize: 12), overflow: TextOverflow.ellipsis)),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }
}
