class UserSession {
  const UserSession({required this.name, required this.token});

  final String name;
  final String token;

  String get maskedToken {
    if (token.length <= 10) return '••••••';
    return '${token.substring(0, 6)}••••${token.substring(token.length - 4)}';
  }
}
