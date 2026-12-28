;***************************************************************************
;*                                                                         *
;*                               Star Fox                                  *
;*                              -----------                                *
;*                                                                         *
;*                           SuperNES version.                             *
;*                                                                         *
;*                                                                         *
;*                           Argonaut Software.      		               *
;*                                                                         *
;*_________________________________________________________________________*
;*                                                                         *
;*   File: IRQ.ASM                                                         *
;*_________________________________________________________________________*
;*                                                                         *
;*  Descr: IRQ routines.                                                   *
;*                                                                         *
;***************************************************************************
	incpublics	EXT\irq.ext

	IFNE	RUMBLE
; Clocks JOYSER0 16 times for rumble
clkjoyser016x_l
; 8 cycles to long jump here
	REPT	16
	bit	JOYSER0 ;  4 cycles/instruction == 64 cycles
	ENDR
	rtl ; 6 cyles to long return to nmihan
; == 78 cycles
	ENDC

NOBGTRANS	=	0 ; something to do with the transfer loop? (BG = background?)

	shorta
	shorti
irqcode_l	ldx	trans_flag ; Load transfer flag into X
	jmp	(.tab&WM,x)	; Jump to IRQ routine based on value of X
.tab	; IRQ jump table
	irv	irqblank	;0
	irv	irqbit1		;2
	irv	irqbit2		;4
	irv	irqbit3		;6
	irv	irqplanets	;8
	irv	foxirq1		;10
	irv	foxirq2		;12
	irv	foxirq3		;14
	irv	newbg2chr	;16
	irv	newbg2scr	;18
	irv	randtrans_irq	;20
	irv	newbg3		;22
	irv	contirqbit3	;24
	irv	endseqbit1	;26
	irv	endseqbit2	;28
	irv	endseqbit3	;30
	irv	endseqbit0	;32
	irv	irqplanets2	;34
	irv	irqsetmode1	;36
	irv	irqsetmode2	;38


	shorta
	shorti
irqsetmode1	i16 ; enable interrupts
	IFNE	HALF_RES_30FPS
	lda.l	hr_mode_active
	beq	.m1_nohr
	lda	#hdmaf_inidisp+hdmaf_win+hdmaf_bg1vofs
	bra	.m1_set
.m1_nohr
	lda	#hdmaf_inidisp+hdmaf_win
.m1_set
	ELSEIF
	lda	#hdmaf_inidisp+hdmaf_win
	ENDC
	sta	hdmaen_gc
	sta	hdmaen
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	beq	.m1_nom3
	lda	#4
	sta	bgmode
	stz	gamemode
	lda	#$13
	sta	tm
	lda	#$60
	sta	bg12nba
	lda	#(vsc_m3_bg1>>8)
	sta	bg1sc
	sta	bg3sc
	stz	bg3hofs
	stz	bg3hofs
	lda	#224
	sta	bg3vofs
	stz	bg3vofs
	lda.l	m4_bg2sc
	sta	bg2sc
	lda	#$03
	sta	objsel
	bra	.m1_m3done
.m1_nom3
	ENDC
	IFNE	HIRES_512X384
	lda.l	w_hires
	beq	.m1_noh5
	lda	#%01111110
	sta	hdmaen_gc
	sta	hdmaen
	lda	#$05
	sta	bgmode
	lda	#$01
	sta	setini
	stz	gamemode
	lda	#$13
	sta	tm
	lda	#$03
	sta	ts
	stz	cgswsel
	stz	cgadsub
	lda	#$60
	sta	bg12nba
	lda	#(vsc_h5_bg1>>8)
	sta	bg1sc
	lda	#(vsc_h5_bg2>>8)
	sta	bg2sc
	lda	#$03
	sta	objsel
	bra	.m1_m3done
.m1_noh5
	ENDC
	lda	#1
	sta	bgmode
	stz	gamemode
	lda	#1+2+16
	sta	tm
	lda	#(vsc_base2+1*k)>>8
	sta	bg3sc
	lda	#vsc_base2>>12
	sta	bg34nba
.m1_m3done
	stz	bg2vofs
	stz	bg2vofs

	stz	bg3scrollflag
	stz	flashtunnelon
	stz	flashbg
	stz	dospacesc
	gamepal	norm
	set_zdepthtable	normal
	a16
	lda	#128
	sta.l	m_scrollXoff
	stz	lastpalfade
	stz	defaultID
	stz	bg2Xscroll
	lda	#0
	sta.l	bholescaleval
	a8
	stz	noxrot
	stz	fadepal
	stz	tunnelscroll

	stz	trans_flag
	rtl

irqsetmode2
	shorta
	shorti
	i16
	IFNE	HALF_RES_30FPS
	lda.l	hr_mode_active
	beq	.m2_nohr
	lda	#hdmaf_inidisp+hdmaf_win+hdmaf_bg1vofs
	bra	.m2_set
.m2_nohr
	lda	#hdmaf_inidisp+hdmaf_win
.m2_set
	ELSEIF
	lda	#hdmaf_inidisp+hdmaf_win
	ENDC
	sta	hdmaen_gc
	sta	hdmaen
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	beq	.m2_nom3
	lda	#4
	sta	bgmode
	stz	gamemode
	lda	#$13
	sta	tm
	lda	#$60
	sta	bg12nba
	lda	#(vsc_m3_bg1>>8)
	sta	bg1sc
	sta	bg3sc
	stz	bg3hofs
	stz	bg3hofs
	lda	#224
	sta	bg3vofs
	stz	bg3vofs
	lda.l	m4_bg2sc
	sta	bg2sc
	lda	#$03
	sta	objsel
	bra	.m2_m3done
.m2_nom3
	ENDC
	IFNE	HIRES_512X384
	lda.l	w_hires
	beq	.m2_noh5
	lda	#%01111110
	sta	hdmaen_gc
	sta	hdmaen
	lda	#$05
	sta	bgmode
	lda	#$01
	sta	setini
	stz	gamemode
	lda	#$13
	sta	tm
	lda	#$03
	sta	ts
	stz	cgswsel
	stz	cgadsub
	lda	#$60
	sta	bg12nba
	lda	#(vsc_h5_bg1>>8)
	sta	bg1sc
	lda	#(vsc_h5_bg2>>8)
	sta	bg2sc
	lda	#$03
	sta	objsel
	bra	.m2_m3done
.m2_noh5
	ENDC
	lda	#2
	sta	bgmode		; mode 2
	stz	gamemode
	lda	#1+2+16
	sta	tm

	stz	bg3sc
	stz	bg3hofs
	stz	bg3hofs
	stz	bg3vofs
	stz	bg3vofs
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	beq	.m2_192
	lda	#bg2offsets_full>>8
	bra	.m2_s
.m2_192
	lda	#bg2offsets>>8	; set bg2 offsets
.m2_s
	ELSEIF
	lda	#bg2offsets>>8	; set bg2 offsets
	ENDC
	sta	bg3sc
	lda	#%11100000
	sta	bg3hofs
	stz	bg3vofs
.m2_m3done

	stz	bg2vofs
	stz	bg2vofs

	stz	bg3scrollflag
	stz	flashtunnelon
	stz	flashbg
	stz	dospacesc
	gamepal	norm
	set_zdepthtable	normal
	a16
	lda	#128
	sta.l	m_scrollXoff
	stz	lastpalfade
	stz	defaultID
	stz	bg2Xscroll
	lda	#0
	sta.l	bholescaleval
	a8
	stz	tunnelscroll
	stz	noxrot
	stz	fadepal
	stz	trans_flag
	rtl


	shorta
	shorti
newbg2chr
	i16
