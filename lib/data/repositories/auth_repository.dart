import '../../core/utils/id_generator.dart';
import '../../domain/enums/app_enums.dart';
import '../../domain/models/user.dart';
import '../datasources/finishx_api_client.dart';
import '../datasources/local_storage_datasource.dart';

abstract interface class AuthRepository {
  bool get isExternalAuthConfigured;
  User? getCurrentUser();
  DateTime? getPreviousLastActiveAt();
  Future<User> signInWithProvider({
    required AuthProviderType provider,
    required String displayName,
    required String email,
    String? password,
    bool isSignIn = false,
  });
  Future<User> updateProfile({required String displayName});
  Future<void> recordActivity(DateTime now);
  Future<void> signOut();
}

/// Production-ready hybrid authentication repository backed by the live
/// FinishX Render API (`POST /auth/register`, `POST /auth/login`, `POST /auth/logout`)
/// with offline-first local persistence fallback.
class HybridCloudAuthRepository implements AuthRepository {
  HybridCloudAuthRepository({
    required LocalStorageDataSource storage,
    required FinishXApiClient apiClient,
  }) : _storage = storage,
       _api = apiClient,
       _localFallback = LocalDemoAuthRepository(storage);

  final LocalStorageDataSource _storage;
  final FinishXApiClient _api;
  final LocalDemoAuthRepository _localFallback;

  @override
  bool get isExternalAuthConfigured => true;

  @override
  User? getCurrentUser() => _localFallback.getCurrentUser();

  @override
  DateTime? getPreviousLastActiveAt() =>
      _localFallback.getPreviousLastActiveAt();

  @override
  Future<User> signInWithProvider({
    required AuthProviderType provider,
    required String displayName,
    required String email,
    String? password,
    bool isSignIn = false,
  }) async {
    final trimmedEmail = email.trim().toLowerCase();
    final trimmedName = displayName.trim();

    if (provider == AuthProviderType.email &&
        password != null &&
        password.isNotEmpty) {
      try {
        final response = isSignIn
            ? await _api.post(
                '/auth/login',
                body: {'email': trimmedEmail, 'password': password},
                authenticated: false,
              )
            : await _api.post(
                '/auth/register',
                body: {
                  'email': trimmedEmail,
                  'password': password,
                  'fullName': trimmedName.isEmpty ? 'Finisher' : trimmedName,
                  'timezone': DateTime.now().timeZoneName,
                },
                authenticated: false,
              );

        final data = response['data'] as Map<String, dynamic>?;
        final userJson = data?['user'] as Map<String, dynamic>?;
        final tokensJson = data?['tokens'] as Map<String, dynamic>?;

        if (userJson != null && tokensJson != null) {
          final access = tokensJson['accessToken'] as String?;
          final refresh = tokensJson['refreshToken'] as String?;
          if (access != null && refresh != null) {
            await _api.saveTokens(accessToken: access, refreshToken: refresh);
          }

          final now = DateTime.now();
          final existing = getCurrentUser();
          if (existing != null) {
            await _storage.writeDateTime(
              LocalStorageDataSource.keyPreviousLastActive,
              existing.lastActiveAt,
            );
          }

          final user = User(
            id: (userJson['id'] as String?) ?? IdGenerator.next('usr'),
            name:
                (userJson['name'] as String?) ??
                (userJson['fullName'] as String?) ??
                (trimmedName.isEmpty ? 'Finisher' : trimmedName),
            email: (userJson['email'] as String?) ?? trimmedEmail,
            authProvider: provider,
            createdAt:
                DateTime.tryParse(userJson['createdAt'] as String? ?? '') ??
                now,
            lastActiveAt: now,
            isDemoAccount: false,
          );

          await _storage.writeObject(
            LocalStorageDataSource.keyCurrentUser,
            user.toJson(),
          );
          return user;
        }
      } on ApiException catch (e) {
        // Surface real server errors (e.g. 401 Invalid credentials, 409 Email taken)
        if (!e.isNetworkError) rethrow;
        // If device is offline, fall through to local persistence below
      }
    }

    return _localFallback.signInWithProvider(
      provider: provider,
      displayName: displayName,
      email: email,
      password: password,
      isSignIn: isSignIn,
    );
  }

