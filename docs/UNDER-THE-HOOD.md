# Under the hood

| | |
|---|---|
| Bytes explained | 32,768, 100% |
| Code | 20,818 bytes |
| Data | 11,950 bytes |
| Instructions | 10,577 |
| Commented | 4,540, 42.9% |
| Routines and labels | 811 |
| sha1 of the dump | `f3c0c1f0ec3e10cd4a5eaae26d593198b1a5ab9a` |

The listing reassembles into **the same cartridge, byte for byte**. Of the comments, 1471 are written by hand, besides the names of the routines; the rest say which variable, which data or which routine each thing is. The listing is in Spanish.

## A road drawn dot by dot

The track is not stored as pictures. At every step the game works out both edges on **64 lines** and paints the whole of it in memory, dot by dot (`calcula_los_bordes`, 0x6C74).

To lean it, **it paints it again, rotated**. There are three angles on each side, and each has its own routine: **six almost identical copies**, plus the straight one. They take up a good part of the cartridge.

Rotating leaves lines without an edge, and `rellena_los_huecos`, 0x6DB5, works them out from their neighbours.

## A circuit in a few bytes

Each piece is a number from −3 to 3: how much it bends and which way. They are packed: so many times the same one. In front, fifteen bytes with the limit, the laps, the colours and the horizon, which can be **mountains, a city or clouds**.

With 96 points of bend you go **once all the way round**. The first seven add up to exactly 96; the eighth, to 97.

## The arrows

The game adds up the bends of eight pieces, **starting sixteen ahead** (`curva_que_viene`, 0x64F4). If that gives eight or more to one side, the next bush is an arrow.

## The bikes

![the bikes](imagenes/motos.png)

*The five angles, in the five sizes.* They are two pictures, one on top of the other: the solid one carries the colour and the other, the black lines.

## The rest

![the pictures](imagenes/dibujos.png)

*Bushes, arrows and oil in four sizes; mountain and city at seven angles; and the cloud.*
