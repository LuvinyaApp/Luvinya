// Dosya: lib/features/energy/data/repositories/energy_repository_impl.dart
// Amaç: Energy repository uygulaması (doğrudan backend, gömülü veri yok).
// Backend bağı: EnergyRemoteDatasource üzerinden docs/api-contract.md Bölüm 3
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import '../../domain/repositories/energy_repository.dart';
import '../datasources/energy_remote_datasource.dart';
import '../models/energy_dto.dart';

/// Energy repository uygulaması.
///
/// NEDEN: Cache sadece backend cevabının Hive kopyası olabilir, uydurma skor yazılmaz.
// TODO(BACKEND): GET /api/energy/today henüz backend'de yok (denetim raporu kritik #1).
// TODO(AI): Hive kutusu açılınca son başarılı yanıtı cache'leyip offline'da göster.
class EnergyRepositoryImpl implements EnergyRepository {
  final EnergyRemoteDatasource remoteDatasource;

  EnergyRepositoryImpl({required this.remoteDatasource});

  @override
  Future<EnergyDto> getToday(String userId) {
    return remoteDatasource.fetchToday(userId);
  }
}
