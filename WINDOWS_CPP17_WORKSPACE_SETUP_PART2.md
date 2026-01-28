## E) REPO-BY-REPO KILAVUZ

### Özet Tablo

| # | Repo | Öğrenme Kazanımı | Build Adımı | Test Adımı | Notlar/Tehlikeler |
|---|------|------------------|-------------|------------|-------------------|
| 1 | **benchmark** | Microbenchmarking, Google style benchmark yazımı | `cmake --preset=default` | `ctest --preset=default` | Header-only değil, lib build gerekir |
| 2 | **brewtarget** | Qt6 GUI, SQLite, Meson build sistemi | Meson kullanır, CMake değil | - | ⚠️ Qt6 + Boost bağımlılığı ağır |
| 3 | **clickhouse-cpp** | Database client, compression, protocol impl | `cmake --preset=default` | `ctest --preset=default` | Bundled deps var, vcpkg gerekmez |
| 4 | **Concurrency** | Thread-safe containers, shared_mutex, sharding | Header-only, örnek için build | GTest FetchContent | ✅ En kolay başlangıç |
| 5 | **cpp-taskflow** | Task parallelism, work-stealing, DAG execution | `cmake --preset=default` | doctest | ✅ Header-only, örnekler mükemmel |
| 6 | **FigmaQML** | Qt6 Quick, code generation, design tools | Qt6 gerekli | - | Qt Creator ile daha kolay |
| 7 | **fineftp-server** | FTP protocol, async I/O, embedded server | `cmake --preset=default` | GTest submodule | Asio bundled |
| 8 | **LearningDirectX12** | DirectX 12, modern graphics, shaders | CMake + extern/ deps | - | ⚠️ DirectX SDK, GPU gerekli |
| 9 | **litecask** | Single-header KV store, Bitcask algorithm | `cmake --preset=default` | doctest | ✅ Tek header, çok öğretici |
| 10 | **mayo** | Qt6 + OpenCascade, 3D CAD, STEP/IGES parser | vcpkg + Qt6 + OCC | Qt Test | ⚠️ En ağır bağımlılık |
| 11 | **nanots** | Time-series DB, streaming, embedded storage | `cmake --preset=default` | Custom | Performans odaklı |
| 12 | **sobjectizer** | Actor model, CSP channels, message passing | `cmake --preset=default` | Custom + CTest | ✅ Production-ready concurrency |
| 13 | **sqlitemap** | vcpkg manifest, single-header, SQLite wrapper | `cmake --preset=default` | Catch2 | ✅ vcpkg örneği için mükemmel |
| 14 | **toplingdb** | RocksDB fork, embedded HTTP, advanced KV | Linux odaklı | GTest | ⚠️ Windows desteği zayıf |
| 15 | **vgc** | Vector graphics, Python binding, animation | vcpkg + Qt5 + Python | GTest | Büyük proje, modüler yapı |

---

### Repo Detayları

#### 1. benchmark (Google Benchmark)

```powershell
# İlk Çalıştırma
cd cpp17_repos\benchmark

# Build (kendi CMake'i var, vcpkg gerekmez)
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DBENCHMARK_ENABLE_GTEST_TESTS=OFF
cmake --build build --config Release

# Test
cd build && ctest -C Release --output-on-failure

# Örnek benchmark çalıştır
.\build\test\benchmark_test.exe
```

**Öğrenme Kazanımları:**
- `BENCHMARK()` ve `BENCHMARK_F()` macro kullanımı
- DoNotOptimize, ClobberMemory
- Fixture ve templated benchmark
- JSON/CSV output formatları

**⚠️ Windows Notları:**
- `BENCHMARK_ENABLE_GTEST_TESTS=OFF` çünkü GTest submodule sorunlu olabilir
- Release modda test et (Debug çok yavaş)

---

#### 2. clickhouse-cpp

