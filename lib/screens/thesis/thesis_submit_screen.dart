// Author: Gamze Erkan
// Thesis Submit Screen - Multi-step form to submit a new thesis
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/gradient_button.dart';

class ThesisSubmitScreen extends StatefulWidget {
  const ThesisSubmitScreen({super.key});

  @override
  State<ThesisSubmitScreen> createState() => _ThesisSubmitScreenState();
}

class _ThesisSubmitScreenState extends State<ThesisSubmitScreen> {
  final ApiService _api = ApiService();
  final _formKey = GlobalKey<FormState>();
  int _currentStep = 0;
  bool _isLoading = true;
  bool _isSubmitting = false;

  // Form controllers
  final _titleController = TextEditingController();
  final _abstractController = TextEditingController();
  final _yearController = TextEditingController();
  final _pagesController = TextEditingController();
  DateTime _submissionDate = DateTime.now();
  String _thesisType = 'Master';

  // Dropdown selections
  int? _authorId;
  int? _supervisorId;
  int? _coSupervisorId;
  int? _instituteId;
  int? _languageId;
  final List<int> _selectedKeywordIds = [];
  final List<int> _selectedSubjectIds = [];

  // Data lists
  List<Person> _persons = [];
  List<Institute> _institutes = [];
  List<Language> _languages = [];
  List<Keyword> _keywords = [];
  List<SubjectTopic> _subjects = [];

