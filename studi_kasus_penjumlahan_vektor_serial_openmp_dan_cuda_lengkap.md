# STUDI KASUS: PENJUMLAHAN VEKTOR
**Perbandingan Serial, OpenMP, dan CUDA**  
*Materi Praktikum Pemrograman Paralel*  
$$C[i] = A[i] + B[i]$$

---

## Slide 2 — Tujuan Pembelajaran
* Memahami operasi penjumlahan elemen dua vektor.
* Membedakan eksekusi Serial, OpenMP, dan CUDA.
* Mengimplementasikan program menggunakan C++ dan CUDA.
* Memvalidasi kesamaan hasil dari ketiga metode.
* Mengukur waktu komputasi, transfer data, dan speedup.
* Menganalisis pengaruh ukuran data dan spesifikasi perangkat.

---

## Slide 3 — 1. Memahami Permasalahan
Diberikan dua vektor $A$ dan $B$ dengan ukuran $N$.

* **INPUT:** Vektor $A$ dan $B$, masing-masing memiliki $N$ elemen.
* **PROSES:** Hitung setiap pasangan elemen: $C[i] = A[i] + B[i]$.
* **OUTPUT:** Vektor $C$ berisi hasil untuk $i = 0$ sampai $N - 1$.

$$C[i] = A[i] + B[i] \quad \text{dengan} \quad i = 0, 1, 2, \dots, N-1$$

* Operasi pada setiap indeks tidak bergantung pada indeks lainnya sehingga cocok diparalelkan.

---

## Slide 4 — 2. Contoh Data dan Perhitungan Manual
* $A = [10, 20, 30, 40, 50, 60, 70, 80]$
* $B = [1, 2, 3, 4, 5, 6, 7, 8]$
* **Hasil akhir:** $C = [11, 22, 33, 44, 55, 66, 77, 88]$
* Nilai harus sama pada Serial, OpenMP, dan CUDA.

| $i$ | $A[i]$ | $B[i]$ | Operasi | $C[i]$ |
| :---: | :---: | :---: | :---: | :---: |
| 0 | 10 | 1 | $10 + 1$ | 11 |
| 1 | 20 | 2 | $20 + 2$ | 22 |
| 2 | 30 | 3 | $30 + 3$ | 33 |
| 3 | 40 | 4 | $40 + 4$ | 44 |
| 4 | 50 | 5 | $50 + 5$ | 55 |
| 5 | 60 | 6 | $60 + 6$ | 66 |
| 6 | 70 | 7 | $70 + 7$ | 77 |
| 7 | 80 | 8 | $80 + 8$ | 88 |

---

## Slide 5 — 3. Tiga Pendekatan Komputasi
* **SERIAL:**
  * Satu alur eksekusi
  * Elemen dihitung berurutan
  * Implementasi sederhana
  * Cocok sebagai baseline
* **OPENMP:**
  * Beberapa thread CPU
  * Iterasi loop dibagi
  * Memanfaatkan multi-core CPU
  * Praktis untuk C/C++
* **CUDA:**
  * Banyak thread GPU
  * Kernel dijalankan di GPU
  * Cocok untuk data-paralel
  * Ada biaya transfer data

---

## Slide 6 — 4. Metode Serial
Satu thread mengerjakan seluruh elemen secara berurutan.

* **Alur eksekusi untuk $N = 8$:**
  * `Thread 1`: `C[0]` $\to$ `C[1]` $\to$ `C[2]` $\to$ `C[3]` $\to$ `C[4]` $\to$ `C[5]` $\to$ `C[6]` $\to$ `C[7]`
* Tidak ada pembagian pekerjaan antar-thread.
* Mudah diimplementasikan dan menjadi pembanding performa (baseline).

---

