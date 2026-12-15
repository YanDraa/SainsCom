# Product Requirements Document (PRD)
## Workflow Praktikum & Proyek Mini — HPC, Paralelisasi, dan Studi Kasus Penjumlahan Vektor

---

## 1. Ringkasan Eksekutif
Dokumen ini menjadi panduan kerja (*blueprint*) untuk menyelesaikan dua paket tugas praktikum berbasis dua materi referensi:
1. **Workflow 1 (`HPC/`):** Mengacu pada `meeting_14_hpc_dan_paralelisasi_lengkap.md` (33 Halaman — Latihan Praktikum Hal. 30 & Tugas Proyek Mini Hal. 31).
2. **Workflow 2 (`StudyCase/`):** Mengacu pada `studi_kasus_penjumlahan_vektor_serial_openmp_dan_cuda_lengkap.md` (22 Slide — Studi Kasus Penjumlahan Vektor Serial, OpenMP, dan CUDA).

---

## 2. Strategi Lingkungan Eksekusi (Lokal vs Google Colab)

Karena laptop lokal (**Intel Core i5-8250U 4C/8T, RAM 8 GB, NVIDIA MX130 2 GB**) belum memiliki toolchain `gcc`/`g++`, `mpicc`, dan `nvcc` (CUDA Toolkit) serta untuk menghindari instalasi berat (> 5–10 GB), digunakan strategi **Hybrid (Google Colab + Lokal)**:

| Komponen Tugas | Lingkungan Disarankan | Alasan |
| :--- | :--- | :--- |
| **HPC — Latihan 1 (Amdahl)** | Lokal (Python 3.12) / Colab | Perhitungan matematis sangat ringan (< 1 detik). |
| **HPC — Latihan 2 (OpenMP C)** | **Google Colab** | `gcc -fopenmp` sudah tersedia di Linux Colab tanpa install lokal. |
| **HPC — Latihan 3 (MPI C)** | **Google Colab** | OpenMPI (`mpicc`, `mpirun`) dapat diinstal/dijalankan cepat di Colab (`--allow-run-as-root --oversubscribe`). |
| **HPC — Latihan 4 (CUDA C)** | **Google Colab (GPU T4)** | `nvcc` + GPU NVIDIA T4 (16 GB VRAM) siap pakai tanpa install CUDA Toolkit lokal. |
| **HPC — Proyek Mini** | Lokal (Python `multiprocessing`) **atau** Colab | Laptop lokal (4 core / 8 thread) ideal untuk menguji skalabilitas 1, 2, 4, 8 worker pada Python `multiprocessing`. |
| **StudyCase — Serial, OpenMP, CUDA** | **Google Colab (GPU T4)** | Wajib dijalankan pada **satu perangkat/mesin yang sama** agar perbandingan Serial vs OpenMP vs CUDA adil untuk $N = 1.000$ hingga $10.000.000$. |

---

## 3. Struktur Folder & Deliverables

