# Folder StudyCase — Penjumlahan Vektor (Serial, OpenMP, CUDA)

Referensi: [studi_kasus_penjumlahan_vektor_serial_openmp_dan_cuda_lengkap.md](../studi_kasus_penjumlahan_vektor_serial_openmp_dan_cuda_lengkap.md)

## Isi Folder
- `src/`
  - `vector_add_serial.cpp` — Implementasi Serial C++ ($N = 8$ dan $N = 1.000 \dots 10.000.000$).
  - `vector_add_openmp.cpp` — Implementasi OpenMP C++ (`#pragma omp parallel for`).
  - `vector_add_cuda.cu` — Implementasi CUDA (`Alloc`, `H2D`, `Kernel`, `D2H`, `Total`, validasi).
- `StudyCase_VectorAdd_Colab.ipynb` — Notebook Google Colab (**Runtime: T4 GPU**) untuk kompilasi, benchmark, penyusunan tabel Slide 18, dan pembuatan grafik PNG.
