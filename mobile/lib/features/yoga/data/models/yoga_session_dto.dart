// Dosya: lib/features/yoga/data/models/yoga_session_dto.dart
// Amaç: Yoga seans listesi backend yanıtının Dart karşılığı.
// Backend bağı: GET /api/yoga/list?mood=yorgun (bkz docs/api-contract.md Bölüm 5)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Tek yoga seansı.
///
/// Backend DTO: YogaSessionDto v1
class YogaSessionDto {
  final String id;
  final String title;
  final int durationMin;
  final String level;
  final String videoUrl;
  final String mood;

  const YogaSessionDto({
    required this.id,
    required this.title,
    required this.durationMin,
    required this.level,
    required this.videoUrl,
    required this.mood,
  });

  /// Backend JSON listesindeki tek öğeyi parse eder.
  factory YogaSessionDto.fromJson(Map<String, dynamic> json) {
    return YogaSessionDto(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      // NEDEN: Süre dakika cinsindendir, UI "10 dk" rozeti için kullanılır.
      durationMin: (json['durationMin'] as num? ?? 0).toInt(),
      level: json['level'] as String? ?? 'baslangic',
      // NEDEN: videoUrl boşsa kartta play gösterilmez (contract kuralı).
      videoUrl: json['videoUrl'] as String? ?? '',
      mood: json['mood'] as String? ?? '',
    );
  }
}
