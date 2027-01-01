#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'TZR Grand Prix Rider'
EDITOR = 'ASCII'
ANIO = 1986
REPOSITORIO = 'https://github.com/antxiko/TZRGrandPrixRider-disassembly'
SHA1 = 'f3c0c1f0ec3e10cd4a5eaae26d593198b1a5ab9a'
TAM = 32768
CODIGO = 20818
DATOS = 11950
RUTINAS = 811
INSTRUCCIONES = 10577
COMENTARIOS = 4540


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>TZR Grand Prix Rider</em> es un juego de ASCII de 1986 para MSX. Todos los derechos sobre el juego siguen siendo de '
       'sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>TZR Grand Prix Rider</em> is a 1986 ASCII game for the MSX. All rights in the game remain with their holders. This '
       'is preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'TZR Grand Prix Rider - desensamblado comentado',
        'claim': 'Carreras de motos vistas desde la moto. Aqu&iacute; est&aacute;n <b>los nueve circuitos dibujados</b>, sus '
                 'claves, <b>el que no sale en la pantalla de elegir</b> y c&oacute;mo se inclina una carretera punto a punto.',
        'ficha': ['<b>ASCII, 1986</b>',
                  'Programa de <b>H. Nishikawa</b>',
                  '9 circuitos',
                  '<b>32 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>f3c0c1f0...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'TZR Grand Prix Rider - commented disassembly',
        'claim': 'Motorbike racing seen from the bike. Here are <b>the nine circuits drawn</b>, their passwords, <b>the one '
                 'missing from the selection screen</b> and how a road is made to lean, dot by dot.',
        'ficha': ['<b>ASCII, 1986</b>',
                  'Program by <b>H. Nishikawa</b>',
                  '9 circuits',
                  '<b>32 KB</b>',
                  '<b>MSX</b>',
                  'Dump <b>f3c0c1f0...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html', 'EL-JUEGO.html', 'The game', 'El juego', 'bends, rivals and points', 'curvas, rivales y puntos'),
  ('THE-CIRCUITS.html',
   'LOS-CIRCUITOS.html',
   'The circuits',
   'Los circuitos',
   'the nine, drawn, with passwords',
   'los nueve, dibujados, con sus claves'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'three, in MP3', 'tres, en MP3')],
 [('SECRETS.html', 'SECRETOS.html', 'Secrets', 'Secretos', 'the ninth circuit', 'el noveno circuito')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'a road that leans',
   'una carretera que se inclina')]]

VIEJAS = {}

LOGOTIPO = 'rotulo.png'
