/* Studi Kasus Penjumlahan Vektor - OpenMP C++ (Slide 9 & Slide 15)
 * Kompilasi : g++ -O2 -fopenmp vector_add_openmp.cpp -o vector_add_openmp
 * Jalankan  : ./vector_add_openmp
 */
#include <cstdio>
#include <iostream>
#include <vector>
#include <omp.h>
using namespace std;

int main() {
    const int sizes[] = {8, 1000, 10000, 100000, 1000000, 10000000};
    const int repeats = 5;
    int threads = omp_get_max_threads();
    omp_set_num_threads(threads);

    for (int N : sizes) {
        vector<int> A(N), B(N), C(N);
        if (N == 8) {
            int a8[8] = {10,20,30,40,50,60,70,80}, b8[8] = {1,2,3,4,5,6,7,8};
            for (int i = 0; i < 8; i++) { A[i] = a8[i]; B[i] = b8[i]; }
        } else {
            for (int i = 0; i < N; i++) { A[i] = (i % 1000) * 10; B[i] = (i % 100) + 1; }
        }

        // Warm-up thread pool
        #pragma omp parallel for
        for (int i = 0; i < N; i++) C[i] = A[i] + B[i];

        double total_ms = 0.0;
        bool valid = true;
        for (int r = 0; r < repeats; r++) {
            double start = omp_get_wtime();
            #pragma omp parallel for
            for (int i = 0; i < N; i++) C[i] = A[i] + B[i];
            double finish = omp_get_wtime();
            total_ms += (finish - start) * 1000.0;

            for (int i = 0; i < N; i++) {
                if (C[i] != A[i] + B[i]) { valid = false; break; }
            }
        }
        printf("OPENMP | N=%8d | Threads=%d | Waktu=%.4f ms | %s\n",
               N, threads, total_ms / repeats, valid ? "HASIL VALID" : "HASIL TIDAK VALID");
    }
    return 0;
}
