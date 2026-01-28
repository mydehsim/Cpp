# 🗄️ LiteCask Öğrenim Kılavuzu

> **Bitcask tabanlı, C++17 single-header embeddable key-value store**
> 
> Yazar: dfeneyrou | Repo: [github.com/dfeneyrou/litecask](https://github.com/dfeneyrou/litecask)

---

## 📋 İçindekiler

1. [Proje Tanımı](#proje-tanımı)
2. [Build Matrix](#build-matrix)
3. [C++17 Standardının Zorunlu Kılınması](#c17-standardının-zorunlu-kılınması)
4. [Clang Tooling & Code Style](#clang-tooling--code-style)
5. [Mimari Harita & Okunacak İlk 10 Dosya](#mimari-harita--okunacak-ilk-10-dosya)
6. [Threading Modeli](#threading-modeli)
7. [DB/Storage Modeli](#dbstorage-modeli)
8. [Hands-On Görevler (5 Adet)](#hands-on-görevler-5-adet)
9. [First PR Fikirleri (2 Adet)](#first-pr-fikirleri-2-adet)
10. [Repo Scorecard](#repo-scorecard)

---

## Proje Tanımı

**LiteCask**, [Bitcask](https://riak.com/assets/bitcask-intro.pdf) prensiplerini temel alan, **tek header dosyası** ile çalışan, yüksek performanslı bir gömülü (embedded) key-value store kütüphanesidir.

### Temel Özellikler

| Özellik | Açıklama |
|---------|----------|
| **Single-Header** | `litecask.h` dosyasını kopyalamak yeterli, harici bağımlılık yok |
| **Log-Structured** | Crash-friendly mimari, sadece disk'e flush edilmemiş veri kaybolur |
| **Concurrent Hashtable** | memC3'ten ilham alan optimistic locking |
| **Built-in Cache** | Segmented LRU cache (memcached'den esinlenilmiş) |
| **TLSF Allocator** | Heap-based memory allocator dahili |
| **Lock-Free RW-Lock** | False sharing'i minimize eden custom shared mutex |
| **Indexation** | Key parçalarına göre indeksleme desteği |
| **TTL** | Entry yaşam süresi desteği |

### Performans Metrikleri

```
Monothread okuma:  ~7.2 Mop/s (1M entry, 8-byte key, cache %100)
Multithread okuma: Thread sayısıyla lineer ölçeklenme
Startup load:      7.5 milyon entry/saniye
RAM/entry:         61 bytes + key size + 2 bytes/index
```

---

## Build Matrix

### CI/CD Platform Desteği

| Platform | Compiler | Build Tipi | Sanitizer |
|----------|----------|------------|-----------|
| **Ubuntu (latest)** | GCC | Release | - |
| **Ubuntu (latest)** | Clang | Debug | ASAN |
| **Ubuntu (latest)** | Clang | Debug | TSAN |
| **Windows 2022** | MSVC 2022 x64 | Release | - |

### GitHub Actions Workflow Özeti

```yaml
# .github/workflows/build.yml
jobs:
  static-analysis:     # clang-format + clang-tidy
  tests-linux:         # cmake + make + sanity + benchmark
  sanitizers:          # ASAN + TSAN
  tests-windows:       # VS2022 + sanity + benchmark
```

### Build Komutları

**Linux (GCC/Clang):**
```bash
mkdir build && cd build
cmake ..
make -j $(nproc)
./bin/litecask_test sanity
```

**Windows (MSVC):**
```cmd
mkdir build && cd build
cmake -G "Visual Studio 17 2022" -A x64 -S .. -B "build64"
cmake --build build64 --config Release
build64\bin\Release\litecask_test.exe sanity
```

**Sanitizer ile Build:**
```bash
# Address Sanitizer
cmake -DCMAKE_BUILD_TYPE=Debug -DENABLE_ASAN=1 ..

# Thread Sanitizer
cmake -DCMAKE_BUILD_TYPE=Debug -DENABLE_TSAN=1 -DCMAKE_CXX_COMPILER=/usr/bin/clang++ ..
TSAN_OPTIONS="suppressions=../ci/tsan_suppression.supp" ./bin/litecask_test
```

---

## C++17 Standardının Zorunlu Kılınması

### 📍 Konum: `CMakeLists.txt:5-7`

```cmake
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
```

### Kullanılan C++17 Özellikleri

| Özellik | Kullanım Yeri | Açıklama |
|---------|---------------|----------|
| `std::filesystem` | litecask.h | Veritabanı dizin yönetimi |
| `std::optional` | API dönüş değerleri | Nullable değerler |
| `if constexpr` | Template metaprogramming | Derleme zamanı branching |
| `std::string_view` | Key parametreleri | Zero-copy string handling |
| Structured bindings | Tuple decomposition | Modern iterasyon |

### Örnek Kullanım (README.md'den)

```cpp
// example.cpp
// Build: c++ --std=c++17 example.cpp -o example (Linux)
// Build: cl.exe /std:c++17 /EHsc example.cpp (Windows)

#include "litecask.h"

int main() {
    litecask::Datastore store;
    store.open("/tmp/my_db");
    
    std::vector<uint8_t> value{1,2,3,4,5};
    store.put("my_key", value);
    
    std::vector<uint8_t> retrieved;
    store.get("my_key", retrieved);
    
    store.close();
}
```

---

## Clang Tooling & Code Style

### ✅ clang-format Konfigürasyonu

**Dosya:** `.clang-format` (213 satır, Google bazlı)

```yaml
# Kritik Ayarlar
Language:        Cpp
BasedOnStyle:    Google  # (yorum satırı)
ColumnLimit:     140
IndentWidth:     4

# Hizalama (Consecutive = sürekli)
AlignConsecutiveAssignments: Consecutive
AlignConsecutiveDeclarations: Consecutive
AlignConsecutiveMacros: Consecutive

# Brace Style
BreakBeforeBraces: Linux
AfterFunction: true  # Function sonrası yeni satırda brace

# Kısa ifadeler tek satırda
AllowShortFunctionsOnASingleLine: All
AllowShortLambdasOnASingleLine: All
AllowShortIfStatementsOnASingleLine: WithoutElse
```

### ✅ clang-tidy Konfigürasyonu

**Dosya:** `.clang-tidy`

```yaml
Checks: '
-*,
performance-*,           # Tüm performans kontrolleri
clang-analyzer-*,        # Static analyzer kontrolleri

# Açık Modernize Kuralları
modernize-use-bool-literals,
modernize-redundant-void-arg,
hicpp-use-nullptr,
cppcoreguidelines-init-variables,

# Readability
readability-make-member-function-const,
readability-redundant-string-cstr,
'

WarningsAsErrors: '*'   # Tüm uyarılar hata olarak!
```

### CI Entegrasyonu

```bash
# Format kontrolü (CI'da)
./ci/format.py nofix

# Static analysis
./ci/tidy.py
```

---

## Mimari Harita & Okunacak İlk 10 Dosya

### Dizin Yapısı

```
litecask/
├── lib/
│   ├── litecask.h          # 🔥 TEK HEADER - Tüm implementasyon
│   └── ut/                  # Unit testler
│       ├── test_basic.cpp
│       ├── test_threading.cpp
│       ├── test_benchmark.cpp
│       ├── test_cache.cpp
│       └── test_keydir.cpp
├── apps/
│   └── tool/
│       └── main.cpp         # CLI tool
├── external/
│   └── doctest.h            # Test framework
├── doc/
│   └── images/              # Benchmark grafikleri
├── ci/
│   ├── format.py
│   ├── tidy.py
│   ├── benchmark.py
│   └── tsan_suppression.supp
└── CMakeLists.txt
```

### 📚 Okunacak İlk 10 Dosya (Öncelik Sırasıyla)

| # | Dosya | Satır | Neden Oku? |
|---|-------|-------|------------|
| 1 | `lib/litecask.h:1-200` | 200 | API ve statistics struct'ları |
| 2 | `lib/litecask.h:200-400` | 200 | TLSF allocator temelleri |
| 3 | `lib/litecask.h:756-1000` | 244 | Cache ve ValueMutex sistemi |
| 4 | `lib/litecask.h:967-1160` | 193 | **Custom RWLock** implementasyonu |
| 5 | `lib/litecask.h:2200-2750` | 550 | Concurrent hashtable (KeyDir) |
| 6 | `lib/litecask.h:3000-3200` | 200 | Datastore::open() flow |
| 7 | `lib/litecask.h:4270-4430` | 160 | upkeepThread ve mergeThread |
| 8 | `lib/ut/test_threading.cpp` | ~130 | Multithread test desenleri |
| 9 | `lib/ut/test_benchmark.cpp` | ~350 | Benchmark metodolojisi |
| 10 | `README.md:1-300` | 300 | API referansı ve kullanım örnekleri |

### Mimari Katmanlar

```
┌─────────────────────────────────────────────────────────────┐
│                      User API Layer                         │
│  Datastore::open() / put() / get() / remove() / query()    │
├─────────────────────────────────────────────────────────────┤
│                    Concurrency Layer                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │ Custom RWLock│  │   KeyDir     │  │ ValueMutex   │      │
│  │ (per-thread  │  │ (Optimistic  │  │ (Bucketized  │      │
│  │  cache line) │  │  Locking)    │  │  1024-way)   │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
├─────────────────────────────────────────────────────────────┤
│                     Memory Layer                            │
│  ┌──────────────┐  ┌──────────────┐                        │
│  │ TLSF Alloc.  │  │ Segmented   │                        │
│  │ (Heap-based) │  │ LRU Cache   │                        │
│  └──────────────┘  └──────────────┘                        │
├─────────────────────────────────────────────────────────────┤
│                    Persistence Layer                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │ Data Files   │  │ Hint Files  │  │ Write Buffer │      │
│  │ (.data)      │  │ (.hint)     │  │ (deferred)   │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
├─────────────────────────────────────────────────────────────┤
│                  Background Threads                         │
│  ┌──────────────┐  ┌──────────────┐                        │
│  │ Merge Thread │  │ Upkeep      │                        │
│  │ (compaction) │  │ Thread      │                        │
│  └──────────────┘  └──────────────┘                        │
└─────────────────────────────────────────────────────────────┘
```

---

## Threading Modeli

### Thread Türleri

| Thread | Sorumluluk | Senkronizasyon |
|--------|-----------|----------------|
| **User Threads** | put/get/remove/query | RWLock + ValueMutex |
| **Merge Thread** | Data file compaction | std::condition_variable |
| **Upkeep Thread** | KeyDir resize, cache | std::condition_variable |

### Senkronizasyon Primitifleri

#### 1. Custom RWLock (`lib/litecask.h:989-1160`)

```cpp
// False sharing'i önleyen custom shared mutex
class RWLock {
    static constexpr uint64_t MaxThreads = 32;
    
    struct State {
        alignas(CpuCacheLine) std::atomic<int> state{Uninit};  // Her thread için ayrı cache line
    };
    
    thread_local static std::vector<LockContext> perLockContext;  // Thread-local lookup
    thread_local static std::vector<uint32_t>    perLockId;
    
    std::atomic<bool> excLockReq;
    StateArraySptr    stateArraySptr;  // Shared with thread-local contexts
};
```

**Özellik:** Standard `std::shared_mutex`'tan 3-5x daha hızlı read scaling!

#### 2. Bucketized Value Mutex

```cpp
constexpr uint32_t ValueMutexQty = 1024;  // 1024 ayrı mutex
std::array<std::mutex, ValueMutexQty> _valueMutexes;

// Hash-based bucket selection
inline uint32_t getValueLockIndex(ValueLoc loc) {
    return x & (ValueMutexQty - 1);  // XOR-shift output
}
```

#### 3. Optimistic Locking (KeyDir)

```cpp
// Concurrent hashtable için version counters
std::array<std::atomic<uint32_t>, OptCounterQty> _optimisticsCounters = {0};

// Read işlemi: lock-free, version check ile
LITECASK_ATTRIBUTE_NO_SANITIZE_THREAD
Status get(...) {
    uint32_t versionBefore = counter.load();
    // ... read operation ...
    if (counter.load() != versionBefore) {
        // Retry - concurrent modification detected
    }
}
```

### Background Thread Control

```cpp
// litecask.h:4897-4914
std::thread             _mergeThread;
std::mutex              _mergeMutex;
std::condition_variable _mergeCv;
std::atomic<bool>       _mergeWork = false;
std::atomic<bool>       _mergeExit = false;

std::thread             _upkeepThread;
std::mutex              _upkeepMutex;
std::condition_variable _upkeepCv;
std::atomic<bool>       _upkeepWork = false;
std::atomic<bool>       _upkeepExit = false;
```

### Thread-Safe Pattern: RAII Lock Guard

```cpp
void log(LogLevel level, const char* format, ...) {
    // Thread-safe forwarding to the handler
    std::lock_guard<std::mutex> lk(_logMx);
    // ... logging ...
}
```

---

## DB/Storage Modeli

### Bitcask Mimarisi

```
┌─────────────────────────────────────────────────────────────┐
│                        DISK                                  │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  Active Data File (write-only, append-only)          │   │
│  │  ┌────────┬────────┬────────┬────────┬────────┐     │   │
│  │  │Entry 1 │Entry 2 │Entry 3 │  ...   │Entry N │     │   │
│  │  └────────┴────────┴────────┴────────┴────────┘     │   │
│  └──────────────────────────────────────────────────────┘   │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  Older Data Files (read-only, mergeable)             │   │
│  │  00000001.data, 00000002.data, ...                   │   │
│  └──────────────────────────────────────────────────────┘   │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  Hint Files (for fast startup)                       │   │
│  │  00000001.hint, 00000002.hint, ...                   │   │
│  └──────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                       MEMORY                                 │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  KeyDir (in-memory hash index)                       │   │
│  │  key_hash → {file_id, offset, size, timestamp}       │   │
│  └──────────────────────────────────────────────────────┘   │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  Value Cache (Segmented LRU)                         │   │
│  │  Hot values → Warm values → Cold values (evict)      │   │
│  └──────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

### Entry Format

| Field | Size | Açıklama |
|-------|------|----------|
| CRC32 | 4 bytes | Data integrity check |
| Timestamp | 4 bytes | Yazma zamanı |
| Key Size | 2 bytes | Key uzunluğu |
| Value Size | 4 bytes | Value uzunluğu |
| TTL | 4 bytes | Yaşam süresi (saniye) |
| Key | variable | Key verisi |
| Value | variable | Value verisi |
| Indexes | variable | Opsiyonel index metadata |

### Disk Overhead

```
Disk size / entry = 16 bytes + key_size + 2 bytes/index + value_size
```

### Write Buffer (Deferred Write)

```cpp
// Deferred write = batch disk I/O
Config& setWriteBufferSize(uint32_t bytes);     // Default: 100KB
Config& setWriteBufferFlushPeriodMs(uint32_t);  // Auto-flush timeout

// Sonuçlar:
// Deferred sync: 4.170 Mop/s
// Forced  sync:  1.139 Mop/s  (3.6x yavaş!)
```

### Merge (Compaction)

```cpp
// Dead entry'leri temizle, disk alanını geri kazan
// Otomatik arka planda çalışır
Status triggerMerge();  // Manuel tetikleme
```

### Indexation API

```cpp
// Key parçalarını index olarak kullan
store.put("UJohn Doe/CUS/TTax document/0001", value, 
          { {0,9}, {10,3}, {14,13} });  // offset, length çiftleri

// Query ile index'leri ara
std::vector<std::vector<uint8_t>> matchingKeys;
store.query("UJohn Doe", matchingKeys);                          // Tek index
store.query({std::string("UJohn Doe"), std::string("CUS")}, matchingKeys);  // AND query
```

---

## Hands-On Görevler (5 Adet)

### 🎯 Görev 1: Temel Put/Get Döngüsü

**Amaç:** API'yi anla, temel operasyonları öğren.

```cpp
// task1_basic.cpp
#include "litecask.h"
#include <iostream>

int main() {
    litecask::Datastore store;
    
    // 1. Veritabanını aç
    auto status = store.open("./my_first_db");
    if (status != litecask::Status::Ok) {
        std::cerr << "Open failed!" << std::endl;
        return 1;
    }
    
    // 2. 100 entry yaz
    for (int i = 0; i < 100; ++i) {
        std::string key = "key_" + std::to_string(i);
        std::vector<uint8_t> value(100, static_cast<uint8_t>(i));
        store.put(key, value);
    }
    
    // 3. Rastgele okuma yap
    std::vector<uint8_t> retrieved;
    store.get("key_50", retrieved);
    
    // 4. Statistics'i yazdır
    auto& counters = store.getCounters();
    std::cout << "Put calls: " << counters.putCallQty.load() << std::endl;
    std::cout << "Get calls: " << counters.getCallQty.load() << std::endl;
    std::cout << "Cache hits: " << counters.getCacheHitQty.load() << std::endl;
    
    store.close();
}
```

**Beklenen Çıktı:** 100 put, rastgele get, statistics çıktısı.

---

### 🎯 Görev 2: Multi-Thread Okuma Performansı

**Amaç:** Concurrent read scaling'i gözlemle.

```cpp
// task2_multithread_read.cpp
#include "litecask.h"
#include <thread>
#include <vector>
#include <chrono>
#include <iostream>

void readerThread(litecask::Datastore* store, int threadId, int readCount) {
    std::vector<uint8_t> value;
    for (int i = 0; i < readCount; ++i) {
        std::string key = "key_" + std::to_string(i % 1000);
        store->get(key, value);
    }
}

int main() {
    litecask::Datastore store(64 * 1024 * 1024);  // 64MB cache
    store.open("./multithread_db");
    
    // 1000 entry hazırla
    for (int i = 0; i < 1000; ++i) {
        store.put("key_" + std::to_string(i), std::vector<uint8_t>(256, i));
    }
    store.sync();
    
    // Thread sayısını artırarak test et
    for (int threadCount : {1, 2, 4, 8, 16}) {
        auto start = std::chrono::high_resolution_clock::now();
        
        std::vector<std::thread> threads;
        for (int t = 0; t < threadCount; ++t) {
            threads.emplace_back(readerThread, &store, t, 100000);
        }
        for (auto& t : threads) t.join();
        
        auto end = std::chrono::high_resolution_clock::now();
        auto ms = std::chrono::duration_cast<std::chrono::milliseconds>(end - start).count();
        
        std::cout << "Threads: " << threadCount 
                  << " Time: " << ms << "ms"
                  << " Throughput: " << (100000.0 * threadCount / ms * 1000) << " ops/s"
                  << std::endl;
    }
    
    store.close();
}
```

**Beklenen Sonuç:** Thread sayısı arttıkça throughput lineer artmalı!

---

### 🎯 Görev 3: Index ile Query

**Amaç:** Key-based indexing özelliğini kullan.

```cpp
// task3_indexing.cpp
#include "litecask.h"
#include <iostream>

int main() {
    litecask::Datastore store;
    store.open("./indexed_db");
    
    // Kullanıcı verileri: "U<user>/C<country>/T<type>/<id>"
    struct Document {
        std::string user;
        std::string country;
        std::string type;
        std::string id;
    };
    
    std::vector<Document> docs = {
        {"John", "US", "Invoice", "001"},
        {"John", "US", "Receipt", "002"},
        {"Jane", "UK", "Invoice", "003"},
        {"John", "UK", "Invoice", "004"},
    };
    
    // Index'lerle kaydet
    for (const auto& doc : docs) {
        std::string key = "U" + doc.user + "/C" + doc.country + "/T" + doc.type + "/" + doc.id;
        std::vector<uint8_t> value(100, 0);  // Dummy data
        
        // Index tanımları: {offset, length}
        store.put(key, value, {
            {0, 1 + (uint16_t)doc.user.size()},      // UJohn
            {(uint16_t)(2 + doc.user.size()), 1 + (uint16_t)doc.country.size()},  // CUS
            // ... type index de eklenebilir
        });
    }
    
    // Query: "UJohn" kullanıcısının tüm dokümanları
    std::vector<std::vector<uint8_t>> results;
    store.query("UJohn", results);
    std::cout << "John's documents: " << results.size() << std::endl;
    
    store.close();
}
```

---

### 🎯 Görev 4: Custom RWLock Benchmark

**Amaç:** Standard vs Custom shared_mutex karşılaştırması.

```cpp
// task4_rwlock_benchmark.cpp
// litecask.h'da LITECASK_STANDARD_SHARED_MUTEX define'ını açıp/kapatarak test et

#include <shared_mutex>
#include <atomic>
#include <thread>
#include <chrono>
#include <iostream>

// Test: 16 reader thread, 1 writer thread
// Süre: 1 saniye
// Ölçüm: Toplam read operasyonu

int main() {
    std::shared_mutex standardMutex;
    std::atomic<uint64_t> value{0};
    std::atomic<bool> running{true};
    std::atomic<uint64_t> readCount{0};
    
    // Writer thread
    std::thread writer([&]() {
        while (running) {
            std::unique_lock lock(standardMutex);
            value++;
            std::this_thread::sleep_for(std::chrono::microseconds(10));
        }
    });
    
    // Reader threads
    std::vector<std::thread> readers;
    for (int i = 0; i < 16; ++i) {
        readers.emplace_back([&]() {
            while (running) {
                std::shared_lock lock(standardMutex);
                volatile auto v = value.load();
                (void)v;
                readCount++;
            }
        });
    }
    
    std::this_thread::sleep_for(std::chrono::seconds(1));
    running = false;
    
    writer.join();
    for (auto& r : readers) r.join();
    
    std::cout << "Standard mutex reads: " << readCount << std::endl;
    
    // Sonra litecask'in RWLock'u ile karşılaştır
}
```

---

### 🎯 Görev 5: TTL ile Auto-Expire

**Amaç:** Entry yaşam süresi özelliğini kullan.

```cpp
// task5_ttl.cpp
#include "litecask.h"
#include <thread>
#include <chrono>
#include <iostream>

int main() {
    litecask::Datastore store;
    store.open("./ttl_db");
    
    // 3 saniye TTL ile kaydet
    store.put("temp_key", std::vector<uint8_t>{1,2,3}, {}, 3);
    
    // Hemen oku - bulunmalı
    std::vector<uint8_t> value;
    auto status = store.get("temp_key", value);
    std::cout << "After 0s: " << (status == litecask::Status::Ok ? "Found" : "NotFound") << std::endl;
    
    // 2 saniye bekle
    std::this_thread::sleep_for(std::chrono::seconds(2));
    status = store.get("temp_key", value);
    std::cout << "After 2s: " << (status == litecask::Status::Ok ? "Found" : "NotFound") << std::endl;
    
    // 2 saniye daha bekle (toplam 4s > TTL)
    std::this_thread::sleep_for(std::chrono::seconds(2));
    status = store.get("temp_key", value);
    std::cout << "After 4s: " << (status == litecask::Status::Ok ? "Found" : "NotFound") << std::endl;
    
    store.close();
}
```

---

## First PR Fikirleri (2 Adet)

### 💡 PR Fikri 1: Compression Desteği

**Zorluk:** ⭐⭐⭐ (Orta-İleri)

**Açıklama:** Value'lar için opsiyonel LZ4/Snappy compression ekle.

**Yapılacaklar:**
1. `Config::setCompressionEnabled(bool)` ekle
2. `put()` içinde compress, `get()` içinde decompress
3. Entry header'a 1-bit compression flag ekle
4. Benchmark: compression ratio vs throughput trade-off

**Öğrenilecekler:**
- Single-header projeye external dependency ekleme
- Backward compatibility (eski data file'lar)

---

### 💡 PR Fikri 2: Prometheus Metrics Exporter

**Zorluk:** ⭐⭐ (Orta)

**Açıklama:** `Datastore::getCounters()` verilerini Prometheus formatında expose et.

**Yapılacaklar:**
1. `/metrics` endpoint için HTTP server (opsiyonel, cpp-httplib)
2. Prometheus text format generator
3. Counter → Gauge/Counter type mapping

**Örnek Output:**
```
# HELP litecask_put_total Total put operations
# TYPE litecask_put_total counter
litecask_put_total 12345

# HELP litecask_cache_hit_ratio Cache hit ratio
# TYPE litecask_cache_hit_ratio gauge
litecask_cache_hit_ratio 0.95
```

---

## Repo Scorecard

| Kriter | Puan | Detay |
|--------|------|-------|
| **C++17 Uyumu** | ⭐⭐⭐⭐⭐ | `CMAKE_CXX_STANDARD_REQUIRED ON`, filesystem, optional |
| **Threading Kalitesi** | ⭐⭐⭐⭐⭐ | Custom RWLock, optimistic locking, TSAN temiz |
| **Build Sistemi** | ⭐⭐⭐⭐ | CMake + ccache, ASAN/TSAN/UBSAN desteği |
| **Dokümantasyon** | ⭐⭐⭐⭐⭐ | Kapsamlı README, API referansı, benchmark grafikleri |
| **Test Kapsamı** | ⭐⭐⭐⭐ | sanity + threading + benchmark + cache testleri |
| **Clang Tooling** | ⭐⭐⭐⭐⭐ | .clang-format + .clang-tidy + CI entegrasyonu |
| **Mimari Temizlik** | ⭐⭐⭐⭐⭐ | Single-header, layered architecture, SOLID |
| **PR Dostu** | ⭐⭐⭐⭐ | Aktif bakım, net katkı kılavuzu |

### Genel Puan: 37/40 ⭐

### Öğrenim İçin Uygunluk

| Beceri | Uygunluk |
|--------|----------|
| Modern C++ (17+) | ✅ Mükemmel |
| Concurrent Programming | ✅ Mükemmel (custom RWLock!) |
| Systems Programming | ✅ Mükemmel (TLSF, mmap) |
| Database Internals | ✅ Mükemmel (Bitcask, LSM) |
| Performance Engineering | ✅ Mükemmel (benchmark suite) |
| Clean Code | ✅ Mükemmel (clang-tidy WarningsAsErrors) |

---

## Hızlı Başlangıç Checklist

- [ ] Repo'yu klonla: `git clone https://github.com/dfeneyrou/litecask.git`
- [ ] Linux'ta build et: `mkdir build && cd build && cmake .. && make -j`
- [ ] Testleri çalıştır: `./bin/litecask_test sanity`
- [ ] Benchmark'ı çalıştır: `./bin/litecask_test benchmark -l`
- [ ] `lib/litecask.h` dosyasını oku (ilk 500 satır)
- [ ] Custom RWLock'u anla (satır 967-1160)
- [ ] Thread test'i incele: `lib/ut/test_threading.cpp`
- [ ] Kendi basit uygulamanı yaz (Görev 1)

---

**Sonraki Adım:** [ClickHouse-CPP Öğrenim Kılavuzu](./CLICKHOUSE_CPP_OGRENIM_KILAVUZU.md) ile database client tarafını öğren!
