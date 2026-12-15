# PERTEMUAN 14: KOMPUTASI KINERJA TINGGI (HPC) & PARALELISASI
**Mempercepat komputasi dengan multi-core, klaster, dan GPU**  
*Metode Numerik • Konsep, perhitungan, contoh kode, dan studi kasus*  
**Dosen:** Dr. Amril Mutoi Siregar M.Kom

---

## Halaman 2 — Capaian Pembelajaran
* Menjelaskan konsep High Performance Computing (HPC) dan alasan penggunaan komputasi paralel.
* Menghitung batas percepatan menggunakan Hukum Amdahl dan memahami efisiensi paralel.
* Membedakan arsitektur shared memory (OpenMP) dan distributed memory (MPI).
* Mengenali konsep komputasi GPU dan model pemrograman CUDA.
* Mengimplementasikan contoh sederhana paralel dan membandingkan waktu eksekusi serta hasilnya.

---

## Halaman 3 — Apa Itu High Performance Computing (HPC)?
* HPC adalah penggunaan sumber daya komputasi berperforma tinggi untuk menyelesaikan masalah komputasi besar atau kompleks.
* Sumber daya dapat berupa workstation multi-core, server multi-socket, GPU, klaster komputer, hingga superkomputer.
* Tujuan utama: mempercepat waktu penyelesaian (*time-to-solution*), meningkatkan kapasitas masalah, atau menjalankan lebih banyak eksperimen.
* Contoh aplikasi: simulasi cuaca, dinamika fluida, genomika, kecerdasan buatan, pemodelan material, dan optimasi.
* HPC bukan hanya perangkat keras cepat; algoritma, komunikasi, memori, dan pengelolaan data juga menentukan kinerja.

---

## Halaman 4 — Mengapa Komputasi Paralel?
* Komputasi serial menjalankan instruksi secara berurutan pada satu alur eksekusi.
* Komputasi paralel membagi pekerjaan menjadi bagian yang dapat dikerjakan secara bersamaan oleh beberapa core atau prosesor.
* Contoh: menjumlahkan 100 juta elemen dapat dibagi menjadi beberapa bagian, dijumlahkan secara lokal, lalu hasil parsial digabungkan.
* Paralelisasi efektif jika pekerjaan dapat dibagi, beban seimbang, dan biaya komunikasi/sinkronisasi tidak terlalu besar.
* Tidak semua program cocok diparalelkan: bagian yang saling bergantung atau berurutan membatasi percepatan.

---

## Halaman 5 — Istilah Dasar HPC
* **Task:** pekerjaan atau unit komputasi yang akan dijalankan.
* **Thread:** alur eksekusi dalam satu proses; beberapa thread dapat berbagi ruang alamat memori.
* **Process:** program yang berjalan dengan ruang alamatnya sendiri; proses dapat berkomunikasi melalui pesan.
* **Core:** unit pemrosesan fisik di CPU; satu CPU dapat memiliki banyak core.
* **Node:** satu komputer/server dalam klaster; klaster menggabungkan banyak node melalui jaringan.
* **Speedup:** perbandingan waktu serial terhadap waktu paralel.
* **Efisiensi:** speedup dibagi jumlah prosesor/worker.

---

## Halaman 6 — Strategi Paralelisasi
* **Data parallelism:** data dibagi menjadi beberapa bagian dan operasi serupa dilakukan pada tiap bagian.
* **Task parallelism:** tugas berbeda dijalankan secara bersamaan, misalnya satu thread membaca data sementara thread lain memproses.
* **Loop parallelism:** iterasi loop independen dibagikan ke thread atau proses.
* **Pipeline:** tahapan pemrosesan diatur agar tahap berbeda dapat bekerja bersamaan pada data yang berbeda.
* Pilihan strategi bergantung pada struktur algoritma, dependensi data, ukuran masalah, dan perangkat keras.

---

