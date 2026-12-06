***************************************************************
**
**  Draw polygon list by Krister Wombell/Dylan
**
**
**
	zmalc	m_clrbitmaps,2
	zmalc	m_clrhalf2_done,2
	zmalc	m_has_shadows,2
	zmalc	m_player,2
	zmalc	m_numshapes,2
	zmalc	m_damage,2
;	zmalc	m_boostcnt,2	; moved from zmario to snes wram, 2 bytes of zmario ram freed!!
	zmalc	m_boostanim,2
	ifeq	shieldboostcolorbox
	zmalc	m_shieldup,2
	endc

rlistptr	equr	r1
rzstore	equr	r2
rshapehdrptr	equr	r3
rsflags	equr	r4
rwork	equr	r5
rzspare	equr	r6

;Drawlist in format :
; struct dl_xxxxx in SG.ASM
;
;	dl_rotx,1
;	dl_roty,1
;	dl_rotz,1
;	dl_sflags,1
;	dl_shape,2
;	dl_shadx,2
;	dl_shady,2
;	dl_shadz,2
;	dl_y,2
;	dl_x,2
;	dl_z,2
;	dl_coltab,2
;	dl_expcnt,1
;	dl_animframe,1
;	dl_colframe,1
;	dl_depth,1
;	dl_tscrollx,1
;	dl_tscrolly,1

mdo_3d_display

	ifne	mario_stats3d
	sub	r0
	sm	[m_shapes_notdrawn],r0
	sm	[m_lines_drawn],r0
	sm	[m_polys_drawn],r0
	sm	[m_polys_clip2d],r0
	sm	[m_polys_clip3d],r0
	sm	[m_points_done],r0
	sm	[m_visis_done],r0
	endc

	miwt	r10,m_stack&WM
	lms	r0,[m_clrhalf2_done]
	lob
	beq	.chk_clr
	sub	r0
	sms	[m_clrhalf2_done],r0
	bra	.noclr
	nop
.chk_clr
	lms	r0,[m_clrbitmaps]
	lob
	beq	.noclr
	nop
	mcall	mclrbitmaps		;Clear bitmaps
	nop
.noclr
	lms	r0,[m_dotsorstars]	;do nodots/spacedust/gnd dots
	moves	r0,r0
	beq	.skip
	nop
	bmi	.stars
	nop
	mcall	mshowgrid
	nop
	bra	.skip
	nop
.stars
	mcall	mshowdust
	nop
.skip




; SHOW ALL OBJECTS
mshowview
	miwt	r10,m_stack&WM

	mibt	r1,pfm_shadows
	lms	r0,[m_pfm]
	and	r1
	beq	.noshad
	nop
	lms	r0,[m_has_shadows]
	lob
	beq	.noshad
	nop

	ibt	r0,#1
	sms	[m_shadowpass],r0
	mcall	mshow_shadows
	nop
.noshad
	sub	r0
	sms	[m_shadowpass],r0
	mcall	mshow
	nop

	miwt	r10,m_stack&WM

	sub	r0
	cmode


	lm	r0,[m_meters]
	lob
	beq	.skip
	nop
	mcall	mboostmeter
	nop
	mcall	mdamagemeter
	nop
	mcall	mdrawbossHP
	nop
;	mcall	mmand
;	nop
.skip

	mcall	mdrawhud
	nop

	lm	r0,[m_particlesON]
	mtest	r0
	beq	.npart
	nop
	mcall	mupdate_particles
	nop
.npart


	mrpix

	stop
	nop



; Dedicated cached shadow scanner: skips non-shadow objects at ~12 cyc/obj
mshow_shadows
	lm	rlistptr,[m_dlptr]
	moves	rlistptr,rlistptr
	bne	.shad_ok
	nop
	jmp	r11
	nop
.shad_ok
	mpush	r11
mshad_recache
	mcache
.shad_scan
	ibt	r0,#7
	add	rlistptr
	to	rsflags
	ldb	[r0]
	ibt	rwork,#asf_shadow!asf_shadowshape
	from	rsflags
	and	rwork
	bne	.do_shad_obj
	nop
	to	rlistptr
	ldw	[rlistptr]
	moves	rlistptr,rlistptr
	bne	.shad_scan
	nop
	mpop	pc
	nop

.do_shad_obj
	sub	r0
	romb
	mpush	rlistptr
	sub	r0
	sms	[m_numpnts],r0

	ibt	rwork,#asf_shadowshape
	from	rsflags
	and	rwork
	beq	.nottruecolourset
	nop
	iwt	r0,#truecolourshadow
