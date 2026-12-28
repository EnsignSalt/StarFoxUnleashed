;
; File:	MOBJ.MC
;
; Use: 	3D Graphics Kernal
; Code:	MARIO
; By:  	Peter Warnes
;      	Copyright 1991
;		Argonaut Software Ltd.


; G'day Nishida!
;
; Have fun!
;	Cheers,
;		Pete
;


; reg equates

rshapeptr	equr	14


; equates

msafeobj		equ	0
mfastproj		equ	1
mtowerofplots		equ	1
monscreenobj		equ	1
mviscache		equ	1

mrot_pnts8		equ	1
msmooth_shading	equ	0
;mario_stats3d		equ	1

mshadowcolour	equ	$09


	ifne	mario_stats3d

	malc	m_shapes_notdrawn,2
	malc	m_polys_drawn,2
	malc	m_lines_drawn,2
	malc	m_points_done,2
	malc	m_visis_done,2
	malc	m_polys_clip2d,2
	malc	m_polys_clip3d,2

	endc



	ifne	1
mleftclp	=	0		;80
mrightclp	=	num_col*8-1	;223	;140
mtopclp    	=	0		;40
mbotclp    	=	num_row*8-1	;127	;90
mvanishx	=	mrightclp/2+1
mvanishy	=	mbotclp/2+1
	endc
	ifne	0
mleftclp	=	80		; Test clip window
mrightclp	=	140
mtopclp    	=	40
mbotclp    	=	90
	endc

; objflags

litesrc	equ	1<<15
onscreen	equ	1<<14
drawshadow	equ	1<<13
truecolourshadow equ	1<<12

; texturemap values

textured	equ	$ffff
smoothshade	equ	$fffe
bumpmap	equ	$fffd
phongshade	equ	$fffc
reflectionmap	equ	$fffb



; macros


mshape_rts	macro
	to	pc
	getb
;	move	pc,r0
	inc	r14
	endm

;mshape_rts2	macro
;	getb
;	inc	r14
;	getbh
;	move	pc,r0
;	inc	r14
;	endm

;mshape_rts3	macro
;	getb
;	miwt	r1,ram_jmp_tab
;	add	r1
;	to	pc
;	ldw	[r0]
;	inc	r14
;	endm


mshape_jsr	macro
	from	pc
	add	#5
	stw	[rsp]
	inc	rsp
	inc	rsp
	to	pc
	getb
;	move	pc,r0
	inc	r14
	endm


	ifne	0

mshape_jsr	macro
	link	#4	  	; r11 = pc+4
	with	r11
	add	#7
	from	r11
	stw	[rsp]
	inc	rsp
	inc	rsp
;	to	pc
	getb
	move	pc,r0
	inc	r14
	endm

	endc

; Speed mode radial explosion scatter shift:
; bits 15..14 of rexpcnt encode 00=>>2 (vanilla/Andross), 10=>>3 (30fps half), 11=>>4 (.FOlarge 30fps qtr).
mexp_asr	macro
	asr
	asr
	ifne	SPEED_MODE
	moves	r6,rexpcnt
	bpl	.\@_done
	nop
	asr
	with	r6
	add	r6
	bpl	.\@_done
	nop
	asr
.\@_done
	endc
	endm

mdbug
	ibt	r0,#-1
	colour
	ibt	r1,#0
	ibt	r2,#64
	ibt	r12,#32
	move	r13,pc
	loop
	plot

	stop
	nop


;************************************************

; runmario_l entry point
;

mshowobj
	sub	r0
	ramb
	romb

	miwt	rsp,m_stack


	ifne	1
	lms	r0,[m_bigy]
	mpush	r0
	miwt	r1,128
	add	r1
	sub	r0
	sbk

	mcall	mshowshadow
	nop

	lms	r0,[m_rotx]
	swap
	mneg	r0
	sbk	

	lms	r0,[m_roty]
	swap
	mneg	r0
	sbk	

	lms	r0,[m_rotz]
	swap
	mneg	r0
	sbk	

	mpop	r0
	sms	[m_bigy],r0
	endc

	mcall	mshowobject
	nop

	stop
	nop

mshowobj3
	sub	r0
	ramb
	romb
	miwt	rsp,m_stack

	lm	r4,[m_shapeptr]
	ibt	r14,#sh_col_ptr
	from	r4
	to	r14
	add	r14
	mgetw	r0
	sms	[m_colourptr],r0	; store the colour ptr

	ibt	r14,#sh_shift
	from	r4
	to	r14
	add	r14
	getb
	sms	[m_shift],r0

	ibt	r14,#sh_points
	from	r4
	to	r14
	add	r14
	mgetw	r0
	sms	[m_pntptr],r0		; store pntptr

	ibt	r14,#sh_bank		;store shape bank
	from	r4
	to	r14
	add	r14
	getb
	sms	[m_shapebank],r0

	ibt	r14,#sh_faces		;store faceptr
	from	r4
	to	r14
	add	r14
	mgetw	r0
	sms	[m_faceptr],r0

;	sub	r0
;	sms	[m_framenum],r0
;	sms	[m_colframe],r0

	IFEQ	1

	lms	r0,[m_bigy]
	mpush	r0

	ibt	r1,#25
	add	r1
	sms	[m_bigy],r0

	mcall	mshowshadow
	nop

	mpop	r0
	sms	[m_bigy],r0

	lms	r0,[m_rotx]
	swap
	mneg	r0
	sbk	

	lms	r0,[m_roty]
	swap
	mneg	r0
	sbk	

	lms	r0,[m_rotz]
	swap
	mneg	r0
	sbk	

	ENDC

	miwt	r0,litesrc		; litesrc on
	mcall	mshowo
	nop

	stop
	nop


mshowobj2
	lms	r0,[m_shadowpass]
	lob
	beq	mshowobject	; need the shadow?
	nop


;************************************************

; draw shape object as a shadow
;

mshowshadow

; set objflags

	iwt	r2,#truecolourshadow
	iwt	r1,#drawshadow
	lms	r0,[m_objflags]
	and	r2
	or	r1	
	
	bra	mshowo
 	nop




;************************************************

; draw shape object
;


mshowobject

; set objflags

	miwt	r0,litesrc		; litesrc on

mshowo
	sms	[m_objflags],r0
	mpush	r11

	ibt	r0,#depthtables>>16
	romb

;	mlbra	mandy
;	mlbra	mdrawtart
;	mlbra	testcode
;	mlbra	mdrawsphere		; shaded sphere

;************************************************

minit3dvars
	ifne	msafeobj	; force reinit of clip window vars
	miwt	r0,mvanishx
	sms	[m_vanishx],r0
	miwt	r0,mvanishy
	sms	[m_vanishy],r0
	miwt	r0,mleftclp
	sms	[m_xleft],r0
	miwt	r0,mrightclp
	sms	[m_xright],r0
	miwt	r0,mtopclp
	sms	[m_ytop],r0
	miwt	r0,mbotclp
	sms	[m_ybot],r0
	endc

;************************************************

	ifne	0
	sub	r0		; unit world matrix
	sms	[m_wmat12],r0
	sms	[m_wmat21],r0
	sms	[m_wmat31],r0
	sms	[m_wmat13],r0
	sms	[m_wmat32],r0
	sms	[m_wmat23],r0
	miwt	r0,$7fff
	sms	[m_wmat11],r0
	sms	[m_wmat22],r0
	sms	[m_wmat33],r0
	endc


;************************************************

	ifne	0
	lms	r0,[m_colframe]	; animate colour frame number
	inc	r0
	lob
	and	#3
	sbk
	endc

;************************************************

	ifne	0		; animate texture map scroll offsets
	lms	r0,[m_sprxscroll]
	miwt	r1,$100
	add	r1
	miwt	r1,$7f00
	and	r1
	sub	r0
	sms	[m_sprxscroll],r0

	lms	r0,[m_spryscroll]
	miwt	r1,$200
	add	r1
	miwt	r1,$7f00
	and	r1
	sub	r0
	sms	[m_spryscroll],r0
	endc

;************************************************

; select depth cue shade table 

	ibt	r0,#depthtables>>16
	romb

	lms	r14,[m_depthtable]

	lms	r0,[m_depthoffset]	; depth cue table DYLAN -- 7/9/92
	lob
	beq	.noff
	nop

	dec	r0

	add	r0
	add	r0			; multiply by 4

	iwt	r2,#depthtables&WM
	to	r14
	add	r2

.noff
	lms	r1,[m_bigz]

	sub	r0
	getbh
	inc	r14
	IFNE	MODE3_256X224_8BPP
	move	r3,r0			; save d0 << 8 for continuous 8bpp m_depth_tz
	ENDC

;	miwt	r0,-depthcue1 $a00		; bright
	add	r1
	bpl	.1
	nop
.6	miwt	r0,shadestab2_0
	miwt	r2,0
	mlbra	.5
.1
	sub	r0
	getbh
	inc	r14
;	miwt	r0,-depthcue2 $d00
	add	r1
	bpl	.2
	nop
	miwt	r0,shadestab2_1
	miwt	r2,32
	mlbra	.5
.2
	sub	r0
	getbh
	inc	r14
;	miwt	r0,-depthcue3 $f00
	add	r1
	bpl	.3
	nop
	miwt	r0,shadestab2_2
	miwt	r2,32*2
	mlbra	.5
.3
	miwt	r0,shadestab2_3		; dark
	miwt	r2,32*3

.5
;	miwt	r0,shadestab2
	sms	[m_shadestab],r0
	lms	r0,[m_depthstab]
	add	r2
	sms	[m_depthsptr],r0
	IFNE	MODE3_256X224_8BPP
	; Compute continuous 0..255 depth fog factor m_depth_tz for 8bpp COLDEPTH
	mtest	r3			; r3 = d0 << 8 ($0000 => def_depthz_same 2..4)
	beq	.dtz_static
	nop
	miwt	r0,-$4000
	cmp	r3			; -$4000 => def_depthz_same 1 (forced near = 0)
	beq	.dtz_zero
	nop
	mtest	r1			; r1 = m_bigz; negative => clamp 0
	bmi	.dtz_zero
	nop
	miwt	r0,-$0500		; short-range (tunnel/mist: -$0200) vs long-range (-$0A00)
	from	r3
	cmp	r0
	bge	.dtz_short
	nop
	; Long-range (normal / stage1): keep close buildings bright (Z <= 768 -> tz=0),
	; then glide smoothly across Z = 768..4848 via (m_bigz - 768) >> 4!
	miwt	r0,$0300
	from	r1
	sub	r0
	bmi	.dtz_zero
	nop
	lsr
	lsr
	lsr
	lsr
	bra	.dtz_clamp
	nop
.dtz_short
	; Short-range (tunnel / mist): tz = clamp(m_bigz >> 2, 0, 255) across Z = 0..1020
	from	r1
	lsr
	lsr
.dtz_clamp
	miwt	r1,$00ff
	cmp	r1
	blt	.dtz_store
	nop
	move	r0,r1
	bra	.dtz_store
	nop
.dtz_static
	; def_depthz_same 2..4: r2 = 32, 64, or 96 -> tz = (r2 >> 5) * 85
	from	r2
	lsr
	lsr
	lsr
	lsr
	lsr
	ibt	r1,#85
	mult	r1
	bra	.dtz_store
	nop
.dtz_zero
	sub	r0
.dtz_store
	sms	[m_depth_tz],r0
	ENDC

;************************************************

	mcache
; calc shape scale value from shift value

	ibt	r0,#1
	lms	r12,[m_shift]
	mtest	r12
	beq	mshow1
	nop
	move	r13,pc

	loop
	add	r0
mshow1
	sms	[m_scale],r0


;************************************************


	ifne	0

; create 8 bit shape matrix

	lms	r0,[m_rotx]
	not
	inc	r0
	to	r1
	lob

	lms	r0,[m_roty]
	not
	inc	r0
	to	r2
	lob

	lms	r0,[m_rotz]
	not
	inc	r0
	to	r3
	lob

	miwt	r9,m_rmat1211

	mcall	mcrotmatzxy8
	nop

	mcall	mtransmat8
	nop


; multiply matrices

	lms	r5,[m_wmat1211]
	lms	r6,[m_wmat2113]
	lms	r7,[m_wmat2322]
	lms	r8,[m_wmat3231]
	lms	r12,[m_wmat0033]

	miwt	r9,m_mat1211

	mcall	mrmatmult8
	nop

	endc


	ifne	1

; create 16 bit shape matrix
; Fast check for (0,0,0) / (0,y,0) BEFORE lob/swap/neg/sbk writes!

	lms	r1,[m_rotx]
	lms	r2,[m_roty]
	lms	r3,[m_rotz]

	from	r1
	or	r3
	mlbne	.not0y0_pre

	or	r2
	mlbne	.is0y0

.is000
; x=0, y=0, z=0: copy m_wmat11..33 (9w) -> m_mat11..33 via compact cached loop (1 cache line!)
	miwt	r1,m_wmat11
	miwt	r2,m_mat11
	ibt	r12,#9
	move	r13,pc
	mldwi	r1
	stw	[r2]
	inc	r2
	loop
	inc	r2

	lms	r0,[m_objflags]
	miwt	r1,drawshadow
	and	r1
	bne	.y0_shad
	nop

	lms	r0,[m_std_vp]		; 0 = m_lightx/y/z & m_wmat1211..0033 precomputed in mdo_3d_display
	lob
	mlbne	initlight

	; Copy precomputed 8-bit matrix (m_wmat1211..0033, 5w) -> m_mat1211..0033
	; and precomputed world light (m_lightx..z, 3w) -> m_rotlightx..z!
	; Note: in MVARS.MC m_wmat1211..0033 (5w) is immediately followed by m_lightx..z (3w)!
	miwt	r1,m_wmat1211
	ifne	mrot_pnts8
	lms	r0,[m_shift]
	sub	#3
	bpl	.is000_nol8
	nop
	miwt	r2,m_mat1211
	ibt	r12,#5
	move	r13,pc
	mldwi	r1
	stw	[r2]
	inc	r2
	loop
	inc	r2
	bra	.is000_cplt
	nop
.is000_nol8
	miwt	r1,m_lightx
.is000_cplt
	ELSEIF
	miwt	r1,m_lightx
	endc
	miwt	r2,m_rotlightx
	ibt	r12,#3
	move	r13,pc
	mldwi	r1
	stw	[r2]
	inc	r2
	loop
	inc	r2
	mlbra	mexec_shape_ready

.finish_0y0
	lms	r0,[m_objflags]
	miwt	r1,drawshadow
	and	r1
	bne	.y0_shad
	nop

	lms	r0,[m_wmat21]
	sms	[m_mat21],r0
	lms	r0,[m_wmat22]
	sms	[m_mat22],r0
	lms	r0,[m_wmat23]
	sms	[m_mat23],r0
	mlbra	initlight

.y0_shad
	sub	r0
	sms	[m_mat21],r0
	sms	[m_mat22],r0
	sms	[m_mat23],r0
	; Plain shadows (truecolourshadow == 0) never use light sourcing -> skip initlight!
	lms	r0,[m_objflags]
	miwt	r1,truecolourshadow
	and	r1
	mlbne	initlight
	mlbra	mexec_shape

.is0y0
	miwt	r4,$40
	from	r2
	sub	r4		; 90
	bne	.noty90
	nop

; y = 90 ($40): row1 = +wmat_row3, row2 = +wmat_row2, row3 = -wmat_row1
	lms	r0,[m_wmat31]
	sms	[m_mat11],r0
	lms	r0,[m_wmat32]
	sms	[m_mat12],r0
	lms	r0,[m_wmat33]
	sms	[m_mat13],r0

	lms	r0,[m_wmat11]
	mneg	r0
	sms	[m_mat31],r0
	lms	r0,[m_wmat12]
	mneg	r0
	sms	[m_mat32],r0
	lms	r0,[m_wmat13]
	mneg	r0
	sms	[m_mat33],r0

	bra	.finish_0y0
	nop

.noty90
	sub	r4		; 180
	bne	.noty180
	nop

; y = 180 ($80): row1 = -wmat_row1, row2 = +wmat_row2, row3 = -wmat_row3
	lms	r0,[m_wmat11]
	mneg	r0
	sms	[m_mat11],r0
	lms	r0,[m_wmat12]
	mneg	r0
	sms	[m_mat12],r0
	lms	r0,[m_wmat13]
	mneg	r0
	sms	[m_mat13],r0

	lms	r0,[m_wmat31]
	mneg	r0
	sms	[m_mat31],r0
	lms	r0,[m_wmat32]
	mneg	r0
	sms	[m_mat32],r0
	lms	r0,[m_wmat33]
	mneg	r0
	sms	[m_mat33],r0

	mlbra	.finish_0y0

.noty180
	sub	r4		; 270
	bne	.noty270
	nop

; y = 270 ($c0): row1 = -wmat_row3, row2 = +wmat_row2, row3 = +wmat_row1
	lms	r0,[m_wmat31]
	mneg	r0
	sms	[m_mat11],r0
	lms	r0,[m_wmat32]
	mneg	r0
	sms	[m_mat12],r0
	lms	r0,[m_wmat33]
	mneg	r0
	sms	[m_mat13],r0

	lms	r0,[m_wmat11]
	sms	[m_mat31],r0
	lms	r0,[m_wmat12]
	sms	[m_mat32],r0
	lms	r0,[m_wmat13]
	sms	[m_mat33],r0

	mlbra	.finish_0y0

.noty270
; r1 == 0 and r3 == 0: pure Y rotation for arbitrary 8-bit roty
; Computes mat_row1 = cos(y)*wmat_row1 - sin(y)*wmat_row3,
;          mat_row3 = sin(y)*wmat_row1 + cos(y)*wmat_row3,
;          and jumps to .finish_0y0 for row2 / shadow handling.
	from	r2
	lob
	swap
	mneg	r0
	sms	[m_roty],r0
	move	r2,r0		; r2 = (-roty)<<8, lob == 0
	sub	r0
	romb			; sintab16 is in bank 0

	miwt	r6,sintab16
	from	r2
	hib
	add	r0
	to	r14
	add	r6
	mgetw	r4		; r4 = sy = sin16(-roty<<8)

	miwt	r0,$4000
	add	r2
	hib
	add	r0
	to	r14
	add	r6
	mgetw	r5		; r5 = cy = cos16(-roty<<8)

	miwt	r8,m_wmat11
	miwt	r9,m_mat11
	ibt	r12,#3
	ibt	r1,#12		; stride from row 1 to row 3
	mcache
	move	r13,pc
	to	r2
	ldw	[r8]		; r2 = w1 = wmat_1j
	from	r8
	add	r1
	to	r3
	ldw	[r0]		; r3 = w3 = wmat_3j

	move	r6,r5		; cy
	from	r2
	fmult
	to	r7
	rol
	move	r6,r4		; sy
	from	r3
	fmult
	rol
	from	r7
	sub	r0
	stw	[r9]		; mat_1j = cy*w1 - sy*w3

	move	r6,r4		; sy
	from	r2
	fmult
	to	r7
	rol
	move	r6,r5		; cy
	from	r3
	fmult
	rol
	to	r7
	add	r7
	from	r9
	add	r1
	from	r7
	stw	[r0]		; mat_3j = sy*w1 + cy*w3

	inc	r8
	inc	r8
	inc	r9
	loop
	inc	r9

	mlbra	.finish_0y0

.not0y0_pre
	from	r1
	lob
	swap
	mneg	r0
	sms	[m_rotx],r0
	from	r2
	lob
	swap
	mneg	r0
	sms	[m_roty],r0
	from	r3
	lob
	swap
	mneg	r0
	sms	[m_rotz],r0
.not0y0
	lms	r0,[m_objflags]
	miwt	r4,drawshadow
	and	r4
	beq	.not_shad_0y0
	nop
	mlbra	.full_zxy
.not_shad_0y0

	from	r1
	or	r2
	bne	.chk_pure_x
	nop

; r1 == 0 and r2 == 0: pure Z rotation (roll)
	sub	r0
	romb
	lms	r3,[m_rotz]		; (-rotz)<<8, lob == 0
	miwt	r6,sintab16
	from	r3
	hib
	add	r0
	to	r14
	add	r6
	mgetw	r4			; r4 = sz
	miwt	r0,$4000
	add	r3
	hib
	add	r0
	to	r14
	add	r6
	mgetw	r5			; r5 = cz

	lms	r0,[m_wmat31]
	sms	[m_mat31],r0
	lms	r0,[m_wmat32]
	sms	[m_mat32],r0
	lms	r0,[m_wmat33]
	sms	[m_mat33],r0

	miwt	r8,m_wmat11
	miwt	r9,m_mat11
	ibt	r12,#3
	ibt	r1,#6
	mcache
	move	r13,pc
	to	r2
	ldw	[r8]			; r2 = w1
	from	r8
	add	r1
	to	r3
	ldw	[r0]			; r3 = w2

	move	r6,r5			; cz
	from	r2
	fmult
	to	r7
	rol
	move	r6,r4			; sz
	from	r3
	fmult
	rol
	add	r7
	stw	[r9]			; mat1j = cz*w1 + sz*w2

	move	r6,r5			; cz
	from	r3
	fmult
	to	r7
	rol
	move	r6,r4			; sz
	from	r2
	fmult
	rol
	from	r7
	to	r7
	sub	r0
	from	r9
	add	r1
	from	r7
	stw	[r0]			; mat2j = cz*w2 - sz*w1

	inc	r8
	inc	r8
	inc	r9
	loop
	inc	r9
	mlbra	initlight

.chk_pure_x
	from	r2
	or	r3
	bne	.full_zxy
	nop

; r2 == 0 and r3 == 0: pure X rotation (pitch)
	sub	r0
	romb
	lms	r1,[m_rotx]		; (-rotx)<<8, lob == 0
	miwt	r6,sintab16
	from	r1
	hib
	add	r0
	to	r14
	add	r6
	mgetw	r4			; r4 = sx
	miwt	r0,$4000
	add	r1
	hib
	add	r0
	to	r14
	add	r6
	mgetw	r5			; r5 = cx

	lms	r0,[m_wmat11]
	sms	[m_mat11],r0
	lms	r0,[m_wmat12]
	sms	[m_mat12],r0
	lms	r0,[m_wmat13]
	sms	[m_mat13],r0

	miwt	r8,m_wmat21
	miwt	r9,m_mat21
	ibt	r12,#3
	ibt	r1,#6
	mcache
	move	r13,pc
	to	r2
	ldw	[r8]			; r2 = w2
	from	r8
	add	r1
	to	r3
	ldw	[r0]			; r3 = w3

	move	r6,r5			; cx
	from	r2
	fmult
	to	r7
	rol
	move	r6,r4			; sx
	from	r3
	fmult
	rol
	add	r7
	stw	[r9]			; mat2j = cx*w2 + sx*w3

	move	r6,r5			; cx
	from	r3
	fmult
	to	r7
	rol
	move	r6,r4			; sx
	from	r2
	fmult
	rol
	from	r7
	to	r7
	sub	r0
	from	r9
	add	r1
	from	r7
	stw	[r0]			; mat3j = cx*w3 - sx*w2

	inc	r8
	inc	r8
	inc	r9
	loop
	inc	r9
	mlbra	initlight

.full_zxy
	miwt	r9,m_rmat11
	mcall	mcrotmatzxy8_trans
	nop

; if drawshadow flag set, zero y components of shape matrix (rmat)

	ifne	1
	lms	r0,[m_objflags]
	miwt	r1,drawshadow
	and	r1
	beq	.1
;	nop

	sub	r0
	sms	[m_rmat12],r0
	sms	[m_rmat22],r0
	sms	[m_rmat32],r0


; multiply matrices

	miwt	r9,m_mat11

	mcall	mrmatmult16
	nop

	mlbra	initlight
;	mlbra	mexec_shape
.1
	endc

; multiply matrices

	miwt	r9,m_mat11

	mcall	mrmatmult16
	nop

	endc



;************************************************

; init and rotate light source vector (18917, 18917, 18917)

initlight
	miwt	r2,m_mat11
	miwt	r3,m_rotlightx
	mcall	mcalc_light_sub
	nop

; execute shape language

mexec_shape
	ifne	mrot_pnts8
	lms	r0,[m_shift]
	sub	#3
	bpl	mexec_shape_ready
	nop
	miwt	r2,m_mat11+1
	miwt	r3,m_mat1211
	mcall	mpack_mat8
	nop
	endc

mexec_shape_ready
	bra	mexec_shape_go
	nop

; Shared helper: compute rotated light vector (18917,18917,18917) * mat[r2] -> [r3] (3 words)
mcalc_light_sub
	mcache
	miwt	r6,18917
	ibt	r12,#3
	move	r13,pc
	mldwi	r2
	fmult
	to	r5
	rol
	mldwi	r2
	fmult
	rol
	with	r5
	add	r0
	mldwi	r2
	fmult
	rol
	add	r5
	hib
	sex
	stw	[r3]
	inc	r3
	loop
	inc	r3
	jmp	r11
	nop

; Shared helper: pack 9 high bytes of 16-bit matrix [r2=mat11+1] -> 5 words [r3=mat1211]
mpack_mat8
	mcache
	ibt	r12,#4
	move	r13,pc
	to	r1
	ldb	[r2]
	inc	r2
	inc	r2
	ldb	[r2]
	swap
	or	r1
	stw	[r3]
	inc	r2
	inc	r2
	inc	r3
	loop
	inc	r3
	ldb	[r2]
	stw	[r3]
	jmp	r11
	nop

mexec_shape_go
	

;	miwt	rsp,m_stack		; init stack ptr

	sub	r0
	sms	[m_numpnts],r0		; numpnts = 0
	miwt	r0,m_rotpnts		; init RAM ptr to rotpnts x,y,z
	sms	[m_rotptr],r0

	lms	r0,[m_shapebank]	; init shape ROM bank
	romb

	lms	rshapeptr,[m_pntptr]	; init shape ROM ptr
	sms	[m_shapeptr],rshapeptr

	miwt	r0,mshowobjend
	mpush	r0			; stack exit word

	mshape_rts			; execute shape language

