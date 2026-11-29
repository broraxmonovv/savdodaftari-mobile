# Savdo Up: upload kalit yaratish (bir marta) va imzolangan .aab tayyorlash.
# Ishga tushirish (loyiha ildizida):  powershell -ExecutionPolicy Bypass -File tool\make_release.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
$jks = Join-Path $root 'android\upload-keystore.jks'
$props = Join-Path $root 'android\key.properties'

if (-not (Test-Path $props)) {
  Write-Host 'Upload kalit yaratiladi. Parolni o''zingiz o''ylab toping va ALBATTA saqlab qo''ying (yo''qolsa tiklab bo''lmaydi).'
  $sec = Read-Host 'Kalit paroli (kamida 6 belgi)' -AsSecureString
  $pw = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))
  if ($pw.Length -lt 6) { throw 'Parol juda qisqa' }
  if (-not (Test-Path $jks)) {
    keytool -genkeypair -v -keystore $jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 `
      -alias upload -storepass $pw -keypass $pw -dname 'CN=Savdo Up, O=Savdo Up, C=UZ'
    if ($LASTEXITCODE -ne 0) { throw 'keytool xatosi' }
  }
  $lines = @("storePassword=$pw", "keyPassword=$pw", 'keyAlias=upload', 'storeFile=upload-keystore.jks')
  Set-Content -Path $props -Value $lines -Encoding ASCII
  Write-Host "Yaratildi: $jks va $props (ikkalasini ham zaxiraga saqlang, GitHub'ga yuklamang)."
}

flutter clean
flutter pub get
flutter build appbundle --release
Write-Host 'Tayyor: build\app\outputs\bundle\release\app-release.aab'
