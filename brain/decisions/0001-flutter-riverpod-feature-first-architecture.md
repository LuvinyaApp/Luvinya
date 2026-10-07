# ADR 0001: Flutter Riverpod ve Feature-First Mimarisi

## Durum
Kabul Edildi (Accepted)

## Tarih
2026-10-07

## Karar Özeti ve Arka Plan
Luvinya projesinde modüllerin (Burç, Enerji, I Ching, Yoga, Auth) bağımsız, test edilebilir ve sürdürülebilir olması gerekmektedir. Ek olarak projenin yapay zeka destekli geliştirme süreçlerinde dosya karmaşasını önlemek adına modüler bir yapı şarttır.

Bu doğrultuda:
1. **Mimari:** Dikey dilimlenmiş (Feature-First) mimari (`lib/features/<feature>/{data,domain,presentation}`) seçildi.
2. **Durum Yönetimi (State Management):** BLoC'un aşırı boilerplate kod yükü ve GetX'in test edilebilirlik/tip güvenliği zayıflıkları yerine modern Flutter ekosisteminin standardı olan **Riverpod (v2+)** tercih edildi.

## Gerekçeler ve Avantajlar
- **Bağımsızlık:** Her modül (örneğin `horoscope`) kendi DTO'sunu, repository'sini ve ekranlarını barındırır. Bir modülde yapılan değişiklik diğerini etkilemez.
- **Tip Güvenliği ve Derleme Zamanı Kontrolü:** Riverpod, `BuildContext` bağımlılığı olmadan global güvenli provider tanımlamayı sağlar ve hafıza sızıntılarını (autoDispose ile) otomatik engeller.
- **Yorum Satırı ve Kod Okunabilirliği:** Backend geliştiricisi `yalnizkodlamaci` Flutter kodunu incelerken ilgili özelliğin tüm bileşenlerini tek bir klasör altında kolayca takip edebilir.
