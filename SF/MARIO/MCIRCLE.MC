	IFEQ	HALF_RES_30FPS!MODE3_256X224_8BPP!HIRES_512X384
	malc	m_circlebuf,224*2
	malc	m_circlebuf2,224*2
	ENDC

madd2buf	macro
  	iwt	r0,#240
	cmp	ry
	bcc	.dontplot\@
	nop
	from	rbufbase
	add	ry		;r0=rbufbase+(ry*2)
	add	ry
	from	rx
	stw	[r0]
.dontplot\@
	endm


mplot8xy	macro
	from	rxc
	to	rx
	add	rxp
	from	ryc
	to	ry
	add	ryp
	madd2buf

	from	rxc
	to	rx
	add	rxp
	from	ryc
	to	ry
	sub	ryp
	madd2buf

	from	rxc
	to	rx
	add	ryp
	from	ryc
	to	ry
	add	rxp
	madd2buf

	from	rxc
	to	rx
	add	ryp
	from	ryc
	to	ry
	sub	rxp
	madd2buf
	endm

	IFNE	UNIFIED_BUILD
mplot8xy_ws	macro
	move	rx,rxp
	mws_scale_reg	rx
	with	rx
	add	rxc
	from	ryc
	to	ry
	add	ryp
	madd2buf
	from	ryc
	to	ry
	sub	ryp
	madd2buf

	move	rx,ryp
	mws_scale_reg	rx
	with	rx
	add	rxc
	from	ryc
	to	ry
	add	rxp
	madd2buf
	from	ryc
	to	ry
	sub	rxp
	madd2buf
	endm
	ENDC


rx	equr	1
ry	equr	2
rxp	equr	3
ryp	equr	4
rxc	equr	5
ryc	equr	6
ru	equr	7
rv	equr	8
re	equr	9
rrad	equr	13

rbufptr	equr	10
rbufbase	equr	12

mcalc_circle
	miwt	rbufptr,m_circlebuf	;clear buffer
	miwt	r12,224
	sub	r0
	move	r13,r15
	mcache
ploppy
	stw	[rbufptr]
	inc	rbufptr
	loop
	inc	rbufptr

	lms	rrad,[m_rotx]
	lms	rxc,[m_bigx]
	lms	ryc,[m_bigy]
	miwt	rbufbase,m_circlebuf

	ibt	rxp,#0
	move	ryp,rrad

	ibt	re,#1
	with	re
	sub	ryp		; e = 1 - y

	ibt	ru,#1
	with	ru
	add	rxp
	with	ru
	add	rxp		; u = 1 + 2x

	from	re
	to	rv
	sub	ryp		; v = 1 + 2x - 2y

	IFNE	UNIFIED_BUILD
	lms	r0,[m_widescreen]
	lob
	mlbne	mcir1_ws_start
	ENDC

; circle draw loop
	mcache
mcir1
	from	rxp
	sub	ryp

	mlbpl	mcir2

	mplot8xy

	inc	rxp
	inc	ru
	inc	ru
	inc	rv
	inc	rv

	moves	re,re

	bpl	.1
	nop
	with	re
	add	ru
	miwt	pc,mcir1+1
	from	rxp
.1
	inc	rv
	inc	rv
	with	re
	add	rv
	miwt	pc,mcir1
	dec	ryp
mcir2
	mplot8xy

	IFNE	UNIFIED_BUILD
	mlbra	mcir_clip_start

mcir1_ws_start
	mcache
mcir1_ws
	from	rxp
	sub	ryp

	mlbpl	mcir2_ws

	mplot8xy_ws

	inc	rxp
	inc	ru
	inc	ru
	inc	rv
	inc	rv

	moves	re,re

	bpl	.1ws
	nop
	with	re
	add	ru
	miwt	pc,mcir1_ws+1
	from	rxp
.1ws
	inc	rv
	inc	rv
	with	re
	add	rv
	miwt	pc,mcir1_ws
	dec	ryp
mcir2_ws
	mplot8xy_ws

mcir_clip_start
	ENDC



;------ clipping
	miwt	r1,m_circlebuf
	miwt	r2,m_circlebuf
	miwt	r5,m_circlebuf2
	iwt	r12,#224
	IFNE	WIDE_256
	IFNE	UNIFIED_BUILD
	lms	r0,[m_fullres]
	lms	r6,[m_hrwide]
	or	r6
	ELSEIF
	IFNE	HALF_RES_WIDE
	lms	r0,[m_halfres]
	ELSEIF
	IFNE	MODE3_256X224_8BPP
	lms	r0,[m_mode3]
	ELSEIF
	IFNE	HIRES_512X384
	lms	r0,[m_hires]
	ELSEIF
	lms	r0,[m_fullres]
	ENDC
	ENDC
	ENDC
	ENDC
	lob
	beq	.clip192_start
	nop
	move	r13,r15

	to	r6		;r6=right edge
	ldw	[r1]
	inc	r1
	inc	r1

	lms	r3,[m_bigx]
	from	r3
	to	r4
	sub	r6
	from	r4
	to	r7		;r7=left edge
	add	r3

	iwt	r4,#255		;if left>255 then off screen
	with	r7
	cmp	r4
	bpl	.offscreen
	nop

	moves	r6,r6		;if right<0 then off screen
	bmi	.offscreen
	nop

	moves	r7,r7		;if left<0 then left=0
	bpl	.f_leftok
	nop
	ibt	r7,#0
.f_leftok
	iwt	r4,#255		;if right>255 then right=255
	with	r6
	cmp	r4
	bmi	.f_rightok
	nop
	iwt	r6,#255
.f_rightok
	from	r6
	stb	[r2]
	inc	r2
	inc	r2
	from	r7
	stb	[r5]
	inc	r5
	inc	r5

	loop
	nop
	stop
	nop

.clip192_start
	ENDC
	move	r13,r15

	to	r6		;r6=left edge
	ldw	[r1]
	inc	r1
	inc	r1

	lms	r3,[m_bigx]
	from	r3
	to	r4
	sub	r6
	from	r4
	to	r7		;r7=right edge
	add	r3

rleft	equr	7
rright	equr	6

	iwt	r4,#240		;if left>240 then off screen
	with	rleft
	cmp	r4
	bpl	.offscreen
	nop

	iwt	r4,#16		;if right<16 then off screen
	with	rright
	cmp	r4
	bmi	.offscreen
	nop


	iwt	r4,#16		;if left<16 then left=16
	with	rleft
	cmp	r4
	bpl	.leftok
	nop
	iwt	rleft,#16
.leftok
	iwt	r4,#240		;if right>240 then right=240
	with	rright
	cmp	r4
	bmi	.rightok
	nop
	iwt	rright,#240
.rightok

	from	r6		;store left edge
	stb	[r2]
	inc	r2
	inc	r2
	from	r7
	stb	[r5]		;store right edge
	inc	r5
	inc	r5

	loop
	nop

	stop
	nop


.offscreen
	iwt	r0,#100
	stb	[r2]
	inc	r2
	inc	r2
	iwt	r0,#200
	stb	[r5]
	inc	r5
	inc	r5
	loop
	nop
	stop
	nop


