;***************************************************************************
;*                                                                         *
;*                                StarFox                                  *
;*                              -----------                                *
;*                                                                         *
;*                           SuperNES version.                             *
;*                                                                         *
;*                           Argonaut Software.                            *	   
;*                                                                         *
;*_________________________________________________________________________*
;*                                                                         *
;*  File : sprites.asm                                                     *
;*                                                                         *
;*_________________________________________________________________________*
;*                                                                         *
;*  Descr : Sprite routines                                                *
;*                                                                         *
;*_________________________________________________________________________*
;*                                                                         *
;*  Date created : 18/03/1992                                              *
;*                                                                         *
;*_________________________________________________________________________*
;*                                                                         *
;*  Author: Krister Wombell                                                *
;*                                                                         *
;***************************************************************************

	PUBLIC	init_sprites_l
	IFNE	SINGLE_VBLANK_DMA
	PUBLIC	do_sprites_l
	ENDC



init_sprites_l
	php
	a8i16
	stz	crosshairon
	stz	stageclear
	stz	stagecnt
	stz	scramble

	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	beq	.ispr_nom3
	decvramnotrans	0,vobj_m3_base,sprites,4*k
	bra	.ispr_done
.ispr_nom3
	ENDC
	IFNE	HIRES_512X384
	lda.l	w_hires
	beq	.ispr_noh5
	decvramnotrans	0,vobj_h5_base,sprites,4*k
	bra	.ispr_done
.ispr_noh5
	ENDC
	decvramnotrans	0,vobj_base,sprites,4*k
.ispr_done
	ldx	#(128*4+128/4)-1		; clear the buffer
.lp2	stz	spriteblk,x
	dex
	bpl	.lp2
	; Move all 128 unused OAM sprites off-screen (Y=$E0) so tile $00 never renders at (0,0)
	lda	#$e0
	ldx	#0
.lp2y	sta	spriteblk+1,x
	inx
	inx
	inx
	inx
	cpx	#128*4
	bne	.lp2y
	dmaoaram	0,0,spriteblk,(128*4)+(128/4)	; clear all oram
	plp
	rtl


do_sprites_l
	a8i16
	lda	dogyirq
	bne	.skipsprites
	ldx	#0
	stx	spritespos
	stx	mespos
	stx	mesendpos

	lda	stayblack
	inc	a
	bne	.nodo
	lda	spr_meters
	beq	.nodo

	jsr	do_spec_weap
	jsr	do_crosshair

	jsr	do_lives

	jsr	do_shield
	jsr	do_enemy
	jsr	do_arrows
	IFEQ	hidehudonbossdeath
	jsr	prt_stageclear
	ENDC
.nodo
	IFNE	hidehudonbossdeath
	jsr	prt_stageclear
	ENDC
	jsr	do_1credit
	a8
	lda	doingwipe
	bne	.skipsc
	jsr	prt_scramble
.skipsc
	jsr	do_stage

	IFNE	UNIFIED_BUILD
	a8
	lda.l	ws_title_vscale
	beq	.ds_nowst
	jsl	ws_title_sprites_l
.ds_nowst
	ENDC

	jsr	reset_sprites
.skipsprites	rtl


;------------------------------
reset_sprites_l
	jsr	reset_sprites
	rtl

reset_sprites
	a16
	lda	#328
	sec
	sbc	spritespos
	bmi	.end
	beq	.done
	cmp	#40
	bcc	.slide
	tax			; X = byte count (>= 40); Y preserved
	lda.l	hdmaen_gc
	and	#$00ff
	beq	.dma		; Non-HDMA frames use Ch 5 fixed ROM->WMDATA DMA
.slide
	; Computed-jump unrolled sta #$e0e0 slide for active-HDMA frames or <40B tails (preserves Y)
	lda	spritespos
	lsr	a
	clc
	adc	spritespos
	adc	#(.stz_slide-1)&WM	; C=0 guaranteed since 3*(spritespos>>1) <= 489
	pha
	lda	#$e0e0			; move unused sprites off-screen (Y=$E0)
	rts
.done	rts
.end	a8
	stratdebug
	rts
.dma
	; Non-HDMA path: Ch 5 fixed-source ROM $00 -> WMDATA ($2180) DMA (8 mc/byte)
	longa
	phb
	phk
	plb			; DB = PB ($03): mirrors $2180-$435F, low WRAM, and ROM
	a8
	lda	stat78r
.vw_spr
	lda	slhvr
	lda	opvctr
	xba
	lda	opvctr
	xba
	and	#1
	bne	.vw_spr
	xba
	cmp	#2
	bcc	.vw_spr
	cmp	#252
	bcs	.vw_spr
	IFNE	FULL_RES_256X224
	pha
	lda.l	w_fullres
	beq	.spr_v192
	pla
	cmp	#gameVW_Pos_full-3
	bcc	.vok_spr
	cmp	#gameVW_Pos_full+1
	bcc	.vw_spr
	bra	.vok_spr
