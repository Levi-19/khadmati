import '../enums/user_role.dart';

class User {
  const User({
    required this.id,
    required this.displayName,
    required this.primaryRole,
    required this.roles,
    required this.status,
    this.email,
    this.age,
    this.avatarUrl,
    this.lastSeenAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String displayName;
  final UserRole primaryRole;
  final List<UserRole> roles;
  final AccountStatus status;
  final String? email;
  final int? age;
  final String? avatarUrl;
  final DateTime? lastSeenAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'displayName': displayName,
      'primaryRole': primaryRole.value,
      'roles': roles.map((e) => e.value).toList(),
      'status': status.value,
      'email': email,
      'age': age,
      'avatarUrl': avatarUrl,
      'lastSeenAt': lastSeenAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    DateTime? parseNullableDate(dynamic value) {
      if (value == null) return null;
      return DateTime.tryParse(value.toString());
    }

    final roleValues =
        (map['roles'] as List? ?? const <dynamic>[])
            .map((e) => UserRoleX.fromValue(e.toString()))
            .toList();

    return User(
      id: (map['id'] ?? '').toString(),
      displayName: (map['displayName'] ?? '').toString(),
      primaryRole: UserRoleX.fromValue((map['primaryRole'] ?? '').toString()),
      roles: roleValues,
      status: AccountStatusX.fromValue((map['status'] ?? '').toString()),
      email: map['email']?.toString(),
      age:
          map['age'] is int
              ? map['age'] as int
              : int.tryParse((map['age'] ?? '').toString()),
      avatarUrl: map['avatarUrl']?.toString(),
      lastSeenAt: parseNullableDate(map['lastSeenAt']),
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          DateTime.tryParse((map['updatedAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
