#include "sieve.hpp"

std::vector<int> build_prime_flag(int n) {
    std::vector<int> flag;
    flag.assign(n + 1, 1);
    flag[0] = flag[1] = 0;
    for (int i = 2; i * i <= n; ++i) {
        if (!flag[i]) {
            continue;
        }
        for (int j = i * i; j <= n; j += i) {
            flag[j] = 0;
        }
    }
    return flag;
}

std::vector<int> sieve_basic_primes(int n) {
    std::vector<int> primes;
    if (n < 2) {
        return primes;
    }
    std::vector<int> flag = build_prime_flag(n);
    for (int i = 2; i <= n; ++i) {
        if (flag[i]) {
            primes.push_back(i);
        }
    }
    return primes;
}

int sieve_basic_count(int n) {
    if (n < 2) {
        return 0;
    }
    std::vector<int> flag = build_prime_flag(n);
    int count = 0;
    for (int i = 2; i <= n; ++i) {
        count += flag[i];
    }
    return count;
}
