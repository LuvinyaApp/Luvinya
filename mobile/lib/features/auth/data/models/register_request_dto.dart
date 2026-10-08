// Dosya: lib/features/auth/data/models/register_request_dto.dart
// Amaç: Kullanıcı kayıt isteği DTO modeli (C# RegisterRequest karşılığı).
// Backend bağı: POST /api/auth/register (bkz docs/api-contract.md Bölüm 1)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Yeni kullanıcı kaydı için backend'e gönderilen istek gövdesi.
///
/// Backend DTO: RegisterRequest v1
/// TODO(BACKEND): Doğum saati (birthTime) ve yeri (birthPlace) kaldırıldı; yerine 'gender' ('female' | 'male' | 'other') alanı eklendi.
class RegisterRequestDto {
  final String name;
  final String email;
  final String password;
  final String birthDate; // Format: YYYY/MM/DD
  final String gender; // 'female', 'male', 'other'

  const RegisterRequestDto({
    required this.name,
    required this.email,
    required this.password,
    required this.birthDate,
    required this.gender,
  });

  /// Backend'in beklediği JSON sözleşmesine dönüştürür.
  /// NEDEN: Backend hem camelCase sözleşmesini ('name', 'birthDate') hem de
  /// UserRegisterDTO ('username', 'date') parametrelerini sorunsuz karşılasın
  /// diye her iki anahtar da güvenli şekilde eklenir.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'username': name,
      'email': email,
      'password': password,
      'birthDate': birthDate,
      'date': birthDate,
      'gender': gender,
    };
  }
}
