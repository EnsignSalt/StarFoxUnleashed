
mnograd
	lms	r7,[m_viewposx]
	with	r7
	asr
	from	r7
	asr
	asr
 
	iwt	r7,#128
	add	r7
	
	lms	r6,[m_scrollxoff]
	add	r6

	ibt	r6,#1
	miwt	r10,(bg_scrollbuffer)&WM
	miwt	r12,224
	mcache
	move	r13,r15
	from	r6
	stb	[r10]
	inc	r10
	stb	[r10]
	inc	r10
	swap
	stb	[r10]
	inc	r10
	loop
	swap

	stop
	nop

mrotplanet
	ibt	r1,#0
	ibt	r2,#0
	lms	r3,[m_viewposx]
	move	r0,r3		;rotating
	not	r0
	asr
	asr
	asr
	asr
	asr
	asr
	asr

	IFNE	UNIFIED_BUILD
	lms	r3,[m_widescreen]
	with	r3
	lob
	beq	.mrp_nows
	nop
	mws_scale_r0	r3
.mrp_nows
	ENDC

	to	r3
	hib
	with	r3
	sex
	to	r4
	lob
	with	r4
	swap

	ibt	r5,#0
	lms	r7,[m_y1]
	with	r7
	asr
	with	r7
	asr
	with	r7
	asr
	lms	r6,[m_scrollxoff]
	with	r7
	add	r6  
	ibt	r6,#1
	miwt	r9,(bg_scrollbuffer+112*3)&WM
	miwt	r10,(bg_scrollbuffer+111*3+2)&WM
	miwt	r12,112
	mcache
	move	r13,r15
.lp	with	r2
	add	r4
	with	r1
	adc	r3
	from	r1
	add	r5

	not	r0
	add	r7
	from	r6
	stb	[r9]		;control byte
	inc	r9
	stb	[r9]
	inc	r9
	swap
	stb	[r9]
	inc	r9
	swap

	sub	r7
	not	r0
	add	r7
	swap
	stb	[r10]		;control byte
	dec	r10
	swap
	stb	[r10]
	dec	r10
	from	r6
	stb	[r10]
	dec	r10

	loop
	nop

	stop
	nop

mtunnelgrad
	ibt	r1,#0
	ibt	r2,#0
	lms	r3,[m_viewposx]
	move	r0,r3
	add	r3	
	add	r3
	add	r3
	with	r3
	asr	
	with	r3
	asr	
	add	r3

	IFNE	UNIFIED_BUILD
	lms	r3,[m_widescreen]
	with	r3
	lob
	beq	.mtg_nows
	nop
	mws_scale_r0	r3
.mtg_nows
	ENDC

	to	r3
	hib
	with	r3
	sex
	to	r4
	lob
	with	r4
	swap

	miwt	r5,128
	ibt	r6,#1
	miwt	r9,(bg_scrollbuffer+112*3)&WM
	miwt	r10,(bg_scrollbuffer+112*3)&WM
	miwt	r12,112
	mcache
	move	r13,r15
.lp	with	r2
	add	r4
	with	r1
	adc	r3
	from	r1
	add	r5

	from	r6
	stb	[r9]
	inc	r9
	stb	[r9]
	swap
	inc	r9
	stb	[r9]
	inc	r9

	dec	r10
	stb	[r10]
	swap
	dec	r10
	stb	[r10]
	dec	r10
	from	r6
	stb	[r10]

	loop
	nop

	stop
	nop

mwibbletunnel
	ibt	r1,#0
	ibt	r2,#0
	lms	r3,[m_viewposx]
	move	r0,r3
	add	r3	
	add	r3
	add	r3
	with	r3
	asr	
	with	r3
	asr	
	add	r3
	IFNE	UNIFIED_BUILD
	lms	r3,[m_widescreen]
	with	r3
	lob
	beq	.mwt_nows
	nop
	mws_scale_r0	r3
.mwt_nows
	ENDC
	to	r3
	hib
	with	r3
	sex
	to	r4
	lob
	with	r4
	swap


	iwt	r5,#128
	ibt	r6,#1
	iwt	r9,#(bg_scrollbuffer+112*3)&WM
	iwt	r10,#(bg_scrollbuffer+112*3)&WM

	ibt	r7,#watersinetab>>16
	from	r7
	romb

	lms	r7,[m_sineoffset]
	dec	r7
	bpl	.kk
	nop
	iwt	r13,#watersinetabend-watersinetab
	with	r7
	add	r13
