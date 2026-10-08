// Dosya: lib/features/horoscope/data/models/daily_horoscope_dto.dart
// Amaç: Günlük burç backend yanıtının Dart karşılığı (sözleşme modeli).
// Backend bağı: GET /api/horoscope/daily?sign=taurus (bkz docs/api-contract.md Bölüm 2)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Günlük burç verisi.
///
/// Backend DTO: DailyHoroscopeDto v1
class DailyHoroscopeDto {
  final String sign;
  final String date;
  final String title;
  final String comment;
  final int score;
  final String luckyColor;
  final String luckyNumber;

  const DailyHoroscopeDto({
    required this.sign,
    required this.date,
    required this.title,
    required this.comment,
    required this.score,
    required this.luckyColor,
    required this.luckyNumber,
  });

  /// Backend JSON zarfının içindeki data alanını parse eder.
  factory DailyHoroscopeDto.fromJson(Map<String, dynamic> json) {
    return DailyHoroscopeDto(
      // NEDEN: Sözleşme gereği sign küçük harf İngilizce gelir (örn: 'taurus').
      sign: (json['sign'] as String? ?? 'aries').toLowerCase(),
      // NEDEN: Tarih sözleşmede YYYY/MM/DD slash formatındadır.
      date: json['date'] as String? ?? '',
      title: json['title'] as String? ?? '',
      // NEDEN: Yorum şablon bazlı backend'den gelir, Flutter'da gömülü metin yoktur.
      comment: json['comment'] as String? ?? '',
      // NEDEN: Skor 0-100 aralığında normalize edilir, UI yıldız + progress bar için.
      score: (json['score'] as num? ?? 0).toInt().clamp(0, 100),
      luckyColor: json['luckyColor'] as String? ?? '#E8B4B8',
      luckyNumber: json['luckyNumber']?.toString() ?? '',
    );
  }
}
