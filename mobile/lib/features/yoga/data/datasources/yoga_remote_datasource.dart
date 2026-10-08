// Dosya: lib/features/yoga/data/datasources/yoga_remote_datasource.dart
// Amaç: Dio üzerinden ruh haline göre yoga listesi endpoint'ine istek atar.
// Backend bağı: GET /api/yoga/list?mood=yorgun (bkz docs/api-contract.md Bölüm 5)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/api_paths.dart';
import '../../../../core/network/api_response.dart';
import '../models/yoga_session_dto.dart';

/// Yoga listesi uzak veri kaynağı.
class YogaRemoteDatasource {
  final Dio _dio;

  YogaRemoteDatasource(this._dio);

  /// Belirtilen ruh haline uygun yoga seanslarını getirir.
  ///
  /// [mood] sözleşmedeki 5 değerden biri olmalıdır:
  /// `yorgun | stresli | mutlu | dengesiz | enerjik`.
  /// Başarılıysa liste döner, boş liste empty state'tir, zarf başarısızsa exception fırlatır.
  Future<List<YogaSessionDto>> fetchByMood(String mood) async {
    try {
      final response = await _dio.get(
        ApiPaths.yogaList,
        queryParameters: {'mood': mood},
      );
      final apiResponse = ApiResponse.fromJson(
        response.data as Map<String, dynamic>,
        (data) => (data as List)
            .map((e) => YogaSessionDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
      if (apiResponse.success && apiResponse.data != null) {
        return apiResponse.data!;
      }
      throw Exception(apiResponse.message ?? 'Yoga listesi alınamadı.');
    } on DioException catch (e) {
      debugPrint('Yoga fetch failed: ${e.type} ${e.response?.statusCode}');
      rethrow;
    }
  }
}
