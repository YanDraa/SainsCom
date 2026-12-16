/* Latihan 3 - Program MPI Hello World (Hal. 19 & Hal. 30)
 * Kompilasi : mpicc latihan3_mpi_hello.c -o latihan3_mpi_hello
 * Jalankan  : mpirun -np 1 ./latihan3_mpi_hello  (uji juga -np 2 dan -np 4)
 */
#include <stdio.h>
#include <mpi.h>

int main(int argc, char **argv) {
    int rank, size;
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    printf("Halo dari proses %d dari %d proses\n", rank, size);
    MPI_Finalize();
    return 0;
}