.kk	sms	[m_sineoffset],r7

	iwt	r14,#watersinetab&WM
	with	r14
	add	r7

	to	r8			;r8=sine value offset
	getb
	with	r8
	sex
	ibt	r13,#0
	iwt	r12,#112
	mcache
.lp
	with	r2
	add	r4
	with	r1
	adc	r3
	from	r1
	add	r5

	swap
	dec	r10
	stb	[r10]
	swap
	dec	r10
	stb	[r10]
	dec	r10
	from	r6
	stb	[r10]

;----------------------------------------
	dec	r13			;get new sine value?
	bpl	.noinc
	nop
	inc	r14
	to	r8			;r8=sine value offset
	getb
	with	r8
	sex
	ibt	r13,#112
	with	r13
	sub	r12
	with	r13
	lsr
	with	r13
	lsr
	with	r13
	lsr
.noinc

	move	r11,r14
	iwt	r14,#wsctab&WM
	with	r14
	add	r12
	to	r6
	getb
	move	r14,r11
	with	r6
	sex
	move	r11,r8
	moves	r6,r6
	beq	.no
	nop
.kklp	with	r11
	div2
	dec	r6
	bne	.kklp
	nop
.no
	add	r11

	ibt	r6,#1
	from	r6
	stb	[r9]
	inc	r9
	stb	[r9]
	swap
	inc	r9
	stb	[r9]
	inc	r9
;----------------------------------------

	dec	r12
	bne	.lp
	nop

	stop
	nop





bholelimit equ	$a0
mbhole
	lms	r0,[testk3]
	dec	r0
	bne	.ok
	sbk
	lms	r0,[testk4]
	mneg	r0
	sbk
	iwt	r0,#bholelimit*2
	sms	[testk3],r0
.ok
	lms	r1,[testk4]
	lms	r0,[testk2]
	add	r1
	sbk
	move	r3,r0
	add	r3	
	add	r3
	add	r3
	with	r3
	asr	
	with	r3
	asr	
	add	r3

	ibt	r1,#0
	ibt	r2,#0

	to	r3
	hib
	with	r3
	sex
	to	r4
	lob
	with	r4
	swap


	ibt	r0,#bholetab>>16
	romb
	lms	r0,[testk]
	add	#3
	ibt	r6,#bholetabend-bholetab
	cmp	r6
	blt	.kk
	nop
	sub	r6
.kk	sbk

	iwt	r14,#bholetab&WM
	with	r14
	add	r0

	miwt	r5,512

	miwt	r7,bg_scrollbuffer+112*3
	miwt	r8,bg_scrollbuffer+112*3
	ibt	r9,#1

	lms	r11,[m_scrollxoff]

	iwt	r12,#112
	cache
	move	r13,r15
.lp
	with	r2
	add	r4
	with	r1
	adc	r3
	from	r1
	to	r6
	add	r5

	getb
	inc	r14
	sex
	add	r6
	add	r11		;scroll offset

	from	r9
	stb	[r8]
	inc	r8
	stb	[r8]
	swap
	inc	r8
	stb	[r8]
	inc	r8

	dec	r7
	stb	[r7]
	dec	r7
	swap
	stb	[r7]
	dec	r7
	from	r9
	stb	[r7]

	loop
	nop

	stop
	nop


	IFEQ	1

mbholescaledown
	lms	r0,[testk3]
	dec	r0
	bne	.ok
	sbk
	lms	r0,[testk4]
	mneg	r0
	sbk
	iwt	r0,#bholelimit*2
	sms	[testk3],r0
.ok
	lms	r1,[testk4]
	lms	r0,[testk2]
	add	r1
	sbk
	move	r3,r0
	add	r3	
	add	r3
	add	r3
	with	r3
	asr	
	with	r3
	asr	
	add	r3

	ibt	r1,#0
	ibt	r2,#0

	to	r3
	hib
	with	r3
	sex
	to	r4
	lob
	with	r4
	swap


	ibt	r0,#bholetab>>16
	romb
	lms	r0,[testk]
	add	#3
	ibt	r6,#bholetabend-bholetab
	cmp	r6
	blt	.kk
	nop
	sub	r6
.kk	sbk

	iwt	r14,#bholetab&WM
	with	r14
	add	r0

	miwt	r5,512

	miwt	r7,bg_scrollbuffer+112*3
	miwt	r8,bg_scrollbuffer+112*3
	ibt	r9,#1

	lms	r10,[m_y1]
	lms	r11,[m_scrollxoff]

	iwt	r12,#112
	cache
	move	r13,r15
