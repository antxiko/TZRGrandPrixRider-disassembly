"""Lo que el reensamblado no puede cazar. Sin numpy ni PIL ni BIOS: solo la ROM y el listado."""
import collections
import hashlib
import json
import os
import re
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def lee(*r):
    with open(os.path.join(RAIZ, *r), encoding="utf-8") as f:
        return f.read()


with open(os.path.join(RAIZ, "tzr.rom"), "rb") as _f:
    ROM = _f.read()
ASM, NOTAS = lee("src", "tzr.asm"), lee("src", "tzr.notes")
INS = [(int(m.group(2), 16), ";" in m.group(3)) for m in re.finditer(r"^\t(?!def[bwms])([^;\n]+?)\s*;([0-9a-f]{4})(.*)$", ASM, re.M)]
DATOS = [(int(a, 16), int(b, 16)) for a, b in re.findall(r"^D 0x([0-9A-F]{4}) 0x([0-9A-F]{4})", NOTAS, re.M)]


class Listado(unittest.TestCase):
    def test_la_rom(self):
        self.assertEqual(hashlib.sha1(ROM).hexdigest(), "f3c0c1f0ec3e10cd4a5eaae26d593198b1a5ab9a")

    def test_cuarenta_por_ciento_comentado(self):
        self.assertGreaterEqual(100 * sum(c for _, c in INS), 40 * len(INS))

    def test_las_llamadas_tienen_nombre(self):
        self.assertLessEqual(set(re.findall(r"call (?:n?[zc],|p[oe]?,|m,)?(L_[0-9A-F]{4})", ASM)), set())

    def test_notas_en_su_sitio(self):
        donde, hay = [int(x, 16) for x in re.findall(r"^C 0x([0-9A-F]{4})", NOTAS, re.M)], {a for a, _ in INS}
        self.assertEqual([hex(d) for d in donde if d not in hay], [])
        self.assertEqual([hex(d) for d, n in collections.Counter(donde).items() if n > 1], [])

    def test_ni_un_byte_sin_explicar(self):
        dueno = bytearray(0x8000)
        for k, a, b in json.loads(lee("work", "tzr.trace.json"))["blocks"]:
            if k == "c":
                dueno[a - 0x4000:b - 0x4000] = b"\x01" * (b - a)
        for a, b in DATOS:
            self.assertFalse(any(dueno[a - 0x4000:b - 0x4000]), hex(a))
            dueno[a - 0x4000:b - 0x4000] = b"\x02" * (b - a)
        self.assertEqual(dueno.count(0), 0)

    def curvas(self, n):
        a = (ROM[0x5185 + 2 * n] | ROM[0x5186 + 2 * n] << 8) - 0x4000 + 15
        o = []
        while ROM[a]:
            b = ROM[a]
            a += 1
            if b & 128:
                o += ROM[a:a + (b & 127)]
                a += b & 127
            else:
                o += [ROM[a]] * b
                a += 1
        return [x - 256 if x > 127 else x for x in o]

    def test_los_nueve_circuitos(self):
        q = [self.curvas(n) for n in range(9)]
        self.assertEqual([len(c) for c in q], [257, 277, 269, 315, 374, 344, 384, 411, 428])
        self.assertEqual([sum(c) for c in q], [96] * 7 + [97, 72])
        self.assertEqual(max(abs(x) for c in q for x in c), 3)

    def test_la_firma_escondida(self):
        self.assertIn(b"PROGRAMMED BY H.NISHIKAWA", ROM[0x5DBD:0x5E06])


if __name__ == "__main__":
    unittest.main()
