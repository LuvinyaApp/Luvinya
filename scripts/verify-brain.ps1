# Luvinya Living Memory Bank & Kural Doğrulama Betiği (PowerShell)
$ErrorActionPreference = "Stop"

$ErrorsCount = 0
$WarningsCount = 0

Write-Host "=== [Luvinya Brain & Rule Verification - PowerShell] Başlatılıyor ===" -ForegroundColor Cyan

# 1. Zorunlu Brain Dosyalarının Kontrolü
Write-Host "`n1. Living Memory Bank Dosya Bütünlüğü Kontrol Ediliyor..." -ForegroundColor Yellow
$RequiredFiles = @(
  "brain/README.md",
  "brain/context/project-brief.md",
  "brain/context/system-patterns.md",
  "brain/context/tech-context.md",
  "brain/context/activeContext.md",
  "brain/context/learnings.md",
  "brain/tasks/todo.md",
  "brain/tasks/in-progress.md",
  "brain/tasks/completed.md",
  "brain/mocks/auth_register_response.json",
  "brain/mocks/auth_login_response.json",
  "brain/mocks/horoscope_daily_response.json",
  "brain/mocks/energy_today_response.json",
  "brain/mocks/iching_cast_response.json",
  "brain/mocks/yoga_list_response.json"
)

foreach ($f in $RequiredFiles) {
  if (Test-Path $f) {
    Write-Host "  [OK] $f mevcut" -ForegroundColor Green
  } else {
    Write-Host "  [HATA] $f bulunamadı!" -ForegroundColor Red
    $ErrorsCount++
  }
}

# 2. Katı Kural Kontrolü: backend/ dizinine AI dokunamaz
Write-Host "`n2. Rol Sınırları ve Backend İzolasyonu Kontrol Ediliyor..." -ForegroundColor Yellow
$BackendChanges = git status --porcelain | Select-String "backend/"
if ($BackendChanges) {
  Write-Host "  [KATI KURAL İHLALİ] 'backend/' dizininde değişiklik tespit edildi!" -ForegroundColor Red
  $ErrorsCount++
} else {
  Write-Host "  [OK] 'backend/' dizini temiz ve dokunulmamış." -ForegroundColor Green
}

# 3. Yorum Satırı & Sahipsiz TODO Kontrolü (mobile/lib)
Write-Host "`n3. Sahipsiz TODO Kontrolü (mobile/lib)..." -ForegroundColor Yellow
$OrphanTodos = Get-ChildItem -Path "mobile/lib" -Recurse -Filter "*.dart" | Select-String "TODO:" | Where-Object { $_.Line -notmatch "TODO\(BACKEND\)" -and $_.Line -notmatch "TODO\(AI\)" }
if ($OrphanTodos) {
  Write-Host "  [UYARI] Sahipsiz TODO bulundu:" -ForegroundColor Yellow
  $OrphanTodos | ForEach-Object { Write-Host "   $($_.Filename):$($_.LineNumber) $($_.Line)" }
  $WarningsCount++
} else {
  Write-Host "  [OK] Sahipsiz TODO yok. Tüm TODO'lar etiketli." -ForegroundColor Green
}

# 4. JSON Mock Sözleşme Geçerliliği
Write-Host "`n4. Mock JSON Sözleşme Geçerliliği..." -ForegroundColor Yellow
Get-ChildItem -Path "brain/mocks" -Filter "*.json" | ForEach-Object {
  try {
    $content = Get-Content $_.FullName -Raw | ConvertFrom-Json
    Write-Host "  [OK] $($_.Name) geçerli JSON." -ForegroundColor Green
  } catch {
    Write-Host "  [HATA] $($_.Name) geçersiz JSON!" -ForegroundColor Red
    $ErrorsCount++
  }
}

Write-Host "`n==================================================" -ForegroundColor Cyan
if ($ErrorsCount -eq 0) {
  Write-Host "[BAŞARILI] Hata: 0, Uyarı: $WarningsCount. Living Memory Bank ve AGENTS.md tam uyumlu!" -ForegroundColor Green
  exit 0
} else {
  Write-Host "[BAŞARISIZ] $ErrorsCount kritik hata tespit edildi!" -ForegroundColor Red
  exit 1
}
