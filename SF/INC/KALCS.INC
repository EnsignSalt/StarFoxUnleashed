	alc	flashbg,1
	alc	fadetored,1
	alc	dogyirq,1
	alc	flashtunnelon,1
	alc	c_type,1
	alc	noirqbit3,1
	alc	pallen,2

;----- bg request flags
	alc	bgflags,1
bgf_restart	equ	1
bgf_foxy	equ	2
bgf_bg	equ	4
bgf_info	equ	8
bgf_text	equ	16

	alc	restartcol,1		;on level 3-3, 1=use sea, 2=use gnd

;----- end sequence vars
	alc	palfrom,2
	alc	palto,2
	alc	viewyoff,2
	alc	seq_handler,2
	alc	seq_tptr,2
	alc	seq_vm,2
	xalc	seq_buffer,255
	alc	democnt,2
	alc	demoptr,2
	alc	bg3vofsbak,2
	alc	bg3hofsbak,2
	alc	bg2vofsbak,2
	alc	bg2hofsbak,2
	alc	bg1vofsbak,2
	alc	bg1hofsbak,2
	alc	bg3vofsreq,2
	alc	bg3hofsreq,2
	alc	bg2vofsreq,2
	alc	bg2hofsreq,2
	alc	bg1vofsreq,2
	alc	bg1hofsreq,2

;sound
	zalc	address,3
	alc	ktpx,2
	alc	ktpy,2
	alc	ktpz,2
	alc	playersndflag,1
	alc	lastplayx,2
	alc	bgmcnt,1
	alc	bgm_music,1
	alc	lsnd,1
	alc	csnd,1
	alc	rsnd,1
	alc	msnd,1
	alc	fsnd,1
	alc	sdspt3,2
	alc	sdgpt3,2
	alc	sdpck3,1
	alc	pausesnd,1
	alc	sdport3,16
	alc	snd_ptr,2
	alc	firstdnld,1
	alc	lastblock,2
	alc	circleaff,1

;end sequence
	alc	boss_ptr,2
	alc	boss_seq,5*16
	alc	specptr,2
	alc	specbuf,9

	xalc	lrtw,4
	alc	noxrot,1

sprar_up	equ	1
sprar_down	equ	2
sprar_left	equ	4
sprar_right	equ	8
	alc	arrows,1
	alc	specflash,1
	alc	wintabptr,2
	alc	sprframe,2
	alc	onecredspr,1
	alc	doneacircle,1

	alc	nosetport3,1
	alc	doawipe,1
	alc	doingwipe,1


le_fadetowhite	equ	4
le_fadedown	equ	5
le_endofgame	equ	6
le_startgame	equ	7
le_endofcreds	equ	8
le_endtotalscore equ	9
le_gameover	equ	10
le_bhole1	equ	11
le_bhole2	equ	12
le_bhole3	equ	13
le_special	equ	14
le_enterbhole	equ	15
le_enterspec	equ	16

	alc	levelfinished,2

	alc	kcvposx,2
	alc	kcvposy,2
	alc	kcvposz,2

	alc	contsmart,1
	alc	cont_prev_joy,2
	alc	cont_trig_latch,2
	alc	nmitemp2,2
	alc	bg2vofsoverride,1
	xalc	maintempalc,2
	xalc	contexit,2
	alc	prttraining,1
	alc	defaulttrain,1
	alc	numendok,1
	alc	port1bolox,1

rotate_hof	equ	0
tunnel1_hof	equ	2
tunnel2_hof	equ	4
water_hof	equ	6
tunnel3_hof	equ	8
nograd_hof	equ	10
bhole_hof	equ	12
bholescale_hof	equ	14
	alc	hposjmp,2
	xalc	bholescaleval,2

; Memory allocated for crunched palettes when decrunched. see CONFIG/ALLCOLS.INC.
	xxalc	gamepalettes,maxcolscru*32
