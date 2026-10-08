#!/usr/bin/env bash
# ==============================================================================
# Luvinya Living Memory Bank & Kural Doğrulama Betiği
# ==============================================================================
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

ERRORS=0
WARNINGS=0

echo -e "${BLUE}=== [Luvinya Brain & Rule Verification] Başlatılıyor ===${NC}\n"

# 1. Zorunlu Brain Dosyalarının Kontrolü
echo -e "${YELLOW}1. Living Memory Bank Dosya Bütünlüğü Kontrol Ediliyor...${NC}"
REQUIRED_FILES=(
  "brain/README.md"
  "brain/context/project-brief.md"
  "brain/context/system-patterns.md"
  "brain/context/tech-context.md"
  "brain/context/activeContext.md"
  "brain/context/learnings.md"
  "brain/tasks/todo.md"
  "brain/tasks/in-progress.md"
  "brain/tasks/completed.md"
  "brain/mocks/auth_register_response.json"
  "brain/mocks/auth_login_response.json"
  "brain/mocks/horoscope_daily_response.json"
  "brain/mocks/energy_today_response.json"
  "brain/mocks/iching_cast_response.json"
  "brain/mocks/yoga_list_response.json"
)

for file in "${REQUIRED_FILES[@]}"; do
  if [ -f "$file" ]; then
    echo -e "  ${GREEN}✓${NC} $file mevcut"
  else
    echo -e "  ${RED}✗ EKSİK:${NC} $file bulunamadı!"
    ERRORS=$((ERRORS + 1))
  fi
done

# 2. Katı Kural Kontrolü: backend/ dizinine AI dokunamaz
echo -e "\n${YELLOW}2. Rol Sınırları ve Backend İzolasyonu Kontrol Ediliyor...${NC}"
if git status --porcelain | grep -E "^[MADRCU?]{1,2} backend/" > /dev/null 2>&1; then
  echo -e "  ${RED}✗ KATI KURAL İHLALİ:${NC} 'backend/' dizininde değişiklik tespit edildi! AI kesinlikle backend koduna dokunamaz."
  ERRORS=$((ERRORS + 1))
else
  echo -e "  ${GREEN}✓${NC} 'backend/' dizini temiz ve dokunulmamış."
fi

# 3. Yorum Satırı & Sahipsiz TODO Kontrolü (mobile/lib)
echo -e "\n${YELLOW}3. Sahipsiz TODO Kontrolü (mobile/lib)...${NC}"
if [ -d "mobile/lib" ]; then
  # Sadece TODO: olup arkasında (BACKEND) veya (AI) olmayanları ara
  ORPHAN_TODOS=$(grep -rn "TODO:" mobile/lib 2>/dev/null | grep -v "TODO(BACKEND)" | grep -v "TODO(AI)" || true)
  if [ -n "$ORPHAN_TODOS" ]; then
    echo -e "  ${YELLOW}⚠ UYARI: Sahipsiz TODO bulundu:${NC}"
    echo "$ORPHAN_TODOS"
    WARNINGS=$((WARNINGS + 1))
  else
    echo -e "  ${GREEN}✓${NC} Sahipsiz TODO yok. Tüm TODO'lar etiketli."
  fi
fi

# 4. JSON Mock Sözleşme Geçerliliği
echo -e "\n${YELLOW}4. Mock JSON Sözleşme Geçerliliği...${NC}"
PYTHON_BIN=""
if python --version > /dev/null 2>&1; then
  PYTHON_BIN="python"
elif python3 --version > /dev/null 2>&1; then
  PYTHON_BIN="python3"
fi

for mock in brain/mocks/*.json; do
  if [ -f "$mock" ]; then
    if $PYTHON_BIN -m json.tool "$mock" > /dev/null 2>&1; then
      echo -e "  ${GREEN}✓${NC} $mock geçerli JSON."
    else
      echo -e "  ${RED}✗ GEÇERSİZ JSON:${NC} $mock sözdizimi hatalı!"
      ERRORS=$((ERRORS + 1))
    fi
  fi
done

# Sonuç Raporu
echo -e "\n=================================================="
if [ $ERRORS -eq 0 ]; then
  echo -e "${GREEN}✓ DOĞRULAMA BAŞARILI! (Hata: 0, Uyarı: $WARNINGS)${NC}"
  echo -e "Living Memory Bank ve AGENTS.md kuralları tam uyumlu."
  exit 0
else
  echo -e "${RED}✗ DOĞRULAMA BAŞARISIZ! ($ERRORS kritik hata tespit edildi)${NC}"
  exit 1
fi
