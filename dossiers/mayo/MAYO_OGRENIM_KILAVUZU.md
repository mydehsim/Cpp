# 🎯 Mayo — C++17 & Qt GUI Öğrenim Kılavuzu

> **Mayo**: OpenCascade tabanlı açık kaynak 3D CAD görüntüleyici ve format dönüştürücü
> **Dil**: Türkçe | **Seviye**: Orta-İleri | **Odak**: Qt GUI + Threading + 3D Graphics

---

## 📊 Repo Scorecard

| Kriter | Değer | Puan |
|--------|-------|------|
| **C++ Oranı** | ~95% C++ | ⭐⭐⭐⭐⭐ |
| **C++17 Kullanımı** | `CMAKE_CXX_STANDARD 17` | ⭐⭐⭐⭐⭐ |
| **Test Coverage** | Qt Test + Unit Tests | ⭐⭐⭐⭐ |
| **CI/CD** | 7 Platform Matrix (Win/Linux/macOS) | ⭐⭐⭐⭐⭐ |
| **Dokümantasyon** | README + Inline | ⭐⭐⭐ |
| **Kod Kalitesi** | Modüler Mimari | ⭐⭐⭐⭐⭐ |
| **Aktiflik** | Düzenli güncelleme | ⭐⭐⭐⭐⭐ |
| **Öğrenme Değeri** | Qt + OpenCascade + Threading | ⭐⭐⭐⭐⭐ |

**Toplam**: 37/40 — **Mükemmel Öğrenme Kaynağı** 🏆

---

## 🔧 Build Matrix

### Platform Desteği

| Platform | Compiler | Qt Version | OpenCascade | CI Status |
|----------|----------|------------|-------------|-----------|
| **Windows x64** | MSVC (vc14) | Qt5/Qt6 | 7.3.0 → 7.9.0 | ✅ |
| **Linux Ubuntu** | GCC | Qt5/Qt6 | System | ✅ |
| **Linux Fedora** | GCC | Qt5/Qt6 | System | ✅ |
| **Linux Arch** | GCC | Qt5/Qt6 | System | ✅ |
| **Linux ARM (armv7)** | GCC | Qt5/Qt6 | System | ✅ |
| **macOS** | Clang | Qt5/Qt6 | Homebrew | ✅ |
| **macOS Conda** | Clang | Qt5/Qt6 | Conda | ✅ |

### Build Komutları

```powershell
# Windows (MSVC + Ninja)
mkdir build && cd build
cmake .. -G "Ninja" ^
    -DCMAKE_BUILD_TYPE=Release ^
    -DMayo_BuildTests=ON ^
    -DMayo_BuildPluginAssimp=ON ^
    -DOpenCASCADE_DIR="C:/OpenCASCADE-7.9.0"
cmake --build . --config Release --parallel %NUMBER_OF_PROCESSORS%

# Linux (Ubuntu)
sudo apt-get install qt6-base-dev libocct-data-exchange-dev libassimp-dev libtbb-dev
mkdir build && cd build
cmake .. -DMayo_BuildTests=ON -DMayo_BuildPluginAssimp=ON
cmake --build . --config Release --parallel $(nproc)

# macOS
brew install opencascade qt assimp
mkdir build && cd build
cmake .. -DMayo_BuildTests=ON
cmake --build . --parallel
```

### Build Seçenekleri

| Option | Default | Açıklama |
|--------|---------|----------|
| `Mayo_BuildApp` | ON | GUI uygulamasını derle |
| `Mayo_BuildConvCli` | ON | CLI dönüştürücüyü derle |
| `Mayo_BuildTests` | OFF | Test suite'i derle |
| `Mayo_BuildPluginAssimp` | OFF | Assimp mesh import/export desteği |
| `Mayo_PostBuildCopyRuntimeDLLs` | AUTO | DLL'leri exe yanına kopyala (VS) |

---

## 🎯 C++17 Standardı — Nerede Enforce Ediliyor?

### Ana Tanım Noktası

```cmake
# CMakeLists.txt:132
set(CMAKE_CXX_STANDARD 17)
```

Bu ayar tüm target'lara otomatik uygulanır (`MayoCore`, `MayoIO`, `mayo`, `mayo-conv`, `test-mayo`).

### C++17 Özellikleri Kullanımda

