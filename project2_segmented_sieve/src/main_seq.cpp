#include "sieve.hpp"
#include <cinttypes>
#include <cstdio>
#include <string>
#include <exception>

int main(int argc, char* argv[]) {
    using namespace std;

    if (argc > 3) {
        fprintf(stderr, "Usage: sieve_seq [N] [segment_size]\n");
        return 1;
    }

    try {
        std::int64_t N = 10000000;
        std::int64_t segment_size = 32768;

        if (argc >= 2) {
            N = stoll(argv[1]);
        }
        if (argc >= 3) {
            segment_size = stoll(argv[2]);
        }

        const std::int64_t count = segmented_sieve_seq(N, segment_size);
        printf("N=%" PRId64 " seg=%" PRId64 " count=%" PRId64 "\n", N, segment_size, count);

        return 0;
    } catch (const exception& error) {
        fprintf(stderr, "Error: %s\n", error.what());
        return 1;
    }
}
