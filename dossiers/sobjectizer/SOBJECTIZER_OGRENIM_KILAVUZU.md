# 🎯 SObjectizer — C++17 Actor Model & Concurrency Öğrenim Kılavuzu

> **SObjectizer**: Actor Model + Pub/Sub + CSP destekli C++ concurrency framework
> **Dil**: Türkçe | **Seviye**: Orta-İleri | **Odak**: Threading + Actor Model + Message Passing

---

## 📊 Repo Scorecard

| Kriter | Değer | Puan |
|--------|-------|------|
| **C++ Oranı** | ~98% C++ | ⭐⭐⭐⭐⭐ |
| **C++17 Kullanımı** | `CMAKE_CXX_STANDARD 17` (zorunlu) | ⭐⭐⭐⭐⭐ |
| **Test Coverage** | 100+ test, kapsamlı | ⭐⭐⭐⭐⭐ |
| **CI/CD** | Win/Linux/macOS Matrix | ⭐⭐⭐⭐⭐ |
| **Dokümantasyon** | Wiki + Doxygen + Samples | ⭐⭐⭐⭐⭐ |
| **Kod Kalitesi** | 20+ yıllık olgunluk | ⭐⭐⭐⭐⭐ |
| **Aktiflik** | Sürekli geliştirme | ⭐⭐⭐⭐⭐ |
| **Öğrenme Değeri** | Actor + CSP + Threading | ⭐⭐⭐⭐⭐ |

**Toplam**: 40/40 — **Mükemmel Concurrency Öğrenme Kaynağı** 🏆🏆

---

## 🧠 SObjectizer Nedir?

SObjectizer, **Concurrent Computing** için tasarlanmış bir C++ framework'üdür:

| Özellik | Açıklama |
|---------|----------|
| **Actor Model** | Agent-based asenkron mesajlaşma |
| **Pub/Sub** | Multi-producer/multi-consumer mbox'lar |
| **CSP Channels** | Go-like select() ve mchain'ler |
| **HSM (Hierarchical State Machines)** | Agent'lar içinde state machine |
| **Dispatchers** | Thread yönetimi abstraction'ı |
| **Timer Thread** | Periodic/delayed message desteği |

### ⚠️ SObjectizer ≠ TBB/taskflow/HPX

```
┌─────────────────────────────────────────────────────────────┐
│        Parallel Computing (TBB, taskflow, HPX)              │
│   Amaç: Hesaplama süresini azaltma (CPU-bound tasks)        │
│   Örnek: Video encoding, matrix çarpımı                     │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│        Concurrent Computing (SObjectizer)                    │
│   Amaç: Birden fazla bağımsız görevi koordine etme          │
│   Örnek: Proxy server, MQ broker, kontrol sistemi           │
└─────────────────────────────────────────────────────────────┘
```

---

## 🔧 Build Matrix

### Platform Desteği

| Platform | Compiler | Generator | CI Status |
|----------|----------|-----------|-----------|
| **Windows Latest** | MSVC (cl) | NMake Makefiles | ✅ |
| **Ubuntu Latest** | GCC | Unix Makefiles | ✅ |
| **macOS Latest** | Clang | Unix Makefiles | ✅ |
| **Android** | NDK Clang | Ninja | ✅ |

### Build Komutları

```powershell
# Windows (MSVC + NMake)
git clone https://github.com/stiffstream/sobjectizer
cd sobjectizer
mkdir cmake_build && cd cmake_build

cmake -DBUILD_TESTS=ON -DBUILD_EXAMPLES=ON ^
      -DCMAKE_INSTALL_PREFIX=target ^
      -DCMAKE_BUILD_TYPE=Release ^
      -G "NMake Makefiles" ^
      ../dev/

cmake --build . --config Release
cmake --build . --config Release --target install

# Linux/macOS
cmake -DBUILD_ALL=ON -DCMAKE_INSTALL_PREFIX=target ../dev
cmake --build . --config Release
ctest -C Release --output-on-failure
```

### CMake Seçenekleri

