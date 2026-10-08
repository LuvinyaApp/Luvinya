// Dosya: lib/features/iching/data/datasources/iching_remote_datasource.dart
// Amaç: Dio üzerinden I Ching kehanet endpoint'ine ağ istekleri atar.
// Backend bağı: POST /api/iching/cast (bkz docs/api-contract.md Bölüm 4)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/api_paths.dart';
import '../../../../core/network/api_response.dart';
import '../models/iching_dto.dart';

/// I Ching uzak veri kaynağı.
class IchingRemoteDatasource {
  final Dio _dio;

  IchingRemoteDatasource(this._dio);

  /// Soruya karşılık hexagram çeker.
  ///
  /// [request] kullanıcı kimliği ve soruyu taşır.
  /// Başarılıysa [IchingResultDto] döner, zarf başarısızsa exception fırlatır.
  Future<IchingResultDto> cast(IchingCastRequestDto request) async {
    try {
      final response = await _dio.post(
        ApiPaths.ichingCast,
        data: request.toJson(),
      );
      final apiResponse = ApiResponse.fromJson(
        response.data as Map<String, dynamic>,
        (data) => IchingResultDto.fromJson(data as Map<String, dynamic>),
      );
      if (apiResponse.success && apiResponse.data != null) {
        return apiResponse.data!;
      }
      throw Exception(apiResponse.message ?? 'Kehanet alınamadı.');
    } on DioException catch (e) {
      debugPrint('Iching cast failed: ${e.type} ${e.response?.statusCode}');
      rethrow;
    }
  }
}
