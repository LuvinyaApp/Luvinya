// Dosya: lib/features/yoga/data/repositories/yoga_repository_impl.dart
// Amaç: Yoga repository uygulaması (doğrudan backend, gömülü liste yok).
// Backend bağı: YogaRemoteDatasource üzerinden docs/api-contract.md Bölüm 5
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import '../../domain/repositories/yoga_repository.dart';
import '../datasources/yoga_remote_datasource.dart';
import '../models/yoga_session_dto.dart';

/// Yoga repository uygulaması.
///
/// NEDEN: Offline destek sadece backend yanıtının Hive kopyasıdır.
// TODO(BACKEND): GET /api/yoga/list henüz backend'de yok (denetim raporu kritik #1).
// TODO(AI): Hive kutusu açılınca liste yanıtını mood anahtarıyla cache'le.
class YogaRepositoryImpl implements YogaRepository {
  final YogaRemoteDatasource remoteDatasource;

  YogaRepositoryImpl({required this.remoteDatasource});

  @override
  Future<List<YogaSessionDto>> getByMood(String mood) {
    return remoteDatasource.fetchByMood(mood);
  }
}
