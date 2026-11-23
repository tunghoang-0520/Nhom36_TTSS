#include "sieve.hpp"

#include <algorithm>
#include <cmath>
#include <stdexcept>

std::vector<int64_t> generate_base_primes(int64_t limit) {
    if (limit < 2) return {};

    std::vector<uint8_t> is_prime(static_cast<size_t>(limit + 1), 1);
    is_prime[0] = is_prime[1] = 0;

    for (int64_t p = 2; p * p <= limit; ++p) {
        if (is_prime[static_cast<size_t>(p)]) {
            for (int64_t m = p * p; m <= limit; m += p) {
                is_prime[static_cast<size_t>(m)] = 0;
            }
        }
    }

    std::vector<int64_t> primes;
    for (int64_t i = 2; i <= limit; ++i) {
        if (is_prime[static_cast<size_t>(i)]) primes.push_back(i);
    }
    return primes;
}

void sieve_segment(
    int64_t L,
    int64_t R,
    const std::vector<int64_t>& base_primes,
    std::vector<uint8_t>& is_prime
) {
    if (L < 2 || L > R) {
        throw std::invalid_argument("sieve_segment: invalid [L, R]");
    }

    const size_t len = static_cast<size_t>(R - L + 1);
    is_prime.assign(len, 1);
    uint8_t* buf = is_prime.data();

    for (int64_t p : base_primes) {
        const int64_t p2 = p * p;
        if (p2 > R) break;

        const int64_t start = std::max(p2, ((L + p - 1) / p) * p);
        const size_t step = static_cast<size_t>(p);
        for (size_t i = static_cast<size_t>(start - L); i < len; i += step) {
            buf[i] = 0;
        }
    }
}

int64_t segmented_sieve_seq(
    int64_t N,
    int64_t segment_size,
    std::vector<int64_t>* out_primes
) {
    if (segment_size <= 0) {
        throw std::invalid_argument("segment_size must be > 0");
    }
    if (out_primes) out_primes->clear();
    if (N < 2) return 0;

    const auto base = generate_base_primes(static_cast<int64_t>(std::sqrt(static_cast<double>(N))));
    std::vector<uint8_t> is_prime;
    is_prime.reserve(static_cast<size_t>(segment_size));

    int64_t count = 0;
    for (int64_t L = 2; L <= N; L += segment_size) {
        const int64_t R = std::min(L + segment_size - 1, N);
        sieve_segment(L, R, base, is_prime);

        if (!out_primes) {
            count += std::count(is_prime.begin(), is_prime.end(), uint8_t{1});
        } else {
            for (size_t i = 0; i < is_prime.size(); ++i) {
                if (is_prime[i]) {
                    ++count;
                    out_primes->push_back(L + static_cast<int64_t>(i));
                }
            }
        }
    }
    return count;
}