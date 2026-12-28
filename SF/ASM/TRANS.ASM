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
;*  File : trans.asm                                                       *
;*                                                                         *
;*_________________________________________________________________________*
;*                                                                         *
;*  Descr : Transfer loop, etc.                                            *
;*                                                                         *
;*_________________________________________________________________________*
;*                                                                         *
;*  Date created : 15/2/1992                                               *
;*                                                                         *
;*_________________________________________________________________________*
;*                                                                         *
;*  Author: Krister Wombell                                                *
;*                                                                         *
;***************************************************************************

	INCPUBLICS	EXT\trans.ext

;-----------------------------------------------------------------------
;-----------------------------------------------------------------------
;-----------------------------------------------------------------------
;-----------------------------------------------------------------------
;-----------------------------------------------------------------------

transfer_l
	a8i16
	IFNE	HIRES_512X384
	lda.l	w_hires
	beq	.tr_h5_orig
	jml	transfer_h5_l
.tr_h5_orig
	ENDC
	IFNE	INTERP_60FPS
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	beq	.tr_orig
	ENDC
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	beq	.tr_orig
	ENDC
	jml	transfer_interp_l
.tr_orig
	ELSEIF
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	beq	.tr_orig
	jml	transfer_halfres_l
.tr_orig
	ENDC
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	beq	.tr_orig
	jml	transfer_halfres_l
.tr_orig
	ENDC
	ENDC
	IFNE	SRAM_DB
.notfinished
	lda	trans_flag
	bne	.notfinished
	lda	framec
	sta	framer
	stz	framec
	a16
	lda	drawmap
	sta	showmap
	a8
	lda.l	m_clrbitmaps
	beq	.tr_samebuf
	a16
	lda	showmap
	cmp	#bitmap1
	beq	.tr_use_b2
	lda	#bitmap1
	bra	.tr_setdm
.tr_use_b2
	lda	#bitmap2
	bra	.tr_setdm
.tr_samebuf
	a16
	lda	showmap
.tr_setdm
	sta	drawmap
	sta.l	m_drawmap
	a8
	lda	drawmap+1
	lsr	a
	lsr	a
	sta	m_scbr
	stz	transbmp1
	stz	noirqbit3
	lda	#2		;start screen transferring showmap (completed previous frame)
	sta	trans_flag
	ELSEIF
	lda	framec
	sta	framer
	stz	framec
.notfinished
	lda	trans_flag
	bne	.notfinished
	stz	noirqbit3
	lda	#2		;start screen transferring
	sta	trans_flag
	ENDC

	jsr	do_circle_explosion
	IFNE	SPEED_MODE
	jsr	do_window_wipe
	ENDC
	jsl	calcbgscroll_l

	IFEQ	SRAM_DB
	jsr	calcbg2voffsets
	ENDC

	ai16
	lda	bgsscrollZ
	sta	oldviewposz
	jsr	calctunnelvofs

	lda	bg3scrollflag
	beq	.noscroll
	ldx	viewpt
	lda	al_worldx,x
	asra
	asra
	asra
	dec	a
	dec	a
	dec	a
	dec	a
	sta	bg3scroll
.noscroll
	lda	dospacesc
	and	#$ff
	beq	.noscrollsp
	cmp	#1
	beq	.l15

	lda	spacescz
	clc
	adc	lastzchange
	cmp	#500
	bcc	.stspsc
	lda	bg2yscroll
	cmp	#-294
	beq	.noscrollsp
	dec	a
	sta	bg2yscroll
	lda	#0
	bra	.stspsc
.l15
	lda	spacescz
	clc
	adc	lastzchange
	cmp	#2000
	bcc	.stspsc
	lda	bg2yscroll
	cmp	#212
	beq	.noscrollsp
	inc	a
	sta	bg2yscroll
	lda	#0
.stspsc	sta	spacescz
.noscrollsp
	jsr	do_hpositions
	jsr	dmahpos
	jsl	find_window_pri_l

	a8i16
	lda	freezestrats
	bit	#1
	lbne	stratsfrozen


	IFNE	debuginfo2
	a8
	s_jmp_keyup		b,normstrats2
	s_jmp_keyup		x,normstrats2

	s_jmp_keyup		left,.ndec
	s_jmp_lastkeydown	left,.ndec
	s_dec_var		B,superspeeddelay
.ndec

	s_jmp_keyup		right,.ninc
	s_jmp_lastkeydown	right,.ninc
	s_inc_var		B,superspeeddelay
.ninc


	lda	superspeedcnt
	beq	normstrats
	bpl	.faster
	inc	a
	sta	superspeedcnt	
	bra	stratsfrozen
.faster	pha
	php
	jsr	dostrats
	plp
	pla
	dec	a
	bne	.faster
	s_set_var	B,superspeedcnt,superspeeddelay
	bra	stratsfrozen
normstrats2
	s_set_var	B,superspeeddelay,#0