.lp
	with	r2
	add	r4
	with	r1
	adc	r3
	from	r1
	to	r6
	add	r5

	getb
	inc	r14
	sex
	add	r6
	add	r11		;scroll offset

	mtest	r0
	beq	.sk
	nop
	bpl	.pos
	nop
.min	with	r0
	add	r10
	bmi	.sk
	nop
	ibt	r0,#0
	bra	.sk
	nop
.pos	with	r0
	sub	r10
	bpl	.sk
	nop
	ibt	r0,#0
.sk
	iwt	r0,#0
	from	r9
	stb	[r8]
	inc	r8
	stb	[r8]
	swap
	inc	r8
	stb	[r8]
	inc	r8

	dec	r7
	stb	[r7]
	dec	r7
	swap
	stb	[r7]
	dec	r7
	from	r9
	stb	[r7]

	loop
	nop

	stop
	nop

	ENDC


watersinetab
	db	-20,-19,-18,-17,-14,-10,-6,-2
	db	2,6,10,14,17,18,19,20,20,19,18,17,14,10,6,2
	db	-2,-6,-10,-14,-17,-18,-19,-20
watersinetabend
	db	-20,-19,-18,-17,-14,-10,-6,-2
	db	2,6,10,14,17,18,19,20,20,19,18,17,14,10,6,2
	db	-2,-6,-10,-14,-17,-18,-19,-20
	db	-20,-19,-18,-17,-14,-10,-6,-2
	db	2,6,10,14,17,18,19,20,20,19,18,17,14,10,6,2
	db	-2,-6,-10,-14,-17,-18,-19,-20
	db	-20,-19,-18,-17,-14,-10,-6,-2
	db	2,6,10,14,17,18,19,20,20,19,18,17,14,10,6,2
	db	-2,-6,-10,-14,-17,-18,-19,-20
	db	-20,-19,-18,-17,-14,-10,-6,-2
	db	2,6,10,14,17,18,19,20,20,19,18,17,14,10,6,2
	db	-2,-6,-10,-14,-17,-18,-19,-20
	db	-20,-19,-18,-17,-14,-10,-6,-2
	db	2,6,10,14,17,18,19,20,20,19,18,17,14,10,6,2
	db	-2,-6,-10,-14,-17,-18,-19,-20
	db	-20,-19,-18,-17,-14,-10,-6,-2
	db	2,6,10,14,17,18,19,20,20,19,18,17,14,10,6,2
	db	-2,-6,-10,-14,-17,-18,-19,-20

bholetab
	db	-20,-20,-20,-20,-19,-19,-19,-18,-18,-17,-16,-15,-14,-13,-11,-9,-7,-5,-3,-1
	db	2,4,6,8,11,13,14,15,16,17,18,18,19,19,19,20,20,20,20
	db	19,19,19,18,18,17,16,15,14,12,11,8,6,4,2
	db	-1,-3,-5,-7,-9,-11,-13,-14,-15,-16,-17,-18,-18,-19,-19,-19
bholetabend
	db	-20,-20,-20,-20,-19,-19,-19,-18,-18,-17,-16,-15,-14,-13,-11,-9,-7,-5,-3,-1
	db	2,4,6,8,11,13,14,15,16,17,18,18,19,19,19,20,20,20,20
	db	19,19,19,18,18,17,16,15,14,12,11,8,6,4,2
	db	-1,-3,-5,-7,-9,-11,-13,-14,-15,-16,-17,-18,-18,-19,-19,-19
	db	-20,-20,-20,-20,-19,-19,-19,-18,-18,-17,-16,-15,-14,-13,-11,-9,-7,-5,-3,-1
	db	2,4,6,8,11,13,14,15,16,17,18,18,19,19,19,20,20,20,20
	db	19,19,19,18,18,17,16,15,14,12,11,8,6,4,2
	db	-1,-3,-5,-7,-9,-11,-13,-14,-15,-16,-17,-18,-18,-19,-19,-19
	db	-20,-20,-20,-20,-19,-19,-19,-18,-18,-17,-16,-15,-14,-13,-11,-9,-7,-5,-3,-1
	db	2,4,6,8,11,13,14,15,16,17,18,18,19,19,19,20,20,20,20
	db	19,19,19,18,18,17,16,15,14,12,11,8,6,4,2
	db	-1,-3,-5,-7,-9,-11,-13,-14,-15,-16,-17,-18,-18,-19,-19,-19

