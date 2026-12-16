# Latihan 1 - Hukum Amdahl (Hal. 11 & Hal. 30)
def amdahl_speedup(P, N):
    return 1.0 / ((1.0 - P) + P / N)

for P in [0.70, 0.90, 0.95]:
    print(f"\nP = {P:.2f} | S_max = {1 / (1 - P):.2f}x")
    for N in [1, 2, 4, 8, 16]:
        s = amdahl_speedup(P, N)
        print(f"Core={N:2d} | Speedup={s:5.2f}x | Efisiensi={s / N:6.1%}")
