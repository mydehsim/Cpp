# tooling/build.ps1 - CMake ile build
# ═══════════════════════════════════════════════════════════════════════════════
# Kullanım:
#   .\tooling\build.ps1 -Path cpp17_repos\benchmark
#   .\tooling\build.ps1 -Path cpp17_repos\Concurrency -Preset debug
#   .\tooling\build.ps1 -Path cpp17_repos\litecask -Clean -Verbose
# ═══════════════════════════════════════════════════════════════════════════════

param(
    [string]$Path = ".",
    [string]$Preset = "",           # CMake preset (boşsa otomatik)
    [string]$Config = "Release",    # Build configuration
    [switch]$Clean,                 # Önceki build'i temizle
    [switch]$NoVcpkg,               # vcpkg toolchain kullanma
    [switch]$Verbose,               # Detaylı çıktı
    [int]$Jobs = 0                  # Paralel iş sayısı (0 = otomatik)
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
║  CMAKE BUILD                                                                  ║
║  Hedef: $targetPath
╚══════════════════════════════════════════════════════════════════════════════╝
"@ -ForegroundColor Cyan

    # CMakeLists.txt kontrol et
    if (-not (Test-Path "CMakeLists.txt")) {
        Write-Host "❌ CMakeLists.txt bulunamadı!" -ForegroundColor Red
        exit 1
    }

    # CMakePresets.json var mı kontrol et
    $hasPresets = Test-Path "CMakePresets.json"
    $hasUserPresets = Test-Path "CMakeUserPresets.json"
    
    # Build dizini belirle
    $buildDir = "build"
    if ($Preset) {
        $buildDir = "build\$Preset"
    } elseif ($hasPresets -or $hasUserPresets) {
        $buildDir = "build\default"
    }

    # Clean
    if ($Clean -and (Test-Path $buildDir)) {
        Write-Host "🧹 Temizleniyor: $buildDir" -ForegroundColor Yellow
        Remove-Item -Recurse -Force $buildDir
    }

    # ═══════════════════════════════════════════════════════════════════════════
    # Developer Command Prompt ortamını yükle
    # ═══════════════════════════════════════════════════════════════════════════
    $vsWhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    if (Test-Path $vsWhere) {
        $vsPath = & $vsWhere -latest -property installationPath 2>$null
        if ($vsPath) {
            $vcvarsPath = Join-Path $vsPath "VC\Auxiliary\Build\vcvars64.bat"
            if (Test-Path $vcvarsPath) {
                Write-Host "🔧 MSVC ortamı yükleniyor..." -ForegroundColor Gray
                cmd /c "`"$vcvarsPath`" && set" 2>$null | ForEach-Object {
                    if ($_ -match "^([^=]+)=(.*)$") {
                        [System.Environment]::SetEnvironmentVariable($matches[1], $matches[2], "Process")
                    }
                }
            }
        }
    }

    # ═══════════════════════════════════════════════════════════════════════════
    # CMake Configure
    # ═══════════════════════════════════════════════════════════════════════════
    Write-Host "`n⚙️  CMake Configure" -ForegroundColor Cyan

    if ($Preset -and ($hasPresets -or $hasUserPresets)) {
        # Preset kullan
        Write-Host "   Preset: $Preset" -ForegroundColor White
        cmake --preset $Preset
    } else {
        # Manuel configure
        $cmakeArgs = @("-B", $buildDir, "-G", "Ninja")
        
        # vcpkg toolchain
        if (-not $NoVcpkg -and $env:VCPKG_ROOT) {
            $toolchainFile = Join-Path $env:VCPKG_ROOT "scripts\buildsystems\vcpkg.cmake"
            if (Test-Path $toolchainFile) {
                $cmakeArgs += @("-DCMAKE_TOOLCHAIN_FILE=$toolchainFile")
                $cmakeArgs += @("-DVCPKG_TARGET_TRIPLET=x64-windows")
                Write-Host "   vcpkg: $env:VCPKG_ROOT" -ForegroundColor Gray
            }
        }
        
        # C++17
        $cmakeArgs += @(
            "-DCMAKE_CXX_STANDARD=17",
            "-DCMAKE_CXX_STANDARD_REQUIRED=ON",
            "-DCMAKE_EXPORT_COMPILE_COMMANDS=ON",
            "-DCMAKE_BUILD_TYPE=$Config"
        )
        
        Write-Host "   Config: $Config" -ForegroundColor White
        Write-Host "   Build dir: $buildDir" -ForegroundColor White
        
        if ($Verbose) {
            Write-Host "   Args: $($cmakeArgs -join ' ')" -ForegroundColor Gray
        }
        
        cmake @cmakeArgs
    }

    if ($LASTEXITCODE -ne 0) {
        Write-Host "`n❌ CMake configure başarısız!" -ForegroundColor Red
        exit $LASTEXITCODE
    }

    Write-Host "✅ Configure tamamlandı" -ForegroundColor Green

    # ═══════════════════════════════════════════════════════════════════════════
    # CMake Build
    # ═══════════════════════════════════════════════════════════════════════════
    Write-Host "`n🔨 CMake Build" -ForegroundColor Cyan

    $buildArgs = @("--build", $buildDir, "--config", $Config)
    
    # Paralel build
    if ($Jobs -gt 0) {
        $buildArgs += @("--parallel", $Jobs)
    } else {
        $buildArgs += "--parallel"
    }
    
    # Verbose
    if ($Verbose) {
        $buildArgs += "--verbose"
    }

    $startTime = Get-Date
    cmake @buildArgs
    $endTime = Get-Date
    $duration = $endTime - $startTime

    if ($LASTEXITCODE -ne 0) {
        Write-Host "`n❌ CMake build başarısız!" -ForegroundColor Red
        exit $LASTEXITCODE
    }

    # ═══════════════════════════════════════════════════════════════════════════
    # Özet
    # ═══════════════════════════════════════════════════════════════════════════
    Write-Host @"

╔══════════════════════════════════════════════════════════════════════════════╗
║  ✅ BUILD TAMAMLANDI                                                          ║
╠══════════════════════════════════════════════════════════════════════════════╣
║  Süre:      $($duration.ToString("mm\:ss\.ff"))
║  Build dir: $buildDir
║  Config:    $Config
╠══════════════════════════════════════════════════════════════════════════════╣
║  Sonraki adımlar:                                                            ║
║  • Test çalıştır: .\tooling\test.ps1 -Path $Path
║  • Executable bul: Get-ChildItem $buildDir -Recurse -Filter *.exe
╚══════════════════════════════════════════════════════════════════════════════╝
"@ -ForegroundColor Green

} finally {
    Set-Location $originalDir
}
