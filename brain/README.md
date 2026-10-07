# AI & DEVELOPER LIVING MEMORY BANK (İKİNCİ BEYİN)
## Luvinya Geliştirme Yönetim Merkezi

Bu klasör, **Luvinya** (Kadın Spiritüel & Wellness Mobil Uygulaması) projesinin yaşayan hafıza bankasıdır (*Living Memory Bank*). Projenin vizyonu, mimari kararları (ADR), aktif görevleri, teknik kısıtları, kullanıcı araştırmaları, API mock şablonları ve canlı seans notları burada tek bir standart altında tutulur.

---

## 📁 Dizin Mimarisi

```
brain/
├── README.md               # Bu kılavuz ve klasör haritası
│
├── context/                # Projenin değişmez ve yaşayan bağlamı
│   ├── activeContext.md    # [YENİ] Canlı oturum köprüsü (Şu anki odak, son 3 adım, blokajlar)
│   ├── learnings.md        # [YENİ] Öğrenilen dersler & tuzaklar (Episodik hafıza)
│   ├── project-brief.md    # Vizyon, kadın wellness felsefesi, hedef kitle ve ana modüller
│   ├── system-patterns.md  # Flutter mimarisi (Feature-first), Riverpod, Dio ve UI standartları
│   └── tech-context.md     # Teknoloji yığını, kütüphaneler, Termux kısıtları ve CI/CD
│
├── tasks/                  # Görev ve İlerleme Yönetimi
│   ├── todo.md             # Sıradaki özellikler, ekranlar, backlog ve fazlar
│   ├── in-progress.md      # Şu an aktif üzerinde çalışılan sprint/görev
│   └── completed.md        # Tamamlanan işler, çözülen hatalar ve tarihçe
│
├── decisions/              # Mimari Karar Kayıtları (ADR - Architecture Decision Records)
│   ├── 0001-flutter-riverpod-feature-first-architecture.md
│   ├── 0002-cloud-build-ci-cd-and-termux-safety.md
│   └── 0003-secure-token-storage-and-dio-interceptor.md
│
├── mocks/                  # [YENİ] docs/api-contract.md uyumlu JSON fixture'ları
│   ├── auth_login_response.json
│   ├── auth_register_response.json
│   ├── energy_today_response.json
│   ├── horoscope_daily_response.json
│   ├── iching_cast_response.json
│   └── yoga_list_response.json
│
├── research/               # Kapsamlı Araştırma Notları ve Tasarım Rehberleri
│   ├── wellness-spiritual-uiux-patterns.md # Mistik & kadın odaklı UI/UX kılavuzu
│   └── api-contract-and-sync-strategy.md   # Backend sözleşmesi ve offline stratejisi
│
└── scratchpad/             # Geçici Düşünce Alanı & Karalamalar
    └── active-scratch.md   # Hızlı denemeler, renk paletleri ve taslak notları
```

---

## 📌 Çalışma Kuralları ve Protokol

1. **İşe Başlarken (Context Hydration):**
   - Her oturumda veya yeni bir aşamada ilk olarak **`brain/context/activeContext.md`** ve `brain/context/learnings.md` okunur.
   - Yapılacak iş `tasks/todo.md`'den `tasks/in-progress.md`'ye taşınır ve `activeContext.md` güncellenir.
2. **Kritik Mimari Kararlarda (ADR):**
   - Yeni bir kütüphane eklendiğinde veya temel mimari değiştiğinde `decisions/` altına yeni bir ADR dosyası açılır.
3. **Rol Sınırlarına Sadakat:**
   - AI Agent ve mobil ekip **sadece** `mobile/` ve `docs/` altında çalışır; `backend/` dizinine kod yazılmaz.
   - Backend henüz canlı değilse `brain/mocks/` klasöründeki resmi sözleşme fixture'ları test amaçlı kullanılır.
4. **Oturum Bittiğinde & PR Öncesi (Doğrulama Kapısı):**
   - `./scripts/verify-brain.sh` çalıştırılarak dosya bütünlüğü, backend izolasyonu ve TODO etiketleri doğrulanır.
   - Yapılan iş `tasks/completed.md` ve `activeContext.md`'ye işlenir.
