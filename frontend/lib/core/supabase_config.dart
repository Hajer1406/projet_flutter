import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  // ─── Votre vrai projet Supabase ───────────────────────────────────────────
  // URL visible dans votre dashboard : supabase.com/dashboard/project/fmzzagwkwdcrrbsbhska
  static const String supabaseUrl = 'https://fmzzagwkwdcrrbsbhska.supabase.co';

  // Clé anonyme publique (anon key / publishable key) : Settings → API → Project API Keys
  static const String supabaseAnonKey =
      'sb_publishable_1sBPAlfQprx_Z_gBWzWEcg_62NT3-sA';

  static bool isInitialized = false;

  static Future<void> initialize() async {
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        publishableKey: supabaseAnonKey,
      );
      isInitialized = true;
      debugPrint('✅ Supabase connecté à fmzzagwkwdcrrbsbhska');
    } catch (e) {
      debugPrint('⚠️ Mode Démo (Supabase non connecté): $e');
      isInitialized = false;
    }
  }

  static SupabaseClient? get client {
    if (!isInitialized) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }
}