## Halaman 7 — Hukum Amdahl: Batas Akselerasi
* Hukum Amdahl menjelaskan batas speedup ketika sebagian program tetap harus dijalankan secara serial.
* Misalkan $P$ adalah proporsi waktu program yang dapat diparalelkan dan $(1 - P)$ bagian serial.
* Jika tersedia $N$ prosesor ideal, bagian paralel dibagi $N$, sedangkan bagian serial tetap.
* Speedup teoritis tidak dapat tumbuh tanpa batas karena bagian serial menjadi hambatan.
* Implikasi: optimalkan bagian serial dan ukur proporsi paralel sebelum menambah banyak core.

---

## Halaman 8 — Rumus Hukum Amdahl (Analisis Kinerja)
$$S(N) = \frac{1}{(1 - P) + \frac{P}{N}}$$

* $S(N)$ = speedup dengan $N$ prosesor
* $P$ = proporsi program yang dapat diparalelkan
* $1 - P$ = proporsi serial
* $N$ = jumlah prosesor / core yang digunakan
* Batas maksimum saat $N \to \infty$:
  $$S_{\max} = \frac{1}{1 - P}$$
* Semakin besar bagian serial, semakin kecil batas percepatan.

---

## Halaman 9 — Contoh Perhitungan Hukum Amdahl
* Sebuah program memiliki 80% bagian yang dapat diparalelkan ($P = 0{,}8$) dan 20% bagian serial.
* Jika dijalankan pada 4 core:
  $$S(4) = \frac{1}{0{,}2 + \frac{0{,}8}{4}} = \frac{1}{0{,}4} = 2{,}5 \text{ kali}$$
* Jika dijalankan pada 8 core:
  $$S(8) = \frac{1}{0{,}2 + \frac{0{,}8}{8}} = \frac{1}{0{,}3} \approx 3{,}33 \text{ kali}$$
* Jika jumlah core tak terbatas, speedup maksimum:
  $$S_{\max} = \frac{1}{0{,}2} = 5 \text{ kali}$$
* Menambah core dari 4 menjadi 8 masih membantu, tetapi manfaat tambahan semakin kecil.

---

## Halaman 10 — Speedup, Efisiensi, dan Skalabilitas
* **Speedup:** $S(N) = \frac{T_{\text{serial}}}{T_{\text{parallel}}(N)}$. Contoh: 100 detik menjadi 25 detik berarti speedup $4\times$.
* **Efisiensi:** $E(N) = \frac{S(N)}{N}$. Speedup $4\times$ pada 8 core berarti efisiensi $0{,}5$ atau $50\%$.
* **Strong scaling:** ukuran masalah tetap, jumlah prosesor ditambah; targetnya waktu eksekusi turun.
* **Weak scaling:** ukuran masalah per prosesor tetap saat jumlah prosesor bertambah; targetnya waktu tetap relatif konstan.
* Kinerja nyata dipengaruhi overhead thread, komunikasi, sinkronisasi, akses memori, dan ketidakseimbangan beban.

---

## Halaman 11 — Kode Python: Menghitung Speedup Amdahl (Implementasi & Demo)
```python
def amdahl_speedup(P, N):
    return 1.0 / ((1.0 - P) + P / N)

P = 0.80
print("Bagian paralel:", P)
print("Batas maksimum:", 1 / (1-P))
for n in [1, 2, 4, 8, 16, 32]:
    s = amdahl_speedup(P, n)
    efficiency = s / n
    print(f"Core={n:2d} | Speedup={s:5.2f}x | "
          f"Efisiensi={efficiency:5.1%}")
```
* **Eksperimen:** ubah $P$ menjadi $0{,}5$; $0{,}9$; dan $0{,}99$. Bandingkan batas speedup.

---

## Halaman 12 — Arsitektur Memori: Shared vs Distributed
* **Shared memory:** beberapa thread/prosesor mengakses ruang memori utama yang sama.
* **Distributed memory:** setiap proses memiliki ruang memori lokal; data antarproses dikirim melalui komunikasi pesan.
* Shared memory umumnya lebih mudah berbagi data, tetapi memerlukan sinkronisasi untuk mencegah race condition.
* Distributed memory dapat diperluas ke banyak node, tetapi komunikasi jaringan menambah latensi dan biaya.
* OpenMP umum digunakan untuk shared memory; MPI umum digunakan untuk distributed memory. Keduanya dapat digabungkan.

