	include	"whdload.i"
	machine	68020
	section	code,code
ws:	SLAVE_HEADER
	dc.w	17
	dc.w	WHDLF_NoError|WHDLF_Req68020|WHDLF_ReqAGA|WHDLF_ClearMem
	dc.l	$00200000
	dc.l	0
	dc.w	_start-ws
	dc.w	0
	dc.w	0
	dc.b	0
	dc.b	$59
ws_exp:	dc.l	$00780000
	dc.w	_n-ws,_c-ws,_i-ws
	dc.w	0
	dc.l	0
	dc.w	0,0
_n:	dc.b	"Aura 3D AGA Engine v2.0.7",0
_c:	dc.b	"malek69 & Gemini AI (2026)",0
_i:	dc.b	"AuraLoader ACRN + AGA 640x480",0
_e:	dc.b	"GAME.PAK",0
	even
_start:	lea	rl(pc),a1
	move.l	a0,(a1)
	bsr.w	ld_init
	move.l	rl(pc),a2
	move.l	ws_exp(pc),a1
	add.l	#$00400000,a1
	lea	_e(pc),a0
	jsr	(resload_LoadFile,a2)
	move.l	ws_exp(pc),a1
	move.l	a1,a0
	add.l	#$00400000,a0
	bsr.w	ld_uncrunch
	bsr.w	os_init
	move.l	rl(pc),a2
	move.l	ws_exp(pc),a3
	move.l	a3,a0
	clr.l	-(a7)
	move.l	#$00040000,-(a7)
	pea	WHDLTAG_CHIPPTR
	pea	8.w
	pea	WHDLTAG_ALIGN
	move.l	a7,a1
	jsr	(resload_Relocate,a2)
	add.w	#20,a7
	jsr	(a3)
	pea	TDREASON_OK.w
	move.l	rl(pc),a0
	jmp	(resload_Abort,a0)
rl:	dc.l	0
	include	"aura_loader.i"
	include	"aura_os_stub.i"
os_init:
	rts
	end
