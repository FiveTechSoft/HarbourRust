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
	.type	hrdbf_app_order_sync, @function
hrdbf_app_order_sync:
.Lhrdbf_entry_hrdbf_app_order_sync:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rdx
	addq	$hrdbf_wa_tab, %rdx
	movq	33264(%rdx), %rcx
	movl	33216(%rdx), %esi
	cmpq	%rsi, %rcx
	jnb	.Lhrdbf_210
	movq	33208(%rdx), %rdx
	movl	(%rdx,%rcx,8), %edx
.Lhrdbf_211:
	imulq	$41568, %rax, %rax
	movq	%rdx, hrdbf_wa_tab+24(%rax)
	addq	$hrdbf_wa_tab, %rax
	cmpq	%rsi, %rcx
	setnb	39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_210:
	movl	16(%rdx), %edx
	addq	$1, %rdx
	jmp	.Lhrdbf_211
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
	js	.Lhrdbf_231
	jne	.Lhrdbf_214
	movb	$48, (%rsp)
	movl	$1, %ecx
	subq	$1, %r9
	je	.Lhrdbf_216
.Lhrdbf_215:
	leaq	(%r8,%rsi), %rax
	leaq	(%rax,%r9), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_220:
	movb	$48, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_220
	addq	%rsi, %r9
.Lhrdbf_216:
	movq	%rsp, %rdi
	leaq	-1(%rsp,%rcx), %rax
	leaq	(%r8,%r9), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_221:
	movzbl	(%rax), %esi
	addq	$1, %rdx
	movb	%sil, -1(%rdx)
	movq	%rax, %rsi
	subq	$1, %rax
	cmpq	%rsi, %rdi
	jne	.Lhrdbf_221
	addq	$32, %rsp
	leaq	(%rcx,%r9), %rax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_231:
	negq	%rsi
.Lhrdbf_214:
	movabs	$-3689348814741910323, %rbx
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_217:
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
	ja	.Lhrdbf_217
	testq	%r11, %r11
	jns	.Lhrdbf_223
	movb	$45, (%r8)
	addq	$2, %r10
	movl	$1, %esi
.Lhrdbf_218:
	subq	%r10, %r9
	jne	.Lhrdbf_215
	movq	%rsi, %r9
	jmp	.Lhrdbf_216
.Lhrdbf_223:
	movq	%rcx, %r10
	xorl	%esi, %esi
	jmp	.Lhrdbf_218
	.size	hrdbf_app_pad_ll, .-hrdbf_app_pad_ll
	.p2align 4
	.type	hrdbf_app_cursor_replant, @function
hrdbf_app_cursor_replant:
.Lhrdbf_entry_hrdbf_app_cursor_replant:
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$41568, %r8, %rax
	movl	hrdbf_wa_tab+33216(%rax), %ecx
	addq	$hrdbf_wa_tab, %rax
	testl	%ecx, %ecx
	je	.Lhrdbf_236
	movq	33208(%rax), %rsi
	xorl	%eax, %eax
	jmp	.Lhrdbf_235
	.p2align 4,,10
	.p2align 3
.Lhrdbf_238:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbf_234
.Lhrdbf_235:
	movl	(%rsi,%rax,8), %edx
	cmpq	%rdi, %rdx
	jne	.Lhrdbf_238
.Lhrdbf_234:
	imulq	$41568, %r8, %r8
	movq	%rax, hrdbf_wa_tab+33264(%r8)
	ret
.Lhrdbf_236:
	xorl	%eax, %eax
	jmp	.Lhrdbf_234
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
	ja	.Lhrdbf_240
	addq	$3, %rsi
.Lhrdbf_241:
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
.Lhrdbf_240:
	subq	$9, %rsi
	cmpq	$3, %rsi
	adcq	$0, %rdi
	jmp	.Lhrdbf_241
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
	ja	.Lhrdbf_247
	movl	%esi, %ebx
	testl	%esi, %esi
	je	.Lhrdbf_247
	testl	$1023, %esi
	jne	.Lhrdbf_247
	movq	8(%rax), %rax
	movq	%rdi, %rbp
	movl	%esi, %edi
	subq	$1024, %rax
	cmpq	%rax, %rdi
	ja	.Lhrdbf_247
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
	jne	.Lhrdbf_247
	orl	%edx, %ecx
	leaq	(%r12,%rdi), %r14
	movb	%cl, (%rax)
	movzwl	(%r14), %r13d
	movzwl	32(%rbp), %eax
	cmpw	%r13w, %ax
	jb	.Lhrdbf_247
	testw	%r13w, %r13w
	jne	.Lhrdbf_280
	testl	%esi, %esi
	je	.Lhrdbf_280
	.p2align 4,,10
	.p2align 3
.Lhrdbf_247:
	movl	$1, %eax
.Lhrdbf_243:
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
.Lhrdbf_280:
	leal	4(%rax,%rax), %eax
	xorl	%r11d, %r11d
	leaq	4(%r14), %r15
	movl	%eax, (%rsp)
.Lhrdbf_252:
	movzwl	%r11w, %eax
	movzwl	2(%r14,%rax,2), %r8d
	movq	%r8, %rax
	cmpl	(%rsp), %r8d
	jl	.Lhrdbf_247
	movzwl	34(%rbp), %edx
	addq	%rdx, %rax
	movq	%rdx, %rdi
	cmpq	$1024, %rax
	ja	.Lhrdbf_247
	testw	%r11w, %r11w
	je	.Lhrdbf_249
	leal	-1(%r11), %edx
	leaq	2(%r14), %rax
	movzwl	%dx, %edx
	leal	(%r8,%rdi), %r10d
	leaq	(%r15,%rdx,2), %r9
	.p2align 4,,10
	.p2align 3
.Lhrdbf_251:
	movzwl	(%rax), %edx
	leal	(%rdx,%rdi), %ecx
	cmpl	%ecx, %r8d
	jge	.Lhrdbf_250
	cmpl	%r10d, %edx
	jl	.Lhrdbf_247
.Lhrdbf_250:
	addq	$2, %rax
	cmpq	%r9, %rax
	jne	.Lhrdbf_251
.Lhrdbf_249:
	addl	$1, %r11d
	cmpw	%r13w, %r11w
	jbe	.Lhrdbf_252
	movzwl	2(%r14), %eax
	movl	(%r14,%rax), %r15d
	testl	%r15d, %r15d
	jne	.Lhrdbf_253
	movl	40(%rbp), %eax
	testl	%eax, %eax
	js	.Lhrdbf_301
	cmpl	%esi, %eax
	jne	.Lhrdbf_247
.Lhrdbf_253:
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
.Lhrdbf_276:
	movzwl	2(%r13), %ecx
	movl	(%r14,%rcx), %esi
	movq	%rcx, %r9
	testl	%esi, %esi
	setne	%al
	cmpb	19(%rsp), %al
	jne	.Lhrdbf_247
	testl	%r15d, %r15d
	jne	.Lhrdbf_255
.Lhrdbf_258:
	cmpq	%r13, (%rsp)
	je	.Lhrdbf_256
	movl	4(%r14,%rcx), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_265
	movq	8(%rbp), %rax
	movl	16(%rax), %eax
	cmpl	%r8d, %eax
	jb	.Lhrdbf_265
	cmpl	36(%rbp), %eax
	jbe	.Lhrdbf_265
	leal	-1(%r8), %edi
	movl	$1, %edx
	movl	%edi, %eax
	movl	%edi, %ecx
	shrl	$3, %eax
	addq	24(%rbp), %rax
	andl	$7, %ecx
	movzbl	(%rax), %esi
	sall	%cl, %edx
	testb	%dl, %sil
	jne	.Lhrdbf_265
	orl	%edx, %esi
	movzwl	%r9w, %r9d
	movb	%sil, (%rax)
	movq	0(%rbp), %rsi
	leal	8(%rbx,%r9), %ecx
	movq	8(%rbp), %rax
	movzwl	30(%rsi), %edx
	movzwl	32(%rax), %r9d
	salq	$4, %rdx
	movzwl	78(%rdx,%rax), %edx
	addq	%r9, %rdx
	movzwl	34(%rax), %r9d
	imulq	%r9, %rdi
	movl	%ecx, %r9d
	addq	%rdi, %rdx
	addq	(%rax), %rdx
	movl	44(%rbp), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_302
	movzwl	28(%rsi), %r10d
	testq	%r10, %r10
	je	.Lhrdbf_270
	xorl	%eax, %eax
	leaq	(%r12,%r9), %rdi
	jmp	.Lhrdbf_271
.Lhrdbf_304:
	addq	$1, %rax
	cmpq	%rax, %r10
	je	.Lhrdbf_303
.Lhrdbf_271:
	movzbl	(%rdx,%rax), %r11d
	cmpb	%r11b, (%rdi,%rax)
	je	.Lhrdbf_304
.Lhrdbf_265:
	movl	$4, %eax
	jmp	.Lhrdbf_243
.Lhrdbf_255:
	movl	20(%rsp), %edx
	movq	%rbp, %rdi
	movl	%ecx, 32(%rsp)
	movq	%rcx, 24(%rsp)
	call .Lhrdbf_entry_hrdbf_local_nxvisit
	movq	24(%rsp), %rcx
	movl	32(%rsp), %r9d
	testl	%eax, %eax
	je	.Lhrdbf_258
	jmp	.Lhrdbf_243
	.p2align 4,,10
	.p2align 3
.Lhrdbf_301:
	movl	%esi, 40(%rbp)
	jmp	.Lhrdbf_253
.Lhrdbf_303:
	movl	36(%rbp), %edx
	movq	16(%rsi), %r9
	testl	%edx, %edx
	jne	.Lhrdbf_305
.Lhrdbf_269:
	movq	16(%rsi), %rax
	movl	%edx, %edi
	addl	$1, %edx
	addq	$2, %r13
	leaq	(%rax,%rdi,8), %rax
	movl	%r8d, (%rax)
	movl	%ecx, 4(%rax)
	movl	%edx, 36(%rbp)
	cmpq	%r13, 8(%rsp)
	jne	.Lhrdbf_276
.Lhrdbf_256:
	xorl	%eax, %eax
	jmp	.Lhrdbf_243
.Lhrdbf_302:
	movl	(%rdx), %edi
	movl	4(%rdx), %esi
	movl	%edi, %eax
	orl	%esi, %eax
	je	.Lhrdbf_306
	leaq	48(%rsp), %rdx
	movq	%r9, 40(%rsp)
	movl	%r8d, 36(%rsp)
	movl	%ecx, 32(%rsp)
	movq	%rdx, 24(%rsp)
	call .Lhrdbf_entry_hrntx_ts_key.part.0
	movq	40(%rsp), %r9
	movl	36(%rsp), %r8d
	movl	32(%rsp), %ecx
	movq	24(%rsp), %rdx
.Lhrdbf_264:
	xorl	%eax, %eax
	leaq	(%r12,%r9), %rdi
.Lhrdbf_266:
	movzbl	(%rdx,%rax), %esi
	cmpb	%sil, (%rdi,%rax)
	jne	.Lhrdbf_265
	addq	$1, %rax
	cmpq	$17, %rax
	jne	.Lhrdbf_266
	movq	0(%rbp), %rsi
	movl	36(%rbp), %edx
	movq	16(%rsi), %rax
	testl	%edx, %edx
	je	.Lhrdbf_269
	leal	-1(%rdx), %r9d
	leaq	(%rax,%r9,8), %r9
	movzwl	28(%rsi), %eax
	movl	(%r9), %r10d
	movl	4(%r9), %r11d
	testq	%rax, %rax
	je	.Lhrdbf_273
.Lhrdbf_277:
	movq	%rax, 24(%rsp)
	xorl	%r9d, %r9d
	addq	%r12, %r11
	jmp	.Lhrdbf_275
.Lhrdbf_274:
	addq	$1, %r9
	cmpq	24(%rsp), %r9
	jnb	.Lhrdbf_273
.Lhrdbf_275:
	movzbl	(%rdi,%r9), %eax
	cmpb	%al, (%r11,%r9)
	je	.Lhrdbf_274
	jb	.Lhrdbf_269
	jmp	.Lhrdbf_247
.Lhrdbf_306:
	leaq	48(%rsp), %rdx
	leaq	65(%rsp), %rsi
	movq	%rdx, %rax
.Lhrdbf_263:
	movb	$48, (%rax)
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.Lhrdbf_263
	jmp	.Lhrdbf_264
.Lhrdbf_270:
	movl	36(%rbp), %edx
	movq	16(%rsi), %rax
	testl	%edx, %edx
	je	.Lhrdbf_269
	leal	-1(%rdx), %edi
	movl	(%rax,%rdi,8), %r10d
.Lhrdbf_273:
	cmpl	%r10d, %r8d
	ja	.Lhrdbf_269
	jmp	.Lhrdbf_247
.Lhrdbf_305:
	leal	-1(%rdx), %r10d
	leaq	(%r9,%r10,8), %r9
	movl	(%r9), %r10d
	movl	4(%r9), %r11d
	jmp	.Lhrdbf_277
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
	subq	$72, %rsp
	movq	$0, (%rdi)
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	cmpq	$67106816, %rcx
	ja	.Lhrdbf_307
	movq	%rsi, %rax
	testq	%rsi, %rsi
	je	.Lhrdbf_307
	testl	$1023, %edx
	jne	.Lhrdbf_307
	testq	%rbp, %rbp
	je	.Lhrdbf_307
	cmpb	$0, 40(%rbp)
	je	.Lhrdbf_307
	cmpw	$6, (%rsi)
	movl	$2, %r10d
	jne	.Lhrdbf_307
	cmpw	$0, 16(%rsi)
	jne	.Lhrdbf_307
	movq	%rdi, %rbx
	movq	$-260, %rcx
	jmp	.Lhrdbf_310
	.p2align 4,,10
	.p2align 3
.Lhrdbf_309:
	addq	$1, %rcx
	cmpq	$486, %rcx
	je	.Lhrdbf_376
.Lhrdbf_310:
	cmpq	$11, %rcx
	jbe	.Lhrdbf_309
	cmpb	$0, 538(%rax,%rcx)
	je	.Lhrdbf_309
.Lhrdbf_349:
	movl	$2, %r10d
.Lhrdbf_307:
	addq	$72, %rsp
	movl	%r10d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_376:
	movzwl	14(%rax), %r15d
	movl	$1, %r10d
	leal	-1(%r15), %ecx
	cmpw	$254, %cx
	ja	.Lhrdbf_307
	leal	8(%r15), %edi
	movw	%di, 2(%rsp)
	cmpw	%di, 12(%rax)
	jne	.Lhrdbf_307
	movzwl	18(%rax), %esi
	leal	-1(%rsi), %ecx
	movw	%si, 4(%rsp)
	cmpw	$509, %cx
	ja	.Lhrdbf_307
	movl	%esi, %ecx
	shrw $1, %cx
	cmpw	20(%rax), %cx
	jne	.Lhrdbf_307
	leal	1(%rsi), %ecx
	movzwl	%di, %edi
	xorl	%r12d, %r12d
	movzwl	%cx, %esi
	addq	%rcx, %rcx
	imulq	%rdi, %rsi
	andl	$131070, %ecx
	leaq	2(%rsi,%rcx), %rcx
	cmpq	$1024, %rcx
	jbe	.Lhrdbf_311
	jmp	.Lhrdbf_307
	.p2align 4,,10
	.p2align 3
.Lhrdbf_312:
	addq	$1, %r12
	cmpq	$256, %r12
	je	.Lhrdbf_349
.Lhrdbf_311:
	cmpb	$0, 22(%rax,%r12)
	jne	.Lhrdbf_312
	testq	%r12, %r12
	je	.Lhrdbf_349
	movzwl	36(%rbp), %esi
	movw	%si, 6(%rsp)
	testq	%rsi, %rsi
	je	.Lhrdbf_349
	movq	%rdx, 8(%rsp)
	movq	%rbp, %r13
	xorl	%r14d, %r14d
	movq	%rsi, %rdx
.Lhrdbf_313:
	xorl	%esi, %esi
	jmp	.Lhrdbf_322
	.p2align 4,,10
	.p2align 3
.Lhrdbf_377:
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
	jne	.Lhrdbf_315
	addq	$1, %rsi
	cmpq	%r12, %rsi
	jnb	.Lhrdbf_314
	cmpq	$10, %rsi
	ja	.Lhrdbf_314
.Lhrdbf_322:
	movzbl	64(%r13,%rsi), %ecx
	testb	%cl, %cl
	jne	.Lhrdbf_377
.Lhrdbf_315:
	cmpq	%r12, %rsi
	je	.Lhrdbf_330
.Lhrdbf_319:
	addq	$1, %r14
	addq	$16, %r13
	cmpq	%rdx, %r14
	jne	.Lhrdbf_313
	jmp	.Lhrdbf_349
.Lhrdbf_314:
	cmpq	%r12, %rsi
	jne	.Lhrdbf_319
	cmpq	$11, %rsi
	je	.Lhrdbf_320
.Lhrdbf_330:
	movq	%r14, %rcx
	salq	$4, %rcx
	addq	%rbp, %rcx
	cmpb	$0, 64(%rsi,%rcx)
	jne	.Lhrdbf_319
.Lhrdbf_320:
	movq	8(%rsp), %rdx
	movl	%r14d, %esi
	cmpw	%r14w, 6(%rsp)
	je	.Lhrdbf_349
	movq	%r14, %rcx
	salq	$4, %rcx
	addq	%rbp, %rcx
	movzbl	75(%rcx), %edi
	cmpb	$64, %dil
	je	.Lhrdbf_354
	cmpb	$84, %dil
	je	.Lhrdbf_354
	cmpb	$67, %dil
	jne	.Lhrdbf_349
	movzbl	76(%rcx), %ecx
	cmpw	%r15w, %cx
	jne	.Lhrdbf_349
	xorl	%ecx, %ecx
.Lhrdbf_325:
	movl	%ecx, 60(%rsp)
	movl	16(%rbp), %ecx
	cmpq	%r9, %rcx
	ja	.Lhrdbf_353
	testq	%r8, %r8
	jne	.Lhrdbf_355
	testl	%ecx, %ecx
	jne	.Lhrdbf_353
.Lhrdbf_355:
	movq	%rdx, %rdi
	addq	$7, %rcx
	shrq	$10, %rdi
	shrq	$3, %rcx
	addq	$7, %rdi
	shrq	$3, %rdi
	cmpq	$0, 128(%rsp)
	je	.Lhrdbf_353
	addq	%rdi, %rcx
	cmpq	136(%rsp), %rcx
	ja	.Lhrdbf_353
	movq	128(%rsp), %r9
	addq	%r9, %rcx
.Lhrdbf_327:
	movb	$0, (%r9)
	addq	$1, %r9
	cmpq	%rcx, %r9
	jne	.Lhrdbf_327
	movw	%si, 30(%rbx)
	movq	128(%rsp), %rsi
	movq	%rdx, 8(%rbx)
	xorl	%edx, %edx
	addq	%rsi, %rdi
	movq	%rsi, 32(%rsp)
	movzwl	4(%rsp), %esi
	movq	%rax, (%rbx)
	movw	%si, 48(%rsp)
	movzwl	2(%rsp), %esi
	movq	%r8, 16(%rbx)
	movw	%si, 50(%rsp)
	movl	$4294967295, %esi
	movw	%r15w, 28(%rbx)
	salq	$32, %rsi
	movq	%rsi, 52(%rsp)
	movl	4(%rax), %esi
	movq	%rdi, 40(%rsp)
	leaq	16(%rsp), %rdi
	movq	%rbx, 16(%rsp)
	movq	%rbp, 24(%rsp)
	call .Lhrdbf_entry_hrdbf_local_nxvisit
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_328
	movl	52(%rsp), %eax
	cmpl	16(%rbp), %eax
	je	.Lhrdbf_329
	movl	$4, %r10d
.Lhrdbf_328:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	jmp	.Lhrdbf_307
.Lhrdbf_354:
	cmpw	$17, %r15w
	jne	.Lhrdbf_349
	movl	$1, %ecx
	jmp	.Lhrdbf_325
.Lhrdbf_353:
	movl	$3, %r10d
	jmp	.Lhrdbf_307
.Lhrdbf_329:
	movl	%eax, 24(%rbx)
	jmp	.Lhrdbf_307
	.size	hrntx_open, .-hrntx_open
	.p2align 4
	.type	hrntx_file_flush.part.0, @function
hrntx_file_flush.part.0:
.Lhrdbf_entry_hrntx_file_flush.part.0:
	pushq	%rbx
	movq	%rdi, %r9
	xorl	%r10d, %r10d
	movl	$257, %ebx
	movq	$-100, %rdi
	movl	$524290, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_379:
	movq	%rbx, %rax
	syscall
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.Lhrdbf_379
	testq	%rax, %rax
	js	.Lhrdbf_397
	movq	48(%r9), %rdx
	xorl	%r10d, %r10d
	xorl	%esi, %esi
	movl	$77, %eax
	movq	%r8, %rdi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_382
	movq	48(%r9), %rdx
	movl	$18, %ebx
	testq	%rdx, %rdx
	je	.Lhrdbf_384
	.p2align 4,,10
	.p2align 3
.Lhrdbf_383:
	movq	32(%r9), %rsi
	subq	%r10, %rdx
	movq	%rbx, %rax
	movq	%r8, %rdi
	addq	%r10, %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_385
	testq	%rax, %rax
	jle	.Lhrdbf_398
	addq	%rax, %r10
.Lhrdbf_385:
	movq	48(%r9), %rdx
	cmpq	%r10, %rdx
	ja	.Lhrdbf_383
.Lhrdbf_384:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_397
	xorl	%eax, %eax
	movl	$0, 64(%r9)
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_382:
	movl	$3, %eax
	movq	%rsi, %rdx
	syscall
.Lhrdbf_397:
	movl	$7, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_398:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rdx, %rsi
	syscall
	movl	$7, %eax
	popq	%rbx
	ret
	.size	hrntx_file_flush.part.0, .-hrntx_file_flush.part.0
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
	ja	.Lhrdbf_399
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
	jbe	.Lhrdbf_399
	testq	%r13, %r13
	je	.Lhrdbf_399
	xorl	%edx, %edx
	xorl	%eax, %eax
	cmpq	$0, 32968(%rbx)
	je	.Lhrdbf_404
	.p2align 4,,10
	.p2align 3
