import '../app_exception.dart';
import '../models/enums.dart';
import '../models/profile.dart';
import 'auth_repository.dart';

const demoCommunityId = 'community-rt04';
const demoCommunityName = 'RT 04 / RW 02';
const demoPassword = 'demo123';
const demoResidentEmail = 'warga@demo.id';
const demoAdminEmail = 'admin@demo.id';

/// Data tiruan di memori; hilang saat aplikasi ditutup.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository({this.delay = const Duration(milliseconds: 500)});

  final Duration delay;
  final Map<String, ({String password, Profile profile})> _accounts = {
    demoResidentEmail: (
      password: demoPassword,
      profile: const Profile(
        id: 'user-warga',
        displayName: 'Warga 01',
        role: UserRole.resident,
        communityId: demoCommunityId,
        communityName: demoCommunityName,
      ),
    ),
    demoAdminEmail: (
      password: demoPassword,
      profile: const Profile(
        id: 'user-admin',
        displayName: 'Ketua RT',
        role: UserRole.admin,
        communityId: demoCommunityId,
        communityName: demoCommunityName,
      ),
    ),
  };

  Profile? _current;

  @override
  Profile? get currentUser => _current;

  @override
  Future<Profile> signIn(String email, String password) async {
    await Future<void>.delayed(delay);
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) {
      throw const AppException('Email atau kata sandi belum cocok.');
    }
    return _current = account.profile;
  }

  @override
  Future<Profile> register(String name, String email, String password) async {
    await Future<void>.delayed(delay);
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key))
      throw const AppException('Email ini sudah terdaftar.');
    // Pendaftar selalu warga. Role admin hanya diberikan lewat proses tepercaya.
    final profile = Profile(
      id: 'user-${_accounts.length + 1}',
      displayName: name.trim(),
      role: UserRole.resident,
      communityId: demoCommunityId,
      communityName: demoCommunityName,
    );
    _accounts[key] = (password: password, profile: profile);
    return _current = profile;
  }

  @override
  Future<void> signOut() async => _current = null;
}
