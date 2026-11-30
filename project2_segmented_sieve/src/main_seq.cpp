#include "sieve.hpp"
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
        int N = 10000000;
        int segment_size = 32768;

        if (argc >= 2) {
            N = stoi(argv[1]);
        }
        if (argc >= 3) {
            segment_size = stoi(argv[2]);
        }

        int count = segmented_sieve_seq(N, segment_size);
        printf("N=%d seg=%d count=%d\n", N, segment_size, count);

        return 0;
    } catch (const exception& error) {
        fprintf(stderr, "Error: %s\n", error.what());
        return 1;
    }
}