.nottruecolourset
	sms	[m_objflags],r0

	with	rlistptr
	add	#4			; rotx (+4)
	ldb	[rlistptr]		; rotx
	sms	[m_rotx],r0
	inc	rlistptr
	ldb	[rlistptr]		; roty
	sms	[m_roty],r0
	inc	rlistptr
	ldb	[rlistptr]		; rotz
	sms	[m_rotz],r0
	inc	rlistptr
	inc	rlistptr		; shape (+8)

	to	rshapehdrptr
	ldw	[rlistptr]		; shape header
	inc	rlistptr
	inc	rlistptr		; shady (+10)

	ibt	r14,#sh_shadow
	from	rshapehdrptr
	to	r14
	add	r14
	mgetw	rshapehdrptr		; change to shadow shape
	ldw	[rlistptr]
	sms	[m_bigy],r0		; shadow's y
	inc	rlistptr
	inc	rlistptr
	ldw	[rlistptr]
	sms	[m_bigx],r0		; shadow's x
	inc	rlistptr
	inc	rlistptr
	ldw	[rlistptr]
	sms	[m_bigz],r0		; shadow's z
	move	rzspare,r0		; set rzspare BEFORE branch!

	with	rlistptr
	add	#8			; skip shadz (+2) and normal x,y,z (+6) -> coltab (+22)
	mlbra	mdraw_shady2_check_part


mshow
	lm	rlistptr,[m_dlptr]
	moves	rlistptr,rlistptr
	bne	.tisok
	nop
	jmp	r11
	nop
.tisok
	mpush	r11	; store the caller

mdraw_recache
	mcache
mdrawloop
	sub	r0			;clear r0.w
	romb

	mpush	rlistptr

	with	rlistptr
	add	#7
	to	rsflags
	ldb	[rlistptr]		;sflags (+7)

; Fast combined special-object check (shadowshape | partobj | ssprite | textobj)
	ibt	rwork,#asf_shadowshape!asf_partobj!asf_ssprite!asf_textobj
	from	rsflags
	and	rwork
	mlbne	mdraw_special

	sub	r0
	sms	[m_numpnts],r0		; for particles

	with	rlistptr
	sub	#3			;rotx (+4)
	ldb	[rlistptr]		;rotx
	sms	[m_rotx],r0
	inc	rlistptr
	ldb	[rlistptr]		;roty
	sms	[m_roty],r0
	inc	rlistptr
	ldb	[rlistptr]		;rotz
	sms	[m_rotz],r0
	inc	rlistptr
	inc	rlistptr		;shape (+8)

	to	rshapehdrptr
	ldw	[rlistptr]		;shape header
	with	rlistptr
	add	#8			;skip shape (+2) and shady/x/z (+6) -> bigy (+16)

	ldw	[rlistptr]		;bigy
	sms	[m_bigy],r0
	inc	rlistptr
	inc	rlistptr

	ldw	[rlistptr]		;bigx
	sms	[m_bigx],r0
	inc	rlistptr
	inc	rlistptr

	ldw	[rlistptr]		;bigz
	sms	[m_bigz],r0
	move	rzspare,r0
	inc	rlistptr
	inc	rlistptr		; coltab (+22)

.mdraw_cull_and_draw
	ibt	r14,#sh_size
	with	r14
	add	rshapehdrptr
	mgetw	rwork			; rwork (r5) = sh_size (radius)

mdraw_check_frustum
	from	rzspare
	add	rwork
	bmi	.rejectobj		; if (z + radius) < 0 reject
	nop

	from	rwork
	to	r7
	add	rwork			; r7 = rrad * 2

	from	rzspare
	to	r8
	asr				; r8 = m_bigz >> 1

	lms	r2,[m_bigx]
	mtest	r2
	bmi	.xmi			; if (x >= 0)
	nop

	from	r2
	sub	r7
	sub	r8
	bpl	.rejectobj
	nop
	bra	.checky
	nop

.xmi
	from	r7
	not
	inc	r0
	sub	r2
	sub	r8
	bpl	.rejectobj
	nop

.checky
	lms	r2,[m_bigy]
	mtest	r2
	bmi	.ymi			; if (y >= 0)
	nop

	from	r2
	sub	r7
	sub	r8
	bpl	.rejectobj
	nop
	bra	.okobj
	nop

.ymi
	from	r7
	not
	inc	r0
	sub	r2
	sub	r8
	bpl	.rejectobj
	nop
	bra	.okobj
	nop

.rejectobj
	ifne	mario_stats3d
	lm	r0,[m_shapes_notdrawn]
	swap
	inc	r0
	swap
	sm	[m_shapes_notdrawn],r0
	endc
	mlbra	mdraw_nextobj_cached