| Option | Default | Açıklama |
|--------|---------|----------|
| `SOBJECTIZER_BUILD_STATIC` | ON | Static library oluştur |
| `SOBJECTIZER_BUILD_SHARED` | ON | Shared library oluştur |
| `BUILD_ALL` | OFF | Tüm examples + tests |
| `BUILD_EXAMPLES` | OFF | Sadece örnekler |
| `BUILD_TESTS` | OFF | Sadece testler |

### Dependency Manager Desteği

```cmake
# vcpkg
vcpkg install sobjectizer
find_package(sobjectizer CONFIG REQUIRED)
target_link_libraries(your_target sobjectizer::SharedLib)

# Conan (conanfile.txt)
[requires]
sobjectizer/5.8.0
```

---

## 🎯 C++17 Standardı — Nerede Enforce Ediliyor?

### Ana Tanım Noktası

```cmake
# dev/CMakeLists.txt:53-56
if(NOT CMAKE_CXX_STANDARD)
    # C++17 is the minimum required standard
    set(CMAKE_CXX_STANDARD 17)
    set(CMAKE_CXX_STANDARD_REQUIRED ON)
endif()
```

### C++17 Özellikleri Kullanımda

| Özellik | Dosya(lar) | Kullanım |
|---------|-----------|----------|
| `std::optional` | Message handling | Nullable dönüş değerleri |
| `std::any` | Runtime type storage | Flexible message payloads |
| `std::string_view` | API parametreleri | Zero-copy string |
| `if constexpr` | Template kodları | Compile-time branching |
| `std::invoke` | Event handler dispatch | Uniform callable invocation |
| `Structured bindings` | select() results | Auto destructuring |
| `Class template argument deduction` | Message holders | Simplified syntax |
| `Inline variables` | Header-only utilities | ODR-safe globals |
| `std::variant` | Message payload types | Type-safe unions |

### Android Atomic Gereksinimleri

```cmake
# dev/CMakeLists.txt:39-42
# Bazı ARM hedefleri lock-free atomic gerektirmez
message(FATAL_ERROR "'${ANDROID_NDK_ABI_NAME}' target is not supported 
                     due to lack of the lock-free 64-bit atomics")
```

---

## 🔨 Clang Tooling & Code Style

### compile_commands.json Oluşturma

```bash
cmake -DCMAKE_EXPORT_COMPILE_COMMANDS=ON ../dev
# cmake_build/compile_commands.json oluşur
```

### Önerilen .clang-format

SObjectizer'ın kod stilini analiz ederek:

```yaml
# .clang-format
BasedOnStyle: LLVM
IndentWidth: 3
TabWidth: 3
UseTab: ForIndentation
ColumnLimit: 80
BreakBeforeBraces: Allman
AllowShortFunctionsOnASingleLine: Empty
PointerAlignment: Right
ReferenceAlignment: Right
SpaceAfterTemplateKeyword: true
AlwaysBreakTemplateDeclarations: Yes
NamespaceIndentation: All
AccessModifierOffset: -3
SortIncludes: true
```

### Önerilen .clang-tidy

```yaml
# .clang-tidy
Checks: >
  -*,
  bugprone-*,
  cppcoreguidelines-*,
  modernize-*,
  performance-*,
  -cppcoreguidelines-pro-type-vararg,
  -modernize-use-trailing-return-type,
  -bugprone-easily-swappable-parameters

CheckOptions:
  - key: readability-identifier-naming.NamespaceCase
    value: lower_case
  - key: readability-identifier-naming.ClassCase
    value: lower_case
  - key: readability-identifier-naming.StructCase
    value: lower_case
  - key: readability-identifier-naming.FunctionCase
    value: lower_case
  - key: readability-identifier-naming.VariableCase
    value: lower_case
  - key: readability-identifier-naming.MemberPrefix
    value: 'm_'
```

---

## 🏗️ Mimari Harita

### Dizin Yapısı

