#include "dot.hpp"

#include <chrono>
#include <cstddef>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <string>
#include <vector>

bool read_input(
    const std::string& path,
    std::vector<double>& a,
    std::vector<double>& b
) {
    std::ifstream in(path);
    long long n_raw = 0;
    if (!in || !(in >> n_raw) || n_raw <= 0) {
        return false;
    }

    const std::size_t n = static_cast<std::size_t>(n_raw);
    a.resize(n);
    b.resize(n);

    for (std::size_t i = 0; i < n; ++i) {
        if (!(in >> a[i])) {
            return false;
        }
    }
    for (std::size_t i = 0; i < n; ++i) {
        if (!(in >> b[i])) {
            return false;
        }
    }
    return true;
}

int main(int argc, char* argv[]) {
#ifdef _OPENMP
    if (argc != 3) {
        std::cerr << "Usage: " << argv[0] << " <file_input> <num_threads>\n";
        return 1;
    }
    int num_threads = 0;
    try {
        const std::string arg = argv[2];
        std::size_t pos = 0;
        num_threads = std::stoi(arg, &pos);
        if (pos != arg.size()) {
            num_threads = 0;
        }
    } catch (...) {
        num_threads = 0;
    }
    if (num_threads <= 0) {
        std::cerr << "Error: num_threads must be a positive integer\n";
        return 1;
    }
#else
    if (argc != 2) {
        std::cerr << "Usage: " << argv[0] << " <file_input>\n";
        return 1;
    }
#endif

    using Clock = std::chrono::steady_clock;
    std::vector<double> a;
    std::vector<double> b;

    const auto t0 = Clock::now();
    if (!read_input(argv[1], a, b)) {
        std::cerr << "Error: failed to read input file: " << argv[1] << '\n';
        return 1;
    }
    const auto t1 = Clock::now();

#ifdef _OPENMP
    const double result = dot_omp(a, b, num_threads);
#else
    const double result = dot_seq(a, b);
#endif
    const auto t2 = Clock::now();

    const double io_ms = std::chrono::duration<double, std::milli>(t1 - t0).count();
    const double time_ms = std::chrono::duration<double, std::milli>(t2 - t1).count();
    const double total_ms = std::chrono::duration<double, std::milli>(t2 - t0).count();

    std::cout << std::fixed << std::setprecision(9)
              << "ket_qua = " << result << '\n'
              << std::setprecision(3)
              << "time_ms = " << time_ms << '\n'
              << "io_ms = " << io_ms << '\n'
              << "total_ms = " << total_ms << '\n';
    return 0;
}
