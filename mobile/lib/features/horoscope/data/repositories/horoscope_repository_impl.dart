// Dosya: lib/features/horoscope/data/repositories/horoscope_repository_impl.dart
// Amaç: Horoscope repository uygulaması (doğrudan backend, gömülü veri yok).
// Backend bağı: HoroscopeRemoteDatasource üzerinden docs/api-contract.md Bölüm 2
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import '../../domain/repositories/horoscope_repository.dart';
import '../datasources/horoscope_remote_datasource.dart';
import '../models/daily_horoscope_dto.dart';

/// Horoscope repository uygulaması.
///
/// NEDEN: AGENTS.md veri kuralı gereği production kodunda fallback/demo veri
/// yasaktır. Backend hatasında exception yukarı taşınır, UI Tekrar dene gösterir.
// TODO(BACKEND): GET /api/horoscope/daily henüz backend'de yok (denetim raporu kritik #1).
class HoroscopeRepositoryImpl implements HoroscopeRepository {
  final HoroscopeRemoteDatasource remoteDatasource;

  HoroscopeRepositoryImpl({required this.remoteDatasource});

  @override
  Future<DailyHoroscopeDto> getDaily(String sign) {
    return remoteDatasource.fetchDaily(sign);
  }
}
