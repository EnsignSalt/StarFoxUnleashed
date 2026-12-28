;***************************************************************************
;*                                                                         *
;*                          Star Fox Unleashed                             *
;*                        Boot-Time Mode Selector                          *
;*                                                                         *
;*   Table-driven SNES Mode 0 boot menu (Bank 32).                         *
;*   Supports both Preset items (select & launch) and ON/OFF Toggle items  *
;*   so future runtime options can be added cleanly in one table row.      *
;*                                                                         *
;***************************************************************************

	public	boot_menu_l,unified_init_mode_l

;---------------------------------------------------------------------------
; Item types for bm_items table
;---------------------------------------------------------------------------
BM_TYPE_PRESET	equ	0	; Preset mode row: A/Start applies preset & launches
BM_TYPE_TOGGLE	equ	1	; ON/OFF toggle row: Left/Right/A flips $7F flag 0<->1
BM_TYPE_END	equ	$ff	; End-of-menu sentinel

; Menu layout constants (SNES Mode 0 32x28 tilemap @ VRAM $2000)
BM_VRAM_CHR	equ	$0000	; 2bpp font tiles ($0000..$02FF word addr)
BM_VRAM_SCR	equ	$2000	; 32x32 BG1 tilemap ($2000..$23FF word addr)
BM_ROW_FIRST	equ	10	; First menu row on screen
BM_ROW_STRIDE	equ	2	; Vertical row spacing (2 tiles = 16 px)
BM_COL_CURSOR	equ	4	; Cursor '>' column
BM_COL_LABEL	equ	6	; Label start column
BM_COL_TOGGLE	equ	25	; Right-aligned " [NO]" / "[YES]" column

; Palette indices (2bpp BG1: bits 10..12 of tilemap word)
BM_PAL_WHITE	equ	0<<10	; Unselected item (white + dark shadow)
BM_PAL_GOLD	equ	1<<10	; Selected item / cursor (Star Fox gold)
BM_PAL_CYAN	equ	2<<10	; Title / border / controls hint (cyan)
BM_PAL_MUTED	equ	3<<10	; Subtitle / description / OFF state
BM_PAL_GREEN	equ	4<<10	; Toggle ON state (bright green)
BM_PAL_WARN	equ	5<<10	; Accent / warning

; Arrow-key repeat timing (60 Hz frames)
BM_REPEAT_DELAY	equ	22	; Initial hold delay before Up/Down repeat (~367 ms)
BM_REPEAT_RATE	equ	10	; Subsequent Up/Down repeat interval (~167 ms = 6 Hz)

; Local scratch variables in low WRAM (reuses safe DP temp slots before game init)
bm_cursor	equ	tpa	; Current highlighted item index (0..bm_count-1)
bm_count	equ	tpa+1	; Total item count in bm_items
bm_prev_joy	equ	x1	; Previous joy1 (16-bit) for rising-edge detection
bm_trig_joy	equ	x2	; Newly pressed joy1 buttons (16-bit)
bm_tmp_ptr	equ	tpx	; Scratch pointer
bm_tmp_vram	equ	tpy	; Scratch VRAM word address
bm_tmp_attr	equ	tpz	; Scratch tile attribute byte (pal << 2)
bm_cur_idx	equ	y1	; Row loop index
bm_dirty	equ	y1+1	; Non-zero when menu tilemap needs VBlank redraw
bm_rep_dir	equ	y2	; Held Up/Down repeat direction mask (16-bit)
bm_rep_cnt	equ	z1	; Up/Down repeat countdown timer (8-bit, 60 Hz)

;---------------------------------------------------------------------------
; Extensible Menu Item Table (8 bytes per entry)
;
; To add a future ON/OFF toggle:
;   1. Allocate a 2-byte flag in SF/INC/KALCS.INC inside IFNE UNIFIED_BUILD
;      (e.g., xxalc opt_my_toggle,2).
;   2. Add one 4-line block below before the BM_TYPE_END sentinel:
;        db BM_TYPE_TOGGLE, 0                ; type, default (0=OFF, 1=ON)
;        dw bm_lbl_mytoggle&WM               ; label string
;        dw bm_dsc_mytoggle&WM               ; 1-line description
;        dw opt_my_toggle&WM                 ; $7F WRAM variable address
;   That's it! Navigation, [ON]/[OFF] rendering, and Left/Right/A toggling
;   are handled automatically.
;---------------------------------------------------------------------------
bm_items
	; Row 0: Widescreen (NO/YES anamorphic 16:9 toggle)
	db	BM_TYPE_TOGGLE,0
	dw	bm_lbl_ws&WM
	dw	bm_dsc_ws&WM
	dw	opt_widescreen&WM

	; Row 1: Max - EMU OC ONLY
	db	BM_TYPE_PRESET,3
	dw	bm_lbl_max&WM
	dw	bm_dsc_max&WM
	dw	0

	; Row 2: Standard
	db	BM_TYPE_PRESET,0
	dw	bm_lbl_std&WM
	dw	bm_dsc_std&WM
	dw	0

	; Row 3: Half-Max
	db	BM_TYPE_PRESET,2
	dw	bm_lbl_hrw&WM
	dw	bm_dsc_hrw&WM
	dw	0

	db	BM_TYPE_END

