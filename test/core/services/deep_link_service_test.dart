import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:mr_amani_customer_app/core/services/deep_link_service.dart';

void main() {
  group('live deep links', () {
    test('parses HTTPS live link', () {
      final id = DeepLinkService.parseLiveIdFromUri(
        Uri.parse('https://api-dev.allneeda.com/live/abc123'),
      );

      expect(id, 'abc123');
    });

    test('parses custom-scheme live link', () {
      final id = DeepLinkService.parseLiveIdFromUri(
        Uri.parse('allneeda://live/abc123'),
      );

      expect(id, 'abc123');
    });

    test('does not treat post links as live links', () {
      final id = DeepLinkService.parseLiveIdFromUri(
        Uri.parse('https://api-dev.allneeda.com/api/post/107'),
      );

      expect(id, isNull);
    });

    test('builds HTTPS and custom-scheme share links', () {
      final text = AppConstants.buildLiveShareText(
        'abc123',
        title: 'Cooking together',
      );

      expect(text, contains('https://api-dev.allneeda.com/live/abc123'));
      expect(text, contains('allneeda://live/abc123'));
      expect(text, contains('Cooking together'));
    });
  });
}
