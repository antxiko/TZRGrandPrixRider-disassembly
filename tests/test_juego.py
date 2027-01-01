"""El cartucho ejecutado. Hace falta la BIOS de un MSX japones (variable MSX_BIOS)."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import escenas as E  # noqa: E402
import partida as J  # noqa: E402


class Juego(unittest.TestCase):
    def test_el_choque_se_cuenta_y_para_la_moto(self):
        p = J.Partida(1)
        M = p.m.mem
        E.pon(p, 20, 48, 200, (48, 120, 20))
        p.m.pulsa("espacio")
        p.cuadros(400)
        self.assertEqual(M[0xC106], 1)
        self.assertLess(p.kmh(), 200)

    def test_el_aceite_resbala(self):
        p = J.Partida(1)
        M = p.m.mem
        E.pon(p, 20, 48, 190)
        M[0xC118], M[0xC11C], M[0xC11B], M[0xC11A] = 1, 60, 48, 0
        p.m.pulsa("espacio")
        mas = 0
        for _ in range(300):
            p.cuadros(1)
            mas = max(mas, M[0xC124])
        self.assertGreaterEqual(mas, 24)

    def test_los_puntos_de_la_meta(self):
        """Cuarenta y un segundos de sobra, a trescientos; y seis mil o siete mil, segun el cambio."""
        for cambio, total in (("automatico", 18300), ("A", 19300)):
            p = J.Partida(8, cambio)
            M = p.m.mem
            M[0xC105], M[0xC10E], M[0xC10D] = 1, 2, 0x51
            E.pon(p, len(E.curvas(8)) - 6, 48, 200)
            M[0xC11A] = 200
            p.m.pulsa("espacio")
            for _ in range(4000):
                p.cuadros(1)
                if p.m.z.pc in range(0x4B43, 0x4B72):
                    break
            sobra = 216 - (60 * M[0xC10E] + 10 * (M[0xC10D] >> 4) + (M[0xC10D] & 15))
            puntos = 100 * int("%02x%02x" % (M[0xC13D], M[0xC13C]))
            self.assertEqual(puntos, 300 * sobra + total - 12300 - 100 * M[0xC108])


if __name__ == "__main__":
    unittest.main()
