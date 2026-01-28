# 🚀 Windows C++17 Product-Level Workspace Kurulum Rehberi

> **Hazırlayan:** Principal C++ Build Engineer  
> **Tarih:** Ocak 2026  
> **Platform:** Windows x64 | C++17 | CMake | vcpkg

---

## A) BÜYÜK RESİM (10 Satır)

```
┌─────────────────────────────────────────────────────────────────────────────┐
│  1. Windows'ta "tek komutla" C++17 geliştirme ortamı kuruyoruz             │
│  2. MSVC + Clang toolchain: Build + Format + Static Analysis               │
│  3. vcpkg manifest mode: Her repo kendi bağımlılıklarını yönetir           │
│  4. CMake Presets: Tutarlı build deneyimi (configure → build → test)       │
│  5. 15 repo: benchmark, taskflow, mayo, sobjectizer... hepsi tek komutla   │
│  6. VS Code entegrasyonu: IntelliSense, debugging, tasks                   │
│  7. Tooling scripts: format.ps1, tidy.ps1, build.ps1, test.ps1             │
│  8. Sanitizer desteği: ASAN (Address Sanitizer) Windows'ta çalışır         │
│  9. Superbuild yaklaşımı: Upstream'e dokunmadan local patch/overlay        │
│  10. 4 haftalık öğrenim planı: Haftada 2 repo + 1 mini proje               │
└─────────────────────────────────────────────────────────────────────────────┘
```

**Neden Bu Yapı?**
- Profesyonel C++ projeleri böyle kurulur (Google, Microsoft, Bloomberg standartları)
- vcpkg manifest mode = reproducible builds
- CMake Presets = takım arkadaşların aynı komutu çalıştırır, aynı sonucu alır
- Clang-format/tidy = kod kalitesi otomatik

---

## B) PREFLIGHT CHECKLIST

```
╔══════════════════════════════════════════════════════════════════════════════╗
║                         KURULUM ÖNCESİ KONTROL LİSTESİ                       ║
╠══════════════════════════════════════════════════════════════════════════════╣
║  [ ] Windows 10/11 x64                                                       ║
║  [ ] PowerShell 5.1+ veya PowerShell 7 (önerilir)                           ║
║  [ ] Admin hakları (kurulum için gerekli, sonra gerekmez)                   ║
║  [ ] ~50 GB boş disk (vcpkg cache + build artifacts)                        ║
║  [ ] İnternet bağlantısı (vcpkg paketleri indirilecek)                      ║
║  [ ] VS Code yüklü (extensions sonra eklenecek)                             ║
╠══════════════════════════════════════════════════════════════════════════════╣
║  VARSAYILAN KURULUM KONUMLARI:                                              ║
║  • Workspace: C:\Users\mydehsim\Documents\001_Projeler\003_deepCpp          ║
║  • vcpkg: C:\dev\vcpkg                                                       ║
║  • Build Tools: winget ile default konumlara                                ║
╚══════════════════════════════════════════════════════════════════════════════╝
```

---

## C) BOOTSTRAP

### C.1) winget ile Kurulum Komutları

```powershell
# ═══════════════════════════════════════════════════════════════════════════════
# ADIM 1: TEMEL ARAÇLAR (Admin PowerShell gerekli)
# ═══════════════════════════════════════════════════════════════════════════════

# Visual Studio Build Tools 2022 (C++ workload dahil)
# ⚠️ ADMIN GEREKLİ - ~8 GB indirir
winget install Microsoft.VisualStudio.2022.BuildTools --silent --override "--wait --quiet --add Microsoft.VisualStudio.Workload.VCTools --add Microsoft.VisualStudio.Component.VC.Tools.x86.x64 --add Microsoft.VisualStudio.Component.Windows11SDK.22621 --add Microsoft.VisualStudio.Component.VC.CMake.Project --add Microsoft.VisualStudio.Component.VC.ASAN"

# CMake (en güncel)
winget install Kitware.CMake --silent

# Ninja (hızlı build)
winget install Ninja-build.Ninja --silent

# Git (zaten var muhtemelen)
winget install Git.Git --silent

# LLVM/Clang (clang-format, clang-tidy için)
# ⚠️ ADMIN GEREKLİ - ~2 GB
winget install LLVM.LLVM --silent

# PowerShell 7 (modern scripting için önerilir)
winget install Microsoft.PowerShell --silent

# ═══════════════════════════════════════════════════════════════════════════════
# ADIM 2: ORTAM DEĞİŞKENLERİNİ GÜNCELLE
# ═══════════════════════════════════════════════════════════════════════════════
# PowerShell'i kapatıp yeniden aç veya:
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

# Kontrol et:
cmake --version    # 3.28+ olmalı
ninja --version    # 1.11+ olmalı
clang-format --version  # 17+ olmalı
git --version
```

