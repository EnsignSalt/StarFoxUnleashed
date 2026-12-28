******************************************************
**  entry:
**	m_txtdata has ptr to line of text
**	m_x1 = position to print text
**	m_y1 = position to print text
**  exit:
**	m_y1 = last line plotted to
**

fonthgt		equ	12
spacewid	equ	5

m_lastspace	equ	m_spra
m_lastlen	equ	m_sprb
m_lastnumchars equ	m_sprc
m_lasttrans	equ	m_sprd
m_lastwidth	equ	m_sprxmin

m_linewrap	equ	m_sprbank
m_linetrn	equ	m_sprxmax
m_linewid	equ	m_sprymin

m_txtdata	equ	m_sprymax

m_textrightclip	equ	m_sprx

m_widthst	equ	m_rotpnts
m_transst	equ	m_rotpnts+512
m_totalchars	equ	m_sprxscale
m_lastchar	equ	m_spryscale


rnumchars	equr	10	;vars used by both routines

rtransptr	equr	3	;vars for get line length routine
rwidthptr	equr	4
rtransst	equr	5
rwidthst	equr	6
rlinelen	equr	7
rspare	equr	8

rtransptr	equr	3	;vars used by print routine
rwidthptr	equr	4
rfontptr	equr	5
rwidthval	equr	6
rwidthbak	equr	7
rspare2	equr	8
rxbak	equr	9

msprintstr
	ibt	r0,#fontdata>>16
	romb
	sub	r0
	ramb
	cmode

	lms	r1,[m_x1]
	iwt	r0,#friendmsgrighttextclip+1
	IFNE	FULL_RES_256X224
	lms	r14,[m_fullres]
	with	r14
	lob
	beq	.msr_192
	nop
	iwt	r0,#friendmsgrighttextclip+1+16
.msr_192
	ENDC
	IFNE	MODE3_256X224_8BPP
	lms	r14,[m_mode3]
	with	r14
	lob
	beq	.msr_m3
	nop
	iwt	r0,#friendmsgrighttextclip+1+16
.msr_m3
	ENDC
	IFNE	HIRES_512X384
	lms	r14,[m_hires]
	with	r14
	lob
	beq	.msr_h5
	nop
	iwt	r0,#108			; fixed 1x vanilla width (216 hi-res px, identical wrap Pass A & B!)
	bra	.msr_setclip
	nop
.msr_h5
	ENDC
	sub	r1
.msr_setclip
	sms	[m_textrightclip],r0

	lms	r14,[m_txtdata]
	ibt	r0,#9

	bra	mprintstrin2
	nop

mgprintstr
	ibt	r0,#fontdata>>16
	romb
	sub	r0
	ramb
	cmode

	lms	r1,[m_x1]

	lms	r0,[m_textrightclip]
	sub	r1
	sms	[m_textrightclip],r0

	lm	r0,[m_textcolour]
	lob
	IFNE	MODE3_256X224_8BPP
	lms	r14,[m_mode3]
	with	r14
	lob
	beq	.mgp_m3
	nop
	ibt	r14,#$70
	or	r14
.mgp_m3
	ENDC
	colour

	lms	r14,[m_txtdata]
	inc	r14

	bra	mprintstrin3
	nop


mfprintstr
	ibt	r0,#fontdata>>16
	romb
	sub	r0
	ramb
	cmode

	lms	r1,[m_x1]
	iwt	r0,#friendmsgrighttextclip
	IFNE	FULL_RES_256X224
	lms	r14,[m_fullres]
	with	r14
	lob
	beq	.mfr_192
	nop
	iwt	r0,#friendmsgrighttextclip+16
.mfr_192
	ENDC
	IFNE	MODE3_256X224_8BPP
	lms	r14,[m_mode3]
	with	r14
	lob
	beq	.mfr_m3
	nop
	iwt	r0,#friendmsgrighttextclip+16
.mfr_m3
	ENDC
	IFNE	HIRES_512X384
	lms	r14,[m_hires]
	with	r14
	lob
	beq	.mfr_h5
	nop
	iwt	r0,#108			; fixed 1x vanilla width (216 hi-res px, identical wrap Pass A & B!)
	bra	.mfr_setclip
	nop
.mfr_h5
	ENDC
	sub	r1
.mfr_setclip
	sms	[m_textrightclip],r0

	bra	mprintstrin
	nop

mprintclippedstr
	ibt	r0,#fontdata>>16
	romb
	sub	r0
	ramb
	cmode

	bra	mprintstrin
	nop

	IFNE	HALF_RES_30FPS
