// Dosya: lib/core/network/dio_client.dart
// Amaç: Uygulama genelinde tekil Dio HTTP istemcisi ve Auth interceptor yapılandırması.
// Backend bağı: docs/api-contract.md (Base URL: http://10.0.2.2:5000/api)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/api_paths.dart';
import '../storage/secure_storage_service.dart';

/// Dio istemcisi sağlayıcısı (Riverpod Provider).
final dioClientProvider = Provider<Dio>((ref) {
  final storageService = ref.watch(secureStorageServiceProvider);
  return createDioClient(storageService);
});

/// Tekil Dio istemcisini yapılandırıp döndürür.
///
/// [baseUrlOverride] testlerde sahte sunucu için kullanılır.
///
/// NEDEN: Backend /api prefix'i KULLANMAZ ve port 5073'te dinler; base URL
/// ApiPaths.baseUrl üzerinden tek merkezden yönetilir.
Dio createDioClient(SecureStorageService storageService,
    {String? baseUrlOverride}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrlOverride ?? ApiPaths.baseUrl,
      // NEDEN: learnings.md Gotcha 4 gereği mobil ağda sonsuz bekleme yasaktır (5sn).
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // NEDEN: Her giden isteğe güvenli depolamadaki JWT token'ı otomatik eklemek için interceptor eklenir.
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await storageService.getToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException error, handler) async {
        // NEDEN: 401 Unauthorized durumunda oturum temizlenir ve kullanıcı login'e düşülür.
        // TODO(BACKEND): Access token 15 dk geçerli (TokenService); refresh
        // endpoint'i eklenene kadar süre dolunca kullanıcı yeniden giriş yapar.
        if (error.response?.statusCode == 401) {
          await storageService.clearAuth();
        }
        return handler.next(error);
      },
    ),
  );

  return dio;
}