__totpallen	=	0
__totpallines	=	0
; Index of crunched palettes in ALLCOLS.PAC
	defpac	bgoopspac,2
	defpac	bg2apac,7
	defpac	bg2bpac,13
	defpac	bg2cpac,7
	defpac	bg2dpac,7
	defpac	bg2epac,9
	defpac	bg2fpac,7
	defpac	bg2gpac,7
	defpac	bgtmpac,7
	defpac	bgtm2pac,7
	defpac	bgtm3pac,7
	defpac	bgtm4pac,7
	defpac	bgbmpac,7
	defpac	bglightpac,7
	defpac	bgspacepac,7
	defpac	bgstarspac,7
	defpac	bgcppac,7
	defpac	bgcpuspac,7
	defpac	bgcpusppac,7
	defpac	bgcpppac,7
	defpac	bgholepac,7
	defpac	bglpac,7
	defpac	bgetest0pac,7
	defpac	bgetestpac,7
	defpac	spritepal,5
	defpac	bg2eppac,9
; add new palettes before this line
; the order of this list must match DATA\COL\PC.BAT!
bgfoxpac	equ	bg2bpac
	IFEQ	CONTROLSSCREENPAL
bgcontpac	equ	bg2epac ; ntsc
	ELSEIF
bgcontpac	equ	bg2eppac ; pal
	ENDC
obj2pac	equ	bg2epac+8*32

	IFNE	INTERP_60FPS
; 60 FPS midpoint interpolation state & dual-slot snapshots in bank $7F WRAM
	xxalc	interp_valid,1
	xxalc	interp_midframe,1
	xxalc	interp_cur_idx,1
	xxalc	interp_can_mid,1
	xxalc	interp_last_fc,1
	xxalc	interp_tick_fc,1
	xxalc	interp_prev_frames,1
	xxalc	interp_stepacc,1
	xxalc	interp_tickcnt,1
	xxalc	interp_subidx,1
	xxalc	interp_pad,1
	xxalc	interp_num0,2
	xxalc	interp_num1,2
	xxalc	interp_c_cam,2
	xxalc	interp_p_cam,2
	xxalc	interp_c_dl,2
	xxalc	interp_p_dl,2
	xxalc	interp_c_tag,2
	xxalc	interp_p_tag,2
	xxalc	interp_c_num,2
	xxalc	interp_p_num,2
	xxalc	interp_dl_len,2
	xxalc	interp_i,2
	xxalc	interp_cur_dlend,2

; Camera / BG2 / player-roll state for slot 0 and slot 1 (24 bytes each)
	xxalc	interp_cam0,24
	xxalc	interp_cam1,24
; Saved exact Frame B m_wmat11..33 (18 bytes) and midpoint m_wmat11..33
	xxalc	interp_cur_wmat,18
	xxalc	interp_cur_bosshp,2

; Saved unrotated m_drawlist and alien pointer tags for slot 0 and slot 1
	xxalc	interp_dl0,number_al*dl_sizeof
	xxalc	interp_dl1,number_al*dl_sizeof
	xxalc	interp_tag0,number_al*2
	xxalc	interp_tag1,number_al*2
	ENDC

	IFNE	HALF_RES_30FPS
; Half-res 1:1 hardware OAM overlay state & $7F VRAM staging buffers
	xxalc	hr_mode_active,1
	xxalc	hr_wide_active,1
	xxalc	hr_scbr_lock,1
	xxalc	hr_comm_face_active,1
	xxalc	hr_comm_text_active,1
	xxalc	hr_comm_pause_active,1
	xxalc	hr_comm_face_slot,1
	xxalc	hr_comm_face_dma,1
	xxalc	hr_comm_text_dma,2
	xxalc	hr_comm_pause_dma,1
	xxalc	hr_comm_oam_dirty,1
	xxalc	hr_comm_last_face,1
	xxalc	hr_comm_last_which,1
	xxalc	hr_comm_last_hp,1
	xxalc	hr_comm_last_msg,2
	xxalc	hr_comm_text_y,2
	xxalc	hr_face_buf,640
	xxalc	hr_text_buf,2304
	xxalc	hr_text_rbuf,384
	xxalc	hr_pause_buf,512
	xxalc	hr_hdma_bg1vofs,320
	ENDC
	IFNE	UNIFIED_BUILD
