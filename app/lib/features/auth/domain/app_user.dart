enum AuthProvider { anonymous, google }

/// The signed-in account, independent of Firebase types.
class AppUser {
  const AppUser({
    required this.uid,
    required this.provider,
    this.email,
    this.displayName,
  });

  final String uid;
  final AuthProvider provider;
  final String? email;

  /// Name from the identity provider (Google), used as a profile default.
  final String? displayName;

  bool get isGuest => provider == AuthProvider.anonymous;
}