.okobj
	ibt	rwork,#asf_hitflash!asf_special
	from	rsflags
	and	rwork
	mlbne	mdraw_hf_or_spec

mdraw_normal
	ldw	[rlistptr]
	moves	r0,r0			;sets the sign flag
	bne	.gotcptr2
	nop
	
	ibt	r14,#sh_col_ptr		;store colour ptr
	from	rshapehdrptr
	to	r14
	add	r14
	mgetw	r0
	iwt	rwork,#ID_0_C&WM
	cmp	rwork
	bne	.gotcptr2
	nop
	lm	rwork,[m_defaultID]
	moves	rwork,rwork
	beq	.gotcptr2
	nop
	move	r0,rwork
.gotcptr2
	sms	[m_colourptr],r0
mdraw_gotcptr
	inc	rlistptr
	inc	rlistptr

	ibt	r14,#sh_shift		;store shift
	from	rshapehdrptr
	to	r14
	add	r14
	getb
	sms	[m_shift],r0

	IFEQ	NOLODS
	move	r0,rzspare
	miwt	rwork,1000
	cmp	rwork
	mlbcs	mdraw_check_lods
	ENDC	;NOLODS
mdraw_gotshapehd

	move	r14,rshapehdrptr	; sh_points(+0..1), sh_bank(+2), sh_faces(+3..4)
	mgetwi	r0
	sms	[m_pntptr],r0
	mgetbi	r0
	sms	[m_shapebank],r0
	mgetw	r0
	sms	[m_faceptr],r0

	ldb	[rlistptr]		;expcnt
	inc	rlistptr
	sms	[m_expcnt],r0

	ldb	[rlistptr]		;animframe
	sms	[m_framenum],r0
	inc	rlistptr
	ldb	[rlistptr]
	sms	[m_colframe],r0
	inc	rlistptr

	ldb	[rlistptr]
	sms	[m_depthoffset],r0	; depth cued z offset
	inc	rlistptr

	sub	r0
	ldb	[rlistptr]
	swap
	sms	[m_sprxscroll],r0
	inc	rlistptr		; texture map x

	ldb	[rlistptr]
	swap
	sms	[m_spryscroll],r0
	inc	rlistptr		; texture map y

	lms	r0,[m_faceptr]
	moves	r0,r0
	beq	mdraw_nextobj_cached
	nop

	mcall	mshowobj2
	nop

mdraw_nextobj
	mpop	rlistptr
	to	rlistptr
	ldw	[rlistptr]
	moves	rlistptr,rlistptr
	beq	mdraw_done_show
	nop
	lms	r0,[m_shadowpass]
	lob
	mlbne	mshad_recache
	mlbra	mdraw_recache
mdraw_done_show
	mpop	pc
	mnop		; return to caller

mdraw_nextobj_cached
	mpop	rlistptr
	to	rlistptr
	ldw	[rlistptr]
	moves	rlistptr,rlistptr
	beq	mdraw_done_show
	nop
	lms	r0,[m_shadowpass]
	lob
	mlbne	mshad_recache
	mlbra	mdrawloop

; Out-of-line cold handlers for normal/shadow drawloop

mdraw_hf_or_spec
	ibt	rwork,#asf_hitflash
	from	rsflags
	and	rwork
	bne	.hf
	nop
.spec	miwt	rwork,id_1_c
	sms	[m_colourptr],rwork
	mlbra	mdraw_gotcptr
.spechf	miwt	rwork,red_c
	sms	[m_colourptr],rwork
	mlbra	mdraw_gotcptr
.hf
	ibt	rwork,#asf_ssprite
	from	rsflags
	and	rwork
	beq	.hf_notss
	nop
	lms	r0,[m_shadowpass]
	lob
	mlbeq	mdraw_normal
.hf_notss
	ibt	rwork,#asf_special
	from	rsflags
	and	rwork
	bne	.spechf
	nop
	miwt	rwork,white_c
	sms	[m_colourptr],rwork
	mlbra	mdraw_gotcptr

	IFEQ	NOLODS
mdraw_check_lods
	move	r0,rzspare
	miwt	rwork,3000
	cmp	rwork
	bcs	.simplest
	nop
	miwt	rwork,2000
	cmp	rwork
	bcs	.middle
	nop
	bra	.large
	nop
.simplest
	ibt	r14,#sh_simple3
	from	rshapehdrptr
	to	r14
	add	r14
	mgetw	r0
	moves	r0,r0
	beq	.middle
	nop
	move	rshapehdrptr,r0
	mlbra	mdraw_gotshapehd
.middle	ibt	r14,#sh_simple2
	from	rshapehdrptr
	to	r14
	add	r14
	mgetw	r0
	moves	r0,r0
	beq	.large
	nop
	move	rshapehdrptr,r0
	mlbra	mdraw_gotshapehd