---

## Halaman 13 — Visualisasi Arsitektur Memori (Arsitektur HPC)
* **SHARED MEMORY:**
  * `Core 1`, `Core 2`, `Core 3` terhubung langsung ke satu **Memori bersama**.
  * Karakteristik: Berbagi alamat memori.
* **DISTRIBUTED MEMORY:**
  * `Node 1` (CPU / Core + Memori lokal), `Node 2` (CPU / Core + Memori lokal), `Node 3` (CPU / Core + Memori lokal).
  * Karakteristik: Komunikasi melalui pesan jaringan.

---

## Halaman 14 — OpenMP: Shared-Memory Parallelism
* OpenMP (Open Multi-Processing) adalah API untuk pemrograman paralel pada sistem memori bersama.
* OpenMP menggunakan direktif compiler, fungsi runtime, dan variabel lingkungan.
* Program biasanya dimulai sebagai satu thread; region paralel membuat beberapa thread bekerja bersama.
* Contoh direktif: `#pragma omp parallel` dan `#pragma omp parallel for`.
* OpenMP tersedia terutama untuk C, C++, dan Fortran; dukungan bergantung pada compiler.

---

## Halaman 15 — Contoh C: Loop Paralel dengan OpenMP (Implementasi & Demo)
```c
#include <stdio.h>
#include <omp.h>

int main(void) {
    const int N = 12;
    int data[N];
    #pragma omp parallel for
    for (int i = 0; i < N; i++) {
        data[i] = i * i;
        printf("i=%d nilai=%d thread=%d\n",
               i, data[i], omp_get_thread_num());
    }
    return 0;
}
/* Kompilasi (GCC):
   gcc -O2 -fopenmp openmp_demo.c -o openmp_demo
   Jalankan:
   OMP_NUM_THREADS=4 ./openmp_demo
*/
```
* Urutan output antar-thread dapat berbeda karena penjadwalan paralel.

---

## Halaman 16 — Race Condition dan Sinkronisasi OpenMP
* Race condition terjadi ketika beberapa thread mengakses data bersama dan setidaknya satu thread mengubahnya tanpa pengaturan yang benar.
* Contoh: `total += nilai` dapat kehilangan pembaruan jika beberapa thread mengubah `total` bersamaan.
* OpenMP menyediakan `reduction(+:total)` untuk menggabungkan hasil parsial dengan aman.
* `critical` membatasi satu thread masuk ke bagian kode pada satu waktu; `barrier` menyinkronkan thread.
* Sinkronisasi berlebihan dapat mengurangi kinerja. Gunakan mekanisme paling sederhana yang benar.

---

## Halaman 17 — Contoh OpenMP: Penjumlahan Array dengan Reduction (Implementasi & Demo)
```c
#include <stdio.h>
#include <omp.h>

int main(void) {
    const long N = 1000000;
    double total = 0.0;
    #pragma omp parallel for reduction(+:total)
    for (long i = 1; i <= N; i++) {
        total += 1.0 / i;
    }
    printf("Jumlah harmonik = %.10f\n", total);
    return 0;
}
/* gcc -O2 -fopenmp sum_omp.c -o sum_omp
   OMP_NUM_THREADS=4 ./sum_omp */
```
* `reduction` membuat tiap thread menghitung subtotal lalu menggabungkannya dengan aman.

---

## Halaman 18 — MPI: Distributed-Memory Parallelism
* MPI (Message Passing Interface) adalah standar komunikasi untuk program paralel berbasis proses.
* Setiap proses memiliki memori sendiri dan diidentifikasi oleh `rank`.
* Komunikasi point-to-point menggunakan `MPI_Send` dan `MPI_Recv`.
* Operasi kolektif seperti `MPI_Bcast`, `MPI_Scatter`, `MPI_Gather`, dan `MPI_Reduce` memudahkan distribusi serta penggabungan data.
* MPI banyak digunakan pada klaster dan superkomputer karena dapat berjalan lintas node.

