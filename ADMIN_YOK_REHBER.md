# ADMIN YOK - Kurulum Rehberi

## 🎯 Admin Hakları Olmadan C++ Geliştirme

### Hızlı Başlangıç

```powershell
# PowerShell'de çalıştır (Normal kullanıcı, admin DEĞİL)
cd C:\Users\mydehsim\Documents\001_Projeler\003_deepCpp
.\bootstrap-no-admin.ps1
```

Bu script:
1. **Scoop** kurar (user-level package manager)
2. **MinGW-w64 GCC** kurar (MSVC yerine)
3. **CMake, Ninja, LLVM** kurar
4. **vcpkg** kurar
5. Tümünü user dizinine kurar (admin gerektirmez)

---

## 📦 Kurulacak Araçlar

| Araç | Nereden | Admin? | Konum |
|------|---------|--------|-------|
| Scoop | scoop.sh | ❌ | `%USERPROFILE%\scoop` |
| MinGW-w64 | MSYS2 via Scoop | ❌ | `%USERPROFILE%\scoop\apps\msys2` |
| CMake | Scoop | ❌ | `%USERPROFILE%\scoop\apps\cmake` |
| Ninja | Scoop | ❌ | `%USERPROFILE%\scoop\apps\ninja` |
| LLVM | Scoop | ❌ | `%USERPROFILE%\scoop\apps\llvm` |
| vcpkg | Git clone | ❌ | `%USERPROFILE%\vcpkg` |

---

## ⚠️ MSVC vs MinGW-w64

### ✅ MinGW-w64 ile ÇALIŞAN Repolar

| Repo | Zorluk | Notlar |
|------|--------|--------|
| **Concurrency** | ⭐ | Header-only, GCC mükemmel |
| **cpp-taskflow** | ⭐ | Header-only, GCC mükemmel |
| **litecask** | ⭐⭐ | GCC ile test edilmiş |
| **benchmark** | ⭐⭐ | GCC resmi desteklenir |
| **sobjectizer** | ⭐⭐⭐ | GCC ile build edilir |
| **clickhouse-cpp** | ⭐⭐⭐ | GCC uyumlu |
| **fineftp-server** | ⭐⭐⭐ | Asio GCC destekler |

### ❌ MinGW-w64 ile SORUNLU Repolar

| Repo | Sorun | Alternatif |
|------|-------|------------|
| **mayo** | Qt6 + OpenCascade, MSVC gerektirir | GitHub'da pre-built binary indir |
| **LearningDirectX12** | DirectX SDK Windows-only, MSVC gerekli | WSL2 + Wine veya VM |
| **brewtarget** | Qt5/6, Boost, MSVC tercih edilir | Atlayabilirsin |
| **vgc** | Qt5, Python binding, MSVC öneriliyor | Kod okuma yap |
| **toplingdb** | Linux odaklı, Windows desteği zayıf | WSL2 kullan |

---

## 🚀 İlk Build (MinGW-w64)

### Örnek: Concurrency

```powershell
cd cpp17_repos\Concurrency

# Configure (GCC derleyici belirt)
cmake -B build -G Ninja `
    -DCMAKE_CXX_COMPILER=g++ `
    -DCMAKE_C_COMPILER=gcc `
    -DCMAKE_BUILD_TYPE=Release

# Build
cmake --build build

# Test
cd build
ctest --output-on-failure
```

### Örnek: benchmark

```powershell
cd cpp17_repos\benchmark

cmake -B build -G Ninja `
    -DCMAKE_CXX_COMPILER=g++ `
    -DCMAKE_BUILD_TYPE=Release `
    -DBENCHMARK_ENABLE_GTEST_TESTS=OFF

cmake --build build
```

---

## 🛠️ Tooling Scriptlerini Güncelle

MinGW kullanımı için tooling scriptlerine `-DCMAKE_CXX_COMPILER=g++` eklemen gerekebilir:

```powershell
# tooling/build.ps1 içinde
$cmakeArgs += @(
    "-DCMAKE_CXX_COMPILER=g++",
    "-DCMAKE_C_COMPILER=gcc"
)
```

---

## 💡 vcpkg ile MinGW

vcpkg MinGW triplet'i:

```powershell
# x64-mingw-dynamic veya x64-mingw-static kullan
cmake -B build -G Ninja `
    -DCMAKE_TOOLCHAIN_FILE="$env:VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake" `
    -DVCPKG_TARGET_TRIPLET=x64-mingw-dynamic `
    -DCMAKE_CXX_COMPILER=g++
```

**Not:** Bazı vcpkg paketleri MinGW için build edilmemiş olabilir.

---

## 🐛 Sık Karşılaşılan Sorunlar

### 1. "g++ bulunamadı"

```powershell
# PATH'e MSYS2 MinGW64'ü ekle
$env:Path = "$env:USERPROFILE\scoop\apps\msys2\current\mingw64\bin;$env:Path"

# Kontrol
g++ --version
```

### 2. "ninja: error: loading 'build.ninja'"

CMake configure tekrar çalıştır:

```powershell
Remove-Item -Recurse -Force build
cmake -B build -G Ninja -DCMAKE_CXX_COMPILER=g++
```

### 3. "undefined reference to `__imp_CreateFileW`"

MinGW Windows API link sorunları - `CMakeLists.txt`'e ekle:

```cmake
if(MINGW)
    target_link_libraries(myapp PRIVATE -static-libgcc -static-libstdc++ -Wl,-Bstatic -lstdc++ -lpthread -Wl,-Bdynamic)
endif()
```

### 4. Qt/OpenCascade gerektiren projeler

**Çözüm:** Bu projeleri atla veya WSL2 + Ubuntu'da çalış:

```powershell
# WSL2 kurulumu (admin gerektirir ama bir kere)
wsl --install

# Ubuntu'da
sudo apt install build-essential cmake ninja-build clang-format git
```

---

## 📚 Önerilen Öğrenim Rotası (Admin Yok)

### Hafta 1: Header-Only Libraries

```
Pazartesi-Salı:    Concurrency (thread-safe containers)
Çarşamba-Perşembe: cpp-taskflow (task parallelism)
Cuma:              Mini proje: Thread-safe logger
```

### Hafta 2: Storage & Benchmark

```
Pazartesi-Salı:    litecask (KV store)
Çarşamba-Perşembe: benchmark (Google Benchmark)
Cuma:              Mini proje: Benchmark litecask
```

### Hafta 3: Network & Concurrency

```
Pazartesi-Salı:    fineftp-server (Asio, FTP)
Çarşamba-Perşembe: sobjectizer (Actor model)
Cuma:              Mini proje: Actor-based echo server
```

### Hafta 4: Database

```
Pazartesi-Salı:    clickhouse-cpp (DB client)
Çarşamba-Perşembe: sqlitemap (SQLite wrapper)
Cuma:              Capstone proje: Data pipeline
```

---

## 🎓 Mayo'yu Öğrenme (Build Etmeden)

Mayo build edemezsin (Qt + OpenCascade + MSVC gerekli) ama **kod okuma** yapabilirsin:

```powershell
# Mayo kaynak kodunu incele
cd cpp17_repos\mayo

# Öğretici dosyalar:
code src/base/task_manager.h      # Task parallelism
code src/base/signal.h            # Thread-safe signals
code src/app/main.cpp             # App structure
code src/base/text_id.h           # i18n system

# VS Code'da arama yap
# Ctrl+Shift+F → "std::async"
# Ctrl+Shift+F → "std::mutex"
```

**Okumanı Önerdiğim Konular:**
- `TaskManager`: `std::async` + `std::future` kullanımı
- `Signal`/`Slot`: Thread-safe event handling
- `cafGlobalMutex()`: Mutex pattern (OpenCascade serialization)
- `thread_local` optimizations: `StringConv.cpp`

---

## ✅ Özet

| Ne | Durum |
|----|-------|
| Admin gerektirmeyen kurulum | ✅ `bootstrap-no-admin.ps1` |
| MinGW-w64 GCC derleyici | ✅ Scoop ile |
| CMake, Ninja, clang-format | ✅ Scoop ile |
| vcpkg (user dizini) | ✅ Git clone |
| Header-only repolar | ✅ Sorunsuz |
| Çoğu C++17 repo | ✅ GCC ile çalışır |
| Mayo/Qt/DirectX12 | ❌ Kod okuma yap |

**Hemen başla:**

```powershell
.\bootstrap-no-admin.ps1
```

Kolay gelsin! 🚀