msprintclippedstr
	ibt	r0,#fontdata>>16
	romb
	sub	r0
	ramb
	cmode

	lms	r14,[m_txtdata]
	ibt	r0,#9
	bra	mprintstrin2
	nop
	ENDC


mprintstr
	ibt	r0,#fontdata>>16
	romb
	sub	r0
	ramb
	cmode

	IFNE	WIDE_256
	lms	r0,[m_xright]
	inc	r0
	ELSEIF
	iwt	r0,#224
	ENDC
	sms	[m_textrightclip],r0

mprintstrin
	lms	r14,[m_txtdata]	;1st byte is colour
	getb
mprintstrin2
	inc	r14
	lob
	IFNE	MODE3_256X224_8BPP
	lms	r2,[m_mode3]
	with	r2
	lob
	beq	.mps_m3
	nop
	ibt	r2,#$70
	or	r2
.mps_m3
	ENDC
	colour

	ibt	r0,#-1
	sms	[m_totalchars],r0

mprintstrin3
 
	lms	r2,[m_y1]		;set initial y
	IFNE	HALF_RES_30FPS
	lms	r0,[m_halfres]
	lob
	beq	.mprt_y192
	nop
	with	r2
	lsr
.mprt_y192
	ENDC

	sub	r0
	sms	[m_lastchar],r0

	iwt	rtransptr,#(font0trn-32)&WM
	iwt	rwidthptr,#(font0wid)&WM
	sms	[m_lastspace],r14
	sms	[m_lastwidth],rwidthptr
	sms	[m_lasttrans],rtransptr

.wrap	mcall	mgetlinelen
	nop

	moves	rnumchars,rnumchars
	mlbeq	.ok

	lms	r1,[m_x1]		;calculate centering

	iwt	rtransptr,#m_transst&WM
	iwt	rwidthptr,#m_widthst&WM
	iwt	rfontptr,#font0fon&WM
	move	rxbak,r1

	mcache
.mainloop
	lms	r0,[m_totalchars]
	moves	r0,r0
	bne	.dontstop
	nop
	ldb	[rtransptr]
	lob
	sms	[m_lastchar],r0
	IFNE	HALF_RES_30FPS!HIRES_512X384
	mlbra	.ok
	ELSEIF
	bra	.ok
	nop
	ENDC
.dontstop
	nop
	dec	r0
	sms	[m_totalchars],r0
	ldb	[rtransptr]
	inc	rtransptr		;r0 has char
	lob
	bne	.charok
	nop
	with	r9
	add	#spacewid
	IFNE	HIRES_512X384
	lms	r0,[m_hires]
	lob
	beq	.spc_noh5
	nop
	with	r9
	add	#spacewid		; 2x space width in 512px Mode 5!
.spc_noh5
	ENDC
	inc	rwidthptr
	dec	rnumchars
	bra	.mainloop
	nop
.charok
	umult	#12		;*12
	add	r0		;==*24
	from	rfontptr
	to	r14
	add	r0		;r14 has address of font

	to	rwidthval
	ldb	[rwidthptr]
	inc	rwidthptr

	moves	rwidthval,rwidthval
	IFNE	HALF_RES_30FPS
	beq	.nodraw_zero
	nop
	lms	r0,[m_halfres]
	lob
	beq	.char_192
	nop

	move	rwidthbak,rwidthval	;draw half-res 6px char (2x row OR)
	ibt	r12,#fonthgt/2
	move	r13,r15

	getb
	inc	r14
	getbh
	inc	r14
	move	r8,r0
	getb
	inc	r14
	getbh
	inc	r14
	or	r8
	beq	.rowdone_hr
	move	r1,rxbak
.xloop_hr
	add	r0
	bcc	.noplot_hr
	nop
	plot
	bne	.xloop_hr
	nop
	bra	.rowdone_hr
	nop
.noplot_hr
	bra	.xloop_hr
	inc	r1
.rowdone_hr
	loop
	inc	r2

	with	r2
	sub	#fonthgt/2
	bra	.nodraw_zero
	nop
.char_192
	ELSEIF
	beq	.nodraw
	nop
	ENDC

	IFNE	HIRES_512X384
	lms	r0,[m_hires]
	lob
	beq	.char_noh5
	nop
	move	rwidthbak,rwidthval	; Mode 5 512px: 2x horizontal doubling + [0..255] pass clip!
	ibt	r12,#fonthgt
	move	r13,r15
	getb
	inc	r14
	getbh
	inc	r14
	moves	r0,r0
	beq	.rowdone_h5
	move	r1,rxbak
