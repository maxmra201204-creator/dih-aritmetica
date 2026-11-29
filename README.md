# Instrucciones aritméticas en ensamblador — Digital Identity Hub

Ejemplos en NASM (Linux x86-64) de `ADD`, `ADC`, `SUB`, `SBB`, `NEG`, `MUL`, `IMUL`, `DIV`
e `IDIV`, aplicados a cálculos de validación de identidades: dígito verificador de la
CURP, algoritmo de Luhn y cálculo de edad.

## Contenido

| Archivo | Qué es |
| --- | --- |
| `src/aritmetica.asm` | Demostración paso a paso de cada instrucción con su resultado y banderas |
| `src/validacion.asm` | `curp_digito`, `curp_valida`, `luhn_valido` y `edad` (biblioteca compartida) |
| `src/medicion.asm` | `x mod 10` con `DIV` y con multiplicación por el inverso |
| `pruebas/validacion.py` | Envoltura `ctypes` para llamar a las rutinas desde Python |
| `pruebas/prueba_validacion.py` | 600,011 verificaciones contra implementaciones de referencia |
| `pruebas/medicion.c` | Medición de rendimiento |
| `pruebas/depura_curp.c` | Programa mínimo para depurar `curp_digito` |
| `depuracion/*.gdb` | Sesiones de depuración con gdb |
| `datos/salida_esperada_aritmetica.txt` | Salida exacta esperada de `aritmetica` |

## Uso con Docker (recomendado)

```bash
docker build -t dih/aritmetica .            # instala herramientas, ensambla y ejecuta make test
docker run --rm -it dih/aritmetica          # terminal dentro del entorno
#   ./aritmetica                            # demostración
#   make depurar                            # sesiones de gdb
#   make medir                              # rendimiento
#   gdb ./aritmetica                        # depuración interactiva
# En equipos ARM (Apple Silicon):
docker build --platform linux/amd64 -t dih/aritmetica .
```

## Uso local (Ubuntu 24.04 o similar)

```bash
sudo apt-get install nasm binutils gcc make python3 gdb
make test
make depurar
make medir
```
