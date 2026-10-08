// Dosya: lib/features/energy/domain/repositories/energy_repository.dart
// Amaç: Enerji dengesi repository sözleşmesi (domain katmanı).
// Backend bağı: GET /api/energy/today?userId= (bkz docs/api-contract.md Bölüm 3)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import '../../data/models/energy_dto.dart';

/// Enerji dengesi için repository arayüzü.
abstract class EnergyRepository {
  /// Kullanıcının bugünkü dengesini getirir.
  Future<EnergyDto> getToday(String userId);
}