;---------------------------------------------------------------------------
; Preset flag table (8 bytes per preset index 0..3):
;   opt_hr, opt_hrw, opt_fr256, opt_i60, opt_zoom, opt_scomp, opt_fastlaser, opt_wide256
;---------------------------------------------------------------------------
bm_preset_table
	; 0: Standard (30 FPS 224x192, vanilla 6-face lasers)
	db	0,0,0,0,0,1,0,0
	; 1: Half Res (Fast) (30 FPS 224x96, optimized low-poly lasers)
	db	1,0,0,0,0,1,1,0
	; 2: Half Res Full Screen (30 FPS 256x100 Zoom, optimized low-poly lasers)
	db	1,1,0,0,1,1,1,1
	; 3: Max - EMU OC ONLY (60 FPS 256x224 Zoom, vanilla 6-face lasers)
	db	0,0,1,1,1,0,0,1

;---------------------------------------------------------------------------
; Menu Strings (null-terminated ASCII)
;---------------------------------------------------------------------------
bm_str_title	db	"STAR FOX UNLEASHED",0
	IFNE	SUPERFX3
bm_str_chip	db	"SUPER FX 3  (FASTROM)",0
	ELSEIF
bm_str_chip	db	"STANDARD FX (SLOWROM)",0
	ENDC
bm_str_div	db	"----------------------------",0
bm_str_prompt	db	"SELECT MODE:",0
bm_str_hint	db	"D-PAD:MOVE L/R:OPT START:GO",0
bm_str_yes	db	"[YES]",0
bm_str_no	db	" [NO]",0

bm_lbl_std	db	"Standard",0
bm_dsc_std	db	"30 FPS 224x192  Vanilla",0

bm_lbl_hr	db	"Half Res (Fast)",0
bm_dsc_hr	db	"30 FPS 224x96   Fast (HW)",0

bm_lbl_hrw	db	"Half-Max",0
bm_dsc_hrw	db	"30 FPS 256x100  Zoom (HW)",0

bm_lbl_max	db	"Max - EMU OC ONLY",0
bm_dsc_max	db	"60 FPS 256x224  Zoom (EMU)",0

bm_lbl_ws	db	"Widescreen",0
bm_dsc_ws	db	"Anamorphic 16:9 SuperFX",0

;---------------------------------------------------------------------------
; 2bpp CGRAM Palettes (6 palettes x 4 colors = 24 colors = 48 bytes)
;   Color 0 = backdrop/transparent, 1 = foreground, 2 = drop shadow, 3 = unused
;---------------------------------------------------------------------------
bm_palettes
	; Pal 0: White text on deep space navy backdrop
	dw	$1800,$7FFF,$0842,$56B5
	; Pal 1: Selected item - Star Fox Gold
	dw	$1800,$03BF,$00A8,$02DF
	; Pal 2: Title & accents - Bright Cyan
	dw	$1800,$7F64,$28C0,$7E80
	; Pal 3: Subtitle / descriptions / OFF - Cool Sky Slate
	dw	$1800,$6B14,$1463,$4A52
	; Pal 4: Toggle ON - Bright Emerald Green
	dw	$1800,$23E8,$0520,$1344
	; Pal 5: Warning / highlight - Warm Coral
	dw	$1800,$21FF,$008C,$119F
bm_palettes_end

;---------------------------------------------------------------------------
; Apply runtime opt_* flags from opt_boot_mode (0..3).
; Safe to call from boot_menu_l OR directly from initscreen_mode_pre_l
; (for headless tests that jump straight to a stage).
; Preserves all registers; sets opt_boot_done = 1.
;---------------------------------------------------------------------------
unified_init_mode_l
	php
	phb
	phk
	plb
	a8i16
	lda.l	opt_boot_mode
	cmp	#4
	bcc	.uim_ok
	lda	#0
	sta.l	opt_boot_mode
.uim_ok
	asl	a
	asl	a
	asl	a			; * 8 bytes per preset row
	a16
	and	#$00ff
	tax
	a8
	lda	#0
	sta.l	opt_boot_mode+1
	sta.l	opt_hr+1
	sta.l	opt_hrw+1
	sta.l	opt_fr256+1
	sta.l	opt_i60+1
	sta.l	opt_zoom+1
	sta.l	opt_scomp+1
	sta.l	opt_fastlaser+1
	sta.l	opt_wide256+1
	sta.l	opt_boot_done+1
	sta.l	opt_widescreen+1
	sta.l	m_widescreen+1

	lda.w	bm_preset_table+0,x
	sta.l	opt_hr
	lda.w	bm_preset_table+1,x
	sta.l	opt_hrw
	lda.w	bm_preset_table+2,x
	sta.l	opt_fr256
	lda.w	bm_preset_table+3,x
	sta.l	opt_i60
	lda.w	bm_preset_table+4,x
	sta.l	opt_zoom
	lda.w	bm_preset_table+5,x
	sta.l	opt_scomp
	lda.w	bm_preset_table+6,x
	sta.l	opt_fastlaser
	lda.w	bm_preset_table+7,x
	sta.l	opt_wide256

	lda.l	opt_widescreen
	sta.l	m_widescreen

	lda	#1
	sta.l	opt_boot_done
	plb
	plp
	rtl

;---------------------------------------------------------------------------
; Boot-time mode selection menu (called once on cold boot before intro_l)
; Entry: forced blank, sei active, DB = Bank 0/$80
; Exit:  forced blank, VRAM/OAM/HDMA/NMITIMEN clean, opt_* initialized
;---------------------------------------------------------------------------
boot_menu_l
	php
	phb
	phk
	plb
	sei
	a8i16

	; Ensure forced blank and no DMA/HDMA/NMI/IRQ running
	stz	hdmaen
	stz	nmitimen
	lda	#$80
	sta	inidisp

	; Count items and apply default values to any BM_TYPE_TOGGLE items
	stz	bm_cursor
	stz	bm_count
	stz	bm_dirty
	stz	bm_rep_cnt
	lda	#3
	sta.l	opt_boot_mode		; Default to top build (Max) if Start pressed on Widescreen row
	sta.l	opt_boot_mode+1
	a16
	stz	bm_rep_dir
	a8
	ldx	#0
