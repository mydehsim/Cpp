# tooling/quick-start.ps1 - Tek komutla bir repo'yu build et ve test et
# ═══════════════════════════════════════════════════════════════════════════════
# Kullanım:
#   .\tooling\quick-start.ps1 benchmark      # Google Benchmark
#   .\tooling\quick-start.ps1 Concurrency    # Thread-safe containers
#   .\tooling\quick-start.ps1 litecask       # KV store
# ═══════════════════════════════════════════════════════════════════════════════

param(
    [Parameter(Mandatory=$true, Position=0)]
    [string]$RepoName,
    
    [switch]$SkipTest,
    [switch]$Clean,
    [switch]$Verbose
)

$ErrorActionPreference = "Stop"

# Workspace root bul
$WorkspaceRoot = Split-Path $PSScriptRoot -Parent
$ReposDir = Join-Path $WorkspaceRoot "cpp17_repos"

# Repo yolunu bul
$repoPath = Join-Path $ReposDir $RepoName
if (-not (Test-Path $repoPath)) {
    # Case-insensitive ara
    $found = Get-ChildItem $ReposDir -Directory | Where-Object { $_.Name -ieq $RepoName }
    if ($found) {
        $repoPath = $found.FullName
        $RepoName = $found.Name
    } else {
        Write-Host "❌ Repo bulunamadı: $RepoName" -ForegroundColor Red
        Write-Host "`nMevcut repolar:" -ForegroundColor Yellow
        Get-ChildItem $ReposDir -Directory | ForEach-Object { Write-Host "  • $($_.Name)" }
        exit 1
    }
}

Write-Host @"

╔══════════════════════════════════════════════════════════════════════════════╗
║  QUICK START: $RepoName
╚══════════════════════════════════════════════════════════════════════════════╝
"@ -ForegroundColor Magenta

# ═══════════════════════════════════════════════════════════════════════════════
# Repo özel ayarları
# ═══════════════════════════════════════════════════════════════════════════════
$cmakeExtraArgs = @()

switch ($RepoName.ToLower()) {
    "benchmark" {
        $cmakeExtraArgs = @(
            "-DBENCHMARK_ENABLE_GTEST_TESTS=OFF",
            "-DBENCHMARK_ENABLE_TESTING=ON"
        )
    }
    "clickhouse-cpp" {
        $cmakeExtraArgs = @(
            "-DWITH_OPENSSL=OFF"
        )
    }
    "cpp-taskflow" {
        $cmakeExtraArgs = @(
            "-DTF_BUILD_EXAMPLES=ON",
            "-DTF_BUILD_TESTS=ON"
        )
    }
    "sobjectizer" {
        # sobjectizer'ın kaynak dizini dev/ altında
        if (Test-Path (Join-Path $repoPath "dev\so_5\CMakeLists.txt")) {
            $repoPath = Join-Path $repoPath "dev\so_5"
        }
        $cmakeExtraArgs = @(
            "-DSOBJECTIZER_BUILD_EXAMPLES=ON"
        )
    }
    "fineftp-server" {
        # Submodule kontrolü
        $submoduleDir = Join-Path $repoPath "thirdparty"
        if ((Test-Path $submoduleDir) -and -not (Get-ChildItem $submoduleDir -Recurse -File | Select-Object -First 1)) {
            Write-Host "📦 Submodule'lar güncelleniyor..." -ForegroundColor Cyan
            Push-Location $repoPath
            git submodule update --init --recursive
            Pop-Location
        }
    }
}

# ═══════════════════════════════════════════════════════════════════════════════
# Build
# ═══════════════════════════════════════════════════════════════════════════════
$buildScript = Join-Path $PSScriptRoot "build.ps1"
$buildArgs = @{
    Path = $repoPath
    Config = "Release"
}
if ($Clean) { $buildArgs.Clean = $true }
if ($Verbose) { $buildArgs.Verbose = $true }

# vcpkg.json varsa vcpkg kullan
$hasVcpkgManifest = Test-Path (Join-Path $repoPath "vcpkg.json")
if (-not $hasVcpkgManifest) {
    $buildArgs.NoVcpkg = $true
}

& $buildScript @buildArgs

if ($LASTEXITCODE -ne 0) {
    Write-Host "`n❌ Build başarısız!" -ForegroundColor Red
    exit $LASTEXITCODE
}

# ═══════════════════════════════════════════════════════════════════════════════
# Test
# ═══════════════════════════════════════════════════════════════════════════════
if (-not $SkipTest) {
    Write-Host "`n" -NoNewline
    $testScript = Join-Path $PSScriptRoot "test.ps1"
    & $testScript -Path $repoPath -Config "Release"
}

# ═══════════════════════════════════════════════════════════════════════════════
# Örnek çalıştırma ipuçları
# ═══════════════════════════════════════════════════════════════════════════════
Write-Host @"

════════════════════════════════════════════════════════════════════════════════
  📚 SIRADAKI ADIMLAR
════════════════════════════════════════════════════════════════════════════════
"@ -ForegroundColor Cyan

$buildDir = Join-Path $repoPath "build"
if (Test-Path $buildDir) {
    $exes = Get-ChildItem $buildDir -Recurse -Filter "*.exe" -ErrorAction SilentlyContinue | 
            Where-Object { $_.FullName -notlike "*CMakeFiles*" } |
            Select-Object -First 5
    
    if ($exes) {
        Write-Host "  Çalıştırılabilir dosyalar:" -ForegroundColor White
        foreach ($exe in $exes) {
            $relativePath = $exe.FullName.Replace($repoPath, "").TrimStart("\")
            Write-Host "    .\$relativePath" -ForegroundColor Gray
        }
    }
}

switch ($RepoName.ToLower()) {
    "benchmark" {
        Write-Host @"
  
  Google Benchmark kullanımı:
    1. Kendi benchmark dosyanı oluştur
    2. #include <benchmark/benchmark.h>
    3. BENCHMARK(BM_MyFunction);
    4. Çalıştır ve sonuçları analiz et
"@ -ForegroundColor White
    }
    "concurrency" {
        Write-Host @"
  
  Concurrency kullanımı:
    1. #include "UnorderedMap.hpp"
    2. concurrent::UnorderedMap<K, V> map;
    3. Thread-safe insert/find/erase
"@ -ForegroundColor White
    }
    "litecask" {
        Write-Host @"
  
  LiteCask kullanımı:
    1. #include "litecask/litecask.hpp"
    2. litecask::DB db("mydata");
    3. db.put("key", "value");
    4. auto val = db.get("key");
"@ -ForegroundColor White
    }
    "cpp-taskflow" {
        Write-Host @"
  
  Taskflow kullanımı:
    1. #include <taskflow/taskflow.hpp>
    2. tf::Taskflow taskflow;
    3. auto [A, B, C] = taskflow.emplace(...);
    4. tf::Executor executor;
    5. executor.run(taskflow).wait();
"@ -ForegroundColor White
    }
}

Write-Host "`n🎉 Kolay gelsin!" -ForegroundColor Magenta