;************************************************

; quit

msh_lines
msh_spheres
msh_outword
msh_quit
	mpop	pc			; jump to stacked addr
	nop


;************************************************

; frames

msh_frames
	mgetbi	r1		; get max framenum
	lms	r0,[m_framenum]
	ibt	r2,#63
	and	r2
.0
	cmp	r1
	bmi	.1
	nop
;	sub	r0
	bra	.0
	sub	r1
.1
	add	r0
	with	r14
	add	r0	       	; r14 += framenum<<1

; jump

msh_jump
	mgetw	r0	       	; get relative word offset
	with	rshapeptr
	add	r0		; r14 += getw(r14)

	mshape_rts


;************************************************

; light source vertex normals

rx	equr	1
ry	equr	2
rz	equr	3
rdotprod	equr	5
rshadeptr	equr	6
rt		equr	4
routptr	equr	9
rinptr		equr	8

; 6 greys in game

msh_vnormals

	ifne	msmooth_shading

	mgetbi	r12			; get number of vnormals
	miwt	routptr,m_intpnts

	lms	rx,[m_rotlightx]	; rotated light vector
	lms	ry,[m_rotlighty]
	lms	rz,[m_rotlightz]

;	lms	r0,[m_mariomode]	; check 16 or 256 colour mode
;	and	#3
;	dec	r0
;	mlbne	mvnormals16

mvnormals6
	IFNE	MODE3_256X224_8BPP
	lms	r0,[m_mode3]
	lob
	beq	.mvn_4bpp
	nop
	mcache
	move	r13,pc
	mgetbi	r0		; nx*lx
	to	rdotprod
	mult	rx
	mgetbi	r0		; +ny*ly
	mult	ry
	to	rdotprod
	add	rdotprod
	mgetbi	r0		; +nz*lz
	mult	rz
	add	rdotprod
	asr
	asr
	hib
	sex			; -15..+15 -> map smoothly to 24-shade Titanium (0..23)
	add	#15		; 0..30
	move	rt,r0
	asr
	asr			; rt/4
	from	rt
	sub	r0		; ~3/4 * (0..30) = 0..23
	ibt	rt,#23
	cmp	rt
	blt	.mvn_8ok
	nop
	move	r0,rt
.mvn_8ok
	stb	[routptr]
	loop
	inc	routptr
	mlbra	mcopyshades
.mvn_4bpp
	ENDC
	mcache

	move	r13,pc

	mgetbi	r0		; nx*lx
	to	rdotprod
	mult	rx

	mgetbi	r0		; +ny*ly
	mult	ry
	to	rdotprod
	add	rdotprod

	mgetbi	r0		; +nz*lz
	mult	rz
	add	rdotprod
	asr
	asr
	hib
	sex			; shade = -15...15

	add	#15
	asr
	asr
	add	#8

	ibt	rt,#9 ;6   	; if shade < 9 then shade = 9
	cmp	rt
	blt	.1
	nop
	ibt	rt,#15 ;16	; if shade >=15 then shade = 14
	cmp	rt
	blt	.2
	nop
	dec	rt
.1
	move	r0,rt ;15
.2
	ibt	rt,#14+9
	from	rt
	sub	r0
	stb	[routptr]	; store shade
	loop
	inc	routptr
	
	mlbra	mcopyshades

	mshape_rts


;************************************************

; 16 shades in intro


	ifne	1

mvnormals16
	mcache

	move	r13,pc

	mgetbi	r0		; nx*lx
	to	rdotprod
	mult	rx

	mgetbi	r0		; +ny*ly
	mult	ry
	to	rdotprod
	add	rdotprod

	mgetbi	r0		; +nz*lz
	mult	rz
	add	rdotprod
	asr
	asr
	hib
	sex			; -15...15

	add	#15
	asr

	ibt	rt,#1 ;6  	; shade >=6
	cmp	rt
	bge	.1
	nop
	ibt	r0,#1 ;6
	bra	.2
	nop
.1
	ibt	rt,#16		; shade <16
	cmp	rt
	blt	.2
	nop
	ibt	r0,#15
.2
	stb	[routptr]	; store shade
	loop
	inc	routptr
	

mcopyshades
	miwt	rinptr,m_intpnts
	miwt	routptr,m_bnorms
	ibt	r12,#16

	move	r13,pc

	ldb	[rinptr]	; copy shade
	stb	[routptr]
	inc	rinptr
	loop
	inc	routptr
	
	mshape_rts

	endc

;************************************************

; 32 shades in intro

	ifne	0

mvnormals32
	mcache

	move	r13,pc

	mgetbi	r0		; nx*lx
	to	rdotprod
	mult	rx

	mgetbi	r0		; +ny*ly
	mult	ry
	to	rdotprod
	add	rdotprod

	mgetbi	r0		; +nz*lz
	mult	rz
	add	rdotprod
	asr
	asr
	hib
	sex			; -15...15

	add	#15
;	asr

;	ibt	rt,#9 ;6		; shade >=6
;	cmp	rt
;	bge	.1
;	nop
;	ibt	r0,#9 ;6
;	bra	.2
;	nop
;.1
	ibt	rt,#16		; shade <16
	cmp	rt
	blt	.2
	nop
;	ibt	r0,#15
.2

	stb	[routptr]	; store shade
	loop
	inc	routptr
	
	mshape_rts

	endc

	endc

;************************************************

rsumhi	equr	0
rx	equr	1
ry	equr	2
rz	equr	3

rsumlo	equr	7
rt	equr	8
rscale	equr	8
routptr equr	9

rmmat11	equr	10
rmmat21	equr	11
rmmat31	equr	13

rmmat12	equr	4
rmmat22	equr	7
rmmat32	equr	8


msh_rotpoints16
	mgetbi	r12
	lms	r0,[m_numpnts]
	add	r12
	sbk
;	miwt	routptr,m_rotpnts
	lms	routptr,[m_rotptr]

	sms	[m_sp],rsp

	ifne	1
	lms	rmmat11,[m_mat11]
	lms	rmmat21,[m_mat21]
	lms	rmmat31,[m_mat31]
	lms	rmmat12,[m_mat12]
	lms	rmmat22,[m_mat22]
	lms	rmmat32,[m_mat32]

	mcache
	
.1
	mgetwi	rx		; get x,y,z
	mgetwi	ry
	mgetwi	rz

	mdotprod16mqr	rmmat11,rmmat21,rmmat31
	mstwi	routptr
	mdotprod16mqr	rmmat12,rmmat22,rmmat32
	mstwi	routptr
	mdotprod16mq	m_mat13,m_mat23,m_mat33
	stw	[routptr]
	inc	routptr
	dec	r12
	bne	.1
	inc	routptr
	endc

	ifne	0
	mcache

	move	r13,pc

	mgetwi	rx
	mgetwi	ry
	mgetwi	rz

	mdotprod16mq	m_mat11,m_mat21,m_mat31
	mstwi	routptr
	mdotprod16mq	m_mat12,m_mat22,m_mat32
	mstwi	routptr
	mdotprod16mq	m_mat13,m_mat23,m_mat33
	stw	[routptr]
	inc	routptr
	loop
	inc	routptr
	endc

	sms	[m_rotptr],routptr
	lms	rsp,[m_sp]
	mshape_rts


;************************************************

; rx  = x*m11
; ryz = y*m21+z*m31
; xp = ryz + rx
; xn = ryz - rx

mdotprod16mqx	macro		; r0=(r1*\1 + r2*\2 + r3*\3)>>15 (uses r5,r6)
	lms	r6,[\1]		; = 7	(+3+11 = 21)
	from	rx
	fmult
	to	rt
	rol

	lms	r6,[\2]		; = 8	(+3+11 = 22)
	from	ry
	fmult
	to	r5
	rol
	lms	r6,[\3]		; = 7	(+3+11 = 21)
	from	rz
	fmult
	rol
	add	r5		; = 22  (+42 = 64)

	add	rt
	stw	[routptr]	; +x

	sub	rt
	sub	rt
	with	routptr
	add	#6
	stw	[routptr]	; -x
	with	routptr
	sub	#4
	
	endm

mdotprod16mqxr	macro		; r0=(r1*\1 + r2*\2 + r3*\3)>>15 (uses r5,r6)
	move	r6,(\1)
	from	rx
	fmult
	to	rt
	rol

	move	r6,(\2)
	from	ry
	fmult
	to	r5
	rol
	move	r6,(\3)
	from	rz
	fmult
	rol
	add	r5

	add	rt
	stw	[routptr]	; +x

	sub	rt
	sub	rt
	with	routptr
	add	#6
	stw	[routptr]	; -x
	with	routptr
	sub	#4
	
	endm

msh_rotpointsx16
	mgetbi	r12
	lms	r0,[m_numpnts]
	add	r12
	add	r12
	sbk
;	miwt	routptr,m_rotpnts
	lms	routptr,[m_rotptr]

	sms	[m_sp],rsp
	lms	r4,[m_mat11]
	lms	r7,[m_mat21]
	lms	r10,[m_mat31]

	mcache

	move	r13,pc
	
	mgetwi	rx
	mgetwi	ry
	mgetwi	rz

	mdotprod16mqxr	r4,r7,r10
	mdotprod16mqx	m_mat12,m_mat22,m_mat32
	mdotprod16mqx	m_mat13,m_mat23,m_mat33

	with	routptr
	add	#6

	loop
	nop	

	sms	[m_rotptr],routptr
	lms	rsp,[m_sp]
	mshape_rts


;************************************************


;	ifeq	mrot_pnts8

rsumhi	equr	0
rx	equr	1
ry	equr	2
rz	equr	3

rsumlo	equr	7
rt	equr	8
rscale	equr	8
routptr equr	9

rmmat11	equr	10
rmmat21	equr	11
rmmat31	equr	13

rmmat12	equr	4
rmmat22	equr	7

;msh_rotpoints8

msh_rotpoints8_16
	mgetbi	r12
	lms	r0,[m_numpnts]
	add	r12
	sbk
;	miwt	routptr,m_rotpnts
	lms	routptr,[m_rotptr]
	lms	rscale,[m_scale]

	sms	[m_sp],rsp

	lms	rmmat11,[m_mat11]
	lms	rmmat21,[m_mat21]
	lms	rmmat31,[m_mat31]
	lms	rmmat12,[m_mat12]
	lms	rmmat22,[m_mat22]

	mcache
	
.1
	mgetbi	r0
	to	rx
	mult	rscale

	mgetbi	r0
	to	ry
	mult	rscale

	mgetbi	r0
	to	rz
	mult	rscale

	mdotprod16mqr	rmmat11,rmmat21,rmmat31
	mstwi	routptr

	move	r6,rmmat12
	from	rx
	fmult
	to	r5
	rol
	move	r6,rmmat22
	from	ry
	fmult
	rol
	with	r5
	add	r0
	lms	r6,[m_mat32]
	from	rz
	fmult
	rol
	add	r5
	mstwi	routptr

	mdotprod16mq	m_mat13,m_mat23,m_mat33
	stw	[routptr]
	inc	routptr
	dec	r12
	bne	.1
	inc	routptr

	sms	[m_rotptr],routptr
	lms	rsp,[m_sp]
	mshape_rts



; rx  = x*m11
; ryz = y*m21+z*m31
; xp = ryz + rx
; xn = ryz - rx


;msh_rotpointsx8

msh_rotpointsx8_16

	mgetbi	r12
	lms	r0,[m_numpnts]
	add	r12
	add	r12
	sbk
;	miwt	routptr,m_rotpnts
	lms	routptr,[m_rotptr]
	lms	r11,[m_scale]

	sms	[m_sp],rsp
	lms	r4,[m_mat11]
	lms	r7,[m_mat21]
	lms	r10,[m_mat31]

	mcache

	move	r13,pc
	
	mgetbi	r0
	to	rx
	mult	r11

	mgetbi	r0
	to	ry
	mult	r11

	mgetbi	r0
	to	rz
	mult	r11

	mdotprod16mqxr	r4,r7,r10
	mdotprod16mqx	m_mat12,m_mat22,m_mat32
	mdotprod16mqx	m_mat13,m_mat23,m_mat33

	with	routptr
	add	#6

	loop
	nop	

	sms	[m_rotptr],routptr
	lms	rsp,[m_sp]
	mshape_rts

;	endc


;************************************************

;	ifne	mrot_pnts8

; rotate points

rx	equr	1
ry	equr	2
rz	equr	3
rt	equr	4
rmat1211	equr	5
rmat2113	equr	6
rmat2322	equr	7
rmat3231	equr	8
rmat0033	equr	9
routptr		equr	11
rscale		equr	9



msh_rotpoints8

mmatrotp
	lms	r0,[m_shift]
	sub	#3
	mlbpl	msh_rotpoints8_16
	nop


;	miwt	routptr,m_rotpnts	; RAM rotpnts x,y,z
	lms	routptr,[m_rotptr]

	lms	rmat1211,[m_mat1211]
	lms	rmat2113,[m_mat2113]
	lms	rmat2322,[m_mat2322]
	lms	rmat3231,[m_mat3231]
	lms	rmat0033,[m_mat0033]

	lms	r1,[m_scale]
	from	rmat0033
	lob
	swap
	to	rmat0033
	or	r1

	mgetbi	r12		; get numpnts to rotate
	lms	r0,[m_numpnts]
	add	r12
	sbk

	mcache

	dec	r1
	bne	mmatrotploop
	nop

mmatrotploop_s1
	move	r13,pc
.loop_s1
	mgetbi	rx
	from	rmat1211	; 11
	to	rt
	mult	rx		; m11*x

	mgetbi	ry
	from	rmat2113	; 21
	hib
	mult	ry		; m21*y
	to	rt
	add	rt

	mgetbi	rz
	from	rmat3231	; 31
	mult	rz		; m31*z
	add	rt

	add	r0
	hib
	sex
	mstwi	routptr	; rotx

	from	rmat1211	; 12
	hib
	to	rt
	mult	rx		; m12*x

	from	rmat2322	; 22
	mult	ry		; m22*y
	to	rt
	add	rt

	from	rmat3231	; 32
	hib
	mult	rz		; m32*z
	add	rt

	add	r0
	hib
	sex
	mstwi	routptr	; roty

	from	rmat2113	; 13
	to	rt
	mult	rx		; m13*x

	from	rmat2322	; 23
	hib
	mult	ry		; m23*y
	to	rt
	add	rt

	from	rmat0033	; 33
	hib
	mult	rz		; m33*z
	add	rt

	add	r0
	hib
	sex
	stw	[routptr]	; rotz
	inc	routptr
	loop
	inc	routptr
	sms	[m_rotptr],routptr
mmatrotp_s1_done
	mshape_rts

mmatrotploop
	move	r13,pc		; init loop addr
.loop
	mgetbi	rx
	from	rmat1211	; 11
	to	rt
	mult	rx		; m11*x

	mgetbi	ry
	from	rmat2113	; 21
	hib
	mult	ry		; m21*y
	to	rt
	add	rt

	mgetbi	rz
	from	rmat3231	; 31
	mult	rz		; m31*z
	add	rt

	add	r0
	hib
;	sex
	mult	rscale
	mstwi	routptr	; rotx

;=31
	from	rmat1211	; 12
	hib
	to	rt
	mult	rx		; m12*x

	from	rmat2322	; 22
	mult	ry		; m22*y
	to	rt
	add	rt

	from	rmat3231	; 32
	hib
	mult	rz		; m32*z
	add	rt

	add	r0
	hib
;	sex
	mult	rscale
	mstwi	routptr	; roty
;=15
	from	rmat2113	; 13
	to	rt
	mult	rx		; m13*x

	from	rmat2322	; 23
	hib
	mult	ry		; m23*y
	to	rt
	add	rt

	from	rmat0033	; 33
	hib
	mult	rz		; m33*z
	add	rt

	add	r0
	hib
;	sex
	mult	rscale
	stw	[routptr]	; rotz
	inc	routptr
;=15
	loop
	inc	routptr
mmatrotp_done

rotsize	=	*-mmatrotploop
;	?rotsize


;=61 cycles, 55 bytes

	sms	[m_rotptr],routptr
	mshape_rts


;****************************************************************

; rotate x reflected points

rx	equr	1
ry	equr	2
rz	equr	3
rt	equr	4
rmat1211	equr	5
rmat2113	equr	6
rmat2322	equr	7
rmat3231	equr	8
rmat0033	equr	9
routptr		equr	11
rscale		equr	9

rt2		equr	13


msh_rotpointsx8
mmatrotpx
	lms	r0,[m_shift]
	sub	#3
	mlbpl	msh_rotpointsx8_16
	nop


;	miwt	routptr,m_rotpnts	; RAM rotpnts x,y,z
	lms	routptr,[m_rotptr]

	lms	rmat1211,[m_mat1211]
	lms	rmat2113,[m_mat2113]
	lms	rmat2322,[m_mat2322]
	lms	rmat3231,[m_mat3231]
	lms	rmat0033,[m_mat0033]

	lms	r1,[m_scale]
	from	rmat0033
	lob
	swap
	to	rmat0033
	or	r1

	mgetbi	r12		; get numpnts to rotate
	lms	r0,[m_numpnts]
	add	r12
	add	r12
	sbk

	mcache

	dec	r1
	bne	mmatrotpxloop
	nop

mmatrotpxloop_s1
	mgetbi	rx
	from	rmat1211	; 11
	to	rt2
	mult	rx		; m11*x

	mgetbi	ry
	from	rmat2113	; 21
	hib
	to	rt
	mult	ry		; m21*y

	mgetbi	rz
	from	rmat3231	; 31
	mult	rz		; m31*z
	to	rt
	add	rt

	from	rt
	add	rt2
	add	r0
	hib
	sex
	stw	[routptr]	; rotx

	with	routptr
	add	#6

	from	rt
	sub	rt2
	add	r0
	hib
	sex
	stw	[routptr]	; rotx-

	with	routptr
	sub	#4

	from	rmat1211	; 12
	hib
	to	rt2
	mult	rx		; m12*x

	from	rmat2322	; 22
	to	rt
	mult	ry		; m22*y

	from	rmat3231	; 32
	hib
	mult	rz		; m32*z
	to	rt
	add	rt

	from	rt
	add	rt2
	add	r0
	hib
	sex
	stw	[routptr]	; roty

	with	routptr
	add	#6

	from	rt
	sub	rt2
	add	r0
	hib
	sex
	stw	[routptr]	; roty-

	with	routptr
	sub	#4

	from	rmat2113	; 13
	to	rt2
	mult	rx		; m13*x

	from	rmat2322	; 23
	hib
	to	rt
	mult	ry		; m23*y

	from	rmat0033	; 33
	hib
	mult	rz		; m33*z
	to	rt
	add	rt

	from	rt
	add	rt2
	add	r0
	hib
	sex
	stw	[routptr]	; rotz

	with	routptr
	add	#6

	from	rt
	sub	rt2
	add	r0
	hib
	sex
	stw	[routptr]	; rotz-

	inc	routptr
	dec	r12
	bne	mmatrotpxloop_s1
	inc	routptr
	sms	[m_rotptr],routptr
mmatrotpx_s1_done
	mshape_rts

mmatrotpxloop
.loop_sx
	mgetbi	rx
	from	rmat1211	; 11
	to	rt2
	mult	rx		; m11*x

	mgetbi	ry
	from	rmat2113	; 21
	hib
	to	rt
	mult	ry		; m21*y
;	to	rt
;	add	rt

	mgetbi	rz
	from	rmat3231	; 31
	mult	rz		; m31*z
	to	rt
	add	rt

	from	rt
	add	rt2
	add	r0
	hib
;	sex
	mult	rscale
	stw	[routptr]	; rotx

	with	routptr
	add	#6

	from	rt
	sub	rt2
	add	r0
	hib
;	sex
	mult	rscale
	stw	[routptr]	; rotx-

	with	routptr
	sub	#4

;=31
	from	rmat1211	; 12
	hib
	to	rt2
	mult	rx		; m12*x

	from	rmat2322	; 22
	to	rt
	mult	ry		; m22*y
;	to	rt
;	add	rt

	from	rmat3231	; 32
	hib
	mult	rz		; m32*z
	to	rt
	add	rt

	from	rt
	add	rt2
	add	r0
	hib
;	sex
	mult	rscale
	stw	[routptr]	; roty

	with	routptr
	add	#6

	from	rt
	sub	rt2
	add	r0
	hib
;	sex
	mult	rscale
	stw	[routptr]	; roty-

	with	routptr
	sub	#4


;=15
	from	rmat2113	; 13
	to	rt2
	mult	rx		; m13*x

	from	rmat2322	; 23
	hib
	to	rt
	mult	ry		; m23*y
;	to	rt
;	add	rt

	from	rmat0033	; 33
	hib
	mult	rz		; m33*z
	to	rt
	add	rt

	from	rt
	add	rt2
	add	r0
	hib
;	sex
	mult	rscale
	stw	[routptr]	; rotz

	with	routptr
	add	#6

	from	rt
	sub	rt2
	add	r0
	hib
;	sex
	mult	rscale
	stw	[routptr]	; rotz-

	inc	routptr
;=15
	dec	r12
	bne	.loop_sx
	inc	routptr
mmatrotpx_done

;	loop
;	nop

rotsize	=	*-mmatrotploop
;	?rotsize


;=61 cycles, 55 bytes

	sms	[m_rotptr],routptr
	mshape_rts

;	endc


;****************************************************************




; project points


msh_endpoints
;	stop
;	nop

	ifne	mario_stats3d

	lms	r1,[m_numpnts]
	lm	r0,[m_points_done]
	add	r1
	sbk

	endc


	ifeq	mfastproj

rx	equr	1
ry	equr	2
;rscale	equr	4
rz		equr	3
rrotptr	equr	7
rprojptr	equr	8
rbigx	equr	9
rbigy	equr	9
rbigz	equr	9

	miwt	rrotptr,m_rotpnts
	miwt	rprojptr,m_projpnts
	sms	[m_shapeptr],rshapeptr
	lms	r0,[m_numpnts]

	mcall	mprojectpntlist
	nop

;	lms	r0,[m_shapebank]	; rom bank = shapebank
;	romb

;	lms	rshapeptr,[m_shapeptr]

	endc


;****************************************************************



	ifne	mfastproj

;0	tmp
;1	x
;2	y
;3	scale
;4	mlo
;5	mhi
;6	z
;7-9	bigx,y,z
;10	rotptr
;11	projptr

;12	loop count
;13	loop addr
;14	romptr
;15	pc

rx	equr	1
ry	equr	2
;rscale	equr	3
rmlo	equr	4
rmhi	equr	5
rz	equr	6
rbigx	equr	3
rbigy	equr	11
rbigz	equr	9
rrotptr	equr	7
rprojptr	equr	8

routcode	equr	4
rxmax		equr	5
rymax		equr	5

; project points (entire prologue + hot/custom loops inside single 512B cache!)

projectpnts
projectpnts_cache
	mcache
	lms	rbigx,[m_bigx]		; world x,y,z
	lms	rbigy,[m_bigy]
	lms	rbigz,[m_bigz]

	IFNE	WIDE_256
	IFNE	ZOOM_FOCAL_SCALE
	lms	r0,[m_ztabbank]
	ELSEIF
	ibt	r0,#ztab>>16
	ENDC
	ELSEIF
	ibt	r0,#ztab>>16
	ENDC
	romb			      	; ztab rom bank

	sms	[m_sp],rsp
	ibt	r10,#0			; r10 = or_of_outcodes = 0

	miwt	rrotptr,m_rotpnts
	miwt	rprojptr,m_projpnts
	sms	[m_shapeptr],rshapeptr	; save shapeptr
	lms	r12,[m_numpnts]		; numpnts to project

	IFNE	HIRES_512X384
	lms	r4,[m_hires]
	with	r4
	lob
	mlbne	outprojploop_h5
	ENDC
	IFEQ	HIRES_512X384
	IFNE	UNIFIED_BUILD
	lms	r4,[m_widescreen]
	with	r4
	lob
	mlbne	outproj_ws_disp_u
	ENDC
	lms	r4,[m_std_vp]		; 0 = standard gameplay viewport, 1 = custom
	mtest	r4
	mlbne	outprojploop
	IFNE	UNIFIED_BUILD
	lms	r4,[m_halfres]
	with	r4
	lob
	mlbeq	outproj_43_not_hr_u
	lms	r4,[m_hrwide]
	with	r4
	lob
	mlbne	outproj_hrw_u		; Mode 2: 256x100 Half-Res Wide Zoom
	ENDC

.outproj_game_loop
	move	r13,pc
	mldwi	rrotptr	; x
	to	rx
	add	rbigx		; add worldx
	mldwi	rrotptr	; y
	to	ry
	add	rbigy		; add worldy
	mldwi	rrotptr	; z
	to	rz
	add	rbigz		; add worldz

	; Single-branch combined Z range check (256..maxztab-1 or 296..maxztab-1)
	IFNE	UNIFIED_BUILD
	; Primary 512B-cache loop serves Mode 1 (224x96 Half-Res Fast, unzoomed 256..maxztab-1)
	from	rz
	hib
	dec	r0
	ibt	r4,#(maxztab>>8)-1
	cmp	r4
	bcs	.z_slow_g
	nop
