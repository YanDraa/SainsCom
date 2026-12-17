# Studi Kasus: Penjumlahan Vektor (Serial vs OpenMP vs CUDA)
Pilih **Runtime → Change runtime type → T4 GPU**, lalu klik **Run all**.

### Cell 2 (Code)
```bash
!lscpu | grep -E 'Model name|CPU\(s\)' || nproc
!free -h
!g++ --version | head -n 1
!nvcc --version | tail -n 1
!nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv,noheader
```

**Output:**

```text
CPU(s):                                  8
On-line CPU(s) list:                     0-7
Model name:                              Intel(R) Xeon(R) CPU @ 2.00GHz
NUMA node0 CPU(s):                       0-7
               total        used        free      shared  buff/cache   available
Mem:            50Gi       1.5Gi        46Gi       2.6Mi       3.1Gi        49Gi
Swap:             0B          0B          0B
g++ (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0
Build cuda_13.0.r13.0/compiler.36424714_0
Tesla T4, 580.82.07, 15360 MiB
```

## 1. Tulis & Kompilasi Ketiga Program (`-O2`)

### Cell 4 (Code)
```cpp
%%writefile vector_add_serial.cpp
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
```

**Output:**

```text
Writing vector_add_serial.cpp
```

### Cell 5 (Code)
```cpp
%%writefile vector_add_openmp.cpp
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
```

**Output:**

```text
Writing vector_add_openmp.cpp
```

### Cell 6 (Code)
```cuda
%%writefile vector_add_cuda.cu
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
```

**Output:**

```text
Writing vector_add_cuda.cu
```

### Cell 7 (Code)
```bash
!g++ -O2 vector_add_serial.cpp -o vector_add_serial
!g++ -O2 -fopenmp vector_add_openmp.cpp -o vector_add_openmp
!nvcc -O2 vector_add_cuda.cu -o vector_add_cuda
```

## 2. Jalankan & Susun Tabel Format Slide 18

### Cell 9 (Code)
```python
import re, subprocess
import pandas as pd
import matplotlib.pyplot as plt

out_ser = subprocess.check_output(['./vector_add_serial'], text=True)
out_omp = subprocess.check_output(['./vector_add_openmp'], text=True)
out_cud = subprocess.check_output(['./vector_add_cuda'], text=True)
print(out_ser + out_omp + out_cud)

ser = {int(n): float(t) for n, t in re.findall(r'N=\s*(\d+)\s*\|\s*Waktu=([\d.]+)', out_ser)}
omp = {int(n): (int(th), float(t)) for n, th, t in re.findall(r'N=\s*(\d+)\s*\|\s*Threads=(\d+)\s*\|\s*Waktu=([\d.]+)', out_omp)}
cud = {int(n): tuple(map(float, vals)) for n, *vals in re.findall(r'N=\s*(\d+)\s*\|\s*Alloc=([\d.]+).*?H2D=([\d.]+).*?Kernel=([\d.]+).*?D2H=([\d.]+).*?Total=([\d.]+)', out_cud)}

rows = []
for n in sorted(ser):
    th, omp_t = omp[n]
    al, h2d, kern, d2h, tot = cud[n]
    rows.append({
        'N': n, 'Serial (ms)': ser[n], 'OpenMP (ms)': omp_t,
        'CUDA Kernel (ms)': kern, 'CUDA Total (ms)': tot,
        'Speedup OMP': round(ser[n] / omp_t, 2) if omp_t > 0 else 0.0,
        'Efisiensi OMP (%)': round((ser[n] / omp_t / th) * 100, 1) if omp_t > 0 else 0.0,
        'Speedup CUDA Total': round(ser[n] / tot, 2) if tot > 0 else 0.0,
        'CUDA H2D+D2H (ms)': round(h2d + d2h, 4),
    })

df = pd.DataFrame(rows)
display(df[['N', 'Serial (ms)', 'OpenMP (ms)', 'CUDA Kernel (ms)', 'CUDA Total (ms)']])
display(df)

# Grafik Waktu Eksekusi (N = 1.000 s.d. 10.000.000)
df_p = df[df['N'] >= 1000]
labels = [f"{n:,}" for n in df_p['N']]
ax = df_p.set_index('N')[['Serial (ms)', 'OpenMP (ms)', 'CUDA Kernel (ms)', 'CUDA Total (ms)']].plot(kind='bar', logy=True, figsize=(10, 5))
ax.set_xticklabels(labels, rotation=0)
ax.set_title('Perbandingan Waktu Eksekusi (Skala Logaritmik)')
ax.set_ylabel('Waktu (ms)')
ax.grid(axis='y', linestyle='--', alpha=0.4)
plt.tight_layout()
plt.savefig('grafik_perbandingan_waktu.png', dpi=150)
plt.show()
```