## Slide 7 — 5. Implementasi C++ Serial
```cpp
#include <iostream>
#include <chrono>
using namespace std;
using namespace chrono;

int main() {
    const int N = 8;
    int A[N] = {10,20,30,40,50,60,70,80};
    int B[N] = {1,2,3,4,5,6,7,8};
    int C[N];

    auto start = high_resolution_clock::now();
    for (int i = 0; i < N; i++) {
        C[i] = A[i] + B[i];
    }
    auto finish = high_resolution_clock::now();

    double ms = duration<double, milli>(finish-start).count();
    for (int i = 0; i < N; i++) cout << C[i] << " ";
    cout << "\nWaktu: " << ms << " ms\n";
    return 0;
}
```
* **Bagian inti:**
  ```cpp
  for (int i = 0; i < N; i++)
      C[i] = A[i] + B[i];
  ```
* **Pengukuran:** `chrono` mencatat durasi loop dalam milidetik.

---

## Slide 8 — 6. Metode OpenMP
Iterasi loop dibagi ke beberapa thread CPU.

* **Thread 0:** `C[0]`, `C[1]` $\to$ `C[0]`, `C[1]` dihitung oleh thread tersebut
* **Thread 1:** `C[2]`, `C[3]` $\to$ `C[2]`, `C[3]` dihitung oleh thread tersebut
* **Thread 2:** `C[4]`, `C[5]` $\to$ `C[4]`, `C[5]` dihitung oleh thread tersebut
* **Thread 3:** `C[6]`, `C[7]` $\to$ `C[6]`, `C[7]` dihitung oleh thread tersebut
* Pembagian aktual bergantung pada kebijakan penjadwalan OpenMP.

---

## Slide 9 — 7. Implementasi C++ OpenMP
```cpp
#include <iostream>
#include <omp.h>
using namespace std;

int main() {
    const int N = 8;
    int A[N] = {10,20,30,40,50,60,70,80};
    int B[N] = {1,2,3,4,5,6,7,8};
    int C[N];

    omp_set_num_threads(4);
    double start = omp_get_wtime();

    #pragma omp parallel for
    for (int i = 0; i < N; i++) {
        C[i] = A[i] + B[i];
    }

    double finish = omp_get_wtime();
    for (int i = 0; i < N; i++) cout << C[i] << " ";
    cout << "\nWaktu: " << (finish-start)*1000 << " ms\n";
    return 0;
}
```
* **Direktif utama:** `#pragma omp parallel for`
* **Kompilasi GCC:** `g++ -fopenmp openmp.cpp -o openmp`
* **Jalankan:** `./openmp`
* $N$ kecil belum tentu lebih cepat karena overhead thread.

---

## Slide 10 — 8. Metode CUDA
CUDA menjalankan kernel pada GPU dengan susunan grid, block, dan thread.

* **GRID:** Kumpulan block dalam satu peluncuran kernel.
* **BLOCK:** Kelompok thread yang dijadwalkan pada GPU.
* **THREAD:** Unit eksekusi yang menghitung elemen tertentu.
* **Ilustrasi:** 4 block $\times$ 4 thread per block = 16 thread.
  * `Block 0`: `T0`, `T1`, `T2`, `T3`
  * `Block 1`: `T0`, `T1`, `T2`, `T3`
  * `Block 2`: `T0`, `T1`, `T2`, `T3`
  * `Block 3`: `T0`, `T1`, `T2`, `T3`

---

## Slide 11 — 9. Menghitung Indeks Thread CUDA
$$i = \text{blockIdx.x} \times \text{blockDim.x} + \text{threadIdx.x}$$

| Komponen | Nilai contoh | Makna |
| :--- | :---: | :--- |
| `blockIdx.x` | 1 | Block kedua |
| `blockDim.x` | 4 | 4 thread per block |
| `threadIdx.x` | 2 | Thread ketiga dalam block |

* **Contoh perhitungan:**
  * $i = (1 \times 4) + 2$
  * $i = 6$ $\to$ Thread tersebut menghitung `C[6]`.
* Gunakan `if (i < N)` agar thread tambahan tidak mengakses indeks di luar array.

---