normstrats
	s_set_var	B,superspeedcnt,superspeeddelay
	ENDC

	IFNE	SPEED_MODE
	IFNE	SLOWDOWN_COMP
	a8i16
	lda	dogyirq
	bne	.sub_one		; Controls menu: never multi-step or wipe trig0
	IFNE	UNIFIED_BUILD
	lda.l	opt_scomp
	beq	.sub_one
	ENDC
	lda	framer
	cmp	#2
	beq	.sub_one		; HOT PATH (30 FPS): 1 pass, zero accumulator math
	bcc	.sub_one		; framer 0..1 -> 1 pass
	cmp	#4
	bcs	.sub_two_clamp		; framer >= 4 (<= 15 FPS) -> hard cap at 2 passes
	; framer == 3 (20 FPS): add 128 to 8-bit accumulator (alternates 1 and 2)
	lda	dp_stepacc
	clc
	adc	#128
	sta	dp_stepacc
	bcc	.sub_one
	lda	#2
	bra	.sub_run
.sub_two_clamp
	stz	dp_stepacc		; drop excess lag debt to prevent post-spike bursts
	lda	#2
	bra	.sub_run
.sub_one
	lda	#1
.sub_run
	sta	dp_tickcount
	stz	dp_substep_idx
.sub_loop
	a16
	lda	#0
	sta.l	m_bossHP		; reset per-tick boss HP accumulator before each dostrats pass
	a8
	jsr	dostrats		; unmodified 1.0x Unleashed strategy tick (WRAM $7E)
	a8i16
	dec	dp_tickcount
	beq	.sub_done
	lda	freezestrats
	bit	#1
	bne	.sub_done
	a16
	lda	levelfinished
	a8
	bne	.sub_done
	jsl	calcmeters_l		; keep boost/brake meter drain & recharge synced to 30 Hz
	; Rebuild collist before sub-step 2 so objects killed/removed in sub-step 1 (e.g. plasma balls)
	; cannot collide a second time on sub-step 2!
	jsl	generate_collist_scan_l
	jsl	generate_collist_fin_l
	a8i16
	inc	dp_substep_idx
	; Clear button edge triggers before sub-step 2 while keeping held cont0/contl0!
	lda	cont0
	sta	lastcont0
	lda	contl0
	sta	lastcontl0
	a16
	stz	trig0
	stz	trig1
	a8
	bra	.sub_loop
.sub_done
	ELSEIF
	jsr	dostrats
	ENDC
	ELSEIF
	jsr	dostrats
	ENDC

stratsfrozen
	a8

	lda	cont0
	sta	lastcont0
	lda	contl0
	sta	lastcontl0

	jsl	getview_l

	IFEQ	SRAM_DB
	jsl	dosounds_l
	ENDC
	ai16
	jsl	showview_prep_l
	a8i16
	jsl	calcmeters_l

	jsl	mallrotzsort_start_l
	IFNE	SRAM_DB
	; Overlap pure-65816 dosounds_l (~10.3K mc) with mallrotzsort (~11.0K mc) for 94% utilization!
	a8
	jsl	dosounds_l
	jsl	mallrotzsort_wait_l

	a8
	lda	bgflags
	beq	.normal
	jsr	transswap
.normal
	jsl	clronehalf_start_l	; async full clear of drawmap (back SRAM buffer)

	; Overlap pure-WRAM/ROM BG2 vofs, palette, sprite, and BOTH collist phases with mclrfull_db!
	a8
	jsl	calcbg2voffsets_fast_l
	a8
	jsl	palgoto_l
	jsl	fadepalto_l
	jsl	do_sprites_l

	; All HDMA / BG2 / palette / OAM back-buffers ready -> arm irqbit2/3 flip
	inc	noirqbit3

	; Run both collist scan + fin while GSU finishes clearing drawmap (still leaves ~35K mc spare on 224x192!).
	jsl	generate_collist_scan_l
	jsl	generate_collist_fin_l

	jsl	clronehalf_wait_l
	a8
	lda.l	m_clrbitmaps
	bne	.tr_no_sbuf_wait
.tr_sbuf_wait
	lda	trans_flag
	bne	.tr_sbuf_wait
.tr_no_sbuf_wait
	ELSEIF
	; Phase 1: Scan allst while GSU z-sorts display list.
	jsl	generate_collist_scan_l
	jsl	mallrotzsort_wait_l

	a8
.twait	lda	transbmp1
	beq	.twait

	lda	bgflags
	beq	.normal
	jsr	transswap
.normal
	jsl	clronehalf_start_l

	a8
	jsl	palgoto_l
	jsl	fadepalto_l
	jsl	do_sprites_l

	; Phase 2: Finalize collist (dynamic tail + sort + emit) while GSU finishes clearing bitmap.
	jsl	generate_collist_fin_l

	jsl	clronehalf_wait_l

	a8i16
	IFEQ	SPEED_MODE
	lda	doingwipe
	bne	.skip_noirq
	inc	noirqbit3
