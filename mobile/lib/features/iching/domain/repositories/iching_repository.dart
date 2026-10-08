// Dosya: lib/features/iching/domain/repositories/iching_repository.dart
// Amaç: I Ching repository sözleşmesi (domain katmanı).
// Backend bağı: POST /api/iching/cast (bkz docs/api-contract.md Bölüm 4)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import '../../data/models/iching_dto.dart';

/// I Ching kehaneti için repository arayüzü.
abstract class IchingRepository {
  /// Soruya karşılık hexagram çeker.
  Future<IchingResultDto> cast(IchingCastRequestDto request);
}
