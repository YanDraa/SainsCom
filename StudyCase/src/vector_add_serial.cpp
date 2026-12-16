/* Studi Kasus Penjumlahan Vektor - Serial C++ (Slide 7 & Slide 15)
 * Kompilasi : g++ -O2 vector_add_serial.cpp -o vector_add_serial
 * Jalankan  : ./vector_add_serial
 */
#include <cstdio>
#include <iostream>
#include <vector>
#include <chrono>
using namespace std;
using namespace chrono;

int main() {
    const int sizes[] = {8, 1000, 10000, 100000, 1000000, 10000000};
    const int repeats = 5;

    for (int N : sizes) {
        vector<int> A(N), B(N), C(N);
        if (N == 8) {
            int a8[8] = {10,20,30,40,50,60,70,80}, b8[8] = {1,2,3,4,5,6,7,8};
            for (int i = 0; i < 8; i++) { A[i] = a8[i]; B[i] = b8[i]; }
        } else {
            for (int i = 0; i < N; i++) { A[i] = (i % 1000) * 10; B[i] = (i % 100) + 1; }
        }

        // Warm-up
        for (int i = 0; i < N; i++) C[i] = A[i] + B[i];

        double total_ms = 0.0;
        bool valid = true;
        for (int r = 0; r < repeats; r++) {
            auto start = high_resolution_clock::now();
            for (int i = 0; i < N; i++) C[i] = A[i] + B[i];
            auto finish = high_resolution_clock::now();
            total_ms += duration<double, milli>(finish - start).count();

            for (int i = 0; i < N; i++) {
                if (C[i] != A[i] + B[i]) { valid = false; break; }
            }
        }
        printf("SERIAL | N=%8d | Waktu=%.4f ms | %s\n",
               N, total_ms / repeats, valid ? "HASIL VALID" : "HASIL TIDAK VALID");
    }
    return 0;
}