### C.2) vcpkg Kurulumu + VCPKG_ROOT Ayarı

```powershell
# ═══════════════════════════════════════════════════════════════════════════════
# vcpkg KURULUMU (Admin gerekmez)
# ═══════════════════════════════════════════════════════════════════════════════

# Kurulum dizini oluştur
$vcpkgRoot = "C:\dev\vcpkg"
if (-not (Test-Path $vcpkgRoot)) {
    New-Item -ItemType Directory -Path "C:\dev" -Force
    git clone https://github.com/microsoft/vcpkg.git $vcpkgRoot
}

# Bootstrap (Windows için .bat kullan)
Set-Location $vcpkgRoot
.\bootstrap-vcpkg.bat -disableMetrics

# VCPKG_ROOT ortam değişkeni ayarla (kalıcı, User seviyesi)
[System.Environment]::SetEnvironmentVariable("VCPKG_ROOT", $vcpkgRoot, "User")

# Mevcut oturuma da ekle
$env:VCPKG_ROOT = $vcpkgRoot

# vcpkg'yi PATH'e ekle
$currentPath = [System.Environment]::GetEnvironmentVariable("Path", "User")
if ($currentPath -notlike "*$vcpkgRoot*") {
    [System.Environment]::SetEnvironmentVariable("Path", "$currentPath;$vcpkgRoot", "User")
    $env:Path += ";$vcpkgRoot"
}

# Kontrol
vcpkg --version

# Default triplet ayarla (opsiyonel ama önerilir)
[System.Environment]::SetEnvironmentVariable("VCPKG_DEFAULT_TRIPLET", "x64-windows", "User")
$env:VCPKG_DEFAULT_TRIPLET = "x64-windows"

Write-Host "✅ vcpkg kurulumu tamamlandı: $vcpkgRoot" -ForegroundColor Green
```

### C.3) bootstrap.ps1 (Tam Dosya)

Aşağıdaki dosya workspace root'una kaydedilecek:

