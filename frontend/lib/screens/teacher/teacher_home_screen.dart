import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/session_model.dart';
import '../../models/claim_model.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/klass_header.dart';
import '../../widgets/klass_status_badge.dart';
import '../../widgets/interactive_timetable.dart';
import 'teacher_attendance_sheet_screen.dart';

class TeacherHomeScreen extends StatefulWidget {
  final UserModel user;

  const TeacherHomeScreen({super.key, required this.user});

  @override
  State<TeacherHomeScreen> createState() => _TeacherHomeScreenState();
}

class _TeacherHomeScreenState extends State<TeacherHomeScreen> {
  int _currentIndex = 0;
  bool _isLoading = true;
  Map<String, dynamic> _stats = {};
  List<ClaimModel> _claims = [];

  @override
  void initState() {
    super.initState();
    _loadTeacherData();
  }

  Future<void> _loadTeacherData() async {
    setState(() => _isLoading = true);
    final stats = await SupabaseService().getTeacherStats(widget.user.id);
    final claims = await SupabaseService().getClaims(teacherId: widget.user.id);
    if (mounted) {
      setState(() {
        _stats = stats;
        _claims = claims;
        _isLoading = false;
      });
    }
  }

  void _openRollCall(SessionModel session) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TeacherAttendanceSheetScreen(
          user: widget.user,
          session: session,
        ),
      ),
    );
    if (updated == true) {
      _loadTeacherData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            KlassHeader(
              user: widget.user,
              onRefresh: _loadTeacherData,
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : IndexedStack(
                      index: _currentIndex,
                      children: [
                        _buildCoursesTab(),
                        _buildTimetableTab(),
                        _buildClaimsReviewTab(),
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
            label: 'Mes Cours',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Emploi du temps',
          ),
          NavigationDestination(
            icon: Icon(Icons.rate_review_outlined),
            selectedIcon: Icon(Icons.rate_review_rounded),
            label: 'Réclamations',
          ),
        ],
      ),
    );
  }

  // ================= 1. TAB MES COURS =================
  Widget _buildCoursesTab() {
    final pendingCount = _claims.where((c) => c.status == 'PENDING_TEACHER').length;

    return RefreshIndicator(
      onRefresh: _loadTeacherData,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  'Séances Assignées',
                  '${_stats["total_sessions"] ?? 0}',
                  Icons.menu_book_rounded,
                  AppTheme.primary,
                  AppTheme.primaryLight,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile(
                  'Appels Clôturés',
                  '${_stats["validated_sessions"] ?? 0}',
                  Icons.check_circle_rounded,
                  AppTheme.present,
                  AppTheme.presentBg,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  'En Attente d\'Appel',
                  '${_stats["pending_validation"] ?? 0}',
                  Icons.pending_actions_rounded,
                  AppTheme.lateColor,
                  AppTheme.lateBg,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile(
                  'Recours à Traiter',
                  '$pendingCount',
                  Icons.announcement_rounded,
                  pendingCount > 0 ? AppTheme.absent : AppTheme.present,
                  pendingCount > 0 ? AppTheme.absentBg : AppTheme.presentBg,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          const Text(
            'Séances & Feuilles d\'Émargement',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: -0.3),
          ),
          const SizedBox(height: 12),

          InteractiveTimetable(
            user: widget.user,
            onSessionTap: (session) => _openRollCall(session),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile(String title, String val, IconData icon, Color color, Color bg) {
    return Container(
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
              Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, size: 16, color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            val,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color, letterSpacing: -0.4),
          ),
        ],
      ),
    );
  }

  // ================= 2. TAB EMPLOI DU TEMPS =================
  Widget _buildTimetableTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: InteractiveTimetable(
        user: widget.user,
        onSessionTap: (session) => _openRollCall(session),
      ),
    );
  }

  // ================= 3. TAB RÉCLAMATIONS (RF-24, RF-25, RF-26) =================
  Widget _buildClaimsReviewTab() {
    return RefreshIndicator(
      onRefresh: _loadTeacherData,
      child: _claims.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.thumb_up_alt_rounded, size: 52, color: AppTheme.present),
                  SizedBox(height: 12),
                  Text('Toutes les réclamations sont traitées', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
            ),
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
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppTheme.primaryLight,
                child: Text(
                  cl.studentName.isNotEmpty ? cl.studentName[0] : 'E',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cl.studentName,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                    ),
                    Text('${cl.className} • ${cl.courseName}', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
              KlassStatusBadge(status: cl.status),
            ],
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
                const Text('Motif invoqué par l\'étudiant :', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                const SizedBox(height: 4),
                Text(cl.reason, style: const TextStyle(fontSize: 13, height: 1.3)),
              ],
            ),
          ),

          if (cl.proofDocumentUrl != null && cl.proofDocumentUrl!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: const [
                Icon(Icons.attachment_rounded, size: 16, color: AppTheme.primary),
                SizedBox(width: 6),
                Text(
                  'Pièce justificative jointe (Stockée sur Supabase)',
                  style: TextStyle(fontSize: 12, color: AppTheme.primary, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],

          // Actions Enseignant (RF-25, RF-26)
          if (cl.isPendingTeacher) ...[
            const SizedBox(height: 14),
            const Divider(height: 1, color: AppTheme.borderSubtle),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.present,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text('Accepter (Justifié)', style: TextStyle(fontSize: 11)),
                    onPressed: () => _handleReview(cl, 'APPROVE'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.absent,
                      side: const BorderSide(color: AppTheme.absent),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: const Text('Refuser', style: TextStyle(fontSize: 11)),
                    onPressed: () => _handleReview(cl, 'REJECT'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.excused,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    icon: const Icon(Icons.forward_rounded, size: 16),
                    label: const Text('Arbitrage Dir.', style: TextStyle(fontSize: 11)),
                    onPressed: () => _handleReview(cl, 'ESCALATE'),
                  ),
                ),
              ],
            ),
          ] else ...[
            if (cl.teacherComment != null && cl.teacherComment!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Votre avis motivé : ${cl.teacherComment}',
                style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: AppTheme.textSecondary),
              ),
            ],
          ],
        ],
      ),
    );
  }

  void _handleReview(ClaimModel cl, String action) {
    final commentCtrl = TextEditingController(
      text: action == 'APPROVE'
          ? 'Justificatif vérifié et accepté par l\'enseignant.'
          : (action == 'REJECT' ? 'Motif irrecevable.' : 'Demande d\'arbitrage souverain à la Direction.'),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          action == 'APPROVE'
              ? 'Valider le Justificatif'
              : (action == 'REJECT' ? 'Refuser la Contestation' : 'Transférer au Directeur (RF-26)'),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Étudiant : ${cl.studentName} (${cl.courseName})'),
            const SizedBox(height: 12),
            const Text('Commentaire / Note obligatoire :', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TextField(
              controller: commentCtrl,
              maxLines: 2,
              decoration: const InputDecoration(hintText: 'Saisissez votre avis...'),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text('Annuler'),
            onPressed: () => Navigator.pop(ctx),
          ),
          ElevatedButton(
            child: const Text('Confirmer'),
            onPressed: () async {
              Navigator.pop(ctx);
              await SupabaseService().teacherReviewClaim(
                claimId: cl.id,
                action: action,
                comment: commentCtrl.text.trim(),
                teacherId: widget.user.id,
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Réclamation traitée avec succès ($action).'),
                    backgroundColor: AppTheme.present,
                  ),
                );
                _loadTeacherData();
              }
            },
          ),
        ],
      ),
    );
  }
}
