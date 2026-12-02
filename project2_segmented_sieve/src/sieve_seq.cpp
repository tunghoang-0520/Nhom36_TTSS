#include "sieve.hpp"
#include <algorithm>  // min, max
#include <cmath>      // sqrt
#include <cstddef>
#include <stdexcept>

std::vector<std::int64_t> generate_base_primes(std::int64_t limit) {
    return sieve_basic_primes(limit);
}

void sieve_segment(
    std::int64_t L,
    std::int64_t R,
    const std::vector<std::int64_t>& base_primes,
    std::vector<std::uint8_t>& is_prime
) {
    if (L < 2 || L > R) {
        throw std::invalid_argument("sieve_segment: invalid [L, R]");
    }

    const std::int64_t length = R - L + 1;
    if (static_cast<std::uint64_t>(length) > is_prime.max_size()) {
        throw std::length_error("sieve_segment: segment exceeds flag capacity");
    }
    is_prime.assign(static_cast<std::size_t>(length), 1);

    for (std::int64_t p : base_primes) {
        if (p > R / p) {
            break;
        }

        // Work with offsets to avoid overflow when rounding up to a multiple.
        const std::int64_t first = (p - L % p) % p;
        const std::int64_t start = std::max(p * p - L, first);
        for (std::int64_t index = start; index < length; index += p) {
            is_prime[static_cast<std::size_t>(index)] = 0;
            if (p >= length - index) {
                break;
            }
        }
    }
}

std::int64_t sieve_segments_seq(
    std::int64_t N,
    std::int64_t segment_size,
    const std::vector<std::int64_t>& base_primes,
    std::vector<std::int64_t>* out_primes
) {
    if (segment_size <= 0) {
        throw std::invalid_argument("segment_size must be greater than 0");
    }

    if (out_primes != nullptr) {
        out_primes->clear();
    }

    std::vector<std::uint8_t> is_prime;
    std::int64_t count = 0;
    std::int64_t L = 2;

    while (L <= N) {
        const std::int64_t length = std::min(segment_size, N - L + 1);
        const std::int64_t R = L + (length - 1);

        sieve_segment(L, R, base_primes, is_prime);

        for (std::size_t i = 0; i < is_prime.size(); ++i) {
            if (is_prime[i] == 1) {
                ++count;

                if (out_primes != nullptr) {
                    out_primes->push_back(L + static_cast<std::int64_t>(i));
                }
            }
        }
        if (R == N) {
            break;
        }
        L = R + 1;
    }
    return count;
}

std::int64_t segmented_sieve_seq(
    std::int64_t N,
    std::int64_t segment_size,
    std::vector<std::int64_t>* out_primes
) {
    if (segment_size <= 0) {
        throw std::invalid_argument("segment_size must be greater than 0");
    }

    std::int64_t limit = 0;
    if (N >= 2) {
        limit = static_cast<std::int64_t>(std::sqrt(static_cast<long double>(N)));
        if (limit + 1 <= N / (limit + 1)) {
            ++limit;
        }
    }

    const auto base_primes = generate_base_primes(limit);
    return sieve_segments_seq(N, segment_size, base_primes, out_primes);
}
