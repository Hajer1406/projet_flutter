import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/user_model.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../screens/auth/login_screen.dart';
import 'klass_notifications_sheet.dart';

class KlassHeader extends StatefulWidget {
  final UserModel user;
  final VoidCallback? onRefresh;

  const KlassHeader({
    super.key,
    required this.user,
    this.onRefresh,
  });

  @override
  State<KlassHeader> createState() => _KlassHeaderState();
}

class _KlassHeaderState extends State<KlassHeader> {
  int _unreadCount = 0;
  late UserModel _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _checkNotifications();
  }

  @override
  void didUpdateWidget(covariant KlassHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user) {
      _currentUser = widget.user;
    }
  }

  Future<void> _checkNotifications() async {
    final list = await SupabaseService().getNotifications(_currentUser.id);
    if (mounted) {
      setState(() {
        _unreadCount = list.where((n) => !n.read).length;
      });
    }
  }

  void _showProfileDialog() {
    final nameCtrl = TextEditingController(text: _currentUser.fullName);
    final phoneCtrl = TextEditingController(text: _currentUser.phone ?? '');
    final deptCtrl = TextEditingController(
      text: _currentUser.isDirector
          ? 'Direction Générale (Tous Départements)'
          : (_currentUser.department ?? 'Technologies de l\'Informatique'),
    );
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.manage_accounts_rounded, color: AppTheme.primary, size: 22),
              ),
              const SizedBox(width: 12),
              const Text(
                'Mon Profil',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.3),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar Card
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 38,
                        backgroundColor: AppTheme.primaryLight,
                        backgroundImage: _currentUser.avatarUrl != null
                            ? NetworkImage(_currentUser.avatarUrl!)
                            : null,
                        child: _currentUser.avatarUrl == null
                            ? Text(
                                _currentUser.fullName.isNotEmpty ? _currentUser.fullName[0].toUpperCase() : 'U',
                                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.primary),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppTheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check, size: 14, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Badge Rôle & Email
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: _currentUser.isDirector
                              ? AppTheme.excusedBg
                              : (_currentUser.isTeacher ? AppTheme.primaryLight : AppTheme.presentBg),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _currentUser.isDirector
                              ? 'Direction Générale'
                              : (_currentUser.isTeacher ? 'Enseignant' : 'Étudiant • ${_currentUser.className ?? "ISETN"}'),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: _currentUser.isDirector
                                ? AppTheme.excusedText
                                : (_currentUser.isTeacher ? AppTheme.primary : AppTheme.presentText),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _currentUser.email,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Divider(height: 1, color: AppTheme.borderSubtle),
                const SizedBox(height: 16),

                // Champ Nom & Prénom
                const Text('Nom & Prénom', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                const SizedBox(height: 6),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 14),

                // Champ Téléphone
                const Text('Numéro de Téléphone', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                const SizedBox(height: 6),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s]')),
                  ],
                  decoration: InputDecoration(
                    hintText: '+216 XX XXX XXX',
                    prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 14),

                // Champ Département (lecture seule)
                const Text('Département Académique', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  decoration: BoxDecoration(
                    color: AppTheme.borderSubtle.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.apartment_rounded, size: 20, color: AppTheme.textSecondary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          deptCtrl.text,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                      const Icon(Icons.lock_outline_rounded, size: 16, color: AppTheme.textMuted),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 42),
                    foregroundColor: AppTheme.absent,
                    side: BorderSide(color: AppTheme.absent.withValues(alpha: 0.4)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.delete_forever_rounded, size: 18),
                  label: const Text('Supprimer mon compte', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (confirmCtx) => AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        title: const Text('Confirmer la suppression', style: TextStyle(fontWeight: FontWeight.w800)),
                        content: const Text(
                          'Voulez-vous vraiment supprimer votre compte ? Cette action est irréversible.',
                          style: TextStyle(fontSize: 13),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(confirmCtx),
                            child: const Text('Annuler'),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.absent),
                            onPressed: () async {
                              Navigator.pop(confirmCtx);
                              Navigator.pop(ctx);
                              await SupabaseService().deleteCurrentAccount();
                              if (mounted) {
                                Navigator.of(this.context).pushAndRemoveUntil(
                                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                                  (route) => false,
                                );
                              }
                            },
                            child: const Text('Supprimer', style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Fermer', style: TextStyle(color: AppTheme.textSecondary)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: isSaving
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.save_rounded, size: 16),
              label: const Text('Sauvegarder'),
              onPressed: isSaving
                  ? null
                  : () async {
                      final newName = nameCtrl.text.trim();
                      final newPhone = phoneCtrl.text.trim();
                      final newDept = deptCtrl.text.trim();

                      if (newName.isEmpty) return;

                      setDialogState(() => isSaving = true);
                      try {
                        await SupabaseService().updateUserProfile(
                          userId: _currentUser.id,
                          fullName: newName,
                          phone: newPhone.isNotEmpty ? newPhone : null,
                          department: newDept.isNotEmpty ? newDept : null,
                        );

                        if (mounted && context.mounted) {
                          setState(() {
                            _currentUser = UserModel(
                              id: _currentUser.id,
                              email: _currentUser.email,
                              fullName: newName,
                              role: _currentUser.role,
                              avatarUrl: _currentUser.avatarUrl,
                              phone: newPhone.isNotEmpty ? newPhone : null,
                              department: newDept.isNotEmpty ? newDept : null,
                              className: _currentUser.className,
                              classGroupId: _currentUser.classGroupId,
                            );
                          });

                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Profil mis à jour avec succès.'),
                              backgroundColor: AppTheme.present,
                            ),
                          );
                          if (widget.onRefresh != null) {
                            widget.onRefresh!();
                          }
                        }
                      } catch (e) {
                        setDialogState(() => isSaving = false);
                        if (mounted && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Erreur de mise à jour: $e'),
                              backgroundColor: AppTheme.absent,
                            ),
                          );
                        }
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _currentUser;
    Color roleBadgeBg;
    Color roleBadgeFg;
    String roleName;

    if (user.isStudent) {
      roleBadgeBg = AppTheme.presentBg;
      roleBadgeFg = AppTheme.presentText;
      roleName = user.className ?? 'Étudiant';
    } else if (user.isTeacher) {
      roleBadgeBg = AppTheme.primaryLight;
      roleBadgeFg = AppTheme.primary;
      roleName = 'Professeur • ${user.department ?? "Informatique"}';
    } else {
      roleBadgeBg = AppTheme.excusedBg;
      roleBadgeFg = AppTheme.excusedText;
      roleName = 'Direction Générale';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppTheme.borderSubtle)),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            // Avatar cliquable pour voir profil
            InkWell(
              onTap: _showProfileDialog,
              borderRadius: BorderRadius.circular(30),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.primary, width: 2),
                ),
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: AppTheme.primaryLight,
                  backgroundImage: user.avatarUrl != null ? NetworkImage(user.avatarUrl!) : null,
                  child: user.avatarUrl == null
                      ? Text(
                          user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : 'U',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary),
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Nom et Rôle
            Expanded(
              child: InkWell(
                onTap: _showProfileDialog,
                borderRadius: BorderRadius.circular(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      user.fullName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: AppTheme.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: roleBadgeBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        roleName,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: roleBadgeFg,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bouton Notification avec badge dynamique
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined, size: 22, color: AppTheme.textPrimary),
                  onPressed: () async {
                    KlassNotificationsSheet.show(context, user.id);
                    _checkNotifications();
                  },
                  tooltip: 'Centre de notifications',
                ),
                if (_unreadCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppTheme.absent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),

            // Menu Déconnexion & Profil
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded, color: AppTheme.textSecondary),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              onSelected: (val) {
                if (val == 'logout') {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                } else if (val == 'profile') {
                  _showProfileDialog();
                } else if (val == 'refresh' && widget.onRefresh != null) {
                  widget.onRefresh!();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Données synchronisées avec succès.'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
              itemBuilder: (ctx) => [
                const PopupMenuItem(
                  value: 'profile',
                  child: Row(
                    children: [
                      Icon(Icons.person_outline_rounded, size: 18, color: AppTheme.primary),
                      SizedBox(width: 10),
                      Text('Mon Profil', style: TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'refresh',
                  child: Row(
                    children: [
                      Icon(Icons.sync_rounded, size: 18, color: AppTheme.textSecondary),
                      SizedBox(width: 10),
                      Text('Synchroniser les données'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout_rounded, size: 18, color: AppTheme.absent),
                      SizedBox(width: 10),
                      Text(
                        'Se déconnecter',
                        style: TextStyle(color: AppTheme.absent, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
