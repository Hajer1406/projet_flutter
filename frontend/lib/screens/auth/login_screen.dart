import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/user_model.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import '../student/student_home_screen.dart';
import '../teacher/teacher_home_screen.dart';
import '../director/director_home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _pwdCtrl  = TextEditingController();
  bool _isLoading     = false;
  bool _obscurePwd    = true; // ← afficher/masquer le mot de passe

  // ─── Navigation selon le rôle ─────────────────────────────────────────────
  void _navigateToRoleScreen(UserModel user) {
    Widget target;
    if (user.isStudent)      { target = StudentHomeScreen(user: user); }
    else if (user.isTeacher) { target = TeacherHomeScreen(user: user); }
    else                     { target = DirectorHomeScreen(user: user); }

    Navigator.pushReplacement(
      context, MaterialPageRoute(builder: (_) => target));
  }

  // ─── Connexion standard ──────────────────────────────────────────────────
  Future<void> _handleStandardLogin() async {
    if (_emailCtrl.text.trim().isEmpty || _pwdCtrl.text.trim().isEmpty) {
      _showError('Veuillez saisir votre e-mail et mot de passe.');
      return;
    }
    setState(() => _isLoading = true);
    try {
      final user = await SupabaseService()
          .login(_emailCtrl.text.trim(), _pwdCtrl.text.trim());
      if (mounted) _navigateToRoleScreen(user);
    } catch (e) {
      if (!mounted) return;
      final raw = e.toString().replaceAll('Exception: ', '');
      _showError(raw);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ─── Créer un compte ─────────────────────────────────────────────────────
  void _showRegisterDialog() {
    final regEmailCtrl = TextEditingController();
    final regPwdCtrl = TextEditingController();
    final regConfirmPwdCtrl = TextEditingController();
    final regNameCtrl = TextEditingController();
    final regPhoneCtrl = TextEditingController();
    String regRole = 'student';

    // ─── Structure officielle ISET Nabeul (Départements et Groupes) ─────────
    final Map<String, List<String>> isetDepartmentsAndClasses = {
      'Technologies de l\'Informatique (TI)': [
        'TI 11', 'TI 12', 'TI 13', 'TI 14', 'TI 15', 'TI 16',
        'DSI 21', 'DSI 22', 'DSI 23', 'DSI 31', 'DSI 32', 'DSI 33',
        'RSI 21', 'RSI 22', 'RSI 31', 'RSI 32',
        'SEM 21', 'SEM 31',
      ],
      'Génie Électrique (GE)': [
        'GE 11', 'GE 12', 'GE 13', 'GE 14', 'GE 15',
        'EI 21', 'EI 22', 'EI 31',
        'AII 21', 'AII 22', 'AII 31',
        'ELNI 21', 'ELNI 31',
        'MSEM 1', 'MSEM 2',
      ],
      'Génie Mécanique (GM)': [
        'GM 11', 'GM 12', 'GM 13', 'GM 14', 'GM 15', 'GM 16',
        'CFM 21', 'CFM 22', 'CFM 23', 'CFM 31', 'CFM 32',
        'MI 21', 'MI 31',
        'EN 21', 'EN 31',
        'MDA 31',
      ],
      'Génie Civil (GC)': [
        'GC 11', 'GC 12', 'GC 13', 'GC 14', 'GC 15',
        'BAT 21', 'BAT 22', 'BAT 31', 'BAT 32',
        'TP 21', 'TP 31',
        'TOPO 21', 'TOPO 31',
      ],
      'Sciences Économiques & Gestion (SEG)': [
        'SEG 11', 'SEG 12', 'SEG 13', 'SEG 14', 'SEG 15', 'SEG 16', 'SEG 17',
        'AASEG 11', 'AASEG 12',
        'AATCF 21', 'AATCF 22', 'AATCF 31', 'AATCF 32',
        'AAMIN 21', 'AAMIN 31',
        'AAQHSE 21', 'AAQHSE 31',
        'AADM 21', 'AADM 31',
      ],
    };

    String? regDept;
    String? regClass;
    String regSubGroup = 'Grp A';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Row(children: const [
            Icon(Icons.person_add_rounded, color: AppTheme.primary, size: 24),
            SizedBox(width: 10),
            Text('Créer un compte',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          ]),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: regNameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nom et Prénom',
                    prefixIcon: const Icon(Icons.badge_outlined, size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: regEmailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Adresse e-mail académique',
                    prefixIcon: const Icon(Icons.alternate_email_rounded, size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: regPhoneCtrl,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s]')),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Numéro de téléphone',
                    hintText: '+216 XX XXX XXX',
                    prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 12),

                // Sélection du Département officiel
                DropdownButtonFormField<String>(
                  value: regDept,
                  isExpanded: true,
                  hint: const Text('Sélectionner un département', style: TextStyle(fontSize: 13)),
                  decoration: InputDecoration(
                    labelText: 'Département (ISET Nabeul)',
                    prefixIcon: const Icon(Icons.account_balance_outlined, size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  items: isetDepartmentsAndClasses.keys.map((d) {
                    return DropdownMenuItem(
                      value: d,
                      child: Text(d, style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() {
                        regDept = val;
                        regClass = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),

                // Sélection de la Classe / Groupe (dynamique selon le département)
                if (regRole == 'student') ...[
                  DropdownButtonFormField<String>(
                    value: (regDept != null && isetDepartmentsAndClasses[regDept]?.contains(regClass) == true)
                        ? regClass
                        : null,
                    isExpanded: true,
                    hint: const Text('Sélectionner une classe', style: TextStyle(fontSize: 13)),
                    decoration: InputDecoration(
                      labelText: 'Classe / Groupe',
                      prefixIcon: const Icon(Icons.groups_outlined, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    items: (regDept != null ? (isetDepartmentsAndClasses[regDept] ?? []) : <String>[]).map((c) {
                      return DropdownMenuItem(
                        value: c,
                        child: Text(c, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => regClass = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: regSubGroup,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Sous-groupe TP / TD',
                      prefixIcon: const Icon(Icons.group_work_outlined, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Grp A', child: Text('Groupe A (Grp A)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold))),
                      DropdownMenuItem(value: 'Grp B', child: Text('Groupe B (Grp B)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold))),
                    ],
                    onChanged: (val) {
                      if (val != null) setDialogState(() => regSubGroup = val);
                    },
                  ),
                  const SizedBox(height: 12),
                ],

                TextField(
                  controller: regPwdCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Mot de passe (min 6 caractères)',
                    prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: regConfirmPwdCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Confirmer le mot de passe',
                    prefixIcon: const Icon(Icons.lock_rounded, size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Profil institutionnel :', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Étudiant'),
                      selected: regRole == 'student',
                      onSelected: (val) {
                        if (val) setDialogState(() => regRole = 'student');
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Enseignant'),
                      selected: regRole == 'teacher',
                      onSelected: (val) {
                        if (val) setDialogState(() => regRole = 'teacher');
                      },
                    ),
                  ],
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
              child: const Text('S\'inscrire'),
              onPressed: () async {
                if (regEmailCtrl.text.trim().isEmpty ||
                    regPwdCtrl.text.trim().isEmpty ||
                    regNameCtrl.text.trim().isEmpty) {
                  _showError('Veuillez remplir votre nom, e-mail et mot de passe.');
                  return;
                }
                if (regDept == null) {
                  _showError('Veuillez sélectionner votre département.');
                  return;
                }
                if (regRole == 'student' && regClass == null) {
                  _showError('Veuillez sélectionner votre classe.');
                  return;
                }
                if (regPwdCtrl.text.trim().length < 6) {
                  _showError('Le mot de passe doit comporter au moins 6 caractères.');
                  return;
                }
                if (regPwdCtrl.text.trim() != regConfirmPwdCtrl.text.trim()) {
                  _showError('Les deux mots de passe ne correspondent pas.');
                  return;
                }
                Navigator.pop(ctx);
                setState(() => _isLoading = true);
                try {
                  final newUser = await SupabaseService().register(
                    email: regEmailCtrl.text.trim(),
                    password: regPwdCtrl.text.trim(),
                    fullName: regNameCtrl.text.trim(),
                    phone: regPhoneCtrl.text.trim().isNotEmpty ? regPhoneCtrl.text.trim() : null,
                    department: regDept,
                    className: regRole == 'student' ? regClass : null,
                    subGroup: regRole == 'student' ? regSubGroup : null,
                    role: regRole,
                  );
                  if (mounted && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Compte créé avec succès ! Bienvenue.'),
                        backgroundColor: AppTheme.present,
                      ),
                    );
                    _navigateToRoleScreen(newUser);
                  }
                } catch (e) {
                  if (mounted) {
                    final errStr = e.toString().replaceAll('Exception: ', '');
                    _showError(errStr);
                  }
                } finally {
                  if (mounted) setState(() => _isLoading = false);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // ─── Mot de passe oublié — Réinitialisation directe en app ─────────────────
  void _showForgotPasswordDialog() {
    final resetEmailCtrl = TextEditingController(text: _emailCtrl.text.trim());
    final newPwdCtrl     = TextEditingController();
    final confirmPwdCtrl = TextEditingController();
    bool obscureNew      = true;
    bool obscureConfirm  = true;
    bool isResetting     = false;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            title: Row(children: const [
              Icon(Icons.lock_reset_rounded, color: AppTheme.primary, size: 24),
              SizedBox(width: 10),
              Text('Réinitialiser le mot de passe',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ]),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Saisissez votre adresse e-mail académique. Nous vous enverrons un lien sécurisé pour réinitialiser votre mot de passe.',
                    style: TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: resetEmailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Adresse e-mail académique',
                      prefixIcon: const Icon(Icons.alternate_email_rounded, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Annuler',
                    style: TextStyle(color: AppTheme.textSecondary)),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: isResetting
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.send_rounded, size: 16),
                label: const Text('Envoyer le lien'),
                onPressed: isResetting ? null : () async {
                  final email = resetEmailCtrl.text.trim();
                  if (email.isEmpty) {
                    _showError('Veuillez saisir votre adresse e-mail.');
                    return;
                  }

                  setDialogState(() => isResetting = true);
                  try {
                    await SupabaseService().sendPasswordReset(email);
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Row(children: const [
                          Icon(Icons.mark_email_read_rounded, color: Colors.white, size: 18),
                          SizedBox(width: 10),
                          Flexible(child: Text(
                            'Lien de réinitialisation envoyé ! Vérifiez votre boîte e-mail.',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          )),
                        ]),
                        backgroundColor: const Color(0xFF10B981),
                        duration: const Duration(seconds: 5),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ));
                    }
                  } catch (e) {
                    setDialogState(() => isResetting = false);
                    final raw = e.toString().replaceAll('Exception: ', '');
                    if (mounted) _showError(raw);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.error_outline_rounded, color: Colors.white, size: 18),
        const SizedBox(width: 10),
        Flexible(child: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold))),
      ]),
      backgroundColor: AppTheme.absent,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ));
  }

  // ─── UI ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ── Logo ──────────────────────────────────────────────
                  Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4F46E5), Color(0xFF0EA5E9)],
                        begin: Alignment.topLeft, end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [BoxShadow(
                        color: const Color(0xFF4F46E5).withValues(alpha: 0.35),
                        blurRadius: 20, offset: const Offset(0, 8))],
                    ),
                    child: const Icon(Icons.verified_user_rounded, size: 38, color: Colors.white),
                  ),
                  const SizedBox(height: 18),
                  const Text('KlassTrack',
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900,
                        letterSpacing: -0.6, color: AppTheme.textPrimary)),
                  const SizedBox(height: 6),
                  const Text('Plateforme Intelligente & Traçabilité des Absences',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.3)),
                  const SizedBox(height: 28),

                  // ── Formulaire de connexion ───────────────────────────
                  Container(
                    padding: const EdgeInsets.all(26),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.border),
                      boxShadow: AppTheme.cardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Connexion',
                          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -0.3)),
                        const SizedBox(height: 18),

                        // E-mail
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Adresse e-mail académique',
                            prefixIcon: Icon(Icons.alternate_email_rounded, size: 20),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Mot de passe avec œil 👁️
                        TextField(
                          controller: _pwdCtrl,
                          obscureText: _obscurePwd,
                          decoration: InputDecoration(
                            labelText: 'Mot de passe',
                            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePwd
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 20,
                                color: AppTheme.textSecondary,
                              ),
                              onPressed: () => setState(() => _obscurePwd = !_obscurePwd),
                              tooltip: _obscurePwd ? 'Afficher le mot de passe' : 'Masquer',
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Lien "Mot de passe oublié ?"
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              minimumSize: Size.zero,
                            ),
                            onPressed: _showForgotPasswordDialog,
                            child: const Text(
                              'Mot de passe oublié ?',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Bouton Se connecter
                        ElevatedButton(
                          onPressed: _isLoading ? null : _handleStandardLogin,
                          child: _isLoading
                              ? const SizedBox(height: 20, width: 20,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : const Text('Se connecter'),
                        ),
                        const SizedBox(height: 12),

                        // Bouton Créer un compte
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppTheme.border),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          icon: const Icon(Icons.person_add_outlined, size: 18),
                          label: const Text('Créer un nouveau compte',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          onPressed: _showRegisterDialog,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 36),
                  const Text(
                    'KlassTrack • Solution Institutionnelle Certifiée',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
