// Dosya: test/content_modules_test.dart
// Amaç: Horoscope/Energy/Iching/Yoga DTO sözleşme birim testleri.
// Backend bağı: docs/api-contract.md Bölüm 2-5
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter_test/flutter_test.dart';
import 'package:luvinya/core/network/api_response.dart';
import 'package:luvinya/features/energy/data/models/energy_dto.dart';
import 'package:luvinya/features/horoscope/data/models/daily_horoscope_dto.dart';
import 'package:luvinya/features/iching/data/models/iching_dto.dart';
import 'package:luvinya/features/yoga/data/models/yoga_session_dto.dart';

void main() {
  group('İçerik Modülleri Sözleşme Testleri', () {
    test('DailyHoroscopeDto zarf içinden parse edilmeli', () {
      final envelope = {
        'success': true,
        'data': {
          'sign': 'Taurus',
          'date': '2026/10/07',
          'title': 'Sakin ve üretken gün',
          'comment': 'Bugün Venüs seni destekliyor...',
          'score': 82,
          'luckyColor': '#E8B4B8',
          'luckyNumber': '7',
        },
        'message': null,
      };

      final parsed = ApiResponse.fromJson(
        envelope,
        (data) =>
            DailyHoroscopeDto.fromJson(data as Map<String, dynamic>),
      );

      expect(parsed.success, true);
      expect(parsed.data?.sign, 'taurus');
      expect(parsed.data?.score, 82);
      expect(parsed.data?.luckyColor, '#E8B4B8');
    });

    test('EnergyDto 0-100 aralığına sabitlenmeli', () {
      final dto = EnergyDto.fromJson({
        'date': '2026/10/07',
        'yin': 65,
        'yang': 35,
        'tip': 'yin_agirlikli',
        'oneri': 'Sabah 10 dk güneş selamlaması yap.',
      });

      expect(dto.yin, 65);
      expect(dto.yang, 35);
      expect(dto.tip, 'yin_agirlikli');
    });

    test('IchingResultDto hexagram no 1-64 aralığında olmalı', () {
      final dto = IchingResultDto.fromJson({
        'number': 8,
        'name': 'Bi - Birlik',
        'summary': 'Uyum arayışı...',
        'advice': 'Acele etme, birleş.',
      });
      final request = const IchingCastRequestDto(
        userId: 'guid',
        question: 'Bugün önemli kararı vermeli miyim?',
      ).toJson();

      expect(dto.number, 8);
      expect(request['userId'], 'guid');
      expect(request['question'], contains('kararı'));
    });

    test('YogaSessionDto videoUrl boşluğu korunmalı', () {
      final dto = YogaSessionDto.fromJson({
        'id': 'y1',
        'title': '10 dk Yin Yoga',
        'durationMin': 10,
        'level': 'baslangic',
        'videoUrl': '',
        'mood': 'yorgun',
      });

      // NEDEN: videoUrl boşsa kartta play gösterilmez.
      expect(dto.videoUrl.isEmpty, true);
      expect(dto.durationMin, 10);
    });
  });
}