wsctab	rept	8
	db	2,2,2,2,2,2,2,2,2,2
	endr
	db	2,2,2,2,2,2,2
	db	2,2,2,2,2,2,2
	db	3,3,3,3,3,3,3
	db	4,4,4,4,4,4,4
	db	5,5,6,6
	rept	8
	db	6
	endr

	IFNE	HALF_RES_30FPS
; Clear 28 columns x 384 B (12 tiles), skipping +128 B unused rows per column
mclrfull_halfres
	miwt	r1,bitmap1
	ibt	r2,#gameNum_col
	miwt	r3,128
	mcache
.col_lp
	sub	r0
	ibt	r12,#marioNum_row
	move	r13,r15
	REPT	15
	stw	[r1]
	inc	r1
	inc	r1
	ENDR
	stw	[r1]
	inc	r1
	loop
	inc	r1
	with	r1
	add	r3
	dec	r2
	bne	.col_lp
	nop
	stop
	nop
	ENDC

	IFNE	FULL_RES_256X224
; Clear active quadrants of 256x224 SCMR OBJ bitmap ($70:7000..$C7FF + $70:D000..$E7FF = 28,672 B)
; Skips unused Q2/Q3 bottom gaps ($C800..$CFFF and $E800..$EFFF = 4 KB saved!).
mclrfull_obj
	sub	r0
	miwt	r1,bitmap_obj
	miwt	r12,704			; Q0+Q1+Q2 active ($7000..$C7FF = 22,528 B)
	mcache
	move	r13,r15
	REPT	15
	stw	[r1]
	inc	r1
	inc	r1
	ENDR
	stw	[r1]
	inc	r1
	loop
	inc	r1
	miwt	r1,bitmap_obj+$6000	; Q3 active ($D000..$E7FF = 6,144 B; skips $C800..$CFFF!)
	miwt	r12,192
	move	r13,r15
	REPT	15
	stw	[r1]
	inc	r1
	inc	r1
	ENDR
	stw	[r1]
	inc	r1
	loop
	inc	r1
	stop
	nop

; 4-quadrant SCMR OBJ portrait copy (4 cols x 5 rows from column-major facedata)
; In: m_bigx = tile X (0..28), m_bigy = pixel Y (multiple of 8), m_faceptr = facedata offset
mcopyface_obj
	sub	r0
	ramb
	ibt	r0,#facedata>>16
	romb

	lms	r4,[m_bigx]		; tx
	lms	r0,[m_bigy]
	lsr
	lsr
	lsr
	move	r6,r0			; ty0 = bigy >> 3
	lms	r14,[m_faceptr]
	IFNE	UNIFIED_BUILD
	miwt	r0,facedata_ws&WM
	from	r14
	cmp	r0
	bcc	.cfobj_full4
	nop
	; Widescreen 22x40 (x=10..31): skip col 0 (x=0..7), mask x=8..9 on col 1!
	miwt	r0,160
	with	r14
	add	r0
	inc	r4			; tx + 1 (start at col 1 = x=8..15)
	ibt	r3,#3			; 3 tile columns (cols 1..3)
	ibt	r7,#1			; mask first drawn column (preserve x=8..9)
	bra	.cfobj_start
	nop
.cfobj_full4
	ibt	r3,#4			; 4 tile columns
	ibt	r7,#0			; all 4 columns opaque
.cfobj_start
	ELSEIF
	ibt	r3,#4			; 4 tile columns
	ENDC
	mcache
.cfobj_col
	move	r5,r6			; ty = ty0
	ibt	r2,#5			; 5 tile rows per column
.cfobj_row
	ibt	r0,#16
	and	r5
	bne	.cfobj_qy1
	nop
	miwt	r1,bitmap_obj
	bra	.cfobj_qy_ok
	nop
.cfobj_qy1
	miwt	r1,bitmap_obj+$4000
.cfobj_qy_ok
	ibt	r0,#16
	and	r4
	beq	.cfobj_qx_ok
	nop
	miwt	r0,$2000
	with	r1
	add	r0