.Lhrdbf_401:
	movq	32960(%rbx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, 0(%r13,%rax)
	leal	1(%rdx), %eax
	movq	%rax, %rdx
	cmpq	32968(%rbx), %rax
	jb	.Lhrdbf_401
.Lhrdbf_404:
	leaq	0(%r13,%rbp), %r8
	xorl	%eax, %eax
	cmpw	$0, 34(%rbx)
	movq	%r8, %rdx
	je	.Lhrdbf_403
	.p2align 4,,10
	.p2align 3
.Lhrdbf_402:
	movb	$32, (%r8,%rax)
	movzwl	34(%rbx), %ecx
	addq	$1, %rax
	movq	%rcx, %rdx
	cmpl	%eax, %ecx
	ja	.Lhrdbf_402
	addq	%r8, %rdx
.Lhrdbf_403:
	movb	$26, (%rdx)
	xorl	%edx, %edx
	movq	%rsp, %rsi
	movl	$228, %eax
	movq	%rdx, %rdi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_405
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
	jbe	.Lhrdbf_439
	subq	$9, %rsi
	cmpq	$3, %rsi
	adcq	$0, %r9
.Lhrdbf_407:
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
.Lhrdbf_410:
	movq	33000(%rbx), %rdi
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_410
	testq	%rax, %rax
	jle	.Lhrdbf_405
	cmpq	%rdx, %rax
	ja	.Lhrdbf_405
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_410
	leaq	28(%r13), %rsi
	movl	$18, %r9d
	movl	$1, %edx
.Lhrdbf_411:
	movq	33000(%rbx), %rdi
	movl	$28, %r10d
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_411
	cmpq	$1, %rax
	jne	.Lhrdbf_405
	movl	$18, %r9d
	movq	%r8, %rsi
	movq	%rbp, %r10
	movq	%r12, %rdx
.Lhrdbf_412:
	movq	33000(%rbx), %rdi
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_412
	testq	%rax, %rax
	jle	.Lhrdbf_405
	cmpq	%rdx, %rax
	ja	.Lhrdbf_405
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_412
	movq	32960(%rbx), %rdi
	movq	32968(%rbx), %rsi
	movl	$11, %eax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_405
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
.Lhrdbf_399:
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
.Lhrdbf_405:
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
.Lhrdbf_439:
	addq	$3, %rsi
	jmp	.Lhrdbf_407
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
	je	.Lhrdbf_460
	cmpq	$7, 32984(%rdi)
	movq	%rdi, %rbx
	movl	$1, %eax
	jbe	.Lhrdbf_440
	movl	(%rdx), %r14d
	testl	%r14d, %r14d
	je	.Lhrdbf_440
	movl	%r14d, %r12d
	movq	%rsi, %r15
	salq	$9, %r12
	leaq	(%r12,%rbp), %rax
	leaq	2(%rax), %rsi
	movq	%rax, 8(%rsp)
	movl	$4, %eax
	movq	%rsi, 16(%rsp)
	cmpq	$1073741824, %rsi
	ja	.Lhrdbf_440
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
	jbe	.Lhrdbf_440
	testq	%r13, %r13
	je	.Lhrdbf_440
	movq	32984(%rbx), %rax
	testq	%rax, %rax
	je	.Lhrdbf_445
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_443:
	movq	32976(%rbx), %rax
	movzbl	(%rax,%rdx), %eax
	movb	%al, 0(%r13,%rdx)
	movq	32984(%rbx), %rax
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jb	.Lhrdbf_443
	jmp	.Lhrdbf_493
	.p2align 4,,10
	.p2align 3
.Lhrdbf_460:
	movl	$1, %eax
.Lhrdbf_440:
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
.Lhrdbf_445:
	movb	$0, 0(%r13,%rax)
	addq	$1, %rax
.Lhrdbf_493:
	cmpq	%rax, %r12
	ja	.Lhrdbf_445
	leaq	(%r12,%r13), %rsi
	testq	%rbp, %rbp
	je	.Lhrdbf_446
	movq	8(%rsp), %rax
	movq	%r15, %rdx
	subq	%rsi, %rdx
	leaq	(%rax,%r13), %rdi
	movq	%rsi, %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_447:
	movzbl	(%rdx,%rax), %ecx
	addq	$1, %rax
	movb	%cl, -1(%rax)
	cmpq	%rax, %rdi
	jne	.Lhrdbf_447
.Lhrdbf_446:
	movq	8(%rsp), %rax
	movq	%rbp, %rdx
	movb	$26, 0(%r13,%rax)
	movb	$26, 1(%rax,%r13)
	leaq	513(%rbp), %rax
	shrq	$9, %rax
	addl	%r14d, %eax
	movl	%eax, 0(%r13)
	addq	$2, %rdx
	je	.Lhrdbf_448
	movl	$18, %r8d
	movq	%r12, %r10
	.p2align 4,,10
	.p2align 3
.Lhrdbf_452:
	movq	33016(%rbx), %rdi
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_452
	testq	%rax, %rax
	jle	.Lhrdbf_467
	cmpq	%rdx, %rax
	ja	.Lhrdbf_467
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_452
.Lhrdbf_448:
	movq	%r13, %rsi
	movl	$4, %edx
	xorl	%r10d, %r10d
	movl	$18, %r8d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_457:
	movq	33016(%rbx), %rdi
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_457
	testq	%rax, %rax
	jle	.Lhrdbf_467
	cmpq	%rdx, %rax
	ja	.Lhrdbf_467
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_457
	movq	33016(%rbx), %rdi
	movq	16(%rsp), %rsi
	movl	$77, %eax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_494
	movl	$11, %r8d
	movq	32976(%rbx), %rdi
	movq	32984(%rbx), %rsi
	movq	%r8, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_495
	movq	16(%rsp), %rax
	movq	%r13, 32976(%rbx)
	movq	%r13, 48(%rbx)
	movq	%rax, 32984(%rbx)
	movq	%rax, 56(%rbx)
	movq	(%rsp), %rax
	movl	%r14d, (%rax)
	xorl	%eax, %eax
	jmp	.Lhrdbf_440
	.p2align 4,,10
	.p2align 3
.Lhrdbf_467:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r13, %rdi
	syscall
	movl	$7, %eax
	jmp	.Lhrdbf_440
.Lhrdbf_494:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	movq	%r13, %rdi
	syscall
	movl	$7, %eax
	jmp	.Lhrdbf_440
.Lhrdbf_495:
	movq	16(%rsp), %rsi
	movq	%r8, %rax
	movq	%r13, %rdi
	syscall
	movl	$7, %eax
	jmp	.Lhrdbf_440
	.size	hrdbf_file_write_memo.part.0, .-hrdbf_file_write_memo.part.0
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
	jne	.Lhrdbf_496
	orl	%eax, %edx
	movb	%dl, (%rdi)
.Lhrdbf_496:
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
	cmpq	$67106816, %rax
	ja	.Lhrdbf_502
	movq	%rsi, %r12
	testq	%rsi, %rsi
	je	.Lhrdbf_502
	movq	%rdx, %rbp
	testl	$511, %edx
	jne	.Lhrdbf_502
	movq	%rcx, %r13
	testq	%rcx, %rcx
	je	.Lhrdbf_502
	cmpb	$0, 40(%rcx)
	je	.Lhrdbf_502
	movq	%rdi, %rbx
	movl	$1, %edx
	movl	$224, %esi
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_local_cxheader
	testl	%eax, %eax
	jne	.Lhrdbf_498
	cmpw	$10, 12(%r12)
	movl	$2, %eax
	jne	.Lhrdbf_498
	cmpw	$1, 510(%r12)
	jne	.Lhrdbf_498
	cmpb	$0, 512(%r12)
	jne	.Lhrdbf_498
	movl	(%r12), %r10d
	cmpl	$1023, %r10d
	jbe	.Lhrdbf_502
	testl	$511, %r10d
	jne	.Lhrdbf_502
	movl	%r10d, %edx
	leaq	-512(%rbp), %r11
	cmpq	%r11, %rdx
	ja	.Lhrdbf_502
	leaq	(%r12,%rdx), %rdi
	cmpw	$3, (%rdi)
	jne	.Lhrdbf_498
	cmpw	$1, 2(%r12,%rdx)
	jne	.Lhrdbf_498
	cmpl	$-1, 4(%r12,%rdx)
	jne	.Lhrdbf_502
	cmpl	$-1, 8(%r12,%rdx)
	jne	.Lhrdbf_502
	leaq	64(%rsp), %rdx
	movl	$10, %esi
	movl	%r10d, 24(%rsp)
	movq	%r9, %r15
	movq	%r11, 16(%rsp)
	movq	%rdi, 8(%rsp)
	call .Lhrdbf_entry_hrdbf_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbf_498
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
	jne	.Lhrdbf_498
	movl	80(%rsp), %eax
	leal	24(%rax), %edx
	movq	56(%rsp), %rax
	subq	%rdx, %rax
	movzwl	66(%rsp), %edx
	cmpq	%rdx, %rax
	jne	.Lhrdbf_502
	movl	52(%rsp), %r8d
	cmpl	$1023, %r8d
	jbe	.Lhrdbf_502
	testl	$511, %r8d
	jne	.Lhrdbf_502
	movq	16(%rsp), %r11
	movl	%r8d, %r9d
	cmpq	%r9, %r11
	jb	.Lhrdbf_502
	leaq	-1024(%rbp), %rax
	cmpq	%r9, %rax
	jb	.Lhrdbf_502
	movl	24(%rsp), %r10d
	cmpl	%r10d, %r8d
	je	.Lhrdbf_502
	leal	512(%r8), %r11d
	cmpl	%r10d, %r11d
	je	.Lhrdbf_502
	movabs	$-8646911293074243583, %rdx
	xorl	%eax, %eax
	jmp	.Lhrdbf_503
.Lhrdbf_576:
	movq	%rdx, %rsi
	shrq	%cl, %rsi
	movq	%rsi, %rcx
	andb	$1, %cl
	je	.Lhrdbf_540
	addq	$1, %rax
	cmpq	$10, %rax
	je	.Lhrdbf_575
.Lhrdbf_503:
	movzbl	96(%rsp,%rax), %ecx
	movb	%cl, 8(%rsp)
	subl	$32, %ecx
	cmpb	$63, %cl
	jbe	.Lhrdbf_576
.Lhrdbf_540:
	movl	$2, %eax
	jmp	.Lhrdbf_498
	.p2align 4,,10
	.p2align 3
.Lhrdbf_502:
	movl	$1, %eax
.Lhrdbf_498:
	addq	$936, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_575:
	leaq	(%r12,%r9), %rax
	xorl	%edx, %edx
	movl	$96, %esi
	movq	%rax, %rdi
	movq	%rax, 24(%rsp)
	call .Lhrdbf_entry_hrdbf_local_cxheader
	testl	%eax, %eax
	jne	.Lhrdbf_498
	movzwl	510(%r12,%r9), %eax
	leaq	-2(%rax), %rdx
	cmpq	$254, %rdx
	ja	.Lhrdbf_540
	leaq	(%r11,%rax), %rdx
	cmpb	$0, -1(%r12,%rdx)
	jne	.Lhrdbf_540
	cmpb	$0, (%r12,%rdx)
	jne	.Lhrdbf_540
	xorl	%edx, %edx
	leaq	(%r12,%r11), %rdi
	subq	$1, %rax
.Lhrdbf_504:
	cmpb	$0, (%rdi,%rdx)
	je	.Lhrdbf_540
	addq	$1, %rdx
	cmpq	%rdx, %rax
	ja	.Lhrdbf_504
	movzwl	36(%r13), %ecx
	xorl	%r11d, %r11d
	movl	%ecx, 36(%rsp)
	movzwl	%cx, %ecx
	movq	%rcx, 40(%rsp)
.Lhrdbf_505:
	cmpq	%r11, 40(%rsp)
	jbe	.Lhrdbf_540
	movq	%r11, %rdx
	salq	$4, %rdx
	leaq	0(%r13,%rdx), %rcx
	xorl	%edx, %edx
	movq	%rcx, 8(%rsp)
.Lhrdbf_514:
	movq	8(%rsp), %rcx
	movzbl	64(%rcx,%rdx), %ecx
	movb	%cl, 16(%rsp)
	testb	%cl, %cl
	je	.Lhrdbf_508
	leal	-97(%rcx), %esi
	cmpb	$25, %sil
	ja	.Lhrdbf_509
	subl	$32, %ecx
	movb	%cl, 16(%rsp)
.Lhrdbf_509:
	movzbl	(%rdi,%rdx), %esi
	leal	-97(%rsi), %ecx
	cmpb	$25, %cl
	ja	.Lhrdbf_510
	subl	$32, %esi
.Lhrdbf_510:
	cmpb	16(%rsp), %sil
	jne	.Lhrdbf_508
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.Lhrdbf_506
	cmpq	$11, %rdx
	jne	.Lhrdbf_514
	cmpq	$11, %rax
	jne	.Lhrdbf_508
.Lhrdbf_512:
	cmpl	%r11d, 36(%rsp)
	je	.Lhrdbf_540
	movq	8(%rsp), %rax
	cmpb	$67, 75(%rax)
	jne	.Lhrdbf_540
	movzbl	76(%rax), %eax
	cmpb	$-16, %al
	ja	.Lhrdbf_539
	cmpw	12(%r12,%r9), %ax
	jne	.Lhrdbf_540
	movl	16(%r13), %eax
	cmpq	%r15, %rax
	ja	.Lhrdbf_544
	testq	%r14, %r14
	jne	.Lhrdbf_546
	testl	%eax, %eax
	jne	.Lhrdbf_544
.Lhrdbf_546:
	movq	%rbp, %r9
	addq	$7, %rax
	shrq	$9, %r9
	shrq	$3, %rax
	addq	$7, %r9
	shrq	$3, %r9
	cmpq	$0, 992(%rsp)
	je	.Lhrdbf_544
	addq	%r9, %rax
	cmpq	1000(%rsp), %rax
	ja	.Lhrdbf_544
	xorl	%edx, %edx
.Lhrdbf_516:
	movq	992(%rsp), %rcx
	movb	$0, (%rcx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.Lhrdbf_516
	movzbl	(%rcx), %eax
	testb	$1, %al
	jne	.Lhrdbf_517
	orl	$1, %eax
	movb	%al, (%rcx)
.Lhrdbf_517:
	testb	$2, %al
	jne	.Lhrdbf_518
	movq	992(%rsp), %rcx
	orl	$2, %eax
	movb	%al, (%rcx)
.Lhrdbf_518:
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
.Lhrdbf_519:
	movl	$0, 312(%rax)
	addq	$4, %rax
	movl	$0, 52(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbf_519
	movq	24(%rsp), %rax
	xorl	%edx, %edx
	leaq	352(%rsp), %rdi
	movl	(%rax), %esi
	call .Lhrdbf_entry_hrdbf_local_cxvisit
	testl	%eax, %eax
	je	.Lhrdbf_577
.Lhrdbf_520:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	jmp	.Lhrdbf_498
.Lhrdbf_506:
	cmpq	$11, %rax
	je	.Lhrdbf_512
	movq	%r11, %rdx
	salq	$4, %rdx
	addq	%r13, %rdx
	cmpb	$0, 64(%rdx,%rax)
	je	.Lhrdbf_512
.Lhrdbf_508:
	addq	$1, %r11
	jmp	.Lhrdbf_505
.Lhrdbf_544:
	movl	$3, %eax
	jmp	.Lhrdbf_498
.Lhrdbf_539:
	movl	$5, %eax
	jmp	.Lhrdbf_498
.Lhrdbf_577:
	movl	400(%rsp), %ecx
	movl	$4, %eax
	cmpl	16(%r13), %ecx
	jne	.Lhrdbf_520
	xorl	%edx, %edx
	jmp	.Lhrdbf_522
.Lhrdbf_578:
	cmpq	$63, %rdx
	ja	.Lhrdbf_547
.Lhrdbf_522:
	movl	408(%rsp,%rdx,4), %eax
	testl	%eax, %eax
	je	.Lhrdbf_521
	xorl	%eax, %eax
	cmpl	$-1, 664(%rsp,%rdx,4)
	setne	%al
.Lhrdbf_521:
	addq	$1, %rdx
	testb	$1, %al
	je	.Lhrdbf_578
.Lhrdbf_547:
	testl	%eax, %eax
	jne	.Lhrdbf_520
	movl	%ecx, 24(%rbx)
	jmp	.Lhrdbf_498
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
	jne	.Lhrdbf_579
	movzbl	%dil, %ecx
	cmpl	%r9d, %ecx
	jb	.Lhrdbf_599
	subl	%r9d, %ecx
	je	.Lhrdbf_585
	leal	-1(%rcx), %edi
	movq	%rdx, %rax
	addq	%rdx, %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_586:
	movq	%rax, %rsi
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdi, %rsi
	jne	.Lhrdbf_586
.Lhrdbf_585:
	testl	%r9d, %r9d
	je	.Lhrdbf_584
	leal	-1(%r9), %eax
	leaq	1(%r8,%rax), %rdi
	movl	%ecx, %eax
	subl	%r8d, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_587:
	movzbl	(%r8), %esi
	leal	(%rax,%r8), %ecx
	addq	$1, %r8
	movb	%sil, (%rdx,%rcx)
	cmpq	%rdi, %r8
	jne	.Lhrdbf_587
.Lhrdbf_584:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_579:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_599:
	movq	%rdx, %rax
	movzbl	%dil, %edx
	addq	%rax, %rdx
	testl	%ecx, %ecx
	je	.Lhrdbf_584
	.p2align 4,,10
	.p2align 3
.Lhrdbf_583:
	movb	$42, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_583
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
	jbe	.Lhrdbf_645
	leal	-1(%r8), %edx
	xorl	%r10d, %r10d
	cmpl	%edx, %esi
	ja	.Lhrdbf_646
.Lhrdbf_607:
	cmpl	$1, %r8d
	je	.Lhrdbf_608
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_611
	.p2align 4,,10
	.p2align 3
.Lhrdbf_609:
	addl	$1, %ecx
	cmpl	%ecx, %edx
	je	.Lhrdbf_608
.Lhrdbf_611:
	cmpl	%ecx, %esi
	jbe	.Lhrdbf_609
	movl	%ecx, %eax
	shrl	$5, %eax
	movl	(%rdi,%rax,4), %eax
	shrl	%cl, %eax
	andl	$1, %eax
	je	.Lhrdbf_609
	testl	%r10d, %r10d
	movl	$3, %edx
	cmovne	%edx, %eax
.Lhrdbf_622:
	cmpl	$31, %r8d
	jbe	.Lhrdbf_616
	movl	%r8d, %r11d
	shrl	$5, %r11d
	cmpl	%r11d, %r9d
	jbe	.Lhrdbf_618
	leal	-1(%r9), %ecx
	movq	%rdi, %rdx
	movl	%r11d, %esi
	subl	%r11d, %ecx
	leaq	4(%rdi,%rcx,4), %r10
	.p2align 4,,10
	.p2align 3
.Lhrdbf_617:
	movl	(%rdx,%rsi,4), %ecx
	addq	$4, %rdx
	movl	%ecx, -4(%rdx)
	cmpq	%r10, %rdx
	jne	.Lhrdbf_617
.Lhrdbf_618:
	movl	%r9d, %edx
	subl	%r11d, %edx
	movl	%edx, 288(%rdi)
	cmpl	%edx, %r9d
	jbe	.Lhrdbf_616
	movl	%edx, %ecx
	leal	-1(%r11), %esi
	leaq	(%rdi,%rcx,4), %rdx
	addq	%rsi, %rcx
	leaq	4(%rdi,%rcx,4), %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_619:
	movl	$0, (%rdx)
	addq	$4, %rdx
	cmpq	%rcx, %rdx
	jne	.Lhrdbf_619
.Lhrdbf_616:
	andl	$31, %r8d
	jne	.Lhrdbf_613
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_646:
	movl	%edx, %eax
	movl	%edx, %ecx
	shrl	$5, %eax
	movl	(%rdi,%rax,4), %r10d
	shrl	%cl, %r10d
	andl	$1, %r10d
	jmp	.Lhrdbf_607
	.p2align 4,,10
	.p2align 3
.Lhrdbf_645:
	xorl	%eax, %eax
	testl	%esi, %esi
	je	.Lhrdbf_602
	xorl	%r9d, %r9d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_604:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%rdi,%rdx,4), %edx
	shrl	%cl, %edx
	andl	$1, %edx
	cmovne	%edx, %eax
	cmovne	%ecx, %r9d
	addl	$1, %ecx
	cmpl	%ecx, %esi
	jne	.Lhrdbf_604
	testl	%eax, %eax
	je	.Lhrdbf_602
	xorl	%r10d, %r10d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_605:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%rdi,%rdx,4), %edx
	shrl	%cl, %edx
	addl	$1, %ecx
	andl	$1, %edx
	addl	%edx, %r10d
	cmpl	%ecx, %esi
	jne	.Lhrdbf_605
	subl	$1, %r8d
	cmpl	%r9d, %r8d
	ja	.Lhrdbf_602
	sete	%al
	xorl	%edx, %edx
	cmpl	$1, %r10d
	sete	%dl
	andl	%eax, %edx
	movl	$3, %eax
	subl	%edx, %eax
.Lhrdbf_602:
	movl	$1, 288(%rdi)
	movl	$0, (%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_608:
	leal	(%r10,%r10), %eax
	jmp	.Lhrdbf_622
	.p2align 4,,10
	.p2align 3
.Lhrdbf_613:
	movl	288(%rdi), %ecx
	pushq	%rbx
	leal	-1(%rcx), %ebx
	cmpl	$1, %ecx
	jbe	.Lhrdbf_620
	movl	$32, %r10d
	subl	$2, %ecx
	movq	%rdi, %rdx
	subl	%r8d, %r10d
	leaq	4(%rdi,%rcx,4), %r11
	.p2align 4,,10
	.p2align 3
.Lhrdbf_621:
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
	jne	.Lhrdbf_621
	movl	%ebx, %esi
	movl	%r8d, %ecx
	movl	(%rdi,%rsi,4), %edx
	shrl	%cl, %edx
	movl	%edx, (%rdi,%rsi,4)
	testl	%edx, %edx
	je	.Lhrdbf_647
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_647:
	movl	%ebx, 288(%rdi)
	popq	%rbx
	ret
.Lhrdbf_620:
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
.Lhrdbf_649:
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
	jbe	.Lhrdbf_659
	cmpl	$19, %r8d
	jbe	.Lhrdbf_649
.Lhrdbf_659:
	leaq	33025(%rdi), %r10
	leaq	33184(%rdi), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_657:
	movb	%cl, 14(%rsp)
	leal	-1(%r8), %r9d
	movq	%r10, %rax
	movb	$0, 15(%rsp)
	jmp	.Lhrdbf_651
	.p2align 4,,10
	.p2align 3
.Lhrdbf_653:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_652
.Lhrdbf_651:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_653
	leaq	14(%rsp), %rdx
	cmpq	%rsi, %rax
	jb	.Lhrdbf_654
	jmp	.Lhrdbf_652
	.p2align 4,,10
	.p2align 3
.Lhrdbf_655:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %rdi
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_652
	movzbl	1(%rdx), %ecx
	movq	%rdi, %rdx
.Lhrdbf_654:
	testb	%cl, %cl
	jne	.Lhrdbf_655
.Lhrdbf_652:
	movb	$0, (%rax)
	testl	%r9d, %r9d
	je	.Lhrdbf_648
	leal	-2(%r8), %eax
	movl	%r9d, %r8d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.Lhrdbf_657
.Lhrdbf_648:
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
	jmp	.Lhrdbf_667
	.p2align 4,,10
	.p2align 3
.Lhrdbf_669:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rsi
	cmpq	%rbx, %rax
	jnb	.Lhrdbf_668
.Lhrdbf_667:
	movzbl	(%rsi), %ecx
	testb	%cl, %cl
	jne	.Lhrdbf_669
.Lhrdbf_668:
	movb	$0, (%rax)
	movq	%r11, %rax
	jmp	.Lhrdbf_671
	.p2align 4,,10
	.p2align 3
.Lhrdbf_673:
	addq	$1, %rax
	cmpq	%rbx, %rax
	jnb	.Lhrdbf_672
.Lhrdbf_671:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_673
	cmpq	%rax, %rbx
	jbe	.Lhrdbf_672
	movl	$32, %esi
	movl	$.Lhrdbf_C1, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_674:
	movb	%sil, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%rbx, %rax
	jnb	.Lhrdbf_672
	movzbl	(%rcx), %esi
	testb	%sil, %sil
	jne	.Lhrdbf_674
.Lhrdbf_672:
	movq	%rdx, %rsi
	movb	$0, (%rax)
	negq	%rsi
	cmovs	%rdx, %rsi
	call .Lhrdbf_entry_hrdbf_local_fdec
	jmp	.Lhrdbf_675
	.p2align 4,,10
	.p2align 3
.Lhrdbf_677:
	addq	$1, %r11
	cmpq	%rbx, %r11
	jnb	.Lhrdbf_676
.Lhrdbf_675:
	cmpb	$0, (%r11)
	jne	.Lhrdbf_677
	cmpq	%r11, %rbx
	jbe	.Lhrdbf_676
	movb	$41, (%r11)
	addq	$1, %r11
.Lhrdbf_676:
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
	jne	.Lhrdbf_683
	jmp	.Lhrdbf_718
	.p2align 4,,10
	.p2align 3
.Lhrdbf_721:
	cmpb	$47, %al
	movzbl	1(%r8,%rdx), %eax
	leaq	1(%rdx), %rcx
	cmove	%r9, %rdi
	testb	%al, %al
	je	.Lhrdbf_719
.Lhrdbf_687:
	cmpq	$4091, %rcx
	je	.Lhrdbf_720
	movq	%rcx, %rdx
.Lhrdbf_683:
	movb	%al, (%rsi,%rdx)
	cmpb	$46, %al
	jne	.Lhrdbf_721
	movzbl	1(%r8,%rdx), %eax
	movq	%rdx, %rdi
	leaq	1(%rdx), %rcx
	testb	%al, %al
	jne	.Lhrdbf_687
.Lhrdbf_719:
	cmpq	$-1, %rdi
	je	.Lhrdbf_722
	leaq	1(%rdi), %r9
	leaq	2(%rdi), %r8
	leaq	3(%rdi), %rax
	leaq	4(%rdi), %rdx
.Lhrdbf_684:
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
.Lhrdbf_689:
	movq	%r8, %rax
	syscall
	movq	%rax, %r12
	cmpq	$-4, %rax
	je	.Lhrdbf_689
	testq	%rax, %rax
	js	.Lhrdbf_723
	movl	$8, %r8d
	xorl	%r14d, %r14d
	movl	$2, %edx
	movq	%r12, %rdi
	movq	%r8, %rax
	movq	%r14, %rsi
	syscall
	movq	%rax, %r13
	testq	%rax, %rax
	js	.Lhrdbf_692
	movq	%r8, %rax
	movq	%r14, %rdx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_692
	testq	%r13, %r13
	je	.Lhrdbf_724
	cmpq	$1073741824, %r13
	jg	.Lhrdbf_725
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
	jnb	.Lhrdbf_726
	movq	%rax, 32976(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.Lhrdbf_696
	movq	32984(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%r13d, %r13d
	testq	%rdx, %rdx
	jne	.Lhrdbf_697
	jmp	.Lhrdbf_698
	.p2align 4,,10
	.p2align 3
.Lhrdbf_728:
	movq	32976(%rbp), %rsi
.Lhrdbf_697:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%r13, %rax
	movq	%r12, %rdi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_699
	testq	%rax, %rax
	jle	.Lhrdbf_727
	addq	%rax, %r8
.Lhrdbf_699:
	movq	32984(%rbp), %rdx
	cmpq	%rdx, %r8
	jb	.Lhrdbf_728
.Lhrdbf_698:
	testl	%ebx, %ebx
	jne	.Lhrdbf_729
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
.Lhrdbf_724:
	movl	$3, %eax
	movq	%r13, %rsi
	movq	%r13, %rdx
	syscall
	xorl	%eax, %eax
.Lhrdbf_682:
	addq	$4096, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_722:
	leaq	2(%rdx), %r9
	leaq	3(%rdx), %r8
	movq	%rcx, %rdi
	leaq	4(%rdx), %rax
	addq	$5, %rdx
	jmp	.Lhrdbf_684
	.p2align 4,,10
	.p2align 3
.Lhrdbf_726:
	movq	$0, 32976(%rbp)
.Lhrdbf_696:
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
	jmp	.Lhrdbf_682
	.p2align 4,,10
	.p2align 3
.Lhrdbf_692:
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
.Lhrdbf_720:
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
.Lhrdbf_727:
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
.Lhrdbf_723:
	movq	%rax, %rdx
	movl	$.Lhrdbf_C3, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ferr
	movl	$7, %eax
	jmp	.Lhrdbf_682
.Lhrdbf_729:
	movq	%r12, 33016(%rbp)
	xorl	%eax, %eax
	movb	$1, 33024(%rbp)
	jmp	.Lhrdbf_682
.Lhrdbf_718:
	movl	$4, %edx
	movl	$3, %eax
	movl	$2, %r8d
	xorl	%edi, %edi
	movl	$1, %r9d
	jmp	.Lhrdbf_684
.Lhrdbf_725:
	movl	$3, %eax
	syscall
	movl	$.Lhrdbf_C5, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fset
	movl	$4, %eax
	jmp	.Lhrdbf_682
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
	je	.Lhrdbf_738
	movabs	$4503599627370495, %rax
	andq	40(%rsp), %rax
	movq	%rdi, %rbx
	movq	%rax, 8(%rsp)
	testq	%r9, %r9
	je	.Lhrdbf_972
	btsq	$52, 8(%rsp)
	movq	8(%rsp), %rax
	movl	$2, %edi
	leal	-1075(%r9), %r15d
	subl	$735, %r9d
	movl	%eax, %ecx
	movl	%r9d, %r10d
	shrq	$32, %rax
.Lhrdbf_736:
	movl	%ecx, 48(%rsp)
	movl	$340, %esi
	xorl	%r8d, %r8d
	movl	%eax, 52(%rsp)
	movl	%edi, 336(%rsp)
	.p2align 4,,10
	.p2align 3
.Lhrdbf_741:
	leal	-1(%rdi), %eax
	leaq	48(%rsp), %rdx
	leaq	52(%rsp,%rax,4), %r11
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_742:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%r11, %rdx
	jne	.Lhrdbf_742
	testq	%rax, %rax
	je	.Lhrdbf_743
	movl	%edi, %edx
	movl	$1, %r8d
	addl	$1, %edi
	movl	%eax, 48(%rsp,%rdx,4)
.Lhrdbf_743:
	subl	$1, %esi
	jne	.Lhrdbf_741
	testb	%r8b, %r8b
	je	.Lhrdbf_745
	movl	%edi, 336(%rsp)
.Lhrdbf_745:
	movl	%r10d, %esi
	testl	%r9d, %r9d
	js	.Lhrdbf_746
	leaq	48(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	movl	336(%rsp), %eax
.Lhrdbf_747:
	xorl	%ebp, %ebp
	jmp	.Lhrdbf_751
	.p2align 4,,10
	.p2align 3
.Lhrdbf_752:
	cmpq	$80, %rbp
	je	.Lhrdbf_973
	leaq	48(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_divmod_1e9
	movl	%eax, 1264(%rsp,%rbp,4)
	movl	336(%rsp), %eax
	addq	$1, %rbp
.Lhrdbf_751:
	movl	%ebp, %r8d
	cmpl	$1, %eax
	jne	.Lhrdbf_752
	movl	48(%rsp), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_752
	testl	%ebp, %ebp
	jne	.Lhrdbf_974
	movl	16(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_737
	addl	$2, %eax
	cmpl	%eax, 36(%rsp)
	jnb	.Lhrdbf_975
.Lhrdbf_738:
	xorl	%eax, %eax
.Lhrdbf_730:
	addq	$2312, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_972:
	testq	%rax, %rax
	jne	.Lhrdbf_976
	movl	16(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_737
	addl	$2, %eax
	cmpl	%eax, 36(%rsp)
	jb	.Lhrdbf_738
	movl	$11824, %ecx
	leaq	2(%rdi), %rdx
	movw	%cx, (%rdi)
	movl	16(%rsp), %edi
	leal	-1(%rdi), %ecx
	leaq	3(%rbx,%rcx), %rcx
.Lhrdbf_740:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_740
	jmp	.Lhrdbf_730
.Lhrdbf_737:
	movl	36(%rsp), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_738
	movb	$48, (%rbx)
	movl	$1, %eax
	jmp	.Lhrdbf_730
.Lhrdbf_976:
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
	jmp	.Lhrdbf_736
.Lhrdbf_746:
	negl	%esi
	leaq	48(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shr_round
	movl	%eax, %r8d
	movl	336(%rsp), %eax
	cmpl	$1, %r8d
	jbe	.Lhrdbf_747
	testl	%eax, %eax
	je	.Lhrdbf_846
	leal	-1(%rax), %edx
	movq	%rdi, %rsi
	leaq	52(%rsp,%rdx,4), %rdi
	movl	$1, %edx
.Lhrdbf_750:
	movl	(%rsi), %ecx
	addq	$4, %rsi
	addq	%rcx, %rdx
	movl	%edx, -4(%rsi)
	shrq	$32, %rdx
	cmpq	%rdi, %rsi
	jne	.Lhrdbf_750
	testq	%rdx, %rdx
	je	.Lhrdbf_747
	leal	1(%rax), %edx
.Lhrdbf_749:
	movl	$1, 48(%rsp,%rax,4)
	movl	%edx, %eax
	movl	%edx, 336(%rsp)
	jmp	.Lhrdbf_747
.Lhrdbf_973:
	movl	$79, %r8d
.Lhrdbf_755:
	movl	%r8d, %eax
	movl	$1, %ecx
	movl	$3435973837, %r9d
	movl	1264(%rsp,%rax,4), %esi
.Lhrdbf_759:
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
	ja	.Lhrdbf_759
	leaq	1584(%rsp), %r13
	leal	-1(%r12), %ecx
	leaq	1585(%rsp), %rax
	movq	%rcx, %r11
	leal	-1(%r12,%r13), %esi
	addq	%rax, %rcx
	movq	%r13, %rax
	jmp	.Lhrdbf_761
.Lhrdbf_977:
	movl	%esi, %edx
	subl	%eax, %edx
	movzbl	960(%rsp,%rdx), %edx
.Lhrdbf_761:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_977
	testl	%r8d, %r8d
	je	.Lhrdbf_762
	leaq	1264(%rsp), %r14
	leal	-1(%r8), %eax
	movl	$3435973837, %r10d
	leaq	(%r14,%rax,4), %rbp
.Lhrdbf_764:
	movl	%r11d, %edi
	movl	0(%rbp), %edx
	addl	$9, %r11d
	movl	%r11d, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_763:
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
	jne	.Lhrdbf_763
	leaq	-4(%rbp), %rax
	cmpq	%r14, %rbp
	je	.Lhrdbf_978
	movq	%rax, %rbp
	jmp	.Lhrdbf_764
.Lhrdbf_978:
	leal	(%r8,%r8,8), %eax
	addl	%eax, %r12d
.Lhrdbf_762:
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
.Lhrdbf_766:
	leal	-1(%r8), %eax
	leaq	352(%rsp), %rcx
	leaq	356(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_767:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.Lhrdbf_767
	testq	%rax, %rax
	je	.Lhrdbf_768
	movl	%r8d, %edx
	movl	$1, %r9d
	addl	$1, %r8d
	movl	%eax, 352(%rsp,%rdx,4)
.Lhrdbf_768:
	subl	$1, %edi
	jne	.Lhrdbf_766
	testb	%r9b, %r9b
	je	.Lhrdbf_770
	movl	%r8d, 640(%rsp)
.Lhrdbf_770:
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
	je	.Lhrdbf_771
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
.Lhrdbf_772:
	leal	-1(%r11), %eax
	movq	%rdi, %rcx
	leaq	(%r8,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_773:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rsi, %rcx
	jne	.Lhrdbf_773
	testq	%rax, %rax
	je	.Lhrdbf_774
	movl	%r11d, %edx
	movl	%r9d, %ebp
	addl	$1, %r11d
	movl	%eax, 656(%rsp,%rdx,4)
.Lhrdbf_774:
	subl	$1, %r10d
	jne	.Lhrdbf_772
	testb	%bpl, %bpl
	je	.Lhrdbf_776
	movl	%r11d, 944(%rsp)
.Lhrdbf_776:
	leal	338(%r15), %esi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
.Lhrdbf_777:
	leaq	960(%rsp), %r8
	cmpl	$1, %r12d
	je	.Lhrdbf_814
	leal	1(%r12), %eax
	leaq	960(%rsp), %r8
	movq	%rbx, 24(%rsp)
	movl	$2, %r14d
	movl	%eax, 32(%rsp)
	leaq	1585(%rsp), %rbp
	movl	$1, %r15d
	movq	%r8, %rbx
.Lhrdbf_810:
	movl	%r15d, 4(%rsp)
	movq	%r13, %rdx
	xorl	%esi, %esi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_784:
	movzbl	(%rdx), %eax
	leaq	(%rsi,%rsi,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rsi
	cmpq	%rdx, %rbp
	jne	.Lhrdbf_784
	cmpb	$53, 0(%rbp)
	ja	.Lhrdbf_785
	je	.Lhrdbf_979
.Lhrdbf_786:
	movl	32(%rsp), %r10d
	movq	%r10, %rcx
	subq	%r14, %rcx
	cmpq	$9, %rsi
	ja	.Lhrdbf_980
.Lhrdbf_788:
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
	je	.Lhrdbf_792
	.p2align 4,,10
	.p2align 3
.Lhrdbf_791:
	leal	-1(%rdi), %eax
	movq	%rbx, %rcx
	leaq	964(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_793:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.Lhrdbf_793
	testq	%rax, %rax
	je	.Lhrdbf_794
	movl	%edi, %edx
	movl	$1, %r11d
	addl	$1, %edi
	movl	%eax, 960(%rsp,%rdx,4)
.Lhrdbf_794:
	addl	$1, %r9d
	cmpl	%r10d, %r9d
	jne	.Lhrdbf_791
	testb	%r11b, %r11b
	je	.Lhrdbf_792
	movl	%edi, 1248(%rsp)
.Lhrdbf_792:
	movl	%r10d, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	movl	1248(%rsp), %esi
	cmpl	944(%rsp), %esi
	je	.Lhrdbf_797
	jnb	.Lhrdbf_798
	cmpl	640(%rsp), %esi
	jne	.Lhrdbf_799
	movl	$-1, %ecx
	leal	-1(%rsi), %eax
	jmp	.Lhrdbf_806
	.p2align 4,,10
	.p2align 3
.Lhrdbf_809:
	movl	%eax, %edx
	subl	$1, %eax
	movl	352(%rsp,%rdx,4), %edi
	cmpl	%edi, 960(%rsp,%rdx,4)
	jne	.Lhrdbf_981
.Lhrdbf_806:
	cmpl	$-1, %eax
	jne	.Lhrdbf_809
.Lhrdbf_805:
	testb	$1, 8(%rsp)
	je	.Lhrdbf_961
.Lhrdbf_799:
	movl	%r14d, %eax
	addq	$1, %r15
	addq	$1, %r14
	addq	$1, %rbp
	cmpl	$17, %eax
	ja	.Lhrdbf_962
	cmpl	%r12d, %eax
	jb	.Lhrdbf_810
.Lhrdbf_962:
	movq	%rbx, %r8
	movq	24(%rsp), %rbx
.Lhrdbf_814:
	movl	$17, %eax
	cmpl	%eax, %r12d
	cmovbe	%r12d, %eax
	movl	%eax, 4(%rsp)
.Lhrdbf_812:
	movl	4(%rsp), %edi
	xorl	%edx, %edx
	xorl	%esi, %esi
.Lhrdbf_815:
	movzbl	0(%r13,%rdx), %eax
	leaq	(%rsi,%rsi,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rsi
	cmpl	%edx, %edi
	ja	.Lhrdbf_815
	movl	4(%rsp), %eax
	cmpl	%r12d, %eax
	jnb	.Lhrdbf_816
	cmpb	$53, 1584(%rsp,%rax)
	ja	.Lhrdbf_817
	jne	.Lhrdbf_816
	testb	$1, %sil
	jne	.Lhrdbf_817
	movl	4(%rsp), %eax
	addl	$1, %eax
	cmpl	%r12d, %eax
	jb	.Lhrdbf_818
	jmp	.Lhrdbf_816
	.p2align 4,,10
	.p2align 3
.Lhrdbf_982:
	addq	$1, %rax
	cmpl	%eax, %r12d
	jbe	.Lhrdbf_816
.Lhrdbf_818:
	cmpb	$48, 0(%r13,%rax)
	je	.Lhrdbf_982
.Lhrdbf_817:
	addq	$1, %rsi
.Lhrdbf_816:
	movabs	$-3689348814741910323, %r9
	xorl	%ecx, %ecx
.Lhrdbf_819:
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
	ja	.Lhrdbf_819
	cmpl	4(%rsp), %ecx
	jbe	.Lhrdbf_820
	leal	-340(%r12), %eax
	xorl	%ecx, %ecx
	movl	%eax, 20(%rsp)
	testl	%edi, %edi
	je	.Lhrdbf_824
	leal	-1(%rdi), %eax
	movl	%edi, %ecx
	movq	%rax, %rdx
	movzbl	960(%rsp,%rax), %eax
	movl	%edx, %edi
.Lhrdbf_820:
	xorl	%edx, %edx
	jmp	.Lhrdbf_822
.Lhrdbf_983:
	movl	%edi, %eax
	subl	%edx, %eax
	movzbl	960(%rsp,%rax), %eax
.Lhrdbf_822:
	movb	%al, 0(%r13,%rdx)
	addq	$1, %rdx
	cmpl	%ecx, %edx
	jb	.Lhrdbf_983
	cmpl	$1, %ecx
	jbe	.Lhrdbf_823
.Lhrdbf_984:
	leal	-1(%rcx), %edx
	cmpb	$48, 1584(%rsp,%rdx)
	movq	%rdx, %rax
	jne	.Lhrdbf_823
	movl	%eax, %ecx
.Lhrdbf_824:
	cmpl	$1, %ecx
	ja	.Lhrdbf_984
.Lhrdbf_823:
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
	jle	.Lhrdbf_985
	movl	%ecx, %esi
	cmpq	%rsi, %rax
	jge	.Lhrdbf_829
	cmpb	$52, 1584(%rsp,%rax)
	movl	%eax, %ecx
	jbe	.Lhrdbf_835
	leal	-1(%rax), %esi
	movq	%rsi, %rax
	addq	%r13, %rsi
	subl	%esi, %eax
	jmp	.Lhrdbf_832
.Lhrdbf_831:
	movb	$48, (%rsi)
	leaq	-1(%rsi), %r10
	cmpq	%rsi, %r13
	je	.Lhrdbf_986
	movq	%r10, %rsi
.Lhrdbf_832:
	movzbl	(%rsi), %r10d
	leal	(%rax,%rsi), %r11d
	cmpb	$57, %r10b
	je	.Lhrdbf_831
	movl	%r11d, %eax
	addl	$1, %r10d
	movb	%r10b, 1584(%rsp,%rax)
	jmp	.Lhrdbf_835
	.p2align 4,,10
	.p2align 3
.Lhrdbf_797:
	leal	-1(%rsi), %eax
	movl	%eax, %edx
	jmp	.Lhrdbf_802
	.p2align 4,,10
	.p2align 3
.Lhrdbf_804:
	movl	%edx, %ecx
	subl	$1, %edx
	movl	656(%rsp,%rcx,4), %edi
	cmpl	%edi, 960(%rsp,%rcx,4)
	jne	.Lhrdbf_987
.Lhrdbf_802:
	cmpl	$-1, %edx
	jne	.Lhrdbf_804
	xorl	%ecx, %ecx
	cmpl	%esi, 640(%rsp)
	je	.Lhrdbf_806
	jmp	.Lhrdbf_805
.Lhrdbf_979:
	testb	$1, %sil
	jne	.Lhrdbf_785
	cmpl	%r14d, %r12d
	jbe	.Lhrdbf_786
	movq	%r14, %rax
	jmp	.Lhrdbf_787
.Lhrdbf_988:
	addq	$1, %rax
	cmpl	%eax, %r12d
	jbe	.Lhrdbf_786
.Lhrdbf_787:
	cmpb	$48, 0(%r13,%rax)
	je	.Lhrdbf_988
.Lhrdbf_785:
	addq	$1, %rsi
	jmp	.Lhrdbf_786
.Lhrdbf_980:
	movq	%rsi, %rdx
	movl	$1, %r9d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_789:
	movabs	$-3689348814741910323, %rax
	movq	%rdx, %rdi
	addl	$1, %r9d
	mulq	%rdx
	shrq	$3, %rdx
	cmpq	$99, %rdi
	ja	.Lhrdbf_789
	cmpl	%r9d, 4(%rsp)
	jnb	.Lhrdbf_788
	movabs	$-3689348814741910323, %rax
	movq	%r10, %rcx
	mulq	%rsi
	subq	%r15, %rcx
	movq	%rdx, %rsi
	shrq	$3, %rsi
	jmp	.Lhrdbf_788
.Lhrdbf_987:
	jnb	.Lhrdbf_803
	movl	$-1, %ecx
	cmpl	640(%rsp), %esi
	je	.Lhrdbf_806
	jmp	.Lhrdbf_799
.Lhrdbf_981:
	jnb	.Lhrdbf_808
	cmpl	$1, %ecx
	je	.Lhrdbf_961
.Lhrdbf_808:
	testl	%ecx, %ecx
	jne	.Lhrdbf_799
	jmp	.Lhrdbf_805
.Lhrdbf_798:
	cmpl	640(%rsp), %esi
	jne	.Lhrdbf_970
	movl	$1, %ecx
	leal	-1(%rsi), %eax
	jmp	.Lhrdbf_806
.Lhrdbf_970:
	jnb	.Lhrdbf_799
.Lhrdbf_961:
	movq	%rbx, %r8
	movq	24(%rsp), %rbx
	jmp	.Lhrdbf_812
.Lhrdbf_803:
	cmpl	640(%rsp), %esi
	jne	.Lhrdbf_970
	movl	$1, %ecx
	jmp	.Lhrdbf_806
.Lhrdbf_989:
	leal	-1(%rcx), %esi
	cmpb	$48, 1584(%rsp,%rsi)
	movq	%rsi, %rax
	jne	.Lhrdbf_969
	movl	%eax, %ecx
.Lhrdbf_835:
	cmpl	$1, %ecx
	jne	.Lhrdbf_989
.Lhrdbf_834:
	xorl	%eax, %eax
	movl	$0, %esi
	cmpb	$48, 1584(%rsp)
	movl	$1, %ecx
	cmovne	%r8, %rax
	cmove	%esi, %edx
	jmp	.Lhrdbf_827
	.p2align 4,,10
	.p2align 3
.Lhrdbf_771:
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
.Lhrdbf_779:
	leal	-1(%r11), %eax
	movq	%rdi, %rcx
	leaq	(%r8,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_780:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.Lhrdbf_780
	testq	%rax, %rax
	je	.Lhrdbf_781
	movl	%r11d, %edx
	movl	$1, %r9d
	addl	$1, %r11d
	movl	%eax, 656(%rsp,%rdx,4)
.Lhrdbf_781:
	subl	$1, %r10d
	jne	.Lhrdbf_779
	testb	%r9b, %r9b
	je	.Lhrdbf_783
	movl	%r11d, 944(%rsp)
.Lhrdbf_783:
	movl	%ebp, %esi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	jmp	.Lhrdbf_777
.Lhrdbf_829:
	cmpl	$1, %ecx
	je	.Lhrdbf_834
.Lhrdbf_969:
	movq	%r8, %rax
.Lhrdbf_827:
	movl	20(%rsp), %r14d
	movl	$1, %r8d
	leal	1(%r14), %esi
	testl	%r14d, %r14d
	movslq	%esi, %rsi
	cmovs	%r8, %rsi
.Lhrdbf_836:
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
	jg	.Lhrdbf_738
	testl	%edx, %edx
	jne	.Lhrdbf_990
	movq	%rbx, %rsi
	movl	$1, %eax
.Lhrdbf_838:
	movl	20(%rsp), %edi
	testl	%edi, %edi
	js	.Lhrdbf_839
	leal	1(%rdi), %eax
	xorl	%esi, %esi
	movslq	%eax, %r9
.Lhrdbf_841:
	leal	(%rdx,%rsi), %edi
	movl	$48, %r8d
	cmpl	%ecx, %esi
	jnb	.Lhrdbf_840
	movzbl	0(%r13,%rsi), %r8d
.Lhrdbf_840:
	addq	$1, %rsi
	movb	%r8b, (%rbx,%rdi)
	cmpq	%rsi, %r9
	jne	.Lhrdbf_841
	addl	%edx, %eax
.Lhrdbf_842:
	movl	16(%rsp), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_730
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
	jmp	.Lhrdbf_844
.Lhrdbf_864:
	movl	%eax, %edx
.Lhrdbf_844:
	movl	$48, %r8d
	testq	%rsi, %rsi
	js	.Lhrdbf_843
	leal	(%r9,%rdx), %eax
	cmpl	%ecx, %eax
	jnb	.Lhrdbf_843
	movzbl	0(%r13,%rsi), %r8d
.Lhrdbf_843:
	leal	1(%rdx), %eax
	movb	%r8b, (%rbx,%rdx)
	addq	$1, %rsi
	cmpl	%r10d, %eax
	jne	.Lhrdbf_864
	movl	16(%rsp), %eax
	addl	%edi, %eax
	jmp	.Lhrdbf_730
.Lhrdbf_985:
	jne	.Lhrdbf_826
	cmpb	$52, 1584(%rsp)
	jbe	.Lhrdbf_826
	negl	%esi
	movb	$49, 1584(%rsp)
	movq	%r8, %rax
	movl	$1, %ecx
	movl	%esi, 20(%rsp)
	jmp	.Lhrdbf_827
.Lhrdbf_826:
	xorl	%edx, %edx
	xorl	%eax, %eax
	movl	$1, %esi
	movl	$1, %ecx
	movb	$48, 1584(%rsp)
	movl	$0, 20(%rsp)
	jmp	.Lhrdbf_836
.Lhrdbf_990:
	movb	$45, (%rbx)
	leaq	1(%rbx), %rsi
	movl	$2, %eax
	jmp	.Lhrdbf_838
.Lhrdbf_974:
	subl	$1, %r8d
	jmp	.Lhrdbf_755
.Lhrdbf_975:
	movl	16(%rsp), %edi
	movl	$11824, %edx
	movw	%dx, (%rbx)
	leaq	2(%rbx), %rdx
	leal	-1(%rdi), %ecx
	leaq	3(%rbx,%rcx), %rcx
.Lhrdbf_758:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.Lhrdbf_758
	jmp	.Lhrdbf_730
.Lhrdbf_839:
	movb	$48, (%rsi)
	jmp	.Lhrdbf_842
.Lhrdbf_846:
	movl	$1, %edx
	jmp	.Lhrdbf_749
.Lhrdbf_986:
	movb	$49, 1584(%rsp)
	movl	%r9d, 20(%rsp)
	jmp	.Lhrdbf_835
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
.Lhrdbf_992:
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
	jbe	.Lhrdbf_1002
	cmpl	$19, %r8d
	jbe	.Lhrdbf_992
.Lhrdbf_1002:
	leaq	32800(%rdi), %r10
	leaq	32959(%rdi), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1000:
	movb	%cl, 14(%rsp)
	leal	-1(%r8), %r9d
	movq	%r10, %rax
	movb	$0, 15(%rsp)
	jmp	.Lhrdbf_994
	.p2align 4,,10
	.p2align 3
.Lhrdbf_996:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_995
.Lhrdbf_994:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_996
	leaq	14(%rsp), %rdx
	cmpq	%rsi, %rax
	jb	.Lhrdbf_997
	jmp	.Lhrdbf_995
	.p2align 4,,10
	.p2align 3
.Lhrdbf_998:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %rdi
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_995
	movzbl	1(%rdx), %ecx
	movq	%rdi, %rdx
.Lhrdbf_997:
	testb	%cl, %cl
	jne	.Lhrdbf_998
.Lhrdbf_995:
	movb	$0, (%rax)
	testl	%r9d, %r9d
	je	.Lhrdbf_991
	leal	-2(%r8), %eax
	movl	%r9d, %r8d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.Lhrdbf_1000
.Lhrdbf_991:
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
.Lhrdbf_1010:
	movl	%r8d, %eax
	movzbl	(%rsi,%rax), %ecx
	testb	%cl, %cl
	je	.Lhrdbf_1009
	leal	-32(%rcx), %eax
	cmpb	$95, %al
	leaq	32800(%rdi), %rax
	cmovnb	%r9d, %ecx
	jmp	.Lhrdbf_1012
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1014:
	addq	$1, %rax
	cmpq	%rax, %rdx
	jbe	.Lhrdbf_1013
.Lhrdbf_1012:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_1014
	cmpq	%rdx, %rax
	jnb	.Lhrdbf_1013
	movb	%cl, (%rax)
	addq	$1, %rax
.Lhrdbf_1013:
	addl	$1, %r8d
	movb	$0, (%rax)
	cmpl	$11, %r8d
	jne	.Lhrdbf_1010
.Lhrdbf_1009:
	ret
	.size	hrdbf_local_dname, .-hrdbf_local_dname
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
	movl	%ecx, 68(%rdi)
	movq	$-100, %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1019:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_1019
	movq	%rax, %rbx
	testq	%rax, %rax
	js	.Lhrdbf_1076
	movl	$8, %r8d
	xorl	%esi, %esi
	movl	$2, %edx
	movq	%rbx, %rdi
	movq	%r8, %rax
	syscall
	movq	%rax, %r13
	testq	%rax, %rax
	js	.Lhrdbf_1022
	leaq	-2048(%rax), %rax
	cmpq	$67106816, %rax
	ja	.Lhrdbf_1080
	cmpl	$1, %r12d
	movq	%r13, %rax
	sbbq	%rcx, %rcx
	cqto
	andl	$512, %ecx
	addq	$512, %rcx
	idivq	%rcx
	movq	%rdx, %r15
	testq	%rdx, %rdx
	jne	.Lhrdbf_1027
	movq	%r8, %rax
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1028
	movq	%r13, 48(%rbp)
	movl	$34, %r10d
	xorl	%r9d, %r9d
	movq	%r15, %rdi
	movq	$-1, %r8
	movl	$9, %eax
	movl	$3, %edx
	movq	%r13, %rsi
	syscall
	cmpq	$-4095, %rax
	jb	.Lhrdbf_1029
	movq	$0, 32(%rbp)
.Lhrdbf_1030:
	movq	$0, 48(%rbp)
	jmp	.Lhrdbf_1073
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1080:
	movl	$3, %eax
	movq	%rsi, %rdx
.Lhrdbf_1079:
	syscall
	movl	$1, %r8d
	testq	%rax, %rax
	js	.Lhrdbf_1074
.Lhrdbf_1025:
	movq	32(%rbp), %r10
	movq	$0, 0(%rbp)
	movq	$0, 8(%rbp)
	movq	$0, 16(%rbp)
	movq	$0, 24(%rbp)
	testq	%r10, %r10
	je	.Lhrdbf_1047
	movl	$11, %r9d
	movq	48(%rbp), %rsi
	xorl	%edx, %edx
	movq	%r10, %rdi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1048
	movq	40(%rbp), %rdi
	movq	$0, 32(%rbp)
	movq	$0, 48(%rbp)
	testq	%rdi, %rdi
	je	.Lhrdbf_1018
	movq	56(%rbp), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1076
.Lhrdbf_1075:
	movq	$0, 40(%rbp)
	movq	$0, 56(%rbp)
.Lhrdbf_1018:
	addq	$40, %rsp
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
.Lhrdbf_1048:
	movq	40(%rbp), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1076
	movq	56(%rbp), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1076
	movq	$0, 40(%rbp)
	movq	$0, 56(%rbp)
.Lhrdbf_1076:
	movl	$7, %r8d
	jmp	.Lhrdbf_1018
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1022:
	movl	$3, %eax
	movq	%rsi, %rdx
	syscall
	movl	$7, %r8d
	jmp	.Lhrdbf_1025
.Lhrdbf_1028:
	movl	$3, %eax
	syscall
	movl	$7, %r8d
	jmp	.Lhrdbf_1025
.Lhrdbf_1034:
	movl	$3, %eax
	movq	%r9, %rsi
	movq	%r9, %rdx
	syscall
.Lhrdbf_1074:
	movl	$7, %r8d
	jmp	.Lhrdbf_1025
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1047:
	movq	40(%rbp), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1018
	movq	56(%rbp), %rsi
	movl	$11, %eax
	movq	%r10, %rdx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_1075
	jmp	.Lhrdbf_1076
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1027:
	movl	$3, %eax
	movq	%rsi, %rdx
	jmp	.Lhrdbf_1079
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1029:
	movq	%rax, 32(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.Lhrdbf_1030
	movq	48(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	movq	%rbx, %rdi
	testq	%rdx, %rdx
	jne	.Lhrdbf_1031
	jmp	.Lhrdbf_1032
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1081:
	movq	32(%rbp), %rsi
.Lhrdbf_1031:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_1033
	testq	%rax, %rax
	jle	.Lhrdbf_1034
	addq	%rax, %r8
.Lhrdbf_1033:
	movq	48(%rbp), %rdx
	cmpq	%r8, %rdx
	ja	.Lhrdbf_1081
	movq	%rdi, %rbx
.Lhrdbf_1032:
	leaq	31(%rsp), %rsi
	xorl	%r8d, %r8d
	movl	$1, %edx
	movq	%rbx, %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1035:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_1035
	movq	%rdi, %rbx
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.Lhrdbf_1036
	cmpl	$1, %r12d
	movl	16(%r14), %esi
	movq	48(%rbp), %rax
	sbbq	%rcx, %rcx
	andl	$512, %ecx
	leaq	0(,%rsi,8), %r15
	addq	$512, %rcx
	cmpq	$8388608, %rsi
	ja	.Lhrdbf_1038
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
	movq	%rsi, 56(%rbp)
	syscall
	cmpq	$-4095, %rax
	jb	.Lhrdbf_1039
	movq	$0, 40(%rbp)
.Lhrdbf_1040:
	movq	$0, 56(%rbp)
.Lhrdbf_1073:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
	syscall
	movl	$8, %r8d
	testq	%rax, %rax
	jns	.Lhrdbf_1025
	jmp	.Lhrdbf_1074
.Lhrdbf_1038:
	movl	$3, %eax
	movq	%r13, %rsi
	movq	%r13, %rdx
	syscall
	movl	$4, %r8d
	testq	%rax, %rax
	jns	.Lhrdbf_1025
	jmp	.Lhrdbf_1074
.Lhrdbf_1036:
	movl	$3, %eax
	movq	%r8, %rsi
	movq	%r8, %rdx
	syscall
	movl	$7, %r8d
	jmp	.Lhrdbf_1025
.Lhrdbf_1039:
	movq	%rax, 40(%rbp)
	testq	%rax, %rax
	je	.Lhrdbf_1040
	testl	%r12d, %r12d
	movq	48(%rbp), %r11
	movl	$hrntx_open, %edx
	movq	32(%rbp), %rsi
	movl	$hrcdx_open, %r10d
	movq	%rax, %r8
	movq	%rbp, %rdi
	movl	16(%r14), %r9d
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
	movl	%eax, %r8d
	popq	%rax
	movl	$3, %eax
	popq	%rdx
	movq	%r13, %rdx
	testl	%r8d, %r8d
	je	.Lhrdbf_1044
	cmpl	$5, %r8d
	jne	.Lhrdbf_1079
	syscall
	movl	$3, %r8d
	testq	%rax, %rax
	jns	.Lhrdbf_1025
	jmp	.Lhrdbf_1074
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1044:
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_1018
	jmp	.Lhrdbf_1074
	.size	hrntx_file_open.part.0, .-hrntx_file_open.part.0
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
	jmp	.Lhrdbf_1083
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1085:
	addq	$1, %rdx
	cmpq	%rdi, %rdx
	jnb	.Lhrdbf_1084
.Lhrdbf_1083:
	cmpb	$0, (%rdx)
	jne	.Lhrdbf_1085
	leaq	14(%rsp), %r8
	cmpq	%rdi, %rdx
	jb	.Lhrdbf_1086
	jmp	.Lhrdbf_1084
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1088:
	movb	%cl, (%rdx)
	addq	$1, %rdx
	leaq	1(%r8), %r9
	cmpq	%rdi, %rdx
	jnb	.Lhrdbf_1084
	movzbl	1(%r8), %ecx
	movq	%r9, %r8
.Lhrdbf_1086:
	testb	%cl, %cl
	jne	.Lhrdbf_1088
.Lhrdbf_1084:
	andl	$15, %esi
	movb	$0, (%rdx)
	movzbl	.Lhrdbf_C8(%rsi), %edx
	movb	%dl, 14(%rsp)
	jmp	.Lhrdbf_1090
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1092:
	addq	$1, %rax
	cmpq	%rdi, %rax
	jnb	.Lhrdbf_1091
.Lhrdbf_1090:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_1092
	leaq	14(%rsp), %rdx
	cmpq	%rdi, %rax
	jb	.Lhrdbf_1093
	jmp	.Lhrdbf_1091
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1094:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rdi, %rax
	jnb	.Lhrdbf_1091
.Lhrdbf_1093:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.Lhrdbf_1094
.Lhrdbf_1091:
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
	je	.Lhrdbf_1103
	movl	16(%rdi), %eax
	movq	$1, 24(%rdi)
	testl	%eax, %eax
	sete	%al
	movb	%al, 39(%rdi)
	movb	%al, 38(%rdi)
	xorl	%eax, %eax
.Lhrdbf_1103:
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
	je	.Lhrdbf_1106
	xorl	%r8d, %r8d
	testq	%rsi, %rsi
	je	.Lhrdbf_1106
	movb	$0, 38(%rdi)
	movq	24(%rdi), %rdx
	jle	.Lhrdbf_1108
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
.Lhrdbf_1110:
	movl	$1, %edx
	testl	%edi, %edi
	jne	.Lhrdbf_1120
	movb	%dl, 39(%rax)
	xorl	%r8d, %r8d
.Lhrdbf_1106:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1108:
	movq	%rsi, %rcx
	negq	%rcx
	cmpq	%rcx, %rdx
	ja	.Lhrdbf_1111
	xorl	%edx, %edx
	movq	$1, 24(%rdi)
	xorl	%r8d, %r8d
	movb	$1, 38(%rdi)
	movb	%dl, 39(%rax)
	jmp	.Lhrdbf_1106
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1120:
	cmpq	%rdi, 24(%rax)
	seta	%dl
	xorl	%r8d, %r8d
	movb	%dl, 39(%rax)
	jmp	.Lhrdbf_1106
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1111:
	addq	%rsi, %rdx
	movq	%rdx, 24(%rdi)
	movl	16(%rdi), %edi
	jmp	.Lhrdbf_1110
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
	je	.Lhrdbf_1248
	testl	%esi, %esi
	je	.Lhrdbf_1249
	movq	%rdx, %rcx
	movzwl	36(%rdi), %edx
	movq	%rdi, %rax
	cmpl	%esi, %edx
	jb	.Lhrdbf_1249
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
	ja	.Lhrdbf_1249
	movzwl	34(%rax), %r10d
	subq	$1, %rdx
	movzwl	78(%rsi), %esi
	imulq	%r10, %rdx
	movzwl	32(%rax), %r10d
	addq	%r10, %rsi
	addq	%rsi, %rdx
	addq	(%rax), %rdx
	cmpb	$67, %dil
	je	.Lhrdbf_1251
	movl	%edi, %esi
	andl	$-9, %esi
	cmpb	$70, %sil
	je	.Lhrdbf_1252
	movzbl	(%rdx), %esi
	cmpb	$77, %dil
	je	.Lhrdbf_1253
	cmpb	$68, %dil
	je	.Lhrdbf_1254
	cmpb	$4, %r9b
	jne	.Lhrdbf_1154
	cmpb	$73, %dil
	je	.Lhrdbf_1255
.Lhrdbf_1156:
	cmpb	$66, %dil
	je	.Lhrdbf_1256
	cmpb	$64, %dil
	je	.Lhrdbf_1204
	cmpb	$84, %dil
	je	.Lhrdbf_1204
	movl	%esi, %eax
	andl	$-33, %eax
	cmpb	$84, %al
	je	.Lhrdbf_1169
	cmpb	$89, %al
	je	.Lhrdbf_1169
	movl	%esi, %eax
	andl	$-9, %eax
	cmpb	$102, %al
	je	.Lhrdbf_1249
	subl	$32, %esi
	movl	$5, %r8d
	cmpb	$46, %sil
	ja	.Lhrdbf_1248
	movabs	$-70645769568258, %rax
	btq	%rsi, %rax
	jc	.Lhrdbf_1248
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1249:
	xorl	%r8d, %r8d
.Lhrdbf_1248:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1154:
	cmpb	$73, %dil
	jne	.Lhrdbf_1156
	movq	(%rdx), %rax
	testb	%r8b, %r8b
	movl	$20, %edx
	movq	%rax, 16(%rcx)
	leal	21(%r8), %eax
	cmove	%edx, %eax
	xorl	%r8d, %r8d
	movb	%al, 1(%rcx)
	jmp	.Lhrdbf_1248
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1251:
	movq	%rdx, 8(%rcx)
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1248
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1204:
	movl	(%rdx), %eax
	movl	4(%rdx), %edx
	xorl	%r8d, %r8d
	salq	$32, %rax
	orq	%rdx, %rax
	movq	%rax, 48(%rcx)
	jmp	.Lhrdbf_1248
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1252:
	movzbl	%r9b, %esi
	xorl	%eax, %eax
	testl	%esi, %esi
	je	.Lhrdbf_1249
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	jmp	.Lhrdbf_1126
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1128:
	leal	1(%rax), %r10d
	addq	$1, %rax
	cmpl	%eax, %esi
	jbe	.Lhrdbf_1127
.Lhrdbf_1126:
	movzbl	(%rdx,%rax), %r9d
	movl	%eax, %r10d
	cmpb	$32, %r9b
	je	.Lhrdbf_1128
	jmp	.Lhrdbf_1129
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1176:
	movl	%edi, %esi
.Lhrdbf_1129:
	cmpl	%esi, %r10d
	jnb	.Lhrdbf_1127
	leal	-1(%rsi), %eax
	cmpb	$32, (%rdx,%rax)
	movq	%rax, %rdi
	je	.Lhrdbf_1176
	movabs	$9223372036854775807, %rbx
	leal	-43(%r9), %eax
	xorl	%ebp, %ebp
	testb	$-3, %al
	jne	.Lhrdbf_1173
.Lhrdbf_1172:
	movabs	$-9223372036854775808, %rbx
	xorl	%ebp, %ebp
	addl	$1, %r10d
	movabs	$9223372036854775807, %rax
	cmpb	$45, %r9b
	cmovne	%rax, %rbx
	sete	%bpl
.Lhrdbf_1131:
	cmpl	%esi, %r10d
	jnb	.Lhrdbf_1184
	leal	-1(%rsi), %edi
.Lhrdbf_1173:
	movl	%r10d, %eax
	subl	%r10d, %edi
	xorl	%r12d, %r12d
	xorl	%r10d, %r10d
	leaq	(%rdx,%rax), %r9
	leaq	1(%rdx,%rax), %rax
	xorl	%r11d, %r11d
	xorl	%edx, %edx
	movabs	$-3689348814741910323, %r13
	addq	%rax, %rdi
	jmp	.Lhrdbf_1134
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1258:
	testl	%r11d, %r11d
	jne	.Lhrdbf_1202
	movl	$1, %r11d
.Lhrdbf_1132:
	addq	$1, %r9
	cmpq	%r9, %rdi
	je	.Lhrdbf_1257
.Lhrdbf_1134:
	movzbl	(%r9), %eax
	movq	%rax, %rsi
	cmpb	$46, %al
	je	.Lhrdbf_1258
.Lhrdbf_1202:
	subl	$48, %eax
	cmpl	$9, %eax
	ja	.Lhrdbf_1184
	movl	%eax, %r14d
	movq	%rbx, %rdx
	subq	%r14, %rdx
	movq	%rdx, %rax
	mulq	%r13
	shrq	$3, %rdx
	cmpq	%r10, %rdx
	jb	.Lhrdbf_1187
	leaq	(%r10,%r10,4), %rax
	movl	$1, %edx
	leaq	-48(%rsi,%rax,2), %r10
	testl	%r11d, %r11d
	je	.Lhrdbf_1132
	addl	$1, %r12d
	movl	%r11d, %edx
	jmp	.Lhrdbf_1132
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1256:
	movsd	(%rdx), %xmm2
	movapd	%xmm2, %xmm0
	testl	%r8d, %r8d
	je	.Lhrdbf_1159
	movsd	.Lhrdbf_C0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1160:
	mulsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%r8d, %eax
	jne	.Lhrdbf_1160
.Lhrdbf_1159:
	comisd	.Lhrdbf_C10(%rip), %xmm0
	movb	$20, 1(%rcx)
	ja	.Lhrdbf_1161
	movsd	.Lhrdbf_C11(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_1161
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_1259
	addsd	.Lhrdbf_C12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rax
.Lhrdbf_1166:
	movq	%rax, 16(%rcx)
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1248
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1169:
	movb	$1, 56(%rcx)
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1248
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1161:
	movb	$1, 24(%rcx)
	xorl	%r8d, %r8d
	movsd	%xmm2, 32(%rcx)
	jmp	.Lhrdbf_1248
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1127:
	cmpl	%esi, %r10d
	je	.Lhrdbf_1123
	movabs	$9223372036854775807, %rbx
	movl	%r10d, %eax
	xorl	%ebp, %ebp
	movzbl	(%rdx,%rax), %r9d
	leal	-43(%r9), %eax
	testb	$-3, %al
	je	.Lhrdbf_1172
	jmp	.Lhrdbf_1131
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1123:
	xorl	%r8d, %r8d
.Lhrdbf_1121:
	popq	%rbx
	movl	%r8d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1253:
	xorl	%r8d, %r8d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1141:
	movzbl	(%rdx,%r8), %esi
	movl	%r8d, %edi
	cmpb	$32, %sil
	jne	.Lhrdbf_1260
	addq	$1, %r8
	cmpq	$10, %r8
	jne	.Lhrdbf_1141
	jmp	.Lhrdbf_1249
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1254:
	leaq	8(%rdx), %rsi
	movq	%rdx, %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1151:
	cmpb	$32, (%rax)
	jne	.Lhrdbf_1192
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.Lhrdbf_1151
	jmp	.Lhrdbf_1249
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1257:
	testl	%edx, %edx
	je	.Lhrdbf_1184
	movzbl	%r8b, %esi
	movl	$5, %r8d
	cmpl	%r12d, %esi
	jb	.Lhrdbf_1121
	leal	1(%r12), %eax
	jbe	.Lhrdbf_1135
	movabs	$922337203685477580, %rdi
	cmpq	%rdi, %r10
	jbe	.Lhrdbf_1136
	jmp	.Lhrdbf_1187
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1137:
	cmpq	%rdi, %r10
	ja	.Lhrdbf_1187
.Lhrdbf_1136:
	leaq	(%r10,%r10,4), %r10
	movl	%eax, %edx
	addl	$1, %eax
	addq	%r10, %r10
	cmpl	%edx, %esi
	jne	.Lhrdbf_1137
	testl	%ebp, %ebp
	jne	.Lhrdbf_1171
.Lhrdbf_1139:
	movq	%r10, %rax
.Lhrdbf_1140:
	movq	%rax, 16(%rcx)
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1121
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1187:
	movl	$4, %r8d
	jmp	.Lhrdbf_1121
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1184:
	movl	$5, %r8d
	jmp	.Lhrdbf_1121
.Lhrdbf_1255:
	movslq	(%rdx), %rax
	testb	%r8b, %r8b
	movl	$10, %edx
	movq	%rax, 16(%rcx)
	leal	11(%r8), %eax
	cmove	%edx, %eax
	xorl	%r8d, %r8d
	movb	%al, 1(%rcx)
	jmp	.Lhrdbf_1248
.Lhrdbf_1192:
	xorl	%edi, %edi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1150:
	movzbl	(%rdx), %eax
	leal	-48(%rax), %r8d
	cmpb	$9, %r8b
	ja	.Lhrdbf_1193
	leal	(%rdi,%rdi,4), %edi
	addq	$1, %rdx
	leal	-48(%rax,%rdi,2), %edi
	cmpq	%rsi, %rdx
	jne	.Lhrdbf_1150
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
	ja	.Lhrdbf_1248
	cmpl	$9999, %edi
	jbe	.Lhrdbf_1248
	testl	%r9d, %r9d
	je	.Lhrdbf_1248
	movzbl	hrdbf_local_days.1(%rdx), %r10d
	cmpl	$2, %eax
	je	.Lhrdbf_1261
.Lhrdbf_1152:
	movl	$5, %r8d
	cmpl	%r10d, %r9d
	ja	.Lhrdbf_1248
	movl	%edi, 40(%rcx)
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1248
.Lhrdbf_1260:
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1145
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1262:
	subl	$48, %esi
	leaq	(%r8,%r8,4), %r8
	addl	$1, %edi
	movslq	%esi, %rsi
	leaq	(%rsi,%r8,2), %r8
	cmpl	$10, %edi
	je	.Lhrdbf_1144
	movl	%edi, %esi
	movzbl	(%rdx,%rsi), %esi
.Lhrdbf_1145:
	leal	-48(%rsi), %r9d
	cmpb	$9, %r9b
	jbe	.Lhrdbf_1262
.Lhrdbf_1193:
	movl	$5, %r8d
	jmp	.Lhrdbf_1248
.Lhrdbf_1144:
	testq	%r8, %r8
	je	.Lhrdbf_1249
	movq	56(%rax), %rdx
	movq	%rdx, %rsi
	shrq	$9, %rsi
	cmpq	%rsi, %r8
	ja	.Lhrdbf_1249
	salq	$9, %r8
	cmpq	%r8, %rdx
	jbe	.Lhrdbf_1249
	movq	48(%rax), %rsi
	movq	%r8, %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1146:
	cmpb	$26, (%rsi,%rax)
	je	.Lhrdbf_1147
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_1146
.Lhrdbf_1147:
	addq	%r8, %rsi
	subq	%r8, %rax
	xorl	%r8d, %r8d
	movq	%rsi, 8(%rcx)
	movq	%rax, 64(%rcx)
	jmp	.Lhrdbf_1248
.Lhrdbf_1259:
	subsd	.Lhrdbf_C12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rax
	jmp	.Lhrdbf_1166
.Lhrdbf_1261:
	movl	$3518437209, %eax
	imulq	%rax, %rsi
	shrq	$45, %rsi
	testb	$3, %sil
	jne	.Lhrdbf_1152
	movl	$100, %r8d
	movl	%esi, %eax
	xorl	%edx, %edx
	divl	%r8d
	testl	%edx, %edx
	jne	.Lhrdbf_1153
	movl	$400, %r8d
	movl	%esi, %eax
	xorl	%edx, %edx
	divl	%r8d
	testl	%edx, %edx
	jne	.Lhrdbf_1152
.Lhrdbf_1153:
	addl	$1, %r10d
	jmp	.Lhrdbf_1152
.Lhrdbf_1135:
	testl	%ebp, %ebp
	je	.Lhrdbf_1139
	movl	$1, %edx
	movq	%r10, %rax
	salq	$63, %rdx
	cmpq	%rdx, %r10
	je	.Lhrdbf_1140
.Lhrdbf_1171:
	movq	%r10, %rax
	negq	%rax
	jmp	.Lhrdbf_1140
	.size	hrdbf_get, .-hrdbf_get
	.p2align 4
	.globl	hrdbf_deleted
	.type	hrdbf_deleted, @function
hrdbf_deleted:
.Lhrdbf_entry_hrdbf_deleted:
	endbr64
	cmpb	$0, 40(%rdi)
	movl	$6, %eax
	je	.Lhrdbf_1263
	movq	24(%rdi), %rax
	movl	16(%rdi), %ecx
	xorl	%edx, %edx
	cmpq	%rcx, %rax
	ja	.Lhrdbf_1265
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	(%rdi), %rax
	cmpb	$42, (%rax,%rdx)
	sete	%dl
.Lhrdbf_1265:
	movb	%dl, (%rsi)
	xorl	%eax, %eax
.Lhrdbf_1263:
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
	.section	.rodata
.Lhrdbf_C46:
	.string	"' has unsupported type '"
	.section	.rodata
	.align 8
.Lhrdbf_C47:
	.string	"' (only C/N/D/L/F/I/B/@/T, no memo)"
	.align 8
.Lhrdbf_C48:
	.string	"field widths exceed the 65535 record limit"
	.align 8
.Lhrdbf_C49:
	.string	"field descriptors not terminated by 0x0D"
	.section	.rodata
.Lhrdbf_C50:
	.string	"table declares no fields"
	.section	.rodata
	.align 8
.Lhrdbf_C51:
	.string	"field widths plus delete flag sum to "
	.section	.rodata
.Lhrdbf_C52:
	.string	" but header record length is "
	.section	.rodata
	.align 8
.Lhrdbf_C53:
	.string	"nonzero byte between field descriptors and header end"
	.section	.rodata
.Lhrdbf_C54:
	.string	"header record count "
.Lhrdbf_C55:
	.string	" exceeds the "
.Lhrdbf_C56:
	.string	" records physically present"
	.section	.rodata
	.align 8
.Lhrdbf_C57:
	.string	"unexpected trailing bytes after the last record (no 0x1A terminator)"
	.section	.rodata
.Lhrdbf_C58:
	.string	"record "
.Lhrdbf_C59:
	.string	" has delete flag 0x"
.Lhrdbf_C60:
	.string	" (expected space or '*')"
.Lhrdbf_C61:
	.string	" field '"
	.section	.rodata
	.align 8
.Lhrdbf_C62:
	.string	" (logical byte must be T/F/Y/N/?/space)"
	.section	.rodata
.Lhrdbf_C63:
	.string	" inside a deleted record"
.Lhrdbf_C64:
	.string	"duplicate field name '"
.Lhrdbf_C65:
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
	jbe	.Lhrdbf_1381
	movzbl	(%rsi), %eax
	movq	%rsi, %rbx
	movq	%rdx, %r12
	movq	%rcx, %r13
	cmpb	$3, %al
	je	.Lhrdbf_1271
	testq	%rcx, %rcx
	je	.Lhrdbf_1325
	cmpb	$-125, %al
	jne	.Lhrdbf_1325
.Lhrdbf_1271:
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
	jbe	.Lhrdbf_1273
	movzwl	%r14w, %eax
	movq	%rax, 8(%rsp)
	cmpq	%r12, %rax
	ja	.Lhrdbf_1273
	testl	%edi, %edi
	je	.Lhrdbf_1273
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
.Lhrdbf_1306:
	cmpb	$13, (%r9)
	je	.Lhrdbf_1382
	cmpq	32(%rsp), %r13
	je	.Lhrdbf_1383
	movzwl	hrdbf_open_tmp+36(%rip), %r14d
	cmpw	$2046, %r14w
	je	.Lhrdbf_1384
	leal	1(%r14), %edx
	movq	%r14, %r8
	movzwl	%r14w, %r15d
	xorl	%eax, %eax
	movw	%dx, hrdbf_open_tmp+36(%rip)
	salq	$4, %r8
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1281:
	movzbl	(%r9,%rax), %ecx
	movb	%cl, hrdbf_open_tmp+64(%r8,%rax)
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_1281
	movq	%r15, %rax
	salq	$4, %rax
	movzbl	hrdbf_open_tmp+64(%rax), %r11d
	testb	%r11b, %r11b
	je	.Lhrdbf_1282
	movzwl	%dx, %eax
	cmpw	$1, %dx
	jbe	.Lhrdbf_1283
	leal	-1(%rax), %r10d
	leaq	hrdbf_open_tmp+65(%r8), %rbx
	xorl	%esi, %esi
	salq	$4, %r10
	leaq	hrdbf_open_tmp+75(%r8), %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1284:
	movq	%rbx, %rax
	movl	%r11d, %edx
	jmp	.Lhrdbf_1287
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1386:
	movzbl	(%rax), %edx
	addq	$1, %rax
.Lhrdbf_1287:
	movq	%rax, %rcx
	subq	%r8, %rcx
	cmpb	%dl, -1(%rcx,%rsi)
	jne	.Lhrdbf_1385
	cmpq	%rdi, %rax
	jne	.Lhrdbf_1386
	movl	$.Lhrdbf_C64, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C65, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1268
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1273:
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
.Lhrdbf_1268:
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
.Lhrdbf_1385:
	addq	$16, %rsi
	cmpq	%r10, %rsi
	jne	.Lhrdbf_1284
.Lhrdbf_1283:
	movq	%r15, %rax
	movzbl	11(%r9), %ecx
	salq	$4, %rax
	leaq	hrdbf_open_tmp+64(%rax), %rdx
	movb	%cl, 11(%rdx)
	movzbl	16(%r9), %eax
	movb	%al, 12(%rdx)
	movzbl	17(%r9), %esi
	movw	%r12w, 14(%rdx)
	movb	%sil, 13(%rdx)
	testb	%al, %al
	je	.Lhrdbf_1387
	cmpb	$67, %cl
	je	.Lhrdbf_1388
	cmpb	$78, %cl
	je	.Lhrdbf_1389
	cmpb	$70, %cl
	je	.Lhrdbf_1390
	cmpb	$76, %cl
	je	.Lhrdbf_1391
	cmpb	$68, %cl
	je	.Lhrdbf_1392
	cmpq	$0, 40(%rsp)
	je	.Lhrdbf_1297
	cmpb	$77, %cl
	je	.Lhrdbf_1393
.Lhrdbf_1297:
	cmpb	$73, %cl
	je	.Lhrdbf_1394
	cmpb	$66, %cl
	je	.Lhrdbf_1395
	cmpb	$64, %cl
	je	.Lhrdbf_1330
	cmpb	$84, %cl
	jne	.Lhrdbf_1302
.Lhrdbf_1330:
	cmpb	$8, %al
	je	.Lhrdbf_1290
	movl	$.Lhrdbf_C44, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C45, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1268
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1381:
	movl	$.Lhrdbf_C15, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1268
.Lhrdbf_1325:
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
	jmp	.Lhrdbf_1268
.Lhrdbf_1388:
	testb	%sil, %sil
	jne	.Lhrdbf_1396
.Lhrdbf_1290:
	addl	%eax, %r12d
	cmpl	$65535, %r12d
	ja	.Lhrdbf_1397
	addq	$32, %r13
	addq	$32, %r9
	cmpq	%r13, 8(%rsp)
	ja	.Lhrdbf_1306
	movl	$.Lhrdbf_C49, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1268
.Lhrdbf_1391:
	cmpw	$1, 12(%rdx)
	je	.Lhrdbf_1290
	movl	$.Lhrdbf_C34, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C35, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1268
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1389:
	cmpb	%sil, %al
	jbe	.Lhrdbf_1326
	cmpb	$17, %sil
	jbe	.Lhrdbf_1290
.Lhrdbf_1326:
	movl	$.Lhrdbf_C29, %esi
.Lhrdbf_1380:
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
	jmp	.Lhrdbf_1268
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1390:
	cmpb	%sil, %al
	jbe	.Lhrdbf_1327
	cmpb	$17, %sil
	jbe	.Lhrdbf_1290
.Lhrdbf_1327:
	movl	$.Lhrdbf_C33, %esi
	jmp	.Lhrdbf_1380
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1392:
	cmpw	$8, 12(%rdx)
	je	.Lhrdbf_1290
	movl	$.Lhrdbf_C36, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C37, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1268
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1282:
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
	jmp	.Lhrdbf_1268
.Lhrdbf_1383:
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
	jmp	.Lhrdbf_1268
.Lhrdbf_1384:
	movl	$.Lhrdbf_C23, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$4, %eax
	jmp	.Lhrdbf_1268
.Lhrdbf_1382:
	movzwl	hrdbf_open_tmp+36(%rip), %r10d
	movl	%r12d, %ecx
	movq	%r13, %rax
	movzwl	48(%rsp), %r14d
	movq	56(%rsp), %rbx
	movq	64(%rsp), %r12
	movq	40(%rsp), %r13
	testw	%r10w, %r10w
	je	.Lhrdbf_1398
	addq	$1, %rax
	cmpl	%ecx, 24(%rsp)
	je	.Lhrdbf_1308
	jmp	.Lhrdbf_1399
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1309:
	addq	$1, %rax
	cmpb	$0, -1(%rbx,%rax)
	jne	.Lhrdbf_1400
.Lhrdbf_1308:
	cmpq	%rax, 8(%rsp)
	ja	.Lhrdbf_1309
	movl	%ecx, %r11d
	movq	%r12, %rax
	xorl	%edx, %edx
	subq	8(%rsp), %rax
	divq	%r11
	movl	16(%rsp), %r9d
	cmpq	%rax, %r9
	ja	.Lhrdbf_1401
	movq	%r9, %rax
	imulq	%r11, %rax
	addq	8(%rsp), %rax
	cmpq	%rax, %r12
	je	.Lhrdbf_1311
	movq	%r12, %rdx
	subq	%rax, %rdx
	cmpq	$1, %rdx
	jne	.Lhrdbf_1312
	cmpb	$26, (%rbx,%rax)
	je	.Lhrdbf_1311
.Lhrdbf_1312:
	movl	$.Lhrdbf_C57, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1268
.Lhrdbf_1393:
	cmpw	$10, 12(%rdx)
	je	.Lhrdbf_1290
	movl	$.Lhrdbf_C38, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C39, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1268
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1395:
	cmpb	$8, %al
	jne	.Lhrdbf_1329
	cmpb	$17, %sil
	jbe	.Lhrdbf_1290
.Lhrdbf_1329:
	movl	$.Lhrdbf_C42, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C43, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1268
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1394:
	leal	-4(%rax), %edx
	andl	$251, %edx
	jne	.Lhrdbf_1328
	cmpb	$17, %sil
	jbe	.Lhrdbf_1290
.Lhrdbf_1328:
	movl	$.Lhrdbf_C40, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C41, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1268
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1387:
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
	jmp	.Lhrdbf_1268
.Lhrdbf_1400:
	movl	$.Lhrdbf_C53, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1268
.Lhrdbf_1397:
	movl	$.Lhrdbf_C48, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$4, %eax
	jmp	.Lhrdbf_1268
.Lhrdbf_1396:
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
	jmp	.Lhrdbf_1268
.Lhrdbf_1399:
	movl	$.Lhrdbf_C51, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	%ecx, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C52, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzwl	hrdbf_open_tmp+34(%rip), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$1, %eax
	jmp	.Lhrdbf_1268
.Lhrdbf_1398:
	movl	$.Lhrdbf_C50, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1268
.Lhrdbf_1302:
	movl	$.Lhrdbf_C25, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	%rbp, %rdi
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C46, %esi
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
	movl	$.Lhrdbf_C47, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$3, %eax
	jmp	.Lhrdbf_1268
.Lhrdbf_1311:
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
	je	.Lhrdbf_1321
	movb	%cl, 40(%rsp)
	movl	%r10d, %r15d
	xchgq	%r11, %r13
	movq	%r12, %r10
	movq	%r9, %r12
	movq	%rbx, %r9
	movq	%r8, %rbx
	movq	%rbp, %r8
.Lhrdbf_1320:
	movq	24(%rsp), %rax
	addq	$1, %rbx
	movzbl	(%rax), %eax
	movb	%al, 8(%rsp)
	cmpb	$32, %al
	je	.Lhrdbf_1315
	cmpb	$42, %al
	jne	.Lhrdbf_1402
.Lhrdbf_1315:
	movl	$1, %esi
	movq	%rbx, hrdbf_open_tmp+24(%rip)
	movq	%rbx, %rbp
	movl	%esi, %ebx
	jmp	.Lhrdbf_1319
.Lhrdbf_1316:
	addl	$1, %ebx
	cmpl	32(%rsp), %ebx
	ja	.Lhrdbf_1403
.Lhrdbf_1319:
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
	je	.Lhrdbf_1316
	xchgq	%rbp, %r8
	movl	$.Lhrdbf_C58, %esi
	movl	%eax, (%rsp)
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	%r8, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C61, %esi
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
	je	.Lhrdbf_1404
.Lhrdbf_1318:
	cmpb	$42, 8(%rsp)
	jne	.Lhrdbf_1268
	movl	$.Lhrdbf_C63, %esi
	movq	%rbp, %rdi
	movl	%eax, (%rsp)
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	(%rsp), %eax
	jmp	.Lhrdbf_1268
.Lhrdbf_1403:
	addq	%r13, 24(%rsp)
	movq	%rbp, %rbx
	cmpq	%rbp, %r12
	jne	.Lhrdbf_1320
	movzbl	40(%rsp), %ecx
	movq	%r10, %r12
	movq	%r8, %rbp
	movq	%r9, %rbx
	movl	%r15d, %r10d
	movq	%r11, %r13
.Lhrdbf_1321:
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
.Lhrdbf_1314:
	cmpl	%ecx, %esi
	jbe	.Lhrdbf_1405
	leaq	-11(%rax), %rdx
.Lhrdbf_1322:
	movzbl	hrdbf_open_tmp(%rdx), %edi
	movb	%dil, 0(%rbp,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1322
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
	jmp	.Lhrdbf_1314
.Lhrdbf_1401:
	movl	$.Lhrdbf_C54, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	hrdbf_open_tmp+16(%rip), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C55, %esi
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
	movl	$.Lhrdbf_C56, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1268
.Lhrdbf_1405:
	movb	$1, 40(%rbp)
	xorl	%eax, %eax
	jmp	.Lhrdbf_1268
.Lhrdbf_1402:
	movq	%r8, %rdi
	movl	$.Lhrdbf_C58, %esi
	movq	%r8, %rbp
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	%r8, %rdi
	movq	%rbx, %rsi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C59, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzbl	8(%rsp), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dhex
	movl	$.Lhrdbf_C60, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$5, %eax
	jmp	.Lhrdbf_1268
.Lhrdbf_1404:
	movl	$.Lhrdbf_C62, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	(%rsp), %eax
	jmp	.Lhrdbf_1318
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
	jbe	.Lhrdbf_1427
	movl	$4, %eax
	cmpl	$17, %edx
	jne	.Lhrdbf_1409
.Lhrdbf_1427:
	cmpl	$12, %edx
	je	.Lhrdbf_1434
	cmpl	$5, %edx
	je	.Lhrdbf_1413
	shrq	$8, %rdi
	movl	$4, %eax
	jne	.Lhrdbf_1435
	xorl	%eax, %eax
	cmpl	$11, %edx
	jne	.Lhrdbf_1409
	movl	$4, %eax
	cmpq	$99991231, %rsi
	ja	.Lhrdbf_1409
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_1409
	movabs	$3777893186295716171, %rdx
	movq	%rsi, %rax
	mulq	%rdx
	movl	$4, %eax
	movq	%rdx, %rcx
	shrq	$11, %rcx
	leal	-1(%rcx), %edx
	cmpl	$9998, %edx
	ja	.Lhrdbf_1409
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
	je	.Lhrdbf_1426
	cmpl	$11, %edx
	ja	.Lhrdbf_1426
	movl	hrdbf_local_days.0(,%rdx,4), %eax
	cmpl	$2, %r8d
	je	.Lhrdbf_1436
.Lhrdbf_1415:
	cmpl	%esi, %eax
	setb	%al
	movzbl	%al, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1434:
	movq	%rdi, %rcx
	movl	$4, %eax
	shrq	$32, %rcx
	jne	.Lhrdbf_1409
	movq	%rdi, %rdx
	shrq	$16, %rdx
	jne	.Lhrdbf_1437
.Lhrdbf_1409:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1413:
	movabs	$-9223372036854775803, %rax
	cmpq	%rax, %rdi
	setne	%al
	shrq	$63, %rdi
	andl	%edi, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1437:
	testb	$-1, %dh
	jne	.Lhrdbf_1409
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
.Lhrdbf_1435:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1426:
	movl	$4, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1436:
	testb	$3, %cl
	jne	.Lhrdbf_1415
	imull	$-1030792151, %ecx, %ecx
	movl	%ecx, %edx
	rorl	$2, %edx
	cmpl	$42949672, %edx
	jbe	.Lhrdbf_1416
	addl	$1, %eax
	jmp	.Lhrdbf_1415
.Lhrdbf_1416:
	rorl	$4, %ecx
	cmpl	$10737419, %ecx
	adcl	$0, %eax
	jmp	.Lhrdbf_1415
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
	ja	.Lhrdbf_1438
	movzbl	hrdbf_local_CSWTCH.696(%rdx), %eax
.Lhrdbf_1438:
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
	jne	.Lhrdbf_1441
	movzbl	%r9b, %edx
	cmpb	$12, %r9b
	je	.Lhrdbf_1451
	testl	%edx, %edx
	je	.Lhrdbf_1444
	cmpl	$9, %edx
	je	.Lhrdbf_1444
	movl	$1, %eax
.Lhrdbf_1441:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1451:
	testl	$65280, %r9d
	jne	.Lhrdbf_1452
.Lhrdbf_1444:
	movq	%r10, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1452:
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
	jne	.Lhrdbf_1453
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1453
	movzbl	%r9b, %r13d
	movzbl	%r11b, %r12d
	cmpb	$11, %r9b
	jne	.Lhrdbf_1455
	cmpl	$11, %r12d
	jne	.Lhrdbf_1455
.Lhrdbf_1466:
	xorl	%edx, %edx
	cmpq	%rbp, %r10
	sete	%dl
	movl	%edx, (%rbx)
.Lhrdbf_1453:
	addq	$40, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1455:
	cmpl	$1, %r13d
	je	.Lhrdbf_1469
	cmpl	$1, %r12d
	je	.Lhrdbf_1469
	cmpl	$3, %r13d
	jne	.Lhrdbf_1458
	cmpl	$3, %r12d
	jne	.Lhrdbf_1458
	testq	%r10, %r10
	sete	%dl
	testq	%rbp, %rbp
	setne	%cl
	xorl	%ecx, %edx
	movzbl	%dl, %edx
	movl	%edx, (%rbx)
	jmp	.Lhrdbf_1453
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1469:
	xorl	%edx, %edx
	cmpl	%r13d, %r12d
	sete	%dl
	movl	%edx, (%rbx)
	jmp	.Lhrdbf_1453
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1458:
	movq	%r9, %rdi
	movq	%r10, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1462
	cmpl	$12, %r13d
	je	.Lhrdbf_1492
	testl	%r13d, %r13d
	je	.Lhrdbf_1461
	cmpl	$9, %r13d
	jne	.Lhrdbf_1462
.Lhrdbf_1461:
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1462
	cmpl	$12, %r12d
	je	.Lhrdbf_1493
	testl	%r12d, %r12d
	je	.Lhrdbf_1466
	cmpl	$9, %r12d
	je	.Lhrdbf_1466
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1462:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r10, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	je	.Lhrdbf_1494
.Lhrdbf_1468:
	movl	$1, %eax
	jmp	.Lhrdbf_1453
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1492:
	testl	$65280, %r9d
	je	.Lhrdbf_1461
	jmp	.Lhrdbf_1462
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1494:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbf_1468
	xorl	%edx, %edx
	movsd	16(%rsp), %xmm0
	ucomisd	24(%rsp), %xmm0
	setnp	%dl
	cmovne	%eax, %edx
	movl	%edx, (%rbx)
	jmp	.Lhrdbf_1453
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1493:
	testl	$65280, %r11d
	je	.Lhrdbf_1466
	jmp	.Lhrdbf_1462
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
	jne	.Lhrdbf_1495
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	je	.Lhrdbf_1516
.Lhrdbf_1495:
	addq	$40, %rsp
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1516:
	movq	%r9, %rdi
	movq	%r12, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1497
	movzbl	%r9b, %eax
	cmpb	$12, %r9b
	je	.Lhrdbf_1517
	testl	%eax, %eax
	je	.Lhrdbf_1499
	cmpl	$9, %eax
	je	.Lhrdbf_1499
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1497:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r12, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	je	.Lhrdbf_1518
.Lhrdbf_1505:
	addq	$40, %rsp
	movl	$1, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1518:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbf_1505
	movsd	16(%rsp), %xmm1
	movsd	24(%rsp), %xmm0
	movq	$-1, %rdx
	comisd	%xmm1, %xmm0
	ja	.Lhrdbf_1506
	xorl	%edx, %edx
	comisd	%xmm0, %xmm1
	seta	%dl
.Lhrdbf_1506:
	movq	%rdx, (%r11)
	jmp	.Lhrdbf_1495
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1517:
	testl	$65280, %r9d
	jne	.Lhrdbf_1497
.Lhrdbf_1499:
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1497
	movzbl	%r10b, %edx
	cmpb	$12, %r10b
	je	.Lhrdbf_1519
	testl	%edx, %edx
	je	.Lhrdbf_1502
	cmpl	$9, %edx
	jne	.Lhrdbf_1497
.Lhrdbf_1502:
	xorl	%edx, %edx
	cmpq	%rbp, %r12
	movq	$-1, %rcx
	setg	%dl
	cmovl	%rcx, %rdx
	movq	%rdx, (%r11)
	jmp	.Lhrdbf_1495
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1519:
	testl	$65280, %r10d
	je	.Lhrdbf_1502
	jmp	.Lhrdbf_1497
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
	jne	.Lhrdbf_1520
	movzbl	%r9b, %ecx
	cmpb	$17, %r9b
	ja	.Lhrdbf_1524
	movl	$1, %edx
	salq	%cl, %rdx
	testl	$137737, %edx
	jne	.Lhrdbf_1522
	cmpl	$1, %ecx
	je	.Lhrdbf_1525
.Lhrdbf_1524:
	movl	$1, %eax
.Lhrdbf_1520:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1522:
	xorl	%edx, %edx
	testq	%r10, %r10
	sete	%dl
	movl	%edx, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1525:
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
	jne	.Lhrdbf_1526
	movq	%r11, %rcx
	movzbl	%r10b, %eax
	cmpb	$11, %r10b
	je	.Lhrdbf_1573
	cmpl	$12, %eax
	jne	.Lhrdbf_1552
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
.Lhrdbf_1534:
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
	ja	.Lhrdbf_1534
	cmpl	%r12d, %r10d
	jb	.Lhrdbf_1574
	movl	$1, %esi
.Lhrdbf_1535:
	leal	1(%rsi,%r10), %eax
.Lhrdbf_1536:
	movq	%r11, %rdx
	shrq	$63, %rdx
	addl	%edx, %eax
	movl	%r14d, %edx
	cmpq	%rbx, %rdx
	ja	.Lhrdbf_1537
	movq	%rdx, 0(%rbp)
	cmpl	%r14d, %eax
	ja	.Lhrdbf_1575
	subl	%eax, %r14d
	je	.Lhrdbf_1545
	leal	-1(%r14), %edx
	movq	%r9, %rax
	leaq	1(%r9,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1544:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1544
.Lhrdbf_1545:
	testq	%r11, %r11
	jns	.Lhrdbf_1543
	movl	%r14d, %eax
	addl	$1, %r14d
	movb	$45, (%r9,%rax)
.Lhrdbf_1543:
	testl	%esi, %esi
	je	.Lhrdbf_1546
	leal	-1(%rsi,%r10), %eax
	leal	(%r14,%rax), %edi
	jmp	.Lhrdbf_1548
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1556:
	movl	%edx, %eax
.Lhrdbf_1548:
	movl	%edi, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%r12d, %eax
	jnb	.Lhrdbf_1547
	movl	%eax, %ecx
	movzbl	(%rsp,%rcx), %ecx
.Lhrdbf_1547:
	movb	%cl, (%r9,%rdx)
	leal	-1(%rax), %edx
	cmpl	%r10d, %eax
	jne	.Lhrdbf_1556
	addl	%esi, %r14d
.Lhrdbf_1546:
	testl	%r10d, %r10d
	je	.Lhrdbf_1526
	movl	%r14d, %eax
	leal	(%r14,%r10), %esi
	movb	$46, (%r9,%rax)
	leal	-1(%r10), %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1550:
	movl	%esi, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%r12d, %eax
	jnb	.Lhrdbf_1549
	movl	%eax, %ecx
	movzbl	(%rsp,%rcx), %ecx
.Lhrdbf_1549:
	movb	%cl, (%r9,%rdx)
	subl	$1, %eax
	jnb	.Lhrdbf_1550
.Lhrdbf_1526:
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
.Lhrdbf_1573:
	cmpq	$7, %rbx
	jbe	.Lhrdbf_1537
	movq	$8, 0(%rbp)
	testq	%r11, %r11
	jne	.Lhrdbf_1530
	movl	$36, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1532:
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
	jne	.Lhrdbf_1532
	jmp	.Lhrdbf_1526
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1552:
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
.Lhrdbf_1574:
	movl	%r12d, %esi
	subl	%r10d, %esi
	testl	%r10d, %r10d
	jne	.Lhrdbf_1535
	movl	%esi, %eax
	jmp	.Lhrdbf_1536
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1537:
	movl	$3, %r8d
	jmp	.Lhrdbf_1526
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1530:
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
	jmp	.Lhrdbf_1526
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1575:
	testl	%r14d, %r14d
	je	.Lhrdbf_1526
	leal	-1(%r14), %eax
	leaq	1(%r9,%rax), %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1540:
	movb	$42, (%r9)
	addq	$1, %r9
	cmpq	%r9, %rax
	jne	.Lhrdbf_1540
	jmp	.Lhrdbf_1526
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
	jne	.Lhrdbf_1576
	movq	%r12, %rdi
	movq	%r13, %rsi
	call .Lhrdbf_entry_hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1576
	leal	-43(%rbx), %eax
	movq	%r9, %r14
	andl	$-3, %eax
	movl	%eax, %r15d
	je	.Lhrdbf_1616
	cmpl	$42, %ebx
	je	.Lhrdbf_1616
	cmpl	$47, %ebx
	je	.Lhrdbf_1591
	cmpl	$37, %ebx
	je	.Lhrdbf_1618
	movl	$1, %r10d
	cmpl	$94, %ebx
	je	.Lhrdbf_1618
.Lhrdbf_1576:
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
.Lhrdbf_1616:
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1591
	movzbl	%r11b, %eax
	cmpb	$12, %r11b
	je	.Lhrdbf_1639
	testl	%eax, %eax
	je	.Lhrdbf_1582
	cmpl	$9, %eax
	je	.Lhrdbf_1582
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1591:
	leaq	16(%rsp), %rcx
	leaq	32(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1576
	leaq	24(%rsp), %rcx
	leaq	40(%rsp), %rdx
	movq	%r12, %rdi
	movq	%r13, %rsi
	call .Lhrdbf_entry_hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1576
	movsd	40(%rsp), %xmm1
	cmpl	$43, %ebx
	je	.Lhrdbf_1640
	testl	%r15d, %r15d
	je	.Lhrdbf_1641
	cmpl	$42, %ebx
	je	.Lhrdbf_1642
	ucomisd	.Lhrdbf_C9(%rip), %xmm1
	jp	.Lhrdbf_1617
	je	.Lhrdbf_1611
.Lhrdbf_1617:
	movsd	32(%rsp), %xmm0
	movl	$517, %eax
	divsd	%xmm1, %xmm0
.Lhrdbf_1594:
	movq	%rax, (%r14)
	movsd	%xmm0, 8(%r14)
	jmp	.Lhrdbf_1576
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1639:
	testl	$65280, %r11d
	jne	.Lhrdbf_1591
.Lhrdbf_1582:
	movq	%r12, %rdi
	movq	%r13, %rsi
	call .Lhrdbf_entry_hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1591
	movzbl	%r12b, %eax
	cmpb	$12, %r12b
	je	.Lhrdbf_1643
	testl	%eax, %eax
	je	.Lhrdbf_1585
	cmpl	$9, %eax
	jne	.Lhrdbf_1591
.Lhrdbf_1585:
	movq	$0, (%r14)
	cmpl	$43, %ebx
	je	.Lhrdbf_1644
	testl	%r15d, %r15d
	je	.Lhrdbf_1645
	imulq	%rbp, %r13
	movq	%r13, 8(%r14)
	jmp	.Lhrdbf_1576
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1618:
	movq	%rsp, %rcx
	leaq	8(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1576
	leaq	4(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r12, %rdi
	movq	%r13, %rsi
	call .Lhrdbf_entry_hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1576
	movsd	16(%rsp), %xmm0
	cmpl	$37, %ebx
	jne	.Lhrdbf_1600
	ucomisd	.Lhrdbf_C9(%rip), %xmm0
	jp	.Lhrdbf_1601
	jne	.Lhrdbf_1601
	movq	$0, (%r14)
	movq	$0, 8(%r14)
	jmp	.Lhrdbf_1576
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1643:
	testl	$65280, %r12d
	je	.Lhrdbf_1585
	jmp	.Lhrdbf_1591
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1642:
	movl	$255, %edx
	movl	24(%rsp), %eax
	addl	16(%rsp), %eax
	cmpl	%edx, %eax
	movsd	32(%rsp), %xmm0
	cmova	%rdx, %rax
	mulsd	%xmm1, %xmm0
	salq	$8, %rax
	orq	$5, %rax
	jmp	.Lhrdbf_1594
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1611:
	movl	$5, %r10d
	jmp	.Lhrdbf_1576
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1640:
	addsd	32(%rsp), %xmm1
	movapd	%xmm1, %xmm0
.Lhrdbf_1637:
	movl	24(%rsp), %eax
	movl	16(%rsp), %edx
	cmpl	%edx, %eax
	cmovb	%rdx, %rax
	salq	$8, %rax
	orq	$5, %rax
	jmp	.Lhrdbf_1594
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1641:
	movsd	32(%rsp), %xmm0
	subsd	%xmm1, %xmm0
	jmp	.Lhrdbf_1637
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1644:
	addq	%rbp, %r13
	movq	%r13, 8(%r14)
	jmp	.Lhrdbf_1576
.Lhrdbf_1600:
	movsd	8(%rsp), %xmm1
	movq	%xmm0, %rcx
	movabs	$9223372036854775807, %rax
	movq	%xmm1, %rsi
	movq	%xmm1, %rdx
	andq	%rax, %rsi
	andq	%rcx, %rax
	testq	%rdx, %rdx
	js	.Lhrdbf_1646
	testq	%rsi, %rsi
	jne	.Lhrdbf_1610
.Lhrdbf_1605:
	movabs	$4607182418800017408, %rdx
	testq	%rax, %rax
	je	.Lhrdbf_1603
	testq	%rcx, %rcx
	movl	$0, %edx
	movabs	$9218868437227405312, %rax
	cmovs	%rax, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1603:
	movq	$517, (%r14)
	movq	%rdx, 8(%r14)
	jmp	.Lhrdbf_1576
.Lhrdbf_1645:
	subq	%r13, %rbp
	xorl	%r10d, %r10d
	movq	%rbp, 8(%r14)
	jmp	.Lhrdbf_1576
.Lhrdbf_1601:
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
	jmp	.Lhrdbf_1603
.Lhrdbf_1646:
	testq	%rsi, %rsi
	je	.Lhrdbf_1605
	movabs	$4841369599423283199, %rdx
	movq	%rax, %xmm2
	cmpq	%rdx, %rax
	ja	.Lhrdbf_1606
	cvttsd2siq	%xmm2, %rdx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rdx, %xmm1
	ucomisd	%xmm2, %xmm1
	jp	.Lhrdbf_1613
	je	.Lhrdbf_1606
.Lhrdbf_1613:
	movl	$4095, %edx
	salq	$51, %rdx
	jmp	.Lhrdbf_1603
.Lhrdbf_1610:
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
	jmp	.Lhrdbf_1603
.Lhrdbf_1606:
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
	ja	.Lhrdbf_1638
	cvttsd2siq	%xmm2, %rax
	testb	$1, %al
	je	.Lhrdbf_1638
	pxor	%xmm0, %xmm0
	subsd	%xmm1, %xmm0
	movq	%xmm0, %rdx
	jmp	.Lhrdbf_1603
.Lhrdbf_1638:
	movq	%xmm1, %rdx
	jmp	.Lhrdbf_1603
	.size	hrv_arith, .-hrv_arith
	.section	.rodata
.Lhrdbf_C67:
	.string	"DBF unknown value error"
	.text
	.p2align 4
	.globl	hrv_error_name
	.type	hrv_error_name, @function
hrv_error_name:
.Lhrdbf_entry_hrv_error_name:
	endbr64
	movl	$.Lhrdbf_C67, %eax
	cmpl	$5, %edi
	ja	.Lhrdbf_1647
	movl	%edi, %edi
	movq	hrdbf_local_CSWTCH.723(,%rdi,8), %rax
.Lhrdbf_1647:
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
	ja	.Lhrdbf_1653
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
	je	.Lhrdbf_1653
	movabs	$4503599627370495, %rcx
	andq	%rcx, %rax
	testq	%rdx, %rdx
	je	.Lhrdbf_1748
	btsq	$52, %rax
	subl	$1075, %edx
	movl	$2, %edi
	movl	%eax, %ecx
	movslq	%edx, %r9
	shrq	$32, %rax
.Lhrdbf_1657:
	movl	%ecx, 224(%rsp)
	leaq	224(%rsp), %r14
	movl	%eax, 228(%rsp)
	movl	%edi, 512(%rsp)
	testl	%ebx, %ebx
	je	.Lhrdbf_1664
	xorl	%r10d, %r10d
	xorl	%r8d, %r8d
	leaq	224(%rsp), %r14
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1663:
	leal	-1(%rdi), %eax
	movq	%r14, %rdx
	leaq	228(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1665:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rdx, %rsi
	jne	.Lhrdbf_1665
	testq	%rax, %rax
	je	.Lhrdbf_1666
	movl	%edi, %edx
	movl	$1, %r10d
	addl	$1, %edi
	movl	%eax, 224(%rsp,%rdx,4)
.Lhrdbf_1666:
	addl	$1, %r8d
	cmpl	%r8d, %ebx
	jne	.Lhrdbf_1663
	testb	%r10b, %r10b
	je	.Lhrdbf_1664
	movl	%edi, 512(%rsp)
.Lhrdbf_1664:
	movl	%ebx, %esi
	addq	%r9, %rsi
	js	.Lhrdbf_1669
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	movl	512(%rsp), %r10d
.Lhrdbf_1670:
	xorl	%r12d, %r12d
	jmp	.Lhrdbf_1676
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1677:
	cmpq	$48, %r12
	je	.Lhrdbf_1749
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_divmod_1e9
	movl	512(%rsp), %r10d
	movl	%eax, 32(%rsp,%r12,4)
	addq	$1, %r12
.Lhrdbf_1676:
	movl	%r12d, %r13d
	cmpl	$1, %r10d
	jne	.Lhrdbf_1677
	movl	224(%rsp), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_1677
	testl	%r12d, %r12d
	jne	.Lhrdbf_1750
	movl	$0, 32(%rsp)
	movl	$48, %edx
	movb	$48, 22(%rsp)
.Lhrdbf_1682:
	leal	-1(%r10), %eax
	leaq	528(%rsp), %r14
	movq	%rax, %r11
	leaq	529(%rsp,%rax), %rcx
	leal	-1(%r10,%r14), %esi
	movq	%r14, %rax
	jmp	.Lhrdbf_1685
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1751:
	movl	%esi, %edx
	subl	%eax, %edx
	movzbl	22(%rsp,%rdx), %edx
.Lhrdbf_1685:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_1751
	testl	%r13d, %r13d
	je	.Lhrdbf_1686
	leaq	32(%rsp), %r15
	leal	-1(%r13), %eax
	movl	$3435973837, %r9d
	leaq	(%r15,%rax,4), %r12
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1688:
	movl	%r11d, %edi
	movl	(%r12), %edx
	addl	$9, %r11d
	movl	%r11d, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1687:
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
	jne	.Lhrdbf_1687
	leaq	-4(%r12), %rax
	cmpq	%r12, %r15
	je	.Lhrdbf_1752
	movq	%rax, %r12
	jmp	.Lhrdbf_1688
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1653:
	xorl	%eax, %eax
.Lhrdbf_1650:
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
.Lhrdbf_1748:
	testq	%rax, %rax
	jne	.Lhrdbf_1753
	cmpq	$0, 8(%rsp)
	jne	.Lhrdbf_1754
	xorl	%edx, %edx
.Lhrdbf_1658:
	testl	%ebx, %ebx
	je	.Lhrdbf_1659
	leal	2(%rdx,%rbx), %esi
	cmpl	4(%rsp), %esi
	ja	.Lhrdbf_1653
	movl	%edx, %eax
	movb	$48, 0(%rbp,%rax)
	leal	2(%rdx), %eax
	addl	$1, %edx
	movb	$46, 0(%rbp,%rdx)
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1661:
	movl	%edx, %ecx
	addl	$1, %edx
	movb	$48, 0(%rbp,%rcx)
	cmpl	%edx, %esi
	jne	.Lhrdbf_1661
	addl	%ebx, %eax
	jmp	.Lhrdbf_1650
.Lhrdbf_1754:
	movl	4(%rsp), %edx
	testl	%edx, %edx
	je	.Lhrdbf_1653
	movb	$45, 0(%rbp)
	movl	$1, %edx
	jmp	.Lhrdbf_1658
.Lhrdbf_1669:
	negl	%esi
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shr_round
	movl	512(%rsp), %r10d
	cmpl	$3, %eax
	je	.Lhrdbf_1755
	cmpl	$2, %eax
	jne	.Lhrdbf_1670
	movl	224(%rsp), %ecx
	movl	%ecx, %edx
	andl	$1, %edx
	je	.Lhrdbf_1670
	testl	%r10d, %r10d
	je	.Lhrdbf_1703
.Lhrdbf_1673:
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.Lhrdbf_1675
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1756:
	movl	(%r14,%rdx,4), %ecx
.Lhrdbf_1675:
	addq	%rcx, %rax
	movl	%eax, (%r14,%rdx,4)
	addq	$1, %rdx
	shrq	$32, %rax
	cmpl	%edx, %r10d
	ja	.Lhrdbf_1756
	testq	%rax, %rax
	je	.Lhrdbf_1670
	movl	%r10d, %eax
	addl	$1, %r10d
.Lhrdbf_1672:
	movl	%r10d, 512(%rsp)
	movl	$1, 224(%rsp,%rax,4)
	jmp	.Lhrdbf_1670
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1752:
	leal	0(%r13,%r13,8), %eax
	addl	%eax, %r10d
.Lhrdbf_1686:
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
	ja	.Lhrdbf_1653
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	.Lhrdbf_1691
	movb	$45, 0(%rbp)
	movl	$1, %edx
.Lhrdbf_1691:
	cmpl	%r10d, %ebx
	jnb	.Lhrdbf_1692
	testl	%eax, %eax
	je	.Lhrdbf_1708
	addl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1694:
	movzbl	(%r14), %esi
	movl	%edx, %ecx
	addl	$1, %edx
	addq	$1, %r14
	movb	%sil, 0(%rbp,%rcx)
	cmpl	%eax, %edx
	jne	.Lhrdbf_1694
.Lhrdbf_1693:
	testl	%ebx, %ebx
	je	.Lhrdbf_1650
.Lhrdbf_1695:
	cmpl	%r10d, %ebx
	movl	%r10d, %edi
	leal	1(%rax), %edx
	movl	%eax, %ecx
	cmovbe	%ebx, %edi
	movb	$46, 0(%rbp,%rcx)
	subl	%edi, %ebx
	je	.Lhrdbf_1696
	leal	1(%rbx,%rax), %esi
	movl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1697:
	movl	%eax, %ecx
	addl	$1, %eax
	movb	$48, 0(%rbp,%rcx)
	cmpl	%esi, %eax
	jne	.Lhrdbf_1697
	addl	%ebx, %edx
.Lhrdbf_1696:
	subl	%edi, %r10d
	leal	(%rdi,%rdx), %eax
	subl	%edx, %r10d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1698:
	leal	(%r10,%rdx), %esi
	movl	%edx, %ecx
	addl	$1, %edx
	movzbl	528(%rsp,%rsi), %esi
	movb	%sil, 0(%rbp,%rcx)
	cmpl	%eax, %edx
	jne	.Lhrdbf_1698
	jmp	.Lhrdbf_1650
.Lhrdbf_1749:
	movl	220(%rsp), %ecx
	movl	$47, %r13d
.Lhrdbf_1680:
	movl	$1, %esi
	movl	$3435973837, %r8d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1683:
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
	ja	.Lhrdbf_1683
	jmp	.Lhrdbf_1682
.Lhrdbf_1753:
	movl	%eax, %ecx
	shrq	$32, %rax
	movl	$0, %edx
	movq	$-1074, %r9
	cmpq	$1, %rax
	sbbl	%edi, %edi
	addl	$2, %edi
	testq	%rax, %rax
	cmove	%edx, %eax
	jmp	.Lhrdbf_1657
.Lhrdbf_1659:
	leal	1(%rdx), %eax
	cmpl	4(%rsp), %eax
	ja	.Lhrdbf_1653
	movb	$48, 0(%rbp,%rdx)
	jmp	.Lhrdbf_1650
.Lhrdbf_1692:
	movb	$48, 0(%rbp,%rdx)
	leal	1(%rdx), %eax
	jmp	.Lhrdbf_1695
.Lhrdbf_1755:
	testl	%r10d, %r10d
	je	.Lhrdbf_1702
	movl	224(%rsp), %ecx
	jmp	.Lhrdbf_1673
.Lhrdbf_1708:
	movl	%edx, %eax
	jmp	.Lhrdbf_1693
.Lhrdbf_1703:
	xorl	%eax, %eax
	movl	%edx, %r10d
	jmp	.Lhrdbf_1672
.Lhrdbf_1702:
	xorl	%eax, %eax
	movl	$1, %r10d
	jmp	.Lhrdbf_1672
.Lhrdbf_1750:
	leal	-1(%r12), %eax
	movl	32(%rsp,%rax,4), %ecx
	movq	%rax, %r13
	jmp	.Lhrdbf_1680
	.size	hrdbf_fmt_fixed, .-hrdbf_fmt_fixed
	.p2align 4
	.globl	hrdbf_fmt_harbour
	.type	hrdbf_fmt_harbour, @function
hrdbf_fmt_harbour:
.Lhrdbf_entry_hrdbf_fmt_harbour:
	endbr64
	cmpl	$32, %edx
	ja	.Lhrdbf_1758
	jmp .Lhrdbf_entry_hrdbf_fmt_harbour.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1758:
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
	jne	.Lhrdbf_1759
	movzwl	14(%rsi), %eax
	addq	%rax, %rdi
	movzbl	12(%rsi), %eax
	cmpq	%rcx, %rax
	cmovbe	%rax, %rcx
	testq	%rcx, %rcx
	je	.Lhrdbf_1761
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1762:
	movzbl	(%rdx,%rax), %r8d
	movb	%r8b, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_1762
	movzbl	12(%rsi), %eax
.Lhrdbf_1761:
	cmpq	%rcx, %rax
	jbe	.Lhrdbf_1764
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1763:
	movb	$32, (%rdi,%rcx)
	movzbl	12(%rsi), %eax
	addq	$1, %rcx
	cmpq	%rcx, %rax
	ja	.Lhrdbf_1763
.Lhrdbf_1764:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1759:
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
	jne	.Lhrdbf_1772
	movzbl	13(%r9), %r14d
	movl	$4, %eax
	cmpb	$17, %r14b
	ja	.Lhrdbf_1772
	movzbl	12(%r9), %r12d
	cmpl	$17, %ecx
	ja	.Lhrdbf_1799
	cmpb	%r12b, %r14b
	jnb	.Lhrdbf_1799
	movq	%rdi, %r11
	movq	%rdx, %rsi
	xorl	%r8d, %r8d
	testq	%rdx, %rdx
	jns	.Lhrdbf_1774
	negq	%rsi
	movl	$1, %r8d
.Lhrdbf_1774:
	movzbl	%r14b, %r13d
	cmpl	%ecx, %r13d
	jb	.Lhrdbf_1827
	jbe	.Lhrdbf_1778
	movl	%r13d, %edi
	subl	%ecx, %edi
	je	.Lhrdbf_1778
	movabs	$1844674407370955161, %rdx
	cmpq	%rdx, %rsi
	ja	.Lhrdbf_1779
	xorl	%eax, %eax
	jmp	.Lhrdbf_1780
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1782:
	cmpq	%rdx, %rsi
	ja	.Lhrdbf_1779
.Lhrdbf_1780:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%eax, %edi
	jne	.Lhrdbf_1782
	jmp	.Lhrdbf_1778
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1799:
	movl	$4, %eax
.Lhrdbf_1772:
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
.Lhrdbf_1827:
	subl	%r13d, %ecx
	je	.Lhrdbf_1776
	movl	$1, %edi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1777:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%eax, %ecx
	jne	.Lhrdbf_1777
	movq	%rsi, %rax
	xorl	%edx, %edx
	divq	%rdi
	shrq $1, %rdi
	movq	%rax, %rsi
	cmpq	%rdx, %rdi
	ja	.Lhrdbf_1778
.Lhrdbf_1776:
	addq	$1, %rsi
.Lhrdbf_1778:
	movabs	$-3689348814741910323, %rbx
	movq	%rsp, %rdi
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1783:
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
	ja	.Lhrdbf_1783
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
	jb	.Lhrdbf_1828
	testl	%r8d, %r8d
	je	.Lhrdbf_1789
	movb	$45, 48(%rsp)
.Lhrdbf_1789:
	cmpl	%ecx, %r13d
	jnb	.Lhrdbf_1790
	testl	%ebx, %ebx
	je	.Lhrdbf_1803
	movl	%edx, %r9d
	addl	%r8d, %r10d
	jmp	.Lhrdbf_1792
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1829:
	movl	%r10d, %eax
	movl	%esi, %r8d
	subl	%esi, %eax
	movzbl	(%rsp,%rax), %eax
.Lhrdbf_1792:
	leal	1(%r8), %esi
	movl	%r8d, %r8d
	movb	%al, 48(%rsp,%r8)
	cmpl	%esi, %edx
	jne	.Lhrdbf_1829
.Lhrdbf_1791:
	testb	%r14b, %r14b
	je	.Lhrdbf_1793
	cmpl	%ecx, %r13d
	movl	%r9d, %edx
	leal	1(%r9), %eax
	cmovbe	%r13d, %ecx
	movb	$46, 48(%rsp,%rdx)
	subl	%ecx, %r13d
	je	.Lhrdbf_1794
	leal	1(%r9,%r13), %edi
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1795:
	movl	%edx, %esi
	addl	$1, %edx
	movb	$48, 48(%rsp,%rsi)
	cmpl	%edx, %edi
	jne	.Lhrdbf_1795
	addl	%r13d, %eax
.Lhrdbf_1794:
	leal	(%rcx,%rax), %r9d
	leal	-1(%rcx,%rax), %esi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1796:
	movl	%esi, %ecx
	movl	%eax, %edx
	subl	%eax, %ecx
	addl	$1, %eax
	movzbl	(%rsp,%rcx), %ecx
	movb	%cl, 48(%rsp,%rdx)
	cmpl	%eax, %r9d
	jne	.Lhrdbf_1796
.Lhrdbf_1793:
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
.Lhrdbf_1828:
	xorl	%eax, %eax
	leaq	(%r11,%r15), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1787:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %edi
	ja	.Lhrdbf_1787
	xorl	%eax, %eax
.Lhrdbf_1830:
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
.Lhrdbf_1790:
	leal	1(%r8), %r9d
	movl	%r8d, %r8d
	movb	$48, 48(%rsp,%r8)
	jmp	.Lhrdbf_1791
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1779:
	movzwl	14(%r9), %edx
	xorl	%eax, %eax
	addq	%r11, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1781:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %r12d
	ja	.Lhrdbf_1781
	xorl	%eax, %eax
	jmp	.Lhrdbf_1830
.Lhrdbf_1803:
	movl	%r8d, %r9d
	jmp	.Lhrdbf_1791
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
	jne	.Lhrdbf_1839
	pushq	%rbp
	movl	$4, %eax
	pushq	%rbx
	movq	%rsi, %rbx
	subq	$408, %rsp
	movzbl	13(%rsi), %edx
	cmpb	$17, %dl
	ja	.Lhrdbf_1831
	cmpb	12(%rsi), %dl
	jnb	.Lhrdbf_1831
	movq	%rdi, %rbp
	movl	$400, %esi
	movq	%rsp, %rdi
	call .Lhrdbf_entry_hrdbf_fmt_harbour.part.0
	movl	%eax, %r9d
	movl	$5, %eax
	testl	%r9d, %r9d
	je	.Lhrdbf_1831
	movzwl	14(%rbx), %ecx
	movzbl	12(%rbx), %edx
	movq	%rsp, %r8
	movq	%rbp, %rdi
	movzbl	11(%rbx), %esi
	call .Lhrdbf_entry_hrdbf_local_put_number.isra.0
.Lhrdbf_1831:
	addq	$408, %rsp
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1839:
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
	jne	.Lhrdbf_1842
	movzwl	14(%rsi), %eax
	addq	%rdi, %rax
	testl	%edx, %edx
	je	.Lhrdbf_1857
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
	ja	.Lhrdbf_1842
	cmpl	$9999, %ecx
	jbe	.Lhrdbf_1842
	testl	%edi, %edi
	je	.Lhrdbf_1842
	leal	-2(%rdx), %ecx
	movl	$31, %r10d
	cmpl	$9, %ecx
	jbe	.Lhrdbf_1858
.Lhrdbf_1846:
	movl	$3518437209, %esi
	imulq	%r9, %rsi
	shrq	$45, %rsi
	cmpl	$2, %edx
	je	.Lhrdbf_1859
.Lhrdbf_1847:
	movl	$5, %r8d
	cmpl	%edi, %r10d
	jb	.Lhrdbf_1842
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
.Lhrdbf_1842:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1857:
	leaq	8(%rax), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1845:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1845
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1842
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1858:
	movl	hrdbf_local_CSWTCH.732(,%rcx,4), %r10d
	jmp	.Lhrdbf_1846
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1859:
	testb	$3, %sil
	jne	.Lhrdbf_1847
	imull	$-1030792151, %esi, %ecx
	movl	%ecx, %r8d
	rorl	$2, %r8d
	cmpl	$42949672, %r8d
	ja	.Lhrdbf_1848
	rorl	$4, %ecx
	cmpl	$10737418, %ecx
	ja	.Lhrdbf_1847
.Lhrdbf_1848:
	addl	$1, %r10d
	jmp	.Lhrdbf_1847
	.size	hrdbf_write_date, .-hrdbf_write_date
	.p2align 4
	.globl	hrdbf_write_logical
	.type	hrdbf_write_logical, @function
hrdbf_write_logical:
.Lhrdbf_entry_hrdbf_write_logical:
	endbr64
	cmpb	$76, 11(%rsi)
	movl	$3, %eax
	jne	.Lhrdbf_1860
	cmpb	$1, %dl
	movzwl	14(%rsi), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rdi,%rdx)
	xorl	%eax, %eax
.Lhrdbf_1860:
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
	je	.Lhrdbf_1866
	cmpb	$78, %al
	je	.Lhrdbf_1866
	subl	$64, %eax
	cmpb	$20, %al
	ja	.Lhrdbf_1874
	movl	$1053269, %ecx
	btq	%rax, %rcx
	jc	.Lhrdbf_1873
.Lhrdbf_1874:
	movl	$3, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1866:
	subl	$64, %eax
	movl	$32, %ecx
	cmpb	$20, %al
	jbe	.Lhrdbf_1873
.Lhrdbf_1869:
	movzbl	12(%rsi), %esi
	testl	%esi, %esi
	je	.Lhrdbf_1872
	leaq	(%rdi,%rdx), %rax
	subl	$1, %esi
	leaq	1(%rdi,%rdx), %rdx
	addq	%rsi, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1871:
	movb	%cl, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1871
.Lhrdbf_1872:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1873:
	movzbl	%al, %eax
	movzbl	hrdbf_local_CSWTCH.735(,%rax,4), %ecx
	jmp	.Lhrdbf_1869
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
	je	.Lhrdbf_1888
	movl	$3, %r8d
	cmpb	$84, %al
	jne	.Lhrdbf_1883
.Lhrdbf_1888:
	movq	%rdi, %rax
	leaq	4(%rdi), %rsi
.Lhrdbf_1886:
	movb	%cl, (%rax)
	addq	$1, %rax
	shrq	$8, %rcx
	cmpq	%rsi, %rax
	jne	.Lhrdbf_1886
	movl	%edx, 4(%rdi)
	xorl	%r8d, %r8d
.Lhrdbf_1883:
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
	jne	.Lhrdbf_1893
	cmpb	$8, 12(%rsi)
	jne	.Lhrdbf_1893
	movzwl	14(%rsi), %ecx
	xorl	%eax, %eax
	leaq	(%rdi,%rcx), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1895:
	leal	0(,%rax,8), %ecx
	movq	%rdx, %rdi
	shrq	%cl, %rdi
	movb	%dil, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbf_1895
	xorl	%eax, %eax
.Lhrdbf_1893:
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
	jne	.Lhrdbf_1899
	cmpb	$8, 12(%r9)
	jne	.Lhrdbf_1899
	movl	$4, %eax
	cmpl	$17, %ecx
	ja	.Lhrdbf_1899
	movzbl	13(%r9), %edi
	cmpl	%edi, %ecx
	ja	.Lhrdbf_1901
	subl	%ecx, %edi
	je	.Lhrdbf_1902
	movabs	$922337203685477580, %rcx
	movabs	$1844674407370955160, %r10
	leaq	(%rdx,%rcx), %rdx
	cmpq	%r10, %rdx
	ja	.Lhrdbf_1899
	xorl	%eax, %eax
	jmp	.Lhrdbf_1903
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1908:
	leaq	(%rsi,%rcx), %rdx
	cmpq	%r10, %rdx
	ja	.Lhrdbf_1917
.Lhrdbf_1903:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%edi, %eax
	jne	.Lhrdbf_1908
.Lhrdbf_1902:
	movzwl	14(%r9), %edx
	leaq	(%r8,%rdx), %rax
	leaq	8(%r8,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1909:
	movb	%sil, (%rax)
	addq	$1, %rax
	shrq	$8, %rsi
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1909
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1917:
	movl	$4, %eax
.Lhrdbf_1899:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1901:
	subl	%edi, %ecx
	je	.Lhrdbf_1915
	xorl	%eax, %eax
	movl	$1, %edi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1905:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%ecx, %eax
	jne	.Lhrdbf_1905
	movq	%rsi, %rax
	cqto
	idivq	%rdi
	movq	%rdx, %rcx
	negq	%rcx
	cmovs	%rdx, %rcx
	addq	%rcx, %rcx
	cmpq	%rcx, %rdi
	jg	.Lhrdbf_1904
	sarq	$63, %rsi
	orq	$1, %rsi
	addq	%rsi, %rax
.Lhrdbf_1904:
	movzwl	14(%r9), %ecx
	leaq	(%r8,%rcx), %rdx
	leaq	8(%r8,%rcx), %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1907:
	movb	%al, (%rdx)
	addq	$1, %rdx
	shrq	$8, %rax
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_1907
	xorl	%eax, %eax
	ret
.Lhrdbf_1915:
	movq	%rdx, %rax
	jmp	.Lhrdbf_1904
	.size	hrdbf_write_int64_scaled, .-hrdbf_write_int64_scaled
	.p2align 4
	.globl	hrdbf_write_int64_double
	.type	hrdbf_write_int64_double, @function
hrdbf_write_int64_double:
.Lhrdbf_entry_hrdbf_write_int64_double:
	endbr64
	cmpb	$73, 11(%rsi)
	movl	$3, %eax
	jne	.Lhrdbf_1924
	cmpb	$8, 12(%rsi)
	jne	.Lhrdbf_1924
	movzbl	13(%rsi), %edx
	testl	%edx, %edx
	je	.Lhrdbf_1926
	movsd	.Lhrdbf_C0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1927:
	mulsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%edx, %eax
	jne	.Lhrdbf_1927
.Lhrdbf_1926:
	comisd	.Lhrdbf_C68(%rip), %xmm0
	movl	$4, %eax
	ja	.Lhrdbf_1924
	movsd	.Lhrdbf_C69(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_1924
	cvttsd2siq	%xmm0, %rdx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rdx, %xmm1
	subsd	%xmm1, %xmm0
	comisd	.Lhrdbf_C12(%rip), %xmm0
	jnb	.Lhrdbf_1945
	movsd	.Lhrdbf_C70(%rip), %xmm1
	comisd	%xmm0, %xmm1
	adcq	$-1, %rdx
.Lhrdbf_1930:
	movzwl	14(%rsi), %ecx
	leaq	(%rdi,%rcx), %rax
	leaq	8(%rdi,%rcx), %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1932:
	movb	%dl, (%rax)
	addq	$1, %rax
	shrq	$8, %rdx
	cmpq	%rcx, %rax
	jne	.Lhrdbf_1932
	xorl	%eax, %eax
.Lhrdbf_1924:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1945:
	addq	$1, %rdx
	jmp	.Lhrdbf_1930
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
	jne	.Lhrdbf_1946
	cmpb	$4, 12(%r8)
	jne	.Lhrdbf_1946
	movzbl	13(%r8), %r10d
	cmpl	$17, %ecx
	ja	.Lhrdbf_1964
	cmpb	$17, %r10b
	ja	.Lhrdbf_1964
	movzbl	%r10b, %edx
	cmpl	%edx, %ecx
	ja	.Lhrdbf_1948
	subl	%ecx, %edx
	je	.Lhrdbf_1949
	movabs	$922337203685477580, %rdi
	movabs	$1844674407370955160, %r10
	leaq	(%rsi,%rdi), %rax
	cmpq	%r10, %rax
	ja	.Lhrdbf_1964
	xorl	%eax, %eax
	jmp	.Lhrdbf_1950
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1956:
	leaq	(%rsi,%rdi), %rcx
	cmpq	%r10, %rcx
	ja	.Lhrdbf_1964
.Lhrdbf_1950:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%edx, %eax
	jne	.Lhrdbf_1956
.Lhrdbf_1949:
	movl	$2147483648, %edx
	movzwl	14(%r8), %eax
	addq	%rsi, %rdx
	shrq	$32, %rdx
	leaq	(%r9,%rax), %rcx
	movl	$4, %eax
	jne	.Lhrdbf_1946
	movl	%esi, (%rcx)
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1946:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1964:
	movl	$4, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1948:
	subl	%edx, %ecx
	je	.Lhrdbf_1951
	xorl	%eax, %eax
	movl	$1, %edi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1952:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%ecx, %eax
	jne	.Lhrdbf_1952
	movq	%rsi, %rax
	cqto
	idivq	%rdi
	movq	%rax, %r11
	testb	%r10b, %r10b
	je	.Lhrdbf_1953
	movq	%rdx, %rcx
	negq	%rcx
	cmovs	%rdx, %rcx
	addq	%rcx, %rcx
	cmpq	%rdi, %rcx
	jl	.Lhrdbf_1953
	sarq	$63, %rsi
	orq	$1, %rsi
	addq	%rsi, %r11
.Lhrdbf_1953:
	movl	$2147483648, %edx
	movzwl	14(%r8), %eax
	addq	%r11, %rdx
	shrq	$32, %rdx
	leaq	(%r9,%rax), %rcx
	movl	$4, %eax
	jne	.Lhrdbf_1946
	movl	%r11d, (%rcx)
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1951:
	movq	%rsi, %r11
	jmp	.Lhrdbf_1953
	.size	hrdbf_write_int32_scaled, .-hrdbf_write_int32_scaled
	.p2align 4
	.globl	hrdbf_write_int32_double
	.type	hrdbf_write_int32_double, @function
hrdbf_write_int32_double:
.Lhrdbf_entry_hrdbf_write_int32_double:
	endbr64
	cmpb	$73, 11(%rsi)
	movl	$3, %eax
	jne	.Lhrdbf_1976
	cmpb	$4, 12(%rsi)
	jne	.Lhrdbf_1976
	movzbl	13(%rsi), %edx
	testl	%edx, %edx
	je	.Lhrdbf_1978
	movsd	.Lhrdbf_C0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1979:
	mulsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%edx, %eax
	jne	.Lhrdbf_1979
	comisd	.Lhrdbf_C71(%rip), %xmm0
	movl	$4, %eax
	ja	.Lhrdbf_1976
	movsd	.Lhrdbf_C72(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_1976
	cvttsd2siq	%xmm0, %rcx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rcx, %xmm1
	subsd	%xmm1, %xmm0
	comisd	.Lhrdbf_C12(%rip), %xmm0
	jnb	.Lhrdbf_1997
	movsd	.Lhrdbf_C70(%rip), %xmm1
	comisd	%xmm0, %xmm1
	adcq	$-1, %rcx
.Lhrdbf_1981:
	movzwl	14(%rsi), %eax
	movl	$2147483648, %edx
	addq	%rcx, %rdx
	addq	%rax, %rdi
	shrq	$32, %rdx
	movl	$4, %eax
	jne	.Lhrdbf_1976
	movl	%ecx, (%rdi)
	xorl	%eax, %eax
.Lhrdbf_1976:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1997:
	addq	$1, %rcx
	jmp	.Lhrdbf_1981
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1978:
	comisd	.Lhrdbf_C71(%rip), %xmm0
	movl	$4, %eax
	ja	.Lhrdbf_1976
	movsd	.Lhrdbf_C72(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_1976
	cvttsd2siq	%xmm0, %rcx
	jmp	.Lhrdbf_1981
	.size	hrdbf_write_int32_double, .-hrdbf_write_int32_double
	.p2align 4
	.globl	hrdbf_write_memo_ptr
	.type	hrdbf_write_memo_ptr, @function
hrdbf_write_memo_ptr:
.Lhrdbf_entry_hrdbf_write_memo_ptr:
	endbr64
	cmpb	$77, 11(%rsi)
	movl	$3, %eax
	jne	.Lhrdbf_1998
	cmpb	$10, 12(%rsi)
	jne	.Lhrdbf_1998
	movzwl	14(%rsi), %eax
	addq	%rax, %rdi
	movq	%rdi, %rax
	leaq	10(%rdi), %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2000:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_2000
	movl	$10, %ecx
	movl	$3435973837, %r10d
	testl	%edx, %edx
	je	.Lhrdbf_2003
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2001:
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
	jbe	.Lhrdbf_2003
	testl	%r9d, %r9d
	jne	.Lhrdbf_2001
.Lhrdbf_2003:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1998:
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
	je	.Lhrdbf_2019
	xorl	%edx, %edx
	movq	33000(%rdi), %rdi
	movl	$3, %eax
	movq	%rdx, %rsi
	syscall
	movb	$0, 33008(%r8)
	movq	$0, 33000(%r8)
	testq	%rax, %rax
	js	.Lhrdbf_2031
.Lhrdbf_2019:
	xorl	%r9d, %r9d
.Lhrdbf_2018:
	cmpb	$0, 33024(%r8)
	je	.Lhrdbf_2020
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
.Lhrdbf_2020:
	movq	32976(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2021
	movq	32984(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2024
	movq	$0, 32976(%r8)
	movq	$0, 32984(%r8)
.Lhrdbf_2021:
	movq	32960(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2016
	movq	32968(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2024
	movq	$0, 32960(%r8)
	movq	$0, 32968(%r8)
.Lhrdbf_2016:
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2031:
	movl	$7, %r9d
	jmp	.Lhrdbf_2018
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2024:
	movl	$7, %r9d
	movl	%r9d, %eax
	ret
	.size	hrdbf_file_close, .-hrdbf_file_close
	.section	.rodata
	.align 8
.Lhrdbf_C73:
	.string	"OS open failed (missing file, permission or sharing conflict)"
	.section	.rodata
.Lhrdbf_C74:
	.string	"OS seek failed"
.Lhrdbf_C75:
	.string	"file size "
.Lhrdbf_C76:
	.string	" exceeds the 1 GiB limit"
	.section	.rodata
	.align 8
.Lhrdbf_C77:
	.string	"out of memory snapshotting the file"
	.section	.rodata
.Lhrdbf_C78:
	.string	"OS read failed"
	.section	.rodata
	.align 8
.Lhrdbf_C79:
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
.Lhrdbf_2033:
	movq	%r8, %rax
	movq	%r13, %rsi
	syscall
	movq	%rax, %r12
	cmpq	$-4, %rax
	je	.Lhrdbf_2033
	testq	%rax, %rax
	js	.Lhrdbf_2072
	movl	$8, %r8d
	xorl	%ebx, %ebx
	movl	$2, %edx
	movq	%r12, %rdi
	movq	%r8, %rax
	movq	%rbx, %rsi
	syscall
	movl	$.Lhrdbf_C74, %esi
	movq	%rax, %r15
	movq	%rax, %rdx
	testq	%rax, %rax
	js	.Lhrdbf_2070
	cmpq	$32, %rax
	jle	.Lhrdbf_2073
	cmpq	$1073741824, %rax
	jg	.Lhrdbf_2074
	movq	%r8, %rax
	movq	%rbx, %rsi
	movq	%rbx, %rdx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2075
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
	jb	.Lhrdbf_2042
	movq	$0, 32960(%rbp)
.Lhrdbf_2043:
	movq	$0, 32968(%rbp)
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C77, %esi
	call .Lhrdbf_entry_hrdbf_local_fset
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
	syscall
	movl	$8, %r10d
	testq	%rax, %rax
	js	.Lhrdbf_2071
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2037:
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_file_close
	testl	%eax, %eax
	cmovne	%eax, %r10d
.Lhrdbf_2032:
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
.Lhrdbf_2079:
	movq	%rax, %rdx
	movl	$.Lhrdbf_C78, %esi
.Lhrdbf_2070:
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ferr
.Lhrdbf_2069:
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%rbx, %rdx
	syscall
	movl	$7, %r10d
	jmp	.Lhrdbf_2037
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2042:
	movq	%rax, 32960(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.Lhrdbf_2043
	movq	32968(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%ebx, %ebx
	testq	%rdx, %rdx
	jne	.Lhrdbf_2044
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2045:
	leaq	15(%rsp), %rsi
	xorl	%r8d, %r8d
	movl	$1, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2048:
	movq	%r8, %rax
	movq	%r12, %rdi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_2048
	testq	%rax, %rax
	jne	.Lhrdbf_2076
	movq	32960(%rbp), %rsi
	cmpb	$-125, (%rsi)
	je	.Lhrdbf_2077
.Lhrdbf_2050:
	movq	32976(%rbp), %rcx
	movq	32968(%rbp), %rdx
	movq	%rbp, %rdi
	movq	32984(%rbp), %r8
	call .Lhrdbf_entry_hrdbf_open_memo
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_2051
	movl	32992(%rbp), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_2078
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_2032
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2071:
	movl	$7, %r10d
	jmp	.Lhrdbf_2037
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2080:
	movq	32960(%rbp), %rsi
.Lhrdbf_2044:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%rbx, %rax
	movq	%r12, %rdi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_2046
	testq	%rax, %rax
	jle	.Lhrdbf_2079
	addq	%rax, %r8
.Lhrdbf_2046:
	movq	32968(%rbp), %rdx
	cmpq	%r8, %rdx
	ja	.Lhrdbf_2080
	jmp	.Lhrdbf_2045
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2074:
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C75, %esi
	call .Lhrdbf_entry_hrdbf_local_fset
	movq	%r15, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fdec
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C76, %esi
	call .Lhrdbf_entry_hrdbf_local_fcat
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%rbx, %rdx
	syscall
	movl	$4, %r10d
	testq	%rax, %rax
	jns	.Lhrdbf_2037
	jmp	.Lhrdbf_2071
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2073:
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
	jns	.Lhrdbf_2037
	jmp	.Lhrdbf_2071
.Lhrdbf_2072:
	movq	%rax, %rdx
	movl	$.Lhrdbf_C73, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ferr
	movl	$7, %r10d
	jmp	.Lhrdbf_2032
.Lhrdbf_2077:
	movl	%r14d, %edx
	movq	%r13, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_load_memo
	movl	%eax, %r10d
	testl	%eax, %eax
	je	.Lhrdbf_2081
.Lhrdbf_2051:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_2037
	jmp	.Lhrdbf_2071
.Lhrdbf_2075:
	movl	$.Lhrdbf_C74, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fset
	jmp	.Lhrdbf_2069
.Lhrdbf_2076:
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C79, %esi
	call .Lhrdbf_entry_hrdbf_local_fset
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%r8, %rsi
	movq	%r8, %rdx
	syscall
	jmp	.Lhrdbf_2071
.Lhrdbf_2081:
	movq	32960(%rbp), %rsi
	jmp	.Lhrdbf_2050
.Lhrdbf_2078:
	movq	%r12, 33000(%rbp)
	movb	$1, 33008(%rbp)
	jmp	.Lhrdbf_2032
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
.Lhrdbf_2089:
	movq	33224(%r10), %rdi
	xorl	%eax, %eax
	xorl	%edx, %edx
	movq	$0, 33192(%r10)
	movq	$0, 33200(%r10)
	movq	$0, 33208(%r10)
	movl	$0, 33216(%r10)
	movw	%ax, 33220(%r10)
	movw	%dx, 33222(%r10)
	testq	%rdi, %rdi
	je	.Lhrdbf_2084
	movq	33240(%r10), %rsi
	movq	%rbx, %rax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2084
	movq	$0, 33224(%r10)
	movq	$0, 33240(%r10)
.Lhrdbf_2084:
	movq	33232(%r10), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2087
	movq	33248(%r10), %rsi
	movq	%rbx, %rax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2087
	movq	$0, 33232(%r10)
	movq	$0, 33248(%r10)
.Lhrdbf_2087:
	movq	%r10, %rdi
	addq	$41568, %r10
	call .Lhrdbf_entry_hrdbf_file_close
	cmpq	$hrdbf_wa_tab+332544, %r10
	jne	.Lhrdbf_2089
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
	je	.Lhrdbf_2093
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2094:
	addq	$1, %rdx
	cmpb	$0, (%rsi,%rdx)
	jne	.Lhrdbf_2094
.Lhrdbf_2093:
	movl	$1, %eax
	movl	$2, %edi
	syscall
	call .Lhrdbf_entry_hrdbf_app_exit
	.size	hrdbf_app_fail, .-hrdbf_app_fail
	.section	.rodata
.Lhrdbf_C80:
	.byte 104,98,99,58,32,68,66,70,32,110,111,32,119,111,114,107,97,114,101,97,32,105,115,32,111,112,101,110,10,0
	.section	.rodata
	.align 8
.Lhrdbf_C81:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,100,101,99,111,100,105,110,103,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C82:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C83:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_app_get_ord, @function
hrdbf_app_get_ord:
.Lhrdbf_entry_hrdbf_app_get_ord:
	pushq	%rbx
	subq	$336, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_2121
	testq	%rdi, %rdi
	jle	.Lhrdbf_2099
	leaq	hrdbf_wa_tab(%rax), %r8
	movzwl	36(%r8), %eax
	cmpq	%rdi, %rax
	jge	.Lhrdbf_2100
.Lhrdbf_2099:
	movl	$1, %eax
	xorl	%edx, %edx
.Lhrdbf_2101:
	addq	$336, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2100:
	movq	%rsi, %rbx
	movq	%rsp, %rdx
	movl	%edi, %esi
	movq	%r8, %rdi
	call .Lhrdbf_entry_hrdbf_get
	testl	%eax, %eax
	jne	.Lhrdbf_2122
	movzbl	(%rsp), %ecx
	cmpb	$67, %cl
	je	.Lhrdbf_2123
	cmpb	$77, %cl
	je	.Lhrdbf_2124
	cmpb	$66, %cl
	je	.Lhrdbf_2125
	subl	$64, %ecx
	cmpb	$20, %cl
	ja	.Lhrdbf_2114
	movl	$1, %eax
	salq	%cl, %rax
	testl	$16964, %eax
	jne	.Lhrdbf_2113
	testl	$1048577, %eax
	jne	.Lhrdbf_2115
	cmpb	$4, %cl
	je	.Lhrdbf_2126
.Lhrdbf_2114:
	movzbl	56(%rsp), %edx
	movl	$3, %eax
	jmp	.Lhrdbf_2101
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2124:
	movq	8(%rsp), %rdi
	leaq	80(%rsp), %rax
	movb	$0, 80(%rsp)
	movq	64(%rsp), %rsi
	testq	%rdi, %rdi
	cmove	%rax, %rdi
	call	*%rbx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.Lhrdbf_2127
.Lhrdbf_2111:
	addq	$336, %rsp
	movl	$4, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2123:
	movq	8(%rsp), %rdi
	movzbl	1(%rsp), %esi
	testq	%rdi, %rdi
	je	.Lhrdbf_2128
.Lhrdbf_2104:
	call	*%rbx
	movq	%rax, %rdx
	testq	%rax, %rax
	jne	.Lhrdbf_2111
	movl	$.Lhrdbf_C82, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2125:
	cmpb	$0, 24(%rsp)
	jne	.Lhrdbf_2129
.Lhrdbf_2113:
	movzbl	2(%rsp), %eax
	movzbl	1(%rsp), %edx
	salq	$8, %rax
	salq	$16, %rdx
	orq	%rdx, %rax
	movq	16(%rsp), %rdx
	orq	$12, %rax
	jmp	.Lhrdbf_2101
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2129:
	movzbl	2(%rsp), %eax
	movq	32(%rsp), %rdx
	salq	$8, %rax
	orq	$5, %rax
	jmp	.Lhrdbf_2101
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2128:
	leaq	80(%rsp), %rax
	leaq	(%rax,%rsi), %rdx
	testq	%rsi, %rsi
	je	.Lhrdbf_2107
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2106:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_2106
.Lhrdbf_2107:
	leaq	80(%rsp), %rdi
	jmp	.Lhrdbf_2104
.Lhrdbf_2115:
	movq	48(%rsp), %rdx
	movl	$17, %eax
	jmp	.Lhrdbf_2101
.Lhrdbf_2126:
	movl	40(%rsp), %edx
	movl	$11, %eax
	jmp	.Lhrdbf_2101
.Lhrdbf_2121:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2122:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2127:
	movl	$.Lhrdbf_C83, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_get_ord, .-hrdbf_app_get_ord
	.section	.rodata
.Lhrdbf_C84:
	.byte 10,0
	.text
	.p2align 4
	.type	hrdbf_app_field_missing, @function
hrdbf_app_field_missing:
.Lhrdbf_entry_hrdbf_app_field_missing:
	movl	$1, %r8d
	movq	%rdi, %r9
	movq	%rsi, %r10
	movl	$2, %edi
	movq	%r8, %rax
	movl	$hrdbf_app_pre_field, %esi
	movl	$43, %edx
	syscall
	movq	%r8, %rax
	movq	%r9, %rsi
	movq	%r10, %rdx
	syscall
	movl	$.Lhrdbf_C84, %esi
	movq	%r8, %rax
	movq	%r8, %rdx
	syscall
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$41568, %r8, %rax
	leaq	hrdbf_wa_tab(%rax), %r9
	movq	$0, hrdbf_wa_tab+33192(%rax)
	movq	$0, hrdbf_wa_tab+33200(%rax)
	movq	$0, hrdbf_wa_tab+33208(%rax)
	movq	$0, hrdbf_wa_tab+33216(%rax)
	movq	33224(%r9), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2132
	movq	33240(%r9), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2132
	movq	$0, 33224(%r9)
	movq	$0, 33240(%r9)
.Lhrdbf_2132:
	imulq	$41568, %r8, %r8
	addq	$hrdbf_wa_tab, %r8
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2135
	movq	33248(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2135
	movq	$0, 33232(%r8)
	movq	$0, 33248(%r8)
.Lhrdbf_2135:
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$41568, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	call .Lhrdbf_entry_hrdbf_file_close
	xorl	%edx, %edx
	movl	$60, %eax
	movl	$1, %edi
	movq	%rdx, %rsi
	syscall
	.size	hrdbf_app_field_missing, .-hrdbf_app_field_missing
	.section	.rodata
.Lhrdbf_C85:
	.string	"table format not supported"
	.section	.rodata
	.align 8
.Lhrdbf_C86:
	.byte 104,98,99,58,32,68,66,70,32,102,105,108,101,110,97,109,101,32,108,101,110,103,116,104,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbf_C87:
	.byte 104,98,99,58,32,68,66,70,32,102,105,108,101,110,97,109,101,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.section	.rodata
.Lhrdbf_C88:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.section	.rodata
	.align 8
.Lhrdbf_C89:
	.byte 104,98,99,58,32,68,66,70,32,111,112,101,110,32,109,111,100,101,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbf_C90:
	.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,108,111,110,103,101,114,32,116,104,97,110,32,54,51,32,99,104,97,114,97,99,116,101,114,115,10,0
	.align 8
.Lhrdbf_C91:
	.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,97,108,114,101,97,100,121,32,105,110,32,117,115,101,32,98,121,32,97,110,111,116,104,101,114,32,111,112,101,110,32,119,111,114,107,97,114,101,97,10,0
	.section	.rodata
.Lhrdbf_C92:
	.string	"hbc: DBF open rejected: "
	.section	.rodata
	.align 8
.Lhrdbf_C93:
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
	subq	$88, %rsp
	movq	4240(%rsp), %rbp
	movq	%rcx, 8(%rsp)
	movq	%rdi, %r10
	movq	%r8, (%rsp)
	testq	%rdx, %rdx
	je	.Lhrdbf_2138
	movl	$hrdbf_wa_tab+40, %edx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2140:
	cmpb	$0, (%rdx)
	je	.Lhrdbf_2139
	addl	$1, %eax
	addq	$41568, %rdx
	cmpl	$8, %eax
	jne	.Lhrdbf_2140
	movl	$.Lhrdbf_C93, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2139:
	movl	%eax, hrdbf_wa_cur(%rip)
.Lhrdbf_2138:
	leaq	-1(%rsi), %rax
	cmpq	$4094, %rax
	ja	.Lhrdbf_2244
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_2142
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2203:
	movq	%rbx, %r8
.Lhrdbf_2142:
	movzbl	(%r10,%r8), %eax
	testb	%al, %al
	je	.Lhrdbf_2245
	leaq	1(%r8), %rbx
	movb	%al, 80(%rsp,%r8)
	leaq	80(%rsp), %r12
	cmpq	%rbx, %rsi
	jne	.Lhrdbf_2203
	movl	hrdbf_wa_cur(%rip), %r15d
	movb	$0, 80(%rsp,%rbx)
	imulq	$41568, %r15, %r13
	movq	$0, hrdbf_wa_tab+33192(%r13)
	movq	$0, hrdbf_wa_tab+33200(%r13)
	movq	$0, hrdbf_wa_tab+33208(%r13)
	movq	$0, hrdbf_wa_tab+33216(%r13)
	addq	$hrdbf_wa_tab, %r13
	movq	33224(%r13), %r14
	testq	%r14, %r14
	je	.Lhrdbf_2246
	movl	$11, %r15d
	movq	33240(%r13), %rsi
	xorl	%edx, %edx
	movq	%r14, %rdi
	movq	%r15, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2247
	movq	33232(%r13), %rdi
	movq	$0, 33224(%r13)
	movq	$0, 33240(%r13)
	testq	%rdi, %rdi
	je	.Lhrdbf_2242
	movq	33248(%r13), %rsi
	movq	%r15, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2151
.Lhrdbf_2241:
	movq	$0, 33232(%r13)
	movq	$0, 33248(%r13)
.Lhrdbf_2242:
	movl	hrdbf_wa_cur(%rip), %r15d
.Lhrdbf_2146:
	imulq	$41568, %r15, %rax
	xorl	%edx, %edx
	addq	$hrdbf_wa_tab, %rax
	cmpq	$0, 8(%rsp)
	setne	%dl
	cmpq	$2, (%rsp)
	movq	$0, 33264(%rax)
	movq	$0, 33272(%rax)
	movl	$0, 41488(%rax)
	movb	$0, 37392(%rax)
	movl	%edx, 33280(%rax)
	ja	.Lhrdbf_2248
	sete	%dl
	xorl	%esi, %esi
	movzbl	%dl, %edx
	movl	%edx, 41492(%rax)
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2154:
	movzbl	(%r10,%rax), %ecx
	movq	%rax, %rdx
	addq	$1, %rax
	cmpb	$47, %cl
	cmove	%rax, %rsi
	cmpq	%rdx, %r8
	jne	.Lhrdbf_2154
	cmpq	%rbx, %rsi
	jnb	.Lhrdbf_2155
	movq	%rsi, %rax
	jmp	.Lhrdbf_2157
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2204:
	movq	%rdx, %rax
.Lhrdbf_2157:
	cmpb	$46, (%r10,%rax)
	leaq	1(%rax), %rdx
	cmove	%rax, %rbx
	cmpq	%r8, %rax
	jne	.Lhrdbf_2204
	imulq	$41568, %r15, %rax
	movq	%rbx, hrdbf_wa_tab+37384(%rax)
	testq	%rbx, %rbx
	je	.Lhrdbf_2158
.Lhrdbf_2201:
	imulq	$41568, %r15, %r11
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2160:
	movzbl	(%r10,%rdx), %eax
	leal	-97(%rax), %edi
	leal	-32(%rax), %ecx
	cmpb	$26, %dil
	cmovb	%ecx, %eax
	movb	%al, hrdbf_wa_tab+33284(%r11,%rdx)
	addq	$1, %rdx
	cmpq	%rbx, %rdx
	jb	.Lhrdbf_2160
	testq	%r9, %r9
	je	.Lhrdbf_2249
.Lhrdbf_2161:
	xorl	%eax, %eax
	leaq	15(%rsp), %r8
	testq	%rbp, %rbp
	jne	.Lhrdbf_2164
	jmp	.Lhrdbf_2162
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2166:
	cmpq	$63, %rax
	je	.Lhrdbf_2167
.Lhrdbf_2164:
	movzbl	(%r9,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %esi
	leal	-32(%rdx), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %edx
	movb	%dl, (%r8,%rax)
	cmpq	%rax, %rbp
	jne	.Lhrdbf_2166
.Lhrdbf_2162:
	xorl	%edx, %edx
	xorl	%esi, %esi
	jmp	.Lhrdbf_2174
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2170:
	addq	$1, %rsi
	addq	$41568, %rdx
	cmpq	$8, %rsi
	je	.Lhrdbf_2250
.Lhrdbf_2174:
	cmpq	%rsi, %r15
	je	.Lhrdbf_2170
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.Lhrdbf_2170
	cmpq	%rbp, hrdbf_wa_tab+41560(%rdx)
	jne	.Lhrdbf_2170
	testq	%rbp, %rbp
	je	.Lhrdbf_2171
	xorl	%eax, %eax
	leaq	16(%rsp), %rcx
	jmp	.Lhrdbf_2173
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2251:
	addq	$1, %rax
	cmpq	%rax, %rbp
	je	.Lhrdbf_2171
.Lhrdbf_2173:
	movzbl	(%rcx,%rax), %edi
	cmpb	%dil, hrdbf_wa_tab+41496(%rdx,%rax)
	je	.Lhrdbf_2251
	cmpq	%rax, %rbp
	jne	.Lhrdbf_2170
.Lhrdbf_2171:
	movl	$.Lhrdbf_C91, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2247:
	movq	33232(%r13), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2151
	movq	33248(%r13), %rsi
	movq	%r15, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2151
	movq	$0, 33232(%r13)
	movq	$0, 33248(%r13)
.Lhrdbf_2151:
	movl	$.Lhrdbf_C88, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2250:
	testq	%rbp, %rbp
	je	.Lhrdbf_2179
	imulq	$41568, %r15, %rdi
	xorl	%eax, %eax
	leaq	16(%rsp), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2178:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, hrdbf_wa_tab+41496(%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbp
	jne	.Lhrdbf_2178
.Lhrdbf_2179:
	imulq	$41568, %r15, %r13
	movl	(%rsp), %r10d
	leaq	hrdbf_wa_tab(%r13), %r14
	movq	%rbp, 41560(%r14)
	movq	%r14, %rdi
	movb	$0, 33025(%r14)
	call .Lhrdbf_entry_hrdbf_file_close
	testl	%eax, %eax
	jne	.Lhrdbf_2176
	movl	%r10d, %edx
	movq	%r12, %rsi
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_file_open.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_2176
	movl	33280(%r14), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_2137
	leaq	4(%rbx), %rax
	cmpq	$4095, %rax
	jbe	.Lhrdbf_2252
.Lhrdbf_2137:
	addq	$4184, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2246:
	movq	33232(%r13), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2146
	movq	33248(%r13), %rsi
	movl	$11, %eax
	movq	%r14, %rdx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_2241
	jmp	.Lhrdbf_2151
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2249:
	cmpq	%rbx, %rsi
	jnb	.Lhrdbf_2205
	movq	%rbx, %rbp
	leaq	15(%rsp), %r8
	leaq	(%r10,%rsi), %r9
	xorl	%eax, %eax
	subq	%rsi, %rbp
	jmp	.Lhrdbf_2163
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2169:
	cmpq	$63, %rax
	je	.Lhrdbf_2167
.Lhrdbf_2163:
	movzbl	(%r9,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %esi
	leal	-32(%rdx), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %edx
	movb	%dl, (%r8,%rax)
	cmpq	%rbp, %rax
	jne	.Lhrdbf_2169
	jmp	.Lhrdbf_2162
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2167:
	movl	$.Lhrdbf_C90, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2252:
	movb	$46, 80(%rsp,%rbx)
	xorl	%r10d, %r10d
	movl	$257, %r9d
	movq	$-100, %rdi
	movb	$99, 81(%rsp,%rbx)
	movl	$524288, %edx
	movb	$100, 82(%rsp,%rbx)
	movb	$120, 83(%rsp,%rbx)
	movb	$0, 84(%rsp,%rbx)
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2190:
	movq	%r9, %rax
	movq	%r12, %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_2190
	movq	%rax, %r8
	cmpq	$-2, %rax
	je	.Lhrdbf_2137
	cmpq	$-20, %rax
	je	.Lhrdbf_2137
	testq	%rax, %rax
	js	.Lhrdbf_2191
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
	syscall
.Lhrdbf_2191:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	movl	hrdbf_wa_tab+41492(%rax), %edx
	leaq	hrdbf_wa_tab(%rax), %r8
	testl	%edx, %edx
	je	.Lhrdbf_2192
	movl	$4, 41488(%r8)
	jmp	.Lhrdbf_2137
.Lhrdbf_2158:
	testq	%r9, %r9
	jne	.Lhrdbf_2161
.Lhrdbf_2205:
	xorl	%ebp, %ebp
	jmp	.Lhrdbf_2162
.Lhrdbf_2155:
	imulq	$41568, %r15, %rax
	movq	%rbx, hrdbf_wa_tab+37384(%rax)
	jmp	.Lhrdbf_2201
.Lhrdbf_2192:
	leaq	hrdbf_wa_tab+33192(%rax), %r10
	movq	$0, hrdbf_wa_tab+33192(%rax)
	movq	$0, 8(%r10)
	movq	$0, 16(%r10)
	movq	$0, 24(%r10)
	movq	33224(%r8), %rbp
	testq	%rbp, %rbp
	je	.Lhrdbf_2193
	movl	$11, %r9d
	movq	33240(%r8), %rsi
	xorl	%edx, %edx
	movq	%rbp, %rdi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2253
	movq	33232(%r8), %rdi
	movq	$0, 33224(%r8)
	movq	$0, 33240(%r8)
	testq	%rdi, %rdi
	je	.Lhrdbf_2198
	movq	33248(%r8), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2196
.Lhrdbf_2243:
	movq	$0, 33232(%r8)
	movq	$0, 33248(%r8)
.Lhrdbf_2198:
	movl	$1, %ecx
	movq	%r8, %rdx
	movq	%r12, %rsi
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrntx_file_open.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_2196
	movl	hrdbf_wa_cur(%rip), %ecx
	addq	$5, %rbx
	xorl	%eax, %eax
	imulq	$41568, %rcx, %rcx
	movl	$1, hrdbf_wa_tab+41488(%rcx)
.Lhrdbf_2200:
	movzbl	(%r12,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37392(%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.Lhrdbf_2200
	jmp	.Lhrdbf_2137
.Lhrdbf_2253:
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2196
	movq	33248(%r8), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2196
	movq	$0, 33232(%r8)
	movq	$0, 33248(%r8)
.Lhrdbf_2196:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	movl	$3, hrdbf_wa_tab+41488(%rax)
	jmp	.Lhrdbf_2137
.Lhrdbf_2193:
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2198
	movq	33248(%r8), %rsi
	movl	$11, %eax
	movq	%rbp, %rdx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_2243
	jmp	.Lhrdbf_2196
.Lhrdbf_2245:
	movl	$.Lhrdbf_C87, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2248:
	movl	$.Lhrdbf_C89, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2176:
	imulq	$41568, %r15, %rcx
	leaq	hrdbf_wa_tab+32800(%r13), %r8
	cmpb	$0, hrdbf_wa_tab+33025(%rcx)
	je	.Lhrdbf_2182
	leaq	hrdbf_wa_tab+33025(%r13), %r8
.Lhrdbf_2182:
	cmpb	$0, (%r8)
	jne	.Lhrdbf_2183
	subl	$2, %eax
	movl	$.Lhrdbf_C85, %r8d
	cmpl	$6, %eax
	ja	.Lhrdbf_2183
	movq	hrdbf_local_CSWTCH.776(,%rax,8), %r8
.Lhrdbf_2183:
	xorl	%edx, %edx
.Lhrdbf_2184:
	addq	$1, %rdx
	cmpb	$0, .Lhrdbf_C92(%rdx)
	jne	.Lhrdbf_2184
	movl	$1, %eax
	movl	$2, %edi
	movl	$.Lhrdbf_C92, %esi
	syscall
	xorl	%edx, %edx
	cmpb	$0, (%r8)
	je	.Lhrdbf_2185
.Lhrdbf_2186:
	addq	$1, %rdx
	cmpb	$0, (%r8,%rdx)
	jne	.Lhrdbf_2186
.Lhrdbf_2185:
	movl	$1, %r9d
	movl	$2, %edi
	movq	%r8, %rsi
	movq	%r9, %rax
	syscall
	movl	$.Lhrdbf_C84, %esi
	movq	%r9, %rax
	movq	%r9, %rdx
	syscall
	call .Lhrdbf_entry_hrdbf_app_exit
.Lhrdbf_2244:
	movl	$.Lhrdbf_C86, %edi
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
	jne	.Lhrdbf_2254
	addq	$8, %rsp
	movl	%r12d, %edx
	movq	%rbp, %rsi
	movq	%r10, %rdi
	popq	%rbp
	popq	%r12
	jmp .Lhrdbf_entry_hrdbf_file_open.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2254:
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
	je	.Lhrdbf_2257
	cmpb	$0, 33008(%rdi)
	je	.Lhrdbf_2257
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_2257
	movl	$1, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_2257
	movl	16(%rdi), %edx
	cmpq	%rsi, %rdx
	jb	.Lhrdbf_2257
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
	je	.Lhrdbf_2261
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2259:
	movq	33000(%r8), %rdi
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_2259
	testq	%rax, %rax
	jle	.Lhrdbf_2267
	cmpq	%rdx, %rax
	ja	.Lhrdbf_2267
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_2259
.Lhrdbf_2261:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2267:
	movl	$7, %eax
.Lhrdbf_2257:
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
	je	.Lhrdbf_2276
	cmpb	$0, 33008(%rdi)
	je	.Lhrdbf_2276
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_2276
	jmp .Lhrdbf_entry_hrdbf_file_append.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2276:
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
	je	.Lhrdbf_2281
	cmpb	$0, 33024(%rdi)
	je	.Lhrdbf_2281
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_2281
	jmp .Lhrdbf_entry_hrdbf_file_write_memo.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2281:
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
	ret
	.size	hrntx_close, .-hrntx_close
	.p2align 4
	.globl	hrntx_seek
	.type	hrntx_seek, @function
hrntx_seek:
.Lhrdbf_entry_hrntx_seek:
	endbr64
	pushq	%r14
	pushq	%r13
	movq	%r9, %r13
	pushq	%r12
	movl	%r8d, %r12d
	pushq	%rbp
	movl	%ecx, %ebp
	pushq	%rbx
	movzwl	28(%rdi), %eax
	movq	%rdi, %rbx
	movl	24(%rdi), %r11d
	movl	$0, (%r9)
	cmpq	%rdx, %rax
	cmovbe	%rax, %rdx
	testl	%r11d, %r11d
	je	.Lhrdbf_2288
	movq	(%rdi), %r9
	movq	16(%rdi), %r8
	xorl	%r10d, %r10d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2293:
	movl	%r11d, %edi
	subl	%r10d, %edi
	shrl $1, %edi
	leal	(%rdi,%r10), %eax
	movl	4(%r8,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.Lhrdbf_2306
	xorl	%eax, %eax
	addq	%r9, %rcx
	jmp	.Lhrdbf_2292
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2290:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_2306
.Lhrdbf_2292:
	movzbl	(%rsi,%rax), %r14d
	cmpb	%r14b, (%rcx,%rax)
	je	.Lhrdbf_2290
	jnb	.Lhrdbf_2306
	leal	1(%rdi), %r10d
.Lhrdbf_2289:
	cmpl	%r11d, %r10d
	jb	.Lhrdbf_2293
	movl	24(%rbx), %r11d
	cmpl	%r10d, %r11d
	jbe	.Lhrdbf_2297
	movl	%r10d, %eax
	leaq	(%r8,%rax,8), %rax
.Lhrdbf_2296:
	movl	4(%rax), %ecx
	testq	%rdx, %rdx
	je	.Lhrdbf_2298
	xorl	%eax, %eax
	addq	%r9, %rcx
	jmp	.Lhrdbf_2299
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2331:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_2298
.Lhrdbf_2299:
	movzbl	(%rsi,%rax), %edi
	cmpb	%dil, (%rcx,%rax)
	je	.Lhrdbf_2331
.Lhrdbf_2297:
	testl	%ebp, %ebp
	je	.Lhrdbf_2287
	testl	%r12d, %r12d
	jne	.Lhrdbf_2332
	movl	%r10d, %r11d
.Lhrdbf_2287:
	popq	%rbx
	movl	%r11d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2306:
	movl	%edi, %r11d
	jmp	.Lhrdbf_2289
.Lhrdbf_2298:
	movl	$1, 0(%r13)
	movl	%r10d, %r11d
	testl	%r12d, %r12d
	je	.Lhrdbf_2287
	movl	24(%rbx), %r11d
	cmpl	%r10d, %r11d
	jbe	.Lhrdbf_2300
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2305:
	movl	%r11d, %edi
	subl	%r10d, %edi
	shrl $1, %edi
	leal	(%rdi,%r10), %eax
	movl	4(%r8,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.Lhrdbf_2301
	xorl	%eax, %eax
	addq	%r9, %rcx
	jmp	.Lhrdbf_2304
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2302:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_2301
.Lhrdbf_2304:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, (%rcx,%rax)
	je	.Lhrdbf_2302
	jb	.Lhrdbf_2301
	movl	%edi, %r11d
.Lhrdbf_2303:
	cmpl	%r11d, %r10d
	jb	.Lhrdbf_2305
.Lhrdbf_2300:
	leal	-1(%r10), %r11d
	popq	%rbx
	popq	%rbp
	movl	%r11d, %eax
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2301:
	leal	1(%rdi), %r10d
	jmp	.Lhrdbf_2303
.Lhrdbf_2332:
	leal	-1(%r10), %eax
	testl	%r10d, %r10d
	popq	%rbx
	popq	%rbp
	cmovne	%eax, %r11d
	popq	%r12
	popq	%r13
	popq	%r14
	movl	%r11d, %eax
	ret
.Lhrdbf_2288:
	movl	24(%rdi), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbf_2287
	movq	16(%rdi), %r8
	movq	(%rdi), %r9
	xorl	%r10d, %r10d
	movq	%r8, %rax
	jmp	.Lhrdbf_2296
	.size	hrntx_seek, .-hrntx_seek
	.p2align 4
	.globl	hrntx_build
	.type	hrntx_build, @function
hrntx_build:
.Lhrdbf_entry_hrntx_build:
	endbr64
	pushq	%r15
	movq	%rcx, %rax
	pushq	%r14
	pushq	%r13
	movq	%rsi, %r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$120, %rsp
	movzwl	28(%rdx), %esi
	movl	16(%rcx), %ecx
	movzwl	30(%rdx), %edx
	movw	%si, 8(%rsp)
	testq	%rdi, %rdi
	je	.Lhrdbf_2337
	testq	%r13, %r13
	je	.Lhrdbf_2337
	cmpb	$0, 40(%rax)
	je	.Lhrdbf_2337
	cmpw	$0, 8(%rsp)
	je	.Lhrdbf_2337
	movq	%r8, %r12
	testq	%r8, %r8
	je	.Lhrdbf_2337
	movl	%ecx, %ebx
	movq	%rbx, %rcx
	movq	%rbx, 24(%rsp)
	salq	$4, %rcx
	cmpq	%r9, %rcx
	ja	.Lhrdbf_2337
	salq	$4, %rdx
	movq	%rdi, %rbp
	leaq	(%rax,%rdx), %rcx
	movzbl	75(%rcx), %edx
	cmpb	$64, %dl
	sete	%sil
	cmpb	$84, %dl
	sete	%dl
	orl	%edx, %esi
	cmpq	$0, 176(%rsp)
	movl	%esi, %r11d
	jne	.Lhrdbf_2369
	testb	%sil, %sil
	jne	.Lhrdbf_2337
.Lhrdbf_2369:
	movzwl	18(%r13), %esi
	movw	%si, 78(%rsp)
	testw	%si, %si
	je	.Lhrdbf_2337
	movzwl	8(%rsp), %ebx
	movzwl	%si, %edi
	movq	%rdi, %rdx
	leaq	4(%rdi,%rdi), %r14
	movq	%rdi, 48(%rsp)
	leaq	8(%rbx), %r15
	imulq	%r15, %rdx
	addq	%r14, %rdx
	cmpq	$1024, %rdx
	ja	.Lhrdbf_2337
	leaq	1(%rdi), %rsi
	movq	%rsi, 56(%rsp)
	movq	24(%rsp), %rsi
	cmpq	%rdi, %rsi
	ja	.Lhrdbf_2339
	testq	%rsi, %rsi
	je	.Lhrdbf_2397
.Lhrdbf_2340:
	movq	176(%rsp), %rdx
	xorl	%r8d, %r8d
	movq	%rbx, 32(%rsp)
	movq	%r15, 40(%rsp)
	movq	%r8, %rbx
	movq	%r12, %r15
	movq	%r14, 64(%rsp)
	movq	%rdx, %r14
	movq	%rbp, 80(%rsp)
	movl	%r11d, %ebp
	movq	%r13, 88(%rsp)
	movq	%rcx, %r13
	movq	%r12, 96(%rsp)
	movq	24(%rsp), %r12
	jmp	.Lhrdbf_2346
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2342:
	addq	$1, %rbx
	movq	%rdi, 8(%r15)
	movq	%r8, %r14
	addq	$16, %r15
	cmpq	%rbx, %r12
	jbe	.Lhrdbf_2398
.Lhrdbf_2346:
	movzwl	78(%r13), %esi
	movzwl	32(%rax), %edi
	leaq	17(%r14), %r8
	addq	%rsi, %rdi
	movzwl	34(%rax), %esi
	imulq	%rbx, %rsi
	addq	%rsi, %rdi
	leal	1(%rbx), %esi
	addq	(%rax), %rdi
	movl	%esi, (%r15)
	testb	%bpl, %bpl
	je	.Lhrdbf_2342
	movl	4(%rdi), %esi
	movl	(%rdi), %edi
	movl	%edi, %ecx
	orl	%esi, %ecx
	je	.Lhrdbf_2399
	movq	%r14, %rdx
	movq	%rax, 16(%rsp)
	movq	%r8, (%rsp)
	call .Lhrdbf_entry_hrntx_ts_key.part.0
	movq	16(%rsp), %rax
	movq	(%rsp), %r8
.Lhrdbf_2345:
	movq	%r14, %rdi
	jmp	.Lhrdbf_2342
.Lhrdbf_2398:
	cmpq	$1, 24(%rsp)
	movq	32(%rsp), %rbx
	movq	40(%rsp), %r15
	movq	64(%rsp), %r14
	movq	80(%rsp), %rbp
	movq	88(%rsp), %r13
	movq	96(%rsp), %r12
	jbe	.Lhrdbf_2365
	movq	%r15, 16(%rsp)
	movq	24(%rsp), %r15
	leaq	16(%r12), %r10
	movl	$1, %r11d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2353:
	movl	(%r10), %r9d
	movq	8(%r10), %rcx
	movq	%r10, %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2348:
	movl	-16(%rsi), %edi
	movq	-8(%rsi), %rdx
	movq	%rsi, %r8
	xorl	%eax, %eax
	movl	%edi, (%rsp)
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2352:
	movzbl	(%rdx,%rax), %edi
	cmpb	%dil, (%rcx,%rax)
	jne	.Lhrdbf_2400
	addq	$1, %rax
	cmpq	%rax, %rbx
	ja	.Lhrdbf_2352
	movl	(%rsp), %edi
	cmpl	%r9d, %edi
	jbe	.Lhrdbf_2349
.Lhrdbf_2351:
	movdqu	-16(%rsi), %xmm0
	subq	$16, %rsi
	movups	%xmm0, 16(%rsi)
	cmpq	%rsi, %r12
	jne	.Lhrdbf_2348
	movq	%r12, %r8
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2349:
	addq	$1, %r11
	movl	%r9d, (%r8)
	addq	$16, %r10
	movq	%rcx, 8(%r8)
	cmpq	%r11, %r15
	jne	.Lhrdbf_2353
	movq	16(%rsp), %r15
.Lhrdbf_2365:
	movq	24(%rsp), %rax
	movq	48(%rsp), %rbx
	xorl	%edx, %edx
	leaq	1(%rax,%rbx), %rax
	divq	56(%rsp)
	movq	%rax, 32(%rsp)
	cmpq	%rbx, %rax
	jbe	.Lhrdbf_2341
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2337:
	xorl	%eax, %eax
.Lhrdbf_2333:
	addq	$120, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_2339:
	movq	48(%rsp), %rsi
	movq	%rsi, %rdx
	imulq	%rsi, %rdx
	cmpq	%rdx, 24(%rsp)
	jbe	.Lhrdbf_2340
	jmp	.Lhrdbf_2337
.Lhrdbf_2399:
	movq	%r14, %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2344:
	movb	$48, (%rsi)
	addq	$1, %rsi
	cmpq	%rsi, %r8
	jne	.Lhrdbf_2344
	jmp	.Lhrdbf_2345
.Lhrdbf_2397:
	movq	$1, 32(%rsp)
.Lhrdbf_2341:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2354:
	movzbl	0(%r13,%rax), %edx
	movb	%dl, 0(%rbp,%rax)
	addq	$1, %rax
	cmpq	$1024, %rax
	jne	.Lhrdbf_2354
	movq	32(%rsp), %rax
	testq	%rax, %rax
	je	.Lhrdbf_2355
	subq	$1, %rax
	movq	%rbp, 104(%rsp)
	leaq	1024(%rbp), %r13
	movq	%rax, 80(%rsp)
	movq	24(%rsp), %rax
	movq	$0, 40(%rsp)
	movq	%rax, 64(%rsp)
	movzwl	78(%rsp), %eax
	movq	$0, 16(%rsp)
	shrw	$8, %ax
	movq	%r12, 88(%rsp)
	movw	%ax, 96(%rsp)
.Lhrdbf_2358:
	movq	80(%rsp), %rbx
	cmpq	%rbx, 16(%rsp)
	je	.Lhrdbf_2401
	movzbl	78(%rsp), %eax
	movzwl	8(%rsp), %ebx
	movb	%al, 0(%r13)
	movzbl	96(%rsp), %eax
	movb	%al, 1(%r13)
	movq	48(%rsp), %rax
	movq	%rax, (%rsp)
.Lhrdbf_2357:
	movq	40(%rsp), %rax
	movq	88(%rsp), %rsi
	xorl	%r12d, %r12d
	salq	$4, %rax
	leaq	(%rsi,%rax), %rbp
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2360:
	pushq	%rbx
	movl	0(%rbp), %r9d
	movq	%r12, %rsi
	xorl	%r8d, %r8d
	pushq	8(%rbp)
	movq	%r15, %rcx
	movq	%r14, %rdx
	movq	%r13, %rdi
	addq	$1, %r12
	addq	$16, %rbp
	call .Lhrdbf_entry_hrdbf_local_nxputslot
	popq	%r10
	popq	%r11
	cmpq	(%rsp), %r12
	jne	.Lhrdbf_2360
.Lhrdbf_2361:
	pushq	%rbx
	movq	%r15, %rcx
	movq	%r13, %rdi
	xorl	%r9d, %r9d
	pushq	$0
	movq	16(%rsp), %rsi
	xorl	%r8d, %r8d
	movq	%r14, %rdx
	addq	$1024, %r13
	call .Lhrdbf_entry_hrdbf_local_nxputslot
	movq	72(%rsp), %rcx
	addq	$1, 32(%rsp)
	addq	%rcx, 56(%rsp)
	movq	32(%rsp), %rax
	subq	%rcx, 80(%rsp)
	popq	%rbp
	popq	%r12
	cmpq	32(%rsp), %rax
	jne	.Lhrdbf_2358
	movq	32(%rsp), %rax
	movq	104(%rsp), %rbp
	movl	%ebx, (%rsp)
	movq	88(%rsp), %r12
	cmpq	$1, %rax
	je	.Lhrdbf_2355
	leaq	1(%rax), %r13
	subl	$1, %eax
	movl	$1, %r10d
	movq	%rbp, 16(%rsp)
	salq	$10, %r13
	movq	48(%rsp), %rbx
	leaq	0(%rbp,%r13), %rdi
	movq	%r13, 8(%rsp)
	movq	%r10, %rbp
	movw	%ax, (%rdi)
	movq	%r12, %rax
	movq	%rdi, %r13
	movq	%r14, %r12
	movq	%rax, %r14
	jmp	.Lhrdbf_2362
.Lhrdbf_2368:
	movq	%rdx, %rbp
.Lhrdbf_2362:
	leaq	-1(%rbp), %rsi
	cmpq	%rbx, 24(%rsp)
	jbe	.Lhrdbf_2337
	movl	(%rsp), %eax
	movq	%rbx, %rdx
	movl	%ebp, %r8d
	movq	%r15, %rcx
	salq	$4, %rdx
	sall	$10, %r8d
	movq	%r13, %rdi
	pushq	%rax
	movl	(%r14,%rdx), %r9d
	pushq	8(%r14,%rdx)
	movq	%r12, %rdx
	call .Lhrdbf_entry_hrdbf_local_nxputslot
	addq	72(%rsp), %rbx
	leaq	1(%rbp), %rdx
	popq	%r8
	popq	%r9
	cmpq	32(%rsp), %rdx
	jne	.Lhrdbf_2368
	movl	(%rsp), %eax
	movq	%r13, %rdi
	movq	%rbp, %r10
	movq	8(%rsp), %r13
	movq	16(%rsp), %rbp
	movq	%r15, %rcx
	movq	%r12, %rdx
	movq	%r10, %rsi
	pushq	%rax
	xorl	%r9d, %r9d
	pushq	$0
	movl	48(%rsp), %r8d
	sall	$10, %r8d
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
.Lhrdbf_2363:
	addq	32(%rsp), %rax
	movb	$0, 4(%rbp)
	movb	%sil, 5(%rbp)
	salq	$10, %rax
	movb	%cl, 6(%rbp)
	movb	%dl, 7(%rbp)
	jmp	.Lhrdbf_2333
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2400:
	jb	.Lhrdbf_2351
	jmp	.Lhrdbf_2349
.Lhrdbf_2401:
	movq	64(%rsp), %rax
	movq	48(%rsp), %rbx
	cmpq	%rbx, %rax
	ja	.Lhrdbf_2337
	movzbl	%ah, %ebx
	movb	%al, 0(%r13)
	movb	%bl, 1(%r13)
	movzwl	8(%rsp), %ebx
	testq	%rax, %rax
	jne	.Lhrdbf_2367
	movq	$0, (%rsp)
	jmp	.Lhrdbf_2361
.Lhrdbf_2367:
	movq	64(%rsp), %rax
	movq	%rax, (%rsp)
	jmp	.Lhrdbf_2357
.Lhrdbf_2355:
	movl	$4, %esi
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.Lhrdbf_2363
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
	je	.Lhrdbf_2407
	movq	%rsi, %rbp
	testq	%rsi, %rsi
	je	.Lhrdbf_2407
	cmpb	$0, 40(%rcx)
	movq	%rcx, %rbx
	je	.Lhrdbf_2407
	testw	%r14w, %r14w
	je	.Lhrdbf_2407
	movq	%r8, %r13
	testq	%r8, %r8
	je	.Lhrdbf_2407
	movl	%r11d, %r10d
	movq	%r10, %rax
	salq	$4, %rax
	cmpq	%r9, %rax
	ja	.Lhrdbf_2407
	movl	(%rsi), %eax
	movq	8(%rcx), %rdx
	cmpl	$1023, %eax
	jbe	.Lhrdbf_2407
	testl	$511, %eax
	jne	.Lhrdbf_2407
	subq	$512, %rdx
	cmpq	%rdx, %rax
	ja	.Lhrdbf_2407
	movq	%rdi, %r12
	leaq	(%rsi,%rax), %rdi
	cmpw	$3, (%rdi)
	jne	.Lhrdbf_2407
	cmpw	$1, 2(%rsi,%rax)
	jne	.Lhrdbf_2407
	leaq	128(%rsp), %rdx
	movl	$10, %esi
	movq	%r10, 16(%rsp)
	movl	%r11d, 8(%rsp)
	movq	$512, 120(%rsp)
	movq	%rdi, (%rsp)
	call .Lhrdbf_entry_hrdbf_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbf_2407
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
	jne	.Lhrdbf_2407
	movl	116(%rsp), %eax
	movl	%eax, %ecx
	movq	8(%rbx), %rax
	movl	%ecx, 36(%rsp)
	cmpl	$1023, %ecx
	jbe	.Lhrdbf_2407
	testl	$511, %ecx
	jne	.Lhrdbf_2407
	subq	$512, %rax
	movq	%rcx, 40(%rsp)
	cmpq	%rax, %rcx
	ja	.Lhrdbf_2407
	movq	16(%rsp), %r10
	movl	8(%rsp), %r11d
	movl	$1, %eax
	movl	$1, %esi
	movl	%eax, %ecx
	testq	%r10, %r10
	cmove	%eax, %r11d
	jmp	.Lhrdbf_2410
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2412:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.Lhrdbf_2411
.Lhrdbf_2410:
	movl	%esi, %edx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%edx, %r11d
	ja	.Lhrdbf_2412
.Lhrdbf_2411:
	movzwl	%r14w, %esi
	movl	$16, %edx
	movl	%ecx, %eax
	movl	$3, %r8d
	movl	%esi, 88(%rsp)
	cmpl	%edx, %ecx
	cmovb	%edx, %eax
	movl	$1, %edx
.Lhrdbf_2446:
	movl	$1, %ecx
	jmp	.Lhrdbf_2413
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2415:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.Lhrdbf_2414
.Lhrdbf_2413:
	movl	%edx, %edi
	sall	%cl, %edi
	subl	$1, %edi
	cmpl	%edi, %esi
	ja	.Lhrdbf_2415
	movl	%ecx, %edi
	leal	0(,%r8,4), %ecx
	subl	%edi, %ecx
	addl	%ecx, %ecx
	cmpl	$32, %ecx
	ja	.Lhrdbf_2414
	cmpl	%ecx, %eax
	ja	.Lhrdbf_2414
	movl	%edx, %r9d
	sall	%cl, %r9d
	subl	$1, %r9d
	cmpl	16(%rbx), %r9d
	jnb	.Lhrdbf_2486
.Lhrdbf_2414:
	cmpl	$6, %r8d
	je	.Lhrdbf_2407
	addl	$1, %r8d
	jmp	.Lhrdbf_2446
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2407:
	xorl	%eax, %eax
.Lhrdbf_2402:
	addq	$424, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_2486:
	movzwl	%r14w, %esi
	movl	%r8d, %eax
	movl	%ecx, 72(%rsp)
	leaq	8(%rsi), %r11
	leaq	(%rsi,%rax), %rcx
	movq	%rax, 56(%rsp)
	movq	%r11, 64(%rsp)
	cmpq	$488, %rcx
	ja	.Lhrdbf_2407
	cmpq	$500, %r11
	ja	.Lhrdbf_2407
	movl	$488, %eax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, 16(%rsp)
	testq	%r10, %r10
	je	.Lhrdbf_2448
	movq	%rax, %rcx
	xorl	%edx, %edx
	leaq	-1(%r10,%rax), %rax
	divq	%rcx
	xorl	%edx, %edx
	movq	%rax, (%rsp)
	movl	$500, %eax
	divq	%r11
	cmpq	(%rsp), %rax
	jb	.Lhrdbf_2407
.Lhrdbf_2416:
	movzwl	%r15w, %eax
	movq	%r13, %r9
	xorl	%ecx, %ecx
	addq	$4, %rax
	salq	$4, %rax
	leaq	(%rbx,%rax), %r11
	jmp	.Lhrdbf_2417
.Lhrdbf_2418:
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
.Lhrdbf_2417:
	cmpq	%r10, %rcx
	jb	.Lhrdbf_2418
	movl	$16, %r15d
	movl	$1, %ebx
.Lhrdbf_2419:
	cmpq	%r10, %rbx
	jnb	.Lhrdbf_2487
	movl	0(%r13,%r15), %r11d
	movq	8(%r13,%r15), %rdx
	movq	%r15, %r9
.Lhrdbf_2420:
	movl	-16(%r13,%r9), %eax
	movq	-8(%r13,%r9), %rcx
	movl	%edi, 8(%rsp)
	movl	%eax, 24(%rsp)
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2424:
	movzbl	(%rcx,%rax), %edi
	cmpb	%dil, (%rdx,%rax)
	jne	.Lhrdbf_2488
	addq	$1, %rax
	cmpq	%rax, %rsi
	ja	.Lhrdbf_2424
	xorl	%eax, %eax
	movl	8(%rsp), %edi
	cmpl	24(%rsp), %r11d
	setb	%al
.Lhrdbf_2426:
	testl	%eax, %eax
	je	.Lhrdbf_2421
	movdqu	-16(%r13,%r9), %xmm0
	movups	%xmm0, 0(%r13,%r9)
	subq	$16, %r9
	jne	.Lhrdbf_2420
.Lhrdbf_2421:
	addq	%r13, %r9
	addq	$1, %rbx
	addq	$16, %r15
	movl	%r11d, (%r9)
	movq	%rdx, 8(%r9)
	jmp	.Lhrdbf_2419
.Lhrdbf_2448:
	movq	$1, (%rsp)
	jmp	.Lhrdbf_2416
.Lhrdbf_2488:
	sbbl	%eax, %eax
	movl	8(%rsp), %edi
	shrl	$31, %eax
	jmp	.Lhrdbf_2426
.Lhrdbf_2487:
	movq	40(%rsp), %rcx
	xorl	%eax, %eax
	addq	$1024, %rcx
	movq	%rcx, 24(%rsp)
.Lhrdbf_2428:
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, (%r12,%rax)
	addq	$1, %rax
	cmpq	%rax, 24(%rsp)
	ja	.Lhrdbf_2428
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
.Lhrdbf_2429:
	cmpq	%r15, (%rsp)
	je	.Lhrdbf_2489
	cmpq	%r15, 48(%rsp)
	je	.Lhrdbf_2450
	movq	16(%rsp), %rax
	leaq	(%rax,%rbp), %r14
	movq	%r14, 8(%rsp)
.Lhrdbf_2430:
	movq	8(%rsp), %r9
	movq	%rdx, %rax
	leaq	512(%rdx), %r11
	movq	%r9, %rcx
	subq	%rbp, %rcx
	movq	%rcx, %rbx
	movq	%r9, %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2431:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %r11
	jne	.Lhrdbf_2431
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
	je	.Lhrdbf_2451
	movl	32(%rsp), %eax
	subl	$1024, %eax
.Lhrdbf_2432:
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
	je	.Lhrdbf_2438
	movq	8(%rsp), %rcx
	movq	96(%rsp), %rax
	movq	%rbp, %r9
	salq	$4, %r9
	salq	$4, %rcx
	leaq	(%rax,%rdx), %rbx
	addq	%r13, %r9
	leaq	0(%r13,%rcx), %rax
	movq	%rax, 8(%rsp)
.Lhrdbf_2437:
	movq	%rsi, 104(%rsp)
	movl	(%r9), %ebp
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2435:
	leal	0(,%rax,8), %ecx
	movq	%rbp, %rsi
	shrq	%cl, %rsi
	movb	%sil, 24(%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %r8d
	ja	.Lhrdbf_2435
	movq	104(%rsp), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2436:
	movq	8(%r9), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	jne	.Lhrdbf_2436
	addq	$16, %r9
	subq	%rsi, %rbx
	addq	56(%rsp), %rdx
	cmpq	%r9, 8(%rsp)
	jne	.Lhrdbf_2437
.Lhrdbf_2438:
	addl	$512, 32(%rsp)
	addq	$1, %r15
	movq	%r14, %rbp
	movq	%r11, %rdx
	jmp	.Lhrdbf_2429
.Lhrdbf_2451:
	orl	$-1, %eax
	jmp	.Lhrdbf_2432
.Lhrdbf_2450:
	movq	16(%rsp), %rax
	movq	%r10, 8(%rsp)
	leaq	(%rax,%rbp), %r14
	jmp	.Lhrdbf_2430
.Lhrdbf_2489:
	movq	24(%rsp), %rcx
	movq	(%rsp), %rax
	movq	%rcx, %rbx
	cmpq	$1, %rax
	jbe	.Lhrdbf_2440
	salq	$9, %rax
	leaq	(%rax,%rcx), %rbx
	leaq	(%r12,%rbx), %rdx
	leaq	512(%rdx), %rcx
	movq	%rdx, %rax
.Lhrdbf_2441:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_2441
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
.Lhrdbf_2444:
	cmpq	%r11, %r15
	movq	%r14, %rcx
	leaq	(%r9,%rbp), %r8
	movq	%r9, %rdx
	cmove	%r10, %rcx
	salq	$4, %rcx
	leaq	-16(%r13,%rcx), %rdi
	xorl	%ecx, %ecx
.Lhrdbf_2443:
	movq	8(%rdi), %r9
	movzbl	(%r9,%rcx), %r9d
	movb	%r9b, 12(%r8,%rcx)
	addq	$1, %rcx
	cmpl	%ecx, 88(%rsp)
	ja	.Lhrdbf_2443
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
	jne	.Lhrdbf_2444
.Lhrdbf_2440:
	movq	40(%rsp), %rax
	movq	(%rsp), %rcx
	movl	%ebx, (%r12,%rax)
	xorl	%eax, %eax
	cmpq	$1, %rcx
	seta	%al
	addq	%rcx, %rax
	salq	$9, %rax
	addq	24(%rsp), %rax
	jmp	.Lhrdbf_2402
	.size	hrcdx_build, .-hrcdx_build
	.p2align 4
	.type	hrntx_file_rebuild, @function
hrntx_file_rebuild:
.Lhrdbf_entry_hrntx_file_rebuild:
	movq	(%rdi), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbf_2515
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
	movl	68(%rdi), %r11d
	movq	%rbp, %r15
	leaq	0(,%rbp,8), %rcx
	movq	%rcx, 8(%rsp)
	salq	$4, %r15
	testl	%r11d, %r11d
	je	.Lhrdbf_2492
	movq	48(%rbx), %rax
	movq	32(%rdi), %rdi
	movq	$512, 72(%rsp)
	cmpq	$2047, %rax
	jbe	.Lhrdbf_2547
	testl	$511, %eax
	jne	.Lhrdbf_2547
	movl	(%rdi), %edx
	cmpl	$1023, %edx
	jbe	.Lhrdbf_2547
	testl	$511, %edx
	jne	.Lhrdbf_2547
	subq	$512, %rax
	cmpq	%rax, %rdx
	jbe	.Lhrdbf_2550
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2547:
	movl	$1, %r8d
.Lhrdbf_2490:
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
.Lhrdbf_2492:
	movzwl	18(%rdx), %edx
	testl	%ebp, %ebp
	jne	.Lhrdbf_2503
	movl	$4, %r8d
	testw	%dx, %dx
	je	.Lhrdbf_2490
	movq	$1, 32(%rsp)
	movq	$2048, 16(%rsp)
.Lhrdbf_2504:
	movzwl	30(%rbx), %eax
	salq	$4, %rax
	movzbl	75(%rax,%r12), %eax
	cmpb	$64, %al
	je	.Lhrdbf_2520
	movq	$0, 24(%rsp)
	cmpb	$84, %al
	je	.Lhrdbf_2520
.Lhrdbf_2506:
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
	jbe	.Lhrdbf_2546
	testq	%r13, %r13
	je	.Lhrdbf_2546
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
	jbe	.Lhrdbf_2508
	testq	%r14, %r14
	je	.Lhrdbf_2508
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
	jne	.Lhrdbf_2511
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r13, %rdi
	movq	%r15, %rdx
	movq	%r8, %rax
.Lhrdbf_2549:
	syscall
	movq	40(%rsp), %rsi
	movq	%r8, %rax
	subq	8(%rsp), %rsi
	movq	%r14, %rdi
	addq	32(%rsp), %rsi
	syscall
	movl	$1, %r8d
	jmp	.Lhrdbf_2490
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2503:
	movzwl	%dx, %ecx
	leal	-1(%rbp,%rdx), %eax
	xorl	%edx, %edx
	movl	$4, %r8d
	divq	%rcx
	cmpq	%rcx, %rax
	ja	.Lhrdbf_2490
	cmpq	$1, %rax
	jbe	.Lhrdbf_2505
	leaq	2(%rax), %rdx
	addq	$9, %rax
	salq	$10, %rdx
	shrq	$3, %rax
	movq	%rdx, 16(%rsp)
	movq	%rax, 32(%rsp)
	jmp	.Lhrdbf_2504
.Lhrdbf_2497:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r14, %rdi
	movq	24(%rsp), %rsi
	syscall
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2546:
	movl	$8, %r8d
	jmp	.Lhrdbf_2490
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2520:
	movq	%rbp, %rax
	salq	$4, %rax
	addq	%rbp, %rax
	movq	%rax, 24(%rsp)
	jmp	.Lhrdbf_2506
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2515:
	movl	$6, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2508:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r13, %rdi
	syscall
	movl	$8, %r8d
	jmp	.Lhrdbf_2490
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2550:
	leaq	(%rdi,%rdx), %r13
	movl	$10, %esi
	leaq	80(%rsp), %rdx
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrdbf_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbf_2547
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
	jne	.Lhrdbf_2547
	movl	68(%rsp), %ecx
	movq	%rcx, %rax
	cmpl	$1023, %ecx
	jbe	.Lhrdbf_2547
	andl	$511, %eax
	movl	%eax, 16(%rsp)
	jne	.Lhrdbf_2547
	movq	48(%rbx), %rax
	subq	$1024, %rax
	cmpq	%rcx, %rax
	jb	.Lhrdbf_2547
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
	jnb	.Lhrdbf_2546
	testq	%rax, %rax
	je	.Lhrdbf_2546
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
	jbe	.Lhrdbf_2497
	testq	%r13, %r13
	je	.Lhrdbf_2497
	movq	32(%rbx), %rsi
	movq	%r15, %r9
	movq	%r13, %r8
	movq	%r12, %rcx
	movq	%rbx, %rdx
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrcdx_build
	movq	%rax, %r15
	testq	%rax, %rax
	jne	.Lhrdbf_2499
	movl	$11, %r8d
	movq	24(%rsp), %rsi
	movq	%r14, %rdi
	movq	%r15, %rdx
	movq	%r8, %rax
.Lhrdbf_2548:
	syscall
	movq	32(%rsp), %rsi
	movq	%r8, %rax
	movq	%r13, %rdi
	syscall
	jmp	.Lhrdbf_2547
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2511:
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
	jne	.Lhrdbf_2551
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2513
	movq	48(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_2513:
	movq	40(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2514
	movq	56(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_2514:
	movq	56(%rsp), %rax
	movdqa	112(%rsp), %xmm1
	movq	%r13, 32(%rbx)
	movdqa	128(%rsp), %xmm2
	movq	%r15, 48(%rbx)
	movq	%r14, 40(%rbx)
	movq	%rax, 56(%rbx)
	movl	$1, 64(%rbx)
	movups	%xmm1, (%rbx)
	movups	%xmm2, 16(%rbx)
	jmp	.Lhrdbf_2490
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2505:
	movq	$1, 32(%rsp)
	addq	$1, %rax
	salq	$10, %rax
	movq	%rax, 16(%rsp)
	jmp	.Lhrdbf_2504
.Lhrdbf_2551:
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r13, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.Lhrdbf_2549
.Lhrdbf_2499:
	movl	16(%rsp), %eax
	movl	$8, %ecx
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
	je	.Lhrdbf_2500
	movl	$11, %r8d
	movq	24(%rsp), %rsi
	movq	%r14, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.Lhrdbf_2548
.Lhrdbf_2500:
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2501
	movq	48(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_2501:
	movq	40(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2502
	movq	56(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_2502:
	movq	32(%rsp), %rax
	movdqa	112(%rsp), %xmm3
	movq	%r14, 32(%rbx)
	movdqa	128(%rsp), %xmm4
	movq	%r15, 48(%rbx)
	movq	%r13, 40(%rbx)
	movq	%rax, 56(%rbx)
	movl	$1, 64(%rbx)
	movups	%xmm3, (%rbx)
	movups	%xmm4, 16(%rbx)
	jmp	.Lhrdbf_2490
	.size	hrntx_file_rebuild, .-hrntx_file_rebuild
	.section	.rodata
	.align 8
.Lhrdbf_C94:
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
	imulq	$41568, %rbp, %rdi
	cmpq	$0, hrdbf_wa_tab+33192(%rdi)
	je	.Lhrdbf_2552
	leaq	hrdbf_wa_tab(%rdi), %rbx
	addq	$hrdbf_wa_tab+33192, %rdi
	movq	%rbx, %rsi
	call .Lhrdbf_entry_hrntx_file_rebuild
	testl	%eax, %eax
	jne	.Lhrdbf_2563
	movl	33216(%rbx), %ecx
	movq	24(%rbx), %rsi
	movq	%rcx, 33264(%rbx)
	testq	%rcx, %rcx
	je	.Lhrdbf_2555
	movq	33208(%rbx), %rdi
	xorl	%eax, %eax
	jmp	.Lhrdbf_2557
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2556:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbf_2555
.Lhrdbf_2557:
	movl	(%rdi,%rax,8), %edx
	cmpq	%rsi, %rdx
	jne	.Lhrdbf_2556
	imulq	$41568, %rbp, %rbp
	movq	%rax, hrdbf_wa_tab+33264(%rbp)
.Lhrdbf_2555:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	jmp .Lhrdbf_entry_hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2552:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_2563:
	movl	$.Lhrdbf_C94, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_rebuild_index, .-hrdbf_app_rebuild_index
	.section	.rodata
.Lhrdbf_C95:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,108,117,115,104,32,102,97,105,108,101,100,10,0
.Lhrdbf_C96:
	.byte 104,98,99,58,32,68,66,70,47,78,84,88,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_close
	.type	hrdbf_app_close, @function
hrdbf_app_close:
.Lhrdbf_entry_hrdbf_app_close:
	endbr64
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$41568, %rbx, %rsi
	movl	hrdbf_wa_tab+33256(%rsi), %eax
	leaq	33192(%rsi), %r12
	leaq	hrdbf_wa_tab+33192(%rsi), %rbp
	testl	%eax, %eax
	je	.Lhrdbf_2565
	cmpq	$0, hrdbf_wa_tab+33224(%rsi)
	je	.Lhrdbf_2565
	cmpq	$0, hrdbf_wa_tab+33240(%rsi)
	je	.Lhrdbf_2565
	addq	$hrdbf_wa_tab+37392, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_flush.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_2581
.Lhrdbf_2565:
	imulq	$41568, %rbx, %r8
	movq	$0, hrdbf_wa_tab(%r12)
	movq	$0, 8(%rbp)
	movq	$0, 16(%rbp)
	addq	$hrdbf_wa_tab, %r8
	movq	$0, 24(%rbp)
	xorl	%ebp, %ebp
	movq	33224(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2566
	movq	33240(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	movl	$7, %ebp
	testq	%rax, %rax
	js	.Lhrdbf_2566
	movq	$0, 33224(%r8)
	xorl	%ebp, %ebp
	movq	$0, 33240(%r8)
.Lhrdbf_2566:
	imulq	$41568, %rbx, %rbx
	addq	$hrdbf_wa_tab, %rbx
	movq	33232(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2567
	movq	33248(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2568
	movq	$0, 33232(%rbx)
	movq	$0, 33248(%rbx)
.Lhrdbf_2567:
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$41568, %r10, %r10
	addq	$hrdbf_wa_tab, %r10
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrdbf_file_close
	movb	$0, 37392(%r10)
	movq	$0, 33264(%r10)
	orl	%ebp, %eax
	movq	$0, 33272(%r10)
	movq	$0, 41488(%r10)
	movq	$0, 41560(%r10)
	jne	.Lhrdbf_2570
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
.Lhrdbf_2581:
	movl	$.Lhrdbf_C95, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2568:
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$41568, %r10, %r10
	addq	$hrdbf_wa_tab, %r10
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrdbf_file_close
	movb	$0, 37392(%r10)
	movq	$0, 33264(%r10)
	movq	$0, 33272(%r10)
	movq	$0, 41488(%r10)
	movq	$0, 41560(%r10)
.Lhrdbf_2570:
	movl	$.Lhrdbf_C96, %edi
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
.Lhrdbf_2583:
	movl	%ebx, hrdbf_wa_cur(%rip)
	addl	$1, %ebx
	call .Lhrdbf_entry_hrdbf_app_close
	cmpl	$8, %ebx
	jne	.Lhrdbf_2583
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
	ja	.Lhrdbf_2587
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_2589
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2588:
	movzbl	(%rdi,%rax), %edx
	addq	$1, %rax
	movb	%dl, hrdbf_app_stage-1(%rax)
	cmpq	%rax, %rsi
	jne	.Lhrdbf_2588
.Lhrdbf_2589:
	movq	%rsi, hrdbf_app_stage_len(%rip)
	movl	$1, hrdbf_app_stage_set(%rip)
	ret
.Lhrdbf_2587:
	movl	$.Lhrdbf_C90, %edi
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
.Lhrdbf_C97:
	.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,32,111,117,116,115,105,100,101,32,116,104,101,32,56,32,115,117,112,112,111,114,116,101,100,32,119,111,114,107,97,114,101,97,115,10,0
	.align 8
.Lhrdbf_C98:
	.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,32,48,32,119,105,116,104,32,97,108,108,32,56,32,115,117,112,112,111,114,116,101,100,32,119,111,114,107,97,114,101,97,115,32,111,112,101,110,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_select
	.type	hrdbf_app_select, @function
hrdbf_app_select:
.Lhrdbf_entry_hrdbf_app_select:
	endbr64
	testq	%rdi, %rdi
	jne	.Lhrdbf_2598
	movl	$hrdbf_wa_tab+40, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2600:
	cmpb	$0, (%rax)
	je	.Lhrdbf_2599
	addl	$1, %edi
	addq	$41568, %rax
	cmpl	$8, %edi
	jne	.Lhrdbf_2600
	movl	$.Lhrdbf_C98, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2598:
	leaq	-1(%rdi), %rax
	cmpq	$7, %rax
	ja	.Lhrdbf_2606
	subl	$1, %edi
.Lhrdbf_2599:
	movl	%edi, hrdbf_wa_cur(%rip)
	ret
.Lhrdbf_2606:
	movl	$.Lhrdbf_C97, %edi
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
	jmp	.Lhrdbf_2613
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2608:
	addl	$1, %r10d
	addq	$41568, %rcx
	cmpl	$8, %r10d
	je	.Lhrdbf_2620
.Lhrdbf_2613:
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.Lhrdbf_2608
	cmpq	%rsi, hrdbf_wa_tab+41560(%rcx)
	jne	.Lhrdbf_2608
	testq	%rsi, %rsi
	je	.Lhrdbf_2609
	xorl	%edx, %edx
	jmp	.Lhrdbf_2612
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2621:
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	je	.Lhrdbf_2609
.Lhrdbf_2612:
	movzbl	(%rdi,%rdx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	cmpb	%al, hrdbf_wa_tab+41496(%rdx,%rcx)
	je	.Lhrdbf_2621
	cmpq	%rsi, %rdx
	jne	.Lhrdbf_2608
.Lhrdbf_2609:
	leal	1(%r10), %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2620:
	xorl	%eax, %eax
	ret
	.size	hrdbf_app_alias_area, .-hrdbf_app_alias_area
	.section	.rodata
	.align 8
.Lhrdbf_C99:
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
	je	.Lhrdbf_2624
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	ret
.Lhrdbf_2624:
	movl	$.Lhrdbf_C99, %edi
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
	je	.Lhrdbf_2625
	movl	hrdbf_wa_cur(%rip), %edx
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	leaq	1(%rdx), %rax
.Lhrdbf_2625:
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
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	setne	%al
	movzbl	%al, %eax
	ret
	.size	hrdbf_app_used, .-hrdbf_app_used
	.section	.rodata
.Lhrdbf_C100:
	.string	""
	.section	.rodata
	.align 8
.Lhrdbf_C101:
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
	jne	.Lhrdbf_2633
	movl	%eax, %edi
	imulq	$41568, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	jne	.Lhrdbf_2640
.Lhrdbf_2638:
	xorl	%esi, %esi
	movl	$.Lhrdbf_C100, %edi
.Lhrdbf_2635:
	call	*%rdx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.Lhrdbf_2641
	movl	$4, %eax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2633:
	subq	$1, %rdi
	cmpq	$7, %rdi
	ja	.Lhrdbf_2638
	imulq	$41568, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_2638
.Lhrdbf_2640:
	movq	41560(%rdi), %rsi
	addq	$41496, %rdi
	jmp	.Lhrdbf_2635
.Lhrdbf_2641:
	movl	$.Lhrdbf_C101, %edi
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
	js	.Lhrdbf_2642
	setne	%dl
	movzbl	%dl, %edx
	movl	%edx, hrdbf_app_set_del(%rip)
.Lhrdbf_2642:
	ret
	.size	hrdbf_app_setdel, .-hrdbf_app_setdel
	.section	.rodata
	.align 8
.Lhrdbf_C102:
	.byte 104,98,99,58,32,83,69,84,32,68,69,76,69,84,69,68,32,79,78,32,119,105,116,104,32,97,110,32,97,99,116,105,118,101,32,105,110,100,101,120,32,111,114,100,101,114,32,105,115,32,111,117,116,115,105,100,101,32,116,104,101,32,97,100,109,105,116,116,101,100,32,115,117,98,115,101,116,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_top
	.type	hrdbf_app_top, @function
hrdbf_app_top:
.Lhrdbf_entry_hrdbf_app_top:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rdi
	je	.Lhrdbf_2657
	movl	hrdbf_app_set_del(%rip), %r8d
	movl	$0, 33272(%rdi)
	testl	%r8d, %r8d
	jne	.Lhrdbf_2658
	cmpq	$0, 33192(%rdi)
	je	.Lhrdbf_2653
	movl	33276(%rdi), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_2654
.Lhrdbf_2653:
	imulq	$41568, %rax, %rax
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
.Lhrdbf_2654:
	movq	$0, 33264(%rdi)
	call .Lhrdbf_entry_hrdbf_app_order_sync
	movl	33216(%rdi), %eax
	testl	%eax, %eax
	sete	38(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2658:
	cmpq	$0, 33192(%rdi)
	je	.Lhrdbf_2647
	movl	33276(%rdi), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_2648
.Lhrdbf_2647:
	imulq	$41568, %rax, %rcx
	movl	hrdbf_wa_tab+16(%rcx), %edi
	testq	%rdi, %rdi
	je	.Lhrdbf_2655
	movzwl	hrdbf_wa_tab+32(%rcx), %edx
	movzwl	hrdbf_wa_tab+34(%rcx), %r8d
	addq	hrdbf_wa_tab(%rcx), %rdx
	movl	$1, %ecx
	jmp	.Lhrdbf_2650
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2651:
	leaq	1(%rcx), %rsi
	addq	%r8, %rdx
	cmpq	%rdi, %rcx
	je	.Lhrdbf_2659
	movq	%rsi, %rcx
.Lhrdbf_2650:
	cmpb	$42, (%rdx)
	je	.Lhrdbf_2651
	cmpq	%rdi, %rcx
	seta	%dl
.Lhrdbf_2649:
	imulq	$41568, %rax, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movb	%dl, hrdbf_wa_tab+39(%rax)
	movb	%dl, hrdbf_wa_tab+38(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2659:
	cmpq	%rcx, %rsi
	movq	%rsi, %rcx
	seta	%dl
	jmp	.Lhrdbf_2649
.Lhrdbf_2655:
	movl	$1, %edx
	movl	$1, %ecx
	jmp	.Lhrdbf_2649
.Lhrdbf_2657:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2648:
	movl	$.Lhrdbf_C102, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_top, .-hrdbf_app_top
	.p2align 4
	.globl	hrdbf_app_bottom
	.type	hrdbf_app_bottom, @function
hrdbf_app_bottom:
.Lhrdbf_entry_hrdbf_app_bottom:
	endbr64
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$41568, %rdi, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.Lhrdbf_2675
	movl	$0, 33272(%rax)
	movl	hrdbf_app_set_del(%rip), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_2676
	cmpq	$0, 33192(%rax)
	je	.Lhrdbf_2667
	movl	33276(%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbf_2667
	movl	33216(%rax), %r8d
	xorl	%ecx, %ecx
	leal	-1(%r8), %edx
	testl	%r8d, %r8d
	cmove	%rcx, %rdx
	movq	%rdx, 33264(%rax)
	call .Lhrdbf_entry_hrdbf_app_order_sync
	testl	%r8d, %r8d
	sete	%al
	imulq	$41568, %rdi, %rdi
	movb	%al, hrdbf_wa_tab+38(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2667:
	imulq	$41568, %rdi, %rdx
	movl	$1, %ecx
	movl	hrdbf_wa_tab+16(%rdx), %eax
	addq	$hrdbf_wa_tab, %rdx
	testl	%eax, %eax
	cmovne	%eax, %ecx
	sete	%al
	imulq	$41568, %rdi, %rdi
	movb	%al, 39(%rdx)
	movl	%ecx, %esi
	movq	%rsi, 24(%rdx)
	movb	%al, hrdbf_wa_tab+38(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2676:
	cmpq	$0, 33192(%rax)
	je	.Lhrdbf_2663
	movl	33276(%rax), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_2677
.Lhrdbf_2663:
	imulq	$41568, %rdi, %rax
	movl	hrdbf_wa_tab+16(%rax), %r9d
	leaq	hrdbf_wa_tab(%rax), %rdx
	movq	%r9, %rcx
	jmp	.Lhrdbf_2665
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2679:
	movzwl	34(%rdx), %eax
	movzwl	32(%rdx), %r8d
	leaq	-1(%rcx), %rsi
	imulq	%rsi, %rax
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%r8)
	jne	.Lhrdbf_2678
	movq	%rsi, %rcx
.Lhrdbf_2665:
	testq	%rcx, %rcx
	jne	.Lhrdbf_2679
	imulq	$41568, %rdi, %rax
	addq	$1, %r9
	imulq	$41568, %rdi, %rdi
	movq	%r9, hrdbf_wa_tab+24(%rax)
	movb	$1, hrdbf_wa_tab+39(%rax)
	movl	$1, %eax
	movb	%al, hrdbf_wa_tab+38(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2678:
	imulq	$41568, %rdi, %rdi
	xorl	%eax, %eax
	movq	%rcx, 24(%rdx)
	movb	$0, 39(%rdx)
	movb	%al, hrdbf_wa_tab+38(%rdi)
	ret
.Lhrdbf_2675:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2677:
	movl	$.Lhrdbf_C102, %edi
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
	imulq	$41568, %r9, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.Lhrdbf_2722
	movl	hrdbf_app_set_del(%rip), %r8d
	movl	$0, 33272(%rax)
	testl	%r8d, %r8d
	jne	.Lhrdbf_2723
	cmpq	$0, 33192(%rax)
	je	.Lhrdbf_2695
	movl	33276(%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbf_2695
	testq	%rdi, %rdi
	je	.Lhrdbf_2680
	movb	$0, 38(%rax)
	jle	.Lhrdbf_2697
	movl	33216(%rax), %edx
	movq	33264(%rax), %rcx
	movq	%rdx, %rdi
	subq	33264(%rax), %rdi
	addq	%rsi, %rcx
	cmpq	%rsi, %rdi
	cmovnb	%rcx, %rdx
	movq	%rdx, 33264(%rax)
.Lhrdbf_2699:
	jmp .Lhrdbf_entry_hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2695:
	imulq	$41568, %r9, %rdi
	addq	$hrdbf_wa_tab, %rdi
	jmp .Lhrdbf_entry_hrdbf_skip
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2723:
	cmpq	$0, 33192(%rax)
	je	.Lhrdbf_2683
	movl	33276(%rax), %edi
	testl	%edi, %edi
	jne	.Lhrdbf_2724
.Lhrdbf_2683:
	testq	%rsi, %rsi
	jne	.Lhrdbf_2725
.Lhrdbf_2680:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2725:
	imulq	$41568, %r9, %rdx
	movq	%rsi, %r8
	addq	$hrdbf_wa_tab, %rdx
	movb	$0, 38(%rdx)
	testq	%rsi, %rsi
	jle	.Lhrdbf_2685
	movl	16(%rdx), %edi
	movq	24(%rdx), %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2703:
	cmpq	%rcx, %rdi
	jnb	.Lhrdbf_2686
	jmp	.Lhrdbf_2726
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2728:
	movzwl	34(%rdx), %eax
	imulq	%rsi, %rax
	movzwl	32(%rdx), %esi
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%rsi)
	jne	.Lhrdbf_2727
.Lhrdbf_2686:
	movq	%rcx, %rsi
	addq	$1, %rcx
	cmpq	%rcx, %rdi
	jnb	.Lhrdbf_2728
	imulq	$41568, %r9, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movb	$1, hrdbf_wa_tab+39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2697:
	movq	%rdi, %rcx
	movq	33264(%rax), %rdx
	negq	%rcx
	cmpq	%rcx, %rdx
	jnb	.Lhrdbf_2700
	movq	$0, 33264(%rax)
	movb	$1, 38(%rax)
	jmp	.Lhrdbf_2699
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2727:
	movq	%rcx, 24(%rdx)
	subq	$1, %r8
	jne	.Lhrdbf_2703
.Lhrdbf_2720:
	movb	$0, 39(%rdx)
	ret
.Lhrdbf_2700:
	addq	%rdi, %rdx
	movq	%rdx, 33264(%rax)
	jmp	.Lhrdbf_2699
.Lhrdbf_2685:
	movl	16(%rdx), %edi
	movq	24(%rdx), %rcx
	negq	%rsi
	leal	1(%rdi), %r10d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2701:
	cmpq	%r10, %rcx
	cmova	%r10, %rcx
	jmp	.Lhrdbf_2692
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2689:
	movzwl	34(%rdx), %eax
	subq	$2, %r8
	imulq	%r8, %rax
	movzwl	32(%rdx), %r8d
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%r8)
	jne	.Lhrdbf_2729
.Lhrdbf_2692:
	movq	%rcx, %r8
	subq	$1, %rcx
	jne	.Lhrdbf_2689
	movl	%edi, %edx
	testq	%rdx, %rdx
	je	.Lhrdbf_2705
	imulq	$41568, %r9, %rcx
	leaq	1(%rdx), %r8
	movzwl	hrdbf_wa_tab+32(%rcx), %eax
	movzwl	hrdbf_wa_tab+34(%rcx), %esi
	addq	hrdbf_wa_tab(%rcx), %rax
	movl	$1, %ecx
	jmp	.Lhrdbf_2691
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2694:
	leaq	1(%rcx), %rdi
	addq	%rsi, %rax
	cmpq	%rcx, %rdx
	je	.Lhrdbf_2706
	movq	%rdi, %rcx
.Lhrdbf_2691:
	cmpb	$42, (%rax)
	je	.Lhrdbf_2694
.Lhrdbf_2690:
	imulq	$41568, %r9, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movl	$1, %ecx
	movw	%cx, hrdbf_wa_tab+38(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2729:
	movq	%rcx, 24(%rdx)
	subq	$1, %rsi
	jne	.Lhrdbf_2701
	jmp	.Lhrdbf_2720
.Lhrdbf_2726:
	imulq	$41568, %r9, %r9
	movb	$1, hrdbf_wa_tab+39(%r9)
	ret
.Lhrdbf_2705:
	movl	$1, %ecx
	jmp	.Lhrdbf_2690
.Lhrdbf_2706:
	movq	%r8, %rcx
	jmp	.Lhrdbf_2690
.Lhrdbf_2722:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2724:
	movl	$.Lhrdbf_C102, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_skip, .-hrdbf_app_skip
	.section	.rodata
	.align 8
.Lhrdbf_C103:
	.byte 104,98,99,58,32,67,68,88,32,100,105,114,101,99,116,32,99,104,97,114,97,99,116,101,114,32,107,101,121,32,102,105,101,108,100,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,60,61,50,52,48,10,0
	.align 8
.Lhrdbf_C104:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,114,101,97,100,45,111,110,108,121,32,111,112,101,110,32,114,101,106,101,99,116,101,100,32,40,115,117,98,115,101,116,44,32,102,111,114,109,97,116,44,32,68,66,70,32,109,105,115,109,97,116,99,104,44,32,115,105,122,101,32,111,114,32,73,47,79,41,10,0
	.align 8
.Lhrdbf_C105:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,105,108,101,110,97,109,101,32,108,101,110,103,116,104,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbf_C106:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,105,108,101,110,97,109,101,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.align 8
.Lhrdbf_C107:
	.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,111,110,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,109,97,105,110,116,101,110,97,110,99,101,41,10,0
	.align 8
.Lhrdbf_C108:
	.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,112,114,101,115,101,110,116,32,98,117,116,32,110,111,116,32,97,100,109,105,116,116,101,100,32,40,111,110,101,32,116,97,103,44,32,115,117,98,115,101,116,44,32,115,105,122,101,32,111,114,32,102,111,114,109,97,116,41,10,0
	.align 8
.Lhrdbf_C109:
	.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
	.align 8
.Lhrdbf_C110:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
	.align 8
.Lhrdbf_C111:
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
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$41568, %r8, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_2792
	leaq	-1(%rsi), %rax
	movq	%rsi, %rbx
	cmpq	$4090, %rax
	ja	.Lhrdbf_2793
	xorl	%edx, %edx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2732:
	movzbl	(%rdi,%rax), %ecx
	testb	%cl, %cl
	je	.Lhrdbf_2794
	movb	%cl, (%rsp,%rax)
	addq	$1, %rax
	cmpb	$47, %cl
	cmove	%rax, %rdx
	cmpq	%rbx, %rax
	jne	.Lhrdbf_2732
	movq	%rbx, %rax
	xorl	%ecx, %ecx
	cmpq	%rbx, %rdx
	jnb	.Lhrdbf_2735
	movl	$1, %esi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2737:
	cmpb	$46, (%rdi,%rdx)
	cmove	%rdx, %rax
	cmove	%esi, %ecx
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	jne	.Lhrdbf_2737
.Lhrdbf_2735:
	imulq	$41568, %r8, %r10
	movl	hrdbf_wa_tab+33280(%r10), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_2795
.Lhrdbf_2738:
	imulq	$41568, %r8, %rax
	leaq	hrdbf_wa_tab(%rax), %rdx
	movl	hrdbf_wa_tab+41492(%rax), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_2796
	cmpq	$0, 33192(%rdx)
	jne	.Lhrdbf_2797
	testl	%ecx, %ecx
	je	.Lhrdbf_2798
.Lhrdbf_2749:
	imulq	$41568, %r8, %r8
	movb	$0, (%rsp,%rbx)
	leaq	hrdbf_wa_tab+33192(%r8), %rbp
	leaq	hrdbf_wa_tab(%r8), %r10
	movq	$0, hrdbf_wa_tab+33192(%r8)
	movq	$0, 8(%rbp)
	movq	$0, 16(%rbp)
	movq	$0, 24(%rbp)
	movq	33224(%r10), %r12
	testq	%r12, %r12
	je	.Lhrdbf_2751
	movl	$11, %r8d
	movq	33240(%r10), %rsi
	xorl	%edx, %edx
	movq	%r12, %rdi
	movq	%r8, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2799
	movq	33232(%r10), %rdi
	movq	$0, 33224(%r10)
	movq	$0, 33240(%r10)
	testq	%rdi, %rdi
	je	.Lhrdbf_2756
	movq	33248(%r10), %rsi
	movq	%r8, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2759
.Lhrdbf_2791:
	movq	$0, 33232(%r10)
	movq	$0, 33248(%r10)
.Lhrdbf_2756:
	movl	%r9d, %ecx
	movq	%r10, %rdx
	movq	%rsp, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_open.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_2800
	movl	hrdbf_wa_cur(%rip), %esi
	xorl	%eax, %eax
	imulq	$41568, %rsi, %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2760:
	movzbl	(%rsp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37392(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %rbx
	jne	.Lhrdbf_2760
	imulq	$41568, %rsi, %rsi
	movl	$1, hrdbf_wa_tab+33276(%rsi)
	call .Lhrdbf_entry_hrdbf_app_top
.Lhrdbf_2789:
	addq	$4104, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2795:
	cmpq	%rax, hrdbf_wa_tab+37384(%r10)
	jne	.Lhrdbf_2738
	testq	%rax, %rax
	je	.Lhrdbf_2739
	movl	$1, %r11d
	xorl	%esi, %esi
	xorl	%r13d, %r13d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2742:
	movzbl	(%rdi,%rsi), %edx
	leal	-97(%rdx), %r12d
	leal	-32(%rdx), %ebp
	cmpb	$26, %r12b
	cmovb	%ebp, %edx
	cmpb	%dl, hrdbf_wa_tab+33284(%r10,%rsi)
	cmovne	%r13d, %r11d
	addq	$1, %rsi
	cmpq	%rax, %rsi
	jne	.Lhrdbf_2742
	testl	%r11d, %r11d
	je	.Lhrdbf_2738
.Lhrdbf_2739:
	imulq	$41568, %r8, %rdx
	movl	hrdbf_wa_tab+41488(%rdx), %eax
	addq	$hrdbf_wa_tab, %rdx
	cmpl	$1, %eax
	je	.Lhrdbf_2801
	cmpl	$2, %eax
	je	.Lhrdbf_2802
	cmpl	$3, %eax
	je	.Lhrdbf_2803
	cmpl	$4, %eax
	jne	.Lhrdbf_2738
	movl	$.Lhrdbf_C109, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2798:
	cmpl	$1, %r9d
	movb	$46, (%rsp,%rbx)
	sbbl	%edx, %edx
	andl	$11, %edx
	addl	$99, %edx
	cmpl	$1, %r9d
	sbbl	%eax, %eax
	movb	%dl, 1(%rsp,%rbx)
	leaq	3(%rbx), %rdx
	andl	$16, %eax
	addl	$100, %eax
	movb	%al, 2(%rsp,%rbx)
	addq	$4, %rbx
	movb	$120, (%rsp,%rdx)
	jmp	.Lhrdbf_2749
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2799:
	movq	33232(%r10), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2759
	movq	33248(%r10), %rsi
	movq	%r8, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2759
	movq	$0, 33232(%r10)
	movl	$.Lhrdbf_C104, %edi
	movq	$0, 33248(%r10)
.Lhrdbf_2754:
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2751:
	movq	33232(%r10), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2756
	movq	33248(%r10), %rsi
	movl	$11, %eax
	movq	%r12, %rdx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_2791
.Lhrdbf_2759:
	movl	$.Lhrdbf_C104, %edi
	jmp	.Lhrdbf_2754
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2801:
	movl	$1, 33276(%rdx)
	call .Lhrdbf_entry_hrdbf_app_top
	jmp	.Lhrdbf_2789
.Lhrdbf_2794:
	movl	$.Lhrdbf_C106, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2802:
	movl	$.Lhrdbf_C107, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2793:
	movl	$.Lhrdbf_C105, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2800:
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$41568, %rdx, %rdx
	cmpl	$0, hrdbf_wa_tab+33280(%rdx)
	je	.Lhrdbf_2759
	cmpl	$3, %eax
	jne	.Lhrdbf_2759
	movl	$.Lhrdbf_C103, %edi
	jmp	.Lhrdbf_2754
.Lhrdbf_2796:
	movl	$.Lhrdbf_C110, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2803:
	movl	$.Lhrdbf_C108, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2792:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2797:
	movl	$.Lhrdbf_C111, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_order_add, .-hrdbf_app_order_add
	.p2align 4
	.globl	hrdbf_app_order_clear
	.type	hrdbf_app_order_clear, @function
hrdbf_app_order_clear:
.Lhrdbf_entry_hrdbf_app_order_clear:
	endbr64
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$41568, %rbx, %rsi
	cmpb	$0, hrdbf_wa_tab+40(%rsi)
	je	.Lhrdbf_2824
	leaq	hrdbf_wa_tab(%rsi), %rax
	leaq	33192(%rsi), %r12
	movl	33256(%rax), %edx
	leaq	hrdbf_wa_tab+33192(%rsi), %rbp
	testl	%edx, %edx
	je	.Lhrdbf_2806
	cmpq	$0, 33224(%rax)
	je	.Lhrdbf_2806
	cmpq	$0, 33240(%rax)
	je	.Lhrdbf_2806
	addq	$hrdbf_wa_tab+37392, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_flush.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_2825
.Lhrdbf_2806:
	imulq	$41568, %rbx, %r8
	movq	$0, hrdbf_wa_tab(%r12)
	movq	$0, 8(%rbp)
	movq	$0, 16(%rbp)
	addq	$hrdbf_wa_tab, %r8
	movq	$0, 24(%rbp)
	movq	33224(%r8), %r10
	testq	%r10, %r10
	je	.Lhrdbf_2807
	movl	$11, %r9d
	movq	33240(%r8), %rsi
	xorl	%edx, %edx
	movq	%r10, %rdi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2808
	movq	33232(%r8), %rdi
	movq	$0, 33224(%r8)
	movq	$0, 33240(%r8)
	testq	%rdi, %rdi
	je	.Lhrdbf_2826
	movq	33248(%r8), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2814
.Lhrdbf_2823:
	movq	$0, 33232(%r8)
	movl	hrdbf_wa_cur(%rip), %ebx
	movq	$0, 33248(%r8)
.Lhrdbf_2813:
	imulq	$41568, %rbx, %rbx
	movl	$0, hrdbf_wa_tab+33276(%rbx)
	movq	$0, hrdbf_wa_tab+33264(%rbx)
	movb	$0, hrdbf_wa_tab+37392(%rbx)
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2808:
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2814
	movq	33248(%r8), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2814
	movq	$0, 33232(%r8)
	movq	$0, 33248(%r8)
.Lhrdbf_2814:
	movl	$.Lhrdbf_C88, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2807:
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2813
	movq	33248(%r8), %rsi
	movl	$11, %eax
	movq	%r10, %rdx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_2823
	jmp	.Lhrdbf_2814
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2826:
	movl	hrdbf_wa_cur(%rip), %ebx
	jmp	.Lhrdbf_2813
.Lhrdbf_2825:
	movl	$.Lhrdbf_C95, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2824:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_order_clear, .-hrdbf_app_order_clear
	.p2align 4
	.globl	hrdbf_app_set_found
	.type	hrdbf_app_set_found, @function
hrdbf_app_set_found:
.Lhrdbf_entry_hrdbf_app_set_found:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2829
	xorl	%eax, %eax
	testq	%rdi, %rdi
	setne	%al
	movl	%eax, 33272(%rdx)
	ret
.Lhrdbf_2829:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_set_found, .-hrdbf_app_set_found
	.p2align 4
	.globl	hrdbf_app_found
	.type	hrdbf_app_found, @function
hrdbf_app_found:
.Lhrdbf_entry_hrdbf_app_found:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2832
	movl	33272(%rdx), %eax
	ret
.Lhrdbf_2832:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_found, .-hrdbf_app_found
	.section	.rodata
	.align 8
.Lhrdbf_C112:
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
	imulq	$41568, %rbp, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_2840
	leaq	hrdbf_wa_tab(%rax), %rbx
	cmpq	$0, 33192(%rbx)
	je	.Lhrdbf_2835
	movl	33276(%rbx), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_2835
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
	movq	%rax, 33264(%rbx)
	movl	12(%rsp), %eax
	movl	%eax, 33272(%rbx)
	call .Lhrdbf_entry_hrdbf_app_order_sync
	movl	33280(%rbx), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.Lhrdbf_2837
	movl	33216(%rbx), %eax
	testl	%eax, %eax
	sete	%al
.Lhrdbf_2837:
	imulq	$41568, %rbp, %rbp
	movb	%al, hrdbf_wa_tab+38(%rbp)
	movslq	12(%rsp), %rax
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_2835:
	movl	$.Lhrdbf_C112, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2840:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_seek, .-hrdbf_app_seek
	.section	.rodata
	.align 8
.Lhrdbf_C113:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,115,101,101,107,32,101,120,112,101,99,116,115,32,97,32,99,104,97,114,97,99,116,101,114,32,107,101,121,32,118,97,108,117,101,10,0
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
	imulq	$41568, %rdx, %rcx
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.Lhrdbf_2902
	movq	%rdi, %rbx
	movq	%rsi, %rdi
	leaq	hrdbf_wa_tab(%rcx), %rsi
	cmpq	$0, 33192(%rsi)
	je	.Lhrdbf_2843
	movl	33276(%rsi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_2843
	movzbl	%bl, %eax
	leal	-2(%rax), %esi
	andl	$-3, %esi
	je	.Lhrdbf_2903
	testl	%eax, %eax
	je	.Lhrdbf_2858
	cmpl	$9, %eax
	je	.Lhrdbf_2858
	cmpl	$5, %eax
	je	.Lhrdbf_2904
	cmpl	$12, %eax
	je	.Lhrdbf_2905
	addq	$hrdbf_wa_tab+33192, %rcx
	cmpl	$17, %eax
	sete	%sil
	cmpl	$11, %eax
	sete	%r8b
	orl	%r8d, %esi
	testq	%rdi, %rdi
	jne	.Lhrdbf_2861
	testb	%sil, %sil
	jne	.Lhrdbf_2866
.Lhrdbf_2861:
	cmpl	$17, %eax
	je	.Lhrdbf_2906
	testb	%sil, %sil
	je	.Lhrdbf_2866
	imulq	$41568, %rdx, %rax
	movzwl	hrdbf_wa_tab+33222(%rax), %eax
	cmpw	$2045, %ax
	ja	.Lhrdbf_2866
	imulq	$2598, %rdx, %rsi
	leaq	4(%rax,%rsi), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+11(%rax), %eax
	cmpb	$64, %al
	je	.Lhrdbf_2876
	cmpb	$84, %al
	jne	.Lhrdbf_2866
.Lhrdbf_2876:
	movq	%rsp, %rbp
	leaq	7(%rsp), %rdx
	movl	$3435973837, %esi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2868:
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
	jne	.Lhrdbf_2868
	movq	%r13, %rcx
	movq	%r12, %rdx
	movl	$8, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_app_seek
	jmp	.Lhrdbf_2841
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2903:
	testq	%rdi, %rdi
	je	.Lhrdbf_2907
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
.Lhrdbf_2904:
	testq	%rbx, %rbx
	js	.Lhrdbf_2908
.Lhrdbf_2851:
	movq	%rdi, %xmm0
	comisd	.Lhrdbf_C10(%rip), %xmm0
	movabs	$9223372036854775807, %rdi
	jbe	.Lhrdbf_2901
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2858:
	imulq	$41568, %rdx, %rdx
	movzwl	hrdbf_wa_tab+33220(%rdx), %esi
	movq	%rsp, %rdx
	call .Lhrdbf_entry_hrdbf_app_pad_ll
	movq	%r13, %rcx
	movq	%r12, %rdx
	movq	%rsp, %rdi
	movq	%rax, %rsi
	call .Lhrdbf_entry_hrdbf_app_seek
.Lhrdbf_2841:
	addq	$296, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2866:
	imulq	$41568, %rdx, %rdx
	movl	24(%rcx), %eax
	movq	%rax, %r8
	leaq	hrdbf_wa_tab(%rdx), %rdi
	movq	%rax, hrdbf_wa_tab+33264(%rdx)
	movl	$0, hrdbf_wa_tab+33272(%rdx)
	call .Lhrdbf_entry_hrdbf_app_order_sync
	orl	33280(%rdi), %r8d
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
.Lhrdbf_2905:
	movzbl	%bh, %ebx
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rdi, %xmm0
	leal	-1(%rbx), %eax
	testl	%ebx, %ebx
	je	.Lhrdbf_2856
	movsd	.Lhrdbf_C0(%rip), %xmm1
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2857:
	divsd	%xmm1, %xmm0
	subl	$1, %eax
	jnb	.Lhrdbf_2857
.Lhrdbf_2856:
	comisd	.Lhrdbf_C10(%rip), %xmm0
	movabs	$9223372036854775807, %rdi
	ja	.Lhrdbf_2858
.Lhrdbf_2901:
	movsd	.Lhrdbf_C11(%rip), %xmm1
	addq	$1, %rdi
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_2858
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_2909
	addsd	.Lhrdbf_C12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.Lhrdbf_2858
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2908:
	movq	(%rdi), %rdi
	jmp	.Lhrdbf_2851
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2906:
	movq	%rdi, %rax
	movl	%edi, %esi
	movq	%rsp, %rbp
	shrq	$32, %rax
	movl	%eax, %r8d
	orl	%edi, %eax
	je	.Lhrdbf_2910
	movq	%rbp, %rdx
	movl	%r8d, %edi
	call .Lhrdbf_entry_hrntx_ts_key.part.0
.Lhrdbf_2865:
	movq	%r13, %rcx
	movq	%r12, %rdx
	movl	$17, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_app_seek
	jmp	.Lhrdbf_2841
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2909:
	subsd	.Lhrdbf_C12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.Lhrdbf_2858
.Lhrdbf_2910:
	movq	%rbp, %rax
	leaq	17(%rsp), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2864:
	movb	$48, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_2864
	jmp	.Lhrdbf_2865
.Lhrdbf_2843:
	movl	$.Lhrdbf_C112, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2902:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2907:
	movl	$.Lhrdbf_C113, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_seek_dyn, .-hrdbf_app_seek_dyn
	.p2align 4
	.globl	hrdbf_app_recno
	.type	hrdbf_app_recno, @function
hrdbf_app_recno:
.Lhrdbf_entry_hrdbf_app_recno:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2913
	movq	24(%rdx), %rax
	ret
.Lhrdbf_2913:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_recno, .-hrdbf_app_recno
	.p2align 4
	.globl	hrdbf_app_valtype_pos
	.type	hrdbf_app_valtype_pos, @function
hrdbf_app_valtype_pos:
.Lhrdbf_entry_hrdbf_app_valtype_pos:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	-1(%rdi), %rsi
	imulq	$2598, %rax, %rax
	leaq	3(%rax,%rdi), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+11(%rdx), %edx
	movl	%edx, %ecx
	andl	$-5, %ecx
	cmpb	$66, %cl
	je	.Lhrdbf_2916
	cmpb	$73, %dl
	jne	.Lhrdbf_2919
.Lhrdbf_2916:
	movl	$hrdbf_app_vt_n, %r8d
.Lhrdbf_2915:
	movq	%r8, %rax
	movl	$1, %edx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2919:
	movl	$hrdbf_app_vt_t, %r8d
	cmpb	$64, %dl
	je	.Lhrdbf_2915
	leaq	4(%rsi,%rax), %r8
	salq	$4, %r8
	addq	$hrdbf_wa_tab+11, %r8
	jmp	.Lhrdbf_2915
	.size	hrdbf_app_valtype_pos, .-hrdbf_app_valtype_pos
	.p2align 4
	.globl	hrdbf_app_lastrec
	.type	hrdbf_app_lastrec, @function
hrdbf_app_lastrec:
.Lhrdbf_entry_hrdbf_app_lastrec:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2922
	movl	16(%rdx), %eax
	ret
.Lhrdbf_2922:
	movl	$.Lhrdbf_C80, %edi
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
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_2923
	movl	hrdbf_wa_tab+16(%rax), %r8d
.Lhrdbf_2923:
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
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2928
	movzwl	36(%rdx), %eax
	ret
.Lhrdbf_2928:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_fcount, .-hrdbf_app_fcount
	.p2align 4
	.globl	hrdbf_app_goto
	.type	hrdbf_app_goto, @function
hrdbf_app_goto:
.Lhrdbf_entry_hrdbf_app_goto:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rcx
	je	.Lhrdbf_2935
	movl	$0, 33272(%rcx)
	testq	%rdi, %rdi
	jle	.Lhrdbf_2931
	movl	16(%rcx), %ecx
	xorl	%edx, %edx
	cmpq	%rdi, %rcx
	jb	.Lhrdbf_2931
.Lhrdbf_2932:
	imulq	$41568, %rax, %rax
	addq	$hrdbf_wa_tab, %rax
	cmpq	$0, 33192(%rax)
	movq	%rdi, 24(%rax)
	movb	%dl, 39(%rax)
	movb	%dl, 38(%rax)
	je	.Lhrdbf_2929
	movl	33276(%rax), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_2936
.Lhrdbf_2929:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2931:
	imulq	$41568, %rax, %rdx
	movl	hrdbf_wa_tab+16(%rdx), %edi
	movl	$1, %edx
	addq	$1, %rdi
	jmp	.Lhrdbf_2932
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2936:
	jmp .Lhrdbf_entry_hrdbf_app_cursor_replant
.Lhrdbf_2935:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_goto, .-hrdbf_app_goto
	.p2align 4
	.globl	hrdbf_app_ordselect
	.type	hrdbf_app_ordselect, @function
hrdbf_app_ordselect:
.Lhrdbf_entry_hrdbf_app_ordselect:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rcx
	je	.Lhrdbf_2946
	testq	%rdi, %rdi
	jle	.Lhrdbf_2939
	cmpq	$0, 33192(%rcx)
	je	.Lhrdbf_2947
	cmpq	$1, %rdi
	jne	.Lhrdbf_2939
	movl	$1, 33276(%rcx)
	movq	24(%rcx), %rdi
	jmp .Lhrdbf_entry_hrdbf_app_cursor_replant
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2947:
	movl	41488(%rcx), %edx
	cmpl	$2, %edx
	je	.Lhrdbf_2948
	cmpl	$3, %edx
	je	.Lhrdbf_2949
	cmpl	$4, %edx
	je	.Lhrdbf_2950
.Lhrdbf_2939:
	imulq	$41568, %rax, %rax
	movl	$0, hrdbf_wa_tab+33276(%rax)
	ret
.Lhrdbf_2946:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2950:
	movl	$.Lhrdbf_C109, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2949:
	movl	$.Lhrdbf_C108, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2948:
	movl	$.Lhrdbf_C107, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_ordselect, .-hrdbf_app_ordselect
	.p2align 4
	.globl	hrdbf_app_bof
	.type	hrdbf_app_bof, @function
hrdbf_app_bof:
.Lhrdbf_entry_hrdbf_app_bof:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2953
	movzbl	38(%rdx), %eax
	ret
.Lhrdbf_2953:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_bof, .-hrdbf_app_bof
	.p2align 4
	.globl	hrdbf_app_eof
	.type	hrdbf_app_eof, @function
hrdbf_app_eof:
.Lhrdbf_entry_hrdbf_app_eof:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2956
	movzbl	39(%rdx), %eax
	ret
.Lhrdbf_2956:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_eof, .-hrdbf_app_eof
	.p2align 4
	.globl	hrdbf_app_deleted
	.type	hrdbf_app_deleted, @function
hrdbf_app_deleted:
.Lhrdbf_entry_hrdbf_app_deleted:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rcx
	je	.Lhrdbf_2961
	movq	24(%rcx), %rdx
	movl	16(%rcx), %esi
	xorl	%r8d, %r8d
	cmpq	%rsi, %rdx
	ja	.Lhrdbf_2957
	movzwl	34(%rcx), %esi
	subq	$1, %rdx
	movzwl	32(%rcx), %ecx
	xorl	%r8d, %r8d
	imulq	%rsi, %rdx
	addq	hrdbf_wa_tab(%rax), %rdx
	cmpb	$42, (%rdx,%rcx)
	sete	%r8b
.Lhrdbf_2957:
	movq	%r8, %rax
	ret
.Lhrdbf_2961:
	movl	$.Lhrdbf_C80, %edi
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
	movq	%rdx, %rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.Lhrdbf_2964
	movzwl	hrdbf_wa_tab+36(%rdx), %ebx
	movq	%rdi, %r11
	movq	%rsi, %r9
	testl	%ebx, %ebx
	je	.Lhrdbf_2966
	imulq	$2598, %rax, %rax
	xorl	%r10d, %r10d
	salq	$4, %rax
	leaq	hrdbf_wa_tab+64(%rax), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2976:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2967:
	cmpb	$0, (%rsi,%rax)
	je	.Lhrdbf_2968
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_2967
.Lhrdbf_2968:
	cmpq	%rax, %r9
	je	.Lhrdbf_2986
.Lhrdbf_2970:
	addl	$1, %r10d
	addq	$16, %rsi
	cmpl	%r10d, %ebx
	jne	.Lhrdbf_2976
.Lhrdbf_2966:
	movq	%r9, %rsi
	movq	%r11, %rdi
	call .Lhrdbf_entry_hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2986:
	testq	%r9, %r9
	je	.Lhrdbf_2971
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_2975
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2987:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.Lhrdbf_2971
.Lhrdbf_2975:
	movzbl	(%r11,%rcx), %eax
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
	je	.Lhrdbf_2987
	cmpq	%rcx, %r9
	jne	.Lhrdbf_2970
.Lhrdbf_2971:
	addq	$8, %rsp
	movq	%rbp, %rsi
	leal	1(%r10), %edi
	popq	%rbx
	popq	%rbp
	jmp .Lhrdbf_entry_hrdbf_app_get_ord
.Lhrdbf_2964:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_get_name, .-hrdbf_app_get_name
	.section	.rodata
	.align 8
.Lhrdbf_C114:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,114,101,113,117,105,114,101,115,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,10,0
	.align 8
.Lhrdbf_C115:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,111,114,100,105,110,97,108,32,111,117,116,115,105,100,101,32,116,104,101,32,111,112,101,110,32,97,114,101,97,10,0
	.align 8
.Lhrdbf_C116:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,119,114,105,116,101,32,114,101,113,117,105,114,101,115,32,97,32,119,114,105,116,97,98,108,101,32,109,101,109,111,32,116,97,98,108,101,32,111,112,101,110,10,0
	.align 8
.Lhrdbf_C117:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,119,114,105,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C118:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,116,121,112,101,32,109,105,115,109,97,116,99,104,10,0
	.align 8
.Lhrdbf_C119:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,101,110,99,111,100,105,110,103,32,114,101,106,101,99,116,101,100,10,0
	.align 8
.Lhrdbf_C120:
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
	imulq	$41568, %rbx, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_3101
	leaq	hrdbf_wa_tab(%rax), %r13
	movl	32992(%r13), %eax
	testl	%eax, %eax
	je	.Lhrdbf_3102
	movq	%rdi, %r12
	testq	%rdi, %rdi
	jle	.Lhrdbf_2991
	movzwl	36(%r13), %eax
	cmpq	%rdi, %rax
	jl	.Lhrdbf_2991
	movq	%rdx, %r8
	imulq	$2598, %rbx, %rdx
	movq	24(%r13), %rax
	movq	%rsi, %rcx
	leaq	-1(%rdi), %rsi
	subq	$1, %rax
	leaq	3(%rdi,%rdx), %r14
	movzwl	34(%r13), %edi
	salq	$4, %r14
	imulq	%rdi, %rax
	movzwl	32(%r13), %edi
	addq	$hrdbf_wa_tab, %r14
	addq	%rdi, %rax
	addq	32960(%r13), %rax
	movzbl	%cl, %edi
	movq	%rax, %rbp
	movzbl	11(%r14), %eax
	cmpb	$73, %al
	je	.Lhrdbf_2993
	ja	.Lhrdbf_2994
	cmpb	$67, %al
	je	.Lhrdbf_2995
	jbe	.Lhrdbf_3103
	cmpb	$68, %al
	jne	.Lhrdbf_3104
	cmpl	$11, %edi
	je	.Lhrdbf_3105
.Lhrdbf_3023:
	cmpl	$1, %edi
	jne	.Lhrdbf_2999
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_blank
.Lhrdbf_3012:
	cmpl	$3, %eax
	je	.Lhrdbf_2999
	testl	%eax, %eax
	jne	.Lhrdbf_3106
.Lhrdbf_3025:
	imulq	$41568, %rbx, %rbx
	movq	%r13, %rdi
	addq	$hrdbf_wa_tab, %rbx
	movq	24(%rbx), %rsi
	call .Lhrdbf_entry_hrdbf_file_write_record
	testl	%eax, %eax
	jne	.Lhrdbf_3107
	cmpq	$0, 33192(%rbx)
	je	.Lhrdbf_2988
	movzwl	33222(%rbx), %eax
	addq	$1, %rax
	cmpq	%r12, %rax
	je	.Lhrdbf_3108
.Lhrdbf_2988:
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2994:
	cmpb	$77, %al
	je	.Lhrdbf_3002
	jbe	.Lhrdbf_3109
	cmpb	$78, %al
	je	.Lhrdbf_3001
	cmpb	$84, %al
	jne	.Lhrdbf_2999
.Lhrdbf_2997:
	cmpl	$17, %edi
	je	.Lhrdbf_3110
	cmpl	$11, %edi
	jne	.Lhrdbf_2999
	movl	%r8d, %edi
	xorl	%edx, %edx
	testl	%r8d, %r8d
	je	.Lhrdbf_3021
	movl	%r8d, %r8d
	movl	$3518437209, %ecx
	imulq	%r8, %rcx
	imulq	$1374389535, %r8, %r8
	shrq	$45, %rcx
	shrq	$37, %r8
	movl	%r8d, %edx
	imulq	$1374389535, %rdx, %rdx
	shrq	$37, %rdx
	imull	$100, %edx, %eax
	movl	%r8d, %edx
	subl	%eax, %edx
	movl	%edx, %eax
	leaq	(%rax,%rax,8), %rax
	movq	%rax, %rsi
	salq	$4, %rsi
	addq	%rax, %rsi
	cmpl	$2, %edx
	jbe	.Lhrdbf_3111
	movabs	$737869762948382065, %rdx
	movq	%rcx, %r8
	shrq	$4, %r8
	movq	%r8, %rax
	mulq	%rdx
	leaq	(%rdx,%rdx,4), %rax
	movq	%rdx, %r8
	leaq	-457(%rsi), %rdx
	movabs	$-3689348814741910323, %rsi
	leaq	(%rax,%rax,4), %rax
	salq	$4, %rax
	subq	%rax, %rcx
	movq	%rdx, %rax
	mulq	%rsi
	shrq	$2, %rdx
.Lhrdbf_3052:
	movl	%edi, %esi
	imulq	$146097, %r8, %r8
	leaq	(%rcx,%rcx,8), %rax
	imulq	$1374389535, %rsi, %rsi
	leaq	(%rcx,%rax,8), %rax
	shrq	$2, %rcx
	leaq	(%rax,%rax,4), %rax
	shrq	$37, %rsi
	imull	$100, %esi, %esi
	subl	%esi, %edi
	leal	1721119(%rdi), %esi
	addq	%rdx, %rsi
	movabs	$2951479051793528259, %rdx
	addq	%rax, %rsi
	movq	%rcx, %rax
	mulq	%rdx
	addq	%rcx, %rsi
	addq	%r8, %rsi
	movq	%rdx, %rcx
	shrq	$2, %rcx
	subq	%rcx, %rsi
	movq	%rsi, %rdx
	salq	$32, %rdx
.Lhrdbf_3021:
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_ts
	jmp	.Lhrdbf_3012
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3109:
	cmpb	$76, %al
	jne	.Lhrdbf_2999
	cmpl	$3, %edi
	jne	.Lhrdbf_3023
	imulq	$2598, %rbx, %rax
	leaq	4(%rsi,%rax), %rax
	salq	$4, %rax
	cmpq	$1, %r8
	movzwl	hrdbf_wa_tab+14(%rax), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, 0(%rbp,%rdx)
	jmp	.Lhrdbf_3025
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3104:
	cmpb	$70, %al
	jne	.Lhrdbf_2999
.Lhrdbf_3001:
	cmpl	$12, %edi
	je	.Lhrdbf_3112
	testl	%edi, %edi
	je	.Lhrdbf_3056
	cmpl	$9, %edi
	je	.Lhrdbf_3056
	cmpl	$5, %edi
	jne	.Lhrdbf_3023
	testq	%rcx, %rcx
	jns	.Lhrdbf_3017
	movq	(%r8), %r8
.Lhrdbf_3017:
	movq	%r8, %xmm0
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_number_double
	jmp	.Lhrdbf_3012
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3103:
	cmpb	$64, %al
	je	.Lhrdbf_2997
	cmpb	$66, %al
	jne	.Lhrdbf_2999
	cmpl	$12, %edi
	je	.Lhrdbf_3113
	testl	%edi, %edi
	je	.Lhrdbf_3057
	cmpl	$9, %edi
	je	.Lhrdbf_3057
	cmpl	$5, %edi
	jne	.Lhrdbf_2999
	testq	%rcx, %rcx
	js	.Lhrdbf_3114
.Lhrdbf_3033:
	imulq	$2598, %rbx, %rax
	leaq	4(%rsi,%rax), %rax
	salq	$4, %rax
	movzwl	hrdbf_wa_tab+14(%rax), %edx
	addq	$hrdbf_wa_tab, %rax
	cmpb	$8, 12(%rax)
	jne	.Lhrdbf_2999
	xorl	%eax, %eax
	leaq	0(%rbp,%rdx), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3034:
	leal	0(,%rax,8), %ecx
	movq	%r8, %rdx
	shrq	%cl, %rdx
	movb	%dl, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbf_3034
	jmp	.Lhrdbf_3025
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3108:
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	jmp .Lhrdbf_entry_hrdbf_app_rebuild_index
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3002:
	leal	-2(%rdi), %eax
	andl	$-3, %eax
	jne	.Lhrdbf_3044
	movq	-8(%r8), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbf_3096
	cmpb	$0, 33024(%r13)
	je	.Lhrdbf_3047
	leaq	12(%rsp), %rcx
	movq	%r8, %rsi
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrdbf_file_write_memo.part.0
	cmpl	$6, %eax
	je	.Lhrdbf_3047
	testl	%eax, %eax
	jne	.Lhrdbf_3115
	movl	12(%rsp), %edx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_memo_ptr
	jmp	.Lhrdbf_3012
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3044:
	cmpl	$1, %edi
	jne	.Lhrdbf_2999
	xorl	%edx, %edx
.Lhrdbf_3096:
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_memo_ptr
	jmp	.Lhrdbf_3012
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2993:
	cmpb	$8, 12(%r14)
	je	.Lhrdbf_3116
	cmpl	$12, %edi
	je	.Lhrdbf_3117
	testl	%edi, %edi
	je	.Lhrdbf_3059
	cmpl	$9, %edi
	je	.Lhrdbf_3059
	cmpl	$5, %edi
	jne	.Lhrdbf_2999
	testq	%rcx, %rcx
	jns	.Lhrdbf_3043
	movq	(%r8), %r8
.Lhrdbf_3043:
	movq	%r8, %xmm0
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_int32_double
	jmp	.Lhrdbf_3012
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2995:
	leal	-2(%rdi), %eax
	andl	$-3, %eax
	jne	.Lhrdbf_3023
	movzbl	12(%r14), %edx
	movq	-8(%r8), %rax
	movzwl	14(%r14), %ecx
	addq	%rbp, %rcx
	cmpq	%rax, %rdx
	cmovbe	%rdx, %rax
	testq	%rax, %rax
	je	.Lhrdbf_3006
	movq	%rcx, %rdi
	leaq	(%r8,%rax), %r9
	subq	%r8, %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3007:
	movzbl	(%r8), %edx
	movb	%dl, (%rdi,%r8)
	addq	$1, %r8
	cmpq	%r8, %r9
	jne	.Lhrdbf_3007
	imulq	$2598, %rbx, %rdx
	leaq	4(%rsi,%rdx), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+12(%rdx), %edx
.Lhrdbf_3006:
	cmpq	%rax, %rdx
	jbe	.Lhrdbf_3025
	imulq	$2598, %rbx, %rdx
	leaq	4(%rsi,%rdx), %rsi
	salq	$4, %rsi
	addq	$hrdbf_wa_tab, %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3009:
	movb	$32, (%rcx,%rax)
	movzbl	12(%rsi), %edx
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.Lhrdbf_3009
	jmp	.Lhrdbf_3025
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3113:
	pxor	%xmm0, %xmm0
	movzbl	%ch, %ecx
	cvtsi2sdq	%r8, %xmm0
	leal	-1(%rcx), %eax
	testl	%ecx, %ecx
	je	.Lhrdbf_3027
	movsd	.Lhrdbf_C0(%rip), %xmm1
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3028:
	divsd	%xmm1, %xmm0
	subl	$1, %eax
	jnb	.Lhrdbf_3028
.Lhrdbf_3027:
	imulq	$2598, %rbx, %rax
	leaq	4(%rsi,%rax), %rax
	salq	$4, %rax
	movzwl	hrdbf_wa_tab+14(%rax), %edx
	addq	$hrdbf_wa_tab, %rax
	cmpb	$8, 12(%rax)
	jne	.Lhrdbf_2999
	movzwl	%dx, %ecx
	movq	%xmm0, %rax
	xorl	%edx, %edx
	leaq	0(%rbp,%rcx), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3029:
	leal	0(,%rdx,8), %ecx
	movq	%rax, %rdi
	shrq	%cl, %rdi
	movb	%dil, (%rsi,%rdx)
	addq	$1, %rdx
	cmpq	$8, %rdx
	jne	.Lhrdbf_3029
	jmp	.Lhrdbf_3025
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3111:
	movabs	$737869762948382065, %rdx
	subq	$1, %rcx
	movq	%rcx, %r8
	shrq	$4, %r8
	movq	%r8, %rax
	mulq	%rdx
	leaq	(%rdx,%rdx,4), %rax
	movq	%rdx, %r8
	leaq	1379(%rsi), %rdx
	movabs	$-3689348814741910323, %rsi
	leaq	(%rax,%rax,4), %rax
	salq	$4, %rax
	subq	%rax, %rcx
	movq	%rdx, %rax
	mulq	%rsi
	shrq	$2, %rdx
	jmp	.Lhrdbf_3052
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3112:
	movzbl	%ch, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_number_scaled
	jmp	.Lhrdbf_3012
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3105:
	movl	%r8d, %edx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_date
	jmp	.Lhrdbf_3012
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3110:
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_ts
	jmp	.Lhrdbf_3012
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3114:
	movq	(%r8), %r8
	jmp	.Lhrdbf_3033
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3059:
	xorl	%ecx, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_int32_scaled
	jmp	.Lhrdbf_3012
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3116:
	cmpl	$12, %edi
	je	.Lhrdbf_3118
	testl	%edi, %edi
	je	.Lhrdbf_3058
	cmpl	$9, %edi
	je	.Lhrdbf_3058
	cmpl	$5, %edi
	jne	.Lhrdbf_2999
	testq	%rcx, %rcx
	jns	.Lhrdbf_3039
	movq	(%r8), %r8
.Lhrdbf_3039:
	movq	%r8, %xmm0
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_int64_double
	jmp	.Lhrdbf_3012
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3056:
	xorl	%ecx, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_number_scaled
	jmp	.Lhrdbf_3012
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3057:
	imulq	$2598, %rbx, %rax
	leaq	4(%rsi,%rax), %rax
	salq	$4, %rax
	movzwl	hrdbf_wa_tab+14(%rax), %edx
	addq	$hrdbf_wa_tab, %rax
	cmpb	$8, 12(%rax)
	jne	.Lhrdbf_2999
	pxor	%xmm2, %xmm2
	xorl	%eax, %eax
	leaq	0(%rbp,%rdx), %rsi
	cvtsi2sdq	%r8, %xmm2
	movq	%xmm2, %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3032:
	leal	0(,%rax,8), %ecx
	movq	%rdi, %rdx
	shrq	%cl, %rdx
	movb	%dl, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbf_3032
	jmp	.Lhrdbf_3025
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3117:
	movzbl	%ch, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_int32_scaled
	jmp	.Lhrdbf_3012
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3058:
	xorl	%ecx, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_int64_scaled
	jmp	.Lhrdbf_3012
.Lhrdbf_3118:
	movzbl	%ch, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_int64_scaled
	jmp	.Lhrdbf_3012
.Lhrdbf_3047:
	movl	$.Lhrdbf_C116, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2999:
	movl	$.Lhrdbf_C118, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2991:
	movl	$.Lhrdbf_C115, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3107:
	movl	$.Lhrdbf_C120, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3102:
	movl	$.Lhrdbf_C114, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3101:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3106:
	movl	$.Lhrdbf_C119, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3115:
	movl	$.Lhrdbf_C117, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_fieldput, .-hrdbf_app_fieldput
	.section	.rodata
	.align 8
.Lhrdbf_C121:
	.byte 104,98,99,58,32,68,66,70,32,100,101,108,101,116,101,47,114,101,99,97,108,108,32,114,101,113,117,105,114,101,115,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,10,0
	.align 8
.Lhrdbf_C122:
	.byte 104,98,99,58,32,68,66,70,32,100,101,108,101,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_delete
	.type	hrdbf_app_delete, @function
hrdbf_app_delete:
.Lhrdbf_entry_hrdbf_app_delete:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdi
	je	.Lhrdbf_3126
	movl	32992(%rdi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_3127
	movq	24(%rdi), %rax
	movl	16(%rdi), %edx
	cmpq	%rdx, %rax
	jbe	.Lhrdbf_3128
.Lhrdbf_3119:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3128:
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	32960(%rdi), %rax
	movb	$42, (%rax,%rdx)
	movq	24(%rdi), %rsi
	call .Lhrdbf_entry_hrdbf_file_write_record
	testl	%eax, %eax
	je	.Lhrdbf_3119
	movl	$.Lhrdbf_C122, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3127:
	movl	$.Lhrdbf_C121, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3126:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_delete, .-hrdbf_app_delete
	.section	.rodata
	.align 8
.Lhrdbf_C123:
	.byte 104,98,99,58,32,68,66,70,32,114,101,99,97,108,108,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_recall
	.type	hrdbf_app_recall, @function
hrdbf_app_recall:
.Lhrdbf_entry_hrdbf_app_recall:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdi
	je	.Lhrdbf_3136
	movl	32992(%rdi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_3137
	movq	24(%rdi), %rax
	movl	16(%rdi), %edx
	cmpq	%rdx, %rax
	jbe	.Lhrdbf_3138
.Lhrdbf_3129:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3138:
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	32960(%rdi), %rax
	movb	$32, (%rax,%rdx)
	movq	24(%rdi), %rsi
	call .Lhrdbf_entry_hrdbf_file_write_record
	testl	%eax, %eax
	je	.Lhrdbf_3129
	movl	$.Lhrdbf_C123, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3137:
	movl	$.Lhrdbf_C121, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3136:
	movl	$.Lhrdbf_C80, %edi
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
	movl	hrdbf_wa_cur(%rip), %eax
	pushq	%r12
	movq	%rcx, %r12
	pushq	%rbp
	imulq	$41568, %rax, %rcx
	pushq	%rbx
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.Lhrdbf_3164
	movq	%rdx, %rbp
	leaq	hrdbf_wa_tab(%rcx), %rdx
	movl	32992(%rdx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_3142
	movzwl	36(%rdx), %ebx
	movq	%rdi, %r11
	movq	%rsi, %r9
	testl	%ebx, %ebx
	je	.Lhrdbf_3144
	imulq	$2598, %rax, %rax
	xorl	%r10d, %r10d
	salq	$4, %rax
	leaq	hrdbf_wa_tab+64(%rax), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3154:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3145:
	cmpb	$0, (%rsi,%rax)
	je	.Lhrdbf_3146
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_3145
.Lhrdbf_3146:
	cmpq	%rax, %r9
	je	.Lhrdbf_3165
.Lhrdbf_3148:
	addl	$1, %r10d
	addq	$16, %rsi
	cmpl	%r10d, %ebx
	jne	.Lhrdbf_3154
.Lhrdbf_3144:
	movq	%r9, %rsi
	movq	%r11, %rdi
	call .Lhrdbf_entry_hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3165:
	testq	%r9, %r9
	je	.Lhrdbf_3149
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_3153
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3166:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.Lhrdbf_3149
.Lhrdbf_3153:
	movzbl	(%r11,%rcx), %eax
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
	je	.Lhrdbf_3166
	cmpq	%rcx, %r9
	jne	.Lhrdbf_3148
.Lhrdbf_3149:
	popq	%rbx
	movq	%r12, %rdx
	leal	1(%r10), %edi
	movq	%rbp, %rsi
	popq	%rbp
	popq	%r12
	jmp .Lhrdbf_entry_hrdbf_app_fieldput
.Lhrdbf_3142:
	movl	$.Lhrdbf_C114, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3164:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_set_name, .-hrdbf_app_set_name
	.section	.rodata
.Lhrdbf_C124:
	.byte 104,98,99,58,32,68,66,70,32,97,112,112,101,110,100,32,102,97,105,108,101,100,10,0
	.section	.rodata
	.align 8
.Lhrdbf_C125:
	.byte 104,98,99,58,32,68,66,70,32,97,112,112,101,110,100,32,98,108,97,110,107,32,102,105,108,108,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C126:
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
	movl	hrdbf_wa_cur(%rip), %r12d
	imulq	$41568, %r12, %rbx
	cmpb	$0, hrdbf_wa_tab+40(%rbx)
	je	.Lhrdbf_3187
	leaq	hrdbf_wa_tab(%rbx), %rbp
	movl	32992(%rbp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_3188
	cmpb	$0, 33008(%rbp)
	je	.Lhrdbf_3171
	leaq	12(%rsp), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_file_append.part.0
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.Lhrdbf_3171
	movl	12(%rsp), %r13d
	movzwl	34(%rbp), %eax
	leal	-1(%r13), %edi
	imulq	%rax, %rdi
	movzwl	32(%rbp), %eax
	addq	%rax, %rdi
	addq	32960(%rbp), %rdi
	cmpw	$0, 36(%rbp)
	je	.Lhrdbf_3177
	imulq	$2598, %r12, %rax
	salq	$4, %rax
	leaq	hrdbf_wa_tab+64(%rax), %r9
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3176:
	movq	%r9, %rsi
	call .Lhrdbf_entry_hrdbf_write_blank
	testl	%eax, %eax
	je	.Lhrdbf_3175
	cmpl	$3, %eax
	jne	.Lhrdbf_3189
.Lhrdbf_3175:
	movzwl	hrdbf_wa_tab+36(%rbx), %eax
	addl	$1, %r8d
	addq	$16, %r9
	cmpl	%r8d, %eax
	ja	.Lhrdbf_3176
.Lhrdbf_3177:
	movq	%r13, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_file_write_record
	testl	%eax, %eax
	jne	.Lhrdbf_3190
	imulq	$41568, %r12, %r12
	movl	$0, hrdbf_wa_tab+33272(%r12)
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
.Lhrdbf_3171:
	movl	$.Lhrdbf_C124, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3189:
	movl	$.Lhrdbf_C125, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3190:
	movl	$.Lhrdbf_C126, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3188:
	movl	$.Lhrdbf_C114, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3187:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_append, .-hrdbf_app_append
	.section	.rodata
	.align 8
.Lhrdbf_C127:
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
	jne	.Lhrdbf_3194
	movq	8(%rsp), %rax
	addq	$24, %rsp
	ret
.Lhrdbf_3194:
	movl	$.Lhrdbf_C127, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_render, .-hrdbf_app_render
	.section	.rodata
	.align 8
.Lhrdbf_C128:
	.byte 104,98,99,58,32,68,66,70,32,100,101,99,105,109,97,108,32,110,117,109,101,114,105,99,32,99,97,110,110,111,116,32,101,110,116,101,114,32,73,54,52,32,111,112,101,114,97,116,105,111,110,10,0
	.align 8
.Lhrdbf_C129:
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
	jne	.Lhrdbf_3196
	movzbl	%r9b, %eax
	cmpb	$12, %r9b
	je	.Lhrdbf_3212
	testl	%eax, %eax
	je	.Lhrdbf_3204
	cmpl	$9, %eax
	jne	.Lhrdbf_3200
.Lhrdbf_3204:
	movq	%r10, %rax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3212:
	testl	$65280, %r9d
	je	.Lhrdbf_3204
.Lhrdbf_3199:
	movl	$.Lhrdbf_C128, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3196:
	cmpl	$2, %eax
	je	.Lhrdbf_3199
.Lhrdbf_3200:
	movl	$.Lhrdbf_C129, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_integer, .-hrdbf_app_integer
	.section	.rodata
	.align 8
.Lhrdbf_C130:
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
	jne	.Lhrdbf_3216
	movslq	12(%rsp), %rax
	addq	$24, %rsp
	ret
.Lhrdbf_3216:
	movl	$.Lhrdbf_C130, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_equal, .-hrdbf_app_equal
	.section	.rodata
	.align 8
.Lhrdbf_C131:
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
	jne	.Lhrdbf_3218
	cmpb	$11, %dl
	je	.Lhrdbf_3225
.Lhrdbf_3218:
	leaq	24(%rsp), %r8
	movq	%r9, %rsi
	call .Lhrdbf_entry_hrv_compare
	testl	%eax, %eax
	jne	.Lhrdbf_3226
	movq	24(%rsp), %rax
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3225:
	movq	%rcx, 8(%rsp)
	movq	%rdx, (%rsp)
	call .Lhrdbf_entry_hrv_validate
	movq	(%rsp), %rdx
	movq	8(%rsp), %rcx
	testl	%eax, %eax
	jne	.Lhrdbf_3220
	movq	%rdx, %rdi
	movq	%rcx, %rsi
	movq	%rcx, (%rsp)
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_3220
	movq	(%rsp), %rcx
	xorl	%eax, %eax
	movq	$-1, %rdx
	cmpq	%rcx, %r9
	seta	%al
	cmovb	%rdx, %rax
	addq	$40, %rsp
	ret
.Lhrdbf_3226:
	movl	$.Lhrdbf_C130, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3220:
	movl	$.Lhrdbf_C131, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_compare, .-hrdbf_app_compare
	.section	.rodata
	.align 8
.Lhrdbf_C132:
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
	jne	.Lhrdbf_3228
	movq	-8(%rsi), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbf_3236
	movabs	$-4294977025, %rcx
	addq	%rsi, %rdx
	jmp	.Lhrdbf_3230
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3247:
	btq	%rax, %rcx
	jc	.Lhrdbf_3240
	addq	$1, %rsi
	cmpq	%rsi, %rdx
	je	.Lhrdbf_3236
.Lhrdbf_3230:
	movzbl	(%rsi), %eax
	cmpb	$32, %al
	jbe	.Lhrdbf_3247
.Lhrdbf_3240:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3228:
	cmpl	$8, %eax
	je	.Lhrdbf_3248
	cmpl	$5, %eax
	je	.Lhrdbf_3249
	cmpl	$7, %eax
	je	.Lhrdbf_3240
	subq	$24, %rsp
	leaq	12(%rsp), %rdx
	call .Lhrdbf_entry_hrv_empty
	testl	%eax, %eax
	jne	.Lhrdbf_3250
	movslq	12(%rsp), %rax
	addq	$24, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3236:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3248:
	movl	$1, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_3244
	xorl	%eax, %eax
	cmpq	$0, -8(%rsi)
	sete	%al
	ret
.Lhrdbf_3244:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3249:
	testq	%rdi, %rdi
	js	.Lhrdbf_3251
.Lhrdbf_3234:
	movq	%rsi, %xmm0
	xorl	%eax, %eax
	movl	$0, %edx
	ucomisd	.Lhrdbf_C9(%rip), %xmm0
	setnp	%al
	cmovne	%rdx, %rax
	ret
.Lhrdbf_3251:
	movq	(%rsi), %rsi
	jmp	.Lhrdbf_3234
.Lhrdbf_3250:
	movl	$.Lhrdbf_C132, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_empty, .-hrdbf_app_empty
	.section	.rodata
	.align 8
.Lhrdbf_C133:
	.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,100,105,118,105,115,105,111,110,32,98,121,32,122,101,114,111,10,0
	.align 8
.Lhrdbf_C134:
	.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,111,110,32,97,32,78,73,76,32,111,114,32,110,111,110,45,110,117,109,101,114,105,99,32,111,112,101,114,97,110,100,10,0
	.section	.rodata
.Lhrdbf_C135:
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
	je	.Lhrdbf_3257
	cmpl	$1, %eax
	je	.Lhrdbf_3258
	testl	%eax, %eax
	jne	.Lhrdbf_3259
	movq	(%rsp), %rax
	movq	8(%rsp), %rdx
	addq	$24, %rsp
	ret
.Lhrdbf_3257:
	movl	$.Lhrdbf_C133, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3259:
	movl	$.Lhrdbf_C135, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3258:
	movl	$.Lhrdbf_C134, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_arith, .-hrdbf_app_arith
	.section	.rodata
	.align 8
.Lhrdbf_C136:
	.byte 104,98,99,58,32,68,66,70,45,97,99,116,105,118,101,32,100,121,110,97,109,105,99,32,115,99,97,108,97,114,32,99,111,110,115,117,109,101,114,32,105,115,32,111,117,116,115,105,100,101,32,116,104,101,32,97,100,109,105,116,116,101,100,32,115,117,98,115,101,116,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_unsupported
	.type	hrdbf_app_unsupported, @function
hrdbf_app_unsupported:
.Lhrdbf_entry_hrdbf_app_unsupported:
	endbr64
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_unsupported, .-hrdbf_app_unsupported
	.p2align 4
	.globl	hrdbf_app_fieldpos
	.type	hrdbf_app_fieldpos, @function
hrdbf_app_fieldpos:
.Lhrdbf_entry_hrdbf_app_fieldpos:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.Lhrdbf_3275
	pushq	%rbp
	movzwl	hrdbf_wa_tab+36(%rdx), %ebp
	pushq	%rbx
	testl	%ebp, %ebp
	je	.Lhrdbf_3276
	imulq	$2598, %rax, %rax
	movq	%rdi, %r11
	movq	%rsi, %rbx
	xorl	%r10d, %r10d
	salq	$4, %rax
	leaq	hrdbf_wa_tab+64(%rax), %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3274:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3263:
	cmpb	$0, (%rdi,%rax)
	je	.Lhrdbf_3283
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_3263
	cmpq	$11, %rbx
	je	.Lhrdbf_3267
.Lhrdbf_3266:
	addl	$1, %r10d
	addq	$16, %rdi
	cmpl	%r10d, %ebp
	jne	.Lhrdbf_3274
.Lhrdbf_3276:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3283:
	cmpq	%rax, %rbx
	jne	.Lhrdbf_3266
	testq	%rbx, %rbx
	je	.Lhrdbf_3273
.Lhrdbf_3267:
	xorl	%esi, %esi
	jmp	.Lhrdbf_3268
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3272:
	addq	$1, %rsi
	cmpq	%rsi, %rax
	jbe	.Lhrdbf_3269
.Lhrdbf_3268:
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
	je	.Lhrdbf_3272
.Lhrdbf_3269:
	cmpq	%rsi, %rax
	jne	.Lhrdbf_3266
.Lhrdbf_3273:
	leal	1(%r10), %eax
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_3275:
	movq	$-1, %rax
	ret
	.size	hrdbf_app_fieldpos, .-hrdbf_app_fieldpos
	.section	.rodata
	.align 8
.Lhrdbf_C137:
	.string	"unsupported table version or header flags"
	.section	.rodata
.Lhrdbf_C138:
	.string	"unsupported field type"
	.section	.rodata
	.align 8
.Lhrdbf_C139:
	.string	"size or field-count limit exceeded"
	.section	.rodata
.Lhrdbf_C140:
	.string	"record content invalid"
.Lhrdbf_C141:
	.string	"I/O error"
.Lhrdbf_C142:
	.string	"out of memory"
	.section	.rodata
	.align 32
	.type	hrdbf_local_CSWTCH.776, @object
	.size	hrdbf_local_CSWTCH.776, 56
hrdbf_local_CSWTCH.776:
.Lhrdbf_entry_hrdbf_local_CSWTCH.776:
	.quad	.Lhrdbf_C137
	.quad	.Lhrdbf_C138
	.quad	.Lhrdbf_C139
	.quad	.Lhrdbf_C140
	.quad	.Lhrdbf_C85
	.quad	.Lhrdbf_C141
	.quad	.Lhrdbf_C142
	.align 32
	.type	hrdbf_local_CSWTCH.735, @object
	.size	hrdbf_local_CSWTCH.735, 84
hrdbf_local_CSWTCH.735:
.Lhrdbf_entry_hrdbf_local_CSWTCH.735:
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
	.type	hrdbf_local_CSWTCH.732, @object
	.size	hrdbf_local_CSWTCH.732, 40
hrdbf_local_CSWTCH.732:
.Lhrdbf_entry_hrdbf_local_CSWTCH.732:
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
.Lhrdbf_C143:
	.string	"ok"
	.section	.rodata
	.align 8
.Lhrdbf_C144:
	.string	"DBF value type outside admitted operation"
	.align 8
.Lhrdbf_C145:
	.string	"DBF decimal numeric cannot enter I64 operation"
	.align 8
.Lhrdbf_C146:
	.string	"DBF value output buffer too short"
	.align 8
.Lhrdbf_C147:
	.string	"DBF value tag or metadata invalid"
	.align 8
.Lhrdbf_C148:
	.string	"DBF arithmetic division by zero"
	.section	.rodata
	.align 32
	.type	hrdbf_local_CSWTCH.723, @object
	.size	hrdbf_local_CSWTCH.723, 48
hrdbf_local_CSWTCH.723:
.Lhrdbf_entry_hrdbf_local_CSWTCH.723:
	.quad	.Lhrdbf_C143
	.quad	.Lhrdbf_C144
	.quad	.Lhrdbf_C145
	.quad	.Lhrdbf_C146
	.quad	.Lhrdbf_C147
	.quad	.Lhrdbf_C148
	.align 16
	.type	hrdbf_local_CSWTCH.696, @object
	.size	hrdbf_local_CSWTCH.696, 18
hrdbf_local_CSWTCH.696:
.Lhrdbf_entry_hrdbf_local_CSWTCH.696:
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
.zero 332544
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
.Lhrdbf_C68:
	.long	0
	.long	1138753536
	.align 8
.Lhrdbf_C69:
	.long	0
	.long	-1008730112
	.align 8
.Lhrdbf_C70:
	.long	0
	.long	-1075838976
	.align 8
.Lhrdbf_C71:
	.long	-4194304
	.long	1105199103
	.align 8
.Lhrdbf_C72:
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
