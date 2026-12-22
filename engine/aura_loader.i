; AuraLoader v1.0 - Demoscenowy Loader & Dekompresor ACRN (640x256 HiRes)
LD_BPL0	= $00020000
LD_BPL1	= $00025000
LD_COP	= $0002a000

ld_init:
	movem.l	d0-d7/a0-a6,-(sp)
	lea	LD_BPL0,a0
	move.w	#10239,d0
.cl:	clr.l	(a0)+
	dbf	d0,.cl
	lea	LD_COP,a0
	lea	.ct(pc),a1
.cp:	move.l	(a1)+,d0
	move.l	d0,(a0)+
	cmp.l	#$fffffffe,d0
	bne.s	.cp
	move.l	#LD_COP,$dff080
	clr.w	$dff088
	move.w	#$8380,$dff096
	lea	.t1(pc),a0
	moveq	#18,d0
	moveq	#84,d1
	moveq	#3,d2
	bsr.w	ld_txt
	lea	.t2(pc),a0
	moveq	#22,d0
	moveq	#104,d1
	moveq	#1,d2
	bsr.w	ld_txt
	bsr.w	ld_box
	movem.l	(sp)+,d0-d7/a0-a6
	rts
.ct:	dc.l	$00e00002,$00e20000,$00e40002,$00e65000
	dc.l	$0100a200,$01020000,$01040000,$01060c00
	dc.l	$01080000,$010a0000,$0092003c,$009400d4
	dc.l	$008e2c81,$00902cc1,$01fc0000
	dc.l	$01800012,$018204bf,$01840fc2,$01860fff
	dc.l	$e007fffe,$01800136,$e207fffe,$01800259
	dc.l	$e407fffe,$01800012,$fffffffe
.t1:	dc.b	"AURA-3D AGA ENGINE v2.0.3  [THEA1200 / MC68040]",0
.t2:	dc.b	"LOADING & DECRUNCHING GAME.PAK...",0
	even
ld_txt:	mulu.w	#80,d1
	add.l	d0,d1
	lea	LD_BPL0,a2
	lea	LD_BPL1,a3
	add.l	d1,a2
	add.l	d1,a3
	lea	ld_fnt(pc),a4
.ch:	moveq	#0,d0
	move.b	(a0)+,d0
	beq.s	.dn
	sub.w	#32,d0
	bpl.s	.ok
	moveq	#0,d0
.ok:	lsl.w	#3,d0
	lea	0(a4,d0.w),a5
	moveq	#7,d3
	moveq	#0,d4
.rw:	move.b	(a5)+,d5
	btst	#0,d2
	beq.s	.p0
	move.b	d5,0(a2,d4.w)
.p0:	btst	#1,d2
	beq.s	.p1
	move.b	d5,0(a3,d4.w)
.p1:	add.w	#80,d4
	dbf	d3,.rw
	addq.l	#1,a2
	addq.l	#1,a3
	bra.s	.ch
.dn:	rts
ld_box:	lea	LD_BPL0+128*80+8,a0
	lea	LD_BPL0+143*80+8,a1
	moveq	#63,d0
.hb:	move.b	#$ff,(a0)+
	move.b	#$ff,(a1)+
	dbf	d0,.hb
	lea	LD_BPL0+129*80+8,a0
	moveq	#13,d0
.vb:	move.b	#$80,(a0)
	move.b	#$01,63(a0)
	add.w	#80,a0
	dbf	d0,.vb
	rts
ld_bar:	movem.l	d0-d3/a0-a1,-(sp)
	move.l	d6,d0
	lsl.l	#6,d0
	divu.l	d7,d0
	cmp.w	#62,d0
	ble.s	.ok
	moveq	#62,d0
.ok:	subq.w	#1,d0
	bmi.s	.dn
	lea	LD_BPL1+130*80+9,a0
	moveq	#11,d1
.yl:	move.l	a0,a1
	move.w	d0,d2
.xl:	move.b	#$ff,(a1)+
	dbf	d2,.xl
	add.w	#80,a0
	dbf	d1,.yl
.dn:	movem.l	(sp)+,d0-d3/a0-a1
	rts
ld_uncrunch:
	addq.l	#4,a0
	move.l	(a0)+,d7
	addq.l	#8,a0
	move.l	d7,d5
	lsr.l	#8,d5
	lsr.l	#4,d5
	moveq	#0,d6
	move.w	#$0fff,d4
.lp:	cmp.l	d7,d6
	bcc.s	.end
	moveq	#0,d0
	move.b	(a0)+,d0
	bmi.s	.run
	move.w	d0,d1
.lit:	move.b	(a0)+,(a1)+
	addq.l	#1,d6
	dbf	d1,.lit
	bra.s	.chk
.run:	and.w	#$7f,d0
	move.b	(a0)+,d2
.rlp:	move.b	d2,(a1)+
	addq.l	#1,d6
	dbf	d0,.rlp
.chk:	move.l	d6,d3
	and.w	d4,d3
	bne.s	.lp
	bsr.s	ld_bar
	bra.s	.lp
.end:	bsr.s	ld_bar
	lea	.t3(pc),a0
	moveq	#26,d0
	move.w	#156,d1
	moveq	#3,d2
	bsr.w	ld_txt
	moveq	#24,d1
.wt:	move.l	$dff004,d0
	and.l	#$1ff00,d0
	cmp.l	#$12000,d0
	bcs.s	.wt
	dbf	d1,.wt
	move.w	#$0100,$dff096
	rts
.t3:	dc.b	"DECRUNCH OK - LAUNCHING!",0
	even
ld_fnt:	incbin	"../demo_v1/scroll_font.bin"
