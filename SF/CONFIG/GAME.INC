; ########################
; ## Game Configuration ##
; ########################

;####################################################################################################################

; Gameplay Options

; for player health values and other object equates, see INC\STRATEQU.INC.

; Fix janky collisions on Great Commander I.
; The time the headlights are open and able to be hit is increased,
; and the collision box size on the headlights is tripled.
; Still challenging, but much easier.
; The softlock caused by changing the view during the 180 turn is fixed
; by forcing the view into third person and disabling view changes.
; [0 = off, 1 = on]
greatcommanderfix	equ	1

; Restore Laser Upgrade enemy code to spawn helperball items instead of laser upgrades
; [0 = off, 1 = on]
wnglzrman_helpball	equ	0

; Crosshair in third person view [0 = off, 1 = on]
crosshairalwayson	equ	0

; Skip intro cutscene
; [0 = off, 1 = on]
nointroseq	equ	0

; Disable SCRAMBLE sequence in 1-1/2-1/3-1
; [0 = off, 1 = on]
noscrambleseq	equ	0

; Enable mapmsg in the intro
; [0 = off, 1 = on]
friendmessagesinintro	equ	0

; Number of lives the player starts with (stock = 3)
; Note that the game displays the number of lives as 1 less than it actually is.
; Cannot be set to zero as that breaks some game logic.
numlives	equ	3

;-----------------------------------------------------------------------------
; Speed mode toggle:
;   0 = Stock 20fps engine (15-20fps baseline physics & single-pass DMA)
;   1 = Ultra Star Fox 30fps Mode:
;       - Two-pass split VRAM DMA (gametranlen1/2 = gameBMPSZ/2) preventing overflow
;       - 2.0x frame timers and state countdowns (15fps baseline -> 30fps)
;       - 50% per-frame linear velocities (medpspeed = 33) and rotational steps
;       - Responsive, full-freedom player flight steering (512 rotation step)
;-----------------------------------------------------------------------------
SPEED_MODE	equ	1

;-----------------------------------------------------------------------------
; Focal Zoom & Anamorphic Widescreen tuning levers (single-point configuration):
;
; ZOOM_FOCAL:
;   Focal length used by Zoomed 256px modes (Half Res Full Screen & Max 60FPS).
;   Must be an EVEN integer in 256..382 (vanilla unzoomed = 256).
;   Zoom factor = ZOOM_FOCAL / 256:
;     256 = 1.000x (no zoom)     280 = 1.094x     294 = 1.148x (default)
;     272 = 1.063x               288 = 1.125x     304 = 1.188x   320 = 1.250x
;
; WS_SCALE_NUM:
;   Anamorphic widescreen horizontal scale numerator out of 16 (zero-cost shift
;   combos, no multiplies). Valid values: 10..15 (scale = WS_SCALE_NUM / 16):
;     10 = 10/16 (0.6250x)  Ultra-narrow
;     11 = 11/16 (0.6875x)  Square-pixel 256x224 -> 16:9 sweet spot
;     12 = 12/16 (0.7500x)  Exact 4:3 CRT -> 16:9 TV anamorphic (default)
;     13 = 13/16 (0.8125x)  Mild widescreen
;     14 = 14/16 (0.8750x)  Subtle widescreen
;     15 = 15/16 (0.9375x)  Very subtle
;-----------------------------------------------------------------------------
ZOOM_FOCAL		equ	304
WS_SCALE_NUM		equ	11

;-----------------------------------------------------------------------------
; Unified multi-mode boot menu build:
;   0 = Single-mode build controlled by individual flags below
;   1 = All 4 modes compiled into one ROM, selectable at boot:
;       - Standard              (30 FPS 224x192, vanilla lasers)
;       - Half Res (Fast)       (30 FPS 224x96, optimized lasers)
;       - Half Res Full Screen  (30 FPS 256x100 Zoom, optimized lasers)
;       - Max - EMU OC ONLY     (60 FPS 256x224 Zoom, vanilla lasers)
;-----------------------------------------------------------------------------
UNIFIED_BUILD		equ	1

	IFNE	UNIFIED_BUILD
