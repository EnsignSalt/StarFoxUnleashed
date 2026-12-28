	include	INC\header.inc
	include	INC\strathdr.inc
	include	EXT\gastrats.ext
	include	EXT\pstrats.ext
	include	EXT\strings.ext
	include	EXT\paths.ext
	include	EXT\pistrats.ext
	include	EXT\pcstrats.ext
	include	EXT\gb2strat.ext
	include	EXT\ga2strat.ext
	include	EXT\dstrats.ext
	include	INC\shmacs.inc
	include	EXT\windows.ext
	include	INC\bgmacs.inc
	include	EXT\maplist.ext
	include	INC\marioi.inc
	include	EXT\bootnmi.ext
	IFNE	SINGLE_VBLANK_DMA!HALF_RES_30FPS
	include	EXT\mdata.ext
	ENDC
	IFNE	HALF_RES_30FPS!FULL_RES_256X224!MODE3_256X224_8BPP!HIRES_512X384
	include	EXT\incbins.ext
	ENDC
	
	IFNE	MSU1
	include	EXT\msudrv.ext
	ENDC

	incpublics	EXT\mhofs.ext

;------------------------------------------------------------------
	bank	6
	incfile	STRAT\gcstrats.asm
	incfile	STRAT\expstrat.asm

     	incfile	MARIO\mmacs.mc
	mario	on
	incfile	MARIO\mhofs.mc		;Kristers .mc files
	IFNE	SINGLE_VBLANK_DMA!HALF_RES_30FPS
	incfile	MARIO\mbumwipe.mc
	ENDC
	IFNE	HALF_RES_30FPS!MODE3_256X224_8BPP!HIRES_512X384
	incfile	MARIO\mcircle.mc
	ENDC
	mario	off

	IFNE	MODE3_256X224_8BPP!UNIFIED_BUILD
	incfile	ASM\fontdata.asm
	ENDC


	bankend	6

	bank	33
	incfile	STRAT\gstrats.asm
	IFNE	HIRES_512X384
	incfile	DATA\BG5\BG5B33.ASM
	ENDC
	bankend	33

	include	INC\tail.inc