```powershell
# bootstrap.ps1 - Windows C++17 Workspace Tek Komutla Kurulum
# Kullanım: .\bootstrap.ps1 [-SkipInstall] [-Verbose]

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
function Write-Warn { param($msg) Write-Host "  ⚠️ $msg" -ForegroundColor Yellow }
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
    Write-Err "Eksik araçlar: $($missingTools -join ', ')"
    Write-Host @"

Lütfen Admin PowerShell'de şu komutları çalıştırın:

winget install Microsoft.VisualStudio.2022.BuildTools --override "--wait --quiet --add Microsoft.VisualStudio.Workload.VCTools --add Microsoft.VisualStudio.Component.VC.Tools.x86.x64 --add Microsoft.VisualStudio.Component.Windows11SDK.22621 --add Microsoft.VisualStudio.Component.VC.ASAN"
winget install Kitware.CMake
winget install Ninja-build.Ninja
winget install LLVM.LLVM
winget install Git.Git

Sonra bu scripti tekrar çalıştırın.
"@ -ForegroundColor Yellow
    exit 1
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
        
        git clone https://github.com/microsoft/vcpkg.git $VcpkgRoot
        Push-Location $VcpkgRoot
        .\bootstrap-vcpkg.bat -disableMetrics
        Pop-Location
        
        # Ortam değişkenleri
        [System.Environment]::SetEnvironmentVariable("VCPKG_ROOT", $VcpkgRoot, "User")
        [System.Environment]::SetEnvironmentVariable("VCPKG_DEFAULT_TRIPLET", "x64-windows", "User")
        $env:VCPKG_ROOT = $VcpkgRoot
        $env:VCPKG_DEFAULT_TRIPLET = "x64-windows"
    }
    Write-Ok "vcpkg hazır: $VcpkgRoot"
}

# ═══════════════════════════════════════════════════════════════════════════════
# 3. TOOLING DİZİNİ OLUŞTUR
# ═══════════════════════════════════════════════════════════════════════════════
Write-Step "Tooling dizini oluşturuluyor..."

if (-not (Test-Path $ToolingDir)) {
    New-Item -ItemType Directory -Path $ToolingDir -Force | Out-Null
}
Write-Ok "Tooling: $ToolingDir"

# ═══════════════════════════════════════════════════════════════════════════════
# 4. REPO LİSTESİ VE DURUM
# ═══════════════════════════════════════════════════════════════════════════════
Write-Step "Repo durumu kontrol ediliyor..."

$repos = Get-ChildItem -Path $ReposDir -Directory | ForEach-Object { $_.Name }
Write-Host "`n  Bulunan repolar ($($repos.Count)):" -ForegroundColor White
foreach ($repo in $repos) {
    $repoPath = Join-Path $ReposDir $repo
    $hasCMake = Test-Path (Join-Path $repoPath "CMakeLists.txt")
    $hasVcpkg = Test-Path (Join-Path $repoPath "vcpkg.json")
    $status = if ($hasCMake) { "✅ CMake" } else { "⚪ No CMake" }
    $vcpkgStatus = if ($hasVcpkg) { "+ vcpkg" } else { "" }
    Write-Host "    $repo : $status $vcpkgStatus"
}

# ═══════════════════════════════════════════════════════════════════════════════
# 5. VS CODE SETTINGS GÜNCELLE
# ═══════════════════════════════════════════════════════════════════════════════
Write-Step "VS Code ayarları güncelleniyor..."

$vscodeDir = Join-Path $WorkspaceRoot ".vscode"
if (-not (Test-Path $vscodeDir)) {
    New-Item -ItemType Directory -Path $vscodeDir -Force | Out-Null
}

# Extensions önerileri settings.json'a zaten eklendi, burada sadece log
Write-Ok ".vscode dizini hazır"

# ═══════════════════════════════════════════════════════════════════════════════
# 6. ÖZET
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
║  1. VS Code'u bu klasörde aç                                                 ║
║  2. Önerilen extension'ları yükle                                            ║
║  3. Bir repo seç ve build et:                                                ║
║     cd cpp17_repos\benchmark                                                 ║
║     cmake --preset=default                                                   ║
║     cmake --build build --config Release                                     ║
╚══════════════════════════════════════════════════════════════════════════════╝
"@ -ForegroundColor Green

