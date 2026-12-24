import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../data/auth_models.dart';
import '../data/auth_repository.dart';

/// One shared HTTP client for the whole app.
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);

/// Holds the signed-in session (in memory) and keeps the API client's bearer
/// token in sync. `null` means signed out.
class SessionNotifier extends Notifier<AuthSession?> {
  @override
  AuthSession? build() => null;

  void setSession(AuthSession session) {
    ref.read(apiClientProvider).accessToken = session.accessToken;
    state = session;
  }

  void clear() {
    ref.read(apiClientProvider).accessToken = null;
    state = null;
  }
}

final sessionProvider =
    NotifierProvider<SessionNotifier, AuthSession?>(SessionNotifier.new);
