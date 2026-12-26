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
    String? googleIdToken,
    String? avatarUrl,
    bool isSignIn = false,
  });
  Future<User> updateProfile({
    String? displayName,
    String? avatarUrl,
    bool clearAvatar = false,
  });
  Future<void> recordActivity(DateTime now);
  Future<void> signOut();
}

/// Production authentication repository backed by the live FinishX Render API
/// (`POST /auth/register`, `POST /auth/login`, `POST /auth/google`, `POST /auth/logout`)
/// with strict per-account local storage isolation.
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

  Future<User> _completeCloudSignIn({
    required Map<String, dynamic> userJson,
    required Map<String, dynamic> tokensJson,
    required AuthProviderType provider,
    required String fallbackName,
    required String fallbackEmail,
    String? fallbackAvatarUrl,
  }) async {
    final incomingUserId =
        (userJson['id'] as String?) ?? IdGenerator.next('usr');
    final previousUserId = _storage.readString(
      LocalStorageDataSource.keyLastUserId,
    );
    final existing = getCurrentUser();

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
          (fallbackName.isEmpty ? 'Finisher' : fallbackName),
      email: (userJson['email'] as String?) ?? fallbackEmail,
      authProvider: provider,
      avatarUrl: (userJson['avatarUrl'] as String?) ?? fallbackAvatarUrl,
      createdAt:
          DateTime.tryParse(userJson['createdAt'] as String? ?? '') ?? now,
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
  Future<User> signInWithProvider({
    required AuthProviderType provider,
    required String displayName,
    required String email,
    String? password,
    String? googleIdToken,
    String? avatarUrl,
    bool isSignIn = false,
  }) async {
    final trimmedEmail = email.trim().toLowerCase();
    final trimmedName = displayName.trim();

    if (provider == AuthProviderType.google &&
        googleIdToken != null &&
        googleIdToken.isNotEmpty) {
      try {
        final response = await _api.post(
          '/auth/google',
          body: {'idToken': googleIdToken},
          authenticated: false,
        );
        final data = response['data'] as Map<String, dynamic>?;
        final userJson = data?['user'] as Map<String, dynamic>?;
        final tokensJson = data?['tokens'] as Map<String, dynamic>?;
        if (userJson != null && tokensJson != null) {
          return _completeCloudSignIn(
            userJson: userJson,
            tokensJson: tokensJson,
            provider: AuthProviderType.google,
            fallbackName: trimmedName,
            fallbackEmail: trimmedEmail,
            fallbackAvatarUrl: avatarUrl,
          );
        }
      } on ApiException catch (e) {
        if (!e.isNetworkError) rethrow;
      }
    }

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
          return _completeCloudSignIn(
            userJson: userJson,
            tokensJson: tokensJson,
            provider: AuthProviderType.email,
            fallbackName: trimmedName,
            fallbackEmail: trimmedEmail,
            fallbackAvatarUrl: avatarUrl,
          );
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
      googleIdToken: googleIdToken,
      avatarUrl: avatarUrl,
      isSignIn: isSignIn,
    );
  }

  @override
  Future<User> updateProfile({
    String? displayName,
    String? avatarUrl,
    bool clearAvatar = false,
  }) async {
    final updated = await _localFallback.updateProfile(
      displayName: displayName,
      avatarUrl: avatarUrl,
      clearAvatar: clearAvatar,
    );
    if (_api.hasSessionTokens) {
      try {
        final body = <String, dynamic>{};
        if (displayName != null && displayName.trim().isNotEmpty) {
          body['fullName'] = displayName.trim();
        }
        if (clearAvatar) {
          body['avatarUrl'] = null;
        } else if (avatarUrl != null) {
          body['avatarUrl'] = avatarUrl;
        }
        if (body.isNotEmpty) {
          await _api.patch('/users/profile', body: body);
        }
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
    String? googleIdToken,
    String? avatarUrl,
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
      avatarUrl: avatarUrl ?? (isDifferentAccount ? null : existing.avatarUrl),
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
  Future<User> updateProfile({
    String? displayName,
    String? avatarUrl,
    bool clearAvatar = false,
  }) async {
    final current = getCurrentUser();
    if (current == null) {
      throw StateError('No signed-in user to update.');
    }
    final updated = current.copyWith(
      name: displayName != null && displayName.trim().isNotEmpty
          ? displayName.trim()
          : null,
      avatarUrl: avatarUrl,
      clearAvatar: clearAvatar,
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
