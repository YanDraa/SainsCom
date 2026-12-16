/* Latihan 2 - OpenMP Reduction Penjumlahan Array (Hal. 17 & Hal. 30)
 * Kompilasi : gcc -O2 -fopenmp latihan2_openmp_reduction.c -o latihan2_openmp -lm
 * Jalankan  : ./latihan2_openmp
 */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <omp.h>

int main(void) {
    const long long N = 50000000LL;
    double *arr = (double *)malloc((size_t)N * sizeof(double));
    if (!arr) { fprintf(stderr, "Gagal alokasi memori\n"); return 1; }
    for (long long i = 0; i < N; i++) arr[i] = (double)((i % 100) + 1) * 0.5;

    // Baseline serial + warm-up pool thread OpenMP
    #pragma omp parallel
    {}
    double t0 = omp_get_wtime();
    double serial_sum = 0.0;
    for (long long i = 0; i < N; i++) serial_sum += arr[i];
    double serial_ms = (omp_get_wtime() - t0) * 1000.0;
    printf("Serial     | Waktu=%8.2f ms | Total=%.1f\n", serial_ms, serial_sum);

    int threads_list[] = {1, 2, 4, 8};
    for (int k = 0; k < 4; k++) {
        int t = threads_list[k];
        omp_set_num_threads(t);
        double total = 0.0;

        t0 = omp_get_wtime();
        #pragma omp parallel for reduction(+:total)
        for (long long i = 0; i < N; i++) {
            total += arr[i];
        }
        double omp_ms = (omp_get_wtime() - t0) * 1000.0;

        double speedup = serial_ms / omp_ms;
        double eff = (speedup / t) * 100.0;
        int valid = fabs(total - serial_sum) <= 1e-6 * fabs(serial_sum);
        printf("Threads=%2d | Waktu=%8.2f ms | Speedup=%5.2fx | Efisiensi=%6.1f%% | %s\n",
               t, omp_ms, speedup, eff, valid ? "VALID" : "TIDAK VALID");
    }

    free(arr);
    return 0;
}
