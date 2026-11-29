# Makefile - Instrucciones aritmeticas para validacion de identidades
# (Digital Identity Hub)
ASFLAGS = -f elf64 -g -F dwarf
CFLAGS  = -O2 -Wall

all: aritmetica libvalidacion.so medicion depura_curp

# Ensamblado de cualquier archivo de src/ (con listado .lst para revision)
%.o: src/%.asm
	nasm $(ASFLAGS) $< -o $@ -l $*.lst

# Programa de demostracion (sin libc)
aritmetica: aritmetica.o
	ld -z noexecstack $< -o $@

# Biblioteca compartida para llamar a las rutinas desde Python o C
libvalidacion.so: validacion.o
	ld -shared -z noexecstack $< -o $@

medicion: pruebas/medicion.c medicion.o
	gcc $(CFLAGS) $^ -o $@

# Programa minimo para depurar curp_digito con gdb (sin optimizar)
depura_curp: pruebas/depura_curp.c validacion.o
	gcc -g -O0 $^ -o $@

# Pruebas funcionales: salida exacta de la demostracion y 600,011 verificaciones
test: aritmetica libvalidacion.so
	./aritmetica > salida_aritmetica.txt
	diff -u datos/salida_esperada_aritmetica.txt salida_aritmetica.txt
	python3 pruebas/prueba_validacion.py

# Sesiones de depuracion con gdb
depurar: aritmetica depura_curp
	gdb -q -batch -x depuracion/aritmetica.gdb ./aritmetica
	gdb -q -batch -x depuracion/curp.gdb ./depura_curp

# Medicion de rendimiento: DIV contra multiplicacion por el inverso
medir: medicion
	./medicion

clean:
	rm -f *.o *.lst *.so aritmetica medicion depura_curp salida_aritmetica.txt
	rm -rf pruebas/__pycache__

.PHONY: all test depurar medir clean
