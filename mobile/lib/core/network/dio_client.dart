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
Dio createDioClient(SecureStorageService storageService) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiPaths.defaultBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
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
        // NEDEN: 401 Unauthorized durumunda oturum temizlenir ve kullanıcı login'e düşürülür.
        if (error.response?.statusCode == 401) {
          await storageService.clearAuth();
        }
        return handler.next(error);
      },
    ),
  );

  return dio;
}
