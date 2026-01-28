# tooling/test.ps1 - CTest ile test çalıştır
# ═══════════════════════════════════════════════════════════════════════════════
# Kullanım:
#   .\tooling\test.ps1 -Path cpp17_repos\Concurrency
#   .\tooling\test.ps1 -Path cpp17_repos\benchmark -Filter ".*Basic.*"
#   .\tooling\test.ps1 -Path cpp17_repos\litecask -Verbose -Repeat
# ═══════════════════════════════════════════════════════════════════════════════

param(
    [string]$Path = ".",
    [string]$Preset = "",           # CTest preset
    [string]$Config = "Release",    # Build configuration
    [string]$Filter = "",           # Test filtresi (regex)
    [switch]$Verbose,               # Detaylı çıktı
    [switch]$Repeat,                # Başarısız testleri tekrarla
    [switch]$List,                  # Sadece testleri listele
    [int]$Jobs = 0                  # Paralel test sayısı
)

$ErrorActionPreference = "Stop"

# Hedef dizini çözümle
$targetPath = Resolve-Path $Path -ErrorAction SilentlyContinue
if (-not $targetPath) {
    Write-Host "❌ Dizin bulunamadı: $Path" -ForegroundColor Red
    exit 1
}

$originalDir = Get-Location
Set-Location $targetPath

try {
    Write-Host @"

╔══════════════════════════════════════════════════════════════════════════════╗
║  CTEST                                                                        ║
║  Hedef: $targetPath
╚══════════════════════════════════════════════════════════════════════════════╝
"@ -ForegroundColor Cyan

    # Build dizinini bul
    $buildDir = $null
    $searchDirs = @(
        "build",
        "build\default",
        "build\windows-msvc-release",
        "build\windows-msvc-debug",
        "build\Release",
        "build\Debug",
        "out\build",
        "cmake-build-release",
        "cmake-build-debug"
    )

    foreach ($dir in $searchDirs) {
        $candidate = Join-Path $targetPath $dir
        if (Test-Path $candidate) {
            # CTestTestfile.cmake veya test executable var mı?
            $hasCtestFile = Test-Path (Join-Path $candidate "CTestTestfile.cmake")
            $hasTestDir = Test-Path (Join-Path $candidate "Testing")
            if ($hasCtestFile -or $hasTestDir -or (Test-Path "$candidate\*.exe")) {
                $buildDir = $candidate
                break
            }
            # Build dizini varsa bile kabul et
            if (-not $buildDir) {
                $buildDir = $candidate
            }
        }
    }

    if (-not $buildDir) {
        Write-Host "❌ Build dizini bulunamadı!" -ForegroundColor Red
        Write-Host @"

   Önce build edin:
   .\tooling\build.ps1 -Path $Path

"@ -ForegroundColor Yellow
        exit 1
    }

    Write-Host "   Build dir: $buildDir" -ForegroundColor White

    # ═══════════════════════════════════════════════════════════════════════════
    # Test Listesi (opsiyonel)
    # ═══════════════════════════════════════════════════════════════════════════
    if ($List) {
        Write-Host "`n📋 Test Listesi:" -ForegroundColor Cyan
        ctest --test-dir $buildDir -N
        exit 0
    }

    # ═══════════════════════════════════════════════════════════════════════════
    # CTest Çalıştır
    # ═══════════════════════════════════════════════════════════════════════════
    Write-Host "`n🧪 Testler çalıştırılıyor..." -ForegroundColor Cyan

    $testArgs = @("--test-dir", $buildDir, "-C", $Config, "--output-on-failure")

    # Filtre
    if ($Filter) {
        $testArgs += @("-R", $Filter)
        Write-Host "   Filter: $Filter" -ForegroundColor White
    }

    # Verbose
    if ($Verbose) {
        $testArgs += "-V"
    }

    # Paralel
    if ($Jobs -gt 0) {
        $testArgs += @("-j", $Jobs)
    } else {
        $testArgs += @("-j", [Environment]::ProcessorCount)
    }

    # Tekrarla
    if ($Repeat) {
        $testArgs += "--repeat-until-fail=3"
    }

    # Progress
    $testArgs += "--progress"

    $startTime = Get-Date
    ctest @testArgs
    $testResult = $LASTEXITCODE
    $endTime = Get-Date
    $duration = $endTime - $startTime

    # ═══════════════════════════════════════════════════════════════════════════
    # Özet
    # ═══════════════════════════════════════════════════════════════════════════
    Write-Host "`n════════════════════════════════════════" -ForegroundColor White

    if ($testResult -eq 0) {
        Write-Host @"
✅ TÜM TESTLER BAŞARILI!
   Süre: $($duration.ToString("mm\:ss\.ff"))
"@ -ForegroundColor Green
    } else {
        Write-Host @"
❌ BAZI TESTLER BAŞARISIZ
   Exit code: $testResult
   Süre: $($duration.ToString("mm\:ss\.ff"))

   Başarısız testleri görmek için:
   ctest --test-dir $buildDir -C $Config --rerun-failed --output-on-failure
"@ -ForegroundColor Red
    }

    exit $testResult

} finally {
    Set-Location $originalDir
}
