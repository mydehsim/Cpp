# tooling/tidy.ps1 - Clang-tidy ile statik analiz
# ═══════════════════════════════════════════════════════════════════════════════
# Kullanım:
#   .\tooling\tidy.ps1 -Path cpp17_repos\Concurrency
#   .\tooling\tidy.ps1 -Path cpp17_repos\benchmark -Fix  # Otomatik düzelt
#   .\tooling\tidy.ps1 -Path . -BuildDir build\default
# ═══════════════════════════════════════════════════════════════════════════════

param(
    [string]$Path = ".",
    [string]$BuildDir = "",     # Boşsa otomatik bul
    [switch]$Fix,               # Otomatik düzelt
    [switch]$WarningsAsErrors,  # Uyarıları hata olarak göster
    [int]$Jobs = 0,             # Paralel iş sayısı (0 = otomatik)
    [switch]$Verbose
)

$ErrorActionPreference = "Stop"

# Clang-tidy bul
$clangTidy = Get-Command clang-tidy -ErrorAction SilentlyContinue
if (-not $clangTidy) {
    Write-Host "❌ clang-tidy bulunamadı!" -ForegroundColor Red
    Write-Host "   Kurulum: winget install LLVM.LLVM" -ForegroundColor Yellow
    exit 1
}

Write-Host "🔍 clang-tidy: $($clangTidy.Source)" -ForegroundColor Cyan
Write-Host "   Hedef: $Path" -ForegroundColor White

# Hedef dizini çözümle
$targetPath = Resolve-Path $Path -ErrorAction SilentlyContinue
if (-not $targetPath) {
    Write-Host "❌ Dizin bulunamadı: $Path" -ForegroundColor Red
    exit 1
}

# compile_commands.json bul
$compileDb = $null
if ($BuildDir) {
    $compileDb = Join-Path $targetPath "$BuildDir\compile_commands.json"
} else {
    # Otomatik bul
    $searchDirs = @(
        "build",
        "build\default",
        "build\windows-msvc-debug",
        "build\windows-msvc-release",
        "out\build",
        "cmake-build-debug",
        "cmake-build-release"
    )
    
    foreach ($dir in $searchDirs) {
        $candidate = Join-Path $targetPath "$dir\compile_commands.json"
        if (Test-Path $candidate) {
            $compileDb = $candidate
            $BuildDir = $dir
            break
        }
    }
}

if (-not $compileDb -or -not (Test-Path $compileDb)) {
    Write-Host "⚠️  compile_commands.json bulunamadı!" -ForegroundColor Yellow
    Write-Host @"

   clang-tidy için compile_commands.json gerekli.
   Önce CMake ile build edin:

   cd $Path
   cmake -B build -G Ninja -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
   cmake --build build

   Veya CMakePresets kullanın:
   cmake --preset=default

"@ -ForegroundColor Yellow
    exit 1
}

Write-Host "   compile_commands.json: $compileDb" -ForegroundColor Gray

# Config dosyası bul
$configFile = $null
$current = $targetPath.Path
while ($current) {
    $candidate = Join-Path $current ".clang-tidy"
    if (Test-Path $candidate) {
        $configFile = $candidate
        break
    }
    $parent = Split-Path $current -Parent
    if ($parent -eq $current) { break }
    $current = $parent
}

if ($configFile) {
    Write-Host "   Config: $configFile" -ForegroundColor Gray
} else {
    Write-Host "   Config: (varsayılan)" -ForegroundColor Yellow
}

# Kaynak dosyaları bul
$extensions = @("*.cpp", "*.cc", "*.cxx")
$excludeDirs = @(
    "build",
    "out",
    "vcpkg_installed",
    ".git",
    "third_party",
    "3rd-party",
    "extern",
    "external",
    "deps",
    "vendor",
    "test",
    "tests",
    "CMakeFiles"
)

$files = @()
foreach ($ext in $extensions) {
    $found = Get-ChildItem -Path $targetPath -Filter $ext -Recurse -File -ErrorAction SilentlyContinue | Where-Object {
        $exclude = $false
        foreach ($dir in $excludeDirs) {
            if ($_.FullName -like "*\$dir\*" -or $_.FullName -like "*/$dir/*") {
                $exclude = $true
                break
            }
        }
        -not $exclude
    }
    $files += $found
}

Write-Host "`n📁 Analiz edilecek dosya sayısı: $($files.Count)" -ForegroundColor White

if ($files.Count -eq 0) {
    Write-Host "⚠️  Kaynak dosya bulunamadı." -ForegroundColor Yellow
    exit 0
}

# Paralel iş sayısı
if ($Jobs -le 0) {
    $Jobs = [Math]::Max(1, [Environment]::ProcessorCount - 1)
}
Write-Host "   Paralel işler: $Jobs" -ForegroundColor Gray

$errorCount = 0
$warningCount = 0
$processedCount = 0

foreach ($file in $files) {
    $relativePath = $file.FullName
    try {
        $relativePath = Resolve-Path -Path $file.FullName -Relative -ErrorAction SilentlyContinue
    } catch {}
    
    $processedCount++
    Write-Host "`n[$processedCount/$($files.Count)] 📄 $relativePath" -ForegroundColor Cyan
    
    $args = @("-p", (Split-Path $compileDb -Parent))
    
    if ($Fix) {
        $args += "--fix"
    }
    
    if ($WarningsAsErrors) {
        $args += "--warnings-as-errors=*"
    }
    
    $args += $file.FullName
    
    # clang-tidy çalıştır
    $output = & clang-tidy @args 2>&1
    $exitCode = $LASTEXITCODE
    
    # Çıktıyı analiz et
    $hasWarnings = $output | Where-Object { $_ -match "warning:" }
    $hasErrors = $output | Where-Object { $_ -match "error:" }
    
    if ($hasErrors) {
        $errorCount++
        Write-Host $output -ForegroundColor Red
    } elseif ($hasWarnings) {
        $warningCount++
        Write-Host $output -ForegroundColor Yellow
    } elseif ($Verbose) {
        Write-Host "   ✅ Temiz" -ForegroundColor Green
    }
}

# Özet
Write-Host "`n════════════════════════════════════════" -ForegroundColor White
Write-Host "📊 Sonuç:" -ForegroundColor White
Write-Host "   Analiz edilen: $processedCount dosya" -ForegroundColor White
Write-Host "   Hatalar:       $errorCount" -ForegroundColor $(if ($errorCount -gt 0) { "Red" } else { "Green" })
Write-Host "   Uyarılar:      $warningCount" -ForegroundColor $(if ($warningCount -gt 0) { "Yellow" } else { "Green" })

if ($errorCount -gt 0) {
    Write-Host "`n❌ Bazı dosyalarda hata bulundu." -ForegroundColor Red
    exit 1
} elseif ($warningCount -gt 0) {
    Write-Host "`n⚠️  Bazı dosyalarda uyarı var." -ForegroundColor Yellow
    if ($WarningsAsErrors) {
        exit 1
    }
} else {
    Write-Host "`n✅ Tüm dosyalar temiz!" -ForegroundColor Green
}

exit 0
