# Por dentro

| | |
|---|---|
| Bytes explicados | 32.768, el 100 % |
| Código | 20.818 bytes |
| Datos | 11.950 bytes |
| Instrucciones | 10.577 |
| Comentadas | 4.540, el 42,9 % |
| Rutinas y etiquetas | 811 |
| sha1 del volcado | `f3c0c1f0ec3e10cd4a5eaae26d593198b1a5ab9a` |

El listado reensambla en **el mismo cartucho, byte a byte**. De los comentarios, 1471 están escritos a mano, además de los nombres de las rutinas; el resto dicen qué variable, qué dato o qué rutina es cada cosa.

## Una carretera dibujada punto a punto

La pista no son dibujos guardados. En cada paso el juego calcula los dos bordes en **64 líneas** y la pinta entera en la memoria, punto a punto (`calcula_los_bordes`, 0x6C74).

Para inclinarla **la vuelve a pintar girada**. Hay tres inclinaciones a cada lado, y cada una tiene su rutina: **seis copias casi iguales**, más la recta. Son buena parte del cartucho.

Al girar quedan líneas sin borde, y `rellena_los_huecos`, 0x6DB5, las saca de sus vecinas.

## Un circuito en pocos bytes

Cada trozo es un número de −3 a 3: cuánto tuerce y hacia dónde. Van apretados: tantas veces el mismo. Delante, quince bytes con el límite, las vueltas, los colores y el horizonte, que puede ser de **montañas, ciudad o nubes**.

Con 96 puntos de curva se da **una vuelta entera**. Los siete primeros suman 96 justos; el octavo, 97.

## Las flechas

El juego suma las curvas de ocho trozos, **empezando dieciséis más allá** (`curva_que_viene`, 0x64F4). Si salen ocho o más a un lado, el siguiente arbusto es una flecha.

## Las motos

![las motos](../imagenes/motos.png)

*Las cinco inclinaciones, en los cinco tamaños.* Son dos dibujos, uno encima de otro: el macizo lleva el color y el otro, las rayas negras.

## Lo demás

![los dibujos](../imagenes/dibujos.png)

*Arbustos, flechas y aceite en cuatro tamaños; montaña y ciudad en siete inclinaciones; y la nube.*