```powershell
cd cpp17_repos\clickhouse-cpp

# Build (bundled deps kullanır)
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DWITH_OPENSSL=OFF
cmake --build build --config Release

# Test (ClickHouse server gerekli, yoksa unit testler)
cd build && ctest -C Release -R ".*Unit.*"
```

**Öğrenme Kazanımları:**
- Database client mimarisi
- Wire protocol implementation
- Compression (LZ4, ZSTD) entegrasyonu
- Connection pooling patterns

**⚠️ Windows Notları:**
- OpenSSL opsiyonel, kapatabilirsin
- Integration testler için Docker'da ClickHouse lazım

---

#### 3. Concurrency (Header-Only Thread-Safe Containers)

```powershell
cd cpp17_repos\Concurrency

# Sadece örnek build (header-only lib)
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build

# Test
cd build && ctest --output-on-failure
```

**Öğrenme Kazanımları:**
- `std::shared_mutex` (reader-writer lock)
- Lock-free sharding stratejisi
- Thread-safe STL wrapper pattern
- `std::scoped_lock` kullanımı

**✅ En İyi Başlangıç Noktası:**
- Header-only = hemen kullanabilirsin
- Kod kısa ve öğretici
- Modern C++17 özellikleri

---

#### 4. cpp-taskflow (Taskflow)

```powershell
cd cpp17_repos\cpp-taskflow

# Build (header-only ama examples için)
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DTF_BUILD_EXAMPLES=ON
cmake --build build

# Örnek çalıştır
.\build\examples\simple.exe
.\build\examples\parallel_for.exe
.\build\examples\graph_traversal.exe

# Test
cd build && ctest --output-on-failure
```

**Öğrenme Kazanımları:**
- Task graph (DAG) oluşturma
- Work-stealing scheduler
- `tf::Taskflow`, `tf::Executor`
- Conditional tasking, composition

**✅ Neden Harika:**
- Header-only, tek include
- Dokümantasyon mükemmel
- Görsel DAG export (GraphViz)

---

#### 5. litecask (Single-Header KV Store)

```powershell
cd cpp17_repos\litecask

# Build
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build

# Test
cd build && ctest --output-on-failure
```

**Öğrenme Kazanımları:**
- Bitcask storage algorithm
- Memory-mapped files
- LSM-tree benzeri compaction
- Single-header library tasarımı

**✅ Neden Öğretici:**
- Tek dosyada tüm storage engine
- Persistence pattern'ları
- Crash recovery

---

#### 6. sobjectizer (Actor Framework)

```powershell
cd cpp17_repos\sobjectizer

# Build
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DSOBJECTIZER_BUILD_EXAMPLES=ON
cmake --build build

# Örnek çalıştır
.\build\dev\sample\hello\hello.exe
.\build\dev\sample\ping_pong\ping_pong.exe

# Test
cd build && ctest --output-on-failure
```

**Öğrenme Kazanımları:**
- Actor Model implementasyonu
- Message passing patterns
- CSP (Communicating Sequential Processes)
- Mbox (mailbox) ve subscription

**✅ Production-Ready:**
- 10+ yıllık battle-tested
- Örnekler çok zengin

---

#### 7. sqlitemap (vcpkg Manifest Örneği)

```powershell
cd cpp17_repos\sqlitemap

# Bu repo vcpkg.json var, manifest mode kullanır
cmake -B build -G Ninja `
    -DCMAKE_BUILD_TYPE=Release `
    -DCMAKE_TOOLCHAIN_FILE="$env:VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake"
cmake --build build

# Test (Catch2)
cd build && ctest --output-on-failure
```

**Öğrenme Kazanımları:**
- vcpkg manifest mode (`vcpkg.json`)
- SQLite C++ wrapper pattern
- Catch2 test framework
- Serialization (cereal, nlohmann-json)

**✅ vcpkg Öğrenmek İçin İdeal:**
- Gerçek vcpkg.json örneği
- Birden fazla bağımlılık yönetimi

---

#### 8. fineftp-server