| Özellik | Dosya(lar) | Kullanım |
|---------|-----------|----------|
| `[[maybe_unused]]` | `app_module.cpp:230,241` | Lock guard'lar için |
| `std::optional` | Çeşitli dosyalar | Nullable değerler |
| `std::any` | `signal.h:38,43` | Thread context type-erasure |
| `std::string_view` | Base modülü | Zero-copy string işlemleri |
| `if constexpr` | Template kodları | Compile-time branching |
| `thread_local` | `caf_utils.cpp:21`, `string_conv.cpp:87,94,150` | Thread-safe static |
| `Structured bindings` | Çeşitli döngüler | Auto destructuring |
| `std::filesystem` | Dosya işlemleri | Cross-platform paths |

### Derleyici-Spesifik Ayarlar

```cmake
# MSVC
if(MSVC)
    list(APPEND Mayo_CompileDefinitions NOMINMAX)
    list(APPEND Mayo_CompileOptions /we4150)  # Incomplete type deletion warning → error
    list(APPEND Mayo_CompileOptions /utf-8)   # UTF-8 source/execution charset
endif()

# Clang
if(CMAKE_CXX_COMPILER_ID MATCHES "Clang")
    list(APPEND Mayo_CompileOptions
        -Wno-undefined-var-template
        -Wno-deprecated-declarations
        -Wno-macro-redefined
    )
endif()
```

---

## 🔨 Clang Tooling & Code Style

### compile_commands.json Oluşturma

```powershell
# CMake ile otomatik oluşturma
cmake .. -DCMAKE_EXPORT_COMPILE_COMMANDS=ON

# compile_commands.json → build/ dizininde oluşur
# VS Code veya CLion'da clangd kullanabilirsiniz
```

### Önerilen .clang-format

Mayo projesinde explicit `.clang-format` dosyası yok, ancak kod stilini analiz edersek:

```yaml
# Önerilen .clang-format (Mayo stiline uygun)
BasedOnStyle: LLVM
IndentWidth: 4
ColumnLimit: 120
BreakBeforeBraces: Stroustrup
AllowShortFunctionsOnASingleLine: Inline
PointerAlignment: Left
AccessModifierOffset: -4
NamespaceIndentation: None
SortIncludes: true
IncludeBlocks: Preserve
```

### Önerilen .clang-tidy

```yaml
# .clang-tidy
Checks: >
  -*,
  bugprone-*,
  cppcoreguidelines-*,
  modernize-use-auto,
  modernize-use-nullptr,
  modernize-use-override,
  performance-*,
  readability-identifier-naming,
  -cppcoreguidelines-pro-type-vararg,
  -cppcoreguidelines-avoid-magic-numbers

WarningsAsErrors: ''

CheckOptions:
  - key: readability-identifier-naming.ClassCase
    value: CamelCase
  - key: readability-identifier-naming.FunctionCase
    value: camelBack
  - key: readability-identifier-naming.VariableCase
    value: camelBack
  - key: readability-identifier-naming.MemberPrefix
    value: 'm_'
```

---

## 🏗️ Mimari Harita

### Dizin Yapısı

```
mayo/
├── src/
│   ├── base/            # 🔵 Core: Document, Property, Signal, TaskManager
│   ├── graphics/        # 🟢 3D Rendering: OpenCascade visualization
│   ├── gui/             # 🟡 GUI Logic: Non-Qt GUI abstraction
│   ├── app/             # 🔴 Qt Application: MainWindow, Commands, Widgets
│   ├── cli/             # ⚪ CLI Converter: mayo-conv executable
│   ├── measure/         # 📏 Measurement tools
│   ├── qtbackend/       # 🔗 Qt-specific implementations
│   ├── qtcommon/        # 🔗 Qt utility functions
│   ├── io_occ/          # 📁 OpenCascade I/O (STEP, IGES, STL, glTF)
│   ├── io_dxf/          # 📁 DXF format support
│   ├── io_image/        # 📁 Image export
│   ├── io_ply/          # 📁 PLY mesh format
│   ├── io_off/          # 📁 OFF mesh format
│   ├── io_assimp/       # 📁 Assimp plugin (optional)
│   └── 3rdparty/        # 📦 Embedded: fmt, fast_float, magic_enum, GSL
├── tests/               # 🧪 Qt Test based unit tests
├── cmake/               # ⚙️ CMake modules
├── .github/workflows/   # 🔄 CI pipelines
├── i18n/                # 🌍 Translations (qrc)
└── images/              # 🖼️ Icons and resources
```

### Modül Bağımlılık Grafiği

