
	include	INC\header.inc

	incpublics	EXT\incbins.ext


	bank	18
msprites1	incbinfile	msprites\tex_01.bin
mworldspr	equ	msprites1
	bankend	18

	bank	19
	IFEQ	GERMAN
msprites2	incbinfile	msprites\tex_23.bin
	ELSEIF
msprites2	incbinfile	msprites\tex_23_a.bin
	ENDC
	bankend	19

	bank	20
	incfile	MARIO\mdata.mc
msprites3
	inccru	bgdemoccr,data\demo.ccr
	inccru	bgdemopcr,data\demo.pcr
	inccru	bgholeaccr,data\hole-a.ccr
	inccru	bgbccr,data\b.ccr
	inccru	bgbpcr,data\b.pcr

	IFEQ	german
	inccru	sprites,data\obj-1.ccr
	ELSEIF
	inccru	sprites,data\obj-1-g.ccr
	ENDC

	inccru	bgetestccr,data\e-test.ccr
	inccru	bgetestpcr,data\e-test.pcr
	inccru	bgetest2ccr,data\e-test2.ccr
	inccru	bgetest2pcr,data\e-test2.pcr

	IFEQ	german
	inccru	bgfoxccr,data\fox.ccr
	ELSEIF
	inccru	bgfoxccr,data\fox-g.ccr
	ENDC

	inccru	bgfoxpcr,data\fox.pcr
	inccru	bgbmccr,data\b-m.ccr
	bankend	20

	bank	21
	inccru	bgstppcr,data\st-p.pcr
	inccru	bg22ccr,data\2-2.ccr
	inccru	bg23ccr,data\2-3.ccr
	inccru	bg23bccr,data\2-3b.ccr
	inccru	bgstarsccr,data\stars.ccr
	inccru	bg13bccr,data\1-3-b.ccr
	inccru	bgspaceccr,data\space.ccr
	inccru	bglastpcr,data\last.pcr
	inccru	bg32ccr,data\3-2.ccr
	inccru	bgfsbg3ccr,data\fs-bg3.ccr

	IFEQ	german
	inccru	mapccr,data\map.ccr
	inccru	bg33ccr,data\3-3.ccr
	ELSEIF
	inccru	mapccr,data\map-g.ccr
	inccru	bg33ccr,data\3-3.ccr
	ENDC

	inccru	bgfsnipcr,data\fs-ni.pcr
	inccru	bgtsspcr,data\t-ss.pcr
	inccru	bg34ccr,data\3-4.ccr
	bankend	21

	bank	22
	inccru	bg22pcr,data\2-2.pcr
	inccru	bglsbccr,data\lsb.ccr
	inccru	bgf1ccr,data\f-1.ccr
	inccru	bgbholeccr,data\b-hole.ccr
	inccru	bgtfspcr,data\t-f-s.pcr
	inccru	bg23pcr,data\2-3.pcr
	inccru	bg23bpcr,data\2-3b.pcr
	inccru	mappcr,data\map.pcr
	inccru	bgstarspcr,data\stars.pcr
	inccru	bg32pcr,data\3-2.pcr
	inccru	bg13bpcr,data\1-3-b.pcr
	inccru	bg13pcr,data\1-3.pcr
	inccru	bg14pcr,data\1-4.pcr
	inccru	bg14ccr,data\1-4.ccr
	inccru	bg33pcr,data\3-3.pcr
	inccru	bg34pcr,data\3-4.pcr
	inccru	bglsbpcr,data\lsb.pcr
	inccru	fobjccr,data\f-obj.ccr
	inccru	bgbholepcr,data\b-hole.pcr
	inccru	bgholeapcr,data\hole-a.pcr
	inccru	bgtsppcr,data\t-sp.pcr
	inccru	bg24pcr,data\2-4.pcr
	inccru	bgtstpcr,data\t-st.pcr
	bankend	22

	bank	23

	IFEQ	german
	inccru	bgcppcr,data\cp.pcr
	ELSEIF
	inccru	bgcppcr,data\cp-p.pcr
	ENDC

	inccru	bgtstccr,data\t-st.ccr
	inccru	bgtspccr,data\t-sp.ccr
	inccru	bgcmccr,data\c-m.ccr
	inccru	bgstpccr,data\st-p.ccr
	inccru	bg23hpcr,data\2-3h.pcr

	IFNE	JAPANESE
	inccru	bgcontccr,data\cont.ccr
	inccru	bgcontpcr,data\cont.pcr
	elseif

	IFEQ	german
	inccru	bgcontccr,data\cont-2.ccr
	inccru	bgcontpcr,data\cont-2.pcr
	ELSEIF
	inccru	bgcontccr,data\cont-2-g.ccr
	inccru	bgcontpcr,data\cont-2-g.pcr
	ENDC
	endc

	IFEQ	titlelogo ; if titlelogo=0 (JP)
	inccru	bgti3ccr,data\ti-3.ccr
	inccru	bgti3pcr,data\ti-3.pcr
	ENDC

	IFEQ	titlelogo-1 ; if titlelogo=1 (US Rev. 1/2)
	inccru	bgti3ccr,data\ti-3-us.ccr
	inccru	bgti3pcr,data\ti-3-us.pcr
	ENDC

	IFEQ	titlelogo-2 ; if titlelogo=2 (US Rev. 0)
	inccru	bgti3ccr,data\ti-3-us.ccr
	inccru	bgti3pcr,data\ti-3-us.pcr
	ENDC

	IFEQ	titlelogo-3 ; if titlelogo=3 (PAL/Germany StarWing)
	inccru	bgti3ccr,data\ti-3-g.ccr
	inccru	bgti3pcr,data\ti-3-g.pcr
	ENDC

	inccru	bg24ccr,data\2-4.ccr

	IFEQ	GERMAN					
	inccru	bgcpccr,data\cp.ccr
	ELSEIF
	inccru	bgcpccr,data\cp-p.ccr
	ENDC

	inccru	allcolscru,data\col\allcols.pac

	bankend	23

	bank	35
	inccru	dogpcr,data\dog.pcr
	inccru	bgmccr,data\m.ccr
