// Dosya: lib/features/horoscope/presentation/controllers/horoscope_provider.dart
// Amaç: Günlük burç verisini Riverpod üzerinden sunan provider'lar.
// Backend bağı: HoroscopeRepository üzerinden GET /api/horoscope/daily (contract Bölüm 2)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/horoscope_remote_datasource.dart';
import '../../data/models/daily_horoscope_dto.dart';
import '../../data/repositories/horoscope_repository_impl.dart';
import '../../domain/repositories/horoscope_repository.dart';

/// Horoscope repository sağlayıcısı.
final horoscopeRepositoryProvider = Provider<HoroscopeRepository>((ref) {
  final dio = ref.watch(dioClientProvider);
  return HoroscopeRepositoryImpl(
    remoteDatasource: HoroscopeRemoteDatasource(dio),
  );
});

/// Belirtilen burç için günlük yorumu getirir.
///
/// NEDEN: Basit asenkron çekmede FutureProvider yeterlidir, form aksiyonu yoktur.
// TODO(BACKEND): Backend endpoint'i canlanınca gerçek veri akacak, şu an hata state'i beklenir.
final dailyHoroscopeProvider = FutureProvider.family<DailyHoroscopeDto, String>(
  (ref, sign) async {
    final repository = ref.watch(horoscopeRepositoryProvider);
    return repository.getDaily(sign);
  },
);
