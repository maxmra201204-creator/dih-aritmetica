; ============================================================================
; validacion.asm - Calculos aritmeticos para validar datos de identidad
; Digital Identity Hub. Linux x86-64, NASM. Interfaz C (ABI System V AMD64).
;
;   int curp_digito(const char *curp);          // digito verificador (0-9) de los
;                                               // primeros 17 caracteres; -1 si
;                                               // hay un caracter no valido
;   int curp_valida(const char *curp);          // 1 si el caracter 18 coincide
;   int luhn_valido(const char *num, size_t n); // 1 si cumple el algoritmo de Luhn
;   int edad(uint32_t nacimiento, uint32_t hoy); // fechas AAAAMMDD -> anios cumplidos
; ============================================================================
default rel

section .text
    global curp_digito, curp_valida, luhn_valido, edad

; ----------------------------------------------------------------------------
; valor_curp: convierte un caracter de la CURP a su valor numerico segun el
;   alfabeto "0123456789ABCDEFGHIJKLMN&OPQRSTUVWXYZ" (37 simbolos):
;   '0'-'9' -> 0..9, 'A'-'N' -> 10..23, '&' -> 24, 'O'-'Z' -> 25..36.
;   Entrada: al = caracter. Salida: eax = valor, o -1 si no es valido.
;   Solo modifica eax.
; ----------------------------------------------------------------------------
valor_curp:
    movzx   eax, al
    cmp     eax, '&'                ; va primero: '&' (0x26) es menor que '0' (0x30)
    je      .ampersand
    cmp     eax, '0'
    jb      .invalido
    cmp     eax, '9'
    jbe     .digito
    cmp     eax, 'A'
    jb      .invalido
    cmp     eax, 'N'
    jbe     .a_n
    cmp     eax, 'Z'
    ja      .invalido
    sub     eax, 'O' - 25           ; SUB con constante: 'O' -> 25 ... 'Z' -> 36
    ret
.a_n:
    sub     eax, 'A' - 10           ; 'A' -> 10 ... 'N' -> 23
    ret
.digito:
    sub     eax, '0'                ; '0' -> 0 ... '9' -> 9
    ret
.ampersand:
    mov     eax, 24
    ret
.invalido:
    mov     eax, -1
    ret

; ----------------------------------------------------------------------------
; curp_digito: digito verificador de la CURP.
;   suma   = valor(c[0])*18 + valor(c[1])*17 + ... + valor(c[16])*2
;   digito = (10 - suma mod 10) mod 10
;   Entrada: rdi = CURP (al menos 17 caracteres). Salida: eax = 0..9 o -1.
; ----------------------------------------------------------------------------
curp_digito:
    xor     r8d, r8d                ; r8  = suma acumulada
    xor     ecx, ecx                ; rcx = posicion i (0..16)
    mov     r9d, 18                 ; r9  = peso actual (18 - i)
.siguiente:
    mov     al, [rdi + rcx]
    call    valor_curp
    test    eax, eax
    js      .invalido               ; caracter fuera del alfabeto
    imul    eax, r9d                ; IMUL de 2 operandos: valor * peso
    add     r8d, eax                ; ADD: acumula en la suma
    dec     r9d                     ; el peso baja 18, 17, ..., 2
    inc     rcx
    cmp     rcx, 17
    jb      .siguiente
    ; residuo = suma mod 10
    mov     eax, r8d
    xor     edx, edx                ; DIV usa edx:eax como dividendo
    mov     ecx, 10
    div     ecx                     ; eax = suma / 10, edx = suma mod 10
    ; digito = (10 - residuo) mod 10
    mov     eax, 10
    sub     eax, edx                ; SUB: 10 - residuo (1..10)
    xor     edx, edx
    div     ecx                     ; edx = (10 - residuo) mod 10
    mov     eax, edx
    ret
.invalido:
    mov     eax, -1
    ret

; ----------------------------------------------------------------------------
; curp_valida: 1 si el caracter 18 es '0'..'9' e igual al digito calculado.
; ----------------------------------------------------------------------------
curp_valida:
    push    rdi
    call    curp_digito
    pop     rdi
    test    eax, eax
    js      .no
    movzx   edx, byte [rdi + 17]
    sub     edx, '0'                ; convierte el caracter 18 a numero
    cmp     edx, eax
    jne     .no
    mov     eax, 1
    ret
.no:
    xor     eax, eax
    ret

; ----------------------------------------------------------------------------
; luhn_valido: algoritmo de Luhn (tarjetas, folios con digito de control).
;   Desde el ultimo digito hacia la izquierda, duplica uno si y uno no; si un
;   duplicado pasa de 9 se le resta 9. El numero es valido si la suma total
;   es multiplo de 10.
;   Entrada: rdi = digitos ASCII, rsi = cantidad. Salida: eax = 1 valido, 0 no.
; ----------------------------------------------------------------------------
luhn_valido:
    xor     eax, eax
    test    rsi, rsi
    jz      .fin                    ; cadena vacia: no valida
    xor     r8d, r8d                ; r8 = suma
    xor     r9d, r9d                ; r9 = 0 no duplicar, 1 duplicar
.digito:
    dec     rsi                     ; recorre de derecha a izquierda
    movzx   edx, byte [rdi + rsi]
    sub     edx, '0'
    cmp     edx, 9
    ja      .no_valido              ; no es digito
    test    r9d, r9d
    jz      .suma
    add     edx, edx                ; ADD consigo mismo: duplica
    cmp     edx, 9
    jbe     .suma
    sub     edx, 9                  ; 10..18 -> 1..9 (suma de sus cifras)
.suma:
    add     r8d, edx
    xor     r9d, 1                  ; alterna duplicar / no duplicar
    test    rsi, rsi
    jnz     .digito
    mov     eax, r8d                ; valido si suma mod 10 == 0
    xor     edx, edx
    mov     ecx, 10
    div     ecx
    test    edx, edx
    setz    al
    movzx   eax, al
.fin:
    ret
.no_valido:
    xor     eax, eax
    ret

; ----------------------------------------------------------------------------
; edad: anios cumplidos entre dos fechas en formato AAAAMMDD.
;   (hoy - nacimiento) / 10000, division entera. Funciona porque MMDD ocupa
;   las 4 cifras bajas: si aun no llega el cumpleanios, la resta "pide
;   prestado" a las cifras del anio y el cociente baja en 1.
;   Entrada: edi = nacimiento, esi = hoy. Salida: eax = edad (o -1 si hoy < nac).
; ----------------------------------------------------------------------------
edad:
    mov     eax, esi
    sub     eax, edi                ; SUB: hoy - nacimiento
    jb      .futuro                 ; CF = 1: la fecha de nacimiento es posterior
    xor     edx, edx
    mov     ecx, 10000
    div     ecx                     ; eax = diferencia / 10000
    ret
.futuro:
    mov     eax, -1
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
