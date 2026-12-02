#include "sieve.hpp"
#include <stdexcept>

namespace {
std::vector<std::uint8_t> build_prime_flag(std::int64_t n) {
    std::vector<std::uint8_t> flag;
    if (n < 2) {
        return flag;
    }
    if (static_cast<std::uint64_t>(n) >= flag.max_size()) {
        throw std::length_error("Basic sieve exceeds flag capacity");
    }
    flag.assign(n + 1, 1);
    flag[0] = flag[1] = 0;
    for (std::int64_t i = 2; i <= n / i; ++i) {
        if (!flag[i]) {
            continue;
        }
        for (std::int64_t j = i * i; j <= n; j += i) {
            flag[j] = 0;
            if (j > n - i) {
                break;
            }
        }
    }
    return flag;
}
}  // namespace

std::vector<std::int64_t> sieve_basic_primes(std::int64_t n) {
    std::vector<std::int64_t> primes;
    std::vector<std::uint8_t> flag = build_prime_flag(n);
    for (std::int64_t i = 2; i <= n; ++i) {
        if (flag[i]) {
            primes.push_back(i);
        }
    }
    return primes;
}

std::int64_t sieve_basic_count(std::int64_t n) {
    if (n < 2) {
        return 0;
    }
    std::vector<std::uint8_t> flag = build_prime_flag(n);
    std::int64_t count = 0;
    for (std::int64_t i = 2; i <= n; ++i) {
        count += flag[i];
    }
    return count;
}
