;---------------------------------------------------------------------------
; Pre-expanded BG2VOFS tunnel HDMA tables & DMA updater (Bank 32)
; Moved out of RAMSTUFF.ASM / TRANS.ASM to eliminate ~87.6k mc/frame CPU loop
; and free ~1.2 KB of X-Routines WRAM / Bank 2 ROM.
;---------------------------------------------------------------------------

	public	calctunnelvofs_fast_l,calcbg2voffsets_fast_l
	IFNE	UNIFIED_BUILD
	public	ws_intro_vscale_init_l
	public	ws_title_vscale_init_l,ws_title_pal_dma_l,ws_title_sprites_l
	public	ws_go_vscale_init_l
	public	ws_pep_vscale_init_l
	public	ws_eol_vscale_init_l,ws_eol_vscale_off_l
	ENDC

chequered_hdma_base

cbeginz		=	3192
cstartz		=	cbeginz
cstep		=	128
citerations	=	cstartz/cstep
canimstep	=	4
cscr1		=	16+8
cscr2		=	256+16+8
cscrc		=	112

	IFNE	UNIFIED_BUILD
; Standard / Half-Res tunnel HDMA tables (cyval starts at 10, clamped at 15)
tmp	=	0
	REPT	cstep/canimstep
	run	"chequered_hdma_tab",tmp

cyval	=	10
ctoggle	=	1
czpos	=	-(cbeginz-cstartz)+cstep*2
cypos	=	-60

	REPT	citerations
tmp2	=	czpos
	IFLE	czpos
czpos	=	1
	ENDC
clastyval	=	cyval
cyval	=	(cypos*256)/(czpos)+cscrc
	IFLE	cyval-15
cyval	=	15
	ENDC
ctoggle	=	ctoggle+1
cdiff	=	cyval-clastyval
	IFNE	cdiff
	IFLT	cdiff-127
	db	cdiff
	IFEQ	ctoggle&1
	dw	cscr1
	ELSEIF
	dw	cscr2
	ENDC
	ENDC
	ENDC
	IFEQ	ctoggle&1
czpos	=	tmp2+cstep+(cstep/8)*4
	ELSEIF
czpos	=	tmp2+cstep-(cstep/8)*4
	ENDC
	ENDR

ctoggle	=	1
czpos	=	cstartz-cstep*2
cypos	=	60

	REPT	citerations
	IFLE	czpos
czpos	=	1
	ENDC
clastyval	=	cyval
cyval	=	(cypos*256)/(czpos)+cscrc
ctoggle	=	ctoggle+1
cdiff	=	cyval-clastyval
	IFNE	cdiff
	IFLT	cdiff-127
	db	cdiff
	IFEQ	ctoggle&1
	dw	cscr1
	ELSEIF
	dw	cscr2
	ENDC
	ENDC
	ENDC
czpos	=	czpos-cstep
	ENDR

	db	0
	run	"chequered_hdma_len_",tmp," equ *-chequered_hdma_tab",tmp
cstartz	=	cstartz-canimstep*2
tmp	=	tmp+1
	ENDR

; Full-Res 256x224 tunnel HDMA tables (cyval starts at 0, clamped at 0..225)
cstartz		=	cbeginz
tmp	=	0
	REPT	cstep/canimstep
	run	"chequered_hdma_fr_tab",tmp

cyval	=	0
ctoggle	=	1
czpos	=	-(cbeginz-cstartz)+cstep*2
cypos	=	-60

	REPT	citerations
tmp2	=	czpos
	IFLE	czpos
czpos	=	1
	ENDC
clastyval	=	cyval
cyval	=	(cypos*256)/(czpos)+cscrc
	IFLE	cyval
cyval	=	0
	ENDC
ctoggle	=	ctoggle+1
cdiff	=	cyval-clastyval
	IFNE	cdiff
	IFLT	cdiff-127
	db	cdiff
	IFEQ	ctoggle&1
	dw	cscr1
	ELSEIF
	dw	cscr2
	ENDC
	ENDC
	ENDC
	IFEQ	ctoggle&1
czpos	=	tmp2+cstep+(cstep/8)*4
	ELSEIF
czpos	=	tmp2+cstep-(cstep/8)*4
	ENDC
	ENDR

ctoggle	=	1
czpos	=	cstartz-cstep*2
cypos	=	60

	REPT	citerations
	IFLE	czpos
czpos	=	1
	ENDC
clastyval	=	cyval
cyval	=	(cypos*256)/(czpos)+cscrc
	IFGT	cyval-225
cyval	=	225
	ENDC
ctoggle	=	ctoggle+1
cdiff	=	cyval-clastyval
	IFNE	cdiff
	IFLT	cdiff-127
	db	cdiff
	IFEQ	ctoggle&1
	dw	cscr1
	ELSEIF
	dw	cscr2
	ENDC
	ENDC
	ENDC
czpos	=	czpos-cstep
	ENDR

	db	0
	run	"chequered_hdma_fr_len_",tmp," equ *-chequered_hdma_fr_tab",tmp
cstartz	=	cstartz-canimstep*2
tmp	=	tmp+1
	ENDR

chequered_hdma_ptrs
tmp	=	0
	REPT	cstep/canimstep
	run	"%tdw%tchequered_hdma_tab",tmp,"&WM"
tmp	=	tmp+1
	ENDR

chequered_hdma_lens
tmp	=	0
	REPT	cstep/canimstep
	run	"%tdw%tchequered_hdma_len_",tmp
tmp	=	tmp+1
	ENDR

chequered_hdma_fr_ptrs
tmp	=	0
	REPT	cstep/canimstep
	run	"%tdw%tchequered_hdma_fr_tab",tmp,"&WM"
tmp	=	tmp+1
	ENDR

chequered_hdma_fr_lens
tmp	=	0
	REPT	cstep/canimstep
	run	"%tdw%tchequered_hdma_fr_len_",tmp
tmp	=	tmp+1
	ENDR
	ELSEIF
tmp	=	0
	REPT	cstep/canimstep
	run	"chequered_hdma_tab",tmp

; inner loop of ceiling
	IFNE	FULL_RES_256X224
cyval	=	0
	ELSEIF
cyval	=	10
	ENDC
ctoggle	=	1
czpos	=	-(cbeginz-cstartz)+cstep*2
cypos	=	-60

	REPT	citerations
tmp2	=	czpos
	IFLE	czpos
czpos	=	1
	ENDC
clastyval	=	cyval
cyval	=	(cypos*256)/(czpos)+cscrc
	IFNE	FULL_RES_256X224
	IFLE	cyval
cyval	=	0
	ENDC
	ELSEIF
	IFLE	cyval-15
cyval	=	15
	ENDC
	ENDC
ctoggle	=	ctoggle+1
cdiff	=	cyval-clastyval
	IFNE	cdiff
	IFLT	cdiff-127
	db	cdiff
	IFEQ	ctoggle&1
	dw	cscr1
	ELSEIF
	dw	cscr2
	ENDC
	ENDC
	ENDC
	IFEQ	ctoggle&1
czpos	=	tmp2+cstep+(cstep/8)*4
	ELSEIF
czpos	=	tmp2+cstep-(cstep/8)*4
	ENDC
	ENDR

; inner loop of floor
ctoggle	=	1
czpos	=	cstartz-cstep*2
cypos	=	60

	REPT	citerations
	IFLE	czpos
czpos	=	1
	ENDC
clastyval	=	cyval
cyval	=	(cypos*256)/(czpos)+cscrc
	IFNE	FULL_RES_256X224
	IFGT	cyval-225
cyval	=	225
	ENDC
	ENDC
ctoggle	=	ctoggle+1
cdiff	=	cyval-clastyval
	IFNE	cdiff
	IFLT	cdiff-127
	db	cdiff
	IFEQ	ctoggle&1
	dw	cscr1
	ELSEIF
	dw	cscr2
	ENDC
	ENDC
	ENDC
czpos	=	czpos-cstep
	ENDR

	db	0
	run	"chequered_hdma_len_",tmp," equ *-chequered_hdma_tab",tmp
cstartz	=	cstartz-canimstep*2
tmp	=	tmp+1
	ENDR

chequered_hdma_ptrs
tmp	=	0
	REPT	cstep/canimstep
	run	"%tdw%tchequered_hdma_tab",tmp,"&WM"
tmp	=	tmp+1
	ENDR

chequered_hdma_lens
tmp	=	0
	REPT	cstep/canimstep
	run	"%tdw%tchequered_hdma_len_",tmp
tmp	=	tmp+1
	ENDR
	ENDC

; Entry: a16i16 (from TRANS.ASM calctunnelvofs). Exit: a16i16, DB preserved.
calctunnelvofs_fast_l
	a8i16
	IFNE	UNIFIED_BUILD
	lda.l	ws_intro_vscale
	beq	.ctv_no_wsi
	lda	#2
	sta	bg2vofsclear
	jsr	ws_intro_vscale_update
	a16
	rtl
.ctv_no_wsi
	shorta
	ENDC
	lda	inatunnel
	lbeq	.chkclr
	lda	#2
	sta	bg2vofsclear

	; Wait outside H-Blank HDMA window (like dmahpos) before triggering Ch0 DMA.
	i8
	lda	stat78r
.vw	lda	slhvr
	ldx	ophctr
	lda	ophctr
	and	#1
	bne	.vw
	cpx	#90
	bcc	.vw
	cpx	#100
	bcs	.vw
	lda	opvctr
	xba
	lda	opvctr
	and	#1
	bne	.vw
	xba
	cmp	#2
	bcc	.vw
	cmp	#252
	bcs	.vw
	IFNE	FULL_RES_256X224
	pha
	lda.l	w_fullres
	beq	.ctv_v192
	pla
	cmp	#gameVW_Pos_full-5
	bcc	.vok
	cmp	#gameVW_Pos_full+1
	bcc	.vw
	bra	.vok
.ctv_v192
	pla
	ENDC
	IFNE	UNIFIED_BUILD
	pha
	lda.l	hr_wide_active
	beq	.ctv_vstd
	pla
	cmp	#gameVW_Pos_hrw-5
	bcc	.vok
	cmp	#gameVW_Pos_hrw+1
	bcc	.vw
	bra	.vok
.ctv_vstd
	pla
	ENDC
	cmp	#gameVW_Pos-5
	bcc	.vok
	cmp	#gameVW_Pos+1
	bcc	.vw
.vok

	i16
	disable
	ldx	hdmabg2vofs2
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	bne	.ctv_fr_dst
	ENDC
	inx
	inx
	inx
.ctv_fr_dst
	stx	wmaddl
	stz	wmaddh

	a16
	lda	oldviewposz
	lsr	a
	lsr	a
	and	#62
	tax

	IFNE	UNIFIED_BUILD
	lda.l	w_fullres
	and	#$00ff
	beq	.ctv_std_tab
	lda.l	chequered_hdma_fr_ptrs,x
	sta	ch0addra1tl
	lda.l	chequered_hdma_fr_lens,x
	sta	ch0dataddrl
	bra	.ctv_tab_ok
.ctv_std_tab
	ENDC
	lda.l	chequered_hdma_ptrs,x
	sta	ch0addra1tl
	lda.l	chequered_hdma_lens,x
	sta	ch0dataddrl
.ctv_tab_ok

	a8
	lda	#(wmdata&$ff)
	sta	ch0addrb
	lda	#(chequered_hdma_base>>16)
	sta	ch0atbank
	stz	ch0params
	lda	#1
	sta	mdmaen
	enable
	a16
	rtl

.chkclr
	shorta
	IFNE	UNIFIED_BUILD
	lda.l	ws_title_vscale
	ora.l	ws_go_vscale
	bne	.done			; Title / Game Over owns static Ch 4 BG2VOFS table
	ENDC
	lda	bg2vofsclear
	beq	.done
	dec	bg2vofsclear
	ldx	hdmabg2vofs2
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	bne	.ctv_fr_clr
	ENDC
	inx
	inx
	inx
.ctv_fr_clr
	stx	wmaddl
	stz	wmaddh
	lda	#1
	sta.l	wmdata
	lda	#0
	sta.l	wmdata
	sta.l	wmdata
	sta.l	wmdata
.done
	a16
	rtl

	IFNE	UNIFIED_BUILD
;---------------------------------------------------------------------------
; Widescreen Opening Cinematic (bg_intro_1) BG2VOFS Vertical Stretch (Option A2)
;
; Stretches BG2 vertically by 16 / WS_SCALE_NUM anchored at screen Y = 132
; (Corneria center when bg2scroll = 232) via Ch 4 WRAM HDMA ($2110 BG2VOFS).
; Table format: pairs of (run_len [1..127], signed_delta_byte), terminated by 0.
; Generated at assembly time from WS_SCALE_NUM in SF/CONFIG/GAME.INC.
;---------------------------------------------------------------------------
ws_iv_step	=	16-WS_SCALE_NUM
ws_iv_anchor	=	132
ws_iv_base	=	(ws_iv_anchor*ws_iv_step)/16

; Full-Res 256x224: rows y = 0..223 (written at hdmabg2vofs+0)
ws_intro_vtab_fr
ws_iv_y		=	0
ws_iv_curd	=	ws_iv_base-((ws_iv_y*ws_iv_step)/16)
ws_iv_run	=	0
	REPT	224
ws_iv_newd	=	ws_iv_base-((ws_iv_y*ws_iv_step)/16)
	IFNE	ws_iv_newd-ws_iv_curd
	db	ws_iv_run,ws_iv_curd&$ff
ws_iv_curd	=	ws_iv_newd
ws_iv_run	=	1
	ELSEIF
	IFGE	ws_iv_run-127
	db	ws_iv_run,ws_iv_curd&$ff
ws_iv_run	=	1
	ELSEIF
ws_iv_run	=	ws_iv_run+1
	ENDC
	ENDC
ws_iv_y		=	ws_iv_y+1
	ENDR
	IFNE	ws_iv_run
	db	ws_iv_run,ws_iv_curd&$ff
	ENDC
	db	0

; Standard / Half-Res (192 / 200 line): rows y = 10..223 (written at hdmabg2vofs+3,
; preserving the 3-byte (db 10, dw 0) top-blank header expected by tunnel HDMA)
ws_intro_vtab_192
ws_iv_y		=	10
ws_iv_curd	=	ws_iv_base-((ws_iv_y*ws_iv_step)/16)
ws_iv_run	=	0
	REPT	214
ws_iv_newd	=	ws_iv_base-((ws_iv_y*ws_iv_step)/16)
	IFNE	ws_iv_newd-ws_iv_curd
	db	ws_iv_run,ws_iv_curd&$ff
ws_iv_curd	=	ws_iv_newd
ws_iv_run	=	1
	ELSEIF
	IFGE	ws_iv_run-127
	db	ws_iv_run,ws_iv_curd&$ff
ws_iv_run	=	1
	ELSEIF
ws_iv_run	=	ws_iv_run+1
	ENDC
	ENDC
ws_iv_y		=	ws_iv_y+1
	ENDR
	IFNE	ws_iv_run
	db	ws_iv_run,ws_iv_curd&$ff
	ENDC
	db	0

; Populate both hdmabg2vofs1 & hdmabg2vofs2 right before bg_intro_1 enables Ch 4 HDMA.
; Entry: a8i16, any DB. Exit: preserves A/I/DB.
	shorta
	longi
ws_intro_vscale_init_l
	php
	phb
	phk
	plb
	a8i16
	lda	#2
	sta.l	$7e0000+bg2vofsclear

	; Fill hdmabg2vofs1 (live buffer)
	a16
	lda.l	$7e0000+hdmabg2vofs1
	tax
	a8
	jsr	ws_intro_fill_mode_buf

	; Fill hdmabg2vofs2 (back buffer)
	a16
	lda.l	$7e0000+hdmabg2vofs2
	tax
	a8
	jsr	ws_intro_fill_mode_buf

	plb
	plp
	rtl

; Per-frame update of back buffer hdmabg2vofs2 (called from calctunnelvofs_fast_l).
; Entry: a8i16, any DB. Exit: a8i16, DB preserved.
	shorta
	longi
ws_intro_vscale_update
	phb
	phk
	plb
	a16
	lda.l	$7e0000+hdmabg2vofs2
	tax
	a8
	jsr	ws_intro_fill_mode_buf
	plb
	rts

; Select table/header for current mode and fill WRAM $7E HDMA buffer at X.
; Entry: a8i16, DB = Bank 32, X = buffer base in $7E.
	shorta
	longi
ws_intro_fill_mode_buf
	lda.l	w_fullres
	bne	.wif_fr
	; Ensure top 10-line blank header (db 10, dw 0) is intact for 192/200-line modes
	lda	#10
	sta.l	$7e0000,x
	lda	#0
	sta.l	$7e0001,x
	sta.l	$7e0002,x
	inx
	inx
	inx
	ldy	#ws_intro_vtab_192&WM
	bra	ws_intro_fill_buf
.wif_fr
	ldy	#ws_intro_vtab_fr&WM

; Expand Bank 32 (run_len, signed_delta) table at Y into WRAM $7E HDMA table at X
; using live 16-bit bg2scroll (wrapped mod 512). Interrupt-safe (no wmdata / sei).
ws_intro_fill_buf
	lda.w	0,y			; run_len (0 = end)
	beq	.wiv_end
	sta.l	$7e0000,x		; HDMA line-count byte
	inx
	lda.w	1,y			; signed 8-bit delta (sets N flag)
	bmi	.wiv_neg
	a16
	and	#$00ff
	bra	.wiv_add
.wiv_neg
	a16
	ora	#$ff00
.wiv_add
	clc
	adc.l	$7e0000+bg2scroll
	and	#$01ff			; wrap cleanly mod 512 (64x64 BG2 tilemap)
	sta.l	$7e0000,x		; 16-bit BG2VOFS (lo, hi)
	inx
	inx
	iny
	iny
	a8
	bra	ws_intro_fill_buf
.wiv_end
	lda	#0
	sta.l	$7e0000,x		; HDMA terminator byte
	rts

;---------------------------------------------------------------------------
; Widescreen Title Screen (bg_title_1) Packed BG2 + BG3 HDMA Stretch (16/WS_SCALE_NUM)
;
; Fits BOTH the STAR FOX logo (BG3) and full Star Fox team portrait (BG2) inside
; the 192-line real-hardware-safe viewport (Y = 16..207) at exact 16 / WS_SCALE_NUM:
;   - Ch 5 (BG3VOFS $2112, WRAM $7F:ws_title_bg3vofs):
;       STAR FOX logo (tilemap 32..87, 56 px) stretched at Y = 16 .. 16+logo_h-1
;       transparent gap -> crisp unstretched copyright (tilemap 208..215) at Y = 199..206
;   - Ch 4 (BG2VOFS $2110, WRAM $7E:hdmabg2vofs1/2+3, preserving (10,0,0) header):
;       starry space Y = 16 .. y_top-1 -> full Team Portrait (tilemap 363..455, 93 px)
;       stretched cleanly from Y = y_top .. 207 (zero face/collar clipping!)
;   - OAM sprites (tiles $71..$7B in OBJ Table 0 @ $6000 = BG2 tiles $171..$17B!):
;       repositions TM and PUSH START cleanly in the gap with zero extra VRAM/ROM tiles!
;---------------------------------------------------------------------------
wt_logo_h	=	(56*16)/WS_SCALE_NUM
wt_port_h	=	(95*16)/WS_SCALE_NUM
wt_port_top	=	208-wt_port_h
wt_logo_end	=	16+wt_logo_h
wt_tm_y		=	16+wt_logo_h-31		; Y=66 -> renders scanlines 67..74 above sun

; Static Ch 5 BG3VOFS HDMA table (copied to WRAM $7F:ws_title_bg3vofs so RON=1 safe)
; Uses exact real-SNES PPU phase: display line y = scanline V=y+1 -> py = (y+1)+BGnVOFS.
ws_title_bg3_tab
	; Y = 0..15 (16 lines inside top blank -> empty row 120)
	db	16
	dw	120
	; Y = 16 .. 16+wt_logo_h-1 (STAR FOX logo rows 32..87 stretched by 16/WS_SCALE_NUM)
wt_y		=	16
wt_curv		=	(32+(((wt_y-16)*WS_SCALE_NUM)/16)-(wt_y+1))&$ff
wt_run		=	0
	REPT	wt_logo_h
wt_newv		=	(32+(((wt_y-16)*WS_SCALE_NUM)/16)-(wt_y+1))&$ff
	IFNE	wt_newv-wt_curv
	db	wt_run
	dw	wt_curv
wt_curv		=	wt_newv
wt_run		=	1
	ELSEIF
	IFGE	wt_run-127
	db	wt_run
	dw	wt_curv
wt_run		=	1
	ELSEIF
wt_run		=	wt_run+1
	ENDC
	ENDC
wt_y		=	wt_y+1
	ENDR
	IFNE	wt_run
	db	wt_run
	dw	wt_curv
	ENDC
	; Y = wt_logo_end .. 194 (transparent gap -> BG3 blank rows 90..187)
wt_bg3_gap	=	195-wt_logo_end
	IFGT	wt_bg3_gap
	db	wt_bg3_gap
	dw	(90-(wt_logo_end+1))&$ff
	ENDC
	; Y = 195..205 (11 lines unstretched, vofs=10 -> real-SNES V=196..206 renders
	; 2 blank lead-in rows 206..207 + full copyright 208..215 + 1 blank 216 above bottom blank!)
	db	11
	dw	10
	db	0
ws_title_bg3_tab_end

; Static Ch 4 BG2VOFS HDMA table (written at hdmabg2vofs1/2+3, covering Y = 10..207)
ws_title_bg2_tab
	; Y = 10..15 (6 lines inside top blank -> starry space row 256)
	db	6
	dw	(256-11)&$1ff
	; Y = 16 .. wt_port_top-1 (starry space, split if >64 lines so never enters TM @ 328)
wt_bg2_gap	=	wt_port_top-16
	IFGT	wt_bg2_gap-64
	db	64
	dw	(256-17)&$1ff
	db	wt_bg2_gap-64
	dw	(256-(16+64+1))&$1ff
	ELSEIF
	IFGT	wt_bg2_gap
	db	wt_bg2_gap
	dw	(256-17)&$1ff
	ENDC
	ENDC
	; Y = wt_port_top .. 207 (2 starry lead-in rows 361..362 + Portrait 363..455 stretched)
wt_y		=	wt_port_top
wt_curv		=	(361+(((wt_y-wt_port_top)*WS_SCALE_NUM)/16)-(wt_y+1))&$1ff
wt_run		=	0
	REPT	wt_port_h
wt_newv		=	(361+(((wt_y-wt_port_top)*WS_SCALE_NUM)/16)-(wt_y+1))&$1ff
	IFNE	wt_newv-wt_curv
	db	wt_run
	dw	wt_curv
wt_curv		=	wt_newv
wt_run		=	1
	ELSEIF
	IFGE	wt_run-127
	db	wt_run
	dw	wt_curv
wt_run		=	1
	ELSEIF
wt_run		=	wt_run+1
	ENDC
	ENDC
wt_y		=	wt_y+1
	ENDR
	IFNE	wt_run
	db	wt_run
	dw	wt_curv
	ENDC
	db	0
ws_title_bg2_tab_end

; Static 2-sprite OAM table (8 bytes: X, Y, tile, attr) for TM (PUSH START hidden in WS)
; Tiles $71..$72 in OBJ Table 0 ($6000 word) alias BG2 CP tiles $171..$172 ($6710..$6720)!
; Attr $30 = OBJ Pal 0 (BG2 pal 4 = TM), Prio 3
ws_title_oam_tab
	; TM (2 sprites, right of STAR FOX X & above sun)
	db	214,wt_tm_y,$71,$30
	db	222,wt_tm_y,$72,$30
ws_title_oam_tab_end

; Initialize Title screen Widescreen HDMA buffers (Ch 4 BG2VOFS + Ch 5 BG3VOFS)
; Entry: a8i16, any DB. Exit: preserves A/I/DB.
	shorta
	longi
ws_title_vscale_init_l
	php
	phb
	phk
	plb
	a8i16
	lda	#0
	sta.l	$7e0000+bg2vofsclear	; prevent calctunnelvofs .chkclr from wiping BG2VOFS

	; 1. Copy Ch 5 BG3VOFS HDMA table into WRAM $7F:ws_title_bg3vofs
	ldx	#0
.wt_cp3
	lda.w	ws_title_bg3_tab,x
	sta.l	ws_title_bg3vofs,x
	inx
	cpx	#(ws_title_bg3_tab_end-ws_title_bg3_tab)
	bne	.wt_cp3

	; Program Ch 5 HDMA registers ($4350..$4357) for $2112 BG3VOFS (%010 = 2 writes same reg)
	lda	#%010
	sta.l	$004350
	lda	#(bg3vofs&$ff)
	sta.l	$004351
	a16
	lda	#(ws_title_bg3vofs&WM)
	sta.l	$004352
	a8
	lda	#(ws_title_bg3vofs>>16)
	sta.l	$004354
	lda	#0
	sta.l	$004357

	; 2. Populate BOTH hdmabg2vofs1 & hdmabg2vofs2 in WRAM $7E (preserving (10,0,0) header)
	a16
	lda.l	$7e0000+hdmabg2vofs1
	tax
	a8
	jsr	ws_title_fill_bg2

	a16
	lda.l	$7e0000+hdmabg2vofs2
	tax
	a8
	jsr	ws_title_fill_bg2

	; Ensure OAM high table for sprites 0..15 is 0 (small 8x8, X_msb=0)
	lda	#0
	sta.l	$7e0000+spriteblk+512
	sta.l	$7e0000+spriteblk+513
	sta.l	$7e0000+spriteblk+514
	sta.l	$7e0000+spriteblk+515

	plb
	plp
	rtl

	shorta
	longi
ws_title_fill_bg2
	lda	#10
	sta.l	$7e0000,x
	lda	#0
	sta.l	$7e0001,x
	sta.l	$7e0002,x
	inx
	inx
	inx
	ldy	#0
.wt_cp2
	lda.w	ws_title_bg2_tab,y
	sta.l	$7e0000,x
	inx
	iny
	cpy	#(ws_title_bg2_tab_end-ws_title_bg2_tab)
	bne	.wt_cp2
	rts

; Called from do_cgram_flash_dma (irqbit3, VBlank/forced-blank, RON=0, a8i16, DB=$00/$80).
; Copies Title BG2 palette 4 (TM) into OBJ CGRAM palette 0.
wt_pal4	equ	pal0palette+4*32
	shorta
	longi
ws_title_pal_dma_l
	dmacgram	0,128,wt_pal4,32
	lda	#0
	sta.l	ws_title_pal_dirty
	rtl

; Called from do_sprites_l (a8i16) on Title screen when ws_title_vscale != 0.
; Populates OAM entries 0..1 (8 bytes) with repositioned TM (PUSH START hidden).
	shorta
	longi
ws_title_sprites_l
	phb
	phk
	plb
	ldx	#0
.wt_oam
	lda.w	ws_title_oam_tab,x
	sta.l	$7e0000+spriteblk,x
	inx
	cpx	#(ws_title_oam_tab_end-ws_title_oam_tab)
	bne	.wt_oam
	a16
	lda	#(ws_title_oam_tab_end-ws_title_oam_tab)
	sta.l	$7e0000+spritespos
	a8
	plb
	rtl

;---------------------------------------------------------------------------
; Widescreen Game Over Screen (bg_gameover_1) Andross BG2VOFS HDMA Stretch
; Stretches Andross (2 starry lead-in rows 46..47 + Andross 48..156 = 111 px)
; by 16/WS_SCALE_NUM into Y = 14..14+wg_h-1 (14..174 at WS_SCALE_NUM=11),
; using exact real-SNES PPU phase V = y+1 (py = y+1+BG2VOFS).
;---------------------------------------------------------------------------
wg_h		=	(111*16)/WS_SCALE_NUM
	IFGT	wg_h-192
wg_h		=	192
	ENDC
wg_end		=	14+wg_h

; 192-line modes (written at hdmabg2vofs1/2+3, preserving (10,0,0) header)
ws_go_bg2_tab_192
	db	4
	dw	(0-11)&$1ff
wg_y		=	14
wg_curv		=	(46+(((wg_y-14)*WS_SCALE_NUM)/16)-(wg_y+1))&$1ff
wg_run		=	0
	REPT	wg_h
wg_newv		=	(46+(((wg_y-14)*WS_SCALE_NUM)/16)-(wg_y+1))&$1ff
	IFNE	wg_newv-wg_curv
	db	wg_run
	dw	wg_curv
wg_curv		=	wg_newv
wg_run		=	1
	ELSEIF
	IFGE	wg_run-127
	db	wg_run
	dw	wg_curv
wg_run		=	1
	ELSEIF
wg_run		=	wg_run+1
	ENDC
	ENDC
wg_y		=	wg_y+1
	ENDR
	IFNE	wg_run
	db	wg_run
	dw	wg_curv
	ENDC
	IFGT	206-wg_end
	db	206-wg_end
	dw	(160-(wg_end+1))&$1ff
	ENDC
	db	0
ws_go_bg2_tab_192_end

; Full-Res 256x224 mode (written at hdmabg2vofs1/2+0, Y = 0..223)
ws_go_bg2_tab_fr
	db	14
	dw	0
wg_y		=	14
wg_curv		=	(46+(((wg_y-14)*WS_SCALE_NUM)/16)-(wg_y+1))&$1ff
wg_run		=	0
	REPT	wg_h
wg_newv		=	(46+(((wg_y-14)*WS_SCALE_NUM)/16)-(wg_y+1))&$1ff
	IFNE	wg_newv-wg_curv
	db	wg_run
	dw	wg_curv
wg_curv		=	wg_newv
wg_run		=	1
	ELSEIF
	IFGE	wg_run-127
	db	wg_run
	dw	wg_curv
wg_run		=	1
	ELSEIF
wg_run		=	wg_run+1
	ENDC
	ENDC
wg_y		=	wg_y+1
	ENDR
	IFNE	wg_run
	db	wg_run
	dw	wg_curv
	ENDC
	IFGT	224-wg_end
	db	224-wg_end
	dw	(160-(wg_end+1))&$1ff
	ENDC
	db	0
ws_go_bg2_tab_fr_end

; Initialize Game Over Widescreen Ch 4 BG2VOFS HDMA buffers & hardware ptr.
; Entry: a8i16, any DB. Exit: preserves A/I/DB.
	shorta
	longi
ws_go_vscale_init_l
	php
	phb
	phk
	plb
	a8i16
	lda	#0
	sta.l	$7e0000+bg2vofsclear

	a16
	lda.l	$7e0000+hdmabg2vofs1
	tax
	sta.l	$004342			; gameover_l sets bg2vofsoverride=1 -> ensure Ch4 points here
	a8
	lda	#$7e
	sta.l	$004344
	jsr	ws_go_fill_buf

	a16
	lda.l	$7e0000+hdmabg2vofs2
	tax
	a8
	jsr	ws_go_fill_buf

	plb
	plp
	rtl

	shorta
	longi
ws_go_fill_buf
	lda.l	w_fullres
	bne	.wgf_fr
	lda	#10
	sta.l	$7e0000,x
	lda	#0
	sta.l	$7e0001,x
	sta.l	$7e0002,x
	inx
	inx
	inx
	ldy	#0
