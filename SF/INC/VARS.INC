
; This file contains various constants used in Star Fox.

; !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
; !! This is advanced stuff, be careful! !!
; !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

; ## other variables ##

; angles
deg360	equ	256
deg180	equ	deg360/2
deg90	equ	deg360/4
deg45	equ	deg360/8
deg22	equ	deg360/16
deg11	equ	deg360/32
deg5	equ	deg360/64
deg270	equ	deg180+deg90
deg0	equ	0
deg120	equ	deg360/3
deg60	equ	deg120/2
deg240	equ	deg120*2
deg300	equ	deg240+deg60

deg135	equ	deg90+deg45
deg225	equ	deg180+deg45
deg315	equ	deg180+deg90+deg45

deg72	equ	deg360/5
deg144	equ	(deg360*2)/5
deg216	equ	(deg360*3)/5
deg288	equ	(deg360*4)/5

wallhgt	equ	120
walldist	equ	60+10

; processor flags
           ;nvmxdizc
p_n		equ	10000000b ; $80/#128
p_v		equ	01000000b ; $40/#64
p_a		equ	00100000b ; $20/#32
p_x		equ	00010000b ; $10/#16
p_d		equ	00001000b ; $8/#8
p_int	equ	00000100b ; $4/#4
p_z		equ	00000010b ; $2/#2
p_c		equ	00000001b ; $1/#1

;Key pad Codes		(ends in l = in contl0)
Key_al		equ	$80
Key_b		equ	$80
key_xl		equ	$40
key_y		equ	$40
key_start	equ	$10
key_select	equ	$20
key_leftl	equ	$20
key_rightl	equ	$10
key_jup		equ	$08
key_jdown	equ	$04
key_jleft	equ	$02
key_jright	equ	$01

pad_B		equ	1<<15
pad_Y		equ	1<<14
pad_SELECT	equ	1<<13
pad_START	equ	1<<12
pad_UP		equ	1<<11
pad_DOWN	equ	1<<10
pad_LEFT	equ	1<<9
pad_RIGHT	equ	1<<8
pad_A		equ	1<<7
pad_X		equ	1<<6
pad_TLEFT	equ	1<<5
pad_TRIGHT	equ	1<<4

padl_B		equ	pad_B>>8
padl_Y		equ	pad_Y>>8
padl_SELECT	equ	pad_SELECT>>8
padl_START	equ	pad_START>>8
padl_UP		equ	pad_UP>>8
padl_DOWN	equ	pad_DOWN>>8
padl_LEFT	equ	pad_LEFT>>8
padl_RIGHT	equ	pad_RIGHT>>8
padl_A		equ	pad_A
padl_X		equ	pad_X
padl_TLEFT	equ	pad_TLEFT
padl_TRIGHT	equ	pad_TRIGHT

; NTT Data Pad key codes
key_0			equ	$0001
key_1			equ	$0002
key_2			equ	$0004
key_3			equ	$0008
key_4			equ	$0010
key_5			equ	$0020
key_6			equ	$0040
key_7			equ	$0080
key_8			equ	$0100
key_9			equ	$0200
key_star		equ	$0400
key_pound		equ	$0800
key_period		equ	$1000
key_clear		equ	$2000
key_hangup		equ	$8000

NULL	equ	0

;Game limit vars --------------------------------------
number_al	equ	70	;Max aliens
number_zb	equ	70	;Max z srot blocks

;Base addresses for RAM alocation -----------------
zmempt	=	0		;zero page
wmempt	=	$300	;work space
xmempt	=	$7e2000	;extended RAM
xxmempt	=	$7f0000	;extended RAM
zmmempt	=	$700000
mmempt	=	$700200
bitmapbase	equ	$700000

WM	equ	$ffff	; wordmask
BM	equ	$ff		; bytemask
K	equ	1024


gameNum_col		equ	28
gameNum_row		equ	24

vchr_base1		equ	0
vsc_base1		equ	22*k/2
vchr_base2		equ	24*k/2
vchr_physback	equ	40*k/2
vchr_logback	equ	46*k/2
vobj_base		equ	52*k/2
vsc_base2		equ	56*k/2
bg2offsets		equ	vsc_base1+32*28

num_col		equ	28
num_row		equ	24
char_size	equ	32
col_size	equ	char_size*num_row
usedchar	equ	col_size*num_col
pal3d		equ	7



;alien flags (al_flags) -------
afexp		equ	1	;Exploding
afInRngPl	equ	2	;In Range of player
afLeftPl	equ	4	;Left of player
afFrontPl	equ	8	;Infront of Player
afInviewPl	equ	16	;Inview of player
afhit		equ	32	;was hit/ shot/blasted/bumped
afonfire	equ	64	;on fire

