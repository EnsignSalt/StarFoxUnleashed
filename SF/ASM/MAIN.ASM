;***************************************************************************
;*                                                                         *
;*                               Star Fox                                  *
;*                              -----------                                *
;*                                                                         *
;*                           SuperNES version.                             *
;*                                                                         *
;*                                                                         *
;*                           Argonaut Software.                            *
;*                                                                         *
;*_________________________________________________________________________*
;*                                                                         *
;*   File: MAIN.ASM                                                        *
;*_________________________________________________________________________*
;*                                                                         *
;*  Descr: Game initialization, misc. game routines.                       *
;*                                                                         *
;***************************************************************************
	IFNE	EXTENDED_BLANK_188
safeinidisptop	equ	3
	ELSEIF
safeinidisptop	equ	1
	ENDC

	incpublics	EXT\main.ext

initialise_l ; Initialize game

	php ; Push Processor status to stack
	a8 ; set A to 8-bit

	lda	#40	; store 40 in all these variables:
	sta	fox	; hack to allow check for fox's hp
	sta	bunny
	sta	cock
	sta	frog
;	sta	pepper
;	sta	andorf

	jsl	playerstart_init_l ; Initialize player variables
	jsl	initplanets_l ; Initialize the planet selection

	ai16 ; Set A/X/Y to 16-bit
	stz	boss_ptr ; store 0 at boss pointer variable
	stz	specptr ; store 0 at special pointer variable (score?)
	stz	specialobjtotal ; store 0 at special object total variable (score?)

	lda	#allcolscru&WM	; uncrunch colours and copy up
	sta.l	m_enddata
	lda	#$1000
	sta.l	m_decaddr
	lda	#0
	sta.l	m_decoffset
	a8
	lda	#allcolscru>>16
	sta.l	m_enddatabnk
	lda	#mdecrunch>>16
	ldx	#mdecrunch&WM
	jsl	runmario_l ; Run the MARIO chip

	; Copy decrunched palettes into memory
	a16 ; set A to 16 bit
	ldx	#0 ; load 0 into X
.lp	lda.l	$701000,x ; Load contents of addr $701000 + X into A
	sta.l	gamepalettes,x ; store A to gamepalettes variable + X
	inx ; Increment X
	inx ; Increment X
	cpx	#(maxcolscru*32) ; Compare palette buffer length with X
	bne	.lp ; Branch to .lp if X != palette buffer length

	plp ; Pull processor status from stack
	rtl ; Return from subroutine (Long)

initgame_l ; Initialize game
	php ; Push processor status to stack
	phb ; Push data bank to stack
	a8 ; Set A to 8 bit
	IFNE	FASTROM ; Start conditional: if FASTROM !=0 (=1)
	lda	#$80 ; Load $80 into A (Bank 80 for FastROM)
	pha ; Push A to stack
	plb ; Pull data bank from stack
	ELSEIF ; else if FASTROM = 0
	lda	#0 ; Load 0 into A (Bank 0 for SlowROM)
	pha ; Push A to stack
	plb ; Pull data bank from stack
	ENDC ; End conditional

	disable ; Disable interrupts (sei)

	a8 ; Set A to 8 bit
	stz	hdmaen ; Store 0 at HDMAEN register
	lda	#$80 ; Load $80 into A
	setinidisp1 ; TODO: this
	sta	inidisp ; store A at INIDISP register
	stz	fadedir ; store 0 in fadedir variable
	stz	fade ; store 0 at fade variable

	waitdma	110 ; wait for line 110
	waitdma	100	; wait for line 100 ; turn off screen and wait for sync

	ai16 ; Set A/X/Y to 16-bit
	stz	levelfinished ; store 0 at levelfinished variable
	stz	circleanim ; store 0 at circleanim variable
	stz	mapcnt ; store 0 at mapcnt variable
	stz	lastplayz ; store 0 at lastplayz variable
	stz	lastzchange ; store 0 at lastzchange variable
	stz	viewposz	; reset map position (Reset camera Z position?)
	lda	#1 ; Load 1 into A
	sta.l	m_meters ; Store 1 at m_meters var (show meters)
	stz	levelfinished ; Store 0 at level finished var
	stz	cont0l ; store 0 at controller 0 status var
	stz	sdgpt3 ; store 0 at sdgpt3 var
	stz	sdspt3 ; store 0 at sdspt3 var
	stz	sdpck3 ; store 0 at sdpck3 var

	a8 ; set A to 8 bit
	stz	showtype ; store 0 at showtype var
	stz	msg_count1 ; store 0 at msg_count1 var
	stz	msg_count2 ; store 0 at msg_count2 var
	stz	restartcol ; store 0 at restartcol var
	stz	onecredspr ; store 0 at onecredspr var
	stz	doneacircle ; store 0 at doneacircle var
	stz	windowmode ; store 0 at windowmode var
	stz	nosetport3 ; store 0 at nosetport3 var
	stz	pausesnd ; store 0 at pausesnd variable
	stz	sdpck3 ; store 0 at sdpck3 var
	stz	prttraining ; store 0 at prttraining var

	jsl	kill_list_l	; format alien list
	jsl	initmem_l ; Initialize RAM
	stz	dp_stepacc
	stz	dp_substep_idx
	stz	allow_async_h2
	stz	clr_half2_async
	lda	#0
	sta.l	m_clrhalf2_done
	IFNE	UNIFIED_BUILD
	sta.l	ws_intro_vscale
	sta.l	ws_title_vscale
	sta.l	ws_title_pal_dirty
	sta.l	ws_go_vscale
	ENDC
	IFNE	INTERP_60FPS
	sta.l	interp_valid
	sta.l	interp_midframe
	sta.l	interp_cur_idx
	sta.l	interp_stepacc
	sta.l	interp_prev_frames
	lda	#1
	sta.l	interp_last_fc
	ENDC

	ldx	#31
.clrn3dc
	stz	n3d_c_vel,x
	dex
	bpl	.clrn3dc

	lda	mapbank	; Load mapbank into A
	pha

; set up player's objects
	lda.l	mapbase+2 ; Load mapbase+2 into A
	sta	mapbank ; Store A at mapbank
	ai16 ; Set A/X/Y to 16-bit
	lda	mapptr ; Load Map Pointer into A
	pha ; Push A to stack
	lda.l	mapbase ; Load mapbase into A
	tax ; transfer A to X
	jsl	newobjs_l	;add player obj

	a8 ; set A to 8 bit
	jsl	initgame_strats_l	;initialize game strats

	i16 ; Set X/Y to 16 bit
	plx ; Pull X from stack
	pla ; Pull A from stack
	sta	mapbank ; Store A in mapbank var
	a16 ; Set A to 16 bit
	stz	levelfinished ; Store 0 in levelfinished flag
	stx	mapptr ; Store X to map pointer
	jsl	newobjs_l		; set new map going

	jsl	initgame3d_l ; MARIO chip witchcraft

	jsl	find_window_pri_l ; Find window priority?

	plb ; Pull data bank from stack
	plp ; Pull processor status from stack
	rtl ; Return from subroutine

initgame3d_l ; MARIO chip witchcraft
	php ; Push processor status to stack
	a16 ; Set A to 16 bit
	lda	#$1234 ; Load $1234 into A
	sta.l	m_particlerand ; store A at m_particlerand MARIO chip var
	lda	#1 ; Load 1 into A
	sta.l	m_clrbitmaps ; store A at m_clrbitmaps MARIO chip var
	jsl	initscreen_l ; Initialize Screen
	IFNE	SRAM_DB
	IFNE	UNIFIED_BUILD
	a8
	lda.l	w_fullres
	bne	.ig3d_clrdone
	ENDC
	a16
	lda	#bitmap2
	sta.l	m_drawmap
	a8
	lda	#mclrfull_db>>16
	ldx	#mclrfull_db&WM
	jsl	runmario_l
	a16
	lda	#bitmap1
	sta.l	m_drawmap
	a8
	lda	#mclrfull_db>>16
	ldx	#mclrfull_db&WM
	jsl	runmario_l
	IFNE	UNIFIED_BUILD
.ig3d_clrdone
	ENDC
	ELSEIF
	jsl	clronehalf_l ; Clear GSU SRAM bitmap1 (first half) before Frame 1 DMA
	jsl	clrotherhalf_l ; Clear GSU SRAM bitmap1 (second half) before Frame 1 DMA
	ENDC
	a8 ; Set A to 8 bit
	lda	#deg180 ; Load 180 degrees const into A
	sta	roty ; Store A to Y rotation var
	lda	#-1 ; load -1 into A
	sta	mariocode ; store mariocode var into a
	stz	trans_flag ; store 0 at transfer flag
	ai8 ; Set A/X/Y to 8 bit
	jsr	gameclipwindow ; Go to game clip window subroutine
	jml	init3d1 ; Jump to init3d1 subroutine



gamestart ; Start the game
	ai8 ; Set A/X/Y to 8 bit
	jsl	initgame_l ; Initialize game
gameloop2 ; Game loop

	a8 ; set A to 8 bit
;	lda	foxyfoxy
;	beq	.nofox
;	stz	foxyfoxy
;	jsl	foxy_continue_l
;	jml	planetseq_l
;.nofox

	a8 ; set A to 8 bit
	lda	singlestep ; Load singlestep var into A
	bne	.nopause ; Branch to .nopause sublabel if A != 0
	lda	pshipflags ; Load pshipflags into A
	bit	#psf_noctrl ; AND #psf_noctrl (32) to A w/o storing result to A
	bne	.nopause ; branch to .nopause sublabel if A != 0
	lda	bossflags ; Load boss flags into A
	and	#bf_dying ; AND A with #bf_dying (16)
	bne	.nopause ; branch to .nopause if result != 1
	lda	pstratflags ; load PSTRAT flags into A
	and	#pstf_notdie ; AND A with #pstf_notdie (32)
	bne	.nopause ; branch to .nopause sublabel if result != 1

	lda	cont0l ; Load Controller 1 status into A
	bit	#key_start ; AND A with #key_start ($10)
	beq	.nopause ; branch to .nopause if equal

	jsr	dopause ; go to dopause subroutine
.nopause
	jsl	setblack_l ; Set screen to black
	jsl	stratdebug_l ; Go to Strat Debug subroutine
	jsl	transfer_l	; Go to transfer loop subroutine ;transfer bitmap, do strats etc.
	jsl	friends_messages_l ; Go to Friends Messages subroutine

	IFNE	cestimeron ; Start conditional: if CESTIMERON !=0
	jsl	cestimer_l ; Go to Timer subroutine
	ENDC ; End conditional

	a16 ; Set A to 16 bit
	lda	levelfinished ; Load level finished flag into A
	lbeq	gameloop2 ; Long branch to gameloop2 if levelfinished = 1?

	cmp	#le_gameover ; Compare A with #le_gameover (10)
	lbeq	gameover_l ; Long branch to gameover_l if A = 10

	inc	stage ; Increment stage counter

	a8 ; Set A to 8-bit
	lda	#1 ; Load 1 ito A
	sta	doingend ; Store A at doingend flag
	stz	crosshairon ; store 0 at crosshairon flag

;---------------------------------------------------------------------
	lda	levelfinished ; Load level finished flag into A
	cmp	#le_fadedown ; Compare with fade down var
	beq	exitspec.dofadedown ; Branch to fade down special exit if equal
	cmp	#le_bhole1 ; Compare with black hole level exit var
	beq	exittobhole1 ; Branch to black hole exit type if equal
	cmp	#le_bhole2 ; Compare with black hole 2 level exit var
	beq	exittobhole2 ; Branch to black hole 2 exit type if equal
	cmp	#le_bhole3 ; Compare with black hole 3 level exit var
	beq	exittobhole3 ; Branch to black hole 3 exit type if equal
	cmp	#le_special ; Compare with special level var
	beq	exittospecial ; Branch to special level exit type if equal
	cmp	#le_enterbhole ; Compare with black hole enter var
	beq	enterbhole ; Branch to black hole enter if equal
	cmp	#le_enterspec ; Compare with Special level enter var
	beq	exitspec.white ; Branch to Special Level exit if equal

	jsr	end_level_seq ; Go to Level end sequence subroutine

	a8 ; set A to 8 bit
	lda	levelfinished ; Load level finished flag into A
	cmp	#le_startgame ; Compare with start game var
	bne	.noplanets ; Branch to .noplanets if result is not equal
	stz	doingend ; store 0 at doingend var
	jml	gamestart ; Start game
.noplanets
	shorta ; Tell SASM that this code uses 8 bit A
	lda	levelfinished ; Load level finished flag into A
	cmp	#le_endofgame ; Compare A with end of game var
	lbeq	end_game_seq ; Long branch if result is equal to game end sequence
exitspec ; Special exits

.wait
.dofadedown	local
	a8 ; set A to 8 bit

	lda	doneacircle ; Load doneacircle var into A
	bne	.exit ; branch to .exit if A = 1?

	lda	levelfinished ; Level finished flag into A
	cmp	#le_fadetowhite ; Compare with fade to white var
	bne	.black ; branch to .black sublabel if compare result is not equal

.white	local
	a8 ; set A to 8 bit
	lda	#40 ; Load 40 into A
.lp1	pha ; Push A to stack
	jsl	fadewhite_l ; Go to fade to white subroutine
	jsl	transfer_l ; Go to transfer loop subroutine
	a8 ; Set A to 8 bit
	pla ; Pull A from stack
	dec	a ; Decrement A
	bne	.lp1 ; Repeat until A = 0

.black	fadedown ; Fade down 
.lp	jsl	transfer_l ; Go to transfer loop subroutine
	a8 ; set A to 8 bit
	lda	fadedir ; Load fade dir into A
	bne	.lp ; Repeat until A = 0

.exit	a8 ; set A to 8 bit
	stz	doingend ; Store 0 at doingend var
	jml	planetseq_l ; Jump to planet sequence



;--------------------------------------------------------------------
	shorta ; Tell SASM this uses 8 bit A
	longi ; Tell SASM this uses 16 bit X/Y
; This most likely has to do with going to the black hole on the planet map
exittobhole1	routechange	bhole1 ; Change route to go to black hole
	bra	gotobholeplanets ; Branch 
exittobhole2	routechange	bhole2 ; Change route to go to black hole 2
	bra	gotobholeplanets ; Branch 
exittobhole3	routechange	bhole3 ; Change route to go to black hole 3
	bra	gotobholeplanets ; Branch 
exittospecial	routechange	1 ; Change route to go to black hole?
gotobholeplanets ; Go to black hole
enterbhole
	a8i16 ; Set A to 8 bit and X/Y to 16 bit
	ldx	specptr ; Load special pointer into X
	lda	#101 ; Load 101 into A
	sta	specbuf,x ; Store A into special buffer + X
	inx ; Increment X
	stx	specptr ; Store X at special pointer
	stz	doingend ; Store 0 at doingend var
	jml	planetseq_l ; Jump to planet sequence



