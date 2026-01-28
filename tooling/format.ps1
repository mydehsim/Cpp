# tooling/format.ps1 - Tüm C++ dosyalarını clang-format ile formatla
# ═══════════════════════════════════════════════════════════════════════════════
# Kullanım:
#   .\tooling\format.ps1                    # Tüm workspace'i formatla
#   .\tooling\format.ps1 -Path cpp17_repos\Concurrency  # Belirli klasör
#   .\tooling\format.ps1 -Check             # Sadece kontrol et (CI için)
#   .\tooling\format.ps1 -DryRun            # Değişiklikleri göster
# ═══════════════════════════════════════════════════════════════════════════════

param(
    [string]$Path = ".",
    [switch]$Check,      # Sadece kontrol et, değiştirme
    [switch]$DryRun,     # Değişiklikleri göster ama uygulama
    [switch]$Verbose     # Detaylı çıktı
)

$ErrorActionPreference = "Stop"

# Clang-format bul
$clangFormat = Get-Command clang-format -ErrorAction SilentlyContinue
if (-not $clangFormat) {
    Write-Host "❌ clang-format bulunamadı!" -ForegroundColor Red
    Write-Host "   Kurulum: winget install LLVM.LLVM" -ForegroundColor Yellow
    exit 1
}

Write-Host "🔧 clang-format: $($clangFormat.Source)" -ForegroundColor Cyan
Write-Host "   Hedef: $Path" -ForegroundColor White

# Config dosyası bul
$configFile = $null
$searchPath = Resolve-Path $Path -ErrorAction SilentlyContinue
if ($searchPath) {
    $current = $searchPath.Path
    while ($current) {
        $candidate = Join-Path $current ".clang-format"
        if (Test-Path $candidate) {
            $configFile = $candidate
            break
        }
        $parent = Split-Path $current -Parent
        if ($parent -eq $current) { break }
        $current = $parent
    }
}

if ($configFile) {
    Write-Host "   Config: $configFile" -ForegroundColor Gray
} else {
    Write-Host "   Config: (varsayılan stil)" -ForegroundColor Yellow
}

# Dosyaları bul
$extensions = @("*.cpp", "*.hpp", "*.h", "*.cc", "*.cxx", "*.hxx", "*.c", "*.inl")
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
    ".vs",
    "CMakeFiles"
)

$files = @()
foreach ($ext in $extensions) {
    $found = Get-ChildItem -Path $Path -Filter $ext -Recurse -File -ErrorAction SilentlyContinue | Where-Object {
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

Write-Host "`n📁 Bulunan dosya sayısı: $($files.Count)" -ForegroundColor White

if ($files.Count -eq 0) {
    Write-Host "✅ Formatlanacak dosya yok." -ForegroundColor Green
    exit 0
}

$exitCode = 0
$formatted = 0
$unchanged = 0
$failed = 0

foreach ($file in $files) {
    $relativePath = $file.FullName
    try {
        $relativePath = Resolve-Path -Path $file.FullName -Relative -ErrorAction SilentlyContinue
    } catch {}
    
    if ($Check) {
        # --dry-run --Werror: Değişiklik gerekiyorsa hata döner
        $result = & clang-format --dry-run --Werror $file.FullName 2>&1
        if ($LASTEXITCODE -ne 0) {
            Write-Host "⚠️  Formatlanmamış: $relativePath" -ForegroundColor Yellow
            $failed++
            $exitCode = 1
        } else {
            if ($Verbose) {
                Write-Host "✅ $relativePath" -ForegroundColor Green
            }
            $unchanged++
        }
    } elseif ($DryRun) {
        Write-Host "`n📄 $relativePath" -ForegroundColor Cyan
        & clang-format --dry-run $file.FullName
    } else {
        # Önce mevcut içeriği al
        $before = Get-Content $file.FullName -Raw -ErrorAction SilentlyContinue
        
        # Formatla
        & clang-format -i $file.FullName
        
        # Değişiklik oldu mu kontrol et
        $after = Get-Content $file.FullName -Raw -ErrorAction SilentlyContinue
        
        if ($before -eq $after) {
            if ($Verbose) {
                Write-Host "⚪ $relativePath (değişiklik yok)" -ForegroundColor Gray
            }
            $unchanged++
        } else {
            Write-Host "✅ $relativePath" -ForegroundColor Green
            $formatted++
        }
    }
}

# Özet
Write-Host "`n════════════════════════════════════════" -ForegroundColor White
if ($Check) {
    if ($exitCode -ne 0) {
        Write-Host "❌ $failed dosya formatlanmamış." -ForegroundColor Red
        Write-Host "   Düzeltmek için: .\tooling\format.ps1 -Path $Path" -ForegroundColor Yellow
    } else {
        Write-Host "✅ Tüm dosyalar düzgün formatlanmış ($unchanged dosya)" -ForegroundColor Green
    }
} elseif (-not $DryRun) {
    Write-Host "📊 Sonuç:" -ForegroundColor White
    Write-Host "   Formatlanan: $formatted" -ForegroundColor Green
    Write-Host "   Değişmeyen:  $unchanged" -ForegroundColor Gray
}

exit $exitCode