.bm_cnt_lp
	lda.w	bm_items,x
	cmp	#BM_TYPE_END
	beq	.bm_cnt_done
	cmp	#BM_TYPE_TOGGLE
	bne	.bm_cnt_next
	; Initialize toggle variable to its table default byte
	phx
	lda.w	bm_items+1,x
	pha
	a16
	lda.w	bm_items+6,x
	tax
	a8
	pla
	sta.l	$7f0000,x
	lda	#0
	sta.l	$7f0001,x
	plx
.bm_cnt_next
	inc	bm_count
	a16
	txa
	clc
	adc	#8
	tax
	a8
	bra	.bm_cnt_lp
.bm_cnt_done

	; Configure PPU for crisp Mode 0 (BG1 2bpp, 32x32 tilemap @ $2000, CHR @ $0000)
	stz	bgmode			; Mode 0 (2bpp BG1..BG4)
	lda	#(BM_VRAM_SCR>>8)
	sta	bg1sc			; BG1 tilemap @ $2000, 32x32
	stz	bg12nba			; BG1 CHR @ $0000
	stz	bg1hofs
	stz	bg1hofs
	lda	#$ff
	sta	bg1vofs			; BG1VOFS = -1 so tile row 0 maps cleanly to Y=0..7
	sta	bg1vofs
	lda	#$01
	sta	tm			; Enable BG1 only
	stz	ts
	stz	cgswsel
	stz	cgadsub
	stz	w12sel
	stz	w34sel
	stz	wobjsel
	stz	tmw
	stz	tsw
	stz	setini

	; Clear BG1 tilemap ($2000..$23FF = 1024 words = space tile 0)
	lda	#$80
	sta	vmainc
	ldx	#BM_VRAM_SCR
	stx	vmaddl
	a16
	lda	#0
	ldx	#1024
.bm_clrmap
	sta	vmdatal
	dex
	bne	.bm_clrmap
	a8

	; Upload 2bpp 8x8 ASCII font ($20..$7E = 95 tiles x 16 B = 1520 B -> VRAM $0000)
	ldx	#BM_VRAM_CHR
	stx	vmaddl
	lda	#$01
	sta	ch0params
	lda	#(vmdatal&$ff)
	sta	ch0addrb
	ldx	#bm_font_2bpp&WM
	stx	ch0addra1tl
	lda	#bm_font_2bpp>>16
	sta	ch0atbank
	ldx	#(bm_font_2bpp_end-bm_font_2bpp)
	stx	ch0dataddrl
	lda	#$01
	sta	mdmaen

	; Upload 6 palettes (48 bytes) into CGRAM 0..23
	stz	cgadd
	lda	#$00
	sta	ch0params
	lda	#(cgdata&$ff)
	sta	ch0addrb
	ldx	#bm_palettes&WM
	stx	ch0addra1tl
	lda	#bm_palettes>>16
	sta	ch0atbank
	ldx	#(bm_palettes_end-bm_palettes)
	stx	ch0dataddrl
	lda	#$01
	sta	mdmaen

	; Draw static header, dividers, and footer hint
	; Row 2, col 7: "STAR FOX UNLEASHED"
	ldx	#(BM_VRAM_SCR+2*32+7)
	ldy	#bm_str_title&WM
	a16
	lda	#BM_PAL_CYAN
	jsr	bm_draw_str
	shorta

	; Row 4, col 5: chip / ROM type subtitle
	ldx	#(BM_VRAM_SCR+4*32+5)
	ldy	#bm_str_chip&WM
	a16
	lda	#BM_PAL_MUTED
	jsr	bm_draw_str
	shorta

	; Row 6, col 2: top divider
	ldx	#(BM_VRAM_SCR+6*32+2)
	ldy	#bm_str_div&WM
	a16
	lda	#BM_PAL_CYAN
	jsr	bm_draw_str
	shorta

	; Row 8, col 4: "SELECT MODE:"
	ldx	#(BM_VRAM_SCR+8*32+4)
	ldy	#bm_str_prompt&WM
	a16
	lda	#BM_PAL_MUTED
	jsr	bm_draw_str
	shorta

	; Row 20, col 2: bottom divider
	ldx	#(BM_VRAM_SCR+20*32+2)
	ldy	#bm_str_div&WM
	a16
	lda	#BM_PAL_CYAN
	jsr	bm_draw_str
	shorta

	; Row 25, col 2: controls hint
	ldx	#(BM_VRAM_SCR+25*32+2)
	ldy	#bm_str_hint&WM
	a16
	lda	#BM_PAL_CYAN
	jsr	bm_draw_str
	shorta

	; Render initial menu items & description while still in forced blank
	jsr	bm_redraw_menu

	; Enable auto-joypad read only (no NMI/IRQ)
	lda	#$01
	sta	nmitimen

	; Seed bm_prev_joy so any button held across Reset does not immediately trigger
	jsr	bm_wait_vblank
	jsr	bm_read_joy

	; Smooth fade-in (brightness 1..15 over 15 VBlanks)
	ldx	#1