.spr_v192
	pla
	ENDC
	IFNE	HALF_RES_WIDE
	pha
	IFNE	UNIFIED_BUILD
	lda.l	hr_wide_active
	beq	.spr_hw_192
	pla
	cmp	#gameVW_Pos_hrw-3
	bcc	.vok_spr
	cmp	#gameVW_Pos_hrw+1
	bcc	.vw_spr
	bra	.vok_spr
.spr_hw_192
	pla
	ELSEIF
	lda.l	hr_mode_active
	bne	.spr_hw_act
	pla
	cmp	#gameVW_Pos_192-3
	bcc	.vok_spr
	cmp	#gameVW_Pos_192+1
	bcc	.vw_spr
	bra	.vok_spr
.spr_hw_act
	pla
	ENDC
	ENDC
	cmp	#gameVW_Pos-3
	bcc	.vok_spr
	cmp	#gameVW_Pos+1
	bcc	.vw_spr
.vok_spr
	a16
	php
	sei			; Guard WMADD & Ch 5 regs against IRQ
	stx	ch5dataddrl	; $4355-$4356 = byte count
	lda	spritespos
	clc
	adc	#spriteblk&WM
	sta	wmaddl		; $2181-$2182 = WRAM low/mid address
	lda	#$8008		; DMAP5 = $08 (fixed A->B, 1-reg), BBAD5 = $80 (WMDATA $2180)
	sta	ch5params
	lda	#.dma_offscreen&WM
	sta	ch5addra1tl	; $4352-$4353 = ROM $E0 byte source
	a8
	stz	wmaddh		; $2183 = bank $7E mirror
	lda	#.dma_offscreen>>16
	sta	ch5atbank	; $4354 = ROM source bank (A-bus MUST be ROM, never WRAM->WMDATA)
	lda	#$20
	sta	mdmaen		; $420B = trigger Channel 5 DMA
	plp			; restores a16 (M=0) and caller IRQ state
	plb
	longa
	rts

.dma_offscreen	db	$e0
_rs_off	=	0
.stz_slide
	REPT	164
	sta	spriteblk+_rs_off
_rs_off	=	_rs_off+2
	ENDR
	rts


do_lives	ai16
	ldx	spritespos
	ldaspr	03dh,pri2
	sta	spriteblk+2,x
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	beq	.lv_192
	lda	#$0a0c
	sta	spriteblk,x
	ldaspr	062h,pri2
	sta	spriteblk+6,x
	lda	#$0a14
	sta	spriteblk+4,x
	bra	.lv_cnt
.lv_192
	ENDC
	IFNE	HALF_RES_WIDE
	IFNE	UNIFIED_BUILD
	lda.l	hr_wide_active
	ELSEIF
	lda.l	hr_mode_active
	ENDC
	and	#$00ff
	beq	.lv_hw192
	lda	#$110c
	sta	spriteblk,x
	ldaspr	062h,pri2
	sta	spriteblk+6,x
	lda	#$1114
	sta	spriteblk+4,x
	bra	.lv_cnt
.lv_hw192
	ENDC
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	and	#$00ff
	beq	.lv_m3_192
	lda	#$110c
	sta	spriteblk,x
	ldaspr	062h,pri2
	sta	spriteblk+6,x
	lda	#$1114
	sta	spriteblk+4,x
	bra	.lv_cnt
.lv_m3_192
	ENDC
	IFNE	HIRES_512X384
	lda.l	w_hires
	and	#$00ff
	beq	.lv_h5_192
	lda	#$110c
	sta	spriteblk,x
	ldaspr	062h,pri2
	sta	spriteblk+6,x
	lda	#$1114
	sta	spriteblk+4,x
	bra	.lv_cnt
.lv_h5_192
	ENDC
	lda	#livesPos1
	sta	spriteblk,x

	ldaspr	062h,pri2
	sta	spriteblk+6,x
	lda	#livesPos2
	sta	spriteblk+4,x
.lv_cnt

	lda	lives
	and	#$ff
	bne	.ok
	lda	#1
.ok	dec	a
	sta	x1

	ldaspr	063h,pri2
	clc
	adc	x1
	sta	spriteblk+10,x
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	beq	.lv3_192
	lda	#$0a1c
	bra	.lv3_st
.lv3_192
	ENDC
	IFNE	HALF_RES_WIDE
	IFNE	UNIFIED_BUILD
	lda.l	hr_wide_active
	ELSEIF
	lda.l	hr_mode_active
	ENDC
	and	#$00ff
	beq	.lv3_hw192
	lda	#$111c
	bra	.lv3_st
.lv3_hw192
	ENDC
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	and	#$00ff
	beq	.lv3_m3_192
	lda	#$111c
	bra	.lv3_st
.lv3_m3_192
	ENDC
	IFNE	HIRES_512X384
	lda.l	w_hires
	and	#$00ff
	beq	.lv3_h5_192
	lda	#$111c
	bra	.lv3_st