```powershell
cd cpp17_repos\fineftp-server

# Submodule'ları güncelle
git submodule update --init --recursive

# Build
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build

# Test
cd build && ctest --output-on-failure
```

**Öğrenme Kazanımları:**
- FTP protocol implementation
- Asio async I/O
- Embedded server pattern
- Cross-platform network code

---

#### 9. mayo (3D CAD Viewer)

```powershell
# ⚠️ EN AĞIR BAĞIMLILIK - Dikkatli ol

cd cpp17_repos\mayo

# Önce OpenCASCADE + Qt6 yüklenmeli
# vcpkg ile (uzun sürer, ~30 dk):
# vcpkg install opencascade qt

# CMake (varsayım: OCC ve Qt6 yolları ayarlı)
cmake -B build -G Ninja `
    -DCMAKE_BUILD_TYPE=Release `
    -DCMAKE_TOOLCHAIN_FILE="$env:VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake"
cmake --build build

# Çalıştır
.\build\bin\mayo.exe
```

**Öğrenme Kazanımları:**
- Qt6 + CMake entegrasyonu
- OpenCASCADE 3D kernel
- STEP/IGES/STL dosya formatları
- Task-based parallelism (TaskManager)
- Signal/Slot thread safety

**⚠️ Windows Notları:**
- OpenCASCADE build 20+ dk sürer
- Qt6 5+ GB disk
- Alternatif: Pre-built binary indir

---

#### 10. vgc (Vector Graphics)

```powershell
cd cpp17_repos\vgc

# vcpkg bağımlılıkları
# vcpkg install freetype harfbuzz

# Build
cmake -B build -G Ninja `
    -DCMAKE_BUILD_TYPE=Release `
    -DCMAKE_TOOLCHAIN_FILE="$env:VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake"
cmake --build build

# Test
cd build && ctest --output-on-failure
```

**Öğrenme Kazanımları:**
- Modüler C++ proje yapısı
- Python bindings (pybind11)
- OpenGL rendering
- Qt integration

---

### ⚠️ Windows'ta Sorunlu Repolar

| Repo | Sorun | Çözüm |
|------|-------|-------|
| **toplingdb** | Linux-only özellikler (io_uring, jemalloc) | WSL2 kullan veya atla |
| **brewtarget** | Meson + Boost + Qt karmaşık | Qt Creator kullan |
| **LearningDirectX12** | DirectX SDK, GPU driver | Visual Studio ile aç |
| **nanots** | Platform-specific optimizations | Sadece kod oku |

---

## F) ÖĞRENİM PLANI (4 Hafta)

### Format: 50 dk çalışma + 10 dk mola (Pomodoro)

