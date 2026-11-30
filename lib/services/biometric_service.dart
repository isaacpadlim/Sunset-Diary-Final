
import 'package:local_auth/local_auth.dart';

abstract class BiometricService {
  Future<bool> isSupported();
  Future<bool> authenticate();
}

class BiometricCanceledException implements Exception {}

class LocalBiometricService implements BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  @override
  Future<bool> isSupported() async {
    return _auth.isDeviceSupported();
  }

  @override
  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Desbloquea tus recuerdos de Sunset Diary',
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException catch (e) {
      if (e.code == LocalAuthExceptionCode.userCanceled ||
          e.code == LocalAuthExceptionCode.systemCanceled) {
        throw BiometricCanceledException();
      }

      rethrow;
    }
  }
}
