class UsuarioData {
  final String id;
  final String token;
  final String role;
  final String name;
  final String email;

  const UsuarioData({
    required this.id,
    required this.token,
    required this.role,
    this.name = '',
    this.email = '',
  });

  UsuarioData copyWith({
    String? id,
    String? token,
    String? role,
    String? name,
    String? email,
  }) {
    return UsuarioData(
      id: id ?? this.id,
      token: token ?? this.token,
      role: role ?? this.role,
      name: name ?? this.name,
      email: email ?? this.email,
    );
  }

  factory UsuarioData.fromJson(Map<String, dynamic> json) {
    return UsuarioData(
      id: (json['id'] ?? '').toString(),
      token: (json['token'] ?? '').toString(),
      role: (json['role'] ?? '').toString(),
      name: (json['name'] ?? json['userName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'token': token,
      'role': role,
      'name': name,
      'email': email,
    };
  }

  @override
  String toString() =>
      'UsuarioData(id: $id, token: ***hidden***, role: $role, name: $name, email: $email)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UsuarioData &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          token == other.token &&
          role == other.role &&
          name == other.name &&
          email == other.email;

  @override
  int get hashCode => Object.hash(id, token, role, name, email);
}