.skip_noirq
	a8
.twait2	lda	transbmp1
	cmp	#2
	bne	.twait2
	ELSEIF
	lda	#1
	sta	allow_async_h2
	inc	noirqbit3
	a8
.twait2	lda	transbmp1
	cmp	#2
	bne	.twait2
.twait3	lda	trans_flag
	bne	.twait3
	ENDC
.twait2_done
	stz	transbmp1
	IFNE	SPEED_MODE
	stz	allow_async_h2
	jsl	clrhalf2_wait_l
	ENDC
	ENDC

	ai16
	lda	dotsflag
	sta.l	m_dotsorstars
	beq	.skip
	jsl	mshowgrid_l
.skip	jsl	do_3d_display_l

	IFEQ	SPEED_MODE
	jsr	do_window_wipe

	a8
	lda	doingwipe
	beq	.nd3
	inc	noirqbit3
.nd3
	ENDC
	a8
	lda	framec
	sta	framerate
	lda	framecount
	clc
	adc	framer
	sta	framecount
	inc	frames
	lda	framecount
	cmp	#consoleframerate	; SNES framerate
	bcc	.noreset
	lda	frames
	sta	framesb
	stz	frames
	lda	framecount
	sec
	sbc	#consoleframerate	; SNES framerate
	sta	framecount
.noreset

;	IFNE	msuvoice
;	lda	voiceline ; voiceline debug
;	printd	1,2
;	ENDC

	ifne	mario_stats3d

	lda	framesb ; framerate
	printd	1,2

	lda.l	m_numshapes		; shapes in drawlist
	printd	1,3

	;lda.l	m_shapes_notdrawn+1	; shapes rejected by new quick tests
	;printd	1,3
	;lda.l	m_shapes_notdrawn	; shapes rejected after rot\proj pnts
	;printd	5,3

	lda.l	m_polys_drawn
	printd	1,4

	lda.l	m_lines_drawn
	printd	1,5

	;lda.l	m_points_done+1		; I've seen >600 pnts being rotated!
	;printd	1,6
	lda.l	m_points_done
	printd	1,6

	;lda.l	m_visis_done+1
	;printd	1,7
	;lda.l	m_visis_done
	;printd	5,7

	;lda.l	m_polys_clip2d
	;printd	5,8
		
	;lda.l	m_polys_clip3d
	;printd	5,9

	endc





	rtl



	shorta
	longi
transswap_l	jsr	transswap
	rtl
transswap
	IFNE	SINGLE_VBLANK_DMA!SRAM_DB
	lda	trans_flag
	beq	.ts_svb_ready
	ENDC
	IFNE	SRAM_DB
	lda	#1
	sta	noirqbit3
.ts_db_wait
	lda	trans_flag
	bne	.ts_db_wait
	ELSEIF
.ts_wait_lp
	lda	transbmp1		;...but this isn't!
	cmp	#2
	bne	.ts_wait_lp
	IFNE	SPEED_MODE
	stz	allow_async_h2
	lda	#1
	sta	noirqbit3
.ts_wait3
	lda	trans_flag
	bne	.ts_wait3
	ENDC
	ENDC
.ts_svb_ready

	disable
	lda	trans_flag
	stz	trans_flag
	pha
	enable

	a8			;DO BG CHANGES ETC.
	lda	bgflags
	bit	#bgf_restart
	beq	.nores
	jsl	restart_l
.nores
	ai16
	lda	bgflags
	bit	#bgf_bg
	beq	.noreq
	jsl	dobgreq_l
.noreq
	ai16
	lda	bgflags
	bit	#bgf_info
	beq	.noreqinfo
	jsl	setbginforeq_l
.noreqinfo
	a8
	lda	bgflags
	and	#~(bgf_info+bgf_bg+bgf_restart)
	sta	bgflags
	pla
	sta	trans_flag
	rts


;-----------------------------------------------------------------------
dostrats
	incw	gameframe
	jsl	dostrats_ram_l
	rts

;-----------------------------------------------------------------------
find_window_pri_l
	php
	a8i16
	jsr	find_window_pri
	plp
	rtl

find_window_pri
	stz	tpa+1
	lda	windowmode
	sta	tpa
	a16
	beq	.nothing
	ldx	#maxwindows
	lda	#windowarray
.findhighest
	ror	tpa
	bcs	.found
	adc	#wm_sizeof
	dex
	bne	.findhighest
.nothing	lda	#0
.found	sta	windowptr
	rts


;-----------------------------------------------------------------------
calcbg2voffsets_l
	jml	calcbg2voffsets_fast_l
calcbg2voffsets
	jsl	calcbg2voffsets_fast_l
	rts


	shorta
	longi
dmabg2voffsets_l
	php
	a8i16
	jsr	dmabg2voffsets
	plp
	rtl