.lv3_h5_192
	ENDC
	lda	#livesPos3
.lv3_st	sta	spriteblk+8,x

	txa
	clc
	adc	#12
	sta	spritespos
	rts


do_shield	ai16 
; This is the "Shield" text sprite, for 
; the actual meter go to mdamagemeter in MARIO\MDRAWLIS.MC.
; The boost meter is also in there under mboostmeter.
	ldx	spritespos
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	beq	.sh_192
	lda	#$c60c
	sta	spriteblk,x
	lda	#$c614
	sta	spriteblk+4,x
	lda	#$c61c
	sta	spriteblk+8,x
	lda	#$c624
	sta	spriteblk+12,x
	bra	.sh_tiles
.sh_192
	ENDC
	IFNE	HALF_RES_WIDE
	IFNE	UNIFIED_BUILD
	lda.l	hr_wide_active
	ELSEIF
	lda.l	hr_mode_active
	ENDC
	and	#$00ff
	beq	.sh_hw192
	lda	#$bc0c
	sta	spriteblk,x
	lda	#$bc14
	sta	spriteblk+4,x
	lda	#$bc1c
	sta	spriteblk+8,x
	lda	#$bc24
	sta	spriteblk+12,x
	bra	.sh_tiles
.sh_hw192
	ENDC
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	and	#$00ff
	beq	.sh_m3_192
	lda	#$b70c
	sta	spriteblk,x
	lda	#$b714
	sta	spriteblk+4,x
	lda	#$b71c
	sta	spriteblk+8,x
	lda	#$b724
	sta	spriteblk+12,x
	bra	.sh_tiles
.sh_m3_192
	ENDC
	IFNE	HIRES_512X384
	lda.l	w_hires
	and	#$00ff
	beq	.sh_h5_192
	lda	#$b70c
	sta	spriteblk,x
	lda	#$b714
	sta	spriteblk+4,x
	lda	#$b71c
	sta	spriteblk+8,x
	lda	#$b724
	sta	spriteblk+12,x
	bra	.sh_tiles
.sh_h5_192
	ENDC
	lda	#ShieldTextPos1
	sta	spriteblk,x
	lda	#ShieldTextPos2
	sta	spriteblk+4,x
	lda	#ShieldTextPos3
	sta	spriteblk+8,x
	lda	#ShieldTextPos4
	sta	spriteblk+12,x
.sh_tiles
	ldaspr	04bh,pri2
	sta	spriteblk+2,x
	ldaspr	04ch,pri2
	sta	spriteblk+6,x
	ldaspr	04dh,pri2
	sta	spriteblk+10,x
	ldaspr	04eh,pri2
	sta	spriteblk+14,x
	txa
	clc
	adc	#16
	sta	spritespos
.off	rts




;----------------------------------------------
; returns xs and ys (8 bit) screen coordinates
; pass x pointing to the alien

rotproj_l
	php
	a16
	stz	x1
	stz	y1
	stz	z1
	stz	x2
	stz	y2
	stz	z2


	a8
	stz	x1
	stz	y1
	lda	#-30
	sta	z1


	lda	al_rotx,x
	jsl	rotate_8yz_l
	lda	x2
	sta	x1
	lda	y2
	sta	y1
	lda	z2
	sta	z1

	lda	al_roty,x
	jsl	rotate_8xz_l

	a16
	lda	x2
	sexa
	clc
	adc	al_worldx,x
	sec
	sbc	viewposx
	sta.l	m_x1

	lda	y2
	sexa
	clc
	adc	al_worldy,x
	sec
	sbc	viewposy
	sta.l	m_y1

	lda	z2
	sexa
	clc
	adc	al_worldz,x
	sec
	sbc	viewposz
	sta.l	m_z1


	a8
	lda	#mwmatrotp16>>16
	ldx	#mwmatrotp16&$ffff
	jsl	runmario_l
	a16
	lda.l	m_bigx
	sta	x1
	lda.l	m_bigy
	sta.l	y1
	lda.l	m_bigz
	sta	z1

	ai8
	jsl	projectlog_l
	plp

	rtl




	longi
prt_scramble
	a8
	lda	scramble
	and	#$ff
	beq	.no
	dec	a
	sta	scramble
	lda	gameframe
	IFEQ	SPEED_MODE
	and	#7
	cmp	#3
	ELSEIF
	and	#15
	cmp	#6
	ENDC
	jae	.no
	a16
	ldy	spritespos
	sty	mespos
	lda	#$4848
	sta	tpx
	ldx	spritespos
	phx
	ldx	#scramblemes-sprsbase
	jsr	print_sprite_mes
	plx
	a16
.setred	lda	spriteblk+2,x
	ora	#2<<9
	sta	spriteblk+2,x
	inx
	inx
	inx
	inx
	cpx	spritespos
	bne	.setred
	ldy	spritespos
	sty	mesendpos
.no	rts


do_stage	a16
	lda	stagecnt
	bne	.dostage
	rts