---

## Halaman 19 — Contoh C: Program MPI Dasar (Implementasi & Demo)
```c
#include <stdio.h>
#include <mpi.h>

int main(int argc, char **argv) {
    int rank, size;
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    printf("Halo dari proses %d dari %d proses\n",
           rank, size);
    MPI_Finalize();
    return 0;
}
/* Kompilasi:
   mpicc hello_mpi.c -o hello_mpi
   Jalankan 4 proses:
   mpirun -np 4 ./hello_mpi
*/
```
* Output proses dapat muncul dalam urutan berbeda. Jalankan pada lingkungan yang memiliki MPI.

---

## Halaman 20 — Contoh MPI: Distribusi dan Reduksi Data (Implementasi & Demo)
```c
#include <stdio.h>
#include <mpi.h>

int main(int argc, char **argv) {
    int rank, size, local = 0, total = 0;
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    local = rank + 1;  // kontribusi tiap proses
    MPI_Reduce(&local, &total, 1, MPI_INT, MPI_SUM,
               0, MPI_COMM_WORLD);
    if (rank == 0)
        printf("Jumlah kontribusi = %d\n", total);
    MPI_Finalize();
    return 0;
}
/* mpicc reduce.c -o reduce
   mpirun -np 4 ./reduce
   Hasil: 1+2+3+4 = 10 */
```
* `MPI_Reduce` mengumpulkan nilai dari semua proses dan menerapkan operasi penjumlahan.

---

## Halaman 21 — OpenMP vs MPI: Kapan Digunakan?
* **OpenMP:** cocok untuk paralelisasi dalam satu node multi-core dengan memori bersama.
* **MPI:** cocok untuk banyak proses, termasuk proses yang berjalan pada beberapa node klaster.
* OpenMP biasanya lebih mudah untuk loop paralel; MPI memberi kontrol eksplisit atas distribusi data dan komunikasi.
* OpenMP berbagi data sehingga perlu perhatian terhadap race condition; MPI memisahkan memori sehingga pertukaran data harus eksplisit.
* **Hybrid MPI + OpenMP:** beberapa proses MPI per node dan beberapa thread OpenMP per proses.

---

## Halaman 22 — Pengenalan Komputasi GPU
* GPU (Graphics Processing Unit) memiliki banyak unit komputasi yang dirancang untuk menjalankan ribuan operasi secara paralel.
* GPU sangat efektif untuk pekerjaan data-parallel dengan operasi seragam pada banyak elemen.
* Contoh: perkalian matriks, pemrosesan citra, deep learning, simulasi partikel, dan komputasi numerik.
* CPU biasanya memiliki sedikit core yang kompleks dan fleksibel; GPU memiliki banyak core sederhana dengan throughput tinggi.
* GPU tidak otomatis lebih cepat: transfer data CPU–GPU, ukuran masalah, dan pola akses memori sangat menentukan.

---

## Halaman 23 — Model Eksekusi CUDA
* CUDA adalah platform dan model pemrograman paralel dari NVIDIA untuk GPU.
* **Host** adalah CPU yang mengelola program; **device** adalah GPU yang menjalankan kernel.
* **Kernel** adalah fungsi yang dieksekusi banyak thread GPU secara paralel.
* Thread dikelompokkan menjadi **block**; block dikelompokkan menjadi **grid**.
* Indeks thread umum: `idx = blockIdx.x * blockDim.x + threadIdx.x`.
* Thread dalam satu block dapat bekerja sama melalui shared memory dan sinkronisasi; block berbeda tidak boleh diasumsikan tersinkron otomatis.

---