;--------------------------------------------------------------------
; Behold! a random macro in the middle of MAIN!
setpath	macro ; Set PATH
	jsr	setthepath ; go to set PATH subroutine (also in this file)
	endm ; End Macro


gameover_l	; Game over screen

	jsl	gameoverinit_l ; Go to Game Over Initialization subroutine

	a8i16 ; Set A to 8 bit and X/Y to 16 bit

	bgm	gameover ; Set BGM to gameover
	IFNE	MSU1
	msuplay	gameover,norepeat
	ENDC
	stz	defaulttrain ; stz to defaulttrain var
	lda	#0 ; Load 0 into A
	sta.l	contexit ; Store A at contexit var

	jsl	bg_gameover_1 ; Jump to subroutine to set Game Over Background
	decclear ; MARIO chip stuff

	lda	#1 ; Load 1 into A
	sta	fadedir ; Store A into fadedir var
	sta	bg2vofsoverride ; Store A into bg2vofsoverride var
	a16 ; set A to 16 bit
	stz	bg2hofsreq ; Store 0 at bg2hofsreq var
	lda	#32 ; Load 32 into A
	sta	bg2vofsreq ; Store A at bg2vofsreq var

	lda	#50 ; Load 50 into A
.lp2	pha ; Push processor status to stack
	jsr	setbg23toblack ; Set BG layers 2 and 3 to black
	jsl	setblack_l ; Set screen to black (fade?)
	jsl	transfer_l ; Go to transfer loop subroutine
	a16 ; set A to 16 bit
	pla ; Pull A from stack
	dec	a ;  Decrement A
	bne	.lp2 ; Repeat until A = 0

	a8 ; Set A to 8 bit
	stz	trig0 ; Store 0 at trig0 var
	a16 ; Set A to 16 bit
	lda	#60*20 ; Load result of 60*20 to A
.lp4	pha ; Push A to stack
.lp	jsr	fadehalf2norm ; go to fadehalftonorm subroutine
	jsl	setblack_l ; Set screen to black (fade?)
	jsl	transfer_l ; go to transfer loop subroutine
	a8i16 ; Set A to 8 bit and X/Y to 16 bit
	window_addr	halffade ; Set window to half fade
	lda	wm_val,x ; Load wm_val + x into a
	bne	.lp ; Repeat until A = 0
	a8 ; Set A to 8 bit
	testkeydown	start ; Check if START has been pressed on controller 1
	bne	.ps ; branch to .ps (Pressed Start) sublabel if yes
	a16 ; Set A to 16 bit
	pla ; Pull A from stack
	dec	a ; Decrement A
	bne	.lp4 ; repeat until A = 0

.ps ; Pressed Start
	a8 ; Set A to 8 bit
	lda	#-1 ; Load -1 into A
	sta	fadedir ; Store in fadedir var
.lp3	jsr	fadehalf2norm ; go to fadehalftonorm subroutine
	jsl	setblack_l ; Set screen to black (fade?)
	jsl	transfer_l ; go to transfer loop subroutine
	a8 ; set A to 8 bit
	untilfaded .lp3 ; repeat until fade finished

	a8 ; set A to 8 bit
	stz	bg2vofsoverride ; Store 0 at bg2vofsoverride var
	IFNE	UNIFIED_BUILD
	lda	#0
	sta.l	ws_go_vscale
	lda	hdmaen_gc
	and	#~hdmaf_bg2vofs
	sta	hdmaen_gc
	ENDC
	lda	#1 ; Load 1 into A
	sta	defaulttrain ; Store A at defaulttrain var
	lda	#1 ; Load 1 into a
	sta.l	contexit ; Store A at contexit variable

	jsl	foxy_continue_l ; Jump to continue screen subroutine
	jml	planetseq_l ; Jump to planet screen


end_game_seq ; Stuff to do with Game End Demo?
	a8i16 ; Set A to 8 bit and X/Y to 16 bit
	lda	#0 ; Load 0 into A
	sta.l	m_meters ; Store A at m_meters variable (hide meters)
	IFNE	HALF_RES_30FPS
	jsl	hr_switch_to_192_l
	ENDC

	ifeq	1 ; Start conditional: If 1 = 0 (commented out code)
	lda	#100 ; Load 100 into A
	sta	specbuf ; Store A at specbuf var
	lda	#15 ; Load 15 into a
	sta	specbuf+1 ; Store A at specbuf var +1
	lda	#101 ; Load 101 into A
	sta	specbuf+2 ; Store A at specbuf var +2
	lda	#101 ; Load 101 into A
	sta	specbuf+3 ; Store A at specbuf var +3
	lda	#70 ; Load 70 into A
	sta	specbuf+4 ; Store A at specbuf var +4
	lda	#33 ; Load 33 intoA
	sta	specbuf+5 ; Store A at specbuf var +5
	lda	#6 ; Load 6 into A
	sta	specptr ; Store A at specbuf var
	endc ; End Conditional


	ai16 ; set A/X/Y to 16 bit
	lda	#-550 ; Load -550 into A
	sta	vram1addr ; Store A at VRAM transfer addr variable
	lda	#msg_1 ; Load MARIO text display data for the number 1
	sta	vram1len ; Store A at VRAM transfer length variable
	stz	vram2addr ; Store A at BG2 SCR (tilemap?) variable
	lda	#1 ; Load 1 into A
	sta	vram2len ; Store A at VRAM transfer length 2 variable
	stz	vram3addr ; Store A at VRAM transfer length 3 variable


	a8 ; Set A to 8 bit
	lda	#200 ; load 200 into A
	sta	c_type ; Store A to control type variable

; this appears to be responsible for drawing the stage totals (or at least some text) during the Game End Demo
stagescore	a16 ; Set A to 16 bit
	dec	vram2len ; Decrement VRAM transfer length 2 variable
	lbne	.skip ; Long branch to .skip sublabel if vram2len != 0
	ldx	vram2addr ; Load VRAM transfer length 2 variable into X
	cpx	specptr ; Compare X with specptr
	lbeq	.skip ; Long branch to .skip sublabel if vram2len = 0

	IFEQ	SPEED_MODE
	lda	#30 ; Load 30 into A
	ELSEIF
	lda	#60 ; 2x stage line interval at 30fps
	ENDC
	sta	vram2len ; Store A at VRAM transfer length 2 variable

	lda	#msg_stage ; Load MARIO text display data for "STAGE" into A
	ldx	#-500 ; Load -500 into X
	ldy	vram1addr ; Load VRAM transfer addr variable into Y
	jsr	makeendobj ; Go to makeendobj subroutine to create text on screen
	setpath ; set PATH

	lda	vram1len ; Load VRAM transfer length 1 into A
	ldx	#000 ; Load 000 into X
	ldy	vram1addr ; Load VRAM transfer addr 1 into Y
	jsr	makeendobj ; Go to makeendobj subroutine to create text on screen
	setpath ; set PATH
	inc	vram1len ; increment VRAM transfer length 1
	inc	vram1len ; increment VRAM transfer length 1

	ldx	vram2addr ; Load VRAM transfer length 2 variable into X
	lda	specbuf,x ; Load specbuf var + X into A
	inx ; increment X
	stx	vram2addr ; Store X to VRAM transfer length 2 variable
	and	#$ff ; AND A with $FF
	sta	tpa ; Store A to tpa var
	asl	a ; Arithmetic Shift Right A
	asl	a ; Arithmetic Shift Right A
	clc ; Clear carry flag
	adc	tpa ; Add tpa var to A
	clc ; Clear carry flag
	adc	#msg_00&WM ; add MARIO text display data for "00" &FFFF to A
	ldx	#600 ; Load 600 into X
	ldy	vram1addr ; Load VRAM transfer addr 1 into Y
	jsr	makeendobj ; Go to makeendobj subroutine to create text on screen
	setpath ; Set PATH

	lda	vram1addr ; Load VRAM transfer addr 1 into A
	clc ; Clear carry flag
	adc	#200 ; Add 200 to A
	sta	vram1addr ; store A to VRAM transfer addr 1 variable

	inc	vram3addr ; Increment Palette address variable
	inc	vram3addr ; Increment Palette address variable

.skip
	a8 ; Set A to 8 bit
	lda	c_type ; Load controller type into A
	cmp	#200 ; Compare with 200
	beq	.nod ; Branch to .nod sublabel if A != 200
	dec	c_type ; Decrement controller type variable
.nod
	jsl	transfer_l ; Go to transfer loop subroutine
	a8 ; Set A to 8 bit
	lda	c_type ; Load controller type into A
	cmp	#201 ; Compare A with 201
	lbne	stagescore ; Long branch to stagescore if c_type is not equal to 201

	jsr	maketotalscore ; Go to maketotalscore subroutine

	a16 ; Set A to 16 bit
	IFEQ	SPEED_MODE
	lda	#80 ; Load 80 into A
	ELSEIF
	lda	#160 ; 2x hold at 30fps before total score
	ENDC
.lp	pha ; Push A to stack
	jsl	transfer_l ; Go to transfer loop subroutine
	a16 ; Set A to 16 bit
	pla ; Pull A from stack
	dec	a ; Decrement A
	bne	.lp ; repeat until A = 0

	a8 ; Set A to 8 bit
	lda	#le_endtotalscore ; Load le_endtotalscore into A
	sta	levelfinished ; Store A to levelfinished var

	a16 ; Set A to 16 bit
	IFEQ	SPEED_MODE
	lda	#400-30 ; Load result of 400-30 into A
	ELSEIF
	lda	#(400-30)*2 ; Allow full viewoutofLB3 zoom + boost fly-past at 30fps
	ENDC
.lp2	pha ; Push A to stack
	jsl	transfer_l ; Go to transfer loop subroutine
	a16 ; Set A to 16 bit
	pla ; Pull A from stack
	pha ; Push A from stack
	cmp	#20 ; Compare A with 20
	bcs	.nnn ; branch to .nnn sublabel if A >= 20
	a8 ; Set A to 8 bit
	lda	#-1 ; Load -1 into A
	sta	fadedir ; Store at fadedir var
	a16 ; Set A to 16 bit
.nnn	pla ; Pull A from stack
	dec	a ; Decrement A
	bne	.lp2 ; Repeat until A = 0

	jsl	endseq_l ; Jump to End Sequence

	a8i16 ; Set A to 8 bit and X/Y to 16 bit
	bgm	staff ; Set BGM to Staff Roll (Main Theme)
	IFNE	MSU1
	msuplay	staffroll,norepeat
	ENDC
	lda	#creditsmap>>16 ; Load credits map shifted right by 16 into A
	ldx	#creditsmap&$7fff ; Load credits map &7fff into X
	sta	mapbank ; Store A at map bank var
	stx	mapptr ; Store X at map ptr var
	jsl	initgame_l ; Initialize game
	IFNE	UNIFIED_BUILD
	lda.l	hr_mode_active
	beq	.cred_nohr
	jsl	setcharmapfox_l
.cred_nohr
	ELSEIF
	IFNE	HALF_RES_30FPS
	jsl	setcharmapfox_l
	ENDC
	ENDC
	stz	levelfinished ; Store 0 to level finished flag
.lp3	jsl	setblack_l ; Go to set screen to black subroutine
	jsl	transfer_l ; Go to transfer loop subroutine
	a8 ; Set A to 8 bit
	lda	levelfinished ; Load level finished flag into A
	cmp	#le_endofcreds ; Compare with end of credits flag
	bne	.lp3 ; repeat until A = end of credits var

	jsr	maketotalscore2 ; Get total score

.lp4	jsl	transfer_l ; Go to transfer loop subroutine
	bra	.lp4 ; infinite loop



	shorta ; Tell SASM this uses 8 bit A
	longi ; Tell SASM this uses 16 bit X/Y
; Sets PATH for text objs during Game End Demo
setthepath	php ; Push processor status to stack
	a8 ; Set A to 8 bit
	phx ; Push X to stack
	ldx	vram3addr ; Load palette addr into X
	jmp	(.tab,x)
.tab	dw	.1&WM ;  Jump table
	dw	.2&WM
	dw	.3&WM
	dw	.4&WM
	dw	.5&WM
	dw	.6&WM
	dw	.7&WM
	dw	.8&WM
	dw	.9&WM
	dw	.10&WM
	dw	.11&WM
.1	plx ; Pull X from stack
	s_set_path	x,stage1 ; Set PATH to stage 1 PATH
	lda	#1 ; Load 1 into A
	jmp	checkifiamend ; Check if at end
.2	plx ; Pull X from stack
	s_set_path	x,stage2 ; Set PATH to stage 1 PATH
	lda	#2 ; Load 2 into A
	jmp	checkifiamend ; Check if at end
.3	plx ; Pull X from stack
	s_set_path	x,stage3 ; Set PATH to stage 1 PATH
	lda	#3 ; Load 3 into A
	jmp	checkifiamend ; Check if at end
.4	plx ; Pull X from stack
	s_set_path	x,stage4 ; Set PATH to stage 1 PATH
	lda	#4 ; Load 4 into A
	jmp	checkifiamend ; Check if at end
.5	plx ; Pull X from stack
	s_set_path	x,stage5 ; Set PATH to stage 1 PATH
	lda	#5 ; Load 5 into A
	jmp	checkifiamend ; Check if at end
.6	plx ; Pull X from stack
	s_set_path	x,stage6 ; Set PATH to stage 1 PATH
	lda	#6 ; Load 6 into A
	jmp	checkifiamend ; Check if at end
.7	plx ; Pull X from stack
	s_set_path	x,stage7 ; Set PATH to stage 1 PATH
	lda	#7 ; Load 7 into A
	jmp	checkifiamend ; Check if at end

.8	plx ; Pull X from stack
	s_set_path	x,total ; Set PATH to total ; Total Score
	plp ; Pull processor status from stack
	rts ; Return from subroutine
.9	plx ; Pull X from stack
	s_set_path	x,totaln ; Set PATH to totaln ; Total Score Number
	plp ; Pull processor status from stack
	rts ; Return from subroutine
.10	plx ; Pull X from stack
	s_set_path	x,ave ; Set PATH to ave ; Average Score
	plp ; Pull processor status from stack
	rts ; Return from subroutine
.11	plx ; Pull X from stack
	s_set_path	x,aven ; Set PATH to aven ; Average Score Number
	plp ; Pull processor status from stack
	rts ; Return from subroutine

	shorta ; Tell SASM this uses 8 bit A
	longi ; Tell SASM this uses 16 bit X/Y
checkifiamend ; check if at end
	cmp	specptr ; Compare special pointer with whatever's in A
	jne	.ok ; Jump if not equal to .ok sublabel
	IFEQ	SPEED_MODE
	lda	#30 ; Load 30 into A
	ELSEIF
	lda	#60 ; Load 60 into A
	ENDC
	sta	c_type ; Store A at controller type var
.ok	plp ; Pull processor status from stack
	rts ; return from subroutine

