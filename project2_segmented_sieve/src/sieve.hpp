#pragma once

#include <cstdint>
#include <vector>

// Basic sieve (TV2)
std::vector<int> sieve_basic_primes(int n);
int sieve_basic_count(int n);

// Segmented sieve sequential (TV3)
std::vector<int64_t> generate_base_primes(int64_t limit);

void sieve_segment(
    int64_t L,
    int64_t R,
    const std::vector<int64_t>& base_primes,
    std::vector<uint8_t>& is_prime
);

int64_t segmented_sieve_seq(
    int64_t N,
    int64_t segment_size,
    std::vector<int64_t>* out_primes = nullptr
);