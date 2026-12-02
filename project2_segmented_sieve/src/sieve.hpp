#pragma once
#include <cstdint>
#include <vector>

// Sàng cơ sở
std::vector<std::int64_t> sieve_basic_primes(std::int64_t n);
std::int64_t sieve_basic_count(std::int64_t n);

// Sàng phân đoạn tuần tự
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

// Sàng phân đoạn song song
std::int64_t sieve_segments_omp(
    std::int64_t N,
    std::int64_t segment_size,
    const std::vector<std::int64_t>& base_primes,
    int num_threads,
    std::vector<std::int64_t>* out_primes = nullptr
);

std::int64_t segmented_sieve_omp(
    std::int64_t N,
    std::int64_t segment_size,
    int num_threads,
    std::vector<std::int64_t>* out_primes = nullptr
);

