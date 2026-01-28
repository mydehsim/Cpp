# ═══════════════════════════════════════════════════════════════════════════════════════
# 🎓 C++17 PRODUCT-LEVEL ÖĞRENME REHBERİ
# ═══════════════════════════════════════════════════════════════════════════════════════
# Workspace: c:\Users\mydehsim\Documents\001_Projeler\003_deepCpp
# Hedef: "C++ ile proje yapan adam" olmak
# ═══════════════════════════════════════════════════════════════════════════════════════

## 📅 1 HAFTALIK YOĞUN PROGRAM

### Gün 1: Temeller & Result Pattern
────────────────────────────────────────────────────────────────────────────────

**Sabah (2 saat):**
- [ ] `taskstore/src/core/result.hpp` oku
- [ ] `// TEACH:` yorumlarını not al
- [ ] std::variant, std::optional belgelerini oku:
      https://en.cppreference.com/w/cpp/utility/variant
- [ ] `test_result.cpp` testlerini çalıştır, map/and_then'i anla

**Öğlen (2 saat):**
- [ ] Kendi `Result<T,E>` implementasyonunu sıfırdan yaz (bakmadan)
- [ ] `or_else` metodunu ekle
- [ ] 5 yeni test yaz

**Akşam (1 saat):**
- [ ] cpp-taskflow repo: `taskflow/core/error.hpp` oku - Başka projelerin hata yönetimi

────────────────────────────────────────────────────────────────────────────────

### Gün 2: Interface & Store Design
────────────────────────────────────────────────────────────────────────────────

**Sabah (2 saat):**
- [ ] `store.hpp` - IStore interface
- [ ] Virtual destructor neden zorunlu? Test et (leak detector ile)
- [ ] Factory pattern - `make_store()` 
- [ ] Pure virtual vs implementation

**Öğlen (2 saat):**
- [ ] `memory_store.cpp` satır satır
- [ ] std::shared_mutex vs std::mutex farkı
- [ ] `mutable` keyword ve const context

**Akşam (2 saat):**
- [ ] litecask repo klonla:
      ```powershell
      git clone https://github.com/nickolaev/litecask.git
      ```
- [ ] Single-header yapısını incele
- [ ] CRC, serialization kodlarına bak

────────────────────────────────────────────────────────────────────────────────

### Gün 3: File I/O & JSON Serialization
────────────────────────────────────────────────────────────────────────────────

**Sabah (2 saat):**
- [ ] `file_store.cpp` - nlohmann/json kullanımı
- [ ] ADL (Argument-Dependent Lookup) için to_json/from_json
- [ ] Atomic write pattern (temp file + rename)
- [ ] std::filesystem (C++17)

**Öğlen (2 saat):**
- [ ] Binary format denemesi: MessagePack veya CBOR
- [ ] `file_store.cpp`'yi binary formatı destekleyecek şekilde genişlet

**Akşam (1 saat):**
- [ ] Test yaz: Corrupt file handling, permission errors

────────────────────────────────────────────────────────────────────────────────

### Gün 4: Threading & Task Runner
────────────────────────────────────────────────────────────────────────────────

**Sabah (2 saat):**
- [ ] `task_runner.hpp/cpp` - Thread pool implementation
- [ ] condition_variable ve spurious wakeup
- [ ] std::packaged_task, std::future, std::promise

**Öğlen (3 saat):**
- [ ] cpp-taskflow repo klonla:
      ```powershell
      git clone https://github.com/taskflow/taskflow.git
      ```
- [ ] `taskflow/core/executor.hpp` oku (gelişmiş thread pool)
- [ ] Work-stealing scheduler nasıl çalışır?

**Akşam (2 saat):**
- [ ] TaskRunner'a priority queue ekle
- [ ] Cancellation token desteği

────────────────────────────────────────────────────────────────────────────────

### Gün 5: CLI & Testing
────────────────────────────────────────────────────────────────────────────────

**Sabah (2 saat):**
- [ ] `cli.cpp` - CLI11 kullanımı
- [ ] Subcommand pattern
- [ ] spdlog konfigürasyonu

**Öğlen (2 saat):**
- [ ] Test dosyalarını oku: Fixture, parameterized test, mock
- [ ] Code coverage raporu al:
      ```powershell
      # GCC ile coverage
      cmake --preset mingw-debug -DCMAKE_CXX_FLAGS="--coverage"
      cmake --build --preset mingw-debug
      ctest --preset mingw-debug
      gcov src/core/*.cpp
      ```

