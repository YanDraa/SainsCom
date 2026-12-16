"""
Tugas Proyek Mini (Hal. 27 & Hal. 31)
Estimasi Nilai Pi dengan Metode Monte Carlo: Serial vs Python Multiprocessing.
"""
import math
import random
import time
from concurrent.futures import ProcessPoolExecutor

CHUNKS = 16


def hitung_kuadran(tugas):
    sampel, seed = tugas
    rng = random.Random(seed)
    rand = rng.random
    return sum(1 for _ in range(sampel) if rand() ** 2 + rand() ** 2 <= 1.0)


def buat_tugas(N):
    q, sisa = divmod(N, CHUNKS)
    return [(q + (1 if i < sisa else 0), 2026 + i) for i in range(CHUNKS)]


if __name__ == "__main__":
    import matplotlib.pyplot as plt

    sizes = [1_000_000, 10_000_000, 40_000_000]
    workers_list = [1, 2, 4, 8]
    hasil = []

    for N in sizes:
        tugas = buat_tugas(N)

        t0 = time.perf_counter()
        hits_ser = sum(hitung_kuadran(t) for t in tugas)
        t_ser = time.perf_counter() - t0
        pi_ser = 4.0 * hits_ser / N

        print(f"\n=== N = {N:,} | Pi Serial = {pi_ser:.6f} | Waktu = {t_ser:.3f}s ===")
        hasil.append((N, "Serial", 1, t_ser, 1.0, 100.0))

        for w in workers_list:
            t0 = time.perf_counter()
            with ProcessPoolExecutor(max_workers=w) as pool:
                hits_par = sum(pool.map(hitung_kuadran, tugas))
            t_par = time.perf_counter() - t0

            speedup = t_ser / t_par
            eff = (speedup / w) * 100.0
            valid = (hits_par == hits_ser) and (abs(4.0 * hits_par / N - math.pi) < 0.01)
            print(f"Worker={w} | Waktu={t_par:6.3f}s | Speedup={speedup:5.2f}x | "
                  f"Efisiensi={eff:6.1f}% | {'VALID' if valid else 'TIDAK VALID'}")
            hasil.append((N, f"Paralel ({w})", w, t_par, speedup, eff))

    # Grafik Waktu Eksekusi
    fig1, ax1 = plt.subplots(figsize=(8, 4.5))
    for label in ["Serial", "Paralel (1)", "Paralel (2)", "Paralel (4)", "Paralel (8)"]:
        pts = [r for r in hasil if r[1] == label]
        ax1.plot([f"{r[0]:,}" for r in pts], [r[3] for r in pts], marker="o", label=label)
    ax1.set_title("Waktu Eksekusi Monte Carlo Pi")
    ax1.set_xlabel("Jumlah Sampel (N)")
    ax1.set_ylabel("Waktu (detik)")
    ax1.grid(True, linestyle="--", alpha=0.4)
    ax1.legend()
    fig1.tight_layout()
    fig1.savefig("waktu_eksekusi.png", dpi=150)

    # Grafik Speedup & Efisiensi
    fig2, axes = plt.subplots(1, 2, figsize=(11, 4.5))
    for N in sizes:
        pts = [r for r in hasil if r[0] == N and r[1] != "Serial"]
        ws = [r[2] for r in pts]
        axes[0].plot(ws, [r[4] for r in pts], marker="o", label=f"N={N:,}")
        axes[1].plot(ws, [r[5] for r in pts], marker="s", label=f"N={N:,}")
    axes[0].plot(workers_list, workers_list, ":", color="gray", label="Ideal")
    axes[0].set_title("Speedup"); axes[0].set_xlabel("Worker"); axes[0].set_ylabel("Speedup (x)")
    axes[1].set_title("Efisiensi (%)"); axes[1].set_xlabel("Worker"); axes[1].set_ylabel("Efisiensi (%)")
    for ax in axes:
        ax.set_xticks(workers_list); ax.grid(True, linestyle="--", alpha=0.4); ax.legend()
    fig2.tight_layout()
    fig2.savefig("speedup_efisiensi.png", dpi=150)
    print("\nGrafik tersimpan: waktu_eksekusi.png & speedup_efisiensi.png")
