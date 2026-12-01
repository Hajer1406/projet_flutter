import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class BiometricService {
  static final BiometricService _instance = BiometricService._internal();
  factory BiometricService() => _instance;
  BiometricService._internal();

  final LocalAuthentication _auth = LocalAuthentication();

  /// Vérifie si l'appareil dispose d'un capteur biométrique (Empreinte / Face ID)
  Future<bool> isBiometricAvailable() async {
    if (kIsWeb) {
      // Sur le Web standard, l'authentification biométrique matérielle n'est pas supportée nativement de la même manière
      return false;
    }
    try {
      final bool canCheck = await _auth.canCheckBiometrics;
      final bool isDeviceSupported = await _auth.isDeviceSupported();
      return canCheck || isDeviceSupported;
    } on PlatformException catch (e) {
      debugPrint('Biométrie non disponible: $e');
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Liste des types biométriques disponibles (empreinte, visage...)
  Future<List<BiometricType>> getAvailableBiometrics() async {
    if (kIsWeb) return [];
    try {
      return await _auth.getAvailableBiometrics();
    } catch (_) {
      return [];
    }
  }

  /// Déclenche le scan réel de l'empreinte digitale
  Future<BiometricAuthResult> authenticate({
    String reason = 'Scannez votre empreinte digitale pour certifier votre présence',
  }) async {
    if (kIsWeb) {
      return BiometricAuthResult(
        success: false,
        message: 'La biométrie matérielle nécessite un smartphone (Android/iOS). Utilisez le code de séance sur le web.',
      );
    }

    try {
      final bool didAuthenticate = await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true, // Force l'empreinte biométrique uniquement
          stickyAuth: true,     // Reste actif si l'utilisateur change d'app brièvement
          useErrorDialogs: true,
        ),
      );

      if (didAuthenticate) {
        return BiometricAuthResult(
          success: true,
          message: 'Empreinte biométrique reconnue avec succès !',
        );
      } else {
        return BiometricAuthResult(
          success: false,
          message: 'Empreinte non reconnue ou opération annulée.',
        );
      }
    } on PlatformException catch (e) {
      debugPrint('Erreur authentification biométrique: ${e.code} - ${e.message}');
      return BiometricAuthResult(
        success: false,
        message: e.message ?? 'Erreur lors du scan biométrique.',
      );
    } catch (e) {
      return BiometricAuthResult(
        success: false,
        message: 'Erreur inattendue : $e',
      );
    }
  }
}

class BiometricAuthResult {
  final bool success;
  final String message;

  BiometricAuthResult({
    required this.success,
    required this.message,
  });
}