**Akşam (2 saat):**
- [ ] benchmark repo klonla:
      ```powershell
      git clone https://github.com/google/benchmark.git
      ```
- [ ] Benchmark best practices belgesi oku
- [ ] taskstore benchmark sonuçlarını analiz et

────────────────────────────────────────────────────────────────────────────────

### Gün 6: Actor Model & Message Passing
────────────────────────────────────────────────────────────────────────────────

**Sabah (3 saat):**
- [ ] sobjectizer repo klonla:
      ```powershell
      git clone https://github.com/Stiffstream/sobjectizer.git
      ```
- [ ] `sample/tutorial/hello_world/main.cpp` başla
- [ ] Agent, message, dispatcher kavramları

**Öğlen (2 saat):**
- [ ] taskstore'a simple actor sistemi ekle:
      - StoreActor: get/set mesajlarını işler
      - LogActor: operasyonları loglar
      
**Akşam (2 saat):**
- [ ] Actor model vs Thread pool karşılaştırması yaz
- [ ] Hangi durumda hangisi tercih edilmeli?

────────────────────────────────────────────────────────────────────────────────

### Gün 7: Networking & Polish
────────────────────────────────────────────────────────────────────────────────

**Sabah (2 saat):**
- [ ] fineftp-server repo klonla:
      ```powershell
      git clone https://github.com/eclipse-ecal/fineftp-server.git
      ```
- [ ] Asio kullanımını incele
- [ ] Async I/O pattern

**Öğlen (3 saat):**
- [ ] taskstore'a basit TCP server ekle:
      - Port 9999'da dinle
      - `GET key\n` → value döndür
      - `SET key value\n` → OK döndür

**Akşam (2 saat):**
- [ ] Tüm kodu clang-format ile formatla
- [ ] clang-tidy uyarılarını düzelt
- [ ] README'yi güncelle
- [ ] GitHub'a push et

═══════════════════════════════════════════════════════════════════════════════════════

## 📚 REPO OKUMA REHBERLERİ (SECTİON E)

### E.1: cpp-taskflow
────────────────────────────────────────────────────────────────────────────────

**Neden bu repo?**
- Header-only, kolay başlangıç
- Modern C++17, template metaprogramming örnekleri
- Graph-based task scheduling

**Okuma hedefleri:**
1. `taskflow/core/executor.hpp` → Thread pool implementasyonu
2. `taskflow/core/task.hpp` → Task abstraction
3. `taskflow/core/graph.hpp` → DAG (Directed Acyclic Graph) yapısı

**Pratik:**
- TaskRunner'ı cpp-taskflow ile değiştir
- Task dependency grafiği oluştur

**Clone:**
```powershell
git clone https://github.com/taskflow/taskflow.git
```

────────────────────────────────────────────────────────────────────────────────

### E.2: litecask
────────────────────────────────────────────────────────────────────────────────

**Neden bu repo?**
- Bitcask storage engine - disk-based KV store
- Single header, kolay anlaşılır
- CRC, log-structured storage

**Okuma hedefleri:**
1. `litecask.hpp` → Tüm implementasyon tek dosyada
2. Log-structured merge tree mantığı
3. Hint file ve index yapısı

**Pratik:**
- FileStore'u litecask benzeri WAL (Write-Ahead Log) ile değiştir
- Compaction algoritması ekle

**Clone:**
```powershell
git clone https://github.com/nickolaev/litecask.git
```

────────────────────────────────────────────────────────────────────────────────

### E.3: sobjectizer
────────────────────────────────────────────────────────────────────────────────

**Neden bu repo?**
- Actor model C++ implementasyonu
- Message passing, event-driven design
- Production-ready, kapsamlı örnekler

**Okuma hedefleri:**
1. `so_5/rt/agent.hpp` → Agent (Actor) base class
2. `so_5/rt/mbox.hpp` → Message box (mailbox) pattern
3. Sample kodlar → Real-world usage

**Pratik:**
- taskstore'u actor-based yeniden tasarla
- Her store operasyonu bir mesaj olsun

**Clone:**
```powershell
git clone https://github.com/Stiffstream/sobjectizer.git
```

────────────────────────────────────────────────────────────────────────────────

### E.4: benchmark
────────────────────────────────────────────────────────────────────────────────

**Neden bu repo?**
- Google'ın resmi microbenchmark framework'ü
- Performance testing best practices
- CI/CD entegrasyonu örnekleri

**Okuma hedefleri:**
1. `docs/user_guide.md` → Framework kullanımı
2. `src/benchmark.cc` → Core implementation
3. `test/` → Benchmark test örnekleri