```
                    ┌─────────────────┐
                    │   mayo (GUI)    │
                    └────────┬────────┘
                             │
              ┌──────────────┼──────────────┐
              ▼              ▼              ▼
        ┌──────────┐  ┌──────────┐  ┌──────────┐
        │   app    │  │ measure  │  │qtbackend │
        └────┬─────┘  └────┬─────┘  └────┬─────┘
             │             │             │
             └──────┬──────┴──────┬──────┘
                    ▼             ▼
              ┌──────────┐  ┌──────────┐
              │ MayoIOLib│  │MayoCoreLib│
              └────┬─────┘  └────┬─────┘
                   │             │
    ┌──────────────┼─────────────┤
    ▼              ▼             ▼
┌────────┐   ┌──────────┐  ┌──────────┐
│ io_occ │   │ graphics │  │   base   │
│ io_dxf │   └──────────┘  └──────────┘
│ io_ply │         │             │
│ io_off │         └──────┬──────┘
└────────┘                ▼
                   ┌──────────────┐
                   │  OpenCascade │
                   │      Qt      │
                   └──────────────┘
```

---

## 📚 En İyi 10 Okunacak Dosya

### 1. `src/base/signal.h` — Thread-Safe Signal/Slot Implementasyonu
**Öğrenilecek**: `std::any`, `std::function`, `std::this_thread::get_id()`, thread mismatch handling
```cpp
// Satır 83-91: Thread context ile güvenli slot çağrısı
if (getGlobalSignalThreadHelper()) {
    auto threadContext = getGlobalSignalThreadHelper()->getCurrentThreadContext();
    auto connectThreadId = std::this_thread::get_id();
    // ...emit thread'i farklıysa slot'u doğru thread'e enqueue et
}
```

### 2. `src/base/task_manager.h` / `task_manager.cpp` — Async Task Sistemi
**Öğrenilecek**: `std::atomic`, task lifecycle, thread pool pattern
```cpp
// task_manager.cpp:28,48
std::atomic<bool> isFinished = false;
std::atomic<TaskId> taskIdSeq = {};
```

### 3. `src/app/app_module.cpp` — Mutex ile Log Koruması
**Öğrenilecek**: `std::mutex`, `std::lock_guard`, `[[maybe_unused]]`
```cpp
// Satır 230, 241
[[maybe_unused]] std::lock_guard<std::mutex> lock(m_mutexMessageLog);
```

### 4. `src/qtbackend/qt_signal_thread_helper.cpp` — Qt + Threading Köprüsü
**Öğrenilecek**: `QMetaObject::invokeMethod`, `Qt::QueuedConnection`, `thread_local`
```cpp
// Satır 17: Her thread için ayrı QObject
thread_local QObject obj;

// Satır 27: Cross-thread slot execution
QMetaObject::invokeMethod(qobject, fn, Qt::ConnectionType::QueuedConnection);
```

### 5. `src/io_occ/io_occ_caf.h` / `io_occ_caf.cpp` — OpenCascade Thread Safety
**Öğrenilecek**: Global mutex pattern, macro ile RAII lock
```cpp
// io_occ_caf.h:31,34
std::mutex& cafGlobalMutex();
#define CAF_LOCK_MUTEX(name) \
    [[maybe_unused]] std::lock_guard<std::mutex> name(Mayo::IO::Private::cafGlobalMutex());
```

### 6. `src/base/string_conv.cpp` — thread_local Buffer Optimizasyonu
**Öğrenilecek**: `thread_local` ile allocation azaltma
```cpp
// Satır 87, 94, 150
thread_local std::vector<wchar_t> utf16;
thread_local std::vector<char> utf8;
```

### 7. `src/app/widget_occ_view_controller.cpp` — Qt Input Handling
**Öğrenilecek**: Qt event loop, mouse/keyboard input, state machine
```cpp
// Satır 277-447: Input sequence matching
auto fnOccMouseBtn = [](Qt::MouseButton btn) -> Aspect_VKeyMouse { ... };
```

### 8. `src/cli/cli_export.cpp` — Atomic Task Status
**Öğrenilecek**: `std::atomic<bool>`, `std::atomic<int>` multi-threaded task tracking
```cpp
// Satır 36-47
std::atomic<bool> finished = {};
std::atomic<bool> success = {};
std::atomic<int> exportTaskCount = {};
```

### 9. `src/base/application.cpp` — Atomic ID Sequencing
**Öğrenilecek**: Thread-safe ID generation pattern
```cpp
// Satır 51
std::atomic<Document::Identifier> m_seqDocumentIdentifier = {};
```

