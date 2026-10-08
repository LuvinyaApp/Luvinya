// Dosya: lib/features/iching/data/repositories/iching_repository_impl.dart
// Amaç: Iching repository uygulaması (doğrudan backend, lokal liste yok).
// Backend bağı: IchingRemoteDatasource üzerinden docs/api-contract.md Bölüm 4
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import '../../domain/repositories/iching_repository.dart';
import '../datasources/iching_remote_datasource.dart';
import '../models/iching_dto.dart';

/// Iching repository uygulaması.
///
/// NEDEN: Hexagram isimleri Flutter'da tutulmaz, backend'den gelen gösterilir.
// TODO(BACKEND): POST /api/iching/cast henüz backend'de yok (denetim raporu kritik #1).
class IchingRepositoryImpl implements IchingRepository {
  final IchingRemoteDatasource remoteDatasource;

  IchingRepositoryImpl({required this.remoteDatasource});

  @override
  Future<IchingResultDto> cast(IchingCastRequestDto request) {
    return remoteDatasource.cast(request);
  }
}