**Pratik:**
- taskstore benchmark'larını genişlet
- Memory allocation benchmark ekle
- Throughput vs latency ölçümü

**Clone:**
```powershell
git clone https://github.com/google/benchmark.git
```

────────────────────────────────────────────────────────────────────────────────

### E.5: fineftp-server
────────────────────────────────────────────────────────────────────────────────

**Neden bu repo?**
- Asio (standalone) kullanımı
- Async I/O pattern
- Cross-platform networking

**Okuma hedefleri:**
1. `fineftp/src/ftp_session.cpp` → TCP session management
2. `fineftp/src/server_impl.cpp` → Acceptor pattern
3. Async callback chains

**Pratik:**
- taskstore'a HTTP REST API ekle
- `GET /keys/mykey` → value döndür
- `POST /keys/mykey` body: value → set

**Clone:**
```powershell
git clone https://github.com/eclipse-ecal/fineftp-server.git
```

═══════════════════════════════════════════════════════════════════════════════════════

## 📦 EKSİK REPOLAR & ARAÇLAR (SECTİON F)

### F.1: CLI11 (Zaten vcpkg'de)
CLI parsing library - taskstore'da kullanılıyor.
```powershell
# Kaynak kodunu incelemek için:
git clone https://github.com/CLIUtils/CLI11.git
```

### F.2: spdlog (Zaten vcpkg'de)  
Logging library - taskstore'da kullanılıyor.
```powershell
git clone https://github.com/gabime/spdlog.git
```

### F.3: nlohmann/json (Zaten vcpkg'de)
JSON library - taskstore'da kullanılıyor.
```powershell
git clone https://github.com/nlohmann/json.git
```

### F.4: Asio (Standalone)
Networking için gerekecek:
```powershell
git clone https://github.com/chriskohlhoff/asio.git
# vcpkg ile:
# vcpkg install asio:x64-mingw-dynamic
```

### F.5: Catch2 (Alternatif test framework)
GTest'e alternatif, header-only:
```powershell
git clone https://github.com/catchorg/Catch2.git
```

### F.6: fmt (Modern formatting)
C++20 std::format'ın backport'u:
```powershell
git clone https://github.com/fmtlib/fmt.git
# vcpkg ile:
# vcpkg install fmt:x64-mingw-dynamic
```

═══════════════════════════════════════════════════════════════════════════════════════

## 🎯 SONRAKI PROJELER (taskstore'dan sonra)

### Proje 2: Mini Redis Clone
- TCP server (Asio)
- RESP protokolü
- Pub/Sub desteği

### Proje 3: Log Aggregator
- Distributed logging
- Actor model (sobjectizer)
- Time-series storage

### Proje 4: Build System
- Make/Ninja clone
- Dependency graph (taskflow)
- File watching

═══════════════════════════════════════════════════════════════════════════════════════

## ⚡ HIZLI KOMUTLAR

```powershell
# PATH ayarla (her PowerShell oturumunda)
$env:Path = "$env:USERPROFILE\scoop\apps\gcc\current\bin;$env:USERPROFILE\scoop\apps\llvm\current\bin;$env:USERPROFILE\scoop\shims;$env:Path"
$env:VCPKG_ROOT = "$env:USERPROFILE\vcpkg"

# taskstore build
cd c:\Users\mydehsim\Documents\001_Projeler\003_deepCpp\taskstore
cmake --preset mingw-debug
cmake --build --preset mingw-debug

# Test
ctest --preset mingw-debug

# Tek dosya derle (hızlı test)
g++ -std=c++17 -o test.exe test.cpp -pthread

# clang-format
clang-format -i src/core/*.cpp src/core/*.hpp

# clang-tidy
clang-tidy -p build/mingw-debug src/core/store.cpp
```

═══════════════════════════════════════════════════════════════════════════════════════

## 📞 YARDIM KAYNAKLARI

- **cppreference.com** - C++ standard library reference
- **isocpp.org** - C++ FAQ, guidelines
- **godbolt.org** - Compiler explorer (ASM output)
- **quick-bench.com** - Online benchmarking
- **cppinsights.io** - Template expansion viewer

═══════════════════════════════════════════════════════════════════════════════════════

**ÖNEMLİ:** Mayo, LearningDirectX12, FigmaQML repolarını BUILD ETME!
Sadece kod okumak için kullan, compile etme - çok karmaşık bağımlılıkları var.

═══════════════════════════════════════════════════════════════════════════════════════