```
sobjectizer/
├── dev/
│   ├── so_5/                    # 🔵 Core Library
│   │   ├── agent.hpp/.cpp       # Agent base class
│   │   ├── environment.hpp      # SObjectizer runtime
│   │   ├── mchain.hpp           # CSP channels
│   │   ├── mbox.hpp             # Message boxes
│   │   ├── state.hpp            # State machine
│   │   ├── disp/                # 🟡 Dispatchers
│   │   │   ├── one_thread/      # Tek thread dispatcher
│   │   │   ├── active_obj/      # Her agent kendi thread'i
│   │   │   ├── active_group/    # Agent grup thread'i
│   │   │   ├── thread_pool/     # Thread pool dispatcher
│   │   │   ├── adv_thread_pool/ # Gelişmiş thread pool
│   │   │   ├── prio_one_thread/ # Priority dispatcher
│   │   │   └── prio_dedicated_threads/ # Priority + dedicated
│   │   ├── impl/                # ⚙️ Internal implementation
│   │   ├── details/             # ⚙️ Helper utilities
│   │   ├── stats/               # 📊 Runtime statistics
│   │   └── 3rd_party/           # 📦 timertt (timer library)
│   ├── sample/so_5/             # 📚 70+ Example
│   ├── test/so_5/               # 🧪 100+ Tests
│   └── cmake/                   # ⚙️ CMake modules
├── doxygen/                     # 📖 API documentation
├── .github/workflows/           # 🔄 CI pipelines
└── android/                     # 📱 Android build
```

### Dispatcher Hiyerarşisi

```
                         ┌─────────────────────────┐
                         │    so_5::environment_t  │
                         │    (SObjectizer Runtime)│
                         └───────────┬─────────────┘
                                     │
         ┌───────────────────────────┼───────────────────────────┐
         ▼                           ▼                           ▼
┌─────────────────┐        ┌─────────────────┐        ┌─────────────────┐
│  one_thread     │        │  thread_pool    │        │  active_obj     │
│  Dispatcher     │        │  Dispatcher     │        │  Dispatcher     │
│                 │        │                 │        │                 │
│ Tüm agent'lar   │        │ N thread shared │        │ Her agent       │
│ tek thread'de   │        │ by all agents   │        │ kendi thread'i  │
└────────┬────────┘        └────────┬────────┘        └────────┬────────┘
         │                          │                          │
    ┌────┴────┐              ┌──────┴──────┐            ┌──────┴──────┐
    ▼         ▼              ▼      ▼      ▼            ▼      ▼      ▼
 Agent A   Agent B        Agent  Agent  Agent       Agent  Agent  Agent
                            C      D      E           F      G      H
                          (any thread)              (own)  (own)  (own)
```

### Agent Yaşam Döngüsü

```
                    ┌─────────────────────────────────┐
                    │         AGENT LIFECYCLE         │
                    └─────────────────────────────────┘
                                    │
                    ┌───────────────▼───────────────┐
                    │        Constructor            │
                    │   (m_working_thread_id set)   │
                    └───────────────┬───────────────┘
                                    ▼
                    ┌───────────────────────────────┐
                    │     so_define_agent()         │
                    │   (subscriptions, states)     │
                    └───────────────┬───────────────┘
                                    ▼
                    ┌───────────────────────────────┐
                    │    Cooperation Registration   │
                    │   (env.register_agent_coop)   │
                    └───────────────┬───────────────┘
                                    ▼
                    ┌───────────────────────────────┐
                    │       so_evt_start()          │
                    │   (initialization complete)   │
                    └───────────────┬───────────────┘
                                    ▼
                    ┌───────────────────────────────┐
                    │     MESSAGE PROCESSING        │
                    │   Event handlers called       │
                    │   State transitions           │
                    └───────────────┬───────────────┘
                                    ▼
                    ┌───────────────────────────────┐
                    │       so_evt_finish()         │
                    │   (cleanup before shutdown)   │
                    └───────────────┬───────────────┘
                                    ▼
                    ┌───────────────────────────────┐
                    │         Destructor            │
                    └───────────────────────────────┘
```

---

## 📚 En İyi 10 Okunacak Dosya

### 1. `dev/so_5/agent.hpp` — Agent Base Class
**Öğrenilecek**: Agent lifecycle, state machine, subscriptions
```cpp
// Satır 670: Atomic reference counting
class agent_t : private atomic_refcounted_t {
    // ...
    so_5::current_thread_id_t m_working_thread_id;  // Satır 2950
};
```

