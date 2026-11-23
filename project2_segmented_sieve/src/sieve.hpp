#pragma once 

#include <cstdint>
#include <vector> 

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