// Dosya: lib/core/utils/date_formatter.dart
// Amaç: Sözleşmedeki YYYY/MM/DD ve ISO8601 tarihleri için tek formatlayıcı.
// Backend bağı: docs/api-contract.md Bölüm 0 (Tarih: YYYY/MM/DD, saat: ISO8601 UTC)
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:intl/intl.dart';

/// Tarih formatlama yardımcıları.
///
/// NEDEN: Tarih formatı sözleşmede kilitli (YYYY/MM/DD). Backend kesin olarak
/// slash'li (/) format istemektedir. Her ekranda ayrı DateFormat yazmak yerine
/// tek merkezden yönetilir.
abstract final class DateFormatter {
  static final DateFormat _apiDay = DateFormat('yyyy/MM/dd');

  /// [DateTime] değerini API'nin beklediği `YYYY/MM/DD` formatına çevirir.
  static String toApiDay(DateTime date) => _apiDay.format(date);

  /// `YYYY/MM/DD` string'ini güvenli parse eder, bozuksa null döner.
  static DateTime? tryParseApiDay(String raw) {
    try {
      return _apiDay.parseStrict(raw);
    } catch (_) {
      return null;
    }
  }
}
