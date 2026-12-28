	include	INC\header.inc
	include	INC\marioi.inc
	include	INC\stratmac.inc
	include	INC\stratlib.inc
	include	INC\bgmacs.inc
	;include	EXT\blink.ext

	include	INC\mapstruc.inc
	include	INC\mapmacs.inc
	include	INC\shmacs.inc
	include	EXT\strings.ext
	include	EXT\mario.ext
	include	EXT\incbins.ext
	include	EXT\mdata.ext

	include	EXT\sgdata.ext
	include	EXT\dstrats.ext
	include	EXT\d3strats.ext
	include	EXT\pstrats.ext
	include	EXT\pistrats.ext
	include	EXT\pcstrats.ext
	include	EXT\gb2strat.ext
	include	EXT\gstrats.ext
	include	EXT\gbstrats.ext
	include	EXT\gcstrats.ext
	include	EXT\gistrats.ext
	include	EXT\kstrats.ext
	include	EXT\ga2strat.ext
	include	EXT\gb3strat.ext
	include	EXT\shapes.ext
	include	EXT\sgtabs.ext
	include	EXT\gastrats.ext
	include	EXT\maplist.ext
	include	EXT\fontdata.ext
	include	EXT\paths.ext
	include	EXT\expstrat.ext
	include	EXT\shbanks.ext
	include	EXT\mem.ext
	IFNE	MSU1
	include	EXT\msudrv.ext
	ENDC
	include	INC\istrats.inc

	include	EXT\mhofs.ext

scr_offset	equ	(vchr_logback-vchr_physback)/16

	extern	bgandpcr
	extern	bgandccr
	extern	dogccr
	extern	black_holebgm	
	extern	black_holebgmlen	
	extern	fortuna	
	extern	fortunalen	
	extern	game_overbgm	
	extern	game_overbgmlen
	extern	calctunnelvofs_fast_l,calcbg2voffsets_fast_l
	IFNE	UNIFIED_BUILD
	extern	ws_intro_vscale_init_l
	extern	ws_title_vscale_init_l,ws_title_pal_dma_l,ws_title_sprites_l
	extern	ws_go_vscale_init_l
	extern	ws_pep_vscale_init_l
	extern	ws_eol_vscale_init_l,ws_eol_vscale_off_l
	ENDC
	IFNE	HALF_RES_30FPS
	IFNE	UNIFIED_BUILD
	extern	hdma_bg1vofs_2x_96,hdma_bg1vofs_2x_100
	extern	boot_menu_l,unified_init_mode_l
	extern	initscreen_mode_pre_l,initscreen_unified_l,setcharmap_unified_l
	extern	gameclipwindow_unified_l,setnoclash_unified_l
	extern	swap_fastlaser_l
	ELSEIF
	extern	hdma_bg1vofs_2x
	ENDC
	extern	dma_halfres_p1_l,dma_halfres_p2_l
	extern	hr_comm_init_l,hr_comm_clear_oam_l,hr_switch_to_192_l
	IFNE	HALF_RES_WIDE
	extern	dmabg2voffsets_hrwide_l
	ENDC
	extern	hr_irq_p1_comm_l,hr_irq_oam_comm_dma_l,hr_irqblank_comm_l
	extern	hr_friends_messages_l,hr_printpause_l,hr_clearpause_l
	extern	hr_muls816log16_l
	ENDC
	IFNE	ZOOM_FOCAL_SCALE
	extern	projectlog_zoom_l
	ENDC
	IFNE	INTERP_60FPS
	extern	interp_snapshot_cur_l
	extern	interp_check_eligible_l
	extern	interp_build_midpoint_l
	extern	interp_restore_cur_l
	extern	interp_finish_tick_l
	extern	swap_hdma_ptrs_interp_l
	extern	transfer_interp_l
	ELSEIF
	IFNE	FULL_RES_256X224!MODE3_256X224_8BPP
	extern	transfer_halfres_l
	ENDC
	ENDC
	IFNE	FULL_RES_256X224
	extern	dma_fullres_vram_l,initgame_fullres_l
	extern	setcharmap_fullres_l,restore_192_fullres_l
	extern	copywh0wh1_fullres_l,setnoclash_fullres_l
	extern	gameclipwindow_fullres_l,dmabg2voffsets_fullres_l
	ENDC
	IFNE	HIRES_512X384
	extern	dma_h5_field_vram_l,setcharmap_h5_l,gameclipwindow_h5_l
	extern	initgame_h5_l,restore_192_h5_l,h5_dma_bg2_l
	extern	h5_sync_cgram_l,h5_sync_and_dma_cgram_l,h5_oam_cgram_dma_l
	extern	transfer_h5_l
	ENDC
	IFNE	MODE3_256X224_8BPP
	extern	dma_m3_vram_l,initgame_m3_l,setcharmap_m3_l
	extern	restore_192_m3_l,gameclipwindow_m3_l
	extern	m4_dma_bg2_l,dmabg2voffsets_m4_l
	extern	m3_sync_cgram_l,m3_sync_and_dma_cgram_l
	extern	m3_oam_cgram_dma_l
	IFNE	ZOOM_FOCAL_SCALE
	extern	projectlog_zoom_l
	ENDC
	ENDC

;-------------------------------------------------------
	bank	2
	IFNE	FASTROM
xrstart	equ	$828000
	ifne	*-xrstart
	error	<X Routines bank must be start of bank 2>
	endc
	ELSEIF	;IFEQ	FASTROM
xrstart	equ	$028000
	ifne	*-xrstart
	error	<X Routines bank must be start of bank 2>
	endc
	ENDC	;FASTROM
	
	org	xroutines,$8000*2
ramstart	incfile	ASM\ramstuff.asm
xoffset	equ	*-ramstart

	IFND	xroutinesreport
xroutinesreport ; TAIL will report X routines free
	ENDC

	chkmemoryexceeded	xlen-xoffset,<X routines>,<>

	org	xrstart+xoffset,$8000*2+xoffset

	incfile	ASM\trans.asm
	incfile	ASM\main.asm
	incfile	ASM\game.asm
	incfile	ASM\windows.asm
	bankend	2



;------------------------------------------------------------------
	bank	3
planetdmapos1	dw	228
planetdmapos2	dw	100
	incfile	ASM\coltabs.asm
	incfile	ASM\bgs.asm
	incfile	ASM\obj.asm
	incfile	ASM\planets.asm
	incfile	ASM\sprites.asm
	incfile	ASM\continue.asm
	incfile	ASM\world.asm
	bankend	3



	IFNE	FASTROM
	org	$9f8000+$3db0,$8000*$1f+$3db0
	ELSEIF
	org	$1f8000+$3db0,$8000*$1f+$3db0
	ENDC

	incfile	ASM\debug.asm
	incfile	ASM\bootnmi.asm
	incfile	STRAT\stratrou.asm
	incfile	ASM\blink.asm
	incfile	ASM\nmi.asm
	incfile	ASM\draw.asm
	incfile	ASM\endseq.asm
	bankend	31

	bank	36
	inccru	bgf1pcr,data\f-1.pcr
	incfile	ASM\cont.asm
	incfile	ASM\sound.asm
	IFNE	HIRES_512X384
	incfile	DATA\BG5\BG5B36.ASM
	ENDC

	bankend	36
;------------------------------------------------------------------


	include	INC\tail.inc
; Do not report X Routines space in TAIL after this
	IFND	noxroutinesreport
noxroutinesreport
	ENDC