.z_ok_g
	with	rz
	bic	#1
	miwt	r0,ztab
	to	r14
	add	rz
	ibt	r5,#hrNum_col_96*4
	to	rz
	getb
	inc	r14
	with	rz
	getbh

	from	rx
	fmult
	rol
	to	rx
	add	r5
	from	rx
	mstwi	rprojptr

	from	ry
	fmult
	ibt	ry,#marioNum_row_96*4
	to	ry
	add	ry
	from	ry
	mstwi	rprojptr

	miwt	rxmax,hrNum_col_96*8-1
	from	rx
	cmp	rxmax
	bcs	.off_x_g
	nop

	ibt	rymax,#marioVis_rows_96-1
	from	ry
	cmp	rymax
	bcs	.off_y_only_g
	nop

	ibt	r0,#31
	swap			; $1F00 (on-screen outcode 0, complemented high byte $1F)
	stw	[rprojptr]
	inc	rprojptr
	to	r10
	or	r10
	loop
	inc	rprojptr
	mlbra	mproj_done

.z_slow_g
	mtest	rz
	bmi	.z_near_g
	nop
	miwt	r0,maxztab-1
	sub	rz
	bpl	.z_near_g
	nop
	miwt	rz,maxztab-1
	bra	.z_ok_g
	nop
.z_near_g
	ibt	routcode,#0
	mlbra	outprojznear

.off_y_only_g
	ibt	routcode,#1
	mtest	ry
	bmi	.store_oc_g
	nop
	inc	routcode
	bra	.store_oc_g
	nop

.off_x_g
	ibt	routcode,#4
	mtest	rx
	bmi	.chk_y_off_g
	nop
	ibt	routcode,#8
.chk_y_off_g
	ibt	rymax,#marioVis_rows_96-1
	from	ry
	cmp	rymax
	bcc	.store_oc_g
	nop
	inc	routcode
	mtest	ry
	bmi	.store_oc_g
	nop
	inc	routcode
.store_oc_g
	ibt	r0,#31
	xor	routcode
	swap
	or	routcode
	stw	[rprojptr]
	inc	rprojptr
	to	r10
	or	r10
	loop
	inc	rprojptr
	mlbra	mproj_done
	ELSEIF
	IFNE	WIDE_256
	IFNE	ZOOM_FOCAL_SCALE
	miwt	r0,ZOOM_NEAR_Z
	from	rz
	sub	r0
	miwt	r4,maxztab-ZOOM_NEAR_Z
	cmp	r4
	bcs	.z_slow_g
	nop
	ELSEIF
	from	rz
	hib
	dec	r0
	ibt	r4,#(maxztab>>8)-1
	cmp	r4
	bcs	.z_slow_g
	nop
	ENDC
	ELSEIF
	from	rz
	hib
	dec	r0
	ibt	r4,#(maxztab>>8)-1
	cmp	r4
	bcs	.z_slow_g
	nop
	ENDC
.z_ok_g
	with	rz
	bic	#1
	miwt	r0,ztab
	to	r14
	add	rz
	IFNE	FULL_RES_256X224
	miwt	r5,fullNum_col*4
	ELSEIF
	IFNE	HALF_RES_WIDE
	miwt	r5,hrNum_col*4
	ELSEIF
	IFNE	MODE3_256X224_8BPP
	miwt	r5,m3Num_col*4
	ELSEIF
	ibt	r5,#gameNum_col*4
	ENDC
	ENDC
	ENDC
	to	rz
	getb
	inc	r14
	with	rz
	getbh

	from	rx
	fmult
	rol
	to	rx
	add	r5
	from	rx
	mstwi	rprojptr

	from	ry
	fmult
	IFNE	HALF_RES_30FPS
	IFNE	HALF_RES_WIDE
	ibt	ry,#marioVis_rows/2
	ELSEIF
	ibt	ry,#marioNum_row*4
	ENDC
	ELSEIF
	rol
	IFNE	FULL_RES_256X224
	ibt	ry,#fullNum_row*4
	ELSEIF
	ibt	ry,#gameNum_row*4
	ENDC
	ENDC
	to	ry
	add	ry
	from	ry
	mstwi	rprojptr

	; Fast single-compare on-screen check (90%+ of vertices take fast $1F00 path!)
	IFNE	WIDE_256
	from	rx
	hib
	bne	.off_x_g
	nop
	ELSEIF
	miwt	rxmax,gameNum_col*8-1
	from	rx
	cmp	rxmax
	bcs	.off_x_g
	nop
	ENDC

	IFNE	HALF_RES_30FPS
	ibt	rymax,#marioVis_rows-1
	ELSEIF
	IFNE	FULL_RES_256X224
	miwt	rymax,fullNum_row*8-1
	ELSEIF
	miwt	rymax,gameNum_row*8-1
	ENDC
	ENDC
	from	ry
	cmp	rymax
	bcs	.off_y_only_g
	nop

	ibt	r0,#31
	swap			; $1F00 (on-screen outcode 0, complemented high byte $1F)
	stw	[rprojptr]
	inc	rprojptr
	to	r10
	or	r10
	loop
	inc	rprojptr
	mlbra	mproj_done

.z_slow_g
	mtest	rz
	bmi	.z_near_g
	nop
	miwt	r0,maxztab-1
	sub	rz
	bpl	.z_near_g
	nop
	miwt	rz,maxztab-1
	bra	.z_ok_g
	nop
.z_near_g
	ibt	routcode,#0
	mlbra	outprojznear

.off_y_only_g
	ibt	routcode,#1
	mtest	ry
	bmi	.store_oc_g
	nop
	inc	routcode
	bra	.store_oc_g
	nop

.off_x_g
	ibt	routcode,#4
	mtest	rx
	bmi	.chk_y_off_g
	nop
	ibt	routcode,#8
.chk_y_off_g
	IFNE	HALF_RES_30FPS
	ibt	rymax,#marioVis_rows-1
	ELSEIF
	IFNE	FULL_RES_256X224
	miwt	rymax,fullNum_row*8-1
	ELSEIF
	miwt	rymax,gameNum_row*8-1
	ENDC
	ENDC
	from	ry
	cmp	rymax
	bcc	.store_oc_g
	nop
	inc	routcode
	mtest	ry
	bmi	.store_oc_g
	nop
	inc	routcode
.store_oc_g
	ibt	r0,#31
	xor	routcode
	swap
	or	routcode
	stw	[rprojptr]
	inc	rprojptr
	to	r10
	or	r10
	loop
	inc	rprojptr
	mlbra	mproj_done
	ENDC
	ENDC

outprojploop
	move	r13,pc
	mldwi	rrotptr	; x
;	mult	rscale
	to	rx
	add	rbigx		; add worldx

	mldwi	rrotptr	; y
;	mult	rscale
	to	ry
	add	rbigy		; add worldy

	mldwi	rrotptr	; z
;	mult	rscale
	to	rz
	add	rbigz		; add worldz

	ibt	routcode,#0

	miwt	r0,maxztab
	sub	rz
	bpl	outproj1	; if z > maxztab then z = maxztab
	nop
	miwt	rz,maxztab-1
outproj1

	IFNE	WIDE_256
	IFNE	ZOOM_FOCAL_SCALE
	miwt	r0,ZOOM_NEAR_Z	; match zoomed near-Z threshold
	ELSEIF
	miwt	r0,256		; if z < 256 then outprojznear
	ENDC
	ELSEIF
	miwt	r0,256		; if z < 256 then outprojznear
	ENDC
	sub	rz
	bpl	outprojznear
	nop

outprojznear1

; look up 32768/z

	with	rz
	bic	#1

	miwt	r0,ztab
	to	r14
	add	rz

	lms	r5,[m_vanishx]	; load vanishx during ROM fetch latency

	to	rz		; z = 32768/z
	getb
	inc	r14
	with	rz
	getbh

; project x

	from	rx		; x = (x * 32767/z) >> 15
	fmult
	rol
	add	r5		; add vanishx
	move	rx,r0
	mstwi	rprojptr	; output x

; project y

	from	ry		; y = (y * 32767/z) >> 15
	fmult
	rol
	IFNE	HALF_RES_30FPS
	lms	ry,[m_halfres]
	with	ry
	lob
	beq	.outproj_nohr
	nop
	asr
.outproj_nohr
	ENDC
;	ibt	ry,#mvanishy	; add vanishy
	lms	ry,[m_vanishy]
	add	ry
	move	ry,r0
	mstwi	rprojptr	; output y

; outcode point

	ifeq	0

	moves	r0,rx
	bmi	outproj2	; x < 0
	nop
	lms	rxmax,[m_xright]
;	miwt	rxmax,mrightclp	; x > xmax-1
	sub	rxmax
	bmi	outproj3
	nop
	inc	routcode
outproj2
	inc	routcode
outproj3
	with	routcode
	mult	#4

	moves	r0,ry
	bmi	outproj4	; y < 0
	nop

	lms	rymax,[m_ybot]
;	miwt	rymax,mbotclp	; y > ymax-1
	sub	rymax
	bmi	outproj5
	nop
	inc	routcode

outproj4
	inc	routcode
outproj5

	endc

	ibt	r0,#31		; store complemented outcode in high byte
	xor	routcode
	swap
	or	routcode
	stw	[rprojptr]	; output outcode
	inc	rprojptr

	to	r10
	or	r10
	loop
	inc	rprojptr

mproj_done
	sms	[m_or_of_outcodes],r10
	lms	rsp,[m_sp]

	lms	r0,[m_shapebank]	; rom bank = shapebank
	romb
	lms	rshapeptr,[m_shapeptr]

	mlbra	skipout


outprojznear
	moves	r0,rz	
	bpl	outprojz1
	nop
	ibt	routcode,#$10/4	; outcode -z
	mneg	rx		; x = -x
	mneg	ry		; y = -y
	mneg	rz		; z = -z
outprojz1
	from	rz
	add	rz
	add	r0
	add	r0
	to	rz
	add	r0

maxprojXY	=	1024

	moves	rx,rx
	bmi	.negx
	nop
	iwt	r0,#maxprojXY
	cmp	rx
	bpl	.xok
	nop
	iwt	rx,#maxprojXY
	bra	.xok
	nop
.negx
	iwt	r0,#-maxprojXY
	cmp	rx
	bmi	.xok
	nop
	iwt	rx,#-maxprojXY
.xok

	moves	ry,ry
	bmi	.negy
	nop
	iwt	r0,#maxprojXY
	cmp	ry
	bpl	.yok
	nop
	iwt	ry,#maxprojXY
	bra	.yok
	nop
.negy
	iwt	r0,#-maxprojXY
	cmp	ry
	bmi	.yok
	nop
	iwt	ry,#-maxprojXY
.yok


	from	rx
	add	rx
	add	r0
	add	r0
	to	rx
	add	r0

	from	ry
	add	ry
	add	r0
	add	r0
	to	ry
	add	r0

;	miwt	rz,256
	mlbra	outprojznear1

skipout

oprojsize	=	*-projectpnts_cache
	chkmemoryexceeded	512-oprojsize,<Projectpnts 512B Cache>,<>
;	?oprojsize

	endc




;****************************************************************

; shape outcode checks

mtestoutcodes
	ifne	1

	lms	r0,[m_or_of_outcodes]
	miwt	r1,$1f00
	and	r1		; exit if object is all off any edge
	cmp	r1
	mlbne	mshowobjexit_notdrawn

	; When any vertex has z <= 0 (bit 4 = $10), outprojznear negated -z X/Y
	; outcodes. Reject if every vertex lies outside a 3D frustum half-space
	; (with >=16px margin outside normal 224x192 viewport). Preserve r10,r11,r14.
	lms	r0,[m_or_of_outcodes]
	ibt	r1,#$10
	and	r1
	bne	.mto_checkz
	nop
	mlbra	.mto_done
.mto_checkz

	IFNE	HIRES_512X384
	lms	r0,[m_hires]
	lob
	mlbne	.mto_done		; Pass A/B vanishx=256/0: let Z-clipper handle near-Z cleanly
	ENDC
	miwt	r7,128
	ibt	r8,#0
	IFNE	UNIFIED_BUILD
	lms	r0,[m_widescreen]
	lob
	bne	.mto_noright		; 16:9 X FOV (0.583*Z) exceeds 0.5*Z half-space test
	nop
	ENDC
	lms	r1,[m_vanishx]
	lms	r0,[m_xleft]
	from	r1
	sub	r0
	from	r7
	sub	r0
	bmi	.mto_noleft
	nop
	inc	r8		; bit 0: left half-space valid (<=128px)
.mto_noleft
	lms	r0,[m_xright]
	sub	r1
	from	r7
	sub	r0
	bmi	.mto_noright
	nop
	with	r8
	or	#2		; bit 1: right half-space valid
.mto_noright
	lms	r1,[m_vanishy]
	lms	r0,[m_ytop]
	from	r1
	sub	r0
	from	r7
	sub	r0
	bmi	.mto_notop
	nop
	with	r8
	or	#4		; bit 2: top half-space valid
.mto_notop
	lms	r0,[m_ybot]
	sub	r1
	from	r7
	sub	r0
	bmi	.mto_nobot
	nop
	with	r8
	or	#8		; bit 3: bottom half-space valid
.mto_nobot
	moves	r7,r8
	beq	.mto_done
	nop

	lms	r1,[m_bigx]
	with	r1
	div2
	lms	r2,[m_bigy]
	with	r2
	div2
	lms	r3,[m_bigz]
	with	r3
	div2
	with	r3
	div2

	ibt	r8,#0
	miwt	r9,m_rotpnts
	lms	r12,[m_numpnts]
	moves	r12,r12
	beq	.mto_done
	nop

	mcache
	move	r13,pc
.mto_loop
	to	r4
	mldwi	r9		; rot_x
	with	r4
	div2
	with	r4
	add	r1		; r4 = X/2

	to	r6
	mldwi	r9		; rot_y
	with	r6
	div2
	with	r6
	add	r2		; r6 = Y/2

	to	r5
	mldwi	r9		; rot_z
	with	r5
	div2
	with	r5
	div2
	with	r5
	add	r3		; r5 = Z/4

	from	r4
	add	r5
	add	#3
	bmi	.mto_nleft
	nop
	with	r8
	or	#1
.mto_nleft
	from	r5
	sub	r4
	add	#3
	bmi	.mto_nright
	nop
	with	r8
	or	#2
.mto_nright
	from	r6
	add	r5
	add	#3
	bmi	.mto_ntop
	nop
	with	r8
	or	#4
.mto_ntop
	from	r5
	sub	r6
	add	#3
	bmi	.mto_next
	nop
	with	r8
	or	#8
.mto_next
	loop
	nop

	from	r8
	and	r7
	cmp	r7
	mlbne	mshowobjexit_notdrawn
.mto_done

	endc

	ifne	0

	lms	r1,[m_or_of_outcodes]
	ibt	r0,#$1f
	and	r1		; exit if object needs clipping
	mlbne	mshowobjexit

	endc

	ifne	monscreenobj

	lms	r1,[m_or_of_outcodes]
	ibt	r0,#$1f
	and	r1		; test if object is totally onscreen
	bne	.1
	nop

	lms	r0,[m_objflags]
	miwt	r1,onscreen		; set onscreen flag
	or	r1
	sbk
.1
	endc

;	mlbra	mshowobjend



;********************************************

; get face ptr

;	stop
;	nop

	lms	rshapeptr,[m_faceptr]
	sms	[m_shapeptr],rshapeptr

	mshape_rts

;********************************************

; bsp

;BSP fptr,rel_byte
;if vis then
; shjsr left
; add fptr
; shjsr right
; shrts
;else
; shjsr right 
; shjsr left 
; shrts

;BSPE
;add fptr
;rts 

;BSPEND
;rts

rfptr	equr	12



msh_bspinit

;	stop
;	nop

	miwt	r1,m_bsplist

;	sub	r0
;	mstwi	r1

	sms	[m_bspptr],r1

;	mgetwi	r0
;	mpush	r0		; stack continue addr

	miwt	r0,msh_bspout	; stack bspout addr
	mpush	r0

	mcache

	mshape_rts


msh_bspe
	mgetw	r0
	add	r14

	lms	r1,[m_bspptr]
	mstwi	r1		; add
	sms	[m_bspptr],r1


msh_bspend
	mpop	pc
	nop


	ifne	0
msh_bsp
	inc	r14		; skip vis

	mgetw	r0

	to	rfptr		; rfptr = r14 + relative word
	add	r14

	inc	r14

	move	r13,r14		; save r14

	from	rfptr
	to	r14
	add	#2		; skip faces,np,c,nx,ny,nz

	inc	r14		; skip vis

	mcall	mdo_vis
	nop

	move	r14,r13		; restore r14

	mtest	r0
	bmi	mbspvis
	nop

	mpush	r14

	getb

	lob
	beq	.1
	nop

	to	r14
	add	r14		; right

	mshape_jsr
.1

	mpop	r14		; left

	inc	r14
	
	mshape_rts

mbspvis
	mpush	r14		; stack r14

	inc	r14		; skip relative byte

	mpush	rfptr		; stack rfptr

	mshape_jsr		; left

	mpop	r0
	lms	r1,[m_bspptr]
	mstwi	r1		; add rfptr
	sms	[m_bspptr],r1

	mpop	r14

	getb			; right

	lob
	beq	.1
	nop

	to	r14
	add	r14

	mshape_rts

.1
	mpop	pc
	nop

	endc



	ifne	1
msh_bsp
	mgetbi	r0
	miwt	r1,m_vistab
	add	r1
	ldb	[r0]
	swap

;	inc	r14		; skip vis
;	mgetw	r0
;	to	rfptr		; rfptr = r14 + relative word
;	add	r14

;	inc	r14
;	move	r13,r14		; save r14
;	from	rfptr
;	to	r14
;	add	#2		; skip faces,np,c,nx,ny,nz
;	inc	r14		; skip vis
;	mcall	mdo_vis
;	nop
;	move	r14,r13		; restore r14

	mtest	r0
	bmi	mbspvis
	nop

	inc	r14		; skip fptr word
	inc	r14
	mpush	r14

	getb
	lob
	beq	.1
	nop

	to	r14
	add	r14		; right
	mshape_jsr
.1

	mpop	r14		; left

	inc	r14
	
	mshape_rts

mbspvis
	mgetw	r0
	to	rfptr		; rfptr = r14 + relative word
	add	r14
	inc	r14

	mpush	r14		; stack r14

	inc	r14		; skip relative byte

	mpush	rfptr		; stack rfptr

	mshape_jsr		; left

	mpop	r0
	lms	r1,[m_bspptr]
	mstwi	r1		; add rfptr
	sms	[m_bspptr],r1

	mpop	r14

	getb			; right

	lob
	beq	.1
	nop

	to	r14
	add	r14

	mshape_rts

.1
	mpop	pc
	nop

	endc






	ifne	0
msh_bspout
;	sub	r0
	lms	r1,[m_bspptr]
;	stw	[r1]		; 0 terminate list

;	miwt	r1,m_bsplist
	sms	[m_bspptr],r1
.2
	lms	r1,[m_bspptr]
	dec	r1
	dec	r1
	to	r14
	ldw	[r1]	; get shapeptr
	sms	[m_bspptr],r1

	mtest	r14		; terminate if 0
	beq	.1

	mshape_jsr		; execute until quit

	bra	.2
	nop	
.1
;	mpop	r14		; get continue addr
;	mshape_rts

	mlbra	mshowobjend	; exit
	endc


	ifne	1
msh_bspout
;	mlbra	mshowobjend	; exit

	sub	r0
	lms	r1,[m_bspptr]
	stw	[r1]		; 0 terminate list

	miwt	r0,m_bsplist
	sms	[m_bspptr],r0
.2
	lms	r1,[m_bspptr]
	to	r14
	mldwi	r1	; get shapeptr
	sms	[m_bspptr],r1

	mtest	r14		; terminate if 0
	beq	.1

	mshape_jsr		; execute until quit

	bra	.2
	nop	
.1
;	mpop	r14		; get continue addr
;	mshape_rts

	mlbra	mshowobjend	; exit
	endc




;	BSP	HELLA_f1,.bsp2
;	BSPE	HELLA_f3
;.bsp2	BSP	HELLA_f4,.bsp5
;	BSP	HELLA_f6,.bsp7
;	BSP	HELLA_f8,.bsp9
;	BSP	HELLA_f10,.bsp11
;	BSPE	HELLA_f12
;.bsp11	BSPE	HELLA_f13
;.bsp9	BSPE	HELLA_f14
;.bsp7	BSPE	HELLA_f15
;.bsp5	BSP	HELLA_f16,.bsp17
;	BSPE	HELLA_f18
;.bsp17	BSPE	HELLA_f19


;	BSPINIT
;	BSP	F1,.node
;	BSPE	F3
;.NODE	BSPE	F2


; VIS
; f3 f1 f2

; NOT VIS
; f2 f3


;********************************************


; groups



rzptr		equr	5
rmaxzptr	equr	6
rmaxz		equr	7
rrotzptr	equr	9
rnumgroups	equr	12


msh_groups

mzsortinit
	mgetbi	rnumgroups

;	miwt	r0,-m_zbuf-m_zbuf
	miwt	r0,-m_zbuf
	add	rnumgroups
	add	rshapeptr
	sms	[m_grouptab],r0

	sms	[m_groupnum],rnumgroups
	sms	[m_numgroups],rnumgroups

	miwt	rrotzptr,m_rotpnts+4	; rotated z ptr
	miwt	rzptr,m_zbuf

	mcache

	move	r13,pc

mzsortinitloop
	mgetbi	r0
	umult	#6
	add	rrotzptr
	ldw	[r0]		; get signed z
	stw	[rzptr]		; store unsigned z
	inc	rzptr
	loop
	inc	rzptr

zsortinitsize	=	*-mzsortinitloop
;	?zsortinitsize



;************************************************


mgrouploop
	miwt	rzptr,m_zbuf
	miwt	rmaxz,-32768
;	move	rmaxzptr,rzptr
	lms	r12,[m_numgroups]

	mcache

	move	r13,pc

mzsortloop
	ldw	[rzptr]
	cmp	rmaxz
	blt	mzsortloop1
	nop
	move	rmaxz,r0
	move	rmaxzptr,rzptr
mzsortloop1
	inc	rzptr
	loop
	inc	rzptr


zsortsize	=	*-mzsortloop
;	?zsortsize

	miwt	r0,-32768
	stw	[rmaxzptr]	

	lms	r0,[m_grouptab]
;	add	rmaxzptr
	to	rshapeptr
	add	rmaxzptr      

	mgetw	r0			; get group addr
	move	rshapeptr,r0


;	mlbra	mfaces			; call faces
;mnextgroup

	mshape_jsr

	lms	r0,[m_groupnum]
	dec	r0
	bne	mgrouploop
	sbk

	mlbra	mshowobjend


msh_s_spritevis
	mgetbi	r0

	miwt	r1,m_vistab
	add	r1
	ldb	[r0]
	swap
	
	hib
;	bra	msh_sprite
	bmi	msh_s_sprite
	nop

	inc	r14		; skip p1,colour,size
	inc	r14
	inc	r14
	mshape_rts



;*************************************************

; sprite
;
;	db	p1,colour,size

msh_s_sprite
	mgetbi	r0		; get p1
	to	r3
	umult	#6		; p1*6


	miwt	r1,m_projpnts	; projpnt 1
	from	r3
	to	r2
	add	r1

	mldwi	r2		; x
	sms	[m_sprx],r0
	ldw	[r2]		; y
	sms	[m_spry],r0
	miwt	r1,m_projpnts	; p1 x

	miwt	r1,m_rotpnts+4	; rotpnt 1 z
	from	r3
	add	r1
	ldw	[r0]		; rot z
	lms	r1,[m_bigz]
	add	r1
	sms	[m_sprz],r0

;	miwt	r1,256		; if z<minz then skip drawing
	miwt	r1,32		; if z<32 then skip drawing
;	miwt	r1,0		; if z<0 then skip drawing
	sub	r1
	bmi	.zclipped
	nop

	mcall	mdo_colour
	nop
	
	inc	r14		; skip colour byte

	mgetbi	r0		; get size
;	ibt	r0,#32

	lms	r0,[m_sprmask]	; *HACK* get size from sprmask
	lob
	inc	r0
	sms	[m_sprsize],r0
	
	miwt	r1,256		; scale = 1 (i.e. 1<<8)
	add	r0
	swap
	bpl	.not64
	nop

	with	r1		; halve scale if size = 64
	lsr
.not64	
	sms	[m_sprxscale],r1

	sms	[m_shapeptr],r14

;	lms	r0,[m_viewrotz]
;	lob
	sub	r0
	sms	[m_sprangle],r0

	mcall	mshowspr	; draw rotated scaled sprite
	nop

	lms	r0,[m_shapebank]
	romb
	lms	r14,[m_shapeptr]

	mshape_rts

.zclipped
	inc	r14		; skip colour,size
	inc	r14
	mshape_rts


;*************************************************



; faces

;	db	vis,fnumpnts,colour,p1,p2,...pn
;	db	fnumpnts,colour,nx,ny,nz,p1,p2,...pn

;	db	vis,fnumpnts,colour,normal,p1,p2,...pn

;poly	db	colour,vis,p4...pn
;fendq	db	255
;fend	db	254
;line	db	253,colour,p1,p2

; mat					romsin	angles		mat
; rot	to rotpnts			rompnt	mat		rot
; proj	from rotpnts to projpnts	romztab	rot		proj

; vis	from projpnts to vistab		romvis	proj		vis
; lite	from vnormals to inttab		romvnor	vnorm		int
; lite	from normals to litetab		romnorm	norm		lite
; bsp	to bsplist			rombsp	vis		bsp
; copy	from bsplist to drawlist	romface	vis,proj,colr	draw
; draw	from drawlist			romgrad	draw		screen

;
; faces
;  vis	 p1,p2,p3
;   lite nx,ny,nz
;   copy p1...pn
;   outc p1...pn
;   clip p1...pn
;   draw p1...pn


; expfaces
;
; colour
; rot and scale normal vector
; add vector to each rot point and project
; copy
; draw