; Release GSU ROM+RAM bus ownership (RON/RAN) for the duration of these
; DMAs. The palette source is game ROM and the chars are in GSU RAM ($70);
; if the GSU is running while RON/RAN are set, real hardware returns
; garbage to the DMA unit (emulators/FXPak don't arbitrate, hiding this).
	ramnastyoff			; clears both RON and RAN
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	beq	.nb2c_norm
	jsl	m4_dma_bg2_l
	irqnastyon
	stz	trans_flag
	rtl
.nb2c_norm
	ENDC
	IFNE	HIRES_512X384
	lda.l	w_hires
	beq	.nb2c_noh5
	jsl	h5_dma_bg2_l
	irqnastyon
	stz	trans_flag
	rtl
.nb2c_noh5
	ENDC
	lda	#cgdata&$ff		;DNLD palette
	sta	ch0addrb
	lda	#0
	sta	cgadd
	ldx	vram3addr
	stx	ch0addra1tl
	lda	vram3addr+2
	sta	ch0atbank
	ldx	vram3len
	stx	ch0dataddrl
	stz	ch0params
	lda	#1
	sta	mdmaen
.nb2c_chars

	lda	#$80		;DNLD chars
	sta	vmainc
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	ldx	vram1addr
	stx	vmaddl
	ldx	#($700000+dec_base)&WM
	stx	ch0addra1tl
	lda	#(($700000+dec_base)>>16)
	sta	ch0atbank
	ldx	vram1len
	stx	ch0dataddrl
	lda	#1
	sta	ch0params
	lda	#1
	sta	mdmaen

	irqnastyon			; restore IRQ-entry RON/RAN state
	inc	trans_flag
	inc	trans_flag
	rtl


	shorta
	shorti
newbg2scr	i16
	ramnastyoff			; release GSU buses for $70 RAM DMA
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	beq	.nb2s_nom3
	irqnastyon
	stz	trans_flag
	rtl
.nb2s_nom3
	ENDC
	IFNE	HIRES_512X384
	lda.l	w_hires
	beq	.nb2s_noh5
	irqnastyon
	stz	trans_flag
	rtl
.nb2s_noh5
	ENDC
	lda	#$80		;DNLD screen
	sta	vmainc
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	ldx	vram2addr
	stx	vmaddl
	ldx	#($700000+dec_base+6144)&WM
	stx	ch0addra1tl
	lda	#(($700000+dec_base+6144)>>16)
	sta	ch0atbank
	ldx	vram2len
	stx	ch0dataddrl
	lda	#1
	sta	ch0params
	lda	#1
	sta	mdmaen

	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	beq	.nb2s_norm
	jsl	m3_sync_and_dma_cgram_l
	bra	.nb2s_done
.nb2s_norm
	ENDC
	lda	#cgdata&$ff		;DNLD game palette
	sta	ch0addrb
	lda	#16*pal3d
	sta	cgadd
	a16
	lda	#gamepalbuff&WM
	sta	ch0addra1tl
	a8
	lda	#gamepalbuff>>16
	sta	ch0atbank
	ldx	#32
	stx	ch0dataddrl
	stz	ch0params
	lda	#1
	sta	mdmaen
.nb2s_done

	irqnastyon			; restore IRQ-entry RON/RAN state
	stz	trans_flag
	rtl

	shorta
	shorti
newbg3	i16
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	beq	.nb3_norm
	stz	trans_flag
	rtl
.nb3_norm
	ENDC
	IFNE	HIRES_512X384
	lda.l	w_hires
	beq	.nb3_noh5
	stz	trans_flag
	rtl
.nb3_noh5
	ENDC
	ramnastyoff			; release GSU buses for $70 RAM DMA
	lda	#$80		;DNLD chars
	sta	vmainc
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	ldx	vram1addr
	stx	vmaddl
	ldx	#($700000+dec_base)&WM
	stx	ch0addra1tl
	lda	#(($700000+dec_base)>>16)
	sta	ch0atbank
	ldx	vram1len
	stx	ch0dataddrl
	lda	#1
	sta	ch0params
	lda	#1
	sta	mdmaen

	lda	#$80		;DNLD screen
	sta	vmainc
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	ldx	vram2addr
	stx	vmaddl
	ldx	#($700000+dec_base+6144)&WM
	stx	ch0addra1tl
	lda	#(($700000+dec_base+6144)>>16)
	sta	ch0atbank
	ldx	vram2len
	stx	ch0dataddrl
	lda	#1
	sta	ch0params
	lda	#1
	sta	mdmaen
	irqnastyon			; restore IRQ-entry RON/RAN state
	stz	trans_flag
	rtl


; IRQ-dispatch entry for randtrans (trans_flag 20). randtrans is also
; jsl'd directly from main code with the screen off and the GSU idle,
; so the bus release/restore lives here rather than in randtrans itself.
	shorta
	shorti
randtrans_irq
	ramnastyoff			; release GSU buses for $70 RAM DMA
	jsl	randtrans
	a8
	irqnastyon			; restore IRQ-entry RON/RAN state
	rtl

	shorta
	shorti
randtrans	i16
	IFEQ	NOBGTRANS
	lda	#$80
	sta	vmainc
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	ldx	vram1addr
	stx	vmaddl
	ldx	#($700000+dec_base)&WM
	stx	ch0addra1tl
	lda	#(($700000+dec_base)>>16)
	sta	ch0atbank
	ldx	vram1len
	stx	ch0dataddrl
	lda	#1
	sta	ch0params
	lda	#1
	sta	mdmaen
	ENDC
	stz	trans_flag
	rtl





	shorta
	shorti


pepperscreensize	=	16*24*32
peppersize1	=	(pepperscreensize/3)&-2
peppersize2	=	peppersize1
peppersize3	=	pepperscreensize-peppersize1-peppersize2

; irq code for the planet selection screen (to fade up pepper

irqplanets2
; irq code for the planet selection screen

	lda	planetdma
	lbeq	.nowt
	dec	a
	lbeq	.1
	dec	a
	lbeq	.2
	dec	a
	lbeq	.3

	i16
	ldx	vmap2
	dmaxvram	0,(bitmapbase+bitmap1),planbmpsz

	a16
	lda	#p_bg1_cgx1
	cmp	vmap1
	beq	.switch1
	sta	vmap1
	lda	#p_bg1_cgx2
	sta	vmap2
	bra	.con

.switch1
	sta	vmap2
	lda	#p_bg1_cgx2
	sta	vmap1
.con
	a8
	lda	vmap1+1
	lsr	a
	lsr	a
	lsr	a
	lsr	a
	ora	#(p_bg2_cgx>>12)<<4
	sta	bg12nba

	stz	planetdma
	
	brl	.nowt

	shorta
.3	i16
	ldx	#p_bg2_cgx+64/2+peppersize1/2+peppersize2/2
	dmaxvram	7,(bitmapbase+bitmap1)+peppersize1+peppersize2,peppersize3
	bra	.dmaed
.2	i16
	ldx	#p_bg2_cgx+64/2+peppersize1/2
	dmaxvram	7,(bitmapbase+bitmap1)+peppersize1,peppersize2
	bra	.dmaed
.1	i16
	ldx	#p_bg2_cgx+64/2
	dmaxvram	7,(bitmapbase+bitmap1),peppersize1
	bra	.dmaed

.dmaed
	lda	planetdma
	inc	a
	cmp	#4
	bne	.okay
	lda	#0
.okay	sta	planetdma

.nowt	lda.l	pepperfade
	cmp	#255
	beq	.nochange
	and	#%11111
	beq	.nochange
	dec	a

	ora	#%11100000

	sta	coldata
	sta.l	pepperfade

.nochange	jsr	startmus
	rtl

	shorta
	shorti
irqplanets
	IFEQ	1
	lda	irqtoggle
	beq	.norm

	waithtime	100,130

	a16
	lda	#228		; top of the screen
	sta	vtimel		; set position for irq

	a8
	lda	ch3hdmaline
	clc
	adc	#200-120
	sta	ch3hdmaline

	stz	irqtoggle
	rtl
.norm
	a16
	lda	#100		; top of the screen
	sta	vtimel		; set position for irq
	ENDC



	a8
	lda	#1
	sta	irqtoggle

	i16
	dmaoaram	0,0,spriteblk,4*(8+maxplanetlines)

;-------------------------------------------------------------
; planet dma:

planBMPSZ	equ	16*16*64

	IFEQ	pal
pamount1	=	(planbmpsz/4)
pamount2	=	(planbmpsz/4)
	ELSEIF
pamount1	=	(planbmpsz/2)
pamount2	=	(planbmpsz/2)
	ENDC

pamount3	=	(planbmpsz/4)
pamount4	=	(planbmpsz/4)

	lda	planetdma
	lbeq	.nodma

	dec	a
	lbeq	.1
	dec	a
	beq	.2
	dec	a
	lbeq	.3
	
.4
	a16
	lda	vmap2
	clc
	adc	#(pamount1+pamount2+pamount3)/2
	tax
	a8
	dmaxvram	0,(bitmapbase+bitmap1)+pamount1+pamount2+pamount3,pamount4
	brl		.end

.1
	a8i16
	ldx	vmap2
	dmaxvram	0,(bitmapbase+bitmap1),pamount1
	bra	.end

.2
	a16
	lda	vmap2
	clc
	adc	#pamount1/2
	tax
	a8
	dmaxvram	0,(bitmapbase+bitmap1)+pamount1,pamount2
	bra	.end

.3
	a16
	lda	vmap2
	clc
	adc	#(pamount1+pamount2)/2
	tax
	a8
	dmaxvram	0,(bitmapbase+bitmap1)+pamount1+pamount2,pamount3

.end
	lda	planetdma
	inc	a
	sta	planetdma

	IFEQ	pal
	cmp	#5
	ELSEIF
	cmp	#3
	ENDC

	bne	.nodma
	stz	planetdma

.nodma
;-------------------------------------------------------------

	lda	z2
	pha

	ldx	#4*4

	lda	flashship
	bit	#1
	beq	.normal
	clc
	adc	#64
	sta	flashship
	rol	a
	bcc	.normal

	a16
	stz	spriteblk+0,x
	stz	spriteblk+4,x
	stz	spriteblk+8,x
	stz	spriteblk+12,x
	stz	spriteblk+2,x
	stz	spriteblk+6,x
	stz	spriteblk+10,x
	stz	spriteblk+14,x
	a8
	brl	.noship

.normal
;---- move the ship
	lda	shipxy+1
	cmp	newshipxy+1
	bmi	.incit
	lda	shipxy
	sec
	sbc	newshipxy
	beq	.xok
	bcc	.oneway
	sta	z2
	lda	shipxy+1
	sec
	sbc	newshipxy+1
	beq	.dox
	cmp	z2
	bne	.xok
.dox
	dec	shipxy
	bra	.xok
.oneway
	sta	z2
	lda	newshipxy+1
	sec
	sbc	shipxy+1
	beq	.dox2
	cmp	z2
	bne	.xok
.dox2
	inc	shipxy
.xok
	lda	shipxy+1
	cmp	newshipxy+1
	beq	.yok
	bpl	.decit
.incit
	inc	shipxy+1
	lda	shipxy
	cmp	newshipxy
	beq	.yok
	inc	shipxy
	bra	.yok
.decit
	dec	shipxy+1
.yok



	lda	shipxy
	clc
	adc	#8
	sta	spriteblk,x
	sta	spriteblk+8,x
	clc
	adc	#8
	sta	spriteblk+4,x
	sta	spriteblk+12,x


	lda	shipxy+1
	clc
	adc	#8
	sta	spriteblk+1,x
	sta	spriteblk+5,x
	clc
	adc	#8
	sta	spriteblk+9,x
	sta	spriteblk+13,x

	lda	shipangle
	beq	.one
	dec	a
	beq	.other
	lda	#$b+2
	bra	.decided
.one	lda	#7+2
	bra	.decided
.other	lda	#3+2
.decided
	sta	spriteblk+2,x
	inc	a
	sta	spriteblk+6,x
	inc	a
	sta	spriteblk+10,x
	inc	a
	sta	spriteblk+14,x

	lda	#%111110
	sta	spriteblk+3,x
	sta	spriteblk+7,x
	sta	spriteblk+11,x
	sta	spriteblk+15,x
.noship
	lda	comet
	lbeq	.nocomet

	ldx	#0

	lda	lightx
	sec
	sbc	#15
	sta	spriteblk,x
	sta	spriteblk+4,x
	clc
	adc	#8
	sta	spriteblk+8,x
	sta	spriteblk+12,x
	lda	lighty
	sta	spriteblk+1,x
	sta	spriteblk+9,x
	clc
	adc	#8
	sta	spriteblk+5,x
	sta	spriteblk+13,x

	lda	spriteblk+2,x
	cmp	#15+2
	bne	.otherframe
	lda	#19+2
	bra	.thisframe
.otherframe
	lda	#15+2
.thisframe
	sta	spriteblk+2,x
	inc	a
	sta	spriteblk+10,x
	inc	a
	sta	spriteblk+6,x
	inc	a
	sta	spriteblk+14,x

	lda	#%00011110
	sta	spriteblk+3,x
	sta	spriteblk+7,x
	sta	spriteblk+11,x
	sta	spriteblk+15,x

	dec	lightx
	dec	lightx
	inc	lighty
	inc	lighty
	lda	lightx
	cmp	#18
	bcc	.finishup
	lda	lighty
	cmp	#224
	lbcc	.donecomet
.finishup	stz	comet
	lda	#deg45-deg22/8
	sta	lightangle+1
	brl	.donecomet
.nocomet
	a16
	lda	x1
	pha
	lda	z1
	pha
	lda	x2
	pha
	lda	z2
	pha

	a8
	stz	x1
	lda	#125
	sta	z1
	lda	lightangle+1
	
	jsr	rotate_8xz_ram

	a16
	lda	x2
	sexa
	clc
	adc	#128
	sta	lightx
	lda	z2
	sexa
	clc
	adc	#100
	sta	lighty
	
	lda	#200
	sta	lightz

	lda	lightangle
	clc
	adc	#16
	sta	lightangle

	a8
	lda	lightangle+1
	cmp	#deg180+deg45
	bne	.cometganai
	lda	#1
	sta	comet
	lda	#255
	sta	lightx
	lda	#0
	sta	lighty
	stz	lightx+1
	stz	lighty+1
.cometganai

	a16
	pla
	sta	z2
	pla
	sta	x2
	pla
	sta	z1
	pla
	sta	x1
	a8
.donecomet
;-------------------------------------------------------------
	pla
	sta	z2
	jsr	startmus
	rtl


	shorta
foxirq1	i16
	lda	#tm_fox2
	sta	trans_flag
	brl	irqbit1.jmpin

	shorta
foxirq2	i16
	lda	#tm_fox3
.set	sta	trans_flag
	brl	irqbit2.jmpin

	shorta
foxirq3	i16

	waithtime	50,70
foxirq3_direct
	dmaoaram	0,0,spriteblk,300
	stz	trans_flag
	lda	vmap1+1		;set new screen base select
	lsr	a
	lsr	a
	lsr	a
	lsr	a
	ora	#(vchr_physback>>12)<<4
	sta	bg12nba

	ldx	vmap1		;swap double buffering
	ldy	vmap2
	stx	vmap2
	sty	vmap1

	lda	#$80
	sta	vmainc
	a16
	lda	#vsc_base2+32*24+29
	sta	vmaddl
	lda	credits
	clc
	adc	#((vchr_logback-vchr_physback)/16+$68)!(5<<10)!(1<<13)
	sta	vmdatal

	a8
.wait_joyauto_fox
	lda	hvbjoyr
	and	#1
	bne	.wait_joyauto_fox
	a16
	lda	joy1l
	pha
	eor	cont0l
	and	1,s
	sta	trig0

	lda	joy2l
	pha
	eor	cont1l
	and	1,s
	sta	trig1
	pla
	sta	cont1l
	pla
	sta	cont0l

	a8
	jsr	startmus
	rtl

;--------------------------------------------------------------------------
	shorta
	longi
contirqbit3	i16
	waithtime	50,70
contirqbit3_direct
	dmaoaram	0,0,spriteblk,328
	lda	#1+2+16	
	sta	tm

	stz	trans_flag
	lda	vmap1+1		;set new screen base select
	lsr	a
	lsr	a
	lsr	a
	lsr	a
	ora	#(vchr_physback>>12)<<4
	sta	bg12nba

	ldx	vmap1		;swap double buffering
	ldy	vmap2
	stx	vmap2
	sty	vmap1

	jsr	latch_cont_joy
	a16
	lda	joy1l
	eor	cont0l
	and	joy1l
	sta	trig0

	a8
	lda	bg2vofsreq
	sta	bg2vofs
	lda	bg2vofsreq+1
	sta	bg2vofs
	lda	bg2hofsreq
	sta	bg2hofs
	lda	bg2hofsreq+1
	sta	bg2hofs

	stz	cgadsub
	stz	coldata
	stz	wh0
	stz	wh1

	jsr	getcont0

	a16
	lda	contsmart
	and	#$ff
	beq	.skc
	lda	gameframe
	and	#1
	bne	.doc
	stz	nmitemp
	bra	.wrc
.doc
	lda	contsmart
	and	#$ff
	cmp	#31
	jbe	.ok
	lda	#31
.ok	sta	nmitemp
	asl	a
	asl	a
	asl	a
	asl	a
	asl	a
	sta	nmitemp2
	asl	a
	asl	a
	asl	a
	asl	a
	asl	a
	ora	nmitemp2
	ora	nmitemp
	sta	nmitemp
.wrc	a8
	lda	#3
	sta	cgadd
	lda	nmitemp
	sta	cgdata
	lda	nmitemp+1
	sta	cgdata
	dec	contsmart
.skc
	a8
	jsr	setinidisp
	jsr	startmus
	rtl



;--------------------------------------------------------------------------
	shorta
	shorti
endseqbit0	jsr	seqscroll
	jsr	setinidisp
	lda	#1
	sta	gamevwpos
	jsr	startmus
	rtl

	shorta
	shorti
endseqbit1	i16
	lda	#28
	sta	trans_flag
	ldx	vmap1
	ramnastyoff
	dmaxvram	0,(bitmapbase+bitmap1),gametranlen1
	irqnastyon
	jsr	seqscroll
	jsr	setinidisp
	lda	#1
	sta	transbmp1
	jsr	startmus
	rtl

	shorta
	shorti
endseqbit2	i16
	lda	#30
	sta	trans_flag
	IFEQ	SPEED_MODE-1
	lda	noirqbit3
	beq	.end_noswap_early
	jsr	window_buffer
.end_noswap_early
	ENDC
	a16
	lda	vmap1
	clc
	adc	#gametranlen1/2
	tax
	a8
	ramnastyoff
	dmaxvram	0,(bitmapbase+bitmap1+gametranlen1),gametranlen2
	irqnastyon
	lda	#2
	sta	transbmp1
	lda	drawmap+1
	list	off
	lsr	a
	lsr	a
	sta	m_scbr
	IFEQ	SPEED_MODE-1
	lda	noirqbit3
	bne	endseqbit3_direct
	ENDC
	jsr	seqscroll
	jsr	setinidisp
	jsr	startmus
	rtl


	shorta
	shorti
endseqbit3	lda	noirqbit3
	bne	.doi3
	rtl
.doi3
	i16
	jsr	window_buffer
endseqbit3_direct
	lda	vmap1+1		;set new screen base select
	lsr	a
	lsr	a
	lsr	a
	lsr	a
	ora	#(vchr_physback>>12)<<4
	sta	bg12nba

	ldx	vmap1		;swap double buffering
	ldy	vmap2
	stx	vmap2
	sty	vmap1

	jsr	seqtext

	a8i16
	jsr	setwindowpri

	jsr	seqscroll

	jsr	setinidisp

.wait_joyauto_seq
	lda	hvbjoyr
	and	#1
	bne	.wait_joyauto_seq

	a16
	lda	joy1l
	pha
	eor	cont0l
	and	1,s
	sta	trig0

	lda	joy2l
	pha
	eor	cont1l
	and	1,s
	sta	trig1
	pla
	sta	cont1l
	pla
	sta	cont0l

	a8
	jsr	startmus

	lda	#32
	sta	trans_flag
	rtl



;--------------------------------------------------------------------------
	shorta
	shorti
irqblank	lda	#1
	sta	gamevwpos
	IFNE	HALF_RES_30FPS
	lda.l	hr_mode_active
	beq	.ib_nohr
	lda	m_sfr
	and	#$20
	bne	.ib_nohr
	lda.l	hr_comm_pause_dma
	ora.l	hr_comm_face_dma
	ora.l	hr_comm_text_dma
	ora.l	hr_comm_text_dma+1
	ora.l	hr_comm_oam_dirty
	beq	.ib_nohr
	nastyoff
	jsl	hr_irqblank_comm_l
.ib_nohr
	ENDC
	jsr	startmus
	lda	dogyirq
	beq	.ib_nodogy
	jsr	latch_cont_joy
.ib_nodogy
	rtl

; Latch 60 Hz controller 1 rising edges while on Controls menu (dogyirq != 0).
; Safe in both a8i8 and a8i16 (preserves X/Y, returns a8, expects DB = $00/$80).
	shorta
latch_cont_joy
.lcj_wait
	lda	hvbjoyr
	and	#1
	bne	.lcj_wait
	a16
	lda	joy1l
	pha
	eor	cont_prev_joy
	and	1,s
	ora	cont_trig_latch
	sta	cont_trig_latch
	pla
	sta	cont_prev_joy
	a8
	rts

	shorta
irqbit1	i16
	IFNE	SINGLE_VBLANK_DMA
	lda	dogyirq
	bne	.do_split
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	beq	.do_split
	ENDC
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	beq	.do_split
	ENDC
	IFNE	HIRES_512X384
	lda.l	w_hires
	beq	.do_split
	ENDC
	lda	#6
	sta	trans_flag
	lda	#$80
	sta	inidisp
	lda	noirqbit3
	beq	.svb_noswap
	jsr	swap_hdma_ptrs
	jsr	setbg2vofs
	ramnastyoff
	jsr	do_oam_cgram_dma
	bra	.svb_vram
.svb_noswap
	ramnastyoff
.svb_vram
	ldx	vmap1
	IFNE	FULL_RES_256X224
	jsl	dma_fullres_vram_l
	ELSEIF
	IFNE	MODE3_256X224_8BPP
	jsl	dma_m3_vram_l
	ELSEIF
	IFNE	HIRES_512X384
	jsl	dma_h5_field_vram_l
	ELSEIF
	dmaxvram	0,(bitmapbase+bitmap1),gameBMPSZ
	ENDC
	ENDC
	ENDC
	irqnastyon
	lda	#2
	sta	transbmp1
	lda	drawmap+1
	lsr	a
	lsr	a
	sta	m_scbr
	lda	noirqbit3
	bne	.svb_i3
	jsr	startmus
	rtl
.svb_i3
	jmp	irqbit3_postdma
.do_split
	ENDC
	lda	#4
	sta	trans_flag
.jmpin	local	 
	ldx	vmap1
	ramnastyoff

	IFNE	HALF_RES_30FPS
	lda	dogyirq
	bne	.p1_norm
	lda.l	hr_mode_active
	beq	.p1_norm
	jsl	dma_halfres_p1_l
	jsl	hr_irq_p1_comm_l
	bra	.p1_done
.p1_norm
	ENDC
	IFEQ	PAL
	IFNE	SRAM_DB
	lda	#$80
	sta	vmainc
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	stx	vmaddl
	ldx	showmap
	stx	ch0addra1tl
	lda	#(bitmapbase>>16)
	sta	ch0atbank
	ldx	#gametranlen1
	stx	ch0dataddrl
	lda	#1
	sta	ch0params
	sta	mdmaen
	ELSEIF
	dmaxvram	0,(bitmapbase+bitmap1),gametranlen1
	ENDC
	ELSEIF
	dmaxvram	0,(bitmapbase+bitmap1),gametranlen1+3096
	ENDC
.p1_done

	irqnastyon
	lda	#1
	sta	transbmp1
	lda	dogyirq
	beq	.p1_nodogy
	jsr	latch_cont_joy
.p1_nodogy
	jsr	startmus
	rtl

	shorta
	shorti
irqbit2	i16
	lda	dogyirq
	beq	.game
.cont	lda	#24
	sta	trans_flag
	bra	.jmpin
.game
	lda	#6
	sta	trans_flag
.jmpin	local
	IFEQ	SPEED_MODE-1
	lda	trans_flag
	cmp	#6
	bne	.noswap_early
	lda	noirqbit3
	beq	.noswap_early
	jsr	swap_hdma_ptrs
	jsr	setbg2vofs
.noswap_early
	ENDC
	IFNE	HALF_RES_30FPS
	lda	dogyirq
	bne	.p2_norm
	lda.l	hr_mode_active
	beq	.p2_norm
	ldx	vmap1
	ramnastyoff
	jsl	dma_halfres_p2_l
	bra	.p2_done
.p2_norm
	ENDC
	a16
	lda	vmap1
	clc

	IFEQ	PAL
	adc	#gametranlen1/2
	ELSEIF
	adc	#gametranlen1/2+3096/2
	ENDC

	tax
	a8
	ramnastyoff

	IFEQ	PAL
	IFNE	SRAM_DB
	stx	vmaddl
	a16
	lda	showmap
	clc
	adc	#gametranlen1
	sta	ch0addra1tl
	a8
	lda	#$80
	sta	vmainc
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	lda	#(bitmapbase>>16)
	sta	ch0atbank
	ldx	#gametranlen2
	stx	ch0dataddrl
	lda	#1
	sta	ch0params
	sta	mdmaen
	ELSEIF
	dmaxvram	0,(bitmapbase+bitmap1+gametranlen1),gametranlen2
	ENDC
	ELSEIF
	dmaxvram	0,(bitmapbase+bitmap1+gametranlen1+3096),gametranlen2-3096
	ENDC
.p2_done

	IFNE	SRAM_DB
	lda	#2
	sta	transbmp1
	IFNE	HALF_RES_30FPS
	lda.l	hr_scbr_lock
	bne	.skip_scbr
	ENDC
	lda	m_sfr
	and	#$20
	bne	.skip_scbr
	lda	drawmap+1
	lsr	a
	lsr	a
	sta	m_scbr
.skip_scbr
	; Keep ramnastyoff into irqbit3_direct so ROM DMAs (comm/BG2/redtunnel/thundercol) have 0 RON conflicts.
	lda	trans_flag
	cmp	#6
	bne	.chk_cont
	lda	noirqbit3
	beq	.p2_nodir
	jmp	irqbit3_direct
.p2_nodir
	irqnastyon
	bra	.no_direct
.chk_cont
	irqnastyon
	lda	trans_flag		; reload after irqnastyon (which clobbers A!)
	cmp	#24
	bne	.chk_fox
	lda	noirqbit3
	beq	.no_direct
	jmp	contirqbit3_direct
.chk_fox
	cmp	#tm_fox3
	bne	.no_direct
	jmp	foxirq3_direct
.no_direct
	ELSEIF
	irqnastyon
	lda	#2
	sta	transbmp1
	IFNE	HALF_RES_30FPS
	lda.l	hr_scbr_lock
	bne	.skip_scbr_nodb
	ENDC
	lda	drawmap+1
	lsr	a
	lsr	a
	sta	m_scbr
.skip_scbr_nodb
	IFEQ	SPEED_MODE-1
; --- Mode 1: 30fps (Skip 3rd frame wait and finish cycle immediately if frame is ready) ---
	lda	trans_flag
	cmp	#6
	bne	.chk_cont
	lda	noirqbit3
	bne	irqbit3_direct
	bra	.no_direct
.chk_cont
	cmp	#24
	bne	.chk_fox
	lda	noirqbit3
	beq	.no_direct
	jmp	contirqbit3_direct
.chk_fox
	cmp	#tm_fox3
	bne	.no_direct
	jmp	foxirq3_direct
.no_direct
	ENDC
	ENDC
; --- Fall through to stock 3-frame wait if Mode 0 or if frame is not ready ---
	lda	dogyirq
	beq	.p2_nodogy
	jsr	latch_cont_joy
.p2_nodogy
	IFEQ	PAL
	jsr	startmus
	rtl
	ELSEIF

	lda	trans_flag
	cmp	#6
	beq	irqbit3
	jsr	startmus
	rtl

	ENDC

	shorta
	shorti
irqbit3	lda	noirqbit3
	bne	.doi3
	rtl
.doi3
	i16
	waithtime	50,70
	jsr	swap_hdma_ptrs
	IFEQ	SPEED_MODE-1
	jsr	setbg2vofs
	ENDC
irqbit3_direct
	IFNE	UNIFIED_BUILD
	ramnastyoff
	lda.l	w_fullres
	beq	.i3u_notfr
	jsr	do_oam_cgram_dma
	bra	irqbit3_postdma
.i3u_notfr
	; Commit BG2 OPT + BG2VOFS first (dead-center VBlank, V~253) before OAM/comms overlay DMA
	; so Half-Res Fullscreen portrait/text uploads can never push BG2VOFS past V=0!
	jsl	dmabg2voffsets_l
	lda.l	hr_mode_active
	beq	.i3u_oam_norm
	jsl	hr_irq_oam_comm_dma_l
	bra	.i3u_oam_done
.i3u_oam_norm
	dmaoaram	0,0,spriteblk,328
.i3u_oam_done
	jsr	do_cgram_flash_dma
irqbit3_postdma
	lda.l	w_fullres
	beq	.i3u_no_async
	lda	trans_flag
	cmp	#6
	bne	.i3u_no_async
	lda	allow_async_h2
	beq	.i3u_no_async
	lda	gsu_async_active
	bne	.i3u_no_async
	lda	m_sfr
	and	#$20
	bne	.i3u_no_async
	stz	allow_async_h2
	jsl	mclrfull_start_l
.i3u_no_async
	irqnastyon
	ELSEIF
	IFNE	SRAM_DB
	ramnastyoff
	ENDC
	IFNE	SINGLE_VBLANK_DMA
	jsr	do_oam_cgram_dma
	ELSEIF
	IFNE	HALF_RES_30FPS
	lda.l	hr_mode_active
	beq	.i3_oam_norm
	IFEQ	SRAM_DB
	ramnastyoff
	ENDC
	jsl	hr_irq_oam_comm_dma_l
	IFEQ	SRAM_DB
	irqnastyon
	ENDC
	bra	.i3_oam_done
.i3_oam_norm
	dmaoaram	0,0,spriteblk,328
.i3_oam_done
	ELSEIF
	dmaoaram	0,0,spriteblk,328
	ENDC
	IFNE	WIDE_256
	jsl	dmabg2voffsets_l
	ELSEIF
	dmavram		0,bg2offsets+32,bg2voffsbak,64  ;DMA bg2 v offsets
	ENDC
	dmacgram	0,0,pal0palette,8*32		;DMA palette 0-7
	ENDC
irqbit3_postdma
	IFEQ	SRAM_DB
	IFNE	SPEED_MODE
	lda	trans_flag
	cmp	#6
	bne	.no_async_h2
	lda	allow_async_h2
	beq	.no_async_h2
	lda	gsu_async_active
	bne	.no_async_h2
	lda	m_sfr
	and	#$20
	bne	.no_async_h2
	stz	allow_async_h2
	IFNE	SINGLE_VBLANK_DMA
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	beq	.do_split_clr
	ENDC
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	beq	.do_split_clr
	ENDC
	IFNE	HIRES_512X384
	lda.l	w_hires
	bne	.no_async_h2		; Mode 5 manages clears synchronously per pass
	bra	.do_split_clr
	ENDC
	jsl	mclrfull_start_l
	bra	.no_async_h2
.do_split_clr
	ENDC
	jsl	clrhalf2_start_l
.no_async_h2
	ENDC
	ENDC

	IFEQ	SINGLE_VBLANK_DMA
	lda	flashtunnelon
	beq	.skip
	IFEQ	rngmode-2
	lda	rand
	ELSEIF
	jsr	irqrand
	ENDC
	cmp	#((20)*255)/100		;20% chance of a flash
	bcs	.skip
	dmacgram	0,0,redtunnel,64
.skip
	lda	flashbg
	beq	.skipt
	IFEQ	rngmode-2
	lda	rand
	ELSEIF
	jsr	irqrand
	ENDC
	cmp	#((2)*255)/100		;2% chance of a flash
	bcs	.skipt
	dmacgram	0,5*16,thundercol,32
	IFNE	RUMBLE
	queue_rumble	4,4,3
	ENDC
.skipt
	IFNE	shieldboostcolorbox
;!! Unnecessary color writes to palette line 2.
; These are the exact same as colors that are already
; loaded into CGRAM in most level palettes,
; and are used for the "colored boxes" that
; are used in the shield/boost box translucency effect.
; Removing this frees up line 2 of CGRAM for more background
; color palettes, if shieldboostcolorbox is off.
	lda	#2*16+4
	sta	cgadd
	lda	shieldup
	beq	.nope
	lda	#$e0 ; shield power-up meter color lo byte
	sta	cgdata
	lda	#$7e ; shield power-up meter color hi byte
	sta	cgdata
	bra	.conti
.nope
	lda	#$1f
	sta	cgdata
	stz	cgdata
	ENDC
.conti
	ENDC
	IFNE	SRAM_DB
	irqnastyon
	ENDC
	ENDC

	lda	bg3scrollflag
	beq	.nobg3
	lda	bg3scroll		;BG3 scroll
	sta	bg3hofs
	lda	bg3scroll+1
	sta	bg3hofs
.nobg3
	IFEQ	SPEED_MODE
	jsr	setbg2vofs
	ENDC

	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	beq	.i3_nb_norm
	lda	#$60
	sta	bg12nba
	bra	.i3_nb_done
.i3_nb_norm
	ENDC
	IFNE	HIRES_512X384
	lda.l	w_hires
	beq	.i3_nb_noh5
	lda	#$60
	sta	bg12nba
	bra	.i3_nb_done
.i3_nb_noh5
	ENDC
	lda	vmap1+1			;Double buffer screen
	lsr	a
	lsr	a
	lsr	a
	lsr	a
	ora	#(vchr_physback>>12)<<4
	sta	bg12nba
.i3_nb_done

	jsr	setwindowpri

	jsr	startmus		;Music

.wait_joyauto
	lda	hvbjoyr
	and	#1
	bne	.wait_joyauto

	IFEQ	mouseon		;if mouseon = 0
	a16
	lda	joy1l
	eor	cont0l
	and	joy1l
	sta	trig0
	jsr	getcont0
	a8
	lda	cont1
	sta	cont1l
	lda	contl1
	sta	contl1l
	lda	joy2l
	sta	contl1
	lda	joy2h
	sta	cont1
	endc
	
	IFNE	mouseon		;if mouseon=1
	a16
	lda	joy1l
	eor	cont0l
	and	joy1l
	sta	trig0
	jsr	getcont0
	lda	cont1
	sta	cont1l
	jsr	mouse_read
	endc

	IFNE	nttpad
	IFEQ	nttpad-1
; controller port 1
ntt_port = 0
	ENDC
	IFEQ	nttpad-2
; controller port 2
ntt_port = 1
	ENDC
; Poll NTT Data Pad
	a8
	IFEQ	nttpad-2
	IFNE	mouseon
	lda	mouse_con1
	lbne	.skipnttpoll
	ENDC
	ENDC	nttpad-2
	IFNE	RUMBLE
; This has to be done to keep rumble from borking the controller read
	lda	#$01
	sta	JOYSER0	; Reset Data Counter
	nop
	nop
	stz	JOYSER0
	nop
	nop
;	ldx	#16
;.nttpoll
;	bit JOYSER0+ntt_port
;	dex
;	bne	.nttpoll
	REPT	16	; unrolled version of the same loop
	bit	JOYSER0+ntt_port
	ENDR
	ENDC
	stz	ntttrig+0
	stz	ntttrig+1
	stz nttread+0
	stz nttread+1

;	ldx #16
;.startlp
;	lda JOYSER0+ntt_port
;	lsr a ; shift into carry
;	ror nttread+1 ; rotate carry into nttread, shift
;	ror nttread+0 ; rotate carry into nttread, shift
;	dex
;	bne .startlp
	REPT	16	; unrolled version of the same loop
	lda JOYSER0+ntt_port
	lsr a ; shift into carry
	ror nttread+1 ; rotate carry into nttread, shift
	ror nttread+0 ; rotate carry into nttread, shift
	ENDR

	a16
	lda	nttread
	eor nttlast
	and nttread
	sta ntttrig

	lda	nttread
	sta	nttlast
	a8
.skipnttpoll
	ENDC	;nttpad

	jsr	setinidisp

	ldx	vmap1			;Bitmap double buffering
	ldy	vmap2
	stx	vmap2
	sty	vmap1

	stz	trans_flag
	rtl

	IFNE	SINGLE_VBLANK_DMA
	shorta
	longi
do_oam_cgram_dma
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	beq	.docd_nom3
	jsl	m3_oam_cgram_dma_l
	rts
.docd_nom3
	ENDC
	IFNE	HIRES_512X384
	lda.l	w_hires
	beq	.docd_noh5
	jsl	h5_oam_cgram_dma_l
	rts
.docd_noh5
	ENDC
	IFNE	FULL_RES_256X224
	dmaoaram	0,0,spriteblk,544
	jsl	dmabg2voffsets_l
	ELSEIF
	dmaoaram	0,0,spriteblk,328
	dmavram		0,bg2offsets+32,bg2voffsbak,64  ;DMA bg2 v offsets
	ENDC
do_cgram_flash_dma
	dmacgram	0,0,pal0palette,8*32		;DMA palette 0-7
	lda	flashtunnelon
	beq	.docd_nft
	IFEQ	rngmode-2
	lda	rand
	ELSEIF
	jsr	irqrand
	ENDC
	cmp	#((20)*255)/100		;20% chance of a flash
	bcs	.docd_nft
	dmacgram	0,0,redtunnel,64
.docd_nft
	lda	flashbg
	beq	.docd_nfb
	IFEQ	rngmode-2
	lda	rand
	ELSEIF
	jsr	irqrand
	ENDC
	cmp	#((2)*255)/100		;2% chance of a flash
	bcs	.docd_nfb
	dmacgram	0,5*16,thundercol,32
	IFNE	RUMBLE
	queue_rumble	4,4,3
	ENDC
.docd_nfb
	IFNE	shieldboostcolorbox
	lda	#2*16+4
	sta	cgadd
	lda	shieldup
	beq	.docd_nsu
	lda	#$e0 ; shield power-up meter color lo byte
	sta	cgdata
	lda	#$7e ; shield power-up meter color hi byte
	sta	cgdata
	bra	.docd_done
.docd_nsu
	lda	#$1f
	sta	cgdata
	stz	cgdata
	ENDC
.docd_done
	IFNE	UNIFIED_BUILD
	lda.l	ws_title_pal_dirty
	beq	.docd_nowst
	jsl	ws_title_pal_dma_l
.docd_nowst
	ENDC
	rts
	ENDC

;--------------------------------------------------------------------------
; Swap all HDMA table pointers before V=0 so hardware latches new buffers.
; MUST stay 100% inside WRAM $7E (xroutines) — called before ramnastyoff while
; GSU may hold RON=1 (jumping to Bank $20 ROM crashes real GSU-2 / Base SlowROM!).
	shorta
	longi
swap_hdma_ptrs
	IFNE	HIRES_512X384
	lda.l	w_hires
	beq	.sh_h5_go
	lda.l	h5_field
	beq	.sh_h5_go
	rts				; 30p Field 1 (frozen scene): hold exact Field 0 BG2HOFS & window!
.sh_h5_go
	ENDC
	ldx	hdmabg2hofs1
	ldy	hdmabg2hofs2
	stx	hdmabg2hofs2
	sty	hdmabg2hofs1
	sty	ch2addra1tl

	lda	bg2vofsoverride
	bne	.novofsswap
	IFNE	HIRES_512X384
	lda.l	w_hires
	bne	.novofsswap		; Mode 5 owns Ch 4 BG2VOFS interlace HDMA!
	ENDC
	ldx	hdmabg2vofs1
	ldy	hdmabg2vofs2
	stx	hdmabg2vofs2
	sty	hdmabg2vofs1
	sty	ch4addra1tl
.novofsswap
	IFNE	INTERP_60FPS
	lda.l	interp_midframe
	beq	.sh_swap_win
	ldx	hdmacirclebuf1
	stx	ch3addra1tl
	rts
.sh_swap_win
	ENDC
	jmp	window_buffer



;--------------------------------------------------------------------------
	shorta
	longi
setbg2vofs	a8
	lda	bg2vofsoverride
	beq	.ok
	IFEQ	SPEED_MODE-1
	; Paired $2110/$210F writes share the single PPU bgofs_latch; wait clear
	; of the H~278 HDMA window (where Ch2 writes $210F) on active scanlines.
	lda	stat78r
.wh	a8
	lda	slhvr
	lda	ophctr
	xba
	lda	ophctr
	xba
	a16
	and	#%111111111
	cmp	#235
	bcc	.hsafe
	IFNE	HALF_RES_30FPS
	cmp	#335
	ELSEIF
	cmp	#315
	ENDC
	bcc	.wh
.hsafe	a8
	ENDC
	lda	bg2vofsreq
	sta	bg2vofs
	lda	bg2vofsreq+1
	sta	bg2vofs
	lda	bg2hofsreq
	sta	bg2hofs
	lda	bg2hofsreq+1
	sta	bg2hofs
.ok	rts

;--------------------------------------------------------------------------
	shorta
setinidisp	lda	fadedir		;Set inidisp
	lbeq	.done
	bpl	.fadeup
.fadedown	cmp	#-2
	beq	.qfadedown
	cmp	#-3
	beq	.sfadedown
.fade1	lda	fade
.setdown	beq	.off
	dec	a
	beq	.off
	sta.l	xinidisp1
	sta.l	xinidisp2
	sta.l	xinidisp1a
	sta	fade
	bra	.done
.off	lda	#$80
	sta.l	xinidisp1
	sta.l	xinidisp2
	sta.l	xinidisp1a
	stz	fadedir
	stz	fade
	bra	.done
.sfadedown	lda	gameframe
	and	#1
	beq	.fade1
	rts
.qfadedown	lda	fade
	beq	.off
	dec	a
	beq	.off
	bra	.setdown
.fadeup	cmp	#2
	beq	.qfadeup
	lda	fade
.setup	cmp	#15
	beq	.on
	inc	a
	sta.l	xinidisp1
	sta.l	xinidisp2
	sta.l	xinidisp1a
	sta	fade
	bra	.done
.on	stz	fadedir
	lda	#15
	sta	fade
	bra	.done
.qfadeup	lda	fade
	cmp	#15
	beq	.on
	inc	a
	cmp	#15
	beq	.on
	inc	a
	bra	.setup
.done
	rts

;-----------------------------------------------------------------------
	shorta
	longi
getcont0	a8
	lda	cont0		;store old one
	sta	cont0l
	lda	contl0
	sta	contl0l

	lda	c_type
	and	#3
	asl	a
	xba
	lda	#0
	xba
	tax
	lda	joy1l
	and	#$F0	; mask out controller ID bits (e.g. NTT data pad)
	jmp	(.conttab,x)
.conttab	dw	typea&WM
	dw	typeb&WM
	dw	typec&WM
	dw	typed&WM
typea	;lda	joy1l
	sta	contl0
	lda	joy1h
	sta	cont0
	rts

typeb	;lda	joy1l
	sta	contl0
	lda	joy1h
	and	#%11000000
	lsr	a
	lsr	a
	lsr	a
	lsr	a
	lsr	a
	lsr	a
	xba
	lda	#0
	xba
	tax
	lda	joy1h
	and	#%00111111
	ora.l	typey_b,x  ;nmitemp
	sta	cont0
	rts

typec	;lda	joy1l
	sta	contl0
	lda	joy1h
	and	#%00001100
	lsr	a
	lsr	a
	xba
	lda	#0
	xba
	tax
	lda.l	typeu_d,x
	sta	nmitemp
	lda	joy1h
	and	#%11110011
	ora	nmitemp
	sta	cont0
	rts

typed	;lda	joy1l
	sta	contl0
	lda	joy1h
	and	#%00001100
	lsr	a
	lsr	a
	xba
	lda	#0
	xba
	tax
	lda.l	typeu_d,x
	sta	nmitemp
	lda	joy1h
	and	#%00110011
	ora	nmitemp
	pha
	lda	joy1h
	and	#%11000000
	lsr	a
	lsr	a
	lsr	a
	lsr	a
	lsr	a
	lsr	a
	xba
	lda	#0
	xba
	tax
	lda.l	typey_b,x
	sta	nmitemp
	pla
	ora	nmitemp
	sta	cont0
	rts

typey_b	db	%00000000,%10000000,%01000000,%11000000
typeu_d	db	%00000000,%00001000,%00000100,%00001100


;-----------------------------------------------------------------------
seqscroll	php
	a8
	lda	bg1hofsbak
	sta	bg1hofs
	lda	bg1hofsbak+1
	sta	bg1hofs
	lda	bg1vofsbak
	sta	bg1vofs
	lda	bg1vofsbak+1
	sta	bg1vofs

	lda	bg2hofsbak
	sta	bg2hofs
	lda	bg2hofsbak+1
	sta	bg2hofs
	lda	bg2vofsbak
	sta	bg2vofs
	lda	bg2vofsbak+1
	sta	bg2vofs

	lda	bg3hofsbak
	sta	bg3hofs
	lda	bg3hofsbak+1
	sta	bg3hofs
	lda	bg3vofsbak
	sta	bg3vofs
	lda	bg3vofsbak+1
	sta	bg3vofs

	ai16
	lda	bg1hofsbak
	ldx	bg1hofsreq
	ldy	#bg1xspd
	jsr	ramchase
	sta	bg1hofsbak
	lda	bg1vofsbak
	ldx	bg1vofsreq
	ldy	#bg1yspd
	jsr	ramchase
	sta	bg1vofsbak

	lda	bg2hofsbak
	ldx	bg2hofsreq
	ldy	#bg2xspd
	jsr	ramchase
	sta	bg2hofsbak
	lda	bg2vofsbak
	ldx	bg2vofsreq
	ldy	#bg2yspd
	jsr	ramchase
	sta	bg2vofsbak

	lda	bg3hofsbak
	ldx	bg3hofsreq
	ldy	#bg3xspd
	jsr	ramchase
	sta	bg3hofsbak
	lda	bg3vofsbak
	ldx	bg3vofsreq
	ldy	#bg3yspd
	jsr	ramchase
	sta	bg3vofsbak
.skipe
	plp
	rts

seqwindow	php

	plp
	rts


;-----------------------------------------------------------------------
seqtext	php
	a8i16
	lda	bgflags
	bit	#bgf_text
	bne	.do
	plp
	rts
.do
	ldx	seq_tptr
	ldy	seq_vm
	sty	vmaddl
.lp
	lda.l	seq_buffer,x
	inx
	cmp	#0
	beq	.end
	cmp	#1
	bne	.notpos
	a16
	lda.l	seq_buffer,x
	inx
	inx
	clc
	adc	#0e000h/2
	sta	vmaddl
	tay
	a8
	bra	.lp
.notpos
	a16
	and	#0ffh
	phx
	tax
	lda.l	etesttrans-32,x
	and	#0ffh
	plx
	ora	#1<<13
	clc
	adc	#256
	sta	vmdatal
	a8
	iny
	sty	seq_vm
	stx	seq_tptr
	plp
	rts
.end
	lda	bgflags
	and	#~bgf_text
	sta	bgflags
	plp
	rts

;-----------------------------------------------------------------------
	longa
	longi
ramchase
	stx	nmitemp
	cmp	nmitemp
	sty	nmitemp
	beq	.nc
	bmi	.pos
	sec
	sbc	nmitemp
	bra	.nc
.pos	clc
	adc	nmitemp
.nc
	rts

;-----------------------------------------------------------------------
startmus	php
	ai8
	lda	bgmcnt
	beq	.start
	dec	a
	beq	.check
	bra	.trig3
.start	lda	bgm_music
	sta	apu_port0
	inc	bgmcnt
	bra	.trig3
.check	lda	apu_port0
	cmp	bgm_music
	bne	.start
	stz	apu_port0
	inc	bgmcnt
.trig3

	lda	sdpck3		;check last sound
	beq	.sndp040
	cmp	apu_port3
	bne	.reject

	stz	sdpck3
	stz	apu_port3
.sndp040
	lda	pausesnd
	bne	.pause

	ldx	sdgpt3
	cpx	sdspt3
	beq	.ret
	lda	sdport3,x
	sta	apu_port3
	sta	sdpck3
	lda	sdgpt3
	inc	a
	and	#15
	sta	sdgpt3
.ret	plp
	rts
.reject
	plp
	rts

.pause
	sta	apu_port3
	sta	sdpck3
	stz	sdspt3
	stz	sdgpt3
	stz	pausesnd
	plp
	rts


;-----------------------------------------------------------------------
	IFEQ	rngmode-2

	ELSEIF
irqrand	lda	rand
	clc
	sbc	rand+1
	sta	rand+1
	sbc	rand+2
	sta	rand+2
	sbc	rand+3
	sta	rand+3
	sbc	rand
	sta	rand
	rts
	ENDC
;-----------------------------------------------------------------------
	shorta
	longi
setwindowpri
	IFNE	HIRES_512X384
	lda.l	w_hires
	beq	.swp_noh5
	lda	#$03			; Mode 5 requires TS=BG1|BG2, color math OFF!
	sta	ts
	stz	cgswsel
	stz	cgadsub
	stz	w12sel
	stz	w34sel
	stz	wbglog
	lda	#%1100
	sta	wobjlog
	stz	tmw
	rts
.swp_noh5
	ENDC
	ldx	windowptr		;Set window values
	beq	.noreq
	cpx	#wa_wipe*wm_sizeof+windowarray
	IFNE	WIDE_256
	lbeq	.wipe
	ELSEIF
	beq	.wipe
	ENDC
	lda	wm_cgadsub,x
	sta	cgadsub
	lda	wm_coldata,x
	beq	.nowrite
	sta	coldata
	bra	.notindiv
.nowrite	lda	wm_coldata_r,x
	and	#%11111
	ora	#%100000
	sta	coldata
	lda	wm_coldata_g,x
	and	#%11111
	ora	#%1000000
	sta	coldata
	lda	wm_coldata_b,x
	and	#%11111
	ora	#%10000000
	sta	coldata
.notindiv	lda	wm_ts,x
	sta	ts
	lda	wm_cgswsel,x
	bit	#%110000
	bne	.window
	ora	#%00010000
	sta	cgswsel
	lda	#%10000000
	sta	wobjsel		; enable window 2
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	beq	.wh23_192
	stz	wh2
	lda	#255
	sta	wh3
	bra	.donereq
.wh23_192
	ENDC
	IFNE	HALF_RES_WIDE
	IFNE	UNIFIED_BUILD
	lda.l	hr_wide_active
	ELSEIF
	lda.l	hr_mode_active
	ENDC
	beq	.wh23_hw192
	stz	wh2
	lda	#255
	sta	wh3
	bra	.donereq
.wh23_hw192
	ENDC
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	beq	.wh23_m3_192
	stz	wh2
	lda	#255
	sta	wh3
	bra	.donereq
.wh23_m3_192
	ENDC
	lda	#16
	sta	wh2
	lda	#256-16
	sta	wh3
	bra	.donereq
.window	sta	cgswsel
	lda	#%00100000
	sta	wobjsel		; enable window 1
	bra	.donereq
.noreq
	lda	#%00000010
	sta	cgswsel
	lda	#%01010000
	sta	cgadsub
	lda	#%11100000
	sta	coldata
	lda	#%111
	sta	ts
.donereq
	stz	w12sel
	stz	w34sel
	stz	wbglog
	lda	#%1100
	sta	wobjlog
	stz	tmw
	rts
.wipe
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	beq	.wipe_192
	stz	wh2
	lda	#255
	sta	wh3
.wipe_192
	ENDC
	IFNE	HALF_RES_WIDE
	IFNE	UNIFIED_BUILD
	lda.l	hr_wide_active
	ELSEIF
	lda.l	hr_mode_active
	ENDC
	beq	.wipe_hw192
	stz	wh2
	lda	#255
	sta	wh3
.wipe_hw192
	ENDC
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	beq	.wipe_m3_192
	stz	wh2
	lda	#255
	sta	wh3
.wipe_m3_192
	ENDC
	lda	#%10111011
	sta	w12sel
	lda	#%10111011
	sta	w34sel
	lda	#%00001011
	sta	wobjsel
	lda	wm_wbglog,x		;#%01010101
	sta	wbglog
	and	#%11
	sta	wobjlog
	lda	#1+2+4+8+16
	sta	tmw
	stz	cgadd
	stz	cgdata
	stz	cgdata
	rts

;--------------------------------------------------------------------------------------
window_buffer	php
	a16
	ldx	hdmacirclebuf1		;Double buffer windows
	lda	hdmacirclebuf2
	stx	hdmacirclebuf2
	sta	hdmacirclebuf1
	sta	ch3addra1tl
	a8
	lda	whichcircle
	eor	#1
	sta	whichcircle
	plp
	rts