facedata	incbin	data\face.cgx
	IFNE	UNIFIED_BUILD
facedata_ws	incbin	data\facews.cgx
	ENDC
	IFNE	HIRES_512X384
	incfile	DATA\BG5\BG5B35.ASM
	ENDC
	bankend	35

; Crash handler GFX (BLINK.ASM)
	bank	41
	inccru	oopsccr,data\oops.ccr
	inccru	oopspcr,data\oops.pcr
	IFNE	HIRES_512X384
	incfile	DATA\BG5\BG5B41.ASM
	ENDC
	IFNE	WIDE_256
	IFNE	ZOOM_FOCAL_SCALE
	; Mirror ztab (at exact 16-bit offset $92B4) scaled by ZOOM_FOCAL/256
	; plus identical offsets for star_cols ($C5B4), snow_cols, partfadetab, particle_circle
	IFGT	(*&WM)-$92b4
	fail
	ENDC
	ds	$92b4-(*&WM)
	public	ztab_zoom
ztab_zoom
	rept	ZOOM_FOCAL/2
	dw	32767
	endr
_zzv	=	ZOOM_FOCAL
	rept	(12*1024+512-(ZOOM_FOCAL-256))/2
	dw	(32767*ZOOM_FOCAL)/_zzv
_zzv	=	_zzv+2
	endr
	; Mirror star_cols / snow_cols / partfadetab / particle_circle at exact $C5B4+
	db	14,14,13,12,11,10,9,9,9,9,9,9,9,9,9,9
	db	14,14,13,12,11,10,9,9,9,9,9,9,9,9,9,9
	db	8,8,8,7,7,7,6,6,6,5,5,5,5,5,5,5
	db	4,4,4,3,3,3,2,2,2,1,1,1,1,1,1,1
	db	14,14,14,14,14,14,14,14,8,8,8,8,8,8,8,8
	db	9,9,9,9,10,10,10,10,1,1,1,11,2,11,2,2
	db	12,13,13,14,4,14,4,14,4,4,14,14,4,4,14,14
	db	0,-20,-7,-6,-8,7,-4,4,5,12,-9,-15,9,-4,13,16
	db	-15,7,-1,3,1,-2,12,-5,-11,-13,-3,2,20,2,-25,-18
	db	2,4,-10,15,20,-2,-13,16,-10,-26,-1,6,-8,29,16,11
	db	0,-17,3,3,-19,-1,5,-21,2,-14,-13,-1,0,-1,7,20
	db	12,18,-1,2,4,-4,1,-7,-16,-14,0,-9,-10,-18,8,0
	db	15,-10,27,8,9,-27,-6,-13,-11,-23,-1,-1,3,4,-1,-7
	db	-27,-16,3,-2,-3,0,7,13,-5,-18,28,-4,-31,-1,6,15
	db	3,16,8,9,-1,7,0,-31,3,16,24,-5,-27,13,0,2
	db	24,-17,10,2,1,22,-3,12,19,-4,19,-3,-28,9,1,22
	db	1,17,2,-27,-3,-2,-22,14,-25,-4,-20,17,-13,0,1,-6
	db	10,-24,-17,-12,17,14,3,4,-3,-5,2,0,-20,12,8,-1
	db	4,-29,-25,-8,0,-8,-6,26,29,-6,-2,-15,-22,16,19,-4
	db	-1,3,2,-6,17,25,6,0,-4,21,-2,-8,-23,-9,-31,-3
	db	7,-5,-1,1,19,2,-1,2,8,21,2,7,-22,17,-23,10
	db	-14,7,2,11,-3,-19,-5,2,-27,-15,5,-10,-7,22,14,19
	db	13,-4,-3,17,7,-17,-24,-6,1,0,24,2,9,2,5,6
	db	-2,-31,-26,-4,-29,12,31,0,-2,-1,-22,14,-4,18,-29,5
	db	-17,1,-8,-19,12,-12,-16,4,-5,-31,-25,11,4,3,-8,28
	db	20,-12,-3,-13,18,14,15,21,-8,0,0,-12,-17,7,-13,25
	db	-9,25,4,25,3,9,-2,-3,-1,-1,1,-4,-19,-18,-19,23
	db	7,-6,10,2,14,-20,1,-6,0,-1,-28,12,1,-1,2,-15
	db	-3,0,-6,-26,27,-8,15,8,13,20,-12,1,19,-16,18,4
	db	6,-10,29,-3,6,0,-20,-3,-7,3,2,25,17,14,9,16
	db	-15,26,-7,21,-9,-15,4,-7,-6,2,11,-7,-28,10,-4,15
	db	2,27,-8,28,4,12,3,4,8,26,2,10,-6,-18,14,8
	db	-19,10,-11,21,21,4,-10,18,-14,-1,0,-12,8,3,-8,16
	db	-1,-4,4,-2,0,6,-16,-25,-8,3,-6,-9,-20,-14,-14,19
	db	-16,-8,-12,7,5,1,5,18,2,-27,17,-6,1,-6,-25,-15
	db	-6,15,10,21,0,27,-7,9,-22,-19,12,15,22,-6,4,0
	db	3,-5,-16,8,21,-21,-4,5,2,-5,-10,-17,3,-4,7,-26
	db	17,18,-5,0,-5,-2,-1,-5,-20,-2,-17,5,2,5,-10,-1
	db	-12,-6,-4,1,9,3,17,-11,-8,-4,-4,7,1,-2
	ENDC
	ENDC
	bankend	41

	IFNE	MODE3_256X224_8BPP
	incfile	DATA\BG4\BG4BANKS.ASM
	ENDC

