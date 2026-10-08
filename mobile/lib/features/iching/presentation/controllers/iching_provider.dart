// Dosya: lib/features/iching/presentation/controllers/iching_provider.dart
// Amaç: I Ching kehanet aksiyonunu yöneten Riverpod controller.
// Backend bağı: IchingRepository üzerinden POST /api/iching/cast (contract Bölüm 4)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/iching_remote_datasource.dart';
import '../../data/models/iching_dto.dart';
import '../../data/repositories/iching_repository_impl.dart';
import '../../domain/repositories/iching_repository.dart';

/// Iching repository sağlayıcısı.
final ichingRepositoryProvider = Provider<IchingRepository>((ref) {
  final dio = ref.watch(dioClientProvider);
  return IchingRepositoryImpl(
    remoteDatasource: IchingRemoteDatasource(dio),
  );
});

/// Kehanet controller sağlayıcısı.
///
/// NEDEN: Sikke atma bir aksiyondur (form + buton), FutureProvider yetmez,
/// AsyncNotifier/StateNotifier gerekir.
final ichingControllerProvider =
    StateNotifierProvider<IchingController, AsyncValue<IchingResultDto?>>(
  (ref) {
    final repository = ref.watch(ichingRepositoryProvider);
    return IchingController(repository);
  },
);

/// I Ching atış iş mantığı ve UI durumları.
class IchingController extends StateNotifier<AsyncValue<IchingResultDto?>> {
  final IchingRepository _repository;

  IchingController(this._repository)
      : super(const AsyncValue.data(null));

  /// Soruya karşılık hexagram çeker.
  Future<void> cast({required String userId, required String question}) async {
    state = const AsyncValue.loading();
    try {
      final request =
          IchingCastRequestDto(userId: userId, question: question);
      final result = await _repository.cast(request);
      state = AsyncValue.data(result);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Sonucu temizler (yeni soru öncesi).
  void reset() {
    state = const AsyncValue.data(null);
  }
}
