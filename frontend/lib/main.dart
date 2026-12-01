import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/supabase_config.dart';
import 'theme/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/reset_password_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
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