; Unified boot-menu runtime configuration flags ($7F WRAM)
	xxalc	opt_boot_mode,2		; 0=Standard, 1=Half Res (Fast), 2=Half Res Full Screen, 3=Max - EMU OC ONLY
	xxalc	opt_hr,2		; 1 = Half-Res 30 FPS enabled (modes 1, 2)
	xxalc	opt_hrw,2		; 1 = Half-Res Wide 256x100 enabled (mode 2)
	xxalc	opt_fr256,2		; 1 = Full-Res 256x224 enabled (mode 3)
	xxalc	opt_i60,2		; 1 = 60 FPS midpoint interpolation enabled (mode 3)
	xxalc	opt_zoom,2		; 1 = Focal zoom enabled (modes 2, 3)
	xxalc	opt_scomp,2		; 1 = Slowdown compensation enabled (modes 0, 1, 2)
	xxalc	opt_fastlaser,2		; 1 = Optimized low-poly laser bolts enabled (modes 1, 2)
	xxalc	opt_wide256,2		; 1 = 256px horizontal mode (modes 2, 3)
	xxalc	opt_boot_done,2		; 1 = boot menu completed once
	xxalc	opt_widescreen,2	; 1 = Anamorphic 16:9 widescreen SuperFX mode
	xxalc	ws_intro_vscale,2	; 1 = Widescreen intro BG2VOFS vertical stretch active
	xxalc	ws_title_vscale,2	; 1 = Widescreen title BG2/BG3 vertical stretch active
	xxalc	ws_title_pal_dirty,2	; 1 = DMA BG2 pal 4/6 -> OBJ pal 0/1 in next irqbit3
	xxalc	ws_title_bg3vofs,160	; Ch 5 BG3VOFS HDMA table in WRAM $7F (RON=1 safe)
	xxalc	ws_go_vscale,2		; 1 = Widescreen Game Over Andross BG2VOFS stretch active
	xxalc	ws_pep_rad_bak,2	; Saved m_radius across drawplanetincentre WS scaling
	xxalc	ws_pep_bg2vofs,192	; Ch 4 Pepper briefing BG2VOFS HDMA table in WRAM $7F
	xxalc	ws_pep_bg1vofs,192	; Ch 5 Pepper briefing / End-of-Level BG1VOFS HDMA table ($7F)
	ENDC
	IFNE	FULL_RES_256X224
	xxalc	fr_wh0wh1_1,676
	xxalc	fr_wh0wh1_2,676
	xxalc	w_fullres,2
	IFNE	INTERP_60FPS
	xxalc	fr_comm_flags,2
	xxalc	fr_comm_faceptr,2
	xxalc	fr_comm_msgptr,2
	xxalc	fr_comm_msgy,2
	xxalc	fr_comm_hp,2
	ENDC
	ENDC
	IFNE	MODE3_256X224_8BPP
	xxalc	w_mode3,2
	xxalc	m3_cgram,512
	xxalc	m4_bg2_id,2
	xxalc	m4_bg2sc,2
	xxalc	m4_bg2_pal_bak,64
	xxalc	m4_vofs_buf,64
	xxalc	m3_mood_idx,2
	xxalc	m3_oam_buf,544
	ENDC
	IFNE	HIRES_512X384
	xxalc	w_hires,2
	xxalc	h5_field,2
	xxalc	h5_has_pending,2
	xxalc	h5_bg2_id,2
	xxalc	w_h5_bg2_ybase,2
	xxalc	h5_comm_flags,2
	xxalc	h5_comm_faceptr,2
	xxalc	h5_comm_msgptr,2
	xxalc	h5_comm_msgy,2
	xxalc	h5_comm_hp,2
	xxalc	h5_comm_hpy,2
	xxalc	h5_cgram,512
	xxalc	h5_oam_buf,544
	xxalc	h5_hdma_bg2vofs,460
	ENDC