.large	ibt	r14,#sh_simple1
	from	rshapehdrptr
	to	r14
	add	r14
	mgetw	r0
	moves	r0,r0
	beq	.gotshapehd_far
	nop
	move	rshapehdrptr,r0
.gotshapehd_far
	mlbra	mdraw_gotshapehd
	ENDC

mdraw_special
	ibt	rwork,#asf_shadowshape
	from	rsflags
	and	rwork
	mlbne	mdraw_nextobj_cached

	sub	r0
	sms	[m_numpnts],r0

	with	rlistptr
	sub	#3			;rotx (+4)
	ldb	[rlistptr]
	sms	[m_rotx],r0
	inc	rlistptr
	ldb	[rlistptr]
	sms	[m_roty],r0
	inc	rlistptr
	ldb	[rlistptr]
	sms	[m_rotz],r0
	inc	rlistptr
	inc	rlistptr		;shape (+8)

	to	rshapehdrptr
	ldw	[rlistptr]
	with	rlistptr
	add	#8			;bigy (+16)

	ldw	[rlistptr]
	sms	[m_bigy],r0
	inc	rlistptr
	inc	rlistptr
	ldw	[rlistptr]
	sms	[m_bigx],r0
	inc	rlistptr
	inc	rlistptr
	ldw	[rlistptr]
	sms	[m_bigz],r0
	move	rzspare,r0
	inc	rlistptr
	inc	rlistptr		;coltab (+22)

mdraw_shady2_check_part
	miwt	rwork,asf_partobj
	from	rsflags
	and	rwork
	beq	.sp_notpart
	nop

	ibt	r0,#-12
	to	rlistptr
	add	rlistptr
	ldw	[rlistptr]
	sms	[m_numgroups],r0
	inc	rlistptr
	inc	rlistptr		; shady
	ldb	[rlistptr]		; amount
	lob
	sms	[m_groupnum],r0
	inc	rlistptr
	ldb	[rlistptr]		; life
	lob
	sms	[m_grouptab],r0
	inc	rlistptr		; shadx
	ldb	[rlistptr]		; type
	lob
	ibt	rwork,#7
	and	rwork
	bne	.isinit
	nop
	ibt	r0,#-1
.isinit
	sms	[m_numpnts],r0

	lm	r0,[m_particlesON]
	mtest	r0
	beq	.nopart
	nop
	lms	r0,[m_numpnts]
	mtest	r0
	beq	.nopart
	nop
	bmi	.ninit
	nop
	lms	r1,[m_grouptab]
	lms	r2,[m_numgroups]
	lms	r3,[m_groupnum]
	mcall	mmake_particles
	nop
.ninit
	lms	r2,[m_numgroups]
	mcall	mshow_particles
	nop
.nopart
	mlbra	mdraw_nextobj

.sp_notpart
	ibt	rwork,#asf_textobj
	from	rsflags
	and	rwork
	beq	.sp_nottext
	nop

	ldw	[rlistptr]
	sms	[m_shapeptr],r0
	ibt	r0,#mariomsgs>>16
	sms	[m_shapebank],r0

	inc	rlistptr
	inc	rlistptr
	inc	rlistptr
	inc	rlistptr
	inc	rlistptr
	ldb	[rlistptr]		; depth offset = colour
	inc	rlistptr
	to	rwork
	ldb	[rlistptr]		; tscrollx = size (signed)
	with	rwork
	sex
	sms	[m_sprsize],rwork

	ibt	rwork,#15
	cmp	rwork
	bne	.norm
	nop
	from	rzspare
	hib
	lsr
	lsr
	ibt	rwork,#5
	cmp	rwork
	bcc	.daijobu
	nop
	move	r0,rwork
.daijobu
	ibt	rwork,#14
	from	rwork
	sub	r0
.norm
	mcall	msprint
	nop
	mlbra	mdraw_nextobj

.sp_nottext
	ibt	r14,#sh_size
	with	r14
	add	rshapehdrptr
	mgetw	rwork			; rwork = sh_size
	lms	r0,[m_shadowpass]
	lob
	mlbne	mdraw_check_frustum
	sms	[m_spra],rwork		; ssprite skips frustum check!

	; ssprite setup: coltab, shift, pntptr, bank, faceptr, expcnt, anim, col, depth->spr0, tscrollx->sprxscale
	ibt	rwork,#asf_special
	from	rsflags
	and	rwork
	beq	.ss_normcol
	nop
	miwt	r0,id_1_c
	sms	[m_colourptr],r0
	bra	.ss_gotcptr
	nop
