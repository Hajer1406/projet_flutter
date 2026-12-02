import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/supabase_config.dart';
import 'models/session_model.dart';
import 'theme/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/reset_password_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  try {
    final client = SupabaseConfig.client;
    if (client != null) {
      final row = await client
          .from('institution_settings')
          .select('self_declaration_window_minutes')
          .limit(1)
          .maybeSingle();
      if (row != null && row['self_declaration_window_minutes'] != null) {
        final dbMins = (row['self_declaration_window_minutes'] as num).toInt();
        if (dbMins > 0) SessionModel.minutesBeforeCheckin = dbMins;
      }
    }
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('director_institutional_rules');
    if (raw != null && raw.isNotEmpty) {
      final List<dynamic> decoded = jsonDecode(raw);
      for (final r in decoded) {
        if ((r['title'] ?? '').toString().contains('Auto-Émargement')) {
          final m = RegExp(r'(\d+)').firstMatch((r['value'] ?? '').toString());
          if (m != null) {
            final mins = int.tryParse(m.group(1)!);
            if (mins != null && mins > 0) SessionModel.minutesBeforeCheckin = mins;
          }
        }
      }
    }
  } catch (_) {}
  runApp(const KlassTrackApp());
}

class KlassTrackApp extends StatefulWidget {
  const KlassTrackApp({super.key});

  @override
  State<KlassTrackApp> createState() => _KlassTrackAppState();
}

class _KlassTrackAppState extends State<KlassTrackApp> {
  bool _isPasswordRecovery = false;

  @override
  void initState() {
    super.initState();

    final bool isRecoveryUrl = kIsWeb &&
        (Uri.base.queryParameters.containsKey('code') ||
            Uri.base.fragment.contains('type=recovery'));

    if (isRecoveryUrl && SupabaseConfig.client?.auth.currentSession != null) {
      _isPasswordRecovery = true;
    }

    SupabaseConfig.client?.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.passwordRecovery ||
          (isRecoveryUrl && data.event == AuthChangeEvent.signedIn)) {
        if (mounted) {
          setState(() => _isPasswordRecovery = true);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'KlassTrack - Gestion & Traçabilité des Absences',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: _isPasswordRecovery ? const ResetPasswordScreen() : const LoginScreen(),
    );
  }
}
