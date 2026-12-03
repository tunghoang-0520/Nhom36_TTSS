#include "../src/sieve.hpp"

#include <charconv>
#include <chrono>
#include <iomanip>
#include <iostream>
#include <stdexcept>
#include <string_view>

namespace {

constexpr auto usage = "Usage: benchmark_sieve basic N | segmented_seq N segment_size | "
                       "segmented_omp N segment_size num_threads";

template <typename Integer>
Integer read_positive(std::string_view text) {
    Integer value = 0;
    const auto end = text.data() + text.size();
    const auto result = std::from_chars(text.data(), end, value);
    if (result.ec != std::errc{} || result.ptr != end || value <= 0) {
        throw std::invalid_argument("N, segment size, and thread count must be positive integers");
    }
    return value;
}

}  // namespace

int main(int argc, char* argv[]) {
    using Clock = std::chrono::steady_clock;
    using Milliseconds = std::chrono::duration<double, std::milli>;

    const auto start = Clock::now();
    try {
        if (argc < 3) {
            throw std::invalid_argument(usage);
        }

        const std::string_view variant = argv[1];
        const bool basic = variant == "basic" && argc == 3;
        const bool sequential = variant == "segmented_seq" && argc == 4;
        const bool parallel = variant == "segmented_omp" && argc == 5;
        if (!basic && !sequential && !parallel) {
            throw std::invalid_argument(usage);
        }

        const auto n = read_positive<std::int64_t>(argv[2]);
        const auto segment_size = basic ? 0 : read_positive<std::int64_t>(argv[3]);
        const int num_threads = parallel ? read_positive<int>(argv[4]) : 1;
        const auto ready = Clock::now();
        std::int64_t prime_count = 0;
        if (basic) {
            prime_count = sieve_basic_count(n);
        } else if (sequential) {
            prime_count = segmented_sieve_seq(n, segment_size);
        } else {
            prime_count = segmented_sieve_omp(n, segment_size, num_threads);
        }
        const auto end = Clock::now();

        // Argument parsing is setup. Allocation and base-prime generation are part of compute.
        // There is no input file, and writing the result is outside the measured interval.
        std::cout << prime_count << ',' << std::fixed << std::setprecision(6)
                  << Milliseconds(ready - start).count() << ','
                  << Milliseconds(end - ready).count() << ",0,"
                  << Milliseconds(end - start).count() << '\n';
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
}
