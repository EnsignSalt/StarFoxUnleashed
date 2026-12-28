
	incpublics	EXT\ramstuff.ext

	incfile	ASM\irq.asm

	IFNE	MOUSEON
	incfile	ASM\mouse.asm
	ENDC

	incfile	ASM\hdmatabs.asm

;-------------------------------------
; RUN MARIO ROUTINE ------------------
;-------------------------------------
	shorta
	longi
runmario_l
	sta.l	m_pbr	;code bank

	phb
	IFNE	FASTROM
	lda	#$80
	pha
	plb
	ELSEIF
	lda	#0
	pha
	plb
	ENDC

	IFNE	SPEED_MODE
	php
	sei
	ENDC
	lda	mario_draw_mode
	ora	#%00011000	;nasty
	sta	m_scmr

	stx	mr15
	IFNE	SPEED_MODE
	plp
	ENDC
.dowait	lda	m_sfr
	and	#$20
	bne	.dowait

	lda	mario_draw_mode
	sta	m_scmr
	plb
	rtl


cop	blink



do_3d_display_l
	ai16
	lda	hudrot
	sta.l	m_hudrot
	lda	defaultID
	sta.l	m_defaultID
	a8
	lda	#mdo_3d_display>>16
	ldx	#mdo_3d_display&WM
	sta	m_pbr	;code bank
	IFNE	SPEED_MODE
	php
	sei
	ENDC
	lda	mario_draw_mode
	ora	#%00011000	;nasty
	sta	m_scmr
	stx	mr15
	IFNE	SPEED_MODE
	plp
	ENDC

	IFNE	INTERP_60FPS
	lda.l	interp_midframe
	bne	.skip_parallel
	ENDC
	jsr	parallel_stuff
.skip_parallel

	a8
.dowait	lda	m_sfr
	and	#$20
	bne	.dowait
	lda	mario_draw_mode
	sta	m_scmr

	IFNE	INTERP_60FPS
	lda.l	interp_midframe
	bne	.skip_alienflags
	ENDC
	jsl	alienflags_l
.skip_alienflags

	rtl


parallel_stuff
	lda.l	collistcnt+1
	bne	.done
	jsl	init_strats_ram_l
.done	lda	#0
	sta.l	collistcnt+1
	rts


;-------------------------------------
; ASYNC CLRONEHALF ROUTINES ----------
;-------------------------------------
	shorta
	longi
clronehalf_start_l
	php
	a8i16
	phb
	IFNE	FASTROM
	lda	#$80
	pha
	plb
	ELSEIF
	lda	#0
	pha
	plb
	ENDC

	; Snapshot M-RAM values needed by do_sprites_l while RAN=0.
	lda.l	m_meters
	sta	spr_meters
	lda.l	m_bossmaxhp
	sta	spr_bossmaxhp

	IFNE	SRAM_DB
	lda	#0
	sta.l	gsu_async_active	; keep RON=1 across any IRQ during WRAM cache warm-up spin
	lda	#mclrfull_db>>16
	sta	m_pbr
	ldx	#mclrfull_db&WM
	php
	sei
	lda	mario_draw_mode
	ora	#mm_ramn+mm_romn	; RON=1+RAN=1 while running spin in WRAM $7E
	sta	m_scmr
	stx	mr15
	plp

	; Let GSU fill mclrfull_db cache lines uncontended (~900mc in WRAM $7E)
	ldy	#28
.spin_db
	dey
	bne	.spin_db

	php
	sei
	lda	m_sfr
	and	#$20
	beq	.db_already_done
	lda	#1
	sta.l	gsu_async_active
	lda	mario_draw_mode
	ora	#mm_ramn		; drop RON=0 before returning to ROM
	sta	m_scmr
	plp
	bra	.db_ret
.db_already_done
	lda	mario_draw_mode
	sta	m_scmr
	lda	#1
	sta.l	m_clrhalf2_done
	plp
.db_ret
	plb
	plp
	rtl
	ELSEIF
	lda	#1
	sta.l	gsu_async_active
	lda	#mclrbitmaps2>>16
	sta	m_pbr
	ldx	#mclrbitmaps2&WM
	IFNE	SPEED_MODE
	php
	sei
	ENDC
	lda	mario_draw_mode
	ora	#mm_ramn		; RAN=1, RON=0 (overlap clear with WRAM/ROM CPU work)
	sta	m_scmr
	stx	mr15
	IFNE	SPEED_MODE
	plp
	ENDC

	; Keep 65816 in WRAM briefly so GSU fills its cache uncontended.
	REPT	16
	nop
	ENDR

	plb
	plp
	rtl
	ENDC

