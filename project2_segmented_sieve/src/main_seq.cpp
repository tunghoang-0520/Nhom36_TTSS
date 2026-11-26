#include "sieve.hpp"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <iomanip>
#include <iostream>
#include <vector>

int main(int argc, char* argv[]) {
    const int64_t N = (argc >= 2) ? std::stoll(argv[1]) : 10000000;
    const int64_t seg = (argc >= 3) ? std::stoll(argv[2]) : 32768;

    using Clock = std::chrono::steady_clock;
    const auto t0 = Clock::now();

    int64_t count = 0;
    double base_ms = 0.0;
    double sieve_ms = 0.0;

    if (N >= 2) {
        const auto base = generate_base_primes(static_cast<int64_t>(std::sqrt(static_cast<double>(N))));
        const auto t1 = Clock::now();

        std::vector<uint8_t> is_prime;
        is_prime.reserve(static_cast<size_t>(seg));
        for (int64_t L = 2; L <= N; L += seg) {
            const int64_t R = std::min(L + seg - 1, N);
            sieve_segment(L, R, base, is_prime);
            count += std::count(is_prime.begin(), is_prime.end(), uint8_t{1});
        }
        const auto t2 = Clock::now();

        base_ms = std::chrono::duration<double, std::milli>(t1 - t0).count();
        sieve_ms = std::chrono::duration<double, std::milli>(t2 - t1).count();
    }

    std::cout << std::fixed << std::setprecision(3)
              << "N=" << N << " seg=" << seg << " count=" << count
              << " base_ms=" << base_ms << " sieve_ms=" << sieve_ms
              << " total_ms=" << (base_ms + sieve_ms) << "\n";
    return 0;
}