  @override
  Future<User> updateProfile({required String displayName}) async {
    final updated = await _localFallback.updateProfile(
      displayName: displayName,
    );
    if (_api.hasSessionTokens) {
      try {
        await _api.patch(
          '/users/profile',
          body: {'fullName': displayName.trim()},
        );
      } catch (_) {
        // Offline-first: local change persisted
      }
    }
    return updated;
  }

  @override
  Future<void> recordActivity(DateTime now) =>
      _localFallback.recordActivity(now);

  @override
  Future<void> signOut() async {
    if (_api.hasSessionTokens) {
      try {
        await _api.post(
          '/auth/logout',
          body: {
            if (_api.refreshToken != null) 'refreshToken': _api.refreshToken,
          },
        );
      } catch (_) {
        // Best-effort remote revoke
      }
    }
    await _api.clearTokens();
    await _localFallback.signOut();
  }
}

/// Development/Demo authentication implementation backed by local storage.
class LocalDemoAuthRepository implements AuthRepository {
  LocalDemoAuthRepository(this._storage);

  final LocalStorageDataSource _storage;

  @override
  bool get isExternalAuthConfigured => false;

  @override
  User? getCurrentUser() {
    final json = _storage.readObject(LocalStorageDataSource.keyCurrentUser);
    if (json == null) return null;
    return User.fromJson(json);
  }

  @override
  DateTime? getPreviousLastActiveAt() {
    return _storage.readDateTime(LocalStorageDataSource.keyPreviousLastActive);
  }

  @override
  Future<User> signInWithProvider({
    required AuthProviderType provider,
    required String displayName,
    required String email,
    String? password,
    bool isSignIn = false,
  }) async {
    final now = DateTime.now();
    final existing = getCurrentUser();
    final trimmedName = displayName.trim().isEmpty
        ? 'Alex Mercer'
        : displayName.trim();
    final trimmedEmail = email.trim().isEmpty
        ? '${trimmedName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '.')}@demo.finishx.app'
        : email.trim();

    if (existing != null) {
      await _storage.writeDateTime(
        LocalStorageDataSource.keyPreviousLastActive,
        existing.lastActiveAt,
      );
    }

    final user = User(
      id: existing?.id ?? IdGenerator.next('usr'),
      name: trimmedName,
      email: trimmedEmail,
      authProvider: provider,
      createdAt: existing?.createdAt ?? now,
      lastActiveAt: now,
      isDemoAccount: true,
    );

    await _storage.writeObject(
      LocalStorageDataSource.keyCurrentUser,
      user.toJson(),
    );
    return user;
  }

  @override
  Future<User> updateProfile({required String displayName}) async {
    final current = getCurrentUser();
    if (current == null) {
      throw StateError('No signed-in user to update.');
    }
    final updated = current.copyWith(
      name: displayName.trim(),
      lastActiveAt: DateTime.now(),
    );
    await _storage.writeObject(
      LocalStorageDataSource.keyCurrentUser,
      updated.toJson(),
    );
    return updated;
  }

  @override
  Future<void> recordActivity(DateTime now) async {
    final current = getCurrentUser();
    if (current == null) return;
    await _storage.writeDateTime(
      LocalStorageDataSource.keyPreviousLastActive,
      current.lastActiveAt,
    );
    final updated = current.copyWith(lastActiveAt: now);
    await _storage.writeObject(
      LocalStorageDataSource.keyCurrentUser,
      updated.toJson(),
    );
  }

  @override
  Future<void> signOut() async {
    await _storage.writeObject(LocalStorageDataSource.keyCurrentUser, null);
  }
}
