# bootstrap-no-admin.ps1 - Admin hakkı GEREKTIRMEYEN kurulum
# ═══════════════════════════════════════════════════════════════════════════════
# Bu script sadece kullanıcı dizinine kurulum yapar
# ═══════════════════════════════════════════════════════════════════════════════

param(
    [switch]$SkipVcpkg,
    [switch]$Verbose
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

function Write-Step { param($msg) Write-Host "`n▶ $msg" -ForegroundColor Cyan }
function Write-Ok { param($msg) Write-Host "  ✅ $msg" -ForegroundColor Green }
function Write-Warn { param($msg) Write-Host "  ⚠️  $msg" -ForegroundColor Yellow }
function Write-Err { param($msg) Write-Host "  ❌ $msg" -ForegroundColor Red }

$WorkspaceRoot = $PSScriptRoot
$UserTools = Join-Path $env:USERPROFILE "cpp-tools"
$VcpkgRoot = Join-Path $env:USERPROFILE "vcpkg"

Write-Host @"

╔══════════════════════════════════════════════════════════════════════════════╗
║          WINDOWS C++17 WORKSPACE - NO ADMIN REQUIRED                         ║
║          Tüm araçlar user dizinine kurulacak                                 ║
╚══════════════════════════════════════════════════════════════════════════════╝
"@ -ForegroundColor Magenta

# ═══════════════════════════════════════════════════════════════════════════════
# 1. SCOOP KURULUMU (User-level package manager)
# ═══════════════════════════════════════════════════════════════════════════════
Write-Step "Scoop kontrolü..."

if (-not (Get-Command scoop -ErrorAction SilentlyContinue)) {
    Write-Warn "Scoop bulunamadı, kuruluyor..."
    Write-Host "  Bu işlem birkaç dakika sürebilir..." -ForegroundColor Gray
    
    try {
        # Scoop kurulum politikası
        Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
        
        # Scoop'u indir ve kur
        Invoke-RestMethod get.scoop.sh | Invoke-Expression
        
        Write-Ok "Scoop kuruldu"
    } catch {
        Write-Err "Scoop kurulumu başarısız: $_"
        Write-Host @"

   Manuel kurulum için:
   1. PowerShell'de: Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
   2. Sonra: irm get.scoop.sh | iex
   3. Bu scripti tekrar çalıştırın

"@ -ForegroundColor Yellow
        exit 1
    }
} else {
    Write-Ok "Scoop mevcut"
}

# Scoop bucket'ları ekle
Write-Host "  Bucket'lar kontrol ediliyor..." -ForegroundColor Gray
scoop bucket add extras 2>&1 | Out-Null

# ═══════════════════════════════════════════════════════════════════════════════
# 2. ARAÇLARI KUR (Scoop ile, admin gerektirmez)
# ═══════════════════════════════════════════════════════════════════════════════
Write-Step "Araçlar kuruluyor..."

$tools = @{
    "git" = "scoop install git"
    "cmake" = "scoop install cmake"
    "ninja" = "scoop install ninja"
    "llvm" = "scoop install llvm"  # clang-format, clang-tidy dahil
    "python" = "scoop install python"
}

foreach ($tool in $tools.Keys) {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        Write-Host "  Kuruluyor: $tool" -ForegroundColor Yellow
        $cmd = $tools[$tool]
        Invoke-Expression $cmd
        
        if (Get-Command $tool -ErrorAction SilentlyContinue) {
            Write-Ok "$tool kuruldu"
        } else {
            Write-Warn "$tool kurulamadı"
        }
    } else {
        Write-Ok "$tool mevcut"
    }
}

# ═══════════════════════════════════════════════════════════════════════════════
# 3. MSYS2 KURULUMU (MSVC yerine MinGW-w64 için)
# ═══════════════════════════════════════════════════════════════════════════════
Write-Step "MSYS2/MinGW-w64 kontrolü..."

if (-not (Test-Path "$env:USERPROFILE\scoop\apps\msys2")) {
    Write-Host "  MSYS2 kuruluyor (GCC derleyici için)..." -ForegroundColor Yellow
    scoop install msys2
    
    # MSYS2'yi başlat ve MinGW-w64 toolchain'i kur
    Write-Host "  MinGW-w64 toolchain kuruluyor..." -ForegroundColor Gray
    & "$env:USERPROFILE\scoop\apps\msys2\current\msys2_shell.cmd" -defterm -here -no-start -mingw64 -c "pacman -S --noconfirm mingw-w64-x86_64-toolchain mingw-w64-x86_64-cmake mingw-w64-x86_64-ninja"
    
    Write-Ok "MinGW-w64 kuruldu"
} else {
    Write-Ok "MSYS2 mevcut"
}

# MSYS2 MinGW64'ü PATH'e ekle
$mingwPath = "$env:USERPROFILE\scoop\apps\msys2\current\mingw64\bin"
if (Test-Path $mingwPath) {
    if ($env:Path -notlike "*$mingwPath*") {
        $env:Path = "$mingwPath;$env:Path"
        Write-Ok "MinGW64 PATH'e eklendi"
    }
}