```
╔══════════════════════════════════════════════════════════════════════════════╗
║                           HAFTA 1: TEMELLERİ AT                              ║
╠══════════════════════════════════════════════════════════════════════════════╣
║ Gün 1 (Pazartesi) - Bootstrap                                                ║
║ ├─ Pomodoro 1: Araç kurulumu (winget komutları)                             ║
║ ├─ Pomodoro 2: vcpkg kurulumu + VCPKG_ROOT                                  ║
║ └─ Pomodoro 3: VS Code extensions + ilk cmake test                          ║
║                                                                              ║
║ Gün 2-3 - Concurrency repo                                                   ║
║ ├─ Pomodoro 1: README oku, yapıyı anla                                      ║
║ ├─ Pomodoro 2: UnorderedMap.hpp kodunu incele                               ║
║ ├─ Pomodoro 3: shared_mutex nasıl çalışıyor? Dokümantasyon                  ║
║ ├─ Pomodoro 4: Kendi test dosyanı yaz                                       ║
║ └─ Pomodoro 5: ShardedUnorderedMap karşılaştır                              ║
║                                                                              ║
║ Gün 4-5 - cpp-taskflow                                                       ║
║ ├─ Pomodoro 1-2: Taskflow dokümantasyonu                                    ║
║ ├─ Pomodoro 3: simple.cpp örneğini çalıştır                                 ║
║ ├─ Pomodoro 4: parallel_for örneği                                          ║
║ ├─ Pomodoro 5: Kendi DAG'ını yaz                                            ║
║ └─ Pomodoro 6: GraphViz export dene                                         ║
║                                                                              ║
║ 📦 Mini Proje 1: Thread-safe logger                                         ║
║    - Concurrency'den öğrendiklerini kullan                                  ║
║    - Taskflow ile async file write                                          ║
╚══════════════════════════════════════════════════════════════════════════════╝

╔══════════════════════════════════════════════════════════════════════════════╗
║                           HAFTA 2: STORAGE & BENCHMARK                       ║
╠══════════════════════════════════════════════════════════════════════════════╣
║ Gün 1-2 - litecask                                                           ║
║ ├─ Pomodoro 1: Bitcask paper oku (kısa)                                     ║
║ ├─ Pomodoro 2: litecask.hpp ana yapısını incele                             ║
║ ├─ Pomodoro 3: Memory-mapped file nasıl çalışıyor?                          ║
║ ├─ Pomodoro 4: CRUD operasyonları test et                                   ║
║ └─ Pomodoro 5: Compaction mekanizması                                       ║
║                                                                              ║
║ Gün 3-4 - benchmark                                                          ║
║ ├─ Pomodoro 1: Google Benchmark dokümantasyonu                              ║
║ ├─ Pomodoro 2: İlk benchmark yaz (string copy vs move)                      ║
║ ├─ Pomodoro 3: DoNotOptimize/ClobberMemory                                  ║
║ ├─ Pomodoro 4: Fixture benchmark                                            ║
║ └─ Pomodoro 5: JSON output + analiz                                         ║
║                                                                              ║
║ Gün 5 - Entegrasyon                                                          ║
║ ├─ Pomodoro 1-2: litecask performansını benchmark et                        ║
║ └─ Pomodoro 3: Sonuçları dokümante et                                       ║
║                                                                              ║
║ 📦 Mini Proje 2: Benchmarked KV Store wrapper                               ║
║    - litecask üzerine type-safe wrapper                                     ║
║    - Google Benchmark ile performans ölçümü                                 ║
╚══════════════════════════════════════════════════════════════════════════════╝

╔══════════════════════════════════════════════════════════════════════════════╗
║                           HAFTA 3: NETWORK & ACTOR MODEL                     ║
╠══════════════════════════════════════════════════════════════════════════════╣
║ Gün 1-2 - fineftp-server                                                     ║
║ ├─ Pomodoro 1: FTP protokolü temelleri                                      ║
║ ├─ Pomodoro 2: Asio async model                                             ║
║ ├─ Pomodoro 3: Server sınıfını incele                                       ║
║ ├─ Pomodoro 4: Client bağlantısı test et                                    ║
║ └─ Pomodoro 5: Error handling patterns                                      ║
║                                                                              ║
║ Gün 3-5 - sobjectizer                                                        ║
║ ├─ Pomodoro 1-2: Actor Model konsepti                                       ║
║ ├─ Pomodoro 3: hello.cpp örneği                                             ║
║ ├─ Pomodoro 4: ping_pong.cpp (message passing)                              ║
║ ├─ Pomodoro 5: Mbox ve subscription                                         ║
║ ├─ Pomodoro 6: Coop ve agent lifecycle                                      ║
║ └─ Pomodoro 7-8: Kendi actor'ünü yaz                                        ║
║                                                                              ║
║ 📦 Mini Proje 3: Actor-based chat server                                    ║
║    - sobjectizer actor'leri                                                 ║
║    - fineftp'den öğrenilen network patterns                                 ║
╚══════════════════════════════════════════════════════════════════════════════╝

╔══════════════════════════════════════════════════════════════════════════════╗
║                           HAFTA 4: DATABASE & vcpkg MASTERY                  ║
╠══════════════════════════════════════════════════════════════════════════════╣
║ Gün 1-2 - clickhouse-cpp                                                     ║
║ ├─ Pomodoro 1: ClickHouse temelleri (Docker ile)                            ║
║ ├─ Pomodoro 2: Client API'yi incele                                         ║
║ ├─ Pomodoro 3: Connection ve Query                                          ║
║ ├─ Pomodoro 4: Columnar data handling                                       ║
║ └─ Pomodoro 5: Compression options                                          ║
║                                                                              ║
║ Gün 3-4 - sqlitemap                                                          ║
║ ├─ Pomodoro 1: vcpkg.json anatomisi                                         ║
║ ├─ Pomodoro 2: Catch2 test framework                                        ║
║ ├─ Pomodoro 3: SQLite wrapper pattern                                       ║
║ ├─ Pomodoro 4: Serialization (cereal)                                       ║
║ └─ Pomodoro 5: Kendi vcpkg.json yaz                                         ║
║                                                                              ║
║ Gün 5 - Capstone                                                             ║
║ ├─ Pomodoro 1-3: Tüm öğrendiklerini birleştir                               ║
║ └─ Pomodoro 4-5: Portfolio projesi planla                                   ║
║                                                                              ║
║ 📦 Mini Proje 4: Time-series data collector                                 ║
║    - clickhouse-cpp ile remote storage                                      ║
║    - sqlitemap ile local cache                                              ║
║    - Taskflow ile parallel ingestion                                        ║
╚══════════════════════════════════════════════════════════════════════════════╝
```

