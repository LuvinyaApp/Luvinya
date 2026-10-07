// Dosya: lib/features/auth/data/models/register_request_dto.dart
// Amaç: Kullanıcı kayıt isteği DTO modeli (C# RegisterRequest karşılığı).
// Backend bağı: POST /api/auth/register (bkz docs/api-contract.md Bölüm 1)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Yeni kullanıcı kaydı için backend'e gönderilen istek gövdesi.
///
/// Backend DTO: RegisterRequest v1
class RegisterRequestDto {
  final String name;
  final String email;
  final String password;
  final String birthDate; // Format: YYYY-MM-DD
  final String? birthTime; // Örn: "14:30"
  final String? birthPlace;

  const RegisterRequestDto({
    required this.name,
    required this.email,
    required this.password,
    required this.birthDate,
    this.birthTime,
    this.birthPlace,
  });

  /// Backend'in beklediği JSON sözleşmesine dönüştürür.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'birthDate': birthDate,
      if (birthTime != null) 'birthTime': birthTime,
      if (birthPlace != null) 'birthPlace': birthPlace,
    };
  }
}