.wgf_cp192
	lda.w	ws_go_bg2_tab_192,y
	sta.l	$7e0000,x
	inx
	iny
	cpy	#(ws_go_bg2_tab_192_end-ws_go_bg2_tab_192)
	bne	.wgf_cp192
	rts
.wgf_fr
	ldy	#0
.wgf_cpfr
	lda.w	ws_go_bg2_tab_fr,y
	sta.l	$7e0000,x
	inx
	iny
	cpy	#(ws_go_bg2_tab_fr_end-ws_go_bg2_tab_fr)
	bne	.wgf_cpfr
	rts

;---------------------------------------------------------------------------
; Widescreen Pre-Level General Pepper Briefing (PLANETS.ASM)
;   - Ch 4 (BG2VOFS $2110, $7F:ws_pep_bg2vofs), exact real-SNES phase V = y+1:
;       Y = 0..28  : top blank (xhdma_inidisp2 = 29 -> visible starts Y=29)
;       Y = 29..43 : vofs=16 -> real-SNES py=46..60 (2 blank lead-in + FULL Title 48..59 + 1 blank)
;       Y = 44..163: 2 blank lead-in (78..79) + FULL Pepper & Fox (80..159) stretched 16/WS_SCALE_NUM
;                    (2px top border Y=47..48, 2px bottom border Y=162..163!)
;       Y = 164..207: vofs=0 -> real-SNES py=165..208 (3 blank lead-in 165..167 + FULL Dialogue 168..207!)
;   - BG1 planet/stage card is already X-scaled by mdrawtsphere/musprite (no BG1 HDMA needed).
;---------------------------------------------------------------------------
wp_band_h	=	(83*16)/WS_SCALE_NUM
	IFGT	wp_band_h-120
wp_band_h	=	120
	ENDC
wp_band_end	=	44+wp_band_h

ws_pep_bg2_tab
	; Y = 0..28 (top forced blank -> empty row 0)
	db	29
	dw	0
	; Y = 29..43 (15 lines: real-SNES V=30..44 + 16 = py 46..60 -> 2 blank + full Title 48..59 + 1 blank)
	db	15
	dw	16
	; Y = 44 .. 44+wp_band_h-1 (2 blank lead-in 78..79 + Pepper 80..159 & Fox 120..159 stretched)
wp_y		=	44
wp_curv		=	(78+(((wp_y-44)*WS_SCALE_NUM)/16)-(wp_y+1))&$1ff
wp_run		=	0
	REPT	wp_band_h
wp_newv		=	(78+(((wp_y-44)*WS_SCALE_NUM)/16)-(wp_y+1))&$1ff
	IFNE	wp_newv-wp_curv
	db	wp_run
	dw	wp_curv
wp_curv		=	wp_newv
wp_run		=	1
	ELSEIF
	IFGE	wp_run-127
	db	wp_run
	dw	wp_curv
wp_run		=	1
	ELSEIF
wp_run		=	wp_run+1
	ENDC
	ENDC
wp_y		=	wp_y+1
	ENDR
	IFNE	wp_run
	db	wp_run
	dw	wp_curv
	ENDC
	; If WS_SCALE_NUM > 11, pad cleanly with blank row 64 up to Y = 164 so Y=164..166 stay black
	IFGT	164-wp_band_end
	db	164-wp_band_end
	dw	(64-(wp_band_end+1))&$1ff
	ENDC
	; Y = 164..207 (44 lines, vofs = 0 -> real-SNES V=165..208 = 3 blank lead-in 165..167 + FULL Dialogue 168..207!)
	db	44
	dw	0
	db	0
ws_pep_bg2_tab_end

; Initialize Pepper Briefing Ch 4 (BG2VOFS) WRAM $7F HDMA table.
; (BG1 planet/stage card is ALREADY anamorphically X-scaled by mdrawtsphere/musprite!)
; Entry: a8i16, any DB. Exit: preserves A/I/DB.
	shorta
	longi
ws_pep_vscale_init_l
	php
	phb
	phk
	plb
	a8i16

	ldx	#0
.wp_cp2
	lda.w	ws_pep_bg2_tab,x
	sta.l	ws_pep_bg2vofs,x
	inx
	cpx	#(ws_pep_bg2_tab_end-ws_pep_bg2_tab)
	bne	.wp_cp2

	; Program Ch 4 -> $2110 (BG2VOFS) from $7F:ws_pep_bg2vofs
	lda	#%010
	sta.l	$004340
	lda	#(bg2vofs&$ff)
	sta.l	$004341
	a16
	lda	#(ws_pep_bg2vofs&WM)
	sta.l	$004342
	a8
	lda	#(ws_pep_bg2vofs>>16)
	sta.l	$004344
	lda	#0
	sta.l	$004347

	; Enable Ch 1 (INIDISP) + Ch 4 (BG2VOFS)
	lda	#(1<<1)!(1<<4)
	sta.l	$00420c

	plb
	plp
	rtl

;---------------------------------------------------------------------------
; Widescreen End-of-Level Teammate Portraits — Option A (Ch 5 BG1VOFS HDMA)
; Stretches ONLY the 3 teammate portraits (2 sky lead-in rows 102..103 +
; BG1 rows 104..143 + 1 sky trail row 144 = 43 rows) at full 32px horizontal
; resolution by 16/WS_SCALE_NUM across Y = 96..157 (real-SNES phase V=y+1),
; keeping SCORE / TOTAL SCORE / SHIELD OF TEAMMATES crisp above (Y=0..95)
; and HP bars / teammate names crisp below (shifted cleanly down by +13 px).
;---------------------------------------------------------------------------
we_h		=	(43*16)/WS_SCALE_NUM
	IFGT	we_h-64
we_h		=	64
	ENDC
we_end		=	96+we_h

ws_eol_bg1_tab
	; Y = 0..95 (96 lines crisp SCORE / TOTAL SCORE / SHIELD OF TEAMMATES -> vofs = 0)
	db	96
	dw	0
	; Y = 96 .. 96+we_h-1 (2 sky lead-in 102..103 + Peppy/Falco/Slippy 104..143 stretched)
we_y		=	96
we_curv		=	(102+(((we_y-96)*WS_SCALE_NUM)/16)-(we_y+1))&$1ff
we_run		=	0
	REPT	we_h
we_newv		=	(102+(((we_y-96)*WS_SCALE_NUM)/16)-(we_y+1))&$1ff
	IFNE	we_newv-we_curv
	db	we_run
	dw	we_curv
we_curv		=	we_newv
we_run		=	1
	ELSEIF
	IFGE	we_run-127
	db	we_run
	dw	we_curv
we_run		=	1
	ELSEIF
we_run		=	we_run+1
	ENDC
	ENDC
we_y		=	we_y+1
	ENDR
	IFNE	we_run
	db	we_run
	dw	we_curv
	ENDC
	; Y = we_end..223 (crisp unstretched HP bars & names shifted cleanly below portraits)
	db	224-we_end
	dw	(145-(we_end+1))&$1ff
	db	0
ws_eol_bg1_tab_end

; Enable End-of-Level Option A Ch 5 BG1VOFS HDMA (reuses $7F:ws_pep_bg1vofs).
; Entry: a8i16, any DB. Exit: preserves P/DB.
	shorta
	longi
ws_eol_vscale_init_l
	php
	phb
	phk
	plb
	a8i16
	ldx	#0
.we_cp
	lda.w	ws_eol_bg1_tab,x
	sta.l	ws_pep_bg1vofs,x
	inx
	cpx	#(ws_eol_bg1_tab_end-ws_eol_bg1_tab)
	bne	.we_cp

	lda	#%010
	sta.l	$004350
	lda	#(bg1vofs&$ff)
	sta.l	$004351
	a16
	lda	#(ws_pep_bg1vofs&WM)
	sta.l	$004352
	a8
	lda	#(ws_pep_bg1vofs>>16)
	sta.l	$004354
	lda	#0
	sta.l	$004357

	lda.l	$7e0000+hdmaen_gc
	ora	#$20
	sta.l	$7e0000+hdmaen_gc
	sta.l	$00420c
	plb
	plp
	rtl

; Disable End-of-Level Ch 5 BG1VOFS HDMA cleanly on exit.
	shorta
	longi
ws_eol_vscale_off_l
	php
	a8
	lda.l	$7e0000+hdmaen_gc
	and	#$df
	sta.l	$7e0000+hdmaen_gc
	sta.l	$00420c
	lda	#0
	sta.l	$00210e
	sta.l	$00210e
	plp
	rtl
	ENDC

; Unrolled 8x BG2 vertical offset table updater (Bank 32 — saves ~90 B in Bank 2 & ~2x faster!)
; Entry: DB=$00/$80 (or any; preserves DB), any A/I. Exit: a16i16.
calcbg2voffsets_fast_l
	phb
	a8
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	ai16
	stz	dobg2
	lda	dovofs
	and	#$ff
	lbeq	.cb2_ret

	lda	dozrot
	and	#$ff
	bne	.cb2_rot
	lda	#0
	bra	.cb2_got
.cb2_rot
	lda	plrotz
	lbmi	.cb2_neg
.cb2_got
	swa
	and	#7
	asl	a
	tax
	lda.l	bg2ptrs,x
	cmp	lastrot
	lbeq	.cb2_ret
	sta	lastrot
	tax
	ldy	#0
.cb2_lp
_off	=	0
	REPT	8
	lda	_off,x
	clc
	adc	bg2scroll
	sta.w	bg2voffsbak+_off,y
_off	=	_off+2
	ENDR
	txa
	clc
	adc	#16
	tax
	tya
	clc
	adc	#16
	tay
	cmp	#64
	bne	.cb2_lp
	lda	#1
	sta	dobg2
.cb2_ret
	plb
	rtl

.cb2_neg
	nega
	swa
	and	#7
	asl	a
	tax
	lda.l	bg2ptrs,x
	cmp	lastrot
	beq	.cb2_ret
	sta	lastrot
	clc
	adc	#56
	tax
	ldy	#0
.cb2_lp2
	lda	6,x
	clc
	adc	bg2scroll
	sta.w	bg2voffsbak,y
	lda	4,x
	clc
	adc	bg2scroll
	sta.w	bg2voffsbak+2,y
	lda	2,x
	clc
	adc	bg2scroll
	sta.w	bg2voffsbak+4,y
	lda	0,x
	clc
	adc	bg2scroll
	sta.w	bg2voffsbak+6,y
	txa
	sec
	sbc	#8
	tax
	tya
	clc
	adc	#8
	tay
	cmp	#64
	bne	.cb2_lp2
	lda	#1
	sta	dobg2
	plb
	rtl

	IFNE	HALF_RES_30FPS
	IFNE	UNIFIED_BUILD
	public	hdma_bg1vofs_2x_96,hdma_bg1vofs_2x_100,dma_halfres_p1_l,dma_halfres_p2_l

; Ch6 BG1VOFS 2:1 vertical stretch HDMA table (224x96 Half-Res Fast)
hdma_bg1vofs_2x_96
	IFNE	EXTENDED_BLANK_188
	db	19
	dw	0
	ELSEIF
	db	17
	dw	0
	ENDC
_hr_vofs	=	1
	REPT	marioNum_row_96*8-2
	db	2
	dw	(-_hr_vofs)&WM
_hr_vofs	=	_hr_vofs+1
	ENDR
	db	1
	dw	(-_hr_vofs)&WM
	db	0
hdma_bg1vofs_2x_96_end

; Ch6 BG1VOFS 2:1 vertical stretch HDMA table (256x100 Half-Res Full Screen)
hdma_bg1vofs_2x_100
	db	13
	dw	(-12)&WM
_hr_vofs	=	13
	REPT	marioVis_rows_100-1
	db	2
	dw	(-_hr_vofs)&WM
_hr_vofs	=	_hr_vofs+1
	ENDR
	db	1
	dw	(-_hr_vofs)&WM
	db	0
hdma_bg1vofs_2x_100_end

; Unrolled column VRAM DMA Pass 1 (dispatches 256x100 vs 224x96 at entry)
; Entry: a8i16, X = vmap1, ramnastyoff active, DB = $00/$80
dma_halfres_p1_l
	a8i16
	stx	vmaddl
	lda	#$80
	sta	vmainc
	lda	#$01
	sta	ch0params
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	lda	#(bitmapbase>>16)
	sta	ch0atbank
	lda.l	hr_wide_active
	bne	.p1_u_wide
	ldy	#(marioNum_row_96*gamechar_size)
	lda	#$01
	xba
	lda	showmap+1
	ldx	#14
	bra	.p1_dbloop
.p1_u_wide
	ldy	#(marioNum_row_100*gamechar_size)
	lda	#$01
	xba
	lda	showmap+1
	ldx	#15			; 15 cols (6,240 B, ends V~253.0) leaves 9 lines before V=0 for Face Pt1 + 2 text chunks!
.p1_dbloop
	stz	ch0addra1tl
	sta	ch0addra1th
	sty	ch0dataddrl
	xba
	sta	mdmaen		; 8-bit $420B ONLY — preserves $420C HDMAEN!
	xba
	inc	a
	inc	a
	dex
	bne	.p1_dbloop
	rtl

; Unrolled column VRAM DMA Pass 2 (dispatches 256x100 vs 224x96 at entry)
; Entry: a8i16, X = vmap1, ramnastyoff active, DB = $00/$80
dma_halfres_p2_l
	a8i16
	lda.l	hr_wide_active
	bne	.p2_u_wide
	a16
	txa
	clc
	adc	#(14*marioNum_row_96*16)	; 14 cols * 12 tiles * 16 words = $0A80 words
	sta	vmaddl
	a8
	lda	#$80
	sta	vmainc
	lda	#$01
	sta	ch0params
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	lda	#(bitmapbase>>16)
	sta	ch0atbank
	ldy	#(marioNum_row_96*gamechar_size)
	lda	#$01
	xba
	lda	showmap+1
	clc
	adc	#28			; 14 * 512 = $1C00
	ldx	#(hrNum_col_96-14)
	bra	.p2_dbloop
.p2_u_wide
	a16
	txa
	clc
	adc	#(15*marioNum_row_100*16)	; 15 cols * 13 tiles * 16 words = $0C30 words
	sta	vmaddl
	a8
	lda	#$80
	sta	vmainc
	lda	#$01
	sta	ch0params
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	lda	#(bitmapbase>>16)
	sta	ch0atbank
	ldy	#(marioNum_row_100*gamechar_size)
	lda	#$01
	xba
	lda	showmap+1
	clc
	adc	#30			; 15 * 512 = $1E00
	ldx	#(hrNum_col_100-15)	; 17 cols (7,072 B, dmabg2 @ V~259 < V=0, Face/Text/OAM/CGRAM <= V=10 < V=12!)
.p2_dbloop
	stz	ch0addra1tl
	sta	ch0addra1th
	sty	ch0dataddrl
	xba
	sta	mdmaen		; 8-bit $420B ONLY — preserves $420C HDMAEN!
	xba
	inc	a
	inc	a
	dex
	bne	.p2_dbloop
	rtl
	ELSEIF
	public	hdma_bg1vofs_2x,dma_halfres_p1_l,dma_halfres_p2_l

