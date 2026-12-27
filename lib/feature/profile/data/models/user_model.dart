import '../../domain/entities/user_entity.dart';

class CafeModel extends CafeEntity {
  const CafeModel({
    required super.id,
    required super.name,
    super.slug,
    super.managerMobileNumber,
    super.address,
    super.isActive,
    super.createdAt,
    super.updatedAt,
  });

  factory CafeModel.fromJson(Map<String, dynamic> json) {
    return CafeModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String?,
      managerMobileNumber: json['manager_mobile_number'] as String?,
      address: json['address'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (slug != null) 'slug': slug,
      if (managerMobileNumber != null) 'manager_mobile_number': managerMobileNumber,
      if (address != null) 'address': address,
      'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }
}

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.mobileNumber,
    required super.firstName,
    required super.lastName,
    required super.role,
    super.cafe,
    super.dayOff,
    super.skills,
    super.isActive,
    super.isStaff,
    super.createdAt,
    super.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    dynamic cafeValue = json['cafe'];
    if (cafeValue is Map<String, dynamic>) {
      cafeValue = CafeModel.fromJson(cafeValue);
    }

    final rawSkills = json['skills'];
    final skillsList = <String>[];
    if (rawSkills is List) {
      for (final item in rawSkills) {
        if (item != null) skillsList.add(item.toString());
      }
    }

    return UserModel(
      id: json['id'] as int,
      mobileNumber: json['mobile_number'] as String? ?? '',
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      role: UserRole.fromString(json['role'] as String? ?? 'barista'),
      cafe: cafeValue,
      dayOff: DayOff.fromString(json['day_off'] as String?),
      skills: skillsList,
      isActive: json['is_active'] as bool? ?? true,
      isStaff: json['is_staff'] as bool? ?? false,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mobile_number': mobileNumber,
      'first_name': firstName,
      'last_name': lastName,
      'role': role.value,
      if (cafe != null) 'cafe': cafe is CafeModel ? (cafe as CafeModel).toJson() : cafe,
      if (dayOff != null) 'day_off': dayOff!.value,
      'skills': skills,
      'is_active': isActive,
      'is_staff': isStaff,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }
}

class AuthTokensModel extends AuthTokensEntity {
  const AuthTokensModel({
    required super.access,
    required super.refresh,
    super.user,
  });

  factory AuthTokensModel.fromJson(Map<String, dynamic> json) {
    return AuthTokensModel(
      access: json['access'] as String? ?? '',
      refresh: json['refresh'] as String? ?? '',
      user: json['user'] is Map<String, dynamic> ? UserModel.fromJson(json['user'] as Map<String, dynamic>) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access': access,
      'refresh': refresh,
      if (user != null) 'user': (user as UserModel).toJson(),
    };
  }
}
