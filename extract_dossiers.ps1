# extract_dossiers.ps1
param(
  [string]$Root = "$PWD\cpp17_repos",
  [string]$Dossiers = "$PWD\dossiers",
  [switch]$Shallow = $true,
  [switch]$Zip = $true
)

$ErrorActionPreference = "Stop"

# --- Repos to clone ---
$Repos = @(
  "https://github.com/Brewtarget/brewtarget.git",
  "https://github.com/fougue/mayo.git",
  "https://github.com/vgc/vgc.git",
  "https://github.com/mmertama/FigmaQML.git",
  "https://github.com/jpvanoosten/LearningDirectX12.git",
  "https://github.com/Stiffstream/sobjectizer.git",
  "https://github.com/Kardbord/Concurrency.git",
  "https://github.com/eclipse-ecal/fineftp-server.git",
  "https://github.com/szandara/cpp-taskflow.git",
  "https://github.com/ClickHouse/clickhouse-cpp.git",
  "https://github.com/topling/toplingdb.git",
  "https://github.com/dicroce/nanots.git",
  "https://github.com/dfeneyrou/litecask.git",
  "https://github.com/bw-hro/sqlitemap.git",
  "https://github.com/google/benchmark.git"
)

function Ensure-Dir([string]$p) {
  if (!(Test-Path $p)) { New-Item -ItemType Directory -Path $p | Out-Null }
}

function Copy-IfExists([string]$src, [string]$dst) {
  if (Test-Path $src) {
    Ensure-Dir (Split-Path $dst -Parent)
    Copy-Item $src $dst -Recurse -Force
  }
}

function Get-RepoName([string]$url) {
  $name = [IO.Path]::GetFileNameWithoutExtension($url)
  return $name
}

function Write-DirTreeLimited([string]$base, [int]$maxDepth, [string]$outFile) {
  $baseFull = (Resolve-Path $base).Path
  $dirs = Get-ChildItem -Path $baseFull -Directory -Recurse -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -notmatch '\\.git(\\|$)' }

  $lines = @()
  foreach ($d in $dirs) {
    $rel = $d.FullName.Substring($baseFull.Length).TrimStart('\')
    if ([string]::IsNullOrWhiteSpace($rel)) { continue }
    $depth = ($rel -split '\\').Count
    if ($depth -le $maxDepth) { $lines += $rel }
  }
  $lines = $lines | Sort-Object
  $lines | Set-Content -Encoding UTF8 $outFile
}

function Write-Signals([string]$src, [string]$outFile) {
  $pattern = 'CMAKE_CXX_STANDARD|cxx_std_17|-std=c\+\+17|/std:c\+\+17|clang-tidy|clang-format|sanitize|ASAN|TSAN|UBSAN|thread|mutex|atomic|condition_variable|Qt::|QThread|sqlite|ClickHouse|lmdb|rocksdb|wal|lsm'

  $rg = Get-Command rg -ErrorAction SilentlyContinue
  if ($rg) {
    Push-Location $src
    try {
      rg -n --no-heading -S $pattern . 2>$null | Set-Content -Encoding UTF8 $outFile
    } finally { Pop-Location }
    return
  }

  # Fallback: Select-String (slower). Restrict to typical text/source files.
  $exts = @(".cmake",".txt",".md",".rst",".yml",".yaml",".json",".ini",".h",".hpp",".hh",".c",".cc",".cpp",".cxx",".in",".props",".targets",".vcxproj",".sln")
  $files = Get-ChildItem -Path $src -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object {
      $_.FullName -notmatch '\\.git(\\|$)' -and $exts -contains $_.Extension.ToLower()
    }

  $outLines = New-Object System.Collections.Generic.List[string]
  foreach ($m in ($files | Select-String -Pattern $pattern -ErrorAction SilentlyContinue)) {
    $line = "{0}:{1}:{2}" -f $m.Path, $m.LineNumber, ($m.Line.Trim())
    $outLines.Add($line)
  }
  $outLines | Set-Content -Encoding UTF8 $outFile
}

function Clone-Repo([string]$url) {
  $name = Get-RepoName $url
  $dest = Join-Path $Root $name
  if (Test-Path (Join-Path $dest ".git")) { return $name }

  Ensure-Dir $Root
  if ($Shallow) {
    git clone --depth 1 $url $dest | Out-Null
  } else {
    git clone $url $dest | Out-Null
  }
  return $name
}

function Make-Dossier([string]$name) {
  $src = Join-Path $Root $name
  $out = Join-Path $Dossiers $name

  if (Test-Path $out) { Remove-Item $out -Recurse -Force }
  Ensure-Dir $out

  # Top-level important files
  $topFiles = @(
    "README.md","README","README.txt","README.rst",
    "LICENSE","CMakeLists.txt","Makefile",
    "vcpkg.json","conanfile.py","conanfile.txt",
    ".clang-format",".clang-tidy",".editorconfig",
    "compile_commands.json"
  )
  foreach ($f in $topFiles) {
    Copy-IfExists (Join-Path $src $f) (Join-Path $out $f)
  }

  # Important dirs
  Copy-IfExists (Join-Path $src "cmake") (Join-Path $out "cmake")
  Copy-IfExists (Join-Path $src "docs") (Join-Path $out "docs")
  Copy-IfExists (Join-Path $src ".github\workflows") (Join-Path $out ".github\workflows")
  Copy-IfExists (Join-Path $src ".vscode") (Join-Path $out ".vscode")

  # dir tree + signals
  Write-DirTreeLimited $src 4 (Join-Path $out "dir_tree.txt")
  Write-Signals $src (Join-Path $out "signals_rg.txt")

  # optional zip
  if ($Zip) {
    $zipPath = Join-Path $Dossiers "$name.zip"
    if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
    Compress-Archive -Path (Join-Path $out "*") -DestinationPath $zipPath -Force
  }
}

# --- Run ---
Ensure-Dir $Root
Ensure-Dir $Dossiers

Write-Host "Cloning repos to: $Root"
$names = @()
foreach ($r in $Repos) { $names += (Clone-Repo $r) }

Write-Host "Creating dossiers in: $Dossiers"
foreach ($n in $names) { Make-Dossier $n }

Write-Host "OK ✅ Dossiers ready at: $Dossiers"
