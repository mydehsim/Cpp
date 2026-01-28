# 📊 Google Benchmark Öğrenim Kılavuzu

> **Kod Performansını Ölçmek İçin En Kapsamlı C++ Mikro-Benchmark Kütüphanesi**
> 
> Repo: [github.com/google/benchmark](https://github.com/google/benchmark)

---

## 📋 İçindekiler

1. [Proje Tanımı](#proje-tanımı)
2. [Build Matrix](#build-matrix)
3. [C++17 Standardının Zorunlu Kılınması](#c17-standardının-zorunlu-kılınması)
4. [Clang Tooling & Code Style](#clang-tooling--code-style)
5. [Mimari Harita & Okunacak İlk 10 Dosya](#mimari-harita--okunacak-ilk-10-dosya)
6. [Threading Modeli](#threading-modeli)
7. [Benchmark API Modeli](#benchmark-api-modeli)
8. [Hands-On Görevler (5 Adet)](#hands-on-görevler-5-adet)
9. [First PR Fikirleri (2 Adet)](#first-pr-fikirleri-2-adet)
10. [Repo Scorecard](#repo-scorecard)

---

## Proje Tanımı

**Google Benchmark**, C++ kodunun performansını ölçmek için geliştirilmiş, Google tarafından desteklenen açık kaynak bir mikro-benchmark kütüphanesidir. Google Test'e benzer bir API yapısıyla, kod parçalarının (snippet) yürütme süresini nanosaniye hassasiyetinde ölçer.

### Temel Özellikler

| Özellik | Açıklama |
|---------|----------|
| **Mikro-benchmark** | Nanosaniye hassasiyetinde fonksiyon ölçümü |
| **Multi-threaded** | Çoklu thread ile ölçekleme testi |
| **Parametrik** | Farklı input boyutlarıyla benchmark |
| **Fixtures** | SetUp/TearDown desteği |
| **Statistics** | Mean, median, stddev raporlama |
| **Custom Counters** | Kullanıcı tanımlı metrikler |
| **JSON/CSV Export** | Sonuç çıktı formatları |
| **Comparison Tools** | Benchmark karşılaştırma araçları |

### Örnek Kullanım

```cpp
#include <benchmark/benchmark.h>

static void BM_StringCreation(benchmark::State& state) {
    for (auto _ : state) {
        std::string empty_string;
    }
}
BENCHMARK(BM_StringCreation);

static void BM_StringCopy(benchmark::State& state) {
    std::string x = "hello";
    for (auto _ : state) {
        std::string copy(x);
    }
}
BENCHMARK(BM_StringCopy);

BENCHMARK_MAIN();
```

---

## Build Matrix

### CI/CD Workflow'ları (12 Adet!)

| Workflow | Platform | Açıklama |
|----------|----------|----------|
| `build-and-test.yml` | Linux/macOS/Windows | Ana build & test |
| `build-and-test-min-cmake.yml` | Multi | Minimum CMake version |
| `build-and-test-perfcounters.yml` | Linux | libpfm perf counters |
| `bazel.yml` | Linux | Bazel build system |
| `clang-format-lint.yml` | Linux | Format kontrolü |
| `clang-tidy-lint.yml` | Linux | Static analysis |
| `sanitizer.yml` | Linux | ASAN/TSAN/UBSAN/MSAN |
| `test_bindings.yml` | Linux | Python bindings |
| `wheels.yml` | Multi | Python wheel build |
| `doxygen.yml` | Linux | Dokümantasyon |
| `ossf.yml` | - | OpenSSF Scorecard |
| `pre-commit.yml` | Linux | Pre-commit hooks |

### Build Komutları

**Basit Build:**
```bash
git clone https://github.com/google/benchmark.git
cd benchmark
cmake -E make_directory "build"
cmake -E chdir "build" cmake -DBENCHMARK_DOWNLOAD_DEPENDENCIES=on \
                              -DCMAKE_BUILD_TYPE=Release ../
cmake --build "build" --config Release
```

**Release Build:**
```bash
cmake -DCMAKE_BUILD_TYPE=Release -S . -B build
cmake --build build --config Release
ctest --test-dir build --build-config Release
```

### Build Seçenekleri

| Option | Varsayılan | Açıklama |
|--------|-----------|----------|
| `BENCHMARK_ENABLE_TESTING` | ON | Test derle |
| `BENCHMARK_ENABLE_EXCEPTIONS` | ON | Exception desteği |
| `BENCHMARK_ENABLE_LTO` | OFF | Link-time optimization |
| `BENCHMARK_ENABLE_WERROR` | ON | Uyarıları hata olarak trata et |
| `BENCHMARK_USE_LIBCXX` | OFF | libc++ kullan |
| `BENCHMARK_DOWNLOAD_DEPENDENCIES` | OFF | GTest otomatik indir |
| `BENCHMARK_ENABLE_GTEST_TESTS` | ON | GTest-bağımlı testler |
| `BENCHMARK_ENABLE_LIBPFM` | OFF | Hardware perf counters |
| `BENCHMARK_ENABLE_DOXYGEN` | OFF | Doxygen dokümantasyonu |
| `BENCHMARK_BUILD_32_BITS` | OFF | 32-bit build (Unix only) |

### Sanitizer Build

```bash
cmake -DCMAKE_CXX_FLAGS="-g -O2 -fno-omit-frame-pointer \
    -fsanitize=address -fsanitize=undefined \
    -fno-sanitize-recover=all" \
    -S . -B build
```

---

## C++17 Standardının Zorunlu Kılınması

### 📍 Konum: `CMakeLists.txt:143-146`

```cmake
set(BENCHMARK_CXX_STANDARD 17)

set(CMAKE_CXX_STANDARD ${BENCHMARK_CXX_STANDARD})
set(CMAKE_CXX_STANDARD_REQUIRED YES)
set(CMAKE_CXX_EXTENSIONS OFF)
```

### README'den Önemli Not

```
The library can be used with C++11. However, it requires C++17 to build,
including compiler and standard library support.
```

> **Dikkat:** Kütüphane C++11 ile **kullanılabilir** ancak **build etmek** için C++17 gerekir!

### Kullanılan C++17 Özellikleri

| Özellik | Kullanım Yeri | Açıklama |
|---------|---------------|----------|
| `std::string_view` | String handling | Zero-copy string |
| `if constexpr` | Template metaprogramming | Compile-time branching |
| `[[nodiscard]]` | API safety | Return value kontrolü |
| `[[maybe_unused]]` | Compiler warnings | Kullanılmayan param |
| `std::optional` | Nullable values | Opsiyonel değerler |
| Structured bindings | `auto [a, b] = ...` | Destructuring |
| `inline` variables | Header-only | ODR uyumu |

---

## Clang Tooling & Code Style

### ✅ .clang-format Konfigürasyonu

```yaml
Language: Cpp
BasedOnStyle: Google
PointerAlignment: Left
```

Minimal ve Google standardına uygun!

### ✅ .clang-tidy Konfigürasyonu (Kapsamlı!)

```yaml
Checks: >
  abseil-*,
  bugprone-*,
  clang-analyzer-*,
  cppcoreguidelines-*,
  google-*,
  misc-*,
  performance-*,
  readability-*,
  -clang-analyzer-deadcode*,
  -clang-analyzer-optin*,
  -readability-identifier-length
```

**Aktif Check Grupları:**
- `abseil-*` → Abseil best practices
- `bugprone-*` → Yaygın hatalar
- `clang-analyzer-*` → Statik analiz
- `cppcoreguidelines-*` → C++ Core Guidelines
- `google-*` → Google code style
- `misc-*` → Çeşitli kontroller
- `performance-*` → Performans optimizasyonları
- `readability-*` → Okunabilirlik

### CI Entegrasyonu

```yaml
# .github/workflows/clang-tidy-lint.yml
- name: install clang-tidy
  run: sudo apt update && sudo apt -y install clang-tidy
- name: run clang-tidy
  run: run-clang-tidy -config-file=$GITHUB_WORKSPACE/.clang-tidy
```

---

## Mimari Harita & Okunacak İlk 10 Dosya

### Dizin Yapısı

```
benchmark/
├── include/
│   └── benchmark/
│       └── benchmark.h      # 🔥 Ana public header (~1800 satır)
├── src/
│   ├── benchmark.cc         # Core implementasyon
│   ├── benchmark_runner.cc  # Runner logic
│   ├── benchmark_runner.h   # Runner interface
│   ├── benchmark_register.cc# Benchmark kayıt
│   ├── thread_manager.h     # Thread yönetimi
│   ├── thread_timer.h       # Thread timing
│   ├── mutex.h              # Thread-safe mutex wrapper
│   ├── counter.cc           # Counter handling
│   ├── statistics.cc        # İstatistik hesaplama
│   ├── complexity.cc        # Big-O hesaplama
│   ├── sysinfo.cc           # CPU/OS bilgisi
│   ├── timers.cc            # Zamanlama primitifleri
│   ├── json_reporter.cc     # JSON çıktı
│   └── ...
├── test/                    # Unit testler
├── tools/
│   └── gbench/              # Python karşılaştırma araçları
├── bindings/
│   └── python/              # Python bindings
├── docs/
│   ├── user_guide.md        # Kapsamlı kullanıcı kılavuzu
│   ├── tools.md             # Araçlar dokümantasyonu
│   └── ...
├── cmake/                   # CMake modülleri
└── bazel/                   # Bazel build
```

### 📚 Okunacak İlk 10 Dosya (Öncelik Sırasıyla)

| # | Dosya | Satır | Neden Oku? |
|---|-------|-------|------------|
| 1 | `include/benchmark/benchmark.h` | 1800 | Tüm public API, BENCHMARK macro'ları |
| 2 | `docs/user_guide.md` | ~1000 | Kapsamlı kullanım örnekleri |
| 3 | `src/benchmark.cc:1-200` | 200 | Core State implementasyonu |
| 4 | `src/benchmark_runner.cc` | ~480 | Thread çalıştırma mantığı |
| 5 | `src/mutex.h` | 155 | Thread-safety annotations |
| 6 | `src/thread_manager.h` | 45 | Thread koordinasyonu |
| 7 | `src/thread_timer.h` | 86 | Per-thread timing |
| 8 | `src/statistics.cc` | ~200 | Mean/median/stddev |
| 9 | `src/counter.cc` | 50 | Custom counter işleme |
| 10 | `docs/tools.md` | ~250 | Karşılaştırma araçları |

### Mimari Katmanlar

```
┌─────────────────────────────────────────────────────────────┐
│                     User API Layer                          │
│  BENCHMARK() macro → State → for (auto _ : state) loop     │
├─────────────────────────────────────────────────────────────┤
│                   Registration Layer                        │
│  BenchmarkFamilies → BenchmarkInstance → Filter/Select     │
├─────────────────────────────────────────────────────────────┤
│                    Execution Layer                          │
│  BenchmarkRunner → ThreadRunner → RunInThread              │
├─────────────────────────────────────────────────────────────┤
│                  Thread Management                          │
│  ┌──────────────┐ ┌──────────────┐ ┌────────────────┐      │
│  │ThreadManager │ │  ThreadTimer │ │    Barrier     │      │
│  │  (coord.)    │ │  (per-thread)│ │ (sync point)   │      │
│  └──────────────┘ └──────────────┘ └────────────────┘      │
├─────────────────────────────────────────────────────────────┤
│                    Timing Layer                             │
│  ┌──────────────┐ ┌──────────────┐ ┌────────────────┐      │
│  │  WallTime    │ │  CPUTime     │ │  ThreadCPU     │      │
│  │ (real time)  │ │ (process)    │ │ (per-thread)   │      │
│  └──────────────┘ └──────────────┘ └────────────────┘      │
├─────────────────────────────────────────────────────────────┤
│                   Statistics Layer                          │
│  Mean → Median → StdDev → CV → BigO complexity             │
├─────────────────────────────────────────────────────────────┤
│                   Reporting Layer                           │
│  ConsoleReporter → JSONReporter → CSVReporter              │
└─────────────────────────────────────────────────────────────┘
```

---

## Threading Modeli

### Multithreaded Benchmarks

Google Benchmark, aynı benchmark fonksiyonunu birden fazla thread'de eşzamanlı çalıştırabilir:

```cpp
static void BM_MultiThreaded(benchmark::State& state) {
    if (state.thread_index() == 0) {
        // Setup (sadece thread 0)
    }
    
    for (auto _ : state) {
        // Benchmark kodu (tüm thread'ler)
    }
    
    if (state.thread_index() == 0) {
        // Teardown (sadece thread 0)
    }
}

// Sabit thread sayısı
BENCHMARK(BM_MultiThreaded)->Threads(4);

// Thread aralığı (1, 2, 4, 8)
BENCHMARK(BM_MultiThreaded)->ThreadRange(1, 8);

// Yoğun aralık (1, 4, 7, 8)
BENCHMARK(BM_MultiThreaded)->DenseThreadRange(1, 8, 3);

// CPU sayısı kadar thread
BENCHMARK(BM_MultiThreaded)->ThreadPerCpu();
```

### Thread Garantileri

```cpp
// user_guide.md'den:
// In a multithreaded test, it is guaranteed that:
// 1. None of the threads will start until all have reached the start
// 2. All will have finished before any thread exits the loop body
```

### ThreadTimer ve ThreadManager

```cpp
// src/thread_timer.h
class ThreadTimer {
public:
    static ThreadTimer Create();
    static ThreadTimer CreateProcessCpuTime();
    
    void StartTimer();
    void StopTimer();
    double cpu_time_used() const;
    double real_time_used() const;
};

// src/thread_manager.h
class ThreadManager {
public:
    explicit ThreadManager(int num_threads);
    
    Mutex& GetBenchmarkMutex();
    bool StartStopBarrier();
    void NotifyThreadComplete();
    
    Result results;
};
```

### Custom Thread Runner (OpenMP örneği)

```cpp
class OpenMPThreadRunner : public benchmark::ThreadRunnerBase {
public:
    OpenMPThreadRunner(int num_threads) : num_threads_(num_threads) {}
    
    void RunThreads(const std::function<void(int)>& fn) final {
        #pragma omp parallel num_threads(num_threads_)
        fn(omp_get_thread_num());
    }
    
private:
    int num_threads_;
};

BENCHMARK(BM_OpenMP)
    ->ThreadRunner([](int n) {
        return std::make_unique<OpenMPThreadRunner>(n);
    })
    ->Threads(1)->Threads(2)->Threads(4);
```

### Mutex Wrapper (Thread Safety Annotations)

```cpp
// src/mutex.h - Clang thread safety annotations
#define CAPABILITY(x) __attribute__((capability(x)))
#define GUARDED_BY(x) __attribute__((guarded_by(x)))
#define ACQUIRE(...) __attribute__((acquire_capability(__VA_ARGS__)))
#define RELEASE() __attribute__((release_capability()))

class CAPABILITY("mutex") Mutex {
public:
    void lock() ACQUIRE();
    void unlock() RELEASE();
    std::mutex& native_handle();
};

class SCOPED_CAPABILITY MutexLock {
public:
    MutexLock(Mutex& m) ACQUIRE(m);
    ~MutexLock() RELEASE();
};
```

---

## Benchmark API Modeli

### Temel API

```cpp
// 1. Basit benchmark
static void BM_Example(benchmark::State& state) {
    for (auto _ : state) {
        DoWork();
    }
}
BENCHMARK(BM_Example);

// 2. Parametrik benchmark
static void BM_Param(benchmark::State& state) {
    int size = state.range(0);
    for (auto _ : state) {
        DoWork(size);
    }
}
BENCHMARK(BM_Param)->Range(8, 8<<10);

// 3. Fixture kullanımı
class MyFixture : public benchmark::Fixture {
public:
    void SetUp(benchmark::State& state) override { /* ... */ }
    void TearDown(benchmark::State& state) override { /* ... */ }
};

BENCHMARK_F(MyFixture, Test)(benchmark::State& state) {
    for (auto _ : state) { /* ... */ }
}
```

### Optimizer Engelleme

```cpp
// DoNotOptimize: Compiler'ın optimize etmesini engeller
static void BM_NoOptimize(benchmark::State& state) {
    for (auto _ : state) {
        int x = ExpensiveOperation();
        benchmark::DoNotOptimize(x);  // x'i kullanılmış say
    }
}

// ClobberMemory: Tüm memory'yi değişmiş say
static void BM_ClobberMem(benchmark::State& state) {
    for (auto _ : state) {
        ModifyGlobalState();
        benchmark::ClobberMemory();
    }
}
```

### Custom Counters

```cpp
static void BM_Counters(benchmark::State& state) {
    int items = 0;
    for (auto _ : state) {
        items += ProcessItems();
    }
    
    // Throughput olarak göster
    state.counters["items"] = Counter(items, Counter::kIsRate);
    
    // Thread-average olarak göster
    state.counters["avg_items"] = Counter(items, Counter::kAvgThreads);
    
    // Bytes/second olarak göster
    state.SetBytesProcessed(state.iterations() * 1024);
}
```

### Timing Kontrolü

```cpp
static void BM_TimingControl(benchmark::State& state) {
    for (auto _ : state) {
        state.PauseTiming();    // Zamanlayıcıyı durdur
        Setup();                 // Setup zamanlanmaz
        state.ResumeTiming();   // Devam et
        
        DoWork();               // Sadece bu zamanlanır
    }
}

// Measurement türü seçimi
BENCHMARK(BM_Example)
    ->MeasureProcessCPUTime()   // Tüm process CPU time
    ->UseRealTime();            // Wallclock time
```

### Complexity Analizi (Big-O)

```cpp
static void BM_Complexity(benchmark::State& state) {
    int n = state.range(0);
    for (auto _ : state) {
        SortArray(n);
    }
    state.SetComplexityN(n);
}

BENCHMARK(BM_Complexity)
    ->RangeMultiplier(2)
    ->Range(1<<10, 1<<18)
    ->Complexity(benchmark::oNLogN);  // O(n log n) bekleniyor
```

---

## Hands-On Görevler (5 Adet)

### 🎯 Görev 1: İlk Benchmark

**Amaç:** Temel benchmark yazımını öğren.

```cpp
// task1_first_benchmark.cpp
#include <benchmark/benchmark.h>
#include <vector>
#include <algorithm>

// 1. Vector push_back vs reserve
static void BM_VectorPushBack(benchmark::State& state) {
    for (auto _ : state) {
        std::vector<int> v;
        for (int i = 0; i < 1000; ++i) {
            v.push_back(i);
        }
        benchmark::DoNotOptimize(v);
    }
}
BENCHMARK(BM_VectorPushBack);

static void BM_VectorReserve(benchmark::State& state) {
    for (auto _ : state) {
        std::vector<int> v;
        v.reserve(1000);
        for (int i = 0; i < 1000; ++i) {
            v.push_back(i);
        }
        benchmark::DoNotOptimize(v);
    }
}
BENCHMARK(BM_VectorReserve);

// 2. String concatenation
static void BM_StringConcat(benchmark::State& state) {
    for (auto _ : state) {
        std::string s;
        for (int i = 0; i < 100; ++i) {
            s += "hello";
        }
        benchmark::DoNotOptimize(s);
    }
}
BENCHMARK(BM_StringConcat);

static void BM_StringReserveConcat(benchmark::State& state) {
    for (auto _ : state) {
        std::string s;
        s.reserve(500);
        for (int i = 0; i < 100; ++i) {
            s += "hello";
        }
        benchmark::DoNotOptimize(s);
    }
}
BENCHMARK(BM_StringReserveConcat);

BENCHMARK_MAIN();
```

**Build & Run:**
```bash
g++ -std=c++17 -O2 task1_first_benchmark.cpp \
    -lbenchmark -lpthread -o benchmark1
./benchmark1
```

---

### 🎯 Görev 2: Parametrik Benchmark

**Amaç:** Farklı input boyutlarıyla ölçekleme analizi yap.

```cpp
// task2_parametric.cpp
#include <benchmark/benchmark.h>
#include <vector>
#include <algorithm>

// Sıralama algoritması karşılaştırması
static void BM_StdSort(benchmark::State& state) {
    std::vector<int> data(state.range(0));
    std::generate(data.begin(), data.end(), std::rand);
    
    for (auto _ : state) {
        state.PauseTiming();
        std::vector<int> copy = data;
        state.ResumeTiming();
        
        std::sort(copy.begin(), copy.end());
        benchmark::DoNotOptimize(copy);
    }
    
    state.SetComplexityN(state.range(0));
}

BENCHMARK(BM_StdSort)
    ->RangeMultiplier(2)
    ->Range(1<<8, 1<<16)
    ->Complexity(benchmark::oNLogN);

// Binary search vs linear search
static void BM_LinearSearch(benchmark::State& state) {
    std::vector<int> data(state.range(0));
    std::iota(data.begin(), data.end(), 0);
    int target = data.size() / 2;
    
    for (auto _ : state) {
        auto it = std::find(data.begin(), data.end(), target);
        benchmark::DoNotOptimize(it);
    }
    state.SetComplexityN(state.range(0));
}

static void BM_BinarySearch(benchmark::State& state) {
    std::vector<int> data(state.range(0));
    std::iota(data.begin(), data.end(), 0);
    int target = data.size() / 2;
    
    for (auto _ : state) {
        auto it = std::lower_bound(data.begin(), data.end(), target);
        benchmark::DoNotOptimize(it);
    }
    state.SetComplexityN(state.range(0));
}

BENCHMARK(BM_LinearSearch)
    ->RangeMultiplier(4)
    ->Range(64, 1<<20)
    ->Complexity(benchmark::oN);

BENCHMARK(BM_BinarySearch)
    ->RangeMultiplier(4)
    ->Range(64, 1<<20)
    ->Complexity(benchmark::oLogN);

BENCHMARK_MAIN();
```

---

### 🎯 Görev 3: Multithreaded Benchmark

**Amaç:** Thread ölçekleme analizi yap.

```cpp
// task3_multithreaded.cpp
#include <benchmark/benchmark.h>
#include <mutex>
#include <atomic>

std::mutex g_mutex;
std::atomic<int64_t> g_atomic{0};

// Mutex korumalı counter
static void BM_MutexCounter(benchmark::State& state) {
    static int64_t counter = 0;
    
    if (state.thread_index() == 0) {
        counter = 0;  // Reset
    }
    
    for (auto _ : state) {
        std::lock_guard<std::mutex> lock(g_mutex);
        ++counter;
    }
    
    state.SetItemsProcessed(state.iterations());
}

BENCHMARK(BM_MutexCounter)
    ->ThreadRange(1, 8)
    ->UseRealTime();

// Atomic counter
static void BM_AtomicCounter(benchmark::State& state) {
    if (state.thread_index() == 0) {
        g_atomic = 0;
    }
    
    for (auto _ : state) {
        g_atomic.fetch_add(1, std::memory_order_relaxed);
    }
    
    state.SetItemsProcessed(state.iterations());
}

BENCHMARK(BM_AtomicCounter)
    ->ThreadRange(1, 8)
    ->UseRealTime();

// Thread-local counter (no contention)
static void BM_ThreadLocalCounter(benchmark::State& state) {
    int64_t local_counter = 0;
    
    for (auto _ : state) {
        ++local_counter;
    }
    
    state.SetItemsProcessed(state.iterations());
    
    // Thread counters sumlanır
    state.counters["LocalCount"] = Counter(local_counter, 
        Counter::kAvgThreads);
}

BENCHMARK(BM_ThreadLocalCounter)
    ->ThreadRange(1, 8)
    ->UseRealTime();

BENCHMARK_MAIN();
```

---

### 🎯 Görev 4: Fixture ve Custom Counters

**Amaç:** Karmaşık setup/teardown ve özel metrikler öğren.

```cpp
// task4_fixtures.cpp
#include <benchmark/benchmark.h>
#include <unordered_map>
#include <random>

class MapFixture : public benchmark::Fixture {
public:
    std::unordered_map<int, std::string> map;
    std::vector<int> lookup_keys;
    
    void SetUp(benchmark::State& state) override {
        int size = state.range(0);
        map.reserve(size);
        lookup_keys.reserve(1000);
        
        std::mt19937 rng(42);
        for (int i = 0; i < size; ++i) {
            map[i] = "value_" + std::to_string(i);
        }
        
        std::uniform_int_distribution<int> dist(0, size - 1);
        for (int i = 0; i < 1000; ++i) {
            lookup_keys.push_back(dist(rng));
        }
    }
    
    void TearDown(benchmark::State& state) override {
        map.clear();
        lookup_keys.clear();
    }
};

BENCHMARK_DEFINE_F(MapFixture, Lookup)(benchmark::State& state) {
    size_t hits = 0;
    size_t misses = 0;
    
    for (auto _ : state) {
        for (int key : lookup_keys) {
            auto it = map.find(key);
            if (it != map.end()) {
                benchmark::DoNotOptimize(it->second);
                ++hits;
            } else {
                ++misses;
            }
        }
    }
    
    // Custom counters
    state.counters["Hits"] = Counter(hits, Counter::kIsRate);
    state.counters["HitRate"] = Counter(
        100.0 * hits / (hits + misses), Counter::kDefaults);
}

BENCHMARK_REGISTER_F(MapFixture, Lookup)
    ->RangeMultiplier(10)
    ->Range(100, 1000000);

BENCHMARK_MAIN();
```

---

### 🎯 Görev 5: Benchmark Karşılaştırma

**Amaç:** Farklı implementasyonları karşılaştır ve JSON çıktı kullan.

```cpp
// task5_comparison.cpp
#include <benchmark/benchmark.h>
#include <memory>
#include <vector>

// Farklı memory allocation stratejileri

static void BM_NewDelete(benchmark::State& state) {
    for (auto _ : state) {
        int* p = new int[1024];
        benchmark::DoNotOptimize(p);
        delete[] p;
    }
    state.SetBytesProcessed(state.iterations() * 1024 * sizeof(int));
}
BENCHMARK(BM_NewDelete);

static void BM_UniquePtr(benchmark::State& state) {
    for (auto _ : state) {
        auto p = std::make_unique<int[]>(1024);
        benchmark::DoNotOptimize(p.get());
    }
    state.SetBytesProcessed(state.iterations() * 1024 * sizeof(int));
}
BENCHMARK(BM_UniquePtr);

static void BM_Vector(benchmark::State& state) {
    for (auto _ : state) {
        std::vector<int> v(1024);
        benchmark::DoNotOptimize(v.data());
    }
    state.SetBytesProcessed(state.iterations() * 1024 * sizeof(int));
}
BENCHMARK(BM_Vector);

// Reuse allocation
static void BM_VectorReuse(benchmark::State& state) {
    std::vector<int> v;
    v.reserve(1024);
    
    for (auto _ : state) {
        v.clear();
        v.resize(1024);
        benchmark::DoNotOptimize(v.data());
    }
    state.SetBytesProcessed(state.iterations() * 1024 * sizeof(int));
}
BENCHMARK(BM_VectorReuse);

BENCHMARK_MAIN();
```

**JSON Çıktı ve Karşılaştırma:**
```bash
# İlk benchmark
./task5 --benchmark_out=baseline.json --benchmark_out_format=json

# Optimizasyondan sonra
./task5_optimized --benchmark_out=optimized.json --benchmark_out_format=json

# Karşılaştırma
python3 benchmark/tools/compare.py benchmarks baseline.json optimized.json
```

---

## First PR Fikirleri (2 Adet)

### 💡 PR Fikri 1: Windows Performance Counter Desteği

**Zorluk:** ⭐⭐⭐ (Orta)

**Açıklama:** `libpfm` sadece Linux'ta çalışıyor. Windows için ETW (Event Tracing for Windows) veya PDH (Performance Data Helper) ile hardware counter desteği ekle.

**Mevcut Durum:**
```cmake
# CMakeLists.txt
option(BENCHMARK_ENABLE_LIBPFM "Enable performance counters provided by libpfm" OFF)
```

**Yapılacaklar:**
1. `src/perf_counters_windows.cc` oluştur
2. PDH API ile CPU counter'ları oku
3. Koşullu derleme ekle
4. Windows CI'da test et

---

### 💡 PR Fikri 2: Markdown Reporter Ekleme

**Zorluk:** ⭐⭐ (Kolay-Orta)

**Açıklama:** Benchmark sonuçlarını Markdown tablo formatında çıkart. README dosyalarına doğrudan yapıştırılabilir.

**Yapılacaklar:**
1. `src/markdown_reporter.cc` oluştur
2. `BenchmarkReporter` interface'ini implement et
3. `--benchmark_out_format=markdown` seçeneği ekle
4. Test ve dokümantasyon yaz

**Örnek Çıktı:**
```markdown
| Benchmark | Time | CPU | Iterations |
|-----------|------|-----|------------|
| BM_Sort/1024 | 45.2 ns | 45.1 ns | 1000000 |
| BM_Sort/4096 | 215 ns | 214 ns | 325000 |
```

---

## Repo Scorecard

| Kriter | Puan | Detay |
|--------|------|-------|
| **C++17 Uyumu** | ⭐⭐⭐⭐⭐ | Modern CMake, strict standard |
| **Threading Kalitesi** | ⭐⭐⭐⭐⭐ | Thread-safety annotations, barrier |
| **Build Sistemi** | ⭐⭐⭐⭐⭐ | CMake + Bazel, 12 CI workflow |
| **Dokümantasyon** | ⭐⭐⭐⭐⭐ | Kapsamlı user_guide.md |
| **Test Kapsamı** | ⭐⭐⭐⭐⭐ | Unit + integration + assembly tests |
| **Clang Tooling** | ⭐⭐⭐⭐⭐ | .clang-format + .clang-tidy + CI |
| **Mimari Temizlik** | ⭐⭐⭐⭐⭐ | Layer'lı yapı, iyi ayrışım |
| **PR Dostu** | ⭐⭐⭐⭐⭐ | Google tarafından destekleniyor |

### Genel Puan: 40/40 ⭐ (Mükemmel!)

### Öğrenim İçin Uygunluk

| Beceri | Uygunluk |
|--------|----------|
| Mikro-benchmark Design | ✅ Mükemmel |
| Multi-threading | ✅ Mükemmel |
| Statistics & Metrics | ✅ Mükemmel |
| C++ Best Practices | ✅ Mükemmel |
| Build System Mastery | ✅ Mükemmel |
| Thread-Safety Annotations | ✅ Mükemmel |
| Performance Analysis | ✅ Mükemmel |

---

## Hızlı Başlangıç Checklist

- [ ] Repo'yu klonla: `git clone https://github.com/google/benchmark.git`
- [ ] Build et: `cmake -DBENCHMARK_DOWNLOAD_DEPENDENCIES=on -DCMAKE_BUILD_TYPE=Release -S . -B build`
- [ ] Testleri çalıştır: `ctest --test-dir build --build-config Release`
- [ ] `include/benchmark/benchmark.h` dosyasını oku
- [ ] `docs/user_guide.md` kılavuzunu oku
- [ ] İlk benchmark'ını yaz (Görev 1)
- [ ] `src/mutex.h` → Thread-safety annotations öğren
- [ ] `--benchmark_out_format=json` ile karşılaştırma yap

---

## 🎓 4 Haftalık Birleşik Öğrenim Planı

Bu kılavuzların tümünü kapsayan 4 haftalık plan için [BIRLESIK_OGRENM_PLANI.md](./BIRLESIK_OGRENM_PLANI.md) dosyasına bakın!
