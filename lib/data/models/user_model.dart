// Lokasi: flutter_app/lib/data/models/user_model.dart

enum UserRole { superAdmin, admin, user }

class UserModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? avatar;
  final String roleString;
  final bool isActive;
  final String? emailVerifiedAt;
  final String? createdAt;
  final String? updatedAt;
  final List<String>? permissions;
  final String? lastLoginAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatar,
    required this.roleString,
    required this.isActive,
    this.emailVerifiedAt,
    this.createdAt,
    this.updatedAt,
    this.permissions,
    this.lastLoginAt,
  });

  UserRole get role {
    switch (roleString) {
      case 'super_admin':
        return UserRole.superAdmin;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.user;
    }
  }

  bool get isSuperAdmin => role == UserRole.superAdmin;
  bool get isAdmin => role == UserRole.admin || isSuperAdmin;

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: j['id'],
        name: j['name'] ?? '',
        email: j['email'] ?? '',
        phone: j['phone'],
        avatar: j['avatar'],
        roleString: j['role'] ?? 'user',
        isActive: j['is_active'] == true || j['is_active'] == 1,
        emailVerifiedAt: j['email_verified_at'],
        createdAt: j['created_at'],
        updatedAt: j['updated_at'],
        lastLoginAt: j['last_login_at'],
        permissions:
            (j['permissions'] as List?)?.map((e) => e.toString()).toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'avatar': avatar,
        'role': roleString,
        'is_active': isActive,
        'email_verified_at': emailVerifiedAt,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'last_login_at': lastLoginAt,
        'permissions': permissions,
      };

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    String? avatar,
    String? roleString,
    bool? isActive,
    List<String>? permissions,
  }) =>
      UserModel(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        avatar: avatar ?? this.avatar,
        roleString: roleString ?? this.roleString,
        isActive: isActive ?? this.isActive,
        emailVerifiedAt: emailVerifiedAt,
        createdAt: createdAt,
        updatedAt: updatedAt,
        permissions: permissions ?? this.permissions,
        lastLoginAt: lastLoginAt,
      );
}

class AuthResponse {
  final String token;
  final String tokenType;
  final int expiresIn;
  final UserModel user;

  const AuthResponse({
    required this.token,
    required this.tokenType,
    required this.expiresIn,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> j) => AuthResponse(
        token: j['token'] ?? '',
        tokenType: j['token_type'] ?? 'Bearer',
        expiresIn: j['expires_in'] ?? 43200,
        user: UserModel.fromJson(j['user']),
      );

  Map<String, dynamic> toJson() => {
        'token': token,
        'token_type': tokenType,
        'expires_in': expiresIn,
        'user': user.toJson(),
      };
}
