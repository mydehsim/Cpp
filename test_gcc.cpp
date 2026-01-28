#include <iostream>
#include <vector>
#include <thread>

int main() {
    std::cout << "✅ GCC C++17 çalışıyor!" << std::endl;
    std::cout << "Thread sayısı: " << std::thread::hardware_concurrency() << std::endl;
    
    std::vector<int> v = {1, 2, 3, 4, 5};
    std::cout << "Vector test: ";
    for (const auto& x : v) {
        std::cout << x << " ";
    }
    std::cout << std::endl;
    
    return 0;
}