.ss_normcol
	ldw	[rlistptr]
	moves	r0,r0
	bne	.ss_gotc2
	nop
	ibt	r14,#sh_col_ptr
	from	rshapehdrptr
	to	r14
	add	r14
	mgetw	r0
	iwt	rwork,#ID_0_C&WM
	cmp	rwork
	bne	.ss_gotc2
	nop
	lm	rwork,[m_defaultID]
	moves	rwork,rwork
	beq	.ss_gotc2
	nop
	move	r0,rwork
.ss_gotc2
	sms	[m_colourptr],r0
.ss_gotcptr
	inc	rlistptr
	inc	rlistptr

	ibt	r14,#sh_shift
	from	rshapehdrptr
	to	r14
	add	r14
	getb
	sms	[m_shift],r0

	move	r14,rshapehdrptr
	mgetwi	r0
	sms	[m_pntptr],r0
	mgetbi	r0
	sms	[m_shapebank],r0
	mgetw	r0
	sms	[m_faceptr],r0

	ldb	[rlistptr]
	inc	rlistptr
	sms	[m_expcnt],r0
	ldb	[rlistptr]
	sms	[m_framenum],r0
	inc	rlistptr
	ldb	[rlistptr]
	sms	[m_colframe],r0
	inc	rlistptr
	ldb	[rlistptr]
	sms	[m_spr0],r0
	inc	rlistptr
	ldb	[rlistptr]
	sex
	sms	[m_sprxscale],r0
	lms	r0,[m_pntptr]
	mtest	r0
	beq	.ss_done
	nop
	mcall	mssprite
	nop
.ss_done
	mlbra	mdraw_nextobj


boostx	=	boostmeterx ; Boost meter X pos
boosty	=	boostmetery ; Boost meter Y pos
boostheight =	boostmeterheight ; Boost meter height

mboostmeter
	mpush	r11


	move	r1,#boostx
	move	r2,#boosty
	move	r3,#40
	move	r4,#boostheight

	move	r0,#$d
	mcall	mdrawbox
	nop

;	move	r1,#boostx+1
;	move	r2,#boosty+1
;	move	r3,#38
;	move	r4,#boostheight-2

;	move	r0,#10
;	mcall	mdrawsolidbox
;	nop


	move	r3,[m_boostanim]
	with	r3
	lob
	move	r0,#36
	cmp	r3
	bge	.iiyo
	nop
	move	r3,r0
.iiyo

	move	r1,#boostx+2
	move	r2,#boosty+2
	move	r4,#boostheight-4

	IFNE shieldboostcolorbox
	move	r0,#7
	ELSEIF
	move	r0,#6
	ENDC
	mcall	mdrawsolidbox
	nop
	

	mpop	pc
	nop




	IFEQ	1
	sub	r0
	cmode
	mcache

	lms	r12,[m_boostanim]
	with	r12
	lob
	miwt	r10,40
	with	r10		;r11=remainder
	sub	r12		;r12=number left

	miwt	r1,22*8
	miwt	r2,22*8

	ibt	r4,#8
.lp
	ibt	r0,#6
	colour
	moves	r3,r10
	beq	.elp2
	nop
.lp2	plot
	dec	r3
	bne	.lp2
	nop
.elp2
	ibt	r0,#5
	colour
	moves	r3,r12
	beq	.elp3
	nop
.lp3	plot
	dec	r3
	bne	.lp3
	nop
.elp3
	ibt	r0,#40
	with	r1
	sub	r0
	inc	r2

	dec	r4
	bne	.lp
	nop

	jmp	r11
	nop

	ENDC

damagex	=	shieldmeterx ; Shield meter (Damage meter) X pos
damagey	=	shieldmetery ; Shield meter (Damage meter) Y pos
damageheight =	shieldmeterheight ; Shield meter (Damage meter) height

mdamagemeter
	mpush	r11

	move	r1,#damagex
	move	r2,#damagey
	move	r3,#40
	move	r4,#damageheight

	move	r0,#$d
	mcall	mdrawbox
	nop

;	move	r1,#damagex+1
;	move	r2,#damagey+1
;	move	r3,#38
;	move	r4,#damageheight-2

;	move	r0,#1
;	mcall	mdrawsolidbox
;	nop

	move	r3,[m_damage]
	with	r3
	lob
	move	r0,#36
	cmp	r3
	bge	.iiyo
	nop
	move	r3,r0