SLOWDOWN_COMP		equ	1
EXTENDED_BLANK_188	equ	0
HALF_RES_30FPS		equ	1
HALF_RES_WIDE		equ	1
INTERP_60FPS		equ	1
FULL_RES_256X224	equ	1
ZOOM_FOCAL_SCALE	equ	1
MODE3_256X224_8BPP	equ	0
VIEWPORT_ROWS		equ	24
GOURAUD_8BPP_SHADING	equ	0
HIRES_512X384		equ	0
HIRES_INTERLACE_MODE	equ	0
	ELSEIF
;-----------------------------------------------------------------------------
; Slowdown compensation toggle (requires SPEED_MODE = 1):
;   0 = Disabled (recommended for overclocked INTERP_60FPS / 256x224 builds)
;   1 = Default for 30fps builds: fixed-timestep dostrats sub-stepping (capped at 2 passes)
;-----------------------------------------------------------------------------
SLOWDOWN_COMP	equ	0

;-----------------------------------------------------------------------------
; Extended blanking headroom toggle:
;   0 = Standard 190px visible height (v=16..205, unclipped HUD & lives icon)
;   1 = Trimmed 186px visible height (76 blanking lines, ~12.6KB/field DMA headroom)
;       Keeps Super FX SCMR column stride at 192px (768 bytes/column).
;-----------------------------------------------------------------------------
EXTENDED_BLANK_188	equ	0

;-----------------------------------------------------------------------------
; Half vertical resolution 30 FPS mode toggle (real-hardware friendly):
;   0 = Standard 224x192 bitmap (SCMR = 192px, 21,504 B 2-pass VRAM DMA)
;   1 = Half-vertical-resolution 224x96 gameplay bitmap at 30 FPS:
;       - SCMR 128px mode (512 B/col stride, 384 B active/col)
;       - Split 2-VBlank unrolled DMA: 14 cols/field (5,376 B x 2)
;       - Channel 6 BG1VOFS 2:1 HDMA vertical stretch, full 190/192px visible height
;       - Leaves ~27-35 scanlines VBlank margin on stock 21.48 MHz GSU-2 + SlowROM
;-----------------------------------------------------------------------------
HALF_RES_30FPS	equ	0
HALF_RES_WIDE	equ	0

;-----------------------------------------------------------------------------
; 60 FPS midpoint render interpolation toggle (independent, OC target):
;   0 = Standard 30 FPS render cadence
;   1 = 60 Hz midpoint m_drawlist interpolation over 30 Hz dostrats ticks:
;       - Automatic fallback to 30 FPS when frame budget overflows (framer >= 2)
;       - Uses single-VBlank DMA (requires overclocked emulator setup with extra VBlank scanlines)
;-----------------------------------------------------------------------------
INTERP_60FPS	equ	0

;-----------------------------------------------------------------------------
; Full 256x224 Mode 1/2 viewport expansion & focal zoom (emulator OC target):
;   FULL_RES_256X224: 0 = standard 224x192, 1 = full 256x224 (SCMR OBJ + single-buf VRAM)
;   ZOOM_FOCAL_SCALE: 0 = stock focal length (wider FOV), 1 = ~1.15x zoomed projection
;-----------------------------------------------------------------------------
FULL_RES_256X224	equ	0
ZOOM_FOCAL_SCALE	equ	0

;-----------------------------------------------------------------------------
; Mode 3 8bpp (256-color indexed CGRAM, dither-free OKLCH shading, OC target):
;   MODE3_256X224_8BPP:   0 = off, 1 = Mode 3 8bpp framebuffer
;   VIEWPORT_ROWS:        24 = 256x192 (48KB VRAM, 64KB SRAM, full BG2/OAM)
;   GOURAUD_8BPP_SHADING: 0 = Phase 1 (16-shade OKLCH flat + specular + Z-fog)
;-----------------------------------------------------------------------------
MODE3_256X224_8BPP	equ	0
VIEWPORT_ROWS		equ	24
GOURAUD_8BPP_SHADING	equ	0

