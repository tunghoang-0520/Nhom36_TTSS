#include "dot.hpp"

#include <cstdint>
#include <stdexcept>

#include <omp.h>

double dot_omp(
    const std::vector<double>& a, 
    const std::vector<double>& b, int num_threads
) {
    if (a.size() != b.size()) {
        throw std::invalid_argument("dot_omp: vectors must have the same size");
    }
    if (num_threads <= 0) {
        num_threads = omp_get_max_threads();
    }
    std::size_t n = a.size();
    double sum = 0;
    #pragma omp parallel for num_threads(num_threads) schedule(static) reduction(+:sum)
    for (std::size_t i = 0; i < n; ++i) {
        sum += a[i] * b[i];
    }
    return sum;
}
