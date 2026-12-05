#include "sieve.hpp"

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <stdexcept>

#include <omp.h>

std::int64_t sieve_segments_omp(
    std::int64_t N,
    std::int64_t segment_size,
    const std::vector<std::int64_t>& base_primes,
    int num_threads,
    std::vector<std::int64_t>* out_primes
) {
    if (segment_size <= 0) {
        throw std::invalid_argument("sieve_omp: segment_size must be greater than 0");
    }
    if (out_primes != nullptr) {
        out_primes->clear();
    }
    if (N < 2) {
        return 0;
    }
    if (num_threads <= 0) {
        num_threads = omp_get_max_threads();
    }

    const std::int64_t total_numbers = N - 1;
    const std::int64_t num_segments = (total_numbers - 1) / segment_size + 1;

    std::vector<std::vector<std::int64_t>> seg_primes;
    if (out_primes != nullptr) {
        seg_primes.resize(static_cast<std::size_t>(num_segments));
    }

    std::int64_t count = 0;
    #pragma omp parallel num_threads(num_threads) reduction(+:count)
    {
        std::vector<std::uint8_t> is_prime;
        #ifdef SIEVE_BENCHMARK_RUNTIME_SCHEDULE
        #pragma omp for schedule(runtime)
        #else
        #pragma omp for schedule(dynamic)
        #endif
        for (std::int64_t s = 0; s < num_segments; ++s) {
            const std::int64_t L = 2 + s * segment_size;
            const std::int64_t length = std::min(segment_size, N - L + 1);
            const std::int64_t R = L + (length - 1);

            sieve_segment(L, R, base_primes, is_prime);

            for (std::size_t i = 0; i < is_prime.size(); ++i) {
                if (is_prime[i] == 1) {
                    ++count;
                    if (out_primes != nullptr) {
                        seg_primes[static_cast<std::size_t>(s)].push_back(
                            L + static_cast<std::int64_t>(i)
                        );
                    }
                }
            }
        }
    }

    if (out_primes != nullptr) {
        out_primes->reserve(static_cast<std::size_t>(count));
        for (const auto& primes : seg_primes) {
            out_primes->insert(out_primes->end(), primes.begin(), primes.end());
        }
    }
    return count;
}

std::int64_t segmented_sieve_omp(
    std::int64_t N,
    std::int64_t segment_size,
    int num_threads,
    std::vector<std::int64_t>* out_primes
) {
    if (segment_size <= 0) {
        throw std::invalid_argument("sieve_omp: segment_size must be greater than 0");
    }

    std::int64_t limit = 0;
    if (N >= 2) {
        limit = static_cast<std::int64_t>(std::sqrt(static_cast<long double>(N)));
        if (limit + 1 <= N / (limit + 1)) {
            ++limit;
        }
    }

    const auto base_primes = generate_base_primes(limit);
    return sieve_segments_omp(N, segment_size, base_primes, num_threads, out_primes);
}
