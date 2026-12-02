import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/user_model.dart';
import '../../models/session_model.dart';
import '../../models/stats_model.dart';
import '../../models/claim_model.dart';
import '../../models/audit_model.dart';
import '../../services/supabase_service.dart';
import '../../utils/csv_downloader.dart';
import '../../theme/app_theme.dart';
import '../../widgets/klass_header.dart';
import '../../widgets/klass_status_badge.dart';
import '../../widgets/interactive_timetable.dart';

class DirectorHomeScreen extends StatefulWidget {
  final UserModel user;

  const DirectorHomeScreen({super.key, required this.user});

  @override
  State<DirectorHomeScreen> createState() => _DirectorHomeScreenState();
}

class _DirectorHomeScreenState extends State<DirectorHomeScreen> {
  int _currentIndex = 0;
  bool _isLoading = true;
  DirectorStatsModel? _stats;
  List<ClaimModel> _claims = [];
  List<AuditLogItem> _auditLogs = [];

  @override
  void initState() {
    super.initState();
    _loadSavedRules();
    _loadDirectorData();
  }

  Future<void> _loadSavedRules() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('director_institutional_rules');
      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(raw);
        if (mounted) {
          setState(() {
            _rules.clear();
            for (final item in decoded) {
              _rules.add({
                'title': item['title'] ?? '',
                'value': item['value'] ?? '',
                'desc': item['desc'] ?? '',
                'icon': Icons.tune_rounded,
                'color': AppTheme.primary,
              });
            }
          });
        }
      }
    } catch (_) {}
  }

  void _syncRuleToSessionModel() {
    for (final r in _rules) {
      final title = (r['title'] ?? '').toString();
      if (title.contains('Auto-Émargement')) {
        final match = RegExp(r'(\d+)').firstMatch((r['value'] ?? '').toString());
        if (match != null) {
          final mins = int.tryParse(match.group(1)!);
          if (mins != null && mins > 0) {
            SessionModel.minutesBeforeCheckin = mins;
          }
        }
      }
    }
  }

  Future<void> _saveRules() async {
    _syncRuleToSessionModel();
    try {
      final prefs = await SharedPreferences.getInstance();
      final serializable = _rules.map((r) => {
        'title': r['title'],
        'value': r['value'],
        'desc': r['desc'],
      }).toList();
      await prefs.setString('director_institutional_rules', jsonEncode(serializable));
    } catch (_) {}

    // Synchroniser avec la table `institution_settings` de Supabase
    try {
      final client = SupabaseService().clientOrNull;
      if (client != null) {
        await client.from('institution_settings').update({
          'self_declaration_window_minutes': SessionModel.minutesBeforeCheckin,
          'updated_at': DateTime.now().toIso8601String(),
        }).neq('id', '00000000-0000-0000-0000-000000000000');
      }
    } catch (_) {}
  }

  Future<void> _loadDirectorData() async {
    setState(() => _isLoading = true);
    final stats = await SupabaseService().getDirectorStats();
    final claims = await SupabaseService().getClaims(role: 'director');
    final audit = await SupabaseService().getAuditLogs(limit: 40);
    if (mounted) {
      setState(() {
        _stats = stats;
        _claims = claims;
        _auditLogs = audit;
        _isLoading = false;
      });
    }
  }

  void _exportGlobalReport() {
    final s = _stats;
    final buffer = StringBuffer('Département;Code;Taux Assiduité (%)\n');
    if (s != null) {
      for (final cg in s.classStats) {
        buffer.writeln('${cg['name']};${cg['code']};${cg['class_rate']}');
      }
    }
    final csvContent = buffer.toString();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.analytics_rounded, color: AppTheme.primary),
            SizedBox(width: 8),
            Text('Rapport Institutionnel'),
          ],
        ),
        content: const Text(
          'Exportation des indicateurs globaux d\'assiduité par département au format CSV.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fermer'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.download_rounded, size: 16),
            label: const Text('Télécharger CSV'),
            onPressed: () async {
              final msg = await downloadCsvFile('rapport_assiduite_isetn.csv', csvContent);
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(msg),
                    backgroundColor: AppTheme.present,
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentIndex != 0) {
          setState(() => _currentIndex = 0);
        }
      },
      child: Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            KlassHeader(
              user: widget.user,
              onRefresh: _loadDirectorData,
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : IndexedStack(
                      index: _currentIndex,
                      children: [
                        _buildDashboardTab(),
                        _buildArbitrationTab(),
                        _buildTimetableTab(),
                        _buildAuditTrailTab(),
                        _buildRulesTab(),
                      ],
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics_rounded),
            label: 'Supervision',
          ),
          NavigationDestination(
            icon: Icon(Icons.gavel_outlined),
            selectedIcon: Icon(Icons.gavel_rounded),
            label: 'Arbitrage',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Planning',
          ),
          NavigationDestination(
            icon: Icon(Icons.security_outlined),
            selectedIcon: Icon(Icons.security_rounded),
            label: 'Audit',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_rounded),
            selectedIcon: Icon(Icons.policy_rounded),
            label: 'Règles',
          ),
        ],
      ),
    ),
    );
  }

  // ================= 1. TAB DASHBOARD EXÉCUTIF =================
  Widget _buildDashboardTab() {
    final s = _stats;
    if (s == null) return const Center(child: Text('Données indisponibles'));

    return RefreshIndicator(
      onRefresh: _loadDirectorData,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Carte Hero Taux Global
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Row(
              children: [
                Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.present, width: 5),
                  ),
                  child: Center(
                    child: Text(
                      '${s.globalAttendanceRate.toInt()}%',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Assiduité Institutionnelle',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Indice consolidé sur l\'ensemble des promotions et départements académiques.',
                        style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.8), height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Métriques Supabase cliquables
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  'Étudiants Inscrits',
                  '${s.totalStudents}',
                  Icons.school_rounded,
                  AppTheme.primary,
                  AppTheme.primaryLight,
                  onTap: () => _showUsersDirectoryModal('student', 'Annuaire des Étudiants'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile(
                  'Enseignants',
                  '${s.totalTeachers}',
                  Icons.badge_rounded,
                  AppTheme.excused,
                  AppTheme.excusedBg,
                  onTap: () => _showUsersDirectoryModal('teacher', 'Annuaire des Enseignants'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  'Séances / Semaine',
                  '${s.totalSessionsThisWeek}',
                  Icons.event_note_rounded,
                  AppTheme.accent,
                  const Color(0xFFE0F2FE),
                  onTap: () => setState(() => _currentIndex = 2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile(
                  'Litiges en Arbitrage',
                  '${s.claimsPendingDirector}',
                  Icons.gavel_rounded,
                  s.claimsPendingDirector > 0 ? AppTheme.absent : AppTheme.present,
                  s.claimsPendingDirector > 0 ? AppTheme.absentBg : AppTheme.presentBg,
                  onTap: () => setState(() => _currentIndex = 1),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // SECTION ÉTUDIANTS EN ZONE CRITIQUE D'ÉLIMINATION (RF-30)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.warning_amber_rounded, color: AppTheme.absent, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Étudiants en Seuil Critique d\'Absence',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.ios_share_rounded, size: 20),
                onPressed: _exportGlobalReport,
                tooltip: 'Exporter le rapport',
              ),
            ],
          ),
          const SizedBox(height: 10),

          ...s.atRiskStudents.map((std) => _buildAtRiskStudentCard(std)),

          const SizedBox(height: 24),

          // ASSIDUITÉ PAR CLASSE / FILIÈRE (RF-29)
          const Text(
            'Taux d\'Assiduité par Promotion',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.3),
          ),
          const SizedBox(height: 10),

          ...s.classStats.map((cg) => _buildClassStatCard(cg)),
        ],
      ),
    );
  }

  Widget _buildMetricTile(
    String title,
    String val,
    IconData icon,
    Color color,
    Color bg, {
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.border),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
                    child: Icon(icon, size: 16, color: color),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    val,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color, letterSpacing: -0.4),
                  ),
                  if (onTap != null)
                    Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppTheme.textMuted.withValues(alpha: 0.7)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showUsersDirectoryModal(String role, String title) {
    final isTeacher = role == 'teacher';
    final accentColor = isTeacher ? AppTheme.excused : AppTheme.primary;
    final accentBg = isTeacher ? AppTheme.excusedBg : AppTheme.primaryLight;
    final roleLabel = isTeacher ? 'Enseignant' : 'Étudiant';
    final roleIcon = isTeacher ? Icons.school_outlined : Icons.person_outline_rounded;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.78,
        decoration: const BoxDecoration(
          color: Color(0xFFF8FAFC),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            // Handle bar
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: accentBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      isTeacher ? Icons.badge_rounded : Icons.school_rounded,
                      color: accentColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          'ISET Nabeul — Tous Départements',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppTheme.textSecondary),
                    onPressed: () => Navigator.pop(ctx),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // List
            Expanded(
              child: FutureBuilder<List<UserModel>>(
                future: SupabaseService().getUsersByRole(role),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final users = snapshot.data ?? [];
                  if (users.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(roleIcon, size: 48, color: AppTheme.textMuted),
                          const SizedBox(height: 12),
                          const Text(
                            'Aucun utilisateur trouvé.',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      final u = users[index];
                      // Smart initials (first letter of first + last name)
                      final nameParts = u.fullName.trim().split(' ');
                      final initials = nameParts.length >= 2
                          ? '${nameParts.first[0]}${nameParts.last[0]}'.toUpperCase()
                          : u.fullName.isNotEmpty
                              ? u.fullName[0].toUpperCase()
                              : '?';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.borderSubtle),
                          boxShadow: AppTheme.cardShadow,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              // Avatar with initials
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: isTeacher
                                        ? [const Color(0xFFF59E0B), const Color(0xFFD97706)]
                                        : [const Color(0xFF4F46E5), const Color(0xFF7C3AED)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Center(
                                  child: Text(
                                    initials,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              // Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      u.fullName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        const Icon(Icons.alternate_email_rounded, size: 12, color: AppTheme.textMuted),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            u.email,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppTheme.textSecondary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (u.department != null) ...[
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.apartment_rounded, size: 12, color: AppTheme.textMuted),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              u.department!,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: accentColor,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              // Role badge
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: accentBg,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  roleLabel,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: accentColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAtRiskStudentCard(Map<String, dynamic> std) {
    int unexcused = std['unexcused_count'] as int? ?? 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.absent.withValues(alpha: 0.35)),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppTheme.absentBg, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.person_off_rounded, color: AppTheme.absent, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  std['full_name'] as String? ?? 'Étudiant',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                ),
                Text(
                  '${std['class_name']} • Taux : ${std['rate']}%',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: AppTheme.absentBg, borderRadius: BorderRadius.circular(8)),
            child: Text(
              '$unexcused absences',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.absent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassStatCard(Map<String, dynamic> cg) {
    double rate = (cg['class_rate'] as num?)?.toDouble() ?? 100.0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${cg['name']} (${cg['code']})',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
              Text(
                '${rate.toInt()}% assiduité',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: rate >= 80 ? AppTheme.present : AppTheme.absent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: rate / 100,
            backgroundColor: AppTheme.borderSubtle,
            color: rate >= 80 ? AppTheme.present : AppTheme.absent,
            minHeight: 6,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  // ================= 2. TAB ARBITRAGE SOUVERAIN (RF-31, RF-32, RG-06) =================
  Widget _buildArbitrationTab() {
    return RefreshIndicator(
      onRefresh: _loadDirectorData,
      child: _claims.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.gavel_rounded, size: 52, color: AppTheme.present),
                  SizedBox(height: 12),
                  Text('Aucun litige en attente d\'arbitrage', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: _claims.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final cl = _claims[index];
                return _buildDirectorClaimCard(cl);
              },
            ),
    );
  }

  Widget _buildDirectorClaimCard(ClaimModel cl) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cl.isPendingDirector ? AppTheme.excused : AppTheme.border),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppTheme.excusedBg, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.gavel_rounded, color: AppTheme.excused, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cl.studentName,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                    ),
                    Text('${cl.className} • ${cl.courseName}', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
              KlassStatusBadge(status: cl.status),
            ],
          ),
          const SizedBox(height: 14),

          // Motif étudiant
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppTheme.borderSubtle, borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Motif de l\'étudiant :', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(cl.reason, style: const TextStyle(fontSize: 13, height: 1.3)),
              ],
            ),
          ),

          // Avis enseignant
          if (cl.teacherComment != null && cl.teacherComment!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppTheme.lateBg, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Rapport & Avis de l\'Enseignant :', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.lateColor)),
                  const SizedBox(height: 4),
                  Text(cl.teacherComment!, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ],

          if (cl.isPendingDirector) ...[
            const SizedBox(height: 14),
            const Divider(height: 1, color: AppTheme.borderSubtle),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.present,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text('Accorder Dérogation', style: TextStyle(fontSize: 11)),
                    onPressed: () => _handleDirectorRuling(cl, 'APPROVE'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.absent,
                      side: const BorderSide(color: AppTheme.absent),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: const Text('Rejet Définitif', style: TextStyle(fontSize: 11)),
                    onPressed: () => _handleDirectorRuling(cl, 'REJECT'),
                  ),
                ),
              ],
            ),
          ] else if (cl.directorComment != null && cl.directorComment!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Décision souveraine enregistrée : ${cl.directorComment}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primary),
            ),
          ],
        ],
      ),
    );
  }

  void _handleDirectorRuling(ClaimModel cl, String action) {
    final commentCtrl = TextEditingController(
      text: action == 'APPROVE'
          ? 'Dérogation exceptionnelle accordée par la Direction Générale suite à examen du dossier.'
          : 'Rejet définitif et irrévocable confirmé par la Direction.',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(action == 'APPROVE' ? 'Accorder Dérogation' : 'Confirmer Rejet Définitif'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dossier : ${cl.studentName} (${cl.courseName})'),
            const SizedBox(height: 12),
            const Text('Motivation administrative formelle :', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TextField(
              controller: commentCtrl,
              maxLines: 2,
              decoration: const InputDecoration(hintText: 'Saisissez les motifs légaux...'),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text('Annuler'),
            onPressed: () => Navigator.pop(ctx),
          ),
          ElevatedButton(
            child: const Text('Statuer Définitivement'),
            onPressed: () async {
              Navigator.pop(ctx);
              await SupabaseService().directorClaimRuling(
                claimId: cl.id,
                action: action,
                comment: commentCtrl.text.trim(),
                directorId: widget.user.id,
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Décision souveraine enregistrée ($action). Notification transmise.'),
                    backgroundColor: AppTheme.present,
                  ),
                );
                _loadDirectorData();
              }
            },
          ),
        ],
      ),
    );
  }

  // ================= 3. TAB EMPLOI DU TEMPS INSTITUTIONNEL =================
  Widget _buildTimetableTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Planning Institutionnel',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Ajouter'),
                onPressed: _showAddSessionDialog,
              ),
            ],
          ),
          const SizedBox(height: 14),
          InteractiveTimetable(
            user: widget.user,
            onSessionTap: _showSessionDetailsDialog,
          ),
        ],
      ),
    );
  }

  void _showAddSessionDialog() {
    final courseCtrl = TextEditingController();
    final teacherCtrl = TextEditingController(text: 'A. FKIRI');
    final classCtrl = TextEditingController(text: 'DSI 31');
    final roomCtrl = TextEditingController(text: 'B022');
    final dateCtrl = TextEditingController(text: DateTime.now().toIso8601String().substring(0, 10));
    final startCtrl = TextEditingController(text: '08:30');
    final endCtrl = TextEditingController(text: '10:00');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Ajouter une séance', style: TextStyle(fontWeight: FontWeight.w800)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: courseCtrl, decoration: const InputDecoration(labelText: 'Matière')),
              const SizedBox(height: 8),
              TextField(controller: teacherCtrl, decoration: const InputDecoration(labelText: 'Enseignant')),
              const SizedBox(height: 8),
              TextField(controller: classCtrl, decoration: const InputDecoration(labelText: 'Classe (ex: DSI 31)')),
              const SizedBox(height: 8),
              TextField(controller: roomCtrl, decoration: const InputDecoration(labelText: 'Salle')),
              const SizedBox(height: 8),
              TextField(controller: dateCtrl, decoration: const InputDecoration(labelText: 'Date (AAAA-MM-JJ)')),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: TextField(controller: startCtrl, decoration: const InputDecoration(labelText: 'Début (HH:MM)'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: endCtrl, decoration: const InputDecoration(labelText: 'Fin (HH:MM)'))),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              if (courseCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              await SupabaseService().addDirectorSession(
                courseName: courseCtrl.text.trim(),
                teacherName: teacherCtrl.text.trim(),
                className: classCtrl.text.trim(),
                room: roomCtrl.text.trim(),
                sessionDate: dateCtrl.text.trim(),
                startTime: startCtrl.text.trim(),
                endTime: endCtrl.text.trim(),
              );
              if (mounted) {
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Séance ajoutée au planning.'), backgroundColor: AppTheme.present),
                );
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  void _showSessionDetailsDialog(SessionModel session) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.event_note_rounded, color: AppTheme.primary, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                session.courseName,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sessionInfoRow(Icons.person_outline_rounded, 'Enseignant', session.teacherName),
            const SizedBox(height: 8),
            _sessionInfoRow(Icons.groups_outlined, 'Classe', session.className),
            const SizedBox(height: 8),
            _sessionInfoRow(Icons.meeting_room_outlined, 'Salle', session.room),
            const SizedBox(height: 8),
            _sessionInfoRow(Icons.schedule_rounded, 'Horaire', '${session.startTime} - ${session.endTime}'),
            const SizedBox(height: 8),
            _sessionInfoRow(Icons.people_outline_rounded, 'Présence', '${session.presentCount} / ${session.totalStudents} présents'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _sessionInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.textSecondary),
        const SizedBox(width: 8),
        Text('$label : ', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))),
      ],
    );
  }

  // ================= 4. TAB JOURNAL D'AUDIT (RF-45, RF-46, RF-47) =================
  Widget _buildAuditTrailTab() {
    return RefreshIndicator(
      onRefresh: _loadDirectorData,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: const [
                    Icon(Icons.security_rounded, color: AppTheme.primary),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Journal d\'Audit Inviolable',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.download_rounded, size: 16),
                label: const Text('Exporter', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                onPressed: _exportAuditTrail,
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Registre immuable horodaté de chaque émargement, correction, validation et arbitrage.',
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 16),

          if (_auditLogs.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Text('Aucune entrée dans le journal d\'audit.', style: TextStyle(color: AppTheme.textSecondary)),
              ),
            )
          else
            ..._auditLogs.map((log) => _buildAuditRow(log)),
        ],
      ),
    );
  }

  String _translateRole(String role) {
    switch (role.toLowerCase()) {
      case 'student':
        return 'Étudiant';
      case 'teacher':
        return 'Enseignant';
      case 'director':
        return 'Direction Générale';
      default:
        return role;
    }
  }

  String _translateAction(String action) {
    switch (action.toUpperCase()) {
      case 'CLAIM_SUBMITTED':
        return 'Réclamation soumise';
      case 'ROLL_CALL_VALIDATED':
        return 'Appel validé';
      case 'DIRECTOR_ARBITRATION':
      case 'ARBITRATION':
        return 'Arbitrage Direction';
      case 'SELF_DECLARE':
        return 'Auto-émargement';
      default:
        return action.replaceAll('_', ' ');
    }
  }

  void _exportAuditTrail() {
    final buffer = StringBuffer('Date;Utilisateur;Rôle;Action;Détails\n');
    for (final log in _auditLogs) {
      final dateStr = '="${log.createdAt}"';
      buffer.writeln('$dateStr;${log.userName};${_translateRole(log.userRole)};${_translateAction(log.action)};${log.details.replaceAll(';', ',')}');
    }
    final csvContent = buffer.toString();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.file_download_rounded, color: AppTheme.primary),
            SizedBox(width: 8),
            Text('Exporter le Journal d\'Audit', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          'Exportation de ${_auditLogs.length} événement(s) horodaté(s) au format CSV.',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.download_rounded, size: 16),
            label: const Text('Télécharger CSV'),
            onPressed: () async {
              final msg = await downloadCsvFile('journal_audit_isetn.csv', csvContent);
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(msg),
                    backgroundColor: AppTheme.present,
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAuditRow(AuditLogItem log) {
    Color col;
    IconData icon;
    if (log.action.contains('VALIDATE')) {
      col = AppTheme.present;
      icon = Icons.done_all_rounded;
    } else if (log.action.contains('CLAIM') || log.action.contains('ARBITRATION')) {
      col = AppTheme.excused;
      icon = Icons.gavel_rounded;
    } else {
      col = AppTheme.primary;
      icon = Icons.security_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: col.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: col, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${log.userName} (${log.userRole})',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                    Text(log.createdAt, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(log.details, style: const TextStyle(fontSize: 12, color: AppTheme.textPrimary, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= 5. TAB RÈGLES DE L'ÉTABLISSEMENT =================
  final List<Map<String, dynamic>> _rules = [
    {
      'title': 'Seuil d\'Avertissement d\'Assiduité',
      'value': '3 Absences Injustifiées',
      'desc': 'Signale l\'étudiant en zone d\'avertissement dans le suivi d\'assiduité.',
      'icon': Icons.notifications_active_rounded,
      'color': AppTheme.lateColor,
    },
    {
      'title': 'Seuil d\'Élimination aux Examens',
      'value': '5 Absences Injustifiées',
      'desc': 'Seuil réglementaire d\'élimination aux examens terminaux.',
      'icon': Icons.block_rounded,
      'color': AppTheme.absent,
    },
    {
      'title': 'Délai Légal de Recours / Réclamation',
      'value': '72 Heures (3 jours)',
      'desc': 'Délai maximal accordé à l\'étudiant pour déposer un recours avec justificatif.',
      'icon': Icons.timer_rounded,
      'color': AppTheme.primary,
    },
    {
      'title': 'Fenêtre d\'Auto-Émargement Séance',
      'value': '15 Minutes',
      'desc': 'Tolérance maximale autorisée pour valider la présence biométrique en début de cours.',
      'icon': Icons.fingerprint_rounded,
      'color': AppTheme.present,
    },
  ];

  Widget _buildRulesTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Row(
                children: [
                  Icon(Icons.tune_rounded, color: AppTheme.primary),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Paramétrage des Règles Institutionnelles',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text('Ajouter', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              onPressed: () => _showRuleFormDialog(),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'En tant que Directeur, vous pouvez ajouter, modifier ou supprimer les règles qui régissent l\'établissement.',
          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 16),

        ..._rules.asMap().entries.map((entry) {
          final idx = entry.key;
          final r = entry.value;
          final color = r['color'] as Color? ?? AppTheme.primary;
          final icon = r['icon'] as IconData? ?? Icons.policy_rounded;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.border),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: color, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        r['title'] as String,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        r['value'] as String,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 18, color: AppTheme.primary),
                      tooltip: 'Modifier',
                      onPressed: () => _showRuleFormDialog(index: idx),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppTheme.absent),
                      tooltip: 'Supprimer',
                      onPressed: () => _confirmDeleteRule(idx),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  r['desc'] as String,
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, height: 1.3),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  void _confirmDeleteRule(int index) {
    final title = _rules[index]['title'] as String;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Confirmer la suppression', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: Text('Voulez-vous vraiment supprimer la règle « $title » ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.absent),
            onPressed: () {
              setState(() => _rules.removeAt(index));
              _saveRules();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Règle supprimée.'), backgroundColor: AppTheme.absent),
              );
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  void _showRuleFormDialog({int? index}) {
    final isEdit = index != null;
    final existing = isEdit ? _rules[index] : null;
    final titleCtrl = TextEditingController(text: existing?['title'] as String? ?? '');
    final valueCtrl = TextEditingController(text: existing?['value'] as String? ?? '');
    final descCtrl = TextEditingController(text: existing?['desc'] as String? ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [
            Icon(isEdit ? Icons.edit_note_rounded : Icons.add_circle_outline_rounded, color: AppTheme.primary, size: 22),
            const SizedBox(width: 8),
            Text(isEdit ? 'Modifier la règle' : 'Nouvelle règle', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ],
        ),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Titre de la règle'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: valueCtrl,
                  decoration: const InputDecoration(labelText: 'Valeur / Seuil (ex: 3 Absences)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            child: Text(isEdit ? 'Sauvegarder' : 'Ajouter'),
            onPressed: () {
              final t = titleCtrl.text.trim();
              final v = valueCtrl.text.trim();
              final d = descCtrl.text.trim();
              if (t.isEmpty || v.isEmpty) return;

              setState(() {
                if (isEdit) {
                  _rules[index]['title'] = t;
                  _rules[index]['value'] = v;
                  _rules[index]['desc'] = d;
                } else {
                  _rules.add({
                    'title': t,
                    'value': v,
                    'desc': d.isEmpty ? 'Règle définie par la Direction Générale.' : d,
                    'icon': Icons.policy_rounded,
                    'color': AppTheme.primary,
                  });
                }
              });
              _saveRules();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isEdit ? 'Règle mise à jour avec succès.' : 'Nouvelle règle ajoutée.'),
                  backgroundColor: AppTheme.present,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
