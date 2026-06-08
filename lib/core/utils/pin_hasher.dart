import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Hashes the 4-digit PIN before it touches Hive (Task 1).
///
/// We never persist the raw PIN. A static app salt is mixed in so that two
/// users with the same PIN do not share a stored hash. (A 4-digit space is tiny
/// — this is defence-in-depth for at-rest storage, not a substitute for the OS
/// keychain; documented as a known limitation in the README.)
abstract final class PinHasher {
  static const String _salt = 'pulsetrack::pin::v1';

  static String hash(String pin) =>
      sha256.convert(utf8.encode('$_salt::$pin')).toString();

  static bool matches(String pin, String storedHash) =>
      hash(pin) == storedHash;
}