.dostage	dec	a
	sta	stagecnt

	a16
	lda	stagecnt
	and	#7
	cmp	#3
	bcs	.setstage
	rts
.setstage
	lda	prttraining
	and	#$ff
	bne	.train

	ldy	spritespos
	sty	mespos

	IFEQ	GERMAN
	lda	#$4850
	ELSEIF
	lda	#$4850-8
	ENDC

	sta	tpx
	ldx	#stagemes-sprsbase
	jsr	print_sprite_mes

	lda	stage
	inc	a
	asl	a
	tax
	lda.l	stageptrs,x
	tax
	jsr	print_sprite_mes

	ldy	spritespos
	sty	mesendpos
	rts
.train	ldy	spritespos
	sty	mespos
	lda	#$4848
	sta	tpx
	ldx	#trainingmes-sprsbase
	jsr	print_sprite_mes
	ldy	spritespos
	sty	mesendpos
	rts

prt_stageclear
	a16
	lda	stageclear
	and	#$ff
	beq	.no
	ldy	spritespos
	sty	mespos
	lda	#$3020
	sta	tpx
	ldx	#stagemes-sprsbase
	jsr	print_sprite_mes
	lda	stage
	inc	a
	asl	a
	tax
	lda.l	stageptrs,x
	tax
	jsr	print_sprite_mes
	lda	tpx
	clc
	adc	#8
	sta	tpx
	ldx	#clearmes-sprsbase
	jsr	print_sprite_mes
	ldy	spritespos
	sty	mesendpos
.no	rts


	longa
	longi
print_sprite_mes
	ldy	spritespos
.loop	phx
	lda.l	sprsbase,x
	cmp	#-1
	lbeq	.end
	tax

	lda.l	sprsbase,x
	cmp	#-2
	bne	.whole
	lda.l	sprsbase+2,x
	sta.w	spriteblk+2,y
	lda.l	sprsbase+4,x
	sta.w	spriteblk+6,y
	lda	tpx
	sta.w	spriteblk,y
	lda	tpx
	clc
	adc	#$0800
	sta.w	spriteblk+4,y
	tya
	clc
	adc	#8
	tay
	lda	tpx
	clc
	adc	#$0008
	sta	tpx
	bra	.done
.whole
	sta.w	spriteblk+2,y
	lda.l	sprsbase+2,x
	sta.w	spriteblk+6,y
	lda.l	sprsbase+4,x
	sta.w	spriteblk+10,y
	lda.l	sprsbase+6,x
	sta.w	spriteblk+14,y

	lda	tpx
	sta.w	spriteblk,y
	lda	tpx
	clc
	adc	#$0008
	sta.w	spriteblk+4,y
	lda	tpx
	clc
	adc	#$0800
	sta.w	spriteblk+8,y
	lda	tpx
	clc
	adc	#$0808
	sta.w	spriteblk+12,y

	tya
	clc
	adc	#16
	tay
	lda	tpx
	clc
	adc	#$0010
	sta	tpx
.done	plx
	inx
	inx
	jmp	.loop
.end
	sty	spritespos
	plx
	rts

sprsbase

stagemes
	IFEQ	GERMAN
	dw	sspr-sprsbase
	dw	tspr-sprsbase
	dw	aspr-sprsbase
	dw	gspr-sprsbase
	dw	espr-sprsbase
	dw	dashspr-sprsbase
	dw	-1

	ELSEIF

	dw	espr-sprsbase
	dw	tspr-sprsbase
	dw	aspr-sprsbase
	dw	pspr-sprsbase
	dw	pspr-sprsbase
	dw	espr-sprsbase
	dw	dashspr-sprsbase
	dw	-1
	

	ENDC

scramblemes
	IFEQ	GERMAN	
	dw	sspr-sprsbase
	dw	cspr-sprsbase
	dw	rspr-sprsbase
	dw	aspr-sprsbase
	dw	mspr-sprsbase
	dw	bspr-sprsbase
	dw	lspr-sprsbase
	dw	espr-sprsbase
	dw	-1
	
	ELSEIF
	
	dw	spacespr-sprsbase
	dw	spacespr-sprsbase
	dw	spacespr-sprsbase
	dw	aspr-sprsbase
	dw	lspr-sprsbase
	dw	aspr-sprsbase
	dw	rspr-sprsbase
	dw	mspr-sprsbase
	dw	-1
	ENDC
	
clearmes
	IFEQ	GERMAN
	dw	cspr-sprsbase
	dw	lspr-sprsbase
	dw	espr-sprsbase
	dw	aspr-sprsbase
	dw	rspr-sprsbase
	dw	-1
	ELSEIF
	dw	espr-sprsbase
	dw	nspr-sprsbase
	dw	dspr-sprsbase
	dw	espr-sprsbase
	dw	-1
	ENDC