;-----------------------------------------------------------------------------
; Mode 5 Interlaced 512x384 (30p PsF & 60i, emulator OC target):
;   HIRES_512X384:        0 = off, 1 = Mode 5 Interlaced 512x384 (2-pass SCMR OBJ)
;   HIRES_INTERLACE_MODE: 0 = 30p PsF (combing-free weave), 1 = 60i (requires INTERP_60FPS=1)
;-----------------------------------------------------------------------------
HIRES_512X384		equ	0
HIRES_INTERLACE_MODE	equ	0
	ENDC

	IFEQ	UNIFIED_BUILD
	IFNE	HALF_RES_WIDE
	IFEQ	HALF_RES_30FPS
	error	<HALF_RES_WIDE requires HALF_RES_30FPS=1>
	ENDC
	ENDC

	IFNE	HALF_RES_30FPS
	IFNE	INTERP_60FPS
	error	<HALF_RES_30FPS and INTERP_60FPS are mutually exclusive>
	ENDC
	IFNE	FULL_RES_256X224
	error	<HALF_RES_30FPS and FULL_RES_256X224 are mutually exclusive>
	ENDC
	IFNE	MODE3_256X224_8BPP
	error	<HALF_RES_30FPS and MODE3_256X224_8BPP are mutually exclusive>
	ENDC
	IFNE	HIRES_512X384
	error	<HALF_RES_30FPS and HIRES_512X384 are mutually exclusive>
	ENDC
	ENDC

	IFNE	MODE3_256X224_8BPP
	IFNE	FULL_RES_256X224
	error	<MODE3_256X224_8BPP and FULL_RES_256X224 are mutually exclusive>
	ENDC
	IFNE	HIRES_512X384
	error	<MODE3_256X224_8BPP and HIRES_512X384 are mutually exclusive>
	ENDC
	ENDC

	IFNE	HIRES_512X384
	IFNE	FULL_RES_256X224
	error	<HIRES_512X384 and FULL_RES_256X224 are mutually exclusive>
	ENDC
	IFNE	HIRES_INTERLACE_MODE
	IFEQ	INTERP_60FPS
	error	<HIRES_INTERLACE_MODE=1 (60i) requires INTERP_60FPS=1>
	ENDC
	ENDC
	ENDC
	ENDC

SINGLE_VBLANK_DMA	equ	INTERP_60FPS!FULL_RES_256X224!MODE3_256X224_8BPP!HIRES_512X384
WIDE_256		equ	FULL_RES_256X224!HALF_RES_WIDE!MODE3_256X224_8BPP!HIRES_512X384
	IFNE	UNIFIED_BUILD
SRAM_DB			equ	SPEED_MODE
	ELSEIF
	IFEQ	SINGLE_VBLANK_DMA
SRAM_DB			equ	SPEED_MODE
	ELSEIF
SRAM_DB			equ	0
	ENDC
	ENDC

; Doubled if 21Mhz GSU is on. If you don't want that, just remove the multiply from the equate.
	IFEQ	SPEED_MODE
barrelrolldelay	equ	3*(fast+1)
	ELSEIF
barrelrolldelay	equ	3*(fast+1+1)
	ENDC

; Enables a timer. when the defined time runs out, the game returns to the controls screen.
; [0 = off, 1 = on]
cestimeron			equ	0

; Timer countdown (in minutes)
; highest possible is 99
cestime				equ	15

; On-screen location of timer
timerx = 20 ; Column (from left of screen) 0 - 28
timery = 2 ; Row (from top of screen) 0 - 24

; Credits Sequence Behavior

; Enable the ability to press START at the "THE END" screen to exit back to controls select
; [0 = off, 1 = on]
exitcredits	equ	1

; Random Number Generation Behavior

; 0 = RNG reset at map screen (vanilla)
; 1 = RNG set at boot and never reset
; 2 = 789 xorshift RNG, seed set at boot and never reset (Saves 2 bytes of zeropage)
rngmode	equ	0

; Random Teammate Selection Behavior

; 0 = 50/50 Peppy/Slippy 40/60 Falco/Peppy 40/60 Falco/Slippy
; 1 = Completely random
randomselectmode	equ	0

; Chance of teammate selection for randomselectmode 1
teammateselectchance	equ	3

; Random Vertices

; randomize the vertices slightly
; [0 = off, 1 = on]
randverts1	equ	0

; decimal value of the binary AND value of the max number you want to add to each point
; Recommended values: 1, 3, 7, 15, 31, 63 (representing 00000001,00000011,00000111,00001111,00011111,00111111)
randvertandbit	equ	15

; randomize the vertices a lot, Both will not activate at once
; [0 = off, 1 = on]
randverts2	equ	0		

;####################################################################################################################

; Sanity checks (do not touch)

	IFEQ	numlives
	printf	"numlives cannot be zero!"
	error+
	ENDC
