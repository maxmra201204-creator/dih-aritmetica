; ============================================================================
; aritmetica.asm - Demostracion paso a paso de las instrucciones aritmeticas
; basicas de x86-64: ADD, SUB, ADC, SBB, NEG, MUL, IMUL, DIV, IDIV.
; Cada caso muestra el resultado en decimal (o rdx:rax en hexadecimal) y las
; banderas que la instruccion define. Linux x86-64, NASM + GNU ld, sin libc.
; ============================================================================
%define SYS_WRITE 1
%define SYS_EXIT  60

; Modos para mostrar banderas
%define B_TODAS  0      ; CF ZF SF OF (suma, resta, negacion)
%define B_CF_OF  1      ; solo CF y OF (multiplicacion: las demas quedan indefinidas)
%define B_NINGUNA 2     ; division: todas las banderas quedan indefinidas

; muestra texto, valor, modo -> "texto = <valor decimal con signo>  <banderas>"
%macro muestra 3
    pushfq                          ; 1) banderas tal como quedaron
    push    %2                      ; 2) valor
    lea     rsi, [rel %1]
    mov     edx, %1_len
    call    imprime
    pop     rax
    call    imprime_decimal
    pop     rbx
    mov     ecx, %3
    call    imprime_banderas
%endmacro

; muestra128 texto, alto, bajo, modo -> "texto = 0xALTO_BAJO  <banderas>"
%macro muestra128 4
    pushfq
    push    %3                      ; parte baja
    push    %2                      ; parte alta
    lea     rsi, [rel %1]
    mov     edx, %1_len
    call    imprime
    pop     rax
    call    imprime_hex
    lea     rsi, [rel t_sep]
    mov     edx, 1
    call    imprime
    pop     rax
    call    imprime_hex_sin_prefijo
    pop     rbx
    mov     ecx, %4
    call    imprime_banderas
%endmacro

; texto "etiqueta", "contenido" -> define etiqueta y etiqueta_len
%macro texto 2
%1: db %2
%1_len equ $ - %1
%endmacro

section .rodata
texto t_add,   "add  rax, rbx     1500 + 2750          = "
texto t_add8,  "add  al, 200      100 + 200 (8 bits)   = "
texto t_sub,   "sub  rax, rbx     1000 - 2500          = "
texto t_ovf,   "add  rax, 1       INT64_MAX + 1        = "
texto t_neg,   "neg  rax          -(1500)              = "
texto t_adc,   "add/adc 128 bits  (2^64 - 1) + 1       = "
texto t_sbb,   "sub/sbb 128 bits  2^64 - 1             = "
texto t_mul,   "mul  rbx          123 * 456            = "
texto t_mulg,  "mul  rbx          (2^64 - 1) * 2       = "
texto t_imul2, "imul rax, rbx     -25 * 4              = "
texto t_imul3, "imul rax, rbx, 10 37 * 10              = "
texto t_div_q, "div  rbx          1000 / 7, cociente   = "
texto t_div_r, "                  1000 / 7, residuo    = "
texto t_idv_q, "idiv rbx          -1000 / 7, cociente  = "
texto t_idv_r, "                  -1000 / 7, residuo   = "
t_sep:  db "_"
t_cf:   db "  CF="
t_zf:   db " ZF="
t_sf:   db " SF="
t_of:   db " OF="
t_ind:  db "  (banderas indefinidas)"
t_ind_len equ $ - t_ind
t_nl:   db 10

section .bss
buf:    resb 32

section .text
    global _start
_start:
    ; ---- SUMA --------------------------------------------------------------
    mov     rax, 1500
    mov     rbx, 2750
    add     rax, rbx                ; rax = rax + rbx
paso_add:
    muestra t_add, rax, B_TODAS

    mov     eax, 100
    add     al, 200                 ; 300 no cabe en 8 bits: queda 44 y CF = 1
    muestra t_add8, rax, B_TODAS

    ; ---- RESTA -------------------------------------------------------------
    mov     rax, 1000
    mov     rbx, 2500
    sub     rax, rbx                ; resultado negativo: SF = 1 y CF = 1 (prestamo)
    muestra t_sub, rax, B_TODAS

    mov     rax, 0x7FFFFFFFFFFFFFFF
    add     rax, 1                  ; desbordamiento con signo: OF = 1
    muestra t_ovf, rax, B_TODAS

    mov     rax, 1500
    neg     rax                     ; rax = 0 - rax (complemento a dos)
    muestra t_neg, rax, B_TODAS

    ; ---- SUMA Y RESTA DE 128 BITS CON ACARREO ------------------------------
    mov     rax, -1                 ; parte baja del primer numero (2^64 - 1)
    xor     edx, edx                ; parte alta
    add     rax, 1                  ; suma las partes bajas: CF = 1
    adc     rdx, 0                  ; suma las partes altas MAS el acarreo
    muestra128 t_adc, rdx, rax, B_TODAS

    xor     eax, eax                ; 2^64 = rdx:rax = 1:0
    mov     edx, 1
    sub     rax, 1                  ; parte baja: 0 - 1 pide prestado (CF = 1)
    sbb     rdx, 0                  ; parte alta: 1 - 0 - prestamo = 0
    muestra128 t_sbb, rdx, rax, B_TODAS

    ; ---- MULTIPLICACION ----------------------------------------------------
    mov     rax, 123
    mov     rbx, 456
    mul     rbx                     ; rdx:rax = rax * rbx (sin signo)
