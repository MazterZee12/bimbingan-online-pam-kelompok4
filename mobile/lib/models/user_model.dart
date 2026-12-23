import 'package:bimbingan_online/core/utils/json_utils.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.roleLabel,
    this.phone,
    this.photoUrl,
    this.isActive = true,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) {
    final role = Json.map(j['role']);
    return UserModel(
      id: Json.intOf(j['id']) ?? 0,
      name: Json.str(j['name']) ?? '',
      email: Json.str(j['email']) ?? '',
      role: Json.str(role?['name']) ?? '',
      roleLabel: Json.str(role?['label']),
      phone: Json.str(j['phone']),
      photoUrl: Json.str(j['photo_url']),
      isActive: Json.boolOf(j['is_active'], true),
      createdAt: Json.date(j['created_at']),
    );
  }

  final int id;
  final String name;
  final String email;
  final String role;
  final String? roleLabel;
  final String? phone;
  final String? photoUrl;
  final bool isActive;
  final DateTime? createdAt;

  bool get isAdmin => role == 'admin';
  bool get isTutor => role == 'tutor';
  bool get isSiswa => role == 'siswa';
  String get roleText => roleLabel ?? role;

  UserModel copyWith({String? name, String? phone}) => UserModel(
        id: id,
        name: name ?? this.name,
        email: email,
        role: role,
        roleLabel: roleLabel,
        phone: phone ?? this.phone,
        photoUrl: photoUrl,
        isActive: isActive,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'photo_url': photoUrl,
        'is_active': isActive,
        'role': {'name': role, 'label': roleLabel},
      };
}