**Output:**

```text
SERIAL | N=       8 | Waktu=0.0001 ms | HASIL VALID
SERIAL | N=    1000 | Waktu=0.0005 ms | HASIL VALID
SERIAL | N=   10000 | Waktu=0.0052 ms | HASIL VALID
SERIAL | N=  100000 | Waktu=0.0543 ms | HASIL VALID
SERIAL | N= 1000000 | Waktu=0.6061 ms | HASIL VALID
SERIAL | N=10000000 | Waktu=9.6249 ms | HASIL VALID
OPENMP | N=       8 | Threads=8 | Waktu=0.0019 ms | HASIL VALID
OPENMP | N=    1000 | Threads=8 | Waktu=0.0018 ms | HASIL VALID
OPENMP | N=   10000 | Threads=8 | Waktu=0.0043 ms | HASIL VALID
OPENMP | N=  100000 | Threads=8 | Waktu=0.0149 ms | HASIL VALID
OPENMP | N= 1000000 | Threads=8 | Waktu=0.1472 ms | HASIL VALID
OPENMP | N=10000000 | Threads=8 | Waktu=2.1807 ms | HASIL VALID
CUDA   | N=       8 | Alloc=0.0789 ms | H2D=0.1446 ms | Kernel=0.0098 ms | D2H=0.0143 ms | Total=0.3222 ms | HASIL VALID
CUDA   | N=    1000 | Alloc=0.0599 ms | H2D=0.0197 ms | Kernel=0.0074 ms | D2H=0.0127 ms | Total=0.1610 ms | HASIL VALID
CUDA   | N=   10000 | Alloc=0.0689 ms | H2D=0.0508 ms | Kernel=0.0065 ms | D2H=0.0255 ms | Total=0.2201 ms | HASIL VALID
CUDA   | N=  100000 | Alloc=0.0817 ms | H2D=0.2403 ms | Kernel=0.0129 ms | D2H=0.0981 ms | Total=0.5186 ms | HASIL VALID
CUDA   | N= 1000000 | Alloc=0.2104 ms | H2D=1.7847 ms | Kernel=0.0494 ms | D2H=0.7589 ms | Total=3.3059 ms | HASIL VALID
CUDA   | N=10000000 | Alloc=0.3011 ms | H2D=17.6580 ms | Kernel=0.4549 ms | D2H=8.5381 ms | Total=29.2949 ms | HASIL VALID
```

| N | Serial (ms) | OpenMP (ms) | CUDA Kernel (ms) | CUDA Total (ms) |
| --- | --- | --- | --- | --- |
| 8 | 0.0001 | 0.0019 | 0.0098 | 0.3222 |
| 1000 | 0.0005 | 0.0018 | 0.0074 | 0.1610 |
| 10000 | 0.0052 | 0.0043 | 0.0065 | 0.2201 |
| 100000 | 0.0543 | 0.0149 | 0.0129 | 0.5186 |
| 1000000 | 0.6061 | 0.1472 | 0.0494 | 3.3059 |
| 10000000 | 9.6249 | 2.1807 | 0.4549 | 29.2949 |

| N | Serial (ms) | OpenMP (ms) | CUDA Kernel (ms) | CUDA Total (ms) | Speedup OMP | Efisiensi OMP (%) | Speedup CUDA Total | CUDA H2D+D2H (ms) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 8 | 0.0001 | 0.0019 | 0.0098 | 0.3222 | 0.05 | 0.7 | 0.00 | 0.1589 |
| 1000 | 0.0005 | 0.0018 | 0.0074 | 0.1610 | 0.28 | 3.5 | 0.00 | 0.0324 |
| 10000 | 0.0052 | 0.0043 | 0.0065 | 0.2201 | 1.21 | 15.1 | 0.02 | 0.0763 |
| 100000 | 0.0543 | 0.0149 | 0.0129 | 0.5186 | 3.64 | 45.6 | 0.10 | 0.3384 |
| 1000000 | 0.6061 | 0.1472 | 0.0494 | 3.3059 | 4.12 | 51.5 | 0.18 | 2.5436 |
| 10000000 | 9.6249 | 2.1807 | 0.4549 | 29.2949 | 4.41 | 55.2 | 0.33 | 26.1961 |

![Perbandingan Waktu Eksekusi](grafik_perbandingan_waktu.png)