## Halaman 24 — Contoh CUDA C: Kernel Penjumlahan Vektor (Implementasi & Demo)
```cuda
#include <stdio.h>
#include <cuda_runtime.h>

__global__ void vector_add(const float *a,
                           const float *b,
                           float *c, int n) {
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < n) c[i] = a[i] + b[i];
}

int main(void) {
    const int n = 1024;
    float *a, *b, *c;
    float *d_a, *d_b, *d_c;
    size_t bytes = n * sizeof(float);
    a = (float*)malloc(bytes);
    b = (float*)malloc(bytes);
    c = (float*)malloc(bytes);
    for (int i=0; i<n; i++) { a[i]=i; b[i]=2*i; }

    cudaMalloc(&d_a, bytes); cudaMalloc(&d_b, bytes);
    cudaMalloc(&d_c, bytes);
    cudaMemcpy(d_a,a,bytes,cudaMemcpyHostToDevice);
    cudaMemcpy(d_b,b,bytes,cudaMemcpyHostToDevice);

    int threads = 256;
    int blocks = (n + threads - 1) / threads;
    vector_add<<<blocks,threads>>>(d_a,d_b,d_c,n);
    cudaDeviceSynchronize();

    cudaMemcpy(c,d_c,bytes,cudaMemcpyDeviceToHost);
    printf("c[10] = %.1f\n", c[10]); // 30

    cudaFree(d_a); cudaFree(d_b); cudaFree(d_c);
    free(a); free(b); free(c);
    return 0;
}
/* nvcc vector_add.cu -o vector_add
   ./vector_add */
```
* Contoh konseptual CUDA C/C++; kompilasi memerlukan NVIDIA CUDA Toolkit dan GPU yang kompatibel.

---

## Halaman 25 — Memori GPU dan Pertimbangan Kinerja
* **Global memory:** kapasitas besar, dapat diakses semua thread, tetapi latensinya relatif tinggi.
* **Shared memory:** memori cepat per block, berguna untuk data yang dipakai ulang oleh thread satu block.
* **Registers:** penyimpanan sangat cepat per thread, tetapi jumlah terbatas.
* **Coalesced access:** akses thread berdekatan ke alamat memori berdekatan agar transaksi memori efisien.
* Optimasi GPU perlu memperhatikan ukuran block, occupancy, penggunaan register, transfer data, dan akses memori.

---

## Halaman 26 — Studi Kasus: Perkalian Vektor
* **Masalah:** diberikan dua vektor $A$ dan $B$ berukuran $N$, hitung $C[i] = A[i] + B[i]$.
* **Serial:** satu alur eksekusi menghitung elemen satu per satu.
* **OpenMP:** iterasi $i$ dibagi ke beberapa thread CPU.
* **CUDA:** ribuan thread GPU dapat menghitung elemen berbeda secara bersamaan.
* **Validasi:** bandingkan hasil serial, OpenMP, dan CUDA dengan toleransi numerik yang sesuai.
* **Pengukuran:** catat waktu komputasi, waktu transfer data, ukuran $N$, dan spesifikasi perangkat.

---

## Halaman 27 — Python: Benchmark Serial vs Multi-Core (Implementasi & Demo)
```python
import numpy as np
import time
from concurrent.futures import ProcessPoolExecutor

def partial_sum(pair):
    start, stop = pair
    return sum(i*i for i in range(start, stop))

N = 4_000_000

# Serial Python
t0 = time.perf_counter()
serial = sum(i*i for i in range(N))
t_serial = time.perf_counter() - t0

# Bagi pekerjaan ke beberapa proses
workers = 4
step = (N + workers - 1) // workers
ranges = [(i, min(i+step, N)) for i in range(0, N, step)]

t0 = time.perf_counter()
with ProcessPoolExecutor(max_workers=workers) as pool:
    parallel = sum(pool.map(partial_sum, ranges))
t_parallel = time.perf_counter() - t0

print("Sama hasil:", serial == parallel)
print("Serial:", round(t_serial, 3), "detik")
print("Paralel:", round(t_parallel, 3), "detik")
print("Speedup:", round(t_serial/t_parallel, 2), "x")
```
* Benchmark dapat dipengaruhi overhead proses dan jumlah core. Jalankan sebagai file `.py`; pada Windows gunakan blok `if __name__ == '__main__':`.

---