stageptrs	dw	lev0mes-sprsbase
	dw	lev1mes-sprsbase
	dw	lev2mes-sprsbase
	dw	lev3mes-sprsbase
	dw	lev4mes-sprsbase
	dw	lev5mes-sprsbase
	dw	lev6mes-sprsbase
	dw	lev7mes-sprsbase
	dw	lev8mes-sprsbase
	dw	lev9mes-sprsbase
	dw	lev10mes-sprsbase
	dw	lev11mes-sprsbase
	dw	lev12mes-sprsbase
	dw	lev13mes-sprsbase
lev0mes	dw	zerospr-sprsbase
	dw	-1
lev1mes	dw	onespr-sprsbase
	dw	-1
lev2mes	dw	twospr-sprsbase
	dw	-1
lev3mes	dw	threespr-sprsbase
	dw	-1
lev4mes	dw	fourspr-sprsbase
	dw	-1
lev5mes	dw	fivespr-sprsbase
	dw	-1
lev6mes	dw	sixspr-sprsbase
	dw	-1
lev7mes	dw	sevenspr-sprsbase
	dw	-1
lev8mes	dw	eightspr-sprsbase
	dw	-1
lev9mes	dw	ninespr-sprsbase
	dw	-1
lev10mes	dw	onespr-sprsbase
	dw	zerospr-sprsbase
	dw	-1
lev11mes	dw	onespr-sprsbase
	dw	onespr-sprsbase
	dw	-1
lev12mes	dw	onespr-sprsbase
	dw	twospr-sprsbase
	dw	-1
lev13mes	dw	onespr-sprsbase
	dw	threespr-sprsbase
	dw	-1

trainingmes	dw	tspr-sprsbase
	dw	rspr-sprsbase
	dw	aspr-sprsbase
	dw	ispr-sprsbase
	dw	nspr-sprsbase
	dw	ispr-sprsbase
	dw	nspr-sprsbase
	dw	gspr-sprsbase
	dw	-1

okmes	dw	smok1spr-sprsbase
	dw	smok2spr-sprsbase
	dw	-1

nomoremes	dw	smnm1spr-sprsbase
	dw	smnm2spr-sprsbase
	dw	smnm3spr-sprsbase
	dw	smnm4spr-sprsbase
	dw	-1

smco1spr	dw	$67+3<<12+spradd+1<<9,$68+3<<12+spradd+1<<9
	dw	$4f+3<<12+spradd,$4f+3<<12+spradd
smco2spr	dw	$69+3<<12+spradd+1<<9,$6a+3<<12+spradd+1<<9
	dw	$4f+3<<12+spradd,$4f+3<<12+spradd
smco3spr	dw	$6b+3<<12+spradd+1<<9,$6c+3<<12+spradd+1<<9
	dw	$4f+3<<12+spradd,$4f+3<<12+spradd
smco4spr	dw	$6d+3<<12+spradd+1<<9,$6e+3<<12+spradd+1<<9
	dw	$4f+3<<12+spradd,$4f+3<<12+spradd
smco5spr	dw	-2,$6f+3<<12+spradd+1<<9,$4f+3<<12+spradd

smok1spr	dw	$70+3<<12+spradd+1<<9,$71+3<<12+spradd+1<<9
	dw	$4f+3<<12+spradd+1<<9,$4f+3<<12+spradd+1<<9
smok2spr	dw	-2,$72+3<<12+spradd+1<<9,$4f+3<<12+spradd

smnm1spr	dw	$73+3<<12+spradd+1<<9,$74+3<<12+spradd+1<<9
	dw	$4f+3<<12+spradd+1<<9,$4f+3<<12+spradd+1<<9
smnm2spr	dw	$75+3<<12+spradd+1<<9,$76+3<<12+spradd+1<<9
	dw	$4f+3<<12+spradd+1<<9,$4f+3<<12+spradd+1<<9
smnm3spr	dw	$77+3<<12+spradd+1<<9,$78+3<<12+spradd+1<<9
	dw	$4f+3<<12+spradd+1<<9,$4f+3<<12+spradd+1<<9
smnm4spr	dw	-2,$79+3<<12+spradd+1<<9,$4f+3<<12+spradd+1<<9


spacespr	dw	-2,$4f+3<<12+spradd,$4f+3<<12+spradd
dashspr	dw	-2,20+3<<12+spradd,21+3<<12+spradd
onespr	dw	$4f+3<<12+spradd,22+3<<12+spradd
	dw	$4f+3<<12+spradd,23+3<<12+spradd
twospr	dw	24+3<<12+spradd,25+3<<12+spradd
	dw	26+3<<12+spradd,27+3<<12+spradd
threespr	dw	28+3<<12+spradd,29+3<<12+spradd
	dw	30+3<<12+spradd,31+3<<12+spradd
fourspr	dw	32+3<<12+spradd,33+3<<12+spradd
	dw	34+3<<12+spradd,35+3<<12+spradd
fivespr	dw	36+3<<12+spradd,37+3<<12+spradd
	dw	38+3<<12+spradd,39+3<<12+spradd
