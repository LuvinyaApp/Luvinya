// Dosya: lib/features/yoga/presentation/controllers/yoga_provider.dart
// Amaç: Ruh haline göre yoga listesini Riverpod üzerinden sunan provider'lar.
// Backend bağı: YogaRepository üzerinden GET /api/yoga/list (contract Bölüm 5)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/yoga_remote_datasource.dart';
import '../../data/models/yoga_session_dto.dart';
import '../../data/repositories/yoga_repository_impl.dart';
import '../../domain/repositories/yoga_repository.dart';

/// Yoga repository sağlayıcısı.
final yogaRepositoryProvider = Provider<YogaRepository>((ref) {
  final dio = ref.watch(dioClientProvider);
  return YogaRepositoryImpl(
    remoteDatasource: YogaRemoteDatasource(dio),
  );
});

/// Ruh haline göre yoga seanslarını getirir.
///
/// [mood] sözleşmedeki 5 değerden biridir.
/// Boş liste empty state'tir, uydurma seans eklenmez.
// TODO(BACKEND): Backend endpoint'i canlanınca gerçek liste akacak.
final yogaListProvider =
    FutureProvider.family<List<YogaSessionDto>, String>((ref, mood) async {
  final repository = ref.watch(yogaRepositoryProvider);
  return repository.getByMood(mood);
});
