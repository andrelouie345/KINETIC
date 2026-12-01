import 'dart:math';

/// Generates RFC-4122 v4 UUID strings locally for offline-first Drift records
/// so client-created rows sync cleanly into Supabase PostgreSQL UUID columns.
abstract final class IdGenerator {
  static final Random _random = Random.secure();

  static String uuidV4() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    String hex(int byte) => byte.toRadixString(16).padLeft(2, '0');
    final buffer = StringBuffer();
    for (var i = 0; i < 16; i++) {
      buffer.write(hex(bytes[i]));
      if (i == 3 || i == 5 || i == 7 || i == 9) {
        buffer.write('-');
      }
    }
    return buffer.toString();
  }
}
