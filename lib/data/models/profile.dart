import 'enums.dart';

class Profile {
  const Profile({
    required this.id,
    required this.displayName,
    required this.role,
    required this.communityId,
    required this.communityName,
  });

  final String id;
  final String displayName;
  final UserRole role;
  final String communityId;
  final String communityName;

  bool get isAdmin => role == UserRole.admin;
}