### 2. `dev/so_5/disp/one_thread/pub.hpp` — Basic Dispatcher
**Öğrenilecek**: Dispatcher pattern, agent binding
```cpp
// Tek thread'de tüm agent'ları çalıştırır
auto disp = so_5::disp::one_thread::make_dispatcher(env, "my_disp");
coop.make_agent_with_binder<my_agent>(disp.binder());
```

### 3. `dev/so_5/disp/thread_pool/pub.hpp` — Thread Pool Dispatcher
**Öğrenilecek**: Thread pool pattern, FIFO strategies
```cpp
namespace tp = so_5::disp::thread_pool;
auto disp = tp::make_dispatcher(env, "pool", tp::disp_params_t{}.thread_count(4));
```

### 4. `dev/so_5/mchain.hpp` — CSP Channels
**Öğrenilecek**: Go-like channels, select(), receive()
```cpp
auto ch = so_5::create_mchain(sobj);
so_5::send<int>(ch, 42);
so_5::receive(so_5::from(ch).handle_n(1), [](int v) { ... });
```

### 5. `dev/so_5/current_thread_id.hpp` — Thread ID Abstraction
**Öğrenilecek**: `current_thread_id_t`, `query_current_thread_id()`
```cpp
// Thread-safe işlem kontrolü
if (so_5::query_current_thread_id() != m_working_thread_id)
    throw so_5::exception_t("operation must be on agent's working thread");
```

### 6. `dev/so_5/atomic_refcounted.hpp` — Lock-Free Reference Counting
**Öğrenilecek**: `std::atomic<size_t>` ile ref counting
```cpp
class atomic_refcounted_t {
    std::atomic<size_t> m_ref_count{0};
public:
    void inc_ref_count() noexcept { m_ref_count.fetch_add(1, std::memory_order_relaxed); }
    // ...
};
```

### 7. `dev/sample/so_5/ping_pong/main.cpp` — Classic Actor Pattern
**Öğrenilecek**: Agent arası mesajlaşma, mbox kullanımı
```cpp
struct ping { int counter_; };
struct pong { int counter_; };
// Pinger sends ping, Ponger responds with pong
```

### 8. `dev/sample/so_5/adv_thread_pool_fifo/main.cpp` — Thread Pool FIFO
**Öğrenilecek**: Cooperation vs individual FIFO
```cpp
so_5::disp::adv_thread_pool::fifo_t::cooperation  // Coop içi sıralı
so_5::disp::adv_thread_pool::fifo_t::individual   // Agent bazlı sıralı
```

### 9. `dev/sample/so_5/custom_work_thread_factory/main.cpp` — Custom Thread Pool
**Öğrenilecek**: `abstract_work_thread_t`, `abstract_work_thread_factory_t`
```cpp
// Kendi thread pool'unuzu SObjectizer'a entegre edin
class worker_thread : public so_5::disp::abstract_work_thread_t { ... };
```

### 10. `dev/sample/so_5/mchain_select/main.cpp` — Go-like Select
**Öğrenilecek**: `so_5::select()`, `send_case()`, `receive_case()`
```cpp
so_5::select(
    so_5::from_all().handle_n(1),
    send_case(values_ch, message_holder_t<int>::make(x), [&]{ ... }),
    receive_case(quit_ch, [](quit){})
);
```

---

## 🧵 Threading Modeli

### Genel Bakış

SObjectizer **dispatcher-based threading** modeli kullanır:

```
┌─────────────────────────────────────────────────────────────────┐
│                      SOBJECTIZER ENVIRONMENT                     │
│  ┌─────────────────────────────────────────────────────────────┐│
│  │                    Timer Thread                             ││
│  │  (Periodic/delayed message scheduling)                      ││
│  └─────────────────────────────────────────────────────────────┘│
│                                                                  │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────────┐  │
│  │ one_thread  │  │ active_obj  │  │     thread_pool         │  │
│  │ Dispatcher  │  │ Dispatcher  │  │     Dispatcher          │  │
│  │             │  │             │  │                         │  │
│  │  Thread 1   │  │  Thread A   │  │  Thread 1 │ Thread 2    │  │
│  │  ┌───────┐  │  │  ┌───────┐  │  │  ┌───────┐│ ┌───────┐   │  │
│  │  │Agent1 │  │  │  │AgentA │  │  │  │Agent X││ │Agent Y│   │  │
│  │  │Agent2 │  │  │  └───────┘  │  │  │Agent Z││ └───────┘   │  │
│  │  │Agent3 │  │  │  Thread B   │  │  └───────┘│             │  │
│  │  └───────┘  │  │  ┌───────┐  │  │           │ Thread 3    │  │
│  │             │  │  │AgentB │  │  │           │ ┌───────┐   │  │
│  │             │  │  └───────┘  │  │           │ │Agent W│   │  │
│  │             │  │             │  │           │ └───────┘   │  │
│  └─────────────┘  └─────────────┘  └─────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

### Dispatcher Türleri

| Dispatcher | Use Case | Thread Sayısı |
|------------|----------|---------------|
| `one_thread` | Sequential processing | 1 |
| `nef_one_thread` | Non-blocking event queue | 1 |
| `active_obj` | Independent agents | N (her agent için 1) |
| `active_group` | Agent grupları | M (her grup için 1) |
| `thread_pool` | Shared work | Configurable |
| `adv_thread_pool` | Advanced FIFO control | Configurable |
| `prio_one_thread::strictly_ordered` | Priority + FIFO | 1 |
| `prio_one_thread::quoted_round_robin` | Priority + fair | 1 |
| `prio_dedicated_threads::one_per_prio` | Priority + parallel | N (her priority için 1) |

### Thread Safety Annotations

```cpp
// agent.hpp'de thread safety işaretleyicileri
so_5::thread_safe    // Handler birden fazla thread'den çağrılabilir
so_5::not_thread_safe // Handler tek thread'den çağrılmalı

// Kullanım
so_subscribe_self()
    .event([this](mhood_t<msg> cmd) { ... }, so_5::thread_safe);
```

### Working Thread ID Pattern

```cpp
// agent.hpp:2943-2950
// Agent'ın çalışma thread'i kontrolü
so_5::current_thread_id_t m_working_thread_id;

void ensure_operation_is_on_working_thread(const char* operation_name) {
    if (so_5::query_current_thread_id() != m_working_thread_id)
        throw so_5::exception_t(/* ... */);
}
```

### Working Thread ID Sentinel (RAII)

```cpp
// agent.hpp:473-488
struct working_thread_id_sentinel_t {
    so_5::current_thread_id_t& m_id;
    
    working_thread_id_sentinel_t(
        so_5::current_thread_id_t& id_var,
        so_5::current_thread_id_t value_to_set)
        : m_id(id_var) {
        if (value_to_set != null_current_thread_id())
            m_id = value_to_set;
    }
    ~working_thread_id_sentinel_t() {
        if (m_id != null_current_thread_id())
            m_id = null_current_thread_id();
    }
};
```

---

## 💾 DB/Storage Modeli

SObjectizer bir mesajlaşma framework'ü olduğundan klasik DB modeli yoktur. Ancak **message storage** ve **state persistence** pattern'leri vardır:

### Message Box (mbox) Türleri

```
┌─────────────────────────────────────────────────────────────┐
│                    MESSAGE BOX TYPES                         │
├─────────────────────────────────────────────────────────────┤
│  Direct mbox (agent->so_direct_mbox())                      │
│  • Tek agent'a doğrudan mesaj                               │
│  • Point-to-point iletişim                                  │
├─────────────────────────────────────────────────────────────┤
│  MPMC mbox (env.create_mbox())                              │
│  • Multi-producer/multi-consumer                            │
│  • Pub/Sub pattern                                          │
├─────────────────────────────────────────────────────────────┤
│  Named mbox (env.create_mbox("name"))                       │
│  • String identifier ile erişim                             │
│  • Cross-coop iletişim                                      │
├─────────────────────────────────────────────────────────────┤
│  Retained mbox (so5extra)                                   │
│  • Son mesajı saklar                                        │
│  • Late subscribers için                                    │
└─────────────────────────────────────────────────────────────┘
```

### Message Chain (mchain) - CSP Channels

```cpp
// Bounded channel with backpressure
auto ch = so_5::create_mchain(
    sobj,
    1s,  // Timeout
    1,   // Capacity (1 message)
    so_5::mchain_props::memory_usage_t::preallocated,
    so_5::mchain_props::overflow_reaction_t::abort_app
);

