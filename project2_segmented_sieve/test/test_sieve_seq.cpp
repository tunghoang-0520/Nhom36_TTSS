#include "../src/sieve.hpp"

#include <cassert>
#include <iostream>
#include <stdexcept>

int main() {
    std::vector<int> out;

    // Các giá trị nhỏ và việc xóa danh sách kết quả cũ.
    assert(segmented_sieve_seq(-5, 16, &out) == 0 && out.empty());
    assert(segmented_sieve_seq(0, 16, &out) == 0 && out.empty());
    assert(segmented_sieve_seq(1, 16, &out) == 0 && out.empty());
    assert(segmented_sieve_seq(2, 16, &out) == 1);
    assert(out == std::vector<int>{2});
    assert(segmented_sieve_seq(1, 16, &out) == 0 && out.empty());

    std::vector<int> expected_30 = {2, 3, 5, 7, 11, 13, 17, 19, 23, 29};
    for (int segment_size : {1, 2, 3, 7, 10, 29, 100}) {
        assert(segmented_sieve_seq(30, segment_size, &out) == 10);
        assert(out == expected_30);
        assert(segmented_sieve_seq(30, segment_size) == 10);
    }

    assert(segmented_sieve_seq(25, 4, &out) == 9);
    assert(segmented_sieve_seq(49, 10, &out) == 15);
    assert(segmented_sieve_seq(121, 16, &out) == 30);
    assert(segmented_sieve_seq(1000000, 32768) == 78498);
    assert(segmented_sieve_seq(10000000, 65536) == 664579);

    // Đối chiếu kết quả với phần basic của TV2.
    for (int N = 0; N <= 200; ++N) {
        std::vector<int> expected = sieve_basic_primes(N);

        for (int segment_size : {1, 7, 32, 300}) {
            int count = segmented_sieve_seq(N, segment_size, &out);
            assert(out == expected);
            assert(count == sieve_basic_count(N));
        }
    }

    assert(generate_base_primes(10) == sieve_basic_primes(10));

    // Kích thước đoạn không hợp lệ phải báo lỗi.
    for (int segment_size : {0, -1}) {
        bool caught = false;
        try {
            segmented_sieve_seq(100, segment_size);
        } catch (const std::invalid_argument&) {
            caught = true;
        }
        assert(caught);
    }

    // Kiểm tra phép tính gần giới hạn int mà chỉ sàng một đoạn nhỏ.
    int largest = 2147483647;
    std::vector<int> base_primes = generate_base_primes(46340);
    std::vector<char> flags;
    sieve_segment(largest - 100, largest, base_primes, flags);

    for (int i = 0; i <= 100; ++i) {
        int number = largest - 100 + i;
        bool expected = true;

        for (int p : base_primes) {
            if (1LL * p * p > number) {
                break;
            }
            if (number % p == 0) {
                expected = false;
                break;
            }
        }

        assert((flags[i] == 1) == expected);
    }

    // Segment lớn hơn N không được gây tràn khi tính đầu phải.
    assert(segmented_sieve_seq(30, largest, &out) == 10);
    assert(out == expected_30);

    std::cout << "All segmented sieve tests PASSED!\n";
    return 0;
}