# ═══════════════════════════════════════════════════════════════════════════════
# 4. VCPKG KURULUMU
# ═══════════════════════════════════════════════════════════════════════════════
Write-Step "vcpkg kontrolü..."

if (-not $SkipVcpkg) {
    if (-not (Test-Path (Join-Path $VcpkgRoot "vcpkg.exe"))) {
        Write-Warn "vcpkg kuruluyor..."
        
        if (-not (Test-Path $VcpkgRoot)) {
            git clone https://github.com/microsoft/vcpkg.git $VcpkgRoot
        }
        
        Push-Location $VcpkgRoot
        .\bootstrap-vcpkg.bat -disableMetrics
        Pop-Location
        
        # User ortam değişkenleri
        [System.Environment]::SetEnvironmentVariable("VCPKG_ROOT", $VcpkgRoot, "User")
        $env:VCPKG_ROOT = $VcpkgRoot
        
        Write-Ok "vcpkg kuruldu: $VcpkgRoot"
    } else {
        Write-Ok "vcpkg mevcut: $VcpkgRoot"
    }
}

# ═══════════════════════════════════════════════════════════════════════════════
# 5. PATH GÜNCELLEMESİ (User seviyesi, kalıcı)
# ═══════════════════════════════════════════════════════════════════════════════
Write-Step "PATH güncelleniyor..."

$pathsToAdd = @(
    "$env:USERPROFILE\scoop\shims",
    "$mingwPath",
    $VcpkgRoot
)

$currentUserPath = [System.Environment]::GetEnvironmentVariable("Path", "User")
$pathChanged = $false

foreach ($path in $pathsToAdd) {
    if ((Test-Path $path) -and ($currentUserPath -notlike "*$path*")) {
        $currentUserPath = "$path;$currentUserPath"
        $pathChanged = $true
        Write-Host "  Eklendi: $path" -ForegroundColor Gray
    }
}

if ($pathChanged) {
    [System.Environment]::SetEnvironmentVariable("Path", $currentUserPath, "User")
    $env:Path = $currentUserPath
    Write-Ok "PATH güncellendi (kalıcı)"
}

# ═══════════════════════════════════════════════════════════════════════════════
# 6. DERLEYICI KONTROLÜ
# ═══════════════════════════════════════════════════════════════════════════════
Write-Step "Derleyici kontrolü..."

$compilers = @{
    "g++" = "MinGW GCC"
    "clang++" = "Clang"
}

$foundCompiler = $null
foreach ($compiler in $compilers.Keys) {
    if (Get-Command $compiler -ErrorAction SilentlyContinue) {
        $version = & $compiler --version 2>&1 | Select-Object -First 1
        Write-Ok "$($compilers[$compiler]): $version"
        $foundCompiler = $compiler
    }
}

if (-not $foundCompiler) {
    Write-Err "Hiçbir C++ derleyici bulunamadı!"
    Write-Host @"

   MinGW-w64 kurulumu başarısız olmuş olabilir.
   Manuel kurulum: https://www.msys2.org/

"@ -ForegroundColor Yellow
} else {
    Write-Ok "Derleyici hazır: $foundCompiler"
}

# ═══════════════════════════════════════════════════════════════════════════════
# 7. ÖZET
# ═══════════════════════════════════════════════════════════════════════════════
Write-Host @"

╔══════════════════════════════════════════════════════════════════════════════╗
║                          KURULUM TAMAMLANDI                                  ║
╠══════════════════════════════════════════════════════════════════════════════╣
║  Derleyici     : $foundCompiler (MinGW-w64)
║  vcpkg         : $VcpkgRoot
║  Araçlar       : $env:USERPROFILE\scoop\apps
╠══════════════════════════════════════════════════════════════════════════════╣
║  ÖNEMLİ NOTLAR:                                                              ║
║                                                                              ║
║  1. Admin hakkı gerektirmez ✅                                               ║
║  2. MSVC yerine MinGW-w64 GCC kullanıyoruz                                  ║
║  3. Bazı repolar (DirectX12, mayo) MinGW ile derlenemeyebilir               ║
║  4. Önerilen başlangıç repoları:                                            ║
║     • Concurrency (header-only)                                             ║
║     • cpp-taskflow (header-only)                                            ║
║     • litecask (GCC uyumlu)                                                 ║
║     • benchmark (GCC uyumlu)                                                ║
╠══════════════════════════════════════════════════════════════════════════════╣
║  SIRADAKI ADIMLAR:                                                           ║
║                                                                              ║
║  1. PowerShell'i yeniden başlat (PATH güncellemeleri için)                  ║
║  2. İlk test:                                                                ║
║     cd cpp17_repos\Concurrency                                               ║
║     cmake -B build -G Ninja -DCMAKE_CXX_COMPILER=g++                        ║
║     cmake --build build                                                      ║
╚══════════════════════════════════════════════════════════════════════════════╝
"@ -ForegroundColor Green

Write-Host "`n💡 Tip: Mayo gibi Qt/OpenCascade gerektiren repoları atla" -ForegroundColor Yellow
Write-Host "    Bunlar için Visual Studio gerekir (admin)." -ForegroundColor Yellow

exit 0
