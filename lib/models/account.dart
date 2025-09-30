enum UserRole {
  admin,
  staff,
  customer,
  guest,
}

class Account {
  final String id;
  final String name;
  final String email;
  final String password; // ⚠️ don’t store plaintext in real apps
  final UserRole role;

  Account({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'role': role.name,
    };
  }

  factory Account.fromMap(Map<String, dynamic> map) {
    return Account(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      role: UserRole.values.firstWhere(
        (r) => r.name == (map['role'] ?? 'guest'),
        orElse: () => UserRole.guest,
      ),
    );
  }
}