// Producer (blocks if full)
so_5::send<int>(ch, 42);

// Consumer
so_5::receive(so_5::from(ch).handle_n(1), [](int v) { ... });
```

### Timer Thread Architecture

```cpp
// Timer types
so_5::timer_heap_factory()    // Default, heap-based
so_5::timer_wheel_factory()   // For many timers (10K+)
so_5::timer_list_factory()    // Simple linked list

// Kullanım
params.timer_thread(so_5::timer_wheel_factory());
```

---

## 🎓 Hands-on Görevler (5 Adet)

### Görev 1: Ping-Pong Agent'ları (Kolay - 2 saat)

**Hedef**: Temel agent mesajlaşmasını öğrenme

**Adımlar**:
1. `dev/sample/so_5/ping_pong/main.cpp` dosyasını incele
2. `pinger` ve `ponger` agent'larını anlat
3. Kendi versiyonunu yaz:
   - 3 agent: A → B → C → A (ring topology)
   - Her agent aldığı sayıyı +1 yapıp iletiyor
   - 100'e ulaşınca dur

**Beklenen Çıktı**:
```
A received 0, sending 1 to B
B received 1, sending 2 to C
C received 2, sending 3 to A
...
A received 99, sending 100 to B
Reached 100, stopping.
```

---

### Görev 2: Thread Pool Dispatcher ile Load Balancing (Orta - 4 saat)

**Hedef**: Thread pool dispatcher'ı anlama

**Adımlar**:
1. `dev/sample/so_5/hardwork_imit/main.cpp` dosyasını incele
2. 4 thread'li bir thread_pool dispatcher oluştur
3. 10 worker agent ekle, her biri:
   - Random (100-500ms) sürede "iş" yapıyor
   - Hangi thread'de çalıştığını logluyor
4. Tüm agent'ların 10'ar iş yapmasını sağla

**Örnek Output**:
```
Worker-1 job 1 on thread 12345 (took 234ms)
Worker-3 job 1 on thread 12346 (took 156ms)
Worker-2 job 1 on thread 12347 (took 389ms)
...
```

---

### Görev 3: Hierarchical State Machine (Orta - 4 saat)

**Hedef**: HSM ile kompleks state yönetimi

**Adımlar**:
1. `dev/sample/so_5/blinking_led/main.cpp` dosyasını incele
2. Traffic Light simülasyonu yaz:
   ```
   ┌─────────────────────────────────────────┐
   │               traffic_light             │
   │  ┌─────────┐  ┌─────────┐  ┌─────────┐  │
   │  │  RED    │→ │ GREEN   │→ │ YELLOW  │→ │
   │  │  (5s)   │  │  (4s)   │  │  (2s)   │  │
   │  └────┬────┘  └─────────┘  └────┬────┘  │
   │       └─────────────────────────┘       │
   │                                         │
   │  Emergency signal: → FLASHING_RED       │
   │                     (500ms on/off)      │
   └─────────────────────────────────────────┘
   ```
3. `on_enter`/`on_exit` handler'ları ile LED durumunu logla
4. External "emergency" sinyali ile FLASHING_RED'e geç

---

### Görev 4: mchain ile Producer-Consumer (Orta - 3 saat)

**Hedef**: CSP-style channel kullanımı

**Adımlar**:
1. `dev/sample/so_5/producer_consumer_mchain/main.cpp` incele
2. Bounded mchain ile backpressure demo:
   - 1 producer thread (hızlı üretim)
   - 2 consumer thread (yavaş tüketim)
   - mchain capacity: 5
3. Producer blocking davranışını gözlemle

**Kod Taslağı**:
```cpp
auto work_ch = so_5::create_mchain(
    sobj, 1s, 5,  // 5 capacity
    so_5::mchain_props::memory_usage_t::preallocated,
    so_5::mchain_props::overflow_reaction_t::wait_then_abort
);
```

---

### Görev 5: Custom Dispatcher Yazma (Zor - 8 saat)

**Hedef**: Dispatcher iç yapısını öğrenme

**Adımlar**:
1. `dev/sample/so_5/custom_work_thread_factory/main.cpp` incele
2. `abstract_work_thread_t` ve `abstract_work_thread_factory_t` interface'lerini anla
3. "Priority Thread Pool" dispatcher yaz:
   - High priority agent'lar: ayrı 2 thread
   - Low priority agent'lar: shared 4 thread
4. Priority'ye göre agent binding

**Interface**:
```cpp
class priority_dispatcher_t {
public:
    so_5::disp_binder_shptr_t high_priority_binder();
    so_5::disp_binder_shptr_t low_priority_binder();
};
```

---

## 💡 First PR Fikirleri (2 Adet)

### PR Fikri 1: `mchain_stats` Utility Ekleme

**Zorluk**: Orta | **Etki**: Yüksek

**Neden Değerli**:
- mchain'lerin runtime durumu (pending messages, capacity) görünmüyor
- Debug ve monitoring için yararlı

**Yapılacaklar**:
1. `mchain_stats_t` struct tanımla:
   ```cpp
   struct mchain_stats_t {
       size_t capacity;
       size_t current_size;
       size_t total_sent;
       size_t total_received;
       size_t total_dropped;
   };
   ```
2. `so_5::mchain_stats(mchain_t)` fonksiyonu ekle
3. Test ve documentation

---

### PR Fikri 2: `agent_name` Zorunlu Yapma Option'ı

**Zorluk**: Kolay | **Etki**: Orta

**Sorun**:
- Agent'ların isimsiz olması debug'u zorlaştırıyor
- Bazı ekipler naming convention zorlamak istiyor

**Çözüm**:
```cpp
// environment_params_t'ye yeni option
params.require_agent_names(true);  // Default: false