dmabg2voffsets
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	beq	.db2_nom3
	jsl	dmabg2voffsets_m4_l
	rts
.db2_nom3
	ENDC
	IFNE	HIRES_512X384
	lda.l	w_hires
	beq	.db2_noh5
	rts
.db2_noh5
	ENDC
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	beq	.db2_192
	jsl	dmabg2voffsets_fullres_l
	rts
.db2_192
	ENDC
	IFNE	HALF_RES_WIDE
	IFNE	UNIFIED_BUILD
	lda.l	hr_wide_active
	ELSEIF
	lda.l	hr_mode_active
	ENDC
	beq	.db2_hw192
	jsl	dmabg2voffsets_hrwide_l
	rts
.db2_hw192
	ENDC
	lda	#$80
	sta	vmainc
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	ldx	#bg2voffsbak
	stx	ch0addra1tl
	stz	ch0atbank
	ldx	#(bg2offsets+32)&WM
	stx	vmaddl
	ldx	#64
	stx	ch0dataddrl
	lda	#1
	sta	ch0params
	lda	#1
	sta	mdmaen
	rts


;------------------------------------------------------------------------------
clronehalf_l
; clears one half of the 3d screen (or full drawmap via mclrfull_db when SRAM_DB=1)
	php
	a8i16
	IFNE	SRAM_DB
	IFNE	UNIFIED_BUILD
	lda.l	w_fullres
	beq	.coh_db
	lda	#mclrfull>>16
	ldx	#mclrfull&WM
	jsl	runmario_l
	plp
	rtl
.coh_db
	ENDC
	lda	#mclrfull_db>>16
	ldx	#mclrfull_db&WM
	jsl	runmario_l
	plp
	rtl
	ELSEIF
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	beq	.coh_192
	lda	#mclrfull>>16
	ldx	#mclrfull&WM
	jsl	runmario_l
	plp
	rtl
.coh_192
	ENDC
	lda	#mclrbitmaps2>>16
	ldx	#mclrbitmaps2&WM
	jsl	runmario_l
	plp
	rtl
	ENDC


;------------------------------------------------------------------------------
clrotherhalf_l
; clears one half of the 3d screen (no-op when SRAM_DB=1 since clronehalf_l cleared full drawmap)
	IFEQ	SRAM_DB
	php
	a8i16
	lda	#mclrbitmaps3>>16
	ldx	#mclrbitmaps3&WM
	jsl	runmario_l
	plp
	ENDC
	rtl


;------------------------------------------------------------------------------
do_hpositions_l
	jsr	do_hpositions
	rtl
do_hpositions
	ai16
	lda	dohofs
	and	#$ff
	bne	.ok
	rts
.ok	ldx	hposjmp
	jmp	(.jmp,x)
.jmp	dw	rotplanet&WM
	dw	tunnelgrad&WM
	dw	tunnelgrad&WM
	dw	waterhofs&WM
	dw	tunnelgrad&WM
	dw	nograd&WM
	dw	bhole&WM
	dw	bholescaledown&WM

	longa
bhole	lda	viewposx
	sta.l	m_viewposx
	a8
	lda	#mbhole>>16
	ldx	#mbhole&WM
	jsl	runmario_l
	rts

	longa
bholescaledown

	longa
nograd	lda	viewposx
	sta.l	m_viewposx
	a8
	lda	#mnograd>>16
	ldx	#mnograd&WM
	jsl	runmario_l
	rts

	longa
waterhofs	lda	viewposx
	sta.l	m_viewposx
	a8
	lda	#mwibbletunnel>>16
	ldx	#mwibbletunnel&WM
	jsl	runmario_l
	rts

	longa
rotplanet	lda	plrotz
	sta.l	m_viewposx
	ldx	playpt
	lda	al_worldx,x
	sta.l	m_y1
	a8
	lda	#mrotplanet>>16
	ldx	#mrotplanet&WM
	jsl	runmario_l
	rts

	longa
tunnelgrad	lda	viewposx
	sta.l	m_viewposx
	a8
	lda	#mtunnelgrad>>16
	ldx	#mtunnelgrad&WM
	jsl	runmario_l
	rts



;------------------------------------------------------------------------------
dmahpos_l	jsr	dmahpos
	rtl
dmahpos
	a8i16
	lda	dohofs
	bne	.dh_go
	enable
	rts
.dh_go
	ai8
	lda	stat78r
.vw	lda	slhvr		;wait for screen off
	ldx	ophctr
	lda	ophctr
	and	#1
	bne	.vw
	cpx	#32
	bcc	.vw
	cpx	#116
	bcs	.vw
	lda	opvctr		; V low byte
	xba
	lda	opvctr		; V high byte (bit 0 = V[8])
	and	#1
	bne	.vw		; NEVER run GP-DMA at V = 256..261 (V=0 HDMA init!)
	xba			; A = V[7:0]
	cmp	#2
	bcc	.vw		; Wait past V = 0..1 HDMA init!
	cmp	#252
	bcs	.vw		; Avoid colliding with V = 0 HDMA init!
	IFNE	FULL_RES_256X224
	pha
	lda.l	w_fullres
	beq	.dh_v192
	pla
	cmp	#gameVW_Pos_full-5
	bcc	.vok
	cmp	#gameVW_Pos_full+1
	bcc	.vw
	bra	.vok