## Slide 12 — 10. Implementasi Program CUDA
```cuda
#include <iostream>
#include <cuda_runtime.h>
using namespace std;

__global__ void vectorAdd(int *A, int *B, int *C, int N) {
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < N) C[i] = A[i] + B[i];
}

int main() {
    const int N = 8;
    int A[N] = {10,20,30,40,50,60,70,80};
    int B[N] = {1,2,3,4,5,6,7,8};
    int C[N], *d_A, *d_B, *d_C;
    int size = N * sizeof(int);

    cudaMalloc(&d_A, size); cudaMalloc(&d_B, size);
    cudaMalloc(&d_C, size);
    cudaMemcpy(d_A, A, size, cudaMemcpyHostToDevice);
    cudaMemcpy(d_B, B, size, cudaMemcpyHostToDevice);

    int tpb = 256;
    int bpg = (N + tpb - 1) / tpb;
    vectorAdd<<<bpg, tpb>>>(d_A, d_B, d_C, N);
    cudaDeviceSynchronize();

    cudaMemcpy(C, d_C, size, cudaMemcpyDeviceToHost);
    for (int i = 0; i < N; i++) cout << C[i] << " ";
    cudaFree(d_A); cudaFree(d_B); cudaFree(d_C);
    return 0;
}
```
* **Kompilasi:** `nvcc vector_add.cu -o vector_add`
* **Persyaratan:**
  * GPU NVIDIA kompatibel
  * NVIDIA Driver
  * CUDA Toolkit
  * Compiler `nvcc`
* Tambahkan pemeriksaan error CUDA untuk benchmark yang lengkap.

---

## Slide 13 — 11. Alur Data pada CUDA
1. **CPU / HOST:** Vektor $A$ dan $B$ berada di RAM komputer.
2. **H2D:** $A$ dan $B$ disalin ke memori GPU.
3. **KERNEL GPU:** Thread GPU menghitung $C[i] = A[i] + B[i]$.
4. **D2H:** Hasil $C$ disalin kembali ke CPU.

* **Komponen yang perlu diukur:**
  * Alokasi memori GPU
  * Transfer Host to Device (H2D)
  * Waktu eksekusi kernel
  * Transfer Device to Host (D2H)
  * Waktu total end-to-end
* Waktu kernel saja tidak mewakili seluruh biaya penggunaan CUDA.

---

## Slide 14 — 12. Validasi Hasil Ketiga Metode
| Indeks | Serial | OpenMP | CUDA |
| :---: | :---: | :---: | :---: |
| 0 | 11 | 11 | 11 |
| 1 | 22 | 22 | 22 |
| 2 | 33 | 33 | 33 |
| 3 | 44 | 44 | 44 |
| 4 | 55 | 55 | 55 |
| 5 | 66 | 66 | 66 |
| 6 | 77 | 77 | 77 |
| 7 | 88 | 88 | 88 |

* **Bilangan integer:** Bandingkan hasil secara langsung:
  $$C_{\text{serial}}[i] == C_{\text{parallel}}[i]$$
* **Bilangan pecahan:** Gunakan toleransi:
  $$|C_{\text{serial}}[i] - C_{\text{GPU}}[i]| \le \varepsilon$$
  Contoh $\varepsilon = 10^{-5}$.

---

## Slide 15 — 13. Contoh Kode Validasi
```cpp
bool valid = true;
for (int i = 0; i < N; i++) {
    if (C_serial[i] != C_parallel[i]) {
        valid = false;
        break;
    }
}
if (valid) {
    cout << "HASIL VALID";
} else {
    cout << "HASIL TIDAK VALID";
}
```
* **Jika valid:** Semua elemen hasil sama dengan baseline Serial.
* **Jika tidak valid:** Periksa indeks thread, ukuran array, transfer memori, dan sinkronisasi.
* Validasi dilakukan untuk setiap ukuran $N$ dan setiap pengulangan eksperimen.

---

## Slide 16 — 14. Pengukuran Performa
* **Waktu komputasi:** Durasi loop Serial atau OpenMP; waktu kernel CUDA.
* **Waktu transfer:** Ukur H2D dan D2H secara terpisah pada CUDA.
* **Spesifikasi perangkat:** CPU, core/thread, RAM, GPU, VRAM, OS, dan CUDA Toolkit.
* **Speedup:**
  $$\text{Speedup} = \frac{T_{\text{serial}}}{T_{\text{parallel}}}$$
  Contoh hipotetis: Serial 100 ms, OpenMP 30 ms $\to$ speedup $3{,}33\times$.
