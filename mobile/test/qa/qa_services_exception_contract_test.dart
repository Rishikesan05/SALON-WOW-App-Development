import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/services/data/service_models.dart';

void main() {
  group('QA — ServicesException & ServicesFailureType', () {
    test('exposes all failure categories for repository mapping', () {
      expect(ServicesFailureType.values, containsAll([
        ServicesFailureType.notFound,
        ServicesFailureType.validation,
        ServicesFailureType.network,
        ServicesFailureType.invalidResponse,
        ServicesFailureType.unknown,
      ]));
    });

    test('toString includes type and readable message', () {
      const ex = ServicesException(ServicesFailureType.notFound, 'Service missing');
      expect(ex.toString(), 'ServicesException(ServicesFailureType.notFound): Service missing');
    });
  });
}
