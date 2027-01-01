#!/usr/bin/env python3
"""Todas las imagenes y los sonidos, de una pasada. Las escenas se montan escribiendo en memoria el circuito (C13F),
por que trozo va la moto (C129), donde va de lado a lado (C0EB) o donde esta el rival (C11B y C11C).
Uso: escenas.py <imagenes> <sonidos> [cuales]"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import math  # noqa: E402

import numpy as np  # noqa: E402
import partida as J  # noqa: E402
import psg_sintesis as ps  # noqa: E402
import vdp  # noqa: E402
from maquina import ROM, Maquina, imagen  # noqa: E402
from PIL import Image, ImageDraw, ImageFont  # noqa: E402

CAR = sys.argv[1] if len(sys.argv) > 1 else "work/web/img"
SON = sys.argv[2] if len(sys.argv) > 2 else "work/web/audio"
CPU = 3579545.0


def gif(t, nombre, corte=None, escala=1, pausa=0):
    ims, cu = [], []
    for c, ix in t:
        im = imagen(ix)
        im = im.crop(corte) if corte else im
        im = im.resize((im.width * escala, im.height * escala), Image.NEAREST) if escala > 1 else im
        if ims and ims[-1].tobytes() == im.tobytes():
            continue
        ims.append(im)
        cu.append(c)
    cu.append(t[-1][0] + 2)
    ms = [10 * max(2, round(b * 100 / 60) - round(a * 100 / 60)) for a, b in zip(cu, cu[1:])]
    ms[-1] += pausa
    p = os.path.join(CAR, nombre + ".gif")
    ims[0].save(p, save_all=True, append_images=ims[1:], duration=ms, loop=0, optimize=False, disposal=1)
    print("%-16s %4d imagenes %5.1f s %5d KB" % (nombre, len(ims), sum(ms) / 1000, os.path.getsize(p) // 1024), flush=True)


def png(m, nombre, corte=None, escala=2):
    im = imagen(m.indices())
    im = im.crop(corte) if corte else im
    im.convert("RGB").resize((im.width * escala, im.height * escala), Image.NEAREST).save(os.path.join(CAR, nombre + ".png"))


def onda(ev, ini, fin):
    """Los registros del PSG, escritos cada uno en su momento, a sonido."""
    reg, cuadros, k = [0] * 16, [], 0
    reg[7] = 0xBF
    paso = CPU / 240
    for q in range(int((fin - ini) / paso) + 1):
        c = {}
        while k < len(ev) and ev[k][0] < ini + (q + 1) * paso:
            if ev[k][1] < 16:
                c[ev[k][1]] = ev[k][2]
            k += 1
        cuadros.append(sorted(c.items()))
    return ps.sintetiza(cuadros, 240, {7: 0xB8})


def graba(m, nombre, corre):
    m.sonidos()
    a, antes = m.reloj, [(m.reloj, r, m.psg[r]) for r in range(14) if r != 13]      # como estaban los registros
    corre()
    o = onda(antes + m.sonidos(), a, m.reloj)
    ps.a_mp3(o, os.path.join(SON, nombre + ".mp3"))
    print("%-16s %5.1f s  maximo %.2f" % (nombre, len(o) / ps.MUESTREO, float(np.abs(o).max())), flush=True)


class Cinta:
    """Lo que se va viendo, de dos en dos cuadros, para un GIF."""
    def __init__(self, m=None, cada=3):
        self.m, self.t, self.cada = m, [], cada

    def __call__(self):
        if self.m and (not self.t or self.m.cuadro - self.t[-1][0] >= self.cada):
            self.t.append((self.m.cuadro, self.m.indices()))


PISTA = (0, 0, 256, 128)
W16 = lambda a: ROM[a - 0x4000] | ROM[a - 0x3FFF] << 8


def curvas(n):
    """Las curvas del circuito n, una por trozo, sueltas como lo hace 5FB0h."""
    a, o = W16(0x9185 + 2 * (n - 1)) + 15, []
    while ROM[a - 0x4000]:
        b = ROM[a - 0x4000]
        a += 1
        if b & 0x80:
            o += ROM[a - 0x4000:a - 0x4000 + (b & 127)]
            a += b & 127
        else:
            o += [ROM[a - 0x4000]] * b
            a += 1
    return [x - 256 if x > 127 else x for x in o]


def planos():
    """Cada circuito, trozo a trozo: 96 unidades de curva son una vuelta entera."""
    L, c = ImageFont.truetype("arialbd.ttf", 22), 300
    W = Image.new("RGB", (3 * c, 3 * c), (0, 0, 0))
    d = ImageDraw.Draw(W)
    col = {0: (200, 200, 200), 1: (110, 220, 110), 2: (240, 220, 90), 3: (255, 100, 90)}
    for n in range(1, 10):
        x = y = 0.0
        h, p = 0.0, [(0.0, 0.0)]
        q = curvas(n)
        for k in q:
            h += k * 2 * math.pi / 96
            x, y = x - math.cos(h), y - math.sin(h)    # hacia la izquierda, como en la pantalla de elegir
            p.append((x, y))
        a, b = min(t[0] for t in p), max(t[0] for t in p)
        e, f = min(t[1] for t in p), max(t[1] for t in p)
        z = (c - 80) / max(b - a, f - e)
        ox, oy = (n - 1) % 3 * c + c / 2 - z * (a + b) / 2, (n - 1) // 3 * c + c / 2 + 12 - z * (e + f) / 2
        p = [(ox + z * s, oy + z * t) for s, t in p]
        for k, s, t in zip(q, p, p[1:]):
            d.line((s, t), fill=col[abs(k)], width=7)
        s = p[0]
        d.line((s[0], s[1] - 11, s[0], s[1] + 11), fill=(255, 255, 255), width=3)
        d.text(((n - 1) % 3 * c + 10, (n - 1) // 3 * c + 6), "%d" % n, font=L, fill=(255, 255, 255))
        print("plano", n, "trozos", len(q), "suma", sum(q), "se cierra a", round(math.hypot(x, y), 1))
    W.save(os.path.join(CAR, "planos.png"))


def circuitos():
    """La salida de cada uno, con sus colores, y uno de los trozos mas cerrados."""
    W = Image.new("RGB", (3 * 260 - 4, 3 * 132 - 4), (255, 255, 255))
    for n in range(1, 10):
        p = J.Partida(n)
        p.cuadros(30)
        W.paste(imagen(p.m.indices()).convert("RGB").crop(PISTA), ((n - 1) % 3 * 260, (n - 1) // 3 * 132))
    W.save(os.path.join(CAR, "circuitos.png"))


def portada():
    m = Maquina()
    m.hasta(0x4D43, tope=900)
    m.cuadros(10)
    png(m, "portada")
    m.hasta(0x4D5D, tope=4000)
    m.cuadros(10)
    png(m, "clasificacion")


def demostracion():
    """La que juega el cartucho solo: sigue las curvas que vienen, y nada mas."""
    m = Maquina()
    m.hasta(0x4256, tope=9000)
    v = Cinta(m, 5)
    while m.mem[0xC0E9] and len(v.t) < 420:
        m.cuadros(1)
        v()
    print("demostracion: trozo", (m.mem[0xC129] | m.mem[0xC12A] << 8) - 0xE800)
    gif(v.t, "demostracion")


def elige():
    p = J.Partida(3, sale=False)
    png(p.m, "elige")
    m = Maquina()
    m.hasta(0x4D43, tope=900)
    m.pulsa("espacio")
    m.hasta(0x4F51, tope=900)
    m.pulsa()
    m.cuadros(20)
    png(m, "cambio")


def pon(p, trozo=None, lado=None, velocidad=None, rival=None):
    M = p.m.mem
    if trozo is not None:
        a = 0xE800 + trozo
        M[0xC129], M[0xC12A] = a & 255, a >> 8
    if lado is not None:
        M[0xC0EB] = lado & 255
    if velocidad is not None:
        M[0xC0F6] = velocidad
    if rival:
        M[0xC11B], M[0xC11C], M[0xC11D] = rival[0] & 255, rival[1], rival[2]
        M[0xC11A] = M[0xC118] = 0


def curva():
    """Una curva de tres, entera: la palanca, hacia donde va el circuito."""
    p = J.Partida(2)
    M = p.m.mem
    q = curvas(2)
    a = next(i for i in range(len(q)) if abs(q[i]) == 3) - 8
    pon(p, a, 48, 120)
    M[0xC11A] = 200
    p.ve = v = Cinta(p.m, 3)
    for _ in range(420):
        t = p.trozo()
        s = sum(q[(t + k) % len(q)] for k in range(2, 6))
        x = M[0xC0EB] if M[0xC0EB] < 128 else M[0xC0EB] - 256
        M[0xC11A] = 200
        p.m.pulsa(*(("espacio",) if M[0xC0F6] < 125 else ()) + (("derecha",) if s > 2 and x < 70 else ("izquierda",) if s < -2 and x > 20 else ()))
        p.cuadros(1)
    p.m.pulsa()
    print("curva: inclinada", M[0xC110], "lado", x, "caidas", M[0xC106])
    gif(v.t, "curva")


def caida():
    for n, rival in (("caida", (48, 120, 20)),):
        p = J.Partida(1)
        M = p.m.mem
        pon(p, 20, 48, 200, rival)
        M[0xC11E] = 8
        p.ve = v = Cinta(p.m, 4)
        p.m.pulsa("espacio")
        for _ in range(500):
            p.cuadros(1)
            if M[0xC106]:
                break
        p.cuadros(170)
        print(n, "caidas", M[0xC106], "velocidad", M[0xC0F6])
        gif(v.t, n)


def adelanta():
    p = J.Partida(6)
    M = p.m.mem
    pon(p, 4, 70, 190, (24, 90, 150))
    M[0xC11E] = 10
    p.ve = v = Cinta(p.m, 3)
    p.m.pulsa("espacio")
    p.cuadros(260)
    print("adelanta: caidas", M[0xC106])
    gif(v.t, "adelanta")


def aceite():
    p = J.Partida(1)
    M = p.m.mem
    pon(p, 20, 48, 190)
    M[0xC118], M[0xC11C], M[0xC11B], M[0xC11A] = 1, 60, 48, 0
    p.ve = v = Cinta(p.m, 3)
    p.m.pulsa("espacio")
    resbala = 0
    for _ in range(300):
        p.cuadros(1)
        resbala = max(resbala, M[0xC124])
    print("aceite: resbala", resbala)
    gif(v.t, "aceite")


def meta():
    p = J.Partida(8)
    M = p.m.mem
    n = len(curvas(8))
    M[0xC105], M[0xC10E], M[0xC10D] = 1, 2, 0x51
    pon(p, n - 6, 48, 200)
    M[0xC11A] = 200
    p.ve = v = Cinta(p.m, 5)
    p.m.pulsa("espacio")
    p.m.hasta(0x4B43, tope=1)
    for _ in range(4000):
        p.cuadros(1)
        if p.m.z.pc in range(0x4B43, 0x4B72):
            break
    p.m.pulsa()
    p.cuadros(20)
    print("meta: clave en pantalla, puntos", "%02x%02x0" % (M[0xC13D], M[0xC13C]))
    gif(v.t, "meta")
    png(p.m, "clave")


def sprite(im, a, x0, y0, color, z=2):
    """Uno de 16 por 16, a z puntos por punto."""
    b = ROM[a - 0x4000:a - 0x3FE0]
    for y in range(16):
        w = b[y] << 8 | b[y + 16]
        for x in range(16):
            if w >> (15 - x) & 1:
                im.paste(color, (x0 + z * x, y0 + z * y, x0 + z * x + z, y0 + z * y + z))


def dibujos():
    """Arbustos, flechas, aceite, montana, ciudad y nube; y las motos, montadas como en 62D0h a 63FFh."""
    im = Image.new("RGB", (18 * 36 - 4, 2 * 36 - 4), (0, 0, 0))
    for k in range(35):
        sprite(im, 0xA2EF + 32 * k, k % 18 * 36, k // 18 * 36, (255, 255, 255))
    im.save(os.path.join(CAR, "dibujos.png"))
    im = Image.new("RGB", (5 * 130, 380), (116, 222, 120))
    macizo, rayas = (219, 101, 89), (0, 0, 0)    # el macizo lleva el color; el de encima, las rayas negras
    for i in range(5):
        x = i * 130 + 41
        sprite(im, 0xA74F + 32 * i, x, -10, rayas, 3)
        for t in (0, 1):
            a = 0xA7EF + 320 * t + 64 * i
            sprite(im, a + 32, x, 20 + 50 * t, macizo, 3)
            sprite(im, a, x, 20 + 50 * t, rayas, 3)
        for a, y in ((0xAA6F + 128 * i, 150), (0xACEF + 128 * i, 270)):
            dx, dy = ((-24, -24), (0, -48), (0, -48), (0, -48), (24, -24))[i] if a >= 0xACEF else (0, -48)
            for k, c in ((96, macizo), (64, rayas), (32, macizo), (0, rayas)):
                sprite(im, a + k, x + (dx if k > 32 else 0), y + 48 + (dy if k > 32 else 0), c, 3)
    im.save(os.path.join(CAR, "motos.png"))


def sonidos():
    m = Maquina()
    graba(m, "portada", lambda: (m.hasta(0x4D43, tope=900), m.cuadros(1900)))

    def prepara(n, f, cuadros):
        p = J.Partida(1)
        p.m.mem[0xC11A] = 255
        f(p)
        graba(p.m, n, lambda: p.cuadros(cuadros))
    prepara("carrera", lambda p: p.m.pulsa("espacio"), 1500)
    p = J.Partida(1)
    M = p.m.mem
    M[0xC126], M[0xC0F6], M[0xC11A] = 255, 100, 255
    p.m.pulsa()
    p.m.hasta(0x4967, tope=4000)
    graba(p.m, "meta", lambda: p.m.cuadros(520))


TODO = (planos, circuitos, portada, demostracion, elige, curva, caida, adelanta, aceite, meta, dibujos, sonidos)
if __name__ == "__main__":
    os.makedirs(CAR, exist_ok=True)
    os.makedirs(SON, exist_ok=True)
    for f in TODO:
        if len(sys.argv) < 4 or f.__name__ in sys.argv[3:]:
            f()
