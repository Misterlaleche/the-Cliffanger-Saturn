	.file	"<artificial>"
	.text
	.text
	.section	.text.er09_sync_fault,"ax",@progbits
	.align 1
	.type	_er09_sync_fault, @function
_er09_sync_fault:
	mov.l	r8,@-r15
	mov	#0,r2
	mov.l	r9,@-r15
	mov	r2,r0
	mov.l	r10,@-r15
	mov	#2,r2
	mov.l	r11,@-r15
	mov	r5,r11
	shlr8	r5
	shlr2	r5
	shlr2	r5
	mov	r11,r9
	mov.l	.L48,r8
	shlr2	r9
	mov	r11,r3
	mov	r5,r10
	shlr	r9
	shlr2	r3
	add	#-1,r10
	mov	#7,r6
	mov	#7,r7
	mov	r4,r1
	shlr2	r3
	mov.b	r0,@(2,r8)
	cmp/hi	r2,r10
	and	r9,r6
	and	r11,r7
	add	#2,r1
	bt.s	.L2
	shlr2	r3
	mov	r5,r0
	cmp/eq	#2,r0
	mov	r3,r0
	movt	r2
	tst	#6,r0
	bt.s	.L56
	mov	r9,r0
	mov	r6,r10
	add	#-5,r10
	mov	#1,r5
	cmp/hi	r5,r10
	bf.s	.L6
	add	#4,r4
	mov	r6,r0
	cmp/eq	#7,r0
	bf.s	.L6
	mov	r1,r4
	mov	r7,r0
	cmp/eq	#1,r0
	bt.s	.L7
	mov	#4,r4
	cmp/eq	#4,r0
	bf.s	.L23
	tst	r2,r2
	bf.s	.L6
	add	r1,r4
.L23:
	mov	#2,r4
.L7:
	add	r1,r4
.L6:
	mov	r3,r0
	and	#7,r0
	mov	r4,r1
	cmp/eq	#7,r0
	bf.s	.L9
	add	#2,r1
	mov	r11,r0
	shlr8	r0
	shlr	r0
	and	#7,r0
	cmp/eq	#1,r0
	bf.s	.L9
	mov	r9,r0
	tst	#6,r0
	bf	.L9
	bra	.L9
	add	#2,r1
.L2:
	mov	r5,r10
	add	#-6,r10
	mov	#1,r2
	cmp/hi	r2,r10
	bf	.L1
	mov.l	.L49,r2
	mov.w	.L50,r10
	and	r11,r2
	cmp/eq	r10,r2
	bt.s	.L1
	mov	r5,r0
	mov	#3,r2
	and	r2,r3
	cmp/eq	#14,r0
	bf.s	.L11
	mov	r3,r0
	cmp/eq	#3,r0
	bf.s	.L1
	mov	#0,r2
	bra	.L58
	mov	r9,r0
.L11:
	cmp/eq	#2,r0
	mov	#7,r3
	movt	r10
	cmp/hi	r3,r5
	bf.s	.L13
	mov	r10,r2
	mov.w	.L51,r3
	mov	r11,r5
	and	r3,r5
	cmp/eq	r3,r5
	bf.s	.L56
	mov	r9,r0
	bra	.L56
	mov	#1,r2
.L13:
	tst	r5,r5
	bf.s	.L4
	swap.b	r11,r0
	tst	#1,r0
	bf	.L21
	mov.w	.L52,r3
	mov.w	.L53,r5
	and	r11,r3
	cmp/eq	r5,r3
	bf.s	.L14
	cmp/pl	r10
	mov	r4,r1
	add	#4,r1
	bra	.L4
	mov	#0,r2
.L14:
	bt.s	.L15
	mov	#4,r3
	mov	#2,r3
.L15:
	bra	.L4
	add	r3,r1
.L21:
	mov	#0,r2
.L4:
	mov	r9,r0
.L56:
.L58:
	tst	#6,r0
	bt.s	.L1
	mov	r6,r0
	cmp/eq	#7,r0
	mov	r11,r0
	movt	r5
	tst	#4,r0
	bt.s	.L24
	tst	r5,r5
	bf	.L1
.L24:
	mov	r6,r0
	cmp/eq	#4,r0
	bf.s	.L17
	cmp/pl	r2
	bt.s	.L57
	mov	r11,r0
	bra	.L9
	add	#2,r1
.L17:
	mov	r11,r0
.L57:
	tst	#6,r0
	bf.s	.L9
	tst	r5,r5
	bt.s	.L9
	add	r7,r7
	add	#2,r7
	add	r7,r1
.L9:
	mov.l	.L54,r2
	mov	#1,r0
	mov.b	r0,@(2,r8)
	mov.l	r1,@(56,r2)
.L1:
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L50:
	.short	20080
.L51:
	.short	448
.L52:
	.short	3840
.L53:
	.short	2048
.L55:
	.align 2
.L48:
	.long	_cpu+128
.L49:
	.long	65520
.L54:
	.long	_cpu+64
	.size	_er09_sync_fault, .-_er09_sync_fault
	.section	.text.er09_write,"ax",@progbits
	.align 1
	.type	_er09_write, @function
_er09_write:
	mov.b	@(12,r4),r0
	mov	r0,r2
	tst	r2,r2
	bf.s	.L60
	extu.b	r0,r0
	mov.b	@(13,r4),r0
	extu.b	r0,r4
	mov	r5,r0
	cmp/eq	#4,r0
	bt.s	.L75
	cmp/eq	#2,r0
	bt.s	.L76
	shll2	r4
	mov.l	.L85,r0
	extu.b	r6,r6
	mov.w	.L80,r2
	add	r0,r4
	mov.l	@r4,r1
	and	r2,r1
	or	r6,r1
	rts	
	mov.l	r1,@r4
	.align 1
.L60:
	cmp/eq	#1,r0
	bt.s	.L77
	mov	r5,r0
	mov.l	@r4,r3
	mov.w	.L81,r1
	cmp/eq	#1,r0
	mov.l	.L82,r2
	and	r3,r1
	bt.s	.L78
	add	r2,r1
	cmp/eq	#2,r0
	bt.s	.L74
	tst	r7,r7
	bt.s	.L69
	mov	r3,r0
	mov	r6,r0
	mov.w	r0,@(2,r1)
	shlr16	r6
.L74:
	mov.w	r6,@r1
.L67:
	mov.b	@(14,r4),r0
	tst	r0,r0
	bt	.L59
	mov.b	@(13,r4),r0
	mov.l	.L85,r3
	extu.b	r0,r1
	mov.l	@(8,r4),r2
	shll2	r1
	add	r3,r1
	mov.l	r2,@(32,r1)
.L59:
	rts	
	nop
	.align 1
.L75:
	mov.l	.L85,r1
	shll2	r4
	mov	r4,r0
	rts	
	mov.l	r6,@(r0,r1)
	.align 1
.L77:
	cmp/eq	#2,r0
	bf	.L65
	exts.w	r6,r6
.L65:
	mov.b	@(13,r4),r0
	extu.b	r0,r4
	mov.l	.L85,r0
	shll2	r4
	add	r0,r4
	rts	
	mov.l	r6,@(32,r4)
	.align 1
.L78:
	bra	.L67
	mov.b	r6,@r1
	.align 1
.L76:
	mov.l	.L86,r0
	rts	
	mov.w	r6,@(r0,r4)
	.align 1
.L69:
	tst	#3,r0
	bf.s	.L70
	mov	r6,r0
	bra	.L67
	mov.l	r6,@r1
	.align 1
.L70:
	mov	r6,r2
	shlr16	r2
	mov.w	r2,@r1
	bra	.L67
	mov.w	r0,@(2,r1)
	.align 1
.L80:
	.short	-256
.L81:
	.short	16383
.L87:
	.align 2
.L85:
	.long	_cpu
.L82:
	.long	_board+32800
.L86:
	.long	_cpu+2
	.size	_er09_write, .-_er09_write
	.section	.text.er09_span,"ax",@progbits
	.align 1
	.type	_er09_span, @function
_er09_span:
	mov.l	.L93,r1
	mov	r4,r0
	tst	#1,r0
	bf.s	.L91
	and	r4,r1
	mov.l	.L94,r2
	cmp/hi	r2,r1
	bf.s	.L90
	tst	r6,r6
	mov.l	.L95,r2
	sub	r5,r2
	cmp/hs	r1,r2
	rts	
	movt	r0
	.align 1
.L90:
	bf.s	.L88
	mov	#0,r0
	mov.l	.L96,r2
	sub	r5,r2
	cmp/hs	r1,r2
	rts	
	movt	r0
	.align 1
.L91:
	mov	#0,r0
.L88:
	rts	
	nop
.L97:
	.align 2
.L93:
	.long	16777215
.L94:
	.long	1654783
.L95:
	.long	1671168
.L96:
	.long	1048576
	.size	_er09_span, .-_er09_span
	.section	.text.er09_condition,"ax",@progbits
	.align 1
	.type	_er09_condition, @function
_er09_condition:
	mov	r4,r1
	shlr2	r1
	shlr	r1
	mov	r4,r3
	shlr	r3
	xor	r3,r1
	mov	#14,r3
	mov	#4,r7
	mov	#1,r2
	cmp/hi	r3,r5
	and	r4,r7
	bf.s	.L118
	and	r1,r2
	mov	r7,r0
	or	r2,r0
	mov	#-1,r4
	tst	r0,r0
	rts	
	negc	r4,r0
	.align 1
.L118:
	mova	.L101,r0
	mov.b	@(r0,r5),r5
	braf	r5
	nop
.L102:
	.align 2
.L101:
	.byte	.L117-.L102
	.byte	.L115-.L102
	.byte	.L114-.L102
	.byte	.L113-.L102
	.byte	.L112-.L102
	.byte	.L111-.L102
	.byte	.L110-.L102
	.byte	.L109-.L102
	.byte	.L108-.L102
	.byte	.L107-.L102
	.byte	.L106-.L102
	.byte	.L105-.L102
	.byte	.L104-.L102
	.byte	.L103-.L102
	.byte	.L100-.L102
	.align 1
.L117:
	rts	
	mov	#1,r0
	.align 1
.L100:
	mov	r7,r0
	or	r2,r0
	tst	r0,r0
	rts	
	movt	r0
	.align 1
.L103:
	rts	
	mov	r2,r0
	.align 1
.L104:
	mov	r1,r0
	tst	#1,r0
	rts	
	movt	r0
	.align 1
.L105:
	mov	r4,r0
	tst	#8,r0
	mov	#-1,r4
	rts	
	negc	r4,r0
	.align 1
.L106:
	mov	r4,r0
	tst	#8,r0
	rts	
	movt	r0
	.align 1
.L107:
	mov	r4,r0
	tst	#2,r0
	mov	#-1,r4
	rts	
	negc	r4,r0
	.align 1
.L108:
	mov	r4,r0
	tst	#2,r0
	rts	
	movt	r0
	.align 1
.L109:
	tst	r7,r7
	mov	#-1,r4
	rts	
	negc	r4,r0
	.align 1
.L110:
	tst	r7,r7
	rts	
	movt	r0
	.align 1
.L111:
	mov	r4,r0
	rts	
	and	#1,r0
	.align 1
.L112:
	mov	r4,r0
	tst	#1,r0
	rts	
	movt	r0
	.align 1
.L113:
	mov	r4,r0
	tst	#5,r0
	mov	#-1,r4
	rts	
	negc	r4,r0
	.align 1
.L114:
	mov	r4,r0
	tst	#5,r0
	rts	
	movt	r0
	.align 1
.L115:
	rts	
	mov	#0,r0
	.size	_er09_condition, .-_er09_condition
	.section	.text.er09_math,"ax",@progbits
	.align 1
	.type	_er09_math, @function
_er09_math:
	mov.l	r8,@-r15
	mov.l	r9,@-r15
	mov.l	r10,@-r15
	mov.l	@(12,r15),r0
	cmp/eq	#4,r0
	bt.s	.L130
	cmp/eq	#2,r0
	bt.s	.L141
	extu.b	r5,r3
	mov.w	.L144,r8
	mov.w	.L145,r2
	extu.b	r6,r9
	extu.b	r7,r1
.L120:
	mov	#-16,r10
	tst	r1,r1
	bf.s	.L123
	and	r4,r10
.L143:
	mov	#4,r0
	or	r0,r10
.L124:
	mov.l	@(16,r15),r0
	xor	r5,r7
	cmp/eq	#1,r0
	bt.s	.L142
	xor	r6,r5
.L125:
	and	r7,r5
	cmp/hi	r3,r9
	and	r2,r5
	movt	r3
	mov	r5,r4
	tst	r8,r5
	bt.s	.L128
	and	r8,r4
	mov	#2,r4
.L128:
	mov	r10,r0
	or	r3,r0
	mov	r0,r1
	mov.l	@(16,r15),r0
	cmp/eq	#3,r0
	bt.s	.L119
	or	r4,r1
.L127:
	mov	r1,r0
	mov	#-17,r4
	and	r4,r0
	shll2	r3
	shll2	r3
	mov	r0,r1
	or	r3,r1
.L119:
	mov.l	@r15+,r10
	mov	r1,r0
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L141:
	extu.w	r7,r1
	mov	#-16,r10
	tst	r1,r1
	extu.w	r5,r3
	extu.w	r6,r9
	mov.l	.L146,r8
	mov.l	.L147,r2
	bt.s	.L143
	and	r4,r10
.L123:
	tst	r1,r2
	bt.s	.L124
	mov.l	@(16,r15),r0
	mov	#8,r4
	xor	r5,r7
	cmp/eq	#1,r0
	or	r4,r10
	bf.s	.L125
	xor	r6,r5
.L142:
	mov	r5,r6
	mov	r2,r5
	and	r8,r6
	and	r8,r5
	cmp/hi	r1,r3
	and	r5,r7
	not	r6,r1
	movt	r3
	mov	r1,r4
	tst	r7,r1
	bt.s	.L126
	and	r7,r4
	mov	#2,r4
.L126:
	mov	r10,r0
	or	r3,r0
	mov	r0,r1
	bra	.L127
	or	r4,r1
	.align 1
.L130:
	mov	r7,r1
	mov	r6,r9
	mov	r5,r3
	mov.l	.L148,r2
	bra	.L120
	mov	#-1,r8
	.align 1
.L144:
	.short	255
.L145:
	.short	128
.L149:
	.align 2
.L146:
	.long	65535
.L147:
	.long	32768
.L148:
	.long	-2147483648
	.size	_er09_math, .-_er09_math
	.section	.text.er09_nz,"ax",@progbits
	.align 1
	.type	_er09_nz, @function
_er09_nz:
	mov	r6,r0
	cmp/eq	#4,r0
	bt.s	.L155
	cmp/eq	#2,r0
	bt	.L152
	mov.w	.L159,r1
	extu.b	r5,r2
.L151:
	mov	#-16,r0
	tst	r2,r2
	bf.s	.L153
	and	r4,r0
	or	#4,r0
.L153:
	tst	r5,r1
	bt	.L150
	rts	
	or	#8,r0
	.align 1
.L152:
	mov.l	.L160,r1
	bra	.L151
	extu.w	r5,r2
	.align 1
.L150:
	rts	
	nop
	.align 1
.L155:
	mov.l	.L161,r1
	bra	.L151
	mov	r5,r2
	.align 1
.L159:
	.short	128
.L162:
	.align 2
.L160:
	.long	32768
.L161:
	.long	-2147483648
	.size	_er09_nz, .-_er09_nz
	.section	.text.er16_dispatch_miss.lto_priv.181,"ax",@progbits
	.align 1
	.global	_er16_dispatch_miss.lto_priv.181
	.hidden	_er16_dispatch_miss.lto_priv.181
	.type	_er16_dispatch_miss.lto_priv.181, @function
_er16_dispatch_miss.lto_priv.181:
	rts	
	mov	#0,r0
	.size	_er16_dispatch_miss.lto_priv.181, .-_er16_dispatch_miss.lto_priv.181
	.section	.text.er_native_objects,"ax",@progbits
	.align 1
	.type	_er_native_objects, @function
_er_native_objects:
	mov.l	r8,@-r15
	mov	r4,r3
	mov.l	r9,@-r15
	mov	#0,r9
	mov.l	r10,@-r15
	mov.l	r11,@-r15
	mov.l	r12,@-r15
	mov.l	r13,@-r15
	mov.l	.L781,r5
	mov.l	r14,@-r15
	mov	r5,r1
	sts.l	pr,@-r15
	add	#64,r1
	mov.l	@(0,r1),r2
	cmp/eq	r4,r2
	bf.s	.L1392
	add	#-20,r15
	mov	r1,r2
	add	#124,r2
	mov.l	@(52,r2),r14
	cmp/pl	r14
	bf	.L1392
	mov.l	@(56,r5),r7
	mov.l	.L782,r2
	cmp/eq	r2,r7
	bf	.L1392
	mov.l	@(52,r5),r0
	mov	#1,r4
	mov	r0,r2
	mov.l	r0,@(12,r15)
	tst	#1,r0
	bf.s	.L1392
	and	r4,r2
	mov.l	.L783,r4
	mov.w	.L784,r7
	add	r0,r4
	cmp/hi	r7,r4
	bt.s	.L1392
	mov	r2,r9
	mov	r1,r2
	add	#64,r2
	mov.b	@(7,r2),r0
	tst	r0,r0
	bf	.L1392
	mov.l	.L785,r2
	mov.l	@(48,r1),r6
	mov.l	.L786,r8
	and	r2,r6
	mov	r5,r2
	add	#124,r2
	mov.l	@(4,r2),r7
	mov.l	@(12,r2),r2
	and	r8,r7
	or	r7,r6
	and	r8,r2
	or	r2,r6
	mov.l	@(40,r1),r2
	or	r2,r6
	tst	r6,r6
	bf.s	.L1392
	mov	r5,r2
	add	#112,r2
	mov.b	@(1,r2),r0
	tst	r0,r0
	bt.s	.L1530
	mov	r4,r2
.L1392:
	mov.w	.L1611,r0
	braf	r0
	mov	r9,r0
.L1611:
	.word .L1594-.L1611
.L1530:
	mov.w	@(8,r1),r0
	mov.l	.L787,r7
	shlr	r2
	add	r2,r2
	extu.w	r0,r12
	mov.w	@(10,r1),r0
	mov	r2,r13
	add	r7,r13
	mov.l	@(4,r1),r6
	mov	#0,r7
	extu.w	r0,r1
.L166:
	mov.l	.L788,r2
	cmp/eq	r2,r3
	bt.s	.L1393
	cmp/hi	r2,r3
	bf	.L1591
	bra	.L168
	nop
.L1591:
	mov.l	.L789,r2
	cmp/eq	r2,r3
	bf.s	.L1590
	cmp/hi	r2,r3
	bra	.L169
	mov	#8,r2
.L1590:
	bf	.L1589
	bra	.L170
	nop
.L1589:
	add	#-120,r2
	cmp/eq	r2,r3
	bf.s	.L1588
	cmp/hi	r2,r3
	bra	.L171
	mov	#40,r2
.L1588:
	bt.s	.L172
	add	#-74,r2
	cmp/eq	r2,r3
	bt.s	.L1398
	cmp/hi	r2,r3
	bt.s	.L174
	add	#-12,r2
	cmp/eq	r2,r3
	bt	.L1398
	add	#4,r2
	cmp/eq	r2,r3
	bf	.L1586
	bra	.L175
	mov	#16,r2
.L1586:
	add	#-20,r2
	cmp/eq	r2,r3
	bf	.L1400
	bra	.L780
	mov	#36,r2
.L174:
	mov.l	.L790,r2
	cmp/eq	r2,r3
	bf.s	.L1584
	cmp/hi	r2,r3
	bra	.L178
	mov	#52,r2
.L1584:
	bt.s	.L179
	add	#-2,r2
	cmp/eq	r2,r3
	bf	.L1423
.L1393:
	bra	.L1595
	mov	r3,r9
.L1423:
.L1400:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1612,r13
	braf	r13
	mov.l	@r15+,r13
.L1612:
	.word .L1596-.L1612
.L179:
	mov.l	.L791,r2
	cmp/eq	r2,r3
	bf	.L1583
	bra	.L180
	mov	#72,r2
.L1583:
	add	#22,r2
	cmp/eq	r2,r3
	bf	.L1582
	bra	.L181
	mov	#72,r2
.L1582:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1613,r13
	braf	r13
	mov.l	@r15+,r13
.L1613:
	.word .L1596-.L1613
	.align 1
.L784:
	.short	16320
.L792:
	.align 2
.L781:
	.long	_cpu
.L782:
	.long	1654784
.L783:
	.long	-1654784
.L785:
	.long	-16711936
.L786:
	.long	-65536
.L787:
	.long	_board+32800
.L788:
	.long	395494
.L789:
	.long	394734
.L790:
	.long	394546
.L791:
	.long	394564
.L172:
	mov.l	.L793,r2
	cmp/eq	r2,r3
	bf	.L1581
	bra	.L182
	add	#-16,r14
.L1581:
	cmp/hi	r2,r3
	bt.s	.L183
	add	#-54,r2
	cmp/eq	r2,r3
	bf.s	.L1580
	cmp/hi	r2,r3
	bra	.L184
	mov	#20,r2
.L1580:
	bt.s	.L185
	add	#-4,r2
	cmp/eq	r2,r3
	bf	.L1452
.L1398:
	bra	.L173
	nop
.L1452:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1614,r13
	braf	r13
	mov.l	@r15+,r13
.L1614:
	.word .L1596-.L1614
.L185:
	mov.l	.L794,r2
	cmp/eq	r2,r3
	bf	.L1579
	bra	.L186
	mov	#48,r2
.L1579:
	add	#22,r2
	cmp/eq	r2,r3
	bf	.L1578
	bra	.L187
	mov	#48,r2
.L1578:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1615,r13
	braf	r13
	mov.l	@r15+,r13
.L1615:
	.word .L1596-.L1615
.L183:
	mov.l	.L795,r2
	cmp/eq	r2,r3
	bf.s	.L1577
	cmp/hi	r2,r3
	bra	.L188
	mov	#16,r2
.L1577:
	bt.s	.L189
	add	#-18,r2
	cmp/eq	r2,r3
	bf	.L1576
	bra	.L190
	mov	#58,r2
.L1576:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1616,r13
	braf	r13
	mov.l	@r15+,r13
.L1616:
	.word .L1596-.L1616
.L189:
	mov.l	.L796,r2
	cmp/eq	r2,r3
	bf.s	.L1575
	add	#6,r2
	bra	.L191
	mov.w	@(16,r13),r0
.L1575:
	cmp/eq	r2,r3
	bf	.L1415
	bra	.L192
	mov	#16,r2
.L1415:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1617,r13
	braf	r13
	mov.l	@r15+,r13
.L1617:
	.word .L1596-.L1617
.L170:
	mov.l	.L797,r4
	cmp/eq	r4,r3
	bf.s	.L1425
	cmp/hi	r4,r3
	mov.w	.L1618,r1
	braf	r1
	nop
.L1618:
	.word .L193-.L1618
.L1425:
	bt	.L194
	mov.l	.L798,r2
	cmp/eq	r2,r3
	bf.s	.L1572
	cmp/hi	r2,r3
	mov.w	.L1619,r2
	braf	r2
	mov	#24,r2
.L1619:
	.word .L195-.L1619
.L1572:
	bt	.L196
	mov.l	.L802,r2
	cmp/eq	r2,r3
	bf.s	.L1442
	cmp/hi	r2,r3
	bra	.L197
	nop
.L1442:
	bt.s	.L198
	add	#-4,r2
	cmp/eq	r2,r3
	bf	.L1415
	mov.l	.L800,r1
	mov	r13,r2
	add	#32,r2
	mov.l	@(28,r1),r1
	mov	#-16,r7
	and	r12,r7
	mov	r1,r0
	mov.b	r0,@(4,r2)
	mov	r1,r0
	tst	#255,r0
	movt	r2
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r12
	shll2	r12
	add	r12,r12
	shll2	r2
	or	r7,r12
	or	r2,r12
	mov.w	.L801,r1
	mov.l	.L802,r9
	add	#-12,r14
	mov.l	r13,@-r15
	mov.w	.L1620,r13
	braf	r13
	mov.l	@r15+,r13
.L1620:
	.word .L256-.L1620
.L198:
	mov.l	.L803,r2
	cmp/eq	r2,r3
	bf	.L1570
	bra	.L200
	mov	#12,r2
.L1570:
	add	#8,r2
	cmp/eq	r2,r3
	bf	.L1569
	bra	.L201
	mov	#32,r2
.L1569:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1621,r13
	braf	r13
	mov.l	@r15+,r13
.L1621:
	.word .L1596-.L1621
.L196:
	mov.l	.L804,r2
	cmp/eq	r2,r3
	bf.s	.L1568
	cmp/hi	r2,r3
	mov.w	.L1622,r2
	braf	r2
	mov	#44,r2
.L1622:
	.word .L202-.L1622
.L1568:
	bt.s	.L203
	add	#-22,r2
	cmp/eq	r2,r3
	bf	.L1567
	mov.w	.L1623,r2
	braf	r2
	mov	#80,r2
.L1623:
	.word .L204-.L1623
.L1567:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1624,r13
	braf	r13
	mov.l	@r15+,r13
.L1624:
	.word .L1596-.L1624
.L203:
	mov.l	.L805,r2
	cmp/eq	r2,r3
	bt	.L1420
	add	#8,r2
	cmp/eq	r2,r3
	bf	.L1565
	mov.w	.L1625,r2
	braf	r2
	mov	#32,r2
.L1625:
	.word .L206-.L1625
.L1565:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1626,r13
	braf	r13
	mov.l	@r15+,r13
.L1626:
	.word .L1596-.L1626
.L194:
	mov.l	.L806,r2
	cmp/eq	r2,r3
	bt.s	.L1422
	cmp/hi	r2,r3
	bt.s	.L208
	add	#-20,r2
	cmp/eq	r2,r3
	bt.s	.L1424
	cmp/hi	r2,r3
	bt.s	.L209
	add	#-8,r2
	cmp/eq	r2,r3
	bt.s	.L1422
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1627,r13
	braf	r13
	mov.l	@r15+,r13
.L1627:
	.word .L1596-.L1627
.L209:
	mov.l	.L807,r2
	cmp/eq	r2,r3
	bt	.L1420
	add	#8,r2
	cmp/eq	r2,r3
	bt.s	.L1426
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1628,r13
	braf	r13
	mov.l	@r15+,r13
.L1628:
	.word .L1596-.L1628
.L208:
	mov.l	.L808,r2
	cmp/eq	r2,r3
	bf.s	.L1431
	cmp/hi	r2,r3
.L1420:
	mov.w	.L1629,r2
	braf	r2
	mov	#20,r2
.L1629:
	.word .L1597-.L1629
.L1431:
	bt.s	.L210
	add	#-2,r2
	cmp/eq	r2,r3
	bf	.L1435
.L1424:
	bra	.L1595
	mov	r3,r9
.L1435:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1630,r13
	braf	r13
	mov.l	@r15+,r13
.L1630:
	.word .L1596-.L1630
.L210:
	mov.l	.L809,r2
	cmp/eq	r2,r3
	bt	.L1426
	add	#10,r2
	cmp/eq	r2,r3
	bf	.L1564
.L1422:
	mov.w	.L1631,r2
	braf	r2
	mov	#4,r2
.L1631:
	.word .L207-.L1631
.L1564:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1632,r13
	braf	r13
	mov.l	@r15+,r13
.L1632:
	.word .L1596-.L1632
	.align 1
.L801:
	.short	6983
.L810:
	.align 2
.L793:
	.long	394688
.L794:
	.long	394646
.L795:
	.long	394712
.L796:
	.long	394720
.L797:
	.long	395420
.L798:
	.long	395342
.L802:
	.long	394758
.L800:
	.long	_cpu
.L803:
	.long	395324
.L804:
	.long	395370
.L805:
	.long	395390
.L806:
	.long	395458
.L807:
	.long	395440
.L808:
	.long	395468
.L809:
	.long	395476
.L168:
	mov.l	.L811,r2
	cmp/eq	r2,r3
	bf.s	.L1563
	cmp/hi	r2,r3
	mov.w	.L1633,r2
	braf	r2
	mov	#36,r2
.L1633:
	.word .L211-.L1633
.L1563:
	bf	.L1562
	bra	.L212
	nop
.L1562:
	mov.l	.L812,r2
	cmp/eq	r2,r3
	bf.s	.L1561
	cmp/hi	r2,r3
	mov.w	.L1634,r7
	braf	r7
	mov	#-32,r2
.L1634:
	.word .L213-.L1634
.L1561:
	bt	.L214
	mov.l	.L813,r2
	cmp/eq	r2,r3
	bf.s	.L1560
	cmp/hi	r2,r3
	mov.w	.L1635,r2
	braf	r2
	nop
.L1635:
	.word .L215-.L1635
.L1560:
	bt.s	.L216
	add	#-26,r2
	cmp/eq	r2,r3
	bf.s	.L1433
	cmp/hi	r2,r3
.L1426:
	mov.w	.L1636,r1
	braf	r1
	nop
.L1636:
	.word .L193-.L1636
.L1433:
	bt.s	.L217
	add	#-8,r2
	cmp/eq	r2,r3
	bf	.L1566
	mov.w	.L1637,r2
	braf	r2
	mov	#20,r2
.L1637:
	.word .L205-.L1637
.L1566:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1638,r13
	braf	r13
	mov.l	@r15+,r13
.L1638:
	.word .L1596-.L1638
.L217:
	mov.l	.L814,r2
	cmp/eq	r2,r3
	bf	.L1573
	mov.w	.L1639,r1
	braf	r1
	nop
.L1639:
	.word .L193-.L1639
.L1573:
	add	#14,r2
	cmp/eq	r2,r3
	bf	.L1592
	bra	.L167
	mov	r3,r9
.L1592:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1640,r13
	braf	r13
	mov.l	@r15+,r13
.L1640:
	.word .L1596-.L1640
.L216:
	mov.l	.L815,r2
	cmp/eq	r2,r3
	bf.s	.L1559
	cmp/hi	r2,r3
	mov.w	.L1641,r2
	braf	r2
	nop
.L1641:
	.word .L218-.L1641
.L1559:
	bt.s	.L219
	add	#-18,r2
	cmp/eq	r2,r3
	bf	.L1558
	mov.w	.L1642,r2
	braf	r2
	mov	#32,r2
.L1642:
	.word .L220-.L1642
.L1558:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1643,r13
	braf	r13
	mov.l	@r15+,r13
.L1643:
	.word .L1596-.L1643
.L219:
	mov.l	.L816,r2
	cmp/eq	r2,r3
	bf	.L1557
	mov.w	.L1644,r2
	braf	r2
	mov	#114,r2
.L1644:
	.word .L221-.L1644
.L1557:
	add	#36,r2
	cmp/eq	r2,r3
	bf	.L1556
	mov.w	.L1645,r2
	braf	r2
	mov	#52,r2
.L1645:
	.word .L222-.L1645
.L1556:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1646,r13
	braf	r13
	mov.l	@r15+,r13
.L1646:
	.word .L1596-.L1646
.L214:
	mov.l	.L817,r2
	cmp/eq	r2,r3
	bf.s	.L1555
	cmp/hi	r2,r3
	mov.w	.L1647,r2
	braf	r2
	mov	#54,r2
.L1647:
	.word .L223-.L1647
.L1555:
	bt	.L224
	mov.l	.L818,r2
	cmp/eq	r2,r3
	bt.s	.L1443
	cmp/hi	r2,r3
	bt.s	.L225
	add	#-10,r2
	cmp/eq	r2,r3
	bf	.L1554
	mov.w	.L1648,r2
	braf	r2
	mov	#24,r2
.L1648:
	.word .L226-.L1648
.L1554:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1649,r13
	braf	r13
	mov.l	@r15+,r13
.L1649:
	.word .L1596-.L1649
.L225:
	mov.l	.L819,r2
	cmp/eq	r2,r3
	bf	.L1553
	mov.w	.L1650,r2
	braf	r2
	mov	#112,r2
.L1650:
	.word .L227-.L1650
.L1553:
	add	#42,r2
	cmp/eq	r2,r3
	bf	.L1552
	mov.w	.L1651,r2
	braf	r2
	nop
.L1651:
	.word .L228-.L1651
.L1552:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1652,r13
	braf	r13
	mov.l	@r15+,r13
.L1652:
	.word .L1596-.L1652
.L224:
	mov.l	.L820,r2
	cmp/eq	r2,r3
	bt.s	.L1443
	cmp/hi	r2,r3
	bt.s	.L229
	add	#-10,r2
	cmp/eq	r2,r3
	bf	.L1551
	mov.w	.L1653,r2
	braf	r2
	mov	#24,r2
.L1653:
	.word .L230-.L1653
.L1551:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1654,r13
	braf	r13
	mov.l	@r15+,r13
.L1654:
	.word .L1596-.L1654
.L229:
	mov.l	.L821,r2
	cmp/eq	r2,r3
	bf.s	.L1550
	add	#52,r2
	mov.w	.L1655,r2
	braf	r2
	nop
.L1655:
	.word .L231-.L1655
.L1550:
	cmp/eq	r2,r3
	bf	.L1549
	mov.w	.L1656,r2
	braf	r2
	mov	#20,r2
.L1656:
	.word .L232-.L1656
.L1549:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1657,r13
	braf	r13
	mov.l	@r15+,r13
.L1657:
	.word .L1596-.L1657
.L212:
	mov.l	.L822,r2
	cmp/eq	r2,r3
	bf.s	.L1548
	cmp/hi	r2,r3
	mov.w	.L1658,r2
	braf	r2
	mov	#122,r2
.L1658:
	.word .L233-.L1658
.L1548:
	bt	.L234
	mov.l	.L823,r2
	cmp/eq	r2,r3
	bf.s	.L1547
	cmp/hi	r2,r3
	mov.w	.L1659,r2
	braf	r2
	mov	#82,r2
.L1659:
	.word .L235-.L1659
.L1547:
	bt.s	.L236
	add	#-78,r2
	cmp/eq	r2,r3
	bf.s	.L1459
	cmp/hi	r2,r3
.L1443:
	bra	.L197
	nop
.L1459:
	bt.s	.L237
	add	#-6,r2
	cmp/eq	r2,r3
	bf	.L1587
	bra	.L173
	nop
.L1587:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1660,r13
	braf	r13
	mov.l	@r15+,r13
.L1660:
	.word .L1596-.L1660
.L237:
	mov.l	.L824,r2
	cmp/eq	r2,r3
	bf	.L1546
	mov.w	.L1661,r2
	braf	r2
	mov	#80,r2
.L1661:
	.word .L238-.L1661
.L1546:
	add	#30,r2
	cmp/eq	r2,r3
	bf	.L1545
	mov.w	.L1662,r2
	braf	r2
	mov	#34,r2
.L1662:
	.word .L239-.L1662
.L1545:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1663,r13
	braf	r13
	mov.l	@r15+,r13
.L1663:
	.word .L1596-.L1663
.L236:
	mov.l	.L825,r2
	cmp/eq	r2,r3
	bf.s	.L1544
	cmp/hi	r2,r3
	mov.w	.L1664,r2
	braf	r2
	mov	#22,r2
.L1664:
	.word .L240-.L1664
.L1544:
	bt.s	.L241
	add	#-16,r2
	cmp/eq	r2,r3
	bf	.L1543
	mov.w	.L1665,r2
	braf	r2
	mov	#36,r2
.L1665:
	.word .L242-.L1665
.L1543:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1666,r13
	braf	r13
	mov.l	@r15+,r13
.L1666:
	.word .L1596-.L1666
.L241:
	mov.l	.L826,r2
	cmp/eq	r2,r3
	bf	.L1542
	mov.w	.L1667,r2
	braf	r2
	mov	#72,r2
.L1667:
	.word .L243-.L1667
.L1542:
	add	#24,r2
	cmp/eq	r2,r3
	bt.s	.L1460
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1668,r13
	braf	r13
	mov.l	@r15+,r13
.L1668:
	.word .L1596-.L1668
.L234:
	mov.l	.L827,r2
	cmp/eq	r2,r3
	bf.s	.L1541
	cmp/hi	r2,r3
	mov.w	.L1669,r2
	braf	r2
	mov	#58,r2
.L1669:
	.word .L244-.L1669
.L1541:
	bt.s	.L245
	add	#-92,r2
	cmp/eq	r2,r3
	bf.s	.L1540
	cmp/hi	r2,r3
	mov.w	.L1670,r2
	braf	r2
	mov	#86,r2
.L1670:
	.word .L246-.L1670
.L1540:
	bt.s	.L247
	add	#-30,r2
	cmp/eq	r2,r3
	bf	.L1539
	mov.w	.L1671,r2
	braf	r2
	mov	#106,r2
.L1671:
	.word .L248-.L1671
.L1539:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1672,r13
	braf	r13
	mov.l	@r15+,r13
.L1672:
	.word .L1596-.L1672
.L247:
	mov.l	.L828,r2
	cmp/eq	r2,r3
	bf	.L1538
	mov.w	.L1673,r2
	braf	r2
	mov	#12,r2
.L1673:
	.word .L249-.L1673
.L1538:
	add	#6,r2
	cmp/eq	r2,r3
	bf	.L1537
	mov.w	.L1674,r2
	braf	r2
	nop
.L1674:
	.word .L250-.L1674
.L1537:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1675,r13
	braf	r13
	mov.l	@r15+,r13
.L1675:
	.word .L1596-.L1675
.L829:
	.align 2
.L811:
	.long	396142
.L812:
	.long	395674
.L813:
	.long	395530
.L814:
	.long	395514
.L815:
	.long	395582
.L816:
	.long	395624
.L817:
	.long	395916
.L818:
	.long	395686
.L819:
	.long	395834
.L820:
	.long	395946
.L821:
	.long	396080
.L822:
	.long	396478
.L823:
	.long	396244
.L824:
	.long	396200
.L825:
	.long	396284
.L826:
	.long	396292
.L827:
	.long	396642
.L828:
	.long	396584
.L245:
	mov.l	.L830,r2
	cmp/eq	r2,r3
	bf.s	.L1536
	cmp/hi	r2,r3
	mov.w	.L1676,r2
	braf	r2
	mov	#36,r2
.L1676:
	.word .L251-.L1676
.L1536:
	bt.s	.L252
	add	#-2,r2
	cmp/eq	r2,r3
	bf	.L1468
.L1460:
	bra	.L197
	nop
.L1468:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1677,r13
	braf	r13
	mov.l	@r15+,r13
.L1677:
	.word .L1596-.L1677
.L252:
	mov.l	.L831,r2
	cmp/eq	r2,r3
	bf	.L1535
	mov.w	.L1678,r2
	braf	r2
	mov	#24,r2
.L1678:
	.word .L253-.L1678
.L1535:
	add	#10,r2
	cmp/eq	r2,r3
	bf	.L1470
	bra	.L197
	nop
.L1470:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1679,r13
	braf	r13
	mov.l	@r15+,r13
.L1679:
	.word .L1596-.L1679
.L780:
	cmp/gt	r2,r14
	bf	.L1470
	mov	r13,r2
	add	#32,r2
	mov.w	@r2,r5
	mov.w	@(2,r2),r0
	mov	r5,r4
	shll16	r4
	extu.w	r0,r5
	or	r4,r5
	mov	r5,r0
	mov	#1,r2
	tst	#1,r0
	bf.s	.L1470
	and	r5,r2
	mov.l	.L832,r0
	mov.w	.L833,r4
	add	r5,r0
	cmp/hi	r4,r0
	bt	.L1470
	mov.l	.L844,r1
	mov	#-16,r7
	mov.w	@(4,r13),r0
	and	r7,r12
	extu.w	r0,r4
	mov.l	r5,@(44,r1)
	mov	r0,r1
	mov.l	.L835,r0
	mov.w	.L851,r6
	add	r5,r0
	mov.l	.L852,r8
	shlr	r0
	add	r6,r0
	add	r0,r0
	mov.w	r1,@(r0,r8)
	tst	r4,r4
	mov.w	@(8,r13),r0
	movt	r6
	mov.l	.L838,r1
	mov	r0,r10
	extu.w	r0,r3
	mov.w	.L851,r0
	add	r5,r1
	shlr	r1
	add	r0,r1
	add	r1,r1
	mov	r1,r0
	mov.w	.L857,r1
	shll2	r6
	mov.w	r10,@(r0,r8)
	tst	r1,r4
	mov	#-1,r1
	negc	r1,r0
	shll2	r0
	add	r0,r0
	or	r12,r0
	or	r6,r0
	tst	r3,r3
	bf.s	.L255
	and	r0,r7
	mov	#4,r2
.L255:
	swap.b	r3,r0
	tst	#128,r0
	mov	#-1,r12
	negc	r12,r12
	shll2	r12
	add	r12,r12
	or	r7,r12
	or	r2,r12
	mov.w	.L841,r1
	mov.l	.L842,r3
	mov.l	.L847,r9
	add	#-56,r14
	mov.l	r13,@-r15
	mov.w	.L1680,r13
	braf	r13
	mov.l	@r15+,r13
.L1680:
	.word .L256-.L1680
.L173:
	mov.l	.L844,r4
	mov.l	@(60,r4),r8
	mov	r8,r5
	add	#-4,r5
	mov	r5,r0
	tst	#1,r0
	bf	.L1470
	mov.l	.L845,r2
	mov.w	.L846,r0
	add	r8,r2
	cmp/hi	r0,r2
	bt	.L1470
	mov.l	.L847,r1
	cmp/eq	r1,r3
	bt.s	.L531
	add	#12,r1
	cmp/eq	r1,r3
	bf.s	.L1534
	add	#90,r1
	mov.w	.L1681,r9
	braf	r9
	nop
.L1681:
	.word .L532-.L1681
.L1534:
	cmp/eq	r1,r3
	bf	.L1533
	mov.w	.L1682,r9
	braf	r9
	nop
.L1682:
	.word .L533-.L1682
.L1533:
	mov.l	.L854,r1
	mov.w	.L849,r9
	cmp/eq	r1,r3
	bt.s	.L257
	mov	#6,r7
	bra	.L257
	mov	#4,r7
.L531:
	mov.l	.L850,r9
	mov	#4,r7
.L257:
	mov.w	.L851,r10
	shlr	r2
	mov.l	.L852,r6
	add	r10,r2
	add	r2,r2
	mov	#6,r1
	mov	r2,r0
	mov.w	r1,@(r0,r6)
	add	r3,r7
	mov.l	.L853,r1
	mov.l	r5,@(60,r4)
	add	r8,r1
	shlr	r1
	add	r10,r1
	add	r1,r1
	mov	r1,r0
	mov.l	.L854,r1
	cmp/eq	r1,r3
	bf.s	.L535
	mov.w	r7,@(r0,r6)
	mov.w	.L855,r1
	bra	.L259
	mov	#20,r2
.L535:
	mov.w	.L856,r1
	mov	#18,r2
.L259:
	sub	r2,r14
	mov.l	r13,@-r15
	mov.w	.L1683,r13
	braf	r13
	mov.l	@r15+,r13
.L1683:
	.word .L256-.L1683
.L175:
	cmp/gt	r2,r14
	bf	.L1473
	mov.w	@(20,r13),r0
	mov.w	.L857,r1
	extu.w	r0,r2
	tst	r2,r2
	movt	r3
	mov	#-16,r0
	tst	r1,r2
	mov	#-1,r1
	and	r12,r0
	negc	r1,r12
	shll2	r12
	add	r12,r12
	shll2	r3
	or	r0,r12
	tst	r2,r2
	bt.s	.L537
	or	r3,r12
	mov.l	.L858,r9
	bra	.L261
	mov	#24,r1
.L537:
	mov.l	.L859,r9
	mov	#26,r1
.L261:
	sub	r1,r14
	mov.l	.L860,r3
	mov.w	.L861,r1
	cmp/pl	r14
	mov.l	r13,@-r15
	mov.w	.L1684,r13
	braf	r13
	mov.l	@r15+,r13
.L1684:
	.word .L1598-.L1684
.L167:
.L1595:
	add	#2,r9
	mov.w	.L862,r1
	add	#-4,r14
	mov.l	r13,@-r15
	mov.w	.L1685,r13
	braf	r13
	mov.l	@r15+,r13
.L1685:
	.word .L256-.L1685
	.align 1
.L833:
	.short	16376
.L851:
	.short	16400
.L857:
	.short	-32768
.L841:
	.short	14189
.L846:
	.short	16380
.L849:
	.short	272
.L855:
	.short	20153
.L856:
	.short	20154
.L861:
	.short	26374
.L862:
	.short	20081
.L863:
	.align 2
.L830:
	.long	396662
.L831:
	.long	396678
.L832:
	.long	-1654784
.L844:
	.long	_cpu
.L835:
	.long	-1654780
.L852:
	.long	_board
.L838:
	.long	-1654778
.L842:
	.long	394522
.L847:
	.long	394528
.L845:
	.long	-1654788
.L854:
	.long	396160
.L850:
	.long	395324
.L853:
	.long	-1654786
.L858:
	.long	394540
.L859:
	.long	394546
.L860:
	.long	394538
.L178:
	cmp/gt	r2,r14
	bt.s	.L1474
	mov	#1,r4
.L1473:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1686,r13
	braf	r13
	mov.l	@r15+,r13
.L1686:
	.word .L1596-.L1686
.L1474:
	mov.l	.L874,r2
	mov.w	@(16,r13),r0
	mov	r13,r7
	extu.w	r0,r3
	mov.l	@(28,r2),r0
	extu.b	r3,r1
	mov.l	.L884,r2
	and	#7,r0
	jsr	@r2
	add	#32,r7
	tst	r1,r0
	or	r1,r0
	mov.w	.L885,r1
	mov	#-5,r5
	and	r5,r12
	and	r1,r3
	or	r3,r0
	mov.w	r0,@(16,r13)
	movt	r5
	mov.w	@(6,r7),r0
	mov	#-1,r1
	extu.w	r0,r4
	mov	r4,r2
	add	#-36,r2
	mov	r2,r3
	xor	r4,r3
	mov	r4,r0
	and	r4,r3
	cmp/eq	#36,r0
	swap.b	r3,r0
	movt	r8
	tst	#128,r0
	negc	r1,r1
	swap.b	r2,r0
	tst	#128,r0
	mov	#-1,r2
	shll2	r5
	negc	r2,r2
	mov	#35,r3
	or	r5,r12
	cmp/hs	r4,r3
	shll2	r2
	mov	r12,r5
	add	r2,r2
	movt	r12
	or	r12,r2
	add	r1,r1
	mov	#-16,r6
	or	r2,r1
	and	r6,r5
	mov	r1,r0
	or	r5,r0
	mov	r0,r12
	mov	r4,r0
	shll2	r8
	cmp/eq	#36,r0
	bf.s	.L264
	or	r8,r12
	mov.w	.L867,r1
	add	#-42,r14
	mov.l	.L868,r3
	mov.l	.L871,r9
.L265:
	mov	r3,r6
.L1609:
	mov	#1,r7
	bra	.L166
	mov	r9,r3
.L264:
	mov.w	@(4,r7),r0
	and	r12,r6
	extu.b	r0,r1
	extu.w	r1,r3
	tst	r1,r1
	mov	r3,r0
	movt	r2
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r12
	shll2	r12
	add	r12,r12
	shll2	r2
	or	r6,r12
	tst	r3,r3
	bt.s	.L541
	or	r2,r12
	mov.l	.L870,r9
	bra	.L267
	mov	#60,r1
.L541:
	mov.l	.L871,r9
	mov	#62,r1
.L267:
	sub	r1,r14
	mov.l	.L872,r3
	mov.w	.L873,r1
	cmp/pl	r14
	mov.l	r13,@-r15
	mov.w	.L1687,r13
	braf	r13
	mov.l	@r15+,r13
.L1687:
	.word .L1598-.L1687
.L180:
	cmp/gt	r2,r14
	bf	.L1475
	mov.l	.L874,r4
	mov	#1,r2
	mov.l	@(44,r4),r9
	mov	r9,r0
	tst	#1,r0
	bf.s	.L1475
	and	r9,r2
	mov.l	.L875,r8
	mov.w	.L876,r5
	add	r9,r8
	cmp/hi	r5,r8
	bf	.L1476
.L1475:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1688,r13
	braf	r13
	mov.l	@r15+,r13
.L1688:
	.word .L1596-.L1688
.L1476:
	mov	r13,r3
	add	#32,r3
	mov.w	@(14,r3),r0
	mov	#-16,r6
	mov.w	.L882,r1
	extu.w	r0,r8
	mov.w	r0,@(4,r13)
	tst	r8,r8
	mov.w	@(18,r3),r0
	movt	r5
	mov	#-1,r3
	tst	r1,r8
	negc	r3,r1
	shll2	r1
	and	r6,r12
	add	r1,r1
	or	r12,r1
	shll2	r5
	or	r1,r5
	mov.l	.L878,r1
	extu.w	r0,r7
	mov.w	r0,@(8,r13)
	tst	r7,r7
	mov.w	.L883,r0
	add	r9,r1
	mov.l	@(28,r4),r3
	movt	r12
	shlr	r1
	mov.l	.L880,r4
	add	r0,r1
	add	r1,r1
	mov	r3,r8
	mov	r1,r0
	shlr16	r8
	mov.w	r8,@(r0,r4)
	and	r6,r5
	mov.l	.L881,r0
	shll2	r12
	mov.w	.L882,r10
	add	r9,r0
	mov.w	.L883,r9
	shlr	r0
	tst	r10,r7
	add	r9,r0
	mov	#-1,r7
	negc	r7,r1
	add	r0,r0
	mov.w	r3,@(r0,r4)
	shll2	r1
	add	r1,r1
	or	r5,r1
	mov.w	@(16,r13),r0
	or	r12,r1
	mov.l	.L884,r7
	and	r6,r1
	extu.w	r0,r6
	mov	r3,r0
	and	#7,r0
	jsr	@r7
	mov	#1,r4
	shll	r3
	mov	r0,r7
	movt	r0
	extu.b	r6,r5
	shll2	r0
	add	r0,r0
	tst	r5,r7
	bf.s	.L271
	or	r1,r0
	mov	#4,r2
.L271:
	mov	r0,r12
	not	r7,r0
	mov.w	.L885,r7
	and	r5,r0
	or	r2,r12
	and	r7,r6
	or	r6,r0
	mov.w	r0,@(16,r13)
	mov.w	.L886,r1
	mov.l	.L887,r3
	mov.l	.L888,r9
	add	#-82,r14
	mov.l	r13,@-r15
	mov.w	.L1689,r13
	braf	r13
	mov.l	@r15+,r13
.L1689:
	.word .L256-.L1689
	.align 1
.L885:
	.short	-256
.L867:
	.short	26396
.L873:
	.short	26390
.L876:
	.short	16376
.L882:
	.short	-32768
.L883:
	.short	16400
.L886:
	.short	24604
.L889:
	.align 2
.L874:
	.long	_cpu
.L884:
	.long	___ashlsi3_r0
.L868:
	.long	394556
.L871:
	.long	394586
.L870:
	.long	394564
.L872:
	.long	394562
.L875:
	.long	-1654784
.L878:
	.long	-1654780
.L880:
	.long	_board
.L881:
	.long	-1654778
.L887:
	.long	394584
.L888:
	.long	394614
.L181:
	cmp/gt	r2,r14
	bf	.L1477
	mov.l	.L890,r5
	mov.l	@(44,r5),r2
	mov	r2,r0
	and	#1,r0
	mov.l	r0,@(8,r15)
	mov	r2,r0
	tst	#1,r0
	bf	.L1477
	mov.l	.L891,r0
	mov.w	.L892,r4
	add	r2,r0
	cmp/hi	r4,r0
	bf.s	.L1478
	mov	#-16,r8
.L1477:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1690,r13
	braf	r13
	mov.l	@r15+,r13
.L1690:
	.word .L1596-.L1690
.L1478:
	mov.l	.L893,r1
	mov.w	.L897,r7
	add	r2,r1
	mov.l	@(8,r15),r0
	shlr	r1
	mov.l	.L895,r11
	add	r7,r1
	add	r1,r1
	add	r11,r1
	mov.l	r0,@(4,r5)
	and	r8,r12
	mov.l	r0,@r5
	mov.w	@(4,r13),r0
	mov.w	@r1,r7
	extu.w	r0,r4
	extu.w	r7,r7
	mov.l	r1,@(16,r15)
	mov	r4,r1
	sub	r7,r1
	mov.w	@(8,r13),r0
	mov	r7,r3
	mov.l	r12,@r15
	mov	r1,r12
	extu.w	r1,r9
	xor	r4,r12
	xor	r4,r3
	extu.w	r0,r6
	and	r12,r3
	mov	r9,r0
	cmp/eq	r4,r7
	mov.w	r0,@(2,r5)
	swap.b	r3,r0
	movt	r10
	mov	#-1,r12
	tst	#128,r0
	negc	r12,r12
	swap.b	r1,r0
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r1
	cmp/hi	r4,r7
	shll2	r1
	movt	r3
	add	r1,r1
	or	r3,r1
	add	r12,r12
	or	r1,r12
	mov.l	.L896,r1
	shll2	r10
	mov.w	.L897,r3
	add	r1,r2
	shlr	r2
	add	r3,r2
	add	r2,r2
	add	r2,r11
	mov.w	@r11,r7
	mov	r6,r2
	mov.l	@r15,r0
	extu.w	r7,r7
	sub	r7,r2
	extu.w	r2,r4
	or	r12,r0
	or	r0,r10
	mov	r4,r0
	cmp/eq	r6,r7
	mov.w	r0,@(6,r5)
	mov	r10,r0
	movt	r1
	shll2	r0
	mov	#-17,r5
	shll2	r1
	shll2	r0
	and	#16,r0
	and	r5,r10
	mov.l	r1,@r15
	mov	r7,r1
	xor	r6,r1
	or	r0,r10
	swap.b	r2,r0
	xor	r6,r2
	and	r1,r2
	tst	#128,r0
	mov	#-1,r3
	swap.b	r2,r0
	negc	r3,r3
	tst	#128,r0
	mov	#-1,r12
	negc	r12,r12
	cmp/hi	r6,r7
	shll2	r3
	movt	r1
	add	r3,r3
	or	r3,r1
	add	r12,r12
	mov.l	@r15,r0
	or	r1,r12
	and	r8,r10
	or	r12,r10
	or	r10,r0
	mov.l	@(16,r15),r1
	mov	r0,r12
	mov.w	.L898,r6
	shll2	r12
	tst	r9,r9
	shll2	r12
	mov	#16,r2
	mov.w	r9,@r1
	and	r2,r12
	and	r5,r0
	mov	#-1,r1
	movt	r5
	tst	r6,r9
	or	r12,r0
	negc	r1,r12
	shll2	r12
	and	r8,r0
	add	r12,r12
	shll2	r5
	or	r0,r12
	or	r5,r12
	mov.w	r4,@r11
	tst	r4,r4
	bf.s	.L275
	and	r12,r8
	mov	#4,r0
	mov.l	r0,@(8,r15)
.L275:
	or	r3,r8
	mov.l	@(8,r15),r12
	add	#-84,r14
	mov.w	.L899,r1
	mov.l	.L900,r3
	mov.l	.L901,r9
	or	r8,r12
	mov.l	r13,@-r15
	mov.w	.L1691,r13
	braf	r13
	mov.l	@r15+,r13
.L1691:
	.word .L256-.L1691
	.align 1
.L892:
	.short	16376
.L897:
	.short	16400
.L898:
	.short	-32768
.L899:
	.short	14145
.L902:
	.align 2
.L890:
	.long	_cpu
.L891:
	.long	-1654784
.L893:
	.long	-1654780
.L895:
	.long	_board
.L896:
	.long	-1654778
.L900:
	.long	394610
.L901:
	.long	394614
.L171:
	cmp/gt	r2,r14
	bf.s	.L1479
	mov	#1,r5
	mov.l	.L918,r8
	mov.l	@(44,r8),r4
	mov	r4,r0
	tst	#1,r0
	bf.s	.L1479
	and	r4,r5
	mov.l	.L904,r10
	mov.w	.L905,r2
	add	r4,r10
	cmp/hi	r2,r10
	bt.s	.L1479
	add	#20,r2
	mov.w	@(4,r13),r0
	extu.w	r0,r6
	mov	r0,r1
	mov	r10,r0
	mov.l	.L906,r9
	shlr	r0
	add	r2,r0
	add	r0,r0
	mov.w	r1,@(r0,r9)
	tst	r6,r6
	mov.w	@(8,r13),r0
	movt	r10
	mov.l	.L907,r1
	mov	r0,r2
	extu.w	r0,r7
	mov.w	.L908,r0
	add	r4,r1
	shlr	r1
	add	r0,r1
	add	r1,r1
	mov	r1,r0
	mov.w	.L910,r1
	mov	#-16,r3
	mov.w	r2,@(r0,r9)
	tst	r1,r6
	mov	#-1,r1
	negc	r1,r2
	and	r3,r12
	shll2	r2
	add	r2,r2
	mov	r12,r0
	or	r2,r0
	shll2	r10
	or	r10,r0
	mov	r0,r2
	mov.l	r4,@(36,r8)
	mov	r13,r0
	mov.w	.L910,r4
	add	#32,r0
	mov.w	@(24,r0),r0
	tst	r7,r7
	movt	r12
	tst	r4,r7
	extu.w	r0,r6
	mov.w	r0,@(6,r8)
	negc	r1,r0
	shll2	r0
	and	r3,r2
	add	r0,r0
	shll2	r12
	or	r2,r0
	or	r12,r0
	tst	r6,r6
	bf.s	.L278
	and	r0,r3
	mov	#4,r5
.L278:
	swap.b	r6,r0
	tst	#128,r0
	mov	#-1,r12
	negc	r12,r12
	shll2	r12
	add	r12,r12
	or	r3,r12
	or	r5,r12
	mov.w	.L911,r1
	mov.l	.L912,r3
	mov.l	.L913,r9
	add	#-52,r14
	mov.l	r13,@-r15
	mov.w	.L1692,r13
	braf	r13
	mov.l	@r15+,r13
.L1692:
	.word .L256-.L1692
.L184:
	cmp/gt	r2,r14
	bt.s	.L1480
	mov	r13,r0
.L1479:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1693,r13
	braf	r13
	mov.l	@r15+,r13
.L1693:
	.word .L1596-.L1693
.L1480:
	add	#32,r0
	mov.w	@(6,r0),r0
	mov	r12,r7
	extu.w	r0,r2
	mov	r2,r6
	add	#-36,r6
	mov	r6,r3
	mov	#-16,r0
	xor	r2,r3
	and	r0,r7
	and	r2,r3
	mov	r2,r0
	cmp/eq	#36,r0
	swap.b	r3,r0
	movt	r12
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r1
	swap.b	r6,r0
	mov	#-1,r3
	tst	#128,r0
	negc	r3,r0
	mov	#35,r3
	cmp/hs	r2,r3
	shll2	r0
	movt	r3
	add	r0,r0
	add	r1,r1
	or	r3,r0
	or	r1,r0
	or	r7,r0
	shll2	r12
	or	r0,r12
	mov	r2,r0
	cmp/eq	#36,r0
	bt	.L553
	mov.l	.L914,r9
	bra	.L280
	mov	#32,r1
.L553:
	mov.l	.L915,r9
	mov	#30,r1
.L280:
	sub	r1,r14
	mov.l	.L916,r3
	mov.w	.L917,r1
	cmp/pl	r14
	mov.l	r13,@-r15
	mov.w	.L1694,r13
	braf	r13
	mov.l	@r15+,r13
.L1694:
	.word .L1598-.L1694
.L186:
	cmp/gt	r2,r14
	bf.s	.L1481
	mov	r13,r0
	mov.l	.L918,r1
	mov.l	.L919,r2
	add	#32,r0
	mov.w	@r0,r3
	mov.l	r2,@(32,r1)
	shll16	r3
	mov.l	.L920,r2
	mov.w	@(2,r0),r0
	mov.l	r2,@(36,r1)
	extu.w	r0,r0
	mov.l	.L921,r2
	or	r0,r3
	mov.l	.L922,r7
	add	r3,r2
	mov	r2,r1
	mov	r3,r4
	xor	r3,r1
	xor	r7,r4
	tst	r2,r2
	and	r1,r4
	movt	r6
	shll	r4
	movt	r1
	shll	r2
	mov.l	.L923,r2
	mov	#-16,r0
	and	r12,r0
	movt	r12
	shll2	r12
	cmp/hs	r3,r2
	movt	r2
	add	r12,r12
	add	r1,r1
	or	r2,r12
	or	r1,r12
	shll2	r6
	or	r0,r12
	cmp/eq	r7,r3
	bf.s	.L555
	or	r6,r12
	mov.l	.L924,r9
	bra	.L282
	mov	#56,r1
.L555:
	mov.l	.L925,r9
	mov	#58,r1
.L282:
	sub	r1,r14
	mov.l	.L926,r3
	mov.w	.L927,r1
	cmp/pl	r14
	mov.l	r13,@-r15
	mov.w	.L1695,r13
	braf	r13
	mov.l	@r15+,r13
.L1695:
	.word .L1598-.L1695
	.align 1
.L905:
	.short	16380
.L908:
	.short	16400
.L910:
	.short	-32768
.L911:
	.short	12845
.L917:
	.short	26368
.L927:
	.short	26138
.L928:
	.align 2
.L918:
	.long	_cpu
.L904:
	.long	-1654784
.L906:
	.long	_board
.L907:
	.long	-1654782
.L912:
	.long	394626
.L913:
	.long	394630
.L914:
	.long	394646
.L915:
	.long	394816
.L916:
	.long	394642
.L919:
	.long	396690
.L920:
	.long	1609728
.L921:
	.long	-1655216
.L922:
	.long	1655216
.L923:
	.long	1655215
.L924:
	.long	394668
.L925:
	.long	394694
.L926:
	.long	394666
.L187:
	cmp/gt	r2,r14
	bt.s	.L1482
	mov	r13,r0
.L1481:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1696,r13
	braf	r13
	mov.l	@r15+,r13
.L1696:
	.word .L1596-.L1696
.L1482:
	mov.l	.L938,r1
	mov.w	.L930,r3
	add	#32,r0
	mov.l	@(32,r1),r2
	mov	r12,r7
	mov.w	@(6,r0),r0
	add	#32,r2
	mov.l	r2,@(32,r1)
	mov.l	@(36,r1),r2
	add	r3,r2
	mov.l	r2,@(36,r1)
	extu.w	r0,r2
	mov	r2,r6
	add	#-28,r6
	mov	r6,r3
	mov	#-16,r0
	xor	r2,r3
	and	r0,r7
	and	r2,r3
	mov	r2,r0
	cmp/eq	#28,r0
	swap.b	r3,r0
	movt	r12
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r1
	swap.b	r6,r0
	mov	#-1,r3
	tst	#128,r0
	negc	r3,r0
	mov	#27,r3
	cmp/hs	r2,r3
	shll2	r0
	movt	r3
	add	r0,r0
	add	r1,r1
	or	r3,r0
	or	r1,r0
	or	r7,r0
	shll2	r12
	or	r0,r12
	mov	r2,r0
	cmp/eq	#28,r0
	bt	.L557
	mov.l	.L936,r9
	bra	.L284
	mov	#58,r1
.L557:
	mov.l	.L932,r9
	mov	#56,r1
.L284:
	sub	r1,r14
	mov.l	.L933,r3
	mov.w	.L934,r1
	cmp/pl	r14
	mov.l	r13,@-r15
	mov.w	.L1697,r13
	braf	r13
	mov.l	@r15+,r13
.L1697:
	.word .L1598-.L1697
.L182:
	mov.l	.L938,r2
	mov.l	.L936,r9
	mov.l	@(32,r2),r1
	add	#32,r1
	mov.l	r1,@(32,r2)
	mov.l	.L937,r1
	cmp/pl	r14
	mov.l	r13,@-r15
	mov.w	.L1698,r13
	braf	r13
	mov.l	@r15+,r13
.L1698:
	.word .L1598-.L1698
.L190:
	cmp/gt	r2,r14
	bf	.L1483
	mov.l	.L938,r10
	mov.l	@(44,r10),r0
	tst	#1,r0
	bf	.L1483
	mov.l	.L949,r5
	mov.w	.L940,r2
	add	r0,r5
	cmp/hi	r2,r5
	bt	.L1483
	mov.l	.L941,r4
	mov	#1,r8
	mov.w	.L954,r5
	add	r4,r0
	shlr	r0
	mov.l	.L943,r9
	add	r5,r0
	add	r0,r0
	mov.w	@(r0,r9),r2
	mov.l	@(32,r10),r5
	exts.w	r2,r0
	mov	r0,r11
	add	r5,r11
	mov	r11,r0
	tst	#1,r0
	bf.s	.L1483
	and	r11,r8
	mov.l	.L944,r5
	cmp/hi	r5,r11
	bf	.L285
	mov.l	.L949,r4
	mov.w	.L946,r5
	add	r11,r4
	cmp/hi	r5,r4
	bf	.L285
.L1483:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1699,r13
	braf	r13
	mov.l	@r15+,r13
.L1699:
	.word .L1596-.L1699
.L285:
	mov.l	.L955,r1
	mov	r2,r0
	cmp/hi	r1,r11
	bt.s	.L286
	mov.w	r0,@(2,r10)
	mov.l	.L952,r0
	jsr	@r0
	mov	r11,r4
	bra	.L287
	nop
.L286:
	mov.l	.L949,r0
	mov.w	.L954,r2
	add	r11,r0
	shlr	r0
	add	r2,r0
	add	r0,r0
	mov.w	@(r0,r9),r0
	extu.w	r0,r0
.L287:
	mov.l	.L955,r2
	mov	r11,r4
	add	#2,r4
	mov	r0,r1
	cmp/hi	r2,r4
	bt.s	.L288
	shll16	r1
	mov.l	.L952,r0
	jsr	@r0
	mov.l	r1,@(4,r15)
	bra	.L289
	mov.l	@(4,r15),r1
.L288:
	mov.l	.L953,r0
	mov.w	.L954,r4
	add	r11,r0
	shlr	r0
	add	r4,r0
	add	r0,r0
	mov.w	@(r0,r9),r0
	extu.w	r0,r0
.L289:
	mov	r0,r3
	or	r1,r3
	mov	r3,r1
	shlr16	r1
	mov	r1,r0
	tst	r3,r3
	movt	r1
	mov.w	r0,@(12,r13)
	mov	#-16,r2
	mov	r3,r0
	shll	r3
	and	r12,r2
	movt	r12
	shll2	r12
	add	r12,r12
	shll2	r1
	or	r2,r12
	or	r1,r12
	mov.l	@(44,r10),r1
	mov.l	.L955,r2
	mov	r1,r4
	add	#13,r4
	cmp/hi	r2,r4
	bt.s	.L291
	mov.w	r0,@(14,r13)
	mov.l	.L956,r0
	jsr	@r0
	nop
	bra	.L1599
	mov	#-5,r1
	.align 1
.L930:
	.short	192
.L934:
	.short	26118
.L940:
	.short	16370
.L954:
	.short	16400
.L946:
	.short	16380
.L957:
	.align 2
.L938:
	.long	_cpu
.L936:
	.long	394694
.L932:
	.long	394688
.L933:
	.long	394686
.L937:
	.long	53756
.L949:
	.long	-1654784
.L941:
	.long	-1654772
.L943:
	.long	_board
.L944:
	.long	1048572
.L955:
	.long	1048575
.L952:
	.long	_fr2.lto_priv.159
.L953:
	.long	-1654782
.L956:
	.long	_fr1.lto_priv.158
.L291:
	mov.l	.L958,r2
	mov.w	.L988,r3
	add	r2,r1
	shlr	r1
	add	r3,r1
	add	r1,r1
	mov	r1,r0
	mov.w	@(r0,r9),r1
	mov	r4,r0
	extu.w	r1,r1
	tst	#1,r0
	mov	r1,r0
	bt.s	.L292
	shlr8	r0
	extu.b	r1,r0
.L292:
	mov	#-5,r1
.L1599:
	and	r1,r12
	tst	#16,r0
	mov	#16,r1
	bf.s	.L294
	and	r0,r1
	mov	#4,r8
.L294:
	tst	r1,r1
	bf.s	.L559
	or	r8,r12
	mov.l	.L960,r9
	bra	.L295
	mov	#66,r1
.L559:
	mov.l	.L961,r9
	mov	#68,r1
.L295:
	sub	r1,r14
	mov.l	.L962,r3
	mov.w	.L963,r1
	cmp/pl	r14
	mov.l	r13,@-r15
	mov.w	.L1700,r13
	braf	r13
	mov.l	@r15+,r13
.L1700:
	.word .L1598-.L1700
.L188:
	cmp/gt	r2,r14
	bf	.L1485
	mov.w	@(16,r13),r0
	add	#-26,r14
	extu.b	r0,r0
	mov.w	r0,@(16,r13)
	mov	#-16,r0
	and	r12,r0
	mov	#4,r12
	mov.w	.L964,r1
	mov.l	.L965,r3
	mov.l	.L968,r9
	or	r0,r12
	mov.l	r13,@-r15
	mov.w	.L1701,r13
	braf	r13
	mov.l	@r15+,r13
.L1701:
	.word .L256-.L1701
.L191:
	add	#-16,r14
	mov.w	.L967,r1
	extu.b	r0,r0
	mov.l	.L968,r9
	or	r1,r0
	mov	#-16,r1
	and	r1,r12
	mov.w	.L969,r1
	mov.w	r0,@(16,r13)
	mov.l	r13,@-r15
	mov.w	.L1702,r13
	braf	r13
	mov.l	@r15+,r13
.L1702:
	.word .L256-.L1702
.L192:
	cmp/gt	r2,r14
	bf.s	.L1485
	mov	r13,r0
	add	#32,r0
	mov.w	@(4,r0),r0
	extu.w	r0,r1
	mov	r1,r2
	mov.l	.L981,r3
	shlr8	r2
	mov.w	.L971,r4
	tst	r2,r2
	mov.l	r2,@r3
	mov	#-16,r0
	movt	r3
	tst	r4,r1
	mov	#-1,r1
	and	r12,r0
	negc	r1,r12
	shll2	r12
	add	r12,r12
	shll2	r3
	or	r0,r12
	tst	r2,r2
	bt.s	.L561
	or	r3,r12
	mov.l	.L972,r9
	bra	.L297
	mov	#24,r1
.L561:
	mov.l	.L973,r9
	mov	#26,r1
.L297:
	sub	r1,r14
	mov.l	.L974,r3
	mov.w	.L975,r1
	cmp/pl	r14
	mov.l	r13,@-r15
	mov.w	.L1703,r13
	braf	r13
	mov.l	@r15+,r13
.L1703:
	.word .L1598-.L1703
.L169:
	cmp/gt	r2,r14
	bf	.L1485
	mov.l	.L981,r1
	mov.l	.L977,r2
	mov.l	.L978,r3
	mov.l	r2,@(32,r1)
	mov.l	.L979,r9
	mov.w	.L980,r1
	add	#-12,r14
	mov.l	r13,@-r15
	mov.w	.L1704,r13
	braf	r13
	mov.l	@r15+,r13
.L1704:
	.word .L256-.L1704
.L197:
	mov.l	.L981,r5
	mov.l	@(60,r5),r4
	mov	r4,r0
	tst	#1,r0
	bf	.L1485
	mov.l	.L982,r2
	mov.w	.L983,r0
	add	r4,r2
	cmp/hi	r0,r2
	bf	.L1486
.L1485:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1705,r13
	braf	r13
	mov.l	@r15+,r13
.L1705:
	.word .L1596-.L1705
.L1486:
	shlr	r2
	mov.l	.L984,r8
	mov	r2,r0
	add	r0,r0
	add	r8,r0
	mov.w	@(2,r0),r0
	tst	#1,r0
	bf	.L1487
	mov.l	.L985,r0
	add	#-16,r14
	mov.w	.L988,r1
	add	r4,r0
	mov.l	.L987,r7
	shlr	r0
	mov.w	.L988,r6
	add	r1,r0
	add	r0,r0
	mov.w	@(r0,r7),r0
	add	r6,r2
	add	r2,r2
	extu.w	r0,r1
	mov	r2,r0
	mov.w	@(r0,r7),r0
	add	#4,r4
	shll16	r0
	mov	r0,r9
	or	r1,r9
	mov.w	.L989,r1
	mov.l	r4,@(60,r5)
	mov.l	r13,@-r15
	mov.w	.L1706,r13
	braf	r13
	mov.l	@r15+,r13
.L1706:
	.word .L256-.L1706
	.align 1
.L988:
	.short	16400
.L963:
	.short	26120
.L964:
	.short	24582
.L967:
	.short	8192
.L969:
	.short	7036
.L971:
	.short	-32768
.L975:
	.short	26392
.L980:
	.short	20081
.L983:
	.short	16380
.L989:
	.short	20085
.L990:
	.align 2
.L958:
	.long	-1654771
.L960:
	.long	394712
.L961:
	.long	394720
.L962:
	.long	394710
.L965:
	.long	394718
.L968:
	.long	394726
.L981:
	.long	_cpu
.L972:
	.long	394734
.L973:
	.long	394758
.L974:
	.long	394732
.L977:
	.long	394760
.L978:
	.long	394738
.L979:
	.long	394740
.L982:
	.long	-1654784
.L984:
	.long	_board+32800
.L985:
	.long	-1654782
.L987:
	.long	_board
.L200:
	cmp/gt	r2,r14
	bf.s	.L1487
	mov	r13,r0
	add	#32,r0
	mov.w	@(12,r0),r0
	mov.w	.L991,r2
	extu.w	r0,r1
	tst	r1,r1
	movt	r3
	mov	#-16,r0
	tst	r2,r1
	mov	#-1,r2
	and	r12,r0
	negc	r2,r12
	shll2	r12
	add	r12,r12
	shll2	r3
	or	r0,r12
	tst	r1,r1
	bf.s	.L564
	or	r3,r12
	mov.l	.L992,r9
	bra	.L300
	mov	#24,r1
.L564:
	mov.l	.L993,r9
	mov	#22,r1
.L300:
	sub	r1,r14
	mov.l	.L994,r3
	mov.w	.L995,r1
	cmp/pl	r14
	mov.l	r13,@-r15
	mov.w	.L1707,r13
	braf	r13
	mov.l	@r15+,r13
.L1707:
	.word .L1598-.L1707
.L201:
	cmp/gt	r2,r14
	bt.s	.L1488
	mov	r13,r8
.L1487:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1708,r13
	braf	r13
	mov.l	@r15+,r13
.L1708:
	.word .L1596-.L1708
.L1488:
	add	#32,r8
	mov.w	@(8,r8),r0
	mov	#1,r9
	mov	r0,r4
	mov.w	@(10,r8),r0
	shll16	r4
	extu.w	r0,r0
	or	r4,r0
	tst	#1,r0
	bf.s	.L1489
	and	r0,r9
	mov.l	.L996,r2
	cmp/hi	r2,r0
	bf	.L301
	mov.l	.L1015,r5
	mov.w	.L998,r2
	add	r0,r5
	cmp/hi	r2,r5
	bt	.L1489
.L301:
	mov.l	.L1009,r10
	mov.l	.L1018,r1
	cmp/hi	r1,r0
	bt.s	.L302
	mov.l	r0,@(32,r10)
	mov	r0,r4
	mov.l	.L1019,r0
	jsr	@r0
	nop
	bra	.L303
	mov	r0,r3
.L302:
	mov.l	.L1015,r5
	mov.w	.L1016,r6
	add	r5,r0
	shlr	r0
	mov.l	.L1017,r1
	add	r6,r0
	add	r0,r0
	mov.w	@(r0,r1),r0
	extu.w	r0,r3
.L303:
	mov.l	@(32,r10),r1
	mov	r3,r0
	mov	#-16,r2
	add	#2,r1
	mov.l	r1,@(32,r10)
	tst	r3,r3
	mov.w	r0,@(12,r8)
	bf.s	.L304
	and	r12,r2
	mov	#4,r9
.L304:
	swap.b	r3,r0
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r12
	shll2	r12
	add	r12,r12
	or	r2,r12
	tst	r3,r3
	bf.s	.L566
	or	r9,r12
	mov.l	.L1005,r9
	bra	.L305
	mov	#40,r1
.L566:
	mov.l	.L1006,r9
	mov	#42,r1
.L305:
	sub	r1,r14
	mov.l	.L1007,r3
	mov.w	.L1008,r1
	cmp/pl	r14
	mov.l	r13,@-r15
	mov.w	.L1709,r13
	braf	r13
	mov.l	@r15+,r13
.L1709:
	.word .L1598-.L1709
.L195:
	cmp/gt	r2,r14
	bf	.L1489
	mov.l	.L1009,r2
	mov	#1,r8
	mov.l	@(32,r2),r9
	mov	r9,r0
	tst	#1,r0
	bf.s	.L1489
	and	r9,r8
	mov.l	.L1010,r2
	cmp/hi	r2,r9
	bf	.L306
	mov.l	.L1015,r5
	mov.w	.L1012,r2
	add	r9,r5
	cmp/hi	r2,r5
	bf	.L306
.L1489:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1710,r13
	braf	r13
	mov.l	@r15+,r13
.L1710:
	.word .L1596-.L1710
.L306:
	mov.l	.L1018,r1
	cmp/hi	r1,r9
	bt	.L307
	mov.l	.L1019,r0
	jsr	@r0
	mov	r9,r4
	bra	.L308
	nop
.L307:
	mov.l	.L1015,r0
	mov.w	.L1016,r4
	add	r9,r0
	shlr	r0
	mov.l	.L1017,r1
	add	r4,r0
	add	r0,r0
	mov.w	@(r0,r1),r0
	extu.w	r0,r0
.L308:
	mov.l	.L1018,r1
	mov	r9,r4
	add	#2,r4
	mov	r0,r10
	cmp/hi	r1,r4
	bt.s	.L309
	shll16	r10
	mov.l	.L1019,r0
	jsr	@r0
	nop
	bra	.L1600
	or	r0,r10
	.align 1
.L991:
	.short	-32768
.L995:
	.short	26112
.L998:
	.short	16382
.L1016:
	.short	16400
.L1008:
	.short	26118
.L1012:
	.short	16380
.L1020:
	.align 2
.L992:
	.long	395332
.L993:
	.long	395530
.L994:
	.long	395328
.L996:
	.long	1048574
.L1015:
	.long	-1654784
.L1009:
	.long	_cpu
.L1018:
	.long	1048575
.L1019:
	.long	_fr2.lto_priv.159
.L1017:
	.long	_board
.L1005:
	.long	395342
.L1006:
	.long	395348
.L1007:
	.long	395340
.L1010:
	.long	1048572
.L309:
	mov.l	.L1045,r0
	mov.w	.L1046,r6
	add	r9,r0
	shlr	r0
	mov.l	.L1047,r1
	add	r6,r0
	add	r0,r0
	mov.w	@(r0,r1),r0
	extu.w	r0,r0
	or	r0,r10
.L1600:
	mov	r10,r2
	mov	r13,r1
	shlr16	r2
	add	#32,r1
	mov	r2,r0
	mov.w	r0,@(8,r1)
	mov	r10,r0
	mov.w	r0,@(10,r1)
	tst	r10,r10
	mov	#-16,r1
	bf.s	.L311
	and	r12,r1
	mov	#4,r8
.L311:
	shll	r10
	movt	r12
	shll2	r12
	add	r12,r12
	mov	r12,r0
	or	r1,r0
	mov	r0,r12
	or	r8,r12
	mov.w	.L1024,r1
	mov.l	.L1025,r3
	mov.l	.L1026,r9
	add	#-34,r14
	mov.l	r13,@-r15
	mov.w	.L1711,r13
	braf	r13
	mov.l	@r15+,r13
.L1711:
	.word .L256-.L1711
.L204:
	cmp/gt	r2,r14
	bf	.L1491
	mov.l	.L1027,r8
	mov	#1,r9
	mov.l	@(32,r8),r10
	mov	r10,r0
	tst	#1,r0
	bf.s	.L1491
	and	r10,r9
	mov.l	.L1028,r2
	cmp/hi	r2,r10
	bf	.L312
	mov.l	.L1033,r5
	mov.w	.L1030,r2
	add	r10,r5
	cmp/hi	r2,r5
	bf	.L312
.L1491:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1712,r13
	braf	r13
	mov.l	@r15+,r13
.L1712:
	.word .L1596-.L1712
.L312:
	mov.l	.L1048,r1
	cmp/hi	r1,r10
	bt	.L313
	mov.l	.L1038,r0
	jsr	@r0
	mov	r10,r4
	bra	.L314
	mov	r0,r7
.L313:
	mov.l	.L1033,r0
	mov.w	.L1046,r4
	add	r10,r0
	shlr	r0
	mov.l	.L1047,r1
	add	r4,r0
	add	r0,r0
	mov.b	@(r0,r1),r0
	extu.b	r0,r7
.L314:
	mov	r13,r11
	add	#32,r11
	mov.w	@(24,r11),r0
	tst	r7,r7
	mov.w	.L1042,r2
	mov	r0,r1
	mov	#-16,r3
	and	r2,r1
	or	r7,r1
	mov	r1,r0
	mov.w	r0,@(24,r11)
	mov	r7,r0
	movt	r2
	mov	#-1,r1
	tst	#128,r0
	and	r12,r3
	negc	r1,r12
	mov.l	.L1048,r1
	mov	r10,r4
	shll2	r12
	add	#1,r4
	add	r12,r12
	shll2	r2
	or	r3,r12
	mov.l	r4,@(32,r8)
	cmp/hi	r1,r4
	bt.s	.L316
	or	r2,r12
	mov.l	.L1038,r0
	jsr	@r0
	nop
	bra	.L1601
	mov.l	@r8,r1
.L316:
	mov.l	.L1039,r1
	mov.w	.L1046,r3
	add	r10,r1
	shlr	r1
	add	r3,r1
	mov.l	.L1047,r2
	add	r1,r1
	mov	r1,r0
	mov.w	@(r0,r2),r1
	mov	r4,r0
	extu.w	r1,r1
	tst	#1,r0
	mov	r1,r0
	bt.s	.L317
	shlr8	r0
	extu.b	r1,r0
.L317:
	mov.l	@r8,r1
.L1601:
	tst	r0,r0
	mov.w	.L1042,r2
	mov	#-16,r3
	and	r12,r3
	and	r2,r1
	or	r0,r1
	movt	r2
	mov.l	r1,@r8
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r12
	mov.l	.L1048,r1
	mov	r10,r4
	shll2	r12
	add	#2,r4
	add	r12,r12
	shll2	r2
	or	r3,r12
	mov.l	r4,@(32,r8)
	cmp/hi	r1,r4
	bt.s	.L320
	or	r2,r12
	mov.l	.L1049,r0
	jsr	@r0
	nop
	bra	.L321
	nop
.L320:
	mov.l	.L1045,r0
	mov.w	.L1046,r2
	add	r10,r0
	shlr	r0
	mov.l	.L1047,r1
	add	r2,r0
	add	r0,r0
	mov.w	@(r0,r1),r0
	extu.w	r0,r0
.L321:
	mov.l	.L1048,r2
	mov	r10,r4
	add	#4,r4
	mov	r0,r1
	cmp/hi	r2,r4
	bt.s	.L322
	shll16	r1
	mov.l	.L1049,r0
	jsr	@r0
	mov.l	r1,@(4,r15)
	bra	.L323
	mov.l	@(4,r15),r1
	.align 1
.L1046:
	.short	16400
.L1024:
	.short	24808
.L1030:
	.short	16374
.L1042:
	.short	-256
.L1050:
	.align 2
.L1045:
	.long	-1654782
.L1047:
	.long	_board
.L1025:
	.long	395346
.L1026:
	.long	395324
.L1027:
	.long	_cpu
.L1028:
	.long	1048566
.L1033:
	.long	-1654784
.L1048:
	.long	1048575
.L1038:
	.long	_fr1.lto_priv.158
.L1039:
	.long	-1654783
.L1049:
	.long	_fr2.lto_priv.159
.L322:
	mov.l	.L1051,r0
	mov.w	.L1062,r4
	add	r10,r0
	shlr	r0
	mov.l	.L1063,r2
	add	r4,r0
	add	r0,r0
	mov.w	@(r0,r2),r0
	extu.w	r0,r0
.L323:
	mov	r0,r2
	or	r1,r2
	mov	r2,r1
	shlr16	r1
	mov	r1,r0
	tst	r2,r2
	mov	#-16,r1
	and	r1,r12
	mov.w	r0,@(4,r11)
	movt	r1
	mov	r2,r0
	shll	r2
	movt	r2
	shll2	r2
	add	r2,r2
	shll2	r1
	or	r2,r12
	or	r1,r12
	mov.l	.L1059,r1
	mov	r10,r4
	add	#6,r4
	mov.l	r4,@(32,r8)
	cmp/hi	r1,r4
	bt.s	.L325
	mov.w	r0,@(6,r11)
	mov.l	.L1060,r0
	jsr	@r0
	nop
	bra	.L1602
	tst	r0,r0
.L325:
	mov.l	.L1056,r0
	mov.w	.L1062,r2
	add	r10,r0
	shlr	r0
	mov.l	.L1063,r1
	add	r2,r0
	add	r0,r0
	mov.w	@(r0,r1),r0
	extu.w	r0,r0
	tst	r0,r0
.L1602:
	mov.w	r0,@(14,r11)
	swap.b	r0,r0
	mov	#-16,r1
	movt	r3
	mov	#-1,r2
	tst	#128,r0
	and	r1,r12
	negc	r2,r1
	shll2	r1
	add	r1,r1
	or	r1,r12
	mov.l	.L1059,r1
	mov	r10,r4
	add	#8,r4
	shll2	r3
	mov.l	r4,@(32,r8)
	cmp/hi	r1,r4
	bt.s	.L328
	or	r3,r12
	mov.l	.L1060,r0
	jsr	@r0
	add	#10,r10
	bra	.L1593
	mov	r0,r2
.L328:
	mov.l	.L1061,r0
	mov.w	.L1062,r4
	add	r10,r0
	shlr	r0
	mov.l	.L1063,r1
	add	r4,r0
	add	r0,r0
	mov.w	@(r0,r1),r0
	extu.w	r0,r2
	add	#10,r10
.L1593:
	mov	r10,r1
	mov	r2,r0
	shlr16	r1
	mov.w	r0,@(18,r11)
	mov	r1,r0
	mov.w	r0,@(8,r11)
	mov	r10,r0
	tst	r2,r2
	mov.w	r0,@(10,r11)
	swap.b	r2,r0
	movt	r3
	mov	#-1,r2
	tst	#128,r0
	negc	r2,r1
	mov	#-16,r7
	shll2	r1
	and	r7,r12
	add	r1,r1
	shll2	r3
	or	r12,r1
	or	r3,r1
	mov.l	r10,@(32,r8)
	tst	r10,r10
	bf.s	.L331
	and	r7,r1
	mov	#4,r9
.L331:
	shll	r10
	movt	r0
	shll2	r0
	add	r0,r0
	or	r1,r0
	mov	r0,r12
	or	r9,r12
	mov.w	.L1064,r1
	mov.l	.L1065,r3
	mov.l	.L1066,r9
	add	#-96,r14
	mov.l	r13,@-r15
	mov.w	.L1713,r13
	braf	r13
	mov.l	@r15+,r13
.L1713:
	.word .L256-.L1713
.L202:
	cmp/gt	r2,r14
	bt.s	.L1494
	mov	r12,r4
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1714,r13
	braf	r13
	mov.l	@r15+,r13
.L1714:
	.word .L1596-.L1714
.L1494:
	mov.w	@(20,r13),r0
	mov	#-1,r1
	extu.w	r0,r2
	mov	r2,r5
	add	#-16,r5
	mov	r5,r3
	xor	r2,r3
	mov	r2,r0
	and	r2,r3
	cmp/eq	#16,r0
	swap.b	r3,r0
	movt	r6
	tst	#128,r0
	negc	r1,r1
	swap.b	r5,r0
	tst	#128,r0
	mov	#-1,r3
	negc	r3,r3
	mov	#15,r5
	cmp/hs	r2,r5
	shll2	r3
	mov	#-16,r7
	movt	r12
	add	r3,r3
	or	r12,r3
	and	r7,r4
	add	r1,r1
	or	r3,r1
	mov	r4,r0
	or	r1,r0
	mov	r0,r12
	mov	r2,r0
	shll2	r6
	cmp/eq	#16,r0
	bt.s	.L333
	or	r6,r12
	mov.w	.L1067,r1
	mov.l	.L1068,r3
	mov.l	.L1073,r9
	bra	.L265
	add	#-26,r14
.L333:
	mov	r13,r0
	add	#32,r0
	mov.w	@(24,r0),r0
	mov.w	.L1070,r1
	extu.w	r0,r2
	tst	r2,r2
	movt	r3
	tst	r1,r2
	mov	#-1,r1
	mov	r12,r0
	negc	r1,r12
	shll2	r12
	and	r7,r0
	add	r12,r12
	shll2	r3
	or	r0,r12
	tst	r2,r2
	bt.s	.L335
	or	r3,r12
	mov.w	.L1071,r1
	mov.l	.L1072,r3
	mov.l	.L1073,r9
	add	#-46,r14
	mov.l	r13,@-r15
	mov.w	.L1715,r13
	braf	r13
	mov.l	@r15+,r13
.L1715:
	.word .L256-.L1715
	.align 1
.L1062:
	.short	16400
.L1064:
	.short	11080
.L1067:
	.short	26124
.L1070:
	.short	-32768
.L1071:
	.short	26118
.L1074:
	.align 2
.L1051:
	.long	-1654780
.L1063:
	.long	_board
.L1059:
	.long	1048575
.L1060:
	.long	_fr2.lto_priv.159
.L1056:
	.long	-1654778
.L1061:
	.long	-1654776
.L1065:
	.long	395366
.L1066:
	.long	395370
.L1068:
	.long	395376
.L1073:
	.long	395390
.L1072:
	.long	395382
.L335:
	mov.w	@(22,r13),r0
	mov	#-5,r3
	extu.w	r0,r1
	mov	r1,r0
	shlr8	r0
	tst	#4,r0
	bf.s	.L336
	and	r3,r12
	mov	#4,r2
.L336:
	or	#4,r0
	or	r2,r12
	mov	r0,r2
	shll8	r2
	extu.b	r1,r0
	or	r2,r0
	mov.w	r0,@(22,r13)
	mov.w	.L1075,r1
	mov.l	.L1076,r3
	mov.l	.L1082,r9
	add	#-64,r14
	mov.l	r13,@-r15
	mov.w	.L1716,r13
	braf	r13
	mov.l	@r15+,r13
.L1716:
	.word .L256-.L1716
.L205:
.L1597:
	cmp/gt	r2,r14
	bf	.L1495
	mov.l	.L1082,r1
	cmp/eq	r1,r3
	bt.s	.L337
	mov	#6,r6
	add	#50,r1
	cmp/eq	r1,r3
	bt.s	.L337
	mov	#5,r6
	add	#28,r1
	cmp/eq	r1,r3
	bt.s	.L337
	mov	#4,r6
	mov	#7,r6
.L337:
	mov	r13,r7
	add	#32,r7
	mov.w	@(6,r7),r0
	mov	#1,r4
	mov.l	.L1079,r1
	extu.w	r0,r2
	mov	r2,r5
	jsr	@r1
	mov	r6,r0
	mov	r0,r1
	shlr8	r5
	tst	r5,r1
	mov	#-5,r0
	and	r0,r12
	movt	r0
	shll2	r0
	or	r0,r12
	not	r1,r0
	and	r5,r0
	mov	r1,r6
	shll8	r0
	extu.b	r2,r1
	or	r1,r0
	mov.l	.L1082,r1
	and	r5,r6
	mov.w	r0,@(6,r7)
	cmp/eq	r1,r3
	add	#50,r1
	bt.s	.L339
	mov	r1,r9
	cmp/eq	r1,r3
	add	#28,r1
	bt.s	.L339
	mov	r1,r9
	cmp/eq	r1,r3
	bf.s	.L339
	add	#62,r9
	mov.l	.L1081,r9
.L339:
	tst	r6,r6
	bt	.L340
	mov	r3,r9
	add	#8,r9
.L340:
	mov.l	.L1082,r1
	mov	r3,r7
	cmp/eq	r1,r3
	bt.s	.L583
	add	#6,r7
	add	#106,r1
	cmp/eq	r1,r3
	bt.s	.L584
	tst	r6,r6
	mov.w	.L1083,r1
	bra	.L1603
	nop
.L583:
	mov.w	.L1084,r1
	bra	.L1603
	tst	r6,r6
.L584:
	mov.w	.L1085,r1
.L1603:
	bf.s	.L342
	mov	#28,r2
	mov	#30,r2
.L342:
	sub	r2,r14
	mov	r7,r3
	mov.l	r13,@-r15
	mov.w	.L1717,r13
	braf	r13
	mov.l	@r15+,r13
.L1717:
	.word .L256-.L1717
.L206:
	cmp/gt	r2,r14
	bt	.L1496
.L1495:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1718,r13
	braf	r13
	mov.l	@r15+,r13
.L1718:
	.word .L1596-.L1718
.L1496:
	mov	r13,r1
	add	#32,r1
	mov.w	.L1086,r2
	mov.w	@(30,r1),r0
	and	r2,r0
	or	#1,r0
	mov.w	r0,@(30,r1)
	mov.l	.L1087,r1
	mov.w	.L1088,r2
	mov.w	@(18,r1),r0
	extu.b	r0,r0
	or	r2,r0
	mov.w	r0,@(18,r1)
	mov	#58,r0
	mov.l	.L1098,r1
	mov.l	.L1090,r3
	mov.w	r0,@(22,r1)
	mov	#-16,r1
	and	r1,r12
	mov.l	.L1091,r9
	mov.w	.L1095,r1
	add	#-40,r14
	mov.l	r13,@-r15
	mov.w	.L1719,r13
	braf	r13
	mov.l	@r15+,r13
.L1719:
	.word .L256-.L1719
.L193:
	mov.l	.L1093,r1
	cmp/eq	r1,r3
	bt.s	.L343
	mov	#31,r0
	add	#84,r1
	cmp/eq	r1,r3
	bt.s	.L343
	mov	#45,r0
	add	#10,r1
	cmp/eq	r1,r3
	bt.s	.L343
	mov	#84,r0
	mov	#58,r0
.L343:
	mov.l	.L1098,r1
	mov	r3,r9
	add	#4,r9
	mov.w	r0,@(22,r1)
	mov	#-16,r1
	and	r1,r12
	mov.w	.L1095,r1
	add	#-8,r14
	mov.l	r13,@-r15
	mov.w	.L1720,r13
	braf	r13
	mov.l	@r15+,r13
.L1720:
	.word .L256-.L1720
.L207:
	cmp/gt	r2,r14
	bf	.L1497
	mov.l	.L1096,r1
	cmp/eq	r1,r3
	bt.s	.L344
	mov	#14,r1
	mov.l	.L1097,r1
	cmp/eq	r1,r3
	mov	#-1,r1
	negc	r1,r1
	add	#15,r1
.L344:
	mov.l	.L1098,r2
	mov	r3,r9
	mov.l	@(12,r15),r0
	add	#4,r9
	mov.l	r1,@r2
	mov	#-16,r1
	and	r1,r12
	mov.l	r0,@(32,r2)
	add	#2,r3
	mov.w	.L1099,r1
	add	#-8,r14
	mov.l	r13,@-r15
	mov.w	.L1721,r13
	braf	r13
	mov.l	@r15+,r13
.L1721:
	.word .L256-.L1721
	.align 1
.L1075:
	.short	2285
.L1083:
	.short	26388
.L1084:
	.short	26410
.L1085:
	.short	26394
.L1086:
	.short	-256
.L1088:
	.short	256
.L1095:
	.short	14908
.L1099:
	.short	8269
.L1100:
	.align 2
.L1076:
	.long	395384
.L1082:
	.long	395390
.L1079:
	.long	___ashlsi3_r0
.L1081:
	.long	395496
.L1087:
	.long	_board+40574
.L1098:
	.long	_cpu
.L1090:
	.long	395410
.L1091:
	.long	395414
.L1093:
	.long	395420
.L1096:
	.long	395430
.L1097:
	.long	395458
.L215:
	mov.w	.L1101,r2
	cmp/gt	r2,r14
	bt.s	.L1498
	mov	#-16,r11
.L1497:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1722,r13
	braf	r13
	mov.l	@r15+,r13
.L1722:
	.word .L1596-.L1722
.L1498:
	mov	r13,r3
	add	#32,r3
	mov.w	@(12,r3),r0
	add	#-1,r0
	mov.w	r0,@(12,r3)
	and	r12,r11
	mov.w	@(14,r3),r0
	mov	#0,r12
	mov	r0,r6
	mov.w	@(18,r3),r0
	shll8	r6
	mov	r0,r3
	mov.w	@(4,r13),r0
	shll8	r3
	mov	r0,r2
	mov.w	@(6,r13),r0
	shll16	r2
	extu.w	r0,r10
	or	r2,r10
	mov	r6,r2
	add	r10,r2
	mov	r2,r0
	shlr16	r0
	mov.w	r0,@(4,r13)
	mov	r2,r0
	mov.w	r0,@(6,r13)
	mov	r2,r4
	mov.w	@(8,r13),r0
	xor	r10,r4
	mov.l	.L1115,r1
	mov	r0,r7
	mov.w	@(10,r13),r0
	shll16	r7
	mov.l	r6,@r1
	xor	r10,r6
	mov.l	r3,@(4,r1)
	extu.w	r0,r1
	or	r1,r7
	not	r6,r6
	mov	r3,r1
	tst	r2,r2
	add	r7,r1
	and	r6,r4
	movt	r9
	mov	r1,r0
	shll	r4
	movt	r5
	mov	r1,r8
	mov.w	r0,@(10,r13)
	cmp/hs	r10,r2
	shll2	r9
	shlr16	r8
	bt.s	.L347
	add	r5,r5
	mov	#17,r12
.L347:
	shll	r2
	or	r12,r5
	movt	r12
	shll2	r12
	add	r12,r12
	or	r11,r12
	mov.w	.L1103,r2
	mov	#-17,r0
	or	r9,r12
	xor	r7,r3
	mov	r1,r4
	and	r0,r12
	not	r3,r3
	xor	r7,r4
	or	r12,r5
	mov	#-16,r0
	tst	r1,r1
	and	r8,r2
	and	r3,r4
	movt	r6
	and	r0,r5
	shll	r4
	mov	r2,r0
	movt	r12
	mov.w	r0,@(8,r13)
	cmp/hs	r7,r1
	shll2	r6
	add	r12,r12
	bt.s	.L350
	mov	#0,r0
	mov	#17,r0
.L350:
	shll	r1
	or	r0,r12
	movt	r0
	shll2	r0
	add	r0,r0
	or	r5,r0
	mov	#-17,r1
	or	r6,r0
	and	r1,r0
	or	r0,r12
	mov.w	.L1104,r1
	mov	#-16,r0
	tst	r2,r2
	and	r0,r12
	movt	r0
	shll2	r0
	add	r1,r14
	mov.w	.L1105,r1
	mov.l	.L1106,r3
	mov.l	.L1107,r9
	or	r0,r12
	mov.l	r13,@-r15
	mov.w	.L1723,r13
	braf	r13
	mov.l	@r15+,r13
.L1723:
	.word .L256-.L1723
.L220:
	cmp/gt	r2,r14
	bf.s	.L1499
	mov	#60,r9
	mov	r13,r1
	add	#32,r1
	mov.w	@(6,r1),r0
	mov.l	.L1115,r10
	and	r0,r9
	mov	r0,r1
	mov	r9,r0
	mov.w	r0,@(2,r10)
	mov	#-16,r0
	and	r0,r12
	mov	r1,r0
	tst	#60,r0
	mov.l	.L1109,r1
	movt	r0
	mov.l	.L1110,r11
	shll2	r0
	mov	r9,r4
	add	r1,r4
	mov.l	r1,@(32,r10)
	jsr	@r11
	or	r0,r12
	mov.l	.L1111,r4
	mov	r0,r8
	shll16	r8
	jsr	@r11
	add	r9,r4
	or	r0,r8
	mov.l	r8,@(32,r10)
	mov.w	.L1112,r1
	mov.l	.L1113,r3
	mov.l	.L1114,r9
	add	#-50,r14
	mov.l	r13,@-r15
	mov.w	.L1724,r13
	braf	r13
	mov.l	@r15+,r13
.L1724:
	.word .L256-.L1724
.L218:
	mov.l	.L1115,r2
	mov.l	@(32,r2),r9
	mov	r9,r0
	tst	#1,r0
	bf	.L1499
	mov.w	.L1116,r1
	add	#-8,r14
	mov.l	r13,@-r15
	mov.w	.L1725,r13
	braf	r13
	mov.l	@r15+,r13
.L1725:
	.word .L256-.L1725
	.align 1
.L1101:
	.short	144
.L1103:
	.short	511
.L1104:
	.short	-164
.L1105:
	.short	621
.L1112:
	.short	8304
.L1116:
	.short	20176
.L1117:
	.align 2
.L1115:
	.long	_cpu
.L1106:
	.long	395558
.L1107:
	.long	395564
.L1109:
	.long	395584
.L1110:
	.long	_fr2.lto_priv.159
.L1111:
	.long	395586
.L1113:
	.long	395578
.L1114:
	.long	395582
.L221:
	cmp/gt	r2,r14
	bf	.L1499
	mov	r13,r4
	add	#32,r4
	mov.w	@(22,r4),r0
	extu.w	r0,r5
	mov	r0,r10
	mov	r5,r0
	tst	#1,r0
	bt.s	.L1500
	mov	r5,r2
.L1499:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1726,r13
	braf	r13
	mov.l	@r15+,r13
.L1726:
	.word .L1596-.L1726
.L1500:
	mov.w	.L1127,r3
	add	#4,r2
	mov.l	.L1131,r8
	extu.w	r2,r9
	mov.l	.L1121,r1
	mov	r10,r0
	and	r9,r3
	mov.l	r1,@(32,r8)
	mov	#4,r1
	mov.w	r0,@(10,r8)
	mov	r3,r0
	mov.w	r0,@(22,r4)
	xor	r5,r1
	mov	r2,r4
	xor	r5,r4
	not	r1,r1
	and	r4,r1
	tst	r9,r9
	mov	#-16,r6
	swap.b	r1,r0
	movt	r7
	and	r12,r6
	tst	#128,r0
	mov	#-1,r12
	negc	r12,r12
	cmp/hi	r9,r5
	shll2	r7
	add	r12,r12
	bf.s	.L355
	mov	#0,r5
	mov	#17,r5
.L355:
	swap.b	r2,r0
	tst	#128,r0
	mov	#-1,r1
	or	r12,r5
	negc	r1,r12
	shll2	r12
	add	r12,r12
	or	r6,r12
	mov	#-17,r1
	or	r7,r12
	mov.l	.L1121,r4
	and	r1,r12
	mov.l	.L1137,r1
	or	r12,r5
	tst	r3,r3
	mov	#-16,r12
	exts.w	r10,r0
	and	r12,r5
	add	r0,r4
	movt	r12
	shll2	r12
	cmp/hi	r1,r4
	bt.s	.L357
	or	r5,r12
	mov.l	.L1138,r0
	jsr	@r0
	nop
	bra	.L1604
	exts.w	r0,r1
.L357:
	mov.l	.L1124,r2
	mov.w	.L1125,r3
	add	r2,r0
	shlr	r0
	mov.l	.L1126,r1
	add	r3,r0
	add	r0,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r0
	exts.w	r0,r1
.L1604:
	mov	r1,r3
	mov.w	@(4,r13),r0
	shll2	r3
	shll2	r3
	mov.l	r3,@r8
	mov	r0,r8
	mov.w	@(6,r13),r0
	shll16	r8
	extu.w	r0,r2
	or	r2,r8
	mov	r8,r7
	add	r3,r7
	mov	r7,r0
	shll	r1
	mov.w	r0,@(6,r13)
	movt	r0
	mov	#-32,r5
	shll2	r0
	and	r12,r5
	shll2	r0
	or	r0,r5
	mov.w	.L1127,r0
	mov	r7,r2
	xor	r8,r3
	mov	r7,r4
	shlr16	r2
	not	r3,r3
	xor	r8,r4
	tst	r7,r7
	and	r0,r2
	and	r3,r4
	movt	r6
	mov	r2,r0
	shll	r4
	movt	r12
	mov.w	r0,@(4,r13)
	cmp/hs	r8,r7
	shll2	r6
	add	r12,r12
	bt.s	.L362
	mov	#0,r0
	mov	#17,r0
.L362:
	shll	r7
	or	r0,r12
	movt	r0
	shll2	r0
	add	r0,r0
	or	r5,r0
	mov	#-17,r1
	or	r6,r0
	and	r1,r0
	or	r0,r12
	tst	r2,r2
	mov	#-16,r0
	and	r0,r12
	movt	r0
	add	#-117,r1
	shll2	r0
	add	r1,r14
	mov.w	.L1128,r1
	mov.l	.L1129,r3
	mov.l	.L1130,r9
	or	r0,r12
	mov.l	r13,@-r15
	mov.w	.L1727,r13
	braf	r13
	mov.l	@r15+,r13
.L1727:
	.word .L256-.L1727
.L222:
	cmp/gt	r2,r14
	bf	.L1501
	mov.l	.L1131,r9
	mov.w	@(10,r9),r0
	mov	r0,r2
	mov.l	@(32,r9),r0
	add	r0,r2
	mov	r2,r4
	add	#2,r4
	mov	r4,r0
	tst	#1,r0
	bf	.L1501
	mov.l	.L1132,r5
	cmp/hi	r5,r4
	bf	.L364
	mov.l	.L1133,r0
	mov.w	.L1134,r5
	add	r2,r0
	cmp/hi	r5,r0
	bt	.L1501
.L364:
	mov.l	@(44,r9),r0
	mov	#1,r8
	tst	#1,r0
	bf.s	.L1501
	and	r0,r8
	mov.l	.L1135,r5
	add	r0,r5
	mov.w	.L1136,r0
	cmp/hi	r0,r5
	bf	.L1502
.L1501:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1728,r13
	braf	r13
	mov.l	@r15+,r13
.L1728:
	.word .L1596-.L1728
.L1502:
	mov.l	.L1137,r1
	cmp/hi	r1,r4
	bt	.L365
	mov.l	.L1138,r0
	jsr	@r0
	nop
	bra	.L1605
	exts.w	r0,r1
	.align 1
.L1127:
	.short	511
.L1125:
	.short	16400
.L1128:
	.short	621
.L1134:
	.short	16382
.L1136:
	.short	16370
.L1139:
	.align 2
.L1131:
	.long	_cpu
.L1121:
	.long	391756
.L1137:
	.long	1048575
.L1138:
	.long	_fr2.lto_priv.159
.L1124:
	.long	-1263028
.L1126:
	.long	_board
.L1129:
	.long	395654
.L1130:
	.long	395660
.L1132:
	.long	1048574
.L1133:
	.long	-1654782
.L1135:
	.long	-1654784
.L365:
	mov.l	.L1140,r0
	mov.l	.L1147,r1
	add	r2,r0
	mov.w	.L1146,r2
	shlr	r0
	add	r2,r0
	add	r0,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r0
	exts.w	r0,r1
.L1605:
	mov	r1,r3
	shll2	r3
	shll2	r3
	add	r3,r3
	shll2	r3
	tst	r3,r3
	mov	#-32,r0
	and	r12,r0
	movt	r12
	shll	r1
	movt	r1
	mov	r1,r2
	shll2	r2
	shll2	r2
	add	r2,r1
	mov	r3,r2
	shll	r2
	or	r0,r1
	movt	r0
	shll2	r0
	add	r0,r0
	mov.l	@(44,r9),r2
	or	r0,r1
	shll2	r12
	or	r1,r12
	mov.l	.L1163,r1
	mov	r2,r4
	add	#12,r4
	cmp/hi	r1,r4
	bt.s	.L368
	mov.l	r3,@(4,r9)
	mov.l	.L1162,r0
	jsr	@r0
	nop
	bra	.L369
	mov	r0,r2
.L368:
	mov.l	.L1145,r0
	mov.w	.L1146,r4
	add	r2,r0
	shlr	r0
	mov.l	.L1147,r1
	add	r4,r0
	add	r0,r0
	mov.w	@(r0,r1),r2
	extu.w	r2,r2
.L369:
	mov	#-16,r0
	tst	r2,r2
	bf.s	.L370
	and	r0,r12
	mov	#4,r8
.L370:
	swap.b	r2,r0
	tst	#128,r0
	mov	#-1,r3
	negc	r3,r0
	shll2	r0
	add	r0,r0
	or	r0,r12
	tst	r2,r2
	bt.s	.L602
	or	r8,r12
	mov.l	.L1148,r9
	bra	.L371
	mov	#60,r1
.L602:
	mov.l	.L1153,r9
	mov	#62,r1
.L371:
	sub	r1,r14
	mov.l	.L1150,r3
	mov.w	.L1151,r1
	cmp/pl	r14
	mov.l	r13,@-r15
	mov.w	.L1729,r13
	braf	r13
	mov.l	@r15+,r13
.L1729:
	.word .L1598-.L1729
.L213:
	mov.l	.L1160,r7
	and	r12,r2
	mov.l	@(4,r7),r0
	add	#-10,r14
	mov.l	.L1153,r9
	mov	r0,r6
	and	#1,r0
	mov	r0,r1
	shlr	r6
	shll2	r1
	shll2	r1
	tst	r6,r6
	add	r1,r0
	movt	r12
	shll2	r12
	or	r2,r0
	or	r0,r12
	mov.l	.L1154,r1
	mov.l	r6,@(4,r7)
	mov.l	r13,@-r15
	mov.w	.L1730,r13
	braf	r13
	mov.l	@r15+,r13
.L1730:
	.word .L256-.L1730
.L226:
	cmp/gt	r2,r14
	bf	.L1503
	mov.l	.L1160,r1
	mov.w	@(8,r13),r0
	mov.l	@(4,r1),r7
	mov	r0,r5
	mov.w	@(10,r13),r0
	shll16	r5
	extu.w	r0,r1
	or	r1,r5
	mov	r7,r2
	add	r5,r2
	mov	r2,r0
	mov.w	r0,@(10,r13)
	mov	#-16,r0
	and	r0,r12
	mov.w	.L1156,r0
	mov	r2,r3
	xor	r5,r7
	mov	r2,r4
	shlr16	r3
	not	r7,r7
	xor	r5,r4
	tst	r2,r2
	and	r0,r3
	and	r7,r4
	movt	r6
	mov	r3,r0
	shll	r4
	movt	r1
	mov.w	r0,@(8,r13)
	cmp/hs	r5,r2
	shll2	r6
	add	r1,r1
	bt.s	.L375
	mov	#0,r0
	mov	#17,r0
.L375:
	shll	r2
	or	r0,r1
	movt	r0
	shll2	r0
	add	r0,r0
	or	r12,r0
	or	r6,r0
	mov	#-17,r12
	and	r12,r0
	tst	r3,r3
	or	r0,r1
	movt	r12
	mov	#-16,r0
	and	r1,r0
	shll2	r12
	or	r0,r12
	mov.w	.L1157,r1
	mov.l	.L1158,r3
	mov.l	.L1159,r9
	add	#-44,r14
	mov.l	r13,@-r15
	mov.w	.L1731,r13
	braf	r13
	mov.l	@r15+,r13
.L1731:
	.word .L256-.L1731
.L227:
	cmp/gt	r2,r14
	bf.s	.L1503
	mov	r13,r0
	add	#32,r0
	mov.w	@(22,r0),r0
	extu.w	r0,r0
	tst	#1,r0
	bt.s	.L1504
	and	#63,r0
.L1503:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1732,r13
	braf	r13
	mov.l	@r15+,r13
.L1732:
	.word .L1596-.L1732
.L1504:
	mov.l	.L1160,r8
	mov.l	.L1161,r1
	mov	r0,r4
	mov.l	.L1162,r9
	add	r1,r4
	mov.l	r1,@(32,r8)
	jsr	@r9
	mov.w	r0,@(10,r8)
	mov.l	@(32,r8),r2
	mov.w	r0,@(2,r8)
	mov.w	@(10,r8),r0
	extu.w	r0,r1
	add	r2,r1
	mov.l	.L1163,r2
	mov	r1,r4
	add	#2,r4
	cmp/hi	r2,r4
	bt	.L377
	jsr	@r9
	nop
	bra	.L378
	mov	r0,r2
	.align 1
.L1146:
	.short	16400
.L1151:
	.short	26370
.L1156:
	.short	511
.L1157:
	.short	621
.L1164:
	.align 2
.L1140:
	.long	-1654782
.L1147:
	.long	_board
.L1163:
	.long	1048575
.L1162:
	.long	_fr2.lto_priv.159
.L1145:
	.long	-1654772
.L1148:
	.long	395674
.L1153:
	.long	395676
.L1150:
	.long	395672
.L1160:
	.long	_cpu
.L1154:
	.long	57993
.L1158:
	.long	395680
.L1159:
	.long	395686
.L1161:
	.long	395948
.L377:
	mov.l	.L1165,r0
	mov.w	.L1166,r3
	add	r1,r0
	shlr	r0
	mov.l	.L1167,r1
	add	r3,r0
	add	r0,r0
	mov.w	@(r0,r1),r2
	extu.w	r2,r2
.L378:
	extu.w	r2,r10
	mov	r10,r0
	mov.w	r0,@(6,r8)
	mov	r10,r7
	mov.w	@(4,r13),r0
	extu.w	r0,r4
	mov.w	@(2,r8),r0
	mov	#-16,r8
	extu.w	r0,r1
	mov	r1,r3
	add	r4,r3
	xor	r4,r1
	mov	r3,r9
	mov.w	@(8,r13),r0
	xor	r4,r9
	not	r1,r1
	extu.w	r3,r5
	and	r9,r1
	extu.w	r0,r6
	tst	r5,r5
	swap.b	r1,r0
	and	r8,r12
	mov	#-1,r1
	movt	r8
	tst	#128,r0
	negc	r1,r1
	add	r6,r7
	cmp/hs	r4,r5
	shll2	r8
	add	r6,r2
	extu.w	r7,r7
	add	r1,r1
	bt.s	.L381
	mov	#0,r4
	mov	#17,r4
.L381:
	swap.b	r3,r0
	mov.w	.L1169,r3
	or	r1,r4
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r1
	and	r3,r5
	mov	r5,r0
	shll2	r1
	add	r1,r1
	mov.w	r0,@(4,r13)
	mov	r10,r0
	or	r1,r12
	xor	r6,r0
	mov	r2,r3
	or	r12,r8
	not	r0,r0
	mov	#-17,r12
	xor	r6,r3
	and	r12,r8
	and	r3,r0
	mov	#-16,r12
	tst	r7,r7
	swap.b	r0,r0
	or	r4,r8
	movt	r1
	and	r12,r8
	tst	#128,r0
	mov	#-1,r12
	negc	r12,r12
	cmp/hs	r6,r7
	shll2	r1
	add	r12,r12
	bt.s	.L384
	mov	#0,r0
	mov	#17,r0
.L384:
	or	r0,r12
	swap.b	r2,r0
	tst	#128,r0
	mov	#-1,r2
	negc	r2,r2
	shll2	r2
	add	r2,r2
	or	r2,r8
	or	r8,r1
	mov	#-17,r8
	and	r8,r1
	or	r1,r12
	mov.w	.L1169,r1
	mov	r7,r0
	mov.l	.L1170,r3
	and	r1,r0
	tst	r1,r7
	mov.w	r0,@(8,r13)
	mov	#-16,r0
	mov.w	.L1171,r1
	and	r0,r12
	movt	r0
	shll2	r0
	add	r1,r14
	mov.w	.L1172,r1
	mov.l	.L1173,r9
	or	r0,r12
	mov.l	r13,@-r15
	mov.w	.L1733,r13
	braf	r13
	mov.l	@r15+,r13
.L1733:
	.word .L256-.L1733
	.align 1
.L1166:
	.short	16400
.L1169:
	.short	511
.L1171:
	.short	-132
.L1172:
	.short	621
.L1174:
	.align 2
.L1165:
	.long	-1654782
.L1167:
	.long	_board
.L1170:
	.long	395870
.L1173:
	.long	395876
.L228:
	mov.w	.L1175,r2
	cmp/gt	r2,r14
	bt	.L1506
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1734,r13
	braf	r13
	mov.l	@r15+,r13
.L1734:
	.word .L1596-.L1734
.L1506:
	mov.l	.L1176,r1
	mov	#-16,r6
	mov.l	.L1177,r8
	and	r12,r6
	mov.w	.L1178,r3
	mov	#0,r12
	mov.l	r1,@(32,r8)
	mov	r13,r1
	add	#32,r1
	mov.w	@(22,r1),r0
	extu.w	r0,r10
	mov	r10,r5
	add	#4,r5
	extu.w	r5,r4
	and	r4,r3
	mov	r3,r0
	mov.w	r0,@(22,r1)
	mov	#4,r1
	xor	r10,r1
	mov	r5,r2
	xor	r10,r2
	not	r1,r1
	and	r2,r1
	tst	r4,r4
	swap.b	r1,r0
	movt	r7
	mov	#-1,r2
	tst	#128,r0
	negc	r2,r2
	cmp/hs	r10,r4
	shll2	r7
	bt.s	.L389
	add	r2,r2
	mov	#17,r12
.L389:
	swap.b	r5,r0
	tst	#128,r0
	mov	#-1,r1
	mov.w	.L1179,r4
	or	r12,r2
	negc	r1,r12
	shll2	r12
	mov	r10,r0
	and	r4,r0
	add	r12,r12
	mov.l	.L1180,r4
	or	r6,r12
	or	r7,r12
	mov	#-17,r1
	tst	r3,r3
	and	r1,r12
	add	r0,r4
	mov.w	r0,@(10,r8)
	or	r2,r12
	mov.l	.L1181,r0
	movt	r2
	mov	#-16,r9
	shll2	r2
	and	r9,r12
	jsr	@r0
	or	r2,r12
	exts.w	r0,r2
	mov	r2,r1
	shll8	r1
	tst	r1,r1
	mov	#-32,r0
	movt	r5
	shll	r2
	movt	r3
	and	r0,r12
	mov.w	@(8,r13),r0
	mov	r3,r2
	mov	r0,r7
	shll2	r2
	mov.w	@(10,r13),r0
	shll2	r2
	shll16	r7
	extu.w	r0,r6
	add	r3,r2
	mov	r1,r3
	or	r7,r6
	shll	r3
	or	r12,r2
	mov	r6,r7
	movt	r12
	add	r1,r7
	shll2	r12
	add	r12,r12
	mov	r7,r4
	shll2	r5
	shlr16	r4
	mov	r7,r0
	or	r12,r2
	or	r5,r2
	mov.l	r1,@r8
	xor	r6,r1
	mov.w	r0,@(10,r13)
	mov	r4,r0
	mov.w	.L1182,r5
	mov	r7,r4
	not	r1,r1
	xor	r6,r4
	tst	r7,r7
	and	r1,r4
	movt	r3
	and	r5,r0
	shll	r4
	movt	r12
	mov.w	r0,@(8,r13)
	cmp/hs	r6,r7
	and	r9,r2
	shll2	r3
	add	r12,r12
	bt.s	.L394
	mov	#0,r1
	mov	#17,r1
.L394:
	shll	r7
	or	r1,r12
	movt	r1
	shll2	r1
	add	r1,r1
	or	r1,r2
	or	r3,r2
	mov	#-17,r1
	and	r1,r2
	tst	r0,r0
	mov.w	.L1183,r1
	or	r2,r12
	movt	r0
	mov	#-16,r2
	and	r2,r12
	shll2	r0
	add	r1,r14
	mov.w	.L1184,r1
	mov.l	.L1185,r3
	mov.l	.L1186,r9
	or	r0,r12
	mov.l	r13,@-r15
	mov.w	.L1735,r13
	braf	r13
	mov.l	@r15+,r13
.L1735:
	.word .L256-.L1735
	.align 1
.L1175:
	.short	130
.L1178:
	.short	1023
.L1179:
	.short	508
.L1182:
	.short	511
.L1183:
	.short	-150
.L1184:
	.short	621
.L1187:
	.align 2
.L1176:
	.long	391756
.L1177:
	.long	_cpu
.L1180:
	.long	391758
.L1181:
	.long	_fr2.lto_priv.159
.L1185:
	.long	395910
.L1186:
	.long	395916
.L223:
	cmp/gt	r2,r14
	bf	.L1507
	mov.l	.L1200,r2
	mov	#1,r5
	mov.l	@(44,r2),r4
	mov	r4,r0
	tst	#1,r0
	bf.s	.L1507
	and	r4,r5
	mov.l	.L1189,r8
	mov.w	.L1190,r0
	add	r4,r8
	cmp/hi	r0,r8
	bf	.L1509
.L1507:
	tst	r7,r7
	mov.l	r13,@-r15
	mov.w	.L1736,r13
	braf	r13
	mov.l	@r15+,r13
.L1736:
	.word .L1596-.L1736
.L1509:
	mov.l	.L1191,r0
	mov.w	.L1192,r1
	add	r4,r0
	shlr	r0
	add	r1,r0
	mov.l	.L1193,r1
	add	r0,r0
	mov.w	@(r0,r1),r1
	mov	r4,r0
	extu.w	r1,r1
	mov	r1,r3
	tst	#1,r0
	bf.s	.L397
	shlr8	r3
	extu.b	r1,r3
.L397:
	mov	r3,r0
	tst	#16,r0
	mov	#-5,r7
	and	r12,r7
	movt	r12
	shll2	r12
	mov	r7,r0
	bt.s	.L1531
	or	r12,r0
	mov.w	.L1737,r4
	braf	r4
	mov.l	@r2,r4
.L1737:
	.word .L399-.L1737
.L1531:
	mov	#26,r7
.L400:
	mov	r13,r1
	add	#32,r1
	mov	#-5,r12
	and	r0,r12
	mov.w	@(22,r1),r0
	mov	#-1,r1
	swap.b	r0,r0
	tst	#2,r0
	negc	r1,r1
	mov	r1,r8
	add	r8,r8
	tst	r8,r8
	bf	.L1610
	mov	#4,r5
.L1610:
	bt.s	.L402
	or	r5,r12
	add	#26,r7
	mov.w	.L1194,r1
	mov.l	.L1195,r3
	mov.l	.L1199,r9
	sub	r7,r14
	mov.l	r13,@-r15
	mov.w	.L1738,r13
	braf	r13
	mov.l	@r15+,r13
.L1738:
	.word .L256-.L1738
.L402:
	mov.l	@r2,r4
	mov	#-16,r1
	mov	r12,r0
	neg	r4,r6
	mov.l	r6,@r2
	tst	r6,r6
	bf.s	.L403
	and	r1,r0
	mov	#4,r8
.L403:
	mov	r6,r1
	shll	r1
	movt	r1
	mov	#-1,r3
	tst	r4,r4
	negc	r3,r2
	shll2	r1
	and	r6,r4
	add	r1,r1
	shll	r4
	or	r1,r2
	movt	r1
	add	r1,r1
	or	r2,r1
	or	r0,r1
	or	r8,r1
	mov	r1,r0
	shll2	r0
	shll2	r0
	mov	#-17,r12
	and	#16,r0
	and	r12,r1
	add	#30,r7
	mov	r0,r12
	or	r1,r12
	mov.w	.L1197,r1
	mov.l	.L1198,r3
	mov.l	.L1199,r9
	bra	.L256
	sub	r7,r14
.L230:
	cmp/gt	r2,r14
	bf	.L1510
	mov.l	.L1200,r1
	mov.w	@(4,r13),r0
	mov.l	@r1,r7
	mov	r0,r5
	mov.w	@(6,r13),r0
	shll16	r5
	extu.w	r0,r1
	or	r1,r5
	mov	r7,r2
	add	r5,r2
	mov	r2,r0
	mov.w	r0,@(6,r13)
	mov	#-16,r0
	and	r0,r12
	mov.w	.L1201,r0
	mov	r2,r3
	xor	r5,r7
	mov	r2,r4
	shlr16	r3
	not	r7,r7
	xor	r5,r4
	tst	r2,r2
	and	r0,r3
	and	r7,r4
	movt	r6
	mov	r3,r0
	shll	r4
	movt	r1
	mov.w	r0,@(4,r13)
	cmp/hs	r5,r2
	shll2	r6
	add	r1,r1
	bt.s	.L406
	mov	#0,r0
	mov	#17,r0
.L406:
	shll	r2
	or	r0,r1
	movt	r0
	shll2	r0
	add	r0,r0
	or	r12,r0
	or	r6,r0
	mov	#-17,r12
	and	r12,r0
	tst	r3,r3
	or	r0,r1
	movt	r12
	mov	#-16,r0
	and	r1,r0
	shll2	r12
	or	r0,r12
	mov.w	.L1202,r1
	mov.l	.L1203,r3
	mov.l	.L1204,r9
	bra	.L256
	add	#-44,r14
	.align 1
.L1190:
	.short	16370
.L1192:
	.short	16400
.L1194:
	.short	26114
.L1197:
	.short	17536
.L1201:
	.short	511
.L1202:
	.short	621
.L1205:
	.align 2
.L1200:
	.long	_cpu
.L1189:
	.long	-1654784
.L1191:
	.long	-1654771
.L1193:
	.long	_board
.L1195:
	.long	395932
.L1199:
	.long	395936
.L1198:
	.long	395934
.L1203:
	.long	395940
.L1204:
	.long	395946
.L231:
	mov.w	.L1206,r2
	cmp/gt	r2,r14
	bf	.L1510
	mov	r13,r5
	add	#32,r5
	mov.w	@(22,r5),r0
	extu.w	r0,r2
	mov	r2,r0
	tst	#1,r0
	bt.s	.L1511
	mov	r2,r4
.L1510:
	bra	.L1596
	tst	r7,r7
.L1511:
	mov.w	.L1217,r3
	add	#4,r4
	mov.l	.L1223,r8
	mov	#31,r11
	mov.l	.L1211,r1
	extu.w	r4,r10
	and	r2,r11
	mov	r11,r0
	and	r10,r3
	mov.l	r1,@(32,r8)
	mov	#4,r1
	mov.w	r0,@(10,r8)
	mov	r3,r0
	mov.w	r0,@(22,r5)
	xor	r2,r1
	mov	r4,r5
	not	r1,r1
	xor	r2,r5
	and	r5,r1
	tst	r10,r10
	swap.b	r1,r0
	movt	r7
	mov	#-1,r9
	tst	#128,r0
	negc	r9,r9
	mov	#-16,r6
	cmp/hi	r10,r2
	and	r12,r6
	shll2	r7
	add	r9,r9
	bf.s	.L410
	mov	#0,r12
	mov	#17,r12
.L410:
	swap.b	r4,r0
	tst	#128,r0
	mov	#-1,r1
	or	r12,r9
	negc	r1,r12
	shll2	r12
	add	r12,r12
	or	r6,r12
	or	r7,r12
	mov	#-17,r1
	and	r1,r12
	tst	r3,r3
	mov.l	.L1210,r10
	movt	r1
	mov.l	.L1211,r4
	or	r12,r9
	mov	#-16,r12
	shll2	r1
	and	r12,r9
	or	r1,r9
	jsr	@r10
	add	r11,r4
	mov.l	@(32,r8),r2
	mov.w	r0,@(2,r8)
	mov.w	@(10,r8),r0
	extu.w	r0,r1
	add	r2,r1
	mov.l	.L1212,r2
	mov	r1,r4
	add	#2,r4
	cmp/hi	r2,r4
	bt	.L412
	jsr	@r10
	nop
	bra	.L413
	mov	r0,r1
.L412:
	mov.l	.L1213,r0
	mov.w	.L1214,r3
	add	r1,r0
	shlr	r0
	mov.l	.L1215,r1
	add	r3,r0
	add	r0,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L413:
	extu.w	r1,r11
	mov	r11,r0
	mov.w	r0,@(6,r8)
	mov	#-16,r4
	mov.w	@(4,r13),r0
	and	r4,r9
	extu.w	r0,r5
	mov.w	@(2,r8),r0
	mov	#-1,r12
	extu.w	r0,r8
	mov	r8,r2
	add	r5,r2
	xor	r5,r8
	mov	r2,r10
	mov.w	@(8,r13),r0
	xor	r5,r10
	not	r8,r8
	extu.w	r2,r6
	and	r10,r8
	extu.w	r0,r7
	tst	r6,r6
	swap.b	r8,r0
	movt	r4
	tst	#128,r0
	negc	r12,r12
	mov	r11,r3
	add	r7,r3
	cmp/hs	r5,r6
	shll2	r4
	add	r7,r1
	extu.w	r3,r3
	add	r12,r12
	bt.s	.L416
	mov	#0,r5
	mov	#17,r5
.L416:
	or	r5,r12
	mov.w	.L1217,r5
	swap.b	r2,r0
	tst	#128,r0
	mov	#-1,r2
	negc	r2,r2
	and	r5,r6
	mov	r6,r0
	shll2	r2
	add	r2,r2
	mov.w	r0,@(4,r13)
	mov	r11,r0
	or	r2,r9
	xor	r7,r0
	mov	r1,r6
	or	r9,r4
	not	r0,r0
	mov	#-17,r9
	xor	r7,r6
	and	r9,r4
	and	r6,r0
	or	r12,r4
	tst	r3,r3
	mov	#-16,r12
	swap.b	r0,r0
	movt	r2
	and	r12,r4
	tst	#128,r0
	mov	#-1,r12
	negc	r12,r12
	cmp/hs	r7,r3
	shll2	r2
	add	r12,r12
	bt.s	.L419
	mov	#0,r0
	mov	#17,r0
.L419:
	or	r0,r12
	swap.b	r1,r0
	tst	#128,r0
	mov	#-1,r9
	negc	r9,r9
	shll2	r9
	mov.w	.L1217,r1
	add	r9,r9
	or	r9,r4
	or	r4,r2
	mov	r3,r0
	mov	#-17,r4
	and	r1,r0
	and	r4,r2
	tst	r1,r3
	or	r2,r12
	mov.w	.L1218,r1
	mov.w	r0,@(8,r13)
	mov	#-16,r0
	and	r0,r12
	movt	r0
	shll2	r0
	add	r1,r14
	mov.w	.L1219,r1
	mov.l	.L1220,r3
	mov.l	.L1221,r9
	bra	.L256
	or	r0,r12
.L232:
	cmp/gt	r2,r14
	bf	.L1512
	mov.l	.L1222,r2
	mov	#63,r1
	mov.l	.L1223,r3
	mov.w	@(10,r2),r0
	and	r0,r1
	mov	r0,r2
	mov	r1,r0
	mov.w	r0,@(2,r3)
	mov	#-16,r0
	and	r0,r12
	mov	r2,r0
	tst	#63,r0
	movt	r0
	shll2	r0
	tst	r1,r1
	bt.s	.L626
	or	r0,r12
	mov.l	.L1224,r9
	bra	.L423
	mov	#30,r1
	.align 1
.L1206:
	.short	148
.L1217:
	.short	511
.L1214:
	.short	16400
.L1218:
	.short	-168
.L1219:
	.short	621
.L1225:
	.align 2
.L1223:
	.long	_cpu
.L1211:
	.long	396168
.L1210:
	.long	_fr2.lto_priv.159
.L1212:
	.long	1048575
.L1213:
	.long	-1654782
.L1215:
	.long	_board
.L1220:
	.long	396126
.L1221:
	.long	396132
.L1222:
	.long	_board+40510
.L1224:
	.long	396166
.L626:
	mov.l	.L1226,r9
	mov	#28,r1
.L423:
	sub	r1,r14
	mov.l	.L1227,r3
	mov.w	.L1228,r1
	bra	.L1598
	cmp/pl	r14
.L211:
	cmp/gt	r2,r14
	bf.s	.L1512
	mov	#39,r0
	mov.l	.L1244,r3
	mov.l	.L1230,r2
	mov	#127,r1
	mov.w	r0,@(22,r3)
	mov	#-16,r7
	mov.w	@(10,r2),r0
	and	r7,r12
	and	r0,r1
	mov	r0,r2
	mov	r1,r0
	mov.w	r0,@(2,r3)
	mov	r2,r0
	tst	#127,r0
	movt	r2
	shll2	r2
	tst	r1,r1
	bt.s	.L425
	or	r2,r12
	mov.w	.L1231,r1
	mov.l	.L1232,r3
	mov.l	.L1236,r9
	bra	.L256
	add	#-38,r14
.L425:
	mov	#41,r0
	mov.w	r0,@(22,r3)
	and	r7,r12
	mov.w	.L1234,r1
	mov.l	.L1235,r3
	mov.l	.L1236,r9
	bra	.L256
	add	#-44,r14
.L238:
	cmp/gt	r2,r14
	bt.s	.L1513
	mov	r13,r2
.L1512:
	bra	.L1596
	tst	r7,r7
.L1513:
	add	#32,r2
	mov.w	@(22,r2),r0
	mov	#-16,r6
	mov.l	.L1244,r3
	extu.w	r0,r4
	mov	r4,r5
	mov.w	r0,@(10,r3)
	add	#4,r5
	mov.w	.L1238,r0
	extu.w	r5,r8
	mov.l	.L1239,r1
	and	r8,r0
	mov.w	r0,@(22,r2)
	mov	r4,r0
	xor	#4,r0
	not	r0,r2
	mov	r5,r0
	xor	r4,r0
	and	r0,r2
	tst	r8,r8
	swap.b	r2,r0
	movt	r7
	mov.l	r1,@(32,r3)
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r1
	cmp/hs	r4,r8
	and	r12,r6
	shll2	r7
	add	r1,r1
	bt.s	.L428
	mov	#0,r12
	mov	#17,r12
.L428:
	swap.b	r5,r0
	mov	#-1,r2
	tst	#128,r0
	or	r12,r1
	negc	r2,r12
	shll2	r12
	add	r12,r12
	or	r6,r12
	or	r7,r12
	mov	#-17,r0
	and	r0,r12
	mov.l	.L1240,r0
	or	r1,r12
	mov	#-16,r1
	mov.w	@(26,r0),r0
	and	r1,r12
	extu.b	r0,r7
	neg	r7,r0
	add	#12,r0
	extu.b	r0,r5
	mov	r5,r1
	and	r7,r1
	mov	r1,r0
	tst	#128,r0
	negc	r2,r1
	mov	r5,r0
	tst	#128,r0
	negc	r2,r2
	mov	#12,r6
	cmp/hi	r6,r7
	shll2	r2
	movt	r7
	add	r2,r2
	or	r7,r2
	mov	r5,r7
	shll2	r7
	add	r1,r1
	add	r7,r7
	extu.b	r7,r7
	or	r2,r1
	or	r12,r1
	tst	r7,r7
	mov	#-32,r12
	and	r12,r1
	mov	#-1,r2
	movt	r12
	tst	#32,r0
	mov.l	r5,@(12,r3)
	mov	r7,r0
	mov.l	r7,@(4,r3)
	negc	r2,r3
	mov	r3,r2
	shll2	r2
	shll2	r2
	add	r3,r2
	tst	#128,r0
	mov	#-1,r3
	negc	r3,r0
	shll2	r0
	add	r0,r0
	or	r2,r0
	or	r1,r0
	shll2	r12
	or	r0,r12
	mov.l	.L1241,r1
	mov.l	.L1242,r3
	mov.l	.L1243,r9
	bra	.L256
	add	#-92,r14
.L239:
	cmp/gt	r2,r14
	bf	.L1514
	mov.l	.L1244,r8
	mov	#1,r9
	mov.l	@(32,r8),r2
	mov.w	@(10,r8),r0
	add	r0,r2
	mov	r2,r4
	add	#2,r4
	mov	r4,r0
	tst	#1,r0
	bf.s	.L1514
	and	r4,r9
	mov.l	.L1245,r5
	cmp/hi	r5,r4
	bf	.L432
	mov.l	.L1246,r0
	mov.w	.L1247,r5
	add	r2,r0
	cmp/hi	r5,r0
	bf	.L432
.L1514:
	bra	.L1596
	tst	r7,r7
.L432:
	mov.l	.L1248,r1
	cmp/hi	r1,r4
	bt	.L433
	mov.l	.L1249,r0
	jsr	@r0
	nop
	bra	.L434
	mov	r0,r2
	.align 1
.L1228:
	.short	26136
.L1231:
	.short	26116
.L1234:
	.short	14908
.L1238:
	.short	511
.L1247:
	.short	16382
.L1250:
	.align 2
.L1226:
	.long	396142
.L1227:
	.long	396140
.L1244:
	.long	_cpu
.L1230:
	.long	_board+40510
.L1232:
	.long	396154
.L1236:
	.long	396160
.L1235:
	.long	396156
.L1239:
	.long	391756
.L1240:
	.long	_board+40542
.L1241:
	.long	59145
.L1242:
	.long	396228
.L1243:
	.long	396230
.L1245:
	.long	1048574
.L1246:
	.long	-1654782
.L1248:
	.long	1048575
.L1249:
	.long	_fr2.lto_priv.159
.L433:
	mov.l	.L1251,r0
	mov.w	.L1252,r7
	add	r2,r0
	shlr	r0
	mov.l	.L1253,r1
	add	r7,r0
	add	r0,r0
	mov.w	@(r0,r1),r0
	extu.w	r0,r2
.L434:
	tst	r2,r2
	swap.b	r2,r0
	movt	r5
	mov	#-1,r7
	tst	#128,r0
	negc	r7,r1
	mov	#-16,r6
	shll2	r1
	and	r6,r12
	add	r1,r1
	shll2	r5
	or	r1,r12
	tst	#128,r0
	extu.w	r2,r3
	or	r5,r12
	bt.s	.L436
	mov	#24,r7
	mov.w	@(6,r8),r0
	mov	#-1,r1
	extu.w	r0,r7
	mov.w	.L1254,r10
	neg	r0,r0
	extu.w	r0,r0
	tst	r0,r0
	movt	r5
	tst	r10,r0
	negc	r1,r1
	tst	r7,r7
	mov.w	r0,@(6,r8)
	mov	#-1,r2
	and	r7,r0
	negc	r2,r2
	swap.b	r0,r0
	shll2	r1
	tst	#128,r0
	add	r1,r1
	mov	#-1,r7
	or	r2,r1
	negc	r7,r7
	add	r7,r7
	mov	r1,r2
	mov	r12,r1
	or	r7,r2
	and	r6,r1
	shll2	r5
	or	r2,r1
	or	r5,r1
	mov	r1,r0
	shll2	r0
	shll2	r0
	mov	#-17,r12
	and	#16,r0
	and	r12,r1
	mov	r0,r12
	or	r1,r12
	mov	#26,r7
.L436:
	mov.w	@(6,r8),r0
	mov	#-32,r1
	extu.w	r0,r2
	add	r3,r2
	mov	#-16,r0
	extu.w	r2,r2
	and	r0,r12
	exts.w	r2,r0
	mov	r0,r6
	shll2	r6
	shll2	r6
	add	r6,r6
	shll2	r6
	tst	r6,r6
	bf.s	.L441
	and	r1,r12
	mov	#4,r9
.L441:
	shll	r0
	movt	r1
	mov	r1,r0
	shll2	r0
	shll2	r0
	add	r1,r0
	mov	r6,r1
	shll	r1
	movt	r1
	shll2	r1
	add	r1,r1
	or	r1,r0
	or	r0,r12
	add	#30,r7
	or	r9,r12
	mov.l	r6,@r8
	mov.l	.L1255,r1
	mov.l	.L1256,r3
	mov.l	.L1257,r9
	bra	.L256
	sub	r7,r14
	.align 1
.L1252:
	.short	16400
.L1254:
	.short	-32768
.L1258:
	.align 2
.L1251:
	.long	-1654782
.L1253:
	.long	_board
.L1255:
	.long	61320
.L1256:
	.long	396242
.L1257:
	.long	396244
.L235:
	cmp/gt	r2,r14
	bt.s	.L1517
	mov	#-32,r4
	bra	.L1596
	tst	r7,r7
.L1517:
	mov.l	.L1265,r2
	mov.w	@(4,r13),r0
	and	r12,r4
	mov.l	@r2,r1
	mov	r0,r7
	mov.w	@(6,r13),r0
	mov	r1,r3
	add	r3,r3
	tst	r3,r3
	mov.l	r1,@(4,r2)
	movt	r6
	mov.l	r3,@r2
	mov	r3,r2
	shll	r2
	mov	r1,r8
	movt	r2
	shll	r8
	movt	r8
	mov	r8,r12
	shll16	r7
	extu.w	r0,r5
	shll2	r12
	or	r7,r5
	shll2	r2
	shll2	r12
	mov	r5,r0
	add	r2,r2
	add	r8,r12
	sub	r3,r0
	or	r2,r12
	or	r4,r12
	mov	r5,r9
	mov	r0,r4
	xor	r3,r9
	xor	r5,r4
	tst	r0,r0
	shll2	r6
	and	r9,r4
	or	r6,r12
	movt	r8
	shll	r4
	mov	r0,r7
	mov	r12,r6
	mov.w	r0,@(6,r13)
	movt	r12
	shll	r0
	movt	r4
	shll2	r4
	cmp/hi	r5,r3
	add	r4,r4
	movt	r3
	or	r4,r3
	add	r12,r12
	mov	#-16,r2
	or	r3,r12
	mov.w	.L1260,r3
	shlr16	r7
	and	r2,r6
	shll2	r8
	or	r6,r12
	mov	r7,r0
	or	r8,r12
	and	r3,r0
	mov.w	r0,@(4,r13)
	mov	r12,r0
	shll2	r0
	mov	#-17,r6
	shll2	r0
	and	#16,r0
	and	r6,r12
	or	r0,r12
	mov.w	@(8,r13),r0
	tst	r3,r7
	mov	r0,r4
	mov.w	@(10,r13),r0
	shll16	r4
	extu.w	r0,r7
	or	r4,r7
	mov	r1,r8
	add	r7,r8
	movt	r6
	xor	r7,r1
	mov	r8,r5
	mov	r8,r4
	and	r2,r12
	not	r1,r1
	xor	r7,r4
	shll2	r6
	shlr16	r5
	mov	r8,r0
	or	r6,r12
	tst	r8,r8
	and	r1,r4
	and	r5,r3
	mov.w	r0,@(10,r13)
	and	r12,r2
	mov	r3,r0
	movt	r12
	shll	r4
	movt	r1
	mov.w	r0,@(8,r13)
	cmp/hs	r7,r8
	shll2	r12
	add	r1,r1
	bt.s	.L447
	mov	#0,r7
	mov	#17,r7
.L447:
	shll	r8
	movt	r0
	shll2	r0
	add	r0,r0
	or	r2,r0
	or	r12,r0
	mov	#-17,r2
	and	r2,r0
	tst	r3,r3
	or	r7,r1
	or	r0,r1
	movt	r12
	mov	#-16,r0
	and	r1,r0
	shll2	r12
	or	r0,r12
	mov.w	.L1261,r1
	mov.l	.L1262,r3
	mov.l	.L1263,r9
	bra	.L256
	add	#-102,r14
.L242:
	cmp/gt	r2,r14
	bf	.L1518
	mov.l	.L1264,r2
	mov.w	@(30,r2),r0
	tst	#1,r0
	bf.s	.L1518
	mov	r0,r10
	mov.l	.L1265,r8
	mov	#-32,r3
	mov.l	.L1267,r1
	and	r12,r3
	mov.w	r0,@(2,r8)
	exts.w	r10,r10
	mov.l	r1,@(32,r8)
	mov.l	@(12,r8),r1
	mov.l	.L1267,r4
	swap.w	r1,r1
	mov	r1,r7
	shlr2	r7
	tst	r7,r7
	mov	r1,r0
	movt	r2
	mov	#-1,r1
	tst	#2,r0
	negc	r1,r1
	mov	r1,r12
	shll2	r12
	shll2	r12
	add	r1,r12
	mov.l	.L1274,r1
	add	r10,r4
	shll2	r2
	or	r3,r12
	mov.l	r7,@(12,r8)
	cmp/hi	r1,r4
	bt.s	.L450
	or	r2,r12
	mov.l	.L1275,r0
	jsr	@r0
	nop
	bra	.L451
	nop
.L450:
	mov.l	.L1270,r0
	mov.w	.L1277,r3
	add	r10,r0
	shlr	r0
	mov.l	.L1278,r1
	add	r3,r0
	add	r0,r0
	mov.w	@(r0,r1),r0
	extu.w	r0,r0
.L451:
	mov.l	.L1273,r4
	mov	r0,r9
	mov.l	.L1274,r1
	add	r10,r4
	cmp/hi	r1,r4
	bt.s	.L452
	shll16	r9
	mov.l	.L1275,r0
	jsr	@r0
	nop
	bra	.L1606
	mov	r9,r1
.L452:
	mov.l	.L1276,r0
	mov.w	.L1277,r7
	add	r10,r0
	shlr	r0
	mov.l	.L1278,r1
	add	r7,r0
	add	r0,r0
	mov.w	@(r0,r1),r2
	extu.w	r2,r0
	mov	r9,r1
.L1606:
	or	r0,r1
	tst	r1,r1
	movt	r0
	mov.l	r1,@(4,r8)
	mov	#-16,r2
	shll	r1
	and	r12,r2
	movt	r12
	shll2	r12
	add	r12,r12
	shll2	r0
	or	r2,r12
	or	r0,r12
	mov.w	.L1279,r1
	mov.l	.L1280,r3
	mov.l	.L1281,r9
	bra	.L256
	add	#-54,r14
.L240:
	cmp/gt	r2,r14
	bt.s	.L1519
	mov	r12,r0
.L1518:
	bra	.L1596
	tst	r7,r7
.L1519:
	mov	#4,r7
	tst	#4,r0
	bt.s	.L455
	and	r12,r7
	mov.w	.L1282,r1
	mov.l	.L1283,r9
	mov.w	.L1739,r6
	braf	r6
	add	#-10,r14
.L1739:
	.word .L265-.L1739
	.align 1
.L1260:
	.short	511
.L1261:
	.short	621
.L1277:
	.short	16400
.L1279:
	.short	8752
.L1282:
	.short	26374
.L1284:
	.align 2
.L1265:
	.long	_cpu
.L1262:
	.long	396262
.L1263:
	.long	396268
.L1264:
	.long	_board+40542
.L1267:
	.long	374390
.L1274:
	.long	1048575
.L1275:
	.long	_fr2.lto_priv.159
.L1270:
	.long	-1280394
.L1278:
	.long	_board
.L1273:
	.long	374392
.L1276:
	.long	-1280392
.L1280:
	.long	396280
.L1281:
	.long	396284
.L1283:
	.long	396292
.L455:
	tst	#8,r0
	mov.l	.L1297,r6
	bt.s	.L456
	mov	#26,r3
	mov.l	@(12,r6),r4
	mov	#-1,r2
	mov	#-16,r0
	neg	r4,r3
	tst	r3,r3
	mov	r3,r1
	movt	r5
	shll	r1
	movt	r1
	tst	r4,r4
	negc	r2,r2
	and	r3,r4
	shll2	r1
	add	r1,r1
	shll	r4
	or	r1,r2
	movt	r1
	add	r1,r1
	and	r12,r0
	or	r2,r1
	or	r0,r1
	shll2	r5
	or	r5,r1
	mov	r1,r0
	shll2	r0
	shll2	r0
	mov	#-17,r12
	and	#16,r0
	and	r12,r1
	mov	r0,r12
	mov.l	r3,@(12,r6)
	or	r1,r12
	mov	#30,r3
.L456:
	mov.l	@(4,r6),r5
	mov	#-16,r1
	mov.l	@(12,r6),r4
	mov	r5,r2
	and	r1,r12
	add	r4,r2
	tst	r2,r2
	bf.s	.L458
	mov.l	r2,@(4,r6)
	mov	#4,r7
.L458:
	xor	r5,r4
	mov	r2,r1
	xor	r5,r1
	not	r4,r4
	and	r1,r4
	shll	r4
	movt	r0
	cmp/hs	r5,r2
	add	r0,r0
	bt.s	.L460
	mov	#0,r1
	mov	#17,r1
.L460:
	shll	r2
	or	r1,r0
	movt	r1
	shll2	r1
	add	r1,r1
	or	r12,r1
	or	r7,r1
	mov	#-17,r12
	and	r12,r1
	mov	r0,r12
	or	r1,r12
	sub	r3,r14
	mov.l	.L1286,r1
	mov.l	.L1287,r3
	mov.l	.L1288,r9
	bra	.L1598
	cmp/pl	r14
.L243:
	cmp/gt	r2,r14
	bf.s	.L1520
	mov	#-16,r5
	mov.l	.L1297,r2
	mov.w	@(8,r13),r0
	and	r12,r5
	mov.l	@(4,r2),r7
	mov	r0,r8
	mov.w	@(10,r13),r0
	shll16	r8
	extu.w	r0,r1
	or	r1,r8
	mov	r7,r3
	add	r8,r3
	mov	r3,r0
	mov.w	r0,@(10,r13)
	mov	r3,r4
	mov.w	.L1298,r0
	shlr16	r4
	xor	r8,r7
	and	r4,r0
	mov	r3,r4
	not	r7,r7
	xor	r8,r4
	tst	r3,r3
	and	r7,r4
	movt	r6
	shll	r4
	movt	r1
	mov.w	r0,@(8,r13)
	cmp/hs	r8,r3
	shll2	r6
	add	r1,r1
	bt.s	.L463
	mov	#0,r12
	mov	#17,r12
.L463:
	shll	r3
	or	r12,r1
	movt	r12
	tst	r0,r0
	mov.l	.L1291,r0
	shll2	r12
	add	r12,r12
	mov.w	@(2,r0),r0
	or	r5,r12
	extu.w	r0,r4
	mov.w	r0,@(2,r2)
	or	r6,r12
	mov.w	@(4,r13),r0
	mov	#-17,r3
	extu.w	r0,r8
	mov	r8,r6
	sub	r4,r6
	mov	r8,r0
	mov	r6,r2
	xor	r4,r0
	xor	r8,r2
	and	r2,r0
	and	r3,r12
	movt	r5
	swap.b	r0,r0
	cmp/eq	r4,r8
	mov	#-16,r7
	or	r12,r1
	mov	#-1,r2
	movt	r12
	tst	#128,r0
	shll2	r5
	negc	r2,r2
	swap.b	r6,r0
	and	r7,r1
	or	r5,r1
	tst	#128,r0
	mov	#-1,r5
	negc	r5,r5
	cmp/hi	r8,r4
	shll2	r5
	movt	r4
	add	r5,r5
	add	r2,r2
	or	r4,r5
	or	r5,r2
	and	r7,r1
	or	r2,r1
	mov.w	.L1298,r2
	shll2	r12
	mov	r6,r0
	or	r12,r1
	and	r2,r0
	mov.w	r0,@(4,r13)
	mov	r1,r0
	shll2	r0
	shll2	r0
	and	r3,r1
	and	#16,r0
	tst	r2,r6
	or	r1,r0
	movt	r12
	and	r7,r0
	shll2	r12
	or	r0,r12
	mov.w	.L1293,r1
	mov.l	.L1294,r3
	mov.l	.L1295,r9
	bra	.L256
	add	#-92,r14
.L233:
	cmp/gt	r2,r14
	bt	.L1521
.L1520:
	bra	.L1596
	tst	r7,r7
.L1521:
	mov.l	.L1296,r1
	mov	#-16,r6
	mov.l	.L1297,r8
	and	r12,r6
	mov.w	.L1298,r3
	mov	#0,r12
	mov.l	r1,@(32,r8)
	mov	r13,r1
	add	#32,r1
	mov.w	@(22,r1),r0
	extu.w	r0,r4
	mov	r4,r5
	add	#64,r5
	extu.w	r5,r9
	and	r9,r3
	mov	r0,r2
	mov	r3,r0
	mov.w	r0,@(22,r1)
	mov	r4,r0
	xor	#64,r0
	not	r0,r1
	mov	r5,r0
	xor	r4,r0
	and	r0,r1
	tst	r9,r9
	swap.b	r1,r0
	movt	r7
	tst	#128,r0
	mov	#-1,r0
	negc	r0,r0
	cmp/hs	r4,r9
	shll2	r7
	bt.s	.L469
	add	r0,r0
	mov	#17,r12
.L469:
	mov	r0,r9
	swap.b	r5,r0
	tst	#128,r0
	mov	#-1,r1
	or	r12,r9
	negc	r1,r12
	shll2	r12
	add	r12,r12
	or	r6,r12
	or	r7,r12
	mov	#-17,r1
	and	r1,r12
	tst	r3,r3
	mov	r9,r0
	or	r12,r0
	mov	#-16,r9
	movt	r12
	and	r9,r0
	shll2	r12
	or	r0,r12
	mov	r2,r0
	mov.w	r0,@(14,r8)
	mov.w	.L1299,r0
	add	r4,r0
	mov.w	.L1300,r4
	and	r4,r0
	mov.l	.L1301,r4
	mov.w	r0,@(10,r8)
	add	r0,r4
	mov.l	.L1302,r0
	jsr	@r0
	nop
	exts.w	r0,r5
	mov.w	@(4,r13),r0
	mov	#-32,r2
	mov	r0,r7
	mov.w	@(6,r13),r0
	and	r2,r12
	shll16	r7
	extu.w	r0,r2
	or	r2,r7
	mov	r5,r1
	shll8	r1
	mov	r7,r2
	add	r1,r2
	mov	r2,r3
	tst	r1,r1
	shlr16	r3
	mov	r3,r0
	movt	r6
	shll	r5
	movt	r3
	mov.w	r0,@(4,r13)
	mov	r2,r0
	mov.w	r0,@(6,r13)
	mov	r3,r0
	shll2	r0
	shll2	r0
	add	r3,r0
	mov	r1,r3
	shll	r3
	or	r12,r0
	movt	r12
	shll2	r12
	add	r12,r12
	mov.l	r1,@r8
	mov	r2,r4
	xor	r7,r1
	or	r12,r0
	not	r1,r1
	shll2	r6
	xor	r7,r4
	or	r6,r0
	tst	r2,r2
	and	r1,r4
	and	r0,r9
	movt	r0
	shll	r4
	movt	r12
	cmp/hs	r7,r2
	shll2	r0
	add	r12,r12
	bt.s	.L474
	mov	#0,r1
	mov	#17,r1
.L474:
	shll	r2
	or	r1,r12
	movt	r1
	shll2	r1
	add	r1,r1
	or	r9,r1
	or	r0,r1
	mov	#-17,r0
	and	r1,r0
	mov.w	.L1303,r1
	mov.l	.L1304,r3
	add	r1,r14
	mov.l	.L1305,r9
	mov.l	.L1306,r1
	bra	.L256
	or	r0,r12
	.align 1
.L1298:
	.short	511
.L1293:
	.short	621
.L1299:
	.short	128
.L1300:
	.short	508
.L1303:
	.short	-146
.L1307:
	.align 2
.L1297:
	.long	_cpu
.L1286:
	.long	53891
.L1287:
	.long	396290
.L1288:
	.long	396292
.L1291:
	.long	_board+40542
.L1294:
	.long	396310
.L1295:
	.long	396316
.L1296:
	.long	391756
.L1301:
	.long	391758
.L1302:
	.long	_fr2.lto_priv.159
.L1304:
	.long	396516
.L1305:
	.long	396520
.L1306:
	.long	53677
.L248:
	cmp/gt	r2,r14
	bf	.L1522
	mov.l	.L1323,r8
	mov	#1,r9
	mov.l	@(32,r8),r2
	mov.w	@(14,r8),r0
	add	r0,r2
	mov	r2,r4
	add	#2,r4
	mov	r4,r0
	tst	#1,r0
	bf.s	.L1522
	and	r4,r9
	mov.l	.L1309,r5
	cmp/hi	r5,r4
	bf	.L475
	mov.l	.L1314,r0
	mov.w	.L1311,r5
	add	r2,r0
	cmp/hi	r5,r0
	bf	.L475
.L1522:
	bra	.L1596
	tst	r7,r7
.L475:
	mov.l	.L1312,r1
	cmp/hi	r1,r4
	bt	.L476
	mov.l	.L1313,r0
	jsr	@r0
	nop
	bra	.L1607
	exts.w	r0,r1
.L476:
	mov.l	.L1314,r0
	mov.w	.L1315,r7
	add	r2,r0
	shlr	r0
	mov.l	.L1316,r1
	add	r7,r0
	add	r0,r0
	mov.w	@(r0,r1),r0
	extu.w	r0,r0
	exts.w	r0,r1
.L1607:
	mov	#-32,r0
	and	r0,r12
	mov.w	@(8,r13),r0
	mov	r1,r5
	mov	r0,r10
	mov.w	@(10,r13),r0
	shll16	r10
	extu.w	r0,r2
	or	r2,r10
	shll8	r5
	mov	r10,r7
	add	r5,r7
	mov	r7,r6
	mov.l	r5,@(4,r8)
	shlr16	r6
	xor	r10,r5
	mov	r7,r4
	shll	r1
	extu.w	r6,r3
	not	r5,r5
	xor	r10,r4
	mov	r3,r0
	movt	r2
	and	r5,r4
	tst	r7,r7
	movt	r8
	mov.w	r0,@(8,r13)
	shll	r4
	mov	r7,r0
	shll2	r2
	shll2	r2
	movt	r1
	mov.w	r0,@(10,r13)
	cmp/hs	r10,r7
	mov	r12,r0
	or	r2,r0
	shll2	r8
	add	r1,r1
	bt.s	.L481
	mov	#0,r2
	mov	#17,r2
.L481:
	shll	r7
	or	r2,r1
	movt	r2
	shll2	r2
	add	r2,r2
	or	r0,r2
	or	r8,r2
	mov	#-17,r7
	and	r7,r2
	mov	r13,r0
	or	r1,r2
	add	#32,r0
	mov	#-5,r1
	and	r2,r1
	mov.w	@(30,r0),r0
	mov.w	.L1325,r2
	tst	#128,r0
	mov	r0,r5
	and	r2,r5
	movt	r12
	shll2	r12
	tst	r5,r5
	or	r1,r12
	bt.s	.L483
	mov	#112,r5
	mov	r6,r4
	add	#-4,r4
	mov	r3,r0
	mov	r4,r1
	add	#-4,r0
	xor	r6,r1
	and	r3,r1
	mov.w	r0,@(8,r13)
	mov	r6,r0
	cmp/eq	#4,r0
	swap.b	r1,r0
	movt	r5
	mov	#-1,r2
	tst	#128,r0
	negc	r2,r2
	swap.b	r4,r0
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r1
	mov	#3,r6
	shll2	r1
	cmp/hs	r3,r6
	movt	r0
	add	r1,r1
	or	r0,r1
	add	r2,r2
	or	r1,r2
	mov	#-16,r1
	and	r12,r1
	shll2	r5
	or	r2,r1
	or	r5,r1
	mov	r1,r0
	shll2	r0
	shll2	r0
	and	#16,r0
	and	r7,r1
	mov	r0,r12
	or	r1,r12
	mov	#126,r5
.L483:
	mov.w	@(8,r13),r0
	mov	r0,r1
	mov.w	.L1318,r0
	and	r1,r0
	mov.w	r0,@(8,r13)
	mov	#-16,r1
	tst	r0,r0
	bf.s	.L485
	and	r1,r12
	mov	#4,r9
.L485:
	or	r9,r12
	mov.w	.L1319,r1
	mov.l	.L1320,r3
	mov.l	.L1321,r9
	bra	.L256
	sub	r5,r14
.L246:
	cmp/gt	r2,r14
	bt.s	.L1525
	mov	#-16,r8
	bra	.L1596
	tst	r7,r7
.L1525:
	mov.w	@(4,r13),r0
	mov.w	.L1322,r2
	extu.w	r0,r3
	mov.l	.L1323,r7
	and	r3,r2
	mov.w	.L1324,r1
	mov	r2,r0
	mov.w	.L1325,r5
	and	r12,r8
	mov.l	r1,@r7
	mov	r2,r1
	add	#-128,r1
	cmp/eq	r5,r2
	mov.w	r0,@(6,r7)
	swap.b	r1,r0
	movt	r6
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r12
	mov	#127,r1
	cmp/hs	r2,r1
	shll2	r12
	movt	r4
	add	r12,r12
	or	r4,r12
	shll2	r6
	or	r8,r12
	cmp/eq	r5,r2
	bf.s	.L487
	or	r6,r12
	mov.w	.L1326,r1
	mov.l	.L1327,r3
	mov.l	.L1328,r9
	mov.w	.L1740,r6
	braf	r6
	add	#-50,r14
.L1740:
	.word .L265-.L1740
	.align 1
.L1311:
	.short	16382
.L1315:
	.short	16400
.L1325:
	.short	128
.L1318:
	.short	511
.L1319:
	.short	621
.L1322:
	.short	480
.L1324:
	.short	8192
.L1326:
	.short	26382
.L1329:
	.align 2
.L1323:
	.long	_cpu
.L1309:
	.long	1048574
.L1314:
	.long	-1654782
.L1312:
	.long	1048575
.L1313:
	.long	_fr2.lto_priv.159
.L1316:
	.long	_board
.L1320:
	.long	396544
.L1321:
	.long	396550
.L1327:
	.long	396568
.L1328:
	.long	396584
.L487:
	cmp/hi	r1,r2
	bf.s	.L488
	mov	#102,r2
	mov.w	.L1330,r1
	mov	#106,r2
	mov.l	r1,@r7
.L488:
	mov	r3,r1
	mov.l	@r7,r6
	shll16	r1
	mov.w	@(6,r13),r0
	mov	r1,r8
	extu.w	r0,r0
	or	r0,r8
	mov	r6,r7
	add	r8,r7
	mov	r7,r0
	mov.w	r0,@(6,r13)
	mov	#-16,r0
	and	r0,r12
	mov.w	.L1331,r0
	mov	r7,r3
	xor	r8,r6
	mov	r7,r4
	shlr16	r3
	not	r6,r6
	xor	r8,r4
	tst	r7,r7
	and	r0,r3
	and	r6,r4
	movt	r5
	mov	r3,r0
	shll	r4
	movt	r1
	mov.w	r0,@(4,r13)
	cmp/hs	r8,r7
	shll2	r5
	add	r1,r1
	bt.s	.L491
	mov	#0,r0
	mov	#17,r0
.L491:
	shll	r7
	or	r0,r1
	movt	r0
	shll2	r0
	add	r0,r0
	or	r12,r0
	or	r5,r0
	mov	#-17,r12
	and	r12,r0
	tst	r3,r3
	or	r0,r1
	movt	r12
	mov	#-16,r0
	and	r1,r0
	shll2	r12
	or	r0,r12
	mov.w	.L1332,r1
	mov.l	.L1333,r3
	mov.l	.L1334,r9
	bra	.L256
	sub	r2,r14
.L249:
	cmp/gt	r2,r14
	bf	.L1526
	mov.l	.L1335,r2
	mov.l	@(44,r2),r0
	mov	#1,r2
	tst	#1,r0
	bf.s	.L1526
	and	r0,r2
	mov.l	.L1336,r4
	mov.w	.L1337,r5
	add	r0,r4
	cmp/hi	r5,r4
	bt	.L1526
	mov.l	.L1338,r6
	mov.w	.L1339,r7
	add	r6,r0
	shlr	r0
	mov.l	.L1340,r1
	add	r7,r0
	add	r0,r0
	mov.w	@(r0,r1),r1
	mov	#-16,r7
	extu.w	r1,r1
	tst	r1,r1
	bf.s	.L493
	and	r12,r7
	mov	#4,r2
.L493:
	swap.b	r1,r0
	tst	#128,r0
	mov	#-1,r3
	negc	r3,r12
	shll2	r12
	add	r12,r12
	or	r7,r12
	tst	r1,r1
	bf.s	.L666
	or	r2,r12
	mov.l	.L1341,r9
	bra	.L494
	mov	#20,r1
.L666:
	mov.l	.L1342,r9
	mov	#22,r1
.L494:
	sub	r1,r14
	mov.l	.L1343,r3
	mov.w	.L1344,r1
	bra	.L1598
	cmp/pl	r14
	.align 1
.L1330:
	.short	-8192
.L1331:
	.short	511
.L1332:
	.short	621
.L1337:
	.short	16372
.L1339:
	.short	16400
.L1344:
	.short	26184
.L1345:
	.align 2
.L1333:
	.long	396578
.L1334:
	.long	396584
.L1335:
	.long	_cpu
.L1336:
	.long	-1654784
.L1338:
	.long	-1654774
.L1340:
	.long	_board
.L1341:
	.long	396590
.L1342:
	.long	396662
.L1343:
	.long	396588
.L250:
	mov.w	.L1346,r2
	cmp/gt	r2,r14
	bt.s	.L1527
	mov	#-1,r2
.L1526:
	bra	.L1596
	tst	r7,r7
.L1527:
	mov.l	.L1347,r1
	mov.l	.L1359,r8
	mov	#-16,r5
	mov.w	.L1354,r7
	and	r12,r5
	mov.l	r1,@(32,r8)
	mov	r13,r1
	add	#32,r1
	mov.w	@(26,r1),r0
	mov	#0,r12
	extu.w	r0,r3
	mov	r3,r4
	add	#1,r4
	extu.w	r4,r9
	and	r9,r7
	mov	r7,r0
	mov.w	r0,@(26,r1)
	mov	r3,r0
	xor	#1,r0
	not	r0,r1
	mov	r4,r0
	xor	r3,r0
	and	r0,r1
	tst	r9,r9
	swap.b	r1,r0
	movt	r6
	tst	#128,r0
	negc	r2,r2
	cmp/hs	r3,r9
	shll2	r6
	bt.s	.L497
	add	r2,r2
	mov	#17,r12
.L497:
	swap.b	r4,r0
	tst	#128,r0
	mov	#-1,r1
	or	r12,r2
	negc	r1,r12
	shll2	r12
	add	r12,r12
	or	r5,r12
	or	r6,r12
	mov	#-17,r0
	and	r0,r12
	mov.w	.L1350,r0
	tst	r7,r7
	mov.w	.L1351,r1
	add	r3,r0
	mov	r0,r4
	and	r1,r4
	and	r1,r3
	mov	r4,r0
	mov.w	r0,@(10,r8)
	mov	r3,r0
	mov.l	.L1352,r1
	or	r12,r2
	mov.w	r0,@(14,r8)
	movt	r12
	mov.l	.L1364,r0
	mov	#-16,r9
	and	r9,r2
	shll2	r12
	or	r2,r12
	jsr	@r0
	add	r1,r4
	exts.w	r0,r3
	mov	r3,r1
	shll2	r1
	shll2	r1
	shll2	r1
	tst	r1,r1
	movt	r5
	shll	r3
	movt	r3
	mov.w	@(4,r13),r0
	mov	#-32,r2
	and	r2,r12
	mov	r3,r2
	mov	r0,r7
	shll2	r2
	mov.w	@(6,r13),r0
	shll2	r2
	shll16	r7
	extu.w	r0,r6
	add	r3,r2
	mov	r1,r3
	or	r7,r6
	shll	r3
	or	r12,r2
	mov	r6,r7
	movt	r12
	add	r1,r7
	shll2	r12
	add	r12,r12
	mov	r7,r4
	shll2	r5
	shlr16	r4
	mov	r7,r0
	or	r12,r2
	or	r5,r2
	mov.l	r1,@r8
	xor	r6,r1
	mov.w	r0,@(6,r13)
	mov	r4,r0
	mov.w	.L1354,r5
	mov	r7,r4
	not	r1,r1
	xor	r6,r4
	tst	r7,r7
	and	r1,r4
	movt	r3
	and	r5,r0
	shll	r4
	movt	r12
	mov.w	r0,@(4,r13)
	cmp/hs	r6,r7
	and	r9,r2
	shll2	r3
	add	r12,r12
	bt.s	.L502
	mov	#0,r1
	mov	#17,r1
.L502:
	shll	r7
	or	r1,r12
	movt	r1
	shll2	r1
	add	r1,r1
	or	r1,r2
	or	r3,r2
	mov	#-17,r1
	and	r1,r2
	tst	r0,r0
	mov.w	.L1355,r1
	or	r2,r12
	movt	r0
	mov	#-16,r2
	and	r2,r12
	shll2	r0
	add	r1,r14
	mov.w	.L1356,r1
	mov.l	.L1357,r3
	mov.l	.L1358,r9
	bra	.L256
	or	r0,r12
.L244:
	cmp/gt	r2,r14
	bf	.L1528
	mov.l	.L1359,r8
	mov	#1,r9
	mov.l	@(32,r8),r2
	mov.w	@(14,r8),r0
	add	r0,r2
	mov	r2,r4
	add	#2,r4
	mov	r4,r0
	tst	#1,r0
	bf.s	.L1528
	and	r4,r9
	mov.l	.L1360,r5
	cmp/hi	r5,r4
	bf	.L504
	mov.l	.L1361,r0
	mov.w	.L1362,r5
	add	r2,r0
	cmp/hi	r5,r0
	bf	.L504
.L1528:
	bra	.L1596
	tst	r7,r7
.L504:
	mov.l	.L1363,r1
	cmp/hi	r1,r4
	bt	.L505
	mov.l	.L1364,r0
	jsr	@r0
	nop
	bra	.L1608
	exts.w	r0,r6
	.align 1
.L1346:
	.short	150
.L1354:
	.short	511
.L1350:
	.short	128
.L1351:
	.short	508
.L1355:
	.short	-170
.L1356:
	.short	621
.L1362:
	.short	16382
.L1365:
	.align 2
.L1347:
	.long	391756
.L1359:
	.long	_cpu
.L1352:
	.long	391758
.L1364:
	.long	_fr2.lto_priv.159
.L1357:
	.long	396636
.L1358:
	.long	396642
.L1360:
	.long	1048574
.L1361:
	.long	-1654782
.L1363:
	.long	1048575
.L505:
	mov.l	.L1366,r0
	mov.w	.L1367,r7
	add	r2,r0
	shlr	r0
	mov.l	.L1368,r1
	add	r7,r0
	add	r0,r0
	mov.w	@(r0,r1),r0
	extu.w	r0,r0
	exts.w	r0,r6
.L1608:
	mov	#-32,r0
	and	r0,r12
	mov.w	@(8,r13),r0
	mov	r6,r7
	mov	r0,r5
	mov.w	@(10,r13),r0
	shll16	r5
	extu.w	r0,r2
	or	r2,r5
	shll2	r7
	shll2	r7
	mov	r5,r3
	add	r7,r3
	shll	r6
	mov	r3,r0
	mov.w	r0,@(10,r13)
	movt	r0
	shll2	r0
	shll2	r0
	or	r0,r12
	mov.w	.L1383,r0
	mov	r3,r2
	mov.l	r7,@(4,r8)
	mov	r3,r4
	xor	r5,r7
	shlr16	r2
	not	r7,r7
	xor	r5,r4
	tst	r3,r3
	and	r0,r2
	and	r7,r4
	movt	r6
	mov	r2,r0
	shll	r4
	movt	r1
	mov.w	r0,@(8,r13)
	cmp/hs	r5,r3
	shll2	r6
	add	r1,r1
	bt.s	.L510
	mov	#0,r0
	mov	#17,r0
.L510:
	shll	r3
	or	r0,r1
	movt	r0
	shll2	r0
	add	r0,r0
	or	r12,r0
	or	r6,r0
	mov	#-17,r12
	and	r12,r0
	or	r0,r1
	tst	r2,r2
	mov	#-16,r0
	bf.s	.L511
	and	r1,r0
	mov	#4,r9
.L511:
	mov	r0,r12
	or	r9,r12
	mov.w	.L1384,r1
	mov.l	.L1371,r3
	mov.l	.L1372,r9
	bra	.L256
	add	#-78,r14
.L251:
	cmp/gt	r2,r14
	bf.s	.L177
	mov	#16,r4
	mov.w	.L1373,r1
	mov	#-16,r6
	mov.l	.L1382,r2
	mov.w	@(12,r13),r0
	and	r12,r6
	tst	#16,r0
	mov.l	r1,@r2
	mov	r0,r1
	movt	r12
	and	r4,r1
	shll2	r12
	tst	r1,r1
	bt.s	.L513
	or	r6,r12
	mov.w	.L1375,r1
	mov.l	.L1376,r3
	mov.l	.L1381,r9
	bra	.L256
	add	#-38,r14
.L513:
	mov.w	.L1378,r1
	mov	#-32,r0
	and	r12,r0
	mov	#25,r12
	mov.l	r1,@r2
	or	r0,r12
	mov.w	.L1379,r1
	mov.l	.L1380,r3
	mov.l	.L1381,r9
	bra	.L256
	add	#-42,r14
.L253:
	cmp/gt	r2,r14
	bf.s	.L1596
	tst	r7,r7
	mov.l	.L1382,r1
	mov.w	@(4,r13),r0
	mov.l	@r1,r7
	mov	r0,r5
	mov.w	@(6,r13),r0
	shll16	r5
	extu.w	r0,r1
	or	r1,r5
	mov	r7,r2
	add	r5,r2
	mov	r2,r0
	mov.w	r0,@(6,r13)
	mov	#-16,r0
	and	r0,r12
	mov.w	.L1383,r0
	mov	r2,r3
	xor	r5,r7
	mov	r2,r4
	shlr16	r3
	not	r7,r7
	xor	r5,r4
	tst	r2,r2
	and	r0,r3
	and	r7,r4
	movt	r6
	mov	r3,r0
	shll	r4
	movt	r1
	mov.w	r0,@(4,r13)
	cmp/hs	r5,r2
	shll2	r6
	add	r1,r1
	bt.s	.L516
	mov	#0,r0
	mov	#17,r0
.L516:
	shll	r2
	or	r0,r1
	movt	r0
	shll2	r0
	add	r0,r0
	or	r12,r0
	or	r6,r0
	mov	#-17,r12
	and	r12,r0
	or	r0,r1
	tst	r3,r3
	mov	#-16,r0
	and	r1,r0
	movt	r12
	mov.w	.L1384,r1
	shll2	r12
	mov.l	.L1385,r3
	or	r0,r12
	mov.l	.L1386,r9
	add	#-44,r14
.L256:
	cmp/pl	r14
.L1598:
	bf	.L1532
	mov.w	.L1741,r6
	braf	r6
	mov	r3,r6
.L1741:
	.word .L1609-.L1741
.L1532:
	bra	.L518
	mov	r9,r0
.L177:
	tst	r7,r7
.L1596:
	bt	.L519
	mov	r3,r0
	mov	r6,r3
.L518:
	mov.l	.L1387,r2
	mov	#1,r7
	mov.l	r0,@(0,r2)
	mov	r1,r0
	mov.w	r0,@(10,r2)
	mov	r12,r0
	mov.l	r3,@(4,r2)
	mov.w	r0,@(8,r2)
	add	#124,r2
	mov.l	r14,@(52,r2)
.L519:
	bra	.L164
	mov	r7,r9
	.align 1
.L1367:
	.short	16400
.L1383:
	.short	511
.L1384:
	.short	621
.L1373:
	.short	16384
.L1375:
	.short	26114
.L1378:
	.short	-16384
.L1379:
	.short	17536
.L1388:
	.align 2
.L1366:
	.long	-1654782
.L1368:
	.long	_board
.L1371:
	.long	396654
.L1372:
	.long	396660
.L1382:
	.long	_cpu
.L1376:
	.long	396674
.L1381:
	.long	396678
.L1380:
	.long	396676
.L1385:
	.long	396682
.L1386:
	.long	396688
.L1387:
	.long	_cpu+64
.L399:
	mov	#-16,r12
	and	r12,r0
	neg	r4,r7
	tst	r7,r7
	mov	r7,r1
	movt	r6
	shll	r1
	movt	r12
	mov	#-1,r3
	tst	r4,r4
	negc	r3,r1
	and	r7,r4
	shll2	r12
	add	r12,r12
	shll	r4
	or	r12,r1
	movt	r12
	add	r12,r12
	or	r1,r12
	or	r0,r12
	shll2	r6
	or	r6,r12
	mov	r12,r0
	shll2	r0
	shll2	r0
	mov	#-17,r1
	and	#16,r0
	and	r1,r12
	mov.l	r7,@r2
	or	r12,r0
	mov.w	.L1742,r1
	braf	r1
	mov	#30,r7
.L1742:
	.word .L400-.L1742
.L532:
	mov.l	.L1389,r9
	mov.w	.L1743,r7
	braf	r7
	mov	#4,r7
.L1743:
	.word .L257-.L1743
.L533:
	mov.l	.L1390,r9
	mov.w	.L1744,r7
	braf	r7
	mov	#4,r7
.L1744:
	.word .L257-.L1744
.L164:
	mov	r9,r0
.L1594:
	add	#20,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r14
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L1391:
	.align 2
.L1389:
	.long	395044
.L1390:
	.long	397742
	.size	_er_native_objects, .-_er_native_objects
	.section	.text.er09_read,"ax",@progbits
	.align 1
	.type	_er09_read, @function
_er09_read:
	mov.l	r8,@-r15
	mov	r4,r8
	sts.l	pr,@-r15
	mov.b	@(12,r4),r0
	cmp/eq	#2,r0
	bt.s	.L1766
	add	#-4,r15
	mov.l	@(4,r4),r7
.L1755:
	mov	r5,r0
.L1782:
	cmp/eq	#4,r0
	bt.s	.L1745
	cmp/eq	#2,r0
	bt	.L1767
	extu.b	r7,r7
.L1745:
	mov	r7,r0
.L1781:
	add	#4,r15
	lds.l	@r15+,pr
	rts	
	mov.l	@r15+,r8
	.align 1
.L1766:
	mov.l	@r4,r4
	mov.l	.L1772,r1
	mov.l	.L1773,r2
	and	r4,r1
	cmp/hi	r2,r1
	bt.s	.L1768
	mov	r5,r0
	cmp/eq	#1,r0
	bt.s	.L1769
	cmp/eq	#2,r0
	bt	.L1770
	mov.l	.L1774,r0
	jsr	@r0
	mov.l	r5,@r15
	mov.l	@r15,r5
	mov	r0,r7
.L1752:
	mov.b	@(14,r8),r0
	tst	r0,r0
	bt.s	.L1782
	mov	r5,r0
.L1758:
	mov.b	@(13,r8),r0
	mov.l	.L1775,r3
	extu.b	r0,r1
	mov.l	@(8,r8),r2
	shll2	r1
	add	r3,r1
	bra	.L1755
	mov.l	r2,@(32,r1)
	.align 1
.L1767:
	extu.w	r7,r7
	mov	r7,r0
	add	#4,r15
	lds.l	@r15+,pr
	rts	
	mov.l	@r15+,r8
	.align 1
.L1768:
	mov.w	.L1776,r0
	and	r0,r4
	mov.l	.L1777,r0
	add	r0,r4
	mov	r5,r0
	cmp/eq	#1,r0
	bt.s	.L1771
	cmp/eq	#2,r0
	mov.w	@r4,r0
	bt.s	.L1751
	extu.w	r0,r7
	mov	r0,r1
	mov.w	@(2,r4),r0
	shll16	r1
	extu.w	r0,r7
	bra	.L1752
	or	r1,r7
	.align 1
.L1770:
	mov.l	.L1778,r0
	jsr	@r0
	mov.l	r5,@r15
	mov.l	@r15,r5
	mov	r0,r7
.L1751:
	mov.b	@(14,r8),r0
	tst	r0,r0
	bf.s	.L1758
	mov	r7,r0
	bra	.L1781
	nop
	.align 1
.L1771:
	mov.b	@r4,r0
	bra	.L1751
	extu.b	r0,r7
	.align 1
.L1769:
	mov.l	.L1779,r0
	jsr	@r0
	mov.l	r5,@r15
	mov	r0,r7
	bra	.L1751
	mov.l	@r15,r5
	.align 1
.L1776:
	.short	16383
.L1780:
	.align 2
.L1772:
	.long	16777215
.L1773:
	.long	1654783
.L1774:
	.long	_fr4.lto_priv.160
.L1775:
	.long	_cpu
.L1777:
	.long	_board+32800
.L1778:
	.long	_fr2.lto_priv.159
.L1779:
	.long	_fr1.lto_priv.158
	.size	_er09_read, .-_er09_read
	.section	.text.er12_deco_write_word,"ax",@progbits
	.align 1
	.type	_er12_deco_write_word, @function
_er12_deco_write_word:
	mov.l	r8,@-r15
	mov	r6,r0
	mov.l	r9,@-r15
	tst	#1,r0
	mov.l	r10,@-r15
	mov	r7,r8
	mov.l	r11,@-r15
	mov	#0,r0
	mov.l	r12,@-r15
	mov	r5,r11
	sts.l	pr,@-r15
	bf.s	.L1783
	mov	r4,r12
	mov.l	.L1789,r4
	mov.l	.L1790,r2
	and	r6,r4
	mov.l	.L1791,r1
	add	r4,r2
	mov	r2,r9
	tst	r1,r2
	bf.s	.L1783
	and	r1,r9
	mov.l	.L1792,r1
	extu.w	r7,r10
	jsr	@r1
	mov	r10,r5
	mov.l	.L1793,r1
	mov	r11,r0
	mov	r12,r2
	mov.l	.L1794,r3
	add	#4,r2
	mov.w	r0,@(10,r1)
	tst	r10,r10
	mov.w	@(8,r1),r0
	mov.l	r2,@(0,r1)
	and	r0,r3
	mov.l	r12,@(4,r1)
	bf.s	.L1785
	mov	r1,r2
	mov	#4,r9
.L1785:
	swap.b	r8,r0
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r0
	shll2	r0
	add	r0,r0
	or	r3,r0
	or	r9,r0
	mov.w	r0,@(8,r2)
	mov	#3,r0
	mov.l	.L1795,r2
	mov.l	@(52,r2),r1
	add	#-12,r1
	mov.l	r1,@(52,r2)
.L1783:
	lds.l	@r15+,pr
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L1796:
	.align 2
.L1789:
	.long	16777215
.L1790:
	.long	-1671168
.L1791:
	.long	-49152
.L1792:
	.long	_fw2.lto_priv.162
.L1793:
	.long	_cpu+64
.L1794:
	.long	65520
.L1795:
	.long	_cpu+188
	.size	_er12_deco_write_word, .-_er12_deco_write_word
	.section	.text.er11_stream,"ax",@progbits
	.align 1
	.type	_er11_stream, @function
_er11_stream:
	mov.l	r8,@-r15
	mov	r5,r2
	mov.l	r9,@-r15
	mov.l	r10,@-r15
	mov	#0,r10
	mov.l	r11,@-r15
	mov	r4,r11
	mov.l	r12,@-r15
	mov.l	r13,@-r15
	mov.l	r14,@-r15
	mov.l	.L1904,r3
	sts.l	pr,@-r15
	mov	r3,r12
	mov.l	.L1905,r7
	add	#-12,r15
	mov.w	@(8,r3),r0
	cmp/eq	r7,r4
	mov.l	r6,@(8,r15)
	bf.s	.L2046
	extu.w	r0,r9
	bra	.L1799
	nop
.L2046:
	mov.w	.L1906,r8
	mov	r5,r0
.L1798:
	mov.l	.L1907,r1
	cmp/eq	r1,r0
	bf.s	.L1800
	cmp/eq	r8,r0
	mov.l	.L1917,r14
	mov	#1,r6
	mov.l	.L1909,r0
	mov	#4,r5
	mov.l	@(32,r14),r13
	jsr	@r0
	mov	r13,r4
	tst	r0,r0
	bf	.L2022
	bra	.L2048
	tst	r10,r10
.L2022:
	mov.l	.L1910,r0
	jsr	@r0
	mov	r13,r4
	mov.l	@(4,r14),r6
	mov	r13,r1
	add	#4,r1
	mov.l	r1,@(32,r14)
	mov	r0,r5
	mov	#-16,r1
	sub	r6,r5
	and	r1,r9
	mov	r0,r4
	mov	r0,r1
	xor	r6,r1
	xor	r5,r4
	tst	r5,r5
	and	r1,r4
	movt	r7
	mov	r5,r1
	shll	r4
	movt	r2
	shll	r1
	movt	r3
	cmp/hi	r0,r6
	movt	r1
	shll2	r3
	add	r3,r3
	or	r9,r1
	add	r2,r2
	or	r3,r1
	or	r2,r1
	shll2	r7
	or	r7,r1
	mov	r1,r0
	shll2	r0
	shll2	r0
	and	#16,r0
	mov	#-17,r9
	and	r9,r1
	mov	r0,r9
	or	r1,r9
	mov.l	.L1911,r1
	jsr	@r1
	mov	r13,r4
	mov.l	.L1918,r2
	mov.w	.L1913,r0
	mov	r11,r4
	mov.l	@(52,r2),r1
	add	#2,r4
	mov.w	r0,@(10,r12)
	add	#-20,r1
	mov	r9,r0
	mov.l	r11,@(4,r12)
	cmp/pl	r1
	mov.w	r0,@(8,r12)
	mov.l	r4,@(0,r12)
	bt.s	.L1803
	mov.l	r1,@(52,r2)
	bra	.L2049
	mov	#1,r0
.L1800:
	bf.s	.L1805
	mov	r11,r4
	mov.l	.L1917,r2
	add	#2,r4
	mov.l	@r2,r1
	mov.l	r11,@(4,r12)
	tst	r1,r1
	mov.l	r1,@(4,r2)
	movt	r0
	mov	#-16,r2
	shll	r1
	and	r9,r2
	movt	r9
	shll2	r9
	add	r9,r9
	or	r2,r9
	mov.l	.L1918,r2
	shll2	r0
	or	r0,r9
	mov.l	@(52,r2),r1
	mov	r8,r0
	mov.w	r0,@(10,r12)
	add	#-4,r1
	mov	r9,r0
	mov.w	r0,@(8,r12)
	cmp/pl	r1
	mov.l	r4,@(0,r12)
	bt.s	.L1803
	mov.l	r1,@(52,r2)
.L2019:
	bra	.L2049
	mov	#1,r0
.L1805:
	mov.l	.L1916,r1
	cmp/eq	r1,r0
	bt.s	.L2043
	mov	r9,r3
	bra	.L1891
	mov	r0,r2
.L2043:
	mov.l	.L1917,r2
	mov	#-16,r0
	mov.l	@(4,r2),r7
	and	r0,r3
	mov.l	@r2,r4
	mov	r7,r1
	mov	r7,r6
	add	r4,r1
	xor	r7,r4
	not	r4,r4
	xor	r1,r6
	tst	r1,r1
	and	r6,r4
	mov.l	r1,@(4,r2)
	movt	r2
	shll	r4
	movt	r9
	cmp/hi	r1,r7
	shll2	r2
	add	r9,r9
	bf.s	.L1811
	mov	#0,r0
	mov	#17,r0
.L1811:
	shll	r1
	or	r0,r9
	movt	r0
	shll2	r0
	add	r0,r0
	or	r3,r0
	or	r2,r0
	mov.l	.L1918,r2
	mov	#-17,r1
	and	r1,r0
	mov.l	@(52,r2),r1
	or	r0,r9
	mov	r11,r4
	mov.w	.L1919,r0
	add	#-8,r1
	mov.w	r0,@(10,r12)
	add	#2,r4
	mov	r9,r0
	mov.l	r11,@(4,r12)
	cmp/pl	r1
	mov.w	r0,@(8,r12)
	mov.l	r4,@(0,r12)
	bf.s	.L2019
	mov.l	r1,@(52,r2)
.L1803:
	mov.l	.L1920,r1
	cmp/hi	r1,r4
	bt	.L2019
	mov	r4,r0
	shlr8	r0
	shlr	r0
	mov.l	.L1921,r1
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r1),r1
	tst	r1,r1
	bt	.L1812
	mov.w	.L1922,r0
	and	r4,r0
	mov.w	@(r0,r1),r2
	extu.w	r2,r0
	add	#2,r11
.L2047:
	bra	.L1798
	mov	#1,r10
.L1812:
	mov.l	.L1923,r0
	jsr	@r0
	add	#2,r11
	bra	.L2047
	nop
	.align 1
.L1906:
	.short	8704
.L1913:
	.short	-27752
.L1919:
	.short	-11648
.L1922:
	.short	2047
.L1924:
	.align 2
.L1904:
	.long	_cpu+64
.L1905:
	.long	39712
.L1907:
	.long	37784
.L1917:
	.long	_cpu
.L1909:
	.long	_er09_span
.L1910:
	.long	_fr4.lto_priv.160
.L1911:
	.long	_fw4.lto_priv.163
.L1918:
	.long	_cpu+188
.L1916:
	.long	53888
.L1920:
	.long	427003
.L1921:
	.long	_er_pages
.L1923:
	.long	_er_rom16.lto_priv.154
.L1848:
	mov.l	.L1934,r2
	add	#-10,r1
	mov.w	r0,@(10,r14)
	mov	r13,r0
	mov.l	r3,@(4,r14)
	cmp/pl	r1
	mov.w	r0,@(8,r14)
	mov.l	r2,@r14
	bf.s	.L2019
	mov.l	r1,@(52,r8)
	mov.l	@(12,r10),r0
	tst	r0,r0
	bf	.L2042
	bra	.L1849
	nop
.L2042:
	mov.w	.L1951,r3
	add	r3,r0
	mov.w	@(2,r0),r0
	extu.w	r0,r2
	mov	#1,r10
.L1799:
	mov.w	.L1927,r1
	cmp/eq	r1,r2
	bf.s	.L2021
	mov	#0,r6
	mov.l	.L1928,r8
	mov.l	.L1929,r11
	mov	#2,r5
	mov.l	@(32,r8),r14
	mov.l	@(40,r8),r13
	mov	r14,r4
	jsr	@r11
	mov.l	r2,@r15
	tst	r0,r0
	bt	.L2023
	mov	#1,r6
	mov	#2,r5
	jsr	@r11
	mov	r13,r4
	tst	r0,r0
	bf	.L2045
.L2023:
	bra	.L1801
	tst	r10,r10
.L2045:
	mov.l	.L1944,r1
	mov	r14,r4
	mov.l	.L1931,r14
	jsr	@r1
	mov.l	r1,@(4,r15)
	mov	r0,r10
	mov	r0,r5
	jsr	@r14
	mov	r13,r4
	tst	r10,r10
	swap.b	r10,r0
	movt	r3
	mov	#-1,r1
	tst	#128,r0
	mov	#-16,r7
	and	r9,r7
	mov.l	.L1932,r10
	negc	r1,r9
	mov.l	.L1945,r1
	shll2	r9
	mov.l	@r15,r2
	add	r9,r9
	shll2	r3
	or	r7,r9
	mov.l	r1,@(0,r12)
	or	r3,r9
	mov.l	@(52,r10),r1
	mov	r2,r0
	mov.l	.L1934,r3
	add	#-12,r1
	add	#2,r13
	mov.w	r0,@(10,r12)
	mov	r9,r0
	mov.l	r13,@(40,r8)
	cmp/pl	r1
	mov.l	r3,@(4,r12)
	mov.w	r0,@(8,r12)
	bf.s	.L2024
	mov.l	r1,@(52,r10)
	mov.l	.L1935,r13
	mov.l	@(12,r13),r0
	tst	r0,r0
	bt	.L1815
	mov.w	.L1951,r2
	add	r2,r0
	mov.w	@(4,r0),r0
	bra	.L1816
	extu.w	r0,r2
.L1815:
	mov.l	.L1949,r0
	mov.l	.L1945,r4
	jsr	@r0
	nop
	mov	r0,r2
.L1816:
	mov.w	.L1946,r3
	cmp/eq	r3,r2
	bt	.L2026
.L2021:
	bra	.L2050
	mov.l	@(8,r15),r1
.L2026:
	mov.l	@(12,r13),r1
	tst	r1,r1
	bt.s	.L1817
	mov.l	@(32,r8),r2
	mov.w	.L1951,r0
	add	r1,r0
	mov.w	@(6,r0),r0
	bra	.L1818
	extu.w	r0,r0
.L1817:
	mov.l	.L1949,r0
	mov.l	.L1942,r4
	jsr	@r0
	mov.l	r2,@r15
	mov.l	@r15,r2
.L1818:
	exts.w	r0,r14
	mov.l	.L1943,r0
	add	r2,r14
	mov	#0,r6
	and	r0,r14
	mov	#2,r5
	jsr	@r11
	mov	r14,r4
	tst	r0,r0
	bt	.L2025
	mov.l	.L1944,r1
	jsr	@r1
	mov	r14,r4
	tst	r0,r0
	mov.w	r0,@(2,r8)
	swap.b	r0,r0
	movt	r3
	mov	#-1,r1
	tst	#128,r0
	mov	#-16,r2
	and	r9,r2
	negc	r1,r9
	shll2	r9
	mov.l	@(52,r10),r1
	add	r9,r9
	or	r2,r9
	shll2	r3
	mov.l	.L1945,r2
	mov.w	.L1946,r0
	mov.l	.L1947,r4
	or	r3,r9
	add	#-12,r1
	mov.w	r0,@(10,r12)
	mov	r9,r0
	mov.l	r2,@(4,r12)
	cmp/pl	r1
	mov.w	r0,@(8,r12)
	mov.l	r4,@(0,r12)
	bt.s	.L2028
	mov.l	r1,@(52,r10)
.L2024:
	bra	.L2049
	mov	#1,r0
.L2028:
	mov.l	@(12,r13),r0
	tst	r0,r0
	bt	.L1821
	mov.w	.L1951,r1
	add	r1,r0
	mov.w	@(8,r0),r0
	bra	.L1822
	extu.w	r0,r2
.L1821:
	mov.l	.L1949,r0
	jsr	@r0
	nop
	mov	r0,r2
.L1822:
	mov.w	.L1950,r1
	cmp/eq	r1,r2
	bf	.L2027
	mov.l	@(12,r13),r1
	tst	r1,r1
	bt.s	.L1823
	mov.l	@(32,r8),r2
	mov.w	.L1951,r0
	add	r1,r0
	mov.w	@(10,r0),r0
	bra	.L1824
	extu.w	r0,r0
	.align 1
.L1951:
	.short	798
.L1927:
	.short	13520
.L1946:
	.short	12328
.L1950:
	.short	12840
.L1952:
	.align 2
.L1934:
	.long	39712
.L1928:
	.long	_cpu
.L1929:
	.long	_er09_span
.L1944:
	.long	_fr2.lto_priv.159
.L1931:
	.long	_fw2.lto_priv.162
.L1932:
	.long	_cpu+188
.L1945:
	.long	39714
.L1935:
	.long	_er_pages+64
.L1949:
	.long	_er_rom16.lto_priv.154
.L1942:
	.long	39716
.L1943:
	.long	16777215
.L1947:
	.long	39718
.L1823:
	mov.l	.L1975,r0
	mov.l	.L1954,r4
	jsr	@r0
	mov.l	r2,@r15
	mov.l	@r15,r2
.L1824:
	exts.w	r0,r14
	mov.l	.L1955,r0
	add	r2,r14
	mov	#0,r6
	and	r0,r14
	mov	#2,r5
	jsr	@r11
	mov	r14,r4
	tst	r0,r0
	bf	.L2032
.L2025:
	bra	.L2051
	mov	#3,r0
.L2032:
	mov.l	.L1956,r1
	jsr	@r1
	mov	r14,r4
	tst	r0,r0
	mov.w	r0,@(6,r8)
	swap.b	r0,r0
	movt	r3
	mov	#-1,r1
	tst	#128,r0
	mov	#-16,r2
	and	r9,r2
	negc	r1,r9
	mov.l	.L1957,r1
	shll2	r9
	mov.w	.L1958,r0
	add	r9,r9
	mov.l	r1,@(4,r12)
	shll2	r3
	mov.l	@(52,r10),r1
	or	r2,r9
	mov.l	.L1963,r4
	or	r3,r9
	add	#-12,r1
	mov.w	r0,@(10,r12)
	mov	r9,r0
	mov.w	r0,@(8,r12)
	cmp/pl	r1
	mov.l	r4,@(0,r12)
	bf.s	.L2029
	mov.l	r1,@(52,r10)
	mov.l	@(12,r13),r0
	tst	r0,r0
	bt	.L1826
	mov.w	.L1977,r1
	add	r1,r0
	mov.w	@(12,r0),r0
	bra	.L1827
	extu.w	r0,r2
.L1826:
	mov.l	.L1975,r0
	jsr	@r0
	nop
	mov	r0,r2
.L1827:
	mov.l	.L1962,r1
	cmp/eq	r1,r2
	bt	.L2030
.L2027:
	bra	.L2050
	mov.l	@(8,r15),r1
.L2030:
	mov.l	@r8,r0
	mov	#-16,r13
	mov.l	@(4,r8),r1
	extu.w	r0,r6
	mov	r6,r3
	extu.w	r1,r5
	sub	r5,r3
	xor	r1,r0
	mov	r6,r1
	xor	r3,r1
	extu.w	r3,r2
	and	r1,r0
	tst	r2,r2
	swap.b	r0,r0
	and	r9,r13
	movt	r7
	mov	#-1,r9
	tst	#128,r0
	negc	r9,r9
	swap.b	r3,r0
	mov	r9,r1
	tst	#128,r0
	mov	#-1,r9
	negc	r9,r9
	cmp/hi	r6,r5
	shll2	r9
	movt	r3
	add	r9,r9
	add	r1,r1
	or	r3,r9
	or	r1,r9
	or	r13,r9
	shll2	r7
	or	r7,r9
	mov	r9,r0
	shll2	r0
	mov.l	.L1963,r1
	shll2	r0
	and	#16,r0
	mov	#-17,r13
	and	r13,r9
	mov	r0,r13
	mov	r2,r0
	mov.w	r0,@(2,r8)
	or	r9,r13
	mov.w	.L1964,r0
	mov.l	r1,@(4,r12)
	mov.l	@(52,r10),r1
	mov.l	.L1971,r4
	add	#-4,r1
	mov.w	r0,@(10,r12)
	mov	r13,r0
	mov.w	r0,@(8,r12)
	cmp/pl	r1
	mov.l	r4,@(0,r12)
	bt.s	.L2034
	mov.l	r1,@(52,r10)
.L2029:
	bra	.L2049
	mov	#1,r0
.L2034:
	mov.l	.L1973,r1
	mov.l	@(12,r1),r0
	tst	r0,r0
	bt	.L1829
	mov.w	.L1977,r1
	add	r1,r0
	mov.w	@(14,r0),r0
	bra	.L1830
	extu.w	r0,r2
.L1829:
	mov.l	.L1975,r0
	jsr	@r0
	nop
	mov	r0,r2
.L1830:
	mov.w	.L1969,r1
	cmp/eq	r1,r2
	bf.s	.L2031
	mov	#1,r6
	mov.l	@(40,r8),r9
	mov	#2,r5
	mov	r9,r4
	jsr	@r11
	mov.l	r2,@r15
	tst	r0,r0
	bt	.L2033
	mov.l	@r8,r14
	mov	r9,r4
	mov.l	.L1970,r3
	extu.w	r14,r1
	mov	r1,r5
	jsr	@r3
	mov.l	r1,@(4,r15)
	mov.l	@(4,r15),r1
	swap.b	r14,r0
	mov	#-16,r3
	tst	r1,r1
	movt	r7
	mov	#-1,r1
	tst	#128,r0
	and	r13,r3
	negc	r1,r13
	mov.l	.L1971,r1
	shll2	r13
	mov.l	@r15,r2
	add	r13,r13
	mov.l	r1,@(4,r12)
	shll2	r7
	mov.l	@(52,r10),r1
	or	r3,r13
	mov.l	.L1972,r4
	mov	r2,r0
	or	r7,r13
	add	#-8,r1
	add	#2,r9
	mov.w	r0,@(10,r12)
	mov	r13,r0
	mov.l	r9,@(40,r8)
	cmp/pl	r1
	mov.w	r0,@(8,r12)
	mov.l	r4,@(0,r12)
	bf.s	.L2035
	mov.l	r1,@(52,r10)
	mov.l	.L1973,r9
	mov.l	@(12,r9),r0
	tst	r0,r0
	bt	.L1832
	mov.w	.L1977,r1
	add	r1,r0
	mov.w	@(16,r0),r0
	bra	.L1833
	extu.w	r0,r2
.L1832:
	mov.l	.L1975,r0
	jsr	@r0
	nop
	mov	r0,r2
.L1833:
	mov.w	.L1976,r1
	cmp/eq	r1,r2
	bt	.L2036
.L2031:
	bra	.L2050
	mov.l	@(8,r15),r1
.L2036:
	mov.l	@(12,r9),r0
	tst	r0,r0
	bt.s	.L1834
	mov.l	@(32,r8),r14
	mov.w	.L1977,r2
	add	r2,r0
	mov.w	@(18,r0),r0
	bra	.L1835
	extu.w	r0,r0
	.align 1
.L1958:
	.short	12840
.L1977:
	.short	798
.L1964:
	.short	-28607
.L1969:
	.short	13504
.L1976:
	.short	13544
.L1978:
	.align 2
.L1975:
	.long	_er_rom16.lto_priv.154
.L1954:
	.long	39720
.L1955:
	.long	16777215
.L1956:
	.long	_fr2.lto_priv.159
.L1957:
	.long	39718
.L1963:
	.long	39722
.L1962:
	.long	36929
.L1971:
	.long	39724
.L1973:
	.long	_er_pages+64
.L1970:
	.long	_fw2.lto_priv.162
.L1972:
	.long	39726
.L1834:
	mov.l	.L2013,r0
	mov.l	.L1980,r4
	jsr	@r0
	nop
.L1835:
	exts.w	r0,r9
	add	r14,r9
	mov	#0,r6
	mov	#2,r5
	jsr	@r11
	mov	r9,r4
	tst	r0,r0
	bt.s	.L2033
	mov.l	@(40,r8),r14
	mov	#1,r6
	mov	#2,r5
	jsr	@r11
	mov	r14,r4
	tst	r0,r0
	bf	.L2040
.L2033:
	bra	.L2051
	mov	#3,r0
.L2040:
	mov.l	.L1981,r3
	jsr	@r3
	mov	r9,r4
	mov	r0,r11
	mov	r0,r5
	mov.l	.L1982,r0
	mov	r14,r4
	jsr	@r0
	add	#2,r14
	tst	r11,r11
	swap.b	r11,r0
	movt	r9
	mov	#-1,r1
	tst	#128,r0
	mov	#-16,r2
	mov.l	r14,@(40,r8)
	and	r13,r2
	mov.l	.L1983,r14
	negc	r1,r13
	mov.l	.L1984,r1
	shll2	r13
	add	r13,r13
	mov.w	.L1985,r0
	shll2	r9
	or	r2,r13
	mov.l	r1,@(4,r14)
	or	r9,r13
	mov.l	@(52,r10),r1
	extu.w	r13,r8
	mov.l	.L2000,r4
	add	#-16,r1
	mov.w	r0,@(10,r14)
	mov	r8,r0
	mov.w	r0,@(8,r14)
	cmp/pl	r1
	mov.l	r4,@(0,r14)
	mov	r14,r11
	bt.s	.L2044
	mov.l	r1,@(52,r10)
.L2035:
	bra	.L2049
	mov	#1,r0
.L2044:
	mov.l	.L1987,r10
	mov.l	@(12,r10),r0
	tst	r0,r0
	bt	.L1837
	mov.w	.L2007,r1
	add	r1,r0
	mov.w	@(20,r0),r0
	bra	.L1838
	extu.w	r0,r2
.L1837:
	mov.l	.L2013,r0
	jsr	@r0
	nop
	mov	r0,r2
.L1838:
	mov.l	.L1990,r1
	cmp/eq	r1,r2
	bt	.L2041
	bra	.L2050
	mov.l	@(8,r15),r1
.L2041:
	mov.l	@(12,r10),r0
	tst	r0,r0
	bt	.L1839
	mov.w	.L2007,r2
	add	r2,r0
	mov.w	@(22,r0),r0
	bra	.L1840
	extu.w	r0,r0
.L1839:
	mov.l	.L2013,r0
	mov.l	.L1993,r4
	jsr	@r0
	nop
.L1840:
	mov	r0,r9
	mov.l	@(12,r10),r0
	tst	r0,r0
	bt.s	.L1841
	shll16	r9
	mov.w	.L2007,r3
	add	r3,r0
	mov.w	@(24,r0),r0
	bra	.L1842
	extu.w	r0,r0
.L1841:
	mov.l	.L2013,r0
	mov.l	.L1996,r4
	jsr	@r0
	nop
.L1842:
	mov.l	.L1997,r1
	or	r9,r0
	mov.l	.L2005,r4
	mov.l	@(32,r1),r2
	mov.l	r4,@r14
	sub	r0,r2
	mov.w	.L1999,r0
	mov.l	r2,@(32,r1)
	mov.w	r0,@(10,r14)
	mov	r8,r0
	mov.l	.L2000,r2
	mov.l	.L2012,r8
	mov.l	r2,@(4,r14)
	mov.l	@(52,r8),r2
	mov.w	r0,@(8,r14)
	add	#-16,r2
	cmp/pl	r2
	bf.s	.L1903
	mov.l	r2,@(52,r8)
	mov.l	@(12,r10),r0
	tst	r0,r0
	bt	.L1843
	mov.w	.L2007,r2
	add	r2,r0
	mov.w	@(26,r0),r0
	bra	.L1844
	extu.w	r0,r2
.L1843:
	mov.l	.L2013,r0
	jsr	@r0
	mov.l	r1,@(4,r15)
	mov.l	@(4,r15),r1
	mov	r0,r2
.L1844:
	mov.w	.L2004,r3
	cmp/eq	r3,r2
	bf.s	.L1808
	mov	#-16,r6
	mov.l	@(12,r1),r7
	and	r13,r6
	extu.w	r7,r7
	mov	r7,r5
	add	#-1,r5
	extu.w	r5,r3
	mov	r3,r0
	mov.w	r0,@(14,r1)
	mov	r7,r1
	xor	r5,r1
	and	r7,r1
	tst	r3,r3
	swap.b	r1,r0
	movt	r9
	mov	#-1,r13
	tst	#128,r0
	negc	r13,r13
	swap.b	r5,r0
	tst	#128,r0
	mov	#-1,r3
	mov	r13,r1
	negc	r3,r13
	tst	r7,r7
	shll2	r13
	movt	r3
	add	r13,r13
	add	r1,r1
	or	r3,r13
	or	r1,r13
	shll2	r9
	or	r6,r13
	or	r9,r13
	mov	r13,r0
	mov.l	.L2005,r1
	shll2	r0
	shll2	r0
	and	#16,r0
	mov	#-17,r9
	and	r9,r13
	mov.l	r1,@(4,r14)
	mov	r0,r9
	mov.l	@(52,r8),r1
	or	r13,r9
	mov.l	.L2010,r4
	mov	r2,r0
	extu.w	r9,r13
	add	#-4,r1
	mov.w	r0,@(10,r14)
	mov	r13,r0
	mov.w	r0,@(8,r14)
	cmp/pl	r1
	mov.l	r4,@r14
	bf.s	.L1903
	mov.l	r1,@(52,r8)
	mov.l	@(12,r10),r0
	tst	r0,r0
	bt	.L1846
	mov.w	.L2007,r1
	add	r1,r0
	mov.w	@(28,r0),r0
	bra	.L1847
	extu.w	r0,r2
.L1846:
	mov.l	.L2013,r0
	jsr	@r0
	nop
	mov	r0,r2
.L1847:
	mov.w	.L2009,r1
	cmp/eq	r1,r2
	bf	.L1808
	mov	r9,r0
	tst	#4,r0
	mov.l	.L2010,r3
	bf.s	.L2039
	mov.l	@(52,r8),r1
	bra	.L1848
	mov	r2,r0
.L2039:
	mov	r2,r0
	mov.l	.L2011,r2
	add	#-8,r1
	mov.w	r0,@(10,r11)
	mov	r13,r0
	mov.l	r2,@(0,r11)
	mov.l	.L2012,r2
	mov.l	r3,@(4,r11)
	mov.w	r0,@(8,r11)
	mov.l	r1,@(52,r2)
.L1903:
	mov	#1,r0
.L2049:
	bra	.L1797
	nop
.L1849:
	mov.l	.L2013,r0
	mov.l	.L2014,r4
	jsr	@r0
	mov	#1,r10
	bra	.L1799
	mov	r0,r2
.L1891:
.L1808:
	mov.l	@(8,r15),r1
.L2050:
	mov	#2,r0
	bra	.L1797
	mov.l	r2,@r1
	.align 1
.L1985:
	.short	13544
.L2007:
	.short	798
.L1999:
	.short	-28164
.L2004:
	.short	21315
.L2009:
	.short	26340
.L2015:
	.align 2
.L2013:
	.long	_er_rom16.lto_priv.154
.L1980:
	.long	39728
.L1981:
	.long	_fr2.lto_priv.159
.L1982:
	.long	_fw2.lto_priv.162
.L1983:
	.long	_cpu+64
.L1984:
	.long	39726
.L2000:
	.long	39730
.L1987:
	.long	_er_pages+64
.L1990:
	.long	37372
.L1993:
	.long	39732
.L1996:
	.long	39734
.L1997:
	.long	_cpu
.L2005:
	.long	39736
.L2012:
	.long	_cpu+188
.L2010:
	.long	39738
.L2011:
	.long	39740
.L2014:
	.long	39712
.L1801:
.L2048:
	bt.s	.L1797
	mov	#0,r0
	mov	#3,r0
.L1797:
.L2051:
	add	#12,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r14
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.size	_er11_stream, .-_er11_stream
	.section	.text.fp416.lto_priv.305,"ax",@progbits
	.align 1
	.global	_fp416.lto_priv.305
	.hidden	_fp416.lto_priv.305
	.type	_fp416.lto_priv.305, @function
_fp416.lto_priv.305:
	mov.l	r8,@-r15
	mov.l	r9,@-r15
	mov.l	r10,@-r15
	mov.l	r11,@-r15
	mov	r4,r11
	mov.l	.L2077,r8
	mov.l	r12,@-r15
	mov	r8,r9
	sts.l	pr,@-r15
	add	#64,r9
	mov.l	.L2078,r1
	mov.w	@(8,r9),r0
	cmp/eq	r1,r4
	bf.s	.L2187
	extu.w	r0,r10
	bra	.L2053
	mov.l	@(36,r8),r1
.L2187:
	cmp/hi	r1,r4
	bt	.L2054
	mov.l	.L2079,r5
	cmp/eq	r5,r4
	bt.s	.L2055
	cmp/hi	r5,r4
	bt	.L2056
	mov.l	.L2080,r1
	cmp/eq	r1,r4
	bt	.L2057
	add	#28,r1
	cmp/eq	r1,r4
	bt	.L2058
	bra	.L2188
	mov	#0,r0
.L2056:
	mov.l	.L2081,r5
	cmp/eq	r5,r4
	bf	.L2186
	bra	.L2060
	mov.l	@(60,r8),r4
.L2186:
	mov.l	.L2116,r2
	cmp/eq	r2,r4
	bf	.L2185
	bra	.L2061
	mov.l	@(36,r8),r2
.L2185:
	mov.l	.L2107,r1
	cmp/eq	r1,r4
	bf	.L2076
	bra	.L2062
	mov	#-16,r0
.L2054:
	mov.l	.L2084,r1
	cmp/eq	r1,r4
	bf.s	.L2184
	cmp/hi	r1,r4
	bra	.L2063
	mov.l	@(60,r8),r4
.L2184:
	bt	.L2064
	mov.l	.L2085,r5
	cmp/eq	r5,r4
	bf	.L2183
	bra	.L2065
	nop
.L2183:
	mov.l	.L2113,r1
	cmp/eq	r1,r4
	bf	.L2182
	bra	.L2066
	nop
.L2182:
	add	#-16,r1
	cmp/eq	r1,r4
	bf	.L2076
	bra	.L2067
	mov.l	@(36,r8),r1
.L2064:
	mov.l	.L2087,r5
	cmp/eq	r5,r4
	bf	.L2181
	bra	.L2068
	nop
.L2181:
	mov.l	.L2088,r1
	cmp/eq	r1,r4
	bf.s	.L2180
	add	#-14,r1
	bra	.L2069
	nop
.L2180:
	cmp/eq	r1,r4
	bf	.L2076
	bra	.L2070
	mov.l	@(60,r8),r4
.L2076:
	mov	#0,r0
.L2188:
	bra	.L2052
	nop
.L2057:
	mov.l	.L2089,r1
	mov.l	@(60,r8),r4
	mov.l	r1,@(32,r8)
	add	#-4,r4
	mov.l	.L2090,r1
	mov.l	r4,@(60,r8)
	mov.l	r1,@(36,r8)
	mov.l	.L2091,r1
	mov.l	.L2092,r5
	mov.l	r1,@r8
	mov.l	.L2093,r1
	mov.l	r1,@(4,r8)
	mov	#-16,r1
	and	r1,r10
	mov.l	.L2128,r1
	jsr	@r1
	nop
	mov.l	.L2113,r1
	mov.l	r1,@(0,r9)
	mov.l	.L2096,r1
	mov.l	r1,@(4,r9)
	bra	.L2071
	mov	#60,r1
.L2058:
	mov.l	.L2097,r1
	mov.l	@(60,r8),r4
	mov.l	r1,@(32,r8)
	add	#-4,r4
	mov.l	.L2098,r1
	mov.l	r4,@(60,r8)
	mov.l	r1,@(36,r8)
	mov.l	.L2099,r1
	mov.l	r1,@r8
	mov.l	.L2100,r1
	mov.l	r1,@(4,r8)
	mov	#-16,r1
	and	r1,r10
	mov.l	.L2128,r1
	jsr	@r1
	nop
	mov.l	.L2113,r1
	mov.l	r1,@(0,r9)
	add	#-108,r1
	mov.l	r1,@(4,r9)
	bra	.L2071
	mov	#64,r1
.L2055:
	mov.l	.L2103,r1
	mov	#-16,r0
	mov.l	@(60,r8),r4
	and	r10,r0
	mov.l	r1,@(32,r8)
	add	#-4,r4
	mov.l	.L2104,r1
	mov	#4,r10
	mov.l	r1,@(36,r8)
	mov.l	.L2105,r1
	mov.l	r4,@(60,r8)
	mov.l	r1,@r8
	mov	#0,r1
	mov.l	r1,@(4,r8)
	mov.l	.L2128,r1
	mov.l	.L2107,r5
	jsr	@r1
	or	r0,r10
	mov.l	.L2113,r1
	mov.l	r1,@(0,r9)
	add	#-82,r1
	mov.l	r1,@(4,r9)
	bra	.L2071
	mov	#56,r1
.L2062:
	mov.l	.L2109,r1
	mov.l	@(60,r8),r4
	and	r10,r0
	mov.l	r1,@(32,r8)
	add	#-4,r4
	mov.l	.L2110,r1
	mov	#4,r10
	mov.l	r1,@(36,r8)
	mov.l	.L2111,r1
	mov.l	r4,@(60,r8)
	mov.l	r1,@r8
	mov	#0,r1
	mov.l	r1,@(4,r8)
	mov.l	.L2128,r1
	jsr	@r1
	or	r0,r10
	mov.l	.L2113,r1
	mov.l	r1,@(0,r9)
	add	#-56,r1
	mov.l	r1,@(4,r9)
	bra	.L2071
	mov	#56,r1
.L2060:
	mov.l	.L2114,r1
	mov.l	r1,@(36,r8)
	add	#-4,r4
	mov.l	.L2128,r1
	mov.l	.L2116,r5
	jsr	@r1
	mov.l	r4,@(60,r8)
	mov.l	.L2125,r1
	mov.l	r1,@(0,r9)
	mov.l	.L2118,r1
	mov.l	r1,@(4,r9)
	bra	.L2071
	mov	#28,r1
.L2061:
	mov	r1,r5
	mov.l	@(60,r8),r4
	add	#64,r2
	mov.l	.L2128,r1
	add	#-4,r4
	mov.l	r2,@(36,r8)
	jsr	@r1
	mov.l	r4,@(60,r8)
	mov.l	.L2125,r1
	mov.l	r1,@(0,r9)
	add	#-118,r1
	mov.l	r1,@(4,r9)
	bra	.L2071
	mov	#28,r1
.L2053:
	mov.l	@(60,r8),r4
	add	#64,r1
	mov.l	r1,@(36,r8)
	add	#-4,r4
	mov.l	.L2128,r1
	mov.l	.L2122,r5
	jsr	@r1
	mov.l	r4,@(60,r8)
	mov.l	.L2125,r1
	mov.l	r1,@(0,r9)
	add	#-106,r1
	mov.l	r1,@(4,r9)
	bra	.L2071
	mov	#28,r1
.L2067:
	mov.l	@(60,r8),r4
	add	#64,r1
	mov.l	r1,@(36,r8)
	add	#-4,r4
	mov.l	.L2128,r1
	jsr	@r1
	mov.l	r4,@(60,r8)
	mov.l	.L2125,r1
	mov.l	r1,@(0,r9)
	add	#-94,r1
	mov.l	r1,@(4,r9)
	bra	.L2071
	mov	#28,r1
.L2065:
	mov.l	.L2137,r0
	jsr	@r0
	mov.l	@(60,r8),r4
	mov.l	@(60,r8),r1
	mov.l	r0,@(0,r9)
	add	#4,r1
	mov.l	r1,@(60,r8)
	mov.l	.L2127,r1
	mov.l	r1,@(4,r9)
	bra	.L2071
	mov	#14,r1
.L2066:
	mov.l	.L2128,r11
	mov.l	.L2129,r5
	jsr	@r11
	mov.l	@(32,r8),r4
	mov.l	@(32,r8),r4
	mov.l	.L2136,r5
	jsr	@r11
	add	#4,r4
	mov.l	@(32,r8),r4
	mov.l	.L2136,r5
	jsr	@r11
	add	#8,r4
	mov.l	@(32,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#12,r4
	mov.l	.L2132,r12
	mov.l	@(28,r8),r5
	mov.l	@(32,r8),r4
	extu.w	r5,r5
	jsr	@r12
	add	#16,r4
	mov.l	@(32,r8),r4
	mov	#0,r5
	jsr	@r12
	add	#18,r4
	mov.l	@(32,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#20,r4
	mov.l	@(32,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#24,r4
	mov.l	@(32,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#28,r4
	mov.l	@(32,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#32,r4
	mov.l	@(32,r8),r4
	mov.l	@r8,r5
	jsr	@r11
	add	#36,r4
	mov.l	@(32,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#40,r4
	mov.l	@(28,r8),r5
	mov.l	@(32,r8),r4
	extu.w	r5,r5
	jsr	@r12
	add	#44,r4
	mov.l	@(32,r8),r4
	mov.l	.L2133,r5
	jsr	@r12
	add	#46,r4
	mov.l	@(32,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#48,r4
	mov.l	@(32,r8),r4
	mov.l	@(4,r8),r5
	jsr	@r11
	add	#52,r4
	mov.l	@(32,r8),r4
	mov.l	@(36,r8),r5
	jsr	@r11
	add	#56,r4
	mov.l	@(32,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#60,r4
	mov.l	.L2134,r5
	jsr	@r11
	mov.l	@(36,r8),r4
	mov.l	@(36,r8),r4
	mov.l	.L2136,r5
	jsr	@r11
	add	#4,r4
	mov.l	@(36,r8),r4
	mov.l	.L2136,r5
	jsr	@r11
	add	#8,r4
	mov.l	@(36,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#12,r4
	mov.l	@(28,r8),r5
	mov.l	@(36,r8),r4
	extu.w	r5,r5
	jsr	@r12
	add	#16,r4
	mov.l	@(36,r8),r4
	mov	#0,r5
	jsr	@r12
	add	#18,r4
	mov.l	@(36,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#20,r4
	mov.l	@(36,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#24,r4
	mov.l	@(36,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#28,r4
	mov.l	@(36,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#32,r4
	mov.l	@(36,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#36,r4
	mov.l	@(36,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#40,r4
	mov.l	@(36,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#44,r4
	mov.l	@(36,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#48,r4
	mov.l	@(36,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#52,r4
	mov.l	@(36,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#56,r4
	mov.l	@(36,r8),r4
	mov.l	@(28,r8),r12
	add	#60,r4
	jsr	@r11
	mov	r12,r5
	tst	r12,r12
	movt	r0
	mov	#-16,r1
	shll	r12
	and	r10,r1
	movt	r10
	shll2	r10
	add	r10,r10
	or	r1,r10
	shll2	r0
	or	r0,r10
	mov.l	.L2137,r0
	jsr	@r0
	mov.l	@(60,r8),r4
	mov.l	@(60,r8),r1
	mov.l	r0,@(0,r9)
	add	#4,r1
	mov.l	r1,@(60,r8)
	mov.l	.L2138,r1
	mov.l	r1,@(4,r9)
	mov.w	.L2139,r1
	bra	.L2189
	mov	r10,r0
	.align 1
.L2139:
	.short	482
.L2140:
	.align 2
.L2077:
	.long	_cpu
.L2078:
	.long	426238
.L2079:
	.long	426162
.L2080:
	.long	426104
.L2081:
	.long	426214
.L2116:
	.long	426226
.L2107:
	.long	426188
.L2084:
	.long	426434
.L2085:
	.long	426262
.L2113:
	.long	426266
.L2087:
	.long	426470
.L2088:
	.long	426472
.L2089:
	.long	1661312
.L2090:
	.long	1657728
.L2091:
	.long	436302
.L2092:
	.long	426132
.L2093:
	.long	1655200
.L2128:
	.long	_fw4.lto_priv.163
.L2096:
	.long	426128
.L2097:
	.long	1661376
.L2098:
	.long	1657856
.L2099:
	.long	436522
.L2100:
	.long	1655216
.L2103:
	.long	1661440
.L2104:
	.long	1657984
.L2105:
	.long	436722
.L2109:
	.long	1661504
.L2110:
	.long	1658112
.L2111:
	.long	436842
.L2114:
	.long	1661696
.L2125:
	.long	426352
.L2118:
	.long	426222
.L2122:
	.long	426250
.L2137:
	.long	_fr4.lto_priv.160
.L2127:
	.long	426264
.L2129:
	.long	440252
.L2136:
	.long	25165824
.L2132:
	.long	_fw2.lto_priv.162
.L2133:
	.long	65535
.L2134:
	.long	451906
.L2138:
	.long	426432
.L2063:
	mov.l	.L2141,r1
	mov.l	r1,@(32,r8)
	add	#-4,r4
	mov.l	.L2142,r1
	mov.l	r4,@(60,r8)
	mov.l	r1,@r8
	mov.l	.L2143,r1
	mov.l	.L2144,r5
	mov.l	r1,@(4,r8)
	mov	#-16,r1
	and	r1,r10
	mov.l	.L2154,r1
	jsr	@r1
	nop
	mov.l	.L2146,r1
	mov.l	r1,@(0,r9)
	mov.l	.L2147,r1
	mov.l	r1,@(4,r9)
	bra	.L2071
	mov	#52,r1
.L2070:
	mov.l	.L2148,r1
	mov.l	r1,@(32,r8)
	add	#-4,r4
	mov.l	.L2154,r1
	jsr	@r1
	mov.l	r4,@(60,r8)
	mov.l	.L2150,r1
	mov.l	r1,@(0,r9)
	mov.l	.L2151,r1
	mov.l	r1,@(4,r9)
	bra	.L2071
	mov	#28,r1
.L2068:
	mov.l	.L2165,r0
	jsr	@r0
	mov.l	@(60,r8),r4
	mov.l	@(60,r8),r1
	mov.l	r0,@(0,r9)
	add	#4,r1
	mov.l	r1,@(60,r8)
	mov	#10,r1
	bra	.L2071
	mov.l	r11,@(4,r9)
.L2069:
	mov.l	.L2153,r1
	mov.l	.L2154,r11
	mov.l	.L2155,r4
	mov.l	r1,@r8
	mov.l	.L2156,r1
	mov.l	r4,@(32,r8)
	mov.l	.L2157,r5
	jsr	@r11
	mov.l	r1,@(36,r8)
	mov.l	@(32,r8),r4
	mov.l	.L2162,r5
	jsr	@r11
	add	#4,r4
	mov.l	@(32,r8),r4
	mov.l	.L2163,r5
	jsr	@r11
	add	#8,r4
	mov.l	@(32,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#12,r4
	mov.l	.L2160,r12
	mov.l	@(28,r8),r5
	mov.l	@(32,r8),r4
	extu.w	r5,r5
	jsr	@r12
	add	#16,r4
	mov.l	@(32,r8),r4
	mov	#0,r5
	jsr	@r12
	add	#18,r4
	mov.l	@(32,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#20,r4
	mov.l	@(32,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#24,r4
	mov.l	@(32,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#28,r4
	mov.l	@(32,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#32,r4
	mov.l	@(32,r8),r4
	mov.l	@r8,r5
	jsr	@r11
	add	#36,r4
	mov.l	@(32,r8),r4
	mov.l	@(36,r8),r5
	jsr	@r11
	add	#40,r4
	mov.l	.L2161,r5
	jsr	@r11
	mov.l	@(36,r8),r4
	mov.l	@(36,r8),r4
	mov.l	.L2162,r5
	jsr	@r11
	add	#4,r4
	mov.l	@(36,r8),r4
	mov.l	.L2163,r5
	jsr	@r11
	add	#8,r4
	mov.l	@(36,r8),r4
	mov.l	.L2164,r5
	jsr	@r11
	add	#12,r4
	mov.l	@(28,r8),r5
	mov.l	@(36,r8),r4
	extu.w	r5,r5
	jsr	@r12
	add	#16,r4
	mov.l	@(36,r8),r4
	mov	#0,r5
	jsr	@r12
	add	#18,r4
	mov.l	@(36,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#20,r4
	mov.l	@(36,r8),r4
	mov.l	@(28,r8),r5
	jsr	@r11
	add	#24,r4
	mov.l	@(36,r8),r4
	mov.l	@(28,r8),r12
	add	#28,r4
	jsr	@r11
	mov	r12,r5
	tst	r12,r12
	movt	r0
	mov	#-16,r1
	shll	r12
	and	r10,r1
	movt	r10
	shll2	r10
	add	r10,r10
	or	r1,r10
	shll2	r0
	or	r0,r10
	mov.l	.L2165,r0
	jsr	@r0
	mov.l	@(60,r8),r4
	mov.l	@(60,r8),r1
	mov.l	r0,@(0,r9)
	add	#4,r1
	mov.l	r1,@(60,r8)
	mov.l	.L2166,r1
	mov.l	r1,@(4,r9)
	mov.w	.L2167,r1
.L2071:
	mov	r10,r0
.L2189:
	mov.l	.L2168,r3
	mov.w	r0,@(8,r9)
	mov	#1,r0
	mov.l	@(52,r3),r2
	sub	r1,r2
	mov.l	r2,@(52,r3)
.L2052:
	lds.l	@r15+,pr
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L2167:
	.short	354
.L2169:
	.align 2
.L2141:
	.long	1658752
.L2142:
	.long	1661312
.L2143:
	.long	436962
.L2144:
	.long	426458
.L2154:
	.long	_fw4.lto_priv.163
.L2146:
	.long	422860
.L2147:
	.long	426452
.L2148:
	.long	1658816
.L2150:
	.long	422994
.L2151:
	.long	426464
.L2165:
	.long	_fr4.lto_priv.160
.L2153:
	.long	436272
.L2155:
	.long	1659136
.L2156:
	.long	1662144
.L2157:
	.long	452140
.L2162:
	.long	25165824
.L2163:
	.long	8388608
.L2160:
	.long	_fw2.lto_priv.162
.L2161:
	.long	451906
.L2164:
	.long	608962
.L2166:
	.long	426602
.L2168:
	.long	_cpu+188
	.size	_fp416.lto_priv.305, .-_fp416.lto_priv.305
	.section	.text.er10_operand,"ax",@progbits
	.align 1
	.type	_er10_operand, @function
_er10_operand:
	mov.l	r8,@-r15
	mov	r5,r1
	mov.l	r9,@-r15
	shlr2	r1
	shlr	r1
	mov	r6,r0
	mov.l	r10,@-r15
	cmp/eq	#4,r0
	mov	#7,r2
	and	r5,r2
	mov.l	.L2313,r3
	addc	r5,r5
	mov.l	r11,@-r15
	mov	r5,r0
	shll2	r0
	mov.l	r12,@-r15
	mov	r4,r8
	mov.l	@(r0,r3),r3
	mov	r1,r0
	sts.l	pr,@-r15
	tst	#6,r0
	mov.l	r3,@(12,r4)
	mov.l	.L2314,r9
	bt.s	.L2296
	add	#-8,r15
	mov	r2,r3
	shll2	r3
	add	r9,r3
	mov.l	@(32,r3),r10
	add	#-3,r1
	mov	#4,r3
	cmp/hi	r3,r1
	bf	.L2297
.L2291:
	mov.l	r10,@r8
.L2203:
	mov	r6,r0
	cmp/eq	#1,r0
	bt.s	.L2249
	mov	r10,r0
	tst	#1,r0
	bf.s	.L2416
	mov	#0,r0
.L2249:
	mov.l	.L2315,r1
	mov.l	.L2316,r2
	and	r10,r1
	cmp/hi	r2,r1
	bt.s	.L2298
	mov.l	@(32,r15),r0
	cmp/eq	#2,r0
	bt.s	.L2416
	mov	#0,r0
	mov.l	.L2317,r2
	sub	r6,r2
	cmp/hi	r2,r1
	bf	.L2194
.L2416:
	add	#8,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L2297:
	mova	.L2197,r0
	add	r1,r1
	mov.w	@(r0,r1),r1
	braf	r1
	nop
.L2198:
.L2318:
	.align 2
.L2313:
	.long	_er11_metadata
.L2314:
	.long	_cpu
.L2315:
	.long	16777215
.L2316:
	.long	1654783
.L2317:
	.long	1048576
	.align 2
.L2197:
	.word	.L2202-.L2198
	.word	.L2201-.L2198
	.word	.L2200-.L2198
	.word	.L2199-.L2198
	.word	.L2196-.L2198
	.align 1
.L2296:
	tst	r1,r1
	bf.s	.L2192
	mov	r2,r0
	shll2	r0
	mov.l	@(r0,r9),r1
.L2294:
	mov.l	r1,@(4,r8)
.L2194:
	mov.b	@(12,r8),r0
	cmp/eq	#2,r0
	bt	.L2299
.L2253:
	mov.l	@(4,r8),r3
.L2262:
	mov	r6,r0
.L2417:
	cmp/eq	#4,r0
	bt	.L2263
	cmp/eq	#2,r0
	bf	.L2412
	bra	.L2300
	extu.w	r3,r3
.L2412:
	extu.b	r3,r3
.L2263:
	mov.l	r3,@(4,r8)
.L2414:
	mov	#1,r0
.L2190:
	add	#8,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L2192:
	shll2	r2
	add	r9,r2
	bra	.L2294
	mov.l	@(32,r2),r1
	.align 1
.L2299:
	mov.l	@r8,r10
	mov.l	.L2319,r1
	mov.l	.L2320,r2
	and	r10,r1
	cmp/hi	r2,r1
	bt.s	.L2266
	mov	r6,r0
	cmp/eq	#1,r0
	bf.s	.L2411
	cmp/eq	#2,r0
	bra	.L2301
	mov	r10,r4
.L2411:
	bf.s	.L2410
	mov	r10,r4
	bra	.L2302
	nop
.L2410:
	mov.l	.L2321,r0
	jsr	@r0
	mov.l	r6,@r15
	mov.l	@r15,r6
	mov	r0,r3
.L2259:
	mov.b	@(14,r8),r0
	tst	r0,r0
	bt.s	.L2417
	mov	r6,r0
	mov.b	@(13,r8),r0
.L2415:
	mov.l	@(8,r8),r2
	extu.b	r0,r1
	shll2	r1
	add	r1,r9
	bra	.L2262
	mov.l	r2,@(32,r9)
	.align 1
.L2298:
	mov.l	.L2322,r2
	sub	r6,r2
	cmp/hi	r2,r1
	bt.s	.L2416
	mov	#0,r0
	mov.b	@(12,r8),r0
	cmp/eq	#2,r0
	bf	.L2253
	.align 1
.L2266:
	mov.w	.L2323,r1
	mov.l	.L2324,r0
	and	r10,r1
	add	r0,r1
	mov	r6,r0
	cmp/eq	#1,r0
	bf.s	.L2409
	cmp/eq	#2,r0
	bra	.L2303
	mov.b	@r1,r0
.L2409:
	mov.w	@r1,r0
	bf.s	.L2393
	extu.w	r0,r3
	bra	.L2413
	mov.b	@(14,r8),r0
.L2393:
	mov	r0,r2
	mov.w	@(2,r1),r0
	shll16	r2
	extu.w	r0,r3
	bra	.L2259
	or	r2,r3
	.align 1
.L2200:
	mov.l	@r7,r11
	mov.l	.L2327,r2
	mov	r11,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bf	.L2408
	bra	.L2208
	nop
.L2408:
	mov.w	.L2328,r0
	and	r11,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
	exts.w	r1,r1
.L2292:
	add	r10,r1
.L2293:
	mov.l	r1,@r8
	mov.l	@r7,r1
	add	#2,r1
	mov.l	r1,@r7
	bra	.L2203
	mov.l	@r8,r10
	.align 1
.L2201:
	mov	r6,r0
	cmp/eq	#1,r0
	bf.s	.L2273
	mov	r2,r0
	cmp/eq	#7,r0
	bf.s	.L2273
	mov	#2,r1
.L2206:
	sub	r1,r10
	mov.l	r10,@r8
	bra	.L2203
	mov.l	r10,@(8,r8)
	.align 1
.L2202:
	mov	r6,r0
	cmp/eq	#1,r0
	bf.s	.L2272
	mov.l	r10,@r4
	mov	r2,r0
	cmp/eq	#7,r0
	bf.s	.L2272
	mov	#2,r1
	add	r10,r1
	bra	.L2203
	mov.l	r1,@(8,r8)
	.align 1
.L2199:
	mov.l	@r7,r11
	mov.l	.L2327,r2
	mov	r11,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bf	.L2407
	bra	.L2211
	nop
.L2407:
	mov.w	.L2328,r0
	and	r11,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L2212:
	add	#2,r11
	mov.l	r11,@r7
.L2214:
	mov	r1,r0
	shlr8	r0
	mov.l	.L2329,r2
	shlr2	r0
	shlr2	r0
	and	#7,r0
	tst	r2,r1
	bt.s	.L2246
	shll2	r0
	add	r9,r0
	mov.l	@(32,r0),r2
.L2247:
	mov.w	.L2330,r3
	tst	r3,r1
	bf	.L2248
	exts.w	r2,r2
.L2248:
	exts.b	r1,r1
	add	r1,r10
	bra	.L2291
	add	r2,r10
	.align 1
.L2196:
	mov	#4,r1
	cmp/hi	r1,r2
	bf.s	.L2406
	mov	#0,r0
	bra	.L2190
	nop
.L2406:
	mova	.L2217,r0
	add	r2,r2
	mov.w	@(r0,r2),r2
	braf	r2
	nop
.L2218:
	.align 1
.L2323:
	.short	16383
.L2328:
	.short	2047
.L2330:
	.short	2048
.L2331:
	.align 2
.L2319:
	.long	16777215
.L2320:
	.long	1654783
.L2321:
	.long	_fr4.lto_priv.160
.L2322:
	.long	1671168
.L2324:
	.long	_board+32800
.L2327:
	.long	_er_pages
.L2329:
	.long	32768
	.align 2
.L2217:
	.word	.L2222-.L2218
	.word	.L2221-.L2218
	.word	.L2220-.L2218
	.word	.L2219-.L2218
	.word	.L2216-.L2218
	.align 1
.L2300:
	bra	.L2414
	mov.l	r3,@(4,r8)
	.align 1
.L2303:
	extu.b	r0,r3
.L2256:
	mov.b	@(14,r8),r0
.L2413:
	tst	r0,r0
	bt	.L2405
	bra	.L2415
	mov.b	@(13,r8),r0
.L2405:
	bra	.L2414
	mov.l	r3,@(4,r8)
	.align 1
.L2246:
	bra	.L2247
	mov.l	@(r0,r9),r2
	.align 1
.L2272:
	mov	r6,r1
	add	r10,r1
	bra	.L2203
	mov.l	r1,@(8,r8)
	.align 1
.L2273:
	bra	.L2206
	mov	r6,r1
	.align 1
.L2219:
	mov.l	@r7,r2
	mov.l	.L2341,r3
	mov	r2,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r3),r1
	tst	r1,r1
	bf.s	.L2404
	mov	r2,r10
	bra	.L2235
	nop
.L2404:
	mov.w	.L2342,r0
	and	r2,r0
	mov.w	@(r0,r1),r1
	add	#2,r2
	extu.w	r1,r1
	bra	.L2214
	mov.l	r2,@r7
	.align 1
.L2220:
	mov.l	@r7,r10
	mov.l	.L2341,r2
	mov	r10,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bf	.L2403
	bra	.L2232
	nop
.L2403:
	mov.w	.L2342,r0
	and	r10,r0
	mov.w	@(r0,r1),r2
	extu.w	r2,r2
	bra	.L2292
	exts.w	r2,r1
	.align 1
.L2221:
	mov.l	@r7,r2
	mov.l	.L2341,r11
	mov	r2,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r11),r1
	tst	r1,r1
	bf.s	.L2402
	mov	r2,r10
	bra	.L2226
	nop
.L2402:
	mov.w	.L2342,r0
	and	r2,r0
	mov.w	@(r0,r1),r10
	extu.w	r10,r10
.L2227:
	mov	r2,r12
	add	#2,r12
	mov	r12,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r11),r1
	tst	r1,r1
	bf.s	.L2401
	shll16	r10
	bra	.L2229
	nop
.L2401:
	mov.w	.L2342,r0
	and	r12,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L2230:
	or	r1,r10
	mov.l	r10,@r8
	mov.l	@r7,r1
	add	#4,r1
	mov.l	r1,@r7
	bra	.L2203
	mov.l	@r8,r10
	.align 1
.L2222:
	mov.l	@r7,r10
	mov.l	.L2341,r2
	mov	r10,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bf	.L2400
	bra	.L2223
	nop
.L2400:
	mov.w	.L2342,r0
	and	r10,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
	bra	.L2293
	exts.w	r1,r1
	.align 1
.L2216:
	mov.l	@(32,r15),r0
	cmp/eq	#1,r0
	bt	.L2399
	bra	.L2416
	mov	#0,r0
.L2399:
	mov.l	@r7,r10
	mov.l	.L2341,r11
	mov	r10,r2
	shlr8	r2
	shlr	r2
	shlr2	r2
	mov	r2,r0
	shll2	r0
	mov.l	@(r0,r11),r1
	tst	r1,r1
	bf	.L2398
	bra	.L2239
	nop
.L2398:
	mov.w	.L2342,r0
	and	r10,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L2240:
	mov.l	r1,@(4,r8)
	mov	r6,r0
	mov.l	@r7,r4
	cmp/eq	#4,r0
	add	#2,r4
	bf.s	.L2397
	mov.l	r4,@r7
	bra	.L2304
	mov	r4,r0
.L2397:
	cmp/eq	#2,r0
	bf	.L2396
	bra	.L2271
	nop
.L2396:
	mov.w	.L2343,r2
	bra	.L2294
	and	r2,r1
	.align 1
.L2302:
	mov.l	.L2344,r0
	jsr	@r0
	mov.l	r6,@r15
	mov	r0,r3
	bra	.L2256
	mov.l	@r15,r6
	.align 1
.L2301:
	mov.l	.L2345,r0
	jsr	@r0
	mov.l	r6,@r15
	mov	r0,r3
	bra	.L2256
	mov.l	@r15,r6
	.align 1
.L2211:
	mov.w	.L2354,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r0
	tst	r0,r0
	bt.s	.L2305
	mov	r11,r2
.L2213:
	mov.w	.L2355,r1
	and	r1,r11
	mov.w	@(r0,r11),r1
	mov	r2,r11
	bra	.L2212
	extu.w	r1,r1
	.align 1
.L2208:
	mov.w	.L2354,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bt	.L2306
.L2210:
	mov.w	.L2355,r0
	and	r11,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
	bra	.L2292
	exts.w	r1,r1
	.align 1
.L2305:
	mov.l	.L2351,r0
	mov.l	r6,@r15
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov.l	@(4,r15),r7
	mov.l	@r15,r6
	bra	.L2213
	mov.l	@r7,r2
	.align 1
.L2306:
	mov.l	.L2351,r0
	mov.l	r6,@r15
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov	r0,r1
	mov.l	@(4,r15),r7
	bra	.L2210
	mov.l	@r15,r6
	.align 1
.L2229:
	mov.w	.L2354,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r11),r0
	tst	r0,r0
	bf	.L2231
	bra	.L2307
	mov.l	r6,@r15
.L2231:
	mov.w	.L2355,r1
	mov	r12,r2
	and	r1,r2
	mov.w	@(r0,r2),r1
	bra	.L2230
	extu.w	r1,r1
	.align 1
.L2226:
	mov.w	.L2354,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r11),r0
	tst	r0,r0
	bt	.L2308
.L2228:
	mov.w	.L2355,r1
	and	r1,r10
	mov.w	@(r0,r10),r10
	bra	.L2227
	extu.w	r10,r10
	.align 1
.L2342:
	.short	2047
.L2343:
	.short	255
.L2354:
	.short	511
.L2355:
	.short	2046
.L2356:
	.align 2
.L2341:
	.long	_er_pages
.L2344:
	.long	_fr2.lto_priv.159
.L2345:
	.long	_fr1.lto_priv.158
.L2351:
	.long	_er_unpack_page
	.align 1
.L2235:
	mov.w	.L2365,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r3),r0
	tst	r0,r0
	bt	.L2309
.L2237:
	mov.w	.L2366,r1
	add	#2,r2
	and	r10,r1
	mov.w	@(r0,r1),r1
	mov.l	r2,@r7
	bra	.L2214
	extu.w	r1,r1
	.align 1
.L2304:
	shlr8	r0
	shlr	r0
	shlr2	r0
	shll2	r0
	mov	r1,r10
	mov.l	@(r0,r11),r1
	tst	r1,r1
	bt.s	.L2243
	shll16	r10
	mov.w	.L2359,r0
	and	r4,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L2244:
	or	r10,r1
	mov.l	r1,@(4,r8)
	mov.l	@r7,r1
	add	#2,r1
	bra	.L2194
	mov.l	r1,@r7
	.align 1
.L2223:
	mov.w	.L2365,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bt	.L2310
.L2225:
	mov.w	.L2366,r0
	and	r10,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
	bra	.L2293
	exts.w	r1,r1
	.align 1
.L2232:
	mov.w	.L2365,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r0
	tst	r0,r0
	bt	.L2311
.L2234:
	mov.w	.L2366,r1
	and	r10,r1
	mov.w	@(r0,r1),r2
	extu.w	r2,r2
	bra	.L2292
	exts.w	r2,r1
	.align 1
.L2271:
	mov.l	.L2364,r2
	bra	.L2294
	and	r2,r1
	.align 1
.L2239:
	mov.w	.L2365,r4
	and	r2,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r11),r0
	tst	r0,r0
	bt	.L2312
.L2241:
	mov.w	.L2366,r1
	and	r1,r10
	mov.w	@(r0,r10),r1
	bra	.L2240
	extu.w	r1,r1
	.align 1
.L2308:
	mov.l	.L2373,r0
	mov.l	r6,@r15
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov.l	@(4,r15),r7
	mov.l	@r15,r6
	bra	.L2228
	mov.l	@r7,r2
	.align 1
.L2311:
	mov.l	.L2373,r0
	mov.l	r6,@r15
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov.l	@(4,r15),r7
	bra	.L2234
	mov.l	@r15,r6
	.align 1
.L2307:
	mov.l	.L2373,r0
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov.l	@(4,r15),r7
	bra	.L2231
	mov.l	@r15,r6
	.align 1
.L2309:
	mov.l	.L2373,r0
	mov.l	r6,@r15
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov.l	@(4,r15),r7
	mov.l	@r15,r6
	bra	.L2237
	mov.l	@r7,r2
	.align 1
.L2243:
	mov.l	.L2371,r0
	mov.l	r6,@r15
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov	r0,r1
	mov.l	@(4,r15),r7
	bra	.L2244
	mov.l	@r15,r6
	.align 1
.L2310:
	mov.l	.L2373,r0
	mov.l	r6,@r15
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov	r0,r1
	mov.l	@(4,r15),r7
	bra	.L2225
	mov.l	@r15,r6
	.align 1
.L2312:
	mov.l	.L2373,r0
	mov.l	r6,@r15
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov.l	@(4,r15),r7
	bra	.L2241
	mov.l	@r15,r6
	.align 1
.L2365:
	.short	511
.L2366:
	.short	2046
.L2359:
	.short	2047
.L2374:
	.align 2
.L2364:
	.long	65535
.L2373:
	.long	_er_unpack_page
.L2371:
	.long	_er_rom16.lto_priv.154
	.size	_er10_operand, .-_er10_operand
	.section	.text.er09_ea,"ax",@progbits
	.align 1
	.type	_er09_ea, @function
_er09_ea:
	mov.l	r8,@-r15
	mov	r5,r1
	shlr2	r1
	mov.l	r9,@-r15
	shlr	r1
	mov	r6,r0
	cmp/eq	#4,r0
	mov	#7,r2
	mov.l	r10,@-r15
	and	r5,r2
	mov.l	.L2513,r3
	addc	r5,r5
	mov	r5,r0
	mov.l	r11,@-r15
	shll2	r0
	mov.l	@(r0,r3),r3
	mov	r1,r0
	sts.l	pr,@-r15
	tst	#6,r0
	add	#-8,r15
	mov.l	r3,@(12,r4)
	mov	r4,r8
	bt.s	.L2499
	mov.l	@(32,r15),r9
	mov.l	@(28,r15),r0
	cmp/eq	r2,r0
	bt.s	.L2480
	mov	r2,r3
	mov.l	.L2514,r5
	shll2	r3
	add	r5,r3
	mov.l	@(32,r3),r10
	add	#-3,r1
	mov	#4,r3
	cmp/hi	r3,r1
	bf	.L2500
.L2424:
	mov.l	r10,@r8
	.align 1
.L2432:
	mov.l	@(36,r15),r0
	tst	r0,r0
	bt.s	.L2418
	mov	#1,r0
	mov.l	@r8,r2
	mov	r6,r0
	mov.l	.L2515,r1
	cmp/eq	#1,r0
	bt.s	.L2477
	and	r2,r1
	mov	r2,r0
	tst	#1,r0
	bf	.L2572
.L2477:
	mov.l	.L2516,r2
	cmp/hi	r2,r1
	bt	.L2501
.L2479:
	mov.l	@(36,r15),r0
	cmp/eq	#2,r0
	bf	.L2580
.L2572:
	bra	.L2593
	mov	#0,r0
.L2580:
	mov.l	.L2517,r2
	sub	r6,r2
	cmp/hs	r1,r2
	movt	r0
.L2418:
	add	#8,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L2480:
	add	#-3,r1
	mov	#4,r3
	cmp/hi	r3,r1
	bt.s	.L2424
	mov	r9,r10
.L2500:
	mova	.L2426,r0
	add	r1,r1
	mov.w	@(r0,r1),r1
	braf	r1
	nop
.L2427:
.L2518:
	.align 2
.L2513:
	.long	_er11_metadata
.L2514:
	.long	_cpu
.L2515:
	.long	16777215
.L2516:
	.long	1654783
.L2517:
	.long	1048576
	.align 2
.L2426:
	.word	.L2431-.L2427
	.word	.L2430-.L2427
	.word	.L2429-.L2427
	.word	.L2428-.L2427
	.word	.L2425-.L2427
	.align 1
.L2499:
	tst	r1,r1
	bt.s	.L2502
	mov	r2,r0
	mov.l	@(28,r15),r0
	cmp/eq	r2,r0
	bt.s	.L2421
	shll2	r2
	mov.l	.L2527,r0
	add	r0,r2
	mov.l	@(32,r2),r9
.L2421:
	mov	#1,r0
	mov.l	r9,@(4,r8)
.L2503:
	add	#8,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L2502:
	mov.l	.L2527,r1
	shll2	r0
	mov.l	@(r0,r1),r9
	mov	#1,r0
	bra	.L2503
	mov.l	r9,@(4,r8)
	.align 1
.L2501:
	mov.l	.L2521,r2
	sub	r6,r2
	cmp/hi	r2,r1
	bt.s	.L2479
	mov	#1,r0
.L2575:
	bra	.L2418
	nop
	.align 1
.L2429:
	mov.l	@r7,r9
	mov.l	.L2524,r2
	mov	r9,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bf	.L2591
	bra	.L2437
	nop
.L2591:
	mov.w	.L2525,r0
	and	r9,r0
	mov.w	@(r0,r1),r9
	extu.w	r9,r9
.L2438:
	exts.w	r9,r9
	add	r9,r10
	mov.l	r10,@r8
	mov.l	@r7,r1
	add	#2,r1
	bra	.L2432
	mov.l	r1,@r7
	.align 1
.L2430:
	mov	r6,r0
	cmp/eq	#1,r0
	bf	.L2489
	mov	r2,r0
	cmp/eq	#7,r0
	bf.s	.L2489
	mov	#2,r1
.L2435:
	sub	r1,r10
	mov.l	r10,@r8
	bra	.L2432
	mov.l	r10,@(8,r8)
	.align 1
.L2431:
	mov	r6,r0
	cmp/eq	#1,r0
	bf.s	.L2488
	mov.l	r10,@r8
	mov	r2,r0
	cmp/eq	#7,r0
	bf.s	.L2488
	mov	#2,r9
	add	r9,r10
	bra	.L2432
	mov.l	r10,@(8,r8)
	.align 1
.L2428:
	mov.l	@r7,r11
	mov.l	.L2524,r2
	mov	r11,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bf	.L2590
	bra	.L2440
	nop
.L2590:
	mov.w	.L2525,r0
	and	r11,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L2441:
	add	#2,r11
	mov.l	r11,@r7
.L2443:
	mov	r1,r0
	mov.l	.L2526,r2
	shlr8	r0
	shlr2	r0
	shlr2	r0
	mov	#7,r3
	tst	r2,r1
	bt.s	.L2474
	and	r0,r3
	mov.l	@(28,r15),r0
	cmp/eq	r3,r0
	bt	.L2475
	mov.l	.L2527,r2
	mov	r3,r0
	shll2	r0
	add	r2,r0
	mov.l	@(32,r0),r9
.L2475:
	mov.w	.L2528,r2
	tst	r2,r1
	bf	.L2476
	exts.w	r9,r9
.L2476:
	exts.b	r1,r1
	add	r1,r10
	add	r10,r9
	bra	.L2432
	mov.l	r9,@r8
	.align 1
.L2425:
	mov	#4,r1
	cmp/hi	r1,r2
	bt.s	.L2575
	mov	#0,r0
	mova	.L2445,r0
	add	r2,r2
	mov.w	@(r0,r2),r2
	braf	r2
	nop
.L2446:
	.align 1
.L2525:
	.short	2047
.L2528:
	.short	2048
.L2529:
	.align 2
.L2527:
	.long	_cpu
.L2521:
	.long	1671168
.L2524:
	.long	_er_pages
.L2526:
	.long	32768
	.align 2
.L2445:
	.word	.L2450-.L2446
	.word	.L2449-.L2446
	.word	.L2448-.L2446
	.word	.L2447-.L2446
	.word	.L2444-.L2446
	.align 1
.L2478:
	.align 1
.L2593:
	add	#8,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L2474:
	mov.l	.L2530,r2
	mov	r3,r0
	shll2	r0
	bra	.L2475
	mov.l	@(r0,r2),r9
	.align 1
.L2488:
	mov	r6,r9
	add	r9,r10
	bra	.L2432
	mov.l	r10,@(8,r8)
	.align 1
.L2489:
	bra	.L2435
	mov	r6,r1
	.align 1
.L2447:
	mov.l	@r7,r2
	mov.l	.L2540,r3
	mov	r2,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r3),r1
	tst	r1,r1
	bf.s	.L2589
	mov	r2,r10
	bra	.L2463
	nop
.L2589:
	mov.w	.L2551,r0
	and	r2,r0
	mov.w	@(r0,r1),r1
	add	#2,r2
	extu.w	r1,r1
	bra	.L2443
	mov.l	r2,@r7
	.align 1
.L2448:
	mov.l	@r7,r9
	mov.l	.L2540,r2
	mov	r9,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bf	.L2588
	bra	.L2460
	nop
.L2588:
	mov.w	.L2551,r0
	and	r9,r0
	mov.w	@(r0,r1),r2
	extu.w	r2,r2
.L2461:
	exts.w	r2,r1
	add	r9,r1
	mov.l	r1,@r8
	mov.l	@r7,r1
	add	#2,r1
	bra	.L2432
	mov.l	r1,@r7
	.align 1
.L2449:
	mov.l	@r7,r2
	mov.l	.L2540,r10
	mov	r2,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r10),r1
	tst	r1,r1
	bf.s	.L2587
	mov	r2,r9
	bra	.L2454
	nop
.L2587:
	mov.w	.L2551,r0
	and	r2,r0
	mov.w	@(r0,r1),r9
	extu.w	r9,r9
.L2455:
	mov	r2,r11
	add	#2,r11
	mov	r11,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r10),r1
	tst	r1,r1
	bf.s	.L2586
	shll16	r9
	bra	.L2457
	nop
.L2586:
	mov.w	.L2551,r0
	and	r11,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L2458:
	or	r1,r9
	mov.l	r9,@r8
	mov.l	@r7,r1
	add	#4,r1
	bra	.L2432
	mov.l	r1,@r7
	.align 1
.L2450:
	mov.l	@r7,r9
	mov.l	.L2540,r2
	mov	r9,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bt	.L2451
	mov.w	.L2551,r0
	and	r9,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L2452:
	exts.w	r1,r1
	mov.l	r1,@r8
	mov.l	@r7,r1
	add	#2,r1
	bra	.L2432
	mov.l	r1,@r7
	.align 1
.L2444:
	mov.l	@(36,r15),r0
	cmp/eq	#1,r0
	bt	.L2592
	bra	.L2478
	mov	#0,r0
.L2592:
	mov.l	@r7,r9
	mov.l	.L2540,r10
	mov	r9,r2
	shlr8	r2
	shlr	r2
	shlr2	r2
	mov	r2,r0
	shll2	r0
	mov.l	@(r0,r10),r1
	tst	r1,r1
	bf	.L2585
	bra	.L2467
	nop
.L2585:
	mov.w	.L2551,r0
	and	r9,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L2468:
	mov.l	r1,@(4,r8)
	mov	r6,r0
	mov.l	@r7,r4
	cmp/eq	#4,r0
	add	#2,r4
	bt.s	.L2504
	mov.l	r4,@r7
	cmp/eq	#2,r0
	bf	.L2584
	bra	.L2485
	nop
.L2584:
	mov.w	.L2542,r2
	and	r2,r1
.L2594:
	mov.l	r1,@(4,r8)
	bra	.L2418
	mov	#1,r0
	.align 1
.L2437:
	mov.w	.L2549,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bt	.L2505
.L2439:
	mov.w	.L2550,r0
	and	r9,r0
	mov.w	@(r0,r1),r9
	bra	.L2438
	extu.w	r9,r9
	.align 1
.L2440:
	mov.w	.L2549,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r0
	tst	r0,r0
	bt.s	.L2506
	mov	r11,r2
.L2442:
	mov.w	.L2550,r1
	and	r1,r11
	mov.w	@(r0,r11),r1
	mov	r2,r11
	bra	.L2441
	extu.w	r1,r1
	.align 1
.L2505:
	mov.l	.L2548,r0
	mov.l	r6,@(4,r15)
	jsr	@r0
	mov.l	r7,@r15
	mov	r0,r1
	mov.l	@r15,r7
	bra	.L2439
	mov.l	@(4,r15),r6
	.align 1
.L2506:
	mov.l	.L2548,r0
	mov.l	r6,@(4,r15)
	jsr	@r0
	mov.l	r7,@r15
	mov.l	@r15,r7
	mov.l	@(4,r15),r6
	bra	.L2442
	mov.l	@r7,r2
	.align 1
.L2451:
	mov.w	.L2549,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bt	.L2507
.L2453:
	mov.w	.L2550,r0
	and	r9,r0
	mov.w	@(r0,r1),r1
	bra	.L2452
	extu.w	r1,r1
	.align 1
.L2504:
	mov	r4,r0
	shlr8	r0
	shlr	r0
	shlr2	r0
	shll2	r0
	mov	r1,r9
	mov.l	@(r0,r10),r1
	tst	r1,r1
	bt.s	.L2471
	shll16	r9
	mov.w	.L2551,r0
	and	r4,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L2472:
	or	r9,r1
	mov.l	r1,@(4,r8)
	mov	#1,r0
	mov.l	@r7,r1
	add	#2,r1
	bra	.L2418
	mov.l	r1,@r7
	.align 1
.L2551:
	.short	2047
.L2542:
	.short	255
.L2549:
	.short	511
.L2550:
	.short	2046
.L2552:
	.align 2
.L2530:
	.long	_cpu
.L2540:
	.long	_er_pages
.L2548:
	.long	_er_unpack_page
	.align 1
.L2463:
	mov.w	.L2562,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r3),r0
	tst	r0,r0
	bt	.L2508
.L2465:
	mov.w	.L2563,r1
	add	#2,r2
	and	r10,r1
	mov.w	@(r0,r1),r1
	mov.l	r2,@r7
	bra	.L2443
	extu.w	r1,r1
	.align 1
.L2457:
	mov.w	.L2562,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r10),r0
	tst	r0,r0
	bt	.L2509
.L2459:
	mov.w	.L2563,r1
	mov	r11,r2
	and	r1,r2
	mov.w	@(r0,r2),r1
	bra	.L2458
	extu.w	r1,r1
	.align 1
.L2460:
	mov.w	.L2562,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r0
	tst	r0,r0
	bt	.L2510
.L2462:
	mov.w	.L2563,r1
	and	r9,r1
	mov.w	@(r0,r1),r2
	bra	.L2461
	extu.w	r2,r2
	.align 1
.L2454:
	mov.w	.L2562,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r10),r0
	tst	r0,r0
	bt	.L2511
.L2456:
	mov.w	.L2563,r1
	and	r1,r9
	mov.w	@(r0,r9),r9
	bra	.L2455
	extu.w	r9,r9
	.align 1
.L2485:
	mov.l	.L2561,r2
	bra	.L2594
	and	r2,r1
	.align 1
.L2467:
	mov.w	.L2562,r4
	and	r2,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r10),r0
	tst	r0,r0
	bt	.L2512
.L2469:
	mov.w	.L2563,r1
	and	r1,r9
	mov.w	@(r0,r9),r1
	bra	.L2468
	extu.w	r1,r1
	.align 1
.L2511:
	mov.l	.L2570,r0
	mov.l	r6,@(4,r15)
	jsr	@r0
	mov.l	r7,@r15
	mov.l	@r15,r7
	mov.l	@(4,r15),r6
	bra	.L2456
	mov.l	@r7,r2
	.align 1
.L2507:
	mov.l	.L2570,r0
	mov.l	r6,@(4,r15)
	jsr	@r0
	mov.l	r7,@r15
	mov	r0,r1
	mov.l	@r15,r7
	bra	.L2453
	mov.l	@(4,r15),r6
	.align 1
.L2471:
	mov.l	.L2566,r0
	jsr	@r0
	mov.l	r7,@r15
	mov	r0,r1
	bra	.L2472
	mov.l	@r15,r7
	.align 1
.L2509:
	mov.l	.L2570,r0
	mov.l	r6,@(4,r15)
	jsr	@r0
	mov.l	r7,@r15
	mov.l	@r15,r7
	bra	.L2459
	mov.l	@(4,r15),r6
	.align 1
.L2508:
	mov.l	.L2570,r0
	mov.l	r6,@(4,r15)
	jsr	@r0
	mov.l	r7,@r15
	mov.l	@r15,r7
	mov.l	@(4,r15),r6
	bra	.L2465
	mov.l	@r7,r2
	.align 1
.L2510:
	mov.l	.L2570,r0
	mov.l	r6,@(4,r15)
	jsr	@r0
	mov.l	r7,@r15
	mov.l	@r15,r7
	bra	.L2462
	mov.l	@(4,r15),r6
	.align 1
.L2512:
	mov.l	.L2570,r0
	mov.l	r6,@(4,r15)
	jsr	@r0
	mov.l	r7,@r15
	mov.l	@r15,r7
	bra	.L2469
	mov.l	@(4,r15),r6
	.align 1
.L2562:
	.short	511
.L2563:
	.short	2046
.L2571:
	.align 2
.L2561:
	.long	65535
.L2570:
	.long	_er_unpack_page
.L2566:
	.long	_er_rom16.lto_priv.154
	.size	_er09_ea, .-_er09_ea
	.section	.text.er13_rom16.lto_priv.157,"ax",@progbits
	.align 1
	.global	_er13_rom16.lto_priv.157
	.hidden	_er13_rom16.lto_priv.157
	.type	_er13_rom16.lto_priv.157, @function
_er13_rom16.lto_priv.157:
	mov.l	r8,@-r15
	mov	r4,r8
	shll8	r4
	shll2	r4
	shll2	r4
	shlr16	r4
	add	r4,r4
	shlr8	r4
	mov.l	.L2599,r1
	mov	r4,r0
	sts.l	pr,@-r15
	shll2	r0
	mov.l	@(r0,r1),r0
	tst	r0,r0
	bt	.L2598
	mov.w	.L2602,r1
	and	r1,r8
	mov.w	@(r0,r8),r0
	extu.w	r0,r0
	lds.l	@r15+,pr
	rts	
	mov.l	@r15+,r8
	.align 1
.L2598:
	mov.l	.L2601,r0
	jsr	@r0
	nop
	mov.w	.L2602,r1
	and	r1,r8
	mov.w	@(r0,r8),r0
	extu.w	r0,r0
	lds.l	@r15+,pr
	rts	
	mov.l	@r15+,r8
	.align 1
.L2602:
	.short	2046
.L2603:
	.align 2
.L2599:
	.long	_er_pages
.L2601:
	.long	_er_unpack_page
	.size	_er13_rom16.lto_priv.157, .-_er13_rom16.lto_priv.157
	.section	.text.fp62.lto_priv.219,"ax",@progbits
	.align 1
	.global	_fp62.lto_priv.219
	.hidden	_fp62.lto_priv.219
	.type	_fp62.lto_priv.219, @function
_fp62.lto_priv.219:
	mov.l	.L2606,r1
	cmp/eq	r1,r4
	bf	.L2605
	mov.l	.L2607,r0
	jmp	@r0
	mov	#1,r5
.L2605:
	rts	
	mov	#0,r0
.L2608:
	.align 2
.L2606:
	.long	63798
.L2607:
	.long	_fill_longs.constprop.2
	.size	_fp62.lto_priv.219, .-_fp62.lto_priv.219
	.section	.text.er09_ready.lto_priv.179,"ax",@progbits
	.align 1
	.global	_er09_ready.lto_priv.179
	.hidden	_er09_ready.lto_priv.179
	.type	_er09_ready.lto_priv.179, @function
_er09_ready.lto_priv.179:
	mov.l	.L2627,r1
	cmp/hi	r1,r4
	bf.s	.L2625
	mov	#0,r6
.L2609:
	rts	
	mov	r6,r0
	.align 1
.L2625:
	mov.l	.L2628,r2
	mov.l	@(52,r2),r1
	cmp/pl	r1
	bf.s	.L2609
	mov	#1,r1
	mov.l	@(32,r2),r3
	and	r4,r1
	or	r3,r1
	tst	r1,r1
	bf.s	.L2609
	mov	r2,r1
	add	#-92,r1
	mov.b	@(4,r1),r0
	tst	r0,r0
	bf.s	.L2609
	mov	r2,r3
	add	#-108,r3
	mov.b	@(8,r3),r0
	tst	r0,r0
	bf	.L2609
	mov.b	@(5,r1),r0
	tst	r0,r0
	bf.s	.L2609
	mov	r2,r7
	add	#-124,r7
	mov.w	@(8,r7),r0
	cmp/pz	r0
	bf.s	.L2609
	extu.w	r0,r1
	mov	#7,r3
	shlr8	r1
	and	r3,r1
	mov.l	@(20,r7),r3
	cmp/gt	r1,r3
	bt	.L2609
	mov.l	@(56,r2),r1
	tst	r1,r1
	bf.s	.L2609
	add	#64,r2
	mov.l	@(0,r2),r1
	tst	r1,r1
	bf	.L2609
	mov.l	@(4,r2),r1
	tst	r1,r1
	bf	.L2609
	mov.l	@(8,r2),r1
	tst	r1,r1
	bf	.L2609
	mov.w	.L2629,r1
	cmp/eq	r1,r4
	bt.s	.L2626
	add	#10,r1
	mov.l	.L2630,r1
	cmp/eq	r1,r4
	bf.s	.L2609
	mov	#1,r6
	mov.l	@(4,r7),r2
	add	#8,r1
	mov	#-1,r0
	cmp/eq	r1,r2
	bra	.L2609
	negc	r0,r6
	.align 1
.L2626:
	mov.l	@(4,r7),r2
	mov	#-1,r0
	cmp/eq	r1,r2
	bra	.L2609
	negc	r0,r6
	.align 1
.L2629:
	.short	19814
.L2631:
	.align 2
.L2627:
	.long	1048566
.L2628:
	.long	_cpu+188
.L2630:
	.long	45508
	.size	_er09_ready.lto_priv.179, .-_er09_ready.lto_priv.179
	.section	.text.er_scale_resident_enabled.lto_priv.307,"ax",@progbits
	.align 1
	.global	_er_scale_resident_enabled.lto_priv.307
	.hidden	_er_scale_resident_enabled.lto_priv.307
	.type	_er_scale_resident_enabled.lto_priv.307, @function
_er_scale_resident_enabled.lto_priv.307:
	mov.l	.L2635,r1
	mov.l	@r1,r1
	tst	r1,r1
	bt	.L2634
	mov.l	.L2636,r2
	mov.l	@r2,r2
	cmp/eq	r1,r2
	rts	
	movt	r0
	.align 1
.L2634:
	rts	
	mov	#0,r0
.L2637:
	.align 2
.L2635:
	.long	_er13_overlay_executor
.L2636:
	.long	_er_scale_trusted_executor.lto_priv.339
	.size	_er_scale_resident_enabled.lto_priv.307, .-_er_scale_resident_enabled.lto_priv.307
	.global	___ashrsi3
	.section	.text.er09_run.lto_priv.309,"ax",@progbits
	.align 1
	.global	_er09_run.lto_priv.309
	.hidden	_er09_run.lto_priv.309
	.type	_er09_run.lto_priv.309, @function
_er09_run.lto_priv.309:
	mov.l	r8,@-r15
	mov.l	r9,@-r15
	mov.l	r10,@-r15
	mov.l	r11,@-r15
	mov.l	r12,@-r15
	mov.l	r13,@-r15
	mov.l	r14,@-r15
	mov.l	.L3369,r0
	sts.l	pr,@-r15
	add	#-100,r15
	jsr	@r0
	mov.l	r4,@(28,r15)
	mov	#0,r1
	tst	r0,r0
	bt.s	.L2925
	mov.l	r1,@(44,r15)
	mov.l	.L3385,r2
	add	#124,r2
	bra	.L2639
	mov.l	r2,@(48,r15)
.L2655:
	bt	.L2656
	bra	.L3357
	mov	r8,r5
.L2656:
	add	r2,r10
.L3725:
	mov	r10,r0
	tst	#1,r0
	bf	.L2659
	bra	.L3358
	mov	r8,r0
.L2659:
	mov.l	@(44,r15),r3
.L3728:
	tst	r3,r3
	bf	.L3626
.L2925:
	mov.w	.L3770,r14
	braf	r14
	mov	#0,r0
.L3770:
	.word .L2638-.L3770
.L3361:
	bf.s	.L2645
	mov.l	@(28,r15),r1
	mov	#7,r2
	shlr2	r3
	shlr	r1
	and	r2,r1
	mov.l	.L3371,r2
	mov	r1,r0
	mov.l	.L3372,r1
	shlr2	r3
	mov.b	@(r0,r2),r2
	mov	r3,r0
	mov.b	@(r0,r1),r1
	tst	r1,r2
	bt.s	.L3745
	mov.l	@(28,r15),r0
	mov.l	.L3373,r0
	jsr	@r0
	nop
	tst	r0,r0
	bt.s	.L3745
	mov.l	@(28,r15),r0
	mov.l	.L3374,r0
	jsr	@r0
	mov.l	@(28,r15),r4
	tst	r0,r0
	bt.s	.L3745
	mov.l	@(28,r15),r0
.L2915:
	mov.l	.L3385,r2
	mov.l	@(48,r15),r3
	mov.l	@(0,r2),r2
	mov.l	@(52,r3),r1
	cmp/pl	r1
	bf.s	.L3626
	mov.l	r2,@(28,r15)
	mov.l	.L3376,r1
	cmp/hi	r1,r2
	bt	.L3626
	mov	r2,r0
	tst	#1,r0
	bt	.L3686
.L3626:
	mov.w	.L3771,r1
	braf	r1
	nop
.L3771:
	.word .L2926-.L3771
.L3686:
	mov.l	.L3377,r1
	cmp/hi	r1,r2
	bt	.L3721
	mov.w	.L3772,r1
	braf	r1
	shlr2	r0
.L3772:
	.word .L3359-.L3772
.L3721:
	mov.l	@(28,r15),r0
	mov.l	.L3378,r2
	mov.w	.L3379,r1
	add	r0,r2
	cmp/hi	r1,r2
	bt	.L2920
	mov.w	.L3773,r2
	braf	r2
	mov	#47,r1
.L3773:
	.word .L3360-.L3773
.L2920:
	mov	#1,r2
.L3742:
	mov.l	r2,@(44,r15)
.L2639:
	mov.l	@(28,r15),r0
	mov.l	.L3380,r3
	mov.w	.L3381,r1
	add	r0,r3
	cmp/hi	r1,r3
	bf.s	.L3361
	tst	#1,r0
.L2645:
	mov.l	@(28,r15),r0
.L3745:
	mov.l	.L3388,r1
	shlr8	r0
	shlr	r0
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r1),r1
	tst	r1,r1
	bt.s	.L3362
	mov.l	@(28,r15),r2
	mov.w	.L3389,r0
	and	r2,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
	bra	.L2647
	mov.l	r1,@(32,r15)
.L3362:
	mov.l	.L3390,r0
	jsr	@r0
	mov.l	@(28,r15),r4
	mov.l	r0,@(32,r15)
.L2647:
	mov.l	@(32,r15),r9
	mov.l	@(28,r15),r8
.L2917:
	mov	r8,r4
	mov.l	.L3385,r6
	mov	#64,r0
	add	#2,r4
	mov.l	.L3386,r1
	mov.l	r4,@(r0,r15)
	and	r9,r1
	mov.w	@(8,r6),r0
	mov.w	.L3387,r7
	extu.w	r0,r0
	cmp/eq	r7,r1
	bt.s	.L3719
	mov.l	r0,@(28,r15)
	bra	.L2648
	mov	r9,r7
.L3719:
	mov.l	r9,@(32,r15)
	mov	r0,r9
	mov.l	@(32,r15),r0
	mov	r4,r2
	mov.l	r8,@(28,r15)
	shlr8	r0
	mov	#15,r8
	and	r0,r8
	mov.l	@(32,r15),r0
	tst	#255,r0
	extu.b	r0,r11
	bf.s	.L2650
	exts.b	r0,r10
	mov	r4,r0
	shlr8	r0
	shlr	r0
	mov.l	.L3388,r1
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r1),r1
	tst	r1,r1
	bt	.L2651
	mov.w	.L3389,r0
	and	r4,r0
	mov.w	@(r0,r1),r0
	bra	.L2652
	extu.w	r0,r0
.L2651:
	mov.l	.L3390,r0
	jsr	@r0
	mov.l	r4,@(24,r15)
	mov.l	@(24,r15),r2
.L2652:
	exts.w	r0,r10
	mov	#64,r0
	mov.l	@(r0,r15),r1
	add	#2,r1
	mov.l	r1,@(r0,r15)
.L2650:
	mov	r8,r0
	cmp/eq	#6,r0
	bf.s	.L2653
	cmp/eq	#7,r0
	mov	r9,r0
	tst	#4,r0
	bra	.L2654
	movt	r1
.L2653:
	bt	.L3718
	bra	.L2655
	cmp/eq	#1,r0
.L3718:
	mov	r9,r0
	tst	#4,r0
	mov	#-1,r1
	bra	.L2654
	negc	r1,r1
.L3357:
	mov.l	.L3391,r0
	mov.l	r2,@(24,r15)
	jsr	@r0
	mov	r9,r4
	tst	r0,r0
	bf.s	.L3631
	mov.l	@(24,r15),r2
	bra	.L3724
	tst	r11,r11
.L2654:
	tst	r1,r1
	bt	.L3717
.L3631:
	bra	.L3725
	add	r2,r10
.L3717:
	bra	.L2657
	tst	r11,r11
.L3358:
	cmp/eq	#1,r0
	bf.s	.L2936
	mov	#10,r8
	mov.l	.L3395,r1
	mov	#1,r6
	mov.l	.L3393,r0
	mov	#4,r5
	mov.l	@(60,r1),r8
	add	#-4,r8
	jsr	@r0
	mov	r8,r4
	tst	r0,r0
	bt	.L3632
	mov.l	.L3394,r1
	mov	#64,r0
	mov	r8,r4
	jsr	@r1
	mov.l	@(r0,r15),r5
	mov.l	.L3395,r3
	mov.l	r8,@(60,r3)
	mov	#18,r8
.L2936:
	mov	#64,r0
	mov.l	r10,@(r0,r15)
.L3633:
	mov.w	.L3774,r3
	braf	r3
	mov	#64,r0
.L3774:
	.word .L3726-.L3774
.L2657:
.L3724:
	bf.s	.L3633
	mov	#8,r8
	bra	.L3727
	mov	#12,r8
	.align 1
.L3379:
	.short	893
.L3381:
	.short	2177
.L3389:
	.short	2047
.L3387:
	.short	24576
.L3396:
	.align 2
.L3369:
	.long	_er09_ready.lto_priv.179
.L3385:
	.long	_cpu+64
.L3371:
	.long	_er_native_object_head_masks.lto_priv.313
.L3372:
	.long	_er_native_object_head_bits
.L3373:
	.long	_er_scale_resident_enabled.lto_priv.307
.L3374:
	.long	_er_native_objects
.L3376:
	.long	1048566
.L3377:
	.long	427007
.L3378:
	.long	-430066
.L3380:
	.long	-394512
.L3388:
	.long	_er_pages
.L3390:
	.long	_er_rom16.lto_priv.154
.L3386:
	.long	61440
.L3391:
	.long	_er09_condition
.L3395:
	.long	_cpu
.L3393:
	.long	_er09_span
.L3394:
	.long	_fw4.lto_priv.163
.L2648:
	shlr8	r7
	shlr2	r7
	shlr2	r7
	mov	r7,r0
	cmp/eq	#4,r0
	bf.s	.L3746
	mov	r9,r0
	mov.w	.L3397,r1
	cmp/eq	r1,r9
	bf.s	.L3714
	add	#4,r1
	mov.w	.L3775,r0
	braf	r0
	mov.l	r9,@(32,r15)
.L3775:
	.word .L3340-.L3775
.L3714:
	cmp/eq	r1,r9
	bf.s	.L2663
	mov	r9,r0
	mov.l	.L3404,r2
	mov	#0,r6
	mov.l	r9,@(32,r15)
	mov	#4,r5
	mov.l	@(28,r15),r9
	mov.l	.L3399,r0
	mov.l	r8,@(28,r15)
	mov.l	@(60,r2),r8
	jsr	@r0
	mov	r8,r4
	tst	r0,r0
	bt	.L3632
	mov.l	.L3400,r1
	mov.l	.L3401,r2
	and	r8,r1
	cmp/hi	r2,r1
	bf	.L3632
	mov.l	.L3402,r0
	jsr	@r0
	mov	r8,r4
	tst	#1,r0
	bt	.L3636
.L3632:
	bra	.L3728
	mov.l	@(44,r15),r3
.L3636:
	mov.l	.L3404,r3
	mov	#64,r4
	add	#4,r8
	add	r15,r4
	mov.l	r8,@(60,r3)
	mov	#16,r8
	mov.w	.L3776,r3
	braf	r3
	mov.l	r0,@(0,r4)
.L3776:
	.word .L2662-.L3776
.L2663:
.L3746:
	shlr2	r0
	shlr	r0
	mov	#7,r1
	mov	r0,r12
	and	r1,r12
	mov	r9,r1
	shlr8	r1
	mov	r9,r3
	mov	r7,r6
	shlr	r1
	shlr2	r3
	add	#-1,r6
	mov	#2,r2
	mov	#63,r5
	mov	#7,r10
	mov	#7,r11
	shlr2	r3
	mov.l	r0,@(40,r15)
	cmp/hi	r2,r6
	and	r9,r5
	and	r9,r10
	and	r1,r11
	bf.s	.L3713
	shlr2	r3
	bra	.L2664
	mov	#3,r14
.L3713:
	mov	r7,r0
	mov	#7,r14
	cmp/eq	#1,r0
	and	r3,r14
	bt.s	.L2665
	mov	#1,r13
	cmp/eq	#3,r0
	bt.s	.L2665
	mov	#2,r13
	mov	#4,r13
.L2665:
	mov	r13,r0
	cmp/eq	#1,r0
	mov	r14,r0
	movt	r7
	cmp/eq	#1,r0
	bf.s	.L3022
	tst	r7,r7
	bf	.L3637
.L3022:
	mov	r1,r0
	tst	#6,r0
	bt.s	.L3023
	mov	r14,r0
	cmp/eq	#7,r0
	bt	.L3637
.L3023:
	mov	r12,r0
	cmp/eq	#7,r0
	bf	.L3024
	mov	#4,r1
	cmp/hi	r1,r10
	bf	.L3024
.L3637:
	bra	.L3728
	mov.l	@(44,r15),r3
.L3024:
	mov	r3,r0
	mov	#6,r1
	tst	#6,r0
	bt.s	.L3712
	and	r3,r1
	bra	.L2669
	mov.l	@(40,r15),r0
.L3712:
	mov	r12,r0
	cmp/eq	#5,r0
	mov.l	r10,@(36,r15)
	mov	r11,r10
	mov	r13,r11
	mov	r14,r13
	movt	r14
	tst	r13,r13
	mov.l	r9,@(32,r15)
	mov.l	@(28,r15),r9
	mov.l	r8,@(28,r15)
	mov	r1,r8
	movt	r1
	tst	r7,r7
	bt.s	.L2670
	and	r1,r14
	tst	r14,r14
	bt.s	.L3747
	mov	r11,r0
	mov.l	@(36,r15),r1
	mov	r4,r0
	mov.l	.L3404,r3
	shll2	r1
	shlr8	r0
	add	r3,r1
	shlr	r0
	mov.l	.L3405,r3
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r3),r3
	tst	r3,r3
	bt.s	.L2671
	mov.l	@(32,r1),r1
	mov.w	.L3406,r0
	and	r4,r0
	mov.w	@(r0,r3),r0
	bra	.L2672
	extu.w	r0,r0
	.align 1
.L3397:
	.short	20081
.L3406:
	.short	2047
.L3407:
	.align 2
.L3404:
	.long	_cpu
.L3399:
	.long	_er09_span
.L3400:
	.long	16777215
.L3401:
	.long	1654783
.L3402:
	.long	_fr4.lto_priv.160
.L3405:
	.long	_er_pages
.L2671:
	mov.l	.L3426,r0
	mov.l	r1,@(20,r15)
	jsr	@r0
	mov.l	r5,@(12,r15)
	mov.l	@(12,r15),r5
	mov.l	@(20,r15),r1
.L2672:
	exts.w	r0,r0
	add	r1,r0
	mov.l	.L3419,r1
	mov.l	.L3420,r4
	and	r0,r1
	mov.w	.L3421,r2
	add	r4,r1
	cmp/hi	r2,r1
	bt.s	.L2670
	and	r2,r0
	mov.l	.L3412,r1
	mov.w	.L3413,r3
	mov.b	@(r0,r1),r1
	mov	r10,r0
	mov.l	.L3432,r10
	shll2	r0
	extu.b	r1,r1
	add	r0,r10
	mov.l	@r10,r2
	tst	r1,r1
	and	r3,r2
	or	r1,r2
	mov.l	r2,@r10
	mov	#-16,r2
	bf.s	.L2673
	and	r9,r2
	mov	#4,r8
.L2673:
	mov	r1,r0
.L3350:
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r9
	shll2	r9
	add	r9,r9
	or	r2,r9
	or	r8,r9
.L3351:
	mov	#64,r0
	mov.l	@(r0,r15),r1
	add	#2,r1
	mov.l	r1,@(r0,r15)
	mov	#12,r8
.L3727:
	mov.w	.L3777,r0
	braf	r0
	mov	#64,r0
.L3777:
	.word .L3726-.L3777
.L2670:
	mov	r11,r0
.L3747:
	cmp/eq	#2,r0
	bf.s	.L2674
	tst	r14,r14
	bt.s	.L3748
	mov.l	@(40,r15),r0
	mov.l	@(36,r15),r0
	mov.l	.L3432,r3
	shll2	r0
	mov.l	.L3416,r11
	add	r3,r0
	mov.l	@(32,r0),r8
	mov	#64,r0
	mov.l	@(r0,r15),r4
	mov	r4,r0
	shlr8	r0
	shlr	r0
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r11),r1
	tst	r1,r1
	bt	.L2675
	mov.w	.L3425,r0
	and	r4,r0
	mov.w	@(r0,r1),r0
	bra	.L2676
	extu.w	r0,r0
.L2675:
	mov.l	.L3426,r0
	jsr	@r0
	nop
.L2676:
	exts.w	r0,r0
	mov	r0,r3
	add	r8,r3
	mov	r3,r0
	mov	#1,r8
	tst	#1,r0
	bf.s	.L3640
	and	r3,r8
	mov.l	.L3419,r4
	mov.l	.L3420,r2
	and	r3,r4
	mov.w	.L3421,r1
	add	r4,r2
	cmp/hi	r1,r2
	bt.s	.L2677
	swap.w	r3,r1
	mov.w	.L3422,r0
	shlr	r4
	mov.l	.L3423,r1
	and	r0,r4
	mov.w	.L3424,r0
	add	r4,r0
	add	r0,r0
	mov.w	@(r0,r1),r0
	bra	.L2678
	extu.w	r0,r0
.L2677:
	mov	r1,r0
	tst	#240,r0
	bf.s	.L3640
	mov	r4,r1
	shlr8	r1
	shlr	r1
	shlr2	r1
	shll2	r1
	mov	r1,r0
	mov.l	@(r0,r11),r1
	tst	r1,r1
	bt.s	.L2679
	mov	r3,r0
	mov.w	.L3425,r2
	and	r2,r0
	mov.w	@(r0,r1),r0
	bra	.L2678
	extu.w	r0,r0
.L2679:
	mov.l	.L3426,r0
	jsr	@r0
	nop
.L2678:
	mov.l	.L3432,r1
	shll2	r10
	mov	#-16,r2
	add	r1,r10
	mov.w	r0,@(2,r10)
	tst	r0,r0
	bf.s	.L2680
	and	r9,r2
	mov	#4,r8
.L2680:
	bra	.L3350
	swap.b	r0,r0
.L2674:
	mov.l	@(40,r15),r0
.L3748:
	tst	#6,r0
	bf.s	.L2681
	mov.l	@(36,r15),r0
	tst	r12,r12
	bf.s	.L2682
	shll2	r0
	mov.l	.L3432,r1
	mov	#4,r8
	bra	.L2683
	mov.l	@(r0,r1),r5
.L2682:
	mov.l	.L3432,r2
	mov	#4,r8
	add	r2,r0
	bra	.L2683
	mov.l	@(32,r0),r5
.L2681:
	mov.l	.L3430,r0
	mov	r15,r8
	mov	#1,r1
	add	#84,r8
	mov	r15,r7
	mov.l	r1,@r15
	add	#64,r7
	mov	r11,r6
	jsr	@r0
	mov	r8,r4
	tst	r0,r0
	bf	.L3642
.L3640:
	bra	.L3728
	mov.l	@(44,r15),r3
.L3642:
	mov.b	@(15,r8),r0
	mov.l	@(4,r8),r5
	extu.b	r0,r8
	add	#4,r8
.L2683:
	mov	r13,r0
	cmp/eq	#1,r0
	bf.s	.L2684
	mov	r11,r0
	cmp/eq	#2,r0
	bf	.L2685
	exts.w	r5,r5
.L2685:
	mov.l	.L3432,r1
	shll2	r10
	add	r1,r10
	mov.w	.L3778,r0
	braf	r0
	mov.l	r5,@(32,r10)
.L3778:
	.word .L2662-.L3778
.L2684:
	cmp/eq	#4,r0
	bf.s	.L2686
	shll2	r10
	mov.l	.L3432,r0
	bra	.L2687
	mov.l	r5,@(r0,r10)
	.align 1
.L3421:
	.short	16383
.L3413:
	.short	-256
.L3425:
	.short	2047
.L3422:
	.short	8191
.L3424:
	.short	16400
.L3433:
	.align 2
.L3426:
	.long	_er_rom16.lto_priv.154
.L3419:
	.long	16777215
.L3420:
	.long	-1654784
.L3412:
	.long	_board+32800
.L3432:
	.long	_cpu
.L3416:
	.long	_er_pages
.L3423:
	.long	_board
.L3430:
	.long	_er10_operand
.L2686:
	cmp/eq	#2,r0
	bf.s	.L2688
	mov	r5,r0
	mov.l	.L3440,r2
	add	r10,r2
	bra	.L2687
	mov.w	r0,@(2,r2)
.L2688:
	mov.l	.L3440,r0
	mov.w	.L3436,r2
	add	r10,r0
	mov.l	@r0,r1
	and	r2,r1
	extu.b	r5,r2
	or	r2,r1
	mov.l	r1,@r0
.L2687:
	mov	r9,r4
	mov.l	.L3452,r0
	jsr	@r0
	mov	r11,r6
	mov.w	.L3779,r3
	braf	r3
	mov	r0,r9
.L3779:
	.word .L2662-.L3779
.L2669:
	tst	#6,r0
	bt.s	.L3711
	tst	r12,r12
	bra	.L2689
	nop
.L3711:
	bf.s	.L2690
	mov	r10,r0
	mov.l	.L3440,r1
	shll2	r0
	bra	.L2691
	mov.l	@(r0,r1),r10
.L2690:
	mov.l	.L3440,r2
	shll2	r10
	add	r2,r10
	mov.l	@(32,r10),r10
.L2691:
	mov	r13,r0
	cmp/eq	#2,r0
	movt	r2
	tst	r12,r12
	movt	r1
	mov	r2,r3
	mov	r14,r0
	and	r1,r3
	cmp/eq	#5,r0
	movt	r1
	mov	r3,r2
	and	r1,r2
	tst	r1,r3
	bt.s	.L2692
	mov.l	r2,@(32,r15)
	mov.l	.L3440,r6
	mov	r11,r1
	shll2	r1
	mov	r4,r0
	add	r6,r1
	shlr8	r0
	shlr	r0
	mov.l	@(32,r1),r12
	shlr2	r0
	mov.l	.L3441,r1
	shll2	r0
	mov.l	@(r0,r1),r1
	tst	r1,r1
	bt	.L2693
	mov.w	.L3442,r0
	and	r4,r0
	mov.w	@(r0,r1),r0
	bra	.L2694
	extu.w	r0,r0
.L2693:
	mov.l	.L3443,r0
	jsr	@r0
	mov.l	r3,@(16,r15)
	mov.l	@(16,r15),r3
.L2694:
	exts.w	r0,r1
	add	r12,r1
	mov	r1,r0
	mov	#1,r6
	tst	#1,r0
	bf.s	.L2692
	and	r1,r6
	mov.l	.L3444,r2
	mov.l	.L3445,r4
	and	r1,r2
	mov.w	.L3446,r7
	add	r4,r2
	cmp/hi	r7,r2
	bt.s	.L2692
	extu.w	r10,r2
	mov.w	.L3447,r3
	mov.l	r9,@(32,r15)
	and	r3,r1
	mov.l	.L3448,r3
	mov	r1,r0
	mov.l	@(28,r15),r9
	tst	r2,r2
	mov.w	r2,@(r0,r3)
	mov	#-16,r3
	mov.l	r8,@(28,r15)
	mov	r6,r7
	mov	r10,r14
	bf.s	.L2695
	and	r9,r3
	mov	#4,r7
.L2695:
	swap.b	r14,r0
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r9
	shll2	r9
	add	r9,r9
	or	r3,r9
	bra	.L3351
	or	r7,r9
.L2692:
	mov	#2,r1
	mov	r14,r5
	mov.l	.L3449,r0
	mov	r15,r12
	mov.l	r1,@(8,r15)
	shll2	r5
	mov	#0,r1
	mov.l	r1,@(4,r15)
	add	#68,r12
	mov	#8,r1
	mov	r15,r7
	add	r5,r5
	mov.l	r3,@(16,r15)
	add	#64,r7
	mov.l	r1,@r15
	mov	r13,r6
	or	r11,r5
	jsr	@r0
	mov	r12,r4
	tst	r0,r0
	bf.s	.L2696
	mov.l	@(16,r15),r3
	tst	r3,r3
	bt.s	.L3643
	mov.l	@(32,r15),r1
	tst	r1,r1
	bt.s	.L3643
	mov	r10,r7
	mov.l	.L3450,r0
	mov.l	@r12,r6
	mov	r9,r5
	jsr	@r0
	mov	r8,r4
	cmp/eq	#1,r0
	mov.l	r13,@-r15
	mov.w	.L3780,r13
	braf	r13
	mov.l	@r15+,r13
.L3780:
	.word .L3729-.L3780
.L2696:
	mov	r13,r11
	mov	r14,r13
	mov	r13,r0
	cmp/eq	#4,r0
	mov.l	.L3451,r2
	mov	r11,r0
	mov.l	r9,@(32,r15)
	mov	r10,r6
	mov.l	@(28,r15),r9
	mov	r11,r5
	mov.l	r8,@(28,r15)
	movt	r8
	cmp/eq	#4,r0
	movt	r7
	and	r8,r7
	jsr	@r2
	mov	r12,r4
	mov.l	.L3452,r0
	mov	r9,r4
	mov	r11,r6
	jsr	@r0
	mov	r10,r5
	mov	r0,r9
	mov.b	@(15,r12),r0
	cmp/pl	r8
	extu.b	r0,r0
	bt.s	.L3710
	mov	#2,r8
	bra	.L3730
	mov	#4,r8
.L3710:
	bra	.L3731
	add	r0,r8
.L2689:
	mov.w	.L3453,r1
	cmp/eq	r1,r9
	bf.s	.L3341
	mov	r11,r10
	mov.l	.L3454,r1
	cmp/eq	r1,r8
	bf	.L3709
	bra	.L3352
	nop
.L3709:
	mov.l	r9,@(32,r15)
	mov.l	@(28,r15),r9
	mov	r13,r11
	mov.l	r8,@(28,r15)
	mov	r14,r13
	bra	.L2699
	mov	#16,r5
	.align 1
.L3436:
	.short	-256
.L3442:
	.short	2047
.L3446:
	.short	16382
.L3447:
	.short	16383
.L3453:
	.short	13520
.L3455:
	.align 2
.L3440:
	.long	_cpu
.L3452:
	.long	_er09_nz
.L3441:
	.long	_er_pages
.L3443:
	.long	_er_rom16.lto_priv.154
.L3444:
	.long	16777215
.L3445:
	.long	-1654784
.L3448:
	.long	_board+32800
.L3449:
	.long	_er09_ea
.L3450:
	.long	_er12_deco_write_word
.L3451:
	.long	_er09_write
.L3454:
	.long	39712
.L3341:
	mov.l	r9,@(32,r15)
	mov.l	@(28,r15),r9
	mov	r13,r11
	mov.l	r8,@(28,r15)
	mov	r14,r13
.L2699:
	mov	#1,r1
	mov.l	.L3474,r12
	mov	r15,r8
	mov.l	r1,@(8,r15)
	mov	#0,r1
	mov.l	r1,@(4,r15)
	add	#84,r8
	mov	#8,r1
	mov	r15,r7
	mov.l	r1,@r15
	add	#64,r7
	mov	r11,r6
	jsr	@r12
	mov	r8,r4
	tst	r0,r0
	bf.s	.L3646
	mov	r12,r2
.L3643:
	bra	.L3728
	mov.l	@(44,r15),r3
.L3646:
	mov	r13,r5
	mov.b	@(14,r8),r0
	shll2	r5
	add	r5,r5
	tst	r0,r0
	bt.s	.L2945
	or	r10,r5
	mov.b	@(13,r8),r0
	mov.l	@(8,r8),r3
	bra	.L2700
	extu.b	r0,r1
.L2945:
	mov	#8,r1
	mov	#0,r3
.L2700:
	mov	#2,r7
	mov	r15,r12
	mov.l	r7,@(8,r15)
	add	#68,r12
	mov	r15,r7
	mov.l	r3,@(4,r15)
	add	#64,r7
	mov.l	r1,@r15
	mov	r11,r6
	jsr	@r2
	mov	r12,r4
	tst	r0,r0
	bt.s	.L3647
	mov	r11,r5
	mov.l	.L3457,r0
	jsr	@r0
	mov	r8,r4
	mov	r0,r10
	mov	r13,r0
	cmp/eq	#4,r0
	mov	r11,r0
	movt	r7
	cmp/eq	#4,r0
	movt	r1
	and	r1,r7
	mov.l	.L3477,r1
	mov	r10,r6
	mov	r11,r5
	jsr	@r1
	mov	r12,r4
	mov	r13,r0
	cmp/eq	#1,r0
	bt.s	.L2701
	mov	r9,r4
	mov.l	.L3462,r0
	mov	r11,r6
	jsr	@r0
	mov	r10,r5
	mov	r0,r9
.L2701:
	mov.b	@(15,r8),r0
	extu.b	r0,r8
	mov.b	@(15,r12),r0
	extu.b	r0,r0
	add	r0,r8
	mov	r13,r0
	cmp/eq	#4,r0
	bt.s	.L3648
	mov	#2,r0
	mov	#4,r0
.L3648:
	bra	.L3731
	add	r0,r8
.L2664:
	mov.l	.L3460,r2
	and	r3,r14
	mov	r14,r0
	mov.b	@(r0,r2),r13
	mov	#14,r2
	cmp/hi	r2,r7
	bt.s	.L3647
	extu.b	r13,r13
	mov	r7,r6
	mova	.L2705,r0
	add	r6,r6
	mov.w	@(r0,r6),r2
	braf	r2
	nop
.L2706:
	.align 2
.L2705:
	.word	.L2712-.L2706
	.word	.L2659-.L2706
	.word	.L2659-.L2706
	.word	.L2659-.L2706
	.word	.L2711-.L2706
	.word	.L2710-.L2706
	.word	.L2659-.L2706
	.word	.L2709-.L2706
	.word	.L2708-.L2706
	.word	.L2708-.L2706
	.word	.L2659-.L2706
	.word	.L2708-.L2706
	.word	.L2708-.L2706
	.word	.L2707-.L2706
	.word	.L2704-.L2706
	.align 1
.L2709:
	mov.l	r9,@(32,r15)
	mov.l	@(32,r15),r7
	mov.l	@(28,r15),r9
	swap.b	r7,r0
	tst	#1,r0
	bt.s	.L3652
	mov.l	r8,@(28,r15)
.L3647:
	bra	.L3728
	mov.l	@(44,r15),r3
.L3652:
	mov.l	.L3473,r1
	mov	r11,r0
	exts.b	r7,r5
	shll2	r0
	mov.l	r5,@(r0,r1)
	mov	r9,r4
	mov.l	.L3462,r0
	mov	#4,r6
	jsr	@r0
	mov	#4,r8
	mov.w	.L3781,r3
	braf	r3
	mov	r0,r9
.L3781:
	.word .L2662-.L3781
.L2710:
	mov.w	.L3463,r1
	cmp/eq	r1,r9
	bf.s	.L2947
	mov	r4,r2
	mov.l	.L3464,r1
	cmp/eq	r1,r8
	bf.s	.L2948
	mov	#45,r5
	mov.l	.L3465,r1
	mov.l	@r1,r0
	tst	r0,r0
	bt	.L3708
	bra	.L3732
	mov	r15,r7
.L3708:
	mov.l	r9,@(32,r15)
	mov	r11,r10
	mov.l	@(28,r15),r9
	mov	r13,r11
	mov.l	r8,@(28,r15)
	mov.l	.L3466,r2
	bra	.L2713
	mov	r7,r8
.L2947:
	mov.l	r10,@(36,r15)
	mov.l	r9,@(32,r15)
	mov	r11,r10
	mov.l	@(28,r15),r9
	mov	r13,r11
	mov.l	r8,@(28,r15)
	bra	.L2713
	mov.l	@(36,r15),r8
.L2948:
	mov.l	r9,@(32,r15)
	mov	r11,r10
	mov.l	@(28,r15),r9
	mov.l	r8,@(28,r15)
	mov	r13,r11
	mov	r7,r8
.L2713:
	mov	r11,r0
	cmp/eq	#8,r0
	bt	.L3707
	bra	.L2714
	mov	r12,r0
.L3707:
	mov.l	@(32,r15),r0
	mov	#15,r10
	shlr8	r0
	and	r0,r10
	mov	r12,r0
	cmp/eq	#1,r0
	bf.s	.L2715
	mov.l	@(32,r15),r0
	mov	r2,r0
	shlr8	r0
	shlr	r0
	mov.l	.L3467,r1
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r1),r1
	tst	r1,r1
	bt	.L2716
	mov.w	.L3468,r0
	and	r2,r0
	mov.w	@(r0,r1),r0
	bra	.L2717
	extu.w	r0,r11
.L2716:
	mov.l	.L3469,r0
	jsr	@r0
	mov	r2,r4
	mov	r0,r11
.L2717:
	mov	#64,r0
	mov.l	@(r0,r15),r1
	mov	r10,r5
	add	#2,r1
	mov.l	r1,@(r0,r15)
	mov.l	.L3475,r0
	jsr	@r0
	mov	r9,r4
	tst	r0,r0
	bt	.L3715
	bra	.L3727
	mov	#12,r8
.L3715:
	mov.l	.L3473,r0
	shll2	r8
	mov.l	.L3472,r3
	mov.l	@(r0,r8),r1
	add	#-1,r1
	extu.w	r1,r1
	cmp/eq	r3,r1
	bt.s	.L2951
	mov.l	@(28,r15),r2
	exts.w	r11,r0
	add	r2,r0
	tst	#1,r0
	bf.s	.L3653
	add	#2,r0
	mov	#64,r3
	add	r15,r3
	mov.l	r0,@(0,r3)
	bra	.L2718
	mov	#10,r3
.L2951:
	mov	#14,r3
.L2718:
	mov.l	.L3473,r2
	mov	r1,r0
	add	r8,r2
	mov.w	r0,@(2,r2)
	bra	.L2662
	mov	r3,r8
.L2715:
	tst	#6,r0
	bt.s	.L3025
	mov	r12,r0
	cmp/eq	#7,r0
	bt	.L3653
.L3025:
	mov	#2,r1
	mov.l	.L3474,r0
	mov	r15,r8
	mov.l	r1,@(8,r15)
	mov	#0,r1
	mov.l	r1,@(4,r15)
	add	#84,r8
	mov	#8,r1
	mov	r15,r7
	mov.l	r1,@r15
	add	#64,r7
	mov	#1,r6
	jsr	@r0
	mov	r8,r4
	tst	r0,r0
	bt	.L3653
	mov.l	.L3475,r0
	mov	r10,r5
	jsr	@r0
	mov	r9,r4
	tst	r0,r0
	bt.s	.L2720
	mov	#0,r10
	mov.w	.L3476,r10
.L2720:
	mov	r8,r4
	mov.l	.L3477,r1
	mov	#0,r7
	mov	r10,r6
	jsr	@r1
	mov	#1,r5
	mov.b	@(15,r8),r0
	tst	r12,r12
	extu.b	r0,r0
	bf.s	.L3654
	mov	#8,r8
	tst	r10,r10
	bf.s	.L3654
	mov	#6,r8
	mov	#4,r8
.L3730:
.L3654:
	bra	.L3731
	add	r0,r8
	.align 1
.L3463:
	.short	21357
.L3468:
	.short	2047
.L3476:
	.short	255
.L3478:
	.align 2
.L3474:
	.long	_er09_ea
.L3457:
	.long	_er09_read
.L3477:
	.long	_er09_write
.L3462:
	.long	_er09_nz
.L3460:
	.long	_er09_sizes
.L3473:
	.long	_cpu
.L3464:
	.long	440366
.L3465:
	.long	_er13_overlay_executor
.L3466:
	.long	440368
.L3467:
	.long	_er_pages
.L3469:
	.long	_er_rom16.lto_priv.154
.L3475:
	.long	_er09_condition
.L3472:
	.long	65535
.L2714:
	cmp/eq	#1,r0
	bf.s	.L3026
	mov	r11,r0
	cmp/eq	#1,r0
	bt	.L3653
.L3026:
	mov.l	@(32,r15),r0
	tst	#6,r0
	bt.s	.L3027
	mov	r12,r0
	cmp/eq	#7,r0
	bf	.L3027
.L3653:
	bra	.L3728
	mov.l	@(44,r15),r3
.L3027:
	tst	r10,r10
	bf.s	.L3749
	mov	r12,r0
	mov	#8,r10
.L3749:
	cmp/eq	#1,r0
	bf.s	.L2725
	add	#8,r8
	mov.l	.L3492,r0
	mov	r8,r1
	shll2	r1
	mov.l	@(r0,r1),r2
	mov	r10,r1
	mov.l	@(32,r15),r0
	swap.b	r0,r0
	tst	#1,r0
	bt.s	.L2727
	add	r2,r1
	mov	r2,r1
	sub	r10,r1
.L2727:
	mov.l	.L3492,r2
	mov	r8,r0
	shll2	r0
	mov.l	r1,@(r0,r2)
	bra	.L2662
	mov	#8,r8
.L2725:
	mov.l	.L3493,r0
	mov	r15,r8
	mov	#2,r1
	add	#84,r8
	mov	r15,r7
	mov.l	r1,@r15
	add	#64,r7
	mov	r11,r6
	jsr	@r0
	mov	r8,r4
	tst	r0,r0
	bt.s	.L3656
	mov.l	@(32,r15),r4
	swap.b	r4,r0
	tst	#1,r0
	bf.s	.L2728
	mov.l	@(4,r8),r5
	mov	r10,r13
	add	r5,r13
	bra	.L2729
	mov	#1,r1
.L2728:
	mov	r5,r13
	sub	r10,r13
	mov	#2,r1
.L2729:
	mov.l	.L3482,r0
	mov	r9,r4
	mov.l	r1,@(4,r15)
	mov	r13,r7
	mov	r10,r6
	jsr	@r0
	mov.l	r11,@r15
	mov.l	.L3483,r1
	mov	r0,r9
	mov	#0,r7
	mov	r13,r6
	mov	r11,r5
	jsr	@r1
	mov	r8,r4
	mov.b	@(15,r8),r0
	tst	r12,r12
	extu.b	r0,r1
	bf.s	.L2730
	mov	r11,r0
	cmp/eq	#4,r0
	bt.s	.L3657
	mov	#8,r8
	mov	#4,r8
.L3657:
	bra	.L3733
	add	r1,r8
.L2730:
	cmp/eq	#4,r0
	bf.s	.L3657
	mov	#8,r8
	bra	.L2864
	mov	#12,r8
.L2712:
	mov.w	.L3484,r1
	cmp/eq	r1,r9
	bf.s	.L3342
	mov	r4,r2
	mov.l	.L3485,r1
	cmp/eq	r1,r8
	bf.s	.L2958
	mov	#2,r0
	mov.l	.L3486,r1
	mov.l	@r1,r0
	tst	r0,r0
	bt.s	.L2959
	mov	#18,r5
	mov	r15,r7
.L3732:
	add	#60,r7
	mov	r9,r6
	mov.l	.L3487,r5
	jsr	@r0
	mov	r8,r4
	bra	.L3729
	cmp/eq	#1,r0
.L2958:
	mov.l	r9,@(32,r15)
	mov	r11,r10
	mov.l	@(28,r15),r9
	mov	r4,r2
	mov.l	r8,@(28,r15)
	mov	r13,r11
	mov	r7,r8
	mov.l	r0,@(36,r15)
	bra	.L2732
	mov	#18,r5
.L2959:
	mov	#2,r0
	mov.l	r9,@(32,r15)
	mov	r11,r10
	mov.l	@(28,r15),r9
	mov	r13,r11
	mov.l	r8,@(28,r15)
	mov	r7,r8
	mov.l	.L3488,r2
	bra	.L2732
	mov.l	r0,@(36,r15)
.L3342:
	mov.l	r9,@(32,r15)
	mov.l	@(28,r15),r9
	mov.l	r10,@(36,r15)
	mov	r11,r10
	mov.l	r8,@(28,r15)
	mov	r13,r11
	mov	r7,r8
.L2732:
	mov.l	@(32,r15),r13
	shlr8	r13
	mov	r13,r0
	cmp/eq	#8,r0
	movt	r1
	tst	#1,r0
	bf.s	.L3028
	tst	r1,r1
	bf	.L3028
	bra	.L2733
	mov	r11,r0
.L3028:
	mov	r12,r0
	cmp/eq	#1,r0
	bt.s	.L3656
	cmp/eq	#7,r0
	bf	.L3750
	tst	r14,r14
	bf.s	.L2736
	mov	#1,r3
	mov	#4,r3
.L2736:
	mov.l	@(36,r15),r0
	cmp/hs	r0,r3
	bt.s	.L2735
	mov	r12,r0
.L3656:
	bra	.L3728
	mov.l	@(44,r15),r3
.L2735:
	cmp/eq	#7,r0
.L3750:
	movt	r3
	bf.s	.L2737
	mov.l	r3,@(40,r15)
	tst	r1,r1
	bt.s	.L2737
	mov.l	@(36,r15),r0
	cmp/eq	#4,r0
	bf.s	.L3751
	mov	r2,r0
.L3660:
	bra	.L3728
	mov.l	@(44,r15),r3
.L2737:
	mov	r13,r0
	cmp/eq	#8,r0
	bf.s	.L2739
	mov	r10,r0
	mov	r2,r0
.L3751:
	shlr8	r0
	shlr	r0
	mov.l	.L3489,r1
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r1),r1
	tst	r1,r1
	bt.s	.L2740
	mov	r2,r4
	mov.w	.L3490,r0
	and	r2,r0
	mov.w	@(r0,r1),r10
	bra	.L2741
	extu.w	r10,r10
.L2740:
	mov.l	.L3491,r0
	jsr	@r0
	mov.l	r5,@(12,r15)
	mov.l	@(12,r15),r5
	mov	r0,r10
.L2741:
	mov	#64,r0
	mov.l	@(r0,r15),r1
	add	#2,r1
	bra	.L2742
	mov.l	r1,@(r0,r15)
.L2739:
	mov.l	.L3492,r3
	shll2	r0
	mov.l	@(r0,r3),r10
.L2742:
	tst	r12,r12
	bf.s	.L2961
	mov	#4,r1
	bra	.L2743
	mov	#31,r2
.L2961:
	mov	#1,r1
	mov	#7,r2
.L2743:
	tst	r14,r14
	mov	#-1,r3
	mov.l	.L3493,r0
	negc	r3,r3
	mov	r15,r11
	add	#1,r3
	add	#84,r11
	mov	r15,r7
	mov	r1,r6
	mov.l	r1,@(20,r15)
	add	#64,r7
	mov.l	r2,@(24,r15)
	mov	r11,r4
	jsr	@r0
	mov.l	r3,@r15
	tst	r0,r0
	mov.l	@(20,r15),r1
	bt.s	.L3660
	mov.l	@(24,r15),r2
	and	r2,r10
	mov.l	.L3494,r3
	mov	#-5,r0
	mov.l	@(4,r11),r2
	and	r0,r9
	mov	r10,r0
	jsr	@r3
	mov	r2,r4
	tst	#1,r0
	bf.s	.L3752
	tst	r14,r14
	mov	#4,r8
.L3752:
	bt.s	.L2746
	or	r8,r9
	mov.l	.L3495,r6
	mov	#1,r4
	jsr	@r6
	mov	r10,r0
	mov	r0,r3
	mov	r14,r0
	cmp/eq	#1,r0
	bf.s	.L2747
	cmp/eq	#2,r0
	mov	r2,r6
	bra	.L2748
	xor	r3,r6
	.align 1
.L3484:
	.short	3154
.L3490:
	.short	2047
.L3496:
	.align 2
.L3492:
	.long	_cpu
.L3493:
	.long	_er10_operand
.L3482:
	.long	_er09_math
.L3483:
	.long	_er09_write
.L3485:
	.long	427798
.L3486:
	.long	_er13_overlay_executor
.L3487:
	.long	_er13_overlay_context.lto_priv.177
.L3488:
	.long	427800
.L3489:
	.long	_er_pages
.L3491:
	.long	_er_rom16.lto_priv.154
.L3494:
	.long	___lshrsi3_r0
.L3495:
	.long	___ashlsi3_r0
.L2747:
	mov	r2,r6
	bf.s	.L2748
	or	r3,r6
	not	r3,r6
	and	r2,r6
.L2748:
	mov	r1,r5
	mov.l	.L3497,r1
	mov	#0,r7
	jsr	@r1
	mov	r11,r4
.L2746:
	mov	r13,r0
	cmp/eq	#8,r0
	bf.s	.L2750
	tst	r12,r12
	bf.s	.L2751
	tst	r14,r14
	mov	r14,r0
	cmp/eq	#2,r0
	bt.s	.L2757
	mov	#12,r13
	bra	.L2757
	mov	#10,r13
.L2751:
	bt	.L2755
	bra	.L2755
	mov	#12,r13
.L2750:
	bf.s	.L2756
	tst	r14,r14
	mov	r14,r0
	cmp/eq	#2,r0
	bt.s	.L2757
	mov	#8,r13
	mov	#6,r13
.L2757:
	tst	r14,r14
	bt.s	.L3030
	mov	#15,r1
	cmp/hi	r1,r10
	bt.s	.L2758
	mov	#2,r1
.L3030:
	mov	#0,r1
.L2758:
	bra	.L2755
	add	r1,r13
.L2756:
	bf.s	.L2755
	mov	#8,r13
	mov.l	@(36,r15),r0
	cmp/eq	#4,r0
	bf.s	.L3031
	mov.l	@(40,r15),r1
	tst	r1,r1
	bf.s	.L2755
	mov	#6,r13
.L3031:
	mov	#4,r13
.L2755:
	mov.b	@(15,r11),r0
	extu.b	r0,r8
	bra	.L2662
	add	r13,r8
.L2733:
	cmp/eq	#8,r0
	bt.s	.L3661
	mov	#-7,r1
	tst	r1,r13
	bt.s	.L3753
	mov	r12,r0
	mov	r13,r1
	add	#-10,r1
	mov	#-3,r3
	tst	r3,r1
	bf	.L3661
.L3753:
	cmp/eq	#1,r0
	bt.s	.L3661
	mov.l	@(32,r15),r0
	tst	#6,r0
	bt.s	.L3032
	mov	r12,r0
	cmp/eq	#7,r0
	bf	.L3032
.L3661:
	bra	.L3728
	mov.l	@(44,r15),r3
.L3032:
	mov	r2,r0
	shlr8	r0
	shlr	r0
	mov.l	.L3498,r10
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r10),r1
	tst	r1,r1
	bt.s	.L2763
	mov	r2,r4
	mov.w	.L3507,r0
	and	r2,r0
	mov.w	@(r0,r1),r8
	bra	.L2764
	extu.w	r8,r2
.L2763:
	mov.l	.L3508,r0
	jsr	@r0
	mov.l	r5,@(12,r15)
	mov.l	@(12,r15),r5
	mov	r0,r2
.L2764:
	mov	#64,r0
	mov.l	@(r0,r15),r4
	add	#2,r4
	mov.l	r4,@(r0,r15)
	mov	r11,r0
	cmp/eq	#4,r0
	bf.s	.L2765
	cmp/eq	#2,r0
	mov	r4,r0
	shlr8	r0
	shlr	r0
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r10),r1
	mov	r2,r8
	tst	r1,r1
	bt.s	.L2766
	shll16	r8
	mov.w	.L3507,r0
	and	r4,r0
	mov.w	@(r0,r1),r0
	bra	.L2767
	extu.w	r0,r0
.L2766:
	mov.l	.L3508,r0
	jsr	@r0
	mov.l	r5,@(12,r15)
	mov.l	@(12,r15),r5
.L2767:
	or	r0,r8
	mov	#64,r0
	mov.l	@(r0,r15),r1
	add	#2,r1
	bra	.L2768
	mov.l	r1,@(r0,r15)
.L2765:
	bt.s	.L2969
	mov	r13,r0
	mov.w	.L3503,r8
	bra	.L3767
	cmp/eq	#2,r0
.L2969:
	mov.l	.L3504,r8
	cmp/eq	#2,r0
.L3767:
	bf.s	.L2768
	and	r2,r8
	mov	r11,r0
	cmp/eq	#2,r0
	bf.s	.L2768
	tst	r12,r12
	bf.s	.L2770
	mov	r12,r0
	mov.l	@(36,r15),r0
	mov	#-16,r2
	mov.l	.L3506,r1
	shll2	r0
	and	r9,r2
	add	r0,r1
	mov.l	@r1,r3
	mov	r8,r0
	and	r3,r0
	tst	r3,r8
	bf.s	.L2771
	mov.w	r0,@(2,r1)
	mov	#4,r12
.L2771:
	swap.b	r0,r0
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r9
	shll2	r9
	add	r9,r9
	or	r2,r9
	or	r12,r9
	bra	.L2662
	mov	#8,r8
.L2770:
	cmp/eq	#5,r0
	bf.s	.L3662
	mov.l	@(36,r15),r0
	mov.l	.L3506,r1
	shll2	r0
	add	r1,r0
	mov.l	@(32,r0),r14
	mov	r4,r0
	shlr8	r0
	shlr	r0
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r10),r1
	tst	r1,r1
	bt	.L2773
	mov.w	.L3507,r0
	and	r4,r0
	mov.w	@(r0,r1),r0
	bra	.L2774
	extu.w	r0,r0
.L2773:
	mov.l	.L3508,r0
	jsr	@r0
	mov.l	r5,@(12,r15)
	mov.l	@(12,r15),r5
.L2774:
	exts.w	r0,r0
	add	r14,r0
	mov	#1,r1
	tst	#1,r0
	bf.s	.L3662
	and	r0,r1
	mov.l	.L3509,r2
	mov.l	.L3510,r3
	and	r0,r2
	add	r3,r2
	mov.w	.L3511,r3
	cmp/hi	r3,r2
	bf	.L3705
.L3662:
	bra	.L2776
	mov	#2,r1
.L3705:
	mov.w	.L3512,r2
	mov	#-16,r7
	and	r9,r7
	and	r2,r0
	mov.l	.L3513,r2
	add	r2,r0
	mov.w	@r0,r3
	extu.w	r3,r3
	mov	r3,r2
	and	r8,r2
	tst	r8,r3
	bf.s	.L2775
	mov.w	r2,@r0
	mov	#4,r1
.L2775:
	swap.b	r2,r0
	tst	#128,r0
	mov	#-1,r2
	negc	r2,r9
	shll2	r9
	add	r9,r9
	mov	#64,r0
	or	r7,r9
	or	r1,r9
	mov.l	@(r0,r15),r1
	mov	#20,r8
	add	#2,r1
	bra	.L3726
	mov.l	r1,@(r0,r15)
	.align 1
.L3507:
	.short	2047
.L3503:
	.short	255
.L3511:
	.short	16382
.L3512:
	.short	16383
.L3514:
	.align 2
.L3497:
	.long	_er09_write
.L3498:
	.long	_er_pages
.L3508:
	.long	_er_rom16.lto_priv.154
.L3504:
	.long	65535
.L3506:
	.long	_cpu
.L3509:
	.long	16777215
.L3510:
	.long	-1654784
.L3513:
	.long	_board+32800
.L2768:
	mov	r13,r0
	cmp/eq	#12,r0
	mov	#-1,r1
	negc	r1,r1
	add	#1,r1
.L2776:
	mov.l	.L3515,r0
	mov	r15,r10
	add	#84,r10
	mov	r15,r7
	mov.l	r1,@r15
	add	#64,r7
	mov	r11,r6
	jsr	@r0
	mov	r10,r4
	tst	r0,r0
	bf.s	.L3666
	mov	#-9,r0
	bra	.L3728
	mov.l	@(44,r15),r3
.L3666:
	and	r13,r0
	cmp/eq	#4,r0
	bf.s	.L2777
	mov.l	@(4,r10),r5
	mov	r13,r0
	cmp/eq	#12,r0
	mov.l	.L3517,r0
	movt	r1
	mov	r5,r14
	add	#2,r1
	sub	r8,r14
	mov	r9,r4
	mov.l	r1,@(4,r15)
	mov	r14,r7
	mov.l	r11,@r15
	jsr	@r0
	mov	r8,r6
	mov	r0,r9
	mov	r13,r0
	cmp/eq	#12,r0
	bt.s	.L3754
	mov	r11,r0
	bra	.L2779
	nop
.L2777:
	mov	r13,r0
	cmp/eq	#6,r0
	bf.s	.L2781
	tst	r13,r13
	mov.l	.L3517,r0
	mov	r5,r14
	mov	#1,r1
	add	r8,r14
	mov	r9,r4
	mov.l	r1,@(4,r15)
	mov	r14,r7
	mov.l	r11,@r15
	jsr	@r0
	mov	r8,r6
	bra	.L2779
	mov	r0,r9
.L2781:
	bf.s	.L2783
	cmp/eq	#2,r0
	mov	r5,r14
	bra	.L2784
	or	r8,r14
.L2783:
	mov	r5,r14
	bf.s	.L2784
	xor	r8,r14
	mov	r5,r14
	and	r8,r14
.L2784:
	mov.l	.L3518,r0
	mov	r9,r4
	mov	r11,r6
	jsr	@r0
	mov	r14,r5
	mov	r0,r9
.L2779:
	mov.l	.L3519,r1
	mov	#0,r7
	mov	r14,r6
	mov	r11,r5
	jsr	@r1
	mov	r10,r4
	mov	r13,r0
	cmp/eq	#12,r0
	bf.s	.L2786
	tst	r12,r12
	mov	r11,r0
.L3754:
	cmp/eq	#4,r0
	bf.s	.L3344
	tst	r12,r12
	bt.s	.L2787
	mov	#6,r8
	bra	.L2787
	mov	#4,r8
.L2786:
	bf.s	.L2789
	mov	r11,r0
	cmp/eq	#4,r0
	bt.s	.L2787
	mov	#8,r8
.L3344:
	bra	.L2787
	mov	#4,r8
.L2789:
	cmp/eq	#4,r0
	bt.s	.L2787
	mov	#12,r8
	mov	#8,r8
.L2787:
	mov.b	@(15,r10),r0
	extu.b	r0,r1
	mov	r11,r0
	cmp/eq	#4,r0
	bt.s	.L2790
	mov	#8,r10
	mov	#4,r10
.L2790:
	mov	r1,r0
	add	r10,r0
	bra	.L2662
	add	r0,r8
.L2707:
	mov	r13,r0
	cmp/eq	#2,r0
	bf.s	.L3762
	tst	r12,r12
	bf.s	.L3763
	mov	r9,r2
	mov.w	.L3520,r1
	tst	r1,r9
	bf.s	.L3665
	and	r1,r2
	mov.l	r10,@(36,r15)
	mov	#-16,r7
	mov.l	@(36,r15),r0
	mov.l	.L3531,r3
	shll2	r0
	mov.l	r9,@(32,r15)
	mov	r3,r10
	mov.l	@(r0,r3),r1
	mov	r11,r0
	shll2	r0
	add	r0,r10
	mov.l	@r10,r5
	extu.w	r1,r3
	mov.l	@(28,r15),r9
	extu.w	r5,r4
	add	r4,r3
	extu.w	r3,r6
	mov	r6,r0
	mov.l	r8,@(28,r15)
	tst	r6,r6
	mov.w	r0,@(2,r10)
	bf.s	.L2793
	and	r9,r7
	mov	#4,r2
.L2793:
	xor	r5,r1
	extu.w	r1,r1
	mov	r4,r0
	xor	r3,r0
	not	r1,r1
	and	r0,r1
	swap.b	r1,r0
	tst	#128,r0
	mov	#-1,r9
	negc	r9,r9
	cmp/hi	r6,r4
	add	r9,r9
	bf.s	.L2795
	mov	#0,r0
	mov	#17,r0
.L2795:
	or	r0,r9
	swap.b	r3,r0
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r1
	shll2	r1
	add	r1,r1
	or	r7,r1
	or	r1,r2
	mov	#-17,r0
	and	r0,r2
	or	r2,r9
	bra	.L2662
	mov	#4,r8
.L3762:
.L3763:
	cmp/eq	#4,r0
	bf	.L3665
	mov	r12,r0
	cmp/eq	#5,r0
	bf	.L3665
	swap.b	r9,r0
	tst	#1,r0
	bf.s	.L3704
	mov	r10,r1
.L3665:
	bra	.L3735
	mov	r14,r0
.L3704:
	mov.l	.L3531,r2
	mov	r4,r0
	shll2	r1
	shlr8	r0
	add	r2,r1
	shlr	r0
	mov.l	.L3523,r2
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r2),r2
	tst	r2,r2
	bt.s	.L2797
	mov.l	@(32,r1),r1
	mov.w	.L3524,r0
	and	r4,r0
	mov.w	@(r0,r2),r0
	bra	.L2798
	extu.w	r0,r0
.L2797:
	mov.l	.L3525,r0
	mov.l	r1,@(20,r15)
	mov.l	r3,@(16,r15)
	mov.l	r5,@(12,r15)
	jsr	@r0
	mov.l	r7,@(24,r15)
	mov.l	@(24,r15),r7
	mov.l	@(12,r15),r5
	mov.l	@(16,r15),r3
	mov.l	@(20,r15),r1
.L2798:
	exts.w	r0,r0
	add	r1,r0
	tst	#1,r0
	mov	#1,r1
	bf.s	.L2708
	and	r0,r1
	mov.l	.L3526,r2
	mov.l	.L3527,r4
	and	r0,r2
	mov.w	.L3528,r6
	add	r4,r2
	cmp/hi	r6,r2
	bt	.L2708
	mov.w	.L3529,r2
	mov	r0,r5
	mov.l	.L3530,r3
	and	r0,r2
	mov	r11,r10
	add	r3,r2
	mov.w	@(2,r2),r0
	shll2	r10
	extu.w	r0,r3
	mov.l	.L3531,r0
	mov.w	@r2,r7
	mov.l	@(r0,r10),r4
	shll16	r7
	mov	r5,r0
	or	r3,r7
	mov.l	r9,@(32,r15)
	mov	r4,r3
	mov.l	@(28,r15),r9
	tst	#3,r0
	mov.l	r8,@(28,r15)
	bf.s	.L2799
	add	r7,r3
	bra	.L2800
	mov.l	r3,@r2
.L2799:
	mov	r3,r6
	shlr16	r6
	mov	r3,r0
	mov.w	r6,@r2
	mov.w	r0,@(2,r2)
.L2800:
	mov	#-16,r2
	mov	r9,r6
	tst	r3,r3
	bf.s	.L2801
	and	r2,r6
	mov	#4,r1
.L2801:
	xor	r7,r4
	mov	r3,r2
	not	r4,r4
	xor	r7,r2
	and	r2,r4
	shll	r4
	movt	r9
	cmp/hs	r7,r3
	add	r9,r9
	bt.s	.L2803
	mov	#0,r0
	mov	#17,r0
.L2803:
	shll	r3
	movt	r2
	shll2	r2
	add	r2,r2
	or	r6,r2
	or	r0,r9
	or	r2,r1
	mov	#-17,r0
	and	r0,r1
	mov	#64,r0
	or	r1,r9
	mov.l	@(r0,r15),r1
	mov	#24,r8
	add	#2,r1
	bra	.L3764
	mov.l	r1,@(r0,r15)
	.align 1
.L3520:
	.short	256
.L3524:
	.short	2047
.L3528:
	.short	16380
.L3529:
	.short	16383
.L3532:
	.align 2
.L3515:
	.long	_er10_operand
.L3517:
	.long	_er09_math
.L3518:
	.long	_er09_nz
.L3519:
	.long	_er09_write
.L3531:
	.long	_cpu
.L3523:
	.long	_er_pages
.L3525:
	.long	_er_rom16.lto_priv.154
.L3526:
	.long	16777215
.L3527:
	.long	-1654784
.L3530:
	.long	_board+32800
.L2708:
	mov	r14,r0
.L3735:
	cmp/eq	#3,r0
	bf.s	.L2804
	mov	r3,r0
	mov	#-3,r0
	and	r7,r0
	mov.l	r9,@(32,r15)
	cmp/eq	#9,r0
	mov.l	@(28,r15),r9
	mov.l	r10,@(36,r15)
	mov	r11,r10
	mov.l	r8,@(28,r15)
	bt.s	.L3034
	mov	r7,r8
	mov	r7,r0
	cmp/eq	#13,r0
	bf	.L3667
.L3034:
	mov	r3,r0
	and	#7,r0
	cmp/eq	#3,r0
	bt.s	.L2806
	mov	#2,r13
	mov	#4,r13
.L2806:
	mov	r12,r0
	cmp/eq	#7,r0
	mov.l	@(36,r15),r0
	mov	#4,r1
	movt	r12
	cmp/hi	r1,r0
	bf.s	.L3035
	tst	r12,r12
	bf	.L3667
.L3035:
	mov.l	.L3541,r0
	mov	r15,r11
	mov	#1,r1
	add	#84,r11
	mov	r15,r7
	mov.l	r1,@r15
	add	#64,r7
	mov	r13,r6
	jsr	@r0
	mov	r11,r4
	tst	r0,r0
	bt.s	.L3667
	mov	r13,r0
	cmp/eq	#2,r0
	bf.s	.L2808
	mov.l	@(4,r11),r6
	exts.w	r6,r6
.L2808:
	mov.l	.L3552,r0
	add	#8,r10
	mov	r10,r1
	shll2	r1
	mov.l	@(r0,r1),r5
	mov	r8,r0
	cmp/eq	#13,r0
	bf.s	.L2809
	mov	r5,r7
	bra	.L2810
	add	r6,r7
.L2809:
	cmp/eq	#11,r0
	bf.s	.L2810
	sub	r6,r7
	mov.l	.L3535,r0
	mov	#3,r1
	mov.l	r1,@(4,r15)
	mov	#4,r1
	mov	r9,r4
	jsr	@r0
	mov.l	r1,@r15
	bra	.L2811
	mov	r0,r9
.L2810:
	mov.l	.L3552,r1
	mov	r10,r0
	shll2	r0
	mov.l	r7,@(r0,r1)
.L2811:
	mov.b	@(15,r11),r0
	extu.b	r0,r11
	mov	r8,r0
	cmp/eq	#11,r0
	bt.s	.L2812
	mov	#6,r8
	mov	r13,r0
	cmp/eq	#2,r0
	bt.s	.L2812
	mov	#8,r8
	mov.l	@(40,r15),r0
	tst	#6,r0
	bt.s	.L2812
	mov.l	@(36,r15),r0
	cmp/eq	#4,r0
	bf.s	.L2984
	tst	r12,r12
	bf	.L2812
.L2984:
	mov	#6,r8
.L2812:
	bra	.L2662
	add	r11,r8
.L2804:
	tst	#4,r0
	mov.l	@(40,r15),r0
	mov	#-1,r1
	negc	r1,r1
	and	#6,r0
	mov.l	r0,@(56,r15)
	mov	#4,r14
	mov.l	@(40,r15),r0
	tst	#6,r0
	bf.s	.L2813
	and	r3,r14
	tst	r1,r1
	bt.s	.L2813
	mov	r7,r0
	cmp/eq	#11,r0
	bf.s	.L3667
	mov	r12,r0
	cmp/eq	#1,r0
	bf.s	.L3755
	cmp/eq	#7,r0
.L3667:
	mov.w	.L3782,r3
	braf	r3
	mov.l	@(44,r15),r3
.L3782:
	.word .L3728-.L3782
.L2813:
	mov	r12,r0
	cmp/eq	#7,r0
.L3755:
	movt	r3
	tst	r1,r1
	bt.s	.L2814
	tst	r3,r3
	bt.s	.L2814
	mov	r9,r0
	tst	#6,r0
	bt.s	.L3756
	mov	#-5,r2
.L3669:
	mov.w	.L3783,r3
	braf	r3
	mov.l	@(44,r15),r3
.L3783:
	.word .L3728-.L3783
.L2814:
	mov	r12,r0
	cmp/eq	#1,r0
	movt	r2
	tst	r14,r14
	bf.s	.L2815
	mov	r13,r0
	cmp/eq	#1,r0
	bf.s	.L3036
	tst	r2,r2
	bf	.L3669
.L3036:
	mov	#4,r2
	cmp/hi	r2,r10
	bf.s	.L2815
	tst	r3,r3
	bf	.L3669
.L2815:
	mov	#-5,r2
.L3756:
	and	r7,r2
	mov	r2,r0
	cmp/eq	#8,r0
	bf.s	.L3037
	mov	r12,r0
	cmp/eq	#1,r0
	bt	.L3669
.L3037:
	mov.l	.L3537,r6
	cmp/eq	r6,r9
	bf	.L3343
	mov.l	.L3538,r6
	mov.w	.L3539,r7
	add	r8,r6
	cmp/hi	r7,r6
	bt.s	.L2985
	mov	#24,r5
.L3352:
	mov.l	.L3540,r0
	mov	r15,r6
	add	#60,r6
	mov	r9,r5
	jsr	@r0
	mov	r8,r4
	bra	.L2697
	cmp/eq	#1,r0
.L2985:
	mov	#0,r0
	mov.l	r9,@(32,r15)
	mov	r11,r10
	mov.l	@(28,r15),r9
	mov	r13,r11
	mov.l	r8,@(28,r15)
	mov	r2,r13
	mov.l	r1,@(40,r15)
	mov.l	r3,@(52,r15)
	mov	#9,r8
	bra	.L2819
	mov.l	r0,@(36,r15)
.L3343:
	mov.l	r1,@(40,r15)
	mov.l	r3,@(52,r15)
	mov.l	r9,@(32,r15)
	mov.l	r10,@(36,r15)
	mov	r11,r10
	mov.l	@(28,r15),r9
	mov	r13,r11
	mov.l	r8,@(28,r15)
	mov	r2,r13
	mov	r7,r8
.L2819:
	tst	r14,r14
	mov	#-1,r1
	mov.l	.L3541,r0
	negc	r1,r1
	add	#1,r1
	mov	r15,r7
	mov	r15,r4
	mov.l	r1,@r15
	add	#64,r7
	mov	r11,r6
	jsr	@r0
	add	#84,r4
	tst	r0,r0
	bt.s	.L3669
	mov	#88,r0
	mov.l	.L3552,r3
	mov.l	@(r0,r15),r5
	mov	r10,r0
	shll2	r0
	mov.l	@(r0,r3),r1
	mov	r11,r0
	cmp/eq	#4,r0
	bt.s	.L2821
	mov	#-1,r6
	cmp/eq	#2,r0
	bt.s	.L2988
	tst	r14,r14
	mov.w	.L3543,r6
	bra	.L3736
	nop
.L2988:
	mov.l	.L3544,r6
.L2821:
	tst	r14,r14
.L3736:
	bt.s	.L3703
	and	r1,r6
	bra	.L2822
	mov	r8,r0
.L3703:
	bra	.L3363
	mov	#-3,r0
.L2711:
	mov.l	r9,@(32,r15)
	mov	r4,r2
	mov.l	.L3545,r1
	mov.l	@(32,r15),r0
	mov.l	@(28,r15),r9
	and	r0,r1
	mov.l	r8,@(28,r15)
	mov	r7,r8
	mov.w	.L3546,r7
	mov.l	r10,@(36,r15)
	cmp/eq	r7,r1
	mov	r11,r10
	bf.s	.L2841
	mov	r13,r11
	mov.l	@(36,r15),r0
	mov	r9,r4
	mov.l	.L3552,r1
	shll2	r0
	add	r1,r0
	mov.l	@r0,r5
	swap.w	r5,r5
	mov.l	r5,@r0
	mov.l	.L3553,r0
	jsr	@r0
	mov	#4,r6
	bra	.L2662
	mov	r0,r9
.L2841:
	mov.l	.L3549,r1
	mov.l	@(32,r15),r0
	mov.w	.L3550,r6
	and	r0,r1
	cmp/eq	r6,r1
	bf.s	.L2842
	tst	#64,r0
	mov.l	@(36,r15),r3
	mov.l	.L3552,r2
	shll2	r3
	add	r3,r2
	bt.s	.L2843
	mov.l	@r2,r1
	exts.w	r1,r1
	mov.l	r1,@r2
	bra	.L2844
	mov	r8,r6
.L2843:
	exts.b	r1,r0
	mov.w	r0,@(2,r2)
	mov	#2,r6
.L2844:
	mov.l	.L3552,r0
	mov.l	@(r0,r3),r5
	mov.l	.L3553,r0
	jsr	@r0
	mov	r9,r4
	bra	.L2662
	mov	r0,r9
.L2842:
	mov.l	.L3554,r6
	mov.w	.L3555,r4
	and	r0,r6
	mov.l	.L3556,r1
	cmp/eq	r4,r6
	mov.l	.L3557,r13
	and	r0,r1
	bt.s	.L2845
	and	r0,r13
	cmp/eq	r7,r1
	bt	.L2991
	mov.w	.L3559,r1
	cmp/eq	r1,r13
	bt	.L3702
	bra	.L3329
	mov	#15,r10
.L3702:
	bra	.L3737
	mov	r3,r0
.L2845:
	cmp/eq	r7,r1
	bt.s	.L2846
	mov	#1,r11
	mov.w	.L3559,r1
	cmp/eq	r1,r13
	bf.s	.L2846
	mov	#0,r11
	mov	r3,r0
.L3737:
	tst	#1,r0
	bra	.L2846
	movt	r11
.L2991:
	mov	#1,r11
.L2846:
	mov	r5,r0
	cmp/eq	#58,r0
	bf.s	.L2849
	mov	r12,r0
	mov	r2,r0
	shlr8	r0
	shlr	r0
	mov.l	.L3560,r1
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r1),r1
	tst	r1,r1
	bt	.L2850
	mov.w	.L3561,r0
	and	r2,r0
	mov.w	@(r0,r1),r0
	bra	.L2851
	extu.w	r0,r0
	.align 1
.L3539:
	.short	143
.L3543:
	.short	255
.L3546:
	.short	18496
.L3550:
	.short	18560
.L3555:
	.short	16832
.L3559:
	.short	20096
.L3561:
	.short	2047
.L3562:
	.align 2
.L3541:
	.long	_er10_operand
.L3552:
	.long	_cpu
.L3535:
	.long	_er09_math
.L3537:
	.long	37784
.L3538:
	.long	-426860
.L3540:
	.long	_er11_stream
.L3544:
	.long	65535
.L3545:
	.long	65528
.L3553:
	.long	_er09_nz
.L3549:
	.long	65464
.L3554:
	.long	61888
.L3556:
	.long	65472
.L3557:
	.long	65408
.L3560:
	.long	_er_pages
.L2850:
	mov.l	.L3563,r0
	jsr	@r0
	mov	r2,r4
.L2851:
	mov	#64,r2
	add	r15,r2
	mov.l	@(0,r2),r1
	exts.w	r0,r0
	mov	r0,r14
	add	r1,r14
	add	#2,r1
	bra	.L2852
	mov.l	r1,@(0,r2)
.L2849:
	cmp/eq	#2,r0
	bt.s	.L2853
	cmp/eq	#5,r0
	bt.s	.L2853
	cmp/eq	#6,r0
	bt.s	.L2853
	mov.l	@(32,r15),r0
	tst	#4,r0
	bf.s	.L3672
	mov	r12,r0
	cmp/eq	#7,r0
	bf.s	.L3672
	mov	#7,r12
.L2853:
	mov.l	.L3564,r0
	mov	#0,r1
	mov.l	r1,@(8,r15)
	mov	r15,r7
	mov.l	r1,@(4,r15)
	mov	r15,r4
	mov	#8,r1
	mov.l	r1,@r15
	add	#64,r7
	mov	#2,r6
	jsr	@r0
	add	#84,r4
	tst	r0,r0
	bt.s	.L3672
	mov	#84,r0
	mov.l	@(r0,r15),r14
.L2852:
	mov.w	.L3573,r1
	cmp/eq	r1,r13
	bf.s	.L2854
	tst	r11,r11
	mov	r14,r0
	tst	#1,r0
	bf.s	.L3672
	tst	r11,r11
	bf.s	.L2855
	mov	#64,r0
.L3738:
	mov.l	r14,@(r0,r15)
	mov	r12,r0
	cmp/eq	#2,r0
	bf.s	.L3330
	cmp/eq	#6,r0
	bra	.L2863
	mov	#8,r8
.L2854:
	bt.s	.L3364
	shll2	r10
.L2855:
	mov.l	.L3574,r1
	mov	#1,r6
	mov.l	.L3567,r0
	mov	#4,r5
	mov.l	@(60,r1),r10
	add	#-4,r10
	jsr	@r0
	mov	r10,r4
	tst	r0,r0
	bf	.L3674
.L3672:
	mov.w	.L3784,r3
	braf	r3
	mov.l	@(44,r15),r3
.L3784:
	.word .L3728-.L3784
.L3674:
	mov.w	.L3573,r1
	cmp/eq	r1,r13
	bf.s	.L2858
	mov	r14,r5
	mov	#64,r0
	mov.l	@(r0,r15),r5
.L2858:
	mov.l	.L3569,r1
	jsr	@r1
	mov	r10,r4
	mov.l	.L3574,r3
	mov.w	.L3573,r1
	cmp/eq	r1,r13
	bt.s	.L3701
	mov.l	r10,@(60,r3)
	bra	.L3331
	mov	r12,r0
.L3701:
	bra	.L3738
	mov	#64,r0
.L3330:
	bt	.L2861
	mov	r12,r0
.L3744:
	cmp/eq	#7,r0
.L3758:
	mov.l	@(36,r15),r0
	movt	r1
	cmp/eq	#3,r0
	bf.s	.L3765
	tst	r1,r1
	bt.s	.L3757
	cmp/eq	#1,r0
.L2861:
	mov.w	.L3573,r1
	cmp/eq	r1,r13
	bt.s	.L2863
	mov	#14,r8
	bra	.L2863
	mov	#12,r8
.L3765:
	cmp/eq	#1,r0
.L3757:
	bf.s	.L3038
	tst	r1,r1
	bf.s	.L2863
	mov	#12,r8
.L3038:
	mov.w	.L3573,r1
	cmp/eq	r1,r13
	bf.s	.L2863
	mov	#8,r8
	mov	#10,r8
.L2863:
	tst	r11,r11
	bt.s	.L3346
	mov	#8,r1
	bra	.L3733
	add	r1,r8
.L3364:
	mov.l	.L3574,r1
	mov	r12,r0
	add	r1,r10
	mov.l	r14,@(32,r10)
	cmp/eq	#2,r0
	bt.s	.L2864
	mov	#0,r1
	cmp/eq	#6,r0
	bf.s	.L3758
	cmp/eq	#7,r0
	mov	#12,r8
.L3346:
	mov	#0,r1
.L2864:
	add	r1,r8
.L3733:
	bra	.L3726
	mov	#64,r0
	.align 1
.L3573:
	.short	20096
.L3575:
	.align 2
.L3563:
	.long	_er_rom16.lto_priv.154
.L3564:
	.long	_er09_ea
.L3574:
	.long	_cpu
.L3567:
	.long	_er09_span
.L3569:
	.long	_fw4.lto_priv.163
.L3329:
	shlr8	r0
	and	r0,r10
	mov	r11,r0
	cmp/eq	#8,r0
	bt.s	.L3675
	mov	r10,r1
	add	#-2,r1
	mov	#-3,r2
	tst	r2,r1
	bt.s	.L3759
	mov	r12,r0
	add	#-4,r1
	mov	#-5,r3
	tst	r3,r1
	bf	.L3675
.L3759:
	cmp/eq	#1,r0
	bt.s	.L3675
	mov.l	@(32,r15),r0
	tst	#6,r0
	bt.s	.L3039
	mov	r12,r0
	cmp/eq	#7,r0
	bt	.L3675
.L3039:
	mov	r10,r0
	cmp/eq	#10,r0
	mov	#-1,r1
	mov.l	.L3582,r0
	negc	r1,r1
	mov	r15,r8
	add	#1,r1
	add	#84,r8
	mov	r15,r7
	mov.l	r1,@r15
	add	#64,r7
	mov	r11,r6
	jsr	@r0
	mov	r8,r4
	tst	r0,r0
	bf.s	.L3677
	mov	r10,r0
.L3675:
	mov.w	.L3785,r3
	braf	r3
	mov.l	@(44,r15),r3
.L3785:
	.word .L3728-.L3785
.L3677:
	cmp/eq	#2,r0
	bt	.L3700
	bra	.L2871
	cmp/eq	#4,r0
.L3700:
	mov.b	@(12,r8),r0
	cmp/eq	#2,r0
	bf.s	.L2872
	mov	#0,r13
	mov	r11,r0
	cmp/eq	#1,r0
	bf.s	.L2873
	mov.l	@r8,r4
	mov.l	.L3577,r0
	jsr	@r0
	nop
	bra	.L2872
	nop
.L2873:
	cmp/eq	#2,r0
	bf	.L2874
	mov.l	.L3578,r0
	jsr	@r0
	nop
	bra	.L2872
	nop
.L2874:
	mov.l	.L3579,r0
	jsr	@r0
	nop
	bra	.L2872
	nop
.L3337:
	cmp/eq	#6,r0
	bf.s	.L2872
	mov	r6,r13
	not	r6,r6
	mov	r6,r13
.L2872:
	mov.l	.L3580,r0
	mov	r9,r4
	mov	r11,r6
	jsr	@r0
	mov	r13,r5
	mov	r0,r9
	mov	r10,r0
	cmp/eq	#10,r0
	bt	.L2877
.L2875:
	mov.l	.L3581,r1
	mov	#0,r7
	mov	r13,r6
	mov	r11,r5
	jsr	@r1
	mov	r8,r4
.L2877:
	mov.b	@(15,r8),r0
	extu.b	r0,r8
	mov	r10,r0
	cmp/eq	#10,r0
	bt.s	.L2878
	mov	#4,r0
	tst	r12,r12
	bf.s	.L2879
	mov	r11,r0
	cmp/eq	#4,r0
	bf.s	.L2878
	mov	#4,r0
	bra	.L2878
	mov	#6,r0
.L2879:
	cmp/eq	#4,r0
	bt.s	.L2878
	mov	#12,r0
	mov	#8,r0
.L2878:
	add	r0,r8
.L3731:
	bra	.L3726
	mov	#64,r0
.L2704:
	mov	r13,r0
	mov.l	r9,@(32,r15)
	cmp/eq	#8,r0
	mov.l	@(28,r15),r9
	mov.l	r10,@(36,r15)
	mov	r11,r10
	mov.l	r8,@(28,r15)
	bf.s	.L2880
	mov	r13,r11
	mov.l	@(40,r15),r0
	tst	#6,r0
	bt.s	.L3678
	mov.l	@(32,r15),r0
	tst	#6,r0
	bt.s	.L3040
	mov	r12,r0
	cmp/eq	#7,r0
	bt	.L3678
.L3040:
	mov.l	.L3582,r0
	mov	r15,r8
	mov	#2,r2
	add	#84,r8
	mov	r15,r7
	mov.l	r1,@(20,r15)
	add	#64,r7
	mov.l	r2,@r15
	mov	#2,r6
	jsr	@r0
	mov	r8,r4
	tst	r0,r0
	bf.s	.L3684
	mov.l	@(20,r15),r1
.L3678:
	mov.w	.L3786,r3
	braf	r3
	mov.l	@(44,r15),r3
.L3786:
	.word .L3728-.L3786
.L3684:
	mov	r1,r0
	and	#3,r0
	mov.l	r0,@(40,r15)
	mov	#1,r10
	mov.b	@(15,r8),r0
	mov	#2,r11
	mov.l	@(4,r8),r1
	extu.b	r0,r8
	mov.l	.L3589,r7
	bra	.L2882
	add	#8,r8
.L2880:
	mov.l	@(32,r15),r0
	tst	#32,r0
	bt.s	.L2883
	tst	r10,r10
	mov.l	.L3585,r1
	mov	r10,r0
	shll2	r0
	mov.l	@(r0,r1),r0
	mov	#63,r10
	bra	.L2884
	and	r0,r10
.L2883:
	bf	.L2884
	mov	#8,r10
.L2884:
	mov.l	@(40,r15),r0
	mov.l	.L3585,r2
	and	#3,r0
	mov.l	r0,@(40,r15)
	mov.l	@(36,r15),r0
	shll2	r0
	mov.l	@(r0,r2),r1
	mov	r11,r0
	cmp/eq	#4,r0
	bt.s	.L2885
	mov	#-1,r0
	mov	r11,r0
	cmp/eq	#2,r0
	bt	.L3006
	mov.w	.L3588,r0
	bra	.L3739
	and	r0,r1
.L3006:
	mov.l	.L3589,r0
.L2885:
	and	r0,r1
.L3739:
	mov	r11,r0
	cmp/eq	#4,r0
	bt.s	.L2886
	mov	#8,r0
	mov	#6,r0
.L2886:
	mov	r10,r8
	add	r8,r8
	mov	r15,r2
	add	#84,r2
	add	r0,r8
	mov	#0,r0
	mov.b	r0,@(12,r2)
	mov.l	@(36,r15),r0
	mov.b	r0,@(13,r2)
	mov	r11,r0
	cmp/eq	#4,r0
	bt.s	.L2882
	mov	#-1,r7
	cmp/eq	#2,r0
	bt.s	.L3009
	mov	r9,r0
	mov.w	.L3588,r7
	bra	.L3768
	tst	#16,r0
.L3009:
	mov.l	.L3589,r7
.L2882:
	mov	r9,r0
	tst	#16,r0
.L3768:
	mov	#-1,r3
	negc	r3,r3
	tst	r10,r10
	bf.s	.L2887
	mov.l	@(32,r15),r2
	mov.l	@(40,r15),r0
	cmp/eq	#2,r0
	bt.s	.L3699
	mov	#0,r14
	bra	.L3010
	mov	#0,r12
.L3699:
	mov	r3,r12
	bra	.L2888
	mov	r1,r13
.L2887:
	mov	#-1,r14
	mov.l	.L3590,r12
	swap.b	r2,r0
	mov	r11,r2
	shll2	r2
	add	r2,r2
	tst	#1,r0
	mov	r2,r13
	negc	r14,r14
	add	#-1,r13
	mov	#1,r4
	jsr	@r12
	mov	r13,r0
	mov	r0,r6
	mov.l	@(40,r15),r0
	mov	#1,r5
	cmp/hi	r5,r0
	bt.s	.L3766
	mov	r12,r5
	tst	r14,r14
	bt.s	.L2890
	cmp/hs	r10,r2
	bf.s	.L2891
	mov	#0,r12
	mov.l	.L3594,r3
	mov	r2,r0
	sub	r10,r0
	mov	r1,r4
	jsr	@r3
	mov	#1,r12
	and	r0,r12
.L2891:
	cmp/hi	r10,r2
	bt.s	.L3698
	mov	r1,r4
	bra	.L2892
	mov.l	@(40,r15),r0
.L3698:
	jsr	@r5
	mov	r10,r0
	mov	r0,r13
	mov.l	@(40,r15),r0
	tst	r0,r0
	bt.s	.L3697
	and	r7,r13
	bra	.L3741
	mov	r12,r3
.L3697:
	mov	r1,r0
	add	r0,r0
	xor	r0,r1
	mov	r2,r0
	and	r7,r1
	sub	r10,r0
	jsr	@r5
	mov	r7,r4
	tst	r0,r1
	mov	#-1,r14
	negc	r14,r14
	bra	.L2888
	mov	r12,r3
.L2890:
	bf.s	.L2894
	mov.l	@(40,r15),r0
	mov.l	.L3594,r3
	mov	r10,r0
	add	#-1,r0
	mov	r1,r4
	jsr	@r3
	mov	#1,r12
	bra	.L2895
	and	r0,r12
.L2894:
	tst	r0,r0
	bf.s	.L2895
	mov	#0,r12
	tst	r1,r6
	mov	#-1,r12
	negc	r12,r12
.L2895:
	mov.l	@(40,r15),r0
	tst	r0,r0
	bf.s	.L2897
	cmp/hi	r10,r2
	mov	r11,r0
	cmp/eq	#1,r0
	bt.s	.L2899
	exts.b	r1,r4
	cmp/eq	#2,r0
	bf.s	.L2899
	mov	r1,r4
	exts.w	r1,r4
.L2899:
	cmp/hi	r10,r2
	bf.s	.L2901
	tst	r1,r6
	mov.l	.L3593,r0
	mov	r10,r5
	jsr	@r0
	mov.l	r7,@(24,r15)
	mov.l	@(24,r15),r7
	mov	r0,r13
	mov	r12,r3
	and	r7,r13
	bra	.L2888
	mov	#0,r14
.L2901:
	mov	r6,r14
	and	r1,r14
	bf.s	.L3696
	mov	r12,r3
	bra	.L2888
	mov	#0,r13
.L3696:
	mov	#0,r14
	bra	.L2888
	mov	r7,r13
.L2897:
	bf.s	.L3014
	mov	r1,r4
	mov.l	.L3594,r13
	jsr	@r13
	mov	r10,r0
	mov	r0,r13
	bra	.L2888
	mov	r12,r3
.L3766:
	cmp/eq	#3,r0
	bt.s	.L3333
	mov	r10,r5
	mov	r2,r4
	add	#1,r4
	bra	.L2902
	not	r2,r2
	.align 1
.L3588:
	.short	255
.L3595:
	.align 2
.L3582:
	.long	_er10_operand
.L3577:
	.long	_fr1.lto_priv.158
.L3578:
	.long	_fr2.lto_priv.159
.L3579:
	.long	_fr4.lto_priv.160
.L3580:
	.long	_er09_nz
.L3581:
	.long	_er09_write
.L3589:
	.long	65535
.L3585:
	.long	_cpu
.L3590:
	.long	___ashlsi3_r0
.L3594:
	.long	___lshrsi3_r0
.L3593:
	.long	___ashrsi3
.L3333:
	mov	r13,r0
	tst	r10,r13
	bt.s	.L2903
	and	r10,r0
	tst	r14,r14
	sub	r0,r2
	mov.l	.L3596,r13
	bt.s	.L2904
	mov	r1,r4
	jsr	@r12
	nop
	mov	r0,r12
	jsr	@r13
	mov	r2,r0
	or	r0,r12
	mov	r12,r1
	bra	.L2905
	and	r7,r1
.L2904:
	jsr	@r13
	nop
	mov	r0,r13
	jsr	@r12
	mov	r2,r0
	or	r13,r0
	mov	r0,r1
	bra	.L2906
	and	r7,r1
.L2903:
	tst	r14,r14
	bt.s	.L3760
	tst	r1,r6
.L2905:
	mov	#1,r12
	and	r1,r12
	mov	r1,r13
	bra	.L2888
	mov	#0,r14
.L2906:
	tst	r1,r6
.L3760:
	mov	#-1,r12
	negc	r12,r12
	mov	r1,r13
	bra	.L2888
	mov	#0,r14
.L2902:
	cmp/hs	r4,r5
	bf.s	.L3365
	mov	r3,r12
	bra	.L2902
	add	r2,r5
.L3365:
	mov	r1,r13
	add	#1,r5
.L2908:
	dt	r5
	bt.s	.L3347
	tst	r14,r14
	bt.s	.L2909
	mov	r13,r0
	tst	r13,r6
	add	r13,r13
	or	r12,r13
	mov	#-1,r1
	and	r7,r13
	bra	.L2908
	negc	r1,r12
.L2909:
	shlr	r13
	tst	r12,r12
	bt.s	.L2911
	and	#1,r0
	mov	r6,r12
.L2911:
	or	r12,r13
	bra	.L2908
	mov	r0,r12
.L3347:
	mov	r12,r3
.L3741:
	bra	.L2888
	mov	#0,r14
.L3010:
	bra	.L2888
	mov	r1,r13
.L3014:
	mov	r12,r3
	mov	#0,r13
.L2888:
	mov.l	.L3621,r0
	mov	r11,r6
	mov.l	r3,@(16,r15)
	mov	r13,r5
	jsr	@r0
	mov	r9,r4
	tst	r14,r14
	or	r12,r0
	bt.s	.L2913
	mov.l	@(16,r15),r3
	mov	#2,r14
.L2913:
	mov	r0,r9
	tst	r10,r10
	bt.s	.L2914
	or	r14,r9
	mov.l	@(40,r15),r0
	cmp/eq	#3,r0
	bt.s	.L2914
	shll2	r3
	mov	#-17,r0
	and	r0,r9
	shll2	r3
	or	r3,r9
.L2914:
	mov.l	.L3622,r1
	mov	r15,r4
	mov	#0,r7
	mov	r13,r6
	mov	r11,r5
	jsr	@r1
	add	#84,r4
	bra	.L3726
	mov	#64,r0
.L3340:
	mov.l	@(28,r15),r9
	mov.l	r8,@(28,r15)
	mov	r7,r8
.L2662:
	mov	#64,r0
.L3726:
.L3764:
	mov.l	.L3617,r3
	mov.l	@(r0,r15),r1
	mov.l	@(48,r15),r2
	mov.l	@(28,r15),r0
	mov.l	r1,@(0,r3)
	mov.l	r0,@(4,r3)
	mov.l	@(52,r2),r1
	mov.l	@(32,r15),r0
	sub	r8,r1
	mov.l	r1,@(52,r2)
	mov.w	r0,@(10,r3)
	mov	r9,r0
	mov.w	r0,@(8,r3)
.L3683:
	mov.w	.L3787,r2
	braf	r2
	nop
.L3787:
	.word .L2915-.L3787
.L2697:
.L3729:
	bt.s	.L3683
	tst	r0,r0
	bf.s	.L3716
	cmp/eq	#3,r0
	mov.w	.L3788,r3
	braf	r3
	mov.l	@(44,r15),r3
.L3788:
	.word .L3728-.L3788
.L3716:
	mov.l	.L3617,r3
	bt.s	.L2926
	mov.l	@(0,r3),r8
	mov	#1,r1
	mov.l	@(60,r15),r9
	mov.w	.L3789,r4
	braf	r4
	mov.l	r1,@(44,r15)
.L3789:
	.word .L2917-.L3789
.L3359:
	mov.l	.L3601,r1
	shlr2	r0
	mov.b	@(r0,r1),r1
	mov	r2,r0
	mov.l	.L3602,r2
	shlr	r0
	and	#7,r0
	mov.b	@(r0,r2),r2
	extu.b	r1,r1
	tst	r2,r1
	bt.s	.L3334
	mov	#45,r2
	bra	.L2926
	nop
.L3360:
	mov.l	.L3603,r2
	add	r0,r2
	cmp/hi	r1,r2
	bf	.L2926
	mov.l	.L3604,r2
	cmp/hi	r2,r0
	bf	.L2926
	mov.l	.L3605,r2
	add	r0,r2
	cmp/hi	r1,r2
	bf	.L2926
	mov.l	.L3606,r1
	cmp/hi	r1,r0
	bf	.L3687
	bra	.L2926
	nop
.L3334:
	mov.l	@(28,r15),r0
	mov.l	.L3607,r3
	add	r0,r3
	cmp/hi	r2,r3
	bf	.L2926
	mov.w	.L3608,r2
	cmp/eq	r2,r0
	bf	.L2921
	mov.l	.L3617,r2
	mov.l	@(4,r2),r3
	mov.w	.L3610,r2
	cmp/eq	r2,r3
	bf	.L3688
	bra	.L2926
	nop
.L2921:
	mov.l	.L3611,r2
	cmp/eq	r2,r0
	bf.s	.L2923
	tst	r1,r1
	mov.l	.L3617,r2
	mov.l	@(4,r2),r3
	mov.l	.L3613,r2
	cmp/eq	r2,r3
	bt	.L2926
.L3688:
	bra	.L3335
	tst	r1,r1
.L2923:
	bt.s	.L3687
	mov.l	@(28,r15),r0
	mov	#12,r1
	mov.w	.L3614,r2
	add	r0,r2
	cmp/hi	r1,r2
	bf	.L2926
.L2931:
	mov.l	.L3617,r1
	mov.w	@(10,r1),r0
	mov.l	@(4,r1),r4
	mov.l	.L3618,r1
	jsr	@r1
	extu.w	r0,r5
.L3687:
	mov.w	.L3790,r2
	braf	r2
	mov	#1,r2
.L3790:
	.word .L3742-.L3790
.L2926:
	mov.l	.L3617,r1
	mov.w	@(10,r1),r0
	mov.l	@(4,r1),r4
	mov.l	.L3618,r1
	jsr	@r1
	extu.w	r0,r5
	bra	.L2638
	mov	#1,r0
.L2871:
	bt.s	.L3694
	mov.l	@(4,r8),r6
	bra	.L3337
	mov	r10,r0
.L3694:
	mov.l	.L3620,r0
	neg	r6,r13
	mov	#2,r1
	mov	r9,r4
	mov.l	r1,@(4,r15)
	mov	r13,r7
	mov.l	r11,@r15
	jsr	@r0
	mov	#0,r5
	bra	.L2875
	mov	r0,r9
.L2822:
	cmp/eq	#9,r0
	bf.s	.L3761
	mov	r8,r0
.L2929:
	mov	r8,r0
	cmp/eq	#11,r0
	mov	r5,r13
	movt	r2
	sub	r6,r13
	bra	.L3345
	add	#2,r2
.L3363:
	and	r8,r0
	mov	r5,r1
	cmp/eq	#9,r0
	mov	r6,r5
	bt.s	.L2929
	mov	r1,r6
	mov	r8,r0
.L3761:
	cmp/eq	#13,r0
	bf.s	.L2826
	cmp/eq	#8,r0
	mov	r5,r13
	add	r6,r13
	mov	#1,r2
.L3345:
	mov.l	.L3620,r0
	mov	r9,r4
	mov.l	r2,@(4,r15)
	mov	r13,r7
	jsr	@r0
	mov.l	r11,@r15
	bra	.L2825
	mov	r0,r9
.L2826:
	bf.s	.L2827
	mov	r13,r0
	mov	r5,r13
	bra	.L2828
	or	r6,r13
.L2827:
	cmp/eq	#8,r0
	mov	r5,r13
	bf.s	.L2828
	xor	r6,r13
	mov	r5,r13
	and	r6,r13
.L2828:
	mov.l	.L3621,r0
	mov	r9,r4
	mov	r11,r6
	jsr	@r0
	mov	r13,r5
	mov	r0,r9
.L2825:
	mov	r15,r1
	mov	r8,r0
	add	#84,r1
	cmp/eq	#11,r0
	bf.s	.L2830
	mov.l	r1,@(44,r15)
	mov.l	@(40,r15),r3
	tst	r3,r3
	bf.s	.L2830
	mov	r11,r0
	cmp/eq	#4,r0
.L3769:
	bf	.L2832
	bra	.L2838
	mov	#6,r8
.L2830:
	tst	r14,r14
	mov.l	.L3622,r2
	bt.s	.L2833
	mov	r14,r0
	mov	r15,r4
	mov	#0,r7
	mov	r13,r6
	mov	r11,r5
	jsr	@r2
	add	#84,r4
	tst	r12,r12
	bt.s	.L2834
	mov	r11,r0
	bra	.L3366
	cmp/eq	#4,r0
.L2833:
	mov	r15,r4
	add	#68,r4
	mov.b	r0,@(12,r4)
	mov	r10,r0
	mov.b	r0,@(13,r4)
	mov	#0,r7
	mov	r13,r6
	jsr	@r2
	mov	r11,r5
	mov	r8,r0
	cmp/eq	#11,r0
	bf.s	.L3328
	mov	r11,r0
	bra	.L3769
	cmp/eq	#4,r0
.L2834:
	cmp/eq	#4,r0
	bt	.L2839
.L2832:
	bra	.L2838
	mov	#4,r8
	.align 1
.L3608:
	.short	19814
.L3610:
	.short	19824
.L3614:
	.short	-3504
.L3623:
	.align 2
.L3596:
	.long	___lshrsi3_r0
.L3621:
	.long	_er09_nz
.L3622:
	.long	_er09_write
.L3617:
	.long	_cpu+64
.L3601:
	.long	_er_legacy_buckets_exact.lto_priv.314
.L3602:
	.long	_er_legacy_masks.lto_priv.315
.L3603:
	.long	-430744
.L3604:
	.long	430157
.L3605:
	.long	-430804
.L3606:
	.long	430863
.L3607:
	.long	-47392
.L3611:
	.long	45508
.L3613:
	.long	45516
.L3618:
	.long	_er09_sync_fault
.L3620:
	.long	_er09_math
.L3328:
	cmp/eq	#4,r0
	bf.s	.L2838
	mov	#4,r8
	mov.l	@(56,r15),r0
	tst	r0,r0
	bt.s	.L2838
	mov	#8,r8
	mov.l	@(36,r15),r0
	cmp/eq	#4,r0
	bt.s	.L3367
	mov.l	@(52,r15),r1
	bra	.L2838
	mov	#6,r8
.L3366:
	bt.s	.L2838
	mov	#12,r8
.L2839:
	bra	.L2838
	mov	#8,r8
.L3367:
	tst	r1,r1
	bf	.L2839
	bra	.L2838
	mov	#6,r8
.L2838:
	mov.l	@(44,r15),r2
	mov.b	@(15,r2),r0
	extu.b	r0,r0
	bra	.L2662
	add	r0,r8
.L3331:
	cmp/eq	#2,r0
	bf.s	.L3338
	mov	#8,r1
	bra	.L3733
	add	r1,r8
.L2892:
	tst	r0,r0
	bf.s	.L3368
	tst	r1,r1
	mov	#-1,r14
	negc	r14,r14
	mov	r12,r3
	bra	.L2888
	mov	#0,r13
.L3368:
	mov	r12,r3
	mov	#0,r14
	bra	.L2888
	mov	#0,r13
.L3335:
	bt	.L3693
	bra	.L2931
	nop
.L3693:
	mov.w	.L3791,r2
	braf	r2
	mov	#1,r2
.L3791:
	.word .L3742-.L3791
.L3338:
	cmp/eq	#6,r0
	bt	.L3692
	bra	.L3744
	mov	r12,r0
.L3692:
	mov	#12,r8
	bra	.L2864
	mov	#8,r1
.L2638:
	add	#100,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r14
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.size	_er09_run.lto_priv.309, .-_er09_run.lto_priv.309
	.section	.text.er17_actor_position.lto_priv.310,"ax",@progbits
	.align 1
	.global	_er17_actor_position.lto_priv.310
	.hidden	_er17_actor_position.lto_priv.310
	.type	_er17_actor_position.lto_priv.310, @function
_er17_actor_position.lto_priv.310:
	mov.l	r8,@-r15
	mov.l	r9,@-r15
	mov.l	r10,@-r15
	mov.l	r11,@-r15
	mov.l	r12,@-r15
	mov.l	r13,@-r15
	mov.l	r14,@-r15
	mov.l	.L3879,r12
	sts.l	pr,@-r15
	mov.l	.L3880,r1
	mov.l	@(52,r12),r11
	mov.l	.L3881,r0
	and	r11,r1
	mov.w	.L3882,r2
	add	r0,r1
	cmp/hi	r2,r1
	bt.s	.L4014
	mov	r4,r9
	shlr	r1
	bt	.L4014
	mov	r12,r10
	mov.l	.L3883,r1
	add	#64,r10
	mov.w	@(8,r10),r0
	cmp/eq	r1,r4
	bf.s	.L4072
	extu.w	r0,r8
	bra	.L3794
	mov	r11,r4
.L4072:
	cmp/hi	r1,r4
	bt.s	.L3795
	add	#-26,r1
	cmp/eq	r1,r4
	bf.s	.L4071
	cmp/hi	r1,r4
	bra	.L3796
	nop
.L4071:
	bt.s	.L3797
	add	#-12,r1
	cmp/eq	r1,r4
	bf.s	.L4070
	cmp/hi	r1,r4
	bra	.L3798
	nop
.L4070:
	bt.s	.L3799
	add	#-8,r1
	cmp/eq	r1,r4
	bf.s	.L4069
	add	#4,r1
	bra	.L3800
	mov	r11,r4
.L4069:
	cmp/eq	r1,r4
	bf	.L4068
	bra	.L3801
	nop
.L4068:
.L4014:
	bra	.L4073
	mov	#0,r0
.L3799:
	mov.l	.L3884,r1
	cmp/eq	r1,r4
	bf.s	.L4067
	add	#4,r1
	bra	.L3802
	nop
.L4067:
	cmp/eq	r1,r4
	bf	.L4066
	bra	.L3803
	nop
.L4066:
	bra	.L4073
	mov	#0,r0
.L3797:
	mov.l	.L3885,r1
	cmp/eq	r1,r4
	bf.s	.L4065
	cmp/hi	r1,r4
	bra	.L3804
	nop
.L4065:
	bt.s	.L3805
	add	#-6,r1
	cmp/eq	r1,r4
	bf.s	.L4064
	add	#4,r1
	bra	.L4074
	mov.l	@(4,r12),r6
.L4064:
	cmp/eq	r1,r4
	bf	.L4027
	bra	.L3807
	nop
.L4027:
	bra	.L4073
	mov	#0,r0
.L3805:
	mov.l	.L3886,r1
	cmp/eq	r1,r4
	bf	.L4062
	bra	.L3808
	nop
.L4062:
	add	#2,r1
	cmp/eq	r1,r4
	bf.s	.L4061
	add	#-6,r1
	bra	.L3809
	nop
.L4061:
	cmp/eq	r1,r4
	bf	.L4027
	bra	.L4075
	mov.l	@(4,r12),r6
.L3795:
	mov.l	.L3887,r1
	cmp/eq	r1,r4
	bf.s	.L4059
	cmp/hi	r1,r4
	bra	.L3811
	nop
.L4059:
	bt.s	.L3812
	add	#-14,r1
	cmp/eq	r1,r4
	bf.s	.L4058
	cmp/hi	r1,r4
	bra	.L3813
	nop
.L4058:
	bt.s	.L3814
	add	#-8,r1
	cmp/eq	r1,r4
	bf	.L4040
	bra	.L3815
	nop
.L4040:
	add	#2,r1
	cmp/eq	r1,r4
	bf	.L4056
	bra	.L4076
	mov.l	@(28,r12),r9
.L4056:
	bra	.L4073
	mov	#0,r0
.L3814:
	mov.l	.L3888,r1
	cmp/eq	r1,r4
	bf.s	.L4055
	add	#4,r1
	bra	.L3817
	nop
.L4055:
	cmp/eq	r1,r4
	bf	.L4054
	bra	.L3818
	nop
.L4054:
	bra	.L4073
	mov	#0,r0
	.align 1
.L3882:
	.short	16362
.L3889:
	.align 2
.L3879:
	.long	_cpu
.L3880:
	.long	16777215
.L3881:
	.long	-1654784
.L3883:
	.long	430910
.L3884:
	.long	430876
.L3885:
	.long	430892
.L3886:
	.long	430902
.L3887:
	.long	430936
.L3888:
	.long	430928
.L3812:
	mov.l	.L3890,r1
	cmp/eq	r1,r4
	bf.s	.L4053
	cmp/hi	r1,r4
	bra	.L4077
	mov.l	@(28,r12),r9
.L4053:
	bt.s	.L3820
	add	#-6,r1
	cmp/eq	r1,r4
	bf.s	.L4052
	add	#4,r1
	bra	.L4078
	mov.l	@(4,r12),r6
.L4052:
	cmp/eq	r1,r4
	bf	.L4039
	bra	.L3822
	nop
.L4039:
	bra	.L3851
	mov	#0,r0
.L3820:
	mov.l	.L3891,r1
	cmp/eq	r1,r4
	bf	.L4050
	bra	.L3823
	nop
.L4050:
	add	#2,r1
	cmp/eq	r1,r4
	bf.s	.L4049
	add	#-6,r1
	bra	.L4079
	mov.l	@(28,r12),r9
.L4049:
	cmp/eq	r1,r4
	bf	.L4039
	bra	.L4080
	mov.l	@(4,r12),r6
.L3800:
	mov.l	.L3896,r0
	jsr	@r0
	add	#20,r4
	tst	r0,r0
	movt	r2
	mov	#-1,r1
	tst	#128,r0
	mov	#-16,r3
	and	r8,r3
	negc	r1,r8
	shll2	r8
	add	r8,r8
	shll2	r2
	or	r3,r8
	or	r2,r8
	mov.l	.L3901,r1
	mov.l	.L3900,r2
	mov.w	.L3899,r0
	mov.l	r1,@(0,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-12,r1
	mov	r8,r0
	mov.l	r9,@(4,r10)
	cmp/pl	r1
	mov.w	r0,@(8,r10)
	bt.s	.L3801
	mov.l	r1,@(52,r2)
	bra	.L4081
	mov	#1,r0
.L3794:
	mov.l	.L3896,r0
	jsr	@r0
	add	#20,r4
	tst	r0,r0
	movt	r2
	mov	#-1,r1
	tst	#128,r0
	mov	#-16,r3
	and	r8,r3
	negc	r1,r8
	shll2	r8
	add	r8,r8
	shll2	r2
	or	r3,r8
	or	r2,r8
	mov.l	.L3897,r1
	mov.l	.L3900,r2
	mov.w	.L3899,r0
	mov.l	r1,@(0,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-12,r1
	mov	r8,r0
	mov.l	r9,@(4,r10)
	cmp/pl	r1
	mov.w	r0,@(8,r10)
	bf.s	.L4057
	mov.l	r1,@(52,r2)
	bra	.L3815
	nop
.L4057:
	bra	.L4081
	mov	#1,r0
.L3801:
	mov.l	.L3900,r2
	mov	r8,r0
	tst	#4,r0
	extu.w	r8,r5
	mov.l	.L3901,r7
	mov.w	.L3902,r3
	bt.s	.L3829
	mov.l	@(52,r2),r1
	mov.l	.L3903,r6
	mov	r3,r0
	add	#-10,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bt.s	.L3798
	mov.l	r1,@(52,r2)
.L4042:
	bra	.L4081
	mov	#1,r0
.L3829:
	mov.l	.L3904,r6
	mov	r3,r0
	mov.w	r0,@(10,r10)
	add	#-8,r1
	mov	r5,r0
	mov.w	r0,@(8,r10)
	mov	#1,r0
	mov.l	r6,@(0,r10)
	mov.l	r7,@(4,r10)
	bra	.L3792
	mov.l	r1,@(52,r2)
	.align 1
.L3899:
	.short	18989
.L3902:
	.short	26370
.L3905:
	.align 2
.L3890:
	.long	430944
.L3891:
	.long	430954
.L3896:
	.long	_fr1.lto_priv.158
.L3901:
	.long	430868
.L3900:
	.long	_cpu+188
.L3897:
	.long	430914
.L3903:
	.long	430872
.L3904:
	.long	430870
.L3798:
	mov.l	.L3936,r0
	mov	r11,r14
	add	#17,r14
	jsr	@r0
	mov	r14,r4
	mov	r0,r13
	mov.l	.L3937,r9
	mov	#1,r4
	mov.l	@(28,r12),r0
	mov	r13,r5
	mov.l	.L3938,r1
	jsr	@r9
	and	#7,r0
	or	r0,r5
	mov	r0,r9
	extu.b	r5,r5
	jsr	@r1
	mov	r14,r4
	mov.l	.L3909,r1
	tst	r9,r13
	mov.l	.L3931,r2
	mov	#-5,r0
	and	r8,r0
	movt	r8
	shll2	r8
	mov.l	r1,@(0,r10)
	add	#-4,r1
	or	r0,r8
	mov.l	r1,@(4,r10)
	mov.w	.L3911,r0
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-16,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L4042
	mov.l	r1,@(52,r2)
.L3802:
	mov.l	.L3912,r0
	mov	r11,r4
	jsr	@r0
	add	#4,r4
	tst	r0,r0
	mov.w	r0,@(6,r12)
	swap.b	r0,r0
	movt	r2
	mov	#-1,r1
	tst	#128,r0
	mov	#-16,r3
	and	r8,r3
	negc	r1,r8
	shll2	r8
	add	r8,r8
	shll2	r2
	mov.l	.L3913,r1
	or	r3,r8
	or	r2,r8
	mov.l	.L3931,r2
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.w	.L3915,r0
	mov.l	r1,@(4,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-12,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L4042
	mov.l	r1,@(52,r2)
.L3803:
	mov.l	.L3936,r0
	mov	r11,r4
	jsr	@r0
	add	#21,r4
	tst	r0,r0
	movt	r2
	mov	#-1,r1
	tst	#128,r0
	mov	#-16,r3
	and	r8,r3
	negc	r1,r8
	shll2	r8
	add	r8,r8
	shll2	r2
	mov.l	.L3921,r1
	or	r3,r8
	or	r2,r8
	mov.l	.L3931,r2
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.w	.L3919,r0
	mov.l	r1,@(4,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-12,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L4043
	mov.l	r1,@(52,r2)
.L3796:
	mov.l	.L3931,r2
	mov	r8,r0
	tst	#4,r0
	extu.w	r8,r5
	mov.l	.L3921,r7
	mov.w	.L3922,r3
	bf.s	.L3833
	mov.l	@(52,r2),r1
	mov.l	.L3923,r6
	mov	r3,r0
	add	#-10,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bf.s	.L4060
	mov.l	r1,@(52,r2)
	bra	.L3810
	mov.l	@(4,r12),r6
.L4060:
.L4043:
	bra	.L4081
	mov	#1,r0
.L3833:
	mov.l	.L3924,r6
	mov	r3,r0
	add	#-8,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bf.s	.L4043
	mov.l	r1,@(52,r2)
.L3806:
	mov.l	@(4,r12),r6
.L4074:
	mov	#-16,r7
	mov.w	.L3925,r2
	extu.w	r6,r6
	mov.w	.L3926,r5
	add	r6,r2
	extu.w	r2,r2
	mov	r2,r1
	xor	r6,r1
	and	r6,r1
	tst	r2,r2
	swap.b	r1,r0
	movt	r3
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r1
	tst	r5,r2
	mov	#-1,r2
	and	r8,r7
	negc	r2,r8
	mov.w	.L3927,r2
	shll2	r8
	add	r8,r8
	cmp/hs	r6,r2
	movt	r0
	add	r1,r1
	or	r0,r8
	or	r1,r8
	mov.l	.L3932,r1
	shll2	r3
	mov.l	.L3931,r2
	or	r7,r8
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.w	.L3930,r0
	or	r3,r8
	mov.l	r1,@(4,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-8,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L4043
	mov.l	r1,@(52,r2)
.L3807:
	mov.l	.L3931,r2
	mov	r8,r0
	tst	#1,r0
	extu.w	r8,r5
	mov.l	.L3932,r7
	mov.w	.L3933,r3
	bt.s	.L3835
	mov.l	@(52,r2),r1
	mov.l	.L3939,r6
	bra	.L4082
	mov	r3,r0
.L3835:
	mov.l	.L3935,r6
	mov	r3,r0
	add	#-8,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bf.s	.L4043
	mov.l	r1,@(52,r2)
.L3804:
	mov.l	.L3936,r0
	add	#17,r11
	jsr	@r0
	mov	r11,r4
	mov	r0,r13
	mov.l	.L3937,r9
	mov	#1,r4
	mov.l	@(28,r12),r0
	mov.l	.L3938,r1
	jsr	@r9
	and	#7,r0
	not	r0,r5
	and	r13,r5
	mov	r0,r9
	extu.b	r5,r5
	jsr	@r1
	mov	r11,r4
	tst	r9,r13
	mov	#-5,r0
	movt	r2
	and	r0,r8
	mov.l	.L3939,r1
	bra	.L3876
	shll2	r2
	.align 1
.L3911:
	.short	4077
.L3915:
	.short	12845
.L3919:
	.short	18989
.L3922:
	.short	26124
.L3925:
	.short	-288
.L3926:
	.short	-32768
.L3927:
	.short	287
.L3930:
	.short	3137
.L3933:
	.short	25860
.L3940:
	.align 2
.L3936:
	.long	_fr1.lto_priv.158
.L3937:
	.long	___ashlsi3_r0
.L3938:
	.long	_fw1.lto_priv.161
.L3909:
	.long	430876
.L3931:
	.long	_cpu+188
.L3912:
	.long	_fr2.lto_priv.159
.L3913:
	.long	430880
.L3921:
	.long	430884
.L3923:
	.long	430898
.L3924:
	.long	430886
.L3932:
	.long	430890
.L3939:
	.long	430896
.L3935:
	.long	430892
.L3810:
.L4075:
	mov	#-16,r7
	mov.w	.L3941,r2
	extu.w	r6,r6
	mov.w	.L3942,r5
	add	r6,r2
	extu.w	r2,r2
	mov	r2,r1
	xor	r6,r1
	and	r6,r1
	tst	r2,r2
	swap.b	r1,r0
	movt	r3
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r1
	tst	r5,r2
	mov	#-1,r2
	and	r8,r7
	negc	r2,r8
	mov.w	.L3943,r2
	shll2	r8
	add	r8,r8
	cmp/hs	r6,r2
	movt	r0
	add	r1,r1
	or	r0,r8
	or	r1,r8
	mov.l	.L3948,r1
	shll2	r3
	mov.l	.L3958,r2
	or	r7,r8
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.w	.L3946,r0
	or	r3,r8
	mov.l	r1,@(4,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-8,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L4045
	mov.l	r1,@(52,r2)
.L3808:
	mov.l	.L3958,r2
	mov	r8,r0
	tst	#1,r0
	extu.w	r8,r5
	mov.l	.L3948,r7
	mov.w	.L3949,r3
	bt.s	.L3838
	mov.l	@(52,r2),r1
	mov.l	.L3955,r6
	bra	.L4082
	mov	r3,r0
.L3838:
	mov.l	.L3951,r6
	mov	r3,r0
	add	#-8,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bf.s	.L4045
	mov.l	r1,@(52,r2)
.L3809:
	mov.l	.L3952,r0
	add	#17,r11
	jsr	@r0
	mov	r11,r4
	mov	r0,r13
	mov.l	.L3953,r9
	mov	#1,r4
	mov.l	@(28,r12),r0
	mov.l	.L3963,r1
	jsr	@r9
	and	#7,r0
	not	r0,r5
	and	r13,r5
	mov	r0,r9
	extu.b	r5,r5
	jsr	@r1
	mov	r11,r4
	tst	r9,r13
	mov.l	.L3955,r1
	mov	#-5,r0
	movt	r2
	and	r0,r8
	shll2	r2
.L3876:
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.l	r1,@(4,r10)
	mov.w	.L3956,r1
	mov	r1,r0
	mov.w	r0,@(10,r10)
	mov	r2,r0
	mov.l	.L3958,r2
	or	r8,r0
	mov.w	r0,@(8,r10)
	mov	#1,r0
	mov.l	@(52,r2),r1
	add	#-16,r1
	bra	.L3792
	mov.l	r1,@(52,r2)
.L3815:
	mov.l	.L3958,r2
	mov	r8,r0
	tst	#4,r0
	extu.w	r8,r5
	mov.l	.L3959,r7
	mov.w	.L3960,r3
	bt.s	.L3840
	mov.l	@(52,r2),r1
	mov.l	.L3961,r6
	mov	r3,r0
	add	#-10,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bt.s	.L3813
	mov.l	r1,@(52,r2)
.L4045:
	bra	.L4081
	mov	#1,r0
.L3840:
	mov.l	.L3962,r6
	mov	r3,r0
	add	#-8,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bf.s	.L4045
	mov.l	r1,@(52,r2)
.L3816:
	mov.l	@(28,r12),r9
.L4076:
	mov	r11,r4
	mov.l	.L3963,r1
	extu.b	r9,r12
	mov	r12,r5
	jsr	@r1
	add	#17,r4
	tst	r12,r12
	mov	#-16,r0
	movt	r2
	and	r0,r8
	mov.l	.L3964,r1
	bra	.L3878
	shll2	r2
	.align 1
.L3941:
	.short	-256
.L3942:
	.short	-32768
.L3943:
	.short	255
.L3946:
	.short	3137
.L3949:
	.short	25860
.L3956:
	.short	4013
.L3960:
	.short	26374
.L3965:
	.align 2
.L3948:
	.long	430902
.L3958:
	.long	_cpu+188
.L3955:
	.long	430908
.L3951:
	.long	430904
.L3952:
	.long	_fr1.lto_priv.158
.L3953:
	.long	___ashlsi3_r0
.L3963:
	.long	_fw1.lto_priv.161
.L3959:
	.long	430914
.L3961:
	.long	430922
.L3962:
	.long	430916
.L3964:
	.long	430920
.L3813:
	mov.l	.L3994,r1
	mov	r11,r4
	mov	#2,r5
	jsr	@r1
	add	#17,r4
	mov	#-16,r1
	and	r1,r8
	mov.l	.L3967,r1
	mov.l	.L3989,r2
	mov.l	r1,@(0,r10)
	add	#-6,r1
	mov.w	.L3969,r0
	mov.l	r1,@(4,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-16,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L4045
	mov.l	r1,@(52,r2)
.L3817:
	mov.l	.L3970,r0
	mov	r11,r4
	jsr	@r0
	add	#4,r4
	tst	r0,r0
	mov.w	r0,@(6,r12)
	swap.b	r0,r0
	movt	r2
	mov	#-1,r1
	tst	#128,r0
	mov	#-16,r3
	and	r8,r3
	negc	r1,r8
	shll2	r8
	add	r8,r8
	shll2	r2
	mov.l	.L3971,r1
	or	r3,r8
	or	r2,r8
	mov.l	.L3989,r2
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.w	.L3973,r0
	mov.l	r1,@(4,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-12,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L4045
	mov.l	r1,@(52,r2)
.L3818:
	mov.l	.L3974,r0
	mov	r11,r4
	jsr	@r0
	add	#21,r4
	tst	r0,r0
	movt	r2
	mov	#-1,r1
	tst	#128,r0
	mov	#-16,r3
	and	r8,r3
	negc	r1,r8
	shll2	r8
	add	r8,r8
	shll2	r2
	mov.l	.L3979,r1
	or	r3,r8
	or	r2,r8
	mov.l	.L3989,r2
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.w	.L3977,r0
	mov.l	r1,@(4,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-12,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L4046
	mov.l	r1,@(52,r2)
.L3811:
	mov.l	.L3989,r2
	mov	r8,r0
	tst	#4,r0
	extu.w	r8,r5
	mov.l	.L3979,r7
	mov.w	.L3980,r3
	bf.s	.L3844
	mov.l	@(52,r2),r1
	mov.l	.L3981,r6
	mov	r3,r0
	add	#-10,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bf.s	.L4048
	mov.l	r1,@(52,r2)
	bra	.L3825
	mov.l	@(4,r12),r6
.L4048:
.L4046:
	bra	.L4081
	mov	#1,r0
.L3844:
	mov.l	.L3982,r6
	mov	r3,r0
	add	#-8,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bf.s	.L4046
	mov.l	r1,@(52,r2)
.L3821:
	mov.l	@(4,r12),r6
.L4078:
	mov	#-16,r7
	mov.w	.L3983,r2
	extu.w	r6,r6
	mov	r6,r1
	add	r6,r2
	extu.w	r2,r2
	xor	r2,r1
	and	r6,r1
	tst	r2,r2
	swap.b	r1,r0
	mov.w	.L3984,r5
	movt	r3
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r1
	tst	r5,r2
	mov	#-1,r2
	and	r8,r7
	negc	r2,r8
	mov.w	.L3985,r2
	shll2	r8
	add	r8,r8
	cmp/hs	r6,r2
	movt	r0
	add	r1,r1
	or	r0,r8
	or	r1,r8
	mov.l	.L3990,r1
	shll2	r3
	mov.l	.L3989,r2
	or	r7,r8
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.w	.L3988,r0
	or	r3,r8
	mov.l	r1,@(4,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-8,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L4046
	mov.l	r1,@(52,r2)
.L3822:
	mov.l	.L3989,r2
	mov	r8,r0
	tst	#1,r0
	extu.w	r8,r5
	mov.l	.L3990,r7
	mov.w	.L3991,r3
	bt.s	.L3846
	mov.l	@(52,r2),r1
	mov.l	.L3995,r6
	bra	.L4082
	mov	r3,r0
.L3846:
	mov.l	.L3993,r6
	mov	r3,r0
	add	#-8,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bf.s	.L3877
	mov.l	r1,@(52,r2)
.L3819:
	mov.l	@(28,r12),r9
.L4077:
	mov	r11,r4
	mov.l	.L3994,r1
	extu.b	r9,r12
	mov	r12,r5
	jsr	@r1
	add	#17,r4
	tst	r12,r12
	mov.l	.L3995,r1
	mov	#-16,r0
	movt	r2
	and	r0,r8
	shll2	r2
.L3878:
	mov.w	.L3996,r0
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.w	r0,@(10,r10)
	mov	r9,r0
	mov.l	r1,@(4,r10)
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r0
	shll2	r0
	add	r0,r0
	bra	.L3874
	or	r8,r0
	.align 1
.L3969:
	.short	7036
.L3973:
	.short	12845
.L3977:
	.short	18989
.L3980:
	.short	26124
.L3983:
	.short	-288
.L3984:
	.short	-32768
.L3985:
	.short	287
.L3988:
	.short	3137
.L3991:
	.short	25860
.L3996:
	.short	6983
.L3997:
	.align 2
.L3994:
	.long	_fw1.lto_priv.161
.L3967:
	.long	430928
.L3989:
	.long	_cpu+188
.L3970:
	.long	_fr2.lto_priv.159
.L3971:
	.long	430932
.L3974:
	.long	_fr1.lto_priv.158
.L3979:
	.long	430936
.L3981:
	.long	430950
.L3982:
	.long	430938
.L3990:
	.long	430942
.L3995:
	.long	430948
.L3993:
	.long	430944
.L3825:
.L4080:
	mov	#-16,r7
	mov.w	.L3998,r2
	extu.w	r6,r6
	mov	r6,r1
	add	r6,r2
	extu.w	r2,r2
	xor	r2,r1
	and	r6,r1
	tst	r2,r2
	swap.b	r1,r0
	mov.w	.L3999,r5
	movt	r3
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r1
	tst	r5,r2
	mov	#-1,r2
	and	r8,r7
	negc	r2,r8
	mov.w	.L4000,r2
	shll2	r8
	add	r8,r8
	cmp/hs	r6,r2
	movt	r0
	add	r1,r1
	or	r0,r8
	or	r1,r8
	mov.l	.L4005,r1
	shll2	r3
	mov.l	.L4012,r2
	or	r7,r8
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.w	.L4003,r0
	or	r3,r8
	mov.l	r1,@(4,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-8,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L3877
	mov.l	r1,@(52,r2)
.L3823:
	mov.l	.L4012,r2
	mov	r8,r0
	tst	#1,r0
	extu.w	r8,r5
	mov.l	.L4005,r7
	mov.w	.L4006,r3
	bt.s	.L3849
	mov.l	@(52,r2),r1
	mov.l	.L4010,r6
	mov	r3,r0
.L4082:
	mov.w	r0,@(10,r10)
	add	#-10,r1
	mov	r5,r0
	mov.l	r6,@(0,r10)
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	mov.l	r1,@(52,r2)
.L3877:
	mov	#1,r0
.L4081:
	bra	.L3792
	nop
.L3849:
	mov.l	.L4008,r6
	mov	r3,r0
	add	#-8,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bf.s	.L3877
	mov.l	r1,@(52,r2)
.L3824:
	mov.l	@(28,r12),r9
.L4079:
	mov	r11,r4
	mov.l	.L4009,r1
	extu.b	r9,r12
	mov	r12,r5
	jsr	@r1
	add	#17,r4
	mov	#-16,r0
	and	r0,r8
	mov.l	.L4010,r1
	tst	r12,r12
	mov.w	.L4011,r0
	movt	r2
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.w	r0,@(10,r10)
	mov	r9,r0
	mov.l	r1,@(4,r10)
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r0
	shll2	r0
	add	r0,r0
	shll2	r2
	or	r8,r0
.L3874:
	or	r2,r0
	mov.l	.L4012,r2
	mov.w	r0,@(8,r10)
	mov	#1,r0
	mov.l	@(52,r2),r1
	add	#-12,r1
	mov.l	r1,@(52,r2)
.L3851:
.L3792:
.L4073:
	lds.l	@r15+,pr
	mov.l	@r15+,r14
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L3998:
	.short	-256
.L3999:
	.short	-32768
.L4000:
	.short	255
.L4003:
	.short	3137
.L4006:
	.short	25860
.L4011:
	.short	6983
.L4013:
	.align 2
.L4005:
	.long	430954
.L4012:
	.long	_cpu+188
.L4010:
	.long	430960
.L4008:
	.long	430956
.L4009:
	.long	_fw1.lto_priv.161
	.size	_er17_actor_position.lto_priv.310, .-_er17_actor_position.lto_priv.310
	.section	.text.er17_select_sprite.lto_priv.311,"ax",@progbits
	.align 1
	.global	_er17_select_sprite.lto_priv.311
	.hidden	_er17_select_sprite.lto_priv.311
	.type	_er17_select_sprite.lto_priv.311, @function
_er17_select_sprite.lto_priv.311:
	mov.l	r8,@-r15
	mov.l	r9,@-r15
	mov.l	r10,@-r15
	mov.l	r11,@-r15
	mov.l	r12,@-r15
	mov.l	r13,@-r15
	mov.l	r14,@-r15
	mov.l	.L4183,r11
	sts.l	pr,@-r15
	mov.l	@(52,r11),r12
	mov.l	.L4184,r2
	mov	r12,r1
	mov.l	.L4187,r0
	and	r2,r1
	mov.w	.L4186,r3
	add	r0,r1
	cmp/hi	r3,r1
	bf.s	.L4325
	mov	#0,r0
	bra	.L4083
	nop
.L4325:
	mov.l	@(56,r11),r14
	mov.l	.L4187,r3
	and	r14,r2
	add	r3,r2
	or	r2,r1
	shlr	r1
	bt	.L4299
	mov.w	.L4188,r1
	cmp/hi	r1,r2
	bt	.L4299
	mov	r11,r9
	mov.l	.L4189,r1
	add	#64,r9
	mov.w	@(8,r9),r0
	mov	r9,r10
	add	#124,r10
	cmp/eq	r1,r4
	extu.w	r0,r8
	bf.s	.L4363
	mov.l	@(52,r10),r13
	bra	.L4364
	mov.l	@(16,r11),r3
.L4363:
	cmp/hi	r1,r4
	bt.s	.L4086
	add	#-26,r1
	cmp/eq	r1,r4
	bf.s	.L4362
	cmp/hi	r1,r4
	bra	.L4087
	nop
.L4362:
	bt.s	.L4088
	add	#-14,r1
	cmp/eq	r1,r4
	bf.s	.L4361
	cmp/hi	r1,r4
	bra	.L4365
	mov	r8,r0
.L4361:
	bt.s	.L4090
	add	#-6,r1
	cmp/eq	r1,r4
	bf.s	.L4360
	add	#2,r1
	bra	.L4091
	mov	#-16,r0
.L4360:
	cmp/eq	r1,r4
	bf	.L4359
	bra	.L4092
	nop
.L4359:
.L4299:
	bra	.L4366
	mov	#0,r0
.L4090:
	mov.l	.L4190,r1
	cmp/eq	r1,r4
	bf.s	.L4358
	add	#6,r1
	bra	.L4367
	mov.l	@(28,r11),r11
.L4358:
	cmp/eq	r1,r4
	bf	.L4357
	bra	.L4368
	mov	#0,r1
.L4357:
	add	#-10,r1
	cmp/eq	r1,r4
	bf	.L4299
	bra	.L4369
	mov.l	@(28,r11),r13
.L4088:
	mov.l	.L4191,r1
	cmp/eq	r1,r4
	bf.s	.L4355
	cmp/hi	r1,r4
	bra	.L4096
	nop
.L4355:
	bt.s	.L4097
	add	#-6,r1
	cmp/eq	r1,r4
	bf.s	.L4354
	add	#2,r1
	bra	.L4098
	nop
.L4354:
	cmp/eq	r1,r4
	bf	.L4353
	bra	.L4370
	mov.l	@(32,r11),r1
.L4353:
	add	#-6,r1
	cmp/eq	r1,r4
	bf	.L4299
	bra	.L4100
	nop
.L4097:
	mov.l	.L4192,r1
	cmp/eq	r1,r4
	bf	.L4352
	bra	.L4371
	mov.l	@r11,r3
.L4352:
	add	#4,r1
	cmp/eq	r1,r4
	bf	.L4351
	bra	.L4372
	mov	r8,r0
.L4351:
	add	#-6,r1
	cmp/eq	r1,r4
	bf	.L4299
	bra	.L4373
	mov	r8,r0
.L4086:
	mov.l	.L4193,r1
	cmp/eq	r1,r4
	bf.s	.L4350
	cmp/hi	r1,r4
	bra	.L4104
	nop
.L4350:
	bt.s	.L4105
	add	#-10,r1
	cmp/eq	r1,r4
	bf.s	.L4349
	cmp/hi	r1,r4
	bra	.L4374
	mov.l	@r11,r3
.L4349:
	bt.s	.L4107
	add	#-6,r1
	cmp/eq	r1,r4
	bf	.L4348
	bra	.L4375
	mov	r8,r0
.L4348:
	add	#2,r1
	cmp/eq	r1,r4
	bf	.L4318
	bra	.L4376
	mov.l	@(16,r11),r6
.L4318:
	bra	.L4154
	mov	#0,r0
	.align 1
.L4186:
	.short	16360
.L4188:
	.short	8606
.L4194:
	.align 2
.L4183:
	.long	_cpu
.L4184:
	.long	16777215
.L4187:
	.long	-1654784
.L4189:
	.long	430112
.L4190:
	.long	430078
.L4191:
	.long	430100
.L4192:
	.long	430106
.L4193:
	.long	430132
.L4107:
	mov.l	.L4195,r1
	cmp/eq	r1,r4
	bf.s	.L4346
	add	#2,r1
	bra	.L4377
	mov.l	@(16,r11),r2
.L4346:
	cmp/eq	r1,r4
	bf	.L4345
	bra	.L4378
	mov	#0,r1
.L4345:
	add	#-4,r1
	cmp/eq	r1,r4
	bf	.L4318
	bra	.L4379
	mov	r8,r0
.L4105:
	mov.l	.L4196,r1
	cmp/eq	r1,r4
	bf.s	.L4344
	cmp/hi	r1,r4
	bra	.L4380
	mov.l	@(16,r11),r1
.L4344:
	bt.s	.L4114
	add	#-6,r1
	cmp/eq	r1,r4
	bf.s	.L4343
	add	#4,r1
	bra	.L4381
	mov.l	@(8,r11),r2
.L4343:
	cmp/eq	r1,r4
	bf.s	.L4342
	add	#-6,r1
	bra	.L4382
	mov.l	@(8,r11),r2
.L4342:
	cmp/eq	r1,r4
	bf	.L4318
	bra	.L4383
	mov.l	@(8,r11),r1
.L4114:
	mov.l	.L4197,r1
	cmp/eq	r1,r4
	bf	.L4341
	bra	.L4384
	mov	r8,r0
.L4341:
	add	#2,r1
	cmp/eq	r1,r4
	bf.s	.L4340
	add	#-8,r1
	bra	.L4385
	mov.l	@(28,r11),r11
.L4340:
	cmp/eq	r1,r4
	bf	.L4318
	bra	.L4386
	mov.l	@(32,r11),r1
.L4091:
	and	r8,r0
	mov.l	r1,@(0,r9)
	mov	#4,r8
	mov.l	.L4198,r1
	or	r0,r8
	mov.w	.L4199,r0
	mov	#0,r2
	mov.l	r1,@(4,r9)
	mov	r13,r1
	add	#-4,r1
	mov.w	r0,@(10,r9)
	mov	r8,r0
	mov.l	r2,@r11
	cmp/pl	r1
	mov.w	r0,@(8,r9)
	bf.s	.L4324
	mov.l	r1,@(52,r10)
.L4092:
	mov.l	.L4200,r0
	mov	r12,r4
	jsr	@r0
	add	#23,r4
	mov.l	@r11,r1
	tst	r0,r0
	mov.w	.L4201,r2
	mov	#-16,r3
	and	r8,r3
	and	r2,r1
	or	r0,r1
	movt	r2
	mov.l	r1,@r11
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r8
	shll2	r8
	mov.l	.L4204,r1
	add	r8,r8
	mov	r8,r0
	or	r3,r0
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov	r0,r8
	mov.l	r1,@(4,r9)
	shll2	r2
	mov.w	.L4203,r0
	or	r2,r8
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-12,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4324
	mov.l	r1,@(52,r10)
.L4089:
	mov	r8,r0
.L4365:
	tst	#4,r0
	extu.w	r8,r6
	mov.l	.L4204,r3
	mov.w	.L4205,r2
	bf.s	.L4123
	mov.l	@(52,r10),r1
	mov.l	.L4206,r7
	mov	r2,r0
	add	#-10,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bt.s	.L4094
	mov.l	r1,@(52,r10)
.L4324:
	bra	.L4083
	mov	#1,r0
.L4123:
	mov.l	.L4207,r7
	mov	r2,r0
	add	#-8,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bf.s	.L4324
	mov.l	r1,@(52,r10)
.L4095:
	mov.l	@(28,r11),r13
.L4369:
	mov	r12,r4
	mov.l	.L4208,r1
	extu.b	r13,r14
	mov	r14,r5
	jsr	@r1
	add	#17,r4
	tst	r14,r14
	mov	r13,r0
	movt	r2
	mov	#-1,r1
	tst	#128,r0
	mov	#-16,r3
	and	r8,r3
	negc	r1,r8
	mov.l	.L4209,r1
	shll2	r8
	mov.w	.L4210,r0
	add	r8,r8
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.l	r1,@(4,r9)
	shll2	r2
	mov.l	@(52,r10),r1
	or	r3,r8
	or	r2,r8
	add	#-12,r1
	mov.w	r0,@(10,r9)
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4324
	mov.l	r1,@(52,r10)
.L4093:
	mov.l	@(28,r11),r11
.L4367:
	mov	r12,r4
	mov.l	.L4211,r1
	mov	r11,r5
	jsr	@r1
	add	#12,r4
	mov	#-16,r0
	and	r0,r8
	mov.w	.L4212,r0
	tst	r11,r11
	movt	r1
	shll	r11
	mov.w	r0,@(10,r9)
	movt	r0
	shll2	r0
	add	r0,r0
	shll2	r1
	or	r8,r0
	or	r1,r0
	mov.l	.L4213,r2
	mov.l	@(52,r10),r1
	mov.l	r2,@(0,r9)
	add	#-16,r1
	add	#-4,r2
	mov.w	r0,@(8,r9)
	mov	#1,r0
	mov.l	r2,@(4,r9)
	bra	.L4083
	mov.l	r1,@(52,r10)
	.align 1
.L4199:
	.short	28672
.L4201:
	.short	-256
.L4203:
	.short	4141
.L4205:
	.short	26122
.L4210:
	.short	6983
.L4212:
	.short	11079
.L4214:
	.align 2
.L4195:
	.long	430128
.L4196:
	.long	430144
.L4197:
	.long	430152
.L4198:
	.long	430066
.L4200:
	.long	_fr1.lto_priv.158
.L4204:
	.long	430072
.L4206:
	.long	430084
.L4207:
	.long	430074
.L4208:
	.long	_fw1.lto_priv.161
.L4209:
	.long	430078
.L4211:
	.long	_fw4.lto_priv.163
.L4213:
	.long	430082
.L4094:
	mov	#0,r1
.L4368:
	mov.l	r1,@(16,r11)
	mov	#-16,r0
	mov.l	.L4216,r1
	and	r8,r0
	mov	#4,r8
	mov.l	r1,@(0,r9)
	add	#-2,r1
	or	r0,r8
	mov.l	r1,@(4,r9)
	mov.w	.L4217,r0
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-4,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4326
	mov.l	r1,@(52,r10)
.L4087:
	mov.l	.L4231,r0
	mov	r12,r4
	jsr	@r0
	add	#22,r4
	mov.l	@(16,r11),r1
	tst	r0,r0
	mov.w	.L4219,r2
	mov	#-16,r3
	and	r8,r3
	and	r2,r1
	or	r0,r1
	movt	r2
	mov.l	r1,@(16,r11)
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r8
	shll2	r8
	mov.l	.L4220,r1
	add	r8,r8
	mov	r8,r0
	or	r3,r0
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov	r0,r8
	mov.l	r1,@(4,r9)
	shll2	r2
	mov.w	.L4221,r0
	or	r2,r8
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-12,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4326
	mov.l	r1,@(52,r10)
.L4100:
	mov.l	.L4222,r1
	mov.w	.L4223,r0
	mov.l	r1,@(32,r11)
	add	#-66,r1
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-8,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4326
	mov.l	r1,@(52,r10)
.L4098:
	mov.l	.L4224,r1
	mov.w	.L4225,r0
	mov.l	r1,@(0,r9)
	add	#-2,r1
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-4,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4326
	mov.l	r1,@(52,r10)
.L4099:
	mov.l	@(32,r11),r1
.L4370:
	mov.w	@(2,r11),r0
	mov.l	.L4226,r4
	add	r1,r0
	mov.l	.L4227,r1
	and	r0,r4
	cmp/hi	r1,r4
	bt	.L4327
	tst	#1,r0
	bt	.L4337
.L4327:
	bra	.L4387
	mov.l	@(52,r10),r1
.L4337:
	mov.l	.L4228,r0
	jsr	@r0
	nop
	mov.l	.L4229,r1
	mov.l	r0,@(32,r11)
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L4230,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-18,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bt.s	.L4096
	mov.l	r1,@(52,r10)
.L4326:
	bra	.L4083
	mov	#1,r0
.L4096:
	mov.l	.L4231,r0
	mov	r12,r4
	jsr	@r0
	add	#21,r4
	tst	r0,r0
	movt	r2
	mov	#-1,r1
	tst	#128,r0
	mov	#-16,r3
	and	r8,r3
	negc	r1,r8
	shll2	r8
	mov.l	.L4234,r1
	add	r8,r8
	mov	r8,r0
	or	r3,r0
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov	r0,r8
	mov.l	r1,@(4,r9)
	shll2	r2
	mov.w	.L4233,r0
	or	r2,r8
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-12,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4329
	mov.l	r1,@(52,r10)
.L4103:
	mov	r8,r0
.L4373:
	tst	#4,r0
	extu.w	r8,r6
	mov.l	.L4234,r3
	mov.w	.L4235,r2
	bt.s	.L4336
	mov.l	@(52,r10),r1
	bra	.L4181
	nop
.L4336:
	mov.l	.L4236,r7
	mov	r2,r0
	add	#-8,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bf.s	.L4329
	mov.l	r1,@(52,r10)
.L4101:
	mov.l	@r11,r3
.L4371:
	mov	#-16,r5
	and	r8,r5
	extu.b	r3,r3
	mov	r3,r6
	add	#-16,r6
	extu.b	r6,r7
	mov	r7,r1
	xor	r3,r1
	and	r3,r1
	mov	r6,r0
	tst	#255,r0
	mov	r1,r0
	movt	r8
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r1
	mov	r7,r0
	tst	#128,r0
	mov	#-1,r2
	negc	r2,r2
	mov	#15,r7
	cmp/hs	r3,r7
	shll2	r2
	movt	r3
	add	r2,r2
	add	r1,r1
	or	r3,r2
	or	r2,r1
	mov	r5,r0
	or	r1,r0
	mov.l	.L4237,r1
	shll2	r8
	or	r0,r8
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L4238,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-8,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bra	.L4215
	mov.l	r1,@(52,r10)
	.align 1
.L4217:
	.short	30720
.L4219:
	.short	-256
.L4221:
	.short	6189
.L4223:
	.short	16890
.L4225:
	.short	20081
.L4230:
	.short	8304
.L4233:
	.short	18989
.L4235:
	.short	26384
.L4238:
	.short	3072
.L4239:
	.align 2
.L4216:
	.long	430086
.L4231:
	.long	_fr1.lto_priv.158
.L4220:
	.long	430090
.L4222:
	.long	430160
.L4224:
	.long	430096
.L4226:
	.long	16777215
.L4227:
	.long	1048572
.L4228:
	.long	_fr4.lto_priv.160
.L4229:
	.long	430100
.L4234:
	.long	430104
.L4236:
	.long	430106
.L4237:
	.long	430110
.L4215:
	bf	.L4329
.L4102:
	mov	r8,r0
.L4372:
	tst	#4,r0
	extu.w	r8,r6
	mov.l	.L4240,r3
	mov.w	.L4241,r2
	bt.s	.L4132
	mov.l	@(52,r10),r1
	mov.l	.L4242,r7
	mov	r2,r0
	add	#-10,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bf.s	.L4356
	mov.l	r1,@(52,r10)
	bra	.L4369
	mov.l	@(28,r11),r13
.L4356:
.L4329:
	bra	.L4083
	mov	#1,r0
.L4132:
	mov.l	.L4243,r7
	mov	r2,r0
	add	#-8,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bf.s	.L4329
	mov.l	r1,@(52,r10)
.L4085:
	mov.l	@(16,r11),r3
.L4364:
	mov	#-16,r0
	and	r0,r8
	extu.w	r3,r3
	mov	r3,r6
	add	#-4,r6
	extu.w	r6,r6
	mov	r6,r2
	xor	r3,r2
	and	r3,r2
	swap.b	r2,r0
	tst	r6,r6
	movt	r7
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r1
	mov	r1,r0
	mov.w	.L4244,r1
	mov	#-1,r2
	add	r0,r0
	tst	r1,r6
	negc	r2,r1
	mov	#3,r2
	cmp/hs	r3,r2
	shll2	r1
	movt	r2
	add	r1,r1
	or	r2,r1
	or	r0,r1
	or	r1,r8
	mov.l	.L4247,r1
	shll2	r7
	mov.w	.L4246,r0
	or	r7,r8
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-8,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4329
	mov.l	r1,@(52,r10)
.L4108:
	mov	r8,r0
.L4375:
	tst	#4,r0
	extu.w	r8,r6
	mov.l	.L4247,r3
	mov.w	.L4248,r2
	bf.s	.L4134
	mov.l	@(52,r10),r1
.L4181:
	mov.l	.L4249,r7
	mov	r2,r0
	add	#-10,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bt.s	.L4106
	mov.l	r1,@(52,r10)
.L4332:
	bra	.L4083
	mov	#1,r0
	.align 1
.L4241:
	.short	26586
.L4244:
	.short	-32768
.L4246:
	.short	3140
.L4248:
	.short	26116
.L4250:
	.align 2
.L4240:
	.long	430110
.L4242:
	.long	430074
.L4243:
	.long	430112
.L4247:
	.long	430116
.L4249:
	.long	430122
.L4134:
	mov.l	.L4251,r7
	mov	r2,r0
	add	#-8,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bf.s	.L4332
	mov.l	r1,@(52,r10)
.L4109:
	mov.l	@(16,r11),r6
.L4376:
	mov	r8,r7
	mov	#-29,r2
	extu.w	r6,r6
	mov	r6,r1
	add	#28,r1
	extu.w	r1,r1
	mov	r1,r0
	mov.w	r0,@(18,r11)
	mov	#-16,r0
	and	r0,r7
	mov	r6,r0
	xor	r1,r0
	xor	r6,r2
	and	r0,r2
	tst	r1,r1
	swap.b	r2,r0
	movt	r3
	mov	#-1,r8
	tst	#128,r0
	negc	r8,r8
	cmp/hi	r1,r6
	shll2	r3
	add	r8,r8
	bf.s	.L4137
	mov	#0,r0
	mov	#17,r0
.L4137:
	or	r0,r8
	swap.b	r1,r0
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r0
	shll2	r0
	add	r0,r0
	or	r7,r0
	mov	#-17,r1
	or	r3,r0
	and	r1,r0
	mov.l	.L4252,r1
	or	r0,r8
	mov.w	.L4253,r0
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-8,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4332
	mov.l	r1,@(52,r10)
.L4106:
	mov.l	@r11,r3
.L4374:
	mov	#-16,r5
	and	r8,r5
	extu.b	r3,r3
	mov	r3,r6
	add	#-4,r6
	extu.b	r6,r7
	mov	r3,r1
	xor	r7,r1
	and	r3,r1
	mov	r6,r0
	tst	#255,r0
	mov	r1,r0
	movt	r8
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r1
	mov	r7,r0
	tst	#128,r0
	mov	#-1,r2
	negc	r2,r2
	mov	#3,r7
	cmp/hs	r3,r7
	shll2	r2
	movt	r3
	add	r2,r2
	add	r1,r1
	or	r3,r2
	or	r2,r1
	mov	r5,r0
	or	r1,r0
	mov.l	.L4256,r1
	shll2	r8
	or	r0,r8
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L4255,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-8,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4333
	mov.l	r1,@(52,r10)
.L4112:
	mov	r8,r0
.L4379:
	tst	#4,r0
	extu.w	r8,r6
	mov.l	.L4256,r3
	mov.w	.L4257,r2
	bf.s	.L4139
	mov.l	@(52,r10),r1
	mov.l	.L4258,r7
	mov	r2,r0
	add	#-10,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bf.s	.L4339
	mov.l	r1,@(52,r10)
	bra	.L4386
	mov.l	@(32,r11),r1
.L4339:
.L4333:
	bra	.L4083
	mov	#1,r0
	.align 1
.L4253:
	.short	1604
.L4255:
	.short	3072
.L4257:
	.short	26130
.L4259:
	.align 2
.L4251:
	.long	430118
.L4252:
	.long	430122
.L4256:
	.long	430126
.L4258:
	.long	430146
.L4139:
	mov.l	.L4261,r7
	mov	r2,r0
	add	#-8,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bf.s	.L4333
	mov.l	r1,@(52,r10)
.L4110:
	mov.l	@(16,r11),r2
.L4377:
	mov	r8,r3
	mov.w	.L4278,r7
	mov	r2,r0
	shll2	r0
	add	r0,r0
	extu.w	r0,r1
	tst	r1,r1
	movt	r8
	mov.w	r0,@(18,r11)
	tst	r7,r1
	mov	#-16,r0
	mov	#-1,r1
	and	r0,r3
	negc	r1,r0
	shll2	r0
	add	r0,r0
	shll2	r8
	or	r3,r0
	or	r8,r0
	mov	r0,r3
	mov	#-17,r8
	swap.b	r2,r0
	and	r8,r3
	tst	#32,r0
	mov	#-1,r8
	negc	r8,r8
	mov	r8,r1
	shll2	r1
	shll2	r1
	add	r1,r8
	mov.l	.L4263,r1
	or	r3,r8
	mov.w	.L4264,r0
	mov.l	r1,@(0,r9)
	add	#-2,r1
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-12,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4333
	mov.l	r1,@(52,r10)
.L4111:
	mov	#0,r1
.L4378:
	mov.l	r1,@(8,r11)
	mov	#-16,r0
	mov.l	.L4265,r1
	and	r8,r0
	mov	#4,r8
	mov.l	r1,@(0,r9)
	add	#-2,r1
	or	r0,r8
	mov.l	r1,@(4,r9)
	mov.w	.L4266,r0
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-4,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4333
	mov.l	r1,@(52,r10)
.L4104:
	mov.w	.L4267,r4
	mov.l	.L4268,r0
	jsr	@r0
	add	r14,r4
	mov.l	@(8,r11),r1
	tst	r0,r0
	mov.w	.L4272,r2
	mov	#-16,r3
	and	r8,r3
	and	r2,r1
	or	r0,r1
	movt	r2
	mov.l	r1,@(8,r11)
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r8
	shll2	r8
	mov.l	.L4270,r1
	add	r8,r8
	mov	r8,r0
	or	r3,r0
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov	r0,r8
	mov.l	r1,@(4,r9)
	shll2	r2
	mov.w	.L4271,r0
	or	r2,r8
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-12,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4335
	mov.l	r1,@(52,r10)
.L4117:
	mov.l	@(8,r11),r1
.L4383:
	mov	r8,r6
	mov.w	.L4272,r2
	extu.b	r1,r7
	mov	r7,r3
	add	#-1,r3
	extu.b	r3,r3
	and	r2,r1
	or	r3,r1
	mov.l	r1,@(8,r11)
	mov	#-16,r1
	and	r1,r6
	mov	r7,r1
	xor	r3,r1
	and	r7,r1
	tst	r3,r3
	mov	r1,r0
	movt	r8
	mov	#-1,r2
	tst	#128,r0
	negc	r2,r2
	mov	r3,r0
	tst	#128,r0
	mov	#-1,r3
	negc	r3,r1
	tst	r7,r7
	shll2	r1
	movt	r3
	add	r1,r1
	add	r2,r2
	or	r3,r1
	or	r2,r1
	shll2	r8
	or	r6,r1
	or	r8,r1
	mov	r1,r0
	shll2	r0
	shll2	r0
	and	#16,r0
	mov	#-17,r8
	and	r8,r1
	mov	r0,r8
	or	r1,r8
	mov.l	.L4273,r1
	mov.w	.L4274,r0
	mov.l	r1,@(0,r9)
	add	#-2,r1
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-4,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4335
	mov.l	r1,@(52,r10)
.L4115:
	mov.l	@(8,r11),r2
.L4381:
	mov	#-16,r0
	mov.w	.L4275,r1
	and	r0,r8
	mov	r2,r0
	and	r2,r1
	mov.l	r1,@(8,r11)
	tst	#7,r0
	mov.l	.L4276,r1
	movt	r0
	shll2	r0
	mov.l	r1,@(0,r9)
	add	#-4,r1
	or	r0,r8
	mov.l	r1,@(4,r9)
	mov.w	.L4277,r0
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-8,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4335
	mov.l	r1,@(52,r10)
.L4116:
	mov.l	@(8,r11),r2
.L4382:
	mov	r8,r3
	mov.w	.L4278,r7
	mov	r2,r0
	shll2	r0
	extu.w	r0,r1
	tst	r1,r1
	movt	r8
	mov.w	r0,@(10,r11)
	tst	r7,r1
	mov	#-16,r0
	mov	#-1,r1
	and	r0,r3
	negc	r1,r0
	shll2	r0
	add	r0,r0
	shll2	r8
	or	r3,r0
	or	r8,r0
	mov	r0,r3
	mov	#-17,r8
	swap.b	r2,r0
	and	r8,r3
	tst	#64,r0
	mov	#-1,r8
	negc	r8,r8
	mov	r8,r1
	shll2	r1
	shll2	r1
	add	r1,r8
	mov.l	.L4279,r1
	or	r3,r8
	mov.w	.L4280,r0
	mov.l	r1,@(0,r9)
	add	#-2,r1
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-10,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bt.s	.L4113
	mov.l	r1,@(52,r10)
.L4335:
	bra	.L4083
	mov	#1,r0
.L4113:
	mov.l	@(16,r11),r1
.L4380:
	mov.l	@(8,r11),r6
	extu.w	r1,r7
	mov	r7,r2
	add	r6,r2
	extu.w	r2,r2
	mov	r2,r0
	mov.w	r0,@(18,r11)
	xor	r6,r1
	mov	#-16,r0
	and	r0,r8
	extu.w	r1,r1
	mov	r2,r0
	bra	.L4260
	xor	r7,r0
	.align 1
.L4278:
	.short	-32768
.L4264:
	.short	-6324
.L4266:
	.short	29696
.L4267:
	.short	7777
.L4272:
	.short	-256
.L4271:
	.short	5166
.L4274:
	.short	21250
.L4275:
	.short	-249
.L4277:
	.short	514
.L4280:
	.short	-6838
.L4281:
	.align 2
.L4261:
	.long	430128
.L4263:
	.long	430130
.L4265:
	.long	430132
.L4268:
	.long	_fr1.lto_priv.158
.L4270:
	.long	430136
.L4273:
	.long	430138
.L4276:
	.long	430142
.L4279:
	.long	430144
.L4260:
	not	r1,r1
	and	r0,r1
	swap.b	r1,r0
	tst	r2,r2
	movt	r3
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r1
	cmp/hi	r2,r7
	shll2	r3
	add	r1,r1
	bf.s	.L4147
	mov	#0,r0
	mov	#17,r0
.L4147:
	or	r0,r1
	swap.b	r2,r0
	tst	#128,r0
	mov	#-1,r0
	negc	r0,r0
	shll2	r0
	add	r0,r0
	or	r8,r0
	or	r3,r0
	mov	#-17,r8
	and	r8,r0
	mov	r1,r8
	mov.l	.L4282,r1
	or	r0,r8
	mov.w	.L4283,r0
	mov.l	r1,@(0,r9)
	add	#-2,r1
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-4,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4182
	mov.l	r1,@(52,r10)
.L4120:
	mov.l	@(32,r11),r1
.L4386:
	mov.w	@(18,r11),r0
	mov.l	.L4284,r4
	add	r1,r0
	mov.l	.L4285,r1
	and	r0,r4
	cmp/hi	r1,r4
	bt	.L4173
	tst	#1,r0
	bt	.L4148
.L4173:
	mov.l	@(52,r10),r1
.L4387:
	mov	#-1,r0
	cmp/eq	r13,r1
	bra	.L4083
	negc	r0,r0
.L4148:
	mov.l	.L4286,r0
	jsr	@r0
	nop
	mov.l	.L4287,r1
	mov	r12,r4
	mov	r0,r13
	mov	r0,r5
	jsr	@r1
	add	#12,r4
	tst	r13,r13
	movt	r1
	mov	#-16,r0
	shll	r13
	and	r8,r0
	movt	r8
	shll2	r8
	add	r8,r8
	shll2	r1
	or	r0,r8
	or	r1,r8
	mov.l	.L4290,r1
	mov.w	.L4289,r0
	mov.l	r1,@(0,r9)
	add	#-6,r1
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-30,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4182
	mov.l	r1,@(52,r10)
.L4118:
	mov	r8,r0
.L4384:
	tst	#4,r0
	extu.w	r8,r6
	mov.l	.L4290,r3
	mov.w	.L4291,r2
	bf.s	.L4151
	mov.l	@(52,r10),r1
	mov.l	.L4295,r7
	mov	r2,r0
	mov.w	r0,@(10,r9)
	add	#-10,r1
	mov	r6,r0
	mov.w	r0,@(8,r9)
	mov	#1,r0
	mov.l	r7,@(0,r9)
	mov.l	r3,@(4,r9)
	bra	.L4083
	mov.l	r1,@(52,r10)
.L4151:
	mov.l	.L4293,r7
	mov	r2,r0
	add	#-8,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bf.s	.L4182
	mov.l	r1,@(52,r10)
.L4119:
	mov.l	@(28,r11),r11
.L4385:
	mov	r12,r4
	mov.l	.L4294,r1
	extu.b	r11,r13
	mov	r13,r5
	jsr	@r1
	add	#17,r4
	mov.l	.L4295,r2
	tst	r13,r13
	mov	#-16,r3
	mov.l	r2,@(0,r9)
	add	#-4,r2
	mov.l	r2,@(4,r9)
	and	r8,r3
	mov.w	.L4296,r2
	movt	r1
	mov	#-1,r8
	mov	r2,r0
	mov.w	r0,@(10,r9)
	mov	r11,r0
	tst	#128,r0
	negc	r8,r8
	shll2	r8
	add	r8,r8
	mov	r3,r0
	shll2	r1
	or	r8,r0
	or	r1,r0
	mov.l	@(52,r10),r1
	mov.w	r0,@(8,r9)
	add	#-12,r1
	mov.l	r1,@(52,r10)
.L4182:
	mov	#1,r0
.L4154:
.L4083:
.L4366:
	lds.l	@r15+,pr
	mov.l	@r15+,r14
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L4283:
	.short	-10174
.L4289:
	.short	11120
.L4291:
	.short	26116
.L4296:
	.short	6983
.L4297:
	.align 2
.L4282:
	.long	430146
.L4284:
	.long	16777215
.L4285:
	.long	1048572
.L4286:
	.long	_fr4.lto_priv.160
.L4287:
	.long	_fw4.lto_priv.163
.L4290:
	.long	430152
.L4295:
	.long	430158
.L4293:
	.long	430154
.L4294:
	.long	_fw1.lto_priv.161
	.size	_er17_select_sprite.lto_priv.311, .-_er17_select_sprite.lto_priv.311
	.section	.text.er17_actor_motion.lto_priv.312,"ax",@progbits
	.align 1
	.global	_er17_actor_motion.lto_priv.312
	.hidden	_er17_actor_motion.lto_priv.312
	.type	_er17_actor_motion.lto_priv.312, @function
_er17_actor_motion.lto_priv.312:
	mov.l	r8,@-r15
	mov.l	r9,@-r15
	mov.l	r10,@-r15
	mov.l	r11,@-r15
	mov.l	r12,@-r15
	mov.l	r13,@-r15
	mov.l	.L4462,r1
	mov.l	r14,@-r15
	cmp/hi	r1,r4
	sts.l	pr,@-r15
	bt.s	.L4415
	add	#-16,r15
	mov.l	.L4463,r10
	bra	.L4389
	mov	#24,r13
.L4415:
	mov.l	.L4464,r10
	mov	#32,r13
.L4389:
	mov.l	.L4465,r9
	mov	#0,r6
	mov.l	.L4466,r2
	mov.l	@(52,r9),r11
	mov.l	.L4467,r0
	mov	r11,r1
	mov.w	.L4468,r3
	and	r2,r1
	add	r0,r1
	cmp/hi	r3,r1
	bt.s	.L4515
	mov	r9,r12
	mov.l	@(56,r9),r3
	and	r3,r2
	add	r0,r2
	or	r2,r1
	shlr	r1
	bt	.L4516
	mov.w	.L4469,r1
	cmp/hi	r1,r2
	bf	.L4539
.L4516:
	bra	.L4417
	mov	#0,r6
.L4539:
	add	#64,r9
	mov.w	@(8,r9),r0
	mov	r4,r14
	sub	r10,r14
	extu.w	r0,r8
	mov	r14,r0
	cmp/eq	#16,r0
	bf	.L4538
	bra	.L4391
	nop
.L4538:
	mov	#16,r1
	cmp/hi	r1,r14
	bt.s	.L4392
	cmp/eq	#28,r0
	cmp/eq	#4,r0
	bt.s	.L4393
	mov	#4,r1
	cmp/hi	r1,r14
	bt.s	.L4394
	cmp/eq	#8,r0
	tst	r14,r14
	bt	.L4395
.L4515:
	bra	.L4540
	mov	r6,r0
.L4394:
	bf.s	.L4537
	cmp/eq	#12,r0
	bra	.L4396
	nop
.L4537:
	bf	.L4536
	bra	.L4541
	mov.l	@r12,r7
.L4536:
	bra	.L4540
	mov	r6,r0
.L4392:
	bf.s	.L4535
	mov	#28,r1
	bra	.L4398
	nop
.L4535:
	cmp/hi	r1,r14
	bt.s	.L4399
	cmp/eq	#32,r0
	cmp/eq	#20,r0
	bf.s	.L4534
	cmp/eq	#24,r0
	bra	.L4400
	nop
.L4534:
	bf	.L4533
	bra	.L4542
	mov.l	@r12,r7
.L4533:
	bra	.L4540
	mov	r6,r0
.L4399:
	bf.s	.L4532
	cmp/eq	#40,r0
	bra	.L4402
	nop
.L4532:
	bf	.L4531
	bra	.L4403
	nop
.L4531:
	bra	.L4540
	mov	r6,r0
	.align 1
.L4468:
	.short	16344
.L4469:
	.short	8612
.L4470:
	.align 2
.L4462:
	.long	430803
.L4463:
	.long	430744
.L4464:
	.long	430804
.L4465:
	.long	_cpu
.L4466:
	.long	16777215
.L4467:
	.long	-1654784
.L4395:
	mov.w	.L4472,r4
	mov.l	.L4476,r0
	add	r3,r4
	jsr	@r0
	mov.l	r3,@(12,r15)
	mov	#-16,r2
	mov.w	r0,@(2,r12)
	tst	r0,r0
	and	r8,r2
	bf.s	.L4404
	mov.l	@(12,r15),r3
	mov	#4,r14
.L4404:
	swap.b	r0,r0
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r8
	shll2	r8
	add	r8,r8
	mov	r8,r0
	or	r2,r0
	mov.l	.L4490,r2
	mov	r10,r1
	add	#4,r1
	mov	r0,r8
	mov.l	r1,@(0,r9)
	or	r14,r8
	mov.w	.L4475,r0
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r9)
	add	#-12,r1
	mov	r8,r0
	mov.l	r10,@(4,r9)
	cmp/pl	r1
	mov.w	r0,@(8,r9)
	bf.s	.L4525
	mov.l	r1,@(52,r2)
.L4393:
	mov.l	.L4476,r0
	mov	r11,r1
	mov.l	@r12,r14
	add	#4,r1
	mov	r1,r4
	mov.l	r3,@(12,r15)
	extu.w	r14,r14
	jsr	@r0
	mov.l	r1,@(8,r15)
	mov	r0,r7
	mov.l	.L4477,r1
	sub	r14,r7
	extu.w	r7,r7
	mov.l	r0,@r15
	mov	r7,r5
	mov.l	r7,@(4,r15)
	jsr	@r1
	mov.l	@(8,r15),r4
	mov	#-16,r1
	mov.l	@(4,r15),r7
	and	r1,r8
	mov.l	@r15,r2
	tst	r7,r7
	mov.l	@r15,r1
	xor	r14,r2
	movt	r6
	xor	r7,r1
	and	r2,r1
	swap.b	r1,r0
	mov.w	.L4478,r1
	tst	#128,r0
	mov	#-1,r2
	negc	r2,r2
	mov.l	@r15,r0
	tst	r1,r7
	mov	#-1,r7
	negc	r7,r7
	cmp/hi	r0,r14
	movt	r1
	shll2	r7
	or	r8,r1
	add	r7,r7
	add	r2,r2
	or	r7,r1
	or	r2,r1
	shll2	r6
	or	r6,r1
	mov	r1,r0
	shll2	r0
	shll2	r0
	and	#16,r0
	mov	#-17,r8
	and	r8,r1
	mov	r0,r8
	or	r1,r8
	mov.l	.L4490,r2
	mov	r10,r1
	add	#8,r1
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L4480,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r9)
	add	#-16,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	mov.l	r1,@(52,r2)
	bf.s	.L4525
	mov.l	@(12,r15),r3
.L4396:
	mov.w	.L4481,r4
	mov.l	.L4489,r0
	jsr	@r0
	add	r3,r4
	mov	r0,r1
	tst	r1,r1
	movt	r2
	mov.l	r0,@r12
	shll	r1
	mov	#-16,r0
	and	r8,r0
	movt	r8
	shll2	r8
	add	r8,r8
	shll2	r2
	or	r0,r8
	or	r2,r8
	mov	r10,r1
	mov.l	.L4490,r2
	add	#12,r1
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L4484,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r9)
	add	#-16,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bt.s	.L4397
	mov.l	r1,@(52,r2)
.L4525:
	bra	.L4388
	mov	#1,r6
.L4397:
	mov.l	@r12,r7
.L4541:
	mov	r11,r1
	mov.l	.L4489,r0
	add	#4,r1
	mov	r1,r4
	mov.l	r1,@(8,r15)
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov.l	@(4,r15),r7
	mov	r0,r14
	mov.l	.L4486,r1
	sub	r7,r14
	mov	r14,r5
	mov.l	@(8,r15),r4
	jsr	@r1
	mov.l	r0,@(12,r15)
	mov.l	@(12,r15),r0
	mov	#-16,r1
	mov.l	@(4,r15),r7
	and	r1,r8
	mov	r0,r1
	mov	r7,r4
	xor	r14,r1
	xor	r0,r4
	tst	r14,r14
	and	r1,r4
	movt	r6
	shll	r4
	movt	r2
	shll	r14
	movt	r3
	cmp/hi	r0,r7
	movt	r1
	shll2	r3
	or	r8,r1
	add	r3,r3
	add	r2,r2
	or	r3,r1
	or	r2,r1
	shll2	r6
	or	r6,r1
	mov	r1,r0
	shll2	r0
	shll2	r0
	and	#16,r0
	mov	#-17,r8
	and	r8,r1
	mov	r0,r8
	or	r1,r8
	mov.l	.L4490,r2
	mov	r10,r1
	add	#16,r1
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L4488,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r9)
	add	#-24,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4527
	mov.l	r1,@(52,r2)
.L4391:
	mov.l	.L4489,r0
	mov	r13,r4
	jsr	@r0
	add	r11,r4
	mov	r0,r1
	tst	r1,r1
	movt	r2
	mov.l	r0,@r12
	shll	r1
	mov	#-16,r0
	and	r8,r0
	movt	r8
	shll2	r8
	add	r8,r8
	shll2	r2
	or	r0,r8
	or	r2,r8
	mov	r10,r1
	mov.l	.L4490,r2
	add	#20,r1
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L4491,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r9)
	add	#-16,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	bra	.L4471
	cmp/pl	r1
	.align 1
.L4472:
	.short	7722
.L4475:
	.short	12334
.L4478:
	.short	-32768
.L4480:
	.short	-28307
.L4481:
	.short	7768
.L4484:
	.short	8238
.L4488:
	.short	-28243
.L4491:
	.short	8237
.L4492:
	.align 2
.L4476:
	.long	_fr2.lto_priv.159
.L4490:
	.long	_cpu+188
.L4477:
	.long	_fw2.lto_priv.162
.L4489:
	.long	_fr4.lto_priv.160
.L4486:
	.long	_fw4.lto_priv.163
.L4471:
	bf.s	.L4527
	mov.l	r1,@(52,r2)
.L4400:
	mov.l	.L4509,r0
	mov	r11,r4
	add	#4,r4
	jsr	@r0
	add	r13,r4
	mov	r0,r1
	tst	r1,r1
	movt	r2
	mov.l	r0,@(4,r12)
	shll	r1
	mov	#-16,r0
	and	r8,r0
	movt	r8
	shll2	r8
	add	r8,r8
	shll2	r2
	or	r0,r8
	or	r2,r8
	mov	r10,r1
	mov.l	.L4513,r2
	add	#24,r1
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L4495,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r9)
	add	#-16,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bt.s	.L4401
	mov.l	r1,@(52,r2)
.L4527:
	bra	.L4388
	mov	#1,r6
.L4401:
	mov.l	@r12,r7
.L4542:
	mov	r11,r1
	mov.l	.L4509,r0
	add	#4,r1
	mov	r1,r4
	mov.l	r1,@(8,r15)
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov.l	@(4,r15),r7
	mov	r0,r13
	mov.l	.L4511,r1
	sub	r7,r13
	mov	r0,r14
	mov	r13,r5
	jsr	@r1
	mov.l	@(8,r15),r4
	mov.l	@(4,r15),r7
	mov	#-16,r1
	mov	r8,r0
	and	r1,r0
	mov	r7,r4
	mov	r14,r1
	xor	r13,r1
	xor	r14,r4
	tst	r13,r13
	and	r1,r4
	movt	r6
	shll	r4
	movt	r2
	shll	r13
	movt	r3
	cmp/hi	r14,r7
	movt	r1
	shll2	r3
	or	r0,r1
	add	r3,r3
	add	r2,r2
	or	r3,r1
	or	r2,r1
	shll2	r6
	or	r6,r1
	mov	r1,r0
	shll2	r0
	shll2	r0
	and	#16,r0
	mov	#-17,r8
	and	r8,r1
	mov	r0,r8
	or	r1,r8
	mov.l	.L4513,r2
	mov	r10,r1
	add	#28,r1
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L4499,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r9)
	add	#-24,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bt.s	.L4398
	mov.l	r1,@(52,r2)
	bra	.L4388
	mov	#1,r6
.L4398:
	mov.l	.L4509,r0
	mov	r11,r1
	add	#8,r1
	mov.l	@(4,r12),r14
	mov	r1,r4
	jsr	@r0
	mov.l	r1,@(8,r15)
	mov.l	.L4511,r1
	mov	r0,r12
	sub	r14,r12
	mov	r0,r13
	mov	r12,r5
	jsr	@r1
	mov.l	@(8,r15),r4
	mov	#-16,r1
	mov	r8,r0
	and	r1,r0
	mov	r14,r4
	mov	r13,r1
	xor	r12,r1
	xor	r13,r4
	tst	r12,r12
	and	r1,r4
	movt	r7
	shll	r4
	movt	r2
	shll	r12
	movt	r3
	cmp/hi	r13,r14
	movt	r1
	shll2	r3
	or	r0,r1
	add	r3,r3
	add	r2,r2
	or	r3,r1
	or	r2,r1
	shll2	r7
	or	r7,r1
	mov	r1,r0
	shll2	r0
	shll2	r0
	and	#16,r0
	mov	#-17,r8
	and	r8,r1
	mov	r0,r8
	or	r1,r8
	mov.l	.L4513,r2
	mov	r10,r1
	add	#32,r1
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L4503,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r9)
	add	#-24,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4461
	mov.l	r1,@(52,r2)
.L4402:
	mov.l	.L4509,r0
	mov	r11,r14
	add	#4,r14
	jsr	@r0
	mov	r14,r4
	mov.l	.L4505,r12
	mov	r0,r5
	mov.l	.L4511,r1
	mov	r0,r13
	and	r12,r5
	jsr	@r1
	mov	r14,r4
	mov	#-16,r1
	and	r1,r8
	tst	r12,r13
	mov.l	.L4513,r2
	mov	r10,r1
	movt	r0
	add	#40,r1
	shll2	r0
	mov.l	r1,@(0,r9)
	add	#-8,r1
	or	r0,r8
	mov.l	r1,@(4,r9)
	mov.w	.L4512,r0
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r9)
	add	#-32,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L4461
	mov.l	r1,@(52,r2)
.L4403:
	mov.l	.L4509,r0
	add	#8,r11
	jsr	@r0
	mov	r11,r4
	mov.l	.L4510,r12
	mov	r0,r5
	mov.l	.L4511,r1
	mov	r0,r13
	and	r12,r5
	jsr	@r1
	mov	r11,r4
	mov	r10,r1
	add	#48,r1
	mov.l	r1,@(0,r9)
	tst	r12,r13
	mov.w	.L4512,r1
	mov	#-16,r0
	movt	r2
	and	r0,r8
	shll2	r2
	mov	r1,r0
	mov.w	r0,@(10,r9)
	mov	r2,r0
	mov.l	.L4513,r2
	add	#40,r10
	or	r8,r0
	mov.l	@(52,r2),r1
	mov.l	r10,@(4,r9)
	add	#-32,r1
	mov.w	r0,@(8,r9)
	mov.l	r1,@(52,r2)
.L4461:
	mov	#1,r6
.L4417:
.L4388:
	mov	r6,r0
.L4540:
	add	#16,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r14
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L4495:
	.short	8749
.L4499:
	.short	-28243
.L4503:
	.short	-27731
.L4512:
	.short	685
.L4514:
	.align 2
.L4509:
	.long	_fr4.lto_priv.160
.L4513:
	.long	_cpu+188
.L4511:
	.long	_fw4.lto_priv.163
.L4505:
	.long	67108863
.L4510:
	.long	33554431
	.size	_er17_actor_motion.lto_priv.312, .-_er17_actor_motion.lto_priv.312
	.hidden	_er_scale_trusted_executor.lto_priv.339
	.global	_er_scale_trusted_executor.lto_priv.339
	.section	.bss.er_scale_trusted_executor.lto_priv.339,"aw",@nobits
	.align 2
	.type	_er_scale_trusted_executor.lto_priv.339, @object
	.size	_er_scale_trusted_executor.lto_priv.339, 4
_er_scale_trusted_executor.lto_priv.339:
	.zero	4
	.section	.rodata.er11_metadata,"a"
	.align 2
	.type	_er11_metadata, @object
	.size	_er11_metadata, 512
_er11_metadata:
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	1
	.byte	0
	.byte	0
	.byte	0
	.byte	1
	.byte	0
	.byte	0
	.byte	0
	.byte	2
	.byte	0
	.byte	0
	.byte	0
	.byte	2
	.byte	0
	.byte	0
	.byte	0
	.byte	3
	.byte	0
	.byte	0
	.byte	0
	.byte	3
	.byte	0
	.byte	0
	.byte	0
	.byte	4
	.byte	0
	.byte	0
	.byte	0
	.byte	4
	.byte	0
	.byte	0
	.byte	0
	.byte	5
	.byte	0
	.byte	0
	.byte	0
	.byte	5
	.byte	0
	.byte	0
	.byte	0
	.byte	6
	.byte	0
	.byte	0
	.byte	0
	.byte	6
	.byte	0
	.byte	0
	.byte	0
	.byte	7
	.byte	0
	.byte	0
	.byte	0
	.byte	7
	.byte	0
	.byte	0
	.byte	1
	.byte	0
	.byte	0
	.byte	0
	.byte	1
	.byte	0
	.byte	0
	.byte	0
	.byte	1
	.byte	1
	.byte	0
	.byte	0
	.byte	1
	.byte	1
	.byte	0
	.byte	0
	.byte	1
	.byte	2
	.byte	0
	.byte	0
	.byte	1
	.byte	2
	.byte	0
	.byte	0
	.byte	1
	.byte	3
	.byte	0
	.byte	0
	.byte	1
	.byte	3
	.byte	0
	.byte	0
	.byte	1
	.byte	4
	.byte	0
	.byte	0
	.byte	1
	.byte	4
	.byte	0
	.byte	0
	.byte	1
	.byte	5
	.byte	0
	.byte	0
	.byte	1
	.byte	5
	.byte	0
	.byte	0
	.byte	1
	.byte	6
	.byte	0
	.byte	0
	.byte	1
	.byte	6
	.byte	0
	.byte	0
	.byte	1
	.byte	7
	.byte	0
	.byte	0
	.byte	1
	.byte	7
	.byte	0
	.byte	0
	.byte	2
	.byte	0
	.byte	0
	.byte	4
	.byte	2
	.byte	0
	.byte	0
	.byte	8
	.byte	2
	.byte	1
	.byte	0
	.byte	4
	.byte	2
	.byte	1
	.byte	0
	.byte	8
	.byte	2
	.byte	2
	.byte	0
	.byte	4
	.byte	2
	.byte	2
	.byte	0
	.byte	8
	.byte	2
	.byte	3
	.byte	0
	.byte	4
	.byte	2
	.byte	3
	.byte	0
	.byte	8
	.byte	2
	.byte	4
	.byte	0
	.byte	4
	.byte	2
	.byte	4
	.byte	0
	.byte	8
	.byte	2
	.byte	5
	.byte	0
	.byte	4
	.byte	2
	.byte	5
	.byte	0
	.byte	8
	.byte	2
	.byte	6
	.byte	0
	.byte	4
	.byte	2
	.byte	6
	.byte	0
	.byte	8
	.byte	2
	.byte	7
	.byte	0
	.byte	4
	.byte	2
	.byte	7
	.byte	0
	.byte	8
	.byte	2
	.byte	0
	.byte	1
	.byte	4
	.byte	2
	.byte	0
	.byte	1
	.byte	8
	.byte	2
	.byte	1
	.byte	1
	.byte	4
	.byte	2
	.byte	1
	.byte	1
	.byte	8
	.byte	2
	.byte	2
	.byte	1
	.byte	4
	.byte	2
	.byte	2
	.byte	1
	.byte	8
	.byte	2
	.byte	3
	.byte	1
	.byte	4
	.byte	2
	.byte	3
	.byte	1
	.byte	8
	.byte	2
	.byte	4
	.byte	1
	.byte	4
	.byte	2
	.byte	4
	.byte	1
	.byte	8
	.byte	2
	.byte	5
	.byte	1
	.byte	4
	.byte	2
	.byte	5
	.byte	1
	.byte	8
	.byte	2
	.byte	6
	.byte	1
	.byte	4
	.byte	2
	.byte	6
	.byte	1
	.byte	8
	.byte	2
	.byte	7
	.byte	1
	.byte	4
	.byte	2
	.byte	7
	.byte	1
	.byte	8
	.byte	2
	.byte	0
	.byte	1
	.byte	6
	.byte	2
	.byte	0
	.byte	1
	.byte	10
	.byte	2
	.byte	1
	.byte	1
	.byte	6
	.byte	2
	.byte	1
	.byte	1
	.byte	10
	.byte	2
	.byte	2
	.byte	1
	.byte	6
	.byte	2
	.byte	2
	.byte	1
	.byte	10
	.byte	2
	.byte	3
	.byte	1
	.byte	6
	.byte	2
	.byte	3
	.byte	1
	.byte	10
	.byte	2
	.byte	4
	.byte	1
	.byte	6
	.byte	2
	.byte	4
	.byte	1
	.byte	10
	.byte	2
	.byte	5
	.byte	1
	.byte	6
	.byte	2
	.byte	5
	.byte	1
	.byte	10
	.byte	2
	.byte	6
	.byte	1
	.byte	6
	.byte	2
	.byte	6
	.byte	1
	.byte	10
	.byte	2
	.byte	7
	.byte	1
	.byte	6
	.byte	2
	.byte	7
	.byte	1
	.byte	10
	.byte	2
	.byte	0
	.byte	0
	.byte	8
	.byte	2
	.byte	0
	.byte	0
	.byte	12
	.byte	2
	.byte	1
	.byte	0
	.byte	8
	.byte	2
	.byte	1
	.byte	0
	.byte	12
	.byte	2
	.byte	2
	.byte	0
	.byte	8
	.byte	2
	.byte	2
	.byte	0
	.byte	12
	.byte	2
	.byte	3
	.byte	0
	.byte	8
	.byte	2
	.byte	3
	.byte	0
	.byte	12
	.byte	2
	.byte	4
	.byte	0
	.byte	8
	.byte	2
	.byte	4
	.byte	0
	.byte	12
	.byte	2
	.byte	5
	.byte	0
	.byte	8
	.byte	2
	.byte	5
	.byte	0
	.byte	12
	.byte	2
	.byte	6
	.byte	0
	.byte	8
	.byte	2
	.byte	6
	.byte	0
	.byte	12
	.byte	2
	.byte	7
	.byte	0
	.byte	8
	.byte	2
	.byte	7
	.byte	0
	.byte	12
	.byte	2
	.byte	0
	.byte	0
	.byte	10
	.byte	2
	.byte	0
	.byte	0
	.byte	14
	.byte	2
	.byte	1
	.byte	0
	.byte	10
	.byte	2
	.byte	1
	.byte	0
	.byte	14
	.byte	2
	.byte	2
	.byte	0
	.byte	10
	.byte	2
	.byte	2
	.byte	0
	.byte	14
	.byte	2
	.byte	3
	.byte	0
	.byte	10
	.byte	2
	.byte	3
	.byte	0
	.byte	14
	.byte	2
	.byte	4
	.byte	0
	.byte	10
	.byte	2
	.byte	4
	.byte	0
	.byte	14
	.byte	2
	.byte	5
	.byte	0
	.byte	10
	.byte	2
	.byte	5
	.byte	0
	.byte	14
	.byte	2
	.byte	6
	.byte	0
	.byte	10
	.byte	2
	.byte	6
	.byte	0
	.byte	14
	.byte	2
	.byte	7
	.byte	0
	.byte	10
	.byte	2
	.byte	7
	.byte	0
	.byte	14
	.byte	2
	.byte	0
	.byte	0
	.byte	8
	.byte	2
	.byte	0
	.byte	0
	.byte	12
	.byte	2
	.byte	1
	.byte	0
	.byte	12
	.byte	2
	.byte	1
	.byte	0
	.byte	16
	.byte	2
	.byte	2
	.byte	0
	.byte	8
	.byte	2
	.byte	2
	.byte	0
	.byte	12
	.byte	2
	.byte	3
	.byte	0
	.byte	10
	.byte	2
	.byte	3
	.byte	0
	.byte	14
	.byte	3
	.byte	4
	.byte	0
	.byte	4
	.byte	3
	.byte	4
	.byte	0
	.byte	8
	.byte	2
	.byte	5
	.byte	0
	.byte	0
	.byte	2
	.byte	5
	.byte	0
	.byte	0
	.byte	2
	.byte	6
	.byte	0
	.byte	0
	.byte	2
	.byte	6
	.byte	0
	.byte	0
	.byte	2
	.byte	7
	.byte	0
	.byte	0
	.byte	2
	.byte	7
	.byte	0
	.byte	0
	.section	.rodata.er09_sizes,"a"
	.align 2
	.type	_er09_sizes, @object
	.size	_er09_sizes, 4
_er09_sizes:
	.byte	1
	.byte	2
	.byte	4
	.byte	8
	.section	.rodata.er_native_object_head_bits,"a"
	.align 2
	.type	_er_native_object_head_bits, @object
	.size	_er_native_object_head_bits, 137
_er_native_object_head_bits:
	.byte	1
	.byte	69
	.byte	3
	.byte	4
	.byte	32
	.byte	0
	.byte	8
	.byte	40
	.byte	8
	.byte	64
	.byte	0
	.byte	9
	.byte	16
	.byte	-119
	.byte	0
	.byte	10
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	64
	.byte	-124
	.byte	4
	.byte	32
	.byte	-128
	.byte	8
	.byte	64
	.byte	-120
	.byte	17
	.byte	98
	.byte	-124
	.byte	24
	.byte	33
	.byte	48
	.byte	0
	.byte	64
	.byte	-128
	.byte	0
	.byte	0
	.byte	16
	.byte	0
	.byte	64
	.byte	96
	.byte	8
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	32
	.byte	0
	.byte	0
	.byte	4
	.byte	0
	.byte	64
	.byte	0
	.byte	33
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	1
	.byte	0
	.byte	0
	.byte	-124
	.byte	0
	.byte	9
	.byte	0
	.byte	16
	.byte	0
	.byte	8
	.byte	4
	.byte	64
	.byte	64
	.byte	4
	.byte	64
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	-128
	.byte	0
	.byte	0
	.byte	16
	.byte	0
	.byte	8
	.byte	0
	.byte	-112
	.byte	0
	.byte	0
	.byte	0
	.byte	2
	.byte	12
	.byte	8
	.byte	1
	.hidden	_fw1.lto_priv.161
	.hidden	_er_legacy_masks.lto_priv.315
	.hidden	_er_legacy_buckets_exact.lto_priv.314
	.hidden	_er13_overlay_context.lto_priv.177
	.hidden	_er_native_object_head_masks.lto_priv.313
	.hidden	_er13_overlay_executor
	.hidden	_fill_longs.constprop.2
	.hidden	_er_unpack_page
	.hidden	_er_rom16.lto_priv.154
	.hidden	_er_pages
	.hidden	_fw4.lto_priv.163
	.hidden	_fw2.lto_priv.162
	.hidden	_fr4.lto_priv.160
	.hidden	_fr1.lto_priv.158
	.hidden	_fr2.lto_priv.159
	.hidden	_board
	.hidden	_cpu
	.ident	"GCC: (GNU) 8.2.0"
