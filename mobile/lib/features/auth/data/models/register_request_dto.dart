// Dosya: lib/features/auth/data/models/register_request_dto.dart
// Amaç: Kullanıcı kayıt isteği DTO modeli (C# UserRegisterDTO karşılığı).
// Backend bağı: POST /Auth/Register (bkz docs/api-contract.md v2)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Yeni kullanıcı kaydı için backend'e gönderilen istek gövdesi.
///
/// Backend DTO: UserRegisterDTO(username, email, password, date, gender)
/// TODO(BACKEND): Sözleşmedeki 'name'/'birthDate' alanları backend'de yok;
/// backend 'username' ve 'date' bekler. Backend düzelirse alan adları güncellenecek.
class RegisterRequestDto {
  final String name;
  final String email;
  final String password;
  final String birthDate; // Format: YYYY/MM/DD
  final String gender; // UI: 'female' | 'male' | 'other'

  const RegisterRequestDto({
    required this.name,
    required this.email,
    required this.password,
    required this.birthDate,
    required this.gender,
  });

  /// Backend'in beklediği JSON sözleşmesine dönüştürür.
  Map<String, dynamic> toJson() {
    return {
      'username': name,
      'email': email,
      'password': password,
      'date': birthDate,
      'gender': _genderCode(gender),
    };
  }

  /// UI cinsiyet anahtarını backend enum değerine çevirir.
  ///
  /// NEDEN: Backend'de Gender enum'u sayısal değerlerden oluşur
  /// (Erkek=1, Kadın=2, Belirtilmemiş=3) ve Program.cs'de
  /// JsonStringEnumConverter tanımlı olmadığı için sayı beklenir;
  /// 'female' string gönderilerse model bağlama 400 ile başarısız olur.
  /// TODO(BACKEND): Backend'e enum string converter eklenirse bu gönderim
  /// 'female'/'male'/'other' olarak sadeleşebilir.
  static int _genderCode(String genderKey) {
    switch (genderKey) {
      case 'male':
        return 1; // Gender.Erkek
      case 'female':
        return 2; // Gender.Kadın
      default:
        return 3; // Gender.Belirtilmemiş
    }
  }
}
