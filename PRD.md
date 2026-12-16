# Product Requirements Document (PRD)
## Workflow Praktikum & Proyek Mini — HPC, Paralelisasi, dan Studi Kasus Penjumlahan Vektor

---

## 1. Ringkasan Eksekutif
Dokumen ini menjadi panduan kerja (*blueprint*) untuk menyelesaikan dua paket tugas praktikum berbasis dua materi referensi (fokus pada **source code, notebook eksekusi, data CSV, dan grafik PNG**, **tanpa membuat file laporan akhir**):
1. **Workflow 1 (`HPC/`):** Mengacu pada `meeting_14_hpc_dan_paralelisasi_lengkap.md` (33 Halaman — Latihan Praktikum Hal. 30 & Tugas Proyek Mini Hal. 31).
2. **Workflow 2 (`StudyCase/`):** Mengacu pada `studi_kasus_penjumlahan_vektor_serial_openmp_dan_cuda_lengkap.md` (22 Slide — Studi Kasus Penjumlahan Vektor Serial, OpenMP, dan CUDA).

---

## 2. Strategi Lingkungan Eksekusi (Lokal vs Google Colab)

Karena laptop lokal (**Intel Core i5-8250U 4C/8T, RAM 7,88 GB, NVIDIA GeForce MX130 2 GB**) belum memiliki toolchain `gcc`/`g++`, `mpicc`, dan `nvcc` (CUDA Toolkit) serta untuk menghindari instalasi berat (> 5–10 GB), digunakan strategi **Hybrid (Google Colab + Lokal)**:

| Komponen Tugas | Lingkungan Eksekusi | Alasan |
| :--- | :--- | :--- |
| **HPC — Latihan 1 (Amdahl)** | Lokal (Python 3.12) & Colab | Perhitungan matematis ringan (< 1 detik), langsung dieksekusi lokal menghasilkan CSV & grafik. |
| **HPC — Latihan 2 (OpenMP C)** | **Google Colab** | `gcc -fopenmp` tersedia bawaan di Linux Colab tanpa instalasi lokal. |
| **HPC — Latihan 3 (MPI C)** | **Google Colab** | OpenMPI (`mpicc`, `mpirun`) diinstal cepat di Colab (`--allow-run-as-root --oversubscribe`). |
| **HPC — Latihan 4 (CUDA C)** | **Google Colab (GPU T4)** | `nvcc` + GPU NVIDIA T4 (16 GB VRAM) siap pakai tanpa install CUDA Toolkit lokal. |
| **HPC — Proyek Mini (Monte Carlo $\pi$)** | **Lokal (Python 3.12 `multiprocessing`)** | Laptop lokal memiliki **4 core fisik / 8 logical thread**, jauh lebih ideal dibanding Colab Free (2 vCPU) untuk melihat skalabilitas 1, 2, 4, dan 8 worker. |
| **StudyCase — Serial, OpenMP, CUDA** | **Google Colab (GPU T4)** | Wajib dijalankan pada **satu perangkat/mesin yang sama** agar perbandingan Serial vs OpenMP vs CUDA adil untuk $N = 8$ serta $N = 1.000$ hingga $10.000.000$. |

> **Catatan Limitasi Colab Free (2 vCPU):** Runtime gratis Colab umumnya menyediakan 2 vCPU, sehingga pada pengujian OpenMP 4 atau 8 thread di Colab dapat terjadi *oversubscription* (performa stagnan/menurun). Hal ini tetap dicatat dan dipisahkan dalam eksperimen.

---

## 3. Struktur Folder & Deliverables

