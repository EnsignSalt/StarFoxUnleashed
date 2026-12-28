
	include	INC\header.inc
	include	EXT\coltabs.ext
	include	EXT\mdata.ext
	include	EXT\sgdata.ext
	include	INC\marioi.inc
	include	INC\shmacs.inc
	include	INC\gridvars.inc

	include	INC\stratequ.inc
	include	EXT\strings.ext

	extern	arctantab
	IFNE	MODE3_256X224_8BPP
	extern	col8_mat_tab,col8_luts,col8_norm_lut,col8_depthtabs
	ENDC
	IFNE	MODE3_256X224_8BPP!UNIFIED_BUILD
	include	EXT\fontdata.ext
	ENDC

	include	EXT\incbins.ext

	incpublics	EXT\mario.ext


;------------------------------------------------------------------
	bank	1
rztab
mariobegin
yyy	mario	on
	incfile	MARIO\mvars.mc
    	incfile	MARIO\mmacs.mc
	incfile	MARIO\mshtab.mc	; must be at start of bank
	incfile	MARIO\mmaths.mc
	incfile	MARIO\mwrot.mc
	incfile	MARIO\mwcrot.mc
	incfile	MARIO\mobj.mc
	incfile	MARIO\mclip.mc
	incfile	MARIO\mdrawc.mc
	incfile	MARIO\mdrawp.mc
	incfile	MARIO\msprite.mc
	incfile	MARIO\mgdots.mc
	IFEQ	HALF_RES_30FPS!MODE3_256X224_8BPP!HIRES_512X384
	incfile	MARIO\mcircle.mc
	ELSEIF
	malc	m_circlebuf,224*2
	malc	m_circlebuf2,224*2
	ENDC
	incfile	MARIO\mdrawlis.mc
	incfile	MARIO\mdecru.mc
	incfile	MARIO\mtxtprt.mc
	incfile	MARIO\mplanet.mc
	incfile	MARIO\mdsprite.mc
	incfile	MARIO\mpart.mc
	IFEQ	SINGLE_VBLANK_DMA!HALF_RES_30FPS
	incfile	MARIO\mbumwipe.mc
	ELSEIF
m_winwbglog	equ	m_bigx
m_wintabptr	equ	m_bigy
	ENDC
	incfile	MARIO\mhud.mc
	incfile	MARIO\malcs.mc
	mario	off


	IFEQ	MODE3_256X224_8BPP!UNIFIED_BUILD
	incfile	ASM\fontdata.asm
	ENDC

mariocodelen	=	*-mariobegin

	bankend	1

	include	INC\tail.inc


