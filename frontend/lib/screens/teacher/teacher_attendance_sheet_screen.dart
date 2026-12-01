import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/session_model.dart';
import '../../models/attendance_model.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/klass_status_badge.dart';

class TeacherAttendanceSheetScreen extends StatefulWidget {
  final UserModel user;
  final SessionModel session;

  const TeacherAttendanceSheetScreen({
    super.key,
    required this.user,
    required this.session,
  });

  @override
  State<TeacherAttendanceSheetScreen> createState() => _TeacherAttendanceSheetScreenState();
}

class _TeacherAttendanceSheetScreenState extends State<TeacherAttendanceSheetScreen> {
  bool _isLoading = true;
  bool _isSaving = false;
  late SessionModel _session;
  List<StudentAttendanceItem> _students = [];
  bool _isValidated = false;

  @override
  void initState() {
    super.initState();
    _session = widget.session;
    _loadSheet();
  }

  Future<void> _loadSheet() async {
    setState(() => _isLoading = true);
    final data = await SupabaseService().getSessionAttendanceSheet(_session.id);
    if (mounted) {
      setState(() {
        _session = data['session'] as SessionModel;
        _students = data['students'] as List<StudentAttendanceItem>;
        _isValidated = data['isValidated'] as bool;
        _isLoading = false;
      });
    }
  }