.dh_v192
	pla
	ENDC
	IFNE	HALF_RES_WIDE
	IFNE	UNIFIED_BUILD
	pha
	lda.l	hr_wide_active
	beq	.dh_hw_192
	pla
	cmp	#gameVW_Pos_hrw-5
	bcc	.vok
	cmp	#gameVW_Pos_hrw+1
	bcc	.vw
	bra	.vok
.dh_hw_192
	pla
	ELSEIF
	pha
	lda.l	hr_mode_active
	bne	.dh_hw_act
	pla
	cmp	#gameVW_Pos_192-5
	bcc	.vok
	cmp	#gameVW_Pos_192+1
	bcc	.vw
	bra	.vok
.dh_hw_act
	pla
	ENDC
	ENDC
	cmp	#gameVW_Pos-5
	bcc	.vok
	cmp	#gameVW_Pos+1
	bcc	.vw
.vok

	i16
	disable
	ldx	hdmabg2hofs2
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	beq	.dh_dst_ok
	inx			; Keep Entry 0 (dummy V=0) untouched so Entries 1..224 map to V=1..224
	inx
	inx
.dh_dst_ok
	ENDC
	stx	wmaddl
	stz	wmaddh
	lda	#wmdata&$ff
	sta	ch0addrb
	ldx	#(bg_scrollbuffer)&WM
	stx	ch0addra1tl
	lda	#(bg_scrollbuffer)>>16
	sta	ch0atbank
	ldx	#224*3
	stx	ch0dataddrl
	stz	ch0params
	lda	#1
	sta	mdmaen
	enable
	rts

calctunnelvofs
	jsl	calctunnelvofs_fast_l
	rts


;------------------------------------------------------------------------------
; calcmeters moved to xroutines (RAMSTUFF.ASM) as calcmeters_l.



;------------------------------------------------------------------------------
init_wipe	macro
\1_circle	equ	*-circletab
	db	ct_init_wipe
	dw	\1&0ffffh
	endm

do_wipe	macro
	db	ct_wipe_do
	endm

circlegoto	macro
	db	ct_circle_goto
	dw	\1-circletab
	endm

wipeend	macro
	db	ct_wipe_end
	endm

ct_circle_init		equ	0
ct_circle_rad		equ	2
ct_circle_blue		equ	4
ct_circle_green	equ	6
ct_circle_red		equ	8
ct_circle_endifblue	equ	10
ct_circle_endifgreen	equ	12
ct_circle_endifred	equ	14
ct_circle_endifradius	equ	16
ct_circle_end		equ	18
ct_circle_loop		equ	20
ct_set_blue		equ	22
ct_set_green		equ	24
ct_set_red		equ	26
ct_circle_exit		equ	28
ct_set_rad		equ	30
ct_set_affect		equ	32
ct_init_wipe		equ	34
ct_wipe_do		equ	36
ct_circle_goto		equ	38
ct_wipe_end		equ	40

do_circle_explosion_l
	jsr	do_circle_explosion
	rtl


do_circle_explosion
	a8
	stz	doawipe
	ai16
	ldx	circleanim
	bne	circle_com
	a8
	dealloc_window	circle
	stz	doingwipe
	rts
circle_com	a16
	lda.l	circletab,x
	and	#$ff
	txy
	tax
	jmp	(circlejmp,x)
circlejmp	dw	circle_init&WM
	dw	circle_rad&WM
	dw	circle_blue&WM
	dw	circle_green&WM
	dw	circle_red&WM
	dw	circle_endifblue&WM
	dw	circle_endifgreen&WM
	dw	circle_endifred&WM
	dw	circle_endifradius&WM
	dw	circle_end&WM
	dw	circle_loop&WM
	dw	set_blue&WM
	dw	set_green&WM
	dw	set_red&WM
	dw	circle_exit&WM
	dw	set_rad&WM
	dw	set_affect&WM
	dw	wipe_init&WM
	dw	wipe_do&WM
	dw	circle_goto&WM
	dw	wipeend_do&WM

	longa
	longi
circle_goto	tyx
	lda.l	circletab+1,x
	sta	circleanim
	tax
	jmp	circle_com

	longa
	longi
circle_init	tyx
	stz	circlerad
	stz	circledestrad
	a8
	stz	circleblue
	stz	circlesrcblue
	stz	circlered
	stz	circlesrcred
	stz	circlegreen
	stz	circlesrcgreen
	lda	#1+2+4+32
	sta	circleaff
	inx
	stx	circleanim
	jmp	circle_com

	longa
	longi