; Pre-header cold handlers (outside 512B cache window)
mscan_pre_tramp
	move	r12,r0
	miwt	pc,mdrawpoly
	nop

mfaces_exp_cold_jmp
	miwt	pc,mfaces_exp_cold
	nop

mfacesend
	IFNE	MODE3_256X224_8BPP
	IFNE	GOURAUD_8BPP_SHADING
	move	r1,r0
	sub	r0
	sms	[m_gn_active],r0
	move	r0,r1
	ENDC
	ENDC
	inc	r0		; if numpts = -1 then fend
	lob
	beq	.2
	nop
	mshape_rts
.2
	mpop	pc		; else quit
	nop

msh_faces
mfaces
	IFNE	MODE3_256X224_8BPP
	lms	r0,[m_mode3]
	lob
	bne	.mf_m3_nodith
	nop
	ibt	r0,#2		; dither on (4bpp menus)
	bra	.mf_m3_cm
	nop
.mf_m3_nodith
	sub	r0		; dither off (Mode 4 8bpp)
.mf_m3_cm
	cmode
	ELSEIF
	ibt	r0,#2		; dither on
	cmode
	ENDC
	lms	r0,[m_expcnt]
	mtest	r0
	bne	mfaces_exp_cold_jmp
	nop
	IFNE	MODE3_256X224_8BPP
	IFNE	GOURAUD_8BPP_SHADING
	mlbra	mgn_build_vnorms_cold
	ENDC
	ENDC
	bra	mfaces_recache
	nop

mface_col_shadow_tramp
	miwt	pc,mface_col_shadow_cold
	nop

mface_col_special_tramp
	miwt	pc,mface_col_special_cold
	nop

	; Align mscanstart_recache to a 16-byte boundary so mscanstart_recache & mfaces_recache share CBR
	ifne	(*)&1
	nop
	endc
	ifne	(*)&2
	nop
	nop
	endc
	ifne	(*)&4
	rept	4
	nop
	endr
	endc
	ifne	(*)&8
	rept	8
	nop
	endr
	endc

; ===== BEGIN UNIFIED 512-BYTE CACHE BLOCK =====
mscanstart_recache
	mcache
	bra	mscan_pre_tramp
	nop

mfaces_recache
	mcache
mfaceloop
	getb			; numpts
	lob
	bmi	mfacesend
	inc	r14

	ibt	r1,#$3f
	to	r2
	and	r1
	sms	[m_fnumpnts],r2

	dec	r2
	dec	r2
	beq	misline
	inc	r14

mfaceloop1
	dec	r14
	getb
	with	r14
	add	#7

	miwt	r1,m_vistab	; get vis
	add	r1
	ldb	[r0]
	swap

mvistest
	hib
	bmi	misvis
	nop

; isnotvis (non-exploding fast path; r2 already holds fnumpnts - 2 from above!)
	with	rshapeptr
	bra	mfaceloop
	add	r2		; add fnumpnts - 2

; isvis
misvis
	with	rshapeptr
	sub	#6

misline
	; Inlined hot fixed / depth-cued / light-sourced color engine (100% cached inside 512B window!)
	move	r2,r14			; r2 = saved rshapeptr (colour byte)
	IFNE	MODE3_256X224_8BPP
	mlbra	mface_col_8bpp_cold
	ELSEIF
	lms	r4,[m_objflags]
	from	r4
	hib
	ibt	r1,#drawshadow>>8
	and	r1
	bne	mface_col_shadow_tramp	; cold: shadow pass (short branch!)
	nop

	getb				; r0 = colour byte
	add	r0			; colourbyte << 1
	ibt	r1,#default_c>>16
	from	r1
	romb
	lms	r1,[m_colourptr]
	to	r14
	add	r1
	mgetw	r3			; r3 = colourptr[colourbyte<<1]

	from	r3
	hib				; 0..61 light-sourced, 62 depth, 63 fixed, >=64 special ($C0)
	ibt	r1,#62
	cmp	r1
	blt	.fc_lite
	nop
	beq	.fc_depth
	nop
	inc	r1			; r1 = 63
	cmp	r1
	bne	mface_col_special_tramp	; >=64 -> textured / animated / smooth (short branch!)
	nop
.fc_fixed
	from	r3
	lob
	bra	.fc_done
	colour

.fc_depth
	from	r3
	lob
	lms	r3,[m_depthsptr]
	to	r14
	add	r3
	bra	.fc_done
	getc

.fc_lite
	mtest	r4			; r4 = m_objflags; bit 15 = litesrc
	bpl	.fc_fixed
	nop
	add	r0			; r0 = litesrc tab << 1
	lms	r6,[m_shadestab]
	to	r14
	add	r6
	mgetw	r6			; r6 = shadetab addr
	lms	r0,[m_shapebank]
	romb
	move	r14,r2
	inc	r14			; skip colour byte -> nx, ny, nz
	mgetbi	r0
	lms	r4,[m_rotlightx]
	to	r5
	mult	r4
	mgetbi	r0
	lms	r4,[m_rotlighty]
	mult	r4
	to	r5
	add	r5
	getb
	lms	r4,[m_rotlightz]
	mult	r4
	add	r5
	asr
	asr
	hib
	sex
	sub	#6			; clamp dot in [6..15] -> [0..9]
	bpl	.fc_l1
	nop
	sub	r0
.fc_l1
	sub	#9
	bmi	.fc_l2
	nop
	sub	r0
.fc_l2
	add	#9
	ibt	r4,#default_c>>16
	from	r4
	romb
	from	r6
	to	r14
	add	r0
	getc

.fc_done
	lms	r0,[m_shapebank]
	romb
	from	r2
	to	r14
	add	#4			; advance past colour + nx,ny,nz to vertex indices
	ENDC

; copy poly pnts to polybuf (non-exploding flat/depth/light path; tex/smooth jump via mface_col_special_cold)

rx	equr	1
ry	equr	2
rpnt	equr	4
rpolyptr	equr	6
routcode	equr	5
rprojbuf	equr	9

mcopypoly
	miwt	rprojbuf,m_projpnts
	miwt	rpolyptr,m_polybuf
	lms	r12,[m_fnumpnts]

moff_copypoly
	ibt	routcode,#0
	move	r13,pc

	mgetbi	r0		; p1
	umult	#6		; p1*6
	to	rprojptr
	add	rprojbuf

	mldwi	rprojptr	; x1
	mstwi	rpolyptr
	mldwi	rprojptr	; y1
	stw	[rpolyptr]
	inc	rpolyptr
	ldw	[rprojptr]	; outcode (word needed for complemented high byte in mchkpoly)
	to	routcode
	or	routcode	; or of all poly point outcodes
	loop
	inc	rpolyptr

	sms	[m_shapeptr],rshapeptr
	from	routcode
	lob
	mlbne	mchkpoly_flat
	lms	r12,[m_fnumpnts]

mfaceon
	sms	[m_clip2drsp],rsp
	sub	r0
	romb

; Unified mdrawpoly / mscan_poly inside the same 512B cache window (mline moved out-of-line!)
mdrawpoly
mscanstart
	from	r12
	sub	#2
	mlbeq	mline

; Polygon scan converter
rx	equr	1
ry	equr	2
rdy2	equr	3
rtr1	equr	4
rtr2	equr	5
rtr	equr	6
rx1	equr	7
rx1inc	equr	8
rx2	equr	9
rx2inc	equr	10
rdy1	equr	11
rdx1	equr	rx1inc
rdx2	equr	rx2inc
rnpts	equr	3
rymax	equr	8

mscan_poly
	from	r12
	add	r12
	add	r0
	move	rnpts,r0	; npts << 2

	miwt	rtr1,m_polybuf
	from	rtr1
	to	rtr2
	add	r0		; tr2 = tr1 + (npts << 2)

	miwt	ry,1023		; init ymin
	ibt	rymax,#0	; init ymax
	move	r13,pc

	ldb	[rtr1]		; copy x
	stb	[rtr2]
	inc	rtr1
	inc	rtr1
	inc	rtr2
	inc	rtr2
	ldb	[rtr1]		; copy y
	stb	[rtr2]

	cmp	ry		; find ymin
	bpl	.ms_1
	inc	rtr2
	move	ry,r0
	move	rtr,rtr1
.ms_1
	sub	rymax
	bmi	.ms_2
	inc	rtr2
	to	rymax
	add	rymax
.ms_2
	inc	rtr1
	loop			; next vertex
	inc	rtr1

	from	ry
	sub	rymax
	beq	mfacelabel
	nop

	dec	rtr		; tr = tr - 2
	dec	rtr

	from	rtr
	to	rtr2
	add	rnpts		; tr2 = tr1 + npts

	to	rdx1
	ldb	[rtr]		; get x1

	with	rtr		; skip x,y
	add	#4

	to	rx2
	from	rdx1
	swap			; x2 = x1 * 256

	with	rdy2		; dy2 = 0
	bra	mnewx1init
	sub	rdy2

mscanhline
mscanexit
mfacelabel
	lms	r0,[m_shapebank]
	romb
	lms	rsp,[m_clip2drsp]
mfacelabel2
	lms	rshapeptr,[m_shapeptr]
mfacenotvis
	lms	r0,[m_expcnt]
	lob
	mlbne	mfaces_exp_cold
	miwt	pc,mfaceloop
	nop

mnewx1
	ibt	r0,#127
	add	rx1
	to	rx1		; x1 = x1 >> 8
	hib

	lms	rtr,[m_tr1]
mnewx11
	move	rdx1,rx1	; dx = x1

mnewx1init
	to	rx1
	ldb	[rtr]		; x1
	inc	rtr
	inc	rtr

	ldb	[rtr]		; y1
	inc	rtr
	inc	rtr

	to	rdy1
	sub	ry		; dy1 = y1 - y
	bmi	mscanexit	; if dy1<0 then exit (short branch!)
	nop
	beq	mnewx11		; if dy1=0 then get next vertex
	nop

	miwt	r0,reciptab16s
	add	rdy1
	to	r14
	add	rdy1		; r14 = reciptab + dy1 * 2

	sms	[m_tr1],rtr

	from	rx1
	sub	rdx1		; r0 = (x1 - dx)

	to	r6
	getb
	inc	r14

	from	rdx1		; x1 = dx
	to	rx1
	swap

	with	r6
	getbh			; r6 = 32768 / dy1

	lmult
	with	r4
	add	r4
	rol			; x1inc = (r6 * r0) << 1

	lob
	swap
	with	r4
	hib
	to	rx1inc
	or	r4
	with	rx1inc
	db	$3f,$50		; adc #0 -> round negative slope toward 0 (prevents <0 underflow)

mnewx2
	moves	r0,rdy2
	bne	mhlines
	nop
mnewx2_go
	ibt	r0,#127
	add	rx2
	to	rx2		; x2 = x2 >> 8
	hib

mnewx21
	move	rdx2,rx2	; dx = x2

	dec	rtr2
	dec	rtr2
	ldb	[rtr2]		; y2

	dec	rtr2
	dec	rtr2
	to	rx2
	ldb	[rtr2]		; x2

	to	rdy2
	sub	ry		; dy2 = y2 - y
	bmi	mscanexit	; if dy2<0 then exit (short branch!)
	nop
	beq	mnewx21		; if dy2=0 then get next vertex
	nop

	miwt	r0,reciptab16s
	add	rdy2
	to	r14
	add	rdy2		; r14 = reciptab + dy2

	from	rx2
	sub	rdx2		; r0 = (x2 - dx)

	to	r6
	getb
	inc	r14

	from	rdx2		; x2 = dx
	to	rx2
	swap

	with	r6
	getbh			; r6 = 32768 / dy2

	lmult
	with	r4
	add	r4
	rol			; x2inc = (r6 * r0) << 1

	lob
	swap
	with	r4
	hib
	to	rx2inc
	or	r4
	with	rx2inc
	db	$3f,$50		; adc #0 -> round negative slope toward 0 (prevents <0 underflow)

mhlines
hlines1
	from	rx1		; x = (rx1)>>8
	to	rx
	hib

	from	rx2
	hib
	to	r12
	sub	rx		; r12 = (rx2>>8) - (rx1>>8)
	bmi	hlines3
	inc	r12		; r12 = pixel count (1..256)
hlines2
	move	r13,pc
	loop
	plot
hlines3
	with	rx1
	add	rx1inc
	with	rx2
	add	rx2inc
	dec	rdy1
	beq	.hl_nx1		; rdy1 == 0 -> delay slot decrements rdy2!
	dec	rdy2
	bne	hlines1		; rdy1 != 0 && rdy2 != 0 (ZERO false exits!)
	inc	ry
	miwt	pc,mnewx2_go	; rdy1 != 0 && rdy2 == 0 -> jump straight past rdy2 test!
	nop
.hl_nx1
	inc	ry
	miwt	pc,mnewx1
	nop
unified_cache_size	=	*-mscanstart_recache
	chkmemoryexceeded	512-unified_cache_size,<Unified 512B Cache>,<>
; ===== END UNIFIED 512-BYTE CACHE BLOCK =====

; Out-of-line cold handlers for Unified 512B Cache (do NOT flush cache except mline!)
mface_col_shadow_cold
	mcall	mdo_colour_face
	nop
	mlbra	mcopypoly

mface_col_special_cold
	miwt	r11,.spec_ret
	mlbra	mdo_col_special_cold
.spec_ret
	with	rshapeptr
	add	#4
	lms	r0,[m_texturemap]
	mtest	r0
	mlbne	mcopypoly_tex_cold
	mlbra	mcopypoly

; Out-of-line Bresenham line drawer (rare 2-point lines; keeps 114B free for inlined color engine)
rx1	equr	r1
ry1	equr	r2
rx2	equr	r3
ry2	equr	r4
rxi	equr	r5
ryi	equr	r6
rmpt	equr	r7
rcnt	equr	r12

mline
	mcache
	miwt	rmpt,m_polybuf
	to	rx1
	mldwi	rmpt
	to	ry1
	mldwi	rmpt
	to	rx2
	mldwi	rmpt
	to	ry2
	ldw	[rmpt]

	ibt	rxi,#1
	with	rx2
	sub	rx1
	bpl	.ml_1
	nop
	ibt	rxi,#-1
	mneg	rx2
.ml_1
	ibt	ryi,#1
	with	ry2
	sub	ry1
	bpl	.ml_3
	nop
	ibt	ryi,#-1
	mneg	ry2
.ml_3
	from	rx2
	sub	ry2
	bmi	.ml_largery
	nop

	move	rcnt,rx2
	inc	rcnt
	lsr
	sub	ry2
	move	r13,pc
	bcs	.ml_5
	plot
	add	rx2
	with	ry1
	add	ryi
.ml_5
	dec	rx1
	with	rx1
	add	rxi
	loop
	sub	ry2
	mlbra	mfacelabel_recache

.ml_largery
	move	rcnt,ry2
	inc	rcnt
	mneg	r0
	lsr
	sub	rx2
	move	r13,pc
	bcs	.ml_6
	plot
	add	ry2
	with	rx1
	add	rxi
.ml_6
	dec	rx1
	with	ry1
	add	ryi
	loop
	sub	rx2
	mlbra	mfacelabel_recache

; Cold handler for exploding shapes (m_expcnt != 0)
mfaces_exp_cold
	mcache
.exp_loop
	getb
	lob
	bmi	.exp_end
	inc	r14

	ibt	r1,#$3f
	to	r2
	and	r1
	sms	[m_fnumpnts],r2

	dec	r2
	dec	r2
	beq	.exp_line
	inc	r14

	dec	r14
	getb
	with	r14
	add	#7
	miwt	r1,m_vistab
	add	r1
	ldb	[r0]
	swap
	hib
	bmi	.exp_vis
	nop
	mlbra	mexpfacesnvis
.exp_vis
	with	rshapeptr
	sub	#6
.exp_line
	mcall	mdo_colour
	nop
	with	rshapeptr
	add	#4
	mlbra	mexpfacesvis
.exp_end
	mlbra	mfacesend

; Cold textured / smooth-shaded poly copy (outside 512B cache window)
rx	equr	1
ry	equr	2
rpnt	equr	4
rpolyptr	equr	6
routcode	equr	5
rprojbuf	equr	9

mcopypoly_tex_cold
	miwt	rprojbuf,m_projpnts
	miwt	rpolyptr,m_polybuf
	lms	r12,[m_fnumpnts]
	lms	r0,[m_objflags]
	add	r0
	bpl	moff_tex_init
	nop

.ontex_init
	move	r13,pc

	mgetbi	rpnt		; p1
	from	rpnt
	umult	#6		; p1*6
	to	rprojptr
	add	rprojbuf

	mldwi	rprojptr	; x1
	mstwi	rpolyptr
	ldw	[rprojptr]	; y1
	mstwi	rpolyptr

; copy texture map coords
	lms	r0,[m_texturemap]
	inc	r0		; smooth shaded?
	beq	.ontex_uv
	nop
	miwt	r0,m_intpnts
	add	rpnt
	ldb	[r0]
	mstwi	rpolyptr
	mstwi	rpolyptr
	bra	mskiptex2
	nop
.ontex_uv
	sms	[m_shapeptr],rshapeptr
	ibt	r0,#default_c>>16
	romb
	lms	r14,[m_texptr]
	mgetbi	r0		; xp1
	mstwi	rpolyptr
	mgetbi	r0		; yp1
	mstwi	rpolyptr
	sms	[m_texptr],r14
	lms	r0,[m_shapebank]
	romb
	lms	rshapeptr,[m_shapeptr]
mskiptex2
	loop
	nop

	sms	[m_shapeptr],rshapeptr
	mlbra	mfaceon_tex

moff_tex_init
	ibt	routcode,#0
	move	r13,pc

	mgetbi	rpnt		; p1
	from	rpnt
	umult	#6		; p1*6
	to	rprojptr
	add	rprojbuf

	mldwi	rprojptr	; x1
	mstwi	rpolyptr
	mldwi	rprojptr	; y1
	mstwi	rpolyptr
	ldw	[rprojptr]	; outcode
	to	routcode
	or	routcode	; or of all poly point outcodes

	lms	r0,[m_texturemap]
	inc	r0		; smooth shaded?
	beq	.offtex_uv
	nop
	miwt	r0,m_intpnts
	add	rpnt
	ldb	[r0]
	mstwi	rpolyptr
	mstwi	rpolyptr
	bra	mskiptex
	nop
.offtex_uv
	sms	[m_shapeptr],rshapeptr
	ibt	r0,#default_c>>16
	romb
	lms	r14,[m_texptr]
	mgetbi	r0		; xp1
	mstwi	rpolyptr
	mgetbi	r0		; yp1
	mstwi	rpolyptr
	sms	[m_texptr],r14
	lms	r0,[m_shapebank]
	romb
	lms	rshapeptr,[m_shapeptr]
mskiptex
	loop
	nop

	sms	[m_shapeptr],rshapeptr

;**********************************************
; check poly outcodes (and unclipped route for mexpfaces / offscreen tex)
; Note: moff_tex_init falls straight through into mchkpoly preserving m_texturemap!
mchkpoly
	from	routcode
	lob
	bne	mchkpoly_clip		; clipped -> check 3D / 2D clip
	nop
	lms	r0,[m_texturemap]
	mtest	r0
	bne	mfaceon_tex
	nop
.unclip_recache
	lms	r0,[m_fnumpnts]
	sms	[m_clip2drsp],rsp
	ibt	r1,#0
	from	r1
	romb
	mlbra	mscanstart_recache
mchkpoly_clip
.2
	ibt	r0,#$10
	and	routcode
	beq	.1			; skip if no points z clipped
	nop

	miwt	r1,$1000
	from	r1
	and	routcode
	sub	r1
	IFNE	MODE3_256X224_8BPP
	mlbne	mfacelabel2_recache	; skip if all points z clipped
	ELSEIF
	bne	mfacelabel2_recache	; skip if all points z clipped
	nop
	ENDC

	lms	r0,[m_texturemap]	; don't 3d clip texture maps!
	hib
	mlbne	mfacelabel2_recache

	lms	r0,[m_fnumpnts]
	with	rshapeptr		; reset to start of poly points
	sub	r0

	mcall	mclippoly3d
	nop

	mtest	r0
	beq	mfacelabel2_recache
	nop
	bra	mclppoly2d
	nop
.1
	miwt	r1,$0f00
	from	r1
	and	routcode
	sub	r1
	bne	mfacelabel2_recache	; skip if all clipped off one edge
	nop

	lms	r0,[m_texturemap]
	hib
	bne	mcliptex
	nop

	lms	r0,[m_fnumpnts]
mclppoly2d
	mcall	mtclippoly2d		; Pete clip 2d
	nop
	mtest	r0
	beq	mfacelabel2_recache
	nop
	sms	[m_clip2drsp],rsp
	ibt	r1,#0
	from	r1
	romb
	mlbra	mscanstart_recache

mcliptex
	lms	r0,[m_fnumpnts]
mtxclppoly2d
	mcall	mtxclippoly2d
	nop
	mtest	r0
	beq	mfacelabel2_recache
	nop
	bra	mfaceon_tex_n
	nop

mfaceon_tex
	lms	r0,[m_fnumpnts]
mfaceon_tex_n
	sms	[m_clip2drsp],rsp
	ibt	r1,#0
	from	r1
	romb
	mlbra	mtscanstart

; Clipped flat/depth/light face entry from unified 512B cache (routcode.lo != 0 guaranteed)
mchkpoly_flat
	sub	r0
	sms	[m_texturemap],r0
	mlbra	mchkpoly_clip

mfacelabel_recache
	IFNE	MODE3_256X224_8BPP
	lms	r0,[m_mode3]
	lob
	bne	.mfl_m3_nodith
	nop
	ibt	r0,#2
	bra	.mfl_m3_cm
	nop
.mfl_m3_nodith
	sub	r0
.mfl_m3_cm
	cmode
	ELSEIF
	ibt	r0,#2
	cmode
	ENDC
	lms	r0,[m_shapebank]
	romb
	lms	rsp,[m_clip2drsp]
mfacelabel2_recache
	lms	rshapeptr,[m_shapeptr]
	lms	r0,[m_expcnt]
	mtest	r0
	mlbne	mfaces_exp_cold
	mlbra	mfaces_recache



; circle 8	       0,colour,x1,y1,radius
; dot	 4	       1,colour,x1,y1
; line   6	       2,colour,x1,y1,x2,y2
; poly   2+2n 	  numpts,colour,x1,y1,...,xn,yn
; tpoly	 2+4n  64+numpts,texptr,x1,y1,xp1,yp1,...,xn,yn,xpn,ypn

; dec 91
;m 25 2  9 16 23 30
;t 26 3 10 17 24 31
;w 27 4 11 18 25  1
;t 28 5 12 19 26
;f 29 6 13 20 27
;s 30 7 14 21 28
;s  1 8 15 22 29

;************************************************


msh_endshape

mshowobjend

;	?mshowobjend-mfacesend


	ifne	0

; draw all points


rx	equr	1
ry	equr	2
rprojptr	equr	3


	sub	r0		; no dither
	cmode
	ibt	r0,#15		; colour 15
	colour


	miwt	rprojptr,m_projpnts
	lms	r12,[m_numpnts]
	move	r13,pc

	to	rx
	mldwi	rprojptr	; get x
	to	ry
	mldwi	rprojptr	; get y

	mldwi	rprojptr	; get outcode
	lob			; plot on screen points
	bne	misoffscreen
	nop
	plot
misoffscreen

	loop
	nop

	endc



;**********************************************


mshowobjexit

;	mlbra	mcopy


; flush plot buffer

	ibt	r1,#0
	ibt	r2,#0 
	mrpix
	nop
	nop

;	mlbra	mdrawsphere

	mpop	pc
	nop

	stop
	nop



mshowobjexit_notdrawn
	ifne	mario_stats3d

	mincm	m_shapes_notdrawn

	endc

	bra	mshowobjexit
	nop




mshowobjsize	=	mshowobjend-mshowobj

;	?mshowobjsize






;**********************************************
;**********************************************
;**********************************************
;**********************************************





	ifne	0

; inc angles

	lms	r0,[m_roty]
	add	#0
	sbk

	lms	r0,[m_rotx]
	sub	#1
	sbk


; memory debug

	miwt	r0,m_rotpnts
	miwt	r1,m_rotpnts+3
	miwt	r2,m_rotpnts+6
	miwt	r3,m_rotpnts+9
	miwt	r4,m_projpnts
	miwt	r5,m_projpnts+3
	miwt	r6,m_projpnts+6
	miwt	r7,m_projpnts+9
	miwt	r8,m_mat1211
	miwt	r9,m_mat2113
	miwt	r10,m_mat2322
	miwt	r11,m_mat3231
	miwt	r12,m_mat0033
;	miwt	r11,m_bigx
;	miwt	r12,m_bigy
;	miwt	r13,m_bigz
	miwt	r14,m_or_of_outcodes

;	mlbra	mnextframe

	stop

	endc


;**********************************************
;**********************************************
;**********************************************



	ifne	1

rx	equr	1
ry	equr	2
rz	equr	3
rrotbuf	equr	6
rrotptr	equr	7
rpolyptr	equr	8
rbigx	equr	6
rbigy	equr	6
rbigz	equr	6
rexpcnt	equr	9


mexpfacesvis
	mcall	mexpfacesinit
	nop

.projloop
	mgetbi	r0		; p1
	umult	#6		; p1*6
	miwt	rrotbuf,m_rotpnts
	to	rrotptr
	add	rrotbuf

	mldwi	rrotptr	; x
	lms	rbigx,[m_x1]
	to	rx
	add	rbigx

	mldwi	rrotptr	; y
	lms	rbigy,[m_y1]
	to	ry
	add	rbigy

	mldwi	rrotptr	; z
	lms	rbigz,[m_z1]
	to	rz
	add	rbigz

	mcall	mprojectpnt
	nop

	from	rx
	mstwi	rpolyptr	; x
	from	ry
	mstwi	rpolyptr	; y

	lms	rz,[m_or_of_outcodes]
	or	rz
	sbk

