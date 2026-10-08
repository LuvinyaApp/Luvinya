// Dosya: lib/features/horoscope/data/datasources/horoscope_remote_datasource.dart
// Amaç: Dio üzerinden günlük burç endpoint'ine ağ istekleri atar.
// Backend bağı: GET /api/horoscope/daily?sign=taurus (bkz docs/api-contract.md Bölüm 2)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/api_paths.dart';
import '../../../../core/network/api_response.dart';
import '../models/daily_horoscope_dto.dart';

/// Günlük burç uzak veri kaynağı.
class HoroscopeRemoteDatasource {
  final Dio _dio;

  HoroscopeRemoteDatasource(this._dio);

  /// Belirtilen burç için günlük yorumu getirir.
  ///
  /// [sign] küçük harf İngilizce burç adı olmalıdır (örn: 'taurus').
  /// Başarılıysa [DailyHoroscopeDto] döner, zarf başarısızsa exception fırlatır.
  Future<DailyHoroscopeDto> fetchDaily(String sign) async {
    try {
      final response = await _dio.get(
        ApiPaths.dailyHoroscope,
        // NEDEN: sign query param olarak gönderilir, path'e gömülmez.
        queryParameters: {'sign': sign.toLowerCase()},
      );
      final apiResponse = ApiResponse.fromJson(
        response.data as Map<String, dynamic>,
        (data) => DailyHoroscopeDto.fromJson(data as Map<String, dynamic>),
      );
      if (apiResponse.success && apiResponse.data != null) {
        return apiResponse.data!;
      }
      throw Exception(apiResponse.message ?? 'Burç verisi alınamadı.');
    } on DioException catch (e) {
      // NEDEN: Teknik detay kullanıcıya gösterilmez, loglanır ve dostane mesaj verilir.
      debugPrint('Horoscope fetch failed: ${e.type} ${e.response?.statusCode}');
      rethrow;
    }
  }
}