.cfobj_qx_ok
	ibt	r0,#15
	and	r5
	swap
	add	r0
	with	r1
	add	r0
	ibt	r0,#15
	and	r4
	add	r0
	add	r0
	add	r0
	add	r0
	add	r0
	with	r1
	add	r0

	IFNE	UNIFIED_BUILD
	from	r7
	and	r7
	beq	.cfobj_opaque
	nop
	miwt	r8,$c0c0		; preserve existing 3D pixels in x=8..9 (bits 7..6)
	ibt	r12,#16			; 16 words = 32 B tile
	move	r13,r15
.cfobj_tile_mask
	getb
	inc	r14
	getbh
	inc	r14
	move	r9,r0
	ldw	[r1]
	and	r8
	or	r9
	stw	[r1]
	inc	r1
	loop
	inc	r1
	bra	.cfobj_tile_done
	nop
.cfobj_opaque
	ENDC
	ibt	r12,#16			; 16 words = 32 B tile
	move	r13,r15
.cfobj_tile
	getb
	inc	r14
	getbh
	inc	r14
	stw	[r1]
	inc	r1
	loop
	inc	r1
.cfobj_tile_done

	inc	r5
	dec	r2
	bne	.cfobj_row
	nop

	IFNE	UNIFIED_BUILD
	ibt	r7,#0			; remaining columns (2..3) are fully opaque
	ENDC
	inc	r4
	dec	r3
	bne	.cfobj_col
	nop

	stop
	nop
	ENDC

	IFNE	SINGLE_VBLANK_DMA
	IFNE	UNIFIED_BUILD
mclrfull
	lms	r0,[m_clrbitmaps]
	lob
	beq	.noclr_full
	nop
	lms	r0,[m_fullres]
	lob
	beq	.mcf_u_notfr
	nop
	miwt	pc,mclrfull_obj
	nop
.mcf_u_notfr
	lms	r0,[m_halfres]
	lob
	mlbne	mclrfull_halfres
	sub	r0
	miwt	r1,bitmap1
	miwt	r12,gameBMPSZ/32
	bra	.mclrfull_go
	nop
	ELSEIF
	IFNE	HALF_RES_30FPS
mclrfull
	lms	r0,[m_clrbitmaps]
	lob
	beq	.noclr_full
	nop
	lms	r0,[m_halfres]
	lob
	bne	mclrfull_halfres
	nop
	sub	r0
	miwt	r1,bitmap1
	miwt	r12,gameBMPSZ/32
	bra	.mclrfull_go
	nop
	ELSEIF
mclrfull
	lms	r0,[m_clrbitmaps]
	lob
	beq	.noclr_full
	nop
	IFNE	FULL_RES_256X224
	lms	r0,[m_fullres]
	lob
	beq	.mcf_192
	nop
	miwt	pc,mclrfull_obj
	nop
.mcf_192
	ENDC
	IFNE	MODE3_256X224_8BPP
	lms	r0,[m_mode3]
	lob
	beq	.mcf_m3_192
	nop
	miwt	pc,mclrfull_m3
	nop
.mcf_m3_192
	ENDC
	IFNE	HIRES_512X384
	lms	r0,[m_hires]
	lob
	beq	.mcf_h5_192
	nop
	miwt	pc,mclrfull_h5
	nop
.mcf_h5_192
	ENDC
	sub	r0
	miwt	r1,bitmap1
	miwt	r12,gameBMPSZ/32
	ENDC
	ENDC
.mclrfull_go
	mcache
	move	r13,r15
	REPT	15
	stw	[r1]
	inc	r1
	inc	r1
	ENDR
	stw	[r1]
	inc	r1
	loop
	inc	r1
.noclr_full
	stop
	nop
	ENDC

	IFNE	MODE3_256X224_8BPP
; Clear Mode 3 8bpp 256x192 column-major bitmap ($70:4000..$70:FFFF = 49,152 B = 1536 x 32 B)
mclrfull_m3
	sub	r0
	miwt	r1,bitmap_m3
	miwt	r12,m3BMPSZ/32
	mcache
	move	r13,r15
	REPT	15
	stw	[r1]
	inc	r1
	inc	r1
	ENDR
	stw	[r1]
	inc	r1
	loop
	inc	r1
	stop
	nop

