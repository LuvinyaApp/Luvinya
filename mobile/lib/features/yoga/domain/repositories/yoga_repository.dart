// Dosya: lib/features/yoga/domain/repositories/yoga_repository.dart
// Amaç: Yoga listesi repository sözleşmesi (domain katmanı).
// Backend bağı: GET /api/yoga/list?mood= (bkz docs/api-contract.md Bölüm 5)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import '../../data/models/yoga_session_dto.dart';

/// Yoga listesi için repository arayüzü.
abstract class YogaRepository {
  /// Ruh haline göre seans listesini getirir.
  Future<List<YogaSessionDto>> getByMood(String mood);
}