; copy texture map coords

	lms	r0,[m_texturemap]
	hib
	beq	.skiptex2
	nop

	ibt	r0,#default_c>>16
	romb

	sms	[m_shapeptr],rshapeptr
	lms	r14,[m_texptr]
	mgetbi	r0		; xp1
	mstwi	rpolyptr
	mgetbi	r0		; yp1
	mstwi	rpolyptr
	sms	[m_texptr],r14

	lms	r0,[m_shapebank]
	romb

	lms	rshapeptr,[m_shapeptr]
.skiptex2

	lms	r0,[m_cnt]
	dec	r0
	bne	.projloop
	sbk

	lms	r5,[m_or_of_outcodes]
	sms	[m_shapeptr],rshapeptr

	mlbra	mchkpoly



;**********************************************************


mexpfacesnvis
	with	rshapeptr
	sub	#6

	mcall	mdo_colour
	nop

	with	rshapeptr
	add	#4

	mcall	mexpfacesinit
	nop

	lms	r0,[m_fnumpnts]
	with	rshapeptr
	add	r0
	dec	rshapeptr

.projloop
	getb	r0		; p1
	dec	r14
	umult	#6		; p1*6
	miwt	rrotbuf,m_rotpnts
	to	rrotptr
	add	rrotbuf

	mldwi	rrotptr	; x
	lms	rbigx,[m_x1]
	to	rx
	add	rbigx

	mldwi	rrotptr	; y
	lms	rbigy,[m_y1]
	to	ry
	add	rbigy

	mldwi	rrotptr	; z
	lms	rbigz,[m_z1]
	to	rz
	add	rbigz

	mcall	mprojectpnt
	nop

	from	rx
	mstwi	rpolyptr	; x
	from	ry
	mstwi	rpolyptr	; y

	lms	rz,[m_or_of_outcodes]
	or	rz
	sbk

; copy texture map coords

	lms	r0,[m_texturemap]
	hib
	beq	.skiptex2
	nop

	ibt	r0,#default_c>>16
	romb

	sms	[m_shapeptr],rshapeptr
	lms	r14,[m_texptr]
	mgetbi	r0		; xp1
	mstwi	rpolyptr
	mgetbi	r0		; yp1
	mstwi	rpolyptr
	sms	[m_texptr],r14

	lms	r0,[m_shapebank]
	romb

	lms	rshapeptr,[m_shapeptr]
.skiptex2

	lms	r0,[m_cnt]
	dec	r0
	bne	.projloop
	sbk

	lms	r0,[m_fnumpnts]
	with	rshapeptr
	add	r0
	inc	rshapeptr

	lms	r5,[m_or_of_outcodes]
	sms	[m_shapeptr],rshapeptr

	mlbra	mchkpoly





mexpfacesinit

	sub	r0
	sms	[m_texturemap],r0


;	iwt	r2,#$99
;	lms	r0,[m_expcnt]
;	ibt	r3,#6
;	cmp	r3
;	bcs	.2
;	nop
	
;	add	rshapeptr
;	and	#1
;	beq	.2
;	nop
;	iwt	r2,#$ee
;.2
;	from	r2
;	colour
	with	rshapeptr
	sub	#3


	ifne	SPEED_MODE
	lms	rexpcnt,[m_expcnt]	; $00xx: 0..60 normal (>>2), $80+cnt half (>>3), $C0+cnt qtr (>>4)
	from	rexpcnt
	swap
	bpl	.expmask_done
	nop
	miwt	r6,$c000
	and	r6
	ibt	r6,#$3f
	with	rexpcnt
	and	r6
	to	rexpcnt
	add	rexpcnt
.expmask_done
	elseif
	lms	rexpcnt,[m_expcnt]
	endc

	mgetbsi	rx
	mgetbsi	ry
	mgetbsi	rz
	mneg	rx
	mneg	rz

	mdotprod16mq	m_mat11,m_mat21,m_mat31

	mult	rexpcnt
	mexp_asr
	lms	r6,[m_bigx]
	add	r6
	sms	[m_x1],r0

	mdotprod16mq	m_mat12,m_mat22,m_mat32

	mtest	r0
	bmi	.1
	nop
	mneg	r0
.1
	mult	rexpcnt
	mexp_asr
	lms	r6,[m_bigy]
	add	r6
	sms	[m_y1],r0

	mdotprod16mq	m_mat13,m_mat23,m_mat33

	mult	rexpcnt
	mexp_asr
	lms	r6,[m_bigz]
	add	r6
	sms	[m_z1],r0

	sub	r0
	sms	[m_or_of_outcodes],r0
	miwt	rpolyptr,m_polybuf
	lms	r0,[m_fnumpnts]
	sms	[m_cnt],r0

	jmp	r11
	nop



	endc



;**********************************************************


	ifne	0

; select texture map addr from textab using colour byte

	lms	r1,[m_texturemap]
	mtest	r1
	beq	.1
	nop

	sms	[m_shapeptr],rshapeptr	; save shapeptr
	move	r1,r0			; save colour
	miwt	r2,textab
	and	#7
	add	r0
	to	r14
	add	r2
	mgetw	r0
	sms	[m_sprdata],r0		; = textab[(colour&7)*2]
	ibt	r0,#4
	sms	[m_sprbank],r0		; texture ROM bank
	move	r0,r1			; restore colour
	lms	rshapeptr,[m_shapeptr]	; restore shapeptr

	miwt	r0,texturexy
	sms	[m_texptr],r0

	mlbra	misline			; no light source if textured
.1

	endc

;**********************************************************






	ifne	1

; 15	animated    )if both set
; 14	textured    )then smooth shaded
; 13..8	light source table 
;  7..4	colour2
;  3..0	colour1

; animated	animtab7
; textured	texture3
; litesrcd	litetab15,colour9
; 
;


mdo_colour_face
	move	r8,r11
	mcall	mdo_colour
	nop
	with	rshapeptr
	add	#4
	lms	r0,[m_texturemap]
	mtest	r0
	mlbne	mcopypoly_tex_cold
	jmp	r8
	nop

mdo_colour
	move	r2,r14
	lms	r4,[m_objflags]
	from	r4
	hib
	ibt	r1,#drawshadow>>8
	and	r1
	mlbne	mdo_col_shadow_cold
	getb
	bra	mdo_colour_ng_rt
	nop

mdo_colour_ng
	move	r2,r14
	lms	r4,[m_objflags]
mdo_colour_ng_rt
	IFNE	MODE3_256X224_8BPP
	IFNE	GOURAUD_8BPP_SHADING
	move	r1,r0
	sub	r0
	sms	[m_gn_active],r0
	move	r0,r1
	ENDC
	lms	r1,[m_mode3]
	with	r1
	lob
	beq	.ng_m3_skip
	nop
	ibt	r1,#-2			; bit 0 = 0 (non-face caller: no [r2+1..3] normal)
	with	r4
	and	r1
	mlbra	mdo_colour_8bpp_ng
.ng_m3_skip
	ENDC
	add	r0

	ibt	r1,#default_c>>16
	from	r1
	romb

	lms	r1,[m_colourptr]
	to	r14
	add	r1

mdo_col_getwordagain
	mgetw	r3		; r3 = colourptr[colourbyte<<1]

	from	r3
	hib
	ibt	r1,#-64		; $c0 (bit 15 smooth/anim | bit 14 textured)
	and	r1
	mlbne	mdo_col_special_cold

	sub	r0
	sms	[m_texturemap],r0	; flat/depth/light -> m_texturemap = 0

; light sourced
	from	r3
	hib				; (r3>>8) & $3f (bits 7..6 are 0)
	ibt	r1,#62
	cmp	r1		; <62 litesrc, ==62 depth, >62 (63) fixed
	blt	mdo_colourl
	nop
	bne	mdo_colour5
	nop

; depth cued
	from	r3
	lob
	lms	r3,[m_depthsptr] ; depth cued table addr
	to	r14		; r14 = m_depthstab[colour & 255]
	add	r3
	bra	mdo_colour4
	getc			; colour

mdo_colourl
	mtest	r4		; r4 = m_objflags; bit 15 = litesrc
	bpl	mdo_colour5
	nop

	add	r0		; r0 = litesrc tab << 1
	lms	r6,[m_shadestab] ; depth cued shade table addr
	to	r14		; r14 = m_shadestab[litesrctab<<1]
	add	r6
	mgetw	r6		; get shadetab addr

	lms	r0,[m_shapebank]
	romb

	move	r14,r2

; light source

rt		equr	4
rdotprod	equr	5
rshadeptr	equr	6

	inc	rshapeptr

	mgetbi	r0		; nx*lx
	lms	rt,[m_rotlightx]
	to	rdotprod
	mult	rt

	mgetbi	r0		; +ny*ly
	lms	rt,[m_rotlighty]
	mult	rt
	to	rdotprod
	add	rdotprod

	getb			; +nz*lz
	lms	rt,[m_rotlightz]
	mult	rt
	add	rdotprod
	asr
	asr
	hib
	sex

	ibt	rt,#6		; shade >=6
	cmp	rt
	bge	lightsrc1
	nop
	ibt	r0,#6
	bra	lightsrc2
	nop
lightsrc1

	ibt	rt,#16		; shade <16
	cmp	rt
	blt	lightsrc2
	nop
	ibt	r0,#15
lightsrc2
	to	r1
	sub	#6

; get light source colour

	ibt	r0,#default_c>>16
	romb

	from	rshadeptr
	to	r14
	add	r1		; add intensity
	bra	mdo_colour4
	getc			; set light sourced colour

mdo_colour5
	from	r3
	lob
	colour

mdo_colour4
	lms	r0,[m_shapebank]
	romb

	move	r14,r2

mdo_colour_rts
	jmp	r11
	nop

mdo_col_shadow_cold
	ibt	r1,#truecolourshadow>>8
	from	r4
	hib
	and	r1
	beq	.real_shadow
	nop
	getb
	mlbra	mdo_colour_ng_rt
.real_shadow
	IFNE	MODE3_256X224_8BPP
	lms	r0,[m_mode3]
	lob
	beq	.rs_4bpp
	nop
	sub	r0
	cmode
	ibt	r0,#-16		; $F0 = solid stage-matched dark ground-tint shadow!
	colour
	sub	r0
	sms	[m_tcmodecol],r0
	sms	[m_texturemap],r0
	bra	mdo_colour4
	nop
.rs_4bpp
	ENDC
	ibt	r0,#2		; dithering on
	cmode
	mibt	r0,mshadowcolour
	colour
	sub	r0
	sms	[m_tcmodecol],r0
	sms	[m_texturemap],r0
	bra	mdo_colour4
	nop

mdo_col_special_cold
	mtest	r3
	bpl	.col_textured
	nop

	from	r3
	add	r3
	bpl	.col_animated
	nop

; smooth shaded
	miwt	r0,smoothshade
	sms	[m_texturemap],r0

	from	r3
	hib
	and	#15
	add	r0
	add	r0
	add	r0
	add	r0
	swap
	or	#8
	swap
	sms	[m_tcmodecol],r0
	bra	mdo_colour4
	nop

.col_animated
	miwt	r0,$3fff
	to	r14
	and	r3

	lms	r0,[m_colframe]
	to	r3
	getb
	dec	r3
	and	r3
	add	r0
	inc	r0
	to	r14
	add	r14
	mlbra	mdo_col_getwordagain

.col_textured
	from	r3
	hib
	ror
	ror
	ror
	ror
	ror
	ror
	bcc	.st_tcm
	sub	r0
	miwt	r0,1<<(2+8)
.st_tcm
mdo_col_tex_common
	sms	[m_tcmodecol],r0
	ibt	r0,#-1
	sms	[m_texturemap],r0
	from	r3
	lob
	umult	#3
	miwt	r1,textureaddrtab
	to	r14
	add	r1
	mgetwi	r0
	sms	[m_sprdata],r0
	getb
	sms	[m_sprbank],r0

	from	r3
	hib
	ibt	r1,#$1f
	and	r1
	add	r0
	miwt	r1,texturexytab
	to	r14
	add	r1
	mgetw	r0
	move	r14,r0
	mgetw	r1
	sms	[m_sprmask],r1
	inc	r0
	inc	r0
	sms	[m_texptr],r0

	mlbra	mdo_colour4

	IFNE	MODE3_256X224_8BPP
; Fast-path face color entry from misline (r2 = colour byte ptr in m_shapebank)
mface_col_8bpp_cold
	lms	r0,[m_mode3]
	lob
	bne	.fc8_m3
	nop
	mcall	mdo_colour_face		; 4bpp menus/title fallback
	nop
	bra	.fc8_ret_check
	nop
.fc8_m3
	lms	r4,[m_objflags]
	from	r4
	hib
	ibt	r1,#drawshadow>>8
	and	r1
	beq	.fc8_noshad
	nop
	ibt	r1,#truecolourshadow>>8
	from	r4
	hib
	and	r1
	bne	.fc8_noshad
	nop
	sub	r0
	cmode
	sms	[m_texturemap],r0
	ibt	r0,#-16		; $F0 = solid stage-matched dark ground-tint shadow!
	colour
	bra	.fc8_flat_ret
	nop
.fc8_noshad
	with	r4
	or	#1			; bit 0 = 1 (3D polygon face with valid [r2+1..3] normal!)
	getb				; r0 = colour byte
	mcall	mdo_colour_8bpp_ng
	nop
.fc8_ret_check
	lms	r0,[m_texturemap]
	mtest	r0
	beq	.fc8_flat_ret
	nop
	from	r2
	to	r14
	add	#4
	mlbra	mcopypoly_tex_cold
.fc8_flat_ret
	from	r2
	to	r14
	add	#4
	mlbra	mcopypoly

; Shared Mode 3 8bpp shader (r0 = colour byte, r2 = saved rshapeptr, r4 = m_objflags, r11 = ret)
mdo_colour_8bpp_ng
	add	r0			; colourbyte << 1
	ibt	r1,#default_c>>16
	from	r1
	romb
	lms	r1,[m_colourptr]
	to	r14
	add	r1

.c8_getword
	mgetw	r3			; r3 = colourptr[colourbyte<<1]
	from	r3
	hib
	ibt	r1,#-64			; $C0 = special (smooth / anim / textured)
	and	r1
	mlbne	.c8_special

	sub	r0
	cmode				; CMODE = $00 (zero dither, full 8-bit colour)
	sms	[m_texturemap],r0

	from	r3
	hib				; 0..61 = COLLITE, 62 = COLDEPTH, 63 = COLNORM
	ibt	r1,#62
	cmp	r1
	beq	.c8_depth
	nop
	blt	.c8_lite_go
	nop

; COLNORM / COLANIM fixed -> 256-byte dither-elimination OKLCH LUT
.c8_fixed
	ibt	r0,#col8_norm_lut>>16
	romb
	from	r3
	lob
	miwt	r1,col8_norm_lut&WM
	to	r14
	add	r1
	getc
	mlbra	mdo_colour4

.c8_lite_go
	mlbra	.c8_lite

; COLDEPTH -> continuous 32/16/14-shade Z-depth lerp + live N.L directional sun lighting!
.c8_depth
	; Keep pure-black COLDEPTH $00 unlifted by directional sun
	from	r3
	lob
	bne	.c8d_nz
	nop
	ibt	r1,#-2
	with	r4
	and	r1
.c8d_nz
	ibt	r0,#col8_depthtabs>>16
	romb
	miwt	r1,depthtabs&WM
	lms	r0,[m_depthstab]
	sub	r1			; theme * 128 (0, 128, 256, 384, 512)
	from	r3
	to	r1
	lob
	with	r1
	add	r1
	with	r1
	add	r1			; r1 = (r3.lo & $1F) * 4
	add	r1
	miwt	r1,col8_depthtabs&WM
	to	r14
	add	r1
	mgetbi	r6			; r6 = ramp_base
	mgetbi	r3			; r3 = ramp_max (31, 15, or 13)
	mgetbi	r5			; r5 = near_shade
	getb				; r0 = far_shade

	; Smooth Z-depth lerp: r5 = near + (((far - near) * (m_depth_tz >> 1)) << 1 >> 8)
	sub	r5			; signed delta = far - near (-31..+31)
	lms	r1,[m_depth_tz]
	with	r1
	lsr				; tz7 in 0..127 (non-negative for signed mult)
	mult	r1
	add	r0			; << 1 -> hib = floor(delta * tz7 / 128)
	hib
	sex
	with	r5
	add	r0

	; Add live N.L directional sun shading for real 3D polygon faces when litesrc is on
	mtest	r4			; bit 15 = litesrc
	bpl	.c8d_clamp
	nop
	from	r4
	and	#1			; bit 0 = valid 3D face normal at [r2+1..3]
	beq	.c8d_clamp
	nop

	lms	r0,[m_shapebank]
	romb
	move	r14,r2
	inc	r14
	mgetbi	r0			; nx * lx
	lms	r4,[m_rotlightx]
	to	r1
	mult	r4
	mgetbi	r0			; + ny * ly
	lms	r4,[m_rotlighty]
	mult	r4
	to	r1
	add	r1
	getb				; + nz * lz
	lms	r4,[m_rotlightz]
	mult	r4
	add	r1			; r0 = signed 16-bit dot (-16129..+16129)
	hib
	sex				; r0 = signed (-63..+63)
	asr
	asr
	asr
	asr				; r0 = signed (-4..+3)
	inc	r0			; biased +1 => (-3..+4) so front walls stay bright daylight Titanium!
	ibt	r1,#24
	from	r3
	cmp	r1			; ramp_max >= 24 (32-shade Titanium/Cobalt)?
	bge	.c8d_addsun
	nop
	asr				; 16/14-shade ramps -> signed (-2..+2)
.c8d_addsun
	with	r5
	add	r0

.c8d_clamp
	mtest	r5
	bpl	.c8d_ge0
	nop
	ibt	r5,#0
.c8d_ge0
	from	r5
	cmp	r3
	blt	.c8d_ok
	nop
	move	r5,r3
.c8d_ok
	from	r5
	add	r6
	colour
	mlbra	mdo_colour4

; COLLITE (0..11) -> full 8-bit hemisphere N.L + matte/glossy/dark LUT + Z-depth fog
.c8_lite
	mtest	r4			; r4 = m_objflags; bit 15 = litesrc
	bmi	.c8_litok
	nop
	mlbra	.c8_fixed
.c8_litok
	ibt	r1,#11
	cmp	r1
	blt	.c8_midok
	nop
	move	r0,r1
.c8_midok
	add	r0
	move	r6,r0			; r6 = mat_id * 2

	lms	r0,[m_shapebank]
	romb
	move	r14,r2
	inc	r14

	mgetbi	r0			; nx * lx
	lms	r4,[m_rotlightx]
	to	r5
	mult	r4
	mgetbi	r0			; + ny * ly
	lms	r4,[m_rotlighty]
	mult	r4
	to	r5
	add	r5
	getb				; + nz * lz
	lms	r4,[m_rotlightz]
	mult	r4
	add	r5			; r0 = signed 16-bit dot

	; Saturating << 1 -> hib ^ $80 => unsigned hemisphere idx [0..255]
	move	r4,r0
	add	r0
	bvc	.c8_dotok
	nop
	mtest	r4
	bpl	.c8_dotmax
	nop
	miwt	r0,$8000
	bra	.c8_dotok
	nop
.c8_dotmax
	miwt	r0,$7f00
.c8_dotok
	hib
	miwt	r1,$80
	xor	r1
	lob
	move	r5,r0			; r5 = unsigned ndotl idx (0..255)

	ibt	r0,#col8_mat_tab>>16
	romb
	miwt	r1,col8_mat_tab&WM
	from	r6
	to	r14
	add	r1
	mgetbi	r6			; r6 = ramp_base (e.g. $28, $20, $48, $60, $C0, $F2)
	getb				; r0 = lut_id (0..4)
	swap				; r0 = lut_id << 8
	IFNE	GOURAUD_8BPP_SHADING
	sms	[m_gn_lut],r0
	sms	[m_gn_ramp],r6
	ENDC
	add	r5
	miwt	r1,col8_luts&WM
	to	r14
	add	r1
	getb
	lob
	move	r5,r0			; r5 = shade (0..13 / 0..15 / 0..23)

	; Smooth Z-depth atmospheric fog: fog = clamp(m_bigz >> 9, 0..5)
	sub	r0
	IFNE	GOURAUD_8BPP_SHADING
	sms	[m_gn_fog],r0
	ENDC
	lms	r1,[m_bigz]
	mtest	r1
	bmi	.c8_nofog
	nop
	from	r1
	hib
	lsr
	ibt	r1,#5
	cmp	r1
	blt	.c8_fogok
	nop
	move	r0,r1
.c8_fogok
	IFNE	GOURAUD_8BPP_SHADING
	sms	[m_gn_fog],r0
	ENDC
	from	r5
	sub	r0
	bpl	.c8_shok
	nop
	sub	r0
.c8_shok
	move	r5,r0
.c8_nofog
	IFNE	GOURAUD_8BPP_SHADING
	lms	r0,[m_gn_active]
	lob
	bne	.c8_try_gouraud
	nop
	ENDC
.c8_flat_out
	from	r5
	add	r6			; ADD (not OR) supports arbitrary bases ($28, $48, $F2)!
	colour
	mlbra	mdo_colour4

	IFNE	GOURAUD_8BPP_SHADING
; Crease-aware per-vertex Gouraud shading for curved COLLITE polygons
.c8_try_gouraud
	lms	r0,[m_fnumpnts]
	ibt	r1,#3
	cmp	r1
	blt	.c8_flat_out
	nop
	ibt	r1,#17
	cmp	r1
	bge	.c8_flat_out
	nop
	sms	[m_gn_fshade],r5
	mpush	r11
	mpush	r2

	; Copy face vertex indices into m_gn_verts[0..n-1], aborting on Z-clip or if all creased
	lms	r0,[m_shapebank]
	romb
	from	r2
	to	r14
	add	#4			; r14 -> vertex indices
	lms	r12,[m_fnumpnts]
	miwt	r7,m_gn_verts
	lms	r11,[m_gn_gen]		; r11 = cur_gen (1..127)
	ibt	r8,#0			; r8 = any_smooth flag
	lms	r9,[m_objflags]
	with	r9
	add	r9			; bit 15 of r9 = onscreen flag (originally bit 14)

.c8g_scan
	mgetbi	r3			; r3 = vertex index v (0..249)
	from	r3
	stb	[r7]
	inc	r7
	; Skip Z-clip check if object is guaranteed onscreen
	mtest	r9
	bmi	.c8g_noz
	nop
	from	r3
	umult	#6
	miwt	r1,m_projpnts+4
	add	r1
	ldw	[r0]			; outcode word
	ibt	r1,#$10
	and	r1
	mlbne	.c8g_abort_flat		; Z-clipped face -> let 3D clipper handle flat polygon!
.c8g_noz
	from	r3
	add	r3
	add	r0			; v * 4
	miwt	r1,m_gn_buf
	add	r1
	ldb	[r0]
	lob
	cmp	r11			; tag == cur_gen (smooth vertex)?
	bne	.c8g_snext
	nop
	ibt	r8,#1
.c8g_snext
	dec	r12
	bne	.c8g_scan
	nop

	; If zero smooth vertices on this face (purely sharp building/box), stay flat!
	mtest	r8
	mlbeq	.c8g_abort_flat

	; Evaluate per-vertex OKLCH shade into m_intpnts[v] & track min(r8)/max(r9)
	ibt	r0,#col8_luts>>16
	romb
	lms	r12,[m_fnumpnts]
	miwt	r2,m_gn_verts
	ibt	r8,#127			; min_shade
	ibt	r9,#0			; max_shade

.c8g_vlp
	ldb	[r2]
	inc	r2
	lob
	move	r3,r0			; r3 = vertex index v
	add	r3
	add	r0			; v * 4
	miwt	r1,m_gn_buf
	to	r6
	add	r1			; r6 = &m_gn_buf[v]
	ldb	[r6]
	lob
	cmp	r11			; smooth vertex?
	beq	.c8g_smooth_v
	nop
	lms	r0,[m_gn_fshade]	; hard-crease vertex -> use crisp face shade!
	bra	.c8g_store_v
	nop

.c8g_smooth_v
	inc	r6
	ldb	[r6]			; nx
	lms	r4,[m_rotlightx]
	to	r5
	mult	r4
	inc	r6
	ldb	[r6]			; ny
	lms	r4,[m_rotlighty]
	mult	r4
	to	r5
	add	r5
	inc	r6
	ldb	[r6]			; nz
	lms	r4,[m_rotlightz]
	mult	r4
	add	r5			; r0 = signed 16-bit dot

	; Saturating << 1 -> hib ^ $80 => unsigned hemisphere idx [0..255]
	move	r4,r0
	add	r0
	bvc	.c8g_dok
	nop
	mtest	r4
	bpl	.c8g_dmax
	nop
	miwt	r0,$8000
	bra	.c8g_dok
	nop
.c8g_dmax
	miwt	r0,$7f00
.c8g_dok
	hib
	miwt	r1,$80
	xor	r1
	lob
	lms	r1,[m_gn_lut]
	add	r1
	miwt	r1,col8_luts&WM
	to	r14
	add	r1
	getb
	lob
	lms	r1,[m_gn_fog]
	sub	r1
	bpl	.c8g_store_v
	nop
	sub	r0

.c8g_store_v
	move	r4,r0			; r4 = v_shade (0..23)
	miwt	r0,m_intpnts
	add	r3
	from	r4
	stb	[r0]			; m_intpnts[v] = v_shade
	from	r4
	cmp	r8
	bge	.c8g_nmin
	nop
	move	r8,r4