## Halaman 28 — Cara Mengukur Kinerja dengan Benar
* Gunakan masalah dan input yang sama untuk membandingkan versi serial dan paralel.
* Lakukan warm-up bila relevan, lalu ulangi pengukuran beberapa kali dan gunakan median atau rata-rata.
* Pisahkan waktu komputasi dari waktu inisialisasi, kompilasi, transfer data, dan komunikasi.
* Pastikan hasil komputasi benar; percepatan tidak berguna jika hasil salah.
* Catat CPU/GPU, jumlah core/thread, RAM, versi compiler/library, ukuran data, dan konfigurasi eksperimen.
* Jangan mengasumsikan jumlah thread sama dengan jumlah core fisik; perhatikan hyper-threading dan beban sistem.

---

## Halaman 29 — Hambatan Umum dalam Paralelisasi
* **Serial bottleneck:** bagian program yang tidak dapat diparalelkan membatasi speedup.
* **Communication overhead:** pertukaran data antarproses memakan waktu.
* **Synchronization overhead:** thread harus menunggu thread lain atau mengakses critical section.
* **Load imbalance:** sebagian worker selesai lebih cepat dan menunggu worker yang lebih lambat.
* **Memory bottleneck:** bandwidth memori atau cache menjadi pembatas, bukan kemampuan hitung CPU/GPU.
* **Granularity terlalu kecil:** biaya membagi dan menggabungkan pekerjaan lebih besar daripada manfaat paralel.

---

## Halaman 30 — Latihan Praktikum
* **Latihan 1 — Amdahl:** hitung speedup dan efisiensi untuk $P = 0{,}7$; $0{,}9$; $0{,}95$ pada $N = 1, 2, 4, 8, 16$.
* **Latihan 2 — OpenMP:** paralelkan loop penjumlahan array menggunakan `reduction`; uji 1, 2, 4, dan 8 thread.
* **Latihan 3 — MPI:** jalankan program hello world dengan 1, 2, dan 4 proses; amati rank dan ukuran communicator.
* **Latihan 4 — GPU:** pelajari kernel vector addition; identifikasi host, device, kernel, grid, block, dan thread.
* Bandingkan waktu, speedup, efisiensi, dan validitas hasil. Jelaskan penyebab jika versi paralel lebih lambat.

---

## Halaman 31 — Tugas Proyek Mini
* Pilih satu masalah numerik: penjumlahan array besar, perkalian matriks, estimasi Monte Carlo, atau simulasi sederhana.
* Buat implementasi serial sebagai baseline dan minimal satu implementasi paralel (OpenMP, MPI, atau Python multiprocessing).
* Uji beberapa jumlah thread/proses dan minimal tiga ukuran input.
* Buat tabel dan grafik waktu eksekusi, speedup, serta efisiensi; jelaskan overhead dan bottleneck.
* Laporan 4–6 halaman memuat algoritma, kode, konfigurasi perangkat, hasil, analisis, dan kesimpulan.

---

## Halaman 32 — Rangkuman
* HPC memanfaatkan CPU multi-core, klaster, dan GPU untuk mempercepat atau memperbesar kapasitas komputasi.
* Hukum Amdahl menunjukkan bahwa bagian serial membatasi speedup maksimum.
* OpenMP memanfaatkan shared memory melalui thread; MPI memanfaatkan distributed memory melalui message passing.
* CUDA memungkinkan kernel berjalan pada banyak thread GPU dengan hierarki grid dan block.
* Keberhasilan paralelisasi harus dibuktikan dengan pengukuran yang adil, validasi hasil, dan analisis overhead.

---

## Halaman 33 — Referensi dan Dokumentasi
* Ananth Grama et al. (2003). *Introduction to Parallel Computing* (2nd ed.). Addison-Wesley.
* Peter S. Pacheco (2011). *An Introduction to Parallel Programming*. Morgan Kaufmann.
* OpenMP Architecture Review Board. OpenMP API Specification: https://www.openmp.org/specifications/
* Message Passing Interface Forum. MPI Standard: https://www.mpi-forum.org/docs/
* NVIDIA. CUDA C++ Programming Guide: https://docs.nvidia.com/cuda/cuda-c-programming-guide/
* Python Documentation: `concurrent.futures` — https://docs.python.org/3/library/concurrent.futures.html