.iiyo

	move	r1,#damagex+2
	move	r2,#damagey+2
	move	r4,#damageheight-4

	IFNE	shieldboostcolorbox
	move	r0,#4
	ELSEIF
	; if wireframe shield activated:
	move	r0,[m_shieldup]	; load m_shieldup into r0
	lob	; test lo byte (the half that the 65816 writes to in calcmeters) and set flags; is the lo byte != 0?
	beq	.nowireframe	; no, do not change meter color
	nop	; nop to prevent below instruction from being executed after branching
	move	r0,#7	; yes!
	bra	.pickedcolor	; all done
	nop
.nowireframe	; if shieldup flag not set
	move	r0,#2	; use normal meter color
.pickedcolor
	ENDC
	mcall	mdrawsolidbox	; draw the shield bar
	nop

	mpop	pc
	nop


	IFEQ	1
	lms	r12,[m_damage]
	with	r12
	lob
	miwt	r10,40
	with	r10		;r11=remainder
	sub	r12		;r12=number left

	miwt	r1,8
	miwt	r2,22*8

	ibt	r4,#8
.lp
	ibt	r0,#2
	colour
	moves	r3,r12
	beq	.elp2
	nop
.lp2	plot
	dec	r3
	bne	.lp2
	nop
.elp2
	ibt	r0,#1
	colour
	moves	r3,r10
	beq	.elp3
	nop
.lp3	plot
	dec	r3
	bne	.lp3
	nop
.elp3
	ibt	r0,#40
	with	r1
	sub	r0
	inc	r2

	dec	r4
	bne	.lp
	nop

	jmp	r11
	nop

	ENDC


;- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
; m_bossmaxHP is the maximum
; m_bossHP is the current

mdrawbossHP
	mpush	r11

	move	r0,[m_bossmaxHP]
	add	#10
	to	r1
	lob

	move	r0,[m_bossHP]
	lob
	cmp	r1
	bcc	.nowt
	nop
	ibt	r0,#0
	sms	[m_bossHP],r0
.nowt

	move	r0,[m_bossmaxHP]
	to	r3
	lob
	beq	.nodraw
	nop
	bpl	.nodiv2
	nop
	with	r3
	lsr
.nodiv2

	inc	r3
	inc	r3
	inc	r3
	inc	r3

	move	r4,#6

	move	r0,#gameNum_col*8-2
	to	r1	;set as X position
	sub	r3

	move	r2,#2 ;Y

	move	r5,r1
	move	r6,r2		; store x,y

	move	r0,#14		; colour of outer box
	mcall	mdrawbox
	nop

	move	r1,r5
	move	r2,r6

	inc	r1
	inc	r1
	inc	r2
	inc	r2

	move	r0,[m_bossHP]
	to	r3
	lob
	move	r0,[m_bossmaxHP]
	lob
	bpl	.nodiv2_2
	nop
	with	r3
	lsr	r3
.nodiv2_2
	move	r4,#2
	move	r0,#2
	mcall	mdrawsolidbox
	nop
.nodraw
	sub	r0
	move	[m_bossHP],r0

	mpop	pc
	nop

;- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
; r0    = colour
; r1,r2 = x,y
; r3,r4 = width,height
; r3/r5-r10/r14 unchanged
; ----- returns:
; r1/r2 point to the next row
; r4 returns as 0

mdrawsolidbox
;	mcache
;	colour		; set the colour

	moves	r3,r3
	beq	.nobox
;	nop
	colour		; set the colour
	moves	r4,r4
	beq	.nobox
	nop

	mcache
.nextrow
	moves	r12,r3
	move	r13,r15
	loop		; draw the bottom line
	plot

	with	r1
	sub	r3

	dec	r4

	bne	.nextrow
	inc	r2


.nobox	jmp	r11
	nop


;- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
; r0 	= colour
; r1,r2 = x,y
; r3,r4 = width,height
; r3-r10/r14 unchanged
mdrawbox
	mcache
	colour		; set the colour

	move	r12,r3	; width
	move	r13,r15
	loop		; draw the top line
	plot

	move	r12,r4
	dec	r12
	dec	r12	; height-2
	move	r13,r15
; vertical line loop
	inc	r2	; inc y
	with	r1
	sub	r3
	plot		; plot left side
	with	r1
	add	r3
	dec	r1
	dec	r1
	loop
	plot

	with	r1
	sub	r3	; subtract width from x
	inc	r2

	move	r12,r3	; width
	move	r13,r15
	loop		; draw the bottom line
	plot


	jmp	r11
	nop

;- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
; r0 = colour
; r1,r2 = x,y
; r3 = width
; r3-r10/r14 unchanged
mdrawhorzline
;	colour
	mcache
	moves	r12,r3
	beq	.noloop
;	nop
	colour
	move	r13,r15
	loop		; draw the bottom line
	plot

.noloop
	jmp	r11
	nop


planBMPSZ	equ	16*16*64

