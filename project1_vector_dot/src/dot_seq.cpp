#include "dot.hpp"

#include <cstddef>
#include <stdexcept>

double dot_seq(
    const std::vector<double>& a,
    const std::vector<double>& b
) {
    if (a.size() != b.size()) {
        throw std::invalid_argument("dot_seq: vectors must have the same size");
    }
    const std::size_t n = a.size();
    double sum = 0.0;
    for (std::size_t i = 0; i < n; ++i) {
        sum += a[i] * b[i];
    }
    return sum;
}
