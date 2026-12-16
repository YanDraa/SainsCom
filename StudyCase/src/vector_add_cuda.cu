/* Studi Kasus Penjumlahan Vektor - CUDA (Slide 12, 13, 15, 16)
 * Kompilasi : nvcc -O2 vector_add_cuda.cu -o vector_add_cuda
 * Jalankan  : ./vector_add_cuda
 */
#include <cstdio>
#include <iostream>
#include <vector>
#include <chrono>
#include <cuda_runtime.h>
using namespace std;
using namespace chrono;

__global__ void vectorAdd(const int *A, const int *B, int *C, int N) {
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < N) C[i] = A[i] + B[i];
}

int main() {
    const int sizes[] = {8, 1000, 10000, 100000, 1000000, 10000000};
    const int repeats = 5, tpb = 256;

    cudaEvent_t ev0, ev1, ev2, ev3;
    cudaEventCreate(&ev0); cudaEventCreate(&ev1);
    cudaEventCreate(&ev2); cudaEventCreate(&ev3);

    for (int N : sizes) {
        size_t bytes = (size_t)N * sizeof(int);
        vector<int> A(N), B(N), C(N);
        if (N == 8) {
            int a8[8] = {10,20,30,40,50,60,70,80}, b8[8] = {1,2,3,4,5,6,7,8};
            for (int i = 0; i < 8; i++) { A[i] = a8[i]; B[i] = b8[i]; }
        } else {
            for (int i = 0; i < N; i++) { A[i] = (i % 1000) * 10; B[i] = (i % 100) + 1; }
        }
        int bpg = (N + tpb - 1) / tpb;

        // Warm-up context CUDA
        int *d_A, *d_B, *d_C;
        if (cudaMalloc(&d_A, bytes) != cudaSuccess ||
            cudaMalloc(&d_B, bytes) != cudaSuccess ||
            cudaMalloc(&d_C, bytes) != cudaSuccess) {
            cerr << "Gagal cudaMalloc\n"; return 1;
        }
        vectorAdd<<<bpg, tpb>>>(d_A, d_B, d_C, N);
        cudaDeviceSynchronize();
        cudaFree(d_A); cudaFree(d_B); cudaFree(d_C);

        double sum_alloc = 0, sum_h2d = 0, sum_kern = 0, sum_d2h = 0, sum_tot = 0;
        bool valid = true;

        for (int r = 0; r < repeats; r++) {
            auto t_tot0 = high_resolution_clock::now();
            auto t_al0 = high_resolution_clock::now();
            cudaMalloc(&d_A, bytes); cudaMalloc(&d_B, bytes); cudaMalloc(&d_C, bytes);
            auto t_al1 = high_resolution_clock::now();

            cudaEventRecord(ev0);
            cudaMemcpy(d_A, A.data(), bytes, cudaMemcpyHostToDevice);
            cudaMemcpy(d_B, B.data(), bytes, cudaMemcpyHostToDevice);
            cudaEventRecord(ev1);

            vectorAdd<<<bpg, tpb>>>(d_A, d_B, d_C, N);
            if (cudaGetLastError() != cudaSuccess) { cerr << "Kernel error\n"; return 1; }
            cudaEventRecord(ev2);

            cudaMemcpy(C.data(), d_C, bytes, cudaMemcpyDeviceToHost);
            cudaEventRecord(ev3);
            cudaEventSynchronize(ev3);

            cudaFree(d_A); cudaFree(d_B); cudaFree(d_C);
            auto t_tot1 = high_resolution_clock::now();

            float h2d_ms = 0, kern_ms = 0, d2h_ms = 0;
            cudaEventElapsedTime(&h2d_ms, ev0, ev1);
            cudaEventElapsedTime(&kern_ms, ev1, ev2);
            cudaEventElapsedTime(&d2h_ms, ev2, ev3);

            sum_alloc += duration<double, milli>(t_al1 - t_al0).count();
            sum_h2d += h2d_ms; sum_kern += kern_ms; sum_d2h += d2h_ms;
            sum_tot += duration<double, milli>(t_tot1 - t_tot0).count();

            for (int i = 0; i < N; i++) {
                if (C[i] != A[i] + B[i]) { valid = false; break; }
            }
        }
        printf("CUDA   | N=%8d | Alloc=%.4f ms | H2D=%.4f ms | Kernel=%.4f ms | D2H=%.4f ms | Total=%.4f ms | %s\n",
               N, sum_alloc/repeats, sum_h2d/repeats, sum_kern/repeats, sum_d2h/repeats, sum_tot/repeats,
               valid ? "HASIL VALID" : "HASIL TIDAK VALID");
    }

    cudaEventDestroy(ev0); cudaEventDestroy(ev1); cudaEventDestroy(ev2); cudaEventDestroy(ev3);
    return 0;
}
