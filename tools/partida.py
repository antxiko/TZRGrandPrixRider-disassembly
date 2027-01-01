#!/usr/bin/env python3
"""De la portada a la carrera que se quiera: el circuito, de 1 a 9, se escribe en C13Fh, la ronda en C13Eh y el cambio en C0FFh y C100h."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import ROM, Maquina  # noqa: E402


class Partida:
    def __init__(self, circuito=1, cambio="automatico", ronda=0, sale=True):
        m = self.m = Maquina()
        self.ve = None
        M = m.mem
        assert m.hasta(0x4D43, tope=900) == 0x4D43
        m.pulsa("espacio")
        assert m.hasta(0x4F51, tope=900) == 0x4F51
        m.pulsa()
        m.cuadros(10)
        m.pulsa("espacio")                             # el cambio que salga: luego se escribe
        assert m.hasta(0x4FCE, tope=900) == 0x4FCE
        m.pulsa()
        M[0xC13F], M[0xC13E] = circuito - 1, ronda
        M[0xC0FF], M[0xC100] = 255 * (cambio == "automatico"), 255 * (cambio == "B")
        assert m.hasta(0x50EC, tope=2000) == 0x50EC
        m.cuadros(20)
        self.eligiendo = True
        if sale:
            self.sale()

    def sale(self):
        m = self.m
        m.pulsa("espacio")
        assert m.hasta(0x543C, tope=3000) == 0x543C    # la luz verde
        assert m.hasta(0x4256, tope=900) == 0x4256

    def b(self, a):
        return self.m.mem[a]

    def w(self, a):
        return self.m.mem[a] | self.m.mem[a + 1] << 8

    def trozo(self):
        return self.w(0xC129) - 0xE800

    def kmh(self):
        v = self.m.mem[0xC0F6]
        return v + (v >> 3) + (v >> 4)

    def cuadros(self, n):
        for _ in range(n):
            self.m.cuadros(1)
            if self.ve:
                self.ve()
