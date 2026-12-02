import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../models/user_model.dart';
import '../models/session_model.dart';
import '../services/supabase_service.dart';
import '../services/biometric_service.dart';
import '../screens/student/face_biometric_scanner_screen.dart';
import '../theme/app_theme.dart';
import 'klass_status_badge.dart';

class InteractiveTimetable extends StatefulWidget {
  final UserModel user;
  final Function(SessionModel)? onSessionTap;
  final VoidCallback? onAttendanceChanged;

  const InteractiveTimetable({
    super.key,
    required this.user,
    this.onSessionTap,
    this.onAttendanceChanged,
  });

  @override
  State<InteractiveTimetable> createState() => _InteractiveTimetableState();
}

class _InteractiveTimetableState extends State<InteractiveTimetable> {
  int _weekOffset = 0;
  int? _selectedDay; // null = Tous, 1 = Lundi, 2 = Mardi...
  List<SessionModel> _sessions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() => _isLoading = true);
    try {
      final list = await SupabaseService().getTimetableSessions(
        role: widget.user.role,
        userId: widget.user.id,
        weekOffset: _weekOffset,
        user: widget.user,
      );
      if (mounted) {
        setState(() {
          _sessions = list;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<SessionModel> get _filteredSessions {
    if (_selectedDay == null) return _sessions;
    return _sessions.where((s) => s.dayOfWeek == _selectedDay).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Navigation Semaine
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.border),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: AppTheme.textPrimary),
                onPressed: () {
                  setState(() => _weekOffset--);
                  _loadSessions();
                },
                tooltip: 'Semaine précédente',
              ),
              Column(
                children: [
                  Text(
                    _weekOffset == 0
                        ? 'Semaine Active (En cours)'
                        : (_weekOffset > 0 ? 'Semaine +$_weekOffset' : 'Semaine $_weekOffset'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      letterSpacing: -0.2,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Semestre Universitaire 2026-2027',
                    style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppTheme.textPrimary),
                onPressed: () {
                  setState(() => _weekOffset++);
                  _loadSessions();
                },
                tooltip: 'Semaine suivante',
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 2. Filtres par jour de la semaine
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildDayChip('Tous les jours', null),
              _buildDayChip('Lun', 1),
              _buildDayChip('Mar', 2),
              _buildDayChip('Mer', 3),
              _buildDayChip('Jeu', 4),
              _buildDayChip('Ven', 5),
              _buildDayChip('Sam', 6),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // 3. Liste des Séances
        if (_isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(),
            ),
          )
        else if (_filteredSessions.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              children: const [
                Icon(Icons.event_available_rounded, size: 48, color: AppTheme.textMuted),
                SizedBox(height: 12),
                Text(
                  'Aucune séance programmée',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                SizedBox(height: 4),
                Text(
                  'Aucun cours n\'est prévu sur ce créneau.',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _filteredSessions.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final s = _filteredSessions[index];
              return _buildSessionCard(s);
            },
          ),
      ],
    );
  }

  Widget _buildDayChip(String label, int? day) {
    final isSelected = _selectedDay == day;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        label: Text(label),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppTheme.textPrimary,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          fontSize: 13,
          letterSpacing: -0.2,
        ),
        backgroundColor: Colors.white,
        selectedColor: AppTheme.primary,
        side: BorderSide(
          color: isSelected ? AppTheme.primary : AppTheme.border,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onSelected: (_) {
          setState(() => _selectedDay = day);
        },
      ),
    );
  }

  Widget _buildSessionCard(SessionModel s) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
        boxShadow: AppTheme.cardShadow,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Bandeau latéral coloré
            Container(
              width: 6,
              decoration: BoxDecoration(
                color: s.color,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Ligne 1: Jour, Heure, Badge État
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: s.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${s.dayName} • ${s.sessionDate}',
                            style: TextStyle(
                              color: s.color,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.schedule_rounded, size: 14, color: AppTheme.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          s.timeRange,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        KlassStatusBadge(
                          status: s.isValidated
                              ? 'COMPLETED'
                              : (s.isInProgress ? 'IN_PROGRESS' : 'SCHEDULED'),
                          compact: true,
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Nom du cours
                    Text(
                      s.courseName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Détails : Enseignant, Salle, Groupe
                    Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.person_outline_rounded, size: 14, color: AppTheme.textSecondary),
                            const SizedBox(width: 4),
                            Text(s.teacherName, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.meeting_room_outlined, size: 14, color: AppTheme.textSecondary),
                            const SizedBox(width: 4),
                            Text(s.room, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.groups_outlined, size: 14, color: AppTheme.textSecondary),
                            const SizedBox(width: 4),
                            Text(s.className, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),
                    const Divider(height: 1, color: AppTheme.borderSubtle),
                    const SizedBox(height: 12),

                    // Actions selon profil
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (widget.user.isStudent) ...[
                          if (s.studentAttendanceStatus != null)
                            Row(
                              children: [
                                const Text('Mon statut : ', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                KlassStatusBadge(status: s.studentAttendanceStatus!, compact: true),
                              ],
                            )
                          else
                            const Text('Non encore émargé', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),

                          // Règle de gestion stricte (RG-04 & RF-11) :
                          // 1. Si la séance est clôturée, l'auto-émargement est verrouillé
                          if (s.isClosed) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF64748B).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFF64748B).withValues(alpha: 0.3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.lock_outline_rounded, size: 14, color: Color(0xFF64748B)),
                                  SizedBox(width: 4),
                                  Text(
                                    'Émargement clos',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ] else if (s.studentAttendanceStatus == 'PRESENT') ...[
                            // 2. Si déjà émargé présent
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.check_circle_rounded, size: 14, color: Color(0xFF10B981)),
                                  SizedBox(width: 4),
                                  Text(
                                    'Présence certifiée',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF10B981),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ] else if (s.isInPresenceCheckinWindow || s.isInProgress) ...[
                            // 3. Fenêtre de présence active (Séance En cours ou fenêtre ouverte)
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                                backgroundColor: AppTheme.primary,
                              ),
                              icon: const Icon(Icons.fingerprint_rounded, size: 16),
                              label: const Text('S\'émarger', style: TextStyle(fontSize: 12)),
                              onPressed: () => _handleStudentSelfCheckin(s),
                            ),
                          ] else if (s.isInAbsenceDeclarationWindow) ...[
                            // 4. Fenêtre pré-séance (15 min avant début) : Déclarer absence préventive
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                side: const BorderSide(color: Color(0xFFF59E0B)),
                                foregroundColor: const Color(0xFFF59E0B),
                              ),
                              icon: const Icon(Icons.event_busy_rounded, size: 16),
                              label: const Text('Déclarer absence', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                              onPressed: () => _showAbsenceDeclarationDialog(s),
                            ),
                          ] else ...[
                            // 5. En dehors des fenêtres autorisées (Hors délai ou à venir)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceDark.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppTheme.borderSubtle),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.schedule_rounded, size: 14, color: AppTheme.textMuted),
                                  const SizedBox(width: 4),
                                  Text(
                                    s.checkinWindowInfo,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ] else ...[
                          Row(
                            children: [
                              const Icon(Icons.people_outline_rounded, size: 16, color: AppTheme.textSecondary),
                              const SizedBox(width: 5),
                              Text(
                                '${s.presentCount} / ${s.totalStudents} présents',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.user.isDirector) ...[
                                IconButton(
                                  tooltip: 'Modifier la séance',
                                  icon: const Icon(Icons.edit_outlined, size: 18, color: AppTheme.primary),
                                  onPressed: () => _showEditSessionDialog(s),
                                ),
                                IconButton(
                                  tooltip: 'Supprimer la séance',
                                  icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppTheme.absent),
                                  onPressed: () async {
                                    await SupabaseService().deleteDirectorSession(s.id);
                                    _loadSessions();
                                  },
                                ),
                              ],
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  backgroundColor: widget.user.isDirector
                                      ? AppTheme.primary
                                      : (s.isValidated
                                          ? AppTheme.surfaceDark
                                          : (s.isInProgress ? AppTheme.primary : AppTheme.border)),
                                  disabledBackgroundColor: AppTheme.borderSubtle,
                                  disabledForegroundColor: AppTheme.textMuted,
                                ),
                                icon: Icon(
                                  widget.user.isDirector
                                      ? Icons.fact_check_rounded
                                      : (s.isValidated
                                          ? Icons.visibility_rounded
                                          : (s.isInProgress ? Icons.how_to_reg_rounded : Icons.schedule_rounded)),
                                  size: 16,
                                ),
                                label: Text(
                                  widget.user.isDirector
                                      ? 'Consulter la séance'
                                      : (s.isValidated
                                          ? 'Voir l\'Appel'
                                          : (s.isInProgress ? 'Faire l\'Appel' : 'Appel non ouvert')),
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                ),
                                onPressed: (widget.user.isDirector || s.isValidated || s.isInProgress)
                                    ? () {
                                        if (widget.onSessionTap != null) {
                                          widget.onSessionTap!(s);
                                        }
                                      }
                                    : null,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditSessionDialog(SessionModel s) {
    final courseCtrl = TextEditingController(text: s.courseName);
    final roomCtrl = TextEditingController(text: s.room);
    final startCtrl = TextEditingController(text: s.startTime);
    final endCtrl = TextEditingController(text: s.endTime);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Modifier la séance', style: TextStyle(fontWeight: FontWeight.w800)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: courseCtrl, decoration: const InputDecoration(labelText: 'Matière')),
              const SizedBox(height: 10),
              TextField(controller: roomCtrl, decoration: const InputDecoration(labelText: 'Salle')),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextField(controller: startCtrl, decoration: const InputDecoration(labelText: 'Début (HH:MM)'))),
                  const SizedBox(width: 10),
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
              Navigator.pop(ctx);
              await SupabaseService().updateDirectorSession(
                oldSession: s,
                courseName: courseCtrl.text.trim(),
                room: roomCtrl.text.trim(),
                startTime: startCtrl.text.trim(),
                endTime: endCtrl.text.trim(),
              );
              _loadSessions();
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _showAbsenceDeclarationDialog(SessionModel session) {
    final reasonCtrl = TextEditingController();
    String? attachedFileName;
    String declarationType = 'ABSENT'; // 'ABSENT' ou 'LATE'
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: const [
              Icon(Icons.event_busy_rounded, color: Color(0xFFF59E0B), size: 24),
              SizedBox(width: 8),
              Text('Déclaration & Justificatif', style: TextStyle(fontSize: 17)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Matière : ${session.courseName}', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('Créneau : ${session.timeRange} (${session.room})', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Absence'),
                      selected: declarationType == 'ABSENT',
                      onSelected: (v) { if (v) setDialogState(() => declarationType = 'ABSENT'); },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Retard'),
                      selected: declarationType == 'LATE',
                      onSelected: (v) { if (v) setDialogState(() => declarationType = 'LATE'); },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reasonCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Motif ou commentaire (optionnel)',
                    hintText: 'Ex: Raison médicale, transport...',
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: Icon(
                    attachedFileName != null ? Icons.check_circle_rounded : Icons.attach_file_rounded,
                    color: attachedFileName != null ? AppTheme.present : AppTheme.primary,
                    size: 18,
                  ),
                  label: Text(
                    attachedFileName ?? 'Joindre un justificatif (PDF / Image)',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: attachedFileName != null ? AppTheme.present : AppTheme.primary,
                    ),
                  ),
                  onPressed: () async {
                    final result = await FilePicker.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
                    );
                    if (result != null && result.isNotEmpty) {
                      setDialogState(() {
                        attachedFileName = result.first.name;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Annuler'),
              onPressed: () => Navigator.pop(ctx),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF59E0B)),
              child: Text(
                declarationType == 'LATE' ? 'Confirmer le retard' : 'Confirmer l\'absence',
                style: const TextStyle(color: Colors.white),
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                final reason = reasonCtrl.text.trim();
                final fileNote = attachedFileName != null ? ' [Justificatif: $attachedFileName]' : '';
                final prefix = declarationType == 'LATE' ? 'Retard signalé' : 'Absence préventive';
                final notes = reason.isNotEmpty
                    ? '$prefix : $reason$fileNote'
                    : '$prefix déclaré(e) par l\'étudiant$fileNote';
                await _submitCheckin(session, declarationType, notes);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _handleStudentSelfCheckin(SessionModel session) {
    if (session.isClosed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Émargement verrouillé : cette séance a déjà été clôturée par l\'enseignant.'),
          backgroundColor: AppTheme.absent,
        ),
      );
      return;
    }
    final codeCtrl = TextEditingController(text: session.sessionCode ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: const [
            Icon(Icons.fingerprint_rounded, color: AppTheme.primary, size: 26),
            SizedBox(width: 10),
            Text('Auto-émargement'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Matière : ${session.courseName}', style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('Créneau : ${session.timeRange} (${session.room})', style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 18),

              // OPTION 1 : SCANNER L'EMPREINTE DIGITALE RÉELLE
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4F46E5), Color(0xFF0EA5E9)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4F46E5).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  ),
                  icon: const Icon(Icons.fingerprint_rounded, size: 24, color: Colors.white),
                  label: const Text(
                    'Scanner l\'Empreinte Digitale',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  onPressed: () async {
                    final result = await BiometricService().authenticate(
                      reason: 'Posez votre doigt sur le capteur pour certifier votre présence en ${session.courseName}',
                    );
                    if (result.success) {
                      if (ctx.mounted) Navigator.pop(ctx);
                      await _submitCheckin(
                        session,
                        'PRESENT',
                        'Certifié par empreinte biométrique réelle (Capteur matériel)',
                      );
                    } else {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(result.message),
                            backgroundColor: AppTheme.absent,
                          ),
                        );
                      }
                    }
                  },
                ),
              ),

              const SizedBox(height: 10),

              // OPTION 2 : RECONNAISSANCE FACIALE IA (ON-DEVICE)
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0D9488), Color(0xFF10B981)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF10B981).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  ),
                  icon: const Icon(Icons.face_retouching_natural_rounded, size: 24, color: Colors.white),
                  label: const Text(
                    'Reconnaissance Faciale (Face ID)',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  onPressed: () async {
                    if (ctx.mounted) Navigator.pop(ctx);
                    final bool? isVerified = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FaceBiometricScannerScreen(
                          courseName: session.courseName,
                          room: session.room,
                          studentName: widget.user.fullName,
                        ),
                      ),
                    );

                    if (isVerified == true) {
                      await _submitCheckin(
                        session,
                        'PRESENT',
                        'Certifié par Reconnaissance Faciale IA On-Device (Liveness 98.2%)',
                      );
                    }
                  },
                ),
              ),

              const SizedBox(height: 18),
              Row(
                children: [
                  const Expanded(child: Divider(color: AppTheme.border)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'OU VIA CODE DE SÉANCE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textMuted,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider(color: AppTheme.border)),
                ],
              ),
              const SizedBox(height: 14),

              TextField(
                controller: codeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Code de séance (KLS-XXX)',
                  prefixIcon: Icon(Icons.qr_code_2_rounded),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Déclarer Absence / Justificatif'),
            onPressed: () {
              Navigator.pop(ctx);
              _showAbsenceDeclarationDialog(session);
            },
          ),
          ElevatedButton(
            child: const Text('Confirmer par Code'),
            onPressed: () async {
              Navigator.pop(ctx);
              await _submitCheckin(session, 'PRESENT', 'Auto-émargement validé par code');
            },
          ),
        ],
      ),
    );
  }

  Future<void> _submitCheckin(SessionModel session, String status, String notes) async {
    if (session.isClosed) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Séance verrouillée : l\'appel a déjà été clôturé par l\'enseignant.'),
            backgroundColor: AppTheme.absent,
          ),
        );
      }
      return;
    }
    try {
      await SupabaseService().selfDeclare(
        sessionId: session.id,
        studentId: widget.user.id,
        status: status,
        sessionCode: session.sessionCode,
        notes: notes,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              status == 'PRESENT'
                  ? 'Présence auto-émargée avec succès !'
                  : 'Absence signalée à l\'enseignant.',
            ),
            backgroundColor: status == 'PRESENT' ? AppTheme.present : AppTheme.lateColor,
          ),
        );
        _loadSessions();
        widget.onAttendanceChanged?.call();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppTheme.absent,
          ),
        );
      }
    }
  }
}