mclrmapscreen
	sub	r0
	miwt	r1,bitmap1+bitmapbase
	miwt	r12,planbmpsz/2
	mcache
	move	r13,r15
	stw	[r1]
	inc	r1
	loop
	inc	r1

	stop
	nop

pepperscreensize	=	16*24*32

mclrpepperscreen
	sub	r0
	miwt	r1,bitmap1+bitmapbase
	miwt	r12,pepperscreensize/2
	mcache
	move	r13,r15
	stw	[r1]
	inc	r1
	loop
	inc	r1

	stop
	nop

mclrbitmaps	; clear the second half of the bitmap
	sub	r0
	miwt	r1,bitmap1+gametranlen1
	miwt	r12,gametranlen2/32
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

	jmp	r11
	nop


mclrbitmaps2	; clear the first half of the bitmap, called from trans
	lms	r0,[m_clrbitmaps]
	lob
	beq	.noclr
	nop
	sub	r0
	miwt	r1,bitmap1
	miwt	r12,gametranlen1/32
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
.noclr
	stop
	nop


mclrbitmaps3	; clear the second half of the bitmap
	lms	r0,[m_clrbitmaps]
	lob
	beq	.noclr
	nop
	sub	r0
	miwt	r1,bitmap1+gametranlen1
	miwt	r12,gametranlen2/32
	bra	.clr3_cache
	nop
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
.clr3_cache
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
.noclr
	stop
	nop






basetunnely	=	60
zmax		=	4000
stepsize	=	60


moffsetsize	equ	4000/4


rx		equr	1
ry		equr	2
rz		equr	3
rlasty		equr	4
routcode	equr	5
rptr		equr	6
rtog		equr	7

mtunnelv
	sub	r0
	ramb
	iwt	rx,#0
	iwt	ry,#basetunnely
	iwt	rz,#zmax
	mcall	mprojectpnt
	nop
	iwt	r0,#32
	with	ry
	add	r0
	move	rlasty,ry

	iwt	rz,#zmax-stepsize
;;---	iwt	rptr,#m_tunvoffsets&WM
	iwt	r10,#m_stack&WM
	mcache
.lp
	iwt	rx,#0		;just the y component is needed
	iwt	ry,#basetunnely
	mpush	rtog
	mpush	rptr
	mpush	rlasty
	mpush	rz
	mcall	mprojectpnt	;project the point
	nop
	iwt	r0,#32		;y = 96-192
	with	ry
	add	r0		;y = 128-224
	mpop	rz
	mpop	rlasty
	mpop	rptr
	mpop	rtog

	from	ry		;get difference between this and last frame
	sub	rlasty
	beq	.skip		;we don't want to stop HDMA so skip this line
	nop
	move	rlasty,ry	;last frame=this frame
	stb	[rptr]		;store it
	inc	rptr

	with	rtog
	xor	#1
	bne	.2
	nop
	sub	r0
	bra	.d
	nop
.2	iwt	r0,#256		;add 128
.d
	stb	[rptr]		;store it low byte, high byte
	inc	rptr
	swap
	stb	[rptr]
	inc	rptr
.skip
	iwt	r0,#stepsize	;subtract the step size from the z
	with	rz
	sub	r0
	bmi	.end		;if it is not behind, continue
	nop
;;---	iwt	r0,#(m_tunvoffsets+224*3)&WM
	cmp	rptr
	bmi	.lp
	nop

.end
	sub	r0
	stb	[rptr]
	inc	rptr
	stb	[rptr]
	inc	rptr
	stb	[rptr]
	inc	rptr
	stop
	nop


;--------------------------------------------------------------
; MALLROTZSORT
; This routine rotates and z sorts all the DL blocks

rsumhi	equr	r0	;8
rdlptr	equr	r9
rptr	equr	r8
rzptr	equr	r7

rtemp	equr	r1
rtemp2	equr	r2
rtemp3	equr	r3
rtemp4	equr	r4
rtemp5	equr	r5
rx	equr	r1
ry	equr	r2
rz	equr	r3

mldi	macro	[reg,offset]
	ibt	rptr,#{offset}&127
	with	rptr
	add	rdlptr
	IFNE	{reg}
	to	{reg}
	ENDC
	IFC	"\0","W"
	ldw	[rptr]
	ELSEIF
	ldb	[rptr]
	ENDC
	endm


msti	macro	[offset,reg]
	ibt	rptr,#{offset}&127
	with	rptr
	add	rdlptr
	IFNE	{reg}
	from	{reg}
	ENDC
	IFC	"\0","W"
	stw	[rptr]
	ELSEIF
	stb	[rptr]
	ENDC
	endm

;- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
mallrotzsort

; clear the first ptr
	sub	r0
	sm	[m_dlptr],r0

	iwt	rdlptr,#m_drawlist&WM

	lms	r12,[m_numshapes]
	with	r12
	lob
	bne	.noret
	nop
	stop
	nop
.noret
	sub	r0
	sms	[m_has_shadows],r0
	ibt	r11,#0
	lm	r0,[m_pfm]
	mibt	r1,pfm_shadows
	and	r1
	beq	.shad_off
	nop
	ibt	r11,#asf_shadow
.shad_off
	lms	r10,[m_wmat11]
	mcache
	move	r13,r15
.sortloop
	mldi.b	rtemp4,dl_sflags
	ibt	r0,#asf_shadow!asf_shadowshape
	and	rtemp4
	beq	.noshadrot
	nop
	sms	[m_has_shadows],r0
	from	r11
	and	rtemp4
	beq	.noshadrot
	nop

; rotate shadow's coordinates
	mldi.w	rx,dl_x
	lm	r0,[m_shadowheight]
	lms	ry,[m_viewposy]
	to	ry
	sub	ry
	mldi.w	rz,dl_z

	mdotprod16mq	m_wmat11,m_wmat21,m_wmat31
	msti.w	dl_shadx,rsumhi
	mdotprod16mq	m_wmat12,m_wmat22,m_wmat32
	msti.w	dl_shady,rsumhi
	mdotprod16mq	m_wmat13,m_wmat23,m_wmat33
	msti.w	dl_shadz,rsumhi

.noshadrot
; rotate shape's coordinates (dl_y=+16, dl_x=+18, dl_z=+20 consecutive)
	ibt	rptr,#dl_y
	with	rptr
	add	rdlptr
	to	ry
	mldwi	rptr			; ry = dl_y, rptr -> dl_x
	to	rx
	mldwi	rptr			; rx = dl_x, rptr -> dl_z
	to	rz
	ldw	[rptr]			; rz = dl_z

	mdotprod16mq	m_wmat12,m_wmat22,m_wmat32
	with	rptr
	sub	#4			; rptr -> dl_y
	mstwi	rptr			; store y', rptr -> dl_x

	; x' = rx*r10 (wmat11) + ry*wmat21 + rz*wmat31
	move	r6,r10
	from	rx
	fmult
	to	r5
	rol
	lms	r6,[m_wmat21]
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
	mstwi	rptr			; store x', rptr -> dl_z

	mdotprod16mq	m_wmat13,m_wmat23,m_wmat33
	stw	[rptr]			; store z'
	move	rz,r0			; preserve z' for sortz below

	ibt	rtemp,#asf_shadowshape
	from	rtemp4
	and	rtemp
	beq	.notfakeshadow
	nop

	mldi.w	r0,dl_x
	msti.w	dl_shadx,r0
	mldi.w	r0,dl_y
	msti.w	dl_shady,r0
	msti.w	dl_shadz,rz
.notfakeshadow

; now to z sort it (sh_sortz pre-added to dl_sortz in marioshowview -> zero ROM reads)
; rz already holds dl_z

	mldi.w	r0,dl_sortz
	to	rtemp
	add	rz		; rtemp = dl_z + (dl_sortz + sh_sortz)
; rtemp = sort z of shape

	ibt	rtemp2,#0	; last pointer
	lm	rzptr,[m_dlptr]
	moves	rzptr,rzptr
	bne	.zsortit
	nop
	sm	[m_dlptr],rdlptr
	move	rzptr,rtemp2
	bra	.setit
	nop
.zsortit
	inc	rzptr
.zsortit2
	inc	rzptr
	movew	r0,[rzptr]
	dec	rzptr
	dec	r0
	cmp	rtemp		; compare with sort z of current shape
	bpl	.notyet
	dec	rzptr

	moves	rtemp2,rtemp2
	bne	.notfirst	; insert right at beginning?
	nop

	sm	[m_dlptr],rdlptr
	bra	.setit
	nop

.notfirst
	movew	[rtemp2],rdlptr
	bra	.setit
	nop
.notyet

	move	rtemp2,rzptr
	movew	rzptr,[rzptr]
	moves	rzptr,rzptr	; rzptr = rzptr->next
	bne	.zsortit
	nop
;	inc	rzptr		; crashes if use .zsortit2

; add to end of list
	bra	.notfirst
	nop

.setit	msti.w	dl_sortz,rtemp	; store the sort z of the shape
	msti.w	dl_next,rzptr	; store the next pointer to rtemp2

	ibt	r0,#dl_sizeof
	to	rdlptr
	add	rdlptr

	loop
	nop

	stop
	nop