### 10. `CMakeLists.txt` — Modern CMake Best Practices
**Öğrenilecek**: Multi-target setup, platform detection, optional dependencies, CI integration

---

## 🧵 Threading Modeli

### Genel Bakış

Mayo **tek ana thread (Qt Event Loop)** + **background worker task'ları** modeli kullanır.

```
┌─────────────────────────────────────────────────────────────┐
│                     MAIN THREAD (Qt GUI)                     │
│  ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────────────┐ │
│  │MainWnd  │  │Commands │  │Widgets  │  │QtSignalThread   │ │
│  │         │  │         │  │         │  │Helper           │ │
│  └────┬────┘  └────┬────┘  └────┬────┘  └────────┬────────┘ │
│       │            │            │                │          │
│       └────────────┴────────────┴────────────────┘          │
│                           ▲                                  │
│                           │ Qt::QueuedConnection            │
└───────────────────────────┼─────────────────────────────────┘
                            │
┌───────────────────────────┼─────────────────────────────────┐
│                    WORKER THREADS                            │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  │
│  │TaskManager  │  │  IO Tasks   │  │ OpenCascade Ops     │  │
│  │run()        │  │  Import     │  │ (cafGlobalMutex)    │  │
│  │             │  │  Export     │  │                     │  │
│  └─────────────┘  └─────────────┘  └─────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

### Threading Primitives Kullanımı

| Primitive | Kullanım Yeri | Amaç |
|-----------|--------------|------|
| `std::mutex` | `app_module.h:134`, `io_occ_caf.cpp:85` | Kritik bölge koruması |
| `std::lock_guard` | `app_module.cpp:230`, `io_occ_caf.h:34` | RAII lock |
| `std::atomic<bool>` | `task_manager.cpp:28`, `cli_export.cpp:38` | Lock-free state flags |
| `std::atomic<int>` | `task_progress.h:63`, `cli_export.cpp:47` | Lock-free counter |
| `thread_local` | `caf_utils.cpp:21`, `string_conv.cpp` | Thread-specific storage |
| `std::this_thread::get_id()` | `signal.h:85,87` | Thread identity check |
| `QMetaObject::invokeMethod` | `qt_signal_thread_helper.cpp:27` | Cross-thread Qt call |
| `Qt::QueuedConnection` | Çeşitli connect() çağrıları | Async signal delivery |

### ISignalThreadHelper Pattern

Mayo'nun özel threading pattern'i — signal/slot thread mismatch'i çözer:

```cpp
// signal.h - Interface
class ISignalThreadHelper {
public:
    virtual std::any getCurrentThreadContext() = 0;
    virtual void execInThread(const std::any& context, const std::function<void()>& fn) = 0;
};

// qt_signal_thread_helper.cpp - Qt Implementation
std::any QtSignalThreadHelper::getCurrentThreadContext() {
    thread_local QObject obj;  // Her thread'in kendi QObject'i
    return &obj;
}

void QtSignalThreadHelper::execInThread(const std::any& context, const std::function<void()>& fn) {
    auto* qobject = std::any_cast<QObject*>(context);
    QMetaObject::invokeMethod(qobject, fn, Qt::QueuedConnection);
}
```

---

## 💾 DB/Storage Modeli

Mayo bir CAD viewer olduğundan klasik DB kullanmaz. Ancak document/project management pattern'i vardır:

### Document Model

```cpp
// src/base/document.h
class Document {
    Identifier m_id;
    std::vector<DocumentTree> m_trees;
    PropertyGroup m_properties;
};