```text
Sains Kom/
├── PRD.md                                  # Dokumen PRD ini
├── HPC/
│   ├── latihan/
│   │   ├── latihan1_amdahl.py              # Script perhitungan & tabel Amdahl (P = 0.7, 0.9, 0.95)
│   │   ├── latihan2_openmp_reduction.c     # Loop penjumlahan array OpenMP reduction (1, 2, 4, 8 thread)
│   │   ├── latihan3_mpi_hello.c            # MPI Hello World (1, 2, 4 proses)
│   │   ├── latihan4_cuda_vector_add.cu     # Kernel vector addition + anotasi host/device/grid/block/thread
│   │   └── HPC_Latihan_Colab.ipynb         # Notebook siap jalan di Google Colab untuk Latihan 1–4
│   ├── proyek_mini/
│   │   ├── proyek_mini_benchmark.py        # Implementasi Serial vs Paralel (multiprocessing) + validasi + grafik
│   │   ├── results/                        # CSV hasil benchmark & grafik PNG (waktu, speedup, efisiensi)
│   │   └── Laporan_Proyek_Mini.md          # Laporan 4–6 halaman (algoritma, kode, spek, hasil, analisis, kesimpulan)
│   └── README.md                           # Panduan singkat menjalankan seluruh file di folder HPC
│
└── StudyCase/
    ├── src/
    │   ├── vector_add_serial.cpp           # Implementasi C++ Serial (alokasi dinamis, warm-up, validasi)
    │   ├── vector_add_openmp.cpp           # Implementasi C++ OpenMP (alokasi dinamis, warm-up, validasi)
    │   ├── vector_add_cuda.cu              # Implementasi CUDA (H2D, Kernel, D2H, Total, error checking, validasi)
    │   └── benchmark_all.sh                # Script otomatisasi kompilasi & pengujian N = 1.000 s.d. 10.000.000
    ├── StudyCase_VectorAdd_Colab.ipynb     # Notebook siap jalan di Google Colab (GPU T4) + generator grafik
    ├── results/                            # CSV hasil eksperimen, grafik perbandingan, & folder screenshot
    ├── Laporan_Studi_Kasus.md              # Laporan lengkap (tabel Slide 18, jawaban Slide 19/21/22, kesimpulan)
    └── README.md                           # Panduan menjalankan eksperimen di Google Colab
```

---

## 4. Spesifikasi Detail Kebutuhan

### 4.1 Workflow 1: Folder `HPC/` (Pertemuan 14)

#### A. Latihan Praktikum (Halaman 30)
1. **Latihan 1 — Hukum Amdahl:**
   * Hitung Speedup $S(N)$ dan Efisiensi $E(N)$ untuk $P \in \{0{,}7;\; 0{,}9;\; 0{,}95\}$ pada $N \in \{1, 2, 4, 8, 16\}$, serta $S_{\max} = \frac{1}{1-P}$.
   * Output: Tabel numerik + grafik kurva Speedup & Efisiensi.
2. **Latihan 2 — OpenMP Reduction:**
   * Implementasi penjumlahan array besar menggunakan `#pragma omp parallel for reduction(+:total)` dalam bahasa C.
   * Uji pada `1, 2, 4, 8` thread; catat waktu eksekusi, speedup, efisiensi, dan validitas hasil terhadap versi serial.
3. **Latihan 3 — MPI Hello World:**
   * Implementasi `MPI_Init`, `MPI_Comm_rank`, `MPI_Comm_size`, `MPI_Finalize`.
   * Jalankan dengan `1, 2, 4` proses; amati urutan output, nilai `rank`, dan ukuran communicator (`size`).
4. **Latihan 4 — Identifikasi Komponen GPU (Vector Addition):**
   * Dokumentasikan dan beri anotasi jelas pada kode `vector_add.cu` untuk: `host`, `device`, `kernel`, `grid`, `block`, dan `thread` beserta rumus indeks global `blockIdx.x * blockDim.x + threadIdx.x`.
5. **Analisis Latihan (Hal. 30):**
   * Bandingkan waktu, speedup, efisiensi, validitas hasil, dan jelaskan penyebab apabila versi paralel lebih lambat (overhead thread/proses, granularity terlalu kecil, memory bottleneck).

#### B. Tugas Proyek Mini (Halaman 31)
* **Masalah Numerik (rekomendasi default):** Estimasi $\pi$ dengan Metode **Monte Carlo** atau **Penjumlahan Array Besar / Komputasi Numerik Berat** (CPU-bound agar speedup terlihat jelas).
* **Implementasi:** Baseline Serial + Paralel (`Python multiprocessing` dengan `ProcessPoolExecutor` dan guard `if __name__ == '__main__':`).
* **Skenario Uji:**
  * Minimal 3 ukuran input (misal: `1.000.000`, `10.000.000`, `50.000.000` sampel).
  * Variasi worker: `1, 2, 4, 8` proses.
  * Pengulangan beberapa kali (ambil median/rata-rata) + validasi hasil.
