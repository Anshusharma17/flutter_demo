import 'package:flutter_test/flutter_test.dart';
import 'package:pulsetrack/core/services/deep_link_service.dart';

void main() {
  group('DeepLinkService.parse', () {
    test('custom scheme habit', () {
      expect(DeepLinkService.parse('pulsetrack://habit/42'), '/habit/42');
    });

    test('custom scheme focus', () {
      expect(DeepLinkService.parse('pulsetrack://focus/abc'), '/focus/abc');
    });

    test('universal link https', () {
      expect(
        DeepLinkService.parse('https://pulsetrack.app/habit/99'),
        '/habit/99',
      );
    });

    test('unknown type returns null', () {
      expect(DeepLinkService.parse('pulsetrack://unknown/1'), isNull);
    });

    test('missing id returns null', () {
      expect(DeepLinkService.parse('pulsetrack://habit'), isNull);
      expect(DeepLinkService.parse('pulsetrack://habit/'), isNull);
    });

    test('null / empty / garbage returns null', () {
      expect(DeepLinkService.parse(null), isNull);
      expect(DeepLinkService.parse(''), isNull);
      expect(DeepLinkService.parse('not a uri at all'), isNull);
    });
  });
}