clronehalf_wait_l
	php
	a8
	lda	#0
	sta.l	gsu_async_active
	lda.l	m_sfr
	and	#$20
	beq	.done
	lda	mario_draw_mode
	ora	#mm_ramn+mm_romn
	sta.l	m_scmr
.dowait	lda.l	m_sfr
	and	#$20
	bne	.dowait
.done	lda	mario_draw_mode
	sta.l	m_scmr
	IFNE	SRAM_DB
	lda	#1
	sta.l	m_clrhalf2_done
	ENDC
	plp
	rtl

	IFEQ	SRAM_DB
clrhalf2_start_l
	php
	a8i16
	phb
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb

	lda	#1
	sta.l	clr_half2_async
	sta.l	gsu_async_active
	lda	#mclrbitmaps3>>16
	sta	m_pbr
	ldx	#mclrbitmaps3&WM
	php
	sei
	lda	mario_draw_mode
	ora	#mm_ramn+mm_romn	; RON=1+RAN=1 while running in WRAM $7E
	sta	m_scmr
	stx	mr15
	plp

	; Let GSU fill the 4 cache lines (~48 bytes) of mclrbitmaps3 uncontended (~800mc)
	ldy	#20
.spin
	dey
	bne	.spin

	lda	m_sfr
	and	#$20
	beq	.h2_already_done
	lda	mario_draw_mode
	ora	#mm_ramn		; drop RON=0 before returning to Bank $00 ROM
	sta	m_scmr
	bra	.h2_ret
.h2_already_done
	lda	#0
	sta.l	clr_half2_async
	sta.l	gsu_async_active
	lda	#1
	sta.l	m_clrhalf2_done
	lda	mario_draw_mode
	sta.l	m_scmr
.h2_ret
	plb
	plp
	rtl

clrhalf2_wait_l
	php
	a8
	lda.l	clr_half2_async
	beq	.h2_done
	lda	#0
	sta.l	clr_half2_async
	jsl	clronehalf_wait_l
	lda	#1
	sta.l	m_clrhalf2_done
.h2_done
	plp
	rtl
	ENDC

	IFNE	SINGLE_VBLANK_DMA
mclrfull_start_l
	php
	a8i16
	phb
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb

	; Snapshot M-RAM values needed by do_sprites_l while RAN=0
	lda.l	m_meters
	sta	spr_meters
	lda.l	m_bossmaxhp
	sta	spr_bossmaxhp

	lda	#1
	sta.l	clr_half2_async
	sta.l	gsu_async_active
	lda	#mclrfull>>16
	sta	m_pbr
	ldx	#mclrfull&WM
	php
	sei
	lda	mario_draw_mode
	ora	#mm_ramn+mm_romn
	sta	m_scmr
	stx	mr15
	plp

	ldy	#30
.spin_mf
	dey
	bne	.spin_mf

	lda	m_sfr
	and	#$20
	beq	.mf_already_done
	lda	mario_draw_mode
	ora	#mm_ramn
	sta	m_scmr
	bra	.mf_ret
.mf_already_done
	lda	#0
	sta.l	clr_half2_async
	sta.l	gsu_async_active
	lda	#1
	sta.l	m_clrhalf2_done
	lda	mario_draw_mode
	sta.l	m_scmr
.mf_ret
	plb
	plp
	rtl

mclrfull_wait_l
	php
	a8
	lda.l	clr_half2_async
	beq	.mf_done
	lda	#0
	sta.l	clr_half2_async
	jsl	clronehalf_wait_l
	lda	#1
	sta.l	m_clrhalf2_done
.mf_done
	plp
	rtl
	ENDC

;-------------------------------------
; ASYNC MALLROTZSORT ROUTINES --------
;-------------------------------------
	shorta
	longi
mallrotzsort_start_l
	php
	a8i16
	phb
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb

	lda	#1
	sta.l	gsu_async_active
	lda	#mallrotzsort>>16
	sta	m_pbr
	ldx	#mallrotzsort&WM
	IFNE	SPEED_MODE
	php
	sei
	ENDC
	lda	mario_draw_mode
	ora	#mm_ramn+mm_romn	; RAN=1, RON=1 while warming cache from WRAM $7E
	sta	m_scmr
	stx	mr15
	IFNE	SPEED_MODE
	plp
	ENDC

	; Keep 65816 in WRAM briefly so GSU fills its cache uncontended.
	ldy	#20