sixspr	dw	40+3<<12+spradd,41+3<<12+spradd
	dw	42+3<<12+spradd,43+3<<12+spradd
sevenspr	dw	44+3<<12+spradd,45+3<<12+spradd
	dw	46+3<<12+spradd,47+3<<12+spradd
eightspr	dw	48+3<<12+spradd,49+3<<12+spradd
	dw	50+3<<12+spradd,51+3<<12+spradd
ninespr	dw	52+3<<12+spradd,53+3<<12+spradd
	dw	54+3<<12+spradd,55+3<<12+spradd
zerospr	dw	56+3<<12+spradd,57+3<<12+spradd
	dw	58+3<<12+spradd,59+3<<12+spradd
aspr	dw	08+3<<12+spradd,09+3<<12+spradd
	dw	10+3<<12+spradd,11+3<<12+spradd
bspr	dw	$57+3<<12+spradd,$58+3<<12+spradd
	dw	$5f+3<<12+spradd,$60+3<<12+spradd
cspr	dw	$50+3<<12+spradd,$51+3<<12+spradd
	dw	$52+3<<12+spradd,$53+3<<12+spradd
espr	dw	16+3<<12+spradd,17+3<<12+spradd
	dw	18+3<<12+spradd,19+3<<12+spradd
gspr	dw	12+3<<12+spradd,13+3<<12+spradd
	dw	14+3<<12+spradd,15+3<<12+spradd
ispr	dw	-2,$16+3<<12+spradd,$17+3<<12+spradd
lspr	dw	$54+3<<12+spradd,$4f+3<<12+spradd
	dw	$55+3<<12+spradd,$56+3<<12+spradd
mspr	dw	$5b+3<<12+spradd,$5c+3<<12+spradd
	dw	$5d+3<<12+spradd,$5e+3<<12+spradd
nspr	dw	$42+3<<12+spradd,$43+3<<12+spradd
	dw	$44+3<<12+spradd,$45+3<<12+spradd
ospr	dw	$38+3<<12+spradd,$39+3<<12+spradd
	dw	$3a+3<<12+spradd,$3b+3<<12+spradd
rspr	dw	$57+3<<12+spradd,$58+3<<12+spradd
	dw	$59+3<<12+spradd,$5a+3<<12+spradd
sspr	dw	00+3<<12+spradd,01+3<<12+spradd
	dw	02+3<<12+spradd,03+3<<12+spradd
tspr	dw	04+3<<12+spradd,05+3<<12+spradd
	dw	06+3<<12+spradd,07+3<<12+spradd
vspr	dw	$6d+3<<12+spradd,$6e+3<<12+spradd
	dw	$6f+3<<12+spradd,$6f+3<<12+spradd+1<<14
pspr	dw	$34+3<<12+spradd,$35+3<<12+spradd
	dw	$46+3<<12+spradd,$47+3<<12+spradd
dspr	dw	$38+3<<12+spradd,$48+3<<12+spradd
	dw	$3a+3<<12+spradd,$48+3<<12+spradd+1<<15



;set specflash with 50 to flash 1 smartbomb
do_spec_weap	a16
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	beq	.sw_192
	lda	#$c5ec
	bra	.sw_st
.sw_192
	ENDC
	IFNE	HALF_RES_WIDE
	IFNE	UNIFIED_BUILD
	lda.l	hr_wide_active
	ELSEIF
	lda.l	hr_mode_active
	ENDC
	and	#$00ff
	beq	.sw_hw192
	lda	#$bbec
	bra	.sw_st
.sw_hw192
	ENDC
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	and	#$00ff
	beq	.sw_m3_192
	lda	#$b6ec
	bra	.sw_st
.sw_m3_192
	ENDC
	IFNE	HIRES_512X384
	lda.l	w_hires
	and	#$00ff
	beq	.sw_h5_192
	lda	#$b6ec
	bra	.sw_st
.sw_h5_192
	ENDC
	lda	#bombIconPos
.sw_st	sta	tpx
	ldx	spritespos
	ldy	specwepcnt
	beq	.skip

	a8
	lda	specflash
	beq	.nof
	dec	specflash
	dey
	bne	.nof
	bra	.set2
.nof
	a16
.loop	lda	tpx
	sta	spriteblk,x
	ldaspr	60,pri2
	sta	spriteblk+2,x
	lda	tpx
	sec
	IFNE	bombcounterdirection
	adc	#bombIconSpacing
	ELSEIF
	sbc	#bombIconSpacing
	ENDC
	sta	tpx
	inx
	inx
	inx
	inx
	dey
	bne	.loop
.set2
	a8
	lda	specflash
	beq	.skip
	lda	gameframe
	and	#7
	cmp	#3
	jb	.skip
	a16
	lda	tpx
	sta	spriteblk,x
	ldaspr	60,pri2
	sta	spriteblk+2,x
	lda	tpx
	sec
	IFNE	bombcounterdirection
	adc	#bombIconSpacing
	ELSEIF
	sbc	#bombIconSpacing
	ENDC
	sta	tpx
	inx
	inx
	inx
	inx
