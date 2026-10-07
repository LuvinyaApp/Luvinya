#!/usr/bin/env bash
# Dosya: scripts/get-apk.sh
# Amaç: GitHub Actions tarafından derlenen son APK'yı telefona indirir ve yükleme ekranını açar.
# Sahip: AI Agent + Winterus20

set -e

DEST_DIR="$HOME/storage/downloads/luvinya"
mkdir -p "$DEST_DIR"

echo "🔍 En son başarılı APK derlemesi kontrol ediliyor..."
RUN_ID=$(gh run list --workflow=build-apk.yml --status=success --limit=1 --json databaseId -q '.[0].databaseId')

if [ -z "$RUN_ID" ] || [ "$RUN_ID" = "null" ]; then
  echo "⚠️ Henüz tamamlanmış başarılı bir APK derlemesi bulunamadı."
  echo "GitHub Actions sekmesinden derlemenin bitmesini bekleyin veya 'gh run watch' çalıştırın."
  exit 1
fi

echo "⬇️ APK indiriliyor (Run ID: $RUN_ID)..."
gh run download "$RUN_ID" -n luvinya-apk -D "$DEST_DIR"

APK_PATH=$(find "$DEST_DIR" -name "*.apk" | head -n 1)

if [ -n "$APK_PATH" ]; then
  echo "✅ APK başarıyla indirildi: $APK_PATH"
  echo "🚀 Telefonun yükleme ekranı açılıyor..."
  if command -v termux-open >/dev/null 2>&1; then
    termux-open "$APK_PATH"
  else
    echo "Lütfen telefonunuzun 'İndirilenler/luvinya' klasöründen APK'ya tıklayarak kurun."
  fi
else
  echo "❌ APK dosyası zip içinde bulunamadı."
  exit 1
fi
