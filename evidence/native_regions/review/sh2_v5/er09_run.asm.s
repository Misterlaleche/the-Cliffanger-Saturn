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