```text
Sains Kom/
├── PRD.md                                      # Dokumen PRD ini
├── HPC/
│   ├── README.md                               # Panduan menjalankan Latihan 1–4 & Proyek Mini
│   ├── latihan/
│   │   ├── latihan1_amdahl.py                  # Script perhitungan Amdahl (P = 0.7, 0.9, 0.95; N = 1..16)
│   │   ├── latihan2_openmp_reduction.c         # Penjumlahan array dinamis OpenMP reduction (1, 2, 4, 8 thread)
│   │   ├── latihan3_mpi_hello.c                # MPI Hello World (1, 2, 4 proses)
│   │   ├── latihan4_cuda_vector_add.cu         # Vector addition CUDA + anotasi host/device/grid/block/thread
│   │   ├── HPC_Latihan_Colab.ipynb             # Notebook Colab (Latihan 1–4, auto-spek, CSV, grafik & catatan)
│   │   └── results/                            # CSV & grafik PNG hasil Latihan (Amdahl terisi lokal)
│   └── proyek_mini/
│       ├── proyek_mini_monte_carlo.py          # Estimasi pi Monte Carlo (Serial vs multiprocessing)
│       └── results/                            # CSV & grafik PNG waktu, speedup, efisiensi + ringkasan spek
│
└── StudyCase/
    ├── README.md                               # Panduan menjalankan Studi Kasus di Google Colab
    ├── src/
    │   ├── vector_add_serial.cpp               # Implementasi C++ Serial (alokasi dinamis, warm-up, validasi)
    │   ├── vector_add_openmp.cpp               # Implementasi C++ OpenMP (alokasi dinamis, warm-up, validasi)
    │   ├── vector_add_cuda.cu                  # Implementasi CUDA (Alloc, H2D, Kernel, D2H, Total, error check, validasi)
    │   └── benchmark_all.sh                    # Script kompilasi (-O2) & benchmark N = 8, 1.000 s.d. 10.000.000
    ├── StudyCase_VectorAdd_Colab.ipynb         # Notebook Colab GPU T4 + auto-capture spek + parser tabel & grafik
    └── results/                                # Tempat CSV hasil eksperimen, grafik PNG, & screenshot eksekusi
```

---

## 4. Spesifikasi Detail Kebutuhan

### 4.1 Workflow 1: Folder `HPC/` (Pertemuan 14)

#### A. Latihan Praktikum (Halaman 30)
1. **Latihan 1 — Hukum Amdahl (`latihan1_amdahl.py`):**
   * Hitung Speedup $S(N)$ dan Efisiensi $E(N)$ untuk $P \in \{0{,}7;\; 0{,}9;\; 0{,}95\}$ pada $N \in \{1, 2, 4, 8, 16\}$, serta $S_{\max} = \frac{1}{1-P}$.
   * Output: Tabel terminal, ekspor `amdahl_results.csv`, dan grafik `amdahl_curves.png` (kurva Speedup & Efisiensi).
2. **Latihan 2 — OpenMP Reduction (`latihan2_openmp_reduction.c`):**
   * Implementasi **penjumlahan elemen array** besar (`double *arr`) menggunakan `#pragma omp parallel for reduction(+:total)` (sesuai soal Hal. 30, bukan deret harmonik).
   * Memuat baseline serial untuk perbandingan, warm-up, pengulangan beberapa kali, uji `1, 2, 4, 8` thread, perhitungan Speedup & Efisiensi, serta validasi numerik terhadap hasil serial.
3. **Latihan 3 — MPI Hello World (`latihan3_mpi_hello.c`):**
   * Implementasi `MPI_Init`, `MPI_Comm_rank`, `MPI_Comm_size`, `MPI_Finalize`.
   * Dijalankan pada `1, 2, 4` proses; menampilkan `rank`, `size`, dan nama host/node untuk pengamatan urutan output non-deterministik.
4. **Latihan 4 — Identifikasi Komponen GPU (`latihan4_cuda_vector_add.cu`):**
   * Anotasi lengkap di dalam kode untuk komponen: **Host**, **Device**, **Kernel**, **Grid**, **Block**, dan **Thread**, rumus `blockIdx.x * blockDim.x + threadIdx.x`, error checking CUDA, dan validasi hasil terhadap CPU.
5. **Catatan Penjelasan Latihan:**
   * Penjelasan singkat identifikasi komponen GPU & penyebab versi paralel dapat lebih lambat diletakkan di komentar kode dan sel Markdown di `HPC_Latihan_Colab.ipynb` (tanpa file laporan terpisah).

#### B. Tugas Proyek Mini (Halaman 31)
* **Masalah Numerik Terpilih:** **Estimasi $\pi$ dengan Metode Monte Carlo** (dipilih karena murni *compute-bound*, minim komunikasi antar-proses, dan validasi terhadap $\pi$ jelas).
* **Implementasi (`proyek_mini_monte_carlo.py`):**
  * Baseline Serial (Python) + Paralel menggunakan `concurrent.futures.ProcessPoolExecutor` dengan guard `if __name__ == '__main__':` (wajib di Windows).
  * Setiap worker menggunakan RNG independen ter-seed per chunk (`numpy` atau PRNG cepat berbasis blok vektor/integer agar pengukuran bersih dan deterministik).