### İlerleme Takip Tablosu

```markdown
| Hafta | Repo 1 | Repo 2 | Mini Proje | Durum |
|-------|--------|--------|------------|-------|
| 1 | Concurrency | cpp-taskflow | Thread-safe logger | ⬜ |
| 2 | litecask | benchmark | Benchmarked KV | ⬜ |
| 3 | fineftp-server | sobjectizer | Actor chat | ⬜ |
| 4 | clickhouse-cpp | sqlitemap | TS collector | ⬜ |
```

---

## G) OPSİYONEL AMA GÜÇLÜ

### G.1) Workspace Superbuild Yaklaşımı

Upstream repo'lara dokunmadan overlay/patch sistemi:

```
003_deepCpp/
├── overlays/                    # ← Yeni klasör
│   ├── benchmark/
│   │   └── CMakePresets.json   # Overlay preset
│   ├── litecask/
│   │   └── vcpkg.json          # Overlay manifest
│   └── patches/
│       └── mayo-windows.patch  # Git patch dosyası
├── superbuild/
│   └── CMakeLists.txt          # ExternalProject_Add ile hepsini build
└── cpp17_repos/                 # Upstream'ler (dokunulmaz)
```

**Superbuild CMakeLists.txt:**

```cmake
cmake_minimum_required(VERSION 3.21)
project(DeepCpp_Superbuild)

include(ExternalProject)

# Ortak değişkenler
set(REPOS_DIR "${CMAKE_SOURCE_DIR}/../cpp17_repos")
set(BUILD_DIR "${CMAKE_BINARY_DIR}/repos")

# Benchmark
ExternalProject_Add(benchmark
    SOURCE_DIR "${REPOS_DIR}/benchmark"
    BINARY_DIR "${BUILD_DIR}/benchmark"
    CMAKE_ARGS
        -DCMAKE_BUILD_TYPE=Release
        -DBENCHMARK_ENABLE_GTEST_TESTS=OFF
    INSTALL_COMMAND ""
)

# Concurrency (header-only, sadece test için)
ExternalProject_Add(concurrency
    SOURCE_DIR "${REPOS_DIR}/Concurrency"
    BINARY_DIR "${BUILD_DIR}/Concurrency"
    CMAKE_ARGS -DCMAKE_BUILD_TYPE=Release
    INSTALL_COMMAND ""
)

# ... diğer repolar
```

### G.2) Sanitizer Önerileri (Windows Uyumlu)

