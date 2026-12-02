#include "sieve.hpp"

#include <chrono>
#include <cinttypes>
#include <cstdio>
#include <exception>
#include <string>

#include <omp.h>

int main(int argc, char* argv[]) {
    if (argc > 4) {
        std::fprintf(stderr, "Usage: %s [N] [segment_size] [num_threads]\n", argv[0]);
        return 1;
    }

    try {
        std::int64_t N = 10000000;
        std::int64_t segment_size = 32768;
        int num_threads = omp_get_max_threads();

        if (argc >= 2) {
            N = std::stoll(argv[1]);
        }
        if (argc >= 3) {
            segment_size = std::stoll(argv[2]);
        }
        if (argc >= 4) {
            num_threads = std::stoi(argv[3]);
            if (num_threads <= 0) {
                std::fprintf(stderr, "Error: num_threads must be greater than 0\n");
                return 1;
            }
        }

        using Clock = std::chrono::steady_clock;
        const auto t0 = Clock::now();
        const std::int64_t count = segmented_sieve_omp(N, segment_size, num_threads);
        const auto t1 = Clock::now();
        const double time_ms = std::chrono::duration<double, std::milli>(t1 - t0).count();

        std::printf(
            "N=%" PRId64 " seg=%" PRId64 " threads=%d count=%" PRId64 " time_ms=%.3f\n",
            N, segment_size, num_threads, count, time_ms
        );
        return 0;
    } catch (const std::exception& error) {
        std::fprintf(stderr, "Error: %s\n", error.what());
        return 1;
    }
}
