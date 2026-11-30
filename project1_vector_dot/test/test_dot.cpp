#include "../src/dot.hpp"

#include <cmath>
#include <exception>
#include <iomanip>
#include <iostream>
#include <stdexcept>
#include <string>

const double tolerance = 1e-6;

struct TestCase {
    const char* name;
    std::vector<double> a;
    std::vector<double> b;
    std::vector<int> threads;
    double expected;
    bool expects_invalid_argument = false;
};

bool check(const TestCase& test, int threads) {
    const std::string function = threads == 0
        ? "dot_seq"
        : "dot_omp (threads=" + std::to_string(threads) + ")";
    bool passed = false;
    std::cout << test.name << " | " << function << " | expected: ";
    if (test.expects_invalid_argument) {
        std::cout << "std::invalid_argument";
    } else {
        std::cout << test.expected;
    }
    std::cout << " | actual: ";

    try {
        const double actual = threads == 0
            ? dot_seq(test.a, test.b)
            : dot_omp(test.a, test.b, threads);
        std::cout << actual;
        passed = !test.expects_invalid_argument
            && std::abs(actual - test.expected) <= tolerance;
    } catch (const std::invalid_argument& error) {
        std::cout << "std::invalid_argument (" << error.what() << ')';
        passed = test.expects_invalid_argument;
    } catch (const std::exception& error) {
        std::cout << "unexpected exception (" << error.what() << ')';
    } catch (...) {
        std::cout << "unknown exception";
    }

    std::cout << (passed ? " | PASS\n" : " | FAIL\n");
    return passed;
}

int main() {
    const TestCase tests[] = {
        {"01 Single element", {3}, {4}, {1}, 12},
        {"02 Zero vector", {0, 0, 0}, {2, -3, 5}, {2}, 0},
        {"03 Signed and fractional values", {1.5, -2}, {2, 4}, {2}, -5},
        {"04 Uneven work split", {1, -2, 3, 1, 4}, {2, 3, -1, 7, 5}, {3}, 20},
        {"05 Different lengths", {1, 2}, {3}, {2}, 0, true},
        {"06 Varying thread counts", {2, -3}, {4, 5}, {1, 2, 4}, -7},
        {"07 Floating-point rounding", {0.1, 0.2}, {0.2, 0.1}, {2}, 0.04},
    };

    int passed = 0;
    int total = 0;
    std::cout << std::setprecision(17);
    for (const auto& test : tests) {
        passed += check(test, 0);
        ++total;
        for (int threads : test.threads) {
            passed += check(test, threads);
            ++total;
        }
    }
    std::cout << passed << '/' << total << " checks passed\n";
    return passed == total ? 0 : 1;
}
