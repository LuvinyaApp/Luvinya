// Dosya: lib/features/auth/data/models/register_request_dto.dart
// Amaç: Kullanıcı kayıt isteği DTO modeli (C# UserRegisterDTO karşılığı).
// Backend bağı: POST /Auth/Register (bkz docs/api-contract.md v3)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

/// Yeni kullanıcı kaydı için backend'e gönderilen istek gövdesi.
///
/// Backend DTO: UserRegisterDTO(username, email, password, date, gender)
/// NEDEN: İlk alan gerçek isim değil, backend'deki unique `username` alanıdır.
/// Benzersizlik sunucuda denetlenir (UserManager.KullaniciMusaitMi); istemci
/// sadece formatı önden eler, çakışma mesajını backend'den gösterir.
/// NEDEN: Her kişide tek kullanıcı adı olur; giriş ve karşılama metninde
/// aynı değer kullanılır (login `Username ==` ile birebir arar).
class RegisterRequestDto {
  final String username;
  final String email;
  final String password;
  final String birthDate; // Format: YYYY/MM/DD
  final String gender; // UI: 'female' | 'male' | 'other'

  const RegisterRequestDto({
    required this.username,
    required this.email,
    required this.password,
    required this.birthDate,
    required this.gender,
  });

  /// Backend'in beklediği JSON sözleşmesine dönüştürür.
  Map<String, dynamic> toJson() {
    return {
      'username': username.trim(),
      'email': email,
      'password': password,
      'date': birthDate,
      'gender': _genderCode(gender),
    };
  }

  /// Kayıt ekranındaki kullanıcı adı alanının önden format denetimi.
  ///
  /// [value] ham kullanıcı girdisi; boşluklar kırpılır.
  /// NEDEN: Benzersizlik sunucuda bilinir, istemcide bilinemez. Burada sadece
  /// yazım kuralı elenir (en az 2 karakter, harf/rakam/nokta/alt çizgi) ki
  /// gereksiz ağ isteği atılmasın. Çakışma 400'ü repository gösterir.
  /// NEDEN: Alt sınır backend sözleşmesindeki `Username (min 2, unique)`
  /// kuralıyla aynıdır (bkz docs/api-contract.md Bölüm 1); backend min 2
  /// kabul ederken istemcinin 3 istemesi geçerli adları haksız yere elerdi.
  static String? validateUsername(String? value) {
    final clean = (value ?? '').trim();
    if (clean.isEmpty) return 'empty';
    if (clean.length < 2) return 'tooShort';
    // NEDEN: Boşluk ve özel karakterler backend eşleşmesini bozar
    // (login `Username ==` ile birebir arar); önden engellenir.
    if (!RegExp(r'^[a-zA-Z0-9._]+$').hasMatch(clean)) return 'invalidChars';
    return null;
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