; 8bpp 192px column-major portrait copy (4 cols x 5 rows from 4bpp facedata -> Bank 7 $71..$7F, 0=transparent)
; In: m_bigx = tile X (0..28), m_bigy = pixel Y (multiple of 8), m_faceptr = facedata offset
mcopyface_m3
	sub	r0
	ramb
	ibt	r0,#facedata>>16
	romb

	; Base = bitmap_m3 + m_bigx * $0600 + ((m_bigy & $F8) << 3)
	lms	r0,[m_bigx]
	swap				; r0 = tx << 8
	move	r1,r0
	add	r0			; tx << 9 ($200)
	add	r1			; tx * $300
	add	r0			; tx * $600
	miwt	r2,bitmap_m3
	to	r1
	add	r2			; r1 = bitmap_m3 + tx * $600
	lms	r0,[m_bigy]
	lsr
	lsr
	lsr				; ty = bigy >> 3
	add	r0			; *2
	add	r0			; *4
	add	r0			; *8
	add	r0			; *16
	add	r0			; *32
	add	r0			; *64
	with	r1
	add	r0			; r1 = tile dst address

	lms	r14,[m_faceptr]
	ibt	r3,#4			; 4 tile columns
	mcache
.cfm3_col
	ibt	r2,#5			; 5 tiles per column
.cfm3_tile
	; Step 1: copy 16 words (32 B = planes 0..3) sequentially from facedata ROM
	ibt	r12,#16
	move	r13,r15
.cfm3_cp
	getb
	inc	r14
	getbh
	inc	r14
	stw	[r1]
	inc	r1
	loop
	inc	r1

	; Step 2: compute planes 4..7 = Bank 7 ($70 = p4=m, p5=m, p6=m, p7=0) for non-zero pixels
	; Now r1 points at tile+32 (planes 4..5). Set r6=tile+0, r7=tile+16, r8=tile+48 (planes 6..7)
	miwt	r0,-32
	to	r6
	add	r1
	miwt	r0,-16
	to	r7
	add	r1
	ibt	r0,#16
	to	r8
	add	r1
	ibt	r12,#8
	move	r13,r15
.cfm3_hi
	ldw	[r6]			; r0 = (p1<<8)|p0
	inc	r6
	inc	r6
	to	r5
	ldw	[r7]			; r5 = (p3<<8)|p2
	inc	r7
	inc	r7
	or	r5			; r0 = ((p1|p3)<<8)|(p0|p2)
	move	r5,r0
	swap
	or	r5
	lob				; r0 = mask (p0|p1|p2|p3), hi byte = 0
	stw	[r8]			; write p6=mask, p7=0
	inc	r8
	inc	r8
	move	r5,r0
	swap
	or	r5			; r0 = (mask<<8)|mask
	stw	[r1]			; write p4=mask, p5=mask
	inc	r1
	loop
	inc	r1

	; Advance r1 from tile+48 to tile+64 (next vertical tile)
	ibt	r0,#16
	with	r1
	add	r0

	dec	r2
	bne	.cfm3_tile
	nop

	; Advance r1 to next column: +($0600 - 5*64) = +$04C0
	miwt	r0,$04c0
	with	r1
	add	r0
	dec	r3
	bne	.cfm3_col
	nop

	stop
	nop
	ENDC

	IFNE	HALF_RES_30FPS
; Half-res portrait copy: 32x40 (5 tiles/col) -> 32x20 (2.5 tiles/col, 512 B/col)
mcopyface_hr
	sub	r0
	ramb
	ibt	r0,#facedata>>16
	romb

	lms	r4,[m_bigx]
	with	r4
	swap
	with	r4
	add	r4
	lms	r0,[m_bigy]
	miwt	r1,$00f0
	and	r1
	add	r0
	to	r4
	add	r4
	IFNE	SRAM_DB
	lms	r0,[m_drawmap]
	ELSEIF
	miwt	r0,bitmap1&WM
	ENDC
	to	r4
	add	r4

	miwt	r5,512
	lms	r6,[m_faceptr]
	ibt	r3,#4
	mcache
.cf_col
	move	r1,r4
	move	r14,r6
	mcall	.copy4w
	nop
	iwt	r0,#32
	from	r6
	to	r14
	add	r0
	mcall	.copy4w
	nop
	ibt	r0,#16
	from	r6
	to	r14
	add	r0
	mcall	.copy4w
	nop
	iwt	r0,#48
	from	r6
	to	r14
	add	r0
	mcall	.copy4w
	nop

	iwt	r0,#64
	from	r6
	to	r14
	add	r0
	mcall	.copy4w
	nop
	iwt	r0,#96
	from	r6
	to	r14
	add	r0
	mcall	.copy4w
	nop
	iwt	r0,#80
	from	r6
	to	r14
	add	r0
	mcall	.copy4w
	nop
	iwt	r0,#112
	from	r6
	to	r14
	add	r0
	mcall	.copy4w
	nop

	iwt	r0,#128
	from	r6
	to	r14
	add	r0
	mcall	.copy4w
	nop
	ibt	r0,#8
	with	r1
	add	r0
	iwt	r0,#144
	from	r6
	to	r14
	add	r0
	mcall	.copy4w
	nop

	iwt	r0,#160
	with	r6
	add	r0
	with	r4
	add	r5
	dec	r3
	mlbne	.cf_col
	stop
	nop