.skip	stx	spritespos
	rts





do_crosshair	php
	a8i16

	lda	crosshairon
	bne	.on
.off	plp
	rts
.on
	IFEQ	crosshairalwayson
	lda	splayerflymode
	cmp	#spfm_inside
	bne	.off
	ENDC

	a16
	lda	arsebandX
	sta	xs
	lda	arsebandY
	sta	ys

chx	equ	124
chy	equ	100

	a16
	ldx	spritespos

	ldaspr	061h,col4,pri2
	sta	spriteblk+2,x
	a8
	lda	xs
	clc
	adc	#-8+chx
	sta	spriteblk,x
	lda	ys
	clc
	adc	#-8+chy
	sta	spriteblk+1,x

	a16
	ldaspr	061h,col4,pri2,hflip
	sta	spriteblk+6,x
	a8
	lda	xs
	clc
	adc	#8+chx
	sta	spriteblk+4,x
	lda	ys
	clc
	adc	#-8+chy
	sta	spriteblk+5,x

	a16
	ldaspr	061h,col4,pri2,vflip
	sta	spriteblk+10,x
	a8
	lda	xs
	clc
	adc	#-8+chx
	sta	spriteblk+8,x
	lda	ys
	clc
	adc	#8+chy
	sta	spriteblk+9,x

	a16
	ldaspr	061h,col4,pri2,hflip,vflip
	sta	spriteblk+14,x
	a8
	lda	xs
	clc
	adc	#8+chx
	sta	spriteblk+12,x
	lda	ys
	clc
	adc	#8+chy
	sta	spriteblk+13,x
	txa
	clc
	adc	#16
	sta	spritespos
	plp
	rts


do_enemy	a8
	lda	spr_bossmaxhp
	and	#255
	bne	.do
	rts
.do
	bpl	.noshift
	lsr	a
.noshift	sta	x1
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	beq	.de_192
	lda	#246-38
	sec
	sbc	x1
	a16
	and	#255
	ora	#$0900
	bra	.de_go
.de_192
	ENDC
	IFNE	HALF_RES_WIDE
	IFNE	UNIFIED_BUILD
	lda.l	hr_wide_active
	ELSEIF
	lda.l	hr_mode_active
	ENDC
	beq	.de_hw192
	lda	#246-38
	sec
	sbc	x1
	a16
	and	#255
	ora	#$1100
	bra	.de_go
.de_hw192
	ENDC
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	beq	.de_m3_192
	lda	#246-38
	sec
	sbc	x1
	a16
	and	#255
	ora	#$1000
	bra	.de_go
.de_m3_192
	ENDC
	IFNE	HIRES_512X384
	lda.l	w_hires
	beq	.de_h5_192
	lda	#246-38
	sec
	sbc	x1
	a16
	and	#255
	ora	#$1000
	bra	.de_go
.de_h5_192
	ENDC
	lda	#224-24
	sec
	sbc	x1
	a16
	and	#255
	ora	#$1000
.de_go
	ldy	#$71+spradd+(2<<12)
	ldx	#4
	stx	tpx
	ldx	spritespos
.lp	sta	spriteblk+0,x
	pha
	tya
	sta	spriteblk+2,x
	pla
	clc
	adc	#8
	iny
	inx
	inx
	inx
	inx
	dec	tpx
	bne	.lp
	stx	spritespos
	rts



do_arrows	a16
	stz	tpa

	jsr	do_up_arrow
	jsr	do_down_arrow
	jsr	do_left_arrow
	jsr	do_right_arrow

	lda	gameframe
	and	#1
	beq	.ok2
	lda	sprframe
	clc
	adc	#16
	cmp	#16*4
	bne	.ok
	lda	tpa
	beq	.nos
;	a8
;	trigse	$8a	;SFX $8A in vanilla SGSOUND0 is a single $00, this uses voice 3 for nothing
;	a16
.nos	lda	#0
.ok	sta	sprframe
.ok2
	rts

do_up_arrow	lda	arrows
	bit	#sprar_up
	bne	.do
	rts
.do	inc	tpa
	lda	#uptab-artab
	jmp	setarrows

do_down_arrow	lda	arrows
	bit	#sprar_down
	bne	.do
	rts
.do	inc	tpa
	lda	#downtab-artab
	jmp	setarrows

do_left_arrow	lda	arrows
	bit	#sprar_left
	bne	.do
	rts
.do	inc	tpa
	lda	#lefttab-artab
	jmp	setarrows

do_right_arrow	lda	arrows
	bit	#sprar_right
	bne	.do
	rts
.do	inc	tpa
	lda	#righttab-artab
	jmp	setarrows

