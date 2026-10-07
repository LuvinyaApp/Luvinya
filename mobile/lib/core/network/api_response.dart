// Dosya: lib/core/network/api_response.dart
// Amaç: Backend'den dönen standart yanıt zarfı (success, data, message).
// Backend bağı: docs/api-contract.md Bölüm 0 (Standart Response Zarfı)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Backend'den dönen tüm HTTP 200/400 yanıtlarının kapsayıcı zarfı.
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;

  ApiResponse({
    required this.success,
    this.data,
    this.message,
  });

  /// JSON haritasından ApiResponse oluşturur.
  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic dataJson)? fromData,
  ) {
    return ApiResponse(
      success: json['success'] as bool? ?? false,
      data: json['data'] != null && fromData != null
          ? fromData(json['data'])
          : json['data'] as T?,
      message: json['message'] as String?,
    );
  }
}
