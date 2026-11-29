; medicion.asm - residuo entre 10 con DIV frente a multiplicacion por el inverso
section .text
    global suma_residuos_div, suma_residuos_mul

; uint64 suma_residuos_div(const uint64 *v, uint64 n): suma de v[i] mod 10 usando DIV
suma_residuos_div:
    xor     r8d, r8d                ; suma
    mov     r10, rsi                ; contador
    mov     ecx, 10
.ciclo:
    mov     rax, [rdi]
    xor     edx, edx
    div     rcx                     ; rdx = v[i] mod 10
    add     r8, rdx
    add     rdi, 8
    dec     r10
    jnz     .ciclo
    mov     rax, r8
    ret

; uint64 suma_residuos_mul(const uint64 *v, uint64 n): igual, sin DIV.
;   cociente = (x * 0xCCCCCCCCCCCCCCCD) >> 67   (0xCCC...D = ceil(2^67 / 10))
;   residuo  = x - cociente * 10
suma_residuos_mul:
    xor     r8d, r8d
    mov     r10, rsi
    mov     r11, 0xCCCCCCCCCCCCCCCD     ; "inverso" de 10 en punto fijo
.ciclo:
    mov     rcx, [rdi]              ; x
    mov     rax, rcx
    mul     r11                     ; rdx:rax = x * inverso
    shr     rdx, 3                  ; rdx = parte alta >> 3 = x / 10
    lea     rdx, [rdx + rdx*4]      ; cociente * 5
    add     rdx, rdx                ; cociente * 10
    sub     rcx, rdx                ; residuo = x - cociente * 10
    add     r8, rcx
    add     rdi, 8
    dec     r10
    jnz     .ciclo
    mov     rax, r8
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