.xloop_h5
	add	r0
	bcc	.noplot_h5
	nop
	move	r8,r0
	from	r1
	hib
	bne	.skp1_h5
	nop
	plot
	bra	.p2_h5
	nop
.skp1_h5
	inc	r1
.p2_h5
	from	r1
	hib
	bne	.skp2_h5
	nop
	plot
	bra	.nxt_h5
	nop
.skp2_h5
	inc	r1
.nxt_h5
	moves	r0,r8
	bne	.xloop_h5
	nop
	bra	.rowdone_h5
	nop
.noplot_h5
	inc	r1
	bra	.xloop_h5
	inc	r1
.rowdone_h5
	loop
	inc	r2
	with	r2
	sub	#fonthgt
	with	rxbak
	add	rwidthbak
	with	rxbak
	add	rwidthbak
	mlbra	.zero
.char_noh5
	ENDC
	move	rwidthbak,rwidthval	;draw char to screen
	ibt	r12,#fonthgt
	move	r13,r15

	getb
	inc	r14
	getbh
	inc	r14
	moves	r0,r0
	beq	.rowdone
	move	r1,rxbak
.xloop
	add	r0
	bcc	.noplot
	nop
	plot
	bne	.xloop
	nop
	bra	.rowdone
	nop
.noplot
	bra	.xloop
	inc	r1
.rowdone
	loop
	inc	r2

.nodraw
	with	r2
	sub	#fonthgt
.nodraw_zero
	with	rxbak
	add	rwidthbak
.zero
	dec	rnumchars
	IFNE	HALF_RES_30FPS!HIRES_512X384
	beq	.chk_wrap
	nop
	mlbra	.mainloop
.chk_wrap
	ELSEIF
	bne	.mainloop
	nop
	ENDC

	lms	r14,[m_linewrap]
	moves	r14,r14
	beq	.ok
	nop
	IFNE	HALF_RES_30FPS
	lms	r0,[m_halfres]
	lob
	beq	.wrap_192
	nop
	with	r2
	add	#(fonthgt/2)+1
	bra	.wrap_go
	nop
.wrap_192
	ENDC
	with	r2
	add	#fonthgt+1
.wrap_go
	iwt	r15,#.wrap&WM
	nop
.ok
	mrpix
	stop
	nop





;* Copy line of text from ROM to mario ram, storing widths and trans values.
;* Also detect for line wrap etc.
mgetlinelen
	lms	r14,[m_lastspace]
	lms	rtransptr,[m_lasttrans]
	lms	rwidthptr,[m_lastwidth]

	iwt	rtransst,#m_transst&WM
	iwt	rwidthst,#m_widthst&WM
	ibt	rlinelen,#0
	sms	[m_linewrap],rlinelen
	ibt	rnumchars,#0	;num chars to be printed
	mcache
.copy	getb
	lob
	bne	.charok		;char 0 = end of text
	inc	r14
	jmp	r11
	nop
.charok

	lms	rspare,[m_textrightclip]
	with	rspare
	cmp	rlinelen
	bcs	.notwrap
	nop
	lms	r14,[m_lastspace]
	lms	rtransptr,[m_lasttrans]
	lms	rwidthptr,[m_lastwidth]
	lms	rnumchars,[m_lastnumchars]
	lms	rlinelen,[m_lastlen]
	sms	[m_linewrap],r14
	sms	[m_linetrn],rtransptr
	sms	[m_linewid],rwidthptr
	jmp	r11
	nop
.notwrap
	ibt	rspare,#32		;check for space
	cmp	rspare
	bne	.notspace
	nop
	sms	[m_lastspace],r14
	sms	[m_lasttrans],rtransptr
	sms	[m_lastwidth],rwidthptr
	sms	[m_lastnumchars],rnumchars
	sms	[m_lastlen],rlinelen
.notspace
	move	rspare,r14		;get translation value to r0
	from	rtransptr
	to	r14
	add	r0		;r14 has ptr to trn. val.
	getb			;r0 has trans value of char
	stb	[rtransst]		;store trans
	inc	rtransst

	from	rwidthptr
	to	r14
	add	r0		;r14 has ptr to width of char
	getb			;r0 has width of char
	with	rlinelen		;add to total line length
	add	r0
	stb	[rwidthst]		;store width
	inc	rwidthst
	move	r14,rspare		;restore r14

	inc	rnumchars		;numchars=numchars+1
	iwt	r15,#.copy&WM
	nop



