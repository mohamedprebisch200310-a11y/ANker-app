enum UserRole {
  admin('admin', 'مدير النظام (Admin)'),
  customer('customer', 'مستخدم (Customer)');

  final String value;
  final String labelAr;
  const UserRole(this.value, this.labelAr);

  static UserRole fromString(String? role) {
    return role == 'admin' ? UserRole.admin : UserRole.customer;
  }
}

class UserModel {
  int? _id;
  String _name;
  String _email;
  String _password;
  UserRole _role;

  UserModel({
    int? id,
    required String name,
    required String email,
    required String password,
    UserRole role = UserRole.customer,
  })  : _id = id,
        _name = name.trim(),
        _email = email.trim().toLowerCase(),
        _password = password,
        _role = role;

  // Encapsulation Getters
  int? get id => _id;
  String get name => _name;
  String get email => _email;
  String get password => _password;
  UserRole get role => _role;

  bool get isAdmin => _role == UserRole.admin;

  // Encapsulation Setters with validation
  set name(String value) {
    if (value.trim().isNotEmpty) {
      _name = value.trim();
    }
  }

  set role(UserRole newRole) {
    _role = newRole;
  }

  Map<String, dynamic> toMap() {
    return {
      if (_id != null) 'id': _id,
      'name': _name,
      'email': _email,
      'password': _password,
      'role': _role.value,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      name: (map['name'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      password: (map['password'] ?? '') as String,
      role: UserRole.fromString(map['role'] as String?),
    );
  }
}
