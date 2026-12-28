;********************************************************************************
; Bum wipe window wiper.

	IFEQ	SINGLE_VBLANK_DMA!HALF_RES_30FPS
m_winwbglog	equ	m_bigx
m_wintabptr	equ	m_bigy

m_winbuf	equ	m_circlebuf
m_winbuf2	equ	m_circlebuf2
	ENDC

maddtowinbuf	macro
	from	rbufbase
	to	rbufptr
	add	r2		;r0=rbufbase+(ry*2)
	with	rbufptr
	add	r2
	from	r1
	stw	[rbufptr]
	endm

rx1	equr	r1
ry1	equr	r2
rx2	equr	r3
ry2	equr	r4
rxi	equr	r5
ryi	equr	r6
rbufbase equr	r7
rbufptr	equr	r8
rcnt	equr	r12

mbumwipe
	sub	r0
	ramb
	cmode
	ibt	r0,#mwinbase>>16
	romb

	lm	r14,[m_wintabptr]
	getb
	inc	r14
	sm	[m_winwbglog],r0

	mcache
.lp
	to	rx1
	getb
	inc	r14
	iwt	r0,#255
	cmp	r1
	beq	.end
	nop

	to	ry1
	getb
	inc	r14

	to	rx2
	getb
	inc	r14

	to	ry2
	getb
	inc	r14

	to	rbufbase
	getb
	inc	r14
	moves	rbufbase,rbufbase
	beq	.buf0
	nop
	iwt	rbufbase,#m_circlebuf2&WM
	bra	.doneb
	nop
.buf0
	iwt	rbufbase,#m_circlebuf&WM
.doneb
	mcall	mwindrawline
	nop

	bra	.lp
	nop
.end
	sm	[m_wintabptr],r14

	getb
	inc	r14
	getbh
	iwt	r1,#-1
	cmp	r1
	bne	.note
	nop
	iwt	r0,#1
	sm	[m_wintabptr],r0
.note
	mcall	mwinswplst
	nop

	stop
	nop


mwindrawline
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
	beq	.wdl_192
	nop

	iwt	r6,#$2500		; X scale: (val * 293/256) maps 0..223 -> 0..255
	from	rx1
	fmult
	with	rx1
	add	r0
	iwt	r0,#255
	cmp	rx1
	bpl	.wx1_ok
	nop
	move	rx1,r0
.wx1_ok
	from	rx2
	fmult
	with	rx2
	add	r0
	iwt	r0,#255
	cmp	rx2
	bpl	.wx2_ok
	nop
	move	rx2,r0
.wx2_ok
	IFNE	UNIFIED_BUILD
	lms	r0,[m_hrwide]
	lob
	beq	.wy_u_full
	nop
	iwt	r6,#$0b00		; Y scale: (val * 267/256) maps 0..191 -> 0..199
	from	ry1
	fmult
	with	ry1
	add	r0
	iwt	r0,#199
	cmp	ry1
	bpl	.wy1_u_hrw
	nop
	move	ry1,r0
.wy1_u_hrw
	from	ry2
	fmult
	with	ry2
	add	r0
	iwt	r0,#199
	bra	.wy2_u_chk
	nop
.wy_u_full
	iwt	r6,#$2b00		; Y scale: (val * 299/256) maps 0..191 -> 0..223
	from	ry1
	fmult
	with	ry1
	add	r0
	iwt	r0,#223
	cmp	ry1
	bpl	.wy1_u_fr
	nop
	move	ry1,r0
.wy1_u_fr
	from	ry2
	fmult
	with	ry2
	add	r0
	iwt	r0,#223
.wy2_u_chk
	ELSEIF
	IFNE	HALF_RES_WIDE
	iwt	r6,#$0b00		; Y scale: (val * 267/256) maps 0..191 -> 0..199
	from	ry1
	fmult
	with	ry1
	add	r0
	iwt	r0,#199
	cmp	ry1
	bpl	.wy1_ok
	nop
	move	ry1,r0
.wy1_ok
	from	ry2
	fmult
	with	ry2
	add	r0
	iwt	r0,#199
	ELSEIF
	iwt	r6,#$2b00		; Y scale: (val * 299/256) maps 0..191 -> 0..223
	from	ry1
	fmult
	with	ry1
	add	r0
	iwt	r0,#223
	cmp	ry1
	bpl	.wy1_ok
	nop
	move	ry1,r0
.wy1_ok
	from	ry2
	fmult
	with	ry2
	add	r0
	iwt	r0,#223
	ENDC
	ENDC
	cmp	ry2
	bpl	.wdl_scaled
	nop
	move	ry2,r0
	bra	.wdl_scaled
	nop
.wdl_192
	ibt	rxi,#16
	with	rx1
	add	rxi
	with	rx2
	add	rxi
.wdl_scaled
	ELSEIF
	ibt	rxi,#16
	with	rx1
	add	rxi
	with	rx2
	add	rxi
	add	rxi
	ENDC

	ibt	rxi,#1
	with	rx2
	sub	rx1
	bpl	.1
	nop
	ibt	rxi,#-1
	mneg	rx2
.1	ibt	ryi,#1
	with	ry2
	sub	ry1
	bpl	.3
	nop
	ibt	ryi,#-1
	mneg	ry2
.3
	from	rx2
	sub	ry2
	bmi	.largery
	nop
	move	rcnt,rx2
	inc	rcnt
	lsr
	move	r13,pc

	maddtowinbuf
	sub	ry2
	bcs	.5
	nop
	add	rx2
	with	ry1
	add	ryi
.5	with	rx1
	add	rxi
	loop
	nop
	jmp	r11
	nop

.largery
	move	rcnt,ry2
	inc	rcnt
	mneg	r0
	lsr
	move	r13,pc

	maddtowinbuf
	sub	rx2
	bcs	.6
	nop
	add	ry2
	with	rx1
	add	rxi
.6	with	ry1
	add	ryi
	loop
	nop
	jmp	r11
	nop

mwinswplst
	iwt	r1,#m_circlebuf&WM
	iwt	r2,#m_circlebuf2&WM
	iwt	r12,#224
	mcache
	move	r13,r15

	ldw	[r1]
	to	r3
	ldw	[r2]

	cmp	r3
	beq	.dec
	nop
	bpl	.noswp
	nop
	stw	[r2]
	from	r3
	stw	[r1]
	bra	.noswp
	nop
.dec
	IFNE	WIDE_256
	moves	r0,r0
	bne	.dec_nz
	nop
	inc	r3
	bra	.dec_st
	nop
.dec_nz
	dec	r0
.dec_st
	ELSEIF
	dec	r0
	ENDC
	stw	[r1]
	from	r3
	stw	[r2]
.noswp
	inc	r1
	inc	r1
	inc	r2

	loop
	inc	r2

	jmp	r11
	nop



