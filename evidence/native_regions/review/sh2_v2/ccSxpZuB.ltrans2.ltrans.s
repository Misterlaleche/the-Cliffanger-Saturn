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
	mov	#0,r5
	mov.l	r9,@-r15
	mov.l	r10,@-r15
	mov.l	r11,@-r15
	mov.l	r12,@-r15
	mov.l	r13,@-r15
	mov.l	.L991,r10
	mov.l	r14,@-r15
	mov	r10,r1
	sts.l	pr,@-r15
	add	#64,r1
	mov.l	@(0,r1),r2
	add	#-124,r15
	cmp/eq	r4,r2
	bf.s	.L2054
	add	#-124,r15
	mov	r1,r2
	add	#124,r2
	mov.l	@(52,r2),r9
	cmp/pl	r9
	bf	.L2054
	mov.l	@(56,r10),r3
	mov.l	.L992,r2
	cmp/eq	r2,r3
	bf	.L2054
	mov.l	@(52,r10),r0
	mov.l	.L993,r3
	mov.w	.L994,r2
	add	r0,r3
	cmp/hi	r2,r3
	bt.s	.L2054
	mov.l	r0,@(8,r15)
	mov	r1,r2
	add	#64,r2
	mov.b	@(7,r2),r0
	tst	r0,r0
	bf	.L2054
	mov.l	.L995,r3
	mov	r10,r7
	mov.l	@(48,r1),r2
	add	#124,r7
	mov.l	.L996,r6
	and	r3,r2
	mov.l	@(4,r7),r3
	mov.l	@(12,r7),r7
	and	r6,r3
	or	r3,r2
	mov.l	@(40,r1),r3
	and	r6,r7
	or	r7,r2
	or	r3,r2
	mov.l	@(8,r15),r3
	mov	#1,r6
	mov	#64,r7
	and	r6,r3
	or	r3,r2
	add	r15,r7
	tst	r2,r2
	bf.s	.L2054
	mov.l	r2,@(4,r7)
	mov	r10,r2
	add	#112,r2
	mov.b	@(1,r2),r0
	tst	r0,r0
	bt	.L2370
.L2054:
	mov.w	.L2696,r0
	braf	r0
	mov	r5,r0
.L2696:
	.word .L2636-.L2696
.L2370:
	mov.w	@(8,r1),r0
	mov	#64,r12
	extu.w	r0,r8
	mov.w	@(10,r1),r0
	add	r15,r12
	mov.l	@(4,r1),r2
	extu.w	r0,r1
	mov.l	.L997,r3
	mov	#124,r13
	mov.l	@(8,r15),r0
	add	r15,r13
	mov.l	.L998,r11
	mov	r0,r5
	add	r0,r3
	mov.l	.L999,r0
	shlr	r3
	add	r5,r11
	add	r5,r0
	shlr	r0
	mov.l	r0,@(16,r7)
	shlr	r11
	mov.l	.L1000,r0
	mov	#124,r7
	add	r15,r7
	add	r5,r0
	shlr	r0
	mov.l	r0,@(20,r12)
	mov	r5,r0
	mov.l	.L1001,r5
	mov	r0,r6
	mov.l	r3,@(24,r15)
	add	r0,r5
	mov.l	.L1002,r0
	shlr	r5
	mov.l	.L1003,r3
	add	r6,r0
	shlr	r0
	mov.l	r0,@(28,r7)
	mov	r6,r0
	mov.l	.L1004,r7
	add	r0,r3
	mov	r0,r12
	add	r6,r7
	mov.l	.L1005,r6
	shlr	r7
	mov.l	r7,@(52,r15)
	add	r0,r6
	shlr	r6
	shlr	r3
	mov.l	.L1006,r0
	mov	#64,r7
	mov.l	r3,@(60,r15)
	add	r12,r0
	mov.l	.L1007,r3
	shlr	r0
	mov.l	r6,@(32,r15)
	add	r12,r3
	mov	#64,r6
	add	r15,r6
	shlr	r3
	mov.l	r3,@(12,r6)
	add	r15,r7
	mov.l	.L1008,r3
	mov.l	.L1009,r14
	add	r12,r3
	shlr	r3
	mov.l	r3,@(48,r6)
	mov.l	.L1010,r3
	mov.l	r0,@(4,r13)
	add	r12,r3
	shlr	r3
	mov.l	r3,@(56,r15)
	mov.l	.L1011,r3
	mov.l	.L1012,r13
	add	r12,r3
	shlr	r3
	mov.l	r3,@(56,r6)
	add	r12,r13
	mov.l	.L1013,r3
	mov	#124,r6
	mov.w	.L1014,r0
	add	r12,r3
	shlr	r3
	mov.l	r3,@(44,r7)
	shlr	r13
	mov.l	@(12,r7),r3
	add	r15,r6
	add	r3,r3
	add	r14,r3
	mov.l	r3,@(60,r7)
	mov.l	.L1015,r3
	add	r12,r3
	shlr	r3
	mov.l	r3,@(0,r7)
	add	r3,r3
	mov	r3,r7
	mov.l	.L1016,r3
	add	r14,r7
	mov.l	r7,@(r0,r15)
	add	r12,r3
	mov	#64,r7
	shlr	r3
	add	r15,r7
	mov.l	r3,@(40,r7)
	mov.l	.L1017,r3
	mov.l	.L1018,r0
	add	r12,r3
	shlr	r3
	add	r12,r0
	shlr	r0
	mov.l	@(8,r15),r12
	mov.l	r0,@(16,r6)
	mov.l	.L1019,r0
	mov.l	r3,@(36,r7)
	add	r12,r0
	shlr	r0
	mov.l	r0,@(12,r6)
	mov	#124,r7
	mov.l	.L1020,r0
	add	r15,r7
	mov.l	.L1021,r3
	add	r12,r0
	shlr	r0
	mov.l	r0,@(20,r6)
	add	r12,r3
	mov.l	.L1022,r0
	add	r12,r0
	shlr	r0
	mov.l	r0,@(24,r7)
	shlr	r3
	mov	#96,r0
	mov.l	r3,@(r0,r15)
	mov	#0,r3
	mov.l	@(4,r7),r7
	mov.w	.L1029,r0
	mov.l	.L1024,r12
	add	r7,r0
	mov.w	.L1029,r7
	add	r0,r0
	mov	r12,r6
	add	r0,r6
	add	r7,r13
	mov.l	r6,@(40,r15)
	add	r13,r13
	mov	r12,r0
	mov	#64,r6
	add	r13,r0
	add	r15,r6
	mov.l	r0,@(24,r6)
	mov	r12,r6
	mov.w	.L1026,r0
	mov	r12,r13
	mov.l	@(r0,r15),r0
	add	r7,r0
	add	r0,r0
	mov	#124,r7
	add	r15,r7
	add	r0,r6
	mov.l	r6,@(32,r7)
	mov.w	.L1029,r0
	mov.l	@(12,r7),r6
	add	r6,r0
	add	r0,r0
	add	r0,r13
	mov	#80,r0
	mov.l	r13,@(36,r7)
	mov	r12,r13
	mov.l	@(r0,r15),r7
	mov	r12,r6
	mov.w	.L1029,r0
	add	r7,r0
	add	r0,r0
	add	r0,r13
	mov.w	.L1029,r0
	mov	r12,r7
	mov.l	r13,@(28,r15)
	add	r0,r11
	add	r11,r11
	add	r11,r6
	mov.l	r6,@(12,r15)
	mov	#64,r6
	add	r15,r6
	mov.l	@(20,r6),r6
	mov	r13,r11
	bra	.L990
	add	r6,r0
	.align 1
.L994:
	.short	16320
.L1014:
	.short	132
.L1029:
	.short	16400
.L1026:
	.short	140
.L1030:
	.align 2
.L991:
	.long	_cpu
.L992:
	.long	1654784
.L993:
	.long	-1654784
.L995:
	.long	-16711936
.L996:
	.long	-65536
.L997:
	.long	-1654730
.L998:
	.long	-1654778
.L999:
	.long	-1654780
.L1000:
	.long	-1654776
.L1001:
	.long	-1654774
.L1002:
	.long	-1654721
.L1003:
	.long	-1654748
.L1004:
	.long	-1654726
.L1005:
	.long	-1654771
.L1006:
	.long	-1654746
.L1007:
	.long	-1654752
.L1008:
	.long	-1654750
.L1009:
	.long	_board+32800
.L1010:
	.long	-1654772
.L1011:
	.long	-1654770
.L1012:
	.long	-1654740
.L1013:
	.long	-1654768
.L1015:
	.long	-1654744
.L1016:
	.long	-1654742
.L1017:
	.long	-1654727
.L1018:
	.long	-1654738
.L1019:
	.long	-1654734
.L1020:
	.long	-1654764
.L1021:
	.long	-1654762
.L1022:
	.long	-1654728
.L1024:
	.long	_board
.L990:
	add	r0,r0
	add	r0,r7
	mov.w	.L1058,r0
	mov	r12,r6
	mov.l	r7,@(16,r15)
	add	r0,r5
	add	r5,r5
	add	r5,r6
	mov.l	@(8,r15),r0
	mov	#64,r7
	mov.l	@(16,r15),r5
	add	r15,r7
	and	#1,r0
	mov.l	r5,@(20,r15)
	mov.l	@(40,r15),r5
	mov.l	r6,@(8,r7)
	mov.l	r0,@(44,r15)
	mov.w	.L1058,r6
	mov.l	@(32,r15),r0
	mov.l	r5,@(28,r7)
	add	r0,r6
	mov.w	.L1051,r7
	add	r6,r6
	mov.l	@(8,r15),r0
	mov	r12,r5
	add	r6,r5
	add	r15,r7
	mov.l	r5,@(8,r7)
	add	#13,r0
	mov.l	@(16,r15),r5
	and	#1,r0
	mov.l	r0,@(12,r7)
	mov	#72,r0
	mov.l	r5,@(32,r15)
	mov.l	r5,@(48,r15)
	mov.w	.L1058,r7
	mov.l	@(52,r15),r5
	mov.l	@(r0,r15),r6
	add	r5,r7
	add	r7,r7
	mov.l	r6,@(36,r15)
	mov	#124,r0
	mov	r12,r6
	add	r7,r6
	add	r15,r0
	mov.l	r6,@(40,r0)
	mov.w	.L1058,r7
	mov.l	@(28,r0),r0
	mov.w	.L1051,r5
	add	r0,r7
	mov.l	@(8,r15),r0
	add	r15,r5
	mov.l	r6,@(16,r5)
	add	r7,r7
	mov	r12,r6
	add	r7,r6
	add	#63,r0
	mov.l	r6,@(20,r5)
	and	#1,r0
	mov.l	r13,@(52,r15)
	mov	r12,r6
	mov.l	r0,@(24,r5)
	mov	#116,r0
	mov.l	@(24,r15),r5
	mov.w	.L1058,r7
	add	r5,r7
	add	r7,r7
	add	r7,r6
	mov.l	r6,@(r0,r15)
	mov	r6,r7
	mov.l	@(8,r15),r0
	mov.w	.L1051,r5
	and	#1,r0
	mov.l	r6,@(24,r15)
	mov	#124,r6
	add	r15,r6
	add	r15,r5
	mov.l	r0,@(28,r5)
	mov.l	r7,@(44,r6)
	mov.l	@(20,r6),r5
	mov	r12,r6
	mov.w	.L1058,r7
	mov.w	.L1051,r0
	add	r5,r7
	add	r7,r7
	add	r7,r6
	add	r15,r0
	mov.l	r6,@(32,r0)
	mov	#124,r6
	add	r15,r6
	mov.l	@(24,r6),r6
	mov	r12,r5
	mov.w	.L1058,r7
	add	r6,r7
	add	r7,r7
	add	r7,r5
	mov.l	r5,@(36,r0)
	mov	#96,r0
	mov.l	@(r0,r15),r0
	mov	r12,r5
	mov.w	.L1058,r7
	mov	#64,r6
	add	r15,r6
	add	r0,r7
	add	r7,r7
	mov.l	@(8,r15),r0
	add	r7,r5
	mov.l	r5,@(32,r6)
	mov	#124,r5
	and	#1,r0
	add	r15,r5
	mov.l	r0,@(48,r5)
	mov.l	@(32,r6),r7
	mov	r12,r6
	mov.w	.L1044,r0
	mov.l	r7,@(r0,r15)
	mov	#100,r0
	mov.l	@(r0,r15),r5
	mov	#100,r0
	mov.w	.L1058,r7
	add	r5,r7
	add	r7,r7
	add	r7,r6
	mov.l	r6,@(r0,r15)
	mov.l	@(8,r15),r0
	mov.w	.L1051,r5
	add	#57,r0
	and	#1,r0
	add	r15,r5
	mov.l	r0,@(44,r5)
	mov	#64,r0
	mov.l	r6,@(48,r5)
	mov	r12,r6
	mov.l	@(60,r15),r5
	mov.w	.L1058,r7
	add	r5,r7
	add	r7,r7
	mov.l	@(r0,r15),r5
	add	r7,r6
	mov.w	.L1058,r7
	mov.w	.L1049,r0
	add	r5,r7
	mov.l	r6,@(60,r15)
	add	r7,r7
	mov	r12,r6
	add	r7,r6
	mov.l	r6,@(r0,r15)
	mov	#104,r0
	mov.l	@(r0,r15),r6
	mov	r12,r0
	mov.w	.L1058,r7
	mov	#64,r5
	add	r15,r5
	add	r6,r7
	mov	#124,r6
	add	r7,r7
	add	r15,r6
	add	r7,r0
	mov.l	@(52,r6),r7
	mov	#124,r6
	add	r15,r6
	mov.l	r0,@(40,r5)
	mov.l	r0,@(60,r6)
	mov.w	.L1051,r5
	mov.l	@(8,r15),r0
	add	r15,r5
	mov.l	r7,@(56,r6)
	and	#1,r0
	mov.l	r0,@(0,r5)
	mov	#108,r0
	mov.l	@(60,r15),r6
	mov.w	.L1058,r7
	mov.l	r6,@(52,r5)
	mov	r12,r6
	mov.l	@(r0,r15),r5
	mov	#64,r0
	add	r5,r7
	add	r7,r7
	add	r7,r6
	mov.l	r6,@(r0,r15)
	mov	#64,r5
	mov.l	@(8,r15),r0
	add	r15,r5
	mov.w	.L1058,r7
	and	#1,r0
	mov.l	r0,@(44,r5)
	mov.w	.L1054,r0
	mov.l	@(56,r15),r5
	mov.l	r6,@(r0,r15)
	add	r5,r7
	mov.w	.L1055,r0
	add	r7,r7
	mov	r12,r6
	add	r7,r6
	mov.l	r6,@(r0,r15)
	mov	#120,r0
	mov.l	@(r0,r15),r6
	mov	#64,r5
	mov.w	.L1058,r7
	mov	r12,r0
	add	r15,r5
	add	r6,r7
	add	r7,r7
	add	r7,r0
	mov.l	r0,@(56,r5)
	mov	r12,r6
	mov.l	@(12,r5),r0
	mov.w	.L1058,r7
	add	r0,r7
	add	r7,r7
	add	r7,r6
	mov.l	r6,@(12,r5)
	mov	r12,r6
	mov.l	@(48,r5),r5
	mov	#112,r0
	mov.w	.L1058,r7
	add	r5,r7
	add	r7,r7
	add	r7,r6
	mov.l	r6,@(r0,r15)
.L166:
	mov.l	.L1059,r5
	cmp/eq	r5,r4
	bf.s	.L2635
	cmp/hi	r5,r4
	bra	.L167
	add	#-4,r9
.L2635:
	bf	.L2634
	bra	.L168
	nop
.L2634:
	mov.l	.L1060,r6
	cmp/eq	r6,r4
	bf.s	.L2633
	cmp/hi	r6,r4
	mov.w	.L2697,r7
	braf	r7
	mov	#8,r7
.L2697:
	.word .L169-.L2697
.L2633:
	bf	.L2632
	bra	.L170
	nop
.L2632:
	mov.l	.L1061,r7
	bra	.L1031
	cmp/eq	r7,r4
	.align 1
.L1058:
	.short	16400
.L1051:
	.short	188
.L1044:
	.short	228
.L1049:
	.short	176
.L1054:
	.short	192
.L1055:
	.short	244
.L1062:
	.align 2
.L1059:
	.long	395494
.L1060:
	.long	394734
.L1061:
	.long	394614
.L1031:
	bf.s	.L2631
	cmp/hi	r7,r4
	bra	.L171
	mov	#40,r7
.L2631:
	bt	.L172
	mov.l	.L1063,r13
	cmp/eq	r13,r4
	bf.s	.L2630
	cmp/hi	r13,r4
	bra	.L173
	nop
.L2630:
	bt	.L174
	mov.l	.L1064,r0
	cmp/eq	r0,r4
	bf	.L2629
	bra	.L2637
	mov.l	@(60,r10),r4
.L2629:
	mov.l	.L1065,r5
	cmp/eq	r5,r4
	bf	.L2628
	bra	.L176
	mov	#16,r7
.L2628:
	mov.l	.L1066,r6
	cmp/eq	r6,r4
	bf	.L2063
	bra	.L983
	mov	#36,r7
.L174:
	mov.l	.L1067,r7
	cmp/eq	r7,r4
	bf.s	.L2627
	cmp/hi	r7,r4
	bra	.L179
	mov	#52,r7
.L2627:
	bt.s	.L180
	add	#-2,r7
	cmp/eq	r7,r4
	bf	.L2626
	bra	.L181
	add	#-4,r9
.L2626:
.L2063:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2698,r13
	braf	r13
	mov.l	@r15+,r13
.L2698:
	.word .L2638-.L2698
.L180:
	mov.l	.L1068,r7
	cmp/eq	r7,r4
	bf	.L2625
	bra	.L182
	mov	#72,r7
.L2625:
	add	#22,r7
	cmp/eq	r7,r4
	bf	.L2624
	bra	.L183
	mov	#72,r7
.L2624:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2699,r13
	braf	r13
	mov.l	@r15+,r13
.L2699:
	.word .L2638-.L2699
.L172:
	mov.l	.L1069,r7
	cmp/eq	r7,r4
	bf.s	.L2623
	cmp/hi	r7,r4
	mov.w	.L2700,r1
	braf	r1
	mov.l	@(32,r10),r1
.L2700:
	.word .L2639-.L2700
.L2623:
	bt	.L185
	mov.l	.L1070,r13
	cmp/eq	r13,r4
	bf.s	.L2622
	cmp/hi	r13,r4
	bra	.L186
	mov	#20,r7
.L2622:
	bt.s	.L187
	add	#-58,r7
	cmp/eq	r7,r4
	bf	.L2072
	bra	.L188
	nop
.L2072:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2701,r13
	braf	r13
	mov.l	@r15+,r13
.L2701:
	.word .L2638-.L2701
.L187:
	mov.l	.L1071,r0
	cmp/eq	r0,r4
	bf	.L2620
	mov.w	.L2702,r7
	braf	r7
	nop
.L2702:
	.word .L620-.L2702
.L2620:
	mov.l	.L1073,r5
	cmp/eq	r5,r4
	bf	.L2072
	mov.l	.L1073,r7
	mov.w	.L2703,r6
	braf	r6
	mov	#48,r6
.L2703:
	.word .L2640-.L2703
.L185:
	mov.l	.L1074,r6
	cmp/eq	r6,r4
	bf.s	.L2619
	cmp/hi	r6,r4
	mov.w	.L2704,r7
	braf	r7
	mov	#16,r6
.L2704:
	.word .L622-.L2704
.L2619:
	bt	.L192
	mov.l	.L1075,r7
	cmp/eq	r7,r4
	bf	.L2195
	mov.w	.L2705,r7
	braf	r7
	mov	#58,r7
.L2705:
	.word .L2641-.L2705
.L2195:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2706,r13
	braf	r13
	mov.l	@r15+,r13
.L2706:
	.word .L2638-.L2706
.L192:
	mov.l	.L1076,r13
	cmp/eq	r13,r4
	bf	.L2618
	mov.w	.L2707,r0
	braf	r0
	mov	#64,r0
.L2707:
	.word .L2642-.L2707
.L2618:
	mov.l	.L1077,r0
	cmp/eq	r0,r4
	bf	.L2204
	mov.w	.L2708,r7
	braf	r7
	mov	#16,r7
.L2708:
	.word .L2643-.L2708
.L2204:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2709,r13
	braf	r13
	mov.l	@r15+,r13
.L2709:
	.word .L2638-.L2709
.L170:
	mov.l	.L1078,r5
	cmp/eq	r5,r4
	bf.s	.L2617
	cmp/hi	r5,r4
	bra	.L196
	mov	#31,r0
.L2617:
	bt	.L197
	mov.l	.L1079,r6
	cmp/eq	r6,r4
	bf.s	.L2616
	cmp/hi	r6,r4
	mov.w	.L2710,r7
	braf	r7
	mov	#24,r7
.L2710:
	.word .L2644-.L2710
.L2616:
	bt	.L199
	mov.l	.L1080,r7
	cmp/eq	r7,r4
	bf.s	.L2147
	cmp/hi	r7,r4
	mov.w	.L2711,r13
	braf	r13
	mov.l	@(60,r10),r13
.L2711:
	.word .L2645-.L2711
.L2147:
	bt	.L201
	mov.l	.L1081,r13
	cmp/eq	r13,r4
	bf	.L2615
	bra	.L202
	mov.l	@(60,r15),r7
.L2615:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2712,r13
	braf	r13
	mov.l	@r15+,r13
.L2712:
	.word .L2638-.L2712
.L201:
	mov.l	.L1082,r0
	cmp/eq	r0,r4
	bf	.L2160
	mov.w	.L2713,r7
	braf	r7
	mov	#12,r7
.L2713:
	.word .L2646-.L2713
.L2160:
	mov.l	.L1083,r5
	cmp/eq	r5,r4
	bf	.L2613
	mov.w	.L2714,r7
	braf	r7
	mov	#32,r7
.L2714:
	.word .L2647-.L2714
.L2613:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2715,r13
	braf	r13
	mov.l	@r15+,r13
.L2715:
	.word .L2638-.L2715
.L199:
	mov.l	.L1084,r6
	cmp/eq	r6,r4
	bf.s	.L2612
	cmp/hi	r6,r4
	mov.w	.L2716,r7
	braf	r7
	mov	#44,r7
.L2716:
	.word .L2648-.L2716
.L2612:
	bt	.L206
	mov.l	.L1085,r7
	cmp/eq	r7,r4
	bf	.L2611
	mov.w	.L2717,r7
	braf	r7
	mov	#80,r7
.L2717:
	.word .L2649-.L2717
.L2611:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2718,r13
	braf	r13
	mov.l	@r15+,r13
.L2718:
	.word .L2638-.L2718
.L206:
	mov.l	.L1086,r13
	cmp/eq	r13,r4
	bf	.L2328
	mov.w	.L2719,r7
	braf	r7
	mov	#20,r7
.L2719:
	.word .L2650-.L2719
.L2328:
	mov.l	.L1087,r7
	cmp/eq	r7,r4
	bf	.L2610
	mov.w	.L2720,r7
	braf	r7
	mov	#32,r7
.L2720:
	.word .L209-.L2720
.L2610:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2721,r13
	braf	r13
	mov.l	@r15+,r13
.L2721:
	.word .L2638-.L2721
.L197:
	mov.l	.L1088,r0
	cmp/eq	r0,r4
	bf.s	.L2609
	cmp/hi	r0,r4
	bra	.L210
	mov	#4,r7
.L2609:
	bt	.L211
	mov.l	.L1089,r5
	cmp/eq	r5,r4
	bf.s	.L2608
	cmp/hi	r5,r4
	bra	.L212
	add	#-4,r9
.L2608:
	bt	.L213
	mov.l	.L1090,r7
	cmp/eq	r7,r4
	bf	.L2607
	bra	.L214
	mov	#4,r7
.L2607:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2722,r13
	braf	r13
	mov.l	@r15+,r13
.L2722:
	.word .L2638-.L2722
.L213:
	mov.l	.L1091,r6
	cmp/eq	r6,r4
	bf	.L2606
	mov.w	.L2723,r7
	braf	r7
	mov	r4,r7
.L2723:
	.word .L623-.L2723
.L2606:
	mov.l	.L1092,r7
	cmp/eq	r7,r4
	bf	.L2336
	mov.w	.L2724,r1
	braf	r1
	nop
.L2724:
	.word .L216-.L2724
.L2336:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2725,r13
	braf	r13
	mov.l	@r15+,r13
.L2725:
	.word .L2638-.L2725
.L211:
	mov.l	.L1093,r7
	cmp/eq	r7,r4
	bf.s	.L2604
	cmp/hi	r7,r4
	mov.w	.L2726,r7
	braf	r7
	mov	r4,r7
.L2726:
	.word .L624-.L2726
.L2604:
	bt	.L218
	mov.l	.L1094,r13
	cmp/eq	r13,r4
	bf	.L2603
	bra	.L219
	add	#-4,r9
.L2603:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2727,r13
	braf	r13
	mov.l	@r15+,r13
.L2727:
	.word .L2638-.L2727
.L1095:
	.align 2
.L1063:
	.long	394540
.L1064:
	.long	394528
.L1065:
	.long	394532
.L1066:
	.long	394512
.L1067:
	.long	394546
.L1068:
	.long	394564
.L1069:
	.long	394688
.L1070:
	.long	394634
.L1071:
	.long	394646
.L1073:
	.long	394668
.L1074:
	.long	394712
.L1075:
	.long	394694
.L1076:
	.long	394720
.L1077:
	.long	394726
.L1078:
	.long	395420
.L1079:
	.long	395342
.L1080:
	.long	394758
.L1081:
	.long	394754
.L1082:
	.long	395324
.L1083:
	.long	395332
.L1084:
	.long	395370
.L1085:
	.long	395348
.L1086:
	.long	395390
.L1087:
	.long	395398
.L1088:
	.long	395458
.L1089:
	.long	395438
.L1090:
	.long	395430
.L1091:
	.long	395440
.L1092:
	.long	395448
.L1093:
	.long	395468
.L1094:
	.long	395466
.L218:
	mov.l	.L1096,r7
	cmp/eq	r7,r4
	bf	.L2602
	mov.w	.L2728,r1
	braf	r1
	nop
.L2728:
	.word .L220-.L2728
.L2602:
	add	#10,r7
	cmp/eq	r7,r4
	bf	.L2101
	bra	.L221
	mov	#4,r7
.L2101:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2729,r13
	braf	r13
	mov.l	@r15+,r13
.L2729:
	.word .L2638-.L2729
.L168:
	mov.l	.L1097,r0
	cmp/eq	r0,r4
	bf.s	.L2600
	cmp/hi	r0,r4
	bra	.L222
	mov	#36,r7
.L2600:
	bf	.L2599
	bra	.L223
	nop
.L2599:
	mov.l	.L1098,r5
	cmp/eq	r5,r4
	bf.s	.L2598
	cmp/hi	r5,r4
	mov.w	.L2730,r0
	braf	r0
	mov.l	@(4,r10),r0
.L2730:
	.word .L2651-.L2730
.L2598:
	bt	.L225
	mov.l	.L1099,r6
	cmp/eq	r6,r4
	bf.s	.L2144
	cmp/hi	r6,r4
	mov.w	.L2731,r5
	braf	r5
	nop
.L2731:
	.word .L226-.L2731
.L2144:
	bt	.L227
	mov.l	.L1100,r7
	cmp/eq	r7,r4
	bf	.L2597
	mov.w	.L2732,r1
	braf	r1
	nop
.L2732:
	.word .L228-.L2732
.L2597:
	cmp/hi	r7,r4
	bt	.L229
	mov.l	.L1101,r13
	cmp/eq	r13,r4
	bf	.L2101
	mov	r4,r7
	mov	r2,r4
	mov.w	.L2733,r2
	braf	r2
	mov	#20,r2
.L2733:
	.word .L2652-.L2733
.L229:
	mov.l	.L1102,r0
	cmp/eq	r0,r4
	bf	.L2596
	bra	.L231
	mov	#84,r0
.L2596:
	mov.l	.L1103,r5
	cmp/eq	r5,r4
	bf	.L2595
	bra	.L232
	add	#-4,r9
.L2595:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2734,r13
	braf	r13
	mov.l	@r15+,r13
.L2734:
	.word .L2638-.L2734
.L227:
	mov.l	.L1104,r6
	cmp/eq	r6,r4
	bf.s	.L2594
	cmp/hi	r6,r4
	mov.w	.L2735,r7
	braf	r7
	mov.l	@(32,r10),r7
.L2735:
	.word .L2653-.L2735
.L2594:
	bt	.L234
	mov.l	.L1105,r7
	cmp/eq	r7,r4
	bf	.L2593
	mov.w	.L2736,r7
	braf	r7
	mov	#32,r7
.L2736:
	.word .L2654-.L2736
.L2593:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2737,r13
	braf	r13
	mov.l	@r15+,r13
.L2737:
	.word .L2638-.L2737
.L234:
	mov.l	.L1106,r13
	cmp/eq	r13,r4
	bf	.L2592
	bra	.L236
	mov	#114,r7
.L2592:
	mov.l	.L1107,r0
	cmp/eq	r0,r4
	bf	.L2110
	mov.w	.L2738,r7
	braf	r7
	mov	#52,r7
.L2738:
	.word .L2655-.L2738
.L2110:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2739,r13
	braf	r13
	mov.l	@r15+,r13
.L2739:
	.word .L2638-.L2739
.L225:
	mov.l	.L1108,r5
	cmp/eq	r5,r4
	bf.s	.L2590
	cmp/hi	r5,r4
	mov.w	.L2740,r7
	braf	r7
	mov	#54,r7
.L2740:
	.word .L2656-.L2740
.L2590:
	bt	.L239
	mov.l	.L1109,r6
	cmp/eq	r6,r4
	bf.s	.L2589
	cmp/hi	r6,r4
	mov.w	.L2741,r4
	braf	r4
	mov.l	@(60,r10),r4
.L2741:
	.word .L2657-.L2741
.L2589:
	bt	.L241
	mov.l	.L1111,r7
	cmp/eq	r7,r4
	bf	.L2110
	mov.l	.L1111,r7
	mov.w	.L2742,r6
	braf	r6
	mov	#24,r6
.L2742:
	.word .L2658-.L2742
.L241:
	mov.l	.L1112,r13
	cmp/eq	r13,r4
	bf	.L2588
	bra	.L243
	mov	#112,r7
.L2588:
	mov.l	.L1113,r0
	cmp/eq	r0,r4
	bf	.L2587
	mov.w	.L2743,r6
	braf	r6
	nop
.L2743:
	.word .L244-.L2743
.L2587:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2744,r13
	braf	r13
	mov.l	@r15+,r13
.L2744:
	.word .L2638-.L2744
.L239:
	mov.l	.L1114,r5
	cmp/eq	r5,r4
	bf.s	.L2586
	cmp/hi	r5,r4
	mov.w	.L2745,r4
	braf	r4
	mov.l	@(60,r10),r4
.L2745:
	.word .L2659-.L2745
.L2586:
	bt	.L246
	mov.l	.L1115,r6
	cmp/eq	r6,r4
	bf	.L2352
	mov.w	.L2746,r7
	braf	r7
	mov	#24,r7
.L2746:
	.word .L2660-.L2746
.L2352:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2747,r13
	braf	r13
	mov.l	@r15+,r13
.L2747:
	.word .L2638-.L2747
.L246:
	mov.l	.L1116,r7
	cmp/eq	r7,r4
	bf	.L2585
	bra	.L248
	nop
.L2585:
	mov.l	.L1117,r13
	cmp/eq	r13,r4
	bf	.L2584
	mov.w	.L2748,r7
	braf	r7
	mov	#20,r7
.L2748:
	.word .L2661-.L2748
.L2584:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2749,r13
	braf	r13
	mov.l	@r15+,r13
.L2749:
	.word .L2638-.L2749
.L223:
	mov.l	.L1118,r0
	cmp/eq	r0,r4
	bf.s	.L2583
	cmp/hi	r0,r4
	bra	.L250
	mov	#122,r7
.L2583:
	bf	.L2582
	bra	.L251
	nop
.L2582:
	mov.l	.L1119,r5
	cmp/eq	r5,r4
	bf.s	.L2581
	cmp/hi	r5,r4
	mov.w	.L2750,r7
	braf	r7
	mov	#82,r7
.L2750:
	.word .L2662-.L2750
.L2581:
	bt	.L253
	mov.l	.L1120,r6
	cmp/eq	r6,r4
	bf	.L2580
	mov.w	.L2751,r4
	braf	r4
	mov.l	@(60,r10),r4
.L2751:
	.word .L2663-.L2751
.L2580:
	cmp/hi	r6,r4
	bt	.L255
	mov.l	.L1121,r7
	cmp/eq	r7,r4
	bf	.L2354
	bra	.L256
	nop
.L2354:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2752,r13
	braf	r13
	mov.l	@r15+,r13
.L2752:
	.word .L2638-.L2752
.L255:
	mov.l	.L1122,r7
	cmp/eq	r7,r4
	bf	.L2579
	bra	.L257
	mov	#80,r7
.L2579:
	mov.l	.L1123,r13
	cmp/eq	r13,r4
	bf	.L2578
	mov.w	.L2753,r7
	braf	r7
	mov	#34,r7
.L2753:
	.word .L2664-.L2753
.L2578:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2754,r13
	braf	r13
	mov.l	@r15+,r13
.L2754:
	.word .L2638-.L2754
.L253:
	mov.l	.L1124,r0
	cmp/eq	r0,r4
	bf.s	.L2577
	cmp/hi	r0,r4
	mov.w	.L2755,r7
	braf	r7
	mov	#22,r7
.L2755:
	.word .L2665-.L2755
.L2577:
	bt	.L260
	mov.l	.L1125,r5
	cmp/eq	r5,r4
	bf	.L2576
	mov.w	.L2756,r7
	braf	r7
	mov	#36,r7
.L2756:
	.word .L2666-.L2756
.L2576:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2757,r13
	braf	r13
	mov.l	@r15+,r13
.L2757:
	.word .L2638-.L2757
.L260:
	mov.l	.L1126,r6
	cmp/eq	r6,r4
	bf	.L2357
	mov.w	.L2758,r7
	braf	r7
	mov	#72,r7
.L2758:
	.word .L2667-.L2758
.L2357:
	mov.l	.L1127,r7
	cmp/eq	r7,r4
	bf	.L2575
	mov.w	.L2759,r4
	braf	r4
	mov.l	@(60,r10),r4
.L2759:
	.word .L2668-.L2759
.L2575:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2760,r13
	braf	r13
	mov.l	@r15+,r13
.L2760:
	.word .L2638-.L2760
.L1128:
	.align 2
.L1096:
	.long	395476
.L1097:
	.long	396142
.L1098:
	.long	395674
.L1099:
	.long	395530
.L1100:
	.long	395504
.L1101:
	.long	395496
.L1102:
	.long	395514
.L1103:
	.long	395528
.L1104:
	.long	395582
.L1105:
	.long	395564
.L1106:
	.long	395624
.L1107:
	.long	395660
.L1108:
	.long	395916
.L1109:
	.long	395686
.L1111:
	.long	395676
.L1112:
	.long	395834
.L1113:
	.long	395876
.L1114:
	.long	395946
.L1115:
	.long	395936
.L1116:
	.long	396080
.L1117:
	.long	396132
.L1118:
	.long	396478
.L1119:
	.long	396244
.L1120:
	.long	396166
.L1121:
	.long	396160
.L1122:
	.long	396200
.L1123:
	.long	396230
.L1124:
	.long	396284
.L1125:
	.long	396268
.L1126:
	.long	396292
.L1127:
	.long	396316
.L251:
	mov.l	.L1129,r13
	cmp/eq	r13,r4
	bf.s	.L2574
	cmp/hi	r13,r4
	mov.w	.L2761,r7
	braf	r7
	mov	#58,r7
.L2761:
	.word .L2669-.L2761
.L2574:
	bt	.L265
	mov.l	.L1130,r0
	cmp/eq	r0,r4
	bf.s	.L2573
	cmp/hi	r0,r4
	mov.w	.L2762,r7
	braf	r7
	mov	#86,r7
.L2762:
	.word .L2670-.L2762
.L2573:
	bt	.L267
	mov.l	.L1131,r5
	cmp/eq	r5,r4
	bf	.L2132
	mov.w	.L2763,r7
	braf	r7
	mov	#106,r7
.L2763:
	.word .L2671-.L2763
.L2132:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2764,r13
	braf	r13
	mov.l	@r15+,r13
.L2764:
	.word .L2638-.L2764
.L267:
	mov.l	.L1132,r6
	cmp/eq	r6,r4
	bf	.L2571
	mov.w	.L2765,r7
	braf	r7
	mov	#12,r7
.L2765:
	.word .L2672-.L2765
.L2571:
	mov.l	.L1134,r7
	cmp/eq	r7,r4
	bf	.L2132
	mov.l	.L1134,r7
	mov.w	.L2766,r4
	braf	r4
	nop
.L2766:
	.word .L270-.L2766
.L265:
	mov.l	.L1135,r13
	cmp/eq	r13,r4
	bf.s	.L2294
	cmp/hi	r13,r4
	mov.w	.L2767,r7
	braf	r7
	mov	#36,r7
.L2767:
	.word .L2673-.L2767
.L2294:
	bt	.L272
	mov.l	.L1136,r0
	cmp/eq	r0,r4
	bf	.L2569
	mov.w	.L2768,r4
	braf	r4
	mov.l	@(60,r10),r4
.L2768:
	.word .L2674-.L2768
.L2569:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2769,r13
	braf	r13
	mov.l	@r15+,r13
.L2769:
	.word .L2638-.L2769
.L272:
	mov.l	.L1137,r5
	cmp/eq	r5,r4
	bf	.L2363
	mov.w	.L2770,r7
	braf	r7
	mov	#24,r7
.L2770:
	.word .L2675-.L2770
.L2363:
	mov.l	.L1138,r6
	cmp/eq	r6,r4
	bf	.L2568
	mov.w	.L2771,r4
	braf	r4
	mov.l	@(60,r10),r4
.L2771:
	.word .L2676-.L2771
.L2568:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2772,r13
	braf	r13
	mov.l	@r15+,r13
.L2772:
	.word .L2638-.L2772
.L983:
	cmp/gt	r7,r9
	bf	.L2567
	bra	.L952
	mov	#124,r0
.L2567:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2773,r13
	braf	r13
	mov.l	@r15+,r13
.L2773:
	.word .L2638-.L2773
.L176:
	cmp/gt	r7,r9
	bf	.L2566
	bra	.L953
	mov	#-16,r7
.L2566:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2774,r13
	braf	r13
	mov.l	@r15+,r13
.L2774:
	.word .L2638-.L2774
.L181:
	cmp/pl	r9
	mov.w	.L1147,r1
	mov.l	.L1140,r7
	bf	.L2178
	mov.w	.L2775,r2
	braf	r2
	mov	#52,r2
.L2775:
	.word .L2677-.L2775
.L2178:
	mov.w	.L2776,r0
	braf	r0
	mov	r1,r0
.L2776:
	.word .L2678-.L2776
.L212:
	cmp/pl	r9
	bt	.L2565
	mov.w	.L2777,r1
	braf	r1
	nop
.L2777:
	.word .L629-.L2777
.L2565:
	mov.w	.L1147,r1
	mov.l	.L1142,r7
	mov.w	.L2778,r2
	braf	r2
	mov	#1,r3
.L2778:
	.word .L215-.L2778
.L219:
	cmp/pl	r9
	bt	.L2564
	mov.w	.L2779,r1
	braf	r1
	nop
.L2779:
	.word .L630-.L2779
.L2564:
	mov.w	.L1147,r1
	mov.l	.L1144,r7
	mov.w	.L2780,r2
	braf	r2
	mov	#1,r3
.L2780:
	.word .L217-.L2780
.L167:
	cmp/pl	r9
	bt	.L2563
	mov.w	.L2781,r1
	braf	r1
	nop
.L2781:
	.word .L631-.L2781
.L2563:
	mov.w	.L1147,r1
	mov.l	.L1146,r7
	mov.w	.L2782,r2
	braf	r2
	mov	#1,r3
.L2782:
	.word .L230-.L2782
.L232:
	cmp/pl	r9
	bt.s	.L2562
	mov	r4,r2
	mov.w	.L2783,r1
	braf	r1
	nop
.L2783:
	.word .L632-.L2783
.L2562:
	mov.w	.L1147,r1
	mov.l	.L1148,r4
	mov.w	.L2784,r5
	braf	r5
	mov	#1,r3
.L2784:
	.word .L226-.L2784
.L186:
	cmp/gt	r7,r9
	bf	.L2148
	bra	.L954
	mov.l	@(40,r15),r1
.L2148:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2785,r13
	braf	r13
	mov.l	@r15+,r13
.L2785:
	.word .L2638-.L2785
.L202:
	mov.w	.L1151,r13
	add	r15,r13
	mov.l	@(0,r13),r13
	mov.l	@(28,r10),r0
	tst	r13,r13
	mov.w	@r7,r3
	extu.w	r0,r2
	bt.s	.L281
	extu.w	r3,r3
	extu.b	r2,r1
	mov.w	.L1150,r2
	and	r2,r3
	bra	.L282
	or	r3,r1
.L281:
	extu.b	r2,r1
	extu.b	r3,r3
	swap.b	r1,r1
	or	r3,r1
.L282:
	mov.w	.L1151,r3
	tst	#255,r0
	movt	r2
	add	r15,r3
	mov.l	@(52,r3),r3
	tst	#128,r0
	add	#-12,r9
	mov.w	r1,@r3
	mov	#-16,r3
	mov	#-1,r1
	and	r8,r3
	negc	r1,r8
	shll2	r8
	add	r8,r8
	shll2	r2
	or	r3,r8
	cmp/pl	r9
	bt.s	.L2560
	or	r2,r8
	mov.w	.L2786,r1
	braf	r1
	nop
.L2786:
	.word .L634-.L2786
.L2560:
	mov	r4,r2
	mov.w	.L1152,r1
	mov.l	.L1153,r4
	bra	.L200
	mov	#1,r3
.L196:
	mov.l	.L1160,r1
	mov.w	r0,@(22,r1)
	mov	#-16,r1
	and	r1,r8
	mov.l	.L1155,r7
	mov.w	.L1159,r1
	mov.w	.L2787,r0
	braf	r0
	add	#-8,r9
.L2787:
	.word .L278-.L2787
.L231:
	mov.l	.L1160,r1
	mov.w	r0,@(22,r1)
	mov	#-16,r1
	and	r1,r8
	mov.l	.L1158,r7
	mov.w	.L1159,r1
	mov.w	.L2788,r0
	braf	r0
	add	#-8,r9
.L2788:
	.word .L278-.L2788
.L214:
	cmp/gt	r7,r9
	bf.s	.L2148
	mov.l	@(8,r15),r0
	mov.l	.L1160,r1
	mov	#14,r2
	add	#-8,r9
	mov.l	r2,@r1
	mov	#-16,r2
	mov.l	r0,@(32,r1)
	mov.w	.L1161,r1
	mov.l	.L1162,r4
	mov.l	.L1163,r7
	mov.w	.L2789,r0
	braf	r0
	and	r2,r8
.L2789:
	.word .L278-.L2789
	.align 1
.L1147:
	.short	20081
.L1151:
	.short	188
.L1150:
	.short	-256
.L1152:
	.short	6983
.L1159:
	.short	14908
.L1161:
	.short	8269
.L1164:
	.align 2
.L1129:
	.long	396642
.L1130:
	.long	396550
.L1131:
	.long	396520
.L1132:
	.long	396584
.L1134:
	.long	396590
.L1135:
	.long	396662
.L1136:
	.long	396660
.L1137:
	.long	396678
.L1138:
	.long	396688
.L1140:
	.long	394546
.L1142:
	.long	395440
.L1144:
	.long	395468
.L1146:
	.long	395496
.L1148:
	.long	395530
.L1153:
	.long	394758
.L1160:
	.long	_cpu
.L1155:
	.long	395424
.L1158:
	.long	395518
.L1162:
	.long	395432
.L1163:
	.long	395434
.L210:
	cmp/gt	r7,r9
	bf.s	.L2149
	mov.l	@(8,r15),r0
	mov.l	.L1169,r1
	mov	#15,r2
	add	#-8,r9
	mov.l	r2,@r1
	mov	#-16,r2
	mov.l	r0,@(32,r1)
	mov.w	.L1170,r1
	mov.l	.L1167,r4
	mov.l	.L1168,r7
	mov.w	.L2790,r0
	braf	r0
	and	r2,r8
.L2790:
	.word .L278-.L2790
.L221:
	cmp/gt	r7,r9
	bf.s	.L2149
	mov.l	@(8,r15),r0
	mov.l	.L1169,r1
	mov	#16,r2
	add	#-8,r9
	mov.l	r2,@r1
	mov	#-16,r2
	mov.l	r0,@(32,r1)
	mov.w	.L1170,r1
	mov.l	.L1171,r4
	mov.l	.L1172,r7
	mov.w	.L2791,r0
	braf	r0
	and	r2,r8
.L2791:
	.word .L278-.L2791
.L236:
	cmp/gt	r7,r9
	bf	.L2559
	bra	.L958
	mov.l	@(24,r15),r5
.L2559:
.L2149:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2792,r13
	braf	r13
	mov.l	@r15+,r13
.L2792:
	.word .L2638-.L2792
.L243:
	cmp/gt	r7,r9
	bf	.L2558
	mov.w	.L2793,r5
	braf	r5
	mov.l	@(24,r15),r5
.L2793:
	.word .L959-.L2793
.L2558:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2794,r13
	braf	r13
	mov.l	@r15+,r13
.L2794:
	.word .L2638-.L2794
.L248:
	mov.w	.L1173,r5
	cmp/gt	r5,r9
	bf	.L2557
	mov.w	.L2795,r5
	braf	r5
	mov.l	@(24,r15),r5
.L2795:
	.word .L960-.L2795
.L2557:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2796,r13
	braf	r13
	mov.l	@r15+,r13
.L2796:
	.word .L2638-.L2796
.L257:
	cmp/gt	r7,r9
	bf	.L2556
	mov.w	.L2797,r6
	braf	r6
	mov.l	@(24,r15),r6
.L2797:
	.word .L961-.L2797
.L2556:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2798,r13
	braf	r13
	mov.l	@r15+,r13
.L2798:
	.word .L2638-.L2798
.L250:
	cmp/gt	r7,r9
	bf	.L2155
	mov.w	.L2799,r2
	braf	r2
	mov.l	@(24,r15),r2
.L2799:
	.word .L962-.L2799
.L2155:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2800,r13
	braf	r13
	mov.l	@r15+,r13
.L2800:
	.word .L2638-.L2800
	.align 1
.L1170:
	.short	8269
.L1173:
	.short	148
.L1174:
	.align 2
.L1169:
	.long	_cpu
.L1167:
	.long	395460
.L1168:
	.long	395462
.L1171:
	.long	395488
.L1172:
	.long	395490
.L952:
	mov.l	@(r0,r15),r6
	mov.w	@r6,r5
	mov.w	@(2,r6),r0
	shll16	r5
	extu.w	r0,r7
	mov	r5,r0
	or	r7,r0
	tst	#1,r0
	mov	#1,r7
	bf.s	.L2155
	and	r0,r7
	mov.l	.L1175,r5
	mov.w	.L1176,r6
	add	r5,r0
	cmp/hi	r6,r0
	bt.s	.L2155
	mov	#76,r0
	mov.l	@(r0,r15),r13
	mov	#112,r0
	mov.l	@(r0,r15),r0
	mov	#-16,r6
	mov.w	@r13,r1
	and	r6,r8
	mov.w	@r0,r2
	shll16	r1
	mov.l	.L1177,r0
	extu.w	r2,r2
	or	r2,r1
	mov.w	.L1203,r4
	add	r1,r0
	shlr	r0
	mov.w	@r11,r2
	add	r4,r0
	add	r0,r0
	mov.w	r2,@(r0,r12)
	extu.w	r2,r5
	mov.l	.L1179,r0
	tst	r5,r5
	mov.l	r1,@(44,r10)
	add	r1,r0
	mov.l	@(16,r15),r13
	movt	r3
	mov.w	.L1203,r1
	shlr	r0
	mov.w	@r13,r4
	add	r1,r0
	add	r0,r0
	extu.w	r4,r2
	mov.w	r4,@(r0,r12)
	mov	#-1,r0
	mov.w	.L1193,r4
	shll2	r3
	tst	r4,r5
	negc	r0,r0
	shll2	r0
	add	r0,r0
	or	r0,r8
	or	r8,r3
	tst	r2,r2
	bf.s	.L293
	and	r3,r6
	mov	#4,r7
.L293:
	swap.b	r2,r0
	tst	#128,r0
	mov	#-1,r8
	negc	r8,r8
	shll2	r8
	add	r8,r8
	add	#-56,r9
	or	r6,r8
	cmp/pl	r9
	bt.s	.L2554
	or	r7,r8
	mov.w	.L2801,r1
	braf	r1
	nop
.L2801:
	.word .L637-.L2801
.L2554:
	mov.w	.L1182,r1
	mov	#1,r3
	mov.l	.L1183,r2
.L175:
	mov.l	@(60,r10),r4
.L2637:
	mov	r4,r7
	add	#-4,r7
	mov	r7,r0
	tst	#1,r0
	bt	.L2553
	mov.w	.L2802,r4
	braf	r4
	nop
.L2802:
	.word .L638-.L2802
.L2553:
	mov.l	.L1201,r6
	mov.w	.L1202,r13
	add	r4,r6
	cmp/hi	r13,r6
	bf	.L2552
	mov.w	.L2803,r4
	braf	r4
	nop
.L2803:
	.word .L639-.L2803
.L2552:
	mov.w	.L1203,r0
	shlr	r6
	mov	#6,r1
	add	r0,r6
	add	r6,r6
	mov	r6,r0
	mov.w	r1,@(r0,r12)
	mov.w	.L1187,r3
	mov.l	.L1205,r0
	add	#-18,r9
	mov.w	.L1203,r2
	add	r4,r0
	shlr	r0
	add	r2,r0
	add	r0,r0
	mov.w	r3,@(r0,r12)
	cmp/pl	r9
	bt.s	.L2551
	mov.l	r7,@(60,r10)
	mov.w	.L2804,r1
	braf	r1
	nop
.L2804:
	.word .L640-.L2804
.L2551:
	mov.w	.L1207,r1
	mov.l	.L1191,r2
	mov.w	.L2805,r7
	braf	r7
	mov	#1,r3
.L2805:
	.word .L203-.L2805
.L953:
	mov.w	.L1192,r0
	mov.w	.L1193,r4
	and	r8,r7
	mov.l	@(r0,r15),r1
	mov.w	.L1203,r0
	add	r1,r0
	mov.l	.L1204,r1
	add	r0,r0
	mov.w	@(r0,r1),r2
	mov	#-1,r1
	extu.w	r2,r2
	tst	r2,r2
	movt	r3
	tst	r4,r2
	negc	r1,r8
	shll2	r8
	add	r8,r8
	shll2	r3
	or	r7,r8
	tst	r2,r2
	bf.s	.L2550
	or	r3,r8
	bra	.L648
	mov	#26,r1
.L2550:
	mov.l	.L1208,r7
	mov	#24,r1
	sub	r1,r9
.L2679:
	cmp/pl	r9
	bt	.L2549
	mov.w	.L2806,r1
	braf	r1
	nop
.L2806:
	.word .L649-.L2806
.L2549:
	mov.l	.L1208,r1
	cmp/eq	r1,r7
	bt	.L2548
	bra	.L984
	nop
.L2548:
	mov.w	.L1198,r1
	mov	#1,r3
	mov.l	.L1199,r2
.L173:
	mov.l	.L1200,r6
	mov.l	@(60,r6),r7
	mov	r7,r5
	add	#-4,r5
	mov	r5,r0
	tst	#1,r0
	bt	.L2547
	mov.w	.L2807,r4
	braf	r4
	nop
.L2807:
	.word .L641-.L2807
.L2547:
	mov.l	.L1201,r0
	mov.w	.L1202,r4
	add	r7,r0
	cmp/hi	r4,r0
	bf	.L2546
	mov.w	.L2808,r4
	braf	r4
	nop
.L2808:
	.word .L642-.L2808
.L2546:
	mov.w	.L1203,r10
	shlr	r0
	mov.l	.L1204,r1
	add	r10,r0
	add	r0,r0
	mov	#6,r2
	mov.w	r2,@(r0,r1)
	add	#-18,r9
	mov.l	.L1205,r0
	mov.w	.L1206,r2
	add	r7,r0
	shlr	r0
	add	r10,r0
	add	r0,r0
	mov.w	r2,@(r0,r1)
	mov.w	.L1207,r1
	mov.l	.L1208,r4
	mov.l	.L1209,r7
	mov.w	.L2809,r0
	braf	r0
	mov.l	r5,@(60,r6)
.L2809:
	.word .L278-.L2809
	.align 1
.L1176:
	.short	16376
.L1203:
	.short	16400
.L1193:
	.short	-32768
.L1182:
	.short	14189
.L1202:
	.short	16380
.L1187:
	.short	1316
.L1207:
	.short	20154
.L1192:
	.short	144
.L1198:
	.short	26374
.L1206:
	.short	1328
.L1210:
	.align 2
.L1175:
	.long	-1654784
.L1177:
	.long	-1654780
.L1179:
	.long	-1654778
.L1183:
	.long	394522
.L1201:
	.long	-1654788
.L1205:
	.long	-1654786
.L1191:
	.long	394528
.L1204:
	.long	_board
.L1208:
	.long	394540
.L1199:
	.long	394538
.L1200:
	.long	_cpu
.L1209:
	.long	395044
.L171:
	cmp/gt	r7,r9
	bt	.L607
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2810,r13
	braf	r13
	mov.l	@r15+,r13
.L2810:
	.word .L2638-.L2810
.L607:
	mov.l	.L1226,r6
	mov	#1,r12
	mov.l	@(44,r6),r7
	mov	r7,r0
	tst	#1,r0
	bt.s	.L2545
	and	r7,r12
	mov.w	.L2811,r4
	braf	r4
	nop
.L2811:
	.word .L667-.L2811
.L2545:
	mov.l	.L1212,r4
	mov.w	.L1228,r5
	add	r7,r4
	cmp/hi	r5,r4
	bf.s	.L2544
	mov	#80,r0
	mov.w	.L2812,r4
	braf	r4
	nop
.L2812:
	.word .L668-.L2812
.L2544:
	mov.l	@(r0,r15),r13
	mov.w	.L1229,r1
	mov.l	.L1230,r5
	add	r13,r1
	add	r1,r1
	mov	r1,r0
	mov	r4,r1
	mov.w	.L1229,r4
	shlr	r1
	mov.w	@(r0,r5),r3
	add	r4,r1
	add	r1,r1
	mov	r1,r0
	mov.w	r3,@(r0,r5)
	mov	#84,r0
	mov.l	@(r0,r15),r13
	extu.w	r3,r2
	mov.w	.L1229,r1
	tst	r2,r2
	movt	r4
	add	r13,r1
	add	r1,r1
	mov	r1,r0
	mov.l	.L1218,r1
	mov	#-16,r3
	mov.w	@(r0,r5),r11
	add	r7,r1
	mov.w	.L1229,r0
	shlr	r1
	and	r3,r8
	add	r0,r1
	add	r1,r1
	mov	r1,r0
	mov.w	.L1223,r1
	shll2	r4
	mov.w	r11,@(r0,r5)
	tst	r1,r2
	mov	#-1,r2
	negc	r2,r1
	shll2	r1
	mov.w	.L1221,r0
	add	r1,r1
	or	r8,r1
	or	r4,r1
	mov	r1,r8
	mov.l	r7,@(36,r6)
	extu.w	r11,r10
	mov.l	@(r0,r15),r7
	tst	r10,r10
	mov.w	.L1229,r1
	movt	r4
	mov	#-1,r2
	add	r7,r1
	add	r1,r1
	mov	r1,r0
	mov.w	@(r0,r5),r1
	and	r3,r8
	extu.w	r1,r7
	mov	r1,r0
	mov.w	.L1223,r1
	shll2	r4
	mov.w	r0,@(6,r6)
	tst	r1,r10
	negc	r2,r1
	shll2	r1
	add	r1,r1
	or	r8,r1
	or	r4,r1
	tst	r7,r7
	bf.s	.L324
	and	r3,r1
	mov	#4,r12
.L324:
	swap.b	r7,r0
	tst	#128,r0
	mov	#-1,r8
	negc	r8,r8
	shll2	r8
	add	r8,r8
	add	#-52,r9
	or	r1,r8
	cmp/pl	r9
	bt.s	.L2543
	or	r12,r8
	mov.w	.L2813,r1
	braf	r1
	nop
.L2813:
	.word .L672-.L2813
.L2543:
	mov.w	.L1224,r1
	mov	#1,r3
	mov.l	.L1225,r2
.L188:
	mov.l	.L1226,r6
	mov.l	@(60,r6),r7
	mov	r7,r5
	add	#-4,r5
	mov	r5,r0
	tst	#1,r0
	bt	.L2542
	mov.w	.L2814,r4
	braf	r4
	nop
.L2814:
	.word .L643-.L2814
.L2542:
	mov.l	.L1227,r0
	mov.w	.L1228,r4
	add	r7,r0
	cmp/hi	r4,r0
	bf	.L2541
	mov.w	.L2815,r4
	braf	r4
	nop
.L2815:
	.word .L644-.L2815
.L2541:
	mov.w	.L1229,r10
	shlr	r0
	mov.l	.L1230,r1
	add	r10,r0
	add	r0,r0
	mov	#6,r2
	mov.w	r2,@(r0,r1)
	add	#-18,r9
	mov.l	.L1231,r0
	mov.w	.L1232,r2
	add	r7,r0
	shlr	r0
	add	r10,r0
	add	r0,r0
	mov.w	r2,@(r0,r1)
	mov.w	.L1233,r1
	mov.l	.L1234,r4
	mov.l	.L1235,r7
	mov.w	.L2816,r0
	braf	r0
	mov.l	r5,@(60,r6)
.L2816:
	.word .L278-.L2816
	.align 1
.L1228:
	.short	16380
.L1229:
	.short	16400
.L1223:
	.short	-32768
.L1221:
	.short	148
.L1224:
	.short	12845
.L1232:
	.short	1418
.L1233:
	.short	20154
.L1236:
	.align 2
.L1226:
	.long	_cpu
.L1212:
	.long	-1654784
.L1230:
	.long	_board
.L1218:
	.long	-1654782
.L1225:
	.long	394626
.L1227:
	.long	-1654788
.L1231:
	.long	-1654786
.L1234:
	.long	394630
.L1235:
	.long	397742
.L222:
	cmp/gt	r7,r9
	bf	.L2173
.L612:
	mov.l	.L1257,r1
	mov	#39,r0
	mov.l	.L1238,r2
	mov	#127,r7
	mov.w	r0,@(22,r1)
	mov	#-16,r3
	mov.w	@(10,r2),r0
	and	r0,r7
	mov	r0,r2
	mov	r7,r0
	mov.w	r0,@(2,r1)
	mov	r2,r0
	tst	#127,r0
	bf.s	.L505
	and	r3,r8
	mov	#4,r3
	mov	#68,r0
	mov.l	r3,@(r0,r15)
.L505:
	mov	#68,r0
	mov.l	@(r0,r15),r4
	tst	r7,r7
	bf.s	.L2540
	or	r4,r8
	mov.w	.L2817,r0
	braf	r0
	mov	#41,r0
.L2817:
	.word .L506-.L2817
.L2540:
	add	#-38,r9
	cmp/pl	r9
	bt.s	.L2539
	mov	#1,r3
	mov.w	.L2818,r1
	braf	r1
	nop
.L2818:
	.word .L837-.L2818
.L2539:
	mov.w	.L1239,r1
	mov.l	.L1240,r2
.L256:
	mov.l	.L1257,r6
	mov.l	@(60,r6),r7
	mov	r7,r5
	add	#-4,r5
	mov	r5,r0
	tst	#1,r0
	bt	.L2538
	mov.w	.L2819,r4
	braf	r4
	nop
.L2819:
	.word .L645-.L2819
.L2538:
	mov.l	.L1242,r0
	mov.w	.L1243,r4
	add	r7,r0
	cmp/hi	r4,r0
	bf	.L2537
	mov.w	.L2820,r4
	braf	r4
	nop
.L2820:
	.word .L646-.L2820
.L2537:
	mov.w	.L1266,r10
	shlr	r0
	mov.l	.L1267,r1
	add	r10,r0
	add	r0,r0
	mov	#6,r2
	mov.w	r2,@(r0,r1)
	add	#-20,r9
	mov.l	.L1246,r0
	mov.w	.L1247,r2
	add	r7,r0
	shlr	r0
	add	r10,r0
	add	r0,r0
	mov.w	r2,@(r0,r1)
	mov.w	.L1248,r1
	mov.l	.L1249,r4
	mov.w	.L1250,r7
	mov.w	.L2821,r0
	braf	r0
	mov.l	r5,@(60,r6)
.L2821:
	.word .L278-.L2821
.L648:
	mov.l	.L1251,r7
	bra	.L2679
	sub	r1,r9
.L984:
	mov.w	.L1252,r1
	mov.l	.L1253,r4
	mov.w	.L2822,r2
	braf	r2
	mov	#52,r2
.L2822:
	.word .L279-.L2822
.L179:
	cmp/gt	r7,r9
	bt.s	.L610
	mov.l	@(8,r15),r0
.L2173:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2823,r13
	braf	r13
	mov.l	@r15+,r13
.L2823:
	.word .L2638-.L2823
.L610:
.L2692:
	mov	#1,r6
	mov.l	.L1254,r1
	mov.w	.L1266,r2
	add	r0,r1
	shlr	r1
	add	r2,r1
	mov.l	.L1267,r3
	mov	r1,r0
	add	r0,r0
	mov.w	@(r0,r3),r2
	mov.l	@(8,r15),r0
	extu.w	r2,r2
	mov	r2,r7
	add	#17,r0
	tst	#1,r0
	and	r0,r6
	bt.s	.L297
	shlr8	r7
	extu.b	r2,r7
.L297:
	mov.l	.L1257,r5
	mov	#1,r4
	mov.l	@(28,r5),r0
	mov.l	.L1258,r5
	jsr	@r5
	and	#7,r0
	tst	r7,r0
	mov	#-5,r5
	and	r5,r8
	movt	r5
	shll2	r5
	or	r7,r0
	tst	r6,r6
	or	r5,r8
	bt.s	.L299
	extu.w	r0,r0
	mov.w	.L1259,r7
	and	r7,r2
	bra	.L300
	or	r0,r2
.L299:
	extu.b	r0,r0
	extu.b	r2,r7
	swap.b	r0,r2
	or	r7,r2
.L300:
	mov	r1,r0
	add	r0,r0
	mov.w	r2,@(r0,r3)
	mov	#-1,r2
	mov.w	.L1260,r0
	mov.l	@(r0,r15),r5
	mov.w	.L1266,r0
	add	r5,r0
	add	r0,r0
	mov.w	@(r0,r3),r0
	mov	#-16,r5
	extu.w	r0,r6
	mov	r6,r7
	add	#-36,r7
	mov	r7,r1
	xor	r6,r1
	mov	r6,r0
	and	r6,r1
	cmp/eq	#36,r0
	swap.b	r1,r0
	movt	r3
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r1
	swap.b	r7,r0
	tst	#128,r0
	negc	r2,r2
	mov	#35,r7
	cmp/hs	r6,r7
	shll2	r2
	and	r5,r8
	add	r2,r2
	movt	r5
	add	r1,r1
	or	r5,r2
	or	r2,r1
	mov	r6,r0
	shll2	r3
	or	r1,r8
	cmp/eq	#36,r0
	bf.s	.L302
	or	r3,r8
	mov.w	.L1262,r1
	mov.l	.L1263,r2
	mov.l	.L1268,r4
	mov.w	.L2824,r3
	braf	r3
	add	#-42,r9
.L2824:
	.word .L303-.L2824
.L302:
	mov.l	@(8,r15),r2
	mov.l	.L1265,r0
	mov.w	.L1266,r3
	add	r2,r0
	shlr	r0
	mov.l	.L1267,r1
	add	r3,r0
	add	r0,r0
	mov.w	@(r0,r1),r1
	mov	r2,r0
	extu.w	r1,r1
	tst	#1,r0
	mov	r1,r0
	bf.s	.L305
	shlr8	r0
	extu.b	r1,r0
.L305:
	mov	#-16,r2
	tst	r0,r0
	bf.s	.L306
	and	r8,r2
	mov	#64,r1
	mov	#4,r3
	add	r15,r1
	mov.l	r3,@(4,r1)
.L306:
	tst	#128,r0
	mov	#-1,r1
	mov	#64,r4
	negc	r1,r8
	add	r15,r4
	shll2	r8
	mov.l	@(4,r4),r4
	add	r8,r8
	or	r2,r8
	tst	r0,r0
	bf.s	.L654
	or	r4,r8
	mov.l	.L1268,r7
	bra	.L307
	mov	#62,r1
	.align 1
.L1239:
	.short	26116
.L1243:
	.short	16380
.L1266:
	.short	16400
.L1247:
	.short	2950
.L1248:
	.short	20153
.L1250:
	.short	272
.L1252:
	.short	26374
.L1259:
	.short	-256
.L1260:
	.short	128
.L1262:
	.short	26396
.L1269:
	.align 2
.L1257:
	.long	_cpu
.L1238:
	.long	_board+40510
.L1240:
	.long	396154
.L1242:
	.long	-1654788
.L1267:
	.long	_board
.L1246:
	.long	-1654786
.L1249:
	.long	396160
.L1251:
	.long	394546
.L1253:
	.long	394538
.L1254:
	.long	-1654767
.L1258:
	.long	___ashlsi3_r0
.L1263:
	.long	394556
.L1268:
	.long	394586
.L1265:
	.long	-1654747
.L654:
	mov.l	.L1271,r7
	mov	#60,r1
.L307:
	sub	r1,r9
	cmp/pl	r9
	bt	.L2536
	mov.w	.L2825,r1
	braf	r1
	nop
.L2825:
	.word .L930-.L2825
.L2536:
	mov.l	.L1271,r1
	cmp/eq	r1,r7
	bf	.L2535
	mov.w	.L2826,r1
	braf	r1
	mov	#72,r1
.L2826:
	.word .L308-.L2826
.L2535:
	mov.w	.L1272,r1
	mov.l	.L1273,r2
	mov.w	.L2827,r3
	braf	r3
	mov	r7,r4
.L2827:
	.word .L303-.L2827
.L182:
	cmp/gt	r7,r9
	bt	.L609
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2828,r13
	braf	r13
	mov.l	@r15+,r13
.L2828:
	.word .L2638-.L2828
.L609:
	mov.l	.L1274,r5
	mov	#1,r7
	mov.l	@(44,r5),r13
	mov	r13,r0
	tst	#1,r0
	bt.s	.L2534
	and	r13,r7
	mov.w	.L2829,r4
	braf	r4
	nop
.L2829:
	.word .L656-.L2829
.L2534:
	mov.l	.L1275,r4
	mov.w	.L1276,r6
	add	r13,r4
	cmp/hi	r6,r4
	bf	.L2533
	mov.w	.L2830,r4
	braf	r4
	nop
.L2830:
	.word .L657-.L2830
.L2533:
	mov.w	.L1277,r0
	mov.w	.L1287,r2
	mov.l	@(r0,r15),r12
	mov.l	.L1279,r1
	add	r12,r2
	add	r2,r2
	mov	r2,r0
	mov.w	@(r0,r1),r3
	mov	#80,r0
	mov.l	@(r0,r15),r6
	extu.w	r3,r10
	mov.w	.L1287,r2
	tst	r10,r10
	add	r6,r2
	add	r2,r2
	mov	r2,r0
	mov.w	r3,@(r0,r1)
	movt	r3
	mov.w	.L1281,r0
	mov	#-16,r2
	mov.w	.L1287,r6
	and	r2,r8
	mov.l	@(r0,r15),r12
	shll2	r3
	add	r12,r6
	add	r6,r6
	mov	r6,r0
	mov.w	@(r0,r1),r11
	mov	#84,r0
	mov.l	@(r0,r15),r0
	extu.w	r11,r4
	mov.w	.L1287,r6
	mov.w	.L1287,r12
	add	r0,r6
	add	r6,r6
	mov	r6,r0
	mov.w	.L1289,r6
	mov.w	r11,@(r0,r1)
	tst	r6,r10
	mov	#-1,r6
	negc	r6,r6
	shll2	r6
	add	r6,r6
	or	r6,r8
	mov.l	@(28,r5),r6
	tst	r4,r4
	mov.l	.L1286,r5
	movt	r10
	mov.w	.L1287,r0
	add	r13,r5
	shlr	r5
	add	r0,r5
	or	r8,r3
	add	r5,r5
	mov	r6,r8
	mov	r5,r0
	shlr16	r8
	mov.w	r8,@(r0,r1)
	mov	#-1,r8
	mov.l	.L1288,r0
	and	r2,r3
	shll2	r10
	add	r13,r0
	mov.w	.L1289,r13
	shlr	r0
	mov	r6,r5
	tst	r13,r4
	negc	r8,r8
	shll2	r8
	add	r8,r8
	or	r8,r3
	tst	r6,r6
	or	r3,r10
	movt	r3
	shll	r5
	movt	r8
	shll2	r8
	and	r10,r2
	add	r8,r8
	shll2	r3
	or	r2,r8
	or	r3,r8
	mov.l	@(8,r15),r2
	add	r12,r0
	mov.l	.L1290,r3
	add	r0,r0
	mov.w	r6,@(r0,r1)
	add	r2,r3
	shlr	r3
	add	r12,r3
	mov	r3,r0
	add	r0,r0
	mov.w	@(r0,r1),r5
	mov	r2,r0
	add	#17,r0
	extu.w	r5,r5
	mov	#1,r10
	mov	r5,r11
	tst	#1,r0
	and	r0,r10
	bt.s	.L313
	shlr8	r11
	extu.b	r5,r11
.L313:
	mov	r6,r0
	mov.l	.L1291,r6
	and	#7,r0
	jsr	@r6
	mov	#1,r4
	mov	#-5,r2
	tst	r11,r0
	bf.s	.L314
	and	r2,r8
	mov	#4,r7
.L314:
	not	r0,r0
	tst	r10,r10
	or	r7,r8
	bt.s	.L315
	and	r11,r0
	mov.w	.L1292,r6
	and	r6,r5
	bra	.L316
	or	r0,r5
.L315:
	extu.b	r5,r5
	shll8	r0
	or	r0,r5
.L316:
	add	r3,r3
	mov	r3,r0
	add	#-82,r9
	mov.w	r5,@(r0,r1)
	cmp/pl	r9
	mov.w	.L1293,r1
	bt	.L2532
	mov.w	.L2831,r4
	braf	r4
	nop
.L2831:
	.word .L661-.L2831
.L2532:
	mov.l	.L1294,r2
	mov.w	.L2832,r3
	braf	r3
	mov	#40,r3
.L2832:
	.word .L2680-.L2832
	.align 1
.L1272:
	.short	26390
.L1276:
	.short	16376
.L1277:
	.short	140
.L1287:
	.short	16400
.L1281:
	.short	136
.L1289:
	.short	-32768
.L1292:
	.short	-256
.L1293:
	.short	24604
.L1295:
	.align 2
.L1271:
	.long	394564
.L1273:
	.long	394562
.L1274:
	.long	_cpu
.L1275:
	.long	-1654784
.L1279:
	.long	_board
.L1286:
	.long	-1654780
.L1288:
	.long	-1654778
.L1290:
	.long	-1654767
.L1291:
	.long	___ashlsi3_r0
.L1294:
	.long	394584
.L183:
	cmp/gt	r7,r9
	bf	.L2187
.L608:
	mov.l	.L1296,r10
	mov	#1,r6
	mov.l	@(44,r10),r0
	mov.l	r0,@(8,r15)
	tst	#1,r0
	bf.s	.L2187
	and	r0,r6
	mov.l	.L1297,r5
	mov.w	.L1298,r7
	add	r0,r5
	cmp/hi	r7,r5
	bf.s	.L2209
	mov	#80,r0
.L2187:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2833,r13
	braf	r13
	mov.l	@r15+,r13
.L2833:
	.word .L2638-.L2833
.L2209:
	mov.l	@(r0,r15),r0
	mov	#-16,r11
	mov.w	.L1305,r1
	and	r11,r8
	mov.l	.L1300,r13
	add	r0,r1
	add	r1,r1
	mov	r1,r0
	mov.w	@(r0,r13),r4
	mov	#84,r0
	mov.l	@(r0,r15),r3
	extu.w	r4,r4
	mov.w	.L1305,r1
	mov.l	.L1302,r2
	add	r3,r1
	add	r1,r1
	mov	r1,r0
	mov.w	@(r0,r13),r7
	mov	r4,r3
	mov.l	@(8,r15),r0
	extu.w	r7,r7
	mov.w	.L1305,r1
	add	r0,r2
	shlr	r2
	add	r1,r2
	add	r2,r2
	add	r13,r2
	mov.w	@r2,r12
	extu.w	r12,r12
	sub	r12,r3
	mov	r12,r1
	mov	r3,r5
	xor	r4,r5
	xor	r4,r1
	and	r5,r1
	mov.l	r6,@r10
	mov	r3,r0
	cmp/eq	r4,r12
	mov.w	r0,@(2,r10)
	swap.b	r1,r0
	movt	r14
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r1
	swap.b	r3,r0
	tst	#128,r0
	mov	#-1,r5
	negc	r5,r5
	cmp/hi	r4,r12
	shll2	r5
	movt	r4
	add	r5,r5
	add	r1,r1
	or	r4,r5
	or	r1,r5
	mov.l	@(8,r15),r0
	shll2	r14
	mov.l	.L1304,r1
	or	r5,r8
	mov.w	.L1305,r4
	add	r0,r1
	shlr	r1
	add	r4,r1
	add	r1,r1
	add	r13,r1
	mov.w	@r1,r12
	mov	r7,r4
	extu.w	r12,r12
	sub	r12,r4
	extu.w	r4,r13
	or	r14,r8
	mov.l	r6,@(4,r10)
	mov	r13,r0
	mov.w	r0,@(6,r10)
	mov	r8,r0
	shll2	r0
	mov	#-17,r14
	shll2	r0
	and	r14,r8
	and	#16,r0
	or	r8,r0
	and	r11,r0
	mov	r7,r5
	cmp/eq	r12,r7
	mov.l	r0,@(8,r15)
	xor	r12,r5
	swap.b	r4,r0
	xor	r7,r4
	and	r5,r4
	movt	r8
	mov	#-1,r10
	tst	#128,r0
	negc	r10,r10
	swap.b	r4,r0
	tst	#128,r0
	mov	#-1,r5
	negc	r5,r5
	cmp/hi	r7,r12
	shll2	r10
	mov.l	@(8,r15),r0
	movt	r7
	add	r10,r10
	or	r10,r7
	or	r7,r0
	add	r5,r5
	or	r0,r5
	shll2	r8
	or	r5,r8
	mov.w	r3,@r2
	mov	r8,r0
	mov.w	r13,@r1
	extu.w	r3,r4
	mov.w	.L1306,r1
	shll2	r0
	tst	r4,r4
	shll2	r0
	and	r14,r8
	movt	r2
	and	#16,r0
	tst	r1,r4
	mov	#-1,r1
	or	r8,r0
	negc	r1,r8
	shll2	r8
	and	r11,r0
	add	r8,r8
	shll2	r2
	or	r0,r8
	or	r2,r8
	tst	r13,r13
	bf.s	.L321
	and	r8,r11
	mov	#4,r6
.L321:
	or	r10,r11
	add	#-84,r9
	mov	r11,r8
	cmp/pl	r9
	mov.w	.L1307,r1
	bt.s	.L2531
	or	r6,r8
	mov.w	.L2834,r4
	braf	r4
	nop
.L2834:
	.word .L666-.L2834
.L2531:
	mov.l	.L1308,r2
	mov.w	.L2835,r3
	braf	r3
	mov	#40,r3
.L2835:
	.word .L317-.L2835
.L954:
	mov	#-16,r0
	and	r0,r8
	mov.w	@r1,r2
	mov	#-1,r1
	extu.w	r2,r2
	mov	r2,r6
	add	#-36,r6
	mov	r2,r0
	cmp/eq	#36,r0
	mov	r6,r0
	xor	r2,r0
	and	r2,r0
	swap.b	r0,r0
	movt	r7
	tst	#128,r0
	negc	r1,r1
	swap.b	r6,r0
	tst	#128,r0
	mov	#-1,r3
	negc	r3,r3
	mov	#35,r6
	cmp/hs	r2,r6
	shll2	r3
	movt	r0
	add	r3,r3
	or	r0,r3
	add	r1,r1
	or	r3,r1
	mov	r2,r0
	shll2	r7
	or	r1,r8
	cmp/eq	#36,r0
	bt.s	.L674
	or	r7,r8
	mov.l	.L1309,r7
	bra	.L326
	mov	#32,r1
.L674:
	mov.l	.L1311,r7
	mov	#30,r1
.L326:
	sub	r1,r9
	cmp/pl	r9
	bf	.L2189
	mov.l	.L1311,r1
	cmp/eq	r1,r7
	bf	.L2530
.L2189:
	mov.w	.L2836,r1
	braf	r1
	nop
.L2836:
	.word .L676-.L2836
.L2530:
	mov.w	.L1312,r1
	mov.l	.L1313,r2
	bra	.L189
	mov	#1,r3
	.align 1
.L1298:
	.short	16376
.L1305:
	.short	16400
.L1306:
	.short	-32768
.L1307:
	.short	14145
.L1312:
	.short	26368
.L1314:
	.align 2
.L1296:
	.long	_cpu
.L1297:
	.long	-1654784
.L1300:
	.long	_board
.L1302:
	.long	-1654780
.L1304:
	.long	-1654778
.L1308:
	.long	394610
.L1309:
	.long	394646
.L1311:
	.long	394816
.L1313:
	.long	394642
.L620:
	mov.l	.L1315,r7
.L189:
	mov	#48,r6
	cmp/gt	r6,r9
	bt.s	.L2529
	mov	#76,r0
	mov.w	.L2837,r4
	braf	r4
	mov	r7,r4
.L2837:
	.word .L677-.L2837
.L2529:
	mov.l	@(r0,r15),r4
	mov	#112,r0
	mov.l	.L1316,r2
	mov.l	@(r0,r15),r5
	mov.w	@r4,r1
	mov.l	r2,@(32,r10)
	shll16	r1
	mov.w	@r5,r2
	mov.l	.L1317,r7
	extu.w	r2,r2
	or	r2,r1
	mov.l	.L1321,r4
	add	r1,r7
	mov	r7,r2
	xor	r1,r2
	xor	r1,r4
	tst	r7,r7
	and	r2,r4
	mov.l	.L1319,r3
	movt	r0
	shll	r4
	movt	r2
	shll	r7
	mov.l	.L1320,r7
	add	r2,r2
	mov.l	r3,@(36,r10)
	mov	#-16,r3
	and	r8,r3
	movt	r8
	shll2	r8
	cmp/hs	r1,r7
	movt	r7
	add	r8,r8
	mov.l	.L1321,r13
	or	r7,r8
	or	r2,r8
	shll2	r0
	or	r3,r8
	cmp/eq	r13,r1
	bf.s	.L679
	or	r0,r8
	mov.l	.L1322,r7
	bra	.L328
	mov	#56,r1
.L679:
	mov.l	.L1330,r7
	mov	#58,r1
.L328:
	sub	r1,r9
	cmp/pl	r9
	bt	.L2528
	mov.w	.L2838,r1
	braf	r1
	nop
.L2838:
	.word .L680-.L2838
.L2528:
	mov.l	.L1330,r0
	mov.w	.L1325,r1
	cmp/eq	r0,r7
	mov.l	.L1326,r2
	bt.s	.L193
	mov	#1,r3
.L190:
	mov	#48,r6
.L2640:
	cmp/gt	r6,r9
	bt.s	.L2527
	mov	#-16,r0
	mov.w	.L2839,r4
	braf	r4
	mov	r7,r4
.L2839:
	.word .L682-.L2839
.L2527:
	mov.l	@(32,r10),r1
	mov.w	.L1327,r2
	add	#32,r1
	mov.l	@(40,r15),r3
	and	r0,r8
	mov.l	r1,@(32,r10)
	mov.l	@(36,r10),r1
	add	r2,r1
	mov.w	@r3,r2
	mov	#-1,r3
	extu.w	r2,r2
	mov	r2,r6
	add	#-28,r6
	mov	r2,r0
	cmp/eq	#28,r0
	mov	r6,r0
	xor	r2,r0
	and	r2,r0
	swap.b	r0,r0
	movt	r7
	mov.l	r1,@(36,r10)
	tst	#128,r0
	mov	#-1,r1
	swap.b	r6,r0
	negc	r1,r1
	tst	#128,r0
	negc	r3,r3
	mov	#27,r6
	cmp/hs	r2,r6
	shll2	r3
	movt	r0
	add	r3,r3
	or	r0,r3
	add	r1,r1
	or	r3,r1
	mov	r2,r0
	shll2	r7
	or	r1,r8
	cmp/eq	#28,r0
	bt.s	.L684
	or	r7,r8
	mov.l	.L1330,r7
	bra	.L330
	mov	#58,r1
.L684:
	mov.l	.L1332,r7
	mov	#56,r1
.L330:
	sub	r1,r9
	cmp/pl	r9
	bt	.L2526
	mov.w	.L2840,r1
	braf	r1
	nop
.L2840:
	.word .L685-.L2840
.L2526:
	mov.l	.L1330,r1
	cmp/eq	r1,r7
	bt	.L686
.L184:
	mov.l	@(32,r10),r1
.L2639:
	add	#-16,r9
	cmp/pl	r9
	add	#32,r1
	bt.s	.L2525
	mov.l	r1,@(32,r10)
	mov.w	.L2841,r1
	braf	r1
	nop
.L2841:
	.word .L687-.L2841
.L2525:
	mov.l	.L1331,r1
	mov.l	.L1332,r2
	bra	.L193
	mov	#1,r3
.L686:
	mov.w	.L1333,r1
	mov	#1,r3
	mov.l	.L1334,r2
.L193:
	mov	#58,r7
.L2641:
	cmp/gt	r7,r9
	bt	.L2524
	mov.w	.L2842,r4
	braf	r4
	nop
.L2842:
	.word .L688-.L2842
.L2524:
	mov.l	@(44,r10),r0
	tst	#1,r0
	bt	.L2523
	mov.w	.L2843,r4
	braf	r4
	nop
.L2843:
	.word .L689-.L2843
.L2523:
	mov.l	.L1344,r7
	mov.w	.L1336,r5
	add	r0,r7
	cmp/hi	r5,r7
	bf.s	.L2522
	mov	#1,r13
	mov.w	.L2844,r4
	braf	r4
	nop
.L2844:
	.word .L690-.L2844
.L2522:
	mov.l	.L1337,r6
	mov.w	.L1345,r7
	add	r6,r0
	shlr	r0
	add	r7,r0
	add	r0,r0
	mov.w	@(r0,r12),r5
	mov.l	@(32,r10),r7
	exts.w	r5,r14
	add	r7,r14
	mov	r14,r0
	tst	#1,r0
	bt.s	.L2521
	and	r14,r13
	mov.w	.L2845,r4
	braf	r4
	nop
.L2845:
	.word .L691-.L2845
.L2521:
	mov.l	.L1339,r4
	cmp/hi	r4,r14
	bf	.L331
	mov.l	.L1344,r7
	mov.w	.L1341,r0
	add	r14,r7
	cmp/hi	r0,r7
	bf	.L331
	mov.w	.L2846,r4
	braf	r4
	nop
.L2846:
	.word .L692-.L2846
.L331:
	mov.l	.L1346,r1
	mov	r5,r0
	cmp/hi	r1,r14
	bt.s	.L332
	mov.w	r0,@(2,r10)
	mov.l	.L1347,r2
	jsr	@r2
	mov	r14,r4
	bra	.L333
	nop
.L332:
	mov.l	.L1344,r0
	mov.w	.L1345,r4
	add	r14,r0
	shlr	r0
	add	r4,r0
	add	r0,r0
	mov.w	@(r0,r12),r0
	extu.w	r0,r0
.L333:
	mov.l	.L1346,r5
	mov	r14,r4
	add	#2,r4
	mov	r0,r1
	cmp/hi	r5,r4
	bt.s	.L334
	shll16	r1
	mov.l	.L1347,r6
	jsr	@r6
	mov.l	r1,@r15
	bra	.L335
	mov.l	@r15,r1
	.align 1
.L1325:
	.short	26138
.L1327:
	.short	192
.L1333:
	.short	26118
.L1336:
	.short	16370
.L1345:
	.short	16400
.L1341:
	.short	16380
.L1348:
	.align 2
.L1315:
	.long	394646
.L1316:
	.long	396690
.L1317:
	.long	-1655216
.L1321:
	.long	1655216
.L1319:
	.long	1609728
.L1320:
	.long	1655215
.L1322:
	.long	394668
.L1330:
	.long	394694
.L1326:
	.long	394666
.L1332:
	.long	394688
.L1331:
	.long	53756
.L1334:
	.long	394686
.L1344:
	.long	-1654784
.L1337:
	.long	-1654772
.L1339:
	.long	1048572
.L1346:
	.long	1048575
.L1347:
	.long	_fr2.lto_priv.159
.L334:
	mov.l	.L1349,r0
	mov.w	.L1355,r2
	add	r14,r0
	shlr	r0
	add	r2,r0
	add	r0,r0
	mov.w	@(r0,r12),r0
	extu.w	r0,r0
.L335:
	or	r0,r1
	mov.w	.L1351,r0
	mov	r1,r2
	shlr16	r2
	mov.l	@(r0,r15),r3
	mov	#120,r0
	mov.l	@(r0,r15),r4
	tst	r1,r1
	mov.w	r2,@r3
	movt	r2
	mov.w	r1,@r4
	shll	r1
	mov.l	@(44,r10),r1
	mov	#-16,r0
	and	r8,r0
	mov.l	.L1352,r5
	movt	r8
	shll2	r8
	mov	r1,r4
	add	r8,r8
	add	#13,r4
	shll2	r2
	or	r0,r8
	cmp/hi	r5,r4
	bt.s	.L337
	or	r2,r8
	mov.l	.L1353,r6
	jsr	@r6
	nop
	bra	.L2681
	mov	#-5,r1
.L337:
	mov.l	.L1354,r7
	mov.w	.L1355,r0
	add	r7,r1
	shlr	r1
	add	r0,r1
	add	r1,r1
	mov	r1,r0
	mov.w	@(r0,r12),r1
	mov	r4,r0
	extu.w	r1,r1
	tst	#1,r0
	mov	r1,r0
	bt.s	.L338
	shlr8	r0
	extu.b	r1,r0
.L338:
	mov	#-5,r1
.L2681:
	and	r1,r8
	tst	#16,r0
	mov	#16,r1
	bf.s	.L340
	and	r0,r1
	mov	#4,r13
.L340:
	tst	r1,r1
	bt.s	.L694
	or	r13,r8
	mov.l	.L1370,r7
	bra	.L341
	mov	#68,r1
.L694:
	mov.l	.L1361,r7
	mov	#66,r1
.L341:
	sub	r1,r9
	cmp/pl	r9
	bt	.L2519
	mov.w	.L2847,r1
	braf	r1
	nop
.L2847:
	.word .L695-.L2847
.L2519:
	mov.l	.L1370,r1
	cmp/eq	r1,r7
	bt.s	.L194
	mov	#1,r3
	mov.w	.L1359,r1
	mov.l	.L1360,r2
	bra	.L2695
	mov	#16,r6
.L622:
	mov.l	.L1361,r7
.L191:
.L2695:
	cmp/gt	r6,r9
	bt.s	.L2518
	mov	#64,r0
	mov.w	.L2848,r4
	braf	r4
	mov	r7,r4
.L2848:
	.word .L696-.L2848
.L2518:
	mov.l	@(r0,r15),r2
	mov	#108,r0
	mov.l	@(r0,r15),r3
	mov.w	@r2,r1
	tst	r3,r3
	extu.w	r1,r1
	bt.s	.L343
	extu.b	r1,r2
	mov.w	.L1366,r2
	and	r1,r2
.L343:
	mov.w	.L1363,r0
	add	#-26,r9
	mov	#4,r5
	mov.l	@(r0,r15),r4
	mov	#-16,r0
	and	r0,r8
	mov.w	r2,@r4
	cmp/pl	r9
	bt.s	.L2517
	or	r5,r8
	mov.w	.L2849,r1
	braf	r1
	nop
.L2849:
	.word .L697-.L2849
.L2517:
	mov.w	.L1364,r1
	mov.l	.L1365,r2
	bra	.L195
	mov	#1,r3
.L194:
	mov	#64,r0
.L2642:
	mov	#64,r7
	mov.l	@(r0,r15),r6
	add	r15,r7
	mov.l	@(44,r7),r7
	mov.w	@r6,r0
	tst	r7,r7
	bt.s	.L344
	extu.w	r0,r0
	mov.w	.L1366,r13
	and	r13,r0
	bra	.L345
	or	#32,r0
.L344:
	mov.w	.L1367,r1
	extu.b	r0,r0
	or	r1,r0
.L345:
	mov.w	.L1371,r2
	add	#-16,r9
	mov	#-16,r1
	add	r15,r2
	mov.l	@(4,r2),r2
	cmp/pl	r9
	and	r1,r8
	bt.s	.L2516
	mov.w	r0,@r2
	mov.w	.L2850,r1
	braf	r1
	nop
.L2850:
	.word .L698-.L2850
.L2516:
	mov.w	.L1369,r1
	mov	#1,r3
	mov.l	.L1370,r2
.L195:
	mov	#16,r7
.L2643:
	cmp/gt	r7,r9
	bt	.L2515
	mov.w	.L2851,r4
	braf	r4
	nop
.L2851:
	.word .L699-.L2851
.L2515:
	mov.w	.L1371,r0
	mov.l	@(60,r15),r3
	mov.l	@(r0,r15),r4
	mov.w	@r3,r1
	tst	r4,r4
	extu.w	r1,r1
	mov	r1,r0
	bt.s	.L347
	shlr8	r0
	extu.b	r1,r0
.L347:
	tst	r0,r0
	movt	r2
	mov	#-16,r3
	tst	#128,r0
	mov	#-1,r1
	and	r8,r3
	negc	r1,r8
	shll2	r8
	add	r8,r8
	shll2	r2
	or	r3,r8
	mov.l	r0,@r10
	tst	r0,r0
	bt.s	.L701
	or	r2,r8
	mov.l	.L1372,r7
	bra	.L349
	mov	#24,r1
	.align 1
.L1355:
	.short	16400
.L1351:
	.short	244
.L1359:
	.short	26120
.L1366:
	.short	-256
.L1363:
	.short	192
.L1364:
	.short	24582
.L1367:
	.short	8192
.L1371:
	.short	188
.L1369:
	.short	7036
.L1373:
	.align 2
.L1349:
	.long	-1654782
.L1352:
	.long	1048575
.L1353:
	.long	_fr1.lto_priv.158
.L1354:
	.long	-1654771
.L1370:
	.long	394720
.L1361:
	.long	394712
.L1360:
	.long	394710
.L1365:
	.long	394718
.L1372:
	.long	394734
.L701:
	mov.l	.L1389,r7
	mov	#26,r1
.L349:
	sub	r1,r9
	cmp/pl	r9
	bt	.L2514
	mov.w	.L2852,r1
	braf	r1
	nop
.L2852:
	.word .L931-.L2852
.L2514:
	mov.l	.L1375,r5
	cmp/eq	r5,r7
	bf.s	.L2513
	mov	r7,r4
	mov.w	.L2853,r1
	braf	r1
	mov	#8,r1
.L2853:
	.word .L350-.L2853
.L2513:
	mov.w	.L1376,r1
	mov.l	.L1377,r2
	bra	.L200
	mov	#1,r3
.L169:
	cmp/gt	r7,r9
	bf	.L2210
.L611:
	mov.l	.L1378,r1
	mov.l	.L1379,r2
	mov.l	.L1380,r4
	mov.l	r2,@(32,r1)
	mov.l	.L1381,r7
	mov.w	.L1382,r1
	mov.w	.L2854,r0
	braf	r0
	add	#-12,r9
.L2854:
	.word .L278-.L2854
.L200:
	mov.l	@(60,r10),r13
.L2645:
	mov	r13,r0
	tst	#1,r0
	bf	.L2210
	mov.l	.L1383,r6
	mov.w	.L1384,r7
	add	r13,r6
	cmp/hi	r7,r6
	bt	.L2210
	shlr	r6
	mov.l	.L1385,r0
	mov	r6,r7
	add	r7,r7
	add	r0,r7
	mov.w	@(2,r7),r0
	tst	#1,r0
	bf	.L2210
	mov.l	.L1386,r1
	add	#-16,r9
	mov.w	.L1387,r3
	add	r13,r1
	shlr	r1
	add	r3,r1
	add	r1,r1
	mov	r1,r0
	add	r3,r6
	mov.w	@(r0,r12),r7
	add	r6,r6
	mov	r6,r0
	extu.w	r7,r1
	mov.w	@(r0,r12),r7
	add	#4,r13
	shll16	r7
	cmp/pl	r9
	or	r1,r7
	mov.w	.L1388,r1
	bt.s	.L2512
	mov.l	r13,@(60,r10)
	mov.w	.L2855,r4
	braf	r4
	nop
.L2855:
	.word .L703-.L2855
.L2512:
	mov.l	.L1389,r2
	mov	#1,r3
.L2682:
	mov.w	.L2856,r5
	braf	r5
	mov	r7,r4
.L2856:
	.word .L166-.L2856
	.align 1
.L1376:
	.short	26392
.L1382:
	.short	20081
.L1384:
	.short	16380
.L1387:
	.short	16400
.L1388:
	.short	20085
.L1390:
	.align 2
.L1389:
	.long	394758
.L1375:
	.long	394734
.L1377:
	.long	394732
.L1378:
	.long	_cpu
.L1379:
	.long	394760
.L1380:
	.long	394738
.L1381:
	.long	394740
.L1383:
	.long	-1654784
.L1385:
	.long	_board+32800
.L1386:
	.long	-1654782
.L958:
	mov.w	@r5,r13
	extu.w	r13,r7
	mov	r7,r0
	tst	#1,r0
	bt.s	.L2231
	mov	r13,r0
.L2210:
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2857,r13
	braf	r13
	mov.l	@r15+,r13
.L2857:
	.word .L2638-.L2857
.L2231:
	mov.l	.L1395,r1
	mov.w	r0,@(10,r10)
	mov	#-16,r3
	mov.w	.L1393,r0
	and	r3,r8
	mov.l	r1,@(32,r10)
	mov	r7,r1
	mov.w	.L1398,r4
	add	#4,r1
	mov.l	@(r0,r15),r5
	extu.w	r1,r6
	and	r6,r4
	mov.w	r4,@r5
	mov	r1,r2
	mov	#-5,r5
	xor	r7,r2
	xor	r7,r5
	and	r5,r2
	tst	r6,r6
	swap.b	r2,r0
	movt	r3
	mov	#-1,r2
	tst	#128,r0
	negc	r2,r2
	cmp/hi	r6,r7
	shll2	r3
	add	r2,r2
	bf.s	.L433
	mov	#0,r7
	mov	#17,r7
.L433:
	swap.b	r1,r0
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r1
	shll2	r1
	add	r1,r1
	or	r1,r8
	or	r8,r3
	mov	#-17,r8
	and	r8,r3
	or	r7,r2
	tst	r4,r4
	or	r3,r2
	mov	#-16,r8
	and	r2,r8
	movt	r2
	shll2	r2
	mov.l	.L1395,r4
	or	r2,r8
	mov.l	.L1407,r2
	exts.w	r13,r0
	add	r0,r4
	cmp/hi	r2,r4
	bf	.L2511
	mov.w	.L2858,r4
	braf	r4
	nop
.L2858:
	.word .L435-.L2858
.L2511:
	mov.l	.L1408,r3
	jsr	@r3
	nop
.L436:
	mov.l	@(12,r15),r7
	exts.w	r0,r0
	mov.w	@r11,r6
	mov	r0,r5
	mov.w	@r7,r1
	shll16	r6
	extu.w	r1,r1
	or	r1,r6
	shll2	r5
	shll2	r5
	mov	r6,r7
	add	r5,r7
	mov.l	@(12,r15),r13
	mov	r7,r1
	shlr16	r1
	mov.w	r1,@r11
	shll	r0
	mov.w	r7,@r13
	mov	r7,r4
	mov.l	@(28,r15),r13
	mov	#-32,r2
	mov.w	.L1398,r0
	xor	r6,r4
	mov.l	r5,@r10
	xor	r6,r5
	mov.w	@r13,r1
	not	r5,r5
	and	r2,r8
	and	r5,r4
	movt	r2
	tst	r7,r7
	movt	r3
	and	r0,r1
	shll	r4
	shll2	r2
	movt	r0
	shll2	r2
	mov.w	r1,@r13
	cmp/hs	r6,r7
	or	r8,r2
	shll2	r3
	add	r0,r0
	bt.s	.L440
	mov	#0,r8
	mov	#17,r8
.L440:
	shll	r7
	or	r8,r0
	movt	r8
	shll2	r8
	add	r8,r8
	or	r2,r8
	tst	r1,r1
	or	r3,r8
	mov	#-17,r2
	mov.w	.L1399,r1
	and	r2,r8
	or	r0,r8
	mov	#-16,r0
	and	r0,r8
	add	r1,r9
	movt	r0
	shll2	r0
	cmp/pl	r9
	bt.s	.L2510
	or	r0,r8
	mov.w	.L2859,r1
	braf	r1
	nop
.L2859:
	.word .L784-.L2859
.L2510:
	mov.w	.L1400,r1
	mov	#1,r3
	mov.l	.L1401,r2
.L237:
	mov	#52,r7
.L2655:
	cmp/gt	r7,r9
	bt	.L2509
	mov.w	.L2860,r4
	braf	r4
	nop
.L2860:
	.word .L785-.L2860
.L2509:
	mov.w	@(10,r10),r0
	mov	r0,r7
	mov.l	@(32,r10),r0
	add	r0,r7
	mov	r7,r4
	add	#2,r4
	mov	r4,r0
	tst	#1,r0
	bt	.L2508
	mov.w	.L2861,r4
	braf	r4
	nop
.L2861:
	.word .L786-.L2861
.L2508:
	mov.l	.L1402,r5
	cmp/hi	r5,r4
	bf	.L442
	mov.w	.L2862,r6
	braf	r6
	nop
.L2862:
	.word .L985-.L2862
.L442:
	mov.l	@(44,r10),r0
.L2686:
	mov	#1,r13
	tst	#1,r0
	bt.s	.L2506
	and	r0,r13
	mov.w	.L2863,r4
	braf	r4
	nop
.L2863:
	.word .L788-.L2863
.L2506:
	mov.l	.L1403,r5
	mov.w	.L1404,r6
	add	r5,r0
	cmp/hi	r6,r0
	bf	.L2505
	mov.w	.L2864,r4
	braf	r4
	nop
.L2864:
	.word .L789-.L2864
.L2505:
	mov.l	.L1407,r0
	cmp/hi	r0,r4
	bf	.L2504
	mov.w	.L2865,r0
	braf	r0
	nop
.L2865:
	.word .L443-.L2865
.L2504:
	mov.l	.L1408,r1
	jsr	@r1
	nop
.L444:
	exts.w	r0,r1
	mov	r1,r2
	shll2	r2
	shll2	r2
	add	r2,r2
	shll2	r2
	tst	r2,r2
	movt	r3
	shll	r1
	movt	r1
	mov	#-32,r0
	and	r8,r0
	mov	r1,r8
	shll2	r8
	shll2	r8
	add	r1,r8
	mov	r2,r1
	shll	r1
	movt	r1
	shll2	r1
	add	r1,r1
	or	r0,r8
	or	r1,r8
	mov.l	@(44,r10),r1
	shll2	r3
	mov.l	.L1407,r5
	mov	r1,r4
	add	#12,r4
	mov.l	r2,@(4,r10)
	cmp/hi	r5,r4
	bf.s	.L2503
	or	r3,r8
	mov.w	.L2866,r0
	braf	r0
	nop
.L2866:
	.word .L446-.L2866
.L2503:
	mov.l	.L1408,r6
	jsr	@r6
	nop
	mov	r0,r3
.L447:
	mov	#-16,r1
	tst	r3,r3
	bra	.L1391
	and	r8,r1
	.align 1
.L1393:
	.short	168
.L1398:
	.short	511
.L1399:
	.short	-134
.L1400:
	.short	621
.L1404:
	.short	16370
.L1409:
	.align 2
.L1395:
	.long	391756
.L1407:
	.long	1048575
.L1408:
	.long	_fr2.lto_priv.159
.L1401:
	.long	395654
.L1402:
	.long	1048574
.L1403:
	.long	-1654784
.L1391:
	bf.s	.L2693
	swap.b	r3,r0
	mov	#4,r13
.L2693:
	tst	#128,r0
	mov	#-1,r2
	negc	r2,r8
	shll2	r8
	add	r8,r8
	or	r1,r8
	tst	r3,r3
	bf.s	.L2502
	or	r13,r8
	mov.w	.L2867,r7
	braf	r7
	mov	#62,r1
.L2867:
	.word .L792-.L2867
.L2502:
	mov.l	.L1413,r7
	mov	#60,r1
	sub	r1,r9
.L2687:
	cmp/pl	r9
	bt	.L2501
	mov.w	.L2868,r1
	braf	r1
	nop
.L2868:
	.word .L793-.L2868
.L2501:
	mov.l	.L1413,r1
	cmp/eq	r1,r7
	bt	.L224
	mov.w	.L2869,r3
	braf	r3
	mov	#1,r3
.L2869:
	.word .L794-.L2869
.L224:
	mov.l	@(4,r10),r0
.L2651:
	mov	#-32,r7
	and	r8,r7
	mov	r0,r2
	and	#1,r0
	mov	r0,r1
	shll2	r1
	shlr	r2
	shll2	r1
	tst	r2,r2
	mov	r1,r8
	movt	r3
	add	r0,r8
	add	#-10,r9
	shll2	r3
	or	r7,r8
	mov.l	r2,@(4,r10)
	cmp/pl	r9
	bt.s	.L2499
	or	r3,r8
	mov.w	.L2870,r1
	braf	r1
	nop
.L2870:
	.word .L796-.L2870
.L2499:
	mov.l	.L1412,r1
	mov	#1,r3
	mov.l	.L1413,r2
	mov.l	.L1414,r7
.L242:
	mov	#24,r6
.L2658:
	cmp/gt	r6,r9
	bt.s	.L2498
	mov	#-16,r0
	mov.w	.L2871,r4
	braf	r4
	mov	r7,r4
.L2871:
	.word .L797-.L2871
.L2498:
	mov.l	@(36,r15),r3
	mov.l	@(32,r15),r2
	and	r8,r0
	mov.l	@(4,r10),r1
	mov	#0,r8
	mov.w	@r2,r6
	mov	r1,r7
	mov.w	@r3,r2
	shll16	r6
	extu.w	r2,r2
	or	r2,r6
	add	r6,r7
	mov.l	@(32,r15),r5
	mov	r7,r2
	shlr16	r2
	mov.w	r2,@r5
	xor	r6,r1
	mov.l	@(48,r15),r13
	not	r1,r1
	mov.w	r7,@r3
	tst	r7,r7
	mov.w	.L1415,r4
	movt	r3
	mov.w	@r13,r2
	shll2	r3
	and	r4,r2
	mov	r7,r4
	xor	r6,r4
	and	r1,r4
	shll	r4
	movt	r1
	mov.w	r2,@r13
	cmp/hs	r6,r7
	bt.s	.L453
	add	r1,r1
	mov	#17,r8
.L453:
	shll	r7
	or	r8,r1
	movt	r8
	shll2	r8
	add	r8,r8
	or	r0,r8
	or	r3,r8
	mov	#-17,r0
	and	r0,r8
	tst	r2,r2
	mov	#-16,r0
	or	r1,r8
	and	r0,r8
	add	#-44,r9
	movt	r0
	shll2	r0
	cmp/pl	r9
	bt.s	.L2497
	or	r0,r8
	mov.w	.L2872,r1
	braf	r1
	nop
.L2872:
	.word .L800-.L2872
.L2497:
	mov.w	.L1416,r1
	mov	#1,r3
	mov.l	.L1417,r2
.L240:
	mov.l	@(60,r10),r4
.L2657:
	mov	r4,r0
	tst	#1,r0
	bt	.L2496
	mov.w	.L2873,r4
	braf	r4
	nop
.L2873:
	.word .L704-.L2873
.L2496:
	mov.l	.L1418,r6
	mov.w	.L1419,r7
	add	r4,r6
	cmp/hi	r7,r6
	bf	.L2495
	mov.w	.L2874,r4
	braf	r4
	nop
.L2874:
	.word .L705-.L2874
.L2495:
	shlr	r6
	mov.l	.L1420,r13
	mov	r6,r7
	add	r7,r7
	add	r13,r7
	mov.w	@(2,r7),r0
	tst	#1,r0
	bt	.L2494
	mov.w	.L2875,r4
	braf	r4
	nop
.L2875:
	.word .L706-.L2875
.L2494:
	mov.l	.L1421,r1
	add	#-16,r9
	mov.w	.L1422,r3
	add	r4,r1
	shlr	r1
	add	r3,r1
	add	r1,r1
	mov	r1,r0
	add	r3,r6
	mov.w	@(r0,r12),r7
	add	r6,r6
	mov	r6,r0
	extu.w	r7,r1
	mov.w	@(r0,r12),r7
	add	#4,r4
	shll16	r7
	cmp/pl	r9
	or	r1,r7
	mov.w	.L1423,r1
	bt.s	.L2493
	mov.l	r4,@(60,r10)
	mov.w	.L2876,r4
	braf	r4
	nop
.L2876:
	.word .L707-.L2876
.L2493:
	mov.l	.L1424,r2
	bra	.L2682
	mov	#1,r3
	.align 1
.L1415:
	.short	511
.L1416:
	.short	621
.L1419:
	.short	16380
.L1422:
	.short	16400
.L1423:
	.short	20085
.L1425:
	.align 2
.L1413:
	.long	395674
.L1412:
	.long	57993
.L1414:
	.long	395676
.L1417:
	.long	395680
.L1418:
	.long	-1654784
.L1420:
	.long	_board+32800
.L1421:
	.long	-1654782
.L1424:
	.long	395686
.L959:
	mov.w	@r5,r0
	extu.w	r0,r0
	tst	#1,r0
	bt.s	.L2249
	and	#63,r0
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2877,r13
	braf	r13
	mov.l	@r15+,r13
.L2877:
	.word .L2638-.L2877
.L2249:
	mov.l	.L1427,r6
	mov.l	.L1441,r13
	mov	r0,r4
	add	r6,r4
	mov.l	r6,@(32,r10)
	jsr	@r13
	mov.w	r0,@(10,r10)
	mov.w	r0,@(2,r10)
	mov.l	@(32,r10),r2
	mov.w	@(10,r10),r0
	extu.w	r0,r1
	add	r2,r1
	mov.l	.L1429,r0
	mov	r1,r4
	add	#2,r4
	cmp/hi	r0,r4
	bf	.L2492
	mov.w	.L2878,r0
	braf	r0
	nop
.L2878:
	.word .L455-.L2878
.L2492:
	jsr	@r13
	nop
	mov	r0,r2
.L456:
	extu.w	r2,r1
	mov	r1,r0
	mov.w	r0,@(6,r10)
	mov.w	@(2,r10),r0
	mov.w	@r11,r6
	extu.w	r0,r14
	extu.w	r6,r6
	mov	r14,r7
	add	r6,r7
	extu.w	r7,r13
	mov.l	@(16,r15),r5
	mov	#-16,r0
	mov.w	r13,@r11
	and	r0,r8
	mov.w	@r5,r3
	mov	r1,r5
	extu.w	r3,r3
	mov.l	@(16,r15),r0
	add	r3,r5
	xor	r6,r14
	extu.w	r5,r5
	mov.w	r5,@r0
	not	r14,r0
	mov	r7,r14
	xor	r6,r14
	and	r14,r0
	tst	r13,r13
	swap.b	r0,r0
	movt	r4
	tst	#128,r0
	mov	#-1,r0
	negc	r0,r0
	cmp/hs	r6,r13
	shll2	r4
	add	r3,r2
	add	r0,r0
	bt.s	.L459
	mov	#0,r6
	mov	#17,r6
.L459:
	mov	r0,r13
	swap.b	r7,r0
	or	r6,r13
	tst	#128,r0
	mov	#-1,r6
	negc	r6,r6
	shll2	r6
	add	r6,r6
	or	r8,r6
	or	r4,r6
	mov	#-17,r4
	and	r4,r6
	or	r13,r6
	mov.l	@(52,r15),r13
	mov	#-16,r0
	and	r0,r6
	mov.w	.L1442,r0
	xor	r3,r1
	mov.w	@r13,r4
	not	r1,r1
	and	r0,r4
	mov	r2,r0
	xor	r3,r0
	and	r0,r1
	tst	r5,r5
	swap.b	r1,r0
	movt	r7
	mov	#-1,r8
	tst	#128,r0
	negc	r8,r8
	mov.w	r4,@r13
	cmp/hs	r3,r5
	shll2	r7
	add	r8,r8
	bt.s	.L462
	mov	#0,r0
	mov	#17,r0
.L462:
	or	r0,r8
	swap.b	r2,r0
	tst	#128,r0
	mov	#-1,r0
	negc	r0,r0
	mov.l	@(20,r15),r2
	shll2	r0
	add	r0,r0
	or	r0,r6
	mov.w	.L1442,r4
	or	r6,r7
	mov.w	@r2,r1
	mov	#-17,r6
	mov.w	.L1442,r2
	and	r6,r7
	mov.w	.L1433,r5
	mov	#-16,r0
	mov.l	@(20,r15),r3
	tst	r1,r4
	or	r7,r8
	and	r0,r8
	and	r1,r2
	movt	r0
	add	r5,r9
	shll2	r0
	mov.w	r2,@r3
	cmp/pl	r9
	bt.s	.L2491
	or	r0,r8
	mov.w	.L2879,r1
	braf	r1
	nop
.L2879:
	.word .L805-.L2879
.L2491:
	mov.w	.L1444,r1
	mov	#1,r3
	mov.l	.L1435,r2
.L244:
	mov.w	.L1436,r6
	cmp/gt	r6,r9
	bt.s	.L2490
	mov.l	@(24,r15),r13
	mov.w	.L2880,r4
	braf	r4
	nop
.L2880:
	.word .L806-.L2880
.L2490:
	mov	#-16,r0
	mov.l	.L1437,r7
	and	r0,r8
	mov.w	@r13,r4
	mov	#116,r0
	extu.w	r4,r4
	mov	r4,r2
	mov.w	.L1438,r6
	add	#4,r2
	mov.l	@(r0,r15),r1
	mov	#-5,r0
	mov.l	r7,@(32,r10)
	extu.w	r2,r7
	and	r7,r6
	mov.w	r6,@r1
	mov	r2,r1
	xor	r4,r0
	xor	r4,r1
	and	r0,r1
	tst	r7,r7
	swap.b	r1,r0
	movt	r3
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r1
	cmp/hs	r4,r7
	shll2	r3
	add	r1,r1
	bt.s	.L467
	mov	#0,r7
	mov	#17,r7
.L467:
	swap.b	r2,r0
	tst	#128,r0
	mov	#-1,r0
	negc	r0,r0
	shll2	r0
	add	r0,r0
	or	r0,r8
	or	r8,r3
	mov	#-17,r8
	and	r8,r3
	tst	r6,r6
	or	r7,r1
	mov.w	.L1439,r2
	or	r3,r1
	movt	r8
	mov	#-16,r13
	and	r13,r1
	shll2	r8
	or	r1,r8
	and	r2,r4
	mov.l	.L1440,r1
	mov	r4,r0
	mov.l	.L1441,r2
	add	r1,r4
	jsr	@r2
	mov.w	r0,@(10,r10)
	mov.l	@(32,r15),r3
	exts.w	r0,r0
	mov.l	@(36,r15),r5
	mov	r0,r4
	mov.w	@r3,r7
	shll8	r4
	mov.w	@r5,r2
	shll16	r7
	extu.w	r2,r2
	or	r2,r7
	mov	r7,r3
	add	r4,r3
	mov.l	@(32,r15),r5
	mov	r3,r2
	shlr16	r2
	mov.w	r2,@r5
	tst	r4,r4
	mov.l	@(36,r15),r2
	movt	r6
	shll	r0
	movt	r0
	mov.w	r3,@r2
	mov	r0,r2
	shll2	r2
	mov	#-32,r1
	shll2	r2
	add	r0,r2
	and	r8,r1
	or	r2,r1
	mov	r4,r2
	shll	r2
	movt	r2
	shll2	r2
	add	r2,r2
	or	r2,r1
	shll2	r6
	or	r1,r6
	and	r6,r13
	mov.l	@(48,r15),r6
	mov	r3,r1
	mov.w	.L1442,r0
	xor	r7,r1
	mov.l	r4,@r10
	xor	r7,r4
	mov.w	@r6,r5
	not	r4,r4
	tst	r3,r3
	and	r1,r4
	movt	r14
	and	r0,r5
	shll	r4
	movt	r8
	mov.w	r5,@r6
	cmp/hs	r7,r3
	shll2	r14
	add	r8,r8
	bt.s	.L472
	mov	#0,r0
	mov	#17,r0
.L472:
	shll	r3
	movt	r6
	shll2	r6
	add	r6,r6
	or	r6,r13
	or	r13,r14
	mov.w	.L1443,r1
	mov	#-17,r13
	or	r0,r8
	and	r13,r14
	mov	#-16,r0
	tst	r5,r5
	or	r14,r8
	and	r0,r8
	add	r1,r9
	movt	r0
	shll2	r0
	cmp/pl	r9
	bt.s	.L2489
	or	r0,r8
	mov.w	.L2881,r1
	braf	r1
	nop
.L2881:
	.word .L812-.L2881
.L2489:
	mov.w	.L1444,r1
	mov	#1,r3
	mov.l	.L1445,r2
.L238:
	mov	#54,r7
.L2656:
	cmp/gt	r7,r9
	bt	.L2488
	mov.w	.L2882,r4
	braf	r4
	nop
.L2882:
	.word .L813-.L2882
.L2488:
	mov.l	@(44,r10),r6
	mov	#1,r7
	mov	r6,r0
	tst	#1,r0
	bt.s	.L2487
	and	r6,r7
	mov.w	.L2883,r4
	braf	r4
	nop
.L2883:
	.word .L814-.L2883
.L2487:
	mov.l	.L1446,r5
	mov.w	.L1447,r13
	add	r6,r5
	bra	.L1426
	cmp/hi	r13,r5
	.align 1
.L1442:
	.short	511
.L1433:
	.short	-132
.L1444:
	.short	621
.L1436:
	.short	130
.L1438:
	.short	1023
.L1439:
	.short	508
.L1443:
	.short	-150
.L1447:
	.short	16370
.L1448:
	.align 2
.L1427:
	.long	395948
.L1441:
	.long	_fr2.lto_priv.159
.L1429:
	.long	1048575
.L1435:
	.long	395870
.L1437:
	.long	391756
.L1440:
	.long	391758
.L1445:
	.long	395910
.L1446:
	.long	-1654784
.L1426:
	bf	.L2486
	mov.w	.L2884,r4
	braf	r4
	nop
.L2884:
	.word .L815-.L2884
.L2486:
	mov.l	.L1449,r0
	mov.w	.L1461,r2
	add	r6,r0
	shlr	r0
	add	r2,r0
	add	r0,r0
	mov.w	@(r0,r12),r1
	mov	r6,r0
	extu.w	r1,r1
	mov	r1,r2
	tst	#1,r0
	bf.s	.L475
	shlr8	r2
	extu.b	r1,r2
.L475:
	mov	#-5,r0
	and	r0,r8
	mov	r2,r0
	tst	#16,r0
	movt	r1
	shll2	r1
	bt.s	.L2485
	or	r1,r8
	mov.w	.L2885,r4
	braf	r4
	mov.l	@r10,r4
.L2885:
	.word .L477-.L2885
.L2485:
	mov	#26,r3
.L478:
	mov.w	.L1451,r0
	mov.l	@(24,r15),r2
	mov.l	@(r0,r15),r4
	mov.w	@r2,r1
	tst	r4,r4
	extu.w	r1,r1
	mov	r1,r0
	bt.s	.L480
	shlr8	r0
	extu.b	r1,r0
.L480:
	mov	#-5,r1
	mov	#2,r6
	tst	#2,r0
	and	r1,r8
	bf.s	.L481
	and	r0,r6
	mov	#4,r7
.L481:
	tst	r6,r6
	bf.s	.L2484
	or	r7,r8
	mov.w	.L2886,r4
	braf	r4
	mov.l	@r10,r4
.L2886:
	.word .L482-.L2886
.L2484:
	add	#26,r3
	sub	r3,r9
	cmp/pl	r9
	bt.s	.L2483
	mov	#1,r3
	mov.w	.L2887,r1
	braf	r1
	nop
.L2887:
	.word .L817-.L2887
.L2483:
	mov.w	.L1452,r1
	mov.l	.L1453,r2
.L247:
	mov	#24,r7
.L2660:
	cmp/gt	r7,r9
	bt.s	.L2482
	mov	#-16,r0
	mov.w	.L2888,r4
	braf	r4
	nop
.L2888:
	.word .L820-.L2888
.L2482:
	mov.l	@(12,r15),r5
	mov.w	@r11,r6
	and	r8,r0
	mov.w	@r5,r2
	shll16	r6
	mov.l	@r10,r1
	extu.w	r2,r2
	or	r2,r6
	mov	r1,r7
	add	r6,r7
	mov	r7,r2
	shlr16	r2
	mov.w	r2,@r11
	xor	r6,r1
	mov.l	@(28,r15),r13
	not	r1,r1
	mov.w	r7,@r5
	tst	r7,r7
	mov.w	.L1454,r4
	movt	r3
	mov.w	@r13,r2
	shll2	r3
	and	r4,r2
	mov	r7,r4
	xor	r6,r4
	and	r1,r4
	shll	r4
	movt	r1
	mov.w	r2,@r13
	cmp/hs	r6,r7
	add	r1,r1
	bt.s	.L486
	mov	#0,r8
	mov	#17,r8
.L486:
	shll	r7
	or	r8,r1
	movt	r8
	shll2	r8
	add	r8,r8
	or	r0,r8
	or	r3,r8
	mov	#-17,r0
	and	r0,r8
	tst	r2,r2
	mov	#-16,r0
	or	r1,r8
	and	r0,r8
	add	#-44,r9
	movt	r0
	shll2	r0
	cmp/pl	r9
	bt.s	.L2481
	or	r0,r8
	mov.w	.L2889,r1
	braf	r1
	nop
.L2889:
	.word .L823-.L2889
.L2481:
	mov.w	.L1455,r1
	mov	#1,r3
	mov.l	.L1456,r2
.L245:
	mov.l	@(60,r10),r4
.L2659:
	mov	r4,r0
	tst	#1,r0
	bt	.L2480
	mov.w	.L2890,r4
	braf	r4
	nop
.L2890:
	.word .L708-.L2890
.L2480:
	mov.l	.L1457,r6
	mov.w	.L1458,r7
	add	r4,r6
	cmp/hi	r7,r6
	bf	.L2479
	mov.w	.L2891,r4
	braf	r4
	nop
.L2891:
	.word .L709-.L2891
.L2479:
	shlr	r6
	mov.l	.L1459,r13
	mov	r6,r7
	add	r7,r7
	add	r13,r7
	mov.w	@(2,r7),r0
	tst	#1,r0
	bt	.L2478
	mov.w	.L2892,r4
	braf	r4
	nop
.L2892:
	.word .L710-.L2892
.L2478:
	mov.l	.L1460,r1
	add	#-16,r9
	mov.w	.L1461,r3
	add	r4,r1
	shlr	r1
	add	r3,r1
	add	r1,r1
	mov	r1,r0
	add	r3,r6
	mov.w	@(r0,r12),r7
	add	r6,r6
	mov	r6,r0
	extu.w	r7,r1
	mov.w	@(r0,r12),r7
	add	#4,r4
	shll16	r7
	cmp/pl	r9
	or	r1,r7
	mov.w	.L1462,r1
	bt.s	.L2477
	mov.l	r4,@(60,r10)
	mov.w	.L2893,r4
	braf	r4
	nop
.L2893:
	.word .L711-.L2893
.L2477:
	mov.l	.L1463,r2
	bra	.L2682
	mov	#1,r3
	.align 1
.L1461:
	.short	16400
.L1451:
	.short	216
.L1452:
	.short	26114
.L1454:
	.short	511
.L1455:
	.short	621
.L1458:
	.short	16380
.L1462:
	.short	20085
.L1464:
	.align 2
.L1449:
	.long	-1654771
.L1453:
	.long	395932
.L1456:
	.long	395940
.L1457:
	.long	-1654784
.L1459:
	.long	_board+32800
.L1460:
	.long	-1654782
.L1463:
	.long	395946
.L960:
	mov.w	@r5,r7
	extu.w	r7,r7
	mov	r7,r0
	tst	#1,r0
	bt.s	.L2319
	mov	#31,r13
	tst	r3,r3
	mov.l	r13,@-r15
	mov.w	.L2894,r13
	braf	r13
	mov.l	@r15+,r13
.L2894:
	.word .L2638-.L2894
.L2319:
	and	r7,r13
	mov.l	.L1469,r1
	mov	r13,r0
	mov.w	r0,@(10,r10)
	mov	#-16,r3
	mov.w	.L1467,r0
	and	r3,r8
	mov.l	r1,@(32,r10)
	mov	r7,r1
	mov.w	.L1475,r4
	add	#4,r1
	mov.l	@(r0,r15),r5
	extu.w	r1,r6
	and	r6,r4
	mov.w	r4,@r5
	mov	r1,r2
	mov	#-5,r5
	xor	r7,r2
	xor	r7,r5
	and	r5,r2
	tst	r6,r6
	swap.b	r2,r0
	movt	r3
	mov	#-1,r2
	tst	#128,r0
	negc	r2,r2
	cmp/hi	r6,r7
	shll2	r3
	add	r2,r2
	bf.s	.L490
	mov	#0,r7
	mov	#17,r7
.L490:
	swap.b	r1,r0
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r1
	shll2	r1
	add	r1,r1
	or	r1,r8
	or	r8,r3
	mov	#-17,r8
	and	r8,r3
	or	r7,r2
	or	r3,r2
	mov	#-16,r8
	tst	r4,r4
	and	r2,r8
	mov.l	.L1469,r4
	movt	r1
	mov.l	.L1472,r2
	shll2	r1
	or	r1,r8
	jsr	@r2
	add	r13,r4
	mov.w	r0,@(2,r10)
	mov.l	@(32,r10),r2
	mov.w	@(10,r10),r0
	extu.w	r0,r1
	add	r2,r1
	mov.l	.L1471,r3
	mov	r1,r4
	add	#2,r4
	cmp/hi	r3,r4
	bf	.L2476
	mov.w	.L2895,r0
	braf	r0
	nop
.L2895:
	.word .L492-.L2895
.L2476:
	mov.l	.L1472,r5
	jsr	@r5
	nop
	mov	r0,r14
.L493:
	extu.w	r14,r1
	mov	r1,r0
	mov.w	r0,@(6,r10)
	mov	#-16,r4
	mov.w	@(2,r10),r0
	and	r4,r8
	mov.w	@r11,r5
	extu.w	r0,r3
	extu.w	r5,r5
	mov	r3,r6
	add	r5,r6
	extu.w	r6,r13
	mov.l	@(16,r15),r2
	xor	r5,r3
	mov.w	r13,@r11
	tst	r13,r13
	mov.w	@r2,r7
	movt	r4
	extu.w	r7,r7
	mov	r7,r2
	mov.l	@(16,r15),r0
	add	r14,r2
	mov	r1,r14
	add	r7,r14
	extu.w	r14,r14
	mov.w	r14,@r0
	not	r3,r0
	mov	r6,r3
	xor	r5,r3
	and	r3,r0
	swap.b	r0,r0
	tst	#128,r0
	mov	#-1,r3
	negc	r3,r3
	cmp/hs	r5,r13
	shll2	r4
	add	r3,r3
	bt.s	.L496
	mov	#0,r5
	mov	#17,r5
.L496:
	swap.b	r6,r0
	or	r5,r3
	tst	#128,r0
	mov	#-1,r5
	negc	r5,r5
	shll2	r5
	add	r5,r5
	or	r8,r5
	or	r4,r5
	mov.l	@(52,r15),r13
	mov	#-17,r4
	and	r4,r5
	or	r5,r3
	mov.w	.L1475,r0
	mov	#-16,r5
	and	r5,r3
	mov.w	@r13,r5
	xor	r7,r1
	and	r0,r5
	mov	r2,r0
	xor	r7,r0
	not	r1,r1
	and	r0,r1
	tst	r14,r14
	swap.b	r1,r0
	movt	r6
	mov	#-1,r8
	tst	#128,r0
	negc	r8,r8
	mov.w	r5,@r13
	cmp/hs	r7,r14
	shll2	r6
	add	r8,r8
	bt.s	.L499
	mov	#0,r0
	mov	#17,r0
.L499:
	or	r0,r8
	swap.b	r2,r0
	tst	#128,r0
	mov	#-1,r5
	negc	r5,r5
	mov.l	@(20,r15),r2
	shll2	r5
	add	r5,r5
	or	r5,r3
	mov.w	.L1475,r4
	or	r3,r6
	mov.w	@r2,r1
	mov	#-17,r3
	mov.w	.L1475,r2
	and	r3,r6
	mov.w	.L1476,r5
	mov	#-16,r0
	mov.l	@(20,r15),r3
	tst	r1,r4
	or	r6,r8
	and	r0,r8
	and	r1,r2
	movt	r0
	add	r5,r9
	shll2	r0
	mov.w	r2,@r3
	cmp/pl	r9
	bt.s	.L2475
	or	r0,r8
	mov.w	.L2896,r1
	braf	r1
	nop
.L2896:
	.word .L830-.L2896
.L2475:
	mov.w	.L1477,r1
	mov	#1,r3
	mov.l	.L1478,r2
.L249:
	mov	#20,r7
.L2661:
	cmp/gt	r7,r9
	bt	.L2474
	mov.w	.L2897,r4
	braf	r4
	nop
.L2897:
	.word .L831-.L2897
.L2474:
	mov.l	.L1479,r0
	mov	#63,r3
	mov	#-16,r1
	mov.w	@(10,r0),r0
	and	r8,r1
	and	r0,r3
	mov	r0,r2
	mov	r3,r0
	mov.w	r0,@(2,r10)
	mov	r2,r0
	tst	#63,r0
	movt	r8
	shll2	r8
	tst	r3,r3
	bf.s	.L2473
	or	r1,r8
	mov.w	.L2898,r7
	braf	r7
	mov	#28,r1
.L2898:
	.word .L833-.L2898
.L2473:
	mov.l	.L1481,r7
	mov	#30,r1
	sub	r1,r9
.L2688:
	cmp/pl	r9
	bt	.L2472
	mov.w	.L2899,r1
	braf	r1
	nop
.L2899:
	.word .L932-.L2899
.L2472:
	mov.l	.L1481,r1
	cmp/eq	r1,r7
	bt.s	.L2471
	mov	#1,r3
	mov.w	.L2900,r1
	braf	r1
	mov	#36,r1
.L2900:
	.word .L986-.L2900
.L2471:
	mov.w	.L1482,r1
	mov.l	.L1483,r2
.L254:
	mov.l	@(60,r10),r4
.L2663:
	mov	r4,r0
	bra	.L1465
	tst	#1,r0
	.align 1
.L1467:
	.short	168
.L1475:
	.short	511
.L1476:
	.short	-168
.L1477:
	.short	621
.L1482:
	.short	26136
.L1484:
	.align 2
.L1469:
	.long	396168
.L1472:
	.long	_fr2.lto_priv.159
.L1471:
	.long	1048575
.L1478:
	.long	396126
.L1479:
	.long	_board+40510
.L1481:
	.long	396166
.L1483:
	.long	396140
.L1465:
	bt	.L2470
	mov.w	.L2901,r4
	braf	r4
	nop
.L2901:
	.word .L712-.L2901
.L2470:
	mov.l	.L1485,r6
	mov.w	.L1486,r7
	add	r4,r6
	cmp/hi	r7,r6
	bf	.L2469
	mov.w	.L2902,r4
	braf	r4
	nop
.L2902:
	.word .L713-.L2902
.L2469:
	shlr	r6
	mov.l	.L1487,r13
	mov	r6,r7
	add	r7,r7
	add	r13,r7
	mov.w	@(2,r7),r0
	tst	#1,r0
	bt	.L2468
	mov.w	.L2903,r4
	braf	r4
	nop
.L2903:
	.word .L714-.L2903
.L2468:
	mov.l	.L1488,r1
	add	#-16,r9
	mov.w	.L1489,r3
	add	r4,r1
	shlr	r1
	add	r3,r1
	add	r1,r1
	mov	r1,r0
	add	r3,r6
	mov.w	@(r0,r12),r7
	add	r6,r6
	mov	r6,r0
	extu.w	r7,r1
	mov.w	@(r0,r12),r7
	add	#4,r4
	shll16	r7
	cmp/pl	r9
	or	r1,r7
	mov.w	.L1490,r1
	bt.s	.L2467
	mov.l	r4,@(60,r10)
	mov.w	.L2904,r4
	braf	r4
	nop
.L2904:
	.word .L715-.L2904
.L2467:
	mov.l	.L1491,r2
	bra	.L2682
	mov	#1,r3
	.align 1
.L1486:
	.short	16380
.L1489:
	.short	16400
.L1490:
	.short	20085
.L1492:
	.align 2
.L1485:
	.long	-1654784
.L1487:
	.long	_board+32800
.L1488:
	.long	-1654782
.L1491:
	.long	396166
.L961:
	mov	#-16,r4
	mov.l	.L1494,r5
	and	r8,r4
	mov.w	@r6,r0
	mov	#0,r8
	extu.w	r0,r6
	mov.w	r0,@(10,r10)
	mov	r6,r7
	mov.w	.L1495,r1
	mov	#116,r0
	add	#4,r7
	mov.l	@(r0,r15),r0
	mov	r7,r2
	mov.l	r5,@(32,r10)
	extu.w	r7,r5
	and	r5,r1
	mov.w	r1,@r0
	mov	#-5,r1
	xor	r6,r2
	xor	r6,r1
	and	r2,r1
	tst	r5,r5
	swap.b	r1,r0
	movt	r3
	mov	#-1,r2
	tst	#128,r0
	negc	r2,r2
	cmp/hs	r6,r5
	shll2	r3
	bt.s	.L509
	add	r2,r2
	mov	#17,r8
.L509:
	swap.b	r7,r0
	tst	#128,r0
	mov	#-1,r1
	or	r8,r2
	negc	r1,r8
	shll2	r8
	mov.l	.L1496,r1
	add	r8,r8
	or	r4,r8
	or	r3,r8
	mov	#-17,r0
	and	r0,r8
	mov.w	@(26,r1),r0
	or	r2,r8
	extu.b	r0,r6
	neg	r6,r0
	add	#12,r0
	extu.b	r0,r5
	mov	#-16,r1
	and	r1,r8
	mov	r5,r1
	and	r6,r1
	mov	r1,r0
	tst	#128,r0
	mov	#-1,r1
	mov	r5,r0
	negc	r1,r1
	tst	#128,r0
	mov	#-1,r7
	negc	r7,r3
	mov	#12,r2
	mov	r5,r7
	cmp/hi	r2,r6
	shll2	r3
	shll2	r7
	movt	r2
	add	r3,r3
	add	r7,r7
	or	r2,r3
	extu.b	r7,r7
	add	r1,r1
	or	r3,r1
	tst	r7,r7
	or	r8,r1
	movt	r3
	mov	#-32,r8
	tst	#32,r0
	mov	#-1,r2
	and	r8,r1
	negc	r2,r8
	mov	r8,r2
	shll2	r2
	shll2	r2
	mov	r7,r0
	add	r8,r2
	tst	#128,r0
	mov	#-1,r8
	negc	r8,r8
	shll2	r8
	add	r8,r8
	or	r2,r8
	add	#-92,r9
	shll2	r3
	or	r1,r8
	mov.l	r5,@(12,r10)
	cmp/pl	r9
	mov.l	r7,@(4,r10)
	bt.s	.L2466
	or	r3,r8
	mov.w	.L2905,r1
	braf	r1
	nop
.L2905:
	.word .L843-.L2905
.L2466:
	mov.l	.L1497,r1
	mov	#1,r3
	mov.l	.L1498,r2
.L258:
	mov	#34,r7
.L2664:
	cmp/gt	r7,r9
	bt.s	.L2465
	mov	#1,r13
	mov.w	.L2906,r4
	braf	r4
	nop
.L2906:
	.word .L844-.L2906
.L2465:
	mov.w	@(10,r10),r0
	mov	r0,r7
	mov.l	@(32,r10),r0
	add	r0,r7
	mov	r7,r4
	add	#2,r4
	mov	r4,r0
	tst	#1,r0
	bt.s	.L2464
	and	r4,r13
	mov.w	.L2907,r4
	braf	r4
	nop
.L2907:
	.word .L845-.L2907
.L2464:
	mov.l	.L1499,r5
	cmp/hi	r5,r4
	bf	.L513
	mov.w	.L2908,r6
	braf	r6
	nop
.L2908:
	.word .L987-.L2908
.L513:
	mov.l	.L1500,r6
	cmp/hi	r6,r4
	bf	.L2462
	mov.w	.L2909,r0
	braf	r0
	nop
.L2909:
	.word .L514-.L2909
.L2462:
	mov.l	.L1501,r7
	jsr	@r7
	nop
	mov	r0,r1
.L515:
	tst	r1,r1
	swap.b	r1,r0
	movt	r6
	mov	#-1,r2
	tst	#128,r0
	negc	r2,r2
	mov	#-16,r3
	shll2	r2
	and	r3,r8
	add	r2,r2
	shll2	r6
	or	r2,r8
	tst	#128,r0
	extu.w	r1,r7
	or	r6,r8
	bt.s	.L517
	mov	#24,r1
	mov.w	@(6,r10),r0
	mov	#-1,r2
	extu.w	r0,r5
	mov.w	.L1502,r4
	neg	r0,r0
	extu.w	r0,r0
	tst	r0,r0
	movt	r6
	tst	r4,r0
	negc	r2,r2
	mov.w	r0,@(6,r10)
	shll2	r2
	tst	r5,r5
	mov	#-1,r1
	and	r5,r0
	add	r2,r2
	negc	r1,r1
	swap.b	r0,r0
	or	r2,r1
	tst	#128,r0
	mov	#-1,r2
	negc	r2,r2
	add	r2,r2
	or	r2,r1
	and	r3,r8
	or	r1,r8
	shll2	r6
	or	r8,r6
	mov	r6,r0
	shll2	r0
	shll2	r0
	mov	#-17,r8
	and	#16,r0
	and	r8,r6
	mov	r0,r8
	or	r6,r8
	mov	#26,r1
.L517:
	mov.w	@(6,r10),r0
	extu.w	r0,r2
	add	r7,r2
	extu.w	r2,r2
	exts.w	r2,r6
	mov	r6,r3
	shll2	r3
	shll2	r3
	add	r3,r3
	mov	#-16,r0
	shll2	r3
	and	r0,r8
	tst	r3,r3
	mov	#-32,r0
	bf.s	.L522
	and	r8,r0
	mov	#4,r13
.L522:
	shll	r6
	movt	r2
	mov	r2,r8
	shll2	r8
	mov	r3,r7
	shll2	r8
	shll	r7
	add	r8,r2
	movt	r8
	shll2	r8
	add	r8,r8
	add	#30,r1
	or	r2,r8
	sub	r1,r9
	or	r0,r8
	mov.l	r3,@r10
	cmp/pl	r9
	bra	.L1493
	or	r13,r8
	.align 1
.L1495:
	.short	511
.L1502:
	.short	-32768
.L1503:
	.align 2
.L1494:
	.long	391756
.L1496:
	.long	_board+40542
.L1497:
	.long	59145
.L1498:
	.long	396228
.L1499:
	.long	1048574
.L1500:
	.long	1048575
.L1501:
	.long	_fr2.lto_priv.159
.L1493:
	bt.s	.L2461
	mov	#1,r3
	mov.w	.L2910,r1
	braf	r1
	nop
.L2910:
	.word .L852-.L2910
.L2461:
	mov.l	.L1505,r1
	mov.l	.L1506,r2
.L252:
	mov	#82,r7
.L2662:
	cmp/gt	r7,r9
	bt.s	.L2460
	mov	#-32,r0
	mov.w	.L2911,r4
	braf	r4
	nop
.L2911:
	.word .L853-.L2911
.L2460:
	mov.l	@(12,r15),r6
	mov.w	@r11,r3
	and	r0,r8
	mov.w	@r6,r1
	shll16	r3
	mov.l	@r10,r2
	extu.w	r1,r1
	or	r1,r3
	mov	r2,r7
	add	r7,r7
	mov	r3,r6
	sub	r7,r6
	mov	r6,r1
	shlr16	r1
	mov.w	r1,@r11
	tst	r7,r7
	mov	r7,r1
	movt	r5
	mov	r2,r0
	shll	r1
	movt	r1
	shll	r0
	movt	r0
	mov	r0,r4
	shll2	r4
	shll2	r1
	shll2	r4
	add	r1,r1
	add	r0,r4
	or	r1,r4
	or	r4,r8
	mov	r6,r1
	mov	r3,r4
	xor	r3,r1
	mov.l	@(12,r15),r13
	xor	r7,r4
	tst	r6,r6
	and	r1,r4
	movt	r0
	shll	r4
	mov.w	r6,@r13
	movt	r1
	shll	r6
	movt	r6
	shll2	r6
	cmp/hi	r3,r7
	movt	r3
	shll2	r5
	add	r6,r6
	or	r3,r6
	or	r5,r8
	add	r1,r1
	mov	#-16,r5
	or	r6,r1
	and	r5,r8
	or	r1,r8
	mov.l	@(52,r15),r1
	shll2	r0
	mov.l	r7,@r10
	or	r8,r0
	mov.w	@r1,r7
	mov	#16,r4
	mov.w	.L1524,r1
	mov	#-17,r8
	mov.l	@(52,r15),r3
	and	r7,r1
	mov.l	@(16,r15),r13
	mov.w	r1,@r3
	mov	r0,r3
	shll2	r3
	shll2	r3
	and	r4,r3
	and	r8,r0
	or	r3,r0
	mov	#64,r3
	add	r15,r3
	mov.w	.L1524,r6
	mov	#64,r4
	mov.l	@(8,r3),r3
	tst	r7,r6
	mov.w	@r13,r7
	add	r15,r4
	mov.w	@r3,r1
	shll16	r7
	extu.w	r1,r1
	or	r1,r7
	mov	r2,r3
	add	r7,r3
	mov.l	@(8,r4),r4
	mov	r3,r1
	movt	r8
	shlr16	r1
	mov.w	r1,@r13
	and	r5,r0
	shll2	r8
	mov.l	@(20,r15),r13
	or	r8,r0
	mov.w	r3,@r4
	and	r0,r5
	mov.l	r2,@(4,r10)
	mov	r3,r4
	mov.w	.L1524,r0
	xor	r7,r2
	mov.w	@r13,r1
	not	r2,r2
	xor	r7,r4
	tst	r3,r3
	and	r2,r4
	movt	r6
	and	r0,r1
	shll	r4
	movt	r8
	mov.w	r1,@r13
	cmp/hs	r7,r3
	shll2	r6
	add	r8,r8
	bt.s	.L528
	mov	#0,r0
	mov	#17,r0
.L528:
	shll	r3
	or	r0,r8
	movt	r0
	shll2	r0
	add	r0,r0
	or	r0,r5
	or	r5,r6
	mov	#-17,r5
	and	r5,r6
	mov	#-16,r0
	tst	r1,r1
	or	r6,r8
	and	r0,r8
	add	#-102,r9
	movt	r0
	shll2	r0
	cmp/pl	r9
	bt.s	.L2459
	or	r0,r8
	mov.w	.L2912,r1
	braf	r1
	nop
.L2912:
	.word .L859-.L2912
.L2459:
	mov.w	.L1510,r1
	mov	#1,r3
	mov.l	.L1511,r2
.L261:
	mov	#36,r7
.L2666:
	cmp/gt	r7,r9
	bt	.L2458
	mov.w	.L2913,r4
	braf	r4
	nop
.L2913:
	.word .L860-.L2913
.L2458:
	mov.l	.L1512,r0
	mov.w	@(30,r0),r0
	tst	#1,r0
	bt.s	.L2457
	mov	r0,r13
	mov.w	.L2914,r4
	braf	r4
	nop
.L2914:
	.word .L861-.L2914
.L2457:
	mov.l	.L1514,r1
	mov	#-32,r7
	mov.w	r0,@(2,r10)
	and	r8,r7
	mov.l	r1,@(32,r10)
	mov	#-1,r8
	mov.l	@(12,r10),r1
	exts.w	r13,r13
	mov.l	.L1514,r4
	swap.w	r1,r1
	mov	r1,r2
	shlr2	r2
	tst	r2,r2
	mov	r1,r0
	movt	r3
	tst	#2,r0
	negc	r8,r1
	mov	r1,r8
	shll2	r8
	mov.l	r2,@(12,r10)
	shll2	r8
	mov.l	.L1518,r2
	add	r1,r8
	add	r13,r4
	shll2	r3
	or	r7,r8
	cmp/hi	r2,r4
	bf.s	.L2456
	or	r3,r8
	mov.w	.L2915,r0
	braf	r0
	nop
.L2915:
	.word .L531-.L2915
.L2456:
	mov.l	.L1519,r3
	jsr	@r3
	nop
.L532:
	mov.l	.L1517,r4
	mov	r0,r14
	mov.l	.L1518,r7
	add	r13,r4
	cmp/hi	r7,r4
	bf.s	.L2455
	shll16	r14
	mov.w	.L2916,r0
	braf	r0
	nop
.L2916:
	.word .L533-.L2916
.L2455:
	mov.l	.L1519,r13
	jsr	@r13
	nop
.L534:
	or	r0,r14
	tst	r14,r14
	movt	r0
	mov.l	r14,@(4,r10)
	mov	#-16,r1
	shll	r14
	and	r8,r1
	movt	r8
	shll2	r8
	add	r8,r8
	add	#-54,r9
	shll2	r0
	or	r1,r8
	cmp/pl	r9
	bt.s	.L2454
	or	r0,r8
	mov.w	.L2917,r1
	braf	r1
	nop
.L2917:
	.word .L864-.L2917
.L2454:
	mov.w	.L1520,r1
	mov	#1,r3
	mov.l	.L1521,r2
.L259:
	mov	#22,r7
.L2665:
	cmp/gt	r7,r9
	bt.s	.L2453
	mov	r8,r0
	mov.w	.L2918,r4
	braf	r4
	nop
.L2918:
	.word .L865-.L2918
.L2453:
	mov	#4,r3
	tst	#4,r0
	bf.s	.L2452
	and	r8,r3
	mov.w	.L2919,r2
	braf	r2
	tst	#8,r0
.L2919:
	.word .L536-.L2919
.L2452:
	mov.w	.L1522,r1
	add	#-10,r9
	mov.l	.L1523,r2
	mov	#1,r3
.L262:
	mov	#72,r7
.L2667:
	cmp/gt	r7,r9
	bt.s	.L2451
	mov	#-16,r0
	mov.w	.L2920,r4
	braf	r4
	nop
.L2920:
	.word .L870-.L2920
.L2451:
	mov.l	@(36,r15),r3
	mov.l	@(32,r15),r2
	and	r8,r0
	mov.l	@(4,r10),r1
	mov	#0,r8
	mov.w	@r2,r6
	mov	r1,r7
	mov.w	@r3,r2
	shll16	r6
	extu.w	r2,r2
	or	r2,r6
	add	r6,r7
	mov.l	@(32,r15),r5
	mov	r7,r2
	shlr16	r2
	mov.w	r2,@r5
	xor	r6,r1
	mov.l	@(48,r15),r13
	not	r1,r1
	mov.w	r7,@r3
	tst	r7,r7
	mov.w	.L1524,r4
	movt	r3
	mov.w	@r13,r2
	shll2	r3
	and	r4,r2
	mov	r7,r4
	xor	r6,r4
	and	r1,r4
	shll	r4
	movt	r1
	mov.w	r2,@r13
	cmp/hs	r6,r7
	bra	.L1504
	add	r1,r1
	.align 1
.L1524:
	.short	511
.L1510:
	.short	621
.L1520:
	.short	8752
.L1522:
	.short	26374
.L1525:
	.align 2
.L1505:
	.long	61320
.L1506:
	.long	396242
.L1511:
	.long	396262
.L1512:
	.long	_board+40542
.L1514:
	.long	374390
.L1518:
	.long	1048575
.L1519:
	.long	_fr2.lto_priv.159
.L1517:
	.long	374392
.L1521:
	.long	396280
.L1523:
	.long	396284
.L1504:
	bt	.L544
	mov	#17,r8
.L544:
	shll	r7
	or	r8,r1
	movt	r8
	mov.l	.L1526,r6
	shll2	r8
	add	r8,r8
	or	r0,r8
	mov.w	@r11,r7
	or	r3,r8
	mov.w	@(2,r6),r0
	mov	#-17,r14
	extu.w	r7,r7
	tst	r2,r2
	and	r14,r8
	extu.w	r0,r13
	mov	#-16,r5
	or	r8,r1
	movt	r3
	mov	r7,r2
	sub	r13,r2
	shll2	r3
	and	r5,r1
	or	r3,r1
	mov.w	r0,@(2,r10)
	mov	r7,r3
	mov	r2,r0
	xor	r7,r0
	xor	r13,r3
	extu.w	r2,r6
	and	r0,r3
	swap.b	r3,r0
	tst	r6,r6
	movt	r4
	mov	#-1,r3
	tst	#128,r0
	negc	r3,r3
	swap.b	r2,r0
	tst	#128,r0
	mov	#-1,r2
	negc	r2,r2
	cmp/hi	r7,r13
	shll2	r2
	movt	r7
	add	r2,r2
	or	r7,r2
	add	r3,r3
	and	r5,r1
	or	r2,r3
	or	r3,r1
	shll2	r4
	or	r1,r4
	mov	r4,r8
	mov.w	.L1528,r0
	shll2	r8
	mov.w	.L1528,r1
	shll2	r8
	mov.l	@(52,r15),r7
	mov	#16,r13
	tst	r0,r6
	and	r13,r8
	and	r14,r4
	movt	r0
	and	r6,r1
	or	r4,r8
	add	#-92,r9
	and	r5,r8
	shll2	r0
	mov.w	r1,@r7
	cmp/pl	r9
	bt.s	.L2450
	or	r0,r8
	mov.w	.L2921,r1
	braf	r1
	nop
.L2921:
	.word .L875-.L2921
.L2450:
	mov.w	.L1529,r1
	mov	#1,r3
	mov.l	.L1530,r2
.L263:
	mov.l	@(60,r10),r4
.L2668:
	mov	r4,r0
	tst	#1,r0
	bt	.L2449
	mov.w	.L2922,r4
	braf	r4
	nop
.L2922:
	.word .L716-.L2922
.L2449:
	mov.l	.L1531,r6
	mov.w	.L1532,r7
	add	r4,r6
	cmp/hi	r7,r6
	bf	.L2448
	mov.w	.L2923,r4
	braf	r4
	nop
.L2923:
	.word .L717-.L2923
.L2448:
	shlr	r6
	mov.l	.L1533,r13
	mov	r6,r7
	add	r7,r7
	add	r13,r7
	mov.w	@(2,r7),r0
	tst	#1,r0
	bt	.L2447
	mov.w	.L2924,r4
	braf	r4
	nop
.L2924:
	.word .L718-.L2924
.L2447:
	mov.l	.L1534,r1
	add	#-16,r9
	mov.w	.L1535,r3
	add	r4,r1
	shlr	r1
	add	r3,r1
	add	r1,r1
	mov	r1,r0
	add	r3,r6
	mov.w	@(r0,r12),r7
	add	r6,r6
	mov	r6,r0
	extu.w	r7,r1
	mov.w	@(r0,r12),r7
	add	#4,r4
	shll16	r7
	cmp/pl	r9
	or	r1,r7
	mov.w	.L1536,r1
	bt.s	.L2446
	mov.l	r4,@(60,r10)
	mov.w	.L2925,r4
	braf	r4
	nop
.L2925:
	.word .L719-.L2925
.L2446:
	mov.l	.L1537,r2
	mov.w	.L2926,r3
	braf	r3
	mov	#1,r3
.L2926:
	.word .L2682-.L2926
	.align 1
.L1528:
	.short	511
.L1529:
	.short	621
.L1532:
	.short	16380
.L1535:
	.short	16400
.L1536:
	.short	20085
.L1538:
	.align 2
.L1526:
	.long	_board+40542
.L1530:
	.long	396310
.L1531:
	.long	-1654784
.L1533:
	.long	_board+32800
.L1534:
	.long	-1654782
.L1537:
	.long	396316
.L962:
	mov	#56,r0
	mov.l	.L1540,r1
	mov.w	@r2,r3
	extu.w	r3,r4
	mov	r4,r2
	add	#64,r2
	mov.l	r1,@(32,r10)
	mov	r2,r5
	mov	#-65,r1
	mov.w	r3,@(r0,r15)
	xor	r4,r1
	xor	r4,r5
	extu.w	r2,r7
	mov	#116,r0
	and	r5,r1
	mov.w	.L1541,r6
	tst	r7,r7
	mov	#-16,r3
	mov.l	@(r0,r15),r13
	swap.b	r1,r0
	and	r3,r8
	mov	#-1,r1
	movt	r3
	tst	#128,r0
	and	r7,r6
	negc	r1,r1
	cmp/hs	r4,r7
	mov.w	r6,@r13
	shll2	r3
	add	r1,r1
	bt.s	.L550
	mov	#0,r7
	mov	#17,r7
.L550:
	swap.b	r2,r0
	or	r7,r1
	tst	#128,r0
	mov	#-1,r7
	negc	r7,r7
	mov	#56,r0
	mov.w	@(r0,r15),r0
	shll2	r7
	add	r7,r7
	or	r7,r8
	mov.w	r0,@(14,r10)
	or	r8,r3
	mov.w	.L1542,r0
	mov	#-17,r8
	and	r8,r3
	mov.w	.L1543,r2
	or	r3,r1
	tst	r6,r6
	add	r4,r0
	mov.l	.L1551,r5
	mov	#-16,r14
	mov.l	.L1545,r4
	mov	r1,r13
	movt	r1
	and	r2,r0
	shll2	r1
	and	r14,r13
	or	r1,r13
	add	r0,r4
	jsr	@r5
	mov.w	r0,@(10,r10)
	mov.l	@(12,r15),r7
	mov	#-32,r1
	mov.w	@r11,r3
	and	r1,r13
	mov.w	@r7,r1
	exts.w	r0,r0
	extu.w	r1,r1
	shll16	r3
	or	r1,r3
	mov	r0,r4
	shll8	r4
	mov	r3,r2
	add	r4,r2
	tst	r4,r4
	movt	r6
	mov	r2,r1
	shll	r0
	movt	r0
	shlr16	r1
	mov.w	r1,@r11
	mov	r0,r1
	shll2	r1
	shll2	r1
	add	r0,r1
	or	r1,r13
	mov	r4,r1
	shll	r1
	movt	r0
	mov.l	r4,@r10
	mov	r2,r1
	xor	r3,r4
	shll2	r0
	not	r4,r4
	xor	r3,r1
	add	r0,r0
	tst	r2,r2
	and	r1,r4
	or	r0,r13
	shll2	r6
	mov.w	r2,@r7
	movt	r7
	shll	r4
	movt	r8
	or	r13,r6
	cmp/hs	r3,r2
	and	r6,r14
	shll2	r7
	add	r8,r8
	bt.s	.L555
	mov	#0,r0
	mov	#17,r0
.L555:
	shll	r2
	movt	r6
	shll2	r6
	mov.w	.L1546,r13
	add	r6,r6
	or	r6,r14
	or	r0,r8
	or	r14,r7
	mov	#-17,r0
	add	r13,r9
	and	r0,r7
	cmp/pl	r9
	bt.s	.L2445
	or	r7,r8
	mov.w	.L2927,r1
	braf	r1
	nop
.L2927:
	.word .L880-.L2927
.L2445:
	mov.l	.L1547,r1
	mov	#1,r3
	mov.l	.L1548,r2
.L268:
	mov	#106,r7
.L2671:
	cmp/gt	r7,r9
	bt.s	.L2444
	mov	#1,r13
	mov.w	.L2928,r4
	braf	r4
	nop
.L2928:
	.word .L881-.L2928
.L2444:
	mov.w	@(14,r10),r0
	mov	r0,r7
	mov.l	@(32,r10),r0
	add	r0,r7
	mov	r7,r4
	add	#2,r4
	mov	r4,r0
	tst	#1,r0
	bt.s	.L2443
	and	r4,r13
	mov.w	.L2929,r4
	braf	r4
	nop
.L2929:
	.word .L882-.L2929
.L2443:
	mov.l	.L1549,r5
	cmp/hi	r5,r4
	bf	.L556
	mov.w	.L2930,r6
	braf	r6
	nop
.L2930:
	.word .L988-.L2930
.L556:
	mov.l	.L1550,r6
	cmp/hi	r6,r4
	bf	.L2441
	mov.w	.L2931,r0
	braf	r0
	nop
.L2931:
	.word .L557-.L2931
.L2441:
	mov.l	.L1551,r7
	jsr	@r7
	nop
.L558:
	mov.l	@(32,r15),r3
	exts.w	r0,r2
	mov.l	@(36,r15),r5
	mov	r2,r1
	mov.w	@r3,r7
	shll8	r1
	mov.w	@r5,r3
	shll16	r7
	extu.w	r3,r3
	or	r3,r7
	mov	r7,r3
	add	r1,r3
	mov.l	@(32,r15),r5
	mov	r3,r6
	shlr16	r6
	mov.l	r1,@(4,r10)
	mov	r3,r4
	xor	r7,r1
	shll	r2
	mov	#-32,r0
	mov.w	r6,@r5
	not	r1,r1
	mov.l	@(36,r15),r6
	xor	r7,r4
	and	r0,r8
	and	r1,r4
	movt	r0
	tst	r3,r3
	movt	r2
	shll2	r0
	shll	r4
	movt	r1
	shll2	r0
	mov.w	r3,@r6
	cmp/hs	r7,r3
	or	r8,r0
	shll2	r2
	add	r1,r1
	bt.s	.L562
	mov	#0,r8
	mov	#17,r8
.L562:
	shll	r3
	or	r8,r1
	movt	r8
	shll2	r8
	add	r8,r8
	or	r0,r8
	or	r2,r8
	mov	#-17,r0
	and	r0,r8
	mov.w	.L1552,r0
	or	r1,r8
	mov.l	@(r0,r15),r7
	add	#4,r0
	mov.l	@(r0,r15),r0
	mov.w	@r7,r1
	tst	r0,r0
	extu.w	r1,r1
	mov	r1,r0
	bt.s	.L564
	shlr8	r0
	extu.b	r1,r0
.L564:
	tst	#128,r0
	mov	#-5,r1
	movt	r0
	and	r1,r8
	shll2	r0
	or	r0,r8
	bra	.L1539
	mov	#112,r2
	.align 1
.L1541:
	.short	511
.L1542:
	.short	128
.L1543:
	.short	508
.L1546:
	.short	-146
.L1552:
	.short	208
.L1553:
	.align 2
.L1540:
	.long	391756
.L1551:
	.long	_fr2.lto_priv.159
.L1545:
	.long	391758
.L1547:
	.long	53677
.L1548:
	.long	396516
.L1549:
	.long	1048574
.L1550:
	.long	1048575
.L1539:
	bt.s	.L2694
	mov.l	@(20,r15),r3
	mov.l	@(20,r15),r1
	mov	#-1,r2
	mov.w	@r1,r7
	extu.w	r7,r7
	mov	r7,r6
	add	#-4,r6
	extu.w	r6,r1
	tst	r1,r1
	mov.w	r1,@r3
	mov	r6,r1
	xor	r7,r1
	and	r7,r1
	swap.b	r1,r0
	movt	r3
	tst	#128,r0
	negc	r2,r2
	swap.b	r6,r0
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r1
	mov	#3,r6
	shll2	r1
	cmp/hs	r7,r6
	movt	r0
	add	r1,r1
	add	r2,r2
	or	r0,r1
	or	r2,r1
	mov	#-16,r2
	and	r2,r8
	or	r8,r1
	shll2	r3
	or	r3,r1
	mov	r1,r0
	shll2	r0
	shll2	r0
	mov	#-17,r8
	and	#16,r0
	and	r8,r1
	mov	r0,r8
	or	r1,r8
	mov	#126,r2
	mov.l	@(20,r15),r3
.L2694:
	mov	#-16,r0
	mov.w	.L1575,r4
	and	r0,r8
	mov.w	@r3,r1
	and	r4,r1
	tst	r1,r1
	bf.s	.L568
	mov.w	r1,@r3
	mov	#4,r13
.L568:
	sub	r2,r9
	cmp/pl	r9
	bt.s	.L2440
	or	r13,r8
	mov.w	.L2932,r1
	braf	r1
	nop
.L2932:
	.word .L890-.L2932
.L2440:
	mov.w	.L1556,r1
	mov	#1,r3
	mov.l	.L1557,r2
.L266:
	mov	#86,r7
.L2670:
	cmp/gt	r7,r9
	bt	.L2439
	mov.w	.L2933,r4
	braf	r4
	nop
.L2933:
	.word .L891-.L2933
.L2439:
	mov.w	.L1558,r5
	mov	#-16,r7
	mov.w	@r11,r1
	and	r8,r7
	mov.l	r5,@r10
	extu.w	r1,r1
	mov.w	.L1559,r5
	mov	#-1,r8
	mov.w	.L1576,r4
	and	r1,r5
	mov	r5,r2
	mov	r5,r0
	add	#-128,r2
	cmp/eq	r4,r5
	mov.w	r0,@(6,r10)
	swap.b	r2,r0
	movt	r3
	tst	#128,r0
	negc	r8,r8
	mov	#127,r2
	cmp/hs	r5,r2
	shll2	r8
	movt	r6
	add	r8,r8
	or	r6,r8
	shll2	r3
	or	r7,r8
	cmp/eq	r4,r5
	bt.s	.L2438
	or	r3,r8
	cmp/hi	r2,r5
	mov.l	r13,@-r15
	mov.w	.L2934,r13
	braf	r13
	mov.l	@r15+,r13
.L2934:
	.word .L570-.L2934
.L2438:
	mov.w	.L1561,r1
	add	#-50,r9
	mov.l	.L1562,r2
	mov	#1,r3
	mov.l	@(44,r10),r0
.L2689:
	mov	#1,r7
	tst	#1,r0
	bt.s	.L2437
	and	r0,r7
	mov.w	.L2935,r4
	braf	r4
	nop
.L2935:
	.word .L898-.L2935
.L2437:
	mov.l	.L1563,r6
	mov.w	.L1564,r5
	add	r0,r6
	cmp/hi	r5,r6
	bf	.L2436
	mov.w	.L2936,r4
	braf	r4
	nop
.L2936:
	.word .L899-.L2936
.L2436:
	mov.l	.L1565,r6
	mov	#-16,r3
	mov.w	.L1566,r13
	add	r6,r0
	shlr	r0
	add	r13,r0
	add	r0,r0
	mov.w	@(r0,r12),r2
	extu.w	r2,r2
	tst	r2,r2
	bf.s	.L577
	and	r8,r3
	mov	#4,r7
.L577:
	swap.b	r2,r0
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r8
	shll2	r8
	add	r8,r8
	or	r3,r8
	tst	r2,r2
	bt.s	.L2435
	or	r7,r8
	mov.w	.L2937,r7
	braf	r7
	mov	#22,r1
.L2937:
	.word .L901-.L2937
.L2435:
	mov.l	.L1567,r7
	mov	#20,r1
	sub	r1,r9
.L2690:
	cmp/pl	r9
	bt	.L2434
	mov.w	.L2938,r1
	braf	r1
	nop
.L2938:
	.word .L902-.L2938
.L2434:
	mov.l	.L1568,r1
	mov.l	.L1569,r2
	cmp/eq	r1,r7
	mov.w	.L1570,r1
	bf.s	.L270
	mov	#1,r3
	bra	.L271
	mov	#36,r7
.L270:
	mov.w	.L1571,r4
	cmp/gt	r4,r9
	bt	.L2433
	mov.w	.L2939,r4
	braf	r4
	mov	r7,r4
.L2939:
	.word .L904-.L2939
.L2433:
	mov.w	.L1572,r0
	mov	#-2,r1
	mov.l	.L1573,r5
	mov.l	@(r0,r15),r6
	mov	#-16,r0
	and	r0,r8
	mov.w	@r6,r2
	mov.w	.L1574,r0
	extu.w	r2,r2
	mov	r2,r3
	add	#1,r3
	mov.l	@(r0,r15),r13
	mov	r3,r0
	xor	r2,r0
	xor	r2,r1
	extu.w	r3,r6
	and	r0,r1
	mov.l	r5,@(32,r10)
	tst	r6,r6
	mov.w	.L1575,r5
	swap.b	r1,r0
	movt	r7
	mov	#-1,r1
	tst	#128,r0
	and	r6,r5
	negc	r1,r1
	cmp/hs	r2,r6
	mov.w	r5,@r13
	shll2	r7
	add	r1,r1
	bt.s	.L581
	mov	#0,r6
	mov	#17,r6
.L581:
	swap.b	r3,r0
	tst	#128,r0
	mov	#-1,r0
	negc	r0,r0
	shll2	r0
	add	r0,r0
	or	r0,r8
	or	r8,r7
	mov	#-17,r8
	and	r8,r7
	tst	r5,r5
	or	r6,r1
	or	r7,r1
	movt	r8
	mov	#-16,r13
	mov.w	.L1576,r0
	and	r13,r1
	shll2	r8
	mov.w	.L1578,r4
	or	r1,r8
	mov.w	.L1578,r1
	add	r2,r0
	and	r0,r4
	mov	r4,r0
	and	r1,r2
	mov.w	r0,@(10,r10)
	mov	r2,r0
	mov.l	.L1579,r1
	mov.l	.L1580,r2
	add	r1,r4
	jsr	@r2
	mov.w	r0,@(14,r10)
	mov.l	@(12,r15),r3
	exts.w	r0,r0
	mov.w	@r11,r7
	mov	r0,r4
	mov.w	@r3,r2
	shll2	r4
	extu.w	r2,r2
	shll16	r7
	or	r2,r7
	shll2	r4
	shll2	r4
	mov	r7,r3
	add	r4,r3
	tst	r4,r4
	movt	r6
	mov	r3,r2
	shll	r0
	movt	r0
	shlr16	r2
	mov.w	r2,@r11
	mov	r0,r2
	shll2	r2
	mov	#-32,r1
	shll2	r2
	add	r0,r2
	and	r8,r1
	or	r2,r1
	mov	r4,r2
	shll	r2
	bra	.L1554
	movt	r2
	.align 1
.L1575:
	.short	511
.L1556:
	.short	621
.L1558:
	.short	8192
.L1559:
	.short	480
.L1576:
	.short	128
.L1561:
	.short	26382
.L1564:
	.short	16372
.L1566:
	.short	16400
.L1570:
	.short	26184
.L1571:
	.short	150
.L1572:
	.short	164
.L1574:
	.short	204
.L1578:
	.short	508
.L1581:
	.align 2
.L1557:
	.long	396544
.L1562:
	.long	396568
.L1563:
	.long	-1654784
.L1565:
	.long	-1654774
.L1567:
	.long	396590
.L1568:
	.long	396662
.L1569:
	.long	396588
.L1573:
	.long	391756
.L1579:
	.long	391758
.L1580:
	.long	_fr2.lto_priv.159
.L1554:
	shll2	r2
	add	r2,r2
	mov.l	@(12,r15),r5
	or	r2,r1
	shll2	r6
	or	r1,r6
	and	r6,r13
	mov.l	@(28,r15),r6
	mov	r3,r1
	mov.w	r3,@r5
	xor	r7,r1
	mov.w	.L1589,r0
	tst	r3,r3
	mov.l	r4,@r10
	xor	r7,r4
	mov.w	@r6,r5
	not	r4,r4
	and	r1,r4
	movt	r14
	and	r0,r5
	shll	r4
	movt	r8
	mov.w	r5,@r6
	cmp/hs	r7,r3
	shll2	r14
	add	r8,r8
	bt.s	.L586
	mov	#0,r0
	mov	#17,r0
.L586:
	shll	r3
	movt	r6
	shll2	r6
	add	r6,r6
	or	r6,r13
	or	r13,r14
	mov.w	.L1583,r1
	mov	#-17,r13
	or	r0,r8
	and	r13,r14
	mov	#-16,r0
	tst	r5,r5
	or	r14,r8
	and	r0,r8
	add	r1,r9
	movt	r0
	shll2	r0
	cmp/pl	r9
	bt.s	.L2432
	or	r0,r8
	mov.w	.L2940,r1
	braf	r1
	nop
.L2940:
	.word .L910-.L2940
.L2432:
	mov.w	.L1590,r1
	mov	#1,r3
	mov.l	.L1585,r2
.L264:
	mov	#58,r7
.L2669:
	cmp/gt	r7,r9
	bt.s	.L2431
	mov	#1,r13
	mov.w	.L2941,r4
	braf	r4
	nop
.L2941:
	.word .L911-.L2941
.L2431:
	mov.w	@(14,r10),r0
	mov	r0,r7
	mov.l	@(32,r10),r0
	add	r0,r7
	mov	r7,r4
	add	#2,r4
	mov	r4,r0
	tst	#1,r0
	bt.s	.L2430
	and	r4,r13
	mov.w	.L2942,r4
	braf	r4
	nop
.L2942:
	.word .L912-.L2942
.L2430:
	mov.l	.L1586,r5
	cmp/hi	r5,r4
	bf	.L588
	bra	.L989
	nop
.L588:
	mov.l	.L1587,r6
	cmp/hi	r6,r4
	bf	.L2428
	bra	.L589
	nop
.L2428:
	mov.l	.L1588,r7
	jsr	@r7
	nop
.L590:
	mov.l	@(32,r15),r5
	exts.w	r0,r7
	mov.l	@(36,r15),r6
	mov	r7,r1
	mov.w	@r5,r3
	shll2	r1
	mov.w	@r6,r2
	shll16	r3
	extu.w	r2,r2
	or	r2,r3
	shll2	r1
	mov	r3,r2
	add	r1,r2
	mov	r2,r6
	shlr16	r6
	mov.w	r6,@r5
	shll	r7
	mov.l	@(36,r15),r5
	mov	#-32,r0
	and	r0,r8
	movt	r0
	mov.w	r2,@r5
	shll2	r0
	mov.l	@(48,r15),r5
	shll2	r0
	mov.l	r1,@(4,r10)
	or	r0,r8
	xor	r3,r1
	mov.w	.L1589,r0
	mov	r2,r4
	mov.w	@r5,r7
	not	r1,r1
	xor	r3,r4
	tst	r2,r2
	and	r1,r4
	movt	r6
	and	r0,r7
	shll	r4
	movt	r1
	mov.w	r7,@r5
	cmp/hs	r3,r2
	shll2	r6
	add	r1,r1
	bt.s	.L594
	mov	#0,r0
	mov	#17,r0
.L594:
	shll	r2
	or	r0,r1
	movt	r0
	shll2	r0
	add	r0,r0
	or	r0,r8
	or	r6,r8
	mov	#-17,r6
	and	r6,r8
	or	r1,r8
	mov	#-16,r0
	tst	r7,r7
	bf.s	.L595
	and	r0,r8
	mov	#4,r13
.L595:
	add	#-78,r9
	cmp/pl	r9
	bt.s	.L2427
	or	r13,r8
	mov.w	.L2943,r1
	braf	r1
	nop
.L2943:
	.word .L917-.L2943
.L2427:
	mov.w	.L1590,r1
	mov	#1,r3
	mov.l	.L1591,r2
.L273:
	mov.l	@(60,r10),r4
.L2674:
	mov	r4,r0
	tst	#1,r0
	bt	.L2426
	mov.w	.L2944,r4
	braf	r4
	nop
.L2944:
	.word .L720-.L2944
.L2426:
	mov.l	.L1592,r6
	mov.w	.L1593,r7
	add	r4,r6
	cmp/hi	r7,r6
	bf	.L2425
	mov.w	.L2945,r4
	braf	r4
	nop
.L2945:
	.word .L721-.L2945
.L2425:
	shlr	r6
	mov.l	.L1594,r13
	mov	r6,r7
	add	r7,r7
	add	r13,r7
	mov.w	@(2,r7),r0
	tst	#1,r0
	bt	.L2424
	mov.w	.L2946,r4
	braf	r4
	nop
.L2946:
	.word .L722-.L2946
.L2424:
	mov.l	.L1595,r1
	add	#-16,r9
	mov.w	.L1596,r3
	add	r4,r1
	shlr	r1
	add	r3,r1
	add	r1,r1
	mov	r1,r0
	add	r3,r6
	mov.w	@(r0,r12),r7
	add	r6,r6
	mov	r6,r0
	extu.w	r7,r1
	mov.w	@(r0,r12),r7
	add	#4,r4
	shll16	r7
	cmp/pl	r9
	or	r1,r7
	mov.w	.L1597,r1
	bt.s	.L2423
	mov.l	r4,@(60,r10)
	mov.w	.L2947,r4
	braf	r4
	nop
.L2947:
	.word .L723-.L2947
.L2423:
	mov.l	.L1598,r2
	mov.w	.L2948,r3
	braf	r3
	mov	#1,r3
.L2948:
	.word .L2682-.L2948
	.align 1
.L1589:
	.short	511
.L1583:
	.short	-170
.L1590:
	.short	621
.L1593:
	.short	16380
.L1596:
	.short	16400
.L1597:
	.short	20085
.L1599:
	.align 2
.L1585:
	.long	396636
.L1586:
	.long	1048574
.L1587:
	.long	1048575
.L1588:
	.long	_fr2.lto_priv.159
.L1591:
	.long	396654
.L1592:
	.long	-1654784
.L1594:
	.long	_board+32800
.L1595:
	.long	-1654782
.L1598:
	.long	396660
.L271:
.L2673:
	cmp/gt	r7,r9
	bt.s	.L2422
	mov	#-16,r0
	mov.w	.L2949,r4
	braf	r4
	nop
.L2949:
	.word .L918-.L2949
.L2422:
	and	r0,r8
	mov.w	.L1600,r0
	mov.w	.L1601,r1
	mov.l	@(r0,r15),r2
	add	#4,r0
	mov.l	@(r0,r15),r3
	mov.l	r1,@r10
	tst	r3,r3
	mov.w	@r2,r1
	extu.w	r1,r1
	mov	r1,r0
	bt.s	.L597
	shlr8	r0
	extu.b	r1,r0
.L597:
	tst	#16,r0
	movt	r0
	shll2	r0
	bf.s	.L2421
	or	r0,r8
	bra	.L599
	mov	#-32,r0
.L2421:
	add	#-38,r9
	cmp/pl	r9
	bt.s	.L2420
	mov	#1,r3
	mov.w	.L2950,r1
	braf	r1
	nop
.L2950:
	.word .L920-.L2950
.L2420:
	mov.w	.L1602,r1
	mov.l	.L1603,r2
.L274:
	mov	#24,r7
.L2675:
	cmp/gt	r7,r9
	bt.s	.L2419
	mov	#-16,r0
	mov.w	.L2951,r4
	braf	r4
	nop
.L2951:
	.word .L922-.L2951
.L2419:
	mov.l	@(12,r15),r7
	mov.w	@r11,r6
	and	r8,r0
	mov.w	@r7,r2
	shll16	r6
	mov.l	@r10,r1
	extu.w	r2,r2
	or	r2,r6
	mov	r1,r7
	add	r6,r7
	mov.l	@(12,r15),r13
	mov	r7,r2
	shlr16	r2
	mov.w	r2,@r11
	xor	r6,r1
	mov.l	@(28,r15),r5
	mov	r7,r4
	mov.w	r7,@r13
	not	r1,r1
	mov.w	.L1604,r13
	xor	r6,r4
	mov.w	@r5,r2
	tst	r7,r7
	and	r1,r4
	movt	r3
	and	r13,r2
	shll	r4
	movt	r1
	mov.w	r2,@r5
	cmp/hs	r6,r7
	shll2	r3
	add	r1,r1
	bt.s	.L602
	mov	#0,r8
	mov	#17,r8
.L602:
	shll	r7
	or	r8,r1
	movt	r8
	shll2	r8
	add	r8,r8
	or	r0,r8
	or	r3,r8
	mov	#-17,r0
	and	r0,r8
	tst	r2,r2
	mov	#-16,r0
	or	r1,r8
	and	r0,r8
	add	#-44,r9
	movt	r0
	shll2	r0
	cmp/pl	r9
	bt.s	.L2418
	or	r0,r8
	mov.w	.L2952,r1
	braf	r1
	nop
.L2952:
	.word .L925-.L2952
.L2418:
	mov.w	.L1605,r1
	mov	#1,r3
	mov.l	.L1606,r2
.L275:
	mov.l	@(60,r10),r4
.L2676:
	mov	r4,r0
	tst	#1,r0
	bt	.L2417
	bra	.L724
	nop
.L2417:
	mov.l	.L1607,r6
	mov.w	.L1608,r7
	add	r4,r6
	cmp/hi	r7,r6
	bf	.L2416
	bra	.L725
	nop
.L2416:
	shlr	r6
	mov.l	.L1609,r13
	mov	r6,r7
	add	r7,r7
	add	r13,r7
	mov.w	@(2,r7),r0
	tst	#1,r0
	bt	.L2415
	bra	.L726
	nop
.L2415:
	mov.l	.L1610,r1
	add	#-16,r9
	mov.w	.L1611,r3
	add	r4,r1
	shlr	r1
	add	r3,r1
	add	r1,r1
	mov	r1,r0
	add	r3,r6
	mov.w	@(r0,r12),r7
	add	r6,r6
	mov	r6,r0
	extu.w	r7,r1
	mov.w	@(r0,r12),r7
	add	#4,r4
	shll16	r7
	cmp/pl	r9
	or	r1,r7
	mov.w	.L1612,r1
	bt.s	.L2414
	mov.l	r4,@(60,r10)
	mov.w	.L2953,r4
	braf	r4
	nop
.L2953:
	.word .L727-.L2953
.L2414:
	mov.l	.L1613,r2
	mov.w	.L2954,r3
	braf	r3
	mov	#1,r3
.L2954:
	.word .L2682-.L2954
.L203:
	mov	#12,r7
.L2646:
	cmp/gt	r7,r9
	bt.s	.L2413
	mov	#88,r0
	bra	.L728
	nop
.L2413:
	mov.l	@(r0,r15),r1
	mov	#-16,r3
	mov.w	.L1614,r4
	and	r8,r3
	mov.w	@r1,r2
	mov	#-1,r1
	extu.w	r2,r2
	tst	r2,r2
	movt	r0
	tst	r4,r2
	negc	r1,r8
	shll2	r8
	add	r8,r8
	shll2	r0
	or	r3,r8
	tst	r2,r2
	bf.s	.L730
	or	r0,r8
	mov.l	.L1615,r4
	bra	.L353
	mov	#24,r1
	.align 1
.L1600:
	.short	196
.L1601:
	.short	16384
.L1602:
	.short	26114
.L1604:
	.short	511
.L1605:
	.short	621
.L1608:
	.short	16380
.L1611:
	.short	16400
.L1612:
	.short	20085
.L1614:
	.short	-32768
.L1616:
	.align 2
.L1603:
	.long	396674
.L1606:
	.long	396682
.L1607:
	.long	-1654784
.L1609:
	.long	_board+32800
.L1610:
	.long	-1654782
.L1613:
	.long	396688
.L1615:
	.long	395332
.L730:
	mov.l	.L1618,r4
	mov	#22,r1
.L353:
	sub	r1,r9
	cmp/pl	r9
	bt	.L2412
	bra	.L731
	mov	r4,r7
.L2412:
	mov.l	.L1618,r5
	mov.w	.L1619,r1
	cmp/eq	r5,r4
	mov.l	.L1620,r2
	bf.s	.L204
	mov	#1,r3
	bra	.L226
	nop
.L204:
	mov	#32,r7
.L2647:
	cmp/gt	r7,r9
	bf.s	.L2320
	mov	#1,r13
	mov.w	.L1621,r0
	mov.l	@(r0,r15),r6
	mov.w	@r6,r5
	mov.w	@(2,r6),r0
	shll16	r5
	extu.w	r0,r7
	mov	r5,r0
	or	r7,r0
	tst	#1,r0
	bf.s	.L2320
	and	r0,r13
	mov.l	.L1622,r5
	cmp/hi	r5,r0
	bf	.L354
	mov.l	.L1641,r6
	mov.w	.L1624,r7
	add	r6,r0
	cmp/hi	r7,r0
	bt	.L2320
.L354:
	mov.w	.L1625,r0
	mov.l	.L1643,r3
	mov.l	@(r0,r15),r0
	mov.w	@r0,r4
	mov.w	.L1627,r0
	shll16	r4
	mov.l	@(r0,r15),r2
	mov.w	@r2,r1
	extu.w	r1,r1
	or	r1,r4
	cmp/hi	r3,r4
	bt.s	.L355
	mov.l	r4,@(32,r10)
	mov.l	.L1644,r5
	jsr	@r5
	nop
	bra	.L356
	mov	r0,r3
.L355:
	mov.l	.L1641,r0
	mov.w	.L1642,r7
	add	r4,r0
	shlr	r0
	add	r7,r0
	add	r0,r0
	mov.w	@(r0,r12),r0
	extu.w	r0,r3
.L356:
	mov.l	@(32,r10),r1
	mov	#88,r0
	mov.l	@(r0,r15),r0
	add	#2,r1
	mov	#-16,r2
	mov.l	r1,@(32,r10)
	tst	r3,r3
	mov.w	r3,@r0
	bf.s	.L357
	and	r8,r2
	mov	#4,r13
.L357:
	swap.b	r3,r0
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r8
	shll2	r8
	add	r8,r8
	or	r2,r8
	tst	r3,r3
	bf.s	.L734
	or	r13,r8
	mov.l	.L1631,r4
	bra	.L358
	mov	#40,r1
.L734:
	mov.l	.L1633,r4
	mov	#42,r1
.L358:
	sub	r1,r9
	cmp/pl	r9
	bt	.L2411
	bra	.L735
	mov	r4,r7
.L2411:
	mov.l	.L1633,r1
	mov.l	.L1634,r2
	cmp/eq	r1,r4
	mov.w	.L1635,r1
	bt.s	.L207
	mov	#1,r3
.L198:
	mov	#24,r7
.L2644:
	cmp/gt	r7,r9
	bf.s	.L2320
	mov	#1,r13
	mov.l	@(32,r10),r14
	mov	r14,r0
	tst	#1,r0
	bf.s	.L2320
	and	r14,r13
	mov.l	.L1636,r5
	cmp/hi	r5,r14
	bf	.L359
	mov.l	.L1641,r7
	mov.w	.L1638,r0
	add	r14,r7
	cmp/hi	r0,r7
	bf	.L359
.L2320:
	bra	.L2638
	tst	r3,r3
.L359:
	mov.l	.L1643,r1
	cmp/hi	r1,r14
	bt	.L360
	mov.l	.L1644,r2
	jsr	@r2
	mov	r14,r4
	bra	.L361
	nop
.L360:
	mov.l	.L1641,r0
	mov.w	.L1642,r4
	add	r14,r0
	shlr	r0
	add	r4,r0
	add	r0,r0
	mov.w	@(r0,r12),r0
	extu.w	r0,r0
.L361:
	mov.l	.L1643,r5
	mov	r14,r4
	add	#2,r4
	mov	r0,r1
	cmp/hi	r5,r4
	bt.s	.L362
	shll16	r1
	mov.l	.L1644,r6
	jsr	@r6
	mov.l	r1,@r15
	bra	.L363
	mov.l	@r15,r1
	.align 1
.L1619:
	.short	26112
.L1621:
	.short	132
.L1624:
	.short	16382
.L1625:
	.short	180
.L1627:
	.short	184
.L1642:
	.short	16400
.L1635:
	.short	26118
.L1638:
	.short	16380
.L1645:
	.align 2
.L1618:
	.long	395530
.L1620:
	.long	395328
.L1622:
	.long	1048574
.L1641:
	.long	-1654784
.L1643:
	.long	1048575
.L1644:
	.long	_fr2.lto_priv.159
.L1631:
	.long	395342
.L1633:
	.long	395348
.L1634:
	.long	395340
.L1636:
	.long	1048572
.L362:
	mov.l	.L1670,r0
	mov.w	.L1671,r2
	add	r14,r0
	shlr	r0
	add	r2,r0
	add	r0,r0
	mov.w	@(r0,r12),r0
	extu.w	r0,r0
.L363:
	or	r0,r1
	mov.w	.L1648,r0
	mov	r1,r2
	shlr16	r2
	mov.l	@(r0,r15),r3
	add	#4,r0
	mov.l	@(r0,r15),r4
	tst	r1,r1
	mov.w	r2,@r3
	mov	#-16,r0
	mov.w	r1,@r4
	bf.s	.L364
	and	r8,r0
	mov	#4,r13
.L364:
	shll	r1
	movt	r8
	shll2	r8
	add	r8,r8
	add	#-34,r9
	or	r0,r8
	cmp/pl	r9
	or	r13,r8
	mov.l	.L1651,r2
	mov.w	.L1650,r1
	bf.s	.L2614
	mov	#1,r3
	bra	.L2646
	mov	#12,r7
.L2614:
	mov.l	.L1651,r4
	mov.l	.L1652,r7
	mov.w	.L2955,r0
	braf	r0
	mov	r1,r0
.L2955:
	.word .L2678-.L2955
.L207:
	mov	#80,r7
.L2649:
	cmp/gt	r7,r9
	bt.s	.L2410
	mov	#1,r13
	bra	.L739
	nop
.L2410:
	mov.l	@(32,r10),r14
	mov	r14,r0
	tst	#1,r0
	bt.s	.L2409
	and	r14,r13
	bra	.L740
	nop
.L2409:
	mov.l	.L1653,r4
	cmp/hi	r4,r14
	bf	.L365
	mov.l	.L1658,r7
	mov.w	.L1655,r6
	add	r14,r7
	cmp/hi	r6,r7
	bf	.L365
	bra	.L741
	nop
.L365:
	mov.l	.L1672,r7
	cmp/hi	r7,r14
	bt	.L366
	mov.l	.L1664,r1
	jsr	@r1
	mov	r14,r4
	bra	.L367
	nop
.L366:
	mov.l	.L1658,r0
	mov.w	.L1671,r3
	add	r14,r0
	shlr	r0
	add	r3,r0
	add	r0,r0
	mov.b	@(r0,r12),r0
	extu.b	r0,r0
.L367:
	mov.w	.L1662,r6
	mov	#64,r5
	add	r15,r5
	mov.l	@(36,r5),r5
	add	r15,r6
	mov.l	@(44,r6),r6
	mov	r14,r4
	add	#1,r4
	mov.w	@r5,r2
	tst	r6,r6
	mov.l	r4,@(32,r10)
	extu.w	r2,r2
	bt.s	.L368
	extu.w	r0,r1
	mov.w	.L1667,r7
	and	r7,r2
	bra	.L369
	or	r2,r1
.L368:
	extu.b	r1,r1
	extu.b	r2,r2
	swap.b	r1,r1
	or	r2,r1
.L369:
	mov.w	.L1662,r2
	tst	r0,r0
	mov.l	.L1672,r3
	add	r15,r2
	mov.l	@(48,r2),r2
	mov.w	r1,@r2
	mov	#-16,r2
	and	r8,r2
	movt	r1
	mov	#-1,r8
	tst	#128,r0
	negc	r8,r8
	shll2	r8
	add	r8,r8
	shll2	r1
	or	r2,r8
	cmp/hi	r3,r4
	bt.s	.L371
	or	r1,r8
	mov.l	.L1664,r5
	jsr	@r5
	nop
	bra	.L2683
	mov.l	@r10,r1
.L371:
	mov.l	.L1665,r0
	mov.w	.L1671,r7
	add	r14,r0
	shlr	r0
	add	r7,r0
	add	r0,r0
	mov.w	@(r0,r12),r1
	mov	r4,r0
	extu.w	r1,r1
	tst	#1,r0
	mov	r1,r0
	bt.s	.L372
	shlr8	r0
	extu.b	r1,r0
.L372:
	mov.l	@r10,r1
.L2683:
	tst	r0,r0
	mov.w	.L1667,r2
	mov	#-16,r3
	and	r8,r3
	and	r2,r1
	or	r0,r1
	movt	r2
	mov.l	r1,@r10
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r8
	shll2	r8
	add	r8,r8
	or	r3,r8
	mov.l	.L1672,r3
	mov	r14,r4
	add	#2,r4
	shll2	r2
	mov.l	r4,@(32,r10)
	cmp/hi	r3,r4
	bt.s	.L375
	or	r2,r8
	mov.l	.L1673,r5
	jsr	@r5
	nop
	bra	.L2684
	mov	r0,r1
.L375:
	mov.l	.L1670,r0
	mov.w	.L1671,r7
	add	r14,r0
	shlr	r0
	add	r7,r0
	add	r0,r0
	mov.w	@(r0,r12),r0
	extu.w	r0,r0
	mov	r0,r1
.L2684:
	mov.l	.L1672,r0
	mov	r14,r4
	add	#4,r4
	cmp/hi	r0,r4
	bt.s	.L377
	shll16	r1
	mov.l	.L1673,r2
	jsr	@r2
	mov.l	r1,@r15
	bra	.L378
	mov.l	@r15,r1
	.align 1
.L1671:
	.short	16400
.L1648:
	.short	180
.L1650:
	.short	24808
.L1655:
	.short	16374
.L1662:
	.short	188
.L1667:
	.short	-256
.L1674:
	.align 2
.L1670:
	.long	-1654782
.L1651:
	.long	395346
.L1652:
	.long	395324
.L1653:
	.long	1048566
.L1658:
	.long	-1654784
.L1672:
	.long	1048575
.L1664:
	.long	_fr1.lto_priv.158
.L1665:
	.long	-1654783
.L1673:
	.long	_fr2.lto_priv.159
.L377:
	mov.l	.L1675,r0
	mov.w	.L1684,r4
	add	r14,r0
	shlr	r0
	add	r4,r0
	add	r0,r0
	mov.w	@(r0,r12),r0
	extu.w	r0,r0
.L378:
	or	r1,r0
	mov.l	@(60,r15),r5
	mov	r0,r1
	mov.l	@(40,r15),r6
	shlr16	r1
	mov.w	r1,@r5
	tst	r0,r0
	movt	r3
	mov.w	r0,@r6
	mov	#-16,r1
	shll	r0
	and	r8,r1
	mov.l	.L1681,r7
	movt	r8
	mov	r14,r4
	shll2	r8
	add	#6,r4
	add	r8,r8
	shll2	r3
	or	r1,r8
	mov.l	r4,@(32,r10)
	cmp/hi	r7,r4
	bt.s	.L380
	or	r3,r8
	mov.l	.L1682,r1
	jsr	@r1
	nop
	bra	.L2685
	mov	#124,r5
.L380:
	mov.l	.L1679,r0
	mov.w	.L1684,r3
	add	r14,r0
	shlr	r0
	add	r3,r0
	add	r0,r0
	mov.w	@(r0,r12),r0
	extu.w	r0,r0
	mov	#124,r5
.L2685:
	add	r15,r5
	mov.l	@(32,r5),r5
	tst	r0,r0
	mov	#-16,r3
	mov.w	r0,@r5
	swap.b	r0,r0
	and	r3,r8
	movt	r1
	mov	#-1,r3
	tst	#128,r0
	negc	r3,r3
	mov.l	.L1681,r6
	mov	r14,r4
	shll2	r3
	add	#8,r4
	add	r3,r3
	shll2	r1
	or	r8,r3
	mov.l	r4,@(32,r10)
	cmp/hi	r6,r4
	bt.s	.L383
	or	r1,r3
	mov.l	.L1682,r7
	jsr	@r7
	mov.l	r3,@r15
	bra	.L384
	mov.l	@r15,r3
.L383:
	mov.l	.L1683,r0
	mov.w	.L1684,r2
	add	r14,r0
	shlr	r0
	add	r2,r0
	add	r0,r0
	mov.w	@(r0,r12),r0
	extu.w	r0,r0
.L384:
	mov	#124,r4
	add	r15,r4
	mov	#124,r5
	mov.l	@(36,r4),r4
	add	r15,r5
	add	#10,r14
	mov.l	@(52,r5),r5
	mov	r14,r1
	mov.w	r0,@r4
	tst	r0,r0
	shlr16	r1
	swap.b	r0,r0
	movt	r2
	mov.w	r1,@r5
	mov	#64,r6
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r0
	add	r15,r6
	mov	#-16,r8
	mov.l	@(40,r6),r6
	shll2	r0
	and	r8,r3
	add	r0,r0
	shll2	r2
	or	r3,r0
	or	r2,r0
	mov.l	r14,@(32,r10)
	tst	r14,r14
	mov.w	r14,@r6
	bf.s	.L386
	and	r8,r0
	mov	#4,r13
.L386:
	shll	r14
	movt	r8
	shll2	r8
	add	r8,r8
	add	#-96,r9
	or	r0,r8
	cmp/pl	r9
	bt.s	.L2407
	or	r13,r8
	bra	.L748
	nop
.L2407:
	mov.w	.L1685,r1
	mov	#1,r3
	mov.l	.L1686,r2
.L205:
	mov	#44,r7
.L2648:
	cmp/gt	r7,r9
	bt	.L2406
	bra	.L749
	nop
.L2406:
	mov.w	.L1687,r0
	mov.l	@(r0,r15),r7
	mov.w	@r7,r1
	mov	#-16,r7
	extu.w	r1,r1
	mov	r1,r3
	add	#-16,r3
	mov	r3,r2
	xor	r1,r2
	mov	r1,r0
	and	r1,r2
	cmp/eq	#16,r0
	swap.b	r2,r0
	movt	r6
	tst	#128,r0
	mov	#-1,r0
	negc	r0,r0
	mov	r0,r2
	swap.b	r3,r0
	tst	#128,r0
	mov	#-1,r0
	negc	r0,r0
	mov	#15,r3
	cmp/hs	r1,r3
	shll2	r0
	movt	r3
	add	r0,r0
	add	r2,r2
	or	r3,r0
	or	r2,r0
	and	r7,r8
	or	r0,r8
	mov	r1,r0
	shll2	r6
	cmp/eq	#16,r0
	bt.s	.L388
	or	r6,r8
	add	#-26,r9
	mov.w	.L1688,r1
	mov.l	.L1689,r2
	bra	.L208
	mov	#1,r3
.L388:
	mov.w	.L1690,r0
	mov.w	.L1691,r4
	mov.l	@(r0,r15),r1
	mov	r8,r0
	and	r7,r0
	mov.w	@r1,r2
	mov	#-1,r1
	extu.w	r2,r2
	tst	r2,r2
	movt	r3
	tst	r4,r2
	negc	r1,r8
	shll2	r8
	add	r8,r8
	shll2	r3
	or	r0,r8
	tst	r2,r2
	bt.s	.L390
	or	r3,r8
	add	#-46,r9
	cmp/pl	r9
	bt	.L2405
	bra	.L752
	nop
.L2405:
	mov.w	.L1692,r1
	mov.l	.L1693,r2
	bra	.L208
	mov	#1,r3
	.align 1
.L1684:
	.short	16400
.L1685:
	.short	11080
.L1687:
	.short	220
.L1688:
	.short	26124
.L1690:
	.short	224
.L1691:
	.short	-32768
.L1692:
	.short	26118
.L1694:
	.align 2
.L1675:
	.long	-1654780
.L1681:
	.long	1048575
.L1682:
	.long	_fr2.lto_priv.159
.L1679:
	.long	-1654778
.L1683:
	.long	-1654776
.L1686:
	.long	395366
.L1689:
	.long	395376
.L1693:
	.long	395382
.L390:
	mov	#96,r0
	mov.l	@(r0,r15),r5
	add	#76,r0
	mov.l	@(r0,r15),r6
	mov.w	@r5,r1
	tst	r6,r6
	extu.w	r1,r1
	mov	r1,r0
	bt.s	.L392
	shlr8	r0
	extu.b	r1,r0
.L392:
	mov	#-5,r3
	tst	#4,r0
	bf.s	.L393
	and	r3,r8
	mov	#4,r2
.L393:
	mov	#124,r7
	add	r15,r7
	mov.l	@(48,r7),r7
	or	r2,r8
	tst	r7,r7
	bt.s	.L394
	or	#4,r0
	mov.w	.L1711,r13
	and	r13,r1
	bra	.L395
	or	r1,r0
.L394:
	extu.b	r1,r1
	shll8	r0
	or	r1,r0
.L395:
	mov.w	.L1696,r1
	add	#-64,r9
	cmp/pl	r9
	add	r15,r1
	mov.l	@(40,r1),r1
	bt.s	.L2404
	mov.w	r0,@r1
	bra	.L753
	nop
.L2404:
	mov.w	.L1697,r1
	mov	#1,r3
	mov.l	.L1698,r2
.L208:
	mov	#20,r7
.L2650:
	cmp/gt	r7,r9
	bt.s	.L2403
	mov.l	@(44,r15),r0
	bra	.L754
	nop
.L2403:
	mov.l	@(40,r15),r2
	mov.w	@r2,r1
	tst	r0,r0
	extu.w	r1,r1
	mov	r1,r0
	bt.s	.L397
	shlr8	r0
	extu.b	r1,r0
.L397:
	tst	#64,r0
	mov	#-5,r3
	and	r8,r3
	movt	r8
	shll2	r8
	or	r3,r8
	mov.l	@(44,r15),r3
	mov	#64,r2
	and	r0,r2
	tst	r3,r3
	bt.s	.L399
	and	#191,r0
	mov.w	.L1711,r4
	and	r4,r1
	bra	.L400
	or	r1,r0
.L399:
	extu.b	r1,r1
	shll8	r0
	or	r1,r0
.L400:
	mov	#64,r5
	add	r15,r5
	mov.l	@(28,r5),r5
	tst	r2,r2
	bf.s	.L756
	mov.w	r0,@r5
	mov.l	.L1700,r7
	bra	.L401
	mov	#30,r1
.L756:
	mov.l	.L1702,r7
	mov	#28,r1
.L401:
	sub	r1,r9
	cmp/pl	r9
	bt	.L2402
	bra	.L927
	nop
.L2402:
	mov.l	.L1702,r6
	cmp/eq	r6,r7
	bf	.L2401
	bra	.L402
	mov	#32,r1
.L2401:
	mov.w	.L1703,r1
	mov.l	.L1704,r4
	bra	.L215
	mov	#1,r3
.L623:
	mov	r2,r4
.L215:
	mov	#20,r2
	cmp/gt	r2,r9
	bt.s	.L2400
	mov.l	@(44,r15),r0
	bra	.L758
	mov	r4,r2
.L2400:
	mov.l	@(40,r15),r7
	mov.w	@r7,r1
	tst	r0,r0
	extu.w	r1,r1
	mov	r1,r0
	bt.s	.L404
	shlr8	r0
	extu.b	r1,r0
.L404:
	tst	#32,r0
	mov	#-5,r3
	and	r8,r3
	movt	r8
	shll2	r8
	or	r3,r8
	mov.l	@(44,r15),r3
	mov	#32,r2
	and	r0,r2
	tst	r3,r3
	bt.s	.L406
	and	#223,r0
	mov.w	.L1711,r4
	and	r4,r1
	bra	.L407
	or	r1,r0
.L406:
	extu.b	r1,r1
	shll8	r0
	or	r1,r0
.L407:
	mov	#64,r5
	add	r15,r5
	mov.l	@(28,r5),r5
	tst	r2,r2
	bf.s	.L760
	mov.w	r0,@r5
	mov.l	.L1706,r7
	bra	.L408
	mov	#30,r1
.L760:
	mov.l	.L1708,r7
	mov	#28,r1
.L408:
	sub	r1,r9
	cmp/pl	r9
	bt	.L2399
	bra	.L761
	nop
.L2399:
	mov.l	.L1708,r6
	cmp/eq	r6,r7
	bf	.L2605
	bra	.L216
	nop
.L2605:
	mov.w	.L1709,r1
	mov.l	.L1710,r4
	bra	.L217
	mov	#1,r3
.L624:
	mov	r2,r4
.L217:
	mov	#20,r2
	cmp/gt	r2,r9
	bt.s	.L2398
	mov.l	@(44,r15),r0
	bra	.L762
	mov	r4,r2
.L2398:
	mov.l	@(40,r15),r7
	mov.w	@r7,r1
	tst	r0,r0
	extu.w	r1,r1
	mov	r1,r0
	bt.s	.L410
	shlr8	r0
	extu.b	r1,r0
.L410:
	tst	#16,r0
	mov	#-5,r3
	and	r8,r3
	movt	r8
	shll2	r8
	or	r3,r8
	mov.l	@(44,r15),r3
	mov	#16,r2
	and	r0,r2
	tst	r3,r3
	bt.s	.L412
	and	#239,r0
	mov.w	.L1711,r4
	and	r4,r1
	bra	.L413
	or	r1,r0
.L412:
	extu.b	r1,r1
	shll8	r0
	or	r1,r0
.L413:
	mov	#64,r5
	add	r15,r5
	mov.l	@(28,r5),r5
	tst	r2,r2
	bf.s	.L764
	mov.w	r0,@r5
	mov.l	.L1712,r7
	bra	.L414
	mov	#30,r1
	.align 1
.L1711:
	.short	-256
.L1696:
	.short	188
.L1697:
	.short	2285
.L1703:
	.short	26410
.L1709:
	.short	26388
.L1713:
	.align 2
.L1698:
	.long	395384
.L1700:
	.long	395440
.L1702:
	.long	395398
.L1704:
	.long	395396
.L1706:
	.long	395468
.L1708:
	.long	395448
.L1710:
	.long	395446
.L1712:
	.long	395496
.L764:
	mov.l	.L1741,r7
	mov	#28,r1
.L414:
	sub	r1,r9
	cmp/pl	r9
	bt	.L2397
	bra	.L765
	nop
.L2397:
	mov.l	.L1741,r6
	cmp/eq	r6,r7
	bt.s	.L220
	mov	#1,r3
	mov.w	.L1716,r1
	mov.l	.L1717,r4
.L230:
	mov	#20,r2
.L2652:
	cmp/gt	r2,r9
	bt.s	.L2396
	mov.l	@(44,r15),r0
	bra	.L766
	mov	r4,r2
.L2396:
	mov.l	@(40,r15),r7
	mov.w	@r7,r1
	tst	r0,r0
	extu.w	r1,r1
	mov	r1,r2
	bt.s	.L416
	shlr8	r2
	extu.b	r1,r2
.L416:
	mov	r2,r0
	tst	#128,r0
	mov.l	@(44,r15),r0
	mov	#-5,r7
	mov.w	.L1718,r3
	and	r8,r7
	mov.w	.L1719,r4
	movt	r8
	shll2	r8
	tst	r0,r0
	and	r2,r3
	or	r7,r8
	bt.s	.L418
	and	r4,r2
	add	#-127,r4
	and	r4,r1
	bra	.L419
	or	r2,r1
.L418:
	extu.b	r1,r1
	shll8	r2
	or	r2,r1
.L419:
	mov	#92,r0
	mov.l	@(r0,r15),r5
	tst	r3,r3
	bf.s	.L768
	mov.w	r1,@r5
	mov.l	.L1720,r4
	bra	.L420
	mov	#30,r1
.L768:
	mov.l	.L1745,r4
	mov	#28,r1
.L420:
	sub	r1,r9
	cmp/pl	r9
	bt	.L2395
	bra	.L769
	mov	r4,r7
.L2395:
	mov.l	.L1745,r6
	cmp/eq	r6,r4
	bt.s	.L228
	mov	#1,r3
	mov.w	.L1723,r1
	mov.l	.L1724,r2
	bra	.L226
	nop
.L209:
	cmp/gt	r7,r9
	bf	.L2344
.L606:
	mov.w	.L1725,r0
	mov.w	.L1726,r1
	mov.l	@(r0,r15),r10
	mov.l	.L1727,r2
	add	r10,r1
	mov	r1,r0
	add	r0,r0
	mov.w	@(r0,r2),r0
	extu.w	r0,r7
	mov.l	@(8,r15),r0
	tst	#1,r0
	bf	.L421
	mov.w	.L1728,r3
	mov	r7,r0
	and	r3,r0
	mov	#1,r3
	bra	.L422
	or	r0,r3
.L421:
	mov.w	.L1731,r3
	extu.b	r7,r0
	or	r0,r3
.L422:
	add	r1,r1
	mov	r1,r0
	mov.l	.L1730,r1
	mov.w	r3,@(r0,r2)
	mov.w	.L1731,r2
	mov.w	@(18,r1),r0
	extu.b	r0,r0
	or	r2,r0
	mov.w	r0,@(18,r1)
	mov	#58,r0
	mov.l	.L1744,r1
	mov.l	.L1733,r4
	mov.w	r0,@(22,r1)
	mov	#-16,r1
	and	r1,r8
	mov.l	.L1734,r7
	mov.w	.L1746,r1
	bra	.L278
	add	#-40,r9
.L216:
	mov.l	.L1744,r1
	mov	#58,r0
	mov.w	r0,@(22,r1)
	mov	#-16,r1
	and	r1,r8
	mov.l	.L1737,r4
	mov.w	.L1746,r1
	mov.l	.L1739,r7
	bra	.L278
	add	#-8,r9
.L220:
	mov.l	.L1744,r1
	mov	#58,r0
	mov.w	r0,@(22,r1)
	mov	#-16,r1
	and	r1,r8
	mov.l	.L1741,r4
	mov.w	.L1746,r1
	mov.l	.L1743,r7
	bra	.L278
	add	#-8,r9
.L228:
	mov.l	.L1744,r1
	mov	#45,r0
	mov.w	r0,@(22,r1)
	mov	#-16,r1
	and	r1,r8
	mov.l	.L1745,r4
	mov.w	.L1746,r1
	mov.l	.L1747,r7
	bra	.L278
	add	#-8,r9
	.align 1
.L1716:
	.short	26388
.L1718:
	.short	128
.L1719:
	.short	-129
.L1723:
	.short	26394
.L1725:
	.short	152
.L1726:
	.short	16400
.L1728:
	.short	-256
.L1731:
	.short	256
.L1746:
	.short	14908
.L1748:
	.align 2
.L1741:
	.long	395476
.L1717:
	.long	395474
.L1720:
	.long	395530
.L1745:
	.long	395504
.L1724:
	.long	395502
.L1727:
	.long	_board
.L1730:
	.long	_board+40574
.L1744:
	.long	_cpu
.L1733:
	.long	395410
.L1734:
	.long	395414
.L1737:
	.long	395448
.L1739:
	.long	395452
.L1743:
	.long	395480
.L1747:
	.long	395508
.L226:
	mov.w	.L1749,r5
	cmp/gt	r5,r9
	bt.s	.L2364
	mov	#88,r0
.L2344:
	bra	.L2638
	tst	r3,r3
.L2364:
	mov.l	@(r0,r15),r6
	add	#68,r0
	mov.l	@(r0,r15),r13
	add	#4,r0
	mov.w	@r6,r1
	mov.l	@(12,r15),r3
	add	#-1,r1
	mov.w	r1,@r6
	mov.w	@r13,r4
	mov.w	@r3,r2
	shll8	r4
	mov.w	@r11,r6
	extu.w	r2,r2
	mov.l	@(r0,r15),r0
	shll16	r6
	or	r2,r6
	mov	r4,r7
	add	r6,r7
	mov.w	@r0,r1
	mov	r7,r2
	mov	#-16,r0
	shlr16	r2
	and	r0,r8
	mov	#72,r0
	mov.w	r2,@r11
	shll8	r1
	mov.l	@(16,r15),r13
	tst	r7,r7
	mov.l	@(r0,r15),r0
	movt	r5
	mov.w	r7,@r3
	shll2	r5
	mov.w	@r13,r3
	mov.w	@r0,r2
	shll16	r3
	extu.w	r2,r2
	or	r2,r3
	mov	r1,r2
	add	r3,r2
	mov	r2,r0
	shlr16	r0
	mov.w	r0,@r13
	mov	#72,r0
	mov.l	@(r0,r15),r13
	mov	r7,r0
	mov.l	r4,@r10
	xor	r6,r4
	xor	r6,r0
	not	r4,r4
	and	r0,r4
	shll	r4
	movt	r4
	mov.l	r1,@(4,r10)
	cmp/hs	r6,r7
	mov.w	r2,@r13
	add	r4,r4
	bt.s	.L425
	mov	#0,r6
	mov	#17,r6
.L425:
	shll	r7
	or	r6,r4
	movt	r6
	shll2	r6
	add	r6,r6
	or	r6,r8
	or	r8,r5
	mov	#-17,r6
	and	r5,r6
	mov.l	@(20,r15),r5
	or	r4,r6
	mov	#-16,r4
	mov.w	.L1750,r0
	and	r4,r6
	xor	r3,r1
	mov	r2,r4
	mov.w	@r5,r7
	not	r1,r1
	xor	r3,r4
	tst	r2,r2
	and	r1,r4
	movt	r13
	and	r0,r7
	shll	r4
	movt	r8
	mov.w	r7,@r5
	cmp/hs	r3,r2
	shll2	r13
	add	r8,r8
	bt.s	.L428
	mov	#0,r0
	mov	#17,r0
.L428:
	shll	r2
	movt	r4
	shll2	r4
	add	r4,r4
	or	r4,r6
	or	r6,r13
	mov.w	.L1751,r1
	mov	#-17,r6
	or	r0,r8
	and	r6,r13
	mov	#-16,r0
	tst	r7,r7
	or	r13,r8
	and	r0,r8
	add	r1,r9
	movt	r0
	shll2	r0
	cmp/pl	r9
	bt.s	.L2394
	or	r0,r8
	bra	.L773
	nop
.L2394:
	mov.w	.L1752,r1
	mov	#1,r3
	mov.l	.L1753,r2
.L235:
	mov	#32,r7
.L2654:
	cmp/gt	r7,r9
	bt.s	.L2393
	mov	#60,r14
	bra	.L774
	nop
.L2393:
	mov.l	@(40,r15),r2
	mov.l	.L1757,r3
	add	#-50,r9
	mov.w	@r2,r1
	mov	#-16,r2
	mov	r1,r0
	and	r0,r14
	mov	r14,r0
	mov.w	r0,@(2,r10)
	mov	r1,r0
	tst	#60,r0
	mov.l	.L1755,r1
	and	r8,r2
	movt	r8
	shll2	r8
	mov	r14,r4
	add	r1,r4
	or	r2,r8
	jsr	@r3
	mov.l	r1,@(32,r10)
	mov.l	.L1756,r4
	mov	r0,r13
	mov.l	.L1757,r6
	add	r14,r4
	jsr	@r6
	shll16	r13
	or	r0,r13
	cmp/pl	r9
	bt.s	.L2392
	mov.l	r13,@(32,r10)
	bra	.L776
	nop
.L2392:
	mov.w	.L1758,r1
	mov	#1,r3
	mov.l	.L1759,r2
.L233:
	mov.l	@(32,r10),r7
.L2653:
	mov	r7,r0
	tst	#1,r0
	bt.s	.L2391
	add	#-8,r9
	bra	.L777
	add	#8,r9
.L2391:
	cmp/pl	r9
	mov.w	.L1760,r1
	bt	.L2390
	bra	.L778
	nop
.L2390:
	mov.l	.L1761,r2
	mov.w	.L2956,r3
	braf	r3
	mov	#1,r3
.L2956:
	.word .L2682-.L2956
.L435:
	mov.l	.L1762,r4
	mov.w	.L1763,r5
	add	r4,r0
	shlr	r0
	add	r5,r0
	add	r0,r0
	mov.w	@(r0,r12),r0
	mov.w	.L2957,r7
	braf	r7
	extu.w	r0,r0
.L2957:
	.word .L436-.L2957
.L985:
	mov.l	.L1764,r6
	mov.w	.L1765,r0
	add	r7,r6
	cmp/hi	r0,r6
	bf	.L2389
	bra	.L787
	nop
.L2389:
	mov.w	.L2958,r0
	braf	r0
	mov.l	@(44,r10),r0
.L2958:
	.word .L2686-.L2958
	.align 1
.L1749:
	.short	144
.L1750:
	.short	511
.L1751:
	.short	-164
.L1752:
	.short	621
.L1758:
	.short	8304
.L1760:
	.short	20176
.L1763:
	.short	16400
.L1765:
	.short	16382
.L1766:
	.align 2
.L1753:
	.long	395558
.L1757:
	.long	_fr2.lto_priv.159
.L1755:
	.long	395584
.L1756:
	.long	395586
.L1759:
	.long	395578
.L1761:
	.long	395582
.L1762:
	.long	-1263028
.L1764:
	.long	-1654782
.L443:
	mov.l	.L1785,r0
	mov.w	.L1790,r3
	add	r7,r0
	shlr	r0
	add	r3,r0
	add	r0,r0
	mov.w	@(r0,r12),r1
	mov.w	.L2959,r2
	braf	r2
	extu.w	r1,r0
.L2959:
	.word .L444-.L2959
.L446:
	mov.l	.L1769,r0
	add	r1,r0
	mov.w	.L1790,r1
	shlr	r0
	add	r1,r0
	add	r0,r0
	mov.w	@(r0,r12),r0
	mov.w	.L2960,r1
	braf	r1
	extu.w	r0,r3
.L2960:
	.word .L447-.L2960
.L792:
	mov.l	.L1771,r7
	sub	r1,r9
	mov.l	r13,@-r15
	mov.w	.L2961,r13
	braf	r13
	mov.l	@r15+,r13
.L2961:
	.word .L2687-.L2961
.L794:
	mov.w	.L1772,r1
	mov.l	.L1773,r2
	mov.w	.L2962,r6
	braf	r6
	mov	#24,r6
.L2962:
	.word .L2658-.L2962
.L455:
	mov.l	.L1785,r0
	mov.w	.L1790,r3
	add	r1,r0
	shlr	r0
	add	r3,r0
	add	r0,r0
	mov.w	@(r0,r12),r2
	mov.w	.L2963,r1
	braf	r1
	extu.w	r2,r2
.L2963:
	.word .L456-.L2963
.L482:
	mov	#-16,r0
	and	r0,r8
	neg	r4,r7
	tst	r7,r7
	bf.s	.L483
	mov.l	r7,@r10
	mov	#4,r6
.L483:
	mov	r7,r1
	shll	r1
	movt	r0
	mov	#-1,r2
	tst	r4,r4
	negc	r2,r2
	and	r7,r4
	shll	r4
	shll2	r0
	add	r0,r0
	movt	r1
	or	r0,r2
	add	r1,r1
	or	r1,r2
	or	r2,r8
	mov	r8,r1
	or	r6,r1
	mov	r1,r0
	shll2	r0
	shll2	r0
	add	#30,r3
	mov	#-17,r8
	and	#16,r0
	sub	r3,r9
	and	r8,r1
	cmp/pl	r9
	mov	r0,r8
	bt.s	.L2388
	or	r1,r8
	bra	.L819
	nop
.L2388:
	mov.w	.L1776,r1
	mov.l	.L1777,r2
	mov.w	.L2964,r7
	braf	r7
	mov	#1,r3
.L2964:
	.word .L247-.L2964
.L492:
	mov.l	.L1785,r0
	mov.w	.L1790,r7
	add	r1,r0
	shlr	r0
	add	r7,r0
	add	r0,r0
	mov.w	@(r0,r12),r0
	mov.w	.L2965,r1
	braf	r1
	extu.w	r0,r14
.L2965:
	.word .L493-.L2965
.L833:
	mov.l	.L1780,r7
	sub	r1,r9
	mov.l	r13,@-r15
	mov.w	.L2966,r13
	braf	r13
	mov.l	@r15+,r13
.L2966:
	.word .L2688-.L2966
.L506:
	add	#-44,r9
	mov.w	r0,@(22,r1)
	cmp/pl	r9
	mov	#-16,r1
	bt.s	.L2387
	and	r1,r8
	bra	.L838
	nop
.L2387:
	mov.w	.L1781,r1
	mov.l	.L1782,r2
	mov.w	.L2967,r6
	braf	r6
	mov	#1,r3
.L2967:
	.word .L256-.L2967
.L987:
	mov.l	.L1785,r6
	mov.w	.L1784,r5
	add	r7,r6
	cmp/hi	r5,r6
	bf	.L2386
	bra	.L846
	nop
.L2386:
	mov.w	.L2968,r6
	braf	r6
	nop
.L2968:
	.word .L513-.L2968
.L514:
	mov.l	.L1785,r0
	mov.w	.L1790,r2
	add	r7,r0
	shlr	r0
	add	r2,r0
	add	r0,r0
	mov.w	@(r0,r12),r0
	mov.w	.L2969,r6
	braf	r6
	extu.w	r0,r1
.L2969:
	.word .L515-.L2969
.L531:
	mov.l	.L1787,r0
	mov.w	.L1790,r5
	add	r13,r0
	shlr	r0
	add	r5,r0
	add	r0,r0
	mov.w	@(r0,r12),r0
	mov.w	.L2970,r4
	braf	r4
	extu.w	r0,r0
.L2970:
	.word .L532-.L2970
.L533:
	mov.l	.L1789,r0
	add	r0,r13
	mov.w	.L1790,r0
	shlr	r13
	add	r13,r0
	add	r0,r0
	mov.w	@(r0,r12),r0
	mov.w	.L2971,r1
	braf	r1
	extu.w	r0,r0
.L2971:
	.word .L534-.L2971
	.align 1
.L1790:
	.short	16400
.L1772:
	.short	26370
.L1776:
	.short	17536
.L1781:
	.short	14908
.L1784:
	.short	16382
.L1791:
	.align 2
.L1785:
	.long	-1654782
.L1769:
	.long	-1654772
.L1771:
	.long	395676
.L1773:
	.long	395672
.L1777:
	.long	395934
.L1780:
	.long	396142
.L1782:
	.long	396156
.L1787:
	.long	-1280394
.L1789:
	.long	-1280392
.L536:
	bt.s	.L537
	mov	#26,r2
	mov.l	@(12,r10),r4
	neg	r4,r7
	tst	r7,r7
	mov	r7,r2
	movt	r1
	shll	r2
	movt	r6
	mov	#-1,r2
	tst	r4,r4
	negc	r2,r2
	and	r7,r4
	shll2	r6
	shll	r4
	add	r6,r6
	movt	r0
	add	r0,r0
	or	r6,r2
	or	r0,r2
	mov	#-16,r0
	and	r0,r8
	or	r2,r8
	shll2	r1
	or	r8,r1
	mov	r1,r0
	shll2	r0
	shll2	r0
	mov	#-17,r8
	and	#16,r0
	and	r8,r1
	mov.l	r7,@(12,r10)
	mov	r0,r8
	or	r1,r8
	mov	#30,r2
.L537:
	mov.l	@(4,r10),r5
	mov	#-16,r7
	mov.l	@(12,r10),r1
	mov	r5,r6
	and	r8,r7
	add	r1,r6
	tst	r6,r6
	bf.s	.L539
	mov.l	r6,@(4,r10)
	mov	#4,r3
.L539:
	xor	r5,r1
	mov	r6,r4
	not	r1,r1
	xor	r5,r4
	and	r1,r4
	shll	r4
	movt	r8
	cmp/hs	r5,r6
	add	r8,r8
	bt.s	.L541
	mov	#0,r0
	mov	#17,r0
.L541:
	shll	r6
	movt	r1
	shll2	r1
	add	r1,r1
	or	r7,r1
	or	r8,r0
	or	r1,r3
	mov	#-17,r8
	sub	r2,r9
	and	r8,r3
	cmp/pl	r9
	mov	r0,r8
	bt.s	.L2385
	or	r3,r8
	bra	.L869
	nop
.L2385:
	mov.l	.L1792,r1
	mov.l	.L1793,r2
	mov.w	.L2972,r7
	braf	r7
	mov	#1,r3
.L2972:
	.word .L262-.L2972
.L988:
	mov.l	.L1805,r6
	mov.w	.L1804,r5
	add	r7,r6
	cmp/hi	r5,r6
	bf	.L2384
	bra	.L883
	nop
.L2384:
	mov.w	.L2973,r6
	braf	r6
	nop
.L2973:
	.word .L556-.L2973
.L557:
	mov.l	.L1805,r0
	mov.w	.L1806,r2
	add	r7,r0
	shlr	r0
	add	r2,r0
	add	r0,r0
	mov.w	@(r0,r12),r0
	mov.w	.L2974,r3
	braf	r3
	extu.w	r0,r0
.L2974:
	.word .L558-.L2974
.L570:
	bf.s	.L572
	mov	#102,r5
	mov.w	.L1798,r2
	mov	#106,r5
	mov.l	r2,@r10
.L572:
	shll16	r1
	mov.l	@(12,r15),r6
	mov	#-16,r0
	mov.l	@r10,r3
	and	r0,r8
	mov.w	@r6,r2
	extu.w	r2,r2
	or	r2,r1
	mov	r3,r2
	add	r1,r2
	mov.l	@(52,r15),r13
	mov	r2,r7
	shlr16	r7
	mov.w	r7,@r13
	xor	r1,r3
	mov.l	@(28,r15),r13
	mov	r2,r4
	mov.w	r2,@r6
	xor	r1,r4
	mov.w	.L1799,r0
	not	r3,r3
	mov.w	@r13,r7
	tst	r2,r2
	and	r3,r4
	movt	r6
	and	r0,r7
	shll	r4
	movt	r0
	mov.w	r7,@r13
	cmp/hs	r1,r2
	shll2	r6
	add	r0,r0
	bt.s	.L575
	mov	#0,r1
	mov	#17,r1
.L575:
	shll	r2
	or	r0,r1
	movt	r0
	shll2	r0
	add	r0,r0
	or	r0,r8
	or	r6,r8
	mov	#-17,r6
	and	r6,r8
	mov	#-16,r0
	tst	r7,r7
	or	r1,r8
	and	r0,r8
	sub	r5,r9
	movt	r0
	shll2	r0
	cmp/pl	r9
	bt.s	.L2383
	or	r0,r8
	bra	.L896
	nop
.L2383:
	mov.w	.L1800,r1
	mov	#1,r3
	mov.l	.L1801,r2
.L269:
	mov	#12,r7
.L2672:
	cmp/gt	r7,r9
	bf	.L2382
	mov.w	.L2975,r0
	braf	r0
	mov.l	@(44,r10),r0
.L2975:
	.word .L2689-.L2975
.L2382:
	bra	.L897
	nop
.L901:
	mov.l	.L1802,r7
	sub	r1,r9
	mov.l	r13,@-r15
	mov.w	.L2976,r13
	braf	r13
	mov.l	@r15+,r13
.L2976:
	.word .L2690-.L2976
.L989:
	mov.l	.L1805,r6
	mov.w	.L1804,r5
	add	r7,r6
	cmp/hi	r5,r6
	bf	.L2381
	bra	.L913
	nop
.L2381:
	bra	.L588
	nop
.L589:
	mov.l	.L1805,r0
	mov.w	.L1806,r2
	add	r7,r0
	shlr	r0
	add	r2,r0
	add	r0,r0
	mov.w	@(r0,r12),r0
	bra	.L590
	extu.w	r0,r0
.L599:
	mov.w	.L1807,r4
	add	#-42,r9
	and	r0,r8
	mov	#25,r5
	mov.l	r4,@r10
	cmp/pl	r9
	bt.s	.L2380
	or	r5,r8
	bra	.L921
	nop
.L2380:
	mov.w	.L1808,r1
	mov.l	.L1809,r2
	bra	.L274
	mov	#1,r3
.L638:
	mov.l	.L1811,r4
	bra	.L2638
	tst	r3,r3
.L639:
	mov.l	.L1811,r4
	bra	.L2638
	tst	r3,r3
.L641:
	mov.l	.L1813,r4
	bra	.L2638
	tst	r3,r3
.L642:
	mov.l	.L1813,r4
	bra	.L2638
	tst	r3,r3
.L643:
	mov.l	.L1815,r4
	bra	.L2638
	tst	r3,r3
.L644:
	mov.l	.L1815,r4
	bra	.L2638
	tst	r3,r3
.L645:
	mov.l	.L1817,r4
	bra	.L2638
	tst	r3,r3
.L646:
	mov.l	.L1817,r4
	bra	.L2638
	tst	r3,r3
.L656:
	mov.l	.L1819,r4
	bra	.L2638
	tst	r3,r3
.L657:
	mov.l	.L1819,r4
	bra	.L2638
	tst	r3,r3
.L667:
	mov.l	.L1821,r4
	bra	.L2638
	tst	r3,r3
.L668:
	mov.l	.L1821,r4
	bra	.L2638
	tst	r3,r3
.L677:
	bra	.L2638
	tst	r3,r3
.L682:
	bra	.L2638
	tst	r3,r3
.L688:
	mov.l	.L1826,r4
	bra	.L2638
	tst	r3,r3
.L689:
	mov.l	.L1826,r4
	bra	.L2638
	tst	r3,r3
.L690:
	mov.l	.L1826,r4
	bra	.L2638
	tst	r3,r3
.L691:
	mov.l	.L1826,r4
	bra	.L2638
	tst	r3,r3
.L692:
	mov.l	.L1826,r4
	bra	.L2638
	tst	r3,r3
.L696:
	bra	.L2638
	tst	r3,r3
.L699:
	mov.l	.L1827,r4
	bra	.L2638
	tst	r3,r3
.L704:
	mov.l	.L1830,r4
	bra	.L2638
	tst	r3,r3
.L705:
	mov.l	.L1830,r4
	bra	.L2638
	tst	r3,r3
.L706:
	mov.l	.L1830,r4
	bra	.L2638
	tst	r3,r3
.L708:
	mov.l	.L1833,r4
	bra	.L2638
	tst	r3,r3
.L709:
	mov.l	.L1833,r4
	bra	.L2638
	tst	r3,r3
.L710:
	mov.l	.L1833,r4
	bra	.L2638
	tst	r3,r3
	.align 1
.L1804:
	.short	16382
.L1806:
	.short	16400
.L1798:
	.short	-8192
.L1799:
	.short	511
.L1800:
	.short	621
.L1807:
	.short	-16384
.L1808:
	.short	17536
.L1834:
	.align 2
.L1792:
	.long	53891
.L1793:
	.long	396290
.L1805:
	.long	-1654782
.L1801:
	.long	396578
.L1802:
	.long	396662
.L1809:
	.long	396676
.L1811:
	.long	394528
.L1813:
	.long	394540
.L1815:
	.long	394630
.L1817:
	.long	396160
.L1819:
	.long	394564
.L1821:
	.long	394614
.L1826:
	.long	394694
.L1827:
	.long	394726
.L1830:
	.long	395686
.L1833:
	.long	395946
.L712:
	mov.l	.L1931,r4
	bra	.L2638
	tst	r3,r3
.L713:
	mov.l	.L1931,r4
	bra	.L2638
	tst	r3,r3
.L714:
	mov.l	.L1931,r4
	bra	.L2638
	tst	r3,r3
.L716:
	mov.l	.L2013,r4
	bra	.L2638
	tst	r3,r3
.L717:
	mov.l	.L2013,r4
	bra	.L2638
	tst	r3,r3
.L718:
	mov.l	.L2013,r4
	bra	.L2638
	tst	r3,r3
.L720:
	mov.l	.L1933,r4
	bra	.L2638
	tst	r3,r3
.L721:
	mov.l	.L1933,r4
	bra	.L2638
	tst	r3,r3
.L722:
	mov.l	.L1933,r4
	bra	.L2638
	tst	r3,r3
.L724:
	mov.l	.L1934,r4
	bra	.L2638
	tst	r3,r3
.L725:
	mov.l	.L1934,r4
	bra	.L2638
	tst	r3,r3
.L726:
	mov.l	.L1934,r4
	bra	.L2638
	tst	r3,r3
.L728:
	mov.l	.L1901,r4
	bra	.L2638
	tst	r3,r3
.L739:
	mov.l	.L1850,r4
	bra	.L2638
	tst	r3,r3
.L740:
	mov.l	.L1850,r4
	bra	.L2638
	tst	r3,r3
.L741:
	mov.l	.L1850,r4
	bra	.L2638
	tst	r3,r3
.L749:
	mov.l	.L1941,r4
	bra	.L2638
	tst	r3,r3
.L754:
	mov.l	.L1947,r4
	bra	.L2638
	tst	r3,r3
.L758:
	bra	.L178
	mov	r7,r4
.L762:
	bra	.L178
	mov	r7,r4
.L766:
	bra	.L178
	mov	r7,r4
.L774:
	mov.l	.L1956,r4
	bra	.L2638
	tst	r3,r3
.L777:
	mov.l	.L1960,r4
	bra	.L2638
	tst	r3,r3
.L785:
	mov.l	.L1963,r4
	bra	.L2638
	tst	r3,r3
.L786:
	mov.l	.L1963,r4
	bra	.L2638
	tst	r3,r3
.L787:
	mov.l	.L1963,r4
	bra	.L2638
	tst	r3,r3
.L788:
	mov.l	.L1963,r4
	bra	.L2638
	tst	r3,r3
.L789:
	mov.l	.L1963,r4
	bra	.L2638
	tst	r3,r3
.L797:
	bra	.L2638
	tst	r3,r3
.L806:
	mov.l	.L1974,r4
	bra	.L2638
	tst	r3,r3
.L813:
	mov.l	.L1977,r4
	bra	.L2638
	tst	r3,r3
.L814:
	mov.l	.L1977,r4
	bra	.L2638
	tst	r3,r3
.L815:
	mov.l	.L1977,r4
	bra	.L2638
	tst	r3,r3
.L820:
	mov.l	.L1983,r4
	bra	.L2638
	tst	r3,r3
.L831:
	mov.l	.L1989,r4
	bra	.L2638
	tst	r3,r3
.L844:
	mov.l	.L1998,r4
	bra	.L2638
	tst	r3,r3
.L845:
	mov.l	.L1998,r4
	bra	.L2638
	tst	r3,r3
.L846:
	mov.l	.L1998,r4
	bra	.L2638
	tst	r3,r3
.L853:
	mov.l	.L2001,r4
	bra	.L2638
	tst	r3,r3
.L860:
	mov.l	.L2004,r4
	bra	.L2638
	tst	r3,r3
.L861:
	mov.l	.L2004,r4
	bra	.L2638
	tst	r3,r3
.L865:
	mov.l	.L2007,r4
	bra	.L2638
	tst	r3,r3
.L870:
	mov.l	.L2010,r4
	bra	.L2638
	tst	r3,r3
.L881:
	mov.l	.L2016,r4
	bra	.L2638
	tst	r3,r3
.L882:
	mov.l	.L2016,r4
	bra	.L2638
	tst	r3,r3
.L883:
	mov.l	.L2016,r4
	bra	.L2638
	tst	r3,r3
.L891:
	mov.l	.L2019,r4
	bra	.L2638
	tst	r3,r3
.L897:
	mov.l	.L2022,r4
	bra	.L2638
	tst	r3,r3
.L898:
	mov.l	.L2022,r4
	bra	.L2638
	tst	r3,r3
.L899:
	mov.l	.L2022,r4
	bra	.L2638
	tst	r3,r3
.L904:
	bra	.L2638
	tst	r3,r3
.L911:
	mov.l	.L1883,r4
	bra	.L2638
	tst	r3,r3
.L912:
	mov.l	.L1883,r4
	bra	.L2638
	tst	r3,r3
.L913:
	mov.l	.L1883,r4
	bra	.L2638
	tst	r3,r3
.L918:
	mov.l	.L1884,r4
	bra	.L2638
	tst	r3,r3
.L922:
	mov.l	.L1885,r4
.L178:
	tst	r3,r3
.L2638:
	bf	.L2379
	bra	.L164
	mov	r3,r5
.L2379:
	bra	.L2691
	mov	r4,r7
.L629:
	mov.w	.L1892,r1
	mov.l	.L1887,r7
	bra	.L2678
	mov	r1,r0
.L630:
	mov.w	.L1892,r1
	mov.l	.L1889,r7
	bra	.L2678
	mov	r1,r0
.L631:
	mov.w	.L1892,r1
	mov.l	.L1891,r7
	bra	.L2678
	mov	r1,r0
.L632:
	mov.w	.L1892,r1
	mov.l	.L1893,r7
	bra	.L2678
	mov	r1,r0
.L634:
	mov.w	.L1894,r1
	mov.l	.L1928,r7
	bra	.L2678
	mov	r1,r0
.L637:
	mov.w	.L1896,r1
	mov.l	.L1897,r4
	mov.l	.L1900,r7
	bra	.L2678
	mov	r1,r0
.L640:
	mov.w	.L1899,r1
	mov.l	.L1900,r4
	mov.l	.L1901,r7
	bra	.L2678
	mov	r1,r0
.L649:
	mov.w	.L1902,r1
	mov.l	.L1903,r4
	bra	.L2678
	mov	r1,r0
.L661:
	mov.l	.L1904,r4
	mov.l	.L1907,r7
	bra	.L2678
	mov	r1,r0
.L666:
	mov.l	.L1906,r4
	mov.l	.L1907,r7
	bra	.L2678
	mov	r1,r0
.L672:
	mov.w	.L1908,r1
	mov.l	.L1909,r4
	mov.l	.L1910,r7
	bra	.L2678
	mov	r1,r0
.L676:
	mov.w	.L1911,r1
	mov.l	.L1912,r4
	bra	.L2678
	mov	r1,r0
.L680:
	mov.w	.L1913,r1
	mov.l	.L1914,r4
	bra	.L2678
	mov	r1,r0
.L685:
	mov.w	.L1942,r1
	mov.l	.L1916,r4
	bra	.L2678
	mov	r1,r0
.L687:
	mov.l	.L1917,r1
	mov.l	.L1918,r4
	mov.l	.L1919,r7
	bra	.L2678
	mov	r1,r0
.L695:
	mov.w	.L1920,r1
	mov.l	.L1921,r4
	bra	.L2678
	mov	r1,r0
.L697:
	mov.w	.L1922,r1
	mov.l	.L1923,r4
	mov.l	.L1927,r7
	bra	.L2678
	mov	r1,r0
.L698:
	mov.w	.L1925,r1
	mov.l	.L1926,r4
	mov.l	.L1927,r7
	bra	.L2678
	mov	r1,r0
.L703:
	mov.l	.L1928,r4
	bra	.L2678
	mov	r1,r0
.L707:
	mov.l	.L1971,r4
	bra	.L2678
	mov	r1,r0
.L711:
	mov.l	.L1986,r4
	bra	.L2678
	mov	r1,r0
.L715:
	mov.l	.L1931,r4
	bra	.L2678
	mov	r1,r0
.L719:
	mov.l	.L2013,r4
	bra	.L2678
	mov	r1,r0
.L723:
	mov.l	.L1933,r4
	bra	.L2678
	mov	r1,r0
.L727:
	mov.l	.L1934,r4
	bra	.L2678
	mov	r1,r0
.L731:
	mov.w	.L1935,r1
	mov.l	.L1936,r4
	bra	.L2678
	mov	r1,r0
.L735:
	mov.w	.L1942,r1
	mov.l	.L1938,r4
	bra	.L2678
	mov	r1,r0
.L748:
	mov.w	.L1939,r1
	mov.l	.L1940,r4
	mov.l	.L1941,r7
	bra	.L2678
	mov	r1,r0
.L752:
	mov.w	.L1942,r1
	mov.l	.L1943,r4
	mov.l	.L1947,r7
	bra	.L2678
	mov	r1,r0
.L753:
	mov.w	.L1945,r1
	mov.l	.L1946,r4
	mov.l	.L1947,r7
	bra	.L2678
	mov	r1,r0
.L761:
	mov.w	.L1950,r1
	mov.l	.L1949,r4
	bra	.L2678
	mov	r1,r0
.L765:
	mov.w	.L1950,r1
	mov.l	.L1951,r4
	bra	.L2678
	mov	r1,r0
.L769:
	mov.w	.L1952,r1
	mov.l	.L1953,r4
	bra	.L2678
	mov	r1,r0
.L773:
	mov.w	.L2020,r1
	mov.l	.L1955,r4
	mov.l	.L1956,r7
	bra	.L2678
	mov	r1,r0
.L776:
	mov.w	.L1957,r1
	mov.l	.L1958,r4
	mov.l	.L1960,r7
	bra	.L2678
	mov	r1,r0
.L778:
	mov.l	.L1960,r4
	bra	.L2678
	mov	r1,r0
.L784:
	mov.w	.L2020,r1
	mov.l	.L1962,r4
	mov.l	.L1963,r7
	bra	.L2678
	mov	r1,r0
.L793:
	mov.w	.L1964,r1
	mov.l	.L1965,r4
	bra	.L2678
	mov	r1,r0
.L796:
	mov.l	.L1966,r1
	mov.l	.L1967,r4
	mov.l	.L1968,r7
	bra	.L2678
	mov	r1,r0
.L800:
	mov.w	.L2020,r1
	mov.l	.L1970,r4
	mov.l	.L1971,r7
	bra	.L2678
	mov	r1,r0
.L805:
	mov.w	.L2020,r1
	mov.l	.L1973,r4
	mov.l	.L1974,r7
	bra	.L2678
	mov	r1,r0
.L812:
	mov.w	.L2020,r1
	mov.l	.L1976,r4
	mov.l	.L1977,r7
	bra	.L2678
	mov	r1,r0
.L817:
	mov.w	.L1978,r1
	mov.l	.L1979,r4
	mov.l	.L1983,r7
	bra	.L2678
	mov	r1,r0
.L819:
	mov.w	.L1981,r1
	mov.l	.L1982,r4
	mov.l	.L1983,r7
	bra	.L2678
	mov	r1,r0
.L823:
	mov.w	.L2020,r1
	mov.l	.L1985,r4
	mov.l	.L1986,r7
	bra	.L2678
	mov	r1,r0
.L830:
	mov.w	.L2020,r1
	mov.l	.L1988,r4
	mov.l	.L1989,r7
	bra	.L2678
	mov	r1,r0
.L837:
	mov.w	.L1990,r1
	mov.l	.L1991,r4
	mov.l	.L1995,r7
	bra	.L2678
	mov	r1,r0
.L838:
	mov.w	.L1993,r1
	mov.l	.L1994,r4
	mov.l	.L1995,r7
	bra	.L2678
	mov	r1,r0
.L843:
	mov.l	.L1996,r1
	mov.l	.L1997,r4
	mov.l	.L1998,r7
	bra	.L2678
	mov	r1,r0
.L852:
	mov.l	.L1999,r1
	mov.l	.L2000,r4
	mov.l	.L2001,r7
	bra	.L2678
	mov	r1,r0
.L859:
	mov.w	.L2020,r1
	mov.l	.L2003,r4
	mov.l	.L2004,r7
	bra	.L2678
	mov	r1,r0
.L864:
	mov.w	.L2005,r1
	mov.l	.L2006,r4
	mov.l	.L2007,r7
	bra	.L2678
	mov	r1,r0
.L869:
	mov.l	.L2008,r1
	mov.l	.L2009,r4
	mov.l	.L2010,r7
	bra	.L2678
	mov	r1,r0
.L875:
	mov.w	.L2020,r1
	mov.l	.L2012,r4
	mov.l	.L2013,r7
	bra	.L2678
	mov	r1,r0
.L880:
	mov.l	.L2014,r1
	mov.l	.L2015,r4
	mov.l	.L2016,r7
	bra	.L2678
	mov	r1,r0
.L890:
	mov.w	.L2020,r1
	mov.l	.L2018,r4
	mov.l	.L2019,r7
	bra	.L2678
	mov	r1,r0
.L896:
	mov.w	.L2020,r1
	mov.l	.L2021,r4
	mov.l	.L2022,r7
	bra	.L2678
	mov	r1,r0
	.align 1
.L1892:
	.short	20081
.L1894:
	.short	6983
.L1896:
	.short	14189
.L1899:
	.short	20154
.L1902:
	.short	26374
.L1908:
	.short	12845
.L1911:
	.short	26368
.L1913:
	.short	26138
.L1942:
	.short	26118
.L1920:
	.short	26120
.L1922:
	.short	24582
.L1925:
	.short	7036
.L1935:
	.short	26112
.L1939:
	.short	11080
.L1945:
	.short	2285
.L1950:
	.short	26388
.L1952:
	.short	26394
.L2020:
	.short	621
.L1957:
	.short	8304
.L1964:
	.short	26370
.L1978:
	.short	26114
.L1981:
	.short	17536
.L1990:
	.short	26116
.L1993:
	.short	14908
.L2005:
	.short	8752
.L2023:
	.align 2
.L1931:
	.long	396166
.L2013:
	.long	396316
.L1933:
	.long	396660
.L1934:
	.long	396688
.L1901:
	.long	395324
.L1850:
	.long	395348
.L1941:
	.long	395370
.L1947:
	.long	395390
.L1956:
	.long	395564
.L1960:
	.long	395582
.L1963:
	.long	395660
.L1974:
	.long	395876
.L1977:
	.long	395916
.L1983:
	.long	395936
.L1989:
	.long	396132
.L1998:
	.long	396230
.L2001:
	.long	396244
.L2004:
	.long	396268
.L2007:
	.long	396284
.L2010:
	.long	396292
.L2016:
	.long	396520
.L2019:
	.long	396550
.L2022:
	.long	396584
.L1883:
	.long	396642
.L1884:
	.long	396662
.L1885:
	.long	396678
.L1887:
	.long	395440
.L1889:
	.long	395468
.L1891:
	.long	395496
.L1893:
	.long	395530
.L1928:
	.long	394758
.L1897:
	.long	394522
.L1900:
	.long	394528
.L1903:
	.long	394538
.L1904:
	.long	394584
.L1907:
	.long	394614
.L1906:
	.long	394610
.L1909:
	.long	394626
.L1910:
	.long	394630
.L1912:
	.long	394642
.L1914:
	.long	394666
.L1916:
	.long	394686
.L1917:
	.long	53756
.L1918:
	.long	394688
.L1919:
	.long	394694
.L1921:
	.long	394710
.L1923:
	.long	394718
.L1927:
	.long	394726
.L1926:
	.long	394720
.L1971:
	.long	395686
.L1986:
	.long	395946
.L1936:
	.long	395328
.L1938:
	.long	395340
.L1940:
	.long	395366
.L1943:
	.long	395382
.L1946:
	.long	395384
.L1949:
	.long	395446
.L1951:
	.long	395474
.L1953:
	.long	395502
.L1955:
	.long	395558
.L1958:
	.long	395578
.L1962:
	.long	395654
.L1965:
	.long	395672
.L1966:
	.long	57993
.L1967:
	.long	395674
.L1968:
	.long	395676
.L1970:
	.long	395680
.L1973:
	.long	395870
.L1976:
	.long	395910
.L1979:
	.long	395932
.L1982:
	.long	395934
.L1985:
	.long	395940
.L1988:
	.long	396126
.L1991:
	.long	396154
.L1995:
	.long	396160
.L1994:
	.long	396156
.L1996:
	.long	59145
.L1997:
	.long	396228
.L1999:
	.long	61320
.L2000:
	.long	396242
.L2003:
	.long	396262
.L2006:
	.long	396280
.L2008:
	.long	53891
.L2009:
	.long	396290
.L2012:
	.long	396310
.L2014:
	.long	53677
.L2015:
	.long	396516
.L2018:
	.long	396544
.L2021:
	.long	396578
.L902:
	mov.w	.L2024,r1
	mov.l	.L2025,r4
	bra	.L2678
	mov	r1,r0
.L910:
	mov.w	.L2038,r1
	mov.l	.L2027,r4
	mov.l	.L2028,r7
	bra	.L2678
	mov	r1,r0
.L917:
	mov.w	.L2038,r1
	mov.l	.L2030,r4
	mov.l	.L2031,r7
	bra	.L2678
	mov	r1,r0
.L920:
	mov.w	.L2032,r1
	mov.l	.L2033,r4
	mov.l	.L2037,r7
	bra	.L2678
	mov	r1,r0
.L921:
	mov.w	.L2035,r1
	mov.l	.L2036,r4
	mov.l	.L2037,r7
	bra	.L2678
	mov	r1,r0
.L925:
	mov.w	.L2038,r1
	mov.l	.L2039,r4
	mov.l	.L2040,r7
	bra	.L2678
	mov	r1,r0
.L402:
	cmp/gt	r1,r9
	bf	.L927
	bra	.L606
	nop
.L927:
	mov.w	.L2041,r1
	mov.l	.L2042,r4
	bra	.L2678
	mov	r1,r0
.L303:
	mov	#72,r3
	cmp/gt	r3,r9
	bf.s	.L929
	mov	#1,r3
	mov.w	.L2977,r10
	braf	r10
	nop
.L2977:
	.word .L608-.L2977
.L929:
	mov	r4,r7
.L2691:
	bra	.L278
	mov	r2,r4
.L930:
	mov.w	.L2051,r1
	mov.l	.L2052,r4
	bra	.L2678
	mov	r1,r0
.L350:
	cmp/gt	r1,r9
	bf	.L931
	mov.w	.L2978,r1
	braf	r1
	nop
.L2978:
	.word .L611-.L2978
.L931:
	mov.w	.L2045,r1
	mov.l	.L2046,r4
	bra	.L2678
	mov	r1,r0
.L986:
	cmp/gt	r1,r9
	bf	.L932
	mov.w	.L2979,r1
	braf	r1
	nop
.L2979:
	.word .L612-.L2979
.L932:
	mov.w	.L2047,r1
	mov.l	.L2048,r4
.L278:
	mov	r1,r0
.L2678:
	mov.l	.L2049,r2
	mov	#1,r3
	mov.w	r0,@(10,r2)
	mov	r8,r0
	mov.l	r7,@(0,r2)
	mov.l	r4,@(4,r2)
	mov.w	r0,@(8,r2)
	add	#124,r2
	mov.l	r9,@(52,r2)
	bra	.L164
	mov	r3,r5
.L477:
	mov	#-16,r1
	and	r1,r8
	neg	r4,r3
	tst	r3,r3
	mov	r3,r2
	movt	r1
	shll	r2
	movt	r6
	mov	#-1,r2
	tst	r4,r4
	negc	r2,r2
	and	r3,r4
	shll2	r6
	shll	r4
	add	r6,r6
	movt	r0
	add	r0,r0
	or	r6,r2
	or	r0,r2
	or	r2,r8
	shll2	r1
	or	r8,r1
	mov	r1,r0
	shll2	r0
	shll2	r0
	mov	#-17,r8
	and	#16,r0
	and	r8,r1
	mov	r0,r8
	mov.l	r3,@r10
	or	r1,r8
	mov.w	.L2980,r0
	braf	r0
	mov	#30,r3
.L2980:
	.word .L478-.L2980
.L317:
.L2680:
	cmp/gt	r3,r9
	bf.s	.L2374
	mov	#1,r3
	mov.w	.L2981,r6
	braf	r6
	nop
.L2981:
	.word .L607-.L2981
.L2374:
	mov.l	.L2050,r7
	bra	.L278
	mov	r2,r4
.L308:
	cmp/gt	r1,r9
	bf.s	.L930
	mov	#1,r3
	mov.w	.L2051,r1
	mov.l	.L2052,r2
	mov.w	.L2982,r5
	braf	r5
	nop
.L2982:
	.word .L609-.L2982
.L279:
.L2677:
	cmp/gt	r2,r9
	bf	.L2373
	mov.w	.L2983,r0
	braf	r0
	mov.l	@(8,r15),r0
.L2983:
	.word .L2692-.L2983
.L2373:
	bra	.L2678
	mov	r1,r0
.L164:
	mov	r5,r0
.L2636:
	add	#124,r15
	add	#124,r15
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
.L2024:
	.short	26184
.L2038:
	.short	621
.L2032:
	.short	26114
.L2035:
	.short	17536
.L2041:
	.short	26410
.L2051:
	.short	26390
.L2045:
	.short	26392
.L2047:
	.short	26136
.L2053:
	.align 2
.L2025:
	.long	396588
.L2027:
	.long	396636
.L2028:
	.long	396642
.L2030:
	.long	396654
.L2031:
	.long	396660
.L2033:
	.long	396674
.L2037:
	.long	396678
.L2036:
	.long	396676
.L2039:
	.long	396682
.L2040:
	.long	396688
.L2042:
	.long	395396
.L2052:
	.long	394562
.L2046:
	.long	394732
.L2048:
	.long	396140
.L2049:
	.long	_cpu+64
.L2050:
	.long	394614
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
	bt.s	.L3005
	add	#-4,r15
	mov.l	@(4,r4),r7
.L2994:
	mov	r5,r0
.L3021:
	cmp/eq	#4,r0
	bt.s	.L2984
	cmp/eq	#2,r0
	bt	.L3006
	extu.b	r7,r7
.L2984:
	mov	r7,r0
.L3020:
	add	#4,r15
	lds.l	@r15+,pr
	rts	
	mov.l	@r15+,r8
	.align 1
.L3005:
	mov.l	@r4,r4
	mov.l	.L3011,r1
	mov.l	.L3012,r2
	and	r4,r1
	cmp/hi	r2,r1
	bt.s	.L3007
	mov	r5,r0
	cmp/eq	#1,r0
	bt.s	.L3008
	cmp/eq	#2,r0
	bt	.L3009
	mov.l	.L3013,r0
	jsr	@r0
	mov.l	r5,@r15
	mov.l	@r15,r5
	mov	r0,r7
.L2991:
	mov.b	@(14,r8),r0
	tst	r0,r0
	bt.s	.L3021
	mov	r5,r0
.L2997:
	mov.b	@(13,r8),r0
	mov.l	.L3014,r3
	extu.b	r0,r1
	mov.l	@(8,r8),r2
	shll2	r1
	add	r3,r1
	bra	.L2994
	mov.l	r2,@(32,r1)
	.align 1
.L3006:
	extu.w	r7,r7
	mov	r7,r0
	add	#4,r15
	lds.l	@r15+,pr
	rts	
	mov.l	@r15+,r8
	.align 1
.L3007:
	mov.w	.L3015,r0
	and	r0,r4
	mov.l	.L3016,r0
	add	r0,r4
	mov	r5,r0
	cmp/eq	#1,r0
	bt.s	.L3010
	cmp/eq	#2,r0
	mov.w	@r4,r0
	bt.s	.L2990
	extu.w	r0,r7
	mov	r0,r1
	mov.w	@(2,r4),r0
	shll16	r1
	extu.w	r0,r7
	bra	.L2991
	or	r1,r7
	.align 1
.L3009:
	mov.l	.L3017,r0
	jsr	@r0
	mov.l	r5,@r15
	mov.l	@r15,r5
	mov	r0,r7
.L2990:
	mov.b	@(14,r8),r0
	tst	r0,r0
	bf.s	.L2997
	mov	r7,r0
	bra	.L3020
	nop
	.align 1
.L3010:
	mov.b	@r4,r0
	bra	.L2990
	extu.b	r0,r7
	.align 1
.L3008:
	mov.l	.L3018,r0
	jsr	@r0
	mov.l	r5,@r15
	mov	r0,r7
	bra	.L2990
	mov.l	@r15,r5
	.align 1
.L3015:
	.short	16383
.L3019:
	.align 2
.L3011:
	.long	16777215
.L3012:
	.long	1654783
.L3013:
	.long	_fr4.lto_priv.160
.L3014:
	.long	_cpu
.L3016:
	.long	_board+32800
.L3017:
	.long	_fr2.lto_priv.159
.L3018:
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
	bf.s	.L3022
	mov	r4,r12
	mov.l	.L3028,r4
	mov.l	.L3029,r2
	and	r6,r4
	mov.l	.L3030,r1
	add	r4,r2
	mov	r2,r9
	tst	r1,r2
	bf.s	.L3022
	and	r1,r9
	mov.l	.L3031,r1
	extu.w	r7,r10
	jsr	@r1
	mov	r10,r5
	mov.l	.L3032,r1
	mov	r11,r0
	mov	r12,r2
	mov.l	.L3033,r3
	add	#4,r2
	mov.w	r0,@(10,r1)
	tst	r10,r10
	mov.w	@(8,r1),r0
	mov.l	r2,@(0,r1)
	and	r0,r3
	mov.l	r12,@(4,r1)
	bf.s	.L3024
	mov	r1,r2
	mov	#4,r9
.L3024:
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
	mov.l	.L3034,r2
	mov.l	@(52,r2),r1
	add	#-12,r1
	mov.l	r1,@(52,r2)
.L3022:
	lds.l	@r15+,pr
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L3035:
	.align 2
.L3028:
	.long	16777215
.L3029:
	.long	-1671168
.L3030:
	.long	-49152
.L3031:
	.long	_fw2.lto_priv.162
.L3032:
	.long	_cpu+64
.L3033:
	.long	65520
.L3034:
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
	mov.l	.L3143,r3
	sts.l	pr,@-r15
	mov	r3,r12
	mov.l	.L3144,r7
	add	#-12,r15
	mov.w	@(8,r3),r0
	cmp/eq	r7,r4
	mov.l	r6,@(8,r15)
	bf.s	.L3285
	extu.w	r0,r9
	bra	.L3038
	nop
.L3285:
	mov.w	.L3145,r8
	mov	r5,r0
.L3037:
	mov.l	.L3146,r1
	cmp/eq	r1,r0
	bf.s	.L3039
	cmp/eq	r8,r0
	mov.l	.L3156,r14
	mov	#1,r6
	mov.l	.L3148,r0
	mov	#4,r5
	mov.l	@(32,r14),r13
	jsr	@r0
	mov	r13,r4
	tst	r0,r0
	bf	.L3261
	bra	.L3287
	tst	r10,r10
.L3261:
	mov.l	.L3149,r0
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
	mov.l	.L3150,r1
	jsr	@r1
	mov	r13,r4
	mov.l	.L3157,r2
	mov.w	.L3152,r0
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
	bt.s	.L3042
	mov.l	r1,@(52,r2)
	bra	.L3288
	mov	#1,r0
.L3039:
	bf.s	.L3044
	mov	r11,r4
	mov.l	.L3156,r2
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
	mov.l	.L3157,r2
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
	bt.s	.L3042
	mov.l	r1,@(52,r2)
.L3258:
	bra	.L3288
	mov	#1,r0
.L3044:
	mov.l	.L3155,r1
	cmp/eq	r1,r0
	bt.s	.L3282
	mov	r9,r3
	bra	.L3130
	mov	r0,r2
.L3282:
	mov.l	.L3156,r2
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
	bf.s	.L3050
	mov	#0,r0
	mov	#17,r0
.L3050:
	shll	r1
	or	r0,r9
	movt	r0
	shll2	r0
	add	r0,r0
	or	r3,r0
	or	r2,r0
	mov.l	.L3157,r2
	mov	#-17,r1
	and	r1,r0
	mov.l	@(52,r2),r1
	or	r0,r9
	mov	r11,r4
	mov.w	.L3158,r0
	add	#-8,r1
	mov.w	r0,@(10,r12)
	add	#2,r4
	mov	r9,r0
	mov.l	r11,@(4,r12)
	cmp/pl	r1
	mov.w	r0,@(8,r12)
	mov.l	r4,@(0,r12)
	bf.s	.L3258
	mov.l	r1,@(52,r2)
.L3042:
	mov.l	.L3159,r1
	cmp/hi	r1,r4
	bt	.L3258
	mov	r4,r0
	shlr8	r0
	shlr	r0
	mov.l	.L3160,r1
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r1),r1
	tst	r1,r1
	bt	.L3051
	mov.w	.L3161,r0
	and	r4,r0
	mov.w	@(r0,r1),r2
	extu.w	r2,r0
	add	#2,r11
.L3286:
	bra	.L3037
	mov	#1,r10
.L3051:
	mov.l	.L3162,r0
	jsr	@r0
	add	#2,r11
	bra	.L3286
	nop
	.align 1
.L3145:
	.short	8704
.L3152:
	.short	-27752
.L3158:
	.short	-11648
.L3161:
	.short	2047
.L3163:
	.align 2
.L3143:
	.long	_cpu+64
.L3144:
	.long	39712
.L3146:
	.long	37784
.L3156:
	.long	_cpu
.L3148:
	.long	_er09_span
.L3149:
	.long	_fr4.lto_priv.160
.L3150:
	.long	_fw4.lto_priv.163
.L3157:
	.long	_cpu+188
.L3155:
	.long	53888
.L3159:
	.long	427003
.L3160:
	.long	_er_pages
.L3162:
	.long	_er_rom16.lto_priv.154
.L3087:
	mov.l	.L3173,r2
	add	#-10,r1
	mov.w	r0,@(10,r14)
	mov	r13,r0
	mov.l	r3,@(4,r14)
	cmp/pl	r1
	mov.w	r0,@(8,r14)
	mov.l	r2,@r14
	bf.s	.L3258
	mov.l	r1,@(52,r8)
	mov.l	@(12,r10),r0
	tst	r0,r0
	bf	.L3281
	bra	.L3088
	nop
.L3281:
	mov.w	.L3190,r3
	add	r3,r0
	mov.w	@(2,r0),r0
	extu.w	r0,r2
	mov	#1,r10
.L3038:
	mov.w	.L3166,r1
	cmp/eq	r1,r2
	bf.s	.L3260
	mov	#0,r6
	mov.l	.L3167,r8
	mov.l	.L3168,r11
	mov	#2,r5
	mov.l	@(32,r8),r14
	mov.l	@(40,r8),r13
	mov	r14,r4
	jsr	@r11
	mov.l	r2,@r15
	tst	r0,r0
	bt	.L3262
	mov	#1,r6
	mov	#2,r5
	jsr	@r11
	mov	r13,r4
	tst	r0,r0
	bf	.L3284
.L3262:
	bra	.L3040
	tst	r10,r10
.L3284:
	mov.l	.L3183,r1
	mov	r14,r4
	mov.l	.L3170,r14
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
	mov.l	.L3171,r10
	negc	r1,r9
	mov.l	.L3184,r1
	shll2	r9
	mov.l	@r15,r2
	add	r9,r9
	shll2	r3
	or	r7,r9
	mov.l	r1,@(0,r12)
	or	r3,r9
	mov.l	@(52,r10),r1
	mov	r2,r0
	mov.l	.L3173,r3
	add	#-12,r1
	add	#2,r13
	mov.w	r0,@(10,r12)
	mov	r9,r0
	mov.l	r13,@(40,r8)
	cmp/pl	r1
	mov.l	r3,@(4,r12)
	mov.w	r0,@(8,r12)
	bf.s	.L3263
	mov.l	r1,@(52,r10)
	mov.l	.L3174,r13
	mov.l	@(12,r13),r0
	tst	r0,r0
	bt	.L3054
	mov.w	.L3190,r2
	add	r2,r0
	mov.w	@(4,r0),r0
	bra	.L3055
	extu.w	r0,r2
.L3054:
	mov.l	.L3188,r0
	mov.l	.L3184,r4
	jsr	@r0
	nop
	mov	r0,r2
.L3055:
	mov.w	.L3185,r3
	cmp/eq	r3,r2
	bt	.L3265
.L3260:
	bra	.L3289
	mov.l	@(8,r15),r1
.L3265:
	mov.l	@(12,r13),r1
	tst	r1,r1
	bt.s	.L3056
	mov.l	@(32,r8),r2
	mov.w	.L3190,r0
	add	r1,r0
	mov.w	@(6,r0),r0
	bra	.L3057
	extu.w	r0,r0
.L3056:
	mov.l	.L3188,r0
	mov.l	.L3181,r4
	jsr	@r0
	mov.l	r2,@r15
	mov.l	@r15,r2
.L3057:
	exts.w	r0,r14
	mov.l	.L3182,r0
	add	r2,r14
	mov	#0,r6
	and	r0,r14
	mov	#2,r5
	jsr	@r11
	mov	r14,r4
	tst	r0,r0
	bt	.L3264
	mov.l	.L3183,r1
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
	mov.l	.L3184,r2
	mov.w	.L3185,r0
	mov.l	.L3186,r4
	or	r3,r9
	add	#-12,r1
	mov.w	r0,@(10,r12)
	mov	r9,r0
	mov.l	r2,@(4,r12)
	cmp/pl	r1
	mov.w	r0,@(8,r12)
	mov.l	r4,@(0,r12)
	bt.s	.L3267
	mov.l	r1,@(52,r10)
.L3263:
	bra	.L3288
	mov	#1,r0
.L3267:
	mov.l	@(12,r13),r0
	tst	r0,r0
	bt	.L3060
	mov.w	.L3190,r1
	add	r1,r0
	mov.w	@(8,r0),r0
	bra	.L3061
	extu.w	r0,r2
.L3060:
	mov.l	.L3188,r0
	jsr	@r0
	nop
	mov	r0,r2
.L3061:
	mov.w	.L3189,r1
	cmp/eq	r1,r2
	bf	.L3266
	mov.l	@(12,r13),r1
	tst	r1,r1
	bt.s	.L3062
	mov.l	@(32,r8),r2
	mov.w	.L3190,r0
	add	r1,r0
	mov.w	@(10,r0),r0
	bra	.L3063
	extu.w	r0,r0
	.align 1
.L3190:
	.short	798
.L3166:
	.short	13520
.L3185:
	.short	12328
.L3189:
	.short	12840
.L3191:
	.align 2
.L3173:
	.long	39712
.L3167:
	.long	_cpu
.L3168:
	.long	_er09_span
.L3183:
	.long	_fr2.lto_priv.159
.L3170:
	.long	_fw2.lto_priv.162
.L3171:
	.long	_cpu+188
.L3184:
	.long	39714
.L3174:
	.long	_er_pages+64
.L3188:
	.long	_er_rom16.lto_priv.154
.L3181:
	.long	39716
.L3182:
	.long	16777215
.L3186:
	.long	39718
.L3062:
	mov.l	.L3214,r0
	mov.l	.L3193,r4
	jsr	@r0
	mov.l	r2,@r15
	mov.l	@r15,r2
.L3063:
	exts.w	r0,r14
	mov.l	.L3194,r0
	add	r2,r14
	mov	#0,r6
	and	r0,r14
	mov	#2,r5
	jsr	@r11
	mov	r14,r4
	tst	r0,r0
	bf	.L3271
.L3264:
	bra	.L3290
	mov	#3,r0
.L3271:
	mov.l	.L3195,r1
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
	mov.l	.L3196,r1
	shll2	r9
	mov.w	.L3197,r0
	add	r9,r9
	mov.l	r1,@(4,r12)
	shll2	r3
	mov.l	@(52,r10),r1
	or	r2,r9
	mov.l	.L3202,r4
	or	r3,r9
	add	#-12,r1
	mov.w	r0,@(10,r12)
	mov	r9,r0
	mov.w	r0,@(8,r12)
	cmp/pl	r1
	mov.l	r4,@(0,r12)
	bf.s	.L3268
	mov.l	r1,@(52,r10)
	mov.l	@(12,r13),r0
	tst	r0,r0
	bt	.L3065
	mov.w	.L3216,r1
	add	r1,r0
	mov.w	@(12,r0),r0
	bra	.L3066
	extu.w	r0,r2
.L3065:
	mov.l	.L3214,r0
	jsr	@r0
	nop
	mov	r0,r2
.L3066:
	mov.l	.L3201,r1
	cmp/eq	r1,r2
	bt	.L3269
.L3266:
	bra	.L3289
	mov.l	@(8,r15),r1
.L3269:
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
	mov.l	.L3202,r1
	shll2	r0
	and	#16,r0
	mov	#-17,r13
	and	r13,r9
	mov	r0,r13
	mov	r2,r0
	mov.w	r0,@(2,r8)
	or	r9,r13
	mov.w	.L3203,r0
	mov.l	r1,@(4,r12)
	mov.l	@(52,r10),r1
	mov.l	.L3210,r4
	add	#-4,r1
	mov.w	r0,@(10,r12)
	mov	r13,r0
	mov.w	r0,@(8,r12)
	cmp/pl	r1
	mov.l	r4,@(0,r12)
	bt.s	.L3273
	mov.l	r1,@(52,r10)
.L3268:
	bra	.L3288
	mov	#1,r0
.L3273:
	mov.l	.L3212,r1
	mov.l	@(12,r1),r0
	tst	r0,r0
	bt	.L3068
	mov.w	.L3216,r1
	add	r1,r0
	mov.w	@(14,r0),r0
	bra	.L3069
	extu.w	r0,r2
.L3068:
	mov.l	.L3214,r0
	jsr	@r0
	nop
	mov	r0,r2
.L3069:
	mov.w	.L3208,r1
	cmp/eq	r1,r2
	bf.s	.L3270
	mov	#1,r6
	mov.l	@(40,r8),r9
	mov	#2,r5
	mov	r9,r4
	jsr	@r11
	mov.l	r2,@r15
	tst	r0,r0
	bt	.L3272
	mov.l	@r8,r14
	mov	r9,r4
	mov.l	.L3209,r3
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
	mov.l	.L3210,r1
	shll2	r13
	mov.l	@r15,r2
	add	r13,r13
	mov.l	r1,@(4,r12)
	shll2	r7
	mov.l	@(52,r10),r1
	or	r3,r13
	mov.l	.L3211,r4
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
	bf.s	.L3274
	mov.l	r1,@(52,r10)
	mov.l	.L3212,r9
	mov.l	@(12,r9),r0
	tst	r0,r0
	bt	.L3071
	mov.w	.L3216,r1
	add	r1,r0
	mov.w	@(16,r0),r0
	bra	.L3072
	extu.w	r0,r2
.L3071:
	mov.l	.L3214,r0
	jsr	@r0
	nop
	mov	r0,r2
.L3072:
	mov.w	.L3215,r1
	cmp/eq	r1,r2
	bt	.L3275
.L3270:
	bra	.L3289
	mov.l	@(8,r15),r1
.L3275:
	mov.l	@(12,r9),r0
	tst	r0,r0
	bt.s	.L3073
	mov.l	@(32,r8),r14
	mov.w	.L3216,r2
	add	r2,r0
	mov.w	@(18,r0),r0
	bra	.L3074
	extu.w	r0,r0
	.align 1
.L3197:
	.short	12840
.L3216:
	.short	798
.L3203:
	.short	-28607
.L3208:
	.short	13504
.L3215:
	.short	13544
.L3217:
	.align 2
.L3214:
	.long	_er_rom16.lto_priv.154
.L3193:
	.long	39720
.L3194:
	.long	16777215
.L3195:
	.long	_fr2.lto_priv.159
.L3196:
	.long	39718
.L3202:
	.long	39722
.L3201:
	.long	36929
.L3210:
	.long	39724
.L3212:
	.long	_er_pages+64
.L3209:
	.long	_fw2.lto_priv.162
.L3211:
	.long	39726
.L3073:
	mov.l	.L3252,r0
	mov.l	.L3219,r4
	jsr	@r0
	nop
.L3074:
	exts.w	r0,r9
	add	r14,r9
	mov	#0,r6
	mov	#2,r5
	jsr	@r11
	mov	r9,r4
	tst	r0,r0
	bt.s	.L3272
	mov.l	@(40,r8),r14
	mov	#1,r6
	mov	#2,r5
	jsr	@r11
	mov	r14,r4
	tst	r0,r0
	bf	.L3279
.L3272:
	bra	.L3290
	mov	#3,r0
.L3279:
	mov.l	.L3220,r3
	jsr	@r3
	mov	r9,r4
	mov	r0,r11
	mov	r0,r5
	mov.l	.L3221,r0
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
	mov.l	.L3222,r14
	negc	r1,r13
	mov.l	.L3223,r1
	shll2	r13
	add	r13,r13
	mov.w	.L3224,r0
	shll2	r9
	or	r2,r13
	mov.l	r1,@(4,r14)
	or	r9,r13
	mov.l	@(52,r10),r1
	extu.w	r13,r8
	mov.l	.L3239,r4
	add	#-16,r1
	mov.w	r0,@(10,r14)
	mov	r8,r0
	mov.w	r0,@(8,r14)
	cmp/pl	r1
	mov.l	r4,@(0,r14)
	mov	r14,r11
	bt.s	.L3283
	mov.l	r1,@(52,r10)
.L3274:
	bra	.L3288
	mov	#1,r0
.L3283:
	mov.l	.L3226,r10
	mov.l	@(12,r10),r0
	tst	r0,r0
	bt	.L3076
	mov.w	.L3246,r1
	add	r1,r0
	mov.w	@(20,r0),r0
	bra	.L3077
	extu.w	r0,r2
.L3076:
	mov.l	.L3252,r0
	jsr	@r0
	nop
	mov	r0,r2
.L3077:
	mov.l	.L3229,r1
	cmp/eq	r1,r2
	bt	.L3280
	bra	.L3289
	mov.l	@(8,r15),r1
.L3280:
	mov.l	@(12,r10),r0
	tst	r0,r0
	bt	.L3078
	mov.w	.L3246,r2
	add	r2,r0
	mov.w	@(22,r0),r0
	bra	.L3079
	extu.w	r0,r0
.L3078:
	mov.l	.L3252,r0
	mov.l	.L3232,r4
	jsr	@r0
	nop
.L3079:
	mov	r0,r9
	mov.l	@(12,r10),r0
	tst	r0,r0
	bt.s	.L3080
	shll16	r9
	mov.w	.L3246,r3
	add	r3,r0
	mov.w	@(24,r0),r0
	bra	.L3081
	extu.w	r0,r0
.L3080:
	mov.l	.L3252,r0
	mov.l	.L3235,r4
	jsr	@r0
	nop
.L3081:
	mov.l	.L3236,r1
	or	r9,r0
	mov.l	.L3244,r4
	mov.l	@(32,r1),r2
	mov.l	r4,@r14
	sub	r0,r2
	mov.w	.L3238,r0
	mov.l	r2,@(32,r1)
	mov.w	r0,@(10,r14)
	mov	r8,r0
	mov.l	.L3239,r2
	mov.l	.L3251,r8
	mov.l	r2,@(4,r14)
	mov.l	@(52,r8),r2
	mov.w	r0,@(8,r14)
	add	#-16,r2
	cmp/pl	r2
	bf.s	.L3142
	mov.l	r2,@(52,r8)
	mov.l	@(12,r10),r0
	tst	r0,r0
	bt	.L3082
	mov.w	.L3246,r2
	add	r2,r0
	mov.w	@(26,r0),r0
	bra	.L3083
	extu.w	r0,r2
.L3082:
	mov.l	.L3252,r0
	jsr	@r0
	mov.l	r1,@(4,r15)
	mov.l	@(4,r15),r1
	mov	r0,r2
.L3083:
	mov.w	.L3243,r3
	cmp/eq	r3,r2
	bf.s	.L3047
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
	mov.l	.L3244,r1
	shll2	r0
	shll2	r0
	and	#16,r0
	mov	#-17,r9
	and	r9,r13
	mov.l	r1,@(4,r14)
	mov	r0,r9
	mov.l	@(52,r8),r1
	or	r13,r9
	mov.l	.L3249,r4
	mov	r2,r0
	extu.w	r9,r13
	add	#-4,r1
	mov.w	r0,@(10,r14)
	mov	r13,r0
	mov.w	r0,@(8,r14)
	cmp/pl	r1
	mov.l	r4,@r14
	bf.s	.L3142
	mov.l	r1,@(52,r8)
	mov.l	@(12,r10),r0
	tst	r0,r0
	bt	.L3085
	mov.w	.L3246,r1
	add	r1,r0
	mov.w	@(28,r0),r0
	bra	.L3086
	extu.w	r0,r2
.L3085:
	mov.l	.L3252,r0
	jsr	@r0
	nop
	mov	r0,r2
.L3086:
	mov.w	.L3248,r1
	cmp/eq	r1,r2
	bf	.L3047
	mov	r9,r0
	tst	#4,r0
	mov.l	.L3249,r3
	bf.s	.L3278
	mov.l	@(52,r8),r1
	bra	.L3087
	mov	r2,r0
.L3278:
	mov	r2,r0
	mov.l	.L3250,r2
	add	#-8,r1
	mov.w	r0,@(10,r11)
	mov	r13,r0
	mov.l	r2,@(0,r11)
	mov.l	.L3251,r2
	mov.l	r3,@(4,r11)
	mov.w	r0,@(8,r11)
	mov.l	r1,@(52,r2)
.L3142:
	mov	#1,r0
.L3288:
	bra	.L3036
	nop
.L3088:
	mov.l	.L3252,r0
	mov.l	.L3253,r4
	jsr	@r0
	mov	#1,r10
	bra	.L3038
	mov	r0,r2
.L3130:
.L3047:
	mov.l	@(8,r15),r1
.L3289:
	mov	#2,r0
	bra	.L3036
	mov.l	r2,@r1
	.align 1
.L3224:
	.short	13544
.L3246:
	.short	798
.L3238:
	.short	-28164
.L3243:
	.short	21315
.L3248:
	.short	26340
.L3254:
	.align 2
.L3252:
	.long	_er_rom16.lto_priv.154
.L3219:
	.long	39728
.L3220:
	.long	_fr2.lto_priv.159
.L3221:
	.long	_fw2.lto_priv.162
.L3222:
	.long	_cpu+64
.L3223:
	.long	39726
.L3239:
	.long	39730
.L3226:
	.long	_er_pages+64
.L3229:
	.long	37372
.L3232:
	.long	39732
.L3235:
	.long	39734
.L3236:
	.long	_cpu
.L3244:
	.long	39736
.L3251:
	.long	_cpu+188
.L3249:
	.long	39738
.L3250:
	.long	39740
.L3253:
	.long	39712
.L3040:
.L3287:
	bt.s	.L3036
	mov	#0,r0
	mov	#3,r0
.L3036:
.L3290:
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
	mov.l	.L3414,r3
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
	mov.l	.L3415,r9
	bt.s	.L3397
	add	#-8,r15
	mov	r2,r3
	shll2	r3
	add	r9,r3
	mov.l	@(32,r3),r10
	add	#-3,r1
	mov	#4,r3
	cmp/hi	r3,r1
	bf	.L3398
.L3392:
	mov.l	r10,@r8
.L3304:
	mov	r6,r0
	cmp/eq	#1,r0
	bt.s	.L3350
	mov	r10,r0
	tst	#1,r0
	bf.s	.L3517
	mov	#0,r0
.L3350:
	mov.l	.L3416,r1
	mov.l	.L3417,r2
	and	r10,r1
	cmp/hi	r2,r1
	bt.s	.L3399
	mov.l	@(32,r15),r0
	cmp/eq	#2,r0
	bt.s	.L3517
	mov	#0,r0
	mov.l	.L3418,r2
	sub	r6,r2
	cmp/hi	r2,r1
	bf	.L3295
.L3517:
	add	#8,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L3398:
	mova	.L3298,r0
	add	r1,r1
	mov.w	@(r0,r1),r1
	braf	r1
	nop
.L3299:
.L3419:
	.align 2
.L3414:
	.long	_er11_metadata
.L3415:
	.long	_cpu
.L3416:
	.long	16777215
.L3417:
	.long	1654783
.L3418:
	.long	1048576
	.align 2
.L3298:
	.word	.L3303-.L3299
	.word	.L3302-.L3299
	.word	.L3301-.L3299
	.word	.L3300-.L3299
	.word	.L3297-.L3299
	.align 1
.L3397:
	tst	r1,r1
	bf.s	.L3293
	mov	r2,r0
	shll2	r0
	mov.l	@(r0,r9),r1
.L3395:
	mov.l	r1,@(4,r8)
.L3295:
	mov.b	@(12,r8),r0
	cmp/eq	#2,r0
	bt	.L3400
.L3354:
	mov.l	@(4,r8),r3
.L3363:
	mov	r6,r0
.L3518:
	cmp/eq	#4,r0
	bt	.L3364
	cmp/eq	#2,r0
	bf	.L3513
	bra	.L3401
	extu.w	r3,r3
.L3513:
	extu.b	r3,r3
.L3364:
	mov.l	r3,@(4,r8)
.L3515:
	mov	#1,r0
.L3291:
	add	#8,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L3293:
	shll2	r2
	add	r9,r2
	bra	.L3395
	mov.l	@(32,r2),r1
	.align 1
.L3400:
	mov.l	@r8,r10
	mov.l	.L3420,r1
	mov.l	.L3421,r2
	and	r10,r1
	cmp/hi	r2,r1
	bt.s	.L3367
	mov	r6,r0
	cmp/eq	#1,r0
	bf.s	.L3512
	cmp/eq	#2,r0
	bra	.L3402
	mov	r10,r4
.L3512:
	bf.s	.L3511
	mov	r10,r4
	bra	.L3403
	nop
.L3511:
	mov.l	.L3422,r0
	jsr	@r0
	mov.l	r6,@r15
	mov.l	@r15,r6
	mov	r0,r3
.L3360:
	mov.b	@(14,r8),r0
	tst	r0,r0
	bt.s	.L3518
	mov	r6,r0
	mov.b	@(13,r8),r0
.L3516:
	mov.l	@(8,r8),r2
	extu.b	r0,r1
	shll2	r1
	add	r1,r9
	bra	.L3363
	mov.l	r2,@(32,r9)
	.align 1
.L3399:
	mov.l	.L3423,r2
	sub	r6,r2
	cmp/hi	r2,r1
	bt.s	.L3517
	mov	#0,r0
	mov.b	@(12,r8),r0
	cmp/eq	#2,r0
	bf	.L3354
	.align 1
.L3367:
	mov.w	.L3424,r1
	mov.l	.L3425,r0
	and	r10,r1
	add	r0,r1
	mov	r6,r0
	cmp/eq	#1,r0
	bf.s	.L3510
	cmp/eq	#2,r0
	bra	.L3404
	mov.b	@r1,r0
.L3510:
	mov.w	@r1,r0
	bf.s	.L3494
	extu.w	r0,r3
	bra	.L3514
	mov.b	@(14,r8),r0
.L3494:
	mov	r0,r2
	mov.w	@(2,r1),r0
	shll16	r2
	extu.w	r0,r3
	bra	.L3360
	or	r2,r3
	.align 1
.L3301:
	mov.l	@r7,r11
	mov.l	.L3428,r2
	mov	r11,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bf	.L3509
	bra	.L3309
	nop
.L3509:
	mov.w	.L3429,r0
	and	r11,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
	exts.w	r1,r1
.L3393:
	add	r10,r1
.L3394:
	mov.l	r1,@r8
	mov.l	@r7,r1
	add	#2,r1
	mov.l	r1,@r7
	bra	.L3304
	mov.l	@r8,r10
	.align 1
.L3302:
	mov	r6,r0
	cmp/eq	#1,r0
	bf.s	.L3374
	mov	r2,r0
	cmp/eq	#7,r0
	bf.s	.L3374
	mov	#2,r1
.L3307:
	sub	r1,r10
	mov.l	r10,@r8
	bra	.L3304
	mov.l	r10,@(8,r8)
	.align 1
.L3303:
	mov	r6,r0
	cmp/eq	#1,r0
	bf.s	.L3373
	mov.l	r10,@r4
	mov	r2,r0
	cmp/eq	#7,r0
	bf.s	.L3373
	mov	#2,r1
	add	r10,r1
	bra	.L3304
	mov.l	r1,@(8,r8)
	.align 1
.L3300:
	mov.l	@r7,r11
	mov.l	.L3428,r2
	mov	r11,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bf	.L3508
	bra	.L3312
	nop
.L3508:
	mov.w	.L3429,r0
	and	r11,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L3313:
	add	#2,r11
	mov.l	r11,@r7
.L3315:
	mov	r1,r0
	shlr8	r0
	mov.l	.L3430,r2
	shlr2	r0
	shlr2	r0
	and	#7,r0
	tst	r2,r1
	bt.s	.L3347
	shll2	r0
	add	r9,r0
	mov.l	@(32,r0),r2
.L3348:
	mov.w	.L3431,r3
	tst	r3,r1
	bf	.L3349
	exts.w	r2,r2
.L3349:
	exts.b	r1,r1
	add	r1,r10
	bra	.L3392
	add	r2,r10
	.align 1
.L3297:
	mov	#4,r1
	cmp/hi	r1,r2
	bf.s	.L3507
	mov	#0,r0
	bra	.L3291
	nop
.L3507:
	mova	.L3318,r0
	add	r2,r2
	mov.w	@(r0,r2),r2
	braf	r2
	nop
.L3319:
	.align 1
.L3424:
	.short	16383
.L3429:
	.short	2047
.L3431:
	.short	2048
.L3432:
	.align 2
.L3420:
	.long	16777215
.L3421:
	.long	1654783
.L3422:
	.long	_fr4.lto_priv.160
.L3423:
	.long	1671168
.L3425:
	.long	_board+32800
.L3428:
	.long	_er_pages
.L3430:
	.long	32768
	.align 2
.L3318:
	.word	.L3323-.L3319
	.word	.L3322-.L3319
	.word	.L3321-.L3319
	.word	.L3320-.L3319
	.word	.L3317-.L3319
	.align 1
.L3401:
	bra	.L3515
	mov.l	r3,@(4,r8)
	.align 1
.L3404:
	extu.b	r0,r3
.L3357:
	mov.b	@(14,r8),r0
.L3514:
	tst	r0,r0
	bt	.L3506
	bra	.L3516
	mov.b	@(13,r8),r0
.L3506:
	bra	.L3515
	mov.l	r3,@(4,r8)
	.align 1
.L3347:
	bra	.L3348
	mov.l	@(r0,r9),r2
	.align 1
.L3373:
	mov	r6,r1
	add	r10,r1
	bra	.L3304
	mov.l	r1,@(8,r8)
	.align 1
.L3374:
	bra	.L3307
	mov	r6,r1
	.align 1
.L3320:
	mov.l	@r7,r2
	mov.l	.L3442,r3
	mov	r2,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r3),r1
	tst	r1,r1
	bf.s	.L3505
	mov	r2,r10
	bra	.L3336
	nop
.L3505:
	mov.w	.L3443,r0
	and	r2,r0
	mov.w	@(r0,r1),r1
	add	#2,r2
	extu.w	r1,r1
	bra	.L3315
	mov.l	r2,@r7
	.align 1
.L3321:
	mov.l	@r7,r10
	mov.l	.L3442,r2
	mov	r10,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bf	.L3504
	bra	.L3333
	nop
.L3504:
	mov.w	.L3443,r0
	and	r10,r0
	mov.w	@(r0,r1),r2
	extu.w	r2,r2
	bra	.L3393
	exts.w	r2,r1
	.align 1
.L3322:
	mov.l	@r7,r2
	mov.l	.L3442,r11
	mov	r2,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r11),r1
	tst	r1,r1
	bf.s	.L3503
	mov	r2,r10
	bra	.L3327
	nop
.L3503:
	mov.w	.L3443,r0
	and	r2,r0
	mov.w	@(r0,r1),r10
	extu.w	r10,r10
.L3328:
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
	bf.s	.L3502
	shll16	r10
	bra	.L3330
	nop
.L3502:
	mov.w	.L3443,r0
	and	r12,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L3331:
	or	r1,r10
	mov.l	r10,@r8
	mov.l	@r7,r1
	add	#4,r1
	mov.l	r1,@r7
	bra	.L3304
	mov.l	@r8,r10
	.align 1
.L3323:
	mov.l	@r7,r10
	mov.l	.L3442,r2
	mov	r10,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bf	.L3501
	bra	.L3324
	nop
.L3501:
	mov.w	.L3443,r0
	and	r10,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
	bra	.L3394
	exts.w	r1,r1
	.align 1
.L3317:
	mov.l	@(32,r15),r0
	cmp/eq	#1,r0
	bt	.L3500
	bra	.L3517
	mov	#0,r0
.L3500:
	mov.l	@r7,r10
	mov.l	.L3442,r11
	mov	r10,r2
	shlr8	r2
	shlr	r2
	shlr2	r2
	mov	r2,r0
	shll2	r0
	mov.l	@(r0,r11),r1
	tst	r1,r1
	bf	.L3499
	bra	.L3340
	nop
.L3499:
	mov.w	.L3443,r0
	and	r10,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L3341:
	mov.l	r1,@(4,r8)
	mov	r6,r0
	mov.l	@r7,r4
	cmp/eq	#4,r0
	add	#2,r4
	bf.s	.L3498
	mov.l	r4,@r7
	bra	.L3405
	mov	r4,r0
.L3498:
	cmp/eq	#2,r0
	bf	.L3497
	bra	.L3372
	nop
.L3497:
	mov.w	.L3444,r2
	bra	.L3395
	and	r2,r1
	.align 1
.L3403:
	mov.l	.L3445,r0
	jsr	@r0
	mov.l	r6,@r15
	mov	r0,r3
	bra	.L3357
	mov.l	@r15,r6
	.align 1
.L3402:
	mov.l	.L3446,r0
	jsr	@r0
	mov.l	r6,@r15
	mov	r0,r3
	bra	.L3357
	mov.l	@r15,r6
	.align 1
.L3312:
	mov.w	.L3455,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r0
	tst	r0,r0
	bt.s	.L3406
	mov	r11,r2
.L3314:
	mov.w	.L3456,r1
	and	r1,r11
	mov.w	@(r0,r11),r1
	mov	r2,r11
	bra	.L3313
	extu.w	r1,r1
	.align 1
.L3309:
	mov.w	.L3455,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bt	.L3407
.L3311:
	mov.w	.L3456,r0
	and	r11,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
	bra	.L3393
	exts.w	r1,r1
	.align 1
.L3406:
	mov.l	.L3452,r0
	mov.l	r6,@r15
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov.l	@(4,r15),r7
	mov.l	@r15,r6
	bra	.L3314
	mov.l	@r7,r2
	.align 1
.L3407:
	mov.l	.L3452,r0
	mov.l	r6,@r15
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov	r0,r1
	mov.l	@(4,r15),r7
	bra	.L3311
	mov.l	@r15,r6
	.align 1
.L3330:
	mov.w	.L3455,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r11),r0
	tst	r0,r0
	bf	.L3332
	bra	.L3408
	mov.l	r6,@r15
.L3332:
	mov.w	.L3456,r1
	mov	r12,r2
	and	r1,r2
	mov.w	@(r0,r2),r1
	bra	.L3331
	extu.w	r1,r1
	.align 1
.L3327:
	mov.w	.L3455,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r11),r0
	tst	r0,r0
	bt	.L3409
.L3329:
	mov.w	.L3456,r1
	and	r1,r10
	mov.w	@(r0,r10),r10
	bra	.L3328
	extu.w	r10,r10
	.align 1
.L3443:
	.short	2047
.L3444:
	.short	255
.L3455:
	.short	511
.L3456:
	.short	2046
.L3457:
	.align 2
.L3442:
	.long	_er_pages
.L3445:
	.long	_fr2.lto_priv.159
.L3446:
	.long	_fr1.lto_priv.158
.L3452:
	.long	_er_unpack_page
	.align 1
.L3336:
	mov.w	.L3466,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r3),r0
	tst	r0,r0
	bt	.L3410
.L3338:
	mov.w	.L3467,r1
	add	#2,r2
	and	r10,r1
	mov.w	@(r0,r1),r1
	mov.l	r2,@r7
	bra	.L3315
	extu.w	r1,r1
	.align 1
.L3405:
	shlr8	r0
	shlr	r0
	shlr2	r0
	shll2	r0
	mov	r1,r10
	mov.l	@(r0,r11),r1
	tst	r1,r1
	bt.s	.L3344
	shll16	r10
	mov.w	.L3460,r0
	and	r4,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L3345:
	or	r10,r1
	mov.l	r1,@(4,r8)
	mov.l	@r7,r1
	add	#2,r1
	bra	.L3295
	mov.l	r1,@r7
	.align 1
.L3324:
	mov.w	.L3466,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bt	.L3411
.L3326:
	mov.w	.L3467,r0
	and	r10,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
	bra	.L3394
	exts.w	r1,r1
	.align 1
.L3333:
	mov.w	.L3466,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r0
	tst	r0,r0
	bt	.L3412
.L3335:
	mov.w	.L3467,r1
	and	r10,r1
	mov.w	@(r0,r1),r2
	extu.w	r2,r2
	bra	.L3393
	exts.w	r2,r1
	.align 1
.L3372:
	mov.l	.L3465,r2
	bra	.L3395
	and	r2,r1
	.align 1
.L3340:
	mov.w	.L3466,r4
	and	r2,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r11),r0
	tst	r0,r0
	bt	.L3413
.L3342:
	mov.w	.L3467,r1
	and	r1,r10
	mov.w	@(r0,r10),r1
	bra	.L3341
	extu.w	r1,r1
	.align 1
.L3409:
	mov.l	.L3474,r0
	mov.l	r6,@r15
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov.l	@(4,r15),r7
	mov.l	@r15,r6
	bra	.L3329
	mov.l	@r7,r2
	.align 1
.L3412:
	mov.l	.L3474,r0
	mov.l	r6,@r15
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov.l	@(4,r15),r7
	bra	.L3335
	mov.l	@r15,r6
	.align 1
.L3408:
	mov.l	.L3474,r0
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov.l	@(4,r15),r7
	bra	.L3332
	mov.l	@r15,r6
	.align 1
.L3410:
	mov.l	.L3474,r0
	mov.l	r6,@r15
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov.l	@(4,r15),r7
	mov.l	@r15,r6
	bra	.L3338
	mov.l	@r7,r2
	.align 1
.L3344:
	mov.l	.L3472,r0
	mov.l	r6,@r15
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov	r0,r1
	mov.l	@(4,r15),r7
	bra	.L3345
	mov.l	@r15,r6
	.align 1
.L3411:
	mov.l	.L3474,r0
	mov.l	r6,@r15
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov	r0,r1
	mov.l	@(4,r15),r7
	bra	.L3326
	mov.l	@r15,r6
	.align 1
.L3413:
	mov.l	.L3474,r0
	mov.l	r6,@r15
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov.l	@(4,r15),r7
	bra	.L3342
	mov.l	@r15,r6
	.align 1
.L3466:
	.short	511
.L3467:
	.short	2046
.L3460:
	.short	2047
.L3475:
	.align 2
.L3465:
	.long	65535
.L3474:
	.long	_er_unpack_page
.L3472:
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
	mov.l	.L3614,r3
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
	bt.s	.L3600
	mov.l	@(32,r15),r9
	mov.l	@(28,r15),r0
	cmp/eq	r2,r0
	bt.s	.L3581
	mov	r2,r3
	mov.l	.L3615,r5
	shll2	r3
	add	r5,r3
	mov.l	@(32,r3),r10
	add	#-3,r1
	mov	#4,r3
	cmp/hi	r3,r1
	bf	.L3601
.L3525:
	mov.l	r10,@r8
	.align 1
.L3533:
	mov.l	@(36,r15),r0
	tst	r0,r0
	bt.s	.L3519
	mov	#1,r0
	mov.l	@r8,r2
	mov	r6,r0
	mov.l	.L3616,r1
	cmp/eq	#1,r0
	bt.s	.L3578
	and	r2,r1
	mov	r2,r0
	tst	#1,r0
	bf	.L3673
.L3578:
	mov.l	.L3617,r2
	cmp/hi	r2,r1
	bt	.L3602
.L3580:
	mov.l	@(36,r15),r0
	cmp/eq	#2,r0
	bf	.L3681
.L3673:
	bra	.L3694
	mov	#0,r0
.L3681:
	mov.l	.L3618,r2
	sub	r6,r2
	cmp/hs	r1,r2
	movt	r0
.L3519:
	add	#8,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L3581:
	add	#-3,r1
	mov	#4,r3
	cmp/hi	r3,r1
	bt.s	.L3525
	mov	r9,r10
.L3601:
	mova	.L3527,r0
	add	r1,r1
	mov.w	@(r0,r1),r1
	braf	r1
	nop
.L3528:
.L3619:
	.align 2
.L3614:
	.long	_er11_metadata
.L3615:
	.long	_cpu
.L3616:
	.long	16777215
.L3617:
	.long	1654783
.L3618:
	.long	1048576
	.align 2
.L3527:
	.word	.L3532-.L3528
	.word	.L3531-.L3528
	.word	.L3530-.L3528
	.word	.L3529-.L3528
	.word	.L3526-.L3528
	.align 1
.L3600:
	tst	r1,r1
	bt.s	.L3603
	mov	r2,r0
	mov.l	@(28,r15),r0
	cmp/eq	r2,r0
	bt.s	.L3522
	shll2	r2
	mov.l	.L3628,r0
	add	r0,r2
	mov.l	@(32,r2),r9
.L3522:
	mov	#1,r0
	mov.l	r9,@(4,r8)
.L3604:
	add	#8,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L3603:
	mov.l	.L3628,r1
	shll2	r0
	mov.l	@(r0,r1),r9
	mov	#1,r0
	bra	.L3604
	mov.l	r9,@(4,r8)
	.align 1
.L3602:
	mov.l	.L3622,r2
	sub	r6,r2
	cmp/hi	r2,r1
	bt.s	.L3580
	mov	#1,r0
.L3676:
	bra	.L3519
	nop
	.align 1
.L3530:
	mov.l	@r7,r9
	mov.l	.L3625,r2
	mov	r9,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bf	.L3692
	bra	.L3538
	nop
.L3692:
	mov.w	.L3626,r0
	and	r9,r0
	mov.w	@(r0,r1),r9
	extu.w	r9,r9
.L3539:
	exts.w	r9,r9
	add	r9,r10
	mov.l	r10,@r8
	mov.l	@r7,r1
	add	#2,r1
	bra	.L3533
	mov.l	r1,@r7
	.align 1
.L3531:
	mov	r6,r0
	cmp/eq	#1,r0
	bf	.L3590
	mov	r2,r0
	cmp/eq	#7,r0
	bf.s	.L3590
	mov	#2,r1
.L3536:
	sub	r1,r10
	mov.l	r10,@r8
	bra	.L3533
	mov.l	r10,@(8,r8)
	.align 1
.L3532:
	mov	r6,r0
	cmp/eq	#1,r0
	bf.s	.L3589
	mov.l	r10,@r8
	mov	r2,r0
	cmp/eq	#7,r0
	bf.s	.L3589
	mov	#2,r9
	add	r9,r10
	bra	.L3533
	mov.l	r10,@(8,r8)
	.align 1
.L3529:
	mov.l	@r7,r11
	mov.l	.L3625,r2
	mov	r11,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bf	.L3691
	bra	.L3541
	nop
.L3691:
	mov.w	.L3626,r0
	and	r11,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L3542:
	add	#2,r11
	mov.l	r11,@r7
.L3544:
	mov	r1,r0
	mov.l	.L3627,r2
	shlr8	r0
	shlr2	r0
	shlr2	r0
	mov	#7,r3
	tst	r2,r1
	bt.s	.L3575
	and	r0,r3
	mov.l	@(28,r15),r0
	cmp/eq	r3,r0
	bt	.L3576
	mov.l	.L3628,r2
	mov	r3,r0
	shll2	r0
	add	r2,r0
	mov.l	@(32,r0),r9
.L3576:
	mov.w	.L3629,r2
	tst	r2,r1
	bf	.L3577
	exts.w	r9,r9
.L3577:
	exts.b	r1,r1
	add	r1,r10
	add	r10,r9
	bra	.L3533
	mov.l	r9,@r8
	.align 1
.L3526:
	mov	#4,r1
	cmp/hi	r1,r2
	bt.s	.L3676
	mov	#0,r0
	mova	.L3546,r0
	add	r2,r2
	mov.w	@(r0,r2),r2
	braf	r2
	nop
.L3547:
	.align 1
.L3626:
	.short	2047
.L3629:
	.short	2048
.L3630:
	.align 2
.L3628:
	.long	_cpu
.L3622:
	.long	1671168
.L3625:
	.long	_er_pages
.L3627:
	.long	32768
	.align 2
.L3546:
	.word	.L3551-.L3547
	.word	.L3550-.L3547
	.word	.L3549-.L3547
	.word	.L3548-.L3547
	.word	.L3545-.L3547
	.align 1
.L3579:
	.align 1
.L3694:
	add	#8,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L3575:
	mov.l	.L3631,r2
	mov	r3,r0
	shll2	r0
	bra	.L3576
	mov.l	@(r0,r2),r9
	.align 1
.L3589:
	mov	r6,r9
	add	r9,r10
	bra	.L3533
	mov.l	r10,@(8,r8)
	.align 1
.L3590:
	bra	.L3536
	mov	r6,r1
	.align 1
.L3548:
	mov.l	@r7,r2
	mov.l	.L3641,r3
	mov	r2,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r3),r1
	tst	r1,r1
	bf.s	.L3690
	mov	r2,r10
	bra	.L3564
	nop
.L3690:
	mov.w	.L3652,r0
	and	r2,r0
	mov.w	@(r0,r1),r1
	add	#2,r2
	extu.w	r1,r1
	bra	.L3544
	mov.l	r2,@r7
	.align 1
.L3549:
	mov.l	@r7,r9
	mov.l	.L3641,r2
	mov	r9,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bf	.L3689
	bra	.L3561
	nop
.L3689:
	mov.w	.L3652,r0
	and	r9,r0
	mov.w	@(r0,r1),r2
	extu.w	r2,r2
.L3562:
	exts.w	r2,r1
	add	r9,r1
	mov.l	r1,@r8
	mov.l	@r7,r1
	add	#2,r1
	bra	.L3533
	mov.l	r1,@r7
	.align 1
.L3550:
	mov.l	@r7,r2
	mov.l	.L3641,r10
	mov	r2,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r10),r1
	tst	r1,r1
	bf.s	.L3688
	mov	r2,r9
	bra	.L3555
	nop
.L3688:
	mov.w	.L3652,r0
	and	r2,r0
	mov.w	@(r0,r1),r9
	extu.w	r9,r9
.L3556:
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
	bf.s	.L3687
	shll16	r9
	bra	.L3558
	nop
.L3687:
	mov.w	.L3652,r0
	and	r11,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L3559:
	or	r1,r9
	mov.l	r9,@r8
	mov.l	@r7,r1
	add	#4,r1
	bra	.L3533
	mov.l	r1,@r7
	.align 1
.L3551:
	mov.l	@r7,r9
	mov.l	.L3641,r2
	mov	r9,r4
	shlr8	r4
	shlr	r4
	shlr2	r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bt	.L3552
	mov.w	.L3652,r0
	and	r9,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L3553:
	exts.w	r1,r1
	mov.l	r1,@r8
	mov.l	@r7,r1
	add	#2,r1
	bra	.L3533
	mov.l	r1,@r7
	.align 1
.L3545:
	mov.l	@(36,r15),r0
	cmp/eq	#1,r0
	bt	.L3693
	bra	.L3579
	mov	#0,r0
.L3693:
	mov.l	@r7,r9
	mov.l	.L3641,r10
	mov	r9,r2
	shlr8	r2
	shlr	r2
	shlr2	r2
	mov	r2,r0
	shll2	r0
	mov.l	@(r0,r10),r1
	tst	r1,r1
	bf	.L3686
	bra	.L3568
	nop
.L3686:
	mov.w	.L3652,r0
	and	r9,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L3569:
	mov.l	r1,@(4,r8)
	mov	r6,r0
	mov.l	@r7,r4
	cmp/eq	#4,r0
	add	#2,r4
	bt.s	.L3605
	mov.l	r4,@r7
	cmp/eq	#2,r0
	bf	.L3685
	bra	.L3586
	nop
.L3685:
	mov.w	.L3643,r2
	and	r2,r1
.L3695:
	mov.l	r1,@(4,r8)
	bra	.L3519
	mov	#1,r0
	.align 1
.L3538:
	mov.w	.L3650,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bt	.L3606
.L3540:
	mov.w	.L3651,r0
	and	r9,r0
	mov.w	@(r0,r1),r9
	bra	.L3539
	extu.w	r9,r9
	.align 1
.L3541:
	mov.w	.L3650,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r0
	tst	r0,r0
	bt.s	.L3607
	mov	r11,r2
.L3543:
	mov.w	.L3651,r1
	and	r1,r11
	mov.w	@(r0,r11),r1
	mov	r2,r11
	bra	.L3542
	extu.w	r1,r1
	.align 1
.L3606:
	mov.l	.L3649,r0
	mov.l	r6,@(4,r15)
	jsr	@r0
	mov.l	r7,@r15
	mov	r0,r1
	mov.l	@r15,r7
	bra	.L3540
	mov.l	@(4,r15),r6
	.align 1
.L3607:
	mov.l	.L3649,r0
	mov.l	r6,@(4,r15)
	jsr	@r0
	mov.l	r7,@r15
	mov.l	@r15,r7
	mov.l	@(4,r15),r6
	bra	.L3543
	mov.l	@r7,r2
	.align 1
.L3552:
	mov.w	.L3650,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r1
	tst	r1,r1
	bt	.L3608
.L3554:
	mov.w	.L3651,r0
	and	r9,r0
	mov.w	@(r0,r1),r1
	bra	.L3553
	extu.w	r1,r1
	.align 1
.L3605:
	mov	r4,r0
	shlr8	r0
	shlr	r0
	shlr2	r0
	shll2	r0
	mov	r1,r9
	mov.l	@(r0,r10),r1
	tst	r1,r1
	bt.s	.L3572
	shll16	r9
	mov.w	.L3652,r0
	and	r4,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
.L3573:
	or	r9,r1
	mov.l	r1,@(4,r8)
	mov	#1,r0
	mov.l	@r7,r1
	add	#2,r1
	bra	.L3519
	mov.l	r1,@r7
	.align 1
.L3652:
	.short	2047
.L3643:
	.short	255
.L3650:
	.short	511
.L3651:
	.short	2046
.L3653:
	.align 2
.L3631:
	.long	_cpu
.L3641:
	.long	_er_pages
.L3649:
	.long	_er_unpack_page
	.align 1
.L3564:
	mov.w	.L3663,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r3),r0
	tst	r0,r0
	bt	.L3609
.L3566:
	mov.w	.L3664,r1
	add	#2,r2
	and	r10,r1
	mov.w	@(r0,r1),r1
	mov.l	r2,@r7
	bra	.L3544
	extu.w	r1,r1
	.align 1
.L3558:
	mov.w	.L3663,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r10),r0
	tst	r0,r0
	bt	.L3610
.L3560:
	mov.w	.L3664,r1
	mov	r11,r2
	and	r1,r2
	mov.w	@(r0,r2),r1
	bra	.L3559
	extu.w	r1,r1
	.align 1
.L3561:
	mov.w	.L3663,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r2),r0
	tst	r0,r0
	bt	.L3611
.L3563:
	mov.w	.L3664,r1
	and	r9,r1
	mov.w	@(r0,r1),r2
	bra	.L3562
	extu.w	r2,r2
	.align 1
.L3555:
	mov.w	.L3663,r1
	and	r1,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r10),r0
	tst	r0,r0
	bt	.L3612
.L3557:
	mov.w	.L3664,r1
	and	r1,r9
	mov.w	@(r0,r9),r9
	bra	.L3556
	extu.w	r9,r9
	.align 1
.L3586:
	mov.l	.L3662,r2
	bra	.L3695
	and	r2,r1
	.align 1
.L3568:
	mov.w	.L3663,r4
	and	r2,r4
	mov	r4,r0
	shll2	r0
	mov.l	@(r0,r10),r0
	tst	r0,r0
	bt	.L3613
.L3570:
	mov.w	.L3664,r1
	and	r1,r9
	mov.w	@(r0,r9),r1
	bra	.L3569
	extu.w	r1,r1
	.align 1
.L3612:
	mov.l	.L3671,r0
	mov.l	r6,@(4,r15)
	jsr	@r0
	mov.l	r7,@r15
	mov.l	@r15,r7
	mov.l	@(4,r15),r6
	bra	.L3557
	mov.l	@r7,r2
	.align 1
.L3608:
	mov.l	.L3671,r0
	mov.l	r6,@(4,r15)
	jsr	@r0
	mov.l	r7,@r15
	mov	r0,r1
	mov.l	@r15,r7
	bra	.L3554
	mov.l	@(4,r15),r6
	.align 1
.L3572:
	mov.l	.L3667,r0
	jsr	@r0
	mov.l	r7,@r15
	mov	r0,r1
	bra	.L3573
	mov.l	@r15,r7
	.align 1
.L3610:
	mov.l	.L3671,r0
	mov.l	r6,@(4,r15)
	jsr	@r0
	mov.l	r7,@r15
	mov.l	@r15,r7
	bra	.L3560
	mov.l	@(4,r15),r6
	.align 1
.L3609:
	mov.l	.L3671,r0
	mov.l	r6,@(4,r15)
	jsr	@r0
	mov.l	r7,@r15
	mov.l	@r15,r7
	mov.l	@(4,r15),r6
	bra	.L3566
	mov.l	@r7,r2
	.align 1
.L3611:
	mov.l	.L3671,r0
	mov.l	r6,@(4,r15)
	jsr	@r0
	mov.l	r7,@r15
	mov.l	@r15,r7
	bra	.L3563
	mov.l	@(4,r15),r6
	.align 1
.L3613:
	mov.l	.L3671,r0
	mov.l	r6,@(4,r15)
	jsr	@r0
	mov.l	r7,@r15
	mov.l	@r15,r7
	bra	.L3570
	mov.l	@(4,r15),r6
	.align 1
.L3663:
	.short	511
.L3664:
	.short	2046
.L3672:
	.align 2
.L3662:
	.long	65535
.L3671:
	.long	_er_unpack_page
.L3667:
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
	mov.l	.L3700,r1
	mov	r4,r0
	sts.l	pr,@-r15
	shll2	r0
	mov.l	@(r0,r1),r0
	tst	r0,r0
	bt	.L3699
	mov.w	.L3703,r1
	and	r1,r8
	mov.w	@(r0,r8),r0
	extu.w	r0,r0
	lds.l	@r15+,pr
	rts	
	mov.l	@r15+,r8
	.align 1
.L3699:
	mov.l	.L3702,r0
	jsr	@r0
	nop
	mov.w	.L3703,r1
	and	r1,r8
	mov.w	@(r0,r8),r0
	extu.w	r0,r0
	lds.l	@r15+,pr
	rts	
	mov.l	@r15+,r8
	.align 1
.L3703:
	.short	2046
.L3704:
	.align 2
.L3700:
	.long	_er_pages
.L3702:
	.long	_er_unpack_page
	.size	_er13_rom16.lto_priv.157, .-_er13_rom16.lto_priv.157
	.section	.text.fp62.lto_priv.219,"ax",@progbits
	.align 1
	.global	_fp62.lto_priv.219
	.hidden	_fp62.lto_priv.219
	.type	_fp62.lto_priv.219, @function
_fp62.lto_priv.219:
	mov.l	.L3707,r1
	cmp/eq	r1,r4
	bf	.L3706
	mov.l	.L3708,r0
	jmp	@r0
	mov	#1,r5
.L3706:
	rts	
	mov	#0,r0
.L3709:
	.align 2
.L3707:
	.long	63798
.L3708:
	.long	_fill_longs.constprop.2
	.size	_fp62.lto_priv.219, .-_fp62.lto_priv.219
	.section	.text.er09_ready.lto_priv.179,"ax",@progbits
	.align 1
	.global	_er09_ready.lto_priv.179
	.hidden	_er09_ready.lto_priv.179
	.type	_er09_ready.lto_priv.179, @function
_er09_ready.lto_priv.179:
	mov.l	.L3728,r1
	cmp/hi	r1,r4
	bf.s	.L3726
	mov	#0,r6
.L3710:
	rts	
	mov	r6,r0
	.align 1
.L3726:
	mov.l	.L3729,r2
	mov.l	@(52,r2),r1
	cmp/pl	r1
	bf.s	.L3710
	mov	#1,r1
	mov.l	@(32,r2),r3
	and	r4,r1
	or	r3,r1
	tst	r1,r1
	bf.s	.L3710
	mov	r2,r1
	add	#-92,r1
	mov.b	@(4,r1),r0
	tst	r0,r0
	bf.s	.L3710
	mov	r2,r3
	add	#-108,r3
	mov.b	@(8,r3),r0
	tst	r0,r0
	bf	.L3710
	mov.b	@(5,r1),r0
	tst	r0,r0
	bf.s	.L3710
	mov	r2,r7
	add	#-124,r7
	mov.w	@(8,r7),r0
	cmp/pz	r0
	bf.s	.L3710
	extu.w	r0,r1
	mov	#7,r3
	shlr8	r1
	and	r3,r1
	mov.l	@(20,r7),r3
	cmp/gt	r1,r3
	bt	.L3710
	mov.l	@(56,r2),r1
	tst	r1,r1
	bf.s	.L3710
	add	#64,r2
	mov.l	@(0,r2),r1
	tst	r1,r1
	bf	.L3710
	mov.l	@(4,r2),r1
	tst	r1,r1
	bf	.L3710
	mov.l	@(8,r2),r1
	tst	r1,r1
	bf	.L3710
	mov.w	.L3730,r1
	cmp/eq	r1,r4
	bt.s	.L3727
	add	#10,r1
	mov.l	.L3731,r1
	cmp/eq	r1,r4
	bf.s	.L3710
	mov	#1,r6
	mov.l	@(4,r7),r2
	add	#8,r1
	mov	#-1,r0
	cmp/eq	r1,r2
	bra	.L3710
	negc	r0,r6
	.align 1
.L3727:
	mov.l	@(4,r7),r2
	mov	#-1,r0
	cmp/eq	r1,r2
	bra	.L3710
	negc	r0,r6
	.align 1
.L3730:
	.short	19814
.L3732:
	.align 2
.L3728:
	.long	1048566
.L3729:
	.long	_cpu+188
.L3731:
	.long	45508
	.size	_er09_ready.lto_priv.179, .-_er09_ready.lto_priv.179
	.section	.text.er_scale_resident_enabled.lto_priv.307,"ax",@progbits
	.align 1
	.global	_er_scale_resident_enabled.lto_priv.307
	.hidden	_er_scale_resident_enabled.lto_priv.307
	.type	_er_scale_resident_enabled.lto_priv.307, @function
_er_scale_resident_enabled.lto_priv.307:
	mov.l	.L3736,r1
	mov.l	@r1,r1
	tst	r1,r1
	bt	.L3735
	mov.l	.L3737,r2
	mov.l	@r2,r2
	cmp/eq	r1,r2
	rts	
	movt	r0
	.align 1
.L3735:
	rts	
	mov	#0,r0
.L3738:
	.align 2
.L3736:
	.long	_er13_overlay_executor
.L3737:
	.long	_er_scale_trusted_executor.lto_priv.338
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
	mov.l	.L4465,r0
	sts.l	pr,@-r15
	add	#-100,r15
	jsr	@r0
	mov.l	r4,@(28,r15)
	mov	#0,r1
	tst	r0,r0
	bt.s	.L4025
	mov.l	r1,@(44,r15)
	mov.l	.L4479,r2
	add	#124,r2
	bra	.L3740
	mov.l	r2,@(48,r15)
.L3755:
	bt	.L3756
	bra	.L4454
	mov	r8,r5
.L3756:
	add	r2,r10
.L4815:
	mov	r10,r0
	tst	#1,r0
	bf	.L3759
	bra	.L4455
	mov	r8,r0
.L3759:
	mov.l	@(44,r15),r3
.L4818:
	tst	r3,r3
	bf	.L4720
.L4025:
	mov.w	.L4860,r14
	braf	r14
	mov	#0,r0
.L4860:
	.word .L3739-.L4860
.L3742:
	mov.l	.L4467,r0
	jsr	@r0
	nop
	tst	r0,r0
	bt.s	.L4834
	mov.l	@(28,r15),r0
	mov.l	.L4468,r0
	jsr	@r0
	mov.l	@(28,r15),r4
	tst	r0,r0
	bt.s	.L4834
	mov.l	@(28,r15),r0
.L4015:
	mov.l	.L4479,r2
	mov.l	@(48,r15),r3
	mov.l	@(0,r2),r2
	mov.l	@(52,r3),r1
	cmp/pl	r1
	bf.s	.L4720
	mov.l	r2,@(28,r15)
	mov.l	.L4470,r1
	cmp/hi	r1,r2
	bt	.L4720
	mov	r2,r0
	tst	#1,r0
	bt	.L4779
.L4720:
	mov.w	.L4861,r1
	braf	r1
	nop
.L4861:
	.word .L4026-.L4861
.L4779:
	mov.l	.L4471,r1
	cmp/hi	r1,r2
	bt	.L4811
	mov.w	.L4862,r1
	braf	r1
	shlr2	r0
.L4862:
	.word .L4456-.L4862
.L4811:
	mov.l	@(28,r15),r0
	mov.l	.L4472,r2
	mov.w	.L4473,r1
	add	r0,r2
	cmp/hi	r1,r2
	bt	.L4020
	mov.w	.L4863,r2
	braf	r2
	mov	#47,r1
.L4863:
	.word .L4457-.L4863
.L4020:
	mov	#1,r2
.L4832:
	mov.l	r2,@(44,r15)
.L3740:
	mov.l	@(28,r15),r0
	mov.l	.L4474,r1
	mov.w	.L4475,r2
	add	r0,r1
	cmp/hi	r2,r1
	bf	.L3742
.L4834:
	mov.l	.L4482,r1
	shlr8	r0
	shlr	r0
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r1),r1
	tst	r1,r1
	bt.s	.L4458
	mov.l	@(28,r15),r3
	mov.w	.L4483,r0
	and	r3,r0
	mov.w	@(r0,r1),r1
	extu.w	r1,r1
	bra	.L3747
	mov.l	r1,@(32,r15)
.L4458:
	mov.l	.L4484,r0
	jsr	@r0
	mov.l	@(28,r15),r4
	mov.l	r0,@(32,r15)
.L3747:
	mov.l	@(32,r15),r9
	mov.l	@(28,r15),r12
.L4017:
	mov	r12,r4
	mov.l	.L4479,r7
	mov	#64,r0
	add	#2,r4
	mov.l	r4,@(r0,r15)
	mov.w	@(8,r7),r0
	mov.l	.L4480,r1
	extu.w	r0,r0
	mov.l	r0,@(28,r15)
	and	r9,r1
	mov.w	.L4481,r0
	cmp/eq	r0,r1
	bt	.L4809
	bra	.L3748
	mov	r9,r8
.L4809:
	mov.l	r9,@(32,r15)
	mov	#15,r8
	mov.l	@(32,r15),r0
	mov	r4,r2
	mov.l	@(28,r15),r9
	shlr8	r0
	and	r0,r8
	mov.l	@(32,r15),r0
	mov.l	r12,@(28,r15)
	tst	#255,r0
	extu.b	r0,r11
	bf.s	.L3750
	exts.b	r0,r10
	mov	r4,r0
	shlr8	r0
	shlr	r0
	mov.l	.L4482,r1
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r1),r1
	tst	r1,r1
	bt	.L3751
	mov.w	.L4483,r0
	and	r4,r0
	mov.w	@(r0,r1),r0
	bra	.L3752
	extu.w	r0,r0
.L3751:
	mov.l	.L4484,r0
	jsr	@r0
	mov.l	r4,@(24,r15)
	mov.l	@(24,r15),r2
.L3752:
	exts.w	r0,r10
	mov	#64,r0
	mov.l	@(r0,r15),r1
	add	#2,r1
	mov.l	r1,@(r0,r15)
.L3750:
	mov	r8,r0
	cmp/eq	#6,r0
	bf.s	.L3753
	cmp/eq	#7,r0
	mov	r9,r0
	tst	#4,r0
	bra	.L3754
	movt	r1
.L3753:
	bt	.L4808
	bra	.L3755
	cmp/eq	#1,r0
.L4808:
	mov	r9,r0
	tst	#4,r0
	mov	#-1,r1
	bra	.L3754
	negc	r1,r1
.L4454:
	mov.l	.L4485,r0
	mov.l	r2,@(24,r15)
	jsr	@r0
	mov	r9,r4
	tst	r0,r0
	bf.s	.L4725
	mov.l	@(24,r15),r2
	bra	.L4814
	tst	r11,r11
.L3754:
	tst	r1,r1
	bt	.L4807
.L4725:
	bra	.L4815
	add	r2,r10
.L4807:
	bra	.L3757
	tst	r11,r11
.L4455:
	cmp/eq	#1,r0
	bf.s	.L4036
	mov	#10,r8
	mov.l	.L4489,r1
	mov	#1,r6
	mov.l	.L4487,r0
	mov	#4,r5
	mov.l	@(60,r1),r8
	add	#-4,r8
	jsr	@r0
	mov	r8,r4
	tst	r0,r0
	bt	.L4726
	mov.l	.L4488,r1
	mov	#64,r0
	mov	r8,r4
	jsr	@r1
	mov.l	@(r0,r15),r5
	mov.l	.L4489,r3
	mov.l	r8,@(60,r3)
	mov	#18,r8
.L4036:
	mov	#64,r0
	mov.l	r10,@(r0,r15)
.L4727:
	mov.w	.L4864,r3
	braf	r3
	mov	#64,r0
.L4864:
	.word .L4816-.L4864
.L3757:
.L4814:
	bf.s	.L4727
	mov	#8,r8
	bra	.L4817
	mov	#12,r8
	.align 1
.L4473:
	.short	893
.L4475:
	.short	2177
.L4483:
	.short	2047
.L4481:
	.short	24576
.L4490:
	.align 2
.L4465:
	.long	_er09_ready.lto_priv.179
.L4479:
	.long	_cpu+64
.L4467:
	.long	_er_scale_resident_enabled.lto_priv.307
.L4468:
	.long	_er_native_objects
.L4470:
	.long	1048566
.L4471:
	.long	427007
.L4472:
	.long	-430066
.L4474:
	.long	-394512
.L4482:
	.long	_er_pages
.L4484:
	.long	_er_rom16.lto_priv.154
.L4480:
	.long	61440
.L4485:
	.long	_er09_condition
.L4489:
	.long	_cpu
.L4487:
	.long	_er09_span
.L4488:
	.long	_fw4.lto_priv.163
.L3748:
	shlr8	r8
	shlr2	r8
	shlr2	r8
	mov	r8,r0
	cmp/eq	#4,r0
	bf.s	.L4835
	mov	r9,r0
	mov.w	.L4491,r1
	cmp/eq	r1,r9
	bf.s	.L4804
	add	#4,r1
	mov.w	.L4865,r0
	braf	r0
	mov.l	r9,@(32,r15)
.L4865:
	.word .L4437-.L4865
.L4804:
	cmp/eq	r1,r9
	bf.s	.L3763
	mov	r9,r0
	mov.l	.L4498,r2
	mov	#0,r6
	mov.l	.L4493,r0
	mov	#4,r5
	mov.l	@(60,r2),r8
	mov.l	r9,@(32,r15)
	mov	r8,r4
	mov.l	@(28,r15),r9
	jsr	@r0
	mov.l	r12,@(28,r15)
	tst	r0,r0
	bt	.L4726
	mov.l	.L4494,r1
	mov.l	.L4495,r2
	and	r8,r1
	cmp/hi	r2,r1
	bf	.L4726
	mov.l	.L4496,r0
	jsr	@r0
	mov	r8,r4
	tst	#1,r0
	bt	.L4730
.L4726:
	bra	.L4818
	mov.l	@(44,r15),r3
.L4730:
	mov.l	.L4498,r3
	mov	#64,r4
	add	#4,r8
	add	r15,r4
	mov.l	r8,@(60,r3)
	mov	#16,r8
	mov.w	.L4866,r3
	braf	r3
	mov.l	r0,@(0,r4)
.L4866:
	.word .L3762-.L4866
.L3763:
.L4835:
	shlr2	r0
	shlr	r0
	mov	#7,r1
	mov	r0,r6
	and	r1,r6
	mov	r9,r1
	shlr8	r1
	mov	r9,r3
	mov	r8,r7
	shlr	r1
	shlr2	r3
	add	#-1,r7
	mov	#2,r2
	mov	#63,r5
	mov	#7,r10
	mov	#7,r11
	shlr2	r3
	mov.l	r0,@(40,r15)
	cmp/hi	r2,r7
	and	r9,r5
	and	r9,r10
	and	r1,r11
	bf.s	.L4803
	shlr2	r3
	bra	.L3764
	mov	#3,r14
.L4803:
	mov	r8,r0
	mov	#7,r13
	cmp/eq	#1,r0
	and	r3,r13
	bt.s	.L3765
	mov	#1,r14
	cmp/eq	#3,r0
	bt.s	.L3765
	mov	#2,r14
	mov	#4,r14
.L3765:
	mov	r14,r0
	cmp/eq	#1,r0
	mov	r13,r0
	movt	r7
	cmp/eq	#1,r0
	bf.s	.L4122
	tst	r7,r7
	bf	.L4731
.L4122:
	mov	r1,r0
	tst	#6,r0
	bt.s	.L4123
	mov	r13,r0
	cmp/eq	#7,r0
	bt	.L4731
.L4123:
	mov	r6,r0
	cmp/eq	#7,r0
	bf.s	.L4124
	mov	#4,r1
	cmp/hi	r1,r10
	bf	.L4124
.L4731:
	bra	.L4818
	mov.l	@(44,r15),r3
.L4124:
	mov	r3,r0
	mov	#6,r8
	tst	#6,r0
	bt.s	.L4802
	and	r3,r8
	bra	.L3769
	mov.l	@(40,r15),r0
.L4802:
	mov	r6,r0
	cmp/eq	#5,r0
	mov.l	r10,@(36,r15)
	mov	r11,r10
	mov	r14,r11
	movt	r14
	tst	r13,r13
	movt	r1
	mov.l	r9,@(32,r15)
	tst	r7,r7
	mov.l	@(28,r15),r9
	and	r1,r14
	mov.l	r12,@(28,r15)
	bt.s	.L3770
	mov	r6,r12
	tst	r14,r14
	bt.s	.L4836
	mov	r11,r0
	mov.l	@(36,r15),r1
	mov	r4,r0
	mov.l	.L4498,r3
	shll2	r1
	shlr8	r0
	add	r3,r1
	shlr	r0
	mov.l	.L4499,r3
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r3),r3
	tst	r3,r3
	bt.s	.L3771
	mov.l	@(32,r1),r1
	mov.w	.L4500,r0
	and	r4,r0
	mov.w	@(r0,r3),r0
	bra	.L3772
	extu.w	r0,r0
	.align 1
.L4491:
	.short	20081
.L4500:
	.short	2047
.L4501:
	.align 2
.L4498:
	.long	_cpu
.L4493:
	.long	_er09_span
.L4494:
	.long	16777215
.L4495:
	.long	1654783
.L4496:
	.long	_fr4.lto_priv.160
.L4499:
	.long	_er_pages
.L3771:
	mov.l	.L4520,r0
	mov.l	r1,@(12,r15)
	jsr	@r0
	mov.l	r5,@(16,r15)
	mov.l	@(16,r15),r5
	mov.l	@(12,r15),r1
.L3772:
	exts.w	r0,r0
	mov.l	.L4513,r2
	add	r1,r0
	mov.l	.L4514,r4
	and	r0,r2
	mov.w	.L4515,r1
	add	r4,r2
	cmp/hi	r1,r2
	bt.s	.L3770
	and	r1,r0
	mov.l	.L4506,r1
	mov.w	.L4507,r3
	mov.b	@(r0,r1),r1
	mov	r10,r0
	mov.l	.L4526,r10
	shll2	r0
	extu.b	r1,r1
	add	r0,r10
	mov.l	@r10,r2
	tst	r1,r1
	and	r3,r2
	or	r1,r2
	mov.l	r2,@r10
	mov	#-16,r2
	bf.s	.L3773
	and	r9,r2
	mov	#4,r8
.L3773:
	mov	r1,r0
.L4447:
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r9
	shll2	r9
	add	r9,r9
	or	r2,r9
	or	r8,r9
.L4448:
	mov	#64,r0
	mov.l	@(r0,r15),r1
	add	#2,r1
	mov.l	r1,@(r0,r15)
	mov	#12,r8
.L4817:
	mov.w	.L4867,r0
	braf	r0
	mov	#64,r0
.L4867:
	.word .L4816-.L4867
.L3770:
	mov	r11,r0
.L4836:
	cmp/eq	#2,r0
	bf.s	.L3774
	tst	r14,r14
	bt.s	.L4837
	mov.l	@(40,r15),r0
	mov.l	@(36,r15),r0
	mov.l	.L4526,r3
	shll2	r0
	mov.l	.L4510,r11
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
	bt	.L3775
	mov.w	.L4519,r0
	and	r4,r0
	mov.w	@(r0,r1),r0
	bra	.L3776
	extu.w	r0,r0
.L3775:
	mov.l	.L4520,r0
	jsr	@r0
	nop
.L3776:
	exts.w	r0,r0
	mov	r0,r3
	add	r8,r3
	mov	r3,r0
	mov	#1,r8
	tst	#1,r0
	bf.s	.L4734
	and	r3,r8
	mov.l	.L4513,r4
	mov.l	.L4514,r2
	and	r3,r4
	mov.w	.L4515,r1
	add	r4,r2
	cmp/hi	r1,r2
	bt.s	.L3777
	swap.w	r3,r1
	mov.w	.L4516,r0
	shlr	r4
	mov.l	.L4517,r1
	and	r0,r4
	mov.w	.L4518,r0
	add	r4,r0
	add	r0,r0
	mov.w	@(r0,r1),r0
	bra	.L3778
	extu.w	r0,r0
.L3777:
	mov	r1,r0
	tst	#240,r0
	bf.s	.L4734
	mov	r4,r1
	shlr8	r1
	shlr	r1
	shlr2	r1
	shll2	r1
	mov	r1,r0
	mov.l	@(r0,r11),r1
	tst	r1,r1
	bt.s	.L3779
	mov	r3,r0
	mov.w	.L4519,r2
	and	r2,r0
	mov.w	@(r0,r1),r0
	bra	.L3778
	extu.w	r0,r0
.L3779:
	mov.l	.L4520,r0
	jsr	@r0
	nop
.L3778:
	mov.l	.L4526,r1
	shll2	r10
	mov	#-16,r2
	add	r1,r10
	mov.w	r0,@(2,r10)
	tst	r0,r0
	bf.s	.L3780
	and	r9,r2
	mov	#4,r8
.L3780:
	bra	.L4447
	swap.b	r0,r0
.L3774:
	mov.l	@(40,r15),r0
.L4837:
	tst	#6,r0
	bf.s	.L3781
	mov.l	@(36,r15),r0
	tst	r12,r12
	bf.s	.L3782
	shll2	r0
	mov.l	.L4526,r1
	mov	#4,r8
	bra	.L3783
	mov.l	@(r0,r1),r5
.L3782:
	mov.l	.L4526,r2
	mov	#4,r8
	add	r2,r0
	bra	.L3783
	mov.l	@(32,r0),r5
.L3781:
	mov.l	.L4524,r0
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
	bf	.L4736
.L4734:
	bra	.L4818
	mov.l	@(44,r15),r3
.L4736:
	mov.b	@(15,r8),r0
	mov.l	@(4,r8),r5
	extu.b	r0,r8
	add	#4,r8
.L3783:
	mov	r13,r0
	cmp/eq	#1,r0
	bf.s	.L3784
	mov	r11,r0
	cmp/eq	#2,r0
	bf	.L3785
	exts.w	r5,r5
.L3785:
	mov.l	.L4526,r1
	shll2	r10
	add	r1,r10
	mov.w	.L4868,r0
	braf	r0
	mov.l	r5,@(32,r10)
.L4868:
	.word .L3762-.L4868
.L3784:
	cmp/eq	#4,r0
	bf.s	.L3786
	shll2	r10
	mov.l	.L4526,r0
	bra	.L3787
	mov.l	r5,@(r0,r10)
	.align 1
.L4515:
	.short	16383
.L4507:
	.short	-256
.L4519:
	.short	2047
.L4516:
	.short	8191
.L4518:
	.short	16400
.L4527:
	.align 2
.L4520:
	.long	_er_rom16.lto_priv.154
.L4513:
	.long	16777215
.L4514:
	.long	-1654784
.L4506:
	.long	_board+32800
.L4526:
	.long	_cpu
.L4510:
	.long	_er_pages
.L4517:
	.long	_board
.L4524:
	.long	_er10_operand
.L3786:
	cmp/eq	#2,r0
	bf.s	.L3788
	mov	r5,r0
	mov.l	.L4534,r2
	add	r10,r2
	bra	.L3787
	mov.w	r0,@(2,r2)
.L3788:
	mov.l	.L4534,r0
	mov.w	.L4530,r2
	add	r10,r0
	mov.l	@r0,r1
	and	r2,r1
	extu.b	r5,r2
	or	r2,r1
	mov.l	r1,@r0
.L3787:
	mov	r9,r4
	mov.l	.L4546,r0
	jsr	@r0
	mov	r11,r6
	mov.w	.L4869,r3
	braf	r3
	mov	r0,r9
.L4869:
	.word .L3762-.L4869
.L3769:
	tst	#6,r0
	bt.s	.L4801
	tst	r6,r6
	bra	.L3789
	nop
.L4801:
	bf.s	.L3790
	mov	r10,r0
	mov.l	.L4534,r2
	shll2	r0
	bra	.L3791
	mov.l	@(r0,r2),r1
.L3790:
	mov.l	.L4534,r3
	shll2	r10
	add	r3,r10
	mov.l	@(32,r10),r1
.L3791:
	mov	r14,r0
	cmp/eq	#2,r0
	movt	r10
	mov	r13,r0
	tst	r6,r6
	movt	r2
	cmp/eq	#5,r0
	bf.s	.L3792
	and	r2,r10
	tst	r10,r10
	bt.s	.L4838
	mov	#2,r2
	mov.l	.L4534,r3
	mov	r11,r2
	shll2	r2
	mov	r4,r0
	add	r3,r2
	shlr8	r0
	shlr	r0
	mov.l	@(32,r2),r8
	shlr2	r0
	mov.l	.L4535,r2
	shll2	r0
	mov.l	@(r0,r2),r2
	tst	r2,r2
	bt	.L3793
	mov.w	.L4536,r0
	and	r4,r0
	mov.w	@(r0,r2),r0
	bra	.L3794
	extu.w	r0,r0
.L3793:
	mov.l	.L4537,r0
	jsr	@r0
	mov.l	r1,@(12,r15)
	mov.l	@(12,r15),r1
.L3794:
	exts.w	r0,r0
	add	r8,r0
	mov	#1,r2
	tst	#1,r0
	bf.s	.L3792
	and	r0,r2
	mov.l	.L4538,r3
	mov.l	.L4539,r4
	and	r0,r3
	mov.w	.L4540,r7
	add	r4,r3
	cmp/hi	r7,r3
	bt	.L3792
	mov.w	.L4541,r3
	mov	r1,r14
	mov.l	r9,@(32,r15)
	and	r3,r0
	mov.l	.L4542,r3
	extu.w	r1,r1
	mov.l	@(28,r15),r9
	tst	r1,r1
	mov.w	r1,@(r0,r3)
	mov	#-16,r3
	mov.l	r12,@(28,r15)
	bf.s	.L3795
	and	r9,r3
	mov	#4,r2
.L3795:
	swap.b	r14,r0
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r9
	shll2	r9
	add	r9,r9
	or	r3,r9
	bra	.L4448
	or	r2,r9
.L3792:
	mov	#2,r2
.L4838:
	mov	r13,r5
	mov.l	.L4543,r0
	mov	r15,r8
	mov.l	r2,@(8,r15)
	shll2	r5
	mov	#0,r2
	mov.l	r2,@(4,r15)
	add	#68,r8
	mov	#8,r2
	mov	r15,r7
	add	r5,r5
	mov.l	r1,@(12,r15)
	add	#64,r7
	mov.l	r2,@r15
	mov	r14,r6
	or	r11,r5
	jsr	@r0
	mov	r8,r4
	tst	r0,r0
	bf.s	.L3796
	mov.l	@(12,r15),r1
	tst	r10,r10
	bt.s	.L4737
	mov	r13,r0
	cmp/eq	#5,r0
	bf.s	.L4737
	mov	r1,r7
	mov.l	.L4544,r0
	mov.l	@r8,r6
	mov	r9,r5
	jsr	@r0
	mov	r12,r4
	cmp/eq	#1,r0
	mov.l	r13,@-r15
	mov.w	.L4870,r13
	braf	r13
	mov.l	@r15+,r13
.L4870:
	.word .L4819-.L4870
.L3796:
	mov	r14,r11
	mov	r13,r0
	cmp/eq	#4,r0
	mov	r1,r6
	mov	r11,r0
	mov	r1,r14
	mov.l	.L4545,r1
	movt	r10
	cmp/eq	#4,r0
	movt	r7
	mov	r8,r4
	mov.l	r9,@(32,r15)
	and	r10,r7
	mov.l	@(28,r15),r9
	mov	r11,r5
	jsr	@r1
	mov.l	r12,@(28,r15)
	mov.l	.L4546,r0
	mov	r9,r4
	mov	r11,r6
	jsr	@r0
	mov	r14,r5
	mov	r0,r9
	mov.b	@(15,r8),r0
	cmp/pl	r10
	extu.b	r0,r0
	bt.s	.L4800
	mov	#2,r8
	bra	.L4820
	mov	#4,r8
.L4800:
	bra	.L4821
	add	r0,r8
.L3789:
	mov.w	.L4547,r1
	cmp/eq	r1,r9
	bf.s	.L4438
	mov	r11,r10
	mov.l	.L4548,r1
	cmp/eq	r1,r12
	bf	.L4799
	bra	.L4449
	nop
.L4799:
	mov.l	r9,@(32,r15)
	mov.l	@(28,r15),r9
	mov	r14,r11
	mov.l	r12,@(28,r15)
	bra	.L3799
	mov	#16,r5
	.align 1
.L4530:
	.short	-256
.L4536:
	.short	2047
.L4540:
	.short	16382
.L4541:
	.short	16383
.L4547:
	.short	13520
.L4549:
	.align 2
.L4534:
	.long	_cpu
.L4546:
	.long	_er09_nz
.L4535:
	.long	_er_pages
.L4537:
	.long	_er_rom16.lto_priv.154
.L4538:
	.long	16777215
.L4539:
	.long	-1654784
.L4542:
	.long	_board+32800
.L4543:
	.long	_er09_ea
.L4544:
	.long	_er12_deco_write_word
.L4545:
	.long	_er09_write
.L4548:
	.long	39712
.L4438:
	mov.l	r9,@(32,r15)
	mov.l	@(28,r15),r9
	mov	r14,r11
	mov.l	r12,@(28,r15)
.L3799:
	mov	#1,r1
	mov.l	.L4568,r12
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
	bf.s	.L4740
	mov	r12,r2
.L4737:
	bra	.L4818
	mov.l	@(44,r15),r3
.L4740:
	mov	r13,r5
	mov.b	@(14,r8),r0
	shll2	r5
	add	r5,r5
	tst	r0,r0
	bt.s	.L4045
	or	r10,r5
	mov.b	@(13,r8),r0
	mov.l	@(8,r8),r3
	bra	.L3800
	extu.b	r0,r1
.L4045:
	mov	#8,r1
	mov	#0,r3
.L3800:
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
	bt.s	.L4741
	mov	r11,r5
	mov.l	.L4551,r0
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
	mov.l	.L4571,r1
	mov	r10,r6
	mov	r11,r5
	jsr	@r1
	mov	r12,r4
	mov	r13,r0
	cmp/eq	#1,r0
	bt.s	.L3801
	mov	r9,r4
	mov.l	.L4556,r0
	mov	r11,r6
	jsr	@r0
	mov	r10,r5
	mov	r0,r9
.L3801:
	mov.b	@(15,r8),r0
	extu.b	r0,r8
	mov.b	@(15,r12),r0
	extu.b	r0,r0
	add	r0,r8
	mov	r13,r0
	cmp/eq	#4,r0
	bt.s	.L4742
	mov	#2,r0
	mov	#4,r0
.L4742:
	bra	.L4821
	add	r0,r8
.L3764:
	mov.l	.L4554,r2
	and	r3,r14
	mov	r14,r0
	mov.b	@(r0,r2),r13
	mov	#14,r2
	cmp/hi	r2,r8
	bt.s	.L4741
	extu.b	r13,r13
	mov	r8,r7
	mova	.L3805,r0
	add	r7,r7
	mov.w	@(r0,r7),r2
	braf	r2
	nop
.L3806:
	.align 2
.L3805:
	.word	.L3812-.L3806
	.word	.L3759-.L3806
	.word	.L3759-.L3806
	.word	.L3759-.L3806
	.word	.L3811-.L3806
	.word	.L3810-.L3806
	.word	.L3759-.L3806
	.word	.L3809-.L3806
	.word	.L3808-.L3806
	.word	.L3808-.L3806
	.word	.L3759-.L3806
	.word	.L3808-.L3806
	.word	.L3808-.L3806
	.word	.L3807-.L3806
	.word	.L3804-.L3806
	.align 1
.L3809:
	mov.l	r9,@(32,r15)
	mov.l	@(32,r15),r1
	mov.l	@(28,r15),r9
	swap.b	r1,r0
	tst	#1,r0
	bt.s	.L4746
	mov.l	r12,@(28,r15)
.L4741:
	bra	.L4818
	mov.l	@(44,r15),r3
.L4746:
	mov.l	.L4567,r2
	mov	r11,r0
	exts.b	r1,r5
	shll2	r0
	mov.l	r5,@(r0,r2)
	mov	r9,r4
	mov.l	.L4556,r0
	mov	#4,r6
	jsr	@r0
	mov	#4,r8
	mov.w	.L4871,r3
	braf	r3
	mov	r0,r9
.L4871:
	.word .L3762-.L4871
.L3810:
	mov.w	.L4557,r1
	cmp/eq	r1,r9
	bf.s	.L4047
	mov	r4,r2
	mov.l	.L4558,r1
	cmp/eq	r1,r12
	bf.s	.L4048
	mov	#45,r5
	mov.l	.L4559,r1
	mov.l	@r1,r0
	tst	r0,r0
	bt	.L4798
	bra	.L4822
	mov	r15,r7
.L4798:
	mov.l	r9,@(32,r15)
	mov	r11,r10
	mov.l	@(28,r15),r9
	mov	r13,r11
	mov.l	r12,@(28,r15)
	mov.l	.L4560,r2
	bra	.L3813
	mov	r6,r12
.L4047:
	mov.l	r10,@(36,r15)
	mov.l	r9,@(32,r15)
	mov	r11,r10
	mov.l	@(28,r15),r9
	mov	r13,r11
	mov.l	r12,@(28,r15)
	mov	r6,r12
	bra	.L3813
	mov.l	@(36,r15),r8
.L4048:
	mov.l	r9,@(32,r15)
	mov	r11,r10
	mov.l	@(28,r15),r9
	mov.l	r12,@(28,r15)
	mov	r13,r11
	mov	r6,r12
.L3813:
	mov	r11,r0
	cmp/eq	#8,r0
	bt	.L4797
	bra	.L3814
	mov	r12,r0
.L4797:
	mov.l	@(32,r15),r0
	mov	#15,r10
	shlr8	r0
	and	r0,r10
	mov	r12,r0
	cmp/eq	#1,r0
	bf.s	.L3815
	mov.l	@(32,r15),r0
	mov	r2,r0
	shlr8	r0
	shlr	r0
	mov.l	.L4561,r1
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r1),r1
	tst	r1,r1
	bt	.L3816
	mov.w	.L4562,r0
	and	r2,r0
	mov.w	@(r0,r1),r0
	bra	.L3817
	extu.w	r0,r11
.L3816:
	mov.l	.L4563,r0
	jsr	@r0
	mov	r2,r4
	mov	r0,r11
.L3817:
	mov	#64,r0
	mov.l	@(r0,r15),r1
	mov	r10,r5
	add	#2,r1
	mov.l	r1,@(r0,r15)
	mov.l	.L4569,r0
	jsr	@r0
	mov	r9,r4
	tst	r0,r0
	bt	.L4805
	bra	.L4817
	mov	#12,r8
.L4805:
	mov.l	.L4567,r0
	shll2	r8
	mov.l	.L4566,r3
	mov.l	@(r0,r8),r1
	add	#-1,r1
	extu.w	r1,r1
	cmp/eq	r3,r1
	bt.s	.L4051
	mov.l	@(28,r15),r2
	exts.w	r11,r0
	add	r2,r0
	tst	#1,r0
	bf.s	.L4747
	add	#2,r0
	mov	#64,r3
	add	r15,r3
	mov.l	r0,@(0,r3)
	bra	.L3818
	mov	#10,r3
.L4051:
	mov	#14,r3
.L3818:
	mov.l	.L4567,r2
	mov	r1,r0
	add	r8,r2
	mov.w	r0,@(2,r2)
	bra	.L3762
	mov	r3,r8
.L3815:
	tst	#6,r0
	bt.s	.L4125
	mov	r12,r0
	cmp/eq	#7,r0
	bt	.L4747
.L4125:
	mov	#2,r1
	mov.l	.L4568,r0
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
	bt	.L4747
	mov.l	.L4569,r0
	mov	r10,r5
	jsr	@r0
	mov	r9,r4
	tst	r0,r0
	bt.s	.L3820
	mov	#0,r10
	mov.w	.L4570,r10
.L3820:
	mov	r8,r4
	mov.l	.L4571,r1
	mov	#0,r7
	mov	r10,r6
	jsr	@r1
	mov	#1,r5
	mov.b	@(15,r8),r0
	tst	r12,r12
	extu.b	r0,r0
	bf.s	.L4748
	mov	#8,r8
	tst	r10,r10
	bf.s	.L4748
	mov	#6,r8
	mov	#4,r8
.L4820:
.L4748:
	bra	.L4821
	add	r0,r8
	.align 1
.L4557:
	.short	21357
.L4562:
	.short	2047
.L4570:
	.short	255
.L4572:
	.align 2
.L4568:
	.long	_er09_ea
.L4551:
	.long	_er09_read
.L4571:
	.long	_er09_write
.L4556:
	.long	_er09_nz
.L4554:
	.long	_er09_sizes
.L4567:
	.long	_cpu
.L4558:
	.long	440366
.L4559:
	.long	_er13_overlay_executor
.L4560:
	.long	440368
.L4561:
	.long	_er_pages
.L4563:
	.long	_er_rom16.lto_priv.154
.L4569:
	.long	_er09_condition
.L4566:
	.long	65535
.L3814:
	cmp/eq	#1,r0
	bf.s	.L4126
	mov	r11,r0
	cmp/eq	#1,r0
	bt	.L4747
.L4126:
	mov.l	@(32,r15),r0
	tst	#6,r0
	bt.s	.L4127
	mov	r12,r0
	cmp/eq	#7,r0
	bf	.L4127
.L4747:
	bra	.L4818
	mov.l	@(44,r15),r3
.L4127:
	tst	r10,r10
	bf.s	.L4839
	mov	r12,r0
	mov	#8,r10
.L4839:
	cmp/eq	#1,r0
	bf.s	.L3825
	add	#8,r8
	mov.l	.L4586,r0
	mov	r8,r1
	shll2	r1
	mov.l	@(r0,r1),r2
	mov	r10,r1
	mov.l	@(32,r15),r0
	swap.b	r0,r0
	tst	#1,r0
	bt.s	.L3827
	add	r2,r1
	mov	r2,r1
	sub	r10,r1
.L3827:
	mov.l	.L4586,r2
	mov	r8,r0
	shll2	r0
	mov.l	r1,@(r0,r2)
	bra	.L3762
	mov	#8,r8
.L3825:
	mov.l	.L4587,r0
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
	bt.s	.L4750
	mov.l	@(32,r15),r4
	swap.b	r4,r0
	tst	#1,r0
	bf.s	.L3828
	mov.l	@(4,r8),r5
	mov	r10,r13
	add	r5,r13
	bra	.L3829
	mov	#1,r1
.L3828:
	mov	r5,r13
	sub	r10,r13
	mov	#2,r1
.L3829:
	mov.l	.L4576,r0
	mov	r9,r4
	mov.l	r1,@(4,r15)
	mov	r13,r7
	mov	r10,r6
	jsr	@r0
	mov.l	r11,@r15
	mov.l	.L4577,r1
	mov	r0,r9
	mov	#0,r7
	mov	r13,r6
	mov	r11,r5
	jsr	@r1
	mov	r8,r4
	mov.b	@(15,r8),r0
	tst	r12,r12
	extu.b	r0,r1
	bf.s	.L3830
	mov	r11,r0
	cmp/eq	#4,r0
	bt.s	.L4751
	mov	#8,r8
	mov	#4,r8
.L4751:
	bra	.L4823
	add	r1,r8
.L3830:
	cmp/eq	#4,r0
	bf.s	.L4751
	mov	#8,r8
	bra	.L3964
	mov	#12,r8
.L3812:
	mov.w	.L4578,r1
	cmp/eq	r1,r9
	bf.s	.L4439
	mov	r4,r2
	mov.l	.L4579,r1
	cmp/eq	r1,r12
	bf.s	.L4058
	mov	#2,r0
	mov.l	.L4580,r1
	mov.l	@r1,r0
	tst	r0,r0
	bt.s	.L4059
	mov	#18,r5
	mov	r15,r7
.L4822:
	add	#60,r7
	mov	r9,r6
	mov.l	.L4581,r5
	jsr	@r0
	mov	r12,r4
	bra	.L4819
	cmp/eq	#1,r0
.L4058:
	mov.l	r9,@(32,r15)
	mov	r11,r10
	mov.l	@(28,r15),r9
	mov	r4,r2
	mov.l	r12,@(28,r15)
	mov	r13,r11
	mov	r6,r12
	mov.l	r0,@(36,r15)
	bra	.L3832
	mov	#18,r5
.L4059:
	mov	#2,r0
	mov.l	r9,@(32,r15)
	mov	r11,r10
	mov.l	@(28,r15),r9
	mov	r13,r11
	mov.l	r12,@(28,r15)
	mov	r6,r12
	mov.l	.L4582,r2
	bra	.L3832
	mov.l	r0,@(36,r15)
.L4439:
	mov.l	r9,@(32,r15)
	mov.l	@(28,r15),r9
	mov.l	r10,@(36,r15)
	mov	r11,r10
	mov.l	r12,@(28,r15)
	mov	r13,r11
	mov	r6,r12
.L3832:
	mov.l	@(32,r15),r13
	shlr8	r13
	mov	r13,r0
	cmp/eq	#8,r0
	movt	r1
	tst	#1,r0
	bf.s	.L4128
	tst	r1,r1
	bf	.L4128
	bra	.L3833
	mov	r11,r0
.L4128:
	mov	r12,r0
	cmp/eq	#1,r0
	bt.s	.L4750
	cmp/eq	#7,r0
	bf	.L4840
	tst	r14,r14
	bf.s	.L3836
	mov	#1,r3
	mov	#4,r3
.L3836:
	mov.l	@(36,r15),r0
	cmp/hs	r0,r3
	bt.s	.L3835
	mov	r12,r0
.L4750:
	bra	.L4818
	mov.l	@(44,r15),r3
.L3835:
	cmp/eq	#7,r0
.L4840:
	movt	r3
	bf.s	.L3837
	mov.l	r3,@(40,r15)
	tst	r1,r1
	bt.s	.L3837
	mov.l	@(36,r15),r0
	cmp/eq	#4,r0
	bf.s	.L4841
	mov	r2,r0
.L4754:
	bra	.L4818
	mov.l	@(44,r15),r3
.L3837:
	mov	r13,r0
	cmp/eq	#8,r0
	bf.s	.L3839
	mov	r10,r0
	mov	r2,r0
.L4841:
	shlr8	r0
	shlr	r0
	mov.l	.L4583,r1
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r1),r1
	tst	r1,r1
	bt.s	.L3840
	mov	r2,r4
	mov.w	.L4584,r0
	and	r2,r0
	mov.w	@(r0,r1),r10
	bra	.L3841
	extu.w	r10,r10
.L3840:
	mov.l	.L4585,r0
	jsr	@r0
	mov.l	r5,@(16,r15)
	mov.l	@(16,r15),r5
	mov	r0,r10
.L3841:
	mov	#64,r0
	mov.l	@(r0,r15),r1
	add	#2,r1
	bra	.L3842
	mov.l	r1,@(r0,r15)
.L3839:
	mov.l	.L4586,r3
	shll2	r0
	mov.l	@(r0,r3),r10
.L3842:
	tst	r12,r12
	bf.s	.L4061
	mov	#4,r1
	bra	.L3843
	mov	#31,r2
.L4061:
	mov	#1,r1
	mov	#7,r2
.L3843:
	tst	r14,r14
	mov	#-1,r3
	mov.l	.L4587,r0
	negc	r3,r3
	mov	r15,r11
	add	#1,r3
	add	#84,r11
	mov	r15,r7
	mov	r1,r6
	mov.l	r1,@(12,r15)
	add	#64,r7
	mov.l	r2,@(24,r15)
	mov	r11,r4
	jsr	@r0
	mov.l	r3,@r15
	tst	r0,r0
	mov.l	@(12,r15),r1
	bt.s	.L4754
	mov.l	@(24,r15),r2
	and	r2,r10
	mov.l	.L4588,r3
	mov	#-5,r0
	mov.l	@(4,r11),r2
	and	r0,r9
	mov	r10,r0
	jsr	@r3
	mov	r2,r4
	tst	#1,r0
	bf.s	.L4842
	tst	r14,r14
	mov	#4,r8
.L4842:
	bt.s	.L3846
	or	r8,r9
	mov.l	.L4589,r6
	mov	#1,r4
	jsr	@r6
	mov	r10,r0
	mov	r0,r3
	mov	r14,r0
	cmp/eq	#1,r0
	bf.s	.L3847
	cmp/eq	#2,r0
	mov	r2,r6
	bra	.L3848
	xor	r3,r6
	.align 1
.L4578:
	.short	3154
.L4584:
	.short	2047
.L4590:
	.align 2
.L4586:
	.long	_cpu
.L4587:
	.long	_er10_operand
.L4576:
	.long	_er09_math
.L4577:
	.long	_er09_write
.L4579:
	.long	427798
.L4580:
	.long	_er13_overlay_executor
.L4581:
	.long	_er13_overlay_context.lto_priv.177
.L4582:
	.long	427800
.L4583:
	.long	_er_pages
.L4585:
	.long	_er_rom16.lto_priv.154
.L4588:
	.long	___lshrsi3_r0
.L4589:
	.long	___ashlsi3_r0
.L3847:
	mov	r2,r6
	bf.s	.L3848
	or	r3,r6
	not	r3,r6
	and	r2,r6
.L3848:
	mov	r1,r5
	mov.l	.L4591,r1
	mov	#0,r7
	jsr	@r1
	mov	r11,r4
.L3846:
	mov	r13,r0
	cmp/eq	#8,r0
	bf.s	.L3850
	tst	r12,r12
	bf.s	.L3851
	tst	r14,r14
	mov	r14,r0
	cmp/eq	#2,r0
	bt.s	.L3857
	mov	#12,r13
	bra	.L3857
	mov	#10,r13
.L3851:
	bt	.L3855
	bra	.L3855
	mov	#12,r13
.L3850:
	bf.s	.L3856
	tst	r14,r14
	mov	r14,r0
	cmp/eq	#2,r0
	bt.s	.L3857
	mov	#8,r13
	mov	#6,r13
.L3857:
	tst	r14,r14
	bt.s	.L4130
	mov	#15,r1
	cmp/hi	r1,r10
	bt.s	.L3858
	mov	#2,r1
.L4130:
	mov	#0,r1
.L3858:
	bra	.L3855
	add	r1,r13
.L3856:
	bf.s	.L3855
	mov	#8,r13
	mov.l	@(36,r15),r0
	cmp/eq	#4,r0
	bf.s	.L4131
	mov.l	@(40,r15),r1
	tst	r1,r1
	bf.s	.L3855
	mov	#6,r13
.L4131:
	mov	#4,r13
.L3855:
	mov.b	@(15,r11),r0
	extu.b	r0,r8
	bra	.L3762
	add	r13,r8
.L3833:
	cmp/eq	#8,r0
	bt.s	.L4755
	mov	#-7,r1
	tst	r1,r13
	bt.s	.L4843
	mov	r12,r0
	mov	r13,r1
	add	#-10,r1
	mov	#-3,r3
	tst	r3,r1
	bf	.L4755
.L4843:
	cmp/eq	#1,r0
	bt.s	.L4755
	mov.l	@(32,r15),r0
	tst	#6,r0
	bt.s	.L4132
	mov	r12,r0
	cmp/eq	#7,r0
	bf	.L4132
.L4755:
	bra	.L4818
	mov.l	@(44,r15),r3
.L4132:
	mov	r2,r0
	shlr8	r0
	shlr	r0
	mov.l	.L4592,r10
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r10),r1
	tst	r1,r1
	bt.s	.L3863
	mov	r2,r4
	mov.w	.L4601,r0
	and	r2,r0
	mov.w	@(r0,r1),r8
	bra	.L3864
	extu.w	r8,r2
.L3863:
	mov.l	.L4602,r0
	jsr	@r0
	mov.l	r5,@(16,r15)
	mov.l	@(16,r15),r5
	mov	r0,r2
.L3864:
	mov	#64,r0
	mov.l	@(r0,r15),r4
	add	#2,r4
	mov.l	r4,@(r0,r15)
	mov	r11,r0
	cmp/eq	#4,r0
	bf.s	.L3865
	cmp/eq	#2,r0
	mov	r4,r0
	shlr8	r0
	shlr	r0
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r10),r1
	mov	r2,r8
	tst	r1,r1
	bt.s	.L3866
	shll16	r8
	mov.w	.L4601,r0
	and	r4,r0
	mov.w	@(r0,r1),r0
	bra	.L3867
	extu.w	r0,r0
.L3866:
	mov.l	.L4602,r0
	jsr	@r0
	mov.l	r5,@(16,r15)
	mov.l	@(16,r15),r5
.L3867:
	or	r0,r8
	mov	#64,r0
	mov.l	@(r0,r15),r1
	add	#2,r1
	bra	.L3868
	mov.l	r1,@(r0,r15)
.L3865:
	bt.s	.L4069
	mov	r13,r0
	mov.w	.L4597,r8
	bra	.L4857
	cmp/eq	#2,r0
.L4069:
	mov.l	.L4598,r8
	cmp/eq	#2,r0
.L4857:
	bf.s	.L3868
	and	r2,r8
	mov	r11,r0
	cmp/eq	#2,r0
	bf.s	.L3868
	tst	r12,r12
	bf.s	.L3870
	mov	r12,r0
	mov.l	@(36,r15),r0
	mov	#-16,r2
	mov.l	.L4600,r1
	shll2	r0
	and	r9,r2
	add	r0,r1
	mov.l	@r1,r3
	mov	r8,r0
	and	r3,r0
	tst	r3,r8
	bf.s	.L3871
	mov.w	r0,@(2,r1)
	mov	#4,r12
.L3871:
	swap.b	r0,r0
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r9
	shll2	r9
	add	r9,r9
	or	r2,r9
	or	r12,r9
	bra	.L3762
	mov	#8,r8
.L3870:
	cmp/eq	#5,r0
	bf.s	.L4756
	mov.l	@(36,r15),r0
	mov.l	.L4600,r1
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
	bt	.L3873
	mov.w	.L4601,r0
	and	r4,r0
	mov.w	@(r0,r1),r0
	bra	.L3874
	extu.w	r0,r0
.L3873:
	mov.l	.L4602,r0
	jsr	@r0
	mov.l	r5,@(16,r15)
	mov.l	@(16,r15),r5
.L3874:
	exts.w	r0,r0
	add	r14,r0
	mov	#1,r1
	tst	#1,r0
	bf.s	.L4756
	and	r0,r1
	mov.l	.L4603,r2
	mov.l	.L4604,r3
	and	r0,r2
	add	r3,r2
	mov.w	.L4605,r3
	cmp/hi	r3,r2
	bf	.L4795
.L4756:
	bra	.L3876
	mov	#2,r1
.L4795:
	mov.w	.L4606,r2
	mov	#-16,r7
	and	r9,r7
	and	r2,r0
	mov.l	.L4607,r2
	add	r2,r0
	mov.w	@r0,r3
	extu.w	r3,r3
	mov	r3,r2
	and	r8,r2
	tst	r8,r3
	bf.s	.L3875
	mov.w	r2,@r0
	mov	#4,r1
.L3875:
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
	bra	.L4816
	mov.l	r1,@(r0,r15)
	.align 1
.L4601:
	.short	2047
.L4597:
	.short	255
.L4605:
	.short	16382
.L4606:
	.short	16383
.L4608:
	.align 2
.L4591:
	.long	_er09_write
.L4592:
	.long	_er_pages
.L4602:
	.long	_er_rom16.lto_priv.154
.L4598:
	.long	65535
.L4600:
	.long	_cpu
.L4603:
	.long	16777215
.L4604:
	.long	-1654784
.L4607:
	.long	_board+32800
.L3868:
	mov	r13,r0
	cmp/eq	#12,r0
	mov	#-1,r1
	negc	r1,r1
	add	#1,r1
.L3876:
	mov.l	.L4609,r0
	mov	r15,r10
	add	#84,r10
	mov	r15,r7
	mov.l	r1,@r15
	add	#64,r7
	mov	r11,r6
	jsr	@r0
	mov	r10,r4
	tst	r0,r0
	bf.s	.L4760
	mov	#-9,r0
	bra	.L4818
	mov.l	@(44,r15),r3
.L4760:
	and	r13,r0
	cmp/eq	#4,r0
	bf.s	.L3877
	mov.l	@(4,r10),r5
	mov	r13,r0
	cmp/eq	#12,r0
	mov.l	.L4611,r0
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
	bt.s	.L4844
	tst	r12,r12
	bra	.L3879
	nop
.L3877:
	mov	r13,r0
	cmp/eq	#6,r0
	bf.s	.L3881
	tst	r13,r13
	mov.l	.L4611,r0
	mov	r5,r14
	mov	#1,r1
	add	r8,r14
	mov	r9,r4
	mov.l	r1,@(4,r15)
	mov	r14,r7
	mov.l	r11,@r15
	jsr	@r0
	mov	r8,r6
	bra	.L3879
	mov	r0,r9
.L3881:
	bf.s	.L3883
	cmp/eq	#2,r0
	mov	r5,r14
	bra	.L3884
	or	r8,r14
.L3883:
	mov	r5,r14
	bf.s	.L3884
	xor	r8,r14
	mov	r5,r14
	and	r8,r14
.L3884:
	mov.l	.L4612,r0
	mov	r9,r4
	mov	r11,r6
	jsr	@r0
	mov	r14,r5
	mov	r0,r9
.L3879:
	mov.l	.L4613,r1
	mov	#0,r7
	mov	r14,r6
	mov	r11,r5
	jsr	@r1
	mov	r10,r4
	mov	r13,r0
	cmp/eq	#12,r0
	bf.s	.L3886
	tst	r12,r12
.L4844:
	bf.s	.L4441
	mov	r11,r0
	cmp/eq	#4,r0
	bt.s	.L3887
	mov	#6,r8
	bra	.L3887
	mov	#4,r8
.L3886:
	bf.s	.L3889
	mov	r11,r0
	cmp/eq	#4,r0
	bt.s	.L3887
	mov	#8,r8
.L4441:
	bra	.L3887
	mov	#4,r8
.L3889:
	cmp/eq	#4,r0
	bt.s	.L3887
	mov	#12,r8
	mov	#8,r8
.L3887:
	mov.b	@(15,r10),r0
	extu.b	r0,r1
	mov	r11,r0
	cmp/eq	#4,r0
	bt.s	.L3890
	mov	#8,r10
	mov	#4,r10
.L3890:
	mov	r1,r0
	add	r10,r0
	bra	.L3762
	add	r0,r8
.L3807:
	mov	r13,r0
	cmp/eq	#2,r0
	bf.s	.L4852
	tst	r6,r6
	bf.s	.L4853
	mov	r9,r2
	mov.w	.L4614,r1
	tst	r1,r9
	bf.s	.L4759
	and	r1,r2
	mov.l	r10,@(36,r15)
	mov	#-16,r7
	mov.l	@(36,r15),r0
	mov.l	.L4625,r3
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
	mov.l	r12,@(28,r15)
	tst	r6,r6
	mov.w	r0,@(2,r10)
	bf.s	.L3893
	and	r9,r7
	mov	#4,r2
.L3893:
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
	bf.s	.L3895
	mov	#0,r0
	mov	#17,r0
.L3895:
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
	bra	.L3762
	mov	#4,r8
.L4852:
.L4853:
	cmp/eq	#4,r0
	bf	.L4759
	mov	r6,r0
	cmp/eq	#5,r0
	bf	.L4759
	swap.b	r9,r0
	tst	#1,r0
	bf.s	.L4794
	mov	r10,r1
.L4759:
	bra	.L4825
	mov	r14,r0
.L4794:
	mov.l	.L4625,r2
	mov	r4,r0
	shll2	r1
	shlr8	r0
	add	r2,r1
	shlr	r0
	mov.l	.L4617,r2
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r2),r2
	tst	r2,r2
	bt.s	.L3897
	mov.l	@(32,r1),r1
	mov.w	.L4618,r0
	and	r4,r0
	mov.w	@(r0,r2),r0
	bra	.L3898
	extu.w	r0,r0
.L3897:
	mov.l	.L4619,r0
	mov.l	r1,@(12,r15)
	mov.l	r3,@(20,r15)
	mov.l	r5,@(16,r15)
	jsr	@r0
	mov.l	r6,@(24,r15)
	mov.l	@(24,r15),r6
	mov.l	@(16,r15),r5
	mov.l	@(20,r15),r3
	mov.l	@(12,r15),r1
.L3898:
	exts.w	r0,r0
	add	r1,r0
	tst	#1,r0
	mov	#1,r1
	bf.s	.L3808
	and	r0,r1
	mov.l	.L4620,r2
	mov.l	.L4621,r4
	and	r0,r2
	mov.w	.L4622,r7
	add	r4,r2
	cmp/hi	r7,r2
	bt	.L3808
	mov.w	.L4623,r2
	mov	r0,r5
	mov.l	.L4624,r3
	and	r0,r2
	mov	r11,r10
	add	r3,r2
	mov.w	@(2,r2),r0
	shll2	r10
	extu.w	r0,r3
	mov.l	.L4625,r0
	mov.w	@r2,r7
	mov.l	@(r0,r10),r4
	shll16	r7
	mov	r5,r0
	or	r3,r7
	mov.l	r9,@(32,r15)
	mov	r4,r3
	mov.l	@(28,r15),r9
	tst	#3,r0
	mov.l	r12,@(28,r15)
	bf.s	.L3899
	add	r7,r3
	bra	.L3900
	mov.l	r3,@r2
.L3899:
	mov	r3,r6
	shlr16	r6
	mov	r3,r0
	mov.w	r6,@r2
	mov.w	r0,@(2,r2)
.L3900:
	mov	#-16,r2
	mov	r9,r6
	tst	r3,r3
	bf.s	.L3901
	and	r2,r6
	mov	#4,r1
.L3901:
	xor	r7,r4
	mov	r3,r2
	not	r4,r4
	xor	r7,r2
	and	r2,r4
	shll	r4
	movt	r9
	cmp/hs	r7,r3
	add	r9,r9
	bt.s	.L3903
	mov	#0,r0
	mov	#17,r0
.L3903:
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
	bra	.L4854
	mov.l	r1,@(r0,r15)
	.align 1
.L4614:
	.short	256
.L4618:
	.short	2047
.L4622:
	.short	16380
.L4623:
	.short	16383
.L4626:
	.align 2
.L4609:
	.long	_er10_operand
.L4611:
	.long	_er09_math
.L4612:
	.long	_er09_nz
.L4613:
	.long	_er09_write
.L4625:
	.long	_cpu
.L4617:
	.long	_er_pages
.L4619:
	.long	_er_rom16.lto_priv.154
.L4620:
	.long	16777215
.L4621:
	.long	-1654784
.L4624:
	.long	_board+32800
.L3808:
	mov	r14,r0
.L4825:
	cmp/eq	#3,r0
	bf.s	.L3904
	mov	r3,r0
	mov	#-3,r0
	and	r8,r0
	mov.l	r9,@(32,r15)
	cmp/eq	#9,r0
	mov.l	@(28,r15),r9
	mov.l	r10,@(36,r15)
	mov	r11,r10
	mov.l	r12,@(28,r15)
	bt.s	.L4134
	mov	r6,r12
	mov	r8,r0
	cmp/eq	#13,r0
	bf	.L4761
.L4134:
	mov	r3,r0
	and	#7,r0
	cmp/eq	#3,r0
	bt.s	.L3906
	mov	#2,r13
	mov	#4,r13
.L3906:
	mov	r12,r0
	cmp/eq	#7,r0
	mov.l	@(36,r15),r0
	mov	#4,r1
	movt	r12
	cmp/hi	r1,r0
	bf.s	.L4135
	tst	r12,r12
	bf	.L4761
.L4135:
	mov.l	.L4635,r0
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
	bt.s	.L4761
	mov	r13,r0
	cmp/eq	#2,r0
	bf.s	.L3908
	mov.l	@(4,r11),r6
	exts.w	r6,r6
.L3908:
	mov.l	.L4646,r0
	add	#8,r10
	mov	r10,r1
	shll2	r1
	mov.l	@(r0,r1),r5
	mov	r8,r0
	cmp/eq	#13,r0
	bf.s	.L3909
	mov	r5,r7
	bra	.L3910
	add	r6,r7
.L3909:
	cmp/eq	#11,r0
	bf.s	.L3910
	sub	r6,r7
	mov.l	.L4629,r0
	mov	#3,r1
	mov.l	r1,@(4,r15)
	mov	#4,r1
	mov	r9,r4
	jsr	@r0
	mov.l	r1,@r15
	bra	.L3911
	mov	r0,r9
.L3910:
	mov.l	.L4646,r1
	mov	r10,r0
	shll2	r0
	mov.l	r7,@(r0,r1)
.L3911:
	mov.b	@(15,r11),r0
	extu.b	r0,r11
	mov	r8,r0
	cmp/eq	#11,r0
	bt.s	.L3912
	mov	#6,r8
	mov	r13,r0
	cmp/eq	#2,r0
	bt.s	.L3912
	mov	#8,r8
	mov.l	@(40,r15),r0
	tst	#6,r0
	bt.s	.L3912
	mov.l	@(36,r15),r0
	cmp/eq	#4,r0
	bf.s	.L4084
	tst	r12,r12
	bf	.L3912
.L4084:
	mov	#6,r8
.L3912:
	bra	.L3762
	add	r11,r8
.L3904:
	tst	#4,r0
	mov.l	@(40,r15),r0
	mov	#-1,r1
	negc	r1,r1
	and	#6,r0
	mov.l	r0,@(56,r15)
	mov	#4,r14
	mov.l	@(40,r15),r0
	tst	#6,r0
	bf.s	.L3913
	and	r3,r14
	tst	r1,r1
	bt.s	.L3913
	mov	r8,r0
	cmp/eq	#11,r0
	bf.s	.L4761
	mov	r6,r0
	cmp/eq	#1,r0
	bf.s	.L4845
	cmp/eq	#7,r0
.L4761:
	mov.w	.L4872,r3
	braf	r3
	mov.l	@(44,r15),r3
.L4872:
	.word .L4818-.L4872
.L3913:
	mov	r6,r0
	cmp/eq	#7,r0
.L4845:
	movt	r3
	tst	r1,r1
	bt.s	.L3914
	tst	r3,r3
	bt.s	.L3914
	mov	r9,r0
	tst	#6,r0
	bt.s	.L4846
	mov	#-5,r2
.L4763:
	mov.w	.L4873,r3
	braf	r3
	mov.l	@(44,r15),r3
.L4873:
	.word .L4818-.L4873
.L3914:
	mov	r6,r0
	cmp/eq	#1,r0
	movt	r2
	tst	r14,r14
	bf.s	.L3915
	mov	r13,r0
	cmp/eq	#1,r0
	bf.s	.L4136
	tst	r2,r2
	bf	.L4763
.L4136:
	mov	#4,r2
	cmp/hi	r2,r10
	bf.s	.L3915
	tst	r3,r3
	bf	.L4763
.L3915:
	mov	#-5,r2
.L4846:
	and	r8,r2
	mov	r2,r0
	cmp/eq	#8,r0
	bf.s	.L4137
	mov	r6,r0
	cmp/eq	#1,r0
	bt	.L4763
.L4137:
	mov.l	.L4631,r7
	cmp/eq	r7,r9
	bf	.L4440
	mov.l	.L4632,r5
	mov.w	.L4633,r7
	add	r12,r5
	cmp/hi	r7,r5
	bt.s	.L4085
	mov	#24,r5
.L4449:
	mov.l	.L4634,r0
	mov	r15,r6
	add	#60,r6
	mov	r9,r5
	jsr	@r0
	mov	r12,r4
	bra	.L3797
	cmp/eq	#1,r0
.L4085:
	mov	#0,r0
	mov.l	r9,@(32,r15)
	mov	r11,r10
	mov.l	@(28,r15),r9
	mov	r13,r11
	mov.l	r12,@(28,r15)
	mov	r2,r13
	mov.l	r1,@(40,r15)
	mov	r6,r12
	mov.l	r3,@(52,r15)
	mov.l	r0,@(36,r15)
	bra	.L3919
	mov	#9,r8
.L4440:
	mov.l	r1,@(40,r15)
	mov.l	r3,@(52,r15)
	mov.l	r9,@(32,r15)
	mov.l	r10,@(36,r15)
	mov	r11,r10
	mov.l	@(28,r15),r9
	mov	r13,r11
	mov.l	r12,@(28,r15)
	mov	r2,r13
	mov	r6,r12
.L3919:
	tst	r14,r14
	mov	#-1,r1
	mov.l	.L4635,r0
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
	bt.s	.L4763
	mov	#88,r0
	mov.l	.L4646,r3
	mov.l	@(r0,r15),r5
	mov	r10,r0
	shll2	r0
	mov.l	@(r0,r3),r1
	mov	r11,r0
	cmp/eq	#4,r0
	bt.s	.L3921
	mov	#-1,r6
	cmp/eq	#2,r0
	bt.s	.L4088
	tst	r14,r14
	mov.w	.L4637,r6
	bra	.L4826
	nop
.L4088:
	mov.l	.L4638,r6
.L3921:
	tst	r14,r14
.L4826:
	bt.s	.L4793
	and	r1,r6
	bra	.L3922
	mov	r8,r0
.L4793:
	bra	.L4459
	mov	#-3,r0
.L3811:
	mov.l	r9,@(32,r15)
	mov	r4,r2
	mov.l	.L4639,r1
	mov.l	@(32,r15),r0
	mov.w	.L4640,r7
	and	r0,r1
	mov.l	@(28,r15),r9
	cmp/eq	r7,r1
	mov.l	r10,@(36,r15)
	mov	r11,r10
	mov.l	r12,@(28,r15)
	mov	r13,r11
	bf.s	.L3941
	mov	r6,r12
	mov.l	@(36,r15),r0
	mov	r9,r4
	mov.l	.L4646,r1
	shll2	r0
	add	r1,r0
	mov.l	@r0,r5
	swap.w	r5,r5
	mov.l	r5,@r0
	mov.l	.L4647,r0
	jsr	@r0
	mov	#4,r6
	bra	.L3762
	mov	r0,r9
.L3941:
	mov.l	.L4643,r1
	mov.l	@(32,r15),r0
	mov.w	.L4644,r6
	and	r0,r1
	cmp/eq	r6,r1
	bf.s	.L3942
	tst	#64,r0
	mov.l	@(36,r15),r3
	mov.l	.L4646,r2
	shll2	r3
	add	r3,r2
	bt.s	.L3943
	mov.l	@r2,r1
	exts.w	r1,r1
	mov.l	r1,@r2
	bra	.L3944
	mov	r8,r6
.L3943:
	exts.b	r1,r0
	mov.w	r0,@(2,r2)
	mov	#2,r6
.L3944:
	mov.l	.L4646,r0
	mov.l	@(r0,r3),r5
	mov.l	.L4647,r0
	jsr	@r0
	mov	r9,r4
	bra	.L3762
	mov	r0,r9
.L3942:
	mov.l	.L4648,r6
	mov.w	.L4649,r4
	and	r0,r6
	mov.l	.L4650,r1
	cmp/eq	r4,r6
	mov.l	.L4651,r13
	and	r0,r1
	bt.s	.L3945
	and	r0,r13
	cmp/eq	r7,r1
	bt	.L4091
	mov.w	.L4653,r1
	cmp/eq	r1,r13
	bt	.L4792
	bra	.L4426
	mov	#15,r10
.L4792:
	bra	.L4827
	mov	r3,r0
.L3945:
	cmp/eq	r7,r1
	bt.s	.L3946
	mov	#1,r11
	mov.w	.L4653,r1
	cmp/eq	r1,r13
	bf.s	.L3946
	mov	#0,r11
	mov	r3,r0
.L4827:
	tst	#1,r0
	bra	.L3946
	movt	r11
.L4091:
	mov	#1,r11
.L3946:
	mov	r5,r0
	cmp/eq	#58,r0
	bf.s	.L3949
	mov	r12,r0
	mov	r2,r0
	shlr8	r0
	shlr	r0
	mov.l	.L4654,r1
	shlr2	r0
	shll2	r0
	mov.l	@(r0,r1),r1
	tst	r1,r1
	bt	.L3950
	mov.w	.L4655,r0
	and	r2,r0
	mov.w	@(r0,r1),r0
	bra	.L3951
	extu.w	r0,r0
	.align 1
.L4633:
	.short	143
.L4637:
	.short	255
.L4640:
	.short	18496
.L4644:
	.short	18560
.L4649:
	.short	16832
.L4653:
	.short	20096
.L4655:
	.short	2047
.L4656:
	.align 2
.L4635:
	.long	_er10_operand
.L4646:
	.long	_cpu
.L4629:
	.long	_er09_math
.L4631:
	.long	37784
.L4632:
	.long	-426860
.L4634:
	.long	_er11_stream
.L4638:
	.long	65535
.L4639:
	.long	65528
.L4647:
	.long	_er09_nz
.L4643:
	.long	65464
.L4648:
	.long	61888
.L4650:
	.long	65472
.L4651:
	.long	65408
.L4654:
	.long	_er_pages
.L3950:
	mov.l	.L4657,r0
	jsr	@r0
	mov	r2,r4
.L3951:
	mov	#64,r2
	add	r15,r2
	mov.l	@(0,r2),r1
	exts.w	r0,r0
	mov	r0,r14
	add	r1,r14
	add	#2,r1
	bra	.L3952
	mov.l	r1,@(0,r2)
.L3949:
	cmp/eq	#2,r0
	bt.s	.L3953
	cmp/eq	#5,r0
	bt.s	.L3953
	cmp/eq	#6,r0
	bt.s	.L3953
	mov.l	@(32,r15),r0
	tst	#4,r0
	bf.s	.L4766
	mov	r12,r0
	cmp/eq	#7,r0
	bf.s	.L4766
	mov	#7,r12
.L3953:
	mov.l	.L4658,r0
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
	bt.s	.L4766
	mov	#84,r0
	mov.l	@(r0,r15),r14
.L3952:
	mov.w	.L4667,r1
	cmp/eq	r1,r13
	bf.s	.L3954
	tst	r11,r11
	mov	r14,r0
	tst	#1,r0
	bf.s	.L4766
	tst	r11,r11
	bf.s	.L3955
	mov	#64,r0
.L4828:
	mov.l	r14,@(r0,r15)
	mov	r12,r0
	cmp/eq	#2,r0
	bf.s	.L4427
	cmp/eq	#6,r0
	bra	.L3963
	mov	#8,r8
.L3954:
	bt.s	.L4460
	shll2	r10
.L3955:
	mov.l	.L4668,r1
	mov	#1,r6
	mov.l	.L4661,r0
	mov	#4,r5
	mov.l	@(60,r1),r10
	add	#-4,r10
	jsr	@r0
	mov	r10,r4
	tst	r0,r0
	bf	.L4767
.L4766:
	mov.w	.L4874,r3
	braf	r3
	mov.l	@(44,r15),r3
.L4874:
	.word .L4818-.L4874
.L4767:
	mov.w	.L4667,r1
	cmp/eq	r1,r13
	bf.s	.L3958
	mov	r14,r5
	mov	#64,r0
	mov.l	@(r0,r15),r5
.L3958:
	mov.l	.L4663,r1
	jsr	@r1
	mov	r10,r4
	mov.l	.L4668,r3
	mov.w	.L4667,r1
	cmp/eq	r1,r13
	bf.s	.L4428
	mov.l	r10,@(60,r3)
	bra	.L4828
	mov	#64,r0
.L4427:
	bt	.L3961
	mov	r12,r0
	cmp/eq	#7,r0
.L4848:
	mov.l	@(36,r15),r0
	movt	r1
	cmp/eq	#3,r0
	bf.s	.L4855
	tst	r1,r1
	bt.s	.L4847
	cmp/eq	#1,r0
.L3961:
	mov.w	.L4667,r1
	cmp/eq	r1,r13
	bt.s	.L3963
	mov	#14,r8
	bra	.L3963
	mov	#12,r8
.L4855:
	cmp/eq	#1,r0
.L4847:
	bf.s	.L4138
	tst	r1,r1
	bf.s	.L3963
	mov	#12,r8
.L4138:
	mov.w	.L4667,r1
	cmp/eq	r1,r13
	bf.s	.L3963
	mov	#8,r8
	mov	#10,r8
.L3963:
	tst	r11,r11
	bt.s	.L4443
	mov	#8,r1
	bra	.L4823
	add	r1,r8
.L4460:
	mov.l	.L4668,r1
	mov	r12,r0
	add	r1,r10
	mov.l	r14,@(32,r10)
	cmp/eq	#2,r0
	bt.s	.L3964
	mov	#0,r1
	cmp/eq	#6,r0
	bf.s	.L4848
	cmp/eq	#7,r0
	mov	#12,r8
.L4443:
	bra	.L3964
	mov	#0,r1
.L4428:
	mov	r12,r0
	cmp/eq	#2,r0
	bt.s	.L3964
	mov	#8,r1
	cmp/eq	#6,r0
	bf.s	.L4848
	cmp/eq	#7,r0
	mov	#12,r8
	mov	#8,r1
.L3964:
	add	r1,r8
.L4823:
	bra	.L4816
	mov	#64,r0
	.align 1
.L4667:
	.short	20096
.L4669:
	.align 2
.L4657:
	.long	_er_rom16.lto_priv.154
.L4658:
	.long	_er09_ea
.L4668:
	.long	_cpu
.L4661:
	.long	_er09_span
.L4663:
	.long	_fw4.lto_priv.163
.L4426:
	shlr8	r0
	and	r0,r10
	mov	r11,r0
	cmp/eq	#8,r0
	bt.s	.L4768
	mov	r10,r1
	add	#-2,r1
	mov	#-3,r2
	tst	r2,r1
	bt.s	.L4849
	mov	r12,r0
	add	#-4,r1
	mov	#-5,r3
	tst	r3,r1
	bf	.L4768
.L4849:
	cmp/eq	#1,r0
	bt.s	.L4768
	mov.l	@(32,r15),r0
	tst	#6,r0
	bt.s	.L4139
	mov	r12,r0
	cmp/eq	#7,r0
	bt	.L4768
.L4139:
	mov	r10,r0
	cmp/eq	#10,r0
	mov	#-1,r1
	mov.l	.L4676,r0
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
	bf.s	.L4770
	mov	r10,r0
.L4768:
	mov.w	.L4875,r3
	braf	r3
	mov.l	@(44,r15),r3
.L4875:
	.word .L4818-.L4875
.L4770:
	cmp/eq	#2,r0
	bt	.L4791
	bra	.L3971
	cmp/eq	#4,r0
.L4791:
	mov.b	@(12,r8),r0
	cmp/eq	#2,r0
	bf.s	.L3972
	mov	#0,r13
	mov	r11,r0
	cmp/eq	#1,r0
	bf.s	.L3973
	mov.l	@r8,r4
	mov.l	.L4671,r0
	jsr	@r0
	nop
	bra	.L3972
	nop
.L3973:
	cmp/eq	#2,r0
	bf	.L3974
	mov.l	.L4672,r0
	jsr	@r0
	nop
	bra	.L3972
	nop
.L3974:
	mov.l	.L4673,r0
	jsr	@r0
	nop
	bra	.L3972
	nop
.L4434:
	cmp/eq	#6,r0
	bf.s	.L3972
	mov	r6,r13
	not	r6,r6
	mov	r6,r13
.L3972:
	mov.l	.L4674,r0
	mov	r9,r4
	mov	r11,r6
	jsr	@r0
	mov	r13,r5
	mov	r0,r9
	mov	r10,r0
	cmp/eq	#10,r0
	bt	.L3977
.L3975:
	mov.l	.L4675,r1
	mov	#0,r7
	mov	r13,r6
	mov	r11,r5
	jsr	@r1
	mov	r8,r4
.L3977:
	mov.b	@(15,r8),r0
	extu.b	r0,r8
	mov	r10,r0
	cmp/eq	#10,r0
	bt.s	.L3978
	mov	#4,r0
	tst	r12,r12
	bf.s	.L3979
	mov	r11,r0
	cmp/eq	#4,r0
	bf.s	.L3978
	mov	#4,r0
	bra	.L3978
	mov	#6,r0
.L3979:
	cmp/eq	#4,r0
	bt.s	.L3978
	mov	#12,r0
	mov	#8,r0
.L3978:
	add	r0,r8
.L4821:
	bra	.L4816
	mov	#64,r0
.L3804:
	mov	r13,r0
	mov.l	r9,@(32,r15)
	cmp/eq	#8,r0
	mov.l	@(28,r15),r9
	mov.l	r10,@(36,r15)
	mov	r11,r10
	mov.l	r12,@(28,r15)
	bf.s	.L3980
	mov	r13,r11
	mov.l	@(40,r15),r0
	tst	#6,r0
	bt.s	.L4771
	mov.l	@(32,r15),r0
	tst	#6,r0
	bt.s	.L4140
	mov	r6,r0
	cmp/eq	#7,r0
	bt	.L4771
.L4140:
	mov.l	.L4676,r0
	mov	r15,r8
	mov	#2,r2
	add	#84,r8
	mov	r15,r7
	mov.l	r1,@(12,r15)
	add	#64,r7
	mov.l	r2,@r15
	mov	#2,r6
	jsr	@r0
	mov	r8,r4
	tst	r0,r0
	bf.s	.L4777
	mov.l	@(12,r15),r1
.L4771:
	mov.w	.L4876,r3
	braf	r3
	mov.l	@(44,r15),r3
.L4876:
	.word .L4818-.L4876
.L4777:
	mov	r1,r0
	and	#3,r0
	mov.l	r0,@(40,r15)
	mov	#1,r10
	mov.b	@(15,r8),r0
	mov	#2,r11
	mov.l	@(4,r8),r1
	extu.b	r0,r8
	mov.l	.L4683,r7
	bra	.L3982
	add	#8,r8
.L3980:
	mov.l	@(32,r15),r0
	tst	#32,r0
	bt.s	.L3983
	tst	r10,r10
	mov.l	.L4679,r1
	mov	r10,r0
	shll2	r0
	mov.l	@(r0,r1),r0
	mov	#63,r10
	bra	.L3984
	and	r0,r10
.L3983:
	bf	.L3984
	mov	#8,r10
.L3984:
	mov.l	@(40,r15),r0
	mov.l	.L4679,r2
	and	#3,r0
	mov.l	r0,@(40,r15)
	mov.l	@(36,r15),r0
	shll2	r0
	mov.l	@(r0,r2),r1
	mov	r11,r0
	cmp/eq	#4,r0
	bt.s	.L3985
	mov	#-1,r0
	mov	r11,r0
	cmp/eq	#2,r0
	bt	.L4106
	mov.w	.L4682,r0
	bra	.L4829
	and	r0,r1
.L4106:
	mov.l	.L4683,r0
.L3985:
	and	r0,r1
.L4829:
	mov	r11,r0
	cmp/eq	#4,r0
	bt.s	.L3986
	mov	#8,r0
	mov	#6,r0
.L3986:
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
	bt.s	.L3982
	mov	#-1,r7
	cmp/eq	#2,r0
	bt.s	.L4109
	mov	r9,r0
	mov.w	.L4682,r7
	bra	.L4858
	tst	#16,r0
.L4109:
	mov.l	.L4683,r7
.L3982:
	mov	r9,r0
	tst	#16,r0
.L4858:
	mov	#-1,r3
	negc	r3,r3
	tst	r10,r10
	bf.s	.L3987
	mov.l	@(32,r15),r2
	mov.l	@(40,r15),r0
	cmp/eq	#2,r0
	bt.s	.L4790
	mov	#0,r14
	bra	.L4110
	mov	#0,r12
.L4790:
	mov	r3,r12
	bra	.L3988
	mov	r1,r13
.L3987:
	mov	#-1,r14
	mov.l	.L4684,r12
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
	bt.s	.L4856
	mov	r12,r5
	tst	r14,r14
	bt.s	.L3990
	cmp/hs	r10,r2
	bf.s	.L3991
	mov	#0,r12
	mov.l	.L4688,r3
	mov	r2,r0
	sub	r10,r0
	mov	r1,r4
	jsr	@r3
	mov	#1,r12
	and	r0,r12
.L3991:
	cmp/hi	r10,r2
	bt.s	.L4789
	mov	r1,r4
	bra	.L3992
	mov.l	@(40,r15),r0
.L4789:
	jsr	@r5
	mov	r10,r0
	mov	r0,r13
	mov.l	@(40,r15),r0
	tst	r0,r0
	bt.s	.L4788
	and	r7,r13
	bra	.L4831
	mov	r12,r3
.L4788:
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
	bra	.L3988
	mov	r12,r3
.L3990:
	bf.s	.L3994
	mov.l	@(40,r15),r0
	mov.l	.L4688,r3
	mov	r10,r0
	add	#-1,r0
	mov	r1,r4
	jsr	@r3
	mov	#1,r12
	bra	.L3995
	and	r0,r12
.L3994:
	tst	r0,r0
	bf.s	.L3995
	mov	#0,r12
	tst	r1,r6
	mov	#-1,r12
	negc	r12,r12
.L3995:
	mov.l	@(40,r15),r0
	tst	r0,r0
	bf.s	.L3997
	cmp/hi	r10,r2
	mov	r11,r0
	cmp/eq	#1,r0
	bt.s	.L3999
	exts.b	r1,r4
	cmp/eq	#2,r0
	bf.s	.L3999
	mov	r1,r4
	exts.w	r1,r4
.L3999:
	cmp/hi	r10,r2
	bf.s	.L4001
	tst	r1,r6
	mov.l	.L4687,r0
	mov	r10,r5
	jsr	@r0
	mov.l	r7,@(24,r15)
	mov.l	@(24,r15),r7
	mov	r0,r13
	mov	r12,r3
	and	r7,r13
	bra	.L3988
	mov	#0,r14
.L4001:
	mov	r6,r14
	and	r1,r14
	bf.s	.L4787
	mov	r12,r3
	bra	.L3988
	mov	#0,r13
.L4787:
	mov	#0,r14
	bra	.L3988
	mov	r7,r13
.L3997:
	bf.s	.L4114
	mov	r1,r4
	mov.l	.L4688,r13
	jsr	@r13
	mov	r10,r0
	mov	r0,r13
	bra	.L3988
	mov	r12,r3
.L4856:
	cmp/eq	#3,r0
	bt.s	.L4430
	mov	r10,r5
	mov	r2,r4
	add	#1,r4
	bra	.L4002
	not	r2,r2
	.align 1
.L4682:
	.short	255
.L4689:
	.align 2
.L4676:
	.long	_er10_operand
.L4671:
	.long	_fr1.lto_priv.158
.L4672:
	.long	_fr2.lto_priv.159
.L4673:
	.long	_fr4.lto_priv.160
.L4674:
	.long	_er09_nz
.L4675:
	.long	_er09_write
.L4683:
	.long	65535
.L4679:
	.long	_cpu
.L4684:
	.long	___ashlsi3_r0
.L4688:
	.long	___lshrsi3_r0
.L4687:
	.long	___ashrsi3
.L4430:
	mov	r13,r0
	tst	r10,r13
	bt.s	.L4003
	and	r10,r0
	tst	r14,r14
	sub	r0,r2
	mov.l	.L4690,r13
	bt.s	.L4004
	mov	r1,r4
	jsr	@r12
	nop
	mov	r0,r12
	jsr	@r13
	mov	r2,r0
	or	r0,r12
	mov	r12,r1
	bra	.L4005
	and	r7,r1
.L4004:
	jsr	@r13
	nop
	mov	r0,r13
	jsr	@r12
	mov	r2,r0
	or	r13,r0
	mov	r0,r1
	bra	.L4006
	and	r7,r1
.L4003:
	tst	r14,r14
	bt.s	.L4850
	tst	r1,r6
.L4005:
	mov	#1,r12
	and	r1,r12
	mov	r1,r13
	bra	.L3988
	mov	#0,r14
.L4006:
	tst	r1,r6
.L4850:
	mov	#-1,r12
	negc	r12,r12
	mov	r1,r13
	bra	.L3988
	mov	#0,r14
.L4002:
	cmp/hs	r4,r5
	bf.s	.L4461
	mov	r3,r12
	bra	.L4002
	add	r2,r5
.L4461:
	mov	r1,r13
	add	#1,r5
.L4008:
	dt	r5
	bt.s	.L4444
	tst	r14,r14
	bt.s	.L4009
	mov	r13,r0
	tst	r13,r6
	add	r13,r13
	or	r12,r13
	mov	#-1,r1
	and	r7,r13
	bra	.L4008
	negc	r1,r12
.L4009:
	shlr	r13
	tst	r12,r12
	bt.s	.L4011
	and	#1,r0
	mov	r6,r12
.L4011:
	or	r12,r13
	bra	.L4008
	mov	r0,r12
.L4444:
	mov	r12,r3
.L4831:
	bra	.L3988
	mov	#0,r14
.L4110:
	bra	.L3988
	mov	r1,r13
.L4114:
	mov	r12,r3
	mov	#0,r13
.L3988:
	mov.l	.L4715,r0
	mov	r11,r6
	mov.l	r3,@(20,r15)
	mov	r13,r5
	jsr	@r0
	mov	r9,r4
	tst	r14,r14
	or	r12,r0
	bt.s	.L4013
	mov.l	@(20,r15),r3
	mov	#2,r14
.L4013:
	mov	r0,r9
	tst	r10,r10
	bt.s	.L4014
	or	r14,r9
	mov.l	@(40,r15),r0
	cmp/eq	#3,r0
	bt.s	.L4014
	shll2	r3
	mov	#-17,r0
	and	r0,r9
	shll2	r3
	or	r3,r9
.L4014:
	mov.l	.L4716,r1
	mov	r15,r4
	mov	#0,r7
	mov	r13,r6
	mov	r11,r5
	jsr	@r1
	add	#84,r4
	bra	.L4816
	mov	#64,r0
.L4437:
	mov.l	@(28,r15),r9
	mov.l	r12,@(28,r15)
.L3762:
	mov	#64,r0
.L4816:
.L4854:
	mov.l	.L4711,r3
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
.L4776:
	mov.w	.L4877,r2
	braf	r2
	nop
.L4877:
	.word .L4015-.L4877
.L3797:
.L4819:
	bt.s	.L4776
	tst	r0,r0
	bf.s	.L4806
	cmp/eq	#3,r0
	mov.w	.L4878,r3
	braf	r3
	mov.l	@(44,r15),r3
.L4878:
	.word .L4818-.L4878
.L4806:
	mov.l	.L4711,r3
	bt.s	.L4026
	mov.l	@(0,r3),r12
	mov	#1,r1
	mov.l	@(60,r15),r9
	mov.w	.L4879,r4
	braf	r4
	mov.l	r1,@(44,r15)
.L4879:
	.word .L4017-.L4879
.L4456:
	mov.l	.L4695,r1
	shlr2	r0
	mov.b	@(r0,r1),r1
	mov	r2,r0
	mov.l	.L4696,r2
	shlr	r0
	and	#7,r0
	mov.b	@(r0,r2),r2
	extu.b	r1,r1
	tst	r2,r1
	bt.s	.L4431
	mov	#45,r2
	bra	.L4026
	nop
.L4457:
	mov.l	.L4697,r2
	add	r0,r2
	cmp/hi	r1,r2
	bf	.L4026
	mov.l	.L4698,r2
	cmp/hi	r2,r0
	bf	.L4026
	mov.l	.L4699,r2
	add	r0,r2
	cmp/hi	r1,r2
	bf	.L4026
	mov.l	.L4700,r1
	cmp/hi	r1,r0
	bf	.L4780
	bra	.L4026
	nop
.L4431:
	mov.l	@(28,r15),r0
	mov.l	.L4701,r3
	add	r0,r3
	cmp/hi	r2,r3
	bf	.L4026
	mov.w	.L4702,r2
	cmp/eq	r2,r0
	bf	.L4021
	mov.l	.L4711,r2
	mov.l	@(4,r2),r3
	mov.w	.L4704,r2
	cmp/eq	r2,r3
	bf	.L4781
	bra	.L4026
	nop
.L4021:
	mov.l	.L4705,r2
	cmp/eq	r2,r0
	bf.s	.L4023
	tst	r1,r1
	mov.l	.L4711,r2
	mov.l	@(4,r2),r3
	mov.l	.L4707,r2
	cmp/eq	r2,r3
	bt	.L4026
.L4781:
	bra	.L4432
	tst	r1,r1
.L4023:
	bt.s	.L4780
	mov.l	@(28,r15),r0
	mov	#12,r1
	mov.w	.L4708,r2
	add	r0,r2
	cmp/hi	r1,r2
	bf	.L4026
.L4031:
	mov.l	.L4711,r1
	mov.w	@(10,r1),r0
	mov.l	@(4,r1),r4
	mov.l	.L4712,r1
	jsr	@r1
	extu.w	r0,r5
.L4780:
	mov.w	.L4880,r2
	braf	r2
	mov	#1,r2
.L4880:
	.word .L4832-.L4880
.L4026:
	mov.l	.L4711,r1
	mov.w	@(10,r1),r0
	mov.l	@(4,r1),r4
	mov.l	.L4712,r1
	jsr	@r1
	extu.w	r0,r5
	bra	.L3739
	mov	#1,r0
.L3971:
	bt.s	.L4785
	mov.l	@(4,r8),r6
	bra	.L4434
	mov	r10,r0
.L4785:
	mov.l	.L4714,r0
	neg	r6,r13
	mov	#2,r1
	mov	r9,r4
	mov.l	r1,@(4,r15)
	mov	r13,r7
	mov.l	r11,@r15
	jsr	@r0
	mov	#0,r5
	bra	.L3975
	mov	r0,r9
.L3922:
	cmp/eq	#9,r0
	bf.s	.L4851
	mov	r8,r0
.L4029:
	mov	r8,r0
	cmp/eq	#11,r0
	mov	r5,r13
	movt	r2
	sub	r6,r13
	bra	.L4442
	add	#2,r2
.L4459:
	and	r8,r0
	mov	r5,r1
	cmp/eq	#9,r0
	mov	r6,r5
	bt.s	.L4029
	mov	r1,r6
	mov	r8,r0
.L4851:
	cmp/eq	#13,r0
	bf.s	.L3926
	cmp/eq	#8,r0
	mov	r5,r13
	add	r6,r13
	mov	#1,r2
.L4442:
	mov.l	.L4714,r0
	mov	r9,r4
	mov.l	r2,@(4,r15)
	mov	r13,r7
	jsr	@r0
	mov.l	r11,@r15
	bra	.L3925
	mov	r0,r9
.L3926:
	bf.s	.L3927
	mov	r13,r0
	mov	r5,r13
	bra	.L3928
	or	r6,r13
.L3927:
	cmp/eq	#8,r0
	mov	r5,r13
	bf.s	.L3928
	xor	r6,r13
	mov	r5,r13
	and	r6,r13
.L3928:
	mov.l	.L4715,r0
	mov	r9,r4
	mov	r11,r6
	jsr	@r0
	mov	r13,r5
	mov	r0,r9
.L3925:
	mov	r15,r1
	mov	r8,r0
	add	#84,r1
	cmp/eq	#11,r0
	bf.s	.L3930
	mov.l	r1,@(44,r15)
	mov.l	@(40,r15),r3
	tst	r3,r3
	bf.s	.L3930
	mov	r11,r0
	cmp/eq	#4,r0
.L4859:
	bf	.L3932
	bra	.L3938
	mov	#6,r8
.L3930:
	tst	r14,r14
	mov.l	.L4716,r2
	bt.s	.L3933
	mov	r14,r0
	mov	r15,r4
	mov	#0,r7
	mov	r13,r6
	mov	r11,r5
	jsr	@r2
	add	#84,r4
	tst	r12,r12
	bt.s	.L3934
	mov	r11,r0
	bra	.L4462
	cmp/eq	#4,r0
.L3933:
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
	bf.s	.L4425
	mov	r11,r0
	bra	.L4859
	cmp/eq	#4,r0
.L3934:
	cmp/eq	#4,r0
	bt	.L3939
.L3932:
	bra	.L3938
	mov	#4,r8
	.align 1
.L4702:
	.short	19814
.L4704:
	.short	19824
.L4708:
	.short	-3504
.L4717:
	.align 2
.L4690:
	.long	___lshrsi3_r0
.L4715:
	.long	_er09_nz
.L4716:
	.long	_er09_write
.L4711:
	.long	_cpu+64
.L4695:
	.long	_er_legacy_buckets_exact.lto_priv.313
.L4696:
	.long	_er_legacy_masks.lto_priv.314
.L4697:
	.long	-430744
.L4698:
	.long	430157
.L4699:
	.long	-430804
.L4700:
	.long	430863
.L4701:
	.long	-47392
.L4705:
	.long	45508
.L4707:
	.long	45516
.L4712:
	.long	_er09_sync_fault
.L4714:
	.long	_er09_math
.L4425:
	cmp/eq	#4,r0
	bf.s	.L3938
	mov	#4,r8
	mov.l	@(56,r15),r0
	tst	r0,r0
	bt.s	.L3938
	mov	#8,r8
	mov.l	@(36,r15),r0
	cmp/eq	#4,r0
	bt.s	.L4463
	mov.l	@(52,r15),r1
	bra	.L3938
	mov	#6,r8
.L4462:
	bt.s	.L3938
	mov	#12,r8
.L3939:
	bra	.L3938
	mov	#8,r8
.L4463:
	tst	r1,r1
	bf	.L3939
	bra	.L3938
	mov	#6,r8
.L3938:
	mov.l	@(44,r15),r2
	mov.b	@(15,r2),r0
	extu.b	r0,r0
	bra	.L3762
	add	r0,r8
.L3992:
	tst	r0,r0
	bf.s	.L4464
	tst	r1,r1
	mov	#-1,r14
	negc	r14,r14
	mov	r12,r3
	bra	.L3988
	mov	#0,r13
.L4464:
	mov	r12,r3
	mov	#0,r14
	bra	.L3988
	mov	#0,r13
.L4432:
	bt	.L4784
	bra	.L4031
	nop
.L4784:
	mov.w	.L4881,r2
	braf	r2
	mov	#1,r2
.L4881:
	.word .L4832-.L4881
.L3739:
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
	mov.l	.L4969,r12
	sts.l	pr,@-r15
	mov.l	.L4970,r1
	mov.l	@(52,r12),r11
	mov.l	.L4971,r0
	and	r11,r1
	mov.w	.L4972,r2
	add	r0,r1
	cmp/hi	r2,r1
	bt.s	.L5104
	mov	r4,r9
	shlr	r1
	bt	.L5104
	mov	r12,r10
	mov.l	.L4973,r1
	add	#64,r10
	mov.w	@(8,r10),r0
	cmp/eq	r1,r4
	bf.s	.L5162
	extu.w	r0,r8
	bra	.L4884
	mov	r11,r4
.L5162:
	cmp/hi	r1,r4
	bt.s	.L4885
	add	#-26,r1
	cmp/eq	r1,r4
	bf.s	.L5161
	cmp/hi	r1,r4
	bra	.L4886
	nop
.L5161:
	bt.s	.L4887
	add	#-12,r1
	cmp/eq	r1,r4
	bf.s	.L5160
	cmp/hi	r1,r4
	bra	.L4888
	nop
.L5160:
	bt.s	.L4889
	add	#-8,r1
	cmp/eq	r1,r4
	bf.s	.L5159
	add	#4,r1
	bra	.L4890
	mov	r11,r4
.L5159:
	cmp/eq	r1,r4
	bf	.L5158
	bra	.L4891
	nop
.L5158:
.L5104:
	bra	.L5163
	mov	#0,r0
.L4889:
	mov.l	.L4974,r1
	cmp/eq	r1,r4
	bf.s	.L5157
	add	#4,r1
	bra	.L4892
	nop
.L5157:
	cmp/eq	r1,r4
	bf	.L5156
	bra	.L4893
	nop
.L5156:
	bra	.L5163
	mov	#0,r0
.L4887:
	mov.l	.L4975,r1
	cmp/eq	r1,r4
	bf.s	.L5155
	cmp/hi	r1,r4
	bra	.L4894
	nop
.L5155:
	bt.s	.L4895
	add	#-6,r1
	cmp/eq	r1,r4
	bf.s	.L5154
	add	#4,r1
	bra	.L5164
	mov.l	@(4,r12),r6
.L5154:
	cmp/eq	r1,r4
	bf	.L5117
	bra	.L4897
	nop
.L5117:
	bra	.L5163
	mov	#0,r0
.L4895:
	mov.l	.L4976,r1
	cmp/eq	r1,r4
	bf	.L5152
	bra	.L4898
	nop
.L5152:
	add	#2,r1
	cmp/eq	r1,r4
	bf.s	.L5151
	add	#-6,r1
	bra	.L4899
	nop
.L5151:
	cmp/eq	r1,r4
	bf	.L5117
	bra	.L5165
	mov.l	@(4,r12),r6
.L4885:
	mov.l	.L4977,r1
	cmp/eq	r1,r4
	bf.s	.L5149
	cmp/hi	r1,r4
	bra	.L4901
	nop
.L5149:
	bt.s	.L4902
	add	#-14,r1
	cmp/eq	r1,r4
	bf.s	.L5148
	cmp/hi	r1,r4
	bra	.L4903
	nop
.L5148:
	bt.s	.L4904
	add	#-8,r1
	cmp/eq	r1,r4
	bf	.L5130
	bra	.L4905
	nop
.L5130:
	add	#2,r1
	cmp/eq	r1,r4
	bf	.L5146
	bra	.L5166
	mov.l	@(28,r12),r9
.L5146:
	bra	.L5163
	mov	#0,r0
.L4904:
	mov.l	.L4978,r1
	cmp/eq	r1,r4
	bf.s	.L5145
	add	#4,r1
	bra	.L4907
	nop
.L5145:
	cmp/eq	r1,r4
	bf	.L5144
	bra	.L4908
	nop
.L5144:
	bra	.L5163
	mov	#0,r0
	.align 1
.L4972:
	.short	16362
.L4979:
	.align 2
.L4969:
	.long	_cpu
.L4970:
	.long	16777215
.L4971:
	.long	-1654784
.L4973:
	.long	430910
.L4974:
	.long	430876
.L4975:
	.long	430892
.L4976:
	.long	430902
.L4977:
	.long	430936
.L4978:
	.long	430928
.L4902:
	mov.l	.L4980,r1
	cmp/eq	r1,r4
	bf.s	.L5143
	cmp/hi	r1,r4
	bra	.L5167
	mov.l	@(28,r12),r9
.L5143:
	bt.s	.L4910
	add	#-6,r1
	cmp/eq	r1,r4
	bf.s	.L5142
	add	#4,r1
	bra	.L5168
	mov.l	@(4,r12),r6
.L5142:
	cmp/eq	r1,r4
	bf	.L5129
	bra	.L4912
	nop
.L5129:
	bra	.L4941
	mov	#0,r0
.L4910:
	mov.l	.L4981,r1
	cmp/eq	r1,r4
	bf	.L5140
	bra	.L4913
	nop
.L5140:
	add	#2,r1
	cmp/eq	r1,r4
	bf.s	.L5139
	add	#-6,r1
	bra	.L5169
	mov.l	@(28,r12),r9
.L5139:
	cmp/eq	r1,r4
	bf	.L5129
	bra	.L5170
	mov.l	@(4,r12),r6
.L4890:
	mov.l	.L4986,r0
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
	mov.l	.L4991,r1
	mov.l	.L4990,r2
	mov.w	.L4989,r0
	mov.l	r1,@(0,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-12,r1
	mov	r8,r0
	mov.l	r9,@(4,r10)
	cmp/pl	r1
	mov.w	r0,@(8,r10)
	bt.s	.L4891
	mov.l	r1,@(52,r2)
	bra	.L5171
	mov	#1,r0
.L4884:
	mov.l	.L4986,r0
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
	mov.l	.L4987,r1
	mov.l	.L4990,r2
	mov.w	.L4989,r0
	mov.l	r1,@(0,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-12,r1
	mov	r8,r0
	mov.l	r9,@(4,r10)
	cmp/pl	r1
	mov.w	r0,@(8,r10)
	bf.s	.L5147
	mov.l	r1,@(52,r2)
	bra	.L4905
	nop
.L5147:
	bra	.L5171
	mov	#1,r0
.L4891:
	mov.l	.L4990,r2
	mov	r8,r0
	tst	#4,r0
	extu.w	r8,r5
	mov.l	.L4991,r7
	mov.w	.L4992,r3
	bt.s	.L4919
	mov.l	@(52,r2),r1
	mov.l	.L4993,r6
	mov	r3,r0
	add	#-10,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bt.s	.L4888
	mov.l	r1,@(52,r2)
.L5132:
	bra	.L5171
	mov	#1,r0
.L4919:
	mov.l	.L4994,r6
	mov	r3,r0
	mov.w	r0,@(10,r10)
	add	#-8,r1
	mov	r5,r0
	mov.w	r0,@(8,r10)
	mov	#1,r0
	mov.l	r6,@(0,r10)
	mov.l	r7,@(4,r10)
	bra	.L4882
	mov.l	r1,@(52,r2)
	.align 1
.L4989:
	.short	18989
.L4992:
	.short	26370
.L4995:
	.align 2
.L4980:
	.long	430944
.L4981:
	.long	430954
.L4986:
	.long	_fr1.lto_priv.158
.L4991:
	.long	430868
.L4990:
	.long	_cpu+188
.L4987:
	.long	430914
.L4993:
	.long	430872
.L4994:
	.long	430870
.L4888:
	mov.l	.L5026,r0
	mov	r11,r14
	add	#17,r14
	jsr	@r0
	mov	r14,r4
	mov	r0,r13
	mov.l	.L5027,r9
	mov	#1,r4
	mov.l	@(28,r12),r0
	mov	r13,r5
	mov.l	.L5028,r1
	jsr	@r9
	and	#7,r0
	or	r0,r5
	mov	r0,r9
	extu.b	r5,r5
	jsr	@r1
	mov	r14,r4
	mov.l	.L4999,r1
	tst	r9,r13
	mov.l	.L5021,r2
	mov	#-5,r0
	and	r8,r0
	movt	r8
	shll2	r8
	mov.l	r1,@(0,r10)
	add	#-4,r1
	or	r0,r8
	mov.l	r1,@(4,r10)
	mov.w	.L5001,r0
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-16,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L5132
	mov.l	r1,@(52,r2)
.L4892:
	mov.l	.L5002,r0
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
	mov.l	.L5003,r1
	or	r3,r8
	or	r2,r8
	mov.l	.L5021,r2
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.w	.L5005,r0
	mov.l	r1,@(4,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-12,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L5132
	mov.l	r1,@(52,r2)
.L4893:
	mov.l	.L5026,r0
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
	mov.l	.L5011,r1
	or	r3,r8
	or	r2,r8
	mov.l	.L5021,r2
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.w	.L5009,r0
	mov.l	r1,@(4,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-12,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L5133
	mov.l	r1,@(52,r2)
.L4886:
	mov.l	.L5021,r2
	mov	r8,r0
	tst	#4,r0
	extu.w	r8,r5
	mov.l	.L5011,r7
	mov.w	.L5012,r3
	bf.s	.L4923
	mov.l	@(52,r2),r1
	mov.l	.L5013,r6
	mov	r3,r0
	add	#-10,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bf.s	.L5150
	mov.l	r1,@(52,r2)
	bra	.L4900
	mov.l	@(4,r12),r6
.L5150:
.L5133:
	bra	.L5171
	mov	#1,r0
.L4923:
	mov.l	.L5014,r6
	mov	r3,r0
	add	#-8,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bf.s	.L5133
	mov.l	r1,@(52,r2)
.L4896:
	mov.l	@(4,r12),r6
.L5164:
	mov	#-16,r7
	mov.w	.L5015,r2
	extu.w	r6,r6
	mov.w	.L5016,r5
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
	mov.w	.L5017,r2
	shll2	r8
	add	r8,r8
	cmp/hs	r6,r2
	movt	r0
	add	r1,r1
	or	r0,r8
	or	r1,r8
	mov.l	.L5022,r1
	shll2	r3
	mov.l	.L5021,r2
	or	r7,r8
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.w	.L5020,r0
	or	r3,r8
	mov.l	r1,@(4,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-8,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L5133
	mov.l	r1,@(52,r2)
.L4897:
	mov.l	.L5021,r2
	mov	r8,r0
	tst	#1,r0
	extu.w	r8,r5
	mov.l	.L5022,r7
	mov.w	.L5023,r3
	bt.s	.L4925
	mov.l	@(52,r2),r1
	mov.l	.L5029,r6
	bra	.L5172
	mov	r3,r0
.L4925:
	mov.l	.L5025,r6
	mov	r3,r0
	add	#-8,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bf.s	.L5133
	mov.l	r1,@(52,r2)
.L4894:
	mov.l	.L5026,r0
	add	#17,r11
	jsr	@r0
	mov	r11,r4
	mov	r0,r13
	mov.l	.L5027,r9
	mov	#1,r4
	mov.l	@(28,r12),r0
	mov.l	.L5028,r1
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
	mov.l	.L5029,r1
	bra	.L4966
	shll2	r2
	.align 1
.L5001:
	.short	4077
.L5005:
	.short	12845
.L5009:
	.short	18989
.L5012:
	.short	26124
.L5015:
	.short	-288
.L5016:
	.short	-32768
.L5017:
	.short	287
.L5020:
	.short	3137
.L5023:
	.short	25860
.L5030:
	.align 2
.L5026:
	.long	_fr1.lto_priv.158
.L5027:
	.long	___ashlsi3_r0
.L5028:
	.long	_fw1.lto_priv.161
.L4999:
	.long	430876
.L5021:
	.long	_cpu+188
.L5002:
	.long	_fr2.lto_priv.159
.L5003:
	.long	430880
.L5011:
	.long	430884
.L5013:
	.long	430898
.L5014:
	.long	430886
.L5022:
	.long	430890
.L5029:
	.long	430896
.L5025:
	.long	430892
.L4900:
.L5165:
	mov	#-16,r7
	mov.w	.L5031,r2
	extu.w	r6,r6
	mov.w	.L5032,r5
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
	mov.w	.L5033,r2
	shll2	r8
	add	r8,r8
	cmp/hs	r6,r2
	movt	r0
	add	r1,r1
	or	r0,r8
	or	r1,r8
	mov.l	.L5038,r1
	shll2	r3
	mov.l	.L5048,r2
	or	r7,r8
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.w	.L5036,r0
	or	r3,r8
	mov.l	r1,@(4,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-8,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L5135
	mov.l	r1,@(52,r2)
.L4898:
	mov.l	.L5048,r2
	mov	r8,r0
	tst	#1,r0
	extu.w	r8,r5
	mov.l	.L5038,r7
	mov.w	.L5039,r3
	bt.s	.L4928
	mov.l	@(52,r2),r1
	mov.l	.L5045,r6
	bra	.L5172
	mov	r3,r0
.L4928:
	mov.l	.L5041,r6
	mov	r3,r0
	add	#-8,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bf.s	.L5135
	mov.l	r1,@(52,r2)
.L4899:
	mov.l	.L5042,r0
	add	#17,r11
	jsr	@r0
	mov	r11,r4
	mov	r0,r13
	mov.l	.L5043,r9
	mov	#1,r4
	mov.l	@(28,r12),r0
	mov.l	.L5053,r1
	jsr	@r9
	and	#7,r0
	not	r0,r5
	and	r13,r5
	mov	r0,r9
	extu.b	r5,r5
	jsr	@r1
	mov	r11,r4
	tst	r9,r13
	mov.l	.L5045,r1
	mov	#-5,r0
	movt	r2
	and	r0,r8
	shll2	r2
.L4966:
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.l	r1,@(4,r10)
	mov.w	.L5046,r1
	mov	r1,r0
	mov.w	r0,@(10,r10)
	mov	r2,r0
	mov.l	.L5048,r2
	or	r8,r0
	mov.w	r0,@(8,r10)
	mov	#1,r0
	mov.l	@(52,r2),r1
	add	#-16,r1
	bra	.L4882
	mov.l	r1,@(52,r2)
.L4905:
	mov.l	.L5048,r2
	mov	r8,r0
	tst	#4,r0
	extu.w	r8,r5
	mov.l	.L5049,r7
	mov.w	.L5050,r3
	bt.s	.L4930
	mov.l	@(52,r2),r1
	mov.l	.L5051,r6
	mov	r3,r0
	add	#-10,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bt.s	.L4903
	mov.l	r1,@(52,r2)
.L5135:
	bra	.L5171
	mov	#1,r0
.L4930:
	mov.l	.L5052,r6
	mov	r3,r0
	add	#-8,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bf.s	.L5135
	mov.l	r1,@(52,r2)
.L4906:
	mov.l	@(28,r12),r9
.L5166:
	mov	r11,r4
	mov.l	.L5053,r1
	extu.b	r9,r12
	mov	r12,r5
	jsr	@r1
	add	#17,r4
	tst	r12,r12
	mov	#-16,r0
	movt	r2
	and	r0,r8
	mov.l	.L5054,r1
	bra	.L4968
	shll2	r2
	.align 1
.L5031:
	.short	-256
.L5032:
	.short	-32768
.L5033:
	.short	255
.L5036:
	.short	3137
.L5039:
	.short	25860
.L5046:
	.short	4013
.L5050:
	.short	26374
.L5055:
	.align 2
.L5038:
	.long	430902
.L5048:
	.long	_cpu+188
.L5045:
	.long	430908
.L5041:
	.long	430904
.L5042:
	.long	_fr1.lto_priv.158
.L5043:
	.long	___ashlsi3_r0
.L5053:
	.long	_fw1.lto_priv.161
.L5049:
	.long	430914
.L5051:
	.long	430922
.L5052:
	.long	430916
.L5054:
	.long	430920
.L4903:
	mov.l	.L5084,r1
	mov	r11,r4
	mov	#2,r5
	jsr	@r1
	add	#17,r4
	mov	#-16,r1
	and	r1,r8
	mov.l	.L5057,r1
	mov.l	.L5079,r2
	mov.l	r1,@(0,r10)
	add	#-6,r1
	mov.w	.L5059,r0
	mov.l	r1,@(4,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-16,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L5135
	mov.l	r1,@(52,r2)
.L4907:
	mov.l	.L5060,r0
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
	mov.l	.L5061,r1
	or	r3,r8
	or	r2,r8
	mov.l	.L5079,r2
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.w	.L5063,r0
	mov.l	r1,@(4,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-12,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L5135
	mov.l	r1,@(52,r2)
.L4908:
	mov.l	.L5064,r0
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
	mov.l	.L5069,r1
	or	r3,r8
	or	r2,r8
	mov.l	.L5079,r2
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.w	.L5067,r0
	mov.l	r1,@(4,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-12,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L5136
	mov.l	r1,@(52,r2)
.L4901:
	mov.l	.L5079,r2
	mov	r8,r0
	tst	#4,r0
	extu.w	r8,r5
	mov.l	.L5069,r7
	mov.w	.L5070,r3
	bf.s	.L4934
	mov.l	@(52,r2),r1
	mov.l	.L5071,r6
	mov	r3,r0
	add	#-10,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bf.s	.L5138
	mov.l	r1,@(52,r2)
	bra	.L4915
	mov.l	@(4,r12),r6
.L5138:
.L5136:
	bra	.L5171
	mov	#1,r0
.L4934:
	mov.l	.L5072,r6
	mov	r3,r0
	add	#-8,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bf.s	.L5136
	mov.l	r1,@(52,r2)
.L4911:
	mov.l	@(4,r12),r6
.L5168:
	mov	#-16,r7
	mov.w	.L5073,r2
	extu.w	r6,r6
	mov	r6,r1
	add	r6,r2
	extu.w	r2,r2
	xor	r2,r1
	and	r6,r1
	tst	r2,r2
	swap.b	r1,r0
	mov.w	.L5074,r5
	movt	r3
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r1
	tst	r5,r2
	mov	#-1,r2
	and	r8,r7
	negc	r2,r8
	mov.w	.L5075,r2
	shll2	r8
	add	r8,r8
	cmp/hs	r6,r2
	movt	r0
	add	r1,r1
	or	r0,r8
	or	r1,r8
	mov.l	.L5080,r1
	shll2	r3
	mov.l	.L5079,r2
	or	r7,r8
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.w	.L5078,r0
	or	r3,r8
	mov.l	r1,@(4,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-8,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L5136
	mov.l	r1,@(52,r2)
.L4912:
	mov.l	.L5079,r2
	mov	r8,r0
	tst	#1,r0
	extu.w	r8,r5
	mov.l	.L5080,r7
	mov.w	.L5081,r3
	bt.s	.L4936
	mov.l	@(52,r2),r1
	mov.l	.L5085,r6
	bra	.L5172
	mov	r3,r0
.L4936:
	mov.l	.L5083,r6
	mov	r3,r0
	add	#-8,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bf.s	.L4967
	mov.l	r1,@(52,r2)
.L4909:
	mov.l	@(28,r12),r9
.L5167:
	mov	r11,r4
	mov.l	.L5084,r1
	extu.b	r9,r12
	mov	r12,r5
	jsr	@r1
	add	#17,r4
	tst	r12,r12
	mov.l	.L5085,r1
	mov	#-16,r0
	movt	r2
	and	r0,r8
	shll2	r2
.L4968:
	mov.w	.L5086,r0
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
	bra	.L4964
	or	r8,r0
	.align 1
.L5059:
	.short	7036
.L5063:
	.short	12845
.L5067:
	.short	18989
.L5070:
	.short	26124
.L5073:
	.short	-288
.L5074:
	.short	-32768
.L5075:
	.short	287
.L5078:
	.short	3137
.L5081:
	.short	25860
.L5086:
	.short	6983
.L5087:
	.align 2
.L5084:
	.long	_fw1.lto_priv.161
.L5057:
	.long	430928
.L5079:
	.long	_cpu+188
.L5060:
	.long	_fr2.lto_priv.159
.L5061:
	.long	430932
.L5064:
	.long	_fr1.lto_priv.158
.L5069:
	.long	430936
.L5071:
	.long	430950
.L5072:
	.long	430938
.L5080:
	.long	430942
.L5085:
	.long	430948
.L5083:
	.long	430944
.L4915:
.L5170:
	mov	#-16,r7
	mov.w	.L5088,r2
	extu.w	r6,r6
	mov	r6,r1
	add	r6,r2
	extu.w	r2,r2
	xor	r2,r1
	and	r6,r1
	tst	r2,r2
	swap.b	r1,r0
	mov.w	.L5089,r5
	movt	r3
	mov	#-1,r1
	tst	#128,r0
	negc	r1,r1
	tst	r5,r2
	mov	#-1,r2
	and	r8,r7
	negc	r2,r8
	mov.w	.L5090,r2
	shll2	r8
	add	r8,r8
	cmp/hs	r6,r2
	movt	r0
	add	r1,r1
	or	r0,r8
	or	r1,r8
	mov.l	.L5095,r1
	shll2	r3
	mov.l	.L5102,r2
	or	r7,r8
	mov.l	r1,@(0,r10)
	add	#-4,r1
	mov.w	.L5093,r0
	or	r3,r8
	mov.l	r1,@(4,r10)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r10)
	add	#-8,r1
	mov	r8,r0
	mov.w	r0,@(8,r10)
	cmp/pl	r1
	bf.s	.L4967
	mov.l	r1,@(52,r2)
.L4913:
	mov.l	.L5102,r2
	mov	r8,r0
	tst	#1,r0
	extu.w	r8,r5
	mov.l	.L5095,r7
	mov.w	.L5096,r3
	bt.s	.L4939
	mov.l	@(52,r2),r1
	mov.l	.L5100,r6
	mov	r3,r0
.L5172:
	mov.w	r0,@(10,r10)
	add	#-10,r1
	mov	r5,r0
	mov.l	r6,@(0,r10)
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	mov.l	r1,@(52,r2)
.L4967:
	mov	#1,r0
.L5171:
	bra	.L4882
	nop
.L4939:
	mov.l	.L5098,r6
	mov	r3,r0
	add	#-8,r1
	mov.w	r0,@(10,r10)
	mov	r5,r0
	mov.l	r6,@(0,r10)
	cmp/pl	r1
	mov.l	r7,@(4,r10)
	mov.w	r0,@(8,r10)
	bf.s	.L4967
	mov.l	r1,@(52,r2)
.L4914:
	mov.l	@(28,r12),r9
.L5169:
	mov	r11,r4
	mov.l	.L5099,r1
	extu.b	r9,r12
	mov	r12,r5
	jsr	@r1
	add	#17,r4
	mov	#-16,r0
	and	r0,r8
	mov.l	.L5100,r1
	tst	r12,r12
	mov.w	.L5101,r0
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
.L4964:
	or	r2,r0
	mov.l	.L5102,r2
	mov.w	r0,@(8,r10)
	mov	#1,r0
	mov.l	@(52,r2),r1
	add	#-12,r1
	mov.l	r1,@(52,r2)
.L4941:
.L4882:
.L5163:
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
.L5088:
	.short	-256
.L5089:
	.short	-32768
.L5090:
	.short	255
.L5093:
	.short	3137
.L5096:
	.short	25860
.L5101:
	.short	6983
.L5103:
	.align 2
.L5095:
	.long	430954
.L5102:
	.long	_cpu+188
.L5100:
	.long	430960
.L5098:
	.long	430956
.L5099:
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
	mov.l	.L5273,r11
	sts.l	pr,@-r15
	mov.l	@(52,r11),r12
	mov.l	.L5274,r2
	mov	r12,r1
	mov.l	.L5277,r0
	and	r2,r1
	mov.w	.L5276,r3
	add	r0,r1
	cmp/hi	r3,r1
	bf.s	.L5415
	mov	#0,r0
	bra	.L5173
	nop
.L5415:
	mov.l	@(56,r11),r14
	mov.l	.L5277,r3
	and	r14,r2
	add	r3,r2
	or	r2,r1
	shlr	r1
	bt	.L5389
	mov.w	.L5278,r1
	cmp/hi	r1,r2
	bt	.L5389
	mov	r11,r9
	mov.l	.L5279,r1
	add	#64,r9
	mov.w	@(8,r9),r0
	mov	r9,r10
	add	#124,r10
	cmp/eq	r1,r4
	extu.w	r0,r8
	bf.s	.L5453
	mov.l	@(52,r10),r13
	bra	.L5454
	mov.l	@(16,r11),r3
.L5453:
	cmp/hi	r1,r4
	bt.s	.L5176
	add	#-26,r1
	cmp/eq	r1,r4
	bf.s	.L5452
	cmp/hi	r1,r4
	bra	.L5177
	nop
.L5452:
	bt.s	.L5178
	add	#-14,r1
	cmp/eq	r1,r4
	bf.s	.L5451
	cmp/hi	r1,r4
	bra	.L5455
	mov	r8,r0
.L5451:
	bt.s	.L5180
	add	#-6,r1
	cmp/eq	r1,r4
	bf.s	.L5450
	add	#2,r1
	bra	.L5181
	mov	#-16,r0
.L5450:
	cmp/eq	r1,r4
	bf	.L5449
	bra	.L5182
	nop
.L5449:
.L5389:
	bra	.L5456
	mov	#0,r0
.L5180:
	mov.l	.L5280,r1
	cmp/eq	r1,r4
	bf.s	.L5448
	add	#6,r1
	bra	.L5457
	mov.l	@(28,r11),r11
.L5448:
	cmp/eq	r1,r4
	bf	.L5447
	bra	.L5458
	mov	#0,r1
.L5447:
	add	#-10,r1
	cmp/eq	r1,r4
	bf	.L5389
	bra	.L5459
	mov.l	@(28,r11),r13
.L5178:
	mov.l	.L5281,r1
	cmp/eq	r1,r4
	bf.s	.L5445
	cmp/hi	r1,r4
	bra	.L5186
	nop
.L5445:
	bt.s	.L5187
	add	#-6,r1
	cmp/eq	r1,r4
	bf.s	.L5444
	add	#2,r1
	bra	.L5188
	nop
.L5444:
	cmp/eq	r1,r4
	bf	.L5443
	bra	.L5460
	mov.l	@(32,r11),r1
.L5443:
	add	#-6,r1
	cmp/eq	r1,r4
	bf	.L5389
	bra	.L5190
	nop
.L5187:
	mov.l	.L5282,r1
	cmp/eq	r1,r4
	bf	.L5442
	bra	.L5461
	mov.l	@r11,r3
.L5442:
	add	#4,r1
	cmp/eq	r1,r4
	bf	.L5441
	bra	.L5462
	mov	r8,r0
.L5441:
	add	#-6,r1
	cmp/eq	r1,r4
	bf	.L5389
	bra	.L5463
	mov	r8,r0
.L5176:
	mov.l	.L5283,r1
	cmp/eq	r1,r4
	bf.s	.L5440
	cmp/hi	r1,r4
	bra	.L5194
	nop
.L5440:
	bt.s	.L5195
	add	#-10,r1
	cmp/eq	r1,r4
	bf.s	.L5439
	cmp/hi	r1,r4
	bra	.L5464
	mov.l	@r11,r3
.L5439:
	bt.s	.L5197
	add	#-6,r1
	cmp/eq	r1,r4
	bf	.L5438
	bra	.L5465
	mov	r8,r0
.L5438:
	add	#2,r1
	cmp/eq	r1,r4
	bf	.L5408
	bra	.L5466
	mov.l	@(16,r11),r6
.L5408:
	bra	.L5244
	mov	#0,r0
	.align 1
.L5276:
	.short	16360
.L5278:
	.short	8606
.L5284:
	.align 2
.L5273:
	.long	_cpu
.L5274:
	.long	16777215
.L5277:
	.long	-1654784
.L5279:
	.long	430112
.L5280:
	.long	430078
.L5281:
	.long	430100
.L5282:
	.long	430106
.L5283:
	.long	430132
.L5197:
	mov.l	.L5285,r1
	cmp/eq	r1,r4
	bf.s	.L5436
	add	#2,r1
	bra	.L5467
	mov.l	@(16,r11),r2
.L5436:
	cmp/eq	r1,r4
	bf	.L5435
	bra	.L5468
	mov	#0,r1
.L5435:
	add	#-4,r1
	cmp/eq	r1,r4
	bf	.L5408
	bra	.L5469
	mov	r8,r0
.L5195:
	mov.l	.L5286,r1
	cmp/eq	r1,r4
	bf.s	.L5434
	cmp/hi	r1,r4
	bra	.L5470
	mov.l	@(16,r11),r1
.L5434:
	bt.s	.L5204
	add	#-6,r1
	cmp/eq	r1,r4
	bf.s	.L5433
	add	#4,r1
	bra	.L5471
	mov.l	@(8,r11),r2
.L5433:
	cmp/eq	r1,r4
	bf.s	.L5432
	add	#-6,r1
	bra	.L5472
	mov.l	@(8,r11),r2
.L5432:
	cmp/eq	r1,r4
	bf	.L5408
	bra	.L5473
	mov.l	@(8,r11),r1
.L5204:
	mov.l	.L5287,r1
	cmp/eq	r1,r4
	bf	.L5431
	bra	.L5474
	mov	r8,r0
.L5431:
	add	#2,r1
	cmp/eq	r1,r4
	bf.s	.L5430
	add	#-8,r1
	bra	.L5475
	mov.l	@(28,r11),r11
.L5430:
	cmp/eq	r1,r4
	bf	.L5408
	bra	.L5476
	mov.l	@(32,r11),r1
.L5181:
	and	r8,r0
	mov.l	r1,@(0,r9)
	mov	#4,r8
	mov.l	.L5288,r1
	or	r0,r8
	mov.w	.L5289,r0
	mov	#0,r2
	mov.l	r1,@(4,r9)
	mov	r13,r1
	add	#-4,r1
	mov.w	r0,@(10,r9)
	mov	r8,r0
	mov.l	r2,@r11
	cmp/pl	r1
	mov.w	r0,@(8,r9)
	bf.s	.L5414
	mov.l	r1,@(52,r10)
.L5182:
	mov.l	.L5290,r0
	mov	r12,r4
	jsr	@r0
	add	#23,r4
	mov.l	@r11,r1
	tst	r0,r0
	mov.w	.L5291,r2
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
	mov.l	.L5294,r1
	add	r8,r8
	mov	r8,r0
	or	r3,r0
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov	r0,r8
	mov.l	r1,@(4,r9)
	shll2	r2
	mov.w	.L5293,r0
	or	r2,r8
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-12,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L5414
	mov.l	r1,@(52,r10)
.L5179:
	mov	r8,r0
.L5455:
	tst	#4,r0
	extu.w	r8,r6
	mov.l	.L5294,r3
	mov.w	.L5295,r2
	bf.s	.L5213
	mov.l	@(52,r10),r1
	mov.l	.L5296,r7
	mov	r2,r0
	add	#-10,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bt.s	.L5184
	mov.l	r1,@(52,r10)
.L5414:
	bra	.L5173
	mov	#1,r0
.L5213:
	mov.l	.L5297,r7
	mov	r2,r0
	add	#-8,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bf.s	.L5414
	mov.l	r1,@(52,r10)
.L5185:
	mov.l	@(28,r11),r13
.L5459:
	mov	r12,r4
	mov.l	.L5298,r1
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
	mov.l	.L5299,r1
	shll2	r8
	mov.w	.L5300,r0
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
	bf.s	.L5414
	mov.l	r1,@(52,r10)
.L5183:
	mov.l	@(28,r11),r11
.L5457:
	mov	r12,r4
	mov.l	.L5301,r1
	mov	r11,r5
	jsr	@r1
	add	#12,r4
	mov	#-16,r0
	and	r0,r8
	mov.w	.L5302,r0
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
	mov.l	.L5303,r2
	mov.l	@(52,r10),r1
	mov.l	r2,@(0,r9)
	add	#-16,r1
	add	#-4,r2
	mov.w	r0,@(8,r9)
	mov	#1,r0
	mov.l	r2,@(4,r9)
	bra	.L5173
	mov.l	r1,@(52,r10)
	.align 1
.L5289:
	.short	28672
.L5291:
	.short	-256
.L5293:
	.short	4141
.L5295:
	.short	26122
.L5300:
	.short	6983
.L5302:
	.short	11079
.L5304:
	.align 2
.L5285:
	.long	430128
.L5286:
	.long	430144
.L5287:
	.long	430152
.L5288:
	.long	430066
.L5290:
	.long	_fr1.lto_priv.158
.L5294:
	.long	430072
.L5296:
	.long	430084
.L5297:
	.long	430074
.L5298:
	.long	_fw1.lto_priv.161
.L5299:
	.long	430078
.L5301:
	.long	_fw4.lto_priv.163
.L5303:
	.long	430082
.L5184:
	mov	#0,r1
.L5458:
	mov.l	r1,@(16,r11)
	mov	#-16,r0
	mov.l	.L5306,r1
	and	r8,r0
	mov	#4,r8
	mov.l	r1,@(0,r9)
	add	#-2,r1
	or	r0,r8
	mov.l	r1,@(4,r9)
	mov.w	.L5307,r0
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-4,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L5416
	mov.l	r1,@(52,r10)
.L5177:
	mov.l	.L5321,r0
	mov	r12,r4
	jsr	@r0
	add	#22,r4
	mov.l	@(16,r11),r1
	tst	r0,r0
	mov.w	.L5309,r2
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
	mov.l	.L5310,r1
	add	r8,r8
	mov	r8,r0
	or	r3,r0
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov	r0,r8
	mov.l	r1,@(4,r9)
	shll2	r2
	mov.w	.L5311,r0
	or	r2,r8
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-12,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L5416
	mov.l	r1,@(52,r10)
.L5190:
	mov.l	.L5312,r1
	mov.w	.L5313,r0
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
	bf.s	.L5416
	mov.l	r1,@(52,r10)
.L5188:
	mov.l	.L5314,r1
	mov.w	.L5315,r0
	mov.l	r1,@(0,r9)
	add	#-2,r1
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-4,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L5416
	mov.l	r1,@(52,r10)
.L5189:
	mov.l	@(32,r11),r1
.L5460:
	mov.w	@(2,r11),r0
	mov.l	.L5316,r4
	add	r1,r0
	mov.l	.L5317,r1
	and	r0,r4
	cmp/hi	r1,r4
	bt	.L5417
	tst	#1,r0
	bt	.L5427
.L5417:
	bra	.L5477
	mov.l	@(52,r10),r1
.L5427:
	mov.l	.L5318,r0
	jsr	@r0
	nop
	mov.l	.L5319,r1
	mov.l	r0,@(32,r11)
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L5320,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-18,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bt.s	.L5186
	mov.l	r1,@(52,r10)
.L5416:
	bra	.L5173
	mov	#1,r0
.L5186:
	mov.l	.L5321,r0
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
	mov.l	.L5324,r1
	add	r8,r8
	mov	r8,r0
	or	r3,r0
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov	r0,r8
	mov.l	r1,@(4,r9)
	shll2	r2
	mov.w	.L5323,r0
	or	r2,r8
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-12,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L5419
	mov.l	r1,@(52,r10)
.L5193:
	mov	r8,r0
.L5463:
	tst	#4,r0
	extu.w	r8,r6
	mov.l	.L5324,r3
	mov.w	.L5325,r2
	bt.s	.L5426
	mov.l	@(52,r10),r1
	bra	.L5271
	nop
.L5426:
	mov.l	.L5326,r7
	mov	r2,r0
	add	#-8,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bf.s	.L5419
	mov.l	r1,@(52,r10)
.L5191:
	mov.l	@r11,r3
.L5461:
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
	mov.l	.L5327,r1
	shll2	r8
	or	r0,r8
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L5328,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-8,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bra	.L5305
	mov.l	r1,@(52,r10)
	.align 1
.L5307:
	.short	30720
.L5309:
	.short	-256
.L5311:
	.short	6189
.L5313:
	.short	16890
.L5315:
	.short	20081
.L5320:
	.short	8304
.L5323:
	.short	18989
.L5325:
	.short	26384
.L5328:
	.short	3072
.L5329:
	.align 2
.L5306:
	.long	430086
.L5321:
	.long	_fr1.lto_priv.158
.L5310:
	.long	430090
.L5312:
	.long	430160
.L5314:
	.long	430096
.L5316:
	.long	16777215
.L5317:
	.long	1048572
.L5318:
	.long	_fr4.lto_priv.160
.L5319:
	.long	430100
.L5324:
	.long	430104
.L5326:
	.long	430106
.L5327:
	.long	430110
.L5305:
	bf	.L5419
.L5192:
	mov	r8,r0
.L5462:
	tst	#4,r0
	extu.w	r8,r6
	mov.l	.L5330,r3
	mov.w	.L5331,r2
	bt.s	.L5222
	mov.l	@(52,r10),r1
	mov.l	.L5332,r7
	mov	r2,r0
	add	#-10,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bf.s	.L5446
	mov.l	r1,@(52,r10)
	bra	.L5459
	mov.l	@(28,r11),r13
.L5446:
.L5419:
	bra	.L5173
	mov	#1,r0
.L5222:
	mov.l	.L5333,r7
	mov	r2,r0
	add	#-8,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bf.s	.L5419
	mov.l	r1,@(52,r10)
.L5175:
	mov.l	@(16,r11),r3
.L5454:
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
	mov.w	.L5334,r1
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
	mov.l	.L5337,r1
	shll2	r7
	mov.w	.L5336,r0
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
	bf.s	.L5419
	mov.l	r1,@(52,r10)
.L5198:
	mov	r8,r0
.L5465:
	tst	#4,r0
	extu.w	r8,r6
	mov.l	.L5337,r3
	mov.w	.L5338,r2
	bf.s	.L5224
	mov.l	@(52,r10),r1
.L5271:
	mov.l	.L5339,r7
	mov	r2,r0
	add	#-10,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bt.s	.L5196
	mov.l	r1,@(52,r10)
.L5422:
	bra	.L5173
	mov	#1,r0
	.align 1
.L5331:
	.short	26586
.L5334:
	.short	-32768
.L5336:
	.short	3140
.L5338:
	.short	26116
.L5340:
	.align 2
.L5330:
	.long	430110
.L5332:
	.long	430074
.L5333:
	.long	430112
.L5337:
	.long	430116
.L5339:
	.long	430122
.L5224:
	mov.l	.L5341,r7
	mov	r2,r0
	add	#-8,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bf.s	.L5422
	mov.l	r1,@(52,r10)
.L5199:
	mov.l	@(16,r11),r6
.L5466:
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
	bf.s	.L5227
	mov	#0,r0
	mov	#17,r0
.L5227:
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
	mov.l	.L5342,r1
	or	r0,r8
	mov.w	.L5343,r0
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-8,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L5422
	mov.l	r1,@(52,r10)
.L5196:
	mov.l	@r11,r3
.L5464:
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
	mov.l	.L5346,r1
	shll2	r8
	or	r0,r8
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L5345,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-8,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L5423
	mov.l	r1,@(52,r10)
.L5202:
	mov	r8,r0
.L5469:
	tst	#4,r0
	extu.w	r8,r6
	mov.l	.L5346,r3
	mov.w	.L5347,r2
	bf.s	.L5229
	mov.l	@(52,r10),r1
	mov.l	.L5348,r7
	mov	r2,r0
	add	#-10,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bf.s	.L5429
	mov.l	r1,@(52,r10)
	bra	.L5476
	mov.l	@(32,r11),r1
.L5429:
.L5423:
	bra	.L5173
	mov	#1,r0
	.align 1
.L5343:
	.short	1604
.L5345:
	.short	3072
.L5347:
	.short	26130
.L5349:
	.align 2
.L5341:
	.long	430118
.L5342:
	.long	430122
.L5346:
	.long	430126
.L5348:
	.long	430146
.L5229:
	mov.l	.L5351,r7
	mov	r2,r0
	add	#-8,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bf.s	.L5423
	mov.l	r1,@(52,r10)
.L5200:
	mov.l	@(16,r11),r2
.L5467:
	mov	r8,r3
	mov.w	.L5368,r7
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
	mov.l	.L5353,r1
	or	r3,r8
	mov.w	.L5354,r0
	mov.l	r1,@(0,r9)
	add	#-2,r1
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-12,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L5423
	mov.l	r1,@(52,r10)
.L5201:
	mov	#0,r1
.L5468:
	mov.l	r1,@(8,r11)
	mov	#-16,r0
	mov.l	.L5355,r1
	and	r8,r0
	mov	#4,r8
	mov.l	r1,@(0,r9)
	add	#-2,r1
	or	r0,r8
	mov.l	r1,@(4,r9)
	mov.w	.L5356,r0
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-4,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L5423
	mov.l	r1,@(52,r10)
.L5194:
	mov.w	.L5357,r4
	mov.l	.L5358,r0
	jsr	@r0
	add	r14,r4
	mov.l	@(8,r11),r1
	tst	r0,r0
	mov.w	.L5362,r2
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
	mov.l	.L5360,r1
	add	r8,r8
	mov	r8,r0
	or	r3,r0
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov	r0,r8
	mov.l	r1,@(4,r9)
	shll2	r2
	mov.w	.L5361,r0
	or	r2,r8
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-12,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L5425
	mov.l	r1,@(52,r10)
.L5207:
	mov.l	@(8,r11),r1
.L5473:
	mov	r8,r6
	mov.w	.L5362,r2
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
	mov.l	.L5363,r1
	mov.w	.L5364,r0
	mov.l	r1,@(0,r9)
	add	#-2,r1
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-4,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L5425
	mov.l	r1,@(52,r10)
.L5205:
	mov.l	@(8,r11),r2
.L5471:
	mov	#-16,r0
	mov.w	.L5365,r1
	and	r0,r8
	mov	r2,r0
	and	r2,r1
	mov.l	r1,@(8,r11)
	tst	#7,r0
	mov.l	.L5366,r1
	movt	r0
	shll2	r0
	mov.l	r1,@(0,r9)
	add	#-4,r1
	or	r0,r8
	mov.l	r1,@(4,r9)
	mov.w	.L5367,r0
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-8,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L5425
	mov.l	r1,@(52,r10)
.L5206:
	mov.l	@(8,r11),r2
.L5472:
	mov	r8,r3
	mov.w	.L5368,r7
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
	mov.l	.L5369,r1
	or	r3,r8
	mov.w	.L5370,r0
	mov.l	r1,@(0,r9)
	add	#-2,r1
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-10,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bt.s	.L5203
	mov.l	r1,@(52,r10)
.L5425:
	bra	.L5173
	mov	#1,r0
.L5203:
	mov.l	@(16,r11),r1
.L5470:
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
	bra	.L5350
	xor	r7,r0
	.align 1
.L5368:
	.short	-32768
.L5354:
	.short	-6324
.L5356:
	.short	29696
.L5357:
	.short	7777
.L5362:
	.short	-256
.L5361:
	.short	5166
.L5364:
	.short	21250
.L5365:
	.short	-249
.L5367:
	.short	514
.L5370:
	.short	-6838
.L5371:
	.align 2
.L5351:
	.long	430128
.L5353:
	.long	430130
.L5355:
	.long	430132
.L5358:
	.long	_fr1.lto_priv.158
.L5360:
	.long	430136
.L5363:
	.long	430138
.L5366:
	.long	430142
.L5369:
	.long	430144
.L5350:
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
	bf.s	.L5237
	mov	#0,r0
	mov	#17,r0
.L5237:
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
	mov.l	.L5372,r1
	or	r0,r8
	mov.w	.L5373,r0
	mov.l	r1,@(0,r9)
	add	#-2,r1
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-4,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L5272
	mov.l	r1,@(52,r10)
.L5210:
	mov.l	@(32,r11),r1
.L5476:
	mov.w	@(18,r11),r0
	mov.l	.L5374,r4
	add	r1,r0
	mov.l	.L5375,r1
	and	r0,r4
	cmp/hi	r1,r4
	bt	.L5263
	tst	#1,r0
	bt	.L5238
.L5263:
	mov.l	@(52,r10),r1
.L5477:
	mov	#-1,r0
	cmp/eq	r13,r1
	bra	.L5173
	negc	r0,r0
.L5238:
	mov.l	.L5376,r0
	jsr	@r0
	nop
	mov.l	.L5377,r1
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
	mov.l	.L5380,r1
	mov.w	.L5379,r0
	mov.l	r1,@(0,r9)
	add	#-6,r1
	mov.l	r1,@(4,r9)
	mov.l	@(52,r10),r1
	mov.w	r0,@(10,r9)
	add	#-30,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L5272
	mov.l	r1,@(52,r10)
.L5208:
	mov	r8,r0
.L5474:
	tst	#4,r0
	extu.w	r8,r6
	mov.l	.L5380,r3
	mov.w	.L5381,r2
	bf.s	.L5241
	mov.l	@(52,r10),r1
	mov.l	.L5385,r7
	mov	r2,r0
	mov.w	r0,@(10,r9)
	add	#-10,r1
	mov	r6,r0
	mov.w	r0,@(8,r9)
	mov	#1,r0
	mov.l	r7,@(0,r9)
	mov.l	r3,@(4,r9)
	bra	.L5173
	mov.l	r1,@(52,r10)
.L5241:
	mov.l	.L5383,r7
	mov	r2,r0
	add	#-8,r1
	mov.w	r0,@(10,r9)
	mov	r6,r0
	mov.l	r7,@(0,r9)
	cmp/pl	r1
	mov.l	r3,@(4,r9)
	mov.w	r0,@(8,r9)
	bf.s	.L5272
	mov.l	r1,@(52,r10)
.L5209:
	mov.l	@(28,r11),r11
.L5475:
	mov	r12,r4
	mov.l	.L5384,r1
	extu.b	r11,r13
	mov	r13,r5
	jsr	@r1
	add	#17,r4
	mov.l	.L5385,r2
	tst	r13,r13
	mov	#-16,r3
	mov.l	r2,@(0,r9)
	add	#-4,r2
	mov.l	r2,@(4,r9)
	and	r8,r3
	mov.w	.L5386,r2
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
.L5272:
	mov	#1,r0
.L5244:
.L5173:
.L5456:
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
.L5373:
	.short	-10174
.L5379:
	.short	11120
.L5381:
	.short	26116
.L5386:
	.short	6983
.L5387:
	.align 2
.L5372:
	.long	430146
.L5374:
	.long	16777215
.L5375:
	.long	1048572
.L5376:
	.long	_fr4.lto_priv.160
.L5377:
	.long	_fw4.lto_priv.163
.L5380:
	.long	430152
.L5385:
	.long	430158
.L5383:
	.long	430154
.L5384:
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
	mov.l	.L5552,r1
	mov.l	r14,@-r15
	cmp/hi	r1,r4
	sts.l	pr,@-r15
	bt.s	.L5505
	add	#-16,r15
	mov.l	.L5553,r10
	bra	.L5479
	mov	#24,r13
.L5505:
	mov.l	.L5554,r10
	mov	#32,r13
.L5479:
	mov.l	.L5555,r9
	mov	#0,r6
	mov.l	.L5556,r2
	mov.l	@(52,r9),r11
	mov.l	.L5557,r0
	mov	r11,r1
	mov.w	.L5558,r3
	and	r2,r1
	add	r0,r1
	cmp/hi	r3,r1
	bt.s	.L5605
	mov	r9,r12
	mov.l	@(56,r9),r3
	and	r3,r2
	add	r0,r2
	or	r2,r1
	shlr	r1
	bt	.L5606
	mov.w	.L5559,r1
	cmp/hi	r1,r2
	bf	.L5629
.L5606:
	bra	.L5507
	mov	#0,r6
.L5629:
	add	#64,r9
	mov.w	@(8,r9),r0
	mov	r4,r14
	sub	r10,r14
	extu.w	r0,r8
	mov	r14,r0
	cmp/eq	#16,r0
	bf	.L5628
	bra	.L5481
	nop
.L5628:
	mov	#16,r1
	cmp/hi	r1,r14
	bt.s	.L5482
	cmp/eq	#28,r0
	cmp/eq	#4,r0
	bt.s	.L5483
	mov	#4,r1
	cmp/hi	r1,r14
	bt.s	.L5484
	cmp/eq	#8,r0
	tst	r14,r14
	bt	.L5485
.L5605:
	bra	.L5630
	mov	r6,r0
.L5484:
	bf.s	.L5627
	cmp/eq	#12,r0
	bra	.L5486
	nop
.L5627:
	bf	.L5626
	bra	.L5631
	mov.l	@r12,r7
.L5626:
	bra	.L5630
	mov	r6,r0
.L5482:
	bf.s	.L5625
	mov	#28,r1
	bra	.L5488
	nop
.L5625:
	cmp/hi	r1,r14
	bt.s	.L5489
	cmp/eq	#32,r0
	cmp/eq	#20,r0
	bf.s	.L5624
	cmp/eq	#24,r0
	bra	.L5490
	nop
.L5624:
	bf	.L5623
	bra	.L5632
	mov.l	@r12,r7
.L5623:
	bra	.L5630
	mov	r6,r0
.L5489:
	bf.s	.L5622
	cmp/eq	#40,r0
	bra	.L5492
	nop
.L5622:
	bf	.L5621
	bra	.L5493
	nop
.L5621:
	bra	.L5630
	mov	r6,r0
	.align 1
.L5558:
	.short	16344
.L5559:
	.short	8612
.L5560:
	.align 2
.L5552:
	.long	430803
.L5553:
	.long	430744
.L5554:
	.long	430804
.L5555:
	.long	_cpu
.L5556:
	.long	16777215
.L5557:
	.long	-1654784
.L5485:
	mov.w	.L5562,r4
	mov.l	.L5566,r0
	add	r3,r4
	jsr	@r0
	mov.l	r3,@(12,r15)
	mov	#-16,r2
	mov.w	r0,@(2,r12)
	tst	r0,r0
	and	r8,r2
	bf.s	.L5494
	mov.l	@(12,r15),r3
	mov	#4,r14
.L5494:
	swap.b	r0,r0
	tst	#128,r0
	mov	#-1,r1
	negc	r1,r8
	shll2	r8
	add	r8,r8
	mov	r8,r0
	or	r2,r0
	mov.l	.L5580,r2
	mov	r10,r1
	add	#4,r1
	mov	r0,r8
	mov.l	r1,@(0,r9)
	or	r14,r8
	mov.w	.L5565,r0
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r9)
	add	#-12,r1
	mov	r8,r0
	mov.l	r10,@(4,r9)
	cmp/pl	r1
	mov.w	r0,@(8,r9)
	bf.s	.L5615
	mov.l	r1,@(52,r2)
.L5483:
	mov.l	.L5566,r0
	mov	r11,r1
	mov.l	@r12,r14
	add	#4,r1
	mov	r1,r4
	mov.l	r3,@(12,r15)
	extu.w	r14,r14
	jsr	@r0
	mov.l	r1,@(8,r15)
	mov	r0,r7
	mov.l	.L5567,r1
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
	mov.w	.L5568,r1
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
	mov.l	.L5580,r2
	mov	r10,r1
	add	#8,r1
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L5570,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r9)
	add	#-16,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	mov.l	r1,@(52,r2)
	bf.s	.L5615
	mov.l	@(12,r15),r3
.L5486:
	mov.w	.L5571,r4
	mov.l	.L5579,r0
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
	mov.l	.L5580,r2
	add	#12,r1
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L5574,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r9)
	add	#-16,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bt.s	.L5487
	mov.l	r1,@(52,r2)
.L5615:
	bra	.L5478
	mov	#1,r6
.L5487:
	mov.l	@r12,r7
.L5631:
	mov	r11,r1
	mov.l	.L5579,r0
	add	#4,r1
	mov	r1,r4
	mov.l	r1,@(8,r15)
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov.l	@(4,r15),r7
	mov	r0,r14
	mov.l	.L5576,r1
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
	mov.l	.L5580,r2
	mov	r10,r1
	add	#16,r1
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L5578,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r9)
	add	#-24,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L5617
	mov.l	r1,@(52,r2)
.L5481:
	mov.l	.L5579,r0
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
	mov.l	.L5580,r2
	add	#20,r1
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L5581,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r9)
	add	#-16,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	bra	.L5561
	cmp/pl	r1
	.align 1
.L5562:
	.short	7722
.L5565:
	.short	12334
.L5568:
	.short	-32768
.L5570:
	.short	-28307
.L5571:
	.short	7768
.L5574:
	.short	8238
.L5578:
	.short	-28243
.L5581:
	.short	8237
.L5582:
	.align 2
.L5566:
	.long	_fr2.lto_priv.159
.L5580:
	.long	_cpu+188
.L5567:
	.long	_fw2.lto_priv.162
.L5579:
	.long	_fr4.lto_priv.160
.L5576:
	.long	_fw4.lto_priv.163
.L5561:
	bf.s	.L5617
	mov.l	r1,@(52,r2)
.L5490:
	mov.l	.L5599,r0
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
	mov.l	.L5603,r2
	add	#24,r1
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L5585,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r9)
	add	#-16,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bt.s	.L5491
	mov.l	r1,@(52,r2)
.L5617:
	bra	.L5478
	mov	#1,r6
.L5491:
	mov.l	@r12,r7
.L5632:
	mov	r11,r1
	mov.l	.L5599,r0
	add	#4,r1
	mov	r1,r4
	mov.l	r1,@(8,r15)
	jsr	@r0
	mov.l	r7,@(4,r15)
	mov.l	@(4,r15),r7
	mov	r0,r13
	mov.l	.L5601,r1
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
	mov.l	.L5603,r2
	mov	r10,r1
	add	#28,r1
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L5589,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r9)
	add	#-24,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bt.s	.L5488
	mov.l	r1,@(52,r2)
	bra	.L5478
	mov	#1,r6
.L5488:
	mov.l	.L5599,r0
	mov	r11,r1
	add	#8,r1
	mov.l	@(4,r12),r14
	mov	r1,r4
	jsr	@r0
	mov.l	r1,@(8,r15)
	mov.l	.L5601,r1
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
	mov.l	.L5603,r2
	mov	r10,r1
	add	#32,r1
	mov.l	r1,@(0,r9)
	add	#-4,r1
	mov.w	.L5593,r0
	mov.l	r1,@(4,r9)
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r9)
	add	#-24,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L5551
	mov.l	r1,@(52,r2)
.L5492:
	mov.l	.L5599,r0
	mov	r11,r14
	add	#4,r14
	jsr	@r0
	mov	r14,r4
	mov.l	.L5595,r12
	mov	r0,r5
	mov.l	.L5601,r1
	mov	r0,r13
	and	r12,r5
	jsr	@r1
	mov	r14,r4
	mov	#-16,r1
	and	r1,r8
	tst	r12,r13
	mov.l	.L5603,r2
	mov	r10,r1
	movt	r0
	add	#40,r1
	shll2	r0
	mov.l	r1,@(0,r9)
	add	#-8,r1
	or	r0,r8
	mov.l	r1,@(4,r9)
	mov.w	.L5602,r0
	mov.l	@(52,r2),r1
	mov.w	r0,@(10,r9)
	add	#-32,r1
	mov	r8,r0
	mov.w	r0,@(8,r9)
	cmp/pl	r1
	bf.s	.L5551
	mov.l	r1,@(52,r2)
.L5493:
	mov.l	.L5599,r0
	add	#8,r11
	jsr	@r0
	mov	r11,r4
	mov.l	.L5600,r12
	mov	r0,r5
	mov.l	.L5601,r1
	mov	r0,r13
	and	r12,r5
	jsr	@r1
	mov	r11,r4
	mov	r10,r1
	add	#48,r1
	mov.l	r1,@(0,r9)
	tst	r12,r13
	mov.w	.L5602,r1
	mov	#-16,r0
	movt	r2
	and	r0,r8
	shll2	r2
	mov	r1,r0
	mov.w	r0,@(10,r9)
	mov	r2,r0
	mov.l	.L5603,r2
	add	#40,r10
	or	r8,r0
	mov.l	@(52,r2),r1
	mov.l	r10,@(4,r9)
	add	#-32,r1
	mov.w	r0,@(8,r9)
	mov.l	r1,@(52,r2)
.L5551:
	mov	#1,r6
.L5507:
.L5478:
	mov	r6,r0
.L5630:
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
.L5585:
	.short	8749
.L5589:
	.short	-28243
.L5593:
	.short	-27731
.L5602:
	.short	685
.L5604:
	.align 2
.L5599:
	.long	_fr4.lto_priv.160
.L5603:
	.long	_cpu+188
.L5601:
	.long	_fw4.lto_priv.163
.L5595:
	.long	67108863
.L5600:
	.long	33554431
	.size	_er17_actor_motion.lto_priv.312, .-_er17_actor_motion.lto_priv.312
	.hidden	_er_scale_trusted_executor.lto_priv.338
	.global	_er_scale_trusted_executor.lto_priv.338
	.section	.bss.er_scale_trusted_executor.lto_priv.338,"aw",@nobits
	.align 2
	.type	_er_scale_trusted_executor.lto_priv.338, @object
	.size	_er_scale_trusted_executor.lto_priv.338, 4
_er_scale_trusted_executor.lto_priv.338:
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
	.hidden	_fw1.lto_priv.161
	.hidden	_er_legacy_masks.lto_priv.314
	.hidden	_er_legacy_buckets_exact.lto_priv.313
	.hidden	_er13_overlay_context.lto_priv.177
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
