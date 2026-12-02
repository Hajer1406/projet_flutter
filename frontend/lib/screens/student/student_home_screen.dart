import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../models/user_model.dart';
import '../../models/stats_model.dart';
import '../../models/attendance_model.dart';
import '../../models/claim_model.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/klass_header.dart';
import '../../widgets/klass_status_badge.dart';
import '../../widgets/interactive_timetable.dart';

class StudentHomeScreen extends StatefulWidget {
  final UserModel user;

  const StudentHomeScreen({super.key, required this.user});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  int _currentIndex = 0;
  StudentStatsModel? _stats;
  List<AttendanceHistoryItem> _history = [];
  List<ClaimModel> _claims = [];
  bool _isLoading = true;
  String _selectedStatusFilter = 'ALL'; // 'ALL', 'ABSENT', 'PRESENT', 'EXCUSED'

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _isLoading = true);
    final stats = await SupabaseService().getStudentStats(widget.user.id);
    final history = await SupabaseService().getStudentAttendanceHistory(widget.user.id);
    final claims = await SupabaseService().getClaims(studentId: widget.user.id);
    if (mounted) {
      setState(() {
        _stats = stats;
        _history = history;
        _claims = claims;
        _isLoading = false;
      });
    }
  }

  List<AttendanceHistoryItem> get _filteredHistory {
    if (_selectedStatusFilter == 'ALL') return _history;
    return _history.where((h) => h.status == _selectedStatusFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            KlassHeader(
              user: widget.user,
              onRefresh: _loadAll,
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : IndexedStack(
                      index: _currentIndex,
                      children: [
                        _buildOverviewTab(),
                        _buildTimetableTab(),
                        _buildHistoryTab(),
                        _buildClaimsTab(),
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
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Assiduité',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Emploi du temps',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_rounded),
            selectedIcon: Icon(Icons.history_toggle_off_rounded),
            label: 'Historique',
          ),
          NavigationDestination(
            icon: Icon(Icons.rate_review_outlined),
            selectedIcon: Icon(Icons.rate_review_rounded),
            label: 'Recours',
          ),
        ],
      ),
    );
  }

  // ================= 1. TAB TABLEAU DE BORD PERSONNEL =================
  Widget _buildOverviewTab() {
    final stats = _stats ??
        StudentStatsModel(
          totalSessions: 14,
          presentCount: 12,
          absentUnexcused: 1,
          absentExcused: 1,
          lateCount: 0,
          attendanceRate: 92.8,
          disqualificationRisk: false,
          remainingAbsencesBeforeElimination: 4,
        );

    final isRisk = stats.disqualificationRisk;

    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Carte Jauge Personnelle Moderne (Linear Style)
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isRisk
                    ? [const Color(0xFFE11D48), const Color(0xFFBE123C)]
                    : [const Color(0xFF4338CA), const Color(0xFF3730A3)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: (isRisk ? const Color(0xFFE11D48) : const Color(0xFF4338CA)).withValues(alpha: 0.3),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                // Anneau de présence
                Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 6),
                  ),
                  child: Center(
                    child: Text(
                      '${stats.attendanceRate.toInt()}%',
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
                      Text(
                        isRisk ? 'Seuil d\'Alerte Dépassé' : 'Excellente Assiduité',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        isRisk
                            ? 'Attention : vous approchez du seuil critique d\'élimination aux examens.'
                            : 'Vous êtes en conformité avec les règles d\'assiduité de l\'institution.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.88),
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Métriques en 4 tuiles compactes
          Row(
            children: [
              Expanded(
                child: _buildStatTile(
                  'Présences',
                  '${stats.presentCount}',
                  Icons.check_circle_rounded,
                  AppTheme.present,
                  AppTheme.presentBg,
                  onTap: () => setState(() {
                    _selectedStatusFilter = 'PRESENT';
                    _currentIndex = 2;
                  }),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatTile(
                  'Injustifiées',
                  '${stats.absentUnexcused} / 3',
                  Icons.warning_amber_rounded,
                  AppTheme.absent,
                  AppTheme.absentBg,
                  note: 'Max avant blâme',
                  onTap: () => setState(() {
                    _selectedStatusFilter = 'ABSENT';
                    _currentIndex = 2;
                  }),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildStatTile(
                  'Justifiées',
                  '${stats.absentExcused}',
                  Icons.verified_rounded,
                  AppTheme.excused,
                  AppTheme.excusedBg,
                  onTap: () => setState(() {
                    _selectedStatusFilter = 'EXCUSED';
                    _currentIndex = 2;
                  }),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatTile(
                  'Retards',
                  '${stats.lateCount}',
                  Icons.schedule_rounded,
                  AppTheme.lateColor,
                  AppTheme.lateBg,
                  onTap: () => setState(() {
                    _selectedStatusFilter = 'LATE';
                    _currentIndex = 2;
                  }),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Titre Emploi du Temps
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Mon Emploi du Temps',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: -0.3),
              ),
              TextButton(
                onPressed: () => setState(() => _currentIndex = 1),
                child: const Text('Voir tout'),
              ),
            ],
          ),
          const SizedBox(height: 10),

          InteractiveTimetable(user: widget.user, onAttendanceChanged: _loadAll),
        ],
      ),
    );
  }

  Widget _buildStatTile(
    String label,
    String value,
    IconData icon,
    Color color,
    Color bg, {
    String? note,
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
                  Text(
                    label,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
                    child: Icon(icon, size: 16, color: color),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    value,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color, letterSpacing: -0.4),
                  ),
                  if (onTap != null)
                    Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppTheme.textMuted.withValues(alpha: 0.7)),
                ],
              ),
              if (note != null) ...[
                const SizedBox(height: 2),
                Text(note, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ================= 2. TAB EMPLOI DU TEMPS =================
  Widget _buildTimetableTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: InteractiveTimetable(user: widget.user, onAttendanceChanged: _loadAll),
    );
  }

  // ================= 3. TAB HISTORIQUE FILTRABLE (RF-07, RF-08) =================
  Widget _buildHistoryTab() {
    return Column(
      children: [
        // Filtres par statut
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              _buildFilterPill('Toutes', 'ALL'),
              _buildFilterPill('Absences', 'ABSENT'),
              _buildFilterPill('Présences', 'PRESENT'),
              _buildFilterPill('Justifiées', 'EXCUSED'),
              _buildFilterPill('Retards', 'LATE'),
            ],
          ),
        ),
        const Divider(height: 1, color: AppTheme.borderSubtle),

        Expanded(
          child: _filteredHistory.isEmpty
              ? const Center(child: Text('Aucun enregistrement ne correspond aux filtres.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: _filteredHistory.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = _filteredHistory[index];
                    return _buildHistoryCard(item);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFilterPill(String label, String value) {
    final isSel = _selectedStatusFilter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSel,
        selectedColor: AppTheme.primary,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: isSel ? Colors.white : AppTheme.textPrimary,
          fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
          fontSize: 12,
        ),
        side: BorderSide(color: isSel ? AppTheme.primary : AppTheme.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        onSelected: (_) => setState(() => _selectedStatusFilter = value),
      ),
    );
  }

  Widget _buildHistoryCard(AttendanceHistoryItem item) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: item.isAbsent ? AppTheme.absent.withValues(alpha: 0.35) : AppTheme.border),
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
                  item.courseName,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                ),
              ),
              KlassStatusBadge(status: item.status, compact: true),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${item.sessionDate} • ${item.startTime} - ${item.endTime} (${item.room})',
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
          Text(
            'Enseignant : ${item.teacherName}',
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),

          if (item.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: AppTheme.borderSubtle, borderRadius: BorderRadius.circular(8)),
              child: Text(
                'Note de l\'appel : ${item.notes}',
                style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
              ),
            ),
          ],

          // Bouton de recours si absent (RF-14)
          if (item.isAbsent) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppTheme.borderSubtle),
            const SizedBox(height: 10),
            if (item.hasClaim) ...[
              Row(
                children: [
                  const Icon(Icons.schedule_rounded, size: 14, color: AppTheme.lateColor),
                  const SizedBox(width: 6),
                  Text(
                    'Recours en cours d\'instruction (${item.claimStatus})',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.lateColor),
                  ),
                ],
              ),
            ] else ...[
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                ),
                icon: const Icon(Icons.campaign_rounded, size: 16),
                label: const Text('Déposer une Contestation / Justificatif', style: TextStyle(fontSize: 12)),
                onPressed: () => _openClaimSubmissionDialog(item),
              ),
            ],
          ],
        ],
      ),
    );
  }

  // ================= 4. TAB SUIVI DES RÉCLAMATIONS (RF-15, RF-48) =================
  Widget _buildClaimsTab() {
    return _claims.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.check_circle_outline_rounded, size: 52, color: AppTheme.present),
                SizedBox(height: 12),
                Text('Aucune réclamation active', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('Toutes vos absences sont traitées ou justifiées.', style: TextStyle(color: AppTheme.textSecondary)),
              ],
            ),
          )
        : ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: _claims.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final cl = _claims[index];
              return _buildClaimCard(cl);
            },
          );
  }

  Widget _buildClaimCard(ClaimModel cl) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
                  cl.courseName,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                ),
              ),
              KlassStatusBadge(status: cl.status),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Séance du ${cl.sessionDate} (${cl.sessionTime})',
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 12),

          // Motif de l'étudiant
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.borderSubtle,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Motif soumis :', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                const SizedBox(height: 4),
                Text(cl.reason, style: const TextStyle(fontSize: 13, height: 1.3)),
              ],
            ),
          ),

          if (cl.teacherComment != null && cl.teacherComment!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.lateBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Avis de l\'Enseignant :', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.lateColor)),
                  const SizedBox(height: 4),
                  Text(cl.teacherComment!, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ],

          if (cl.directorComment != null && cl.directorComment!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.excusedBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Arbitrage Souverain de la Direction :', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.excused)),
                  const SizedBox(height: 4),
                  Text(cl.directorComment!, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),
          // Stepper de traçabilité (RF-48)
          _buildAuditStepper(cl),
        ],
      ),
    );
  }

  Widget _buildAuditStepper(ClaimModel cl) {
    return Row(
      children: [
        _buildStepDot('1. Dépôt', isDone: true, isActive: false),
        const Expanded(child: Divider(color: AppTheme.present, thickness: 2)),
        _buildStepDot(
          '2. Enseignant',
          isDone: cl.status != 'PENDING_TEACHER',
          isActive: cl.status == 'PENDING_TEACHER',
        ),
        const Expanded(child: Divider(color: AppTheme.border, thickness: 2)),
        _buildStepDot(
          '3. Décision',
          isDone: cl.isApproved || cl.isRejected,
          isActive: cl.status == 'PENDING_DIRECTOR',
        ),
      ],
    );
  }

  Widget _buildStepDot(String label, {required bool isDone, required bool isActive}) {
    Color col = isDone ? AppTheme.present : (isActive ? AppTheme.lateColor : AppTheme.textMuted);
    return Column(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(color: col, shape: BoxShape.circle),
          child: Icon(
            isDone ? Icons.check : (isActive ? Icons.hourglass_top_rounded : Icons.circle),
            size: 13,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: col),
        ),
      ],
    );
  }

  void _openClaimSubmissionDialog(AttendanceHistoryItem item) {
    final reasonCtrl = TextEditingController();
    final proofCtrl = TextEditingController(text: 'certificat_medical_hopital_2411.pdf');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 540),
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(10)),
                ),
              ),
              Row(
                children: const [
                  Icon(Icons.campaign_rounded, color: AppTheme.primary),
                  SizedBox(width: 8),
                  Text('Déposer un Recours / Justificatif', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 12),
              Text('${item.courseName} • ${item.sessionDate} (${item.startTime})', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              const Text('Motif circonstancié de la contestation :', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: reasonCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Expliquez en détail (ex: Présent au TP, certificat médical joint, incident transport)...',
                ),
              ),
              const SizedBox(height: 14),
              const Text('Pièce justificative (PDF / Image) :', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              StatefulBuilder(
                builder: (c, setPickerState) => InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () async {
                    final res = await FilePicker.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
                    );
                    if (res != null && res.isNotEmpty) {
                      setPickerState(() {
                        proofCtrl.text = res.first.name;
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.attach_file_rounded, color: AppTheme.primary, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            proofCtrl.text,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.primary),
                          ),
                        ),
                        const Icon(Icons.upload_file_rounded, color: AppTheme.present, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      child: const Text('Annuler'),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      child: const Text('Transmettre'),
                      onPressed: () async {
                        if (reasonCtrl.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Veuillez saisir le motif de votre contestation.'),
                              backgroundColor: AppTheme.absent,
                            ),
                          );
                          return;
                        }
                        Navigator.pop(ctx);
                        await SupabaseService().submitClaim(
                          attendanceId: item.attendanceId,
                          reason: reasonCtrl.text.trim(),
                          proofUrl: 'https://storage.supabase.co/justifs/${proofCtrl.text}',
                          studentId: widget.user.id,
                        );
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Recours déposé avec succès auprès de l\'enseignant !'),
                              backgroundColor: AppTheme.present,
                            ),
                          );
                          _loadAll();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
