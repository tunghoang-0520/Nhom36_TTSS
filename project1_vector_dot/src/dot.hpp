#pragma once

#include <vector>

double dot_seq(const std::vector<double>& a, const std::vector<double>& b);

double dot_omp(const std::vector<double>& a, const std::vector<double>& b, int num_threads);