;alien type flags (al_type) ---
atgnd		equ	1	;ground object
atmissile	equ	2	;Is misslie
atlaser		equ	4	;Is laser bolt
atzremove	equ	8	;remove when behind
atnuked		equ	16	;if hit by nuke explosion.
atpath30	equ	128	;path runs at 30fps (0.5x rate) in SPEED_MODE=1

;player machine flags (macflags 16 bit)
MACFEXISTS	equ	1
MACFRELAXIS	equ	2


; planets.asm
num_routes	equ	4


; main
SPACE_MODE	equ	1
WATER_MODE	equ	2

xhdma_max	equ	5*K

mapbase		=	$58000
mapbase2	=	$d8000


HF1	equ	1<<0
HF2	equ	1<<1
HF3	equ	1<<2
HF4	equ	1<<3
HF5	equ	1<<4
HF6	equ	1<<5
HF7	equ	1<<6
HF8	equ	1<<7

; continue.asm
; Character mugshot list

friend_fox		equ	0
friend_rabbit 	equ	1
friend_falcon 	equ	2
friend_frog		equ	3
friend_pepper 	equ	4
friend_andross 	equ	5
friend_anyone 	equ	6

friend_fox3		equ	0+128
friend_rabbit3 	equ	1+128
friend_falcon3 	equ	2+128
friend_frog3	equ	3+128
friend_pepper3 	equ	4+128
friend_andross3 equ	5+128
friend_anyone3 	equ	6+128

; FACE.CGX Frame Index
; Comms window open animation
face_frame0		equ	0 ;facedata&WM
face_frame1		equ	1 ;facedata&WM+640
face_frame2		equ	2
face_frame3		equ	3
face_frame4		equ	4

; Characters
face_fox1		equ	5
face_fox2		equ	6
face_peppy1		equ	7
face_peppy2		equ	8
face_falco1		equ	9
face_falco2		equ	10
face_slippy1	equ	11
face_slippy2	equ	12
face_pepper1	equ	13
face_pepper2	equ	14
face_andross1	equ	15
face_andross2	equ	16

;Comms Static
face_anyone		equ	17

; sprites.asm
spradd	equ	128	;((24*28)-512+2)

; Include master configuration file
	include	CONFIG\CONFIG.INC

; trans
gamechar_size	equ	32
gamemdm		equ	1+32
gameStRow		equ	2
	IFNE	UNIFIED_BUILD
; Unified build: define non-colliding constants for Standard 224x192, Half-Res 224x96,
; Half-Res Wide Zoom 256x100, and Full-Res 256x224 simultaneously.
hrNum_col_96		equ	gameNum_col		; 28
hrNum_col_100		equ	32
marioNum_row_96		equ	12
marioNum_row_100	equ	13
marioVis_rows_96	equ	96
marioVis_rows_100	equ	100
hrStart_V_96		equ	16
hrStart_V_100		equ	12
hrNum_col		equ	32
marioNum_row		equ	13
marioVis_rows		equ	100
hrStart_V		equ	12
gamemdm_half		equ	1
marioBMPSZ		equ	hrNum_col_100*marioNum_row_100*gamechar_size
mario_col_stride	equ	512
gameVW_Pos_hrw		equ	212
gameVW_Pos_192		equ	(8*gameStRow+8*gameNum_row)-2
gameVW_Pos		equ	gameVW_Pos_192
fullNum_col		equ	32
fullNum_row		equ	28
gamemdm_full		equ	1+4+32			; $25: 4bpp + HT=%11 (SCMR OBJ 256x256)
fullBMPSZ		equ	fullNum_col*fullNum_row*gamechar_size	; 28,672 B ($7000)
bitmap_obj		equ	28*K			; $70:7000..$70:EFFF (SCBR=$1C)
vsc_base1_full		equ	36*K/2			; VRAM word $4800
bg2offsets_full		equ	vsc_base1_full+32*28	; VRAM word $4B80
gameVW_Pos_full		equ	225			; V-IRQ at VBlank line 225 when w_fullres=1
ztab_zoom_bank		equ	41			; Bank 41 ($29) ztab_zoom @ $92B4
	ELSEIF
	IFNE	HALF_RES_30FPS
	IFNE	HALF_RES_WIDE
hrNum_col	equ	32
marioNum_row	equ	13
marioVis_rows	equ	100
hrStart_V	equ	12
gamemdm_half	equ	1
marioBMPSZ	equ	hrNum_col*marioNum_row*gamechar_size
mario_col_stride equ	512
gameVW_Pos	equ	212
gameVW_Pos_192	equ	(8*gameStRow+8*gameNum_row)-2
ztab_zoom_bank	equ	41		; Bank 41 ($29) ztab_zoom @ $92B4
	ELSEIF