# Başarılı çıkış
exit 0
```

---

## D) WORKSPACE STANDARTLARI

### D.1) CMakePresets.json Şablonu

Bu dosya her repoda kullanılabilir (veya workspace root'ta ortak):

```json
{
    "version": 6,
    "cmakeMinimumRequired": {
        "major": 3,
        "minor": 21,
        "patch": 0
    },
    "configurePresets": [
        {
            "name": "base",
            "hidden": true,
            "generator": "Ninja",
            "binaryDir": "${sourceDir}/build/${presetName}",
            "cacheVariables": {
                "CMAKE_CXX_STANDARD": "17",
                "CMAKE_CXX_STANDARD_REQUIRED": "ON",
                "CMAKE_EXPORT_COMPILE_COMMANDS": "ON"
            }
        },
        {
            "name": "vcpkg-base",
            "hidden": true,
            "inherits": "base",
            "toolchainFile": "$env{VCPKG_ROOT}/scripts/buildsystems/vcpkg.cmake",
            "cacheVariables": {
                "VCPKG_TARGET_TRIPLET": "x64-windows"
            }
        },
        {
            "name": "windows-msvc-debug",
            "displayName": "Windows MSVC Debug",
            "inherits": "vcpkg-base",
            "architecture": {
                "value": "x64",
                "strategy": "external"
            },
            "cacheVariables": {
                "CMAKE_BUILD_TYPE": "Debug",
                "CMAKE_MSVC_RUNTIME_LIBRARY": "MultiThreadedDebugDLL"
            },
            "vendor": {
                "microsoft.com/VisualStudioSettings/CMake/1.0": {
                    "hostOS": ["Windows"]
                }
            }
        },
        {
            "name": "windows-msvc-release",
            "displayName": "Windows MSVC Release",
            "inherits": "vcpkg-base",
            "architecture": {
                "value": "x64",
                "strategy": "external"
            },
            "cacheVariables": {
                "CMAKE_BUILD_TYPE": "Release",
                "CMAKE_MSVC_RUNTIME_LIBRARY": "MultiThreadedDLL"
            }
        },
        {
            "name": "windows-msvc-asan",
            "displayName": "Windows MSVC + ASAN",
            "inherits": "windows-msvc-debug",
            "cacheVariables": {
                "CMAKE_CXX_FLAGS": "/fsanitize=address",
                "CMAKE_C_FLAGS": "/fsanitize=address"
            }
        },
        {
            "name": "default",
            "displayName": "Default (Release)",
            "inherits": "windows-msvc-release"
        }
    ],
    "buildPresets": [
        {
            "name": "debug",
            "configurePreset": "windows-msvc-debug",
            "configuration": "Debug"
        },
        {
            "name": "release",
            "configurePreset": "windows-msvc-release",
            "configuration": "Release"
        },
        {
            "name": "default",
            "configurePreset": "default",
            "configuration": "Release"
        }
    ],
    "testPresets": [
        {
            "name": "default",
            "configurePreset": "default",
            "output": {
                "outputOnFailure": true
            },
            "execution": {
                "noTestsAction": "ignore"
            }
        }
    ]
}
```

### D.2) .clang-format

```yaml
# .clang-format - Windows-uyumlu, C++17 standart stil
# Konum: Workspace root (tüm repolar için geçerli)
---
Language: Cpp
BasedOnStyle: Google

# C++17 özellikleri
Standard: c++17

# Satır genişliği
ColumnLimit: 100

# Girinti
IndentWidth: 4
TabWidth: 4
UseTab: Never
IndentCaseLabels: true
IndentPPDirectives: BeforeHash
NamespaceIndentation: None

# Parantez stili
BreakBeforeBraces: Attach
AllowShortBlocksOnASingleLine: Empty
AllowShortFunctionsOnASingleLine: Inline
AllowShortIfStatementsOnASingleLine: Never
AllowShortLoopsOnASingleLine: false

# Pointer ve referans hizalama
PointerAlignment: Left
ReferenceAlignment: Left
DerivePointerAlignment: false

# Include sıralaması
IncludeBlocks: Regroup
SortIncludes: CaseSensitive
IncludeCategories:
  # Projenin kendi header'ları
  - Regex:           '^".*"'
    Priority:        1
  # Sistem header'ları
  - Regex:           '^<.*\.h>'
    Priority:        3
  # C++ STL
  - Regex:           '^<.*>'
    Priority:        2

# Diğer
AlwaysBreakTemplateDeclarations: Yes
SpaceAfterTemplateKeyword: true
Cpp11BracedListStyle: true
SpaceBeforeCpp11BracedList: false
BinPackArguments: false
BinPackParameters: false
AllowAllArgumentsOnNextLine: true
AllowAllParametersOfDeclarationOnNextLine: true
AlignAfterOpenBracket: Align
AlignOperands: Align
AlignTrailingComments: true

