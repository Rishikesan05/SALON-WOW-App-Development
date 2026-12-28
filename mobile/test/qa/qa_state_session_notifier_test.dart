import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/auth/application/auth_providers.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';

void main() {
  const sessionA = AuthSession(
    accessToken: 'access-token-a',
    refreshToken: 'refresh-token-a',
    user: AuthUser(
      userId: 'u-1',
      fullName: 'Rishikesan Kumar',
      phone: '+94771234567',
      email: 'rishikesan@gmail.com',
      role: 'CUSTOMER',
      aiCredits: 2,
      loyaltyPoints: 1250,
      loyaltyTier: 'GOLD',
    ),
  );

  const sessionB = AuthSession(
    accessToken: 'access-token-b',
    refreshToken: 'refresh-token-b',
    user: AuthUser(
      userId: 'u-2',
      fullName: 'Admin Owner',
      phone: '+94779999999',
      email: 'admin.salonwow@gmail.com',
      role: 'ADMIN',
      aiCredits: 10,
      loyaltyPoints: 2000,
      loyaltyTier: 'PLATINUM',
    ),
  );

  group('QA State — SessionNotifier & ApiClient token sync', () {
    test('starts signed out with null bearer token on shared ApiClient', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(sessionProvider), isNull);
      expect(container.read(apiClientProvider).accessToken, isNull);
    });

    test('setSession syncs bearer token, rotates cleanly, and clear wipes both', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final api = container.read(apiClientProvider);
      final notifier = container.read(sessionProvider.notifier);

      notifier.setSession(sessionA);
      expect(container.read(sessionProvider)?.user.userId, 'u-1');
      expect(api.accessToken, 'access-token-a');

      notifier.setSession(sessionB);
      expect(container.read(sessionProvider)?.user.role, 'ADMIN');
      expect(api.accessToken, 'access-token-b');

      notifier.clear();
      expect(container.read(sessionProvider), isNull);
      expect(api.accessToken, isNull);
    });

    test('notifies subscribers on every session transition', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final seenRoles = <String?>[];
      container.listen(
        sessionProvider,
        (_, next) => seenRoles.add(next?.user.role),
        fireImmediately: true,
      );

      final notifier = container.read(sessionProvider.notifier);
      notifier.setSession(sessionA);
      notifier.setSession(sessionB);
      notifier.clear();

      expect(seenRoles, [null, 'CUSTOMER', 'ADMIN', null]);
    });

    test('separate ProviderContainers isolate sessions completely', () {
      final c1 = ProviderContainer();
      final c2 = ProviderContainer();
      addTearDown(c1.dispose);
      addTearDown(c2.dispose);

      c1.read(sessionProvider.notifier).setSession(sessionA);
      expect(c1.read(apiClientProvider).accessToken, 'access-token-a');
      expect(c2.read(sessionProvider), isNull);
      expect(c2.read(apiClientProvider).accessToken, isNull);
    });
  });
}
