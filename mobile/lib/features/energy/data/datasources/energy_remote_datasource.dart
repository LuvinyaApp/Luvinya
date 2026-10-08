// Dosya: lib/features/energy/data/datasources/energy_remote_datasource.dart
// Amaç: Dio üzerinden enerji dengesi endpoint'ine ağ istekleri atar.
// Backend bağı: GET /api/energy/today?userId={guid} (bkz docs/api-contract.md Bölüm 3)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/api_paths.dart';
import '../../../../core/network/api_response.dart';
import '../models/energy_dto.dart';

/// Enerji dengesi uzak veri kaynağı.
class EnergyRemoteDatasource {
  final Dio _dio;

  EnergyRemoteDatasource(this._dio);

  /// Kullanıcının bugünkü Yin-Yang dengesini getirir.
  ///
  /// [userId] login sonrası alınan kendi kullanıcı kimliğidir.
  /// Başarılıysa [EnergyDto] döner, zarf başarısızsa exception fırlatır.
  Future<EnergyDto> fetchToday(String userId) async {
    try {
      final response = await _dio.get(
        ApiPaths.dailyEnergy,
        // NEDEN: Başkasının userId'si ile istek atılmaz, sadece kendi userId kullanılır.
        queryParameters: {'userId': userId},
      );
      final apiResponse = ApiResponse.fromJson(
        response.data as Map<String, dynamic>,
        (data) => EnergyDto.fromJson(data as Map<String, dynamic>),
      );
      if (apiResponse.success && apiResponse.data != null) {
        return apiResponse.data!;
      }
      throw Exception(apiResponse.message ?? 'Enerji verisi alınamadı.');
    } on DioException catch (e) {
      debugPrint('Energy fetch failed: ${e.type} ${e.response?.statusCode}');
      rethrow;
    }
  }
}