# Windows line endings (CRLF yerine LF tercih, ama Git halleder)
# Not: Git autocrlf ayarına bırakıyoruz
...
```

### D.3) .clang-tidy

```yaml
# .clang-tidy - Windows'ta saçmalamayan başlangıç ayarı
# Bu dosya sadece en kritik kontrolleri yapar, aşırı agresif değil
---
Checks: >
  -*,
  bugprone-*,
  -bugprone-easily-swappable-parameters,
  -bugprone-narrowing-conversions,
  clang-analyzer-*,
  cppcoreguidelines-init-variables,
  cppcoreguidelines-pro-type-const-cast,
  cppcoreguidelines-slicing,
  misc-misplaced-const,
  misc-redundant-expression,
  misc-unused-parameters,
  modernize-avoid-bind,
  modernize-deprecated-headers,
  modernize-loop-convert,
  modernize-make-shared,
  modernize-make-unique,
  modernize-pass-by-value,
  modernize-raw-string-literal,
  modernize-redundant-void-arg,
  modernize-replace-auto-ptr,
  modernize-use-auto,
  modernize-use-bool-literals,
  modernize-use-default-member-init,
  modernize-use-emplace,
  modernize-use-equals-default,
  modernize-use-equals-delete,
  modernize-use-nodiscard,
  modernize-use-noexcept,
  modernize-use-nullptr,
  modernize-use-override,
  modernize-use-using,
  performance-*,
  -performance-no-int-to-ptr,
  readability-braces-around-statements,
  readability-const-return-type,
  readability-container-size-empty,
  readability-duplicate-include,
  readability-else-after-return,
  readability-identifier-naming,
  readability-implicit-bool-conversion,
  readability-inconsistent-declaration-parameter-name,
  readability-make-member-function-const,
  readability-misleading-indentation,
  readability-misplaced-array-index,
  readability-qualified-auto,
  readability-redundant-control-flow,
  readability-redundant-declaration,
  readability-redundant-function-ptr-dereference,
  readability-redundant-member-init,
  readability-redundant-smartptr-get,
  readability-redundant-string-cstr,
  readability-redundant-string-init,
  readability-simplify-boolean-expr,
  readability-simplify-subscript-expr,
  readability-static-accessed-through-instance,
  readability-static-definition-in-anonymous-namespace,
  readability-string-compare,
  readability-uniqueptr-delete-release

WarningsAsErrors: ''

# Header filter: Sadece proje dosyalarını kontrol et (vcpkg dahil değil)
HeaderFilterRegex: '.*'

# Önemli: Windows'ta bazı check'ler sorun çıkarır, kapatıldı
# - bugprone-easily-swappable-parameters: Çok fazla false positive
# - bugprone-narrowing-conversions: Windows API ile sorunlu

CheckOptions:
  # Naming convention (Google style)
  - key:    readability-identifier-naming.ClassCase
    value:  CamelCase
  - key:    readability-identifier-naming.FunctionCase
    value:  camelBack
  - key:    readability-identifier-naming.VariableCase
    value:  camelBack
  - key:    readability-identifier-naming.ParameterCase
    value:  camelBack
  - key:    readability-identifier-naming.PrivateMemberPrefix
    value:  'm_'
  - key:    readability-identifier-naming.PrivateMemberCase
    value:  camelBack
  - key:    readability-identifier-naming.ConstantCase
    value:  CamelCase
  - key:    readability-identifier-naming.ConstantPrefix
    value:  'k'
  - key:    readability-identifier-naming.NamespaceCase
    value:  lower_case
  - key:    readability-identifier-naming.MacroDefinitionCase
    value:  UPPER_CASE
  
  # Modernize
  - key:    modernize-use-auto.MinTypeNameLength
    value:  '5'
  - key:    modernize-loop-convert.MinConfidence
    value:  reasonable
...
```

### D.4) Tooling Scripts

#### tooling/format.ps1

```powershell
# tooling/format.ps1 - Tüm C++ dosyalarını formatla
param(
    [string]$Path = ".",
    [switch]$Check,      # Sadece kontrol et, değiştirme
    [switch]$DryRun      # Değişiklikleri göster ama uygulama
)

$ErrorActionPreference = "Stop"

# Clang-format bul
$clangFormat = Get-Command clang-format -ErrorAction SilentlyContinue
if (-not $clangFormat) {
    Write-Host "❌ clang-format bulunamadı. LLVM yükleyin." -ForegroundColor Red
    exit 1
}

Write-Host "🔧 clang-format: $($clangFormat.Source)" -ForegroundColor Cyan

# Dosyaları bul
$extensions = @("*.cpp", "*.hpp", "*.h", "*.cc", "*.cxx", "*.hxx", "*.c")
$excludeDirs = @("build", "out", "vcpkg_installed", ".git", "third_party", "3rd-party", "extern")

