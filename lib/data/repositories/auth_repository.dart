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

/// Production authentication repository backed by the live FinishX Render API
/// (`POST /auth/register`, `POST /auth/login`, `POST /auth/logout`) with strict
/// per-account local storage isolation.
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
          final incomingUserId =
              (userJson['id'] as String?) ?? IdGenerator.next('usr');
          final previousUserId = _storage.readString(
            LocalStorageDataSource.keyLastUserId,
          );
          final existing = getCurrentUser();

          // Always wipe previous account's local state when switching accounts
          // or signing in cleanly after sign-out.
          if (existing == null ||
              previousUserId == null ||
              previousUserId != incomingUserId) {
            await _storage.clearUserScopedData();
          } else {
            await _storage.writeDateTime(
              LocalStorageDataSource.keyPreviousLastActive,
              existing.lastActiveAt,
            );
          }

          final access = tokensJson['accessToken'] as String?;
          final refresh = tokensJson['refreshToken'] as String?;
          if (access != null && refresh != null) {
            await _api.saveTokens(accessToken: access, refreshToken: refresh);
          }

          final now = DateTime.now();
          final user = User(
            id: incomingUserId,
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

          await _storage.writeString(
            LocalStorageDataSource.keyLastUserId,
            user.id,
          );
          await _storage.writeObject(
            LocalStorageDataSource.keyCurrentUser,
            user.toJson(),
          );
          return user;
        }
      } on ApiException catch (e) {
        if (!e.isNetworkError) rethrow;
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
      } catch (_) {}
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
      } catch (_) {}
    }
    await _api.clearTokens();
    await _storage.clearUserScopedData();
    await _storage.writeString(LocalStorageDataSource.keyLastUserId, null);
  }
}

/// Offline / local fallback authentication repository with strict per-account
/// isolation so switching accounts never shows old account data.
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
        ? 'Finisher'
        : displayName.trim();
    final trimmedEmail = email.trim().isEmpty
        ? '${trimmedName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '.')}@finishx.app'
        : email.trim().toLowerCase();

    final isDifferentAccount =
        existing == null || existing.email.toLowerCase() != trimmedEmail;

    if (isDifferentAccount) {
      await _storage.clearUserScopedData();
    } else {
      await _storage.writeDateTime(
        LocalStorageDataSource.keyPreviousLastActive,
        existing.lastActiveAt,
      );
    }

    final user = User(
      id: isDifferentAccount ? IdGenerator.next('usr') : existing.id,
      name: trimmedName,
      email: trimmedEmail,
      authProvider: provider,
      createdAt: isDifferentAccount ? now : existing.createdAt,
      lastActiveAt: now,
      isDemoAccount: false,
    );

    await _storage.writeString(LocalStorageDataSource.keyLastUserId, user.id);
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
    await _storage.clearUserScopedData();
    await _storage.writeString(LocalStorageDataSource.keyLastUserId, null);
  }
}
