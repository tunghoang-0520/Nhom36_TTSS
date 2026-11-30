#include "sieve.hpp"
#include <algorithm>  // min, max
#include <cmath>      // sqrt
#include <stdexcept>  // invalid_argument

std::vector<int> generate_base_primes(int limit) {
    return sieve_basic_primes(limit);
}

void sieve_segment(
    int L,
    int R,
    const std::vector<int>& base_primes,
    std::vector<char>& is_prime
) {
    if (L < 2 || L > R) {
        throw std::invalid_argument("sieve_segment: invalid [L, R]");
    }

    int length = R - L + 1;
    is_prime.assign(length, 1); // array of length elements filled with 1s

    for (int p : base_primes) {
        long long square = 1LL * p * p;
        if (square > R) {
            break;
        }

        long long first_multiple = ((1LL * L + p - 1) / p) * p;
        long long start = std::max(square, first_multiple);

        for (long long number = start; number <= R; number += p) {
            int index = static_cast<int>(number - L);
            is_prime[index] = 0;
        }
    }
}

int sieve_segments_seq(
    int N,
    int segment_size,
    const std::vector<int>& base_primes,
    std::vector<int>* out_primes
) {
    if (segment_size <= 0) {
        throw std::invalid_argument("segment_size must be greater than 0");
    }

    if (out_primes != nullptr) {
        out_primes->clear();
    }

    std::vector<char> is_prime;
    int count = 0;
    int L = 2;

    while (L <= N) {
        int length = std::min(segment_size, N - L + 1);
        int R = L + (length - 1);

        sieve_segment(L, R, base_primes, is_prime);

        for (int i = 0; i < length; ++i) {
            if (is_prime[i] == 1) {
                ++count;

                if (out_primes != nullptr) {
                    out_primes->push_back(L + i);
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

int segmented_sieve_seq(
    int N,
    int segment_size,
    std::vector<int>* out_primes
) {
    if (segment_size <= 0) {
        throw std::invalid_argument("segment_size must be greater than 0");
    }

    int limit = 0;
    if (N >= 2) {
        limit = static_cast<int>(std::sqrt(N));
    }

    std::vector<int> base_primes = generate_base_primes(limit);
    return sieve_segments_seq(N, segment_size, base_primes, out_primes);
}
