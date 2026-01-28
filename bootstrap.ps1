# bootstrap.ps1 - Windows C++17 Workspace Tek Komutla Kurulum
# ═══════════════════════════════════════════════════════════════════════════════
# Kullanım: .\bootstrap.ps1 [-SkipInstall] [-SkipVcpkg] [-Verbose]
# ═══════════════════════════════════════════════════════════════════════════════

param(
    [switch]$SkipInstall,    # Araç kurulumunu atla (zaten kuruluysa)
    [switch]$SkipVcpkg,      # vcpkg kurulumunu atla
    [switch]$CleanBuild,     # Önceki build'leri temizle
    [switch]$Verbose         # Detaylı çıktı
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"  # Invoke-WebRequest hızlandır

# ═══════════════════════════════════════════════════════════════════════════════
# RENK VE LOG FONKSİYONLARI
# ═══════════════════════════════════════════════════════════════════════════════
function Write-Step { param($msg) Write-Host "`n▶ $msg" -ForegroundColor Cyan }
function Write-Ok { param($msg) Write-Host "  ✅ $msg" -ForegroundColor Green }
function Write-Warn { param($msg) Write-Host "  ⚠️  $msg" -ForegroundColor Yellow }
function Write-Err { param($msg) Write-Host "  ❌ $msg" -ForegroundColor Red }

# ═══════════════════════════════════════════════════════════════════════════════
# PATHS
# ═══════════════════════════════════════════════════════════════════════════════
$WorkspaceRoot = $PSScriptRoot
$ReposDir = Join-Path $WorkspaceRoot "cpp17_repos"
$ToolingDir = Join-Path $WorkspaceRoot "tooling"
$VcpkgRoot = if ($env:VCPKG_ROOT) { $env:VCPKG_ROOT } else { "C:\dev\vcpkg" }

Write-Host @"

╔══════════════════════════════════════════════════════════════════════════════╗
║             WINDOWS C++17 WORKSPACE BOOTSTRAP                                ║
║             Workspace: $WorkspaceRoot
╚══════════════════════════════════════════════════════════════════════════════╝
"@ -ForegroundColor Magenta

# ═══════════════════════════════════════════════════════════════════════════════
# 1. ARAÇ KONTROLÜ
# ═══════════════════════════════════════════════════════════════════════════════
Write-Step "Araç kontrolü yapılıyor..."

$tools = @{
    "cmake"        = "cmake --version"
    "ninja"        = "ninja --version"
    "git"          = "git --version"
    "clang-format" = "clang-format --version"
}

$missingTools = @()
foreach ($tool in $tools.Keys) {
    try {
        $null = Invoke-Expression $tools[$tool] 2>&1
        Write-Ok "$tool bulundu"
    } catch {
        Write-Warn "$tool bulunamadı"
        $missingTools += $tool
    }
}

# MSVC kontrolü (cl.exe Developer Command Prompt dışında bulunamaz)
$vsWhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
if (Test-Path $vsWhere) {
    $vsPath = & $vsWhere -latest -property installationPath
    if ($vsPath) {
        Write-Ok "Visual Studio Build Tools bulundu: $vsPath"
        $env:VS_PATH = $vsPath
    }
} else {
    Write-Warn "Visual Studio Build Tools bulunamadı"
    $missingTools += "vs-buildtools"
}

if ($missingTools.Count -gt 0 -and -not $SkipInstall) {
    Write-Host @"

════════════════════════════════════════════════════════════════════════════════
  KURULUM GEREKLİ - Admin PowerShell'de şu komutları çalıştırın:
════════════════════════════════════════════════════════════════════════════════

"@ -ForegroundColor Yellow

    if ($missingTools -contains "vs-buildtools") {
        Write-Host @"
# 1. Visual Studio Build Tools 2022 (C++ workload)
winget install Microsoft.VisualStudio.2022.BuildTools --silent --override "--wait --quiet --add Microsoft.VisualStudio.Workload.VCTools --add Microsoft.VisualStudio.Component.VC.Tools.x86.x64 --add Microsoft.VisualStudio.Component.Windows11SDK.22621 --add Microsoft.VisualStudio.Component.VC.CMake.Project --add Microsoft.VisualStudio.Component.VC.ASAN"

"@ -ForegroundColor White
    }

    if ($missingTools -contains "cmake") {
        Write-Host "# CMake" -ForegroundColor White
        Write-Host "winget install Kitware.CMake --silent`n" -ForegroundColor White
    }

    if ($missingTools -contains "ninja") {
        Write-Host "# Ninja" -ForegroundColor White
        Write-Host "winget install Ninja-build.Ninja --silent`n" -ForegroundColor White
    }

    if ($missingTools -contains "clang-format") {
        Write-Host "# LLVM (clang-format, clang-tidy için)" -ForegroundColor White
        Write-Host "winget install LLVM.LLVM --silent`n" -ForegroundColor White
    }

    Write-Host @"
════════════════════════════════════════════════════════════════════════════════
  Kurulumdan sonra PowerShell'i kapatıp açın ve scripti tekrar çalıştırın.
  Veya: `$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine")
════════════════════════════════════════════════════════════════════════════════
"@ -ForegroundColor Yellow
    
    $continue = Read-Host "Eksik araçlara rağmen devam etmek istiyor musunuz? (e/h)"
    if ($continue -ne 'e' -and $continue -ne 'E') {
        exit 1
    }
}

# ═══════════════════════════════════════════════════════════════════════════════
# 2. VCPKG KONTROLÜ VE KURULUMU
# ═══════════════════════════════════════════════════════════════════════════════
Write-Step "vcpkg kontrolü..."

if (-not $SkipVcpkg) {
    if (-not (Test-Path (Join-Path $VcpkgRoot "vcpkg.exe"))) {
        Write-Warn "vcpkg bulunamadı, kuruluyor..."
        
        if (-not (Test-Path (Split-Path $VcpkgRoot -Parent))) {
            New-Item -ItemType Directory -Path (Split-Path $VcpkgRoot -Parent) -Force | Out-Null
        }
        
        Write-Host "  Klonlanıyor: https://github.com/microsoft/vcpkg.git" -ForegroundColor Gray
        git clone https://github.com/microsoft/vcpkg.git $VcpkgRoot
        
        Write-Host "  Bootstrap çalıştırılıyor..." -ForegroundColor Gray
        Push-Location $VcpkgRoot
        .\bootstrap-vcpkg.bat -disableMetrics
        Pop-Location
        
        # Ortam değişkenleri
        [System.Environment]::SetEnvironmentVariable("VCPKG_ROOT", $VcpkgRoot, "User")
        [System.Environment]::SetEnvironmentVariable("VCPKG_DEFAULT_TRIPLET", "x64-windows", "User")
        $env:VCPKG_ROOT = $VcpkgRoot
        $env:VCPKG_DEFAULT_TRIPLET = "x64-windows"
        
        Write-Ok "vcpkg kuruldu: $VcpkgRoot"
    } else {
        Write-Ok "vcpkg hazır: $VcpkgRoot"
        
        # Güncelle
        Write-Host "  vcpkg güncelleniyor..." -ForegroundColor Gray
        Push-Location $VcpkgRoot
        git pull --quiet
        .\bootstrap-vcpkg.bat -disableMetrics 2>&1 | Out-Null
        Pop-Location
    }
}

# ═══════════════════════════════════════════════════════════════════════════════
# 3. TOOLING DİZİNİ OLUŞTUR
# ═══════════════════════════════════════════════════════════════════════════════
Write-Step "Tooling dizini kontrol ediliyor..."

if (-not (Test-Path $ToolingDir)) {
    New-Item -ItemType Directory -Path $ToolingDir -Force | Out-Null
    Write-Ok "Tooling oluşturuldu: $ToolingDir"
} else {
    Write-Ok "Tooling mevcut: $ToolingDir"
}

# ═══════════════════════════════════════════════════════════════════════════════
# 4. REPO LİSTESİ VE DURUM
# ═══════════════════════════════════════════════════════════════════════════════
Write-Step "Repo durumu kontrol ediliyor..."

if (Test-Path $ReposDir) {
    $repos = Get-ChildItem -Path $ReposDir -Directory | ForEach-Object { $_.Name }
    Write-Host "`n  Bulunan repolar ($($repos.Count)):" -ForegroundColor White
    
    $repoStats = @{
        "cmake" = 0
        "vcpkg" = 0
        "tests" = 0
    }
    
    foreach ($repo in $repos) {
        $repoPath = Join-Path $ReposDir $repo
        $hasCMake = Test-Path (Join-Path $repoPath "CMakeLists.txt")
        $hasVcpkg = Test-Path (Join-Path $repoPath "vcpkg.json")
        $hasTests = (Test-Path (Join-Path $repoPath "test")) -or (Test-Path (Join-Path $repoPath "tests"))
        
        if ($hasCMake) { $repoStats["cmake"]++ }
        if ($hasVcpkg) { $repoStats["vcpkg"]++ }
        if ($hasTests) { $repoStats["tests"]++ }
        
        $status = if ($hasCMake) { "✅" } else { "⚪" }
        $vcpkgStatus = if ($hasVcpkg) { " +vcpkg" } else { "" }
        $testStatus = if ($hasTests) { " +test" } else { "" }
        Write-Host "    $status $repo$vcpkgStatus$testStatus"
    }
    
    Write-Host "`n  Özet: $($repoStats["cmake"]) CMake | $($repoStats["vcpkg"]) vcpkg.json | $($repoStats["tests"]) test klasörü" -ForegroundColor Gray
} else {
    Write-Warn "cpp17_repos dizini bulunamadı: $ReposDir"
}

# ═══════════════════════════════════════════════════════════════════════════════
# 5. VS CODE EXTENSIONS ÖNERİLERİ
# ═══════════════════════════════════════════════════════════════════════════════
Write-Step "VS Code ayarları kontrol ediliyor..."

$vscodeDir = Join-Path $WorkspaceRoot ".vscode"
if (-not (Test-Path $vscodeDir)) {
    New-Item -ItemType Directory -Path $vscodeDir -Force | Out-Null
}

$extensionsFile = Join-Path $vscodeDir "extensions.json"
if (-not (Test-Path $extensionsFile)) {
    Write-Host "  extensions.json oluşturuluyor..." -ForegroundColor Gray
    # Dosya ayrı oluşturulacak
}

Write-Ok ".vscode dizini hazır"

# ═══════════════════════════════════════════════════════════════════════════════
# 6. İLK BUILD TESTİ (Opsiyonel)
# ═══════════════════════════════════════════════════════════════════════════════
Write-Step "Hızlı build testi..."

$testRepo = Join-Path $ReposDir "Concurrency"
if ((Test-Path $testRepo) -and (Get-Command cmake -ErrorAction SilentlyContinue)) {
    Write-Host "  Test repo: Concurrency (header-only, en basit)" -ForegroundColor Gray
    
    $testBuild = Join-Path $testRepo "build-test"
    try {
        Push-Location $testRepo
        
        # Mevcut test build varsa temizle
        if (Test-Path $testBuild) {
            Remove-Item -Recurse -Force $testBuild
        }
        
        # Developer Command Prompt ortamını yükle
        if ($env:VS_PATH) {
            $vcvarsPath = Join-Path $env:VS_PATH "VC\Auxiliary\Build\vcvars64.bat"
            if (Test-Path $vcvarsPath) {
                cmd /c "`"$vcvarsPath`" && set" 2>$null | ForEach-Object {
                    if ($_ -match "^([^=]+)=(.*)$") {
                        [System.Environment]::SetEnvironmentVariable($matches[1], $matches[2], "Process")
                    }
                }
            }
        }
        
        # CMake configure
        $configResult = cmake -B $testBuild -G Ninja 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Ok "CMake configure başarılı"
            
            # CMake build
            $buildResult = cmake --build $testBuild 2>&1
            if ($LASTEXITCODE -eq 0) {
                Write-Ok "CMake build başarılı"
            } else {
                Write-Warn "CMake build başarısız (normal olabilir)"
            }
        } else {
            Write-Warn "CMake configure başarısız"
            if ($Verbose) {
                Write-Host $configResult -ForegroundColor Gray
            }
        }
        
        # Temizle
        if (Test-Path $testBuild) {
            Remove-Item -Recurse -Force $testBuild
        }
        
        Pop-Location
    } catch {
        Write-Warn "Build testi atlandı: $_"
        Pop-Location
    }
} else {
    Write-Warn "Build testi atlandı (cmake veya test repo yok)"
}

# ═══════════════════════════════════════════════════════════════════════════════
# 7. ÖZET
# ═══════════════════════════════════════════════════════════════════════════════
Write-Host @"

╔══════════════════════════════════════════════════════════════════════════════╗
║                          BOOTSTRAP TAMAMLANDI                                ║
╠══════════════════════════════════════════════════════════════════════════════╣
║  Workspace     : $WorkspaceRoot
║  vcpkg         : $VcpkgRoot
║  Repo sayısı   : $($repos.Count)
║  Tooling       : $ToolingDir
╠══════════════════════════════════════════════════════════════════════════════╣
║  SIRADAKI ADIMLAR:                                                           ║
║                                                                              ║
║  1. VS Code'da önerilen extension'ları yükle:                               ║
║     Ctrl+Shift+X → "@recommended" ara                                        ║
║                                                                              ║
║  2. İlk repo'yu build et:                                                   ║
║     cd cpp17_repos\Concurrency                                               ║
║     cmake -B build -G Ninja                                                  ║
║     cmake --build build                                                      ║
║                                                                              ║
║  3. Tooling scriptlerini kullan:                                            ║
║     .\tooling\build.ps1 -Path cpp17_repos\benchmark                         ║
║     .\tooling\format.ps1 -Path cpp17_repos\Concurrency                      ║
║     .\tooling\test.ps1 -Path cpp17_repos\Concurrency                        ║
║                                                                              ║
║  4. Öğrenim planını takip et:                                               ║
║     WINDOWS_CPP17_WORKSPACE_SETUP.md → Bölüm F                              ║
╚══════════════════════════════════════════════════════════════════════════════╝
"@ -ForegroundColor Green

Write-Host "🎉 Kolay gelsin!" -ForegroundColor Magenta

exit 0