.c8g_nmin
	from	r9
	cmp	r4
	bge	.c8g_nmax
	nop
	move	r9,r4
.c8g_nmax
	dec	r12
	mlbne	.c8g_vlp

	; Only invoke Gouraud rasterizer if shade actually varies across this polygon!
	from	r8
	cmp	r9
	beq	.c8g_abort_flat
	nop

	miwt	r0,smoothshade
	sms	[m_texturemap],r0
	lms	r0,[m_gn_ramp]		; high byte = $00 (CMODE=$00), low byte = ramp_base!
	sms	[m_tcmodecol],r0
	mpop	r2
	mpop	r11
	mlbra	mdo_colour4

.c8g_abort_flat
	mpop	r2
	mpop	r11
	lms	r5,[m_gn_fshade]
	lms	r6,[m_gn_ramp]
	from	r5
	add	r6
	colour
	mlbra	mdo_colour4
	ENDC

.c8_special
	mtest	r3
	bpl	.c8_textured
	nop
	from	r3
	add	r3
	bpl	.c8_anim
	nop
	miwt	r0,smoothshade
	sms	[m_texturemap],r0
	miwt	r0,$0028		; CMODE=$00, Titanium White 24-shade base $28 ($28..$3F)
	sms	[m_tcmodecol],r0
	mlbra	mdo_colour4

.c8_anim
	miwt	r0,$3fff
	to	r14
	and	r3
	lms	r0,[m_colframe]
	to	r3
	getb
	dec	r3
	and	r3
	add	r0
	inc	r0
	to	r14
	add	r14
	mlbra	.c8_getword

.c8_textured
	; Reuse vanilla .st_tcm loader with Bank 7 ($70) + Freeze-High ($08 / $0C)!
	from	r3
	hib
	ibt	r1,#$20			; bit 13 = defspr_hi
	and	r1
	beq	.c8_tlo
	nop
	miwt	r0,$0c70
	mlbra	mdo_col_tex_common
.c8_tlo
	miwt	r0,$0870
	mlbra	mdo_col_tex_common

	IFNE	GOURAUD_8BPP_SHADING
; Crease-aware vertex normal pre-pass called at mfaces entry (preserves r10 & restores r14)
mgn_build_vnorms_cold
	sub	r0
	sms	[m_gn_active],r0
	lms	r0,[m_mode3]
	lob
	mlbeq	.gn_skip
	lms	r4,[m_objflags]
	mtest	r4			; bit 15 = litesrc
	mlbpl	.gn_skip
	from	r4
	hib
	ibt	r1,#drawshadow>>8
	and	r1
	mlbne	.gn_skip

	sms	[m_gn_faceptr],r14
	lms	r0,[m_gn_gen]
	inc	r0
	ibt	r1,#$7f
	and	r1
	bne	.gn_genok
	nop
	; Self-initializing / 127-call wrap clear of m_gn_buf tag bytes
	miwt	r3,m_gn_buf
	miwt	r12,mmaxpnts
	sub	r0
	move	r13,pc
	stb	[r3]
	with	r3
	add	#4
	loop
	nop
	ibt	r0,#1
.gn_genok
	sms	[m_gn_gen],r0
	move	r11,r0			; r11 = cur_gen (1..127)

.gn_floop
	getb
	lob
	mlbmi	.gn_done
	inc	r14
	ibt	r1,#$3f
	to	r2
	and	r1			; r2 = fnumpnts
	ibt	r0,#3
	from	r2
	sub	r0
	bge	.gn_poly
	nop
	with	r14
	add	#5
	with	r14
	add	r2
	bra	.gn_floop
	nop

.gn_poly
	inc	r14			; skip vis
	inc	r14			; skip colour
	mgetbi	r0
	to	r7
	sex				; r7 = fx
	mgetbi	r0
	to	r8
	sex				; r8 = fy
	mgetbi	r0
	to	r9
	sex				; r9 = fz
	from	r7
	or	r8
	or	r9
	bne	.gn_vinit
	nop
	with	r14
	add	r2
	bra	.gn_floop
	nop

.gn_vinit
	move	r12,r2
.gn_vloop
	mgetbi	r3			; r3 = vertex index v (0..249)
	from	r3
	add	r3
	add	r0			; v * 4
	miwt	r1,m_gn_buf
	to	r6
	add	r1			; r6 = &m_gn_buf[v]
	ldb	[r6]
	lob
	cmp	r11			; tag == cur_gen (already visited & smooth)?
	beq	.gn_merge
	nop
	sub	r11
	miwt	r1,$80
	cmp	r1			; tag == cur_gen | $80 (hard crease)?
	beq	.gn_vnext
	nop
	; First visit: store cur_gen, fx, fy, fz
	from	r11
	stb	[r6]
	inc	r6
	from	r7
	stb	[r6]
	inc	r6
	from	r8
	stb	[r6]
	inc	r6
	from	r9
	stb	[r6]
	bra	.gn_vnext
	nop

.gn_merge
	; Dot(face_n, cur_n) >= $2000 (~cos 59.5 deg) -> smooth average, else hard crease!
	inc	r6
	ldb	[r6]			; nx
	to	r5
	mult	r7
	inc	r6
	ldb	[r6]			; ny
	mult	r8
	to	r5
	add	r5
	inc	r6
	ldb	[r6]			; nz
	mult	r9
	add	r5			; r0 = dot
	miwt	r1,$2000
	cmp	r1
	bge	.gn_smooth
	nop
	; Hard crease (> ~60 deg): mark tag = cur_gen | $80
	with	r6
	sub	#3
	miwt	r0,$80
	or	r11
	stb	[r6]
	bra	.gn_vnext
	nop

.gn_smooth
	; Smooth curved surface: running average (n + f) >> 1 (r6 currently at .nz!)
	ldb	[r6]
	sex
	add	r9
	asr
	stb	[r6]
	dec	r6
	ldb	[r6]
	sex
	add	r8
	asr
	stb	[r6]
	dec	r6
	ldb	[r6]
	sex
	add	r7
	asr
	stb	[r6]

.gn_vnext
	dec	r12
	bne	.gn_vloop
	nop
	mlbra	.gn_floop

.gn_done
	ibt	r0,#1
	sms	[m_gn_active],r0
	lms	r14,[m_gn_faceptr]
.gn_skip
	mlbra	mfaces_recache
	ENDC
	ENDC

	endc

;**********************************************

; hidden surface

rx1	equr	1
ry1	equr	2
rx2	equr	3
ry2	equr	7
rx3	equr	1
ry3	equr	2
routcode	equr	5
rprojptr	equr	8
rprojbuf	equr	9
rvisptr	equr	11


msh_vizis
	ifne	monscreenobj

	lms	r0,[m_objflags]
	miwt	r1,onscreen
	and	r1
	mlbne	mshon_vizis

	endc

	mgetbi	r12

	ifne	mario_stats3d

	lm	r0,[m_visis_done]
	add	r12
	sbk

	endc

	miwt	rprojbuf,m_projpnts
	miwt	rvisptr,m_vistab

	ifne	mviscache
	mcache
	endc

	move	r13,pc

	mgetbi	r0		; p1
	mult	#6		; p1*6
	add	rprojbuf
	to	rx1
	mldwi	r0		; x1
	to	ry1
	mldwi	r0		; y1
	to	routcode
	ldw	[r0]		; out1

	mgetbi	r0		; p2
	mult	#6		; p2*6
	to	rprojptr
	add	rprojbuf
	mldwi	rprojptr	; x2
	to	rx2
	sub	rx1
	mldwi	rprojptr	; y2
	to	ry2
	sub	ry1
	ldw	[rprojptr]	; out2
	to	routcode
	xor	routcode

	getb			; p3
	inc	r14			; pete 8/12/92
;	with	rshapeptr
;	add	#4		; skip nx,ny,nz
	mult	#6		; p3*6
	to	rprojptr
	add	rprojbuf
	mldwi	rprojptr	; x3
	to	rx3
	sub	rx1
	mldwi	rprojptr	; y3
	to	ry3
	sub	ry1
	ldw	[rprojptr]	; out3
	to	routcode
	xor	routcode

	move	r6,rx3
	with	ry2
	lmult
	move	rx3,r4		; y2*x3

	move	r6,rx2
	with	ry3
	lmult			; x2*y3

	with	r4
	sub	rx3
	with	ry3
	sbc	ry2		; x2*y3 - y2*x3

	from	routcode
	add	routcode
	add	r0
	add	r0
	swap
	xor	ry3		; xor bit15 with z bit 
	hib
	stb	[rvisptr]
	loop
	inc	rvisptr
	
	mshape_rts


;**********************************************

; vis, onscreen version

;msh_vizis
mshon_vizis
	mgetbi	r12

	ifne	mario_stats3d

	lm	r0,[m_visis_done]
	add	r12
	sbk

	endc

	miwt	rprojbuf,m_projpnts
	miwt	rvisptr,m_vistab

	ifne	mviscache
	mcache
	endc

	move	r13,pc

	mgetbi	r0		; p1
	umult	#6		; p1*6
	add	rprojbuf
	to	rx1
	mldbi	r0		; x1
	inc	r0
	to	ry1
	ldb	[r0]		; y1

	mgetbi	r0		; p2
	umult	#6		; p2*6
	to	rprojptr
	add	rprojbuf
	mldbi	rprojptr	; x2
	inc	rprojptr
	sub	rx1
	to	rx2
	asr
	ldb	[rprojptr]	; y2
	sub	ry1
	to	ry2
	asr

	getb			; p3
	inc	r14			; pete 8/12/92
;	with	rshapeptr
;	add	#4		; skip nx,ny,nz
	umult	#6		; p3*6
	to	rprojptr
	add	rprojbuf
	mldbi	rprojptr	; x3
	inc	rprojptr
	sub	rx1
	to	rx3
	asr
	ldb	[rprojptr]	; y3
	sub	ry1
	to	ry3
	asr

	from	rx3		; x2*y3 - y2*x3
	to	rx3
	mult	ry2
	from	rx2
	mult	ry3
	sub	rx3

	hib
	stb	[rvisptr]
	loop
	inc	rvisptr
	
	mshape_rts




;**********************************************

; hidden surface

rx1	equr	1
ry1	equr	2
rx2	equr	3
ry2	equr	7
rx3	equr	1
ry3	equr	2
routcode	equr	5
rprojptr	equr	8
rprojbuf	equr	9

mdo_vis
	ifne	1
	dec	r14
	getb
	with	r14
	add	#7
	miwt	r1,m_vistab
	add	r1
	ldb	[r0]
	jmp	r11
	swap
	endc


	ifne	0

	miwt	rprojbuf,m_projpnts
	with	rshapeptr
	add	#4

	ifne	0		; always vis
	inc	rshapeptr
	inc	rshapeptr
	mlbra	misvis
	endc


	ifne	1
	mgetbi	r0		; p1
	umult	#6		; p1*6
	add	rprojbuf
	to	rx1
	mldwi	r0		; x1
	to	ry1
	mldwi	r0		; y1
	to	routcode
	ldw	[r0]		; out1

	mgetbi	r0		; p2
	umult	#6		; p2*6
	to	rprojptr
	add	rprojbuf
	mldwi	rprojptr	; x2
	to	rx2
	sub	rx1
	mldwi	rprojptr	; y2
	to	ry2
	sub	ry1
	ldw	[rprojptr]	; out2
	to	routcode
	xor	routcode

	getb			; p3
	umult	#6		; p3*6
	to	rprojptr
	add	rprojbuf
	mldwi	rprojptr	; x3
	to	rx3
	sub	rx1
	mldwi	rprojptr	; y3
	to	ry3
	sub	ry1
	ldw	[rprojptr]	; out3
	to	routcode
	xor	routcode

	move	r6,rx3
	with	ry2
	lmult
	move	rx3,r4		; y2*x3

	move	r6,rx2
	with	ry3
	lmult			; x2*y3

	with	r4
	sub	rx3
	with	ry3
	sbc	ry2		; x2*y3 - y2*x3

	from	routcode
	add	routcode
	add	r0
	add	r0
	swap
	xor	ry3		; xor bit15 with z bit 
	mtest	r0

	jmp	r11
	nop

	endc

	endc

;**********************************************

; test code

	ifne	0
	mgetbi	r0
	lsr
	with	rvisxor		; bit15 rvisxor = bit0 r0
	ror
	miwt	r1,vistab
	add	r1
	ldb	[r0]
	swap
	xor	rvisxor



	ror
	with	rvisword
	bcc	.1
	rol
	from	rvisword
	mstwi	rvisptr
	ibt	rvisword,#1
.1
	loop
	nop

	endc

;**********************************************

	ifne	0

; vis, onscreen version

	mgetbi	r0		; p1
	umult	#6		; p1*6
	add	rprojbuf
	to	rx1
	mldbi	r0		; x1
	inc	r0
	to	ry1
	ldb	[r0]		; y1

	mgetbi	r0		; p2
	umult	#6		; p2*6
	to	rprojptr
	add	rprojbuf
	mldbi	rprojptr	; x2
	inc	rprojptr
	to	rx2
	sub	rx1
	ldb	[rprojptr]	; y2
	to	ry2
	sub	ry1

	getb			; p3
	umult	#6		; p3*6
	to	rprojptr
	add	rprojbuf
	mldbi	rprojptr	; x3
	inc	rprojptr
	to	rx3
	sub	rx1
	ldb	[rprojptr]	; y3
	to	ry3
	sub	ry1

	with	rx3		; x2*y3 - y2*x3
	mult	ry2
	from	rx2
	mult	ry3
	sub	rx3

	endc

;**********************************************

	ifne	0

; light source

rdotprod	equr	2
rshadeptr	equr	3
rt		equr	4

	inc	rshapeptr

	miwt	rt,shadestab
;	ibt	r0,#0		; force shades of grey
	add	r0
	to	rshadeptr
	add	rt

	mgetbi	r0		; nx*lx
	lms	rt,[m_rotlightx]
	to	rdotprod
	mult	rt

	mgetbi	r0		; +ny*ly
	lms	rt,[m_rotlighty]
	mult	rt
	to	rdotprod
	add	rdotprod

	getb			; +nz*lz
	lms	rt,[m_rotlightz]
	mult	rt
	add	rdotprod
	asr
	asr
	hib
	sex

	ibt	rt,#6		; shade >=6
	cmp	rt
	bge	lightsrc1
	nop
	ibt	r0,#6
	bra	lightsrc2
	nop
lightsrc1

	ibt	rt,#16		; shade <16
	cmp	rt
	blt	lightsrc2
	nop
	ibt	r0,#15
lightsrc2

	to	r1	  	; r1 = shade
	sub	#6

; get light source colour

	ibt	r0,#2	;8		; dithering on
	cmode

	move	rt,rshapeptr	; save shapeptr
	move	r14,rshadeptr
	mgetw	r0		; get shadetab addr

	to	r14
	add	r1		; add shade
	getc			; get light sourced colour

	move	rshapeptr,rt	; restore shapeptr
	with	rshapeptr
	sub	#3

	endc


;**********************************************


; slow project pnt


rx	equr	1
ry	equr	2
rz	equr	3
routcode	equr	5


mprojectstart

	ifne	1

rrotptr	equr	7
rprojptr	equr	8
rbigx	equr	9
rbigy	equr	9
rbigz	equr	9
rnumpnts	equr	9

; Project 3D-clipped poly/line vertices inside the mprojectpnt_nc cache block.
; Called from mclippoly3d (m_clippolybuf -> m_polybuf, count in [m_cnt]).
mprojectpoly
	mcache
	lms	r0,[m_cnt]
	move	rnumpnts,r0

	sub	r0
	sms	[m_or_of_outcodes],r0

	IFNE	WIDE_256
	IFNE	ZOOM_FOCAL_SCALE
	lms	r0,[m_ztabbank]
	ELSEIF
	ibt	r0,#ztab>>16
	ENDC
	ELSEIF
	ibt	r0,#ztab>>16
	ENDC
	romb

	miwt	rrotptr,m_clippolybuf
	miwt	rprojptr,m_polybuf

.pp_loop
	to	rx
	mldwi	rrotptr		; x
	to	ry
	mldwi	rrotptr		; y
	to	rz
	mldwi	rrotptr		; z

	IFNE	WIDE_256
	IFNE	ZOOM_FOCAL_SCALE
	mtest	rz
	bmi	.pp_slow
	nop
	miwt	r4,ZOOM_FOCAL
	from	rz
	sub	r4
	bcc	.pp_slow
	nop
	miwt	r4,maxztab
	cmp	r4
	bcs	.pp_slow
	nop
	ELSEIF
	from	rz
	hib
	beq	.pp_slow	; rz < 256 -> slow
	nop
	ibt	r4,#maxztab>>8
	cmp	r4
	bcs	.pp_slow	; rz >= maxztab or rz < 0 -> slow
	nop
	ENDC
	ELSEIF
	from	rz
	hib
	beq	.pp_slow	; rz < 256 -> slow
	nop
	ibt	r4,#maxztab>>8
	cmp	r4
	bcs	.pp_slow	; rz >= maxztab or rz < 0 -> slow
	nop
	ENDC

	from	rx
	add	rx
	bvs	.pp_slow
	nop
	from	ry
	add	ry
	bvs	.pp_slow
	nop

.pp_ztab
	with	rz
	bic	#1
	miwt	r0,ztab
	to	r14
	add	rz
	ibt	routcode,#0
	to	r6
	getb
	inc	r14
	with	r6
	getbh

	from	rx
	fmult
	rol
	move	rx,r0

	from	ry
	fmult
	rol
	move	ry,r0

	mcall	mdo_outcode_nc
	nop

.pp_store
	from	rx
	mstwi	rprojptr	; x
	from	ry
	mstwi	rprojptr	; y

	lms	rz,[m_or_of_outcodes]
	or	rz
	sbk

	dec	rnumpnts
	bne	.pp_loop
	nop

	lms	r0,[m_shapebank]
	romb

	lms	r0,[m_or_of_outcodes]
	move	routcode,r0
	miwt	r1,$0f00
	and	r1
	cmp	r1
	bne	.pp_ret
	sub	r0

	lms	r0,[m_cnt]
.pp_ret
	mpop	pc
	nop

.pp_slow
	mcall	mprojectpnt_nc
	nop
	bra	.pp_store
	nop


; Project 3D point (rx, ry, rz) into screen (rx, ry) and outcode (routcode).
; Factored across all 8 octants using routcode[3:0] = [z<0, neg_y, neg_x, swap].
mprojectpnt
	mcache
mprojectpnt_nc
	mpush	r11

	mtest	rz
	bmi	.zn
	nop
.zp
	bne	.zgt0
	nop
	inc	rz
.zgt0
	ibt	routcode,#0
	bra	.chkx
	nop
.zn
	mneg	rz
	ibt	routcode,#$0E
.chkx
	mtest	rx
	bpl	.chky
	nop
	mneg	rx
	with	routcode
	xor	#2
.chky
	mtest	ry
	bpl	.cmp
	nop
	mneg	ry
	with	routcode
	xor	#4
.cmp
	from	rx
	sub	ry
	bcs	.noexg
	nop
	mexg	rx,ry,r0
	inc	routcode
.noexg
	mcall	mdo_project
	nop

	with	routcode
	lsr
	bcc	.noswap
	nop
	mexg	rx,ry,r0
.noswap
	with	routcode
	lsr
	bcc	.nonegx
	nop
	mneg	rx
.nonegx
	with	routcode
	lsr
	bcc	.nonegy
	nop
	mneg	ry
.nonegy
	with	routcode
	mult	#4

	endc



	ifne	0

; bugged faster version

mprojectzn
	with	rz
	not
	ibt	routcode,#$10/4
	mtest	rx
	bmi	.zn_xn
	inc	rz
.zn_xp
	mtest	ry
	bmi	.zn_xp_yn
	nop
.zn_xp_yp
	from	rx
	sub	ry
	bcc	.zn_xp_yp_yx
	nop
.zn_xp_yp_xy
	mcall	mdo_project
	nop
	miwt	pc,mdo_outcode_nynx
	with	ry

.zn_xp_yp_yx
	mcall	mdo_projectexg
	nop
	mexg	rx,ry,r0
	miwt	pc,mdo_outcode_nynx
	with	ry

.zn_xp_yn
	mneg	ry		; can't optimise this
	from	rx
	sub	ry		; as used here
	bcc	.zn_xp_yn_yx
	nop
.zn_xp_yn_xy
	mcall	mdo_project
	nop
	miwt	pc,mdo_outcode_nx
	with	rx

.zn_xp_yn_yx
	mcall	mdo_projectexg
	nop
	mexg	rx,ry,r0
	miwt	pc,mdo_outcode_nx
	with	rx


.zn_xn
	with	rx
	not
	mtest	ry
	bmi	.zn_xn_yn
	inc	rx
.zn_xn_yp
	from	rx
	sub	ry
	bcc	.zn_xn_yp_yx
	nop
.zn_xn_yp_xy
	mcall	mdo_project
	nop
	with	ry
	not
	miwt	pc,mdo_outcode
	inc	ry

.zn_xn_yp_yx
	mcall	mdo_projectexg
	nop
	mexg	rx,ry,r0
	with	ry
	not
	miwt	pc,mdo_outcode
	inc	ry

.zn_xn_yn
	mneg	ry		; can't optimise this
	from	rx
	sub	ry		; as used here
	bcc	.zn_xn_yn_yx
	nop
.zn_xn_yn_xy
	mcall	mdo_project
	nop
	miwt	pc,mdo_outcode
	nop

.zn_xn_yn_yx
	mcall	mdo_projectexg
	nop
	mexg	rx,ry,r0
	miwt	pc,mdo_outcode
	nop




mprojectpnt
	mpush	r11

	mtest	rz
	mlbmi	mprojectzn
.zp
	bne	.zgt0
	nop
	inc	rz
.zgt0
;	ibt	routcode,#0
	mtest	rx
	with	routcode
	bmi	.zp_xn
;	nop
	sub	routcode
.zp_xp
	mtest	ry
	bmi	.zp_xp_yn
	nop
.zp_xp_yp
	from	rx
	sub	ry
	bcc	.zp_xp_yp_yx
	nop
.zp_xp_yp_xy
	mcall	mdo_project
	nop
	miwt	pc,mdo_outcode
	nop

.zp_xp_yp_yx
	mcall	mdo_projectexg
	nop
	mexg	rx,ry,r0
	miwt	pc,mdo_outcode
	nop

.zp_xp_yn
	mneg	ry		; can't optimise this
	from	rx
	sub	ry		; as used here
	bcc	.zp_xp_yn_yx
	nop
.zp_xp_yn_xy
	mcall	mdo_project
	nop
	with	ry
	not
	miwt	pc,mdo_outcode
	inc	ry

.zp_xp_yn_yx
	mcall	mdo_projectexg
	nop
	mexg	rx,ry,r0
	with	ry
	not
	miwt	pc,mdo_outcode
	inc	ry


.zp_xn
	with	rx
	not
	mtest	ry
	bmi	.zp_xn_yn
	inc	rx
.zp_xn_yp
	from	rx
	sub	ry
	bcc	.zp_xn_yp_yx
	nop
.zp_xn_yp_xy
	mcall	mdo_project
	nop
	bra	mdo_outcode_nx
	with	rx

.zp_xn_yp_yx
	mcall	mdo_projectexg
	nop
	mexg	rx,ry,r0
	bra	mdo_outcode_nx
	with	rx

.zp_xn_yn
	mneg	ry		; can't optimise this
	from	rx
	sub	ry		; as used here
	bcc	.zp_xn_yn_yx
	nop
.zp_xn_yn_xy
	mcall	mdo_project
	nop
	bra	mdo_outcode_nynx
	with	ry

.zp_xn_yn_yx
	mcall	mdo_projectexg
	nop
	mexg	rx,ry,r0
	with	ry


mdo_outcode_nynx
	not
	inc	ry
	with	rx

mdo_outcode_nx
	not
	inc	rx

	endc





; outcode point x,y,z
;
; z is z < 0
; r is x >= xright
; l is x <  xleft
; b is y >= ybot
; t is y <  ytop
;
; outcodebyte = 000zrlbt
;
; outcode = ((outcodebyte XOR 31) << 8) + outcodebyte
;

mdo_outcode

	IFNE	UNIFIED_BUILD
	lms	r0,[m_widescreen]
	lob
	beq	.moc_nows
	nop
	mws_scale_reg	rx
.moc_nows
	ENDC
	IFNE	HIRES_512X384
	lms	r0,[m_hires]
	lob
	beq	.moc_noh5
	nop
	with	rx
	add	rx			; 2x X for Z-clipped vertices!
.moc_noh5
	ENDC
	lms	r0,[m_vanishx]		; x += vanishx
	with	rx
	add	r0

	IFNE	HALF_RES_30FPS
	lms	r0,[m_halfres]
	lob
	beq	.mdo_nohr_y
	nop
	with	ry
	asr
.mdo_nohr_y
	ENDC
	lms	r0,[m_vanishy]	    	; y += vanishy
	with	ry
	add	r0

	lms	r0,[m_xleft]		; if x < xleft then outcode += 1 
	sub	rx
	bge	mdo_outcodeleft
	nop

	lms	r0,[m_xright]		; if x >= xright then outcode += 2
	sub	rx
	bge	mdo_outcodex
	nop
	inc	routcode
mdo_outcodeleft
	inc	routcode
mdo_outcodex

	with	routcode		; shift outcode left 2 bits
	mult	#4

	lms	r0,[m_ytop]		; if y < ytop then outcode += 1
	sub	ry
	bge	mdo_outcodetop
	nop

	lms	r0,[m_ybot]		; if y >= ybot then outcode += 2
	sub	ry
	bge	mdo_outcodey
	nop
	inc	routcode
mdo_outcodetop
	inc	routcode
