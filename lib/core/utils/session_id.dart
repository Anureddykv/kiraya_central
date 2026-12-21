import 'dart:math';

/// A random UUID, one per place search (from the first letter typed to the pick).
String newSessionId() {
  final random = Random();
  String hex(int n) =>
      List.generate(n, (_) => random.nextInt(16).toRadixString(16)).join();
  return '${hex(8)}-${hex(4)}-4${hex(3)}-8${hex(3)}-${hex(12)}';
}