; Ch6 BG1VOFS 2:1 vertical stretch HDMA table (ROM, Bank 32)
; Visible display begins at V = 16 (when xhdma_inidisp's 16-line blanking finishes):
;   V = 0..16  (17 lines): BG1VOFS = 0   -> V=16 reads Y_bg = 16 (bitmap row 0)
;   V = 17, 18 (2 lines):  BG1VOFS = -1  -> V=17 reads 16 (row 0), V=18 reads 17 (row 1)
;   ...
;   V = 205    (last vis): BG1VOFS = -95 -> V=205 reads 110 (row 94); V=206 is blanked ($80)
hdma_bg1vofs_2x
	IFNE	HALF_RES_WIDE
	db	13
	dw	(-12)&WM
_hr_vofs	=	13
	REPT	marioVis_rows-1
	db	2
	dw	(-_hr_vofs)&WM
_hr_vofs	=	_hr_vofs+1
	ENDR
	db	1
	dw	(-_hr_vofs)&WM
	db	0
	ELSEIF
	IFNE	EXTENDED_BLANK_188
	db	19
	dw	0
	ELSEIF
	db	17
	dw	0
	ENDC
_hr_vofs	=	1
	REPT	marioNum_row*8-2
	db	2
	dw	(-_hr_vofs)&WM
_hr_vofs	=	_hr_vofs+1
	ENDR
	db	1
	dw	(-_hr_vofs)&WM
	db	0
	ENDC
hdma_bg1vofs_2x_end

; Unrolled column VRAM DMA Pass 1 (cols 0..13 = 5,376 B; or cols 0..17 = 7,488 B in HALF_RES_WIDE)
; Entry: a8i16, X = vmap1, ramnastyoff active, DB = $00/$80
dma_halfres_p1_l
	a8i16
	stx	vmaddl
	lda	#$80
	sta	vmainc
	lda	#$01
	sta	ch0params
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	lda	#(bitmapbase>>16)
	sta	ch0atbank
	IFNE	SRAM_DB
	ldy	#(marioNum_row*gamechar_size)
	lda	#$01
	xba
	lda	showmap+1
	IFNE	HALF_RES_WIDE
	ldx	#18
	ELSEIF
	ldx	#14
	ENDC
.p1_dbloop
	stz	ch0addra1tl
	sta	ch0addra1th
	sty	ch0dataddrl
	xba
	sta	mdmaen		; 8-bit $420B ONLY — preserves $420C HDMAEN!
	xba
	inc	a
	inc	a
	dex
	bne	.p1_dbloop
	rtl
	ELSEIF
	a16i8
	ldy	#$01
_col	=	0
	IFNE	HALF_RES_WIDE
	REPT	18
	lda	#(bitmap1+(_col*mario_col_stride))&WM
	sta	ch0addra1tl
	lda	#(marioNum_row*gamechar_size)
	sta	ch0dataddrl
	sty	mdmaen		; 8-bit $420B ONLY — preserves $420C HDMAEN!
_col	=	_col+1
	ENDR
	ELSEIF
	REPT	14
	lda	#(bitmap1+(_col*mario_col_stride))&WM
	sta	ch0addra1tl
	lda	#(marioNum_row*gamechar_size)
	sta	ch0dataddrl
	sty	mdmaen		; 8-bit $420B ONLY — preserves $420C HDMAEN!
_col	=	_col+1
	ENDR
	ENDC
	a8i16
	rtl
	ENDC

; Unrolled column VRAM DMA Pass 2 (cols 14..27 = 5,376 B; or cols 18..31 = 5,824 B in HALF_RES_WIDE)
; Entry: a8i16, X = vmap1, ramnastyoff active, DB = $00/$80
dma_halfres_p2_l
	a8i16
	a16
	txa
	clc
	IFNE	HALF_RES_WIDE
	adc	#(18*marioNum_row*16)	; 18 cols * 13 tiles * 16 words = $0EA0 words
	ELSEIF
	adc	#(14*marioNum_row*16)	; 14 cols * 12 tiles * 16 words = $0A80 words
	ENDC
	sta	vmaddl
	a8
	lda	#$80
	sta	vmainc
	lda	#$01
	sta	ch0params
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	lda	#(bitmapbase>>16)
	sta	ch0atbank
	IFNE	SRAM_DB
	ldy	#(marioNum_row*gamechar_size)
	lda	#$01
	xba
	lda	showmap+1
	clc
	IFNE	HALF_RES_WIDE
	adc	#36			; 18 * 512 = $2400
	ldx	#(hrNum_col-18)
	ELSEIF
	adc	#28			; 14 * 512 = $1C00
	ldx	#(gameNum_col-14)
	ENDC
.p2_dbloop
	stz	ch0addra1tl
	sta	ch0addra1th
	sty	ch0dataddrl
	xba
	sta	mdmaen		; 8-bit $420B ONLY — preserves $420C HDMAEN!
	xba
	inc	a
	inc	a
	dex
	bne	.p2_dbloop
	rtl
	ELSEIF
	a16i8
	ldy	#$01
	IFNE	HALF_RES_WIDE
_col	=	18
	REPT	hrNum_col-18
	lda	#(bitmap1+(_col*mario_col_stride))&WM
	sta	ch0addra1tl
	lda	#(marioNum_row*gamechar_size)
	sta	ch0dataddrl
	sty	mdmaen		; 8-bit $420B ONLY — preserves $420C HDMAEN!
_col	=	_col+1
	ENDR
	ELSEIF
_col	=	14
	REPT	gameNum_col-14
	lda	#(bitmap1+(_col*mario_col_stride))&WM
	sta	ch0addra1tl
	lda	#(marioNum_row*gamechar_size)
	sta	ch0dataddrl
	sty	mdmaen		; 8-bit $420B ONLY — preserves $420C HDMAEN!
_col	=	_col+1
	ENDR
	ENDC
	a8i16
	rtl
	ENDC
	ENDC
	ENDC

	IFNE	INTERP_60FPS
	public	interp_snapshot_cur_l
	public	interp_check_eligible_l
	public	interp_build_midpoint_l
	public	interp_restore_cur_l
	public	interp_finish_tick_l
	public	swap_hdma_ptrs_interp_l

ic_viewposx	equ	0
ic_viewposy	equ	2
ic_viewposz	equ	4
ic_viewrotxw	equ	6
ic_viewrotyw	equ	8
ic_viewrotzw	equ	10
ic_plrotz	equ	12
ic_bg2scroll	equ	14
ic_mscrollxoff	equ	16
ic_viewtype	equ	18
ic_bgsscrollZ	equ	20
ic_plworldx	equ	22

; Pure 16-bit offsets into a drawlist entry (NO parens so SASM emits abs,y not (dp),y!)
dlo_rotx	equ	dl_rotx-$700000
dlo_roty	equ	dl_roty-$700000
dlo_rotz	equ	dl_rotz-$700000
dlo_shape	equ	dl_shape-$700000
dlo_y		equ	dl_y-$700000
dlo_x		equ	dl_x-$700000
dlo_z		equ	dl_z-$700000

; Set up $7F pointers for current & previous slots (sets DB = $7F)
interp_setup_ptrs
	a8i16
	lda	#$7f
	pha
	plb
	lda.w	interp_cur_idx
	and	#1
	a16
	bne	.isp_s1
	lda	#interp_cam0&WM
	sta.w	interp_c_cam
	lda	#interp_cam1&WM
	sta.w	interp_p_cam
	lda	#interp_dl0&WM
	sta.w	interp_c_dl
	lda	#interp_dl1&WM
	sta.w	interp_p_dl
	lda	#interp_tag0&WM
	sta.w	interp_c_tag
	lda	#interp_tag1&WM
	sta.w	interp_p_tag
	lda.w	interp_num0
	sta.w	interp_c_num
	lda.w	interp_num1
	sta.w	interp_p_num
	rts
.isp_s1
	lda	#interp_cam1&WM
	sta.w	interp_c_cam
	lda	#interp_cam0&WM
	sta.w	interp_p_cam
	lda	#interp_dl1&WM
	sta.w	interp_c_dl
	lda	#interp_dl0&WM
	sta.w	interp_p_dl
	lda	#interp_tag1&WM
	sta.w	interp_c_tag
	lda	#interp_tag0&WM
	sta.w	interp_p_tag
	lda.w	interp_num1
	sta.w	interp_c_num
	lda.w	interp_num0
	sta.w	interp_p_num
	rts

; Helper: A = clamped_num * 30 - 1 (valid for A >= 1)
interp_calc_dllen_m1
	sta.w	interp_dl_len
	asl	a		; 2n
	asl	a		; 4n
	asl	a		; 8n
	asl	a		; 16n
	sec
	sbc.w	interp_dl_len	; 15n
	asl	a		; 30n
	dec	a		; 30n - 1
	rts

; Snapshot unrotated m_drawlist + camera + BG2 + wmat into current slot
interp_snapshot_cur_l
	php
	phb
	ai16
	lda.l	numshapes
	cmp	#number_al
	bcc	.n_ok
	lda	#number_al
.n_ok
	pha			; save clamped count
	jsr	interp_setup_ptrs
	pla
	sta.w	interp_c_num
	pha
	lda.w	interp_cur_idx
	and	#1
	bne	.sn_s1
	pla
	sta.w	interp_num0
	bra	.sn_cam
.sn_s1
	pla
	sta.w	interp_num1
.sn_cam
	ldx.w	interp_c_cam
	lda.l	viewposx
	sta.w	ic_viewposx,x
	lda.l	viewposy
	sta.w	ic_viewposy,x
	lda.l	viewposz
	sta.w	ic_viewposz,x
	lda.l	viewrotxw
	sta.w	ic_viewrotxw,x
	lda.l	viewrotyw
	sta.w	ic_viewrotyw,x
	lda.l	viewrotzw
	sta.w	ic_viewrotzw,x
	lda.l	plrotz
	sta.w	ic_plrotz,x
	lda.l	bg2scroll
	sta.w	ic_bg2scroll,x
	lda.l	m_scrollxoff
	sta.w	ic_mscrollxoff,x
	lda.l	viewtype
	and	#$00ff
	sta.w	ic_viewtype,x
	lda.l	bgsscrollZ
	sta.w	ic_bgsscrollZ,x
	phx
	lda.l	playpt
	beq	.sn_nopl
	tax
	lda.l	$7e0000+al_worldx,x
	plx
	sta.w	ic_plworldx,x
	bra	.sn_plok
.sn_nopl
	plx
	stz.w	ic_plworldx,x
.sn_plok
	lda.l	m_bossHP
	sta.w	interp_cur_bosshp

	; Copy m_wmat11..33 (18 B) -> interp_cur_wmat
	ldx	#m_wmat11&WM
	ldy	#interp_cur_wmat&WM
	lda	#18-1
	_mvn	$70,$7f

	; Copy m_drawlist -> cur slot (interp_setup_ptrs not needed, DB=$7F)
	lda.w	interp_c_num
	beq	.sn_done
	jsr	interp_calc_dllen_m1
	ldx	#m_drawlist&WM
	ldy.w	interp_c_dl
	_mvn	$70,$7f
.sn_done
	plb
	plp
	rtl

; Check midpoint eligibility -> interp_can_mid = 1 or 0
interp_check_eligible_l
	php
	phb
	a8i16
	lda.l	interp_valid
	lbeq	.no_mid
	lda.l	interp_last_fc
	cmp	#2
	lbcs	.no_mid
	lda.l	framec
	bne	.no_mid
	lda.l	bgflags
	bne	.no_mid
	lda.l	freezestrats
	bit	#1
	bne	.no_mid
	IFEQ	HALF_RES_30FPS!HIRES_512X384!FULL_RES_256X224
	lda.l	msg_count1
	ora.l	msg_count2
	ora.l	doingend
	ELSEIF
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	bne	.ice_chk_end
	lda.l	msg_count1
	ora.l	msg_count2
	ora.l	doingend
	bra	.ice_end_res
.ice_chk_end
	lda.l	doingend
.ice_end_res
	ELSEIF
	lda.l	doingend
	ENDC
	ENDC
	bne	.no_mid
	a16
	lda.l	levelfinished
	bne	.no_mid
	jsr	interp_setup_ptrs
	ldx.w	interp_c_cam
	ldy.w	interp_p_cam
	lda.w	ic_viewtype,x
	cmp.w	ic_viewtype,y
	bne	.no_mid16
	; |cur_viewpos - prev_viewpos| < 512 on X, Y, Z
	lda.w	ic_viewposx,x
	sec
	sbc.w	ic_viewposx,y
	clc
	adc	#511
	cmp	#1023
	bcs	.no_mid16
	lda.w	ic_viewposy,x
	sec
	sbc.w	ic_viewposy,y
	clc
	adc	#511
	cmp	#1023
	bcs	.no_mid16
	lda.w	ic_viewposz,x
	sec
	sbc.w	ic_viewposz,y
	clc
	adc	#511
	cmp	#1023
	bcs	.no_mid16
	a8
	lda	#1
	sta.w	interp_can_mid
	plb
	plp
	rtl
.no_mid
	a8
.no_mid16
	a8
	lda	#0
	sta.l	interp_can_mid
	plb
	plp
	rtl

; Helper macro: signed 16-bit midpoint (prev + ((cur - prev) >> 1)), DB = $7F
lerp16_cam	macro	[off,dst]
	lda.w	{off},x
	sec
	sbc.w	{off},y
	cmp	#$8000
	ror	a
	clc
	adc.w	{off},y
	sta.l	{dst}
	endm

; Build Frame A (midpoint) camera, wmat, BG2 scroll, and m_drawlist
interp_build_midpoint_l
	php
	phb
	jsr	interp_setup_ptrs
	ai16
	ldx.w	interp_c_cam
	ldy.w	interp_p_cam

	lerp16_cam	ic_viewposx,viewposx
	lerp16_cam	ic_viewposy,viewposy
	sta.l	m_viewposy
	lerp16_cam	ic_viewposz,viewposz
	lerp16_cam	ic_plrotz,plrotz
	; Modulo-512 shortest-arc midpoint for m_scrollxoff (prevents outvy $8000<->$7FFF wrap jump)
	lda.w	ic_mscrollxoff,x
	sec
	sbc.w	ic_mscrollxoff,y
	and	#511
	bit	#256
	beq	.msx_pos
	ora	#$fe00
.msx_pos
	cmp	#$8000
	ror	a
	clc
	adc.w	ic_mscrollxoff,y
	and	#511
	sta.l	m_scrollxoff
	lerp16_cam	ic_bgsscrollZ,oldviewposz

	; Modular shortest-arc 16-bit midpoint angles -> WRAM & GSU
	lerp16_cam	ic_viewrotxw,viewrotxw
	sta.l	m_viewrotx
	lerp16_cam	ic_viewrotyw,viewrotyw
	sta.l	m_viewroty
	lerp16_cam	ic_viewrotzw,viewrotzw
	sta.l	m_viewrotz

	; Modulo-512 shortest-arc midpoint for bg2scroll
	lda.w	ic_bg2scroll,x
	sec
	sbc.w	ic_bg2scroll,y
	and	#511
	bit	#256
	beq	.bg2_pos
	ora	#$fe00
.bg2_pos
	cmp	#$8000
	ror	a
	clc
	adc.w	ic_bg2scroll,y
	and	#511
	sta.l	bg2scroll

	; Midpoint al_worldx[playpt] so mrotplanet stays monotonic with midpoint plrotz & m_scrollxoff
	lda.w	ic_plworldx,x
	sec
	sbc.w	ic_plworldx,y
	bvs	.mid_plok
	cmp	#$8000
	ror	a
	clc
	adc.w	ic_plworldx,y
	pha
	lda.l	playpt
	beq	.mid_nopl
	tax
	pla
	sta.l	$7e0000+al_worldx,x
	bra	.mid_plok
.mid_nopl
	pla
.mid_plok

	; Compute midpoint m_wmat11..33 without altering crosshair or chase
	a8i16
	lda	#mcalc_wmat>>16
	ldx	#mcalc_wmat&WM
	jsl	runmario_l
	lda	#$7f
	pha
	plb
	a16

	; Copy cur_dl -> m_drawlist, then interpolate matched objects in-place
	lda.w	interp_c_num
	lbeq	.mid_done
	jsr	interp_calc_dllen_m1
	clc
	adc	#(m_drawlist&WM)+1
	sta.w	interp_cur_dlend	; m_drawlist + cur_num*30
	lda.w	interp_c_num
	jsr	interp_calc_dllen_m1
	ldx.w	interp_c_dl
	ldy	#m_drawlist&WM
	_mvn	$7f,$70			; leaves DB = $70!
	a8
	lda	#$7f
	pha
	plb
	a16

	lda.w	interp_p_num
	lbeq	.mid_done
	stz.w	interp_i
	ldx	#m_drawlist&WM
	; Hoist interp_cur_idx & 1 outside per-object loop (no a8/a16 mode switch per object!)
	lda.w	interp_cur_idx
	and	#1
	lbne	.obj_lp1

; ---- Slot 0 current (tag0), Slot 1 previous (tag1) ----
.obj_lp0
	cpx.w	interp_cur_dlend
	lbcs	.mid_done
	; Hide birth-tick credit text trails on Frame A so trail never appears ahead of main text.
	; Matches 16-bit (dl_colframe=$7F, dl_animframe=$7D) which normal gameframe text can NEVER hit!
	lda.l	dl_sflags,x
	bit	#asf_textobj
	beq	.ntt0
	lda.l	dl_animframe,x
	cmp	#$7f7d
	bne	.ntt0
	lda.l	dl_sflags,x
	and	#$ffff-asf_textobj
	sta.l	dl_sflags,x
	bra	.next_obj0
.ntt0
	lda.w	interp_i
	asl	a
	tay
	lda.w	interp_tag0,y
	sta.w	interp_dl_len		; target_tag
	lda.w	interp_i
	cmp.w	interp_p_num
	bcs	.scan_t1
	lda.w	interp_dl_len
	cmp.w	interp_tag1,y
	bne	.scan_t1
	; Fast j == i hit: Y = prev_dl + (X - m_drawlist)!
	txa
	sec
	sbc	#m_drawlist&WM
	clc
	adc.w	interp_p_dl
	tay
	bra	.got_prev_y
.scan_t1
	lda.w	interp_p_num
	asl	a
	tay
.st1_lp
	dey
	dey
	bmi	.next_obj0
	lda.w	interp_tag1,y
	cmp.w	interp_dl_len
	bne	.st1_lp
	tya
	lsr	a
	sta.w	interp_dl_len
	asl	a
	asl	a
	asl	a
	asl	a
	sec
	sbc.w	interp_dl_len
	asl	a
	clc
	adc.w	interp_p_dl
	tay
.got_prev_y
	jsr	interp_lerp_one
.next_obj0
	txa
	clc
	adc	#dl_sizeof
	tax
	inc.w	interp_i
	brl	.obj_lp0

; ---- Slot 1 current (tag1), Slot 0 previous (tag0) ----
.obj_lp1
	cpx.w	interp_cur_dlend
	lbcs	.mid_done
	; Hide birth-tick credit text trails on Frame A so trail never appears ahead of main text.
	; Matches 16-bit (dl_colframe=$7F, dl_animframe=$7D) which normal gameframe text can NEVER hit!
	lda.l	dl_sflags,x
	bit	#asf_textobj
	beq	.ntt1
	lda.l	dl_animframe,x
	cmp	#$7f7d
	bne	.ntt1
	lda.l	dl_sflags,x
	and	#$ffff-asf_textobj
	sta.l	dl_sflags,x
	bra	.next_obj1
.ntt1
	lda.w	interp_i
	asl	a
	tay
	lda.w	interp_tag1,y
	sta.w	interp_dl_len		; target_tag
	lda.w	interp_i
	cmp.w	interp_p_num
	bcs	.scan_t0
	lda.w	interp_dl_len
	cmp.w	interp_tag0,y
	bne	.scan_t0
	; Fast j == i hit: Y = prev_dl + (X - m_drawlist)!
	txa
	sec
	sbc	#m_drawlist&WM
	clc
	adc.w	interp_p_dl
	tay
	bra	.got_prev_y1
.scan_t0
	lda.w	interp_p_num
	asl	a
	tay
.st0_lp
	dey
	dey
	bmi	.next_obj1
	lda.w	interp_tag0,y
	cmp.w	interp_dl_len
	bne	.st0_lp
	tya
	lsr	a
	sta.w	interp_dl_len
	asl	a
	asl	a
	asl	a
	asl	a
	sec
	sbc.w	interp_dl_len
	asl	a
	clc
	adc.w	interp_p_dl
	tay
.got_prev_y1
	jsr	interp_lerp_one
.next_obj1
	txa
	clc
	adc	#dl_sizeof
	tax
	inc.w	interp_i
	brl	.obj_lp1

.mid_done
	plb
	plp
	rtl

; Helper: verify shape + atomic teleport check + lerp X,Y,Z & rots using saved deltas (a16i16, DB=$7F)
interp_lerp_one
	lda.l	dl_shape,x
	cmp.w	dlo_shape,y
	lbne	.il_ret

	; Compute dx, dy, dz ONCE: save on stack if in (-511..+511) without overflow!
	lda.l	dl_x,x
	sec
	sbc.w	dlo_x,y
	lbvs	.il_ret
	pha				; stack: dx
	clc
	adc	#511
	cmp	#1023
	lbcs	.il_pop1

	lda.l	dl_y,x
	sec
	sbc.w	dlo_y,y
	lbvs	.il_pop1
	pha				; stack: dy, dx
	clc
	adc	#511
	cmp	#1023
	lbcs	.il_pop2

	lda.l	dl_z,x
	sec
	sbc.w	dlo_z,y
	lbvs	.il_pop2
	pha				; stack: dz, dy, dx
	clc
	adc	#511
	cmp	#1023
	lbcs	.il_pop3

	; All 3 axes valid -> apply saved dz, dy, dx directly (saves 3x $70 long reads + 3x $7F reads!)
	pla				; dz
	cmp	#$8000
	ror	a
	clc
	adc.w	dlo_z,y
	sta.l	dl_z,x

	pla				; dy
	cmp	#$8000
	ror	a
	clc
	adc.w	dlo_y,y
	sta.l	dl_y,x

	pla				; dx
	cmp	#$8000
	ror	a
	clc
	adc.w	dlo_x,y
	sta.l	dl_x,x

	; Interpolate 8-bit modular shortest-arc angles dl_rotx, dl_roty, dl_rotz
	a8
	lda.l	dl_rotx,x
	sec
	sbc.w	dlo_rotx,y
	cmp	#$80
	ror	a
	clc
	adc.w	dlo_rotx,y
	sta.l	dl_rotx,x

	lda.l	dl_roty,x
	sec
	sbc.w	dlo_roty,y
	cmp	#$80
	ror	a
	clc
	adc.w	dlo_roty,y
	sta.l	dl_roty,x

	lda.l	dl_rotz,x
	sec
	sbc.w	dlo_rotz,y
	cmp	#$80
	ror	a
	clc
	adc.w	dlo_rotz,y
	sta.l	dl_rotz,x
	a16
.il_ret
	rts
.il_pop3
	pla
.il_pop2
	pla
.il_pop1
	pla
	rts

; Restore exact Frame B m_drawlist, camera, BG2 scroll, and wmat
interp_restore_cur_l
	php
	phb
	jsr	interp_setup_ptrs
	ai16
	ldx.w	interp_c_cam
	lda.w	ic_viewposx,x
	sta.l	viewposx
	lda.w	ic_viewposy,x
	sta.l	viewposy
	sta.l	m_viewposy
	lda.w	ic_viewposz,x
	sta.l	viewposz
	lda.w	ic_viewrotxw,x
	sta.l	viewrotxw
	sta.l	m_viewrotx
	lda.w	ic_viewrotyw,x
	sta.l	viewrotyw
	sta.l	m_viewroty
	lda.w	ic_viewrotzw,x
	sta.l	viewrotzw
	sta.l	m_viewrotz
	lda.w	ic_plrotz,x
	sta.l	plrotz
	lda.w	ic_bg2scroll,x
	sta.l	bg2scroll
	lda.w	ic_mscrollxoff,x
	sta.l	m_scrollxoff
	lda.w	ic_plworldx,x
	pha
	lda.l	playpt
	beq	.rc_nopl
	tax
	pla
	sta.l	$7e0000+al_worldx,x
	bra	.rc_plok
.rc_nopl
	pla
.rc_plok
	lda.w	interp_cur_bosshp
	sta.l	m_bossHP

	; Restore exact wmat (18 B)
	ldx	#interp_cur_wmat&WM
	ldy	#m_wmat11&WM
	lda	#18-1
	_mvn	$7f,$70			; DB becomes $70

	a8
	lda	#$7f
	pha
	plb
	a16
	lda.w	interp_c_num
	beq	.rc_done
	jsr	interp_calc_dllen_m1
	ldx.w	interp_c_dl
	ldy	#m_drawlist&WM
	_mvn	$7f,$70
.rc_done
	plb
	plp
	rtl

; Flip slot index 0<->1 and mark prev snapshot valid
interp_finish_tick_l
	php
	a8
	lda.l	interp_cur_idx
	eor	#1
	sta.l	interp_cur_idx
	lda	#1
	sta.l	interp_valid
	plp
	rtl

; Entry: a8i16, DB = $00/$80 Mirror (from irqbit1/2/3). Exit: a8i16, DB preserved.
; Swaps Ch 2 (BG2HOFS) and Ch 4 (BG2VOFS) every frame (both updated on Frame A & B).
; Skips Ch 3 (WH0/WH1) swap and whichcircle flip on Frame A (interp_midframe != 0)
; so Frame A holds Frame B's active wipe/circle buffer with no stale-buffer flash.
	shorta
	longi
swap_hdma_ptrs_interp_l
	ldx	hdmabg2hofs1
	ldy	hdmabg2hofs2
	stx	hdmabg2hofs2
	sty	hdmabg2hofs1
	sty	ch2addra1tl

	lda	bg2vofsoverride
	bne	.sh_novofs
	IFNE	HIRES_512X384
	lda.l	w_hires
	bne	.sh_novofs		; Mode 5 owns Ch 4 BG2VOFS interlace HDMA!
	ENDC
	ldx	hdmabg2vofs1
	ldy	hdmabg2vofs2
	stx	hdmabg2vofs2
	sty	hdmabg2vofs1
	sty	ch4addra1tl
.sh_novofs
	lda.l	interp_midframe
	bne	.sh_keep_win
	a16
	ldx	hdmacirclebuf1
	lda	hdmacirclebuf2
	stx	hdmacirclebuf2
	sta	hdmacirclebuf1
	sta	ch3addra1tl
	a8
	lda	whichcircle
	eor	#1
	sta	whichcircle
	rtl
.sh_keep_win
	ldx	hdmacirclebuf1
	stx	ch3addra1tl
	rtl
	ENDC

	IFNE	SINGLE_VBLANK_DMA
; Shared Bank 32 helpers for single-VBlank gameplay loops (DB = Bank 0 mirror of $0000-$1FFF & Bank 0 ROM tables)
hr_update_bg_tick
	jsl	do_circle_explosion_l
	jsl	do_window_wipe_l
	jsl	calcbgscroll_l
	jsl	calcbg2voffsets_l
	ai16
	lda	bgsscrollZ
	sta	oldviewposz
	jsl	calctunnelvofs_fast_l

	lda	bg3scrollflag
	beq	.hr_nobg3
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
.hr_nobg3
	lda	dospacesc
	and	#$ff
	beq	.hr_nosp
	cmp	#1
	beq	.hr_sp1
	lda	spacescz
	clc
	adc	lastzchange
	cmp	#500
	bcc	.hr_stsp
	lda	bg2yscroll
	cmp	#-294
	beq	.hr_nosp
	dec	a
	sta	bg2yscroll
	lda	#0
	bra	.hr_stsp
.hr_sp1
	lda	spacescz
	clc
	adc	lastzchange
	cmp	#2000
	bcc	.hr_stsp
	lda	bg2yscroll
	cmp	#212
	beq	.hr_nosp
	inc	a
	sta	bg2yscroll
	lda	#0
.hr_stsp
	sta	spacescz
.hr_nosp
	jsl	do_hpositions_l
	jsl	dmahpos_l
	jsl	find_window_pri_l
	a8i16
	rts

hr_run_dostrats
	a8i16
	lda	freezestrats
	bit	#1
	lbne	.hr_ds_done
	IFNE	SPEED_MODE
	IFNE	SLOWDOWN_COMP
	IFNE	UNIFIED_BUILD
	lda.l	opt_scomp
	beq	.hr_s1
	ENDC
	lda	framer
	cmp	#2
	beq	.hr_s1
	bcc	.hr_s1
	cmp	#4
	bcs	.hr_s2c
	lda	dp_stepacc
	clc
	adc	#128
	sta	dp_stepacc
	bcc	.hr_s1
	lda	#2
	bra	.hr_srun
.hr_s2c
	stz	dp_stepacc
	lda	#2
	bra	.hr_srun
.hr_s1
	lda	#1
.hr_srun
	sta	dp_tickcount
	stz	dp_substep_idx
.hr_slp
	a16
	lda	#0
	sta.l	m_bossHP
	a8
	incw	gameframe
	jsl	dostrats_ram_l
	a8i16
	dec	dp_tickcount
	beq	.hr_ds_done
	lda	freezestrats
	bit	#1
	bne	.hr_ds_done
	a16
	lda	levelfinished
	a8
	bne	.hr_ds_done
	jsl	calcmeters_l
	; Rebuild collist before sub-step 2 so objects killed/removed in sub-step 1 (e.g. plasma balls)
	; cannot collide a second time on sub-step 2!
	jsl	generate_collist_scan_l
	jsl	generate_collist_fin_l
	a8i16
	inc	dp_substep_idx
	lda	cont0
	sta	lastcont0
	lda	contl0
	sta	lastcontl0
	a16
	stz	trig0
	stz	trig1
	a8
	bra	.hr_slp
	ELSEIF
	incw	gameframe
	jsl	dostrats_ram_l
	ENDC
	ELSEIF
	incw	gameframe
	jsl	dostrats_ram_l
	ENDC
.hr_ds_done
	a8
	lda	cont0
	sta	lastcont0
	lda	contl0
	sta	lastcontl0
	rts

; Record rendered FPS & VBlank counts: Y = frames rendered this tick, A = VBlanks elapsed
hr_update_fps
	a8
	pha
	lda	framec
	sta	framerate
	pla
	clc
	adc	framecount
	sta	framecount
	tya
	clc
	adc	frames
	sta	frames
	lda	framecount
	cmp	#consoleframerate
	bcc	.hr_fps_ok
	lda	frames
	sta	framesb
	stz	frames
	lda	framecount
	sec
	sbc	#consoleframerate
	sta	framecount
.hr_fps_ok
	rts

	IFNE	FULL_RES_256X224!MODE3_256X224_8BPP
	IFEQ	INTERP_60FPS
	public	transfer_halfres_l
transfer_halfres_l
	phb
	a8i16
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
.wait_entry
	lda	trans_flag
	bne	.wait_entry
	jsl	mclrfull_wait_l

	; Arm single-VBlank 10,752 B DMA at TOP so caller overlays (comms/pause/stage-clear) go to VRAM
	stz	transbmp1
	stz	allow_async_h2
	lda	#1
	sta	noirqbit3
	lda	#2
	sta	trans_flag
.wait_dma
	lda	trans_flag
	bne	.wait_dma
.wait_30hz
	lda	framec
	cmp	#2
	bcc	.wait_30hz
	sta	framer
	stz	framec
	stz	noirqbit3
	stz	transbmp1
	jsr	hr_update_bg_tick
	jsr	hr_run_dostrats
	lda	bgflags
	beq	.hr_nobgf
	jsl	transswap_l
	IFNE	FULL_RES_256X224!MODE3_256X224_8BPP
	a8
	lda	#0
	sta.l	m_clrhalf2_done
	ENDC
.hr_nobgf
	jsl	getview_l
	jsl	dosounds_l
	ai16
	jsl	showview_prep_l
	a8i16
	jsl	calcmeters_l

	jsl	mallrotzsort_start_l
	jsl	generate_collist_scan_l
	jsl	mallrotzsort_wait_l

	; Snapshot HUD vars while RAN=0; overlap async clear if not already cleared
	lda.l	m_meters
	sta	spr_meters
	lda.l	m_bossmaxhp
	sta	spr_bossmaxhp
	lda.l	m_clrhalf2_done
	bne	.hr_already_clr
	jsl	mclrfull_start_l
.hr_already_clr
	a8
	jsl	palgoto_l
	jsl	fadepalto_l
	jsl	do_sprites_l
	jsl	generate_collist_fin_l
	jsl	mclrfull_wait_l
	a8i16
	stz	allow_async_h2

	ai16
	lda	dotsflag
	sta.l	m_dotsorstars
	beq	.hr_skipg
	jsl	mshowgrid_l
.hr_skipg
	jsl	do_3d_display_l

	ldy	#1
	lda	framer
	jsr	hr_update_fps
	a8i16
	plb
	rtl
	ENDC
	ENDC

	IFNE	INTERP_60FPS
	public	transfer_interp_l
transfer_interp_l
	phb
	a8i16
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
.i_wait_entry
	lda	trans_flag
	bne	.i_wait_entry
	jsl	mclrfull_wait_l

	lda.l	interp_prev_frames
	beq	.i_first_tick

	; Arm single-VBlank DMA for previous completed Frame B (plus any caller overlays)
	stz	transbmp1
	stz	allow_async_h2
	lda	#1
	sta	noirqbit3
	lda	#2
	sta	trans_flag
.i_wait_prev
	lda	trans_flag
	bne	.i_wait_prev

	a16
	lda.l	interp_prev_frames
	and	#$00ff
	tay
	a8
	cpy	#2
	bne	.i_chk_1
	lda	framec
	cmp	#3
	bcs	.i_over2
	lda	#1
	bra	.i_set_lfc
.i_over2
	lda	#2
.i_set_lfc
	sta.l	interp_last_fc
	bra	.i_do_fps
.i_chk_1
	lda	framec
	sta.l	interp_last_fc
.i_cap30
	lda	framec
	cmp	#2
	bcc	.i_cap30
.i_do_fps
	lda	framec
	sta	framer
	jsr	hr_update_fps
	jsl	interp_finish_tick_l
	stz	framec
	bra	.i_tick_go

.i_first_tick
	lda	#2
	sta	framer
	stz	framec
.i_tick_go
	stz	noirqbit3
	stz	transbmp1
	jsr	hr_run_dostrats
	lda	bgflags
	beq	.i_nobgf
	jsl	transswap_l
	a8
	lda	#0
	sta.l	interp_valid
	IFNE	FULL_RES_256X224!MODE3_256X224_8BPP
	sta.l	m_clrhalf2_done
	ENDC
	IFNE	FULL_RES_256X224
	sta.l	fr_comm_flags
	sta.l	fr_comm_flags+1
	ENDC
.i_nobgf
	jsl	getview_l
	ai16
	jsl	showview_prep_l
	a8i16
	jsl	calcmeters_l
	lda.l	m_meters
	sta	spr_meters
	lda.l	m_bossmaxhp
	sta	spr_bossmaxhp
	jsl	calcbgscroll_l
	jsl	interp_snapshot_cur_l
	jsl	interp_check_eligible_l

	lda.l	interp_can_mid
	lbeq	.i_frameB_only

	; --- Frame A: Midpoint odd 60 Hz frame ---
	lda	#1
	sta.l	interp_midframe
	jsl	interp_build_midpoint_l
	a8i16
	jsl	do_hpositions_l
	jsl	dmahpos_l
	jsl	mallrotzsort_start_l
	; Overlap pure-65816 dosounds_l with Frame A mallrotzsort!
	a8
	jsl	dosounds_l
	jsl	mallrotzsort_wait_l

	; Overlap async clear with pure-WRAM/ROM calcbg2voffsets_l before 3D render
	lda.l	m_clrhalf2_done
	bne	.i_A_clrok
	jsl	mclrfull_start_l
.i_A_clrok
	a8i16
	stz	lastrot
	stz	lastrot+1
	jsl	calcbg2voffsets_l
	ai16
	jsl	calctunnelvofs_fast_l
	a8i16
	jsl	mclrfull_wait_l
	a8i16

	ai16
	lda	dotsflag
	sta.l	m_dotsorstars
	beq	.i_A_skipg
	jsl	mshowgrid_l
.i_A_skipg
	jsl	do_3d_display_l		; skips alienflags_l when interp_midframe != 0
	IFNE	FULL_RES_256X224
	jsl	fr_redraw_comm_frameA_l
	ENDC

	; Arm Frame A single-VBlank DMA + wait for VBlank completion
	a8i16
	stz	transbmp1
	lda	#1
	sta	allow_async_h2
	sta	noirqbit3
	lda	#2
	sta	trans_flag
.i_A_wdma
	lda	trans_flag
	bne	.i_A_wdma

	; Record VBlanks at start of Frame B (kept for diagnostics)
	lda	framec
	sta.l	interp_tick_fc

	; Overlap Frame B async clear with pure WRAM/ROM sprite/collist prep
	jsl	palgoto_l
	jsl	fadepalto_l
	jsl	do_sprites_l
	jsl	generate_collist_scan_l
	jsl	generate_collist_fin_l
	jsl	mclrfull_wait_l
	a8i16
	stz	allow_async_h2
	IFNE	FULL_RES_256X224!MODE3_256X224_8BPP
	lda.l	m_clrhalf2_done
	bne	.i_B_af_clrok
	jsl	mclrfull_start_l
	jsl	mclrfull_wait_l
.i_B_af_clrok
	ENDC

	; Restore exact Frame B camera, BG2 scroll, wmat, and unrotated m_drawlist
	; before circle projection so rotproj_l uses Frame B's camera & m_wmat
	jsl	interp_restore_cur_l
	a8i16
	lda	#0
	sta.l	interp_midframe

	; Window wipe / circle calls runmario_l -> run after mclrfull_wait_l (RAN=0)
	jsl	do_circle_explosion_l
	jsl	do_window_wipe_l
	jsl	find_window_pri_l

	a8i16
	stz	lastrot
	stz	lastrot+1
	jsl	calcbg2voffsets_l
	ai16
	lda	bgsscrollZ
	sta	oldviewposz
	jsl	calctunnelvofs_fast_l
	lda	bg3scrollflag
	beq	.i_A_nobg3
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
.i_A_nobg3
	lda	dospacesc
	and	#$ff
	beq	.i_A_nosp
	cmp	#1
	beq	.i_A_sp1
	lda	spacescz
	clc
	adc	lastzchange
	cmp	#500
	bcc	.i_A_stsp
	lda	bg2yscroll
	cmp	#-294
	beq	.i_A_nosp
	dec	a
	sta	bg2yscroll
	lda	#0
	bra	.i_A_stsp
.i_A_sp1
	lda	spacescz
	clc
	adc	lastzchange
	cmp	#2000
	bcc	.i_A_stsp
	lda	bg2yscroll
	cmp	#212
	beq	.i_A_nosp
	inc	a
	sta	bg2yscroll
	lda	#0
.i_A_stsp
	sta	spacescz
.i_A_nosp
	jsl	do_hpositions_l
	jsl	dmahpos_l
	jsl	mallrotzsort_start_l
	jsl	mallrotzsort_wait_l
	ldy	#2			; 2 frames rendered this tick (Frame A + Frame B)
	brl	.i_render_B

.i_frameB_only
	; --- 30 FPS fallback (or frame 0 / camera cut): render Frame B only ---
	a8i16
	lda	framec
	sta.l	interp_tick_fc
	lda	#0
	sta.l	interp_midframe
	jsl	do_circle_explosion_l
	jsl	do_window_wipe_l
	jsl	do_hpositions_l
	jsl	dmahpos_l
	jsl	mallrotzsort_start_l
	; Overlap pure-65816 dosounds_l (~10.3K mc) with mallrotzsort (~11K mc)!
	a8
	jsl	dosounds_l
	jsl	mallrotzsort_wait_l
	lda.l	m_clrhalf2_done
	bne	.i_B_clrok
	jsl	mclrfull_start_l
.i_B_clrok
	; Overlap pure-WRAM/ROM BG/sprite/both collist phases with mclrfull (RAN=1, RON=0)
	jsl	calcbg2voffsets_l
	ai16
	lda	bgsscrollZ
	sta	oldviewposz
	jsl	calctunnelvofs_fast_l
	lda	bg3scrollflag
	beq	.i_B_nobg3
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
.i_B_nobg3
	lda	dospacesc
	and	#$ff
	beq	.i_B_nosp
	cmp	#1
	beq	.i_B_sp1
	lda	spacescz
	clc
	adc	lastzchange
	cmp	#500
	bcc	.i_B_stsp
	lda	bg2yscroll
	cmp	#-294
	beq	.i_B_nosp
	dec	a
	sta	bg2yscroll
	lda	#0
	bra	.i_B_stsp
.i_B_sp1
	lda	spacescz
	clc
	adc	lastzchange
	cmp	#2000
	bcc	.i_B_stsp
	lda	bg2yscroll
	cmp	#212
	beq	.i_B_nosp
	inc	a
	sta	bg2yscroll
	lda	#0
.i_B_stsp
	sta	spacescz
.i_B_nosp
	jsl	find_window_pri_l
	a8i16
	jsl	palgoto_l
	jsl	fadepalto_l
	jsl	do_sprites_l
	jsl	generate_collist_scan_l
	jsl	generate_collist_fin_l
	jsl	mclrfull_wait_l
	a8i16
	stz	allow_async_h2
	ldy	#1			; 1 frame rendered this tick

.i_render_B
	tya
	sta.l	interp_prev_frames
	ai16
	lda	dotsflag
	sta.l	m_dotsorstars
	beq	.i_B_skipg
	jsl	mshowgrid_l
.i_B_skipg
	jsl	do_3d_display_l		; runs alienflags_l because interp_midframe == 0

	a8i16
	plb
	rtl
	ENDC
	ENDC

	IFNE	HALF_RES_30FPS
;---------------------------------------------------------------------------
; Full-resolution (1:1) hardware OAM overlays for HALF_RES_30FPS=1
; Uses OBJ Table 1 at $2000..$2BFF VRAM (OBJSEL=$1B) and OBJ palette 3 (CGRAM 176..191)
; OAM 82..87: Portrait 32x40 (double-buffered Slot A $2000 / Slot B $2600)
; OAM 88..108: Comms Text/HP 112x48 (left 96px $2040..$25FF, right 16px $2640..$2B5F)
; OAM 109..112: Pause "PAUSED" 64x16 ($2660..$27DF)
;---------------------------------------------------------------------------
	public	hr_comm_init_l,hr_comm_clear_oam_l,hr_switch_to_192_l
	IFNE	HALF_RES_WIDE
	public	dmabg2voffsets_hrwide_l
	IFEQ	UNIFIED_BUILD
	IFNE	ZOOM_FOCAL_SCALE
	public	projectlog_zoom_l
	ENDC
	ENDC
	ENDC
	public	hr_irq_p1_comm_l,hr_irq_oam_comm_dma_l,hr_irqblank_comm_l
	public	hr_friends_messages_l,hr_printpause_l,hr_clearpause_l
	public	hr_muls816log16_l

; Signed 16x8->16 fixed-point multiply via CPU WRMPY ($4202/$4203 -> $4216/$4217).
; Avoids PPU $211B/$210E m7_latch conflict with Ch6 BG1VOFS HDMA.
; m4:m5 = trunc((m1:m2 * m3) / 128), exact parity. Caller must be A8 with DB=0/$80.
	shorta
hr_muls816log16_l
	php
	lda	m2
	eor	m3
	pha
	lda	m3
	bpl	.bpos
	eor	#$ff
	inc	a
.bpos
	sta	wrmpya
	a16
	lda	m1
	bpl	.apos
	eor	#$ffff
	inc	a
.apos
	a8
	sta	wrmpyb
	xba
	pha
	nop
	nop
	lda	rdmpylr
	asl	a
	lda	rdmpyhr
	rol	a
	sta	m4
	pla
	sta	wrmpyb
	stz	m5
	nop
	nop
	nop
	a16
	lda	rdmpylr
	asl	a
	clc
	adc	m4
	sta	m4
	a8
	pla
	bpl	.done
	a16
	lda	#0
	sec
	sbc	m4
	sta	m4
.done
	plp
	shorta
	rtl

hr_zero_word
	dw	0
hr_pal3d	equ	pal0palette+7*32

hr_face_x_tab
	db	64,80,64,80,64,80
hr_face_y_tab
	db	159,159,175,175,191,191
hr_face_y_tab_100
	; Half-Res Fullscreen (256x100): shifted +6 px down so bottom (Y=205) aligns with Shield/Boost meters
	db	165,165,181,181,197,197
hr_face_t0_tab
	db	$00,$02,$20,$22,$40,$42
hr_face_t1_tab
	db	$60,$62,$80,$82,$a0,$a2

hr_text_x_tab
	db	98,114,130,146,162,178,194
	db	98,114,130,146,162,178,194
	db	98,114,130,146,162,178,194
hr_text_y_tab
	db	151,151,151,151,151,151,151
	db	167,167,167,167,167,167,167
	db	183,183,183,183,183,183,183
hr_text_y_tab_100
	db	157,157,157,157,157,157,157
	db	173,173,173,173,173,173,173
	db	189,189,189,189,189,189,189
hr_text_tile_tab
	db	$04,$06,$08,$0a,$0c,$0e,$64
	db	$24,$26,$28,$2a,$2c,$2e,$84
	db	$44,$46,$48,$4a,$4c,$4e,$a4

hr_pause_x_tab
	IFEQ	GERMAN
	db	106,122,138,154
	ELSEIF
	db	110,126,142,158
	ENDC
hr_pause_tile_tab
	db	$66,$68,$6a,$6c

hr_tmask_tab
	dw	$0001,$0002,$0004,$0008,$0010,$0020,$0040
	dw	$0080,$0100,$0200,$0400,$0800,$1000,$2000
hr_tvram_tab
	dw	$2040,$20a0,$2140,$21a0,$2240,$22a0
	dw	$2340,$23a0,$2440,$24a0,$2540,$25a0
hr_tsrc_tab
	dw	hr_text_buf&WM,(hr_text_buf+192)&WM
	dw	(hr_text_buf+384)&WM,(hr_text_buf+576)&WM
	dw	(hr_text_buf+768)&WM,(hr_text_buf+960)&WM
	dw	(hr_text_buf+1152)&WM,(hr_text_buf+1344)&WM
	dw	(hr_text_buf+1536)&WM,(hr_text_buf+1728)&WM
	dw	(hr_text_buf+1920)&WM,(hr_text_buf+2112)&WM

; Write OAM 82..87 (spriteblk+328..351); expects a8i16, DB=low WRAM/Bank32 mirror
; X and attr ($37) are pre-populated once in hr_comm_init_l; fast unrolled Y/tile update (~0.3 scanlines).
	shorta
	longi
hr_write_face_oam
	lda.l	hr_comm_face_active
	bne	.hwf_on
	lda	#$f0
	sta.w	spriteblk+329
	sta.w	spriteblk+333
	sta.w	spriteblk+337
	sta.w	spriteblk+341
	sta.w	spriteblk+345
	sta.w	spriteblk+349
	lda	#1
	sta.l	hr_comm_oam_dirty
	rts
.hwf_on
	IFNE	UNIFIED_BUILD
	lda.l	hr_wide_active
	bne	.hwf_y100
	ENDC
	lda	#159
	sta.w	spriteblk+329
	sta.w	spriteblk+333
	lda	#175
	sta.w	spriteblk+337
	sta.w	spriteblk+341
	lda	#191
	sta.w	spriteblk+345
	sta.w	spriteblk+349
	bra	.hwf_tiles
	IFNE	UNIFIED_BUILD
.hwf_y100
	lda	#165
	sta.w	spriteblk+329
	sta.w	spriteblk+333
	lda	#181
	sta.w	spriteblk+337
	sta.w	spriteblk+341
	lda	#197
	sta.w	spriteblk+345
	sta.w	spriteblk+349
	ENDC
.hwf_tiles
	lda.l	hr_comm_face_slot
	bne	.hwf_t1
	lda	#$00
	sta.w	spriteblk+330
	lda	#$02
	sta.w	spriteblk+334
	lda	#$20
	sta.w	spriteblk+338
	lda	#$22
	sta.w	spriteblk+342
	lda	#$40
	sta.w	spriteblk+346
	lda	#$42
	sta.w	spriteblk+350
	lda	#1
	sta.l	hr_comm_oam_dirty
	rts
.hwf_t1
	lda	#$60
	sta.w	spriteblk+330
	lda	#$62
	sta.w	spriteblk+334
	lda	#$80
	sta.w	spriteblk+338
	lda	#$82
	sta.w	spriteblk+342
	lda	#$a0
	sta.w	spriteblk+346
	lda	#$a2
	sta.w	spriteblk+350
	lda	#1
	sta.l	hr_comm_oam_dirty
	rts

; Write OAM 88..108 (spriteblk+352..435); expects a8i16, DB=low WRAM/Bank32 mirror
; X, tile, and attr ($37) are pre-populated once in hr_comm_init_l; fast unrolled Y-only update (~0.4 scanlines).
	shorta
	longi
hr_write_text_oam
	lda.l	hr_comm_text_active
	bne	.hwt_on
	lda	#$f0
	sta.w	spriteblk+353
	sta.w	spriteblk+357
	sta.w	spriteblk+361
	sta.w	spriteblk+365
	sta.w	spriteblk+369
	sta.w	spriteblk+373
	sta.w	spriteblk+377
	sta.w	spriteblk+381
	sta.w	spriteblk+385
	sta.w	spriteblk+389
	sta.w	spriteblk+393
	sta.w	spriteblk+397
	sta.w	spriteblk+401
	sta.w	spriteblk+405
	sta.w	spriteblk+409
	sta.w	spriteblk+413
	sta.w	spriteblk+417
	sta.w	spriteblk+421
	sta.w	spriteblk+425
	sta.w	spriteblk+429
	sta.w	spriteblk+433
	lda	#1
	sta.l	hr_comm_oam_dirty
	rts
.hwt_on
	IFNE	UNIFIED_BUILD
	lda.l	hr_wide_active
	bne	.hwt_y100
	ENDC
	lda	#151
	sta.w	spriteblk+353
	sta.w	spriteblk+357
	sta.w	spriteblk+361
	sta.w	spriteblk+365
	sta.w	spriteblk+369
	sta.w	spriteblk+373
	sta.w	spriteblk+377
	lda	#167
	sta.w	spriteblk+381
	sta.w	spriteblk+385
	sta.w	spriteblk+389
	sta.w	spriteblk+393
	sta.w	spriteblk+397
	sta.w	spriteblk+401
	sta.w	spriteblk+405
	lda	#183
	sta.w	spriteblk+409
	sta.w	spriteblk+413
	sta.w	spriteblk+417
	sta.w	spriteblk+421
	sta.w	spriteblk+425
	sta.w	spriteblk+429
	sta.w	spriteblk+433
	lda	#1
	sta.l	hr_comm_oam_dirty
	rts
	IFNE	UNIFIED_BUILD
.hwt_y100
	lda	#157
	sta.w	spriteblk+353
	sta.w	spriteblk+357
	sta.w	spriteblk+361
	sta.w	spriteblk+365
	sta.w	spriteblk+369
	sta.w	spriteblk+373
	sta.w	spriteblk+377
	lda	#173
	sta.w	spriteblk+381
	sta.w	spriteblk+385
	sta.w	spriteblk+389
	sta.w	spriteblk+393
	sta.w	spriteblk+397
	sta.w	spriteblk+401
	sta.w	spriteblk+405
	lda	#189
	sta.w	spriteblk+409
	sta.w	spriteblk+413
	sta.w	spriteblk+417
	sta.w	spriteblk+421
	sta.w	spriteblk+425
	sta.w	spriteblk+429
	sta.w	spriteblk+433
	lda	#1
	sta.l	hr_comm_oam_dirty
	rts
	ENDC

; Write OAM 109..112 (spriteblk+436..451); expects a8i16, DB=low WRAM/Bank32 mirror
	shorta
	longi
hr_write_pause_oam
	lda.l	hr_comm_pause_active
	bne	.hwp_on
	ldx	#436
	lda	#$f0
.hwp_hide
	sta.w	spriteblk+1,x
	inx
	inx
	inx
	inx
	cpx	#452
	bne	.hwp_hide
	lda	#1
	sta.l	hr_comm_oam_dirty
	rts
.hwp_on
	ldx	#0
	ldy	#436
.hwp_lp
	lda.w	hr_pause_x_tab,x
	sta.w	spriteblk,y
	lda	#101
	sta.w	spriteblk+1,y
	lda.w	hr_pause_tile_tab,x
	sta.w	spriteblk+2,y
	lda	#$37
	sta.w	spriteblk+3,y
	iny
	iny
	iny
	iny
	inx
	cpx	#4
	bne	.hwp_lp
	lda	#1
	sta.l	hr_comm_oam_dirty
	rts

; Initialize OBJ Table 1 VRAM, OAM 82..112, and $7F overlay state during forced blank
hr_comm_init_l
	php
	phb
	phk
	plb
	a8i16
	; Zero OBJ Table 1 VRAM $2000..$2BFF ($1800 bytes) via Ch 0 fixed-word DMA
	lda	#$80
	sta	vmainc
	ldx	#$2000
	stx	vmaddl
	lda	#$09
	sta	ch0params
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	ldx	#hr_zero_word&WM
	stx	ch0addra1tl
	lda	#hr_zero_word>>16
	sta	ch0atbank
	ldx	#$1800
	stx	ch0dataddrl
	lda	#$01
	sta	mdmaen

	; Copy Ch6 BG1VOFS 2:1 HDMA table into $7F WRAM so real GSU-2 RON=1 never stalls/garbles it
	phb
	IFNE	UNIFIED_BUILD
	lda.l	hr_wide_active
	bne	.hci_copy_100
	ai16
	ldx	#hdma_bg1vofs_2x_96&WM
	ldy	#hr_hdma_bg1vofs&WM
	lda	#hdma_bg1vofs_2x_96_end-hdma_bg1vofs_2x_96-1
	_mvn	(hdma_bg1vofs_2x_96>>16),$7f
	bra	.hci_copy_done
.hci_copy_100
	ai16
	ldx	#hdma_bg1vofs_2x_100&WM
	ldy	#hr_hdma_bg1vofs&WM
	lda	#hdma_bg1vofs_2x_100_end-hdma_bg1vofs_2x_100-1
	_mvn	(hdma_bg1vofs_2x_100>>16),$7f
.hci_copy_done
	ELSEIF
	ai16
	ldx	#hdma_bg1vofs_2x&WM
	ldy	#hr_hdma_bg1vofs&WM
	lda	#hdma_bg1vofs_2x_end-hdma_bg1vofs_2x-1
	_mvn	(hdma_bg1vofs_2x>>16),$7f
	ENDC
	plb
	a8i16

	lda	#1
	sta.l	hr_mode_active
	lda	#0
	sta.l	hr_scbr_lock
	sta.l	hr_comm_face_active
	sta.l	hr_comm_text_active
	sta.l	hr_comm_pause_active
	sta.l	hr_comm_face_slot
	sta.l	hr_comm_face_dma
	sta.l	hr_comm_text_dma
	sta.l	hr_comm_text_dma+1
	sta.l	hr_comm_pause_dma
	sta.l	hr_comm_oam_dirty
	sta.l	hr_comm_last_msg
	sta.l	hr_comm_last_msg+1
	sta.l	hr_comm_text_y
	sta.l	hr_comm_text_y+1
	lda	#$ff
	sta.l	hr_comm_last_face
	sta.l	hr_comm_last_which
	sta.l	hr_comm_last_hp

	; Pre-populate static X/tile/attr ($37) for Face OAM 82..87 and Text OAM 88..108 once during forced blank
	ldx	#0
	ldy	#328
.hci_face_init
	lda.w	hr_face_x_tab,x
	sta.w	spriteblk,y
	lda.w	hr_face_t0_tab,x
	sta.w	spriteblk+2,y
	lda	#$37
	sta.w	spriteblk+3,y
	iny
	iny
	iny
	iny
	inx
	cpx	#6
	bne	.hci_face_init

	ldx	#0
	ldy	#352
.hci_text_init
	lda.w	hr_text_x_tab,x
	sta.w	spriteblk,y
	lda.w	hr_text_tile_tab,x
	sta.w	spriteblk+2,y
	lda	#$37
	sta.w	spriteblk+3,y
	iny
	iny
	iny
	iny
	inx
	cpx	#21
	bne	.hci_text_init

	jsr	hr_write_face_oam
	jsr	hr_write_text_oam
	jsr	hr_write_pause_oam

	; Mark OAM 82..112 as 16x16 large sprites in high OAM table
	lda	#$a0
	sta.w	spriteblk+532
	lda	#$aa
	sta.w	spriteblk+533
	sta.w	spriteblk+534
	sta.w	spriteblk+535
	sta.w	spriteblk+536
	sta.w	spriteblk+537
	sta.w	spriteblk+538
	sta.w	spriteblk+539
	lda	#$02
	sta.w	spriteblk+540

	dmaoaram	0,0,spriteblk,544
	dmacgram	0,176,hr_pal3d,32
	lda	#0
	sta.l	hr_comm_oam_dirty
	plb
	plp
	rtl

; Clear overlay flags and hide OAM 82..112 (safe inside or outside forced blank)
hr_comm_clear_oam_l
	php
	phb
	phk
	plb
	a8i16
	lda	#0
	sta.l	hr_mode_active
	sta.l	hr_scbr_lock
	sta.l	hr_comm_face_active
	sta.l	hr_comm_text_active
	sta.l	hr_comm_pause_active
	sta.l	hr_comm_face_dma
	sta.l	hr_comm_text_dma
	sta.l	hr_comm_text_dma+1
	sta.l	hr_comm_pause_dma
	sta.l	hr_comm_oam_dirty
	sta.l	hr_comm_last_msg
	sta.l	hr_comm_last_msg+1
	lda	#$ff
	sta.l	hr_comm_last_face
	sta.l	hr_comm_last_which
	sta.l	hr_comm_last_hp

	jsr	hr_write_face_oam
	jsr	hr_write_text_oam
	jsr	hr_write_pause_oam

	lda	#0
	sta.w	spriteblk+532
	sta.w	spriteblk+533
	sta.w	spriteblk+534
	sta.w	spriteblk+535
	sta.w	spriteblk+536
	sta.w	spriteblk+537
	sta.w	spriteblk+538
	sta.w	spriteblk+539
	sta.w	spriteblk+540

	plb
	plp
	rtl

; Service at most one VRAM overlay chunk via Ch 0 DMA; expects a8i16, DB=Bank 32
	shorta
	longi
hr_service_one_chunk
	; Priority 1: Pause "PAUSED" (2 x 256 B chunks)
	lda.l	hr_comm_pause_dma
	beq	.hsoc_chk_face0
	pha
	lda	#$80
	sta	vmainc
	lda	#$01
	sta	ch0params
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	lda	#$7f
	sta	ch0atbank
	pla
	cmp	#2
	bne	.hsoc_p1
	ldx	#$2660
	stx	vmaddl
	ldx	#hr_pause_buf&WM
	stx	ch0addra1tl
	ldx	#256
	stx	ch0dataddrl
	lda	#$01
	sta	mdmaen
	sta.l	hr_comm_pause_dma
	rts
.hsoc_p1
	ldx	#$2760
	stx	vmaddl
	ldx	#(hr_pause_buf+256)&WM
	stx	ch0addra1tl
	ldx	#256
	stx	ch0dataddrl
	lda	#$01
	sta	mdmaen
	lda	#0
	sta.l	hr_comm_pause_dma
	jsr	hr_write_pause_oam
	rts

	; Priority 2: Portrait updates (opening animation & lip-sync always stay smooth at 30 FPS)
.hsoc_chk_face0
	lda.l	hr_comm_face_dma
	beq	hr_service_text_chunk
	brl	hr_service_face_chunk

	; Priority 3: Comms Text/HP (14 x 192 B chunks, 16-bit bitmask)
hr_service_text_chunk
	a16
	lda.l	hr_comm_text_dma
	bne	.hsoc_do_text
	a8
	rts

	longa
.hsoc_do_text
	ldx	#0
	; Fast bit-scanner (A is guaranteed non-zero on entry -> no cpx #28 needed: 8 cycles/iter!)
.hsoc_bitlp
	lsr	a
	bcs	.hsoc_gotbit
	inx
	inx
	bra	.hsoc_bitlp

.hsoc_gotbit
	lda.l	hr_comm_text_dma
	eor.w	hr_tmask_tab,x
	sta.l	hr_comm_text_dma

	a8
	lda	#$80
	sta	vmainc
	lda	#$01
	sta	ch0params
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	lda	#$7f
	sta	ch0atbank

	cpx	#24
	beq	.hsoc_text_r0
	cpx	#26
	beq	.hsoc_text_r1

	a16
	lda.w	hr_tvram_tab,x
	sta	vmaddl
	lda.w	hr_tsrc_tab,x
	sta	ch0addra1tl
	lda	#192
	sta	ch0dataddrl
	a8
	lda	#$01
	sta	mdmaen
	bra	.hsoc_text_fin

.hsoc_text_r0
	; Row 0 is always empty (local_y >= 9); unrolled 2 x 64 B upload for rows 1..2 (saves ~0.8 scanlines)
	ldy	#64
	ldx	#$2740
	stx	vmaddl
	ldx	#(hr_text_rbuf+64)&WM
	stx	ch0addra1tl
	sty	ch0dataddrl
	lda	#$01
	sta	mdmaen
	ldx	#$2840
	stx	vmaddl
	ldx	#(hr_text_rbuf+128)&WM
	stx	ch0addra1tl
	sty	ch0dataddrl
	sta	mdmaen
	bra	.hsoc_text_fin
.hsoc_text_r1
	; Unrolled 3 x 64 B upload for rows 3..5 (saves ~1.1 scanlines on Pass 1!)
	ldy	#64
	ldx	#$2940
	stx	vmaddl
	ldx	#(hr_text_rbuf+192)&WM
	stx	ch0addra1tl
	sty	ch0dataddrl
	lda	#$01
	sta	mdmaen
	ldx	#$2a40
	stx	vmaddl
	ldx	#(hr_text_rbuf+256)&WM
	stx	ch0addra1tl
	sty	ch0dataddrl
	sta	mdmaen
	ldx	#$2b40
	stx	vmaddl
	ldx	#(hr_text_rbuf+320)&WM
	stx	ch0addra1tl
	sty	ch0dataddrl
	sta	mdmaen

.hsoc_text_fin
	lda.l	hr_comm_text_dma
	ora.l	hr_comm_text_dma+1
	bne	.hsoc_tdone
	lda.w	msg_count1
	beq	.hsoc_tdone
	lda.w	msg_count2
	cmp	#5
	bcc	.hsoc_tdone
	; Wait until open-up frame 4 finishes so text appears on the exact speaking frame (tick 5)
	lda.l	hr_comm_last_face
	cmp	#5
	bcc	.hsoc_tdone
	lda	#1
	sta.l	hr_comm_text_active
	jsr	hr_write_text_oam
.hsoc_tdone
	rts

	; Priority 4: Portrait mouth / static updates (2-stage atomic back-buffer upload)
	; Stage 2 (2->1): upload rows 0..1 (256 B) into back-buffer slot.
	; Stage 1 (1->0): upload rows 2..4 (384 B) into back-buffer slot+$0200, flip slot & OAM!
	; Completes in 1 game frame (both passes execute every 30 Hz frame) with full VBlank margin!
hr_service_face_chunk
.hsoc_do_face
	lda.l	hr_comm_face_dma
	beq	.hsoc_f_ret
	pha
	lda	#$80
	sta	vmainc
	lda	#$01
	sta	ch0params
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	lda	#$7f
	sta	ch0atbank

	; Target VRAM slot is back-buffer (hr_comm_face_slot ^ 1): Slot A=$2000, Slot B=$2600
	a16
	lda.l	hr_comm_face_slot
	and	#1
	bne	.hsoc_fb0
	lda	#$2600
	bra	.hsoc_fbset
.hsoc_fb0
	lda	#$2000
.hsoc_fbset
	tay				; preserve slot base in Y briefly while checking stage
	a8
	pla
	cmp	#2
	bne	.hsoc_f_part2
	; Stage 2 -> Stage 1: upload rows 0..1 (2 x 128 B = 256 B)
	a16
	tya
	ldy	#hr_face_buf&WM
	ldx	#2
	jsr	.hsoc_face_rows
	a8
	lda	#1
	sta.l	hr_comm_face_dma
.hsoc_f_ret
	rts
.hsoc_f_part2
	; Stage 1 -> 0: upload rows 2..4 (3 x 128 B = 384 B) at slot+$0200, then flip slot!
	a16
	tya
	clc
	adc	#$0200
	ldy	#(hr_face_buf+256)&WM
	ldx	#3
	jsr	.hsoc_face_rows
	a8
	lda	#0
	sta.l	hr_comm_face_dma
	lda.l	hr_comm_face_slot
	eor	#1
	sta.l	hr_comm_face_slot
	lda.w	msg_count1
	ora.w	msg_count2
	beq	.hsoc_f_closed
	lda	#1
	sta.l	hr_comm_face_active
.hsoc_f_closed
	jsr	hr_write_face_oam
	rts

; Copy X rows of 128 B from $7F:Y to VRAM words A, A+$100, ... (entry/exit: a16)
	longa
.hsoc_face_rows
.hsoc_frlp
	sta	vmaddl
	pha
	sty	ch0addra1tl
	lda	#128
	sta	ch0dataddrl
	a8
	lda	#$01
	sta	mdmaen
	a16
	tya
	clc
	adc	#128
	tay
	pla
	clc
	adc	#$0100
	dex
	bne	.hsoc_frlp
	rts

; Called from irqbit1 right after dma_halfres_p1_l (a8i16, ramnastyoff active, DB=$00/$80).
; With 16 cols (6,656 B, ends V~255.7), Pass 1 has 6+ lines before V=0:
;   - Face pending (256 B or 384 B) + 1 text chunk (192 B) -> ends <= V=260.8 (< V=0!)
;   - No face -> 2 text chunks (384 B) on 256x100, 3 on 224x96 -> ends <= V=259.5 (< V=0!)
	shorta
	longi
hr_irq_p1_comm_l
	lda.l	hr_comm_face_dma
	bne	.hip1_face
	lda.l	hr_comm_text_dma
	ora.l	hr_comm_text_dma+1
	beq	.hip1_ret
	phb
	phk
	plb
	jsr	hr_service_text_chunk
	lda.l	hr_comm_text_dma
	ora.l	hr_comm_text_dma+1
	beq	.hip1_done
	jsr	hr_service_text_chunk
	IFNE	UNIFIED_BUILD
	lda.l	hr_wide_active
	bne	.hip1_done
	lda.l	hr_comm_text_dma
	ora.l	hr_comm_text_dma+1
	beq	.hip1_done
	jsr	hr_service_text_chunk
	ELSEIF
	IFEQ	HALF_RES_WIDE
	lda.l	hr_comm_text_dma
	ora.l	hr_comm_text_dma+1
	beq	.hip1_done
	jsr	hr_service_text_chunk
	ENDC
	ENDC
.hip1_done
	plb
.hip1_ret
	rtl
.hip1_face
	phb
	phk
	plb
	lda.l	hr_comm_face_dma
	pha
	jsr	hr_service_face_chunk
	; 15-col Pass 1 ends at V~253.0 (9 full lines before V=0!):
	;   - Stage 2 (256 B) + up to 2 text chunks (<= 384 B, incl. 128 B/192 B chunks 12..13) -> ends <= V=260 (< V=0!)
	;   - Stage 1 (384 B) skips bonus text on Pass 1 -> ends <= V=257 (< V=0!)
	;   - All 12 chunks ($3FFC) finish on Tick 5 Pass 1 -> ZERO frames opening delay!
	pla
	cmp	#2
	bne	.hip1_fdone
	lda.l	hr_comm_text_dma
	ora.l	hr_comm_text_dma+1
	beq	.hip1_fdone
	jsr	hr_service_text_chunk
	lda.l	hr_comm_text_dma
	ora.l	hr_comm_text_dma+1
	beq	.hip1_fdone
	jsr	hr_service_text_chunk
.hip1_fdone
	plb
	rtl

; Called from irqbit3_direct (a8i16) in place of dmaoaram 0,0,spriteblk,328
	shorta
	longi
hr_irq_oam_comm_dma_l
	lda.l	hr_mode_active
	bne	.hiocd_hr
	dmaoaram	0,0,spriteblk,328
	rtl
.hiocd_hr
	phb
	phk
	plb
	; dmabg2voffsets_l already committed at V~259 (3 lines before V=0), leaving V=260..V=11 (13 lines)
	; before active display:
	;   - Pause/Face (<= 384 B) ONLY (0 text chunks on Pass 2) -> ends <= V=10 (2+ lines before V=12!)
	;   - No Pause/Face -> 1 text chunk (192 B on 256x100, 2 on 224x96) -> ends <= V=8 (4+ lines before V=12!)
	lda.l	hr_comm_pause_dma
	bne	.hiocd_do_one
	lda.l	hr_comm_face_dma
	bne	.hiocd_do_one
	lda.l	hr_comm_text_dma
	ora.l	hr_comm_text_dma+1
	beq	.hiocd_chk_oam
	jsr	hr_service_text_chunk
	IFNE	UNIFIED_BUILD
	lda.l	hr_wide_active
	bne	.hiocd_chk_oam
	lda.l	hr_comm_text_dma
	ora.l	hr_comm_text_dma+1
	beq	.hiocd_chk_oam
	jsr	hr_service_text_chunk
	ELSEIF
	IFEQ	HALF_RES_WIDE
	lda.l	hr_comm_text_dma
	ora.l	hr_comm_text_dma+1
	beq	.hiocd_chk_oam
	jsr	hr_service_text_chunk
	ENDC
	ENDC
	bra	.hiocd_chk_oam
.hiocd_do_one
	jsr	hr_service_one_chunk
.hiocd_chk_oam
	lda.l	hr_comm_oam_dirty
	beq	.hiocd_oam_clean
	lda	#0
	sta.l	hr_comm_oam_dirty
	dmaoaram	0,0,spriteblk,452
	bra	.hiocd_pal
.hiocd_oam_clean
	dmaoaram	0,0,spriteblk,328
.hiocd_pal
	lda.l	hr_comm_face_active
	ora.l	hr_comm_text_active
	ora.l	hr_comm_pause_active
	beq	.hiocd_done
	dmacgram	0,176,hr_pal3d,32
.hiocd_done
	plb
	rtl

; Called from irqblank (a8i8) to finish queued overlay DMAs during idle VBlanks
	shorta
	shorti
hr_irqblank_comm_l
	lda.l	hr_mode_active
	beq	.hibc_ret
	lda.l	hr_comm_pause_dma
	ora.l	hr_comm_face_dma
	ora.l	hr_comm_text_dma
	ora.l	hr_comm_text_dma+1
	ora.l	hr_comm_oam_dirty
	beq	.hibc_ret
	php
	phb
	phk
	plb
	a8i16
	jsr	hr_service_one_chunk
	jsr	hr_service_one_chunk
	jsr	hr_service_one_chunk
	jsr	hr_service_one_chunk
	lda	#0
	sta.l	hr_comm_oam_dirty
	dmaoaram	0,0,spriteblk,452
	dmacgram	0,176,hr_pal3d,32
	plb
	plp
.hibc_ret
	rtl

; Transpose 32x40 portrait frame A (0..17) from facedata into $7F:hr_face_buf and queue DMA
	shorta
	longi
hr_queue_face
	cmp.l	hr_comm_last_face
	bne	.hqf_go
	pha
	lda.l	hr_comm_face_active
	beq	.hqf_popgo
	pla
	rts
.hqf_popgo
	pla
.hqf_go
	sta.l	hr_comm_last_face
	php
	phb
	sei
	lda	#0
	sta.l	hr_comm_face_dma
	cli				; IRQ ignores hr_face_buf while hr_comm_face_dma==0; never hold sei across 640B copy!
	a16
	lda.l	hr_comm_last_face
	and	#$00ff
	xba				; *256
	sta	x1
	lsr	x1			; *128
	asl	a			; *512
	clc
	adc	x1			; *640
	IFNE	UNIFIED_BUILD
	pha
	lda.l	opt_widescreen
	and	#$00ff
	beq	.hqf_43src
	pla
	clc
	adc	#facedata_ws&WM
	bra	.hqf_srcok
.hqf_43src
	pla
	clc
	ENDC
	adc	#facedata&WM
.hqf_srcok
	tax				; X = ROM source pointer
	ldy	#hr_face_buf&WM		; Y = destination row 0, col 0

	lda	#4
	sta	x2			; 4 columns
.hqf_collp
	phy				; save column destination base in hr_face_buf
	lda	#5
	sta	y2			; 5 tile-rows per column
.hqf_rowlp
	phy
	lda	#31
	_mvn	(facedata>>16),$7f	; copies 32 B, advances X by +32 (DB becomes $7f)
	pla
	clc
	adc	#128			; next tile row in hr_face_buf (+128 B)
	tay
	dec	y2
	bne	.hqf_rowlp
	pla
	clc
	adc	#32			; next column in hr_face_buf (+32 B)
	tay
	dec	x2
	bne	.hqf_collp

	a8
	lda	#2			; 2-stage atomic back-buffer upload (Pt1 on Pass 1, Pt2+flip on Pass 2)
	sta.l	hr_comm_face_dma
	plb
	plp
	rts

; Render full-res 12px comms text + teammate HP bar on $70:B400 scratch canvas & transpose to $7F
hr_render_comm_text
	php
	phb
	phk
	plb
	a8i16
	lda	friends_msg
	sta.l	hr_comm_last_msg
	lda	friends_msg+1
	sta.l	hr_comm_last_msg+1
	lda	whichfriend
	sta.l	hr_comm_last_which
	lda	friends_meter
	beq	.hrct_nohp0
	and	#127
	bra	.hrct_sethp0
.hrct_nohp0
	lda	#$ff
.hrct_sethp0
	sta.l	hr_comm_last_hp

	sei
	lda	#0
	sta.l	hr_comm_text_active
	sta.l	hr_comm_text_dma
	sta.l	hr_comm_text_dma+1
	jsr	hr_write_text_oam
	cli

	; Compute local Y inside 112x48 canvas (starts 8 px above portrait top):
	;   2-line:      #24 -> portrait_top + 16 (bottom flush with portrait bottom, zero descender clipping)
	;   3-line / HP: #9  -> portrait_top + 1  (exact vanilla +1 below portrait top & 24 px above HP bar @ 33)
	lda	#24
	sta.l	hr_comm_text_y
	lda	#0
	sta.l	hr_comm_text_y+1
	IFEQ	JAPANESE
	lda	whichfriend
	bit	#128
	bne	.hrct_3l
	ENDC
	and	#127
	cmp	#friend_andross
	beq	.hrct_3l
	lda	friends_meter
	beq	.hrct_2l
.hrct_3l
	lda	#9
	sta.l	hr_comm_text_y
.hrct_2l
	; Lock m_scbr against irqbit2 reload so we never stall waiting for trans_flag == 0!
	; hr_hrobj_base ($70:D400) is disjoint from bitmap1/2; irqnastyon keeps RAN=0 when GSU idle.
	sei
	lda	#1
	sta.l	hr_scbr_lock
	lda	#(hr_hrobj_base>>10)	; SCBR = hr_hrobj_base >> 10
	sta.l	m_scbr
	cli
	a16
	lda	#0
	sta.l	m_halfres
	a8

	call_mario	mclr_hrobj_text

	; Draw text shadow at (1, local_y + 1), clipped at 92
	a16
	lda	#1
	sta.l	m_x1
	lda.l	hr_comm_text_y
	inc	a
	sta.l	m_y1
	lda	#92
	sta.l	m_textrightclip
	lda	friends_msg
	sta.l	m_txtdata
	a8
	lda	#msprintclippedstr>>16
	ldx	#msprintclippedstr&WM
	jsl	runmario_l

	; Draw text foreground at (0, local_y), clipped at 92
	a16
	lda	#0
	sta.l	m_x1
	lda.l	hr_comm_text_y
	sta.l	m_y1
	lda	#92
	sta.l	m_textrightclip
	lda	friends_msg
	sta.l	m_txtdata
	a8
	lda	#mprintclippedstr>>16
	ldx	#mprintclippedstr&WM
	jsl	runmario_l

	; Draw teammate HP bar at (0, 33) if active
	lda	friends_meter
	beq	.hrct_skipmeter
	a16
	and	#$007f
	sta.l	m_z1
	lda	#0
	sta.l	m_x1
	lda	#33
	sta.l	m_y1
	a8
	call_mario	mshowteammate2
.hrct_skipmeter
	a16
	lda	#1
	sta.l	m_halfres
	a8
	sei
	lda	#0
	sta.l	hr_scbr_lock
	lda	drawmap+1
	lsr	a
	lsr	a
	sta.l	m_scbr
	cli

	; Transpose $70:hr_hrobj_base (14 cols x 6 rows, 512 B/col) -> $7F:hr_text_buf & hr_text_rbuf
	a16
	ldx	#hr_hrobj_base&WM
	ldy	#hr_text_buf&WM
	lda	#12
	sta	x2			; cols 0..11 -> hr_text_buf (stride 384 B/row)
.hrct_collp
	phy
	lda	#6
	sta	y2
.hrct_rowlp
	phy
	lda	#31
	_mvn	$70,$7f			; X += 32
	pla
	clc
	adc	#384
	tay
	dec	y2
	bne	.hrct_rowlp
	txa
	clc
	adc	#320			; 512 - 6*32
	tax
	pla
	clc
	adc	#32
	tay
	dec	x2
	bne	.hrct_collp

	; Cols 12..13 -> hr_text_rbuf (stride 64 B/row)
	ldy	#hr_text_rbuf&WM
	lda	#2
	sta	x2
.hrct_rcollp
	phy
	lda	#6
	sta	y2
.hrct_rrowlp
	phy
	lda	#31
	_mvn	$70,$7f
	pla
	clc
	adc	#64
	tay
	dec	y2
	bne	.hrct_rrowlp
	txa
	clc
	adc	#320
	tax
	pla
	clc
	adc	#32
	tay
	dec	x2
	bne	.hrct_rcollp

	a16
	; Skip always-empty tile row 0 (y=0..7, bits 0..1) since text starts at local_y >= 9!
	; Remaining 12 chunks ($3FFC) finish uploading on tick 5 Pass 2 (0 frames late, <= V=9).
	lda	#$3ffc
	sta.l	hr_comm_text_dma
	a8
	lda	#1
	sta.l	hr_comm_oam_dirty
	plb
	plp
	rts

; Fast HP-bar-only refresh on rows 4..5, cols 0..5 -> queues hr_comm_text_dma bits 4..5
hr_render_comm_hp
	php
	phb
	phk
	plb
	a8i16
	lda	friends_meter
	and	#127
	sta.l	hr_comm_last_hp
	sei
	lda	#1
	sta.l	hr_scbr_lock
	lda	#(hr_hrobj_base>>10)
	sta.l	m_scbr
	cli
	lda.l	hr_comm_last_hp
	a16
	and	#$007f
	sta.l	m_z1
	lda	#0
	sta.l	m_halfres
	a8

	call_mario	mclr_hrobj_hp
	a16
	lda	#0
	sta.l	m_x1
	lda	#33
	sta.l	m_y1
	a8
	call_mario	mshowteammate2

	a16
	lda	#1
	sta.l	m_halfres
	a8
	sei
	lda	#0
	sta.l	hr_scbr_lock
	lda	drawmap+1
	lsr	a
	lsr	a
	sta.l	m_scbr
	cli

	; Rows 4..5 are contiguous 64 B in each col of $70:hr_hrobj_base+$80 -> transpose to hr_text_buf+4*384/+5*384
	a16
	ldx	#(hr_hrobj_base+$80)&WM
	ldy	#(hr_text_buf+1536)&WM
	lda	#6
	sta	x2
.hrch_lp
	phy
	lda	#31
	_mvn	$70,$7f			; row 4 (X += 32)
	pla
	pha
	clc
	adc	#384
	tay
	lda	#31
	_mvn	$70,$7f			; row 5 (X += 32)
	txa
	clc
	adc	#448			; 512 - 64
	tax
	pla
	clc
	adc	#32
	tay
	dec	x2
	bne	.hrch_lp

	sei
	a16
	lda.l	hr_comm_text_dma
	ora	#$0500			; re-upload rows 4 and 5 left halves
	sta.l	hr_comm_text_dma
	a8
	cli
	plb
	plp
	rts

; Half-res replacement for friends_messages_l (handles animation, dirty tracking, and OAM comms)
hr_friends_messages_l
	php
	phb
	phk
	plb
	a8i16
	s_jmp_varAND	B,gameflags,#gf_playerdying!gf_playerdead,.hfm_finished

	lda	msg_count1
	lbeq	.hfm_closedown

	lda	msg_count2
	cmp	#5
	lbcc	.hfm_openup

	jsl	random_l
	and	#31
	bne	.hfm_norm
	lda	#4
	bra	.hfm_doit
.hfm_norm
	and	#1
	sta	x1

	lda	msg_count1
	IFEQ	SPEED_MODE
	cmp	#30
	ELSEIF
	cmp	#60
	ENDC
	bcs	.hfm_normanim
	stz	x1
.hfm_normanim
	lda	whichfriend
	and	#127
	asl	a
	clc
	adc	#5
	adc	x1
.hfm_doit
	jsr	hr_queue_face
	dec	msg_count1
	bne	.hfm_nosound
	trigse	$64
.hfm_nosound

	; Dirty-check message / speaker -> full re-render if changed
	lda	friends_msg
	cmp.l	hr_comm_last_msg
	bne	.hfm_rerender
	lda	friends_msg+1
	cmp.l	hr_comm_last_msg+1
	bne	.hfm_rerender
	lda	whichfriend
	cmp.l	hr_comm_last_which
	beq	.hfm_samemsg
.hfm_rerender
	jsr	hr_render_comm_text
	bra	.hfm_hp_done
.hfm_samemsg
	; Enable text OAM once all chunks have finished uploading
	lda.l	hr_comm_text_dma
	ora.l	hr_comm_text_dma+1
	bne	.hfm_chkhp
	lda.l	hr_comm_text_active
	bne	.hfm_chkhp
	lda	#1
	sta.l	hr_comm_text_active
	jsr	hr_write_text_oam
	lda	#1
	sta.l	hr_comm_oam_dirty
.hfm_chkhp
	; Animate teammate HP bar & run fast HP-only refresh on change
	lda	friends_meter
	beq	.hfm_hp_done
	and	#127
	sta	x1
	lda	whichfriend
	a16
	and	#127
	tay
	a8
	lda.w	friends_hp-1,y
	cmp	x1
	beq	.hfm_hpsame
	lda	x1
	dec	a
	ora	#128
	sta	friends_meter
	and	#127
	bra	.hfm_hpgot
.hfm_hpsame
	lda	x1
.hfm_hpgot
	cmp.l	hr_comm_last_hp
	beq	.hfm_hp_done
	jsr	hr_render_comm_hp
.hfm_hp_done
	brl	.hfm_finished

.hfm_closedown
	lda.l	hr_comm_text_active
	ora.l	hr_comm_text_dma
	ora.l	hr_comm_text_dma+1
	beq	.hfm_cd_notxt
	sei
	lda	#0
	sta.l	hr_comm_text_active
	sta.l	hr_comm_text_dma
	sta.l	hr_comm_text_dma+1
	jsr	hr_write_text_oam
	lda	#1
	sta.l	hr_comm_oam_dirty
	cli
.hfm_cd_notxt
	lda	msg_count2
	dec	a
	bmi	.hfm_hideface
	sta	msg_count2
	jsr	hr_queue_face
	brl	.hfm_finished
.hfm_hideface
	lda.l	hr_comm_face_active
	ora.l	hr_comm_face_dma
	beq	.hfm_hf_clean
	sei
	lda	#0
	sta.l	hr_comm_face_active
	sta.l	hr_comm_face_dma
	sta.l	hr_comm_last_msg
	sta.l	hr_comm_last_msg+1
	lda	#$ff
	sta.l	hr_comm_last_face
	sta.l	hr_comm_last_which
	sta.l	hr_comm_last_hp
	jsr	hr_write_face_oam
	lda	#1
	sta.l	hr_comm_oam_dirty
	cli
.hfm_hf_clean
	bra	.hfm_finished

.hfm_openup
	lda	msg_count2
	bne	.hfm_ou_chkmsg
	sei
	lda	#0
	sta.l	hr_comm_text_active
	jsr	hr_write_text_oam
	lda	#1
	sta.l	hr_comm_oam_dirty
	cli
.hfm_ou_chkmsg
	lda	friends_msg
	cmp.l	hr_comm_last_msg
	bne	.hfm_ou_ren
	lda	friends_msg+1
	cmp.l	hr_comm_last_msg+1
	bne	.hfm_ou_ren
	lda	whichfriend
	cmp.l	hr_comm_last_which
	beq	.hfm_ou_face
.hfm_ou_ren
	jsr	hr_render_comm_text
.hfm_ou_face
	lda	msg_count2
	jsr	hr_queue_face
	inc	msg_count2
	lda	msg_count2
	cmp	#5
	bcc	.hfm_finished
	lda	whichfriend
	and	#127
	asl	a
	asl	a
	clc
	adc	friends_sound
	a16
	and	#255
	tax
	IFEQ	MSUVOICE
	a8
	lda.l	.hr_facesounds,x
	trigse	a
	ELSEIF
	jsl	playvoiceline_l
	a8
	lda	friends_sound
	tax
	lda.l	.hr_facesounds,x
	trigse	a
	ENDC

.hfm_finished
	plb
	plp
	rtl

.hr_facesounds
	IFEQ	MSUVOICE
	db	$60,$60,$60,$60
	db	$7c,$7d,$62,$62
	db	$7a,$7b,$61,$61
	db	$7e,$7f,$63,$63
	db	$5f,$5f,$5f,$5f
	db	$8c,$8c,$8c,$8c
	ELSEIF
	db	$60,$7b,$60,$60
	ENDC

; Render "PAUSED" at 1:1 resolution into $7F:hr_pause_buf and enable OAM 109..112
hr_printpause_l
	php
	phb
	phk
	plb
	a8i16
	sei
	lda	#1
	sta.l	hr_scbr_lock
	lda	#(hr_hrobj_base>>10)
	sta.l	m_scbr
	cli
	a16
	lda	#0
	sta.l	m_halfres
	a8

	call_mario	mclr_hrobj_text
	a16
	lda	#0
	sta.l	m_x1
	sta.l	m_y1
	lda	#pausetxt&WM
	sta.l	m_txtdata
	a8
	lda	#mprintstr>>16
	ldx	#mprintstr&WM
	jsl	runmario_l

	a16
	lda	#1
	sta.l	m_halfres
	a8
	sei
	lda	#0
	sta.l	hr_scbr_lock
	lda	drawmap+1
	lsr	a
	lsr	a
	sta.l	m_scbr
	cli

	; Transpose cols 0..7, rows 0..1 ($70:hr_hrobj_base) -> $7F:hr_pause_buf (stride 256 B/row)
	a16
	ldx	#hr_hrobj_base&WM
	ldy	#hr_pause_buf&WM
	lda	#8
	sta	x2
.hpp_lp
	phy
	lda	#31
	_mvn	$70,$7f
	pla
	pha
	clc
	adc	#256
	tay
	lda	#31
	_mvn	$70,$7f
	txa
	clc
	adc	#448
	tax
	pla
	clc
	adc	#32
	tay
	dec	x2
	bne	.hpp_lp

	a8
	lda	#1
	sta.l	hr_comm_pause_active
	sta.l	hr_comm_oam_dirty
	lda	#2
	sta.l	hr_comm_pause_dma
	plb
	plp
	rtl

; Hide "PAUSED" OAM 109..112 on unpause
hr_clearpause_l
	php
	phb
	phk
	plb
	a8i16
	sei
	lda	#0
	sta.l	hr_comm_pause_active
	sta.l	hr_comm_pause_dma
	jsr	hr_write_pause_oam
	lda	#1
	sta.l	hr_comm_oam_dirty
	cli
	plb
	plp
	rtl

; Seamlessly switch active HALF_RES_30FPS screen to native 224x192 with zero blink.
hr_switch_to_192_l
	php
	phb
	a8i16
	IFNE	FASTROM
	lda	#$80
	pha
	plb
	ELSEIF
	lda	#0
	pha
	plb
	ENDC
	lda.l	hr_mode_active
	lbeq	.hr192_done

.wait_tf
	lda	trans_flag
	bne	.wait_tf

	; Cancel any pending comm/pause VRAM DMAs so irqblank stays off VRAM during staging
	lda	#0
	sta.l	hr_comm_face_dma
	sta.l	hr_comm_text_dma
	sta.l	hr_comm_text_dma+1
	sta.l	hr_comm_pause_dma
	sta.l	hr_comm_oam_dirty

	; Switch GSU projection/draw state to 192px while vmap2 keeps displaying intact half-res
	ai16
	lda	#0
	sta.l	m_halfres
	IFNE	UNIFIED_BUILD
	sta.l	m_hrwide
	ENDC
	IFNE	HALF_RES_WIDE
	IFNE	ZOOM_FOCAL_SCALE
	lda	#ztab>>16
	sta.l	m_ztabbank
	ENDC
	lda	#gamenum_col*8-1
	sta	clx2
	sta.l	m_xright
	lda	#gamenum_col*4
	sta	vanishx
	sta.l	m_vanishx
	ENDC
	lda	#gamenum_row*8-1
	sta	cly2
	sta.l	m_ybot
	lda	#gamenum_row*4
	sta	vanishy
	sta.l	m_vanishy
	a8
	lda	#gamemdm
	sta	mario_draw_mode
	sta.l	m_scmr

	; Clear full 192px bitmap1 (and bitmap2 if SRAM_DB) and re-render current drawlist at 224x192
	IFNE	SRAM_DB
	ai16
	lda	#bitmap2
	sta	showmap
	sta.l	m_drawmap
	a8
	lda	#mclrfull_db>>16
	ldx	#mclrfull_db&WM
	jsl	runmario_l
	ai16
	lda	#bitmap1
	sta	drawmap
	sta.l	m_drawmap
	a8
	lda	#(bitmap1>>10)
	sta.l	m_scbr
	ENDC
	jsl	clronehalf_l
	jsl	clrotherhalf_l
	ai16
	lda.l	m_particlesON
	pha
	lda	#0
	sta.l	m_particlesON
	lda	#1
	sta.l	m_clrhalf2_done
	a8
	lda	#mdo_3d_display>>16
	ldx	#mdo_3d_display&WM
	jsl	runmario_l
	ai16
	pla
	sta.l	m_particlesON
	a8

	; Pre-build full 1,024-word (2,048 B) 28x24 BG1 tilemap into $7F:hr_text_buf BEFORE VBlank 4
	; so VBlank 4 transfers it in one 12.8-line DMA (~19 lines total vs ~108-line CPU loop overrun!)
	phb
	lda	#$7f
	pha
	plb
	ai16
	lda	#gamenum_col*gamenum_row+1
	ldx	#0
.hr192_preclr
	sta.w	hr_text_buf&WM,x
	inx
	inx
	cpx	#2048
	bne	.hr192_preclr

	ldx	#(32*gameStRow)*2
	lda	#1024*pal3d
	ldy	#0
.hr192_prelolv
	pha
	lda	#gamenum_col*gamenum_row+(6<<10)+(1<<13)
	rept	(32-gamenum_col)/2
	sta.w	hr_text_buf&WM,x
	inx
	inx
	endr
	pla

	phy
	ldy	#gamenum_col
.hr192_prelolh
	sta.w	hr_text_buf&WM,x
	inx
	inx
	clc
	adc	#gamenum_row
	dey
	bne	.hr192_prelolh
	ply

	pha
	lda	#gamenum_col*gamenum_row+(6<<10)+(1<<13)
	rept	(32-gamenum_col)/2
	sta.w	hr_text_buf&WM,x
	inx
	inx
	endr
	pla

	sec
	sbc	#gamenum_col*gamenum_row-1
	iny
	cpy	#gamenum_row
	bne	.hr192_prelolv
	a8i16
	plb

	; DMA 21,504-byte 192px bitmap1 into off-screen vmap1 across 3 blankings (7,168 B each)
	IFNE	UNIFIED_BUILD
	jsr	.hr192_waitdma
	ELSEIF
	IFNE	HALF_RES_WIDE
	waitdma	gameVW_Pos+1
	ELSEIF
	waitdma	gameVW_Pos+2
	ENDC
	ENDC
	sei
	lda	mario_draw_mode
	sta.l	m_scmr			; ensure RAN=0 before Game Pak RAM DMA
	ldx	vmap1
	dmaxvram	0,(bitmapbase+bitmap1),7168
	cli

	IFNE	UNIFIED_BUILD
	jsr	.hr192_waitdma
	ELSEIF
	IFNE	HALF_RES_WIDE
	waitdma	gameVW_Pos+1
	ELSEIF
	waitdma	gameVW_Pos+2
	ENDC
	ENDC
	sei
	lda	mario_draw_mode
	sta.l	m_scmr
	a16
	lda	vmap1
	clc
	adc	#7168/2
	tax
	a8
	dmaxvram	0,(bitmapbase+bitmap1+7168),7168
	cli

	IFNE	UNIFIED_BUILD
	jsr	.hr192_waitdma
	ELSEIF
	IFNE	HALF_RES_WIDE
	waitdma	gameVW_Pos+1
	ELSEIF
	waitdma	gameVW_Pos+2
	ENDC
	ENDC
	sei
	lda	mario_draw_mode
	sta.l	m_scmr
	a16
	lda	vmap1
	clc
	adc	#14336/2
	tax
	a8
	dmaxvram	0,(bitmapbase+bitmap1+14336),7168
	cli

	; VBlank 4: Atomic flip to 224x192 display, DMA staged tilemap, and OAM (~19 scanlines total!)
	IFNE	UNIFIED_BUILD
	jsr	.hr192_waitdma
	ELSEIF
	IFNE	HALF_RES_WIDE
	waitdma	gameVW_Pos+1
	ELSEIF
	waitdma	gameVW_Pos+2
	ENDC
	ENDC
	sei
	lda	hdmaen_gc
	and	#~$40
	sta	hdmaen_gc
	sta	hdmaen
	stz	bg1hofs
	stz	bg1hofs
	stz	bg1vofs
	stz	bg1vofs

	lda	#3
	sta	objsel
	ldx	#gameVW_Pos_192
	stx	vtimel

	IFNE	UNIFIED_BUILD
	lda	#0
	sta.l	hr_wide_active
	ENDC
	jsl	hr_comm_clear_oam_l
	dmaoaram	0,0,spriteblk,544
	jsl	setnoclash_l

	lda	vmap1+1
	lsr	a
	lsr	a
	lsr	a
	lsr	a
	ora	#(vchr_physback>>12)<<4
	sta	bg12nba
	ldx	vmap1
	ldy	vmap2
	stx	vmap2
	sty	vmap1

	lda	#$80
	sta	vmainc
	ldx	#vsc_base1
	stx	vmaddl
	lda	#$01
	sta	ch0params
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	ldx	#hr_text_buf&WM
	stx	ch0addra1tl
	lda	#$7f
	sta	ch0atbank
	ldx	#2048
	stx	ch0dataddrl
	lda	#$01
	sta	mdmaen

	ai16
	ldx	#((gamenum_col*gamenum_row)*16)+vchr_base1
	stx	vmaddl
	ldx	#-1
	ldy	#16
.hr192_b1a
	stx	vmdatal
	dey
	bne	.hr192_b1a
	ldx	#0
	ldy	#16
.hr192_b1b
	stx	vmdatal
	dey
	bne	.hr192_b1b

	ldx	#((gamenum_col*gamenum_row)*16)+vchr_base2
	stx	vmaddl
	ldx	#-1
	ldy	#16
.hr192_b2a
	stx	vmdatal
	dey
	bne	.hr192_b2a
	ldx	#0
	ldy	#16
.hr192_b2b
	stx	vmdatal
	dey
	bne	.hr192_b2b

	a8
	cli
.hr192_done
	plb
	plp
	rtl

	IFNE	UNIFIED_BUILD
.hr192_waitdma
	a8
	lda.l	hr_wide_active
	bne	.hr192_wd_w
	waitdma	gameVW_Pos_192+2
	rts
.hr192_wd_w
	waitdma	gameVW_Pos_hrw+1
	rts
	ENDC

	IFNE	HALF_RES_WIDE
; DMA Mode 2 OPT entries to bg2offsets+32 and H-safe sync column 0 ($2110 BG2VOFS)
dmabg2voffsets_hrwide_l
	php
	phb
	a8i16
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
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
	sta	mdmaen
	lda	dovofs
	beq	.db2w_done
	lda	bg2vofsoverride
	bne	.db2w_done
	a16
	lda.w	bg2voffsbak
	asl	a
	sec
	sbc.w	bg2voffsbak+2
	and	#$03ff
	tax
	a8
	lda	hvbjoyr
	bmi	.db2w_hsafe
	lda	stat78r
.db2w_wh
	a8
	lda	slhvr
	lda	ophctr
	xba
	lda	ophctr
	xba
	a16
	and	#%111111111
	cmp	#235
	bcc	.db2w_hsafe
	cmp	#315
	bcc	.db2w_wh
.db2w_hsafe
	txa
	a8
	sta	bg2vofs
	xba
	sta	bg2vofs
.db2w_done
	plb
	plp
	rtl

	IFEQ	UNIFIED_BUILD
	IFNE	ZOOM_FOCAL_SCALE
projectlog_zoom_l
	php
	phb
	a8
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	lda.l	hr_mode_active
	beq	.pzw_done
	ai16
	phx
	lda	xs
	sec
	sbc	vanishx
	jsr	.pzw_axis
	clc
	adc	vanishx
	sta	xs
	lda	ys
	sec
	sbc	vanishy
	jsr	.pzw_axis
	clc
	adc	vanishy
	sta	ys
	plx
.pzw_done
	plb
	plp
	rtl

.pzw_axis
	pha
	clc
	adc	#1600
	cmp	#3200
	bcs	.pzw_skip
	pla
	pha
	asl	a
	pha
	asl	a
	asl	a
	asl	a
	clc
	adc	1,s
	clc
	adc	3,s
	REPT	7
	cmp	#$8000
	ror	a
	ENDR
	clc
	adc	3,s
	plx
	plx
	rts
.pzw_skip
	pla
	rts
	ENDC
	ENDC
	ENDC
	ENDC

	IFNE	FULL_RES_256X224
	public	dma_fullres_vram_l,initgame_fullres_l
	public	setcharmap_fullres_l,restore_192_fullres_l
	public	copywh0wh1_fullres_l,setnoclash_fullres_l
	public	gameclipwindow_fullres_l,dmabg2voffsets_fullres_l
	IFNE	ZOOM_FOCAL_SCALE
	public	projectlog_zoom_l
	ENDC

; Unrolled 3-chunk 28,672 B VRAM DMA (256x224 SCMR OBJ bitmap_obj -> $0000..$37FF)
; Entry: a8i16, X = vmap1 (0), ramnastyoff active, DB = $00/$80
dma_fullres_vram_l
	a8i16
	stx	vmaddl
	lda	#$80
	sta	vmainc
	lda	#$01
	sta	ch0params
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	lda	#(bitmapbase>>16)
	sta	ch0atbank
	a16i8
	ldy	#$01
	; Chunk 1: Q0 + Q1 ($70:7000..$AFFF = 16,384 B -> VRAM words $0000..$1FFF)
	lda	#bitmap_obj&WM
	sta	ch0addra1tl
	lda	#$4000
	sta	ch0dataddrl
	sty	mdmaen		; 8-bit $420B ONLY — preserves $420C HDMAEN!
	; Chunk 2: Q2 active ($70:B000..$C7FF = 6,144 B -> VRAM words $2000..$2BFF)
	lda	#(bitmap_obj+$4000)&WM
	sta	ch0addra1tl
	lda	#$1800
	sta	ch0dataddrl
	sty	mdmaen
	; Chunk 3: Q3 active ($70:D000..$E7FF = 6,144 B -> VRAM words $2C00..$37FF)
	lda	#(bitmap_obj+$6000)&WM
	sta	ch0addra1tl
	lda	#$1800
	sta	ch0dataddrl
	sty	mdmaen
	a8i16
	rtl

; Populate 32x28 BG1 tilemap at vsc_base1_full ($4800), zero rows 28..31 & bg2offsets_full, write blank tile #896
setcharmap_fullres_l
	a8
	phb
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	lda	#$80
	sta	vmainc
	ai16
	lda	#vsc_base1_full
	sta	vmaddl
	; Rows 0..15: left 16 cols = 0..255, right 16 cols = 256..511
	lda	#(1024*pal3d)
	ldy	#16
.scfr_top
	ldx	#16
.scfr_tl
	sta	vmdatal
	inc	a
	dex
	bne	.scfr_tl
	clc
	adc	#240
	ldx	#16
.scfr_tr
	sta	vmdatal
	inc	a
	dex
	bne	.scfr_tr
	sec
	sbc	#256
	dey
	bne	.scfr_top
	; Rows 16..27: left 16 cols = 512..703, right 16 cols = 704..895
	lda	#(1024*pal3d)+512
	ldy	#12
.scfr_bot
	ldx	#16
.scfr_bl
	sta	vmdatal
	inc	a
	dex
	bne	.scfr_bl
	clc
	adc	#176
	ldx	#16
.scfr_br
	sta	vmdatal
	inc	a
	dex
	bne	.scfr_br
	sec
	sbc	#192
	dey
	bne	.scfr_bot
	; Zero unused rows 28..30 (96 words, including bg2offsets_full at $4B80)
	lda	#0
	ldx	#96
.scfr_z
	sta	vmdatal
	dex
	bne	.scfr_z
	; Row 31 ($4BE0..$4BFF, visible on Y=0 due to BG1VOFS=-1): point to all-zero transparent tile #897
	lda	#(1024*pal3d)+897
	ldx	#32
.scfr_r31
	sta	vmdatal
	dex
	bne	.scfr_r31
	; Blank solid tile #896 at VRAM word $3800 + transparent tile #897 at $3810
	ldx	#((fullNum_col*fullNum_row)*16)+vchr_base1
	stx	vmaddl
	ldx	#-1
	ldy	#16
.scfr_blk
	stx	vmdatal
	dey
	bne	.scfr_blk
	ldx	#0
	ldy	#16
.scfr_trn
	stx	vmdatal
	dey
	bne	.scfr_trn
	plb
	a8
	rtl

setnoclash_fullres_l
	php
	a8
	lda.l	w_fullres
	beq	.snc_192
	lda	#113
	sta.l	xinidisp1-1
	lda	#62
	sta.l	xinidisp2-1
	lda	#49
	sta.l	xinidisp1a-1
	plp
	rtl
.snc_192
	IFNE	EXTENDED_BLANK_188
	lda	#93
	sta.l	xinidisp1-1
	lda	#45
	sta.l	xinidisp2-1
	lda	#48
	sta.l	xinidisp1a-1
	ELSEIF
	lda	#95
	sta.l	xinidisp1-1
	lda	#45
	sta.l	xinidisp2-1
	lda	#50
	sta.l	xinidisp1a-1
	ENDC
	plp
	rtl

gameclipwindow_fullres_l
	php
	phb
	a8
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	lda.l	w_fullres
	beq	.gcw_192
	a16
	stz	clx1
	stz	cly1
	lda	#0
	sta.l	m_xleft
	sta.l	m_ytop
	lda	#fullNum_col*8-1
	sta	clx2
	sta.l	m_xright
	lda	#fullNum_row*8-1
	sta	cly2
	sta.l	m_ybot
	lda	#fullNum_col*4
	sta	vanishx
	sta.l	m_vanishx
	lda	#fullNum_row*4
	sta	vanishy
	sta.l	m_vanishy
	plb
	plp
	rtl
.gcw_192
	a16
	stz	clx1
	stz	cly1
	lda	#0
	sta.l	m_xleft
	sta.l	m_ytop
	lda	#gamenum_col*8-1
	sta	clx2
	sta.l	m_xright
	lda	#gamenum_row*8-1
	sta	cly2
	sta.l	m_ybot
	lda	#gamenum_col*4
	sta	vanishx
	sta.l	m_vanishx
	lda	#gamenum_row*4
	sta	vanishy
	sta.l	m_vanishy
	plb
	plp
	rtl

initgame_fullres_l
	php
	phb
	a8i16
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	; Zero VRAM $2C00..$2FFF to erase initgame's earlier 192px blank-tile fill in Q3
	lda	#$80
	sta	vmainc
	ai16
	lda	#vsc_base1
	sta	vmaddl
	lda	#0
	ldx	#1024
.igfr_z2c
	sta	vmdatal
	dex
	bne	.igfr_z2c
	; Single-buffered 256x224 OBJ layout
	stz	vmap1
	stz	vmap2
	lda	#bitmap_obj
	sta	drawmap
	sta	showmap
	lda	#gameVW_Pos_full
	sta	vtimel
	a8
	lda	#(bitmap_obj>>10)
	sta.l	m_scbr
	lda	#(vchr_physback>>12)<<4
	sta	bg12nba
	lda	#(vsc_base1_full>>8)
	sta	bg1sc
	lda	#(bg2offsets_full>>8)
	sta	bg3sc
	; BG1VOFS = -1 ($FFFF) maps visible V=1..224 1:1 onto BG1 bitmap rows 0..223 (no row 28 leak)
	lda	#$ff
	sta	bg1vofs
	sta	bg1vofs
	; Point Ch1 INIDISP HDMA to xinidisp1-1 (224 visible scanlines)
	ldx	#(xinidisp1-1)&WM
	stx	ch1addra1tl
	jsl	setnoclash_fullres_l
	; Point Ch3 WH0WH1 HDMA to 224-line RAM tables in Bank $7F
	ldx	#fr_wh0wh1_1&WM
	stx	ch3addra1tl
	stx	hdmacirclebuf1
	ldx	#fr_wh0wh1_2&WM
	stx	hdmacirclebuf2
	lda	#(fr_wh0wh1_1>>16)
	sta	ch3atbank
	stz	whichcircle
	phb
	pha
	plb
	ldx	#0
	ldy	#225
.igfr_wh
	lda	#1
	sta.w	fr_wh0wh1_1,x
	sta.w	fr_wh0wh1_2,x
	lda	#0
	sta.w	fr_wh0wh1_1+1,x
	sta.w	fr_wh0wh1_2+1,x
	lda	#$ff
	sta.w	fr_wh0wh1_1+2,x
	sta.w	fr_wh0wh1_2+2,x
	inx
	inx
	inx
	dey
	bne	.igfr_wh
	lda	#0
	sta.w	fr_wh0wh1_1,x
	sta.w	fr_wh0wh1_2,x
	plb
	jsl	gameclipwindow_fullres_l
	a8i16
	lda	#1
	sta.l	m_clrbitmaps
	lda	#mclrfull>>16
	ldx	#mclrfull&WM
	jsl	runmario_l
	lda	#0
	sta.l	m_clrhalf2_done
	plb
	plp
	rtl

restore_192_fullres_l
	php
	sei
	phb
	a8i16
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	IFNE	ZOOM_FOCAL_SCALE
	a16
	lda	#ztab>>16
	sta.l	m_ztabbank
	ELSEIF
	a16
	ENDC
	lda.l	w_fullres
	lbeq	.r192_done
	lda	#0
	sta.l	w_fullres
	sta.l	m_fullres
	sta.l	m_clrhalf2_done
	a8
	IFNE	INTERP_60FPS
	sta.l	interp_valid
	sta.l	interp_prev_frames
	ENDC
	lda	#gamemdm
	sta	mario_draw_mode
	sta.l	m_scmr
	stz	bg1vofs
	stz	bg1vofs
	stz	bg1hofs
	stz	bg1hofs
	a16
	lda	#vchr_base1
	sta	vmap1
	lda	#vchr_base2
	sta	vmap2
	lda	#bitmap1
	sta	drawmap
	IFNE	SRAM_DB
	sta.l	m_drawmap
	lda	#bitmap2
	sta	showmap
	ELSEIF
	sta	showmap
	ENDC
	lda	#gameVW_Pos_192
	sta	vtimel
	a8
	lda	#(bitmap1>>10)
	sta.l	m_scbr
	lda	#(vchr_physback>>12)<<4
	sta	bg12nba
	lda	#(vsc_base1>>8)
	sta	bg1sc
	lda	#(bg2offsets>>8)
	sta	bg3sc
	ldx	#xhdma_inidisp&WM
	stx	ch1addra1tl
	lda	#xhdma_inidisp>>16
	sta	ch1atbank
	IFNE	UNIFIED_BUILD
	jsl	setnoclash_unified_l
	ELSEIF
	jsl	setnoclash_fullres_l
	ENDC
	ldx	#xhdma_wh0wh1_1&WM
	stx	ch3addra1tl
	stx	hdmacirclebuf1
	ldx	#xhdma_wh0wh1_2&WM
	stx	hdmacirclebuf2
	lda	#xhdma_wh0wh1_1>>16
	sta	ch3atbank
	stz	whichcircle
	IFNE	UNIFIED_BUILD
	jsl	gameclipwindow_unified_l
	ELSEIF
	jsl	gameclipwindow_fullres_l
	ENDC
	a8i16
	lda	#$80
	sta	vmainc
	ai16
	lda	#vsc_base1
	sta	vmaddl
	lda	#gamenum_col*gamenum_row+1
	ldx	#1024
.r192_clr
	sta	vmdatal
	dex
	bne	.r192_clr
	ldx	#((gamenum_col*gamenum_row)*16)+vchr_base1
	stx	vmaddl
	ldx	#-1
	ldy	#16
.r192_b1
	stx	vmdatal
	dey
	bne	.r192_b1
	ldx	#((gamenum_col*gamenum_row)*16)+vchr_base2
	stx	vmaddl
	ldx	#-1
	ldy	#16
.r192_b2
	stx	vmdatal
	dey
	bne	.r192_b2
	IFNE	SRAM_DB
	ai16
	lda	#bitmap2
	sta.l	m_drawmap
	a8
	lda	#mclrfull_db>>16
	ldx	#mclrfull_db&WM
	jsl	runmario_l
	ai16
	lda	#bitmap1
	sta.l	m_drawmap
	a8
	ENDC
	jsl	clronehalf_l
	jsl	clrotherhalf_l
.r192_done
	plb
	plp
	rtl

copywh0wh1_fullres_l
	a8i16
	phb
	lda	#(fr_wh0wh1_1>>16)
	pha
	plb
	ldx	#223*2
	ldy	#223*3
	lda.l	whichcircle
	beq	.cfr_lp2
.cfr_lp1
	lda.l	m_circlebuf,x
	sta.w	fr_wh0wh1_1+5,y
	lda.l	m_circlebuf2,x
	sta.w	fr_wh0wh1_1+4,y
	dey
	dey
	dey
	dex
	dex
	bpl	.cfr_lp1
	plb
	rtl
.cfr_lp2
	lda.l	m_circlebuf,x
	sta.w	fr_wh0wh1_2+5,y
	lda.l	m_circlebuf2,x
	sta.w	fr_wh0wh1_2+4,y
	dey
	dey
	dey
	dex
	dex
	bpl	.cfr_lp2
	plb
	rtl

; DMA Mode 2 OPT entries to bg2offsets_full+32 ($4BA0) and sync column 0 ($2110 BG2VOFS)
dmabg2voffsets_fullres_l
	php
	phb
	a8i16
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	lda	#$80
	sta	vmainc
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	ldx	#bg2voffsbak
	stx	ch0addra1tl
	stz	ch0atbank
	ldx	#(bg2offsets_full+32)&WM
	stx	vmaddl
	ldx	#64
	stx	ch0dataddrl
	lda	#1
	sta	ch0params
	sta	mdmaen
	; Sync Mode 2 leftmost column 0 ($2110 BG2VOFS) with linearly extrapolated OPT col 1..2
	lda	dovofs
	beq	.db2f_done
	lda	bg2vofsoverride
	bne	.db2f_done
	a16
	lda.w	bg2voffsbak
	asl	a
	sec
	sbc.w	bg2voffsbak+2
	and	#$03ff
	tax
	a8
	; Guard shared PPU1 bgofs_latch against Ch2 BG2HOFS HDMA window (H=235..315)
	; Skip H-counter wait when already inside VBlank (H-blank HDMA does not run).
	lda	hvbjoyr
	bmi	.db2f_hsafe
	lda	stat78r
.db2f_wh
	a8
	lda	slhvr
	lda	ophctr
	xba
	lda	ophctr
	xba
	a16
	and	#%111111111
	cmp	#235
	bcc	.db2f_hsafe
	cmp	#315
	bcc	.db2f_wh
.db2f_hsafe
	txa
	a8
	sta	bg2vofs
	xba
	sta	bg2vofs
.db2f_done
	plb
	plp
	rtl

	IFNE	ZOOM_FOCAL_SCALE
projectlog_zoom_l
	php
	phb
	a8
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	IFNE	UNIFIED_BUILD
	lda.l	opt_zoom
	beq	.pz_chk_ws
	lda.l	w_fullres
	ora.l	hr_wide_active
	beq	.pz_chk_ws
	ELSEIF
	lda.l	w_fullres
	beq	.pz_done
	ENDC
	ai16
	phx
	lda	xs
	sec
	sbc	vanishx
	jsr	.pz_axis
	clc
	adc	vanishx
	sta	xs
	lda	ys
	sec
	sbc	vanishy
	jsr	.pz_axis
	clc
	adc	vanishy
	sta	ys
	plx
	IFNE	UNIFIED_BUILD
	a8
.pz_chk_ws
	lda.l	opt_widescreen
	beq	.pz_done
	ai16
	phx
	lda	xs
	sec
	sbc	vanishx
	pha				; 1,s = dx
	IFEQ	WS_SCALE_NUM-12
	cmp	#$8000
	ror	a
	cmp	#$8000
	ror	a
	ENDC
	IFEQ	WS_SCALE_NUM-14
	REPT	3
	cmp	#$8000
	ror	a
	ENDR
	ENDC
	IFEQ	WS_SCALE_NUM-15
	REPT	4
	cmp	#$8000
	ror	a
	ENDR
	ENDC
	IFEQ	WS_SCALE_NUM-10
	cmp	#$8000
	ror	a
	cmp	#$8000
	ror	a
	pha				; dx >> 2
	cmp	#$8000
	ror	a			; dx >> 3
	clc
	adc	1,s
	plx
	ENDC
	IFEQ	WS_SCALE_NUM-11
	cmp	#$8000
	ror	a
	cmp	#$8000
	ror	a
	pha				; dx >> 2
	cmp	#$8000
	ror	a
	cmp	#$8000
	ror	a			; dx >> 4
	clc
	adc	1,s
	plx
	ENDC
	IFEQ	WS_SCALE_NUM-13
	REPT	3
	cmp	#$8000
	ror	a
	ENDR
	pha				; dx >> 3
	cmp	#$8000
	ror	a			; dx >> 4
	clc
	adc	1,s
	plx
	ENDC
	eor	#$ffff
	inc	a
	clc
	adc	1,s
	plx
	clc
	adc	vanishx
	sta	xs
	plx
	ENDC
.pz_done
	plb
	plp
	rtl

; Compute A = A + (A * ZOOM_DELTA_HALF) >> 7 (exact for ANY even ZOOM_FOCAL in 256..382)
.pz_axis
	IFEQ	ZOOM_DELTA_HALF
	rts
	ELSEIF
	pha				; 1,s = dx (later 3,s)
	clc
	adc	#500
	cmp	#1000
	bcs	.pz_skip
	lda	#0
	pha				; 1,s = acc, 3,s = dx
	lda	3,s			; *1
	IFNE	ZOOM_DELTA_HALF&1
	clc
	adc	1,s
	sta	1,s
	lda	3,s
	ENDC
	asl	a			; *2
	IFNE	ZOOM_DELTA_HALF&2
	pha
	clc
	adc	3,s
	sta	3,s
	pla
	ENDC
	asl	a			; *4
	IFNE	ZOOM_DELTA_HALF&4
	pha
	clc
	adc	3,s
	sta	3,s
	pla
	ENDC
	asl	a			; *8
	IFNE	ZOOM_DELTA_HALF&8
	pha
	clc
	adc	3,s
	sta	3,s
	pla
	ENDC
	asl	a			; *16
	IFNE	ZOOM_DELTA_HALF&16
	pha
	clc
	adc	3,s
	sta	3,s
	pla
	ENDC
	asl	a			; *32
	IFNE	ZOOM_DELTA_HALF&32
	pha
	clc
	adc	3,s
	sta	3,s
	pla
	ENDC
	pla				; A = dx * ZOOM_DELTA_HALF
	REPT	7
	cmp	#$8000
	ror	a
	ENDR
	clc
	adc	1,s			; + dx
	plx
	rts
.pz_skip
	pla
	rts
	ENDC
	ENDC
	ENDC

	IFNE	MODE3_256X224_8BPP
	public	dma_m3_vram_l,initgame_m3_l,setcharmap_m3_l
	public	restore_192_m3_l,gameclipwindow_m3_l
	public	m4_dma_bg2_l,dmabg2voffsets_m4_l
	public	m3_sync_cgram_l,m3_sync_and_dma_cgram_l
	public	m3_oam_cgram_dma_l
	IFNE	ZOOM_FOCAL_SCALE
	public	projectlog_zoom_l
	ENDC

; Single contiguous 49,152 B ($C000) VRAM DMA: $70:4000..$FFFF -> VRAM word $0000..$5FFF
; Entry: a8i16, X = vmap1 (0), ramnastyoff active, DB = $00/$80
dma_m3_vram_l
	a8i16
	stx	vmaddl
	lda	#$80
	sta	vmainc
	lda	#$01
	sta	ch0params
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	lda	#(bitmapbase>>16)
	sta	ch0atbank
	a16i8
	ldy	#$01
	lda	#bitmap_m3&WM
	sta	ch0addra1tl
	lda	#m3BMPSZ		; $C000 = 49,152 bytes
	sta	ch0dataddrl
	sty	mdmaen			; 8-bit $420B ONLY — preserves $420C HDMAEN!
	a8i16
	rtl

; Populate 32x24 column-major BG1 tilemap at vsc_m3_bg1 ($6000 word = $C000 byte)
; Rows 0..1 & 26..31 = blank (letterboxed by xhdma_inidisp); rows 2..25 = tiles 0..767
setcharmap_m3_l
	a8
	phb
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	lda	#$80
	sta	vmainc
	ai16
	lda	#vsc_m3_bg1
	sta	vmaddl
	; Rows 0..1 (64 words): zero
	lda	#0
	ldx	#64
.scm3_top
	sta	vmdatal
	dex
	bne	.scm3_top
	; Rows 2..25 (24 rows x 32 cols): column-major tile = col * 24 + row
	lda	#0
	ldy	#m3Num_row
.scm3_row
	ldx	#m3Num_col
.scm3_col
	sta	vmdatal
	clc
	adc	#m3Num_row
	dex
	bne	.scm3_col
	sec
	sbc	#m3Num_col*m3Num_row-1
	dey
	bne	.scm3_row
	; Rows 26..31 (192 words): zero
	lda	#0
	ldx	#192
.scm3_bot
	sta	vmdatal
	dex
	bne	.scm3_bot
	plb
	a8
	rtl

; Clip window for Mode 3 256x192 (w_mode3=1) or native 224x192 (w_mode3=0)
gameclipwindow_m3_l
	php
	phb
	a8
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	lda.l	w_mode3
	beq	.gcwm3_192
	a16
	stz	clx1
	stz	cly1
	lda	#0
	sta.l	m_xleft
	sta.l	m_ytop
	lda	#m3Num_col*8-1
	sta	clx2
	sta.l	m_xright
	lda	#m3Num_row*8-1
	sta	cly2
	sta.l	m_ybot
	lda	#m3Num_col*4
	sta	vanishx
	sta.l	m_vanishx
	lda	#m3Num_row*4
	sta	vanishy
	sta.l	m_vanishy
	plb
	plp
	rtl
.gcwm3_192
	a16
	stz	clx1
	stz	cly1
	lda	#0
	sta.l	m_xleft
	sta.l	m_ytop
	lda	#gamenum_col*8-1
	sta	clx2
	sta.l	m_xright
	lda	#gamenum_row*8-1
	sta	cly2
	sta.l	m_ybot
	lda	#gamenum_col*4
	sta	vanishx
	sta.l	m_vanishx
	lda	#gamenum_row*4
	sta	vanishy
	sta.l	m_vanishy
	plb
	plp
	rtl

; Initialize Mode 4 256x192 8bpp PPU registers, CGRAM shadow, and 48KB framebuffer
initgame_m3_l
	php
	phb
	a8i16
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	ai16
	stz	vmap1
	stz	vmap2
	lda	#bitmap_m3
	sta	drawmap
	sta	showmap
	lda	#$ffff
	sta.l	m3_mood_idx
	lda	#BG4_ID_DEMO_2B
	sta.l	m4_bg2_id
	a8
	lda	#$6b			; default 64x64 @ $D000 until first m4_dma_bg2_l
	sta.l	m4_bg2sc
	lda	#(bitmap_m3>>10)	; $10 -> $70:4000
	sta.l	m_scbr
	lda	#$04			; Mode 4: BG1 8bpp, BG2 2bpp, BG3 V-OPT!
	sta	bgmode
	lda	#$60			; BG1=$0000, BG2=$C000 (2bpp tiles 128.. at $C800!)
	sta	bg12nba
	lda	#(vsc_m3_bg1>>8)	; $60 ($C000, 32x32)
	sta	bg1sc
	sta	bg3sc			; BG3 OPT map shares $C000; row 28 = $C700 (word $6380)
	stz	bg3hofs
	stz	bg3hofs
	lda	#224
	sta	bg3vofs
	stz	bg3vofs
	lda	#$6b
	sta	bg2sc
	lda	#$03			; OBSEL base=$C000, Table 1=$E000 -> tiles $80..$FF=$F000..$FFFF
	sta	objsel
	lda	#$13			; TM = BG1 | BG2 | OBJ
	sta	tm
	stz	ts
	stz	cgswsel			; Direct Color OFF (indexed 256-color CGRAM)

	; Clear initial BG2 2bpp palette backup (m4_dma_bg2_l fills on first set_bg)
	a16
	lda	#0
	ldx	#0
.igm3_clrpal
	sta.l	m4_bg2_pal_bak,x
	sta.l	m3_cgram,x
	inx
	inx
	cpx	#64
	bne	.igm3_clrpal

	; Copy static OAM palettes: col0 -> m3_cgram+$100 ($80..$8F), col2 -> m3_cgram+$120 ($90..$9F)
	; Note: col4 (Space crosshair) maps to OAM pal 7 ($F0..$FF, $F1=RGB5(0,31,0)) for 50% hardware translucency!
	ldx	#0
.igm3_oam
	lda.l	spritepal+$00,x
	sta.l	m3_cgram+$100,x
	lda.l	spritepal+$40,x
	sta.l	m3_cgram+$120,x
	inx
	inx
	cpx	#32
	bne	.igm3_oam
	a8

	jsl	m3_sync_and_dma_cgram_l
	jsl	gameclipwindow_m3_l

	a8i16
	lda	#1
	sta.l	m_clrbitmaps
	lda	#mclrfull>>16
	ldx	#mclrfull&WM
	jsl	runmario_l
	lda	#0
	sta.l	m_clrhalf2_done
	plb
	plp
	rtl

; Cleanly exit Mode 3 8bpp back to native 224x192 Mode 1/2 (menus, title, map, game over)
restore_192_m3_l
	php
	sei
	phb
	a8i16
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	IFNE	ZOOM_FOCAL_SCALE
	a16
	lda	#ztab>>16
	sta.l	m_ztabbank
	ELSEIF
	a16
	ENDC
	lda.l	w_mode3
	lbeq	.rm3_done
	lda	#0
	sta.l	w_mode3
	sta.l	m_mode3
	sta.l	m_clrhalf2_done
	a8
	IFNE	INTERP_60FPS
	sta.l	interp_valid
	sta.l	interp_prev_frames
	ENDC
	lda	#gamemdm
	sta	mario_draw_mode
	sta.l	m_scmr
	lda	#2
	sta	bgmode
	stz	bg1vofs
	stz	bg1vofs
	stz	bg1hofs
	stz	bg1hofs
	a16
	lda	#vchr_base1
	sta	vmap1
	lda	#vchr_base2
	sta	vmap2
	lda	#bitmap1
	sta	drawmap
	sta	showmap
	a8
	lda	#(bitmap1>>10)
	sta.l	m_scbr
	lda	#(vchr_physback>>12)<<4
	sta	bg12nba
	lda	#(vsc_base1>>8)
	sta	bg1sc
	lda	#(vsc_base2>>8)+3
	sta	bg2sc
	lda	#3
	sta	objsel
	jsl	gameclipwindow_m3_l
	a8i16
	lda	#$80
	sta	vmainc
	ai16
	lda	#vsc_base1
	sta	vmaddl
	lda	#gamenum_col*gamenum_row+1
	ldx	#1024
.rm3_clr
	sta	vmdatal
	dex
	bne	.rm3_clr
	ldx	#((gamenum_col*gamenum_row)*16)+vchr_base1
	stx	vmaddl
	ldx	#-1
	ldy	#16
.rm3_b1
	stx	vmdatal
	dey
	bne	.rm3_b1
	ldx	#((gamenum_col*gamenum_row)*16)+vchr_base2
	stx	vmaddl
	ldx	#-1
	ldy	#16
.rm3_b2
	stx	vmdatal
	dey
	bne	.rm3_b2
	jsl	clronehalf_l
	jsl	clrotherhalf_l
.rm3_done
	plb
	plp
	rtl

; Load pre-converted Mode 4 2bpp BG2 (full native 64x64 / 64x32 / 32x64 map + 2bpp CHR + 64B PAL)
; Entry: a8i16, ramnastyoff active, DB = $00/$80.
m4_dma_bg2_l
	php
	ai16
	lda.l	m4_bg2_id
	and	#$001f
	asl	a
	asl	a
	asl	a
	asl	a			; * 16 bytes per bg4_table entry
	tax
	; 1. DMA 2bpp CHR -> VRAM vchr_m4_bg2 ($6400 word = $C800 byte, tiles 128..)
	a8
	lda	#$80
	sta	vmainc
	lda	#$01
	sta	ch0params
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	a16
	lda	#vchr_m4_bg2
	sta	vmaddl
	lda.l	bg4_table+0,x
	sta	ch0addra1tl
	lda.l	bg4_table+3,x
	sta	ch0dataddrl
	a8
	lda.l	bg4_table+2,x
	sta	ch0atbank
	lda	#$01
	sta	mdmaen
	; 2. DMA full SCR (4 KB or 8 KB) -> VRAM $7000 ($E000) or $6800 ($D000)
	a16
	lda.l	bg4_table+13,x
	sta	vmaddl
	lda.l	bg4_table+5,x
	sta	ch0addra1tl
	lda.l	bg4_table+8,x
	sta	ch0dataddrl
	a8
	lda.l	bg4_table+7,x
	sta	ch0atbank
	lda	#$01
	sta	mdmaen
	; 3. Set exact BG2SC ($6B=64x64, $71=64x32, $72=32x64) & reinforce Mode 4 BG3 OPT pointer
	lda.l	bg4_table+15,x
	sta	bg2sc
	sta.l	m4_bg2sc
	lda	#(vsc_m3_bg1>>8)
	sta	bg3sc
	stz	bg3hofs
	stz	bg3hofs
	lda	#224
	sta	bg3vofs
	stz	bg3vofs
	; 4. Copy 64 B 2bpp PAL -> m4_bg2_pal_bak[0..63] & m3_cgram[0..63]
	phb
	a16
	lda.l	bg4_table+10,x
	tay				; Y = src offset in pal ROM bank
	a8
	lda.l	bg4_table+12,x
	pha
	plb				; DB = pal ROM bank
	a16
	ldx	#0
.m4db_pal
	lda.w	0,y
	sta.l	m4_bg2_pal_bak,x
	sta.l	m3_cgram,x
	iny
	iny
	inx
	inx
	cpx	#64
	bne	.m4db_pal
	lda	#$ffff
	sta.l	m3_mood_idx		; force OKLCH mood re-eval on stage change
	a8
	plb
	jsl	m3_sync_and_dma_cgram_l
	plp
	rtl

; DMA Mode 4 V-OPT table (32 words: bit15=V-offset | bit14=BG2 | vofs) -> bg2offsets_m4 ($6380)
; When dovofs=0 (tunnels/bosses), writes 32 zeros so Mode 4 ignores OPT and obeys Ch4 BG2VOFS HDMA!
dmabg2voffsets_m4_l
	php
	phb
	a8i16
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	; Always reinforce Mode 4 OPT map/scroll (row 28 @ $6380)
	lda	#(vsc_m3_bg1>>8)
	sta	bg3sc
	stz	bg3hofs
	stz	bg3hofs
	lda	#224
	sta	bg3vofs
	stz	bg3vofs

	lda	dovofs
	beq	.db4_zero
	lda	bg2vofsoverride
	bne	.db4_zero
	a16
	ldx	#0
.db4_fill
	lda.w	bg2voffsbak,x
	ora	#$c000			; bit 15 = Mode 4 V-offset, bit 14 = BG2 enable!
	sta.l	m4_vofs_buf,x
	inx
	inx
	cpx	#64
	bne	.db4_fill
	bra	.db4_dma
.db4_zero
	a16
	lda	#0
	ldx	#0
.db4_zlp
	sta.l	m4_vofs_buf,x
	inx
	inx
	cpx	#64
	bne	.db4_zlp
.db4_dma
	a8
	lda	#$80
	sta	vmainc
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	ldx	#m4_vofs_buf&WM
	stx	ch0addra1tl
	lda	#(m4_vofs_buf>>16)
	sta	ch0atbank
	ldx	#bg2offsets_m4&WM
	stx	vmaddl
	ldx	#64
	stx	ch0dataddrl
	lda	#1
	sta	ch0params
	sta	mdmaen

	; Sync Mode 4 leftmost column 0 ($2110 BG2VOFS) with linearly extrapolated OPT col 1..2
	lda	dovofs
	beq	.db4_done
	lda	bg2vofsoverride
	bne	.db4_done
	a16
	lda.w	bg2voffsbak
	asl	a
	sec
	sbc.w	bg2voffsbak+2
	and	#$03ff
	tax
	a8
	lda	hvbjoyr
	bmi	.db4_hsafe
	lda	stat78r
.db4_wh
	a8
	lda	slhvr
	lda	ophctr
	xba
	lda	ophctr
	xba
	a16
	and	#%111111111
	cmp	#235
	bcc	.db4_hsafe
	cmp	#315
	bcc	.db4_wh
.db4_hsafe
	txa
	a8
	sta	bg2vofs
	xba
	sta	bg2vofs
.db4_done
	plb
	plp
	rtl

; Sync m3_cgram (Mode 4 2bpp BG2 pal, live pal3d at $70..$7F, and 175-color OKLCH 3D ramps)
; Entry: a8i16, RAN=0. Exit: a8i16, DB preserved.
m3_sync_cgram_l
	php
	phb
	a8i16
	lda	#(m3_cgram>>16)
	pha
	plb				; DB = $7F (direct indexed access to m3_cgram & m4_bg2_pal_bak!)

	; 1. Restore Mode 4 2bpp BG2 palette ($00..$1F = 64 B) cleanly every frame (recovers after flashes)
	a16
	ldx	#0
.m3sc_bg2
	lda.w	m4_bg2_pal_bak,x
	sta.w	m3_cgram,x
	inx
	inx
	cpx	#64
	bne	.m3sc_bg2

	; 2. Sync live pal3d (gamepalbuff -> m3_cgram + $E0 = CGRAM $70..$7F)
	ldx	#0
.m3sc_p3d
	lda.l	gamepalbuff,x
	sta.w	m3_cgram+$e0,x
	inx
	inx
	cpx	#32
	bne	.m3sc_p3d

	; 3. Auto-select stage OKLCH mood (0=Corneria, 1=Space, 2=Venom, 3=Titania, 4=Marine)
	a8
	lda.l	gamepal
	cmp	#2			; gamepal_blue
	beq	.m3sc_m_corn
	cmp	#1			; gamepal_red
	beq	.m3sc_m_ven
	a16
	lda.l	m_depthstab
	cmp	#mist&WM
	beq	.m3sc_m_tit
	cmp	#desert&WM
	beq	.m3sc_m_tit
	cmp	#marine&WM
	beq	.m3sc_m_mar
	lda	#1			; SPACE
	bra	.m3sc_m_chk
.m3sc_m_corn
	a16
	lda	#0			; CORNERIA
	bra	.m3sc_m_chk
.m3sc_m_ven
	a16
	lda	#2			; VENOM
	bra	.m3sc_m_chk
.m3sc_m_tit
	lda	#3			; TITANIA
	bra	.m3sc_m_chk
.m3sc_m_mar
	lda	#4			; MARINE
.m3sc_m_chk
	cmp.w	m3_mood_idx
	beq	.m3sc_done
	sta.w	m3_mood_idx
	asl	a
	tax
	lda.l	col8_mood_offs,x	; mood * 352
	tax
	; Copy Block A: 160 B ($20..$6F = 32 Titanium/Steel + 32 Cobalt + 16 Crimson) -> m3_cgram + $40
	ldy	#0
.m3sc_r1
	lda.l	col8_ramps,x
	sta.w	m3_cgram+$40,y
	inx
	inx
	iny
	iny
	cpy	#160
	bne	.m3sc_r1
	; Copy Block B: 192 B ($A0..$FF = Earth, DeepRed, Gold, Cyan, Violet, $F0 Shadow, $F1 Crosshair, $F2..$FF Green) -> m3_cgram + $140
	ldy	#0
.m3sc_r2
	lda.l	col8_ramps,x
	sta.w	m3_cgram+$140,y
	inx
	inx
	iny
	iny
	cpy	#192
	bne	.m3sc_r2
.m3sc_done
	a8
	plb
	plp
	rtl

; Sync m3_cgram and DMA full 512 bytes to CGRAM $00..$FF
m3_sync_and_dma_cgram_l
	php
	phb
	a8i16
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	jsl	m3_sync_cgram_l
	stz	cgadd
	lda	#(cgdata&$ff)
	sta	ch0addrb
	ldx	#m3_cgram&WM
	stx	ch0addra1tl
	lda	#(m3_cgram>>16)
	sta	ch0atbank
	ldx	#512
	stx	ch0dataddrl
	stz	ch0params
	lda	#1
	sta	mdmaen
	plb
	plp
	rtl

; OAM palette remap table: vanilla OAM pal (0..7) -> (remapped_pal << 1) | Table1_bit0
; col0(0)->0 ($01), col1/col2(1,2)->1 ($03), col4(4)->7 ($0F = translucent Space crosshair via CGADSUB=$50!)
m3_oam_pal_lut
	db	$01,$03,$03,$01,$0f,$01,$01,$01

; Full VBlank OAM (Table 1 + palette remap) & 512B CGRAM DMA for Mode 3 8bpp
; Entry: a8i16, ramnastyoff active, DB = $00/$80
m3_oam_cgram_dma_l
	a8i16
	; Copy 544 B spriteblk -> m3_oam_buf and patch attr byte (+3) on all 128 sprites
	a16
	ldx	#0
.m3o_cp
	lda	spriteblk,x
	sta.l	m3_oam_buf,x
	inx
	inx
	cpx	#544
	bne	.m3o_cp
	lda	#0			; clear high byte B=0 for safe a8i16 TAY/TAX!
	a8
	ldx	#0
.m3o_fix
	lda.l	m3_oam_buf+3,x
	tay				; save raw attr
	and	#$0e
	lsr	a			; vanilla OAM pal (0..7)
	phx
	tax
	lda.l	m3_oam_pal_lut,x	; (new_pal << 1) | 1 (Table 1!)
	plx
	pha
	tya
	and	#$f0			; preserve V-flip, H-flip, priority
	ora	1,s
	sta.l	m3_oam_buf+3,x
	pla
	inx
	inx
	inx
	inx
	cpx	#512
	bne	.m3o_fix

	; DMA 544 B m3_oam_buf -> OAM ($2104)
	stz	oamaddl
	stz	oamaddh
	stz	ch0params
	lda	#(oamdata&$ff)
	sta	ch0addrb
	ldx	#m3_oam_buf&WM
	stx	ch0addra1tl
	lda	#(m3_oam_buf>>16)
	sta	ch0atbank
	ldx	#544
	stx	ch0dataddrl
	lda	#1
	sta	mdmaen

	; Sync & DMA full 512 B m3_cgram -> CGRAM ($00..$FF)
	jsl	m3_sync_cgram_l
	; Handle tunnel flash / thunder flash cleanly into BG2 slots of m3_cgram
	lda	flashtunnelon
	beq	.m3o_nft
	lda	rand
	cmp	#((20)*255)/100
	bcs	.m3o_nft
	a16
	ldx	#0
.m3o_ft
	lda.l	redtunnel,x
	sta.l	m3_cgram,x
	inx
	inx
	cpx	#64
	bne	.m3o_ft
	a8
.m3o_nft
	lda	flashbg
	beq	.m3o_nfb
	lda	rand
	cmp	#((2)*255)/100
	bcs	.m3o_nfb
	; Flash Mode 4 2bpp BG2 palette ($00..$1F = 64 B) with lightning bright tint
	a16
	ldx	#0
.m3o_fb
	lda.l	thundercol,x
	sta.l	m3_cgram,x
	sta.l	m3_cgram+32,x
	inx
	inx
	cpx	#32
	bne	.m3o_fb
	a8
	IFNE	RUMBLE
	queue_rumble	4,4,3
	ENDC
.m3o_nfb
	stz	cgadd
	lda	#(cgdata&$ff)
	sta	ch0addrb
	ldx	#m3_cgram&WM
	stx	ch0addra1tl
	lda	#(m3_cgram>>16)
	sta	ch0atbank
	ldx	#512
	stx	ch0dataddrl
	stz	ch0params
	lda	#1
	sta	mdmaen
	jsl	dmabg2voffsets_m4_l
	rtl

	IFNE	ZOOM_FOCAL_SCALE
projectlog_zoom_l
	php
	phb
	a8
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	lda.l	w_mode3
	beq	.pzm3_done
	ai16
	phx
	lda	xs
	sec
	sbc	vanishx
	jsr	.pzm3_axis
	clc
	adc	vanishx
	sta	xs
	lda	ys
	sec
	sbc	vanishy
	jsr	.pzm3_axis
	clc
	adc	vanishy
	sta	ys
	plx
.pzm3_done
	plb
	plp
	rtl

.pzm3_axis
	pha
	clc
	adc	#1600
	cmp	#3200
	bcs	.pzm3_skip
	pla
	pha
	asl	a
	pha
	asl	a
	asl	a
	asl	a
	clc
	adc	1,s
	clc
	adc	3,s
	REPT	7
	cmp	#$8000
	ror	a
	ENDR
	clc
	adc	3,s
	plx
	plx
	rts
.pzm3_skip
	pla
	rts
	ENDC
	ENDC

	IFNE	HIRES_512X384
	public	dma_h5_field_vram_l,setcharmap_h5_l,gameclipwindow_h5_l
	public	initgame_h5_l,restore_192_h5_l,h5_dma_bg2_l
	public	h5_sync_cgram_l,h5_sync_and_dma_cgram_l,h5_oam_cgram_dma_l
	public	transfer_h5_l

; Ch 6 HDMA table ($210B BG12NBA): swap BG1 chr base $0000 ($60) -> $6000 ($63) at HBlank of V=111 (before V=112)
h5_hdma_bg12nba
	db	111,$60			; V = 1..111 (active ty = 0..11, MapY = 16..111)
	db	113,$63			; V = 112..224 (active ty = 12..23, MapY = 112..207)
	db	0

; Ch 5 HDMA table ($210E BG1VOFS) for Even Field (odd=0): MapY = (2*V + 0) + (-V) = V linearly!
h5_hdma_bg1vofs_even
	db	$80+112
_h5v	=	1
	REPT	112
	dw	(-_h5v)&$3ff
_h5v	=	_h5v+1
	ENDR
	db	$80+112
	REPT	112
	dw	(-_h5v)&$3ff
_h5v	=	_h5v+1
	ENDR
	db	0

; Ch 5 HDMA table ($210E BG1VOFS) for Odd Field (odd=1): MapY = (2*V + 1) + (-V - 1) = V linearly!
h5_hdma_bg1vofs_odd
	db	$80+112
_h5v	=	1
	REPT	112
	dw	(-_h5v-1)&$3ff
_h5v	=	_h5v+1
	ENDR
	db	$80+112
	REPT	112
	dw	(-_h5v-1)&$3ff
_h5v	=	_h5v+1
	ENDR
	db	0

; Build Ch 4 continuous 224-line BG2VOFS interlace table in $7F:h5_hdma_bg2vofs
; MapY_BG2 = (2*V + h5_field) + (bg2_eff - V - h5_field) = V + bg2_eff (full 1:1 vertical scale!)
; Entry: a8i16, DB = $00/$80. Exit: a8i16, DB = $00/$80.
h5_build_bg2vofs_hdma
	phb
	ai16
	lda	bg2scroll
	sec
	sbc.l	w_h5_bg2_ybase
	dec	a			; -1 for V=1
	sec
	sbc.l	h5_field		; -h5_field (0 Even, 1 Odd)
	and	#$00ff
	tax				; X = starting BG2VOFS value for V=1
	a8
	lda	#(h5_hdma_bg2vofs>>16)
	pha
	plb				; DB = $7F
	lda	#$80+112
	sta.w	h5_hdma_bg2vofs
	ldy	#1
	a16
	txa
.h5b2_1
	and	#$00ff
	sta.w	h5_hdma_bg2vofs,y
	dec	a
	iny
	iny
	cpy	#225
	bne	.h5b2_1
	tax
	a8
	lda	#$80+112
	sta.w	h5_hdma_bg2vofs+225
	ldy	#226
	a16
	txa
.h5b2_2
	and	#$00ff
	sta.w	h5_hdma_bg2vofs,y
	dec	a
	iny
	iny
	cpy	#450
	bne	.h5b2_2
	a8
	lda	#0
	sta.w	h5_hdma_bg2vofs+450
	plb				; restore DB = $00/$80
	ldx	#h5_hdma_bg2vofs&WM
	stx	ch4addra1tl
	lda	#(h5_hdma_bg2vofs>>16)
	sta	ch4atbank
	rts

; Pure GSU 3D rasterizer helper (no parallel_stuff / alienflags!) for Pass B & 30p Field 1
; Entry: a8i16, DB = $00/$80, m_vanishx & m_hires_pass & m_hires_yadd already set.
h5_run_gsu_pass
	a8i16
	lda	#1
	sta.l	m_clrbitmaps
	lda	#(bitmap_h5>>10)
	sta.l	m_scbr
	; 1. Clear 32 KB SCMR OBJ buffer ($70:7000..$70:EFFF)
	lda	#mclrfull>>16
	ldx	#mclrfull&WM
	sta	m_pbr
	lda	mario_draw_mode
	ora	#%00011000
	sta	m_scmr
	stx	mr15
.h5g_w1
	lda	m_sfr
	and	#$20
	bne	.h5g_w1
	lda	mario_draw_mode
	sta	m_scmr

	; 2. Draw ground dots / starfield dust if enabled
	a16
	lda	dotsflag
	sta.l	m_dotsorstars
	beq	.h5g_nodots
	jsl	mshowgrid_l
.h5g_nodots
	; 3. Rasterize m_drawlist (pure GSU pass, zero gameplay side effects)
	ai16				; mshowgrid_l can exit with i8 — MUST restore i16!
	lda	hudrot
	sta.l	m_hudrot
	lda	defaultID
	sta.l	m_defaultID
	a8i16
	lda	#mdo_3d_display>>16
	ldx	#mdo_3d_display&WM
	sta	m_pbr
	lda	mario_draw_mode
	ora	#%00011000
	sta	m_scmr
	stx	mr15
.h5g_w2
	lda	m_sfr
	and	#$20
	bne	.h5g_w2
	lda	mario_draw_mode
	sta	m_scmr
	rts

; Synchronous GSU launch helper for Mode 5 IRQ/Pass overlays (safe inside VBlank!)
; Entry: a8i16, DB = $00/$80, A = GSU bank, X = GSU start addr. Exit: a8i16.
h5_run_mario_sync
	sta	m_pbr
	lda	mario_draw_mode
	ora	#%00011000
	sta	m_scmr
	stx	mr15
.h5ms_w
	lda	m_sfr
	and	#$20
	bne	.h5ms_w
	lda	mario_draw_mode
	sta	m_scmr
	rts

; Replay active wingman comms overlays (portrait, 2x pass-clipped text, HP bar)
; on Pass B (X >= 256 text continuation) and on Field 1 / 60i Midpoint Pass A!
; Entry: a8i16, DB = $00/$80. Exit: a8i16.
h5_draw_comm_overlay
	a8i16
	lda.l	h5_comm_flags
	lbeq	.h5co_done
	lda.l	m_hires_pass
	lbne	.h5co_passb
	; --- PASS A: Portrait (bit 0) + Shadow/Text (bit 1) + Friend HP (bit 2) ---
	lda.l	h5_comm_flags
	bit	#1
	beq	.h5co_pa_txt
	a16
	lda.l	h5_comm_faceptr
	sta.l	m_faceptr
	lda	#7
	sta.l	m_bigx
	lda	#friendmugshoty
	sta.l	m_bigy
	a8
	lda	#mcopyface_h5>>16
	ldx	#mcopyface_h5&WM
	jsr	h5_run_mario_sync
.h5co_pa_txt
	lda.l	h5_comm_flags
	bit	#2
	beq	.h5co_pa_hp
	a16
	lda	#186
	sta.l	m_x1
	lda.l	h5_comm_msgy
	inc	a
	sta.l	m_y1
	lda.l	h5_comm_msgptr
	sta.l	m_txtdata
	a8
	lda	#msprintstr>>16
	ldx	#msprintstr&WM
	jsr	h5_run_mario_sync
	a16
	lda	#184
	sta.l	m_x1
	lda.l	h5_comm_msgy
	sta.l	m_y1
	lda.l	h5_comm_msgptr
	sta.l	m_txtdata
	a8
	lda	#mfprintstr>>16
	ldx	#mfprintstr&WM
	jsr	h5_run_mario_sync
.h5co_pa_hp
	lda.l	h5_comm_flags
	bit	#4
	beq	.h5co_done
	a16
	lda	#180
	sta.l	m_x1
	lda.l	h5_comm_hpy
	sta.l	m_y1
	lda.l	h5_comm_hp
	sta.l	m_z1
	a8
	lda	#mshowteammate2>>16
	ldx	#mshowteammate2&WM
	jsr	h5_run_mario_sync
.h5co_done
	rts
.h5co_passb
	; --- PASS B: Right-half continuation of Shadow/Text across X=256 (bit 1) ---
	lda.l	h5_comm_flags
	bit	#2
	beq	.h5co_done
	a16
	lda	#(186-256)&WM
	sta.l	m_x1
	lda.l	h5_comm_msgy
	inc	a
	sta.l	m_y1
	lda.l	h5_comm_msgptr
	sta.l	m_txtdata
	a8
	lda	#msprintstr>>16
	ldx	#msprintstr&WM
	jsr	h5_run_mario_sync
	a16
	lda	#(184-256)&WM
	sta.l	m_x1
	lda.l	h5_comm_msgy
	sta.l	m_y1
	lda.l	h5_comm_msgptr
	sta.l	m_txtdata
	a8
	lda	#mfprintstr>>16
	ldx	#mfprintstr&WM
	jsr	h5_run_mario_sync
	rts

; 2-Pass Mode 5 512x192 Field VRAM DMA (runs in extended VBlank with ramnastyoff active)
; Step 1: DMA Pass A (Left 256x192, 24 KB) -> VRAM $0000/$1800/$6000/$6800/$7000/$8000
; Step 2: Run Pass B (Right 256x192) synchronously into $70:7000..$70:EFFF
; Step 3: DMA Pass B (Right 256x192, 24 KB) -> VRAM $3000/$4800/$9000/$9800/$A000/$B000
; Step 4: Arm Even/Odd BG1VOFS (Ch 5) + BG2VOFS (Ch 4) + BG12NBA (Ch 6) HDMA & Mode 5 regs
dma_h5_field_vram_l
	a8i16
	lda	#$80
	sta	vmainc
	lda	#$01
	sta	ch0params
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	lda	#(bitmapbase>>16)
	sta	ch0atbank
	a16i8
	ldy	#$01
	; --- PASS A (LEFT HALF, 24 KB = 6 contiguous DMAs) ---
	; Top Left Q0 (ty=0..11): $70:7000 (6 KB) -> VRAM word $0000 ($0000 byte)
	lda	#$0000
	sta	vmaddl
	lda	#bitmap_h5&WM
	sta	ch0addra1tl
	lda	#$1800
	sta	ch0dataddrl
	sty	mdmaen
	; Top Left Q1 (ty=0..11): $70:9000 (6 KB) -> VRAM word $0C00 ($1800 byte)
	lda	#$0c00
	sta	vmaddl
	lda	#(bitmap_h5+$2000)&WM
	sta	ch0addra1tl
	lda	#$1800
	sta	ch0dataddrl
	sty	mdmaen
	; Bot Left Q0 (ty=12..15): $70:8800 (2 KB) -> VRAM word $3000 ($6000 byte)
	lda	#$3000
	sta	vmaddl
	lda	#(bitmap_h5+$1800)&WM
	sta	ch0addra1tl
	lda	#$0800
	sta	ch0dataddrl
	sty	mdmaen
	; Bot Left Q1 (ty=12..15): $70:A800 (2 KB) -> VRAM word $3400 ($6800 byte)
	lda	#$3400
	sta	vmaddl
	lda	#(bitmap_h5+$3800)&WM
	sta	ch0addra1tl
	lda	#$0800
	sta	ch0dataddrl
	sty	mdmaen
	; Bot Left Q2 (ty=16..23): $70:B000 (4 KB) -> VRAM word $3800 ($7000 byte)
	lda	#$3800
	sta	vmaddl
	lda	#(bitmap_h5+$4000)&WM
	sta	ch0addra1tl
	lda	#$1000
	sta	ch0dataddrl
	sty	mdmaen
	; Bot Left Q3 (ty=16..23): $70:D000 (4 KB) -> VRAM word $4000 ($8000 byte)
	lda	#$4000
	sta	vmaddl
	lda	#(bitmap_h5+$6000)&WM
	sta	ch0addra1tl
	lda	#$1000
	sta	ch0dataddrl
	sty	mdmaen

	; --- PASS B (RIGHT HALF): Render synchronously inside extended VBlank! ---
	ai16
	lda	#1
	sta.l	m_hires_pass
	lda	#0
	sta.l	m_vanishx
	jsr	h5_run_gsu_pass		; clears, draws dots + m_drawlist for X=256..511!
	jsr	h5_draw_comm_overlay	; right half of comms text across X=256!

	; Release GSU buses (RAN=0, RON=0) for Pass B VRAM DMA
	a8i16
	lda	mario_draw_mode
	and	#%11100111
	sta	m_scmr
	lda	#$80
	sta	vmainc
	lda	#$01
	sta	ch0params
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	lda	#(bitmapbase>>16)
	sta	ch0atbank
	a16i8
	ldy	#$01
	; --- PASS B (RIGHT HALF, 24 KB = 6 contiguous DMAs) ---
	; Top Right Q0 (ty=0..11): $70:7000 (6 KB) -> VRAM word $1800 ($3000 byte)
	lda	#$1800
	sta	vmaddl
	lda	#bitmap_h5&WM
	sta	ch0addra1tl
	lda	#$1800
	sta	ch0dataddrl
	sty	mdmaen
	; Top Right Q1 (ty=0..11): $70:9000 (6 KB) -> VRAM word $2400 ($4800 byte)
	lda	#$2400
	sta	vmaddl
	lda	#(bitmap_h5+$2000)&WM
	sta	ch0addra1tl
	lda	#$1800
	sta	ch0dataddrl
	sty	mdmaen
	; Bot Right Q0 (ty=12..15): $70:8800 (2 KB) -> VRAM word $4800 ($9000 byte)
	lda	#$4800
	sta	vmaddl
	lda	#(bitmap_h5+$1800)&WM
	sta	ch0addra1tl
	lda	#$0800
	sta	ch0dataddrl
	sty	mdmaen
	; Bot Right Q1 (ty=12..15): $70:A800 (2 KB) -> VRAM word $4C00 ($9800 byte)
	lda	#$4c00
	sta	vmaddl
	lda	#(bitmap_h5+$3800)&WM
	sta	ch0addra1tl
	lda	#$0800
	sta	ch0dataddrl
	sty	mdmaen
	; Bot Right Q2 (ty=16..23): $70:B000 (4 KB) -> VRAM word $5000 ($A000 byte)
	lda	#$5000
	sta	vmaddl
	lda	#(bitmap_h5+$4000)&WM
	sta	ch0addra1tl
	lda	#$1000
	sta	ch0dataddrl
	sty	mdmaen
	; Bot Right Q3 (ty=16..23): $70:D000 (4 KB) -> VRAM word $5800 ($B000 byte)
	lda	#$5800
	sta	vmaddl
	lda	#(bitmap_h5+$6000)&WM
	sta	ch0addra1tl
	lda	#$1000
	sta	ch0dataddrl
	sty	mdmaen

	; Restore Pass A defaults (m_hires_pass=0, m_vanishx=256)
	ai16
	lda	#0
	sta.l	m_hires_pass
	lda	#256
	sta.l	m_vanishx

	; Arm Even/Odd BG1VOFS (Ch 5), BG2VOFS (Ch 4), BG12NBA (Ch 6), and Mode 5 PPU state
	; Lock directly to live hardware STAT78 bit 7 (current VBlank field XOR 1 = upcoming field!)
	a8i16
	lda	#0
	sta.l	h5_field+1
	lda	stat78r
	bmi	.dh5_even		; Odd field just ended -> upcoming V=0 field is EVEN (0)!
	lda	#1
	sta.l	h5_field
	ldx	#h5_hdma_bg1vofs_odd&WM
	bra	.dh5_set5
.dh5_even
	lda	#0
	sta.l	h5_field
	ldx	#h5_hdma_bg1vofs_even&WM
.dh5_set5
	stx	ch5addra1tl
	lda	#(h5_hdma_bg1vofs_even>>16)
	sta	ch5atbank
	ldx	#h5_hdma_bg12nba&WM
	stx	ch6addra1tl
	lda	#(h5_hdma_bg12nba>>16)
	sta	ch6atbank
	jsr	h5_build_bg2vofs_hdma

	lda	#$60
	sta	bg12nba
	lda	#$05
	sta	bgmode
	lda	#$01
	sta	setini
	lda	#$13
	sta	tm
	lda	#$03
	sta	ts
	stz	cgswsel
	stz	cgadsub
	stz	bg1hofs
	stz	bg1hofs
	lda	#%01111110
	sta	hdmaen_gc
	sta	hdmaen
	rtl

; Populate 32x32 Mode 5 16x8 BG1 tilemap at vsc_h5_bg1 ($6000 word = $C000 byte), palette 2 ($0800)
setcharmap_h5_l
	a8
	phb
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	lda	#$80
	sta	vmainc
	ai16
	lda	#vsc_h5_bg1
	sta	vmaddl
	; Rows 0..1 (64 words): letterboxed blank
	lda	#(1024*pal3d_h5)
	ldx	#64
.sch5_topz
	sta	vmdatal
	dex
	bne	.sch5_topz

	; Rows 2..13 (ty=0..11, BG12NBA=$60):
	;   col 0..7   =   0 + ty*16 + col*2
	;   col 8..15  = 192 + ty*16 + (col-8)*2
	;   col 16..23 = 384 + ty*16 + (col-16)*2
	;   col 24..31 = 576 + ty*16 + (col-24)*2
	ldy	#0			; Y = ty*16 (0, 16, ..., 176)
.sch5_rtop
	tya
	clc
	adc	#(1024*pal3d_h5)+0
	jsr	.sch5_emit8
	tya
	clc
	adc	#(1024*pal3d_h5)+192
	jsr	.sch5_emit8
	tya
	clc
	adc	#(1024*pal3d_h5)+384
	jsr	.sch5_emit8
	tya
	clc
	adc	#(1024*pal3d_h5)+576
	jsr	.sch5_emit8
	tya
	clc
	adc	#16
	tay
	cpy	#12*16
	bne	.sch5_rtop

	; Rows 14..17 (ty=12..15, dy=0..3, BG12NBA=$63):
	;   col 0..7   =   0 + dy*16 + col*2
	;   col 8..15  =  64 + dy*16 + (col-8)*2
	;   col 16..23 = 384 + dy*16 + (col-16)*2
	;   col 24..31 = 448 + dy*16 + (col-24)*2
	ldy	#0
.sch5_rmid
	tya
	clc
	adc	#(1024*pal3d_h5)+0
	jsr	.sch5_emit8
	tya
	clc
	adc	#(1024*pal3d_h5)+64
	jsr	.sch5_emit8
	tya
	clc
	adc	#(1024*pal3d_h5)+384
	jsr	.sch5_emit8
	tya
	clc
	adc	#(1024*pal3d_h5)+448
	jsr	.sch5_emit8
	tya
	clc
	adc	#16
	tay
	cpy	#4*16
	bne	.sch5_rmid

	; Rows 18..25 (ty=16..23, dy=0..7, BG12NBA=$63):
	;   col 0..7   = 128 + dy*16 + col*2
	;   col 8..15  = 256 + dy*16 + (col-8)*2
	;   col 16..23 = 512 + dy*16 + (col-16)*2
	;   col 24..31 = 640 + dy*16 + (col-24)*2
	ldy	#0
.sch5_rbot
	tya
	clc
	adc	#(1024*pal3d_h5)+128
	jsr	.sch5_emit8
	tya
	clc
	adc	#(1024*pal3d_h5)+256
	jsr	.sch5_emit8
	tya
	clc
	adc	#(1024*pal3d_h5)+512
	jsr	.sch5_emit8
	tya
	clc
	adc	#(1024*pal3d_h5)+640
	jsr	.sch5_emit8
	tya
	clc
	adc	#16
	tay
	cpy	#8*16
	bne	.sch5_rbot

	; Rows 26..31 (192 words): letterboxed blank
	lda	#(1024*pal3d_h5)
	ldx	#192
.sch5_botz
	sta	vmdatal
	dex
	bne	.sch5_botz
	plb
	a8
	rtl

	longa
	longi
.sch5_emit8
	ldx	#8
.sch5_e8
	sta	vmdatal
	inc	a
	inc	a			; Mode 5 16x8 pairs step by +2 (tiles T, T+1)!
	dex
	bne	.sch5_e8
	rts

gameclipwindow_h5_l
	php
	phb
	a8
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	lda.l	w_hires
	beq	.gcwh5_192
	a16
	stz	clx1
	stz	cly1
	lda	#0
	sta.l	m_xleft
	sta.l	m_ytop
	lda	#255
	sta	clx2
	sta.l	m_xright
	lda	#h5Num_row*8-1
	sta	cly2
	sta.l	m_ybot
	lda	#128
	sta	vanishx			; keep CPU vanishx=128 for 256px OAM reticles!
	lda	#256
	sta.l	m_vanishx		; Pass A default: X=0..255 -> center at 256
	lda	#h5Num_row*4
	sta	vanishy
	sta.l	m_vanishy
	plb
	plp
	rtl
.gcwh5_192
	a16
	stz	clx1
	stz	cly1
	lda	#0
	sta.l	m_xleft
	sta.l	m_ytop
	lda	#gamenum_col*8-1
	sta	clx2
	sta.l	m_xright
	lda	#gamenum_row*8-1
	sta	cly2
	sta.l	m_ybot
	lda	#gamenum_col*4
	sta	vanishx
	sta.l	m_vanishx
	lda	#gamenum_row*4
	sta	vanishy
	sta.l	m_vanishy
	plb
	plp
	rtl

; Initialize Mode 5 Interlaced 512x384 PPU registers, HDMA channels, and CGRAM shadow
initgame_h5_l
	php
	phb
	a8i16
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	ai16
	stz	vmap1
	stz	vmap2
	lda	#bitmap_h5
	sta	drawmap
	sta	showmap
	lda	#0
	sta.l	h5_field
	sta.l	h5_has_pending
	sta.l	m_hires_pass
	sta.l	w_h5_bg2_ybase
	sta.l	h5_comm_flags
	lda	#BG5_ID_DEMO_2B
	sta.l	h5_bg2_id
	lda	#$4000			; Even field default: floor(y + 0.5)
	sta.l	m_hires_yadd
	a8
	lda	#(bitmap_h5>>10)	; $1C -> $70:7000
	sta.l	m_scbr
	lda	#$05			; Mode 5: BG1 4bpp 16x8, BG2 2bpp 16x8
	sta	bgmode
	lda	#$01			; Interlace ON!
	sta	setini
	lda	#$60			; BG1=$0000, BG2=$C000 (tiles 256..511 at $D000)
	sta	bg12nba
	lda	#(vsc_h5_bg1>>8)	; $60 ($C000, 32x32)
	sta	bg1sc
	lda	#(vsc_h5_bg2>>8)	; $64 ($C800, 32x32)
	sta	bg2sc
	lda	#$03			; OBSEL base=$C000, Table 1=$E000..$FFFF (8 KB)
	sta	objsel
	lda	#$13			; TM = BG1 | BG2 | OBJ
	sta	tm
	lda	#$03			; TS = BG1 | BG2 (mandatory for Mode 5 even hi-res columns!)
	sta	ts
	stz	cgswsel
	stz	cgadsub
	stz	bg1hofs
	stz	bg1hofs

	; Configure HDMA Ch 5 (BG1VOFS) and Ch 6 (BG12NBA)
	lda	#%010
	sta	ch5params
	lda	#(bg1vofs&$ff)
	sta	ch5addrb
	ldx	#h5_hdma_bg1vofs_even&WM
	stx	ch5addra1tl
	lda	#(h5_hdma_bg1vofs_even>>16)
	sta	ch5atbank
	stz	ch5databank

	lda	#$00
	sta	ch6params
	lda	#(bg12nba&$ff)
	sta	ch6addrb
	ldx	#h5_hdma_bg12nba&WM
	stx	ch6addra1tl
	lda	#(h5_hdma_bg12nba>>16)
	sta	ch6atbank
	stz	ch6databank

	jsr	h5_build_bg2vofs_hdma
	lda	#%01111110
	sta	hdmaen_gc

	; Zero BG2/BG1 CGRAM slots and copy full 256 B static OAM palettes -> h5_cgram+$100
	a16
	lda	#0
	ldx	#0
.igh5_z
	sta.l	h5_cgram,x
	inx
	inx
	cpx	#256
	bne	.igh5_z
	ldx	#0
.igh5_oam
	lda.l	spritepal,x
	sta.l	h5_cgram+$100,x
	inx
	inx
	cpx	#256
	bne	.igh5_oam
	a8

	jsl	h5_sync_and_dma_cgram_l
	jsl	gameclipwindow_h5_l

	a8i16
	lda	#1
	sta.l	m_clrbitmaps
	lda	#mclrfull>>16
	ldx	#mclrfull&WM
	jsl	runmario_l
	lda	#0
	sta.l	m_clrhalf2_done
	plb
	plp
	rtl

; Cleanly exit Mode 5 Interlaced back to native 224x192 Mode 1/2 (Title, Controls, Map, Game Over)
restore_192_h5_l
	php
	sei
	phb
	a8i16
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	a16
	lda.l	w_hires
	lbeq	.rh5_done
	lda	#0
	sta.l	w_hires
	sta.l	m_hires
	sta.l	h5_has_pending
	sta.l	h5_comm_flags
	sta.l	m_clrhalf2_done
	a8
	IFNE	INTERP_60FPS
	sta.l	interp_valid
	sta.l	interp_prev_frames
	ENDC
	stz	setini			; Interlace OFF!
	lda	#%00011110		; Disable Ch 5 & Ch 6 HDMA
	sta	hdmaen_gc
	lda	#%00000010
	sta	hdmaen
	ldx	#xhdma_bg2vofs1&WM
	stx	ch4addra1tl
	lda	#(xhdma_bg2vofs1>>16)
	sta	ch4atbank

	lda	#gamemdm
	sta	mario_draw_mode
	sta.l	m_scmr
	lda	#2
	sta	bgmode
	stz	bg1vofs
	stz	bg1vofs
	stz	bg1hofs
	stz	bg1hofs
	a16
	lda	#vchr_base1
	sta	vmap1
	lda	#vchr_base2
	sta	vmap2
	lda	#bitmap1
	sta	drawmap
	sta	showmap
	a8
	lda	#(bitmap1>>10)
	sta.l	m_scbr
	lda	#(vchr_physback>>12)<<4
	sta	bg12nba
	lda	#(vsc_base1>>8)
	sta	bg1sc
	lda	#(vsc_base2>>8)+3
	sta	bg2sc
	lda	#3
	sta	objsel
	jsl	gameclipwindow_h5_l
	a8i16
	lda	#$80
	sta	vmainc
	ldx	#((gamenum_col*gamenum_row)*16)+vchr_base1
	stx	vmaddl
	ldx	#-1
	ldy	#16
.rh5_b1
	stx	vmdatal
	dey
	bne	.rh5_b1
	ldx	#((gamenum_col*gamenum_row)*16)+vchr_base2
	stx	vmaddl
	ldx	#-1
	ldy	#16
.rh5_b2
	stx	vmdatal
	dey
	bne	.rh5_b2
	jsl	clronehalf_l
	jsl	clrotherhalf_l
.rh5_done
	plb
	plp
	rtl

; Load pre-converted Mode 5 2bpp BG2 (CHR <=4KB -> $D000, SCR 2KB -> $C800, PAL 64B -> CGRAM 0..31)
; Entry: a8i16, ramnastyoff active, DB = $00/$80.
h5_dma_bg2_l
	php
	ai16
	lda.l	h5_bg2_id
	and	#$001f
	asl	a
	asl	a
	asl	a
	asl	a			; * 16 bytes per bg5_table entry
	tax
	; 1. Store y_row_base*8 (+11)
	lda.l	bg5_table+11,x
	sta.l	w_h5_bg2_ybase
	; 2. DMA CHR -> VRAM vchr_h5_bg2 ($6800 word = $D000 byte)
	a8
	lda	#$80
	sta	vmainc
	lda	#$01
	sta	ch0params
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	a16
	lda	#vchr_h5_bg2
	sta	vmaddl
	lda.l	bg5_table+0,x
	sta	ch0addra1tl
	lda.l	bg5_table+3,x
	sta	ch0dataddrl
	a8
	lda.l	bg5_table+2,x
	sta	ch0atbank
	lda	#$01
	sta	mdmaen
	; 3. DMA SCR (2048 B) -> VRAM vsc_h5_bg2 ($6400 word = $C800 byte)
	a16
	lda	#vsc_h5_bg2
	sta	vmaddl
	lda.l	bg5_table+5,x
	sta	ch0addra1tl
	lda	#2048
	sta	ch0dataddrl
	a8
	lda.l	bg5_table+7,x
	sta	ch0atbank
	lda	#$01
	sta	mdmaen
	; 4. Copy 64 B 2bpp PAL -> h5_cgram[0..63] via WRAM DMA? Simple 65816 copy via DB=pal_bank!
	phb
	a16
	lda.l	bg5_table+8,x
	tay				; Y = src offset in pal bank
	a8
	lda.l	bg5_table+10,x
	pha
	plb				; DB = pal ROM bank
	a16
	ldx	#0
.h5db_pal
	lda.w	0,y
	sta.l	h5_cgram,x
	iny
	iny
	inx
	inx
	cpx	#64
	bne	.h5db_pal
	a8
	plb
	jsl	h5_sync_and_dma_cgram_l
	jsr	h5_build_bg2vofs_hdma
	plp
	rtl

; Sync live pal3d (gamepalbuff -> h5_cgram+64 = CGRAM 32..47, BG1 sub-palette 2!)
h5_sync_cgram_l
	php
	ai16
	ldx	#0
.h5sc_p3d
	lda.l	gamepalbuff,x
	sta.l	h5_cgram+64,x
	inx
	inx
	cpx	#32
	bne	.h5sc_p3d
	plp
	rtl

h5_sync_and_dma_cgram_l
	php
	phb
	a8i16
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	jsl	h5_sync_cgram_l
	stz	cgadd
	lda	#(cgdata&$ff)
	sta	ch0addrb
	ldx	#h5_cgram&WM
	stx	ch0addra1tl
	lda	#(h5_cgram>>16)
	sta	ch0atbank
	ldx	#512
	stx	ch0dataddrl
	stz	ch0params
	lda	#1
	sta	mdmaen
	plb
	plp
	rtl

; VBlank OAM (Table 1 bit 0 set, full 8 palettes intact!) + 512B CGRAM DMA for Mode 5
h5_oam_cgram_dma_l
	ai16
	ldx	#0
.h5o_cp
	lda	spriteblk,x
	sta.l	h5_oam_buf,x
	inx
	inx
	cpx	#544
	bne	.h5o_cp
	a8
	ldx	#0
.h5o_t1
	lda.l	h5_oam_buf+3,x
	ora	#$01			; force OAM Name Table 1 ($E000..$FFFF)!
	sta.l	h5_oam_buf+3,x
	inx
	inx
	inx
	inx
	cpx	#512
	bne	.h5o_t1

	stz	oamaddl
	stz	oamaddh
	stz	ch0params
	lda	#(oamdata&$ff)
	sta	ch0addrb
	ldx	#h5_oam_buf&WM
	stx	ch0addra1tl
	lda	#(h5_oam_buf>>16)
	sta	ch0atbank
	ldx	#544
	stx	ch0dataddrl
	lda	#1
	sta	mdmaen

	jsl	h5_sync_and_dma_cgram_l
	rtl

; ============================================================================
; Mode 5 512x384 Field-Synced Transfer Loop (supports BOTH 30p PsF & 60i!)
; ============================================================================
transfer_h5_l
	phb
	a8i16
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
.h5_w_entry
	lda	trans_flag
	bne	.h5_w_entry
	jsl	mclrfull_wait_l

	IFEQ	HIRES_INTERLACE_MODE
	; --------------------------------------------------------------------
	; OPTION A: 30p PsF (HIRES_INTERLACE_MODE = 0)
	;   Field 0 (Even, yadd=$4000): 30 Hz dostrats + BG2 + OAM + 2-pass 512x192
	;   Field 1 (Odd,  yadd=$0000): FROZEN scene (zero dostrats/BG2/OAM) + 2-pass 512x192
	; --------------------------------------------------------------------
	lda.l	h5_has_pending
	beq	.h5_30p_first

	; 1. Commit previous tick's Field 0 (Even, yadd=$4000) Pass A (+ caller overlays) -> VBlank!
	; Re-lock to hardware STAT78^HVBJOY so Field 0 ALWAYS lands on Hardware Even (zero phase drift!)
.h5_30p_sync_f0
	lda	stat78r
	eor	hvbjoyr
	bmi	.h5_30p_go_f0		; Upcoming V-IRQ is in Odd frame -> flips to Hardware Even!
	stz	framec
.h5_30p_wodd
	lda	framec
	beq	.h5_30p_wodd
.h5_30p_wvbl
	lda	hvbjoyr
	bpl	.h5_30p_wvbl
	bra	.h5_30p_sync_f0
.h5_30p_go_f0
	a16
	lda	#0
	sta.l	h5_field
	a8
	stz	transbmp1
	stz	allow_async_h2
	lda	#1
	sta	noirqbit3
	lda	#2
	sta	trans_flag
.h5_30p_wf0
	lda	trans_flag
	bne	.h5_30p_wf0

	; 2. Immediately re-render Field 1 (Odd, yadd=$0000) of EXACT SAME FROZEN SCENE!
	a16
	lda	#1
	sta.l	h5_field
	lda	#0
	sta.l	m_hires_yadd		; Odd field: floor(y)
	sta.l	m_hires_pass		; Pass A
	lda	#256
	sta.l	m_vanishx
	jsr	h5_run_gsu_pass		; Pass A of frozen Field 1 (zero dostrats/BG2/OAM!)
	jsr	h5_draw_comm_overlay	; Keep wingman portrait/text/HP solid on Odd field!

	; 3. Commit Field 1 (Odd) -> VBlank (DMA Pass A -> GSU Pass B -> DMA Pass B -> Odd HDMA)!
	a8
	stz	transbmp1
	stz	allow_async_h2
	lda	#1
	sta	noirqbit3
	lda	#2
	sta	trans_flag
.h5_30p_wf1
	lda	trans_flag
	bne	.h5_30p_wf1
	bra	.h5_30p_tick

.h5_30p_first
	; On first frame, lock onto STAT78 bit 7 parity so Field 0 displays on Even!
	lda	stat78r
	bpl	.h5_30p_sync_ok		; currently Even -> after next VBlank will be Odd; wait 1!
	bra	.h5_30p_tick
.h5_30p_sync_ok
	stz	framec
.h5_30p_w1
	lda	framec
	beq	.h5_30p_w1

.h5_30p_tick
	lda	framec
	sta	framer
	stz	framec
	stz	noirqbit3
	stz	transbmp1

	; 4. Run unmodified 30 Hz game tick (BG2 scroll + dostrats + OAM + drawlist!)
	jsr	hr_update_bg_tick
	jsr	hr_run_dostrats
	lda	bgflags
	beq	.h5_30p_nobgf
	jsl	transswap_l
	a8
	lda	#0
	sta.l	m_clrhalf2_done
.h5_30p_nobgf
	jsl	getview_l
	jsl	dosounds_l
	ai16
	jsl	showview_prep_l
	a8i16
	jsl	calcmeters_l

	jsl	mallrotzsort_start_l
	jsl	generate_collist_scan_l
	jsl	mallrotzsort_wait_l

	lda.l	m_meters
	sta	spr_meters
	lda.l	m_bossmaxhp
	sta	spr_bossmaxhp
	jsl	mclrfull_start_l
	a8
	jsl	palgoto_l
	jsl	fadepalto_l
	jsl	do_sprites_l
	jsl	generate_collist_fin_l
	jsl	mclrfull_wait_l

	; 5. Render Field 0 (Even, yadd=$4000) Pass A of new Frame N!
	ai16
	lda	#0
	sta.l	h5_field
	sta.l	m_hires_pass
	lda	#$4000			; Even field: floor(y + 0.5)
	sta.l	m_hires_yadd
	lda	#256
	sta.l	m_vanishx
	lda	dotsflag
	sta.l	m_dotsorstars
	beq	.h5_30p_skipg
	jsl	mshowgrid_l
.h5_30p_skipg
	jsl	do_3d_display_l		; Pass A + parallel_stuff + alienflags!

	a8i16
	lda	#1
	sta.l	h5_has_pending
	ldy	#1
	lda	framer
	jsr	hr_update_fps
	plb
	rtl

	ELSEIF
	; --------------------------------------------------------------------
	; OPTION B: 60i True 60 Hz Interlaced (HIRES_INTERLACE_MODE = 1, INTERP_60FPS = 1)
	;   Field 0 (Even, yadd=$4000): 60 Hz midpoint (Frame A) + 60 Hz BG2/OAM
	;   Field 1 (Odd,  yadd=$0000): Real 30 Hz tick (Frame B) + 60 Hz BG2/OAM
	; --------------------------------------------------------------------
	lda.l	h5_has_pending
	beq	.h5_60i_first

	; 1. Commit previous tick's Frame B (Odd Field 1, yadd=$0000) Pass A (+ caller overlays) -> VBlank!
	; Re-lock to hardware STAT78^HVBJOY so Frame B ALWAYS lands on Hardware Odd!
.h5_60i_sync_fb
	lda	stat78r
	eor	hvbjoyr
	bpl	.h5_60i_go_fb		; Upcoming V-IRQ is in Even frame -> flips to Hardware Odd!
	stz	framec
.h5_60i_weven
	lda	framec
	beq	.h5_60i_weven
.h5_60i_wvblb
	lda	hvbjoyr
	bpl	.h5_60i_wvblb
	bra	.h5_60i_sync_fb
.h5_60i_go_fb
	a16
	lda	#1
	sta.l	h5_field
	a8
	stz	transbmp1
	stz	allow_async_h2
	lda	#1
	sta	noirqbit3
	lda	#2
	sta	trans_flag
.h5_60i_wfb
	lda	trans_flag
	bne	.h5_60i_wfb
	bra	.h5_60i_tick

.h5_60i_first
	lda	stat78r
	bmi	.h5_60i_tick		; Odd displaying -> next VBlank starts Even (Field 0)!
	stz	framec
.h5_60i_w1
	lda	framec
	beq	.h5_60i_w1

.h5_60i_tick
	lda	framec
	sta	framer
	stz	framec
	stz	noirqbit3
	stz	transbmp1

	; 2. Run 30 Hz logic tick (Frame B) and snapshot UNROTATED drawlist for 60 Hz midpoint!
	jsr	hr_run_dostrats
	lda	bgflags
	beq	.h5_60i_nobgf
	jsl	transswap_l
	a8
	lda	#0
	sta.l	m_clrhalf2_done
	sta.l	interp_valid
.h5_60i_nobgf
	jsl	getview_l
	ai16
	jsl	showview_prep_l
	a8i16
	jsl	calcmeters_l
	lda.l	m_meters
	sta	spr_meters
	lda.l	m_bossmaxhp
	sta	spr_bossmaxhp
	jsl	calcbgscroll_l
	a8i16
	lda	#1
	sta.l	interp_last_fc
	jsl	interp_snapshot_cur_l
	jsl	interp_check_eligible_l
	lda.l	interp_can_mid
	lbeq	.h5_60i_nomid

	; 3. Build, rotate, Z-sort & render Frame A (60 Hz Midpoint) on Even Field 0 (yadd = $4000)!
	lda	#1
	sta.l	interp_midframe
	jsl	interp_build_midpoint_l
	a8i16
	jsl	do_hpositions_l
	jsl	dmahpos_l
	jsl	mallrotzsort_start_l
	a8
	jsl	dosounds_l
	jsl	mallrotzsort_wait_l
	a8i16
	jsl	palgoto_l
	jsl	fadepalto_l
	jsl	do_sprites_l
	ai16
	lda	#0
	sta.l	h5_field
	sta.l	m_hires_pass
	lda	#$4000			; Even field: floor(y + 0.5)
	sta.l	m_hires_yadd
	lda	#256
	sta.l	m_vanishx
	jsr	h5_run_gsu_pass		; Pass A of 60 Hz midpoint Frame A!
	jsr	h5_draw_comm_overlay	; Keep wingman comms solid on 60i Even field too!

	; Commit Frame A (Even Field 0, yadd=$4000) -> VBlank (lock to Hardware Even!)
	a8
.h5_60i_sync_fa
	lda	stat78r
	eor	hvbjoyr
	bmi	.h5_60i_go_fa		; Upcoming V-IRQ is in Odd frame -> flips to Hardware Even!
	stz	framec
.h5_60i_wodd
	lda	framec
	beq	.h5_60i_wodd
.h5_60i_wvbla
	lda	hvbjoyr
	bpl	.h5_60i_wvbla
	bra	.h5_60i_sync_fa
.h5_60i_go_fa
	stz	transbmp1
	stz	allow_async_h2
	lda	#1
	sta	noirqbit3
	lda	#2
	sta	trans_flag
.h5_60i_wfa
	lda	trans_flag
	bne	.h5_60i_wfa

	; Restore exact Frame B unrotated state for Odd Field 1
	jsl	interp_restore_cur_l
	a8i16
	lda	#0
	sta.l	interp_midframe
	bra	.h5_60i_frameb

.h5_60i_nomid
	a8i16
	lda	#0
	sta.l	interp_midframe
	jsl	dosounds_l

.h5_60i_frameb
	; 4. Rotate, Z-sort, collide & render Frame B (Real 30 Hz tick) on Odd Field 1 (yadd = $0000)!
	a8i16
	jsl	do_circle_explosion_l
	jsl	do_window_wipe_l
	jsl	do_hpositions_l
	jsl	dmahpos_l
	jsl	mallrotzsort_start_l
	jsl	generate_collist_scan_l
	jsl	mallrotzsort_wait_l
	jsl	mclrfull_start_l
	a8i16
	jsl	palgoto_l
	jsl	fadepalto_l
	jsl	do_sprites_l
	jsl	generate_collist_fin_l
	jsl	mclrfull_wait_l
	ai16
	lda	#1
	sta.l	h5_field
	lda	#0
	sta.l	m_hires_yadd		; Odd field: floor(y)
	sta.l	m_hires_pass
	lda	#256
	sta.l	m_vanishx
	lda	dotsflag
	sta.l	m_dotsorstars
	beq	.h5_60i_skipg
	jsl	mshowgrid_l
.h5_60i_skipg
	ai16
	jsl	do_3d_display_l		; Pass A + parallel_stuff + alienflags!

	jsl	interp_finish_tick_l
	a8i16
	lda	#1
	sta.l	h5_has_pending
	ldy	#2
	lda	framer
	jsr	hr_update_fps
	plb
	rtl
	ENDC
	ENDC

	IFNE	FULL_RES_256X224
	IFNE	INTERP_60FPS
; Redraw active crewmate comm overlay (portrait + shadow/real text + HP bar)
; onto Frame A drawmap so 60 FPS interpolation stays active during comms with zero flicker!
fr_redraw_comm_frameA_l
	php
	a8i16
	lda.l	w_fullres
	lbeq	.frc_done
	lda.l	fr_comm_flags
	lbeq	.frc_done
	lda.l	doingend
	lbne	.frc_done
	lda.l	gameflags
	bit	#gf_playerdying!gf_playerdead
	lbne	.frc_done
	lda.l	msg_count1
	ora.l	msg_count2
	lbeq	.frc_done

	; Bit 0: Portrait mugshot
	lda.l	fr_comm_flags
	bit	#1
	beq	.frc_txt
	a16
	lda.l	fr_comm_faceptr
	sta.l	m_faceptr
	lda	#friendmugshotx+2
	sta.l	m_bigx
	lda	#friendmugshoty+24
	sta.l	m_bigy
	a8
	lda	#mcopyface_obj>>16
	ldx	#mcopyface_obj&WM
	jsl	runmario_l

.frc_txt
	; Bit 1: Shadow + real comm text
	lda.l	fr_comm_flags
	bit	#2
	beq	.frc_hp
	a16
	lda	#shadowmsgxpos+16
	sta.l	m_x1
	lda.l	fr_comm_msgy
	inc	a
	sta.l	m_y1
	lda.l	fr_comm_msgptr
	sta.l	m_txtdata
	a8
	lda	#msprintstr>>16
	ldx	#msprintstr&WM
	jsl	runmario_l
	a16
	lda	#friendmsgxpos+16
	sta.l	m_x1
	lda.l	fr_comm_msgy
	sta.l	m_y1
	lda.l	fr_comm_msgptr
	sta.l	m_txtdata
	a8
	lda	#mfprintstr>>16
	ldx	#mfprintstr&WM
	jsl	runmario_l

.frc_hp
	; Bit 2: Friend HP bar
	lda.l	fr_comm_flags
	bit	#4
	beq	.frc_done
	a16
	lda	#friendhpx+16
	sta.l	m_x1
	lda	#friendhpy+24
	sta.l	m_y1
	lda.l	fr_comm_hp
	sta.l	m_z1
	a8
	lda	#mshowteammate2>>16
	ldx	#mshowteammate2&WM
	jsl	runmario_l

.frc_done
	plp
	rtl
	ENDC
	ENDC

	IFNE	UNIFIED_BUILD
;---------------------------------------------------------------------------
; Unified runtime mode setup helpers (Bank 32)
;---------------------------------------------------------------------------
	public	initscreen_mode_pre_l,initscreen_unified_l,setcharmap_unified_l
	public	gameclipwindow_unified_l,setnoclash_unified_l,swap_fastlaser_l

; Swap A (elaser2 / elaser2a / Welaser2) -> *_fast when opt_fastlaser != 0.
; Entry/Exit: a16i16, X/Y preserved!
	longa
	longi
swap_fastlaser_l
	pha
	lda.l	opt_fastlaser
	and	#$00ff
	beq	.sfl_orig
	pla
	cmp	#elaser2&WM
	beq	.sfl_e2
	cmp	#elaser2a&WM
	beq	.sfl_e2a
	lda	#Welaser2_fast&WM
	rtl
.sfl_e2
	lda	#elaser2_fast&WM
	rtl
.sfl_e2a
	lda	#elaser2a_fast&WM
	rtl
.sfl_orig
	pla
	rtl

; Complete initscreen_l implementation in Bank 32 (frees ~450 B in Bank 2!)
	shorta
	shorti
initscreen_unified_l
	ai8
	disable

	stz	nmitimen
	stz	trans_flag
	stz	transbmp1
	stz	noirqbit3
	stz	fade

	lda	timeupr		;clear IRQ's
	a16
	lda.l	m_sfr
	a8

	jsl	initscreen_mode_pre_l

;clear video RAM
	screen_off

	stz	cgadd
	stz	vmaddl
	stz	vmaddh
	lda	#$80
	sta	inidisp
	sta	vmainc

	ai16
;Clear VRAM
	lda	#0
	ldx	#127*256
.isu_li
	sta	vmdatal
	dex
	bne	.isu_li

;Set screen to blank chars
	lda	#vsc_base1
	sta	vmaddl
	a8
	lda.l	hr_wide_active
	bne	.isu_blk_hrw
	lda.l	hr_mode_active
	bne	.isu_blk_hr96
	a16
	lda	#gamenum_col*gamenum_row+1
	bra	.isu_blk_go
.isu_blk_hrw
	a16
	lda	#hrNum_col_100*marioNum_row_100+1
	bra	.isu_blk_go
.isu_blk_hr96
	a16
	lda	#hrNum_col_96*marioNum_row_96+1
.isu_blk_go
	ldx	#1024
.isu_cl
	sta	vmdatal
	dex
	bne	.isu_cl

;Set character map
	a8i16
	jsl	setcharmapgame_l

;Set double buffering (VRAM + SRAM_DB)
	i16
	ldx	#vchr_base1
	stx	vmap1
	ldx	#vchr_base2
	stx	vmap2
	ldx	#bitmap1
	stx	drawmap
	a16
	lda	#bitmap1
	sta.l	m_drawmap
	a8
	ldx	#bitmap2
	stx	showmap
	lda	drawmap+1
	lsr	a
	lsr	a
	sta	m_scbr

;Set hardware pointers to screen
	lda	vmap1+1
	lsr	a
	lsr	a
	lsr	a
	lsr	a
	ora	#(vchr_physback>>12)<<4
	sta	bg12nba

	lda.l	hr_mode_active
	beq	.isu_obj_std
	lda	#$1b
	bra	.isu_obj_set
.isu_obj_std
	lda	#3
.isu_obj_set
	sta	objsel

;Set bg screen base address'
	lda	#vsc_base1>>8
	sta	bg1sc
	lda	#vsc_base2>>8+3
	sta	bg2sc
	lda	#2
	sta	bgmode

	jsl	calcbg2voffsets_l
	jsl	dmabg2voffsets_l

	a8i16
	lda	#1
	jsl	setpal_l
	jsl	init_sprites_l
	dmacgram	0,128,spritepal,256
	lda.l	hr_mode_active
	beq	.isu_nocomm
	jsl	hr_comm_init_l
.isu_nocomm

;Set window logic, position, size.
	stz	w12sel
	stz	w34sel
	lda	#%00100000
	sta	wobjsel
	stz	wbglog
	lda	#%1100
	sta	wobjlog
	stz	tmw
	stz	tsw
	stz	wh0
	stz	wh1

	lda	#1+2+4+16
	sta	tm
	lda	#7
	sta	ts

	jsl	setnoclash_l

	a8
	lda	#0		;inidisp
	sta	ch1params
	lda	#inidisp&$ff
	sta	ch1addrb
	ldx	#xhdma_inidisp&WM
	stx	ch1addra1tl
	lda	#xhdma_inidisp>>16
	sta	ch1atbank
	stz	ch1databank

	lda	#%010		;bg2hofs
	sta	ch2params
	lda	#bg2hofs&$ff
	sta	ch2addrb
	ldx	#xhdma_bg2hofs1&WM
	stx	ch2addra1tl
	lda	#xhdma_bg2hofs1>>16
	sta	ch2atbank
	stz	ch2databank

	lda	#1		;wh0
	sta	ch3params
	lda	#wh0&$ff
	sta	ch3addrb
	ldx	#xhdma_wh0wh1_1&WM
	stx	ch3addra1tl
	lda	#xhdma_wh0wh1_1>>16
	sta	ch3atbank
	stz	ch3databank

	lda	#%010		;bg2vofs
	sta	ch4params
	lda	#bg2vofs&$ff
	sta	ch4addrb
	ldx	#xhdma_bg2vofs1&WM
	stx	ch4addra1tl
	lda	#xhdma_bg2vofs1>>16
	sta	ch4atbank
	stz	ch4databank

	lda.l	hr_mode_active
	beq	.isu_nohdma6
	lda	#%010		;bg1vofs 2:1 HDMA stretch
	sta	ch6params
	lda	#bg1vofs&$ff
	sta	ch6addrb
	ldx	#hr_hdma_bg1vofs&WM
	stx	ch6addra1tl
	lda	#hr_hdma_bg1vofs>>16
	sta	ch6atbank
	stz	ch6databank
	lda	#%01011110
	bra	.isu_sethdma
.isu_nohdma6
	lda	#%11110
.isu_sethdma
	sta	hdmaen_gc

	ldx	#xhdma_bg2hofs1&WM
	stx	hdmabg2hofs1
	ldx	#xhdma_bg2hofs2&WM
	stx	hdmabg2hofs2

	ldx	#xhdma_bg2vofs1&WM
	stx	hdmabg2vofs1
	ldx	#xhdma_bg2vofs2&WM
	stx	hdmabg2vofs2
	stz	bg2vofsclear

	ldx	#xhdma_wh0wh1_1&WM
	stx	hdmacirclebuf1
	ldx	#xhdma_wh0wh1_2&WM
	stx	hdmacirclebuf2
	stz	whichcircle

	jsl	clearhvofs_l

	a8
	lda.l	w_fullres
	beq	.isu_vt_notfr
	jsl	initgame_fullres_l
	bra	.isu_vt_done
.isu_vt_notfr
	lda.l	hr_wide_active
	beq	.isu_vt_192
	ldx	#gameVW_Pos_hrw
	stx	vtimel
	bra	.isu_vt_done
.isu_vt_192
	ldx	#gameVW_Pos_192
	stx	vtimel
.isu_vt_done
	ldx	#0
	stx	htimel

	lda	#$80
	setinidisp1
	sta	inidisp
	stz	fade

	lda	#%10	; just inidisp
	sta	hdmaen

	waitdma	190
	waitdma	100

	lda	rdnmir

	lda	#%00110001
	sta	nmitimen

	lda	#255
	sta	crosshairon

	IFEQ	lasertype-1
	lda	pshipflags2
	ora	#psf2_doublaser
	sta	pshipflags2
	ENDC

	IFEQ	lasertype-2
	lda	pshipflags3
	ora	#psf3_beamball
	sta	pshipflags3
	ENDC

	enable
	rtl

; Configure mario_draw_mode, w_fullres, m_fullres, hr_mode_active, hr_wide_active,
; m_halfres, m_hrwide, and m_ztabbank according to opt_* flags.
; Entry: a8, DB = $00/$80 (from initscreen_l)
initscreen_mode_pre_l
	php
	a8i16
	; Safety net for direct level-boot tests that skip boot_menu_l:
	; if opt_boot_done == 0, apply opt_boot_mode preset (default 0 = Standard).
	lda.l	opt_boot_done
	bne	.imp_opts_ok
	jsl	unified_init_mode_l
.imp_opts_ok
	; Clear all active mode flags & reset m_ztabbank to vanilla ztab
	lda	#0
	sta.l	w_fullres
	sta.l	w_fullres+1
	sta.l	m_fullres
	sta.l	m_fullres+1
	sta.l	hr_mode_active
	sta.l	hr_wide_active
	sta.l	m_halfres
	sta.l	m_halfres+1
	sta.l	m_hrwide
	sta.l	m_hrwide+1
	sta.l	m_widescreen+1
	sta.l	m_ztabbank+1
	lda.l	opt_widescreen
	sta.l	m_widescreen
	lda	#ztab>>16
	sta.l	m_ztabbank

	; Mode 3: Full-Res 256x224 60 FPS (Max - EMU OC ONLY)
	lda.l	opt_fr256
	beq	.imp_chk_hr
	lda	#gamemdm_full
	sta	mario_draw_mode
	lda	#1
	sta.l	m_fullres
	sta.l	w_fullres
	lda.l	opt_zoom
	beq	.imp_done
	lda	#ztab_zoom_bank
	sta.l	m_ztabbank
	bra	.imp_done

.imp_chk_hr
	; Mode 1 & 2: Half-Res 30 FPS (224x96 or 256x100 Wide Zoom)
	lda.l	opt_hr
	beq	.imp_std
	lda	#gamemdm_half
	sta	mario_draw_mode
	lda	#1
	sta.l	m_halfres
	sta.l	hr_mode_active
	lda.l	opt_hrw
	beq	.imp_done
	lda	#1
	sta.l	hr_wide_active
	sta.l	m_hrwide
	lda.l	opt_zoom
	beq	.imp_done
	lda	#ztab_zoom_bank
	sta.l	m_ztabbank
	bra	.imp_done

.imp_std
	; Mode 0: Standard 30 FPS 224x192
	lda	#gamemdm
	sta	mario_draw_mode

.imp_done
	plp
	rtl

; Unified BG1 tilemap setup for all 4 runtime modes
setcharmap_unified_l
	a8i16
	lda.l	w_fullres
	beq	.scu_notfr
	jml	setcharmap_fullres_l
.scu_notfr
	phb
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	lda	#128
	sta	vmainc
	lda.l	hr_wide_active
	lbne	.scu_hrw
	lda.l	hr_mode_active
	lbne	.scu_hr96

	; --- Mode 0: Standard 28x24 (224x192) ---
	ai16
	lda	#vsc_base1+32*gameStRow
	sta	vmaddl
	lda	#1024*pal3d
	ldy	#0
.scu_s_v
	pha
	lda	#gamenum_col*gamenum_row+(6<<10)+(1<<13)
	rept	(32-gamenum_col)/2
	sta	vmdatal
	endr
	pla
	ldx	#0
.scu_s_h
	sta	vmdatal
	clc
	adc	#gamenum_row
	inx
	cpx	#gamenum_col
	bne	.scu_s_h
	pha
	lda	#gamenum_col*gamenum_row+(6<<10)+(1<<13)
	rept	(32-gamenum_col)/2
	sta	vmdatal
	endr
	pla
	sec
	sbc	#gamenum_col*gamenum_row-1
	iny
	cpy	#gamenum_row
	bne	.scu_s_v
	ldx	#((gamenum_col*gamenum_row)*16)+vchr_base1
	ldy	#((gamenum_col*gamenum_row)*16)+vchr_base2
	brl	.scu_blank

.scu_hr96
	; --- Mode 1: Half-Res 28x12 (224x96) ---
	ai16
	lda	#vsc_base1+32*gameStRow
	sta	vmaddl
	lda	#1024*pal3d
	ldy	#0
.scu_96_v
	pha
	lda	#hrNum_col_96*marioNum_row_96+(6<<10)+(1<<13)
	rept	(32-hrNum_col_96)/2
	sta	vmdatal
	endr
	pla
	ldx	#0
.scu_96_h
	sta	vmdatal
	clc
	adc	#marioNum_row_96
	inx
	cpx	#hrNum_col_96
	bne	.scu_96_h
	pha
	lda	#hrNum_col_96*marioNum_row_96+(6<<10)+(1<<13)
	rept	(32-hrNum_col_96)/2
	sta	vmdatal
	endr
	pla
	sec
	sbc	#hrNum_col_96*marioNum_row_96-1
	iny
	cpy	#marioNum_row_96
	bne	.scu_96_v
	lda	#hrNum_col_96*marioNum_row_96+(6<<10)+(1<<13)
	ldx	#(gamenum_row-marioNum_row_96)*32
.scu_96_clr
	sta	vmdatal
	dex
	bne	.scu_96_clr
	ldx	#((hrNum_col_96*marioNum_row_96)*16)+vchr_base1
	ldy	#((hrNum_col_96*marioNum_row_96)*16)+vchr_base2
	bra	.scu_blank

.scu_hrw
	; --- Mode 2: Half-Res Wide 32x13 (256x100) ---
	ai16
	lda	#vsc_base1
	sta	vmaddl
	lda	#1024*pal3d
	ldy	#0
.scu_w_v
	ldx	#0
.scu_w_h
	sta	vmdatal
	clc
	adc	#marioNum_row_100
	inx
	cpx	#hrNum_col_100
	bne	.scu_w_h
	sec
	sbc	#hrNum_col_100*marioNum_row_100-1
	iny
	cpy	#marioNum_row_100
	bne	.scu_w_v
	lda	#hrNum_col_100*marioNum_row_100+1
	ldx	#(28-marioNum_row_100)*32
.scu_w_clr
	sta	vmdatal
	dex
	bne	.scu_w_clr
	ldx	#((hrNum_col_100*marioNum_row_100)*16)+vchr_base1
	ldy	#((hrNum_col_100*marioNum_row_100)*16)+vchr_base2

.scu_blank
	; Write solid blank char into both VRAM double buffers (X = vchr_base1 off, Y = vchr_base2 off)
	stx	vmaddl
	phy
	ldx	#-1
	ldy	#16
.scu_b1
	stx	vmdatal
	dey
	bne	.scu_b1
	pla
	sta	vmaddl
	ldx	#-1
	ldy	#16
.scu_b2
	stx	vmdatal
	dey
	bne	.scu_b2
	plb
	a8
	rtl

; Unified 3D clip window & vanishing point setup for all 4 modes
gameclipwindow_unified_l
	php
	phb
	a8
	IFNE	FASTROM
	lda	#$80
	ELSEIF
	lda	#0
	ENDC
	pha
	plb
	lda.l	w_fullres
	lbne	.gcwu_fr
	lda.l	hr_wide_active
	lbne	.gcwu_hrw
	lda.l	hr_mode_active
	lbne	.gcwu_hr96

	; Standard 224x192 (and 224x192 Title/Controls/Score/Credits)
	a16
	stz	clx1
	stz	cly1
	lda	#0
	sta.l	m_xleft
	sta.l	m_ytop
	lda	#gamenum_col*8-1
	sta	clx2
	sta.l	m_xright
	lda	#gamenum_row*8-1
	sta	cly2
	sta.l	m_ybot
	lda	#gamenum_col*4
	sta	vanishx
	sta.l	m_vanishx
	lda	#gamenum_row*4
	sta	vanishy
	sta.l	m_vanishy
	plb
	plp
	rtl

.gcwu_fr
	a16
	stz	clx1
	stz	cly1
	lda	#0
	sta.l	m_xleft
	sta.l	m_ytop
	lda	#fullNum_col*8-1
	sta	clx2
	sta.l	m_xright
	lda	#fullNum_row*8-1
	sta	cly2
	sta.l	m_ybot
	lda	#fullNum_col*4
	sta	vanishx
	sta.l	m_vanishx
	lda	#fullNum_row*4
	sta	vanishy
	sta.l	m_vanishy
	plb
	plp
	rtl

.gcwu_hrw
	a16
	stz	clx1
	stz	cly1
	lda	#0
	sta.l	m_xleft
	sta.l	m_ytop
	lda	#hrNum_col_100*8-1
	sta	clx2
	sta.l	m_xright
	lda	#marioVis_rows_100-1
	sta	cly2
	sta.l	m_ybot
	lda	#hrNum_col_100*4
	sta	vanishx
	sta.l	m_vanishx
	lda	#marioVis_rows_100/2
	sta	vanishy
	sta.l	m_vanishy
	plb
	plp
	rtl

.gcwu_hr96
	a16
	stz	clx1
	stz	cly1
	lda	#0
	sta.l	m_xleft
	sta.l	m_ytop
	lda	#hrNum_col_96*8-1
	sta	clx2
	sta.l	m_xright
	lda	#marioVis_rows_96-1
	sta	cly2
	sta.l	m_ybot
	lda	#hrNum_col_96*4
	sta	vanishx
	sta.l	m_vanishx
	lda	#marioNum_row_96*4
	sta	vanishy
	sta.l	m_vanishy
	plb
	plp
	rtl

; Unified INIDISP & WH0/WH1 HDMA scanline counts for all 4 modes
setnoclash_unified_l
	php
	a8
	lda.l	w_fullres
	bne	.sncu_fr
	lda.l	hr_wide_active
	bne	.sncu_hrw
	; Standard 224x192 and Half-Res 224x96
	IFNE	EXTENDED_BLANK_188
	lda	#15+3
	ELSEIF
	lda	#15+1
	ENDC
	sta.l	xhdma_inidisp
	lda	#15
	sta.l	xhdma_wh0wh1_1
	sta.l	xhdma_wh0wh1_2
	IFNE	EXTENDED_BLANK_188
	lda	#93
	sta.l	xinidisp1-1
	lda	#45
	sta.l	xinidisp2-1
	lda	#48
	sta.l	xinidisp1a-1
	ELSEIF
	lda	#95
	sta.l	xinidisp1-1
	lda	#45
	sta.l	xinidisp2-1
	lda	#50
	sta.l	xinidisp1a-1
	ENDC
	plp
	rtl

.sncu_hrw
	; Half-Res Wide 256x100 (V=12..211 = 200 visible lines)
	lda	#hrStart_V_100
	sta.l	xhdma_inidisp
	lda	#100
	sta.l	xinidisp1-1
	lda	#50
	sta.l	xinidisp2-1
	lda	#50
	sta.l	xinidisp1a-1
	lda	#hrStart_V_100-1
	sta.l	xhdma_wh0wh1_1
	sta.l	xhdma_wh0wh1_2
	plp
	rtl

.sncu_fr
	; Full-Res 256x224 (V=1..224 = 224 visible lines; Ch1 starts at xinidisp1-1)
	lda	#113
	sta.l	xinidisp1-1
	lda	#62
	sta.l	xinidisp2-1
	lda	#49
	sta.l	xinidisp1a-1
	plp
	rtl
	ENDC
