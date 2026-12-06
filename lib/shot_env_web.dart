String shotEnv() => Uri.base.queryParameters['shot'] ?? '';

/// Screenshot pipeline only: `?shot=settings&bg=forest&scale=1.3`.
Map<String, String> shotParams() => Uri.base.queryParameters;
