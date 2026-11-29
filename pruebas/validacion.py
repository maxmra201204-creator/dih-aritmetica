"""validacion.py - envoltura ctypes de libvalidacion.so (src/validacion.asm).

Permite llamar a las rutinas en ensamblador desde Python, como lo haria un
servicio de validacion en tiempo real del Digital Identity Hub.
"""
import ctypes
import pathlib

# La biblioteca se construye en la raiz del repositorio con `make`
_RUTA = pathlib.Path(__file__).resolve().parent.parent / "libvalidacion.so"
_lib = ctypes.CDLL(str(_RUTA))

_lib.curp_digito.argtypes = [ctypes.c_char_p]
_lib.curp_valida.argtypes = [ctypes.c_char_p]
_lib.luhn_valido.argtypes = [ctypes.c_char_p, ctypes.c_size_t]
_lib.edad.argtypes = [ctypes.c_uint32, ctypes.c_uint32]
for _f in ("curp_digito", "curp_valida", "luhn_valido", "edad"):
    getattr(_lib, _f).restype = ctypes.c_int


def curp_digito(curp: str) -> int:
    """Digito verificador (0-9) de los primeros 17 caracteres; -1 si alguno no es valido."""
    return _lib.curp_digito(curp.encode("latin-1"))


def curp_valida(curp: str) -> bool:
    """True si el caracter 18 coincide con el digito verificador."""
    return bool(_lib.curp_valida(curp.encode("latin-1")))


def luhn_valido(numero: str) -> bool:
    """True si el numero cumple el algoritmo de Luhn."""
    datos = numero.encode("latin-1")
    return bool(_lib.luhn_valido(datos, len(datos)))


def edad(nacimiento: int, hoy: int) -> int:
    """Anios cumplidos entre dos fechas AAAAMMDD; -1 si el nacimiento es posterior a hoy."""
    return _lib.edad(nacimiento, hoy)
