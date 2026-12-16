/* Latihan 4 - CUDA Vector Addition & Identifikasi Komponen GPU (Hal. 24 & Hal. 30)
 * Kompilasi : nvcc -O2 latihan4_cuda_vector_add.cu -o latihan4_cuda
 * Jalankan  : ./latihan4_cuda
 */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <cuda_runtime.h>

// [KERNEL] Berjalan di [DEVICE] (GPU) oleh ribuan [THREAD] secara paralel
__global__ void vector_add(const float *a, const float *b, float *c, int n) {
    int i = blockIdx.x * blockDim.x + threadIdx.x; // Indeks global [THREAD]
    if (i < n) c[i] = a[i] + b[i];
}

// [HOST] Berjalan di CPU
int main(void) {
    const int n = 1000000;
    size_t bytes = n * sizeof(float);

    // Alokasi memori di [HOST] (RAM CPU)
    float *a = (float *)malloc(bytes), *b = (float *)malloc(bytes), *c = (float *)malloc(bytes);
    if (!a || !b || !c) return 1;
    for (int i = 0; i < n; i++) { a[i] = (float)i; b[i] = 2.0f * i; }

    // Alokasi memori di [DEVICE] (VRAM GPU)
    float *d_a, *d_b, *d_c;
    if (cudaMalloc(&d_a, bytes) != cudaSuccess ||
        cudaMalloc(&d_b, bytes) != cudaSuccess ||
        cudaMalloc(&d_c, bytes) != cudaSuccess) {
        fprintf(stderr, "Gagal cudaMalloc\n");
        return 1;
    }
    cudaMemcpy(d_a, a, bytes, cudaMemcpyHostToDevice);
    cudaMemcpy(d_b, b, bytes, cudaMemcpyHostToDevice);

    int threads = 256;                        // Ukuran [BLOCK] (256 thread/block)
    int blocks = (n + threads - 1) / threads; // Ukuran [GRID] (jumlah block)
    vector_add<<<blocks, threads>>>(d_a, d_b, d_c, n);
    cudaDeviceSynchronize();

    cudaMemcpy(c, d_c, bytes, cudaMemcpyDeviceToHost);

    int valid = 1;
    for (int i = 0; i < n; i++) {
        if (fabsf(c[i] - (a[i] + b[i])) > 1e-5f) { valid = 0; break; }
    }
    printf("N=%d | Grid=%d block | Block=%d thread | c[10]=%.1f | %s\n",
           n, blocks, threads, c[10], valid ? "HASIL VALID" : "TIDAK VALID");

    cudaFree(d_a); cudaFree(d_b); cudaFree(d_c);
    free(a); free(b); free(c);
    return valid ? 0 : 1;
}