paso_mul:
    muestra128 t_mul, rdx, rax, B_CF_OF

    mov     rax, -1                 ; 2^64 - 1 sin signo
    mov     rbx, 2
    mul     rbx                     ; el resultado ocupa rdx: CF = OF = 1
    muestra128 t_mulg, rdx, rax, B_CF_OF

    mov     rax, -25
    mov     rbx, 4
    imul    rax, rbx                ; 2 operandos: rax = rax * rbx (con signo)
    muestra t_imul2, rax, B_CF_OF

    mov     rbx, 37
    imul    rax, rbx, 10            ; 3 operandos: rax = rbx * 10
    muestra t_imul3, rax, B_CF_OF

    ; ---- DIVISION ----------------------------------------------------------
    mov     rax, 1000
    xor     edx, edx                ; el dividendo es rdx:rax: limpiar rdx
    mov     rbx, 7
    div     rbx                     ; rax = cociente, rdx = residuo
paso_div:
    mov     r15, rdx                ; guarda el residuo (r12 lo usa imprime_banderas)
    muestra t_div_q, rax, B_NINGUNA
    muestra t_div_r, r15, B_NINGUNA

    mov     rax, -1000
    cqo                             ; extiende el signo de rax a rdx
    mov     rbx, 7
    idiv    rbx                     ; con signo: cociente -142, residuo -6
    mov     r15, rdx                ; guarda el residuo (r12 lo usa imprime_banderas)
    muestra t_idv_q, rax, B_NINGUNA
    muestra t_idv_r, r15, B_NINGUNA

    mov     eax, SYS_EXIT
    xor     edi, edi
    syscall

; ============================================================================
; Subrutinas de impresion
; ============================================================================

; imprime: write(1, rsi, rdx)
imprime:
    mov     eax, SYS_WRITE
    mov     edi, 1
    syscall
    ret

; imprime_decimal: escribe rax como entero con signo, usando DIV para
; sacar los digitos de derecha a izquierda.
imprime_decimal:
    lea     rdi, [rel buf + 31]     ; se llena de derecha a izquierda
    mov     r8, rax                 ; conserva el signo original
    test    rax, rax
    jns     .positivo
    neg     rax                     ; trabaja con el valor absoluto
.positivo:
    mov     ecx, 10
.digito:
    xor     edx, edx
    div     rcx                     ; rax = rax / 10, rdx = digito
    add     dl, '0'
    mov     [rdi], dl
    dec     rdi
    test    rax, rax
    jnz     .digito
    test    r8, r8
    jns     .escribe
    mov     byte [rdi], '-'
    dec     rdi
.escribe:
    lea     rsi, [rdi + 1]
    lea     rdx, [rel buf + 32]
    sub     rdx, rsi                ; longitud = fin - inicio
    call    imprime
    ret

; imprime_hex: "0x" + 16 digitos hexadecimales de rax
imprime_hex:
    push    rax
    mov     word [rel buf], '0x'
    lea     rsi, [rel buf]
    mov     edx, 2
    call    imprime
    pop     rax
; imprime_hex_sin_prefijo: 16 digitos hexadecimales de rax
imprime_hex_sin_prefijo:
    lea     rdi, [rel buf]
    mov     ecx, 16
.nibble:
    rol     rax, 4                  ; el nibble mas alto pasa a la parte baja
    mov     edx, eax
    and     edx, 0xF
    add     edx, '0'
    cmp     edx, '9'
    jbe     .guarda
    add     edx, 'A' - '9' - 1      ; 10..15 -> 'A'..'F'
.guarda:
    mov     [rdi], dl
    inc     rdi
    dec     ecx
    jnz     .nibble
    lea     rsi, [rel buf]
    mov     edx, 16
    call    imprime
    ret

; imprime_banderas: rbx = RFLAGS guardadas, ecx = modo
imprime_banderas:
    mov     r12, rbx
    cmp     ecx, B_NINGUNA
    je      .indefinidas
    mov     r13d, ecx
    lea     rsi, [rel t_cf]         ; CF = bit 0
    mov     edx, 5
    xor     ecx, ecx
    call    bandera
    cmp     r13d, B_CF_OF
    je      .solo_of
    lea     rsi, [rel t_zf]         ; ZF = bit 6
    mov     edx, 4
    mov     ecx, 6
    call    bandera
    lea     rsi, [rel t_sf]         ; SF = bit 7
    mov     edx, 4
    mov     ecx, 7
    call    bandera
.solo_of:
    lea     rsi, [rel t_of]         ; OF = bit 11
    mov     edx, 4
    mov     ecx, 11
    call    bandera
    jmp     .fin
.indefinidas:
    lea     rsi, [rel t_ind]
    mov     edx, t_ind_len
    call    imprime
.fin:
    lea     rsi, [rel t_nl]
    mov     edx, 1
    call    imprime
    ret

; bandera: escribe la etiqueta (rsi, rdx) y el bit ecx de r12 como '0' o '1'
bandera:
    push    rcx
    call    imprime                 ; syscall altera rcx: por eso se guardo
    pop     rcx
    mov     rax, r12
    shr     rax, cl
    and     eax, 1
    add     al, '0'
    mov     [rel buf], al
    lea     rsi, [rel buf]
    mov     edx, 1
    call    imprime
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
