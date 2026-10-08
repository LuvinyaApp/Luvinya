// Dosya: lib/features/horoscope/domain/repositories/horoscope_repository.dart
// Amaç: Günlük burç repository sözleşmesi (domain katmanı).
// Backend bağı: GET /api/horoscope/daily?sign= (bkz docs/api-contract.md Bölüm 2)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import '../../data/models/daily_horoscope_dto.dart';

/// Günlük burç verisi için repository arayüzü.
abstract class HoroscopeRepository {
  /// Belirtilen burç için günlük yorumu getirir.
  ///
  /// [sign] küçük harf İngilizce burç adıdır.
  Future<DailyHoroscopeDto> getDaily(String sign);
}