.copy4w
	ibt	r12,#4
	move	r13,r15
	getb
	inc	r14
	getbh
	inc	r14
	stw	[r1]
	inc	r14
	inc	r14
	inc	r1
	loop
	inc	r1
	jmp	r11
	nop

; Clear full-res OAM scratch canvas at $70:hr_hrobj_base (14 cols x 6 tiles, 512 B/col)
mclr_hrobj_text
	sub	r0
	ramb
	miwt	r1,hr_hrobj_base
	ibt	r2,#14
	miwt	r3,320
	mcache
.chrt_col
	ibt	r12,#6
	move	r13,r15
	REPT	15
	stw	[r1]
	inc	r1
	inc	r1
	ENDR
	stw	[r1]
	inc	r1
	loop
	inc	r1
	with	r1
	add	r3
	dec	r2
	bne	.chrt_col
	nop
	stop
	nop

; Clear teammate HP bar rows 4..5 at $70:hr_hrobj_base+$80 (6 cols x 2 tiles, 512 B/col)
mclr_hrobj_hp
	sub	r0
	ramb
	miwt	r1,hr_hrobj_base+$80
	ibt	r2,#6
	miwt	r3,448
	mcache
.chrhp_col
	ibt	r12,#2
	move	r13,r15
	REPT	15
	stw	[r1]
	inc	r1
	inc	r1
	ENDR
	stw	[r1]
	inc	r1
	loop
	inc	r1
	with	r1
	add	r3
	dec	r2
	bne	.chrhp_col
	nop
	stop
	nop
	ENDC

	IFNE	HIRES_512X384
; Clear Mode 5 512x384 256x192 SCMR OBJ buffer ($70:7000..$70:EFFF = 32 KB = 1024 x 32 B)
mclrfull_h5
	sub	r0
	ramb
	miwt	r1,bitmap_h5
	miwt	r12,1024
	mcache
	move	r13,r15
	REPT	15
	stw	[r1]
	inc	r1
	inc	r1
	ENDR
	stw	[r1]
	inc	r1
	loop
	inc	r1
	stop
	nop

; Mode 5 SCMR OBJ portrait copy: copies 4x5 4bpp portrait horizontally 2x pixel-doubled
; into 8x5 tiles in Pass A ($70:7000..$70:EFFF), keeping natural 1:1 aspect ratio at 512px!
; In: m_bigx = vanilla tile X (0..12, doubled to 0..24), m_bigy = pixel Y (multiple of 8), m_faceptr = facedata offset
mcopyface_h5
	sub	r0
	ramb
	ibt	r0,#facedata>>16
	romb
	lms	r4,[m_bigx]		; tile X in 256px space
	with	r4
	add	r4			; r4 = starting 512px tile X (even, 0..24)
	lms	r14,[m_faceptr]
	ibt	r3,#4			; 4 source tile columns -> 8 dest tile columns
	mcache
.cfh5_col
	lms	r5,[m_bigy]
	with	r5
	lsr
	with	r5
	lsr
	with	r5
	lsr				; r5 = ty
	ibt	r2,#5			; 5 tile rows
.cfh5_row
	; Compute SCMR OBJ dest addr for (tx=r4, ty=r5) -> r6 (left tile), r7 (right tile = r6+32)
	miwt	r6,bitmap_h5
	ibt	r0,#16
	and	r4
	beq	.cfh5_q02
	nop
	iwt	r0,#$2000
	with	r6
	add	r0
.cfh5_q02
	ibt	r0,#16
	and	r5
	beq	.cfh5_qtop
	nop
	iwt	r0,#$4000
	with	r6
	add	r0