circle_rad	tyx
	lda.l	circletab+1,x
	sta	circledestrad
	lda.l	circletab+3,x
	sta	circlespeed
	lda.l	circletab+5,x
	sta	circlespeedadd
	inx
	inx
	inx
	inx
	inx
	inx
	inx
	jmp	circle_com

	longa
	longi
circle_blue	tyx
	a8
	lda.l	circletab+1,x
	sta	circleblue
	lda.l	circletab+2,x
	sta	circleblueframe
	sta	circleblueframesrc
	lda.l	circletab+3,x
	sta	circlebluespeed
	inx
	inx
	inx
	inx
	jmp	circle_com
	longa
	longi
circle_green
	tyx
	a8
	lda.l	circletab+1,x
	sta	circlegreen
	lda.l	circletab+2,x
	sta	circlegreenframe
	sta	circlegreenframesrc
	lda.l	circletab+3,x
	sta	circlegreenspeed
	inx
	inx
	inx
	inx
	jmp	circle_com
	longa
	longi
circle_red	tyx
	a8
	lda.l	circletab+1,x
	sta	circlered
	lda.l	circletab+2,x
	sta	circleredframe
	sta	circleredframesrc
	lda.l	circletab+3,x
	sta	circleredspeed
	inx
	inx
	inx
	inx
	jmp	circle_com
	longa
	longi
circle_endifblue
	tyx
	a8
	lda.l	circletab+1,x
	cmp	circlesrcblue
	lbne	circlecomend
	inx
	inx
	stx	circleanim
	jmp	circle_com
	longa
	longi
circle_endifgreen
	tyx
	a8
	lda.l	circletab+1,x
	cmp	circlesrcgreen
	lbne	circlecomend
	inx
	inx
	stx	circleanim
	jmp	circle_com
	longa
	longi
circle_endifred
	tyx
	a8
	lda.l	circletab+1,x
	cmp	circlesrcred
	lbne	circlecomend
	inx
	inx
	stx	circleanim
	jmp	circle_com
	longa
	longi
circle_endifradius
	tyx
	lda.l	circletab+1,x
	cmp	circlerad
	lbne	circlecomend
	inx
	inx
	inx
	stx	circleanim
	jmp	circle_com

	longa
	longi
circle_end	stz	circleobj
	stz	circleanim
	stz	circlerad
	jmp	circlecomend
	longa
	longi
circle_loop	tyx
	inx
	stx	circleanim
	jmp	circlecomend

	longa
	longi
set_blue	tyx
	a8
	lda.l	circletab+1,x
	sta	circlesrcblue
	inx
	inx
	jmp	circle_com
	longa
	longi
set_green	tyx
	a8
	lda.l	circletab+1,x
	sta	circlesrcgreen
	inx
	inx
	jmp	circle_com
	longa
	longi
set_red	tyx
	a8
	lda.l	circletab+1,x
	sta	circlesrcred
	inx
	inx
	jmp	circle_com

	longa
	longi
circle_exit	tyx
	inx
	stx	circleanim
	jmp	circlecomend

	longa
	longi
set_rad	tyx
	lda.l	circletab+1,x
	sta	circlerad
	inx
	inx
	inx
	jmp	circle_com

	longa
	longi
set_affect	tyx
	a8
	lda.l	circletab+1,x
	sta	circleaff
	inx
	inx
	jmp	circle_com

circlecomend
	a16
	lda	circlerad
	cmp	circledestrad
	beq	.donerad
	bcc	.addrad
	sec
	sbc	circlespeed
	cmp	circledestrad
	bcs	.donerad
	lda	circledestrad
	bra	.donerad
.addrad	clc
	adc	circlespeed
	cmp	circledestrad
	bcc	.donerad
	lda	circledestrad
.donerad	cmp	#0
	bne	.radok5
	lda	#1
.radok5	sta	circlerad
	sta.l	m_rotx

	lda	circlespeed
	beq	.radok
	clc
	adc	circlespeedadd
	sta	circlespeed
.radok

	a8
	lda	circleblueframe
	dec	a
	sta	circleblueframe
	bne	.blueskip
	lda	circleblueframesrc
	sta	circleblueframe
	lda	circlesrcblue
	cmp	circleblue
	beq	.blueok
	bcc	.blueadd
	sec
	sbc	circlebluespeed
	bpl	.bluepos
	lda	#0
.bluepos	cmp	circleblue
	bcs	.blueok
	lda	circlesrcblue
	bra	.blueok
.blueadd	clc
	adc	circlebluespeed
	cmp	circleblue
	bcc	.blueok
	lda	circlesrcblue
.blueok	sta	circlesrcblue
.blueskip
	lda	circlegreenframe
	dec	a
	sta	circlegreenframe
	bne	.greenskip
	lda	circlegreenframesrc
	sta	circlegreenframe
	lda	circlesrcgreen
	cmp	circlegreen
	beq	.greenok
	bcc	.greenadd
	sec
	sbc	circlegreenspeed
	bpl	.greenpos
	lda	#0
