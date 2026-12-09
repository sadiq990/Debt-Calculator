import 'package:local_auth/local_auth.dart';

/// Face ID / Touch ID / passcode check.
abstract interface class Authenticator {
  Future<bool> isAvailable();
  Future<bool> authenticate(String reason);
}

class NoAuthenticator implements Authenticator {
  const NoAuthenticator();
  @override
  Future<bool> isAvailable() async => false;
  @override
  Future<bool> authenticate(String reason) async => true;
}

class DeviceAuthenticator implements Authenticator {
  final _auth = LocalAuthentication();

  @override
  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  /// Falls back to the device passcode, so a failed Face ID never locks the owner out.
  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(localizedReason: reason);
    } catch (_) {
      return false;
    }
  }
}
