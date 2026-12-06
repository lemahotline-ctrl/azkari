import 'dart:io';

String shotEnv() => Platform.environment['SHOT'] ?? '';

/// No URL parameters on a real device: the settings screen is driven by the
/// saved choice only.
Map<String, String> shotParams() => const <String, String>{};
