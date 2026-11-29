/* depura_curp.c - programa minimo para depurar curp_digito con gdb */
#include <stdio.h>
int curp_digito(const char *curp);
int main(void) {
    const char *curp = "BOXW310820HNERXN09";
    printf("digito verificador de %s: %d\n", curp, curp_digito(curp));
    return 0;
}
