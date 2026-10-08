// Dosya: lib/features/energy/presentation/controllers/energy_provider.dart
// Amaç: Yin-Yang enerji dengesini Riverpod üzerinden sunan provider'lar.
// Backend bağı: EnergyRepository üzerinden GET /api/energy/today (contract Bölüm 3)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/energy_remote_datasource.dart';
import '../../data/models/energy_dto.dart';
import '../../data/repositories/energy_repository_impl.dart';
import '../../domain/repositories/energy_repository.dart';

/// Energy repository sağlayıcısı.
final energyRepositoryProvider = Provider<EnergyRepository>((ref) {
  final dio = ref.watch(dioClientProvider);
  return EnergyRepositoryImpl(
    remoteDatasource: EnergyRemoteDatasource(dio),
  );
});

/// Kullanıcının bugünkü enerji dengesini getirir.
///
/// [userId] login sonrası alınan kendi kullanıcı kimliğidir.
// TODO(BACKEND): Backend endpoint'i canlanınca gerçek veri akacak.
final todayEnergyProvider = FutureProvider.family<EnergyDto, String>(
  (ref, userId) async {
    final repository = ref.watch(energyRepositoryProvider);
    return repository.getToday(userId);
  },
);
