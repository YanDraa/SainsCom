# Folder HPC — Pertemuan 14

Referensi: [meeting_14_hpc_dan_paralelisasi_lengkap.md](../meeting_14_hpc_dan_paralelisasi_lengkap.md)

## Isi Folder
- `latihan/` (Hal. 30):
  - `latihan1_amdahl.py` — Perhitungan Hukum Amdahl ($P = 0{,}7;\; 0{,}9;\; 0{,}95$ untuk $N = 1, 2, 4, 8, 16$).
  - `latihan2_openmp_reduction.c` — Penjumlahan array dengan `#pragma omp parallel for reduction(+:total)` untuk 1, 2, 4, 8 thread.
  - `latihan3_mpi_hello.c` — Program MPI Hello World untuk 1, 2, 4 proses.
  - `latihan4_cuda_vector_add.cu` — Vector addition CUDA + komentar identifikasi komponen GPU.
  - `HPC_Latihan_Colab.ipynb` — Notebook Google Colab (**Runtime: T4 GPU**) untuk Latihan 1–4.
- `proyek_mini/` (Hal. 31):
  - `proyek_mini_monte_carlo.py` — Estimasi $\pi$ Monte Carlo (Serial vs `ProcessPoolExecutor` 1, 2, 4, 8 worker pada 3 ukuran input + grafik PNG).
  - `HPC_ProyekMini_Colab.ipynb` — Notebook Google Colab untuk menjalankan Proyek Mini.