// Agent yaratırken isim zorunlu olur
coop.make_agent<my_agent>("my_agent_instance");  // OK
coop.make_agent<my_agent>();  // Exception!
```

**Yapılacaklar**:
1. `environment_params_t`'ye boolean flag ekle
2. `coop_t::make_agent()` içinde kontrol ekle
3. Test ekle

---

## 📊 Dispatcher Karşılaştırma Tablosu

| Dispatcher | Thread Model | FIFO Garantisi | Use Case |
|------------|-------------|----------------|----------|
| `one_thread` | 1 dedicated | Global FIFO | Simple sequential |
| `nef_one_thread` | 1 + event queue | Global FIFO | Non-blocking events |
| `active_obj` | N (per agent) | Per-agent FIFO | Independent agents |
| `active_group` | M (per group) | Per-group FIFO | Agent clusters |
| `thread_pool` | Configurable | None | CPU-bound work |
| `adv_thread_pool` | Configurable | Cooperation/Individual | Fine control |
| `prio_one_thread::strictly_ordered` | 1 | Priority + FIFO | Priority tasks |
| `prio_one_thread::quoted_round_robin` | 1 | Quoted fair | Fair priority |
| `prio_dedicated_threads` | Per-priority | Per-priority FIFO | Parallel priorities |

---

## 📅 Haftalık Çalışma Planı

| Gün | Süre | Aktivite |
|-----|------|----------|
| **Pazartesi** | 2h | `agent.hpp` oku, lifecycle anla |
| **Salı** | 3h | Görev 1 (Ping-Pong) tamamla |
| **Çarşamba** | 2h | Dispatcher türlerini incele |
| **Perşembe** | 3h | Görev 2 (Thread Pool) |
| **Cuma** | 2h | HSM ve state machine kavramları |
| **Cumartesi** | 4h | Görev 3 (Traffic Light HSM) |
| **Pazar** | 2h | mchain/CSP channels, Görev 4 başla |

---

## 🔗 Ek Kaynaklar

- [SObjectizer GitHub](https://github.com/stiffstream/sobjectizer)
- [SObjectizer Wiki](https://github.com/Stiffstream/sobjectizer/wiki)
- [so5extra Companion Library](https://github.com/Stiffstream/so5extra)
- [Doxygen Documentation](sobjectizer/dev/doc/html)
- [Actor Model Explained](https://www.brianstorti.com/the-actor-model/)
- [CSP (Communicating Sequential Processes)](https://en.wikipedia.org/wiki/Communicating_sequential_processes)

---

> **Sonraki Adım**: Bu kılavuzu tamamladıktan sonra **LiteCask** (Embedded DB) kılavuzuna geç →
