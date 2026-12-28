import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/admin_profile/data/admin_profile_models.dart';

void main() {
  group('QA — SalonPolicyItem & AdminProfileException', () {
    test('copyWith updates title, body, and updatedAt while retaining id', () {
      final t1 = DateTime(2026, 12, 1);
      final t2 = DateTime(2026, 12, 28);
      final item = SalonPolicyItem(
        id: 'pol-1',
        title: 'Cancellation',
        body: '24 hours notice required.',
        updatedAt: t1,
      );
      final updated = item.copyWith(body: '12 hours notice required.', updatedAt: t2);
      expect(updated.id, 'pol-1');
      expect(updated.title, 'Cancellation');
      expect(updated.body, '12 hours notice required.');
      expect(updated.updatedAt, t2);
    });

    test('AdminProfileException preserves message', () {
      const ex = AdminProfileException('Forbidden');
      expect(ex.toString(), 'Forbidden');
    });
  });
}
