#include <cstddef>
#include <cstdint>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <random>
#include <string>

int main(int argc, char* argv[]) {
    if (argc != 4) {
        std::cerr << "Usage: " << argv[0] << " <N> <seed> <file_output>\n";
        std::cerr << "Example: " << argv[0] << " 1000000 42 build/vec_1M.txt\n";
        return 1;
    }

    std::size_t n = 0;
    std::uint64_t seed = 0;
    try {
        const std::string n_arg = argv[1];
        const std::string seed_arg = argv[2];
        if (n_arg.empty() || n_arg[0] == '-' || seed_arg.empty() || seed_arg[0] == '-') {
            std::cerr << "Error: N must be positive and seed must be non-negative\n";
            return 1;
        }
        std::size_t n_pos = 0;
        std::size_t seed_pos = 0;
        const unsigned long long n_val = std::stoull(n_arg, &n_pos);
        const unsigned long long seed_val = std::stoull(seed_arg, &seed_pos);
        if (n_pos != n_arg.size() || seed_pos != seed_arg.size() || n_val == 0) {
            std::cerr << "Error: invalid N or seed\n";
            return 1;
        }
        n = static_cast<std::size_t>(n_val);
        seed = static_cast<std::uint64_t>(seed_val);
    } catch (const std::exception& e) {
        std::cerr << "Error: invalid input arguments: " << e.what() << '\n';
        return 1;
    }

    const std::string output_path = argv[3];
    std::ofstream out(output_path);
    if (!out.is_open()) {
        std::cerr << "Error: failed to open output file: " << output_path << '\n';
        return 1;
    }

    std::mt19937_64 rng(seed);
    std::uniform_real_distribution<double> dist(-10.0, 10.0);

    out << n << '\n';
    out << std::setprecision(17);

    for (std::size_t i = 0; i < n; ++i) {
        if (i > 0) {
            out << ' ';
        }
        out << dist(rng);
    }
    out << '\n';

    for (std::size_t i = 0; i < n; ++i) {
        if (i > 0) {
            out << ' ';
        }
        out << dist(rng);
    }
    out << '\n';

    if (!out) {
        std::cerr << "Error: failed to write output file: " << output_path << '\n';
        return 1;
    }

    std::cout << "Generated data successfully: N=" << n
              << ", seed=" << seed
              << ", file=" << output_path << '\n';
    return 0;
}
