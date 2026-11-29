/* medicion.c - compara DIV con multiplicacion por el inverso para calcular x mod 10 */
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <time.h>
uint64_t suma_residuos_div(const uint64_t *v, uint64_t n);
uint64_t suma_residuos_mul(const uint64_t *v, uint64_t n);
#define N 10000000
static double ahora(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec + t.tv_nsec / 1e9; }
int main(void) {
    uint64_t *v = malloc(N * sizeof *v), ref = 0;
    srand(2026);
    for (int i = 0; i < N; i++) {
        v[i] = ((uint64_t)rand() << 33) ^ ((uint64_t)rand() << 2) ^ (uint64_t)rand();
        if (i < 8) v[i] = (uint64_t[]){0, 9, 10, UINT64_MAX, UINT64_MAX - 1, 1234567890123ULL, 99, 100}[i];
        ref += v[i] % 10;
    }
    double md = 1e9, mm = 1e9; uint64_t rd = 0, rm = 0;
    for (int r = 0; r < 7; r++) {
        double t = ahora(); rd = suma_residuos_div(v, N); t = ahora() - t; if (t < md) md = t;
        t = ahora(); rm = suma_residuos_mul(v, N); t = ahora() - t; if (t < mm) mm = t;
    }
    printf("10,000,000 valores de 64 bits, mejor de 7 repeticiones\n");
    printf("DIV                     %7.2f ms  %5.2f ns/valor\n", md * 1e3, md * 1e9 / N);
    printf("MUL por el inverso      %7.2f ms  %5.2f ns/valor  (%.1fx mas rapido)\n", mm * 1e3, mm * 1e9 / N, md / mm);
    printf("resultados iguales a C: %s\n", (rd == ref && rm == ref) ? "si" : "NO");
    return rd != ref || rm != ref;
}
