# Sesion de depuracion: calculo del digito verificador en validacion.asm
# Uso: gdb -q -batch -x depuracion/curp.gdb ./depura_curp
# Las lineas 75 y 81 de src/validacion.asm son "mov eax, r8d" (fin del ciclo)
# y "sub eax, edx" (complemento a 10).
set disassembly-flavor intel
set disable-randomization off
break validacion.asm:75
break validacion.asm:81
run
printf "Fin del ciclo: suma r8 = %d, posiciones rcx = %d, peso r9 = %d\n", $r8, $rcx, $r9
continue
printf "Antes del SUB: eax = %d (constante), residuo edx = %d\n", $eax, $edx
stepi
printf "Despues del SUB: eax = 10 - residuo = %d\n", $eax
x/4i $pc
continue