* **Laporan 4–6 Halaman (`Laporan_Proyek_Mini.md`):**
  * Memuat: (1) Deskripsi & Algoritma, (2) Potongan Kode Serial & Paralel, (3) Konfigurasi Perangkat, (4) Tabel & Grafik Waktu Eksekusi, Speedup, Efisiensi, (5) Analisis Overhead & Bottleneck, (6) Kesimpulan.

---

### 4.2 Workflow 2: Folder `StudyCase/` (Penjumlahan Vektor)

#### A. Implementasi & Metodologi Pengukuran (Slide 7, 9, 12, 13, 15, 16)
* Operasi: $C[i] = A[i] + B[i]$ untuk $i = 0, \dots, N-1$.
* **Alokasi Dinamis:** Menggunakan `std::vector` / `malloc` (bukan array statis stack) agar aman hingga $N = 10.000.000$.
* **Pengukuran Adil:**
  * Lakukan *warm-up* sebelum pengukuran inti.
  * Ulangi pengukuran (misal 5 kali) lalu hitung rata-rata/median.
  * **CUDA:** Ukur terpisah **Alokasi**, **H2D**, **Kernel** (menggunakan `cudaEvent_t`), **D2H**, dan **CUDA Total (end-to-end)**.
* **Validasi:** Cek setiap elemen $C_{\text{parallel}}[i] == C_{\text{serial}}[i]$ (integer) atau $|C_{\text{serial}}[i] - C_{\text{parallel}}[i]| \le 10^{-5}$ (float) untuk setiap $N$ dan setiap pengulangan.

#### B. Skenario Uji & Format Tabel Wajib (Slide 17 & 18)
* 5 ukuran data: `1.000`, `10.000`, `100.000`, `1.000.000`, `10.000.000`.
* Tabel wajib:
  `| N | Serial (ms) | OpenMP (ms) | CUDA Kernel (ms) | CUDA Total (ms) |`
  *(dilengkapi tabel tambahan: breakdown H2D/D2H, Speedup, Efisiensi, dan status Validasi).*

#### C. Analisis & Pertanyaan Wajib (Slide 19, 21, 22)
Laporan (`Laporan_Studi_Kasus.md`) wajib menjawab seluruh pertanyaan berikut berbasis data eksperimen:
1. Mengapa Serial lebih sederhana dan cocok menjadi baseline?
2. Bagaimana OpenMP membagi iterasi loop ke beberapa thread?
3. Apa fungsi `blockIdx`, `blockDim`, dan `threadIdx` pada CUDA?
4. Mengapa hasil ketiga metode harus divalidasi?
5. Pada ukuran data berapa metode paralel mulai menguntungkan?
6. Mengapa CUDA terkadang lebih lambat daripada Serial?
7. Apakah CUDA selalu lebih cepat daripada OpenMP? (Buktikan dari data).
8. **Pertanyaan Utama (Slide 21):** Metode mana yang paling efektif pada perangkat dan ukuran data yang diuji?
9. **Diskusi (Slide 22):** Apa yang terjadi jika $N = 8$ dibandingkan dengan $N = 10.000.000$?

---

## 5. Kriteria Keberhasilan (Acceptance Criteria)
- [ ] Seluruh kode di `HPC/` dan `StudyCase/` bebas error kompilasi/sintaks dan menyertakan validasi hasil.
- [ ] Tersedia notebook `.ipynb` siap unggah ke Google Colab untuk seluruh bagian C/OpenMP/MPI/CUDA sehingga tidak membebani laptop lokal.
- [ ] Data eksperimen lokal (Amdahl & Proyek Mini) telah dijalankan, menghasilkan tabel & grafik PNG nyata.
- [ ] Laporan untuk kedua folder terstruktur rapi sesuai seluruh poin yang diminta di kedua file MD (termasuk tempat screenshot eksekusi Colab & spesifikasi perangkat Colab/lokal).