mdo_outcodey

	ibt	r0,#31			; set high byte of outcode
	xor	routcode		; to low byte of outcode XOR 31
	swap
	or	routcode

	mpop	pc
	nop

mdo_outcode_nc
	mpush	r11
	bra	mdo_outcode
	nop


; Project point x,y,z
; All unsigned and x>=y
;
; In:	r1 = x
;	r2 = y
;	r3 = z
;
; Out:	r1 = projected x
;	r2 = projected y
;
; Uses: r0,r4,r6


mdo_projectexg
	mexg	rx,ry,r0

mdo_project
	mpush	r11

	mtest	rz
	bmi	.x_16		; edge case rz == $8000 -> use halving mpdivu3216
	nop

	from	rx
	cmp	rz		; if rx < rz (and rz <= $7fff) -> 8-bit divide for x AND y
	bcc	.both_u8
	nop

.x_16
	from	rx
	lob
	to	r4
	swap	  		; r4 = (x * 256).lo
	from	rx
	hib			; r0 = (x * 256).hi

	cmp	rz	 	; if r0 >= rz then .overflow
	IFNE	WIDE_256
	bcc	.no_ovf_x16
	nop
	miwt	pc,.overflow
.no_ovf_x16
	ELSEIF
	bcs	.overflow
	nop
	ENDC

	move	r6,rz
	mcall	mpdivu3216	; r4 = rx * 256 / rz
	nop

	miwt	r0,16383	; if r4 >= 16384 then .check
	sub	r4
	bcc	.check
	nop

	move	rx,r4

	mtest	ry
	beq	.ry_zero
	nop

	mtest	rz
	bmi	.y_16
	nop
	from	ry
	cmp	rz		; if ry < rz (and rz <= $7fff) -> 8-bit divide for y (r6 == rz)
	bcc	.y_u8
	nop

.y_16
	from	ry
	lob
	to	r4
	swap	  		; r4 = (y * 256).lo
	from	ry
	hib			; r0 = (y * 256).hi

	move	r6,rz
	mcall	mpdivu3216	; ry = ry * 256 / rz
	nop
	bra	.y_done
	nop

.both_u8
	move	r0,rx
	ibt	r4,#0
	ibt	r12,#8
	move	r6,rz
	mcall	mpdivu8		; 8 iterations: rx * 256 / rz
	nop
	move	rx,r4

	mtest	ry
	beq	.ry_zero
	nop
.y_u8
	move	r0,ry
	ibt	r4,#0
	ibt	r12,#8
	mcall	mpdivu8		; 8 iterations: ry * 256 / rz (r6 == rz)
	nop
.y_done
	move	ry,r4
.ry_zero
	IFNE	WIDE_256
	IFNE	ZOOM_FOCAL_SCALE
	IFNE	UNIFIED_BUILD
	lms	r0,[m_fullres]
	lob
	bne	.mdp_dozoom
	nop
	lms	r0,[m_hrwide]
	lob
	beq	.mdp_nozoom
	nop
.mdp_dozoom
	ELSEIF
	IFNE	HALF_RES_WIDE
	lms	r0,[m_halfres]
	ELSEIF
	IFNE	MODE3_256X224_8BPP
	lms	r0,[m_mode3]
	ELSEIF
	lms	r0,[m_fullres]
	ENDC
	ENDC
	lob
	beq	.mdp_nozoom
	nop
	ENDC
	miwt	r6,ZOOM_EXTRA_Q16	; val * (1 + (ZOOM_FOCAL-256)/256) = val * ZOOM_FOCAL/256
	from	rx
	fmult
	with	rx
	add	r0
	miwt	r0,16383
	cmp	rx
	bpl	.mdp_rxok
	nop
	move	rx,r0
.mdp_rxok
	from	ry
	fmult
	with	ry
	add	r0
	miwt	r0,16383
	cmp	ry
	bpl	.mdp_nozoom
	nop
	move	ry,r0
.mdp_nozoom
	ENDC
	ENDC
	mpop	pc
	nop


.check
	move	rx,r4		; rx>16383

	from	ry
	lob
	to	r4
	swap	  		; r4 = (y * 256).lo
	from	ry
	hib			; r0 = (y * 256).hi

	move	r6,rz
	mcall	mpdivu3216
	nop
	move	ry,r4		; ry = ry * 256 / rz

.overflow
	ibt	r4,#0		; r0:r4 = ry * 16383
	from	ry
	lsr
	with	r4
	ror
	lsr
	with	r4
	ror
	with	r4
	sub	ry
	ibt	r6,#0
	sbc	r6

	move	r6,rx		; ry = ry * 16383 / rx
	mcall	mpdivu3216
	nop
	move	ry,r4
	miwt	rx,16383	; rx = 16383		      	

	mpop	pc
	nop




;************************************************


; Approx. unsigned 32 bit by 16 bit divide
; with 16 bit quotient
;
; In:	r0 = dividend.h (guaranteed < $8000 at all callers)
;	r4 = dividend.l
;	r6 = divisor
; Out:	r0 = remainder
;	r4 = quotient
;	r6 = divisor
; Uses:	r12,r13
; Cycles:	145-166
; Bytes:	34

mpdivu3216  			; NB this is not accurate!
	mtest	rdivisor
	bpl	mpdivu3115	; if divisor <= $7fff
	nop
mpdivu3216m	  		; then halve divisor and dividend
	with	rdivisor
	lsr
	lsr
	with	rdividendlo
	ror


;************************************************

; Unsigned 31 bit by 15 bit divide
; with 16 bit quotient and 15 bit remainder
;
; In:	r0 = dividend.h
;	r4 = dividend.l
;	r6 = divisor
; Out:	r0 = remainder
;	r4 = quotient
;	r6 = divisor
; Uses:	r12,r13
; Cycles:	137-153
; Bytes:	24


mpdivu3115
	ibt	r12,#16		; 2
mpdivu8
	with	rdividendlo	; 1	asl32	r0,rdividendlo 
	add	rdividendlo	; 1
	rol			; 1
	move	r13,pc		; 2 = 7

mpdivu3115loop
	sub	rdivisor	; 1
	bcc	mpdivu3115cc	; 2
	nop			; 1
	with	rdividendlo	; 1
	rol		        ; 1
	loop		        ; 1
	rol			; 1 = 8

	jmp	r11		; 1
	lsr			; 1

mpdivu3115cc
	add	rdivisor	; 1
	with	rdividendlo	; 1
	add	rdividendlo	; 1
	loop			; 1
	rol			; 1 = 9

	jmp	r11
	lsr


; Kept outside mprojectpoly's 512B cache window:
mprojectpntlist
	mcache
	mpush	r11

	sms	[m_cnt],r0
	sub	r0
	sms	[m_or_of_outcodes],r0
.projloop
	mldwi	rrotptr	; x
	lms	rbigx,[m_bigx]
	to	rx
	add	rbigx

	mldwi	rrotptr	; y
	lms	rbigy,[m_bigy]
	to	ry
	add	rbigy

	mldwi	rrotptr	; z
	lms	rbigz,[m_bigz]
	to	rz
	add	rbigz

	mcall	mprojectpnt_nc
	nop

	from	rx
	mstwi	rprojptr	; x
	from	ry
	mstwi	rprojptr	; y
	mstwi	rprojptr	; outcode

	lms	rz,[m_or_of_outcodes]
	or	rz
	sbk

	lms	r0,[m_cnt]
	dec	r0
	bne	.projloop
	sbk

	mpop	pc
	nop


;************************************************

;************************************************

	ifne	0

rmatx	equr	1
rmaty	equr	2
rmatz	equr	3
rcosx	equr	4
rsinx	equr	5
rcosy	equr	6
rsiny	equr	7
rcosz	equr	8
rmatptr	equr	9
rsinz	equr	3
rt1	equr	1
rt2	equr	2
rt3	equr	12
rt4	equr	13

; t1= cz*sy 		 yz
; t2= cz*cy 		 yz
; t3= sz*sy		 yz
; t4= sz*cy		 yz
; m11= t3*sx + t2	xyz
; m12= t1*sx - t4	xyz
;>m13= cx*sy		xy
; m21= cx*sz		x z
; m22= cx*cz		x z
;>m23= -sx		x
; m31= t4*sx - t1	xyz
; m32= t2*sx + t3	xyz
;>m33= cx*cy		xy


mcrotmatzxy8
;	?mcrotmatzxy8-mdo_outcode
;	?mcrotmatzxy8-mprojectstart

;	mpush	r11
;	sms	[m_sp],rsp

	miwt	rt1,costab
	from	rt1
	to	r14
	add	rmatx
	to	rcosx
	getb

	from	rt1
	to	r14
	add	rmaty
	to	rcosy
	getb

	from	rt1
	to	r14
	add	rmatz
	to	rcosz
	getb

	miwt	rt1,sintab
	from	rt1
	to	r14
	add	rmatx
	to	rsinx
	getb

	from	rt1
	to	r14
	add	rmaty
	to	rsiny
	getb

	from	rt1
	to	r14
	add	rmatz
	to	rsinz
	getb

; calc temps
; t1= cz*sy 		 yz
; t2= cz*cy 		 yz
; t3= sz*sy		 yz
; t4= sz*cy		 yz

	from	rcosz
	mult	rsiny
	to	rt1
	add	r0

	from	rcosz
	mult	rcosy
	to	rt2
	add	r0

	from	rsinz
	mult	rsiny
	to	rt3
	add	r0

	from	rsinz
	mult	rcosy
	to	rt4
	add	r0

; m11= t3*sx + t2	xyz
; m12= t1*sx - t4	xyz
;>m13= cx*sy		xy

	from	rt3
	hib
	mult	rsinx
	add	r0
	add	rt2
	hib
	mstbi	rmatptr	; mat11

	from	rt1
	hib
	mult	rsinx
	add	r0
	sub	rt4
	hib
	mstbi	rmatptr	; mat12

	from	rsiny
	mult	rcosx
	add	r0
	hib
	mstbi	rmatptr	; mat13

; m21= cx*sz		x z
; m22= cx*cz		x z
;>m23= -sx		x

	from	rcosx
	mult	rsinz
	add	r0
	hib
	mstbi	rmatptr	; mat21

	from	rcosx
	mult	rcosz
	add	r0
	hib
	mstbi	rmatptr	; mat22

	from	rsinx
	not
	inc	r0
	mstbi	rmatptr	; mat23

; m31= t4*sx - t1	xyz
; m32= t2*sx + t3	xyz
;>m33= cx*cy		xy

	from	rt4
	hib
	mult	rsinx
	add	r0
	sub	rt1
	hib
	mstbi	rmatptr	; mat31

	from	rt2
	hib
	mult	rsinx
	add	r0
	add	rt3
	hib
	mstbi	rmatptr	; mat32

	from	rcosy
	mult	rcosx
	add	r0
	hib
	stb	[rmatptr]	; mat33

;	lms	rsp,[m_sp]
;	mpop	pc

	jmp	r11
	nop



;************************************************

; transpose matrix

mtransmat8
	miwt	r2,m_rmat1211+1
	miwt	r3,m_rmat2113+1
	ldb	[r3]
	to	r1
	ldb	[r2]
	from	r1
	stb	[r3]
	stb	[r2]

	miwt	r2,m_rmat2113
	miwt	r3,m_rmat3231
	ldb	[r3]
	to	r1
	ldb	[r2]
	from	r1
	stb	[r3]
	stb	[r2]

	miwt	r2,m_rmat2322+1
	miwt	r3,m_rmat3231+1
	ldb	[r3]
	to	r1
	ldb	[r2]
	from	r1
	stb	[r3]
	stb	[r2]

	jmp	r11
	nop

	endc



; transpose matrix

;11
;12 21
;13 31
;21
;22
;23 32
;31
;32
;33

;+2  2 l1,12
;+2  4 l2,13
;+2  6 l3,21 s1,12
;-4  2 s3,21
;+8 10 l1

; Create transposed 16-bit ZXY rotation matrix directly from 8-bit shifted angles
; in:	m_rotx,m_roty,m_rotz ((-angle8) << 8, low byte == 0), r9 = dest matrix ptr
mcrotmatzxy8_trans
	mpush	r11
	sub	r0
	ramb
	romb				; sintab16 is in bank 0
	miwt	r6,sintab16
	miwt	r2,$4000

	lms	r1,[m_rotx]
	from	r1
	hib
	add	r0
	to	r14
	add	r6
	mgetw	r12			; r12 = sx
	from	r1
	add	r2
	hib
	add	r0
	to	r14
	add	r6
	mgetw	r8			; r8 = cx

	lms	r1,[m_roty]
	from	r1
	hib
	add	r0
	to	r14
	add	r6
	mgetw	r4			; r4 = sy
	from	r1
	add	r2
	hib
	add	r0
	to	r14
	add	r6
	mgetw	r3			; r3 = cy

	lms	r1,[m_rotz]
	from	r1
	hib
	add	r0
	to	r14
	add	r6
	mgetw	r7			; r7 = sz
	from	r1
	add	r2
	hib
	add	r0
	to	r14
	add	r6
	mgetw	r5			; r5 = cz

	; temps: r1=t1=cz*sy, r2=t2=cz*cy, r13=t3=sz*sy, r11=t4=sz*cy (r10=rsp preserved!)
	move	r6,r5
	from	r4
	fmult
	to	r1
	rol
	from	r3
	fmult
	to	r2
	rol

	move	r6,r7
	from	r4
	fmult
	to	r13
	rol
	from	r3
	fmult
	to	r11
	rol

	; Write directly in transposed column-major order: m11,m21,m31,m12,m22,m32,m13,m23,m33
	move	r6,r12			; sx
	from	r13
	fmult
	rol
	add	r2
	mstwi	r9			; m11 = t3*sx + t2

	move	r6,r8			; cx
	from	r7
	fmult
	rol
	mstwi	r9			; m21 = cx*sz

	move	r6,r12			; sx
	from	r11
	fmult
	rol
	sub	r1
	mstwi	r9			; m31 = t4*sx - t1

	from	r1
	fmult
	rol
	sub	r11
	mstwi	r9			; m12 = t1*sx - t4

	move	r6,r8			; cx
	from	r5
	fmult
	rol
	mstwi	r9			; m22 = cx*cz

	move	r6,r12			; sx
	from	r2
	fmult
	rol
	add	r13
	mstwi	r9			; m32 = t2*sx + t3

	move	r6,r8			; cx
	from	r4
	fmult
	rol
	mstwi	r9			; m13 = cx*sy

	from	r12
	not
	inc	r0
	mstwi	r9			; m23 = -sx

	from	r3
	fmult
	rol
	stw	[r9]			; m33 = cx*cy

	mpop	pc
	nop

;****************************************************

rx	equr	1
ry	equr	2
rz	equr	3

mrmatmult16
	lms	r4,[m_wmat11]
	lms	r7,[m_wmat21]
	miwt	r8,m_rmat11
	ibt	r12,#3
	mcache
	move	r13,pc

	to	rx
	mldwi	r8
	to	ry
	mldwi	r8
	to	rz
	mldwi	r8

	move	r6,r4
	from	rx
	fmult
	to	r5
	rol
	move	r6,r7
	from	ry
	fmult
	rol
	with	r5
	add	r0
	lms	r6,[m_wmat31]
	from	rz
	fmult
	rol
	add	r5
	mstwi	r9

	mdotprod16mq	m_wmat12,m_wmat22,m_wmat32
	mstwi	r9

	mdotprod16mq	m_wmat13,m_wmat23,m_wmat33
	mstwi	r9

	loop
	nop

	jmp	r11
	nop


;****************************************************


	ifne	1

; Y rotate 16 bit x,z pos by 8 bit angle
;
; In:	rx = x pos
;	rz = z pos
;	ryrot = y rot angle
;
; Out:	rx = y rotated x pos
;	rz = y rotated x pos
;
; Dead: r0-r9

rx	equr	1
ryrot	equr	2
rt	equr	2
rz	equr	3
rcosy	equr	5
rprodlo	equr 7
rprodhi	equr 8
rsiny	equr	9

mrotpnty
	mpush	r11
	
	miwt	r0,costab
	to	r14
	add	ryrot
	getb
	to	rcosy
	swap

	miwt	r0,sintab
	to	r14
	add	ryrot
	getb
	to	rsiny
	swap

	move	r6,rx
	from	rsiny
	to	rprodhi
	lmult
	move	rprodlo,r4

	move	r6,rz
	from	rcosy
	lmult
	with	rprodlo
	add	r4
	adc	rprodhi
	to	rt
	asr

	move	r6,rz
	from	rsiny
	to	rprodhi
	lmult
	move	rprodlo,r4

	move	r6,rx
	from	rcosy
	lmult
	with	rprodlo
	sub	r4
	sbc	rprodhi
	to	rz
	asr

	move	rx,rt

	mpop	pc
	nop
;	jmp	r11
;	nop
	
	endc






	ifne	0

; create y rot matrix

mcrotmaty
	lms	r0,[m_roty]
	to	rmaty
	lob
	
	miwt	rmat1211,$0000
	miwt	rmat2113,$0000
	miwt	rmat2322,$007f
	miwt	rmat3231,$0000
	miwt	rmat0033,$0000

	miwt	r0,costab
	to	r14
	add	rmaty
	getb
	move	rmat0033,r0
	move	rmat1211,r0

	miwt	r0,sintab
	to	r14
	add	rmaty
	getb
	move	rmat2113,r0
	not
	inc	r0
	lob
	move	rmat3231,r0

	endc


	ifne	0

; create xy rot matrix

rcosx	equr	4
rsinx	equr	5
rcosy	equr	6
rsiny	equr	7
rmatptr	equr	10

	miwt	rmatptr,m_rmat1211

mcrotmatxy
	lms	r0,[m_rotx]
	not
	inc	r0
	to	rmatx
	lob

	lms	r0,[m_roty]
	not
	inc	r0
	to	rmaty
	lob

	miwt	r3,costab
	from	r3
	to	r14
	add	rmatx
	to	rcosx
	getb

	from	r3
	to	r14
	add	rmaty
	to	rcosy
	getb

	miwt	r3,sintab
	from	r3
	to	r14
	add	rmatx
	to	rsinx
	getb

	from	r3
	to	r14
	add	rmaty
	to	rsiny
	getb


	from	rcosy
	stb	[rmatptr]	; mat11
	inc	rmatptr

	from	rsiny
	mult	rsinx
	add	r0
	hib
	stb	[rmatptr]	; mat12
	inc	rmatptr

	from	rsiny
	mult	rcosx
	add	r0
	hib
	stb	[rmatptr]	; mat13
	inc	rmatptr

	ibt	r0,#0
	stb	[rmatptr]	; mat21
	inc	rmatptr

	from	rcosx
	stb	[rmatptr]	; mat22
	inc	rmatptr

	from	rsinx
	not
	inc	r0
	stb	[rmatptr]	; mat23
	inc	rmatptr

	from	rsiny
	not
	inc	r0
	stb	[rmatptr]	; mat31
	inc	rmatptr

	from	rcosy
	mult	rsinx
	add	r0
	hib
	stb	[rmatptr]	; mat32
	inc	rmatptr

	from	rcosy
	mult	rcosx
	add	r0
	hib
	stb	[rmatptr]	; mat33

	endc

	IFNE	HIRES_512X384
; Mode 5 512x384 dedicated 2x-X & +-0.5px interlaced-Y projection loop
; Placed outside projectpnts 512B cache with explicit equr bindings matching projectpnts!
h5_rx		equr	1
h5_ry		equr	2
h5_bigx		equr	3
h5_oc		equr	4
h5_max		equr	5
h5_rz		equr	6
h5_rotptr	equr	7
h5_projptr	equr	8
h5_bigz		equr	9
h5_bigy		equr	11

outprojploop_h5
	mcache
.oph5_lp
	move	r13,pc
	mldwi	h5_rotptr
	to	h5_rx
	add	h5_bigx
	mldwi	h5_rotptr
	to	h5_ry
	add	h5_bigy
	mldwi	h5_rotptr
	to	h5_rz
	add	h5_bigz

	ibt	h5_oc,#0
	miwt	r0,maxztab
	sub	h5_rz
	bpl	.oph5_z1
	nop
	miwt	h5_rz,maxztab-1
.oph5_z1
	miwt	r0,256
	sub	h5_rz
	bpl	.oph5_znear
	nop

.oph5_znear1
	with	h5_rz
	bic	#1
	miwt	r0,ztab
	to	r14
	add	h5_rz
	lms	r5,[m_vanishx]		; 256 (Pass A) or 0 (Pass B)
	to	h5_rz			; r6 = 32768/z
	getb
	inc	r14
	with	h5_rz
	getbh

	sms	[m_h5_oc],h5_oc		; preserve h5_oc (r4) across lmult!
	from	h5_rx
	lmult				; (r0:r4) = rx * (32768/z)
	with	r4
	add	r4
	rol				; >> 15
	with	r4
	add	r4
	rol				; >> 14 = EXACT 512px 2x X!
	add	r5			; + vanishx (256 or 0)
	move	h5_rx,r0
	mstwi	h5_projptr

	from	h5_ry
	lmult				; (r0:r4) = ry * (32768/z)
	lms	h5_ry,[m_hires_yadd]	; $4000 Even (floor(y+0.5)), $0000 Odd (floor(y))
	with	r4
	add	h5_ry
	db	$3f,$50			; adc #0 -> propagate carry into r0!
	with	r4
	add	r4
	rol				; ((ry * 32768/z) + yadd) >> 15!
	lms	h5_ry,[m_vanishy]
	add	h5_ry
	move	h5_ry,r0
	mstwi	h5_projptr
	lms	h5_oc,[m_h5_oc]

	moves	r0,h5_rx
	bmi	.oph5_x2
	nop
	lms	h5_max,[m_xright]
	sub	h5_max
	bmi	.oph5_x3
	nop
	inc	h5_oc
.oph5_x2
	inc	h5_oc
.oph5_x3
	with	h5_oc
	mult	#4

	moves	r0,h5_ry
	bmi	.oph5_y4
	nop
	lms	h5_max,[m_ybot]
	sub	h5_max
	bmi	.oph5_y5
	nop
	inc	h5_oc
.oph5_y4
	inc	h5_oc
.oph5_y5
	ibt	r0,#31
	xor	h5_oc
	swap
	or	h5_oc
	stw	[h5_projptr]
	inc	h5_projptr
	to	r10
	or	r10
	loop
	inc	h5_projptr
	mlbra	mproj_done

.oph5_znear
	moves	r0,h5_rz
	bpl	.oph5_zn1
	nop
	ibt	h5_oc,#$10/4
	mneg	h5_rx
	mneg	h5_ry
	mneg	h5_rz
.oph5_zn1
	from	h5_rz
	add	h5_rz
	add	r0
	add	r0
	to	h5_rz
	add	r0
	moves	h5_rx,h5_rx
	bmi	.oph5_nx
	nop
	iwt	r0,#maxprojXY
	cmp	h5_rx
	bpl	.oph5_xok
	nop
	iwt	h5_rx,#maxprojXY
	bra	.oph5_xok
	nop
.oph5_nx
	iwt	r0,#-maxprojXY
	cmp	h5_rx
	bmi	.oph5_xok
	nop
	iwt	h5_rx,#-maxprojXY
.oph5_xok
	moves	h5_ry,h5_ry
	bmi	.oph5_ny
	nop
	iwt	r0,#maxprojXY
	cmp	h5_ry
	bpl	.oph5_yok
	nop
	iwt	h5_ry,#maxprojXY
	bra	.oph5_yok
	nop
.oph5_ny
	iwt	r0,#-maxprojXY
	cmp	h5_ry
	bmi	.oph5_yok
	nop
	iwt	h5_ry,#-maxprojXY
.oph5_yok
	from	h5_rx
	add	h5_rx
	add	r0
	add	r0
	to	h5_rx
	add	r0
	from	h5_ry
	add	h5_ry
	add	r0
	add	r0
	to	h5_ry
	add	r0
	mlbra	.oph5_znear1
	ENDC

	IFNE	UNIFIED_BUILD
; Specialized zero-overhead cached projection loops for Modes 0, 2, 3
; (Mode 1 Half-Res 224x96 runs directly inside projectpnts_cache above).
; Explicit equr bindings matching projectpnts:
up_rx		equr	1
up_ry		equr	2
up_bigx		equr	3
up_oc		equr	4
up_max		equr	5
up_rz		equr	6
up_rotptr	equr	7
up_projptr	equr	8
up_bigz		equr	9
up_bigy		equr	11

; --- Mode 2: Half-Res Wide Zoom 256x100 ---
outproj_hrw_u
	mcache
	move	r13,pc
	mldwi	up_rotptr
	to	up_rx
	add	up_bigx
	mldwi	up_rotptr
	to	up_ry
	add	up_bigy
	mldwi	up_rotptr
	to	up_rz
	add	up_bigz

	miwt	r0,ZOOM_NEAR_Z
	from	up_rz
	sub	r0
	miwt	r4,maxztab-ZOOM_NEAR_Z
	cmp	r4
	bcs	.opw_zslow
	nop
.opw_zok
	with	up_rz
	bic	#1
	miwt	r0,ztab
	to	r14
	add	up_rz
	miwt	r5,hrNum_col_100*4
	to	up_rz
	getb
	inc	r14
	with	up_rz
	getbh

	from	up_rx
	fmult
	rol
	to	up_rx
	add	r5
	from	up_rx
	mstwi	up_projptr

	from	up_ry
	fmult
	ibt	up_ry,#marioVis_rows_100/2
	to	up_ry
	add	up_ry
	from	up_ry
	mstwi	up_projptr

	from	up_rx
	hib
	bne	.opw_offx
	nop

	ibt	up_max,#marioVis_rows_100-1
	from	up_ry
	cmp	up_max
	bcs	.opw_offy
	nop

	ibt	r0,#31
	swap
	stw	[up_projptr]
	inc	up_projptr
	to	r10
	or	r10
	loop
	inc	up_projptr
	mlbra	mproj_done