// Atomik ID sequencing (application.cpp:51)
std::atomic<Document::Identifier> m_seqDocumentIdentifier = {};
```

### File I/O Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    IO System (io_system.h/cpp)               │
│  ┌────────────────────────────────────────────────────────┐ │
│  │  Reader Registry         │  Writer Registry            │ │
│  │  ┌──────────┐           │  ┌──────────┐              │ │
│  │  │STEP      │           │  │STEP      │              │ │
│  │  │IGES      │           │  │IGES      │              │ │
│  │  │STL       │           │  │STL       │              │ │
│  │  │glTF      │           │  │glTF      │              │ │
│  │  │OBJ       │           │  │OBJ       │              │ │
│  │  │PLY       │           │  │PLY       │              │ │
│  │  │OFF       │           │  │OFF       │              │ │
│  │  │DXF       │           │  │Image     │              │ │
│  │  │Assimp*   │           │  │VRML      │              │ │
│  │  └──────────┘           │  └──────────┘              │ │
│  └────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

### Format Desteği (OpenCascade versiyonuna göre)

| Format | Read | Write | Min OCC Version |
|--------|------|-------|-----------------|
| STEP | ✅ | ✅ | 7.3.0 |
| IGES | ✅ | ✅ | 7.3.0 |
| STL | ✅ | ✅ | 7.3.0 |
| glTF | ✅ | ✅ | 7.4.0 (R), 7.5.0 (W) |
| OBJ | ✅ | ✅ | 7.4.0 (R), 7.6.0 (W) |
| VRML | ✅ | ✅ | 7.7.0 (R) |
| DXF | ✅ | ❌ | 7.3.0 |
| PLY | ✅ | ✅ | Custom |
| OFF | ✅ | ✅ | Custom |
| Image | ❌ | ✅ | 7.3.0 |
| Assimp | ✅ | ✅ | 7.5.0 (Optional) |

---

## 🎓 Hands-on Görevler (5 Adet)

### Görev 1: Signal/Slot Thread Helper Analizi (Kolay - 2 saat)

**Hedef**: Mayo'nun custom signal/slot mekanizmasını anlama

**Adımlar**:
1. `src/base/signal.h` dosyasını oku ve `ISignalThreadHelper` interface'ini analiz et
2. `src/qtbackend/qt_signal_thread_helper.cpp` Qt implementasyonunu incele
3. `src/app/main.cpp:333` satırında helper'ın nasıl set edildiğini gör
4. Kendi basit bir `ConsoleSignalThreadHelper` yaz (console app için)

**Beklenen Çıktı**:
```cpp
class ConsoleSignalThreadHelper : public ISignalThreadHelper {
public:
    std::any getCurrentThreadContext() override {
        return std::this_thread::get_id();
    }
    
    void execInThread(const std::any& context, const std::function<void()>& fn) override {
        auto targetId = std::any_cast<std::thread::id>(context);
        if (std::this_thread::get_id() == targetId) {
            fn();  // Aynı thread, direkt çağır
        } else {
            // Console app'te cross-thread desteklenmiyor, warning ver
            std::cerr << "Warning: Cross-thread signal, executing in current thread\n";
            fn();
        }
    }
};
```

---

### Görev 2: TaskManager ile Async Import (Orta - 4 saat)

**Hedef**: Mayo'nun task system'ini kullanarak async dosya import

**Adımlar**:
1. `src/base/task_manager.h` interface'ini incele
2. `src/cli/cli_export.cpp:36-47` atomic task status pattern'ini analiz et
3. Yeni bir console program yaz:
   - `TaskManager` oluştur
   - Bir STEP dosyası async import et
   - Progress callback ile ilerlemeyi göster
   - Completion callback ile sonucu yakala

**Test Komutu**:
```powershell
cd build
.\my_async_import.exe path/to/model.step
# Progress: 25% ... 50% ... 75% ... 100%
# Import completed successfully!
```

---

### Görev 3: Yeni Bir IO Format Ekleme (Zor - 8 saat)

**Hedef**: Mayo'ya custom binary format (.mayo) ekle

**Adımlar**:
1. `src/io_ply/` veya `src/io_off/` klasörünü örnek al
2. `src/io_mayo/` klasörü oluştur:
   - `io_mayo_reader.h/cpp`
   - `io_mayo_writer.h/cpp`
3. CMakeLists.txt'e ekle
4. Format: Header (magic + version) + Vertex count + Triangle count + Data

**Format Spec**:
```
[4 bytes] "MAYO"
[4 bytes] version (uint32)
[4 bytes] vertex_count
[4 bytes] triangle_count
[vertex_count * 12 bytes] vertices (float x, y, z)
[triangle_count * 12 bytes] triangles (uint32 v0, v1, v2)
```

---

### Görev 4: Mutex Profiling ile Lock Contention Analizi (Orta - 3 saat)

**Hedef**: `cafGlobalMutex()` lock süresini ölç

**Adımlar**:
1. `src/io_occ/io_occ_caf.cpp:85-88` mutex'i incele
2. Wrapper mutex class yaz:
```cpp
class ProfiledMutex {
    std::mutex m_mutex;
    std::atomic<size_t> m_lockCount{0};
    std::atomic<size_t> m_totalWaitNs{0};
public:
    void lock() {
        auto start = std::chrono::high_resolution_clock::now();
        m_mutex.lock();
        auto end = std::chrono::high_resolution_clock::now();
        m_lockCount++;
        m_totalWaitNs += std::chrono::duration_cast<std::chrono::nanoseconds>(end - start).count();
    }
    void unlock() { m_mutex.unlock(); }
    void printStats() { /* ... */ }
};
```
3. `cafGlobalMutex()` dönüşünü `ProfiledMutex&` yap
4. Birden fazla dosya import et ve lock contention'ı ölç

---

### Görev 5: Qt Widget Custom Paint (Orta - 4 saat)

**Hedef**: Mayo stilinde custom widget oluştur

**Adımlar**:
1. `src/app/button_flat.cpp:147` paint kodunu incele
2. `src/app/widget_message_indicator.h:48-49` renk tanımlarını gör
3. Yeni bir `ProgressRing` widget yaz:
   - Circular progress indicator
   - Anti-aliased QPainter kullan
   - Theme'den renk al

**Kod Taslağı**:
```cpp
class ProgressRing : public QWidget {
    Q_OBJECT
    int m_progress = 0;
public:
    void setProgress(int percent) { m_progress = percent; update(); }
protected:
    void paintEvent(QPaintEvent*) override {
        QPainter painter(this);
        painter.setRenderHint(QPainter::Antialiasing);
        // Arc çiz: startAngle = 90°, spanAngle = -360 * m_progress / 100
    }
};
```

---

## 💡 First PR Fikirleri (2 Adet)

### PR Fikri 1: `clang-format` Konfigürasyonu Ekleme

**Zorluk**: Kolay | **Etki**: Yüksek

**Neden Değerli**:
- Proje şu an `.clang-format` dosyası içermiyor
- CI'da format check yok
- Contributor'lar için tutarsız stil

**Yapılacaklar**:
1. Mevcut kod stilini analiz et
2. `.clang-format` dosyası oluştur
3. `.github/workflows/clang-format.yml` ekle
4. CONTRIBUTING.md güncelle

**Örnek PR Mesajı**:
```
feat: Add clang-format configuration and CI check