setarrows	clc
	adc	sprframe
	tax

	ldy	spritespos
	lda.l	artab,x
	sta.w	spriteblk,y
	lda.l	artab+2,x
	sta.w	spriteblk+2,y

	lda.l	artab+4,x
	sta.w	spriteblk+4,y
	lda.l	artab+6,x
	sta.w	spriteblk+6,y

	lda.l	artab+8,x
	sta.w	spriteblk+8,y
	lda.l	artab+10,x
	sta.w	spriteblk+10,y


	lda.l	artab+12,x
	sta.w	spriteblk+12,y
	lda.l	artab+14,x
	sta.w	spriteblk+14,y

	tya
	clc
	adc	#16
	sta	spritespos
	rts

artab
uptab
	dw	$1877,($3e+spradd)+(2<<12)
	dw	$187f,($3e+spradd)+(2<<12)+(1<<14)
	dw	$e000,0
	dw	$e000,0

	dw	$1877,($3e+spradd)+(2<<12)
	dw	$187f,($3e+spradd)+(2<<12)+(1<<14)
	dw	$2177,($3e+spradd)+(2<<12)
	dw	$217f,($3e+spradd)+(2<<12)+(1<<14)

	dw	$e000,0
	dw	$e000,0
	dw	$2177,($3e+spradd)+(2<<12)
	dw	$217f,($3e+spradd)+(2<<12)+(1<<14)

	dw	$e000,0
	dw	$e000,0
	dw	$e000,0
	dw	$e000,0


downtab
	dw	$c177,($3e+spradd)+(2<<12)+(1<<15)
	dw	$c17f,($3e+spradd)+(2<<12)+(1<<15)+(1<<14)
	dw	$e000,0
	dw	$e000,0

	dw	$c177,($3e+spradd)+(2<<12)+(1<<15)
	dw	$c17f,($3e+spradd)+(2<<12)+(1<<15)+(1<<14)
	dw	$b877,($3e+spradd)+(2<<12)+(1<<15)
	dw	$b87f,($3e+spradd)+(2<<12)+(1<<15)+(1<<14)

	dw	$e000,0
	dw	$e000,0
	dw	$b877,($3e+spradd)+(2<<12)+(1<<15)
	dw	$b87f,($3e+spradd)+(2<<12)+(1<<15)+(1<<14)

	dw	$e000,0
	dw	$e000,0
	dw	$e000,0
	dw	$e000,0

righttab
	dw	$68e1,($70+spradd)+(2<<12)
	dw	$70e1,($70+spradd)+(2<<12)+(1<<15)
	dw	$e000,0
	dw	$e000,0

	dw	$68e1,($70+spradd)+(2<<12)
	dw	$70e1,($70+spradd)+(2<<12)+(1<<15)
	dw	$68d8,($70+spradd)+(2<<12)
	dw	$70d8,($70+spradd)+(2<<12)+(1<<15)

	dw	$e000,0
	dw	$e000,0
	dw	$68d8,($70+spradd)+(2<<12)
	dw	$70d8,($70+spradd)+(2<<12)+(1<<15)

	dw	$e000,0
	dw	$e000,0
	dw	$e000,0
	dw	$e000,0

lefttab
	dw	$6818,($70+spradd)+(2<<12)+(1<<14)
	dw	$7018,($70+spradd)+(2<<12)+(1<<14)+(1<<15)
	dw	$e000,0
	dw	$e000,0

	dw	$6818,($70+spradd)+(2<<12)+(1<<14)
	dw	$7018,($70+spradd)+(2<<12)+(1<<14)+(1<<15)
	dw	$6821,($70+spradd)+(2<<12)+(1<<14)
	dw	$7021,($70+spradd)+(2<<12)+(1<<14)+(1<<15)

	dw	$e000,0
	dw	$e000,0
	dw	$6821,($70+spradd)+(2<<12)+(1<<14)
	dw	$7021,($70+spradd)+(2<<12)+(1<<14)+(1<<15)

	dw	$e000,0
	dw	$e000,0
	dw	$e000,0
	dw	$e000,0



do_1credit	a8
	lda	onecredspr
	beq	.creds

	lda	credits
	a16
	and	#$ff
	ldx	#$24a0
	stx	tpa
	ldx	spritespos
.lp	pha
	jsr	genfoxspr
	lda	tpa
	clc
	adc	#17
	sta	tpa
	pla
	dec	a
	bne	.lp
	stx	spritespos
.creds
	rts


	longa
	longi
genfoxspr	lda	tpa
	sta	spriteblk,x
	ldaspr	040h,col2,pri2
	sta	spriteblk+2,x

	lda	tpa
	clc
	adc	#8
	sta	spriteblk+4,x
	ldaspr	040h,col2,pri2,hflip
	sta	spriteblk+6,x

	lda	tpa
	clc
	adc	#0800h
	sta	spriteblk+8,x
	ldaspr	041h,col2,pri2
	sta	spriteblk+10,x

	lda	tpa
	clc
	adc	#0808h
	sta	spriteblk+12,x
	ldaspr	041h,col2,pri2,hflip
	sta	spriteblk+14,x

	txa
	clc
	adc	#16
	tax
	rts