```powershell
# Address Sanitizer (ASAN) - MSVC destekler
cmake -B build-asan -G Ninja `
    -DCMAKE_BUILD_TYPE=Debug `
    -DCMAKE_CXX_FLAGS="/fsanitize=address" `
    -DCMAKE_C_FLAGS="/fsanitize=address"

# Not: Windows'ta şunlar ÇALIŞMAZ:
# - ThreadSanitizer (TSan) → Sadece Linux/macOS
# - MemorySanitizer (MSan) → Sadece Linux
# - UndefinedBehaviorSanitizer (UBSan) → Clang-cl ile kısmen

# Alternatif: Dr. Memory (Windows için Valgrind benzeri)
# https://drmemory.org/
winget install Google.DrMemory

# Kullanım:
drmemory -- .\build\Release\myapp.exe
```

### G.3) Performans Profiling (Windows)

```powershell
# 1. Visual Studio Profiler (en iyi)
# VS Build Tools ile gelir, komut satırından:
vsdiag --cpu-sampling myapp.exe

# 2. Tracy Profiler (cross-platform, gerçek zamanlı)
# https://github.com/wolfpld/tracy
vcpkg install tracy

# 3. Intel VTune (ücretsiz)
winget install Intel.VTune

# 4. Windows Performance Analyzer (WPA)
# Windows SDK ile gelir
wpr -start CPU -filemode
# ... programı çalıştır
wpr -stop profile.etl
wpa profile.etl
```

---

## H) SORULAR VE DEFAULT KARARLAR

### ❓ Soru 1: Visual Studio mu yoksa sadece Build Tools mı?

**Varsayılan:** Sadece Build Tools (daha hafif, 8GB vs 30GB)

Eğer tam Visual Studio istersen:
```powershell
winget install Microsoft.VisualStudio.2022.Community --override "--add Microsoft.VisualStudio.Workload.NativeDesktop"
```

---

### ❓ Soru 2: vcpkg classic mode mu yoksa manifest mode mu?

**Varsayılan:** Manifest mode (modern, reproducible)

- Her repo kendi `vcpkg.json` dosyasına sahip olur
- `vcpkg install` yerine CMake otomatik halleder
- CI/CD için ideal

Classic mode istersen:
```powershell
vcpkg install boost sqlite3 gtest
```

---

### ❓ Soru 3: Hangi repolardan başlayayım?

**Varsayılan Sıralama (kolaydan zora):**

1. **Concurrency** - Header-only, basit, hemen başla
2. **cpp-taskflow** - Header-only, dokümantasyon harika
3. **litecask** - Tek header, storage öğren
4. **benchmark** - Build gerekli ama basit
5. **sobjectizer** - Orta zorluk, actor model
6. **sqlitemap** - vcpkg manifest örneği
7. **fineftp-server** - Network, submodule
8. **clickhouse-cpp** - Database client
9. *(Diğerleri - Qt/DirectX gerekliler daha sonra)*

---

### 🎯 Eğer Hiç Cevap Vermezsen:

1. **Visual Studio Build Tools** kurulacak (Community değil)
2. **vcpkg manifest mode** kullanılacak
3. **Concurrency → cpp-taskflow → litecask** sıralamasıyla başlanacak
4. **Mayo ve DirectX12** en sona bırakılacak (ağır bağımlılıklar)
5. **Clang-format Google style** uygulanacak

---

## 🚀 HEMEN BAŞLA

```powershell
# 1. Bu dosyaları oluştur (otomatik yapılacak)
# 2. Admin PowerShell aç
# 3. Şunu çalıştır:

cd C:\Users\mydehsim\Documents\001_Projeler\003_deepCpp
.\bootstrap.ps1

# 4. İlk repo'yu test et:
cd cpp17_repos\Concurrency
cmake -B build -G Ninja
cmake --build build
ctest --test-dir build --output-on-failure

# 5. Başarılıysa, öğrenime başla! 🎉
```

---

*Bu doküman Windows C++17 workspace kurulumu için kapsamlı bir referanstır. Sorularınız için GitHub Issues veya PR açabilirsiniz.*