;------------------------
maketotalscore
	a8 ; Set A to 8 bit
	lda	#1 ; load 1 into A
	sta	c_type ; Store A at controller type var

	ai16 ; Set A/X/Y to 16 bit
	lda	#14 ; Load 14 into A
	sta	vram3addr ; Store A at palette addr var

	jsr	calctotalscore ; Calculate total score
	lda	tpa ; Load tpa into A
	sta.l	m_x1 ; Store A into MARIO chip X var ;divisor
	lda	specptr ; Load special pointer into A
	sec ; Set carry flag
	sbc.l	maintempalc ; Subtract var from A
	sta.l	m_y1 ; Store A into MARIO chip Y var ;dividend
	call_mario	mkrisdivu3115 ; Tell MARIO chip to do division
	lda.l	m_x1 ; Load MARIO chip Y var containing quotient into A
	sta	kval1 ; Store A at kval1 var
	asl	a ; Arithmetic shift left A
	asl	a ; Arithmetic shift left A
	clc ; Clear carry flag
	adc	kval1 ; Add kval1 var to A
	clc ; Clear carry flag
	adc	#msg_00&WM ; add MARIO text display data for "00" &FFFF to A
	pha ; Push A to stack


	lda	#msg_total&WM ; Load MARIO text data for "TOTAL SCORE" into A
	ldx	#0 ; Load 0 into X
	ldy	#-1600 ; Load -1600 into Y
	jsr	makeendobj ; Go to makeendobj subroutine to create text on screen
	setpath ; Set PATH
	a16 ; Set A to 16 bit
	inc	vram3addr ; increment palette addr var
	inc	vram3addr ; increment palette addr var
	IFEQ	SPEED_MODE
	lda	#25 ; Load 25 into A
	ELSEIF
	lda	#50 ; 2x pause at 30fps
	ENDC
.wait	pha ; Push A to stack
	jsl	transfer_l ; Go to transfer loop subroutine
	a16 ; Set A to 16 bit
	pla ; Pull A from stack
	dec	a ; Decrement A
	bne	.wait ; Repeat until A = 0

	a16 ; Set A to 16 bit
	jsr	calctotalscore ; Get total score
	lda	tpa ; Load tpa into A
	sta	cla2 ; Store A at target % var
	lda	#-200 ; Load -200 into A
	sta	cla1 ; Store A at current % var
	lda	cla2 ; Load target % var
	ldx	#-1 ; Load -1 into X
.sub100	inx ; Increment X
	sec ; Set carry flag
	sbc	#100 ; Subtract 100 from A
	jns	.sub100 ; jump if A is + or 0
	clc ; Clear carry flag
	adc	#100 ; add 100 to A
	sta	cla2 ; Store A at target % var
	txa ; Transfer X to A
	ora	#0 ; OR A with 0
	je	.sub10do ; Jump tp sub10do if equal?
	ldx	#-300 ; Load -300 into X
	ldy	#-1400 ; Load -1400 into Y
	jsr	makeendobjn ; Go to makeendobjn subroutine to create text on screen
	setpath ; Set PATH
.sub10do	lda	cla2 ; Load target % var into A
	ldx	#-1 ; Load -1 into X
.sub10	inx ; Increment X
	sec ; Set carry flag
	sbc	#10 ; Subtract 10 from A
	jns	.sub10 ; Jump to .sub10 if A is + or 0
	clc ; Clear carry flag
	adc	#10 ; Add 10 to A
	sta	cla2 ; Store target % var into A
	txa ; Transfer X to A
	ora	#0 ; OR A with 0
	ldx	#-150 ; Load -150 into X
	ldy	#-1400 ; Load -1400 into Y
	jsr	makeendobjn ; Go to makeendobjn subroutine to create text on screen
	setpath ; Set PATH
.sub1do	lda	cla2 ; Load target % var into A
	ldx	#000 ; Load 000 into X
	ldy	#-1400 ; Load -1400 into Y
	jsr	makeendobjn ; Go to makeendobjn subroutine to create text on screen
	setpath ; Set PATH
	lda	#0 ; Load 0 into A
	ldx	#150 ; Load 150 into X
	ldy	#-1400 ; Load -1400 into Y
	jsr	makeendobjn ; Go to makeendobjn subroutine to create text on screen
	setpath ; Set PATH
	lda	#0 ; Load 0 into A
	ldx	#300 ; Load 300 into X
	ldy	#-1400 ; Load -1400 into Y
	jsr	makeendobjn ; Go to makeendobjn subroutine to create text on screen
	setpath ; Set PATH

	a16 ; set A to 16 bit
	inc	vram3addr ; increment palette addr var
	inc	vram3addr ; increment palette addr var
	IFEQ	SPEED_MODE
	lda	#25 ; Load 25 into A
	ELSEIF
	lda	#50 ; 2x pause at 30fps
	ENDC
.wait2	pha ; Push A to stack
	jsl	transfer_l ; Go to transfer loop subroutine
	a16 ; Set A to 16 bit
	pla ; Pull A from stack
	dec	a ; Decrement A
	bne	.wait2 ; repeat until A = 0


	lda	#msg_ave&WM ; Load MARIO text data for "AVERAGE SCORE" into A
	ldx	#0 ; Load 0 into X
	ldy	#-850 ; Load -850 into Y
	jsr	makeendobj ; Go to makeendobj subroutine to create text on screen
	setpath ; Set PATH
	inc	vram3addr ; increment palette addr var
	inc	vram3addr ; increment palette addr var

	IFEQ	SPEED_MODE
	lda	#25 ; Load 25 into A
	ELSEIF
	lda	#50 ; 2x pause at 30fps
	ENDC
.wait3	pha ; Push A to stack
	jsl	transfer_l ; Go to transfer loop subroutine
	a16 ; Set A to 16 bit
	pla ; Pull A from stack
	dec	a ; Decrement A
	bne	.wait3 ; Repeat until A = 0

	pla ; Pull A from stack
	ldx	#0 ; Load 0 into X
	ldy	#-650 ; Load -650 into Y
	jsr	makeendobj ; Go to makeendobj subroutine to create text on screen
	setpath ; Set PATH
	inc	vram3addr ; increment palette addr var
	inc	vram3addr ; increment palette addr var

	a8 ; Set A to 8 bit
	stz	c_type ; Store 0 at controller type var
	a16 ; Set A to 16 bit
.fail
	rts ; Return from subroutine

	longa ; Tell SASM this uses 16 bit A
	longi ; Tell SASM this uses 16 bit X/Y
calctotalscore_l ; Calculate total score
	jsr	calctotalscore ; Calculate total score
	rtl ; Return from subroutine (Long)

calctotalscore	stz	tpa		;add all special perc and print it *100
	lda	#0 ; Load 0 into A
	sta.l	maintempalc ; Store A to var
	ldx	#0 ; Load 0 into X
.addlp	cpx	specptr ; Compare X with special pointer
	beq	.addx ; Branch if X = 0
	lda.l	specbuf,x ; Load special buffer + X into A
	and	#$ff ; AND A with $FF
	cmp	#101 ; Compare A with 101
	bne	.ok ; Branch to OK if A !=0
	lda.l	maintempalc ; Load var into A
	inc	a ; Increment A
	sta.l	maintempalc ; Store A to var
	lda	#0 ; Load 0 into A
.ok	clc ; Clear carry flag
	adc	tpa ; Add tpa to A
	sta	tpa ; Store A to tpa
	inx ; Increment X
	bra	.addlp ; Branch to .addlp sublabel
.addx	rts ; Return from subroutine

; Position for "TOTAL SCORE" text
totalxpos	equ	500
	IFNE	MODE3_256X224_8BPP
	IFNE	ZOOM_FOCAL_SCALE
totalypos	equ	540
	ELSEIF
totalypos	equ	750
	ENDC
	ELSEIF
totalypos	equ	750
	ENDC
totalzpos	equ	3600

maketotalscore2
	ai16 ; Set A/X/Y to 16 bit
	jsr	calctotalscore ; get total score
	lda	tpa ; Load A into tpa
	sta.l	m_x1 ; Store A into MARIO chip X var ;divisor
	lda	specptr ; Load special pointer var
	sec ; Set carry flag
	sbc.l	maintempalc ; Subtract var from A
	sta.l	m_y1 ; Store A into MARIO chip Y var ;dividend
	call_mario	mkrisdivu3115 ; Tell MARIO chip to do division
	lda.l	m_x1 ; Load MARIO chip Y var containing quotient into A
	sta	kval1 ; Store A to kval1 var
	asl	a ; Arithmetic shift left A
	asl	a ; Arithmetic shift left A
	clc ; Clear carry flag
	adc	kval1 ; Add kval1 var to A
	clc ; Clear carry flag
	adc	#msg_00&WM ; add MARIO text display data for "00" &FFFF to A
	pha ; Push A to stack


	lda	#msg_total&WM ; Load MARIO text display data for "TOTAL SCORE" &FFFF to A
	ldx	#totalxpos ; Load X pos into X
	ldy	#totalypos ; Load Y pos into Y
	jsr	makeendobj2 ; Go to makeendobj subroutine to create text on screen
	a16 ; Set A to 16 bit
	IFEQ	SPEED_MODE
	lda	#10 ; Load 10 into A
	ELSEIF
	lda	#20 ; Load 20 into A
	ENDC
.wait	pha ; Push A to stack
	jsl	transfer_l ; Go to transfer loop subroutine
	a16 ; Set A to 16 bit
	pla ; Pull A from stack
	dec	a ; Decrement A
	bne	.wait ; Repeat until A = 0

	a16 ; Set A to 16 bit
	jsr	calctotalscore ; Get total score
	lda	tpa ; Load A into tpa
	sta	cla2 ; Store A at target % var
	lda	#-200 ; Load -200 into A
	sta	cla1 ; Store A at current % var
	lda	cla2 ; Load current % var into A
	ldx	#-1 ; Load -1 into X
.sub100	inx ; Increment X
	sec ; set carry flag
	sbc	#100 ; Subtract 100 from A
	jns	.sub100 ; Jump to .sub100 sublabel if not negative?
	clc ; clear carry flag
	adc	#100 ; Add 100 to A
	sta	cla2 ; Store A at target % var
	txa ; Transfer x to A
	ora	#0 ; OR A with 0
	je	.sub10do ; Jump to .sub10do sublabel if equal to 0
	ldx	#totalxpos-300 ; Load result of Total X pos - 300 into X
	ldy	#totalypos+150 ; Load result of Total Y pos - 150 into Y
	jsr	makeendobjn2 ; Go to makeendobjn2 to create text on screen
.sub10do	lda	cla2 ; Load current % var into A
	ldx	#-1 ; Load -1 into X
.sub10	inx ; Increment X
	sec ; Set carry flag
	sbc	#10 ; Subtract 10 from A
	jns	.sub10 ; Jump to .sub10 sublabel if A is + or 0
	clc ; Clear carry flag
	adc	#10 ; Add 10 to A
	sta	cla2 ; Store A at target % var
	txa ; transfer X to A
	ora	#0 ; OR A with 0
	ldx	#totalxpos-150 ; Load result of Total X pos - 150 into X
	ldy	#totalypos+150 ; Load result of Total Y pos + 150 into Y
	jsr	makeendobjn2 ; Go to makeendobjn2 to create text on screen
.sub1do	lda	cla2 ; Load current % var into A
	ldx	#totalxpos+0 ; Load totalxpos+0 into A
	ldy	#totalypos+150 ; Load result of Total Y pos + 150 into Y
	jsr	makeendobjn2 ; Go to makeendobjn2 to create text on screen
	lda	#0 ; Load 0 into A
	ldx	#totalxpos+150 ; Load result of Total X pos + 150 into X
	ldy	#totalypos+150 ; Load result of Total Y pos + 150 into Y
	jsr	makeendobjn2 ; Go to makeendobjn2 to create text on screen
	lda	#0 ; Load 0 into A
	ldx	#totalxpos+300 ; Load result of Total X pos + 300 into X
	ldy	#totalypos+150 ; Load result of Total Y pos + 150 into Y
	jsr	makeendobjn2 ; Go to makeendobjn2 to create text on screen
	a16 ; Set A to 16 bit
	IFEQ	SPEED_MODE
	lda	#10 ; Load 10 into A
	ELSEIF
	lda	#20 ; Load 20 into A
	ENDC
.wait2	pha ; Push A to stack
	jsl	transfer_l ; go to transfer loop subroutine
	a16 ; Set A to 16 bit
	pla ; Pull A from stack
	dec	a ; Decrement A
	bne	.wait2 ; Repeat until A = 0


	lda	#msg_ave&WM ; Load MARIO text data for "AVERAGE SCORE" into A
	ldx	#totalxpos ; Load total X pos into X
	ldy	#totalypos+300 ; Load total Y pos + 300 into Y
	jsr	makeendobj2 ; Go to makeendobj2 to create text on screen

	a16 ; Set A to 16 bit
	IFEQ	SPEED_MODE
	lda	#10 ; Load 10 into A
	ELSEIF
	lda	#20 ; Load 20 into A
	ENDC
.wait3	pha ; Push A to stack
	jsl	transfer_l ; Go to transfer loop subroutine
	a16 ; Set A to 16 bit
	pla ; Pull A from stack
	dec	a ; Decrement A
	bne	.wait3 ; Repeat until A = 0

	pla ; Pull A from stack
	ldx	#totalxpos+0 ; Load result of Total X pos + 0 into X
	ldy	#totalypos+450 ; Load result of Total Y pos + 450 into Y
	jsr	makeendobj2 ; Go to makeendobj2 to create text on screen
.fail
	rts ; Return from subroutine


	longa ; Tell SASM this uses 16 bit A
	longi ; Tell SASM this uses 16 bit X/Y
makenumt	asl	a ; Arithmetic shift left A, multiplying A by 2
	clc ; Clear carry
	adc	#msg_0&WM ; add MARIO text display data for "0" &FFFF to A
