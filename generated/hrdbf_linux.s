	.text
	.p2align 4
	.type	hrdbf_local_dset, @function
hrdbf_local_dset:
.Lhrdbf_entry_hrdbf_local_dset:
	leaq	32800(%rdi), %rax
	addq	$32959, %rdi
	jmp	.Lhrdbf_2
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rsi
	cmpq	%rdi, %rax
	jnb	.Lhrdbf_3
.Lhrdbf_2:
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jne	.Lhrdbf_4
.Lhrdbf_3:
	movb	$0, (%rax)
	ret
	.size	hrdbf_local_dset, .-hrdbf_local_dset
	.p2align 4
	.type	hrdbf_local_dcat, @function
hrdbf_local_dcat:
.Lhrdbf_entry_hrdbf_local_dcat:
	leaq	32800(%rdi), %rax
	addq	$32959, %rdi
	jmp	.Lhrdbf_7
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9:
	addq	$1, %rax
	cmpq	%rax, %rdi
	jbe	.Lhrdbf_8
.Lhrdbf_7:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_9
	jmp	.Lhrdbf_13
	.p2align 4,,10
	.p2align 3
.Lhrdbf_11:
	movb	%dl, (%rax)
	addq	$1, %rsi
	addq	$1, %rax
.Lhrdbf_13:
	cmpq	%rax, %rdi
	jbe	.Lhrdbf_8
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jne	.Lhrdbf_11
.Lhrdbf_8:
	movb	$0, (%rax)
	ret
	.size	hrdbf_local_dcat, .-hrdbf_local_dcat
	.p2align 4
	.type	hrv_to_double, @function
hrv_to_double:
.Lhrdbf_entry_hrv_to_double:
	movl	%edi, %eax
	movq	%rsi, %r9
	andl	$255, %eax
	je	.Lhrdbf_24
	cmpl	$9, %eax
	je	.Lhrdbf_24
	cmpl	$12, %eax
	je	.Lhrdbf_29
	movl	$1, %r8d
	cmpl	$5, %eax
	je	.Lhrdbf_30
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_24:
	pxor	%xmm0, %xmm0
	xorl	%r8d, %r8d
	cvtsi2sdq	%rsi, %xmm0
	movl	%r8d, %eax
	movsd	%xmm0, (%rdx)
	movl	$0, (%rcx)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_30:
	testq	%rdi, %rdi
	js	.Lhrdbf_31
	shrq	$8, %rdi
	movl	$2, %eax
	testl	%edi, %edi
	cmove	%eax, %edi
.Lhrdbf_22:
	xorl	%r8d, %r8d
	movq	%r9, (%rdx)
	movl	%r8d, %eax
	movl	%edi, (%rcx)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_29:
	movl	%edi, %eax
	pxor	%xmm0, %xmm0
	andl	$65280, %edi
	movzbl	%ah, %eax
	cvtsi2sdq	%rsi, %xmm0
	movl	%eax, %r8d
	je	.Lhrdbf_19
	movsd	.Lhrdbf_C0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_20:
	divsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%r8d, %eax
	jne	.Lhrdbf_20
.Lhrdbf_19:
	movsd	%xmm0, (%rdx)
	movl	%r8d, (%rcx)
	xorl	%r8d, %r8d
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_31:
	movq	(%rsi), %r9
	movzwl	8(%rsi), %edi
	jmp	.Lhrdbf_22
	.size	hrv_to_double, .-hrv_to_double
	.p2align 4
	.type	hrdbf_local_bn_shl, @function
hrdbf_local_bn_shl:
.Lhrdbf_entry_hrdbf_local_bn_shl:
	pushq	%r12
	movl	%esi, %r10d
	pushq	%rbp
	shrl	$5, %r10d
	pushq	%rbx
	movl	288(%rdi), %r12d
	leal	(%r12,%r10), %r8d
	cmpl	$71, %r8d
	ja	.Lhrdbf_32
	movl	%esi, %ebp
	movq	%rdi, %rdx
	movl	%esi, %r9d
	andl	$31, %ebp
	je	.Lhrdbf_35
	testl	%r12d, %r12d
	je	.Lhrdbf_36
	movl	$32, %r11d
	leal	-1(%r12), %ecx
	movq	%rdi, %rax
	xorl	%r8d, %r8d
	subl	%ebp, %r11d
	leaq	4(%rdi,%rcx,4), %rbx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_37:
	movl	(%rax), %edi
	movl	%ebp, %ecx
	addq	$4, %rax
	movl	%edi, %esi
	sall	%cl, %esi
	movl	%r11d, %ecx
	orl	%r8d, %esi
	shrl	%cl, %edi
	movl	%esi, -4(%rax)
	movl	%edi, %r8d
	cmpq	%rbx, %rax
	jne	.Lhrdbf_37
	testl	%edi, %edi
	je	.Lhrdbf_41
	leal	1(%r12), %eax
	movl	%eax, 288(%rdx)
	movl	%edi, (%rdx,%r12,4)
.Lhrdbf_41:
	cmpl	$31, %r9d
	jbe	.Lhrdbf_32
	movl	288(%rdx), %r8d
	leal	-1(%r8), %ecx
	addl	%r10d, %r8d
	jmp	.Lhrdbf_46
	.p2align 4,,10
	.p2align 3
.Lhrdbf_35:
	cmpl	$31, %esi
	jbe	.Lhrdbf_32
	leal	-1(%r12), %ecx
	testl	%r12d, %r12d
	je	.Lhrdbf_39
.Lhrdbf_46:
	movl	%ecx, %eax
	addl	%r10d, %ecx
	leaq	(%rdx,%rax,4), %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_42:
	movl	(%rax), %edi
	movl	%ecx, %esi
	subl	$1, %ecx
	movl	%edi, (%rdx,%rsi,4)
	movq	%rax, %rsi
	subq	$4, %rax
	cmpq	%rdx, %rsi
	jne	.Lhrdbf_42
.Lhrdbf_39:
	testl	%r10d, %r10d
	je	.Lhrdbf_45
	leal	-1(%r10), %ecx
	movq	%rdx, %rax
	leaq	4(%rdx,%rcx,4), %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_44:
	movl	$0, (%rax)
	addq	$4, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_44
.Lhrdbf_45:
	movl	%r8d, 288(%rdx)
.Lhrdbf_32:
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_36:
	cmpl	$31, %esi
	jbe	.Lhrdbf_32
	movl	%r10d, %r8d
	jmp	.Lhrdbf_39
	.size	hrdbf_local_bn_shl, .-hrdbf_local_bn_shl
	.p2align 4
	.type	hrdbf_local_bn_divmod_1e9, @function
hrdbf_local_bn_divmod_1e9:
.Lhrdbf_entry_hrdbf_local_bn_divmod_1e9:
	pushq	%rbx
	movl	288(%rdi), %ebx
	testl	%ebx, %ebx
	je	.Lhrdbf_65
	movabs	$19342813113834067, %r11
	movq	%rdi, %r9
	leal	-1(%rbx), %edi
	movl	%edi, %eax
	leaq	(%r9,%rax,4), %r8
	xorl	%eax, %eax
	movq	%r8, %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_62:
	movl	(%rcx), %esi
	salq	$32, %rax
	movq	%rcx, %r10
	subq	$4, %rcx
	orq	%rax, %rsi
	movq	%rsi, %rdx
	shrq	$9, %rdx
	movq	%rdx, %rax
	mulq	%r11
	movq	%rsi, %rax
	shrq	$11, %rdx
	movl	%edx, 4(%rcx)
	imulq	$1000000000, %rdx, %rdx
	subq	%rdx, %rax
	cmpq	%r9, %r10
	jne	.Lhrdbf_62
	cmpl	$1, %ebx
	jne	.Lhrdbf_63
	jmp	.Lhrdbf_60
	.p2align 4,,10
	.p2align 3
.Lhrdbf_64:
	movl	%edi, 288(%r9)
	subq	$4, %r8
	subl	$1, %edi
	je	.Lhrdbf_60
.Lhrdbf_63:
	movl	(%r8), %edx
	testl	%edx, %edx
	je	.Lhrdbf_64
.Lhrdbf_60:
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_65:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.size	hrdbf_local_bn_divmod_1e9, .-hrdbf_local_bn_divmod_1e9
	.p2align 4
	.type	hrdbf_local_fset, @function
hrdbf_local_fset:
.Lhrdbf_entry_hrdbf_local_fset:
	leaq	33025(%rdi), %rax
	addq	$33184, %rdi
	jmp	.Lhrdbf_73
	.p2align 4,,10
	.p2align 3
.Lhrdbf_75:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rsi
	cmpq	%rdi, %rax
	jnb	.Lhrdbf_74
.Lhrdbf_73:
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jne	.Lhrdbf_75
.Lhrdbf_74:
	movb	$0, (%rax)
	ret
	.size	hrdbf_local_fset, .-hrdbf_local_fset
	.p2align 4
	.type	hrdbf_local_fcat, @function
hrdbf_local_fcat:
.Lhrdbf_entry_hrdbf_local_fcat:
	leaq	33025(%rdi), %rax
	addq	$33184, %rdi
	jmp	.Lhrdbf_77
	.p2align 4,,10
	.p2align 3
.Lhrdbf_79:
	addq	$1, %rax
	cmpq	%rax, %rdi
	jbe	.Lhrdbf_78
.Lhrdbf_77:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_79
	jmp	.Lhrdbf_83
	.p2align 4,,10
	.p2align 3
.Lhrdbf_81:
	movb	%dl, (%rax)
	addq	$1, %rsi
	addq	$1, %rax
.Lhrdbf_83:
	cmpq	%rax, %rdi
	jbe	.Lhrdbf_78
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jne	.Lhrdbf_81
.Lhrdbf_78:
	movb	$0, (%rax)
	ret
	.size	hrdbf_local_fcat, .-hrdbf_local_fcat
	.p2align 4
	.type	hrdbf_local_nxputslot, @function
hrdbf_local_nxputslot:
.Lhrdbf_entry_hrdbf_local_nxputslot:
	imulq	%rsi, %rcx
	movq	%rdx, %r11
	movq	%rdi, %r10
	pushq	%rbx
	movl	%r8d, %edx
	movl	24(%rsp), %eax
	shrl	$16, %r8d
	movq	16(%rsp), %rdi
	addq	%r11, %rcx
	movw	%cx, 2(%r10,%rsi,2)
	leaq	(%r10,%rcx), %rsi
	movb	%dh, 1(%rsi)
	shrl	$24, %edx
	movb	$0, (%rsi)
	movb	%r8b, 2(%rsi)
	movb	%dl, 3(%rsi)
	movl	%r9d, 4(%r10,%rcx)
	movzwl	%ax, %ecx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_86:
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	.Lhrdbf_85
	movzbl	(%rdi,%rax), %edx
.Lhrdbf_85:
	movb	%dl, 8(%rsi,%rax)
	addq	$1, %rax
	cmpl	%eax, %ecx
	ja	.Lhrdbf_86
	popq	%rbx
	ret
	.size	hrdbf_local_nxputslot, .-hrdbf_local_nxputslot
	.p2align 4
	.type	hrdbf_local_cxleaf_header, @function
hrdbf_local_cxleaf_header:
.Lhrdbf_entry_hrdbf_local_cxleaf_header:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movzwl	2(%rdi), %r13d
	movw	%r13w, (%rdx)
	movzwl	12(%rdi), %ebp
	movw	%bp, 2(%rdx)
	movl	14(%rdi), %r11d
	movl	%r11d, 20(%rdx)
	movzbl	18(%rdi), %ebx
	movl	%ebx, 24(%rdx)
	movzbl	19(%rdi), %r12d
	movl	%r12d, 28(%rdx)
	movzbl	20(%rdi), %ecx
	movl	%ecx, 4(%rdx)
	movzbl	21(%rdi), %r9d
	leal	-1(%rcx), %eax
	cmpl	$31, %eax
	movl	%r9d, 8(%rdx)
	movzbl	22(%rdi), %r14d
	seta	%al
	movl	%r14d, 12(%rdx)
	movzbl	23(%rdi), %r10d
	movl	%r10d, 16(%rdx)
	leal	-1(%r9), %edx
	cmpb	$7, %dl
	seta	%dl
	orl	%edx, %eax
	leal	-1(%r14), %edx
	cmpb	$7, %dl
	seta	%dl
	orb	%al, %dl
	jne	.Lhrdbf_97
	movl	%r10d, %r15d
	subl	$1, %r15d
	cmpb	$5, %r15b
	jbe	.Lhrdbf_99
.Lhrdbf_97:
	movl	$1, %eax
.Lhrdbf_91:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_99:
	movl	%esi, %edi
	movl	%r9d, %esi
	addl	%ecx, %r9d
	movl	$1, %eax
	addl	%r14d, %r9d
	leal	0(,%r10,8), %edx
	cmpl	%edx, %r9d
	jne	.Lhrdbf_91
	movl	$1, %edx
	salq	%cl, %rdx
	subl	$1, %edx
	cmpl	%r11d, %edx
	jne	.Lhrdbf_91
	movl	%eax, %edx
	movl	%esi, %ecx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%edx, %ebx
	jne	.Lhrdbf_91
	movl	%r14d, %ecx
	sall	%cl, %eax
	subl	$1, %eax
	cmpl	%r12d, %eax
	setne	%al
	cmpl	%edi, %ebx
	setb	%dl
	orb	%dl, %al
	jne	.Lhrdbf_97
	cmpl	%edi, %r12d
	jb	.Lhrdbf_97
	xorl	%edx, %edx
	movl	$488, %eax
	divl	%r10d
	cmpl	%eax, %r13d
	seta	%al
	cmpw	$488, %bp
	seta	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	jmp	.Lhrdbf_91
	.size	hrdbf_local_cxleaf_header, .-hrdbf_local_cxleaf_header
	.p2align 4
	.type	hrdbf_local_cxkey, @function
hrdbf_local_cxkey:
.Lhrdbf_entry_hrdbf_local_cxkey:
	pushq	%r12
	movq	%rsi, %r10
	movl	%ecx, %r11d
	pushq	%rbp
	pushq	%rbx
	movl	%edx, %ebx
	movl	16(%rsi), %edx
	movl	20(%rsi), %ebp
	testl	%edx, %edx
	je	.Lhrdbf_101
	movl	%ebx, %ecx
	xorl	%esi, %esi
	imull	%edx, %ecx
	leal	24(%rcx), %eax
	leal	24(%rcx,%rdx), %r12d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_102:
	movl	%eax, %edx
	addl	$1, %eax
	movzbl	(%rdi,%rdx), %edx
	salq	%cl, %rdx
	addl	$8, %ecx
	orq	%rdx, %rsi
	cmpl	%r12d, %eax
	jne	.Lhrdbf_102
	movq	32(%rsp), %rax
	andl	%esi, %ebp
	movq	%rsi, %rdx
	movl	%ebp, (%rax)
	movl	4(%r10), %ecx
	movl	8(%r10), %ebp
	movl	28(%r10), %eax
	shrq	%cl, %rdx
	andl	24(%r10), %edx
	testl	%ebx, %ebx
	jne	.Lhrdbf_103
	testl	%edx, %edx
	je	.Lhrdbf_103
.Lhrdbf_105:
	popq	%rbx
	movl	$1, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_103:
	addl	%ebp, %ecx
	shrq	%cl, %rsi
	andl	%esi, %eax
	movl	%eax, %ebx
	leal	(%rdx,%rax), %eax
	cmpl	%eax, %r11d
	jb	.Lhrdbf_105
.Lhrdbf_111:
	movl	%r11d, %esi
	movq	(%r9), %rcx
	subl	%eax, %esi
	movl	%esi, %ebp
	cmpq	%rbp, %rcx
	jb	.Lhrdbf_105
	movzwl	(%r10), %eax
	movl	16(%r10), %r10d
	subq	%rbp, %rcx
	imulq	%r10, %rax
	addq	$24, %rax
	cmpq	%rax, %rcx
	jb	.Lhrdbf_105
	movq	%rcx, (%r9)
	testl	%esi, %esi
	je	.Lhrdbf_106
	xorl	%eax, %eax
	jmp	.Lhrdbf_107
	.p2align 4,,10
	.p2align 3
.Lhrdbf_124:
	movq	(%r9), %rcx
.Lhrdbf_107:
	leaq	(%rdi,%rax), %rsi
	movzbl	(%rsi,%rcx), %esi
	leal	(%rdx,%rax), %ecx
	addq	$1, %rax
	movb	%sil, (%r8,%rcx)
	cmpq	%rax, %rbp
	jne	.Lhrdbf_124
.Lhrdbf_106:
	movl	%r11d, %eax
	subl	%ebx, %eax
	cmpl	%eax, %r11d
	jbe	.Lhrdbf_110
	movl	%eax, %edx
	leal	-1(%rbx), %ecx
	leaq	(%r8,%rdx), %rax
	leaq	1(%r8,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_109:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_109
.Lhrdbf_110:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_101:
	movq	32(%rsp), %rax
	xorl	%ebx, %ebx
	movl	$0, (%rax)
	xorl	%eax, %eax
	jmp	.Lhrdbf_111
	.size	hrdbf_local_cxkey, .-hrdbf_local_cxkey
	.p2align 4
	.type	hrdbf_local_cxvisit, @function
hrdbf_local_cxvisit:
.Lhrdbf_entry_hrdbf_local_cxvisit:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$328, %rsp
	movq	$512, 24(%rsp)
	cmpl	$64, %edx
	je	.Lhrdbf_128
	movl	%esi, %eax
	movq	%rdi, %rbx
	movl	%edx, %esi
	movq	8(%rdi), %rdx
	cmpl	$1023, %eax
	ja	.Lhrdbf_180
.Lhrdbf_128:
	movl	$1, %r12d
.Lhrdbf_125:
	addq	$328, %rsp
	movl	%r12d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_180:
	movl	%eax, %r15d
	andl	$511, %r15d
	jne	.Lhrdbf_128
	movl	%eax, %ebp
	subq	$512, %rdx
	cmpq	%rbp, %rdx
	jb	.Lhrdbf_128
	movl	%eax, %ecx
	movl	$1, %edx
	shrl	$9, %ecx
	andl	$7, %ecx
	sall	%cl, %edx
	movl	%edx, %ecx
	movl	%eax, %edx
	shrl	$12, %edx
	addq	32(%rdi), %rdx
	movzbl	(%rdx), %edi
	testb	%cl, %dil
	jne	.Lhrdbf_128
	orl	%ecx, %edi
	xorl	%ecx, %ecx
	movb	%dil, (%rdx)
	addq	(%rbx), %rbp
	testl	%esi, %esi
	movzwl	0(%rbp), %edx
	sete	%cl
	movzwl	2(%rbp), %r13d
	movl	%edx, %edi
	cmpl	%edx, %ecx
	je	.Lhrdbf_129
	cmpl	$1, %esi
	movl	$2, %ecx
	adcl	$0, %ecx
	cmpl	%edx, %ecx
	jne	.Lhrdbf_128
.Lhrdbf_129:
	movl	%esi, %edx
	movl	4(%rbp), %r8d
	movl	8(%rbp), %r9d
	leaq	(%rbx,%rdx,4), %rdx
	movl	56(%rdx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_181
	cmpl	%r8d, %ecx
	jne	.Lhrdbf_128
	cmpl	%eax, 312(%rdx)
	jne	.Lhrdbf_128
.Lhrdbf_151:
	cmpl	$-1, %r9d
	je	.Lhrdbf_133
	movq	8(%rbx), %rcx
	cmpl	$1023, %r9d
	jbe	.Lhrdbf_128
	testl	$511, %r9d
	jne	.Lhrdbf_128
	movl	%r9d, %r8d
	subq	$512, %rcx
	cmpq	%rcx, %r8
	ja	.Lhrdbf_128
.Lhrdbf_133:
	andl	$2, %edi
	movl	%eax, 56(%rdx)
	movzwl	%r13w, %r14d
	movl	%r9d, 312(%rdx)
	je	.Lhrdbf_134
	movl	52(%rbx), %eax
	testl	%eax, %eax
	js	.Lhrdbf_182
	cmpl	%esi, %eax
	jne	.Lhrdbf_128
.Lhrdbf_136:
	movq	24(%rbx), %rax
	leaq	32(%rsp), %rdx
	movq	%rbp, %rdi
	movzwl	28(%rax), %r15d
	movl	%r15d, %esi
	call .Lhrdbf_entry_hrdbf_local_cxleaf_header
	movl	%eax, %r12d
	testl	%eax, %eax
	jne	.Lhrdbf_125
	testl	%r14d, %r14d
	je	.Lhrdbf_146
	movl	%r15d, %ecx
.Lhrdbf_137:
	leaq	20(%rsp), %rax
	movl	%r12d, %edx
	movq	%rbp, %rdi
	pushq	%rax
	leaq	32(%rsp), %r9
	leaq	72(%rsp), %r8
	leaq	40(%rsp), %rsi
	call .Lhrdbf_entry_hrdbf_local_cxkey
	popq	%rdx
	testl	%eax, %eax
	jne	.Lhrdbf_156
	movl	20(%rsp), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_139
	movq	16(%rbx), %rax
	movl	16(%rax), %eax
	cmpl	%eax, %r8d
	ja	.Lhrdbf_139
	cmpl	48(%rbx), %eax
	jbe	.Lhrdbf_139
	leal	-1(%r8), %esi
	movl	$1, %eax
	movl	%esi, %ecx
	andl	$7, %ecx
	sall	%cl, %eax
	movl	%eax, %ecx
	movl	%esi, %eax
	shrl	$3, %eax
	addq	40(%rbx), %rax
	movzbl	(%rax), %edx
	testb	%cl, %dl
	jne	.Lhrdbf_139
	orl	%ecx, %edx
	movb	%dl, (%rax)
	movq	16(%rbx), %rax
	movq	24(%rbx), %r11
	movzwl	34(%rax), %edi
	movzwl	32(%rax), %edx
	movzwl	28(%r11), %ecx
	movq	(%rax), %r10
	imull	%esi, %edi
	movq	%rcx, %r9
	addl	%edx, %edi
	movzwl	30(%r11), %edx
	salq	$4, %rdx
	movzwl	78(%rdx,%rax), %edx
	addl	%edi, %edx
	movq	%rdx, %rdi
	testq	%rcx, %rcx
	je	.Lhrdbf_140
	xorl	%eax, %eax
	leaq	(%r10,%rdx), %rsi
	jmp	.Lhrdbf_141
.Lhrdbf_184:
	leaq	1(%rax), %rdx
	cmpq	%rdx, %rcx
	je	.Lhrdbf_183
	movq	%rdx, %rax
.Lhrdbf_141:
	movzbl	(%rsi,%rax), %edx
	cmpb	%dl, 64(%rsp,%rax)
	je	.Lhrdbf_184
.Lhrdbf_139:
	movl	$4, %r12d
	jmp	.Lhrdbf_125
	.p2align 4,,10
	.p2align 3
.Lhrdbf_181:
	cmpl	$-1, %r8d
	jne	.Lhrdbf_128
	jmp	.Lhrdbf_151
.Lhrdbf_134:
	testl	%r14d, %r14d
	je	.Lhrdbf_128
	movq	24(%rbx), %rax
	xorl	%edx, %edx
	movzwl	28(%rax), %ecx
	movl	$500, %eax
	leal	8(%rcx), %r8d
	divl	%r8d
	cmpl	%r14d, %eax
	jb	.Lhrdbf_128
	leal	1(%rsi), %r13d
	movl	48(%rbx), %edi
	movl	%r14d, 12(%rsp)
	movzwl	%cx, %edx
	movl	%r13d, %r14d
	movq	%rbp, %r13
	movq	%rbx, %rbp
.Lhrdbf_149:
	leal	8(%rcx), %eax
	movl	%edi, %r12d
	movq	%rbp, %rdi
	imull	%r15d, %eax
	leal	12(%rax), %r9d
	movl	%eax, %ebx
	addq	%r13, %r9
	movl	4(%r9,%rdx), %esi
	movl	%r14d, %edx
	movq	%r9, (%rsp)
	bswap	%esi
	call .Lhrdbf_entry_hrdbf_local_cxvisit
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_177
	movl	48(%rbp), %edi
	cmpl	%r12d, %edi
	je	.Lhrdbf_128
	movq	24(%rbp), %rdx
	movq	(%rsp), %r9
	leal	-1(%rdi), %eax
	movq	16(%rdx), %rcx
	movzwl	28(%rdx), %edx
	leaq	(%rcx,%rax,8), %rcx
	movl	(%r9,%rdx), %eax
	movq	%rdx, %r11
	movl	4(%rcx), %esi
	bswap	%eax
	cmpl	%eax, (%rcx)
	jne	.Lhrdbf_128
	movq	16(%rbp), %rax
	movq	(%rax), %r9
	testq	%rdx, %rdx
	je	.Lhrdbf_147
	movl	%ebx, %ecx
	xorl	%eax, %eax
	addq	%r9, %rsi
	addq	%r13, %rcx
	jmp	.Lhrdbf_148
	.p2align 4,,10
	.p2align 3
.Lhrdbf_185:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_147
.Lhrdbf_148:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, 12(%rax,%rcx)
	je	.Lhrdbf_185
	jmp	.Lhrdbf_128
.Lhrdbf_182:
	movl	%esi, 52(%rbx)
	jmp	.Lhrdbf_136
.Lhrdbf_147:
	addl	$1, %r15d
	cmpl	%r15d, 12(%rsp)
	je	.Lhrdbf_177
	movzwl	%r11w, %ecx
	jmp	.Lhrdbf_149
.Lhrdbf_183:
	movl	48(%rbx), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_154
.Lhrdbf_179:
	movq	16(%r11), %rcx
.Lhrdbf_144:
	movl	%edx, %eax
	addl	$1, %r12d
	addl	$1, %edx
	leaq	(%rcx,%rax,8), %rax
	movl	%r8d, (%rax)
	movl	%edi, 4(%rax)
	movl	%edx, 48(%rbx)
	cmpl	%r12d, %r14d
	je	.Lhrdbf_146
	movzwl	%r9w, %ecx
	jmp	.Lhrdbf_137
.Lhrdbf_177:
	movl	%r10d, %r12d
	jmp	.Lhrdbf_125
.Lhrdbf_140:
	movl	48(%rbx), %edx
	testl	%edx, %edx
	je	.Lhrdbf_179
	movq	16(%r11), %rcx
	leal	-1(%rdx), %eax
	movl	(%rcx,%rax,8), %r11d
.Lhrdbf_152:
	cmpl	%r11d, %r8d
	ja	.Lhrdbf_144
	jmp	.Lhrdbf_128
.Lhrdbf_154:
	movq	16(%r11), %rcx
	leal	-1(%rdx), %esi
	leaq	(%rcx,%rsi,8), %rsi
	movl	4(%rsi), %r15d
	movl	(%rsi), %r11d
	xorl	%esi, %esi
	addq	%r15, %r10
	jmp	.Lhrdbf_145
.Lhrdbf_143:
	leaq	1(%rsi), %r15
	cmpq	%rax, %rsi
	je	.Lhrdbf_152
	movq	%r15, %rsi
.Lhrdbf_145:
	movzbl	64(%rsp,%rsi), %r15d
	cmpb	%r15b, (%r10,%rsi)
	je	.Lhrdbf_143
	jb	.Lhrdbf_144
	jmp	.Lhrdbf_128
.Lhrdbf_156:
	movl	%eax, %r12d
	jmp	.Lhrdbf_125
.Lhrdbf_146:
	movl	48(%rsp), %edx
	movq	24(%rsp), %rax
	xorl	%r12d, %r12d
	imulq	%r13, %rdx
	subq	$24, %rax
	subq	%rdx, %rax
	movzwl	34(%rsp), %edx
	cmpq	%rdx, %rax
	setne	%r12b
	jmp	.Lhrdbf_125
	.size	hrdbf_local_cxvisit, .-hrdbf_local_cxvisit
	.p2align 4
	.type	hrdbf_local_cxheader, @function
hrdbf_local_cxheader:
.Lhrdbf_entry_hrdbf_local_cxheader:
	movzbl	14(%rdi), %ecx
	movl	$2, %eax
	cmpl	%esi, %ecx
	jne	.Lhrdbf_186
	cmpb	$1, 15(%rdi)
	jne	.Lhrdbf_186
	cmpw	$1024, 16(%rdi)
	jne	.Lhrdbf_186
	cmpw	$512, 18(%rdi)
	jne	.Lhrdbf_186
	cmpw	$0, 502(%rdi)
	jne	.Lhrdbf_186
	movl	%edx, %ecx
	movl	$20, %eax
	xorl	$1, %ecx
	andl	$1, %ecx
	jmp	.Lhrdbf_189
	.p2align 4,,10
	.p2align 3
.Lhrdbf_208:
	cmpl	$23, %eax
	ja	.Lhrdbf_196
.Lhrdbf_188:
	addq	$1, %rax
	cmpq	$502, %rax
	je	.Lhrdbf_207
.Lhrdbf_189:
	cmpb	$0, (%rdi,%rax)
	je	.Lhrdbf_188
	testb	%cl, %cl
	je	.Lhrdbf_208
.Lhrdbf_196:
	movl	$2, %eax
.Lhrdbf_186:
	ret
.Lhrdbf_207:
	testl	%edx, %edx
	je	.Lhrdbf_190
	cmpb	$82, 20(%rdi)
	movl	$2, %eax
	jne	.Lhrdbf_186
	cmpb	$67, 21(%rdi)
	jne	.Lhrdbf_186
	cmpb	$72, 22(%rdi)
	jne	.Lhrdbf_186
	cmpb	$66, 23(%rdi)
	jne	.Lhrdbf_186
.Lhrdbf_190:
	cmpw	$1, 506(%rdi)
	movl	$2, %eax
	jne	.Lhrdbf_186
	movzwl	504(%rdi), %esi
	cmpw	%si, 510(%rdi)
	jne	.Lhrdbf_186
	xorl	%eax, %eax
	cmpw	$0, 508(%rdi)
	setne	%al
	addl	%eax, %eax
	ret
	.size	hrdbf_local_cxheader, .-hrdbf_local_cxheader
	.p2align 4
	.type	hrntx_file_close, @function
hrntx_file_close:
.Lhrdbf_entry_hrntx_file_close:
	movq	$0, (%rdi)
	movq	%rdi, %r8
	xorl	%r9d, %r9d
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movl	$0, 32(%rdi)
	movq	40(%rdi), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_210
	movq	56(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	movl	$7, %r9d
	testq	%rax, %rax
	js	.Lhrdbf_210
	movq	$0, 40(%r8)
	xorl	%r9d, %r9d
	movq	$0, 56(%r8)
.Lhrdbf_210:
	movq	48(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_209
	movq	64(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_214
	movq	$0, 48(%r8)
	movq	$0, 64(%r8)
.Lhrdbf_209:
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_214:
	movl	$7, %r9d
	movl	%r9d, %eax
	ret
	.size	hrntx_file_close, .-hrntx_file_close
	.p2align 4
	.type	hrdbf_app_order_sync, @function
hrdbf_app_order_sync:
.Lhrdbf_entry_hrdbf_app_order_sync:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rdx
	addq	$hrdbf_wa_tab, %rdx
	movq	33272(%rdx), %rcx
	movl	33216(%rdx), %esi
	cmpq	%rsi, %rcx
	jnb	.Lhrdbf_220
	movq	33208(%rdx), %rdx
	movl	(%rdx,%rcx,8), %edx
.Lhrdbf_221:
	imulq	$41576, %rax, %rax
	movq	%rdx, hrdbf_wa_tab+24(%rax)
	addq	$hrdbf_wa_tab, %rax
	cmpq	%rsi, %rcx
	setnb	39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_220:
	movl	16(%rdx), %edx
	addq	$1, %rdx
	jmp	.Lhrdbf_221
	.size	hrdbf_app_order_sync, .-hrdbf_app_order_sync
	.p2align 4
	.type	hrdbf_app_pad_ll, @function
hrdbf_app_pad_ll:
.Lhrdbf_entry_hrdbf_app_pad_ll:
	pushq	%rbx
	movl	%esi, %r9d
	movq	%rdi, %r11
	movq	%rdx, %r8
	movq	%rdi, %rsi
	subq	$32, %rsp
	testq	%rdi, %rdi
	js	.Lhrdbf_241
	jne	.Lhrdbf_224
	movb	$48, (%rsp)
	movl	$1, %ecx
	subq	$1, %r9
	je	.Lhrdbf_226
.Lhrdbf_225:
	leaq	(%r8,%rsi), %rax
	leaq	(%rax,%r9), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_230:
	movb	$48, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_230
	addq	%rsi, %r9
.Lhrdbf_226:
	movq	%rsp, %rdi
	leaq	-1(%rsp,%rcx), %rax
	leaq	(%r8,%r9), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_231:
	movzbl	(%rax), %esi
	addq	$1, %rdx
	movb	%sil, -1(%rdx)
	movq	%rax, %rsi
	subq	$1, %rax
	cmpq	%rsi, %rdi
	jne	.Lhrdbf_231
	addq	$32, %rsp
	leaq	(%rcx,%r9), %rax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_241:
	negq	%rsi
.Lhrdbf_224:
	movabs	$-3689348814741910323, %rbx
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_227:
	movq	%rsi, %rax
	movq	%rcx, %r10
	addq	$1, %rcx
	mulq	%rbx
	movq	%rsi, %rax
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rdi
	addq	%rdi, %rdi
	subq	%rdi, %rax
	addl	$48, %eax
	movb	%al, -1(%rsp,%rcx)
	movq	%rsi, %rax
	movq	%rdx, %rsi
	cmpq	$9, %rax
	ja	.Lhrdbf_227
	testq	%r11, %r11
	jns	.Lhrdbf_233
	movb	$45, (%r8)
	addq	$2, %r10
	movl	$1, %esi
.Lhrdbf_228:
	subq	%r10, %r9
	jne	.Lhrdbf_225
	movq	%rsi, %r9
	jmp	.Lhrdbf_226
.Lhrdbf_233:
	movq	%rcx, %r10
	xorl	%esi, %esi
	jmp	.Lhrdbf_228
	.size	hrdbf_app_pad_ll, .-hrdbf_app_pad_ll
	.p2align 4
	.type	hrdbf_app_cursor_replant, @function
hrdbf_app_cursor_replant:
.Lhrdbf_entry_hrdbf_app_cursor_replant:
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$41576, %r8, %rax
	movl	hrdbf_wa_tab+33216(%rax), %ecx
	addq	$hrdbf_wa_tab, %rax
	testl	%ecx, %ecx
	je	.Lhrdbf_246
	movq	33208(%rax), %rsi
	xorl	%eax, %eax
	jmp	.Lhrdbf_245
	.p2align 4,,10
	.p2align 3
.Lhrdbf_248:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbf_244
.Lhrdbf_245:
	movl	(%rsi,%rax,8), %edx
	cmpq	%rdi, %rdx
	jne	.Lhrdbf_248
.Lhrdbf_244:
	imulq	$41576, %r8, %r8
	movq	%rax, hrdbf_wa_tab+33272(%r8)
	ret
.Lhrdbf_246:
	xorl	%eax, %eax
	jmp	.Lhrdbf_244
	.size	hrdbf_app_cursor_replant, .-hrdbf_app_cursor_replant
	.p2align 4
	.type	hrntx_ts_key.part.0, @function
hrntx_ts_key.part.0:
.Lhrdbf_entry_hrntx_ts_key.part.0:
	movl	%edi, %edi
	movq	%rdx, %r8
	movl	%esi, %r9d
	pushq	%r12
	subq	$1721120, %rdi
	pushq	%rbp
	movabs	$4137408090565272301, %rdx
	movabs	$3234497591006606311, %r11
	movq	%rdi, %rax
	pushq	%rbx
	mulq	%rdx
	movq	%rdx, %rsi
	movq	%rdx, %rbx
	shrq	$15, %rsi
	shrq	$15, %rbx
	imulq	$146097, %rsi, %rax
	movq	%rdi, %rsi
	movabs	$-1896998432287073591, %rdi
	subq	%rax, %rsi
	movq	%rsi, %rax
	mulq	%rdi
	movq	%rdx, %rdi
	movq	%rdx, %rcx
	movq	%rsi, %rdx
	shrq	$2, %rdx
	shrq	$15, %rcx
	movq	%rdx, %rax
	addq	%rsi, %rcx
	shrq	$17, %rdi
	mulq	%r11
	shrq	$6, %rdx
	subq	%rdx, %rcx
	movabs	$7429236654343298871, %rdx
	subq	%rdi, %rcx
	movq	%rcx, %rax
	mulq	%rdx
	movq	%rcx, %rax
	shrq	$2, %rcx
	subq	%rdx, %rax
	shrq $1, %rax
	leaq	(%rdx,%rax), %r10
	leaq	(%rbx,%rbx,4), %rax
	movabs	$2070078458244228039, %rdx
	leaq	(%rax,%rax,4), %rdi
	movq	%rcx, %rax
	shrq	$8, %r10
	mulq	%rdx
	movq	%rcx, %rax
	salq	$4, %rdi
	addq	%r10, %rdi
	shrq	$10, %rdx
	addq	%rdx, %rsi
	mulq	%r11
	leaq	(%r10,%r10,8), %rax
	movabs	$-3689348814741910323, %r11
	leaq	(%r10,%rax,8), %rax
	leaq	(%rax,%rax,4), %rax
	shrq	$6, %rdx
	subq	%rdx, %rsi
	movq	%rsi, %rcx
	movabs	$3858142551364089227, %rsi
	subq	%rax, %rcx
	leaq	2(%rcx,%rcx,4), %r10
	addq	$1, %rcx
	movq	%r10, %rax
	mulq	%rsi
	movq	%rdx, %rsi
	shrq	$5, %rsi
	leaq	(%rsi,%rsi,8), %rax
	movq	%rax, %rdx
	salq	$4, %rdx
	leaq	2(%rax,%rdx), %rdx
	movq	%rdx, %rax
	mulq	%r11
	shrq	$2, %rdx
	subq	%rdx, %rcx
	cmpq	$1529, %r10
	ja	.Lhrdbf_250
	addq	$3, %rsi
.Lhrdbf_251:
	movl	%r9d, %edx
	movl	%r9d, %r11d
	movl	$2290649225, %r10d
	movabs	$2951479051793528259, %r12
	imulq	$274877907, %rdx, %rdx
	movq	%rdx, %rax
	shrq	$38, %rdx
	shrq	$38, %rax
	imull	$1000, %eax, %eax
	subl	%eax, %r11d
	movl	%edx, %eax
	imulq	%r10, %rax
	movq	%rax, %rbx
	shrq	$37, %rax
	shrq	$37, %rbx
	imull	$60, %ebx, %r9d
	movl	%edx, %ebx
	subl	%r9d, %ebx
	movl	%eax, %r9d
	imulq	%r10, %r9
	movabs	$2361183241434822607, %r10
	movq	%r9, %rdx
	shrq	$37, %r9
	shrq	$37, %rdx
	imull	$60, %edx, %edx
	subl	%edx, %eax
	movq	%rdi, %rdx
	shrq	$3, %rdx
	movl	%eax, %ebp
	movq	%rdx, %rax
	mulq	%r10
	movl	$3435973837, %r10d
	shrq	$4, %rdx
	movl	%edx, %eax
	imulq	%r10, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %eax
	addl	%eax, %eax
	subl	%eax, %edx
	addl	$48, %edx
	movb	%dl, (%r8)
	movq	%rdi, %rdx
	shrq	$2, %rdx
	movq	%rdx, %rax
	mulq	%r12
	movabs	$-3689348814741910323, %r12
	shrq	$2, %rdx
	movl	%edx, %eax
	imulq	%r10, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %eax
	addl	%eax, %eax
	subl	%eax, %edx
	movq	%rdi, %rax
	addl	$48, %edx
	movb	%dl, 1(%r8)
	mulq	%r12
	shrq	$3, %rdx
	movl	%edx, %eax
	imulq	%r10, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %eax
	addl	%eax, %eax
	subl	%eax, %edx
	movl	%edi, %eax
	imulq	%r10, %rax
	addl	$48, %edx
	movb	%dl, 2(%r8)
	shrq	$35, %rax
	leal	(%rax,%rax,4), %eax
	addl	%eax, %eax
	subl	%eax, %edi
	movq	%rsi, %rax
	mulq	%r12
	addl	$48, %edi
	movb	%dil, 3(%r8)
	shrq	$3, %rdx
	leal	48(%rdx), %eax
	movb	%al, 4(%r8)
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %rsi
	movq	%rcx, %rax
	mulq	%r12
	addl	$48, %esi
	movb	%sil, 5(%r8)
	shrq	$3, %rdx
	leal	48(%rdx), %eax
	movb	%al, 6(%r8)
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %rcx
	movl	%r9d, %eax
	imulq	%r10, %rax
	addl	$48, %ecx
	movb	%cl, 7(%r8)
	shrq	$35, %rax
	leal	48(%rax), %edx
	leal	(%rax,%rax,4), %eax
	addl	%eax, %eax
	movb	%dl, 8(%r8)
	subl	%eax, %r9d
	movl	%ebp, %eax
	imulq	%r10, %rax
	addl	$48, %r9d
	movb	%r9b, 9(%r8)
	shrq	$35, %rax
	leal	48(%rax), %edx
	leal	(%rax,%rax,4), %eax
	addl	%eax, %eax
	movb	%dl, 10(%r8)
	subl	%eax, %ebp
	movl	%ebx, %eax
	imulq	%r10, %rax
	addl	$48, %ebp
	movb	%bpl, 11(%r8)
	shrq	$35, %rax
	leal	48(%rax), %edx
	leal	(%rax,%rax,4), %eax
	addl	%eax, %eax
	movb	%dl, 12(%r8)
	subl	%eax, %ebx
	movl	%r11d, %eax
	imulq	$1374389535, %rax, %rdx
	addl	$48, %ebx
	imulq	%r10, %rax
	movb	%bl, 13(%r8)
	popq	%rbx
	popq	%rbp
	popq	%r12
	shrq	$37, %rdx
	shrq	$35, %rax
	addl	$48, %edx
	movb	%dl, 14(%r8)
	movl	%eax, %edx
	imulq	%r10, %rdx
	shrq	$35, %rdx
	leal	(%rdx,%rdx,4), %ecx
	movl	%eax, %edx
	leal	(%rax,%rax,4), %eax
	addl	%ecx, %ecx
	addl	%eax, %eax
	subl	%ecx, %edx
	subl	%eax, %r11d
	addl	$48, %edx
	addl	$48, %r11d
	movb	%dl, 15(%r8)
	movb	%r11b, 16(%r8)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_250:
	subq	$9, %rsi
	cmpq	$3, %rsi
	adcq	$0, %rdi
	jmp	.Lhrdbf_251
	.size	hrntx_ts_key.part.0, .-hrntx_ts_key.part.0
	.p2align 4
	.type	hrdbf_local_nxvisit, @function
hrdbf_local_nxvisit:
.Lhrdbf_entry_hrdbf_local_nxvisit:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$88, %rsp
	movq	(%rdi), %rax
	movq	(%rax), %r12
	cmpl	$63, %edx
	ja	.Lhrdbf_257
	movl	%esi, %ebx
	testl	%esi, %esi
	je	.Lhrdbf_257
	testl	$1023, %esi
	jne	.Lhrdbf_257
	movq	8(%rax), %rax
	movq	%rdi, %rbp
	movl	%esi, %edi
	subq	$1024, %rax
	cmpq	%rax, %rdi
	ja	.Lhrdbf_257
	movl	%ebx, %ecx
	movl	%ebx, %eax
	movl	%edx, %esi
	movl	$1, %edx
	shrl	$10, %ecx
	shrl	$13, %eax
	addq	16(%rbp), %rax
	andl	$7, %ecx
	sall	%cl, %edx
	movzbl	(%rax), %ecx
	testb	%dl, %cl
	jne	.Lhrdbf_257
	orl	%edx, %ecx
	leaq	(%r12,%rdi), %r14
	movb	%cl, (%rax)
	movzwl	(%r14), %r13d
	movzwl	32(%rbp), %eax
	cmpw	%r13w, %ax
	jb	.Lhrdbf_257
	testw	%r13w, %r13w
	jne	.Lhrdbf_302
	testl	%esi, %esi
	je	.Lhrdbf_302
	.p2align 4,,10
	.p2align 3
.Lhrdbf_257:
	movl	$1, %eax
.Lhrdbf_253:
	addq	$88, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_302:
	leal	4(%rax,%rax), %eax
	xorl	%r11d, %r11d
	leaq	4(%r14), %r15
	movl	%eax, (%rsp)
.Lhrdbf_262:
	movzwl	%r11w, %eax
	movzwl	2(%r14,%rax,2), %r8d
	movq	%r8, %rax
	cmpl	(%rsp), %r8d
	jl	.Lhrdbf_257
	movzwl	34(%rbp), %edx
	addq	%rdx, %rax
	movq	%rdx, %rdi
	cmpq	$1024, %rax
	ja	.Lhrdbf_257
	testw	%r11w, %r11w
	je	.Lhrdbf_259
	leal	-1(%r11), %edx
	leaq	2(%r14), %rax
	movzwl	%dx, %edx
	leal	(%r8,%rdi), %r10d
	leaq	(%r15,%rdx,2), %r9
	.p2align 4,,10
	.p2align 3
.Lhrdbf_261:
	movzwl	(%rax), %edx
	leal	(%rdx,%rdi), %ecx
	cmpl	%ecx, %r8d
	jge	.Lhrdbf_260
	cmpl	%r10d, %edx
	jl	.Lhrdbf_257
.Lhrdbf_260:
	addq	$2, %rax
	cmpq	%r9, %rax
	jne	.Lhrdbf_261
.Lhrdbf_259:
	addl	$1, %r11d
	cmpw	%r11w, %r13w
	jnb	.Lhrdbf_262
	movzwl	2(%r14), %eax
	movl	(%r14,%rax), %r15d
	testl	%r15d, %r15d
	jne	.Lhrdbf_263
	movl	40(%rbp), %eax
	testl	%eax, %eax
	js	.Lhrdbf_336
	cmpl	%esi, %eax
	jne	.Lhrdbf_257
.Lhrdbf_263:
	testl	%r15d, %r15d
	movzwl	%r13w, %eax
	movq	%r14, %r13
	setne	19(%rsp)
	addq	%rax, %rax
	leaq	2(%r14,%rax), %rcx
	addq	%r14, %rax
	movq	%rax, (%rsp)
	leal	1(%rsi), %eax
	movq	%rcx, 8(%rsp)
	movl	%eax, 20(%rsp)
.Lhrdbf_291:
	movzwl	2(%r13), %ecx
	movl	(%r14,%rcx), %esi
	movq	%rcx, %r9
	testl	%esi, %esi
	setne	%al
	cmpb	19(%rsp), %al
	jne	.Lhrdbf_257
	testl	%r15d, %r15d
	jne	.Lhrdbf_265
.Lhrdbf_268:
	cmpq	%r13, (%rsp)
	je	.Lhrdbf_266
	movl	4(%r14,%rcx), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_275
	movq	8(%rbp), %rax
	movl	16(%rax), %eax
	cmpl	%r8d, %eax
	jb	.Lhrdbf_275
	cmpl	36(%rbp), %eax
	jbe	.Lhrdbf_275
	leal	-1(%r8), %edx
	movl	$1, %eax
	movl	%edx, %ecx
	andl	$7, %ecx
	sall	%cl, %eax
	movl	%eax, %ecx
	movl	%edx, %eax
	shrl	$3, %eax
	addq	24(%rbp), %rax
	movzbl	(%rax), %esi
	testb	%cl, %sil
	jne	.Lhrdbf_275
	orl	%ecx, %esi
	movzwl	%r9w, %r9d
	movb	%sil, (%rax)
	movq	0(%rbp), %rsi
	leal	8(%rbx,%r9), %r10d
	movq	8(%rbp), %rax
	movq	%r10, %r9
	movzwl	30(%rsi), %ecx
	movzwl	32(%rax), %edi
	salq	$4, %rcx
	movzwl	78(%rcx,%rax), %ecx
	addq	%rdi, %rcx
	movzwl	34(%rax), %edi
	imulq	%rdi, %rdx
	addq	%rdx, %rcx
	addq	(%rax), %rcx
	movl	44(%rbp), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_337
	movzwl	28(%rsi), %edi
	testq	%rdi, %rdi
	je	.Lhrdbf_280
	xorl	%eax, %eax
	leaq	(%r12,%r10), %rdx
	jmp	.Lhrdbf_281
.Lhrdbf_339:
	addq	$1, %rax
	cmpq	%rax, %rdi
	je	.Lhrdbf_338
.Lhrdbf_281:
	movzbl	(%rcx,%rax), %r11d
	cmpb	%r11b, (%rdx,%rax)
	je	.Lhrdbf_339
.Lhrdbf_275:
	movl	$4, %eax
	jmp	.Lhrdbf_253
.Lhrdbf_265:
	movl	20(%rsp), %edx
	movq	%rbp, %rdi
	movl	%ecx, 32(%rsp)
	movq	%rcx, 24(%rsp)
	call .Lhrdbf_entry_hrdbf_local_nxvisit
	movq	24(%rsp), %rcx
	movl	32(%rsp), %r9d
	testl	%eax, %eax
	je	.Lhrdbf_268
	jmp	.Lhrdbf_253
	.p2align 4,,10
	.p2align 3
.Lhrdbf_337:
	movl	(%rcx), %edi
	movl	4(%rcx), %esi
	movl	%edi, %eax
	orl	%esi, %eax
	je	.Lhrdbf_340
	leaq	48(%rsp), %rcx
	movq	%r10, 40(%rsp)
	movq	%rcx, %rdx
	movl	%r8d, 36(%rsp)
	movl	%r10d, 32(%rsp)
	movq	%rcx, 24(%rsp)
	call .Lhrdbf_entry_hrntx_ts_key.part.0
	movq	40(%rsp), %r10
	movl	36(%rsp), %r8d
	movl	32(%rsp), %r9d
	movq	24(%rsp), %rcx
.Lhrdbf_274:
	xorl	%eax, %eax
	leaq	(%r12,%r10), %rdx
.Lhrdbf_276:
	movzbl	(%rcx,%rax), %esi
	cmpb	%sil, (%rdx,%rax)
	jne	.Lhrdbf_275
	addq	$1, %rax
	cmpq	$17, %rax
	jne	.Lhrdbf_276
	movq	0(%rbp), %rsi
	movl	36(%rbp), %ecx
	movq	16(%rsi), %rax
	testl	%ecx, %ecx
	jne	.Lhrdbf_341
.Lhrdbf_279:
	movq	16(%rsi), %rax
	movl	%ecx, %edx
	addl	$1, %ecx
	addq	$2, %r13
	leaq	(%rax,%rdx,8), %rax
	movl	%r8d, (%rax)
	movl	%r9d, 4(%rax)
	movl	%ecx, 36(%rbp)
	cmpq	%r13, 8(%rsp)
	jne	.Lhrdbf_291
.Lhrdbf_266:
	xorl	%eax, %eax
	jmp	.Lhrdbf_253
.Lhrdbf_336:
	movl	%esi, 40(%rbp)
	jmp	.Lhrdbf_263
.Lhrdbf_338:
	movl	36(%rbp), %ecx
	movq	16(%rsi), %rdi
	testl	%ecx, %ecx
	je	.Lhrdbf_279
	leal	-1(%rcx), %r10d
	leaq	(%rdi,%r10,8), %rdi
	movl	(%rdi), %r10d
	movl	4(%rdi), %r11d
.Lhrdbf_296:
	movq	%rax, 24(%rsp)
	xorl	%edi, %edi
	addq	%r12, %r11
	jmp	.Lhrdbf_286
.Lhrdbf_284:
	addq	$1, %rdi
	cmpq	24(%rsp), %rdi
	jnb	.Lhrdbf_342
.Lhrdbf_286:
	movzbl	(%rdx,%rdi), %eax
	cmpb	%al, (%r11,%rdi)
	je	.Lhrdbf_284
	sbbl	%eax, %eax
	orl	$1, %eax
	cmpl	$0, 48(%rbp)
	jns	.Lhrdbf_293
	xorl	%edx, %edx
	testl	%eax, %eax
	setg	%dl
	movl	%edx, 48(%rbp)
.Lhrdbf_293:
	cmpl	$0, 48(%rbp)
	jle	.Lhrdbf_288
	cmpl	$-1, %eax
	je	.Lhrdbf_257
.Lhrdbf_294:
	testb	$1, %al
	jne	.Lhrdbf_279
	cmpl	%r10d, %r8d
	ja	.Lhrdbf_279
	jmp	.Lhrdbf_257
.Lhrdbf_340:
	leaq	48(%rsp), %rcx
	leaq	65(%rsp), %rdx
	movq	%rcx, %rax
.Lhrdbf_273:
	movb	$48, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_273
	jmp	.Lhrdbf_274
.Lhrdbf_341:
	leal	-1(%rcx), %edi
	leaq	(%rax,%rdi,8), %rdi
	movzwl	28(%rsi), %eax
	movl	(%rdi), %r10d
	movl	4(%rdi), %r11d
	movl	48(%rbp), %edi
	testq	%rax, %rax
	jne	.Lhrdbf_296
.Lhrdbf_283:
	xorl	%eax, %eax
	testl	%edi, %edi
	jg	.Lhrdbf_294
.Lhrdbf_295:
	cmpl	%r10d, %r8d
	ja	.Lhrdbf_279
	testl	%eax, %eax
	jne	.Lhrdbf_279
	jmp	.Lhrdbf_257
.Lhrdbf_342:
	xorl	%eax, %eax
	cmpl	$0, 48(%rbp)
	jg	.Lhrdbf_294
	jmp	.Lhrdbf_295
.Lhrdbf_280:
	movl	36(%rbp), %ecx
	movq	16(%rsi), %rax
	testl	%ecx, %ecx
	je	.Lhrdbf_279
	leal	-1(%rcx), %edx
	movl	48(%rbp), %edi
	movl	(%rax,%rdx,8), %r10d
	jmp	.Lhrdbf_283
.Lhrdbf_288:
	cmpl	$1, %eax
	jne	.Lhrdbf_295
	jmp	.Lhrdbf_257
	.size	hrdbf_local_nxvisit, .-hrdbf_local_nxvisit
	.p2align 4
	.globl	hrntx_open
	.type	hrntx_open, @function
hrntx_open:
.Lhrdbf_entry_hrntx_open:
	endbr64
	pushq	%r15
	movl	$1, %r10d
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movq	%rcx, %rbp
	leaq	-2048(%rdx), %rcx
	pushq	%rbx
	subq	$88, %rsp
	movq	$0, (%rdi)
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movl	$0, 32(%rdi)
	cmpq	$67106816, %rcx
	ja	.Lhrdbf_343
	movq	%rsi, %rax
	testq	%rsi, %rsi
	je	.Lhrdbf_343
	testl	$1023, %edx
	jne	.Lhrdbf_343
	testq	%rbp, %rbp
	je	.Lhrdbf_343
	cmpb	$0, 40(%rbp)
	je	.Lhrdbf_343
	cmpw	$6, (%rsi)
	movl	$2, %r10d
	jne	.Lhrdbf_343
	cmpw	$0, 16(%rsi)
	jne	.Lhrdbf_343
	cmpw	$1, 280(%rsi)
	ja	.Lhrdbf_343
	movq	%rdi, %rbx
	movq	$-2, %rcx
	jmp	.Lhrdbf_346
	.p2align 4,,10
	.p2align 3
.Lhrdbf_345:
	addq	$1, %rcx
	cmpq	$744, %rcx
	je	.Lhrdbf_422
.Lhrdbf_346:
	leaq	-258(%rcx), %rsi
	cmpq	$11, %rsi
	jbe	.Lhrdbf_345
	cmpq	$1, %rcx
	jbe	.Lhrdbf_345
	cmpb	$0, 280(%rax,%rcx)
	je	.Lhrdbf_345
.Lhrdbf_388:
	movl	$2, %r10d
.Lhrdbf_343:
	addq	$88, %rsp
	movl	%r10d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_422:
	movzwl	14(%rax), %r15d
	movl	$1, %r10d
	leal	-1(%r15), %ecx
	cmpw	$254, %cx
	ja	.Lhrdbf_343
	leal	8(%r15), %edi
	movw	%di, 2(%rsp)
	cmpw	%di, 12(%rax)
	jne	.Lhrdbf_343
	movzwl	18(%rax), %esi
	leal	-1(%rsi), %ecx
	movw	%si, 4(%rsp)
	cmpw	$509, %cx
	ja	.Lhrdbf_343
	movl	%esi, %ecx
	shrw $1, %cx
	cmpw	%cx, 20(%rax)
	jne	.Lhrdbf_343
	leal	1(%rsi), %ecx
	movzwl	%di, %edi
	xorl	%r12d, %r12d
	movzwl	%cx, %esi
	addq	%rcx, %rcx
	imulq	%rdi, %rsi
	andl	$131070, %ecx
	leaq	2(%rsi,%rcx), %rcx
	cmpq	$1024, %rcx
	jbe	.Lhrdbf_347
	jmp	.Lhrdbf_343
	.p2align 4,,10
	.p2align 3
.Lhrdbf_348:
	addq	$1, %r12
	cmpq	$256, %r12
	je	.Lhrdbf_388
.Lhrdbf_347:
	cmpb	$0, 22(%rax,%r12)
	jne	.Lhrdbf_348
	testq	%r12, %r12
	je	.Lhrdbf_388
	movzwl	36(%rbp), %edi
	movw	%di, 6(%rsp)
	testq	%rdi, %rdi
	je	.Lhrdbf_388
	movq	%rdx, 8(%rsp)
	movq	%rbp, %r13
	xorl	%r14d, %r14d
	movq	%rdi, %rdx
.Lhrdbf_349:
	xorl	%esi, %esi
	jmp	.Lhrdbf_358
	.p2align 4,,10
	.p2align 3
.Lhrdbf_423:
	leal	-97(%rcx), %r10d
	leal	-32(%rcx), %edi
	cmpb	$26, %r10b
	cmovb	%edi, %ecx
	movzbl	22(%rax,%rsi), %edi
	leal	-97(%rdi), %r11d
	leal	-32(%rdi), %r10d
	cmpb	$26, %r11b
	cmovb	%r10d, %edi
	cmpb	%cl, %dil
	jne	.Lhrdbf_351
	addq	$1, %rsi
	cmpq	%r12, %rsi
	jnb	.Lhrdbf_350
	cmpq	$10, %rsi
	ja	.Lhrdbf_350
.Lhrdbf_358:
	movzbl	64(%r13,%rsi), %ecx
	testb	%cl, %cl
	jne	.Lhrdbf_423
.Lhrdbf_351:
	cmpq	%r12, %rsi
	je	.Lhrdbf_367
.Lhrdbf_355:
	addq	$1, %r14
	addq	$16, %r13
	cmpq	%rdx, %r14
	jne	.Lhrdbf_349
	jmp	.Lhrdbf_388
.Lhrdbf_350:
	cmpq	%r12, %rsi
	jne	.Lhrdbf_355
	cmpq	$11, %rsi
	je	.Lhrdbf_356
.Lhrdbf_367:
	movq	%r14, %rcx
	salq	$4, %rcx
	addq	%rbp, %rcx
	cmpb	$0, 64(%rsi,%rcx)
	jne	.Lhrdbf_355
.Lhrdbf_356:
	movq	8(%rsp), %rdx
	movl	%r14d, %esi
	cmpw	%r14w, 6(%rsp)
	je	.Lhrdbf_388
	movq	%r14, %rcx
	salq	$4, %rcx
	addq	%rbp, %rcx
	movzbl	75(%rcx), %edi
	cmpb	$64, %dil
	je	.Lhrdbf_393
	cmpb	$84, %dil
	je	.Lhrdbf_393
	cmpb	$68, %dil
	je	.Lhrdbf_424
	cmpb	$67, %dil
	jne	.Lhrdbf_388
	movzbl	76(%rcx), %ecx
	cmpw	%cx, %r15w
	jne	.Lhrdbf_388
.Lhrdbf_421:
	xorl	%ecx, %ecx
.Lhrdbf_361:
	movl	%ecx, 60(%rsp)
	movl	16(%rbp), %ecx
	cmpq	%r9, %rcx
	ja	.Lhrdbf_392
	testq	%r8, %r8
	jne	.Lhrdbf_394
	testl	%ecx, %ecx
	jne	.Lhrdbf_392
.Lhrdbf_394:
	movq	%rdx, %rdi
	addq	$7, %rcx
	shrq	$10, %rdi
	shrq	$3, %rcx
	addq	$7, %rdi
	shrq	$3, %rdi
	cmpq	$0, 144(%rsp)
	je	.Lhrdbf_392
	addq	%rdi, %rcx
	cmpq	152(%rsp), %rcx
	ja	.Lhrdbf_392
	movq	144(%rsp), %r9
	addq	%r9, %rcx
.Lhrdbf_364:
	movb	$0, (%r9)
	addq	$1, %r9
	cmpq	%rcx, %r9
	jne	.Lhrdbf_364
	movq	%rdx, 8(%rbx)
	movq	144(%rsp), %rdx
	movq	%rax, (%rbx)
	addq	%rdx, %rdi
	movq	%r8, 16(%rbx)
	movq	%rdi, 40(%rsp)
	movzwl	4(%rsp), %edi
	movw	%r15w, 28(%rbx)
	movw	%di, 48(%rsp)
	movzwl	2(%rsp), %edi
	movw	%si, 30(%rbx)
	movl	4(%rax), %esi
	movw	%di, 50(%rsp)
	movl	$4294967295, %edi
	salq	$32, %rdi
	movq	%rdx, 32(%rsp)
	xorl	%edx, %edx
	movq	%rdi, 52(%rsp)
	leaq	16(%rsp), %rdi
	movq	%rbx, 16(%rsp)
	movq	%rbp, 24(%rsp)
	movl	$-1, 64(%rsp)
	call .Lhrdbf_entry_hrdbf_local_nxvisit
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_365
	movl	52(%rsp), %eax
	cmpl	16(%rbp), %eax
	je	.Lhrdbf_366
	movl	$4, %r10d
.Lhrdbf_365:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.Lhrdbf_343
.Lhrdbf_393:
	cmpw	$17, %r15w
	jne	.Lhrdbf_388
	movl	$1, %ecx
	jmp	.Lhrdbf_361
.Lhrdbf_366:
	movl	%eax, 24(%rbx)
	xorl	%eax, %eax
	cmpl	$0, 64(%rsp)
	setg	%al
	movl	%eax, 32(%rbx)
	jmp	.Lhrdbf_343
.Lhrdbf_392:
	movl	$3, %r10d
	jmp	.Lhrdbf_343
.Lhrdbf_424:
	cmpw	$8, %r15w
	je	.Lhrdbf_421
	jmp	.Lhrdbf_388
	.size	hrntx_open, .-hrntx_open
	.p2align 4
	.type	hrntx_file_flush, @function
hrntx_file_flush:
.Lhrdbf_entry_hrntx_file_flush:
	movl	72(%rdi), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	je	.Lhrdbf_447
	cmpq	$0, 40(%rdi)
	movq	%rdi, %r9
	je	.Lhrdbf_447
	cmpq	$0, 56(%rdi)
	je	.Lhrdbf_447
	pushq	%rbx
	xorl	%r10d, %r10d
	movl	$257, %ebx
	movq	$-100, %rdi
	movl	$524290, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_427:
	movq	%rbx, %rax
	syscall
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.Lhrdbf_427
	testq	%rax, %rax
	js	.Lhrdbf_450
	movq	56(%r9), %rdx
	xorl	%r10d, %r10d
	xorl	%esi, %esi
	movl	$77, %eax
	movq	%r8, %rdi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_429
	movq	56(%r9), %rdx
	movl	$18, %ebx
	testq	%rdx, %rdx
	je	.Lhrdbf_431
	.p2align 4,,10
	.p2align 3
.Lhrdbf_430:
	movq	40(%r9), %rsi
	subq	%r10, %rdx
	movq	%rbx, %rax
	movq	%r8, %rdi
	addq	%r10, %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_432
	testq	%rax, %rax
	jle	.Lhrdbf_451
	addq	%rax, %r10
.Lhrdbf_432:
	movq	56(%r9), %rdx
	cmpq	%r10, %rdx
	ja	.Lhrdbf_430
.Lhrdbf_431:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_450
	movl	$0, 72(%r9)
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_447:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_451:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rdx, %rsi
	syscall
.Lhrdbf_450:
	movl	$7, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_429:
	movl	$3, %eax
	movq	%rsi, %rdx
	syscall
	movl	$7, %eax
	popq	%rbx
	ret
	.size	hrntx_file_flush, .-hrntx_file_flush
	.p2align 4
	.type	hrdbf_file_append.part.0, @function
hrdbf_file_append.part.0:
.Lhrdbf_entry_hrdbf_file_append.part.0:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$24, %rsp
	movzwl	34(%rdi), %r12d
	movl	16(%rdi), %ebp
	movzwl	32(%rdi), %eax
	imulq	%r12, %rbp
	addq	$1, %r12
	addq	%rax, %rbp
	movl	$4, %eax
	leaq	0(%rbp,%r12), %r14
	cmpq	$1073741824, %r14
	ja	.Lhrdbf_452
	movl	$9, %r13d
	movq	%rdi, %rbx
	movq	%rsi, %r15
	xorl	%r9d, %r9d
	movl	$34, %r10d
	xorl	%edi, %edi
	movl	$3, %edx
	movq	%r13, %rax
	movq	$-1, %r8
	movq	%r14, %rsi
	syscall
	leaq	4095(%rax), %rdx
	movq	%rax, %r13
	movl	$8, %eax
	cmpq	$4094, %rdx
	jbe	.Lhrdbf_452
	testq	%r13, %r13
	je	.Lhrdbf_452
	xorl	%edx, %edx
	xorl	%eax, %eax
	cmpq	$0, 32968(%rbx)
	je	.Lhrdbf_457
	.p2align 4,,10
	.p2align 3
.Lhrdbf_454:
	movq	32960(%rbx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, 0(%r13,%rax)
	leal	1(%rdx), %eax
	movq	%rax, %rdx
	cmpq	32968(%rbx), %rax
	jb	.Lhrdbf_454
.Lhrdbf_457:
	leaq	0(%r13,%rbp), %r8
	xorl	%eax, %eax
	cmpw	$0, 34(%rbx)
	movq	%r8, %rdx
	je	.Lhrdbf_456
	.p2align 4,,10
	.p2align 3
.Lhrdbf_455:
	movb	$32, (%r8,%rax)
	movzwl	34(%rbx), %ecx
	addq	$1, %rax
	movq	%rcx, %rdx
	cmpl	%eax, %ecx
	ja	.Lhrdbf_455
	addq	%r8, %rdx
.Lhrdbf_456:
	movb	$26, (%rdx)
	xorl	%edx, %edx
	movq	%rsp, %rsi
	movl	$228, %eax
	movq	%rdx, %rdi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_458
	movabs	$1749024623285053783, %rdx
	movq	(%rsp), %rcx
	movabs	$4137408090565272301, %rsi
	movabs	$-1896998432287073591, %rdi
	movabs	$3234497591006606311, %r11
	movq	%rcx, %rax
	sarq	$63, %rcx
	imulq	%rdx
	sarq	$13, %rdx
	subq	%rcx, %rdx
	leaq	719468(%rdx), %rcx
	movq	%rcx, %rax
	mulq	%rsi
	movq	%rdx, %r10
	movq	%rdx, %rsi
	shrq	$15, %r10
	shrq	$15, %rsi
	imulq	$146097, %r10, %rax
	subq	%rax, %rcx
	movq	%rcx, %rax
	movq	%rcx, %r10
	mulq	%rdi
	movq	%rdx, %rdi
	movq	%rdx, %rcx
	movq	%r10, %rdx
	shrq	$2, %rdx
	shrq	$15, %rcx
	movq	%rdx, %rax
	addq	%r10, %rcx
	shrq	$17, %rdi
	mulq	%r11
	shrq	$6, %rdx
	subq	%rdx, %rcx
	movabs	$7429236654343298871, %rdx
	subq	%rdi, %rcx
	movq	%rcx, %rax
	mulq	%rdx
	movq	%rcx, %rax
	shrq	$2, %rcx
	subq	%rdx, %rax
	shrq $1, %rax
	leaq	(%rdx,%rax), %rdi
	leaq	(%rsi,%rsi,4), %rax
	movabs	$2070078458244228039, %rdx
	leaq	(%rax,%rax,4), %r9
	movq	%rcx, %rax
	shrq	$8, %rdi
	mulq	%rdx
	movq	%rcx, %rax
	salq	$4, %r9
	addq	%rdi, %r9
	shrq	$10, %rdx
	leaq	(%rdx,%r10), %rsi
	movabs	$-3689348814741910323, %r10
	mulq	%r11
	leaq	(%rdi,%rdi,8), %rax
	leaq	(%rdi,%rax,8), %rax
	leaq	(%rax,%rax,4), %rax
	shrq	$6, %rdx
	subq	%rdx, %rsi
	movabs	$3858142551364089227, %rdx
	movq	%rsi, %rcx
	subq	%rax, %rcx
	leaq	2(%rcx,%rcx,4), %rdi
	movq	%rdi, %rax
	mulq	%rdx
	movq	%rdx, %rsi
	shrq	$5, %rsi
	addq	$1, %rcx
	leaq	(%rsi,%rsi,8), %rax
	movq	%rax, %rdx
	salq	$4, %rdx
	leaq	2(%rax,%rdx), %rdx
	movq	%rdx, %rax
	mulq	%r10
	shrq	$2, %rdx
	subq	%rdx, %rcx
	cmpq	$1529, %rdi
	jbe	.Lhrdbf_492
	subq	$9, %rsi
	cmpq	$3, %rsi
	adcq	$0, %r9
.Lhrdbf_460:
	subl	$108, %r9d
	movb	%sil, 2(%r13)
	movl	$7, %edx
	leaq	1(%r13), %rsi
	movb	%r9b, 1(%r13)
	movl	$1, %r10d
	movl	$18, %r9d
	movb	%cl, 3(%r13)
	movl	16(%rbx), %eax
	movb	$0, 28(%r13)
	addl	$1, %eax
	movl	%eax, 4(%r13)
	.p2align 4,,10
	.p2align 3
.Lhrdbf_463:
	movq	33000(%rbx), %rdi
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_463
	testq	%rax, %rax
	jle	.Lhrdbf_458
	cmpq	%rdx, %rax
	ja	.Lhrdbf_458
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_463
	leaq	28(%r13), %rsi
	movl	$18, %r9d
	movl	$1, %edx
.Lhrdbf_464:
	movq	33000(%rbx), %rdi
	movl	$28, %r10d
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_464
	cmpq	$1, %rax
	jne	.Lhrdbf_458
	movl	$18, %r9d
	movq	%r8, %rsi
	movq	%rbp, %r10
	movq	%r12, %rdx
.Lhrdbf_465:
	movq	33000(%rbx), %rdi
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_465
	testq	%rax, %rax
	jle	.Lhrdbf_458
	cmpq	%rdx, %rax
	ja	.Lhrdbf_458
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_465
	movq	32960(%rbx), %rdi
	movq	32968(%rbx), %rsi
	movl	$11, %eax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_458
	movl	16(%rbx), %eax
	xorl	%edx, %edx
	movq	%r13, (%rbx)
	movq	%r13, 32960(%rbx)
	leal	1(%rax), %edi
	movq	%r14, 32968(%rbx)
	xorl	%eax, %eax
	movq	%r14, 8(%rbx)
	movl	%edi, 16(%rbx)
	movq	%rdi, 24(%rbx)
	movw	%dx, 38(%rbx)
	movl	%edi, (%r15)
.Lhrdbf_452:
	addq	$24, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_458:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r13, %rdi
	movq	%r14, %rsi
	syscall
	addq	$24, %rsp
	movl	$7, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_492:
	addq	$3, %rsi
	jmp	.Lhrdbf_460
	.size	hrdbf_file_append.part.0, .-hrdbf_file_append.part.0
	.p2align 4
	.type	hrdbf_file_write_memo.part.0, @function
hrdbf_file_write_memo.part.0:
.Lhrdbf_entry_hrdbf_file_write_memo.part.0:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movq	%rdx, %rbp
	pushq	%rbx
	subq	$24, %rsp
	movq	32976(%rdi), %rdx
	movq	%rcx, (%rsp)
	testq	%rdx, %rdx
	je	.Lhrdbf_513
	cmpq	$7, 32984(%rdi)
	movq	%rdi, %rbx
	movl	$1, %eax
	jbe	.Lhrdbf_493
	movl	(%rdx), %r14d
	testl	%r14d, %r14d
	je	.Lhrdbf_493
	movl	%r14d, %r12d
	movq	%rsi, %r15
	salq	$9, %r12
	leaq	(%r12,%rbp), %rax
	leaq	2(%rax), %rsi
	movq	%rax, 8(%rsp)
	movl	$4, %eax
	movq	%rsi, 16(%rsp)
	cmpq	$1073741824, %rsi
	ja	.Lhrdbf_493
	movl	$9, %r13d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$3, %edx
	movl	$34, %r10d
	movq	$-1, %r8
	movq	%r13, %rax
	syscall
	leaq	4095(%rax), %rdx
	movq	%rax, %r13
	movl	$8, %eax
	cmpq	$4094, %rdx
	jbe	.Lhrdbf_493
	testq	%r13, %r13
	je	.Lhrdbf_493
	movq	32984(%rbx), %rax
	testq	%rax, %rax
	je	.Lhrdbf_498
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_496:
	movq	32976(%rbx), %rax
	movzbl	(%rax,%rdx), %eax
	movb	%al, 0(%r13,%rdx)
	movq	32984(%rbx), %rax
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jb	.Lhrdbf_496
	jmp	.Lhrdbf_546
	.p2align 4,,10
	.p2align 3
.Lhrdbf_513:
	movl	$1, %eax
.Lhrdbf_493:
	addq	$24, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_498:
	movb	$0, 0(%r13,%rax)
	addq	$1, %rax
.Lhrdbf_546:
	cmpq	%rax, %r12
	ja	.Lhrdbf_498
	leaq	(%r12,%r13), %rsi
	testq	%rbp, %rbp
	je	.Lhrdbf_499
	movq	8(%rsp), %rax
	movq	%r15, %rdx
	subq	%rsi, %rdx
	leaq	(%rax,%r13), %rdi
	movq	%rsi, %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_500:
	movzbl	(%rdx,%rax), %ecx
	addq	$1, %rax
	movb	%cl, -1(%rax)
	cmpq	%rax, %rdi
	jne	.Lhrdbf_500
.Lhrdbf_499:
	movq	8(%rsp), %rax
	movq	%rbp, %rdx
	movb	$26, 0(%r13,%rax)
	movb	$26, 1(%rax,%r13)
	leaq	513(%rbp), %rax
	shrq	$9, %rax
	addl	%r14d, %eax
	movl	%eax, 0(%r13)
	addq	$2, %rdx
	je	.Lhrdbf_501
	movl	$18, %r8d
	movq	%r12, %r10
	.p2align 4,,10
	.p2align 3
.Lhrdbf_505:
	movq	33016(%rbx), %rdi
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_505
	testq	%rax, %rax
	jle	.Lhrdbf_520
	cmpq	%rdx, %rax
	ja	.Lhrdbf_520
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_505
.Lhrdbf_501:
	movq	%r13, %rsi
	movl	$4, %edx
	xorl	%r10d, %r10d
	movl	$18, %r8d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_510:
	movq	33016(%rbx), %rdi
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_510
	testq	%rax, %rax
	jle	.Lhrdbf_520
	cmpq	%rdx, %rax
	ja	.Lhrdbf_520
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_510
	movq	33016(%rbx), %rdi
	movq	16(%rsp), %rsi
	movl	$77, %eax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_547
	movl	$11, %r8d
	movq	32976(%rbx), %rdi
	movq	32984(%rbx), %rsi
	movq	%r8, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_548
	movq	16(%rsp), %rax
	movq	%r13, 32976(%rbx)
	movq	%r13, 48(%rbx)
	movq	%rax, 32984(%rbx)
	movq	%rax, 56(%rbx)
	movq	(%rsp), %rax
	movl	%r14d, (%rax)
	xorl	%eax, %eax
	jmp	.Lhrdbf_493
	.p2align 4,,10
	.p2align 3
.Lhrdbf_520:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r13, %rdi
	syscall
	movl	$7, %eax
	jmp	.Lhrdbf_493
.Lhrdbf_547:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	movq	%r13, %rdi
	syscall
	movl	$7, %eax
	jmp	.Lhrdbf_493
.Lhrdbf_548:
	movq	16(%rsp), %rsi
	movq	%r8, %rax
	movq	%r13, %rdi
	syscall
	movl	$7, %eax
	jmp	.Lhrdbf_493
	.size	hrdbf_file_write_memo.part.0, .-hrdbf_file_write_memo.part.0
	.p2align 4
	.type	hrntx_file_open.part.0, @function
hrntx_file_open.part.0:
.Lhrdbf_entry_hrntx_file_open.part.0:
	pushq	%r15
	xorl	%r10d, %r10d
	movl	$257, %r8d
	pushq	%r14
	movq	%rdx, %r14
	movl	$524288, %edx
	pushq	%r13
	pushq	%r12
	movl	%ecx, %r12d
	pushq	%rbp
	movq	%rdi, %rbp
	pushq	%rbx
	subq	$40, %rsp
	movl	%ecx, 76(%rdi)
	movq	$-100, %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_550:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_550
	movq	%rax, %rbx
	testq	%rax, %rax
	js	.Lhrdbf_577
	movl	$8, %r8d
	xorl	%esi, %esi
	movl	$2, %edx
	movq	%rbx, %rdi
	movq	%r8, %rax
	syscall
	movq	%rax, %r13
	testq	%rax, %rax
	js	.Lhrdbf_552
	leaq	-2048(%rax), %rax
	cmpq	$67106816, %rax
	ja	.Lhrdbf_603
	cmpl	$1, %r12d
	movq	%r13, %rax
	sbbq	%rcx, %rcx
	cqto
	andl	$512, %ecx
	addq	$512, %rcx
	idivq	%rcx
	movq	%rdx, %r15
	testq	%rdx, %rdx
	jne	.Lhrdbf_557
	movq	%r8, %rax
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_558
	movq	%r13, 56(%rbp)
	movl	$34, %r10d
	xorl	%r9d, %r9d
	movq	%r15, %rdi
	movq	$-1, %r8
	movl	$9, %eax
	movl	$3, %edx
	movq	%r13, %rsi
	syscall
	cmpq	$-4095, %rax
	jb	.Lhrdbf_559
	movq	$0, 40(%rbp)
.Lhrdbf_560:
	movq	$0, 56(%rbp)
	jmp	.Lhrdbf_598
	.p2align 4,,10
	.p2align 3
.Lhrdbf_603:
	movl	$3, %eax
	movq	%rsi, %rdx
.Lhrdbf_602:
	syscall
	movl	$1, %r10d
	testq	%rax, %rax
	js	.Lhrdbf_599
.Lhrdbf_555:
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_close
	testl	%eax, %eax
	cmovne	%eax, %r10d
.Lhrdbf_549:
	addq	$40, %rsp
	movl	%r10d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_552:
	movl	$3, %eax
	movq	%rsi, %rdx
	syscall
	movl	$7, %r10d
	jmp	.Lhrdbf_555
.Lhrdbf_558:
	movl	$3, %eax
	syscall
	movl	$7, %r10d
	jmp	.Lhrdbf_555
.Lhrdbf_564:
	movl	$3, %eax
	movq	%r9, %rsi
	movq	%r9, %rdx
	syscall
.Lhrdbf_599:
	movl	$7, %r10d
	jmp	.Lhrdbf_555
	.p2align 4,,10
	.p2align 3
.Lhrdbf_577:
	movl	$7, %r10d
	jmp	.Lhrdbf_549
	.p2align 4,,10
	.p2align 3
.Lhrdbf_557:
	movl	$3, %eax
	movq	%rsi, %rdx
	jmp	.Lhrdbf_602
	.p2align 4,,10
	.p2align 3
.Lhrdbf_559:
	movq	%rax, 40(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.Lhrdbf_560
	movq	56(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	movq	%rbx, %rdi
	testq	%rdx, %rdx
	jne	.Lhrdbf_561
	jmp	.Lhrdbf_562
	.p2align 4,,10
	.p2align 3
.Lhrdbf_604:
	movq	40(%rbp), %rsi
.Lhrdbf_561:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_563
	testq	%rax, %rax
	jle	.Lhrdbf_564
	addq	%rax, %r8
.Lhrdbf_563:
	movq	56(%rbp), %rdx
	cmpq	%r8, %rdx
	ja	.Lhrdbf_604
	movq	%rdi, %rbx
.Lhrdbf_562:
	leaq	31(%rsp), %rsi
	xorl	%r8d, %r8d
	movl	$1, %edx
	movq	%rbx, %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_565:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_565
	movq	%rdi, %rbx
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.Lhrdbf_566
	cmpl	$1, %r12d
	movl	16(%r14), %esi
	movq	56(%rbp), %rax
	sbbq	%rcx, %rcx
	andl	$512, %ecx
	leaq	0(,%rsi,8), %r15
	addq	$512, %rcx
	cmpq	$8388608, %rsi
	ja	.Lhrdbf_568
	xorl	%edx, %edx
	addq	$7, %rsi
	movl	$34, %r10d
	xorl	%r9d, %r9d
	shrq	$3, %rsi
	movq	$-1, %r8
	movq	%r13, %rdi
	divq	%rcx
	movq	%rsi, 8(%rsp)
	addq	%r15, %rsi
	movl	$3, %edx
	addq	$7, %rax
	shrq	$3, %rax
	addq	%rax, %rsi
	movq	%rax, (%rsp)
	movl	$9, %eax
	movq	%rsi, 64(%rbp)
	syscall
	cmpq	$-4095, %rax
	jb	.Lhrdbf_569
	movq	$0, 48(%rbp)
.Lhrdbf_570:
	movq	$0, 64(%rbp)
.Lhrdbf_598:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
	syscall
	movl	$8, %r10d
	testq	%rax, %rax
	jns	.Lhrdbf_555
	jmp	.Lhrdbf_599
.Lhrdbf_568:
	movl	$3, %eax
	movq	%r13, %rsi
	movq	%r13, %rdx
	syscall
	movl	$4, %r10d
	testq	%rax, %rax
	jns	.Lhrdbf_555
	jmp	.Lhrdbf_599
.Lhrdbf_566:
	movl	$3, %eax
	movq	%r8, %rsi
	movq	%r8, %rdx
	syscall
	movl	$7, %r10d
	jmp	.Lhrdbf_555
.Lhrdbf_569:
	movq	%rax, 48(%rbp)
	testq	%rax, %rax
	je	.Lhrdbf_570
	testl	%r12d, %r12d
	movq	56(%rbp), %r11
	movl	$hrntx_open, %edx
	movq	40(%rbp), %rsi
	movl	$hrcdx_open, %r10d
	movq	%rbp, %rdi
	movl	16(%r14), %r9d
	movq	%rax, %r8
	cmove	%rdx, %r10
	movq	(%rsp), %rdx
	addq	%rax, %r15
	addq	8(%rsp), %rdx
	pushq	%rdx
	movq	%r14, %rcx
	movq	%r11, %rdx
	pushq	%r15
	call	*%r10
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movl	%eax, %r10d
	popq	%rax
	movl	$3, %eax
	popq	%rdx
	movq	%r13, %rdx
	testl	%r10d, %r10d
	je	.Lhrdbf_574
	cmpl	$5, %r10d
	jne	.Lhrdbf_602
	syscall
	movl	$3, %r10d
	testq	%rax, %rax
	jns	.Lhrdbf_555
	jmp	.Lhrdbf_599
	.p2align 4,,10
	.p2align 3
.Lhrdbf_574:
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_549
	jmp	.Lhrdbf_599
	.size	hrntx_file_open.part.0, .-hrntx_file_open.part.0
	.p2align 4
	.type	hrdbf_local_cxmark.isra.0, @function
hrdbf_local_cxmark.isra.0:
.Lhrdbf_entry_hrdbf_local_cxmark.isra.0:
	movl	%esi, %ecx
	shrl	$3, %esi
	movl	$1, %eax
	addq	%rsi, %rdi
	andl	$7, %ecx
	movzbl	(%rdi), %edx
	sall	%cl, %eax
	testb	%al, %dl
	jne	.Lhrdbf_605
	orl	%eax, %edx
	movb	%dl, (%rdi)
.Lhrdbf_605:
	ret
	.size	hrdbf_local_cxmark.isra.0, .-hrdbf_local_cxmark.isra.0
	.p2align 4
	.globl	hrcdx_open
	.type	hrcdx_open, @function
hrcdx_open:
.Lhrdbf_entry_hrcdx_open:
	endbr64
	pushq	%r15
	leaq	-2048(%rdx), %rax
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$936, %rsp
	movq	$0, (%rdi)
	movq	$512, 56(%rsp)
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movl	$0, 32(%rdi)
	cmpq	$67106816, %rax
	ja	.Lhrdbf_611
	movq	%rsi, %r12
	testq	%rsi, %rsi
	je	.Lhrdbf_611
	movq	%rdx, %rbp
	testl	$511, %edx
	jne	.Lhrdbf_611
	movq	%rcx, %r13
	testq	%rcx, %rcx
	je	.Lhrdbf_611
	cmpb	$0, 40(%rcx)
	je	.Lhrdbf_611
	movq	%rdi, %rbx
	movl	$1, %edx
	movl	$224, %esi
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_local_cxheader
	testl	%eax, %eax
	jne	.Lhrdbf_607
	cmpw	$10, 12(%r12)
	movl	$2, %eax
	jne	.Lhrdbf_607
	cmpw	$1, 510(%r12)
	jne	.Lhrdbf_607
	cmpb	$0, 512(%r12)
	jne	.Lhrdbf_607
	movl	(%r12), %r10d
	cmpl	$1023, %r10d
	jbe	.Lhrdbf_611
	testl	$511, %r10d
	jne	.Lhrdbf_611
	movl	%r10d, %edx
	leaq	-512(%rbp), %r11
	cmpq	%r11, %rdx
	ja	.Lhrdbf_611
	leaq	(%r12,%rdx), %rdi
	cmpw	$3, (%rdi)
	jne	.Lhrdbf_607
	cmpw	$1, 2(%r12,%rdx)
	jne	.Lhrdbf_607
	cmpl	$-1, 4(%r12,%rdx)
	jne	.Lhrdbf_611
	cmpl	$-1, 8(%r12,%rdx)
	jne	.Lhrdbf_611
	leaq	64(%rsp), %rdx
	movl	$10, %esi
	movl	%r10d, 24(%rsp)
	movq	%r9, %r15
	movq	%r11, 16(%rsp)
	movq	%rdi, 8(%rsp)
	call .Lhrdbf_entry_hrdbf_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbf_607
	leaq	52(%rsp), %rax
	xorl	%edx, %edx
	movq	%r8, %r14
	movl	$10, %ecx
	pushq	%rax
	movq	16(%rsp), %rdi
	leaq	64(%rsp), %r9
	leaq	104(%rsp), %r8
	leaq	72(%rsp), %rsi
	call .Lhrdbf_entry_hrdbf_local_cxkey
	popq	%rdx
	testl	%eax, %eax
	jne	.Lhrdbf_607
	movl	80(%rsp), %eax
	leal	24(%rax), %edx
	movq	56(%rsp), %rax
	subq	%rdx, %rax
	movzwl	66(%rsp), %edx
	cmpq	%rdx, %rax
	jne	.Lhrdbf_611
	movl	52(%rsp), %r8d
	cmpl	$1023, %r8d
	jbe	.Lhrdbf_611
	testl	$511, %r8d
	jne	.Lhrdbf_611
	movq	16(%rsp), %r11
	movl	%r8d, %r9d
	cmpq	%r9, %r11
	jb	.Lhrdbf_611
	leaq	-1024(%rbp), %rax
	cmpq	%r9, %rax
	jb	.Lhrdbf_611
	movl	24(%rsp), %r10d
	cmpl	%r10d, %r8d
	je	.Lhrdbf_611
	leal	512(%r8), %r11d
	cmpl	%r10d, %r11d
	je	.Lhrdbf_611
	movabs	$-8646911293074243583, %rdx
	xorl	%eax, %eax
	jmp	.Lhrdbf_612
.Lhrdbf_685:
	movq	%rdx, %rsi
	shrq	%cl, %rsi
	movq	%rsi, %rcx
	andb	$1, %cl
	je	.Lhrdbf_649
	addq	$1, %rax
	cmpq	$10, %rax
	je	.Lhrdbf_684
.Lhrdbf_612:
	movzbl	96(%rsp,%rax), %ecx
	movb	%cl, 8(%rsp)
	subl	$32, %ecx
	cmpb	$63, %cl
	jbe	.Lhrdbf_685
.Lhrdbf_649:
	movl	$2, %eax
	jmp	.Lhrdbf_607
	.p2align 4,,10
	.p2align 3
.Lhrdbf_611:
	movl	$1, %eax
.Lhrdbf_607:
	addq	$936, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_684:
	leaq	(%r12,%r9), %rax
	xorl	%edx, %edx
	movl	$96, %esi
	movq	%rax, %rdi
	movq	%rax, 24(%rsp)
	call .Lhrdbf_entry_hrdbf_local_cxheader
	testl	%eax, %eax
	jne	.Lhrdbf_607
	movzwl	510(%r12,%r9), %eax
	leaq	-2(%rax), %rdx
	cmpq	$254, %rdx
	ja	.Lhrdbf_649
	leaq	(%r11,%rax), %rdx
	cmpb	$0, -1(%r12,%rdx)
	jne	.Lhrdbf_649
	cmpb	$0, (%r12,%rdx)
	jne	.Lhrdbf_649
	xorl	%edx, %edx
	leaq	(%r12,%r11), %rdi
	subq	$1, %rax
.Lhrdbf_613:
	cmpb	$0, (%rdi,%rdx)
	je	.Lhrdbf_649
	addq	$1, %rdx
	cmpq	%rdx, %rax
	ja	.Lhrdbf_613
	movzwl	36(%r13), %ecx
	xorl	%r11d, %r11d
	movl	%ecx, 36(%rsp)
	movzwl	%cx, %ecx
	movq	%rcx, 40(%rsp)
.Lhrdbf_614:
	cmpq	%r11, 40(%rsp)
	jbe	.Lhrdbf_649
	movq	%r11, %rdx
	salq	$4, %rdx
	leaq	0(%r13,%rdx), %rcx
	xorl	%edx, %edx
	movq	%rcx, 8(%rsp)
.Lhrdbf_623:
	movq	8(%rsp), %rcx
	movzbl	64(%rcx,%rdx), %ecx
	movb	%cl, 16(%rsp)
	testb	%cl, %cl
	je	.Lhrdbf_617
	leal	-97(%rcx), %esi
	cmpb	$25, %sil
	ja	.Lhrdbf_618
	subl	$32, %ecx
	movb	%cl, 16(%rsp)
.Lhrdbf_618:
	movzbl	(%rdi,%rdx), %esi
	leal	-97(%rsi), %ecx
	cmpb	$25, %cl
	ja	.Lhrdbf_619
	subl	$32, %esi
.Lhrdbf_619:
	cmpb	16(%rsp), %sil
	jne	.Lhrdbf_617
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.Lhrdbf_615
	cmpq	$11, %rdx
	jne	.Lhrdbf_623
	cmpq	$11, %rax
	jne	.Lhrdbf_617
.Lhrdbf_621:
	cmpl	%r11d, 36(%rsp)
	je	.Lhrdbf_649
	movq	8(%rsp), %rax
	cmpb	$67, 75(%rax)
	jne	.Lhrdbf_649
	movzbl	76(%rax), %eax
	cmpb	$-16, %al
	ja	.Lhrdbf_648
	cmpw	12(%r12,%r9), %ax
	jne	.Lhrdbf_649
	movl	16(%r13), %eax
	cmpq	%r15, %rax
	ja	.Lhrdbf_653
	testq	%r14, %r14
	jne	.Lhrdbf_655
	testl	%eax, %eax
	jne	.Lhrdbf_653
.Lhrdbf_655:
	movq	%rbp, %r9
	addq	$7, %rax
	shrq	$9, %r9
	shrq	$3, %rax
	addq	$7, %r9
	shrq	$3, %r9
	cmpq	$0, 992(%rsp)
	je	.Lhrdbf_653
	addq	%r9, %rax
	cmpq	1000(%rsp), %rax
	ja	.Lhrdbf_653
	xorl	%edx, %edx
.Lhrdbf_625:
	movq	992(%rsp), %rcx
	movb	$0, (%rcx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.Lhrdbf_625
	movzbl	(%rcx), %eax
	testb	$1, %al
	jne	.Lhrdbf_626
	orl	$1, %eax
	movb	%al, (%rcx)
.Lhrdbf_626:
	testb	$2, %al
	jne	.Lhrdbf_627
	movq	992(%rsp), %rcx
	orl	$2, %eax
	movb	%al, (%rcx)
.Lhrdbf_627:
	movq	992(%rsp), %rdi
	movl	%r10d, %esi
	shrl	$9, %r8d
	shrl	$9, %esi
	call .Lhrdbf_entry_hrdbf_local_cxmark.isra.0
	movq	992(%rsp), %rdi
	movl	%r8d, %esi
	call .Lhrdbf_entry_hrdbf_local_cxmark.isra.0
	movq	992(%rsp), %rdi
	leal	1(%r8), %esi
	call .Lhrdbf_entry_hrdbf_local_cxmark.isra.0
	movq	0(%r13), %rax
	movq	%r12, 352(%rsp)
	leaq	608(%rsp), %rdx
	movq	%rbp, 360(%rsp)
	movq	%rax, (%rbx)
	movq	8(%r13), %rax
	movq	%r13, 368(%rsp)
	movq	%rax, 8(%rbx)
	movq	8(%rsp), %rax
	movq	%r14, 16(%rbx)
	movzbl	76(%rax), %eax
	movl	$0, 24(%rbx)
	movw	%r11w, 30(%rbx)
	movw	%ax, 28(%rbx)
	movq	992(%rsp), %rax
	movq	%rbx, 376(%rsp)
	addq	%rax, %r9
	movq	%rax, 384(%rsp)
	movl	$4294967295, %eax
	movq	%r9, 392(%rsp)
	salq	$32, %rax
	movq	%rax, 400(%rsp)
	leaq	352(%rsp), %rax
.Lhrdbf_628:
	movl	$0, 312(%rax)
	addq	$4, %rax
	movl	$0, 52(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbf_628
	movq	24(%rsp), %rax
	xorl	%edx, %edx
	leaq	352(%rsp), %rdi
	movl	(%rax), %esi
	call .Lhrdbf_entry_hrdbf_local_cxvisit
	testl	%eax, %eax
	je	.Lhrdbf_686
.Lhrdbf_629:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.Lhrdbf_607
.Lhrdbf_615:
	cmpq	$11, %rax
	je	.Lhrdbf_621
	movq	%r11, %rdx
	salq	$4, %rdx
	addq	%r13, %rdx
	cmpb	$0, 64(%rdx,%rax)
	je	.Lhrdbf_621
.Lhrdbf_617:
	addq	$1, %r11
	jmp	.Lhrdbf_614
.Lhrdbf_653:
	movl	$3, %eax
	jmp	.Lhrdbf_607
.Lhrdbf_648:
	movl	$5, %eax
	jmp	.Lhrdbf_607
.Lhrdbf_686:
	movl	400(%rsp), %ecx
	movl	$4, %eax
	cmpl	16(%r13), %ecx
	jne	.Lhrdbf_629
	xorl	%edx, %edx
	jmp	.Lhrdbf_631
.Lhrdbf_687:
	cmpq	$63, %rdx
	ja	.Lhrdbf_656
.Lhrdbf_631:
	movl	408(%rsp,%rdx,4), %eax
	testl	%eax, %eax
	je	.Lhrdbf_630
	xorl	%eax, %eax
	cmpl	$-1, 664(%rsp,%rdx,4)
	setne	%al
.Lhrdbf_630:
	addq	$1, %rdx
	testb	$1, %al
	je	.Lhrdbf_687
.Lhrdbf_656:
	testl	%eax, %eax
	jne	.Lhrdbf_629
	movl	%ecx, 24(%rbx)
	jmp	.Lhrdbf_607
	.size	hrcdx_open, .-hrcdx_open
	.p2align 4
	.type	hrdbf_local_put_number.isra.0, @function
hrdbf_local_put_number.isra.0:
.Lhrdbf_entry_hrdbf_local_put_number.isra.0:
	movq	%rdi, %r10
	movzwl	%cx, %ecx
	andl	$-9, %esi
	movl	%edx, %edi
	movl	$3, %eax
	leaq	(%r10,%rcx), %rdx
	cmpb	$70, %sil
	jne	.Lhrdbf_688
	movzbl	%dil, %ecx
	cmpl	%r9d, %ecx
	jb	.Lhrdbf_708
	subl	%r9d, %ecx
	je	.Lhrdbf_694
	leal	-1(%rcx), %edi
	movq	%rdx, %rax
	addq	%rdx, %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_695:
	movq	%rax, %rsi
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdi, %rsi
	jne	.Lhrdbf_695
.Lhrdbf_694:
	testl	%r9d, %r9d
	je	.Lhrdbf_693
	leal	-1(%r9), %eax
	leaq	1(%r8,%rax), %rdi
	movl	%ecx, %eax
	subl	%r8d, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_696:
	movzbl	(%r8), %esi
	leal	(%rax,%r8), %ecx
	addq	$1, %r8
	movb	%sil, (%rdx,%rcx)
	cmpq	%rdi, %r8
	jne	.Lhrdbf_696
.Lhrdbf_693:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_688:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_708:
	movq	%rdx, %rax
	movzbl	%dil, %edx
	addq	%rax, %rdx
	testl	%ecx, %ecx
	je	.Lhrdbf_693
	.p2align 4,,10
	.p2align 3
.Lhrdbf_692:
	movb	$42, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_692
	xorl	%eax, %eax
	ret
	.size	hrdbf_local_put_number.isra.0, .-hrdbf_local_put_number.isra.0
	.p2align 4
	.type	hrdbf_local_bn_shr_round, @function
hrdbf_local_bn_shr_round:
.Lhrdbf_entry_hrdbf_local_bn_shr_round:
	movl	288(%rdi), %r9d
	movl	%esi, %r8d
	movl	%r9d, %esi
	sall	$5, %esi
	cmpl	%r8d, %esi
	jbe	.Lhrdbf_754
	leal	-1(%r8), %edx
	xorl	%r10d, %r10d
	cmpl	%edx, %esi
	ja	.Lhrdbf_755
.Lhrdbf_716:
	cmpl	$1, %r8d
	je	.Lhrdbf_717
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_720
	.p2align 4,,10
	.p2align 3
.Lhrdbf_718:
	addl	$1, %ecx
	cmpl	%ecx, %edx
	je	.Lhrdbf_717
.Lhrdbf_720:
	cmpl	%ecx, %esi
	jbe	.Lhrdbf_718
	movl	%ecx, %eax
	shrl	$5, %eax
	movl	(%rdi,%rax,4), %eax
	shrl	%cl, %eax
	andl	$1, %eax
	je	.Lhrdbf_718
	testl	%r10d, %r10d
	movl	$3, %edx
	cmovne	%edx, %eax
.Lhrdbf_731:
	cmpl	$31, %r8d
	jbe	.Lhrdbf_725
	movl	%r8d, %r11d
	shrl	$5, %r11d
	cmpl	%r11d, %r9d
	jbe	.Lhrdbf_727
	leal	-1(%r9), %ecx
	movq	%rdi, %rdx
	movl	%r11d, %esi
	subl	%r11d, %ecx
	leaq	4(%rdi,%rcx,4), %r10
	.p2align 4,,10
	.p2align 3
.Lhrdbf_726:
	movl	(%rdx,%rsi,4), %ecx
	addq	$4, %rdx
	movl	%ecx, -4(%rdx)
	cmpq	%r10, %rdx
	jne	.Lhrdbf_726
.Lhrdbf_727:
	movl	%r9d, %edx
	subl	%r11d, %edx
	movl	%edx, 288(%rdi)
	cmpl	%edx, %r9d
	jbe	.Lhrdbf_725
	movl	%edx, %ecx
	leal	-1(%r11), %esi
	leaq	(%rdi,%rcx,4), %rdx
	addq	%rsi, %rcx
	leaq	4(%rdi,%rcx,4), %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_728:
	movl	$0, (%rdx)
	addq	$4, %rdx
	cmpq	%rcx, %rdx
	jne	.Lhrdbf_728
.Lhrdbf_725:
	andl	$31, %r8d
	jne	.Lhrdbf_722
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_755:
	movl	%edx, %eax
	movl	%edx, %ecx
	shrl	$5, %eax
	movl	(%rdi,%rax,4), %r10d
	shrl	%cl, %r10d
	andl	$1, %r10d
	jmp	.Lhrdbf_716
	.p2align 4,,10
	.p2align 3
.Lhrdbf_754:
	xorl	%eax, %eax
	testl	%esi, %esi
	je	.Lhrdbf_711
	xorl	%r9d, %r9d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_713:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%rdi,%rdx,4), %edx
	shrl	%cl, %edx
	andl	$1, %edx
	cmovne	%edx, %eax
	cmovne	%ecx, %r9d
	addl	$1, %ecx
	cmpl	%ecx, %esi
	jne	.Lhrdbf_713
	testl	%eax, %eax
	je	.Lhrdbf_711
	xorl	%r10d, %r10d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_714:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%rdi,%rdx,4), %edx
	shrl	%cl, %edx
	addl	$1, %ecx
	andl	$1, %edx
	addl	%edx, %r10d
	cmpl	%ecx, %esi
	jne	.Lhrdbf_714
	subl	$1, %r8d
	cmpl	%r9d, %r8d
	ja	.Lhrdbf_711
	sete	%al
	xorl	%edx, %edx
	cmpl	$1, %r10d
	sete	%dl
	andl	%eax, %edx
	movl	$3, %eax
	subl	%edx, %eax
.Lhrdbf_711:
	movl	$1, 288(%rdi)
	movl	$0, (%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_717:
	leal	(%r10,%r10), %eax
	jmp	.Lhrdbf_731
	.p2align 4,,10
	.p2align 3
.Lhrdbf_722:
	movl	288(%rdi), %ecx
	pushq	%rbx
	leal	-1(%rcx), %ebx
	cmpl	$1, %ecx
	jbe	.Lhrdbf_729
	movl	$32, %r10d
	subl	$2, %ecx
	movq	%rdi, %rdx
	subl	%r8d, %r10d
	leaq	4(%rdi,%rcx,4), %r11
	.p2align 4,,10
	.p2align 3
.Lhrdbf_730:
	movl	(%rdx), %esi
	movl	4(%rdx), %r9d
	movl	%r8d, %ecx
	addq	$4, %rdx
	shrl	%cl, %esi
	movl	%r10d, %ecx
	sall	%cl, %r9d
	orl	%r9d, %esi
	movl	%esi, -4(%rdx)
	cmpq	%rdx, %r11
	jne	.Lhrdbf_730
	movl	%ebx, %esi
	movl	%r8d, %ecx
	movl	(%rdi,%rsi,4), %edx
	shrl	%cl, %edx
	movl	%edx, (%rdi,%rsi,4)
	testl	%edx, %edx
	je	.Lhrdbf_756
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_756:
	movl	%ebx, 288(%rdi)
	popq	%rbx
	ret
.Lhrdbf_729:
	movl	%r8d, %ecx
	shrl	%cl, (%rdi,%rbx,4)
	popq	%rbx
	ret
	.size	hrdbf_local_bn_shr_round, .-hrdbf_local_bn_shr_round
	.p2align 4
	.type	hrdbf_local_fdec, @function
hrdbf_local_fdec:
.Lhrdbf_entry_hrdbf_local_fdec:
	subq	$56, %rsp
	xorl	%r8d, %r8d
	movabs	$-3689348814741910323, %r9
	.p2align 4,,10
	.p2align 3
.Lhrdbf_758:
	movq	%rsi, %rax
	movq	%rsi, %rcx
	mulq	%r9
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %rcx
	movl	%r8d, %eax
	addl	$1, %r8d
	addl	$48, %ecx
	movb	%cl, 16(%rsp,%rax)
	movq	%rsi, %rax
	movq	%rdx, %rsi
	cmpq	$9, %rax
	jbe	.Lhrdbf_768
	cmpl	$19, %r8d
	jbe	.Lhrdbf_758
.Lhrdbf_768:
	leaq	33025(%rdi), %r10
	leaq	33184(%rdi), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_766:
	movb	%cl, 14(%rsp)
	leal	-1(%r8), %r9d
	movq	%r10, %rax
	movb	$0, 15(%rsp)
	jmp	.Lhrdbf_760
	.p2align 4,,10
	.p2align 3
.Lhrdbf_762:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_761
.Lhrdbf_760:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_762
	leaq	14(%rsp), %rdx
	cmpq	%rsi, %rax
	jb	.Lhrdbf_763
	jmp	.Lhrdbf_761
	.p2align 4,,10
	.p2align 3
.Lhrdbf_764:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %rdi
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_761
	movzbl	1(%rdx), %ecx
	movq	%rdi, %rdx
.Lhrdbf_763:
	testb	%cl, %cl
	jne	.Lhrdbf_764
.Lhrdbf_761:
	movb	$0, (%rax)
	testl	%r9d, %r9d
	je	.Lhrdbf_757
	leal	-2(%r8), %eax
	movl	%r9d, %r8d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.Lhrdbf_766
.Lhrdbf_757:
	addq	$56, %rsp
	ret
	.size	hrdbf_local_fdec, .-hrdbf_local_fdec
	.section	.rodata
.Lhrdbf_C1:
	.string	" (errno "
	.text
	.p2align 4
	.type	hrdbf_local_ferr, @function
hrdbf_local_ferr:
.Lhrdbf_entry_hrdbf_local_ferr:
	leaq	33025(%rdi), %r11
	pushq	%rbx
	leaq	33184(%rdi), %rbx
	movq	%r11, %rax
	jmp	.Lhrdbf_776
	.p2align 4,,10
	.p2align 3
.Lhrdbf_778:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rsi
	cmpq	%rbx, %rax
	jnb	.Lhrdbf_777
.Lhrdbf_776:
	movzbl	(%rsi), %ecx
	testb	%cl, %cl
	jne	.Lhrdbf_778
.Lhrdbf_777:
	movb	$0, (%rax)
	movq	%r11, %rax
	jmp	.Lhrdbf_780
	.p2align 4,,10
	.p2align 3
.Lhrdbf_782:
	addq	$1, %rax
	cmpq	%rbx, %rax
	jnb	.Lhrdbf_781
.Lhrdbf_780:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_782
	cmpq	%rax, %rbx
	jbe	.Lhrdbf_781
	movl	$32, %esi
	movl	$.Lhrdbf_C1, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_783:
	movb	%sil, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%rbx, %rax
	jnb	.Lhrdbf_781
	movzbl	(%rcx), %esi
	testb	%sil, %sil
	jne	.Lhrdbf_783
.Lhrdbf_781:
	movq	%rdx, %rsi
	movb	$0, (%rax)
	negq	%rsi
	cmovs	%rdx, %rsi
	call .Lhrdbf_entry_hrdbf_local_fdec
	jmp	.Lhrdbf_784
	.p2align 4,,10
	.p2align 3
.Lhrdbf_786:
	addq	$1, %r11
	cmpq	%rbx, %r11
	jnb	.Lhrdbf_785
.Lhrdbf_784:
	cmpb	$0, (%r11)
	jne	.Lhrdbf_786
	cmpq	%r11, %rbx
	jbe	.Lhrdbf_785
	movb	$41, (%r11)
	addq	$1, %r11
.Lhrdbf_785:
	movb	$0, (%r11)
	popq	%rbx
	ret
	.size	hrdbf_local_ferr, .-hrdbf_local_ferr
	.section	.rodata
.Lhrdbf_C2:
	.string	"memo file path too long"
	.section	.rodata
	.align 8
.Lhrdbf_C3:
	.string	"memo table: the .dbt file next to the table cannot be opened"
	.section	.rodata
.Lhrdbf_C4:
	.string	"OS seek failed on the .dbt"
	.section	.rodata
	.align 8
.Lhrdbf_C5:
	.string	"the .dbt exceeds the 1 GiB limit"
	.align 8
.Lhrdbf_C6:
	.string	"out of memory snapshotting the .dbt"
	.section	.rodata
.Lhrdbf_C7:
	.string	"OS read failed on the .dbt"
	.text
	.p2align 4
	.type	hrdbf_local_load_memo, @function
hrdbf_local_load_memo:
.Lhrdbf_entry_hrdbf_local_load_memo:
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$4096, %rsp
	orq	$0, (%rsp)
	movq	$-1, %r9
	movzbl	(%rsi), %eax
	movq	%rdi, %rbp
	movq	%rsi, %r8
	movl	%edx, %ebx
	movq	%rsp, %rsi
	movq	$-1, %rdi
	xorl	%edx, %edx
	testb	%al, %al
	jne	.Lhrdbf_792
	jmp	.Lhrdbf_827
	.p2align 4,,10
	.p2align 3
.Lhrdbf_830:
	cmpb	$47, %al
	movzbl	1(%r8,%rdx), %eax
	leaq	1(%rdx), %rcx
	cmove	%r9, %rdi
	testb	%al, %al
	je	.Lhrdbf_828
.Lhrdbf_796:
	cmpq	$4091, %rcx
	je	.Lhrdbf_829
	movq	%rcx, %rdx
.Lhrdbf_792:
	movb	%al, (%rsi,%rdx)
	cmpb	$46, %al
	jne	.Lhrdbf_830
	movzbl	1(%r8,%rdx), %eax
	movq	%rdx, %rdi
	leaq	1(%rdx), %rcx
	testb	%al, %al
	jne	.Lhrdbf_796
.Lhrdbf_828:
	cmpq	$-1, %rdi
	je	.Lhrdbf_831
	leaq	1(%rdi), %r9
	leaq	2(%rdi), %r8
	leaq	3(%rdi), %rax
	leaq	4(%rdi), %rdx
.Lhrdbf_793:
	xorl	%r10d, %r10d
	cmpl	$1, %ebx
	movb	$46, (%rsp,%rdi)
	movq	$-100, %rdi
	movb	$100, (%rsp,%r9)
	movb	$98, (%rsp,%r8)
	movl	$257, %r8d
	movb	$116, (%rsp,%rax)
	movb	$0, (%rsp,%rdx)
	sbbq	%rdx, %rdx
	andq	$-2, %rdx
	addq	$524290, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_798:
	movq	%r8, %rax
	syscall
	movq	%rax, %r12
	cmpq	$-4, %rax
	je	.Lhrdbf_798
	testq	%rax, %rax
	js	.Lhrdbf_832
	movl	$8, %r8d
	xorl	%r14d, %r14d
	movl	$2, %edx
	movq	%r12, %rdi
	movq	%r8, %rax
	movq	%r14, %rsi
	syscall
	movq	%rax, %r13
	testq	%rax, %rax
	js	.Lhrdbf_801
	movq	%r8, %rax
	movq	%r14, %rdx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_801
	testq	%r13, %r13
	je	.Lhrdbf_833
	cmpq	$1073741824, %r13
	jg	.Lhrdbf_834
	movq	%r13, 32984(%rbp)
	xorl	%r9d, %r9d
	movq	%r14, %rdi
	movq	%r13, %rsi
	movl	$34, %r10d
	movl	$9, %eax
	movl	$3, %edx
	movq	$-1, %r8
	syscall
	cmpq	$-4095, %rax
	jnb	.Lhrdbf_835
	movq	%rax, 32976(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.Lhrdbf_805
	movq	32984(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%r13d, %r13d
	testq	%rdx, %rdx
	jne	.Lhrdbf_806
	jmp	.Lhrdbf_807
	.p2align 4,,10
	.p2align 3
.Lhrdbf_837:
	movq	32976(%rbp), %rsi
.Lhrdbf_806:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%r13, %rax
	movq	%r12, %rdi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_808
	testq	%rax, %rax
	jle	.Lhrdbf_836
	addq	%rax, %r8
.Lhrdbf_808:
	movq	32984(%rbp), %rdx
	cmpq	%rdx, %r8
	jb	.Lhrdbf_837
.Lhrdbf_807:
	testl	%ebx, %ebx
	jne	.Lhrdbf_838
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
	syscall
	addq	$4096, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_833:
	movl	$3, %eax
	movq	%r13, %rsi
	movq	%r13, %rdx
	syscall
	xorl	%eax, %eax
.Lhrdbf_791:
	addq	$4096, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_831:
	leaq	2(%rdx), %r9
	leaq	3(%rdx), %r8
	movq	%rcx, %rdi
	leaq	4(%rdx), %rax
	addq	$5, %rdx
	jmp	.Lhrdbf_793
	.p2align 4,,10
	.p2align 3
.Lhrdbf_835:
	movq	$0, 32976(%rbp)
.Lhrdbf_805:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	$0, 32984(%rbp)
	movq	%rdx, %rsi
	syscall
	movl	$.Lhrdbf_C6, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fset
	movl	$8, %eax
	jmp	.Lhrdbf_791
	.p2align 4,,10
	.p2align 3
.Lhrdbf_801:
	movq	%r13, %rdx
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C4, %esi
	call .Lhrdbf_entry_hrdbf_local_ferr
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
	syscall
	addq	$4096, %rsp
	movl	$7, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbf_829:
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C2, %esi
	call .Lhrdbf_entry_hrdbf_local_fset
	addq	$4096, %rsp
	movl	$4, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbf_836:
	movq	%rax, %rdx
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C7, %esi
	call .Lhrdbf_entry_hrdbf_local_ferr
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%r13, %rdx
	syscall
	addq	$4096, %rsp
	movl	$7, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbf_832:
	movq	%rax, %rdx
	movl	$.Lhrdbf_C3, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ferr
	movl	$7, %eax
	jmp	.Lhrdbf_791
.Lhrdbf_838:
	movq	%r12, 33016(%rbp)
	xorl	%eax, %eax
	movb	$1, 33024(%rbp)
	jmp	.Lhrdbf_791
.Lhrdbf_827:
	movl	$4, %edx
	movl	$3, %eax
	movl	$2, %r8d
	xorl	%edi, %edi
	movl	$1, %r9d
	jmp	.Lhrdbf_793
.Lhrdbf_834:
	movl	$3, %eax
	syscall
	movl	$.Lhrdbf_C5, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fset
	movl	$4, %eax
	jmp	.Lhrdbf_791
	.size	hrdbf_local_load_memo, .-hrdbf_local_load_memo
	.p2align 4
	.type	hrdbf_fmt_harbour.part.0, @function
hrdbf_fmt_harbour.part.0:
.Lhrdbf_entry_hrdbf_fmt_harbour.part.0:
	pushq	%r15
	movq	%xmm0, %r9
	pushq	%r14
	shrq	$52, %r9
	pushq	%r13
	andl	$2047, %r9d
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$2312, %rsp
	movl	%esi, 36(%rsp)
	movl	%edx, 16(%rsp)
	movq	%xmm0, 40(%rsp)
	cmpq	$2047, %r9
	je	.Lhrdbf_847
	movabs	$4503599627370495, %rax
	andq	40(%rsp), %rax
	movq	%rdi, %rbx
	movq	%rax, 8(%rsp)
	testq	%r9, %r9
	je	.Lhrdbf_1081
	btsq	$52, 8(%rsp)
	movq	8(%rsp), %rax
	movl	$2, %edi
	leal	-1075(%r9), %r15d
	subl	$735, %r9d
	movl	%eax, %ecx
	movl	%r9d, %r10d
	shrq	$32, %rax
.Lhrdbf_845:
	movl	%ecx, 48(%rsp)
	movl	$340, %esi
	xorl	%r8d, %r8d
	movl	%eax, 52(%rsp)
	movl	%edi, 336(%rsp)
	.p2align 4,,10
	.p2align 3
.Lhrdbf_850:
	leal	-1(%rdi), %eax
	leaq	48(%rsp), %rdx
	leaq	52(%rsp,%rax,4), %r11
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_851:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%r11, %rdx
	jne	.Lhrdbf_851
	testq	%rax, %rax
	je	.Lhrdbf_852
	movl	%edi, %edx
	movl	$1, %r8d
	addl	$1, %edi
	movl	%eax, 48(%rsp,%rdx,4)
.Lhrdbf_852:
	subl	$1, %esi
	jne	.Lhrdbf_850
	testb	%r8b, %r8b
	je	.Lhrdbf_854
	movl	%edi, 336(%rsp)
.Lhrdbf_854:
	movl	%r10d, %esi
	testl	%r9d, %r9d
	js	.Lhrdbf_855
	leaq	48(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	movl	336(%rsp), %eax
.Lhrdbf_856:
	xorl	%ebp, %ebp
	jmp	.Lhrdbf_860
	.p2align 4,,10
	.p2align 3
.Lhrdbf_861:
	cmpq	$80, %rbp
	je	.Lhrdbf_1082
	leaq	48(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_divmod_1e9
	movl	%eax, 1264(%rsp,%rbp,4)
	movl	336(%rsp), %eax
	addq	$1, %rbp
.Lhrdbf_860:
	movl	%ebp, %r8d
	cmpl	$1, %eax
	jne	.Lhrdbf_861
	movl	48(%rsp), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_861
	testl	%ebp, %ebp
	jne	.Lhrdbf_1083
	movl	16(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_846
	addl	$2, %eax
	cmpl	%eax, 36(%rsp)
	jnb	.Lhrdbf_1084
.Lhrdbf_847:
	xorl	%eax, %eax
.Lhrdbf_839:
	addq	$2312, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_1081:
	testq	%rax, %rax
	jne	.Lhrdbf_1085
	movl	16(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_846
	addl	$2, %eax
	cmpl	%eax, 36(%rsp)
	jb	.Lhrdbf_847
	movl	$11824, %ecx
	leaq	2(%rdi), %rdx
	movw	%cx, (%rdi)
	movl	16(%rsp), %edi
	leal	-1(%rdi), %ecx
	leaq	3(%rbx,%rcx), %rcx
.Lhrdbf_849:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_849
	jmp	.Lhrdbf_839
.Lhrdbf_846:
	movl	36(%rsp), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_847
	movb	$48, (%rbx)
	movl	$1, %eax
	jmp	.Lhrdbf_839
.Lhrdbf_1085:
	movq	8(%rsp), %rdx
	movl	$-734, %r10d
	movl	$-734, %r9d
	movl	$-1074, %r15d
	movl	%edx, %ecx
	shrq	$32, %rdx
	cmpq	$1, %rdx
	movl	%edx, %eax
	sbbl	%edi, %edi
	addl	$2, %edi
	testq	%rdx, %rdx
	movl	$0, %edx
	cmove	%edx, %eax
	jmp	.Lhrdbf_845
.Lhrdbf_855:
	negl	%esi
	leaq	48(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shr_round
	movl	%eax, %r8d
	movl	336(%rsp), %eax
	cmpl	$1, %r8d
	jbe	.Lhrdbf_856
	testl	%eax, %eax
	je	.Lhrdbf_955
	leal	-1(%rax), %edx
	movq	%rdi, %rsi
	leaq	52(%rsp,%rdx,4), %rdi
	movl	$1, %edx
.Lhrdbf_859:
	movl	(%rsi), %ecx
	addq	$4, %rsi
	addq	%rcx, %rdx
	movl	%edx, -4(%rsi)
	shrq	$32, %rdx
	cmpq	%rdi, %rsi
	jne	.Lhrdbf_859
	testq	%rdx, %rdx
	je	.Lhrdbf_856
	leal	1(%rax), %edx
.Lhrdbf_858:
	movl	$1, 48(%rsp,%rax,4)
	movl	%edx, %eax
	movl	%edx, 336(%rsp)
	jmp	.Lhrdbf_856
.Lhrdbf_1082:
	movl	$79, %r8d
.Lhrdbf_864:
	movl	%r8d, %eax
	movl	$1, %ecx
	movl	$3435973837, %r9d
	movl	1264(%rsp,%rax,4), %esi
.Lhrdbf_868:
	movl	%esi, %eax
	movl	%esi, %edx
	movl	%ecx, %r12d
	imulq	%r9, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %edi
	addl	%edi, %edi
	subl	%edi, %edx
	movl	%esi, %edi
	movl	%eax, %esi
	addl	$48, %edx
	movb	%dl, 959(%rsp,%rcx)
	addq	$1, %rcx
	cmpl	$9, %edi
	ja	.Lhrdbf_868
	leaq	1584(%rsp), %r13
	leal	-1(%r12), %ecx
	leaq	1585(%rsp), %rax
	movq	%rcx, %r11
	leal	-1(%r12,%r13), %esi
	addq	%rax, %rcx
	movq	%r13, %rax
	jmp	.Lhrdbf_870
.Lhrdbf_1086:
	movl	%esi, %edx
	subl	%eax, %edx
	movzbl	960(%rsp,%rdx), %edx
.Lhrdbf_870:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_1086
	testl	%r8d, %r8d
	je	.Lhrdbf_871
	leaq	1264(%rsp), %r14
	leal	-1(%r8), %eax
	movl	$3435973837, %r10d
	leaq	(%r14,%rax,4), %rbp
.Lhrdbf_873:
	movl	%r11d, %edi
	movl	0(%rbp), %edx
	addl	$9, %r11d
	movl	%r11d, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_872:
	movl	%edx, %eax
	movl	%ecx, %esi
	subl	$1, %ecx
	imulq	%r10, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %r9d
	addl	%r9d, %r9d
	subl	%r9d, %edx
	addl	$48, %edx
	movb	%dl, 1584(%rsp,%rsi)
	movl	%eax, %edx
	cmpl	%edi, %ecx
	jne	.Lhrdbf_872
	leaq	-4(%rbp), %rax
	cmpq	%r14, %rbp
	je	.Lhrdbf_1087
	movq	%rax, %rbp
	jmp	.Lhrdbf_873
.Lhrdbf_1087:
	leal	(%r8,%r8,8), %eax
	addl	%eax, %r12d
.Lhrdbf_871:
	leal	-341(%r12), %eax
	xorl	%r8d, %r8d
	movl	$340, %edi
	movl	%eax, 20(%rsp)
	movq	8(%rsp), %rax
	leaq	(%rax,%rax), %r14
	leaq	1(%r14), %rax
	movq	%rax, 352(%rsp)
	shrq	$32, %rax
	setne	%r8b
	xorl	%r9d, %r9d
	addl	$1, %r8d
	movl	%r8d, 640(%rsp)
	.p2align 4,,10
	.p2align 3
.Lhrdbf_875:
	leal	-1(%r8), %eax
	leaq	352(%rsp), %rcx
	leaq	356(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_876:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.Lhrdbf_876
	testq	%rax, %rax
	je	.Lhrdbf_877
	movl	%r8d, %edx
	movl	$1, %r9d
	addl	$1, %r8d
	movl	%eax, 352(%rsp,%rdx,4)
.Lhrdbf_877:
	subl	$1, %edi
	jne	.Lhrdbf_875
	testb	%r9b, %r9b
	je	.Lhrdbf_879
	movl	%r8d, 640(%rsp)
.Lhrdbf_879:
	leal	339(%r15), %ebp
	leaq	352(%rsp), %rdi
	movl	%ebp, %esi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	cmpl	$-1074, %r15d
	movabs	$4503599627370496, %rax
	setne	%r9b
	cmpq	%rax, 8(%rsp)
	sete	%al
	andb	%al, %r9b
	je	.Lhrdbf_880
	movl	$340, %r10d
	xorl	%ebp, %ebp
	movl	$2, %r11d
	movabs	$18014398509481983, %rax
	movq	%rax, 656(%rsp)
	leaq	656(%rsp), %rdi
	leaq	660(%rsp), %r8
	movl	$2, 944(%rsp)
	.p2align 4,,10
	.p2align 3
.Lhrdbf_881:
	leal	-1(%r11), %eax
	movq	%rdi, %rcx
	leaq	(%r8,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_882:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rsi, %rcx
	jne	.Lhrdbf_882
	testq	%rax, %rax
	je	.Lhrdbf_883
	movl	%r11d, %edx
	movl	%r9d, %ebp
	addl	$1, %r11d
	movl	%eax, 656(%rsp,%rdx,4)
.Lhrdbf_883:
	subl	$1, %r10d
	jne	.Lhrdbf_881
	testb	%bpl, %bpl
	je	.Lhrdbf_885
	movl	%r11d, 944(%rsp)
.Lhrdbf_885:
	leal	338(%r15), %esi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
.Lhrdbf_886:
	leaq	960(%rsp), %r8
	cmpl	$1, %r12d
	je	.Lhrdbf_923
	leal	1(%r12), %eax
	leaq	960(%rsp), %r8
	movq	%rbx, 24(%rsp)
	movl	$2, %r14d
	movl	%eax, 32(%rsp)
	leaq	1585(%rsp), %rbp
	movl	$1, %r15d
	movq	%r8, %rbx
.Lhrdbf_919:
	movl	%r15d, 4(%rsp)
	movq	%r13, %rdx
	xorl	%esi, %esi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_893:
	movzbl	(%rdx), %eax
	leaq	(%rsi,%rsi,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rsi
	cmpq	%rdx, %rbp
	jne	.Lhrdbf_893
	cmpb	$53, 0(%rbp)
	ja	.Lhrdbf_894
	je	.Lhrdbf_1088
.Lhrdbf_895:
	movl	32(%rsp), %r10d
	movq	%r10, %rcx
	subq	%r14, %rcx
	cmpq	$9, %rsi
	ja	.Lhrdbf_1089
.Lhrdbf_897:
	xorl	%edi, %edi
	movq	%rsi, 960(%rsp)
	shrq	$32, %rsi
	movl	%ecx, %r10d
	setne	%dil
	xorl	%r9d, %r9d
	xorl	%r11d, %r11d
	addl	$1, %edi
	movl	%edi, 1248(%rsp)
	testl	%ecx, %ecx
	je	.Lhrdbf_901
	.p2align 4,,10
	.p2align 3
.Lhrdbf_900:
	leal	-1(%rdi), %eax
	movq	%rbx, %rcx
	leaq	964(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_902:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.Lhrdbf_902
	testq	%rax, %rax
	je	.Lhrdbf_903
	movl	%edi, %edx
	movl	$1, %r11d
	addl	$1, %edi
	movl	%eax, 960(%rsp,%rdx,4)
.Lhrdbf_903:
	addl	$1, %r9d
	cmpl	%r10d, %r9d
	jne	.Lhrdbf_900
	testb	%r11b, %r11b
	je	.Lhrdbf_901
	movl	%edi, 1248(%rsp)
.Lhrdbf_901:
	movl	%r10d, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	movl	1248(%rsp), %esi
	cmpl	944(%rsp), %esi
	je	.Lhrdbf_906
	jnb	.Lhrdbf_907
	cmpl	640(%rsp), %esi
	jne	.Lhrdbf_908
	movl	$-1, %ecx
	leal	-1(%rsi), %eax
	jmp	.Lhrdbf_915
	.p2align 4,,10
	.p2align 3
.Lhrdbf_918:
	movl	%eax, %edx
	subl	$1, %eax
	movl	352(%rsp,%rdx,4), %edi
	cmpl	%edi, 960(%rsp,%rdx,4)
	jne	.Lhrdbf_1090
.Lhrdbf_915:
	cmpl	$-1, %eax
	jne	.Lhrdbf_918
.Lhrdbf_914:
	testb	$1, 8(%rsp)
	je	.Lhrdbf_1070
.Lhrdbf_908:
	movl	%r14d, %eax
	addq	$1, %r15
	addq	$1, %r14
	addq	$1, %rbp
	cmpl	$17, %eax
	ja	.Lhrdbf_1071
	cmpl	%r12d, %eax
	jb	.Lhrdbf_919
.Lhrdbf_1071:
	movq	%rbx, %r8
	movq	24(%rsp), %rbx
.Lhrdbf_923:
	movl	$17, %eax
	cmpl	%eax, %r12d
	cmovbe	%r12d, %eax
	movl	%eax, 4(%rsp)
.Lhrdbf_921:
	movl	4(%rsp), %edi
	xorl	%edx, %edx
	xorl	%esi, %esi
.Lhrdbf_924:
	movzbl	0(%r13,%rdx), %eax
	leaq	(%rsi,%rsi,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rsi
	cmpl	%edx, %edi
	ja	.Lhrdbf_924
	movl	4(%rsp), %eax
	cmpl	%r12d, %eax
	jnb	.Lhrdbf_925
	cmpb	$53, 1584(%rsp,%rax)
	ja	.Lhrdbf_926
	jne	.Lhrdbf_925
	testb	$1, %sil
	jne	.Lhrdbf_926
	movl	4(%rsp), %eax
	addl	$1, %eax
	cmpl	%r12d, %eax
	jb	.Lhrdbf_927
	jmp	.Lhrdbf_925
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1091:
	addq	$1, %rax
	cmpl	%eax, %r12d
	jbe	.Lhrdbf_925
.Lhrdbf_927:
	cmpb	$48, 0(%r13,%rax)
	je	.Lhrdbf_1091
.Lhrdbf_926:
	addq	$1, %rsi
.Lhrdbf_925:
	movabs	$-3689348814741910323, %r9
	xorl	%ecx, %ecx
.Lhrdbf_928:
	movq	%rsi, %rax
	movl	%ecx, %edi
	addq	$1, %r8
	addl	$1, %ecx
	mulq	%r9
	movq	%rsi, %rax
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %r10
	addq	%r10, %r10
	subq	%r10, %rax
	movq	%rsi, %r10
	movq	%rdx, %rsi
	addl	$48, %eax
	movb	%al, -1(%r8)
	cmpq	$9, %r10
	ja	.Lhrdbf_928
	cmpl	4(%rsp), %ecx
	jbe	.Lhrdbf_929
	leal	-340(%r12), %eax
	xorl	%ecx, %ecx
	movl	%eax, 20(%rsp)
	testl	%edi, %edi
	je	.Lhrdbf_933
	leal	-1(%rdi), %eax
	movl	%edi, %ecx
	movq	%rax, %rdx
	movzbl	960(%rsp,%rax), %eax
	movl	%edx, %edi
.Lhrdbf_929:
	xorl	%edx, %edx
	jmp	.Lhrdbf_931
.Lhrdbf_1092:
	movl	%edi, %eax
	subl	%edx, %eax
	movzbl	960(%rsp,%rax), %eax
.Lhrdbf_931:
	movb	%al, 0(%r13,%rdx)
	addq	$1, %rdx
	cmpl	%ecx, %edx
	jb	.Lhrdbf_1092
	cmpl	$1, %ecx
	jbe	.Lhrdbf_932
.Lhrdbf_1093:
	leal	-1(%rcx), %edx
	cmpb	$48, 1584(%rsp,%rdx)
	movq	%rdx, %rax
	jne	.Lhrdbf_932
	movl	%eax, %ecx
.Lhrdbf_933:
	cmpl	$1, %ecx
	ja	.Lhrdbf_1093
.Lhrdbf_932:
	movl	20(%rsp), %eax
	movl	16(%rsp), %edi
	movq	40(%rsp), %r8
	leal	1(%rax), %r9d
	movq	%rdi, %rsi
	movslq	%r9d, %rax
	shrq	$63, %r8
	addq	%rdi, %rax
	movl	%r8d, %edx
	testq	%rax, %rax
	jle	.Lhrdbf_1094
	movl	%ecx, %esi
	cmpq	%rsi, %rax
	jge	.Lhrdbf_938
	cmpb	$52, 1584(%rsp,%rax)
	movl	%eax, %ecx
	jbe	.Lhrdbf_944
	leal	-1(%rax), %esi
	movq	%rsi, %rax
	addq	%r13, %rsi
	subl	%esi, %eax
	jmp	.Lhrdbf_941
.Lhrdbf_940:
	movb	$48, (%rsi)
	leaq	-1(%rsi), %r10
	cmpq	%rsi, %r13
	je	.Lhrdbf_1095
	movq	%r10, %rsi
.Lhrdbf_941:
	movzbl	(%rsi), %r10d
	leal	(%rax,%rsi), %r11d
	cmpb	$57, %r10b
	je	.Lhrdbf_940
	movl	%r11d, %eax
	addl	$1, %r10d
	movb	%r10b, 1584(%rsp,%rax)
	jmp	.Lhrdbf_944
	.p2align 4,,10
	.p2align 3
.Lhrdbf_906:
	leal	-1(%rsi), %eax
	movl	%eax, %edx
	jmp	.Lhrdbf_911
	.p2align 4,,10
	.p2align 3
.Lhrdbf_913:
	movl	%edx, %ecx
	subl	$1, %edx
	movl	656(%rsp,%rcx,4), %edi
	cmpl	%edi, 960(%rsp,%rcx,4)
	jne	.Lhrdbf_1096
.Lhrdbf_911:
	cmpl	$-1, %edx
	jne	.Lhrdbf_913
	xorl	%ecx, %ecx
	cmpl	%esi, 640(%rsp)
	je	.Lhrdbf_915
	jmp	.Lhrdbf_914
.Lhrdbf_1088:
	testb	$1, %sil
	jne	.Lhrdbf_894
	cmpl	%r14d, %r12d
	jbe	.Lhrdbf_895
	movq	%r14, %rax
	jmp	.Lhrdbf_896
.Lhrdbf_1097:
	addq	$1, %rax
	cmpl	%eax, %r12d
	jbe	.Lhrdbf_895
.Lhrdbf_896:
	cmpb	$48, 0(%r13,%rax)
	je	.Lhrdbf_1097
.Lhrdbf_894:
	addq	$1, %rsi
	jmp	.Lhrdbf_895
.Lhrdbf_1089:
	movq	%rsi, %rdx
	movl	$1, %r9d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_898:
	movabs	$-3689348814741910323, %rax
	movq	%rdx, %rdi
	addl	$1, %r9d
	mulq	%rdx
	shrq	$3, %rdx
	cmpq	$99, %rdi
	ja	.Lhrdbf_898
	cmpl	%r9d, 4(%rsp)
	jnb	.Lhrdbf_897
	movabs	$-3689348814741910323, %rax
	movq	%r10, %rcx
	mulq	%rsi
	subq	%r15, %rcx
	movq	%rdx, %rsi
	shrq	$3, %rsi
	jmp	.Lhrdbf_897
.Lhrdbf_1096:
	jnb	.Lhrdbf_912
	movl	$-1, %ecx
	cmpl	640(%rsp), %esi
	je	.Lhrdbf_915
	jmp	.Lhrdbf_908
.Lhrdbf_1090:
	jnb	.Lhrdbf_917
	cmpl	$1, %ecx
	je	.Lhrdbf_1070
.Lhrdbf_917:
	testl	%ecx, %ecx
	jne	.Lhrdbf_908
	jmp	.Lhrdbf_914
.Lhrdbf_907:
	cmpl	640(%rsp), %esi
	jne	.Lhrdbf_1079
	movl	$1, %ecx
	leal	-1(%rsi), %eax
	jmp	.Lhrdbf_915
.Lhrdbf_1079:
	jnb	.Lhrdbf_908
.Lhrdbf_1070:
	movq	%rbx, %r8
	movq	24(%rsp), %rbx
	jmp	.Lhrdbf_921
.Lhrdbf_912:
	cmpl	640(%rsp), %esi
	jne	.Lhrdbf_1079
	movl	$1, %ecx
	jmp	.Lhrdbf_915
.Lhrdbf_1098:
	leal	-1(%rcx), %esi
	cmpb	$48, 1584(%rsp,%rsi)
	movq	%rsi, %rax
	jne	.Lhrdbf_1078
	movl	%eax, %ecx
.Lhrdbf_944:
	cmpl	$1, %ecx
	jne	.Lhrdbf_1098
.Lhrdbf_943:
	xorl	%eax, %eax
	movl	$0, %esi
	cmpb	$48, 1584(%rsp)
	movl	$1, %ecx
	cmovne	%r8, %rax
	cmove	%esi, %edx
	jmp	.Lhrdbf_936
	.p2align 4,,10
	.p2align 3
.Lhrdbf_880:
	subq	$1, %r14
	xorl	%r11d, %r11d
	movl	$340, %r10d
	movq	%r14, 656(%rsp)
	shrq	$32, %r14
	leaq	656(%rsp), %rdi
	leaq	660(%rsp), %r8
	setne	%r11b
	addl	$1, %r11d
	movl	%r11d, 944(%rsp)
	.p2align 4,,10
	.p2align 3
.Lhrdbf_888:
	leal	-1(%r11), %eax
	movq	%rdi, %rcx
	leaq	(%r8,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_889:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.Lhrdbf_889
	testq	%rax, %rax
	je	.Lhrdbf_890
	movl	%r11d, %edx
	movl	$1, %r9d
	addl	$1, %r11d
	movl	%eax, 656(%rsp,%rdx,4)
.Lhrdbf_890:
	subl	$1, %r10d
	jne	.Lhrdbf_888
	testb	%r9b, %r9b
	je	.Lhrdbf_892
	movl	%r11d, 944(%rsp)
.Lhrdbf_892:
	movl	%ebp, %esi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	jmp	.Lhrdbf_886
.Lhrdbf_938:
	cmpl	$1, %ecx
	je	.Lhrdbf_943
.Lhrdbf_1078:
	movq	%r8, %rax
.Lhrdbf_936:
	movl	20(%rsp), %r14d
	movl	$1, %r8d
	leal	1(%r14), %esi
	testl	%r14d, %r14d
	movslq	%esi, %rsi
	cmovs	%r8, %rsi
.Lhrdbf_945:
	movl	16(%rsp), %r8d
	leaq	1(%rdi,%rsi), %rdi
	testl	%r8d, %r8d
	cmovne	%rdi, %rsi
	movl	$400, %edi
	addq	%rsi, %rax
	movl	36(%rsp), %esi
	cmpq	%rdi, %rsi
	cmovg	%rdi, %rsi
	cmpq	%rsi, %rax
	jg	.Lhrdbf_847
	testl	%edx, %edx
	jne	.Lhrdbf_1099
	movq	%rbx, %rsi
	movl	$1, %eax
.Lhrdbf_947:
	movl	20(%rsp), %edi
	testl	%edi, %edi
	js	.Lhrdbf_948
	leal	1(%rdi), %eax
	xorl	%esi, %esi
	movslq	%eax, %r9
.Lhrdbf_950:
	leal	(%rdx,%rsi), %edi
	movl	$48, %r8d
	cmpl	%ecx, %esi
	jnb	.Lhrdbf_949
	movzbl	0(%r13,%rsi), %r8d
.Lhrdbf_949:
	addq	$1, %rsi
	movb	%r8b, (%rbx,%rdi)
	cmpq	%rsi, %r9
	jne	.Lhrdbf_950
	addl	%edx, %eax
.Lhrdbf_951:
	movl	16(%rsp), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_839
	movl	20(%rsp), %r14d
	movl	%eax, %edx
	leal	1(%rax), %edi
	leal	1(%rax,%r10), %r10d
	movb	$46, (%rbx,%rdx)
	movl	%edi, %edx
	leal	1(%r14), %esi
	subl	%eax, %r14d
	movslq	%esi, %rsi
	movl	%r14d, %r9d
	jmp	.Lhrdbf_953
.Lhrdbf_973:
	movl	%eax, %edx
.Lhrdbf_953:
	movl	$48, %r8d
	testq	%rsi, %rsi
	js	.Lhrdbf_952
	leal	(%r9,%rdx), %eax
	cmpl	%ecx, %eax
	jnb	.Lhrdbf_952
	movzbl	0(%r13,%rsi), %r8d
.Lhrdbf_952:
	leal	1(%rdx), %eax
	movb	%r8b, (%rbx,%rdx)
	addq	$1, %rsi
	cmpl	%r10d, %eax
	jne	.Lhrdbf_973
	movl	16(%rsp), %eax
	addl	%edi, %eax
	jmp	.Lhrdbf_839
.Lhrdbf_1094:
	jne	.Lhrdbf_935
	cmpb	$52, 1584(%rsp)
	jbe	.Lhrdbf_935
	negl	%esi
	movb	$49, 1584(%rsp)
	movq	%r8, %rax
	movl	$1, %ecx
	movl	%esi, 20(%rsp)
	jmp	.Lhrdbf_936
.Lhrdbf_935:
	xorl	%edx, %edx
	xorl	%eax, %eax
	movl	$1, %esi
	movl	$1, %ecx
	movb	$48, 1584(%rsp)
	movl	$0, 20(%rsp)
	jmp	.Lhrdbf_945
.Lhrdbf_1099:
	movb	$45, (%rbx)
	leaq	1(%rbx), %rsi
	movl	$2, %eax
	jmp	.Lhrdbf_947
.Lhrdbf_1083:
	subl	$1, %r8d
	jmp	.Lhrdbf_864
.Lhrdbf_1084:
	movl	16(%rsp), %edi
	movl	$11824, %edx
	movw	%dx, (%rbx)
	leaq	2(%rbx), %rdx
	leal	-1(%rdi), %ecx
	leaq	3(%rbx,%rcx), %rcx
.Lhrdbf_867:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.Lhrdbf_867
	jmp	.Lhrdbf_839
.Lhrdbf_948:
	movb	$48, (%rsi)
	jmp	.Lhrdbf_951
.Lhrdbf_955:
	movl	$1, %edx
	jmp	.Lhrdbf_858
.Lhrdbf_1095:
	movb	$49, 1584(%rsp)
	movl	%r9d, 20(%rsp)
	jmp	.Lhrdbf_944
	.size	hrdbf_fmt_harbour.part.0, .-hrdbf_fmt_harbour.part.0
	.p2align 4
	.type	hrdbf_local_ddec, @function
hrdbf_local_ddec:
.Lhrdbf_entry_hrdbf_local_ddec:
	subq	$56, %rsp
	xorl	%r8d, %r8d
	movabs	$-3689348814741910323, %r9
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1101:
	movq	%rsi, %rax
	movq	%rsi, %rcx
	mulq	%r9
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %rcx
	movl	%r8d, %eax
	addl	$1, %r8d
	addl	$48, %ecx
	movb	%cl, 16(%rsp,%rax)
	movq	%rsi, %rax
	movq	%rdx, %rsi
	cmpq	$9, %rax
	jbe	.Lhrdbf_1111
	cmpl	$19, %r8d
	jbe	.Lhrdbf_1101
.Lhrdbf_1111:
	leaq	32800(%rdi), %r10
	leaq	32959(%rdi), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1109:
	movb	%cl, 14(%rsp)
	leal	-1(%r8), %r9d
	movq	%r10, %rax
	movb	$0, 15(%rsp)
	jmp	.Lhrdbf_1103
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1105:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_1104
.Lhrdbf_1103:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_1105
	leaq	14(%rsp), %rdx
	cmpq	%rsi, %rax
	jb	.Lhrdbf_1106
	jmp	.Lhrdbf_1104
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1107:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %rdi
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_1104
	movzbl	1(%rdx), %ecx
	movq	%rdi, %rdx
.Lhrdbf_1106:
	testb	%cl, %cl
	jne	.Lhrdbf_1107
.Lhrdbf_1104:
	movb	$0, (%rax)
	testl	%r9d, %r9d
	je	.Lhrdbf_1100
	leal	-2(%r8), %eax
	movl	%r9d, %r8d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.Lhrdbf_1109
.Lhrdbf_1100:
	addq	$56, %rsp
	ret
	.size	hrdbf_local_ddec, .-hrdbf_local_ddec
	.p2align 4
	.type	hrdbf_local_dname, @function
hrdbf_local_dname:
.Lhrdbf_entry_hrdbf_local_dname:
	xorl	%r8d, %r8d
	movl	$63, %r9d
	leaq	32959(%rdi), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1119:
	movl	%r8d, %eax
	movzbl	(%rsi,%rax), %ecx
	testb	%cl, %cl
	je	.Lhrdbf_1118
	leal	-32(%rcx), %eax
	cmpb	$95, %al
	leaq	32800(%rdi), %rax
	cmovnb	%r9d, %ecx
	jmp	.Lhrdbf_1121
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1123:
	addq	$1, %rax
	cmpq	%rax, %rdx
	jbe	.Lhrdbf_1122
.Lhrdbf_1121:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_1123
	cmpq	%rdx, %rax
	jnb	.Lhrdbf_1122
	movb	%cl, (%rax)
	addq	$1, %rax
.Lhrdbf_1122:
	addl	$1, %r8d
	movb	$0, (%rax)
	cmpl	$11, %r8d
	jne	.Lhrdbf_1119
.Lhrdbf_1118:
	ret
	.size	hrdbf_local_dname, .-hrdbf_local_dname
	.section	.rodata
.Lhrdbf_C8:
	.string	"0123456789ABCDEF"
	.text
	.p2align 4
	.type	hrdbf_local_dhex, @function
hrdbf_local_dhex:
.Lhrdbf_entry_hrdbf_local_dhex:
	movl	%esi, %eax
	subq	$16, %rsp
	shrl	$4, %eax
	movb	$0, 15(%rsp)
	movzbl	.Lhrdbf_C8(%rax), %ecx
	leaq	32800(%rdi), %rax
	addq	$32959, %rdi
	movq	%rax, %rdx
	movb	%cl, 14(%rsp)
	jmp	.Lhrdbf_1128
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1130:
	addq	$1, %rdx
	cmpq	%rdi, %rdx
	jnb	.Lhrdbf_1129
.Lhrdbf_1128:
	cmpb	$0, (%rdx)
	jne	.Lhrdbf_1130
	leaq	14(%rsp), %r8
	cmpq	%rdi, %rdx
	jb	.Lhrdbf_1131
	jmp	.Lhrdbf_1129
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1133:
	movb	%cl, (%rdx)
	addq	$1, %rdx
	leaq	1(%r8), %r9
	cmpq	%rdi, %rdx
	jnb	.Lhrdbf_1129
	movzbl	1(%r8), %ecx
	movq	%r9, %r8
.Lhrdbf_1131:
	testb	%cl, %cl
	jne	.Lhrdbf_1133
.Lhrdbf_1129:
	andl	$15, %esi
	movb	$0, (%rdx)
	movzbl	.Lhrdbf_C8(%rsi), %edx
	movb	%dl, 14(%rsp)
	jmp	.Lhrdbf_1135
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1137:
	addq	$1, %rax
	cmpq	%rdi, %rax
	jnb	.Lhrdbf_1136
.Lhrdbf_1135:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_1137
	leaq	14(%rsp), %rdx
	cmpq	%rdi, %rax
	jb	.Lhrdbf_1138
	jmp	.Lhrdbf_1136
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1139:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rdi, %rax
	jnb	.Lhrdbf_1136
.Lhrdbf_1138:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.Lhrdbf_1139
.Lhrdbf_1136:
	movb	$0, (%rax)
	addq	$16, %rsp
	ret
	.size	hrdbf_local_dhex, .-hrdbf_local_dhex
	.p2align 4
	.globl	hrdbf_close
	.type	hrdbf_close, @function
hrdbf_close:
.Lhrdbf_entry_hrdbf_close:
	endbr64
	movq	$0, (%rdi)
	movq	$0, 8(%rdi)
	movl	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movq	$0, 48(%rdi)
	movq	$0, 56(%rdi)
	movl	$16842752, 36(%rdi)
	movb	$0, 40(%rdi)
	ret
	.size	hrdbf_close, .-hrdbf_close
	.p2align 4
	.globl	hrdbf_top
	.type	hrdbf_top, @function
hrdbf_top:
.Lhrdbf_entry_hrdbf_top:
	endbr64
	cmpb	$0, 40(%rdi)
	movl	$6, %eax
	je	.Lhrdbf_1148
	movl	16(%rdi), %eax
	movq	$1, 24(%rdi)
	testl	%eax, %eax
	sete	%al
	movb	%al, 39(%rdi)
	movb	%al, 38(%rdi)
	xorl	%eax, %eax
.Lhrdbf_1148:
	ret
	.size	hrdbf_top, .-hrdbf_top
	.p2align 4
	.globl	hrdbf_skip
	.type	hrdbf_skip, @function
hrdbf_skip:
.Lhrdbf_entry_hrdbf_skip:
	endbr64
	cmpb	$0, 40(%rdi)
	movq	%rdi, %rax
	movl	$6, %r8d
	je	.Lhrdbf_1151
	xorl	%r8d, %r8d
	testq	%rsi, %rsi
	je	.Lhrdbf_1151
	movb	$0, 38(%rdi)
	movq	24(%rdi), %rdx
	jle	.Lhrdbf_1153
	movl	16(%rdi), %ecx
	movq	%rcx, %r8
	movq	%rcx, %rdi
	addq	$1, %rcx
	subq	%rdx, %r8
	addq	%rsi, %rdx
	addq	$1, %r8
	cmpq	%rsi, %r8
	cmovnb	%rdx, %rcx
	movq	%rcx, 24(%rax)
.Lhrdbf_1155:
	movl	$1, %edx
	testl	%edi, %edi
	jne	.Lhrdbf_1165
	movb	%dl, 39(%rax)
	xorl	%r8d, %r8d
.Lhrdbf_1151:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1153:
	movq	%rsi, %rcx
	negq	%rcx
	cmpq	%rcx, %rdx
	ja	.Lhrdbf_1156
	xorl	%edx, %edx
	movq	$1, 24(%rdi)
	xorl	%r8d, %r8d
	movb	$1, 38(%rdi)
	movb	%dl, 39(%rax)
	jmp	.Lhrdbf_1151
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1165:
	cmpq	%rdi, 24(%rax)
	seta	%dl
	xorl	%r8d, %r8d
	movb	%dl, 39(%rax)
	jmp	.Lhrdbf_1151
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1156:
	addq	%rsi, %rdx
	movq	%rdx, 24(%rdi)
	movl	16(%rdi), %edi
	jmp	.Lhrdbf_1155
	.size	hrdbf_skip, .-hrdbf_skip
	.p2align 4
	.globl	hrdbf_get
	.type	hrdbf_get, @function
hrdbf_get:
.Lhrdbf_entry_hrdbf_get:
	endbr64
	movl	$85, %eax
	movb	$0, 56(%rdx)
	movl	$6, %r8d
	movw	%ax, (%rdx)
	movb	$0, 2(%rdx)
	movq	$0, 8(%rdx)
	movq	$0, 16(%rdx)
	movl	$0, 40(%rdx)
	movq	$0, 64(%rdx)
	movb	$0, 24(%rdx)
	movq	$0x000000000, 32(%rdx)
	movq	$0, 48(%rdx)
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_1291
	testl	%esi, %esi
	je	.Lhrdbf_1292
	movq	%rdx, %rcx
	movzwl	36(%rdi), %edx
	movq	%rdi, %rax
	cmpl	%esi, %edx
	jb	.Lhrdbf_1292
	subl	$1, %esi
	salq	$4, %rsi
	addq	%rdi, %rsi
	movzbl	75(%rsi), %edi
	movb	%dil, (%rcx)
	movzbl	76(%rsi), %r9d
	movb	%r9b, 1(%rcx)
	movzbl	77(%rsi), %r8d
	movb	%r8b, 2(%rcx)
	movq	24(%rax), %rdx
	movl	16(%rax), %r10d
	cmpq	%r10, %rdx
	ja	.Lhrdbf_1292
	movzwl	34(%rax), %r10d
	subq	$1, %rdx
	movzwl	78(%rsi), %esi
	imulq	%r10, %rdx
	movzwl	32(%rax), %r10d
	addq	%r10, %rsi
	addq	%rsi, %rdx
	addq	(%rax), %rdx
	cmpb	$67, %dil
	je	.Lhrdbf_1294
	movl	%edi, %esi
	andl	$-9, %esi
	cmpb	$70, %sil
	je	.Lhrdbf_1295
	movzbl	(%rdx), %esi
	cmpb	$77, %dil
	je	.Lhrdbf_1296
	cmpb	$68, %dil
	je	.Lhrdbf_1297
	cmpb	$4, %r9b
	jne	.Lhrdbf_1199
	cmpb	$73, %dil
	je	.Lhrdbf_1298
.Lhrdbf_1201:
	cmpb	$66, %dil
	je	.Lhrdbf_1299
	subl	$61, %edi
	cmpb	$23, %dil
	jbe	.Lhrdbf_1300
.Lhrdbf_1212:
	movl	%esi, %eax
	andl	$-33, %eax
	cmpb	$84, %al
	je	.Lhrdbf_1213
	cmpb	$89, %al
	je	.Lhrdbf_1213
	movl	%esi, %eax
	andl	$-9, %eax
	cmpb	$102, %al
	je	.Lhrdbf_1292
	leal	-32(%rsi), %ecx
	movl	$5, %r8d
	cmpb	$46, %cl
	ja	.Lhrdbf_1291
	movabs	$-70645769568258, %rax
	sarq	%cl, %rax
	testb	$1, %al
	jne	.Lhrdbf_1291
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1292:
	xorl	%r8d, %r8d
.Lhrdbf_1291:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1199:
	cmpb	$73, %dil
	jne	.Lhrdbf_1201
	movq	(%rdx), %rax
	testb	%r8b, %r8b
	movl	$20, %edx
	movq	%rax, 16(%rcx)
	leal	21(%r8), %eax
	cmove	%edx, %eax
	xorl	%r8d, %r8d
	movb	%al, 1(%rcx)
	jmp	.Lhrdbf_1291
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1294:
	movq	%rdx, 8(%rcx)
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1291
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1300:
	movq	$-8388618, %rax
	btq	%rdi, %rax
	jc	.Lhrdbf_1212
	movl	(%rdx), %eax
	movl	4(%rdx), %edx
	xorl	%r8d, %r8d
	salq	$32, %rax
	orq	%rdx, %rax
	movq	%rax, 48(%rcx)
	jmp	.Lhrdbf_1291
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1295:
	movzbl	%r9b, %esi
	xorl	%eax, %eax
	testl	%esi, %esi
	je	.Lhrdbf_1292
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	jmp	.Lhrdbf_1171
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1173:
	leal	1(%rax), %r9d
	addq	$1, %rax
	cmpl	%eax, %esi
	jbe	.Lhrdbf_1172
.Lhrdbf_1171:
	movzbl	(%rdx,%rax), %edi
	movl	%eax, %r9d
	cmpb	$32, %dil
	je	.Lhrdbf_1173
	jmp	.Lhrdbf_1174
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1220:
	movl	%eax, %esi
.Lhrdbf_1174:
	cmpl	%esi, %r9d
	jnb	.Lhrdbf_1172
	leal	-1(%rsi), %r10d
	cmpb	$32, (%rdx,%r10)
	movq	%r10, %rax
	je	.Lhrdbf_1220
	leal	-43(%rdi), %r10d
	andl	$253, %r10d
	je	.Lhrdbf_1216
	movabs	$9223372036854775807, %rbx
	xorl	%ebp, %ebp
.Lhrdbf_1217:
	movl	%r9d, %esi
	subl	%r9d, %eax
	xorl	%r12d, %r12d
	xorl	%r9d, %r9d
	leaq	1(%rdx,%rsi), %r11
	leaq	(%rdx,%rsi), %rdi
	xorl	%r10d, %r10d
	xorl	%edx, %edx
	movabs	$-3689348814741910323, %r13
	addq	%rax, %r11
	jmp	.Lhrdbf_1179
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1302:
	testl	%r10d, %r10d
	jne	.Lhrdbf_1246
	movl	$1, %r10d
.Lhrdbf_1177:
	addq	$1, %rdi
	cmpq	%rdi, %r11
	je	.Lhrdbf_1301
.Lhrdbf_1179:
	movzbl	(%rdi), %eax
	movq	%rax, %rsi
	cmpb	$46, %al
	je	.Lhrdbf_1302
.Lhrdbf_1246:
	subl	$48, %eax
	cmpl	$9, %eax
	ja	.Lhrdbf_1228
	movl	%eax, %r14d
	movq	%rbx, %rdx
	subq	%r14, %rdx
	movq	%rdx, %rax
	mulq	%r13
	shrq	$3, %rdx
	cmpq	%r9, %rdx
	jb	.Lhrdbf_1231
	leaq	(%r9,%r9,4), %rax
	movl	$1, %edx
	leaq	-48(%rsi,%rax,2), %r9
	testl	%r10d, %r10d
	je	.Lhrdbf_1177
	addl	$1, %r12d
	movl	%r10d, %edx
	jmp	.Lhrdbf_1177
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1299:
	movsd	(%rdx), %xmm2
	movapd	%xmm2, %xmm0
	testl	%r8d, %r8d
	je	.Lhrdbf_1204
	movsd	.Lhrdbf_C0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1205:
	mulsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%r8d, %eax
	jne	.Lhrdbf_1205
.Lhrdbf_1204:
	comisd	.Lhrdbf_C10(%rip), %xmm0
	movb	$20, 1(%rcx)
	ja	.Lhrdbf_1206
	movsd	.Lhrdbf_C11(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_1206
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_1303
	addsd	.Lhrdbf_C12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rax
.Lhrdbf_1211:
	movq	%rax, 16(%rcx)
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1291
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1213:
	movb	$1, 56(%rcx)
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1291
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1206:
	movb	$1, 24(%rcx)
	xorl	%r8d, %r8d
	movsd	%xmm2, 32(%rcx)
	jmp	.Lhrdbf_1291
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1172:
	cmpl	%esi, %r9d
	je	.Lhrdbf_1168
	movabs	$9223372036854775807, %rbx
	movl	%r9d, %eax
	xorl	%ebp, %ebp
	movzbl	(%rdx,%rax), %edi
	leal	-43(%rdi), %eax
	testb	$-3, %al
	jne	.Lhrdbf_1176
.Lhrdbf_1216:
	movabs	$-9223372036854775808, %rbx
	xorl	%ebp, %ebp
	addl	$1, %r9d
	movabs	$9223372036854775807, %rax
	cmpb	$45, %dil
	cmovne	%rax, %rbx
	sete	%bpl
.Lhrdbf_1176:
	cmpl	%esi, %r9d
	jnb	.Lhrdbf_1228
	leal	-1(%rsi), %eax
	jmp	.Lhrdbf_1217
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1168:
	xorl	%r8d, %r8d
.Lhrdbf_1166:
	popq	%rbx
	movl	%r8d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1296:
	xorl	%r8d, %r8d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1186:
	movzbl	(%rdx,%r8), %esi
	movl	%r8d, %edi
	cmpb	$32, %sil
	jne	.Lhrdbf_1304
	addq	$1, %r8
	cmpq	$10, %r8
	jne	.Lhrdbf_1186
	jmp	.Lhrdbf_1292
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1297:
	leaq	8(%rdx), %rsi
	movq	%rdx, %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1196:
	cmpb	$32, (%rax)
	jne	.Lhrdbf_1236
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.Lhrdbf_1196
	jmp	.Lhrdbf_1292
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1301:
	testl	%edx, %edx
	je	.Lhrdbf_1228
	movzbl	%r8b, %esi
	movl	$5, %r8d
	cmpl	%r12d, %esi
	jb	.Lhrdbf_1166
	leal	1(%r12), %eax
	jbe	.Lhrdbf_1180
	movabs	$922337203685477580, %rdi
	cmpq	%rdi, %r9
	jbe	.Lhrdbf_1181
	jmp	.Lhrdbf_1231
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1182:
	cmpq	%rdi, %r9
	ja	.Lhrdbf_1231
.Lhrdbf_1181:
	leaq	(%r9,%r9,4), %r9
	movl	%eax, %edx
	addl	$1, %eax
	addq	%r9, %r9
	cmpl	%edx, %esi
	jne	.Lhrdbf_1182
	testl	%ebp, %ebp
	jne	.Lhrdbf_1215
.Lhrdbf_1184:
	movq	%r9, %rax
.Lhrdbf_1185:
	movq	%rax, 16(%rcx)
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1166
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1231:
	movl	$4, %r8d
	jmp	.Lhrdbf_1166
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1228:
	movl	$5, %r8d
	jmp	.Lhrdbf_1166
.Lhrdbf_1298:
	movslq	(%rdx), %rax
	testb	%r8b, %r8b
	movl	$10, %edx
	movq	%rax, 16(%rcx)
	leal	11(%r8), %eax
	cmove	%edx, %eax
	xorl	%r8d, %r8d
	movb	%al, 1(%rcx)
	jmp	.Lhrdbf_1291
.Lhrdbf_1236:
	xorl	%edi, %edi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1195:
	movzbl	(%rdx), %eax
	leal	-48(%rax), %r8d
	cmpb	$9, %r8b
	ja	.Lhrdbf_1237
	leal	(%rdi,%rdi,4), %edi
	addq	$1, %rdx
	leal	-48(%rax,%rdi,2), %edi
	cmpq	%rsi, %rdx
	jne	.Lhrdbf_1195
	movl	%edi, %esi
	movl	%edi, %r9d
	imulq	$1374389535, %rsi, %rdx
	shrq	$37, %rdx
	movl	%edx, %eax
	imulq	$1374389535, %rax, %rax
	shrq	$37, %rax
	imull	$100, %eax, %r8d
	movl	%edx, %eax
	imull	$100, %edx, %edx
	subl	%r8d, %eax
	movl	$5, %r8d
	subl	%edx, %r9d
	leal	-1(%rax), %edx
	cmpl	$11, %edx
	ja	.Lhrdbf_1291
	cmpl	$9999, %edi
	jbe	.Lhrdbf_1291
	testl	%r9d, %r9d
	je	.Lhrdbf_1291
	movzbl	hrdbf_local_days.1(%rdx), %r10d
	cmpl	$2, %eax
	je	.Lhrdbf_1305
.Lhrdbf_1197:
	movl	$5, %r8d
	cmpl	%r10d, %r9d
	ja	.Lhrdbf_1291
	movl	%edi, 40(%rcx)
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1291
.Lhrdbf_1304:
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1190
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1306:
	subl	$48, %esi
	leaq	(%r8,%r8,4), %r8
	addl	$1, %edi
	movslq	%esi, %rsi
	leaq	(%rsi,%r8,2), %r8
	cmpl	$10, %edi
	je	.Lhrdbf_1189
	movl	%edi, %esi
	movzbl	(%rdx,%rsi), %esi
.Lhrdbf_1190:
	leal	-48(%rsi), %r9d
	cmpb	$9, %r9b
	jbe	.Lhrdbf_1306
.Lhrdbf_1237:
	movl	$5, %r8d
	jmp	.Lhrdbf_1291
.Lhrdbf_1189:
	testq	%r8, %r8
	je	.Lhrdbf_1292
	movq	56(%rax), %rdx
	movq	%rdx, %rsi
	shrq	$9, %rsi
	cmpq	%rsi, %r8
	ja	.Lhrdbf_1292
	salq	$9, %r8
	cmpq	%r8, %rdx
	jbe	.Lhrdbf_1292
	movq	48(%rax), %rsi
	movq	%r8, %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1191:
	cmpb	$26, (%rsi,%rax)
	je	.Lhrdbf_1192
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_1191
.Lhrdbf_1192:
	addq	%r8, %rsi
	subq	%r8, %rax
	xorl	%r8d, %r8d
	movq	%rsi, 8(%rcx)
	movq	%rax, 64(%rcx)
	jmp	.Lhrdbf_1291
.Lhrdbf_1303:
	subsd	.Lhrdbf_C12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rax
	jmp	.Lhrdbf_1211
.Lhrdbf_1305:
	movl	$3518437209, %eax
	imulq	%rax, %rsi
	shrq	$45, %rsi
	testb	$3, %sil
	jne	.Lhrdbf_1197
	movl	$100, %r8d
	movl	%esi, %eax
	xorl	%edx, %edx
	divl	%r8d
	testl	%edx, %edx
	jne	.Lhrdbf_1198
	movl	$400, %r8d
	movl	%esi, %eax
	xorl	%edx, %edx
	divl	%r8d
	testl	%edx, %edx
	jne	.Lhrdbf_1197
.Lhrdbf_1198:
	addl	$1, %r10d
	jmp	.Lhrdbf_1197
.Lhrdbf_1180:
	testl	%ebp, %ebp
	je	.Lhrdbf_1184
	movl	$1, %edx
	movq	%r9, %rax
	salq	$63, %rdx
	cmpq	%rdx, %r9
	je	.Lhrdbf_1185
.Lhrdbf_1215:
	movq	%r9, %rax
	negq	%rax
	jmp	.Lhrdbf_1185
	.size	hrdbf_get, .-hrdbf_get
	.p2align 4
	.globl	hrdbf_deleted
	.type	hrdbf_deleted, @function
hrdbf_deleted:
.Lhrdbf_entry_hrdbf_deleted:
	endbr64
	cmpb	$0, 40(%rdi)
	movl	$6, %eax
	je	.Lhrdbf_1307
	movq	24(%rdi), %rax
	movl	16(%rdi), %ecx
	xorl	%edx, %edx
	cmpq	%rcx, %rax
	ja	.Lhrdbf_1309
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	(%rdi), %rax
	cmpb	$42, (%rax,%rdx)
	sete	%dl
.Lhrdbf_1309:
	movb	%dl, (%rsi)
	xorl	%eax, %eax
.Lhrdbf_1307:
	ret
	.size	hrdbf_deleted, .-hrdbf_deleted
	.section	.rodata
	.align 8
.Lhrdbf_C13:
	.string	"' numeric content overflows int64"
	.align 8
.Lhrdbf_C14:
	.string	"' content is not valid for its type"
	.align 8
.Lhrdbf_C15:
	.string	"file has fewer than the 33 header bytes"
	.section	.rodata
.Lhrdbf_C16:
	.string	"version byte 0x"
	.section	.rodata
	.align 8
.Lhrdbf_C17:
	.string	" is not 0x03 (dBASE III table without memo; 0x83/0xF5 carry a memo file)"
	.section	.rodata
.Lhrdbf_C18:
	.string	"implausible header length "
.Lhrdbf_C19:
	.string	" or record length "
.Lhrdbf_C20:
	.string	" for file size "
.Lhrdbf_C21:
	.string	"field descriptor "
	.section	.rodata
	.align 8
.Lhrdbf_C22:
	.string	" truncated before end of header"
	.align 8
.Lhrdbf_C23:
	.string	"more than 2046 field descriptors"
	.section	.rodata
.Lhrdbf_C24:
	.string	" has an empty name"
.Lhrdbf_C25:
	.string	"field '"
.Lhrdbf_C26:
	.string	"' has zero width"
.Lhrdbf_C27:
	.string	"C field '"
.Lhrdbf_C28:
	.string	"' declares decimals"
.Lhrdbf_C29:
	.string	"N field '"
.Lhrdbf_C30:
	.string	"' width "
.Lhrdbf_C31:
	.string	" / decimals "
.Lhrdbf_C32:
	.string	" outside supported range"
.Lhrdbf_C33:
	.string	"F field '"
.Lhrdbf_C34:
	.string	"L field '"
	.section	.rodata
	.align 8
.Lhrdbf_C35:
	.string	"' width must be 1 with no decimals"
	.section	.rodata
.Lhrdbf_C36:
	.string	"D field '"
	.section	.rodata
	.align 8
.Lhrdbf_C37:
	.string	"' width must be 8 with no decimals"
	.section	.rodata
.Lhrdbf_C38:
	.string	"M field '"
	.section	.rodata
	.align 8
.Lhrdbf_C39:
	.string	"' width must be 10 with no decimals"
	.section	.rodata
.Lhrdbf_C40:
	.string	"I field '"
	.section	.rodata
	.align 8
.Lhrdbf_C41:
	.string	"' width must be 4 or 8 with no more than 17 decimals (binary integer)"
	.section	.rodata
.Lhrdbf_C42:
	.string	"B field '"
	.section	.rodata
	.align 8
.Lhrdbf_C43:
	.string	"' width must be 8 with no more than 17 decimals (IEEE double)"
	.section	.rodata
.Lhrdbf_C44:
	.string	"timestamp field '"
	.section	.rodata
	.align 8
.Lhrdbf_C45:
	.string	"' width must be 8 (Julian day plus milliseconds)"
	.align 8
.Lhrdbf_C46:
	.string	"modification stamp must have width 8, decimals 0 and flag 4"
	.section	.rodata
.Lhrdbf_C47:
	.string	"' has unsupported type '"
	.section	.rodata
	.align 8
.Lhrdbf_C48:
	.string	"' (only C/N/D/L/F/I/B/@/T/=, no memo)"
	.align 8
.Lhrdbf_C49:
	.string	"field widths exceed the 65535 record limit"
	.align 8
.Lhrdbf_C50:
	.string	"field descriptors not terminated by 0x0D"
	.section	.rodata
.Lhrdbf_C51:
	.string	"table declares no fields"
	.section	.rodata
	.align 8
.Lhrdbf_C52:
	.string	"field widths plus delete flag sum to "
	.section	.rodata
.Lhrdbf_C53:
	.string	" but header record length is "
	.section	.rodata
	.align 8
.Lhrdbf_C54:
	.string	"nonzero byte between field descriptors and header end"
	.section	.rodata
.Lhrdbf_C55:
	.string	"header record count "
.Lhrdbf_C56:
	.string	" exceeds the "
.Lhrdbf_C57:
	.string	" records physically present"
	.section	.rodata
	.align 8
.Lhrdbf_C58:
	.string	"unexpected trailing bytes after the last record (no 0x1A terminator)"
	.section	.rodata
.Lhrdbf_C59:
	.string	"record "
.Lhrdbf_C60:
	.string	" has delete flag 0x"
.Lhrdbf_C61:
	.string	" (expected space or '*')"
.Lhrdbf_C62:
	.string	" field '"
	.section	.rodata
	.align 8
.Lhrdbf_C63:
	.string	" (logical byte must be T/F/Y/N/?/space)"
	.section	.rodata
.Lhrdbf_C64:
	.string	" inside a deleted record"
.Lhrdbf_C65:
	.string	"duplicate field name '"
.Lhrdbf_C66:
	.string	"'"
	.text
	.p2align 4
	.globl	hrdbf_open_memo
	.type	hrdbf_open_memo, @function
hrdbf_open_memo:
.Lhrdbf_entry_hrdbf_open_memo:
	endbr64
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movq	%rdi, %rbp
	pushq	%rbx
	subq	$168, %rsp
	movb	$0, 32800(%rdi)
	movq	%r8, (%rsp)
	movb	$0, hrdbf_open_tmp+32800(%rip)
	movq	$0, (%rdi)
	movq	$0, 8(%rdi)
	movl	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movl	$16842752, 36(%rdi)
	movb	$0, 40(%rdi)
	movq	$0, 48(%rdi)
	movq	$0, 56(%rdi)
	movq	$0, hrdbf_open_tmp(%rip)
	movq	$0, hrdbf_open_tmp+8(%rip)
	movl	$0, hrdbf_open_tmp+16(%rip)
	movq	$0, hrdbf_open_tmp+24(%rip)
	movq	$0, hrdbf_open_tmp+48(%rip)
	movq	$0, hrdbf_open_tmp+56(%rip)
	movl	$16842752, hrdbf_open_tmp+36(%rip)
	movb	$0, hrdbf_open_tmp+40(%rip)
	cmpq	$32, %rdx
	jbe	.Lhrdbf_1427
	movzbl	(%rsi), %eax
	movq	%rsi, %rbx
	movq	%rdx, %r12
	movq	%rcx, %r13
	cmpb	$3, %al
	je	.Lhrdbf_1315
	testq	%rcx, %rcx
	je	.Lhrdbf_1371
	cmpb	$-125, %al
	jne	.Lhrdbf_1371
.Lhrdbf_1315:
	movq	(%rsp), %rax
	movq	%r13, hrdbf_open_tmp+48(%rip)
	movq	%rax, hrdbf_open_tmp+56(%rip)
	movzwl	8(%rbx), %r14d
	movw	%r14w, hrdbf_open_tmp+32(%rip)
	movzwl	10(%rbx), %edi
	movw	%di, hrdbf_open_tmp+34(%rip)
	movl	4(%rbx), %eax
	movw	%di, 22(%rsp)
	movl	%edi, 24(%rsp)
	movl	%eax, 16(%rsp)
	movl	%eax, hrdbf_open_tmp+16(%rip)
	cmpw	$32, %r14w
	jbe	.Lhrdbf_1317
	movzwl	%r14w, %eax
	movq	%rax, 8(%rsp)
	cmpq	%r12, %rax
	ja	.Lhrdbf_1317
	testl	%edi, %edi
	je	.Lhrdbf_1317
	movq	8(%rsp), %rax
	movw	%r14w, 48(%rsp)
	movl	$1, %edi
	leaq	32(%rbx), %r9
	movq	%rbx, 56(%rsp)
	subq	$32, %rax
	movq	%r12, 64(%rsp)
	movl	%edi, %r12d
	andq	$-32, %rax
	movq	%r13, 40(%rsp)
	addq	$32, %rax
	movq	%rax, 32(%rsp)
	movl	$32, %eax
	movq	%rax, %r13
.Lhrdbf_1352:
	cmpb	$13, (%r9)
	je	.Lhrdbf_1428
	cmpq	32(%rsp), %r13
	je	.Lhrdbf_1429
	movzwl	hrdbf_open_tmp+36(%rip), %r14d
	cmpw	$2046, %r14w
	je	.Lhrdbf_1430
	leal	1(%r14), %edx
	movq	%r14, %r8
	movzwl	%r14w, %r15d
	xorl	%eax, %eax
	movw	%dx, hrdbf_open_tmp+36(%rip)
	salq	$4, %r8
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1325:
	movzbl	(%r9,%rax), %ecx
	movb	%cl, hrdbf_open_tmp+64(%r8,%rax)
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_1325
	movq	%r15, %rax
	salq	$4, %rax
	movzbl	hrdbf_open_tmp+64(%rax), %r11d
	testb	%r11b, %r11b
	je	.Lhrdbf_1326
	movzwl	%dx, %eax
	cmpw	$1, %dx
	jbe	.Lhrdbf_1327
	leal	-1(%rax), %r10d
	leaq	hrdbf_open_tmp+65(%r8), %rbx
	xorl	%esi, %esi
	salq	$4, %r10
	leaq	hrdbf_open_tmp+75(%r8), %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1328:
	movq	%rbx, %rax
	movl	%r11d, %edx
	jmp	.Lhrdbf_1331
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1432:
	movzbl	(%rax), %edx
	addq	$1, %rax
.Lhrdbf_1331:
	movq	%rax, %rcx
	subq	%r8, %rcx
	cmpb	%dl, -1(%rcx,%rsi)
	jne	.Lhrdbf_1431
	cmpq	%rdi, %rax
	jne	.Lhrdbf_1432
	movl	$.Lhrdbf_C65, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C66, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1312
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1317:
	movl	$.Lhrdbf_C18, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movzwl	hrdbf_open_tmp+32(%rip), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C19, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzwl	hrdbf_open_tmp+34(%rip), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C20, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movq	%r12, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$1, %eax
.Lhrdbf_1312:
	addq	$168, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1431:
	addq	$16, %rsi
	cmpq	%r10, %rsi
	jne	.Lhrdbf_1328
.Lhrdbf_1327:
	movq	%r15, %rax
	movzbl	11(%r9), %edx
	salq	$4, %rax
	leaq	hrdbf_open_tmp+64(%rax), %rcx
	movb	%dl, 11(%rcx)
	movzbl	16(%r9), %eax
	movb	%al, 12(%rcx)
	movzbl	17(%r9), %esi
	movw	%r12w, 14(%rcx)
	movb	%sil, 13(%rcx)
	testb	%al, %al
	je	.Lhrdbf_1433
	cmpb	$67, %dl
	je	.Lhrdbf_1434
	cmpb	$78, %dl
	je	.Lhrdbf_1435
	cmpb	$70, %dl
	je	.Lhrdbf_1436
	cmpb	$76, %dl
	je	.Lhrdbf_1437
	cmpb	$68, %dl
	je	.Lhrdbf_1438
	cmpq	$0, 40(%rsp)
	je	.Lhrdbf_1341
	cmpb	$77, %dl
	je	.Lhrdbf_1439
.Lhrdbf_1341:
	cmpb	$73, %dl
	je	.Lhrdbf_1440
	cmpb	$66, %dl
	je	.Lhrdbf_1441
	cmpb	$64, %dl
	je	.Lhrdbf_1376
	cmpb	$84, %dl
	je	.Lhrdbf_1376
	cmpb	$61, %dl
	jne	.Lhrdbf_1348
	salq	$4, %r15
	cmpw	$8, hrdbf_open_tmp+76(%r15)
	jne	.Lhrdbf_1349
	cmpb	$4, 18(%r9)
	je	.Lhrdbf_1334
.Lhrdbf_1349:
	movl	$.Lhrdbf_C46, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1312
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1427:
	movl	$.Lhrdbf_C15, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1312
.Lhrdbf_1371:
	movl	$.Lhrdbf_C16, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movzbl	(%rbx), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dhex
	movl	$.Lhrdbf_C17, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$2, %eax
	jmp	.Lhrdbf_1312
.Lhrdbf_1434:
	testb	%sil, %sil
	jne	.Lhrdbf_1442
.Lhrdbf_1334:
	addl	%eax, %r12d
	cmpl	$65535, %r12d
	ja	.Lhrdbf_1443
	addq	$32, %r13
	addq	$32, %r9
	cmpq	%r13, 8(%rsp)
	ja	.Lhrdbf_1352
	movl	$.Lhrdbf_C50, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1312
.Lhrdbf_1437:
	cmpw	$1, 12(%rcx)
	je	.Lhrdbf_1334
	movl	$.Lhrdbf_C34, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C35, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1312
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1435:
	cmpb	%sil, %al
	jbe	.Lhrdbf_1372
	cmpb	$17, %sil
	jbe	.Lhrdbf_1334
.Lhrdbf_1372:
	movl	$.Lhrdbf_C29, %esi
.Lhrdbf_1426:
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C30, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movq	%r15, %rax
	movq	%rbp, %rdi
	salq	$4, %rax
	movzbl	hrdbf_open_tmp+76(%rax), %esi
	leaq	hrdbf_open_tmp+64(%rax), %r11
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C31, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzbl	13(%r11), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C32, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$4, %eax
	jmp	.Lhrdbf_1312
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1436:
	cmpb	%sil, %al
	jbe	.Lhrdbf_1373
	cmpb	$17, %sil
	jbe	.Lhrdbf_1334
.Lhrdbf_1373:
	movl	$.Lhrdbf_C33, %esi
	jmp	.Lhrdbf_1426
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1438:
	cmpw	$8, 12(%rcx)
	je	.Lhrdbf_1334
	movl	$.Lhrdbf_C36, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C37, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1312
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1429:
	movl	$.Lhrdbf_C21, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	movq	%rbp, %rdi
	leaq	1(%rax), %rsi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C22, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1312
.Lhrdbf_1430:
	movl	$.Lhrdbf_C23, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$4, %eax
	jmp	.Lhrdbf_1312
.Lhrdbf_1428:
	movzwl	hrdbf_open_tmp+36(%rip), %r10d
	movl	%r12d, %ecx
	movq	%r13, %rax
	movzwl	48(%rsp), %r14d
	movq	56(%rsp), %rbx
	movq	64(%rsp), %r12
	movq	40(%rsp), %r13
	testw	%r10w, %r10w
	je	.Lhrdbf_1444
	addq	$1, %rax
	cmpl	%ecx, 24(%rsp)
	je	.Lhrdbf_1354
	jmp	.Lhrdbf_1445
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1355:
	addq	$1, %rax
	cmpb	$0, -1(%rbx,%rax)
	jne	.Lhrdbf_1446
.Lhrdbf_1354:
	cmpq	%rax, 8(%rsp)
	ja	.Lhrdbf_1355
	movl	%ecx, %r11d
	movq	%r12, %rax
	xorl	%edx, %edx
	subq	8(%rsp), %rax
	divq	%r11
	movl	16(%rsp), %r9d
	cmpq	%rax, %r9
	ja	.Lhrdbf_1447
	movq	%r9, %rax
	imulq	%r11, %rax
	addq	8(%rsp), %rax
	cmpq	%rax, %r12
	je	.Lhrdbf_1357
	movq	%r12, %rdx
	subq	%rax, %rdx
	cmpq	$1, %rdx
	jne	.Lhrdbf_1358
	cmpb	$26, (%rbx,%rax)
	je	.Lhrdbf_1357
.Lhrdbf_1358:
	movl	$.Lhrdbf_C58, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1312
.Lhrdbf_1326:
	movl	$.Lhrdbf_C21, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movzwl	hrdbf_open_tmp+36(%rip), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C24, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1312
.Lhrdbf_1440:
	leal	-4(%rax), %edx
	andl	$251, %edx
	jne	.Lhrdbf_1374
	cmpb	$17, %sil
	jbe	.Lhrdbf_1334
.Lhrdbf_1374:
	movl	$.Lhrdbf_C40, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C41, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1312
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1433:
	movl	$.Lhrdbf_C25, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	%r14, %rax
	movq	%rbp, %rdi
	salq	$4, %rax
	leaq	hrdbf_open_tmp+64(%rax), %rsi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C26, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1312
.Lhrdbf_1376:
	cmpb	$8, %al
	je	.Lhrdbf_1334
	movl	$.Lhrdbf_C44, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C45, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1312
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1441:
	cmpb	$8, %al
	jne	.Lhrdbf_1375
	cmpb	$17, %sil
	jbe	.Lhrdbf_1334
.Lhrdbf_1375:
	movl	$.Lhrdbf_C42, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C43, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1312
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1439:
	cmpw	$10, 12(%rcx)
	je	.Lhrdbf_1334
	movl	$.Lhrdbf_C38, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C39, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1312
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1446:
	movl	$.Lhrdbf_C54, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1312
.Lhrdbf_1443:
	movl	$.Lhrdbf_C49, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$4, %eax
	jmp	.Lhrdbf_1312
.Lhrdbf_1442:
	movl	$.Lhrdbf_C27, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	%r14, %rax
	movq	%rbp, %rdi
	salq	$4, %rax
	leaq	hrdbf_open_tmp+64(%rax), %rsi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C28, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$3, %eax
	jmp	.Lhrdbf_1312
.Lhrdbf_1445:
	movl	$.Lhrdbf_C52, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	%ecx, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C53, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzwl	hrdbf_open_tmp+34(%rip), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$1, %eax
	jmp	.Lhrdbf_1312
.Lhrdbf_1444:
	movl	$.Lhrdbf_C51, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1312
.Lhrdbf_1348:
	movl	$.Lhrdbf_C25, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	%rbp, %rdi
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C47, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movq	%r15, %rax
	leaq	80(%rsp), %rsi
	movq	%rbp, %rdi
	salq	$4, %rax
	movb	$0, 81(%rsp)
	movzbl	hrdbf_open_tmp+75(%rax), %eax
	leal	-32(%rax), %edx
	cmpb	$95, %dl
	movl	$63, %edx
	cmovnb	%edx, %eax
	movb	%al, 80(%rsp)
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$.Lhrdbf_C48, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$3, %eax
	jmp	.Lhrdbf_1312
.Lhrdbf_1357:
	movq	8(%rsp), %rax
	cmpl	$0, 16(%rsp)
	movq	%rbx, hrdbf_open_tmp(%rip)
	sete	%cl
	xorl	%r8d, %r8d
	movq	%r12, hrdbf_open_tmp+8(%rip)
	addq	%rbx, %rax
	movb	$1, hrdbf_open_tmp+40(%rip)
	movq	%rax, 24(%rsp)
	movzwl	%r10w, %eax
	movq	$1, hrdbf_open_tmp+24(%rip)
	movb	%cl, hrdbf_open_tmp+39(%rip)
	movb	%cl, hrdbf_open_tmp+38(%rip)
	movl	%eax, 32(%rsp)
	testq	%r9, %r9
	je	.Lhrdbf_1367
	movb	%cl, 40(%rsp)
	movl	%r10d, %r15d
	xchgq	%r11, %r13
	movq	%r12, %r10
	movq	%r9, %r12
	movq	%rbx, %r9
	movq	%r8, %rbx
	movq	%rbp, %r8
.Lhrdbf_1366:
	movq	24(%rsp), %rax
	addq	$1, %rbx
	movzbl	(%rax), %eax
	movb	%al, 8(%rsp)
	cmpb	$32, %al
	je	.Lhrdbf_1361
	cmpb	$42, %al
	jne	.Lhrdbf_1448
.Lhrdbf_1361:
	movl	$1, %esi
	movq	%rbx, hrdbf_open_tmp+24(%rip)
	movq	%rbx, %rbp
	movl	%esi, %ebx
	jmp	.Lhrdbf_1365
.Lhrdbf_1362:
	addl	$1, %ebx
	cmpl	32(%rsp), %ebx
	ja	.Lhrdbf_1449
.Lhrdbf_1365:
	leaq	80(%rsp), %rdx
	movl	%ebx, %esi
	movl	$hrdbf_open_tmp, %edi
	movq	%r11, 72(%rsp)
	movq	%r10, 64(%rsp)
	movq	%r9, 56(%rsp)
	movq	%r8, 48(%rsp)
	call .Lhrdbf_entry_hrdbf_get
	movq	48(%rsp), %r8
	movq	56(%rsp), %r9
	testl	%eax, %eax
	movq	64(%rsp), %r10
	movq	72(%rsp), %r11
	je	.Lhrdbf_1362
	xchgq	%rbp, %r8
	movl	$.Lhrdbf_C59, %esi
	movl	%eax, (%rsp)
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	%r8, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C62, %esi
	movq	%rbp, %rdi
	leal	-1(%rbx), %r10d
	call .Lhrdbf_entry_hrdbf_local_dcat
	leal	3(%rbx), %esi
	movq	%rbp, %rdi
	salq	$4, %rsi
	addq	$hrdbf_open_tmp, %rsi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	(%rsp), %eax
	movl	$.Lhrdbf_C14, %edx
	movl	$.Lhrdbf_C13, %esi
	cmpl	$4, %eax
	cmovne	%rdx, %rsi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	%r10d, %edx
	movl	(%rsp), %eax
	salq	$4, %rdx
	cmpb	$76, hrdbf_open_tmp+75(%rdx)
	je	.Lhrdbf_1450
.Lhrdbf_1364:
	cmpb	$42, 8(%rsp)
	jne	.Lhrdbf_1312
	movl	$.Lhrdbf_C64, %esi
	movq	%rbp, %rdi
	movl	%eax, (%rsp)
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	(%rsp), %eax
	jmp	.Lhrdbf_1312
.Lhrdbf_1449:
	addq	%r13, 24(%rsp)
	movq	%rbp, %rbx
	cmpq	%rbp, %r12
	jne	.Lhrdbf_1366
	movzbl	40(%rsp), %ecx
	movq	%r10, %r12
	movq	%r8, %rbp
	movq	%r9, %rbx
	movl	%r15d, %r10d
	movq	%r11, %r13
.Lhrdbf_1367:
	movl	16(%rsp), %eax
	movw	%r14w, 32(%rbp)
	movq	$1, hrdbf_open_tmp+24(%rip)
	movl	%eax, 16(%rbp)
	movzwl	22(%rsp), %eax
	movq	%rbx, 0(%rbp)
	movw	%ax, 34(%rbp)
	movq	(%rsp), %rax
	movq	%r12, 8(%rbp)
	movq	$1, 24(%rbp)
	movq	%r13, 48(%rbp)
	movw	%r10w, 36(%rbp)
	movzwl	hrdbf_open_tmp+36(%rip), %esi
	movb	%cl, 38(%rbp)
	movb	%cl, 39(%rbp)
	xorl	%ecx, %ecx
	movq	%rax, 56(%rbp)
	movl	$75, %eax
.Lhrdbf_1360:
	cmpl	%ecx, %esi
	jbe	.Lhrdbf_1451
	leaq	-11(%rax), %rdx
.Lhrdbf_1368:
	movzbl	hrdbf_open_tmp(%rdx), %edi
	movb	%dil, 0(%rbp,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1368
	movzbl	hrdbf_open_tmp(%rax), %edx
	addl	$1, %ecx
	movb	%dl, 0(%rbp,%rax)
	movzbl	hrdbf_open_tmp+1(%rax), %edx
	movb	%dl, 1(%rbp,%rax)
	movzbl	hrdbf_open_tmp+2(%rax), %edx
	movb	%dl, 2(%rbp,%rax)
	movzwl	hrdbf_open_tmp+3(%rax), %edx
	movw	%dx, 3(%rbp,%rax)
	addq	$16, %rax
	jmp	.Lhrdbf_1360
.Lhrdbf_1447:
	movl	$.Lhrdbf_C55, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	hrdbf_open_tmp+16(%rip), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C56, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzwl	hrdbf_open_tmp+32(%rip), %edx
	movq	%r12, %rax
	movq	%rbp, %rdi
	movzwl	hrdbf_open_tmp+34(%rip), %ecx
	subq	%rdx, %rax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, %rsi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C57, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1312
.Lhrdbf_1451:
	movb	$1, 40(%rbp)
	xorl	%eax, %eax
	jmp	.Lhrdbf_1312
.Lhrdbf_1448:
	movq	%r8, %rdi
	movl	$.Lhrdbf_C59, %esi
	movq	%r8, %rbp
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	%r8, %rdi
	movq	%rbx, %rsi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C60, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzbl	8(%rsp), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dhex
	movl	$.Lhrdbf_C61, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$5, %eax
	jmp	.Lhrdbf_1312
.Lhrdbf_1450:
	movl	$.Lhrdbf_C63, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	(%rsp), %eax
	jmp	.Lhrdbf_1364
	.size	hrdbf_open_memo, .-hrdbf_open_memo
	.p2align 4
	.globl	hrdbf_open
	.type	hrdbf_open, @function
hrdbf_open:
.Lhrdbf_entry_hrdbf_open:
	endbr64
	xorl	%r8d, %r8d
	xorl	%ecx, %ecx
	jmp .Lhrdbf_entry_hrdbf_open_memo
	.size	hrdbf_open, .-hrdbf_open
	.p2align 4
	.globl	hrv_date
	.type	hrv_date, @function
hrv_date:
.Lhrdbf_entry_hrv_date:
	endbr64
	movl	%edi, %edx
	movl	$11, %eax
	ret
	.size	hrv_date, .-hrv_date
	.p2align 4
	.globl	hrv_number
	.type	hrv_number, @function
hrv_number:
.Lhrdbf_entry_hrv_number:
	endbr64
	movl	%edx, %edx
	movl	%esi, %esi
	salq	$8, %rdx
	salq	$16, %rsi
	orq	%rsi, %rdx
	movq	%rdx, %rax
	movq	%rdi, %rdx
	orq	$12, %rax
	ret
	.size	hrv_number, .-hrv_number
	.p2align 4
	.globl	hrv_validate
	.type	hrv_validate, @function
hrv_validate:
.Lhrdbf_entry_hrv_validate:
	endbr64
	movzbl	%dil, %edx
	cmpb	$12, %dil
	jbe	.Lhrdbf_1473
	movl	$4, %eax
	cmpl	$17, %edx
	jne	.Lhrdbf_1455
.Lhrdbf_1473:
	cmpl	$12, %edx
	je	.Lhrdbf_1480
	cmpl	$5, %edx
	je	.Lhrdbf_1459
	shrq	$8, %rdi
	movl	$4, %eax
	jne	.Lhrdbf_1481
	xorl	%eax, %eax
	cmpl	$11, %edx
	jne	.Lhrdbf_1455
	movl	$4, %eax
	cmpq	$99991231, %rsi
	ja	.Lhrdbf_1455
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_1455
	movabs	$3777893186295716171, %rdx
	movq	%rsi, %rax
	mulq	%rdx
	movl	$4, %eax
	movq	%rdx, %rcx
	shrq	$11, %rcx
	leal	-1(%rcx), %edx
	cmpl	$9998, %edx
	ja	.Lhrdbf_1455
	movabs	$2951479051793528259, %r8
	movq	%rsi, %rax
	shrq	$2, %rax
	mulq	%r8
	movq	%rdx, %rdi
	shrq	$4, %rdx
	movq	%rdx, %rax
	shrq	$2, %rdi
	mulq	%r8
	movq	%rdi, %r8
	movq	%rdx, %rax
	andq	$-4, %rdx
	shrq	$2, %rax
	addq	%rdx, %rax
	leaq	(%rax,%rax,4), %rax
	salq	$2, %rax
	subq	%rax, %r8
	leaq	(%rdi,%rdi,4), %rax
	leaq	(%rax,%rax,4), %rax
	leal	-1(%r8), %edx
	salq	$2, %rax
	subq	%rax, %rsi
	je	.Lhrdbf_1472
	cmpl	$11, %edx
	ja	.Lhrdbf_1472
	movl	hrdbf_local_days.0(,%rdx,4), %eax
	cmpl	$2, %r8d
	je	.Lhrdbf_1482
.Lhrdbf_1461:
	cmpl	%esi, %eax
	setb	%al
	movzbl	%al, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1480:
	movq	%rdi, %rcx
	movl	$4, %eax
	shrq	$32, %rcx
	jne	.Lhrdbf_1455
	movq	%rdi, %rdx
	shrq	$16, %rdx
	jne	.Lhrdbf_1483
.Lhrdbf_1455:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1459:
	movabs	$-9223372036854775803, %rax
	cmpq	%rax, %rdi
	setne	%al
	shrq	$63, %rdi
	andl	%edi, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1483:
	testb	$-1, %dh
	jne	.Lhrdbf_1455
	movl	%edi, %eax
	movzbl	%ah, %edi
	cmpl	$17, %edi
	seta	%al
	cmpl	%edi, %edx
	setbe	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1481:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1472:
	movl	$4, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1482:
	testb	$3, %cl
	jne	.Lhrdbf_1461
	imull	$-1030792151, %ecx, %ecx
	movl	%ecx, %edx
	rorl	$2, %edx
	cmpl	$42949672, %edx
	jbe	.Lhrdbf_1462
	addl	$1, %eax
	jmp	.Lhrdbf_1461
.Lhrdbf_1462:
	rorl	$4, %ecx
	cmpl	$10737419, %ecx
	adcl	$0, %eax
	jmp	.Lhrdbf_1461
	.size	hrv_validate, .-hrv_validate
	.p2align 4
	.globl	hrv_valtype
	.type	hrv_valtype, @function
hrv_valtype:
.Lhrdbf_entry_hrv_valtype:
	endbr64
	movzbl	%dil, %edx
	movl	$63, %eax
	cmpb	$17, %dil
	ja	.Lhrdbf_1484
	movzbl	hrdbf_local_CSWTCH.750(%rdx), %eax
.Lhrdbf_1484:
	ret
	.size	hrv_valtype, .-hrv_valtype
	.p2align 4
	.globl	hrv_i64
	.type	hrv_i64, @function
hrv_i64:
.Lhrdbf_entry_hrv_i64:
	endbr64
	movq	%rdi, %r9
	movq	%rsi, %r10
	movq	%rdx, %r11
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1487
	movzbl	%r9b, %edx
	cmpb	$12, %r9b
	je	.Lhrdbf_1497
	testl	%edx, %edx
	je	.Lhrdbf_1490
	cmpl	$9, %edx
	je	.Lhrdbf_1490
	movl	$1, %eax
.Lhrdbf_1487:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1497:
	testl	$65280, %r9d
	jne	.Lhrdbf_1498
.Lhrdbf_1490:
	movq	%r10, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1498:
	movl	$2, %eax
	ret
	.size	hrv_i64, .-hrv_i64
	.p2align 4
	.globl	hrv_equal
	.type	hrv_equal, @function
hrv_equal:
.Lhrdbf_entry_hrv_equal:
	endbr64
	pushq	%r13
	movq	%rdi, %r9
	movq	%rsi, %r10
	movq	%rdx, %r11
	pushq	%r12
	pushq	%rbp
	movq	%rcx, %rbp
	pushq	%rbx
	movq	%r8, %rbx
	subq	$40, %rsp
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1499
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1499
	movzbl	%r9b, %r13d
	movzbl	%r11b, %r12d
	cmpb	$11, %r9b
	jne	.Lhrdbf_1501
	cmpl	$11, %r12d
	jne	.Lhrdbf_1501
.Lhrdbf_1512:
	xorl	%edx, %edx
	cmpq	%rbp, %r10
	sete	%dl
	movl	%edx, (%rbx)
.Lhrdbf_1499:
	addq	$40, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1501:
	cmpl	$1, %r13d
	je	.Lhrdbf_1515
	cmpl	$1, %r12d
	je	.Lhrdbf_1515
	cmpl	$3, %r13d
	jne	.Lhrdbf_1504
	cmpl	$3, %r12d
	jne	.Lhrdbf_1504
	testq	%r10, %r10
	sete	%dl
	testq	%rbp, %rbp
	setne	%cl
	xorl	%ecx, %edx
	movzbl	%dl, %edx
	movl	%edx, (%rbx)
	jmp	.Lhrdbf_1499
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1515:
	xorl	%edx, %edx
	cmpl	%r13d, %r12d
	sete	%dl
	movl	%edx, (%rbx)
	jmp	.Lhrdbf_1499
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1504:
	movq	%r9, %rdi
	movq	%r10, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1508
	cmpl	$12, %r13d
	je	.Lhrdbf_1538
	testl	%r13d, %r13d
	je	.Lhrdbf_1507
	cmpl	$9, %r13d
	jne	.Lhrdbf_1508
.Lhrdbf_1507:
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1508
	cmpl	$12, %r12d
	je	.Lhrdbf_1539
	testl	%r12d, %r12d
	je	.Lhrdbf_1512
	cmpl	$9, %r12d
	je	.Lhrdbf_1512
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1508:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r10, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	je	.Lhrdbf_1540
.Lhrdbf_1514:
	movl	$1, %eax
	jmp	.Lhrdbf_1499
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1538:
	testl	$65280, %r9d
	je	.Lhrdbf_1507
	jmp	.Lhrdbf_1508
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1540:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbf_1514
	xorl	%edx, %edx
	movsd	16(%rsp), %xmm0
	ucomisd	24(%rsp), %xmm0
	setnp	%dl
	cmovne	%eax, %edx
	movl	%edx, (%rbx)
	jmp	.Lhrdbf_1499
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1539:
	testl	$65280, %r11d
	je	.Lhrdbf_1512
	jmp	.Lhrdbf_1508
	.size	hrv_equal, .-hrv_equal
	.p2align 4
	.globl	hrv_compare
	.type	hrv_compare, @function
hrv_compare:
.Lhrdbf_entry_hrv_compare:
	endbr64
	pushq	%r12
	movq	%rdi, %r9
	movq	%rsi, %r12
	movq	%rdx, %r10
	pushq	%rbp
	movq	%r8, %r11
	movq	%rcx, %rbp
	subq	$40, %rsp
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1541
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	je	.Lhrdbf_1562
.Lhrdbf_1541:
	addq	$40, %rsp
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1562:
	movq	%r9, %rdi
	movq	%r12, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1543
	movzbl	%r9b, %eax
	cmpb	$12, %r9b
	je	.Lhrdbf_1563
	testl	%eax, %eax
	je	.Lhrdbf_1545
	cmpl	$9, %eax
	je	.Lhrdbf_1545
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1543:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r12, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	je	.Lhrdbf_1564
.Lhrdbf_1551:
	addq	$40, %rsp
	movl	$1, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1564:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbf_1551
	movsd	16(%rsp), %xmm1
	movsd	24(%rsp), %xmm0
	movq	$-1, %rdx
	comisd	%xmm1, %xmm0
	ja	.Lhrdbf_1552
	xorl	%edx, %edx
	comisd	%xmm0, %xmm1
	seta	%dl
.Lhrdbf_1552:
	movq	%rdx, (%r11)
	jmp	.Lhrdbf_1541
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1563:
	testl	$65280, %r9d
	jne	.Lhrdbf_1543
.Lhrdbf_1545:
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1543
	movzbl	%r10b, %edx
	cmpb	$12, %r10b
	je	.Lhrdbf_1565
	testl	%edx, %edx
	je	.Lhrdbf_1548
	cmpl	$9, %edx
	jne	.Lhrdbf_1543
.Lhrdbf_1548:
	xorl	%edx, %edx
	cmpq	%rbp, %r12
	movq	$-1, %rcx
	setg	%dl
	cmovl	%rcx, %rdx
	movq	%rdx, (%r11)
	jmp	.Lhrdbf_1541
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1565:
	testl	$65280, %r10d
	je	.Lhrdbf_1548
	jmp	.Lhrdbf_1543
	.size	hrv_compare, .-hrv_compare
	.p2align 4
	.globl	hrv_empty
	.type	hrv_empty, @function
hrv_empty:
.Lhrdbf_entry_hrv_empty:
	endbr64
	movq	%rdi, %r9
	movq	%rsi, %r10
	movq	%rdx, %r11
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1566
	movzbl	%r9b, %ecx
	cmpb	$17, %r9b
	ja	.Lhrdbf_1570
	movl	$1, %edx
	salq	%cl, %rdx
	testl	$137737, %edx
	jne	.Lhrdbf_1568
	cmpl	$1, %ecx
	je	.Lhrdbf_1571
.Lhrdbf_1570:
	movl	$1, %eax
.Lhrdbf_1566:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1568:
	xorl	%edx, %edx
	testq	%r10, %r10
	sete	%dl
	movl	%edx, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1571:
	movl	$1, (%r11)
	ret
	.size	hrv_empty, .-hrv_empty
	.p2align 4
	.globl	hrv_render
	.type	hrv_render, @function
hrv_render:
.Lhrdbf_entry_hrv_render:
	endbr64
	pushq	%r14
	movq	%rdi, %r10
	movq	%rsi, %r11
	movq	%rdx, %r9
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movq	%r8, %rbp
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$32, %rsp
	call .Lhrdbf_entry_hrv_validate
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.Lhrdbf_1572
	movq	%r11, %rcx
	movzbl	%r10b, %eax
	cmpb	$11, %r10b
	je	.Lhrdbf_1619
	cmpl	$12, %eax
	jne	.Lhrdbf_1598
	movl	%r10d, %r14d
	movl	%r10d, %eax
	negq	%rcx
	movl	$1, %esi
	shrl	$16, %r14d
	testq	%r11, %r11
	movzbl	%ah, %eax
	movabs	$-3689348814741910323, %r13
	cmovns	%r11, %rcx
	movl	%eax, %r10d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1580:
	movq	%rcx, %rax
	movq	%rcx, %rdi
	movl	%esi, %r12d
	mulq	%r13
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %rdi
	movq	%rcx, %rax
	movq	%rdx, %rcx
	addl	$48, %edi
	movb	%dil, -1(%rsp,%rsi)
	addq	$1, %rsi
	cmpq	$9, %rax
	ja	.Lhrdbf_1580
	cmpl	%r12d, %r10d
	jb	.Lhrdbf_1620
	movl	$1, %esi
.Lhrdbf_1581:
	leal	1(%rsi,%r10), %eax
.Lhrdbf_1582:
	movq	%r11, %rdx
	shrq	$63, %rdx
	addl	%edx, %eax
	movl	%r14d, %edx
	cmpq	%rbx, %rdx
	ja	.Lhrdbf_1583
	movq	%rdx, 0(%rbp)
	cmpl	%r14d, %eax
	ja	.Lhrdbf_1621
	subl	%eax, %r14d
	je	.Lhrdbf_1591
	leal	-1(%r14), %edx
	movq	%r9, %rax
	leaq	1(%r9,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1590:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1590
.Lhrdbf_1591:
	testq	%r11, %r11
	jns	.Lhrdbf_1589
	movl	%r14d, %eax
	addl	$1, %r14d
	movb	$45, (%r9,%rax)
.Lhrdbf_1589:
	testl	%esi, %esi
	je	.Lhrdbf_1592
	leal	-1(%rsi,%r10), %eax
	leal	(%r14,%rax), %edi
	jmp	.Lhrdbf_1594
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1602:
	movl	%edx, %eax
.Lhrdbf_1594:
	movl	%edi, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%r12d, %eax
	jnb	.Lhrdbf_1593
	movl	%eax, %ecx
	movzbl	(%rsp,%rcx), %ecx
.Lhrdbf_1593:
	movb	%cl, (%r9,%rdx)
	leal	-1(%rax), %edx
	cmpl	%r10d, %eax
	jne	.Lhrdbf_1602
	addl	%esi, %r14d
.Lhrdbf_1592:
	testl	%r10d, %r10d
	je	.Lhrdbf_1572
	movl	%r14d, %eax
	leal	(%r14,%r10), %esi
	movb	$46, (%r9,%rax)
	leal	-1(%r10), %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1596:
	movl	%esi, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%r12d, %eax
	jnb	.Lhrdbf_1595
	movl	%eax, %ecx
	movzbl	(%rsp,%rcx), %ecx
.Lhrdbf_1595:
	movb	%cl, (%r9,%rdx)
	subl	$1, %eax
	jnb	.Lhrdbf_1596
.Lhrdbf_1572:
	addq	$32, %rsp
	movl	%r8d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1619:
	cmpq	$7, %rbx
	jbe	.Lhrdbf_1583
	movq	$8, 0(%rbp)
	testq	%r11, %r11
	jne	.Lhrdbf_1576
	movl	$36, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1578:
	movq	%rdx, %rax
	shrq	%cl, %rax
	andl	$1, %eax
	cmpq	$1, %rax
	sbbl	%eax, %eax
	andl	$-15, %eax
	addl	$47, %eax
	movb	%al, (%r9,%rcx)
	addq	$1, %rcx
	cmpq	$8, %rcx
	jne	.Lhrdbf_1578
	jmp	.Lhrdbf_1572
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1598:
	addq	$32, %rsp
	movl	$1, %r8d
	popq	%rbx
	movl	%r8d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1620:
	movl	%r12d, %esi
	subl	%r10d, %esi
	testl	%r10d, %r10d
	jne	.Lhrdbf_1581
	movl	%esi, %eax
	jmp	.Lhrdbf_1582
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1583:
	movl	$3, %r8d
	jmp	.Lhrdbf_1572
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1576:
	movq	%r11, %rax
	movb	$47, 2(%r9)
	movabs	$3777893186295716171, %rdx
	movabs	$2951479051793528259, %rdi
	mulq	%rdx
	movq	%r11, %rax
	movb	$47, 5(%r9)
	shrq	$2, %rax
	movq	%rdx, %rcx
	mulq	%rdi
	shrq	$11, %rcx
	movq	%rdx, %rsi
	shrq	$4, %rdx
	movq	%rdx, %rax
	shrq	$2, %rsi
	mulq	%rdi
	movq	%rdx, %rax
	andq	$-4, %rdx
	shrq	$2, %rax
	addq	%rdx, %rax
	movq	%rsi, %rdx
	leaq	(%rax,%rax,4), %rax
	salq	$2, %rax
	subq	%rax, %rdx
	leaq	(%rsi,%rsi,4), %rax
	movl	$3435973837, %esi
	leaq	(%rax,%rax,4), %rax
	salq	$2, %rax
	subq	%rax, %r11
	movl	%edx, %eax
	imulq	%rsi, %rax
	shrq	$35, %rax
	leal	48(%rax), %edi
	leal	(%rax,%rax,4), %eax
	addl	%eax, %eax
	movb	%dil, (%r9)
	subl	%eax, %edx
	movl	%r11d, %eax
	imulq	%rsi, %rax
	addl	$48, %edx
	movb	%dl, 1(%r9)
	shrq	$35, %rax
	leal	48(%rax), %edx
	leal	(%rax,%rax,4), %eax
	addl	%eax, %eax
	movb	%dl, 3(%r9)
	subl	%eax, %r11d
	movl	%ecx, %eax
	imulq	%rsi, %rax
	addl	$48, %r11d
	movb	%r11b, 4(%r9)
	shrq	$35, %rax
	movl	%eax, %edx
	imulq	%rsi, %rdx
	shrq	$35, %rdx
	leal	(%rdx,%rdx,4), %esi
	movl	%eax, %edx
	leal	(%rax,%rax,4), %eax
	addl	%esi, %esi
	addl	%eax, %eax
	subl	%esi, %edx
	addl	$48, %edx
	subl	%eax, %ecx
	addl	$48, %ecx
	movb	%dl, 6(%r9)
	movb	%cl, 7(%r9)
	jmp	.Lhrdbf_1572
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1621:
	testl	%r14d, %r14d
	je	.Lhrdbf_1572
	leal	-1(%r14), %eax
	leaq	1(%r9,%rax), %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1586:
	movb	$42, (%r9)
	addq	$1, %r9
	cmpq	%r9, %rax
	jne	.Lhrdbf_1586
	jmp	.Lhrdbf_1572
	.size	hrv_render, .-hrv_render
	.p2align 4
	.globl	hrv_arith
	.type	hrv_arith, @function
hrv_arith:
.Lhrdbf_entry_hrv_arith:
	endbr64
	pushq	%r15
	movq	%rsi, %r11
	pushq	%r14
	pushq	%r13
	movq	%r8, %r13
	pushq	%r12
	movq	%rcx, %r12
	pushq	%rbp
	movq	%rdx, %rbp
	pushq	%rbx
	movl	%edi, %ebx
	movq	%rsi, %rdi
	movq	%rdx, %rsi
	subq	$56, %rsp
	call .Lhrdbf_entry_hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1622
	movq	%r12, %rdi
	movq	%r13, %rsi
	call .Lhrdbf_entry_hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1622
	leal	-43(%rbx), %eax
	movq	%r9, %r14
	andl	$-3, %eax
	movl	%eax, %r15d
	je	.Lhrdbf_1662
	cmpl	$42, %ebx
	je	.Lhrdbf_1662
	cmpl	$47, %ebx
	je	.Lhrdbf_1637
	cmpl	$37, %ebx
	je	.Lhrdbf_1664
	movl	$1, %r10d
	cmpl	$94, %ebx
	je	.Lhrdbf_1664
.Lhrdbf_1622:
	addq	$56, %rsp
	movl	%r10d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1662:
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1637
	movzbl	%r11b, %eax
	cmpb	$12, %r11b
	je	.Lhrdbf_1685
	testl	%eax, %eax
	je	.Lhrdbf_1628
	cmpl	$9, %eax
	je	.Lhrdbf_1628
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1637:
	leaq	16(%rsp), %rcx
	leaq	32(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1622
	leaq	24(%rsp), %rcx
	leaq	40(%rsp), %rdx
	movq	%r12, %rdi
	movq	%r13, %rsi
	call .Lhrdbf_entry_hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1622
	movsd	40(%rsp), %xmm1
	cmpl	$43, %ebx
	je	.Lhrdbf_1686
	testl	%r15d, %r15d
	je	.Lhrdbf_1687
	cmpl	$42, %ebx
	je	.Lhrdbf_1688
	ucomisd	.Lhrdbf_C9(%rip), %xmm1
	jp	.Lhrdbf_1663
	je	.Lhrdbf_1657
.Lhrdbf_1663:
	movsd	32(%rsp), %xmm0
	movl	$517, %eax
	divsd	%xmm1, %xmm0
.Lhrdbf_1640:
	movq	%rax, (%r14)
	movsd	%xmm0, 8(%r14)
	jmp	.Lhrdbf_1622
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1685:
	testl	$65280, %r11d
	jne	.Lhrdbf_1637
.Lhrdbf_1628:
	movq	%r12, %rdi
	movq	%r13, %rsi
	call .Lhrdbf_entry_hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1637
	movzbl	%r12b, %eax
	cmpb	$12, %r12b
	je	.Lhrdbf_1689
	testl	%eax, %eax
	je	.Lhrdbf_1631
	cmpl	$9, %eax
	jne	.Lhrdbf_1637
.Lhrdbf_1631:
	movq	$0, (%r14)
	cmpl	$43, %ebx
	je	.Lhrdbf_1690
	testl	%r15d, %r15d
	je	.Lhrdbf_1691
	imulq	%rbp, %r13
	movq	%r13, 8(%r14)
	jmp	.Lhrdbf_1622
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1664:
	movq	%rsp, %rcx
	leaq	8(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1622
	leaq	4(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r12, %rdi
	movq	%r13, %rsi
	call .Lhrdbf_entry_hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1622
	movsd	16(%rsp), %xmm0
	cmpl	$37, %ebx
	jne	.Lhrdbf_1646
	ucomisd	.Lhrdbf_C9(%rip), %xmm0
	jp	.Lhrdbf_1647
	jne	.Lhrdbf_1647
	movq	$0, (%r14)
	movq	$0, 8(%r14)
	jmp	.Lhrdbf_1622
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1689:
	testl	$65280, %r12d
	je	.Lhrdbf_1631
	jmp	.Lhrdbf_1637
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1688:
	movl	$255, %edx
	movl	24(%rsp), %eax
	addl	16(%rsp), %eax
	cmpl	%edx, %eax
	movsd	32(%rsp), %xmm0
	cmova	%rdx, %rax
	mulsd	%xmm1, %xmm0
	salq	$8, %rax
	orq	$5, %rax
	jmp	.Lhrdbf_1640
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1657:
	movl	$5, %r10d
	jmp	.Lhrdbf_1622
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1686:
	addsd	32(%rsp), %xmm1
	movapd	%xmm1, %xmm0
.Lhrdbf_1683:
	movl	24(%rsp), %eax
	movl	16(%rsp), %edx
	cmpl	%edx, %eax
	cmovb	%rdx, %rax
	salq	$8, %rax
	orq	$5, %rax
	jmp	.Lhrdbf_1640
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1687:
	movsd	32(%rsp), %xmm0
	subsd	%xmm1, %xmm0
	jmp	.Lhrdbf_1683
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1690:
	addq	%rbp, %r13
	movq	%r13, 8(%r14)
	jmp	.Lhrdbf_1622
.Lhrdbf_1646:
	movsd	8(%rsp), %xmm1
	movq	%xmm0, %rcx
	movabs	$9223372036854775807, %rax
	movq	%xmm1, %rsi
	movq	%xmm1, %rdx
	andq	%rax, %rsi
	andq	%rcx, %rax
	testq	%rdx, %rdx
	js	.Lhrdbf_1692
	testq	%rsi, %rsi
	jne	.Lhrdbf_1656
.Lhrdbf_1651:
	movabs	$4607182418800017408, %rdx
	testq	%rax, %rax
	je	.Lhrdbf_1649
	testq	%rcx, %rcx
	movl	$0, %edx
	movabs	$9218868437227405312, %rax
	cmovs	%rax, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1649:
	movq	$517, (%r14)
	movq	%rdx, 8(%r14)
	jmp	.Lhrdbf_1622
.Lhrdbf_1691:
	subq	%r13, %rbp
	xorl	%r10d, %r10d
	movq	%rbp, 8(%r14)
	jmp	.Lhrdbf_1622
.Lhrdbf_1647:
	movsd	8(%rsp), %xmm1
	movsd	%xmm0, 32(%rsp)
	movsd	%xmm1, 24(%rsp)
	fldl 32(%rsp)
	fldl 24(%rsp)
	1: fprem
	fnstsw %ax
	test $4,%ah
	jnz 1b
	fstpl 40(%rsp)
	fstp %st(0)
	movq	40(%rsp), %rdx
	jmp	.Lhrdbf_1649
.Lhrdbf_1692:
	testq	%rsi, %rsi
	je	.Lhrdbf_1651
	movabs	$4841369599423283199, %rdx
	movq	%rax, %xmm2
	cmpq	%rdx, %rax
	ja	.Lhrdbf_1652
	cvttsd2siq	%xmm2, %rdx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rdx, %xmm1
	ucomisd	%xmm2, %xmm1
	jp	.Lhrdbf_1659
	je	.Lhrdbf_1652
.Lhrdbf_1659:
	movl	$4095, %edx
	salq	$51, %rdx
	jmp	.Lhrdbf_1649
.Lhrdbf_1656:
	movsd	%xmm1, 24(%rsp)
	movsd	%xmm0, 32(%rsp)
	fldl 32(%rsp)
	fldl 24(%rsp)
	fyl2x
	fld %st(0)
	frndint
	fxch %st(1)
	fsub %st(1),%st(0)
	f2xm1
	fld1
	faddp %st(0),%st(1)
	fscale
	fstp %st(1)
	fstpl 40(%rsp)
	movq	40(%rsp), %rdx
	jmp	.Lhrdbf_1649
.Lhrdbf_1652:
	movq	%rsi, 24(%rsp)
	movsd	%xmm0, 32(%rsp)
	fldl 32(%rsp)
	fldl 24(%rsp)
	fyl2x
	fld %st(0)
	frndint
	fxch %st(1)
	fsub %st(1),%st(0)
	f2xm1
	fld1
	faddp %st(0),%st(1)
	fscale
	fstp %st(1)
	fstpl 40(%rsp)
	movabs	$4841369599423283199, %rdx
	movsd	40(%rsp), %xmm1
	cmpq	%rdx, %rax
	ja	.Lhrdbf_1684
	cvttsd2siq	%xmm2, %rax
	testb	$1, %al
	je	.Lhrdbf_1684
	pxor	%xmm0, %xmm0
	subsd	%xmm1, %xmm0
	movq	%xmm0, %rdx
	jmp	.Lhrdbf_1649
.Lhrdbf_1684:
	movq	%xmm1, %rdx
	jmp	.Lhrdbf_1649
	.size	hrv_arith, .-hrv_arith
	.section	.rodata
.Lhrdbf_C68:
	.string	"DBF unknown value error"
	.text
	.p2align 4
	.globl	hrv_error_name
	.type	hrv_error_name, @function
hrv_error_name:
.Lhrdbf_entry_hrv_error_name:
	endbr64
	movl	$.Lhrdbf_C68, %eax
	cmpl	$5, %edi
	ja	.Lhrdbf_1693
	movl	%edi, %edi
	movq	hrdbf_local_CSWTCH.777(,%rdi,8), %rax
.Lhrdbf_1693:
	ret
	.size	hrv_error_name, .-hrv_error_name
	.p2align 4
	.globl	hrdbf_fmt_fixed
	.type	hrdbf_fmt_fixed, @function
hrdbf_fmt_fixed:
.Lhrdbf_entry_hrdbf_fmt_fixed:
	endbr64
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$888, %rsp
	movl	%esi, 4(%rsp)
	cmpl	$32, %edx
	ja	.Lhrdbf_1699
	movl	%edx, %ebx
	movq	%xmm0, %rdx
	movq	%xmm0, %rax
	movq	%rdi, %rbp
	shrq	$52, %rdx
	movq	%xmm0, %rdi
	shrq	$63, %rdi
	andl	$2047, %edx
	movq	%rdi, 8(%rsp)
	cmpq	$2047, %rdx
	je	.Lhrdbf_1699
	movabs	$4503599627370495, %rcx
	andq	%rcx, %rax
	testq	%rdx, %rdx
	je	.Lhrdbf_1794
	btsq	$52, %rax
	subl	$1075, %edx
	movl	$2, %edi
	movl	%eax, %ecx
	movslq	%edx, %r9
	shrq	$32, %rax
.Lhrdbf_1703:
	movl	%ecx, 224(%rsp)
	leaq	224(%rsp), %r14
	movl	%eax, 228(%rsp)
	movl	%edi, 512(%rsp)
	testl	%ebx, %ebx
	je	.Lhrdbf_1710
	xorl	%r10d, %r10d
	xorl	%r8d, %r8d
	leaq	224(%rsp), %r14
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1709:
	leal	-1(%rdi), %eax
	movq	%r14, %rdx
	leaq	228(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1711:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rdx, %rsi
	jne	.Lhrdbf_1711
	testq	%rax, %rax
	je	.Lhrdbf_1712
	movl	%edi, %edx
	movl	$1, %r10d
	addl	$1, %edi
	movl	%eax, 224(%rsp,%rdx,4)
.Lhrdbf_1712:
	addl	$1, %r8d
	cmpl	%r8d, %ebx
	jne	.Lhrdbf_1709
	testb	%r10b, %r10b
	je	.Lhrdbf_1710
	movl	%edi, 512(%rsp)
.Lhrdbf_1710:
	movl	%ebx, %esi
	addq	%r9, %rsi
	js	.Lhrdbf_1715
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	movl	512(%rsp), %r10d
.Lhrdbf_1716:
	xorl	%r12d, %r12d
	jmp	.Lhrdbf_1722
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1723:
	cmpq	$48, %r12
	je	.Lhrdbf_1795
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_divmod_1e9
	movl	512(%rsp), %r10d
	movl	%eax, 32(%rsp,%r12,4)
	addq	$1, %r12
.Lhrdbf_1722:
	movl	%r12d, %r13d
	cmpl	$1, %r10d
	jne	.Lhrdbf_1723
	movl	224(%rsp), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_1723
	testl	%r12d, %r12d
	jne	.Lhrdbf_1796
	movl	$0, 32(%rsp)
	movl	$48, %edx
	movb	$48, 22(%rsp)
.Lhrdbf_1728:
	leal	-1(%r10), %eax
	leaq	528(%rsp), %r14
	movq	%rax, %r11
	leaq	529(%rsp,%rax), %rcx
	leal	-1(%r10,%r14), %esi
	movq	%r14, %rax
	jmp	.Lhrdbf_1731
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1797:
	movl	%esi, %edx
	subl	%eax, %edx
	movzbl	22(%rsp,%rdx), %edx
.Lhrdbf_1731:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_1797
	testl	%r13d, %r13d
	je	.Lhrdbf_1732
	leaq	32(%rsp), %r15
	leal	-1(%r13), %eax
	movl	$3435973837, %r9d
	leaq	(%r15,%rax,4), %r12
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1734:
	movl	%r11d, %edi
	movl	(%r12), %edx
	addl	$9, %r11d
	movl	%r11d, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1733:
	movl	%edx, %eax
	movl	%ecx, %esi
	subl	$1, %ecx
	imulq	%r9, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %r8d
	addl	%r8d, %r8d
	subl	%r8d, %edx
	addl	$48, %edx
	movb	%dl, 528(%rsp,%rsi)
	movl	%eax, %edx
	cmpl	%ecx, %edi
	jne	.Lhrdbf_1733
	leaq	-4(%r12), %rax
	cmpq	%r12, %r15
	je	.Lhrdbf_1798
	movq	%rax, %r12
	jmp	.Lhrdbf_1734
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1699:
	xorl	%eax, %eax
.Lhrdbf_1696:
	addq	$888, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1794:
	testq	%rax, %rax
	jne	.Lhrdbf_1799
	cmpq	$0, 8(%rsp)
	jne	.Lhrdbf_1800
	xorl	%edx, %edx
.Lhrdbf_1704:
	testl	%ebx, %ebx
	je	.Lhrdbf_1705
	leal	2(%rdx,%rbx), %esi
	cmpl	4(%rsp), %esi
	ja	.Lhrdbf_1699
	movl	%edx, %eax
	movb	$48, 0(%rbp,%rax)
	leal	2(%rdx), %eax
	addl	$1, %edx
	movb	$46, 0(%rbp,%rdx)
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1707:
	movl	%edx, %ecx
	addl	$1, %edx
	movb	$48, 0(%rbp,%rcx)
	cmpl	%edx, %esi
	jne	.Lhrdbf_1707
	addl	%ebx, %eax
	jmp	.Lhrdbf_1696
.Lhrdbf_1800:
	movl	4(%rsp), %edx
	testl	%edx, %edx
	je	.Lhrdbf_1699
	movb	$45, 0(%rbp)
	movl	$1, %edx
	jmp	.Lhrdbf_1704
.Lhrdbf_1715:
	negl	%esi
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shr_round
	movl	512(%rsp), %r10d
	cmpl	$3, %eax
	je	.Lhrdbf_1801
	cmpl	$2, %eax
	jne	.Lhrdbf_1716
	movl	224(%rsp), %ecx
	movl	%ecx, %edx
	andl	$1, %edx
	je	.Lhrdbf_1716
	testl	%r10d, %r10d
	je	.Lhrdbf_1749
.Lhrdbf_1719:
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.Lhrdbf_1721
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1802:
	movl	(%r14,%rdx,4), %ecx
.Lhrdbf_1721:
	addq	%rcx, %rax
	movl	%eax, (%r14,%rdx,4)
	addq	$1, %rdx
	shrq	$32, %rax
	cmpl	%edx, %r10d
	ja	.Lhrdbf_1802
	testq	%rax, %rax
	je	.Lhrdbf_1716
	movl	%r10d, %eax
	addl	$1, %r10d
.Lhrdbf_1718:
	movl	%r10d, 512(%rsp)
	movl	$1, 224(%rsp,%rax,4)
	jmp	.Lhrdbf_1716
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1798:
	leal	0(%r13,%r13,8), %eax
	addl	%eax, %r10d
.Lhrdbf_1732:
	movl	%r10d, %eax
	movl	$1, %edx
	movq	8(%rsp), %rdi
	leal	1(%rbx), %ecx
	subl	%ebx, %eax
	cmpl	%r10d, %ebx
	cmovnb	%edx, %eax
	xorl	%edx, %edx
	testl	%ebx, %ebx
	cmove	%edx, %ecx
	leal	(%rax,%rdi), %edx
	addl	%ecx, %edx
	cmpl	4(%rsp), %edx
	ja	.Lhrdbf_1699
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	.Lhrdbf_1737
	movb	$45, 0(%rbp)
	movl	$1, %edx
.Lhrdbf_1737:
	cmpl	%r10d, %ebx
	jnb	.Lhrdbf_1738
	testl	%eax, %eax
	je	.Lhrdbf_1754
	addl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1740:
	movzbl	(%r14), %esi
	movl	%edx, %ecx
	addl	$1, %edx
	addq	$1, %r14
	movb	%sil, 0(%rbp,%rcx)
	cmpl	%eax, %edx
	jne	.Lhrdbf_1740
.Lhrdbf_1739:
	testl	%ebx, %ebx
	je	.Lhrdbf_1696
.Lhrdbf_1741:
	cmpl	%r10d, %ebx
	movl	%r10d, %edi
	leal	1(%rax), %edx
	movl	%eax, %ecx
	cmovbe	%ebx, %edi
	movb	$46, 0(%rbp,%rcx)
	subl	%edi, %ebx
	je	.Lhrdbf_1742
	leal	1(%rbx,%rax), %esi
	movl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1743:
	movl	%eax, %ecx
	addl	$1, %eax
	movb	$48, 0(%rbp,%rcx)
	cmpl	%esi, %eax
	jne	.Lhrdbf_1743
	addl	%ebx, %edx
.Lhrdbf_1742:
	subl	%edi, %r10d
	leal	(%rdi,%rdx), %eax
	subl	%edx, %r10d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1744:
	leal	(%r10,%rdx), %esi
	movl	%edx, %ecx
	addl	$1, %edx
	movzbl	528(%rsp,%rsi), %esi
	movb	%sil, 0(%rbp,%rcx)
	cmpl	%eax, %edx
	jne	.Lhrdbf_1744
	jmp	.Lhrdbf_1696
.Lhrdbf_1795:
	movl	220(%rsp), %ecx
	movl	$47, %r13d
.Lhrdbf_1726:
	movl	$1, %esi
	movl	$3435973837, %r8d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1729:
	movl	%ecx, %eax
	movl	%ecx, %edx
	movl	%esi, %r10d
	imulq	%r8, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %edi
	addl	%edi, %edi
	subl	%edi, %edx
	movl	%ecx, %edi
	movl	%eax, %ecx
	addl	$48, %edx
	movb	%dl, 21(%rsp,%rsi)
	addq	$1, %rsi
	cmpl	$9, %edi
	ja	.Lhrdbf_1729
	jmp	.Lhrdbf_1728
.Lhrdbf_1799:
	movl	%eax, %ecx
	shrq	$32, %rax
	movl	$0, %edx
	movq	$-1074, %r9
	cmpq	$1, %rax
	sbbl	%edi, %edi
	addl	$2, %edi
	testq	%rax, %rax
	cmove	%edx, %eax
	jmp	.Lhrdbf_1703
.Lhrdbf_1705:
	leal	1(%rdx), %eax
	cmpl	4(%rsp), %eax
	ja	.Lhrdbf_1699
	movb	$48, 0(%rbp,%rdx)
	jmp	.Lhrdbf_1696
.Lhrdbf_1738:
	movb	$48, 0(%rbp,%rdx)
	leal	1(%rdx), %eax
	jmp	.Lhrdbf_1741
.Lhrdbf_1801:
	testl	%r10d, %r10d
	je	.Lhrdbf_1748
	movl	224(%rsp), %ecx
	jmp	.Lhrdbf_1719
.Lhrdbf_1754:
	movl	%edx, %eax
	jmp	.Lhrdbf_1739
.Lhrdbf_1749:
	xorl	%eax, %eax
	movl	%edx, %r10d
	jmp	.Lhrdbf_1718
.Lhrdbf_1748:
	xorl	%eax, %eax
	movl	$1, %r10d
	jmp	.Lhrdbf_1718
.Lhrdbf_1796:
	leal	-1(%r12), %eax
	movl	32(%rsp,%rax,4), %ecx
	movq	%rax, %r13
	jmp	.Lhrdbf_1726
	.size	hrdbf_fmt_fixed, .-hrdbf_fmt_fixed
	.p2align 4
	.globl	hrdbf_fmt_harbour
	.type	hrdbf_fmt_harbour, @function
hrdbf_fmt_harbour:
.Lhrdbf_entry_hrdbf_fmt_harbour:
	endbr64
	cmpl	$32, %edx
	ja	.Lhrdbf_1804
	jmp .Lhrdbf_entry_hrdbf_fmt_harbour.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1804:
	xorl	%eax, %eax
	ret
	.size	hrdbf_fmt_harbour, .-hrdbf_fmt_harbour
	.p2align 4
	.globl	hrdbf_write_char
	.type	hrdbf_write_char, @function
hrdbf_write_char:
.Lhrdbf_entry_hrdbf_write_char:
	endbr64
	cmpb	$67, 11(%rsi)
	movl	$3, %eax
	jne	.Lhrdbf_1805
	movzwl	14(%rsi), %eax
	addq	%rax, %rdi
	movzbl	12(%rsi), %eax
	cmpq	%rcx, %rax
	cmovbe	%rax, %rcx
	testq	%rcx, %rcx
	je	.Lhrdbf_1807
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1808:
	movzbl	(%rdx,%rax), %r8d
	movb	%r8b, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_1808
	movzbl	12(%rsi), %eax
.Lhrdbf_1807:
	cmpq	%rcx, %rax
	jbe	.Lhrdbf_1810
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1809:
	movb	$32, (%rdi,%rcx)
	movzbl	12(%rsi), %eax
	addq	$1, %rcx
	cmpq	%rcx, %rax
	ja	.Lhrdbf_1809
.Lhrdbf_1810:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1805:
	ret
	.size	hrdbf_write_char, .-hrdbf_write_char
	.p2align 4
	.globl	hrdbf_write_number_scaled
	.type	hrdbf_write_number_scaled, @function
hrdbf_write_number_scaled:
.Lhrdbf_entry_hrdbf_write_number_scaled:
	endbr64
	pushq	%r15
	movq	%rsi, %r9
	movl	$3, %eax
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$120, %rsp
	movzbl	11(%rsi), %ebp
	movl	%ebp, %esi
	andl	$-9, %esi
	cmpb	$70, %sil
	jne	.Lhrdbf_1818
	movzbl	13(%r9), %r14d
	movl	$4, %eax
	cmpb	$17, %r14b
	ja	.Lhrdbf_1818
	movzbl	12(%r9), %r12d
	cmpl	$17, %ecx
	ja	.Lhrdbf_1845
	cmpb	%r12b, %r14b
	jnb	.Lhrdbf_1845
	movq	%rdi, %r11
	movq	%rdx, %rsi
	xorl	%r8d, %r8d
	testq	%rdx, %rdx
	jns	.Lhrdbf_1820
	negq	%rsi
	movl	$1, %r8d
.Lhrdbf_1820:
	movzbl	%r14b, %r13d
	cmpl	%ecx, %r13d
	jb	.Lhrdbf_1873
	jbe	.Lhrdbf_1824
	movl	%r13d, %edi
	subl	%ecx, %edi
	je	.Lhrdbf_1824
	movabs	$1844674407370955161, %rdx
	cmpq	%rdx, %rsi
	ja	.Lhrdbf_1825
	xorl	%eax, %eax
	jmp	.Lhrdbf_1826
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1828:
	cmpq	%rdx, %rsi
	ja	.Lhrdbf_1825
.Lhrdbf_1826:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%eax, %edi
	jne	.Lhrdbf_1828
	jmp	.Lhrdbf_1824
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1845:
	movl	$4, %eax
.Lhrdbf_1818:
	addq	$120, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1873:
	subl	%r13d, %ecx
	je	.Lhrdbf_1822
	movl	$1, %edi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1823:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%eax, %ecx
	jne	.Lhrdbf_1823
	movq	%rsi, %rax
	xorl	%edx, %edx
	divq	%rdi
	shrq $1, %rdi
	movq	%rax, %rsi
	cmpq	%rdx, %rdi
	ja	.Lhrdbf_1824
.Lhrdbf_1822:
	addq	$1, %rsi
.Lhrdbf_1824:
	movabs	$-3689348814741910323, %rbx
	movq	%rsp, %rdi
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1829:
	movq	%rsi, %rax
	movl	%ecx, %r10d
	addq	$1, %rdi
	addl	$1, %ecx
	mulq	%rbx
	movq	%rsi, %rax
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %r15
	addq	%r15, %r15
	subq	%r15, %rax
	movq	%rsi, %r15
	movq	%rdx, %rsi
	addl	$48, %eax
	movb	%al, -1(%rdi)
	cmpq	$9, %r15
	ja	.Lhrdbf_1829
	movl	%ecx, %ebx
	movl	$1, %edx
	leal	1(%r13), %esi
	movzbl	%r12b, %edi
	subl	%r13d, %ebx
	cmpl	%ecx, %r13d
	movzwl	14(%r9), %r15d
	cmovnb	%edx, %ebx
	xorl	%edx, %edx
	testb	%r14b, %r14b
	cmove	%edx, %esi
	leal	(%r8,%rbx), %edx
	addl	%edx, %esi
	cmpl	%esi, %edi
	jb	.Lhrdbf_1874
	testl	%r8d, %r8d
	je	.Lhrdbf_1835
	movb	$45, 48(%rsp)
.Lhrdbf_1835:
	cmpl	%ecx, %r13d
	jnb	.Lhrdbf_1836
	testl	%ebx, %ebx
	je	.Lhrdbf_1849
	movl	%edx, %r9d
	addl	%r8d, %r10d
	jmp	.Lhrdbf_1838
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1875:
	movl	%r10d, %eax
	movl	%esi, %r8d
	subl	%esi, %eax
	movzbl	(%rsp,%rax), %eax
.Lhrdbf_1838:
	leal	1(%r8), %esi
	movl	%r8d, %r8d
	movb	%al, 48(%rsp,%r8)
	cmpl	%esi, %edx
	jne	.Lhrdbf_1875
.Lhrdbf_1837:
	testb	%r14b, %r14b
	je	.Lhrdbf_1839
	cmpl	%ecx, %r13d
	movl	%r9d, %edx
	leal	1(%r9), %eax
	cmovbe	%r13d, %ecx
	movb	$46, 48(%rsp,%rdx)
	subl	%ecx, %r13d
	je	.Lhrdbf_1840
	leal	1(%r9,%r13), %edi
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1841:
	movl	%edx, %esi
	addl	$1, %edx
	movb	$48, 48(%rsp,%rsi)
	cmpl	%edx, %edi
	jne	.Lhrdbf_1841
	addl	%r13d, %eax
.Lhrdbf_1840:
	leal	(%rcx,%rax), %r9d
	leal	-1(%rcx,%rax), %esi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1842:
	movl	%esi, %ecx
	movl	%eax, %edx
	subl	%eax, %ecx
	addl	$1, %eax
	movzbl	(%rsp,%rcx), %ecx
	movb	%cl, 48(%rsp,%rdx)
	cmpl	%eax, %r9d
	jne	.Lhrdbf_1842
.Lhrdbf_1839:
	leaq	48(%rsp), %r8
	movl	%r15d, %ecx
	movl	%r12d, %edx
	movl	%ebp, %esi
	movq	%r11, %rdi
	call .Lhrdbf_entry_hrdbf_local_put_number.isra.0
	addq	$120, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1874:
	xorl	%eax, %eax
	leaq	(%r11,%r15), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1833:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %edi
	ja	.Lhrdbf_1833
	xorl	%eax, %eax
.Lhrdbf_1876:
	addq	$120, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1836:
	leal	1(%r8), %r9d
	movl	%r8d, %r8d
	movb	$48, 48(%rsp,%r8)
	jmp	.Lhrdbf_1837
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1825:
	movzwl	14(%r9), %edx
	xorl	%eax, %eax
	addq	%r11, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1827:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %r12d
	ja	.Lhrdbf_1827
	xorl	%eax, %eax
	jmp	.Lhrdbf_1876
.Lhrdbf_1849:
	movl	%r8d, %r9d
	jmp	.Lhrdbf_1837
	.size	hrdbf_write_number_scaled, .-hrdbf_write_number_scaled
	.p2align 4
	.globl	hrdbf_write_number_double
	.type	hrdbf_write_number_double, @function
hrdbf_write_number_double:
.Lhrdbf_entry_hrdbf_write_number_double:
	endbr64
	movzbl	11(%rsi), %edx
	movl	$3, %eax
	andl	$-9, %edx
	cmpb	$70, %dl
	jne	.Lhrdbf_1885
	pushq	%rbp
	movl	$4, %eax
	pushq	%rbx
	movq	%rsi, %rbx
	subq	$408, %rsp
	movzbl	13(%rsi), %edx
	cmpb	$17, %dl
	ja	.Lhrdbf_1877
	cmpb	12(%rsi), %dl
	jnb	.Lhrdbf_1877
	movq	%rdi, %rbp
	movl	$400, %esi
	movq	%rsp, %rdi
	call .Lhrdbf_entry_hrdbf_fmt_harbour.part.0
	movl	%eax, %r9d
	movl	$5, %eax
	testl	%r9d, %r9d
	je	.Lhrdbf_1877
	movzwl	14(%rbx), %ecx
	movzbl	12(%rbx), %edx
	movq	%rsp, %r8
	movq	%rbp, %rdi
	movzbl	11(%rbx), %esi
	call .Lhrdbf_entry_hrdbf_local_put_number.isra.0
.Lhrdbf_1877:
	addq	$408, %rsp
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1885:
	ret
	.size	hrdbf_write_number_double, .-hrdbf_write_number_double
	.p2align 4
	.globl	hrdbf_write_date
	.type	hrdbf_write_date, @function
hrdbf_write_date:
.Lhrdbf_entry_hrdbf_write_date:
	endbr64
	cmpb	$68, 11(%rsi)
	movl	%edx, %ecx
	movl	$3, %r8d
	jne	.Lhrdbf_1888
	movzwl	14(%rsi), %eax
	addq	%rdi, %rax
	testl	%edx, %edx
	je	.Lhrdbf_1903
	movl	%edx, %r9d
	movl	$5, %r8d
	imulq	$1374389535, %r9, %rsi
	shrq	$37, %rsi
	movl	%esi, %edx
	imulq	$1374389535, %rdx, %rdx
	shrq	$37, %rdx
	imull	$100, %edx, %edi
	movl	%esi, %edx
	imull	$100, %esi, %esi
	subl	%edi, %edx
	movl	%ecx, %edi
	subl	%esi, %edi
	leal	-1(%rdx), %esi
	cmpl	$11, %esi
	ja	.Lhrdbf_1888
	cmpl	$9999, %ecx
	jbe	.Lhrdbf_1888
	testl	%edi, %edi
	je	.Lhrdbf_1888
	leal	-2(%rdx), %ecx
	movl	$31, %r10d
	cmpl	$9, %ecx
	jbe	.Lhrdbf_1904
.Lhrdbf_1892:
	movl	$3518437209, %esi
	imulq	%r9, %rsi
	shrq	$45, %rsi
	cmpl	$2, %edx
	je	.Lhrdbf_1905
.Lhrdbf_1893:
	movl	$5, %r8d
	cmpl	%edi, %r10d
	jb	.Lhrdbf_1888
	imulq	$1801439851, %r9, %rcx
	movl	$3435973837, %r9d
	shrq	$54, %rcx
	movl	%ecx, %r8d
	imulq	%r9, %r8
	shrq	$35, %r8
	leal	(%r8,%r8,4), %r8d
	addl	%r8d, %r8d
	subl	%r8d, %ecx
	addl	$48, %ecx
	movb	%cl, (%rax)
	movl	%esi, %ecx
	imulq	$1374389535, %rcx, %r8
	imulq	%r9, %rcx
	shrq	$37, %r8
	movl	%r8d, %r10d
	shrq	$35, %rcx
	imulq	%r9, %r10
	shrq	$35, %r10
	leal	(%r10,%r10,4), %r10d
	addl	%r10d, %r10d
	subl	%r10d, %r8d
	addl	$48, %r8d
	movb	%r8b, 1(%rax)
	movl	%ecx, %r8d
	imulq	%r9, %r8
	shrq	$35, %r8
	leal	(%r8,%r8,4), %r10d
	movl	%ecx, %r8d
	leal	(%rcx,%rcx,4), %ecx
	addl	%ecx, %ecx
	addl	%r10d, %r10d
	subl	%ecx, %esi
	movl	%edx, %ecx
	subl	%r10d, %r8d
	imulq	%r9, %rcx
	addl	$48, %esi
	addl	$48, %r8d
	movb	%sil, 3(%rax)
	movb	%r8b, 2(%rax)
	shrq	$35, %rcx
	leal	48(%rcx), %esi
	leal	(%rcx,%rcx,4), %ecx
	addl	%ecx, %ecx
	movb	%sil, 4(%rax)
	subl	%ecx, %edx
	addl	$48, %edx
	movb	%dl, 5(%rax)
	movl	%edi, %edx
	imulq	%r9, %rdx
	shrq	$35, %rdx
	leal	48(%rdx), %ecx
	movb	%cl, 6(%rax)
	leal	(%rdx,%rdx,4), %ecx
	addl	%ecx, %ecx
	subl	%ecx, %edi
	xorl	%r8d, %r8d
	movl	%edi, %edx
	addl	$48, %edx
	movb	%dl, 7(%rax)
.Lhrdbf_1888:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1903:
	leaq	8(%rax), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1891:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1891
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1888
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1904:
	movl	hrdbf_local_CSWTCH.786(,%rcx,4), %r10d
	jmp	.Lhrdbf_1892
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1905:
	testb	$3, %sil
	jne	.Lhrdbf_1893
	imull	$-1030792151, %esi, %ecx
	movl	%ecx, %r8d
	rorl	$2, %r8d
	cmpl	$42949672, %r8d
	ja	.Lhrdbf_1894
	rorl	$4, %ecx
	cmpl	$10737418, %ecx
	ja	.Lhrdbf_1893
.Lhrdbf_1894:
	addl	$1, %r10d
	jmp	.Lhrdbf_1893
	.size	hrdbf_write_date, .-hrdbf_write_date
	.p2align 4
	.globl	hrdbf_write_logical
	.type	hrdbf_write_logical, @function
hrdbf_write_logical:
.Lhrdbf_entry_hrdbf_write_logical:
	endbr64
	cmpb	$76, 11(%rsi)
	movl	$3, %eax
	jne	.Lhrdbf_1906
	cmpb	$1, %dl
	movzwl	14(%rsi), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rdi,%rdx)
	xorl	%eax, %eax
.Lhrdbf_1906:
	ret
	.size	hrdbf_write_logical, .-hrdbf_write_logical
	.p2align 4
	.globl	hrdbf_write_blank
	.type	hrdbf_write_blank, @function
hrdbf_write_blank:
.Lhrdbf_entry_hrdbf_write_blank:
	endbr64
	movzbl	11(%rsi), %eax
	movzwl	14(%rsi), %edx
	cmpb	$67, %al
	je	.Lhrdbf_1912
	cmpb	$78, %al
	je	.Lhrdbf_1912
	subl	$64, %eax
	cmpb	$20, %al
	ja	.Lhrdbf_1920
	movl	$1053269, %ecx
	btq	%rax, %rcx
	jc	.Lhrdbf_1919
.Lhrdbf_1920:
	movl	$3, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1912:
	subl	$64, %eax
	movl	$32, %ecx
	cmpb	$20, %al
	jbe	.Lhrdbf_1919
.Lhrdbf_1915:
	movzbl	12(%rsi), %esi
	testl	%esi, %esi
	je	.Lhrdbf_1918
	leaq	(%rdi,%rdx), %rax
	subl	$1, %esi
	leaq	1(%rdi,%rdx), %rdx
	addq	%rsi, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1917:
	movb	%cl, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1917
.Lhrdbf_1918:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1919:
	movzbl	%al, %eax
	movzbl	hrdbf_local_CSWTCH.789(,%rax,4), %ecx
	jmp	.Lhrdbf_1915
	.size	hrdbf_write_blank, .-hrdbf_write_blank
	.p2align 4
	.globl	hrdbf_write_ts
	.type	hrdbf_write_ts, @function
hrdbf_write_ts:
.Lhrdbf_entry_hrdbf_write_ts:
	endbr64
	movzwl	14(%rsi), %eax
	movq	%rdx, %rcx
	shrq	$32, %rcx
	addq	%rax, %rdi
	movzbl	11(%rsi), %eax
	cmpb	$64, %al
	je	.Lhrdbf_1934
	movl	$3, %r8d
	cmpb	$84, %al
	jne	.Lhrdbf_1929
.Lhrdbf_1934:
	movq	%rdi, %rax
	leaq	4(%rdi), %rsi
.Lhrdbf_1932:
	movb	%cl, (%rax)
	addq	$1, %rax
	shrq	$8, %rcx
	cmpq	%rsi, %rax
	jne	.Lhrdbf_1932
	movl	%edx, 4(%rdi)
	xorl	%r8d, %r8d
.Lhrdbf_1929:
	movl	%r8d, %eax
	ret
	.size	hrdbf_write_ts, .-hrdbf_write_ts
	.p2align 4
	.globl	hrdbf_write_double_raw
	.type	hrdbf_write_double_raw, @function
hrdbf_write_double_raw:
.Lhrdbf_entry_hrdbf_write_double_raw:
	endbr64
	cmpb	$66, 11(%rsi)
	movq	%xmm0, %rdx
	movl	$3, %eax
	jne	.Lhrdbf_1939
	cmpb	$8, 12(%rsi)
	jne	.Lhrdbf_1939
	movzwl	14(%rsi), %ecx
	xorl	%eax, %eax
	leaq	(%rdi,%rcx), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1941:
	leal	0(,%rax,8), %ecx
	movq	%rdx, %rdi
	shrq	%cl, %rdi
	movb	%dil, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbf_1941
	xorl	%eax, %eax
.Lhrdbf_1939:
	ret
	.size	hrdbf_write_double_raw, .-hrdbf_write_double_raw
	.p2align 4
	.globl	hrdbf_write_int64_scaled
	.type	hrdbf_write_int64_scaled, @function
hrdbf_write_int64_scaled:
.Lhrdbf_entry_hrdbf_write_int64_scaled:
	endbr64
	movq	%rsi, %r9
	movq	%rdi, %r8
	movq	%rdx, %rsi
	movl	$3, %eax
	cmpb	$73, 11(%r9)
	jne	.Lhrdbf_1945
	cmpb	$8, 12(%r9)
	jne	.Lhrdbf_1945
	movl	$4, %eax
	cmpl	$17, %ecx
	ja	.Lhrdbf_1945
	movzbl	13(%r9), %edi
	cmpl	%edi, %ecx
	ja	.Lhrdbf_1947
	subl	%ecx, %edi
	je	.Lhrdbf_1948
	movabs	$922337203685477580, %rcx
	movabs	$1844674407370955160, %r10
	leaq	(%rdx,%rcx), %rdx
	cmpq	%r10, %rdx
	ja	.Lhrdbf_1945
	xorl	%eax, %eax
	jmp	.Lhrdbf_1949
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1954:
	leaq	(%rsi,%rcx), %rdx
	cmpq	%r10, %rdx
	ja	.Lhrdbf_1963
.Lhrdbf_1949:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%edi, %eax
	jne	.Lhrdbf_1954
.Lhrdbf_1948:
	movzwl	14(%r9), %edx
	leaq	(%r8,%rdx), %rax
	leaq	8(%r8,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1955:
	movb	%sil, (%rax)
	addq	$1, %rax
	shrq	$8, %rsi
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1955
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1963:
	movl	$4, %eax
.Lhrdbf_1945:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1947:
	subl	%edi, %ecx
	je	.Lhrdbf_1961
	xorl	%eax, %eax
	movl	$1, %edi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1951:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%ecx, %eax
	jne	.Lhrdbf_1951
	movq	%rsi, %rax
	cqto
	idivq	%rdi
	movq	%rdx, %rcx
	negq	%rcx
	cmovs	%rdx, %rcx
	addq	%rcx, %rcx
	cmpq	%rcx, %rdi
	jg	.Lhrdbf_1950
	sarq	$63, %rsi
	orq	$1, %rsi
	addq	%rsi, %rax
.Lhrdbf_1950:
	movzwl	14(%r9), %ecx
	leaq	(%r8,%rcx), %rdx
	leaq	8(%r8,%rcx), %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1953:
	movb	%al, (%rdx)
	addq	$1, %rdx
	shrq	$8, %rax
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_1953
	xorl	%eax, %eax
	ret
.Lhrdbf_1961:
	movq	%rdx, %rax
	jmp	.Lhrdbf_1950
	.size	hrdbf_write_int64_scaled, .-hrdbf_write_int64_scaled
	.p2align 4
	.globl	hrdbf_write_int64_double
	.type	hrdbf_write_int64_double, @function
hrdbf_write_int64_double:
.Lhrdbf_entry_hrdbf_write_int64_double:
	endbr64
	cmpb	$73, 11(%rsi)
	movl	$3, %eax
	jne	.Lhrdbf_1970
	cmpb	$8, 12(%rsi)
	jne	.Lhrdbf_1970
	movzbl	13(%rsi), %edx
	testl	%edx, %edx
	je	.Lhrdbf_1972
	movsd	.Lhrdbf_C0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1973:
	mulsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%edx, %eax
	jne	.Lhrdbf_1973
.Lhrdbf_1972:
	comisd	.Lhrdbf_C69(%rip), %xmm0
	movl	$4, %eax
	ja	.Lhrdbf_1970
	movsd	.Lhrdbf_C70(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_1970
	cvttsd2siq	%xmm0, %rdx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rdx, %xmm1
	subsd	%xmm1, %xmm0
	comisd	.Lhrdbf_C12(%rip), %xmm0
	jnb	.Lhrdbf_1991
	movsd	.Lhrdbf_C71(%rip), %xmm1
	comisd	%xmm0, %xmm1
	adcq	$-1, %rdx
.Lhrdbf_1976:
	movzwl	14(%rsi), %ecx
	leaq	(%rdi,%rcx), %rax
	leaq	8(%rdi,%rcx), %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1978:
	movb	%dl, (%rax)
	addq	$1, %rax
	shrq	$8, %rdx
	cmpq	%rcx, %rax
	jne	.Lhrdbf_1978
	xorl	%eax, %eax
.Lhrdbf_1970:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1991:
	addq	$1, %rdx
	jmp	.Lhrdbf_1976
	.size	hrdbf_write_int64_double, .-hrdbf_write_int64_double
	.p2align 4
	.globl	hrdbf_write_int32_scaled
	.type	hrdbf_write_int32_scaled, @function
hrdbf_write_int32_scaled:
.Lhrdbf_entry_hrdbf_write_int32_scaled:
	endbr64
	movq	%rsi, %r8
	movq	%rdi, %r9
	movq	%rdx, %rsi
	movl	$3, %eax
	cmpb	$73, 11(%r8)
	jne	.Lhrdbf_1992
	cmpb	$4, 12(%r8)
	jne	.Lhrdbf_1992
	movzbl	13(%r8), %r10d
	cmpl	$17, %ecx
	ja	.Lhrdbf_2010
	cmpb	$17, %r10b
	ja	.Lhrdbf_2010
	movzbl	%r10b, %edx
	cmpl	%edx, %ecx
	ja	.Lhrdbf_1994
	subl	%ecx, %edx
	je	.Lhrdbf_1995
	movabs	$922337203685477580, %rdi
	movabs	$1844674407370955160, %r10
	leaq	(%rsi,%rdi), %rax
	cmpq	%r10, %rax
	ja	.Lhrdbf_2010
	xorl	%eax, %eax
	jmp	.Lhrdbf_1996
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2002:
	leaq	(%rsi,%rdi), %rcx
	cmpq	%r10, %rcx
	ja	.Lhrdbf_2010
.Lhrdbf_1996:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%edx, %eax
	jne	.Lhrdbf_2002
.Lhrdbf_1995:
	movl	$2147483648, %edx
	movzwl	14(%r8), %eax
	addq	%rsi, %rdx
	shrq	$32, %rdx
	leaq	(%r9,%rax), %rcx
	movl	$4, %eax
	jne	.Lhrdbf_1992
	movl	%esi, (%rcx)
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1992:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2010:
	movl	$4, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1994:
	subl	%edx, %ecx
	je	.Lhrdbf_1997
	xorl	%eax, %eax
	movl	$1, %edi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1998:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%ecx, %eax
	jne	.Lhrdbf_1998
	movq	%rsi, %rax
	cqto
	idivq	%rdi
	movq	%rax, %r11
	testb	%r10b, %r10b
	je	.Lhrdbf_1999
	movq	%rdx, %rcx
	negq	%rcx
	cmovs	%rdx, %rcx
	addq	%rcx, %rcx
	cmpq	%rdi, %rcx
	jl	.Lhrdbf_1999
	sarq	$63, %rsi
	orq	$1, %rsi
	addq	%rsi, %r11
.Lhrdbf_1999:
	movl	$2147483648, %edx
	movzwl	14(%r8), %eax
	addq	%r11, %rdx
	shrq	$32, %rdx
	leaq	(%r9,%rax), %rcx
	movl	$4, %eax
	jne	.Lhrdbf_1992
	movl	%r11d, (%rcx)
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1997:
	movq	%rsi, %r11
	jmp	.Lhrdbf_1999
	.size	hrdbf_write_int32_scaled, .-hrdbf_write_int32_scaled
	.p2align 4
	.globl	hrdbf_write_int32_double
	.type	hrdbf_write_int32_double, @function
hrdbf_write_int32_double:
.Lhrdbf_entry_hrdbf_write_int32_double:
	endbr64
	cmpb	$73, 11(%rsi)
	movl	$3, %eax
	jne	.Lhrdbf_2022
	cmpb	$4, 12(%rsi)
	jne	.Lhrdbf_2022
	movzbl	13(%rsi), %edx
	testl	%edx, %edx
	je	.Lhrdbf_2024
	movsd	.Lhrdbf_C0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2025:
	mulsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%edx, %eax
	jne	.Lhrdbf_2025
	comisd	.Lhrdbf_C72(%rip), %xmm0
	movl	$4, %eax
	ja	.Lhrdbf_2022
	movsd	.Lhrdbf_C73(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_2022
	cvttsd2siq	%xmm0, %rcx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rcx, %xmm1
	subsd	%xmm1, %xmm0
	comisd	.Lhrdbf_C12(%rip), %xmm0
	jnb	.Lhrdbf_2043
	movsd	.Lhrdbf_C71(%rip), %xmm1
	comisd	%xmm0, %xmm1
	adcq	$-1, %rcx
.Lhrdbf_2027:
	movzwl	14(%rsi), %eax
	movl	$2147483648, %edx
	addq	%rcx, %rdx
	addq	%rax, %rdi
	shrq	$32, %rdx
	movl	$4, %eax
	jne	.Lhrdbf_2022
	movl	%ecx, (%rdi)
	xorl	%eax, %eax
.Lhrdbf_2022:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2043:
	addq	$1, %rcx
	jmp	.Lhrdbf_2027
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2024:
	comisd	.Lhrdbf_C72(%rip), %xmm0
	movl	$4, %eax
	ja	.Lhrdbf_2022
	movsd	.Lhrdbf_C73(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_2022
	cvttsd2siq	%xmm0, %rcx
	jmp	.Lhrdbf_2027
	.size	hrdbf_write_int32_double, .-hrdbf_write_int32_double
	.p2align 4
	.globl	hrdbf_write_memo_ptr
	.type	hrdbf_write_memo_ptr, @function
hrdbf_write_memo_ptr:
.Lhrdbf_entry_hrdbf_write_memo_ptr:
	endbr64
	cmpb	$77, 11(%rsi)
	movl	$3, %eax
	jne	.Lhrdbf_2044
	cmpb	$10, 12(%rsi)
	jne	.Lhrdbf_2044
	movzwl	14(%rsi), %eax
	addq	%rax, %rdi
	movq	%rdi, %rax
	leaq	10(%rdi), %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2046:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_2046
	movl	$10, %ecx
	movl	$3435973837, %r10d
	testl	%edx, %edx
	je	.Lhrdbf_2049
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2047:
	movl	%edx, %eax
	movl	%edx, %esi
	leal	-1(%rcx), %r9d
	imulq	%r10, %rax
	movq	%r9, %rcx
	shrq	$35, %rax
	leal	(%rax,%rax,4), %r8d
	addl	%r8d, %r8d
	subl	%r8d, %esi
	addl	$48, %esi
	movb	%sil, (%rdi,%r9)
	movl	%edx, %esi
	movl	%eax, %edx
	cmpl	$9, %esi
	jbe	.Lhrdbf_2049
	testl	%r9d, %r9d
	jne	.Lhrdbf_2047
.Lhrdbf_2049:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2044:
	ret
	.size	hrdbf_write_memo_ptr, .-hrdbf_write_memo_ptr
	.p2align 4
	.globl	hrdbf_write_deleted
	.type	hrdbf_write_deleted, @function
hrdbf_write_deleted:
.Lhrdbf_entry_hrdbf_write_deleted:
	endbr64
	cmpb	$1, %sil
	sbbl	%eax, %eax
	andl	$-10, %eax
	addl	$42, %eax
	movb	%al, (%rdi)
	ret
	.size	hrdbf_write_deleted, .-hrdbf_write_deleted
	.p2align 4
	.globl	hrdbf_file_close
	.type	hrdbf_file_close, @function
hrdbf_file_close:
.Lhrdbf_entry_hrdbf_file_close:
	endbr64
	cmpb	$0, 33008(%rdi)
	movq	$0, (%rdi)
	movq	%rdi, %r8
	movq	$0, 8(%rdi)
	movl	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movq	$0, 48(%rdi)
	movq	$0, 56(%rdi)
	movl	$16842752, 36(%rdi)
	movb	$0, 40(%rdi)
	movl	$0, 32992(%rdi)
	je	.Lhrdbf_2065
	xorl	%edx, %edx
	movq	33000(%rdi), %rdi
	movl	$3, %eax
	movq	%rdx, %rsi
	syscall
	movb	$0, 33008(%r8)
	movq	$0, 33000(%r8)
	testq	%rax, %rax
	js	.Lhrdbf_2077
.Lhrdbf_2065:
	xorl	%r9d, %r9d
.Lhrdbf_2064:
	cmpb	$0, 33024(%r8)
	je	.Lhrdbf_2066
	xorl	%edx, %edx
	movq	33016(%r8), %rdi
	movl	$3, %eax
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	movl	$7, %eax
	movb	$0, 33024(%r8)
	movq	$0, 33016(%r8)
	cmovs	%eax, %r9d
.Lhrdbf_2066:
	movq	32976(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2067
	movq	32984(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2070
	movq	$0, 32976(%r8)
	movq	$0, 32984(%r8)
.Lhrdbf_2067:
	movq	32960(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2062
	movq	32968(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2070
	movq	$0, 32960(%r8)
	movq	$0, 32968(%r8)
.Lhrdbf_2062:
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2077:
	movl	$7, %r9d
	jmp	.Lhrdbf_2064
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2070:
	movl	$7, %r9d
	movl	%r9d, %eax
	ret
	.size	hrdbf_file_close, .-hrdbf_file_close
	.section	.rodata
	.align 8
.Lhrdbf_C74:
	.string	"OS open failed (missing file, permission or sharing conflict)"
	.section	.rodata
.Lhrdbf_C75:
	.string	"OS seek failed"
.Lhrdbf_C76:
	.string	"file size "
.Lhrdbf_C77:
	.string	" exceeds the 1 GiB limit"
	.section	.rodata
	.align 8
.Lhrdbf_C78:
	.string	"out of memory snapshotting the file"
	.section	.rodata
.Lhrdbf_C79:
	.string	"OS read failed"
	.section	.rodata
	.align 8
.Lhrdbf_C80:
	.string	"file changed size while being read"
	.text
	.p2align 4
	.type	hrdbf_file_open.part.0, @function
hrdbf_file_open.part.0:
.Lhrdbf_entry_hrdbf_file_open.part.0:
	pushq	%r15
	movl	$0, %r10d
	movl	$257, %r8d
	pushq	%r14
	xorl	%r14d, %r14d
	pushq	%r13
	movq	%rsi, %r13
	pushq	%r12
	pushq	%rbp
	movq	%rdi, %rbp
	pushq	%rbx
	subq	$24, %rsp
	cmpl	$1, %edx
	movb	$0, 33025(%rdi)
	sete	%al
	sete	%r14b
	movzbl	%al, %eax
	movl	%r14d, 32992(%rdi)
	movq	$-100, %rdi
	leaq	524288(%rax,%rax), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2079:
	movq	%r8, %rax
	movq	%r13, %rsi
	syscall
	movq	%rax, %r12
	cmpq	$-4, %rax
	je	.Lhrdbf_2079
	testq	%rax, %rax
	js	.Lhrdbf_2118
	movl	$8, %r8d
	xorl	%ebx, %ebx
	movl	$2, %edx
	movq	%r12, %rdi
	movq	%r8, %rax
	movq	%rbx, %rsi
	syscall
	movl	$.Lhrdbf_C75, %esi
	movq	%rax, %r15
	movq	%rax, %rdx
	testq	%rax, %rax
	js	.Lhrdbf_2116
	cmpq	$32, %rax
	jle	.Lhrdbf_2119
	cmpq	$1073741824, %rax
	jg	.Lhrdbf_2120
	movq	%r8, %rax
	movq	%rbx, %rsi
	movq	%rbx, %rdx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2121
	movq	%r15, 32968(%rbp)
	xorl	%r9d, %r9d
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movl	$34, %r10d
	movl	$9, %eax
	movl	$3, %edx
	movq	$-1, %r8
	syscall
	cmpq	$-4095, %rax
	jb	.Lhrdbf_2088
	movq	$0, 32960(%rbp)
.Lhrdbf_2089:
	movq	$0, 32968(%rbp)
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C78, %esi
	call .Lhrdbf_entry_hrdbf_local_fset
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
	syscall
	movl	$8, %r10d
	testq	%rax, %rax
	js	.Lhrdbf_2117
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2083:
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_file_close
	testl	%eax, %eax
	cmovne	%eax, %r10d
.Lhrdbf_2078:
	addq	$24, %rsp
	movl	%r10d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2125:
	movq	%rax, %rdx
	movl	$.Lhrdbf_C79, %esi
.Lhrdbf_2116:
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ferr
.Lhrdbf_2115:
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%rbx, %rdx
	syscall
	movl	$7, %r10d
	jmp	.Lhrdbf_2083
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2088:
	movq	%rax, 32960(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.Lhrdbf_2089
	movq	32968(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%ebx, %ebx
	testq	%rdx, %rdx
	jne	.Lhrdbf_2090
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2091:
	leaq	15(%rsp), %rsi
	xorl	%r8d, %r8d
	movl	$1, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2094:
	movq	%r8, %rax
	movq	%r12, %rdi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_2094
	testq	%rax, %rax
	jne	.Lhrdbf_2122
	movq	32960(%rbp), %rsi
	cmpb	$-125, (%rsi)
	je	.Lhrdbf_2123
.Lhrdbf_2096:
	movq	32976(%rbp), %rcx
	movq	32968(%rbp), %rdx
	movq	%rbp, %rdi
	movq	32984(%rbp), %r8
	call .Lhrdbf_entry_hrdbf_open_memo
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_2097
	movl	32992(%rbp), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_2124
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_2078
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2117:
	movl	$7, %r10d
	jmp	.Lhrdbf_2083
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2126:
	movq	32960(%rbp), %rsi
.Lhrdbf_2090:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%rbx, %rax
	movq	%r12, %rdi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_2092
	testq	%rax, %rax
	jle	.Lhrdbf_2125
	addq	%rax, %r8
.Lhrdbf_2092:
	movq	32968(%rbp), %rdx
	cmpq	%r8, %rdx
	ja	.Lhrdbf_2126
	jmp	.Lhrdbf_2091
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2120:
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C76, %esi
	call .Lhrdbf_entry_hrdbf_local_fset
	movq	%r15, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fdec
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C77, %esi
	call .Lhrdbf_entry_hrdbf_local_fcat
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%rbx, %rdx
	syscall
	movl	$4, %r10d
	testq	%rax, %rax
	jns	.Lhrdbf_2083
	jmp	.Lhrdbf_2117
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2119:
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C15, %esi
	call .Lhrdbf_entry_hrdbf_local_fset
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%rbx, %rdx
	syscall
	movl	$1, %r10d
	testq	%rax, %rax
	jns	.Lhrdbf_2083
	jmp	.Lhrdbf_2117
.Lhrdbf_2118:
	movq	%rax, %rdx
	movl	$.Lhrdbf_C74, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ferr
	movl	$7, %r10d
	jmp	.Lhrdbf_2078
.Lhrdbf_2123:
	movl	%r14d, %edx
	movq	%r13, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_load_memo
	movl	%eax, %r10d
	testl	%eax, %eax
	je	.Lhrdbf_2127
.Lhrdbf_2097:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_2083
	jmp	.Lhrdbf_2117
.Lhrdbf_2121:
	movl	$.Lhrdbf_C75, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fset
	jmp	.Lhrdbf_2115
.Lhrdbf_2122:
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C80, %esi
	call .Lhrdbf_entry_hrdbf_local_fset
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%r8, %rsi
	movq	%r8, %rdx
	syscall
	jmp	.Lhrdbf_2117
.Lhrdbf_2127:
	movq	32960(%rbp), %rsi
	jmp	.Lhrdbf_2096
.Lhrdbf_2124:
	movq	%r12, 33000(%rbp)
	movb	$1, 33008(%rbp)
	jmp	.Lhrdbf_2078
	.size	hrdbf_file_open.part.0, .-hrdbf_file_open.part.0
	.p2align 4
	.type	hrdbf_app_exit, @function
hrdbf_app_exit:
.Lhrdbf_entry_hrdbf_app_exit:
	pushq	%rbx
	movl	$hrdbf_wa_tab, %r10d
	movl	$11, %ebx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2135:
	movq	33232(%r10), %rdi
	xorl	%eax, %eax
	xorl	%edx, %edx
	movq	$0, 33192(%r10)
	movq	$0, 33200(%r10)
	movq	$0, 33208(%r10)
	movl	$0, 33216(%r10)
	movw	%ax, 33220(%r10)
	movw	%dx, 33222(%r10)
	movl	$0, 33224(%r10)
	testq	%rdi, %rdi
	je	.Lhrdbf_2130
	movq	33248(%r10), %rsi
	movq	%rbx, %rax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2130
	movq	$0, 33232(%r10)
	movq	$0, 33248(%r10)
.Lhrdbf_2130:
	movq	33240(%r10), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2133
	movq	33256(%r10), %rsi
	movq	%rbx, %rax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2133
	movq	$0, 33240(%r10)
	movq	$0, 33256(%r10)
.Lhrdbf_2133:
	movq	%r10, %rdi
	addq	$41576, %r10
	call .Lhrdbf_entry_hrdbf_file_close
	cmpq	$hrdbf_wa_tab+332608, %r10
	jne	.Lhrdbf_2135
	xorl	%edx, %edx
	movl	$60, %eax
	movl	$1, %edi
	movq	%rdx, %rsi
	syscall
	.size	hrdbf_app_exit, .-hrdbf_app_exit
	.p2align 4
	.type	hrdbf_app_fail, @function
hrdbf_app_fail:
.Lhrdbf_entry_hrdbf_app_fail:
	xorl	%edx, %edx
	cmpb	$0, (%rdi)
	movq	%rdi, %rsi
	je	.Lhrdbf_2139
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2140:
	addq	$1, %rdx
	cmpb	$0, (%rsi,%rdx)
	jne	.Lhrdbf_2140
.Lhrdbf_2139:
	movl	$1, %eax
	movl	$2, %edi
	syscall
	call .Lhrdbf_entry_hrdbf_app_exit
	.size	hrdbf_app_fail, .-hrdbf_app_fail
	.section	.rodata
.Lhrdbf_C81:
	.byte 104,98,99,58,32,68,66,70,32,110,111,32,119,111,114,107,97,114,101,97,32,105,115,32,111,112,101,110,10,0
	.section	.rodata
	.align 8
.Lhrdbf_C82:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,100,101,99,111,100,105,110,103,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C83:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C84:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_app_get_ord, @function
hrdbf_app_get_ord:
.Lhrdbf_entry_hrdbf_app_get_ord:
	pushq	%rbx
	subq	$336, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_2167
	testq	%rdi, %rdi
	jle	.Lhrdbf_2145
	leaq	hrdbf_wa_tab(%rax), %r8
	movzwl	36(%r8), %eax
	cmpq	%rdi, %rax
	jge	.Lhrdbf_2146
.Lhrdbf_2145:
	movl	$1, %eax
	xorl	%edx, %edx
.Lhrdbf_2147:
	addq	$336, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2146:
	movq	%rsi, %rbx
	movq	%rsp, %rdx
	movl	%edi, %esi
	movq	%r8, %rdi
	call .Lhrdbf_entry_hrdbf_get
	testl	%eax, %eax
	jne	.Lhrdbf_2168
	movzbl	(%rsp), %ecx
	cmpb	$67, %cl
	je	.Lhrdbf_2169
	cmpb	$77, %cl
	je	.Lhrdbf_2170
	cmpb	$66, %cl
	je	.Lhrdbf_2171
	subl	$61, %ecx
	cmpb	$23, %cl
	ja	.Lhrdbf_2160
	movl	$1, %eax
	salq	%cl, %rax
	testl	$135712, %eax
	jne	.Lhrdbf_2159
	testl	$8388617, %eax
	jne	.Lhrdbf_2161
	cmpb	$7, %cl
	je	.Lhrdbf_2172
.Lhrdbf_2160:
	movzbl	56(%rsp), %edx
	movl	$3, %eax
	jmp	.Lhrdbf_2147
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2170:
	movq	8(%rsp), %rdi
	leaq	80(%rsp), %rax
	movb	$0, 80(%rsp)
	movq	64(%rsp), %rsi
	testq	%rdi, %rdi
	cmove	%rax, %rdi
	call	*%rbx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.Lhrdbf_2173
.Lhrdbf_2157:
	addq	$336, %rsp
	movl	$4, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2169:
	movq	8(%rsp), %rdi
	movzbl	1(%rsp), %esi
	testq	%rdi, %rdi
	je	.Lhrdbf_2174
.Lhrdbf_2150:
	call	*%rbx
	movq	%rax, %rdx
	testq	%rax, %rax
	jne	.Lhrdbf_2157
	movl	$.Lhrdbf_C83, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2171:
	cmpb	$0, 24(%rsp)
	jne	.Lhrdbf_2175
.Lhrdbf_2159:
	movzbl	2(%rsp), %eax
	movzbl	1(%rsp), %edx
	salq	$8, %rax
	salq	$16, %rdx
	orq	%rdx, %rax
	movq	16(%rsp), %rdx
	orq	$12, %rax
	jmp	.Lhrdbf_2147
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2175:
	movzbl	2(%rsp), %eax
	movq	32(%rsp), %rdx
	salq	$8, %rax
	orq	$5, %rax
	jmp	.Lhrdbf_2147
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2174:
	leaq	80(%rsp), %rax
	leaq	(%rax,%rsi), %rdx
	testq	%rsi, %rsi
	je	.Lhrdbf_2153
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2152:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_2152
.Lhrdbf_2153:
	leaq	80(%rsp), %rdi
	jmp	.Lhrdbf_2150
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2161:
	movq	48(%rsp), %rdx
	movl	$17, %eax
	jmp	.Lhrdbf_2147
.Lhrdbf_2172:
	movl	40(%rsp), %edx
	movl	$11, %eax
	jmp	.Lhrdbf_2147
.Lhrdbf_2167:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2168:
	movl	$.Lhrdbf_C82, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2173:
	movl	$.Lhrdbf_C84, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_get_ord, .-hrdbf_app_get_ord
	.section	.rodata
.Lhrdbf_C85:
	.byte 10,0
	.text
	.p2align 4
	.type	hrdbf_app_field_missing, @function
hrdbf_app_field_missing:
.Lhrdbf_entry_hrdbf_app_field_missing:
	pushq	%rbx
	movl	$1, %ebx
	movq	%rdi, %r8
	movq	%rsi, %r9
	movl	$2, %edi
	movq	%rbx, %rax
	movl	$hrdbf_app_pre_field, %esi
	movl	$43, %edx
	syscall
	movq	%rbx, %rax
	movq	%r8, %rsi
	movq	%r9, %rdx
	syscall
	movl	$.Lhrdbf_C85, %esi
	movq	%rbx, %rax
	movq	%rbx, %rdx
	syscall
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$41576, %r10, %r10
	leaq	hrdbf_wa_tab+33192(%r10), %rdi
	call .Lhrdbf_entry_hrntx_file_close
	leaq	hrdbf_wa_tab(%r10), %rdi
	call .Lhrdbf_entry_hrdbf_file_close
	xorl	%edx, %edx
	movl	$60, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
	syscall
	.size	hrdbf_app_field_missing, .-hrdbf_app_field_missing
	.section	.rodata
.Lhrdbf_C86:
	.string	"table format not supported"
	.section	.rodata
	.align 8
.Lhrdbf_C87:
	.byte 104,98,99,58,32,68,66,70,32,102,105,108,101,110,97,109,101,32,108,101,110,103,116,104,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbf_C88:
	.byte 104,98,99,58,32,68,66,70,32,102,105,108,101,110,97,109,101,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.section	.rodata
.Lhrdbf_C89:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.section	.rodata
	.align 8
.Lhrdbf_C90:
	.byte 104,98,99,58,32,68,66,70,32,111,112,101,110,32,109,111,100,101,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbf_C91:
	.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,108,111,110,103,101,114,32,116,104,97,110,32,54,51,32,99,104,97,114,97,99,116,101,114,115,10,0
	.align 8
.Lhrdbf_C92:
	.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,97,108,114,101,97,100,121,32,105,110,32,117,115,101,32,98,121,32,97,110,111,116,104,101,114,32,111,112,101,110,32,119,111,114,107,97,114,101,97,10,0
	.section	.rodata
.Lhrdbf_C93:
	.string	"hbc: DBF open rejected: "
	.section	.rodata
	.align 8
.Lhrdbf_C94:
	.byte 104,98,99,58,32,68,66,70,32,111,110,108,121,32,56,32,119,111,114,107,97,114,101,97,115,32,97,114,101,32,115,117,112,112,111,114,116,101,100,32,40,85,83,69,32,78,69,87,32,119,105,116,104,32,97,108,108,32,111,102,32,116,104,101,109,32,111,112,101,110,41,10,0
	.text
	.p2align 4
	.type	hrdbf_app_open_impl, @function
hrdbf_app_open_impl:
.Lhrdbf_entry_hrdbf_app_open_impl:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$4096, %rsp
	orq	$0, (%rsp)
	subq	$104, %rsp
	movq	4256(%rsp), %r12
	movq	%rdi, %rbp
	movq	%rcx, %r11
	testq	%rdx, %rdx
	je	.Lhrdbf_2179
	movl	$hrdbf_wa_tab+40, %ecx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2181:
	cmpb	$0, (%rcx)
	je	.Lhrdbf_2180
	addl	$1, %eax
	addq	$41576, %rcx
	cmpl	$8, %eax
	jne	.Lhrdbf_2181
	movl	$.Lhrdbf_C94, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2180:
	movl	%eax, hrdbf_wa_cur(%rip)
.Lhrdbf_2179:
	leaq	-1(%rsi), %rax
	cmpq	$4094, %rax
	ja	.Lhrdbf_2264
	xorl	%r10d, %r10d
	jmp	.Lhrdbf_2183
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2231:
	movq	%rbx, %r10
.Lhrdbf_2183:
	movzbl	0(%rbp,%r10), %eax
	testb	%al, %al
	je	.Lhrdbf_2265
	leaq	1(%r10), %rbx
	movb	%al, 96(%rsp,%r10)
	leaq	96(%rsp), %r13
	cmpq	%rbx, %rsi
	jne	.Lhrdbf_2231
	movl	hrdbf_wa_cur(%rip), %r15d
	movq	%r9, 24(%rsp)
	movq	%r8, 16(%rsp)
	imulq	$41576, %r15, %r14
	movq	%r11, 8(%rsp)
	movb	$0, 96(%rsp,%rsi)
	leaq	hrdbf_wa_tab+33192(%r14), %rdi
	call .Lhrdbf_entry_hrntx_file_close
	movq	8(%rsp), %r11
	movq	16(%rsp), %r8
	testl	%eax, %eax
	movq	24(%rsp), %r9
	jne	.Lhrdbf_2266
	xorl	%eax, %eax
	testq	%r11, %r11
	leaq	hrdbf_wa_tab(%r14), %rdi
	setne	%al
	movq	$0, 33272(%rdi)
	movq	$0, 33280(%rdi)
	movl	$0, 41496(%rdi)
	movb	$0, 37400(%rdi)
	movl	%eax, 33288(%rdi)
	cmpq	$2, %r8
	ja	.Lhrdbf_2267
	sete	%al
	xorl	%ecx, %ecx
	movzbl	%al, %eax
	movl	%eax, 41500(%rdi)
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2188:
	movzbl	0(%rbp,%rax), %esi
	movq	%rax, %rdx
	addq	$1, %rax
	cmpb	$47, %sil
	cmove	%rax, %rcx
	cmpq	%rdx, %r10
	jne	.Lhrdbf_2188
	cmpq	%rbx, %rcx
	jnb	.Lhrdbf_2189
	movq	%rcx, %rax
	jmp	.Lhrdbf_2191
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2232:
	movq	%rdx, %rax
.Lhrdbf_2191:
	cmpb	$46, 0(%rbp,%rax)
	leaq	1(%rax), %rdx
	cmove	%rax, %rbx
	cmpq	%r10, %rax
	jne	.Lhrdbf_2232
	imulq	$41576, %r15, %rax
	movq	%rbx, hrdbf_wa_tab+37392(%rax)
	testq	%rbx, %rbx
	je	.Lhrdbf_2192
.Lhrdbf_2229:
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2194:
	movzbl	0(%rbp,%rdx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %esi
	cmpb	$26, %r10b
	cmovb	%esi, %eax
	movb	%al, hrdbf_wa_tab+33292(%r14,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	ja	.Lhrdbf_2194
	testq	%r9, %r9
	je	.Lhrdbf_2268
.Lhrdbf_2195:
	xorl	%eax, %eax
	leaq	31(%rsp), %rsi
	testq	%r12, %r12
	jne	.Lhrdbf_2198
	jmp	.Lhrdbf_2196
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2200:
	cmpq	$63, %rax
	je	.Lhrdbf_2201
.Lhrdbf_2198:
	movzbl	(%r9,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r10b
	cmovb	%ecx, %edx
	movb	%dl, (%rsi,%rax)
	cmpq	%rax, %r12
	jne	.Lhrdbf_2200
.Lhrdbf_2196:
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_2208
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2204:
	addq	$1, %rcx
	addq	$41576, %rdx
	cmpq	$8, %rcx
	je	.Lhrdbf_2269
.Lhrdbf_2208:
	cmpq	%rcx, %r15
	je	.Lhrdbf_2204
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.Lhrdbf_2204
	cmpq	%r12, hrdbf_wa_tab+41568(%rdx)
	jne	.Lhrdbf_2204
	testq	%r12, %r12
	je	.Lhrdbf_2205
	xorl	%eax, %eax
	leaq	32(%rsp), %rsi
	jmp	.Lhrdbf_2207
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2270:
	addq	$1, %rax
	cmpq	%rax, %r12
	je	.Lhrdbf_2205
.Lhrdbf_2207:
	movzbl	(%rsi,%rax), %r11d
	cmpb	%r11b, hrdbf_wa_tab+41504(%rax,%rdx)
	je	.Lhrdbf_2270
	cmpq	%rax, %r12
	jne	.Lhrdbf_2204
.Lhrdbf_2205:
	movl	$.Lhrdbf_C92, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2269:
	xorl	%eax, %eax
	leaq	32(%rsp), %rsi
	testq	%r12, %r12
	je	.Lhrdbf_2212
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2209:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, hrdbf_wa_tab+41504(%r14,%rax)
	addq	$1, %rax
	cmpq	%rax, %r12
	jne	.Lhrdbf_2209
.Lhrdbf_2212:
	imulq	$41576, %r15, %rbp
	movq	%rdi, 8(%rsp)
	movl	%r8d, %r10d
	addq	$hrdbf_wa_tab, %rbp
	movq	%r12, 41568(%rbp)
	movb	$0, 33025(%rbp)
	call .Lhrdbf_entry_hrdbf_file_close
	movq	8(%rsp), %rdi
	testl	%eax, %eax
	jne	.Lhrdbf_2210
	movl	%r10d, %edx
	movq	%r13, %rsi
	call .Lhrdbf_entry_hrdbf_file_open.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_2210
	movl	33288(%rbp), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_2178
	leaq	4(%rbx), %rax
	cmpq	$4095, %rax
	jbe	.Lhrdbf_2271
.Lhrdbf_2178:
	addq	$4200, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2268:
	cmpq	%rbx, %rcx
	jnb	.Lhrdbf_2233
	movq	%rbx, %r12
	leaq	31(%rsp), %rsi
	leaq	0(%rbp,%rcx), %r10
	xorl	%eax, %eax
	subq	%rcx, %r12
	jmp	.Lhrdbf_2197
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2203:
	cmpq	$63, %rax
	je	.Lhrdbf_2201
.Lhrdbf_2197:
	movzbl	(%r10,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r9d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r9b
	cmovb	%ecx, %edx
	movb	%dl, (%rsi,%rax)
	cmpq	%r12, %rax
	jne	.Lhrdbf_2203
	jmp	.Lhrdbf_2196
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2201:
	movl	$.Lhrdbf_C91, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2271:
	movb	$46, 96(%rsp,%rbx)
	xorl	%r10d, %r10d
	movl	$257, %r9d
	movq	$-100, %rdi
	movb	$99, 97(%rsp,%rbx)
	movl	$524288, %edx
	movb	$100, 98(%rsp,%rbx)
	movb	$120, 99(%rsp,%rbx)
	movb	$0, 100(%rsp,%rbx)
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2223:
	movq	%r9, %rax
	movq	%r13, %rsi
	syscall
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.Lhrdbf_2223
	cmpq	$-2, %rax
	je	.Lhrdbf_2178
	cmpq	$-20, %rax
	je	.Lhrdbf_2178
	testq	%rax, %rax
	js	.Lhrdbf_2224
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
	syscall
.Lhrdbf_2224:
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$41576, %rbp, %rax
	movl	hrdbf_wa_tab+41500(%rax), %edx
	leaq	hrdbf_wa_tab(%rax), %r12
	testl	%edx, %edx
	je	.Lhrdbf_2225
	movl	$4, 41496(%r12)
	jmp	.Lhrdbf_2178
.Lhrdbf_2192:
	testq	%r9, %r9
	jne	.Lhrdbf_2195
.Lhrdbf_2233:
	xorl	%r12d, %r12d
	jmp	.Lhrdbf_2196
.Lhrdbf_2189:
	imulq	$41576, %r15, %rax
	movq	%rbx, hrdbf_wa_tab+37392(%rax)
	jmp	.Lhrdbf_2229
.Lhrdbf_2225:
	leaq	hrdbf_wa_tab+33192(%rax), %r10
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbf_2226
	movl	$1, %ecx
	movq	%r12, %rdx
	movq	%r13, %rsi
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrntx_file_open.part.0
	movl	hrdbf_wa_cur(%rip), %ebp
	testl	%eax, %eax
	jne	.Lhrdbf_2226
	movl	hrdbf_wa_cur(%rip), %ecx
	addq	$5, %rbx
	xorl	%eax, %eax
	imulq	$41576, %rcx, %rcx
	movl	$1, hrdbf_wa_tab+41496(%rcx)
.Lhrdbf_2228:
	movzbl	0(%r13,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37400(%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.Lhrdbf_2228
	jmp	.Lhrdbf_2178
.Lhrdbf_2226:
	imulq	$41576, %rbp, %rbp
	movl	$3, hrdbf_wa_tab+41496(%rbp)
	jmp	.Lhrdbf_2178
.Lhrdbf_2265:
	movl	$.Lhrdbf_C88, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2264:
	movl	$.Lhrdbf_C87, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2210:
	imulq	$41576, %r15, %r15
	leaq	hrdbf_wa_tab+32800(%r14), %r8
	cmpb	$0, hrdbf_wa_tab+33025(%r15)
	je	.Lhrdbf_2215
	leaq	hrdbf_wa_tab+33025(%r14), %r8
.Lhrdbf_2215:
	cmpb	$0, (%r8)
	jne	.Lhrdbf_2216
	subl	$2, %eax
	movl	$.Lhrdbf_C86, %r8d
	cmpl	$6, %eax
	ja	.Lhrdbf_2216
	movq	hrdbf_local_CSWTCH.831(,%rax,8), %r8
.Lhrdbf_2216:
	xorl	%edx, %edx
.Lhrdbf_2217:
	addq	$1, %rdx
	cmpb	$0, .Lhrdbf_C93(%rdx)
	jne	.Lhrdbf_2217
	movl	$1, %eax
	movl	$2, %edi
	movl	$.Lhrdbf_C93, %esi
	syscall
	xorl	%edx, %edx
	cmpb	$0, (%r8)
	je	.Lhrdbf_2218
.Lhrdbf_2219:
	addq	$1, %rdx
	cmpb	$0, (%r8,%rdx)
	jne	.Lhrdbf_2219
.Lhrdbf_2218:
	movl	$1, %r9d
	movl	$2, %edi
	movq	%r8, %rsi
	movq	%r9, %rax
	syscall
	movl	$.Lhrdbf_C85, %esi
	movq	%r9, %rax
	movq	%r9, %rdx
	syscall
	call .Lhrdbf_entry_hrdbf_app_exit
.Lhrdbf_2267:
	movl	$.Lhrdbf_C90, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2266:
	movl	$.Lhrdbf_C89, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_open_impl, .-hrdbf_app_open_impl
	.p2align 4
	.globl	hrdbf_file_open
	.type	hrdbf_file_open, @function
hrdbf_file_open:
.Lhrdbf_entry_hrdbf_file_open:
	endbr64
	pushq	%r12
	movq	%rdi, %r10
	movl	%edx, %r12d
	pushq	%rbp
	movq	%rsi, %rbp
	subq	$8, %rsp
	movb	$0, 33025(%rdi)
	call .Lhrdbf_entry_hrdbf_file_close
	testl	%eax, %eax
	jne	.Lhrdbf_2272
	addq	$8, %rsp
	movl	%r12d, %edx
	movq	%rbp, %rsi
	movq	%r10, %rdi
	popq	%rbp
	popq	%r12
	jmp .Lhrdbf_entry_hrdbf_file_open.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2272:
	addq	$8, %rsp
	popq	%rbp
	popq	%r12
	ret
	.size	hrdbf_file_open, .-hrdbf_file_open
	.p2align 4
	.globl	hrdbf_file_write_record
	.type	hrdbf_file_write_record, @function
hrdbf_file_write_record:
.Lhrdbf_entry_hrdbf_file_write_record:
	endbr64
	movl	32992(%rdi), %edx
	movq	%rdi, %r8
	movl	$6, %eax
	testl	%edx, %edx
	je	.Lhrdbf_2275
	cmpb	$0, 33008(%rdi)
	je	.Lhrdbf_2275
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_2275
	movl	$1, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_2275
	movl	16(%rdi), %edx
	cmpq	%rsi, %rdx
	jb	.Lhrdbf_2275
	leaq	-1(%rsi), %r10
	movzwl	34(%rdi), %edx
	movzwl	32(%rdi), %eax
	movl	$18, %r9d
	movq	%r10, %rsi
	imulq	%rdx, %rsi
	leaq	(%rsi,%rax), %r10
	movq	32960(%rdi), %rsi
	addq	%r10, %rsi
	testq	%rdx, %rdx
	je	.Lhrdbf_2279
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2277:
	movq	33000(%r8), %rdi
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_2277
	testq	%rax, %rax
	jle	.Lhrdbf_2285
	cmpq	%rdx, %rax
	ja	.Lhrdbf_2285
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_2277
.Lhrdbf_2279:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2285:
	movl	$7, %eax
.Lhrdbf_2275:
	ret
	.size	hrdbf_file_write_record, .-hrdbf_file_write_record
	.p2align 4
	.globl	hrdbf_file_append
	.type	hrdbf_file_append, @function
hrdbf_file_append:
.Lhrdbf_entry_hrdbf_file_append:
	endbr64
	movl	32992(%rdi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_2294
	cmpb	$0, 33008(%rdi)
	je	.Lhrdbf_2294
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_2294
	jmp .Lhrdbf_entry_hrdbf_file_append.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2294:
	movl	$6, %eax
	ret
	.size	hrdbf_file_append, .-hrdbf_file_append
	.p2align 4
	.globl	hrdbf_file_write_memo
	.type	hrdbf_file_write_memo, @function
hrdbf_file_write_memo:
.Lhrdbf_entry_hrdbf_file_write_memo:
	endbr64
	movl	32992(%rdi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_2299
	cmpb	$0, 33024(%rdi)
	je	.Lhrdbf_2299
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_2299
	jmp .Lhrdbf_entry_hrdbf_file_write_memo.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2299:
	movl	$6, %eax
	ret
	.size	hrdbf_file_write_memo, .-hrdbf_file_write_memo
	.p2align 4
	.globl	hrntx_close
	.type	hrntx_close, @function
hrntx_close:
.Lhrdbf_entry_hrntx_close:
	endbr64
	movq	$0, (%rdi)
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movl	$0, 32(%rdi)
	ret
	.size	hrntx_close, .-hrntx_close
	.p2align 4
	.globl	hrntx_seek
	.type	hrntx_seek, @function
hrntx_seek:
.Lhrdbf_entry_hrntx_seek:
	endbr64
	pushq	%r15
	movq	%rdi, %r11
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movl	%r8d, %ebp
	pushq	%rbx
	movzwl	28(%rdi), %eax
	movl	%ecx, %ebx
	movl	24(%rdi), %r10d
	movl	$0, (%r9)
	cmpq	%rdx, %rax
	movl	24(%rdi), %r12d
	cmovbe	%rax, %rdx
	movl	32(%rdi), %eax
	testl	%eax, %eax
	jle	.Lhrdbf_2401
	testl	%r10d, %r10d
	je	.Lhrdbf_2309
	movq	(%rdi), %r14
	movq	16(%rdi), %r13
	xorl	%r8d, %r8d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2314:
	movl	%r10d, %edi
	subl	%r8d, %edi
	shrl $1, %edi
	leal	(%rdi,%r8), %eax
	movl	4(%r13,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.Lhrdbf_2344
	xorl	%eax, %eax
	addq	%r14, %rcx
	jmp	.Lhrdbf_2313
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2311:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_2344
.Lhrdbf_2313:
	movzbl	(%rsi,%rax), %r15d
	cmpb	%r15b, (%rcx,%rax)
	je	.Lhrdbf_2311
	jb	.Lhrdbf_2344
	leal	1(%rdi), %r8d
.Lhrdbf_2310:
	cmpl	%r10d, %r8d
	jb	.Lhrdbf_2314
	cmpl	%r12d, %r8d
	jnb	.Lhrdbf_2334
	movl	%r8d, %eax
	leaq	0(%r13,%rax,8), %rax
.Lhrdbf_2317:
	movl	4(%rax), %ecx
	testq	%rdx, %rdx
	je	.Lhrdbf_2319
	xorl	%eax, %eax
	addq	%r14, %rcx
	jmp	.Lhrdbf_2320
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2402:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_2319
.Lhrdbf_2320:
	movzbl	(%rsi,%rax), %edi
	cmpb	%dil, (%rcx,%rax)
	je	.Lhrdbf_2402
.Lhrdbf_2334:
	testl	%ebx, %ebx
	je	.Lhrdbf_2305
	testl	%ebp, %ebp
	jne	.Lhrdbf_2403
	movl	%r8d, %r12d
.Lhrdbf_2305:
	popq	%rbx
	movl	%r12d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2344:
	movl	%edi, %r10d
	jmp	.Lhrdbf_2310
.Lhrdbf_2401:
	testl	%r10d, %r10d
	je	.Lhrdbf_2404
	movq	(%rdi), %r14
	movq	16(%rdi), %r13
	xorl	%r8d, %r8d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2331:
	movl	%r10d, %edi
	subl	%r8d, %edi
	shrl $1, %edi
	leal	(%rdi,%r8), %eax
	movl	4(%r13,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.Lhrdbf_2348
	xorl	%eax, %eax
	addq	%r14, %rcx
	jmp	.Lhrdbf_2330
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2328:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_2348
.Lhrdbf_2330:
	movzbl	(%rsi,%rax), %r15d
	cmpb	%r15b, (%rcx,%rax)
	je	.Lhrdbf_2328
	jnb	.Lhrdbf_2348
	leal	1(%rdi), %r8d
.Lhrdbf_2327:
	cmpl	%r10d, %r8d
	jb	.Lhrdbf_2331
	cmpl	%r12d, %r8d
	jnb	.Lhrdbf_2334
	movl	%r8d, %eax
	leaq	0(%r13,%rax,8), %rax
.Lhrdbf_2333:
	movl	4(%rax), %ecx
	testq	%rdx, %rdx
	je	.Lhrdbf_2335
	xorl	%eax, %eax
	addq	%r14, %rcx
	jmp	.Lhrdbf_2336
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2405:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_2335
.Lhrdbf_2336:
	movzbl	(%rsi,%rax), %edi
	cmpb	%dil, (%rcx,%rax)
	je	.Lhrdbf_2405
	jmp	.Lhrdbf_2334
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2348:
	movl	%edi, %r10d
	jmp	.Lhrdbf_2327
.Lhrdbf_2403:
	leal	-1(%r8), %eax
	testl	%r8d, %r8d
	popq	%rbx
	popq	%rbp
	cmovne	%eax, %r12d
	movl	%r12d, %eax
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_2319:
	movl	$1, (%r9)
	movl	%r8d, %r12d
	testl	%ebp, %ebp
	je	.Lhrdbf_2305
	movl	24(%r11), %r9d
	cmpl	%r8d, %r9d
	jbe	.Lhrdbf_2337
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2326:
	movl	%r9d, %edi
	subl	%r8d, %edi
	shrl $1, %edi
	leal	(%rdi,%r8), %eax
	movl	4(%r13,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.Lhrdbf_2322
	xorl	%eax, %eax
	addq	%r14, %rcx
	jmp	.Lhrdbf_2325
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2323:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_2322
.Lhrdbf_2325:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, (%rcx,%rax)
	je	.Lhrdbf_2323
	jnb	.Lhrdbf_2322
	movl	%edi, %r9d
.Lhrdbf_2324:
	cmpl	%r9d, %r8d
	jb	.Lhrdbf_2326
.Lhrdbf_2337:
	leal	-1(%r8), %r12d
	popq	%rbx
	popq	%rbp
	movl	%r12d, %eax
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2322:
	leal	1(%rdi), %r8d
	jmp	.Lhrdbf_2324
.Lhrdbf_2335:
	movl	$1, (%r9)
	movl	%r8d, %r12d
	testl	%ebp, %ebp
	je	.Lhrdbf_2305
	movl	24(%r11), %r9d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2396:
	cmpl	%r9d, %r8d
	jnb	.Lhrdbf_2337
	movl	%r9d, %edi
	subl	%r8d, %edi
	shrl $1, %edi
	leal	(%rdi,%r8), %eax
	movl	4(%r13,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.Lhrdbf_2338
	xorl	%eax, %eax
	addq	%r14, %rcx
	jmp	.Lhrdbf_2341
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2339:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_2338
.Lhrdbf_2341:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, (%rcx,%rax)
	je	.Lhrdbf_2339
	jb	.Lhrdbf_2338
	movl	%edi, %r9d
	jmp	.Lhrdbf_2396
.Lhrdbf_2338:
	leal	1(%rdi), %r8d
	jmp	.Lhrdbf_2396
.Lhrdbf_2309:
	testl	%r12d, %r12d
	je	.Lhrdbf_2305
	movq	16(%rdi), %r13
	movq	(%rdi), %r14
	xorl	%r8d, %r8d
	movq	%r13, %rax
	jmp	.Lhrdbf_2317
.Lhrdbf_2404:
	testl	%r12d, %r12d
	je	.Lhrdbf_2305
	movq	16(%rdi), %r13
	movq	(%rdi), %r14
	xorl	%r8d, %r8d
	movq	%r13, %rax
	jmp	.Lhrdbf_2333
	.size	hrntx_seek, .-hrntx_seek
	.p2align 4
	.globl	hrntx_build
	.type	hrntx_build, @function
hrntx_build:
.Lhrdbf_entry_hrntx_build:
	endbr64
	pushq	%r15
	movq	%rdx, %r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$136, %rsp
	movzwl	28(%rdx), %eax
	movw	%ax, 16(%rsp)
	movzwl	30(%rdx), %eax
	movl	16(%rcx), %edx
	testq	%rdi, %rdi
	je	.Lhrdbf_2410
	movq	%rsi, %r13
	testq	%rsi, %rsi
	je	.Lhrdbf_2410
	cmpb	$0, 40(%rcx)
	movq	%rcx, %r14
	je	.Lhrdbf_2410
	cmpw	$0, 16(%rsp)
	je	.Lhrdbf_2410
	movq	%r8, %rbp
	testq	%r8, %r8
	je	.Lhrdbf_2410
	movl	%edx, %ecx
	movq	%rcx, %rdx
	movq	%rcx, 32(%rsp)
	salq	$4, %rdx
	cmpq	%r9, %rdx
	ja	.Lhrdbf_2410
	salq	$4, %rax
	movq	%rdi, %r12
	leaq	(%r14,%rax), %r10
	movzbl	75(%r10), %eax
	cmpb	$64, %al
	sete	%dl
	cmpb	$84, %al
	sete	%al
	movl	%edx, %ecx
	orl	%eax, %ecx
	cmpq	$0, 192(%rsp)
	jne	.Lhrdbf_2449
	testb	%cl, %cl
	jne	.Lhrdbf_2410
.Lhrdbf_2449:
	movzwl	18(%r13), %edi
	movw	%di, 108(%rsp)
	testw	%di, %di
	je	.Lhrdbf_2410
	movzwl	16(%rsp), %ebx
	movzwl	%di, %esi
	leaq	4(%rsi,%rsi), %rdx
	movq	%rsi, 56(%rsp)
	leaq	8(%rbx), %rax
	movq	%rdx, 112(%rsp)
	movq	%rax, 96(%rsp)
	imulq	%rsi, %rax
	addq	%rdx, %rax
	cmpq	$1024, %rax
	ja	.Lhrdbf_2410
	movq	%rsi, %rax
	addq	$1, %rax
	movq	%rax, 48(%rsp)
	movq	32(%rsp), %rax
	cmpq	%rsi, %rax
	ja	.Lhrdbf_2412
	testq	%rax, %rax
	je	.Lhrdbf_2479
.Lhrdbf_2413:
	movq	192(%rsp), %rax
	movq	%r13, 72(%rsp)
	xorl	%r8d, %r8d
	movq	%rbx, 40(%rsp)
	movq	%r8, %rbx
	movq	%rax, %r13
	movq	%r14, %rax
	movq	%r12, 64(%rsp)
	movq	%rbp, %r14
	movq	%r15, 80(%rsp)
	movq	32(%rsp), %r12
	movq	%r10, %r15
	movq	%rax, %r9
	movq	%rbp, 88(%rsp)
	movl	%ecx, %ebp
	jmp	.Lhrdbf_2419
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2415:
	addq	$1, %rbx
	movq	%rdx, 8(%r14)
	movq	%r8, %r13
	addq	$16, %r14
	cmpq	%rbx, %r12
	jbe	.Lhrdbf_2480
.Lhrdbf_2419:
	movzwl	78(%r15), %esi
	movzwl	32(%r9), %edx
	leaq	17(%r13), %r8
	addq	%rsi, %rdx
	movzwl	34(%r9), %esi
	imulq	%rbx, %rsi
	addq	%rsi, %rdx
	leal	1(%rbx), %esi
	addq	(%r9), %rdx
	movl	%esi, (%r14)
	testb	%bpl, %bpl
	je	.Lhrdbf_2415
	movl	(%rdx), %edi
	movl	4(%rdx), %esi
	movl	%edi, %eax
	orl	%esi, %eax
	je	.Lhrdbf_2481
	movq	%r13, %rdx
	movq	%r9, 24(%rsp)
	movq	%r8, 8(%rsp)
	call .Lhrdbf_entry_hrntx_ts_key.part.0
	movq	24(%rsp), %r9
	movq	8(%rsp), %r8
.Lhrdbf_2418:
	movq	%r13, %rdx
	jmp	.Lhrdbf_2415
.Lhrdbf_2412:
	movq	56(%rsp), %rdi
	movq	%rdi, %rax
	imulq	%rdi, %rax
	cmpq	%rax, 32(%rsp)
	jbe	.Lhrdbf_2413
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2410:
	xorl	%eax, %eax
.Lhrdbf_2406:
	addq	$136, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_2480:
	cmpq	$1, 32(%rsp)
	movq	40(%rsp), %rbx
	movq	64(%rsp), %r12
	movq	72(%rsp), %r13
	movq	80(%rsp), %r15
	movq	88(%rsp), %rbp
	jbe	.Lhrdbf_2444
	movq	%r12, 24(%rsp)
	movl	32(%r15), %r10d
	leaq	16(%rbp), %r9
	movl	$1, %ecx
	movq	32(%rsp), %r11
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2431:
	movl	(%r9), %r8d
	movq	8(%r9), %rdx
	movq	%r9, %r12
	testl	%r10d, %r10d
	je	.Lhrdbf_2422
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2421:
	movl	-16(%r12), %r14d
	movq	-8(%r12), %rsi
	movq	%r12, %rdi
	xorl	%eax, %eax
	movl	%r14d, 8(%rsp)
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2427:
	movzbl	(%rsi,%rax), %r14d
	cmpb	%r14b, (%rdx,%rax)
	jne	.Lhrdbf_2482
	addq	$1, %rax
	cmpq	%rax, %rbx
	ja	.Lhrdbf_2427
	movl	8(%rsp), %r14d
	cmpl	%r8d, %r14d
	jbe	.Lhrdbf_2425
.Lhrdbf_2426:
	movdqu	-16(%r12), %xmm0
	subq	$16, %r12
	movups	%xmm0, 16(%r12)
	cmpq	%rbp, %r12
	jne	.Lhrdbf_2421
	jmp	.Lhrdbf_2423
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2422:
	movl	-16(%r12), %r14d
	movq	-8(%r12), %rsi
	movq	%r12, %rdi
	xorl	%eax, %eax
	movl	%r14d, 8(%rsp)
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2430:
	movzbl	(%rsi,%rax), %r14d
	cmpb	%r14b, (%rdx,%rax)
	jne	.Lhrdbf_2483
	addq	$1, %rax
	cmpq	%rax, %rbx
	ja	.Lhrdbf_2430
	movl	8(%rsp), %r14d
	cmpl	%r8d, %r14d
	jbe	.Lhrdbf_2425
.Lhrdbf_2429:
	movdqu	-16(%r12), %xmm1
	subq	$16, %r12
	movups	%xmm1, 16(%r12)
	cmpq	%r12, %rbp
	jne	.Lhrdbf_2422
.Lhrdbf_2423:
	movq	%rbp, %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2425:
	addq	$1, %rcx
	movl	%r8d, (%rdi)
	addq	$16, %r9
	movq	%rdx, 8(%rdi)
	cmpq	%rcx, %r11
	jne	.Lhrdbf_2431
	movq	24(%rsp), %r12
.Lhrdbf_2444:
	movq	32(%rsp), %rax
	movq	56(%rsp), %rcx
	xorl	%edx, %edx
	leaq	1(%rax,%rcx), %rax
	divq	48(%rsp)
	movq	%rax, 64(%rsp)
	cmpq	%rcx, %rax
	ja	.Lhrdbf_2410
	cmpq	$1, %rax
	jbe	.Lhrdbf_2414
	movl	32(%r15), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_2410
.Lhrdbf_2414:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2433:
	movzbl	0(%r13,%rax), %edx
	movb	%dl, (%r12,%rax)
	addq	$1, %rax
	cmpq	$1024, %rax
	jne	.Lhrdbf_2433
	movq	64(%rsp), %rax
	testq	%rax, %rax
	je	.Lhrdbf_2434
	subq	$1, %rax
	movq	%rbp, 88(%rsp)
	movq	112(%rsp), %r14
	leaq	1024(%r12), %r13
	movq	%rax, 80(%rsp)
	movq	32(%rsp), %rax
	movq	$0, 40(%rsp)
	movq	%rax, 72(%rsp)
	movzwl	108(%rsp), %eax
	movq	$0, 24(%rsp)
	shrw	$8, %ax
	movq	%r12, 120(%rsp)
	movq	96(%rsp), %r12
	movw	%ax, 110(%rsp)
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2437:
	movq	80(%rsp), %rcx
	cmpq	%rcx, 24(%rsp)
	je	.Lhrdbf_2484
	movzbl	108(%rsp), %eax
	movzwl	16(%rsp), %ebx
	movb	%al, 0(%r13)
	movzbl	110(%rsp), %eax
	movb	%al, 1(%r13)
	movq	56(%rsp), %rax
	movq	%rax, 8(%rsp)
.Lhrdbf_2436:
	movq	40(%rsp), %rax
	movq	88(%rsp), %rdi
	xorl	%r15d, %r15d
	salq	$4, %rax
	leaq	(%rdi,%rax), %rbp
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2439:
	pushq	%rbx
	movl	0(%rbp), %r9d
	movq	%r15, %rsi
	xorl	%r8d, %r8d
	pushq	8(%rbp)
	movq	%r12, %rcx
	movq	%r14, %rdx
	movq	%r13, %rdi
	addq	$1, %r15
	addq	$16, %rbp
	call .Lhrdbf_entry_hrdbf_local_nxputslot
	popq	%r11
	popq	%rax
	cmpq	%r15, 8(%rsp)
	jne	.Lhrdbf_2439
.Lhrdbf_2440:
	pushq	%rbx
	movq	%r12, %rcx
	movq	%r14, %rdx
	movq	%r13, %rdi
	pushq	$0
	movq	24(%rsp), %rsi
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	addq	$1024, %r13
	call .Lhrdbf_entry_hrdbf_local_nxputslot
	movq	40(%rsp), %rax
	movq	64(%rsp), %rcx
	addq	%rcx, 56(%rsp)
	subq	%rcx, 88(%rsp)
	addq	$1, %rax
	popq	%rdx
	popq	%rcx
	cmpq	%rax, 64(%rsp)
	je	.Lhrdbf_2485
	movq	%rax, 24(%rsp)
	jmp	.Lhrdbf_2437
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2483:
	jb	.Lhrdbf_2429
	jmp	.Lhrdbf_2425
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2482:
	jb	.Lhrdbf_2425
	jmp	.Lhrdbf_2426
.Lhrdbf_2484:
	movq	72(%rsp), %rax
	cmpq	%rax, 56(%rsp)
	jb	.Lhrdbf_2410
	movzbl	%ah, %ecx
	movb	%al, 0(%r13)
	movzwl	16(%rsp), %ebx
	movb	%cl, 1(%r13)
	testq	%rax, %rax
	jne	.Lhrdbf_2446
	movq	$0, 8(%rsp)
	jmp	.Lhrdbf_2440
.Lhrdbf_2481:
	movq	%r13, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2417:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %r8
	jne	.Lhrdbf_2417
	jmp	.Lhrdbf_2418
.Lhrdbf_2446:
	movq	72(%rsp), %rax
	movq	%rax, 8(%rsp)
	jmp	.Lhrdbf_2436
.Lhrdbf_2485:
	movq	64(%rsp), %rdi
	movq	120(%rsp), %r12
	movq	88(%rsp), %rbp
	cmpq	$1, %rdi
	je	.Lhrdbf_2434
	movq	24(%rsp), %rax
	movl	$1, %r14d
	movq	%r12, 16(%rsp)
	addq	$2, %rax
	salq	$10, %rax
	leaq	(%r12,%rax), %r15
	movq	%rax, %r13
	movl	%edi, %eax
	movq	%rbp, %r12
	subl	$1, %eax
	movq	%r13, 8(%rsp)
	movl	%ebx, %ebp
	movq	112(%rsp), %r13
	movw	%ax, (%r15)
	movq	%r15, %rbx
	movq	%r14, %r15
	movq	56(%rsp), %r14
	jmp	.Lhrdbf_2441
.Lhrdbf_2448:
	movq	%r8, %r15
.Lhrdbf_2441:
	leaq	-1(%r15), %rsi
	cmpq	%r14, 32(%rsp)
	jbe	.Lhrdbf_2410
	movq	%r14, %rdx
	pushq	%rbp
	movl	%r15d, %r8d
	movq	%rbx, %rdi
	salq	$4, %rdx
	sall	$10, %r8d
	pushq	8(%r12,%rdx)
	movl	(%r12,%rdx), %r9d
	movq	%r13, %rdx
	movq	112(%rsp), %rcx
	call .Lhrdbf_entry_hrdbf_local_nxputslot
	addq	64(%rsp), %r14
	leaq	1(%r15), %r8
	popq	%r9
	popq	%r10
	cmpq	%r15, 24(%rsp)
	jne	.Lhrdbf_2448
	movq	8(%rsp), %r13
	movq	16(%rsp), %r12
	pushq	%rbp
	movq	%rbx, %rdi
	pushq	$0
	movq	112(%rsp), %rcx
	xorl	%r9d, %r9d
	sall	$10, %r8d
	movq	128(%rsp), %rdx
	movq	40(%rsp), %rsi
	call .Lhrdbf_entry_hrdbf_local_nxputslot
	movq	%r13, %rax
	movl	%r13d, %ecx
	movl	%r13d, %edx
	shrl	$16, %ecx
	movzbl	%ah, %esi
	shrl	$24, %edx
	popq	%rax
	movl	$2, %eax
	popq	%rdi
.Lhrdbf_2442:
	addq	64(%rsp), %rax
	movb	$0, 4(%r12)
	movb	%sil, 5(%r12)
	salq	$10, %rax
	movb	%cl, 6(%r12)
	movb	%dl, 7(%r12)
	jmp	.Lhrdbf_2406
.Lhrdbf_2479:
	movq	$1, 64(%rsp)
	jmp	.Lhrdbf_2414
.Lhrdbf_2434:
	movl	$4, %esi
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.Lhrdbf_2442
	.size	hrntx_build, .-hrntx_build
	.p2align 4
	.globl	hrcdx_build
	.type	hrcdx_build, @function
hrcdx_build:
.Lhrdbf_entry_hrcdx_build:
	endbr64
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$424, %rsp
	movzwl	28(%rdx), %r14d
	movzwl	30(%rdx), %r15d
	movl	16(%rcx), %r11d
	testq	%rdi, %rdi
	je	.Lhrdbf_2491
	movq	%rsi, %rbp
	testq	%rsi, %rsi
	je	.Lhrdbf_2491
	cmpb	$0, 40(%rcx)
	movq	%rcx, %rbx
	je	.Lhrdbf_2491
	testw	%r14w, %r14w
	je	.Lhrdbf_2491
	movq	%r8, %r13
	testq	%r8, %r8
	je	.Lhrdbf_2491
	movl	%r11d, %r10d
	movq	%r10, %rax
	salq	$4, %rax
	cmpq	%r9, %rax
	ja	.Lhrdbf_2491
	movl	(%rsi), %eax
	movq	8(%rcx), %rdx
	cmpl	$1023, %eax
	jbe	.Lhrdbf_2491
	testl	$511, %eax
	jne	.Lhrdbf_2491
	subq	$512, %rdx
	cmpq	%rdx, %rax
	ja	.Lhrdbf_2491
	movq	%rdi, %r12
	leaq	(%rsi,%rax), %rdi
	cmpw	$3, (%rdi)
	jne	.Lhrdbf_2491
	cmpw	$1, 2(%rsi,%rax)
	jne	.Lhrdbf_2491
	leaq	128(%rsp), %rdx
	movl	$10, %esi
	movq	%r10, 16(%rsp)
	movl	%r11d, 8(%rsp)
	movq	$512, 120(%rsp)
	movq	%rdi, (%rsp)
	call .Lhrdbf_entry_hrdbf_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbf_2491
	leaq	116(%rsp), %rax
	xorl	%edx, %edx
	movl	$10, %ecx
	pushq	%rax
	movq	8(%rsp), %rdi
	leaq	128(%rsp), %r9
	leaq	168(%rsp), %r8
	leaq	136(%rsp), %rsi
	call .Lhrdbf_entry_hrdbf_local_cxkey
	popq	%rdx
	testl	%eax, %eax
	jne	.Lhrdbf_2491
	movl	116(%rsp), %eax
	movl	%eax, %ecx
	movq	8(%rbx), %rax
	movl	%ecx, 36(%rsp)
	cmpl	$1023, %ecx
	jbe	.Lhrdbf_2491
	testl	$511, %ecx
	jne	.Lhrdbf_2491
	subq	$512, %rax
	movq	%rcx, 40(%rsp)
	cmpq	%rax, %rcx
	ja	.Lhrdbf_2491
	movq	16(%rsp), %r10
	movl	8(%rsp), %r11d
	movl	$1, %eax
	movl	$1, %esi
	movl	%eax, %ecx
	testq	%r10, %r10
	cmove	%eax, %r11d
	jmp	.Lhrdbf_2494
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2496:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.Lhrdbf_2495
.Lhrdbf_2494:
	movl	%esi, %edx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%edx, %r11d
	ja	.Lhrdbf_2496
.Lhrdbf_2495:
	movzwl	%r14w, %esi
	movl	$16, %edx
	movl	%ecx, %eax
	movl	$3, %r8d
	movl	%esi, 88(%rsp)
	cmpl	%edx, %ecx
	cmovb	%edx, %eax
	movl	$1, %edx
.Lhrdbf_2530:
	movl	$1, %ecx
	jmp	.Lhrdbf_2497
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2499:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.Lhrdbf_2498
.Lhrdbf_2497:
	movl	%edx, %edi
	sall	%cl, %edi
	subl	$1, %edi
	cmpl	%edi, %esi
	ja	.Lhrdbf_2499
	movl	%ecx, %edi
	leal	0(,%r8,4), %ecx
	subl	%edi, %ecx
	addl	%ecx, %ecx
	cmpl	$32, %ecx
	ja	.Lhrdbf_2498
	cmpl	%ecx, %eax
	ja	.Lhrdbf_2498
	movl	%edx, %r9d
	sall	%cl, %r9d
	subl	$1, %r9d
	cmpl	16(%rbx), %r9d
	jnb	.Lhrdbf_2570
.Lhrdbf_2498:
	cmpl	$6, %r8d
	je	.Lhrdbf_2491
	addl	$1, %r8d
	jmp	.Lhrdbf_2530
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2491:
	xorl	%eax, %eax
.Lhrdbf_2486:
	addq	$424, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_2570:
	movzwl	%r14w, %esi
	movl	%r8d, %eax
	movl	%ecx, 72(%rsp)
	leaq	8(%rsi), %r11
	leaq	(%rsi,%rax), %rcx
	movq	%rax, 56(%rsp)
	movq	%r11, 64(%rsp)
	cmpq	$488, %rcx
	ja	.Lhrdbf_2491
	cmpq	$500, %r11
	ja	.Lhrdbf_2491
	movl	$488, %eax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, 16(%rsp)
	testq	%r10, %r10
	je	.Lhrdbf_2532
	movq	%rax, %rcx
	xorl	%edx, %edx
	leaq	-1(%r10,%rax), %rax
	divq	%rcx
	xorl	%edx, %edx
	movq	%rax, (%rsp)
	movl	$500, %eax
	divq	%r11
	cmpq	(%rsp), %rax
	jb	.Lhrdbf_2491
.Lhrdbf_2500:
	movzwl	%r15w, %eax
	movq	%r13, %r9
	xorl	%ecx, %ecx
	addq	$4, %rax
	salq	$4, %rax
	leaq	(%rbx,%rax), %r11
	jmp	.Lhrdbf_2501
.Lhrdbf_2502:
	leal	1(%rcx), %eax
	movzwl	14(%r11), %edx
	addq	$16, %r9
	movl	%eax, -16(%r9)
	movzwl	32(%rbx), %eax
	addq	%rdx, %rax
	movzwl	34(%rbx), %edx
	imulq	%rcx, %rdx
	addq	$1, %rcx
	addq	%rdx, %rax
	addq	(%rbx), %rax
	movq	%rax, -8(%r9)
.Lhrdbf_2501:
	cmpq	%r10, %rcx
	jb	.Lhrdbf_2502
	movl	$16, %r15d
	movl	$1, %ebx
.Lhrdbf_2503:
	cmpq	%r10, %rbx
	jnb	.Lhrdbf_2571
	movl	0(%r13,%r15), %r11d
	movq	8(%r13,%r15), %rdx
	movq	%r15, %r9
.Lhrdbf_2504:
	movl	-16(%r13,%r9), %eax
	movq	-8(%r13,%r9), %rcx
	movl	%edi, 8(%rsp)
	movl	%eax, 24(%rsp)
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2508:
	movzbl	(%rcx,%rax), %edi
	cmpb	%dil, (%rdx,%rax)
	jne	.Lhrdbf_2572
	addq	$1, %rax
	cmpq	%rax, %rsi
	ja	.Lhrdbf_2508
	xorl	%eax, %eax
	movl	8(%rsp), %edi
	cmpl	24(%rsp), %r11d
	setb	%al
.Lhrdbf_2510:
	testl	%eax, %eax
	je	.Lhrdbf_2505
	movdqu	-16(%r13,%r9), %xmm0
	movups	%xmm0, 0(%r13,%r9)
	subq	$16, %r9
	jne	.Lhrdbf_2504
.Lhrdbf_2505:
	addq	%r13, %r9
	addq	$1, %rbx
	addq	$16, %r15
	movl	%r11d, (%r9)
	movq	%rdx, 8(%r9)
	jmp	.Lhrdbf_2503
.Lhrdbf_2532:
	movq	$1, (%rsp)
	jmp	.Lhrdbf_2500
.Lhrdbf_2572:
	sbbl	%eax, %eax
	movl	8(%rsp), %edi
	shrl	$31, %eax
	jmp	.Lhrdbf_2510
.Lhrdbf_2571:
	movq	40(%rsp), %rcx
	xorl	%eax, %eax
	addq	$1024, %rcx
	movq	%rcx, 24(%rsp)
.Lhrdbf_2512:
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, (%r12,%rax)
	addq	$1, %rax
	cmpq	%rax, 24(%rsp)
	ja	.Lhrdbf_2512
	movzbl	72(%rsp), %ecx
	movl	$1, %eax
	xorl	%ebp, %ebp
	xorl	%r15d, %r15d
	salq	%cl, %rax
	subl	$1, %eax
	movzbl	%ah, %ecx
	movl	%eax, %edx
	movb	%al, 92(%rsp)
	shrl	$24, %eax
	movl	%ecx, 80(%rsp)
	movl	%edi, %ecx
	shrl	$16, %edx
	movl	%eax, 84(%rsp)
	movl	$1, %eax
	sall	%cl, %eax
	movb	%dl, 93(%rsp)
	subl	$1, %eax
	movb	%al, 79(%rsp)
	movl	36(%rsp), %eax
	addl	$1536, %eax
	movl	%eax, 32(%rsp)
	movq	24(%rsp), %rax
	leaq	(%r12,%rax), %rdx
	movq	(%rsp), %rax
	subq	$1, %rax
	movq	%rax, 48(%rsp)
	leal	(%r14,%r8), %eax
	movw	%ax, 94(%rsp)
	movl	$512, %eax
	subq	%rsi, %rax
	movq	%rax, 96(%rsp)
.Lhrdbf_2513:
	cmpq	%r15, (%rsp)
	je	.Lhrdbf_2573
	cmpq	%r15, 48(%rsp)
	je	.Lhrdbf_2534
	movq	16(%rsp), %rax
	leaq	(%rax,%rbp), %r14
	movq	%r14, 8(%rsp)
.Lhrdbf_2514:
	movq	8(%rsp), %r9
	movq	%rdx, %rax
	leaq	512(%rdx), %r11
	movq	%r9, %rcx
	subq	%rbp, %rcx
	movq	%rcx, %rbx
	movq	%r9, %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2515:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %r11
	jne	.Lhrdbf_2515
	testq	%r15, %r15
	movq	%rcx, 8(%rsp)
	sete	%r9b
	xorl	%eax, %eax
	cmpq	$1, (%rsp)
	movb	$0, 1(%rdx)
	sete	%al
	movb	%bl, 2(%rdx)
	andl	%r9d, %eax
	movb	%bh, 3(%rdx)
	addl	$2, %eax
	movb	%al, (%rdx)
	testq	%r15, %r15
	je	.Lhrdbf_2535
	movl	32(%rsp), %eax
	subl	$1024, %eax
.Lhrdbf_2516:
	movl	%eax, %r9d
	movb	%al, 4(%rdx)
	movb	%ah, 5(%rdx)
	shrl	$24, %eax
	shrl	$16, %r9d
	cmpq	%r15, 48(%rsp)
	movb	%al, 7(%rdx)
	movl	$-1, %eax
	cmovne	32(%rsp), %eax
	movb	%r9b, 6(%rdx)
	movl	%eax, %r9d
	movb	%al, 8(%rdx)
	shrl	$16, %r9d
	movb	%ah, 9(%rdx)
	shrl	$24, %eax
	movb	%r9b, 10(%rdx)
	movzwl	94(%rsp), %r9d
	movb	%al, 11(%rdx)
	movl	$488, %eax
	imull	%ebx, %r9d
	movb	%dil, 21(%rdx)
	movb	%dil, 22(%rdx)
	movb	%r8b, 23(%rdx)
	subl	%r9d, %eax
	movb	%al, 12(%rdx)
	movb	%ah, 13(%rdx)
	movzbl	92(%rsp), %eax
	movb	%al, 14(%rdx)
	movzbl	80(%rsp), %eax
	movb	%al, 15(%rdx)
	movzbl	93(%rsp), %eax
	movb	%al, 16(%rdx)
	movzbl	84(%rsp), %eax
	movb	%al, 17(%rdx)
	movzbl	79(%rsp), %eax
	movb	%al, 18(%rdx)
	movb	%al, 19(%rdx)
	movzbl	72(%rsp), %eax
	movb	%al, 20(%rdx)
	testq	%rbx, %rbx
	je	.Lhrdbf_2522
	movq	8(%rsp), %rcx
	movq	96(%rsp), %rax
	movq	%rbp, %r9
	salq	$4, %r9
	salq	$4, %rcx
	leaq	(%rax,%rdx), %rbx
	addq	%r13, %r9
	leaq	0(%r13,%rcx), %rax
	movq	%rax, 8(%rsp)
.Lhrdbf_2521:
	movq	%rsi, 104(%rsp)
	movl	(%r9), %ebp
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2519:
	leal	0(,%rax,8), %ecx
	movq	%rbp, %rsi
	shrq	%cl, %rsi
	movb	%sil, 24(%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %r8d
	ja	.Lhrdbf_2519
	movq	104(%rsp), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2520:
	movq	8(%r9), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	jne	.Lhrdbf_2520
	addq	$16, %r9
	subq	%rsi, %rbx
	addq	56(%rsp), %rdx
	cmpq	%r9, 8(%rsp)
	jne	.Lhrdbf_2521
.Lhrdbf_2522:
	addl	$512, 32(%rsp)
	addq	$1, %r15
	movq	%r14, %rbp
	movq	%r11, %rdx
	jmp	.Lhrdbf_2513
.Lhrdbf_2535:
	orl	$-1, %eax
	jmp	.Lhrdbf_2516
.Lhrdbf_2534:
	movq	16(%rsp), %rax
	movq	%r10, 8(%rsp)
	leaq	(%rax,%rbp), %r14
	jmp	.Lhrdbf_2514
.Lhrdbf_2573:
	movq	24(%rsp), %rcx
	movq	(%rsp), %rax
	movq	%rcx, %rbx
	cmpq	$1, %rax
	jbe	.Lhrdbf_2524
	salq	$9, %rax
	leaq	(%rax,%rcx), %rbx
	leaq	(%r12,%rbx), %rdx
	leaq	512(%rdx), %rcx
	movq	%rdx, %rax
.Lhrdbf_2525:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_2525
	movq	(%rsp), %rcx
	movl	36(%rsp), %eax
	movw	$1, (%rdx)
	addq	%rdx, %rsi
	movq	$-256, 3(%rdx)
	xorl	%ebp, %ebp
	xorl	%r11d, %r11d
	movq	%rdx, %r9
	movb	%cl, 2(%rdx)
	movq	16(%rsp), %r14
	addl	$1024, %eax
	leaq	-1(%rcx), %r15
	movb	$-1, 11(%rdx)
.Lhrdbf_2528:
	cmpq	%r11, %r15
	movq	%r14, %rcx
	leaq	(%r9,%rbp), %r8
	movq	%r9, %rdx
	cmove	%r10, %rcx
	salq	$4, %rcx
	leaq	-16(%r13,%rcx), %rdi
	xorl	%ecx, %ecx
.Lhrdbf_2527:
	movq	8(%rdi), %r9
	movzbl	(%r9,%rcx), %r9d
	movb	%r9b, 12(%r8,%rcx)
	addq	$1, %rcx
	cmpl	%ecx, 88(%rsp)
	ja	.Lhrdbf_2527
	movl	(%rdi), %ecx
	movq	%rdx, %r9
	movb	%ah, 18(%rsi)
	addq	$1, %r11
	movb	%al, 19(%rsi)
	addq	16(%rsp), %r14
	movl	%ecx, %edi
	movb	%ch, 14(%rsi)
	shrl	$24, %edi
	movb	%cl, 15(%rsi)
	movb	%dil, 12(%rsi)
	movl	%ecx, %edi
	movl	%eax, %ecx
	shrl	$24, %ecx
	shrl	$16, %edi
	movb	%cl, 16(%rsi)
	movl	%eax, %ecx
	addl	$512, %eax
	shrl	$16, %ecx
	movb	%dil, 13(%rsi)
	movb	%cl, 17(%rsi)
	movq	64(%rsp), %rcx
	addq	%rcx, %rsi
	addq	%rcx, %rbp
	cmpq	%r11, (%rsp)
	jne	.Lhrdbf_2528
.Lhrdbf_2524:
	movq	40(%rsp), %rax
	movq	(%rsp), %rcx
	movl	%ebx, (%r12,%rax)
	xorl	%eax, %eax
	cmpq	$1, %rcx
	seta	%al
	addq	%rcx, %rax
	salq	$9, %rax
	addq	24(%rsp), %rax
	jmp	.Lhrdbf_2486
	.size	hrcdx_build, .-hrcdx_build
	.p2align 4
	.type	hrntx_file_rebuild, @function
hrntx_file_rebuild:
.Lhrdbf_entry_hrntx_file_rebuild:
	movq	(%rdi), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbf_2599
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%rsi, %r12
	pushq	%rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$376, %rsp
	movl	16(%rsi), %ebp
	movl	76(%rdi), %r11d
	movq	%rbp, %r15
	leaq	0(,%rbp,8), %rcx
	movq	%rcx, 8(%rsp)
	salq	$4, %r15
	testl	%r11d, %r11d
	je	.Lhrdbf_2576
	movq	56(%rbx), %rax
	movq	40(%rdi), %rdi
	movq	$512, 72(%rsp)
	cmpq	$2047, %rax
	jbe	.Lhrdbf_2631
	testl	$511, %eax
	jne	.Lhrdbf_2631
	movl	(%rdi), %edx
	cmpl	$1023, %edx
	jbe	.Lhrdbf_2631
	testl	$511, %edx
	jne	.Lhrdbf_2631
	subq	$512, %rax
	cmpq	%rax, %rdx
	jbe	.Lhrdbf_2635
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2631:
	movl	$1, %r8d
.Lhrdbf_2574:
	addq	$376, %rsp
	movl	%r8d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2576:
	movzwl	18(%rdx), %edx
	testl	%ebp, %ebp
	jne	.Lhrdbf_2587
	movl	$4, %r8d
	testw	%dx, %dx
	je	.Lhrdbf_2574
	movq	$1, 32(%rsp)
	movq	$2048, 16(%rsp)
.Lhrdbf_2588:
	movzwl	30(%rbx), %eax
	salq	$4, %rax
	movzbl	75(%rax,%r12), %eax
	cmpb	$64, %al
	je	.Lhrdbf_2604
	movq	$0, 24(%rsp)
	cmpb	$84, %al
	je	.Lhrdbf_2604
.Lhrdbf_2590:
	movl	$9, %r14d
	movq	16(%rsp), %rsi
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$34, %r10d
	movq	$-1, %r8
	movl	$3, %edx
	movq	%r14, %rax
	syscall
	movq	%rax, %r13
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_2630
	testq	%r13, %r13
	je	.Lhrdbf_2630
	addq	$7, %rbp
	shrq	$3, %rbp
	leaq	(%r15,%rbp), %rax
	movq	%rbp, 48(%rsp)
	movq	32(%rsp), %rbp
	movq	%rax, 40(%rsp)
	addq	%rax, %rbp
	movq	24(%rsp), %rax
	leaq	0(%rbp,%rax), %rsi
	movq	%r14, %rax
	movq	%rsi, 56(%rsp)
	syscall
	movq	%rax, %r14
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_2592
	testq	%r14, %r14
	je	.Lhrdbf_2592
	xorl	%eax, %eax
	addq	%r14, %rbp
	cmpq	$0, 24(%rsp)
	movq	%r15, %r9
	cmove	%rax, %rbp
	subq	$8, %rsp
	movq	%r12, %rcx
	movq	%r14, %r8
	movq	%rbx, %rdx
	movq	%r13, %rdi
	pushq	%rbp
	movq	(%rbx), %rsi
	call .Lhrdbf_entry_hrntx_build
	popq	%rcx
	popq	%rsi
	movq	%rax, %r15
	testq	%rax, %rax
	jne	.Lhrdbf_2595
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r13, %rdi
	movq	%r15, %rdx
	movq	%r8, %rax
.Lhrdbf_2633:
	syscall
	movq	40(%rsp), %rsi
	movq	%r8, %rax
	subq	8(%rsp), %rsi
	movq	%r14, %rdi
	addq	32(%rsp), %rsi
	syscall
	movl	$1, %r8d
	jmp	.Lhrdbf_2574
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2587:
	movzwl	%dx, %ecx
	leal	-1(%rbp,%rdx), %eax
	xorl	%edx, %edx
	movl	$4, %r8d
	divq	%rcx
	cmpq	%rcx, %rax
	ja	.Lhrdbf_2574
	cmpq	$1, %rax
	jbe	.Lhrdbf_2589
	leaq	2(%rax), %rdx
	addq	$9, %rax
	salq	$10, %rdx
	shrq	$3, %rax
	movq	%rdx, 16(%rsp)
	movq	%rax, 32(%rsp)
	jmp	.Lhrdbf_2588
.Lhrdbf_2581:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r14, %rdi
	movq	24(%rsp), %rsi
	syscall
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2630:
	movl	$8, %r8d
	jmp	.Lhrdbf_2574
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2604:
	movq	%rbp, %rax
	salq	$4, %rax
	addq	%rbp, %rax
	movq	%rax, 24(%rsp)
	jmp	.Lhrdbf_2590
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2599:
	movl	$6, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2592:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r13, %rdi
	syscall
	movl	$8, %r8d
	jmp	.Lhrdbf_2574
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2635:
	leaq	(%rdi,%rdx), %r13
	movl	$10, %esi
	leaq	80(%rsp), %rdx
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrdbf_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbf_2631
	leaq	68(%rsp), %rax
	leaq	112(%rsp), %rbp
	xorl	%edx, %edx
	movq	%r13, %rdi
	pushq	%rax
	movq	%rbp, %r8
	movl	$10, %ecx
	leaq	80(%rsp), %r9
	leaq	88(%rsp), %rsi
	call .Lhrdbf_entry_hrdbf_local_cxkey
	popq	%r10
	testl	%eax, %eax
	jne	.Lhrdbf_2631
	movl	68(%rsp), %ecx
	movq	%rcx, %rax
	cmpl	$1023, %ecx
	jbe	.Lhrdbf_2631
	andl	$511, %eax
	movl	%eax, 16(%rsp)
	jne	.Lhrdbf_2631
	movq	56(%rbx), %rax
	subq	$1024, %rax
	cmpq	%rcx, %rax
	jb	.Lhrdbf_2631
	movzwl	28(%rbx), %esi
	xorl	%edx, %edx
	movl	$500, %eax
	xorl	%r9d, %r9d
	movl	$9, %r13d
	movl	$34, %r10d
	movq	$-1, %r8
	xorl	%edi, %edi
	addq	$8, %rsi
	divq	%rsi
	movl	$3, %edx
	addq	$2, %rax
	salq	$9, %rax
	leaq	1024(%rcx,%rax), %rsi
	movl	16(%r12), %eax
	movq	%rsi, 24(%rsp)
	movl	%eax, 32(%rsp)
	movq	%r13, %rax
	syscall
	movq	%rax, %r14
	cmpq	$-4095, %rax
	jnb	.Lhrdbf_2630
	testq	%rax, %rax
	je	.Lhrdbf_2630
	movq	24(%rsp), %rax
	movl	$34, %r10d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movq	$-1, %r8
	shrq	$9, %rax
	addq	$7, %rax
	shrq	$3, %rax
	movq	%rax, %rcx
	movq	%rax, 40(%rsp)
	movl	32(%rsp), %eax
	addq	$7, %rax
	shrq	$3, %rax
	movq	%rax, 48(%rsp)
	addq	%r15, %rax
	movq	%rax, %rsi
	movq	%r13, %rax
	addq	%rcx, %rsi
	movq	%rsi, 32(%rsp)
	syscall
	movq	%rax, %r13
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_2581
	testq	%r13, %r13
	je	.Lhrdbf_2581
	movq	40(%rbx), %rsi
	movq	%r15, %r9
	movq	%r13, %r8
	movq	%r12, %rcx
	movq	%rbx, %rdx
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrcdx_build
	movq	%rax, %r15
	testq	%rax, %rax
	jne	.Lhrdbf_2583
	movl	$11, %r8d
	movq	24(%rsp), %rsi
	movq	%r14, %rdi
	movq	%r15, %rdx
	movq	%r8, %rax
.Lhrdbf_2632:
	syscall
	movq	32(%rsp), %rsi
	movq	%r8, %rax
	movq	%r13, %rdi
	syscall
	jmp	.Lhrdbf_2631
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2595:
	movq	48(%rsp), %rax
	pxor	%xmm0, %xmm0
	movq	%r14, %r8
	movq	%r15, %rdx
	addq	32(%rsp), %rax
	movaps	%xmm0, 112(%rsp)
	movq	%r12, %rcx
	movq	%r13, %rsi
	movaps	%xmm0, 128(%rsp)
	movl	16(%r12), %r9d
	movq	$0, 144(%rsp)
	pushq	%rax
	movq	16(%rsp), %rax
	addq	%r14, %rax
	pushq	%rax
	leaq	128(%rsp), %rdi
	call .Lhrdbf_entry_hrntx_open
	movl	%eax, %r8d
	popq	%rax
	popq	%rdx
	testl	%r8d, %r8d
	jne	.Lhrdbf_2636
	movq	40(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2597
	movq	56(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_2597:
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2598
	movq	64(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_2598:
	movq	%r13, 40(%rbx)
	movq	56(%rsp), %rax
	movq	%r15, 56(%rbx)
	movq	%r14, 48(%rbx)
.Lhrdbf_2634:
	movq	%rax, 64(%rbx)
	movq	112(%rsp), %rax
	movl	$1, 72(%rbx)
	movq	%rax, (%rbx)
	movq	120(%rsp), %rax
	movq	%rax, 8(%rbx)
	movq	128(%rsp), %rax
	movq	%rax, 16(%rbx)
	movq	136(%rsp), %rax
	movq	%rax, 24(%rbx)
	movl	144(%rsp), %eax
	movl	%eax, 32(%rbx)
	jmp	.Lhrdbf_2574
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2589:
	movq	$1, 32(%rsp)
	addq	$1, %rax
	salq	$10, %rax
	movq	%rax, 16(%rsp)
	jmp	.Lhrdbf_2588
.Lhrdbf_2636:
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r13, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.Lhrdbf_2633
.Lhrdbf_2583:
	movl	16(%rsp), %eax
	movl	$10, %ecx
	movq	%rbp, %rdi
	movq	%r13, %r8
	movl	16(%r12), %r9d
	movq	%r15, %rdx
	movq	%r14, %rsi
	rep stosl
	movq	40(%rsp), %rax
	addq	48(%rsp), %rax
	movq	%r12, %rcx
	pushq	%rax
	movq	16(%rsp), %rax
	addq	%r13, %rax
	pushq	%rax
	leaq	128(%rsp), %rdi
	call .Lhrdbf_entry_hrcdx_open
	popq	%rdi
	popq	%r9
	movl	%eax, %r8d
	testl	%eax, %eax
	je	.Lhrdbf_2584
	movl	$11, %r8d
	movq	24(%rsp), %rsi
	movq	%r14, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.Lhrdbf_2632
.Lhrdbf_2584:
	movq	40(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2585
	movq	56(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_2585:
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2586
	movq	64(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_2586:
	movq	%r14, 40(%rbx)
	movq	32(%rsp), %rax
	movq	%r15, 56(%rbx)
	movq	%r13, 48(%rbx)
	jmp	.Lhrdbf_2634
	.size	hrntx_file_rebuild, .-hrntx_file_rebuild
	.section	.rodata
	.align 8
.Lhrdbf_C95:
	.byte 104,98,99,58,32,68,66,70,32,78,84,88,32,105,110,100,101,120,32,114,101,98,117,105,108,100,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_app_rebuild_index, @function
hrdbf_app_rebuild_index:
.Lhrdbf_entry_hrdbf_app_rebuild_index:
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$41576, %rbp, %rdi
	cmpq	$0, hrdbf_wa_tab+33192(%rdi)
	je	.Lhrdbf_2637
	leaq	hrdbf_wa_tab(%rdi), %rbx
	addq	$hrdbf_wa_tab+33192, %rdi
	movq	%rbx, %rsi
	call .Lhrdbf_entry_hrntx_file_rebuild
	testl	%eax, %eax
	jne	.Lhrdbf_2648
	movl	33216(%rbx), %ecx
	movq	24(%rbx), %rsi
	movq	%rcx, 33272(%rbx)
	testq	%rcx, %rcx
	je	.Lhrdbf_2640
	movq	33208(%rbx), %rdi
	xorl	%eax, %eax
	jmp	.Lhrdbf_2642
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2641:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbf_2640
.Lhrdbf_2642:
	movl	(%rdi,%rax,8), %edx
	cmpq	%rsi, %rdx
	jne	.Lhrdbf_2641
	imulq	$41576, %rbp, %rbp
	movq	%rax, hrdbf_wa_tab+33272(%rbp)
.Lhrdbf_2640:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	jmp .Lhrdbf_entry_hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2637:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_2648:
	movl	$.Lhrdbf_C95, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_rebuild_index, .-hrdbf_app_rebuild_index
	.section	.rodata
.Lhrdbf_C96:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,108,117,115,104,32,102,97,105,108,101,100,10,0
.Lhrdbf_C97:
	.byte 104,98,99,58,32,68,66,70,47,78,84,88,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_close
	.type	hrdbf_app_close, @function
hrdbf_app_close:
.Lhrdbf_entry_hrdbf_app_close:
	endbr64
	movl	hrdbf_wa_cur(%rip), %r10d
	pushq	%rbp
	pushq	%rbx
	imulq	$41576, %r10, %rbx
	leaq	hrdbf_wa_tab+33192(%rbx), %rbp
	leaq	hrdbf_wa_tab+37400(%rbx), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_flush
	testl	%eax, %eax
	jne	.Lhrdbf_2653
	addq	$hrdbf_wa_tab, %rbx
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_close
	movq	%rbx, %rdi
	movl	%eax, %ebp
	call .Lhrdbf_entry_hrdbf_file_close
	movb	$0, 37400(%rbx)
	movq	$0, 33272(%rbx)
	orl	%eax, %ebp
	movq	$0, 33280(%rbx)
	movq	$0, 41496(%rbx)
	movq	$0, 41568(%rbx)
	jne	.Lhrdbf_2654
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_2653:
	movl	$.Lhrdbf_C96, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2654:
	movl	$.Lhrdbf_C97, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_close, .-hrdbf_app_close
	.p2align 4
	.globl	hrdbf_app_close_all
	.type	hrdbf_app_close_all, @function
hrdbf_app_close_all:
.Lhrdbf_entry_hrdbf_app_close_all:
	endbr64
	pushq	%rbx
	xorl	%ebx, %ebx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2656:
	movl	%ebx, hrdbf_wa_cur(%rip)
	addl	$1, %ebx
	call .Lhrdbf_entry_hrdbf_app_close
	cmpl	$8, %ebx
	jne	.Lhrdbf_2656
	movl	$0, hrdbf_wa_cur(%rip)
	popq	%rbx
	ret
	.size	hrdbf_app_close_all, .-hrdbf_app_close_all
	.p2align 4
	.globl	hrdbf_app_alias_stage
	.type	hrdbf_app_alias_stage, @function
hrdbf_app_alias_stage:
.Lhrdbf_entry_hrdbf_app_alias_stage:
	endbr64
	cmpq	$63, %rsi
	ja	.Lhrdbf_2660
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_2662
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2661:
	movzbl	(%rdi,%rax), %edx
	addq	$1, %rax
	movb	%dl, hrdbf_app_stage-1(%rax)
	cmpq	%rax, %rsi
	jne	.Lhrdbf_2661
.Lhrdbf_2662:
	movq	%rsi, hrdbf_app_stage_len(%rip)
	movl	$1, hrdbf_app_stage_set(%rip)
	ret
.Lhrdbf_2660:
	movl	$.Lhrdbf_C91, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_alias_stage, .-hrdbf_app_alias_stage
	.p2align 4
	.globl	hrdbf_app_open
	.type	hrdbf_app_open, @function
hrdbf_app_open:
.Lhrdbf_entry_hrdbf_app_open:
	endbr64
	subq	$16, %rsp
	movl	hrdbf_app_stage_set(%rip), %eax
	movl	$hrdbf_app_stage, %r9d
	movl	$0, hrdbf_app_stage_set(%rip)
	testl	%eax, %eax
	movl	$0, %eax
	cmove	%rax, %r9
	movq	hrdbf_app_stage_len(%rip), %rax
	movq	$0, hrdbf_app_stage_len(%rip)
	pushq	%rax
	call .Lhrdbf_entry_hrdbf_app_open_impl
	addq	$24, %rsp
	ret
	.size	hrdbf_app_open, .-hrdbf_app_open
	.section	.rodata
	.align 8
.Lhrdbf_C98:
	.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,32,111,117,116,115,105,100,101,32,116,104,101,32,56,32,115,117,112,112,111,114,116,101,100,32,119,111,114,107,97,114,101,97,115,10,0
	.align 8
.Lhrdbf_C99:
	.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,32,48,32,119,105,116,104,32,97,108,108,32,56,32,115,117,112,112,111,114,116,101,100,32,119,111,114,107,97,114,101,97,115,32,111,112,101,110,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_select
	.type	hrdbf_app_select, @function
hrdbf_app_select:
.Lhrdbf_entry_hrdbf_app_select:
	endbr64
	testq	%rdi, %rdi
	jne	.Lhrdbf_2671
	movl	$hrdbf_wa_tab+40, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2673:
	cmpb	$0, (%rax)
	je	.Lhrdbf_2672
	addl	$1, %edi
	addq	$41576, %rax
	cmpl	$8, %edi
	jne	.Lhrdbf_2673
	movl	$.Lhrdbf_C99, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2671:
	leaq	-1(%rdi), %rax
	cmpq	$7, %rax
	ja	.Lhrdbf_2679
	subl	$1, %edi
.Lhrdbf_2672:
	movl	%edi, hrdbf_wa_cur(%rip)
	ret
.Lhrdbf_2679:
	movl	$.Lhrdbf_C98, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_select, .-hrdbf_app_select
	.p2align 4
	.globl	hrdbf_app_alias_area
	.type	hrdbf_app_alias_area, @function
hrdbf_app_alias_area:
.Lhrdbf_entry_hrdbf_app_alias_area:
	endbr64
	xorl	%ecx, %ecx
	xorl	%r10d, %r10d
	jmp	.Lhrdbf_2686
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2681:
	addl	$1, %r10d
	addq	$41576, %rcx
	cmpl	$8, %r10d
	je	.Lhrdbf_2693
.Lhrdbf_2686:
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.Lhrdbf_2681
	cmpq	%rsi, hrdbf_wa_tab+41568(%rcx)
	jne	.Lhrdbf_2681
	testq	%rsi, %rsi
	je	.Lhrdbf_2682
	xorl	%edx, %edx
	jmp	.Lhrdbf_2685
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2694:
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	je	.Lhrdbf_2682
.Lhrdbf_2685:
	movzbl	(%rdi,%rdx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	cmpb	%al, hrdbf_wa_tab+41504(%rdx,%rcx)
	je	.Lhrdbf_2694
	cmpq	%rsi, %rdx
	jne	.Lhrdbf_2681
.Lhrdbf_2682:
	leal	1(%r10), %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2693:
	xorl	%eax, %eax
	ret
	.size	hrdbf_app_alias_area, .-hrdbf_app_alias_area
	.section	.rodata
	.align 8
.Lhrdbf_C100:
	.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,58,32,97,108,105,97,115,32,105,115,32,110,111,116,32,111,112,101,110,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_select_alias
	.type	hrdbf_app_select_alias, @function
hrdbf_app_select_alias:
.Lhrdbf_entry_hrdbf_app_select_alias:
	endbr64
	call .Lhrdbf_entry_hrdbf_app_alias_area
	testq	%rax, %rax
	je	.Lhrdbf_2697
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	ret
.Lhrdbf_2697:
	movl	$.Lhrdbf_C100, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_select_alias, .-hrdbf_app_select_alias
	.p2align 4
	.globl	hrdbf_app_alias_enter
	.type	hrdbf_app_alias_enter, @function
hrdbf_app_alias_enter:
.Lhrdbf_entry_hrdbf_app_alias_enter:
	endbr64
	call .Lhrdbf_entry_hrdbf_app_alias_area
	testq	%rax, %rax
	je	.Lhrdbf_2698
	movl	hrdbf_wa_cur(%rip), %edx
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	leaq	1(%rdx), %rax
.Lhrdbf_2698:
	ret
	.size	hrdbf_app_alias_enter, .-hrdbf_app_alias_enter
	.p2align 4
	.globl	hrdbf_app_selected
	.type	hrdbf_app_selected, @function
hrdbf_app_selected:
.Lhrdbf_entry_hrdbf_app_selected:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	addq	$1, %rax
	ret
	.size	hrdbf_app_selected, .-hrdbf_app_selected
	.p2align 4
	.globl	hrdbf_app_used
	.type	hrdbf_app_used, @function
hrdbf_app_used:
.Lhrdbf_entry_hrdbf_app_used:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	setne	%al
	movzbl	%al, %eax
	ret
	.size	hrdbf_app_used, .-hrdbf_app_used
	.section	.rodata
.Lhrdbf_C101:
	.string	""
	.section	.rodata
	.align 8
.Lhrdbf_C102:
	.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_alias
	.type	hrdbf_app_alias, @function
hrdbf_app_alias:
.Lhrdbf_entry_hrdbf_app_alias:
	endbr64
	subq	$8, %rsp
	movq	%rsi, %rdx
	movl	hrdbf_wa_cur(%rip), %eax
	testq	%rdi, %rdi
	jne	.Lhrdbf_2706
	movl	%eax, %edi
	imulq	$41576, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	jne	.Lhrdbf_2713
.Lhrdbf_2711:
	xorl	%esi, %esi
	movl	$.Lhrdbf_C101, %edi
.Lhrdbf_2708:
	call	*%rdx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.Lhrdbf_2714
	movl	$4, %eax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2706:
	subq	$1, %rdi
	cmpq	$7, %rdi
	ja	.Lhrdbf_2711
	imulq	$41576, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_2711
.Lhrdbf_2713:
	movq	41568(%rdi), %rsi
	addq	$41504, %rdi
	jmp	.Lhrdbf_2708
.Lhrdbf_2714:
	movl	$.Lhrdbf_C102, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_alias, .-hrdbf_app_alias
	.p2align 4
	.globl	hrdbf_app_setdel
	.type	hrdbf_app_setdel, @function
hrdbf_app_setdel:
.Lhrdbf_entry_hrdbf_app_setdel:
	endbr64
	movslq	hrdbf_app_set_del(%rip), %rax
	testq	%rdi, %rdi
	js	.Lhrdbf_2715
	setne	%dl
	movzbl	%dl, %edx
	movl	%edx, hrdbf_app_set_del(%rip)
.Lhrdbf_2715:
	ret
	.size	hrdbf_app_setdel, .-hrdbf_app_setdel
	.section	.rodata
	.align 8
.Lhrdbf_C103:
	.byte 104,98,99,58,32,83,69,84,32,68,69,76,69,84,69,68,32,79,78,32,119,105,116,104,32,97,110,32,97,99,116,105,118,101,32,105,110,100,101,120,32,111,114,100,101,114,32,105,115,32,111,117,116,115,105,100,101,32,116,104,101,32,97,100,109,105,116,116,101,100,32,115,117,98,115,101,116,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_top
	.type	hrdbf_app_top, @function
hrdbf_app_top:
.Lhrdbf_entry_hrdbf_app_top:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rdi
	je	.Lhrdbf_2730
	movl	hrdbf_app_set_del(%rip), %r8d
	movl	$0, 33280(%rdi)
	testl	%r8d, %r8d
	jne	.Lhrdbf_2731
	cmpq	$0, 33192(%rdi)
	je	.Lhrdbf_2726
	movl	33284(%rdi), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_2727
.Lhrdbf_2726:
	imulq	$41576, %rax, %rax
	movq	$1, hrdbf_wa_tab+24(%rax)
	addq	$hrdbf_wa_tab, %rax
	movl	16(%rax), %edx
	testl	%edx, %edx
	sete	%dl
	movb	%dl, 39(%rax)
	movb	%dl, 38(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2727:
	movq	$0, 33272(%rdi)
	call .Lhrdbf_entry_hrdbf_app_order_sync
	movl	33216(%rdi), %eax
	testl	%eax, %eax
	sete	38(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2731:
	cmpq	$0, 33192(%rdi)
	je	.Lhrdbf_2720
	movl	33284(%rdi), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_2721
.Lhrdbf_2720:
	imulq	$41576, %rax, %rcx
	movl	hrdbf_wa_tab+16(%rcx), %edi
	testq	%rdi, %rdi
	je	.Lhrdbf_2728
	movzwl	hrdbf_wa_tab+32(%rcx), %edx
	movzwl	hrdbf_wa_tab+34(%rcx), %r8d
	addq	hrdbf_wa_tab(%rcx), %rdx
	movl	$1, %ecx
	jmp	.Lhrdbf_2723
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2724:
	leaq	1(%rcx), %rsi
	addq	%r8, %rdx
	cmpq	%rdi, %rcx
	je	.Lhrdbf_2732
	movq	%rsi, %rcx
.Lhrdbf_2723:
	cmpb	$42, (%rdx)
	je	.Lhrdbf_2724
	cmpq	%rdi, %rcx
	seta	%dl
.Lhrdbf_2722:
	imulq	$41576, %rax, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movb	%dl, hrdbf_wa_tab+39(%rax)
	movb	%dl, hrdbf_wa_tab+38(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2732:
	cmpq	%rcx, %rsi
	movq	%rsi, %rcx
	seta	%dl
	jmp	.Lhrdbf_2722
.Lhrdbf_2728:
	movl	$1, %edx
	movl	$1, %ecx
	jmp	.Lhrdbf_2722
.Lhrdbf_2730:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2721:
	movl	$.Lhrdbf_C103, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_top, .-hrdbf_app_top
	.p2align 4
	.globl	hrdbf_app_bottom
	.type	hrdbf_app_bottom, @function
hrdbf_app_bottom:
.Lhrdbf_entry_hrdbf_app_bottom:
	endbr64
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$41576, %rdi, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.Lhrdbf_2748
	movl	$0, 33280(%rax)
	movl	hrdbf_app_set_del(%rip), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_2749
	cmpq	$0, 33192(%rax)
	je	.Lhrdbf_2740
	movl	33284(%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbf_2740
	movl	33216(%rax), %r8d
	xorl	%ecx, %ecx
	leal	-1(%r8), %edx
	testl	%r8d, %r8d
	cmove	%rcx, %rdx
	movq	%rdx, 33272(%rax)
	call .Lhrdbf_entry_hrdbf_app_order_sync
	testl	%r8d, %r8d
	sete	%al
	imulq	$41576, %rdi, %rdi
	movb	%al, hrdbf_wa_tab+38(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2740:
	imulq	$41576, %rdi, %rdx
	movl	$1, %ecx
	movl	hrdbf_wa_tab+16(%rdx), %eax
	addq	$hrdbf_wa_tab, %rdx
	testl	%eax, %eax
	cmovne	%eax, %ecx
	sete	%al
	imulq	$41576, %rdi, %rdi
	movb	%al, 39(%rdx)
	movl	%ecx, %esi
	movq	%rsi, 24(%rdx)
	movb	%al, hrdbf_wa_tab+38(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2749:
	cmpq	$0, 33192(%rax)
	je	.Lhrdbf_2736
	movl	33284(%rax), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_2750
.Lhrdbf_2736:
	imulq	$41576, %rdi, %rax
	movl	hrdbf_wa_tab+16(%rax), %r9d
	leaq	hrdbf_wa_tab(%rax), %rdx
	movq	%r9, %rcx
	jmp	.Lhrdbf_2738
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2752:
	movzwl	34(%rdx), %eax
	movzwl	32(%rdx), %r8d
	leaq	-1(%rcx), %rsi
	imulq	%rsi, %rax
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%r8)
	jne	.Lhrdbf_2751
	movq	%rsi, %rcx
.Lhrdbf_2738:
	testq	%rcx, %rcx
	jne	.Lhrdbf_2752
	imulq	$41576, %rdi, %rax
	addq	$1, %r9
	imulq	$41576, %rdi, %rdi
	movq	%r9, hrdbf_wa_tab+24(%rax)
	movb	$1, hrdbf_wa_tab+39(%rax)
	movl	$1, %eax
	movb	%al, hrdbf_wa_tab+38(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2751:
	imulq	$41576, %rdi, %rdi
	xorl	%eax, %eax
	movq	%rcx, 24(%rdx)
	movb	$0, 39(%rdx)
	movb	%al, hrdbf_wa_tab+38(%rdi)
	ret
.Lhrdbf_2748:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2750:
	movl	$.Lhrdbf_C103, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_bottom, .-hrdbf_app_bottom
	.p2align 4
	.globl	hrdbf_app_skip
	.type	hrdbf_app_skip, @function
hrdbf_app_skip:
.Lhrdbf_entry_hrdbf_app_skip:
	endbr64
	movl	hrdbf_wa_cur(%rip), %r9d
	movq	%rdi, %rsi
	imulq	$41576, %r9, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.Lhrdbf_2795
	movl	hrdbf_app_set_del(%rip), %r8d
	movl	$0, 33280(%rax)
	testl	%r8d, %r8d
	jne	.Lhrdbf_2796
	cmpq	$0, 33192(%rax)
	je	.Lhrdbf_2768
	movl	33284(%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbf_2768
	testq	%rdi, %rdi
	je	.Lhrdbf_2753
	movb	$0, 38(%rax)
	jle	.Lhrdbf_2770
	movl	33216(%rax), %edx
	movq	33272(%rax), %rcx
	movq	%rdx, %rdi
	subq	33272(%rax), %rdi
	addq	%rsi, %rcx
	cmpq	%rsi, %rdi
	cmovnb	%rcx, %rdx
	movq	%rdx, 33272(%rax)
.Lhrdbf_2772:
	jmp .Lhrdbf_entry_hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2768:
	imulq	$41576, %r9, %rdi
	addq	$hrdbf_wa_tab, %rdi
	jmp .Lhrdbf_entry_hrdbf_skip
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2796:
	cmpq	$0, 33192(%rax)
	je	.Lhrdbf_2756
	movl	33284(%rax), %edi
	testl	%edi, %edi
	jne	.Lhrdbf_2797
.Lhrdbf_2756:
	testq	%rsi, %rsi
	jne	.Lhrdbf_2798
.Lhrdbf_2753:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2798:
	imulq	$41576, %r9, %rdx
	movq	%rsi, %r8
	addq	$hrdbf_wa_tab, %rdx
	movb	$0, 38(%rdx)
	testq	%rsi, %rsi
	jle	.Lhrdbf_2758
	movl	16(%rdx), %edi
	movq	24(%rdx), %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2776:
	cmpq	%rcx, %rdi
	jnb	.Lhrdbf_2759
	jmp	.Lhrdbf_2799
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2801:
	movzwl	34(%rdx), %eax
	imulq	%rsi, %rax
	movzwl	32(%rdx), %esi
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%rsi)
	jne	.Lhrdbf_2800
.Lhrdbf_2759:
	movq	%rcx, %rsi
	addq	$1, %rcx
	cmpq	%rcx, %rdi
	jnb	.Lhrdbf_2801
	imulq	$41576, %r9, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movb	$1, hrdbf_wa_tab+39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2770:
	movq	%rdi, %rcx
	movq	33272(%rax), %rdx
	negq	%rcx
	cmpq	%rcx, %rdx
	jnb	.Lhrdbf_2773
	movq	$0, 33272(%rax)
	movb	$1, 38(%rax)
	jmp	.Lhrdbf_2772
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2800:
	movq	%rcx, 24(%rdx)
	subq	$1, %r8
	jne	.Lhrdbf_2776
.Lhrdbf_2793:
	movb	$0, 39(%rdx)
	ret
.Lhrdbf_2773:
	addq	%rdi, %rdx
	movq	%rdx, 33272(%rax)
	jmp	.Lhrdbf_2772
.Lhrdbf_2758:
	movl	16(%rdx), %edi
	movq	24(%rdx), %rcx
	negq	%rsi
	leal	1(%rdi), %r10d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2774:
	cmpq	%r10, %rcx
	cmova	%r10, %rcx
	jmp	.Lhrdbf_2765
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2762:
	movzwl	34(%rdx), %eax
	subq	$2, %r8
	imulq	%r8, %rax
	movzwl	32(%rdx), %r8d
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%r8)
	jne	.Lhrdbf_2802
.Lhrdbf_2765:
	movq	%rcx, %r8
	subq	$1, %rcx
	jne	.Lhrdbf_2762
	movl	%edi, %edx
	testq	%rdx, %rdx
	je	.Lhrdbf_2778
	imulq	$41576, %r9, %rcx
	leaq	1(%rdx), %r8
	movzwl	hrdbf_wa_tab+32(%rcx), %eax
	movzwl	hrdbf_wa_tab+34(%rcx), %esi
	addq	hrdbf_wa_tab(%rcx), %rax
	movl	$1, %ecx
	jmp	.Lhrdbf_2764
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2767:
	leaq	1(%rcx), %rdi
	addq	%rsi, %rax
	cmpq	%rcx, %rdx
	je	.Lhrdbf_2779
	movq	%rdi, %rcx
.Lhrdbf_2764:
	cmpb	$42, (%rax)
	je	.Lhrdbf_2767
.Lhrdbf_2763:
	imulq	$41576, %r9, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movl	$1, %ecx
	movw	%cx, hrdbf_wa_tab+38(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2802:
	movq	%rcx, 24(%rdx)
	subq	$1, %rsi
	jne	.Lhrdbf_2774
	jmp	.Lhrdbf_2793
.Lhrdbf_2799:
	imulq	$41576, %r9, %r9
	movb	$1, hrdbf_wa_tab+39(%r9)
	ret
.Lhrdbf_2778:
	movl	$1, %ecx
	jmp	.Lhrdbf_2763
.Lhrdbf_2779:
	movq	%r8, %rcx
	jmp	.Lhrdbf_2763
.Lhrdbf_2795:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2797:
	movl	$.Lhrdbf_C103, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_skip, .-hrdbf_app_skip
	.section	.rodata
	.align 8
.Lhrdbf_C104:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,99,114,101,97,116,105,111,110,32,102,97,105,108,101,100,32,40,102,111,114,109,97,116,32,111,114,32,73,47,79,41,10,0
	.align 8
.Lhrdbf_C105:
	.byte 104,98,99,58,32,68,66,70,32,73,78,68,69,88,32,79,78,32,111,118,101,114,32,109,111,114,101,32,116,104,97,110,32,111,110,101,32,105,110,100,101,120,32,112,97,103,101,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,116,104,101,32,111,114,97,99,108,101,39,115,32,112,97,103,101,32,115,112,108,105,116,32,102,111,108,108,111,119,115,32,116,104,101,32,112,104,121,115,105,99,97,108,32,114,101,99,111,114,100,32,111,114,100,101,114,44,32,112,114,111,98,101,32,109,112,49,41,10,0
	.align 8
.Lhrdbf_C106:
	.byte 104,98,99,58,32,68,66,70,32,73,78,68,69,88,32,79,78,32,111,118,101,114,32,116,104,105,115,32,102,105,101,108,100,32,116,121,112,101,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,99,104,97,114,97,99,116,101,114,44,32,100,97,116,101,32,97,110,100,32,116,105,109,101,115,116,97,109,112,32,107,101,121,115,41,10,0
	.align 8
.Lhrdbf_C107:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,105,108,101,110,97,109,101,32,108,101,110,103,116,104,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbf_C108:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,105,108,101,110,97,109,101,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.align 8
.Lhrdbf_C109:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,107,101,121,32,102,105,101,108,100,32,110,111,116,32,102,111,117,110,100,32,105,110,32,116,104,101,32,111,112,101,110,32,116,97,98,108,101,10,0
	.align 8
.Lhrdbf_C110:
	.byte 104,98,99,58,32,68,66,70,32,73,78,68,69,88,32,79,78,32,111,118,101,114,32,97,32,110,117,109,101,114,105,99,32,102,105,101,108,100,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,110,101,103,97,116,105,118,101,45,107,101,121,32,101,110,99,111,100,105,110,103,32,109,101,97,115,117,114,101,100,44,32,117,110,105,109,112,108,101,109,101,110,116,101,100,41,10,0
	.align 8
.Lhrdbf_C111:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,99,114,101,97,116,105,111,110,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_indexon
	.type	hrdbf_app_indexon, @function
hrdbf_app_indexon:
.Lhrdbf_entry_hrdbf_app_indexon:
	endbr64
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$4096, %rsp
	orq	$0, (%rsp)
	subq	$168, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rax, (%rsp)
	imulq	$41576, %rax, %rax
	movq	%r8, 40(%rsp)
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_2936
	leaq	-1(%rcx), %rax
	cmpq	$4090, %rax
	ja	.Lhrdbf_2937
	movq	%rdi, %rbp
	movq	%rsi, %rbx
	movq	%rdx, %rdi
	xorl	%eax, %eax
	xorl	%edx, %edx
	jmp	.Lhrdbf_2805
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2862:
	movq	%r12, %rax
.Lhrdbf_2805:
	movzbl	(%rdi,%rax), %esi
	testb	%sil, %sil
	je	.Lhrdbf_2938
	leaq	1(%rax), %r12
	cmpb	$47, %sil
	movb	%sil, 160(%rsp,%rax)
	leaq	160(%rsp), %r14
	cmove	%r12, %rdx
	cmpq	%r12, %rcx
	jne	.Lhrdbf_2862
	cmpq	%r12, %rdx
	jnb	.Lhrdbf_2808
	addq	%rdi, %rdx
	xorl	%ecx, %ecx
	addq	%r12, %rdi
	movl	$1, %esi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2810:
	cmpb	$46, (%rdx)
	cmove	%rsi, %rcx
	addq	$1, %rdx
	cmpq	%rdi, %rdx
	jne	.Lhrdbf_2810
	testq	%rcx, %rcx
	je	.Lhrdbf_2808
.Lhrdbf_2811:
	imulq	$41576, (%rsp), %r8
	movb	$0, 160(%rsp,%r12)
	movzwl	hrdbf_wa_tab+36(%r8), %r10d
	leaq	hrdbf_wa_tab(%r8), %rax
	movq	%rax, 48(%rsp)
	testq	%r10, %r10
	je	.Lhrdbf_2812
	cmpq	$11, %rbx
	ja	.Lhrdbf_2812
	movq	%r8, %r9
	xorl	%r13d, %r13d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2813:
	xorl	%edx, %edx
	testq	%rbx, %rbx
	jne	.Lhrdbf_2821
	jmp	.Lhrdbf_2822
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2939:
	movzbl	0(%rbp,%rdx), %ecx
	leal	-97(%rcx), %edi
	leal	-32(%rcx), %esi
	cmpb	$26, %dil
	leal	-97(%rax), %edi
	cmovb	%esi, %ecx
	leal	-32(%rax), %esi
	cmpb	$26, %dil
	cmovb	%esi, %eax
	cmpb	%cl, %al
	jne	.Lhrdbf_2815
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	jbe	.Lhrdbf_2814
	cmpq	$10, %rdx
	ja	.Lhrdbf_2814
.Lhrdbf_2821:
	movzbl	hrdbf_wa_tab+64(%r9,%rdx), %eax
	testb	%al, %al
	jne	.Lhrdbf_2939
.Lhrdbf_2815:
	cmpq	%rdx, %rbx
	je	.Lhrdbf_2822
.Lhrdbf_2819:
	addq	$1, %r13
	addq	$16, %r9
	cmpq	%r10, %r13
	jb	.Lhrdbf_2813
.Lhrdbf_2812:
	movl	$.Lhrdbf_C109, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2814:
	cmpq	%rdx, %rbx
	jne	.Lhrdbf_2819
	cmpq	$11, %rbx
	je	.Lhrdbf_2820
.Lhrdbf_2822:
	movq	%r13, %rax
	salq	$4, %rax
	leaq	hrdbf_wa_tab(%r8,%rax), %rax
	cmpb	$0, 64(%rax,%rdx)
	jne	.Lhrdbf_2819
.Lhrdbf_2820:
	imulq	$41576, (%rsp), %rdx
	movl	%r13d, %eax
	movl	%r13d, 8(%rsp)
	addq	$4, %rax
	salq	$4, %rax
	leaq	hrdbf_wa_tab(%rax,%rdx), %rcx
	movzbl	11(%rcx), %esi
	movl	%esi, %eax
	cmpb	$78, %sil
	je	.Lhrdbf_2940
	subl	$64, %eax
	cmpb	$20, %al
	ja	.Lhrdbf_2823
	cmpl	$64, %esi
	movq	$-1048602, %r9
	setne	%dil
	cmpl	$84, %esi
	setne	%sil
	btq	%rax, %r9
	jc	.Lhrdbf_2823
	movl	hrdbf_wa_tab+41500(%rdx), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbf_2941
	testb	%dil, %dil
	je	.Lhrdbf_2864
	testb	%sil, %sil
	je	.Lhrdbf_2864
	movzbl	12(%rcx), %ecx
	movl	$1022, %eax
	xorl	%edx, %edx
	addl	$10, %ecx
	divl	%ecx
	subl	$1, %eax
	andl	$-2, %eax
.Lhrdbf_2826:
	imulq	$41576, (%rsp), %rcx
	leaq	hrdbf_wa_tab(%rcx), %rdx
	cmpl	%eax, hrdbf_wa_tab+16(%rcx)
	ja	.Lhrdbf_2942
	leaq	33192(%r8), %rax
	cmpq	$0, 33192(%rdx)
	movq	%rdx, 16(%rsp)
	leaq	hrdbf_wa_tab+33192(%r8), %r15
	movq	%rax, 24(%rsp)
	je	.Lhrdbf_2828
	leaq	hrdbf_wa_tab+37400(%r8), %rsi
	movq	%r15, %rdi
	call .Lhrdbf_entry_hrntx_file_flush
	movq	16(%rsp), %rdx
	testl	%eax, %eax
	jne	.Lhrdbf_2943
	movq	%r15, %rdi
	movq	%rdx, 16(%rsp)
	call .Lhrdbf_entry_hrntx_file_close
	movq	16(%rsp), %rdx
	testl	%eax, %eax
	jne	.Lhrdbf_2944
	cmpb	$0, 40(%rdx)
	movb	$0, 37400(%rdx)
	movl	$0, 33284(%rdx)
	movq	$0, 33272(%rdx)
	jne	.Lhrdbf_2828
.Lhrdbf_2831:
	movl	$.Lhrdbf_C104, %edi
.Lhrdbf_2833:
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2828:
	imulq	$41576, (%rsp), %rax
	movzwl	hrdbf_wa_tab+36(%rax), %edx
	leaq	hrdbf_wa_tab(%rax), %rcx
	cmpl	8(%rsp), %edx
	jbe	.Lhrdbf_2831
	leaq	-1(%rbx), %rdx
	cmpq	$254, %rdx
	ja	.Lhrdbf_2831
	movl	8(%rsp), %edi
	leaq	4(%rdi), %rdx
	movq	%rdi, 80(%rsp)
	salq	$4, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rsi
	movzbl	11(%rsi), %edx
	movl	%edx, %eax
	subl	$64, %eax
	cmpb	$20, %al
	ja	.Lhrdbf_2834
	cmpl	$64, %edx
	movq	$-1048602, %r9
	setne	%dil
	cmpl	$84, %edx
	setne	%r8b
	btq	%rax, %r9
	jc	.Lhrdbf_2834
	testb	%r8b, %r8b
	je	.Lhrdbf_2835
	testb	%dil, %dil
	je	.Lhrdbf_2835
	movzbl	12(%rsi), %eax
	xorl	%edx, %edx
	leal	10(%rax), %esi
	leal	8(%rax), %edi
	movw	%ax, 62(%rsp)
	movl	$1022, %eax
	movzwl	%si, %esi
	movw	%di, 58(%rsp)
	divl	%esi
	movl	16(%rcx), %edx
	subl	$1, %eax
	movl	%eax, %edi
	andl	$65534, %eax
	andl	$-2, %edi
	movw	%di, 60(%rsp)
	cmpl	%eax, %edx
	ja	.Lhrdbf_2836
	movq	$0, 72(%rsp)
	movl	%edx, %eax
	movq	%rax, 64(%rsp)
.Lhrdbf_2838:
	movl	$34, %r10d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$3, %edx
	movq	$-1, %r8
	movl	$9, %eax
	movl	$2048, %esi
	syscall
	movq	%rax, %rsi
	addq	$4095, %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_2831
	movq	%rsi, 8(%rsp)
	testq	%rsi, %rsi
	je	.Lhrdbf_2831
	movq	64(%rsp), %r11
	leaq	1(%r11), %rax
	movq	%rax, %rcx
	leaq	7(%r11), %rax
	movq	%rax, %r11
	salq	$4, %rcx
	movl	$9, %eax
	shrq	$3, %r11
	movq	%rcx, 88(%rsp)
	leaq	1(%rcx,%r11), %rsi
	movq	%r11, 96(%rsp)
	movq	%rsi, 104(%rsp)
	addq	72(%rsp), %rsi
	movq	%rsi, 32(%rsp)
	syscall
	movq	%rax, 16(%rsp)
	movq	%rax, %rdi
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_2841
	movq	8(%rsp), %rax
	leaq	2048(%rax), %rdx
	testq	%rdi, %rdi
	je	.Lhrdbf_2841
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2843:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_2843
	movq	8(%rsp), %rdi
	movzwl	58(%rsp), %eax
	imulq	$41576, (%rsp), %rdx
	movw	%ax, 12(%rdi)
	movzbl	62(%rsp), %eax
	subq	%rdi, %rbp
	movb	$6, (%rdi)
	movb	%al, 14(%rdi)
	movq	80(%rsp), %rax
	movb	$1, 2(%rdi)
	addq	$4, %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+13(%rax,%rdx), %eax
	movb	$0, 19(%rdi)
	leaq	22(%rbx,%rdi), %rdx
	movb	$0, 21(%rdi)
	movb	%al, 16(%rdi)
	movzwl	60(%rsp), %eax
	movb	%al, 18(%rdi)
	shrw $1, %ax
	movb	%al, 20(%rdi)
	leaq	22(%rdi), %rax
.Lhrdbf_2844:
	movzbl	-22(%rbp,%rax), %ecx
	addq	$1, %rax
	movb	%cl, -1(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbf_2844
	cmpq	$0, 40(%rsp)
	je	.Lhrdbf_2845
	movq	8(%rsp), %rax
	movb	$1, 280(%rax)
.Lhrdbf_2845:
	movzwl	60(%rsp), %ecx
	movq	8(%rsp), %rbx
	movzwl	58(%rsp), %esi
	leaq	4(%rcx,%rcx), %rdx
	leaq	1026(%rbx), %rax
	leaq	1028(%rbx,%rcx,2), %rcx
.Lhrdbf_2846:
	movb	%dl, (%rax)
	addq	$2, %rax
	movb	%dh, -1(%rax)
	addq	%rsi, %rdx
	cmpq	%rax, %rcx
	jne	.Lhrdbf_2846
	movzwl	62(%rsp), %eax
	pxor	%xmm2, %xmm2
	movq	16(%rsp), %rdi
	movq	$0, 144(%rsp)
	movaps	%xmm2, 128(%rsp)
	movw	%ax, 140(%rsp)
	xorl	%eax, %eax
	cmpq	$0, 40(%rsp)
	movq	%rdi, %r8
	setne	%al
	xorl	%ebx, %ebx
	movaps	%xmm2, 112(%rsp)
	movl	%eax, 144(%rsp)
	movq	104(%rsp), %rax
	movw	%r13w, 142(%rsp)
	addq	%rdi, %rax
	cmpq	$0, 72(%rsp)
	cmove	%rbx, %rax
	subq	$8, %rsp
	pushq	%rax
	movq	24(%rsp), %rbp
	movq	104(%rsp), %r9
	movq	64(%rsp), %rcx
	movq	%rbp, %rsi
	movq	%rdi, 32(%rsp)
	leaq	128(%rsp), %rdx
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_build
	popq	%rsi
	popq	%rdi
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.Lhrdbf_2848
	movl	$11, %r8d
	movl	$2048, %esi
	movq	%rbp, %rdi
	movq	%r13, %rdx
	movq	%r8, %rax
.Lhrdbf_2934:
	syscall
	movq	16(%rsp), %rdi
	movq	32(%rsp), %rsi
	movq	%r8, %rax
	syscall
	movl	$.Lhrdbf_C104, %edi
	jmp	.Lhrdbf_2833
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2808:
	movb	$46, 160(%rsp,%r12)
	leaq	5(%rax), %r12
	movb	$110, 162(%rsp,%rax)
	movb	$116, 163(%rsp,%rax)
	movb	$120, 164(%rsp,%rax)
	jmp	.Lhrdbf_2811
.Lhrdbf_2864:
	movl	$36, %eax
	jmp	.Lhrdbf_2826
.Lhrdbf_2835:
	imulq	$41576, (%rsp), %rax
	movl	hrdbf_wa_tab+16(%rax), %eax
	cmpl	$36, %eax
	ja	.Lhrdbf_2836
	movq	%rax, 64(%rsp)
	cmpl	$64, %edx
	je	.Lhrdbf_2868
	cmpl	$84, %edx
	je	.Lhrdbf_2868
	movw	$25, 58(%rsp)
	movw	$36, 60(%rsp)
	movw	$17, 62(%rsp)
	movq	$0, 72(%rsp)
	jmp	.Lhrdbf_2838
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2868:
	movq	64(%rsp), %rdi
	movl	$25, %r8d
	movl	$36, %r9d
	movl	$17, %r10d
	movw	%r8w, 58(%rsp)
	movq	%rdi, %rax
	movw	%r9w, 60(%rsp)
	salq	$4, %rax
	movw	%r10w, 62(%rsp)
	addq	%rdi, %rax
	movq	%rax, 72(%rsp)
	jmp	.Lhrdbf_2838
.Lhrdbf_2836:
	movl	$.Lhrdbf_C105, %edi
	jmp	.Lhrdbf_2833
.Lhrdbf_2823:
	movl	$.Lhrdbf_C106, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2834:
	movl	$.Lhrdbf_C106, %edi
	jmp	.Lhrdbf_2833
.Lhrdbf_2841:
	movq	8(%rsp), %rdi
	movl	$11, %eax
	movl	$2048, %esi
	xorl	%edx, %edx
	syscall
	jmp	.Lhrdbf_2831
.Lhrdbf_2938:
	movl	$.Lhrdbf_C108, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2848:
	movq	96(%rsp), %rax
	imulq	$41576, (%rsp), %rdx
	movq	$0, 144(%rsp)
	movaps	%xmm2, 112(%rsp)
	addq	$1, %rax
	movaps	%xmm2, 128(%rsp)
	pushq	%rax
	movq	24(%rsp), %r8
	movq	72(%rsp), %rax
	movl	hrdbf_wa_tab+16(%rdx), %r9d
	movq	%r13, %rdx
	leaq	(%r8,%rax,8), %rax
	pushq	%rax
	movq	64(%rsp), %rcx
	movq	24(%rsp), %rsi
	leaq	128(%rsp), %rdi
	call .Lhrdbf_entry_hrntx_open
	popq	%rdx
	popq	%rcx
	testl	%eax, %eax
	jne	.Lhrdbf_2945
	movl	$438, %r10d
	movl	$257, %r9d
	movl	$524865, %edx
	movq	$-100, %rdi
.Lhrdbf_2850:
	movq	%r9, %rax
	movq	%r14, %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_2850
	xorl	%r10d, %r10d
	movl	$18, %r9d
	movq	%rax, %rdi
	testq	%rax, %rax
	js	.Lhrdbf_2946
.Lhrdbf_2851:
	movq	8(%rsp), %rax
	movq	%r13, %rdx
	subq	%r10, %rdx
	leaq	(%rax,%r10), %rsi
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_2852
	testq	%rax, %rax
	jle	.Lhrdbf_2947
	addq	%rax, %r10
.Lhrdbf_2852:
	cmpq	%r10, %r13
	ja	.Lhrdbf_2851
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2935
	imulq	$41576, (%rsp), %rax
	movq	hrdbf_wa_tab+33232(%rax), %rdi
	addq	$hrdbf_wa_tab, %rax
	testq	%rdi, %rdi
	je	.Lhrdbf_2855
	movq	33248(%rax), %rsi
	movl	$11, %eax
	syscall
.Lhrdbf_2855:
	imulq	$41576, (%rsp), %rax
	movq	hrdbf_wa_tab+33240(%rax), %rdi
	addq	$hrdbf_wa_tab, %rax
	testq	%rdi, %rdi
	je	.Lhrdbf_2856
	movq	33256(%rax), %rsi
	xorl	%edx, %edx
	movl	$11, %eax
	syscall
.Lhrdbf_2856:
	imulq	$41576, (%rsp), %rax
	movq	8(%rsp), %rbx
	movl	hrdbf_wa_cur(%rip), %esi
	movq	%rbx, hrdbf_wa_tab+33232(%rax)
	movq	16(%rsp), %rbx
	imulq	$41576, %rsi, %rcx
	movq	%r13, hrdbf_wa_tab+33248(%rax)
	movq	%rbx, hrdbf_wa_tab+33240(%rax)
	movq	32(%rsp), %rbx
	movq	$0, hrdbf_wa_tab+33264(%rax)
	movq	%rbx, hrdbf_wa_tab+33256(%rax)
	movq	112(%rsp), %rax
	movq	24(%rsp), %rbx
	movq	%rax, hrdbf_wa_tab(%rbx)
	movq	120(%rsp), %rax
	movq	%rax, 8(%r15)
	movq	128(%rsp), %rax
	movq	%rax, 16(%r15)
	movq	136(%rsp), %rax
	movq	%rax, 24(%r15)
	movl	144(%rsp), %eax
	movl	%eax, 32(%r15)
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2857:
	movzbl	(%r14,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37400(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %r12
	jne	.Lhrdbf_2857
	imulq	$41576, %rsi, %rsi
	movl	$1, hrdbf_wa_tab+33284(%rsi)
	call .Lhrdbf_entry_hrdbf_app_top
	addq	$4264, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_2946:
	movl	$11, %r8d
	movq	8(%rsp), %rdi
	movl	$2048, %esi
	movq	%r10, %rdx
	movq	%r8, %rax
	syscall
	movq	16(%rsp), %rdi
	movq	32(%rsp), %rsi
	movq	%r8, %rax
	syscall
	jmp	.Lhrdbf_2831
.Lhrdbf_2947:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rdx, %rsi
	syscall
.Lhrdbf_2935:
	movl	$11, %r8d
	movq	8(%rsp), %rdi
	movl	$2048, %esi
	movq	%r8, %rax
	jmp	.Lhrdbf_2934
.Lhrdbf_2945:
	movl	$11, %r8d
	movq	8(%rsp), %rdi
	movl	$2048, %esi
	movq	%rbx, %rdx
	movq	%r8, %rax
	jmp	.Lhrdbf_2934
.Lhrdbf_2937:
	movl	$.Lhrdbf_C107, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2943:
	movl	$.Lhrdbf_C96, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2944:
	movl	$.Lhrdbf_C89, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2940:
	movl	$.Lhrdbf_C110, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2936:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2941:
	movl	$.Lhrdbf_C111, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2942:
	movl	$.Lhrdbf_C105, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_indexon, .-hrdbf_app_indexon
	.section	.rodata
	.align 8
.Lhrdbf_C112:
	.byte 104,98,99,58,32,67,68,88,32,100,105,114,101,99,116,32,99,104,97,114,97,99,116,101,114,32,107,101,121,32,102,105,101,108,100,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,60,61,50,52,48,10,0
	.align 8
.Lhrdbf_C113:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,114,101,97,100,45,111,110,108,121,32,111,112,101,110,32,114,101,106,101,99,116,101,100,32,40,115,117,98,115,101,116,44,32,102,111,114,109,97,116,44,32,68,66,70,32,109,105,115,109,97,116,99,104,44,32,115,105,122,101,32,111,114,32,73,47,79,41,10,0
	.align 8
.Lhrdbf_C114:
	.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,111,110,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,109,97,105,110,116,101,110,97,110,99,101,41,10,0
	.align 8
.Lhrdbf_C115:
	.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,112,114,101,115,101,110,116,32,98,117,116,32,110,111,116,32,97,100,109,105,116,116,101,100,32,40,111,110,101,32,116,97,103,44,32,115,117,98,115,101,116,44,32,115,105,122,101,32,111,114,32,102,111,114,109,97,116,41,10,0
	.align 8
.Lhrdbf_C116:
	.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
	.align 8
.Lhrdbf_C117:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
	.align 8
.Lhrdbf_C118:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,111,110,108,121,32,111,110,101,32,105,110,100,101,120,32,105,115,32,115,117,112,112,111,114,116,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_order_add
	.type	hrdbf_app_order_add, @function
hrdbf_app_order_add:
.Lhrdbf_entry_hrdbf_app_order_add:
	endbr64
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$4096, %rsp
	orq	$0, (%rsp)
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$41576, %r10, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_2996
	leaq	-1(%rsi), %rax
	movq	%rsi, %rbx
	cmpq	$4090, %rax
	ja	.Lhrdbf_2997
	xorl	%edx, %edx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2950:
	movzbl	(%rdi,%rax), %ecx
	testb	%cl, %cl
	je	.Lhrdbf_2998
	movb	%cl, (%rsp,%rax)
	addq	$1, %rax
	cmpb	$47, %cl
	cmove	%rax, %rdx
	cmpq	%rbx, %rax
	jne	.Lhrdbf_2950
	movq	%rbx, %rax
	xorl	%ecx, %ecx
	cmpq	%rbx, %rdx
	jnb	.Lhrdbf_2953
	movl	$1, %esi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2955:
	cmpb	$46, (%rdi,%rdx)
	cmove	%rdx, %rax
	cmove	%esi, %ecx
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	jne	.Lhrdbf_2955
.Lhrdbf_2953:
	imulq	$41576, %r10, %r8
	movl	hrdbf_wa_tab+33288(%r8), %r12d
	testl	%r12d, %r12d
	jne	.Lhrdbf_2999
.Lhrdbf_2956:
	imulq	$41576, %r10, %rax
	leaq	hrdbf_wa_tab(%rax), %rdx
	movl	hrdbf_wa_tab+41500(%rax), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_3000
	cmpq	$0, 33192(%rdx)
	jne	.Lhrdbf_3001
	testl	%ecx, %ecx
	je	.Lhrdbf_3002
.Lhrdbf_2967:
	imulq	$41576, %r10, %rbp
	movb	$0, (%rsp,%rbx)
	leaq	hrdbf_wa_tab(%rbp), %r13
	addq	$hrdbf_wa_tab+33192, %rbp
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbf_2969
	movl	%r12d, %ecx
	movq	%r13, %rdx
	movq	%rsp, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_open.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_3003
	movl	hrdbf_wa_cur(%rip), %esi
	xorl	%eax, %eax
	imulq	$41576, %rsi, %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2973:
	movzbl	(%rsp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37400(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %rbx
	jne	.Lhrdbf_2973
	imulq	$41576, %rsi, %rsi
	movl	$1, hrdbf_wa_tab+33284(%rsi)
	call .Lhrdbf_entry_hrdbf_app_top
.Lhrdbf_2962:
	addq	$4104, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2999:
	cmpq	%rax, hrdbf_wa_tab+37392(%r8)
	jne	.Lhrdbf_2956
	testq	%rax, %rax
	je	.Lhrdbf_2957
	movl	$1, %r9d
	xorl	%esi, %esi
	xorl	%r13d, %r13d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2960:
	movzbl	(%rdi,%rsi), %edx
	leal	-97(%rdx), %ebp
	leal	-32(%rdx), %r11d
	cmpb	$26, %bpl
	cmovb	%r11d, %edx
	cmpb	%dl, hrdbf_wa_tab+33292(%r8,%rsi)
	cmovne	%r13d, %r9d
	addq	$1, %rsi
	cmpq	%rsi, %rax
	jne	.Lhrdbf_2960
	testl	%r9d, %r9d
	je	.Lhrdbf_2956
.Lhrdbf_2957:
	imulq	$41576, %r10, %rdx
	movl	hrdbf_wa_tab+41496(%rdx), %eax
	addq	$hrdbf_wa_tab, %rdx
	cmpl	$1, %eax
	je	.Lhrdbf_3004
	cmpl	$2, %eax
	je	.Lhrdbf_3005
	cmpl	$3, %eax
	je	.Lhrdbf_3006
	cmpl	$4, %eax
	jne	.Lhrdbf_2956
	movl	$.Lhrdbf_C116, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3002:
	cmpl	$1, %r12d
	movb	$46, (%rsp,%rbx)
	sbbl	%edx, %edx
	andl	$11, %edx
	addl	$99, %edx
	cmpl	$1, %r12d
	sbbl	%eax, %eax
	movb	%dl, 1(%rsp,%rbx)
	leaq	3(%rbx), %rdx
	andl	$16, %eax
	addl	$100, %eax
	movb	%al, 2(%rsp,%rbx)
	addq	$4, %rbx
	movb	$120, (%rsp,%rdx)
	jmp	.Lhrdbf_2967
.Lhrdbf_3004:
	movl	$1, 33284(%rdx)
	call .Lhrdbf_entry_hrdbf_app_top
	jmp	.Lhrdbf_2962
.Lhrdbf_2998:
	movl	$.Lhrdbf_C108, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3000:
	movl	$.Lhrdbf_C117, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3003:
	movl	hrdbf_wa_cur(%rip), %r10d
.Lhrdbf_2969:
	imulq	$41576, %r10, %r10
	cmpl	$0, hrdbf_wa_tab+33288(%r10)
	je	.Lhrdbf_2978
	cmpl	$3, %eax
	je	.Lhrdbf_2977
.Lhrdbf_2978:
	movl	$.Lhrdbf_C113, %edi
.Lhrdbf_2971:
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2977:
	movl	$.Lhrdbf_C112, %edi
	jmp	.Lhrdbf_2971
.Lhrdbf_3006:
	movl	$.Lhrdbf_C115, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3005:
	movl	$.Lhrdbf_C114, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3001:
	movl	$.Lhrdbf_C118, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2997:
	movl	$.Lhrdbf_C107, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2996:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_order_add, .-hrdbf_app_order_add
	.p2align 4
	.globl	hrdbf_app_order_clear
	.type	hrdbf_app_order_clear, @function
hrdbf_app_order_clear:
.Lhrdbf_entry_hrdbf_app_order_clear:
	endbr64
	movl	hrdbf_wa_cur(%rip), %esi
	pushq	%rbp
	pushq	%rbx
	imulq	$41576, %rsi, %rsi
	cmpb	$0, hrdbf_wa_tab+40(%rsi)
	je	.Lhrdbf_3012
	leaq	hrdbf_wa_tab+33192(%rsi), %rbp
	leaq	hrdbf_wa_tab(%rsi), %rbx
	addq	$hrdbf_wa_tab+37400, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_flush
	testl	%eax, %eax
	jne	.Lhrdbf_3013
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbf_3014
	movl	$0, 33284(%rbx)
	movq	$0, 33272(%rbx)
	movb	$0, 37400(%rbx)
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_3012:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3014:
	movl	$.Lhrdbf_C89, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3013:
	movl	$.Lhrdbf_C96, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_order_clear, .-hrdbf_app_order_clear
	.p2align 4
	.globl	hrdbf_app_set_found
	.type	hrdbf_app_set_found, @function
hrdbf_app_set_found:
.Lhrdbf_entry_hrdbf_app_set_found:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_3017
	xorl	%eax, %eax
	testq	%rdi, %rdi
	setne	%al
	movl	%eax, 33280(%rdx)
	ret
.Lhrdbf_3017:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_set_found, .-hrdbf_app_set_found
	.p2align 4
	.globl	hrdbf_app_found
	.type	hrdbf_app_found, @function
hrdbf_app_found:
.Lhrdbf_entry_hrdbf_app_found:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_3020
	movl	33280(%rdx), %eax
	ret
.Lhrdbf_3020:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_found, .-hrdbf_app_found
	.section	.rodata
	.align 8
.Lhrdbf_C119:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,115,101,101,107,32,114,101,113,117,105,114,101,115,32,97,110,32,111,112,101,110,32,105,110,100,101,120,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_seek
	.type	hrdbf_app_seek, @function
hrdbf_app_seek:
.Lhrdbf_entry_hrdbf_app_seek:
	endbr64
	pushq	%rbp
	pushq	%rbx
	subq	$16, %rsp
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$41576, %rbp, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_3028
	leaq	hrdbf_wa_tab(%rax), %rbx
	cmpq	$0, 33192(%rbx)
	je	.Lhrdbf_3023
	movl	33284(%rbx), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_3023
	xorl	%r8d, %r8d
	testq	%rcx, %rcx
	leaq	hrdbf_wa_tab+33192(%rax), %r10
	setne	%r8b
	xorl	%ecx, %ecx
	leaq	12(%rsp), %r9
	testq	%rdx, %rdx
	setne	%cl
	movq	%rsi, %rdx
	movq	%rdi, %rsi
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrntx_seek
	movl	%eax, %eax
	movq	%rax, 33272(%rbx)
	movl	12(%rsp), %eax
	movl	%eax, 33280(%rbx)
	call .Lhrdbf_entry_hrdbf_app_order_sync
	movl	33288(%rbx), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.Lhrdbf_3025
	movl	33216(%rbx), %eax
	testl	%eax, %eax
	sete	%al
.Lhrdbf_3025:
	imulq	$41576, %rbp, %rbp
	movb	%al, hrdbf_wa_tab+38(%rbp)
	movslq	12(%rsp), %rax
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_3023:
	movl	$.Lhrdbf_C119, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3028:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_seek, .-hrdbf_app_seek
	.section	.rodata
	.align 8
.Lhrdbf_C120:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,115,101,101,107,32,101,120,112,101,99,116,115,32,97,32,99,104,97,114,97,99,116,101,114,32,107,101,121,32,118,97,108,117,101,10,0
	.align 8
.Lhrdbf_C121:
	.byte 104,98,99,58,32,68,66,70,32,100,97,116,101,32,115,101,101,107,32,111,110,32,97,32,100,101,115,99,101,110,100,105,110,103,32,116,105,109,101,115,116,97,109,112,32,105,110,100,101,120,32,105,115,32,117,110,109,101,97,115,117,114,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_seek_dyn
	.type	hrdbf_app_seek_dyn, @function
hrdbf_app_seek_dyn:
.Lhrdbf_entry_hrdbf_app_seek_dyn:
	endbr64
	pushq	%r13
	movq	%rcx, %r13
	pushq	%r12
	movq	%rdx, %r12
	pushq	%rbp
	pushq	%rbx
	subq	$296, %rsp
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$41576, %rdx, %rcx
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.Lhrdbf_3091
	movq	%rdi, %rbx
	movq	%rsi, %rdi
	leaq	hrdbf_wa_tab(%rcx), %rsi
	cmpq	$0, 33192(%rsi)
	je	.Lhrdbf_3031
	movl	33284(%rsi), %esi
	testl	%esi, %esi
	je	.Lhrdbf_3031
	movzbl	%bl, %eax
	leal	-2(%rax), %esi
	andl	$-3, %esi
	je	.Lhrdbf_3092
	testl	%eax, %eax
	je	.Lhrdbf_3046
	cmpl	$9, %eax
	je	.Lhrdbf_3046
	cmpl	$5, %eax
	je	.Lhrdbf_3093
	cmpl	$12, %eax
	je	.Lhrdbf_3094
	addq	$hrdbf_wa_tab+33192, %rcx
	cmpl	$17, %eax
	sete	%sil
	cmpl	$11, %eax
	sete	%r8b
	orl	%r8d, %esi
	testq	%rdi, %rdi
	sete	%r8b
	andb	%sil, %r8b
	jne	.Lhrdbf_3095
	cmpl	$17, %eax
	je	.Lhrdbf_3096
	testb	%sil, %sil
	jne	.Lhrdbf_3097
.Lhrdbf_3056:
	imulq	$41576, %rdx, %rdx
	movl	24(%rcx), %eax
	movq	%rax, %r8
	leaq	hrdbf_wa_tab(%rdx), %rdi
	movq	%rax, hrdbf_wa_tab+33272(%rdx)
	movl	$0, hrdbf_wa_tab+33280(%rdx)
	call .Lhrdbf_entry_hrdbf_app_order_sync
	orl	33288(%rdi), %r8d
	sete	38(%rdi)
	addq	$296, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3092:
	testq	%rdi, %rdi
	je	.Lhrdbf_3098
	movq	-8(%rdi), %rsi
	addq	$296, %rsp
	movq	%r13, %rcx
	movq	%r12, %rdx
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	jmp .Lhrdbf_entry_hrdbf_app_seek
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3093:
	testq	%rbx, %rbx
	js	.Lhrdbf_3099
.Lhrdbf_3039:
	movq	%rdi, %xmm0
	comisd	.Lhrdbf_C10(%rip), %xmm0
	movabs	$9223372036854775807, %rdi
	jbe	.Lhrdbf_3090
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3046:
	imulq	$41576, %rdx, %rdx
	movzwl	hrdbf_wa_tab+33220(%rdx), %esi
	movq	%rsp, %rdx
	call .Lhrdbf_entry_hrdbf_app_pad_ll
	movq	%r13, %rcx
	movq	%r12, %rdx
	movq	%rsp, %rdi
	movq	%rax, %rsi
	call .Lhrdbf_entry_hrdbf_app_seek
.Lhrdbf_3029:
	addq	$296, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3095:
	cmpl	$11, %eax
	jne	.Lhrdbf_3056
	imulq	$41576, %rdx, %r9
	movzwl	hrdbf_wa_tab+33222(%r9), %eax
	cmpw	$2045, %ax
	ja	.Lhrdbf_3056
	movzwl	%ax, %esi
	addq	$4, %rax
	salq	$4, %rax
	cmpb	$68, hrdbf_wa_tab+11(%r9,%rax)
	jne	.Lhrdbf_3056
.Lhrdbf_3051:
	imulq	$41576, %rdx, %rax
	addq	$4, %rsi
	salq	$4, %rsi
	movzbl	hrdbf_wa_tab+11(%rsi,%rax), %eax
	cmpb	$64, %al
	je	.Lhrdbf_3063
	cmpb	$84, %al
	je	.Lhrdbf_3063
	cmpb	$68, %al
	jne	.Lhrdbf_3056
	testb	%r8b, %r8b
	je	.Lhrdbf_3059
	movabs	$2314885530818453536, %rax
	movq	%rsp, %rbp
	movq	%rax, (%rsp)
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3061:
	movq	%r13, %rcx
	movq	%r12, %rdx
	movl	$8, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_app_seek
	jmp	.Lhrdbf_3029
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3094:
	movzbl	%bh, %ebx
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rdi, %xmm0
	leal	-1(%rbx), %eax
	testl	%ebx, %ebx
	je	.Lhrdbf_3044
	movsd	.Lhrdbf_C0(%rip), %xmm1
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3045:
	divsd	%xmm1, %xmm0
	subl	$1, %eax
	jnb	.Lhrdbf_3045
.Lhrdbf_3044:
	comisd	.Lhrdbf_C10(%rip), %xmm0
	movabs	$9223372036854775807, %rdi
	ja	.Lhrdbf_3046
.Lhrdbf_3090:
	movsd	.Lhrdbf_C11(%rip), %xmm1
	addq	$1, %rdi
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_3046
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_3100
	addsd	.Lhrdbf_C12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.Lhrdbf_3046
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3099:
	movq	(%rdi), %rdi
	jmp	.Lhrdbf_3039
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3097:
	imulq	$41576, %rdx, %rax
	movzwl	hrdbf_wa_tab+33222(%rax), %eax
	movzwl	%ax, %esi
	cmpw	$2045, %ax
	ja	.Lhrdbf_3056
	jmp	.Lhrdbf_3051
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3096:
	movq	%rdi, %rax
	movl	%edi, %esi
	movq	%rsp, %rbp
	shrq	$32, %rax
	movl	%eax, %r8d
	orl	%edi, %eax
	je	.Lhrdbf_3101
	movq	%rbp, %rdx
	movl	%r8d, %edi
	call .Lhrdbf_entry_hrntx_ts_key.part.0
.Lhrdbf_3055:
	movq	%r13, %rcx
	movq	%r12, %rdx
	movl	$17, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_app_seek
	jmp	.Lhrdbf_3029
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3100:
	subsd	.Lhrdbf_C12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.Lhrdbf_3046
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3063:
	imulq	$41576, %rdx, %rdx
	movl	hrdbf_wa_tab+33224(%rdx), %eax
	testl	%eax, %eax
	jg	.Lhrdbf_3102
	movq	%rsp, %rbp
	leaq	7(%rsp), %rdx
	movl	$3435973837, %esi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3058:
	movl	%edi, %eax
	imulq	%rsi, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %ecx
	addl	%ecx, %ecx
	subl	%ecx, %edi
	addl	$48, %edi
	movb	%dil, (%rdx)
	movl	%eax, %edi
	movq	%rdx, %rax
	subq	$1, %rdx
	cmpq	%rbp, %rax
	jne	.Lhrdbf_3058
	jmp	.Lhrdbf_3061
.Lhrdbf_3101:
	movq	%rbp, %rax
	leaq	17(%rsp), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3054:
	movb	$48, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_3054
	jmp	.Lhrdbf_3055
.Lhrdbf_3059:
	movq	%rsp, %rbp
	leaq	7(%rsp), %rdx
	movl	$3435973837, %esi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3060:
	movl	%edi, %eax
	imulq	%rsi, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %ecx
	addl	%ecx, %ecx
	subl	%ecx, %edi
	addl	$48, %edi
	movb	%dil, (%rdx)
	movl	%eax, %edi
	movq	%rdx, %rax
	subq	$1, %rdx
	cmpq	%rax, %rbp
	jne	.Lhrdbf_3060
	jmp	.Lhrdbf_3061
.Lhrdbf_3031:
	movl	$.Lhrdbf_C119, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3091:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3098:
	movl	$.Lhrdbf_C120, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3102:
	movl	$.Lhrdbf_C121, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_seek_dyn, .-hrdbf_app_seek_dyn
	.p2align 4
	.globl	hrdbf_app_recno
	.type	hrdbf_app_recno, @function
hrdbf_app_recno:
.Lhrdbf_entry_hrdbf_app_recno:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_3105
	movq	24(%rdx), %rax
	ret
.Lhrdbf_3105:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_recno, .-hrdbf_app_recno
	.p2align 4
	.globl	hrdbf_app_valtype_pos
	.type	hrdbf_app_valtype_pos, @function
hrdbf_app_valtype_pos:
.Lhrdbf_entry_hrdbf_app_valtype_pos:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	addq	$3, %rdi
	salq	$4, %rdi
	imulq	$41576, %rax, %rax
	movzbl	hrdbf_wa_tab+11(%rdi,%rax), %edx
	movl	%edx, %ecx
	andl	$-5, %ecx
	cmpb	$66, %cl
	je	.Lhrdbf_3108
	cmpb	$73, %dl
	jne	.Lhrdbf_3110
.Lhrdbf_3108:
	movl	$hrdbf_app_vt_n, %eax
.Lhrdbf_3107:
	movl	$1, %edx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3110:
	cmpb	$64, %dl
	jne	.Lhrdbf_3111
.Lhrdbf_3109:
	movl	$hrdbf_app_vt_t, %eax
	movl	$1, %edx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3111:
	cmpb	$61, %dl
	je	.Lhrdbf_3109
	leaq	hrdbf_wa_tab+11(%rdi,%rax), %rax
	jmp	.Lhrdbf_3107
	.size	hrdbf_app_valtype_pos, .-hrdbf_app_valtype_pos
	.p2align 4
	.globl	hrdbf_app_lastrec
	.type	hrdbf_app_lastrec, @function
hrdbf_app_lastrec:
.Lhrdbf_entry_hrdbf_app_lastrec:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_3114
	movl	16(%rdx), %eax
	ret
.Lhrdbf_3114:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_lastrec, .-hrdbf_app_lastrec
	.p2align 4
	.globl	hrdbf_app_reccount
	.type	hrdbf_app_reccount, @function
hrdbf_app_reccount:
.Lhrdbf_entry_hrdbf_app_reccount:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	xorl	%r8d, %r8d
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_3115
	movl	hrdbf_wa_tab+16(%rax), %r8d
.Lhrdbf_3115:
	movq	%r8, %rax
	ret
	.size	hrdbf_app_reccount, .-hrdbf_app_reccount
	.p2align 4
	.globl	hrdbf_app_fcount
	.type	hrdbf_app_fcount, @function
hrdbf_app_fcount:
.Lhrdbf_entry_hrdbf_app_fcount:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_3120
	movzwl	36(%rdx), %eax
	ret
.Lhrdbf_3120:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_fcount, .-hrdbf_app_fcount
	.p2align 4
	.globl	hrdbf_app_goto
	.type	hrdbf_app_goto, @function
hrdbf_app_goto:
.Lhrdbf_entry_hrdbf_app_goto:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rcx
	je	.Lhrdbf_3127
	movl	$0, 33280(%rcx)
	testq	%rdi, %rdi
	jle	.Lhrdbf_3123
	movl	16(%rcx), %ecx
	xorl	%edx, %edx
	cmpq	%rdi, %rcx
	jb	.Lhrdbf_3123
.Lhrdbf_3124:
	imulq	$41576, %rax, %rax
	addq	$hrdbf_wa_tab, %rax
	cmpq	$0, 33192(%rax)
	movq	%rdi, 24(%rax)
	movb	%dl, 39(%rax)
	movb	%dl, 38(%rax)
	je	.Lhrdbf_3121
	movl	33284(%rax), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_3128
.Lhrdbf_3121:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3123:
	imulq	$41576, %rax, %rdx
	movl	hrdbf_wa_tab+16(%rdx), %edi
	movl	$1, %edx
	addq	$1, %rdi
	jmp	.Lhrdbf_3124
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3128:
	jmp .Lhrdbf_entry_hrdbf_app_cursor_replant
.Lhrdbf_3127:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_goto, .-hrdbf_app_goto
	.p2align 4
	.globl	hrdbf_app_ordselect
	.type	hrdbf_app_ordselect, @function
hrdbf_app_ordselect:
.Lhrdbf_entry_hrdbf_app_ordselect:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rcx
	je	.Lhrdbf_3138
	testq	%rdi, %rdi
	jle	.Lhrdbf_3131
	cmpq	$0, 33192(%rcx)
	je	.Lhrdbf_3139
	cmpq	$1, %rdi
	jne	.Lhrdbf_3131
	movl	$1, 33284(%rcx)
	movq	24(%rcx), %rdi
	jmp .Lhrdbf_entry_hrdbf_app_cursor_replant
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3139:
	movl	41496(%rcx), %edx
	cmpl	$2, %edx
	je	.Lhrdbf_3140
	cmpl	$3, %edx
	je	.Lhrdbf_3141
	cmpl	$4, %edx
	je	.Lhrdbf_3142
.Lhrdbf_3131:
	imulq	$41576, %rax, %rax
	movl	$0, hrdbf_wa_tab+33284(%rax)
	ret
.Lhrdbf_3138:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3142:
	movl	$.Lhrdbf_C116, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3141:
	movl	$.Lhrdbf_C115, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3140:
	movl	$.Lhrdbf_C114, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_ordselect, .-hrdbf_app_ordselect
	.p2align 4
	.globl	hrdbf_app_bof
	.type	hrdbf_app_bof, @function
hrdbf_app_bof:
.Lhrdbf_entry_hrdbf_app_bof:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_3145
	movzbl	38(%rdx), %eax
	ret
.Lhrdbf_3145:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_bof, .-hrdbf_app_bof
	.p2align 4
	.globl	hrdbf_app_eof
	.type	hrdbf_app_eof, @function
hrdbf_app_eof:
.Lhrdbf_entry_hrdbf_app_eof:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_3148
	movzbl	39(%rdx), %eax
	ret
.Lhrdbf_3148:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_eof, .-hrdbf_app_eof
	.p2align 4
	.globl	hrdbf_app_deleted
	.type	hrdbf_app_deleted, @function
hrdbf_app_deleted:
.Lhrdbf_entry_hrdbf_app_deleted:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rcx
	je	.Lhrdbf_3153
	movq	24(%rcx), %rdx
	movl	16(%rcx), %esi
	xorl	%r8d, %r8d
	cmpq	%rsi, %rdx
	ja	.Lhrdbf_3149
	movzwl	34(%rcx), %esi
	subq	$1, %rdx
	movzwl	32(%rcx), %ecx
	xorl	%r8d, %r8d
	imulq	%rsi, %rdx
	addq	hrdbf_wa_tab(%rax), %rdx
	cmpb	$42, (%rdx,%rcx)
	sete	%r8b
.Lhrdbf_3149:
	movq	%r8, %rax
	ret
.Lhrdbf_3153:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_deleted, .-hrdbf_app_deleted
	.p2align 4
	.globl	hrdbf_app_get
	.type	hrdbf_app_get, @function
hrdbf_app_get:
.Lhrdbf_entry_hrdbf_app_get:
	endbr64
	jmp .Lhrdbf_entry_hrdbf_app_get_ord
	.size	hrdbf_app_get, .-hrdbf_app_get
	.p2align 4
	.globl	hrdbf_app_get_name
	.type	hrdbf_app_get_name, @function
hrdbf_app_get_name:
.Lhrdbf_entry_hrdbf_app_get_name:
	endbr64
	pushq	%rbp
	movq	%rsi, %r9
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$41576, %rsi, %rsi
	cmpb	$0, hrdbf_wa_tab+40(%rsi)
	je	.Lhrdbf_3156
	movzwl	hrdbf_wa_tab+36(%rsi), %ebx
	movq	%rdi, %r10
	testl	%ebx, %ebx
	je	.Lhrdbf_3158
	movq	%rdx, %rbp
	addq	$hrdbf_wa_tab+64, %rsi
	xorl	%r11d, %r11d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3168:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3159:
	cmpb	$0, (%rsi,%rax)
	je	.Lhrdbf_3160
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_3159
.Lhrdbf_3160:
	cmpq	%rax, %r9
	je	.Lhrdbf_3178
.Lhrdbf_3162:
	addl	$1, %r11d
	addq	$16, %rsi
	cmpl	%r11d, %ebx
	jne	.Lhrdbf_3168
.Lhrdbf_3158:
	movq	%r9, %rsi
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3178:
	testq	%r9, %r9
	je	.Lhrdbf_3163
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_3167
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3179:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.Lhrdbf_3163
.Lhrdbf_3167:
	movzbl	(%r10,%rcx), %eax
	leal	-97(%rax), %edi
	leal	-32(%rax), %edx
	cmpb	$26, %dil
	cmovb	%edx, %eax
	movzbl	(%rsi,%rcx), %edx
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %edi
	cmpb	$26, %r8b
	cmovb	%edi, %edx
	cmpb	%al, %dl
	je	.Lhrdbf_3179
	cmpq	%rcx, %r9
	jne	.Lhrdbf_3162
.Lhrdbf_3163:
	addq	$8, %rsp
	movq	%rbp, %rsi
	leal	1(%r11), %edi
	popq	%rbx
	popq	%rbp
	jmp .Lhrdbf_entry_hrdbf_app_get_ord
.Lhrdbf_3156:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_get_name, .-hrdbf_app_get_name
	.section	.rodata
	.align 8
.Lhrdbf_C122:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,114,101,113,117,105,114,101,115,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,10,0
	.align 8
.Lhrdbf_C123:
	.byte 104,98,99,58,32,68,66,70,32,114,101,99,111,114,100,32,109,117,116,97,116,105,111,110,32,111,110,32,97,32,116,97,98,108,101,32,119,105,116,104,32,97,32,109,111,100,105,102,105,99,97,116,105,111,110,32,115,116,97,109,112,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,10,0
	.align 8
.Lhrdbf_C124:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,111,114,100,105,110,97,108,32,111,117,116,115,105,100,101,32,116,104,101,32,111,112,101,110,32,97,114,101,97,10,0
	.align 8
.Lhrdbf_C125:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,119,114,105,116,101,32,114,101,113,117,105,114,101,115,32,97,32,119,114,105,116,97,98,108,101,32,109,101,109,111,32,116,97,98,108,101,32,111,112,101,110,10,0
	.align 8
.Lhrdbf_C126:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,119,114,105,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C127:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,116,121,112,101,32,109,105,115,109,97,116,99,104,10,0
	.align 8
.Lhrdbf_C128:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,101,110,99,111,100,105,110,103,32,114,101,106,101,99,116,101,100,10,0
	.align 8
.Lhrdbf_C129:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_fieldput
	.type	hrdbf_app_fieldput, @function
hrdbf_app_fieldput:
.Lhrdbf_entry_hrdbf_app_fieldput:
	endbr64
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$16, %rsp
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$41576, %rbx, %rcx
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.Lhrdbf_3297
	leaq	hrdbf_wa_tab(%rcx), %r13
	movl	32992(%r13), %eax
	testl	%eax, %eax
	je	.Lhrdbf_3182
	movq	%rdx, %r8
	movzwl	36(%r13), %edx
	movq	%rdi, %r12
	movq	%rdx, %rdi
	testl	%edx, %edx
	je	.Lhrdbf_3184
	subl	$1, %edx
	leaq	hrdbf_wa_tab+75(%rcx), %rax
	salq	$4, %rdx
	leaq	hrdbf_wa_tab+91(%rcx,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3186:
	cmpb	$61, (%rax)
	je	.Lhrdbf_3298
	addq	$16, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_3186
	testq	%r12, %r12
	jle	.Lhrdbf_3184
	cmpq	%r12, %rdi
	jl	.Lhrdbf_3184
	leaq	3(%r12), %rdi
	leaq	-1(%r12), %r9
	salq	$4, %rdi
	leaq	hrdbf_wa_tab(%rcx,%rdi), %r14
	imulq	$41576, %rbx, %rcx
	leaq	hrdbf_wa_tab(%rcx), %rdx
	leaq	hrdbf_wa_tab(%rdi,%rcx), %rcx
	movq	24(%rdx), %rax
	movzwl	34(%rdx), %r10d
	subq	$1, %rax
	imulq	%r10, %rax
	movzwl	32(%rdx), %r10d
	addq	%r10, %rax
	addq	32960(%rdx), %rax
	movzbl	%sil, %r10d
	movq	%rax, %rbp
	movzbl	11(%rcx), %eax
	cmpb	$73, %al
	je	.Lhrdbf_3188
	ja	.Lhrdbf_3189
	cmpb	$67, %al
	je	.Lhrdbf_3190
	jbe	.Lhrdbf_3299
	cmpb	$68, %al
	jne	.Lhrdbf_3300
	cmpl	$11, %r10d
	je	.Lhrdbf_3301
.Lhrdbf_3218:
	cmpl	$1, %r10d
	jne	.Lhrdbf_3194
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_blank
.Lhrdbf_3207:
	cmpl	$3, %eax
	je	.Lhrdbf_3194
	testl	%eax, %eax
	jne	.Lhrdbf_3302
.Lhrdbf_3220:
	imulq	$41576, %rbx, %rbx
	movq	%r13, %rdi
	addq	$hrdbf_wa_tab, %rbx
	movq	24(%rbx), %rsi
	call .Lhrdbf_entry_hrdbf_file_write_record
	testl	%eax, %eax
	jne	.Lhrdbf_3303
	cmpq	$0, 33192(%rbx)
	je	.Lhrdbf_3180
	movzwl	33222(%rbx), %eax
	addq	$1, %rax
	cmpq	%r12, %rax
	je	.Lhrdbf_3304
.Lhrdbf_3180:
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3189:
	cmpb	$77, %al
	je	.Lhrdbf_3197
	jbe	.Lhrdbf_3305
	cmpb	$78, %al
	je	.Lhrdbf_3196
	cmpb	$84, %al
	jne	.Lhrdbf_3194
.Lhrdbf_3192:
	cmpl	$17, %r10d
	je	.Lhrdbf_3306
	cmpl	$11, %r10d
	jne	.Lhrdbf_3194
	movl	%r8d, %esi
	xorl	%edx, %edx
	testl	%r8d, %r8d
	je	.Lhrdbf_3216
	movl	%r8d, %r8d
	movl	$3518437209, %ecx
	imulq	$1374389535, %r8, %rdx
	imulq	%r8, %rcx
	shrq	$37, %rdx
	movl	%edx, %eax
	shrq	$45, %rcx
	imulq	$1374389535, %rax, %rax
	shrq	$37, %rax
	imull	$100, %eax, %edi
	movl	%edx, %eax
	subl	%edi, %eax
	movl	%eax, %edx
	leaq	(%rdx,%rdx,8), %rdx
	movq	%rdx, %rdi
	salq	$4, %rdi
	leaq	(%rdx,%rdi), %r8
	cmpl	$2, %eax
	jbe	.Lhrdbf_3307
	movabs	$737869762948382065, %rdx
	movq	%rcx, %rdi
	shrq	$4, %rdi
	movq	%rdi, %rax
	mulq	%rdx
	leaq	(%rdx,%rdx,4), %rax
	movq	%rdx, %rdi
	leaq	-457(%r8), %rdx
	movabs	$-3689348814741910323, %r8
	leaq	(%rax,%rax,4), %rax
	salq	$4, %rax
	subq	%rax, %rcx
	movq	%rdx, %rax
	mulq	%r8
	shrq	$2, %rdx
.Lhrdbf_3247:
	movl	%esi, %eax
	imulq	$146097, %rdi, %rdi
	imulq	$1374389535, %rax, %rax
	shrq	$37, %rax
	imull	$100, %eax, %eax
	subl	%eax, %esi
	leaq	(%rcx,%rcx,8), %rax
	leaq	(%rcx,%rax,8), %rax
	addl	$1721119, %esi
	shrq	$2, %rcx
	addq	%rdx, %rsi
	leaq	(%rax,%rax,4), %rax
	movabs	$2951479051793528259, %rdx
	addq	%rax, %rsi
	movq	%rcx, %rax
	mulq	%rdx
	addq	%rcx, %rsi
	addq	%rdi, %rsi
	movq	%rdx, %rcx
	shrq	$2, %rcx
	subq	%rcx, %rsi
	movq	%rsi, %rdx
	salq	$32, %rdx
.Lhrdbf_3216:
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_ts
	jmp	.Lhrdbf_3207
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3305:
	cmpb	$76, %al
	jne	.Lhrdbf_3194
	cmpl	$3, %r10d
	jne	.Lhrdbf_3218
	imulq	$41576, %rbx, %rax
	addq	$4, %r9
	salq	$4, %r9
	cmpq	$1, %r8
	movzwl	hrdbf_wa_tab+14(%r9,%rax), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, 0(%rbp,%rdx)
	jmp	.Lhrdbf_3220
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3300:
	cmpb	$70, %al
	jne	.Lhrdbf_3194
.Lhrdbf_3196:
	cmpl	$12, %r10d
	je	.Lhrdbf_3308
	testl	%r10d, %r10d
	je	.Lhrdbf_3251
	cmpl	$9, %r10d
	je	.Lhrdbf_3251
	cmpl	$5, %r10d
	jne	.Lhrdbf_3218
	testq	%rsi, %rsi
	jns	.Lhrdbf_3212
	movq	(%r8), %r8
.Lhrdbf_3212:
	movq	%r8, %xmm0
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_number_double
	jmp	.Lhrdbf_3207
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3299:
	cmpb	$64, %al
	je	.Lhrdbf_3192
	cmpb	$66, %al
	jne	.Lhrdbf_3194
	cmpl	$12, %r10d
	je	.Lhrdbf_3309
	testl	%r10d, %r10d
	je	.Lhrdbf_3252
	cmpl	$9, %r10d
	je	.Lhrdbf_3252
	cmpl	$5, %r10d
	jne	.Lhrdbf_3194
	testq	%rsi, %rsi
	js	.Lhrdbf_3310
.Lhrdbf_3228:
	imulq	$41576, %rbx, %rax
	addq	$4, %r9
	salq	$4, %r9
	leaq	hrdbf_wa_tab(%r9,%rax), %rax
	cmpb	$8, 12(%rax)
	movzwl	14(%rax), %edx
	jne	.Lhrdbf_3194
	xorl	%eax, %eax
	leaq	0(%rbp,%rdx), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3229:
	leal	0(,%rax,8), %ecx
	movq	%r8, %rdx
	shrq	%cl, %rdx
	movb	%dl, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbf_3229
	jmp	.Lhrdbf_3220
.Lhrdbf_3304:
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	jmp .Lhrdbf_entry_hrdbf_app_rebuild_index
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3197:
	leal	-2(%r10), %eax
	andl	$-3, %eax
	jne	.Lhrdbf_3239
	movq	-8(%r8), %r9
	testq	%r9, %r9
	je	.Lhrdbf_3292
	cmpb	$0, 33024(%rdx)
	je	.Lhrdbf_3242
	leaq	12(%rsp), %rcx
	movq	%r9, %rdx
	movq	%r8, %rsi
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrdbf_file_write_memo.part.0
	cmpl	$6, %eax
	je	.Lhrdbf_3242
	testl	%eax, %eax
	jne	.Lhrdbf_3311
	movl	12(%rsp), %edx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_memo_ptr
	jmp	.Lhrdbf_3207
.Lhrdbf_3239:
	cmpl	$1, %r10d
	jne	.Lhrdbf_3194
.Lhrdbf_3292:
	xorl	%edx, %edx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_memo_ptr
	jmp	.Lhrdbf_3207
.Lhrdbf_3188:
	cmpb	$8, 12(%rcx)
	je	.Lhrdbf_3312
	cmpl	$12, %r10d
	je	.Lhrdbf_3313
	testl	%r10d, %r10d
	je	.Lhrdbf_3254
	cmpl	$9, %r10d
	je	.Lhrdbf_3254
	cmpl	$5, %r10d
	jne	.Lhrdbf_3194
	testq	%rsi, %rsi
	jns	.Lhrdbf_3238
	movq	(%r8), %r8
.Lhrdbf_3238:
	movq	%r8, %xmm0
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_int32_double
	jmp	.Lhrdbf_3207
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3190:
	leal	-2(%r10), %eax
	andl	$-3, %eax
	jne	.Lhrdbf_3218
	movzbl	12(%rcx), %edx
	movq	-8(%r8), %rax
	movzwl	14(%rcx), %edi
	addq	%rbp, %rdi
	cmpq	%rax, %rdx
	cmovbe	%rdx, %rax
	testq	%rax, %rax
	je	.Lhrdbf_3201
	movq	%rdi, %rcx
	leaq	(%r8,%rax), %rsi
	subq	%r8, %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3202:
	movzbl	(%r8), %edx
	movb	%dl, (%rcx,%r8)
	addq	$1, %r8
	cmpq	%r8, %rsi
	jne	.Lhrdbf_3202
	imulq	$41576, %rbx, %rcx
	leaq	4(%r9), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+12(%rdx,%rcx), %edx
.Lhrdbf_3201:
	cmpq	%rax, %rdx
	jbe	.Lhrdbf_3220
	imulq	$41576, %rbx, %rcx
	leaq	4(%r9), %rdx
	salq	$4, %rdx
	leaq	hrdbf_wa_tab(%rdx,%rcx), %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3204:
	movb	$32, (%rdi,%rax)
	movzbl	12(%rcx), %edx
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.Lhrdbf_3204
	jmp	.Lhrdbf_3220
.Lhrdbf_3309:
	movl	%esi, %eax
	pxor	%xmm0, %xmm0
	movzbl	%ah, %esi
	cvtsi2sdq	%r8, %xmm0
	leal	-1(%rsi), %eax
	testl	%esi, %esi
	je	.Lhrdbf_3222
	movsd	.Lhrdbf_C0(%rip), %xmm1
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3223:
	divsd	%xmm1, %xmm0
	subl	$1, %eax
	jnb	.Lhrdbf_3223
.Lhrdbf_3222:
	imulq	$41576, %rbx, %rax
	addq	$4, %r9
	salq	$4, %r9
	leaq	hrdbf_wa_tab(%r9,%rax), %rax
	cmpb	$8, 12(%rax)
	movzwl	14(%rax), %edx
	jne	.Lhrdbf_3194
	movzwl	%dx, %ecx
	movq	%xmm0, %rax
	xorl	%edx, %edx
	leaq	0(%rbp,%rcx), %rsi
.Lhrdbf_3224:
	leal	0(,%rdx,8), %ecx
	movq	%rax, %rdi
	shrq	%cl, %rdi
	movb	%dil, (%rsi,%rdx)
	addq	$1, %rdx
	cmpq	$8, %rdx
	jne	.Lhrdbf_3224
	jmp	.Lhrdbf_3220
.Lhrdbf_3307:
	movabs	$737869762948382065, %rdx
	subq	$1, %rcx
	movq	%rcx, %rdi
	shrq	$4, %rdi
	movq	%rdi, %rax
	mulq	%rdx
	leaq	(%rdx,%rdx,4), %rax
	movq	%rdx, %rdi
	leaq	1379(%r8), %rdx
	movabs	$-3689348814741910323, %r8
	leaq	(%rax,%rax,4), %rax
	salq	$4, %rax
	subq	%rax, %rcx
	movq	%rdx, %rax
	mulq	%r8
	shrq	$2, %rdx
	jmp	.Lhrdbf_3247
.Lhrdbf_3308:
	movl	%esi, %eax
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	movzbl	%ah, %ecx
	call .Lhrdbf_entry_hrdbf_write_number_scaled
	jmp	.Lhrdbf_3207
.Lhrdbf_3306:
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_ts
	jmp	.Lhrdbf_3207
.Lhrdbf_3301:
	movl	%r8d, %edx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_date
	jmp	.Lhrdbf_3207
.Lhrdbf_3310:
	movq	(%r8), %r8
	jmp	.Lhrdbf_3228
.Lhrdbf_3254:
	xorl	%ecx, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_int32_scaled
	jmp	.Lhrdbf_3207
.Lhrdbf_3312:
	cmpl	$12, %r10d
	je	.Lhrdbf_3314
	testl	%r10d, %r10d
	je	.Lhrdbf_3253
	cmpl	$9, %r10d
	je	.Lhrdbf_3253
	cmpl	$5, %r10d
	jne	.Lhrdbf_3194
	testq	%rsi, %rsi
	jns	.Lhrdbf_3234
	movq	(%r8), %r8
.Lhrdbf_3234:
	movq	%r8, %xmm0
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_int64_double
	jmp	.Lhrdbf_3207
.Lhrdbf_3251:
	xorl	%ecx, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_number_scaled
	jmp	.Lhrdbf_3207
.Lhrdbf_3252:
	imulq	$41576, %rbx, %rdx
	leaq	4(%r9), %rax
	salq	$4, %rax
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	cmpb	$8, 12(%rax)
	movzwl	14(%rax), %edx
	jne	.Lhrdbf_3194
	pxor	%xmm2, %xmm2
	xorl	%eax, %eax
	leaq	0(%rbp,%rdx), %rsi
	cvtsi2sdq	%r8, %xmm2
	movq	%xmm2, %rdi
.Lhrdbf_3227:
	leal	0(,%rax,8), %ecx
	movq	%rdi, %rdx
	shrq	%cl, %rdx
	movb	%dl, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbf_3227
	jmp	.Lhrdbf_3220
.Lhrdbf_3313:
	movl	%esi, %eax
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	movzbl	%ah, %ecx
	call .Lhrdbf_entry_hrdbf_write_int32_scaled
	jmp	.Lhrdbf_3207
.Lhrdbf_3253:
	xorl	%ecx, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_int64_scaled
	jmp	.Lhrdbf_3207
.Lhrdbf_3314:
	movl	%esi, %eax
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	movzbl	%ah, %ecx
	call .Lhrdbf_entry_hrdbf_write_int64_scaled
	jmp	.Lhrdbf_3207
.Lhrdbf_3298:
	movl	$.Lhrdbf_C123, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3242:
	movl	$.Lhrdbf_C125, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3194:
	movl	$.Lhrdbf_C127, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3311:
	movl	$.Lhrdbf_C126, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3303:
	movl	$.Lhrdbf_C129, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3184:
	movl	$.Lhrdbf_C124, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3182:
	movl	$.Lhrdbf_C122, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3297:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3302:
	movl	$.Lhrdbf_C128, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_fieldput, .-hrdbf_app_fieldput
	.section	.rodata
	.align 8
.Lhrdbf_C130:
	.byte 104,98,99,58,32,68,66,70,32,100,101,108,101,116,101,47,114,101,99,97,108,108,32,114,101,113,117,105,114,101,115,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,10,0
	.align 8
.Lhrdbf_C131:
	.byte 104,98,99,58,32,68,66,70,32,100,101,108,101,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_delete
	.type	hrdbf_app_delete, @function
hrdbf_app_delete:
.Lhrdbf_entry_hrdbf_app_delete:
	endbr64
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$41576, %rsi, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.Lhrdbf_3329
	movl	32992(%rax), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_3330
	movq	24(%rax), %rcx
	movl	16(%rax), %edi
	cmpq	%rdi, %rcx
	jbe	.Lhrdbf_3331
.Lhrdbf_3315:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3331:
	movzwl	36(%rax), %edi
	testl	%edi, %edi
	je	.Lhrdbf_3319
	subl	$1, %edi
	leaq	hrdbf_wa_tab+75(%rdx), %rax
	salq	$4, %rdi
	leaq	hrdbf_wa_tab+91(%rdx,%rdi), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3321:
	cmpb	$61, (%rax)
	je	.Lhrdbf_3332
	addq	$16, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_3321
.Lhrdbf_3319:
	imulq	$41576, %rsi, %rsi
	subq	$1, %rcx
	movzwl	hrdbf_wa_tab+34(%rsi), %eax
	leaq	hrdbf_wa_tab(%rsi), %rdi
	imulq	%rax, %rcx
	movzwl	hrdbf_wa_tab+32(%rsi), %eax
	addq	hrdbf_wa_tab+32960(%rsi), %rcx
	movb	$42, (%rcx,%rax)
	movq	24(%rdi), %rsi
	call .Lhrdbf_entry_hrdbf_file_write_record
	testl	%eax, %eax
	je	.Lhrdbf_3315
	movl	$.Lhrdbf_C131, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3332:
	movl	$.Lhrdbf_C123, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3330:
	movl	$.Lhrdbf_C130, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3329:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_delete, .-hrdbf_app_delete
	.section	.rodata
	.align 8
.Lhrdbf_C132:
	.byte 104,98,99,58,32,68,66,70,32,114,101,99,97,108,108,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_recall
	.type	hrdbf_app_recall, @function
hrdbf_app_recall:
.Lhrdbf_entry_hrdbf_app_recall:
	endbr64
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$41576, %rsi, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.Lhrdbf_3347
	movl	32992(%rax), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_3348
	movq	24(%rax), %rcx
	movl	16(%rax), %edi
	cmpq	%rdi, %rcx
	jbe	.Lhrdbf_3349
.Lhrdbf_3333:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3349:
	movzwl	36(%rax), %edi
	testl	%edi, %edi
	je	.Lhrdbf_3337
	subl	$1, %edi
	leaq	hrdbf_wa_tab+75(%rdx), %rax
	salq	$4, %rdi
	leaq	hrdbf_wa_tab+91(%rdx,%rdi), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3339:
	cmpb	$61, (%rax)
	je	.Lhrdbf_3350
	addq	$16, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_3339
.Lhrdbf_3337:
	imulq	$41576, %rsi, %rsi
	subq	$1, %rcx
	movzwl	hrdbf_wa_tab+34(%rsi), %eax
	leaq	hrdbf_wa_tab(%rsi), %rdi
	imulq	%rax, %rcx
	movzwl	hrdbf_wa_tab+32(%rsi), %eax
	addq	hrdbf_wa_tab+32960(%rsi), %rcx
	movb	$32, (%rcx,%rax)
	movq	24(%rdi), %rsi
	call .Lhrdbf_entry_hrdbf_file_write_record
	testl	%eax, %eax
	je	.Lhrdbf_3333
	movl	$.Lhrdbf_C132, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3350:
	movl	$.Lhrdbf_C123, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3348:
	movl	$.Lhrdbf_C130, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3347:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_recall, .-hrdbf_app_recall
	.p2align 4
	.globl	hrdbf_app_commit
	.type	hrdbf_app_commit, @function
hrdbf_app_commit:
.Lhrdbf_entry_hrdbf_app_commit:
	endbr64
	ret
	.size	hrdbf_app_commit, .-hrdbf_app_commit
	.p2align 4
	.globl	hrdbf_app_set_name
	.type	hrdbf_app_set_name, @function
hrdbf_app_set_name:
.Lhrdbf_entry_hrdbf_app_set_name:
	endbr64
	movq	%rsi, %r9
	movl	hrdbf_wa_cur(%rip), %esi
	pushq	%r12
	pushq	%rbp
	imulq	$41576, %rsi, %rsi
	pushq	%rbx
	cmpb	$0, hrdbf_wa_tab+40(%rsi)
	je	.Lhrdbf_3379
	leaq	hrdbf_wa_tab(%rsi), %rax
	movl	32992(%rax), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_3354
	movzwl	36(%rax), %ebx
	movq	%rdi, %r10
	testl	%ebx, %ebx
	je	.Lhrdbf_3356
	movq	%rdx, %r11
	leal	-1(%rbx), %edx
	leaq	hrdbf_wa_tab+75(%rsi), %rax
	movq	%rcx, %r12
	salq	$4, %rdx
	leaq	hrdbf_wa_tab+91(%rsi,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3358:
	cmpb	$61, (%rax)
	je	.Lhrdbf_3380
	addq	$16, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_3358
	addq	$hrdbf_wa_tab+64, %rsi
	xorl	%ebp, %ebp
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3368:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3359:
	cmpb	$0, (%rsi,%rax)
	je	.Lhrdbf_3360
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_3359
.Lhrdbf_3360:
	cmpq	%rax, %r9
	je	.Lhrdbf_3381
.Lhrdbf_3362:
	addl	$1, %ebp
	addq	$16, %rsi
	cmpl	%ebx, %ebp
	jne	.Lhrdbf_3368
.Lhrdbf_3356:
	movq	%r9, %rsi
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3381:
	testq	%r9, %r9
	je	.Lhrdbf_3363
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_3367
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3382:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.Lhrdbf_3363
.Lhrdbf_3367:
	movzbl	(%r10,%rcx), %eax
	leal	-97(%rax), %edi
	leal	-32(%rax), %edx
	cmpb	$26, %dil
	cmovb	%edx, %eax
	movzbl	(%rsi,%rcx), %edx
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %edi
	cmpb	$26, %r8b
	cmovb	%edi, %edx
	cmpb	%al, %dl
	je	.Lhrdbf_3382
	cmpq	%r9, %rcx
	jne	.Lhrdbf_3362
.Lhrdbf_3363:
	popq	%rbx
	leal	1(%rbp), %edi
	movq	%r12, %rdx
	popq	%rbp
	movq	%r11, %rsi
	popq	%r12
	jmp .Lhrdbf_entry_hrdbf_app_fieldput
.Lhrdbf_3380:
	movl	$.Lhrdbf_C123, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3354:
	movl	$.Lhrdbf_C122, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3379:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_set_name, .-hrdbf_app_set_name
	.section	.rodata
.Lhrdbf_C133:
	.byte 104,98,99,58,32,68,66,70,32,97,112,112,101,110,100,32,102,97,105,108,101,100,10,0
	.section	.rodata
	.align 8
.Lhrdbf_C134:
	.byte 104,98,99,58,32,68,66,70,32,97,112,112,101,110,100,32,98,108,97,110,107,32,102,105,108,108,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C135:
	.byte 104,98,99,58,32,68,66,70,32,97,112,112,101,110,100,32,98,108,97,110,107,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_append
	.type	hrdbf_app_append, @function
hrdbf_app_append:
.Lhrdbf_entry_hrdbf_app_append:
	endbr64
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$24, %rsp
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$41576, %rbp, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.Lhrdbf_3409
	leaq	hrdbf_wa_tab(%rdx), %rax
	movl	32992(%rax), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_3385
	movzwl	36(%rax), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_3387
	subl	$1, %ecx
	leaq	hrdbf_wa_tab+75(%rdx), %rax
	salq	$4, %rcx
	leaq	hrdbf_wa_tab+91(%rdx,%rcx), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3389:
	cmpb	$61, (%rax)
	je	.Lhrdbf_3410
	addq	$16, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_3389
.Lhrdbf_3387:
	imulq	$41576, %rbp, %rbx
	cmpb	$0, hrdbf_wa_tab+33008(%rbx)
	leaq	hrdbf_wa_tab(%rbx), %r12
	je	.Lhrdbf_3391
	leaq	12(%rsp), %rsi
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_file_append.part.0
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.Lhrdbf_3391
	movl	12(%rsp), %r13d
	movzwl	34(%r12), %eax
	leaq	hrdbf_wa_tab+64(%rbx), %r9
	leal	-1(%r13), %edi
	imulq	%rax, %rdi
	movzwl	32(%r12), %eax
	addq	%rax, %rdi
	addq	32960(%r12), %rdi
	cmpw	$0, 36(%r12)
	je	.Lhrdbf_3397
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3396:
	movq	%r9, %rsi
	call .Lhrdbf_entry_hrdbf_write_blank
	testl	%eax, %eax
	je	.Lhrdbf_3395
	cmpl	$3, %eax
	jne	.Lhrdbf_3411
.Lhrdbf_3395:
	movzwl	hrdbf_wa_tab+36(%rbx), %eax
	addl	$1, %r8d
	addq	$16, %r9
	cmpl	%r8d, %eax
	ja	.Lhrdbf_3396
.Lhrdbf_3397:
	movq	%r13, %rsi
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_file_write_record
	testl	%eax, %eax
	jne	.Lhrdbf_3412
	imulq	$41576, %rbp, %rbp
	movl	$0, hrdbf_wa_tab+33280(%rbp)
	call .Lhrdbf_entry_hrdbf_app_rebuild_index
	addq	$24, %rsp
	movq	%r13, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3391:
	movl	$.Lhrdbf_C133, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3410:
	movl	$.Lhrdbf_C123, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3411:
	movl	$.Lhrdbf_C134, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3412:
	movl	$.Lhrdbf_C135, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3385:
	movl	$.Lhrdbf_C122, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3409:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_append, .-hrdbf_app_append
	.section	.rodata
	.align 8
.Lhrdbf_C136:
	.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,114,101,110,100,101,114,32,114,101,106,101,99,116,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_render
	.type	hrdbf_app_render, @function
hrdbf_app_render:
.Lhrdbf_entry_hrdbf_app_render:
	endbr64
	subq	$24, %rsp
	movl	$256, %ecx
	movq	$0, 8(%rsp)
	leaq	8(%rsp), %r8
	call .Lhrdbf_entry_hrv_render
	testl	%eax, %eax
	jne	.Lhrdbf_3416
	movq	8(%rsp), %rax
	addq	$24, %rsp
	ret
.Lhrdbf_3416:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_render, .-hrdbf_app_render
	.section	.rodata
	.align 8
.Lhrdbf_C137:
	.byte 104,98,99,58,32,68,66,70,32,100,101,99,105,109,97,108,32,110,117,109,101,114,105,99,32,99,97,110,110,111,116,32,101,110,116,101,114,32,73,54,52,32,111,112,101,114,97,116,105,111,110,10,0
	.align 8
.Lhrdbf_C138:
	.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,99,97,110,110,111,116,32,101,110,116,101,114,32,73,54,52,32,111,112,101,114,97,116,105,111,110,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_integer
	.type	hrdbf_app_integer, @function
hrdbf_app_integer:
.Lhrdbf_entry_hrdbf_app_integer:
	endbr64
	subq	$8, %rsp
	movq	%rdi, %r9
	movq	%rsi, %r10
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_3418
	movzbl	%r9b, %eax
	cmpb	$12, %r9b
	je	.Lhrdbf_3434
	testl	%eax, %eax
	je	.Lhrdbf_3426
	cmpl	$9, %eax
	jne	.Lhrdbf_3422
.Lhrdbf_3426:
	movq	%r10, %rax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3434:
	testl	$65280, %r9d
	je	.Lhrdbf_3426
.Lhrdbf_3421:
	movl	$.Lhrdbf_C137, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3418:
	cmpl	$2, %eax
	je	.Lhrdbf_3421
.Lhrdbf_3422:
	movl	$.Lhrdbf_C138, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_integer, .-hrdbf_app_integer
	.section	.rodata
	.align 8
.Lhrdbf_C139:
	.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,99,111,109,112,97,114,105,115,111,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_equal
	.type	hrdbf_app_equal, @function
hrdbf_app_equal:
.Lhrdbf_entry_hrdbf_app_equal:
	endbr64
	subq	$24, %rsp
	leaq	12(%rsp), %r8
	call .Lhrdbf_entry_hrv_equal
	testl	%eax, %eax
	jne	.Lhrdbf_3438
	movslq	12(%rsp), %rax
	addq	$24, %rsp
	ret
.Lhrdbf_3438:
	movl	$.Lhrdbf_C139, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_equal, .-hrdbf_app_equal
	.section	.rodata
	.align 8
.Lhrdbf_C140:
	.byte 104,98,99,58,32,68,66,70,32,105,110,118,97,108,105,100,32,68,97,116,101,32,99,111,109,112,97,114,105,115,111,110,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_compare
	.type	hrdbf_app_compare, @function
hrdbf_app_compare:
.Lhrdbf_entry_hrdbf_app_compare:
	endbr64
	subq	$40, %rsp
	movq	%rsi, %r9
	cmpb	$11, %dil
	jne	.Lhrdbf_3440
	cmpb	$11, %dl
	je	.Lhrdbf_3447
.Lhrdbf_3440:
	leaq	24(%rsp), %r8
	movq	%r9, %rsi
	call .Lhrdbf_entry_hrv_compare
	testl	%eax, %eax
	jne	.Lhrdbf_3448
	movq	24(%rsp), %rax
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3447:
	movq	%rcx, 8(%rsp)
	movq	%rdx, (%rsp)
	call .Lhrdbf_entry_hrv_validate
	movq	(%rsp), %rdx
	movq	8(%rsp), %rcx
	testl	%eax, %eax
	jne	.Lhrdbf_3442
	movq	%rdx, %rdi
	movq	%rcx, %rsi
	movq	%rcx, (%rsp)
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_3442
	movq	(%rsp), %rcx
	xorl	%eax, %eax
	movq	$-1, %rdx
	cmpq	%rcx, %r9
	seta	%al
	cmovb	%rdx, %rax
	addq	$40, %rsp
	ret
.Lhrdbf_3448:
	movl	$.Lhrdbf_C139, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3442:
	movl	$.Lhrdbf_C140, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_compare, .-hrdbf_app_compare
	.section	.rodata
	.align 8
.Lhrdbf_C141:
	.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,69,109,112,116,121,32,114,101,106,101,99,116,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_empty
	.type	hrdbf_app_empty, @function
hrdbf_app_empty:
.Lhrdbf_entry_hrdbf_app_empty:
	endbr64
	movzbl	%dil, %eax
	leal	-2(%rax), %edx
	andl	$-3, %edx
	jne	.Lhrdbf_3450
	movq	-8(%rsi), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbf_3458
	movabs	$-4294977025, %rcx
	addq	%rsi, %rdx
	jmp	.Lhrdbf_3452
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3469:
	btq	%rax, %rcx
	jc	.Lhrdbf_3462
	addq	$1, %rsi
	cmpq	%rsi, %rdx
	je	.Lhrdbf_3458
.Lhrdbf_3452:
	movzbl	(%rsi), %eax
	cmpb	$32, %al
	jbe	.Lhrdbf_3469
.Lhrdbf_3462:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3450:
	cmpl	$8, %eax
	je	.Lhrdbf_3470
	cmpl	$5, %eax
	je	.Lhrdbf_3471
	cmpl	$7, %eax
	je	.Lhrdbf_3462
	subq	$24, %rsp
	leaq	12(%rsp), %rdx
	call .Lhrdbf_entry_hrv_empty
	testl	%eax, %eax
	jne	.Lhrdbf_3472
	movslq	12(%rsp), %rax
	addq	$24, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3458:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3470:
	movl	$1, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_3466
	xorl	%eax, %eax
	cmpq	$0, -8(%rsi)
	sete	%al
	ret
.Lhrdbf_3466:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3471:
	testq	%rdi, %rdi
	js	.Lhrdbf_3473
.Lhrdbf_3456:
	movq	%rsi, %xmm0
	xorl	%eax, %eax
	movl	$0, %edx
	ucomisd	.Lhrdbf_C9(%rip), %xmm0
	setnp	%al
	cmovne	%rdx, %rax
	ret
.Lhrdbf_3473:
	movq	(%rsi), %rsi
	jmp	.Lhrdbf_3456
.Lhrdbf_3472:
	movl	$.Lhrdbf_C141, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_empty, .-hrdbf_app_empty
	.section	.rodata
	.align 8
.Lhrdbf_C142:
	.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,100,105,118,105,115,105,111,110,32,98,121,32,122,101,114,111,10,0
	.align 8
.Lhrdbf_C143:
	.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,111,110,32,97,32,78,73,76,32,111,114,32,110,111,110,45,110,117,109,101,114,105,99,32,111,112,101,114,97,110,100,10,0
	.section	.rodata
.Lhrdbf_C144:
	.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,114,101,106,101,99,116,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_arith
	.type	hrdbf_app_arith, @function
hrdbf_app_arith:
.Lhrdbf_entry_hrdbf_app_arith:
	endbr64
	subq	$24, %rsp
	movq	%rsp, %r9
	call .Lhrdbf_entry_hrv_arith
	cmpl	$5, %eax
	je	.Lhrdbf_3479
	cmpl	$1, %eax
	je	.Lhrdbf_3480
	testl	%eax, %eax
	jne	.Lhrdbf_3481
	movq	(%rsp), %rax
	movq	8(%rsp), %rdx
	addq	$24, %rsp
	ret
.Lhrdbf_3479:
	movl	$.Lhrdbf_C142, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3481:
	movl	$.Lhrdbf_C144, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3480:
	movl	$.Lhrdbf_C143, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_arith, .-hrdbf_app_arith
	.section	.rodata
	.align 8
.Lhrdbf_C145:
	.byte 104,98,99,58,32,68,66,70,45,97,99,116,105,118,101,32,100,121,110,97,109,105,99,32,115,99,97,108,97,114,32,99,111,110,115,117,109,101,114,32,105,115,32,111,117,116,115,105,100,101,32,116,104,101,32,97,100,109,105,116,116,101,100,32,115,117,98,115,101,116,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_unsupported
	.type	hrdbf_app_unsupported, @function
hrdbf_app_unsupported:
.Lhrdbf_entry_hrdbf_app_unsupported:
	endbr64
	movl	$.Lhrdbf_C145, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_unsupported, .-hrdbf_app_unsupported
	.p2align 4
	.globl	hrdbf_app_fieldpos
	.type	hrdbf_app_fieldpos, @function
hrdbf_app_fieldpos:
.Lhrdbf_entry_hrdbf_app_fieldpos:
	endbr64
	movq	%rdi, %r11
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$41576, %rdi, %rdi
	cmpb	$0, hrdbf_wa_tab+40(%rdi)
	je	.Lhrdbf_3497
	pushq	%rbp
	movzwl	hrdbf_wa_tab+36(%rdi), %ebp
	pushq	%rbx
	testl	%ebp, %ebp
	je	.Lhrdbf_3498
	movq	%rsi, %rbx
	addq	$hrdbf_wa_tab+64, %rdi
	xorl	%r10d, %r10d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3496:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3485:
	cmpb	$0, (%rdi,%rax)
	je	.Lhrdbf_3505
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_3485
	cmpq	$11, %rbx
	je	.Lhrdbf_3489
.Lhrdbf_3488:
	addl	$1, %r10d
	addq	$16, %rdi
	cmpl	%r10d, %ebp
	jne	.Lhrdbf_3496
.Lhrdbf_3498:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3505:
	cmpq	%rax, %rbx
	jne	.Lhrdbf_3488
	testq	%rbx, %rbx
	je	.Lhrdbf_3495
.Lhrdbf_3489:
	xorl	%esi, %esi
	jmp	.Lhrdbf_3490
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3494:
	addq	$1, %rsi
	cmpq	%rsi, %rax
	jbe	.Lhrdbf_3491
.Lhrdbf_3490:
	movzbl	(%rdi,%rsi), %edx
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r8b
	cmovb	%ecx, %edx
	movzbl	(%r11,%rsi), %ecx
	leal	-97(%rcx), %r9d
	leal	-32(%rcx), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %ecx
	cmpb	%dl, %cl
	je	.Lhrdbf_3494
.Lhrdbf_3491:
	cmpq	%rsi, %rax
	jne	.Lhrdbf_3488
.Lhrdbf_3495:
	leal	1(%r10), %eax
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_3497:
	movq	$-1, %rax
	ret
	.size	hrdbf_app_fieldpos, .-hrdbf_app_fieldpos
	.section	.rodata
	.align 8
.Lhrdbf_C146:
	.string	"unsupported table version or header flags"
	.section	.rodata
.Lhrdbf_C147:
	.string	"unsupported field type"
	.section	.rodata
	.align 8
.Lhrdbf_C148:
	.string	"size or field-count limit exceeded"
	.section	.rodata
.Lhrdbf_C149:
	.string	"record content invalid"
.Lhrdbf_C150:
	.string	"I/O error"
.Lhrdbf_C151:
	.string	"out of memory"
	.section	.rodata
	.align 32
	.type	hrdbf_local_CSWTCH.831, @object
	.size	hrdbf_local_CSWTCH.831, 56
hrdbf_local_CSWTCH.831:
.Lhrdbf_entry_hrdbf_local_CSWTCH.831:
	.quad	.Lhrdbf_C146
	.quad	.Lhrdbf_C147
	.quad	.Lhrdbf_C148
	.quad	.Lhrdbf_C149
	.quad	.Lhrdbf_C86
	.quad	.Lhrdbf_C150
	.quad	.Lhrdbf_C151
	.align 32
	.type	hrdbf_local_CSWTCH.789, @object
	.size	hrdbf_local_CSWTCH.789, 84
hrdbf_local_CSWTCH.789:
.Lhrdbf_entry_hrdbf_local_CSWTCH.789:
	.long	0
	.long	32
	.long	0
	.long	32
	.long	32
	.long	32
	.long	32
	.long	32
	.long	32
	.long	0
	.long	32
	.long	32
	.long	32
	.long	32
	.long	32
	.long	32
	.long	32
	.long	32
	.long	32
	.long	32
	.long	0
	.align 32
	.type	hrdbf_local_CSWTCH.786, @object
	.size	hrdbf_local_CSWTCH.786, 40
hrdbf_local_CSWTCH.786:
.Lhrdbf_entry_hrdbf_local_CSWTCH.786:
	.long	28
	.long	31
	.long	30
	.long	31
	.long	30
	.long	31
	.long	31
	.long	30
	.long	31
	.long	30
	.section	.rodata
.Lhrdbf_C152:
	.string	"ok"
	.section	.rodata
	.align 8
.Lhrdbf_C153:
	.string	"DBF value type outside admitted operation"
	.align 8
.Lhrdbf_C154:
	.string	"DBF decimal numeric cannot enter I64 operation"
	.align 8
.Lhrdbf_C155:
	.string	"DBF value output buffer too short"
	.align 8
.Lhrdbf_C156:
	.string	"DBF value tag or metadata invalid"
	.align 8
.Lhrdbf_C157:
	.string	"DBF arithmetic division by zero"
	.section	.rodata
	.align 32
	.type	hrdbf_local_CSWTCH.777, @object
	.size	hrdbf_local_CSWTCH.777, 48
hrdbf_local_CSWTCH.777:
.Lhrdbf_entry_hrdbf_local_CSWTCH.777:
	.quad	.Lhrdbf_C152
	.quad	.Lhrdbf_C153
	.quad	.Lhrdbf_C154
	.quad	.Lhrdbf_C155
	.quad	.Lhrdbf_C156
	.quad	.Lhrdbf_C157
	.align 16
	.type	hrdbf_local_CSWTCH.750, @object
	.size	hrdbf_local_CSWTCH.750, 18
hrdbf_local_CSWTCH.750:
.Lhrdbf_entry_hrdbf_local_CSWTCH.750:
	.byte	78
	.byte	85
	.byte	67
	.byte	76
	.byte	67
	.byte	78
	.byte	65
	.byte	66
	.byte	65
	.byte	78
	.byte	63
	.byte	68
	.byte	78
	.byte	63
	.byte	63
	.byte	63
	.byte	63
	.byte	84
	.align 32
	.type	hrdbf_local_days.0, @object
	.size	hrdbf_local_days.0, 48
hrdbf_local_days.0:
.Lhrdbf_entry_hrdbf_local_days.0:
	.long	31
	.long	28
	.long	31
	.long	30
	.long	31
	.long	30
	.long	31
	.long	31
	.long	30
	.long	31
	.long	30
	.long	31
	.align 8
	.type	hrdbf_local_days.1, @object
	.size	hrdbf_local_days.1, 12
hrdbf_local_days.1:
.Lhrdbf_entry_hrdbf_local_days.1:
	.byte 31,28,31,30,31,30,31,31,30,31,30,31
	.align 32
	.type	hrdbf_app_pre_field, @object
	.size	hrdbf_app_pre_field, 44
hrdbf_app_pre_field:
.Lhrdbf_entry_hrdbf_app_pre_field:
	.string	"hbc: DBF field not found in the open area: "
	.type	hrdbf_app_vt_t, @object
	.size	hrdbf_app_vt_t, 1
hrdbf_app_vt_t:
.Lhrdbf_entry_hrdbf_app_vt_t:
	.byte	84
	.type	hrdbf_app_vt_n, @object
	.size	hrdbf_app_vt_n, 1
hrdbf_app_vt_n:
.Lhrdbf_entry_hrdbf_app_vt_n:
	.byte	78

.bss
.balign 4
hrdbf_app_set_del:
.Lhrdbf_entry_hrdbf_app_set_del:
.zero 4
.text

.bss
.balign 4
hrdbf_app_stage_set:
.Lhrdbf_entry_hrdbf_app_stage_set:
.zero 4
.text

.bss
.balign 8
hrdbf_app_stage_len:
.Lhrdbf_entry_hrdbf_app_stage_len:
.zero 8
.text

.bss
.balign 32
hrdbf_app_stage:
.Lhrdbf_entry_hrdbf_app_stage:
.zero 64
.text

.bss
.balign 4
hrdbf_wa_cur:
.Lhrdbf_entry_hrdbf_wa_cur:
.zero 4
.text

.bss
.balign 32
hrdbf_wa_tab:
.Lhrdbf_entry_hrdbf_wa_tab:
.zero 332608
.text

.bss
.balign 32
hrdbf_open_tmp:
.Lhrdbf_entry_hrdbf_open_tmp:
.zero 32960
.text
	.section	.rodata
	.align 8
.Lhrdbf_C0:
	.long	0
	.long	1076101120
	.align 8
.Lhrdbf_C9:
	.long	0
	.long	0
	.align 8
.Lhrdbf_C10:
	.long	-798530048
	.long	1138748221
	.align 8
.Lhrdbf_C11:
	.long	-798530048
	.long	-1008735427
	.align 8
.Lhrdbf_C12:
	.long	0
	.long	1071644672
	.align 8
.Lhrdbf_C69:
	.long	0
	.long	1138753536
	.align 8
.Lhrdbf_C70:
	.long	0
	.long	-1008730112
	.align 8
.Lhrdbf_C71:
	.long	0
	.long	-1075838976
	.align 8
.Lhrdbf_C72:
	.long	-4194304
	.long	1105199103
	.align 8
.Lhrdbf_C73:
	.long	0
	.long	-1042284544
	.section	.note.GNU-stack,"",@progbits
	.section	.note.gnu.property,"a"
	.align 8
	.long	1f - 0f
	.long	4f - 1f
	.long	5
0:
	.string	"GNU"
1:
	.align 8
	.long	0xc0000002
	.long	3f - 2f
2:
	.long	0x3
3:
	.align 8
4:
