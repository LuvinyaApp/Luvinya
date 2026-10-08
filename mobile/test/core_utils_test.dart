// Dosya: test/core_utils_test.dart
// Amaç: Hex renk ve tarih formatlayıcı birim testleri.
// Backend bağı: docs/api-contract.md Bölüm 0 + Bölüm 2 (luckyColor, YYYY/MM/DD)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luvinya/core/utils/color_extensions.dart';
import 'package:luvinya/core/utils/date_formatter.dart';

void main() {
  group('HexColor extension', () {
    test('# ile ve # olmadan aynı rengi parse eder', () {
      expect(
        '#E8B4B8'.toColor(),
        'E8B4B8'.toColor(),
      );
    });

    test('bozuk hex fallback döner, patlamaz', () {
      expect(
        'bozuk'.toColor(fallback: Colors.red),
        Colors.red,
      );
    });
  });

  group('DateFormatter', () {
    test('DateTime -> YYYY/MM/DD çevirir', () {
      expect(
        DateFormatter.toApiDay(DateTime(2000, 5, 12)),
        '2000/05/12',
      );
    });

    test('YYYY/MM/DD formatını doğru parse eder', () {
      expect(
        DateFormatter.tryParseApiDay('2000/05/12'),
        DateTime(2000, 5, 12),
      );
    });

    test('tireli veya bozuk tarih null döner (kesin slash kuralı)', () {
      expect(DateFormatter.tryParseApiDay('2000-05-12'), isNull);
      expect(DateFormatter.tryParseApiDay('bozuk'), isNull);
    });
  });
}