.spin_mz
	dey
	bne	.spin_mz

	lda	m_sfr
	and	#$20
	beq	.mz_already_done
	lda	mario_draw_mode
	ora	#mm_ramn		; drop RON=0 before returning to Bank $00 ROM
	sta	m_scmr
	bra	.mz_ret
.mz_already_done
	lda	#0
	sta.l	gsu_async_active
	lda	mario_draw_mode
	sta.l	m_scmr
.mz_ret

	plb
	plp
	rtl

mallrotzsort_wait_l
	php
	a8
	lda	#0
	sta.l	gsu_async_active
	lda.l	m_sfr
	and	#$20
	beq	.done
	lda	mario_draw_mode
	ora	#mm_ramn+mm_romn	; ensure RON=1 if GSU paused on ROM cache fill (bsnes/hardware safe)
	sta.l	m_scmr
.dowait	lda.l	m_sfr
	and	#$20
	bne	.dowait
.done	lda	mario_draw_mode
	sta.l	m_scmr
	plp
	rtl


;-------------------------------------
; METERS &BOOST HUD UPDATE -----------
;-------------------------------------
calcmeters_l	a8i16
	ifeq	shieldboostcolorbox
	lda	shieldup	; send shieldup flag to mario chip
	sta.l	m_shieldup	; note that we're in a8 mode so we're only storing to the lo byte
	endc
	ldx	pcboxobj_b
	lda	al_HP,x
	bpl	.ok
	lda	#0
.ok	sta.l	m_damage

.boost	lda	boostcnt
	beq	.end
	lda.l	m_boostanim
	IFEQ	SPEED_MODE
	dec	a
	dec	a
	ELSEIF
	dec	a
	ENDC
	bpl	.ok2
	lda	#0
	sta	boostcnt
.ok2	sta.l	m_boostanim
	bra	.draw
.end	lda.l	m_boostanim
	cmp	#40
	beq	.draw
	IFEQ	SPEED_MODE
	lda.l	m_boostanim
	ELSEIF
	lda	gameframe
	lsr	a
	bcs	.draw
	lda.l	m_boostanim
	ENDC
	inc	a
	sta.l	m_boostanim
	and	#15
	beq	.draw
.draw
	rtl

;-------------------------------------
; WRAM HOT ADDALVECS & DOSTRATS LOOP -
; (X-ROUTINES $7E) --------------------
;-------------------------------------
	shorta
	longi
addalvecs_l
	a16
	lda	al_worldx,x
	clc
	adc	al_vx,x
	sta	al_worldx,x

	lda	al_worldy,x
	clc
	adc	al_vy,x
	sta	al_worldy,x

	lda	al_worldz,x
	clc
	adc	al_vz,x
	sta	al_worldz,x
	a8
	rtl

	shorta
	longi
dostrats_ram_l
	phb
	lda	#$7e
	pha
	plb
	jsl	init_strats_l		;init coll player move, etc.
	jsl	update_objects_l
	ldx	allst			;do all strategies
	a16
.stratlp
	lda	al_stratptr,x
	bne	.do_strat
	lda	al_HP,x
	and	#$00ff
	beq	.do_strat
	lda	al_sflags,x
	bit	#(asf_collide)!(asf_Lcollide<<8)
	beq	.skip_strat
.do_strat
	a8
	stz	aldead
	jsl	do_strat_l
	lda	aldead
	bne	.killal
	a16
.skip_strat
	ldy	_next,x
.killed
	tyx
	bne	.stratlp
	bra	.cont
.killal
	ldy	_next,x
	jsl	removedeadal_l
	a16
	bra	.killed
.cont
	a8
	plb
	rtl

	incfile	ASM\coldet.asm


gamepalbuff	dw	0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
;	list	on macros


;---------------------------------------------------
; Chequered tunnel HDMA tables & updater moved to Bank 32 (ASM\tunnelhd.asm)
; to free X-Routines WRAM / Bank 2 ROM and use Ch0 DMA instead of a 224-line CPU loop.
;---------------------------------------------------



;--------------------------------------------------------------------------
redtunnel	inccolfile	DATA\COL\TUNLRED.COL,0,2

;# = gamma  $ = beta  % = alpha
etesttrans	db	0,01ch,0,02ch,02bh,02ah,0,0,0,0
	db	029h,0,0,027h,028h,0,01dh,01eh,01fh,020h
	db	021h,022h,023h,024h,025h,026h,0,0,0,0
	db	0,0,0,2,3,4,5,6,7,8
	db	9,10,11,12,13,14,15,16,17,18
	db	19,20,21,22,23,24,25,26,27,28


thundercol	inccolfile	DATA\COL\THUNDER.COL,0,1