hrNum_col	equ	gameNum_col
marioNum_row	equ	12
marioVis_rows	equ	96
gamemdm_half	equ	1
marioBMPSZ	equ	gameNum_col*marioNum_row*gamechar_size
mario_col_stride equ	512
	IFNE	EXTENDED_BLANK_188
gameVW_Pos	equ	(8*gameStRow+8*gameNum_row)-4
gameVW_Pos_192	equ	(8*gameStRow+8*gameNum_row)-4
	ELSEIF
gameVW_Pos	equ	(8*gameStRow+8*gameNum_row)-2
gameVW_Pos_192	equ	(8*gameStRow+8*gameNum_row)-2
	ENDC
	ENDC
	ELSEIF
	IFNE	FULL_RES_256X224
fullNum_col		equ	32
fullNum_row		equ	28
gamemdm_full		equ	1+4+32		; $25: 4bpp + HT=%11 (SCMR OBJ 256x256)
fullBMPSZ		equ	fullNum_col*fullNum_row*gamechar_size	; 28,672 B ($7000)
bitmap_obj		equ	28*K		; $70:7000..$70:EFFF (SCBR=$1C, active $7000..$E7FF)
vsc_base1_full		equ	36*K/2		; VRAM word $4800 (36..38 KB)
bg2offsets_full		equ	vsc_base1_full+32*28	; VRAM word $4B80
gameVW_Pos_full		equ	225		; V-IRQ at VBlank line 225 when m_fullres=1
ztab_zoom_bank		equ	41		; Bank 41 ($29) ztab_zoom @ $92B4
	ENDC
	IFNE	MODE3_256X224_8BPP
	include	DATA\BG4\BG4IDS.INC
m3Num_col		equ	32
m3Num_row		equ	VIEWPORT_ROWS	; 24 = 256x192 (48 KB VRAM, 64 KB SRAM)
gamemdm_m3		equ	3+32		; $23: 8bpp (MD=%11) + 192px col-major (HT=%10)
m3BMPSZ			equ	m3Num_col*m3Num_row*64	; 49,152 B ($C000)
bitmap_m3		equ	16*K		; $70:4000..$70:FFFF (SCBR=$10, 48 KB)
vchr_m3_bg1		equ	0		; VRAM $0000..$BFFF (word $0000..$5FFF, 48 KB)
vsc_m3_bg1		equ	48*K/2		; VRAM $C000..$C7FF (word $6000, BG1SC=$60, BG3SC=$60)
bg2offsets_m4		equ	vsc_m3_bg1+32*28 ; VRAM $C700 (word $6380, row 28 Mode 4 V-OPT table!)
vchr_m4_bg2		equ	50*K/2		; VRAM $C800..$DFFF (word $6400; BG12NBA=$60 -> tiles 128..!)
vsc_m4_bg2_8k		equ	52*K/2		; VRAM $D000..$EFFF (word $6800, BG2SC=$6B 64x64)
vsc_m4_bg2_4k		equ	56*K/2		; VRAM $E000..$EFFF (word $7000, BG2SC=$71 64x32 / $72 32x64)
vobj_m3_base		equ	60*K/2		; VRAM $F000..$FFFF (word $7800, 4 KB = 128 tiles)
ztab_zoom_bank		equ	41		; Bank 41 ($29) ztab_zoom @ $92B4
	ENDC
	IFNE	HIRES_512X384
	include	DATA\BG5\BG5IDS.INC
h5Num_col		equ	32
h5Num_row		equ	24		; 256x192 per pass x 2 = 512x192/field (512x384i)
gamemdm_h5		equ	1+4+32		; $25: 4bpp + HT=%11 (SCMR OBJ 256x256)
bitmap_h5		equ	28*K		; $70:7000..$70:EFFF (SCBR=$1C, 32 KB SCMR OBJ)
vchr_h5_bg1_top		equ	0		; VRAM $0000..$5FFF (word $0000, 24 KB, BG12NBA=$60)
vchr_h5_bg1_bot		equ	24*K/2		; VRAM $6000..$BFFF (word $3000, 24 KB, BG12NBA=$63)
vsc_h5_bg1		equ	48*K/2		; VRAM $C000..$C7FF (word $6000, BG1SC=$60)
vsc_h5_bg2		equ	50*K/2		; VRAM $C800..$CFFF (word $6400, BG2SC=$64, 32x32)
vchr_h5_bg2		equ	52*K/2		; VRAM $D000..$DFFF (word $6800, 4 KB = 128 16x8 pairs)
vobj_h5_base		equ	60*K/2		; VRAM $F000..$FFFF (word $7800, 4 KB, OBSEL=$03 Table 1 tiles $80..$FF)
pal3d_h5		equ	2		; BG1 sub-palette 2 = CGRAM 32..47 (BG2 owns 0..31)
ztab_zoom_bank		equ	41		; Bank 41 ($29) ztab_zoom @ $92B4
	ENDC
	IFNE	EXTENDED_BLANK_188
