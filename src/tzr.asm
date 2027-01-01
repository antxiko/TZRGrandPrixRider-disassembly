; ==========================================================================
; TZR Grand Prix Rider - ROM de 32 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y INIT 4010h
;   0x4000..0x4010  (16 bytes)
DATA_cabecera:
	defb 041h,042h,010h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4000  AB.@............

; ======================================================================
; CODIGO 0x4010..0x9162  (20818 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL ARRANQUE =====
; ----------------------------------------------------------------------
inicio:
	ld (0f300h),sp		;4010   ; para volver aqui desde cualquier sitio
	ld sp,0f300h		;4014   ; la pila, debajo del sistema
	call ranura_del_cartucho		;4017   ; tambien si esta ampliada
	ld h,080h		;401a   ; la pagina 2 del cartucho
	call 00024h		;401c   ; BIOS ENASLT - Switches to specified slot and page definitively
	jp prepara_la_clasificacion		;401f
ranura_del_cartucho:		; tambien si esta ampliada
	call 00138h		;4022   ; BIOS RSLREG - Reads the primary slot register
	rrca			;4025
	rrca			;4026
	and 003h		;4027   ; la de la pagina 1
	ld c,a			;4029
	ld b,000h		;402a
	ld hl,0fcc1h		;402c
	add hl,bc			;402f
	or (hl)			;4030   ; esta ampliada?
	ret p			;4031
	ld c,a			;4032
	inc hl			;4033
	inc hl			;4034
	inc hl			;4035
	inc hl			;4036
	ld a,(hl)			;4037
	and 00ch		;4038   ; la de dentro
	or c			;403a
	ret			;403b
pon_la_interrupcion_de_la_carrera:		; reloj y musica
	di			;403c
	ld hl,0fd9fh		;403d   ; el gancho de la interrupcion
pon_la_interrupcion_de_la_carrera_p1:
	ld de,0c0d4h		;4040   ; el gancho que habia
	ld bc,00005h		;4043   ; guarda la que habia
	ldir		;4046   ; 5 bytes
	ld a,0c3h		;4048   ; un JP
	ld (0fd9fh),a		;404a   ; el gancho de la interrupcion
	ld hl,interrupcion_de_la_carrera		;404d
	ld (0fda0h),hl		;4050
	ei			;4053
	ret			;4054
pon_la_interrupcion_de_la_meta:		; la musica corta
	di			;4055
	ld hl,0fd9fh		;4056   ; el gancho de la interrupcion
	ld de,0c0d4h		;4059   ; el gancho que habia
	ld bc,00005h		;405c   ; guarda la que habia
	ldir		;405f   ; 5 bytes
	ld a,0c3h		;4061   ; un JP
	ld (0fd9fh),a		;4063   ; el gancho de la interrupcion
	ld hl,interrupcion_de_la_meta		;4066
	ld (0fda0h),hl		;4069
	ei			;406c
	ret			;406d
pon_la_interrupcion_de_la_portada:		; la musica a tres voces
	di			;406e
	ld hl,0fd9fh		;406f   ; el gancho de la interrupcion
	ld de,0c0d4h		;4072   ; el gancho que habia
	ld bc,00005h		;4075   ; guarda la que habia
	ldir		;4078   ; 5 bytes
	ld a,0c3h		;407a   ; un JP
	ld (0fd9fh),a		;407c   ; el gancho de la interrupcion
	ld hl,interrupcion_de_la_portada		;407f
	ld (0fda0h),hl		;4082
	ei			;4085
	ret			;4086
quita_la_interrupcion:		; como estaba
	di			;4087
	ld hl,0c0d4h		;4088   ; el gancho que habia
	ld de,0fd9fh		;408b   ; el gancho de la interrupcion
	ld bc,00005h		;408e   ; cinco bytes
	ldir		;4091   ; 5 bytes
	ei			;4093
	ret			;4094
prepara_la_clasificacion:
	ld hl,0fd9ah		;4095
	ld (hl),0c9h		;4098   ; los otros ganchos, a nada
	ld hl,0fdd6h		;409a
	ld (hl),0c9h		;409d
	ld hl,092f6h		;409f   ; los diez nombres
	ld de,0c150h		;40a2   ; los diez mejores nombres
	ld bc,00064h		;40a5   ; diez letras cada uno
	ldir		;40a8   ; 100 bytes
	ld hl,0935ah		;40aa   ; y sus puntos
	ld de,0c0c0h		;40ad   ; los diez mejores puntos
	ld bc,00014h		;40b0   ; dos bytes cada uno
	ldir		;40b3   ; 20 bytes
	ld hl,00000h		;40b5   ; aun no hay puntos
	ld (0c13ch),hl		;40b8   ; los puntos
portada_otra_vez:
	xor a			;40bb   ; sin chasquido de teclas
	ld (0f3dbh),a		;40bc
	call musica_de_la_portada		;40bf   ; desde el principio
portada_otra_vez_p1:
	ld a,0ffh		;40c2   ; es una demostracion
	ld (0c0e9h),a		;40c4   ; es la demostracion
	call portada		;40c7   ; con sus letras, y luego la clasificacion
empieza_una_partida:
	call elige_el_cambio		;40ca   ; tres opciones
	call quita_la_interrupcion		;40cd   ; como estaba
	call 00090h		;40d0   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
	xor a			;40d3   ; juega una persona
	ld (0c0e9h),a		;40d4   ; es la demostracion
	ld hl,00000h		;40d7   ; sin puntos
	ld (0c13ch),hl		;40da   ; los puntos
	xor a			;40dd   ; primera vuelta, primer circuito
	ld (0c13eh),a		;40de   ; la ronda
	ld (0c13fh),a		;40e1   ; el circuito
elige_el_circuito:
	call elige_el_circuito_y_la_clave		;40e4   ; ocho planos, y el teclado
monta_el_circuito:
	ld hl,09185h		;40e7   ; los nueve circuitos
	ld a,(0c13fh)		;40ea   ; el circuito
	add a,a			;40ed   ; por 2
	ld c,a			;40ee
	ld b,000h		;40ef
	add hl,bc			;40f1
	ld e,(hl)			;40f2
	inc hl			;40f3   ; el tiempo y las vueltas ya estan leidos
	ld d,(hl)			;40f4
	ex de,hl			;40f5
	inc hl			;40f6
	inc hl			;40f7
	inc hl			;40f8
	ld a,(hl)			;40f9
	inc hl			;40fa
	ld (0c12dh),a		;40fb   ; el color de la hierba contra el cielo
	ld a,(hl)			;40fe
	inc hl			;40ff
	ld (0c12eh),a		;4100   ; el de la pista contra la hierba
	ld a,(hl)			;4103
	inc hl			;4104
	ld (0c12fh),a		;4105   ; y el del cielo
	ld a,(hl)			;4108
	inc hl			;4109
	ld (0c0f2h),a		;410a   ; el de los arbustos
	ld a,(hl)			;410d
	inc hl			;410e
	ld (0c0f3h),a		;410f   ; el de las flechas
	ld a,(hl)			;4112
	inc hl			;4113
	ld (0c119h),a		;4114   ; el del aceite
	ld bc,00006h		;4117   ; que hay en el horizonte, en cada tercio de vuelta
	ld de,0c0e1h		;411a   ; lo que hay en el horizonte
	ldir		;411d   ; 6 bytes
	ld de,0e800h		;411f   ; las curvas, sueltas
	call suelta		;4122   ; tantas veces este, o tantos tal cual
	ex de,hl			;4125
	ld (0c0e7h),hl		;4126   ; donde acaba el circuito
	ld b,008h		;4129   ; ocho rectas mas, para mirar lejos
monta_el_circuito_p1:
	ld (hl),000h		;412b
	inc hl			;412d
	djnz monta_el_circuito_p1		;412e
	ld hl,00000h		;4130   ; negro
	ld (0f3eah),hl		;4133
	call 00062h		;4136   ; BIOS CHGCLR - Changes the screen colors
	call 00072h		;4139   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels)
	ld c,060h		;413c   ; la carretera vista desde el borde
	call reparte_el_ancho		;413e   ; C puntos entre 64 lineas
	ld bc,00040h		;4141   ; 64 medidas
	ld de,0c040h		;4144   ; lo que falta hasta el otro borde en cada linea
	ld hl,0c000h		;4147   ; el mapa, 72 por 78
	ldir		;414a   ; 64 bytes
	call prepara_el_cielo_2_derecha		;414c   ; su diagonal, una sola vez
	call prepara_el_cielo_2_izquierda		;414f   ; su diagonal, una sola vez
	ld bc,0e301h		;4152   ; sprites de 16 por 16, al doble
	call 00047h		;4155   ; BIOS WRTVDP - Writes data in the VDP-register
	call 00069h		;4158   ; BIOS CLRSPR - Initialises all sprites
	ld hl,01b53h		;415b
	ld a,003h		;415e
	call 0004dh		;4160   ; BIOS WRTVRM - Writes data in VRAM
	dec l			;4163
	ld a,008h		;4164
	call 0004dh		;4166   ; BIOS WRTVRM - Writes data in VRAM
	ld l,057h		;4169
	ld a,083h		;416b
	call 0004dh		;416d   ; BIOS WRTVRM - Writes data in VRAM
	dec l			;4170
	ld a,004h		;4171
	call 0004dh		;4173   ; BIOS WRTVRM - Writes data in VRAM
	ld l,073h		;4176
	ld a,00ch		;4178
	call 0004dh		;417a   ; BIOS WRTVRM - Writes data in VRAM
	dec l			;417d
	ld a,00ch		;417e
	call 0004dh		;4180   ; BIOS WRTVRM - Writes data in VRAM
	ld l,042h		;4183
	ld a,018h		;4185
	call 0004dh		;4187   ; BIOS WRTVRM - Writes data in VRAM
	ld l,046h		;418a
	ld a,01ch		;418c
	call 0004dh		;418e   ; BIOS WRTVRM - Writes data in VRAM
	ld l,04ah		;4191
	ld a,010h		;4193
	call 0004dh		;4195   ; BIOS WRTVRM - Writes data in VRAM
	ld l,04eh		;4198
	ld a,014h		;419a
	call 0004dh		;419c   ; BIOS WRTVRM - Writes data in VRAM
	ld l,012h		;419f
	ld a,02ch		;41a1
	call 0004dh		;41a3   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;41a6
	ld a,00fh		;41a7
	call 0004dh		;41a9   ; BIOS WRTVRM - Writes data in VRAM
	ld b,004h		;41ac   ; 4 veces
	ld l,020h		;41ae
monta_el_circuito_p2:
	ld a,07fh		;41b0
	call 0004dh		;41b2   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;41b5   ; cuatro casillas cada uno
	inc l			;41b6
	ld a,00ch		;41b7
	call 0004dh		;41b9   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;41bc
	ld a,000h		;41bd
	call 0004dh		;41bf   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;41c2
	djnz monta_el_circuito_p2		;41c3
	ld a,030h		;41c5   ; en medio de la carretera
	ld (0c0ebh),a		;41c7   ; donde va la moto, de lado a lado
	ld a,000h		;41ca   ; a cero
	ld (0c0ech),a		;41cc   ; el cartel de la derecha: a que distancia
	ld a,080h		;41cf
	ld (0c0edh),a		;41d1   ; el cartel de la izquierda: a que distancia
	xor a			;41d4
	ld (0c0f6h),a		;41d5   ; la velocidad
	ld (0c0f7h),a		;41d8   ; lo que falta para el trozo siguiente
	ld (0c0f8h),a		;41db   ; las vueltas del motor
	ld (0c0f9h),a		;41de   ; las vueltas del motor, la parte fina
	ld (0c106h),a		;41e1   ; cuantas caidas
	ld (0c108h),a		;41e4   ; cuantas veces se ha pasado de vueltas
	ld (0c10ah),a		;41e7   ; cuantas salidas de la pista
	ld (0c0f4h),a		;41ea   ; ha dado en el cartel de la derecha
	ld (0c0f5h),a		;41ed   ; ha dado en el cartel de la izquierda
	ld (0c123h),a		;41f0   ; la rueda chirria
	ld (0c124h),a		;41f3   ; lo que queda de resbalar
	ld (0c104h),a		;41f6   ; lo que queda del cambio
	ld (0c125h),a		;41f9   ; lo que queda para levantarse
	ld (0c128h),a		;41fc   ; ha acabado
	ld (0c118h),a		;41ff   ; hay aceite
	ld (0c121h),a		;4202   ; sin usar
	ld (0c122h),a		;4205   ; los pitidos de vuelta nueva
	ld (0c126h),a		;4208   ; ha dado la ultima vuelta
	ld (0c127h),a		;420b   ; el motor ya no acelera
	ld (0c10fh),a		;420e   ; los cuadros de cada segundo
	ld (0c10dh),a		;4211   ; los segundos
	ld (0c10eh),a		;4214   ; los minutos
	ld (0c0efh),a		;4217   ; a la izquierda, una flecha
	ld (0c0f0h),a		;421a   ; a la derecha, una flecha
	ld (0c11fh),a		;421d   ; el rival puede venir de atras
	ld (0c102h),a		;4220   ; ha soltado la palanca
	ld a,0ffh		;4223   ; sin ruido de otra moto
	ld (0c120h),a		;4225   ; no suena la moto del rival
	ld a,001h		;4228   ; primera marcha
	ld (0c101h),a		;422a   ; la marcha
	ld a,(0c0eah)		;422d   ; las vueltas que tiene
	ld (0c105h),a		;4230   ; las vueltas que quedan
	ld hl,00050h		;4233   ; el horizonte, en medio
	ld (0c114h),hl		;4236   ; donde esta el horizonte
	call sale_otro_rival		;4239   ; con sitio, velocidad y color al azar
	ld a,(0c11dh)		;423c   ; la velocidad del rival
	and 0feh		;423f   ; el rival, sin salir
	ld (0c11dh),a		;4241   ; la velocidad del rival
	xor a			;4244
	ld (0c11ch),a		;4245   ; a que distancia esta el rival
	ld a,00ah		;4248   ; diez pasos sin rivales
	ld (0c11ah),a		;424a   ; lo que falta para que salga otro rival
	ld hl,0e800h		;424d   ; el principio del circuito
	ld (0c129h),hl		;4250   ; por que trozo del circuito va
	call monta_la_salida		;4253   ; el marcador y el semaforo

; ----------------------------------------------------------------------
; ===== LA CARRERA: SEIS CURVAS Y LA RECTA =====
; ----------------------------------------------------------------------
recta:		; mira si empieza una curva
	ld a,(0c126h)		;4256   ; ha pasado la ultima vuelta?
	and a			;4259   ; aun quedan vueltas
	jp nz,ultima_recta		;425a   ; hasta pasar la raya
	call hacia_donde		;425d   ; 1, derecha; FFh, izquierda; y mira las teclas
	and a			;4260
	jp m,recta_p3		;4261   ; palanca a la izquierda
	jp nz,se_endereza_p2		;4264   ; a la derecha
	ld (0c112h),a		;4267   ; lo que se mueve de lado
recta_p1:
	xor a			;426a   ; no se inclina
	ld (0c111h),a		;426b   ; cuanto lleva la palanca hacia un lado
recta_p2:
	xor a			;426e   ; recta
	ld (0c110h),a		;426f   ; cuanto va inclinada: de 3 a -3
	call calcula_los_bordes		;4272   ; de las 64 lineas
	call dibuja_la_recta		;4275   ; 256 caracteres, punto a punto
	call mueve_el_motor		;4278   ; con acarreo, se acabo el tiempo
	jp c,tiempo_agotado		;427b
	ld hl,0d800h		;427e   ; los dibujos de la carretera
	ld de,00800h		;4281
	ld bc,00800h		;4284   ; 256 caracteres
	call 0005ch		;4287   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,cartel_en_recto		;428a   ; los carteles, en recto
	call mueve_los_carteles		;428d   ; y mira si se ha chocado con uno
	ld hl,horizonte_en_recto		;4290   ; el horizonte, en recto
	call mueve_el_horizonte		;4293   ; segun las curvas
	call mueve_el_motor		;4296   ; con acarreo, se acabo el tiempo
	jp c,tiempo_agotado		;4299
	ld de,aceite_en_recto		;429c   ; el aceite
	ld hl,rival_en_recto		;429f   ; y el rival
	call mueve_al_rival		;42a2   ; o a la mancha de aceite
	ld a,(0c112h)		;42a5   ; lo que se mueve de lado
	call avanza_por_el_circuito		;42a8   ; curvas, arcen y vueltas
	jp recta		;42ab   ; mira si empieza una curva
recta_p3:
	ld a,0f8h		;42ae   ; ocho puntos a la izquierda
	ld (0c112h),a		;42b0   ; lo que se mueve de lado
	ld a,(0c281h)		;42b3   ; el desvio de la curva en cada linea
	dec a			;42b6   ; la carretera ya se va hacia alli?
	jp p,recta_p1		;42b7
	ld a,(0c111h)		;42ba   ; cuanto lleva la palanca hacia un lado
	and a			;42bd   ; sin palanca
	jp p,recta_p4		;42be
	xor a			;42c1
recta_p4:
	inc a			;42c2
	ld (0c111h),a		;42c3   ; cuanto lleva la palanca hacia un lado
	cp 003h		;42c6   ; tres pasos para inclinarse
	jp c,recta_p2		;42c8
	xor a			;42cb
	ld (0c111h),a		;42cc   ; cuanto lleva la palanca hacia un lado
	dec a			;42cf   ; acaba de inclinarse
	ld (0c113h),a		;42d0   ; acaba de inclinarse
inclinado_1_izquierda:		; la cuesta mas suave
	call hacia_donde		;42d3   ; 1, derecha; FFh, izquierda; y mira las teclas
	and a			;42d6
	jp m,inclinado_1_izquierda_p4		;42d7
	jp z,inclinado_1_izquierda_p1		;42da
	ld a,008h		;42dd   ; a la derecha
inclinado_1_izquierda_p1:
	ld (0c112h),a		;42df   ; lo que se mueve de lado
	ld a,(0c111h)		;42e2   ; cuanto lleva la palanca hacia un lado
	and a			;42e5   ; sin palanca
	jp m,inclinado_1_izquierda_p2		;42e6
	xor a			;42e9
inclinado_1_izquierda_p2:
	dec a			;42ea
	ld (0c111h),a		;42eb   ; cuanto lleva la palanca hacia un lado
	cp 0feh		;42ee   ; dos pasos para levantarse
	jp nc,inclinado_1_izquierda_p7		;42f0
inclinado_1_izquierda_p3:
	xor a			;42f3
	ld (0c111h),a		;42f4   ; cuanto lleva la palanca hacia un lado
	call endereza_1_izquierda		;42f7   ; los colores, derechos otra vez
	ld hl,cartel_en_recto		;42fa
	call mueve_los_carteles		;42fd   ; y mira si se ha chocado con uno
	ld hl,horizonte_en_recto		;4300
	call mueve_el_horizonte		;4303   ; segun las curvas
	jp recta_p2		;4306
inclinado_1_izquierda_p4:
	ld a,0f8h		;4309   ; ocho puntos a la izquierda
	ld (0c112h),a		;430b   ; lo que se mueve de lado
	ld a,(0c281h)		;430e   ; el desvio de la curva en cada linea
	and a			;4311
	jp m,inclinado_1_izquierda_p5		;4312
	jp nz,inclinado_1_izquierda_p3		;4315
	ld a,(0c280h)		;4318   ; el desvio de la curva en cada linea
	and a			;431b
	jp nz,inclinado_1_izquierda_p3		;431c
inclinado_1_izquierda_p5:
	ld a,(0c111h)		;431f   ; cuanto lleva la palanca hacia un lado
	and a			;4322   ; sin palanca
	jp p,inclinado_1_izquierda_p6		;4323
	xor a			;4326
inclinado_1_izquierda_p6:
	inc a			;4327
	ld (0c111h),a		;4328   ; cuanto lleva la palanca hacia un lado
	cp 003h		;432b   ; tres pasos para inclinarse mas
	jp nc,inclinado_1_izquierda_p9		;432d
inclinado_1_izquierda_p7:
	ld a,001h		;4330   ; inclinado uno
	ld (0c110h),a		;4332   ; cuanto va inclinada: de 3 a -3
	call calcula_los_bordes		;4335   ; de las 64 lineas
	ld bc,00000h		;4338
	ld hl,0c400h		;433b   ; los bordes, a cero
inclinado_1_izquierda_p8:
	ld (hl),c			;433e   ; un borde, ya girado
	inc l			;433f
	inc hl			;4340
	djnz inclinado_1_izquierda_p8		;4341
	call gira_1_izquierda		;4343   ; los bordes, girados
	call rellena_los_huecos		;4346   ; rellena los huecos
	call mueve_el_motor		;4349   ; con acarreo, se acabo el tiempo
	jp c,tiempo_agotado		;434c
	ld hl,cartel_1_izquierda		;434f   ; los carteles, girados
	ld a,(0c113h)		;4352   ; acaba de inclinarse
	and a			;4355   ; ya estaba inclinada
	call z,mueve_los_carteles		;4356   ; y mira si se ha chocado con uno
	jp c,inclinado_1_izquierda_p3		;4359
	ld de,aceite_1_izquierda		;435c   ; el aceite
	ld hl,rival_1_izquierda		;435f   ; y el rival
	ld a,(0c113h)		;4362   ; acaba de inclinarse
	and a			;4365   ; ya estaba inclinada
	call z,mueve_al_rival		;4366   ; o a la mancha de aceite
	jp c,inclinado_1_izquierda_p3		;4369
	call dibuja_1_izquierda		;436c   ; dibuja la carretera
	call manda_1_izquierda		;436f   ; y la manda
	ld a,(0c113h)		;4372   ; acaba de inclinarse
	and a			;4375   ; ya estaba inclinada
	call nz,colores_1_izquierda		;4376   ; con sus colores, la primera vez
	xor a			;4379
	ld (0c113h),a		;437a   ; acaba de inclinarse
	ld hl,cartel_1_izquierda		;437d
	call mueve_los_carteles		;4380   ; y mira si se ha chocado con uno
	jp c,inclinado_1_izquierda_p3		;4383
	ld hl,horizonte_1_izquierda		;4386   ; el horizonte
	call mueve_el_horizonte		;4389   ; segun las curvas
	call mueve_el_motor		;438c   ; con acarreo, se acabo el tiempo
	jp c,tiempo_agotado		;438f
	ld de,aceite_1_izquierda		;4392
	ld hl,rival_1_izquierda		;4395
	call mueve_al_rival		;4398   ; o a la mancha de aceite
	jp c,inclinado_1_izquierda_p3		;439b
	ld a,(0c112h)		;439e   ; lo que se mueve de lado
	call avanza_por_el_circuito		;43a1   ; curvas, arcen y vueltas
	jp nc,inclinado_1_izquierda		;43a4   ; la cuesta mas suave
	ld a,(0c111h)		;43a7   ; cuanto lleva la palanca hacia un lado
	and a			;43aa   ; sin palanca
	jp m,inclinado_1_izquierda		;43ab   ; la cuesta mas suave
	xor a			;43ae
	ld (0c111h),a		;43af   ; cuanto lleva la palanca hacia un lado
	jp inclinado_1_izquierda		;43b2   ; la cuesta mas suave
inclinado_1_izquierda_p9:
	xor a			;43b5
	ld (0c111h),a		;43b6   ; cuanto lleva la palanca hacia un lado
	dec a			;43b9   ; acaba de inclinarse
	ld (0c113h),a		;43ba   ; acaba de inclinarse
inclinado_2_izquierda:		; la de en medio
	call hacia_donde		;43bd   ; 1, derecha; FFh, izquierda; y mira las teclas
	and a			;43c0
	jp m,inclinado_2_izquierda_p4		;43c1
	jp z,inclinado_2_izquierda_p1		;43c4
	ld a,008h		;43c7   ; a la derecha
inclinado_2_izquierda_p1:
	ld (0c112h),a		;43c9   ; lo que se mueve de lado
	ld a,(0c111h)		;43cc   ; cuanto lleva la palanca hacia un lado
	and a			;43cf   ; sin palanca
	jp m,inclinado_2_izquierda_p2		;43d0
	xor a			;43d3
inclinado_2_izquierda_p2:
	dec a			;43d4
	ld (0c111h),a		;43d5   ; cuanto lleva la palanca hacia un lado
	cp 0feh		;43d8   ; dos pasos para levantarse
	jp nc,inclinado_2_izquierda_p6		;43da
inclinado_2_izquierda_p3:
	xor a			;43dd
	ld (0c111h),a		;43de   ; cuanto lleva la palanca hacia un lado
	call endereza_2_izquierda		;43e1   ; los colores de la inclinacion de antes
	ld hl,cartel_1_izquierda		;43e4
	call mueve_los_carteles		;43e7   ; y mira si se ha chocado con uno
	ld hl,horizonte_1_izquierda		;43ea
	call mueve_el_horizonte		;43ed   ; segun las curvas
	jp inclinado_1_izquierda_p7		;43f0
inclinado_2_izquierda_p4:
	ld a,0f8h		;43f3   ; ocho puntos a la izquierda
	ld (0c112h),a		;43f5   ; lo que se mueve de lado
	ld hl,(0c129h)		;43f8   ; por que trozo del circuito va
	ld bc,00007h		;43fb   ; lo que viene dentro de siete trozos
	add hl,bc			;43fe
	ld a,(hl)			;43ff
	and a			;4400
	jp p,inclinado_2_izquierda_p3		;4401
	ld a,(0c111h)		;4404   ; cuanto lleva la palanca hacia un lado
	and a			;4407   ; sin palanca
	jp p,inclinado_2_izquierda_p5		;4408
	xor a			;440b
inclinado_2_izquierda_p5:
	inc a			;440c
	ld (0c111h),a		;440d   ; cuanto lleva la palanca hacia un lado
	cp 003h		;4410   ; tres pasos para inclinarse mas
	jp nc,inclinado_2_izquierda_p8		;4412
inclinado_2_izquierda_p6:
	ld a,002h		;4415   ; inclinado dos
	ld (0c110h),a		;4417   ; cuanto va inclinada: de 3 a -3
	call calcula_los_bordes		;441a   ; de las 64 lineas
	ld bc,00000h		;441d
	ld hl,0c400h		;4420   ; los bordes, a cero
inclinado_2_izquierda_p7:
	ld (hl),c			;4423   ; un borde, ya girado
	inc l			;4424
	inc hl			;4425
	djnz inclinado_2_izquierda_p7		;4426
	call gira_2_izquierda		;4428   ; los bordes, girados
	call rellena_los_huecos		;442b   ; rellena los huecos
	call mueve_el_motor		;442e   ; con acarreo, se acabo el tiempo
	jp c,tiempo_agotado		;4431
	ld hl,cartel_2_izquierda		;4434   ; los carteles, girados
	ld a,(0c113h)		;4437   ; acaba de inclinarse
	and a			;443a   ; ya estaba inclinada
	call z,mueve_los_carteles		;443b   ; y mira si se ha chocado con uno
	jp c,se_endereza_p1		;443e
	ld de,aceite_2_izquierda		;4441   ; el aceite
	ld hl,rival_2_izquierda		;4444   ; y el rival
	ld a,(0c113h)		;4447   ; acaba de inclinarse
	and a			;444a   ; ya estaba inclinada
	call z,mueve_al_rival		;444b   ; o a la mancha de aceite
	jp c,se_endereza_p1		;444e
	call dibuja_2_izquierda		;4451   ; dibuja la carretera
	call manda_2_izquierda		;4454   ; y la manda
	ld a,(0c113h)		;4457   ; acaba de inclinarse
	and a			;445a   ; ya estaba inclinada
	call nz,colores_2_izquierda		;445b   ; con sus colores, la primera vez
	xor a			;445e
	ld (0c113h),a		;445f   ; acaba de inclinarse
	ld hl,cartel_2_izquierda		;4462
	call mueve_los_carteles		;4465   ; y mira si se ha chocado con uno
	jp c,se_endereza_p1		;4468
	ld hl,horizonte_2_izquierda		;446b   ; el horizonte
	call mueve_el_horizonte		;446e   ; segun las curvas
	call mueve_el_motor		;4471   ; con acarreo, se acabo el tiempo
	jp c,tiempo_agotado		;4474
	ld de,aceite_2_izquierda		;4477
	ld hl,rival_2_izquierda		;447a
	call mueve_al_rival		;447d   ; o a la mancha de aceite
	jp c,se_endereza_p1		;4480
	ld a,(0c112h)		;4483   ; lo que se mueve de lado
	call avanza_por_el_circuito		;4486   ; curvas, arcen y vueltas
	jp nc,inclinado_2_izquierda		;4489   ; la de en medio
	ld a,(0c111h)		;448c   ; cuanto lleva la palanca hacia un lado
	and a			;448f   ; sin palanca
	jp m,inclinado_2_izquierda		;4490   ; la de en medio
	xor a			;4493
	ld (0c111h),a		;4494   ; cuanto lleva la palanca hacia un lado
	jp inclinado_2_izquierda		;4497   ; la de en medio
inclinado_2_izquierda_p8:
	xor a			;449a
	ld (0c111h),a		;449b   ; cuanto lleva la palanca hacia un lado
	dec a			;449e   ; acaba de inclinarse
	ld (0c113h),a		;449f   ; acaba de inclinarse
inclinado_3_izquierda:		; la mas fuerte
	call hacia_donde		;44a2   ; 1, derecha; FFh, izquierda; y mira las teclas
	and a			;44a5
	jp m,inclinado_3_izquierda_p4		;44a6
	jp z,inclinado_3_izquierda_p1		;44a9
	ld a,008h		;44ac   ; a la derecha
inclinado_3_izquierda_p1:
	ld (0c112h),a		;44ae   ; lo que se mueve de lado
	ld a,(0c111h)		;44b1   ; cuanto lleva la palanca hacia un lado
	and a			;44b4   ; sin palanca
	jp m,inclinado_3_izquierda_p2		;44b5
	xor a			;44b8
inclinado_3_izquierda_p2:
	dec a			;44b9
	ld (0c111h),a		;44ba   ; cuanto lleva la palanca hacia un lado
	cp 0feh		;44bd   ; dos pasos para levantarse
	jp nc,inclinado_3_izquierda_p6		;44bf
inclinado_3_izquierda_p3:
	xor a			;44c2
	ld (0c111h),a		;44c3   ; cuanto lleva la palanca hacia un lado
	call endereza_3_izquierda		;44c6   ; los colores de la inclinacion de antes
	ld hl,cartel_2_izquierda		;44c9
	call mueve_los_carteles		;44cc   ; y mira si se ha chocado con uno
	ld hl,horizonte_2_izquierda		;44cf
	call mueve_el_horizonte		;44d2   ; segun las curvas
	jp inclinado_2_izquierda_p6		;44d5
inclinado_3_izquierda_p4:
	ld a,0f8h		;44d8   ; ocho puntos a la izquierda
	ld (0c112h),a		;44da   ; lo que se mueve de lado
	ld hl,(0c129h)		;44dd   ; por que trozo del circuito va
	ld bc,00007h		;44e0   ; lo que viene dentro de siete trozos
	add hl,bc			;44e3
	ld a,(hl)			;44e4
	and a			;44e5
	jp p,inclinado_3_izquierda_p3		;44e6
	ld a,(0c111h)		;44e9   ; cuanto lleva la palanca hacia un lado
	and a			;44ec   ; sin palanca
	jp p,inclinado_3_izquierda_p5		;44ed
	xor a			;44f0
inclinado_3_izquierda_p5:
	ld (0c111h),a		;44f1   ; cuanto lleva la palanca hacia un lado
inclinado_3_izquierda_p6:
	ld a,003h		;44f4   ; inclinado tres
	ld (0c110h),a		;44f6   ; cuanto va inclinada: de 3 a -3
	call calcula_los_bordes		;44f9   ; de las 64 lineas
	ld bc,00000h		;44fc
	ld hl,0c400h		;44ff   ; los bordes, a cero
inclinado_3_izquierda_p7:
	ld (hl),c			;4502   ; un borde, ya girado
	inc l			;4503
	inc hl			;4504
	djnz inclinado_3_izquierda_p7		;4505
	call gira_3_izquierda		;4507   ; los bordes, girados
	call rellena_los_huecos		;450a   ; rellena los huecos
	call mueve_el_motor		;450d   ; con acarreo, se acabo el tiempo
	jp c,tiempo_agotado		;4510
	ld hl,cartel_3_izquierda		;4513   ; los carteles, girados
	ld a,(0c113h)		;4516   ; acaba de inclinarse
	and a			;4519   ; ya estaba inclinada
	call z,mueve_los_carteles		;451a   ; y mira si se ha chocado con uno
	jp c,se_endereza		;451d   ; desde la izquierda
	ld de,aceite_3_izquierda		;4520   ; el aceite
	ld hl,rival_3_izquierda		;4523   ; y el rival
	ld a,(0c113h)		;4526   ; acaba de inclinarse
	and a			;4529   ; ya estaba inclinada
	call z,mueve_al_rival		;452a   ; o a la mancha de aceite
	jp c,se_endereza		;452d   ; desde la izquierda
	call dibuja_3_izquierda		;4530   ; dibuja la carretera
	call manda_3_izquierda		;4533   ; y la manda
	ld a,(0c113h)		;4536   ; acaba de inclinarse
	and a			;4539   ; ya estaba inclinada
	call nz,colores_3_izquierda		;453a   ; con sus colores, la primera vez
	xor a			;453d
	ld (0c113h),a		;453e   ; acaba de inclinarse
	ld hl,cartel_3_izquierda		;4541
	call mueve_los_carteles		;4544   ; y mira si se ha chocado con uno
	jp c,se_endereza		;4547   ; desde la izquierda
	ld hl,horizonte_3_izquierda		;454a   ; el horizonte
	call mueve_el_horizonte		;454d   ; segun las curvas
	call mueve_el_motor		;4550   ; con acarreo, se acabo el tiempo
	jp c,tiempo_agotado		;4553
	ld de,aceite_3_izquierda		;4556
	ld hl,rival_3_izquierda		;4559
	call mueve_al_rival		;455c   ; o a la mancha de aceite
	jp c,se_endereza		;455f   ; desde la izquierda
	ld a,(0c112h)		;4562   ; lo que se mueve de lado
	call avanza_por_el_circuito		;4565   ; curvas, arcen y vueltas
	jp nc,inclinado_3_izquierda		;4568   ; la mas fuerte
	ld a,(0c111h)		;456b   ; cuanto lleva la palanca hacia un lado
	and a			;456e   ; sin palanca
	jp m,inclinado_3_izquierda		;456f   ; la mas fuerte
	xor a			;4572
	ld (0c111h),a		;4573   ; cuanto lleva la palanca hacia un lado
	jp inclinado_3_izquierda		;4576   ; la mas fuerte
se_endereza:		; desde la izquierda
	call endereza_3_izquierda		;4579   ; de la tercera a la segunda
se_endereza_p1:
	call endereza_2_izquierda		;457c   ; de la segunda a la primera
	call endereza_1_izquierda		;457f   ; y de la primera, a la recta
	ld hl,cartel_en_recto		;4582
	call mueve_los_carteles		;4585   ; y mira si se ha chocado con uno
	ld hl,horizonte_en_recto		;4588
	call mueve_el_horizonte		;458b   ; segun las curvas
	xor a			;458e
	ld (0c111h),a		;458f   ; cuanto lleva la palanca hacia un lado
	jp recta		;4592   ; mira si empieza una curva
se_endereza_p2:
	ld a,008h		;4595   ; ocho puntos a la derecha
	ld (0c112h),a		;4597   ; lo que se mueve de lado
	ld a,(0c281h)		;459a   ; el desvio de la curva en cada linea
	inc a			;459d   ; la carretera ya se va hacia alli?
	jp m,recta_p1		;459e
	ld a,(0c111h)		;45a1   ; cuanto lleva la palanca hacia un lado
	and a			;45a4   ; sin palanca
	jp m,se_endereza_p3		;45a5
	xor a			;45a8
se_endereza_p3:
	dec a			;45a9
	ld (0c111h),a		;45aa   ; cuanto lleva la palanca hacia un lado
	cp 0feh		;45ad   ; tres pasos para inclinarse
	jp nc,recta_p2		;45af
	xor a			;45b2
	ld (0c111h),a		;45b3   ; cuanto lleva la palanca hacia un lado
	dec a			;45b6   ; acaba de inclinarse
	ld (0c113h),a		;45b7   ; acaba de inclinarse
inclinado_1_derecha:		; la mas suave
	call hacia_donde		;45ba   ; 1, derecha; FFh, izquierda; y mira las teclas
	and a			;45bd
	jp z,inclinado_1_derecha_p1		;45be
	jp p,inclinado_1_derecha_p4		;45c1
	ld a,0f8h		;45c4   ; a la izquierda
inclinado_1_derecha_p1:
	ld (0c112h),a		;45c6   ; lo que se mueve de lado
	ld a,(0c111h)		;45c9   ; cuanto lleva la palanca hacia un lado
	and a			;45cc   ; sin palanca
	jp p,inclinado_1_derecha_p2		;45cd
	xor a			;45d0
inclinado_1_derecha_p2:
	inc a			;45d1
	ld (0c111h),a		;45d2   ; cuanto lleva la palanca hacia un lado
	cp 003h		;45d5   ; dos pasos para levantarse
	jp c,inclinado_1_derecha_p6		;45d7
inclinado_1_derecha_p3:
	xor a			;45da
	ld (0c111h),a		;45db   ; cuanto lleva la palanca hacia un lado
	call endereza_1_derecha		;45de   ; los colores, derechos otra vez
	ld hl,cartel_en_recto		;45e1
	call mueve_los_carteles		;45e4   ; y mira si se ha chocado con uno
	ld hl,horizonte_en_recto		;45e7
	call mueve_el_horizonte		;45ea   ; segun las curvas
	jp recta_p2		;45ed
inclinado_1_derecha_p4:
	ld a,008h		;45f0   ; ocho puntos a la derecha
	ld (0c112h),a		;45f2   ; lo que se mueve de lado
	ld a,(0c281h)		;45f5   ; el desvio de la curva en cada linea
	and a			;45f8
	jp m,inclinado_1_derecha_p3		;45f9
	ld a,(0c111h)		;45fc   ; cuanto lleva la palanca hacia un lado
	and a			;45ff   ; sin palanca
	jp m,inclinado_1_derecha_p5		;4600
	xor a			;4603
inclinado_1_derecha_p5:
	dec a			;4604
	ld (0c111h),a		;4605   ; cuanto lleva la palanca hacia un lado
	cp 0feh		;4608   ; tres pasos para inclinarse mas
	jp c,inclinado_1_derecha_p8		;460a
inclinado_1_derecha_p6:
	ld a,0ffh		;460d   ; inclinado uno, al otro lado
	ld (0c110h),a		;460f   ; cuanto va inclinada: de 3 a -3
	call calcula_los_bordes		;4612   ; de las 64 lineas
	ld bc,00000h		;4615
	ld hl,0c400h		;4618   ; los bordes, a cero
inclinado_1_derecha_p7:
	ld (hl),c			;461b   ; un borde, ya girado
	inc l			;461c
	inc hl			;461d
	djnz inclinado_1_derecha_p7		;461e
	call gira_1_derecha		;4620   ; los bordes, girados
	call rellena_los_huecos		;4623   ; rellena los huecos
	call mueve_el_motor		;4626   ; con acarreo, se acabo el tiempo
	jp c,tiempo_agotado		;4629
	ld hl,cartel_1_derecha		;462c   ; los carteles, girados
	ld a,(0c113h)		;462f   ; acaba de inclinarse
	and a			;4632   ; ya estaba inclinada
	call z,mueve_los_carteles		;4633   ; y mira si se ha chocado con uno
	jp c,inclinado_1_derecha_p3		;4636
	ld de,aceite_1_derecha		;4639   ; el aceite
	ld hl,rival_1_derecha		;463c   ; y el rival
	ld a,(0c113h)		;463f   ; acaba de inclinarse
	and a			;4642   ; ya estaba inclinada
	call z,mueve_al_rival		;4643   ; o a la mancha de aceite
	jp c,inclinado_1_derecha_p3		;4646
	call dibuja_1_derecha		;4649   ; dibuja la carretera
	call manda_1_derecha		;464c   ; y la manda
	ld a,(0c113h)		;464f   ; acaba de inclinarse
	and a			;4652   ; ya estaba inclinada
	call nz,colores_1_derecha		;4653   ; con sus colores, la primera vez
	xor a			;4656
	ld (0c113h),a		;4657   ; acaba de inclinarse
	ld hl,cartel_1_derecha		;465a
	call mueve_los_carteles		;465d   ; y mira si se ha chocado con uno
	jp c,inclinado_1_derecha_p3		;4660
	ld hl,horizonte_1_derecha		;4663   ; el horizonte
	call mueve_el_horizonte		;4666   ; segun las curvas
	call mueve_el_motor		;4669   ; con acarreo, se acabo el tiempo
	jp c,tiempo_agotado		;466c
	ld de,aceite_1_derecha		;466f
	ld hl,rival_1_derecha		;4672
	call mueve_al_rival		;4675   ; o a la mancha de aceite
	jp c,inclinado_1_derecha_p3		;4678
	ld a,(0c112h)		;467b   ; lo que se mueve de lado
	call avanza_por_el_circuito		;467e   ; curvas, arcen y vueltas
	jp nc,inclinado_1_derecha		;4681   ; la mas suave
	ld a,(0c111h)		;4684   ; cuanto lleva la palanca hacia un lado
	and a			;4687   ; sin palanca
	jp p,inclinado_1_derecha		;4688   ; la mas suave
	xor a			;468b
	ld (0c111h),a		;468c   ; cuanto lleva la palanca hacia un lado
	jp inclinado_1_derecha		;468f   ; la mas suave
inclinado_1_derecha_p8:
	xor a			;4692
	ld (0c111h),a		;4693   ; cuanto lleva la palanca hacia un lado
	dec a			;4696   ; acaba de inclinarse
	ld (0c113h),a		;4697   ; acaba de inclinarse
inclinado_2_derecha:		; la de en medio
	call hacia_donde		;469a   ; 1, derecha; FFh, izquierda; y mira las teclas
	and a			;469d
	jp z,inclinado_2_derecha_p1		;469e
	jp p,inclinado_2_derecha_p4		;46a1
	ld a,0f8h		;46a4   ; a la izquierda
inclinado_2_derecha_p1:
	ld (0c112h),a		;46a6   ; lo que se mueve de lado
	ld a,(0c111h)		;46a9   ; cuanto lleva la palanca hacia un lado
	and a			;46ac   ; sin palanca
	jp p,inclinado_2_derecha_p2		;46ad
	xor a			;46b0
inclinado_2_derecha_p2:
	inc a			;46b1
	ld (0c111h),a		;46b2   ; cuanto lleva la palanca hacia un lado
	cp 003h		;46b5   ; dos pasos para levantarse
	jp c,inclinado_2_derecha_p6		;46b7
inclinado_2_derecha_p3:
	xor a			;46ba
	ld (0c111h),a		;46bb   ; cuanto lleva la palanca hacia un lado
	call endereza_2_derecha		;46be   ; los colores de la inclinacion de antes
	ld hl,cartel_1_derecha		;46c1
	call mueve_los_carteles		;46c4   ; y mira si se ha chocado con uno
	ld hl,horizonte_1_derecha		;46c7
	call mueve_el_horizonte		;46ca   ; segun las curvas
	jp inclinado_1_derecha_p6		;46cd
inclinado_2_derecha_p4:
	ld a,008h		;46d0   ; ocho puntos a la derecha
	ld (0c112h),a		;46d2   ; lo que se mueve de lado
	ld hl,(0c129h)		;46d5   ; por que trozo del circuito va
	ld bc,00005h		;46d8   ; lo que viene dentro de cinco trozos
	add hl,bc			;46db
	ld a,(hl)			;46dc
	dec a			;46dd
	jp m,inclinado_2_derecha_p3		;46de
	ld a,(0c111h)		;46e1   ; cuanto lleva la palanca hacia un lado
	and a			;46e4   ; sin palanca
	jp m,inclinado_2_derecha_p5		;46e5
	xor a			;46e8
inclinado_2_derecha_p5:
	dec a			;46e9
	ld (0c111h),a		;46ea   ; cuanto lleva la palanca hacia un lado
	cp 0feh		;46ed   ; tres pasos para inclinarse mas
	jp c,inclinado_2_derecha_p8		;46ef
inclinado_2_derecha_p6:
	ld a,0feh		;46f2   ; inclinado dos, al otro lado
	ld (0c110h),a		;46f4   ; cuanto va inclinada: de 3 a -3
	call calcula_los_bordes		;46f7   ; de las 64 lineas
	ld bc,00000h		;46fa
	ld hl,0c400h		;46fd   ; los bordes, a cero
inclinado_2_derecha_p7:
	ld (hl),c			;4700   ; un borde, ya girado
	inc l			;4701
	inc hl			;4702
	djnz inclinado_2_derecha_p7		;4703
	call gira_2_derecha		;4705   ; los bordes, girados
	call rellena_los_huecos		;4708   ; rellena los huecos
	call mueve_el_motor		;470b   ; con acarreo, se acabo el tiempo
	jp c,tiempo_agotado		;470e
	ld hl,cartel_2_derecha		;4711   ; los carteles, girados
	ld a,(0c113h)		;4714   ; acaba de inclinarse
	and a			;4717   ; ya estaba inclinada
	call z,mueve_los_carteles		;4718   ; y mira si se ha chocado con uno
	jp c,se_endereza_desde_la_derecha_p1		;471b
	ld de,aceite_2_derecha		;471e   ; el aceite
	ld hl,rival_2_derecha		;4721   ; y el rival
	ld a,(0c113h)		;4724   ; acaba de inclinarse
	and a			;4727   ; ya estaba inclinada
	call z,mueve_al_rival		;4728   ; o a la mancha de aceite
	jp c,se_endereza_desde_la_derecha_p1		;472b
	call dibuja_2_derecha		;472e   ; dibuja la carretera
	call manda_2_derecha		;4731   ; y la manda
	ld a,(0c113h)		;4734   ; acaba de inclinarse
	and a			;4737   ; ya estaba inclinada
	call nz,colores_2_derecha		;4738   ; con sus colores, la primera vez
	xor a			;473b
	ld (0c113h),a		;473c   ; acaba de inclinarse
	ld hl,cartel_2_derecha		;473f
	call mueve_los_carteles		;4742   ; y mira si se ha chocado con uno
	jp c,se_endereza_desde_la_derecha_p1		;4745
	ld hl,horizonte_2_derecha		;4748   ; el horizonte
	call mueve_el_horizonte		;474b   ; segun las curvas
	call mueve_el_motor		;474e   ; con acarreo, se acabo el tiempo
	jp c,tiempo_agotado		;4751
	ld de,aceite_2_derecha		;4754
	ld hl,rival_2_derecha		;4757
	call mueve_al_rival		;475a   ; o a la mancha de aceite
	jp c,se_endereza_desde_la_derecha_p1		;475d
	ld a,(0c112h)		;4760   ; lo que se mueve de lado
	call avanza_por_el_circuito		;4763   ; curvas, arcen y vueltas
	jp nc,inclinado_2_derecha		;4766   ; la de en medio
	ld a,(0c111h)		;4769   ; cuanto lleva la palanca hacia un lado
	and a			;476c   ; sin palanca
	jp p,inclinado_2_derecha		;476d   ; la de en medio
	xor a			;4770
	ld (0c111h),a		;4771   ; cuanto lleva la palanca hacia un lado
	jp inclinado_2_derecha		;4774   ; la de en medio
inclinado_2_derecha_p8:
	xor a			;4777
	ld (0c111h),a		;4778   ; cuanto lleva la palanca hacia un lado
	dec a			;477b   ; acaba de inclinarse
	ld (0c113h),a		;477c   ; acaba de inclinarse
inclinado_3_derecha:		; la mas fuerte
	call hacia_donde		;477f   ; 1, derecha; FFh, izquierda; y mira las teclas
	and a			;4782
	jp z,inclinado_3_derecha_p1		;4783
	jp p,inclinado_3_derecha_p4		;4786
	ld a,0f8h		;4789   ; a la izquierda
inclinado_3_derecha_p1:
	ld (0c112h),a		;478b   ; lo que se mueve de lado
	ld a,(0c111h)		;478e   ; cuanto lleva la palanca hacia un lado
	and a			;4791   ; sin palanca
	jp p,inclinado_3_derecha_p2		;4792
	xor a			;4795
inclinado_3_derecha_p2:
	inc a			;4796
	ld (0c111h),a		;4797   ; cuanto lleva la palanca hacia un lado
	cp 003h		;479a   ; dos pasos para levantarse
	jp c,inclinado_3_derecha_p6		;479c
inclinado_3_derecha_p3:
	xor a			;479f
	ld (0c111h),a		;47a0   ; cuanto lleva la palanca hacia un lado
	call endereza_3_derecha		;47a3   ; los colores de la inclinacion de antes
	ld hl,cartel_2_derecha		;47a6
	call mueve_los_carteles		;47a9   ; y mira si se ha chocado con uno
	ld hl,horizonte_2_derecha		;47ac
	call mueve_el_horizonte		;47af   ; segun las curvas
	jp inclinado_2_derecha_p6		;47b2
inclinado_3_derecha_p4:
	ld a,008h		;47b5   ; ocho puntos a la derecha
	ld (0c112h),a		;47b7   ; lo que se mueve de lado
	ld hl,(0c129h)		;47ba   ; por que trozo del circuito va
	ld bc,00007h		;47bd   ; lo que viene dentro de siete trozos
	add hl,bc			;47c0
	ld a,(hl)			;47c1
	dec a			;47c2
	jp m,inclinado_3_derecha_p3		;47c3
	ld a,(0c111h)		;47c6   ; cuanto lleva la palanca hacia un lado
	and a			;47c9   ; sin palanca
	jp m,inclinado_3_derecha_p5		;47ca
	xor a			;47cd
inclinado_3_derecha_p5:
	dec a			;47ce
inclinado_3_derecha_p6:
	ld a,0fdh		;47cf   ; inclinado tres, al otro lado
	ld (0c110h),a		;47d1   ; cuanto va inclinada: de 3 a -3
	call calcula_los_bordes		;47d4   ; de las 64 lineas
	ld bc,00000h		;47d7
	ld hl,0c400h		;47da   ; los bordes, a cero
inclinado_3_derecha_p7:
	ld (hl),c			;47dd   ; un borde, ya girado
	inc l			;47de
	inc hl			;47df
	djnz inclinado_3_derecha_p7		;47e0
	call gira_3_derecha		;47e2   ; los bordes, girados
	call rellena_los_huecos		;47e5   ; rellena los huecos
	call mueve_el_motor		;47e8   ; con acarreo, se acabo el tiempo
	jp c,tiempo_agotado		;47eb
	ld hl,cartel_3_derecha		;47ee   ; los carteles, girados
	ld a,(0c113h)		;47f1   ; acaba de inclinarse
	and a			;47f4   ; ya estaba inclinada
	call z,mueve_los_carteles		;47f5   ; y mira si se ha chocado con uno
	jp c,se_endereza_desde_la_derecha		;47f8
	ld de,aceite_3_derecha		;47fb   ; el aceite
	ld hl,rival_3_derecha		;47fe   ; y el rival
	ld a,(0c113h)		;4801   ; acaba de inclinarse
	and a			;4804   ; ya estaba inclinada
	call z,mueve_al_rival		;4805   ; o a la mancha de aceite
	jp c,se_endereza_desde_la_derecha		;4808
	call dibuja_3_derecha		;480b   ; dibuja la carretera
	call manda_3_derecha		;480e   ; y la manda
	ld a,(0c113h)		;4811   ; acaba de inclinarse
	and a			;4814   ; ya estaba inclinada
	call nz,colores_3_derecha		;4815   ; con sus colores, la primera vez
	xor a			;4818
	ld (0c113h),a		;4819   ; acaba de inclinarse
	ld hl,cartel_3_derecha		;481c
	call mueve_los_carteles		;481f   ; y mira si se ha chocado con uno
	jp c,se_endereza_desde_la_derecha		;4822
	ld hl,horizonte_3_derecha		;4825   ; el horizonte
	call mueve_el_horizonte		;4828   ; segun las curvas
	call mueve_el_motor		;482b   ; con acarreo, se acabo el tiempo
	jp c,tiempo_agotado		;482e
	ld de,aceite_3_derecha		;4831
	ld hl,rival_3_derecha		;4834
	call mueve_al_rival		;4837   ; o a la mancha de aceite
	jp c,se_endereza_desde_la_derecha		;483a
	ld a,(0c112h)		;483d   ; lo que se mueve de lado
	call avanza_por_el_circuito		;4840   ; curvas, arcen y vueltas
	jp nc,inclinado_3_derecha		;4843   ; la mas fuerte
	ld a,(0c111h)		;4846   ; cuanto lleva la palanca hacia un lado
	and a			;4849   ; sin palanca
	jp p,inclinado_3_derecha		;484a   ; la mas fuerte
	xor a			;484d
	ld (0c111h),a		;484e   ; cuanto lleva la palanca hacia un lado
	jp inclinado_3_derecha		;4851   ; la mas fuerte
se_endereza_desde_la_derecha:
	call endereza_3_derecha		;4854   ; de la tercera a la segunda
se_endereza_desde_la_derecha_p1:
	call endereza_2_derecha		;4857   ; de la segunda a la primera
	call endereza_1_derecha		;485a   ; y de la primera, a la recta
	ld hl,cartel_en_recto		;485d
	call mueve_los_carteles		;4860   ; y mira si se ha chocado con uno
	ld hl,horizonte_en_recto		;4863
	call mueve_el_horizonte		;4866   ; segun las curvas
	xor a			;4869
	ld (0c111h),a		;486a   ; cuanto lleva la palanca hacia un lado
	jp recta		;486d   ; mira si empieza una curva

; ----------------------------------------------------------------------
; ===== LA META Y LOS PUNTOS =====
; ----------------------------------------------------------------------
ultima_recta:		; hasta pasar la raya
	xor a			;4870   ; la raya, aun lejos
	ld (0c130h),a		;4871   ; a que distancia esta la meta
	ld (0c133h),a		;4874   ; que lineas de puntos ocupa la meta
ultima_recta_p1:
	call hacia_donde		;4877   ; 1, derecha; FFh, izquierda; y mira las teclas
	add a,a			;487a   ; la palanca, por ocho
	add a,a			;487b
	add a,a			;487c
	ld (0c112h),a		;487d   ; lo que se mueve de lado
	ld hl,0e800h		;4880   ; siempre recto
	ld (0c129h),hl		;4883   ; por que trozo del circuito va
	call calcula_los_bordes		;4886   ; de las 64 lineas
	call dibuja_la_recta		;4889   ; 256 caracteres, punto a punto
	call mueve_el_motor		;488c   ; con acarreo, se acabo el tiempo
	jp c,tiempo_agotado		;488f
	ld hl,0d800h		;4892   ; los dibujos de la carretera
	ld de,00800h		;4895
	ld bc,00800h		;4898   ; 256 caracteres
	call 0005ch		;489b   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,cartel_en_recto		;489e   ; los carteles, en recto
	call mueve_los_carteles		;48a1   ; y mira si se ha chocado con uno
	ld hl,horizonte_en_recto		;48a4   ; el horizonte, en recto
	call mueve_el_horizonte		;48a7   ; segun las curvas
	call mueve_el_motor		;48aa   ; con acarreo, se acabo el tiempo
	jp c,tiempo_agotado		;48ad
	ld de,aceite_en_recto		;48b0
	ld hl,rival_en_recto		;48b3
	call mueve_al_rival		;48b6   ; o a la mancha de aceite
	call acerca_la_meta		;48b9   ; acerca la raya
	jp c,ultima_recta_p3		;48bc
ultima_recta_p2:
	ld a,(0c112h)		;48bf   ; lo que se mueve de lado
	call avanza_por_el_circuito		;48c2   ; un paso mas
	jp ultima_recta_p1		;48c5
ultima_recta_p3:
	ld a,0ffh		;48c8   ; corta el motor
	ld (0c128h),a		;48ca   ; ha acabado
	ld (0c127h),a		;48cd   ; el motor ya no acelera
	ld a,(0c0f6h)		;48d0   ; la velocidad
	and a			;48d3   ; hasta que se pare
	jp nz,ultima_recta_p2		;48d4
	call quita_la_interrupcion		;48d7   ; como estaba
	call vueltas_que_quedan		;48da
	ld a,0bfh		;48dd   ; sin sonido
	ld (0c12bh),a		;48df   ; lo que suena en cada voz
	call 00090h		;48e2   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
	ld hl,091fdh		;48e5   ; GOAL
	ld de,03900h		;48e8   ; en los sprites
	call escribe		;48eb   ; hasta un cero
	ld hl,01b00h		;48ee
	ld a,00fh		;48f1   ; a esa altura
	call 0004dh		;48f3   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;48f6
	ld a,060h		;48f7   ; la mitad izquierda
	call 0004dh		;48f9   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;48fc
	ld a,020h		;48fd   ; su dibujo
	call 0004dh		;48ff   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;4902
	ld a,(09162h)		;4903
	call 0004dh		;4906   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;4909
	ld a,00fh		;490a
	call 0004dh		;490c   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;490f
	ld a,080h		;4910   ; la mitad derecha
	call 0004dh		;4912   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;4915
	ld a,024h		;4916   ; su dibujo
	call 0004dh		;4918   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;491b
	ld a,(09162h)		;491c
	call 0004dh		;491f   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,093efh		;4922   ; la musica de la meta
	ld (0c147h),hl		;4925   ; la voz A
	ld hl,09426h		;4928   ; musica de la meta b
	ld (0c149h),hl		;492b   ; la voz B
	ld hl,0943ah		;492e   ; musica de la meta c
	ld (0c14bh),hl		;4931   ; la voz C
	ld a,001h		;4934
	ld (0c142h),a		;4936   ; lo que falta para la nota
	ld (0c141h),a		;4939   ; cada cuanto toca la musica
	ld (0c145h),a		;493c   ; lo que le queda a la nota
	ld a,008h		;493f   ; volumen de la voz A
	ld e,010h		;4941   ; las tres voces, con caida
	call 00093h		;4943   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;4946
	call 00093h		;4947   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;494a
	call 00093h		;494b   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;494e
	ld e,000h		;494f
	call 00093h		;4951   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;4954
	ld e,07dh		;4955   ; lo que tarda
	call 00093h		;4957   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;495a
	ld e,000h		;495b
	call 00093h		;495d   ; BIOS WRTPSG - Writes data to PSG-register
	call pon_la_interrupcion_de_la_meta		;4960   ; la musica corta
	ld hl,01400h		;4963   ; veinte vueltas de 256
	exx			;4966
ultima_recta_p4:
	ld a,080h		;4967   ; en rojo
	ld hl,03210h		;4969   ; los letreros del marcador
	ld bc,00028h		;496c   ; cinco
	call 00056h		;496f   ; BIOS FILVRM - Fills VRAM with value
	exx			;4972
	inc l			;4973
	exx			;4974
	jr nz,ultima_recta_p4		;4975
ultima_recta_p5:
	ld a,0f0h		;4977   ; y en blanco
	ld hl,03210h		;4979
	ld bc,00028h		;497c   ; 40 lineas
	call 00056h		;497f   ; BIOS FILVRM - Fills VRAM with value
	exx			;4982
	inc l			;4983
	exx			;4984
	jr nz,ultima_recta_p5		;4985
	ld hl,01b00h		;4987   ; GOAL parpadea
	call 0004ah		;498a   ; BIOS RDVRM - Reads the content of VRAM
	xor 0deh		;498d   ; un color por otro
	call 0004dh		;498f   ; BIOS WRTVRM - Writes data in VRAM
	ld l,004h		;4992
	call 0004ah		;4994   ; BIOS RDVRM - Reads the content of VRAM
	xor 0deh		;4997
	call 0004dh		;4999   ; BIOS WRTVRM - Writes data in VRAM
	exx			;499c
	dec h			;499d
	exx			;499e
	jp nz,ultima_recta_p4		;499f
	call quita_la_interrupcion		;49a2   ; como estaba
	call 00090h		;49a5   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
	call 00072h		;49a8   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels)
	call 000c3h		;49ab   ; BIOS CLS - Clears the screen
	call 00069h		;49ae   ; BIOS CLRSPR - Initialises all sprites
	ld a,0bfh		;49b1   ; sin sonido
	ld (0c12bh),a		;49b3   ; lo que suena en cada voz
	call 00090h		;49b6   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
	ld a,080h		;49b9
	ld hl,02400h		;49bb   ; el color del caracter 128, linea 0
	ld bc,00300h		;49be   ; 768 lineas
	call 00056h		;49c1   ; BIOS FILVRM - Fills VRAM with value
	ld a,0f0h		;49c4
	ld hl,02900h		;49c6   ; el color del caracter 288, linea 0
	ld bc,00500h		;49c9   ; 1280 lineas
	call 00056h		;49cc   ; BIOS FILVRM - Fills VRAM with value
	ld a,0b0h		;49cf
	ld hl,03000h		;49d1
	ld bc,00500h		;49d4   ; 1280 lineas
	call 00056h		;49d7   ; BIOS FILVRM - Fills VRAM with value
	ld hl,09259h		;49da   ; QUALIFY
	ld de,00450h		;49dd
	call escribe		;49e0   ; hasta un cero
	ld hl,(0c10bh)		;49e3   ; el tiempo limite
	ld de,00490h		;49e6
	call escribe_un_tiempo		;49e9   ; minutos y segundos
	ld hl,09262h		;49ec   ; YOUR TIME
	ld de,00648h		;49ef
	call escribe		;49f2   ; hasta un cero
	ld hl,(0c10dh)		;49f5   ; los segundos
	ld de,00698h		;49f8
	call escribe_un_tiempo		;49fb   ; minutos y segundos
	ld hl,09271h		;49fe   ; SCORE
	ld de,00950h		;4a01
	call escribe		;4a04   ; hasta un cero
	ld hl,00000h		;4a07
	ld de,00988h		;4a0a
	call escribe_los_puntos		;4a0d   ; cinco cifras; la ultima, siempre un cero
	call pitido_corto		;4a10   ; al escribir
	ld a,007h		;4a13
	call pausa		;4a15   ; A, cuantas
	ld a,(0c13fh)		;4a18   ; el circuito
	and 00ch		;4a1b   ; cada cuatro circuitos,
	rrca			;4a1d
	rrca			;4a1e
	ld b,a			;4a1f
	ld a,(0c13eh)		;4a20   ; la ronda
	add a,a			;4a23   ; y cada vuelta entera, dos mas
	add a,b			;4a24
	add a,002h		;4a25   ; mas puntos por segundo
	ld (0c136h),a		;4a27   ; puntos por segundo, o el plano que parpadea
	ld hl,(0c10dh)		;4a2a   ; los segundos
	ld de,(0c10bh)		;4a2d   ; el tiempo limite
	ld bc,00000h		;4a31   ; los puntos de este
ultima_recta_p6:
	rst 20h			;4a34   ; compara HL y DE
	jp z,ultima_recta_p10		;4a35
	ld a,l			;4a38
	add a,001h		;4a39   ; un segundo mas,
	daa			;4a3b   ; en decimal
	ld l,a			;4a3c
	cp 060h		;4a3d   ; hasta el limite
	jp nz,ultima_recta_p7		;4a3f
	ld l,000h		;4a42   ; un minuto
	ld a,h			;4a44
	add a,001h		;4a45
	daa			;4a47   ; en decimal
	ld h,a			;4a48
ultima_recta_p7:
	push hl			;4a49
	push de			;4a4a
	push bc			;4a4b
	pop hl			;4a4c
	ld a,(0c136h)		;4a4d   ; puntos por segundo, o el plano que parpadea
	add a,l			;4a50   ; por cada segundo que sobra
	daa			;4a51   ; en decimal
	ld l,a			;4a52
	jp nc,ultima_recta_p8		;4a53
	ld a,h			;4a56
	add a,001h		;4a57
	daa			;4a59   ; en decimal
	ld h,a			;4a5a
ultima_recta_p8:
	push hl			;4a5b
	ld de,00988h		;4a5c
	call escribe_los_puntos		;4a5f   ; cinco cifras; la ultima, siempre un cero
	call pitido_corto		;4a62   ; al escribir
	ld bc,00028h		;4a65   ; un momento, para verlo subir
ultima_recta_p9:
	djnz ultima_recta_p9		;4a68
	dec c			;4a6a   ; para verlo subir
	jr nz,ultima_recta_p9		;4a6b
	pop bc			;4a6d
	pop de			;4a6e
	pop hl			;4a6f   ; los segundos
	jp ultima_recta_p6		;4a70
ultima_recta_p10:
	ld (0c13ah),bc		;4a73   ; los puntos por el tiempo
	ld a,007h		;4a77
	call pausa		;4a79   ; A, cuantas
	ld hl,09277h		;4a7c   ; BONUS
	ld de,00b50h		;4a7f
	call escribe		;4a82   ; hasta un cero
	ld hl,00070h		;4a85   ; setenta, con cambio de marchas
	ld a,(0c0ffh)		;4a88   ; cambio automatico
	and a			;4a8b   ; con cambio manual
	jr z,ultima_recta_p11		;4a8c
	ld l,060h		;4a8e   ; sesenta, con el automatico
ultima_recta_p11:
	ld a,(0c106h)		;4a90   ; cuantas caidas
	ld b,a			;4a93
	ld a,(0c108h)		;4a94   ; cuantas veces se ha pasado de vueltas
	ld d,a			;4a97
	ld a,(0c10ah)		;4a98   ; cuantas salidas de la pista
	ld e,a			;4a9b
	ld a,l			;4a9c
	sub b			;4a9d   ; menos las caidas,
	jr c,ultima_recta_p12		;4a9e
	daa			;4aa0   ; en decimal
	sub d			;4aa1   ; las veces que ha pasado de vueltas
	jr c,ultima_recta_p12		;4aa2
	daa			;4aa4   ; en decimal
	sub e			;4aa5   ; y las salidas de la pista
	jr c,ultima_recta_p12		;4aa6
	daa			;4aa8   ; en decimal
	ld l,a			;4aa9
	jr ultima_recta_p13		;4aaa
ultima_recta_p12:
	ld l,000h		;4aac   ; sin premio
ultima_recta_p13:
	ld (0c138h),hl		;4aae   ; el premio
	ld de,00b88h		;4ab1
	call escribe_los_puntos		;4ab4   ; cinco cifras; la ultima, siempre un cero
	call pitido_corto		;4ab7   ; al escribir
	ld a,007h		;4aba
	call pausa		;4abc   ; A, cuantas
	ld hl,0927dh		;4abf   ; TOTAL
	ld de,00d50h		;4ac2
	call escribe		;4ac5   ; hasta un cero
	ld hl,(0c13ch)		;4ac8   ; los puntos
	ld de,00d88h		;4acb
	call escribe_los_puntos		;4ace   ; cinco cifras; la ultima, siempre un cero
	call pitido_corto		;4ad1   ; al escribir
	ld a,007h		;4ad4
	call pausa		;4ad6   ; A, cuantas
	ld bc,(0c13ah)		;4ad9   ; los puntos por el tiempo
	ld de,(0c138h)		;4add   ; el premio
	ld hl,(0c13ch)		;4ae1   ; los puntos
	ld a,c			;4ae4
	add a,l			;4ae5
	daa			;4ae6   ; en decimal
	ld l,a			;4ae7
	ld a,b			;4ae8
	adc a,h			;4ae9   ; los puntos del tiempo
	daa			;4aea   ; en decimal
	ld h,a			;4aeb
	ld a,e			;4aec
	add a,l			;4aed
	daa			;4aee   ; en decimal
	ld l,a			;4aef
	ld a,d			;4af0
	adc a,h			;4af1   ; y los del premio
	daa			;4af2   ; en decimal
	ld h,a			;4af3
	ld (0c13ch),hl		;4af4   ; los puntos
	ld de,00d88h		;4af7
	call escribe_los_puntos		;4afa   ; cinco cifras; la ultima, siempre un cero
	call pitido_corto		;4afd   ; al escribir
	ld hl,09283h		;4b00   ; CONGRATULATIONS!
	ld de,01048h		;4b03
	call escribe		;4b06   ; hasta un cero
	ld hl,09294h		;4b09   ; PASSWORD
	ld de,01250h		;4b0c
	call escribe		;4b0f   ; hasta un cero
	ld a,(0c13fh)		;4b12   ; el circuito
	add a,a			;4b15   ; por 4
	add a,a			;4b16
	ld hl,09197h		;4b17   ; cuatro letras por circuito
	add a,l			;4b1a
	ld l,a			;4b1b
	ld a,h			;4b1c
	adc a,000h		;4b1d
	ld h,a			;4b1f
	ld b,004h		;4b20   ; cuatro
	ld de,01298h		;4b22
ultima_recta_p14:
	ld a,(hl)			;4b25
	push bc			;4b26
	push de			;4b27
	push hl			;4b28
	call escribe_una_letra		;4b29   ; A, en DE
	pop hl			;4b2c
	pop de			;4b2d
	pop bc			;4b2e
	ld a,e			;4b2f
	add a,008h		;4b30   ; una detras de otra
	ld e,a			;4b32
	inc hl			;4b33
	djnz ultima_recta_p14		;4b34
	ld hl,092afh		;4b36   ; PUSH SPACE OR TRIGGER
	ld de,01430h		;4b39
	call escribe		;4b3c   ; hasta un cero
	xor a			;4b3f   ; que suelte el boton
	ld (0c103h),a		;4b40   ; ha soltado el boton
ultima_recta_p15:
	call cualquier_boton		;4b43   ; gas o freno
	and a			;4b46
	jp nz,ultima_recta_p16		;4b47
	dec a			;4b4a   ; ya lo ha soltado
	ld (0c103h),a		;4b4b   ; ha soltado el boton
	jp ultima_recta_p15		;4b4e
ultima_recta_p16:
	ld a,(0c103h)		;4b51   ; ha soltado el boton
	and a			;4b54   ; no lo ha soltado
	jp z,ultima_recta_p15		;4b55
	ld a,(0c13fh)		;4b58   ; el circuito
	cp 008h		;4b5b   ; el noveno?
	jr z,ultima_recta_p18		;4b5d
	inc a			;4b5f
	and 007h		;4b60   ; ocho, y vuelta a empezar
ultima_recta_p17:
	ld (0c13fh),a		;4b62   ; el circuito
	jp nz,elige_el_circuito		;4b65
	ld a,(0c13eh)		;4b68   ; la ronda
	inc a			;4b6b   ; una ronda mas: el limite baja
	ld (0c13eh),a		;4b6c   ; la ronda
	jp elige_el_circuito		;4b6f
ultima_recta_p18:
	xor a			;4b72   ; del noveno, al primero
	jr ultima_recta_p17		;4b73
tiempo_agotado:
	call quita_la_interrupcion		;4b75   ; como estaba
	call 00090h		;4b78   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
	ld hl,(0c10bh)		;4b7b   ; el tiempo limite
	ld (0c10dh),hl		;4b7e   ; los segundos
	call pinta_el_reloj		;4b81   ; minutos y segundos
	ld a,(0c12bh)		;4b84   ; lo que suena en cada voz
	or 03fh		;4b87
	ld e,a			;4b89
	ld a,007h		;4b8a   ; que voces suenan, y cual lleva ruido
	call 00093h		;4b8c   ; BIOS WRTPSG - Writes data to PSG-register
	ld hl,092c5h		;4b8f   ; TIME OVER
	ld de,03a00h		;4b92   ; en los sprites
	call escribe		;4b95   ; hasta un cero
	ld b,000h		;4b98   ; cuatro trozos
	ld hl,01b00h		;4b9a
tiempo_agotado_p1:
	ld a,00fh		;4b9d   ; a esa altura
	call 0004dh		;4b9f   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;4ba2
	ld c,b			;4ba3
	srl c		;4ba4   ; entre 2
	ld a,b			;4ba6
	add a,a			;4ba7   ; por 2
	add a,c			;4ba8
	add a,a			;4ba9   ; por 16
	add a,a			;4baa
	add a,a			;4bab
	add a,a			;4bac
	add a,038h		;4bad   ; cada uno, mas a la derecha
	call 0004dh		;4baf   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;4bb2
	ld a,b			;4bb3
	add a,a			;4bb4   ; por 4
	add a,a			;4bb5
	add a,040h		;4bb6   ; su dibujo
	call 0004dh		;4bb8   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;4bbb
	ld a,(09162h)		;4bbc
	call 0004dh		;4bbf   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;4bc2
	inc b			;4bc3
	bit 2,b		;4bc4
	jr z,tiempo_agotado_p1		;4bc6
	ld hl,00000h		;4bc8
	exx			;4bcb
tiempo_agotado_p2:
	ld a,080h		;4bcc   ; en rojo
	ld hl,03210h		;4bce   ; los letreros del marcador
	ld bc,00028h		;4bd1   ; cinco letreros
	call 00056h		;4bd4   ; BIOS FILVRM - Fills VRAM with value
	exx			;4bd7
	inc l			;4bd8
	exx			;4bd9
	jr nz,tiempo_agotado_p2		;4bda
tiempo_agotado_p3:
	ld a,0f0h		;4bdc   ; y en blanco
	ld hl,03210h		;4bde
	ld bc,00028h		;4be1   ; 40 lineas
	call 00056h		;4be4   ; BIOS FILVRM - Fills VRAM with value
	exx			;4be7
	inc l			;4be8
	exx			;4be9
	jr nz,tiempo_agotado_p3		;4bea
	ld hl,01b00h		;4bec
	call 0004ah		;4bef   ; BIOS RDVRM - Reads the content of VRAM
	xor 0deh		;4bf2
	ld c,a			;4bf4
	ld b,004h		;4bf5   ; los cuatro parpadean
tiempo_agotado_p4:
	ld a,c			;4bf7   ; un color por otro
	call 0004dh		;4bf8   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;4bfb
	inc l			;4bfc
	inc l			;4bfd
	inc l			;4bfe
	djnz tiempo_agotado_p4		;4bff
	exx			;4c01
	inc h			;4c02
	bit 3,h		;4c03
	exx			;4c05
	jr z,tiempo_agotado_p2		;4c06
	ld b,00ah		;4c08   ; diez en la clasificacion
	ld hl,(0c13ch)		;4c0a   ; los puntos
	push hl			;4c0d
	ld hl,0c0c0h		;4c0e   ; los diez mejores puntos
tiempo_agotado_p5:
	ld e,(hl)			;4c11   ; los diez mejores puntos
	inc hl			;4c12
	ld d,(hl)			;4c13
	inc hl			;4c14
	ex (sp),hl			;4c15
	ex de,hl			;4c16
	rst 20h			;4c17   ; ha hecho mas?
	ex de,hl			;4c18
	jp c,tiempo_agotado_p6		;4c19
	ex (sp),hl			;4c1c
	djnz tiempo_agotado_p5		;4c1d
	pop hl			;4c1f
	xor a			;4c20
	ld (0c140h),a		;4c21   ; el puesto en que entra
	jp tiempo_agotado_p9		;4c24
tiempo_agotado_p6:
	ld a,00bh		;4c27   ; que puesto
	sub b			;4c29
	ld (0c140h),a		;4c2a   ; el puesto en que entra
	dec b			;4c2d
	jr z,tiempo_agotado_p7		;4c2e
	push bc			;4c30
	ld hl,0c0d1h		;4c31   ; los diez mejores puntos
	ld de,0c0d3h		;4c34   ; los diez mejores puntos
	ld a,b			;4c37
	add a,a			;4c38   ; por 2
	ld c,a			;4c39
	ld b,000h		;4c3a
	lddr		;4c3c   ; baja los puntos de los demas
	pop bc			;4c3e
	ld hl,0c1a9h		;4c3f   ; los diez mejores nombres
	ld de,0c1b3h		;4c42   ; los diez mejores nombres
	ld a,b			;4c45
	add a,a			;4c46   ; por 2
	ld c,a			;4c47
	add a,a			;4c48   ; por 4
	add a,a			;4c49
	add a,c			;4c4a
	ld c,a			;4c4b
	ld b,000h		;4c4c
	lddr		;4c4e   ; y sus nombres
tiempo_agotado_p7:
	ld de,(0c13ch)		;4c50   ; los puntos
	pop hl			;4c54
	dec l			;4c55
	ld (hl),d			;4c56
	dec l			;4c57
	ld (hl),e			;4c58
	ld a,(0c140h)		;4c59   ; el puesto en que entra
	dec a			;4c5c
	add a,a			;4c5d   ; por 2
	ld b,a			;4c5e
	add a,a			;4c5f   ; por 4
	add a,a			;4c60
	add a,b			;4c61
	ld c,a			;4c62
	ld b,000h		;4c63   ; 0 veces
	ld hl,0c150h		;4c65   ; los diez mejores nombres
	add hl,bc			;4c68
	ld b,00ah		;4c69   ; diez letras
tiempo_agotado_p8:
	ld (hl),025h		;4c6b   ; un hueco
	inc hl			;4c6d
	djnz tiempo_agotado_p8		;4c6e
tiempo_agotado_p9:
	call clasificacion		;4c70   ; la clasificacion, y su nombre
	xor a			;4c73
	ld (0c140h),a		;4c74   ; el puesto en que entra
	ld (0c103h),a		;4c77   ; ha soltado el boton
	ld bc,00010h		;4c7a   ; cuatro mil pasos
tiempo_agotado_p10:
	push bc			;4c7d
	call cualquier_boton		;4c7e   ; gas o freno
	and a			;4c81
	jr nz,tiempo_agotado_p12		;4c82
	dec a			;4c84
	ld (0c103h),a		;4c85   ; ha soltado el boton
tiempo_agotado_p11:
	pop bc			;4c88
	djnz tiempo_agotado_p10		;4c89
	dec c			;4c8b
	jr nz,tiempo_agotado_p10		;4c8c
	jp portada_otra_vez		;4c8e
tiempo_agotado_p12:
	ld a,(0c103h)		;4c91   ; ha soltado el boton
	and a			;4c94   ; no lo ha soltado
	jr z,tiempo_agotado_p11		;4c95
	pop bc			;4c97
	jp portada_otra_vez		;4c98
portada:		; con sus letras, y luego la clasificacion
	ld hl,00000h		;4c9b   ; negro
	ld (0f3eah),hl		;4c9e
	call 00062h		;4ca1   ; BIOS CHGCLR - Changes the screen colors
	call 00072h		;4ca4   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels)
	call 000c3h		;4ca7   ; BIOS CLS - Clears the screen
	call 00069h		;4caa   ; BIOS CLRSPR - Initialises all sprites
	call 00041h		;4cad   ; BIOS DISSCR - Inhibits the screen display
	ld hl,0b672h		;4cb0   ; los dibujos
	ld de,0d800h		;4cb3   ; donde se monta la carretera
	call suelta		;4cb6   ; tantas veces este, o tantos tal cual
	ld hl,0d800h		;4cb9   ; donde se monta la carretera
	ld de,00800h		;4cbc
	call manda_por_columnas		;4cbf   ; de ocho en ocho puntos
	ld hl,0b9a8h		;4cc2   ; y los colores
	ld de,0d800h		;4cc5   ; donde se monta la carretera
	call suelta		;4cc8   ; tantas veces este, o tantos tal cual
	ld hl,0d800h		;4ccb   ; donde se monta la carretera
	ld de,02800h		;4cce
	call manda_por_columnas		;4cd1   ; de ocho en ocho puntos
	ld a,090h		;4cd4
	ld hl,02200h		;4cd6   ; el color del caracter 64, linea 0
	ld bc,00100h		;4cd9   ; 256 lineas
	call 00056h		;4cdc   ; BIOS FILVRM - Fills VRAM with value
	ld hl,091bbh		;4cdf   ; ASCII HSP
	ld de,00240h		;4ce2
	call escribe		;4ce5   ; hasta un cero
	ld a,0b0h		;4ce8
	ld hl,02400h		;4cea   ; el color del caracter 128, linea 0
	ld bc,00100h		;4ced   ; 256 lineas
	call 00056h		;4cf0   ; BIOS FILVRM - Fills VRAM with value
	ld hl,091cch		;4cf3   ; PRESENTS
	ld de,00460h		;4cf6
	call escribe		;4cf9   ; hasta un cero
	ld a,020h		;4cfc
	ld hl,03200h		;4cfe
	ld bc,00300h		;4d01   ; 768 lineas
	call 00056h		;4d04   ; BIOS FILVRM - Fills VRAM with value
	ld hl,092d5h		;4d07   ; DESIGN K.YUKINAGA
	ld de,01240h		;4d0a
	call escribe		;4d0d   ; hasta un cero
	ld hl,092e7h		;4d10   ; MUSIC T.SEKINO
	ld de,01348h		;4d13
	call escribe		;4d16   ; hasta un cero
	ld hl,091d5h		;4d19   ; PROGRAM H.NISHIKAWA
	ld de,01438h		;4d1c
	call escribe		;4d1f   ; hasta un cero
	ld a,0f0h		;4d22
	ld hl,03600h		;4d24
	ld bc,00100h		;4d27   ; 256 lineas
	call 00056h		;4d2a   ; BIOS FILVRM - Fills VRAM with value
	ld hl,091e9h		;4d2d   ; (C)1986 ASCII CORP.
	ld de,01638h		;4d30
	call escribe		;4d33   ; hasta un cero
	call 00044h		;4d36   ; BIOS ENASCR - Displays the screen
	xor a			;4d39
	ld (0c140h),a		;4d3a   ; el puesto en que entra
	ld (0c103h),a		;4d3d   ; ha soltado el boton
	ld bc,00028h		;4d40   ; diez mil pasos
portada_p1:
	push bc			;4d43
	call cualquier_boton		;4d44   ; gas o freno
	and a			;4d47
	jr nz,portada_p5		;4d48
	dec a			;4d4a   ; ya ha soltado el boton
	ld (0c103h),a		;4d4b   ; ha soltado el boton
portada_p2:
	call azar		;4d4e   ; mueve el azar mientras espera
	pop bc			;4d51
	djnz portada_p1		;4d52
	dec c			;4d54
	jr nz,portada_p1		;4d55
	call clasificacion		;4d57   ; y, si entra, escribe su nombre
	ld bc,00028h		;4d5a
portada_p3:
	push bc			;4d5d
	call cualquier_boton		;4d5e   ; gas o freno
	and a			;4d61
	jr nz,portada_p6		;4d62
	dec a			;4d64   ; ya ha soltado el boton
	ld (0c103h),a		;4d65   ; ha soltado el boton
portada_p4:
	call azar		;4d68   ; mueve el azar mientras espera
	pop bc			;4d6b
	djnz portada_p3		;4d6c
	dec c			;4d6e
	jr nz,portada_p3		;4d6f
	ld hl,097beh		;4d71   ; la demostracion, en el primer circuito
	ld a,(hl)			;4d74
	ld (0c10ch),a		;4d75   ; el tiempo limite
	inc hl			;4d78
	ld a,(hl)			;4d79
	ld (0c10bh),a		;4d7a   ; el tiempo limite
	inc hl			;4d7d
	ld a,(hl)			;4d7e
	ld (0c0eah),a		;4d7f   ; las vueltas que tiene
	xor a			;4d82
	ld (0c13fh),a		;4d83   ; el circuito
	dec a			;4d86   ; con cambio automatico
	ld (0c0ffh),a		;4d87   ; cambio automatico
	pop hl			;4d8a   ; sin volver
	jp monta_el_circuito		;4d8b
portada_p5:
	ld a,(0c103h)		;4d8e   ; ha soltado el boton
	and a			;4d91   ; no lo ha soltado
	jr z,portada_p2		;4d92
	pop bc			;4d94
	ret			;4d95
portada_p6:
	ld a,(0c103h)		;4d96   ; ha soltado el boton
	and a			;4d99   ; no lo ha soltado
	jr z,portada_p4		;4d9a
	pop bc			;4d9c
	ret			;4d9d
clasificacion:		; y, si entra, escribe su nombre
	call 00072h		;4d9e   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels)
	call 000c3h		;4da1   ; BIOS CLS - Clears the screen
	call 00069h		;4da4   ; BIOS CLRSPR - Initialises all sprites
	call 00156h		;4da7   ; BIOS KILBUF - Clears keyboard buffer
	call 00041h		;4daa   ; BIOS DISSCR - Inhibits the screen display
	ld a,080h		;4dad
	ld hl,02300h		;4daf   ; el color del caracter 96, linea 0
	ld bc,00100h		;4db2   ; 256 lineas
	call 00056h		;4db5   ; BIOS FILVRM - Fills VRAM with value
	ld a,020h		;4db8
	ld hl,02500h		;4dba   ; el color del caracter 160, linea 0
	ld bc,00100h		;4dbd   ; 256 lineas
	call 00056h		;4dc0   ; BIOS FILVRM - Fills VRAM with value
	ld a,0b0h		;4dc3
	ld hl,02800h		;4dc5   ; el color del caracter 256, linea 0
	ld bc,00100h		;4dc8   ; 256 lineas
	call 00056h		;4dcb   ; BIOS FILVRM - Fills VRAM with value
	ld a,0f0h		;4dce
	ld hl,02a00h		;4dd0   ; el color del caracter 320, linea 0
	ld bc,00a00h		;4dd3   ; 2560 lineas
	call 00056h		;4dd6   ; BIOS FILVRM - Fills VRAM with value
	ld hl,0929dh		;4dd9   ; GAME OVER
	ld de,00360h		;4ddc
	call escribe		;4ddf   ; hasta un cero
	ld hl,0926ch		;4de2   ; YOUR SCORE
	ld de,00540h		;4de5
	call escribe		;4de8   ; hasta un cero
	ld hl,(0c13ch)		;4deb   ; los puntos
	ld de,00598h		;4dee
	call escribe_los_puntos		;4df1   ; cinco cifras; la ultima, siempre un cero
	ld hl,092a7h		;4df4   ; RANKING
	ld de,00868h		;4df7
	call escribe		;4dfa   ; hasta un cero
	ld de,0c150h		;4dfd   ; los diez mejores nombres
	ld hl,0c0c0h		;4e00   ; los diez mejores puntos
	ld b,001h		;4e03   ; del primero al decimo
clasificacion_p1:
	ld a,009h		;4e05
	add a,b			;4e07
	push bc			;4e08
	push hl			;4e09
	push de			;4e0a
	cp 013h		;4e0b   ; el decimo lleva dos cifras
	jp z,clasificacion_p11		;4e0d
	ld d,a			;4e10
	ld e,030h		;4e11
	push de			;4e13
	add a,01dh		;4e14
	call escribe_una_letra		;4e16   ; A, en DE
	pop de			;4e19
	ld e,040h		;4e1a
clasificacion_p2:
	ld b,00ah		;4e1c   ; diez letras
	pop hl			;4e1e
clasificacion_p3:
	ld a,(hl)			;4e1f
	inc hl			;4e20
	push bc			;4e21
	push hl			;4e22
	push de			;4e23
	call escribe_una_letra		;4e24   ; A, en DE
	pop de			;4e27
	ld a,e			;4e28
	add a,008h		;4e29   ; una detras de otra
	ld e,a			;4e2b
	pop hl			;4e2c
	pop bc			;4e2d
	djnz clasificacion_p3		;4e2e
	ex (sp),hl			;4e30
	ld c,(hl)			;4e31
	inc hl			;4e32
	ld b,(hl)			;4e33
	inc hl			;4e34
	push hl			;4e35
	ld h,b			;4e36
	ld l,c			;4e37
	ld e,0a0h		;4e38
	call escribe_los_puntos		;4e3a   ; cinco cifras; la ultima, siempre un cero
	pop hl			;4e3d
	pop de			;4e3e
	pop bc			;4e3f
	inc b			;4e40
	ld a,b			;4e41
	cp 00bh		;4e42   ; ya estan los diez
	jp c,clasificacion_p1		;4e44
	call 00044h		;4e47   ; BIOS ENASCR - Displays the screen
	ld a,(0c140h)		;4e4a   ; el puesto en que entra
	and a			;4e4d   ; no entra
	ret z			;4e4e
	dec a			;4e4f   ; ha entrado: en que fila
	ld b,a			;4e50
	add a,a			;4e51   ; por 2
	ld c,a			;4e52
	add a,a			;4e53   ; por 4
	add a,a			;4e54
	add a,c			;4e55
	ld e,a			;4e56
	ld d,000h		;4e57
	ld hl,0c150h		;4e59   ; los diez mejores nombres
	add hl,de			;4e5c
	ld a,b			;4e5d
	add a,00ah		;4e5e
	ld d,a			;4e60
	ld e,040h		;4e61
clasificacion_p4:
	push hl			;4e63
	push de			;4e64
	xor a			;4e65   ; el cursor
	call escribe_una_letra		;4e66   ; A, en DE
	pop de			;4e69
	pop hl			;4e6a
clasificacion_p5:
	call 0009fh		;4e6b   ; BIOS CHGET - One character input (waiting)
	cp 00dh		;4e6e   ; RETURN
	jp z,clasificacion_p10		;4e70
	cp 008h		;4e73   ; atras
	jp z,clasificacion_p9		;4e75
	cp 020h		;4e78   ; un espacio
	jp z,clasificacion_p7		;4e7a
	cp 02eh		;4e7d   ; un punto
	jp z,clasificacion_p8		;4e7f
	cp 041h		;4e82   ; solo letras
	jr c,clasificacion_p5		;4e84
	cp 07bh		;4e86   ; mayusculas o minusculas
	jr nc,clasificacion_p5		;4e88
	and 01fh		;4e8a   ; la misma
	jr z,clasificacion_p5		;4e8c
	cp 01bh		;4e8e
	jr nc,clasificacion_p5		;4e90
clasificacion_p6:
	ld b,a			;4e92
	ld a,e			;4e93
	cp 090h		;4e94   ; ya estan las diez
	jr z,clasificacion_p5		;4e96
	ld (hl),b			;4e98
	inc hl			;4e99
	push hl			;4e9a
	push de			;4e9b
	ld a,b			;4e9c
	call escribe_una_letra		;4e9d   ; A, en DE
	call pitido_corto		;4ea0   ; al escribir
	pop de			;4ea3
	ld a,e			;4ea4
	add a,008h		;4ea5
	ld e,a			;4ea7
	pop hl			;4ea8
	jp clasificacion_p4		;4ea9
clasificacion_p7:
	ld a,025h		;4eac   ; un hueco
	jr clasificacion_p6		;4eae
clasificacion_p8:
	ld a,01dh		;4eb0   ; un punto
	jr clasificacion_p6		;4eb2
clasificacion_p9:
	ld a,e			;4eb4
	cp 040h		;4eb5   ; ya esta en la primera
	jp z,clasificacion_p5		;4eb7
	push hl			;4eba
	push de			;4ebb
	ld a,025h		;4ebc
	call escribe_una_letra		;4ebe   ; A, en DE
	pop de			;4ec1
	pop hl			;4ec2
	dec hl			;4ec3
	ld (hl),025h		;4ec4
	ld a,e			;4ec6
	sub 008h		;4ec7   ; una atras
	ld e,a			;4ec9
	jp clasificacion_p4		;4eca
clasificacion_p10:
	ld a,025h		;4ecd
	jp escribe_una_letra		;4ecf   ; A, en DE
clasificacion_p11:
	ld de,01328h		;4ed2
	ld a,027h		;4ed5   ; un 1
	call escribe_una_letra		;4ed7   ; A, en DE
	ld de,01330h		;4eda
	ld a,026h		;4edd   ; y un 0
	call escribe_una_letra		;4edf   ; A, en DE
	ld de,01340h		;4ee2
	jp clasificacion_p2		;4ee5
elige_el_cambio:		; tres opciones
	call 00041h		;4ee8   ; BIOS DISSCR - Inhibits the screen display
	call 00072h		;4eeb   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels)
	call 000c3h		;4eee   ; BIOS CLS - Clears the screen
	ld a,020h		;4ef1
	ld hl,02800h		;4ef3   ; el color del caracter 256, linea 0
	ld bc,00100h		;4ef6   ; 256 lineas
	call 00056h		;4ef9   ; BIOS FILVRM - Fills VRAM with value
	ld hl,09213h		;4efc   ; SELECT TRANSMISSION
	ld de,00830h		;4eff
	call escribe		;4f02   ; hasta un cero
	ld a,0f0h		;4f05
	ld hl,02a00h		;4f07   ; el color del caracter 320, linea 0
	ld bc,00100h		;4f0a   ; 256 lineas
	call 00056h		;4f0d   ; BIOS FILVRM - Fills VRAM with value
	ld hl,09227h		;4f10   ; 6 SPEED MANUAL
	ld de,00a38h		;4f13
	call escribe		;4f16   ; hasta un cero
	ld a,001h		;4f19   ; A
	ld de,00ab0h		;4f1b
	call escribe_una_letra		;4f1e   ; A, en DE
	ld a,080h		;4f21
	ld hl,02c00h		;4f23   ; el color del caracter 384, linea 0
	ld bc,00300h		;4f26   ; 768 lineas
	call 00056h		;4f29   ; BIOS FILVRM - Fills VRAM with value
	ld hl,09227h		;4f2c   ; 6 SPEED MANUAL
	ld de,00c38h		;4f2f
	call escribe		;4f32   ; hasta un cero
	ld a,002h		;4f35   ; B
	ld de,00cb0h		;4f37
	call escribe_una_letra		;4f3a   ; A, en DE
	ld hl,09236h		;4f3d   ; 3 SPEED AUTOMATIC
	ld de,00e38h		;4f40
	call escribe		;4f43   ; hasta un cero
	xor a			;4f46
	ld (0c103h),a		;4f47   ; ha soltado el boton
	ld (0c102h),a		;4f4a   ; ha soltado la palanca
	ex af,af'			;4f4d   ; lo guarda en los de repuesto
	call 00044h		;4f4e   ; BIOS ENASCR - Displays the screen
elige_el_cambio_p1:
	call cualquier_boton		;4f51   ; gas o freno
	and a			;4f54
	jp nz,elige_el_cambio_p6		;4f55
	dec a			;4f58
	ld (0c103h),a		;4f59   ; ha soltado el boton
elige_el_cambio_p2:
	call palanca		;4f5c   ; cursores o cualquier mando
	cp 001h		;4f5f   ; arriba
	jr z,elige_el_cambio_p5		;4f61
	cp 005h		;4f63   ; abajo
	jr z,elige_el_cambio_p3		;4f65
	ld a,0ffh		;4f67   ; ya ha soltado la palanca
	ld (0c102h),a		;4f69   ; ha soltado la palanca
	jr elige_el_cambio_p1		;4f6c
elige_el_cambio_p3:
	ld a,(0c102h)		;4f6e   ; ha soltado la palanca
	and a			;4f71   ; no la ha soltado
	jr z,elige_el_cambio_p1		;4f72
	xor a			;4f74
	ld (0c102h),a		;4f75   ; ha soltado la palanca
	ex af,af'			;4f78   ; y lo recupera
	push af			;4f79
	ld b,080h		;4f7a   ; la de antes, en rojo
	call pinta_una_opcion		;4f7c   ; A, cual; B, de que color
	pop af			;4f7f
	inc a			;4f80
	cp 003h		;4f81   ; de la ultima a la primera
	jr nz,elige_el_cambio_p4		;4f83
	xor a			;4f85
elige_el_cambio_p4:
	push af			;4f86
	ld b,0f0h		;4f87   ; la nueva, en blanco
	call pinta_una_opcion		;4f89   ; A, cual; B, de que color
	pop af			;4f8c
	ex af,af'			;4f8d   ; y lo recupera
	jr elige_el_cambio_p1		;4f8e
elige_el_cambio_p5:
	ld a,(0c102h)		;4f90   ; ha soltado la palanca
	and a			;4f93   ; no la ha soltado
	jr z,elige_el_cambio_p1		;4f94
	xor a			;4f96
	ld (0c102h),a		;4f97   ; ha soltado la palanca
	ex af,af'			;4f9a   ; y lo recupera
	push af			;4f9b
	ld b,080h		;4f9c   ; la de antes, en rojo
	call pinta_una_opcion		;4f9e   ; A, cual; B, de que color
	pop af			;4fa1
	dec a			;4fa2
	jp p,elige_el_cambio_p4		;4fa3
	ld a,002h		;4fa6   ; de la primera a la ultima
	jr elige_el_cambio_p4		;4fa8
elige_el_cambio_p6:
	ld a,(0c103h)		;4faa   ; ha soltado el boton
	and a			;4fad   ; no lo ha soltado
	jp z,elige_el_cambio_p2		;4fae
	ex af,af'			;4fb1   ; y lo recupera
	rrca			;4fb2
	ld b,a			;4fb3
	sbc a,a			;4fb4
	ld (0c100h),a		;4fb5   ; manual B
	rrc b		;4fb8
	sbc a,a			;4fba
	ld (0c0ffh),a		;4fbb   ; automatico
	ret			;4fbe
pinta_una_opcion:		; A, cual; B, de que color
	add a,a			;4fbf   ; por 2
	ld h,a			;4fc0
	ld l,000h		;4fc1
	ld de,02a00h		;4fc3   ; la primera
	add hl,de			;4fc6
	ld a,b			;4fc7
	ld bc,00100h		;4fc8   ; 256 lineas
	jp 00056h		;4fcb   ; BIOS FILVRM - Fills VRAM with value
elige_el_circuito_y_la_clave:		; ocho planos, y el teclado
	call 00072h		;4fce   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels)
	call 000c3h		;4fd1   ; BIOS CLS - Clears the screen
	call 00069h		;4fd4   ; BIOS CLRSPR - Initialises all sprites
	call 00156h		;4fd7   ; BIOS KILBUF - Clears keyboard buffer
	call 00041h		;4fda   ; BIOS DISSCR - Inhibits the screen display
	ld hl,0bcbfh		;4fdd   ; los planos
	ld de,0d800h		;4fe0   ; donde se monta la carretera
	call suelta		;4fe3   ; tantas veces este, o tantos tal cual
	ld hl,0d800h		;4fe6   ; donde se monta la carretera
	ld de,00800h		;4fe9
	call manda_por_columnas		;4fec   ; de ocho en ocho puntos
	ld de,00028h		;4fef   ; cuatro arriba
elige_el_circuito_y_la_clave_p1:
	push de			;4ff2
	ld a,d			;4ff3
	add a,027h		;4ff4
	ld d,007h		;4ff6
	call escribe_una_letra		;4ff8   ; A, en DE
	pop de			;4ffb
	ld a,e			;4ffc
	add a,038h		;4ffd   ; cada 56 puntos
	ld e,a			;4fff
	inc d			;5000
	bit 2,d		;5001
	jr z,elige_el_circuito_y_la_clave_p1		;5003
	ld de,00028h		;5005   ; y cuatro abajo
elige_el_circuito_y_la_clave_p2:
	push de			;5008
	ld a,d			;5009
	add a,02bh		;500a
	ld d,010h		;500c
	call escribe_una_letra		;500e   ; A, en DE
	pop de			;5011
	ld a,e			;5012
	add a,038h		;5013   ; cada 56 puntos
	ld e,a			;5015
	inc d			;5016
	bit 2,d		;5017
	jr z,elige_el_circuito_y_la_clave_p2		;5019
	ld a,020h		;501b
	ld hl,02400h		;501d   ; el color del caracter 128, linea 0
	ld bc,00100h		;5020   ; 256 lineas
	call 00056h		;5023   ; BIOS FILVRM - Fills VRAM with value
	ld a,0b0h		;5026
	ld hl,02700h		;5028   ; el color del caracter 224, linea 0
	ld bc,00a00h		;502b   ; 2560 lineas
	call 00056h		;502e   ; BIOS FILVRM - Fills VRAM with value
	ld a,0f0h		;5031
	ld hl,02800h		;5033   ; el color del caracter 256, linea 0
	ld bc,00800h		;5036   ; 2048 lineas
	call 00056h		;5039   ; BIOS FILVRM - Fills VRAM with value
	ld a,020h		;503c
	ld hl,03300h		;503e
	ld bc,00100h		;5041   ; 256 lineas
	call 00056h		;5044   ; BIOS FILVRM - Fills VRAM with value
	ld a,0b0h		;5047
	ld hl,03500h		;5049
	ld bc,00100h		;504c   ; 256 lineas
	call 00056h		;504f   ; BIOS FILVRM - Fills VRAM with value
	ld hl,09248h		;5052   ; COURSE NO., LAP
	ld de,00438h		;5055
	call escribe		;5058   ; hasta un cero
	ld hl,092afh		;505b   ; PUSH SPACE OR TRIGGER
	ld de,01530h		;505e
	call escribe		;5061   ; hasta un cero
	call 00044h		;5064   ; BIOS ENASCR - Displays the screen
elige_el_circuito_y_la_clave_p3:
	ld a,(0c13fh)		;5067   ; el circuito
	add a,027h		;506a   ; su numero
	ld de,00488h		;506c
	call escribe_una_letra		;506f   ; A, en DE
	ld hl,09185h		;5072   ; los nueve circuitos
	ld a,(0c13fh)		;5075   ; el circuito
	add a,a			;5078   ; por 2
	ld c,a			;5079
	ld b,000h		;507a
	add hl,bc			;507c
	ld e,(hl)			;507d
	inc hl			;507e
	ld d,(hl)			;507f
	ex de,hl			;5080
	ld e,(hl)			;5081
	inc hl			;5082
	ld d,(hl)			;5083
	inc hl			;5084
	ex de,hl			;5085
	ld a,(0c13eh)		;5086   ; la ronda
	and a			;5089
	jr z,elige_el_circuito_y_la_clave_p7		;508a
	ld b,a			;508c
elige_el_circuito_y_la_clave_p4:
	ld a,l			;508d
	sub 005h		;508e   ; cinco segundos menos por ronda
	daa			;5090   ; en decimal
	jr nc,elige_el_circuito_y_la_clave_p6		;5091
	dec h			;5093
	jr nz,elige_el_circuito_y_la_clave_p5		;5094
	ld hl,00100h		;5096   ; nunca menos de un minuto
	jr elige_el_circuito_y_la_clave_p7		;5099
elige_el_circuito_y_la_clave_p5:
	ld a,l			;509b
	add a,055h		;509c   ; de sesenta en sesenta
	daa			;509e   ; en decimal
elige_el_circuito_y_la_clave_p6:
	ld l,a			;509f
	djnz elige_el_circuito_y_la_clave_p4		;50a0
elige_el_circuito_y_la_clave_p7:
	ld (0c10bh),hl		;50a2   ; el tiempo limite
	ld a,(de)			;50a5
	ld (0c0eah),a		;50a6   ; las vueltas que tiene
	add a,026h		;50a9   ; las vueltas
	ld de,004c0h		;50ab
	call escribe_una_letra		;50ae   ; A, en DE
elige_el_circuito_y_la_clave_p8:
	ld hl,09259h		;50b1   ; QUALIFY
	ld de,01350h		;50b4
	call escribe		;50b7   ; hasta un cero
	ld hl,(0c10bh)		;50ba   ; el tiempo limite
	ld de,01390h		;50bd
	call escribe_un_tiempo		;50c0   ; minutos y segundos
	ld a,(0c13fh)		;50c3   ; el circuito
	cp 008h		;50c6   ; el noveno no tiene plano
	jr z,elige_el_circuito_y_la_clave_p9		;50c8
	and 003h		;50ca   ; en que columna
	ld b,a			;50cc
	add a,a			;50cd   ; por 8
	add a,a			;50ce
	add a,a			;50cf
	sub b			;50d0
	add a,a			;50d1   ; por 8
	add a,a			;50d2
	add a,a			;50d3
	add a,010h		;50d4   ; donde empieza su marco
	ld l,a			;50d6
	ld a,(0c13fh)		;50d7   ; el circuito
	and 004h		;50da   ; en que fila
	add a,028h		;50dc
	ld h,a			;50de
	ld (0c136h),hl		;50df   ; puntos por segundo, o el plano que parpadea
	ld hl,090d0h		;50e2
	ld (0c134h),hl		;50e5   ; de uso vario
elige_el_circuito_y_la_clave_p9:
	xor a			;50e8
	ld (0c103h),a		;50e9   ; ha soltado el boton
elige_el_circuito_y_la_clave_p10:
	call parpadea_el_plano		;50ec   ; parpadea su plano
	call cualquier_boton		;50ef   ; gas o freno
	and a			;50f2
	jp nz,elige_el_circuito_y_la_clave_p17		;50f3
	dec a			;50f6   ; ya ha soltado el boton
	ld (0c103h),a		;50f7   ; ha soltado el boton
	call azar		;50fa   ; por once, mas 171, y el registro R
elige_el_circuito_y_la_clave_p11:
	ld a,007h		;50fd   ; la fila 7 del teclado
	call 00141h		;50ff   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 2,a		;5102   ; ESC: a escribir la clave
	jr nz,elige_el_circuito_y_la_clave_p10		;5104
	ld a,0f0h		;5106
	ld hl,02800h		;5108   ; el color del caracter 256, linea 0
	ld bc,00800h		;510b   ; 2048 lineas
	call 00056h		;510e   ; BIOS FILVRM - Fills VRAM with value
	xor a			;5111
	ld hl,01300h		;5112
	ld bc,00100h		;5115   ; 256 lineas
	call 00056h		;5118   ; BIOS FILVRM - Fills VRAM with value
	ld hl,09294h		;511b   ; PASSWORD
	ld de,01360h		;511e
	call escribe		;5121   ; hasta un cero
	ld a,021h		;5124
	ld de,013a0h		;5126
	call escribe_una_letra		;5129   ; A, en DE
	ld b,004h		;512c   ; cuatro letras
	ld hl,0c000h		;512e   ; el mapa, 72 por 78
elige_el_circuito_y_la_clave_p12:
	call 0009fh		;5131   ; BIOS CHGET - One character input (waiting)
	cp 041h		;5134   ; solo letras
	jp c,elige_el_circuito_y_la_clave_p8		;5136
	cp 07bh		;5139   ; mayusculas o minusculas
	jp nc,elige_el_circuito_y_la_clave_p8		;513b
	and 01fh		;513e   ; la misma
	jp z,elige_el_circuito_y_la_clave_p8		;5140
	cp 01bh		;5143
	jp nc,elige_el_circuito_y_la_clave_p8		;5145
	ld (hl),a			;5148
	inc l			;5149
	call pitido_corto		;514a   ; al escribir
	djnz elige_el_circuito_y_la_clave_p12		;514d
	ld hl,09197h		;514f   ; claves
	ld a,009h		;5152   ; nueve claves
elige_el_circuito_y_la_clave_p13:
	ex af,af'			;5154   ; lo guarda en los de repuesto
	ld bc,00400h		;5155   ; cuatro letras
	ld de,0c000h		;5158   ; el mapa, 72 por 78
elige_el_circuito_y_la_clave_p14:
	ld a,(de)			;515b
	cp (hl)			;515c   ; igual?
	jr z,elige_el_circuito_y_la_clave_p15		;515d
	ld c,0ffh		;515f   ; no es esta
elige_el_circuito_y_la_clave_p15:
	inc hl			;5161
	inc de			;5162
	djnz elige_el_circuito_y_la_clave_p14		;5163
	ld a,c			;5165
	and a			;5166
	jr z,elige_el_circuito_y_la_clave_p16		;5167
	ex af,af'			;5169   ; y lo recupera
	dec a			;516a   ; la siguiente
	jr nz,elige_el_circuito_y_la_clave_p13		;516b
	jp elige_el_circuito_y_la_clave_p8		;516d
elige_el_circuito_y_la_clave_p16:
	ex af,af'			;5170   ; y lo recupera
	ld b,a			;5171
	ld a,00ah		;5172   ; que circuito abre
	sub b			;5174
	ld (0c13fh),a		;5175   ; el circuito
	cp 009h		;5178   ; HNKY: el noveno
	jr z,elige_el_circuito_y_la_clave_p18		;517a
	cp 008h		;517c   ; NOON: el primero, con una ronda mas
	jp nz,elige_el_circuito_y_la_clave_p3		;517e
	xor a			;5181
	ld (0c13fh),a		;5182   ; el circuito
	ld hl,0c13eh		;5185   ; la ronda
	inc (hl)			;5188   ; la ronda
	jp elige_el_circuito_y_la_clave_p3		;5189
elige_el_circuito_y_la_clave_p17:
	ld a,(0c103h)		;518c   ; ha soltado el boton
	and a			;518f   ; no lo ha soltado
	jp z,elige_el_circuito_y_la_clave_p11		;5190
	ret			;5193
elige_el_circuito_y_la_clave_p18:
	dec a			;5194   ; el noveno
	ld (0c13fh),a		;5195   ; el circuito
	jp elige_el_circuito_y_la_clave_p3		;5198
parpadea_el_plano:		; el del circuito elegido
	ld a,(0c13fh)		;519b   ; el circuito
	cp 008h		;519e   ; el noveno no tiene
	ret z			;51a0
	ld b,004h		;51a1   ; cuatro filas
	ld hl,(0c136h)		;51a3   ; puntos por segundo, o el plano que parpadea
parpadea_el_plano_p1:
	push bc			;51a6
	ld a,(0c135h)		;51a7   ; de uso vario
	ld bc,00038h		;51aa   ; siete caracteres
	call 00056h		;51ad   ; BIOS FILVRM - Fills VRAM with value
	pop bc			;51b0
	inc h			;51b1
	djnz parpadea_el_plano_p1		;51b2
	ld hl,0c134h		;51b4   ; de uso vario
	inc (hl)			;51b7   ; de uso vario
	ret nz			;51b8
	ld (hl),0d0h		;51b9   ; cada 48 pasos
	inc hl			;51bb
	ld a,(hl)			;51bc
	xor 060h		;51bd   ; un color por otro
	ld (hl),a			;51bf
	ret			;51c0
monta_la_salida:		; el marcador y el semaforo
	ld hl,00000h		;51c1
	ld (0f3eah),hl		;51c4
	call 00062h		;51c7   ; BIOS CHGCLR - Changes the screen colors
	call 000c3h		;51ca   ; BIOS CLS - Clears the screen
	call 00041h		;51cd   ; BIOS DISSCR - Inhibits the screen display
	ld a,(0c12fh)		;51d0   ; el color del cielo
	ld hl,02000h		;51d3   ; el color del caracter 0, linea 0
	ld bc,00800h		;51d6   ; 2048 lineas
	call 00056h		;51d9   ; BIOS FILVRM - Fills VRAM with value
	ld a,(0c12eh)		;51dc   ; el color de la pista contra la hierba
	ld hl,02800h		;51df   ; el color del caracter 256, linea 0
	ld bc,00800h		;51e2   ; 2048 lineas
	call 00056h		;51e5   ; BIOS FILVRM - Fills VRAM with value
	ld hl,0af6fh		;51e8   ; el manillar y el marcador
	ld de,0d800h		;51eb   ; donde se monta la carretera
	call suelta		;51ee   ; tantas veces este, o tantos tal cual
	ld hl,0d800h		;51f1   ; donde se monta la carretera
	ld de,01000h		;51f4
	call manda_por_columnas		;51f7   ; de ocho en ocho puntos
	ld hl,0b52ah		;51fa   ; y sus colores
	ld de,0d800h		;51fd   ; donde se monta la carretera
	call suelta		;5200   ; tantas veces este, o tantos tal cual
	ld hl,0d800h		;5203   ; donde se monta la carretera
	ld de,03000h		;5206
	call manda_por_columnas		;5209   ; de ocho en ocho puntos
	ld hl,0e800h		;520c   ; las curvas del circuito, una por trozo
	call curva_a_lo_lejos		;520f   ; el desvio de cada linea, suma de sumas
	ld a,(0c0ebh)		;5212   ; donde va la moto, de lado a lado
	ld c,a			;5215
	call reparte_el_ancho		;5216   ; C puntos entre 64 lineas
	call calcula_los_bordes_p3		;5219
	call dibuja_la_recta		;521c   ; 256 caracteres, punto a punto
	ld hl,0d800h		;521f   ; donde se monta la carretera
	ld de,00800h		;5222
	ld bc,00800h		;5225   ; 256 caracteres
	call 0005ch		;5228   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,cartel_en_recto		;522b   ; los carteles, en recto
	call mueve_los_carteles		;522e   ; y mira si se ha chocado con uno
	ld hl,horizonte_en_recto		;5231
	call mueve_el_horizonte		;5234   ; segun las curvas
	ld a,(0c0eah)		;5237   ; las vueltas que tiene
	ld de,01610h		;523a
	call pinta_una_cifra		;523d   ; A, en DE
	call velocimetro		;5240   ; en kilometros por hora
	call pinta_el_reloj		;5243   ; minutos y segundos
	ld a,(0c0ffh)		;5246   ; cambio automatico
	and a			;5249   ; con cambio manual
	jp z,monta_la_salida_p1		;524a
	ld a,001h		;524d   ; una A: automatico
	ld de,016e8h		;524f
	call escribe_una_letra		;5252   ; A, en DE
monta_la_salida_p1:
	call pinta_la_marcha		;5255   ; una cifra
	ld a,020h		;5258   ; los dos puntos del reloj
	ld de,01220h		;525a
	call escribe_una_letra		;525d   ; A, en DE
	ld a,080h		;5260
	ld hl,03210h		;5262
	ld bc,00028h		;5265   ; 40 lineas
	call 00056h		;5268   ; BIOS FILVRM - Fills VRAM with value
	ld a,080h		;526b
	ld hl,032c8h		;526d
	ld bc,00018h		;5270   ; 24 lineas
	call 00056h		;5273   ; BIOS FILVRM - Fills VRAM with value
	ld a,080h		;5276
	ld hl,03608h		;5278
	ld bc,00010h		;527b   ; 16 lineas
	call 00056h		;527e   ; BIOS FILVRM - Fills VRAM with value
	ld a,080h		;5281
	ld hl,036e8h		;5283
	ld bc,00008h		;5286   ; 8 lineas
	call 00056h		;5289   ; BIOS FILVRM - Fills VRAM with value
	ld hl,0a2cfh		;528c   ; el semaforo
	ld de,03980h		;528f
	ld bc,00020h		;5292   ; 32 bytes
	call 0005ch		;5295   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,01b30h		;5298
	ld a,05dh		;529b   ; los dos sprites, a los lados
	call 0004dh		;529d   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;52a0
	ld a,00eh		;52a1
	call 0004dh		;52a3   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;52a6
	ld a,030h		;52a7
	call 0004dh		;52a9   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;52ac
	ld a,(09164h)		;52ad
	call 0004dh		;52b0   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;52b3
	ld a,05dh		;52b4
	call 0004dh		;52b6   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;52b9
	ld a,0d4h		;52ba
	call 0004dh		;52bc   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;52bf
	ld a,030h		;52c0
	call 0004dh		;52c2   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;52c5
	ld a,(09164h)		;52c6
	call 0004dh		;52c9   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,02c18h		;52cc   ; el color del caracter 387, linea 0
	ld a,066h		;52cf   ; la luz roja
	ld bc,00008h		;52d1   ; 8 lineas
	call 00056h		;52d4   ; BIOS FILVRM - Fills VRAM with value
	inc h			;52d7
	ld a,011h		;52d8
	ld bc,00008h		;52da   ; 8 lineas
	call 00056h		;52dd   ; BIOS FILVRM - Fills VRAM with value
	inc h			;52e0
	ld a,011h		;52e1
	ld bc,00008h		;52e3   ; 8 lineas
	call 00056h		;52e6   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02ce0h		;52e9   ; el color del caracter 412, linea 0
	ld a,066h		;52ec
	ld bc,00008h		;52ee   ; 8 lineas
	call 00056h		;52f1   ; BIOS FILVRM - Fills VRAM with value
	inc h			;52f4
	ld a,011h		;52f5
	ld bc,00008h		;52f7   ; 8 lineas
	call 00056h		;52fa   ; BIOS FILVRM - Fills VRAM with value
	inc h			;52fd
	ld a,011h		;52fe
	ld bc,00008h		;5300   ; 8 lineas
	call 00056h		;5303   ; BIOS FILVRM - Fills VRAM with value
	ld hl,09206h		;5306   ; START
	ld de,03900h		;5309
	call escribe		;530c   ; hasta un cero
	ld hl,01b00h		;530f
	ld a,00fh		;5312
	call 0004dh		;5314   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;5317
	ld a,058h		;5318
	call 0004dh		;531a   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;531d
	ld a,020h		;531e   ; su dibujo
	call 0004dh		;5320   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;5323
	ld a,(09162h)		;5324
	call 0004dh		;5327   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;532a
	ld a,00fh		;532b
	call 0004dh		;532d   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;5330
	ld a,078h		;5331
	call 0004dh		;5333   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;5336
	ld a,024h		;5337   ; su dibujo
	call 0004dh		;5339   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;533c
	ld a,(09162h)		;533d
	call 0004dh		;5340   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;5343
	ld a,00fh		;5344
	call 0004dh		;5346   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;5349
	ld a,098h		;534a
	call 0004dh		;534c   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;534f
	ld a,028h		;5350
	call 0004dh		;5352   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;5355
	ld a,(09162h)		;5356
	call 0004dh		;5359   ; BIOS WRTVRM - Writes data in VRAM
	call cuentavueltas		;535c   ; una aguja en dos sprites
	call 00044h		;535f   ; BIOS ENASCR - Displays the screen
	ld hl,00000h		;5362   ; un rato
monta_la_salida_p2:
	dec hl			;5365
	ld a,h			;5366
	or l			;5367
	jr nz,monta_la_salida_p2		;5368
	call si_tocan_en_la_demostracion		;536a   ; se empieza una partida
	ld a,(0c0e9h)		;536d   ; es la demostracion
	and a			;5370   ; juega una persona
	jp nz,monta_la_salida_p3		;5371
	ld a,002h		;5374   ; tono de la voz B, parte fina
	ld e,0feh		;5376   ; un pitido
	call 00093h		;5378   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;537b
	ld e,000h		;537c
	call 00093h		;537e   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,009h		;5381   ; volumen de la voz B
	ld e,010h		;5383   ; que se apague solo
	call 00093h		;5385   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00bh		;5388
	ld e,000h		;538a
	call 00093h		;538c   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;538f
	ld e,01eh		;5390
	call 00093h		;5392   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;5395
	ld e,008h		;5396
	call 00093h		;5398   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0c12bh)		;539b   ; lo que suena en cada voz
	and 0fdh		;539e   ; con la voz B
	ld (0c12bh),a		;53a0   ; lo que suena en cada voz
	ld e,a			;53a3
	ld a,007h		;53a4   ; que voces suenan, y cual lleva ruido
	call 00093h		;53a6   ; BIOS WRTPSG - Writes data to PSG-register
monta_la_salida_p3:
	call pausa_corta		;53a9
	call si_tocan_en_la_demostracion		;53ac   ; se empieza una partida
	ld hl,02c18h		;53af   ; el color del caracter 387, linea 0
	ld a,011h		;53b2
	ld bc,00008h		;53b4   ; 8 lineas
	call 00056h		;53b7   ; BIOS FILVRM - Fills VRAM with value
	inc h			;53ba
	ld a,066h		;53bb   ; la segunda luz
	ld bc,00008h		;53bd   ; 8 lineas
	call 00056h		;53c0   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02ce0h		;53c3   ; el color del caracter 412, linea 0
	ld a,011h		;53c6
	ld bc,00008h		;53c8   ; 8 lineas
	call 00056h		;53cb   ; BIOS FILVRM - Fills VRAM with value
	inc h			;53ce
	ld a,066h		;53cf
	ld bc,00008h		;53d1   ; 8 lineas
	call 00056h		;53d4   ; BIOS FILVRM - Fills VRAM with value
	call pausa_corta		;53d7
	call si_tocan_en_la_demostracion		;53da   ; se empieza una partida
	ld hl,02d18h		;53dd   ; el color del caracter 419, linea 0
	ld a,011h		;53e0
	ld bc,00008h		;53e2   ; 8 lineas
	call 00056h		;53e5   ; BIOS FILVRM - Fills VRAM with value
	inc h			;53e8
	ld a,033h		;53e9   ; y la verde
	ld bc,00008h		;53eb   ; 8 lineas
	call 00056h		;53ee   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02de0h		;53f1   ; el color del caracter 444, linea 0
	ld a,011h		;53f4
	ld bc,00008h		;53f6   ; 8 lineas
	call 00056h		;53f9   ; BIOS FILVRM - Fills VRAM with value
	inc h			;53fc
	ld a,033h		;53fd
	ld bc,00008h		;53ff   ; 8 lineas
	call 00056h		;5402   ; BIOS FILVRM - Fills VRAM with value
	ld a,(0c0e9h)		;5405   ; es la demostracion
	and a			;5408   ; juega una persona
	jp nz,suelta_la_salida		;5409
	ld a,002h		;540c   ; tono de la voz B, parte fina
	ld e,07fh		;540e   ; el pitido, mas agudo
	call 00093h		;5410   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;5413
	ld e,000h		;5414
	call 00093h		;5416   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,009h		;5419   ; volumen de la voz B
	ld e,010h		;541b   ; que se apague solo
	call 00093h		;541d   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00bh		;5420
	ld e,000h		;5422
	call 00093h		;5424   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;5427
	ld e,032h		;5428
	call 00093h		;542a   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;542d
	ld e,000h		;542e
	call 00093h		;5430   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0c12bh)		;5433   ; lo que suena en cada voz
	ld e,a			;5436
	ld a,007h		;5437   ; que voces suenan, y cual lleva ruido
	call 00093h		;5439   ; BIOS WRTPSG - Writes data to PSG-register
suelta_la_salida:
	ld hl,01b00h		;543c
	ld a,0d1h		;543f   ; quita START
	call 0004dh		;5441   ; BIOS WRTVRM - Writes data in VRAM
	ld l,004h		;5444
	ld a,0d1h		;5446   ; fuera de la pantalla
	call 0004dh		;5448   ; BIOS WRTVRM - Writes data in VRAM
	ld l,008h		;544b
	ld a,0d1h		;544d   ; fuera de la pantalla
	call 0004dh		;544f   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0c0e9h)		;5452   ; es la demostracion
	and a			;5455   ; juega una persona
	jp nz,suelta_la_salida_p3		;5456
	ld a,003h		;5459   ; cada tres interrupciones
	ld (0c141h),a		;545b   ; cada cuanto toca la musica
	ld a,050h		;545e
	ld (0c142h),a		;5460   ; lo que falta para la nota
	ld hl,0936eh		;5463   ; la musica de la carrera
	ld (0c143h),hl		;5466   ; la musica de la carrera
	ld a,001h		;5469
	ld (0c145h),a		;546b   ; lo que le queda a la nota
	call pon_la_interrupcion_de_la_carrera		;546e   ; reloj y musica
suelta_la_salida_p1:
	call mueve_el_motor		;5471   ; el motor ya se puede acelerar
	jp c,tiempo_agotado		;5474
	call gas		;5477   ; hasta que arranque
	and a			;547a
	jp nz,suelta_la_salida_p2		;547b
	call hacia_donde		;547e   ; 1, derecha; FFh, izquierda; y mira las teclas
	and a			;5481
	jp z,suelta_la_salida_p1		;5482
suelta_la_salida_p2:
	ld hl,02c18h		;5485   ; el color del caracter 387, linea 0
	ld a,(0c12eh)		;5488   ; el color de la pista contra la hierba
	ld bc,00008h		;548b   ; 8 lineas
	call 00056h		;548e   ; BIOS FILVRM - Fills VRAM with value
	inc h			;5491
	ld a,(0c12eh)		;5492   ; el color de la pista contra la hierba
	ld bc,00008h		;5495   ; 8 lineas
	call 00056h		;5498   ; BIOS FILVRM - Fills VRAM with value
	inc h			;549b
	ld a,(0c12eh)		;549c   ; el color de la pista contra la hierba
	ld bc,00008h		;549f   ; 8 lineas
	call 00056h		;54a2   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02ce0h		;54a5   ; el color del caracter 412, linea 0
	ld a,(0c12eh)		;54a8   ; el color de la pista contra la hierba
	ld bc,00008h		;54ab   ; 8 lineas
	call 00056h		;54ae   ; BIOS FILVRM - Fills VRAM with value
	inc h			;54b1
	ld a,(0c12eh)		;54b2   ; el color de la pista contra la hierba
	ld bc,00008h		;54b5   ; 8 lineas
	call 00056h		;54b8   ; BIOS FILVRM - Fills VRAM with value
	inc h			;54bb
	ld a,(0c12eh)		;54bc   ; el color de la pista contra la hierba
	ld bc,00008h		;54bf   ; 8 lineas
	call 00056h		;54c2   ; BIOS FILVRM - Fills VRAM with value
	ld hl,01b30h		;54c5
	ld a,0d1h		;54c8   ; quita el semaforo
	call 0004dh		;54ca   ; BIOS WRTVRM - Writes data in VRAM
	ld l,034h		;54cd
	ld a,0d1h		;54cf   ; fuera de la pantalla
	jp 0004dh		;54d1   ; BIOS WRTVRM - Writes data in VRAM
suelta_la_salida_p3:
	ld hl,00000h		;54d4
	ld (0c10dh),hl		;54d7   ; los segundos
	ld bc,00000h		;54da   ; la demostracion espera
suelta_la_salida_p4:
	push bc			;54dd
	call pinta_el_reloj		;54de   ; minutos y segundos
	call cualquier_boton		;54e1   ; gas o freno
	and a			;54e4
	jp nz,pausa_del_juego_p4		;54e5
	pop bc			;54e8
suelta_la_salida_p5:
	djnz suelta_la_salida_p5		;54e9
	dec c			;54eb
	jr nz,suelta_la_salida_p4		;54ec
	jp suelta_la_salida_p2		;54ee
pausa_corta:
	ld a,004h		;54f1   ; cuatro
pausa:		; A, cuantas
	ld c,000h		;54f3
pausa_p1:
	ld b,000h		;54f5   ; 256 por 256
pausa_p2:
	djnz pausa_p2		;54f7
	dec c			;54f9
	jr nz,pausa_p1		;54fa
	dec a			;54fc
	jr nz,pausa		;54fd   ; A, cuantas
	ret			;54ff
si_tocan_en_la_demostracion:		; se empieza una partida
	call cualquier_boton		;5500   ; gas o freno
	and a			;5503
	ret z			;5504
	ld a,(0c0e9h)		;5505   ; es la demostracion
	and a			;5508   ; juega una persona
	ret z			;5509
	jp pausa_del_juego_p4		;550a

; ----------------------------------------------------------------------
; ===== LA MUSICA Y EL RELOJ =====
; ----------------------------------------------------------------------
interrupcion_de_la_meta:		; tres voces con las mismas duraciones
	push af			;550d
	push de			;550e
	push hl			;550f
	ld a,(0c142h)		;5510   ; lo que falta para la nota
	dec a			;5513   ; toca?
	ld (0c142h),a		;5514   ; lo que falta para la nota
	jp nz,interrupcion_de_la_meta_p2		;5517
	ld a,(0c141h)		;551a   ; cada cuanto toca la musica
	ld (0c142h),a		;551d   ; lo que falta para la nota
	ld hl,0c145h		;5520   ; lo que le queda a la nota
	dec (hl)			;5523   ; aun dura la nota
	jp nz,interrupcion_de_la_meta_p2		;5524
	ld de,(0c147h)		;5527   ; la voz A
	ld a,(de)			;552b
	inc de			;552c
	and a			;552d   ; el final
	jp z,interrupcion_de_la_meta_p2		;552e
	ld (hl),a			;5531   ; lo que dura
	ld a,(de)			;5532
	inc de			;5533
	ld (0c147h),de		;5534   ; la voz A
	and a			;5538   ; un silencio
	jp z,interrupcion_de_la_meta_p3		;5539
	ld l,a			;553c
	ld h,000h		;553d
	add hl,hl			;553f   ; los periodos van entre cuatro
	add hl,hl			;5540
	ld a,000h		;5541   ; la voz A
	ld e,l			;5543
	call 00093h		;5544   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;5547
	ld e,h			;5548
	call 00093h		;5549   ; BIOS WRTPSG - Writes data to PSG-register
	ld de,(0c149h)		;554c   ; la voz B
	ld a,(de)			;5550
	inc de			;5551
	ld (0c149h),de		;5552   ; la voz B
	ld l,a			;5556
	ld h,000h		;5557
	add hl,hl			;5559   ; por 4
	add hl,hl			;555a
	ld a,002h		;555b   ; la voz B
	ld e,l			;555d
	call 00093h		;555e   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;5561
	ld e,h			;5562
	call 00093h		;5563   ; BIOS WRTPSG - Writes data to PSG-register
	ld de,(0c14bh)		;5566   ; la voz C
	ld a,(de)			;556a
	inc de			;556b
	ld (0c14bh),de		;556c   ; la voz C
	ld l,a			;5570
	ld h,000h		;5571
	add hl,hl			;5573   ; los periodos van entre cuatro
	add hl,hl			;5574
	ld a,004h		;5575   ; la voz C
	ld e,l			;5577
	call 00093h		;5578   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;557b
	ld e,h			;557c
	call 00093h		;557d   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00dh		;5580   ; forma de la envolvente
	ld e,000h		;5582
	call 00093h		;5584   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,0b8h		;5587
interrupcion_de_la_meta_p1:
	ld a,007h		;5589   ; que voces suenan, y cual lleva ruido
	call 00093h		;558b   ; BIOS WRTPSG - Writes data to PSG-register
interrupcion_de_la_meta_p2:
	pop hl			;558e
	pop de			;558f
	pop af			;5590
	call 0c0d4h		;5591   ; el gancho que habia
	ret			;5594
interrupcion_de_la_meta_p3:
	ld e,0bfh		;5595   ; las tres, calladas
	jp interrupcion_de_la_meta_p1		;5597
interrupcion_de_la_portada:		; tres voces, cada una a su aire
	push af			;559a
	ld a,(0c10fh)		;559b   ; los cuadros de cada segundo
	inc a			;559e
	ld (0c10fh),a		;559f   ; los cuadros de cada segundo
	sub 03ch		;55a2   ; sesenta cuadros
	jp nz,interrupcion_de_la_portada_p1		;55a4
	ld (0c10fh),a		;55a7   ; los cuadros de cada segundo
	ld a,(0c10dh)		;55aa   ; los segundos
	add a,001h		;55ad   ; un segundo
	daa			;55af   ; en decimal
	ld (0c10dh),a		;55b0   ; los segundos
	sub 060h		;55b3   ; sesenta
	jp nz,interrupcion_de_la_portada_p1		;55b5
	ld (0c10dh),a		;55b8   ; los segundos
	ld a,(0c10eh)		;55bb   ; los minutos
	add a,001h		;55be   ; un minuto
	daa			;55c0   ; en decimal
	ld (0c10eh),a		;55c1   ; los minutos
interrupcion_de_la_portada_p1:
	push de			;55c4
	push hl			;55c5
	ld a,(0c142h)		;55c6   ; lo que falta para la nota
	dec a			;55c9   ; toca?
	ld (0c142h),a		;55ca   ; lo que falta para la nota
	jp nz,interrupcion_de_la_portada_p11		;55cd
	ld a,(0c141h)		;55d0   ; cada cuanto toca la musica
	ld (0c142h),a		;55d3   ; lo que falta para la nota
	ld hl,0c14dh		;55d6   ; lo que le queda a la A
	dec (hl)			;55d9   ; aun dura la nota de la A
	jp nz,interrupcion_de_la_portada_p6		;55da
interrupcion_de_la_portada_p2:
	ld de,(0c147h)		;55dd   ; la voz A
interrupcion_de_la_portada_p3:
	ld a,(de)			;55e1
	inc de			;55e2
	and a			;55e3   ; cambia la caida, o se acaba
	jp nz,interrupcion_de_la_portada_p4		;55e4
	ex de,hl			;55e7
	ld e,a			;55e8
	ld a,(hl)			;55e9
	and a			;55ea
	jp z,interrupcion_de_la_portada_p15		;55eb
	ld a,00bh		;55ee   ; lo que tarda en apagarse
	call 00093h		;55f0   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;55f3
	ld e,(hl)			;55f4
	call 00093h		;55f5   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;55f8
	ex de,hl			;55f9
	ld hl,0c14dh		;55fa   ; lo que le queda a la A
	jr interrupcion_de_la_portada_p3		;55fd
interrupcion_de_la_portada_p4:
	ld (hl),a			;55ff   ; lo que dura
	ld a,(de)			;5600
	inc de			;5601
	ld (0c147h),de		;5602   ; la voz A
	and a			;5606   ; un silencio
	jp z,interrupcion_de_la_portada_p12		;5607
	ld l,a			;560a
	ld h,000h		;560b
	add hl,hl			;560d   ; los periodos van entre cuatro
	add hl,hl			;560e
	xor a			;560f   ; la voz A
	ld e,l			;5610
	call 00093h		;5611   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;5614
	ld e,h			;5615
	call 00093h		;5616   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0c12bh)		;5619   ; lo que suena en cada voz
	and 0feh		;561c   ; que suene
interrupcion_de_la_portada_p5:
	ld (0c12bh),a		;561e   ; lo que suena en cada voz
	ld a,00dh		;5621   ; otra vez desde arriba
	ld e,000h		;5623
	call 00093h		;5625   ; BIOS WRTPSG - Writes data to PSG-register
interrupcion_de_la_portada_p6:
	ld hl,0c14eh		;5628   ; lo que le queda a la B
	dec (hl)			;562b   ; aun dura la nota de la B
	jp nz,interrupcion_de_la_portada_p8		;562c
	ld de,(0c149h)		;562f   ; la voz B
	ld a,(de)			;5633
	inc de			;5634
	ld (hl),a			;5635
	ld a,(de)			;5636
	inc de			;5637
	ld (0c149h),de		;5638   ; la voz B
	and a			;563c   ; un silencio
	jp z,interrupcion_de_la_portada_p13		;563d
	ld l,a			;5640
	ld h,000h		;5641
	add hl,hl			;5643   ; por 4
	add hl,hl			;5644
	ld a,002h		;5645   ; la voz B
	ld e,l			;5647
	call 00093h		;5648   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;564b
	ld e,h			;564c
	call 00093h		;564d   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0c12bh)		;5650   ; lo que suena en cada voz
	and 0fdh		;5653   ; que suene
interrupcion_de_la_portada_p7:
	ld (0c12bh),a		;5655   ; lo que suena en cada voz
	ld a,00dh		;5658   ; otra vez desde arriba
	ld e,000h		;565a
	call 00093h		;565c   ; BIOS WRTPSG - Writes data to PSG-register
interrupcion_de_la_portada_p8:
	ld hl,0c14fh		;565f   ; lo que le queda a la C
	dec (hl)			;5662   ; aun dura la nota de la C
	jp nz,interrupcion_de_la_portada_p10		;5663
	ld de,(0c14bh)		;5666   ; la voz C
	ld a,(de)			;566a
	inc de			;566b
	ld (hl),a			;566c
	ld a,(de)			;566d
	inc de			;566e
	ld (0c14bh),de		;566f   ; la voz C
	and a			;5673   ; un silencio
	jp z,interrupcion_de_la_portada_p14		;5674
	ld l,a			;5677
	ld h,000h		;5678
	add hl,hl			;567a   ; los periodos van entre cuatro
	add hl,hl			;567b
	ld a,004h		;567c   ; la voz C
	ld e,l			;567e
	call 00093h		;567f   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;5682
	ld e,h			;5683
	call 00093h		;5684   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0c12bh)		;5687   ; lo que suena en cada voz
	and 0fbh		;568a   ; que suene
interrupcion_de_la_portada_p9:
	ld (0c12bh),a		;568c   ; lo que suena en cada voz
	ld a,00dh		;568f   ; otra vez desde arriba
	ld e,000h		;5691
	call 00093h		;5693   ; BIOS WRTPSG - Writes data to PSG-register
interrupcion_de_la_portada_p10:
	ld a,(0c12bh)		;5696   ; lo que suena en cada voz
	ld e,a			;5699
	ld a,007h		;569a   ; que voces suenan, y cual lleva ruido
	call 00093h		;569c   ; BIOS WRTPSG - Writes data to PSG-register
interrupcion_de_la_portada_p11:
	pop hl			;569f
	pop de			;56a0
	pop af			;56a1
	call 0c0d4h		;56a2   ; el gancho que habia
	ret			;56a5
interrupcion_de_la_portada_p12:
	ld a,(0c12bh)		;56a6   ; lo que suena en cada voz
	or 001h		;56a9   ; la A, callada
	jp interrupcion_de_la_portada_p5		;56ab
interrupcion_de_la_portada_p13:
	ld a,(0c12bh)		;56ae   ; lo que suena en cada voz
	or 002h		;56b1   ; la B, callada
	jp interrupcion_de_la_portada_p7		;56b3
interrupcion_de_la_portada_p14:
	ld a,(0c12bh)		;56b6   ; lo que suena en cada voz
	or 004h		;56b9   ; la C, callada
	jp interrupcion_de_la_portada_p9		;56bb
interrupcion_de_la_portada_p15:
	ld hl,09476h		;56be   ; el trozo que se repite
	ld (0c147h),hl		;56c1   ; la voz A
	ld hl,09526h		;56c4   ; el de la B
	ld (0c149h),hl		;56c7   ; la voz B
	ld hl,096c4h		;56ca   ; y el de la C
	ld (0c14bh),hl		;56cd   ; la voz C
	ld hl,0c14dh		;56d0   ; lo que le queda a la A
	jp interrupcion_de_la_portada_p2		;56d3
musica_de_la_portada:		; desde el principio
	call 00090h		;56d6   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
	ld a,003h		;56d9   ; cada tres interrupciones
	ld (0c141h),a		;56db   ; cada cuanto toca la musica
	ld (0c142h),a		;56de   ; lo que falta para la nota
	ld hl,0944eh		;56e1   ; la voz A
	ld (0c147h),hl		;56e4   ; la voz A
	ld hl,09502h		;56e7   ; la voz B
	ld (0c149h),hl		;56ea   ; la voz B
	ld hl,096a0h		;56ed   ; la voz C
	ld (0c14bh),hl		;56f0   ; la voz C
	ld a,001h		;56f3
	ld (0c14dh),a		;56f5   ; lo que le queda a la A
	ld (0c14eh),a		;56f8   ; lo que le queda a la B
	ld (0c14fh),a		;56fb   ; lo que le queda a la C
	ld a,0bfh		;56fe   ; calladas
	ld (0c12bh),a		;5700   ; lo que suena en cada voz
	ld e,a			;5703
	ld a,007h		;5704   ; que voces suenan, y cual lleva ruido
	call 00093h		;5706   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;5709
	ld e,010h		;570a   ; las tres, con caida
	call 00093h		;570c   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;570f
	call 00093h		;5710   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;5713
	call 00093h		;5714   ; BIOS WRTPSG - Writes data to PSG-register
	jp pon_la_interrupcion_de_la_portada		;5717   ; la musica a tres voces

; ----------------------------------------------------------------------
; ===== EL MOTOR =====
; ----------------------------------------------------------------------
mueve_el_motor:		; con acarreo, se acabo el tiempo
	ld a,(0c128h)		;571a   ; ha acabado
	and a			;571d   ; ya ha llegado a la meta?
	jp z,mueve_el_motor_p2		;571e
	ld a,(0c127h)		;5721   ; el motor ya no acelera
	and a			;5724   ; el motor acelera
	jp nz,mueve_el_motor_p1		;5725
	ld a,(0c0f6h)		;5728   ; la velocidad
	and a			;572b   ; parada
	scf			;572c   ; parada del todo
	ret z			;572d
mueve_el_motor_p1:
	call frena		;572e   ; sin gas
	jp mueve_el_motor_p5		;5731
mueve_el_motor_p2:
	ld a,(0c125h)		;5734   ; lo que queda para levantarse
	and a			;5737   ; levantandose de una caida?
	jp z,mueve_el_motor_p3		;5738
	dec a			;573b   ; un paso menos
	ld (0c125h),a		;573c   ; lo que queda para levantarse
	jr mueve_el_motor_p4		;573f
mueve_el_motor_p3:
	call acelera_o_frena		;5741
mueve_el_motor_p4:
	call cambia_de_marcha		;5744   ; cambia de marcha
mueve_el_motor_p5:
	call pinta_el_reloj		;5747   ; minutos y segundos
	call velocimetro		;574a   ; en kilometros por hora
	call cuentavueltas		;574d   ; una aguja en dos sprites
	ld a,(0c0f8h)		;5750   ; las vueltas del motor
	cp 082h		;5753   ; pasada de vueltas?
	jp c,mueve_el_motor_p7		;5755
	ld a,(0c107h)		;5758   ; pasada de vueltas
	and a			;575b
	jp nz,mueve_el_motor_p6		;575c
	dec a			;575f   ; una vez cada vez que se pasa
	ld (0c107h),a		;5760   ; pasada de vueltas
	ld a,(0c108h)		;5763   ; cuantas veces se ha pasado de vueltas
	add a,001h		;5766   ; una mas
	daa			;5768   ; en decimal
	jr c,mueve_el_motor_p6		;5769
	ld (0c108h),a		;576b   ; cuantas veces se ha pasado de vueltas
mueve_el_motor_p6:
	ld de,(0c10dh)		;576e   ; los segundos
	ld hl,(0c10bh)		;5772   ; el tiempo limite
	xor a			;5775
	sbc hl,de		;5776   ; queda tiempo?
	ret nc			;5778
	ld hl,(0c10bh)		;5779   ; el tiempo limite
	ld (0c10dh),hl		;577c   ; los segundos
	add a,0ffh		;577f   ; con acarreo
	ld (0c128h),a		;5781   ; ha acabado
	ret			;5784
mueve_el_motor_p7:
	xor a			;5785   ; ya no esta pasada
	ld (0c107h),a		;5786   ; pasada de vueltas
	jp mueve_el_motor_p6		;5789
acelera_o_frena:
	ld a,(0c104h)		;578c   ; lo que queda del cambio
	and a			;578f   ; no esta cambiando
	ret nz			;5790   ; a mitad de un cambio, no
	ld a,(0c0e9h)		;5791   ; es la demostracion
	and a			;5794   ; juega una persona
	jp nz,con_gas		;5795   ; cuanto sube depende de las vueltas
	call freno		;5798   ; el freno?
	and a			;579b
	jp nz,frena		;579c   ; cinco por paso
	call gas		;579f   ; el gas?
	and a			;57a2
	jp nz,con_gas		;57a3   ; cuanto sube depende de las vueltas
	call desarrollo_de_la_marcha		;57a6   ; cuanto mas larga, menos
	ld l,000h		;57a9
	ld h,a			;57ab
	srl h		;57ac   ; sin gas, el motor retiene
	rr l		;57ae
	srl h		;57b0
	rr l		;57b2
	srl h		;57b4
	rr l		;57b6
	srl h		;57b8
	rr l		;57ba
	call fuerza_del_motor_p2		;57bc
acelera_o_frena_p1:
	ld a,(0c0f8h)		;57bf   ; las vueltas del motor
	ld h,000h		;57c2
	ld l,a			;57c4
	add hl,hl			;57c5   ; las vueltas, por diecisiete
	add hl,hl			;57c6
	add hl,hl			;57c7
	add hl,hl			;57c8
	add a,l			;57c9
	ld l,a			;57ca
	ld a,h			;57cb
	adc a,000h		;57cc   ; con lo que se lleva
	ld h,a			;57ce
	call desarrollo_de_la_marcha		;57cf   ; cuanto mas larga, menos
	cp h			;57d2   ; no cabe
	jp z,acelera_o_frena_p2		;57d3
	jp c,acelera_o_frena_p2		;57d6
	call divide		;57d9   ; entre la marcha: la velocidad
	ld (0c0f6h),a		;57dc   ; la velocidad
	ret			;57df
acelera_o_frena_p2:
	ld a,0ffh		;57e0   ; el tope
	ld (0c0f6h),a		;57e2   ; la velocidad
	ret			;57e5
frena:		; cinco por paso
	ld a,(0c0f6h)		;57e6   ; la velocidad
	sub 005h		;57e9   ; cinco menos
	jp nc,frena_p1		;57eb
	xor a			;57ee
frena_p1:
	ld (0c0f6h),a		;57ef   ; la velocidad
vueltas_segun_la_velocidad:		; al cambiar o al frenar
	ld a,(0c0f6h)		;57f2   ; la velocidad
	ld h,a			;57f5
	call desarrollo_de_la_marcha		;57f6   ; cuanto mas larga, menos
	call multiplica		;57f9   ; la velocidad por la marcha
	ld a,011h		;57fc   ; entre diecisiete
	cp h			;57fe
	jp z,vueltas_segun_la_velocidad_p1		;57ff
	jp c,vueltas_segun_la_velocidad_p1		;5802
	call divide		;5805   ; HL entre A; el resultado, en A
	ld (0c0f8h),a		;5808   ; las vueltas del motor
	ret			;580b
vueltas_segun_la_velocidad_p1:
	ld a,0ffh		;580c   ; el tope
	ld (0c0f8h),a		;580e   ; las vueltas del motor
	ret			;5811
con_gas:		; cuanto sube depende de las vueltas
	call fuerza_del_motor		;5812   ; la curva de potencia
	ld h,a			;5815
	call desarrollo_de_la_marcha		;5816   ; cuanto mas larga, menos
	call multiplica		;5819   ; HL = H por A
	sla l		;581c   ; por dos
	rl h		;581e
	jp c,con_gas_p1		;5820
	ld a,(0c0f9h)		;5823   ; las vueltas del motor, la parte fina
	add a,l			;5826   ; la parte fina
	ld (0c0f9h),a		;5827   ; las vueltas del motor, la parte fina
	ld a,(0c0f8h)		;582a   ; las vueltas del motor
	adc a,h			;582d   ; y las vueltas
	jp nc,con_gas_p2		;582e
con_gas_p1:
	ld a,0ffh		;5831   ; el tope
con_gas_p2:
	ld (0c0f8h),a		;5833   ; las vueltas del motor
	jp acelera_o_frena_p1		;5836
desarrollo_de_la_marcha:		; cuanto mas larga, menos
	ld a,(0c0ffh)		;5839   ; cambio automatico
	and a			;583c   ; automatico?
	ld a,(0c101h)		;583d   ; la marcha
	jr nz,desarrollo_de_la_marcha_p2		;5840
	cp 004h		;5842   ; de la cuarta a la sexta
	jp nc,desarrollo_de_la_marcha_p1		;5844
	cp 002h		;5847   ; la segunda
	ld a,01ah		;5849   ; 26
	ret z			;584b
	ld a,012h		;584c   ; la tercera, 18
	ret nc			;584e
	ld a,028h		;584f   ; la primera, 40
	ret			;5851
desarrollo_de_la_marcha_p1:
	cp 005h		;5852   ; la quinta
	ld a,00ah		;5854   ; 10
	ret z			;5856
	ld a,008h		;5857   ; la sexta, 8
	ret nc			;5859
	ld a,00dh		;585a   ; la cuarta, 13
	ret			;585c
desarrollo_de_la_marcha_p2:
	cp 002h		;585d   ; la segunda del automatico
	ld a,00fh		;585f   ; 15
	ret z			;5861
	ld a,009h		;5862   ; la tercera, 9
	ret nc			;5864
	ld a,01ah		;5865   ; la primera, 26
	ret			;5867
fuerza_del_motor:		; la curva de potencia
	ld a,(0c101h)		;5868   ; la marcha
	dec a			;586b   ; la primera tiene otra
	ld a,(0c0f8h)		;586c   ; las vueltas del motor
	jp z,fuerza_del_motor_p11		;586f
	cp 029h		;5872   ; pocas vueltas
	jp c,fuerza_del_motor_p5		;5874
	cp 049h		;5877   ; algo mas
	jp c,fuerza_del_motor_p6		;5879
	cp 061h		;587c   ; en lo bueno
	jp c,fuerza_del_motor_p7		;587e
fuerza_del_motor_p1:
	cp 069h		;5881   ; lo mejor
	jp c,fuerza_del_motor_p8		;5883
	cp 079h		;5886   ; empieza a bajar
	jp c,fuerza_del_motor_p9		;5888
	cp 089h		;588b   ; pasada
	jp nc,fuerza_del_motor_p10		;588d
	ld h,007h		;5890
	call desarrollo_de_la_marcha		;5892   ; cuanto mas larga, menos
	call multiplica		;5895   ; HL = H por A
	sla l		;5898   ; HL por 2
	rl h		;589a
fuerza_del_motor_p2:
	ld a,(0c0f9h)		;589c   ; las vueltas del motor, la parte fina
	sub l			;589f   ; la parte fina
	ld (0c0f9h),a		;58a0   ; las vueltas del motor, la parte fina
fuerza_del_motor_p3:
	ld a,(0c0f8h)		;58a3   ; las vueltas del motor
	sbc a,h			;58a6   ; y las vueltas: el motor frena
	jp nc,fuerza_del_motor_p4		;58a7
	xor a			;58aa
fuerza_del_motor_p4:
	ld (0c0f8h),a		;58ab   ; las vueltas del motor
	pop hl			;58ae   ; ya no acelera
	jp acelera_o_frena_p1		;58af
fuerza_del_motor_p5:
	and 0f0h		;58b2
	rrca			;58b4
	rrca			;58b5
	rrca			;58b6
	rrca			;58b7
	add a,003h		;58b8   ; de 3 a 5
	ret			;58ba
fuerza_del_motor_p6:
	sub 028h		;58bb
	and 0f8h		;58bd
	rrca			;58bf
	rrca			;58c0
	rrca			;58c1
	add a,005h		;58c2   ; de 5 a 9
	ret			;58c4
fuerza_del_motor_p7:
	sub 041h		;58c5   ; de 8 a 31
	ret			;58c7
fuerza_del_motor_p8:
	sub 061h		;58c8
	add a,a			;58ca   ; por 2
	ld b,a			;58cb
	ld a,01eh		;58cc   ; de 30 a 16
	sub b			;58ce
	ret			;58cf
fuerza_del_motor_p9:
	ld b,a			;58d0
	ld a,078h		;58d1   ; de 15 a 0
	sub b			;58d3
	ret			;58d4
fuerza_del_motor_p10:
	and 0fch		;58d5   ; por encima, retiene
	rrca			;58d7
	rrca			;58d8
	ld h,a			;58d9
	jp fuerza_del_motor_p3		;58da
fuerza_del_motor_p11:
	cp 041h		;58dd   ; en primera
	jp c,fuerza_del_motor_p12		;58df
	cp 061h		;58e2   ; en primera
	jp nc,fuerza_del_motor_p1		;58e4
	srl a		;58e7   ; entre 2
	sub 010h		;58e9   ; de 16 a 32
	ret			;58eb
fuerza_del_motor_p12:
	and 0f8h		;58ec
	rrca			;58ee
	rrca			;58ef
	rrca			;58f0
	add a,008h		;58f1   ; de 8 a 16
	ret			;58f3
multiplica:		; HL = H por A
	ld d,000h		;58f4   ; A, en DE
	ld e,a			;58f6
	ld l,d			;58f7
	ld b,008h		;58f8   ; ocho bits
multiplica_p1:
	add hl,hl			;58fa   ; por 2
	jr nc,multiplica_p2		;58fb
	add hl,de			;58fd   ; suma
multiplica_p2:
	djnz multiplica_p1		;58fe
	ret			;5900
divide:		; HL entre A; el resultado, en A
	ld c,a			;5901
	ld b,008h		;5902   ; ocho bits
	and a			;5904
divide_p1:
	adc hl,hl		;5905
	ld a,h			;5907
	jr c,divide_p2		;5908
	cp c			;590a   ; cabe?
	jr c,divide_p3		;590b
divide_p2:
	sub c			;590d   ; lo quita
	ld h,a			;590e
	and a			;590f
divide_p3:
	ccf			;5910   ; un uno en el resultado
	djnz divide_p1		;5911
	rl l		;5913
	ld a,l			;5915
	ret			;5916
cambia_de_marcha:		; con la palanca, arriba o abajo
	ld a,(0c104h)		;5917   ; lo que queda del cambio
	and a			;591a   ; a mitad de un cambio?
	jp nz,cambia_de_marcha_p5		;591b
	ld a,(0c0ffh)		;591e   ; cambio automatico
	and a			;5921   ; automatico?
	jp nz,cambio_automatico		;5922   ; tres marchas, segun la velocidad
	ld a,(0c100h)		;5925   ; cambio manual B
	and a			;5928   ; manual B: al reves
	jp nz,cambia_al_reves		;5929   ; manual B: hacia ti, sube
	call palanca		;592c   ; cursores o cualquier mando
	and a			;592f
	jp z,cambia_de_marcha_p9		;5930
	cp 003h		;5933   ; hacia arriba
	jp c,cambia_de_marcha_p12		;5935
	jp z,cambia_de_marcha_p9		;5938
	cp 007h		;593b   ; hacia los lados no
	jp z,cambia_de_marcha_p9		;593d
	jp nc,cambia_de_marcha_p12		;5940
cambia_de_marcha_p1:
	ld a,(0c102h)		;5943   ; ha soltado la palanca
	and a			;5946   ; hay que soltar antes
	ret z			;5947
	xor a			;5948
	ld (0c102h),a		;5949   ; ha soltado la palanca
	ld a,(0c101h)		;594c   ; la marcha
	inc a			;594f   ; una mas
	cp 007h		;5950   ; seis
	ret z			;5952
	ld (0c101h),a		;5953   ; la marcha
	call pinta_la_marcha		;5956   ; la cifra
	call gas		;5959   ; la barra, o el boton de cualquier mando
	and a			;595c
	jp z,cambia_de_marcha_p10		;595d
	ld a,(0c0f8h)		;5960   ; las vueltas del motor
	ld (0c0fch),a		;5963   ; las vueltas antes de cambiar
	add a,018h		;5966   ; en el cambio se suben las vueltas
	jp nc,cambia_de_marcha_p2		;5968
	ld a,0ffh		;596b   ; FFh: si
cambia_de_marcha_p2:
	ld (0c0fdh),a		;596d   ; las vueltas a mitad del cambio
	ld a,(0c0f6h)		;5970   ; la velocidad
	ld (0c0fah),a		;5973   ; la velocidad antes de cambiar
	call vueltas_segun_la_velocidad		;5976   ; al cambiar o al frenar
	ld a,(0c0f8h)		;5979   ; las vueltas del motor
	add a,004h		;597c   ; y luego bajan
	jr nc,cambia_de_marcha_p3		;597e
	ld a,0ffh		;5980   ; FFh: si
cambia_de_marcha_p3:
	ld (0c0feh),a		;5982   ; las vueltas despues de cambiar
	ld (0c0f8h),a		;5985   ; las vueltas del motor
	call acelera_o_frena_p1		;5988
	ld a,(0c0f6h)		;598b   ; la velocidad
	ld (0c0fbh),a		;598e   ; la velocidad despues de cambiar
cambia_de_marcha_p4:
	ld a,004h		;5991   ; cuatro pasos
cambia_de_marcha_p5:
	dec a			;5993   ; uno menos
	ld (0c104h),a		;5994   ; lo que queda del cambio
	jp z,cambia_de_marcha_p8		;5997
	cp 002h		;599a   ; el segundo
	jp z,cambia_de_marcha_p6		;599c
	jp c,cambia_de_marcha_p7		;599f
	ld a,(0c0fch)		;59a2   ; las vueltas antes de cambiar
	ld b,a			;59a5
	ld a,(0c0fdh)		;59a6   ; las vueltas a mitad del cambio
	add a,b			;59a9
	rra			;59aa   ; la mitad del camino
	ld (0c0f8h),a		;59ab   ; las vueltas del motor
	ld a,(0c0fah)		;59ae   ; la velocidad antes de cambiar
	ld b,a			;59b1
	ld a,(0c0fbh)		;59b2   ; la velocidad despues de cambiar
	sub b			;59b5
	sra a		;59b6   ; un cuarto
	sra a		;59b8
	add a,b			;59ba
	ld (0c0f6h),a		;59bb   ; la velocidad
	ret			;59be
cambia_de_marcha_p6:
	ld a,(0c0fdh)		;59bf   ; las vueltas a mitad del cambio
	ld (0c0f8h),a		;59c2   ; las vueltas del motor
	ld a,(0c0fah)		;59c5   ; la velocidad antes de cambiar
	ld b,a			;59c8
	ld a,(0c0fbh)		;59c9   ; la velocidad despues de cambiar
	add a,b			;59cc
	rra			;59cd   ; la mitad del camino
	ld (0c0f6h),a		;59ce   ; la velocidad
	ret			;59d1
cambia_de_marcha_p7:
	ld a,(0c0fdh)		;59d2   ; las vueltas a mitad del cambio
	ld b,a			;59d5
	ld a,(0c0feh)		;59d6   ; las vueltas despues de cambiar
	add a,b			;59d9
	rra			;59da   ; la mitad del camino
	ld (0c0f8h),a		;59db   ; las vueltas del motor
	ld a,(0c0fbh)		;59de   ; la velocidad despues de cambiar
	ld b,a			;59e1
	ld a,(0c0fah)		;59e2   ; la velocidad antes de cambiar
	sub b			;59e5
	sra a		;59e6   ; un cuarto
	sra a		;59e8
	add a,b			;59ea
	ld (0c0f6h),a		;59eb   ; la velocidad
	ret			;59ee
cambia_de_marcha_p8:
	ld a,(0c0feh)		;59ef   ; las vueltas despues de cambiar
	ld (0c0f8h),a		;59f2   ; las vueltas del final
	ld a,(0c0fbh)		;59f5   ; la velocidad despues de cambiar
	ld (0c0f6h),a		;59f8   ; y la velocidad
	ret			;59fb
cambia_de_marcha_p9:
	ld a,0ffh		;59fc   ; ya ha soltado la palanca
	ld (0c102h),a		;59fe   ; ha soltado la palanca
	ret			;5a01
cambia_de_marcha_p10:
	ld a,(0c0f6h)		;5a02   ; la velocidad
	ld (0c0fah),a		;5a05   ; la velocidad antes de cambiar
	ld (0c0fbh),a		;5a08   ; la velocidad despues de cambiar
	ld a,(0c0f8h)		;5a0b   ; las vueltas del motor
	ld (0c0fch),a		;5a0e   ; las vueltas antes de cambiar
	call vueltas_segun_la_velocidad		;5a11   ; las vueltas de la marcha nueva
	ld a,(0c0f8h)		;5a14   ; las vueltas del motor
	ld (0c0feh),a		;5a17   ; las vueltas despues de cambiar
cambia_de_marcha_p11:
	ld b,a			;5a1a
	ld a,(0c0fch)		;5a1b   ; las vueltas antes de cambiar
	add a,b			;5a1e
	rra			;5a1f   ; entre 2
	ld (0c0fdh),a		;5a20   ; las vueltas a mitad del cambio
	jp cambia_de_marcha_p4		;5a23
cambia_de_marcha_p12:
	ld a,(0c102h)		;5a26   ; ha soltado la palanca
	and a			;5a29   ; hay que soltar antes
	ret z			;5a2a
	xor a			;5a2b
	ld (0c102h),a		;5a2c   ; ha soltado la palanca
	ld a,(0c101h)		;5a2f   ; la marcha
	dec a			;5a32   ; una menos
	ret z			;5a33
	ld (0c101h),a		;5a34   ; la marcha
	call pinta_la_marcha		;5a37   ; la cifra
	call gas		;5a3a   ; la barra, o el boton de cualquier mando
	and a			;5a3d
	jp nz,cambia_de_marcha_p10		;5a3e
	ld a,(0c0f6h)		;5a41   ; la velocidad
	ld (0c0fah),a		;5a44   ; la velocidad antes de cambiar
	ld a,(0c0f8h)		;5a47   ; las vueltas del motor
	ld (0c0fch),a		;5a4a   ; las vueltas antes de cambiar
	call vueltas_segun_la_velocidad		;5a4d   ; al cambiar o al frenar
	ld a,(0c0f8h)		;5a50   ; las vueltas del motor
	ld b,a			;5a53
	ld a,(0c0fch)		;5a54   ; las vueltas antes de cambiar
	add a,b			;5a57
	rra			;5a58   ; entre 2
	ld (0c0feh),a		;5a59   ; las vueltas despues de cambiar
	ld (0c0f8h),a		;5a5c   ; las vueltas del motor
	call acelera_o_frena_p1		;5a5f   ; y la velocidad que toca
	ld a,(0c0f6h)		;5a62   ; la velocidad
	ld (0c0fbh),a		;5a65   ; la velocidad despues de cambiar
	ld a,(0c0feh)		;5a68   ; las vueltas despues de cambiar
	jp cambia_de_marcha_p11		;5a6b
pinta_la_marcha:		; una cifra
	ld a,(0c0ffh)		;5a6e   ; cambio automatico
	and a			;5a71   ; con cambio manual
	ret nz			;5a72   ; en el automatico hay una A
	ld a,(0c101h)		;5a73   ; la marcha
	ld de,016e8h		;5a76
	jp pinta_una_cifra		;5a79   ; A, en DE
cambia_al_reves:		; manual B: hacia ti, sube
	call palanca		;5a7c   ; cursores o cualquier mando
	and a			;5a7f
	jp z,cambia_de_marcha_p9		;5a80
	cp 003h		;5a83   ; hacia arriba: baja
	jp c,cambia_de_marcha_p1		;5a85
	jp z,cambia_de_marcha_p9		;5a88
	cp 007h		;5a8b   ; hacia los lados no
	jp z,cambia_de_marcha_p9		;5a8d
	jp nc,cambia_de_marcha_p1		;5a90
	jp cambia_de_marcha_p12		;5a93
cambio_automatico:		; tres marchas, segun la velocidad
	ld a,(0c101h)		;5a96   ; la marcha
	cp 002h		;5a99   ; en cual va?
	jp c,cambio_automatico_p2		;5a9b
	jp z,cambio_automatico_p3		;5a9e
	ld a,(0c0f6h)		;5aa1   ; la velocidad
	cp 074h		;5aa4   ; por debajo de eso, a segunda
	ret nc			;5aa6
cambio_automatico_p1:
	ld a,002h		;5aa7   ; segunda
	ld (0c101h),a		;5aa9   ; la marcha
	jp cambia_de_marcha_p10		;5aac
cambio_automatico_p2:
	ld a,(0c0f6h)		;5aaf   ; la velocidad
	cp 048h		;5ab2   ; a segunda
	ret c			;5ab4
	jp cambio_automatico_p1		;5ab5
cambio_automatico_p3:
	ld a,(0c0f6h)		;5ab8   ; la velocidad
	cp 040h		;5abb   ; a primera
	jr c,cambio_automatico_p4		;5abd
	cp 07ch		;5abf   ; a tercera
	ret c			;5ac1
	ld a,003h		;5ac2   ; tercera
	ld (0c101h),a		;5ac4   ; la marcha
	jp cambia_de_marcha_p10		;5ac7
cambio_automatico_p4:
	ld a,001h		;5aca   ; primera
	ld (0c101h),a		;5acc   ; la marcha
	jp cambia_de_marcha_p10		;5acf
cuentavueltas:		; una aguja en dos sprites
	ld a,(0c0f8h)		;5ad2   ; las vueltas del motor
	cp 018h		;5ad5   ; lo mas bajo
	jp nc,cuentavueltas_p1		;5ad7
	ld a,018h		;5ada   ; ahi se queda
cuentavueltas_p1:
	cp 088h		;5adc   ; lo mas alto
	jp c,cuentavueltas_p2		;5ade
	ld a,088h		;5ae1   ; ahi se queda
cuentavueltas_p2:
	sub 018h		;5ae3
	srl a		;5ae5   ; cada cuatro, un dibujo
	srl a		;5ae7
	cp 018h		;5ae9   ; pasada: tiembla
	call z,tiembla_la_aguja		;5aeb   ; uno de cada dos dibujos
	ld b,a			;5aee
	add a,a			;5aef   ; 32 bytes por dibujo
	add a,a			;5af0
	add a,a			;5af1
	ld l,a			;5af2
	ld h,000h		;5af3
	add hl,hl			;5af5   ; por 4
	add hl,hl			;5af6
	ld de,09a1dh		;5af7   ; las agujas
	add hl,de			;5afa
	push bc			;5afb
	ld de,03960h		;5afc
	ld bc,00020h		;5aff   ; 32 bytes
	call 0005ch		;5b02   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,01b10h		;5b05
	pop bc			;5b08
	ld a,b			;5b09
	cp 009h		;5b0a   ; en que cuarto de la esfera
	jp c,cuentavueltas_p4		;5b0c
	cp 011h		;5b0f   ; el segundo
	jp c,cuentavueltas_p5		;5b11
	cp 019h		;5b14   ; el tercero
	jp c,cuentavueltas_p3		;5b16
	ld a,09fh		;5b19
	call 0004dh		;5b1b   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;5b1e
	ld a,07fh		;5b1f
	jp cuentavueltas_p7		;5b21
cuentavueltas_p3:
	ld a,080h		;5b24   ; abajo a la derecha
	call 0004dh		;5b26   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;5b29
	ld a,07fh		;5b2a
	jp cuentavueltas_p7		;5b2c
cuentavueltas_p4:
	ld a,09fh		;5b2f   ; abajo a la izquierda
	jp cuentavueltas_p6		;5b31
cuentavueltas_p5:
	ld a,080h		;5b34   ; arriba
cuentavueltas_p6:
	call 0004dh		;5b36   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;5b39
	ld a,060h		;5b3a   ; a la izquierda
cuentavueltas_p7:
	call 0004dh		;5b3c   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0c125h)		;5b3f   ; lo que queda para levantarse
	and a			;5b42   ; en pie
	ret nz			;5b43
ruido_del_motor:		; mas agudo con las vueltas
	ld a,(0c0e9h)		;5b44   ; es la demostracion
	and a			;5b47   ; juega una persona
	ret nz			;5b48
	ld a,(0c0f8h)		;5b49   ; las vueltas del motor
	ld h,a			;5b4c
	ld e,a			;5b4d
	ld a,(0c0f9h)		;5b4e   ; las vueltas del motor, la parte fina
	ld l,a			;5b51
	ld d,000h		;5b52
	srl h		;5b54   ; un dieciseisavo
	rr l		;5b56
	srl h		;5b58
	rr l		;5b5a
	srl h		;5b5c
	rr l		;5b5e
	srl h		;5b60
	rr l		;5b62
	sbc hl,de		;5b64   ; menos lo otro
	ex de,hl			;5b66
	ld hl,00780h		;5b67   ; el tono mas grave
	sbc hl,de		;5b6a
	jp p,ruido_del_motor_p1		;5b6c
	ld hl,00000h		;5b6f   ; sin pasarse
ruido_del_motor_p1:
	ld de,0017fh		;5b72   ; el mas agudo
	add hl,de			;5b75
	xor a			;5b76
	ld e,l			;5b77
	call 00093h		;5b78   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;5b7b
	ld e,h			;5b7c
	call 00093h		;5b7d   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,008h		;5b80   ; la voz A
	ld e,00eh		;5b82   ; casi a tope
	call 00093h		;5b84   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0c12bh)		;5b87   ; lo que suena en cada voz
	and 0feh		;5b8a   ; que suene
	ld (0c12bh),a		;5b8c   ; lo que suena en cada voz
	ld e,a			;5b8f
	ld a,007h		;5b90   ; que voces suenan, y cual lleva ruido
	call 00093h		;5b92   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0c122h)		;5b95   ; los pitidos de vuelta nueva
	dec a			;5b98   ; pitido de vuelta nueva?
	jp m,ruido_del_motor_p4		;5b99
	ld (0c122h),a		;5b9c   ; los pitidos de vuelta nueva
	rrca			;5b9f   ; uno si y otro no
	jr nc,ruido_del_motor_p3		;5ba0
	ld a,002h		;5ba2   ; tono de la voz B, parte fina
	ld e,04bh		;5ba4   ; agudo
	call 00093h		;5ba6   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;5ba9
	ld e,000h		;5baa
	call 00093h		;5bac   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,009h		;5baf   ; volumen de la voz B
	ld e,00fh		;5bb1   ; a tope
	call 00093h		;5bb3   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0c12bh)		;5bb6   ; lo que suena en cada voz
	and 0fdh		;5bb9   ; con la voz B
ruido_del_motor_p2:
	ld (0c12bh),a		;5bbb   ; lo que suena en cada voz
	ld e,a			;5bbe
	ld a,007h		;5bbf   ; que voces suenan, y cual lleva ruido
	jp 00093h		;5bc1   ; BIOS WRTPSG - Writes data to PSG-register
ruido_del_motor_p3:
	ld a,(0c12bh)		;5bc4   ; lo que suena en cada voz
	or 002h		;5bc7   ; la voz B, callada
	jr ruido_del_motor_p2		;5bc9
ruido_del_motor_p4:
	ld a,(0c123h)		;5bcb   ; la rueda chirria
	and a			;5bce   ; derrapa?
	ret z			;5bcf
	ld a,(0c0f6h)		;5bd0   ; la velocidad
	and a			;5bd3   ; parada
	jp z,ruido_del_motor		;5bd4   ; mas agudo con las vueltas
	ld a,(0c0e9h)		;5bd7   ; es la demostracion
	and a			;5bda   ; juega una persona
	ret nz			;5bdb
	ld a,002h		;5bdc   ; tono de la voz B, parte fina
	ld e,05fh		;5bde   ; un chirrido
	call 00093h		;5be0   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;5be3
	ld e,000h		;5be4
	call 00093h		;5be6   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0c12bh)		;5be9   ; lo que suena en cada voz
	and 0fdh		;5bec   ; con la voz B
	ld (0c12bh),a		;5bee   ; lo que suena en cada voz
	ld e,a			;5bf1
	ld a,007h		;5bf2   ; que voces suenan, y cual lleva ruido
	call 00093h		;5bf4   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,009h		;5bf7   ; volumen de la voz B
	ld e,010h		;5bf9
	call 00093h		;5bfb   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00bh		;5bfe
	ld e,0beh		;5c00   ; corto
	call 00093h		;5c02   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;5c05
	ld e,000h		;5c06
	call 00093h		;5c08   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;5c0b
	ld e,00eh		;5c0c   ; repetido
	jp 00093h		;5c0e   ; BIOS WRTPSG - Writes data to PSG-register
tiembla_la_aguja:		; uno de cada dos dibujos
	ld c,a			;5c11
	call azar		;5c12   ; al azar
	add a,064h		;5c15
	ld a,c			;5c17
	adc a,000h		;5c18
	ret			;5c1a
velocimetro:		; en kilometros por hora
	ld a,(0c0f6h)		;5c1b   ; la velocidad
	ld e,a			;5c1e
	and 0f8h		;5c1f   ; la velocidad, y tres dieciseisavos mas
	rrca			;5c21
	rrca			;5c22
	rrca			;5c23
	ld c,a			;5c24
	srl c		;5c25   ; la mitad
	add a,c			;5c27
	add a,e			;5c28
	ld b,000h		;5c29
	jp nc,velocimetro_p1		;5c2b
	inc b			;5c2e   ; pasa de 256
	inc b			;5c2f
	add a,038h		;5c30
velocimetro_p1:
	sub 064h		;5c32   ; las centenas
	inc b			;5c34
	jp nc,velocimetro_p1		;5c35
	add a,064h		;5c38
	ex af,af'			;5c3a   ; lo guarda en los de repuesto
	dec b			;5c3b
	ld a,b			;5c3c
	ld de,012c8h		;5c3d
	call pinta_una_cifra		;5c40   ; A, en DE
	ld b,000h		;5c43
	ex af,af'			;5c45   ; y lo recupera
velocimetro_p2:
	sub 00ah		;5c46   ; las decenas
	inc b			;5c48
	jp nc,velocimetro_p2		;5c49
	add a,00ah		;5c4c
	ex af,af'			;5c4e   ; y lo recupera
	dec b			;5c4f
	ld a,b			;5c50
	ld de,012d0h		;5c51
	call pinta_una_cifra		;5c54   ; A, en DE
	ex af,af'			;5c57   ; y lo recupera
	ld de,012d8h		;5c58
pinta_una_cifra:		; A, en DE
	add a,a			;5c5b   ; por 8
	add a,a			;5c5c
	add a,a			;5c5d
	ld c,a			;5c5e
	ld b,000h		;5c5f
	ld hl,0a27fh		;5c61   ; las del marcador
	add hl,bc			;5c64   ; el que toca
	ld bc,00008h		;5c65
	jp 0005ch		;5c68   ; BIOS LDIRVM - Block transfers to VRAM from memory
vueltas_que_quedan:
	ld de,01610h		;5c6b
	ld a,(0c105h)		;5c6e   ; las vueltas que quedan
	jp pinta_una_cifra		;5c71   ; A, en DE
hacia_donde:		; 1, derecha; FFh, izquierda; y mira las teclas
	ld a,(0c0e9h)		;5c74   ; es la demostracion
	and a			;5c77   ; en la demostracion, sola
	jp nz,pausa_del_juego_p3		;5c78
	call 000b7h		;5c7b   ; BIOS BREAKX - Tests status of CTRL-STOP | CTRL y STOP?
	jr c,hacia_donde_p5		;5c7e
	ld a,007h		;5c80   ; la fila de ESC
	call 00141h		;5c82   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 2,a		;5c85   ; para?
	jr z,pausa_del_juego		;5c87   ; hasta que se pulse ESC otra vez
hacia_donde_p1:
	ld a,(0c125h)		;5c89   ; lo que queda para levantarse
	and a			;5c8c   ; levantandose de una caida?
	jp z,hacia_donde_p2		;5c8d
	xor a			;5c90
	ret			;5c91
hacia_donde_p2:
	call palanca		;5c92   ; cursores o cualquier mando
	sub 006h		;5c95   ; izquierda, de 6 a 8
	jp nc,hacia_donde_p3		;5c97
	inc a			;5c9a
	ret z			;5c9b
	add a,003h		;5c9c   ; derecha, de 3 a 5
	jp c,hacia_donde_p4		;5c9e
	xor a			;5ca1
	ret			;5ca2
hacia_donde_p3:
	ld a,0ffh		;5ca3   ; a la izquierda
	ret			;5ca5
hacia_donde_p4:
	ld a,001h		;5ca6   ; a la derecha
	ret			;5ca8
hacia_donde_p5:
	call quita_la_interrupcion		;5ca9   ; como estaba
	ld a,0bfh		;5cac   ; todo callado
	ld (0c12bh),a		;5cae   ; lo que suena en cada voz
	call 00090h		;5cb1   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
	ld sp,(0f300h)		;5cb4   ; y a la portada
	jp portada_otra_vez		;5cb8
pausa_del_juego:		; hasta que se pulse ESC otra vez
	call quita_la_interrupcion		;5cbb   ; como estaba
	ld a,007h		;5cbe   ; que voces suenan, y cual lleva ruido
	ld e,0bfh		;5cc0   ; todo callado
	call 00093h		;5cc2   ; BIOS WRTPSG - Writes data to PSG-register
	call 00090h		;5cc5   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
pausa_del_juego_p1:
	ld a,007h		;5cc8   ; la fila 7 del teclado
	call 00141h		;5cca   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 2,a		;5ccd   ; que la suelte
	jr z,pausa_del_juego_p1		;5ccf
pausa_del_juego_p2:
	call 000b7h		;5cd1   ; BIOS BREAKX - Tests status of CTRL-STOP
	jr c,hacia_donde_p5		;5cd4
	ld a,007h		;5cd6   ; la fila 7 del teclado
	call 00141h		;5cd8   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 2,a		;5cdb   ; que la apriete
	jr nz,pausa_del_juego_p2		;5cdd
	ld a,(0c12bh)		;5cdf   ; lo que suena en cada voz
	call pon_la_interrupcion_de_la_carrera		;5ce2   ; reloj y musica
	jp hacia_donde_p1		;5ce5
pausa_del_juego_p3:
	call cualquier_boton		;5ce8   ; gas o freno
	and a			;5ceb
	jp nz,pausa_del_juego_p4		;5cec
	push hl			;5cef
	ld hl,(0c129h)		;5cf0   ; por que trozo del circuito va
	inc hl			;5cf3   ; cuatro trozos mas alla
	inc hl			;5cf4
	inc hl			;5cf5
	inc hl			;5cf6
	ld a,(hl)			;5cf7
	pop hl			;5cf8
	add a,a			;5cf9   ; por 2
	ret z			;5cfa
	sbc a,a			;5cfb   ; hacia donde va la curva
	add a,a			;5cfc   ; por 2
	inc a			;5cfd
	ret			;5cfe
pausa_del_juego_p4:
	ld sp,(0f300h)		;5cff   ; alguien ha pulsado: a jugar
	jp empieza_una_partida		;5d03
gas:		; la barra, o el boton de cualquier mando
	ld a,000h		;5d06   ; el espacio
	call 000d8h		;5d08   ; BIOS GTTRIG - Returns current trigger status
	and a			;5d0b
	ret nz			;5d0c
	ld a,001h		;5d0d   ; el boton de la palanca 1
	call 000d8h		;5d0f   ; BIOS GTTRIG - Returns current trigger status
	and a			;5d12
	ret nz			;5d13
	ld a,002h		;5d14
	jp 000d8h		;5d16   ; BIOS GTTRIG - Returns current trigger status
freno:		; SHIFT, o el segundo boton
	ld a,006h		;5d19   ; la fila 6 del teclado
	call 00141h		;5d1b   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 2,a		;5d1e   ; GRAPH
	jp z,freno_p1		;5d20
	ld a,003h		;5d23
	call 000d8h		;5d25   ; BIOS GTTRIG - Returns current trigger status
	and a			;5d28
	ret nz			;5d29
	ld a,004h		;5d2a
	jp 000d8h		;5d2c   ; BIOS GTTRIG - Returns current trigger status
freno_p1:
	ld a,0ffh		;5d2f   ; si
	ret			;5d31
cualquier_boton:		; gas o freno
	call gas		;5d32   ; la barra, o el boton de cualquier mando
	and a			;5d35
	ret nz			;5d36
	jp freno		;5d37   ; SHIFT, o el segundo boton
palanca:		; cursores o cualquier mando
	ld a,000h		;5d3a
	call 000d5h		;5d3c   ; BIOS GTSTCK - Returns the joystick status
	and a			;5d3f
	ret nz			;5d40
	ld a,001h		;5d41
	call 000d5h		;5d43   ; BIOS GTSTCK - Returns the joystick status
	and a			;5d46
	ret nz			;5d47
	ld a,002h		;5d48
	jp 000d5h		;5d4a   ; BIOS GTSTCK - Returns the joystick status

; ----------------------------------------------------------------------
; ===== UN PASO MAS =====
; ----------------------------------------------------------------------
avanza_por_el_circuito:		; curvas, arcen y vueltas
	ld c,a			;5d4d
	ld a,(0c124h)		;5d4e   ; lo que queda de resbalar
	dec a			;5d51   ; resbala un paso menos
	jp m,avanza_por_el_circuito_p1		;5d52
	ld (0c124h),a		;5d55   ; lo que queda de resbalar
avanza_por_el_circuito_p1:
	ld a,(0c0f6h)		;5d58   ; la velocidad
	ld b,a			;5d5b
	ld a,(0c0f7h)		;5d5c   ; lo que falta para el trozo siguiente
	sub b			;5d5f   ; lo que falta para el trozo siguiente
	ld (0c0f7h),a		;5d60   ; lo que falta para el trozo siguiente
	jp c,avanza_por_el_circuito_p12		;5d63
	xor a			;5d66   ; sin chirrido
	ld (0c123h),a		;5d67   ; la rueda chirria
avanza_por_el_circuito_p2:
	ld a,(0c0ebh)		;5d6a   ; donde va la moto, de lado a lado
	add a,c			;5d6d   ; se mueve de lado
	ld (0c0ebh),a		;5d6e   ; donde va la moto, de lado a lado
	jp pe,avanza_por_el_circuito_p5		;5d71
	cp 0f8h		;5d74   ; el borde izquierdo de todo
	jp m,avanza_por_el_circuito_p4		;5d76
	cp 068h		;5d79   ; y el derecho
	jp p,avanza_por_el_circuito_p5		;5d7b
avanza_por_el_circuito_p3:
	cp 001h		;5d7e   ; fuera de la pista
	jp m,avanza_por_el_circuito_p6		;5d80
	cp 060h		;5d83   ; por cualquiera de los lados
	jp p,avanza_por_el_circuito_p6		;5d85
	xor a			;5d88
	ld (0c109h),a		;5d89   ; fuera de la pista
	ld a,(0c0e9h)		;5d8c   ; es la demostracion
	and a			;5d8f   ; juega una persona
	ret nz			;5d90
	ld a,(0c12bh)		;5d91   ; lo que suena en cada voz
	or 010h		;5d94   ; sin ruido de hierba
	jp avanza_por_el_circuito_p10		;5d96
avanza_por_el_circuito_p4:
	ld a,0f8h		;5d99
	ld (0c0ebh),a		;5d9b   ; donde va la moto, de lado a lado
	jp avanza_por_el_circuito_p3		;5d9e
avanza_por_el_circuito_p5:
	ld a,068h		;5da1
	ld (0c0ebh),a		;5da3   ; donde va la moto, de lado a lado
	jp avanza_por_el_circuito_p3		;5da6
avanza_por_el_circuito_p6:
	ld a,(0c0f6h)		;5da9   ; la velocidad
	sub 007h		;5dac   ; en la hierba frena
	jp nc,avanza_por_el_circuito_p7		;5dae
	xor a			;5db1
avanza_por_el_circuito_p7:
	ld (0c0f6h),a		;5db2   ; la velocidad
	call vueltas_segun_la_velocidad		;5db5   ; al cambiar o al frenar
	ld a,(0c109h)		;5db8   ; fuera de la pista
	and a			;5dbb
	jr nz,avanza_por_el_circuito_p8		;5dbc
	dec a			;5dbe   ; una salida mas
	ld (0c109h),a		;5dbf   ; fuera de la pista
	ld a,(0c10ah)		;5dc2   ; cuantas salidas de la pista
	add a,001h		;5dc5   ; se cuenta una vez cada vez
	daa			;5dc7   ; en decimal
	jr c,avanza_por_el_circuito_p8		;5dc8
	ld (0c10ah),a		;5dca   ; cuantas salidas de la pista
avanza_por_el_circuito_p8:
	ld a,(0c0f6h)		;5dcd   ; la velocidad
	and a			;5dd0   ; parada
	jr z,avanza_por_el_circuito_p11		;5dd1
	ld a,(0c0e9h)		;5dd3   ; es la demostracion
	add a,a			;5dd6   ; por 2
	ret c			;5dd7
	ld a,006h		;5dd8   ; periodo del ruido
	ld e,01fh		;5dda   ; el ruido de la hierba
	call 00093h		;5ddc   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,009h		;5ddf   ; volumen de la voz B
	ld e,00fh		;5de1
	call 00093h		;5de3   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0c12bh)		;5de6   ; lo que suena en cada voz
	and 0efh		;5de9   ; con la voz B
avanza_por_el_circuito_p9:
	scf			;5deb
avanza_por_el_circuito_p10:
	ld (0c12bh),a		;5dec   ; lo que suena en cada voz
	ld e,a			;5def
	ld a,007h		;5df0   ; que voces suenan, y cual lleva ruido
	jp 00093h		;5df2   ; BIOS WRTPSG - Writes data to PSG-register
avanza_por_el_circuito_p11:
	ld a,(0c12bh)		;5df5   ; lo que suena en cada voz
	or 010h		;5df8
	jp avanza_por_el_circuito_p9		;5dfa
avanza_por_el_circuito_p12:
	ld hl,(0c129h)		;5dfd   ; por que trozo del circuito va
	ld b,(hl)			;5e00   ; la curva de este trozo
	inc hl			;5e01
	ld a,(0c0e7h)		;5e02   ; donde acaba el circuito
	cp l			;5e05   ; se acaba el circuito?
	jp nz,avanza_por_el_circuito_p15		;5e06
	ld a,(0c0e8h)		;5e09   ; donde acaba el circuito
	cp h			;5e0c
	jp nz,avanza_por_el_circuito_p15		;5e0d
	ld a,(0c105h)		;5e10   ; las vueltas que quedan
	dec a			;5e13   ; una vuelta menos
	ld (0c105h),a		;5e14   ; las vueltas que quedan
	jp nz,avanza_por_el_circuito_p13		;5e17
	ld a,0ffh		;5e1a   ; era la ultima
	ld (0c126h),a		;5e1c   ; ha dado la ultima vuelta
	jp avanza_por_el_circuito_p14		;5e1f
avanza_por_el_circuito_p13:
	push bc			;5e22
	ld de,01610h		;5e23
	call pinta_una_cifra		;5e26   ; A, en DE
	pop bc			;5e29
	ld a,004h		;5e2a   ; dos pitidos
	ld (0c122h),a		;5e2c   ; los pitidos de vuelta nueva
avanza_por_el_circuito_p14:
	ld hl,0e800h		;5e2f   ; otra vez desde el principio
avanza_por_el_circuito_p15:
	ld (0c129h),hl		;5e32   ; por que trozo del circuito va
	ld hl,(0c114h)		;5e35   ; donde esta el horizonte
	ld a,b			;5e38
	add a,a			;5e39   ; el horizonte se corre
	add a,a			;5e3a
	add a,a			;5e3b
	ld e,a			;5e3c
	rla			;5e3d
	sbc a,a			;5e3e
	ld d,a			;5e3f
	xor a			;5e40
	sbc hl,de		;5e41   ; al reves que la curva
	ld (0c114h),hl		;5e43   ; donde esta el horizonte
	ld a,(0c0f6h)		;5e46   ; la velocidad
	ld d,a			;5e49   ; a que velocidad
	ld a,(0c124h)		;5e4a   ; lo que queda de resbalar
	ld e,a			;5e4d   ; y si resbala
	ld a,b			;5e4e
	and a			;5e4f
	jp m,avanza_por_el_circuito_p18		;5e50
	jp nz,avanza_por_el_circuito_p24		;5e53
avanza_por_el_circuito_p16:
	xor a			;5e56   ; sin chirrido
	ld (0c123h),a		;5e57   ; la rueda chirria
avanza_por_el_circuito_p17:
	ld a,c			;5e5a
	sub b			;5e5b   ; la curva empuja hacia fuera
	sub b			;5e5c
	sub b			;5e5d
	sub b			;5e5e
	ld c,a			;5e5f
	jp avanza_por_el_circuito_p2		;5e60
avanza_por_el_circuito_p18:
	cp 0feh		;5e63   ; que curva es
	jp z,avanza_por_el_circuito_p22		;5e65
	jp m,avanza_por_el_circuito_p23		;5e68
	ld a,e			;5e6b
	and a			;5e6c
	jp nz,avanza_por_el_circuito_p19		;5e6d
	ld a,d			;5e70
	cp 0d4h		;5e71   ; la suave: hasta 212
	jp c,avanza_por_el_circuito_p16		;5e73
avanza_por_el_circuito_p19:
	ld a,c			;5e76
	and a			;5e77   ; gira hacia dentro?
	jp p,avanza_por_el_circuito_p16		;5e78
avanza_por_el_circuito_p20:
	ld a,0ffh		;5e7b   ; chirria
	ld (0c123h),a		;5e7d   ; la rueda chirria
	ld a,d			;5e80
	sub 003h		;5e81   ; pierde velocidad
	jp nc,avanza_por_el_circuito_p21		;5e83
	xor a			;5e86
avanza_por_el_circuito_p21:
	ld (0c0f6h),a		;5e87   ; la velocidad
	push bc			;5e8a
	call vueltas_segun_la_velocidad		;5e8b   ; al cambiar o al frenar
	pop bc			;5e8e
	ld c,000h		;5e8f   ; y no gira
	jp avanza_por_el_circuito_p17		;5e91
avanza_por_el_circuito_p22:
	ld a,e			;5e94
	and a			;5e95
	jp nz,avanza_por_el_circuito_p19		;5e96
	ld a,d			;5e99
	cp 0aah		;5e9a   ; la de en medio: hasta 170
	jp c,avanza_por_el_circuito_p16		;5e9c
	jp avanza_por_el_circuito_p19		;5e9f
avanza_por_el_circuito_p23:
	ld a,e			;5ea2
	and a			;5ea3
	jp nz,avanza_por_el_circuito_p19		;5ea4
	ld a,d			;5ea7
	cp 07fh		;5ea8   ; la cerrada: hasta 127
	jp c,avanza_por_el_circuito_p16		;5eaa
	jp avanza_por_el_circuito_p19		;5ead
avanza_por_el_circuito_p24:
	cp 002h		;5eb0   ; que curva es
	jp z,avanza_por_el_circuito_p26		;5eb2
	jp p,avanza_por_el_circuito_p27		;5eb5
	ld a,e			;5eb8
	and a			;5eb9
	jp nz,avanza_por_el_circuito_p25		;5eba
	ld a,d			;5ebd
	cp 0d4h		;5ebe   ; la suave: hasta 212
	jp c,avanza_por_el_circuito_p16		;5ec0
avanza_por_el_circuito_p25:
	ld a,c			;5ec3
	dec a			;5ec4
	jp m,avanza_por_el_circuito_p16		;5ec5
	jp avanza_por_el_circuito_p20		;5ec8
avanza_por_el_circuito_p26:
	ld a,e			;5ecb
	and a			;5ecc
	jp nz,avanza_por_el_circuito_p25		;5ecd
	ld a,d			;5ed0
	cp 0aah		;5ed1   ; la de en medio: hasta 170
	jp c,avanza_por_el_circuito_p16		;5ed3
	jp avanza_por_el_circuito_p25		;5ed6
avanza_por_el_circuito_p27:
	ld a,e			;5ed9
	and a			;5eda
	jp nz,avanza_por_el_circuito_p25		;5edb
	ld a,d			;5ede
	cp 07fh		;5edf   ; la cerrada: hasta 127
	jp c,avanza_por_el_circuito_p16		;5ee1
	jp avanza_por_el_circuito_p25		;5ee4
interrupcion_de_la_carrera:		; el reloj, y una voz
	push af			;5ee7
	ld a,(0c128h)		;5ee8   ; ha acabado
	and a			;5eeb   ; ya ha acabado?
	jp nz,interrupcion_de_la_carrera_p1		;5eec
	ld a,(0c10fh)		;5eef   ; los cuadros de cada segundo
	inc a			;5ef2
	ld (0c10fh),a		;5ef3   ; los cuadros de cada segundo
	sub 03ch		;5ef6   ; sesenta cuadros
	jp nz,interrupcion_de_la_carrera_p1		;5ef8
	ld (0c10fh),a		;5efb   ; los cuadros de cada segundo
	ld a,(0c10dh)		;5efe   ; los segundos
	add a,001h		;5f01   ; un segundo
	daa			;5f03   ; en decimal
	ld (0c10dh),a		;5f04   ; los segundos
	sub 060h		;5f07   ; sesenta
	jp nz,interrupcion_de_la_carrera_p1		;5f09
	ld (0c10dh),a		;5f0c   ; los segundos
	ld a,(0c10eh)		;5f0f   ; los minutos
	add a,001h		;5f12   ; un minuto
	daa			;5f14   ; en decimal
	ld (0c10eh),a		;5f15   ; los minutos
interrupcion_de_la_carrera_p1:
	ld a,(0c142h)		;5f18   ; lo que falta para la nota
	dec a			;5f1b   ; toca?
	ld (0c142h),a		;5f1c   ; lo que falta para la nota
	jp nz,interrupcion_de_la_carrera_p4		;5f1f
	ld a,(0c141h)		;5f22   ; cada cuanto toca la musica
	ld (0c142h),a		;5f25   ; lo que falta para la nota
	push hl			;5f28
	push de			;5f29
	ld hl,0c145h		;5f2a   ; lo que le queda a la nota
	dec (hl)			;5f2d   ; aun dura la nota
	jr nz,interrupcion_de_la_carrera_p3		;5f2e
	ld de,(0c143h)		;5f30   ; la musica de la carrera
interrupcion_de_la_carrera_p2:
	ld a,(de)			;5f34
	and a			;5f35   ; el final de la musica
	jp z,interrupcion_de_la_carrera_p5		;5f36
	ld (hl),002h		;5f39   ; todas duran lo mismo
	inc de			;5f3b
	ld (0c146h),a		;5f3c   ; la nota
	ld (0c143h),de		;5f3f   ; la musica de la carrera
interrupcion_de_la_carrera_p3:
	ld a,(0c146h)		;5f43   ; la nota
	ld l,a			;5f46
	ld h,000h		;5f47
	add hl,hl			;5f49   ; los periodos van entre cuatro
	add hl,hl			;5f4a
	ld a,004h		;5f4b   ; la voz C
	ld e,l			;5f4d
	call 00093h		;5f4e   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;5f51
	ld e,h			;5f52
	call 00093h		;5f53   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00ah		;5f56   ; volumen de la voz C
	ld e,00bh		;5f58   ; volumen once
	call 00093h		;5f5a   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0c12bh)		;5f5d   ; lo que suena en cada voz
	and 0fbh		;5f60   ; que suene
	ld (0c12bh),a		;5f62   ; lo que suena en cada voz
	ld e,a			;5f65
	ld a,007h		;5f66   ; que voces suenan, y cual lleva ruido
	call 00093h		;5f68   ; BIOS WRTPSG - Writes data to PSG-register
	pop de			;5f6b
	pop hl			;5f6c
interrupcion_de_la_carrera_p4:
	pop af			;5f6d
	call 0c0d4h		;5f6e   ; el gancho que habia
	ret			;5f71
interrupcion_de_la_carrera_p5:
	ld de,0936eh		;5f72   ; desde el principio
	ld (0c143h),de		;5f75   ; la musica de la carrera
	jp interrupcion_de_la_carrera_p2		;5f79
pinta_el_reloj:		; minutos y segundos
	ld a,(0c10dh)		;5f7c   ; los segundos
	and 0f0h		;5f7f   ; las decenas de segundo
	rrca			;5f81
	rrca			;5f82
	rrca			;5f83
	rrca			;5f84
	ld de,01228h		;5f85
	call pinta_una_cifra		;5f88   ; A, en DE
	ld a,(0c10dh)		;5f8b   ; los segundos
	and 00fh		;5f8e   ; los segundos
	ld de,01230h		;5f90
	call pinta_una_cifra		;5f93   ; A, en DE
	ld a,(0c10eh)		;5f96   ; los minutos
	and 0f0h		;5f99   ; las decenas de minuto
	rrca			;5f9b
	rrca			;5f9c
	rrca			;5f9d
	rrca			;5f9e
	ld de,01210h		;5f9f
	call pinta_una_cifra		;5fa2   ; A, en DE
	ld a,(0c10eh)		;5fa5   ; los minutos
	and 00fh		;5fa8   ; los minutos
	ld de,01218h		;5faa
	jp pinta_una_cifra		;5fad   ; A, en DE

; ----------------------------------------------------------------------
; ===== LETRAS Y DIBUJOS =====
; ----------------------------------------------------------------------
suelta:		; tantas veces este, o tantos tal cual
	ld b,(hl)			;5fb0
	inc hl			;5fb1
	rlc b		;5fb2   ; cero, el final
	ret z			;5fb4
	jr c,suelta_p2		;5fb5
	srl b		;5fb7   ; cuantas veces
	ld a,(hl)			;5fb9
	inc hl			;5fba
suelta_p1:
	ld (de),a			;5fbb   ; el mismo
	inc de			;5fbc
	djnz suelta_p1		;5fbd
	jp suelta		;5fbf   ; tantas veces este, o tantos tal cual
suelta_p2:
	srl b		;5fc2   ; cuantos tal cual
	ld c,b			;5fc4
	ld b,000h		;5fc5
	ldir		;5fc7
	jp suelta		;5fc9   ; tantas veces este, o tantos tal cual
manda_por_columnas:		; de ocho en ocho puntos
	ld a,(hl)			;5fcc
	inc hl			;5fcd
	ex de,hl			;5fce
	call 0004dh		;5fcf   ; BIOS WRTVRM - Writes data in VRAM
	ex de,hl			;5fd2
	inc e			;5fd3
	ld a,e			;5fd4
	and 007h		;5fd5   ; ocho lineas
	jp nz,manda_por_columnas		;5fd7   ; de ocho en ocho puntos
	ld a,e			;5fda
	sub 008h		;5fdb   ; vuelve arriba
	ld e,a			;5fdd
	inc d			;5fde
	ld a,d			;5fdf
	and 007h		;5fe0   ; ocho filas
	jp nz,manda_por_columnas		;5fe2   ; de ocho en ocho puntos
	ld a,d			;5fe5
	sub 008h		;5fe6
	ld d,a			;5fe8
	ld a,e			;5fe9
	add a,008h		;5fea   ; la columna siguiente
	ld e,a			;5fec
	jp nc,manda_por_columnas		;5fed   ; de ocho en ocho puntos
	ret			;5ff0
escribe:		; hasta un cero
	ld a,(hl)			;5ff1
	inc hl			;5ff2
	and a			;5ff3   ; el final
	ret z			;5ff4
	push hl			;5ff5
	push de			;5ff6
	call escribe_una_letra		;5ff7   ; A, en DE
	pop de			;5ffa
	ld hl,00008h		;5ffb   ; la letra siguiente
	add hl,de			;5ffe
	ex de,hl			;5fff
	pop hl			;6000
	jp escribe		;6001   ; hasta un cero
escribe_una_letra:		; A, en DE
	ld l,a			;6004
	ld h,000h		;6005
	add hl,hl			;6007   ; ocho bytes cada una
	add hl,hl			;6008
	add hl,hl			;6009
	ld bc,0a0ffh		;600a   ; las letras
	add hl,bc			;600d
	ld bc,00008h		;600e
	jp 0005ch		;6011   ; BIOS LDIRVM - Block transfers to VRAM from memory
pitido_corto:		; al escribir
	xor a			;6014
	ld e,04bh		;6015   ; agudo
	call 00093h		;6017   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;601a
	ld e,000h		;601b
	call 00093h		;601d   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,008h		;6020   ; volumen de la voz A
	ld e,010h		;6022   ; que se apague solo
	call 00093h		;6024   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00bh		;6027
	ld e,064h		;6029   ; lo que tarda
	call 00093h		;602b   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;602e
	ld e,001h		;602f
	call 00093h		;6031   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;6034
	ld e,000h		;6035
	call 00093h		;6037   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0c12bh)		;603a   ; lo que suena en cada voz
	and 0feh		;603d   ; con la voz A
	ld (0c12bh),a		;603f   ; lo que suena en cada voz
	ld e,a			;6042
	ld a,007h		;6043   ; que voces suenan, y cual lleva ruido
	jp 00093h		;6045   ; BIOS WRTPSG - Writes data to PSG-register
escribe_los_puntos:		; cinco cifras; la ultima, siempre un cero
	xor a			;6048   ; sin los ceros de delante
	ld (0c134h),a		;6049   ; de uso vario
	ld a,h			;604c
	and 0f0h		;604d   ; una cifra
	rrca			;604f
	rrca			;6050
	rrca			;6051
	rrca			;6052
	call escribe_una_cifra		;6053   ; los ceros de delante, no
	ld a,h			;6056
	and 00fh		;6057   ; otra
	call escribe_una_cifra		;6059   ; los ceros de delante, no
	ld a,l			;605c
	and 0f0h		;605d
	rrca			;605f
	rrca			;6060
	rrca			;6061
	rrca			;6062
	call escribe_una_cifra		;6063   ; los ceros de delante, no
	ld a,l			;6066
	and 00fh		;6067
	call escribe_una_cifra		;6069   ; los ceros de delante, no
	xor a			;606c
	call escribe_una_cifra		;606d   ; los ceros de delante, no
	ld a,026h		;6070   ; el cero de regalo
	jp escribe_una_letra		;6072   ; A, en DE
escribe_una_cifra:		; los ceros de delante, no
	and a			;6075
	jp z,escribe_una_cifra_p3		;6076
	ex af,af'			;6079   ; lo guarda en los de repuesto
	ld a,0ffh		;607a   ; ya ha salido una
	ld (0c134h),a		;607c   ; de uso vario
	ex af,af'			;607f   ; y lo recupera
escribe_una_cifra_p1:
	push de			;6080
	push hl			;6081
	add a,026h		;6082   ; las cifras, desde la 26h
	call escribe_una_letra		;6084   ; A, en DE
	pop hl			;6087
	pop de			;6088
escribe_una_cifra_p2:
	ld a,e			;6089
	add a,008h		;608a   ; la columna siguiente
	ld e,a			;608c
	ret			;608d
escribe_una_cifra_p3:
	ld b,a			;608e
	ld a,(0c134h)		;608f   ; de uso vario
	and a			;6092
	ld a,b			;6093
	jp nz,escribe_una_cifra_p1		;6094
	jp escribe_una_cifra_p2		;6097
escribe_un_tiempo:		; minutos y segundos
	ld a,0ffh		;609a   ; con todos los ceros
	ld (0c134h),a		;609c   ; de uso vario
	ld a,h			;609f
	and 0f0h		;60a0   ; una cifra
	rrca			;60a2
	rrca			;60a3
	rrca			;60a4
	rrca			;60a5
	call escribe_una_cifra		;60a6   ; los ceros de delante, no
	ld a,h			;60a9
	and 00fh		;60aa
	call escribe_una_cifra		;60ac   ; los ceros de delante, no
	ld a,020h		;60af   ; dos puntos
	push de			;60b1
	push hl			;60b2
	call escribe_una_letra		;60b3   ; A, en DE
	pop hl			;60b6
	pop de			;60b7
	ld a,e			;60b8
	add a,008h		;60b9
	ld e,a			;60bb
	ld a,l			;60bc
	and 0f0h		;60bd
	rrca			;60bf
	rrca			;60c0
	rrca			;60c1
	rrca			;60c2
	call escribe_una_cifra		;60c3   ; los ceros de delante, no
	ld a,l			;60c6
	and 00fh		;60c7
	jp escribe_una_cifra		;60c9   ; los ceros de delante, no

; ----------------------------------------------------------------------
; ===== LO QUE HAY EN LA PISTA, EN RECTO =====
; ----------------------------------------------------------------------
cartel_en_recto:		; a un lado o al otro
	call distancia_a_la_pantalla		;60cc   ; a que distancia esta en la pantalla
	ld a,b			;60cf
	and a			;60d0
	jp m,esconde_el_sprite		;60d1
	cp 004h		;60d4   ; ocho tamanos
	jp nc,cartel_en_recto_p1		;60d6
	inc a			;60d9
cartel_en_recto_p1:
	and 0feh		;60da   ; de dos en dos
	ld d,a			;60dc
	ld e,004h		;60dd   ; lo que se mete hacia dentro
	jr z,cartel_en_recto_p3		;60df
cartel_en_recto_p2:
	sla e		;60e1   ; el doble por tamano
	sub 002h		;60e3
	jp nz,cartel_en_recto_p2		;60e5
cartel_en_recto_p3:
	ex af,af'			;60e8   ; lo guarda en los de repuesto
	jp c,cartel_en_recto_p6		;60e9   ; el de la izquierda
	ex af,af'			;60ec   ; y lo recupera
	ld a,c			;60ed
	add a,a			;60ee   ; la linea, por dos
	add a,000h		;60ef
	ld l,a			;60f1
	ld h,0c3h		;60f2   ; donde esta el borde derecho
	ld a,080h		;60f4
	sub b			;60f6
	add a,(hl)			;60f7
	ld b,a			;60f8
	inc l			;60f9
	ld a,(hl)			;60fa
	adc a,000h		;60fb   ; fuera de la pantalla?
	jp nz,esconde_el_sprite		;60fd
	ld hl,03820h		;6100   ; el dibujo del de la derecha
	push hl			;6103
	ld hl,0a36fh		;6104   ; un arbusto
	ld a,(0c0f2h)		;6107   ; el color de los arbustos
	ld (0c0f1h),a		;610a   ; el color del cartel
	ld a,(0c0f0h)		;610d   ; a la derecha, una flecha
	and a			;6110   ; se acerca una curva?
	jp z,cartel_en_recto_p4		;6111
	ld hl,0a46fh		;6114   ; una flecha
	ld a,(0c0f3h)		;6117   ; el color de las flechas
	ld (0c0f1h),a		;611a   ; el color del cartel
cartel_en_recto_p4:
	push hl			;611d
cartel_en_recto_p5:
	ex af,af'			;611e   ; y lo recupera
	ld l,a			;611f
	ld h,01bh		;6120   ; los sprites
	ld a,c			;6122
	add a,03fh		;6123   ; su fila
	sub e			;6125
	call 0004dh		;6126   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;6129
	ld a,b			;612a
	call 0004dh		;612b   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;612e
	inc l			;612f
	call 0004ah		;6130   ; BIOS RDVRM - Reads the content of VRAM
	and 080h		;6133   ; el bit que lo corre 32 puntos
	ld b,a			;6135
	ld a,(0c0f1h)		;6136   ; el color del cartel
	or b			;6139
	call 0004dh		;613a   ; BIOS WRTVRM - Writes data in VRAM
	ld a,d			;613d
	add a,a			;613e   ; 32 bytes por tamano
	add a,a			;613f
	add a,a			;6140
	add a,a			;6141
	ld c,a			;6142
	ld b,000h		;6143
	pop hl			;6145
	add hl,bc			;6146
	pop de			;6147
	ld bc,00020h		;6148   ; 32 bytes
	jp 0005ch		;614b   ; BIOS LDIRVM - Block transfers to VRAM from memory
cartel_en_recto_p6:
	ex af,af'			;614e   ; y lo recupera
	ld a,c			;614f
	add a,a			;6150   ; por 2
	add a,080h		;6151   ; el borde izquierdo
	ld l,a			;6153
	ld h,0c3h		;6154
	ld a,080h		;6156
	add a,b			;6158
	add a,(hl)			;6159
	ld b,a			;615a
	inc l			;615b
	ld a,(hl)			;615c
	adc a,000h		;615d   ; fuera de la pantalla?
	jp nz,esconde_el_sprite		;615f
	ld hl,03840h		;6162   ; el dibujo del de la izquierda
	push hl			;6165
	ld hl,0a2efh		;6166   ; un arbusto
	ld a,(0c0f2h)		;6169   ; el color de los arbustos
	ld (0c0f1h),a		;616c   ; el color del cartel
	ld a,(0c0efh)		;616f   ; a la izquierda, una flecha
	and a			;6172   ; se acerca una curva?
	jp z,cartel_en_recto_p4		;6173
	ld hl,0a3efh		;6176   ; una flecha
	ld a,(0c0f3h)		;6179   ; el color de las flechas
	ld (0c0f1h),a		;617c   ; el color del cartel
	jp cartel_en_recto_p4		;617f
esconde_el_sprite:
	ex af,af'			;6182   ; y lo recupera
	ld l,a			;6183
	ld h,01bh		;6184
	ld a,0d1h		;6186   ; fuera de la pantalla
	jp 0004dh		;6188   ; BIOS WRTVRM - Writes data in VRAM
horizonte_en_recto:		; una montana, una ciudad o una nube
	ex af,af'			;618b   ; y lo recupera
	ld l,a			;618c
	ld h,01bh		;618d
	ld a,(0c117h)		;618f   ; si hay montana, ciudad o nube
	dec a			;6192   ; cual de los tres
	jp m,horizonte_en_recto_p1		;6193
	ld a,01fh		;6196   ; a esa altura
horizonte_en_recto_p1:
	call 0004dh		;6198   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;619b
	ex af,af'			;619c   ; y lo recupera
	sub 010h		;619d   ; con el truco de los 32 puntos
	ld d,a			;619f
	rra			;61a0   ; entre 2
	and 080h		;61a1
	ld e,a			;61a3
	ld a,d			;61a4
	jp z,horizonte_en_recto_p2		;61a5
	add a,020h		;61a8   ; su sitio de verdad
horizonte_en_recto_p2:
	call 0004dh		;61aa   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;61ad
	inc l			;61ae
	ld a,(0c116h)		;61af   ; el color del horizonte
	or e			;61b2   ; su color, y el bit
	call 0004dh		;61b3   ; BIOS WRTVRM - Writes data in VRAM
	ld de,03860h		;61b6
	ld bc,00020h		;61b9   ; 32 bytes
	ld a,(0c117h)		;61bc   ; si hay montana, ciudad o nube
	cp 001h		;61bf   ; una montana?
	jp z,horizonte_en_recto_p3		;61c1
	jp c,horizonte_en_recto_p4		;61c4
	ld hl,0a6afh		;61c7   ; una ciudad
	jp 0005ch		;61ca   ; BIOS LDIRVM - Block transfers to VRAM from memory
horizonte_en_recto_p3:
	ld hl,0a5cfh		;61cd   ; la montana
	jp 0005ch		;61d0   ; BIOS LDIRVM - Block transfers to VRAM from memory
horizonte_en_recto_p4:
	ld hl,0a72fh		;61d3   ; una nube
	jp 0005ch		;61d6   ; BIOS LDIRVM - Block transfers to VRAM from memory
aceite_en_recto:		; una mancha en la pista
	call distancia_a_la_pantalla		;61d9   ; a que distancia esta en la pantalla
	ld a,b			;61dc
	and a			;61dd
	jp m,esconde_el_sprite		;61de
	ld a,c			;61e1
	add a,a			;61e2   ; por 2
	add a,000h		;61e3
	ld l,a			;61e5
	ld h,0c3h		;61e6   ; el borde de la pista
	ld a,c			;61e8
	add a,080h		;61e9
	ld e,a			;61eb
	ld d,0c0h		;61ec   ; y lo que esta metido
	ld a,(de)			;61ee
	add a,(hl)			;61ef
	ld d,a			;61f0
	inc l			;61f1
	ld a,(hl)			;61f2
	adc a,000h		;61f3   ; fuera de la pantalla?
	ld e,a			;61f5
	ld a,d			;61f6
	add a,080h		;61f7
	ld d,a			;61f9
	ld a,e			;61fa
	adc a,000h		;61fb
	jp nz,esconde_el_sprite		;61fd
aceite_en_recto_p1:
	ld a,b			;6200
	cp 004h		;6201   ; ocho tamanos
	jp nc,aceite_en_recto_p2		;6203
	inc a			;6206
aceite_en_recto_p2:
	and 0feh		;6207   ; de dos en dos
	ld e,a			;6209
	ex af,af'			;620a   ; lo guarda en los de repuesto
	ld l,a			;620b
	ld h,01bh		;620c   ; los sprites
	ld a,c			;620e
	add a,01fh		;620f   ; su fila
	call 0004dh		;6211   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;6214
	ld a,d			;6215
	sub 010h		;6216
	jp nc,aceite_en_recto_p3		;6218
	add a,020h		;621b   ; su sitio de verdad
aceite_en_recto_p3:
	call 0004dh		;621d   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;6220
	inc l			;6221
	ld a,d			;6222
	sub 010h		;6223
	rra			;6225   ; entre 2
	and 080h		;6226   ; el bit que lo corre 32 puntos
	ld b,a			;6228
	ld a,(0c119h)		;6229   ; el color del aceite
	or b			;622c
	call 0004dh		;622d   ; BIOS WRTVRM - Writes data in VRAM
	ld l,e			;6230
	ld h,000h		;6231
	add hl,hl			;6233   ; 32 bytes por tamano
	add hl,hl			;6234
	add hl,hl			;6235
	add hl,hl			;6236
	ld de,0a4efh		;6237   ; las manchas
	add hl,de			;623a
	ld de,03880h		;623b
	ld bc,00020h		;623e   ; 32 bytes
	jp 0005ch		;6241   ; BIOS LDIRVM - Block transfers to VRAM from memory
rival_en_recto:		; otra moto
	call distancia_a_la_pantalla		;6244   ; a que distancia esta en la pantalla
	ld a,b			;6247
	and a			;6248
	jp m,esconde_al_rival		;6249   ; sus cuatro sprites
	ld a,c			;624c
	add a,a			;624d   ; por 2
	add a,000h		;624e
	ld l,a			;6250
	ld h,0c3h		;6251   ; el borde de la pista
	ld a,c			;6253
	add a,080h		;6254
	ld e,a			;6256
	ld d,0c0h		;6257   ; y lo que esta metido
	ld a,(de)			;6259
	add a,(hl)			;625a
	ld d,a			;625b
	inc l			;625c
	ld a,(hl)			;625d
	adc a,000h		;625e   ; fuera de la pantalla?
	ld e,a			;6260
	ld a,d			;6261
	add a,080h		;6262
	ld d,a			;6264
	ld a,e			;6265
	adc a,000h		;6266
	jp nz,esconde_al_rival		;6268   ; sus cuatro sprites
	ld e,000h		;626b   ; sin inclinar
pinta_al_rival:		; de hasta ocho sprites, segun lo cerca
	ld a,007h		;626d   ; cuanto mas lejos,
	sub b			;626f
	exx			;6270
	ld hl,(0c129h)		;6271   ; por que trozo del circuito va
	ld d,000h		;6274   ; A, en DE
	ld e,a			;6276
	add hl,de			;6277   ; mas adelante en el circuito
	ld a,(hl)			;6278
	and a			;6279   ; la curva que lleva el
	jp m,pinta_al_rival_p1		;627a
	inc a			;627d
pinta_al_rival_p1:
	srl a		;627e   ; su inclinacion
	exx			;6280
	add a,e			;6281   ; y la nuestra
	cp 0feh		;6282   ; como mucho, dos
	jp p,pinta_al_rival_p2		;6284
	ld a,0feh		;6287
pinta_al_rival_p2:
	cp 003h		;6289   ; a cada lado
	jp m,pinta_al_rival_p3		;628b
	ld a,002h		;628e
pinta_al_rival_p3:
	add a,002h		;6290   ; cinco inclinaciones
	exx			;6292
	ld e,a			;6293
	exx			;6294
	ld a,d			;6295
	sub 010h		;6296
	rra			;6298   ; entre 2
	and 080h		;6299   ; el bit que lo corre 32 puntos
	ld e,a			;629b
	ex af,af'			;629c   ; lo guarda en los de repuesto
	ld l,a			;629d
	ld h,01bh		;629e
	ld a,b			;62a0
	exx			;62a1
	ld d,a			;62a2
	exx			;62a3
	and a			;62a4
	jp z,esconde_al_rival_p2		;62a5
	cp 002h		;62a8   ; lejos: un solo sprite
	jp c,pinta_al_rival_p12		;62aa
	add a,002h		;62ad
	rra			;62af   ; entre 2
	cp 003h		;62b0   ; a media distancia: dos colores
	jp c,pinta_al_rival_p12		;62b2
	jp nz,pinta_al_rival_p17		;62b5
	exx			;62b8
	ld hl,0aa6fh		;62b9   ; cerca: cuatro sprites
	ld bc,00080h		;62bc   ; por inclinacion
	ld a,e			;62bf
	and a			;62c0
	jp z,pinta_al_rival_p5		;62c1
pinta_al_rival_p4:
	add hl,bc			;62c4
	dec a			;62c5   ; la siguiente
	jp nz,pinta_al_rival_p4		;62c6
pinta_al_rival_p5:
	exx			;62c9
pinta_al_rival_p6:
	ld a,c			;62ca
	dec a			;62cb   ; su fila
	exx			;62cc
	add a,d			;62cd
	exx			;62ce
	call 0004dh		;62cf   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;62d2
	ld a,d			;62d3
	sub 010h		;62d4
	jp nc,pinta_al_rival_p7		;62d6
	add a,020h		;62d9   ; su sitio de verdad
pinta_al_rival_p7:
	call 0004dh		;62db   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;62de
	inc l			;62df
	ld a,001h		;62e0   ; el negro de debajo
	or e			;62e2
	call 0004dh		;62e3   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;62e6
	ld a,c			;62e7
	dec a			;62e8
	exx			;62e9
	add a,d			;62ea
	exx			;62eb
	call 0004dh		;62ec   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;62ef
	ld a,d			;62f0
	sub 010h		;62f1
	jp nc,pinta_al_rival_p8		;62f3
	add a,020h		;62f6   ; su sitio de verdad
pinta_al_rival_p8:
	call 0004dh		;62f8   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;62fb
	inc l			;62fc
	ld a,(0c11eh)		;62fd   ; el color del rival
	or e			;6300   ; y encima, su color
	call 0004dh		;6301   ; BIOS WRTVRM - Writes data in VRAM
pinta_al_rival_p9:
	inc l			;6304
	ld a,c			;6305
	add a,01fh		;6306   ; la mitad de abajo
	exx			;6308
	add a,d			;6309
	exx			;630a
	call 0004dh		;630b   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;630e
	ld a,d			;630f
	sub 010h		;6310
	jp nc,pinta_al_rival_p10		;6312
	add a,020h		;6315   ; su sitio de verdad
pinta_al_rival_p10:
	call 0004dh		;6317   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;631a
	inc l			;631b
	ld a,001h		;631c   ; el negro de debajo
	or e			;631e
	call 0004dh		;631f   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;6322
	ld a,c			;6323
	add a,01fh		;6324   ; la mitad de abajo
	exx			;6326
	add a,d			;6327
	exx			;6328
	call 0004dh		;6329   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;632c
	ld a,d			;632d
	sub 010h		;632e
	jp nc,pinta_al_rival_p11		;6330
	add a,020h		;6333   ; su sitio de verdad
pinta_al_rival_p11:
	call 0004dh		;6335   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;6338
	inc l			;6339
	ld a,(0c11eh)		;633a   ; el color del rival
	or e			;633d
	call 0004dh		;633e   ; BIOS WRTVRM - Writes data in VRAM
	exx			;6341
	ld de,03880h		;6342   ; sus dibujos
	jp 0005ch		;6345   ; BIOS LDIRVM - Block transfers to VRAM from memory
pinta_al_rival_p12:
	exx			;6348
	ld hl,0a7efh		;6349   ; los de media distancia
	ld bc,00140h		;634c   ; por tamano
	dec a			;634f
	jp z,pinta_al_rival_p14		;6350
pinta_al_rival_p13:
	add hl,bc			;6353
	dec a			;6354   ; el siguiente
	jp nz,pinta_al_rival_p13		;6355
pinta_al_rival_p14:
	ld bc,00040h		;6358   ; por inclinacion
	add a,e			;635b
	jp z,pinta_al_rival_p16		;635c
pinta_al_rival_p15:
	add hl,bc			;635f
	dec a			;6360   ; la siguiente
	jp nz,pinta_al_rival_p15		;6361
pinta_al_rival_p16:
	exx			;6364
	ld a,0d1h		;6365   ; los que sobran, fuera
	call 0004dh		;6367   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;636a
	inc l			;636b
	inc l			;636c
	inc l			;636d
	ld a,0d1h		;636e   ; fuera de la pantalla
	call 0004dh		;6370   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;6373
	inc l			;6374
	inc l			;6375
	jp pinta_al_rival_p9		;6376
pinta_al_rival_p17:
	exx			;6379
	ld hl,0acefh		;637a   ; muy cerca
	ld bc,00080h		;637d   ; por inclinacion
	ld a,e			;6380
	and a			;6381
	jp z,pinta_al_rival_p19		;6382
pinta_al_rival_p18:
	add hl,bc			;6385
	dec a			;6386   ; la siguiente
	jp nz,pinta_al_rival_p18		;6387
pinta_al_rival_p19:
	ld a,e			;638a
	exx			;638b
	and a			;638c
	jp z,pinta_al_rival_p20		;638d
	cp 004h		;6390   ; las de los extremos son mas anchas
	jp nz,pinta_al_rival_p6		;6392
	ld a,c			;6395
	add a,00fh		;6396
	exx			;6398
	add a,d			;6399
	exx			;639a
	call 0004dh		;639b   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;639e
	ld a,d			;639f
	call 0004dh		;63a0   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;63a3
	inc l			;63a4
	ld a,001h		;63a5   ; el negro de debajo
	or e			;63a7
	call 0004dh		;63a8   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;63ab
	ld a,c			;63ac
	add a,00fh		;63ad
	exx			;63af
	add a,d			;63b0
	exx			;63b1
	call 0004dh		;63b2   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;63b5
	ld a,d			;63b6
	jp pinta_al_rival_p8		;63b7
pinta_al_rival_p20:
	ld a,c			;63ba
	add a,00fh		;63bb
	exx			;63bd
	add a,d			;63be
	exx			;63bf
	call 0004dh		;63c0   ; BIOS WRTVRM - Writes data in VRAM
	push de			;63c3
	ld a,d			;63c4
	sub 020h		;63c5   ; el lado de al lado
	rra			;63c7   ; entre 2
	and 080h		;63c8
	ld e,a			;63ca
	inc l			;63cb
	ld a,d			;63cc
	sub 020h		;63cd
	jp nc,pinta_al_rival_p21		;63cf
	add a,020h		;63d2
pinta_al_rival_p21:
	call 0004dh		;63d4   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;63d7
	inc l			;63d8
	ld a,001h		;63d9   ; el negro de debajo
	or e			;63db
	call 0004dh		;63dc   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;63df
	ld a,c			;63e0
	add a,00fh		;63e1
	exx			;63e3
	add a,d			;63e4
	exx			;63e5
	call 0004dh		;63e6   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;63e9
	ld a,d			;63ea
	sub 020h		;63eb
	jp nc,pinta_al_rival_p22		;63ed
	add a,020h		;63f0
pinta_al_rival_p22:
	call 0004dh		;63f2   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;63f5
	inc l			;63f6
	ld a,(0c11eh)		;63f7   ; el color del rival
	or e			;63fa
	pop de			;63fb
	call 0004dh		;63fc   ; BIOS WRTVRM - Writes data in VRAM
	jp pinta_al_rival_p9		;63ff
esconde_al_rival:		; sus cuatro sprites
	ex af,af'			;6402   ; lo guarda en los de repuesto
	ld l,a			;6403
	ld h,01bh		;6404
	ld bc,004d1h		;6406   ; cuatro, fuera
	ld de,00004h		;6409   ; cuatro bytes cada uno
esconde_al_rival_p1:
	ld a,c			;640c
	call 0004dh		;640d   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;6410
	djnz esconde_al_rival_p1		;6411
	ret			;6413
esconde_al_rival_p2:
	exx			;6414
	ld hl,0a74fh		;6415   ; lejisimos: un punto negro
	ld bc,00020h		;6418   ; por inclinacion
	ld a,e			;641b
	and a			;641c
	jr z,esconde_al_rival_p4		;641d
esconde_al_rival_p3:
	add hl,bc			;641f
	dec a			;6420
	jp nz,esconde_al_rival_p3		;6421
esconde_al_rival_p4:
	exx			;6424
	ld b,004h		;6425   ; 4 veces
esconde_al_rival_p5:
	ld a,0d1h		;6427   ; fuera de la pantalla
	call 0004dh		;6429   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;642c
	inc l			;642d
	inc l			;642e
	inc l			;642f
	djnz esconde_al_rival_p5		;6430
	ld a,l			;6432
	sub 008h		;6433
	ld l,a			;6435
	ld a,c			;6436
	add a,01fh		;6437
	exx			;6439
	add a,d			;643a
	exx			;643b
	call 0004dh		;643c   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;643f
	ld a,d			;6440
	sub 010h		;6441
	jp nc,esconde_al_rival_p6		;6443
	add a,020h		;6446   ; su sitio de verdad
esconde_al_rival_p6:
	call 0004dh		;6448   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;644b
	inc l			;644c
	ld a,001h		;644d
	or e			;644f
	call 0004dh		;6450   ; BIOS WRTVRM - Writes data in VRAM
	exx			;6453
	ld de,03880h		;6454
	jp 0005ch		;6457   ; BIOS LDIRVM - Block transfers to VRAM from memory

; ----------------------------------------------------------------------
; ===== QUE SE ACERCA =====
; ----------------------------------------------------------------------
mueve_los_carteles:		; y mira si se ha chocado con uno
	push hl			;645a
	ld a,(0c0f4h)		;645b   ; ha dado en el cartel de la derecha
	and a			;645e   ; ha dado en el derecho?
	jp nz,curva_que_viene_p3		;645f
	ld a,(0c0f5h)		;6462   ; ha dado en el cartel de la izquierda
	and a			;6465   ; y en el izquierdo?
	jp nz,curva_que_viene_p4		;6466
	ld a,(0c0f6h)		;6469   ; la velocidad
	and a			;646c   ; parada
	jr z,mueve_los_carteles_p1		;646d
	and 0f8h		;646f   ; mas deprisa, mas cerca
	rrca			;6471
	rrca			;6472
	inc a			;6473
mueve_los_carteles_p1:
	ld b,a			;6474
mueve_los_carteles_p2:
	push bc			;6475
	ld de,00000h		;6476
	ld (0c0f4h),de		;6479   ; ha dado en el cartel de la derecha
	ld a,050h		;647d   ; el sprite del derecho
	scf			;647f
	ex af,af'			;6480   ; lo guarda en los de repuesto
	ld a,(0c0ech)		;6481   ; el cartel de la derecha: a que distancia
	add a,b			;6484   ; se acerca
	ld (0c0ech),a		;6485   ; el cartel de la derecha: a que distancia
	jp nc,mueve_los_carteles_p11		;6488
	ld a,(0c0ebh)		;648b   ; donde va la moto, de lado a lado
	cp 068h		;648e   ; esta la moto en ese borde?
	ld a,0ffh		;6490
	jp nz,mueve_los_carteles_p3		;6492
	ld (0c0f4h),a		;6495   ; ha dado en el cartel de la derecha
mueve_los_carteles_p3:
	ld de,mueve_los_carteles_p4		;6498
	push de			;649b   ; a donde volver
	jp (hl)			;649c
mueve_los_carteles_p4:
	call curva_que_viene		;649d   ; la suma de ocho trozos
	ld (0c0eeh),a		;64a0   ; la curva que viene
	cp 0f9h		;64a3   ; una curva fuerte a la izquierda?
	ld a,000h		;64a5
	jp p,mueve_los_carteles_p5		;64a7
	ld a,0ffh		;64aa   ; FFh: si
mueve_los_carteles_p5:
	ld (0c0efh),a		;64ac   ; el siguiente, una flecha
mueve_los_carteles_p6:
	ld a,054h		;64af   ; el sprite del izquierdo
	and a			;64b1
	ex af,af'			;64b2   ; y lo recupera
	pop bc			;64b3
	ld a,(0c0edh)		;64b4   ; el cartel de la izquierda: a que distancia
	add a,b			;64b7   ; se acerca
	ld (0c0edh),a		;64b8   ; el cartel de la izquierda: a que distancia
	jp nc,mueve_los_carteles_p12		;64bb
	ld a,(0c0ebh)		;64be   ; donde va la moto, de lado a lado
	cp 0f8h		;64c1   ; esta la moto en ese borde?
	ld a,0ffh		;64c3
	jp nz,mueve_los_carteles_p7		;64c5
	ld (0c0f5h),a		;64c8   ; ha dado en el cartel de la izquierda
mueve_los_carteles_p7:
	pop hl			;64cb
	ld de,mueve_los_carteles_p8		;64cc
	push de			;64cf
	jp (hl)			;64d0
mueve_los_carteles_p8:
	ld a,(0c0eeh)		;64d1   ; la curva que viene
	cp 008h		;64d4   ; una curva fuerte a la derecha?
	ld a,000h		;64d6
	jp m,mueve_los_carteles_p9		;64d8
	ld a,0ffh		;64db   ; FFh: si
mueve_los_carteles_p9:
	ld (0c0f0h),a		;64dd   ; el siguiente, una flecha
mueve_los_carteles_p10:
	ld hl,(0c0f4h)		;64e0   ; ha dado en el cartel de la derecha
	ld a,h			;64e3
	or l			;64e4   ; ha chocado con alguno?
	ret z			;64e5
	jp se_cae		;64e6   ; con un cartel o con otra moto
mueve_los_carteles_p11:
	ld de,mueve_los_carteles_p6		;64e9
	push de			;64ec
	jp (hl)			;64ed
mueve_los_carteles_p12:
	pop hl			;64ee
	ld de,mueve_los_carteles_p10		;64ef
	push de			;64f2
	jp (hl)			;64f3
curva_que_viene:		; la suma de ocho trozos
	ld hl,(0c129h)		;64f4   ; por que trozo del circuito va
	ld de,00010h		;64f7   ; dieciseis mas alla
	add hl,de			;64fa
	ld de,(0c0e7h)		;64fb   ; donde acaba el circuito
	sbc hl,de		;64ff
	jp c,curva_que_viene_p1		;6501
	ld de,0e800h		;6504   ; da la vuelta al circuito
curva_que_viene_p1:
	add hl,de			;6507
	xor a			;6508
	ld b,008h		;6509   ; ocho trozos
curva_que_viene_p2:
	add a,(hl)			;650b   ; los suma
	inc hl			;650c
	djnz curva_que_viene_p2		;650d
	ret			;650f
curva_que_viene_p3:
	ld a,0ffh		;6510   ; el derecho, delante
	ld (0c0ech),a		;6512   ; el cartel de la derecha: a que distancia
	ld a,07fh		;6515   ; y el otro, a medio camino
	ld (0c0edh),a		;6517   ; el cartel de la izquierda: a que distancia
	ld b,000h		;651a
	jp mueve_los_carteles_p2		;651c
curva_que_viene_p4:
	ld a,07fh		;651f   ; el derecho, a medio camino
	ld (0c0ech),a		;6521   ; el cartel de la derecha: a que distancia
	ld a,0ffh		;6524   ; y el otro, delante
	ld (0c0edh),a		;6526   ; el cartel de la izquierda: a que distancia
	ld b,000h		;6529
	jp mueve_los_carteles_p2		;652b
distancia_a_la_pantalla:		; B, el tamano; C, la linea
	ld b,0feh		;652e   ; aun no se ve
	ld hl,0916ch		;6530   ; los tramos, cada vez mas cortos
distancia_a_la_pantalla_p1:
	sub (hl)			;6533   ; en que tramo esta
	inc l			;6534
	inc b			;6535
	jp nc,distancia_a_la_pantalla_p1		;6536
	ret m			;6539
	jp z,distancia_a_la_pantalla_p5		;653a
	dec l			;653d
	add a,(hl)			;653e
	ld d,a			;653f
	ld a,b			;6540
	add a,a			;6541   ; ocho lineas por tramo
	add a,a			;6542
	add a,a			;6543
	dec a			;6544
	ld c,a			;6545
	ld a,(hl)			;6546
	cp 030h		;6547   ; los largos, entre ocho
	jr c,distancia_a_la_pantalla_p4		;6549
	rrca			;654b
distancia_a_la_pantalla_p2:
	rrca			;654c
	rrca			;654d
	ld e,a			;654e
	ld a,d			;654f
distancia_a_la_pantalla_p3:
	sub e			;6550   ; y en que linea
	inc c			;6551
	jp nc,distancia_a_la_pantalla_p3		;6552
	ret			;6555
distancia_a_la_pantalla_p4:
	rrca			;6556
	ld e,a			;6557
	ld a,d			;6558
	add a,a			;6559   ; por 4
	add a,a			;655a
	jp distancia_a_la_pantalla_p3		;655b
distancia_a_la_pantalla_p5:
	dec l			;655e
	add a,(hl)			;655f   ; justo en el limite
	ld d,a			;6560
	ld c,003h		;6561   ; la ultima linea del tramo
	ld a,(hl)			;6563
	jp distancia_a_la_pantalla_p2		;6564
mueve_el_horizonte:		; segun las curvas
	ld a,070h		;6567   ; su sprite
	ex af,af'			;6569   ; lo guarda en los de repuesto
	ld a,(0c115h)		;656a   ; que trozo del horizonte
mueve_el_horizonte_p1:
	cp 003h		;656d   ; de los tres que hay
	jp m,mueve_el_horizonte_p2		;656f
	sub 003h		;6572
	jr mueve_el_horizonte_p1		;6574
mueve_el_horizonte_p2:
	and a			;6576
	jp p,mueve_el_horizonte_p3		;6577
	add a,003h		;657a   ; da la vuelta
	jr mueve_el_horizonte_p2		;657c
mueve_el_horizonte_p3:
	ld (0c115h),a		;657e   ; que trozo del horizonte
	add a,a			;6581   ; dos bytes cada uno
	ld de,0c0e1h		;6582   ; lo que hay en el horizonte
	add a,e			;6585
	ld e,a			;6586
	ld a,(de)			;6587
	ld (0c116h),a		;6588   ; el color del horizonte
	inc de			;658b
	ld a,(de)			;658c
	ld (0c117h),a		;658d   ; si hay montana, ciudad o nube
	ld a,(0c114h)		;6590   ; donde esta el horizonte
	jp (hl)			;6593
mueve_al_rival:		; o a la mancha de aceite
	ld a,(0c118h)		;6594   ; hay aceite
	and a			;6597   ; toca aceite?
	jp z,mueve_al_rival_p7		;6598
	push de			;659b
	jp m,mueve_al_rival_p1		;659c
	ld a,040h		;659f   ; quita al rival
	ex af,af'			;65a1   ; y lo recupera
	call esconde_al_rival		;65a2   ; sus cuatro sprites
	ld a,0ffh		;65a5   ; y ya esta puesto
	ld (0c118h),a		;65a7   ; hay aceite
mueve_al_rival_p1:
	pop hl			;65aa
	ld a,(0c0f6h)		;65ab   ; la velocidad
	and a			;65ae   ; parada
	jr z,mueve_al_rival_p2		;65af
	and 0f8h		;65b1   ; mas deprisa, mas cerca
	rrca			;65b3
	rrca			;65b4
	rrca			;65b5
	inc a			;65b6
mueve_al_rival_p2:
	ld b,a			;65b7
	ld a,048h		;65b8   ; el sprite del aceite
	ex af,af'			;65ba   ; y lo recupera
	ld a,(0c11ch)		;65bb   ; a que distancia esta el rival
	add a,b			;65be   ; se acerca
	ld (0c11ch),a		;65bf   ; a que distancia esta el rival
	jp c,mueve_al_rival_p4		;65c2
	ld de,mueve_al_rival_p3		;65c5
	push de			;65c8
	jp (hl)			;65c9
mueve_al_rival_p3:
	ld a,(0c11ch)		;65ca   ; a que distancia esta el rival
	call distancia_a_la_pantalla		;65cd   ; B, el tamano; C, la linea
	ld a,b			;65d0
	and a			;65d1
	ret m			;65d2   ; aun no se ve
	ld a,(0c0e9h)		;65d3   ; es la demostracion
	and a			;65d6   ; juega una persona
	ret nz			;65d7
	ld a,009h		;65d8   ; volumen de la voz B
	ld e,000h		;65da   ; sin ruido de moto
	call 00093h		;65dc   ; BIOS WRTPSG - Writes data to PSG-register
	xor a			;65df
	ld (0c120h),a		;65e0   ; no suena la moto del rival
	ret			;65e3
mueve_al_rival_p4:
	ld a,0ffh		;65e4   ; debajo de la moto
	ld de,mueve_al_rival_p5		;65e6
	push de			;65e9
	jp (hl)			;65ea
mueve_al_rival_p5:
	xor a			;65eb
	ld (0c118h),a		;65ec   ; hay aceite
	ld a,(0c11bh)		;65ef   ; el rival, de lado a lado
	ld b,a			;65f2
	ld a,(0c0ebh)		;65f3   ; donde va la moto, de lado a lado
	sub b			;65f6   ; a que distancia pasa
	jp p,mueve_al_rival_p6		;65f7
	neg		;65fa   ; sin signo
mueve_al_rival_p6:
	cp 010h		;65fc   ; dieciseis puntos: lo pisa
	jp nc,sale_otro_rival		;65fe   ; con sitio, velocidad y color al azar
	ld a,019h		;6601   ; 25 pasos resbalando
	ld (0c124h),a		;6603   ; lo que queda de resbalar
	jp sale_otro_rival		;6606   ; con sitio, velocidad y color al azar
mueve_al_rival_p7:
	ld a,040h		;6609   ; los sprites del rival
	ex af,af'			;660b   ; y lo recupera
	ld a,(0c11ah)		;660c   ; lo que falta para que salga otro rival
	and a			;660f   ; ya puede salir
	jp z,mueve_al_rival_p8		;6610
	dec a			;6613   ; aun no sale otro
	ld (0c11ah),a		;6614   ; lo que falta para que salga otro rival
	xor a			;6617
	jp mueve_al_rival_p9		;6618
mueve_al_rival_p8:
	ld a,(0c11dh)		;661b   ; la velocidad del rival
	ld b,a			;661e
	ld a,(0c0f6h)		;661f   ; la velocidad
	cp b			;6622   ; va mas deprisa que nosotros?
	jp c,se_cae_p5		;6623
	sub b			;6626
	and 0f8h		;6627   ; lo que nos acercamos
	rrca			;6629
	rrca			;662a
	rrca			;662b
	inc a			;662c
	ld c,a			;662d
	ld a,(0c11ch)		;662e   ; a que distancia esta el rival
	add a,c			;6631
	ld (0c11ch),a		;6632   ; a que distancia esta el rival
	jp c,mueve_al_rival_p11		;6635
mueve_al_rival_p9:
	call ruido_del_rival		;6638   ; el ruido de su moto
	ld de,mueve_al_rival_p10		;663b
	push de			;663e
	jp (hl)			;663f
mueve_al_rival_p10:
	and a			;6640
	ret			;6641
mueve_al_rival_p11:
	sub c			;6642
	ld (0c11ch),a		;6643   ; a que distancia esta el rival
	bit 0,b		;6646   ; viene de atras?
	jr nz,mueve_al_rival_p14		;6648
	ld a,0ffh		;664a   ; a nuestra altura
	ld de,mueve_al_rival_p12		;664c
	push de			;664f
	jp (hl)			;6650
mueve_al_rival_p12:
	ld a,(0c11bh)		;6651   ; el rival, de lado a lado
	ld b,a			;6654
	ld a,(0c0ebh)		;6655   ; donde va la moto, de lado a lado
	sub b			;6658   ; a que distancia pasa
	jp p,mueve_al_rival_p13		;6659
	neg		;665c   ; sin signo
mueve_al_rival_p13:
	cp 008h		;665e   ; ocho puntos: choque
	jr c,se_cae		;6660   ; con un cartel o con otra moto
	call ruido_de_adelantar		;6662   ; lo ha adelantado
mueve_al_rival_p14:
	ld a,0ffh		;6665   ; el siguiente puede venir de atras
	ld (0c11fh),a		;6667   ; el rival puede venir de atras
sale_otro_rival:		; con sitio, velocidad y color al azar
	call azar		;666a   ; por once, mas 171, y el registro R
	and 060h		;666d   ; en que lado de la pista
	jr z,sale_otro_rival		;666f   ; con sitio, velocidad y color al azar
	or 08fh		;6671   ; tres carriles: 10h, 30h y 50h
	cpl			;6673
	ld (0c11bh),a		;6674   ; el rival, de lado a lado
	ld c,a			;6677
	call reparte_el_ancho		;6678   ; C puntos entre 64 lineas
	ld bc,00040h		;667b   ; 64 medidas
	ld de,0c080h		;667e   ; donde va el rival en cada linea
	ld hl,0c000h		;6681   ; el mapa, 72 por 78
	ldir		;6684   ; 64 bytes
	call azar		;6686   ; por once, mas 171, y el registro R
	and 00fh		;6689   ; una de cada dieciseis veces, aceite
	jp z,azar_p1		;668b
	ld a,005h		;668e   ; cinco pasos
	ld (0c11ah),a		;6690   ; lo que falta para que salga otro rival
	ld a,(0c0f6h)		;6693   ; la velocidad
	ld c,a			;6696
	call azar		;6697   ; por once, mas 171, y el registro R
	and 03eh		;669a   ; su velocidad
	or 080h		;669c   ; de 128 a 190
	cp c			;669e   ; va mas despacio que nosotros?
	jr c,sale_otro_rival_p2		;669f
	or 001h		;66a1   ; no: sale por detras
	ld (0c11dh),a		;66a3   ; la velocidad del rival
	ld a,0ffh		;66a6   ; FFh: si
	ld (0c11ch),a		;66a8   ; a que distancia esta el rival
	ld a,(0c11fh)		;66ab   ; el rival puede venir de atras
	and a			;66ae
	ret nz			;66af
sale_otro_rival_p1:
	call azar		;66b0   ; por once, mas 171, y el registro R
	and 003h		;66b3   ; cuatro colores
	ld hl,09168h		;66b5   ; colores de los rivales
	add a,l			;66b8
	ld l,a			;66b9
	ld a,(hl)			;66ba
	ld (0c11eh),a		;66bb   ; el color del rival
	and a			;66be
	ret			;66bf
sale_otro_rival_p2:
	ld (0c11dh),a		;66c0   ; la velocidad del rival
	xor a			;66c3   ; sale a lo lejos
	ld (0c11ch),a		;66c4   ; a que distancia esta el rival
	jp sale_otro_rival_p1		;66c7
se_cae:		; con un cartel o con otra moto
	ld a,(0c106h)		;66ca   ; cuantas caidas
	add a,001h		;66cd   ; una caida mas
	daa			;66cf   ; en decimal
	jr c,se_cae_p1		;66d0
	ld (0c106h),a		;66d2   ; cuantas caidas
se_cae_p1:
	xor a			;66d5   ; parada
	ld (0c0f6h),a		;66d6   ; la velocidad
	ld (0c0f8h),a		;66d9   ; las vueltas del motor
	ld (0c0f9h),a		;66dc   ; las vueltas del motor, la parte fina
	ld (0c104h),a		;66df   ; lo que queda del cambio
	ld (0c111h),a		;66e2   ; cuanto lleva la palanca hacia un lado
	ld a,001h		;66e5   ; en primera
	ld (0c101h),a		;66e7   ; la marcha
	ld a,018h		;66ea   ; 24 pasos para levantarse
	ld (0c125h),a		;66ec   ; lo que queda para levantarse
	ld a,(0c0ebh)		;66ef   ; donde va la moto, de lado a lado
	cp 001h		;66f2   ; dentro de la pista
	jp m,se_cae_p3		;66f4
	cp 060h		;66f7   ; por los dos lados
	jp p,se_cae_p4		;66f9
se_cae_p2:
	call cae		;66fc   ; la caida
	call pinta_la_marcha		;66ff   ; una cifra
	scf			;6702   ; que pinte otra vez
	ret			;6703
se_cae_p3:
	ld a,001h		;6704   ; al borde
	ld (0c0ebh),a		;6706   ; donde va la moto, de lado a lado
	jp se_cae_p2		;6709
se_cae_p4:
	ld a,05fh		;670c   ; al otro borde
	ld (0c0ebh),a		;670e   ; donde va la moto, de lado a lado
	jp se_cae_p2		;6711
se_cae_p5:
	bit 0,b		;6714   ; viene de atras?
	jp nz,azar_p2		;6716
	ld c,a			;6719
	ld a,b			;671a
	sub c			;671b
	and 0f8h		;671c   ; lo que se aleja
	rrca			;671e
	rrca			;671f
	rrca			;6720
	inc a			;6721
	ld b,a			;6722
	ld a,(0c11ch)		;6723   ; a que distancia esta el rival
	sub b			;6726   ; mas lejos
	ld (0c11ch),a		;6727   ; a que distancia esta el rival
	jp nc,mueve_al_rival_p9		;672a
	xor a			;672d   ; ya no se ve
	ld (0c11fh),a		;672e   ; el rival puede venir de atras
	jp sale_otro_rival		;6731   ; con sitio, velocidad y color al azar
azar:		; por once, mas 171, y el registro R
	ld a,(0c12ch)		;6734   ; el azar
	ld b,a			;6737
	add a,a			;6738   ; por 8
	add a,a			;6739
	add a,a			;673a
	add a,b			;673b   ; once veces
	add a,0abh		;673c   ; mas 171
	ld b,a			;673e
	ld a,r		;673f   ; algo que nadie controla
	add a,b			;6741
	ld (0c12ch),a		;6742   ; el azar
	ret			;6745
azar_p1:
	xor a			;6746
	ld (0c11ch),a		;6747   ; a que distancia esta el rival
	ld (0c11fh),a		;674a   ; el rival puede venir de atras
	ld a,001h		;674d   ; ahora, aceite
	ld (0c118h),a		;674f   ; hay aceite
	ret			;6752
azar_p2:
	ld a,b			;6753
	and 0feh		;6754   ; ya esta delante
	ld (0c11dh),a		;6756   ; la velocidad del rival
	ld a,(0c11ch)		;6759   ; a que distancia esta el rival
	jp mueve_al_rival_p9		;675c
ruido_del_rival:		; mas fuerte cuanto mas cerca
	push af			;675f
	ld a,(0c0e9h)		;6760   ; es la demostracion
	and a			;6763   ; juega una persona
	jp nz,ruido_del_rival_p3		;6764
	pop af			;6767
	push af			;6768
	push hl			;6769
	call distancia_a_la_pantalla		;676a   ; B, el tamano; C, la linea
	pop hl			;676d
	ld a,b			;676e
	and a			;676f
	jp m,ruido_del_rival_p3		;6770
	cp 003h		;6773   ; lejos no se oye
	jp m,ruido_del_rival_p4		;6775
	ld a,002h		;6778   ; tono de la voz B, parte fina
	ld e,0cdh		;677a   ; el tono
	call 00093h		;677c   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;677f
	ld e,003h		;6780
	call 00093h		;6782   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,b			;6785
	add a,008h		;6786   ; el volumen
	ld e,a			;6788
	ld a,009h		;6789   ; volumen de la voz B
	call 00093h		;678b   ; BIOS WRTPSG - Writes data to PSG-register
ruido_del_rival_p1:
	ld a,(0c12bh)		;678e   ; lo que suena en cada voz
	and 0fdh		;6791   ; con la voz B
ruido_del_rival_p2:
	ld (0c12bh),a		;6793   ; lo que suena en cada voz
	ld e,a			;6796
	ld a,007h		;6797   ; que voces suenan, y cual lleva ruido
	call 00093h		;6799   ; BIOS WRTPSG - Writes data to PSG-register
	xor a			;679c
	ld (0c120h),a		;679d   ; no suena la moto del rival
ruido_del_rival_p3:
	pop af			;67a0
	ret			;67a1
ruido_del_rival_p4:
	ld a,(0c12bh)		;67a2   ; lo que suena en cada voz
	or 002h		;67a5   ; la voz B, callada
	jp ruido_del_rival_p2		;67a7
ruido_de_adelantar:		; uno que baja
	ld a,(0c0e9h)		;67aa   ; es la demostracion
	and a			;67ad   ; juega una persona
	ret nz			;67ae
	ld a,002h		;67af   ; tono de la voz B, parte fina
	ld e,0fah		;67b1   ; el tono
	call 00093h		;67b3   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;67b6
	ld e,003h		;67b7
	call 00093h		;67b9   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00bh		;67bc
	ld e,000h		;67be
	call 00093h		;67c0   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;67c3
	ld e,01eh		;67c4   ; lo que tarda
	call 00093h		;67c6   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;67c9
	ld e,000h		;67ca
	call 00093h		;67cc   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,009h		;67cf   ; volumen de la voz B
	ld e,010h		;67d1   ; que se apague solo
	call 00093h		;67d3   ; BIOS WRTPSG - Writes data to PSG-register
	push af			;67d6
	jp ruido_del_rival_p1		;67d7

; ----------------------------------------------------------------------
; ===== LA CAIDA =====
; ----------------------------------------------------------------------
cae:		; segun lo inclinada que fuera
	ld a,(0c110h)		;67da   ; cuanto va inclinada: de 3 a -3
	cp 0fdh		;67dd   ; a la derecha del todo
	jp z,cae_hacia_la_derecha		;67df
	cp 003h		;67e2   ; a la izquierda del todo
	jr z,cae_p1		;67e4
	cp 0feh		;67e6   ; a la derecha
	jp z,cae_desde_la_segunda_derecha		;67e8   ; primero se inclina del todo
	cp 002h		;67eb   ; a la izquierda
	jp z,cae_desde_la_segunda		;67ed   ; primero se inclina del todo
	call ruido_de_la_caida		;67f0   ; un golpe largo
	jp se_cae_en_recto		;67f3   ; la pantalla, en otros colores un rato
cae_p1:
	call ruido_de_la_caida		;67f6   ; un golpe largo
	call quita_lo_de_la_pista		;67f9   ; quita lo que haya en la pista
rueda_hacia_la_izquierda:		; cuatro dibujos, dos vueltas
	call un_cuarto_de_vuelta		;67fc   ; un cuarto de vuelta
	call un_momento		;67ff   ; un momento
	call tumbada_a_la_izquierda		;6802   ; de lado
	call un_momento		;6805
	call ruido_de_la_caida		;6808   ; otro golpe
	call tumbada_y_oscura		;680b   ; con otros colores
	call pausa_corta		;680e
	call un_cuarto_de_vuelta		;6811   ; hacia la izquierda
	call un_momento		;6814
rueda_hacia_la_izquierda_p1:
	ld a,(0c0e9h)		;6817   ; es la demostracion
	and a			;681a   ; juega una persona
	jp nz,rueda_hacia_la_izquierda_p2		;681b
	pop hl			;681e   ; sin volver a donde estaba
	pop hl			;681f
	ld a,000h		;6820
	ld hl,00000h		;6822
	ld bc,01000h		;6825   ; 4096 lineas
	call 00056h		;6828   ; BIOS FILVRM - Fills VRAM with value
	ld a,(0c12fh)		;682b   ; el cielo, derecho
	ld hl,02000h		;682e   ; el color del caracter 0, linea 0
	ld bc,00800h		;6831   ; 2048 lineas
	call 00056h		;6834   ; BIOS FILVRM - Fills VRAM with value
	ld a,(0c12eh)		;6837   ; el color de la pista contra la hierba
	ld hl,02800h		;683a   ; el color del caracter 256, linea 0
	ld bc,00800h		;683d   ; 2048 lineas
	call 00056h		;6840   ; BIOS FILVRM - Fills VRAM with value
	call sale_otro_rival		;6843   ; con sitio, velocidad y color al azar
	ld a,01eh		;6846   ; treinta pasos sin rivales
	ld (0c11ah),a		;6848   ; lo que falta para que salga otro rival
	ld a,030h		;684b   ; en medio de la pista
	ld (0c0ebh),a		;684d   ; donde va la moto, de lado a lado
	call pinta_la_marcha		;6850   ; una cifra
	jp recta		;6853   ; mira si empieza una curva
rueda_hacia_la_izquierda_p2:
	ld sp,(0f300h)		;6856   ; en la demostracion, se acaba
	jp portada_otra_vez_p1		;685a
cae_hacia_la_derecha:
	call ruido_de_la_caida		;685d   ; un golpe largo
	call quita_lo_de_la_pista		;6860   ; quita lo que haya en la pista
rueda_hacia_la_derecha:		; cuatro dibujos, dos vueltas
	call un_cuarto_de_vuelta_derecha		;6863   ; un cuarto de vuelta
	call un_momento		;6866   ; un momento
	call tumbada_a_la_derecha		;6869   ; de lado
	call un_momento		;686c
	call ruido_de_la_caida		;686f   ; otro golpe
	call tumbada_y_oscura_derecha		;6872   ; con otros colores
	call pausa_corta		;6875
	call un_cuarto_de_vuelta_derecha		;6878   ; hacia la derecha
	call un_momento		;687b
	jp rueda_hacia_la_izquierda_p1		;687e
un_momento:
	ld bc,00040h		;6881   ; 64 por 256
un_momento_p1:
	djnz un_momento_p1		;6884
	dec c			;6886
	jr nz,un_momento_p1		;6887
	ret			;6889
cae_desde_la_segunda:		; primero se inclina del todo
	call ruido_de_la_caida		;688a   ; un golpe largo
	call quita_lo_de_la_pista		;688d   ; siete sprites
	call calcula_los_bordes		;6890   ; de las 64 lineas
	ld bc,00000h		;6893
	ld hl,0c400h		;6896   ; los bordes, a cero
cae_desde_la_segunda_p1:
	ld (hl),c			;6899   ; un borde, ya girado
	inc l			;689a
	inc hl			;689b
	djnz cae_desde_la_segunda_p1		;689c
	call gira_3_izquierda		;689e   ; los dos bordes, a la mitad
	call rellena_los_huecos		;68a1   ; los dos bordes girados
	call dibuja_3_izquierda		;68a4   ; la carretera, inclinada
	call manda_3_izquierda		;68a7   ; solo lo que se ve
	call colores_3_izquierda		;68aa   ; el horizonte y la pista, en diagonal
	call un_momento		;68ad
	jp rueda_hacia_la_izquierda		;68b0   ; cuatro dibujos, dos vueltas
cae_desde_la_segunda_derecha:		; primero se inclina del todo
	call ruido_de_la_caida		;68b3   ; un golpe largo
	call quita_lo_de_la_pista		;68b6   ; siete sprites
	call calcula_los_bordes		;68b9   ; de las 64 lineas
	ld bc,00000h		;68bc
	ld hl,0c400h		;68bf   ; los bordes, a cero
cae_desde_la_segunda_derecha_p1:
	ld (hl),c			;68c2   ; un borde, ya girado
	inc l			;68c3
	inc hl			;68c4
	djnz cae_desde_la_segunda_derecha_p1		;68c5
	call gira_3_derecha		;68c7   ; los dos bordes, a la mitad
	call rellena_los_huecos		;68ca   ; los dos bordes girados
	call dibuja_3_derecha		;68cd   ; la carretera, inclinada
	call manda_3_derecha		;68d0   ; solo lo que se ve
	call colores_3_derecha		;68d3   ; el horizonte y la pista, en diagonal
	call un_momento		;68d6
	jp rueda_hacia_la_derecha		;68d9   ; cuatro dibujos, dos vueltas
ruido_de_la_caida:		; un golpe largo
	ld a,(0c0e9h)		;68dc   ; es la demostracion
	and a			;68df   ; juega una persona
	ret nz			;68e0
	ld a,002h		;68e1   ; tono de la voz B, parte fina
	ld e,000h		;68e3
	call 00093h		;68e5   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;68e8
	ld e,008h		;68e9   ; grave
	call 00093h		;68eb   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,006h		;68ee   ; periodo del ruido
	ld e,01fh		;68f0   ; con ruido
	call 00093h		;68f2   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00bh		;68f5
	ld e,000h		;68f7
	call 00093h		;68f9   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;68fc
	ld e,023h		;68fd   ; lo que tarda
	call 00093h		;68ff   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;6902
	ld e,000h		;6903
	call 00093h		;6905   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,009h		;6908   ; volumen de la voz B
	ld e,010h		;690a
	call 00093h		;690c   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0c12bh)		;690f   ; lo que suena en cada voz
	and 0edh		;6912   ; la voz B, con ruido
	or 009h		;6914   ; la A, callada
	ld (0c12bh),a		;6916   ; lo que suena en cada voz
	ld e,a			;6919
	ld a,007h		;691a   ; que voces suenan, y cual lleva ruido
	jp 00093h		;691c   ; BIOS WRTPSG - Writes data to PSG-register
quita_lo_de_la_pista:		; siete sprites
	ld hl,01b40h		;691f
	ld b,0d1h		;6922   ; fuera
	ld a,b			;6924
	call 0004dh		;6925   ; BIOS WRTVRM - Writes data in VRAM
	ld l,044h		;6928
	ld a,b			;692a
	call 0004dh		;692b   ; BIOS WRTVRM - Writes data in VRAM
	ld l,048h		;692e
	ld a,b			;6930
	call 0004dh		;6931   ; BIOS WRTVRM - Writes data in VRAM
	ld l,04ch		;6934
	ld a,b			;6936
	call 0004dh		;6937   ; BIOS WRTVRM - Writes data in VRAM
	ld l,050h		;693a
	ld a,b			;693c
	call 0004dh		;693d   ; BIOS WRTVRM - Writes data in VRAM
	ld l,054h		;6940
	ld a,b			;6942
	call 0004dh		;6943   ; BIOS WRTVRM - Writes data in VRAM
	ld l,070h		;6946
	ld a,b			;6948
	jp 0004dh		;6949   ; BIOS WRTVRM - Writes data in VRAM
se_cae_en_recto:		; la pantalla, en otros colores un rato
	ld hl,02000h		;694c
	ld de,0d800h		;694f   ; donde se monta la carretera
	ld bc,01000h		;6952   ; los colores de media pantalla
	call 00059h		;6955   ; BIOS LDIRMV - Block transfers to memory from VRAM
	ld hl,0c600h		;6958   ; el cielo inclinado a la derecha, o colores
	ld a,(09166h)		;695b
	ld b,a			;695e
	ld a,(09167h)		;695f
	ld c,a			;6962
	ld a,(09165h)		;6963
	ld d,a			;6966
	exx			;6967
	ld de,0d800h		;6968   ; donde se monta la carretera
	ld a,(0c12fh)		;696b   ; el color del cielo
	ld b,a			;696e
	ld a,(0c12eh)		;696f   ; el color de la pista contra la hierba
	ld c,a			;6972
se_cae_en_recto_p1:
	ld a,(de)			;6973
	cp c			;6974   ; pista?
	jp z,se_cae_en_recto_p3		;6975
	cp b			;6978   ; cielo?
	jp z,se_cae_en_recto_p2		;6979
	exx			;697c
	ld (hl),b			;697d
	jp se_cae_en_recto_p4		;697e
se_cae_en_recto_p2:
	exx			;6981
	ld (hl),d			;6982
	jp se_cae_en_recto_p4		;6983
se_cae_en_recto_p3:
	exx			;6986
	ld (hl),c			;6987
se_cae_en_recto_p4:
	inc hl			;6988
	exx			;6989
	inc de			;698a
	ld a,d			;698b
	cp 0e8h		;698c   ; hasta el final
	jp c,se_cae_en_recto_p1		;698e
	ld hl,0c600h		;6991   ; el cielo inclinado a la derecha, o colores
	ld de,02000h		;6994
	ld bc,01000h		;6997
	call 0005ch		;699a   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld de,0c000h		;699d   ; el mapa, 72 por 78
	ld hl,01b47h		;69a0   ; los siete sprites, tambien
	call oscurece_un_sprite		;69a3   ; y guarda su color
	inc e			;69a6
	ld l,04bh		;69a7
	call oscurece_un_sprite		;69a9   ; y guarda su color
	inc e			;69ac
	ld l,04fh		;69ad
	call oscurece_un_sprite		;69af   ; y guarda su color
	inc e			;69b2
	ld l,053h		;69b3
	call oscurece_un_sprite		;69b5   ; y guarda su color
	inc e			;69b8
	ld l,057h		;69b9
	call oscurece_un_sprite		;69bb   ; y guarda su color
	inc e			;69be
	ld l,073h		;69bf
	call oscurece_un_sprite		;69c1   ; y guarda su color
	call ruido_de_la_caida		;69c4   ; un golpe largo
	ld b,002h		;69c7   ; un rato
	ld hl,00000h		;69c9
se_cae_en_recto_p5:
	dec hl			;69cc
	ld a,h			;69cd
	or l			;69ce
	jr nz,se_cae_en_recto_p5		;69cf
	djnz se_cae_en_recto_p5		;69d1
	ld hl,0d800h		;69d3   ; donde se monta la carretera
	ld de,02000h		;69d6
	ld bc,01000h		;69d9   ; los colores de antes
	call 0005ch		;69dc   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld de,0c000h		;69df   ; el mapa, 72 por 78
	ld hl,01b47h		;69e2
	ld a,(de)			;69e5
	call 0004dh		;69e6   ; BIOS WRTVRM - Writes data in VRAM
	inc e			;69e9
	ld l,04bh		;69ea
	ld a,(de)			;69ec
	call 0004dh		;69ed   ; BIOS WRTVRM - Writes data in VRAM
	inc e			;69f0
	ld l,04fh		;69f1
	ld a,(de)			;69f3
	call 0004dh		;69f4   ; BIOS WRTVRM - Writes data in VRAM
	inc e			;69f7
	ld l,053h		;69f8
	ld a,(de)			;69fa
	call 0004dh		;69fb   ; BIOS WRTVRM - Writes data in VRAM
	inc e			;69fe
	ld l,057h		;69ff
	ld a,(de)			;6a01
	call 0004dh		;6a02   ; BIOS WRTVRM - Writes data in VRAM
	inc e			;6a05
	ld l,073h		;6a06
	ld a,(de)			;6a08
	call 0004dh		;6a09   ; BIOS WRTVRM - Writes data in VRAM
	call prepara_el_cielo_2_derecha		;6a0c   ; su diagonal, una sola vez
	call prepara_el_cielo_2_izquierda		;6a0f   ; su diagonal, una sola vez
	ld a,(0c0e9h)		;6a12   ; es la demostracion
	and a			;6a15   ; juega una persona
	ret z			;6a16
	jp rueda_hacia_la_izquierda_p2		;6a17
oscurece_un_sprite:		; y guarda su color
	call 0004ah		;6a1a   ; BIOS RDVRM - Reads the content of VRAM
	ld (de),a			;6a1d
	and 080h		;6a1e   ; conserva el bit de los 32 puntos
	ld b,a			;6a20
	ld a,(de)			;6a21
	and 00fh		;6a22
	call otro_color		;6a24   ; uno parecido
	or b			;6a27
	jp 0004dh		;6a28   ; BIOS WRTVRM - Writes data in VRAM
otro_color:		; uno parecido
	cp 002h		;6a2b   ; transparente y negro, igual
	ret c			;6a2d
	jp z,otro_color_p1		;6a2e
	cp 007h		;6a31   ; celeste
	jp c,otro_color_p2		;6a33
	cp 009h		;6a36
	jp c,otro_color_p1		;6a38
	ret z			;6a3b
	cp 00dh		;6a3c
	jp c,otro_color_p2		;6a3e
	jp z,otro_color_p1		;6a41
	ld a,009h		;6a44
	ret			;6a46
otro_color_p1:
	ld a,008h		;6a47   ; rojo
	ret			;6a49
otro_color_p2:
	rrca			;6a4a
	rla			;6a4b
	rla			;6a4c
	and 003h		;6a4d
	add a,006h		;6a4f   ; otro
	ret			;6a51
acerca_la_meta:		; con acarreo, ya la ha pasado
	ld a,(0c127h)		;6a52   ; el motor ya no acelera
	rra			;6a55   ; ya la ha pasado?
	ret c			;6a56
	ld a,(0c0f6h)		;6a57   ; la velocidad
	and a			;6a5a   ; parada
	ret z			;6a5b
	ld a,(0c12eh)		;6a5c   ; el color de la pista contra la hierba
	call pinta_la_raya		;6a5f   ; borra la de antes
	ld a,(0c0f6h)		;6a62   ; la velocidad
	and 0f8h		;6a65
	rrca			;6a67
	rrca			;6a68
	rrca			;6a69
	ld b,a			;6a6a
	ld a,(0c130h)		;6a6b   ; a que distancia esta la meta
	add a,b			;6a6e   ; se acerca
	ret c			;6a6f
	ld (0c130h),a		;6a70   ; a que distancia esta la meta
	call distancia_a_la_pantalla		;6a73   ; en que linea cae
	ld a,b			;6a76
	and a			;6a77
	ret m			;6a78
	cp 004h		;6a79   ; mas gruesa cuanto mas cerca
	jp nc,acerca_la_meta_p1		;6a7b
	inc a			;6a7e
acerca_la_meta_p1:
	and 0feh		;6a7f   ; de uno a ocho puntos
	rrca			;6a81
	ld b,a			;6a82
	ld a,001h		;6a83
	jr z,acerca_la_meta_p3		;6a85
acerca_la_meta_p2:
	rlca			;6a87   ; el doble
	djnz acerca_la_meta_p2		;6a88
acerca_la_meta_p3:
	ld (0c133h),a		;6a8a   ; que lineas de puntos ocupa la meta
	ld a,c			;6a8d
	and 0f8h		;6a8e
	rrca			;6a90
	rrca			;6a91
	rrca			;6a92
	add a,028h		;6a93   ; en la tabla de colores
	ld h,a			;6a95
	ld a,c			;6a96
	and 007h		;6a97
	ld l,a			;6a99
	ld (0c131h),hl		;6a9a   ; la linea de la meta en la pantalla
	ld a,(09163h)		;6a9d
	add a,a			;6aa0   ; por 16
	add a,a			;6aa1
	add a,a			;6aa2
	add a,a			;6aa3
	ld b,a			;6aa4
	ld a,(0c12eh)		;6aa5   ; el color de la pista contra la hierba
	and 00fh		;6aa8
	or b			;6aaa
	call pinta_la_raya		;6aab   ; de un color
	and a			;6aae
	ret			;6aaf
pinta_la_raya:		; de un color
	ld c,a			;6ab0
	ld a,(0c133h)		;6ab1   ; que lineas de puntos ocupa la meta
	and a			;6ab4
	ret z			;6ab5
	ld b,a			;6ab6
	ld hl,(0c131h)		;6ab7   ; la linea de la meta en la pantalla
pinta_la_raya_p1:
	ld a,c			;6aba
	call 0004dh		;6abb   ; BIOS WRTVRM - Writes data in VRAM
	ld a,l			;6abe
	add a,008h		;6abf   ; el caracter siguiente
	ld l,a			;6ac1
	jp nc,pinta_la_raya_p1		;6ac2
	inc l			;6ac5
	bit 3,l		;6ac6
	jp z,pinta_la_raya_p2		;6ac8
	ld l,000h		;6acb
	inc h			;6acd
	bit 4,h		;6ace
	ret nz			;6ad0
pinta_la_raya_p2:
	djnz pinta_la_raya_p1		;6ad1   ; la linea siguiente
	ret			;6ad3
un_cuarto_de_vuelta:		; hacia la izquierda
	ld hl,0d800h		;6ad4   ; donde se monta la carretera
	ld a,(0c12eh)		;6ad7   ; el color de la pista contra la hierba
	and 00fh		;6ada
	ld b,a			;6adc
	ld a,(0c12dh)		;6add   ; el color de la hierba contra el cielo
	and 0f0h		;6ae0
	or b			;6ae2
	ld d,a			;6ae3
	ld c,058h		;6ae4   ; el borde, en diagonal
un_cuarto_de_vuelta_p1:
	ld b,c			;6ae6   ; hasta ahi, hierba
un_cuarto_de_vuelta_p2:
	ld (hl),d			;6ae7   ; hierba
	inc l			;6ae8
	djnz un_cuarto_de_vuelta_p2		;6ae9
	ld a,(0c12dh)		;6aeb   ; el color de la hierba contra el cielo
	ld b,008h		;6aee   ; 8 veces
un_cuarto_de_vuelta_p3:
	ld (hl),a			;6af0   ; el horizonte
	inc l			;6af1
	djnz un_cuarto_de_vuelta_p3		;6af2
	ld a,(0c12fh)		;6af4   ; el color del cielo
un_cuarto_de_vuelta_p4:
	ld (hl),a			;6af7   ; cielo
	inc l			;6af8
	jr nz,un_cuarto_de_vuelta_p4		;6af9
	inc h			;6afb
	ld a,c			;6afc
	add a,008h		;6afd   ; ocho mas abajo
	ld c,a			;6aff
	cp 0d8h		;6b00   ; hasta el final
	jp c,un_cuarto_de_vuelta_p1		;6b02
	ld hl,0d800h		;6b05   ; donde se monta la carretera
	ld de,02000h		;6b08
	ld bc,01000h		;6b0b
	call 0005ch		;6b0e   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,00058h		;6b11
un_cuarto_de_vuelta_p5:
	ld b,000h		;6b14   ; la diagonal, punto a punto
un_cuarto_de_vuelta_p6:
	ld a,b			;6b16
	call 0004dh		;6b17   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;6b1a
	scf			;6b1b
	rr b		;6b1c   ; un punto mas
	bit 0,b		;6b1e
	jr z,un_cuarto_de_vuelta_p6		;6b20
	inc h			;6b22
	bit 4,h		;6b23   ; hasta abajo
	jr z,un_cuarto_de_vuelta_p5		;6b25
	ret			;6b27
un_cuarto_de_vuelta_derecha:		; hacia la derecha
	ld hl,0d800h		;6b28   ; donde se monta la carretera
	ld a,(0c12eh)		;6b2b   ; el color de la pista contra la hierba
	and 00fh		;6b2e
	ld b,a			;6b30
	ld a,(0c12dh)		;6b31   ; el color de la hierba contra el cielo
	and 0f0h		;6b34
	or b			;6b36
	ld d,a			;6b37
	ld c,0a0h		;6b38   ; el borde, en diagonal
un_cuarto_de_vuelta_derecha_p1:
	ld b,c			;6b3a
	ld a,(0c12fh)		;6b3b   ; el color del cielo
un_cuarto_de_vuelta_derecha_p2:
	ld (hl),a			;6b3e   ; cielo
	inc l			;6b3f
	djnz un_cuarto_de_vuelta_derecha_p2		;6b40
	ld a,(0c12dh)		;6b42   ; el color de la hierba contra el cielo
	ld b,008h		;6b45   ; 8 veces
un_cuarto_de_vuelta_derecha_p3:
	ld (hl),a			;6b47   ; el horizonte
	inc l			;6b48
	djnz un_cuarto_de_vuelta_derecha_p3		;6b49
un_cuarto_de_vuelta_derecha_p4:
	ld (hl),d			;6b4b   ; hierba
	inc l			;6b4c
	jr nz,un_cuarto_de_vuelta_derecha_p4		;6b4d
	inc h			;6b4f
	ld a,c			;6b50
	sub 008h		;6b51   ; ocho mas arriba
	ld c,a			;6b53
	cp 028h		;6b54   ; hasta el final
	jp nc,un_cuarto_de_vuelta_derecha_p1		;6b56
	ld hl,0d800h		;6b59   ; donde se monta la carretera
	ld de,02000h		;6b5c
	ld bc,01000h		;6b5f
	call 0005ch		;6b62   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,000a0h		;6b65
un_cuarto_de_vuelta_derecha_p5:
	ld b,000h		;6b68   ; la diagonal, punto a punto
un_cuarto_de_vuelta_derecha_p6:
	ld a,b			;6b6a
	call 0004dh		;6b6b   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;6b6e
	scf			;6b6f
	rl b		;6b70   ; un punto mas
	jp p,un_cuarto_de_vuelta_derecha_p6		;6b72
	ld a,l			;6b75
	sub 010h		;6b76
	ld l,a			;6b78
	inc h			;6b79
	cp 028h		;6b7a   ; hasta arriba
	jr nc,un_cuarto_de_vuelta_derecha_p5		;6b7c
	ret			;6b7e
tumbada_a_la_izquierda:		; media pantalla de cada cosa
	ld hl,0d800h		;6b7f   ; donde se monta la carretera
	ld a,(0c12eh)		;6b82   ; el color de la pista contra la hierba
	and 00fh		;6b85
	ld b,a			;6b87
	ld a,(0c12dh)		;6b88   ; el color de la hierba contra el cielo
	and 0f0h		;6b8b
	or b			;6b8d
	ld d,a			;6b8e
	ld a,(0c12fh)		;6b8f   ; el color del cielo
	ld e,a			;6b92
tumbada_a_la_izquierda_p1:
	ld b,080h		;6b93   ; la mitad
tumbada_a_la_izquierda_p2:
	ld (hl),d			;6b95
	inc l			;6b96
	djnz tumbada_a_la_izquierda_p2		;6b97
tumbada_a_la_izquierda_p3:
	ld (hl),e			;6b99
	inc l			;6b9a
	jr nz,tumbada_a_la_izquierda_p3		;6b9b
	inc h			;6b9d
	ld a,h			;6b9e
	cp 0e8h		;6b9f   ; ¿232?
	jp c,tumbada_a_la_izquierda_p1		;6ba1
	ld hl,0d800h		;6ba4   ; donde se monta la carretera
	ld de,02000h		;6ba7
	ld bc,01000h		;6baa
	jp 0005ch		;6bad   ; BIOS LDIRVM - Block transfers to VRAM from memory
tumbada_a_la_derecha:		; media pantalla de cada cosa
	ld hl,0d800h		;6bb0   ; donde se monta la carretera
	ld a,(0c12eh)		;6bb3   ; el color de la pista contra la hierba
	and 00fh		;6bb6
	ld b,a			;6bb8
	ld a,(0c12dh)		;6bb9   ; el color de la hierba contra el cielo
	and 0f0h		;6bbc
	or b			;6bbe
	ld e,a			;6bbf
	ld a,(0c12fh)		;6bc0   ; el color del cielo
	ld d,a			;6bc3
	jp tumbada_a_la_izquierda_p1		;6bc4
tumbada_y_oscura:		; la misma, en otros colores
	ld hl,0d800h		;6bc7   ; donde se monta la carretera
	ld a,(09167h)		;6bca   ; los colores de la caida
	and 00fh		;6bcd
	ld b,a			;6bcf
	ld a,(09166h)		;6bd0   ; para la hierba
	and 0f0h		;6bd3
	or b			;6bd5
	ld d,a			;6bd6
	ld a,(09165h)		;6bd7   ; y para el cielo
	ld e,a			;6bda
	jp tumbada_a_la_izquierda_p1		;6bdb
tumbada_y_oscura_derecha:		; la misma, en otros colores
	ld hl,0d800h		;6bde   ; donde se monta la carretera
	ld a,(09167h)		;6be1   ; los colores de la caida
	and 00fh		;6be4
	ld b,a			;6be6
	ld a,(09166h)		;6be7   ; para la hierba
	and 0f0h		;6bea
	or b			;6bec
	ld e,a			;6bed
	ld a,(09165h)		;6bee   ; y para el cielo
	ld d,a			;6bf1
	jp tumbada_a_la_izquierda_p1		;6bf2

; ----------------------------------------------------------------------
; ===== LA CARRETERA EN PERSPECTIVA =====
; ----------------------------------------------------------------------
reparte_el_ancho:		; C puntos entre 64 lineas
	ld hl,0c000h		;6bf5   ; el mapa, 72 por 78
	ld (hl),001h		;6bf8   ; medidas: cuanto se abre la pista en cada linea
	ld b,01fh		;6bfa
	ld a,020h		;6bfc   ; 32 lineas
reparte_el_ancho_p1:
	sub c			;6bfe
	jr z,reparte_el_ancho_p2		;6bff
	jr nc,reparte_el_ancho_p3		;6c01
	inc (hl)			;6c03   ; un punto mas en esta linea
	add a,020h		;6c04
	add a,c			;6c06
	jr reparte_el_ancho_p1		;6c07
reparte_el_ancho_p2:
	ld d,(hl)			;6c09
	inc d			;6c0a
	ld a,020h		;6c0b   ; otra vez
	jr reparte_el_ancho_p4		;6c0d
reparte_el_ancho_p3:
	ld d,(hl)			;6c0f
reparte_el_ancho_p4:
	inc l			;6c10
	ld (hl),d			;6c11   ; lo mismo en la siguiente
	djnz reparte_el_ancho_p1		;6c12
	ld (hl),c			;6c14
	ld b,020h		;6c15   ; las otras 32
	ld de,0c000h		;6c17   ; el mapa, 72 por 78
	ld hl,0c020h		;6c1a   ; medidas: cuanto se abre la pista en cada linea
reparte_el_ancho_p5:
	ld a,(de)			;6c1d
	add a,c			;6c1e
	ld (hl),a			;6c1f   ; la otra mitad
	inc e			;6c20
	inc l			;6c21
	djnz reparte_el_ancho_p5		;6c22
	ret			;6c24
curva_a_lo_lejos:		; el desvio de cada linea, suma de sumas
	ld b,008h		;6c25   ; ocho trozos por delante
	ld de,0c0d9h		;6c27   ; la curva de los ocho trozos que vienen
	xor a			;6c2a
curva_a_lo_lejos_p1:
	add a,(hl)			;6c2b   ; cada uno, con los de antes
	inc hl			;6c2c
	ld (de),a			;6c2d
	inc de			;6c2e
	djnz curva_a_lo_lejos_p1		;6c2f
	ld d,b			;6c31
	ld e,b			;6c32
	exx			;6c33
	ld b,008h		;6c34   ; ocho tramos
	ld de,0c0d9h		;6c36   ; la curva de los ocho trozos que vienen
	ld hl,0c2ffh		;6c39   ; el desvio de la curva en cada linea
curva_a_lo_lejos_p2:
	ld a,(de)			;6c3c
	inc de			;6c3d
	exx			;6c3e
	ld b,008h		;6c3f   ; de ocho lineas
	ld c,a			;6c41
	ld hl,00000h		;6c42
curva_a_lo_lejos_p3:
	push hl			;6c45
	sra h		;6c46   ; un cuarto
	rr l		;6c48
	sra h		;6c4a
	rr l		;6c4c
	add hl,de			;6c4e   ; encima de lo que ya habia
	ld a,h			;6c4f
	exx			;6c50
	ld (hl),a			;6c51
	dec l			;6c52
	exx			;6c53
	ld a,l			;6c54
	exx			;6c55
	ld (hl),a			;6c56
	dec l			;6c57
	exx			;6c58
	ld (0c134h),hl		;6c59   ; de uso vario
	pop hl			;6c5c
	ld a,l			;6c5d
	add a,c			;6c5e
	ld l,a			;6c5f
	ld a,h			;6c60
	adc a,000h		;6c61   ; con signo
	rlc c		;6c63
	rrc c		;6c65
	sbc a,000h		;6c67
	ld h,a			;6c69
	djnz curva_a_lo_lejos_p3		;6c6a
	ld de,(0c134h)		;6c6c   ; de uso vario
	exx			;6c70
	djnz curva_a_lo_lejos_p2		;6c71
	ret			;6c73
calcula_los_bordes:		; de las 64 lineas
	ld hl,(0c129h)		;6c74   ; por que trozo del circuito va
	call curva_a_lo_lejos		;6c77   ; el desvio de la curva
	ld a,(0c0ebh)		;6c7a   ; donde va la moto, de lado a lado
	and a			;6c7d   ; a que lado esta la moto
	jp m,calcula_los_bordes_p1		;6c7e
	ld c,a			;6c81
	call reparte_el_ancho		;6c82   ; C puntos entre 64 lineas
	jp calcula_los_bordes_p3		;6c85
calcula_los_bordes_p1:
	neg		;6c88   ; fuera, por la izquierda
	ld c,a			;6c8a
	call reparte_el_ancho		;6c8b   ; C puntos entre 64 lineas
	ld bc,0c280h		;6c8e   ; el desvio de la curva en cada linea
	ld hl,0c000h		;6c91   ; el mapa, 72 por 78
	ld de,0c040h		;6c94   ; y lo que falta
	exx			;6c97
	ld b,040h		;6c98   ; 64 lineas
	ld hl,0c300h		;6c9a   ; el borde izquierdo
	ld de,0c380h		;6c9d   ; y el derecho
calcula_los_bordes_p2:
	exx			;6ca0
	ld a,(bc)			;6ca1
	inc c			;6ca2
	add a,(hl)			;6ca3   ; el desvio, y el ancho
	inc l			;6ca4
	exx			;6ca5
	ld (hl),a			;6ca6
	inc l			;6ca7
	exx			;6ca8
	ld a,(bc)			;6ca9
	inc c			;6caa
	adc a,000h		;6cab   ; dos bytes
	exx			;6cad
	ld (hl),a			;6cae
	dec l			;6caf
	ld a,(hl)			;6cb0
	inc l			;6cb1
	exx			;6cb2
	ex de,hl			;6cb3
	add a,(hl)			;6cb4
	inc l			;6cb5
	ex de,hl			;6cb6
	exx			;6cb7
	ld (de),a			;6cb8   ; el otro borde: mas lo que falta
	inc e			;6cb9
	ld a,(hl)			;6cba
	inc l			;6cbb
	adc a,000h		;6cbc   ; con lo que se lleva
	ld (de),a			;6cbe
	inc e			;6cbf
	djnz calcula_los_bordes_p2		;6cc0
	ret			;6cc2
calcula_los_bordes_p3:
	ld bc,0c280h		;6cc3   ; el desvio de la curva
	ld hl,0c000h		;6cc6   ; cuanto se abre
	ld de,0c040h		;6cc9   ; y lo que falta
	exx			;6ccc
	ld b,040h		;6ccd   ; 64 lineas
	ld hl,0c300h		;6ccf   ; el borde izquierdo
	ld de,0c380h		;6cd2   ; y el derecho
calcula_los_bordes_p4:
	exx			;6cd5
	ld a,(bc)			;6cd6
	inc c			;6cd7
	sub (hl)			;6cd8   ; el desvio, menos el ancho
	inc l			;6cd9
	exx			;6cda
	ld (hl),a			;6cdb
	inc l			;6cdc
	exx			;6cdd
	ld a,(bc)			;6cde
	inc c			;6cdf
	sbc a,000h		;6ce0   ; dos bytes
	exx			;6ce2
	ld (hl),a			;6ce3
	dec l			;6ce4
	ld a,(hl)			;6ce5
	inc l			;6ce6
	exx			;6ce7
	ex de,hl			;6ce8
	add a,(hl)			;6ce9
	inc l			;6cea
	ex de,hl			;6ceb
	exx			;6cec
	ld (de),a			;6ced   ; el otro borde: mas lo que falta
	inc e			;6cee
	ld a,(hl)			;6cef
	inc l			;6cf0
	adc a,000h		;6cf1   ; con lo que se lleva
	ld (de),a			;6cf3
	inc e			;6cf4
	djnz calcula_los_bordes_p4		;6cf5
	ret			;6cf7
dibuja_la_recta:		; 256 caracteres, punto a punto
	ld bc,007ffh		;6cf8
	ld de,0d801h		;6cfb   ; donde se monta la carretera
	ld hl,0d800h		;6cfe   ; donde se monta la carretera
	ld (hl),c			;6d01   ; todo carretera
	ldir		;6d02   ; 2047 bytes
	ld de,0c300h		;6d04   ; los bordes de la izquierda
	ld b,008h		;6d07   ; ocho filas
	exx			;6d09
	ld de,0d800h		;6d0a   ; donde se monta la carretera
	ld b,008h		;6d0d
dibuja_la_recta_p1:
	exx			;6d0f
dibuja_la_recta_p2:
	ld a,(de)			;6d10
	inc de			;6d11
	add a,080h		;6d12   ; desde el centro de la pantalla
	ld c,a			;6d14
	ld a,(de)			;6d15
	inc de			;6d16
	adc a,000h		;6d17   ; fuera?
	ld a,c			;6d19
	exx			;6d1a
	jp m,dibuja_la_recta_p4		;6d1b
	jp nz,dibuja_la_recta_p9		;6d1e
	ld c,a			;6d21
	and 007h		;6d22   ; en que punto del caracter
	add a,075h		;6d24   ; media linea de ese
	ld l,a			;6d26
	ld h,091h		;6d27
	ld a,(hl)			;6d29
	ex af,af'			;6d2a   ; lo guarda en los de repuesto
	ld a,c			;6d2b
	and 0f8h		;6d2c   ; que caracter
	ld l,a			;6d2e
	ld h,000h		;6d2f
	add hl,de			;6d31
	ex af,af'			;6d32   ; y lo recupera
	ld (hl),a			;6d33
	ex af,af'			;6d34   ; y lo recupera
	rrca			;6d35
	rrca			;6d36
	rrca			;6d37
	ld c,a			;6d38
	and a			;6d39
	jp z,dibuja_la_recta_p4		;6d3a
dibuja_la_recta_p3:
	ld a,l			;6d3d
	sub 008h		;6d3e   ; los de la izquierda, vacios
	ld l,a			;6d40
	ld (hl),000h		;6d41
	dec c			;6d43
	jp nz,dibuja_la_recta_p3		;6d44
dibuja_la_recta_p4:
	inc e			;6d47
	exx			;6d48
	djnz dibuja_la_recta_p2		;6d49
	ld b,008h		;6d4b   ; ocho lineas por fila
	exx			;6d4d
	ld e,000h		;6d4e
	inc d			;6d50
	djnz dibuja_la_recta_p1		;6d51
	ld de,0c380h		;6d53   ; los bordes de la derecha
	ld b,008h		;6d56   ; ocho filas
	exx			;6d58
	ld de,0d800h		;6d59   ; donde se monta la carretera
	ld b,008h		;6d5c
dibuja_la_recta_p5:
	exx			;6d5e
dibuja_la_recta_p6:
	ld a,(de)			;6d5f
	inc de			;6d60
	add a,080h		;6d61   ; desde el centro de la pantalla
	ld c,a			;6d63
	ld a,(de)			;6d64
	inc de			;6d65
	adc a,000h		;6d66   ; fuera?
	ld a,c			;6d68
	exx			;6d69
	jp m,dibuja_la_recta_p10		;6d6a
	jp nz,dibuja_la_recta_p8		;6d6d
	ld c,a			;6d70
	and 007h		;6d71   ; en que punto del caracter
	add a,07dh		;6d73   ; media linea de ese
	ld l,a			;6d75
	ld h,091h		;6d76
	ld a,(hl)			;6d78
	ex af,af'			;6d79   ; lo guarda en los de repuesto
	ld a,c			;6d7a
	and 0f8h		;6d7b   ; que caracter
	ld l,a			;6d7d
	ld h,000h		;6d7e
	add hl,de			;6d80
	ex af,af'			;6d81   ; y lo recupera
	and (hl)			;6d82
	ld (hl),a			;6d83
	ld a,c			;6d84
	or 007h		;6d85   ; los que quedan hasta el borde
	rrca			;6d87
	rrca			;6d88
	rrca			;6d89
	cpl			;6d8a
	and a			;6d8b
	jp z,dibuja_la_recta_p8		;6d8c
	ld c,a			;6d8f
dibuja_la_recta_p7:
	ld a,l			;6d90
	add a,008h		;6d91   ; los de la derecha, vacios
	ld l,a			;6d93
	ld (hl),000h		;6d94
	dec c			;6d96
	jp nz,dibuja_la_recta_p7		;6d97
dibuja_la_recta_p8:
	inc e			;6d9a
	exx			;6d9b
	djnz dibuja_la_recta_p6		;6d9c
	ld b,008h		;6d9e   ; ocho lineas por fila
	exx			;6da0
	ld e,000h		;6da1
	inc d			;6da3
	djnz dibuja_la_recta_p5		;6da4
	ret			;6da6
dibuja_la_recta_p9:
	ld h,d			;6da7
	ld l,e			;6da8
	ld c,020h		;6da9   ; la linea entera
	jp dibuja_la_recta_p3		;6dab
dibuja_la_recta_p10:
	ld h,d			;6dae
	ld l,e			;6daf
	ld c,020h		;6db0   ; la linea entera
	jp dibuja_la_recta_p7		;6db2
rellena_los_huecos:		; los dos bordes girados
	ld hl,0c400h		;6db5   ; el de un lado
	call rellena_un_borde		;6db8   ; las lineas que no han salido, entre sus vecinas
	ld hl,0c500h		;6dbb   ; y el del otro
rellena_un_borde:		; las lineas que no han salido, entre sus vecinas
	push hl			;6dbe
	push hl			;6dbf
rellena_un_borde_p1:
	ld a,(hl)			;6dc0   ; el otro borde, ya girado
	inc l			;6dc1
	inc l			;6dc2
	and a			;6dc3   ; vacia
	jr z,rellena_un_borde_p1		;6dc4
	ex de,hl			;6dc6
	pop hl			;6dc7
	push de			;6dc8
	ld bc,000fdh		;6dc9   ; desde el final
	add hl,bc			;6dcc
rellena_un_borde_p2:
	inc b			;6dcd
	dec l			;6dce   ; hacia atras, de dos en dos
	ld a,(hl)			;6dcf
	dec l			;6dd0
	and a			;6dd1   ; vacia
	jr z,rellena_un_borde_p2		;6dd2
	push hl			;6dd4
	dec b			;6dd5
	jr z,rellena_un_borde_p4		;6dd6
	inc l			;6dd8
	ld e,(hl)			;6dd9
	inc l			;6dda
	ld d,(hl)			;6ddb   ; la ultima linea buena
	inc l			;6ddc
rellena_un_borde_p3:
	ld (hl),e			;6ddd   ; la ultima, repetida
	inc l			;6dde
	ld (hl),d			;6ddf
	inc l			;6de0
	djnz rellena_un_borde_p3		;6de1
rellena_un_borde_p4:
	pop hl			;6de3
rellena_un_borde_p5:
	dec l			;6de4
	ld a,(hl)			;6de5
	dec l			;6de6
	and a			;6de7   ; vacia
	jr nz,rellena_un_borde_p7		;6de8
	dec l			;6dea
	or (hl)			;6deb   ; dos vacias seguidas?
	jr z,rellena_un_borde_p9		;6dec
	ld c,(hl)			;6dee
	inc l			;6def
	ld b,(hl)			;6df0
	inc l			;6df1
	inc l			;6df2
	inc l			;6df3
	ld e,(hl)			;6df4   ; la vecina de abajo
	inc l			;6df5
	ld d,(hl)			;6df6
	ex de,hl			;6df7
	add hl,bc			;6df8
	sra h		;6df9   ; la media de las dos
	rr l		;6dfb
	ex de,hl			;6dfd
rellena_un_borde_p6:
	dec l			;6dfe
	dec l			;6dff
	ld (hl),d			;6e00   ; la que faltaba
	dec l			;6e01
	ld (hl),e			;6e02
	dec l			;6e03
rellena_un_borde_p7:
	pop de			;6e04
	push de			;6e05
	push hl			;6e06
	and a			;6e07
	sbc hl,de		;6e08   ; ha llegado al principio?
	pop hl			;6e0a
	jr nc,rellena_un_borde_p5		;6e0b
	pop de			;6e0d
	dec l			;6e0e
	dec l			;6e0f
	pop de			;6e10
	push hl			;6e11
	exx			;6e12
	pop ix		;6e13   ; las dos primeras
rellena_un_borde_p8:
	ld l,(ix+007h)		;6e15   ; la de al lado
	ld h,(ix+008h)		;6e18
	ld e,(ix+00fh)		;6e1b   ; menos la de dos mas alla
	ld d,(ix+010h)		;6e1e
	add hl,hl			;6e21   ; y dos mas, siguiendo la cuesta
	and a			;6e22
	sbc hl,de		;6e23
	ld (ix-001h),l		;6e25   ; una linea mas
	ld (ix+000h),h		;6e28
	dec ix		;6e2b
	dec ix		;6e2d
	push ix		;6e2f
	exx			;6e31
	pop hl			;6e32
	and a			;6e33
	sbc hl,de		;6e34
	exx			;6e36
	jr nc,rellena_un_borde_p8		;6e37
	ret			;6e39
rellena_un_borde_p9:
	ld a,004h		;6e3a
	add a,l			;6e3c   ; la de dos mas alla
	ld l,a			;6e3d
	ld e,(hl)			;6e3e
	inc hl			;6e3f
	ld d,(hl)			;6e40
	jr rellena_un_borde_p6		;6e41
gira_3_izquierda:		; los dos bordes, a la mitad
	ld e,000h		;6e43   ; la parte baja
	ld h,0c4h		;6e45   ; donde queda girado
	exx			;6e47
	ld bc,00000h		;6e48   ; desde la linea de mas cerca
	ld hl,0c37fh		;6e4b   ; el borde izquierdo
	call gira_un_borde_3_izquierda		;6e4e   ; linea a linea
	ld e,000h		;6e51
	ld h,0c5h		;6e53   ; donde queda girado
	exx			;6e55
	ld bc,00000h		;6e56
	ld hl,0c3ffh		;6e59   ; y el derecho
gira_un_borde_3_izquierda:		; linea a linea
	ld d,(hl)			;6e5c   ; el borde derecho de la pista en cada linea
	dec l			;6e5d
	ld e,(hl)			;6e5e   ; el borde derecho de la pista en cada linea
	dec l			;6e5f
	ex de,hl			;6e60
	push hl			;6e61
	sra h		;6e62   ; la mitad del desvio
	jr z,gira_un_borde_3_izquierda_p1		;6e64
	jp p,gira_un_borde_3_izquierda_p2		;6e66
gira_un_borde_3_izquierda_p1:
	rr l		;6e69
	ld a,b			;6e6b
	sub l			;6e6c   ; que linea le toca ahora
	jp m,gira_un_borde_3_izquierda_p2		;6e6d
	jr z,gira_un_borde_3_izquierda_p2		;6e70
	add a,a			;6e72   ; dos bytes por linea
	exx			;6e73
	add a,e			;6e74
	ld l,a			;6e75
	exx			;6e76
	ld a,b			;6e77
	srl a		;6e78   ; y cuanto se corre
	pop hl			;6e7a
	add a,l			;6e7b
	exx			;6e7c
	ld (hl),a			;6e7d
	inc l			;6e7e
	exx			;6e7f
	ld a,h			;6e80
	adc a,c			;6e81   ; con lo que se lleva
	exx			;6e82
	ld (hl),a			;6e83
	exx			;6e84
	ex de,hl			;6e85
	inc b			;6e86
	bit 6,b		;6e87   ; 64 lineas
	jp z,gira_un_borde_3_izquierda		;6e89   ; linea a linea
	ret			;6e8c
gira_un_borde_3_izquierda_p2:
	pop hl			;6e8d
	ex de,hl			;6e8e
	inc b			;6e8f
	bit 6,b		;6e90   ; fuera: 64 lineas
	jp z,gira_un_borde_3_izquierda		;6e92   ; linea a linea
	ret			;6e95
dibuja_3_izquierda:		; la carretera, inclinada
	ld hl,0d800h		;6e96   ; donde se monta la carretera
	ld (hl),l			;6e99   ; donde se monta la carretera
	ld l,008h		;6e9a
	ld (hl),000h		;6e9c   ; donde se monta la carretera
	ld a,017h		;6e9e   ; el cielo, en diagonal
	ld bc,010ffh		;6ea0   ; dos caracteres por fila
dibuja_3_izquierda_p1:
	ld l,a			;6ea3
dibuja_3_izquierda_p2:
	ld (hl),c			;6ea4   ; vacio
	dec l			;6ea5
	jp nz,dibuja_3_izquierda_p2		;6ea6
	ld (hl),c			;6ea9
	inc h			;6eaa
	add a,b			;6eab   ; dos caracteres mas
	jp nc,dibuja_3_izquierda_p1		;6eac
dibuja_3_izquierda_p3:
	ld (hl),c			;6eaf
	inc l			;6eb0
	jp nz,dibuja_3_izquierda_p3		;6eb1
	ld de,0d801h		;6eb4   ; donde se monta la carretera
	exx			;6eb7
	ld hl,0c4fdh		;6eb8   ; un borde
	ld bc,00f01h		;6ebb   ; hasta donde llega
	ld de,dibuja_3_izquierda_el_otro_borde		;6ebe   ; al acabar, el otro
	push de			;6ec1
dibuja_3_izquierda_p4:
	ld e,(hl)			;6ec2   ; un borde, ya girado
	dec l			;6ec3
	ld a,(hl)			;6ec4   ; un borde, ya girado
	dec l			;6ec5
	add a,080h		;6ec6   ; desde el centro
	ld d,a			;6ec8
	ld a,e			;6ec9
	adc a,000h		;6eca   ; fuera?
	jp m,dibuja_3_izquierda_p8		;6ecc
	jp nz,dibuja_3_izquierda_p12		;6ecf
	ld a,d			;6ed2
	cp b			;6ed3
	jp nc,dibuja_3_izquierda_p12		;6ed4
	exx			;6ed7
	ld c,a			;6ed8
	and 007h		;6ed9   ; en que punto del caracter
	add a,075h		;6edb   ; media linea de ese
	ld l,a			;6edd
	ld h,091h		;6ede
	ld b,(hl)			;6ee0   ; la vecina de arriba
	ld a,c			;6ee1
dibuja_3_izquierda_p5:
	and 0f8h		;6ee2   ; que caracter
	add a,e			;6ee4
	ld l,a			;6ee5
	ld h,d			;6ee6
	ld (hl),b			;6ee7
	ld bc,00008h		;6ee8   ; los de al lado, vacios
	sub c			;6eeb
	jr c,dibuja_3_izquierda_p7		;6eec
dibuja_3_izquierda_p6:
	ld l,a			;6eee
	ld (hl),b			;6eef
	ld a,l			;6ef0
	sub c			;6ef1
	jp nc,dibuja_3_izquierda_p6		;6ef2
dibuja_3_izquierda_p7:
	exx			;6ef5
dibuja_3_izquierda_p8:
	inc c			;6ef6
	ret m			;6ef7
	ld a,c			;6ef8
	and 003h		;6ef9   ; cada cuatro lineas
	jp z,dibuja_3_izquierda_p10		;6efb
dibuja_3_izquierda_p9:
	exx			;6efe
	inc e			;6eff
	exx			;6f00
	jp dibuja_3_izquierda_p4		;6f01
dibuja_3_izquierda_p10:
	ld a,b			;6f04
	add a,008h		;6f05   ; un caracter mas a la derecha
	jp c,dibuja_3_izquierda_p11		;6f07
	ld b,a			;6f0a
dibuja_3_izquierda_p11:
	ld a,c			;6f0b
	and 007h		;6f0c   ; cada ocho, una fila mas
	jr nz,dibuja_3_izquierda_p9		;6f0e
	exx			;6f10
	ld e,a			;6f11
	inc d			;6f12
	exx			;6f13
	jp dibuja_3_izquierda_p4		;6f14
dibuja_3_izquierda_p12:
	ld a,b			;6f17
	exx			;6f18
	ld b,000h		;6f19   ; fuera de la pantalla
	jp dibuja_3_izquierda_p5		;6f1b
dibuja_3_izquierda_el_otro_borde:		; lo mismo
	ld de,0d801h		;6f1e   ; donde se monta la carretera
	exx			;6f21
	ld hl,0c5fdh		;6f22   ; el otro borde
	ld bc,00f01h		;6f25
dibuja_3_izquierda_el_otro_borde_p1:
	ld e,(hl)			;6f28   ; el otro borde, ya girado
	dec l			;6f29
	ld a,(hl)			;6f2a   ; el otro borde, ya girado
	dec l			;6f2b
	add a,080h		;6f2c   ; desde el centro
	ld d,a			;6f2e
	ld a,e			;6f2f
	adc a,000h		;6f30   ; fuera?
	jp m,dibuja_3_izquierda_el_otro_borde_p9		;6f32
	jp nz,dibuja_3_izquierda_el_otro_borde_p5		;6f35
	ld a,d			;6f38
	cp b			;6f39
	jp nc,dibuja_3_izquierda_el_otro_borde_p5		;6f3a
	exx			;6f3d
	ld c,a			;6f3e
	and 007h		;6f3f   ; en que punto del caracter
	add a,07dh		;6f41   ; media linea de ese
	ld l,a			;6f43
	ld h,091h		;6f44
	ld b,(hl)			;6f46   ; la vecina de arriba
dibuja_3_izquierda_el_otro_borde_p2:
	ld a,c			;6f47
	and 0f8h		;6f48   ; que caracter
	add a,e			;6f4a
	ld l,a			;6f4b
	ld h,d			;6f4c
	ld a,(hl)			;6f4d
	and b			;6f4e   ; borra lo que queda de camino dentro del caracter
	ld (hl),a			;6f4f
	exx			;6f50
	ld a,b			;6f51
	exx			;6f52
	sub c			;6f53
	and 0f8h		;6f54
	jr z,dibuja_3_izquierda_el_otro_borde_p4		;6f56   ; los dos bordes caen en el mismo caracter
	rrca			;6f58
	rrca			;6f59
	rrca			;6f5a
	ld b,a			;6f5b
	ld c,008h		;6f5c
dibuja_3_izquierda_el_otro_borde_p3:
	ld a,l			;6f5e
	add a,c			;6f5f
	ld l,a			;6f60
	ld (hl),000h		;6f61   ; los caracteres de en medio, vacios
	djnz dibuja_3_izquierda_el_otro_borde_p3		;6f63
dibuja_3_izquierda_el_otro_borde_p4:
	exx			;6f65
dibuja_3_izquierda_el_otro_borde_p5:
	inc c			;6f66
	ret m			;6f67
	ld a,c			;6f68
	and 003h		;6f69   ; cada cuatro lineas
	jp z,dibuja_3_izquierda_el_otro_borde_p7		;6f6b
dibuja_3_izquierda_el_otro_borde_p6:
	exx			;6f6e
	inc e			;6f6f
	exx			;6f70
	jp dibuja_3_izquierda_el_otro_borde_p1		;6f71
dibuja_3_izquierda_el_otro_borde_p7:
	ld a,b			;6f74
	add a,008h		;6f75   ; un caracter mas a la derecha
	jp c,dibuja_3_izquierda_el_otro_borde_p8		;6f77
	ld b,a			;6f7a
dibuja_3_izquierda_el_otro_borde_p8:
	ld a,c			;6f7b
	and 007h		;6f7c   ; cada ocho, una fila mas
	jr nz,dibuja_3_izquierda_el_otro_borde_p6		;6f7e
	exx			;6f80
	ld e,a			;6f81
	inc d			;6f82
	exx			;6f83
	jp dibuja_3_izquierda_el_otro_borde_p1		;6f84
dibuja_3_izquierda_el_otro_borde_p9:
	exx			;6f87
	ld bc,00000h		;6f88
	jp dibuja_3_izquierda_el_otro_borde_p2		;6f8b
manda_3_izquierda:		; solo lo que se ve
	ld hl,0d800h		;6f8e   ; donde se monta la carretera
	ld bc,00010h		;6f91   ; dos caracteres, y mas por fila
manda_3_izquierda_p1:
	ld a,h			;6f94
	sub 0d8h		;6f95   ; que fila
	ld d,a			;6f97
	ld e,b			;6f98
	push bc			;6f99
	push de			;6f9a
	push hl			;6f9b
	call 0005ch		;6f9c   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;6f9f
	pop de			;6fa0
	pop bc			;6fa1
	ld a,l			;6fa2
	push hl			;6fa3
	add a,c			;6fa4
	push bc			;6fa5
	ld c,004h		;6fa6
	add a,c			;6fa8
	ld l,a			;6fa9
	ld e,a			;6faa
	call 0005ch		;6fab   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop bc			;6fae
	pop hl			;6faf
	inc h			;6fb0
	ld l,b			;6fb1
	ld a,010h		;6fb2
	add a,c			;6fb4
	ld c,a			;6fb5
	jp nc,manda_3_izquierda_p1		;6fb6
	ld bc,00100h		;6fb9   ; la ultima, entera
	ld de,00f00h		;6fbc
	jp 0005ch		;6fbf   ; BIOS LDIRVM - Block transfers to VRAM from memory
colores_3_izquierda:		; el horizonte y la pista, en diagonal
	ld a,(0c12dh)		;6fc2   ; la hierba contra el cielo
	ld d,a			;6fc5
	ld a,(0c12eh)		;6fc6   ; la pista contra la hierba
	ld e,a			;6fc9
	ld hl,02000h		;6fca   ; el color del caracter 0, linea 0
	ld bc,00010h		;6fcd   ; 16 lineas
	ld a,e			;6fd0
	call 00056h		;6fd1   ; BIOS FILVRM - Fills VRAM with value
	ld l,011h		;6fd4
	ld bc,00003h		;6fd6   ; 3 lineas
	ld a,d			;6fd9
	call 00056h		;6fda   ; BIOS FILVRM - Fills VRAM with value
	ld l,014h		;6fdd
	ld bc,00004h		;6fdf   ; 4 lineas
	ld a,e			;6fe2
	call 00056h		;6fe3   ; BIOS FILVRM - Fills VRAM with value
	ld l,01dh		;6fe6
	ld bc,00003h		;6fe8   ; 3 lineas
	ld a,d			;6feb
	call 00056h		;6fec   ; BIOS FILVRM - Fills VRAM with value
	exx			;6fef
	ld bc,0c0f0h		;6ff0   ; a la derecha, una flecha
	ld d,0fch		;6ff3
	ld hl,00011h		;6ff5
	call tres_rayas_dos_veces		;6ff8   ; el horizonte inclinado
	ld hl,02100h		;6ffb   ; el color del caracter 32, linea 0
	ld bc,00020h		;6ffe   ; 32 bytes
	ld a,e			;7001
	call 00056h		;7002   ; BIOS FILVRM - Fills VRAM with value
	ld l,021h		;7005
	ld bc,00003h		;7007   ; 3 lineas
	ld a,d			;700a
	call 00056h		;700b   ; BIOS FILVRM - Fills VRAM with value
	ld l,024h		;700e
	ld bc,00004h		;7010   ; 4 lineas
	ld a,e			;7013
	call 00056h		;7014   ; BIOS FILVRM - Fills VRAM with value
	ld l,02dh		;7017
	ld bc,00003h		;7019   ; 3 lineas
	ld a,d			;701c
	call 00056h		;701d   ; BIOS FILVRM - Fills VRAM with value
	exx			;7020
	ld hl,00121h		;7021
	call tres_rayas_dos_veces		;7024   ; el horizonte inclinado
	ld hl,02200h		;7027   ; el color del caracter 64, linea 0
	ld bc,00030h		;702a   ; 48 lineas
	ld a,e			;702d
	call 00056h		;702e   ; BIOS FILVRM - Fills VRAM with value
	ld l,031h		;7031
	ld bc,00003h		;7033   ; 3 lineas
	ld a,d			;7036
	call 00056h		;7037   ; BIOS FILVRM - Fills VRAM with value
	ld l,034h		;703a
	ld bc,00004h		;703c   ; 4 lineas
	ld a,e			;703f
	call 00056h		;7040   ; BIOS FILVRM - Fills VRAM with value
	ld l,03dh		;7043
	ld bc,00003h		;7045   ; 3 lineas
	ld a,d			;7048
	call 00056h		;7049   ; BIOS FILVRM - Fills VRAM with value
	exx			;704c
	ld hl,00231h		;704d
	call tres_rayas_dos_veces		;7050   ; el horizonte inclinado
	ld hl,02300h		;7053   ; el color del caracter 96, linea 0
	ld bc,00040h		;7056   ; 64 lineas
	ld a,e			;7059
	call 00056h		;705a   ; BIOS FILVRM - Fills VRAM with value
	ld l,041h		;705d
	ld bc,00003h		;705f   ; 3 lineas
	ld a,d			;7062
	call 00056h		;7063   ; BIOS FILVRM - Fills VRAM with value
	ld l,044h		;7066
	ld bc,00004h		;7068   ; 4 lineas
	ld a,e			;706b
	call 00056h		;706c   ; BIOS FILVRM - Fills VRAM with value
	ld l,04dh		;706f
	ld bc,00003h		;7071   ; 3 lineas
	ld a,d			;7074
	call 00056h		;7075   ; BIOS FILVRM - Fills VRAM with value
	exx			;7078
	ld hl,00341h		;7079
	call tres_rayas_dos_veces		;707c   ; el horizonte inclinado
	ld hl,02410h		;707f   ; el color del caracter 130, linea 0
	ld bc,00002h		;7082   ; 2 lineas
	ld a,e			;7085
	call 00056h		;7086   ; BIOS FILVRM - Fills VRAM with value
	ld l,018h		;7089
	ld bc,00004h		;708b   ; 4 lineas
	ld a,e			;708e
	call 00056h		;708f   ; BIOS FILVRM - Fills VRAM with value
	ld l,020h		;7092
	ld bc,00030h		;7094   ; 48 lineas
	ld a,e			;7097
	call 00056h		;7098   ; BIOS FILVRM - Fills VRAM with value
	ld l,051h		;709b
	ld bc,00003h		;709d   ; 3 lineas
	ld a,d			;70a0
	call 00056h		;70a1   ; BIOS FILVRM - Fills VRAM with value
	ld l,054h		;70a4
	ld bc,00004h		;70a6   ; 4 lineas
	ld a,e			;70a9
	call 00056h		;70aa   ; BIOS FILVRM - Fills VRAM with value
	ld l,05dh		;70ad
	ld bc,00003h		;70af   ; 3 lineas
	ld a,d			;70b2
	call 00056h		;70b3   ; BIOS FILVRM - Fills VRAM with value
	exx			;70b6
	ld hl,00451h		;70b7
	call tres_rayas_dos_veces		;70ba   ; el horizonte inclinado
	ld hl,02530h		;70bd   ; el color del caracter 166, linea 0
	ld bc,00002h		;70c0   ; 2 lineas
	ld a,e			;70c3
	call 00056h		;70c4   ; BIOS FILVRM - Fills VRAM with value
	ld l,038h		;70c7
	ld bc,00004h		;70c9   ; 4 lineas
	ld a,e			;70cc
	call 00056h		;70cd   ; BIOS FILVRM - Fills VRAM with value
	ld l,040h		;70d0
	ld bc,00020h		;70d2   ; 32 bytes
	ld a,e			;70d5
	call 00056h		;70d6   ; BIOS FILVRM - Fills VRAM with value
	ld l,061h		;70d9
	ld bc,00003h		;70db   ; 3 lineas
	ld a,d			;70de
	call 00056h		;70df   ; BIOS FILVRM - Fills VRAM with value
	ld l,064h		;70e2
	ld bc,00004h		;70e4   ; 4 lineas
	ld a,e			;70e7
	call 00056h		;70e8   ; BIOS FILVRM - Fills VRAM with value
	ld l,06dh		;70eb
	ld bc,00003h		;70ed   ; 3 lineas
	ld a,d			;70f0
	call 00056h		;70f1   ; BIOS FILVRM - Fills VRAM with value
	exx			;70f4
	ld hl,00561h		;70f5
	call tres_rayas_dos_veces		;70f8   ; el horizonte inclinado
	ld hl,02650h		;70fb   ; el color del caracter 202, linea 0
	ld bc,00002h		;70fe   ; 2 lineas
	ld a,e			;7101
	call 00056h		;7102   ; BIOS FILVRM - Fills VRAM with value
	ld l,058h		;7105
	ld bc,00004h		;7107   ; 4 lineas
	ld a,e			;710a
	call 00056h		;710b   ; BIOS FILVRM - Fills VRAM with value
	ld l,060h		;710e
	ld bc,00010h		;7110   ; 16 lineas
	ld a,e			;7113
	call 00056h		;7114   ; BIOS FILVRM - Fills VRAM with value
	ld l,071h		;7117
	ld bc,00003h		;7119   ; 3 lineas
	ld a,d			;711c
	call 00056h		;711d   ; BIOS FILVRM - Fills VRAM with value
	ld l,074h		;7120
	ld bc,00004h		;7122   ; 4 lineas
	ld a,e			;7125
	call 00056h		;7126   ; BIOS FILVRM - Fills VRAM with value
	ld l,07dh		;7129
	ld bc,00003h		;712b   ; 3 lineas
	ld a,d			;712e
	call 00056h		;712f   ; BIOS FILVRM - Fills VRAM with value
	exx			;7132
	ld hl,00671h		;7133
	call tres_rayas_dos_veces		;7136   ; el horizonte inclinado
	ld hl,02770h		;7139   ; el color del caracter 238, linea 0
	ld bc,00002h		;713c   ; 2 lineas
	ld a,e			;713f
	call 00056h		;7140   ; BIOS FILVRM - Fills VRAM with value
	ld l,078h		;7143
	ld bc,00004h		;7145   ; 4 lineas
	ld a,e			;7148
	call 00056h		;7149   ; BIOS FILVRM - Fills VRAM with value
	ld l,081h		;714c
	ld bc,00003h		;714e   ; 3 lineas
	ld a,d			;7151
	call 00056h		;7152   ; BIOS FILVRM - Fills VRAM with value
	ld l,084h		;7155
	ld bc,00002h		;7157   ; 2 lineas
	ld a,e			;715a
	call 00056h		;715b   ; BIOS FILVRM - Fills VRAM with value
	ld l,08dh		;715e
	ld bc,00002h		;7160   ; 2 lineas
	ld a,d			;7163
	call 00056h		;7164   ; BIOS FILVRM - Fills VRAM with value
	exx			;7167
	ld hl,00781h		;7168
	call tres_rayas_dos_veces		;716b   ; el horizonte inclinado
	ld a,(0c12fh)		;716e   ; el color del cielo
	ld e,a			;7171
	exx			;7172
	ld hl,00891h		;7173
	call tres_rayas_dos_veces		;7176   ; el horizonte inclinado
	ld hl,02892h		;7179   ; el color del caracter 274, linea 2
	ld bc,00002h		;717c   ; 2 lineas
	ld a,d			;717f
	call 00056h		;7180   ; BIOS FILVRM - Fills VRAM with value
	ld l,09bh		;7183
	ld bc,00002h		;7185   ; 2 lineas
	ld a,e			;7188
	call 00056h		;7189   ; BIOS FILVRM - Fills VRAM with value
	ld l,09dh		;718c
	ld bc,00003h		;718e   ; 3 lineas
	ld a,d			;7191
	call 00056h		;7192   ; BIOS FILVRM - Fills VRAM with value
	ld l,0a5h		;7195
	ld bc,00003h		;7197   ; 3 lineas
	ld a,e			;719a
	call 00056h		;719b   ; BIOS FILVRM - Fills VRAM with value
	ld l,0afh		;719e
	ld a,e			;71a0
	call 0004dh		;71a1   ; BIOS WRTVRM - Writes data in VRAM
	exx			;71a4
	ld hl,009a1h		;71a5
	call tres_rayas_dos_veces		;71a8   ; el horizonte inclinado
	ld hl,029a0h		;71ab   ; el color del caracter 308, linea 0
	ld a,e			;71ae
	call 0004dh		;71af   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;71b2
	ld bc,00003h		;71b3   ; 3 lineas
	ld a,d			;71b6
	call 00056h		;71b7   ; BIOS FILVRM - Fills VRAM with value
	ld l,0a8h		;71ba
	ld bc,00005h		;71bc   ; 5 lineas
	ld a,e			;71bf
	call 00056h		;71c0   ; BIOS FILVRM - Fills VRAM with value
	ld l,0adh		;71c3
	ld bc,00003h		;71c5   ; 3 lineas
	ld a,d			;71c8
	call 00056h		;71c9   ; BIOS FILVRM - Fills VRAM with value
	ld l,0b1h		;71cc
	ld bc,0000fh		;71ce   ; 15 lineas
	ld a,e			;71d1
	call 00056h		;71d2   ; BIOS FILVRM - Fills VRAM with value
	ld l,0c5h		;71d5
	ld bc,00003h		;71d7   ; 3 lineas
	ld a,e			;71da
	call 00056h		;71db   ; BIOS FILVRM - Fills VRAM with value
	ld l,0cfh		;71de
	ld a,e			;71e0
	call 0004dh		;71e1   ; BIOS WRTVRM - Writes data in VRAM
	exx			;71e4
	ld hl,00ab1h		;71e5
	call tres_rayas_dos_veces		;71e8   ; el horizonte inclinado
	ld hl,02ab0h		;71eb   ; el color del caracter 342, linea 0
	ld a,e			;71ee
	call 0004dh		;71ef   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;71f2
	ld bc,00003h		;71f3   ; 3 lineas
	ld a,d			;71f6
	call 00056h		;71f7   ; BIOS FILVRM - Fills VRAM with value
	ld l,0b8h		;71fa
	ld bc,00005h		;71fc   ; 5 lineas
	ld a,e			;71ff
	call 00056h		;7200   ; BIOS FILVRM - Fills VRAM with value
	ld l,0bdh		;7203
	ld bc,00003h		;7205   ; 3 lineas
	ld a,d			;7208
	call 00056h		;7209   ; BIOS FILVRM - Fills VRAM with value
	ld l,0c0h		;720c
	ld bc,00020h		;720e   ; 32 bytes
	ld a,e			;7211
	call 00056h		;7212   ; BIOS FILVRM - Fills VRAM with value
	ld l,0e5h		;7215
	ld bc,00003h		;7217   ; 3 lineas
	ld a,e			;721a
	call 00056h		;721b   ; BIOS FILVRM - Fills VRAM with value
	ld l,0efh		;721e
	ld a,e			;7220
	call 0004dh		;7221   ; BIOS WRTVRM - Writes data in VRAM
	exx			;7224
	ld hl,00bc1h		;7225
	call tres_rayas_dos_veces		;7228   ; el horizonte inclinado
	ld hl,02bc0h		;722b   ; el color del caracter 376, linea 0
	ld a,e			;722e
	call 0004dh		;722f   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;7232
	ld bc,00003h		;7233   ; 3 lineas
	ld a,d			;7236
	call 00056h		;7237   ; BIOS FILVRM - Fills VRAM with value
	ld l,0c8h		;723a
	ld bc,00005h		;723c   ; 5 lineas
	ld a,e			;723f
	call 00056h		;7240   ; BIOS FILVRM - Fills VRAM with value
	ld l,0cdh		;7243
	ld bc,00003h		;7245   ; 3 lineas
	ld a,d			;7248
	call 00056h		;7249   ; BIOS FILVRM - Fills VRAM with value
	ld l,0d0h		;724c
	ld bc,00030h		;724e   ; 48 lineas
	ld a,e			;7251
	call 00056h		;7252   ; BIOS FILVRM - Fills VRAM with value
	exx			;7255
	ld hl,00cd1h		;7256
	call tres_rayas_dos_veces		;7259   ; el horizonte inclinado
	ld hl,02cd0h		;725c   ; el color del caracter 410, linea 0
	ld a,e			;725f
	call 0004dh		;7260   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;7263
	ld bc,00003h		;7264   ; 3 lineas
	ld a,d			;7267
	call 00056h		;7268   ; BIOS FILVRM - Fills VRAM with value
	ld l,0d8h		;726b
	ld bc,00005h		;726d   ; 5 lineas
	ld a,e			;7270
	call 00056h		;7271   ; BIOS FILVRM - Fills VRAM with value
	ld l,0ddh		;7274
	ld bc,00003h		;7276   ; 3 lineas
	ld a,d			;7279
	call 00056h		;727a   ; BIOS FILVRM - Fills VRAM with value
	ld l,0e0h		;727d
	ld bc,00020h		;727f   ; 32 bytes
	ld a,e			;7282
	call 00056h		;7283   ; BIOS FILVRM - Fills VRAM with value
	exx			;7286
	ld hl,00de1h		;7287
	call tres_rayas_dos_veces		;728a   ; el horizonte inclinado
	ld hl,02de0h		;728d   ; el color del caracter 444, linea 0
	ld a,e			;7290
	call 0004dh		;7291   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;7294
	ld bc,00003h		;7295   ; 3 lineas
	ld a,d			;7298
	call 00056h		;7299   ; BIOS FILVRM - Fills VRAM with value
	ld l,0e8h		;729c
	ld bc,00005h		;729e   ; 5 lineas
	ld a,e			;72a1
	call 00056h		;72a2   ; BIOS FILVRM - Fills VRAM with value
	ld l,0edh		;72a5
	ld bc,00003h		;72a7   ; 3 lineas
	ld a,d			;72aa
	call 00056h		;72ab   ; BIOS FILVRM - Fills VRAM with value
	ld l,0f0h		;72ae
	ld bc,00010h		;72b0   ; 16 lineas
	ld a,e			;72b3
	call 00056h		;72b4   ; BIOS FILVRM - Fills VRAM with value
	exx			;72b7
	ld hl,00ef1h		;72b8
	call tres_rayas_dos_veces		;72bb   ; el horizonte inclinado
	ld hl,02ef0h		;72be   ; el color del caracter 478, linea 0
	ld a,e			;72c1
	call 0004dh		;72c2   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;72c5
	ld bc,00003h		;72c6   ; 3 lineas
	ld a,d			;72c9
	call 00056h		;72ca   ; BIOS FILVRM - Fills VRAM with value
	ld l,0f8h		;72cd
	ld bc,00005h		;72cf   ; 5 lineas
	ld a,e			;72d2
	call 00056h		;72d3   ; BIOS FILVRM - Fills VRAM with value
	ld l,0fdh		;72d6
	ld bc,00003h		;72d8   ; 3 lineas
	ld a,d			;72db
	jp 00056h		;72dc   ; BIOS FILVRM - Fills VRAM with value
tres_rayas_dos_veces:		; el horizonte inclinado
	ld a,b			;72df
	call 0004dh		;72e0   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;72e3
	ld a,c			;72e4
	call 0004dh		;72e5   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;72e8
	ld a,d			;72e9
	call 0004dh		;72ea   ; BIOS WRTVRM - Writes data in VRAM
	ld a,l			;72ed
	add a,00ah		;72ee   ; ocho mas alla
	ld l,a			;72f0
	ld a,b			;72f1
	call 0004dh		;72f2   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;72f5
	ld a,c			;72f6
	call 0004dh		;72f7   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;72fa
	ld a,d			;72fb
	call 0004dh		;72fc   ; BIOS WRTVRM - Writes data in VRAM
	exx			;72ff
	ret			;7300
endereza_3_izquierda:		; los colores, a los de la segunda
	ld a,(0c12dh)		;7301   ; el color de la hierba contra el cielo
	ld d,a			;7304
	ld a,(0c12fh)		;7305   ; el cielo
	ld e,a			;7308
	ld hl,02000h		;7309   ; el color del caracter 0, linea 0
	ld bc,00020h		;730c   ; 32 bytes
	ld a,e			;730f
	call 00056h		;7310   ; BIOS FILVRM - Fills VRAM with value
	inc h			;7313
	ld bc,00030h		;7314   ; 48 lineas
	ld a,e			;7317
	call 00056h		;7318   ; BIOS FILVRM - Fills VRAM with value
	inc h			;731b
	ld bc,00040h		;731c   ; 64 lineas
	ld a,e			;731f
	call 00056h		;7320   ; BIOS FILVRM - Fills VRAM with value
	inc h			;7323
	ld bc,00005h		;7324   ; 5 lineas
	ld a,e			;7327
	call 00056h		;7328   ; BIOS FILVRM - Fills VRAM with value
	ld l,005h		;732b
	ld a,d			;732d
	call 0004dh		;732e   ; BIOS WRTVRM - Writes data in VRAM
	ld l,008h		;7331
	ld bc,00048h		;7333   ; 72 lineas
	ld a,e			;7336
	call 00056h		;7337   ; BIOS FILVRM - Fills VRAM with value
	ld l,00fh		;733a
	ld a,d			;733c
	call 0004dh		;733d   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,02410h		;7340   ; el color del caracter 130, linea 0
	ld a,e			;7343
	call 0004dh		;7344   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;7347
	ld a,d			;7348
	call 0004dh		;7349   ; BIOS WRTVRM - Writes data in VRAM
	ld l,018h		;734c
	ld bc,00003h		;734e   ; 3 lineas
	ld a,e			;7351
	call 00056h		;7352   ; BIOS FILVRM - Fills VRAM with value
	ld l,01bh		;7355
	ld a,d			;7357
	call 0004dh		;7358   ; BIOS WRTVRM - Writes data in VRAM
	ld l,020h		;735b
	ld bc,00005h		;735d   ; 5 lineas
	ld a,e			;7360
	call 00056h		;7361   ; BIOS FILVRM - Fills VRAM with value
	ld l,025h		;7364
	ld a,d			;7366
	call 0004dh		;7367   ; BIOS WRTVRM - Writes data in VRAM
	ld l,028h		;736a
	ld bc,00038h		;736c   ; 56 lineas
	ld a,e			;736f
	call 00056h		;7370   ; BIOS FILVRM - Fills VRAM with value
	ld l,02fh		;7373
	ld a,d			;7375
	call 0004dh		;7376   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,02530h		;7379   ; el color del caracter 166, linea 0
	ld a,e			;737c
	call 0004dh		;737d   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;7380
	ld a,d			;7381
	call 0004dh		;7382   ; BIOS WRTVRM - Writes data in VRAM
	ld l,038h		;7385
	ld bc,00003h		;7387   ; 3 lineas
	ld a,e			;738a
	call 00056h		;738b   ; BIOS FILVRM - Fills VRAM with value
	ld l,03bh		;738e
	ld a,d			;7390
	call 0004dh		;7391   ; BIOS WRTVRM - Writes data in VRAM
	ld l,040h		;7394
	ld bc,00005h		;7396   ; 5 lineas
	ld a,e			;7399
	call 00056h		;739a   ; BIOS FILVRM - Fills VRAM with value
	ld l,045h		;739d
	ld a,d			;739f
	call 0004dh		;73a0   ; BIOS WRTVRM - Writes data in VRAM
	ld l,048h		;73a3
	ld bc,00028h		;73a5   ; 40 lineas
	ld a,e			;73a8
	call 00056h		;73a9   ; BIOS FILVRM - Fills VRAM with value
	ld l,04fh		;73ac
	ld a,d			;73ae
	call 0004dh		;73af   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,02650h		;73b2   ; el color del caracter 202, linea 0
	ld a,e			;73b5
	call 0004dh		;73b6   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;73b9
	ld a,d			;73ba
	call 0004dh		;73bb   ; BIOS WRTVRM - Writes data in VRAM
	ld l,058h		;73be
	ld bc,00003h		;73c0   ; 3 lineas
	ld a,e			;73c3
	call 00056h		;73c4   ; BIOS FILVRM - Fills VRAM with value
	ld l,05bh		;73c7
	ld a,d			;73c9
	call 0004dh		;73ca   ; BIOS WRTVRM - Writes data in VRAM
	ld l,060h		;73cd
	ld bc,00005h		;73cf   ; 5 lineas
	ld a,e			;73d2
	call 00056h		;73d3   ; BIOS FILVRM - Fills VRAM with value
	ld l,065h		;73d6
	ld a,d			;73d8
	call 0004dh		;73d9   ; BIOS WRTVRM - Writes data in VRAM
	ld l,068h		;73dc
	ld bc,00018h		;73de   ; 24 lineas
	ld a,e			;73e1
	call 00056h		;73e2   ; BIOS FILVRM - Fills VRAM with value
	ld l,06fh		;73e5
	ld a,d			;73e7
	call 0004dh		;73e8   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,02770h		;73eb   ; el color del caracter 238, linea 0
	ld a,e			;73ee
	call 0004dh		;73ef   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;73f2
	ld a,d			;73f3
	call 0004dh		;73f4   ; BIOS WRTVRM - Writes data in VRAM
	ld l,078h		;73f7
	ld bc,00003h		;73f9   ; 3 lineas
	ld a,e			;73fc
	call 00056h		;73fd   ; BIOS FILVRM - Fills VRAM with value
	ld l,07bh		;7400
	ld a,d			;7402
	call 0004dh		;7403   ; BIOS WRTVRM - Writes data in VRAM
	ld l,081h		;7406
	ld bc,00004h		;7408   ; 4 lineas
	ld a,e			;740b
	call 00056h		;740c   ; BIOS FILVRM - Fills VRAM with value
	ld l,085h		;740f
	ld a,d			;7411
	call 0004dh		;7412   ; BIOS WRTVRM - Writes data in VRAM
	ld l,08dh		;7415
	ld bc,00002h		;7417   ; 2 lineas
	ld a,e			;741a
	call 00056h		;741b   ; BIOS FILVRM - Fills VRAM with value
	ld l,08fh		;741e
	ld a,d			;7420
	call 0004dh		;7421   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,00891h		;7424
endereza_3_izquierda_p1:
	xor a			;7427
	ld bc,00003h		;7428   ; 3 lineas
	call 00056h		;742b   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;742e
	add a,00ch		;742f
	ld l,a			;7431
	xor a			;7432
	ld bc,00003h		;7433   ; 3 lineas
	call 00056h		;7436   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;7439
	add a,004h		;743a
	jr c,endereza_3_izquierda_p2		;743c
	ld l,a			;743e
	inc h			;743f
	jp endereza_3_izquierda_p1		;7440
endereza_3_izquierda_p2:
	ld a,(0c12eh)		;7443   ; el color de la pista contra la hierba
	ld e,a			;7446
	ld hl,02892h		;7447   ; el color del caracter 274, linea 2
	ld bc,00002h		;744a   ; 2 lineas
	ld a,e			;744d
	call 00056h		;744e   ; BIOS FILVRM - Fills VRAM with value
	ld l,09bh		;7451
	ld a,d			;7453
	call 0004dh		;7454   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;7457
	ld bc,00004h		;7458   ; 4 lineas
	ld a,e			;745b
	call 00056h		;745c   ; BIOS FILVRM - Fills VRAM with value
	ld l,0a5h		;745f
	ld a,d			;7461
	call 0004dh		;7462   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;7465
	ld bc,00002h		;7466   ; 2 lineas
	ld a,e			;7469
	call 00056h		;746a   ; BIOS FILVRM - Fills VRAM with value
	ld l,0afh		;746d
	ld a,d			;746f
	call 0004dh		;7470   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,029a0h		;7473   ; el color del caracter 308, linea 0
	ld bc,00010h		;7476   ; 16 lineas
	ld a,e			;7479
	call 00056h		;747a   ; BIOS FILVRM - Fills VRAM with value
	ld l,0b1h		;747d
	ld a,d			;747f
	call 0004dh		;7480   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;7483
	ld bc,00006h		;7484   ; 6 lineas
	ld a,e			;7487
	call 00056h		;7488   ; BIOS FILVRM - Fills VRAM with value
	ld l,0bbh		;748b
	ld a,d			;748d
	call 0004dh		;748e   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;7491
	ld bc,00004h		;7492   ; 4 lineas
	ld a,e			;7495
	call 00056h		;7496   ; BIOS FILVRM - Fills VRAM with value
	ld l,0c5h		;7499
	ld a,d			;749b
	call 0004dh		;749c   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;749f
	ld bc,00002h		;74a0   ; 2 lineas
	ld a,e			;74a3
	call 00056h		;74a4   ; BIOS FILVRM - Fills VRAM with value
	ld l,0cfh		;74a7
	ld a,d			;74a9
	call 0004dh		;74aa   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,02ab0h		;74ad   ; el color del caracter 342, linea 0
	ld bc,00020h		;74b0   ; 32 bytes
	ld a,e			;74b3
	call 00056h		;74b4   ; BIOS FILVRM - Fills VRAM with value
	ld l,0d1h		;74b7
	ld a,d			;74b9
	call 0004dh		;74ba   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;74bd
	ld bc,00006h		;74be   ; 6 lineas
	ld a,e			;74c1
	call 00056h		;74c2   ; BIOS FILVRM - Fills VRAM with value
	ld l,0dbh		;74c5
	ld a,d			;74c7
	call 0004dh		;74c8   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;74cb
	ld bc,00004h		;74cc   ; 4 lineas
	ld a,e			;74cf
	call 00056h		;74d0   ; BIOS FILVRM - Fills VRAM with value
	ld l,0e5h		;74d3
	ld a,d			;74d5
	call 0004dh		;74d6   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;74d9
	ld bc,00002h		;74da   ; 2 lineas
	ld a,e			;74dd
	call 00056h		;74de   ; BIOS FILVRM - Fills VRAM with value
	ld l,0efh		;74e1
	ld a,d			;74e3
	call 0004dh		;74e4   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,02bc0h		;74e7   ; el color del caracter 376, linea 0
	ld bc,00030h		;74ea   ; 48 lineas
	ld a,e			;74ed
	call 00056h		;74ee   ; BIOS FILVRM - Fills VRAM with value
	ld l,0f1h		;74f1
	ld a,d			;74f3
	call 0004dh		;74f4   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;74f7
	ld bc,00006h		;74f8   ; 6 lineas
	ld a,e			;74fb
	call 00056h		;74fc   ; BIOS FILVRM - Fills VRAM with value
	ld l,0fbh		;74ff
	ld a,d			;7501
	call 0004dh		;7502   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;7505
	ld bc,00004h		;7506   ; 4 lineas
	ld a,e			;7509
	call 00056h		;750a   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02cd0h		;750d   ; el color del caracter 410, linea 0
	ld bc,00030h		;7510   ; 48 lineas
	ld a,e			;7513
	call 00056h		;7514   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02de0h		;7517   ; el color del caracter 444, linea 0
	ld bc,00020h		;751a   ; 32 bytes
	ld a,e			;751d
	call 00056h		;751e   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02ef0h		;7521   ; el color del caracter 478, linea 0
	ld bc,00010h		;7524   ; 16 lineas
	ld a,e			;7527
	jp 00056h		;7528   ; BIOS FILVRM - Fills VRAM with value
cartel_3_izquierda:		; como en recto, pero girado
	call distancia_a_la_pantalla		;752b   ; B, el tamano; C, la linea
	ld a,b			;752e
	and a			;752f
	jp m,esconde_el_sprite		;7530
	ex af,af'			;7533   ; lo guarda en los de repuesto
	jp c,cartel_3_izquierda_p5		;7534
	ex af,af'			;7537   ; y lo recupera
	ld a,c			;7538
	add a,a			;7539   ; la linea, por dos
	add a,000h		;753a
	ld l,a			;753c
	ld h,0c3h		;753d
	ld a,(hl)			;753f
	sub b			;7540
	ld e,a			;7541
	inc l			;7542
	ld a,(hl)			;7543
	sbc a,000h		;7544
	ld d,a			;7546
	ld h,a			;7547
	ld l,e			;7548
	sra d		;7549   ; la mitad
	jr z,cartel_3_izquierda_p1		;754b
	jp p,esconde_el_sprite		;754d
cartel_3_izquierda_p1:
	rr e		;7550
	ld a,040h		;7552   ; en que linea cae
	sub c			;7554
	sub e			;7555
	jp m,esconde_el_sprite		;7556
	jp z,esconde_el_sprite		;7559
	ld d,a			;755c
	ld a,040h		;755d
	sub c			;755f
	srl a		;7560   ; entre 2
	add a,080h		;7562   ; desde el centro
	add a,l			;7564
	ld e,a			;7565
	ld a,h			;7566
	adc a,000h		;7567
	jp nz,esconde_el_sprite		;7569
	ld hl,03820h		;756c   ; el dibujo del de la derecha
	push hl			;756f
	ld hl,0a36fh		;7570   ; un arbusto
	ld a,(0c0f2h)		;7573   ; el color de los arbustos
	ld (0c0f1h),a		;7576   ; el color del cartel
	ld a,(0c0f0h)		;7579   ; a la derecha, una flecha
	and a			;757c   ; se acerca una curva?
	jp z,cartel_3_izquierda_p2		;757d
	ld hl,0a46fh		;7580   ; una flecha
	ld a,(0c0f3h)		;7583   ; el color de las flechas
	ld (0c0f1h),a		;7586   ; el color del cartel
cartel_3_izquierda_p2:
	push hl			;7589
	ld a,040h		;758a   ; en que linea cae
	sub d			;758c
	ld c,a			;758d
	ld a,b			;758e
	ld b,e			;758f
	cp 004h		;7590
	jp nc,cartel_3_izquierda_p3		;7592
	inc a			;7595
cartel_3_izquierda_p3:
	and 0feh		;7596
	ld d,a			;7598
	ld e,004h		;7599
	jp z,cartel_en_recto_p5		;759b
cartel_3_izquierda_p4:
	sla e		;759e
	sub 002h		;75a0
	jp nz,cartel_3_izquierda_p4		;75a2
	jp cartel_en_recto_p5		;75a5
cartel_3_izquierda_p5:
	ex af,af'			;75a8   ; lo guarda en los de repuesto
	ld a,c			;75a9
	add a,a			;75aa   ; por 2
	add a,080h		;75ab
	ld l,a			;75ad
	ld h,0c3h		;75ae
	ld a,(hl)			;75b0
	add a,b			;75b1
	ld e,a			;75b2
	inc l			;75b3
	ld a,(hl)			;75b4
	adc a,000h		;75b5
	ld d,a			;75b7
	ld h,a			;75b8
	ld l,e			;75b9
	sra d		;75ba   ; la mitad
	jr z,cartel_3_izquierda_p6		;75bc
	jp p,esconde_el_sprite		;75be
cartel_3_izquierda_p6:
	rr e		;75c1
	ld a,040h		;75c3   ; en que linea cae
	sub c			;75c5
	sub e			;75c6
	jp m,esconde_el_sprite		;75c7
	jp z,esconde_el_sprite		;75ca
	ld d,a			;75cd
	ld a,040h		;75ce
	sub c			;75d0
	srl a		;75d1   ; entre 2
	add a,080h		;75d3   ; desde el centro
	add a,l			;75d5
	ld e,a			;75d6
	ld a,h			;75d7
	adc a,000h		;75d8
	jp nz,esconde_el_sprite		;75da
	ld hl,03840h		;75dd   ; el dibujo del de la izquierda
	push hl			;75e0
	ld hl,0a2efh		;75e1   ; un arbusto
	ld a,(0c0f2h)		;75e4   ; el color de los arbustos
	ld (0c0f1h),a		;75e7   ; el color del cartel
	ld a,(0c0efh)		;75ea   ; a la izquierda, una flecha
	and a			;75ed   ; se acerca una curva?
	jp z,cartel_3_izquierda_p2		;75ee
	ld hl,0a3efh		;75f1   ; una flecha
	ld a,(0c0f3h)		;75f4   ; el color de las flechas
	ld (0c0f1h),a		;75f7   ; el color del cartel
	jp cartel_3_izquierda_p2		;75fa
horizonte_3_izquierda:		; tambien inclinado
	ld b,a			;75fd
	ex af,af'			;75fe   ; lo guarda en los de repuesto
	ld l,a			;75ff
	ld h,01bh		;7600
	ld a,b			;7602
	srl a		;7603   ; entre 2
	sub 021h		;7605   ; su fila, segun la columna
	ld c,a			;7607
	ld a,(0c117h)		;7608   ; si hay montana, ciudad o nube
	and a			;760b   ; una nube
	ld a,c			;760c
	jp nz,horizonte_3_izquierda_p1		;760d
	sub 020h		;7610
horizonte_3_izquierda_p1:
	call 0004dh		;7612   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;7615
	ex af,af'			;7616   ; y lo recupera
	sub 010h		;7617   ; con el truco de los 32 puntos
	ld d,a			;7619
	rra			;761a   ; entre 2
	and 080h		;761b
	ld e,a			;761d
	ld a,d			;761e
	jp z,horizonte_3_izquierda_p2		;761f
	add a,020h		;7622   ; su sitio de verdad
horizonte_3_izquierda_p2:
	call 0004dh		;7624   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;7627
	inc l			;7628
	ld a,(0c116h)		;7629   ; el color del horizonte
	or e			;762c   ; su color, y el bit
	call 0004dh		;762d   ; BIOS WRTVRM - Writes data in VRAM
	ld de,03860h		;7630
	ld bc,00020h		;7633   ; 32 bytes
	ld a,(0c117h)		;7636   ; si hay montana, ciudad o nube
	cp 001h		;7639   ; una montana?
	jp z,horizonte_3_izquierda_p3		;763b
	jp c,horizonte_en_recto_p4		;763e
	ld hl,0a64fh		;7641   ; la ciudad, inclinada
	jp 0005ch		;7644   ; BIOS LDIRVM - Block transfers to VRAM from memory
horizonte_3_izquierda_p3:
	ld hl,0a56fh		;7647   ; la montana, inclinada
	jp 0005ch		;764a   ; BIOS LDIRVM - Block transfers to VRAM from memory
aceite_3_izquierda:		; girado
	call distancia_a_la_pantalla		;764d   ; a que distancia esta en la pantalla
	ld a,b			;7650
	and a			;7651
	jp m,esconde_el_sprite		;7652
	ld a,c			;7655
	add a,a			;7656   ; por 2
	add a,000h		;7657
	ld l,a			;7659
	ld h,0c3h		;765a   ; el borde de la pista
	ld a,c			;765c
	add a,080h		;765d
	ld e,a			;765f
	ld d,0c0h		;7660
	ld a,(de)			;7662
	add a,(hl)			;7663
	ld e,a			;7664
	inc l			;7665
	ld a,(hl)			;7666
	adc a,000h		;7667
	ld d,a			;7669
	ld h,d			;766a
	ld l,e			;766b
	sra d		;766c   ; la mitad
	jr z,aceite_3_izquierda_p1		;766e
	jp p,esconde_el_sprite		;7670
aceite_3_izquierda_p1:
	rr e		;7673
	ld a,040h		;7675   ; en que linea cae
	sub c			;7677
	sub e			;7678
	jp m,esconde_el_sprite		;7679
	jp z,esconde_el_sprite		;767c
	ex de,hl			;767f   ; la columna, en el centro
	ld l,a			;7680
	ld a,040h		;7681
	sub c			;7683
	srl a		;7684   ; entre 2
	add a,080h		;7686
	add a,e			;7688
	ld e,a			;7689
	ld a,d			;768a
	adc a,000h		;768b
	jp nz,esconde_el_sprite		;768d
	ld d,e			;7690
	ld a,040h		;7691
	sub l			;7693
	ld c,a			;7694
	jp aceite_en_recto_p1		;7695
rival_3_izquierda:		; girado
	call distancia_a_la_pantalla		;7698   ; B, el tamano; C, la linea
	ld a,b			;769b
	and a			;769c
	jp m,esconde_al_rival		;769d   ; sus cuatro sprites
	ld a,c			;76a0
	add a,a			;76a1   ; por 2
	add a,000h		;76a2
	ld l,a			;76a4
	ld h,0c3h		;76a5   ; el borde de la pista
	ld a,c			;76a7
	add a,080h		;76a8
	ld e,a			;76aa
	ld d,0c0h		;76ab
	ld a,(de)			;76ad
	add a,(hl)			;76ae
	ld e,a			;76af
	inc l			;76b0
	ld a,(hl)			;76b1
	adc a,000h		;76b2
	ld d,a			;76b4
	ld h,d			;76b5
	ld l,e			;76b6
	sra d		;76b7   ; la mitad
	jr z,rival_3_izquierda_p1		;76b9
	jp p,esconde_al_rival		;76bb   ; sus cuatro sprites
rival_3_izquierda_p1:
	rr e		;76be
	ld a,040h		;76c0   ; en que linea cae
	sub c			;76c2
	sub e			;76c3
	jp m,esconde_al_rival		;76c4   ; sus cuatro sprites
	jp z,esconde_al_rival		;76c7   ; sus cuatro sprites
	ex de,hl			;76ca   ; la columna, en el centro
	ld l,a			;76cb
	ld a,040h		;76cc
	sub c			;76ce
	srl a		;76cf   ; entre 2
	add a,080h		;76d1
	add a,e			;76d3
	ld e,a			;76d4
	ld a,d			;76d5
	adc a,000h		;76d6
	jp nz,esconde_al_rival		;76d8   ; sus cuatro sprites
	ld d,e			;76db
	ld a,040h		;76dc
	sub l			;76de
	ld c,a			;76df
	ld e,002h		;76e0   ; y su moto, dos mas
	jp pinta_al_rival		;76e2   ; de hasta ocho sprites, segun lo cerca
gira_2_izquierda:		; los dos bordes, un cuarto
	ld e,000h		;76e5
	ld h,0c4h		;76e7   ; donde queda girado
	exx			;76e9
	ld bc,00000h		;76ea   ; desde la linea de mas cerca
	ld hl,0c37fh		;76ed   ; el borde izquierdo
	call gira_un_borde_2_izquierda		;76f0   ; linea a linea
	ld e,000h		;76f3
	ld h,0c5h		;76f5   ; donde queda girado
	exx			;76f7
	ld bc,00000h		;76f8
	ld hl,0c3ffh		;76fb   ; y el derecho
gira_un_borde_2_izquierda:		; linea a linea
	ld d,(hl)			;76fe   ; el borde derecho de la pista en cada linea
	dec l			;76ff
	ld e,(hl)			;7700   ; el borde derecho de la pista en cada linea
	dec l			;7701
	ex de,hl			;7702
	push hl			;7703
	sra h		;7704   ; un cuarto del desvio
	rr l		;7706
	sra h		;7708   ; entre 2
	jr z,gira_un_borde_2_izquierda_p1		;770a
	jp p,gira_un_borde_2_izquierda_p2		;770c
gira_un_borde_2_izquierda_p1:
	rr l		;770f
	ld a,b			;7711
	sub l			;7712   ; que linea le toca ahora
	jp m,gira_un_borde_2_izquierda_p2		;7713
	jr z,gira_un_borde_2_izquierda_p2		;7716
	add a,a			;7718   ; dos bytes por linea
	exx			;7719
	add a,e			;771a
	ld l,a			;771b
	exx			;771c
	ld a,b			;771d
	srl a		;771e   ; y cuanto se corre
	srl a		;7720
	pop hl			;7722
	add a,l			;7723
	exx			;7724
	ld (hl),a			;7725
	inc l			;7726
	exx			;7727
	ld a,h			;7728
	adc a,c			;7729   ; con lo que se lleva
	exx			;772a
	ld (hl),a			;772b
	exx			;772c
	ex de,hl			;772d
	inc b			;772e
	bit 6,b		;772f   ; 64 lineas
	jp z,gira_un_borde_2_izquierda		;7731   ; linea a linea
	ret			;7734
gira_un_borde_2_izquierda_p2:
	pop hl			;7735
	ex de,hl			;7736
	inc b			;7737
	bit 6,b		;7738   ; fuera: 64 lineas
	jp z,gira_un_borde_2_izquierda		;773a   ; linea a linea
	ret			;773d
dibuja_2_izquierda:		; la carretera, inclinada
	ld bc,00900h		;773e
	ld de,0d800h		;7741   ; donde se monta la carretera
	ld hl,0cf00h		;7744   ; el cielo, en diagonal, ya hecho
	ldir		;7747   ; 2304 bytes
	ld hl,0e0ffh		;7749   ; donde se monta la carretera
	ld bc,00400h		;774c
	ldir		;774f   ; 1024 bytes
	ld hl,dibuja_2_izquierda_el_otro_borde		;7751   ; al acabar, el otro borde
	push hl			;7754
	ld de,0d806h		;7755   ; donde se monta la carretera
	exx			;7758
	ld hl,0c4c3h		;7759   ; un borde
	ld bc,0071eh		;775c
dibuja_2_izquierda_p1:
	ld e,(hl)			;775f   ; un borde, ya girado
	dec l			;7760
	ld a,(hl)			;7761   ; un borde, ya girado
	dec l			;7762
	add a,080h		;7763   ; desde el centro
	ld d,a			;7765
	ld a,e			;7766
	adc a,000h		;7767   ; fuera?
	jp m,dibuja_2_izquierda_p5		;7769
	jp nz,dibuja_2_izquierda_p7		;776c
	ld a,d			;776f
	cp b			;7770
	jp nc,dibuja_2_izquierda_p7		;7771
	exx			;7774
	ld c,a			;7775
	and 007h		;7776   ; en que punto del caracter
	add a,075h		;7778   ; media linea de ese
	ld l,a			;777a
	ld h,091h		;777b
	ld b,(hl)			;777d   ; la vecina de arriba
	ld a,c			;777e
dibuja_2_izquierda_p2:
	and 0f8h		;777f   ; que caracter
	add a,e			;7781
	ld l,a			;7782
	ld h,d			;7783
	ld (hl),b			;7784
	ld bc,00008h		;7785   ; los de al lado, vacios
	sub c			;7788
	jr c,dibuja_2_izquierda_p4		;7789
dibuja_2_izquierda_p3:
	ld l,a			;778b
	ld (hl),b			;778c
	ld a,l			;778d
	sub c			;778e
	jp nc,dibuja_2_izquierda_p3		;778f
dibuja_2_izquierda_p4:
	exx			;7792
dibuja_2_izquierda_p5:
	inc c			;7793
	ret m			;7794
	ld a,c			;7795
	rrca			;7796
	jr c,dibuja_2_izquierda_p6		;7797
	ld a,b			;7799
	add a,008h		;779a   ; un caracter mas a la derecha
	jr c,dibuja_2_izquierda_p6		;779c
	ld b,a			;779e
dibuja_2_izquierda_p6:
	exx			;779f
	inc e			;77a0
	bit 3,e		;77a1   ; cada ocho, una fila mas
	exx			;77a3
	jp z,dibuja_2_izquierda_p1		;77a4
	exx			;77a7
	ld e,000h		;77a8
	inc d			;77aa
	exx			;77ab
	jp dibuja_2_izquierda_p1		;77ac
dibuja_2_izquierda_p7:
	ld a,b			;77af
	exx			;77b0
	ld b,000h		;77b1   ; fuera de la pantalla
	jp dibuja_2_izquierda_p2		;77b3
dibuja_2_izquierda_el_otro_borde:		; lo mismo
	ld de,0d806h		;77b6   ; donde se monta la carretera
	exx			;77b9
	ld hl,0c5c3h		;77ba   ; el otro borde
	ld bc,0071eh		;77bd
dibuja_2_izquierda_el_otro_borde_p1:
	ld e,(hl)			;77c0   ; el otro borde, ya girado
	dec l			;77c1
	ld a,(hl)			;77c2   ; el otro borde, ya girado
	dec l			;77c3
	add a,080h		;77c4   ; desde el centro
	ld d,a			;77c6
	ld a,e			;77c7
	adc a,000h		;77c8   ; fuera?
	jp m,dibuja_2_izquierda_el_otro_borde_p7		;77ca
	jp nz,dibuja_2_izquierda_el_otro_borde_p5		;77cd
	ld a,d			;77d0
	cp b			;77d1
	jp nc,dibuja_2_izquierda_el_otro_borde_p5		;77d2
	exx			;77d5
	ld c,a			;77d6
	and 007h		;77d7   ; en que punto del caracter
	add a,07dh		;77d9   ; media linea de ese
	ld l,a			;77db
	ld h,091h		;77dc
	ld b,(hl)			;77de   ; la vecina de arriba
dibuja_2_izquierda_el_otro_borde_p2:
	ld a,c			;77df
	and 0f8h		;77e0   ; que caracter
	add a,e			;77e2
	ld l,a			;77e3
	ld h,d			;77e4
	ld a,(hl)			;77e5
	and b			;77e6   ; borra lo que queda de camino dentro del caracter
	ld (hl),a			;77e7
	exx			;77e8
	ld a,b			;77e9
	exx			;77ea
	sub c			;77eb
	and 0f8h		;77ec
	jr z,dibuja_2_izquierda_el_otro_borde_p4		;77ee   ; los dos bordes caen en el mismo caracter
	rrca			;77f0
	rrca			;77f1
	rrca			;77f2
	ld b,a			;77f3
	ld c,008h		;77f4
dibuja_2_izquierda_el_otro_borde_p3:
	ld a,l			;77f6
	add a,c			;77f7
	ld l,a			;77f8
	ld (hl),000h		;77f9   ; los caracteres de en medio, vacios
	djnz dibuja_2_izquierda_el_otro_borde_p3		;77fb
dibuja_2_izquierda_el_otro_borde_p4:
	exx			;77fd
dibuja_2_izquierda_el_otro_borde_p5:
	inc c			;77fe
	ret m			;77ff
	ld a,c			;7800
	rrca			;7801
	jr c,dibuja_2_izquierda_el_otro_borde_p6		;7802
	ld a,b			;7804
	add a,008h		;7805   ; un caracter mas a la derecha
	jr c,dibuja_2_izquierda_el_otro_borde_p6		;7807
	ld b,a			;7809
dibuja_2_izquierda_el_otro_borde_p6:
	exx			;780a
	inc e			;780b
	bit 3,e		;780c   ; cada ocho, una fila mas
	exx			;780e
	jp z,dibuja_2_izquierda_el_otro_borde_p1		;780f
	exx			;7812
	ld e,000h		;7813
	inc d			;7815
	exx			;7816
	jp dibuja_2_izquierda_el_otro_borde_p1		;7817
dibuja_2_izquierda_el_otro_borde_p7:
	exx			;781a
	ld bc,00000h		;781b
	jp dibuja_2_izquierda_el_otro_borde_p2		;781e
prepara_el_cielo_2_izquierda:		; su diagonal, una sola vez
	ld bc,008ffh		;7821   ; nueve filas
	ld hl,0cf00h		;7824   ; el cielo inclinado a la izquierda
	ld de,0cf01h		;7827   ; el cielo inclinado a la izquierda
	ld (hl),000h		;782a   ; el cielo inclinado a la izquierda
	ldir		;782c   ; 2303 bytes
	ld bc,00101h		;782e
	ld hl,0cf05h		;7831   ; el cielo inclinado a la izquierda
prepara_el_cielo_2_izquierda_p1:
	ld (hl),0f0h		;7834   ; medio caracter
	dec b			;7836
	jr z,prepara_el_cielo_2_izquierda_p2		;7837
	ld (hl),0ffh		;7839   ; y los demas, enteros
	ld a,l			;783b
	add a,008h		;783c
	ld l,a			;783e
	djnz prepara_el_cielo_2_izquierda_p1		;783f
prepara_el_cielo_2_izquierda_p2:
	ld a,l			;7841
	inc a			;7842
	and 007h		;7843   ; ocho lineas
	ld l,a			;7845
	jr nz,prepara_el_cielo_2_izquierda_p3		;7846
	inc h			;7848
	ld a,h			;7849
	cp 0d8h		;784a   ; hasta el final
	ret z			;784c
prepara_el_cielo_2_izquierda_p3:
	inc c			;784d   ; un escalon mas
	ld b,c			;784e
	bit 6,c		;784f   ; hasta la mitad de la pantalla
	jr z,prepara_el_cielo_2_izquierda_p1		;7851
	ld bc,pon_la_interrupcion_de_la_carrera_p1		;7853
	jr prepara_el_cielo_2_izquierda_p1		;7856
manda_2_izquierda:		; solo lo que se ve
	ld hl,0d800h		;7858   ; donde se monta la carretera
	ld bc,00010h		;785b   ; dos caracteres, y mas por fila
manda_2_izquierda_p1:
	ld a,02bh		;785e
	add a,h			;7860
	ld d,a			;7861
	ld e,000h		;7862
	push hl			;7864
	push bc			;7865
	call 0005ch		;7866   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop bc			;7869
	pop hl			;786a
	inc h			;786b
	ld a,020h		;786c
	add a,c			;786e   ; cuatro mas que en la anterior
	ld c,a			;786f
	jr nc,manda_2_izquierda_p1		;7870
	ld bc,00500h		;7872   ; las demas, enteras
	ld de,00b00h		;7875
	call 0005ch		;7878   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;787b
colores_2_izquierda:		; el horizonte y la pista, en diagonal
	ld hl,02305h		;787c
	ld a,(0c12dh)		;787f   ; la hierba contra el cielo
	ld d,a			;7882
	ld a,(0c12eh)		;7883   ; la pista contra la hierba
	ld e,a			;7886
	ld a,d			;7887
	call 0004dh		;7888   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;788b
	ld a,e			;788c
	ld bc,00002h		;788d   ; 2 lineas
	call 00056h		;7890   ; BIOS FILVRM - Fills VRAM with value
	ld l,00fh		;7893
	ld a,d			;7895
	call 0004dh		;7896   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,02400h		;7899   ; el color del caracter 128, linea 0
	ld bc,00010h		;789c   ; 16 lineas
	ld a,e			;789f
	call 00056h		;78a0   ; BIOS FILVRM - Fills VRAM with value
	ld l,011h		;78a3
	call cuatro_escalones		;78a5   ; del horizonte inclinado
	ld hl,02500h		;78a8   ; el color del caracter 160, linea 0
	ld bc,00030h		;78ab   ; 48 lineas
	ld a,e			;78ae
	call 00056h		;78af   ; BIOS FILVRM - Fills VRAM with value
	ld l,031h		;78b2
	call cuatro_escalones		;78b4   ; del horizonte inclinado
	ld hl,02608h		;78b7   ; el color del caracter 193, linea 0
	ld bc,00048h		;78ba   ; 72 lineas
	ld a,e			;78bd
	call 00056h		;78be   ; BIOS FILVRM - Fills VRAM with value
	ld l,051h		;78c1
	call cuatro_escalones		;78c3   ; del horizonte inclinado
	ld hl,02748h		;78c6   ; el color del caracter 233, linea 0
	ld bc,00025h		;78c9   ; 37 lineas
	ld a,e			;78cc
	call 00056h		;78cd   ; BIOS FILVRM - Fills VRAM with value
	ld l,071h		;78d0
	call cuatro_escalones		;78d2   ; del horizonte inclinado
	ld hl,02888h		;78d5   ; el color del caracter 273, linea 0
	ld a,e			;78d8
	call 0004dh		;78d9   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0c12fh)		;78dc   ; el color del cielo
	ld e,a			;78df
	ld l,090h		;78e0
	call cuatro_escalones_al_reves		;78e2   ; del horizonte inclinado
	ld l,0b6h		;78e5
	ld bc,0000ah		;78e7   ; 10 lineas
	ld a,e			;78ea
	call 00056h		;78eb   ; BIOS FILVRM - Fills VRAM with value
	ld hl,029b0h		;78ee
	call cuatro_escalones_al_reves		;78f1   ; del horizonte inclinado
	ld l,0d2h		;78f4
	ld bc,0002eh		;78f6   ; 46 lineas
	ld a,e			;78f9
	call 00056h		;78fa   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02ad0h		;78fd
	call cuatro_escalones_al_reves		;7900   ; del horizonte inclinado
	ld l,0f0h		;7903
	ld bc,00010h		;7905   ; 16 lineas
	ld a,e			;7908
	call 00056h		;7909   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02bf0h		;790c   ; el color del caracter 382, linea 0
	ld a,e			;790f
	call 0004dh		;7910   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;7913
	ld a,d			;7914
	call 0004dh		;7915   ; BIOS WRTVRM - Writes data in VRAM
	ld l,0f8h		;7918
	ld bc,00003h		;791a
	ld a,e			;791d
	call 0004dh		;791e   ; BIOS WRTVRM - Writes data in VRAM
	ld l,0fbh		;7921
	ld a,d			;7923
	jp 0004dh		;7924   ; BIOS WRTVRM - Writes data in VRAM
cuatro_escalones:		; del horizonte inclinado
	ld a,d			;7927
	call 0004dh		;7928   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;792b
	ld bc,00006h		;792c   ; 6 lineas
	ld a,e			;792f
	call 00056h		;7930   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;7933
	add a,009h		;7934
	ld l,a			;7936
	ld a,d			;7937
	call 0004dh		;7938   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;793b
	ld bc,00004h		;793c   ; 4 lineas
	ld a,e			;793f
	call 00056h		;7940   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;7943
	add a,009h		;7944
	ld l,a			;7946
	ld a,d			;7947
	call 0004dh		;7948   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;794b
	ld bc,00002h		;794c   ; 2 lineas
	ld a,e			;794f
	call 00056h		;7950   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;7953
	add a,009h		;7954
	ld l,a			;7956
	ld a,d			;7957
	jp 0004dh		;7958   ; BIOS WRTVRM - Writes data in VRAM
cuatro_escalones_al_reves:		; del horizonte inclinado
	ld a,e			;795b
	call 0004dh		;795c   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;795f
	ld a,d			;7960
	call 0004dh		;7961   ; BIOS WRTVRM - Writes data in VRAM
	ld a,l			;7964
	add a,007h		;7965
	ld l,a			;7967
	ld bc,00003h		;7968   ; 3 lineas
	ld a,e			;796b
	call 00056h		;796c   ; BIOS FILVRM - Fills VRAM with value
	inc l			;796f
	inc l			;7970
	inc l			;7971
	ld a,d			;7972
	call 0004dh		;7973   ; BIOS WRTVRM - Writes data in VRAM
	ld a,l			;7976
	add a,005h		;7977
	ld l,a			;7979
	ld bc,00005h		;797a   ; 5 lineas
	ld a,e			;797d
	call 00056h		;797e   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;7981
	add a,005h		;7982
	ld l,a			;7984
	ld a,d			;7985
	call 0004dh		;7986   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;7989
	inc l			;798a
	inc l			;798b
	ld bc,00007h		;798c   ; 7 lineas
	ld a,e			;798f
	call 00056h		;7990   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;7993
	add a,007h		;7994
	ld l,a			;7996
	ld a,d			;7997
	jp 0004dh		;7998   ; BIOS WRTVRM - Writes data in VRAM
endereza_2_izquierda:		; los colores, a los de la primera
	ld hl,02305h		;799b
	ld a,(0c12fh)		;799e   ; el cielo
	ld e,a			;79a1
	ld bc,0000bh		;79a2   ; 11 lineas
	ld a,e			;79a5
	call 00056h		;79a6   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02400h		;79a9   ; el color del caracter 128, linea 0
	ld bc,00030h		;79ac   ; 48 lineas
	ld a,e			;79af
	call 00056h		;79b0   ; BIOS FILVRM - Fills VRAM with value
	inc h			;79b3
	ld bc,00050h		;79b4   ; 80 lineas
	ld a,e			;79b7
	call 00056h		;79b8   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02608h		;79bb
	ld d,001h		;79be
endereza_2_izquierda_p1:
	ld c,d			;79c0
	ld b,000h		;79c1
	ld a,e			;79c3
	call 00056h		;79c4   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;79c7
	add a,008h		;79c8
	ld l,a			;79ca
	inc d			;79cb
	bit 3,d		;79cc
	jp z,endereza_2_izquierda_p1		;79ce
	ld bc,00030h		;79d1   ; 48 lineas
	ld a,e			;79d4
	call 00056h		;79d5   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02748h		;79d8
	ld d,001h		;79db
endereza_2_izquierda_p2:
	ld c,d			;79dd
	ld b,000h		;79de
	ld a,e			;79e0
	call 00056h		;79e1   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;79e4
	add a,008h		;79e5
	ld l,a			;79e7
	inc d			;79e8
	bit 3,d		;79e9
	jp z,endereza_2_izquierda_p2		;79eb
	ld bc,00010h		;79ee   ; 16 lineas
	ld a,e			;79f1
	call 00056h		;79f2   ; BIOS FILVRM - Fills VRAM with value
	ld hl,0089bh		;79f5
endereza_2_izquierda_p3:
	xor a			;79f8
	call 0004dh		;79f9   ; BIOS WRTVRM - Writes data in VRAM
	ld a,l			;79fc
	add a,00ah		;79fd   ; diez mas alla
	jr c,endereza_2_izquierda_p4		;79ff
	ld l,a			;7a01
	and 00fh		;7a02   ; una de cada dos filas
	cp 009h		;7a04
	jp nz,endereza_2_izquierda_p3		;7a06
	ld a,l			;7a09
	sub 008h		;7a0a
	ld l,a			;7a0c
	inc h			;7a0d
	jp endereza_2_izquierda_p3		;7a0e
endereza_2_izquierda_p4:
	ld hl,02888h		;7a11   ; el color del caracter 273, linea 0
	ld a,e			;7a14
	call 0004dh		;7a15   ; BIOS WRTVRM - Writes data in VRAM
	ld l,091h		;7a18
	ld a,e			;7a1a
	call 0004dh		;7a1b   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0c12eh)		;7a1e   ; el color de la pista contra la hierba
	ld e,a			;7a21
	ld l,09bh		;7a22
	ld a,e			;7a24
	call 0004dh		;7a25   ; BIOS WRTVRM - Writes data in VRAM
	ld l,0a4h		;7a28
	ld bc,00002h		;7a2a   ; 2 lineas
	ld a,e			;7a2d
	call 00056h		;7a2e   ; BIOS FILVRM - Fills VRAM with value
	ld l,0adh		;7a31
	ld bc,00003h		;7a33   ; 3 lineas
	ld a,e			;7a36
	call 00056h		;7a37   ; BIOS FILVRM - Fills VRAM with value
	ld l,0b6h		;7a3a
	ld bc,00002h		;7a3c   ; 2 lineas
	ld a,e			;7a3f
	call 00056h		;7a40   ; BIOS FILVRM - Fills VRAM with value
	ld l,0bfh		;7a43
	ld a,e			;7a45
	call 0004dh		;7a46   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,029b0h		;7a49   ; el color del caracter 310, linea 0
	ld bc,00018h		;7a4c   ; 24 lineas
	ld a,e			;7a4f
	call 00056h		;7a50   ; BIOS FILVRM - Fills VRAM with value
	ld l,0c9h		;7a53
	ld d,007h		;7a55
endereza_2_izquierda_p5:
	ld c,d			;7a57
	ld b,000h		;7a58
	ld a,e			;7a5a
	call 00056h		;7a5b   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;7a5e
	add a,009h		;7a5f
	ld l,a			;7a61
	dec d			;7a62
	jp nz,endereza_2_izquierda_p5		;7a63
	ld hl,02ad0h		;7a66   ; el color del caracter 346, linea 0
	ld bc,00030h		;7a69   ; 48 lineas
	ld a,e			;7a6c
	call 00056h		;7a6d   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02bf0h		;7a70   ; el color del caracter 382, linea 0
	ld bc,0000ch		;7a73   ; 12 lineas
	ld a,e			;7a76
	jp 00056h		;7a77   ; BIOS FILVRM - Fills VRAM with value
cartel_2_izquierda:		; como en recto, pero girado
	call distancia_a_la_pantalla		;7a7a   ; B, el tamano; C, la linea
	ld a,b			;7a7d
	and a			;7a7e
	jp m,esconde_el_sprite		;7a7f
	ex af,af'			;7a82   ; lo guarda en los de repuesto
	jp c,cartel_2_izquierda_p5		;7a83
	ex af,af'			;7a86   ; y lo recupera
	ld a,c			;7a87
	add a,a			;7a88   ; la linea, por dos
	add a,000h		;7a89
	ld l,a			;7a8b
	ld h,0c3h		;7a8c
	ld a,(hl)			;7a8e
	sub b			;7a8f
	ld e,a			;7a90
	inc l			;7a91
	ld a,(hl)			;7a92
	sbc a,000h		;7a93
	ld d,a			;7a95
	ld h,a			;7a96
	ld l,e			;7a97
	sra d		;7a98   ; un cuarto
	rr e		;7a9a
	sra d		;7a9c   ; entre 2
	jr z,cartel_2_izquierda_p1		;7a9e
	jp p,esconde_el_sprite		;7aa0
cartel_2_izquierda_p1:
	rr e		;7aa3
	ld a,040h		;7aa5   ; en que linea cae
	sub c			;7aa7
	sub e			;7aa8
	jp m,esconde_el_sprite		;7aa9
	jp z,esconde_el_sprite		;7aac
	ld d,a			;7aaf
	ld a,040h		;7ab0   ; en que linea cae
	sub c			;7ab2
	srl a		;7ab3   ; entre 4
	srl a		;7ab5
	add a,080h		;7ab7
	add a,l			;7ab9
	ld e,a			;7aba
	ld a,h			;7abb
	adc a,000h		;7abc
	jp nz,esconde_el_sprite		;7abe
	ld hl,03820h		;7ac1   ; el dibujo del de la derecha
	push hl			;7ac4
	ld hl,0a36fh		;7ac5   ; un arbusto
	ld a,(0c0f2h)		;7ac8   ; el color de los arbustos
	ld (0c0f1h),a		;7acb   ; el color del cartel
	ld a,(0c0f0h)		;7ace   ; a la derecha, una flecha
	and a			;7ad1   ; se acerca una curva?
	jp z,cartel_2_izquierda_p2		;7ad2
	ld hl,0a46fh		;7ad5   ; una flecha
	ld a,(0c0f3h)		;7ad8   ; el color de las flechas
	ld (0c0f1h),a		;7adb   ; el color del cartel
cartel_2_izquierda_p2:
	push hl			;7ade
	ld a,040h		;7adf   ; en que linea cae
	sub d			;7ae1
	ld c,a			;7ae2
	ld a,b			;7ae3
	ld b,e			;7ae4
	cp 004h		;7ae5
	jp nc,cartel_2_izquierda_p3		;7ae7
	inc a			;7aea
cartel_2_izquierda_p3:
	and 0feh		;7aeb
	ld d,a			;7aed
	ld e,004h		;7aee
	jp z,cartel_en_recto_p5		;7af0
cartel_2_izquierda_p4:
	sla e		;7af3
	sub 002h		;7af5
	jp nz,cartel_2_izquierda_p4		;7af7
	jp cartel_en_recto_p5		;7afa
cartel_2_izquierda_p5:
	ex af,af'			;7afd   ; lo guarda en los de repuesto
	ld a,c			;7afe
	add a,a			;7aff   ; por 2
	add a,080h		;7b00
	ld l,a			;7b02
	ld h,0c3h		;7b03
	ld a,(hl)			;7b05
	add a,b			;7b06
	ld e,a			;7b07
	inc l			;7b08
	ld a,(hl)			;7b09
	adc a,000h		;7b0a
	ld d,a			;7b0c
	ld h,a			;7b0d
	ld l,e			;7b0e
	sra d		;7b0f   ; un cuarto
	rr e		;7b11
	sra d		;7b13   ; entre 2
	jr z,cartel_2_izquierda_p6		;7b15
	jp p,esconde_el_sprite		;7b17
cartel_2_izquierda_p6:
	rr e		;7b1a
	ld a,040h		;7b1c   ; en que linea cae
	sub c			;7b1e
	sub e			;7b1f
	jp m,esconde_el_sprite		;7b20
	jp z,esconde_el_sprite		;7b23
	ld d,a			;7b26
	ld a,040h		;7b27   ; en que linea cae
	sub c			;7b29
	srl a		;7b2a   ; entre 4
	srl a		;7b2c
	add a,080h		;7b2e
	add a,l			;7b30
	ld e,a			;7b31
	ld a,h			;7b32
	adc a,000h		;7b33
	jp nz,esconde_el_sprite		;7b35
	ld hl,03840h		;7b38   ; el dibujo del de la izquierda
	push hl			;7b3b
	ld hl,0a2efh		;7b3c   ; un arbusto
	ld a,(0c0f2h)		;7b3f   ; el color de los arbustos
	ld (0c0f1h),a		;7b42   ; el color del cartel
	ld a,(0c0efh)		;7b45   ; a la izquierda, una flecha
	and a			;7b48   ; se acerca una curva?
	jp z,cartel_2_izquierda_p2		;7b49
	ld hl,0a3efh		;7b4c   ; una flecha
	ld a,(0c0f3h)		;7b4f   ; el color de las flechas
	ld (0c0f1h),a		;7b52   ; el color del cartel
	jp cartel_2_izquierda_p2		;7b55
horizonte_2_izquierda:		; tambien inclinado
	ld b,a			;7b58
	ex af,af'			;7b59   ; lo guarda en los de repuesto
	ld l,a			;7b5a
	ld h,01bh		;7b5b
	ld a,b			;7b5d
	and 0fch		;7b5e   ; su fila, segun la columna
	rrca			;7b60
	rrca			;7b61
	dec a			;7b62
	ld c,a			;7b63
	ld a,(0c117h)		;7b64   ; si hay montana, ciudad o nube
	and a			;7b67   ; una nube
	ld a,c			;7b68
	jp nz,horizonte_2_izquierda_p1		;7b69
	sub 020h		;7b6c
horizonte_2_izquierda_p1:
	call 0004dh		;7b6e   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;7b71
	ex af,af'			;7b72   ; y lo recupera
	sub 010h		;7b73   ; con el truco de los 32 puntos
	ld d,a			;7b75
	rra			;7b76   ; entre 2
	and 080h		;7b77
	ld e,a			;7b79
	ld a,d			;7b7a
	jp z,horizonte_2_izquierda_p2		;7b7b
	add a,020h		;7b7e   ; su sitio de verdad
horizonte_2_izquierda_p2:
	call 0004dh		;7b80   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;7b83
	inc l			;7b84
	ld a,(0c116h)		;7b85   ; el color del horizonte
	or e			;7b88   ; su color, y el bit
	call 0004dh		;7b89   ; BIOS WRTVRM - Writes data in VRAM
	ld de,03860h		;7b8c
	ld bc,00020h		;7b8f   ; 32 bytes
	ld a,(0c117h)		;7b92   ; si hay montana, ciudad o nube
	cp 001h		;7b95   ; una montana?
	jp z,horizonte_2_izquierda_p3		;7b97
	jp c,horizonte_en_recto_p4		;7b9a
	ld hl,0a66fh		;7b9d   ; la ciudad, inclinada
	jp 0005ch		;7ba0   ; BIOS LDIRVM - Block transfers to VRAM from memory
horizonte_2_izquierda_p3:
	ld hl,0a58fh		;7ba3   ; la montana, inclinada
	jp 0005ch		;7ba6   ; BIOS LDIRVM - Block transfers to VRAM from memory
aceite_2_izquierda:		; girado
	call distancia_a_la_pantalla		;7ba9   ; a que distancia esta en la pantalla
	ld a,b			;7bac
	and a			;7bad
	jp m,esconde_el_sprite		;7bae
	ld a,c			;7bb1
	add a,a			;7bb2   ; por 2
	add a,000h		;7bb3
	ld l,a			;7bb5
	ld h,0c3h		;7bb6   ; el borde de la pista
	ld a,c			;7bb8
	add a,080h		;7bb9
	ld e,a			;7bbb
	ld d,0c0h		;7bbc
	ld a,(de)			;7bbe
	add a,(hl)			;7bbf
	ld e,a			;7bc0
	inc l			;7bc1
	ld a,(hl)			;7bc2
	adc a,000h		;7bc3
	ld d,a			;7bc5
	ld h,d			;7bc6
	ld l,e			;7bc7
	sra d		;7bc8   ; un cuarto
	rr e		;7bca
	sra d		;7bcc   ; entre 2
	jr z,aceite_2_izquierda_p1		;7bce
	jp p,esconde_el_sprite		;7bd0
aceite_2_izquierda_p1:
	rr e		;7bd3
	ld a,040h		;7bd5   ; en que linea cae
	sub c			;7bd7
	sub e			;7bd8
	jp m,esconde_el_sprite		;7bd9
	jp z,esconde_el_sprite		;7bdc
	ex de,hl			;7bdf   ; la columna, en el centro
	ld l,a			;7be0
	ld a,040h		;7be1
	sub c			;7be3
	srl a		;7be4   ; entre 4
	srl a		;7be6
	add a,080h		;7be8
	add a,e			;7bea
	ld e,a			;7beb
	ld a,d			;7bec
	adc a,000h		;7bed
	jp nz,esconde_el_sprite		;7bef
	ld d,e			;7bf2
	ld a,040h		;7bf3
	sub l			;7bf5
	ld c,a			;7bf6
	jp aceite_en_recto_p1		;7bf7
rival_2_izquierda:		; girado
	call distancia_a_la_pantalla		;7bfa   ; B, el tamano; C, la linea
	ld a,b			;7bfd
	and a			;7bfe
	jp m,esconde_al_rival		;7bff   ; sus cuatro sprites
	ld a,c			;7c02
	add a,a			;7c03   ; por 2
	add a,000h		;7c04
	ld l,a			;7c06
	ld h,0c3h		;7c07   ; el borde de la pista
	ld a,c			;7c09
	add a,080h		;7c0a
	ld e,a			;7c0c
	ld d,0c0h		;7c0d
	ld a,(de)			;7c0f
	add a,(hl)			;7c10
	ld e,a			;7c11
	inc l			;7c12
	ld a,(hl)			;7c13
	adc a,000h		;7c14
	ld d,a			;7c16
	ld h,d			;7c17
	ld l,e			;7c18
	sra d		;7c19   ; un cuarto
	rr e		;7c1b
	sra d		;7c1d   ; entre 2
	jr z,rival_2_izquierda_p1		;7c1f
	jp p,esconde_al_rival		;7c21   ; sus cuatro sprites
rival_2_izquierda_p1:
	rr e		;7c24
	ld a,040h		;7c26   ; en que linea cae
	sub c			;7c28
	sub e			;7c29
	jp m,esconde_al_rival		;7c2a   ; sus cuatro sprites
	jp z,esconde_al_rival		;7c2d   ; sus cuatro sprites
	ex de,hl			;7c30   ; la columna, en el centro
	ld l,a			;7c31
	ld a,040h		;7c32
	sub c			;7c34
	srl a		;7c35   ; entre 4
	srl a		;7c37
	add a,080h		;7c39
	add a,e			;7c3b
	ld e,a			;7c3c
	ld a,d			;7c3d
	adc a,000h		;7c3e
	jp nz,esconde_al_rival		;7c40   ; sus cuatro sprites
	ld d,e			;7c43
	ld a,040h		;7c44
	sub l			;7c46
	ld c,a			;7c47
	ld e,001h		;7c48   ; y su moto, uno mas
	jp pinta_al_rival		;7c4a   ; de hasta ocho sprites, segun lo cerca
gira_1_izquierda:		; los dos bordes, un octavo
	ld e,000h		;7c4d
	ld h,0c4h		;7c4f   ; donde queda girado
	exx			;7c51
	ld bc,00000h		;7c52   ; desde la linea de mas cerca
	ld hl,0c37fh		;7c55   ; el borde izquierdo
	call gira_un_borde_1_izquierda		;7c58   ; linea a linea
	ld e,000h		;7c5b
	ld h,0c5h		;7c5d   ; donde queda girado
	exx			;7c5f
	ld bc,00000h		;7c60
	ld hl,0c3ffh		;7c63   ; y el derecho
gira_un_borde_1_izquierda:		; linea a linea
	ld d,(hl)			;7c66   ; el borde derecho de la pista en cada linea
	dec l			;7c67
	ld e,(hl)			;7c68   ; el borde derecho de la pista en cada linea
	dec l			;7c69
	ex de,hl			;7c6a
	push hl			;7c6b
	sra h		;7c6c   ; un octavo del desvio
	rr l		;7c6e
	sra h		;7c70
	rr l		;7c72
	sra h		;7c74   ; entre 2
	jr z,gira_un_borde_1_izquierda_p1		;7c76
	jp p,gira_un_borde_1_izquierda_p2		;7c78
gira_un_borde_1_izquierda_p1:
	rr l		;7c7b
	ld a,b			;7c7d
	sub l			;7c7e   ; que linea le toca ahora
	jp m,gira_un_borde_1_izquierda_p2		;7c7f
	jr z,gira_un_borde_1_izquierda_p2		;7c82
	add a,a			;7c84   ; dos bytes por linea
	exx			;7c85
	add a,e			;7c86
	ld l,a			;7c87
	exx			;7c88
	ld a,b			;7c89
	srl a		;7c8a   ; y cuanto se corre
	srl a		;7c8c
	srl a		;7c8e
	pop hl			;7c90
	add a,l			;7c91
	exx			;7c92
	ld (hl),a			;7c93
	inc l			;7c94
	exx			;7c95
	ld a,h			;7c96
	adc a,c			;7c97   ; con lo que se lleva
	exx			;7c98
	ld (hl),a			;7c99
	exx			;7c9a
	ex de,hl			;7c9b
	inc b			;7c9c
	bit 6,b		;7c9d   ; 64 lineas
	jp z,gira_un_borde_1_izquierda		;7c9f   ; linea a linea
	ret			;7ca2
gira_un_borde_1_izquierda_p2:
	pop hl			;7ca3
	ex de,hl			;7ca4
	inc b			;7ca5
	bit 6,b		;7ca6   ; fuera: 64 lineas
	jp z,gira_un_borde_1_izquierda		;7ca8   ; linea a linea
	ret			;7cab
dibuja_1_izquierda:		; la carretera, inclinada
	ld hl,0d83fh		;7cac   ; donde se monta la carretera
	ld d,0ffh		;7caf   ; las cuatro primeras filas, por trozos
dibuja_1_izquierda_p1:
	ld (hl),d			;7cb1   ; ocho caracteres
	dec l			;7cb2
	jp p,dibuja_1_izquierda_p1		;7cb3
	ld hl,0d97fh		;7cb6   ; donde se monta la carretera
dibuja_1_izquierda_p2:
	ld (hl),d			;7cb9   ; dieciseis
	dec l			;7cba
	jp p,dibuja_1_izquierda_p2		;7cbb
	ld hl,0dabfh		;7cbe   ; donde se monta la carretera
dibuja_1_izquierda_p3:
	ld (hl),d			;7cc1   ; veinticuatro
	dec l			;7cc2
	jp nz,dibuja_1_izquierda_p3		;7cc3
	ld (hl),d			;7cc6
	inc h			;7cc7
	ld (hl),d			;7cc8
	ld de,0db01h		;7cc9   ; donde se monta la carretera
	ld bc,006ffh		;7ccc
	ldir		;7ccf   ; 1791 bytes
	ld hl,dibuja_1_izquierda_el_otro_borde		;7cd1   ; al acabar, el otro borde
	push hl			;7cd4
	ld de,0d800h		;7cd5   ; donde se monta la carretera
	exx			;7cd8
	ld hl,0c49fh		;7cd9   ; un borde
	ld bc,00730h		;7cdc
dibuja_1_izquierda_p4:
	ld e,(hl)			;7cdf   ; un borde, ya girado
	dec l			;7ce0
	ld a,(hl)			;7ce1   ; un borde, ya girado
	dec l			;7ce2
	add a,080h		;7ce3   ; desde el centro
	ld d,a			;7ce5
	ld a,e			;7ce6
	adc a,000h		;7ce7   ; fuera?
	jp m,dibuja_1_izquierda_p8		;7ce9
	jp nz,dibuja_1_izquierda_p10		;7cec
	ld a,d			;7cef
	cp b			;7cf0
	jp nc,dibuja_1_izquierda_p10		;7cf1
	exx			;7cf4
	ld c,a			;7cf5
	and 007h		;7cf6   ; en que punto del caracter
	add a,075h		;7cf8   ; media linea de ese
	ld l,a			;7cfa
	ld h,091h		;7cfb
	ld b,(hl)			;7cfd   ; la vecina de arriba
	ld a,c			;7cfe
dibuja_1_izquierda_p5:
	and 0f8h		;7cff   ; que caracter
	add a,e			;7d01
	ld l,a			;7d02
	ld h,d			;7d03
	ld (hl),b			;7d04
	ld bc,00008h		;7d05   ; los de al lado, vacios
	sub c			;7d08
	jr c,dibuja_1_izquierda_p7		;7d09
dibuja_1_izquierda_p6:
	ld l,a			;7d0b
	ld (hl),b			;7d0c
	ld a,l			;7d0d
	sub c			;7d0e
	jp nc,dibuja_1_izquierda_p6		;7d0f
dibuja_1_izquierda_p7:
	exx			;7d12
dibuja_1_izquierda_p8:
	inc c			;7d13
	ret m			;7d14
	ld a,b			;7d15
	add a,008h		;7d16   ; un caracter mas a la derecha
	jr c,dibuja_1_izquierda_p9		;7d18
	ld b,a			;7d1a
dibuja_1_izquierda_p9:
	exx			;7d1b
	inc e			;7d1c
	bit 3,e		;7d1d   ; cada ocho, una fila mas
	exx			;7d1f
	jp z,dibuja_1_izquierda_p4		;7d20
	exx			;7d23
	ld e,000h		;7d24
	inc d			;7d26
	exx			;7d27
	jp dibuja_1_izquierda_p4		;7d28
dibuja_1_izquierda_p10:
	ld a,b			;7d2b
	exx			;7d2c
	ld b,000h		;7d2d   ; fuera de la pantalla
	jp dibuja_1_izquierda_p5		;7d2f
dibuja_1_izquierda_el_otro_borde:		; lo mismo
	ld de,0d800h		;7d32   ; donde se monta la carretera
	exx			;7d35
	ld hl,0c59fh		;7d36   ; el otro borde
	ld bc,00730h		;7d39
dibuja_1_izquierda_el_otro_borde_p1:
	ld e,(hl)			;7d3c   ; el otro borde, ya girado
	dec l			;7d3d
	ld a,(hl)			;7d3e   ; el otro borde, ya girado
	dec l			;7d3f
	add a,080h		;7d40   ; desde el centro
	ld d,a			;7d42
	ld a,e			;7d43
	adc a,000h		;7d44   ; fuera?
	jp m,dibuja_1_izquierda_el_otro_borde_p7		;7d46
	jp nz,dibuja_1_izquierda_el_otro_borde_p5		;7d49
	ld a,d			;7d4c
	cp b			;7d4d
	jp nc,dibuja_1_izquierda_el_otro_borde_p5		;7d4e
	exx			;7d51
	ld c,a			;7d52
	and 007h		;7d53   ; en que punto del caracter
	add a,07dh		;7d55   ; media linea de ese
	ld l,a			;7d57
	ld h,091h		;7d58
	ld b,(hl)			;7d5a   ; la vecina de arriba
dibuja_1_izquierda_el_otro_borde_p2:
	ld a,c			;7d5b
	and 0f8h		;7d5c   ; que caracter
	add a,e			;7d5e
	ld l,a			;7d5f
	ld h,d			;7d60
	ld a,(hl)			;7d61
	and b			;7d62   ; borra lo que queda de camino dentro del caracter
	ld (hl),a			;7d63
	exx			;7d64
	ld a,b			;7d65
	exx			;7d66
	sub c			;7d67
	and 0f8h		;7d68
	jr z,dibuja_1_izquierda_el_otro_borde_p4		;7d6a   ; los dos bordes caen en el mismo caracter
	rrca			;7d6c
	rrca			;7d6d
	rrca			;7d6e
	ld b,a			;7d6f
	ld c,008h		;7d70
dibuja_1_izquierda_el_otro_borde_p3:
	ld a,l			;7d72
	add a,c			;7d73
	ld l,a			;7d74
	ld (hl),000h		;7d75   ; los caracteres de en medio, vacios
	djnz dibuja_1_izquierda_el_otro_borde_p3		;7d77
dibuja_1_izquierda_el_otro_borde_p4:
	exx			;7d79
dibuja_1_izquierda_el_otro_borde_p5:
	inc c			;7d7a
	ret m			;7d7b
	ld a,b			;7d7c
	add a,008h		;7d7d   ; un caracter mas a la derecha
	jr c,dibuja_1_izquierda_el_otro_borde_p6		;7d7f
	ld b,a			;7d81
dibuja_1_izquierda_el_otro_borde_p6:
	exx			;7d82
	inc e			;7d83
	bit 3,e		;7d84   ; cada ocho, una fila mas
	exx			;7d86
	jp z,dibuja_1_izquierda_el_otro_borde_p1		;7d87
	exx			;7d8a
	ld e,000h		;7d8b
	inc d			;7d8d
	exx			;7d8e
	jp dibuja_1_izquierda_el_otro_borde_p1		;7d8f
dibuja_1_izquierda_el_otro_borde_p7:
	exx			;7d92
	ld bc,00000h		;7d93
	jp dibuja_1_izquierda_el_otro_borde_p2		;7d96
manda_1_izquierda:		; solo lo que se ve
	ld hl,0d800h		;7d99   ; donde se monta la carretera
	ld de,00600h		;7d9c
	ld bc,00040h		;7d9f   ; ocho caracteres
	call 0005ch		;7da2   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0d900h		;7da5   ; donde se monta la carretera
	ld de,00700h		;7da8
	ld bc,00080h		;7dab   ; dieciseis
	call 0005ch		;7dae   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0da00h		;7db1   ; donde se monta la carretera
	ld de,00800h		;7db4
	ld bc,000c0h		;7db7   ; veinticuatro
	call 0005ch		;7dba   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0db00h		;7dbd   ; donde se monta la carretera
	ld de,00900h		;7dc0
	ld bc,00700h		;7dc3   ; y las demas, enteras
	jp 0005ch		;7dc6   ; BIOS LDIRVM - Block transfers to VRAM from memory
colores_1_izquierda:		; el horizonte y la pista, en diagonal
	ld bc,00101h		;7dc9
	ld d,008h		;7dcc
	ld a,(0c12eh)		;7dce   ; la pista contra la hierba
	ld e,a			;7dd1
	ld hl,02600h		;7dd2   ; el color del caracter 192, linea 0
colores_1_izquierda_p1:
	ld a,e			;7dd5
	call 0004dh		;7dd6   ; BIOS WRTVRM - Writes data in VRAM
	ld a,l			;7dd9
	add a,d			;7dda
	ld l,a			;7ddb
	djnz colores_1_izquierda_p1		;7ddc
	inc c			;7dde
	ld b,c			;7ddf
	ld a,l			;7de0
	inc a			;7de1   ; una linea mas abajo
	and 007h		;7de2
	ld l,a			;7de4
	jp nz,colores_1_izquierda_p1		;7de5
	inc h			;7de8
	bit 3,h		;7de9   ; hasta el tercio siguiente
	jp z,colores_1_izquierda_p1		;7deb
	ld c,088h		;7dee
	ld a,(0c12fh)		;7df0   ; el color del cielo
	ld e,a			;7df3
colores_1_izquierda_p2:
	ld l,c			;7df4
colores_1_izquierda_p3:
	ld a,e			;7df5
	call 0004dh		;7df6   ; BIOS WRTVRM - Writes data in VRAM
	ld a,l			;7df9
	add a,d			;7dfa   ; el caracter siguiente
	ld l,a			;7dfb
	jp nc,colores_1_izquierda_p3		;7dfc
	ld a,c			;7dff
	add a,009h		;7e00   ; en diagonal
	ret c			;7e02
	ld c,a			;7e03
	and 007h		;7e04
	jp nz,colores_1_izquierda_p2		;7e06
	ld c,0c8h		;7e09
	inc h			;7e0b
	jp colores_1_izquierda_p2		;7e0c
endereza_1_izquierda:		; los colores, a los de la recta
	ld a,(0c12fh)		;7e0f   ; el cielo
	ld e,a			;7e12
	ld bc,00040h		;7e13   ; 64 lineas
	ld hl,02600h		;7e16   ; el color del caracter 192, linea 0
	call 00056h		;7e19   ; BIOS FILVRM - Fills VRAM with value
	ld a,e			;7e1c
	ld bc,00080h		;7e1d   ; 128 lineas
	inc h			;7e20
	call 00056h		;7e21   ; BIOS FILVRM - Fills VRAM with value
	ld c,088h		;7e24
	ld a,(0c12eh)		;7e26   ; el color de la pista contra la hierba
	ld e,a			;7e29
	ld d,008h		;7e2a
	ld h,008h		;7e2c
endereza_1_izquierda_p1:
	ld l,c			;7e2e
endereza_1_izquierda_p2:
	xor a			;7e2f
	call 0004dh		;7e30   ; BIOS WRTVRM - Writes data in VRAM
	set 5,h		;7e33
	ld a,e			;7e35
	call 0004dh		;7e36   ; BIOS WRTVRM - Writes data in VRAM
	res 5,h		;7e39
	ld a,l			;7e3b
	add a,d			;7e3c
	ld l,a			;7e3d
	jp nc,endereza_1_izquierda_p2		;7e3e
	ld a,c			;7e41
	add a,009h		;7e42   ; en diagonal
	ret c			;7e44
	ld c,a			;7e45
	and 007h		;7e46
	jp nz,endereza_1_izquierda_p1		;7e48
	ld c,0c8h		;7e4b
	inc h			;7e4d
	jp endereza_1_izquierda_p1		;7e4e
cartel_1_izquierda:		; como en recto, pero girado
	call distancia_a_la_pantalla		;7e51   ; B, el tamano; C, la linea
	ld a,b			;7e54
	and a			;7e55
	jp m,esconde_el_sprite		;7e56
	ex af,af'			;7e59   ; lo guarda en los de repuesto
	jp c,cartel_1_izquierda_p5		;7e5a
	ex af,af'			;7e5d   ; y lo recupera
	ld a,c			;7e5e
	add a,a			;7e5f   ; la linea, por dos
	add a,000h		;7e60
	ld l,a			;7e62
	ld h,0c3h		;7e63
	ld a,(hl)			;7e65
	sub b			;7e66
	ld e,a			;7e67
	inc l			;7e68
	ld a,(hl)			;7e69
	sbc a,000h		;7e6a
	ld d,a			;7e6c
	ld h,a			;7e6d
	ld l,e			;7e6e
	sra d		;7e6f   ; un octavo
	rr e		;7e71
	sra d		;7e73   ; entre 2
	rr e		;7e75
	sra d		;7e77   ; entre 2
	jr z,cartel_1_izquierda_p1		;7e79
	jp p,esconde_el_sprite		;7e7b
cartel_1_izquierda_p1:
	rr e		;7e7e
	ld a,040h		;7e80   ; en que linea cae
	sub c			;7e82
	sub e			;7e83
	jp m,esconde_el_sprite		;7e84
	jp z,esconde_el_sprite		;7e87
	ld d,a			;7e8a
	ld a,040h		;7e8b   ; en que linea cae
	sub c			;7e8d
	srl a		;7e8e   ; entre 8
	srl a		;7e90
	srl a		;7e92
	add a,080h		;7e94
	add a,l			;7e96
	ld e,a			;7e97
	ld a,h			;7e98
	adc a,000h		;7e99
	jp nz,esconde_el_sprite		;7e9b
	ld hl,03820h		;7e9e   ; el dibujo del de la derecha
	push hl			;7ea1
	ld hl,0a36fh		;7ea2   ; un arbusto
	ld a,(0c0f2h)		;7ea5   ; el color de los arbustos
	ld (0c0f1h),a		;7ea8   ; el color del cartel
	ld a,(0c0f0h)		;7eab   ; a la derecha, una flecha
	and a			;7eae   ; se acerca una curva?
	jp z,cartel_1_izquierda_p2		;7eaf
	ld hl,0a46fh		;7eb2   ; una flecha
	ld a,(0c0f3h)		;7eb5   ; el color de las flechas
	ld (0c0f1h),a		;7eb8   ; el color del cartel
cartel_1_izquierda_p2:
	push hl			;7ebb
	ld a,040h		;7ebc   ; en que linea cae
	sub d			;7ebe
	ld c,a			;7ebf
	ld a,b			;7ec0
	ld b,e			;7ec1
	cp 004h		;7ec2
	jp nc,cartel_1_izquierda_p3		;7ec4
	inc a			;7ec7
cartel_1_izquierda_p3:
	and 0feh		;7ec8
	ld d,a			;7eca
	ld e,004h		;7ecb
	jp z,cartel_en_recto_p5		;7ecd
cartel_1_izquierda_p4:
	sla e		;7ed0
	sub 002h		;7ed2
	jp nz,cartel_1_izquierda_p4		;7ed4
	jp cartel_en_recto_p5		;7ed7
cartel_1_izquierda_p5:
	ex af,af'			;7eda   ; lo guarda en los de repuesto
	ld a,c			;7edb
	add a,a			;7edc   ; por 2
	add a,080h		;7edd
	ld l,a			;7edf
	ld h,0c3h		;7ee0
	ld a,(hl)			;7ee2
	add a,b			;7ee3
	ld e,a			;7ee4
	inc l			;7ee5
	ld a,(hl)			;7ee6
	adc a,000h		;7ee7
	ld d,a			;7ee9
	ld h,a			;7eea
	ld l,e			;7eeb
	sra d		;7eec   ; un octavo
	rr e		;7eee
	sra d		;7ef0   ; entre 2
	rr e		;7ef2
	sra d		;7ef4   ; entre 2
	jr z,cartel_1_izquierda_p6		;7ef6
	jp p,esconde_el_sprite		;7ef8
cartel_1_izquierda_p6:
	rr e		;7efb
	ld a,040h		;7efd   ; en que linea cae
	sub c			;7eff
	sub e			;7f00
	jp m,esconde_el_sprite		;7f01
	jp z,esconde_el_sprite		;7f04
	ld d,a			;7f07
	ld a,040h		;7f08   ; en que linea cae
	sub c			;7f0a
	srl a		;7f0b   ; entre 8
	srl a		;7f0d
	srl a		;7f0f
	add a,080h		;7f11
	add a,l			;7f13
	ld e,a			;7f14
	ld a,h			;7f15
	adc a,000h		;7f16
	jp nz,esconde_el_sprite		;7f18
	ld hl,03840h		;7f1b   ; el dibujo del de la izquierda
	push hl			;7f1e
	ld hl,0a2efh		;7f1f   ; un arbusto
	ld a,(0c0f2h)		;7f22   ; el color de los arbustos
	ld (0c0f1h),a		;7f25   ; el color del cartel
	ld a,(0c0efh)		;7f28   ; a la izquierda, una flecha
	and a			;7f2b   ; se acerca una curva?
	jp z,cartel_1_izquierda_p2		;7f2c
	ld hl,0a3efh		;7f2f   ; una flecha
	ld a,(0c0f3h)		;7f32   ; el color de las flechas
	ld (0c0f1h),a		;7f35   ; el color del cartel
	jp cartel_1_izquierda_p2		;7f38
horizonte_1_izquierda:		; tambien inclinado
	ld b,a			;7f3b
	ex af,af'			;7f3c   ; lo guarda en los de repuesto
	ld l,a			;7f3d
	ld h,01bh		;7f3e
	ld a,b			;7f40
	and 0f8h		;7f41   ; su fila, segun la columna
	rrca			;7f43
	rrca			;7f44
	rrca			;7f45
	add a,010h		;7f46
	ld c,a			;7f48
	ld a,(0c117h)		;7f49   ; si hay montana, ciudad o nube
	and a			;7f4c   ; una nube
	ld a,c			;7f4d
	jp nz,horizonte_1_izquierda_p1		;7f4e
	sub 020h		;7f51
horizonte_1_izquierda_p1:
	call 0004dh		;7f53   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;7f56
	ex af,af'			;7f57   ; y lo recupera
	sub 010h		;7f58   ; con el truco de los 32 puntos
	ld d,a			;7f5a
	rra			;7f5b   ; entre 2
	and 080h		;7f5c
	ld e,a			;7f5e
	ld a,d			;7f5f
	jp z,horizonte_1_izquierda_p2		;7f60
	add a,020h		;7f63   ; su sitio de verdad
horizonte_1_izquierda_p2:
	call 0004dh		;7f65   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;7f68
	inc l			;7f69
	ld a,(0c116h)		;7f6a   ; el color del horizonte
	or e			;7f6d   ; su color, y el bit
	call 0004dh		;7f6e   ; BIOS WRTVRM - Writes data in VRAM
	ld de,03860h		;7f71
	ld bc,00020h		;7f74   ; 32 bytes
	ld a,(0c117h)		;7f77   ; si hay montana, ciudad o nube
	cp 001h		;7f7a   ; una montana?
	jp z,horizonte_1_izquierda_p3		;7f7c
	jp c,horizonte_en_recto_p4		;7f7f
	ld hl,0a68fh		;7f82   ; la ciudad, inclinada
	jp 0005ch		;7f85   ; BIOS LDIRVM - Block transfers to VRAM from memory
horizonte_1_izquierda_p3:
	ld hl,0a5afh		;7f88   ; la montana, inclinada
	jp 0005ch		;7f8b   ; BIOS LDIRVM - Block transfers to VRAM from memory
aceite_1_izquierda:		; girado
	call distancia_a_la_pantalla		;7f8e   ; a que distancia esta en la pantalla
	ld a,b			;7f91
	and a			;7f92
	jp m,esconde_el_sprite		;7f93
	ld a,c			;7f96
	add a,a			;7f97   ; por 2
	add a,000h		;7f98
	ld l,a			;7f9a
	ld h,0c3h		;7f9b   ; el borde de la pista
	ld a,c			;7f9d
	add a,080h		;7f9e
	ld e,a			;7fa0
	ld d,0c0h		;7fa1
	ld a,(de)			;7fa3
	add a,(hl)			;7fa4
	ld e,a			;7fa5
	inc l			;7fa6
	ld a,(hl)			;7fa7
	adc a,000h		;7fa8
	ld d,a			;7faa
	ld h,d			;7fab
	ld l,e			;7fac
	sra d		;7fad   ; un octavo
	rr e		;7faf
	sra d		;7fb1   ; entre 2
	rr e		;7fb3
	sra d		;7fb5   ; entre 2
	jr z,aceite_1_izquierda_p1		;7fb7
	jp p,esconde_el_sprite		;7fb9
aceite_1_izquierda_p1:
	rr e		;7fbc
	ld a,040h		;7fbe   ; en que linea cae
	sub c			;7fc0
	sub e			;7fc1
	jp m,esconde_el_sprite		;7fc2
	jp z,esconde_el_sprite		;7fc5
	ex de,hl			;7fc8   ; la columna, en el centro
	ld l,a			;7fc9
	ld a,040h		;7fca
	sub c			;7fcc
	srl a		;7fcd   ; entre 8
	srl a		;7fcf
	srl a		;7fd1
	add a,080h		;7fd3
	add a,e			;7fd5
	ld e,a			;7fd6
	ld a,d			;7fd7
	adc a,000h		;7fd8
	jp nz,esconde_el_sprite		;7fda
	ld d,e			;7fdd
	ld a,040h		;7fde
	sub l			;7fe0
	ld c,a			;7fe1
	jp aceite_en_recto_p1		;7fe2
rival_1_izquierda:		; girado
	call distancia_a_la_pantalla		;7fe5   ; B, el tamano; C, la linea
	ld a,b			;7fe8
	and a			;7fe9
	jp m,esconde_al_rival		;7fea   ; sus cuatro sprites
	ld a,c			;7fed
	add a,a			;7fee   ; por 2
	add a,000h		;7fef
	ld l,a			;7ff1
	ld h,0c3h		;7ff2   ; el borde de la pista
	ld a,c			;7ff4
	add a,080h		;7ff5
	ld e,a			;7ff7
	ld d,0c0h		;7ff8
	ld a,(de)			;7ffa
	add a,(hl)			;7ffb
	ld e,a			;7ffc
	inc l			;7ffd
	ld a,(hl)			;7ffe
	adc a,000h		;7fff
	ld d,a			;8001
	ld h,d			;8002
	ld l,e			;8003
	sra d		;8004   ; un octavo
	rr e		;8006
	sra d		;8008   ; entre 2
	rr e		;800a
	sra d		;800c   ; entre 2
	jr z,rival_1_izquierda_p1		;800e
	jp p,esconde_al_rival		;8010   ; sus cuatro sprites
rival_1_izquierda_p1:
	rr e		;8013
	ld a,040h		;8015   ; en que linea cae
	sub c			;8017
	sub e			;8018
	jp m,esconde_al_rival		;8019   ; sus cuatro sprites
	jp z,esconde_al_rival		;801c   ; sus cuatro sprites
	ex de,hl			;801f   ; la columna, en el centro
	ld l,a			;8020
	ld a,040h		;8021
	sub c			;8023
	srl a		;8024   ; entre 8
	srl a		;8026
	srl a		;8028
	add a,080h		;802a
	add a,e			;802c
	ld e,a			;802d
	ld a,d			;802e
	adc a,000h		;802f
	jp nz,esconde_al_rival		;8031   ; sus cuatro sprites
	ld d,e			;8034
	ld a,040h		;8035
	sub l			;8037
	ld c,a			;8038
	ld e,000h		;8039
	jp pinta_al_rival		;803b   ; de hasta ocho sprites, segun lo cerca
gira_3_derecha:		; los dos bordes, a la mitad
	ld e,000h		;803e
	ld h,0c4h		;8040   ; donde queda girado
	exx			;8042
	ld bc,00000h		;8043   ; desde la linea de mas cerca
	ld hl,0c37fh		;8046   ; el borde izquierdo
	call gira_un_borde_3_derecha		;8049   ; linea a linea
	ld e,000h		;804c
	ld h,0c5h		;804e   ; donde queda girado
	exx			;8050
	ld bc,00000h		;8051
	ld hl,0c3ffh		;8054   ; y el derecho
gira_un_borde_3_derecha:		; linea a linea
	ld d,(hl)			;8057   ; el borde derecho de la pista en cada linea
	dec l			;8058
	ld e,(hl)			;8059   ; el borde derecho de la pista en cada linea
	dec l			;805a
	ex de,hl			;805b
	push hl			;805c
	ld a,l			;805d
	sra h		;805e   ; la mitad del desvio
	rra			;8060   ; entre 2
	add a,b			;8061
	jr z,gira_un_borde_3_derecha_p1		;8062
	ld l,a			;8064
	ld a,h			;8065
	adc a,c			;8066
	jr nz,gira_un_borde_3_derecha_p1		;8067
	ld a,l			;8069
	add a,a			;806a   ; por 2
	jr c,gira_un_borde_3_derecha_p1		;806b
	exx			;806d
	add a,e			;806e
	ld l,a			;806f
	exx			;8070
	pop hl			;8071
	ld a,l			;8072
	ld l,b			;8073
	srl l		;8074   ; entre 2
	sub l			;8076
	exx			;8077
	ld (hl),a			;8078
	inc l			;8079
	exx			;807a
	ld a,h			;807b
	sbc a,c			;807c
	exx			;807d
	ld (hl),a			;807e
	exx			;807f
	ex de,hl			;8080
	inc b			;8081
	bit 6,b		;8082   ; 64 lineas
	jp z,gira_un_borde_3_derecha		;8084   ; linea a linea
	ret			;8087
gira_un_borde_3_derecha_p1:
	pop hl			;8088
	ex de,hl			;8089
	inc b			;808a
	bit 6,b		;808b   ; fuera: 64 lineas
	jp z,gira_un_borde_3_derecha		;808d   ; linea a linea
	ret			;8090
dibuja_3_derecha:		; la carretera, inclinada
	ld h,0d8h		;8091
	ld a,0ech		;8093   ; el cielo, en diagonal
	ld bc,010ffh		;8095
dibuja_3_derecha_p1:
	ld l,a			;8098
dibuja_3_derecha_p2:
	ld (hl),c			;8099   ; vacio
	inc l			;809a
	jp nz,dibuja_3_derecha_p2		;809b
	inc h			;809e
	sub b			;809f   ; dos caracteres menos
	jp nc,dibuja_3_derecha_p1		;80a0
dibuja_3_derecha_p3:
	ld (hl),c			;80a3
	inc l			;80a4
	jp nz,dibuja_3_derecha_p3		;80a5
	ld hl,0d8f0h		;80a8   ; donde se monta la carretera
	ld (hl),000h		;80ab   ; donde se monta la carretera
	ld l,0f8h		;80ad
	ld (hl),000h		;80af   ; donde se monta la carretera
	ex de,hl			;80b1
	inc e			;80b2
	exx			;80b3
	ld hl,0c4fdh		;80b4   ; un borde, ya girado
	ld bc,0f101h		;80b7
dibuja_3_derecha_p4:
	ld e,(hl)			;80ba   ; un borde, ya girado
	dec l			;80bb
	ld a,(hl)			;80bc   ; un borde, ya girado
	dec l			;80bd
	add a,080h		;80be   ; desde el centro
	ld d,a			;80c0
	ld a,e			;80c1
	adc a,000h		;80c2   ; fuera?
	jp m,dibuja_3_derecha_p7		;80c4
	jp nz,dibuja_3_derecha_p10		;80c7
	ld a,d			;80ca
	cp b			;80cb
	jr c,dibuja_3_derecha_p7		;80cc
	exx			;80ce
	ld c,a			;80cf
	and 007h		;80d0   ; en que punto del caracter
	add a,075h		;80d2   ; media linea de ese
	ld l,a			;80d4
	ld h,091h		;80d5
	ld b,(hl)			;80d7   ; la vecina de arriba
	ld a,c			;80d8
	and 0f8h		;80d9
	add a,e			;80db
	add a,008h		;80dc
	ld l,a			;80de
	ld h,d			;80df
	ld (hl),b			;80e0   ; el trozo del borde
	ld a,c			;80e1
	exx			;80e2
	sub b			;80e3
	exx			;80e4
	inc a			;80e5
	rrca			;80e6
	rrca			;80e7
	rrca			;80e8
	and 01fh		;80e9
	jr z,dibuja_3_derecha_p6		;80eb
	ld b,a			;80ed
	ld c,000h		;80ee
dibuja_3_derecha_p5:
	ld a,l			;80f0
	sub 008h		;80f1   ; los de al lado
	ld l,a			;80f3
	ld (hl),c			;80f4
	djnz dibuja_3_derecha_p5		;80f5
dibuja_3_derecha_p6:
	exx			;80f7
dibuja_3_derecha_p7:
	inc c			;80f8
	ld a,c			;80f9
	and 003h		;80fa   ; cada cuatro lineas
	jr z,dibuja_3_derecha_p8		;80fc
	exx			;80fe
	inc e			;80ff
	exx			;8100
	jp dibuja_3_derecha_p4		;8101
dibuja_3_derecha_p8:
	ld a,b			;8104
	sub 008h		;8105   ; un caracter mas a la izquierda
	jr c,dibuja_3_derecha_p9		;8107
	ld b,a			;8109
dibuja_3_derecha_p9:
	exx			;810a
	inc e			;810b
	exx			;810c
	jr nz,dibuja_3_derecha_p4		;810d
	exx			;810f
	ld e,0f8h		;8110   ; la ultima columna
	inc d			;8112   ; una fila mas
	exx			;8113
	and c			;8114
	jp p,dibuja_3_derecha_p4		;8115
	jp dibuja_3_derecha_el_otro_borde		;8118   ; lo mismo
dibuja_3_derecha_p10:
	ld a,b			;811b
	add a,007h		;811c
	exx			;811e
	add a,e			;811f
	ld l,a			;8120
	ld h,d			;8121
	ld c,000h		;8122   ; fuera de la pantalla
dibuja_3_derecha_p11:
	ld (hl),c			;8124
	ld a,l			;8125
	add a,008h		;8126   ; los de al lado, vacios
	ld l,a			;8128
	jp nc,dibuja_3_derecha_p11		;8129
	jp dibuja_3_derecha_p6		;812c
dibuja_3_derecha_el_otro_borde:		; lo mismo
	ld de,0d8f9h		;812f   ; donde se monta la carretera
	exx			;8132
	ld hl,0c5fdh		;8133   ; el otro borde
	ld bc,0f101h		;8136
dibuja_3_derecha_el_otro_borde_p1:
	ld e,(hl)			;8139   ; el otro borde, ya girado
	dec l			;813a
	ld a,(hl)			;813b   ; el otro borde, ya girado
	dec l			;813c
	add a,080h		;813d   ; desde el centro
	ld d,a			;813f
	ld a,e			;8140
	adc a,000h		;8141   ; fuera?
	jp m,dibuja_3_derecha_el_otro_borde_p8		;8143
	jp nz,dibuja_3_derecha_el_otro_borde_p5		;8146
	ld a,d			;8149
	cp b			;814a
	jr c,dibuja_3_derecha_el_otro_borde_p8		;814b
	exx			;814d
	ld c,a			;814e
	and 007h		;814f   ; en que punto del caracter
	add a,07dh		;8151   ; media linea de ese
	ld l,a			;8153
	ld h,091h		;8154
	ld b,(hl)			;8156   ; la vecina de arriba
	ld a,c			;8157
	and 0f8h		;8158
	add a,e			;815a
	add a,008h		;815b
	ld l,a			;815d
	ld h,d			;815e
	ld a,b			;815f
	and (hl)			;8160
	ld (hl),a			;8161
	ld a,l			;8162
	add a,008h		;8163
	jr c,dibuja_3_derecha_el_otro_borde_p4		;8165
dibuja_3_derecha_el_otro_borde_p2:
	ld c,000h		;8167
dibuja_3_derecha_el_otro_borde_p3:
	ld l,a			;8169
	ld (hl),c			;816a
	ld a,l			;816b
	add a,008h		;816c
	jp nc,dibuja_3_derecha_el_otro_borde_p3		;816e
dibuja_3_derecha_el_otro_borde_p4:
	exx			;8171
dibuja_3_derecha_el_otro_borde_p5:
	inc c			;8172
	ld a,c			;8173
	and 003h		;8174   ; cada cuatro lineas
	jr z,dibuja_3_derecha_el_otro_borde_p6		;8176
	exx			;8178
	inc e			;8179
	exx			;817a
	jp dibuja_3_derecha_el_otro_borde_p1		;817b
dibuja_3_derecha_el_otro_borde_p6:
	ld a,b			;817e
	sub 008h		;817f   ; un caracter mas a la izquierda
	jr c,dibuja_3_derecha_el_otro_borde_p7		;8181
	ld b,a			;8183
dibuja_3_derecha_el_otro_borde_p7:
	exx			;8184
	inc e			;8185
	exx			;8186
	jr nz,dibuja_3_derecha_el_otro_borde_p1		;8187
	exx			;8189
	ld e,0f8h		;818a   ; la ultima columna
	inc d			;818c   ; una fila mas
	exx			;818d
	and c			;818e
	jp p,dibuja_3_derecha_el_otro_borde_p1		;818f
	ret			;8192
dibuja_3_derecha_el_otro_borde_p8:
	ld a,b			;8193
	add a,007h		;8194   ; la misma columna, en la fila de abajo
	exx			;8196
	add a,e			;8197
	ld h,d			;8198
	jp dibuja_3_derecha_el_otro_borde_p2		;8199
manda_3_derecha:		; solo lo que se ve
	ld hl,0d8ech		;819c   ; donde se monta la carretera
	ld bc,00014h		;819f   ; dos caracteres y medio, y mas por fila
manda_3_derecha_p1:
	ld a,h			;81a2
	sub 0d8h		;81a3
	ld d,a			;81a5
	ld e,l			;81a6
	push bc			;81a7
	push hl			;81a8
	call 0005ch		;81a9   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;81ac
	pop bc			;81ad
	inc h			;81ae   ; la fila siguiente
	ld a,l			;81af
	sub 010h		;81b0
	ld l,a			;81b2
	ld a,c			;81b3
	add a,010h		;81b4
	ld c,a			;81b6
	jp nc,manda_3_derecha_p1		;81b7
	ld l,b			;81ba
	ld bc,00100h		;81bb   ; la ultima, entera
	ld de,00f00h		;81be
	jp 0005ch		;81c1   ; BIOS LDIRVM - Block transfers to VRAM from memory
colores_3_derecha:		; el horizonte y la pista, en diagonal
	ld bc,0030fh		;81c4
	ld d,03fh		;81c7
	ld hl,000e5h		;81c9
	call tres_rayas_dos_veces_derecha		;81cc   ; el horizonte inclinado
	ld a,(0c12dh)		;81cf   ; la hierba contra el cielo
	ld d,a			;81d2
	ld a,(0c12eh)		;81d3   ; la pista contra la hierba
	ld e,a			;81d6
	ld hl,020e5h		;81d7   ; el color del caracter 28, linea 5
	ld bc,00003h		;81da   ; 3 lineas
	ld a,d			;81dd
	call 00056h		;81de   ; BIOS FILVRM - Fills VRAM with value
	ld l,0e9h		;81e1
	ld bc,00003h		;81e3   ; 3 lineas
	ld a,d			;81e6
	call 00056h		;81e7   ; BIOS FILVRM - Fills VRAM with value
	ld l,0ech		;81ea
	ld bc,00014h		;81ec   ; 20 lineas
	ld a,e			;81ef
	call 00056h		;81f0   ; BIOS FILVRM - Fills VRAM with value
	exx			;81f3
	ld hl,001d5h		;81f4
	call tres_rayas_dos_veces_derecha		;81f7   ; el horizonte inclinado
	ld hl,021d5h		;81fa   ; el color del caracter 58, linea 5
	ld bc,00003h		;81fd   ; 3 lineas
	ld a,d			;8200
	call 00056h		;8201   ; BIOS FILVRM - Fills VRAM with value
	ld l,0d9h		;8204
	ld bc,00003h		;8206   ; 3 lineas
	ld a,d			;8209
	call 00056h		;820a   ; BIOS FILVRM - Fills VRAM with value
	ld l,0dch		;820d
	ld bc,00024h		;820f   ; 36 lineas
	ld a,e			;8212
	call 00056h		;8213   ; BIOS FILVRM - Fills VRAM with value
	exx			;8216
	ld hl,002c5h		;8217
	call tres_rayas_dos_veces_derecha		;821a   ; el horizonte inclinado
	ld hl,022c5h		;821d   ; el color del caracter 88, linea 5
	ld bc,00003h		;8220   ; 3 lineas
	ld a,d			;8223
	call 00056h		;8224   ; BIOS FILVRM - Fills VRAM with value
	ld l,0c9h		;8227
	ld bc,00003h		;8229   ; 3 lineas
	ld a,d			;822c
	call 00056h		;822d   ; BIOS FILVRM - Fills VRAM with value
	ld l,0cch		;8230
	ld bc,00034h		;8232   ; 52 lineas
	ld a,e			;8235
	call 00056h		;8236   ; BIOS FILVRM - Fills VRAM with value
	exx			;8239
	ld hl,003b5h		;823a
	call tres_rayas_dos_veces_derecha		;823d   ; el horizonte inclinado
	ld hl,023b5h		;8240   ; el color del caracter 118, linea 5
	ld bc,00003h		;8243   ; 3 lineas
	ld a,d			;8246
	call 00056h		;8247   ; BIOS FILVRM - Fills VRAM with value
	ld l,0b9h		;824a
	ld bc,00003h		;824c   ; 3 lineas
	ld a,d			;824f
	call 00056h		;8250   ; BIOS FILVRM - Fills VRAM with value
	ld l,0bch		;8253
	ld bc,00042h		;8255   ; 66 lineas
	ld a,e			;8258
	call 00056h		;8259   ; BIOS FILVRM - Fills VRAM with value
	exx			;825c
	ld hl,004a5h		;825d
	call tres_rayas_dos_veces_derecha		;8260   ; el horizonte inclinado
	ld hl,024a5h		;8263   ; el color del caracter 148, linea 5
	ld bc,00003h		;8266   ; 3 lineas
	ld a,d			;8269
	call 00056h		;826a   ; BIOS FILVRM - Fills VRAM with value
	ld l,0a9h		;826d
	ld bc,00003h		;826f   ; 3 lineas
	ld a,d			;8272
	call 00056h		;8273   ; BIOS FILVRM - Fills VRAM with value
	ld l,0ach		;8276
	ld bc,00032h		;8278   ; 50 lineas
	ld a,e			;827b
	call 00056h		;827c   ; BIOS FILVRM - Fills VRAM with value
	ld l,0e0h		;827f
	ld bc,00004h		;8281   ; 4 lineas
	ld a,e			;8284
	call 00056h		;8285   ; BIOS FILVRM - Fills VRAM with value
	ld l,0e8h		;8288
	ld bc,00002h		;828a   ; 2 lineas
	ld a,e			;828d
	call 00056h		;828e   ; BIOS FILVRM - Fills VRAM with value
	exx			;8291
	ld hl,00595h		;8292
	call tres_rayas_dos_veces_derecha		;8295   ; el horizonte inclinado
	ld hl,02595h		;8298   ; el color del caracter 178, linea 5
	ld bc,00003h		;829b   ; 3 lineas
	ld a,d			;829e
	call 00056h		;829f   ; BIOS FILVRM - Fills VRAM with value
	ld l,099h		;82a2
	ld bc,00003h		;82a4   ; 3 lineas
	ld a,d			;82a7
	call 00056h		;82a8   ; BIOS FILVRM - Fills VRAM with value
	ld l,09ch		;82ab
	ld bc,00022h		;82ad   ; 34 lineas
	ld a,e			;82b0
	call 00056h		;82b1   ; BIOS FILVRM - Fills VRAM with value
	ld l,0c0h		;82b4
	ld bc,00004h		;82b6   ; 4 lineas
	ld a,e			;82b9
	call 00056h		;82ba   ; BIOS FILVRM - Fills VRAM with value
	ld l,0c8h		;82bd
	ld bc,00002h		;82bf   ; 2 lineas
	ld a,e			;82c2
	call 00056h		;82c3   ; BIOS FILVRM - Fills VRAM with value
	exx			;82c6
	ld hl,00685h		;82c7
	call tres_rayas_dos_veces_derecha		;82ca   ; el horizonte inclinado
	ld hl,02685h		;82cd   ; el color del caracter 208, linea 5
	ld bc,00003h		;82d0   ; 3 lineas
	ld a,d			;82d3
	call 00056h		;82d4   ; BIOS FILVRM - Fills VRAM with value
	ld l,089h		;82d7
	ld bc,00003h		;82d9   ; 3 lineas
	ld a,d			;82dc
	call 00056h		;82dd   ; BIOS FILVRM - Fills VRAM with value
	ld l,08ch		;82e0
	ld bc,00012h		;82e2   ; 18 lineas
	ld a,e			;82e5
	call 00056h		;82e6   ; BIOS FILVRM - Fills VRAM with value
	ld l,0a0h		;82e9
	ld bc,00004h		;82eb   ; 4 lineas
	ld a,e			;82ee
	call 00056h		;82ef   ; BIOS FILVRM - Fills VRAM with value
	ld l,0a8h		;82f2
	ld bc,00002h		;82f4   ; 2 lineas
	ld a,e			;82f7
	call 00056h		;82f8   ; BIOS FILVRM - Fills VRAM with value
	exx			;82fb
	ld hl,00775h		;82fc
	call tres_rayas_dos_veces_derecha		;82ff   ; el horizonte inclinado
	ld hl,02775h		;8302   ; el color del caracter 238, linea 5
	ld bc,00002h		;8305   ; 2 lineas
	ld a,d			;8308
	call 00056h		;8309   ; BIOS FILVRM - Fills VRAM with value
	ld l,079h		;830c
	ld bc,00003h		;830e   ; 3 lineas
	ld a,d			;8311
	call 00056h		;8312   ; BIOS FILVRM - Fills VRAM with value
	ld l,07ch		;8315
	ld bc,00002h		;8317   ; 2 lineas
	ld a,e			;831a
	call 00056h		;831b   ; BIOS FILVRM - Fills VRAM with value
	ld l,080h		;831e
	ld bc,00004h		;8320   ; 4 lineas
	ld a,e			;8323
	call 00056h		;8324   ; BIOS FILVRM - Fills VRAM with value
	ld l,088h		;8327
	ld bc,00002h		;8329   ; 2 lineas
	ld a,e			;832c
	call 00056h		;832d   ; BIOS FILVRM - Fills VRAM with value
	ld a,(0c12fh)		;8330   ; el color del cielo
	ld e,a			;8333
	ld hl,02857h		;8334   ; el color del caracter 266, linea 7
	ld a,e			;8337
	call 0004dh		;8338   ; BIOS WRTVRM - Writes data in VRAM
	ld l,05dh		;833b
	ld bc,00003h		;833d   ; 3 lineas
	ld a,e			;8340
	call 00056h		;8341   ; BIOS FILVRM - Fills VRAM with value
	ld l,063h		;8344
	ld bc,00002h		;8346   ; 2 lineas
	ld a,e			;8349
	call 00056h		;834a   ; BIOS FILVRM - Fills VRAM with value
	ld l,065h		;834d
	ld bc,00003h		;834f   ; 3 lineas
	ld a,d			;8352
	call 00056h		;8353   ; BIOS FILVRM - Fills VRAM with value
	ld l,06ah		;8356
	ld bc,00002h		;8358   ; 2 lineas
	ld a,d			;835b
	call 00056h		;835c   ; BIOS FILVRM - Fills VRAM with value
	exx			;835f
	ld hl,00865h		;8360
	call tres_rayas_dos_veces_derecha		;8363   ; el horizonte inclinado
	ld hl,02937h		;8366   ; el color del caracter 294, linea 7
	ld a,e			;8369
	call 0004dh		;836a   ; BIOS WRTVRM - Writes data in VRAM
	ld l,03dh		;836d
	ld bc,00003h		;836f   ; 3 lineas
	ld a,e			;8372
	call 00056h		;8373   ; BIOS FILVRM - Fills VRAM with value
	ld l,043h		;8376
	ld bc,00012h		;8378   ; 18 lineas
	ld a,e			;837b
	call 00056h		;837c   ; BIOS FILVRM - Fills VRAM with value
	ld l,055h		;837f
	ld bc,00003h		;8381   ; 3 lineas
	ld a,d			;8384
	call 00056h		;8385   ; BIOS FILVRM - Fills VRAM with value
	ld l,058h		;8388
	ld a,e			;838a
	call 0004dh		;838b   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;838e
	ld bc,00003h		;838f   ; 3 lineas
	ld a,d			;8392
	call 00056h		;8393   ; BIOS FILVRM - Fills VRAM with value
	exx			;8396
	ld hl,00955h		;8397
	call tres_rayas_dos_veces_derecha		;839a   ; el horizonte inclinado
	ld hl,02a17h		;839d   ; el color del caracter 322, linea 7
	ld a,e			;83a0
	call 0004dh		;83a1   ; BIOS WRTVRM - Writes data in VRAM
	ld l,01dh		;83a4
	ld bc,00003h		;83a6   ; 3 lineas
	ld a,e			;83a9
	call 00056h		;83aa   ; BIOS FILVRM - Fills VRAM with value
	ld l,023h		;83ad
	ld bc,00022h		;83af   ; 34 lineas
	ld a,e			;83b2
	call 00056h		;83b3   ; BIOS FILVRM - Fills VRAM with value
	ld l,045h		;83b6
	ld bc,00003h		;83b8   ; 3 lineas
	ld a,d			;83bb
	call 00056h		;83bc   ; BIOS FILVRM - Fills VRAM with value
	ld l,048h		;83bf
	ld a,e			;83c1
	call 0004dh		;83c2   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;83c5
	ld bc,00003h		;83c6   ; 3 lineas
	ld a,d			;83c9
	call 00056h		;83ca   ; BIOS FILVRM - Fills VRAM with value
	exx			;83cd
	ld hl,00a45h		;83ce
	call tres_rayas_dos_veces_derecha		;83d1   ; el horizonte inclinado
	ld hl,02b03h		;83d4   ; el color del caracter 352, linea 3
	ld bc,00032h		;83d7   ; 50 lineas
	ld a,e			;83da
	call 00056h		;83db   ; BIOS FILVRM - Fills VRAM with value
	ld l,035h		;83de
	ld bc,00003h		;83e0   ; 3 lineas
	ld a,d			;83e3
	call 00056h		;83e4   ; BIOS FILVRM - Fills VRAM with value
	ld l,038h		;83e7
	ld a,e			;83e9
	call 0004dh		;83ea   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;83ed
	ld bc,00003h		;83ee   ; 3 lineas
	ld a,d			;83f1
	call 00056h		;83f2   ; BIOS FILVRM - Fills VRAM with value
	exx			;83f5
	ld hl,00b35h		;83f6
	call tres_rayas_dos_veces_derecha		;83f9   ; el horizonte inclinado
	ld hl,02c00h		;83fc   ; el color del caracter 384, linea 0
	ld bc,00025h		;83ff   ; 37 lineas
	ld a,e			;8402
	call 00056h		;8403   ; BIOS FILVRM - Fills VRAM with value
	ld l,025h		;8406
	ld bc,00003h		;8408   ; 3 lineas
	ld a,d			;840b
	call 00056h		;840c   ; BIOS FILVRM - Fills VRAM with value
	ld l,028h		;840f
	ld a,e			;8411
	call 0004dh		;8412   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8415
	ld bc,00003h		;8416   ; 3 lineas
	ld a,d			;8419
	call 00056h		;841a   ; BIOS FILVRM - Fills VRAM with value
	exx			;841d
	ld hl,00c25h		;841e
	call tres_rayas_dos_veces_derecha		;8421   ; el horizonte inclinado
	ld hl,02d00h		;8424   ; el color del caracter 416, linea 0
	ld bc,00015h		;8427   ; 21 lineas
	ld a,e			;842a
	call 00056h		;842b   ; BIOS FILVRM - Fills VRAM with value
	ld l,015h		;842e
	ld bc,00003h		;8430   ; 3 lineas
	ld a,d			;8433
	call 00056h		;8434   ; BIOS FILVRM - Fills VRAM with value
	ld l,018h		;8437
	ld a,e			;8439
	call 0004dh		;843a   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;843d
	ld bc,00003h		;843e   ; 3 lineas
	ld a,d			;8441
	call 00056h		;8442   ; BIOS FILVRM - Fills VRAM with value
	exx			;8445
	ld hl,00d15h		;8446
	call tres_rayas_dos_veces_derecha		;8449   ; el horizonte inclinado
	ld hl,02e00h		;844c   ; el color del caracter 448, linea 0
	ld bc,00005h		;844f   ; 5 lineas
	ld a,e			;8452
	call 00056h		;8453   ; BIOS FILVRM - Fills VRAM with value
	ld l,005h		;8456
	ld bc,00003h		;8458   ; 3 lineas
	ld a,d			;845b
	call 00056h		;845c   ; BIOS FILVRM - Fills VRAM with value
	ld l,008h		;845f
	ld a,e			;8461
	call 0004dh		;8462   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8465
	ld bc,00003h		;8466   ; 3 lineas
	ld a,d			;8469
	call 00056h		;846a   ; BIOS FILVRM - Fills VRAM with value
	exx			;846d
	ld hl,00e05h		;846e
tres_rayas_dos_veces_derecha:		; el horizonte inclinado
	ld a,b			;8471
	call 0004dh		;8472   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8475
	ld a,c			;8476
	call 0004dh		;8477   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;847a
	ld a,d			;847b
	call 0004dh		;847c   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;847f
	inc l			;8480
	ld a,b			;8481
	call 0004dh		;8482   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8485
	ld a,c			;8486
	call 0004dh		;8487   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;848a
	ld a,d			;848b
	call 0004dh		;848c   ; BIOS WRTVRM - Writes data in VRAM
	exx			;848f
	ret			;8490
endereza_3_derecha:		; los colores, a los de la segunda
	ld a,(0c12dh)		;8491   ; el color de la hierba contra el cielo
	ld d,a			;8494
	ld a,(0c12fh)		;8495   ; el cielo
	ld e,a			;8498
	ld hl,020e5h		;8499   ; el color del caracter 28, linea 5
	ld bc,0001bh		;849c   ; 27 lineas
	ld a,e			;849f
	call 00056h		;84a0   ; BIOS FILVRM - Fills VRAM with value
	ld hl,021d5h		;84a3   ; el color del caracter 58, linea 5
	ld bc,0002bh		;84a6   ; 43 lineas
	ld a,e			;84a9
	call 00056h		;84aa   ; BIOS FILVRM - Fills VRAM with value
	ld hl,022c5h		;84ad   ; el color del caracter 88, linea 5
	ld bc,0003bh		;84b0   ; 59 lineas
	ld a,e			;84b3
	call 00056h		;84b4   ; BIOS FILVRM - Fills VRAM with value
	ld hl,023b5h		;84b7   ; el color del caracter 118, linea 5
	ld bc,00048h		;84ba   ; 72 lineas
	ld a,e			;84bd
	call 00056h		;84be   ; BIOS FILVRM - Fills VRAM with value
	ld l,0f7h		;84c1
	ld a,d			;84c3
	call 0004dh		;84c4   ; BIOS WRTVRM - Writes data in VRAM
	ld l,0fdh		;84c7
	ld a,d			;84c9
	call 0004dh		;84ca   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,024a5h		;84cd   ; el color del caracter 148, linea 5
	ld bc,00038h		;84d0   ; 56 lineas
	ld a,e			;84d3
	call 00056h		;84d4   ; BIOS FILVRM - Fills VRAM with value
	ld l,0d7h		;84d7
	ld a,d			;84d9
	call 0004dh		;84da   ; BIOS WRTVRM - Writes data in VRAM
	ld l,0ddh		;84dd
	ld a,d			;84df
	call 0004dh		;84e0   ; BIOS WRTVRM - Writes data in VRAM
	ld l,0e0h		;84e3
	ld bc,00003h		;84e5   ; 3 lineas
	ld a,e			;84e8
	call 00056h		;84e9   ; BIOS FILVRM - Fills VRAM with value
	ld l,0e3h		;84ec
	ld a,d			;84ee
	call 0004dh		;84ef   ; BIOS WRTVRM - Writes data in VRAM
	ld l,0e8h		;84f2
	ld a,e			;84f4
	call 0004dh		;84f5   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;84f8
	ld a,d			;84f9
	call 0004dh		;84fa   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,02595h		;84fd   ; el color del caracter 178, linea 5
	ld bc,00028h		;8500   ; 40 lineas
	ld a,e			;8503
	call 00056h		;8504   ; BIOS FILVRM - Fills VRAM with value
	ld l,0b7h		;8507
	ld a,d			;8509
	call 0004dh		;850a   ; BIOS WRTVRM - Writes data in VRAM
	ld l,0bdh		;850d
	ld a,d			;850f
	call 0004dh		;8510   ; BIOS WRTVRM - Writes data in VRAM
	ld l,0c0h		;8513
	ld bc,00003h		;8515   ; 3 lineas
	ld a,e			;8518
	call 00056h		;8519   ; BIOS FILVRM - Fills VRAM with value
	ld l,0c3h		;851c
	ld a,d			;851e
	call 0004dh		;851f   ; BIOS WRTVRM - Writes data in VRAM
	ld l,0c8h		;8522
	ld a,e			;8524
	call 0004dh		;8525   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8528
	ld a,d			;8529
	call 0004dh		;852a   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,02685h		;852d   ; el color del caracter 208, linea 5
	ld bc,00018h		;8530   ; 24 lineas
	ld a,e			;8533
	call 00056h		;8534   ; BIOS FILVRM - Fills VRAM with value
	ld l,097h		;8537
	ld a,d			;8539
	call 0004dh		;853a   ; BIOS WRTVRM - Writes data in VRAM
	ld l,09dh		;853d
	ld a,d			;853f
	call 0004dh		;8540   ; BIOS WRTVRM - Writes data in VRAM
	ld l,0a0h		;8543
	ld bc,00003h		;8545   ; 3 lineas
	ld a,e			;8548
	call 00056h		;8549   ; BIOS FILVRM - Fills VRAM with value
	ld l,0a3h		;854c
	ld a,d			;854e
	call 0004dh		;854f   ; BIOS WRTVRM - Writes data in VRAM
	ld l,0a8h		;8552
	ld a,e			;8554
	call 0004dh		;8555   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8558
	ld a,d			;8559
	call 0004dh		;855a   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,02775h		;855d   ; el color del caracter 238, linea 5
	ld bc,00008h		;8560   ; 8 lineas
	ld a,e			;8563
	call 00056h		;8564   ; BIOS FILVRM - Fills VRAM with value
	ld l,077h		;8567
	ld a,d			;8569
	call 0004dh		;856a   ; BIOS WRTVRM - Writes data in VRAM
	ld l,07dh		;856d
	ld a,d			;856f
	call 0004dh		;8570   ; BIOS WRTVRM - Writes data in VRAM
	ld l,080h		;8573
	ld bc,00003h		;8575   ; 3 lineas
	ld a,e			;8578
	call 00056h		;8579   ; BIOS FILVRM - Fills VRAM with value
	ld l,083h		;857c
	ld a,d			;857e
	call 0004dh		;857f   ; BIOS WRTVRM - Writes data in VRAM
	ld l,088h		;8582
	ld a,e			;8584
	call 0004dh		;8585   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8588
	ld a,d			;8589
	call 0004dh		;858a   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,00869h		;858d
endereza_3_derecha_p1:
	xor a			;8590
	ld bc,00003h		;8591   ; 3 lineas
	call 00056h		;8594   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;8597
	sub 004h		;8598
	ld l,a			;859a
	xor a			;859b
	ld bc,00003h		;859c   ; 3 lineas
	call 00056h		;859f   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;85a2
	sub 00ch		;85a3
	jr c,endereza_3_derecha_p2		;85a5
	ld l,a			;85a7
	inc h			;85a8
	jp endereza_3_derecha_p1		;85a9
endereza_3_derecha_p2:
	ld a,(0c12eh)		;85ac   ; el color de la pista contra la hierba
	ld e,a			;85af
	ld hl,02857h		;85b0   ; el color del caracter 266, linea 7
	ld a,d			;85b3
	call 0004dh		;85b4   ; BIOS WRTVRM - Writes data in VRAM
	ld l,05dh		;85b7
	ld a,d			;85b9
	call 0004dh		;85ba   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;85bd
	ld bc,00002h		;85be   ; 2 lineas
	ld a,e			;85c1
	call 00056h		;85c2   ; BIOS FILVRM - Fills VRAM with value
	ld l,063h		;85c5
	ld a,d			;85c7
	call 0004dh		;85c8   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;85cb
	ld bc,00004h		;85cc   ; 4 lineas
	ld a,e			;85cf
	call 00056h		;85d0   ; BIOS FILVRM - Fills VRAM with value
	ld l,06ah		;85d3
	ld bc,00002h		;85d5   ; 2 lineas
	ld a,e			;85d8
	call 00056h		;85d9   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02937h		;85dc   ; el color del caracter 294, linea 7
	ld a,d			;85df
	call 0004dh		;85e0   ; BIOS WRTVRM - Writes data in VRAM
	ld l,03dh		;85e3
	ld a,d			;85e5
	call 0004dh		;85e6   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;85e9
	ld bc,00002h		;85ea   ; 2 lineas
	ld a,e			;85ed
	call 00056h		;85ee   ; BIOS FILVRM - Fills VRAM with value
	ld l,043h		;85f1
	ld a,d			;85f3
	call 0004dh		;85f4   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;85f7
	ld bc,00004h		;85f8   ; 4 lineas
	ld a,e			;85fb
	call 00056h		;85fc   ; BIOS FILVRM - Fills VRAM with value
	ld l,049h		;85ff
	ld a,d			;8601
	call 0004dh		;8602   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8605
	ld bc,00012h		;8606   ; 18 lineas
	ld a,e			;8609
	call 00056h		;860a   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02a17h		;860d   ; el color del caracter 322, linea 7
	ld a,d			;8610
	call 0004dh		;8611   ; BIOS WRTVRM - Writes data in VRAM
	ld l,01dh		;8614
	ld a,d			;8616
	call 0004dh		;8617   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;861a
	ld bc,00002h		;861b   ; 2 lineas
	ld a,e			;861e
	call 00056h		;861f   ; BIOS FILVRM - Fills VRAM with value
	ld l,023h		;8622
	ld a,d			;8624
	call 0004dh		;8625   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8628
	ld bc,00004h		;8629   ; 4 lineas
	ld a,e			;862c
	call 00056h		;862d   ; BIOS FILVRM - Fills VRAM with value
	ld l,029h		;8630
	ld a,d			;8632
	call 0004dh		;8633   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8636
	ld bc,00022h		;8637   ; 34 lineas
	ld a,e			;863a
	call 00056h		;863b   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02b03h		;863e   ; el color del caracter 352, linea 3
	ld a,d			;8641
	call 0004dh		;8642   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8645
	ld bc,00004h		;8646   ; 4 lineas
	ld a,e			;8649
	call 00056h		;864a   ; BIOS FILVRM - Fills VRAM with value
	ld l,009h		;864d
	ld a,d			;864f
	call 0004dh		;8650   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8653
	ld bc,00032h		;8654   ; 50 lineas
	ld a,e			;8657
	call 00056h		;8658   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02c00h		;865b   ; el color del caracter 384, linea 0
	ld bc,0002ch		;865e   ; 44 lineas
	ld a,e			;8661
	call 00056h		;8662   ; BIOS FILVRM - Fills VRAM with value
	inc h			;8665
	ld bc,0001ch		;8666   ; 28 lineas
	ld a,e			;8669
	call 00056h		;866a   ; BIOS FILVRM - Fills VRAM with value
	inc h			;866d
	ld bc,0000ch		;866e   ; 12 lineas
	ld a,e			;8671
	jp 00056h		;8672   ; BIOS FILVRM - Fills VRAM with value
cartel_3_derecha:		; como en recto, pero girado
	call distancia_a_la_pantalla		;8675   ; B, el tamano; C, la linea
	ld a,b			;8678
	and a			;8679
	jp m,esconde_el_sprite		;867a
	ld a,c			;867d
	add a,a			;867e   ; por 2
	ex af,af'			;867f   ; lo guarda en los de repuesto
	jp c,cartel_3_derecha_p4		;8680
	ex af,af'			;8683   ; y lo recupera
	add a,000h		;8684
	ld l,a			;8686
	ld h,0c3h		;8687
	ld a,(hl)			;8689
	sub b			;868a
	ld e,a			;868b
	inc l			;868c
	ld a,(hl)			;868d
	adc a,000h		;868e
	ld d,a			;8690
	ld h,a			;8691
	ld l,e			;8692
	ld a,e			;8693
	sra d		;8694   ; entre 2
	rra			;8696   ; entre 2
	add a,040h		;8697
	sub c			;8699
	jp m,esconde_el_sprite		;869a
	jp z,esconde_el_sprite		;869d
	ld d,a			;86a0
	ld a,040h		;86a1   ; en que linea cae
	sub c			;86a3
	srl a		;86a4   ; entre 2
	ld e,a			;86a6
	ld a,080h		;86a7
	sub e			;86a9
	add a,l			;86aa
	ld e,a			;86ab
	ld a,h			;86ac
	adc a,000h		;86ad
	jp nz,esconde_el_sprite		;86af
	ld hl,03820h		;86b2   ; el dibujo del de la derecha
	push hl			;86b5
	ld hl,0a36fh		;86b6   ; un arbusto
	ld a,(0c0f2h)		;86b9   ; el color de los arbustos
	ld (0c0f1h),a		;86bc   ; el color del cartel
	ld a,(0c0f0h)		;86bf   ; a la derecha, una flecha
	and a			;86c2   ; se acerca una curva?
	jp z,cartel_3_derecha_p1		;86c3
	ld hl,0a46fh		;86c6   ; una flecha
	ld a,(0c0f3h)		;86c9   ; el color de las flechas
	ld (0c0f1h),a		;86cc   ; el color del cartel
cartel_3_derecha_p1:
	push hl			;86cf
	ld a,040h		;86d0   ; en que linea cae
	sub d			;86d2
	ld c,a			;86d3
	ld a,b			;86d4
	ld b,e			;86d5
	cp 004h		;86d6
	jp nc,cartel_3_derecha_p2		;86d8
	inc a			;86db
cartel_3_derecha_p2:
	and 0feh		;86dc
	ld d,a			;86de
	ld e,004h		;86df
	jp z,cartel_en_recto_p5		;86e1
cartel_3_derecha_p3:
	sla e		;86e4
	sub 002h		;86e6
	jp nz,cartel_3_derecha_p3		;86e8
	jp cartel_en_recto_p5		;86eb
cartel_3_derecha_p4:
	ex af,af'			;86ee   ; lo guarda en los de repuesto
	add a,080h		;86ef
	ld l,a			;86f1
	ld h,0c3h		;86f2
	ld a,(hl)			;86f4
	add a,b			;86f5
	ld e,a			;86f6
	inc l			;86f7
	ld a,(hl)			;86f8
	adc a,000h		;86f9
	ld d,a			;86fb
	ld h,a			;86fc
	ld l,e			;86fd
	ld a,e			;86fe
	sra d		;86ff   ; entre 2
	rra			;8701   ; entre 2
	add a,040h		;8702
	sub c			;8704
	jp m,esconde_el_sprite		;8705
	jp z,esconde_el_sprite		;8708
	ld d,a			;870b
	ld a,040h		;870c   ; en que linea cae
	sub c			;870e
	srl a		;870f   ; entre 2
	ld e,a			;8711
	ld a,080h		;8712
	sub e			;8714
	add a,l			;8715
	ld e,a			;8716
	ld a,h			;8717
	adc a,000h		;8718
	jp nz,esconde_el_sprite		;871a
	ld hl,03840h		;871d   ; el dibujo del de la izquierda
	push hl			;8720
	ld hl,0a2efh		;8721   ; un arbusto
	ld a,(0c0f2h)		;8724   ; el color de los arbustos
	ld (0c0f1h),a		;8727   ; el color del cartel
	ld a,(0c0efh)		;872a   ; a la izquierda, una flecha
	and a			;872d   ; se acerca una curva?
	jp z,cartel_3_derecha_p1		;872e
	ld hl,0a3efh		;8731   ; una flecha
	ld a,(0c0f3h)		;8734   ; el color de las flechas
	ld (0c0f1h),a		;8737   ; el color del cartel
	jp cartel_3_derecha_p1		;873a
horizonte_3_derecha:		; tambien inclinado
	ld b,a			;873d
	ex af,af'			;873e   ; lo guarda en los de repuesto
	ld l,a			;873f
	ld h,01bh		;8740
	srl b		;8742   ; entre 2
	ld a,05fh		;8744   ; su fila, segun la columna
	sub b			;8746
	ld c,a			;8747
	ld a,(0c117h)		;8748   ; si hay montana, ciudad o nube
	and a			;874b   ; una nube
	ld a,c			;874c
	jp nz,horizonte_3_derecha_p1		;874d
	sub 020h		;8750
horizonte_3_derecha_p1:
	call 0004dh		;8752   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8755
	ex af,af'			;8756   ; y lo recupera
	sub 010h		;8757   ; con el truco de los 32 puntos
	ld d,a			;8759
	rra			;875a   ; entre 2
	and 080h		;875b
	ld e,a			;875d
	ld a,d			;875e
	jp z,horizonte_3_derecha_p2		;875f
	add a,020h		;8762   ; su sitio de verdad
horizonte_3_derecha_p2:
	call 0004dh		;8764   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8767
	inc l			;8768
	ld a,(0c116h)		;8769   ; el color del horizonte
	or e			;876c   ; su color, y el bit
	call 0004dh		;876d   ; BIOS WRTVRM - Writes data in VRAM
	ld de,03860h		;8770
	ld bc,00020h		;8773   ; 32 bytes
	ld a,(0c117h)		;8776   ; si hay montana, ciudad o nube
	cp 001h		;8779   ; una montana?
	jp z,horizonte_3_derecha_p3		;877b
	jp c,horizonte_en_recto_p4		;877e
	ld hl,0a70fh		;8781
	jp 0005ch		;8784   ; BIOS LDIRVM - Block transfers to VRAM from memory
horizonte_3_derecha_p3:
	ld hl,0a62fh		;8787   ; la montana, inclinada
	jp 0005ch		;878a   ; BIOS LDIRVM - Block transfers to VRAM from memory
aceite_3_derecha:		; girado
	call distancia_a_la_pantalla		;878d   ; a que distancia esta en la pantalla
	ld a,b			;8790
	and a			;8791
	jp m,esconde_el_sprite		;8792
	ld a,c			;8795
	add a,a			;8796   ; por 2
	add a,000h		;8797
	ld l,a			;8799
	ld h,0c3h		;879a   ; el borde de la pista
	ld a,c			;879c
	add a,080h		;879d
	ld e,a			;879f
	ld d,0c0h		;87a0
	ld a,(de)			;87a2
	add a,(hl)			;87a3
	ld e,a			;87a4
	inc l			;87a5
	ld a,(hl)			;87a6
	adc a,000h		;87a7
	ld d,a			;87a9
	ld h,d			;87aa
	ld l,e			;87ab
	ld a,e			;87ac
	sra d		;87ad   ; entre 2
	rra			;87af   ; entre 2
	add a,040h		;87b0
	sub c			;87b2
	jp m,esconde_el_sprite		;87b3
	jp z,esconde_el_sprite		;87b6
	ld e,a			;87b9
	ld a,040h		;87ba
	sub c			;87bc
	srl a		;87bd   ; entre 2
	ld d,a			;87bf
	ld a,080h		;87c0
	sub d			;87c2
	add a,l			;87c3
	ld d,a			;87c4
	ld a,h			;87c5
	adc a,000h		;87c6
	jp nz,esconde_el_sprite		;87c8
	ld a,040h		;87cb
	sub e			;87cd
	ld c,a			;87ce
	jp aceite_en_recto_p1		;87cf
rival_3_derecha:		; girado
	call distancia_a_la_pantalla		;87d2   ; B, el tamano; C, la linea
	ld a,b			;87d5
	and a			;87d6
	jp m,esconde_al_rival		;87d7   ; sus cuatro sprites
	ld a,c			;87da
	add a,a			;87db   ; por 2
	add a,000h		;87dc
	ld l,a			;87de
	ld h,0c3h		;87df   ; el borde de la pista
	ld a,c			;87e1
	add a,080h		;87e2
	ld e,a			;87e4
	ld d,0c0h		;87e5
	ld a,(de)			;87e7
	add a,(hl)			;87e8
	ld e,a			;87e9
	inc l			;87ea
	ld a,(hl)			;87eb
	adc a,000h		;87ec
	ld d,a			;87ee
	ld h,d			;87ef
	ld l,e			;87f0
	ld a,e			;87f1
	sra d		;87f2   ; entre 2
	rra			;87f4   ; entre 2
	add a,040h		;87f5
	sub c			;87f7
	jp m,esconde_al_rival		;87f8   ; sus cuatro sprites
	jp z,esconde_al_rival		;87fb   ; sus cuatro sprites
	ld e,a			;87fe
	ld a,040h		;87ff
	sub c			;8801
	srl a		;8802   ; entre 2
	ld d,a			;8804
	ld a,080h		;8805
	sub d			;8807
	add a,l			;8808
	ld d,a			;8809
	ld a,h			;880a
	adc a,000h		;880b
	jp nz,esconde_al_rival		;880d   ; sus cuatro sprites
	ld a,040h		;8810
	sub e			;8812
	ld c,a			;8813
	ld e,0feh		;8814
	jp pinta_al_rival		;8816   ; de hasta ocho sprites, segun lo cerca
gira_2_derecha:		; los dos bordes, un cuarto
	ld e,000h		;8819
	ld h,0c4h		;881b   ; donde queda girado
	exx			;881d
	ld bc,00000h		;881e   ; desde la linea de mas cerca
	ld hl,0c37fh		;8821   ; el borde izquierdo
	call gira_un_borde_2_derecha		;8824   ; linea a linea
	ld e,000h		;8827
	ld h,0c5h		;8829   ; donde queda girado
	exx			;882b
	ld bc,00000h		;882c
	ld hl,0c3ffh		;882f   ; y el derecho
gira_un_borde_2_derecha:		; linea a linea
	ld d,(hl)			;8832   ; el borde derecho de la pista en cada linea
	dec l			;8833
	ld e,(hl)			;8834   ; el borde derecho de la pista en cada linea
	dec l			;8835
	ex de,hl			;8836
	push hl			;8837
	ld a,l			;8838
	sra h		;8839   ; un cuarto del desvio
	rra			;883b   ; entre 2
	sra h		;883c   ; entre 2
	rra			;883e   ; entre 2
	add a,b			;883f
	jr z,gira_un_borde_2_derecha_p1		;8840
	ld l,a			;8842
	ld a,h			;8843
	adc a,c			;8844
	jr nz,gira_un_borde_2_derecha_p1		;8845
	ld a,l			;8847
	add a,a			;8848   ; por 2
	jr c,gira_un_borde_2_derecha_p1		;8849
	exx			;884b
	add a,e			;884c
	ld l,a			;884d
	exx			;884e
	pop hl			;884f
	ld a,l			;8850
	ld l,b			;8851
	srl l		;8852   ; entre 4
	srl l		;8854
	sub l			;8856
	exx			;8857
	ld (hl),a			;8858
	inc l			;8859
	exx			;885a
	ld a,h			;885b
	sbc a,c			;885c
	exx			;885d
	ld (hl),a			;885e
	exx			;885f
	ex de,hl			;8860
	inc b			;8861
	bit 6,b		;8862   ; 64 lineas
	jp z,gira_un_borde_2_derecha		;8864   ; linea a linea
	ret			;8867
gira_un_borde_2_derecha_p1:
	pop hl			;8868
	ex de,hl			;8869
	inc b			;886a
	bit 6,b		;886b   ; fuera: 64 lineas
	jp z,gira_un_borde_2_derecha		;886d   ; linea a linea
	ret			;8870
dibuja_2_derecha:		; la carretera, inclinada
	ld bc,00900h		;8871
	ld de,0d800h		;8874   ; donde se monta la carretera
	ld hl,0c600h		;8877   ; el cielo, en diagonal, ya hecho
	ldir		;887a   ; 2304 bytes
	ld hl,0e0ffh		;887c   ; donde se monta la carretera
	ld bc,00400h		;887f
	ldir		;8882   ; 1024 bytes
	ld hl,dibuja_2_derecha_el_otro_borde		;8884   ; al acabar, el otro borde
	push hl			;8887
	ld de,0d806h		;8888   ; donde se monta la carretera
	exx			;888b
	ld hl,0c4c3h		;888c   ; un borde, ya girado
	ld bc,0f81eh		;888f
dibuja_2_derecha_p1:
	ld e,(hl)			;8892   ; un borde, ya girado
	dec l			;8893
	ld a,(hl)			;8894   ; un borde, ya girado
	dec l			;8895
	add a,080h		;8896   ; desde el centro
	ld d,a			;8898
	ld a,e			;8899
	adc a,000h		;889a   ; fuera?
	jp m,dibuja_2_derecha_p4		;889c
	jp nz,dibuja_2_derecha_p6		;889f
	ld a,d			;88a2
	cp b			;88a3
	jr c,dibuja_2_derecha_p4		;88a4
	exx			;88a6
	ld c,a			;88a7
	and 007h		;88a8   ; en que punto del caracter
	add a,075h		;88aa   ; media linea de ese
	ld l,a			;88ac
	ld h,091h		;88ad
	ld b,(hl)			;88af
dibuja_2_derecha_p2:
	ld a,c			;88b0
	and 0f8h		;88b1   ; que caracter
	ld c,a			;88b3
	add a,e			;88b4   ; la columna
	ld l,a			;88b5
	ld h,d			;88b6
	ld (hl),b			;88b7   ; el trozo del borde
	ld a,c			;88b8
	exx			;88b9
	sub b			;88ba
	jr z,dibuja_2_derecha_p4		;88bb
	exx			;88bd
	rrca			;88be
	rrca			;88bf
	rrca			;88c0
	ld b,a			;88c1
	ld c,008h		;88c2
dibuja_2_derecha_p3:
	ld a,l			;88c4
	sub c			;88c5
	ld l,a			;88c6
	ld (hl),000h		;88c7   ; los de al lado, vacios
	djnz dibuja_2_derecha_p3		;88c9
	exx			;88cb
dibuja_2_derecha_p4:
	inc c			;88cc
	ret m			;88cd
	ld a,c			;88ce
	rrca			;88cf
	jr c,dibuja_2_derecha_p5		;88d0
	ld a,b			;88d2
	sub 008h		;88d3   ; un caracter mas a la izquierda
	jp c,dibuja_2_derecha_p5		;88d5
	ld b,a			;88d8
dibuja_2_derecha_p5:
	exx			;88d9
	inc e			;88da
	bit 3,e		;88db   ; cada ocho, una fila mas
	exx			;88dd
	jp z,dibuja_2_derecha_p1		;88de
	exx			;88e1
	ld e,000h		;88e2
	inc d			;88e4
	exx			;88e5
	jp dibuja_2_derecha_p1		;88e6
dibuja_2_derecha_p6:
	exx			;88e9
	ld bc,000f8h		;88ea   ; fuera de la pantalla
	jp dibuja_2_derecha_p2		;88ed
dibuja_2_derecha_el_otro_borde:		; lo mismo
	ld de,0d806h		;88f0   ; donde se monta la carretera
	exx			;88f3
	ld hl,0c5c3h		;88f4   ; el otro borde, ya girado
	ld bc,0f81eh		;88f7
dibuja_2_derecha_el_otro_borde_p1:
	ld e,(hl)			;88fa   ; el otro borde, ya girado
	dec l			;88fb
	ld a,(hl)			;88fc   ; el otro borde, ya girado
	dec l			;88fd
	add a,080h		;88fe   ; desde el centro
	ld d,a			;8900
	ld a,e			;8901
	adc a,000h		;8902   ; fuera?
	jp m,dibuja_2_derecha_el_otro_borde_p7		;8904
	jp nz,dibuja_2_derecha_el_otro_borde_p5		;8907
	ld a,d			;890a
	cp b			;890b
	jp c,dibuja_2_derecha_el_otro_borde_p7		;890c
	exx			;890f
	ld c,a			;8910
	and 007h		;8911   ; en que punto del caracter
	add a,07dh		;8913   ; media linea de ese
	ld l,a			;8915
	ld h,091h		;8916
	ld b,(hl)			;8918   ; la vecina de arriba
	ld a,c			;8919
	and 0f8h		;891a   ; que caracter
dibuja_2_derecha_el_otro_borde_p2:
	add a,e			;891c
	ld l,a			;891d
	ld h,d			;891e
	ld a,(hl)			;891f
	and b			;8920   ; lo que queda fuera del camino, borrado
	ld (hl),a			;8921
	ld bc,00008h		;8922
	ld a,l			;8925
	add a,c			;8926
	jr c,dibuja_2_derecha_el_otro_borde_p4		;8927
dibuja_2_derecha_el_otro_borde_p3:
	ld l,a			;8929
	ld (hl),b			;892a   ; y los caracteres hasta el final, vacios
	ld a,l			;892b
	add a,c			;892c
	jp nc,dibuja_2_derecha_el_otro_borde_p3		;892d
dibuja_2_derecha_el_otro_borde_p4:
	exx			;8930
dibuja_2_derecha_el_otro_borde_p5:
	inc c			;8931
	ret m			;8932
	ld a,c			;8933
	rrca			;8934
	jr c,dibuja_2_derecha_el_otro_borde_p6		;8935
	ld a,b			;8937
	sub 008h		;8938   ; un caracter mas a la izquierda
	jp c,dibuja_2_derecha_el_otro_borde_p6		;893a
	ld b,a			;893d
dibuja_2_derecha_el_otro_borde_p6:
	exx			;893e
	inc e			;893f
	bit 3,e		;8940   ; cada ocho, una fila mas
	exx			;8942
	jp z,dibuja_2_derecha_el_otro_borde_p1		;8943
	exx			;8946
	ld e,000h		;8947
	inc d			;8949
	exx			;894a
	jp dibuja_2_derecha_el_otro_borde_p1		;894b
dibuja_2_derecha_el_otro_borde_p7:
	ld a,b			;894e
	exx			;894f
	ld b,000h		;8950
	jp dibuja_2_derecha_el_otro_borde_p2		;8952
prepara_el_cielo_2_derecha:		; su diagonal, una sola vez
	ld c,000h		;8955   ; la primera fila, vacia
	ld hl,0c6fch		;8957   ; el cielo inclinado a la derecha, o colores
prepara_el_cielo_2_derecha_p1:
	ld (hl),c			;895a   ; el cielo inclinado a la derecha, o colores
	dec l			;895b
	jp nz,prepara_el_cielo_2_derecha_p1		;895c
	ld (hl),c			;895f
	dec l			;8960
	dec c			;8961
	ld (hl),c			;8962
	dec l			;8963
	ld (hl),c			;8964
	dec l			;8965
	ld a,00fh		;8966
	ld (hl),a			;8968
	ld (0c6f7h),a		;8969   ; el cielo inclinado a la derecha, o colores
	ld c,01eh		;896c
	ld hl,0c700h		;896e
	ld de,00008h		;8971
prepara_el_cielo_2_derecha_p2:
	ld b,c			;8974
prepara_el_cielo_2_derecha_p3:
	ld (hl),d			;8975   ; los enteros
	ld a,l			;8976
	add a,e			;8977
	ld l,a			;8978
	djnz prepara_el_cielo_2_derecha_p3		;8979
	dec d			;897b
prepara_el_cielo_2_derecha_p4:
	ld (hl),d			;897c   ; y los vacios
	ld a,l			;897d
	add a,e			;897e
	ld l,a			;897f
	jp nc,prepara_el_cielo_2_derecha_p4		;8980
	inc d			;8983
	inc l			;8984
	dec c			;8985
	jr z,prepara_el_cielo_2_derecha_p7		;8986
	ld b,c			;8988
prepara_el_cielo_2_derecha_p5:
	ld (hl),d			;8989
	ld a,l			;898a
	add a,e			;898b
	ld l,a			;898c
	djnz prepara_el_cielo_2_derecha_p5		;898d
	ld (hl),00fh		;898f   ; medio caracter
	add a,e			;8991
	ld l,a			;8992
	dec d			;8993
prepara_el_cielo_2_derecha_p6:
	ld (hl),d			;8994   ; los vacios
	ld a,l			;8995
	add a,e			;8996
	ld l,a			;8997
	jp nc,prepara_el_cielo_2_derecha_p6		;8998
	inc d			;899b   ; otra vez los enteros
	inc l			;899c
	bit 3,l		;899d   ; ocho lineas
	jp z,prepara_el_cielo_2_derecha_p2		;899f
	ld l,d			;89a2
	inc h			;89a3
	jp prepara_el_cielo_2_derecha_p2		;89a4
prepara_el_cielo_2_derecha_p7:
	ld (hl),00fh		;89a7   ; medio caracter
	inc l			;89a9
	dec d			;89aa
	ld (hl),d			;89ab   ; los demas
	inc l			;89ac
	ld (hl),d			;89ad
	inc l			;89ae
	ld (hl),d			;89af
	inc l			;89b0
	ld (hl),d			;89b1
	inc l			;89b2
	inc l			;89b3
	inc l			;89b4
prepara_el_cielo_2_derecha_p8:
	ld (hl),d			;89b5
	inc l			;89b6
	jp nz,prepara_el_cielo_2_derecha_p8		;89b7
	ret			;89ba
manda_2_derecha:		; solo lo que se ve
	ld hl,0d8f0h		;89bb   ; donde se monta la carretera
	ld bc,00010h		;89be   ; dos caracteres, y mas por fila
manda_2_derecha_p1:
	ld a,02bh		;89c1
	add a,h			;89c3
	ld d,a			;89c4
	ld e,l			;89c5
	push hl			;89c6
	push bc			;89c7
	call 0005ch		;89c8   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop bc			;89cb
	pop hl			;89cc
	ld a,c			;89cd
	add a,020h		;89ce   ; cuatro caracteres mas que en la anterior
	ld c,a			;89d0
	ld a,l			;89d1
	sub 020h		;89d2
	ld l,a			;89d4
	inc h			;89d5
	jp nc,manda_2_derecha_p1		;89d6
	ld bc,00500h		;89d9   ; las demas, enteras
	ld de,00b00h		;89dc
	ld l,c			;89df
	jp 0005ch		;89e0   ; BIOS LDIRVM - Block transfers to VRAM from memory
colores_2_derecha:		; el horizonte y la pista, en diagonal
	ld hl,023f7h		;89e3
	ld a,(0c12dh)		;89e6   ; la hierba contra el cielo
	ld d,a			;89e9
	ld a,(0c12eh)		;89ea   ; la pista contra la hierba
	ld e,a			;89ed
	ld a,d			;89ee
	call 0004dh		;89ef   ; BIOS WRTVRM - Writes data in VRAM
	ld l,0fdh		;89f2
	ld a,d			;89f4
	call 0004dh		;89f5   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;89f8
	ld bc,00002h		;89f9   ; 2 lineas
	ld a,e			;89fc
	call 00056h		;89fd   ; BIOS FILVRM - Fills VRAM with value
	ld hl,024d7h		;8a00
	call cuatro_escalones_derecha		;8a03   ; del horizonte inclinado
	ld l,0f0h		;8a06
	ld bc,00010h		;8a08   ; 16 lineas
	ld a,e			;8a0b
	call 00056h		;8a0c   ; BIOS FILVRM - Fills VRAM with value
	ld hl,025b7h		;8a0f
	call cuatro_escalones_derecha		;8a12   ; del horizonte inclinado
	ld l,0d0h		;8a15
	ld bc,00030h		;8a17   ; 48 lineas
	ld a,e			;8a1a
	call 00056h		;8a1b   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02697h		;8a1e
	call cuatro_escalones_derecha		;8a21   ; del horizonte inclinado
	ld l,0b0h		;8a24
	ld bc,00041h		;8a26   ; 65 lineas
	ld a,e			;8a29
	call 00056h		;8a2a   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02777h		;8a2d
	call cuatro_escalones_derecha		;8a30   ; del horizonte inclinado
	ld l,090h		;8a33
	ld bc,00021h		;8a35   ; 33 lineas
	ld a,e			;8a38
	call 00056h		;8a39   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02870h		;8a3c   ; el color del caracter 270, linea 0
	ld a,e			;8a3f
	call 0004dh		;8a40   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0c12fh)		;8a43   ; el color del cielo
	ld e,a			;8a46
	ld l,047h		;8a47
	ld a,e			;8a49
	call 0004dh		;8a4a   ; BIOS WRTVRM - Writes data in VRAM
	ld l,04eh		;8a4d
	ld bc,00002h		;8a4f   ; 2 lineas
	ld a,e			;8a52
	call 00056h		;8a53   ; BIOS FILVRM - Fills VRAM with value
	ld l,050h		;8a56
	call cuatro_escalones_derecha_al_reves		;8a58   ; del horizonte inclinado
	ld hl,02907h		;8a5b   ; el color del caracter 288, linea 7
	ld bc,00029h		;8a5e   ; 41 lineas
	ld a,e			;8a61
	call 00056h		;8a62   ; BIOS FILVRM - Fills VRAM with value
	ld l,030h		;8a65
	call cuatro_escalones_derecha_al_reves		;8a67   ; del horizonte inclinado
	ld hl,02a00h		;8a6a   ; el color del caracter 320, linea 0
	ld bc,00010h		;8a6d   ; 16 lineas
	ld a,e			;8a70
	call 00056h		;8a71   ; BIOS FILVRM - Fills VRAM with value
	ld l,010h		;8a74
	call cuatro_escalones_derecha_al_reves		;8a76   ; del horizonte inclinado
	ld hl,02b00h		;8a79   ; el color del caracter 352, linea 0
	ld bc,00003h		;8a7c   ; 3 lineas
	ld a,e			;8a7f
	call 00056h		;8a80   ; BIOS FILVRM - Fills VRAM with value
	ld l,003h		;8a83
	ld a,d			;8a85
	call 0004dh		;8a86   ; BIOS WRTVRM - Writes data in VRAM
	ld l,008h		;8a89
	ld a,e			;8a8b
	call 0004dh		;8a8c   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8a8f
	ld a,d			;8a90
	jp 0004dh		;8a91   ; BIOS WRTVRM - Writes data in VRAM
cuatro_escalones_derecha:		; del horizonte inclinado
	ld a,d			;8a94
	call 0004dh		;8a95   ; BIOS WRTVRM - Writes data in VRAM
	ld a,l			;8a98
	add a,006h		;8a99
	ld l,a			;8a9b
	ld a,d			;8a9c
	call 0004dh		;8a9d   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8aa0
	ld bc,00002h		;8aa1   ; 2 lineas
	ld a,e			;8aa4
	call 00056h		;8aa5   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;8aa8
	add a,005h		;8aa9
	ld l,a			;8aab
	ld a,d			;8aac
	call 0004dh		;8aad   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8ab0
	ld bc,00004h		;8ab1   ; 4 lineas
	ld a,e			;8ab4
	call 00056h		;8ab5   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;8ab8
	add a,005h		;8ab9
	ld l,a			;8abb
	ld a,d			;8abc
	call 0004dh		;8abd   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8ac0
	ld bc,00006h		;8ac1   ; 6 lineas
	ld a,e			;8ac4
	jp 00056h		;8ac5   ; BIOS FILVRM - Fills VRAM with value
cuatro_escalones_derecha_al_reves:		; del horizonte inclinado
	ld bc,00007h		;8ac8   ; 7 lineas
	ld a,e			;8acb
	call 00056h		;8acc   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;8acf
	add a,007h		;8ad0
	ld l,a			;8ad2
	ld a,d			;8ad3
	call 0004dh		;8ad4   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8ad7
	ld bc,00005h		;8ad8   ; 5 lineas
	ld a,e			;8adb
	call 00056h		;8adc   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;8adf
	add a,005h		;8ae0
	ld l,a			;8ae2
	ld a,d			;8ae3
	call 0004dh		;8ae4   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8ae7
	inc l			;8ae8
	inc l			;8ae9
	ld bc,00003h		;8aea   ; 3 lineas
	ld a,e			;8aed
	call 00056h		;8aee   ; BIOS FILVRM - Fills VRAM with value
	inc l			;8af1
	inc l			;8af2
	inc l			;8af3
	ld a,d			;8af4
	call 0004dh		;8af5   ; BIOS WRTVRM - Writes data in VRAM
	ld a,l			;8af8
	add a,005h		;8af9
	ld l,a			;8afb
	ld a,e			;8afc
	call 0004dh		;8afd   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8b00
	ld a,d			;8b01
	jp 0004dh		;8b02   ; BIOS WRTVRM - Writes data in VRAM
endereza_2_derecha:		; los colores, a los de la primera
	ld hl,023f7h		;8b05
	ld a,(0c12fh)		;8b08   ; el cielo
	ld e,a			;8b0b
	ld bc,00009h		;8b0c   ; 9 lineas
	ld a,e			;8b0f
	call 00056h		;8b10   ; BIOS FILVRM - Fills VRAM with value
	ld hl,024d7h		;8b13   ; el color del caracter 154, linea 7
	ld bc,00029h		;8b16   ; 41 lineas
	ld a,e			;8b19
	call 00056h		;8b1a   ; BIOS FILVRM - Fills VRAM with value
	ld hl,025b7h		;8b1d   ; el color del caracter 182, linea 7
	ld bc,00049h		;8b20   ; 73 lineas
	ld a,e			;8b23
	call 00056h		;8b24   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02697h		;8b27   ; el color del caracter 210, linea 7
	ld bc,00030h		;8b2a   ; 48 lineas
	ld a,e			;8b2d
	call 00056h		;8b2e   ; BIOS FILVRM - Fills VRAM with value
	ld l,0c8h		;8b31
	ld d,006h		;8b33
endereza_2_derecha_p1:
	ld c,d			;8b35
	ld b,000h		;8b36
	ld a,e			;8b38
	call 00056h		;8b39   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;8b3c
	add a,008h		;8b3d
	ld l,a			;8b3f
	dec d			;8b40
	jp nz,endereza_2_derecha_p1		;8b41
	ld hl,02777h		;8b44   ; el color del caracter 238, linea 7
	ld bc,00010h		;8b47   ; 16 lineas
	ld a,e			;8b4a
	call 00056h		;8b4b   ; BIOS FILVRM - Fills VRAM with value
	ld l,088h		;8b4e
	ld d,006h		;8b50
endereza_2_derecha_p2:
	ld c,d			;8b52
	ld b,000h		;8b53
	ld a,e			;8b55
	call 00056h		;8b56   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;8b59
	add a,008h		;8b5a
	ld l,a			;8b5c
	dec d			;8b5d
	jp nz,endereza_2_derecha_p2		;8b5e
	ld hl,00863h		;8b61
endereza_2_derecha_p3:
	xor a			;8b64
	call 0004dh		;8b65   ; BIOS WRTVRM - Writes data in VRAM
	ld a,l			;8b68
	sub 006h		;8b69   ; seis atras
	jr c,endereza_2_derecha_p4		;8b6b
	ld l,a			;8b6d
	and 00fh		;8b6e   ; una de cada dos filas
	cp 001h		;8b70
	jp nz,endereza_2_derecha_p3		;8b72
	ld a,l			;8b75
	sub 008h		;8b76
	ld l,a			;8b78
	inc h			;8b79
	jp endereza_2_derecha_p3		;8b7a
endereza_2_derecha_p4:
	ld hl,02869h		;8b7d   ; el color del caracter 269, linea 1
	ld a,e			;8b80
	call 0004dh		;8b81   ; BIOS WRTVRM - Writes data in VRAM
	ld l,070h		;8b84
	ld a,e			;8b86
	call 0004dh		;8b87   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0c12eh)		;8b8a   ; el color de la pista contra la hierba
	ld e,a			;8b8d
	ld l,047h		;8b8e
	ld a,e			;8b90
	call 0004dh		;8b91   ; BIOS WRTVRM - Writes data in VRAM
	ld l,04eh		;8b94
	ld bc,00002h		;8b96   ; 2 lineas
	ld a,e			;8b99
	call 00056h		;8b9a   ; BIOS FILVRM - Fills VRAM with value
	ld l,055h		;8b9d
	ld bc,00003h		;8b9f   ; 3 lineas
	ld a,e			;8ba2
	call 00056h		;8ba3   ; BIOS FILVRM - Fills VRAM with value
	ld l,05ch		;8ba6
	ld bc,00002h		;8ba8   ; 2 lineas
	ld a,e			;8bab
	call 00056h		;8bac   ; BIOS FILVRM - Fills VRAM with value
	ld l,063h		;8baf
	ld a,e			;8bb1
	call 0004dh		;8bb2   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,02907h		;8bb5
	ld d,001h		;8bb8
endereza_2_derecha_p5:
	ld c,d			;8bba
	ld b,000h		;8bbb
	ld a,e			;8bbd
	call 00056h		;8bbe   ; BIOS FILVRM - Fills VRAM with value
	ld a,l			;8bc1
	add a,007h		;8bc2
	ld l,a			;8bc4
	inc d			;8bc5
	bit 3,d		;8bc6
	jp z,endereza_2_derecha_p5		;8bc8
	ld bc,00012h		;8bcb   ; 18 lineas
	ld a,e			;8bce
	call 00056h		;8bcf   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02a00h		;8bd2   ; el color del caracter 320, linea 0
	ld bc,0002ah		;8bd5   ; 42 lineas
	ld a,e			;8bd8
	call 00056h		;8bd9   ; BIOS FILVRM - Fills VRAM with value
	inc h			;8bdc
	ld bc,0000ah		;8bdd   ; 10 lineas
	ld a,e			;8be0
	jp 00056h		;8be1   ; BIOS FILVRM - Fills VRAM with value
cartel_2_derecha:		; como en recto, pero girado
	call distancia_a_la_pantalla		;8be4   ; B, el tamano; C, la linea
	ld a,b			;8be7
	and a			;8be8
	jp m,esconde_el_sprite		;8be9
	ld a,c			;8bec
	add a,a			;8bed   ; por 2
	ex af,af'			;8bee   ; lo guarda en los de repuesto
	jp c,cartel_2_derecha_p4		;8bef
	ex af,af'			;8bf2   ; y lo recupera
	add a,000h		;8bf3
	ld l,a			;8bf5
	ld h,0c3h		;8bf6
	ld a,(hl)			;8bf8
	sub b			;8bf9
	ld e,a			;8bfa
	inc l			;8bfb
	ld a,(hl)			;8bfc
	adc a,000h		;8bfd
	ld d,a			;8bff
	ld h,a			;8c00
	ld l,e			;8c01
	ld a,e			;8c02
	sra d		;8c03   ; entre 2
	rra			;8c05   ; entre 2
	sra d		;8c06   ; entre 2
	rra			;8c08   ; entre 2
	add a,040h		;8c09
	sub c			;8c0b
	jp m,esconde_el_sprite		;8c0c
	jp z,esconde_el_sprite		;8c0f
	ld d,a			;8c12
	ld a,040h		;8c13   ; en que linea cae
	sub c			;8c15
	srl a		;8c16   ; entre 4
	srl a		;8c18
	ld e,a			;8c1a
	ld a,080h		;8c1b
	sub e			;8c1d
	add a,l			;8c1e
	ld e,a			;8c1f
	ld a,h			;8c20
	adc a,000h		;8c21
	jp nz,esconde_el_sprite		;8c23
	ld hl,03820h		;8c26   ; el dibujo del de la derecha
	push hl			;8c29
	ld hl,0a36fh		;8c2a   ; un arbusto
	ld a,(0c0f2h)		;8c2d   ; el color de los arbustos
	ld (0c0f1h),a		;8c30   ; el color del cartel
	ld a,(0c0f0h)		;8c33   ; a la derecha, una flecha
	and a			;8c36   ; se acerca una curva?
	jp z,cartel_2_derecha_p1		;8c37
	ld hl,0a46fh		;8c3a   ; una flecha
	ld a,(0c0f3h)		;8c3d   ; el color de las flechas
	ld (0c0f1h),a		;8c40   ; el color del cartel
cartel_2_derecha_p1:
	push hl			;8c43
	ld a,040h		;8c44   ; en que linea cae
	sub d			;8c46
	ld c,a			;8c47
	ld a,b			;8c48
	ld b,e			;8c49
	cp 004h		;8c4a
	jp nc,cartel_2_derecha_p2		;8c4c
	inc a			;8c4f
cartel_2_derecha_p2:
	and 0feh		;8c50
	ld d,a			;8c52
	ld e,004h		;8c53
	jp z,cartel_en_recto_p5		;8c55
cartel_2_derecha_p3:
	sla e		;8c58
	sub 002h		;8c5a
	jp nz,cartel_2_derecha_p3		;8c5c
	jp cartel_en_recto_p5		;8c5f
cartel_2_derecha_p4:
	ex af,af'			;8c62   ; lo guarda en los de repuesto
	add a,080h		;8c63
	ld l,a			;8c65
	ld h,0c3h		;8c66
	ld a,(hl)			;8c68
	add a,b			;8c69
	ld e,a			;8c6a
	inc l			;8c6b
	ld a,(hl)			;8c6c
	adc a,000h		;8c6d
	ld d,a			;8c6f
	ld h,a			;8c70
	ld l,e			;8c71
	ld a,e			;8c72
	sra d		;8c73   ; entre 2
	rra			;8c75   ; entre 2
	sra d		;8c76   ; entre 2
	rra			;8c78   ; entre 2
	add a,040h		;8c79
	sub c			;8c7b
	jp m,esconde_el_sprite		;8c7c
	jp z,esconde_el_sprite		;8c7f
	ld d,a			;8c82
	ld a,040h		;8c83   ; en que linea cae
	sub c			;8c85
	srl a		;8c86   ; entre 4
	srl a		;8c88
	ld e,a			;8c8a
	ld a,080h		;8c8b
	sub e			;8c8d
	add a,l			;8c8e
	ld e,a			;8c8f
	ld a,h			;8c90
	adc a,000h		;8c91
	jp nz,esconde_el_sprite		;8c93
	ld hl,03840h		;8c96   ; el dibujo del de la izquierda
	push hl			;8c99
	ld hl,0a2efh		;8c9a   ; un arbusto
	ld a,(0c0f2h)		;8c9d   ; el color de los arbustos
	ld (0c0f1h),a		;8ca0   ; el color del cartel
	ld a,(0c0efh)		;8ca3   ; a la izquierda, una flecha
	and a			;8ca6   ; se acerca una curva?
	jp z,cartel_2_derecha_p1		;8ca7
	ld hl,0a3efh		;8caa   ; una flecha
	ld a,(0c0f3h)		;8cad   ; el color de las flechas
	ld (0c0f1h),a		;8cb0   ; el color del cartel
	jp cartel_2_derecha_p1		;8cb3
horizonte_2_derecha:		; tambien inclinado
	ld b,a			;8cb6
	ex af,af'			;8cb7   ; lo guarda en los de repuesto
	ld l,a			;8cb8
	ld h,01bh		;8cb9
	srl b		;8cbb   ; entre 4
	srl b		;8cbd
	ld a,03fh		;8cbf   ; su fila, segun la columna
	sub b			;8cc1
	ld c,a			;8cc2
	ld a,(0c117h)		;8cc3   ; si hay montana, ciudad o nube
	and a			;8cc6   ; una nube
	ld a,c			;8cc7
	jp nz,horizonte_2_derecha_p1		;8cc8
	sub 020h		;8ccb
horizonte_2_derecha_p1:
	call 0004dh		;8ccd   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8cd0
	ex af,af'			;8cd1   ; y lo recupera
	sub 010h		;8cd2   ; con el truco de los 32 puntos
	ld d,a			;8cd4
	rra			;8cd5   ; entre 2
	and 080h		;8cd6
	ld e,a			;8cd8
	ld a,d			;8cd9
	jp z,horizonte_2_derecha_p2		;8cda
	add a,020h		;8cdd   ; su sitio de verdad
horizonte_2_derecha_p2:
	call 0004dh		;8cdf   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;8ce2
	inc l			;8ce3
	ld a,(0c116h)		;8ce4   ; el color del horizonte
	or e			;8ce7   ; su color, y el bit
	call 0004dh		;8ce8   ; BIOS WRTVRM - Writes data in VRAM
	ld de,03860h		;8ceb
	ld bc,00020h		;8cee   ; 32 bytes
	ld a,(0c117h)		;8cf1   ; si hay montana, ciudad o nube
	cp 001h		;8cf4   ; una montana?
	jp z,horizonte_2_derecha_p3		;8cf6
	jp c,horizonte_en_recto_p4		;8cf9
	ld hl,0a6efh		;8cfc
	jp 0005ch		;8cff   ; BIOS LDIRVM - Block transfers to VRAM from memory
horizonte_2_derecha_p3:
	ld hl,0a60fh		;8d02   ; la montana, inclinada
	jp 0005ch		;8d05   ; BIOS LDIRVM - Block transfers to VRAM from memory
aceite_2_derecha:		; girado
	call distancia_a_la_pantalla		;8d08   ; a que distancia esta en la pantalla
	ld a,b			;8d0b
	and a			;8d0c
	jp m,esconde_el_sprite		;8d0d
	ld a,c			;8d10
	add a,a			;8d11   ; por 2
	add a,000h		;8d12
	ld l,a			;8d14
	ld h,0c3h		;8d15   ; el borde de la pista
	ld a,c			;8d17
	add a,080h		;8d18
	ld e,a			;8d1a
	ld d,0c0h		;8d1b
	ld a,(de)			;8d1d
	add a,(hl)			;8d1e
	ld e,a			;8d1f
	inc l			;8d20
	ld a,(hl)			;8d21
	adc a,000h		;8d22
	ld d,a			;8d24
	ld h,d			;8d25
	ld l,e			;8d26
	ld a,e			;8d27
	sra d		;8d28   ; entre 2
	rra			;8d2a   ; entre 2
	sra d		;8d2b   ; entre 2
	rra			;8d2d   ; entre 2
	add a,040h		;8d2e
	sub c			;8d30
	jp m,esconde_el_sprite		;8d31
	jp z,esconde_el_sprite		;8d34
	ld e,a			;8d37
	ld a,040h		;8d38
	sub c			;8d3a
	srl a		;8d3b   ; entre 4
	srl a		;8d3d
	ld d,a			;8d3f
	ld a,080h		;8d40
	sub d			;8d42
	add a,l			;8d43
	ld d,a			;8d44
	ld a,h			;8d45
	adc a,000h		;8d46
	jp nz,esconde_el_sprite		;8d48
	ld a,040h		;8d4b
	sub e			;8d4d
	ld c,a			;8d4e
	jp aceite_en_recto_p1		;8d4f
rival_2_derecha:		; girado
	call distancia_a_la_pantalla		;8d52   ; B, el tamano; C, la linea
	ld a,b			;8d55
	and a			;8d56
	jp m,esconde_al_rival		;8d57   ; sus cuatro sprites
	ld a,c			;8d5a
	add a,a			;8d5b   ; por 2
	add a,000h		;8d5c
	ld l,a			;8d5e
	ld h,0c3h		;8d5f   ; el borde de la pista
	ld a,c			;8d61
	add a,080h		;8d62
	ld e,a			;8d64
	ld d,0c0h		;8d65
	ld a,(de)			;8d67
	add a,(hl)			;8d68
	ld e,a			;8d69
	inc l			;8d6a
	ld a,(hl)			;8d6b
	adc a,000h		;8d6c
	ld d,a			;8d6e
	ld h,d			;8d6f
	ld l,e			;8d70
	ld a,e			;8d71
	sra d		;8d72   ; entre 2
	rra			;8d74   ; entre 2
	sra d		;8d75   ; entre 2
	rra			;8d77   ; entre 2
	add a,040h		;8d78
	sub c			;8d7a
	jp m,esconde_al_rival		;8d7b   ; sus cuatro sprites
	jp z,esconde_al_rival		;8d7e   ; sus cuatro sprites
	ld e,a			;8d81
	ld a,040h		;8d82
	sub c			;8d84
	srl a		;8d85   ; entre 4
	srl a		;8d87
	ld d,a			;8d89
	ld a,080h		;8d8a
	sub d			;8d8c
	add a,l			;8d8d
	ld d,a			;8d8e
	ld a,h			;8d8f
	adc a,000h		;8d90
	jp nz,esconde_al_rival		;8d92   ; sus cuatro sprites
	ld a,040h		;8d95
	sub e			;8d97
	ld c,a			;8d98
	ld e,0ffh		;8d99
	jp pinta_al_rival		;8d9b   ; de hasta ocho sprites, segun lo cerca
gira_1_derecha:		; los dos bordes, un octavo
	ld e,000h		;8d9e
	ld h,0c4h		;8da0   ; donde queda girado
	exx			;8da2
	ld bc,00000h		;8da3   ; desde la linea de mas cerca
	ld hl,0c37fh		;8da6   ; el borde izquierdo
	call gira_un_borde_1_derecha		;8da9   ; linea a linea
	ld e,000h		;8dac
	ld h,0c5h		;8dae   ; donde queda girado
	exx			;8db0
	ld bc,00000h		;8db1
	ld hl,0c3ffh		;8db4   ; y el derecho
gira_un_borde_1_derecha:		; linea a linea
	ld d,(hl)			;8db7   ; el borde derecho de la pista en cada linea
	dec l			;8db8
	ld e,(hl)			;8db9   ; el borde derecho de la pista en cada linea
	dec l			;8dba
	ex de,hl			;8dbb
	push hl			;8dbc
	ld a,l			;8dbd
	sra h		;8dbe   ; un octavo del desvio
	rra			;8dc0   ; entre 2
	sra h		;8dc1   ; entre 2
	rra			;8dc3   ; entre 2
	sra h		;8dc4   ; entre 2
	rra			;8dc6   ; entre 2
	add a,b			;8dc7
	jr z,gira_un_borde_1_derecha_p1		;8dc8
	ld l,a			;8dca
	ld a,h			;8dcb
	adc a,c			;8dcc
	jr nz,gira_un_borde_1_derecha_p1		;8dcd
	ld a,l			;8dcf
	add a,a			;8dd0   ; por 2
	jr c,gira_un_borde_1_derecha_p1		;8dd1
	exx			;8dd3
	add a,e			;8dd4
	ld l,a			;8dd5
	exx			;8dd6
	pop hl			;8dd7
	ld a,l			;8dd8
	ld l,b			;8dd9
	srl l		;8dda   ; entre 8
	srl l		;8ddc
	srl l		;8dde
	sub l			;8de0
	exx			;8de1
	ld (hl),a			;8de2
	inc l			;8de3
	exx			;8de4
	ld a,h			;8de5
	sbc a,c			;8de6
	exx			;8de7
	ld (hl),a			;8de8
	exx			;8de9
	ex de,hl			;8dea
	inc b			;8deb
	bit 6,b		;8dec   ; 64 lineas
	jp z,gira_un_borde_1_derecha		;8dee   ; linea a linea
	ret			;8df1
gira_un_borde_1_derecha_p1:
	pop hl			;8df2
	ex de,hl			;8df3
	inc b			;8df4
	bit 6,b		;8df5   ; fuera: 64 lineas
	jp z,gira_un_borde_1_derecha		;8df7   ; linea a linea
	ret			;8dfa
dibuja_1_derecha:		; la carretera, inclinada
	ld hl,0d8c7h		;8dfb   ; donde se monta la carretera
	ld d,0ffh		;8dfe   ; las cuatro primeras filas, por trozos
dibuja_1_derecha_p1:
	ld (hl),d			;8e00   ; donde se monta la carretera
	inc l			;8e01
	jp nz,dibuja_1_derecha_p1		;8e02
	ld hl,0d987h		;8e05   ; donde se monta la carretera
dibuja_1_derecha_p2:
	ld (hl),d			;8e08   ; donde se monta la carretera
	inc l			;8e09
	jp nz,dibuja_1_derecha_p2		;8e0a
	ld hl,0da47h		;8e0d   ; donde se monta la carretera
	ld (hl),d			;8e10   ; donde se monta la carretera
	ld de,0da48h		;8e11   ; donde se monta la carretera
	ld bc,007d8h		;8e14
	ldir		;8e17   ; 2008 bytes
	ld hl,dibuja_1_derecha_el_otro_borde		;8e19   ; al acabar, el otro borde
	push hl			;8e1c
	ld de,0d800h		;8e1d   ; donde se monta la carretera
	exx			;8e20
	ld hl,0c49fh		;8e21   ; un borde, ya girado
	ld bc,0f830h		;8e24
dibuja_1_derecha_p3:
	ld e,(hl)			;8e27   ; un borde, ya girado
	dec l			;8e28
	ld a,(hl)			;8e29   ; un borde, ya girado
	dec l			;8e2a
	add a,080h		;8e2b   ; desde el centro
	ld d,a			;8e2d
	ld a,e			;8e2e
	adc a,000h		;8e2f   ; fuera?
	jp m,dibuja_1_derecha_p6		;8e31
	jp nz,dibuja_1_derecha_p8		;8e34
	ld a,d			;8e37
	cp b			;8e38
	jp c,dibuja_1_derecha_p6		;8e39
	exx			;8e3c
	ld c,a			;8e3d
	and 007h		;8e3e   ; en que punto del caracter
	add a,075h		;8e40   ; media linea de ese
	ld l,a			;8e42
	ld h,091h		;8e43
	ld b,(hl)			;8e45
dibuja_1_derecha_p4:
	ld a,c			;8e46
	and 0f8h		;8e47   ; que caracter
	ld c,a			;8e49
	add a,e			;8e4a   ; la columna
	ld l,a			;8e4b
	ld h,d			;8e4c
	ld (hl),b			;8e4d   ; el trozo del borde
	ld a,c			;8e4e
	exx			;8e4f
	sub b			;8e50
	jr z,dibuja_1_derecha_p6		;8e51
	exx			;8e53
	rrca			;8e54
	rrca			;8e55
	rrca			;8e56
	ld b,a			;8e57
	ld c,008h		;8e58
dibuja_1_derecha_p5:
	ld a,l			;8e5a
	sub c			;8e5b
	ld l,a			;8e5c
	ld (hl),000h		;8e5d   ; los de al lado, vacios
	djnz dibuja_1_derecha_p5		;8e5f
	exx			;8e61
dibuja_1_derecha_p6:
	inc c			;8e62
	ret m			;8e63
	ld a,b			;8e64
	sub 008h		;8e65   ; un caracter mas a la izquierda
	jp c,dibuja_1_derecha_p7		;8e67
	ld b,a			;8e6a
dibuja_1_derecha_p7:
	exx			;8e6b
	inc e			;8e6c
	bit 3,e		;8e6d   ; cada ocho, una fila mas
	exx			;8e6f
	jp z,dibuja_1_derecha_p3		;8e70
	exx			;8e73
	ld e,000h		;8e74
	inc d			;8e76
	exx			;8e77
	jp dibuja_1_derecha_p3		;8e78
dibuja_1_derecha_p8:
	exx			;8e7b
	ld bc,000f8h		;8e7c   ; fuera de la pantalla
	jp dibuja_1_derecha_p4		;8e7f
dibuja_1_derecha_el_otro_borde:		; lo mismo
	ld de,0d800h		;8e82   ; donde se monta la carretera
	exx			;8e85
	ld hl,0c59fh		;8e86   ; el otro borde, ya girado
	ld bc,0f830h		;8e89
dibuja_1_derecha_el_otro_borde_p1:
	ld e,(hl)			;8e8c   ; el otro borde, ya girado
	dec l			;8e8d
	ld a,(hl)			;8e8e   ; el otro borde, ya girado
	dec l			;8e8f
	add a,080h		;8e90   ; desde el centro
	ld d,a			;8e92
	ld a,e			;8e93
	adc a,000h		;8e94   ; fuera?
	jp m,dibuja_1_derecha_el_otro_borde_p7		;8e96
	jp nz,dibuja_1_derecha_el_otro_borde_p5		;8e99
	ld a,d			;8e9c
	cp b			;8e9d
	jp c,dibuja_1_derecha_el_otro_borde_p7		;8e9e
	exx			;8ea1
	ld c,a			;8ea2
	and 007h		;8ea3   ; en que punto del caracter
	add a,07dh		;8ea5   ; media linea de ese
	ld l,a			;8ea7
	ld h,091h		;8ea8
	ld b,(hl)			;8eaa   ; la vecina de arriba
	ld a,c			;8eab
	and 0f8h		;8eac   ; que caracter
dibuja_1_derecha_el_otro_borde_p2:
	add a,e			;8eae
	ld l,a			;8eaf
	ld h,d			;8eb0
	ld a,(hl)			;8eb1
	and b			;8eb2   ; lo que queda fuera del camino, borrado
	ld (hl),a			;8eb3
	ld bc,00008h		;8eb4
	ld a,l			;8eb7
	add a,c			;8eb8
	jr c,dibuja_1_derecha_el_otro_borde_p4		;8eb9
dibuja_1_derecha_el_otro_borde_p3:
	ld l,a			;8ebb
	ld (hl),b			;8ebc   ; y los caracteres hasta el final, vacios
	ld a,l			;8ebd
	add a,c			;8ebe
	jp nc,dibuja_1_derecha_el_otro_borde_p3		;8ebf
dibuja_1_derecha_el_otro_borde_p4:
	exx			;8ec2
dibuja_1_derecha_el_otro_borde_p5:
	inc c			;8ec3
	ret m			;8ec4
	ld a,b			;8ec5
	sub 008h		;8ec6   ; un caracter mas a la izquierda
	jp c,dibuja_1_derecha_el_otro_borde_p6		;8ec8
	ld b,a			;8ecb
dibuja_1_derecha_el_otro_borde_p6:
	exx			;8ecc
	inc e			;8ecd
	bit 3,e		;8ece   ; cada ocho, una fila mas
	exx			;8ed0
	jp z,dibuja_1_derecha_el_otro_borde_p1		;8ed1
	exx			;8ed4
	ld e,000h		;8ed5
	inc d			;8ed7
	exx			;8ed8
	jp dibuja_1_derecha_el_otro_borde_p1		;8ed9
dibuja_1_derecha_el_otro_borde_p7:
	ld a,b			;8edc
	exx			;8edd
	ld b,000h		;8ede
	jp dibuja_1_derecha_el_otro_borde_p2		;8ee0
manda_1_derecha:		; solo lo que se ve
	ld hl,0d8c0h		;8ee3   ; donde se monta la carretera
	ld de,006c0h		;8ee6
	ld bc,00040h		;8ee9   ; ocho caracteres
	call 0005ch		;8eec   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0d980h		;8eef   ; donde se monta la carretera
	ld de,00780h		;8ef2
	ld bc,00080h		;8ef5   ; dieciseis
	call 0005ch		;8ef8   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0da40h		;8efb   ; donde se monta la carretera
	ld de,00840h		;8efe
	ld bc,007c0h		;8f01
	jp 0005ch		;8f04   ; BIOS LDIRVM - Block transfers to VRAM from memory
colores_1_derecha:		; el horizonte y la pista, en diagonal
	ld bc,007f8h		;8f07
	ld d,008h		;8f0a
	ld a,(0c12eh)		;8f0c   ; la pista contra la hierba
	ld e,a			;8f0f
	ld hl,026f8h		;8f10   ; el color del caracter 223, linea 0
colores_1_derecha_p1:
	ld a,e			;8f13
	call 0004dh		;8f14   ; BIOS WRTVRM - Writes data in VRAM
	ld a,l			;8f17
	add a,d			;8f18   ; el caracter siguiente
	ld l,a			;8f19
	jp nc,colores_1_derecha_p1		;8f1a
	ld a,c			;8f1d
	sub b			;8f1e
	ld c,a			;8f1f
	ld l,a			;8f20
	and b			;8f21
	jp nz,colores_1_derecha_p1		;8f22
	ld c,0b8h		;8f25
	ld l,c			;8f27
	inc h			;8f28
	bit 3,h		;8f29
	jp z,colores_1_derecha_p1		;8f2b
	ld bc,00f0fh		;8f2e
	ld a,(0c12fh)		;8f31   ; el cielo
	ld e,a			;8f34
	ld l,000h		;8f35
colores_1_derecha_p2:
	ld a,e			;8f37
	call 0004dh		;8f38   ; BIOS WRTVRM - Writes data in VRAM
	ld a,l			;8f3b
	add a,d			;8f3c   ; el caracter siguiente
	ld l,a			;8f3d
	djnz colores_1_derecha_p2		;8f3e
	dec c			;8f40
	ret z			;8f41
	ld b,c			;8f42
	ld a,l			;8f43
	inc a			;8f44   ; una linea mas abajo
	and 007h		;8f45
	ld l,a			;8f47
	jp nz,colores_1_derecha_p2		;8f48
	inc h			;8f4b
	jp colores_1_derecha_p2		;8f4c
endereza_1_derecha:		; los colores, a los de la recta
	ld a,(0c12fh)		;8f4f   ; el cielo
	ld e,a			;8f52
	ld bc,00039h		;8f53   ; 57 lineas
	ld hl,026c7h		;8f56   ; el color del caracter 216, linea 7
	call 00056h		;8f59   ; BIOS FILVRM - Fills VRAM with value
	ld a,e			;8f5c
	ld bc,00079h		;8f5d   ; 121 lineas
	ld hl,02787h		;8f60   ; el color del caracter 240, linea 7
	call 00056h		;8f63   ; BIOS FILVRM - Fills VRAM with value
	ld bc,00f0fh		;8f66
	ld a,(0c12eh)		;8f69   ; el color de la pista contra la hierba
	ld e,a			;8f6c
	ld d,008h		;8f6d
	ld hl,00800h		;8f6f
endereza_1_derecha_p1:
	xor a			;8f72
	call 0004dh		;8f73   ; BIOS WRTVRM - Writes data in VRAM
	set 5,h		;8f76
	ld a,e			;8f78
	call 0004dh		;8f79   ; BIOS WRTVRM - Writes data in VRAM
	res 5,h		;8f7c
	ld a,l			;8f7e
	add a,d			;8f7f
	ld l,a			;8f80
	djnz endereza_1_derecha_p1		;8f81
	dec c			;8f83
	ret z			;8f84
	ld b,c			;8f85
	ld a,l			;8f86
	inc a			;8f87   ; una linea mas abajo
	and 007h		;8f88
	ld l,a			;8f8a
	jp nz,endereza_1_derecha_p1		;8f8b
	inc h			;8f8e
	jp endereza_1_derecha_p1		;8f8f
cartel_1_derecha:		; como en recto, pero girado
	call distancia_a_la_pantalla		;8f92   ; B, el tamano; C, la linea
	ld a,b			;8f95
	and a			;8f96
	jp m,esconde_el_sprite		;8f97
	ld a,c			;8f9a
	add a,a			;8f9b   ; por 2
	ex af,af'			;8f9c   ; lo guarda en los de repuesto
	jp c,cartel_1_derecha_p4		;8f9d
	ex af,af'			;8fa0   ; y lo recupera
	add a,000h		;8fa1
	ld l,a			;8fa3
	ld h,0c3h		;8fa4
	ld a,(hl)			;8fa6
	sub b			;8fa7
	ld e,a			;8fa8
	inc l			;8fa9
	ld a,(hl)			;8faa
	adc a,000h		;8fab
	ld d,a			;8fad
	ld h,a			;8fae
	ld l,e			;8faf
	ld a,e			;8fb0
	sra d		;8fb1   ; entre 2
	rra			;8fb3   ; entre 2
	sra d		;8fb4   ; entre 2
	rra			;8fb6   ; entre 2
	sra d		;8fb7   ; entre 2
	rra			;8fb9   ; entre 2
	add a,040h		;8fba
	sub c			;8fbc
	jp m,esconde_el_sprite		;8fbd
	jp z,esconde_el_sprite		;8fc0
	ld d,a			;8fc3
	ld a,040h		;8fc4   ; en que linea cae
	sub c			;8fc6
	srl a		;8fc7   ; entre 8
	srl a		;8fc9
	srl a		;8fcb
	ld e,a			;8fcd
	ld a,080h		;8fce
	sub e			;8fd0
	add a,l			;8fd1
	ld e,a			;8fd2
	ld a,h			;8fd3
	adc a,000h		;8fd4
	jp nz,esconde_el_sprite		;8fd6
	ld hl,03820h		;8fd9   ; el dibujo del de la derecha
	push hl			;8fdc
	ld hl,0a36fh		;8fdd   ; un arbusto
	ld a,(0c0f2h)		;8fe0   ; el color de los arbustos
	ld (0c0f1h),a		;8fe3   ; el color del cartel
	ld a,(0c0f0h)		;8fe6   ; a la derecha, una flecha
	and a			;8fe9   ; se acerca una curva?
	jp z,cartel_1_derecha_p1		;8fea
	ld hl,0a46fh		;8fed   ; una flecha
	ld a,(0c0f3h)		;8ff0   ; el color de las flechas
	ld (0c0f1h),a		;8ff3   ; el color del cartel
cartel_1_derecha_p1:
	push hl			;8ff6
	ld a,040h		;8ff7   ; en que linea cae
	sub d			;8ff9
	ld c,a			;8ffa
	ld a,b			;8ffb
	ld b,e			;8ffc
	cp 004h		;8ffd
	jp nc,cartel_1_derecha_p2		;8fff
	inc a			;9002
cartel_1_derecha_p2:
	and 0feh		;9003
	ld d,a			;9005
	ld e,004h		;9006
	jp z,cartel_en_recto_p5		;9008
cartel_1_derecha_p3:
	sla e		;900b
	sub 002h		;900d
	jp nz,cartel_1_derecha_p3		;900f
	jp cartel_en_recto_p5		;9012
cartel_1_derecha_p4:
	ex af,af'			;9015   ; lo guarda en los de repuesto
	add a,080h		;9016
	ld l,a			;9018
	ld h,0c3h		;9019
	ld a,(hl)			;901b
	add a,b			;901c
	ld e,a			;901d
	inc l			;901e
	ld a,(hl)			;901f
	adc a,000h		;9020
	ld d,a			;9022
	ld h,a			;9023
	ld l,e			;9024
	ld a,e			;9025
	sra d		;9026   ; entre 2
	rra			;9028   ; entre 2
	sra d		;9029   ; entre 2
	rra			;902b   ; entre 2
	sra d		;902c   ; entre 2
	rra			;902e   ; entre 2
	add a,040h		;902f
	sub c			;9031
	jp m,esconde_el_sprite		;9032
	jp z,esconde_el_sprite		;9035
	ld d,a			;9038
	ld a,040h		;9039   ; en que linea cae
	sub c			;903b
	srl a		;903c   ; entre 8
	srl a		;903e
	srl a		;9040
	ld e,a			;9042
	ld a,080h		;9043
	sub e			;9045
	add a,l			;9046
	ld e,a			;9047
	ld a,h			;9048
	adc a,000h		;9049
	jp nz,esconde_el_sprite		;904b
	ld hl,03840h		;904e   ; el dibujo del de la izquierda
	push hl			;9051
	ld hl,0a2efh		;9052   ; un arbusto
	ld a,(0c0f2h)		;9055   ; el color de los arbustos
	ld (0c0f1h),a		;9058   ; el color del cartel
	ld a,(0c0efh)		;905b   ; a la izquierda, una flecha
	and a			;905e   ; se acerca una curva?
	jp z,cartel_1_derecha_p1		;905f
	ld hl,0a3efh		;9062   ; una flecha
	ld a,(0c0f3h)		;9065   ; el color de las flechas
	ld (0c0f1h),a		;9068   ; el color del cartel
	jp cartel_1_derecha_p1		;906b
horizonte_1_derecha:		; tambien inclinado
	ld b,a			;906e
	ex af,af'			;906f   ; lo guarda en los de repuesto
	ld l,a			;9070
	ld h,01bh		;9071
	srl b		;9073   ; entre 8
	srl b		;9075
	srl b		;9077
	ld a,030h		;9079   ; su fila, segun la columna
	sub b			;907b
	ld c,a			;907c
	ld a,(0c117h)		;907d   ; si hay montana, ciudad o nube
	and a			;9080   ; una nube
	ld a,c			;9081
	jp nz,horizonte_1_derecha_p1		;9082
	sub 020h		;9085
horizonte_1_derecha_p1:
	call 0004dh		;9087   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;908a
	ex af,af'			;908b   ; y lo recupera
	sub 010h		;908c   ; con el truco de los 32 puntos
	ld d,a			;908e
	rra			;908f   ; entre 2
	and 080h		;9090
	ld e,a			;9092
	ld a,d			;9093
	jp z,horizonte_1_derecha_p2		;9094
	add a,020h		;9097   ; su sitio de verdad
horizonte_1_derecha_p2:
	call 0004dh		;9099   ; BIOS WRTVRM - Writes data in VRAM
	inc l			;909c
	inc l			;909d
	ld a,(0c116h)		;909e   ; el color del horizonte
	or e			;90a1   ; su color, y el bit
	call 0004dh		;90a2   ; BIOS WRTVRM - Writes data in VRAM
	ld de,03860h		;90a5
	ld bc,00020h		;90a8   ; 32 bytes
	ld a,(0c117h)		;90ab   ; si hay montana, ciudad o nube
	cp 001h		;90ae   ; una montana?
	jp z,horizonte_1_derecha_p3		;90b0
	jp c,horizonte_en_recto_p4		;90b3
	ld hl,0a6cfh		;90b6
	jp 0005ch		;90b9   ; BIOS LDIRVM - Block transfers to VRAM from memory
horizonte_1_derecha_p3:
	ld hl,0a5efh		;90bc   ; la montana, inclinada
	jp 0005ch		;90bf   ; BIOS LDIRVM - Block transfers to VRAM from memory
aceite_1_derecha:		; girado
	call distancia_a_la_pantalla		;90c2   ; a que distancia esta en la pantalla
	ld a,b			;90c5
	and a			;90c6
	jp m,esconde_el_sprite		;90c7
	ld a,c			;90ca
	add a,a			;90cb   ; por 2
	add a,000h		;90cc
	ld l,a			;90ce
	ld h,0c3h		;90cf   ; el borde de la pista
	ld a,c			;90d1
	add a,080h		;90d2
	ld e,a			;90d4
	ld d,0c0h		;90d5
	ld a,(de)			;90d7
	add a,(hl)			;90d8
	ld e,a			;90d9
	inc l			;90da
	ld a,(hl)			;90db
	adc a,000h		;90dc
	ld d,a			;90de
	ld h,d			;90df
	ld l,e			;90e0
	ld a,e			;90e1
	sra d		;90e2   ; entre 2
	rra			;90e4   ; entre 2
	sra d		;90e5   ; entre 2
	rra			;90e7   ; entre 2
	sra d		;90e8   ; entre 2
	rra			;90ea   ; entre 2
	add a,040h		;90eb
	sub c			;90ed
	jp m,esconde_el_sprite		;90ee
	jp z,esconde_el_sprite		;90f1
	ld e,a			;90f4
	ld a,040h		;90f5
	sub c			;90f7
	srl a		;90f8   ; entre 8
	srl a		;90fa
	srl a		;90fc
	ld d,a			;90fe
	ld a,080h		;90ff
	sub d			;9101
	add a,l			;9102
	ld d,a			;9103
	ld a,h			;9104
	adc a,000h		;9105
	jp nz,esconde_el_sprite		;9107
	ld a,040h		;910a
	sub e			;910c
	ld c,a			;910d
	jp aceite_en_recto_p1		;910e
rival_1_derecha:		; girado
	call distancia_a_la_pantalla		;9111   ; B, el tamano; C, la linea
	ld a,b			;9114
	and a			;9115
	jp m,esconde_al_rival		;9116   ; sus cuatro sprites
	ld a,c			;9119
	add a,a			;911a   ; por 2
	add a,000h		;911b
	ld l,a			;911d
	ld h,0c3h		;911e   ; el borde de la pista
	ld a,c			;9120
	add a,080h		;9121
	ld e,a			;9123
	ld d,0c0h		;9124
	ld a,(de)			;9126
	add a,(hl)			;9127
	ld e,a			;9128
	inc l			;9129
	ld a,(hl)			;912a
	adc a,000h		;912b
	ld d,a			;912d
	ld h,d			;912e
	ld l,e			;912f
	ld a,e			;9130
	sra d		;9131   ; entre 2
	rra			;9133   ; entre 2
	sra d		;9134   ; entre 2
	rra			;9136   ; entre 2
	sra d		;9137   ; entre 2
	rra			;9139   ; entre 2
	add a,040h		;913a
	sub c			;913c
	jp m,esconde_al_rival		;913d   ; sus cuatro sprites
	jp z,esconde_al_rival		;9140   ; sus cuatro sprites
	ld e,a			;9143
	ld a,040h		;9144
	sub c			;9146
	srl a		;9147   ; entre 8
	srl a		;9149
	srl a		;914b
	ld d,a			;914d
	ld a,080h		;914e
	sub d			;9150
	add a,l			;9151
	ld d,a			;9152
	ld a,h			;9153
	adc a,000h		;9154
	jp nz,esconde_al_rival		;9156   ; sus cuatro sprites
	ld a,040h		;9159
	sub e			;915b
	ld c,a			;915c
	ld e,000h		;915d
	jp pinta_al_rival		;915f   ; de hasta ocho sprites, segun lo cerca

; ----------------------------------------------------------------------
; DATOS colores_sueltos: Letreros, semaforo, raya y caidas
;   0x9162..0x9168  (6 bytes)
DATA_colores_sueltos:
	defb 00fh,00fh,00eh,066h,086h,098h	; 9162

; ----------------------------------------------------------------------
; DATOS colores_de_los_rivales: Cuatro
;   0x9168..0x916c  (4 bytes)
DATA_colores_de_los_rivales:
	defb 003h,008h,00ah,00fh	; 9168

; ----------------------------------------------------------------------
; DATOS tramos_de_distancia: Cada vez mas cortos
;   0x916c..0x9175  (9 bytes)
DATA_tramos_de_distancia:
	defb 010h,048h,038h,02ah,01eh,014h,00ch,006h,002h	; 916c  .H8*.....

; ----------------------------------------------------------------------
; DATOS mascaras_del_borde_izquierdo: Una por punto
;   0x9175..0x917d  (8 bytes)
DATA_mascaras_del_borde_izquierdo:
	defb 0ffh,07fh,03fh,01fh,00fh,007h,003h,001h	; 9175  ..?.....

; ----------------------------------------------------------------------
; DATOS mascaras_del_borde_derecho: Una por punto
;   0x917d..0x9185  (8 bytes)
DATA_mascaras_del_borde_derecho:
	defb 080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh,0ffh	; 917d  ........

; ----------------------------------------------------------------------
; DATOS donde_esta_cada_circuito: Nueve
;   0x9185..0x9197  (18 bytes)
DATA_donde_esta_cada_circuito:
	defb 0beh,097h,0f0h,097h,038h,098h,076h,098h,0c0h,098h,004h,099h,03ch,099h,0c6h,099h	; 9185  ....8.v.....<...
	defb 006h,09eh	; 9195

; ----------------------------------------------------------------------
; DATOS claves: Cuatro letras por circuito
;   0x9197..0x91bb  (36 bytes)
DATA_claves:
	defb 012h,001h,009h,00eh,004h,015h,00eh,005h,003h,00fh,00ch,004h,004h,015h,013h,00bh	; 9197  ................
	defb 004h,001h,012h,00bh,002h,00ch,009h,00eh,004h,001h,017h,00eh,00eh,00fh,00fh,00eh	; 91a7  ................
	defb 008h,00eh,00bh,019h	; 91b7

; ----------------------------------------------------------------------
; DATOS rotulos: 1 es la A; 26h, el cero; cero, el final
;   0x91bb..0x92f6  (315 bytes)
DATA_rotulos:
	defb 001h,025h,013h,025h,003h,025h,009h,025h,009h,025h,025h,008h,025h,013h,025h,010h	; 91bb  .%.%.%.%.%%.%.%.
	defb 000h,010h,012h,005h,013h,005h,00eh,014h,013h,000h,010h,012h,00fh,007h,012h,001h	; 91cb  ................
	defb 00dh,025h,008h,01dh,00eh,009h,013h,008h,009h,00bh,001h,017h,001h,000h,01bh,003h	; 91db  .%..............
	defb 01ch,027h,02fh,02eh,02ch,025h,001h,013h,003h,009h,009h,025h,003h,00fh,012h,010h	; 91eb  .'/.,%.....%....
	defb 01dh,000h,025h,007h,025h,00fh,025h,001h,025h,00ch,000h,025h,013h,025h,014h,025h	; 91fb  ..%.%.%.%..%.%.%
	defb 001h,025h,012h,025h,014h,025h,025h,000h,013h,005h,00ch,005h,003h,014h,025h,014h	; 920b  .%.%.%%.......%.
	defb 012h,001h,00eh,013h,00dh,009h,013h,013h,009h,00fh,00eh,000h,02ch,025h,013h,010h	; 921b  ............,%..
	defb 005h,005h,004h,025h,00dh,001h,00eh,015h,001h,00ch,000h,029h,025h,013h,010h,005h	; 922b  ...%.......)%...
	defb 005h,004h,025h,001h,015h,014h,00fh,00dh,001h,014h,009h,003h,000h,003h,00fh,015h	; 923b  ..%.............
	defb 012h,013h,005h,025h,00eh,00fh,01dh,025h,025h,025h,00ch,001h,010h,000h,011h,015h	; 924b  ...%...%%%......
	defb 001h,00ch,009h,006h,019h,025h,000h,019h,00fh,015h,012h,025h,014h,009h,00dh,005h	; 925b  .....%.....%....
	defb 000h,019h,00fh,015h,012h,025h,013h,003h,00fh,012h,005h,000h,002h,00fh,00eh,015h	; 926b  .....%..........
	defb 013h,000h,014h,00fh,014h,001h,00ch,000h,003h,00fh,00eh,007h,012h,001h,014h,015h	; 927b  ................
	defb 00ch,001h,014h,009h,00fh,00eh,013h,022h,000h,010h,001h,013h,013h,017h,00fh,012h	; 928b  ......."........
	defb 004h,000h,007h,001h,00dh,005h,025h,00fh,016h,005h,012h,000h,012h,001h,00eh,00bh	; 929b  ......%.........
	defb 009h,00eh,007h,000h,010h,015h,013h,008h,025h,013h,010h,001h,003h,005h,025h,00fh	; 92ab  ........%.....%.
	defb 012h,025h,014h,012h,009h,007h,007h,005h,012h,000h,025h,014h,025h,009h,025h,00dh	; 92bb  .%........%.%.%.
	defb 025h,005h,025h,00fh,025h,016h,025h,005h,025h,012h,004h,005h,013h,009h,007h,00eh	; 92cb  %.%.%.%.%.......
	defb 025h,00bh,01dh,019h,015h,00bh,009h,00eh,001h,007h,001h,000h,00dh,015h,013h,009h	; 92db  %...............
	defb 003h,025h,014h,01dh,013h,005h,00bh,009h,00eh,00fh,000h	; 92eb  .%.........

; ----------------------------------------------------------------------
; DATOS nombres_de_la_clasificacion: Diez de diez letras
;   0x92f6..0x935a  (100 bytes)
DATA_nombres_de_la_clasificacion:
	defb 00bh,005h,00eh,00eh,019h,025h,012h,01dh,025h,025h,005h,004h,004h,019h,025h,00ch	; 92f6  .....%..%%....%.
	defb 01dh,025h,025h,025h,00dh,009h,00bh,005h,025h,002h,01dh,025h,025h,025h,012h,01dh	; 9306  .%%%....%..%%%..
	defb 00dh,001h,00dh,00fh,012h,001h,025h,025h,003h,01dh,013h,001h,00ch,00fh,00eh,025h	; 9316  ......%%.......%
	defb 025h,025h,014h,01dh,014h,001h,009h,012h,001h,025h,025h,025h,019h,013h,012h,025h	; 9326  %%.......%%%...%
	defb 012h,009h,004h,005h,012h,025h,008h,009h,004h,005h,00fh,025h,00bh,01dh,025h,025h	; 9336  .....%.....%..%%
	defb 008h,009h,012h,00fh,013h,008h,009h,025h,00eh,01dh,00bh,015h,00eh,009h,00fh,025h	; 9346  .......%.......%
	defb 019h,01dh,025h,025h	; 9356

; ----------------------------------------------------------------------
; DATOS puntos_de_la_clasificacion: Entre diez, en BCD
;   0x935a..0x936e  (20 bytes)
DATA_puntos_de_la_clasificacion:
	defb 000h,010h,000h,009h,000h,008h,000h,007h,000h,006h,000h,005h,000h,004h,000h,003h	; 935a  ................
	defb 000h,002h,000h,001h	; 936a

; ----------------------------------------------------------------------
; DATOS musica_de_la_carrera: Una nota por byte
;   0x936e..0x93ef  (129 bytes)
DATA_musica_de_la_carrera:
	defb 03fh,0aah,07fh,071h,06bh,071h,055h,071h,06bh,071h,08fh,071h,03fh,06bh,071h,07fh	; 936e  ?..qkqUqkq.q?kq.
	defb 03fh,0aah,07fh,071h,06bh,071h,055h,071h,06bh,071h,08fh,071h,03fh,06bh,071h,07fh	; 937e  ?..qkqUqkq.q?kq.
	defb 03fh,0aah,07fh,071h,06bh,071h,05ah,071h,06bh,071h,07fh,071h,03fh,06bh,071h,07fh	; 938e  ?..qkqZqkq.q?kq.
	defb 03fh,0b4h,097h,071h,05ah,071h,05ah,071h,05ah,071h,097h,071h,03fh,05ah,071h,097h	; 939e  ?..qZqZqZq.q?Zq.
	defb 08fh,047h,06bh,05fh,08fh,047h,06bh,05fh,08fh,047h,06bh,05fh,08fh,047h,06bh,055h	; 93ae  .Gk_.Gk_.Gk_.GkU
	defb 0a0h,050h,03ch,05fh,0f0h,050h,03ch,05fh,0a0h,050h,03ch,05fh,0f0h,050h,03ch,05fh	; 93be  .P<_.P<_.P<_.P<_
	defb 08fh,047h,06bh,05fh,08fh,047h,06bh,05fh,08fh,047h,06bh,05fh,08fh,047h,06bh,055h	; 93ce  .Gk_.Gk_.Gk_.GkU
	defb 0a0h,050h,03ch,05fh,0f0h,050h,03ch,05fh,0a0h,050h,03ch,05fh,0f0h,050h,03ch,05fh	; 93de  .P<_.P<_.P<_.P<_
	defb 000h	; 93ee

; ----------------------------------------------------------------------
; DATOS musica_de_la_meta_a: Duracion y nota
;   0x93ef..0x9426  (55 bytes)
DATA_musica_de_la_meta_a:
	defb 018h,000h,006h,06bh,018h,000h,005h,035h,001h,000h,005h,035h,001h,000h,018h,035h	; 93ef  ...k...5...5...5
	defb 008h,035h,008h,03ch,008h,035h,008h,02dh,008h,02fh,008h,03ch,008h,035h,008h,03ch	; 93ff  .5.<.5.-./.<.5.<
	defb 008h,035h,008h,02dh,008h,02fh,008h,03ch,006h,035h,018h,000h,005h,02ah,001h,000h	; 940f  .5.-./.<.5...*..
	defb 005h,02ah,001h,000h,060h,02ah,000h	; 941f

; ----------------------------------------------------------------------
; DATOS musica_de_la_meta_b: Solo notas
;   0x9426..0x943a  (20 bytes)
DATA_musica_de_la_meta_b:
	defb 0d6h,06bh,06bh,06bh,06bh,078h,06bh,05ah,05fh,078h,06bh,078h,06bh,05ah,05fh,078h	; 9426  .kkkkxkZ_xkxkZ_x
	defb 06bh,047h,047h,047h	; 9436

; ----------------------------------------------------------------------
; DATOS musica_de_la_meta_c: Solo notas
;   0x943a..0x944e  (20 bytes)
DATA_musica_de_la_meta_c:
	defb 06bh,035h,035h,035h,035h,03ch,035h,02dh,02fh,03ch,035h,03ch,035h,02dh,02fh,03ch	; 943a  k5555<5-/<5<5-/<
	defb 0d6h,0d6h,0d6h,0d6h	; 944a

; ----------------------------------------------------------------------
; DATOS musica_de_la_portada_a: Duracion y nota; el trozo que se repite, en
;   9476h
;   0x944e..0x9502  (180 bytes)
DATA_musica_de_la_portada_a:
	defb 000h,08dh,008h,080h,004h,000h,004h,090h,008h,090h,010h,0a1h,008h,000h,004h,0a1h	; 944e  ................
	defb 004h,090h,008h,090h,008h,080h,004h,000h,004h,090h,008h,090h,010h,0a1h,008h,000h	; 945e  ................
	defb 004h,0a1h,004h,090h,008h,090h,000h,017h,004h,040h,002h,040h,002h,000h,004h,040h	; 946e  .........@.@...@
	defb 004h,02bh,010h,02bh,004h,000h,004h,040h,004h,036h,004h,02bh,004h,024h,004h,026h	; 947e  .+.+...@.6.+.$.&
	defb 004h,030h,004h,02bh,008h,024h,004h,020h,008h,024h,004h,026h,008h,02bh,020h,02bh	; 948e  .0.+.$. .$.&.+ +
	defb 004h,040h,002h,040h,002h,000h,004h,040h,004h,02bh,010h,02bh,008h,000h,004h,01ch	; 949e  .@.@...@.+.+....
	defb 004h,020h,004h,024h,004h,024h,004h,020h,004h,01ch,004h,020h,008h,024h,008h,026h	; 94ae  . .$.$. ... .$.&
	defb 004h,02bh,008h,026h,010h,026h,004h,026h,008h,026h,004h,000h,000h,08dh,010h,022h	; 94be  .+.&.&.&.&....."
	defb 008h,022h,008h,02bh,008h,039h,008h,02bh,004h,020h,004h,022h,008h,022h,010h,020h	; 94ce  .".+.9.+. .".". 
	defb 008h,020h,008h,026h,008h,033h,008h,026h,004h,020h,004h,022h,008h,022h,010h,020h	; 94de  . .&.3.&. .".". 
	defb 008h,020h,008h,026h,008h,01ch,008h,020h,008h,022h,008h,026h,000h,04eh,020h,028h	; 94ee  . .&... .".&.N (
	defb 020h,02bh,000h,000h	; 94fe

; ----------------------------------------------------------------------
; DATOS musica_de_la_portada_b: El trozo que se repite, en 9526h
;   0x9502..0x96a0  (414 bytes)
DATA_musica_de_la_portada_b:
	defb 008h,0abh,004h,000h,004h,0c0h,008h,0c0h,010h,0d7h,008h,000h,004h,0d7h,004h,0c0h	; 9502  ................
	defb 008h,0c0h,008h,0abh,004h,000h,004h,0c0h,008h,0c0h,010h,0d7h,008h,000h,004h,0d7h	; 9512  ................
	defb 004h,0c0h,008h,0c0h,002h,040h,002h,0abh,002h,080h,002h,072h,002h,06ch,002h,072h	; 9522  .....@.....r.l.r
	defb 002h,055h,002h,072h,002h,06ch,002h,072h,002h,080h,002h,072h,002h,040h,002h,06ch	; 9532  .U.r.l.r...r.@.l
	defb 002h,072h,002h,080h,002h,040h,002h,0abh,002h,080h,002h,072h,002h,06ch,002h,072h	; 9542  .r...@.....r.l.r
	defb 002h,055h,002h,072h,002h,06ch,002h,072h,002h,090h,002h,072h,002h,040h,002h,06ch	; 9552  .U.r.l.r...r.@.l
	defb 002h,072h,002h,080h,002h,040h,002h,0abh,002h,080h,002h,072h,002h,06ch,002h,072h	; 9562  .r...@.....r.l.r
	defb 002h,055h,002h,072h,002h,06ch,002h,072h,002h,080h,002h,072h,002h,040h,002h,06ch	; 9572  .U.r.l.r...r.@.l
	defb 002h,072h,002h,080h,002h,040h,002h,0abh,002h,080h,002h,072h,002h,06ch,002h,072h	; 9582  .r...@.....r.l.r
	defb 002h,055h,002h,072h,002h,06ch,002h,072h,002h,080h,002h,072h,002h,040h,002h,06ch	; 9592  .U.r.l.r...r.@.l
	defb 002h,072h,002h,080h,002h,040h,002h,0abh,002h,080h,002h,072h,002h,06ch,002h,072h	; 95a2  .r...@.....r.l.r
	defb 002h,055h,002h,072h,002h,06ch,002h,072h,002h,080h,002h,072h,002h,040h,002h,06ch	; 95b2  .U.r.l.r...r.@.l
	defb 002h,072h,002h,080h,002h,040h,002h,0abh,002h,080h,002h,072h,002h,06ch,002h,072h	; 95c2  .r...@.....r.l.r
	defb 002h,055h,002h,072h,002h,06ch,002h,072h,002h,090h,002h,072h,002h,040h,002h,06ch	; 95d2  .U.r.l.r...r.@.l
	defb 002h,072h,002h,080h,002h,040h,002h,0abh,002h,080h,002h,072h,002h,06ch,002h,072h	; 95e2  .r...@.....r.l.r
	defb 002h,055h,002h,072h,002h,06ch,002h,072h,002h,080h,002h,072h,002h,040h,002h,06ch	; 95f2  .U.r.l.r...r.@.l
	defb 002h,072h,002h,080h,002h,040h,002h,0b5h,002h,098h,002h,072h,002h,05bh,002h,072h	; 9602  .r...@.....r.[.r
	defb 002h,05bh,002h,072h,002h,05bh,002h,072h,002h,098h,002h,072h,002h,040h,002h,05bh	; 9612  .[.r.[.r...r.@.[
	defb 002h,072h,002h,098h,004h,072h,004h,0abh,004h,072h,004h,0abh,004h,072h,004h,0abh	; 9622  .r...r...r...r..
	defb 004h,072h,004h,0abh,004h,072h,004h,0abh,004h,072h,004h,0abh,004h,072h,004h,0abh	; 9632  .r...r...r...r..
	defb 004h,072h,004h,0abh,004h,066h,004h,098h,004h,066h,004h,098h,004h,066h,004h,098h	; 9642  .r...f...f...f..
	defb 004h,066h,004h,098h,004h,066h,004h,098h,004h,066h,004h,098h,004h,066h,004h,098h	; 9652  .f...f...f...f..
	defb 004h,066h,004h,098h,004h,098h,004h,0c0h,004h,098h,004h,0c0h,004h,098h,004h,0c0h	; 9662  .f..............
	defb 004h,080h,004h,0c0h,004h,098h,004h,0c0h,004h,098h,004h,0c0h,004h,098h,004h,0c0h	; 9672  ................
	defb 004h,080h,004h,0c0h,008h,000h,004h,06ch,008h,06ch,004h,06ch,008h,06ch,004h,039h	; 9682  .......l.l.l.l.9
	defb 004h,039h,004h,039h,004h,039h,004h,039h,004h,039h,004h,039h,004h,039h	; 9692  .9.9.9.9.9.9.9

; ----------------------------------------------------------------------
; DATOS musica_de_la_portada_c: El trozo que se repite, en 96C4h
;   0x96a0..0x97be  (286 bytes)
DATA_musica_de_la_portada_c:
	defb 008h,040h,004h,000h,004h,048h,008h,048h,010h,051h,008h,000h,004h,051h,004h,048h	; 96a0  .@...H.H.Q...Q.H
	defb 008h,048h,008h,040h,004h,000h,004h,048h,008h,048h,010h,051h,008h,000h,004h,051h	; 96b0  .H.@...H.H.Q...Q
	defb 004h,048h,008h,048h,004h,080h,004h,080h,004h,080h,004h,080h,004h,080h,004h,080h	; 96c0  .H.H............
	defb 004h,080h,004h,080h,004h,090h,004h,090h,004h,090h,004h,090h,004h,090h,004h,090h	; 96d0  ................
	defb 004h,090h,004h,090h,004h,0a1h,004h,0a1h,004h,0a1h,004h,0a1h,004h,0a1h,004h,0a1h	; 96e0  ................
	defb 004h,0a1h,004h,0a1h,004h,0abh,004h,0abh,004h,0abh,004h,0abh,004h,0abh,004h,0abh	; 96f0  ................
	defb 004h,0abh,004h,0abh,004h,080h,004h,080h,004h,080h,004h,080h,004h,080h,004h,080h	; 9700  ................
	defb 004h,080h,004h,080h,004h,090h,004h,090h,004h,090h,004h,090h,004h,090h,004h,090h	; 9710  ................
	defb 004h,090h,004h,090h,004h,0a1h,004h,0a1h,004h,0a1h,004h,0a1h,004h,0a1h,004h,0a1h	; 9720  ................
	defb 004h,0a1h,004h,0a1h,004h,072h,004h,072h,004h,072h,004h,072h,004h,072h,004h,072h	; 9730  .....r.r.r.r.r.r
	defb 004h,072h,004h,072h,004h,0abh,004h,0abh,004h,0abh,004h,0abh,004h,0abh,004h,0abh	; 9740  .r.r............
	defb 004h,0abh,004h,0abh,004h,0abh,004h,0abh,004h,0abh,004h,0abh,004h,0abh,004h,0abh	; 9750  ................
	defb 004h,0abh,004h,0abh,004h,098h,004h,098h,004h,098h,004h,098h,004h,098h,004h,098h	; 9760  ................
	defb 004h,098h,004h,098h,004h,098h,004h,098h,004h,098h,004h,098h,004h,098h,004h,098h	; 9770  ................
	defb 004h,098h,004h,098h,004h,0c0h,004h,0c0h,004h,0c0h,004h,0c0h,004h,0c0h,004h,0c0h	; 9780  ................
	defb 004h,0c0h,004h,0c0h,004h,0c0h,004h,0c0h,004h,0c0h,004h,0c0h,004h,0c0h,004h,0c0h	; 9790  ................
	defb 004h,0c0h,004h,0c0h,008h,000h,004h,0a1h,008h,0a1h,004h,0a1h,008h,0a1h,004h,0abh	; 97a0  ................
	defb 004h,0abh,004h,0c0h,004h,0c0h,004h,0d7h,004h,0d7h,004h,0e4h,004h,0e4h	; 97b0  ..............

; ----------------------------------------------------------------------
; DATOS circuito_1: Limite, vueltas, colores, horizonte y curvas
;   0x97be..0x97f0  (50 bytes)
DATA_circuito_1:
	defb 003h,003h,004h,035h,0e3h,055h,00ch,009h,001h,00ch,001h,00eh,002h,00eh,000h,040h	; 97be  ...5.U.........@
	defb 000h,018h,001h,008h,000h,018h,001h,020h,000h,081h,001h,011h,002h,083h,001h,000h	; 97ce  ....... ........
	defb 0ffh,011h,0feh,081h,0ffh,020h,000h,082h,001h,002h,00eh,003h,082h,002h,001h,010h	; 97de  ..... ..........
	defb 000h,000h	; 97ee

; ----------------------------------------------------------------------
; DATOS circuito_2: RAIN
;   0x97f0..0x9838  (72 bytes)
DATA_circuito_2:
	defb 031h,003h,004h,0ceh,0ech,0eeh,003h,00ah,005h,00fh,000h,001h,002h,00ch,001h,040h	; 97f0  1..............@
	defb 000h,082h,001h,002h,00eh,003h,082h,002h,001h,008h,000h,081h,0ffh,00bh,0feh,083h	; 9800  ................
	defb 0ffh,000h,001h,00bh,002h,081h,001h,018h,000h,081h,001h,00bh,002h,081h,001h,010h	; 9810  ................
	defb 000h,082h,0ffh,0feh,00eh,0fdh,082h,0feh,0ffh,010h,000h,081h,001h,017h,002h,081h	; 9820  ................
	defb 001h,008h,000h,018h,001h,010h,000h,000h	; 9830  ........

; ----------------------------------------------------------------------
; DATOS circuito_3: DUNE
;   0x9838..0x9876  (62 bytes)
DATA_circuito_3:
	defb 025h,003h,004h,0b5h,0ebh,055h,00ch,006h,00ah,00bh,001h,00eh,000h,006h,001h,040h	; 9838  %....U.........@
	defb 000h,018h,001h,004h,000h,081h,001h,01dh,002h,084h,001h,000h,0ffh,0feh,00eh,0fdh	; 9848  ................
	defb 082h,0feh,0ffh,020h,000h,081h,001h,017h,002h,083h,001h,000h,0ffh,011h,0feh,081h	; 9858  ... ............
	defb 0ffh,010h,000h,082h,001h,002h,00eh,003h,082h,002h,001h,010h,000h,000h	; 9868  ..............

; ----------------------------------------------------------------------
; DATOS circuito_4: COLD
;   0x9876..0x98c0  (74 bytes)
DATA_circuito_4:
	defb 057h,002h,003h,0feh,0efh,0eeh,00ch,00bh,00fh,00fh,001h,00fh,002h,00fh,000h,020h	; 9876  W.............. 
	defb 000h,018h,001h,010h,000h,082h,001h,002h,00eh,003h,082h,002h,001h,010h,000h,081h	; 9886  ................
	defb 0ffh,017h,0feh,081h,0ffh,008h,000h,018h,001h,020h,000h,018h,001h,010h,000h,081h	; 9896  ......... ......
	defb 001h,017h,002h,081h,001h,008h,000h,082h,0ffh,0feh,00eh,0fdh,082h,0feh,0ffh,008h	; 98a6  ................
	defb 000h,081h,001h,00bh,002h,081h,001h,008h,000h,000h	; 98b6  ..........

; ----------------------------------------------------------------------
; DATOS circuito_5: DUSK
;   0x98c0..0x9904  (68 bytes)
DATA_circuito_5:
	defb 018h,003h,003h,069h,0e6h,099h,003h,00bh,001h,006h,001h,006h,002h,00eh,000h,040h	; 98c0  ...i...........@
	defb 000h,03ch,001h,020h,000h,082h,0ffh,0feh,00eh,0fdh,082h,0feh,0ffh,010h,000h,081h	; 98d0  .<. ............
	defb 001h,011h,002h,081h,001h,018h,000h,081h,001h,011h,002h,083h,001h,000h,0ffh,01dh	; 98e0  ................
	defb 0feh,081h,0ffh,010h,000h,082h,001h,002h,00eh,003h,082h,002h,001h,010h,000h,018h	; 98f0  ................
	defb 001h,010h,000h,000h	; 9900

; ----------------------------------------------------------------------
; DATOS circuito_6: DARK
;   0x9904..0x993c  (56 bytes)
DATA_circuito_6:
	defb 052h,002h,003h,004h,0e0h,044h,00ch,00bh,001h,001h,002h,001h,001h,00eh,000h,038h	; 9904  R....D.........8
	defb 000h,081h,001h,017h,002h,083h,001h,000h,0ffh,017h,0feh,083h,0ffh,000h,001h,017h	; 9914  ................
	defb 002h,081h,001h,040h,000h,024h,001h,081h,000h,024h,0ffh,028h,000h,082h,001h,002h	; 9924  ...@.$...$.(....
	defb 00eh,003h,082h,002h,001h,010h,000h,000h	; 9934  ........

; ----------------------------------------------------------------------
; DATOS circuito_7: BLIN
;   0x993c..0x99c6  (138 bytes)
DATA_circuito_7:
	defb 015h,003h,003h,000h,0e0h,000h,00ch,00bh,001h,004h,002h,004h,001h,004h,002h,028h	; 993c  ...............(
	defb 000h,082h,001h,002h,006h,003h,082h,002h,001h,018h,000h,082h,001h,002h,006h,003h	; 994c  ................
	defb 082h,002h,001h,010h,000h,082h,001h,002h,006h,003h,082h,002h,001h,008h,000h,082h	; 995c  ................
	defb 001h,002h,006h,003h,082h,002h,001h,008h,000h,082h,0ffh,0feh,006h,0fdh,082h,0feh	; 996c  ................
	defb 0ffh,008h,000h,082h,0ffh,0feh,006h,0fdh,082h,0feh,0ffh,010h,000h,082h,0ffh,0feh	; 997c  ................
	defb 006h,0fdh,082h,0feh,0ffh,010h,000h,082h,001h,002h,006h,003h,082h,002h,001h,020h	; 998c  ............... 
	defb 000h,082h,001h,002h,006h,003h,082h,002h,001h,010h,000h,082h,001h,002h,006h,003h	; 999c  ................
	defb 082h,002h,001h,018h,000h,082h,0ffh,0feh,00eh,0fdh,082h,0feh,0ffh,018h,000h,082h	; 99ac  ................
	defb 001h,002h,00eh,003h,082h,002h,001h,010h,000h,000h	; 99bc  ..........

; ----------------------------------------------------------------------
; DATOS circuito_8: DAWN
;   0x99c6..0x9a1d  (87 bytes)
DATA_circuito_8:
	defb 036h,003h,003h,0c4h,0ech,044h,003h,00bh,001h,00ch,001h,00eh,002h,00eh,000h,020h	; 99c6  6....D......... 
	defb 000h,018h,001h,008h,000h,081h,001h,023h,002h,084h,001h,000h,0ffh,0feh,00eh,0fdh	; 99d6  .......#........
	defb 081h,0feh,018h,0ffh,081h,000h,018h,001h,020h,000h,018h,001h,010h,000h,082h,001h	; 99e6  ........ .......
	defb 002h,00eh,003h,082h,002h,001h,008h,000h,081h,0ffh,00bh,0feh,081h,0ffh,018h,000h	; 99f6  ................
	defb 081h,0ffh,00bh,0feh,081h,0ffh,004h,000h,081h,0ffh,017h,0feh,083h,0ffh,000h,001h	; 9a06  ................
	defb 017h,002h,019h,001h,010h,000h,000h	; 9a16

; ----------------------------------------------------------------------
; DATOS agujas_del_cuentavueltas: 29 de 32 bytes
;   0x9a1d..0x9dbd  (928 bytes)
DATA_agujas_del_cuentavueltas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a1d  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,000h,000h	; 9a2d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a3d  ................
	defb 001h,002h,002h,002h,002h,004h,004h,004h,004h,008h,008h,008h,008h,000h,000h,000h	; 9a4d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a5d  ................
	defb 001h,001h,002h,002h,004h,004h,008h,008h,008h,010h,010h,020h,020h,000h,000h,000h	; 9a6d  ...........  ...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a7d  ................
	defb 001h,001h,002h,004h,004h,008h,010h,010h,020h,040h,040h,080h,000h,000h,000h,000h	; 9a8d  ........ @@.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,002h,000h,000h,000h,000h,000h,000h	; 9a9d  ................
	defb 001h,002h,004h,008h,010h,020h,040h,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 9aad  ..... @.........
	defb 000h,000h,000h,000h,000h,001h,006h,008h,000h,000h,000h,000h,000h,000h,000h,000h	; 9abd  ................
	defb 003h,004h,018h,020h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9acd  ... ............
	defb 000h,000h,000h,001h,006h,018h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9add  ................
	defb 003h,00ch,030h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9aed  ..0.............
	defb 000h,000h,001h,01eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9afd  ................
	defb 001h,01eh,0e0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b0d  ................
	defb 03fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b1d  ?...............
	defb 0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b2d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,01eh,001h,000h,000h	; 9b3d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0e0h,01eh,001h	; 9b4d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,018h,006h,001h,000h,000h,000h	; 9b5d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,030h,00ch,003h	; 9b6d  .............0..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,008h,006h,001h,000h,000h,000h,000h,000h	; 9b7d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,020h,018h,004h,003h	; 9b8d  ............ ...
	defb 000h,000h,000h,000h,000h,000h,002h,001h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b9d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,040h,020h,010h,008h,004h,002h,001h	; 9bad  .........@ .....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bbd  ................
	defb 000h,000h,000h,000h,080h,040h,040h,020h,010h,010h,008h,004h,004h,002h,001h,001h	; 9bcd  .....@@ ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bdd  ................
	defb 000h,000h,000h,020h,020h,010h,010h,008h,008h,008h,004h,004h,002h,002h,001h,001h	; 9bed  ...  ...........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9bfd  ................
	defb 000h,000h,000h,008h,008h,008h,008h,004h,004h,004h,004h,002h,002h,002h,002h,001h	; 9c0d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c1d  ................
	defb 000h,000h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; 9c2d  ................
	defb 000h,000h,000h,010h,010h,010h,010h,020h,020h,020h,020h,040h,040h,040h,040h,080h	; 9c3d  .......    @@@@.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c4d  ................
	defb 000h,000h,000h,004h,004h,008h,008h,010h,010h,010h,020h,020h,040h,040h,080h,080h	; 9c5d  ..........  @@..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c6d  ................
	defb 000h,000h,000h,000h,001h,002h,002h,004h,008h,008h,010h,020h,020h,040h,080h,080h	; 9c7d  ...........  @..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c8d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,002h,004h,008h,010h,020h,040h,080h	; 9c9d  ............. @.
	defb 000h,000h,000h,000h,000h,000h,040h,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cad  ......@.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,004h,018h,020h,0c0h	; 9cbd  .............. .
	defb 000h,000h,000h,000h,000h,000h,000h,000h,010h,060h,080h,000h,000h,000h,000h,000h	; 9ccd  .........`......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,00ch,030h,0c0h	; 9cdd  ..............0.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,018h,060h,080h,000h,000h,000h	; 9ced  ...........`....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,007h,078h,080h	; 9cfd  ..............x.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,078h,080h,000h,000h	; 9d0d  ............x...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh	; 9d1d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0fch	; 9d2d  ................
	defb 080h,078h,007h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d3d  .x..............
	defb 000h,000h,080h,078h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d4d  ...x............
	defb 0c0h,030h,00ch,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d5d  .0..............
	defb 000h,000h,000h,080h,060h,018h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d6d  ....`...........
	defb 0c0h,020h,018h,004h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d7d  . ..............
	defb 000h,000h,000h,000h,000h,080h,060h,010h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d8d  ......`.........
	defb 080h,040h,020h,010h,008h,004h,002h,001h,000h,000h,000h,000h,000h,000h,000h,000h	; 9d9d  .@ .............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,040h,000h,000h,000h,000h,000h,000h	; 9dad  .........@......

; ----------------------------------------------------------------------
; DATOS firma_escondida: No sale en pantalla
;   0x9dbd..0x9e06  (73 bytes)
DATA_firma_escondida:
	defb 054h,05ah,052h,020h,067h,072h,061h,06eh,064h,070h,072h,069h,078h,020h,072h,069h	; 9dbd  TZR grandprix ri
	defb 064h,065h,072h,050h,052h,04fh,047h,052h,041h,04dh,04dh,045h,044h,020h,042h,059h	; 9dcd  derPROGRAMMED BY
	defb 020h,048h,02eh,04eh,049h,053h,048h,049h,04bh,041h,057h,041h,028h,043h,029h,020h	; 9ddd   H.NISHIKAWA(C) 
	defb 031h,039h,038h,036h,020h,062h,079h,020h,041h,053h,043h,049h,049h,020h,043h,04fh	; 9ded  1986 by ASCII CO
	defb 052h,050h,04fh,052h,041h,054h,049h,04fh,04eh	; 9dfd  RPORATION

; ----------------------------------------------------------------------
; DATOS circuito_9: HNKY
;   0x9e06..0x9e87  (129 bytes)
DATA_circuito_9:
	defb 030h,001h,001h,00dh,0e0h,0ddh,00ch,00ah,008h,001h,001h,001h,000h,001h,002h,010h	; 9e06  0...............
	defb 000h,018h,0ffh,083h,000h,001h,002h,006h,003h,082h,002h,001h,020h,000h,018h,001h	; 9e16  ............ ...
	defb 00ch,002h,00fh,003h,085h,002h,001h,000h,0ffh,0feh,00fh,0fdh,00bh,0feh,002h,0ffh	; 9e26  ................
	defb 028h,000h,082h,0ffh,0feh,00eh,0fdh,082h,0feh,0ffh,008h,000h,082h,001h,002h,002h	; 9e36  (...............
	defb 003h,085h,002h,001h,000h,0ffh,0feh,006h,0fdh,085h,0feh,0ffh,000h,001h,002h,003h	; 9e46  ................
	defb 003h,017h,002h,002h,001h,008h,000h,082h,001h,002h,002h,003h,085h,002h,001h,000h	; 9e56  ................
	defb 0ffh,0feh,006h,0fdh,085h,0feh,0ffh,000h,001h,002h,002h,003h,082h,002h,001h,018h	; 9e66  ................
	defb 001h,020h,000h,082h,001h,002h,00eh,003h,083h,002h,001h,000h,018h,0ffh,010h,000h	; 9e76  . ..............
	defb 000h	; 9e86

; ----------------------------------------------------------------------
; DATOS relleno: FFh y 00h
;   0x9e87..0xa0ff  (632 bytes)
DATA_relleno:
	defb 0ffh,002h,0ffh,040h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9e87  ...@............
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9e97  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9ea7  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,010h,0ffh,000h,0ffh,000h	; 9eb7  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9ec7  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9ed7  ................
	defb 0ffh,000h,0ffh,010h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9ee7  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9ef7  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9f07  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9f17  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9f27  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9f37  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9f47  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9f57  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9f67  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9f77  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9f87  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9f97  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9fa7  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 9fb7  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9fc7  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,010h	; 9fd7  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9fe7  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,087h,080h,000h,0ffh,000h,0ffh,000h	; 9ff7  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a007  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a017  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a027  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0fbh,000h	; a037  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a047  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a057  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a067  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a077  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a087  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a097  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a0a7  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a0b7  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,002h,0ffh	; a0c7  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a0d7  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a0e7  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a0f7  ........

; ----------------------------------------------------------------------
; DATOS letras: 48 de ocho bytes
;   0xa0ff..0xa27f  (384 bytes)
DATA_letras:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,030h,030h,058h,058h,0fch,08ch,08ch,000h	; a0ff  ........00XX....
	defb 0f8h,0cch,0cch,0f8h,0cch,0cch,0f8h,000h,078h,0cch,0cch,0c0h,0cch,0cch,078h,000h	; a10f  ........x.....x.
	defb 0f8h,0cch,0cch,0cch,0cch,0cch,0f8h,000h,0fch,0c0h,0c0h,0f8h,0c0h,0c0h,0fch,000h	; a11f  ................
	defb 0fch,0c0h,0c0h,0f8h,0c0h,0c0h,0c0h,000h,078h,0cch,0c0h,0fch,0cch,0cch,078h,000h	; a12f  ........x.....x.
	defb 0cch,0cch,0cch,0fch,0cch,0cch,0cch,000h,030h,030h,030h,030h,030h,030h,030h,000h	; a13f  ........0000000.
	defb 00ch,00ch,00ch,00ch,0cch,0cch,078h,000h,0c4h,0c8h,0d0h,0f0h,0f8h,0dch,0cch,000h	; a14f  ......x.........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0fch,000h,0cch,0cch,0ech,0ech,0b4h,0b4h,0b4h,000h	; a15f  ................
	defb 0c4h,0e4h,0f4h,0bch,09ch,08ch,084h,000h,078h,0cch,0cch,0cch,0cch,0cch,078h,000h	; a16f  ........x.....x.
	defb 0f8h,0cch,0cch,0f8h,0c0h,0c0h,0c0h,000h,078h,0cch,0cch,0cch,0fch,0cch,07ah,000h	; a17f  ........x.....z.
	defb 0f8h,0cch,0cch,0f8h,0cch,0cch,0cch,000h,078h,0c4h,0e0h,078h,01ch,08ch,078h,000h	; a18f  ........x..x..x.
	defb 0fch,030h,030h,030h,030h,030h,030h,000h,0cch,0cch,0cch,0cch,0cch,0cch,078h,000h	; a19f  .000000.......x.
	defb 08ch,08ch,0dch,058h,078h,030h,030h,000h,0ach,0ach,0ach,0ach,0fch,058h,058h,000h	; a1af  ...Xx00......XX.
	defb 0c4h,0e8h,070h,030h,038h,05ch,08ch,000h,0c4h,0c4h,068h,078h,030h,030h,030h,000h	; a1bf  ..p08\....hx000.
	defb 0fch,01ch,038h,070h,0e0h,0c0h,0fch,000h,00ch,018h,030h,030h,030h,018h,00ch,000h	; a1cf  ..8p......000...
	defb 0c0h,060h,030h,030h,030h,060h,0c0h,000h,000h,000h,000h,000h,000h,060h,060h,000h	; a1df  .`000`.......``.
	defb 000h,000h,000h,000h,000h,060h,020h,040h,000h,030h,030h,000h,030h,010h,020h,000h	; a1ef  .....` @.00.0. .
	defb 000h,030h,030h,000h,030h,030h,000h,000h,078h,0cch,018h,030h,000h,030h,030h,000h	; a1ff  .00.00..x..0.00.
	defb 030h,030h,030h,030h,000h,030h,030h,000h,000h,000h,000h,078h,000h,000h,000h,000h	; a20f  0000.00....x....
	defb 070h,0d8h,050h,02ch,0d8h,0d8h,06ch,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a21f  p.P,..l.........
	defb 078h,0cch,0cch,0cch,0cch,0cch,078h,000h,030h,030h,030h,030h,030h,030h,030h,000h	; a22f  x.....x.0000000.
	defb 078h,0cch,0cch,018h,060h,0c0h,0fch,000h,078h,0cch,00ch,038h,00ch,0cch,078h,000h	; a23f  x...`...x..8..x.
	defb 018h,038h,058h,0d8h,0fch,018h,018h,000h,0fch,0c0h,0c0h,0f8h,00ch,08ch,078h,000h	; a24f  .8X...........x.
	defb 078h,0cch,0c0h,0f8h,0cch,0cch,078h,000h,0fch,0cch,00ch,018h,018h,030h,030h,000h	; a25f  x.....x......00.
	defb 078h,0cch,0cch,078h,0cch,0cch,078h,000h,078h,0cch,0cch,07ch,00ch,0cch,078h,000h	; a26f  x..x..x.x..|..x.

; ----------------------------------------------------------------------
; DATOS cifras_del_marcador: Diez
;   0xa27f..0xa2cf  (80 bytes)
DATA_cifras_del_marcador:
	defb 07ch,0bah,0c6h,042h,084h,0c6h,0bah,07ch,002h,006h,006h,002h,004h,006h,006h,002h	; a27f  |..B...|........
	defb 0fch,07ah,006h,07ah,0bch,0c0h,0bch,07eh,0fch,07ah,006h,0fah,07ch,006h,07ah,0fch	; a28f  .z.z...~.z..|.z.
	defb 082h,0c6h,0c6h,0bah,07ch,006h,006h,002h,07eh,0bch,0c0h,0bch,07ah,006h,07ah,0fch	; a29f  ....|...~...z.z.
	defb 07eh,0bch,0c0h,07ch,0bah,0c6h,0bah,07ch,0fch,07ah,006h,002h,004h,006h,006h,002h	; a2af  ~..|...|.z......
	defb 07ch,0bah,0c6h,07ah,0bch,0c6h,0bah,07ch,07ch,0bah,0c6h,0bah,07ch,006h,07ah,0fch	; a2bf  |..z...||...|.z.

; ----------------------------------------------------------------------
; DATOS semaforo: 16 por 16
;   0xa2cf..0xa2ef  (32 bytes)
DATA_semaforo:
	defb 00fh,00ch,00ch,00ch,00fh,00ch,00ch,00ch,00fh,00ch,00ch,00ch,00fh,003h,003h,003h	; a2cf  ................
	defb 0e0h,060h,060h,060h,0e0h,060h,060h,060h,0e0h,060h,060h,060h,0e0h,080h,080h,080h	; a2df  .```.```.```....

; ----------------------------------------------------------------------
; DATOS arbusto_izquierdo: Cuatro tamanos
;   0xa2ef..0xa36f  (128 bytes)
DATA_arbusto_izquierdo:
	defb 0c0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2ef  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2ff  ................
	defb 060h,0f0h,0d0h,060h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a30f  `..`............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a31f  ................
	defb 03ch,06ah,05eh,0f5h,0edh,0b9h,0d3h,07eh,000h,000h,000h,000h,000h,000h,000h,000h	; a32f  <j^....~........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a33f  ................
	defb 007h,00fh,01dh,037h,03fh,06bh,07eh,05fh,0fbh,0efh,0b7h,0fdh,057h,067h,038h,00fh	; a34f  ...7?k~_....Wg8.
	defb 0c0h,070h,0f8h,0bch,0f4h,0feh,0eah,0feh,0d5h,075h,0edh,0d1h,02ah,0e2h,00ch,0f0h	; a35f  .p.......u..*...

; ----------------------------------------------------------------------
; DATOS arbusto_derecho: Cuatro tamanos
;   0xa36f..0xa3ef  (128 bytes)
DATA_arbusto_derecho:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a36f  ................
	defb 003h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a37f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a38f  ................
	defb 006h,00fh,00dh,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a39f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3af  ................
	defb 03ch,06ah,05eh,0f5h,0edh,0b9h,0d3h,07eh,000h,000h,000h,000h,000h,000h,000h,000h	; a3bf  <j^....~........
	defb 007h,00fh,01dh,037h,03fh,06bh,07eh,05fh,0fbh,0efh,0b7h,0fdh,057h,067h,038h,00fh	; a3cf  ...7?k~_....Wg8.
	defb 0c0h,070h,0f8h,0bch,0f4h,0feh,0eah,0feh,0d5h,075h,0edh,0d1h,02ah,0e2h,00ch,0f0h	; a3df  .p.......u..*...

; ----------------------------------------------------------------------
; DATOS flecha_izquierda: Cuatro tamanos
;   0xa3ef..0xa46f  (128 bytes)
DATA_flecha_izquierda:
	defb 0c0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3ef  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3ff  ................
	defb 0f0h,090h,0d0h,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a40f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a41f  ................
	defb 0ffh,0efh,0cfh,083h,0c9h,0e9h,0f9h,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; a42f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a43f  ................
	defb 0ffh,0ffh,0fdh,0f9h,0f1h,0e0h,0c0h,0e0h,0f1h,0f9h,0fdh,0ffh,0ffh,0ffh,0ffh,0ffh	; a44f  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,01fh,00fh,007h,087h,087h,087h,087h,087h,0ffh,0ffh,0ffh	; a45f  ................

; ----------------------------------------------------------------------
; DATOS flecha_derecha: Cuatro tamanos
;   0xa46f..0xa4ef  (128 bytes)
DATA_flecha_derecha:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a46f  ................
	defb 003h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a47f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a48f  ................
	defb 00fh,009h,00bh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a49f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4af  ................
	defb 0ffh,0f7h,0f3h,0c1h,093h,097h,09fh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; a4bf  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0f8h,0f0h,0e0h,0e1h,0e1h,0e1h,0e1h,0e1h,0ffh,0ffh,0ffh	; a4cf  ................
	defb 0ffh,0ffh,0bfh,09fh,08fh,007h,003h,007h,08fh,09fh,0bfh,0ffh,0ffh,0ffh,0ffh,0ffh	; a4df  ................

; ----------------------------------------------------------------------
; DATOS mancha_de_aceite: Cuatro tamanos
;   0xa4ef..0xa56f  (128 bytes)
DATA_mancha_de_aceite:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; a4ef  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h	; a4ff  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,000h	; a50f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h	; a51f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,007h,00fh,007h,000h	; a52f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0e0h,0f0h,0e0h	; a53f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,01ch,07fh,0ffh,0ffh,07fh,01fh,000h,000h	; a54f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f8h,0feh,0ffh,0ffh,0feh,038h	; a55f  ...............8

; ----------------------------------------------------------------------
; DATOS montana: Siete inclinaciones
;   0xa56f..0xa64f  (224 bytes)
DATA_montana:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,03fh,00fh,003h,000h,000h,000h,000h	; a56f  .........?......
	defb 000h,000h,000h,000h,000h,000h,000h,038h,0e8h,0c4h,094h,054h,04ah,01ah,00ah,001h	; a57f  .......8...TJ...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,007h,01fh,07fh,00fh,000h,000h	; a58f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,060h,0d0h,0d0h,0a8h,054h,054h,05ah,005h	; a59f  ........`...TTZ.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,007h,00fh,01fh,07fh,000h	; a5af  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0a0h,090h,0a8h,054h,04ah,055h,017h	; a5bf  ............TJU.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,007h,00eh,01eh,03dh,0fdh	; a5cf  ..............=.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,040h,020h,090h,0a8h,054h,05bh	; a5df  ..........@ ..T[
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,006h,00eh,01dh,03dh,07ch,0fah,0fah	; a5ef  ............=|..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,040h,020h,050h,0a8h,0b6h,000h	; a5ff  ..........@ P...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,006h,00dh,00ch,01eh,03dh,03ah,07ah,0e0h	; a60f  ............=:z.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,060h,098h,066h,0b0h,000h,000h	; a61f  ..........`.f...
	defb 000h,000h,000h,000h,000h,000h,000h,01ch,013h,035h,03ah,03ah,075h,074h,070h,0c0h	; a62f  .........5::utp.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,03ch,0e0h,040h,000h,000h,000h,000h	; a63f  .........<.@....

; ----------------------------------------------------------------------
; DATOS ciudad: Siete inclinaciones
;   0xa64f..0xa72f  (224 bytes)
DATA_ciudad:
	defb 000h,000h,000h,020h,038h,07eh,07fh,0ffh,0ffh,0feh,03eh,00dh,003h,000h,000h,000h	; a64f  ... 8~....>.....
	defb 000h,008h,00eh,01eh,01ch,03ch,0b8h,078h,076h,0f7h,0efh,0efh,0deh,0deh,03ch,00ch	; a65f  .....<.xv.....<.
	defb 000h,000h,000h,000h,000h,000h,000h,070h,07eh,0feh,0feh,0fdh,0fdh,01fh,001h,000h	; a66f  .......p~.......
	defb 000h,000h,000h,070h,070h,070h,070h,0e0h,0efh,0efh,0efh,0cfh,0deh,0deh,0feh,01eh	; a67f  ...pppp.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0feh,0feh,0feh,0feh,0feh,0ffh,000h	; a68f  ................
	defb 000h,000h,000h,0e0h,0e0h,0e0h,0e0h,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0ffh	; a69f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0feh,0feh,0feh,0feh,0feh,0ffh	; a6af  ................
	defb 000h,000h,000h,0e0h,0e0h,0e0h,0e0h,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0ffh	; a6bf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0feh,0feh,0feh,0feh,0feh,0ffh	; a6cf  ................
	defb 000h,000h,0e0h,0e0h,0e0h,0e0h,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0ffh,000h	; a6df  ................
	defb 000h,000h,003h,003h,003h,003h,001h,001h,001h,01dh,0fch,0feh,0feh,0feh,07fh,070h	; a6ef  ...............p
	defb 000h,000h,080h,080h,080h,09eh,0deh,0deh,0deh,0cfh,0efh,0efh,0efh,0f0h,000h,000h	; a6ff  ................
	defb 006h,00eh,007h,007h,003h,003h,001h,005h,01eh,07eh,0ffh,0ffh,07fh,07fh,03ch,030h	; a70f  .........~....<0
	defb 000h,000h,018h,078h,0bch,0bch,0deh,0deh,0efh,0efh,07ch,070h,0c0h,000h,000h,000h	; a71f  ...x......|p....

; ----------------------------------------------------------------------
; DATOS nube: 16 por 16
;   0xa72f..0xa74f  (32 bytes)
DATA_nube:
	defb 000h,000h,000h,000h,001h,003h,02ch,077h,0deh,0ebh,0beh,05ah,04ch,031h,00eh,000h	; a72f  ......,w...ZL1..
	defb 000h,000h,000h,070h,0f8h,068h,0b4h,0ech,0f6h,0bdh,0edh,07dh,011h,0c6h,038h,000h	; a73f  ...p.h.....}..8.

; ----------------------------------------------------------------------
; DATOS rival_lejisimos: Cinco inclinaciones
;   0xa74f..0xa7ef  (160 bytes)
DATA_rival_lejisimos:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,003h,001h	; a74f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h	; a75f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,003h,001h,001h	; a76f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h	; a77f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,003h,003h,001h	; a78f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h,000h	; a79f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h	; a7af  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0c0h,080h,080h	; a7bf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h	; a7cf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0c0h,080h	; a7df  ................

; ----------------------------------------------------------------------
; DATOS rival_lejos: Dos tamanos por cinco inclinaciones, a dos colores
;   0xa7ef..0xaa6f  (640 bytes)
DATA_rival_lejos:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,00ch,00fh,00dh,00bh,00fh,003h,003h	; a7ef  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,080h,0c0h	; a7ff  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,00ch,00fh,00fh,00fh,00fh,003h,003h	; a80f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,080h,0c0h	; a81f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,006h,007h,004h,005h,007h,002h,003h,000h	; a82f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h,0c0h,080h,0c0h,0c0h	; a83f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,006h,007h,007h,007h,007h,003h,003h,000h	; a84f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h,0c0h,080h,0c0h,0c0h	; a85f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,003h,004h,006h,003h,005h,007h,003h,001h	; a86f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,040h,0c0h,080h,040h,0c0h,080h,000h	; a87f  .........@..@...
	defb 000h,000h,000h,000h,000h,000h,000h,001h,003h,007h,007h,003h,007h,007h,003h,001h	; a88f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0c0h,080h,0c0h,0c0h,080h,000h	; a89f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,003h,001h,003h,003h	; a8af  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,060h,0e0h,020h,0a0h,0e0h,040h,0c0h,000h	; a8bf  ........`. ..@..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,003h,001h,003h,003h	; a8cf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,060h,0e0h,0e0h,0e0h,0e0h,0c0h,0c0h,000h	; a8df  ........`.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,001h,003h	; a8ef  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,030h,0f0h,0b0h,0d0h,0f0h,0c0h,0c0h	; a8ff  .........0......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,001h,003h	; a90f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,030h,0f0h,0f0h,0f0h,0f0h,0c0h,0c0h	; a91f  .........0......
	defb 000h,000h,000h,000h,000h,000h,018h,01fh,019h,012h,015h,013h,00dh,002h,003h,003h	; a92f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,0c0h,0c0h,0f0h,0e0h,0f0h,060h	; a93f  ...............`
	defb 000h,000h,000h,000h,000h,000h,018h,01fh,01fh,01fh,01fh,01fh,00fh,003h,003h,003h	; a94f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,0c0h,0c0h,0f0h,0e0h,0f0h,060h	; a95f  ...............`
	defb 000h,000h,000h,000h,006h,00fh,004h,00ah,009h,007h,005h,005h,004h,003h,000h,000h	; a96f  ................
	defb 000h,000h,000h,000h,000h,080h,040h,0c0h,040h,0e0h,0a0h,0e0h,0c0h,0e0h,060h,060h	; a97f  ......@.@.....``
	defb 000h,000h,000h,000h,006h,00fh,007h,00fh,00fh,007h,007h,007h,007h,003h,000h,000h	; a98f  ................
	defb 000h,000h,000h,000h,000h,080h,0c0h,0c0h,0c0h,0e0h,0e0h,0e0h,0c0h,0e0h,060h,060h	; a99f  ..............``
	defb 000h,000h,001h,003h,004h,006h,005h,006h,009h,00bh,005h,007h,003h,001h,001h,001h	; a9af  ................
	defb 000h,000h,080h,0c0h,020h,060h,0a0h,060h,090h,0d0h,0a0h,0e0h,0c0h,080h,080h,080h	; a9bf  .... `.`........
	defb 000h,000h,001h,003h,007h,007h,007h,007h,00fh,00fh,007h,007h,003h,001h,001h,001h	; a9cf  ................
	defb 000h,000h,080h,0c0h,0e0h,0e0h,0e0h,0e0h,0f0h,0f0h,0e0h,0e0h,0c0h,080h,080h,080h	; a9df  ................
	defb 000h,000h,000h,000h,000h,001h,002h,003h,002h,007h,005h,007h,003h,007h,006h,006h	; a9ef  ................
	defb 000h,000h,000h,000h,060h,0f0h,020h,050h,090h,0e0h,0a0h,0a0h,020h,0c0h,000h,000h	; a9ff  ....`. P.... ...
	defb 000h,000h,000h,000h,000h,001h,003h,003h,003h,007h,007h,007h,003h,007h,006h,006h	; aa0f  ................
	defb 000h,000h,000h,000h,060h,0f0h,0e0h,0f0h,0f0h,0e0h,0e0h,0e0h,0e0h,0c0h,000h,000h	; aa1f  ....`...........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,003h,003h,00fh,007h,00fh,005h	; aa2f  ................
	defb 000h,000h,000h,000h,000h,000h,018h,0f8h,098h,048h,0a8h,0c8h,0b0h,060h,0a0h,060h	; aa3f  .........H...`.`
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,003h,003h,00fh,007h,00fh,005h	; aa4f  ................
	defb 000h,000h,000h,000h,000h,000h,018h,0f8h,0f8h,0f8h,0f8h,0f8h,0f0h,0e0h,0e0h,060h	; aa5f  ...............`

; ----------------------------------------------------------------------
; DATOS rival_cerca: Cinco inclinaciones de cuatro sprites
;   0xaa6f..0xacef  (640 bytes)
DATA_rival_cerca:
	defb 000h,018h,02fh,038h,022h,040h,051h,052h,02ah,01fh,006h,007h,005h,005h,004h,003h	; aa6f  ../8"@QR*.......
	defb 000h,000h,000h,080h,080h,040h,0e0h,050h,098h,068h,0feh,07ch,0bch,07eh,0efh,026h	; aa7f  .....@.P.h.|.~.&
	defb 000h,018h,03fh,03fh,03fh,07fh,07fh,07fh,03fh,01fh,007h,007h,007h,007h,007h,003h	; aa8f  ..???...?.......
	defb 000h,000h,000h,080h,080h,0c0h,0e0h,0f0h,0f8h,0f8h,0feh,0fch,0fch,0feh,0efh,026h	; aa9f  ...............&
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aaaf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aabf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aacf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aadf  ................
	defb 01dh,020h,021h,029h,016h,009h,016h,011h,015h,013h,00ah,007h,002h,000h,000h,000h	; aaef  . !)............
	defb 080h,040h,040h,0c0h,040h,0a0h,020h,0d0h,0d0h,0e0h,0f0h,0e0h,0e0h,0f0h,070h,060h	; aaff  .@@.@. .......p`
	defb 01fh,03fh,03fh,03fh,01fh,00fh,01fh,01fh,01fh,01fh,00fh,007h,002h,000h,000h,000h	; ab0f  .???............
	defb 080h,0c0h,0c0h,0c0h,0c0h,0e0h,0e0h,0f0h,0f0h,0e0h,0f0h,0e0h,0e0h,0f0h,070h,060h	; ab1f  ..............p`
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00ch,012h	; ab2f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab3f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00ch,01eh	; ab4f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab5f  ................
	defb 011h,015h,00bh,00ch,00ah,015h,013h,02bh,03bh,01bh,00fh,00fh,003h,003h,003h,001h	; ab6f  .......+;.......
	defb 010h,050h,0a0h,060h,0a0h,050h,090h,0a8h,0b8h,0b0h,0e0h,0e0h,080h,080h,080h,000h	; ab7f  .P.`.P..........
	defb 01fh,01fh,00fh,00fh,00fh,01fh,01fh,03fh,03fh,01fh,00fh,00fh,003h,003h,003h,001h	; ab8f  .......??.......
	defb 0f0h,0f0h,0e0h,0e0h,0e0h,0f0h,0f0h,0f8h,0f8h,0f0h,0e0h,0e0h,080h,080h,080h,000h	; ab9f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,002h,007h,00ah	; abaf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,0c0h,0a0h	; abbf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,003h,007h,00fh	; abcf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,0c0h,0e0h	; abdf  ................
	defb 001h,002h,002h,003h,002h,005h,004h,00bh,00bh,007h,00fh,007h,007h,00fh,00eh,006h	; abef  ................
	defb 0b8h,004h,084h,094h,068h,090h,068h,088h,0a8h,0c8h,050h,0e0h,040h,000h,000h,000h	; abff  ....h.h...P.@...
	defb 001h,003h,003h,003h,003h,007h,007h,00fh,00fh,007h,00fh,007h,007h,00fh,00eh,006h	; ac0f  ................
	defb 0f8h,0fch,0fch,0fch,0f8h,0f0h,0f8h,0f8h,0f8h,0f8h,0f0h,0e0h,040h,000h,000h,000h	; ac1f  ............@...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac2f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,030h,048h	; ac3f  ..............0H
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac4f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,030h,078h	; ac5f  ..............0x
	defb 000h,000h,000h,001h,001h,002h,007h,00ah,019h,016h,07fh,03eh,03dh,07eh,0f7h,064h	; ac6f  ...........>=~.d
	defb 000h,018h,0f4h,01ch,044h,002h,08ah,04ah,034h,0f8h,060h,0e0h,0a0h,0a0h,020h,0c0h	; ac7f  ....D..J4.`... .
	defb 000h,000h,000h,001h,001h,003h,007h,00fh,01fh,01fh,07fh,03fh,03fh,07fh,0f7h,064h	; ac8f  ...........??..d
	defb 000h,018h,0fch,0fch,0fch,0feh,0feh,0feh,0fch,0f8h,0e0h,0e0h,0e0h,0e0h,0e0h,0c0h	; ac9f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acaf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acbf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; accf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acdf  ................

; ----------------------------------------------------------------------
; DATOS rival_muy_cerca: Cinco inclinaciones de cuatro sprites
;   0xacef..0xaf6f  (640 bytes)
DATA_rival_muy_cerca:
	defb 03fh,022h,059h,0a4h,0abh,097h,04fh,02fh,097h,09bh,095h,09fh,0bfh,0fdh,070h,000h	; acef  ?"Y...O/......p.
	defb 000h,0c0h,020h,0a0h,050h,0b8h,0d0h,0f8h,0f0h,0f8h,0fch,0feh,07fh,0bfh,09fh,00eh	; acff  .. .P...........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fch,070h,000h	; ad0f  ..............p.
	defb 000h,0c0h,0e0h,0e0h,0f0h,0f8h,0f0h,0f8h,0f0h,0f8h,0fch,0feh,07fh,0bfh,01fh,00eh	; ad1f  ................
	defb 000h,000h,000h,007h,008h,008h,00bh,00eh,00ch,01fh,010h,018h,01ch,00eh,006h,003h	; ad2f  ................
	defb 000h,000h,000h,000h,080h,0f0h,09ch,0ach,0bfh,0a2h,059h,0a4h,0abh,097h,04fh,02fh	; ad3f  ..........Y...O/
	defb 000h,000h,000h,007h,00fh,00fh,00fh,00fh,00fh,01fh,01fh,01fh,01fh,00fh,007h,003h	; ad4f  ................
	defb 000h,000h,000h,000h,080h,0f0h,0fch,0fch,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad5f  ................
	defb 06ah,029h,028h,04dh,04dh,04dh,04eh,03eh,01fh,007h,001h,001h,000h,000h,000h,000h	; ad6f  j)(MMMN>........
	defb 06ah,08ah,076h,0f6h,0fah,0fah,0fbh,0ffh,0fch,0fch,0feh,0beh,03eh,03fh,01fh,01eh	; ad7f  j.v.........>?..
	defb 07fh,03fh,03fh,07fh,07fh,07fh,07fh,03fh,01fh,007h,001h,001h,000h,000h,000h,000h	; ad8f  .??....?........
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0ffh,0ffh,0fch,0fch,0feh,03eh,03eh,03fh,01fh,01eh	; ad9f  ...........>>?..
	defb 000h,000h,000h,000h,000h,000h,00eh,011h,011h,03fh,051h,0cah,0c6h,0c3h,0ech,06ah	; adaf  .........?Q....j
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,060h,030h,0f0h,030h,0dch,016h	; adbf  ..........`0.0..
	defb 000h,000h,000h,000h,000h,000h,00eh,01fh,01fh,03fh,07fh,0ffh,0ffh,0ffh,0ffh,07fh	; adcf  .........?......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0e0h,0f0h,0f0h,0f0h,0fch,0feh	; addf  ................
	defb 0a8h,0a3h,0a7h,0e7h,077h,077h,037h,037h,01fh,01fh,037h,007h,007h,007h,007h,003h	; adef  ....ww77..7.....
	defb 02ah,08ah,0cah,0ceh,0dch,0dch,0d8h,0d8h,0f0h,0f0h,0d8h,0c0h,0c0h,0c0h,0c0h,080h	; adff  *...............
	defb 0ffh,0ffh,0ffh,0ffh,07fh,07fh,03fh,03fh,01fh,01fh,037h,007h,007h,007h,007h,003h	; ae0f  ......??..7.....
	defb 0feh,0feh,0feh,0feh,0fch,0fch,0f8h,0f8h,0f0h,0f0h,0d8h,0c0h,0c0h,0c0h,0c0h,080h	; ae1f  ................
	defb 000h,000h,000h,000h,003h,004h,004h,00fh,014h,032h,031h,067h,068h,02ah,050h,057h	; ae2f  .........21gh*PW
	defb 000h,000h,000h,000h,080h,040h,040h,0e0h,050h,098h,018h,0cch,02ch,0a8h,014h,0d4h	; ae3f  .....@@.P...,...
	defb 000h,000h,000h,000h,003h,007h,007h,00fh,01fh,03fh,03fh,07fh,07fh,03fh,07fh,07fh	; ae4f  .........??..?..
	defb 000h,000h,000h,000h,080h,0c0h,0c0h,0e0h,0f0h,0f8h,0f8h,0fch,0fch,0f8h,0fch,0fch	; ae5f  ................
	defb 056h,051h,06eh,06fh,05fh,05fh,0dfh,0ffh,03fh,03fh,07fh,07dh,07ch,0fch,0f8h,078h	; ae6f  VQno__..??.}|..x
	defb 056h,094h,014h,0b2h,0b2h,0b2h,072h,07ch,0f8h,0e0h,080h,080h,000h,000h,000h,000h	; ae7f  V.....r|........
	defb 07fh,07fh,07fh,07fh,07fh,07fh,0ffh,0ffh,03fh,03fh,07fh,07ch,07ch,0fch,0f8h,078h	; ae8f  ........??.||..x
	defb 0feh,0fch,0fch,0feh,0feh,0feh,0feh,0fch,0f8h,0e0h,080h,080h,000h,000h,000h,000h	; ae9f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,006h,00ch,00fh,00ch,03bh,068h	; aeaf  ..............;h
	defb 000h,000h,000h,000h,000h,000h,070h,088h,088h,0fch,08ah,053h,063h,0c3h,037h,056h	; aebf  ......p....Sc.7V
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,007h,00fh,00fh,00fh,03fh,07fh	; aecf  ..............?.
	defb 000h,000h,000h,000h,000h,000h,070h,0f8h,0f8h,0fch,0feh,0ffh,0ffh,0ffh,0ffh,0feh	; aedf  ......p.........
	defb 000h,003h,004h,005h,00ah,01dh,00bh,01fh,00fh,01fh,03fh,07fh,0feh,0fdh,0f9h,070h	; aeef  ..........?....p
	defb 0fch,044h,09ah,025h,0d5h,0e9h,0f2h,0f4h,0e9h,0d9h,0a9h,0f9h,0fdh,0bfh,00eh,000h	; aeff  .D.%............
	defb 000h,003h,007h,007h,00fh,01fh,00fh,01fh,00fh,01fh,03fh,07fh,0feh,0fdh,0f8h,070h	; af0f  ..........?....p
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,03fh,00eh,000h	; af1f  .............?..
	defb 000h,000h,000h,000h,001h,00fh,039h,035h,0fdh,045h,09ah,025h,0d5h,0e9h,0f2h,0f4h	; af2f  ......95.E.%....
	defb 000h,000h,000h,0e0h,010h,010h,0d0h,070h,030h,0f8h,008h,018h,038h,070h,060h,0c0h	; af3f  .......p0...8p`.
	defb 000h,000h,000h,000h,001h,00fh,03fh,03fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af4f  ......??........
	defb 000h,000h,000h,0e0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f8h,0f8h,0f8h,0f8h,0f0h,0e0h,0c0h	; af5f  ................

; ----------------------------------------------------------------------
; DATOS manillar: Dibujos, apretados
;   0xaf6f..0xb52a  (1467 bytes)
DATA_manillar:
	defb 082h,000h,0ffh,01ah,0f0h,082h,0ffh,000h,002h,0ffh,002h,080h,002h,07fh,016h,080h	; af6f  ................
	defb 003h,07fh,081h,080h,002h,0ffh,082h,000h,0ffh,01ah,0f0h,082h,0ffh,000h,006h,0ffh	; af7f  ................
	defb 002h,000h,006h,030h,081h,03eh,00dh,000h,006h,0ffh,082h,000h,0ffh,004h,000h,081h	; af8f  ...0.>..........
	defb 007h,006h,001h,00fh,000h,082h,0ffh,000h,006h,0ffh,002h,000h,002h,018h,002h,02ch	; af9f  ...............,
	defb 081h,07eh,002h,046h,00dh,000h,002h,0ffh,081h,0fch,002h,0f3h,083h,0cch,000h,0ffh	; afaf  .~.F............
	defb 004h,000h,081h,0e3h,006h,083h,00fh,000h,082h,0ffh,000h,006h,0ffh,002h,000h,081h	; afbf  ................
	defb 03ch,002h,036h,081h,03ch,003h,030h,00bh,000h,08ah,003h,00ch,033h,0cch,030h,0c3h	; afcf  <.6.<.0.....3.0.
	defb 00ch,010h,000h,0ffh,004h,000h,085h,018h,01ch,01eh,017h,012h,002h,010h,00fh,000h	; afdf  ................
	defb 082h,0ffh,000h,006h,0ffh,010h,000h,08eh,003h,00ch,033h,0cch,030h,0c3h,00ch,030h	; afef  ..........3.0..0
	defb 0c0h,000h,003h,00ch,000h,0ffh,004h,000h,083h,023h,063h,0e3h,004h,063h,00fh,000h	; afff  .........#c..c..
	defb 088h,0ffh,000h,0fch,0f8h,0f0h,0e0h,0c0h,080h,007h,000h,097h,001h,007h,01fh,023h	; b00f  ...............#
	defb 021h,020h,02ch,032h,0cfh,031h,0c3h,00ch,030h,0c0h,000h,003h,00ch,030h,0c0h,000h	; b01f  ! ,2.1..0....0..
	defb 003h,000h,0ffh,004h,000h,081h,0e0h,002h,000h,081h,0c0h,002h,000h,081h,0e0h,012h	; b02f  ................
	defb 000h,008h,001h,084h,000h,004h,01ch,078h,003h,0f8h,002h,0fch,087h,0fah,07ah,079h	; b03f  .......x......zy
	defb 039h,01ch,09ch,08eh,002h,04fh,081h,0e7h,002h,027h,086h,013h,033h,0d3h,013h,000h	; b04f  9....O...'..3...
	defb 0ffh,00ch,00fh,082h,00ch,008h,004h,000h,08eh,001h,002h,004h,008h,012h,021h,042h	; b05f  ..............!B
	defb 04eh,09ch,0bch,0b8h,078h,070h,0f0h,002h,0f8h,002h,0f4h,002h,0fah,086h,0fdh,0bdh	; b06f  N...xp..........
	defb 09fh,08fh,097h,09bh,002h,098h,002h,058h,090h,028h,010h,088h,046h,021h,010h,088h	; b07f  .......X.(..F!..
	defb 0c4h,0e2h,0f1h,0f8h,0fch,0feh,0ffh,000h,0ffh,007h,00fh,084h,0feh,0f8h,0e0h,080h	; b08f  ................
	defb 004h,000h,083h,007h,038h,0c0h,005h,000h,081h,0ffh,004h,000h,087h,020h,040h,0c0h	; b09f  ....8........ @.
	defb 080h,0c0h,040h,020h,003h,000h,081h,0ffh,003h,000h,084h,03fh,00fh,0fch,03eh,006h	; b0af  ..@ .......?..>.
	defb 000h,082h,081h,07eh,004h,000h,084h,080h,040h,020h,010h,006h,07fh,082h,07ch,060h	; b0bf  ...~....@ ....|`
	defb 007h,000h,085h,07fh,007h,0f8h,007h,000h,003h,030h,002h,000h,089h,080h,040h,060h	; b0cf  .........0....@`
	defb 030h,038h,01ch,01eh,00eh,00fh,002h,01fh,002h,02fh,002h,05fh,002h,0bfh,086h,0fdh	; b0df  08......./._....
	defb 0f9h,0f1h,0e9h,099h,019h,002h,01ah,085h,014h,008h,010h,060h,080h,004h,000h,083h	; b0ef  ...........`....
	defb 003h,002h,003h,002h,002h,004h,0ffh,082h,0f0h,080h,009h,000h,081h,081h,002h,0ffh	; b0ff  ................
	defb 088h,03fh,0cfh,027h,013h,009h,014h,002h,061h,002h,060h,005h,000h,003h,05bh,004h	; b10f  .?.'....a.`...[.
	defb 080h,003h,000h,086h,080h,040h,020h,018h,004h,003h,00ah,000h,085h,0deh,050h,0deh	; b11f  .....@ .......P.
	defb 042h,05eh,002h,0ffh,081h,0f8h,008h,000h,08dh,001h,007h,01fh,03fh,0ffh,0e3h,0ddh	; b12f  B^..........?...
	defb 0b6h,0a2h,0b6h,0ddh,0e3h,0ffh,002h,07fh,002h,0bfh,003h,05fh,003h,02fh,081h,06fh	; b13f  ..........._./.o
	defb 005h,02fh,003h,05fh,002h,0afh,003h,04fh,086h,01fh,09fh,07fh,01fh,00fh,003h,005h	; b14f  ./._...O........
	defb 000h,081h,0f5h,003h,085h,083h,0f5h,0ffh,0e0h,004h,000h,088h,001h,007h,00fh,03fh	; b15f  ...............?
	defb 07fh,0ffh,0feh,0fdh,002h,0fah,002h,0f4h,002h,0e8h,083h,0d0h,0d6h,0d1h,004h,0a0h	; b16f  ................
	defb 005h,040h,081h,05eh,004h,040h,004h,020h,083h,010h,011h,096h,002h,088h,082h,084h	; b17f  .@.^.@. ........
	defb 0c4h,002h,0c2h,082h,0e1h,0e0h,002h,0f0h,084h,0f8h,03ch,00eh,003h,006h,000h,081h	; b18f  ..........<.....
	defb 0f0h,002h,000h,08ch,007h,01fh,07eh,0f9h,0f6h,0e8h,0d0h,0a0h,040h,088h,004h,002h	; b19f  ......~.....@...
	defb 003h,001h,082h,000h,001h,002h,000h,085h,0b8h,028h,038h,028h,038h,003h,000h,083h	; b1af  .........(8(8...
	defb 0e0h,0a0h,021h,002h,020h,003h,000h,085h,038h,020h,038h,028h,0b8h,002h,000h,003h	; b1bf  ..!. ...8 8(....
	defb 001h,08eh,000h,001h,004h,088h,050h,020h,010h,008h,006h,001h,0c0h,030h,00eh,001h	; b1cf  ......P .....0..
	defb 003h,000h,087h,007h,0fch,0e3h,09ch,060h,088h,008h,002h,004h,081h,000h,004h,005h	; b1df  .......`........
	defb 08fh,0c5h,040h,0c0h,040h,0c0h,000h,008h,004h,002h,001h,000h,0c0h,030h,00ch,003h	; b1ef  ..@.@........0..
	defb 002h,000h,081h,0feh,002h,000h,08fh,003h,00ch,030h,0c0h,001h,002h,004h,008h,010h	; b1ff  .........0......
	defb 000h,0c0h,000h,0c0h,040h,0c0h,002h,002h,081h,003h,002h,000h,002h,004h,086h,088h	; b20f  ....@...........
	defb 068h,01ch,003h,0e0h,01fh,002h,000h,083h,0ffh,03fh,0c0h,004h,001h,081h,000h,002h	; b21f  h........?......
	defb 002h,081h,0c2h,002h,042h,083h,040h,0c0h,001h,002h,041h,002h,021h,002h,011h,084h	; b22f  ....B.@...A.!...
	defb 009h,008h,080h,040h,00bh,000h,084h,080h,000h,010h,011h,002h,021h,002h,041h,002h	; b23f  ...@........!.A.
	defb 081h,089h,001h,000h,080h,083h,080h,083h,080h,003h,000h,003h,001h,088h,0c1h,03fh	; b24f  ...............?
	defb 000h,0ffh,000h,0ffh,0fch,003h,005h,000h,002h,080h,083h,085h,084h,085h,002h,005h	; b25f  ................
	defb 081h,000h,002h,004h,002h,008h,002h,010h,084h,020h,021h,002h,004h,014h,000h,084h	; b26f  ......... !.....
	defb 005h,002h,005h,000h,005h,080h,004h,000h,08ch,003h,0fch,000h,0ffh,000h,0e0h,03fh	; b27f  ...............?
	defb 0c7h,039h,006h,021h,020h,002h,040h,08eh,000h,0c0h,040h,0c0h,000h,0cbh,008h,00bh	; b28f  .9.! .@...@.....
	defb 008h,00bh,000h,020h,040h,080h,002h,000h,084h,003h,00eh,03eh,0ffh,002h,07fh,081h	; b29f  ... @......>....
	defb 000h,002h,07fh,084h,0ffh,03eh,00eh,003h,008h,000h,003h,05bh,084h,000h,0dah,09bh	; b2af  .....>.....[....
	defb 093h,003h,000h,088h,001h,006h,038h,0c0h,007h,0f8h,000h,00fh,002h,000h,08ch,0e0h	; b2bf  ......8.........
	defb 0f8h,07eh,09fh,06fh,017h,00bh,005h,002h,011h,020h,040h,005h,080h,002h,000h,083h	; b2cf  .~.o..... @.....
	defb 055h,054h,05ch,002h,044h,003h,000h,085h,017h,014h,097h,011h,017h,003h,000h,085h	; b2df  UT\.D...........
	defb 05ch,050h,05ch,054h,05dh,004h,000h,003h,060h,08ch,000h,081h,082h,084h,008h,010h	; b2ef  \P\T]...`.......
	defb 060h,080h,003h,00ch,070h,080h,002h,000h,082h,0ffh,007h,004h,000h,088h,080h,0e0h	; b2ff  `...p...........
	defb 0f0h,0fch,0feh,0ffh,07fh,0bfh,002h,05fh,002h,02fh,085h,017h,016h,00ah,06ah,08bh	; b30f  ......._./....j.
	defb 004h,005h,005h,002h,081h,07ah,004h,002h,004h,004h,083h,008h,088h,069h,002h,011h	; b31f  .....z.......i..
	defb 082h,021h,023h,002h,043h,082h,087h,007h,002h,00fh,084h,01fh,03ch,070h,0c0h,006h	; b32f  .!#.C.......<p..
	defb 000h,002h,0ffh,081h,01fh,009h,000h,08ch,080h,0c0h,0e0h,0f0h,0f8h,08ch,076h,0dbh	; b33f  ..............v.
	defb 08bh,0dbh,077h,08fh,011h,0ffh,087h,0f1h,0eeh,0dbh,0d1h,0dbh,0eeh,0f1h,002h,0ffh	; b34f  ..w.............
	defb 084h,0feh,0f8h,0f0h,0c0h,005h,000h,002h,085h,083h,0fdh,084h,085h,004h,0ffh,082h	; b35f  ................
	defb 00fh,001h,00fh,000h,081h,080h,002h,0c0h,002h,0e0h,003h,0f0h,003h,0f8h,004h,0fch	; b36f  ................
	defb 007h,0feh,086h,07fh,07eh,07ch,0f8h,0e0h,0c0h,00ah,000h,085h,0f7h,004h,0f7h,014h	; b37f  ....~|..........
	defb 0f4h,006h,0feh,082h,03eh,006h,011h,000h,089h,001h,002h,00eh,01ch,03ch,038h,078h	; b38f  ....>........<8x
	defb 070h,0f0h,002h,0f8h,002h,0f4h,002h,0fah,086h,0fdh,0bdh,09fh,08fh,097h,09bh,002h	; b39f  p...............
	defb 098h,002h,058h,085h,028h,010h,008h,006h,001h,004h,000h,083h,0c0h,040h,0c0h,003h	; b3af  ..X.(........@..
	defb 000h,081h,0ffh,007h,0f0h,084h,07fh,01fh,007h,001h,00ch,000h,081h,0ffh,004h,000h	; b3bf  ................
	defb 087h,004h,002h,0c0h,080h,0c0h,040h,020h,003h,000h,081h,0ffh,003h,000h,084h,03fh	; b3cf  ......@ .......?
	defb 00fh,0fch,03eh,006h,000h,082h,081h,07eh,004h,000h,086h,001h,002h,004h,008h,000h	; b3df  ..>....~........
	defb 0ffh,00ch,0f0h,082h,030h,010h,009h,000h,087h,080h,040h,070h,038h,03ch,01ch,01eh	; b3ef  ....0.....@p8<..
	defb 002h,00fh,002h,01fh,002h,02fh,002h,05fh,088h,0bfh,0bdh,0fdh,0f9h,0f1h,0e9h,099h	; b3ff  ...../._........
	defb 019h,002h,01ah,090h,014h,008h,011h,062h,084h,008h,011h,023h,047h,08fh,01fh,03fh	; b40f  .......b...#G..?
	defb 07fh,0ffh,000h,0ffh,004h,000h,087h,038h,064h,070h,038h,01ch,04ch,038h,01bh,000h	; b41f  .......8dp8.L8..
	defb 083h,020h,038h,01eh,003h,01fh,002h,03fh,087h,05fh,05eh,09eh,09ch,038h,039h,071h	; b42f  . 8....?._^..89q
	defb 002h,0f2h,081h,0e7h,002h,0e4h,086h,0c8h,0cch,0cbh,0c8h,000h,0ffh,004h,000h,081h	; b43f  ................
	defb 078h,002h,06ch,081h,078h,003h,060h,00fh,000h,088h,0ffh,000h,03fh,01fh,00fh,007h	; b44f  x.l.x.`.....?...
	defb 003h,001h,007h,000h,097h,080h,0e0h,0f8h,0c4h,084h,004h,034h,04ch,0f3h,08ch,0c3h	; b45f  ...........4L...
	defb 030h,00ch,003h,000h,0c0h,030h,00ch,003h,000h,0c0h,000h,0ffh,004h,000h,081h,07ch	; b46f  0....0.........|
	defb 002h,060h,081h,078h,002h,060h,081h,07ch,00fh,000h,082h,0ffh,000h,006h,0ffh,010h	; b47f  .`.x.`.|........
	defb 000h,08eh,0c0h,030h,0cch,033h,00ch,0c3h,030h,00ch,003h,000h,0c0h,030h,000h,0ffh	; b48f  ...0.3..0....0..
	defb 004h,000h,081h,07ch,002h,060h,081h,078h,002h,060h,081h,07ch,004h,000h,084h,040h	; b49f  ...|.`.x.`.|...@
	defb 057h,065h,055h,007h,000h,082h,0ffh,000h,006h,0ffh,002h,000h,084h,073h,0dbh,0c3h	; b4af  WeU..........s..
	defb 0fbh,002h,0dbh,081h,073h,00bh,000h,08ah,0c0h,030h,0cch,033h,00ch,0c3h,030h,008h	; b4bf  ....s....0.3..0.
	defb 000h,0ffh,004h,000h,081h,078h,005h,06ch,081h,078h,004h,000h,084h,008h,0c8h,054h	; b4cf  .....x.l.x.....T
	defb 057h,002h,025h,005h,000h,082h,0ffh,000h,006h,0ffh,002h,000h,087h,0e3h,003h,005h	; b4df  W.%.............
	defb 0c5h,00fh,008h,0e8h,00dh,000h,002h,0ffh,081h,03fh,002h,0cfh,083h,033h,000h,0ffh	; b4ef  .........?...3..
	defb 01ah,00fh,082h,0ffh,000h,006h,0ffh,002h,000h,084h,01eh,01bh,09bh,09eh,003h,0dbh	; b4ff  ................
	defb 00dh,000h,006h,0ffh,082h,000h,0ffh,01ah,00fh,082h,0ffh,000h,002h,0ffh,002h,001h	; b50f  ................
	defb 002h,0feh,016h,001h,003h,0feh,081h,001h,002h,0ffh,000h	; b51f  ...........

; ----------------------------------------------------------------------
; DATOS colores_del_manillar: Apretados
;   0xb52a..0xb672  (328 bytes)
DATA_colores_del_manillar:
	defb 082h,0f0h,070h,01ah,075h,004h,070h,002h,075h,002h,047h,016h,070h,002h,047h,082h	; b52a  ..p.u.p.u.G.p.G.
	defb 057h,075h,004h,070h,01ah,040h,004h,070h,002h,050h,004h,040h,014h,020h,002h,040h	; b53a  Wu.p.@.p.P.@. .@
	defb 002h,050h,008h,070h,016h,020h,004h,070h,002h,050h,004h,040h,014h,020h,002h,040h	; b54a  .P.p. .p.P.@. .@
	defb 002h,05eh,003h,0e0h,005h,070h,016h,020h,004h,070h,002h,050h,004h,040h,012h,020h	; b55a  .^...p. .p.P.@. 
	defb 009h,0e0h,005h,070h,016h,020h,004h,070h,002h,050h,012h,040h,00dh,0e0h,005h,070h	; b56a  ...p. .p.P.@...p
	defb 016h,020h,004h,070h,002h,050h,009h,040h,003h,0f0h,013h,0e0h,005h,070h,019h,020h	; b57a  . .p.P.@.....p. 
	defb 00ah,0e0h,005h,0f0h,013h,0e0h,081h,070h,012h,040h,00bh,0e0h,014h,0f0h,00eh,0e0h	; b58a  .......p.@......
	defb 081h,070h,007h,075h,008h,050h,008h,0e0h,013h,0f0h,002h,0efh,081h,0feh,007h,0f0h	; b59a  .p.u.P..........
	defb 023h,0e0h,004h,0f0h,01eh,0e0h,005h,0f0h,024h,0e0h,007h,010h,010h,0e0h,005h,0f0h	; b5aa  #.......$.......
	defb 03bh,0e0h,005h,0f0h,04fh,0e0h,023h,080h,019h,0e0h,02ch,080h,012h,0e0h,030h,080h	; b5ba  ;...O.#...,...0.
	defb 010h,0e0h,026h,080h,004h,0f0h,009h,080h,00fh,0e0h,00fh,080h,007h,0a0h,00eh,080h	; b5ca  ..&.............
	defb 00ah,0f0h,016h,0e0h,020h,080h,007h,0f0h,07fh,0e0h,006h,0e0h,005h,0f0h,03bh,0e0h	; b5da  .... .........;.
	defb 005h,0f0h,01ah,0e0h,027h,0f0h,081h,070h,007h,075h,010h,050h,013h,0f0h,002h,0efh	; b5ea  ....'..p.u.P....
	defb 081h,0feh,007h,0f0h,00bh,0e0h,081h,070h,017h,040h,028h,0e0h,005h,070h,022h,020h	; b5fa  .......p.@(..p" 
	defb 081h,0e0h,005h,0f0h,013h,0e0h,005h,070h,016h,020h,004h,070h,002h,050h,009h,040h	; b60a  .......p. .p.P.@
	defb 003h,0f0h,013h,0e0h,005h,070h,016h,020h,004h,070h,002h,050h,012h,040h,00dh,0e0h	; b61a  .....p. .p.P.@..
	defb 005h,070h,00bh,020h,00bh,080h,004h,070h,002h,050h,004h,040h,012h,020h,009h,0e0h	; b62a  .p. ...p.P.@. ..
	defb 005h,070h,00bh,020h,00bh,080h,004h,070h,002h,050h,004h,040h,014h,020h,002h,040h	; b63a  .p. ...p.P.@. .@
	defb 002h,05eh,003h,0e0h,081h,070h,01ah,040h,004h,070h,002h,050h,004h,040h,014h,020h	; b64a  .^...p.@.p.P.@. 
	defb 002h,040h,002h,050h,004h,070h,01ah,075h,004h,070h,002h,075h,002h,047h,016h,070h	; b65a  .@.P.p.u.p.u.G.p
	defb 002h,047h,082h,057h,075h,002h,070h,000h	; b66a  .G.Wu.p.

; ----------------------------------------------------------------------
; DATOS titulo: Dibujos, apretados
;   0xb672..0xb9a8  (822 bytes)
DATA_titulo:
	defb 07fh,000h,059h,000h,083h,03fh,040h,087h,004h,084h,003h,085h,003h,084h,083h,087h	; b672  ..Y..?@.........
	defb 040h,03fh,030h,000h,083h,0f8h,004h,0c2h,002h,042h,085h,07eh,000h,0feh,002h,0c2h	; b682  @?0......B.~....
	defb 003h,042h,083h,0c2h,004h,0f8h,030h,000h,083h,0ffh,080h,087h,003h,084h,083h,087h	; b692  .B....0.........
	defb 080h,087h,006h,084h,081h,0fch,018h,000h,084h,0ffh,080h,0bfh,080h,006h,0bfh,082h	; b6a2  ................
	defb 080h,0ffh,00ch,000h,083h,0f8h,004h,0c2h,003h,042h,083h,0c4h,008h,0c4h,006h,042h	; b6b2  .........B.....B
	defb 081h,07eh,018h,000h,084h,0ffh,000h,0ffh,000h,006h,0ffh,082h,000h,0ffh,00ch,000h	; b6c2  .~..............
	defb 083h,007h,004h,008h,002h,00ah,003h,015h,002h,028h,086h,02fh,040h,05fh,050h,0a0h	; b6d2  .........(./@_P.
	defb 0e0h,018h,000h,084h,0ffh,000h,0ffh,000h,006h,0ffh,081h,03fh,00ch,0bfh,083h,000h	; b6e2  ...........?....
	defb 0e0h,020h,003h,010h,003h,008h,003h,084h,086h,002h,0c2h,042h,021h,03fh,0bfh,002h	; b6f2  . .........B!?..
	defb 080h,002h,0bfh,081h,080h,010h,0bfh,081h,080h,002h,0ffh,083h,000h,0ffh,000h,006h	; b702  ................
	defb 0ffh,081h,0fch,00ch,0fdh,08ch,000h,070h,048h,044h,042h,041h,040h,050h,058h,054h	; b712  .......pHDBA@PXT
	defb 052h,051h,004h,050h,082h,070h,0fdh,002h,001h,002h,0fdh,081h,001h,010h,0fdh,081h	; b722  RQ.P.p..........
	defb 001h,002h,0ffh,083h,000h,0ffh,000h,006h,0ffh,082h,000h,0ffh,00ch,000h,081h,00eh	; b732  ................
	defb 004h,00ah,08bh,08ah,04ah,02ah,01ah,00ah,002h,082h,042h,022h,012h,00eh,018h,000h	; b742  ....J*....B"....
	defb 084h,0ffh,001h,0fdh,001h,006h,0fdh,082h,001h,0ffh,00ch,000h,083h,0ffh,080h,087h	; b752  ................
	defb 00ah,084h,083h,087h,080h,0ffh,018h,000h,084h,00fh,008h,00bh,008h,006h,00bh,082h	; b762  ................
	defb 008h,00fh,00ch,000h,083h,0f8h,004h,0c2h,00ah,042h,089h,0c2h,004h,0f8h,000h,001h	; b772  .........B......
	defb 002h,005h,00bh,008h,010h,00bh,086h,008h,00fh,0ffh,000h,0ffh,000h,006h,0ffh,082h	; b782  ................
	defb 000h,0ffh,00ch,000h,083h,0ffh,080h,087h,003h,084h,083h,087h,080h,087h,006h,084h	; b792  ................
	defb 082h,0fch,0bfh,002h,000h,002h,0ffh,081h,000h,010h,0ffh,081h,000h,002h,0ffh,083h	; b7a2  ................
	defb 000h,0ffh,000h,006h,0ffh,082h,000h,0ffh,00ch,000h,083h,0f8h,004h,0c2h,003h,042h	; b7b2  ...............B
	defb 083h,0c2h,004h,0f8h,007h,000h,081h,0ffh,002h,000h,002h,0ffh,089h,000h,0feh,0fdh	; b7c2  ................
	defb 0fah,0f4h,0e8h,0d0h,0bfh,000h,008h,0ffh,081h,000h,002h,0ffh,083h,000h,0ffh,000h	; b7d2  ................
	defb 006h,0ffh,082h,000h,0ffh,005h,000h,08ah,001h,002h,005h,00bh,017h,02fh,000h,0ffh	; b7e2  ............./..
	defb 080h,087h,003h,084h,083h,087h,080h,087h,006h,084h,088h,0fch,0fah,004h,008h,0d0h	; b7f2  ................
	defb 0a0h,040h,080h,005h,000h,082h,0ffh,000h,008h,0ffh,081h,000h,002h,0ffh,083h,000h	; b802  .@..............
	defb 0ffh,000h,006h,0ffh,088h,000h,0fdh,00bh,017h,02fh,05fh,0bfh,07fh,005h,0ffh,084h	; b812  ........./_.....
	defb 000h,0f8h,004h,0c2h,003h,042h,083h,0c4h,008h,0c4h,006h,042h,081h,07eh,00ch,000h	; b822  .....B.....B.~..
	defb 082h,0ffh,000h,008h,0ffh,081h,000h,002h,0ffh,083h,000h,0ffh,000h,012h,0ffh,083h	; b832  ................
	defb 0feh,000h,0fdh,00dh,084h,082h,085h,0fdh,00ch,000h,082h,0ffh,000h,008h,0ffh,086h	; b842  ................
	defb 000h,0ffh,0f0h,010h,0d0h,010h,010h,0d0h,089h,0a0h,040h,080h,000h,0fch,084h,082h	; b852  ..........@.....
	defb 042h,041h,002h,020h,002h,010h,087h,008h,010h,024h,04ah,092h,021h,0c1h,00ch,000h	; b862  BA. .....$J.!...
	defb 082h,0f0h,010h,008h,0d0h,086h,010h,0f0h,0ffh,080h,0bfh,080h,013h,0bfh,088h,000h	; b872  ................
	defb 01ch,024h,048h,090h,020h,040h,080h,002h,040h,002h,020h,002h,010h,002h,008h,082h	; b882  .$H. @..@. .....
	defb 0fch,0bfh,002h,080h,002h,0bfh,081h,080h,010h,0bfh,081h,080h,002h,0ffh,083h,000h	; b892  ................
	defb 0ffh,000h,006h,0ffh,081h,0fch,00ch,0fdh,083h,000h,03fh,020h,005h,021h,081h,020h	; b8a2  ..........? .!. 
	defb 007h,021h,082h,03fh,0fdh,002h,001h,002h,0fdh,081h,001h,010h,0fdh,081h,001h,002h	; b8b2  .!.?............
	defb 0ffh,083h,000h,0ffh,000h,006h,0ffh,082h,000h,0ffh,00ch,000h,083h,0feh,001h,0f0h	; b8c2  ................
	defb 003h,010h,083h,0f1h,002h,0f1h,006h,010h,082h,01fh,00bh,002h,008h,002h,00bh,081h	; b8d2  ................
	defb 008h,006h,00bh,083h,005h,002h,001h,009h,000h,084h,0ffh,000h,0ffh,000h,006h,0ffh	; b8e2  ................
	defb 082h,000h,0ffh,00ch,000h,082h,03fh,021h,004h,0a1h,003h,021h,006h,0a1h,082h,0bfh	; b8f2  ......?!...!....
	defb 0ffh,002h,000h,002h,0ffh,081h,000h,008h,0ffh,090h,07fh,0bfh,05fh,02fh,017h,00bh	; b902  ............_/..
	defb 005h,002h,001h,000h,0f0h,008h,0e4h,002h,0fdh,0feh,004h,0ffh,081h,03fh,00ch,0bfh	; b912  .............?..
	defb 084h,000h,07fh,040h,043h,00ah,042h,084h,043h,040h,07fh,0d0h,002h,010h,002h,0d0h	; b922  ...@C.B.C@......
	defb 081h,010h,006h,0d0h,082h,0dfh,0c0h,008h,0ffh,082h,000h,0ffh,005h,000h,087h,080h	; b932  ................
	defb 040h,0a0h,0d0h,0e8h,0f4h,0fah,00bh,0fdh,084h,000h,0fch,002h,0e1h,00ah,021h,083h	; b942  @.............!.
	defb 0e1h,002h,0fch,00ch,000h,082h,0ffh,001h,008h,0fdh,082h,001h,0ffh,018h,000h,083h	; b952  ................
	defb 07fh,040h,043h,003h,042h,083h,043h,040h,043h,004h,042h,083h,043h,040h,07fh,030h	; b962  .@C.B.C@C.B.C@.0
	defb 000h,083h,0ffh,001h,0ffh,003h,000h,083h,0fch,004h,0fch,004h,000h,083h,0ffh,001h	; b972  ................
	defb 0ffh,030h,000h,083h,07fh,040h,043h,003h,042h,083h,043h,040h,043h,006h,042h,081h	; b982  .0...@C.B.C@C.B.
	defb 07eh,030h,000h,083h,0fch,002h,0e1h,003h,021h,083h,0e2h,004h,0e2h,006h,021h,081h	; b992  ~0......!.....!.
	defb 03fh,07fh,000h,059h,000h,000h	; b9a2

; ----------------------------------------------------------------------
; DATOS colores_del_titulo: Apretados
;   0xb9a8..0xbcbf  (791 bytes)
DATA_colores_del_titulo:
	defb 07fh,000h,059h,000h,004h,060h,082h,080h,060h,004h,080h,082h,090h,080h,034h,090h	; b9a8  ..Y..`..`.....4.
	defb 004h,060h,081h,080h,002h,060h,003h,080h,082h,090h,080h,034h,090h,004h,060h,082h	; b9b8  .`...`.....4..`.
	defb 080h,060h,004h,080h,082h,090h,080h,01ch,090h,008h,040h,081h,050h,002h,040h,00dh	; b9c8  .`........@.P.@.
	defb 050h,004h,060h,082h,080h,060h,004h,080h,082h,090h,080h,01ch,090h,008h,040h,081h	; b9d8  P.`..`........@.
	defb 050h,002h,040h,00dh,050h,004h,060h,082h,080h,060h,004h,080h,082h,090h,080h,01ch	; b9e8  P.@.P.`..`......
	defb 090h,008h,040h,081h,050h,002h,040h,002h,050h,081h,040h,004h,050h,081h,070h,002h	; b9f8  ..@.P.@.P.@.P.p.
	defb 050h,003h,070h,004h,060h,082h,080h,060h,004h,080h,082h,090h,080h,004h,090h,00ah	; ba08  P.p.`..`........
	defb 040h,081h,050h,002h,040h,002h,050h,081h,040h,002h,050h,081h,070h,002h,050h,003h	; ba18  @.P.@.P.@.P.p.P.
	defb 070h,008h,040h,081h,050h,002h,040h,002h,050h,081h,040h,004h,050h,081h,070h,002h	; ba28  p.@.P.@.P.@.P.p.
	defb 050h,003h,070h,004h,060h,082h,080h,060h,004h,080h,082h,090h,080h,004h,090h,00ah	; ba38  P.p.`..`........
	defb 040h,081h,050h,002h,040h,002h,050h,081h,040h,002h,050h,081h,070h,002h,050h,003h	; ba48  @.P.@.P.@.P.p.P.
	defb 070h,008h,040h,081h,050h,002h,040h,00dh,050h,004h,060h,082h,080h,060h,004h,080h	; ba58  p.@.P.@.P.`..`..
	defb 082h,090h,080h,01ch,090h,008h,040h,081h,050h,002h,040h,00dh,050h,004h,060h,082h	; ba68  ......@.P.@.P.`.
	defb 080h,060h,004h,080h,082h,090h,080h,01ch,090h,008h,040h,081h,050h,002h,040h,00dh	; ba78  .`........@.P.@.
	defb 050h,004h,060h,082h,080h,060h,004h,080h,082h,090h,080h,005h,090h,009h,040h,081h	; ba88  P.`..`........@.
	defb 050h,002h,040h,002h,050h,081h,040h,002h,050h,081h,070h,002h,050h,003h,070h,008h	; ba98  P.@.P.@.P.p.P.p.
	defb 040h,081h,050h,002h,040h,00dh,050h,004h,060h,082h,080h,060h,004h,080h,082h,090h	; baa8  @.P.@.P.`..`....
	defb 080h,004h,090h,00ah,040h,081h,050h,002h,040h,002h,050h,081h,040h,002h,050h,081h	; bab8  ....@.P.@.P.@.P.
	defb 070h,002h,050h,003h,070h,008h,040h,081h,050h,002h,040h,00dh,050h,004h,060h,082h	; bac8  p.P.p.@.P.@.P.`.
	defb 080h,060h,00ah,080h,00ah,040h,081h,050h,003h,040h,082h,050h,040h,002h,050h,081h	; bad8  .`...@.P.@.P@.P.
	defb 070h,002h,050h,003h,070h,008h,040h,081h,050h,002h,040h,007h,050h,081h,070h,002h	; bae8  p.P.p.@.P.@.P.p.
	defb 050h,003h,070h,004h,060h,082h,080h,060h,004h,080h,082h,090h,080h,004h,090h,00eh	; baf8  P.p.`..`........
	defb 040h,082h,050h,040h,002h,050h,081h,070h,002h,050h,003h,070h,008h,040h,081h,050h	; bb08  @.P@.P.p.P.p.@.P
	defb 002h,040h,002h,050h,081h,040h,004h,050h,081h,070h,002h,050h,003h,070h,004h,060h	; bb18  .@.P.@.P.p.P.p.`
	defb 082h,080h,060h,004h,080h,082h,090h,080h,010h,090h,002h,040h,082h,050h,040h,002h	; bb28  ..`........@.P@.
	defb 050h,081h,070h,002h,050h,003h,070h,008h,040h,081h,050h,002h,040h,002h,050h,081h	; bb38  P.p.P.p.@.P.@.P.
	defb 040h,004h,050h,081h,070h,002h,050h,003h,070h,004h,060h,082h,080h,060h,004h,080h	; bb48  @.P.p.P.p.`..`..
	defb 082h,090h,080h,010h,090h,002h,040h,082h,050h,040h,002h,050h,081h,070h,002h,050h	; bb58  ......@.P@.P.p.P
	defb 003h,070h,008h,040h,081h,050h,002h,040h,002h,050h,081h,040h,004h,050h,081h,070h	; bb68  .p.@.P.@.P.@.P.p
	defb 002h,050h,003h,070h,004h,060h,082h,080h,060h,004h,080h,082h,090h,080h,010h,090h	; bb78  .P.p.`..`.......
	defb 002h,040h,082h,050h,040h,002h,050h,081h,070h,002h,050h,003h,070h,008h,040h,081h	; bb88  .@.P@.P.p.P.p.@.
	defb 050h,002h,040h,002h,050h,081h,040h,004h,050h,081h,070h,002h,050h,003h,070h,004h	; bb98  P.@.P.@.P.p.P.p.
	defb 060h,082h,080h,060h,004h,080h,082h,090h,080h,004h,090h,00ah,040h,081h,050h,002h	; bba8  `..`........@.P.
	defb 040h,002h,050h,081h,040h,002h,050h,081h,070h,002h,050h,003h,070h,008h,040h,081h	; bbb8  @.P.@.P.p.P.p.@.
	defb 050h,002h,040h,002h,050h,081h,040h,004h,050h,081h,070h,002h,050h,003h,070h,004h	; bbc8  P.@.P.@.P.p.P.p.
	defb 060h,082h,080h,060h,004h,080h,082h,090h,080h,004h,090h,00ah,040h,081h,050h,002h	; bbd8  `..`........@.P.
	defb 040h,002h,050h,081h,040h,002h,050h,081h,070h,002h,050h,003h,070h,008h,040h,081h	; bbe8  @.P.@.P.p.P.p.@.
	defb 050h,002h,040h,00dh,050h,004h,060h,082h,080h,060h,004h,080h,082h,090h,080h,004h	; bbf8  P.@.P.`..`......
	defb 090h,00ah,040h,081h,050h,002h,040h,00bh,050h,008h,040h,081h,050h,002h,040h,00dh	; bc08  ..@.P.@.P.@.P.@.
	defb 050h,004h,060h,082h,080h,060h,004h,080h,082h,090h,080h,004h,090h,00ah,040h,081h	; bc18  P.`..`........@.
	defb 050h,002h,040h,002h,050h,081h,040h,002h,050h,081h,070h,002h,050h,003h,070h,008h	; bc28  P.@.P.@.P.p.P.p.
	defb 040h,081h,050h,002h,040h,002h,050h,081h,040h,004h,050h,081h,070h,002h,050h,003h	; bc38  @.P.@.P.@.P.p.P.
	defb 070h,004h,060h,082h,080h,060h,004h,080h,082h,090h,080h,004h,090h,00ah,040h,081h	; bc48  p.`..`........@.
	defb 050h,002h,040h,002h,050h,081h,040h,002h,050h,081h,070h,002h,050h,008h,070h,003h	; bc58  P.@.P.@.P.p.P.p.
	defb 040h,081h,050h,002h,040h,002h,050h,081h,040h,004h,050h,081h,070h,002h,050h,003h	; bc68  @.P.@.P.@.P.p.P.
	defb 070h,004h,060h,082h,080h,060h,004h,080h,082h,090h,080h,010h,090h,002h,040h,082h	; bc78  p.`..`........@.
	defb 050h,040h,002h,050h,081h,070h,002h,050h,01bh,070h,004h,060h,082h,080h,060h,004h	; bc88  P@.P.p.P.p.`..`.
	defb 080h,082h,090h,080h,034h,090h,006h,060h,007h,080h,033h,090h,004h,060h,082h,080h	; bc98  ....4..`..3..`..
	defb 060h,004h,080h,082h,090h,080h,034h,090h,004h,060h,082h,080h,060h,004h,080h,082h	; bca8  `.....4..`..`...
	defb 090h,080h,07fh,090h,05dh,000h,000h	; bcb8

; ----------------------------------------------------------------------
; DATOS planos_de_los_circuitos: Apretados
;   0xbcbf..0xc000  (833 bytes)
DATA_planos_de_los_circuitos:
	defb 07fh,000h,008h,000h,082h,003h,004h,002h,008h,008h,010h,002h,008h,083h,004h,002h	; bcbf  ................
	defb 001h,00fh,000h,083h,001h,002h,004h,002h,008h,007h,010h,002h,008h,083h,004h,002h	; bccf  ................
	defb 001h,00eh,000h,081h,0ffh,010h,000h,082h,080h,07fh,00dh,000h,083h,078h,086h,001h	; bcdf  .............x..
	defb 00eh,000h,082h,080h,07fh,00dh,000h,081h,0ffh,011h,000h,081h,0ffh,010h,000h,088h	; bcef  ................
	defb 081h,041h,021h,010h,008h,004h,002h,001h,007h,000h,081h,0ffh,00dh,000h,083h,080h	; bcff  .A!.............
	defb 060h,010h,002h,008h,002h,004h,002h,008h,002h,010h,002h,008h,082h,004h,003h,003h	; bd0f  `...............
	defb 000h,081h,0ffh,00ch,000h,082h,01fh,060h,002h,080h,003h,000h,002h,080h,088h,040h	; bd1f  .......`.......@
	defb 020h,010h,088h,044h,022h,012h,00ch,002h,000h,081h,0ffh,01ch,000h,081h,0ffh,002h	; bd2f   ..D"...........
	defb 000h,081h,0ffh,00ch,000h,081h,0ffh,00ah,000h,002h,001h,006h,000h,081h,0ffh,01ch	; bd3f  ................
	defb 000h,085h,0ffh,000h,080h,0ffh,080h,00ch,000h,081h,0c0h,002h,020h,002h,010h,002h	; bd4f  ............ ...
	defb 020h,081h,040h,002h,080h,002h,000h,002h,081h,086h,066h,018h,000h,081h,0feh,080h	; bd5f   .@.......f.....
	defb 01bh,000h,081h,0f0h,002h,008h,081h,0f0h,00ch,000h,081h,060h,00ch,090h,002h,010h	; bd6f  ...........`....
	defb 002h,020h,082h,040h,080h,01dh,000h,081h,00fh,002h,010h,081h,00fh,00eh,000h,003h	; bd7f  . .@............
	defb 001h,00bh,000h,003h,001h,019h,000h,002h,001h,083h,002h,00ch,0f0h,002h,000h,081h	; bd8f  ................
	defb 0ffh,00bh,000h,083h,01fh,060h,080h,003h,000h,084h,080h,060h,018h,004h,003h,002h	; bd9f  .....`.....`....
	defb 084h,004h,018h,060h,080h,003h,000h,083h,080h,060h,01fh,00bh,000h,083h,007h,018h	; bdaf  ...`.....`......
	defb 020h,002h,040h,006h,080h,007h,000h,081h,0ffh,00bh,000h,081h,0ffh,005h,000h,082h	; bdbf   .@.............
	defb 001h,002h,002h,004h,005h,008h,002h,004h,082h,002h,001h,003h,000h,081h,0ffh,00bh	; bdcf  ................
	defb 000h,081h,0ffh,011h,000h,081h,0ffh,00bh,000h,081h,0ffh,004h,000h,082h,07ch,083h	; bddf  ..............|.
	defb 00bh,000h,082h,080h,07fh,002h,000h,081h,0ffh,00ch,000h,082h,0c0h,020h,002h,010h	; bdef  ............. ..
	defb 00ah,009h,081h,006h,002h,000h,081h,0ffh,00bh,000h,081h,0ffh,006h,000h,081h,080h	; bdff  ................
	defb 002h,040h,002h,020h,083h,010h,00ch,003h,004h,000h,081h,0ffh,002h,000h,081h,0ffh	; be0f  .@. ............
	defb 00bh,000h,083h,00fh,030h,040h,002h,080h,00ch,000h,083h,081h,0feh,080h,00ah,000h	; be1f  ....0@..........
	defb 083h,0e0h,018h,004h,002h,002h,005h,001h,002h,002h,083h,004h,018h,0e0h,004h,000h	; be2f  ................
	defb 085h,0feh,001h,081h,0feh,080h,00bh,000h,082h,0c0h,020h,002h,010h,008h,008h,002h	; be3f  .......... .....
	defb 010h,083h,020h,040h,080h,032h,000h,082h,003h,004h,002h,008h,006h,010h,002h,008h	; be4f  .. @.2..........
	defb 083h,004h,002h,001h,00ch,000h,081h,001h,013h,002h,081h,001h,00fh,000h,083h,0f0h	; be5f  ................
	defb 00ch,002h,002h,001h,004h,000h,002h,001h,002h,002h,084h,001h,000h,080h,07fh,00bh	; be6f  ................
	defb 000h,081h,0ffh,006h,000h,081h,01fh,006h,020h,081h,01fh,005h,000h,081h,0ffh,014h	; be7f  ........ .......
	defb 000h,089h,080h,081h,082h,084h,008h,010h,020h,040h,080h,002h,000h,081h,0ffh,00bh	; be8f  ........ @......
	defb 000h,081h,0c1h,006h,022h,081h,0c2h,006h,002h,081h,0fch,005h,000h,081h,0ffh,00dh	; be9f  ...."...........
	defb 000h,088h,001h,002h,004h,008h,010h,020h,040h,080h,00ah,000h,081h,0ffh,00bh,000h	; beaf  ....... @.......
	defb 081h,0ffh,00dh,000h,081h,003h,002h,004h,081h,003h,002h,000h,081h,0ffh,00ah,000h	; bebf  ................
	defb 083h,01eh,061h,080h,007h,000h,002h,001h,003h,002h,002h,001h,004h,000h,081h,0ffh	; becf  ..a.............
	defb 00bh,000h,081h,0ffh,00dh,000h,081h,0ffh,002h,000h,081h,0ffh,002h,000h,081h,0ffh	; bedf  ................
	defb 00bh,000h,081h,080h,002h,040h,003h,020h,002h,040h,081h,080h,007h,000h,086h,0c0h	; beef  .....@. .@......
	defb 03fh,000h,080h,0ffh,080h,00ah,000h,081h,0ffh,00dh,000h,081h,0ffh,002h,000h,085h	; beff  ?...............
	defb 0ffh,000h,080h,0ffh,080h,01bh,000h,081h,0f0h,002h,008h,081h,0f0h,00ch,000h,00dh	; bf0f  ................
	defb 080h,004h,000h,002h,080h,00ch,000h,081h,003h,00eh,004h,002h,002h,081h,001h,010h	; bf1f  ................
	defb 000h,081h,001h,002h,002h,00ah,004h,002h,002h,081h,001h,00fh,000h,00ch,080h,002h	; bf2f  ................
	defb 040h,086h,020h,018h,007h,080h,060h,01fh,00bh,000h,082h,03ch,0c3h,00ch,000h,081h	; bf3f  @. ...`....<....
	defb 00fh,002h,010h,084h,00fh,080h,060h,01fh,00dh,000h,081h,001h,002h,002h,008h,004h	; bf4f  ......`.........
	defb 002h,008h,083h,010h,060h,080h,002h,000h,081h,0ffh,00dh,000h,084h,080h,041h,042h	; bf5f  ....`.........AB
	defb 022h,006h,024h,086h,044h,088h,008h,010h,060h,080h,002h,000h,081h,0ffh,00bh,000h	; bf6f  ".$.D...`.......
	defb 082h,03fh,0c0h,011h,000h,083h,083h,0fch,080h,00ah,000h,085h,01fh,060h,080h,007h	; bf7f  .?...........`..
	defb 018h,002h,020h,007h,040h,002h,020h,082h,019h,006h,002h,000h,081h,0ffh,00bh,000h	; bf8f  .. .@. .........
	defb 081h,0ffh,004h,000h,081h,018h,00ah,024h,002h,042h,081h,081h,00dh,000h,081h,0ffh	; bf9f  .......$.B......
	defb 002h,000h,081h,0ffh,002h,000h,082h,003h,00ch,002h,010h,004h,020h,002h,040h,081h	; bfaf  ............ .@.
	defb 080h,002h,000h,083h,081h,0feh,080h,00ah,000h,083h,0f8h,006h,001h,010h,000h,082h	; bfbf  ................
	defb 0c3h,03ch,00bh,000h,088h,0f8h,006h,001h,0e0h,018h,004h,002h,0c2h,002h,021h,006h	; bfcf  .<............!.
	defb 011h,002h,021h,082h,041h,080h,00fh,000h,081h,080h,002h,040h,00ah,020h,002h,040h	; bfdf  ..!.A......@. .@
	defb 081h,080h,010h,000h,081h,080h,002h,040h,00dh,020h,081h,0c0h,07fh,000h,008h,000h	; bfef  .......@. ......
	defb 000h	; bfff