;---------------------------------------------------------------------------------------------------------------------
;X1,Y1=position    XP2=VALUE
mshowpercgraph
	ibt	r0,#14
	lms	r1,[m_x1]
	lms	r2,[m_y1]
	iwt	r3,#100+4
	IFNE	HALF_RES_30FPS
	lms	r4,[m_halfres]
	with	r4
	lob
	beq	.mpg_192o
	nop
	with	r2
	lsr
	iwt	r4,#6
	bra	.mpg_box
	nop
.mpg_192o
	ENDC
	iwt	r4,#8+4
.mpg_box
	mcall	mdrawbox
	nop

	ibt	r0,#7
	lms	r1,[m_x1]
	inc	r1
	inc	r1
	lms	r2,[m_y1]
	IFNE	HALF_RES_30FPS
	lms	r4,[m_halfres]
	with	r4
	lob
	beq	.mpg_192i
	nop
	with	r2
	lsr
	inc	r2
	iwt	r4,#4
	bra	.mpg_sol
	nop
.mpg_192i
	inc	r2
	inc	r2
	iwt	r4,#8
.mpg_sol
	lms	r3,[m_xp2]
	ELSEIF
	inc	r2
	inc	r2
	lms	r3,[m_xp2]
	iwt	r4,#8
	ENDC
	mcall	mdrawsolidbox
	nop

	mrpix

	stop
	nop


;calculates the percentage of m_x1 to m_y1 and stops with result in m_x1
mcalcperc
	lms	r0,[m_x1]
	ibt	r2,#100
	to	r4
	mult	r2
	sub	r0
	lms	r6,[m_y1]
	mcall	mdivu3216
	nop
	sms	[m_x1],r4
	stop
	nop

mkrisdivu3115
	sub	r0
	lms	r4,[m_x1]
	lms	r6,[m_y1]
	mcall	mdivu3115
	nop
	sms	[m_x1],r4
	stop
	nop


;nearly the same as prtdec, but does an x justify
mprtperc
	lms	r4,[m_z1]

	ibt	r3,#100
	with	r3
	cmp	r4
	beq	.do
	nop
	bge	.ok2
	nop
.do	lms	r0,[m_x1]
	sub	#8
	sms	[m_x1],r0
	bra	.ok
	nop
.ok2
	ibt	r3,#9
	with	r3
	cmp	r4
	blt	.ok
	nop
	lms	r0,[m_x1]
	add	#8
	sms	[m_x1],r0
.ok	mcall	mprtdec
	nop
	stop
	nop



;calls mprtdec and then stops
mprtdecstop
	mcall	mprtdec
	nop
	stop
	nop

;prints a decimal number in m_z1 at m_x1,m_y1 and returns
mprtdec
	move	r10,r11
	sub	r0
	cmode
	ibt	r0,#14
	IFNE	MODE3_256X224_8BPP
	lms	r3,[m_mode3]
	with	r3
	lob
	beq	.mpd_m3
	nop
	ibt	r0,#$7e		; Bank 7 pal3d white
.mpd_m3
	ENDC
	colour
	mcache

	ibt	r0,#fontdata>>16
	romb

	sub	r0
	lms	r3,[m_z1]
	ibt	r4,#100
	ibt	r5,#0
.lp	with	r3
	sub	r4
	bpl	.lp
	inc	r0
	with	r3
	add	r4
	sms	[m_z1],r3
	dec	r0
	beq	.skip100
	nop
	mcall	mprtnum
	nop
	inc	r5
.skip100
	sub	r0
	lms	r3,[m_z1]
	ibt	r4,#10
.lp2	with	r3
	sub	r4
	bpl	.lp2
	inc	r0
	with	r3
	add	r4
	sms	[m_z1],r3
	dec	r0
	bne	.prt
	nop
	mtest	r5
	beq	.skip10
	nop
.prt	mcall	mprtnum
	nop
.skip10
	sub	r0
	lms	r3,[m_z1]
	ibt	r4,#1
.lp3	dec	r3
	bpl	.lp3
	inc	r0
	dec	r0
	mcall	mprtnum
	nop

	mrpix
	jmp	r10
	nop


mprt2zeros ; Print 2 0s
	sub	r0 ; Subtract from r0
	mcall	mprtnum ; Print digit
	nop ; No operation
	sub	r0 ; Subtract from r0
	mcall	mprtnum ; Print digit
	nop ; Subtract from r0
	stop ; Stop MARIO chip
	nop ; No operation

;print one digit in r0
mprtnum
	miwt	r14,font0fon&WM
	mult	#12
	add	r0
	with	r14
	add	r0		;r14=ptr to font data

	lms	r1,[m_x1]
	lms	r2,[m_y1]

	IFNE	HALF_RES_30FPS
	lms	r0,[m_halfres]
	lob
	beq	.mpn_192
	nop
	with	r2
	lsr
	sub	r0
	ibt	r12,#(fonthgt/2)+1
	move	r13,r15
	ibt	r3,#15
