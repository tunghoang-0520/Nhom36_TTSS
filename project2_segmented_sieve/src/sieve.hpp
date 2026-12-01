#pragma once
#include <vector>

// Basic sieve
std::vector<int> sieve_basic_primes(int n);
int sieve_basic_count(int n);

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