;------------------------------------------------------------------

firstsndbnk	=	24
musicsize	=	0

	incsnd	sound0,snd\sgsound0.bin

	; patch to sound driver to mute BGM
	IFNE	MSU1
	incsnd	bgmmute,snd\bgmmute.bin
	ENDC	;MSU1

	; patch to sound effect $60 to isolate just the starting beep
	IFNE	MSUVOICE
	incsnd	voicepatch,snd\msuvoice.bin
	ENDC

	incsnd	sound1,snd\sgsound1.bin

	IFEQ	PAL
	incsnd	orchestra,snd\sgsound2.bin
	ELSEIF
	incsnd	orchestra,snd\psgsnd2.bin
	ENDC

	incsnd	band,snd\sgsound3.bin
	incsnd	sound4,snd\sgsound4.bin

	IFEQ	PAL
	incsnd	sound5,snd\sgsound5.bin
	ELSEIF
	incsnd	sound5,snd\psgsnd5.bin
	ENDC

	incsnd	sound6,snd\sgsound6.bin
	incsnd	titlebgm,snd\sgsound7.bin
	incsnd	bgmendseq,snd\sgsound8.bin
	incsnd	bgmcontinue,snd\sgsound9.bin

	IFEQ	GERMAN
	IFEQ	PAL
	incsnd	bgmstaff,snd\sgsounda.bin
	ELSEIF
	incsnd	bgmstaff,snd\psgsnda.bin
	ENDC
	ELSEIF
	incsnd	bgmstaff,snd\gsgsnda.bin
	ENDC

	incsnd	corneria,snd\sgbgma.bin
	incsnd	meteor_base,snd\sgbgmb.bin
	incsnd	titania,snd\sgbgmc.bin
	incsnd	bgmtraining,snd\sgbgmo.bin
	incsnd	macbeth,snd\sgbgme.bin
	incsnd	asteroid_field,snd\sgbgmf.bin
	incsnd	space_armada,snd\sgbgmg.bin
	incsnd	venom_base_2,snd\sgbgmh.bin
	incsnd	sector_x_z,snd\sgbgmi.bin
	incsnd	venom_base_1_3,snd\sgbgmk.bin
	incsnd	out_of_this_dimension,snd\sgbgmp.bin
	incsnd	boss_corneria,snd\sgbgm1.bin
	incsnd	boss_titania,snd\sgbgm4.bin
	incsnd	boss_meteor,snd\sgbgm5.bin
	incsnd	boss_space_armada,snd\sgbgm6.bin
	incsnd	boss_venom_base_2,snd\sgbgm8.bin
	incsnd	boss_venom_base_1,snd\sgbgm9.bin
	incsnd	venom_andross,snd\sgbgm10.bin

	ifne	JAPANESE ; if JAPANESE = 1
	inccru	obj2ccr,data\obj-2.ccr ; training/game text (JP)
	elseif
	ifne	german ; if german = 1
	inccru	obj2ccr,data\obj-4.ccr ; training/game text (GER)
	elseif
	ifne	pal ; if german = 1
	inccru	obj2ccr,data\obj-3.ccr ; training/game text (US/EU)
	elseif
	inccru	obj2ccr,data\obj-3.ccr ; training/game text (US/EU)
	endc
	endc
	endc

	; If sound data is in 32kb banks
	ifgt	@-$200000
	printerror	<MORE THAN 16 MEGA-BITS OF ROM USED!!>
	endc

	; If sound data is in 64kb banks
	;ifgt	@-$400000
	;printerror	<MORE THAN 32 MEGA-BITS OF ROM USED!!>
	;endc

	include	INC\tail.inc