makenump	sta	kval1 ; Store A at kval1 var
	a8 ; Set A to 8 bit
	phb ; Push data bank to stack
	lda	#$7e ; Load $7E into A
	pha ; Push A to stack
	plb ; Pull B from stack
	ldx	allst ; Load all strats var into X
	s_make_obj	#zaco_4,.fail ; Make object with zaco_4 model that calls .fail sublabel
	tyx ; Transfer Y to X
	s_set_strat	x,patht_istrat ; Set strat (of zaco_4 obj?) to text path strat/path thing
	s_text_obj	x,kval1,#14 ; Create text object containing text in kval1 with color 14 (White)
	s_set_alvar	B,x,al_ty,#7 ; Set alvar: Size B,text obj,al type 7(?)
	s_set_path	x,total ; Set path of text object to "TOTAL SCORE" path
	ldy		viewpt ; ???
	s_copy_pos	x,y ; Copy position of text object to Y (what's Y?)
	a16 ; Set A to 16 bit
	lda	al_worldx,x ; Load World X pos into A
	clc ; Clear carry flag
	adc	cla1 ; Add current % to A
	sta	al_worldx,x ; Store A at world X pos
	a8 ; Set A to 8 bit
	s_add_alvar W,x,al_worldy,#1100 ; Add alvar: Size W,text obj,World Y pos,#1100 (Add 1100 to Y pos of text obj)
	s_add_alvar W,x,al_worldz,#4000 ; Add alvar: Size W,text obj,World Z pos,#4000 (Add 4000 to Z pos of text obj)
.fail	plb ; Pull data bank from stack
	a16 ; Set A to 16
	lda	cla1 ; Load current % into A
	clc ; Clear carry flag
	adc	#150 ; Add 150 to A
	sta	cla1 ; Store A to current %
	rts ; Return from subroutine


	longa ; Tell SASM this uses 16 bit A
	longi ; Tell SASM this uses 16 bit X/Y
makeendobjn	asl	a ; Arithmetic shift left A, multiplying A by 2
	clc ; Clear carry flag
	adc	#msg_0&WM ; add MARIO text display data for "0" &FFFF to A
makeendobj	sta	kval1 ; Store A at kval1
	stx	ktpx ; Store X at ktpx var
	sty	ktpy ; Store Y at ktpy var
	php ; Push processor status to stack
	a8 ; Set A to 8 bit
	phb ; Push data bank to stack
	lda	#$7e ; Load $7E into A
	pha ; Push A to stack
	plb ; Pull data bank from stack
	ldx		allst ; Load all strats var into X
	s_make_obj	#zaco_4,.fail ; Make object with zaco_4 model that calls .fail sublabel
	tyx ; Transfer Y to X
	s_set_strat	x,patht_istrat ; Set strat (of zaco_4 obj?) to text path strat/path thing
	s_text_obj	x,kval1,#3 ; Create text object containing text in kval1 with color 3 (Dark Yellow)
	s_set_alvar	B,x,al_ty,#3 ; Set alvar: Size B,text obj,al type 3(?)
	s_set_path	x,total ; Set path of text object to "TOTAL SCORE" path
	ldy	viewtoobj	playpt ; ???
	s_copy_pos	x,y ; Copy position of text object to Y (what's Y?)
	s_add_alvar W,x,al_worldx,ktpx ; Add alvar: Size W,text obj,World X pos,ktpx (Add ktpx to X pos of text obj)
	s_add_alvar W,x,al_worldy,ktpy ; Add alvar: Size W,text obj,World Y pos,ktpy (Add ktpy to Y pos of text obj)
	s_add_alvar W,x,al_worldz,#4000 ; Add alvar: Size W,text obj,World Z pos,#4000 (Add #4000 to Z pos of text obj)
	a8 ; Set A to 8 bit
.fail	plb ; Pull data bank from stack
	plp ; Pull processor status from stack
	rts ; Return from subroutine

	longa ; Tell SASM this uses 16 bit A
	longi ; Tell SASM this uses 16 bit X/Y
makeendobjn2	asl	a ; Arithmetic shift left A, multiplying A by 2
	clc ; clear carry flag
	adc	#msg_0&WM
makeendobj2	sta	kval1
	stx	ktpx
	sty	ktpy
	php ; Push processor status to stack
	a8 ; Set A to 8 bit
	phb ; Push data bank to stack
	lda	#$7e ; Load $7E into A
	pha ; Push A to stack
	plb ; Pull data bank from stack
	ldx		allst ; Load all strats var into X
	s_make_obj	#zaco_4,.fail ; Make object with zaco_4 model that calls .fail sublabel
	tyx ; Transfer Y to X
	s_set_strat	x,patht_istrat ; Set strat (of zaco_4 obj?) to text path strat/path thing
	s_text_obj	x,kval1,#5 ; Create text object containing text in kval1 with color 5 (Dark Blue)
	s_set_alvar	B,x,al_ty,#3 ; Set alvar: Size B,text obj,al type 3(?)
	s_set_path	x,fadeintotal ; Set path of text object to fadeintotal path
	ldy	playpt ; ???
	s_copy_pos	x,y ; Copy position of text object to Y (what's Y?)
	s_add_alvar W,x,al_worldx,ktpx ; Add alvar: Size W,text obj,World X pos,ktpx (Add ktpx to X pos of text obj)
	s_add_alvar W,x,al_worldy,ktpy ; Add alvar: Size W,text obj,World Y pos,ktpy (Add ktpy to Y pos of text obj)
	s_add_alvar W,x,al_worldz,#totalzpos ; Add alvar: Size W,text obj,World Z pos,#totalzpos (Add #totalzpos to Z pos of text obj)
.fail	a8 ; Set A to 8 bit
	plb ; Pull data bank from stack
	plp ; Pull processor status from stack
	rts ; Return from subroutine


;----------------------------------------------------------------------------------------------
nametxt	dw	peppytxt&WM,falcotxt&WM,slippytxt&WM ; Name text for Peppy, Falco, and Slippy
	IFNE	UNIFIED_BUILD
namepos	dw	15,96,173 ; Screen positions for names (add +16 when w_fullres != 0)
deadnamepos	dw	11,91,170 ; Screen positions for "IS DOWN" text
namegfxpos	db	2,11*8 ; Position for Peppy name gfx (+2 col, +16 y when w_fullres != 0)
	db	12,11*8 ; Position for Falco name gfx
	db	22,11*8 ; Position for Slippy name gfx
	ELSEIF
	IFNE	FULL_RES_256X224
namepos	dw	31,112,189
deadnamepos	dw	27,107,186
namegfxpos	db	4,13*8
	db	14,13*8
	db	24,13*8
	ELSEIF
	IFNE	MODE3_256X224_8BPP
namepos	dw	31,112,189
deadnamepos	dw	27,107,186
namegfxpos	db	4,11*8
	db	14,11*8
	db	24,11*8
	ELSEIF
namepos	dw	15,96,173 ; Screen positions for names
deadnamepos	dw	11,91,170 ; Screen positions for "IS DOWN" text if teammate(s) are down
namegfxpos	db	2,11*8 ; Position for Peppy name gfx
	db	12,11*8 ; Position for Falco name gfx
	db	22,11*8 ; Position for Slippy name gfx
	ENDC
	ENDC
	ENDC

calcstageperc	php ; Push processor status to stack
	; take 7% of total killed for every teammate alive and add to total killed
	; Check if any teammates are down
	ai8 ; Set A/X/Y to 8 bit
	lda	#0 ; Load 0 into A
	ldx	bunny ; Load Peppy's HP into X
	beq	.deadpeppy ; Branch to .deadpeppy sublabel if Peppy's HP is 0
	clc ; Clear carry flag
	adc	#5 ; Add 5 to A
.deadpeppy	ldx	frog ; Load Slippy's HP into X
	beq	.deadslippy ; Branch to .deadslippy if Slippy's HP is 0 ; Slippy's dead
	clc ; Clear carry flag
	adc	#5 ; Add 5 to A
.deadslippy	ldx	cock ; Load Falco's HP into X
	beq	.deadfalco ; Branch to .deadfalco sublabel if Falco's HP is 0
	clc ; Clear carry flag
	adc	#5 ; add 5 to A
.deadfalco	ai16 ; set A/X/Y to 16 bit ; NICE
	and	#$ff ; AND A with $FF
	sta	tpa ; store A to tpa var

	a8 ; Set A to 8 bit
	stz	stageclear ; Store 0 at stage clear var

;--------------------------------------
	a16 ; Set A to 16 bit
	lda	specialobjtotal ; Load special obj total into A
	and	#$ff ; AND A with $FF
	beq	.zero ; Branch to .zero sublabel 
	sta.l	m_y1 ; Store A to MARIO chip Y value
	lda	specials_dead ; Load dead specials count into A
	and	#$ff ; AND A with $FF
	sta.l	m_x1 ; Store A to MARIO chip X value
	call_mario	mcalcperc ; Tell MARIO chip to calculate percentage
	lda.l	m_x1 ; Load MARIO chip X value to A
.zero	clc ; Clear carry flag
	adc	tpa ; Add tpa var to A
	cmp	#100 ; Compare A with #100
	bcc	.n100 ; Branch to .n100 sublabel if A < 100
	lda	#100 ; Load 100 into A
.n100	sta	cla2 ; Store A at target % variable
	plp ; Pull processor status from stack
	rts ; Return from subroutine


end_level_seq	ai16 ; Set A/X/Y to 16 bit
	jsr	calcstageperc ; Get stage score

	lda	levelfinished ; Load level finished flag into A
	cmp	#le_endofgame ; Compare A with end of game var
	lbeq	finis1 ; Long branch to finis1 if comparison is equal
	IFNE	HALF_RES_30FPS
	jsl	hr_switch_to_192_l
	ENDC
	IFNE	UNIFIED_BUILD
	a8
	lda.l	opt_widescreen
	beq	.els_nows
	jsl	ws_eol_vscale_init_l
.els_nows
	ai16
	ENDC


;  what ALCS used are...
;  cla1 - current percentage
;  cla2 - target percentage
;  clb1 - 0 = prt graph, 1=print bonus, 2=graph and credit sound and dec clb1,  3=graph and dec clb1
;  clb2 - 1 = exit printing loop, 1 =  exit to planets, 2 = exit printing loop but display screen
;  clam - 0 = increment cla1 to cla2 1=nothing 2=add value <>0 <>1 <>2 = decrement
;  clbm - old total score
;  plotx1 - counter to display fox sprite and inc credit.

	ai16 ; Set A/X/Y to 16 bit
	jsr	calctotalscore ; Get total score
	lda	tpa ; Load tpa var into A
	sta	clbm ; Store A at old total score var
  
	stz	cla1 ; Store 0 at current % variable
	stz	clb1 ; Store 0, print graph
	stz	clam ; Store 0, incrementing cla1 to cla2
	stz	plotx1 ; store zero to credit counter
printspeclp
	jsl	transfer_l ; Go to transfer loop subroutine

	ai16 ; Set A/X/Y to 16 bit
	IFNE	UNIFIED_BUILD
	lda	#16
	ldy	#44-4
	jsr	u_set_mxy_fr
	lda	#totalscoretxt&WM
	sta.l	m_txtdata
	call_mario	mprintstr
	ELSEIF
	IFNE	FULL_RES_256X224
	clrmes	totalscoretxt,32,60-4	;total score
	ELSEIF
	IFNE	MODE3_256X224_8BPP
	clrmes	totalscoretxt,32,44-4	;total score (256x192 centered)
	ELSEIF
	clrmes	totalscoretxt,16,44-4	;total score
	ENDC
	ENDC
	ENDC

	a16 ; set A to 16 bit
	jsr	calctotalscore ; Get total score
	lda	tpa ; Load tpa var into A
	sta.l	m_z1 ; Store A at MARIO chip Z var

	IFNE	UNIFIED_BUILD
	lda	#176
	ldy	#39
	jsr	u_set_mxy_fr
	ELSEIF
	IFNE	FULL_RES_256X224
	lda	#192
	sta.l	m_x1
	lda	#55
	sta.l	m_y1
	ELSEIF
	IFNE	MODE3_256X224_8BPP
	lda	#192
	sta.l	m_x1
	lda	#39
	sta.l	m_y1
	ELSEIF
	lda	#176 ; Load 176 into A
	sta.l	m_x1 ; Store A (Long) at MARIO chip X var
	lda	#39 ; Load 39 into A
	sta.l	m_y1 ; Store A (Long) at MARIO chip Y var
	ENDC
	ENDC
	ENDC
	;this subtracts 8 from x1 if >=100 and adds 8 if <10
	call_mario mprtperc	; Tell MARIO chip to print percentage?

	call_mario mprt2zeros ; Tell MARIO chip to print 2 zeroes


	lda	clb1 ; Load screen print status into A
	beq	.graph ; branch to .graph if A != 0
	dec	a ; Decrement A
	bne	.graph ; branch to .graph if A != 9

	IFNE	UNIFIED_BUILD
	lda	#16
	ldy	#24
	jsr	u_set_mxy_fr
	lda	#bonustxt&WM
	sta.l	m_txtdata
	call_mario	mprintstr
	ELSEIF
	IFNE	FULL_RES_256X224
	clrmes	bonustxt,32,40 ;print 'bonus...'
	ELSEIF
	IFNE	MODE3_256X224_8BPP
	clrmes	bonustxt,32,24 ;print 'bonus...' (256x192 centered)
	ELSEIF
	clrmes	bonustxt,16,24 ;print 'bonus...'
	ENDC
	ENDC
	ENDC

	lda	plotx1
	lbeq	.doneg
	dec	a
	sta	plotx1
	cmp	#1
	lbne	.doneg
	a8

	inc	credits
	lda	#1
	sta	onecredspr

	a16
	jmp	.doneg
.graph
	sta	clb1
	cmp	#2 ;bonus sound
	bne	.nc
	a8
	trigse	01ah
	a16
	IFEQ	SPEED_MODE
	lda	#10
	ELSEIF
	lda	#20
	ENDC
	sta	plotx1
.nc
	IFNE	UNIFIED_BUILD
	lda	#16
	ldy	#24
	jsr	u_set_mxy_fr
	lda	#scoretxt&WM
	sta.l	m_txtdata
	call_mario	mprintstr
	lda	#60
	ldy	#24
	jsr	u_set_mxy_fr
	lda	cla1
	sta.l	m_xp2
	call_mario	mshowpercgraph
	lda	#176
	ldy	#24
	jsr	u_set_mxy_fr
	lda.l	m_y1
	ELSEIF
	IFNE	FULL_RES_256X224
	clrmes	scoretxt,32,40

	lda	#76
	sta.l	m_x1

	lda	#40

	sta.l	m_y1
	lda	cla1
	sta.l	m_xp2
	call_mario	mshowpercgraph

	lda	#192
	sta.l	m_x1

	lda	#40
	ELSEIF
	IFNE	MODE3_256X224_8BPP
	clrmes	scoretxt,32,24

	lda	#76
	sta.l	m_x1

	lda	#24

	sta.l	m_y1
	lda	cla1
	sta.l	m_xp2
	call_mario	mshowpercgraph

	lda	#192
	sta.l	m_x1

	lda	#24
	ELSEIF
	clrmes	scoretxt,16,24

	lda	#60
	sta.l	m_x1

	lda	#24

	sta.l	m_y1
	lda	cla1
	sta.l	m_xp2
	call_mario	mshowpercgraph

	lda	#176
	sta.l	m_x1

	lda	#24
	ENDC
	ENDC
	ENDC

	sta.l	m_y1
	lda	cla1
	sta.l	m_z1
	call_mario	mprtperc

	lda.l	m_x1
	clc
	adc	#4
	sta.l	m_x1
	lda	#percenttxt2&WM
	sta.l	m_txtdata
	call_mario	mprintstr
.doneg

	lda	clam			;no increment
	bne	.ok
	IFNE	SPEED_MODE
	lda	gameframe
	bit	#1
	bne	.doneadd
	ENDC
	a8
	trigse	$12
	a16

	lda	cla1
	clc
	adc	#3
	sta	cla1

	cmp	cla2
	jl	.doneadd

	lda	cla2
	sta	cla1
	IFEQ	SPEED_MODE
	lda	#20
	ELSEIF
	lda	#40
	ENDC
	sta	clam
	bra	.doneadd
.ok
	cmp	#1
	beq	.doneadd
	dec	a
	sta	clam
	cmp	#2
	bne	.doneadd
	a8
	trigse	011h
	ldx	specptr			;add to buffer
	lda	cla2
	sta.l	specbuf,x
	inx
	stx	specptr
	a16
	jsr	checkbonus
.doneadd

;----------------
	a16
	IFNE	UNIFIED_BUILD
	IFEQ	GERMAN
	lda	#48
	ELSEIF
	lda	#16
	ENDC
	ldy	#69
	jsr	u_set_mxy_fr
	lda	#teamtxt&WM
	sta.l	m_txtdata
	call_mario	mprintstr
	lda	#11
	ldy	#136
	jsr	u_set_mxy_fr
	lda.l	m_x1
	sta	ktpx
	ldx	#0
	ldy	#0
.lp
	longa
	lda	ktpx
	phy
	ldy	#136
	jsr	u_set_mxy_fr
	ply
	lda	ktpx
	sta.l	m_x1
	lda.w	friends_hp,y
	and	#$ff
	sta.l	m_z1
	phx
	a8
	lda	#mshowteammate>>16
	ldx	#mshowteammate&WM
	jsl	runmario_l
	plx

	phx
	a16
	lda.l	m_z1
	beq	.dead
	lda.l	namepos,x
	phy
	ldy	#150
	jsr	u_set_mxy_fr
	ply
	lda.l	nametxt,x
	sta.l	m_txtdata
	a8
	lda	#mprintstr>>16
	ldx	#mprintstr&WM
	jsl	runmario_l
	bra	.notdead
.dead
	longa
	lda.l	namepos,x
	phy
	ldy	#137
	jsr	u_set_mxy_fr
	ply
	lda.l	nametxt,x
	sta.l	m_txtdata
	a8
	lda	#mprintstr>>16
	ldx	#mprintstr&WM
	jsl	runmario_l
	a16
	plx
	phx
	lda.l	deadnamepos,x
	phy
	ldy	#151
	jsr	u_set_mxy_fr
	ply
	ELSEIF
	IFNE	FULL_RES_256X224
	IFEQ	GERMAN
	clrmes	teamtxt,64,85
	ELSEIF ; german = 1
	clrmes	teamtxt,32,85
	ENDC

	ldx	#0
	ldy	#0
	lda	#27
	sta.l	m_x1
	sta	ktpx
.lp
	longa
	lda	#152
	sta.l	m_y1
	lda.w	friends_hp,y
	and	#$ff
	sta.l	m_z1
	phx
	a8
	lda	#mshowteammate>>16
	ldx	#mshowteammate&WM
	jsl	runmario_l
	plx

	phx
	a16
	lda.l	m_z1
	beq	.dead
	lda.l	namepos,x
	sta.l	m_x1
	lda	#166
	sta.l	m_y1
	lda.l	nametxt,x
	sta.l	m_txtdata
	a8
	lda	#mprintstr>>16
	ldx	#mprintstr&WM
	jsl	runmario_l
	bra	.notdead
.dead
	longa
	lda.l	namepos,x
	sta.l	m_x1
	lda	#153
	sta.l	m_y1
	lda.l	nametxt,x
	sta.l	m_txtdata
	a8
	lda	#mprintstr>>16
	ldx	#mprintstr&WM
	jsl	runmario_l
	a16
	plx
	phx
	lda.l	deadnamepos,x
	sta.l	m_x1
	lda	#167
	sta.l	m_y1
	ELSEIF
	IFNE	MODE3_256X224_8BPP
	IFEQ	GERMAN
	clrmes	teamtxt,64,69		;print "shield of team mate" (256x192 centered)
	ELSEIF ; german = 1
	clrmes	teamtxt,32,69		;print "shield of team mate"
	ENDC

	ldx	#0
	ldy	#0
	lda	#27			;position (256px centered under portraits)
	sta.l	m_x1
	sta	ktpx
	ELSEIF
	IFEQ	GERMAN
	clrmes	teamtxt,48,69		;print "shield of team mate"
	ELSEIF ; german = 1
	clrmes	teamtxt,16,69		;print "shield of team mate"
	ENDC

	ldx	#0
	ldy	#0
	lda	#11			;position
	sta.l	m_x1
	sta	ktpx
	ENDC
.lp
	longa
	lda	#136
	sta.l	m_y1
	lda.w	friends_hp,y
	and	#$ff
	sta.l	m_z1
	phx
	a8
	lda	#mshowteammate>>16
	ldx	#mshowteammate&WM
	jsl	runmario_l
	plx

	phx
	a16
	lda.l	m_z1
	beq	.dead
	lda.l	namepos,x		;print name
	sta.l	m_x1
	lda	#150
	sta.l	m_y1
	lda.l	nametxt,x
	sta.l	m_txtdata
	a8
	lda	#mprintstr>>16
	ldx	#mprintstr&WM
	jsl	runmario_l
	bra	.notdead
.dead
	longa
	lda.l	namepos,x		;print name
	sta.l	m_x1
	lda	#137
	sta.l	m_y1
	lda.l	nametxt,x
	sta.l	m_txtdata
	a8
	lda	#mprintstr>>16
	ldx	#mprintstr&WM
	jsl	runmario_l
	a16
	plx
	phx
	lda.l	deadnamepos,x		;print dead
	sta.l	m_x1
	lda	#151
	sta.l	m_y1
	ENDC
	ENDC
	lda	#deadtxt&WM
	sta.l	m_txtdata
	a8
	lda	#mprintstr>>16
	ldx	#mprintstr&WM
	jsl	runmario_l
.notdead	plx

	phx

	lda.l	namegfxpos,x
	IFNE	UNIFIED_BUILD
	pha
	lda.l	w_fullres
	beq	.u_ng_192
	pla
	clc
	adc	#2
	sta.l	m_bigx
	lda.l	namegfxpos+1,x
	clc
	adc	#16
	sta.l	m_bigy
	bra	.u_ng_ok
.u_ng_192
	pla
	sta.l	m_bigx
	lda.l	namegfxpos+1,x
	sta.l	m_bigy
.u_ng_ok
	ELSEIF
	sta.l	m_bigx
	lda.l	namegfxpos+1,x
	sta.l	m_bigy
	ENDC
	lda	#0
	sta.l	m_bigx+1
	sta.l	m_bigy+1

	lda.w	friends_hp,y
	bne	.stillalive
	lda	gameframe
	and	#1
	a16
	bne	.oneframe
	lda	#facedata&WM+640*face_anyone
	bra	.writeit
.oneframe
	lda	#facedata&WM+640*face_frame4
	bra	.writeit
.stillalive
	a16
	cpx	#0
	beq	.bunny
	cpx	#2
	beq	.falco
	lda	#facedata&WM+640*face_slippy1
	bra	.writeit
.bunny	lda	#facedata&WM+640*face_peppy1
	bra	.writeit
.falco	lda	#facedata&WM+640*face_falco1
.writeit
	sta.l	m_faceptr

	IFNE	UNIFIED_BUILD
	a8
	lda.l	hr_mode_active
	beq	.sc_u_chkfr
	a16
	call_mario	mcopyface_hr
	bra	.sc_face_done
.sc_u_chkfr
	lda.l	w_fullres
	beq	.sc_u_192
	a16
	call_mario	mcopyface_obj
	bra	.sc_face_done
.sc_u_192
	a16
	call_mario	mcopyface
	ELSEIF
	IFNE	HALF_RES_30FPS
	a8
	lda.l	hr_mode_active
	beq	.sc_192_f
	a16
	call_mario	mcopyface_hr
	bra	.sc_face_done
.sc_192_f
	a16
	ENDC
	IFNE	FULL_RES_256X224
	call_mario	mcopyface_obj
	ELSEIF
	IFNE	MODE3_256X224_8BPP
	call_mario	mcopyface_m3
	ELSEIF
	IFNE	HIRES_512X384
	call_mario	mcopyface_h5
	ELSEIF
	call_mario	mcopyface
	ENDC
	ENDC
	ENDC
	ENDC
.sc_face_done

	plx
	a16
	inx
	inx
	iny
	lda.l	ktpx
	clc
	adc	#80
	sta	ktpx
	sta.l	m_x1
	cpy	#3
	lbne	.lp


	a8
	lda	clb2
	cmp	#0
	lbeq	printspeclp

.wait	a8
	lda	clb2
	cmp	#2
	lbne	.exit
	jsl	transfer_l
	bra	.wait
.exit
	IFNE	UNIFIED_BUILD
	jsl	ws_eol_vscale_off_l
	ENDC
	stz	onecredspr
	rts

finis1
	ldx	specptr
	lda	cla2
	sta.l	specbuf,x
	inx
	stx	specptr
	rts

	longa
	longi
checkbonus	jsr	calctotalscore
	ldx	#0
.cklp	lda.l	bonertab,x
	cmp	tpa
	jbe	.hmm
	inx
	inx
	bra	.cklp
.hmm
	cmp	clbm
	jg	.set
	rts
.set
	IFEQ	SPEED_MODE
	lda	#20			;wait 20 frames before bonus
	ELSEIF
	lda	#40
	ENDC
	sta	clb1
	rts

bonertab	dw	2100,1900,1700,1500,1300,1100,900,700,500,300,100,0

;--------------------------------------------------------------------
dopause	php
	a8i16
	lda	doingwipe
	lbne	.nop
	lda	stayblack
	cmp	#-1
	lbne	.nop
	lda	#se_pauseon
	sta	pausesnd
	jsl	transfer_l		;transfer bitmap, do strats etc.
	jsr	printpause
	IFNE	UNIFIED_BUILD
	a8
	lda.l	w_fullres
	beq	.dp_norm_tr
	inc	freezestrats
	jsl	transfer_l
	a8
	dec	freezestrats
	bra	.dp_tr_done
.dp_norm_tr
	jsl	transfer_l
.dp_tr_done
	ELSEIF
	IFNE	INTERP_60FPS
	IFEQ	HALF_RES_30FPS
	a8
	inc	freezestrats
	jsl	transfer_l		;DMA "PAUSED" frame without Frame A overwrite or extra strat tick
	a8
	dec	freezestrats
	ELSEIF
	jsl	transfer_l		;transfer bitmap, do strats etc.
	ENDC
	ELSEIF
	jsl	transfer_l		;transfer bitmap, do strats etc.
	ENDC
	ENDC
	IFNE	msu1!msuvoice
	LDA	#audiostate_none
	STA	msu_control
	ENDC
	a8
.wait	waitdma	100
	lda	joy1h
	bit	#key_start
	bne	.wait
.wait2	waitdma	100
	lda	joy1h
	bit	#key_start
	beq	.wait2
.wait3	waitdma	100
	lda	joy1h
	bit	#key_start
	bne	.wait3
	IFNE	msuvoice
	LDA #audiostate_norepeat
	STA msu_control
	endc
	IFNE	msu1
	LDA #audiostate_repeat
	STA msu_control
	endc
	stz	cont0
	stz	contl0
	stz	cont0l
	stz	contl0l
	IFNE	HALF_RES_30FPS
	jsl	hr_clearpause_l
	ENDC
	lda	#se_pauseoff
	sta	pausesnd
.nop	plp
	rts


printpause	ai16
	IFNE	HALF_RES_30FPS
	a8
	lda.l	hr_mode_active
	beq	.pp_192
	jsl	hr_printpause_l
	ai16
	rts
.pp_192
	a16
	ENDC

	IFNE	UNIFIED_BUILD
	IFEQ	GERMAN
	lda	#90
	ELSEIF
	lda	#90+4
	ENDC
	ldy	#90
	jsr	u_set_mxy_fr
	lda.l	m_y1
	ELSEIF
	IFNE	FULL_RES_256X224
	IFEQ	GERMAN ; german = 0
	lda	#90+16
	ELSEIF ; german = 1
	lda	#90+4+16
	ENDC

	sta.l	m_x1
	lda	#90+16
	ELSEIF
	IFNE	MODE3_256X224_8BPP
	IFEQ	GERMAN ; german = 0
	lda	#90+16
	ELSEIF ; german = 1
	lda	#90+4+16
	ENDC

	sta.l	m_x1
	lda	#90
	ELSEIF
	IFEQ	GERMAN ; german = 0
	lda	#90 ; x value (in pixels)
	ELSEIF ; german = 1
	lda	#90+4 ; x value (in pixels)
	ENDC

	sta.l	m_x1
	lda	#90 ; y value (in pixels)
	ENDC
	ENDC
	ENDC
	sta.l	m_y1
	lda	#pausetxt&WM ; loads predefined pausetxt 
	sta.l	m_txtdata
	a8
	lda	#mprintstr>>16	; }
	ldx	#mprintstr&WM	; } all this prints the text to the screen
	jsl	runmario_l		; }
	rts

	IFNE	UNIFIED_BUILD
; Compact helper: store A -> m_x1, Y -> m_y1 (adding +16 to both when w_fullres != 0).
; Entry/Exit: a16i16, X preserved, Y clobbered.
	longa
	longi
u_set_mxy_fr
	sta.l	m_x1
	tya
	sta.l	m_y1
	lda.l	w_fullres
	and	#$00ff
	beq	.usmf_done
	lda.l	m_x1
	clc
	adc	#16
	sta.l	m_x1
	lda.l	m_y1
	clc
	adc	#16
	sta.l	m_y1
.usmf_done
	rts
	ENDC

halfbg23	php
	a8i16
	phx

	alloc_window	halffade
	stz	wm_ts,x
	lda	#2
	sta	wm_cgswsel,x
	lda	#%11100110
	sta	wm_cgadsub,x
	lda	#%11100000
	ora	wm_val,x
	sta	wm_coldata,x
	lda	wm_val,x
	cmp	#15
	beq	.nc
	inc	a
	sta	wm_val,x
.nc	plx
	plp
	rts

fadehalf2norm	php
	a8i16
	phx
	alloc_window	halffade
	stz	wm_ts,x
	lda	#2
	sta	wm_cgswsel,x
	lda	#%11100110
	sta	wm_cgadsub,x

	lda	#%11100000
	ora	wm_val,x
	sta	wm_coldata,x

	lda	wm_val,x
	beq	.done
	dec	a
	sta	wm_val,x
	plx
	plp
	rts
.done	
	dealloc_window	halffade
	plx
	plp
	rts

setbg23toblack
	php
	a8i16
	phx
	alloc_window	halffade
	stz	wm_ts,x
	lda	#2
	sta	wm_cgswsel,x
	lda	#%11100110
	sta	wm_cgadsub,x

	lda	#%11111111
	sta	wm_coldata,x

	lda	#31
	sta	wm_val,x
	plx
	plp
	rts


dogameframe	php
	a8i16
.wait	lda	trans_flag
	bne	.wait
	lda	#2		;start screen transferring
	sta	trans_flag
	stz	framec
.twait	lda	transbmp1
	beq	.twait

	jsl	clronehalf_l
.twait2	lda	transbmp1
	cmp	#2
	bne	.twait2

	stz	transbmp1
	jsl	find_window_pri_l

	jsl	dmahpos_l

	ai16
	lda	dotsflag
	sta.l	m_dotsorstars
	beq	.skip
	jsl	mshowgrid_l
.skip	jsl	showview_l
	jsl	do_3d_display_l
	plp
	rts



;*****************************************************************************
;*****************************************************************************
;*****************************************************************************
;*****************************************************************************



initscreen_l
	IFNE	UNIFIED_BUILD
	jml	initscreen_unified_l
	ELSEIF
	ai8

	disable

	stz	nmitimen
	stz	trans_flag
	stz	transbmp1
	stz	noirqbit3
	stz	fade

	lda	timeupr		;clear IRQ's
	a16
	lda.l	m_sfr
	a8


;Set Mario Chip for 16 colours 192 pixel high (or 128px half-res when HALF_RES_30FPS=1)
	IFNE	UNIFIED_BUILD
	jsl	initscreen_mode_pre_l
	ELSEIF
	IFNE	FULL_RES_256X224
	lda	#gamemdm_full
	sta	mario_draw_mode
	lda	#1
	sta.l	m_fullres
	sta.l	w_fullres
	lda	#0
	sta.l	m_fullres+1
	sta.l	w_fullres+1
	IFNE	ZOOM_FOCAL_SCALE
	sta.l	m_ztabbank+1
	lda	#ztab_zoom_bank
	sta.l	m_ztabbank
	ENDC
	ELSEIF
	IFNE	MODE3_256X224_8BPP
	lda	#gamemdm_m3
	sta	mario_draw_mode
	lda	#1
	sta.l	m_mode3
	sta.l	w_mode3
	lda	#0
	sta.l	m_mode3+1
	sta.l	w_mode3+1
	IFNE	ZOOM_FOCAL_SCALE
	sta.l	m_ztabbank+1
	lda	#ztab_zoom_bank
	sta.l	m_ztabbank
	ENDC
	ELSEIF
	IFNE	HIRES_512X384
	lda	#gamemdm_h5
	sta	mario_draw_mode
	lda	#1
	sta.l	m_hires
	sta.l	w_hires
	lda	#0
	sta.l	m_hires+1
	sta.l	w_hires+1
	ELSEIF
	IFNE	HALF_RES_30FPS
	lda	#gamemdm_half
	sta	mario_draw_mode
	lda	#0
	sta.l	m_halfres+1
	IFNE	HALF_RES_WIDE
	IFNE	ZOOM_FOCAL_SCALE
	sta.l	m_ztabbank+1
	lda	#ztab_zoom_bank
	sta.l	m_ztabbank
	ENDC
	ENDC
	lda	#1
	sta.l	m_halfres
	sta.l	hr_mode_active
	ELSEIF
	lda	#gamemdm
	sta	mario_draw_mode
	ENDC
	ENDC
	ENDC
	ENDC
	ENDC

;clear video RAM
	screen_off

	stz	cgadd
	stz	vmaddl
	stz	vmaddh
	lda	#$80
	sta	inidisp
	sta	vmainc

	ai16
;Clear VRAM
	lda	#0
	ldx	#127*256
.li	sta	vmdatal
	dex
	bne	.li

;Set screen to blank chars
	lda	#vsc_base1
	sta	vmaddl
	IFNE	UNIFIED_BUILD
	a8
	lda.l	hr_wide_active
	bne	.is_blk_hrw
	lda.l	hr_mode_active
	bne	.is_blk_hr96
	a16
	lda	#gamenum_col*gamenum_row+1
	bra	.is_blk_go
.is_blk_hrw
	a16
	lda	#hrNum_col_100*marioNum_row_100+1
	bra	.is_blk_go
.is_blk_hr96
	a16
	lda	#hrNum_col_96*marioNum_row_96+1
.is_blk_go
	ELSEIF
	IFNE	HALF_RES_30FPS
	lda	#hrNum_col*marioNum_row+1
	ELSEIF
	lda	#gamenum_col*gamenum_row+1
	ENDC
	ENDC
	ldx	#1024
.cl	sta	vmdatal
	dex
	bne	.cl

;Set character map 22 wide by 20 high
	a8i16
	jsl	setcharmapgame_l

;Set double buffering (VRAM only)
	i16
	ldx	#vchr_base1
	stx	vmap1
	ldx	#vchr_base2
	stx	vmap2
	ldx	#bitmap1
	stx	drawmap
	IFNE	SRAM_DB
	a16
	lda	#bitmap1
	sta.l	m_drawmap
	a8
	ldx	#bitmap2
	ELSEIF
	ldx	#bitmap1
	ENDC
	stx	showmap
	lda	drawmap+1		;set mario draw base
	lsr	a
	lsr	a
	sta	m_scbr

;Set hardware pointers to screen
	lda	vmap1+1
	lsr	a
	lsr	a
	lsr	a
	lsr	a
	ora	#(vchr_physback>>12)<<4
	sta	bg12nba

	IFNE	UNIFIED_BUILD
	lda.l	hr_mode_active
	beq	.is_obj_std
	lda	#$1b
	bra	.is_obj_set
.is_obj_std
	lda	#3
.is_obj_set
	ELSEIF
	IFNE	HALF_RES_30FPS
	lda	#$1b
	ELSEIF
	lda	#3
	ENDC
	ENDC
	sta	objsel

;Set bg screen base address'
	lda	#vsc_base1>>8
	sta	bg1sc
	lda	#vsc_base2>>8+3
	sta	bg2sc
	lda	#2
	sta	bgmode

	jsl	calcbg2voffsets_l
	jsl	dmabg2voffsets_l

	a8i16
	lda	#1
	jsl	setpal_l
	jsl	init_sprites_l
	dmacgram	0,128,spritepal,256
	IFNE	UNIFIED_BUILD
	lda.l	hr_mode_active
	beq	.is_nocomm
	jsl	hr_comm_init_l
.is_nocomm
	ELSEIF
	IFNE	HALF_RES_30FPS
	jsl	hr_comm_init_l
	ENDC
	ENDC

;Set window logic, position, size.
	stz	w12sel
	stz	w34sel		;wh0,1 set with hdma
	lda	#%00100000
	sta	wobjsel
	stz	wbglog
	lda	#%1100
	sta	wobjlog
	stz	tmw
	stz	tsw
	stz	wh0
	stz	wh1

	lda	#1+2+4+16
	sta	tm
	lda	#7
	sta	ts

	jsl	setnoclash_l

	a8
	lda	#0		;inidisp
	sta	ch1params
	lda	#inidisp&$ff
	sta	ch1addrb
	ldx	#xhdma_inidisp&WM
	stx	ch1addra1tl
	lda	#xhdma_inidisp>>16
	sta	ch1atbank
	stz	ch1databank

	lda	#%010		;bg2hofs
	sta	ch2params
	lda	#bg2hofs&$ff
	sta	ch2addrb
	ldx	#xhdma_bg2hofs1&WM
	stx	ch2addra1tl
	lda	#xhdma_bg2hofs1>>16
	sta	ch2atbank
	stz	ch2databank

	lda	#1		;wh0
	sta	ch3params
	lda	#wh0&$ff
	sta	ch3addrb
	ldx	#xhdma_wh0wh1_1&WM
	stx	ch3addra1tl
	lda	#xhdma_wh0wh1_1>>16
	sta	ch3atbank
	stz	ch3databank

	lda	#%010		;bg2vofs
	sta	ch4params
	lda	#bg2vofs&$ff
	sta	ch4addrb
	ldx	#xhdma_bg2vofs1&WM
	stx	ch4addra1tl
	lda	#xhdma_bg2vofs1>>16
	sta	ch4atbank
	stz	ch4databank

	IFNE	UNIFIED_BUILD
	lda.l	hr_mode_active
	beq	.is_nohdma6
	lda	#%010		;bg1vofs 2:1 HDMA stretch
	sta	ch6params
	lda	#bg1vofs&$ff
	sta	ch6addrb
	ldx	#hr_hdma_bg1vofs&WM
	stx	ch6addra1tl
	lda	#hr_hdma_bg1vofs>>16
	sta	ch6atbank
	stz	ch6databank
	lda	#%01011110
	bra	.is_sethdma
.is_nohdma6
	lda	#%11110
.is_sethdma
	ELSEIF
	IFNE	HALF_RES_30FPS
	lda	#%010		;bg1vofs 2:1 HDMA stretch
	sta	ch6params
	lda	#bg1vofs&$ff
	sta	ch6addrb
	ldx	#hr_hdma_bg1vofs&WM
	stx	ch6addra1tl
	lda	#hr_hdma_bg1vofs>>16
	sta	ch6atbank
	stz	ch6databank
	lda	#%01011110
	ELSEIF
	lda	#%11110
	ENDC
	ENDC
	sta	hdmaen_gc

	ldx	#xhdma_bg2hofs1&WM
	stx	hdmabg2hofs1
	ldx	#xhdma_bg2hofs2&WM
	stx	hdmabg2hofs2

	ldx	#xhdma_bg2vofs1&WM
	stx	hdmabg2vofs1
	ldx	#xhdma_bg2vofs2&WM
	stx	hdmabg2vofs2
	stz	bg2vofsclear

	ldx	#xhdma_wh0wh1_1&WM
	stx	hdmacirclebuf1
	ldx	#xhdma_wh0wh1_2&WM
	stx	hdmacirclebuf2
	stz	whichcircle

	jsl	clearhvofs_l

;Enable key pad reading + hdma tables (includes inidisp)
	a8
	IFNE	UNIFIED_BUILD
	lda.l	w_fullres
	beq	.is_vt_notfr
	jsl	initgame_fullres_l
	bra	.is_vt_done
.is_vt_notfr
	lda.l	hr_wide_active
	beq	.is_vt_192
	ldx	#gameVW_Pos_hrw
	stx	vtimel
	bra	.is_vt_done
.is_vt_192
	ldx	#gameVW_Pos_192
	stx	vtimel
.is_vt_done
	ELSEIF
	ldx	#gamevw_pos
	stx	vtimel
	IFNE	FULL_RES_256X224
	jsl	initgame_fullres_l
	ENDC
	IFNE	MODE3_256X224_8BPP
	jsl	initgame_m3_l
	ENDC
	IFNE	HIRES_512X384
	jsl	initgame_h5_l
	ENDC
	ENDC
	ldx	#0
	stx	htimel

	lda	#$80
	setinidisp1
	sta	inidisp
	stz	fade

	lda	#%10	; just inidisp
	sta	hdmaen

	waitdma	190		;wait for HDMA to init.(inidisp)
	waitdma	100		;wait for HDMA to init.(inidisp)


	lda	rdnmir

	lda	#%00110001
	sta	nmitimen

	lda	#255
	sta	crosshairon

	IFEQ	lasertype-1
	lda	pshipflags2
	ora	#psf2_doublaser
	sta	pshipflags2
	ENDC

	IFEQ	lasertype-2
	lda	pshipflags3
	ora	#psf3_beamball
	sta	pshipflags3
	ENDC

	enable
	rtl
	ENDC



setcharmapfrommap_l
	php
	disable
	IFNE	UNIFIED_BUILD
	a8
	lda.l	opt_hr
	beq	.scfm_u_chkfr
	lda.l	hr_mode_active
	bne	.scfm_u_game
	jsl	setcharmapfox_l
	bra	.scfm_done
.scfm_u_chkfr
	lda.l	opt_fr256
	beq	.scfm_u_game
	lda.l	w_fullres
	bne	.scfm_u_game
	jsl	setcharmapfox_l
	bra	.scfm_done
.scfm_u_game
	jsl	setcharmapgame_l
.scfm_done
	enable
	plp
	rtl
	ELSEIF
	IFNE	HALF_RES_30FPS
	a8
	lda.l	hr_mode_active
	bne	.scfm_hr
	jsl	setcharmapfox_l
	bra	.scfm_done
.scfm_hr
	ENDC
	IFNE	FULL_RES_256X224
	a8
	lda.l	w_fullres
	bne	.scfm_fr
	jsl	setcharmapfox_l
	bra	.scfm_done
.scfm_fr
	ENDC
	IFNE	MODE3_256X224_8BPP
	a8
	lda.l	w_mode3
	bne	.scfm_m3
	jsl	setcharmapfox_l
	bra	.scfm_done
.scfm_m3
	ENDC
	IFNE	HIRES_512X384
	a8
	lda.l	w_hires
	bne	.scfm_h5
	jsl	setcharmapfox_l
	bra	.scfm_done
.scfm_h5
	ENDC
	jsl	setcharmapgame_l
.scfm_done
	enable
	plp
	rtl
	ENDC

SetCharMapgame_l
	IFNE	UNIFIED_BUILD
	jml	setcharmap_unified_l
	ELSEIF
	a8
	IFNE	FULL_RES_256X224
	lda.l	w_fullres
	beq	.scmg_192
	jml	setcharmap_fullres_l
.scmg_192
	ENDC
	IFNE	MODE3_256X224_8BPP
	lda.l	w_mode3
	beq	.scmg_m3_192
	jml	setcharmap_m3_l
.scmg_m3_192
	ENDC
	IFNE	HIRES_512X384
	lda.l	w_hires
	beq	.scmg_h5_192
	jml	setcharmap_h5_l
.scmg_h5_192
	ENDC
	phb
	IFNE	FASTROM
	lda	#$80
	pha
	plb
	ELSEIF
	lda	#0
	pha
	plb
	ENDC
	lda	#128
	sta	vmainc
	ai16
	IFNE	HALF_RES_WIDE
	lda	#vsc_base1
	sta	vmaddl
	lda	#1024*pal3d
	ldy	#0
.lolv_w
	ldx	#0
.lolh_w	sta	vmdatal
	clc
	adc	#marioNum_row
	inx
	cpx	#hrNum_col
	bne	.lolh_w
	sec
	sbc	#hrNum_col*marioNum_row-1
	iny
	cpy	#marioNum_row
	bne	.lolv_w
	; Clear rows 13..27 (leaving rows 28..31 / bg2offsets untouched)
	lda	#hrNum_col*marioNum_row+1
	ldx	#(28-marioNum_row)*32
.clrlwr_w
	sta	vmdatal
	dex
	bne	.clrlwr_w
	ELSEIF
	lda	#vsc_base1+32*gameStRow		;128
	sta	vmaddl
	IFNE	HALF_RES_30FPS
	lda	#1024*pal3d
	ldy	#0
.lolv
	pha
	lda	#gamenum_col*marioNum_row+(6<<10)+(1<<13)
	rept	(32-gamenum_col)/2		;clear out borders
	sta	vmdatal
	endr
	pla

	ldx	#0
.lolh	sta	vmdatal
	clc
	adc	#marioNum_row
	inx
	cpx	#gamenum_col
	bne	.lolh

	pha
	lda	#gamenum_col*marioNum_row+(6<<10)+(1<<13)
	rept	(32-gamenum_col)/2
	sta	vmdatal
	endr
	pla

	sec
	sbc	#gamenum_col*marioNum_row-1
	iny
	cpy	#marioNum_row
	bne	.lolv

	; Clear unused lower tilemap rows (12..23) to blank tile
	lda	#gamenum_col*marioNum_row+(6<<10)+(1<<13)
	ldx	#(gamenum_row-marioNum_row)*32
.clrlwr	sta	vmdatal
	dex
	bne	.clrlwr
	ELSEIF
	lda	#1024*pal3d
	ldy	#0
.lolv
	pha
	lda	#gamenum_col*gamenum_row+(6<<10)+(1<<13)
	rept	(32-gamenum_col)/2		;clear out borders
	sta	vmdatal
	endr
	pla

	ldx	#0
.lolh	sta	vmdatal
	clc
	adc	#gamenum_row
	inx
	cpx	#gamenum_col
	bne	.lolh

	pha
	lda	#gamenum_col*gamenum_row+(6<<10)+(1<<13)
	rept	(32-gamenum_col)/2
	sta	vmdatal
	endr
	pla

	sec
	sbc	#gamenum_col*gamenum_row-1
	iny
	cpy	#gamenum_row
	bne	.lolv
	ENDC
	ENDC

	IFNE	shieldboostcolorbox
	; why was this done in the first place? added a flag for vanilla game purposes
	; witchcraft
	lda.l	m_meters
	and	#255
	beq	.nometers

	lda	#vsc_base1+24*32+3	;damage
	sta	vmaddl
	lda	#46+(2<<10)+(1<<13)
	sta	vmdatal
	lda	#vsc_base1+24*32+4
	sta	vmaddl
	lda	#70+(2<<10)+(1<<13)
	sta	vmdatal
	lda	#vsc_base1+24*32+5
	sta	vmaddl
	lda	#94+(2<<10)+(1<<13)
	sta	vmdatal
	lda	#vsc_base1+24*32+6
	sta	vmaddl
	lda	#118+(2<<10)+(1<<13)
	sta	vmdatal
	lda	#vsc_base1+24*32+7
	sta	vmaddl
	lda	#142+(2<<10)+(1<<13)
	sta	vmdatal

	lda	#vsc_base1+24*32+22+2	;boost
	sta	vmaddl
	lda	#550+(2<<10)+(1<<13)
	sta	vmdatal
	lda	#vsc_base1+24*32+23+2
	sta	vmaddl
	lda	#574+(2<<10)+(1<<13)
	sta	vmdatal
	lda	#vsc_base1+24*32+24+2
	sta	vmaddl
	lda	#598+(2<<10)+(1<<13)
	sta	vmdatal
	lda	#vsc_base1+24*32+25+2
	sta	vmaddl
	lda	#622+(2<<10)+(1<<13)
	sta	vmdatal
	lda	#vsc_base1+24*32+26+2
	sta	vmaddl
	lda	#646+(2<<10)+(1<<13)
	sta	vmdatal
.nometers
	ENDC

	IFNE	HALF_RES_30FPS
	ldx	#((hrNum_col*marioNum_row)*16)+vchr_base1
	ELSEIF
	ldx	#((gamenum_col*gamenum_row)*16)+vchr_base1
	ENDC
	stx	vmaddl
	ldx	#-1
	ldy	#16
.lp	stx	vmdatal
	dey
	bne	.lp

	IFNE	HALF_RES_30FPS
	ldx	#((hrNum_col*marioNum_row)*16)+vchr_base2
	ELSEIF
	ldx	#((gamenum_col*gamenum_row)*16)+vchr_base2
	ENDC
	stx	vmaddl
	ldx	#-1
	ldy	#16
.lp2	stx	vmdatal
	dey
	bne	.lp2
	plb
	a8
	rtl
	ENDC

	shorta
	shorti
gameclipwindow_l
	jsr gameclipwindow
	rtl
gameclipwindow
	IFNE	UNIFIED_BUILD
	jsl	gameclipwindow_unified_l
	rts
	ELSEIF
	IFNE	FULL_RES_256X224
	jsl	gameclipwindow_fullres_l
	rts
	ELSEIF
	IFNE	MODE3_256X224_8BPP
	jsl	gameclipwindow_m3_l
	rts
	ELSEIF
	IFNE	HIRES_512X384
	jsl	gameclipwindow_h5_l
	rts
	ELSEIF
	movi 0,clx1
	IFNE	HALF_RES_WIDE
	movi hrNum_col*8-1,clx2
	movi 0,cly1
	movi marioVis_rows-1,cly2
	movi hrNum_col*4,vanishx
	movi marioVis_rows/2,vanishy
	ELSEIF
	movi gamenum_col*8-1,clx2
	movi 0,cly1
	IFNE	HALF_RES_30FPS
	movi marioVis_rows-1,cly2
	movi gamenum_col*4,vanishx
	movi marioNum_row*4,vanishy
	ELSEIF
	movi gamenum_row*8-1,cly2
	movi gamenum_col*4,vanishx
	movi gamenum_row*4,vanishy
	ENDC
	ENDC
	rts
	ENDC
	ENDC
	ENDC
	ENDC

clearhvofs_l
	php
	a8
	stz	bg1hofs
	stz	bg1hofs
	stz	bg1vofs
	stz	bg1vofs

	stz	bg2hofs
	stz	bg2hofs
	stz	bg2vofs
	stz	bg2vofs

	stz	bg3hofs
	stz	bg3hofs
	stz	bg3vofs
	stz	bg3vofs

	stz	bg4hofs
	stz	bg4hofs
	stz	bg4vofs
	stz	bg4vofs
	plp
	rtl



setpal_l	php
	ai16
	and #$ff
	xba
	lsr a
	lsr a
	lsr a
	tax

	a8
	lda	#16*pal3d
	sta	cgadd
	ldy	#0
.loop	lda.l	paladdr,x
	sta	cgdata
	lda.l	paladdr+1,x
	sta	cgdata
	inx
	inx
	iny
	iny
	cpy	#32
	bne	.loop
	plp
	rtl

setgamepal_l	php
	phb
	ai16
	and #$ff
	xba
	lsr a
	lsr a
	lsr a
	tax

	disable
	a8
	lda	#$7e
	pha
	plb		; so we can access ram without .L

	ldy	#0
	a16
.loop	lda.l	paladdr,x
	sta.w	gamepalbuff&WM,y
	sta.w	pal0palette+7*32,y
	inx
	inx
	iny
	iny
	cpy	#32
	bne	.loop
	enable
	plb
	plp
	rtl




kill_list_l	php
	ai16
	stz	allst	;clear Alien list
	FmtFreeLst	alfreelst,alblks,number_al,al_size
	plp
	rtl



showview_prep_l
	php
	jsr	marioshowview
	plp
	rtl

showview_l
	php
	jsr	marioshowview
	a8i16
	call_mario	mallrotzsort
	plp
	rtl

alienflags_l
	php
	phb
	a8
	lda	#$7e
	pha
	plb

	ai16
	ldx	#m_drawlist&WM
	ldy	allst
	beq	.out
.next
	lda.w	al_sflags4,y
	bit	#asf_invisible
	bne	.nextal

	lda.l	dl_z,x
	bpl	.dontkill		; >=0 + sh_zmax(>=0) is always >=0 -> skip ROM sh_zmax lookup!

	lda.w	al_shape,y
	stx	tpa
	tax
	IFNE	FASTROM
	lda.l	$800000+sh_zmax,x
	ELSEIF
	lda.l	sh_zmax,x
	ENDC
	ldx	tpa
	clc
	adc.l	dl_z,x
	bpl	.dontkill


; kill the alien if its z is behind the view
	a8
	lda.w	al_flags,y
	and	#~affrontpl
	sta.w	al_flags,y

	IFNE ALLRANGE
	testjoypad	select
	beq	.dontkill8
	ELSEIF ; allrange = 0
	s_test_var	B,gameflags,#gf_nozremove
	bne	.dontkill8
	ENDC

	test_alcollflags	y,acf_firstframe
	bne	.dontkill8
	lda.w	al_type,y
	and	#atzremove
	beq	.dontkill8
	phx
	tyx
	ldy	_next,x
	jsl	removedeadal_l
	a16
	pla
	clc
	adc	#dl_sizeof
	tax
	tya
	bra	.killed

.dontkill8
	a16
.dontkill
	lda.l	dl_x,x
	bpl	.right
.left	lda.w	al_flags,y
	ora	#afinviewpl+afleftpl
	sta.w	al_flags,y
	bra	.cont
.right	lda.w	al_flags,y
	ora	#afinviewpl
	sta.w	al_flags,y
.cont
	txa
	clc
	adc	#dl_sizeof
	tax

.nextal
	lda.w	_next,y
.killed
	tay
	bne	.next
.out
	plb
	plp
	rtl

	IFEQ	0

marioshowview
	php
	phb
	a8
	lda	#$7e
	pha
	plb

	ai16
	stz	numshapes
	lda	shadowheight
	sta.l	m_shadowheight
	lda	viewposy
	sta.l	m_viewposy
	IFNE	INTERP_60FPS
	IFNE	UNIFIED_BUILD
	lda.l	opt_i60
	and	#$00ff
	sta	tpy
	beq	.itag_preok
	ENDC
	lda.l	interp_cur_idx
	bit	#1
	bne	.itag_pre1
	lda	#0
	bra	.itag_preok
.itag_pre1
	lda	#interp_tag1-interp_tag0
.itag_preok
	sta	tpx
	ENDC

	ldx	#m_Drawlist&WM
	ldy	allst
	lbeq	.out
.next	a8

; clear view flags (keep updated al_flags in B via xba to avoid 2nd WRAM read for afexp!)
	lda.w	al_flags,y
	and	#~(afinrngpl+affrontpl+afinviewpl+afleftpl)
	ora	#affrontpl
	sta.w	al_flags,y
	xba

	s_jmp_alsflag	y,invisible,.nextal_invis

; copy 8-bit fields and clear hitflash only when set
	lda.w	al_sflags,y
	sta.l	dl_sflags,x
	bit	#asf_hitflash
	beq	.nohf
	and	#~asf_hitflash
	sta.w	al_sflags,y
.nohf
	lda.w	al_rotz,y
	sta.l	dl_rotz,x

	xba				; recover al_flags without re-reading WRAM!
	and	#afexp
	bne	.isexp
	sta.l	dl_expcnt,x		; A is already 0 (avoids a16/a8 mode switch!)

	lda.w	al_animframe,y
	bmi	.standardframe
	lda	gameframe
.standardframe
	and	#127
	sta.l	dl_animframe,x
	bra	.do_coldepth

.isexp
	lda.w	al_count,y
	sta.l	dl_expcnt,x

;-----------------------------------------------
; put unique obj number in dl_shady if partobj.
	lda.w	al_sflags,y
	bit	#asf_partobj
	beq	.exploded

	a16
	tya
	sta.l	dl_shady,x
	a8
	lda.w	al_sbyte1,y	; amount
	sta.l	dl_shadx,x
	lda.w	al_sbyte2,y	; life
	sta.l	dl_shadx+1,x
	lda.w	al_sbyte3,y	; type
	sta.l	dl_shadz,x
.exploded
	lda.w	al_animframe,y
	bmi	.standardframe_e
	lda	gameframe
.standardframe_e
	and	#127
	sta.l	dl_animframe,x
.do_coldepth
	lda.w	al_depthoffset,y
	xba
	lda.w	al_colframe,y
	bmi	.standardframe2
	lda	gameframe
	IFNE	SPEED_MODE
	lsr	a
	ENDC
.standardframe2
	and	#127
	a16
	sta.l	dl_colframe,x		; dl_colframe (lo) + dl_depth (hi)

; copy 16-bit fields in a single a16 pass
	lda.w	al_worldx,y
	sec
	sbc	viewposx
	sta.l	dl_x,x
	lda.w	al_worldy,y
	sec
	sbc	viewposy
	sta.l	dl_y,x
	lda.w	al_worldz,y
	sec
	sbc	viewposz
	sta.l	dl_z,x

	lda.w	al_shape,y
	IFNE	UNIFIED_BUILD
	; Fast render-time laser shape swap (opt_fastlaser != 0 in Half-Res modes).
	cmp	#elaser2&WM
	beq	.fl_hit
	cmp	#elaser2a&WM
	beq	.fl_hit
	cmp	#Welaser2&WM
	bne	.fl_done
.fl_hit
	jsl	swap_fastlaser_l
.fl_done
	sta.l	dl_shape,x
	stx	tpa
	tax
	lda.w	al_type,y
	lsr	a		; C = atgnd (bit 0)
	ELSEIF
	lda.w	al_type,y
	lsr	a		; C = atgnd (bit 0); preserved across lda/sta/stx/tax/ldx
	lda.w	al_shape,y
	sta.l	dl_shape,x
	stx	tpa
	tax
	ENDC
	IFNE	FASTROM
	lda.l	$800000+sh_sortz,x
	ELSEIF
	lda.l	sh_sortz,x
	ENDC
	ldx	tpa
	bcc	.notgndobj
	adc	#14999		; C=1 -> adds 15000 without extra dl_sortz write/read
.notgndobj
	sta.l	dl_sortz,x

	lda.w	al_rotx,y
	sta.l	dl_rotx,x

; texture map coordinates
	lda.w	al_tx,y
	sta.l	dl_tscrollx,x

	IFNE	debuginfo
; check for debug mode (y = alientemp)
	cpy	alientemp
	bne	.normcoltab

	lda	gameframe
	and	#7
	cmp	#4
	bcc	.onecol
	lda	#white_C&WM
	bra	.connn
.onecol
	lda	#black_C&WM
	bra	.connn

.normcoltab
	lda.w	al_coltab,y
.connn
	ELSEIF
	lda.w	al_coltab,y
	ENDC
	sta.l	dl_coltab,x

	IFNE	INTERP_60FPS
	IFNE	UNIFIED_BUILD
	lda	tpy
	beq	.skip_itag
	ENDC
	lda	numshapes
	cmp	#number_al
	bcs	.skip_itag
	stx	tpa
	ldx	tpx
	tya
	sta.l	interp_tag0,x
	inx
	inx
	stx	tpx
	ldx	tpa
.skip_itag
	ENDC

; increment number of shapes
	inc	numshapes

; increment dl pointer
	txa
	clc
	adc	#dl_sizeof
	tax

.nextal				; already a16 from above
; next alien block (if any)
	lda.w	_next,y
	tay
	lbne	.next
.out
	lda	numshapes
	sta.l	m_numshapes

	plb
	plp


	rts

.nextal_invis
	a16
	lda.w	_next,y
	tay
	lbne	.next
	bra	.out

	ELSEIF


showview	

	a16
	lda	viewposy
	sta.l	m_viewposy

	ai8
	lda	showtype
	lbne	showview2

	jsr	 initdeferredlist

	i16
	ldx	allst
.next	a8
	stx	al1pt

	s_jmp_alsflag	x,invisible,.nextal

	lda	al_flags,x
	and	#~(afinrngpl+affrontpl+afinviewpl+afleftpl)
	sta	al_flags,x

	ldy	al_shape,x
	a16
	lda	al_worldx,x
	sec
	sbc	viewposx
	sta.l	m_x1
	lda	al_worldy,x
	sec
	sbc	viewposy
	pha
	lda	shadowheight
	sbc	viewposy
	sta.l	m_y1
	lda	al_worldz,x
	sec
	sbc	viewposz
	sta.l	m_z1

	lda	al_sflags,x
	and	#asf_shadow
	beq	.noshadow

	a8
	lda	#mwmatrotp16>>16
	ldx	#mwmatrotp16&$ffff
	jsl	runmario_l
	a16
	lda.l	m_bigx
	sta	shadx
	lda.l	m_bigz
	sta	shadz
.noshadow
	lda.l	m_bigy
	sta	shady
	pla
	sta.l	m_y1

	a8
	lda	#mwmatrotp16>>16
	ldx	#mwmatrotp16&$ffff
	jsl	runmario_l

	ldx	al1pt

	lda	al_sflags,x
	and	#asf_shadowshape
	a16
	beq	.notshadowshape
	lda.l	m_bigx
	sta	shadx
	lda.l	m_bigy
	sta	shady
	lda.l	m_bigz
	sta	shadz
.notshadowshape

	lda.l	m_bigx
	bpl	.right
.left	sta	bigx
	lda	al_flags,x
	ora	#afinviewpl+affrontpl+afleftpl
	sta	al_flags,x
	bra	.cont
.right	sta	bigx
	lda	al_flags,x
	ora	#afinviewpl+affrontpl
	sta	al_flags,x
.cont

	lda.l	m_bigz
	ldy	al_shape,x
	clc
	adc.w	sh_zmax,y
	bmi	.chkkillal
	sec
	sbc.w	sh_zmax,y
	sta	bigz

	lda.l	m_bigy
	sta	bigy

	jsr	deferredinsert
	ldx	al1pt
.nextal	ldy	_next,x
.killed	tyx
	lbne	.next
	rts


	longi
.chkkillal	
	a8
	s_jmp_varAND		B,gameflags,#gf_nozremove,.nextal
	test_alcollflags	x,acf_firstframe
	bne	.nextal
	lda	al_type,x
	and	#atzremove
	beq	.nextal
	ldy	_next,x
	jsl	removedeadal_l
	bra	.killed


showview2
	IFEQ	1
	jsr	 initdeferredlist

	i16
	ldx	allst
.next
	a8
	stx	al1pt

	lda	al_flags,x
	and	#~(afinrngpl+affrontpl+afinviewpl+afleftpl)
	sta	al_flags,x

	ldy	al_shape,x

	a16
	lda	al_worldx,x
	sec
	sbc	viewposx
	sta.l	m_x1
	lda	al_worldy,x
	sec
	sbc	viewposy
	sta.l	m_y1
	lda	al_worldz,x
	sec
	sbc	viewposz
	sta.l	m_z1

	lda	#0
	sec
	sbc	viewposy
	sta	shady

	a8
	lda	#mwmatrotp16>>16
	ldx	#mwmatrotp16&$ffff
	jsl	runmario_l
	ldx	al1pt

	a16
	lda.l	m_bigz
	bpl	.zp
	nega
.zp	sta	tpx
	lda.l	m_bigx
	bpl	.xp
	nega
.xp	adc	tpx
	cmp	#maxztab+1000
	bcs	.killal

	lda.l	m_bigz
	sta	bigz

	lda.l	m_bigx
	bpl	.right
.left	sta	bigx
	lda	al_flags,x
	ora	#afinviewpl+affrontpl+afleftpl
	sta	al_flags,x
	bra	.cont
.right	sta	bigx
	lda	al_flags,x
	ora	#afinviewpl+affrontpl
	sta	al_flags,x
.cont
	lda.l	m_bigy
	sta	bigy

	jsr	deferredinsert
	ldx	al1pt
.nextal	ldy	_next,x
.killed	tyx
	lbne	.next
	rts

	longi
.killal	a8
	ldy	_next,x
	jsl	removedeadal_l
	bra	.killed


	ENDC


	ENDC

	IFEQ	1
initdeferredlist
	php
	ai16
	ldx	#zbblks
	stx	spare
	stz	zb_behind,x
	stz	zb_infront,x
	stz	head
	plp
	rts



;***************************************************************
;*
;*   Binary tree Z sort
;*
;*   By Krister Wombell and Jon Wolff.
;*
zb_behind	equ	0
zb_infront	equ	2

deferredinsert
	ai16
	
	lda	bigz
	sta	sortz

	ldy	al_shape,x
	clc
	adc.w	sh_sortz,y 
	bpl	.nbehind
	lda	#0
.nbehind
	sta	sortz

	lda	al_type,x
	and	#atgnd
	beq	.notgndobj
	clc
	lda	sortz
	adc	#20000
	sta	sortz
.notgndobj
	lda	sortz
	ldx	#head 		;link 'a' into binary tree
.loop	ldy	0,x
	beq	.dolink
	tyx
	cmp	zb_sz,x
	bcs	.loop
	inx
	inx
	bra	.loop
.dolink
	ldy	spare
	sty	0,x
	tyx
	stz	zb_behind,x
	stz	zb_infront,x
.copydata
	lda	al1pt		;store ptr to al block
	sta	zb_ptr,x		;store rotated x
	lda	bigx
	sta	zb_x,x
	lda	bigy		;rotated y
	sta	zb_y,x
	lda	bigz		;rotated z
	sta	zb_z,x
	lda	shady
	sta	zb_shady,x	; store the shadow's rotated y
	lda	shadx
	sta	zb_shadx,x
	lda	shadz
	sta	zb_shadz,x

	lda	sortz		;and distance
	sta	zb_sz,x
	txa
	clc
	adc	#zb_size
	sta	spare
	rts


	ENDC
	shorta
	longi
build_drawlist_l
	jsr	build_drawlist
	rtl
build_drawlist
	rts
	IFEQ	1
	ai16
	ldx	#m_drawlist&WM
	stx	dlptr

	stz	numshapes
	stz	ktpx

	ldx	head		;get first behind
	lbeq	drawlistexit
walktree
	ldy	zb_behind,x
	beq	.nonebehind
	phx
	tyx
	inc	ktpx
	jmp	walktree		;do 'behind objects'
.ret	local
	plx
.nonebehind
	ldy	zb_ptr,x

	phx
	ldx	dlptr
	a8
	lda.w	al_rotx,y
	sta.l	dl_rotx,x
	lda.w	al_roty,y
	sta.l	dl_roty,x
	lda.w	al_rotz,y
	sta.l	dl_rotz,x
	a16
	lda.w	al_shape,y
	sta.l	dl_shape,x
	plx

	phy
	txy
	ldx	dlptr
	lda.w	zb_shady,y
	sta.l	dl_shady,x
	lda.w	zb_shadx,y
	sta.l	dl_shadx,x
	lda.w	zb_shadz,y
	sta.l	dl_shadz,x
	lda.w	zb_y,y
	sta.l	dl_y,x
	lda.w	zb_x,y
	sta.l	dl_x,x
	lda.w	zb_z,y		;y=zb block
	sta.l	dl_z,x
	plx			;x=al block

	phy
	a8
	stz	expcnt
	lda	al_flags,x
	and	#afexp
	beq	.noexp
	lda	al_count,x
	sta	expcnt

;-----------------------------------------------
; put unique obj number in dl_shady if partobj.
	lda	al_sflags,x
	bit	#asf_partobj,.noexp

	a16
	txy
	txa
	ldx	dlptr
	sta.l	dl_shady,x
	a8
	lda.w	al_sbyte1,y	; amount
	sta.l	dl_shadx,x
	lda.w	al_sbyte2,y	; life
	sta.l	dl_shadx+1,x
	lda.w	al_sbyte3,y	; type
	sta.l	dl_shadz,x
	tyx

;-----------------------------------------------


.noexp
	lda	al_sflags,x
	sta	sflags
	bit	#asf_hitflash
	beq	.nothfc
	and	#~asf_hitflash
	sta	al_sflags,x
.nothfc
	lda.l	alx_animframe,x
	bit	#128
	bne	.standardframe
	lda	gameframe
.standardframe
	sta	animframe
	lda.l	alx_colframe,x
	bit	#128
	bne	.standardframe2
	lda	gameframe
.standardframe2
	sta	colframe

	lda.l	alx_depthoffset,x	; get high byte.
	sta	tpa

	lda.l	alx_tx,x
	sta	texxy
	lda.l	alx_ty,x
	sta	texxy+1

	a16
	cpx	alientemp
	bne	.normcoltab
	lda	gameframe
	and	#7
	cmp	#4
	bcc	.onecol
	lda	#white_C&WM
	bra	.connn
.onecol
	lda	#black_C&WM
	bra	.connn
.normcoltab
	lda.l	alx_coltab,x
.connn
	sta	tpx
	a8

	ldx	dlptr
	lda	texxy
	sta.l	dl_tscrollx,x
	lda	texxy+1
	sta.l	dl_tscrolly,x
	lda	expcnt
	sta.l	dl_expcnt,x
	lda	sflags
	sta.l	dl_sflags,x
	lda	animframe
	and	#127
	sta.l	dl_animframe,x
	lda	colframe
	and	#127
	sta.l	dl_colframe,x
	lda	tpa
	sta.l	dl_depth,x
	a16
	lda	tpx
	sta.l	dl_coltab,x

	lda	dlptr
	clc
	adc	#dl_sizeof
	sta	dlptr

	inc	numshapes

	plx
	ldy	zb_infront,x
	beq	drawlistexit
	tyx
	jmp	walktree

drawlistexit
	dec	ktpx
	bpl	walktree.ret
	rts


	ENDC



;---------------------------------------------------------------------------------------------------------
fadepalto_l	ai16
	ldy	palnum
	bne	.do
	rtl
.do
	ldx	palfade
	ldy	palnum

	lda.l	seapal,x
	sta.w	pal0palette+4*32,y

	dec	palfade
	dec	palfade
	dec	palnum
	dec	palnum
	rtl


palgoto_l	a8
	lda	pshipflags2
	and	#psf2_playerHP0
	beq	.set
	rtl
.set
	lda	fadepal
	bne	.fadeit
	rtl
.fadeit	dec	a
	sta	fadepal

	ai16
	ldx	palfrom
	ldy	palto
	lda	pallen
.lp
	pha
	lda.w	pal0palette,y
	and	#%111110000000000
	sta	tpa
	lda.l	mist2col,x
	and	#%111110000000000
	cmp	tpa
	beq	.skipb
	bcs	.incb
.decb	lda	tpa
	sec
	sbc	#%000010000000000
	bra	.skipb
.incb	lda	tpa
	clc
	adc	#%000010000000000
.skipb	sta	tpx

	lda.w	pal0palette,y
	and	#%1111100000
	sta	tpa
	lda.l	mist2col,x
	and	#%1111100000
	cmp	tpa
	beq	.skipg
	bcs	.incg
.decg	lda	tpa
	sec
	sbc	#%0000100000
	bra	.skipg
.incg	lda	tpa
	clc
	adc	#%0000100000
.skipg	sta	tpy

	lda.w	pal0palette,y
	and	#%11111
	sta	tpa
	lda.l	mist2col,x
	and	#%11111
	cmp	tpa
	beq	.skipr
	bcs	.incr
.decr	lda	tpa
	dec	a
	bra	.skipr
.incr	lda	tpa
	inc	a
.skipr	ora	tpx
	ora	tpy
	sta.w	pal0palette,y

	iny
	iny
	inx
	inx
	pla
	dec	a
	lbne	.lp
	rtl

fadered_l	php
	phy
	phx
	phb

	a8
	IFNE	FASTROM
	lda	#$80
	pha
	plb
	ELSEIF
	lda	#0
	pha
	plb
	ENDC

	
	ai16
	ldy	#0
	lda	#8*16
.lp
	pha
	lda.w	pal0palette,y
	and	#%111111111100000

	sta	tpx
	lda.w	pal0palette,y
	and	#%11111
	cmp	#3
	ja	.ok
	ora	#3
.ok
	asl	a
	cmp	#31
	bcc	.nsh
	lda	#31
.nsh	and	#%11111
	ora	tpx
	sta.w	pal0palette,y
	iny
	iny
	pla
	dec	a
	bne	.lp
.out
	lda	#0
	sta	pal0palette+6*32+30

	plb
	plx
	ply
	plp
	rtl

makeBG2black_l
	phx
	a8
	lda	#0
	ldx	#(7*32)-1
.clr	sta.w	pal0palette,x
	dex	
	bpl	.clr
	plx
    	rtl


seapal	inccolfile	DATA\COL\SEA.COL,0,1
groundpal	inccolfile	DATA\COL\GROUND.COL,0,1
mist2col	inccolfile	DATA\COL\mist.col,6,8
daycol
	inccolfile	DATA\COL\bg2-c.col,1,2
	inccolfile	DATA\COL\bg2-c.col,5,6
gameoverpal	inccolfile	DATA\COL\over_d.col,7,8

;---------------------------------------------------------------------------


setinidisp1_l
	php
	a8
	sta.l	xinidisp1
	sta.l	xinidisp2
	sta.l	xinidisp1a
	plp
	rtl

;---------------------------------------------------------------------------

setnoclash_l
	IFNE	UNIFIED_BUILD
	jml	setnoclash_unified_l
	ELSEIF
	IFNE	FULL_RES_256X224
	jml	setnoclash_fullres_l
	ELSEIF
	php
	a8
	IFNE	HALF_RES_WIDE
	lda.l	hr_mode_active
	beq	.snc_hr192
	lda	#hrStart_V
	sta.l	xhdma_inidisp
	lda	#100
	sta.l	xinidisp1-1
	lda	#50
	sta.l	xinidisp2-1
	lda	#50
	sta.l	xinidisp1a-1
	lda	#hrStart_V-1
	sta.l	xhdma_wh0wh1_1
	sta.l	xhdma_wh0wh1_2
	plp
	rtl
.snc_hr192
	lda	#15+safeinidisptop
	sta.l	xhdma_inidisp
	lda	#15
	sta.l	xhdma_wh0wh1_1
	sta.l	xhdma_wh0wh1_2
	ENDC
	IFNE	EXTENDED_BLANK_188
	lda	#93
	sta.l	xinidisp1-1
	lda	#45
	sta.l	xinidisp2-1
	lda	#48
	sta.l	xinidisp1a-1
	ELSEIF
	lda	#95
	sta.l	xinidisp1-1
	lda	#45
	sta.l	xinidisp2-1
	lda	#50
	sta.l	xinidisp1a-1
	ENDC
	plp
	rtl
	ENDC
	ENDC
;---------------------------------------------------------------------------
screenoff_l
	php
	a8i16
	stz	hdmaen
	lda	#$80
	sta	inidisp
	setinidisp1
	waitdma	150
	waitdma	140	; wait for it all to take effect
	plp
	rtl





