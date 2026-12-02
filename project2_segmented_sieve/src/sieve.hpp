#pragma once
#include <cstdint>
#include <vector>

// Basic sieve
std::vector<std::int64_t> sieve_basic_primes(std::int64_t n);
std::int64_t sieve_basic_count(std::int64_t n);

// Segmented sieve sequential
std::vector<std::int64_t> generate_base_primes(std::int64_t limit);
void sieve_segment(
    std::int64_t L,
    std::int64_t R,
    const std::vector<std::int64_t>& base_primes,
    std::vector<std::uint8_t>& is_prime
);

std::int64_t sieve_segments_seq(
    std::int64_t N,
    std::int64_t segment_size,
    const std::vector<std::int64_t>& base_primes,
    std::vector<std::int64_t>* out_primes = nullptr
);

std::int64_t segmented_sieve_seq(
    std::int64_t N,
    std::int64_t segment_size,
    std::vector<std::int64_t>* out_primes = nullptr
);