* **Skenario Uji:**
  * Minimal 3 ukuran input: `1.000.000`, `10.000.000`, dan `40.000.000` sampel titik.
  * Variasi worker: `1, 2, 4, 8` proses.
  * Warm-up + pengulangan (mis. 3 kali, ambil median & rata-rata) + validasi nilai estimasi $\pi$.
* **Luaran:**
  * Data lengkap tersimpan ke `results/monte_carlo_results.csv` dan `results/system_info.txt`.
  * Grafik PNG (`waktu_eksekusi.png`, `speedup_efisiensi.png`) otomatis dihasilkan.

---

### 4.2 Workflow 2: Folder `StudyCase/` (Penjumlahan Vektor)

#### A. Implementasi & Metodologi Pengukuran (Slide 7, 9, 12, 13, 15, 16)
* Operasi: $C[i] = A[i] + B[i]$ untuk $i = 0, \dots, N-1$ dengan **tipe data `int`** (konsisten dengan contoh Slide 4, 7, 9, 12, 15; aturan toleransi float $\varepsilon = 10^{-5}$ tetap didokumentasikan di catatan notebook).
* **Alokasi Dinamis:** Menggunakan `std::vector<int>` / `malloc` agar aman hingga $N = 10.000.000$.
* **Kompilasi Setara:** Flag optimasi `-O2` pada `g++` (Serial & OpenMP) dan `nvcc` (CUDA), disertai makro `CUDA_CHECK(...)` pada setiap panggilan API CUDA.
* **Pengukuran Adil:**
  * Melakukan *warm-up* sebelum loop pengukuran.
  * Mengulang pengukuran (default 5 kali) dan mencatat nilai median & rata-rata.
  * **CUDA:** Mengukur terpisah **Alokasi GPU**, **H2D**, **Kernel** (menggunakan `cudaEvent_t`), **D2H**, dan **CUDA Total (end-to-end)**.
* **Validasi:** Memverifikasi seluruh elemen `C[i] == A[i] + B[i]` (dan membandingkan terhadap referensi CPU) pada setiap $N$ dan setiap pengulangan, mencetak `HASIL VALID` / `HASIL TIDAK VALID`.

#### B. Skenario Uji & Format Output (Slide 17, 18, 22)
* Pengujian verifikasi contoh Slide 4 & 22: **$N = 8$** (`A = {10..80}`, `B = {1..8}`).
* 5 ukuran data utama: **`1.000`**, **`10.000`**, **`100.000`**, **`1.000.000`**, dan **`10.000.000`**.
* Format tabel utama yang diekspor notebook Colab:
  `| N | Serial (ms) | OpenMP (ms) | CUDA Kernel (ms) | CUDA Total (ms) |`
  *(dilengkapi tabel breakdown Alloc/H2D/Kernel/D2H, Speedup, Efisiensi, dan status Validasi)*.
* **Auto-Capture Spesifikasi Perangkat:** Notebook Colab otomatis mencatat CPU (`lscpu`), RAM (`free -h`), GPU & Driver (`nvidia-smi`), `nvcc --version`, `g++ --version`, dan OS (`uname -a`).

---

## 5. Alur Eksekusi & Kriteria Keberhasilan
1. **Tahap 1 (Eksekusi Sekarang — Lokal):**
   - [ ] Seluruh source code `HPC/` dan `StudyCase/` selesai dibuat dan divalidasi sintaksnya.
   - [ ] `HPC/latihan/latihan1_amdahl.py` dijalankan lokal → `amdahl_results.csv` dan grafik PNG tersedia.
   - [ ] `HPC/proyek_mini/proyek_mini_monte_carlo.py` dijalankan lokal → `monte_carlo_results.csv`, grafik PNG, dan info hardware lokal tersedia.
   - [ ] Kedua notebook Colab (`.ipynb`) valid secara struktur JSON dan siap diunggah ke Google Colab (Runtime GPU T4).
2. **Tahap 2 (Dijalankan User di Google Colab):**
   - [ ] Menjalankan `HPC_Latihan_Colab.ipynb` untuk mendapatkan output aktual OpenMP, MPI, dan CUDA beserta screenshot/CSV/grafiknya.
   - [ ] Menjalankan `StudyCase_VectorAdd_Colab.ipynb` dengan runtime **T4 GPU** untuk mendapatkan tabel eksperimen lengkap, grafik PNG, dan spesifikasi perangkat Colab.