.greenpos	cmp	circlegreen
	bcs	.greenok
	lda	circlesrcgreen
	bra	.greenok
.greenadd	clc
	adc	circlegreenspeed
	cmp	circlegreen
	bcc	.greenok
	lda	circlesrcgreen
.greenok	sta	circlesrcgreen
.greenskip
	lda	circleredframe
	dec	a
	sta	circleredframe
	bne	.redskip
	lda	circleredframesrc
	sta	circleredframe
	lda	circlesrcred
	cmp	circlered
	beq	.redok
	bcc	.redadd
	sec
	sbc	circleredspeed
	bpl	.redpos
	lda	#0
.redpos	cmp	circlered
	bcs	.redok
	lda	circlesrcred
	bra	.redok
.redadd	clc
	adc	circleredspeed
	cmp	circlered
	bcc	.redok
	lda	circlesrcred
.redok	sta	circlesrcred
.redskip



	a16
	ldx	circleobj		; get the centre of the screen
	beq	.default
	lda	#0		; LEAVE THIS FOR MERGE (giles)
	jsl	rotproj_l
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	and	#$00ff
	beq	.fr_c192
	lda	xs
	sta.l	m_bigx
	lda	ys
	sta.l	m_bigy
	bra	.continue
.fr_c192
	ENDC
	IFNE	HALF_RES_WIDE
	IFNE	UNIFIED_BUILD
	lda.l	hr_wide_active
	ELSEIF
	lda.l	hr_mode_active
	ENDC
	and	#$00ff
	beq	.hrw_c192
	lda	xs
	sta.l	m_bigx
	lda	ys
	clc
	IFNE	UNIFIED_BUILD
	adc	#hrStart_V_100+(marioVis_rows_100/2)
	ELSEIF
	adc	#hrStart_V+(marioVis_rows/2)
	ENDC
	sta.l	m_bigy
	bra	.continue
.hrw_c192
	ENDC
	lda	xs
	clc
	adc	#((32-gameNum_col)/2)*8	; centre of real screen
	sta	xs		; store it back for later use
	sta.l	m_bigx
	lda	ys
	clc
	adc	#gameStRow*8	; centre of real screen
	IFNE	HALF_RES_30FPS
	tay
	lda.l	hr_mode_active
	and	#$00ff
	beq	.hr_cy_ok
	tya
	clc
	IFNE	UNIFIED_BUILD
	adc	#(gamenum_row-marioNum_row_96)*4
	ELSEIF
	adc	#(gamenum_row-marioNum_row)*4
	ENDC
	tay
.hr_cy_ok
	tya
	ENDC
	sta.l	m_bigy
	bra	.continue
.default	lda	#128
	sta.l	m_bigx
	sta	xs
	lda	#112
	sta.l	m_bigy
.continue

	a8
	alloc_window circle		;allocate a window
	stz	wm_coldata,x
	lda	circlesrcblue
	sta	wm_coldata_b,x
	lda	circlesrcgreen
	sta	wm_coldata_g,x
	lda	circlesrcred
	sta	wm_coldata_r,x
	lda	#%00010000
	sta	wm_cgswsel,x
	lda	circleaff
	sta	wm_cgadsub,x
	stz	wm_ts,x

	lda	#mcalc_circle>>16
	ldx	#mcalc_circle&WM
	jsl	runmario_l


copywh0wh1	a8
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	beq	.cww_192
	jsl	copywh0wh1_fullres_l
	rts
.cww_192
	ENDC
	phb
	lda	#$7e
	pha
	plb

	IFNE	HALF_RES_WIDE
	IFNE	UNIFIED_BUILD
	lda.l	hr_wide_active
	ELSEIF
	lda.l	hr_mode_active
	ENDC
	beq	.cww_hw192
	ldx	#199*2
	ldy	#199*3+3
	bra	.cww_go
.cww_hw192
	ENDC
	ldx	#191*2
	ldy	#191*3+3
.cww_go
	lda	whichcircle
	beq	.lp2
.lp	lda.l	m_circlebuf,x
	sta.w	xhdma_wh0wh1_1+2,y
	lda.l	m_circlebuf2,x
	sta.w	xhdma_wh0wh1_1+1,y
	dey
	dey
	dey
	dex
	dex
	bpl	.lp
	plb
	rts
.lp2	lda.l	m_circlebuf,x
	sta.w	xhdma_wh0wh1_2+2,y
	lda.l	m_circlebuf2,x
	sta.w	xhdma_wh0wh1_2+1,y
	dey
	dey
	dey
	dex
	dex
	bpl	.lp2
	plb
	rts