$files = @()
foreach ($ext in $extensions) {
    $found = Get-ChildItem -Path $Path -Filter $ext -Recurse -File | Where-Object {
        $exclude = $false
        foreach ($dir in $excludeDirs) {
            if ($_.FullName -like "*\$dir\*") { $exclude = $true; break }
        }
        -not $exclude
    }
    $files += $found
}

Write-Host "📁 Bulunan dosya sayısı: $($files.Count)" -ForegroundColor White

if ($files.Count -eq 0) {
    Write-Host "✅ Formatlanacak dosya yok." -ForegroundColor Green
    exit 0
}

$exitCode = 0
foreach ($file in $files) {
    $relativePath = Resolve-Path -Path $file.FullName -Relative
    
    if ($Check) {
        # --dry-run --Werror: Değişiklik gerekiyorsa hata döner
        $result = & clang-format --dry-run --Werror $file.FullName 2>&1
        if ($LASTEXITCODE -ne 0) {
            Write-Host "⚠️  Formatlanmamış: $relativePath" -ForegroundColor Yellow
            $exitCode = 1
        }
    } elseif ($DryRun) {
        & clang-format --dry-run $file.FullName
    } else {
        & clang-format -i $file.FullName
        Write-Host "✅ $relativePath" -ForegroundColor Green
    }
}

if ($Check -and $exitCode -ne 0) {
    Write-Host "`n❌ Bazı dosyalar formatlanmamış. Düzeltmek için: .\tooling\format.ps1" -ForegroundColor Red
}

exit $exitCode
```

#### tooling/tidy.ps1

```powershell
# tooling/tidy.ps1 - Clang-tidy ile statik analiz
param(
    [string]$Path = ".",
    [string]$BuildDir = "build",
    [switch]$Fix         # Otomatik düzelt
)

$ErrorActionPreference = "Stop"

# Clang-tidy bul
$clangTidy = Get-Command clang-tidy -ErrorAction SilentlyContinue
if (-not $clangTidy) {
    Write-Host "❌ clang-tidy bulunamadı. LLVM yükleyin." -ForegroundColor Red
    exit 1
}

# compile_commands.json kontrol et
$compileDb = Join-Path $Path "$BuildDir\compile_commands.json"
if (-not (Test-Path $compileDb)) {
    Write-Host "⚠️  compile_commands.json bulunamadı: $compileDb" -ForegroundColor Yellow
    Write-Host "   Önce cmake ile build edin (CMAKE_EXPORT_COMPILE_COMMANDS=ON)" -ForegroundColor Yellow
    Write-Host "   cmake --preset=default" -ForegroundColor Cyan
    exit 1
}

Write-Host "🔍 clang-tidy analizi başlıyor..." -ForegroundColor Cyan
Write-Host "   compile_commands.json: $compileDb" -ForegroundColor White

# Kaynak dosyaları bul
$extensions = @("*.cpp", "*.cc", "*.cxx")
$excludeDirs = @("build", "out", "vcpkg_installed", ".git", "third_party", "3rd-party", "extern", "test", "tests")

$files = @()
foreach ($ext in $extensions) {
    $found = Get-ChildItem -Path $Path -Filter $ext -Recurse -File | Where-Object {
        $exclude = $false
        foreach ($dir in $excludeDirs) {
            if ($_.FullName -like "*\$dir\*") { $exclude = $true; break }
        }
        -not $exclude
    }
    $files += $found
}

Write-Host "📁 Analiz edilecek dosya sayısı: $($files.Count)" -ForegroundColor White

$fixArg = if ($Fix) { "--fix" } else { "" }
$errorCount = 0

foreach ($file in $files) {
    $relativePath = Resolve-Path -Path $file.FullName -Relative
    Write-Host "`n📄 $relativePath" -ForegroundColor Cyan
    
    $args = @("-p", $BuildDir)
    if ($Fix) { $args += "--fix" }
    $args += $file.FullName
    
    & clang-tidy @args
    if ($LASTEXITCODE -ne 0) { $errorCount++ }
}