.bm_fadein
	jsr	bm_wait_vblank
	txa
	sta	inidisp
	inx
	cpx	#16
	bne	.bm_fadein

	; Re-seed prev_joy and clear repeat state after fade-in
	jsr	bm_read_joy
	stz	bm_dirty
	stz	bm_rep_cnt
	a16
	stz	bm_rep_dir
	a8

;---------------------------------------------------------------------------
; Main Menu Input Loop (60 Hz VBlank polled, zero NMI/IRQ overhead)
;---------------------------------------------------------------------------
.bm_loop
	jsr	bm_wait_vblank

	; Redraw at the very start of VBlank (full 37-scanline budget) when dirty
	lda	bm_dirty
	beq	.bm_no_redraw
	jsr	bm_redraw_menu
	stz	bm_dirty
	jsr	bm_read_joy_nowait	; redraw already elapsed >15 scanlines past VBlank start
	bra	.bm_got_joy
.bm_no_redraw
	jsr	bm_read_joy
.bm_got_joy

	; Clean DAS auto-repeat for Up/Down only (Left/Right/A/Start never repeat)
	a16
	lda	bm_trig_joy
	bit	#(pad_UP!pad_DOWN)
	beq	.bm_chk_hold

	; Fresh Up or Down press: move immediately and arm initial hold delay
	and	#(pad_UP!pad_DOWN)
	cmp	#(pad_UP!pad_DOWN)
	beq	.bm_rep_reset		; ignore simultaneous Up+Down
	sta	bm_rep_dir
	a8
	lda	#BM_REPEAT_DELAY
	sta	bm_rep_cnt
	bra	.bm_do_input

.bm_chk_hold
	longa
	lda	bm_rep_dir
	beq	.bm_do_input
	and	bm_prev_joy		; bm_prev_joy holds current frame's joy1l
	beq	.bm_rep_reset
	a8
	dec	bm_rep_cnt
	bne	.bm_do_input
	lda	#BM_REPEAT_RATE
	sta	bm_rep_cnt
	a16
	lda	bm_trig_joy
	ora	bm_rep_dir		; inject one clean repeated Up/Down pulse
	sta	bm_trig_joy
	bra	.bm_do_input

.bm_rep_reset
	a16
	stz	bm_rep_dir
	a8
	stz	bm_rep_cnt

.bm_do_input
	; Check Down (pad_DOWN = $0400 -> joy1h bit 2)
	a16
	lda	bm_trig_joy
	bit	#pad_DOWN
	beq	.bm_not_down
	a8
	lda	bm_cursor
	inc	a
	cmp	bm_count
	bcc	.bm_set_cur
	lda	#0
.bm_set_cur
	sta	bm_cursor
	lda	#1
	sta	bm_dirty
	brl	.bm_loop

.bm_not_down
	longa
	; Check Up (pad_UP = $0800 -> joy1h bit 3)
	bit	#pad_UP
	beq	.bm_not_up
	a8
	lda	bm_cursor
	bne	.bm_dec_cur
	lda	bm_count
.bm_dec_cur
	dec	a
	sta	bm_cursor
	lda	#1
	sta	bm_dirty
	brl	.bm_loop

.bm_not_up
	longa
	; Check Left / Right (strict edge-triggered flip of BM_TYPE_TOGGLE)
	bit	#(pad_LEFT!pad_RIGHT)
	beq	.bm_not_lr
	a8
	jsr	bm_try_toggle
	beq	.bm_jmp_loop
	lda	#1
	sta	bm_dirty
.bm_jmp_loop
	brl	.bm_loop

.bm_not_lr
	longa
	; Check A / Start (pad_A = $0080, pad_START = $1000)
	bit	#(pad_A!pad_START)
	beq	.bm_no_act
	pha
	a8
	; Look up current item type
	lda	bm_cursor
	asl	a
	asl	a
	asl	a
	a16
	and	#$00ff
	tax
	a8
	lda.w	bm_items,x
	cmp	#BM_TYPE_TOGGLE
	bne	.bm_do_launch
	; Toggle row: A flips the option; Start is ignored (only Mode rows can launch)
	a16
	pla
	bit	#pad_A
	beq	.bm_no_act
	a8
	jsr	bm_try_toggle
	lda	#1
	sta	bm_dirty
	brl	.bm_loop

.bm_no_act
	a8
	brl	.bm_loop

.bm_do_launch
	a16
	pla
	a8
	; Apply preset index from bm_items+1,x
	lda.w	bm_items+1,x
	sta.l	opt_boot_mode

.bm_launch_apply
	jsl	unified_init_mode_l

	; Smooth fade-out (brightness 15 -> 0 over 15 VBlanks)
	ldx	#15
.bm_fadeout
	jsr	bm_wait_vblank
	txa
	sta	inidisp
	dex
	bpl	.bm_fadeout

	; Clean forced-blank exit: restore clean SNES PPU state for intro_l / titleseq_l
	lda	#$80
	sta	inidisp
	stz	nmitimen
	stz	hdmaen
	stz	tm
	stz	ts
	stz	bg1vofs
	stz	bg1vofs
	stz	bg1hofs
	stz	bg1hofs
	stz	cgadd
	stz	cgdata
	stz	cgdata

	plb
	plp
	rtl

;---------------------------------------------------------------------------
; Flip $7F toggle flag if highlighted item is BM_TYPE_TOGGLE.
; Returns A=1 if toggled, A=0 otherwise (a8i16).
;---------------------------------------------------------------------------
	shorta
	longi
