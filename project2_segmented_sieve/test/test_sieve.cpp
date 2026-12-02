#include "../src/sieve.hpp"

#include <iostream>
#include <limits>
#include <stdexcept>

namespace {

struct SmallCase {
    const char* name;
    std::int64_t n;
    std::int64_t segment_size;
    std::vector<std::int64_t> expected;
};

bool report(const char* name, bool passed) {
    std::cout << (passed ? "PASS" : "FAIL") << " | " << name << '\n';
    return passed;
}

bool check_small_case(const SmallCase& test) {
    const auto expected_count = static_cast<std::int64_t>(test.expected.size());
    const bool basic_list_matches = sieve_basic_primes(test.n) == test.expected;
    const auto basic_count = sieve_basic_count(test.n);

    std::vector<std::int64_t> segmented_primes{-1};
    const auto segmented_count = segmented_sieve_seq(test.n, test.segment_size, &segmented_primes);
    const bool segmented_list_matches = segmented_primes == test.expected;
    const auto segmented_count_only = segmented_sieve_seq(test.n, test.segment_size);

    const bool passed = basic_list_matches && segmented_list_matches &&
        basic_count == expected_count && segmented_count == expected_count &&
        segmented_count_only == expected_count;
    report(test.name, passed);
    if (!passed) {
        std::cout << "  N=" << test.n << ", segment=" << test.segment_size
                  << ", expected count=" << expected_count
                  << ", basic count=" << basic_count
                  << ", segmented count=" << segmented_count
                  << ", segmented count-only=" << segmented_count_only << '\n'
                  << "  Basic list matches: " << std::boolalpha << basic_list_matches
                  << "; segmented list matches: " << segmented_list_matches << '\n';
    }
    return passed;
}

bool check_large_count(std::int64_t n, std::int64_t segment_size, std::int64_t expected) {
    const auto basic_count = sieve_basic_count(n);
    const auto segmented_count = segmented_sieve_seq(n, segment_size);
    const bool passed = basic_count == expected && segmented_count == expected;
    std::cout << (passed ? "PASS" : "FAIL") << " | Count for N=" << n
              << ", segment=" << segment_size << ", expected=" << expected
              << ", basic=" << basic_count << ", segmented=" << segmented_count << '\n';
    return passed;
}

template <typename ExpectedException, typename Operation>
bool throws_expected(Operation operation) {
    try {
        operation();
    } catch (const ExpectedException&) {
        return true;
    }
    return false;
}

bool segment_crosses_int32_limit() {
    // 2^31 - 1 is prime. The next three integers are divisible by 2 or 3.
    const auto last_int32 = std::numeric_limits<std::int32_t>::max();
    const auto base_primes = generate_base_primes(46'340);
    std::vector<std::uint8_t> flags;
    sieve_segment(last_int32, static_cast<std::int64_t>(last_int32) + 3, base_primes, flags);
    return flags == std::vector<std::uint8_t>{1, 0, 0, 0};
}

}  // namespace

int main() {
    const SmallCase small_cases[] = {
        {"Negative N", -5, 4, {}},
        {"Zero", 0, 4, {}},
        {"One", 1, 4, {}},
        {"First prime in a one-element segment", 2, 1, {2}},
        {"Perfect square at the upper bound", 49, 8, {2, 3, 5, 7, 11, 13, 17, 19,
                                                      23, 29, 31, 37, 41, 43, 47}},
        {"Short final segment and primes on segment edges", 23, 5, {2, 3, 5, 7, 11, 13, 17, 19, 23}},
        {"Exactly full final segment", 13, 4, {2, 3, 5, 7, 11, 13}},
    };

    int passed = 0;
    int total = 0;
    for (const auto& test : small_cases) {
        passed += check_small_case(test);
        ++total;
    }

    passed += check_large_count(1'000'000, 32'768, 78'498);
    passed += check_large_count(10'000'000, 65'536, 664'579);
    total += 2;

    passed += report("Segment crosses the 32-bit boundary", segment_crosses_int32_limit());
    passed += report("Zero segment size is rejected", throws_expected<std::invalid_argument>([] {
        segmented_sieve_seq(30, 0);
    }));
    passed += report("Negative segment size is rejected", throws_expected<std::invalid_argument>([] {
        segmented_sieve_seq(30, -1);
    }));
    total += 3;

    constexpr auto max_n = std::numeric_limits<std::int64_t>::max();
    passed += report("Basic count rejects INT64_MAX", throws_expected<std::length_error>([] {
        sieve_basic_count(max_n);
    }));
    passed += report("Basic prime list rejects INT64_MAX", throws_expected<std::length_error>([] {
        sieve_basic_primes(max_n);
    }));
    total += 2;

    std::cout << passed << '/' << total << " cases passed\n";
    return passed == total ? 0 : 1;
}