.xloop_hr
	add	r0
	bcc	.noplot_hr
	nop
	plot
	dec	r1
.noplot_hr
	dec	r3
	bne	.xloop_hr
	inc	r1

	getb
	inc	r14
	getbh
	inc	r14
	move	r4,r0
	getb
	inc	r14
	getbh
	inc	r14
	or	r4

	lms	r1,[m_x1]
	loop
	inc	r2
	bra	.mpn_advx
	nop
.mpn_192
	ENDC
	sub	r0
	ibt	r12,#fonthgt+1
	move	r13,r15
	ibt	r3,#15
.xloop	add	r0
	bcc	.noplot
	nop
	plot
	dec	r1
.noplot	dec	r3
	bne	.xloop
	inc	r1

	getb			;get new byte
	inc	r14
	getbh			;get new byte
	inc	r14

	lms	r1,[m_x1]
	loop
	inc	r2

.mpn_advx
	with	r1
	add	#8
	sms	[m_x1],r1

	jmp	r11
	nop


mshowteammate
	lms	r0,[m_z1]
	lob
	beq	.dead
	nop

	sub	r0
	cmode

	ibt	r0,#14
	lms	r1,[m_x1]
	lms	r2,[m_y1]
	iwt	r3,#40+4
	IFNE	HALF_RES_30FPS
	lms	r4,[m_halfres]
	with	r4
	lob
	beq	.mst_192o
	nop
	with	r2
	lsr
	iwt	r4,#6
	bra	.mst_box
	nop
.mst_192o
	ENDC
	iwt	r4,#8+4
.mst_box
	mcall	mdrawbox
	nop

	ibt	r0,#2
	lms	r1,[m_x1]
	inc	r1
	inc	r1
	lms	r2,[m_y1]
	IFNE	HALF_RES_30FPS
	lms	r4,[m_halfres]
	with	r4
	lob
	beq	.mst_192i
	nop
	with	r2
	lsr
	inc	r2
	iwt	r4,#4
	bra	.mst_sol
	nop
.mst_192i
	inc	r2
	inc	r2
	iwt	r4,#8
.mst_sol
	lms	r3,[m_z1]
	ELSEIF
	inc	r2
	inc	r2
	lms	r3,[m_z1]
	iwt	r4,#8
	ENDC
	mcall	mdrawsolidbox
	nop

	mrpix
.dead
	stop
	nop


mshowteammate2

	sub	r0
	cmode

	ibt	r0,#14
	lms	r1,[m_x1]
	lms	r2,[m_y1]
	iwt	r3,#40+4
	IFNE	HIRES_512X384
	lms	r4,[m_hires]
	with	r4
	lob
	beq	.mst2_h5o
	nop
	iwt	r3,#68+4
.mst2_h5o
	ENDC
	IFNE	HALF_RES_30FPS
	lms	r4,[m_halfres]
	with	r4
	lob
	beq	.mst2_192o
	nop
	with	r2
	lsr
	iwt	r4,#6
	bra	.mst2_box
	nop
.mst2_192o
	ENDC
	iwt	r4,#8+4
.mst2_box
	mcall	mdrawbox
	nop

	lms	r1,[m_x1]
	inc	r1
	inc	r1
	lms	r2,[m_y1]
	IFNE	HALF_RES_30FPS
	lms	r3,[m_z1]
	from	r3
	lob
	beq	.dead
	nop
	lms	r4,[m_halfres]
	with	r4
	lob
	beq	.mst2_192i
	nop
	with	r2
	lsr
	inc	r2
	iwt	r4,#4
	bra	.mst2_sol
	nop
.mst2_192i
	inc	r2
	inc	r2
	iwt	r4,#8
.mst2_sol
	ibt	r0,#2
	ELSEIF
	inc	r2
	inc	r2
	lms	r3,[m_z1]
	from	r3
	lob
	beq	.dead
	nop
	IFNE	HIRES_512X384
	lms	r4,[m_hires]
	with	r4
	lob
	beq	.mst2_h5i
	nop
	from	r3
	lsr
	add	r3			; 1.5x friend HP width (0..60 <= 68, fits Pass A!)
	move	r3,r0
.mst2_h5i
	ENDC
	ibt	r0,#2
	iwt	r4,#8
	ENDC
	mcall	mdrawsolidbox
	nop

	mrpix
.dead
	stop
	nop