circletab
	db	0
	initcircle	fillscreen		;FILLSCREEN
	IFEQ	SPEED_MODE
	radiusto	200,4
	blueto		31,3
	greento		31,3
	redto		31,3
	ELSEIF
	radiusto	200,2
	blueto		31,6
	greento		31,6
	redto		31,6
	ENDC
	setblue		14
	setgreen	14
	setred		14
	circleloop
	circleendif	radius,200
	IFEQ	SPEED_MODE
	blueto		0,1,2
	greento		0,1,2
	radiusto	500,4
	circleloop
	circleendif	blue,0
	redto		0,1,2
	ELSEIF
	blueto		0,2,2
	greento		0,2,2
	radiusto	500,2
	circleloop
	circleendif	blue,0
	redto		0,2,2
	ENDC
	circleloop
	circleendif	red,0
	circleend

	initcircle	smartbomb		;SMART BOMB
	setrad		297
	setblue		28
	setgreen	28
	setred		28
	circleexit
	setrad		0

	IFEQ	SPEED_MODE
	radiusto	9,9
	blueto		31,7
	greento		31,15
	redto		31,3
	ELSEIF
	radiusto	9,5
	blueto		31,14
	greento		31,30
	redto		31,6
	ENDC
	setblue		28
	setgreen	28
	setred		28
	circleexit
	IFEQ	SPEED_MODE
	radiusto	135,9
	redto		0,1,2
	circleloop
	circleendif	radius,135
	radiusto	297,9
	blueto		0,1
	greento		0,1
	ELSEIF
	radiusto	135,5
	redto		0,2,2
	circleloop
	circleendif	radius,135
	radiusto	297,5
	blueto		0,2
	greento		0,2
	ENDC
	circleloop
	circleendif	green,0
	circleend

	initcircle	whitefillscreen		;WHITE FILL SCREEN
	IFEQ	SPEED_MODE
	radiusto	197,18,-1
	blueto		31,1
	greento		31,1
	redto		31,1
	setblue		14
	setgreen	14
	setred		14
	circleloop
	circleendif	radius,171
	blueto		0,1
	greento		0,1
	circleloop
	circleendif	blue,0
	radiusto	10,4
	redto		0,1
	ELSEIF
	radiusto	171,5,0
	blueto		31,2
	greento		31,2
	redto		31,2
	setblue		14
	setgreen	14
	setred		14
	circleloop
	circleendif	radius,171
	blueto		0,2
	greento		0,2
	circleloop
	circleendif	blue,0
	radiusto	10,2
	redto		0,2
	ENDC
	circleloop
	circleendif	radius,0
	circleend

	initcircle	redfillscreen		;RED FILL SCREEN
	IFEQ	SPEED_MODE
	radiusto	197,18,-1
	redto		31,1
	ELSEIF
	radiusto	171,5,0
	redto		31,2
	ENDC
	setred		14
	circleloop
	circleendif	radius,300
	circleend

	initcircle	laststage		;FILLSCREEN
	circle_aff	2+32
	IFEQ	SPEED_MODE
	radiusto	200,4
	blueto	31,3
	greento	31,3
	redto	31,3
	setblue	14
	setgreen	14
	setred	14
	circleloop
	circleendif	radius,200
	blueto	0,1,2
	greento	0,1,2
	circleloop
	circleendif	blue,0
	redto	0,1,2
	ELSEIF
	radiusto	200,2
	blueto	31,6
	greento	31,6
	redto	31,6
	setblue	14
	setgreen	14
	setred	14
	circleloop
	circleendif	radius,200
	blueto	0,2,2
	greento	0,2,2
	circleloop
	circleendif	blue,0
	redto	0,2,2
	ENDC
	circleloop
	circleendif	red,0
	circleend

	init_wipe	mroundwipefill
	do_wipe
.lp	init_wipe	mwipefill
	do_wipe
	circlegoto	.lp
	wipeend

	init_wipe	mscramwipe
	do_wipe
	wipeend

	init_wipe	mroundwipeclear
	do_wipe
	wipeend

	init_wipe	mstarwipe
	do_wipe
	wipeend



wipe_init	tyx
	a16
	lda.l	circletab+1,x
	sta	wintabptr
	inx
	inx
	inx
	stx	circleanim
wipe_do	a8
	inc	doawipe
	rts

	longa
	longi
wipeend_do	stz	circleanim
	a8
	dealloc_window wipe
	rts



do_window_wipe_l
	jsr	do_window_wipe
	rtl
do_window_wipe
	a8
	lda	doawipe
	bne	.do
	rts
.do
	a16
	lda	wintabptr
	sta.l	m_wintabptr
	call_mario mbumwipe
	lda.l	m_wintabptr
	sta	wintabptr

	a8
	lda	#1
	sta	doingwipe

	alloc_window wipe		;allocate a window
	lda.l	m_winwbglog
	sta	wm_wbglog,x

	a16
	lda	wintabptr
	cmp	#1
	bne	.ok
	inc	circleanim
.ok
	a8
	jmp	copywh0wh1






