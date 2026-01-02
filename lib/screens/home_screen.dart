// Author: Gamze Erkan
// Home Screen - Main dashboard with stats and navigation to other screens
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/soft_card.dart';
import '../widgets/gradient_button.dart';
import 'data_management/university_screen.dart';
import 'data_management/institute_screen.dart';
import 'data_management/person_screen.dart';
import 'data_management/language_screen.dart';
import 'data_management/keyword_screen.dart';
import 'data_management/subject_screen.dart';
import 'thesis/thesis_submit_screen.dart';
import 'thesis/thesis_search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _api = ApiService();
  int _universityCount = 0;
  int _instituteCount = 0;
  int _personCount = 0;
  int _thesisCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final universities = await _api.getUniversities();
      final institutes = await _api.getInstitutes();
      final persons = await _api.getPersons();
      final theses = await _api.getTheses();
      setState(() {
        _universityCount = universities.length;
        _instituteCount = institutes.length;
        _personCount = persons.length;
        _thesisCount = theses.length;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF8FAFC),
              Color(0xFFF1F5F9),
              Color(0xFFEDE9FE),
            ],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.school_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'GTS',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Tez Yönetim Sistemi',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Stats Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'İstatistikler',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _isLoading
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          : Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildStatCard(
                                        'Üniversite',
                                        _universityCount,
                                        Icons.account_balance_rounded,
                                        AppColors.softPurple,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _buildStatCard(
                                        'Enstitü',
                                        _instituteCount,
                                        Icons.business_rounded,
                                        AppColors.softBlue,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildStatCard(
                                        'Kişi',
                                        _personCount,
                                        Icons.people_rounded,
                                        AppColors.softOrange,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _buildStatCard(
                                        'Tez',
                                        _thesisCount,
                                        Icons.article_rounded,
                                        AppColors.softPink,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                    ],
                  ),
                ),
              ),

              // Quick Actions
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Hızlı İşlemler',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: GradientButton(
                              text: 'Tez Gönder',
                              icon: Icons.upload_rounded,
                              gradient: AppColors.successGradient,
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ThesisSubmitScreen(),
                                ),
                              ).then((_) => _loadStats()),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GradientButton(
                              text: 'Tez Ara',
                              icon: Icons.search_rounded,
                              gradient: AppColors.primaryGradient,
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ThesisSearchScreen(),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Data Management Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Veri Yönetimi',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // Menu Grid
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.95,
                  ),
                  delegate: SliverChildListDelegate([
                    _buildMenuCard(
                      'Üniversiteler',
                      Icons.account_balance_rounded,
                      AppColors.softPurple,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const UniversityScreen()),
                      ).then((_) => _loadStats()),
                    ),
                    _buildMenuCard(
                      'Enstitüler',
                      Icons.business_rounded,
                      AppColors.softBlue,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const InstituteScreen()),
                      ).then((_) => _loadStats()),
                    ),
                    _buildMenuCard(
                      'Kişiler',
                      Icons.people_rounded,
                      AppColors.softOrange,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PersonScreen()),
                      ).then((_) => _loadStats()),
                    ),
                    _buildMenuCard(
                      'Diller',
                      Icons.translate_rounded,
                      AppColors.softGreen,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LanguageScreen()),
                      ),
                    ),
                    _buildMenuCard(
                      'Anahtar Kelimeler',
                      Icons.key_rounded,
                      AppColors.softPink,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const KeywordScreen()),
                      ),
                    ),
                    _buildMenuCard(
                      'Konular',
                      Icons.topic_rounded,
                      AppColors.softRed,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SubjectScreen()),
                      ),
                    ),
                  ]),
                ),
              ),

              // Bottom padding
              const SliverToBoxAdapter(
                child: SizedBox(height: 32),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, int count, IconData icon, Color color) {
    return SoftCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          SoftIconContainer(icon: icon, color: color, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(String label, IconData icon, Color color, VoidCallback onTap) {
    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
