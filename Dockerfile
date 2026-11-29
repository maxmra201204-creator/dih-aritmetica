# Entorno de pruebas y depuracion para ensamblador x86-64
# Herramientas con versiones fijas: NASM 2.16.01, GNU ld 2.42, GCC 13.3, gdb 15.1
FROM ubuntu:24.04
RUN apt-get update \
 && apt-get install -y --no-install-recommends nasm binutils gcc libc6-dev make python3 gdb \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /src
COPY . .
# Si una prueba falla, la imagen no se construye
RUN make all && make test
# Por omision abre una terminal para ejecutar y depurar
CMD ["bash"]
