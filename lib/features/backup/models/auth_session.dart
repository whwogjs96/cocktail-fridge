enum AuthProvider { google, apple }

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.expiresAt,
    required this.userId,
    required this.provider,
    this.email,
  });

  final String accessToken;
  final DateTime expiresAt;
  final String userId;
  final AuthProvider provider;
  final String? email;

  bool get isExpired => !expiresAt.isAfter(DateTime.now().toUtc());

  Map<String, Object?> toJson() => {
    'accessToken': accessToken,
    'expiresAt': expiresAt.toIso8601String(),
    'userId': userId,
    'provider': provider.name,
    'email': email,
  };

  factory AuthSession.fromJson(Map<String, Object?> json) {
    return AuthSession(
      accessToken: json['accessToken'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      userId: json['userId'] as String,
      provider: AuthProvider.values.byName(json['provider'] as String),
      email: json['email'] as String?,
    );
  }
}
