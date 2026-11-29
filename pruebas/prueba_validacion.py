"""prueba_validacion.py - compara validacion.asm con implementaciones de referencia en Python."""
import datetime, random
import validacion as v

ALFABETO = "0123456789ABCDEFGHIJKLMN&OPQRSTUVWXYZ"   # mismo que python-stdnum

def ref_curp_digito(c):
    if any(x not in ALFABETO for x in c[:17]):
        return -1
    return (10 - sum(ALFABETO.index(x) * (18 - i) for i, x in enumerate(c[:17])) % 10) % 10

def ref_luhn(n):
    if not n or not n.isdigit():
        return False
    s = 0
    for i, ch in enumerate(reversed(n)):
        d = int(ch)
        if i % 2:
            d *= 2
            if d > 9: d -= 9
        s += d
    return s % 10 == 0

def ref_edad(nac, hoy):
    if hoy < nac: return -1
    return hoy.year - nac.year - ((hoy.month, hoy.day) < (nac.month, nac.day))

random.seed(2026)
ok = 0

# 1) Casos publicados en python-stdnum
for c, valida in [("BOXW310820HNERXN09", True), ("BOXW310820HNERXN08", False),
                  ("PEGL890909MJCRMS08", True), ("PEGL890909MJCRMS09", False),
                  ("TOMA880125HMNRRN02", True), ("VIAA900930MMNCLL08", True)]:
    assert v.curp_valida(c) == valida, c; ok += 1

# 2) 200,000 CURP al azar (incluye caracteres fuera del alfabeto)
extra = ALFABETO + "Ñ#a -"
for _ in range(200_000):
    c = "".join(random.choice(ALFABETO if random.random() < 0.97 else extra) for _ in range(17))
    c = c.replace("Ñ", "&")                     # el modulo recibe bytes ASCII
    d = ref_curp_digito(c)
    assert v.curp_digito(c) == d, c
    if d >= 0:
        assert v.curp_valida(c + str(d)) and not v.curp_valida(c + str((d + 1) % 10)), c
    ok += 1

# 3) 200,000 numeros para Luhn (longitudes 1 a 19, incluye no digitos)
for _ in range(200_000):
    n = "".join(random.choice("0123456789") for _ in range(random.randint(1, 19)))
    if random.random() < 0.02: n = n[:-1] + random.choice("a -/")
    assert v.luhn_valido(n) == ref_luhn(n), n; ok += 1
assert v.luhn_valido("") is False; ok += 1

# 4) 200,000 pares de fechas reales (incluye 29 de febrero)
inicio = datetime.date(1900, 1, 1).toordinal(); fin = datetime.date(2100, 12, 31).toordinal()
casos = [(datetime.date(2000, 2, 29), datetime.date(2026, 2, 28)), (datetime.date(2000, 2, 29), datetime.date(2026, 3, 1)),
         (datetime.date(1990, 11, 26), datetime.date(2026, 11, 26)), (datetime.date(1990, 11, 27), datetime.date(2026, 11, 26))]
for _ in range(200_000):
    a, b = (datetime.date.fromordinal(random.randint(inicio, fin)) for _ in range(2))
    casos.append((a, b))
for nac, hoy in casos:
    f = lambda d: d.year * 10000 + d.month * 100 + d.day
    assert v.edad(f(nac), f(hoy)) == ref_edad(nac, hoy), (nac, hoy); ok += 1

print(f"{ok:,} verificaciones correctas, 0 fallas")