  @override
  void initState() {
    super.initState();
    _yearController.text = DateTime.now().year.toString();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      _persons = await _api.getPersons();
      _institutes = await _api.getInstitutes();
      _languages = await _api.getLanguages();
      _keywords = await _api.getKeywords();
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

  Future<void> _selectDate() async {
    final picked = await showDatePicker(context: context, initialDate: _submissionDate, firstDate: DateTime(2000), lastDate: DateTime.now());
    if (picked != null) setState(() => _submissionDate = picked);
  }

  Future<void> _submitThesis() async {
    if (!_formKey.currentState!.validate()) return;
    if (_authorId == null || _supervisorId == null || _instituteId == null || _languageId == null) {
      _showError('Lütfen tüm zorunlu alanları doldurun');
      return;
    }
    if (_selectedSubjectIds.isEmpty) {
      _showError('En az bir konu seçmelisiniz');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await _api.createThesis({
        'title': _titleController.text,
        'abstract': _abstractController.text,
        'year': int.parse(_yearController.text),
        'type': _thesisType,
        'num_of_pages': int.parse(_pagesController.text),
        'submission_date': DateFormat('yyyy-MM-dd').format(_submissionDate),
        'author_id': _authorId,
        'supervisor_id': _supervisorId,
        'co_supervisor_id': _coSupervisorId,
        'institute_id': _instituteId,
        'language_id': _languageId,
        'keyword_ids': _selectedKeywordIds,
        'subject_ids': _selectedSubjectIds,
      });
      _showSuccess('Tez başarıyla gönderildi!');
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      _showError('Tez gönderilemedi: $e');
    }

    setState(() => _isSubmitting = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Tez Gönder'), backgroundColor: AppColors.background),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: Stepper(
                currentStep: _currentStep,
                onStepContinue: () {
                  if (_currentStep < 3) {
                    setState(() => _currentStep++);
                  } else {
                    _submitThesis();
                  }
                },
                onStepCancel: () {
                  if (_currentStep > 0) setState(() => _currentStep--);
                },
                controlsBuilder: (context, details) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Row(
                      children: [
                        Expanded(
                          child: GradientButton(
                            text: _currentStep == 3 ? 'Gönder' : 'Devam',
                            icon: _currentStep == 3 ? Icons.send_rounded : Icons.arrow_forward_rounded,
                            isLoading: _isSubmitting,
                            onPressed: details.onStepContinue,
                          ),
                        ),
                        if (_currentStep > 0) ...[
                          const SizedBox(width: 12),
                          TextButton(onPressed: details.onStepCancel, child: const Text('Geri')),
                        ],
                      ],
                    ),
                  );
                },
                steps: [
                  _buildStep(0, 'Temel Bilgiler', Icons.info_rounded, _buildBasicInfoContent()),
                  _buildStep(1, 'Yazar ve Danışman', Icons.people_rounded, _buildAuthorContent()),
                  _buildStep(2, 'Enstitü ve Dil', Icons.business_rounded, _buildInstituteContent()),
                  _buildStep(3, 'Anahtar Kelimeler', Icons.key_rounded, _buildKeywordsContent()),
                ],
              ),
            ),
    );
  }

  Step _buildStep(int index, String title, IconData icon, Widget content) {
    return Step(
      title: Text(title),
      isActive: _currentStep >= index,
      state: _currentStep > index ? StepState.complete : StepState.indexed,
      content: content,
    );
  }

  Widget _buildBasicInfoContent() {
    return Column(
      children: [
        TextFormField(
          controller: _titleController,
          decoration: const InputDecoration(labelText: 'Tez Başlığı *', prefixIcon: Icon(Icons.title_rounded)),
          validator: (v) => v?.isEmpty == true ? 'Zorunlu alan' : null,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _abstractController,
          decoration: const InputDecoration(labelText: 'Özet *', alignLabelWithHint: true, prefixIcon: Icon(Icons.description_rounded)),
          maxLines: 4,
          validator: (v) => v?.isEmpty == true ? 'Zorunlu alan' : null,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: TextFormField(controller: _yearController, decoration: const InputDecoration(labelText: 'Yıl *', prefixIcon: Icon(Icons.calendar_today_rounded)), keyboardType: TextInputType.number, validator: (v) => v?.isEmpty == true ? 'Zorunlu' : null)),
            const SizedBox(width: 16),
            Expanded(child: TextFormField(controller: _pagesController, decoration: const InputDecoration(labelText: 'Sayfa Sayısı *', prefixIcon: Icon(Icons.pages_rounded)), keyboardType: TextInputType.number, validator: (v) => v?.isEmpty == true ? 'Zorunlu' : null)),
          ],
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(labelText: 'Tez Türü *'),
          value: _thesisType,
          items: ['Master', 'PhD'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
          onChanged: (v) => setState(() => _thesisType = v!),
        ),
        const SizedBox(height: 16),
        InkWell(
          onTap: _selectDate,
          child: InputDecorator(
            decoration: const InputDecoration(labelText: 'Gönderim Tarihi'),
            child: Row(
              children: [
                const Icon(Icons.calendar_month_rounded, size: 20, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Text(DateFormat('dd/MM/yyyy').format(_submissionDate)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAuthorContent() {
    return Column(
      children: [
        DropdownButtonFormField<int>(
          decoration: const InputDecoration(labelText: 'Yazar *', prefixIcon: Icon(Icons.person_rounded)),
          value: _authorId,
          items: _persons.map((p) => DropdownMenuItem(value: p.personId, child: Text(p.fullName))).toList(),
          onChanged: (v) => setState(() => _authorId = v),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          decoration: const InputDecoration(labelText: 'Danışman *', prefixIcon: Icon(Icons.supervisor_account_rounded)),
          value: _supervisorId,
          items: _persons.map((p) => DropdownMenuItem(value: p.personId, child: Text(p.fullName))).toList(),
          onChanged: (v) => setState(() => _supervisorId = v),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int?>(
          decoration: const InputDecoration(labelText: 'Yardımcı Danışman (Opsiyonel)', prefixIcon: Icon(Icons.people_outline_rounded)),
          value: _coSupervisorId,
          items: [const DropdownMenuItem(value: null, child: Text('Yok')), ..._persons.map((p) => DropdownMenuItem(value: p.personId, child: Text(p.fullName)))],
          onChanged: (v) => setState(() => _coSupervisorId = v),
        ),
      ],
    );
  }

  Widget _buildInstituteContent() {
    return Column(
      children: [
        DropdownButtonFormField<int>(
          decoration: const InputDecoration(labelText: 'Enstitü *', prefixIcon: Icon(Icons.business_rounded)),
          value: _instituteId,
          isExpanded: true,
          items: _institutes.map((i) => DropdownMenuItem(
            value: i.instituteId, 
            child: Text(
              '${i.instituteName} (${i.universityName ?? ''})',
              overflow: TextOverflow.ellipsis,
            ),
          )).toList(),
          onChanged: (v) => setState(() => _instituteId = v),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          decoration: const InputDecoration(labelText: 'Dil *', prefixIcon: Icon(Icons.translate_rounded)),
          value: _languageId,
          items: _languages.map((l) => DropdownMenuItem(value: l.languageId, child: Text(l.languageName))).toList(),
          onChanged: (v) => setState(() => _languageId = v),
        ),
      ],
    );
  }

  Widget _buildKeywordsContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Anahtar Kelimeler:', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _keywords.map((kw) => FilterChip(
            label: Text(kw.keywordText),
            selected: _selectedKeywordIds.contains(kw.keywordId),
            selectedColor: AppColors.softPink.withValues(alpha: 0.2),
            checkmarkColor: AppColors.softPink,
            onSelected: (selected) {
              setState(() {
                if (selected) {
                  _selectedKeywordIds.add(kw.keywordId);
                } else {
                  _selectedKeywordIds.remove(kw.keywordId);
                }
              });
            },
          )).toList(),
        ),
        const SizedBox(height: 24),
        const Text('Konular (en az 1 seçin):', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _subjects.map((sub) => FilterChip(
            label: Text(sub.topicName),
            selected: _selectedSubjectIds.contains(sub.topicId),
            selectedColor: AppColors.softPurple.withValues(alpha: 0.2),
            checkmarkColor: AppColors.softPurple,
            onSelected: (selected) {
              setState(() {
                if (selected) {
                  _selectedSubjectIds.add(sub.topicId);
                } else {
                  _selectedSubjectIds.remove(sub.topicId);
                }
              });
            },
          )).toList(),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _abstractController.dispose();
    _yearController.dispose();
    _pagesController.dispose();
    super.dispose();
  }
}