bm_try_toggle
	lda	bm_cursor
	asl	a
	asl	a
	asl	a
	a16
	and	#$00ff
	tax
	a8
	lda.w	bm_items,x
	cmp	#BM_TYPE_TOGGLE
	bne	.btt_no
	a16
	lda.w	bm_items+6,x
	tax
	a8
	lda.l	$7f0000,x
	eor	#1
	sta.l	$7f0000,x
	lda	#1
	rts
.btt_no
	lda	#0
	rts

;---------------------------------------------------------------------------
; Wait for start of VBlank (rising edge of $4212 bit 7). Preserves X/Y.
;---------------------------------------------------------------------------
	shorta
	longi
bm_wait_vblank
.bwv_1
	lda	hvbjoyr
	bmi	.bwv_1
.bwv_2
	lda	hvbjoyr
	bpl	.bwv_2
	rts

;---------------------------------------------------------------------------
; Wait for auto-joypad read finish and compute rising edges in bm_trig_joy.
; Real SNES hardware / MesenCE does not assert $4212 bit 0 until ~32..95 dots
; after VBlank begins (Scanline 225). Wait ~1.4..1.9 scanlines first so bit 0
; is guaranteed high before polling for completion (~Scanline 228).
;---------------------------------------------------------------------------
	shorta
	longi
bm_read_joy
	ldx	#64
.brj_delay
	dex
	bne	.brj_delay
bm_read_joy_nowait
.brj_w
	lda	hvbjoyr
	and	#$01
	bne	.brj_w
	a16
	lda	joy1l
	pha
	eor	bm_prev_joy
	and	1,s
	sta	bm_trig_joy
	pla
	sta	bm_prev_joy
	a8
	rts

;---------------------------------------------------------------------------
; Draw null-terminated ASCII string at Bank 32:Y to VRAM word X
; with tile attribute in 16-bit A. Entry: a16i16. Exit: a8i16.
;---------------------------------------------------------------------------
	longa
	longi
bm_draw_str
	stx	vmaddl
	xba				; low byte of A = high byte of tile attr (pal<<2)
	a8
	sta	bm_tmp_attr
.bds_lp
	lda.w	0,y
	beq	.bds_done
	sec
	sbc	#$20			; ASCII $20 (' ') -> tile 0..94
	sta	vmdatal
	lda	bm_tmp_attr
	sta	vmdatah			; increments VRAM addr (vmainc = $80)
	iny
	bra	.bds_lp
.bds_done
	rts

;---------------------------------------------------------------------------
; Redraw all menu rows (cursor + labels + optional [ON]/[OFF]) and footer
; description. Must be called during forced blank or VBlank!
;---------------------------------------------------------------------------
	shorta
	longi
bm_redraw_menu
	lda	#$80
	sta	vmainc
	stz	bm_cur_idx
	a16
	lda	#(BM_VRAM_SCR+BM_ROW_FIRST*32)
	sta	bm_tmp_vram
	a8

.brm_row_lp
	lda	bm_cur_idx
	cmp	bm_count
	lbcs	.brm_desc

	; Clear entire row (32 tiles -> space 0, 8x unrolled for fast VBlank budget)
	a16
	lda	bm_tmp_vram
	sta	vmaddl
	lda	#0
	ldx	#4
.brm_clr_row
	REPT	8
	sta	vmdatal
	ENDR
	dex
	bne	.brm_clr_row

	; Pick palette: BM_PAL_GOLD if bm_cur_idx == bm_cursor, else BM_PAL_WHITE
	a8
	lda	bm_cur_idx
	cmp	bm_cursor
	bne	.brm_unselected

	; Draw '>' cursor at BM_COL_CURSOR
	a16
	lda	bm_tmp_vram
	clc
	adc	#BM_COL_CURSOR
	sta	vmaddl
	lda	#(($3e-$20)!BM_PAL_GOLD)	; '>' glyph in gold
	sta	vmdatal
	lda	#BM_PAL_GOLD
	bra	.brm_draw_lbl

.brm_unselected
	a16
	lda	#BM_PAL_WHITE

.brm_draw_lbl
	pha				; save row palette attr
	a8
	lda	bm_cur_idx
	asl	a
	asl	a
	asl	a
	a16
	and	#$00ff
	tax
	ldy.w	bm_items+2,x		; label string pointer
	lda	bm_tmp_vram
	clc
	adc	#BM_COL_LABEL
	tax
	pla				; restore row palette attr (still a16!)
	jsr	bm_draw_str
	shorta

	; If this row is BM_TYPE_TOGGLE, draw right-aligned "[ON ]" or "[OFF]"
	lda	bm_cur_idx
	asl	a
	asl	a
	asl	a
	a16
	and	#$00ff
	tax
	a8
	lda.w	bm_items,x
	cmp	#BM_TYPE_TOGGLE
	bne	.brm_next_row

	a16
	lda.w	bm_items+6,x		; $7F variable address
	tax
	a8
	lda.l	$7f0000,x
	pha
	a16
	lda	bm_tmp_vram
	clc
	adc	#BM_COL_TOGGLE
	tax
	a8
	pla
	beq	.brm_tog_off
	ldy	#bm_str_yes&WM
	a16
	lda	#BM_PAL_GREEN
	jsr	bm_draw_str
	shorta
	bra	.brm_next_row
.brm_tog_off
	ldy	#bm_str_no&WM
	a16
	lda	#BM_PAL_MUTED
	jsr	bm_draw_str
	shorta