- Add .clang-format with project-consistent style
- Add GitHub Actions workflow for format validation
- Update CONTRIBUTING.md with formatting instructions

This helps maintain consistent code style across contributions.
```

---

### PR Fikri 2: `thread_local` Buffer Size Limiti

**Zorluk**: Orta | **Etki**: Orta

**Sorun**:
`string_conv.cpp` içindeki `thread_local` vector'ler sınırsız büyüyebilir:
```cpp
thread_local std::vector<wchar_t> utf16;  // Hiç shrink olmuyor
```

**Çözüm**:
```cpp
thread_local std::vector<wchar_t> utf16;
// ...
if (utf16.capacity() > 1024 * 1024) {  // 1MB üzerindeyse
    utf16.shrink_to_fit();
}
```

**Yapılacaklar**:
1. `src/base/string_conv.cpp` dosyasını analiz et
2. Capacity threshold belirle
3. `shrink_to_fit()` logic ekle
4. Benchmark yaz (memory vs performance tradeoff)

---

## 📅 Haftalık Çalışma Planı

| Gün | Süre | Aktivite |
|-----|------|----------|
| **Pazartesi** | 2h | `signal.h` ve `qt_signal_thread_helper.cpp` oku, notlar al |
| **Salı** | 2h | Görev 1'i tamamla |
| **Çarşamba** | 3h | `task_manager.h` ve threading primitive'leri incele |
| **Perşembe** | 3h | Görev 2'ye başla |
| **Cuma** | 2h | Görev 2'yi tamamla, test et |
| **Cumartesi** | 4h | `io_ply/` veya `io_off/` kod analizi, Görev 3'e başla |
| **Pazar** | 2h | PR Fikri 1 için hazırlık, `.clang-format` taslağı |

---

## 🔗 Ek Kaynaklar

- [Mayo GitHub](https://github.com/fougue/mayo)
- [OpenCascade Documentation](https://dev.opencascade.org/doc/overview/html/)
- [Qt 6 Documentation](https://doc.qt.io/qt-6/)
- [C++17 Features (cppreference)](https://en.cppreference.com/w/cpp/17)
- [std::atomic Tutorial](https://en.cppreference.com/w/cpp/atomic/atomic)
- [thread_local Best Practices](https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines#cp-thread)

---

> **Sonraki Adım**: Bu kılavuzu tamamladıktan sonra **SObjectizer** (Actor Model) kılavuzuna geç →
