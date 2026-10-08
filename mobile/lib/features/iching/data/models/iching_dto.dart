// Dosya: lib/features/iching/data/models/iching_dto.dart
// Amaç: I Ching kehanet istek ve sonuç modelleri (sözleşme modeli).
// Backend bağı: POST /api/iching/cast (bkz docs/api-contract.md Bölüm 4)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// I Ching fal isteği gövdesi.
///
/// Backend DTO: IchingCastRequest v1
class IchingCastRequestDto {
  final String userId;
  final String question;

  const IchingCastRequestDto({required this.userId, required this.question});

  /// Backend'in beklediği JSON sözleşmesine dönüştürür.
  Map<String, dynamic> toJson() {
    return {'userId': userId, 'question': question};
  }
}

/// I Ching hexagram sonucu.
///
/// Backend DTO: IchingResultDto v1
class IchingResultDto {
  final int number;
  final String name;
  final String summary;
  final String advice;

  const IchingResultDto({
    required this.number,
    required this.name,
    required this.summary,
    required this.advice,
  });

  /// Backend JSON zarfının içindeki data alanını parse eder.
  factory IchingResultDto.fromJson(Map<String, dynamic> json) {
    return IchingResultDto(
      // NEDEN: Hexagram no 1-64 aralığındadır, Flutter lokalde isim listesi tutmaz.
      number: (json['number'] as num? ?? 1).toInt().clamp(1, 64),
      name: json['name'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      advice: json['advice'] as String? ?? '',
    );
  }
}
