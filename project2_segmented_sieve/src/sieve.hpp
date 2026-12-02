#pragma once
#include <cstdint>
#include <vector>

// Basic sieve
std::vector<std::int64_t> sieve_basic_primes(std::int64_t n);
std::int64_t sieve_basic_count(std::int64_t n);

// Segmented sieve sequential
std::vector<int> generate_base_primes(int limit);
void sieve_segment(
    int L,
    int R,
    const std::vector<int>& base_primes,
    std::vector<char>& is_prime
);

int sieve_segments_seq(
    int N,
    int segment_size,
    const std::vector<int>& base_primes,
    std::vector<int>* out_primes = nullptr
);

int segmented_sieve_seq(
    int N,
    int segment_size,
    std::vector<int>* out_primes = nullptr
);