.brm_next_row
	a16
	lda	bm_tmp_vram
	clc
	adc	#(BM_ROW_STRIDE*32)
	sta	bm_tmp_vram
	a8
	inc	bm_cur_idx
	brl	.brm_row_lp

.brm_desc
	; Clear row 22 (8x unrolled) and draw description string for bm_cursor
	a16
	lda	#(BM_VRAM_SCR+22*32)
	sta	vmaddl
	lda	#0
	ldx	#4
.brm_clr_dsc
	REPT	8
	sta	vmdatal
	ENDR
	dex
	bne	.brm_clr_dsc

	a8
	lda	bm_cursor
	asl	a
	asl	a
	asl	a
	a16
	and	#$00ff
	tax
	ldy.w	bm_items+4,x		; desc string pointer
	ldx	#(BM_VRAM_SCR+22*32+3)
	lda	#BM_PAL_MUTED
	jsr	bm_draw_str
	shorta
	rts

;---------------------------------------------------------------------------
; Crisp 8x8 2bpp ASCII Font ($20..$7E, 95 glyphs x 16 bytes = 1,520 bytes)
; Plane 0 = glyph stroke, Plane 1 = 1px bottom-right drop shadow
;---------------------------------------------------------------------------
bm_font_2bpp
	db	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; ' ' ($20)
	db	$30,$00,$30,$08,$30,$08,$30,$08,$30,$08,$00,$18,$30,$00,$00,$18	; '!' ($21)
	db	$6c,$00,$6c,$12,$48,$36,$00,$24,$00,$00,$00,$00,$00,$00,$00,$00	; '"' ($22)
	db	$48,$00,$fc,$00,$48,$36,$48,$24,$fc,$00,$48,$36,$00,$24,$00,$00	; '#' ($23)
	db	$30,$00,$7c,$00,$b0,$0e,$78,$00,$34,$08,$f8,$02,$30,$4c,$00,$18	; '$' ($24)
	db	$c4,$00,$c8,$22,$10,$64,$20,$08,$4c,$10,$8c,$22,$00,$46,$00,$00	; '%' ($25)
	db	$60,$00,$90,$20,$60,$08,$ac,$10,$88,$56,$74,$00,$00,$3a,$00,$00	; '&' ($26)
	db	$30,$00,$30,$08,$20,$18,$00,$10,$00,$00,$00,$00,$00,$00,$00,$00	; ''' ($27)
	db	$18,$00,$30,$0c,$60,$18,$60,$10,$60,$10,$30,$00,$18,$00,$00,$0c	; '(' ($28)
	db	$60,$00,$30,$00,$18,$00,$18,$04,$18,$04,$30,$0c,$60,$18,$00,$30	; ')' ($29)
	db	$00,$00,$48,$00,$30,$04,$fc,$00,$30,$4e,$48,$10,$00,$24,$00,$00	; '*' ($2a)
	db	$00,$00,$30,$00,$30,$08,$fc,$00,$30,$4e,$30,$08,$00,$18,$00,$00	; '+' ($2b)
	db	$00,$00,$00,$00,$00,$00,$00,$00,$30,$00,$30,$08,$60,$18,$00,$30	; ',' ($2c)
	db	$00,$00,$00,$00,$00,$00,$fc,$00,$00,$7e,$00,$00,$00,$00,$00,$00	; '-' ($2d)
	db	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$30,$00,$30,$08,$00,$18	; '.' ($2e)
	db	$04,$00,$0c,$02,$18,$06,$30,$0c,$60,$18,$c0,$30,$80,$60,$00,$40	; '/' ($2f)
	db	$78,$00,$cc,$30,$dc,$22,$ec,$02,$cc,$32,$cc,$22,$78,$06,$00,$3c	; '0' ($30)
	db	$30,$00,$70,$08,$30,$08,$30,$08,$30,$08,$30,$08,$fc,$00,$00,$7e	; '1' ($31)
	db	$78,$00,$cc,$30,$0c,$62,$38,$06,$60,$1c,$c0,$30,$fc,$00,$00,$7e	; '2' ($32)
	db	$78,$00,$cc,$30,$0c,$62,$38,$06,$0c,$10,$cc,$02,$78,$06,$00,$3c	; '3' ($33)
	db	$18,$00,$38,$04,$78,$04,$d8,$24,$fc,$00,$18,$66,$18,$04,$00,$0c	; '4' ($34)
	db	$fc,$00,$c0,$3e,$f8,$00,$0c,$70,$0c,$02,$cc,$02,$78,$06,$00,$3c	; '5' ($35)
	db	$78,$00,$c0,$3c,$f8,$00,$cc,$30,$cc,$22,$cc,$22,$78,$06,$00,$3c	; '6' ($36)
	db	$fc,$00,$cc,$32,$18,$66,$30,$0c,$30,$08,$30,$08,$30,$08,$00,$18	; '7' ($37)
	db	$78,$00,$cc,$30,$cc,$22,$78,$06,$cc,$30,$cc,$22,$78,$06,$00,$3c	; '8' ($38)
	db	$78,$00,$cc,$30,$cc,$22,$7c,$02,$0c,$32,$18,$06,$70,$0c,$00,$38	; '9' ($39)
	db	$00,$00,$30,$00,$30,$08,$00,$18,$30,$00,$30,$08,$00,$18,$00,$00	; ':' ($3a)
	db	$00,$00,$30,$00,$30,$08,$00,$18,$30,$00,$30,$08,$60,$18,$00,$30	; ';' ($3b)
	db	$0c,$00,$38,$06,$e0,$1c,$e0,$10,$38,$40,$0c,$10,$00,$06,$00,$00	; '<' ($3c)
	db	$00,$00,$00,$00,$fc,$00,$00,$7e,$fc,$00,$00,$7e,$00,$00,$00,$00	; '=' ($3d)
	db	$c0,$00,$f0,$00,$3c,$40,$3c,$02,$f0,$0e,$c0,$38,$00,$60,$00,$00	; '>' ($3e)
	db	$78,$00,$cc,$30,$0c,$62,$38,$06,$30,$0c,$00,$18,$30,$00,$00,$18	; '?' ($3f)
	db	$78,$00,$cc,$30,$dc,$22,$d4,$2a,$dc,$22,$c0,$2e,$78,$00,$00,$3c	; '@' ($40)
	db	$78,$00,$cc,$30,$cc,$22,$fc,$02,$cc,$32,$cc,$22,$cc,$22,$00,$66	; 'A' ($41)
	db	$f8,$00,$cc,$30,$cc,$22,$f8,$06,$cc,$30,$cc,$22,$f8,$06,$00,$7c	; 'B' ($42)
	db	$78,$00,$cc,$30,$c0,$26,$c0,$20,$c0,$20,$cc,$20,$78,$06,$00,$3c	; 'C' ($43)
	db	$f0,$00,$d8,$20,$cc,$20,$cc,$22,$cc,$22,$d8,$26,$f0,$0c,$00,$78	; 'D' ($44)
	db	$fc,$00,$c0,$3e,$c0,$20,$f8,$00,$c0,$3c,$c0,$20,$fc,$00,$00,$7e	; 'E' ($45)
	db	$fc,$00,$c0,$3e,$c0,$20,$f8,$00,$c0,$3c,$c0,$20,$c0,$20,$00,$60	; 'F' ($46)
	db	$78,$00,$cc,$30,$c0,$26,$dc,$20,$cc,$22,$cc,$22,$7c,$02,$00,$3e	; 'G' ($47)
	db	$cc,$00,$cc,$22,$cc,$22,$fc,$02,$cc,$32,$cc,$22,$cc,$22,$00,$66	; 'H' ($48)
	db	$78,$00,$30,$0c,$30,$08,$30,$08,$30,$08,$30,$08,$78,$00,$00,$3c	; 'I' ($49)
	db	$3c,$00,$18,$06,$18,$04,$18,$04,$d8,$04,$d8,$24,$70,$0c,$00,$38	; 'J' ($4a)
	db	$cc,$00,$d8,$26,$f0,$0c,$e0,$18,$f0,$00,$d8,$20,$cc,$20,$00,$66	; 'K' ($4b)
	db	$c0,$00,$c0,$20,$c0,$20,$c0,$20,$c0,$20,$c0,$20,$fc,$00,$00,$7e	; 'L' ($4c)
	db	$c6,$00,$ee,$01,$fe,$01,$d6,$29,$c6,$29,$c6,$21,$c6,$21,$00,$63	; 'M' ($4d)
	db	$cc,$00,$ec,$02,$fc,$02,$fc,$02,$dc,$22,$cc,$22,$cc,$22,$00,$66	; 'N' ($4e)
	db	$78,$00,$cc,$30,$cc,$22,$cc,$22,$cc,$22,$cc,$22,$78,$06,$00,$3c	; 'O' ($4f)
	db	$f8,$00,$cc,$30,$cc,$22,$f8,$06,$c0,$3c,$c0,$20,$c0,$20,$00,$60	; 'P' ($50)
	db	$78,$00,$cc,$30,$cc,$22,$cc,$22,$d4,$22,$d8,$22,$6c,$00,$00,$36	; 'Q' ($51)
	db	$f8,$00,$cc,$30,$cc,$22,$f8,$06,$d8,$24,$cc,$20,$cc,$22,$00,$66	; 'R' ($52)
	db	$78,$00,$cc,$30,$c0,$26,$78,$00,$0c,$30,$cc,$02,$78,$06,$00,$3c	; 'S' ($53)
	db	$fc,$00,$30,$4e,$30,$08,$30,$08,$30,$08,$30,$08,$30,$08,$00,$18	; 'T' ($54)
	db	$cc,$00,$cc,$22,$cc,$22,$cc,$22,$cc,$22,$cc,$22,$78,$06,$00,$3c	; 'U' ($55)
	db	$cc,$00,$cc,$22,$cc,$22,$78,$06,$78,$04,$30,$0c,$30,$08,$00,$18	; 'V' ($56)
	db	$c6,$00,$c6,$21,$c6,$21,$d6,$21,$fe,$01,$ee,$11,$c6,$31,$00,$63	; 'W' ($57)
	db	$cc,$00,$cc,$22,$78,$06,$30,$0c,$78,$00,$cc,$30,$cc,$22,$00,$66	; 'X' ($58)
	db	$cc,$00,$cc,$22,$cc,$22,$78,$06,$30,$0c,$30,$08,$30,$08,$00,$18	; 'Y' ($59)
	db	$fc,$00,$0c,$72,$18,$06,$30,$0c,$60,$18,$c0,$30,$fc,$00,$00,$7e	; 'Z' ($5a)
	db	$78,$00,$60,$1c,$60,$10,$60,$10,$60,$10,$60,$10,$78,$00,$00,$3c	; '[' ($5b)
	db	$80,$00,$c0,$00,$60,$00,$30,$00,$18,$00,$0c,$00,$04,$02,$00,$02	; '\' ($5c)
	db	$78,$00,$18,$24,$18,$04,$18,$04,$18,$04,$18,$04,$78,$04,$00,$3c	; ']' ($5d)
	db	$30,$00,$78,$00,$cc,$30,$00,$66,$00,$00,$00,$00,$00,$00,$00,$00	; '^' ($5e)
	db	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$fc,$00,$00,$7e	; '_' ($5f)
	db	$60,$00,$30,$00,$18,$00,$00,$0c,$00,$00,$00,$00,$00,$00,$00,$00	; '`' ($60)
	db	$00,$00,$00,$00,$78,$00,$0c,$30,$7c,$02,$cc,$32,$7c,$02,$00,$3e	; 'a' ($61)
	db	$c0,$00,$c0,$20,$f8,$00,$cc,$30,$cc,$22,$cc,$22,$f8,$06,$00,$7c	; 'b' ($62)
	db	$00,$00,$00,$00,$78,$00,$cc,$30,$c0,$26,$cc,$20,$78,$06,$00,$3c	; 'c' ($63)
	db	$0c,$00,$0c,$02,$7c,$02,$cc,$32,$cc,$22,$cc,$22,$7c,$02,$00,$3e	; 'd' ($64)
	db	$00,$00,$00,$00,$78,$00,$cc,$30,$fc,$02,$c0,$3e,$78,$00,$00,$3c	; 'e' ($65)
	db	$38,$00,$60,$1c,$f8,$00,$60,$1c,$60,$10,$60,$10,$60,$10,$00,$30	; 'f' ($66)
	db	$00,$00,$7c,$00,$cc,$32,$cc,$22,$7c,$02,$0c,$32,$78,$06,$00,$3c	; 'g' ($67)
	db	$c0,$00,$c0,$20,$f8,$00,$cc,$30,$cc,$22,$cc,$22,$cc,$22,$00,$66	; 'h' ($68)
	db	$30,$00,$00,$18,$70,$00,$30,$08,$30,$08,$30,$08,$78,$00,$00,$3c	; 'i' ($69)
	db	$18,$00,$00,$0c,$38,$00,$18,$04,$18,$04,$d8,$04,$70,$0c,$00,$38	; 'j' ($6a)
	db	$c0,$00,$c0,$20,$cc,$20,$d8,$26,$f0,$0c,$d8,$20,$cc,$20,$00,$66	; 'k' ($6b)
	db	$70,$00,$30,$08,$30,$08,$30,$08,$30,$08,$30,$08,$78,$00,$00,$3c	; 'l' ($6c)
	db	$00,$00,$00,$00,$ec,$00,$fe,$00,$d6,$29,$c6,$29,$c6,$21,$00,$63	; 'm' ($6d)
	db	$00,$00,$00,$00,$f8,$00,$cc,$30,$cc,$22,$cc,$22,$cc,$22,$00,$66	; 'n' ($6e)
	db	$00,$00,$00,$00,$78,$00,$cc,$30,$cc,$22,$cc,$22,$78,$06,$00,$3c	; 'o' ($6f)
	db	$00,$00,$f8,$00,$cc,$30,$cc,$22,$f8,$06,$c0,$3c,$c0,$20,$00,$60	; 'p' ($70)
	db	$00,$00,$7c,$00,$cc,$32,$cc,$22,$7c,$02,$0c,$32,$0c,$02,$00,$06	; 'q' ($71)
	db	$00,$00,$00,$00,$b8,$00,$cc,$10,$c0,$26,$c0,$20,$c0,$20,$00,$60	; 'r' ($72)
	db	$00,$00,$00,$00,$7c,$00,$c0,$3e,$78,$00,$0c,$30,$f8,$06,$00,$7c	; 's' ($73)
	db	$60,$00,$60,$10,$f8,$00,$60,$1c,$60,$10,$60,$10,$38,$00,$00,$1c	; 't' ($74)
	db	$00,$00,$00,$00,$cc,$00,$cc,$22,$cc,$22,$cc,$22,$7c,$02,$00,$3e	; 'u' ($75)
	db	$00,$00,$00,$00,$cc,$00,$cc,$22,$cc,$22,$78,$06,$30,$0c,$00,$18	; 'v' ($76)
	db	$00,$00,$00,$00,$c6,$00,$c6,$21,$d6,$21,$fe,$01,$6c,$13,$00,$36	; 'w' ($77)
	db	$00,$00,$00,$00,$cc,$00,$78,$06,$30,$0c,$78,$00,$cc,$30,$00,$66	; 'x' ($78)
	db	$00,$00,$cc,$00,$cc,$22,$cc,$22,$7c,$02,$0c,$32,$78,$06,$00,$3c	; 'y' ($79)
	db	$00,$00,$00,$00,$fc,$00,$18,$66,$30,$0c,$60,$18,$fc,$00,$00,$7e	; 'z' ($7a)
	db	$1c,$00,$30,$0e,$30,$08,$e0,$18,$30,$40,$30,$08,$1c,$00,$00,$0e	; '{' ($7b)
	db	$30,$00,$30,$08,$30,$08,$30,$08,$30,$08,$30,$08,$30,$08,$00,$18	; '|' ($7c)
	db	$e0,$00,$30,$40,$30,$08,$1c,$00,$30,$0e,$30,$08,$e0,$18,$00,$70	; '}' ($7d)
	db	$64,$00,$98,$22,$00,$4c,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; '~' ($7e)
bm_font_2bpp_end
