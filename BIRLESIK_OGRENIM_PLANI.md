# 🎓 4 Haftalık C++17 Birleşik Öğrenim Planı

> **Mayo + SObjectizer + LiteCask + ClickHouse-CPP + Benchmark**
> 
> **Final Hedef:** GUI + Veritabanı + Worker Thread Pool Mini-Projesi

---

## 📋 İçindekiler

1. [Genel Bakış](#genel-bakış)
2. [Hafta 1: Temel Yapılar](#hafta-1-temel-yapılar)
3. [Hafta 2: Threading & Concurrency](#hafta-2-threading--concurrency)
4. [Hafta 3: Storage & Database](#hafta-3-storage--database)
5. [Hafta 4: Entegrasyon & Mini-Proje](#hafta-4-entegrasyon--mini-proje)
6. [Mini-Proje Detayları](#mini-proje-detayları)
7. [Günlük Çalışma Şablonu](#günlük-çalışma-şablonu)
8. [Kaynaklar](#kaynaklar)

---

## Genel Bakış

### Öğrenim Haritası

```
┌─────────────────────────────────────────────────────────────────────┐
│                        HAFTA 1: TEMELLER                            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐              │
│  │ Mayo (GUI)   │  │  Benchmark   │  │ Build/CMake  │              │
│  │ Qt6 basics   │  │  Profiling   │  │ C++17 setup  │              │
│  └──────────────┘  └──────────────┘  └──────────────┘              │
├─────────────────────────────────────────────────────────────────────┤
│                    HAFTA 2: CONCURRENCY                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐              │
│  │ SObjectizer  │  │   LiteCask   │  │  Benchmark   │              │
│  │ Actor model  │  │ Custom locks │  │ MT profiling │              │
│  └──────────────┘  └──────────────┘  └──────────────┘              │
├─────────────────────────────────────────────────────────────────────┤
│                     HAFTA 3: STORAGE/DB                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐              │
│  │   LiteCask   │  │ClickHouse-CPP│  │  Benchmark   │              │
│  │ Key-value    │  │ Column store │  │ DB profiling │              │
│  └──────────────┘  └──────────────┘  └──────────────┘              │
├─────────────────────────────────────────────────────────────────────┤
│                    HAFTA 4: ENTEGRASYON                             │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │              MINI-PROJE: TaskFlow Dashboard                  │   │
│  │   Qt6 GUI + Worker Pool + LiteCask Cache + CH Analytics     │   │
│  └─────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### Repo'ların Rolleri

| Repo | Rol | Öğrenilecek Konseptler |
|------|-----|------------------------|
| **Mayo** | GUI Framework | Qt6, MVC, signals/slots, OpenCASCADE |
| **SObjectizer** | Concurrency | Actor model, message passing, mbox |
| **LiteCask** | Local Storage | Bitcask, RWLock, TLSF allocator |
| **ClickHouse-CPP** | Remote DB | Native protocol, column store, batch insert |
| **Benchmark** | Profiling | Mikro-benchmark, complexity analysis |

---

## Hafta 1: Temel Yapılar

### 🎯 Hedefler

- [ ] C++17 build environment kurulumu
- [ ] Mayo kaynak kodu analizi ve build
- [ ] Qt6 temel konseptler
- [ ] Benchmark ile profiling başlangıcı

### Gün 1-2: Environment Setup

**Görevler:**
1. Tüm repo'ları klonla
2. CMake 3.13+ ve C++17 compiler hazırla
3. Qt6 (Mayo için) kur
4. Her repo'yu build et ve testleri çalıştır

**Kontrol Listesi:**
```bash
# Mayo
git clone https://github.com/fougue/mayo
cd mayo && cmake -B build && cmake --build build

# SObjectizer
git clone https://github.com/Stiffstream/sobjectizer
cd sobjectizer && cmake -B build && cmake --build build

# LiteCask
git clone https://github.com/patchew/litecask
cd litecask && cmake -B build && cmake --build build

# ClickHouse-CPP
git clone https://github.com/ClickHouse/clickhouse-cpp
cd clickhouse-cpp && cmake -DBUILD_TESTS=ON -B build && cmake --build build

# Benchmark
git clone https://github.com/google/benchmark
cd benchmark && cmake -DBENCHMARK_DOWNLOAD_DEPENDENCIES=on -B build && cmake --build build
```

### Gün 3-4: Mayo Kaynak Analizi

**Okunacak Dosyalar:**
1. `src/app/main.cpp` → Uygulama başlangıcı
2. `src/app/mainwindow.cpp` → Ana pencere
3. `src/app/widget_*.cpp` → Widget'lar
4. `src/base/application.cpp` → App lifecycle

**Konseptler:**
- Qt6 `QApplication`, `QMainWindow`
- Signals & Slots mekanizması
- Model-View-Controller pattern
- Settings yönetimi

### Gün 5-6: Benchmark ile Profiling

**Okunacak Dosyalar:**
1. `include/benchmark/benchmark.h:1-300`
2. `docs/user_guide.md`

**Hands-On:**
```cpp
// ilk_benchmark.cpp
#include <benchmark/benchmark.h>
#include <vector>

static void BM_VectorPushBack(benchmark::State& state) {
    for (auto _ : state) {
        std::vector<int> v;
        for (int i = 0; i < 1000; ++i) v.push_back(i);
        benchmark::DoNotOptimize(v);
    }
}
BENCHMARK(BM_VectorPushBack);

static void BM_VectorReserve(benchmark::State& state) {
    for (auto _ : state) {
        std::vector<int> v;
        v.reserve(1000);
        for (int i = 0; i < 1000; ++i) v.push_back(i);
        benchmark::DoNotOptimize(v);
    }
}
BENCHMARK(BM_VectorReserve);

BENCHMARK_MAIN();
```

### Gün 7: Hafta Sonu Özeti

- [ ] 5 repo build edildi
- [ ] Mayo GUI çalışıyor
- [ ] İlk benchmark yazıldı
- [ ] C++17 özellikleri not edildi

---

## Hafta 2: Threading & Concurrency

### 🎯 Hedefler

- [ ] SObjectizer actor modeli öğrenme
- [ ] LiteCask custom lock implementasyonları
- [ ] Multithreaded benchmark yazma

### Gün 1-2: SObjectizer Basics

**Okunacak Dosyalar:**
1. `so_5/h/agent.hpp` → Agent base class
2. `so_5/h/mbox.hpp` → Message box
3. `so_5/h/environment.hpp` → Runtime

**Konseptler:**
- `so_5::agent_t` → Actor base
- `so_subscribe()` → Message handling
- `so_5::mbox_t` → Message routing
- `so_5::environment_t` → Actor runtime

**Hands-On:**
```cpp
// ping_pong.cpp
#include <so_5/all.hpp>

struct ping {};
struct pong {};

class pinger_t final : public so_5::agent_t {
    so_5::mbox_t ponger_;
    int count_ = 0;
public:
    pinger_t(context_t ctx, so_5::mbox_t ponger) 
        : so_5::agent_t{std::move(ctx)}, ponger_{std::move(ponger)} {}
    
    void so_define_agent() override {
        so_subscribe_self().event([this](pong) {
            ++count_;
            if (count_ < 10) so_5::send<ping>(ponger_);
            else so_deregister_agent_coop_normally();
        });
    }
    
    void so_evt_start() override {
        so_5::send<ping>(ponger_);
    }
};

class ponger_t final : public so_5::agent_t {
    so_5::mbox_t pinger_;
public:
    ponger_t(context_t ctx) : so_5::agent_t{std::move(ctx)} {}
    void set_pinger(so_5::mbox_t m) { pinger_ = std::move(m); }
    
    void so_define_agent() override {
        so_subscribe_self().event([this](ping) {
            so_5::send<pong>(pinger_);
        });
    }
};

int main() {
    so_5::launch([](so_5::environment_t& env) {
        env.introduce_coop([&](so_5::coop_t& coop) {
            auto ponger = coop.make_agent<ponger_t>();
            auto pinger = coop.make_agent<pinger_t>(ponger->so_direct_mbox());
            ponger->set_pinger(pinger->so_direct_mbox());
        });
    });
}
```

### Gün 3-4: LiteCask Lock Analizi

**Okunacak Dosyalar:**
1. `lib/litecask.h:967-1160` → Custom RWLock
2. `lib/litecask.h:756` → ValueMutex bucketized locking
3. `lib/litecask.h:1250-1400` → ConcurrentHashTable

**Konseptler:**
- Per-thread cache lines
- Optimistic locking
- False sharing prevention
- Bucketized mutex (1024-way)

### Gün 5-6: Multithreaded Benchmark

**Hands-On:**
```cpp
// mt_benchmark.cpp
#include <benchmark/benchmark.h>
#include <mutex>
#include <atomic>

std::mutex g_mutex;
std::atomic<int64_t> g_counter{0};

static void BM_MutexContention(benchmark::State& state) {
    for (auto _ : state) {
        std::lock_guard lock(g_mutex);
        // Critical section
    }
}
BENCHMARK(BM_MutexContention)->ThreadRange(1, 8)->UseRealTime();

static void BM_AtomicContention(benchmark::State& state) {
    for (auto _ : state) {
        g_counter.fetch_add(1, std::memory_order_relaxed);
    }
}
BENCHMARK(BM_AtomicContention)->ThreadRange(1, 8)->UseRealTime();

static void BM_NoContention(benchmark::State& state) {
    int64_t local = 0;
    for (auto _ : state) {
        ++local;
    }
    benchmark::DoNotOptimize(local);
}
BENCHMARK(BM_NoContention)->ThreadRange(1, 8)->UseRealTime();

BENCHMARK_MAIN();
```

### Gün 7: Hafta Sonu Özeti

- [ ] Actor model anlaşıldı
- [ ] Custom lock patterns öğrenildi
- [ ] Thread contention analizi yapıldı

---

## Hafta 3: Storage & Database

### 🎯 Hedefler

- [ ] LiteCask key-value store kullanımı
- [ ] ClickHouse-CPP client API
- [ ] Storage benchmark'ları

### Gün 1-2: LiteCask Kullanımı

**Okunacak Dosyalar:**
1. `lib/litecask.h:1-200` → API overview
2. `apps/kv_server.cpp` → Example usage
3. `README.md` → Kapsamlı dokümantasyon

**Hands-On:**
```cpp
// litecask_demo.cpp
#include "litecask.h"

int main() {
    litecask::Options opts;
    opts.path = "./test_db";
    opts.create_if_missing = true;
    
    litecask::DB db;
    auto status = db.Open(opts);
    
    // Write
    db.Put("key1", "value1");
    db.Put("key2", "value2");
    
    // Read
    std::string value;
    if (db.Get("key1", &value)) {
        std::cout << "key1 = " << value << std::endl;
    }
    
    // Delete
    db.Delete("key1");
    
    return 0;
}
```

### Gün 3-4: ClickHouse-CPP API

**Okunacak Dosyalar:**
1. `clickhouse/client.h` → Client API
2. `clickhouse/block.h` → Block container
3. `clickhouse/columns/*.h` → Column types

**Hands-On:**
```cpp
// clickhouse_demo.cpp
#include <clickhouse/client.h>

using namespace clickhouse;

int main() {
    Client client(ClientOptions()
        .SetHost("localhost")
        .SetPort(9000));
    
    // Create table
    client.Execute(R"(
        CREATE TABLE IF NOT EXISTS test.demo (
            id UInt64,
            name String,
            value Float64
        ) ENGINE = Memory
    )");
    
    // Insert data
    Block block;
    auto id = std::make_shared<ColumnUInt64>();
    auto name = std::make_shared<ColumnString>();
    auto value = std::make_shared<ColumnFloat64>();
    
    for (int i = 0; i < 100; ++i) {
        id->Append(i);
        name->Append("item_" + std::to_string(i));
        value->Append(i * 1.5);
    }
    
    block.AppendColumn("id", id);
    block.AppendColumn("name", name);
    block.AppendColumn("value", value);
    
    client.Insert("test.demo", block);
    
    // Query
    client.Select("SELECT * FROM test.demo LIMIT 10", 
        [](const Block& result) {
            for (size_t i = 0; i < result.GetRowCount(); ++i) {
                std::cout << result[0]->As<ColumnUInt64>()->At(i) << ": "
                          << result[1]->As<ColumnString>()->At(i) << "\n";
            }
        });
    
    return 0;
}
```

### Gün 5-6: Storage Benchmark

**Hands-On:**
```cpp
// storage_benchmark.cpp
#include <benchmark/benchmark.h>
#include "litecask.h"

class LiteCaskFixture : public benchmark::Fixture {
public:
    litecask::DB db;
    
    void SetUp(benchmark::State& state) override {
        litecask::Options opts;
        opts.path = "./bench_db";
        opts.create_if_missing = true;
        db.Open(opts);
    }
    
    void TearDown(benchmark::State&) override {
        db.Close();
    }
};

BENCHMARK_DEFINE_F(LiteCaskFixture, SequentialWrite)(benchmark::State& state) {
    int64_t key = 0;
    for (auto _ : state) {
        db.Put(std::to_string(key++), "some_value_here");
    }
    state.SetItemsProcessed(state.iterations());
}
BENCHMARK_REGISTER_F(LiteCaskFixture, SequentialWrite);

BENCHMARK_DEFINE_F(LiteCaskFixture, RandomRead)(benchmark::State& state) {
    // Pre-populate
    for (int i = 0; i < 10000; ++i) {
        db.Put(std::to_string(i), "value_" + std::to_string(i));
    }
    
    std::string value;
    for (auto _ : state) {
        int key = rand() % 10000;
        db.Get(std::to_string(key), &value);
        benchmark::DoNotOptimize(value);
    }
    state.SetItemsProcessed(state.iterations());
}
BENCHMARK_REGISTER_F(LiteCaskFixture, RandomRead);

BENCHMARK_MAIN();
```

### Gün 7: Hafta Sonu Özeti

- [ ] LiteCask CRUD operasyonları
- [ ] ClickHouse column-based API
- [ ] Storage performance analizi

---

## Hafta 4: Entegrasyon & Mini-Proje

### 🎯 Hedefler

- [ ] Tüm konseptleri birleştiren mini-proje
- [ ] GUI + Worker Pool + Cache + Analytics
- [ ] End-to-end profiling

### Gün 1-7: Mini-Proje Geliştirme

**Detaylı plan için aşağıya bakın!**

---

## Mini-Proje Detayları

### 🚀 TaskFlow Dashboard

Bir task yönetim dashboard'u oluşturacağız:

```
┌─────────────────────────────────────────────────────────────────────┐
│                    TaskFlow Dashboard                                │
├──────────────────┬──────────────────────────────────────────────────┤
│                  │  ┌────────────────────────────────────────────┐  │
│   Task List      │  │              Task Details                   │  │
│   ─────────      │  │  Name: [____________________]              │  │
│   □ Task 1       │  │  Priority: [High ▼]                        │  │
│   □ Task 2       │  │  Status: [In Progress ▼]                   │  │
│   ☑ Task 3       │  │                                            │  │
│   □ Task 4       │  │  [Save]  [Delete]  [Archive]               │  │
│                  │  └────────────────────────────────────────────┘  │
│   [Add Task]     │                                                  │
│                  │  ┌────────────────────────────────────────────┐  │
├──────────────────┤  │              Analytics                      │  │
│   Filters        │  │  ┌─────────────────────────────────────┐   │  │
│   ─────────      │  │  │ █████████ 45% Complete              │   │  │
│   ○ All          │  │  │ ███      25% In Progress            │   │  │
│   ○ Pending      │  │  │ █████    30% Pending                │   │  │
│   ○ In Progress  │  │  └─────────────────────────────────────┘   │  │
│   ○ Complete     │  │                                            │  │
│                  │  │  Avg Completion Time: 2.5 days             │  │
│   [Sync DB]      │  └────────────────────────────────────────────┘  │
└──────────────────┴──────────────────────────────────────────────────┘
                                     │
    ┌────────────────────────────────┼────────────────────────────────┐
    │                                ▼                                │
    │    ┌─────────────────────────────────────────────────────┐     │
    │    │               Worker Thread Pool                     │     │
    │    │     ┌────────┐  ┌────────┐  ┌────────┐             │     │
    │    │     │Worker 1│  │Worker 2│  │Worker 3│             │     │
    │    │     └────────┘  └────────┘  └────────┘             │     │
    │    └─────────────────────────────────────────────────────┘     │
    │                           │                                     │
    │    ┌──────────────────────┼──────────────────────────┐         │
    │    │                      ▼                          │         │
    │    │  ┌──────────────┐       ┌───────────────────┐  │         │
    │    │  │  LiteCask    │       │  ClickHouse       │  │         │
    │    │  │  Local Cache │ ◄───► │  Analytics DB     │  │         │
    │    │  └──────────────┘       └───────────────────┘  │         │
    │    └─────────────────────────────────────────────────┘         │
    └─────────────────────────────────────────────────────────────────┘
```

### Proje Yapısı

```
taskflow/
├── CMakeLists.txt
├── src/
│   ├── main.cpp
│   ├── gui/
│   │   ├── mainwindow.h/cpp
│   │   ├── tasklistwidget.h/cpp
│   │   ├── taskdetailwidget.h/cpp
│   │   └── analyticswidget.h/cpp
│   ├── core/
│   │   ├── task.h
│   │   ├── taskrepository.h/cpp
│   │   └── workerpool.h/cpp
│   ├── storage/
│   │   ├── localcache.h/cpp     # LiteCask wrapper
│   │   └── analyticsdb.h/cpp    # ClickHouse wrapper
│   └── benchmark/
│       └── perf_tests.cpp
├── tests/
│   └── ...
└── resources/
    └── ...
```

### Gün 1: Proje Setup & Core Models

```cpp
// src/core/task.h
#pragma once
#include <string>
#include <chrono>
#include <optional>

namespace taskflow {

enum class TaskPriority { Low, Medium, High };
enum class TaskStatus { Pending, InProgress, Complete, Archived };

struct Task {
    std::string id;
    std::string name;
    std::string description;
    TaskPriority priority = TaskPriority::Medium;
    TaskStatus status = TaskStatus::Pending;
    std::chrono::system_clock::time_point created;
    std::optional<std::chrono::system_clock::time_point> completed;
    
    // Serialization
    std::string serialize() const;
    static Task deserialize(const std::string& data);
};

} // namespace taskflow
```

### Gün 2: Worker Pool (SObjectizer Tabanlı)

```cpp
// src/core/workerpool.h
#pragma once
#include <so_5/all.hpp>
#include <functional>
#include <future>

namespace taskflow {

struct WorkItem {
    std::string id;
    std::function<void()> work;
    std::promise<void> completion;
};

class WorkerAgent : public so_5::agent_t {
public:
    WorkerAgent(context_t ctx, int worker_id);
    void so_define_agent() override;
    
private:
    int worker_id_;
};

class WorkerPool {
public:
    WorkerPool(size_t num_workers = 4);
    ~WorkerPool();
    
    std::future<void> submit(std::function<void()> work);
    void shutdown();
    
private:
    so_5::wrapped_env_t env_;
    so_5::mbox_t work_mbox_;
};

} // namespace taskflow
```

### Gün 3: Local Cache (LiteCask)

```cpp
// src/storage/localcache.h
#pragma once
#include "litecask.h"
#include "../core/task.h"
#include <optional>
#include <vector>

namespace taskflow {

class LocalCache {
public:
    LocalCache(const std::string& path);
    ~LocalCache();
    
    bool saveTask(const Task& task);
    std::optional<Task> getTask(const std::string& id);
    bool deleteTask(const std::string& id);
    std::vector<Task> getAllTasks();
    
    // Cache statistics
    struct Stats {
        size_t total_tasks;
        size_t cache_hits;
        size_t cache_misses;
    };
    Stats getStats() const;
    
private:
    litecask::DB db_;
    mutable std::atomic<size_t> hits_{0};
    mutable std::atomic<size_t> misses_{0};
};

} // namespace taskflow
```

### Gün 4: Analytics DB (ClickHouse)

```cpp
// src/storage/analyticsdb.h
#pragma once
#include <clickhouse/client.h>
#include "../core/task.h"
#include <map>

namespace taskflow {

class AnalyticsDB {
public:
    AnalyticsDB(const std::string& host, int port);
    
    void initialize();
    
    // Batch sync from local cache
    void syncTasks(const std::vector<Task>& tasks);
    
    // Analytics queries
    struct TaskStats {
        size_t total;
        size_t pending;
        size_t in_progress;
        size_t completed;
        double avg_completion_hours;
    };
    TaskStats getStatistics();
    
    // Time series data
    std::map<std::string, int> getCompletionsByDate(int days);
    
private:
    clickhouse::Client client_;
    void ensureTable();
};

} // namespace taskflow
```

### Gün 5: Qt6 GUI

```cpp
// src/gui/mainwindow.h
#pragma once
#include <QMainWindow>
#include <memory>
#include "../core/workerpool.h"
#include "../storage/localcache.h"
#include "../storage/analyticsdb.h"

namespace taskflow {

class TaskListWidget;
class TaskDetailWidget;
class AnalyticsWidget;

class MainWindow : public QMainWindow {
    Q_OBJECT
    
public:
    MainWindow(QWidget* parent = nullptr);
    ~MainWindow();
    
private slots:
    void onTaskSelected(const QString& taskId);
    void onTaskSaved(const Task& task);
    void onSyncClicked();
    void onAddTaskClicked();
    
private:
    void setupUi();
    void setupConnections();
    void loadTasks();
    void refreshAnalytics();
    
    std::unique_ptr<WorkerPool> workerPool_;
    std::unique_ptr<LocalCache> cache_;
    std::unique_ptr<AnalyticsDB> analytics_;
    
    TaskListWidget* taskList_;
    TaskDetailWidget* taskDetail_;
    AnalyticsWidget* analyticsWidget_;
};

} // namespace taskflow
```

### Gün 6: Benchmark Suite

```cpp
// src/benchmark/perf_tests.cpp
#include <benchmark/benchmark.h>
#include "../storage/localcache.h"
#include "../storage/analyticsdb.h"
#include "../core/workerpool.h"

// Cache performance
static void BM_CacheWrite(benchmark::State& state) {
    taskflow::LocalCache cache("./bench_cache");
    
    for (auto _ : state) {
        taskflow::Task task;
        task.id = "task_" + std::to_string(state.iterations());
        task.name = "Benchmark Task";
        cache.saveTask(task);
    }
    state.SetItemsProcessed(state.iterations());
}
BENCHMARK(BM_CacheWrite)->ThreadRange(1, 4);

static void BM_CacheRead(benchmark::State& state) {
    taskflow::LocalCache cache("./bench_cache");
    // Pre-populate
    for (int i = 0; i < 1000; ++i) {
        taskflow::Task task;
        task.id = "task_" + std::to_string(i);
        task.name = "Task " + std::to_string(i);
        cache.saveTask(task);
    }
    
    for (auto _ : state) {
        auto task = cache.getTask("task_" + std::to_string(rand() % 1000));
        benchmark::DoNotOptimize(task);
    }
    state.SetItemsProcessed(state.iterations());
}
BENCHMARK(BM_CacheRead)->ThreadRange(1, 4);

// Worker pool throughput
static void BM_WorkerPool(benchmark::State& state) {
    taskflow::WorkerPool pool(state.range(0));
    std::atomic<int64_t> counter{0};
    
    for (auto _ : state) {
        auto future = pool.submit([&counter]() {
            counter.fetch_add(1, std::memory_order_relaxed);
        });
        future.wait();
    }
    state.SetItemsProcessed(state.iterations());
}
BENCHMARK(BM_WorkerPool)->Arg(1)->Arg(2)->Arg(4)->Arg(8);

// ClickHouse batch insert
static void BM_AnalyticsBatchInsert(benchmark::State& state) {
    taskflow::AnalyticsDB db("localhost", 9000);
    
    std::vector<taskflow::Task> tasks(state.range(0));
    for (size_t i = 0; i < tasks.size(); ++i) {
        tasks[i].id = "batch_" + std::to_string(i);
        tasks[i].name = "Batch Task " + std::to_string(i);
    }
    
    for (auto _ : state) {
        db.syncTasks(tasks);
    }
    state.SetBytesProcessed(state.iterations() * tasks.size() * sizeof(taskflow::Task));
}
BENCHMARK(BM_AnalyticsBatchInsert)->Range(100, 10000);

BENCHMARK_MAIN();
```

### Gün 7: Final Testing & Dokümantasyon

```cpp
// CMakeLists.txt
cmake_minimum_required(VERSION 3.16)
project(TaskFlow VERSION 1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Find packages
find_package(Qt6 REQUIRED COMPONENTS Core Widgets)
find_package(benchmark REQUIRED)

# External dependencies
add_subdirectory(external/sobjectizer)
add_subdirectory(external/litecask)
add_subdirectory(external/clickhouse-cpp)

# Main application
add_executable(taskflow
    src/main.cpp
    src/gui/mainwindow.cpp
    src/gui/tasklistwidget.cpp
    src/gui/taskdetailwidget.cpp
    src/gui/analyticswidget.cpp
    src/core/task.cpp
    src/core/workerpool.cpp
    src/storage/localcache.cpp
    src/storage/analyticsdb.cpp
)

target_link_libraries(taskflow PRIVATE
    Qt6::Core Qt6::Widgets
    so_5::so_5
    litecask
    clickhouse-cpp-lib
)

# Benchmark suite
add_executable(taskflow_bench
    src/benchmark/perf_tests.cpp
    src/storage/localcache.cpp
    src/storage/analyticsdb.cpp
    src/core/workerpool.cpp
    src/core/task.cpp
)

target_link_libraries(taskflow_bench PRIVATE
    benchmark::benchmark
    so_5::so_5
    litecask
    clickhouse-cpp-lib
)
```

---

## Günlük Çalışma Şablonu

```markdown
## Gün [X] - [Tarih]

### Hedefler
- [ ] Hedef 1
- [ ] Hedef 2
- [ ] Hedef 3

### Okunan Dosyalar
1. `path/to/file.cpp` (satır X-Y)
2. ...

### Öğrenilen Konseptler
- Konsept 1: Açıklama
- Konsept 2: Açıklama

### Yazılan Kod
```cpp
// Kod örneği
```

### Karşılaşılan Sorunlar
1. Sorun: ...
   Çözüm: ...

### Yarın İçin Plan
- [ ] ...
```

---

## Kaynaklar

### Resmi Dokümantasyonlar
- [Mayo GitHub](https://github.com/fougue/mayo)
- [SObjectizer Wiki](https://github.com/Stiffstream/sobjectizer/wiki)
- [LiteCask README](https://github.com/patchew/litecask)
- [ClickHouse-CPP](https://github.com/ClickHouse/clickhouse-cpp)
- [Google Benchmark User Guide](https://github.com/google/benchmark/blob/main/docs/user_guide.md)

### Ek Okumalar
- [C++ Concurrency in Action](https://www.manning.com/books/c-plus-plus-concurrency-in-action-second-edition)
- [Qt6 Documentation](https://doc.qt.io/qt-6/)
- [C++ Core Guidelines](https://isocpp.github.io/CppCoreGuidelines/)

### Oluşturduğum Kılavuzlar
- [MAYO_OGRENIM_KILAVUZU.md](./MAYO_OGRENIM_KILAVUZU.md)
- [SOBJECTIZER_OGRENIM_KILAVUZU.md](./SOBJECTIZER_OGRENIM_KILAVUZU.md)
- [LITECASK_OGRENIM_KILAVUZU.md](./LITECASK_OGRENIM_KILAVUZU.md)
- [CLICKHOUSE_CPP_OGRENIM_KILAVUZU.md](./CLICKHOUSE_CPP_OGRENIM_KILAVUZU.md)
- [BENCHMARK_OGRENIM_KILAVUZU.md](./BENCHMARK_OGRENIM_KILAVUZU.md)

---

## 📊 İlerleme Takibi

```
Hafta 1: [ ] [ ] [ ] [ ] [ ] [ ] [ ]
Hafta 2: [ ] [ ] [ ] [ ] [ ] [ ] [ ]
Hafta 3: [ ] [ ] [ ] [ ] [ ] [ ] [ ]
Hafta 4: [ ] [ ] [ ] [ ] [ ] [ ] [ ]

Mini-Proje: [░░░░░░░░░░░░░░░░░░░░] 0%
```

---

**Başarılar!** 🚀
