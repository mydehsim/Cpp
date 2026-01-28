# 🔌 ClickHouse C++ Client Öğrenim Kılavuzu

> **Resmi ClickHouse C++ Native Protocol Client Kütüphanesi**
> 
> Repo: [github.com/ClickHouse/clickhouse-cpp](https://github.com/ClickHouse/clickhouse-cpp)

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

**clickhouse-cpp**, ClickHouse veritabanına **native protokol** üzerinden bağlanan resmi C++ client kütüphanesidir. HTTP API yerine düşük seviyeli binary protokol kullanarak yüksek performans sağlar.

### Temel Özellikler

| Özellik | Açıklama |
|---------|----------|
| **Native Protocol** | HTTP API'den çok daha hızlı binary protokol |
| **Column-Oriented** | ClickHouse'un kolon bazlı yapısına uygun API |
| **Compression** | LZ4 ve ZSTD sıkıştırma desteği |
| **SSL/TLS** | OpenSSL ile güvenli bağlantı |
| **Batch Insert** | Yüksek throughput için toplu veri ekleme |
| **External Data** | Query'de external table kullanımı |
| **Async Insert** | Asenkron insert desteği |

### Desteklenen Veri Tipleri

```
Temel:       UInt8/16/32/64, Int8/16/32/64, Float32/64, String
Gelişmiş:    Date, DateTime, DateTime64, Decimal32/64/128
Koleksiyon:  Array(T), Tuple, Map, Nullable(T)
Özel:        UUID, IPv4, IPv6, LowCardinality(String)
Geo:         Point, Ring, Polygon, MultiPolygon
Büyük Int:   UInt128, Int128
```

---

## Build Matrix

### CI/CD Platform Desteği

| Platform | Compiler | Özellik |
|----------|----------|---------|
| **Ubuntu (latest)** | GCC/Clang | Docker ClickHouse server ile test |
| **macOS** | Apple Clang | Mock server ile test (gerçek CH yok) |
| **Windows MSVC** | VS2022 | Mock server ile test |
| **Windows MinGW** | MinGW-w64 | Mock server ile test |

### GitHub Actions Workflow'ları

```yaml
# 4 ayrı workflow dosyası
.github/workflows/
├── linux.yml        # Docker + ClickHouse server
├── macos.yml        # Mock server
├── windows_msvc.yml # VS2022
└── windows_mingw.yml # MinGW-w64
```

### Build Komutları

**Linux (GCC/Clang):**
```bash
mkdir build && cd build
cmake .. -DBUILD_TESTS=ON
make -j $(nproc)
./clickhouse-cpp-ut
```

**Windows (MSVC):**
```cmd
mkdir build && cd build
cmake -G "Visual Studio 17 2022" -A x64 -S .. -B "build64"
cmake --build build64 --config Release
build64\ut\Release\clickhouse-cpp-ut.exe
```

### Build Seçenekleri

| Option | Varsayılan | Açıklama |
|--------|-----------|----------|
| `BUILD_TESTS` | OFF | Unit testleri derle |
| `BUILD_BENCHMARK` | OFF | Benchmark'ları derle |
| `BUILD_SHARED_LIBS` | OFF | Shared library olarak derle |
| `WITH_OPENSSL` | OFF | SSL/TLS desteği |
| `WITH_SYSTEM_ABSEIL` | OFF | Sistem abseil kullan |
| `WITH_SYSTEM_LZ4` | OFF | Sistem LZ4 kullan |
| `WITH_SYSTEM_ZSTD` | OFF | Sistem ZSTD kullan |

---

## C++17 Standardının Zorunlu Kılınması

### 📍 Konum: `cmake/cpp17.cmake:3-6`

```cmake
# Unix (GCC/Clang)
SET (CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -std=c++17")

# Modern CMake
SET (CMAKE_CXX_STANDARD 17)
SET (CMAKE_CXX_STANDARD_REQUIRED ON)
```

### CMakeLists.txt Entegrasyonu

```cmake
# CMakeLists.txt:3
INCLUDE (cpp17)
# ...
USE_CXX17 ()  # Macro çağrısı
```

### Kullanılan C++17 Özellikleri

| Özellik | Kullanım Yeri | Açıklama |
|---------|---------------|----------|
| `std::string_view` | Column API'leri | Zero-copy string handling |
| `std::optional` | Nullable column | Opsiyonel değerler |
| `std::variant` | Type system | Tip-güvenli union |
| `if constexpr` | Template kod | Compile-time branching |
| `std::filesystem` | (minimal) | Path işlemleri |

### Örnek Kullanım (README.md'den)

```cpp
#include <clickhouse/client.h>

using namespace clickhouse;

int main() {
    // Bağlantı kur
    Client client(ClientOptions().SetHost("localhost"));
    
    // Tablo oluştur
    client.Execute("CREATE TABLE IF NOT EXISTS test.numbers "
                   "(id UInt64, name String) ENGINE = Memory");
    
    // Veri ekle
    Block block;
    auto id = std::make_shared<ColumnUInt64>();
    auto name = std::make_shared<ColumnString>();
    
    id->Append(1);
    id->Append(7);
    name->Append("one");
    name->Append("seven");
    
    block.AppendColumn("id", id);
    block.AppendColumn("name", name);
    
    client.Insert("test.numbers", block);
    
    // Veri oku
    client.Select("SELECT id, name FROM test.numbers", 
        [](const Block& block) {
            for (size_t i = 0; i < block.GetRowCount(); ++i) {
                std::cout << block[0]->As<ColumnUInt64>()->At(i) << " "
                          << block[1]->As<ColumnString>()->At(i) << "\n";
            }
        }
    );
    
    return 0;
}
```

---

## Clang Tooling & Code Style

### ✅ clang-format Konfigürasyonu

**Dosya:** `.clang-format` (Google bazlı)

```yaml
Language: Cpp
BasedOnStyle: Google

AccessModifierOffset: -4           # public/private indent
AlignConsecutiveAssignments: true  # Atama hizalama
AllowShortFunctionsOnASingleLine: InlineOnly
ColumnLimit: 140
DerivePointerAlignment: false
FixNamespaceComments: true
IndentWidth: 4
PointerAlignment: Left             # int* ptr (not int *ptr)
```

### Compiler Uyarıları

```cmake
# CMakeLists.txt:48 (Unix)
SET (CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -Wall -Wextra -Werror -Wno-deprecated-declarations")

# clickhouse/CMakeLists.txt:92
set(cxx_extra_wall "-Wempty-body -Wconversion -Wreturn-type -Wparentheses 
                    -Wuninitialized -Wunreachable-code -Wunused-function 
                    -Wunused-value -Wunused-variable")
```

### ⚠️ Clang-tidy

**Durum:** `.clang-tidy` dosyası **YOK**. Bu bir PR fırsatı!

---

## Mimari Harita & Okunacak İlk 10 Dosya

### Dizin Yapısı

```
clickhouse-cpp/
├── clickhouse/           # Ana kaynak kod
│   ├── client.h/cpp      # 🔥 Client API
│   ├── block.h/cpp       # Block (veri container)
│   ├── query.h/cpp       # Query builder
│   ├── columns/          # Column tipleri
│   │   ├── column.h      # Base Column class
│   │   ├── numeric.h     # UInt/Int/Float
│   │   ├── string.h      # String columns
│   │   ├── array.h       # Array(T)
│   │   ├── nullable.h    # Nullable(T)
│   │   └── ...
│   ├── types/            # Type system
│   │   ├── types.h       # Type definitions
│   │   └── type_parser.h # Type parsing
│   └── base/             # Altyapı
│       ├── socket.h/cpp  # Network
│       ├── compressed.h  # LZ4/ZSTD
│       └── wire_format.h # Protocol encoding
├── contrib/              # Vendored dependencies
│   ├── absl/             # Abseil (int128)
│   ├── lz4/              # LZ4 compression
│   ├── zstd/             # ZSTD compression
│   ├── cityhash/         # CityHash
│   └── gtest/            # Google Test
├── ut/                   # Unit tests
├── tests/simple/         # Simple integration tests
├── bench/                # Benchmarks
└── cmake/                # CMake modules
    ├── cpp17.cmake       # C++17 setup
    └── version.cmake     # Version management
```

### 📚 Okunacak İlk 10 Dosya (Öncelik Sırasıyla)

| # | Dosya | Satır | Neden Oku? |
|---|-------|-------|------------|
| 1 | `clickhouse/client.h` | ~300 | Client API, ClientOptions, ana interface |
| 2 | `clickhouse/block.h` | ~100 | Block yapısı, column erişimi |
| 3 | `clickhouse/columns/column.h` | ~100 | Base Column sınıfı |
| 4 | `clickhouse/columns/numeric.h` | ~150 | ColumnUInt64 vb. template'ler |
| 5 | `clickhouse/columns/string.h` | ~200 | ColumnString, ColumnFixedString |
| 6 | `clickhouse/types/types.h` | ~380 | Type hiyerarşisi, Type::Code enum |
| 7 | `clickhouse/base/wire_format.h` | ~100 | Protokol encoding/decoding |
| 8 | `clickhouse/base/socket.cpp` | ~350 | Network layer, bağlantı yönetimi |
| 9 | `clickhouse/client.cpp:1-300` | 300 | Client implementasyonu |
| 10 | `README.md:1-250` | 250 | API örnekleri ve best practices |

### Mimari Katmanlar

```
┌─────────────────────────────────────────────────────────────┐
│                      User API Layer                         │
│  Client::Execute() / Insert() / Select() / Query           │
├─────────────────────────────────────────────────────────────┤
│                     Block Layer                             │
│  Block → Column collection → Row iteration                 │
├─────────────────────────────────────────────────────────────┤
│                    Column Layer                             │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐       │
│  │ColumnUInt│ │ColumnStr │ │ColumnArr │ │ColumnNull│       │
│  └──────────┘ └──────────┘ └──────────┘ └──────────┘       │
├─────────────────────────────────────────────────────────────┤
│                     Type System                             │
│  Type::Code enum → TypeAst parser → Type factory           │
├─────────────────────────────────────────────────────────────┤
│                   Wire Format Layer                         │
│  VarInt encoding + String encoding + Block serialization   │
├─────────────────────────────────────────────────────────────┤
│                  Compression Layer                          │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐                    │
│  │   None   │ │   LZ4    │ │   ZSTD   │                    │
│  └──────────┘ └──────────┘ └──────────┘                    │
├─────────────────────────────────────────────────────────────┤
│                    Network Layer                            │
│  ┌──────────┐ ┌──────────┐                                 │
│  │ Socket   │ │SSLSocket │                                 │
│  │ (TCP)    │ │(OpenSSL) │                                 │
│  └──────────┘ └──────────┘                                 │
└─────────────────────────────────────────────────────────────┘
```

---

## Threading Modeli

### ⚠️ DİKKAT: Client Thread-Safe DEĞİL!

```cpp
// README.md'den:
// ⚠ Please note that `Client` instance is NOT thread-safe.
// You must create a separate `Client` for each thread or 
// utilize some synchronization techniques. ⚠
```

### Thread-Safe Kullanım Desenleri

#### Pattern 1: Thread Başına Client

```cpp
void workerThread(int threadId) {
    // Her thread kendi client'ını oluşturur
    clickhouse::Client client(
        clickhouse::ClientOptions()
            .SetHost("localhost")
            .SetPort(9000)
    );
    
    // Bu client sadece bu thread'de kullanılır
    client.Execute("INSERT INTO logs VALUES (...)");
}

int main() {
    std::vector<std::thread> threads;
    for (int i = 0; i < 10; ++i) {
        threads.emplace_back(workerThread, i);
    }
    for (auto& t : threads) t.join();
}
```

#### Pattern 2: Connection Pool

```cpp
#include <mutex>
#include <queue>

class ClientPool {
public:
    ClientPool(const clickhouse::ClientOptions& opts, size_t poolSize) 
        : opts_(opts) {
        for (size_t i = 0; i < poolSize; ++i) {
            pool_.push(std::make_unique<clickhouse::Client>(opts));
        }
    }
    
    std::unique_ptr<clickhouse::Client> acquire() {
        std::lock_guard<std::mutex> lock(mutex_);
        if (pool_.empty()) {
            return std::make_unique<clickhouse::Client>(opts_);
        }
        auto client = std::move(pool_.front());
        pool_.pop();
        return client;
    }
    
    void release(std::unique_ptr<clickhouse::Client> client) {
        std::lock_guard<std::mutex> lock(mutex_);
        pool_.push(std::move(client));
    }
    
private:
    clickhouse::ClientOptions opts_;
    std::queue<std::unique_ptr<clickhouse::Client>> pool_;
    std::mutex mutex_;
};
```

### Dahili Threading Primitifleri

```cpp
// clickhouse/base/socket.cpp:10
#include <thread>

// Reconnection delay
std::this_thread::sleep_for(duration);

// clickhouse/types/type_parser.cpp:296
static std::mutex lock;
std::lock_guard<std::mutex> guard(lock);

// clickhouse/types/types.h:149
mutable std::atomic<uint64_t> type_unique_id_;
```

### Retry Pattern

```cpp
// README.md'den önerilen pattern:
void insertWithRetry(clickhouse::Client& client, 
                     const std::string& table,
                     clickhouse::Block& block,
                     int maxRetries = 3) {
    for (int i = 0; i < maxRetries; ++i) {
        try {
            client.Insert(table, block);
            return;  // Başarılı
        } catch (const std::exception& e) {
            if (i < maxRetries - 1) {
                // ÖNEMLİ: Exception sonrası ResetConnection çağır!
                client.ResetConnection();
            } else {
                throw;
            }
        }
    }
}
```

---

## DB/Storage Modeli

### ClickHouse Native Protocol

```
┌─────────────────────────────────────────────────────────────┐
│                     CLIENT                                   │
│  ┌─────────────────────────────────────────────────────┐    │
│  │                    Block                             │    │
│  │  ┌─────────┐ ┌─────────┐ ┌─────────┐               │    │
│  │  │Column A │ │Column B │ │Column C │               │    │
│  │  │(UInt64) │ │(String) │ │(Float64)│               │    │
│  │  ├─────────┤ ├─────────┤ ├─────────┤               │    │
│  │  │   1     │ │ "foo"   │ │  1.23   │               │    │
│  │  │   2     │ │ "bar"   │ │  4.56   │               │    │
│  │  │   3     │ │ "baz"   │ │  7.89   │               │    │
│  │  └─────────┘ └─────────┘ └─────────┘               │    │
│  └─────────────────────────────────────────────────────┘    │
│                          │                                   │
│                          ▼                                   │
│                    Wire Format                               │
│                  (Binary Encoding)                           │
│                          │                                   │
│                          ▼                                   │
│              ┌──────────────────────┐                       │
│              │    Compression       │                       │
│              │   (LZ4 / ZSTD)       │                       │
│              └──────────────────────┘                       │
│                          │                                   │
│                          ▼                                   │
│              ┌──────────────────────┐                       │
│              │   TCP Socket / SSL   │                       │
│              └──────────────────────┘                       │
└───────────────────────────┬─────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                  ClickHouse Server                           │
│                  (Port 9000 Native)                          │
└─────────────────────────────────────────────────────────────┘
```

### Column-Oriented API

```cpp
// Block = Column koleksiyonu
Block block;

// Column oluştur
auto col_id = std::make_shared<ColumnUInt64>();
auto col_name = std::make_shared<ColumnString>();

// Veri ekle (kolon bazlı!)
col_id->Append(1);
col_id->Append(2);
col_id->Append(3);

col_name->Append("Alice");
col_name->Append("Bob");
col_name->Append("Charlie");

// Block'a ekle
block.AppendColumn("id", col_id);
block.AppendColumn("name", col_name);

// Insert
client.Insert("users", block);
```

### Batch Insert API

```cpp
// Büyük veri setleri için batch insert
auto block = client.BeginInsert("INSERT INTO logs (ts, msg) VALUES");

auto ts = block[0]->As<ColumnDateTime>();
auto msg = block[1]->As<ColumnString>();

// Batch 1
for (int i = 0; i < 10000; ++i) {
    ts->Append(time(nullptr));
    msg->Append("Log message " + std::to_string(i));
}
block.RefreshRowCount();
client.InsertData(block);
block.Clear();

// Batch 2
for (int i = 10000; i < 20000; ++i) {
    ts->Append(time(nullptr));
    msg->Append("Log message " + std::to_string(i));
}
block.RefreshRowCount();
client.EndInsert(block);  // Son batch ve kapat
```

### External Data

```cpp
// Query'de external table kullan
Block ext_block;
auto id = std::make_shared<ColumnUInt64>();
id->Append(1);
id->Append(5);
id->Append(10);
ext_block.AppendColumn("id", id);

ExternalTables external = {{"filter_ids", ext_block}};

client.SelectWithExternalData(
    "SELECT * FROM users WHERE id IN (filter_ids)",
    external,
    [](const Block& result) {
        // Sonuçları işle
    }
);
```

---

## Hands-On Görevler (5 Adet)

### 🎯 Görev 1: Temel Bağlantı ve CRUD

**Amaç:** Client API'yi anla, temel CRUD operasyonlarını öğren.

```cpp
// task1_basic_crud.cpp
#include <clickhouse/client.h>
#include <iostream>

using namespace clickhouse;

int main() {
    // 1. Bağlantı kur
    Client client(ClientOptions()
        .SetHost("localhost")
        .SetPort(9000)
    );
    
    // 2. Tablo oluştur
    client.Execute(R"(
        CREATE TABLE IF NOT EXISTS test.users (
            id UInt64,
            name String,
            age UInt8,
            created DateTime DEFAULT now()
        ) ENGINE = MergeTree()
        ORDER BY id
    )");
    
    // 3. Veri ekle
    Block block;
    auto id = std::make_shared<ColumnUInt64>();
    auto name = std::make_shared<ColumnString>();
    auto age = std::make_shared<ColumnUInt8>();
    
    id->Append(1); name->Append("Alice"); age->Append(25);
    id->Append(2); name->Append("Bob"); age->Append(30);
    id->Append(3); name->Append("Charlie"); age->Append(35);
    
    block.AppendColumn("id", id);
    block.AppendColumn("name", name);
    block.AppendColumn("age", age);
    
    client.Insert("test.users", block);
    
    // 4. Veri oku
    client.Select("SELECT * FROM test.users", [](const Block& block) {
        for (size_t i = 0; i < block.GetRowCount(); ++i) {
            std::cout << "ID: " << block[0]->As<ColumnUInt64>()->At(i)
                      << " Name: " << block[1]->As<ColumnString>()->At(i)
                      << " Age: " << (int)block[2]->As<ColumnUInt8>()->At(i)
                      << std::endl;
        }
    });
    
    // 5. Temizlik
    client.Execute("DROP TABLE IF EXISTS test.users");
    
    return 0;
}
```

---

### 🎯 Görev 2: Nullable ve Array Tipleri

**Amaç:** Karmaşık veri tiplerini kullanmayı öğren.

```cpp
// task2_complex_types.cpp
#include <clickhouse/client.h>
#include <iostream>

using namespace clickhouse;

int main() {
    Client client(ClientOptions().SetHost("localhost"));
    
    client.Execute(R"(
        CREATE TABLE IF NOT EXISTS test.products (
            id UInt64,
            name String,
            price Nullable(Float64),
            tags Array(String)
        ) ENGINE = Memory
    )");
    
    Block block;
    
    // ID
    auto id = std::make_shared<ColumnUInt64>();
    id->Append(1);
    id->Append(2);
    
    // Name
    auto name = std::make_shared<ColumnString>();
    name->Append("Laptop");
    name->Append("Free Sample");
    
    // Nullable Price
    auto price_data = std::make_shared<ColumnFloat64>();
    auto nulls = std::make_shared<ColumnUInt8>();
    price_data->Append(999.99);
    price_data->Append(0.0);  // Placeholder for NULL
    nulls->Append(0);  // Not null
    nulls->Append(1);  // NULL!
    auto price = std::make_shared<ColumnNullable>(price_data, nulls);
    
    // Array of Strings
    auto tags = std::make_shared<ColumnArray>(std::make_shared<ColumnString>());
    tags->As<ColumnArray>()->AppendAsColumn(
        std::make_shared<ColumnString>(std::vector<std::string>{"electronics", "computer"})
    );
    tags->As<ColumnArray>()->AppendAsColumn(
        std::make_shared<ColumnString>(std::vector<std::string>{"free", "sample"})
    );
    
    block.AppendColumn("id", id);
    block.AppendColumn("name", name);
    block.AppendColumn("price", price);
    block.AppendColumn("tags", tags);
    
    client.Insert("test.products", block);
    
    // Oku ve göster
    client.Select("SELECT * FROM test.products", [](const Block& block) {
        auto price_col = block[2]->As<ColumnNullable>();
        for (size_t i = 0; i < block.GetRowCount(); ++i) {
            std::cout << "Product: " << block[1]->As<ColumnString>()->At(i);
            if (price_col->IsNull(i)) {
                std::cout << " Price: NULL";
            } else {
                std::cout << " Price: $" << price_col->Nested()->As<ColumnFloat64>()->At(i);
            }
            std::cout << std::endl;
        }
    });
    
    client.Execute("DROP TABLE test.products");
    return 0;
}
```

---

### 🎯 Görev 3: Connection Pool Oluşturma

**Amaç:** Thread-safe kullanım için connection pool yaz.

```cpp
// task3_connection_pool.cpp
#include <clickhouse/client.h>
#include <mutex>
#include <queue>
#include <thread>
#include <vector>
#include <iostream>

using namespace clickhouse;

class ConnectionPool {
public:
    ConnectionPool(const ClientOptions& opts, size_t size) : opts_(opts) {
        for (size_t i = 0; i < size; ++i) {
            pool_.push(std::make_unique<Client>(opts));
        }
    }
    
    class Connection {
    public:
        Connection(ConnectionPool& pool, std::unique_ptr<Client> client)
            : pool_(pool), client_(std::move(client)) {}
        
        ~Connection() { pool_.release(std::move(client_)); }
        
        Client* operator->() { return client_.get(); }
        
    private:
        ConnectionPool& pool_;
        std::unique_ptr<Client> client_;
    };
    
    Connection acquire() {
        std::unique_lock<std::mutex> lock(mutex_);
        cv_.wait(lock, [this] { return !pool_.empty(); });
        
        auto client = std::move(pool_.front());
        pool_.pop();
        return Connection(*this, std::move(client));
    }
    
private:
    void release(std::unique_ptr<Client> client) {
        std::lock_guard<std::mutex> lock(mutex_);
        pool_.push(std::move(client));
        cv_.notify_one();
    }
    
    ClientOptions opts_;
    std::queue<std::unique_ptr<Client>> pool_;
    std::mutex mutex_;
    std::condition_variable cv_;
};

void worker(ConnectionPool& pool, int id) {
    for (int i = 0; i < 10; ++i) {
        auto conn = pool.acquire();
        
        Block block;
        auto col = std::make_shared<ColumnUInt64>();
        col->Append(id * 1000 + i);
        block.AppendColumn("value", col);
        
        conn->Insert("test.pool_test", block);
        std::cout << "Thread " << id << " inserted " << (id * 1000 + i) << std::endl;
    }
}

int main() {
    ClientOptions opts;
    opts.SetHost("localhost");
    
    // Bağlantı havuzu oluştur (5 connection)
    ConnectionPool pool(opts, 5);
    
    // Önce tabloyu oluştur
    {
        auto conn = pool.acquire();
        conn->Execute("CREATE TABLE IF NOT EXISTS test.pool_test "
                      "(value UInt64) ENGINE = Memory");
    }
    
    // 10 worker thread başlat
    std::vector<std::thread> threads;
    for (int i = 0; i < 10; ++i) {
        threads.emplace_back(worker, std::ref(pool), i);
    }
    
    for (auto& t : threads) t.join();
    
    // Sonuçları say
    {
        auto conn = pool.acquire();
        conn->Select("SELECT count() FROM test.pool_test", [](const Block& b) {
            std::cout << "Total rows: " << b[0]->As<ColumnUInt64>()->At(0) << std::endl;
        });
        conn->Execute("DROP TABLE test.pool_test");
    }
    
    return 0;
}
```

---

### 🎯 Görev 4: Compression Benchmark

**Amaç:** LZ4 vs ZSTD sıkıştırma karşılaştırması yap.

```cpp
// task4_compression_benchmark.cpp
#include <clickhouse/client.h>
#include <chrono>
#include <iostream>
#include <random>

using namespace clickhouse;
using namespace std::chrono;

void benchmark(const std::string& name, CompressionMethod method) {
    ClientOptions opts;
    opts.SetHost("localhost");
    opts.SetCompressionMethod(method);
    
    Client client(opts);
    
    client.Execute("CREATE TABLE IF NOT EXISTS test.bench_" + name + 
                   " (id UInt64, data String) ENGINE = Memory");
    
    // Büyük veri seti oluştur
    Block block;
    auto id = std::make_shared<ColumnUInt64>();
    auto data = std::make_shared<ColumnString>();
    
    std::mt19937 rng(42);
    for (int i = 0; i < 100000; ++i) {
        id->Append(i);
        // Random string oluştur
        std::string s(100, 'x');
        for (auto& c : s) c = 'a' + (rng() % 26);
        data->Append(s);
    }
    
    block.AppendColumn("id", id);
    block.AppendColumn("data", data);
    
    // Insert benchmark
    auto start = high_resolution_clock::now();
    client.Insert("test.bench_" + name, block);
    auto end = high_resolution_clock::now();
    
    auto insert_ms = duration_cast<milliseconds>(end - start).count();
    
    // Select benchmark
    size_t total_rows = 0;
    start = high_resolution_clock::now();
    client.Select("SELECT * FROM test.bench_" + name, [&](const Block& b) {
        total_rows += b.GetRowCount();
    });
    end = high_resolution_clock::now();
    
    auto select_ms = duration_cast<milliseconds>(end - start).count();
    
    std::cout << name << ": Insert=" << insert_ms << "ms, Select=" << select_ms 
              << "ms (rows: " << total_rows << ")" << std::endl;
    
    client.Execute("DROP TABLE test.bench_" + name);
}

int main() {
    std::cout << "Compression Benchmark (100K rows, 100-byte strings)" << std::endl;
    std::cout << "====================================================" << std::endl;
    
    benchmark("none", CompressionMethod::None);
    benchmark("lz4", CompressionMethod::LZ4);
    benchmark("zstd", CompressionMethod::ZSTD);
    
    return 0;
}
```

---

### 🎯 Görev 5: Async Insert

**Amaç:** Asenkron insert özelliğini kullan.

```cpp
// task5_async_insert.cpp
#include <clickhouse/client.h>
#include <chrono>
#include <iostream>

using namespace clickhouse;
using namespace std::chrono;

int main() {
    Client client(ClientOptions().SetHost("localhost"));
    
    client.Execute(R"(
        CREATE TABLE IF NOT EXISTS test.async_log (
            ts DateTime DEFAULT now(),
            msg String
        ) ENGINE = MergeTree()
        ORDER BY ts
    )");
    
    // Async insert ayarlarıyla query oluştur
    Query query("INSERT INTO test.async_log (msg) VALUES");
    query.SetSetting("async_insert", QuerySettingsField{"1", 1});
    query.SetSetting("wait_for_async_insert", QuerySettingsField{"1", 1});
    query.SetSetting("async_insert_busy_timeout_ms", QuerySettingsField{"5000", 1});
    
    auto start = high_resolution_clock::now();
    
    // Birçok küçük insert yap
    for (int i = 0; i < 100; ++i) {
        // Async insert için SQL format kullan (native format desteklenmiyor)
        client.Execute(Query(
            "INSERT INTO test.async_log (msg) SETTINGS "
            "async_insert=1,wait_for_async_insert=1 "
            "VALUES ('Log message " + std::to_string(i) + "')"
        ));
    }
    
    auto end = high_resolution_clock::now();
    auto ms = duration_cast<milliseconds>(end - start).count();
    
    std::cout << "100 async inserts completed in " << ms << "ms" << std::endl;
    
    // Sonuçları kontrol et
    client.Select("SELECT count() FROM test.async_log", [](const Block& b) {
        std::cout << "Total rows: " << b[0]->As<ColumnUInt64>()->At(0) << std::endl;
    });
    
    client.Execute("DROP TABLE test.async_log");
    
    return 0;
}
```

---

## First PR Fikirleri (2 Adet)

### 💡 PR Fikri 1: .clang-tidy Dosyası Ekleme

**Zorluk:** ⭐ (Kolay)

**Açıklama:** Repo'da `.clang-tidy` dosyası yok. Modern C++ kontrolleri ekle.

**Yapılacaklar:**
1. LiteCask'in `.clang-tidy` dosyasını referans al
2. Uygun kontrolleri seç (modernize-*, performance-*, bugprone-*)
3. CI'a clang-tidy step'i ekle
4. Mevcut uyarıları düzelt veya suppress et

**Örnek .clang-tidy:**
```yaml
Checks: '
-*,
modernize-*,
performance-*,
bugprone-*,
-modernize-use-trailing-return-type
'
WarningsAsErrors: ''  # Başlangıçta sadece uyarı
```

---

### 💡 PR Fikri 2: OpenTelemetry Tracing Geliştirmesi

**Zorluk:** ⭐⭐⭐ (Orta-İleri)

**Açıklama:** `clickhouse/base/open_telemetry.h` mevcut ama minimal. Tam tracing desteği ekle.

**Yapılacaklar:**
1. `ClientOptions::SetOpenTelemetryContext(...)` ekle
2. Her query için trace ID propagation
3. Latency/error metrics ekleme
4. Integration test yaz

**Mevcut Kod:**
```cpp
// clickhouse/base/open_telemetry.h
namespace clickhouse::open_telemetry {
    // ... minimal struct'lar
}
```

---

## Repo Scorecard

| Kriter | Puan | Detay |
|--------|------|-------|
| **C++17 Uyumu** | ⭐⭐⭐⭐⭐ | cmake/cpp17.cmake, modern C++ özellikleri |
| **Threading Kalitesi** | ⭐⭐⭐ | Client thread-safe DEĞİL, dokümantasyon iyi |
| **Build Sistemi** | ⭐⭐⭐⭐⭐ | 4 platform CI, çok sayıda build option |
| **Dokümantasyon** | ⭐⭐⭐⭐ | İyi README, API örnekleri, eksik doxygen |
| **Test Kapsamı** | ⭐⭐⭐⭐ | Unit test + integration test |
| **Clang Tooling** | ⭐⭐⭐ | .clang-format var, .clang-tidy YOK |
| **Mimari Temizlik** | ⭐⭐⭐⭐ | Layer'lı yapı, iyi ayrışım |
| **PR Dostu** | ⭐⭐⭐⭐⭐ | Resmi ClickHouse projesi, aktif bakım |

### Genel Puan: 33/40 ⭐

### Öğrenim İçin Uygunluk

| Beceri | Uygunluk |
|--------|----------|
| Database Client Design | ✅ Mükemmel |
| Column-Oriented Data | ✅ Mükemmel |
| Network Programming | ✅ İyi (socket layer) |
| Protocol Implementation | ✅ Mükemmel (wire format) |
| Type System Design | ✅ Mükemmel |
| Compression | ✅ İyi (LZ4/ZSTD) |
| Threading | ⚠️ Dikkatli ol (thread-safe değil) |

---

## Hızlı Başlangıç Checklist

- [ ] Docker ile ClickHouse server başlat: `docker run -d -p 9000:9000 clickhouse/clickhouse-server`
- [ ] Repo'yu klonla: `git clone https://github.com/ClickHouse/clickhouse-cpp.git`
- [ ] Build et: `mkdir build && cd build && cmake -DBUILD_TESTS=ON .. && make -j`
- [ ] Testleri çalıştır: `./ut/clickhouse-cpp-ut`
- [ ] `clickhouse/client.h` dosyasını oku
- [ ] `clickhouse/columns/` dizinini incele
- [ ] README.md örnek kodunu çalıştır
- [ ] Connection pool (Görev 3) uygula

---

**Sonraki Adım:** [Google Benchmark Öğrenim Kılavuzu](./BENCHMARK_OGRENIM_KILAVUZU.md) ile performans ölçümü öğren!
