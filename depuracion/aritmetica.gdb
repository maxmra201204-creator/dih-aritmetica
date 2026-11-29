# Sesion de depuracion: resultados de MUL y DIV en aritmetica.asm
# Uso: gdb -q -batch -x depuracion/aritmetica.gdb ./aritmetica
set disassembly-flavor intel
set disable-randomization off
break paso_mul
break paso_div
run > /dev/null
printf "Despues de MUL: rdx:rax = %lu:%lu  (rbx = %lu)\n", $rdx, $rax, $rbx
info registers rax rdx
continue
printf "Despues de DIV: cociente rax = %ld, residuo rdx = %ld\n", $rax, $rdx
x/3i $pc