* **Efisiensi:**
  $$\text{Efisiensi} = \left(\frac{\text{Speedup}}{P}\right) \times 100\%$$
  $P$ = jumlah thread atau unit pemrosesan yang digunakan.

---

## Slide 17 — 15. Pengaruh Ukuran Data (N)
| Percobaan | Ukuran $N$ | Kategori |
| :---: | :---: | :--- |
| 1 | 1.000 | Kecil |
| 2 | 10.000 | Kecil–menengah |
| 3 | 100.000 | Menengah |
| 4 | 1.000.000 | Besar |
| 5 | 10.000.000 | Sangat besar |

* **Data kecil:** Overhead thread dan transfer dapat lebih besar daripada waktu hitung.
* **Data besar:** Paralelisme berpotensi memberi keuntungan jika perangkat dan implementasi sesuai.
* Lakukan beberapa pengulangan; pisahkan warm-up dari hasil pengukuran.

---

## Slide 18 — 16. Format Tabel Hasil Eksperimen
| $N$ | Serial (ms) | OpenMP (ms) | CUDA Kernel (ms) | CUDA Total (ms) |
| :---: | :---: | :---: | :---: | :---: |
| 1.000 | ... | ... | ... | ... |
| 10.000 | ... | ... | ... | ... |
| 100.000 | ... | ... | ... | ... |
| 1.000.000 | ... | ... | ... | ... |
| 10.000.000 | ... | ... | ... | ... |

* Catat tipe CPU, jumlah core/thread, kapasitas RAM, tipe GPU, VRAM, sistem operasi, versi driver, dan CUDA Toolkit.

---

## Slide 19 — 17. Analisis dan Pembahasan
* Mengapa Serial lebih sederhana dan cocok menjadi baseline?
* Bagaimana OpenMP membagi iterasi loop ke beberapa thread?
* Apa fungsi `blockIdx`, `blockDim`, dan `threadIdx` pada CUDA?
* Mengapa hasil ketiga metode harus divalidasi?
* Pada ukuran data berapa metode paralel mulai menguntungkan?
* Mengapa CUDA terkadang lebih lambat daripada Serial?
* Apakah CUDA selalu lebih cepat daripada OpenMP? Buktikan dari data.

---

## Slide 20 — 18. Kesimpulan
* Serial menghitung elemen secara berurutan menggunakan satu alur eksekusi.
* OpenMP membagi iterasi ke beberapa thread CPU.
* CUDA menggunakan thread GPU untuk menjalankan operasi data-paralel.
* Ketiga metode harus menghasilkan vektor $C$ yang sama.
* Performa dipengaruhi ukuran data, perangkat, konfigurasi thread, dan overhead.
* Tidak ada metode yang selalu paling cepat untuk semua ukuran data.
* **Kunci praktikum:** hasil benar + pengukuran adil + analisis berbasis data.

---

## Slide 21 — 19. Tugas Praktikum Mahasiswa
### Instruksi pengerjaan
1. Implementasikan Serial, OpenMP, dan CUDA.
2. Uji $N = 1.000$ hingga $10.000.000$.
3. Catat waktu komputasi dan transfer.
4. Validasi seluruh hasil.
5. Buat tabel dan grafik perbandingan.
6. Analisis hasil eksperimen.

### Luaran praktikum
* Source code ketiga metode
* Screenshot eksekusi
* Tabel hasil eksperimen
* Grafik waktu eksekusi
* Spesifikasi perangkat
* Laporan analisis dan kesimpulan

**Pertanyaan utama:** metode mana yang paling efektif pada perangkat dan ukuran data yang diuji?

---

## Slide 22 — 20. Penekanan Akhir
* Jangan hanya mencari metode dengan waktu paling kecil.
* Mahasiswa harus membuktikan hasil perhitungan benar, pengukuran dilakukan secara adil, dan perbedaan performa dapat dijelaskan berdasarkan data eksperimen.
* **Diskusi:** Apa yang terjadi jika $N = 8$ dibandingkan dengan $N = 10.000.000$?