.opw_zslow
	mtest	up_rz
	bmi	.opw_znear
	nop
	miwt	r0,maxztab-1
	sub	up_rz
	bpl	.opw_znear
	nop
	miwt	up_rz,maxztab-1
	bra	.opw_zok
	nop
.opw_znear
	ibt	up_oc,#0
	mlbra	outprojznear

.opw_offy
	ibt	up_oc,#1
	mtest	up_ry
	bmi	.opw_stoc
	nop
	inc	up_oc
	bra	.opw_stoc
	nop

.opw_offx
	ibt	up_oc,#4
	mtest	up_rx
	bmi	.opw_chky
	nop
	ibt	up_oc,#8
.opw_chky
	ibt	up_max,#marioVis_rows_100-1
	from	up_ry
	cmp	up_max
	bcc	.opw_stoc
	nop
	inc	up_oc
	mtest	up_ry
	bmi	.opw_stoc
	nop
	inc	up_oc
.opw_stoc
	ibt	r0,#31
	xor	up_oc
	swap
	or	up_oc
	stw	[up_projptr]
	inc	up_projptr
	to	r10
	or	r10
	loop
	inc	up_projptr
	mlbra	mproj_done

; --- Mode 0: Standard 224x192 ---
outproj_std_u
	mcache
	move	r13,pc
	mldwi	up_rotptr
	to	up_rx
	add	up_bigx
	mldwi	up_rotptr
	to	up_ry
	add	up_bigy
	mldwi	up_rotptr
	to	up_rz
	add	up_bigz

	from	up_rz
	hib
	dec	r0
	ibt	r4,#(maxztab>>8)-1
	cmp	r4
	bcs	.ops_zslow
	nop
.ops_zok
	with	up_rz
	bic	#1
	miwt	r0,ztab
	to	r14
	add	up_rz
	ibt	r5,#gameNum_col*4
	to	up_rz
	getb
	inc	r14
	with	up_rz
	getbh

	from	up_rx
	fmult
	rol
	to	up_rx
	add	r5
	from	up_rx
	mstwi	up_projptr

	from	up_ry
	fmult
	rol
	ibt	up_ry,#gameNum_row*4
	to	up_ry
	add	up_ry
	from	up_ry
	mstwi	up_projptr

	miwt	up_max,gameNum_col*8-1
	from	up_rx
	cmp	up_max
	bcs	.ops_offx
	nop

	miwt	up_max,gameNum_row*8-1
	from	up_ry
	cmp	up_max
	bcs	.ops_offy
	nop

	ibt	r0,#31
	swap
	stw	[up_projptr]
	inc	up_projptr
	to	r10
	or	r10
	loop
	inc	up_projptr
	mlbra	mproj_done

.ops_zslow
	mtest	up_rz
	bmi	.ops_znear
	nop
	miwt	r0,maxztab-1
	sub	up_rz
	bpl	.ops_znear
	nop
	miwt	up_rz,maxztab-1
	bra	.ops_zok
	nop
.ops_znear
	ibt	up_oc,#0
	mlbra	outprojznear

.ops_offy
	ibt	up_oc,#1
	mtest	up_ry
	bmi	.ops_stoc
	nop
	inc	up_oc
	bra	.ops_stoc
	nop

.ops_offx
	ibt	up_oc,#4
	mtest	up_rx
	bmi	.ops_chky
	nop
	ibt	up_oc,#8
.ops_chky
	miwt	up_max,gameNum_row*8-1
	from	up_ry
	cmp	up_max
	bcc	.ops_stoc
	nop
	inc	up_oc
	mtest	up_ry
	bmi	.ops_stoc
	nop
	inc	up_oc
.ops_stoc
	ibt	r0,#31
	xor	up_oc
	swap
	or	up_oc
	stw	[up_projptr]
	inc	up_projptr
	to	r10
	or	r10
	loop
	inc	up_projptr
	mlbra	mproj_done

; --- Mode 3: Full-Res 256x224 Zoom ---
outproj_fr_u
	mcache
	move	r13,pc
	mldwi	up_rotptr
	to	up_rx
	add	up_bigx
	mldwi	up_rotptr
	to	up_ry
	add	up_bigy
	mldwi	up_rotptr
	to	up_rz
	add	up_bigz

	miwt	r0,ZOOM_NEAR_Z
	from	up_rz
	sub	r0
	miwt	r4,maxztab-ZOOM_NEAR_Z
	cmp	r4
	bcs	.opf_zslow
	nop
.opf_zok
	with	up_rz
	bic	#1
	miwt	r0,ztab
	to	r14
	add	up_rz
	miwt	r5,fullNum_col*4
	to	up_rz
	getb
	inc	r14
	with	up_rz
	getbh

	from	up_rx
	fmult
	rol
	to	up_rx
	add	r5
	from	up_rx
	mstwi	up_projptr

	from	up_ry
	fmult
	rol
	ibt	up_ry,#fullNum_row*4
	to	up_ry
	add	up_ry
	from	up_ry
	mstwi	up_projptr

	from	up_rx
	hib
	bne	.opf_offx
	nop

	miwt	up_max,fullNum_row*8-1
	from	up_ry
	cmp	up_max
	bcs	.opf_offy
	nop

	ibt	r0,#31
	swap
	stw	[up_projptr]
	inc	up_projptr
	to	r10
	or	r10
	loop
	inc	up_projptr
	mlbra	mproj_done

.opf_zslow
	mtest	up_rz
	bmi	.opf_znear
	nop
	miwt	r0,maxztab-1
	sub	up_rz
	bpl	.opf_znear
	nop
	miwt	up_rz,maxztab-1
	bra	.opf_zok
	nop
.opf_znear
	ibt	up_oc,#0
	mlbra	outprojznear

.opf_offy
	ibt	up_oc,#1
	mtest	up_ry
	bmi	.opf_stoc
	nop
	inc	up_oc
	bra	.opf_stoc
	nop

.opf_offx
	ibt	up_oc,#4
	mtest	up_rx
	bmi	.opf_chky
	nop
	ibt	up_oc,#8
.opf_chky
	miwt	up_max,fullNum_row*8-1
	from	up_ry
	cmp	up_max
	bcc	.opf_stoc
	nop
	inc	up_oc
	mtest	up_ry
	bmi	.opf_stoc
	nop
	inc	up_oc
.opf_stoc
	ibt	r0,#31
	xor	up_oc
	swap
	or	up_oc
	stw	[up_projptr]
	inc	up_projptr
	to	r10
	or	r10
	loop
	inc	up_projptr
	mlbra	mproj_done

outproj_43_not_hr_u
	lms	r4,[m_fullres]
	with	r4
	lob
	mlbne	outproj_fr_u		; Mode 3: 256x224 Full-Res Zoom
	mlbra	outproj_std_u		; Mode 0: 224x192 Standard

; -------------------------------------------------------------------------
; Anamorphic 16:9 Widescreen (3/4 horizontal scale) zero-overhead loops
; X' = X - (X >> 2) is scheduled directly inside the ztab ROM fetch latency
; slots -> ZERO extra hardware cycles per vertex!
; -------------------------------------------------------------------------
outproj_ws_disp_u
	lms	r4,[m_std_vp]
	mtest	r4
	mlbne	outprojploop_w
	lms	r4,[m_halfres]
	with	r4
	lob
	beq	.opw_not_hr
	nop
	lms	r4,[m_hrwide]
	with	r4
	lob
	mlbne	outproj_hrw_w		; Mode 2: 256x100 Half-Res Wide Zoom 16:9
	mlbra	outproj_hr96_w		; Mode 1: 224x96 Half-Res Fast 16:9
.opw_not_hr
	lms	r4,[m_fullres]
	with	r4
	lob
	mlbne	outproj_fr_w		; Mode 3: 256x224 Full-Res Zoom 16:9
	mlbra	outproj_std_w		; Mode 0: 224x192 Standard 16:9

; --- Widescreen Custom Viewport & Near-Z handler (16:9 3/4 X scale) ---
outprojploop_w
	mcache
	move	r13,pc
	mldwi	up_rotptr
	to	up_rx
	add	up_bigx
	mldwi	up_rotptr
	to	up_ry
	add	up_bigy
	mldwi	up_rotptr
	to	up_rz
	add	up_bigz

	ibt	up_oc,#0
	miwt	r0,maxztab
	sub	up_rz
	bpl	.opcw_z1
	nop
	miwt	up_rz,maxztab-1
.opcw_z1
	miwt	r0,ZOOM_NEAR_Z
	sub	up_rz
	bpl	outprojznear_w
	nop

outprojznear1_w
	with	up_rz
	bic	#1
	miwt	r0,ztab
	to	r14
	add	up_rz
	mws_scale_reg	up_rx
	lms	r5,[m_vanishx]
	to	up_rz
	getb
	inc	r14
	with	up_rz
	getbh

	from	up_rx
	fmult
	rol
	add	r5
	move	up_rx,r0
	mstwi	up_projptr

	from	up_ry
	fmult
	rol
	lms	up_ry,[m_halfres]
	with	up_ry
	lob
	beq	.opcw_nohr
	nop
	asr
.opcw_nohr
	lms	up_ry,[m_vanishy]
	add	up_ry
	move	up_ry,r0
	mstwi	up_projptr

	moves	r0,up_rx
	bmi	.opcw_x2
	nop
	lms	up_max,[m_xright]
	sub	up_max
	bmi	.opcw_x3
	nop
	inc	up_oc
.opcw_x2
	inc	up_oc
.opcw_x3
	with	up_oc
	mult	#4

	moves	r0,up_ry
	bmi	.opcw_y4
	nop
	lms	up_max,[m_ybot]
	sub	up_max
	bmi	.opcw_y5
	nop
	inc	up_oc
.opcw_y4
	inc	up_oc
.opcw_y5
	ibt	r0,#31
	xor	up_oc
	swap
	or	up_oc
	stw	[up_projptr]
	inc	up_projptr
	to	r10
	or	r10
	loop
	inc	up_projptr
	mlbra	mproj_done

outprojznear_w
	moves	r0,up_rz
	bpl	.opznw_1
	nop
	ibt	up_oc,#$10/4
	mneg	up_rx
	mneg	up_ry
	mneg	up_rz
.opznw_1
	from	up_rz
	add	up_rz
	add	r0
	add	r0
	to	up_rz
	add	r0

	moves	up_rx,up_rx
	bmi	.opznw_nx
	nop
	iwt	r0,#maxprojXY
	cmp	up_rx
	bpl	.opznw_xok
	nop
	iwt	up_rx,#maxprojXY
	bra	.opznw_xok
	nop
.opznw_nx
	iwt	r0,#-maxprojXY
	cmp	up_rx
	bmi	.opznw_xok
	nop
	iwt	up_rx,#-maxprojXY
.opznw_xok
	moves	up_ry,up_ry
	bmi	.opznw_ny
	nop
	iwt	r0,#maxprojXY
	cmp	up_ry
	bpl	.opznw_yok
	nop
	iwt	up_ry,#maxprojXY
	bra	.opznw_yok
	nop
.opznw_ny
	iwt	r0,#-maxprojXY
	cmp	up_ry
	bmi	.opznw_yok
	nop
	iwt	up_ry,#-maxprojXY
.opznw_yok
	from	up_rx
	add	up_rx
	add	r0
	add	r0
	to	up_rx
	add	r0
	from	up_ry
	add	up_ry
	add	r0
	add	r0
	to	up_ry
	add	r0
	mlbra	outprojznear1_w

; --- Mode 1 Widescreen: Half-Res 224x96 ---
outproj_hr96_w
	mcache
	move	r13,pc
	mldwi	up_rotptr
	to	up_rx
	add	up_bigx
	mldwi	up_rotptr
	to	up_ry
	add	up_bigy
	mldwi	up_rotptr
	to	up_rz
	add	up_bigz

	from	up_rz
	hib
	dec	r0
	ibt	r4,#(maxztab>>8)-1
	cmp	r4
	bcs	.op1w_zslow
	nop
.op1w_zok
	with	up_rz
	bic	#1
	miwt	r0,ztab
	to	r14
	add	up_rz
	mws_proj_p1	up_rx,r4
	to	up_rz
	getb
	inc	r14
	mws_proj_p2	up_rx,r4
	ibt	r5,#hrNum_col_96*4
	with	up_rz
	getbh

	from	up_rx
	fmult
	rol
	to	up_rx
	add	r5
	from	up_rx
	mstwi	up_projptr

	from	up_ry
	fmult
	ibt	up_ry,#marioNum_row_96*4
	to	up_ry
	add	up_ry
	from	up_ry
	mstwi	up_projptr

	miwt	up_max,hrNum_col_96*8-1
	from	up_rx
	cmp	up_max
	bcs	.op1w_offx
	nop

	ibt	up_max,#marioVis_rows_96-1
	from	up_ry
	cmp	up_max
	bcs	.op1w_offy
	nop

	ibt	r0,#31
	swap
	stw	[up_projptr]
	inc	up_projptr
	to	r10
	or	r10
	loop
	inc	up_projptr
	mlbra	mproj_done

.op1w_zslow
	mtest	up_rz
	bmi	.op1w_znear
	nop
	miwt	r0,maxztab-1
	sub	up_rz
	bpl	.op1w_znear
	nop
	miwt	up_rz,maxztab-1
	bra	.op1w_zok
	nop
.op1w_znear
	ibt	up_oc,#0
	mlbra	outprojznear_w

.op1w_offy
	ibt	up_oc,#1
	mtest	up_ry
	bmi	.op1w_stoc
	nop
	inc	up_oc
	bra	.op1w_stoc
	nop

.op1w_offx
	ibt	up_oc,#4
	mtest	up_rx
	bmi	.op1w_chky
	nop
	ibt	up_oc,#8
.op1w_chky
	ibt	up_max,#marioVis_rows_96-1
	from	up_ry
	cmp	up_max
	bcc	.op1w_stoc
	nop
	inc	up_oc
	mtest	up_ry
	bmi	.op1w_stoc
	nop
	inc	up_oc
.op1w_stoc
	ibt	r0,#31
	xor	up_oc
	swap
	or	up_oc
	stw	[up_projptr]
	inc	up_projptr
	to	r10
	or	r10
	loop
	inc	up_projptr
	mlbra	mproj_done

; --- Mode 2 Widescreen: Half-Res Wide Zoom 256x100 ---
outproj_hrw_w
	mcache
	move	r13,pc
	mldwi	up_rotptr
	to	up_rx
	add	up_bigx
	mldwi	up_rotptr
	to	up_ry
	add	up_bigy
	mldwi	up_rotptr
	to	up_rz
	add	up_bigz

	miwt	r0,ZOOM_NEAR_Z
	from	up_rz
	sub	r0
	miwt	r4,maxztab-ZOOM_NEAR_Z
	cmp	r4
	bcs	.op2w_zslow
	nop
.op2w_zok
	with	up_rz
	bic	#1
	miwt	r0,ztab
	to	r14
	add	up_rz
	mws_proj_p1	up_rx,r4
	to	up_rz
	getb
	inc	r14
	mws_proj_p2	up_rx,r4
	miwt	r5,hrNum_col_100*4
	with	up_rz
	getbh

	from	up_rx
	fmult
	rol
	to	up_rx
	add	r5
	from	up_rx
	mstwi	up_projptr

	from	up_ry
	fmult
	ibt	up_ry,#marioVis_rows_100/2
	to	up_ry
	add	up_ry
	from	up_ry
	mstwi	up_projptr

	from	up_rx
	hib
	bne	.op2w_offx
	nop

	ibt	up_max,#marioVis_rows_100-1
	from	up_ry
	cmp	up_max
	bcs	.op2w_offy
	nop

	ibt	r0,#31
	swap
	stw	[up_projptr]
	inc	up_projptr
	to	r10
	or	r10
	loop
	inc	up_projptr
	mlbra	mproj_done

.op2w_zslow
	mtest	up_rz
	bmi	.op2w_znear
	nop
	miwt	r0,maxztab-1
	sub	up_rz
	bpl	.op2w_znear
	nop
	miwt	up_rz,maxztab-1
	bra	.op2w_zok
	nop
.op2w_znear
	ibt	up_oc,#0
	mlbra	outprojznear_w

.op2w_offy
	ibt	up_oc,#1
	mtest	up_ry
	bmi	.op2w_stoc
	nop
	inc	up_oc
	bra	.op2w_stoc
	nop

.op2w_offx
	ibt	up_oc,#4
	mtest	up_rx
	bmi	.op2w_chky
	nop
	ibt	up_oc,#8
.op2w_chky
	ibt	up_max,#marioVis_rows_100-1
	from	up_ry
	cmp	up_max
	bcc	.op2w_stoc
	nop
	inc	up_oc
	mtest	up_ry
	bmi	.op2w_stoc
	nop
	inc	up_oc
.op2w_stoc
	ibt	r0,#31
	xor	up_oc
	swap
	or	up_oc
	stw	[up_projptr]
	inc	up_projptr
	to	r10
	or	r10
	loop
	inc	up_projptr
	mlbra	mproj_done

; --- Mode 0 Widescreen: Standard 224x192 ---
outproj_std_w
	mcache
	move	r13,pc
	mldwi	up_rotptr
	to	up_rx
	add	up_bigx
	mldwi	up_rotptr
	to	up_ry
	add	up_bigy
	mldwi	up_rotptr
	to	up_rz
	add	up_bigz

	from	up_rz
	hib
	dec	r0
	ibt	r4,#(maxztab>>8)-1
	cmp	r4
	bcs	.op0w_zslow
	nop
.op0w_zok
	with	up_rz
	bic	#1
	miwt	r0,ztab
	to	r14
	add	up_rz
	mws_proj_p1	up_rx,r4
	to	up_rz
	getb
	inc	r14
	mws_proj_p2	up_rx,r4
	ibt	r5,#gameNum_col*4
	with	up_rz
	getbh

	from	up_rx
	fmult
	rol
	to	up_rx
	add	r5
	from	up_rx
	mstwi	up_projptr

	from	up_ry
	fmult
	rol
	ibt	up_ry,#gameNum_row*4
	to	up_ry
	add	up_ry
	from	up_ry
	mstwi	up_projptr

	miwt	up_max,gameNum_col*8-1
	from	up_rx
	cmp	up_max
	bcs	.op0w_offx
	nop

	miwt	up_max,gameNum_row*8-1
	from	up_ry
	cmp	up_max
	bcs	.op0w_offy
	nop

	ibt	r0,#31
	swap
	stw	[up_projptr]
	inc	up_projptr
	to	r10
	or	r10
	loop
	inc	up_projptr
	mlbra	mproj_done

.op0w_zslow
	mtest	up_rz
	bmi	.op0w_znear
	nop
	miwt	r0,maxztab-1
	sub	up_rz
	bpl	.op0w_znear
	nop
	miwt	up_rz,maxztab-1
	bra	.op0w_zok
	nop
.op0w_znear
	ibt	up_oc,#0
	mlbra	outprojznear_w

.op0w_offy
	ibt	up_oc,#1
	mtest	up_ry
	bmi	.op0w_stoc
	nop
	inc	up_oc
	bra	.op0w_stoc
	nop

.op0w_offx
	ibt	up_oc,#4
	mtest	up_rx
	bmi	.op0w_chky
	nop
	ibt	up_oc,#8
.op0w_chky
	miwt	up_max,gameNum_row*8-1
	from	up_ry
	cmp	up_max
	bcc	.op0w_stoc
	nop
	inc	up_oc
	mtest	up_ry
	bmi	.op0w_stoc
	nop
	inc	up_oc
.op0w_stoc
	ibt	r0,#31
	xor	up_oc
	swap
	or	up_oc
	stw	[up_projptr]
	inc	up_projptr
	to	r10
	or	r10
	loop
	inc	up_projptr
	mlbra	mproj_done

; --- Mode 3 Widescreen: Full-Res 256x224 Zoom ---
outproj_fr_w
	mcache
	move	r13,pc
	mldwi	up_rotptr
	to	up_rx
	add	up_bigx
	mldwi	up_rotptr
	to	up_ry
	add	up_bigy
	mldwi	up_rotptr
	to	up_rz
	add	up_bigz

	miwt	r0,ZOOM_NEAR_Z
	from	up_rz
	sub	r0
	miwt	r4,maxztab-ZOOM_NEAR_Z
	cmp	r4
	bcs	.op3w_zslow
	nop
.op3w_zok
	with	up_rz
	bic	#1
	miwt	r0,ztab
	to	r14
	add	up_rz
	mws_proj_p1	up_rx,r4
	to	up_rz
	getb
	inc	r14
	mws_proj_p2	up_rx,r4
	miwt	r5,fullNum_col*4
	with	up_rz
	getbh

	from	up_rx
	fmult
	rol
	to	up_rx
	add	r5
	from	up_rx
	mstwi	up_projptr

	from	up_ry
	fmult
	rol
	ibt	up_ry,#fullNum_row*4
	to	up_ry
	add	up_ry
	from	up_ry
	mstwi	up_projptr

	from	up_rx
	hib
	bne	.op3w_offx
	nop

	miwt	up_max,fullNum_row*8-1
	from	up_ry
	cmp	up_max
	bcs	.op3w_offy
	nop

	ibt	r0,#31
	swap
	stw	[up_projptr]
	inc	up_projptr
	to	r10
	or	r10
	loop
	inc	up_projptr
	mlbra	mproj_done

.op3w_zslow
	mtest	up_rz
	bmi	.op3w_znear
	nop
	miwt	r0,maxztab-1
	sub	up_rz
	bpl	.op3w_znear
	nop
	miwt	up_rz,maxztab-1
	bra	.op3w_zok
	nop
.op3w_znear
	ibt	up_oc,#0
	mlbra	outprojznear_w

.op3w_offy
	ibt	up_oc,#1
	mtest	up_ry
	bmi	.op3w_stoc
	nop
	inc	up_oc
	bra	.op3w_stoc
	nop

.op3w_offx
	ibt	up_oc,#4
	mtest	up_rx
	bmi	.op3w_chky
	nop
	ibt	up_oc,#8
.op3w_chky
	miwt	up_max,fullNum_row*8-1
	from	up_ry
	cmp	up_max
	bcc	.op3w_stoc
	nop
	inc	up_oc
	mtest	up_ry
	bmi	.op3w_stoc
	nop
	inc	up_oc
.op3w_stoc
	ibt	r0,#31
	xor	up_oc
	swap
	or	up_oc
	stw	[up_projptr]
	inc	up_projptr
	to	r10
	or	r10
	loop
	inc	up_projptr
	mlbra	mproj_done
	ENDC



	ifne	0

; SHAPE FORMAT


;****************************

pointsb

	db	mval_pointsb
	db	num_pts

	rept	num_pts
	db	xn,yn,zn
	endr

;****************************

pointsw

	db	mval_pointsw
	db	num_pts

	rept	num_pts
	dw	xn,yn,zn
	endr

;****************************

pointswx

	db	mval_pointsw
	db	num_pts

	rept	num_pts
	dw	xn,yn,zn
	endr

;****************************

frames

	db	mval_frames
	db	maxframes

	rept	maxframes
	dw	rel_offset_n
	endr

;****************************

jump

	db	mval_jump
	dw	rel_offset

;****************************

endpoints

	db	mval_endpoints

;****************************

groups

	db	mval_groups
	db	num_groups

	rept	num_groups
	db	point_offset_n
	endr

	rept	num_groups
	dw	rel_offset_n
	endr

;****************************

face
	db	num_pts
	db	colour
	db	normal
	rept	num_pts
	db	point_offset_n
	endr

;****************************
	
faces

	db	mval_faces
	db	num_faces

	rept	num_faces
	db	num_pts
	db	colour
	db	normal
	rept	num_pts
	db	point_offset_n
	endr
	endr

;****************************

line
	db	colour
	db	point_offset_1
	db	point_offset_2

;****************************

lines
	db	mval_lines
	db	num_lines

	rept	num_lines
	db	colour
	db	point_offset_1
	db	point_offset_2
	endr

;****************************

quit

	db	mval_quit

;****************************

sphere
	db	point_offset_n
	db	colour
	dw	radius_n

;****************************

spheres

	db	mval_spheres
	db	num_spheres

	rept	num_spheres
	db	point_offset_n
	db	colour
	dw	radius_n
	endr

;****************************


vizis
	db	mval_vsbs
	db	num_vsbs

	rept	num_vsbs
	db	point_offset_n_1
	db	point_offset_n_2
	db	point_offset_n_3
	db	normal_x
	db	normal_y
	db	normal_z
	endr

;****************************

bspvsb
	db	mval_bspnode
	db	vsb_offset
	db	left_offset
	db	right_offset

	db	node_offset
	db	continue_offset

;****************************

outword
	db	mval_outword
	dw	addr

;****************************

colours

	db	mval_colours
	db	num_colours

	rept	num_colours
	dw	colour_n
	endr



bit 15		1 = texture mapped
bit 14		1 = light sourced 
bit 13		unused
bits 8..12	0..31 light source colour table
bits 4..7	0..15 colour2
bits 0..3	0..15 colour1

;****************************

normals

	db	mval_normals
	db	num_normals

	rept	num_normals
	db	nx_n,ny_n,nz_n
	endr

;****************************






	bsp	f1,n1
	addlist	f1_rest
	quit
n1
	bsp	f2,n2
	quit
n2
	addlist	f3
	quit


f1
	f3	1,0,0,0,1,2,3
f1_rest
	f3	1,0,0,0,1,2,3
	f3	1,0,0,0,1,2,3
	f3	1,0,0,0,1,2,3
	f3	1,0,0,0,1,2,3
f2
	f3	2,0,0,0,1,2,3
f3
	f3	3,0,0,0,1,2,3

	endc