.cfh5_qtop
	ibt	r0,#15
	and	r5
	swap
	add	r0			; (ty&15) * 512
	with	r6
	add	r0
	ibt	r0,#15
	and	r4
	add	r0
	add	r0
	add	r0
	add	r0
	add	r0			; (tx&15) * 32
	with	r6
	add	r0
	iwt	r0,#32
	from	r6
	to	r7
	add	r0			; r7 = right doubled tile (adjacent in SCMR OBJ!)

	; Double all 32 bytes (16 words = 4 planes x 8 rows) of this 8x8 tile into [r6] (hi4) and [r7] (lo4)
	ibt	r12,#32
	move	r13,r15
.cfh5_byte
	getb
	inc	r14
	move	r9,r0			; save source byte
	; Double high nibble (bits 7..4) -> r8
	ibt	r8,#0
	iwt	r0,#$80
	and	r9
	beq	.b7z
	nop
	iwt	r1,#$c0
	with	r8
	or	r1
.b7z	iwt	r0,#$40
	and	r9
	beq	.b6z
	nop
	iwt	r1,#$30
	with	r8
	or	r1
.b6z	iwt	r0,#$20
	and	r9
	beq	.b5z
	nop
	ibt	r1,#$0c
	with	r8
	or	r1
.b5z	iwt	r0,#$10
	and	r9
	beq	.b4z
	nop
	ibt	r1,#$03
	with	r8
	or	r1
.b4z	from	r8
	stb	[r6]
	inc	r6
	; Double low nibble (bits 3..0) -> r8
	ibt	r8,#0
	ibt	r0,#$08
	and	r9
	beq	.b3z
	nop
	iwt	r1,#$c0
	with	r8
	or	r1
.b3z	ibt	r0,#$04
	and	r9
	beq	.b2z
	nop
	iwt	r1,#$30
	with	r8
	or	r1
.b2z	ibt	r0,#$02
	and	r9
	beq	.b1z
	nop
	ibt	r1,#$0c
	with	r8
	or	r1
.b1z	ibt	r0,#$01
	and	r9
	beq	.b0z
	nop
	ibt	r1,#$03
	with	r8
	or	r1
.b0z	from	r8
	stb	[r7]
	loop
	inc	r7

	inc	r5
	dec	r2
	mlbne	.cfh5_row
	inc	r4
	inc	r4
	dec	r3
	mlbne	.cfh5_col
	stop
	nop
	ENDC

	IFNE	SRAM_DB
; Double-buffered full clear of current drawmap ($70:m_drawmap)
mclrfull_db
	sub	r0
	ramb
	lms	r0,[m_clrbitmaps]
	lob
	bne	.mcfdb_go
	nop
	stop
	nop
.mcfdb_go
	IFNE	HALF_RES_30FPS
	lms	r0,[m_halfres]
	lob
	beq	.mcfdb_192
	nop
	lms	r1,[m_drawmap]
	IFNE	UNIFIED_BUILD
	lms	r0,[m_hrwide]
	lob
	bne	.mcfdb_hrw
	nop
	ibt	r2,#hrNum_col_96
	miwt	r3,(16-marioNum_row_96)*32
	ibt	r4,#marioNum_row_96
	bra	.mcfdb_hr_go
	nop
.mcfdb_hrw
	ibt	r2,#hrNum_col_100
	miwt	r3,(16-marioNum_row_100)*32
	ibt	r4,#marioNum_row_100
.mcfdb_hr_go
	mcache
.mcfdb_hr_lp
	sub	r0
	move	r12,r4
	move	r13,r15
	REPT	15
	stw	[r1]
	inc	r1
	inc	r1
	ENDR
	stw	[r1]
	inc	r1
	loop
	inc	r1
	with	r1
	add	r3
	dec	r2
	bne	.mcfdb_hr_lp
	nop
	stop
	nop
	ELSEIF
	ibt	r2,#hrNum_col
	miwt	r3,(16-marioNum_row)*32
	mcache
.mcfdb_hr_lp
	sub	r0
	ibt	r12,#marioNum_row
	move	r13,r15
	REPT	15
	stw	[r1]
	inc	r1
	inc	r1
	ENDR
	stw	[r1]
	inc	r1
	loop
	inc	r1
	with	r1
	add	r3
	dec	r2
	bne	.mcfdb_hr_lp
	nop
	stop
	nop
	ENDC
.mcfdb_192
	ENDC
	sub	r0
	lms	r1,[m_drawmap]
	miwt	r12,gameBMPSZ/32
	mcache
	move	r13,r15
	REPT	15
	stw	[r1]
	inc	r1
	inc	r1
	ENDR
	stw	[r1]
	inc	r1
	loop
	inc	r1
.mcfdb_done
	stop
	nop
	ENDC
