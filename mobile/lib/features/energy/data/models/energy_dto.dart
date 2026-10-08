// Dosya: lib/features/energy/data/models/energy_dto.dart
// Amaç: Yin-Yang enerji dengesi backend yanıtının Dart karşılığı.
// Backend bağı: GET /api/energy/today?userId={guid} (bkz docs/api-contract.md Bölüm 3)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Günlük enerji dengesi verisi.
///
/// Backend DTO: EnergyDto v1
class EnergyDto {
  final String date;
  final int yin;
  final int yang;
  final String tip;
  final String oneri;

  const EnergyDto({
    required this.date,
    required this.yin,
    required this.yang,
    required this.tip,
    required this.oneri,
  });

  /// Backend JSON zarfının içindeki data alanını parse eder.
  factory EnergyDto.fromJson(Map<String, dynamic> json) {
    return EnergyDto(
      // NEDEN: Tarih sözleşmede YYYY/MM/DD slash formatındadır.
      date: json['date'] as String? ?? '',
      // NEDEN: Sözleşme 0-100 aralık garanti eder, dönüşüm (x10) yapılmaz.
      // TODO(BACKEND): Backend 0-10 gönderirse contract ihlali olur, Flutter çarpanı buraya eklenmeli.
      yin: (json['yin'] as num? ?? 0).toInt().clamp(0, 100),
      yang: (json['yang'] as num? ?? 0).toInt().clamp(0, 100),
      tip: json['tip'] as String? ?? 'dengeli',
      oneri: json['oneri'] as String? ?? '',
    );
  }
}