if ($errorCount -gt 0) {
    Write-Host "`n⚠️  $errorCount dosyada sorun bulundu." -ForegroundColor Yellow
    exit 1
} else {
    Write-Host "`n✅ Tüm dosyalar temiz!" -ForegroundColor Green
}
```

#### tooling/build.ps1

```powershell
# tooling/build.ps1 - CMake ile build
param(
    [string]$Path = ".",
    [string]$Preset = "default",
    [string]$Config = "Release",
    [switch]$Clean,
    [switch]$Verbose,
    [int]$Jobs = 0        # 0 = otomatik (CPU core sayısı)
)

$ErrorActionPreference = "Stop"

Push-Location $Path

try {
    $buildDir = "build\$Preset"
    
    # Clean
    if ($Clean -and (Test-Path $buildDir)) {
        Write-Host "🧹 Temizleniyor: $buildDir" -ForegroundColor Yellow
        Remove-Item -Recurse -Force $buildDir
    }
    
    # Configure
    Write-Host "`n⚙️  CMake Configure (preset: $Preset)" -ForegroundColor Cyan
    
    # Developer Command Prompt ortamını yükle (gerekirse)
    $vsWhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    if (Test-Path $vsWhere) {
        $vsPath = & $vsWhere -latest -property installationPath
        $vcvarsPath = Join-Path $vsPath "VC\Auxiliary\Build\vcvars64.bat"
        if (Test-Path $vcvarsPath) {
            # vcvars64.bat ortam değişkenlerini yükle
            cmd /c "`"$vcvarsPath`" && set" | ForEach-Object {
                if ($_ -match "^([^=]+)=(.*)$") {
                    [System.Environment]::SetEnvironmentVariable($matches[1], $matches[2], "Process")
                }
            }
        }
    }
    
    cmake --preset $Preset
    if ($LASTEXITCODE -ne 0) { throw "CMake configure başarısız" }
    
    # Build
    Write-Host "`n🔨 CMake Build (config: $Config)" -ForegroundColor Cyan
    
    $buildArgs = @("--build", $buildDir, "--config", $Config)
    if ($Jobs -gt 0) {
        $buildArgs += @("--parallel", $Jobs)
    } else {
        $buildArgs += "--parallel"
    }
    if ($Verbose) {
        $buildArgs += "--verbose"
    }
    
    cmake @buildArgs
    if ($LASTEXITCODE -ne 0) { throw "CMake build başarısız" }
    
    Write-Host "`n✅ Build tamamlandı: $buildDir" -ForegroundColor Green
    
} finally {
    Pop-Location
}
```

#### tooling/test.ps1

```powershell
# tooling/test.ps1 - CTest ile test çalıştır
param(
    [string]$Path = ".",
    [string]$Preset = "default",
    [string]$Config = "Release",
    [string]$Filter = "",     # Test filtresi (regex)
    [switch]$Verbose,
    [switch]$Repeat,          # Başarısız testleri tekrarla
    [int]$Jobs = 0
)

$ErrorActionPreference = "Stop"

Push-Location $Path

try {
    $buildDir = "build\$Preset"
    
    if (-not (Test-Path $buildDir)) {
        Write-Host "❌ Build dizini bulunamadı: $buildDir" -ForegroundColor Red
        Write-Host "   Önce build edin: .\tooling\build.ps1" -ForegroundColor Yellow
        exit 1
    }
    
    Write-Host "`n🧪 CTest çalıştırılıyor..." -ForegroundColor Cyan
    
    $testArgs = @("--test-dir", $buildDir, "-C", $Config, "--output-on-failure")
    
    if ($Filter) {
        $testArgs += @("-R", $Filter)
    }
    if ($Verbose) {
        $testArgs += "-V"
    }
    if ($Jobs -gt 0) {
        $testArgs += @("-j", $Jobs)
    } else {
        $testArgs += @("-j", $env:NUMBER_OF_PROCESSORS)
    }
    if ($Repeat) {
        $testArgs += "--repeat-until-fail=3"
    }
    
    ctest @testArgs
    $testResult = $LASTEXITCODE
    
    if ($testResult -eq 0) {
        Write-Host "`n✅ Tüm testler başarılı!" -ForegroundColor Green
    } else {
        Write-Host "`n❌ Bazı testler başarısız (exit: $testResult)" -ForegroundColor Red
    }
    
    exit $testResult
    
} finally {
    Pop-Location
}
```

---

