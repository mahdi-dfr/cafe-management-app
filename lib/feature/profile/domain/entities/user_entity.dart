enum UserRole {
  platformAdmin('platform_admin', 'مدیر پلتفرم'),
  supervisor('supervisor', 'سرپرست'),
  barista('barista', 'باریستا');

  const UserRole(this.value, this.label);
  final String value;
  final String label;

  static UserRole fromString(String value) {
    switch (value.toLowerCase()) {
      case 'platform_admin':
        return UserRole.platformAdmin;
      case 'supervisor':
        return UserRole.supervisor;
      case 'barista':
      default:
        return UserRole.barista;
    }
  }
}

enum DayOff {
  saturday('saturday', 'شنبه'),
  sunday('sunday', 'یکشنبه'),
  monday('monday', 'دوشنبه'),
  tuesday('tuesday', 'سه‌شنبه'),
  wednesday('wednesday', 'چهارشنبه'),
  thursday('thursday', 'پنجشنبه'),
  friday('friday', 'جمعه');

  const DayOff(this.value, this.faLabel);
  final String value;
  final String faLabel;

  static DayOff? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'saturday':
        return DayOff.saturday;
      case 'sunday':
        return DayOff.sunday;
      case 'monday':
        return DayOff.monday;
      case 'tuesday':
        return DayOff.tuesday;
      case 'wednesday':
        return DayOff.wednesday;
      case 'thursday':
        return DayOff.thursday;
      case 'friday':
        return DayOff.friday;
      default:
        return null;
    }
  }
}

class CafeEntity {
  const CafeEntity({
    required this.id,
    required this.name,
    this.slug,
    this.managerMobileNumber,
    this.address,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String name;
  final String? slug;
  final String? managerMobileNumber;
  final String? address;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}

class UserEntity {
  const UserEntity({
    required this.id,
    required this.mobileNumber,
    required this.firstName,
    required this.lastName,
    required this.role,
    this.cafe,
    this.dayOff,
    this.skills = const [],
    this.isActive = true,
    this.isStaff = false,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String mobileNumber;
  final String firstName;
  final String lastName;
  final UserRole role;
  final dynamic cafe; // Can be int ID or CafeEntity or String
  final DayOff? dayOff;
  final List<String> skills;
  final bool isActive;
  final bool isStaff;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get fullName => '$firstName $lastName'.trim();
}

class AuthTokensEntity {
  const AuthTokensEntity({
    required this.access,
    required this.refresh,
    this.user,
  });

  final String access;
  final String refresh;
  final UserEntity? user;
}