gameVW_Pos		equ	(8*gameStRow+8*gameNum_row)-4
	IFNE	FULL_RES_256X224
gameVW_Pos_192		equ	(8*gameStRow+8*gameNum_row)-4
	ENDC
	ELSEIF
gameVW_Pos		equ	(8*gameStRow+8*gameNum_row)-2
	IFNE	FULL_RES_256X224
gameVW_Pos_192		equ	(8*gameStRow+8*gameNum_row)-2
	ENDC
	ENDC
	ENDC
	ENDC
gamemtrans		equ	((262-gameVW_Pos+8*gameStRow)*170)&(-30)
gameBMPSZ		equ	gameNum_col*gameNum_row*gamechar_size
		ifge	gamemtrans-gameBMPSZ
gamemaxtrans	equ	gameBMPSZ/2
		elseif
gamemaxtrans	equ	gamemtrans
		endc
gametranlen1    equ gameBMPSZ/2+448
gametranlen2    equ gameBMPSZ/2-448
paltranlen1	equ	(gamemaxtrans*3)/4
paltranlen2	equ	gamemaxtrans-paltranlen1

	IFNE	SRAM_DB
bitmap2		equ	16*K		; $70:4000..$70:93FF (21 KB, SCBR=$10)
bitmap1		equ	bitmap2+gameBMPSZ ; $70:9400..$70:E7FF (21 KB, SCBR=$25)
dec_base	equ	bitmap2		; decrunch buffer at $70:4000 (below bitmap1; 3D/DMA idle during decrunch)
marioram_end	equ	bitmap2		; Mario RAM variables end before $70:4000
	IFNE	HALF_RES_30FPS
hr_hrobj_base	equ	53*K		; $70:D400..$70:EFFF (7 KB, SCBR=$35, disjoint from bitmap1/2)
	ENDC
	ELSEIF
bitmap1		equ	(52*K)-gameBMPSZ ; set to 48 to reserve 4kb for save data
	IFNE	MODE3_256X224_8BPP
dec_base	equ	bitmap_m3	; $70:4000 (14KB decrunch fits cleanly below bitmap1=$7C00 & above mvars=$2DAA)
	ELSEIF
	IFNE	HIRES_512X384
dec_base	equ	16*K		; $70:4000 (12KB below bitmap_h5=$7000 & above mvars)
	ELSEIF
dec_base	equ	bitmap1-K	; decrunch buffer is 1kb before bitmap
	ENDC
	ENDC
marioram_end	equ	dec_base
	IFNE	HALF_RES_30FPS
hr_hrobj_base	equ	$b400
	ENDC
	ENDC

; irq vars
tm_planets	equ	8
tm_fox		equ	10
tm_fox2		equ	12
tm_fox3		equ	14
tm_planets2	equ	34


	TIME	_TIME
_HOUR	=	_TIME>>24&$FF
_MIN	=	_TIME>>16&$FF
_SEC	=	_TIME>>8&$FF

; Fix vanilla bug: incorrect FPS computation if PAL == 1
	IFEQ	PAL	; if NTSC
consoleframerate	equ	60	; NTSC = 60 frames/sec
	ELSEIF	; if PAL
consoleframerate	equ	50	; PAL = 50 frames/sec
	ENDC

; Derived Focal Zoom & Anamorphic Widescreen constants (from GAME.INC)
	IFNE	ZOOM_FOCAL&1
	fail
	ENDC
	IFLT	ZOOM_FOCAL-256
	fail
	ENDC
	IFGT	ZOOM_FOCAL-382
	fail
	ENDC
	IFLT	WS_SCALE_NUM-10
	fail
	ENDC
	IFGT	WS_SCALE_NUM-15
	fail
	ENDC

ZOOM_NEAR_Z	equ	ZOOM_FOCAL+2		; Fast-path near-Z cutoff (> ZOOM_FOCAL)
ZOOM_HALF	equ	ZOOM_FOCAL/2		; Half focal length (msprite_rot fallback)
ZOOM_EXTRA_Q16	equ	(ZOOM_FOCAL-256)*256	; fmult delta (1 + ZOOM_EXTRA_Q16/65536 = ZOOM_FOCAL/256)
ZOOM_DELTA_HALF	equ	(ZOOM_FOCAL-256)/2	; 65816 projectlog_zoom_l delta (/128)