  void _markAllPresent() {
    setState(() {
      for (var s in _students) {
        s.status = 'PRESENT';
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tous les étudiants marqués Présents.'),
        duration: Duration(milliseconds: 1500),
      ),
    );
  }

  Future<void> _handleStatusChange(StudentAttendanceItem std, String newStatus) async {
    // Si la feuille était déjà clôturée, exiger un motif obligatoire (RF-21, RF-23, RG-04)
    if (_isValidated) {
      final motifCtrl = TextEditingController();
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Modification sur Appel Clôturé'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Étudiant : ${std.studentName}'),
              const SizedBox(height: 10),
              const Text(
                'L\'appel est déjà validé. Conformément à la règle RG-04, tout changement exige un motif obligatoire pour l\'audit :',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: motifCtrl,
                decoration: const InputDecoration(
                  labelText: 'Motif de correction obligatoire',
                  hintText: 'ex: Arrivé après passage au tableau...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('Annuler'),
              onPressed: () => Navigator.pop(ctx, false),
            ),
            ElevatedButton(
              child: const Text('Confirmer la Correction'),
              onPressed: () {
                if (motifCtrl.text.trim().isNotEmpty) {
                  std.notes = motifCtrl.text.trim();
                  Navigator.pop(ctx, true);
                }
              },
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    setState(() => std.status = newStatus);
  }

  Future<void> _validateAndLockRollCall() async {
    final presentCount = _students.where((s) => s.status == 'PRESENT' || s.status == 'LATE').length;
    final absentCount = _students.where((s) => s.status == 'ABSENT').length;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: const [
            Icon(Icons.verified_rounded, color: AppTheme.present),
            SizedBox(width: 8),
            Text('Clôturer l\'Appel Officiel'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cours : ${_session.courseName}', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('Classe : ${_session.className} (${_session.room})', style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 14),
            Row(
              children: [
                KlassStatusBadge(status: 'PRESENT', compact: true),
                const SizedBox(width: 8),
                Text('$presentCount étudiants', style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                KlassStatusBadge(status: 'ABSENT', compact: true),
                const SizedBox(width: 8),
                Text('$absentCount étudiants', style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.borderSubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'La feuille sera verrouillée et inscrite au Journal d\'Audit Supabase. Les étudiants absents recevront une notification.',
                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary, height: 1.3),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text('Annuler'),
            onPressed: () => Navigator.pop(ctx, false),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.present),
            child: const Text('Confirmer & Clôturer'),
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isSaving = true);
    await SupabaseService().validateSessionAttendance(_session.id, _students, widget.user.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Appel officiellement validé, audité et verrouillé !'),
          backgroundColor: AppTheme.present,
        ),
      );
      Navigator.pop(context, true);
    }
  }

  void _exportAttendanceList() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.download_rounded, color: AppTheme.primary),
            SizedBox(width: 8),
            Text('Exporter la Feuille d\'Appel'),
          ],
        ),
        content: const Text(
          'Génération du rapport d\'assiduité au format PDF officiel ou tableur CSV conforme aux normes académiques.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fermer'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.picture_as_pdf_rounded, size: 16),
            label: const Text('Télécharger PDF'),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Feuille d\'appel exportée au format PDF avec succès.')),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int presentCnt = _students.where((s) => s.status == 'PRESENT').length;
    int absentCnt = _students.where((s) => s.status == 'ABSENT').length;
    int lateCnt = _students.where((s) => s.status == 'LATE').length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_session.courseName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            Text(
              '${_session.className} • ${_session.room} • ${_session.timeRange}',
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share_rounded),
            onPressed: _exportAttendanceList,
            tooltip: 'Exporter PDF/CSV (RF-28)',
          ),
          if (_isValidated)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(child: KlassStatusBadge(status: 'COMPLETED', compact: true)),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Bandeau KPIs
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(bottom: BorderSide(color: AppTheme.border)),
                  ),
                  child: Row(
                    children: [
                      _buildChipCounter('Présents', '$presentCnt', AppTheme.present, AppTheme.presentBg),
                      const SizedBox(width: 8),
                      _buildChipCounter('Absents', '$absentCnt', AppTheme.absent, AppTheme.absentBg),
                      const SizedBox(width: 8),
                      _buildChipCounter('Retards', '$lateCnt', AppTheme.lateColor, AppTheme.lateBg),
                      const Spacer(),

                      // Bouton Tous Présents en 1 clic (RF-20)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          side: const BorderSide(color: AppTheme.primary),
                        ),
                        icon: const Icon(Icons.done_all_rounded, size: 16),
                        label: const Text('Tous Présents', style: TextStyle(fontSize: 12)),
                        onPressed: _markAllPresent,
                      ),
                    ],
                  ),
                ),

                // Liste des étudiants
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _students.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final std = _students[index];
                      return _buildStudentRollCard(std);
                    },
                  ),
                ),

                // Bouton Inférieur de validation
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: const Border(top: BorderSide(color: AppTheme.border)),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isValidated ? AppTheme.surfaceDark : AppTheme.present,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      icon: const Icon(Icons.verified_rounded, size: 20),
                      label: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : Text(_isValidated ? 'Enregistrer Corrections' : 'Valider & Clôturer l\'Appel'),
                      onPressed: _isSaving ? null : _validateAndLockRollCall,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildChipCounter(String label, String val, Color fg, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label : ', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: fg)),
          Text(val, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: fg)),
        ],
      ),
    );
  }

  Widget _buildStudentRollCard(StudentAttendanceItem std) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: std.status == 'ABSENT'
              ? AppTheme.absent.withValues(alpha: 0.35)
              : AppTheme.border,
        ),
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
                  std.studentName.isNotEmpty ? std.studentName[0] : 'E',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      std.studentName,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                    ),
                    Text(std.studentEmail, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Toggles Rapides P, A, R, D
          Row(
            children: [
              _buildToggleChip(std, 'PRESENT', 'Présent', AppTheme.present, AppTheme.presentBg, Icons.check_circle_rounded),
              const SizedBox(width: 6),
              _buildToggleChip(std, 'ABSENT', 'Absent', AppTheme.absent, AppTheme.absentBg, Icons.cancel_rounded),
              const SizedBox(width: 6),
              _buildToggleChip(std, 'LATE', 'Retard', AppTheme.lateColor, AppTheme.lateBg, Icons.schedule_rounded),
              const SizedBox(width: 6),
              _buildToggleChip(std, 'EXCUSED', 'Dispensé', AppTheme.excused, AppTheme.excusedBg, Icons.verified_rounded),
            ],
          ),

          if (std.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Motif / Note : ${std.notes}',
              style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: AppTheme.textSecondary),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildToggleChip(
    StudentAttendanceItem std,
    String keyStatus,
    String label,
    Color activeColor,
    Color activeBg,
    IconData icon,
  ) {
    final isSelected = std.status == keyStatus;
    return Expanded(
      child: InkWell(
        onTap: () => _handleStatusChange(std, keyStatus),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? activeBg : AppTheme.borderSubtle,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? activeColor : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 13, color: isSelected ? activeColor : AppTheme.textMuted),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? activeColor : AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
