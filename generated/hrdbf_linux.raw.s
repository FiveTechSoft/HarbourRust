	.file	"hrdbf_embedded_linux.c"
	.text
	.p2align 4
	.type	dset, @function
dset:
	leaq	32800(%rdi), %rax
	addq	$32959, %rdi
	jmp	.L2
	.p2align 4,,10
	.p2align 3
.L4:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rsi
	cmpq	%rdi, %rax
	jnb	.L3
.L2:
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jne	.L4
.L3:
	movb	$0, (%rax)
	ret
	.size	dset, .-dset
	.p2align 4
	.type	dcat, @function
dcat:
	leaq	32800(%rdi), %rax
	addq	$32959, %rdi
	jmp	.L7
	.p2align 4,,10
	.p2align 3
.L9:
	addq	$1, %rax
	cmpq	%rax, %rdi
	jbe	.L8
.L7:
	cmpb	$0, (%rax)
	jne	.L9
	jmp	.L13
	.p2align 4,,10
	.p2align 3
.L11:
	movb	%dl, (%rax)
	addq	$1, %rsi
	addq	$1, %rax
.L13:
	cmpq	%rax, %rdi
	jbe	.L8
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jne	.L11
.L8:
	movb	$0, (%rax)
	ret
	.size	dcat, .-dcat
	.p2align 4
	.type	hrv_to_double, @function
hrv_to_double:
	movl	%edi, %eax
	movq	%rsi, %r9
	andl	$255, %eax
	je	.L24
	cmpl	$9, %eax
	je	.L24
	cmpl	$12, %eax
	je	.L29
	movl	$1, %r8d
	cmpl	$5, %eax
	je	.L30
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L24:
	pxor	%xmm0, %xmm0
	xorl	%r8d, %r8d
	cvtsi2sdq	%rsi, %xmm0
	movl	%r8d, %eax
	movsd	%xmm0, (%rdx)
	movl	$0, (%rcx)
	ret
	.p2align 4,,10
	.p2align 3
.L30:
	testq	%rdi, %rdi
	js	.L31
	shrq	$8, %rdi
	movl	$2, %eax
	testl	%edi, %edi
	cmove	%eax, %edi
.L22:
	xorl	%r8d, %r8d
	movq	%r9, (%rdx)
	movl	%r8d, %eax
	movl	%edi, (%rcx)
	ret
	.p2align 4,,10
	.p2align 3
.L29:
	movl	%edi, %eax
	pxor	%xmm0, %xmm0
	andl	$65280, %edi
	movzbl	%ah, %eax
	cvtsi2sdq	%rsi, %xmm0
	movl	%eax, %r8d
	je	.L19
	movsd	.LC0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L20:
	divsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%r8d, %eax
	jne	.L20
.L19:
	movsd	%xmm0, (%rdx)
	movl	%r8d, (%rcx)
	xorl	%r8d, %r8d
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L31:
	movq	(%rsi), %r9
	movzwl	8(%rsi), %edi
	jmp	.L22
	.size	hrv_to_double, .-hrv_to_double
	.p2align 4
	.type	bn_shl, @function
bn_shl:
	pushq	%r12
	movl	%esi, %r10d
	pushq	%rbp
	shrl	$5, %r10d
	pushq	%rbx
	movl	288(%rdi), %r12d
	leal	(%r12,%r10), %r8d
	cmpl	$71, %r8d
	ja	.L32
	movl	%esi, %ebp
	movq	%rdi, %rdx
	movl	%esi, %r9d
	andl	$31, %ebp
	je	.L35
	testl	%r12d, %r12d
	je	.L36
	movl	$32, %r11d
	leal	-1(%r12), %ecx
	movq	%rdi, %rax
	xorl	%r8d, %r8d
	subl	%ebp, %r11d
	leaq	4(%rdi,%rcx,4), %rbx
	.p2align 4,,10
	.p2align 3
.L37:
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
	jne	.L37
	testl	%edi, %edi
	je	.L41
	leal	1(%r12), %eax
	movl	%eax, 288(%rdx)
	movl	%edi, (%rdx,%r12,4)
.L41:
	cmpl	$31, %r9d
	jbe	.L32
	movl	288(%rdx), %r8d
	leal	-1(%r8), %ecx
	addl	%r10d, %r8d
	jmp	.L46
	.p2align 4,,10
	.p2align 3
.L35:
	cmpl	$31, %esi
	jbe	.L32
	leal	-1(%r12), %ecx
	testl	%r12d, %r12d
	je	.L39
.L46:
	movl	%ecx, %eax
	addl	%r10d, %ecx
	leaq	(%rdx,%rax,4), %rax
	.p2align 4,,10
	.p2align 3
.L42:
	movl	(%rax), %edi
	movl	%ecx, %esi
	subl	$1, %ecx
	movl	%edi, (%rdx,%rsi,4)
	movq	%rax, %rsi
	subq	$4, %rax
	cmpq	%rdx, %rsi
	jne	.L42
.L39:
	testl	%r10d, %r10d
	je	.L45
	leal	-1(%r10), %ecx
	movq	%rdx, %rax
	leaq	4(%rdx,%rcx,4), %rcx
	.p2align 4,,10
	.p2align 3
.L44:
	movl	$0, (%rax)
	addq	$4, %rax
	cmpq	%rax, %rcx
	jne	.L44
.L45:
	movl	%r8d, 288(%rdx)
.L32:
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L36:
	cmpl	$31, %esi
	jbe	.L32
	movl	%r10d, %r8d
	jmp	.L39
	.size	bn_shl, .-bn_shl
	.p2align 4
	.type	bn_divmod_1e9, @function
bn_divmod_1e9:
	pushq	%rbx
	movl	288(%rdi), %ebx
	testl	%ebx, %ebx
	je	.L65
	movabsq	$19342813113834067, %r11
	movq	%rdi, %r9
	leal	-1(%rbx), %edi
	movl	%edi, %eax
	leaq	(%r9,%rax,4), %r8
	xorl	%eax, %eax
	movq	%r8, %rcx
	.p2align 4,,10
	.p2align 3
.L62:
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
	jne	.L62
	cmpl	$1, %ebx
	jne	.L63
	jmp	.L60
	.p2align 4,,10
	.p2align 3
.L64:
	movl	%edi, 288(%r9)
	subq	$4, %r8
	subl	$1, %edi
	je	.L60
.L63:
	movl	(%r8), %edx
	testl	%edx, %edx
	je	.L64
.L60:
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L65:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.size	bn_divmod_1e9, .-bn_divmod_1e9
	.p2align 4
	.type	fset, @function
fset:
	leaq	33025(%rdi), %rax
	addq	$33184, %rdi
	jmp	.L73
	.p2align 4,,10
	.p2align 3
.L75:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rsi
	cmpq	%rdi, %rax
	jnb	.L74
.L73:
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jne	.L75
.L74:
	movb	$0, (%rax)
	ret
	.size	fset, .-fset
	.p2align 4
	.type	fcat, @function
fcat:
	leaq	33025(%rdi), %rax
	addq	$33184, %rdi
	jmp	.L77
	.p2align 4,,10
	.p2align 3
.L79:
	addq	$1, %rax
	cmpq	%rax, %rdi
	jbe	.L78
.L77:
	cmpb	$0, (%rax)
	jne	.L79
	jmp	.L83
	.p2align 4,,10
	.p2align 3
.L81:
	movb	%dl, (%rax)
	addq	$1, %rsi
	addq	$1, %rax
.L83:
	cmpq	%rax, %rdi
	jbe	.L78
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jne	.L81
.L78:
	movb	$0, (%rax)
	ret
	.size	fcat, .-fcat
	.p2align 4
	.type	nxputslot, @function
nxputslot:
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
.L86:
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	.L85
	movzbl	(%rdi,%rax), %edx
.L85:
	movb	%dl, 8(%rsi,%rax)
	addq	$1, %rax
	cmpl	%eax, %ecx
	ja	.L86
	popq	%rbx
	ret
	.size	nxputslot, .-nxputslot
	.p2align 4
	.type	cxleaf_header, @function
cxleaf_header:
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
	jne	.L97
	movl	%r10d, %r15d
	subl	$1, %r15d
	cmpb	$5, %r15b
	jbe	.L99
.L97:
	movl	$1, %eax
.L91:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L99:
	movl	%esi, %edi
	movl	%r9d, %esi
	addl	%ecx, %r9d
	movl	$1, %eax
	addl	%r14d, %r9d
	leal	0(,%r10,8), %edx
	cmpl	%edx, %r9d
	jne	.L91
	movl	$1, %edx
	salq	%cl, %rdx
	subl	$1, %edx
	cmpl	%r11d, %edx
	jne	.L91
	movl	%eax, %edx
	movl	%esi, %ecx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%edx, %ebx
	jne	.L91
	movl	%r14d, %ecx
	sall	%cl, %eax
	subl	$1, %eax
	cmpl	%r12d, %eax
	setne	%al
	cmpl	%edi, %ebx
	setb	%dl
	orb	%dl, %al
	jne	.L97
	cmpl	%edi, %r12d
	jb	.L97
	xorl	%edx, %edx
	movl	$488, %eax
	divl	%r10d
	cmpl	%eax, %r13d
	seta	%al
	cmpw	$488, %bp
	seta	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	jmp	.L91
	.size	cxleaf_header, .-cxleaf_header
	.p2align 4
	.type	cxkey, @function
cxkey:
	pushq	%r12
	movq	%rsi, %r10
	movl	%ecx, %r11d
	pushq	%rbp
	pushq	%rbx
	movl	%edx, %ebx
	movl	16(%rsi), %edx
	movl	20(%rsi), %ebp
	testl	%edx, %edx
	je	.L101
	movl	%ebx, %ecx
	xorl	%esi, %esi
	imull	%edx, %ecx
	leal	24(%rcx), %eax
	leal	24(%rcx,%rdx), %r12d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L102:
	movl	%eax, %edx
	addl	$1, %eax
	movzbl	(%rdi,%rdx), %edx
	salq	%cl, %rdx
	addl	$8, %ecx
	orq	%rdx, %rsi
	cmpl	%r12d, %eax
	jne	.L102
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
	jne	.L103
	testl	%edx, %edx
	je	.L103
.L105:
	popq	%rbx
	movl	$1, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L103:
	addl	%ebp, %ecx
	shrq	%cl, %rsi
	andl	%esi, %eax
	movl	%eax, %ebx
	leal	(%rdx,%rax), %eax
	cmpl	%eax, %r11d
	jb	.L105
.L111:
	movl	%r11d, %esi
	movq	(%r9), %rcx
	subl	%eax, %esi
	movl	%esi, %ebp
	cmpq	%rbp, %rcx
	jb	.L105
	movzwl	(%r10), %eax
	movl	16(%r10), %r10d
	subq	%rbp, %rcx
	imulq	%r10, %rax
	addq	$24, %rax
	cmpq	%rax, %rcx
	jb	.L105
	movq	%rcx, (%r9)
	testl	%esi, %esi
	je	.L106
	xorl	%eax, %eax
	jmp	.L107
	.p2align 4,,10
	.p2align 3
.L124:
	movq	(%r9), %rcx
.L107:
	leaq	(%rdi,%rax), %rsi
	movzbl	(%rsi,%rcx), %esi
	leal	(%rdx,%rax), %ecx
	addq	$1, %rax
	movb	%sil, (%r8,%rcx)
	cmpq	%rax, %rbp
	jne	.L124
.L106:
	movl	%r11d, %eax
	subl	%ebx, %eax
	cmpl	%eax, %r11d
	jbe	.L110
	movl	%eax, %edx
	leal	-1(%rbx), %ecx
	leaq	(%r8,%rdx), %rax
	leaq	1(%r8,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.L109:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L109
.L110:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L101:
	movq	32(%rsp), %rax
	xorl	%ebx, %ebx
	movl	$0, (%rax)
	xorl	%eax, %eax
	jmp	.L111
	.size	cxkey, .-cxkey
	.p2align 4
	.type	cxvisit, @function
cxvisit:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$328, %rsp
	movq	$512, 24(%rsp)
	cmpl	$64, %edx
	je	.L128
	movl	%esi, %eax
	movq	%rdi, %rbx
	movl	%edx, %esi
	movq	8(%rdi), %rdx
	cmpl	$1023, %eax
	ja	.L180
.L128:
	movl	$1, %r12d
.L125:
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
.L180:
	movl	%eax, %r15d
	andl	$511, %r15d
	jne	.L128
	movl	%eax, %ebp
	subq	$512, %rdx
	cmpq	%rbp, %rdx
	jb	.L128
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
	jne	.L128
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
	je	.L129
	cmpl	$1, %esi
	movl	$2, %ecx
	adcl	$0, %ecx
	cmpl	%edx, %ecx
	jne	.L128
.L129:
	movl	%esi, %edx
	movl	4(%rbp), %r8d
	movl	8(%rbp), %r9d
	leaq	(%rbx,%rdx,4), %rdx
	movl	56(%rdx), %ecx
	testl	%ecx, %ecx
	je	.L181
	cmpl	%r8d, %ecx
	jne	.L128
	cmpl	%eax, 312(%rdx)
	jne	.L128
.L151:
	cmpl	$-1, %r9d
	je	.L133
	movq	8(%rbx), %rcx
	cmpl	$1023, %r9d
	jbe	.L128
	testl	$511, %r9d
	jne	.L128
	movl	%r9d, %r8d
	subq	$512, %rcx
	cmpq	%rcx, %r8
	ja	.L128
.L133:
	andl	$2, %edi
	movl	%eax, 56(%rdx)
	movzwl	%r13w, %r14d
	movl	%r9d, 312(%rdx)
	je	.L134
	movl	52(%rbx), %eax
	testl	%eax, %eax
	js	.L182
	cmpl	%esi, %eax
	jne	.L128
.L136:
	movq	24(%rbx), %rax
	leaq	32(%rsp), %rdx
	movq	%rbp, %rdi
	movzwl	28(%rax), %r15d
	movl	%r15d, %esi
	call	cxleaf_header
	movl	%eax, %r12d
	testl	%eax, %eax
	jne	.L125
	testl	%r14d, %r14d
	je	.L146
	movl	%r15d, %ecx
.L137:
	leaq	20(%rsp), %rax
	movl	%r12d, %edx
	movq	%rbp, %rdi
	pushq	%rax
	leaq	32(%rsp), %r9
	leaq	72(%rsp), %r8
	leaq	40(%rsp), %rsi
	call	cxkey
	popq	%rdx
	testl	%eax, %eax
	jne	.L156
	movl	20(%rsp), %r8d
	testl	%r8d, %r8d
	je	.L139
	movq	16(%rbx), %rax
	movl	16(%rax), %eax
	cmpl	%eax, %r8d
	ja	.L139
	cmpl	48(%rbx), %eax
	jbe	.L139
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
	jne	.L139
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
	je	.L140
	xorl	%eax, %eax
	leaq	(%r10,%rdx), %rsi
	jmp	.L141
.L184:
	leaq	1(%rax), %rdx
	cmpq	%rdx, %rcx
	je	.L183
	movq	%rdx, %rax
.L141:
	movzbl	(%rsi,%rax), %edx
	cmpb	%dl, 64(%rsp,%rax)
	je	.L184
.L139:
	movl	$4, %r12d
	jmp	.L125
	.p2align 4,,10
	.p2align 3
.L181:
	cmpl	$-1, %r8d
	jne	.L128
	jmp	.L151
.L134:
	testl	%r14d, %r14d
	je	.L128
	movq	24(%rbx), %rax
	xorl	%edx, %edx
	movzwl	28(%rax), %ecx
	movl	$500, %eax
	leal	8(%rcx), %r8d
	divl	%r8d
	cmpl	%r14d, %eax
	jb	.L128
	leal	1(%rsi), %r13d
	movl	48(%rbx), %edi
	movl	%r14d, 12(%rsp)
	movzwl	%cx, %edx
	movl	%r13d, %r14d
	movq	%rbp, %r13
	movq	%rbx, %rbp
.L149:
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
	call	cxvisit
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L177
	movl	48(%rbp), %edi
	cmpl	%r12d, %edi
	je	.L128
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
	jne	.L128
	movq	16(%rbp), %rax
	movq	(%rax), %r9
	testq	%rdx, %rdx
	je	.L147
	movl	%ebx, %ecx
	xorl	%eax, %eax
	addq	%r9, %rsi
	addq	%r13, %rcx
	jmp	.L148
	.p2align 4,,10
	.p2align 3
.L185:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L147
.L148:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, 12(%rax,%rcx)
	je	.L185
	jmp	.L128
.L182:
	movl	%esi, 52(%rbx)
	jmp	.L136
.L147:
	addl	$1, %r15d
	cmpl	%r15d, 12(%rsp)
	je	.L177
	movzwl	%r11w, %ecx
	jmp	.L149
.L183:
	movl	48(%rbx), %edx
	testl	%edx, %edx
	jne	.L154
.L179:
	movq	16(%r11), %rcx
.L144:
	movl	%edx, %eax
	addl	$1, %r12d
	addl	$1, %edx
	leaq	(%rcx,%rax,8), %rax
	movl	%r8d, (%rax)
	movl	%edi, 4(%rax)
	movl	%edx, 48(%rbx)
	cmpl	%r12d, %r14d
	je	.L146
	movzwl	%r9w, %ecx
	jmp	.L137
.L177:
	movl	%r10d, %r12d
	jmp	.L125
.L140:
	movl	48(%rbx), %edx
	testl	%edx, %edx
	je	.L179
	movq	16(%r11), %rcx
	leal	-1(%rdx), %eax
	movl	(%rcx,%rax,8), %r11d
.L152:
	cmpl	%r11d, %r8d
	ja	.L144
	jmp	.L128
.L154:
	movq	16(%r11), %rcx
	leal	-1(%rdx), %esi
	leaq	(%rcx,%rsi,8), %rsi
	movl	4(%rsi), %r15d
	movl	(%rsi), %r11d
	xorl	%esi, %esi
	addq	%r15, %r10
	jmp	.L145
.L143:
	leaq	1(%rsi), %r15
	cmpq	%rax, %rsi
	je	.L152
	movq	%r15, %rsi
.L145:
	movzbl	64(%rsp,%rsi), %r15d
	cmpb	%r15b, (%r10,%rsi)
	je	.L143
	jb	.L144
	jmp	.L128
.L156:
	movl	%eax, %r12d
	jmp	.L125
.L146:
	movl	48(%rsp), %edx
	movq	24(%rsp), %rax
	xorl	%r12d, %r12d
	imulq	%r13, %rdx
	subq	$24, %rax
	subq	%rdx, %rax
	movzwl	34(%rsp), %edx
	cmpq	%rdx, %rax
	setne	%r12b
	jmp	.L125
	.size	cxvisit, .-cxvisit
	.p2align 4
	.type	cxheader, @function
cxheader:
	movzbl	14(%rdi), %ecx
	movl	$2, %eax
	cmpl	%esi, %ecx
	jne	.L186
	cmpb	$1, 15(%rdi)
	jne	.L186
	cmpw	$1024, 16(%rdi)
	jne	.L186
	cmpw	$512, 18(%rdi)
	jne	.L186
	cmpw	$0, 502(%rdi)
	jne	.L186
	movl	%edx, %ecx
	movl	$20, %eax
	xorl	$1, %ecx
	andl	$1, %ecx
	jmp	.L189
	.p2align 4,,10
	.p2align 3
.L208:
	cmpl	$23, %eax
	ja	.L196
.L188:
	addq	$1, %rax
	cmpq	$502, %rax
	je	.L207
.L189:
	cmpb	$0, (%rdi,%rax)
	je	.L188
	testb	%cl, %cl
	je	.L208
.L196:
	movl	$2, %eax
.L186:
	ret
.L207:
	testl	%edx, %edx
	je	.L190
	cmpb	$82, 20(%rdi)
	movl	$2, %eax
	jne	.L186
	cmpb	$67, 21(%rdi)
	jne	.L186
	cmpb	$72, 22(%rdi)
	jne	.L186
	cmpb	$66, 23(%rdi)
	jne	.L186
.L190:
	cmpw	$1, 506(%rdi)
	movl	$2, %eax
	jne	.L186
	movzwl	504(%rdi), %esi
	cmpw	%si, 510(%rdi)
	jne	.L186
	xorl	%eax, %eax
	cmpw	$0, 508(%rdi)
	setne	%al
	addl	%eax, %eax
	ret
	.size	cxheader, .-cxheader
	.p2align 4
	.type	hrntx_file_close, @function
hrntx_file_close:
	movq	$0, (%rdi)
	movq	%rdi, %r8
	xorl	%r9d, %r9d
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movl	$0, 32(%rdi)
	movq	40(%rdi), %rdi
	testq	%rdi, %rdi
	je	.L210
	movq	56(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %r9d
	testq	%rax, %rax
	js	.L210
	movq	$0, 40(%r8)
	xorl	%r9d, %r9d
	movq	$0, 56(%r8)
.L210:
	movq	48(%r8), %rdi
	testq	%rdi, %rdi
	je	.L209
	movq	64(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L214
	movq	$0, 48(%r8)
	movq	$0, 64(%r8)
.L209:
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L214:
	movl	$7, %r9d
	movl	%r9d, %eax
	ret
	.size	hrntx_file_close, .-hrntx_file_close
	.p2align 4
	.type	hrdbf_app_order_sync, @function
hrdbf_app_order_sync:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rdx
	addq	$hrdbf_wa_tab, %rdx
	movq	33272(%rdx), %rcx
	movl	33216(%rdx), %esi
	cmpq	%rsi, %rcx
	jnb	.L220
	movq	33208(%rdx), %rdx
	movl	(%rdx,%rcx,8), %edx
.L221:
	imulq	$41576, %rax, %rax
	movq	%rdx, hrdbf_wa_tab+24(%rax)
	addq	$hrdbf_wa_tab, %rax
	cmpq	%rsi, %rcx
	setnb	39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L220:
	movl	16(%rdx), %edx
	addq	$1, %rdx
	jmp	.L221
	.size	hrdbf_app_order_sync, .-hrdbf_app_order_sync
	.p2align 4
	.type	hrdbf_app_pad_ll, @function
hrdbf_app_pad_ll:
	pushq	%rbx
	movl	%esi, %r9d
	movq	%rdi, %r11
	movq	%rdx, %r8
	movq	%rdi, %rsi
	subq	$32, %rsp
	testq	%rdi, %rdi
	js	.L241
	jne	.L224
	movb	$48, (%rsp)
	movl	$1, %ecx
	subq	$1, %r9
	je	.L226
.L225:
	leaq	(%r8,%rsi), %rax
	leaq	(%rax,%r9), %rdx
	.p2align 4,,10
	.p2align 3
.L230:
	movb	$48, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L230
	addq	%rsi, %r9
.L226:
	movq	%rsp, %rdi
	leaq	-1(%rsp,%rcx), %rax
	leaq	(%r8,%r9), %rdx
	.p2align 4,,10
	.p2align 3
.L231:
	movzbl	(%rax), %esi
	addq	$1, %rdx
	movb	%sil, -1(%rdx)
	movq	%rax, %rsi
	subq	$1, %rax
	cmpq	%rsi, %rdi
	jne	.L231
	addq	$32, %rsp
	leaq	(%rcx,%r9), %rax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L241:
	negq	%rsi
.L224:
	movabsq	$-3689348814741910323, %rbx
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L227:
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
	ja	.L227
	testq	%r11, %r11
	jns	.L233
	movb	$45, (%r8)
	addq	$2, %r10
	movl	$1, %esi
.L228:
	subq	%r10, %r9
	jne	.L225
	movq	%rsi, %r9
	jmp	.L226
.L233:
	movq	%rcx, %r10
	xorl	%esi, %esi
	jmp	.L228
	.size	hrdbf_app_pad_ll, .-hrdbf_app_pad_ll
	.p2align 4
	.type	hrdbf_app_cursor_replant, @function
hrdbf_app_cursor_replant:
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$41576, %r8, %rax
	movl	hrdbf_wa_tab+33216(%rax), %ecx
	addq	$hrdbf_wa_tab, %rax
	testl	%ecx, %ecx
	je	.L246
	movq	33208(%rax), %rsi
	xorl	%eax, %eax
	jmp	.L245
	.p2align 4,,10
	.p2align 3
.L248:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.L244
.L245:
	movl	(%rsi,%rax,8), %edx
	cmpq	%rdi, %rdx
	jne	.L248
.L244:
	imulq	$41576, %r8, %r8
	movq	%rax, hrdbf_wa_tab+33272(%r8)
	ret
.L246:
	xorl	%eax, %eax
	jmp	.L244
	.size	hrdbf_app_cursor_replant, .-hrdbf_app_cursor_replant
	.p2align 4
	.type	hrntx_ts_key.part.0, @function
hrntx_ts_key.part.0:
	movl	%edi, %edi
	movq	%rdx, %r8
	movl	%esi, %r9d
	pushq	%r12
	subq	$1721120, %rdi
	pushq	%rbp
	movabsq	$4137408090565272301, %rdx
	movabsq	$3234497591006606311, %r11
	movq	%rdi, %rax
	pushq	%rbx
	mulq	%rdx
	movq	%rdx, %rsi
	movq	%rdx, %rbx
	shrq	$15, %rsi
	shrq	$15, %rbx
	imulq	$146097, %rsi, %rax
	movq	%rdi, %rsi
	movabsq	$-1896998432287073591, %rdi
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
	movabsq	$7429236654343298871, %rdx
	subq	%rdi, %rcx
	movq	%rcx, %rax
	mulq	%rdx
	movq	%rcx, %rax
	shrq	$2, %rcx
	subq	%rdx, %rax
	shrq	%rax
	leaq	(%rdx,%rax), %r10
	leaq	(%rbx,%rbx,4), %rax
	movabsq	$2070078458244228039, %rdx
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
	movabsq	$-3689348814741910323, %r11
	leaq	(%r10,%rax,8), %rax
	leaq	(%rax,%rax,4), %rax
	shrq	$6, %rdx
	subq	%rdx, %rsi
	movq	%rsi, %rcx
	movabsq	$3858142551364089227, %rsi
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
	ja	.L250
	addq	$3, %rsi
.L251:
	movl	%r9d, %edx
	movl	%r9d, %r11d
	movl	$2290649225, %r10d
	movabsq	$2951479051793528259, %r12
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
	movabsq	$2361183241434822607, %r10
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
	movabsq	$-3689348814741910323, %r12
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
.L250:
	subq	$9, %rsi
	cmpq	$3, %rsi
	adcq	$0, %rdi
	jmp	.L251
	.size	hrntx_ts_key.part.0, .-hrntx_ts_key.part.0
	.p2align 4
	.type	nxvisit, @function
nxvisit:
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
	ja	.L257
	movl	%esi, %ebx
	testl	%esi, %esi
	je	.L257
	testl	$1023, %esi
	jne	.L257
	movq	8(%rax), %rax
	movq	%rdi, %rbp
	movl	%esi, %edi
	subq	$1024, %rax
	cmpq	%rax, %rdi
	ja	.L257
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
	jne	.L257
	orl	%edx, %ecx
	leaq	(%r12,%rdi), %r14
	movb	%cl, (%rax)
	movzwl	(%r14), %r13d
	movzwl	32(%rbp), %eax
	cmpw	%r13w, %ax
	jb	.L257
	testw	%r13w, %r13w
	jne	.L302
	testl	%esi, %esi
	je	.L302
	.p2align 4,,10
	.p2align 3
.L257:
	movl	$1, %eax
.L253:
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
.L302:
	leal	4(%rax,%rax), %eax
	xorl	%r11d, %r11d
	leaq	4(%r14), %r15
	movl	%eax, (%rsp)
.L262:
	movzwl	%r11w, %eax
	movzwl	2(%r14,%rax,2), %r8d
	movq	%r8, %rax
	cmpl	(%rsp), %r8d
	jl	.L257
	movzwl	34(%rbp), %edx
	addq	%rdx, %rax
	movq	%rdx, %rdi
	cmpq	$1024, %rax
	ja	.L257
	testw	%r11w, %r11w
	je	.L259
	leal	-1(%r11), %edx
	leaq	2(%r14), %rax
	movzwl	%dx, %edx
	leal	(%r8,%rdi), %r10d
	leaq	(%r15,%rdx,2), %r9
	.p2align 4,,10
	.p2align 3
.L261:
	movzwl	(%rax), %edx
	leal	(%rdx,%rdi), %ecx
	cmpl	%ecx, %r8d
	jge	.L260
	cmpl	%r10d, %edx
	jl	.L257
.L260:
	addq	$2, %rax
	cmpq	%r9, %rax
	jne	.L261
.L259:
	addl	$1, %r11d
	cmpw	%r11w, %r13w
	jnb	.L262
	movzwl	2(%r14), %eax
	movl	(%r14,%rax), %r15d
	testl	%r15d, %r15d
	jne	.L263
	movl	40(%rbp), %eax
	testl	%eax, %eax
	js	.L336
	cmpl	%esi, %eax
	jne	.L257
.L263:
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
.L291:
	movzwl	2(%r13), %ecx
	movl	(%r14,%rcx), %esi
	movq	%rcx, %r9
	testl	%esi, %esi
	setne	%al
	cmpb	19(%rsp), %al
	jne	.L257
	testl	%r15d, %r15d
	jne	.L265
.L268:
	cmpq	%r13, (%rsp)
	je	.L266
	movl	4(%r14,%rcx), %r8d
	testl	%r8d, %r8d
	je	.L275
	movq	8(%rbp), %rax
	movl	16(%rax), %eax
	cmpl	%r8d, %eax
	jb	.L275
	cmpl	36(%rbp), %eax
	jbe	.L275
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
	jne	.L275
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
	jne	.L337
	movzwl	28(%rsi), %edi
	testq	%rdi, %rdi
	je	.L280
	xorl	%eax, %eax
	leaq	(%r12,%r10), %rdx
	jmp	.L281
.L339:
	addq	$1, %rax
	cmpq	%rax, %rdi
	je	.L338
.L281:
	movzbl	(%rcx,%rax), %r11d
	cmpb	%r11b, (%rdx,%rax)
	je	.L339
.L275:
	movl	$4, %eax
	jmp	.L253
.L265:
	movl	20(%rsp), %edx
	movq	%rbp, %rdi
	movl	%ecx, 32(%rsp)
	movq	%rcx, 24(%rsp)
	call	nxvisit
	movq	24(%rsp), %rcx
	movl	32(%rsp), %r9d
	testl	%eax, %eax
	je	.L268
	jmp	.L253
	.p2align 4,,10
	.p2align 3
.L337:
	movl	(%rcx), %edi
	movl	4(%rcx), %esi
	movl	%edi, %eax
	orl	%esi, %eax
	je	.L340
	leaq	48(%rsp), %rcx
	movq	%r10, 40(%rsp)
	movq	%rcx, %rdx
	movl	%r8d, 36(%rsp)
	movl	%r10d, 32(%rsp)
	movq	%rcx, 24(%rsp)
	call	hrntx_ts_key.part.0
	movq	40(%rsp), %r10
	movl	36(%rsp), %r8d
	movl	32(%rsp), %r9d
	movq	24(%rsp), %rcx
.L274:
	xorl	%eax, %eax
	leaq	(%r12,%r10), %rdx
.L276:
	movzbl	(%rcx,%rax), %esi
	cmpb	%sil, (%rdx,%rax)
	jne	.L275
	addq	$1, %rax
	cmpq	$17, %rax
	jne	.L276
	movq	0(%rbp), %rsi
	movl	36(%rbp), %ecx
	movq	16(%rsi), %rax
	testl	%ecx, %ecx
	jne	.L341
.L279:
	movq	16(%rsi), %rax
	movl	%ecx, %edx
	addl	$1, %ecx
	addq	$2, %r13
	leaq	(%rax,%rdx,8), %rax
	movl	%r8d, (%rax)
	movl	%r9d, 4(%rax)
	movl	%ecx, 36(%rbp)
	cmpq	%r13, 8(%rsp)
	jne	.L291
.L266:
	xorl	%eax, %eax
	jmp	.L253
.L336:
	movl	%esi, 40(%rbp)
	jmp	.L263
.L338:
	movl	36(%rbp), %ecx
	movq	16(%rsi), %rdi
	testl	%ecx, %ecx
	je	.L279
	leal	-1(%rcx), %r10d
	leaq	(%rdi,%r10,8), %rdi
	movl	(%rdi), %r10d
	movl	4(%rdi), %r11d
.L296:
	movq	%rax, 24(%rsp)
	xorl	%edi, %edi
	addq	%r12, %r11
	jmp	.L286
.L284:
	addq	$1, %rdi
	cmpq	24(%rsp), %rdi
	jnb	.L342
.L286:
	movzbl	(%rdx,%rdi), %eax
	cmpb	%al, (%r11,%rdi)
	je	.L284
	sbbl	%eax, %eax
	orl	$1, %eax
	cmpl	$0, 48(%rbp)
	jns	.L293
	xorl	%edx, %edx
	testl	%eax, %eax
	setg	%dl
	movl	%edx, 48(%rbp)
.L293:
	cmpl	$0, 48(%rbp)
	jle	.L288
	cmpl	$-1, %eax
	je	.L257
.L294:
	testb	$1, %al
	jne	.L279
	cmpl	%r10d, %r8d
	ja	.L279
	jmp	.L257
.L340:
	leaq	48(%rsp), %rcx
	leaq	65(%rsp), %rdx
	movq	%rcx, %rax
.L273:
	movb	$48, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L273
	jmp	.L274
.L341:
	leal	-1(%rcx), %edi
	leaq	(%rax,%rdi,8), %rdi
	movzwl	28(%rsi), %eax
	movl	(%rdi), %r10d
	movl	4(%rdi), %r11d
	movl	48(%rbp), %edi
	testq	%rax, %rax
	jne	.L296
.L283:
	xorl	%eax, %eax
	testl	%edi, %edi
	jg	.L294
.L295:
	cmpl	%r10d, %r8d
	ja	.L279
	testl	%eax, %eax
	jne	.L279
	jmp	.L257
.L342:
	xorl	%eax, %eax
	cmpl	$0, 48(%rbp)
	jg	.L294
	jmp	.L295
.L280:
	movl	36(%rbp), %ecx
	movq	16(%rsi), %rax
	testl	%ecx, %ecx
	je	.L279
	leal	-1(%rcx), %edx
	movl	48(%rbp), %edi
	movl	(%rax,%rdx,8), %r10d
	jmp	.L283
.L288:
	cmpl	$1, %eax
	jne	.L295
	jmp	.L257
	.size	nxvisit, .-nxvisit
	.p2align 4
	.globl	hrntx_open
	.type	hrntx_open, @function
hrntx_open:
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
	ja	.L343
	movq	%rsi, %rax
	testq	%rsi, %rsi
	je	.L343
	testl	$1023, %edx
	jne	.L343
	testq	%rbp, %rbp
	je	.L343
	cmpb	$0, 40(%rbp)
	je	.L343
	cmpw	$6, (%rsi)
	movl	$2, %r10d
	jne	.L343
	cmpw	$0, 16(%rsi)
	jne	.L343
	cmpw	$1, 280(%rsi)
	ja	.L343
	movq	%rdi, %rbx
	movq	$-2, %rcx
	jmp	.L346
	.p2align 4,,10
	.p2align 3
.L345:
	addq	$1, %rcx
	cmpq	$744, %rcx
	je	.L422
.L346:
	leaq	-258(%rcx), %rsi
	cmpq	$11, %rsi
	jbe	.L345
	cmpq	$1, %rcx
	jbe	.L345
	cmpb	$0, 280(%rax,%rcx)
	je	.L345
.L388:
	movl	$2, %r10d
.L343:
	addq	$88, %rsp
	movl	%r10d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L422:
	movzwl	14(%rax), %r15d
	movl	$1, %r10d
	leal	-1(%r15), %ecx
	cmpw	$254, %cx
	ja	.L343
	leal	8(%r15), %edi
	movw	%di, 2(%rsp)
	cmpw	%di, 12(%rax)
	jne	.L343
	movzwl	18(%rax), %esi
	leal	-1(%rsi), %ecx
	movw	%si, 4(%rsp)
	cmpw	$509, %cx
	ja	.L343
	movl	%esi, %ecx
	shrw	%cx
	cmpw	%cx, 20(%rax)
	jne	.L343
	leal	1(%rsi), %ecx
	movzwl	%di, %edi
	xorl	%r12d, %r12d
	movzwl	%cx, %esi
	addq	%rcx, %rcx
	imulq	%rdi, %rsi
	andl	$131070, %ecx
	leaq	2(%rsi,%rcx), %rcx
	cmpq	$1024, %rcx
	jbe	.L347
	jmp	.L343
	.p2align 4,,10
	.p2align 3
.L348:
	addq	$1, %r12
	cmpq	$256, %r12
	je	.L388
.L347:
	cmpb	$0, 22(%rax,%r12)
	jne	.L348
	testq	%r12, %r12
	je	.L388
	movzwl	36(%rbp), %edi
	movw	%di, 6(%rsp)
	testq	%rdi, %rdi
	je	.L388
	movq	%rdx, 8(%rsp)
	movq	%rbp, %r13
	xorl	%r14d, %r14d
	movq	%rdi, %rdx
.L349:
	xorl	%esi, %esi
	jmp	.L358
	.p2align 4,,10
	.p2align 3
.L423:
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
	jne	.L351
	addq	$1, %rsi
	cmpq	%r12, %rsi
	jnb	.L350
	cmpq	$10, %rsi
	ja	.L350
.L358:
	movzbl	64(%r13,%rsi), %ecx
	testb	%cl, %cl
	jne	.L423
.L351:
	cmpq	%r12, %rsi
	je	.L367
.L355:
	addq	$1, %r14
	addq	$16, %r13
	cmpq	%rdx, %r14
	jne	.L349
	jmp	.L388
.L350:
	cmpq	%r12, %rsi
	jne	.L355
	cmpq	$11, %rsi
	je	.L356
.L367:
	movq	%r14, %rcx
	salq	$4, %rcx
	addq	%rbp, %rcx
	cmpb	$0, 64(%rsi,%rcx)
	jne	.L355
.L356:
	movq	8(%rsp), %rdx
	movl	%r14d, %esi
	cmpw	%r14w, 6(%rsp)
	je	.L388
	movq	%r14, %rcx
	salq	$4, %rcx
	addq	%rbp, %rcx
	movzbl	75(%rcx), %edi
	cmpb	$64, %dil
	je	.L393
	cmpb	$84, %dil
	je	.L393
	cmpb	$68, %dil
	je	.L424
	cmpb	$67, %dil
	jne	.L388
	movzbl	76(%rcx), %ecx
	cmpw	%cx, %r15w
	jne	.L388
.L421:
	xorl	%ecx, %ecx
.L361:
	movl	%ecx, 60(%rsp)
	movl	16(%rbp), %ecx
	cmpq	%r9, %rcx
	ja	.L392
	testq	%r8, %r8
	jne	.L394
	testl	%ecx, %ecx
	jne	.L392
.L394:
	movq	%rdx, %rdi
	addq	$7, %rcx
	shrq	$10, %rdi
	shrq	$3, %rcx
	addq	$7, %rdi
	shrq	$3, %rdi
	cmpq	$0, 144(%rsp)
	je	.L392
	addq	%rdi, %rcx
	cmpq	152(%rsp), %rcx
	ja	.L392
	movq	144(%rsp), %r9
	addq	%r9, %rcx
.L364:
	movb	$0, (%r9)
	addq	$1, %r9
	cmpq	%rcx, %r9
	jne	.L364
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
	call	nxvisit
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L365
	movl	52(%rsp), %eax
	cmpl	16(%rbp), %eax
	je	.L366
	movl	$4, %r10d
.L365:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L343
.L393:
	cmpw	$17, %r15w
	jne	.L388
	movl	$1, %ecx
	jmp	.L361
.L366:
	movl	%eax, 24(%rbx)
	xorl	%eax, %eax
	cmpl	$0, 64(%rsp)
	setg	%al
	movl	%eax, 32(%rbx)
	jmp	.L343
.L392:
	movl	$3, %r10d
	jmp	.L343
.L424:
	cmpw	$8, %r15w
	je	.L421
	jmp	.L388
	.size	hrntx_open, .-hrntx_open
	.p2align 4
	.type	hrntx_file_flush, @function
hrntx_file_flush:
	movl	72(%rdi), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	je	.L447
	cmpq	$0, 40(%rdi)
	movq	%rdi, %r9
	je	.L447
	cmpq	$0, 56(%rdi)
	je	.L447
	pushq	%rbx
	xorl	%r10d, %r10d
	movl	$257, %ebx
	movq	$-100, %rdi
	movl	$524290, %edx
	.p2align 4,,10
	.p2align 3
.L427:
	movq	%rbx, %rax
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.L427
	testq	%rax, %rax
	js	.L450
	movq	56(%r9), %rdx
	xorl	%r10d, %r10d
	xorl	%esi, %esi
	movl	$77, %eax
	movq	%r8, %rdi
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L429
	movq	56(%r9), %rdx
	movl	$18, %ebx
	testq	%rdx, %rdx
	je	.L431
	.p2align 4,,10
	.p2align 3
.L430:
	movq	40(%r9), %rsi
	subq	%r10, %rdx
	movq	%rbx, %rax
	movq	%r8, %rdi
	addq	%r10, %rsi
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L432
	testq	%rax, %rax
	jle	.L451
	addq	%rax, %r10
.L432:
	movq	56(%r9), %rdx
	cmpq	%r10, %rdx
	ja	.L430
.L431:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L450
	movl	$0, 72(%r9)
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L447:
	ret
	.p2align 4,,10
	.p2align 3
.L451:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L450:
	movl	$7, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L429:
	movl	$3, %eax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %eax
	popq	%rbx
	ret
	.size	hrntx_file_flush, .-hrntx_file_flush
	.p2align 4
	.type	hrdbf_file_append.part.0, @function
hrdbf_file_append.part.0:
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
	ja	.L452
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
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	leaq	4095(%rax), %rdx
	movq	%rax, %r13
	movl	$8, %eax
	cmpq	$4094, %rdx
	jbe	.L452
	testq	%r13, %r13
	je	.L452
	xorl	%edx, %edx
	xorl	%eax, %eax
	cmpq	$0, 32968(%rbx)
	je	.L457
	.p2align 4,,10
	.p2align 3
.L454:
	movq	32960(%rbx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, 0(%r13,%rax)
	leal	1(%rdx), %eax
	movq	%rax, %rdx
	cmpq	32968(%rbx), %rax
	jb	.L454
.L457:
	leaq	0(%r13,%rbp), %r8
	xorl	%eax, %eax
	cmpw	$0, 34(%rbx)
	movq	%r8, %rdx
	je	.L456
	.p2align 4,,10
	.p2align 3
.L455:
	movb	$32, (%r8,%rax)
	movzwl	34(%rbx), %ecx
	addq	$1, %rax
	movq	%rcx, %rdx
	cmpl	%eax, %ecx
	ja	.L455
	addq	%r8, %rdx
.L456:
	movb	$26, (%rdx)
	xorl	%edx, %edx
	movq	%rsp, %rsi
	movl	$228, %eax
	movq	%rdx, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L458
	movabsq	$1749024623285053783, %rdx
	movq	(%rsp), %rcx
	movabsq	$4137408090565272301, %rsi
	movabsq	$-1896998432287073591, %rdi
	movabsq	$3234497591006606311, %r11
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
	movabsq	$7429236654343298871, %rdx
	subq	%rdi, %rcx
	movq	%rcx, %rax
	mulq	%rdx
	movq	%rcx, %rax
	shrq	$2, %rcx
	subq	%rdx, %rax
	shrq	%rax
	leaq	(%rdx,%rax), %rdi
	leaq	(%rsi,%rsi,4), %rax
	movabsq	$2070078458244228039, %rdx
	leaq	(%rax,%rax,4), %r9
	movq	%rcx, %rax
	shrq	$8, %rdi
	mulq	%rdx
	movq	%rcx, %rax
	salq	$4, %r9
	addq	%rdi, %r9
	shrq	$10, %rdx
	leaq	(%rdx,%r10), %rsi
	movabsq	$-3689348814741910323, %r10
	mulq	%r11
	leaq	(%rdi,%rdi,8), %rax
	leaq	(%rdi,%rax,8), %rax
	leaq	(%rax,%rax,4), %rax
	shrq	$6, %rdx
	subq	%rdx, %rsi
	movabsq	$3858142551364089227, %rdx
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
	jbe	.L492
	subq	$9, %rsi
	cmpq	$3, %rsi
	adcq	$0, %r9
.L460:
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
.L463:
	movq	33000(%rbx), %rdi
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L463
	testq	%rax, %rax
	jle	.L458
	cmpq	%rdx, %rax
	ja	.L458
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L463
	leaq	28(%r13), %rsi
	movl	$18, %r9d
	movl	$1, %edx
.L464:
	movq	33000(%rbx), %rdi
	movl	$28, %r10d
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L464
	cmpq	$1, %rax
	jne	.L458
	movl	$18, %r9d
	movq	%r8, %rsi
	movq	%rbp, %r10
	movq	%r12, %rdx
.L465:
	movq	33000(%rbx), %rdi
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L465
	testq	%rax, %rax
	jle	.L458
	cmpq	%rdx, %rax
	ja	.L458
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L465
	movq	32960(%rbx), %rdi
	movq	32968(%rbx), %rsi
	movl	$11, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L458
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
.L452:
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
.L458:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r13, %rdi
	movq	%r14, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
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
.L492:
	addq	$3, %rsi
	jmp	.L460
	.size	hrdbf_file_append.part.0, .-hrdbf_file_append.part.0
	.p2align 4
	.type	hrdbf_file_write_memo.part.0, @function
hrdbf_file_write_memo.part.0:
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
	je	.L513
	cmpq	$7, 32984(%rdi)
	movq	%rdi, %rbx
	movl	$1, %eax
	jbe	.L493
	movl	(%rdx), %r14d
	testl	%r14d, %r14d
	je	.L493
	movl	%r14d, %r12d
	movq	%rsi, %r15
	salq	$9, %r12
	leaq	(%r12,%rbp), %rax
	leaq	2(%rax), %rsi
	movq	%rax, 8(%rsp)
	movl	$4, %eax
	movq	%rsi, 16(%rsp)
	cmpq	$1073741824, %rsi
	ja	.L493
	movl	$9, %r13d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$3, %edx
	movl	$34, %r10d
	movq	$-1, %r8
	movq	%r13, %rax
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	leaq	4095(%rax), %rdx
	movq	%rax, %r13
	movl	$8, %eax
	cmpq	$4094, %rdx
	jbe	.L493
	testq	%r13, %r13
	je	.L493
	movq	32984(%rbx), %rax
	testq	%rax, %rax
	je	.L498
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.L496:
	movq	32976(%rbx), %rax
	movzbl	(%rax,%rdx), %eax
	movb	%al, 0(%r13,%rdx)
	movq	32984(%rbx), %rax
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jb	.L496
	jmp	.L546
	.p2align 4,,10
	.p2align 3
.L513:
	movl	$1, %eax
.L493:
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
.L498:
	movb	$0, 0(%r13,%rax)
	addq	$1, %rax
.L546:
	cmpq	%rax, %r12
	ja	.L498
	leaq	(%r12,%r13), %rsi
	testq	%rbp, %rbp
	je	.L499
	movq	8(%rsp), %rax
	movq	%r15, %rdx
	subq	%rsi, %rdx
	leaq	(%rax,%r13), %rdi
	movq	%rsi, %rax
	.p2align 4,,10
	.p2align 3
.L500:
	movzbl	(%rdx,%rax), %ecx
	addq	$1, %rax
	movb	%cl, -1(%rax)
	cmpq	%rax, %rdi
	jne	.L500
.L499:
	movq	8(%rsp), %rax
	movq	%rbp, %rdx
	movb	$26, 0(%r13,%rax)
	movb	$26, 1(%rax,%r13)
	leaq	513(%rbp), %rax
	shrq	$9, %rax
	addl	%r14d, %eax
	movl	%eax, 0(%r13)
	addq	$2, %rdx
	je	.L501
	movl	$18, %r8d
	movq	%r12, %r10
	.p2align 4,,10
	.p2align 3
.L505:
	movq	33016(%rbx), %rdi
	movq	%r8, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L505
	testq	%rax, %rax
	jle	.L520
	cmpq	%rdx, %rax
	ja	.L520
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L505
.L501:
	movq	%r13, %rsi
	movl	$4, %edx
	xorl	%r10d, %r10d
	movl	$18, %r8d
	.p2align 4,,10
	.p2align 3
.L510:
	movq	33016(%rbx), %rdi
	movq	%r8, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L510
	testq	%rax, %rax
	jle	.L520
	cmpq	%rdx, %rax
	ja	.L520
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L510
	movq	33016(%rbx), %rdi
	movq	16(%rsp), %rsi
	movl	$77, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L547
	movl	$11, %r8d
	movq	32976(%rbx), %rdi
	movq	32984(%rbx), %rsi
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L548
	movq	16(%rsp), %rax
	movq	%r13, 32976(%rbx)
	movq	%r13, 48(%rbx)
	movq	%rax, 32984(%rbx)
	movq	%rax, 56(%rbx)
	movq	(%rsp), %rax
	movl	%r14d, (%rax)
	xorl	%eax, %eax
	jmp	.L493
	.p2align 4,,10
	.p2align 3
.L520:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r13, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %eax
	jmp	.L493
.L547:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	movq	%r13, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %eax
	jmp	.L493
.L548:
	movq	16(%rsp), %rsi
	movq	%r8, %rax
	movq	%r13, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %eax
	jmp	.L493
	.size	hrdbf_file_write_memo.part.0, .-hrdbf_file_write_memo.part.0
	.p2align 4
	.type	hrntx_file_open.part.0, @function
hrntx_file_open.part.0:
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
.L550:
	movq	%r8, %rax
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L550
	movq	%rax, %rbx
	testq	%rax, %rax
	js	.L577
	movl	$8, %r8d
	xorl	%esi, %esi
	movl	$2, %edx
	movq	%rbx, %rdi
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r13
	testq	%rax, %rax
	js	.L552
	leaq	-2048(%rax), %rax
	cmpq	$67106816, %rax
	ja	.L603
	cmpl	$1, %r12d
	movq	%r13, %rax
	sbbq	%rcx, %rcx
	cqto
	andl	$512, %ecx
	addq	$512, %rcx
	idivq	%rcx
	movq	%rdx, %r15
	testq	%rdx, %rdx
	jne	.L557
	movq	%r8, %rax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L558
	movq	%r13, 56(%rbp)
	movl	$34, %r10d
	xorl	%r9d, %r9d
	movq	%r15, %rdi
	movq	$-1, %r8
	movl	$9, %eax
	movl	$3, %edx
	movq	%r13, %rsi
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4095, %rax
	jb	.L559
	movq	$0, 40(%rbp)
.L560:
	movq	$0, 56(%rbp)
	jmp	.L598
	.p2align 4,,10
	.p2align 3
.L603:
	movl	$3, %eax
	movq	%rsi, %rdx
.L602:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$1, %r10d
	testq	%rax, %rax
	js	.L599
.L555:
	movq	%rbp, %rdi
	call	hrntx_file_close
	testl	%eax, %eax
	cmovne	%eax, %r10d
.L549:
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
.L552:
	movl	$3, %eax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %r10d
	jmp	.L555
.L558:
	movl	$3, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %r10d
	jmp	.L555
.L564:
	movl	$3, %eax
	movq	%r9, %rsi
	movq	%r9, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L599:
	movl	$7, %r10d
	jmp	.L555
	.p2align 4,,10
	.p2align 3
.L577:
	movl	$7, %r10d
	jmp	.L549
	.p2align 4,,10
	.p2align 3
.L557:
	movl	$3, %eax
	movq	%rsi, %rdx
	jmp	.L602
	.p2align 4,,10
	.p2align 3
.L559:
	movq	%rax, 40(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.L560
	movq	56(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	movq	%rbx, %rdi
	testq	%rdx, %rdx
	jne	.L561
	jmp	.L562
	.p2align 4,,10
	.p2align 3
.L604:
	movq	40(%rbp), %rsi
.L561:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L563
	testq	%rax, %rax
	jle	.L564
	addq	%rax, %r8
.L563:
	movq	56(%rbp), %rdx
	cmpq	%r8, %rdx
	ja	.L604
	movq	%rdi, %rbx
.L562:
	leaq	31(%rsp), %rsi
	xorl	%r8d, %r8d
	movl	$1, %edx
	movq	%rbx, %rdi
	.p2align 4,,10
	.p2align 3
.L565:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L565
	movq	%rdi, %rbx
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.L566
	cmpl	$1, %r12d
	movl	16(%r14), %esi
	movq	56(%rbp), %rax
	sbbq	%rcx, %rcx
	andl	$512, %ecx
	leaq	0(,%rsi,8), %r15
	addq	$512, %rcx
	cmpq	$8388608, %rsi
	ja	.L568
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
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4095, %rax
	jb	.L569
	movq	$0, 48(%rbp)
.L570:
	movq	$0, 64(%rbp)
.L598:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$8, %r10d
	testq	%rax, %rax
	jns	.L555
	jmp	.L599
.L568:
	movl	$3, %eax
	movq	%r13, %rsi
	movq	%r13, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$4, %r10d
	testq	%rax, %rax
	jns	.L555
	jmp	.L599
.L566:
	movl	$3, %eax
	movq	%r8, %rsi
	movq	%r8, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %r10d
	jmp	.L555
.L569:
	movq	%rax, 48(%rbp)
	testq	%rax, %rax
	je	.L570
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
	je	.L574
	cmpl	$5, %r10d
	jne	.L602
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$3, %r10d
	testq	%rax, %rax
	jns	.L555
	jmp	.L599
	.p2align 4,,10
	.p2align 3
.L574:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L549
	jmp	.L599
	.size	hrntx_file_open.part.0, .-hrntx_file_open.part.0
	.p2align 4
	.type	cxmark.isra.0, @function
cxmark.isra.0:
	movl	%esi, %ecx
	shrl	$3, %esi
	movl	$1, %eax
	addq	%rsi, %rdi
	andl	$7, %ecx
	movzbl	(%rdi), %edx
	sall	%cl, %eax
	testb	%al, %dl
	jne	.L605
	orl	%eax, %edx
	movb	%dl, (%rdi)
.L605:
	ret
	.size	cxmark.isra.0, .-cxmark.isra.0
	.p2align 4
	.globl	hrcdx_open
	.type	hrcdx_open, @function
hrcdx_open:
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
	ja	.L611
	movq	%rsi, %r12
	testq	%rsi, %rsi
	je	.L611
	movq	%rdx, %rbp
	testl	$511, %edx
	jne	.L611
	movq	%rcx, %r13
	testq	%rcx, %rcx
	je	.L611
	cmpb	$0, 40(%rcx)
	je	.L611
	movq	%rdi, %rbx
	movl	$1, %edx
	movl	$224, %esi
	movq	%r12, %rdi
	call	cxheader
	testl	%eax, %eax
	jne	.L607
	cmpw	$10, 12(%r12)
	movl	$2, %eax
	jne	.L607
	cmpw	$1, 510(%r12)
	jne	.L607
	cmpb	$0, 512(%r12)
	jne	.L607
	movl	(%r12), %r10d
	cmpl	$1023, %r10d
	jbe	.L611
	testl	$511, %r10d
	jne	.L611
	movl	%r10d, %edx
	leaq	-512(%rbp), %r11
	cmpq	%r11, %rdx
	ja	.L611
	leaq	(%r12,%rdx), %rdi
	cmpw	$3, (%rdi)
	jne	.L607
	cmpw	$1, 2(%r12,%rdx)
	jne	.L607
	cmpl	$-1, 4(%r12,%rdx)
	jne	.L611
	cmpl	$-1, 8(%r12,%rdx)
	jne	.L611
	leaq	64(%rsp), %rdx
	movl	$10, %esi
	movl	%r10d, 24(%rsp)
	movq	%r9, %r15
	movq	%r11, 16(%rsp)
	movq	%rdi, 8(%rsp)
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L607
	leaq	52(%rsp), %rax
	xorl	%edx, %edx
	movq	%r8, %r14
	movl	$10, %ecx
	pushq	%rax
	movq	16(%rsp), %rdi
	leaq	64(%rsp), %r9
	leaq	104(%rsp), %r8
	leaq	72(%rsp), %rsi
	call	cxkey
	popq	%rdx
	testl	%eax, %eax
	jne	.L607
	movl	80(%rsp), %eax
	leal	24(%rax), %edx
	movq	56(%rsp), %rax
	subq	%rdx, %rax
	movzwl	66(%rsp), %edx
	cmpq	%rdx, %rax
	jne	.L611
	movl	52(%rsp), %r8d
	cmpl	$1023, %r8d
	jbe	.L611
	testl	$511, %r8d
	jne	.L611
	movq	16(%rsp), %r11
	movl	%r8d, %r9d
	cmpq	%r9, %r11
	jb	.L611
	leaq	-1024(%rbp), %rax
	cmpq	%r9, %rax
	jb	.L611
	movl	24(%rsp), %r10d
	cmpl	%r10d, %r8d
	je	.L611
	leal	512(%r8), %r11d
	cmpl	%r10d, %r11d
	je	.L611
	movabsq	$-8646911293074243583, %rdx
	xorl	%eax, %eax
	jmp	.L612
.L685:
	movq	%rdx, %rsi
	shrq	%cl, %rsi
	movq	%rsi, %rcx
	andb	$1, %cl
	je	.L649
	addq	$1, %rax
	cmpq	$10, %rax
	je	.L684
.L612:
	movzbl	96(%rsp,%rax), %ecx
	movb	%cl, 8(%rsp)
	subl	$32, %ecx
	cmpb	$63, %cl
	jbe	.L685
.L649:
	movl	$2, %eax
	jmp	.L607
	.p2align 4,,10
	.p2align 3
.L611:
	movl	$1, %eax
.L607:
	addq	$936, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L684:
	leaq	(%r12,%r9), %rax
	xorl	%edx, %edx
	movl	$96, %esi
	movq	%rax, %rdi
	movq	%rax, 24(%rsp)
	call	cxheader
	testl	%eax, %eax
	jne	.L607
	movzwl	510(%r12,%r9), %eax
	leaq	-2(%rax), %rdx
	cmpq	$254, %rdx
	ja	.L649
	leaq	(%r11,%rax), %rdx
	cmpb	$0, -1(%r12,%rdx)
	jne	.L649
	cmpb	$0, (%r12,%rdx)
	jne	.L649
	xorl	%edx, %edx
	leaq	(%r12,%r11), %rdi
	subq	$1, %rax
.L613:
	cmpb	$0, (%rdi,%rdx)
	je	.L649
	addq	$1, %rdx
	cmpq	%rdx, %rax
	ja	.L613
	movzwl	36(%r13), %ecx
	xorl	%r11d, %r11d
	movl	%ecx, 36(%rsp)
	movzwl	%cx, %ecx
	movq	%rcx, 40(%rsp)
.L614:
	cmpq	%r11, 40(%rsp)
	jbe	.L649
	movq	%r11, %rdx
	salq	$4, %rdx
	leaq	0(%r13,%rdx), %rcx
	xorl	%edx, %edx
	movq	%rcx, 8(%rsp)
.L623:
	movq	8(%rsp), %rcx
	movzbl	64(%rcx,%rdx), %ecx
	movb	%cl, 16(%rsp)
	testb	%cl, %cl
	je	.L617
	leal	-97(%rcx), %esi
	cmpb	$25, %sil
	ja	.L618
	subl	$32, %ecx
	movb	%cl, 16(%rsp)
.L618:
	movzbl	(%rdi,%rdx), %esi
	leal	-97(%rsi), %ecx
	cmpb	$25, %cl
	ja	.L619
	subl	$32, %esi
.L619:
	cmpb	16(%rsp), %sil
	jne	.L617
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.L615
	cmpq	$11, %rdx
	jne	.L623
	cmpq	$11, %rax
	jne	.L617
.L621:
	cmpl	%r11d, 36(%rsp)
	je	.L649
	movq	8(%rsp), %rax
	cmpb	$67, 75(%rax)
	jne	.L649
	movzbl	76(%rax), %eax
	cmpb	$-16, %al
	ja	.L648
	cmpw	12(%r12,%r9), %ax
	jne	.L649
	movl	16(%r13), %eax
	cmpq	%r15, %rax
	ja	.L653
	testq	%r14, %r14
	jne	.L655
	testl	%eax, %eax
	jne	.L653
.L655:
	movq	%rbp, %r9
	addq	$7, %rax
	shrq	$9, %r9
	shrq	$3, %rax
	addq	$7, %r9
	shrq	$3, %r9
	cmpq	$0, 992(%rsp)
	je	.L653
	addq	%r9, %rax
	cmpq	1000(%rsp), %rax
	ja	.L653
	xorl	%edx, %edx
.L625:
	movq	992(%rsp), %rcx
	movb	$0, (%rcx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.L625
	movzbl	(%rcx), %eax
	testb	$1, %al
	jne	.L626
	orl	$1, %eax
	movb	%al, (%rcx)
.L626:
	testb	$2, %al
	jne	.L627
	movq	992(%rsp), %rcx
	orl	$2, %eax
	movb	%al, (%rcx)
.L627:
	movq	992(%rsp), %rdi
	movl	%r10d, %esi
	shrl	$9, %r8d
	shrl	$9, %esi
	call	cxmark.isra.0
	movq	992(%rsp), %rdi
	movl	%r8d, %esi
	call	cxmark.isra.0
	movq	992(%rsp), %rdi
	leal	1(%r8), %esi
	call	cxmark.isra.0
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
.L628:
	movl	$0, 312(%rax)
	addq	$4, %rax
	movl	$0, 52(%rax)
	cmpq	%rdx, %rax
	jne	.L628
	movq	24(%rsp), %rax
	xorl	%edx, %edx
	leaq	352(%rsp), %rdi
	movl	(%rax), %esi
	call	cxvisit
	testl	%eax, %eax
	je	.L686
.L629:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L607
.L615:
	cmpq	$11, %rax
	je	.L621
	movq	%r11, %rdx
	salq	$4, %rdx
	addq	%r13, %rdx
	cmpb	$0, 64(%rdx,%rax)
	je	.L621
.L617:
	addq	$1, %r11
	jmp	.L614
.L653:
	movl	$3, %eax
	jmp	.L607
.L648:
	movl	$5, %eax
	jmp	.L607
.L686:
	movl	400(%rsp), %ecx
	movl	$4, %eax
	cmpl	16(%r13), %ecx
	jne	.L629
	xorl	%edx, %edx
	jmp	.L631
.L687:
	cmpq	$63, %rdx
	ja	.L656
.L631:
	movl	408(%rsp,%rdx,4), %eax
	testl	%eax, %eax
	je	.L630
	xorl	%eax, %eax
	cmpl	$-1, 664(%rsp,%rdx,4)
	setne	%al
.L630:
	addq	$1, %rdx
	testb	$1, %al
	je	.L687
.L656:
	testl	%eax, %eax
	jne	.L629
	movl	%ecx, 24(%rbx)
	jmp	.L607
	.size	hrcdx_open, .-hrcdx_open
	.p2align 4
	.type	put_number.isra.0, @function
put_number.isra.0:
	movq	%rdi, %r10
	movzwl	%cx, %ecx
	andl	$-9, %esi
	movl	%edx, %edi
	movl	$3, %eax
	leaq	(%r10,%rcx), %rdx
	cmpb	$70, %sil
	jne	.L688
	movzbl	%dil, %ecx
	cmpl	%r9d, %ecx
	jb	.L708
	subl	%r9d, %ecx
	je	.L694
	leal	-1(%rcx), %edi
	movq	%rdx, %rax
	addq	%rdx, %rdi
	.p2align 4,,10
	.p2align 3
.L695:
	movq	%rax, %rsi
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdi, %rsi
	jne	.L695
.L694:
	testl	%r9d, %r9d
	je	.L693
	leal	-1(%r9), %eax
	leaq	1(%r8,%rax), %rdi
	movl	%ecx, %eax
	subl	%r8d, %eax
	.p2align 4,,10
	.p2align 3
.L696:
	movzbl	(%r8), %esi
	leal	(%rax,%r8), %ecx
	addq	$1, %r8
	movb	%sil, (%rdx,%rcx)
	cmpq	%rdi, %r8
	jne	.L696
.L693:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L688:
	ret
	.p2align 4,,10
	.p2align 3
.L708:
	movq	%rdx, %rax
	movzbl	%dil, %edx
	addq	%rax, %rdx
	testl	%ecx, %ecx
	je	.L693
	.p2align 4,,10
	.p2align 3
.L692:
	movb	$42, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L692
	xorl	%eax, %eax
	ret
	.size	put_number.isra.0, .-put_number.isra.0
	.p2align 4
	.type	bn_shr_round, @function
bn_shr_round:
	movl	288(%rdi), %r9d
	movl	%esi, %r8d
	movl	%r9d, %esi
	sall	$5, %esi
	cmpl	%r8d, %esi
	jbe	.L754
	leal	-1(%r8), %edx
	xorl	%r10d, %r10d
	cmpl	%edx, %esi
	ja	.L755
.L716:
	cmpl	$1, %r8d
	je	.L717
	xorl	%ecx, %ecx
	jmp	.L720
	.p2align 4,,10
	.p2align 3
.L718:
	addl	$1, %ecx
	cmpl	%ecx, %edx
	je	.L717
.L720:
	cmpl	%ecx, %esi
	jbe	.L718
	movl	%ecx, %eax
	shrl	$5, %eax
	movl	(%rdi,%rax,4), %eax
	shrl	%cl, %eax
	andl	$1, %eax
	je	.L718
	testl	%r10d, %r10d
	movl	$3, %edx
	cmovne	%edx, %eax
.L731:
	cmpl	$31, %r8d
	jbe	.L725
	movl	%r8d, %r11d
	shrl	$5, %r11d
	cmpl	%r11d, %r9d
	jbe	.L727
	leal	-1(%r9), %ecx
	movq	%rdi, %rdx
	movl	%r11d, %esi
	subl	%r11d, %ecx
	leaq	4(%rdi,%rcx,4), %r10
	.p2align 4,,10
	.p2align 3
.L726:
	movl	(%rdx,%rsi,4), %ecx
	addq	$4, %rdx
	movl	%ecx, -4(%rdx)
	cmpq	%r10, %rdx
	jne	.L726
.L727:
	movl	%r9d, %edx
	subl	%r11d, %edx
	movl	%edx, 288(%rdi)
	cmpl	%edx, %r9d
	jbe	.L725
	movl	%edx, %ecx
	leal	-1(%r11), %esi
	leaq	(%rdi,%rcx,4), %rdx
	addq	%rsi, %rcx
	leaq	4(%rdi,%rcx,4), %rcx
	.p2align 4,,10
	.p2align 3
.L728:
	movl	$0, (%rdx)
	addq	$4, %rdx
	cmpq	%rcx, %rdx
	jne	.L728
.L725:
	andl	$31, %r8d
	jne	.L722
	ret
	.p2align 4,,10
	.p2align 3
.L755:
	movl	%edx, %eax
	movl	%edx, %ecx
	shrl	$5, %eax
	movl	(%rdi,%rax,4), %r10d
	shrl	%cl, %r10d
	andl	$1, %r10d
	jmp	.L716
	.p2align 4,,10
	.p2align 3
.L754:
	xorl	%eax, %eax
	testl	%esi, %esi
	je	.L711
	xorl	%r9d, %r9d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L713:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%rdi,%rdx,4), %edx
	shrl	%cl, %edx
	andl	$1, %edx
	cmovne	%edx, %eax
	cmovne	%ecx, %r9d
	addl	$1, %ecx
	cmpl	%ecx, %esi
	jne	.L713
	testl	%eax, %eax
	je	.L711
	xorl	%r10d, %r10d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L714:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%rdi,%rdx,4), %edx
	shrl	%cl, %edx
	addl	$1, %ecx
	andl	$1, %edx
	addl	%edx, %r10d
	cmpl	%ecx, %esi
	jne	.L714
	subl	$1, %r8d
	cmpl	%r9d, %r8d
	ja	.L711
	sete	%al
	xorl	%edx, %edx
	cmpl	$1, %r10d
	sete	%dl
	andl	%eax, %edx
	movl	$3, %eax
	subl	%edx, %eax
.L711:
	movl	$1, 288(%rdi)
	movl	$0, (%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.L717:
	leal	(%r10,%r10), %eax
	jmp	.L731
	.p2align 4,,10
	.p2align 3
.L722:
	movl	288(%rdi), %ecx
	pushq	%rbx
	leal	-1(%rcx), %ebx
	cmpl	$1, %ecx
	jbe	.L729
	movl	$32, %r10d
	subl	$2, %ecx
	movq	%rdi, %rdx
	subl	%r8d, %r10d
	leaq	4(%rdi,%rcx,4), %r11
	.p2align 4,,10
	.p2align 3
.L730:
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
	jne	.L730
	movl	%ebx, %esi
	movl	%r8d, %ecx
	movl	(%rdi,%rsi,4), %edx
	shrl	%cl, %edx
	movl	%edx, (%rdi,%rsi,4)
	testl	%edx, %edx
	je	.L756
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L756:
	movl	%ebx, 288(%rdi)
	popq	%rbx
	ret
.L729:
	movl	%r8d, %ecx
	shrl	%cl, (%rdi,%rbx,4)
	popq	%rbx
	ret
	.size	bn_shr_round, .-bn_shr_round
	.p2align 4
	.type	fdec, @function
fdec:
	subq	$56, %rsp
	xorl	%r8d, %r8d
	movabsq	$-3689348814741910323, %r9
	.p2align 4,,10
	.p2align 3
.L758:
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
	jbe	.L768
	cmpl	$19, %r8d
	jbe	.L758
.L768:
	leaq	33025(%rdi), %r10
	leaq	33184(%rdi), %rsi
	.p2align 4,,10
	.p2align 3
.L766:
	movb	%cl, 14(%rsp)
	leal	-1(%r8), %r9d
	movq	%r10, %rax
	movb	$0, 15(%rsp)
	jmp	.L760
	.p2align 4,,10
	.p2align 3
.L762:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.L761
.L760:
	cmpb	$0, (%rax)
	jne	.L762
	leaq	14(%rsp), %rdx
	cmpq	%rsi, %rax
	jb	.L763
	jmp	.L761
	.p2align 4,,10
	.p2align 3
.L764:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %rdi
	cmpq	%rsi, %rax
	jnb	.L761
	movzbl	1(%rdx), %ecx
	movq	%rdi, %rdx
.L763:
	testb	%cl, %cl
	jne	.L764
.L761:
	movb	$0, (%rax)
	testl	%r9d, %r9d
	je	.L757
	leal	-2(%r8), %eax
	movl	%r9d, %r8d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.L766
.L757:
	addq	$56, %rsp
	ret
	.size	fdec, .-fdec
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC1:
	.string	" (errno "
	.text
	.p2align 4
	.type	ferr, @function
ferr:
	leaq	33025(%rdi), %r11
	pushq	%rbx
	leaq	33184(%rdi), %rbx
	movq	%r11, %rax
	jmp	.L776
	.p2align 4,,10
	.p2align 3
.L778:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rsi
	cmpq	%rbx, %rax
	jnb	.L777
.L776:
	movzbl	(%rsi), %ecx
	testb	%cl, %cl
	jne	.L778
.L777:
	movb	$0, (%rax)
	movq	%r11, %rax
	jmp	.L780
	.p2align 4,,10
	.p2align 3
.L782:
	addq	$1, %rax
	cmpq	%rbx, %rax
	jnb	.L781
.L780:
	cmpb	$0, (%rax)
	jne	.L782
	cmpq	%rax, %rbx
	jbe	.L781
	movl	$32, %esi
	movl	$.LC1, %ecx
	.p2align 4,,10
	.p2align 3
.L783:
	movb	%sil, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%rbx, %rax
	jnb	.L781
	movzbl	(%rcx), %esi
	testb	%sil, %sil
	jne	.L783
.L781:
	movq	%rdx, %rsi
	movb	$0, (%rax)
	negq	%rsi
	cmovs	%rdx, %rsi
	call	fdec
	jmp	.L784
	.p2align 4,,10
	.p2align 3
.L786:
	addq	$1, %r11
	cmpq	%rbx, %r11
	jnb	.L785
.L784:
	cmpb	$0, (%r11)
	jne	.L786
	cmpq	%r11, %rbx
	jbe	.L785
	movb	$41, (%r11)
	addq	$1, %r11
.L785:
	movb	$0, (%r11)
	popq	%rbx
	ret
	.size	ferr, .-ferr
	.section	.rodata.str1.1
.LC2:
	.string	"memo file path too long"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC3:
	.string	"memo table: the .dbt file next to the table cannot be opened"
	.section	.rodata.str1.1
.LC4:
	.string	"OS seek failed on the .dbt"
	.section	.rodata.str1.8
	.align 8
.LC5:
	.string	"the .dbt exceeds the 1 GiB limit"
	.align 8
.LC6:
	.string	"out of memory snapshotting the .dbt"
	.section	.rodata.str1.1
.LC7:
	.string	"OS read failed on the .dbt"
	.text
	.p2align 4
	.type	load_memo, @function
load_memo:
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
	jne	.L792
	jmp	.L827
	.p2align 4,,10
	.p2align 3
.L830:
	cmpb	$47, %al
	movzbl	1(%r8,%rdx), %eax
	leaq	1(%rdx), %rcx
	cmove	%r9, %rdi
	testb	%al, %al
	je	.L828
.L796:
	cmpq	$4091, %rcx
	je	.L829
	movq	%rcx, %rdx
.L792:
	movb	%al, (%rsi,%rdx)
	cmpb	$46, %al
	jne	.L830
	movzbl	1(%r8,%rdx), %eax
	movq	%rdx, %rdi
	leaq	1(%rdx), %rcx
	testb	%al, %al
	jne	.L796
.L828:
	cmpq	$-1, %rdi
	je	.L831
	leaq	1(%rdi), %r9
	leaq	2(%rdi), %r8
	leaq	3(%rdi), %rax
	leaq	4(%rdi), %rdx
.L793:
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
.L798:
	movq	%r8, %rax
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r12
	cmpq	$-4, %rax
	je	.L798
	testq	%rax, %rax
	js	.L832
	movl	$8, %r8d
	xorl	%r14d, %r14d
	movl	$2, %edx
	movq	%r12, %rdi
	movq	%r8, %rax
	movq	%r14, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r13
	testq	%rax, %rax
	js	.L801
	movq	%r8, %rax
	movq	%r14, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L801
	testq	%r13, %r13
	je	.L833
	cmpq	$1073741824, %r13
	jg	.L834
	movq	%r13, 32984(%rbp)
	xorl	%r9d, %r9d
	movq	%r14, %rdi
	movq	%r13, %rsi
	movl	$34, %r10d
	movl	$9, %eax
	movl	$3, %edx
	movq	$-1, %r8
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4095, %rax
	jnb	.L835
	movq	%rax, 32976(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.L805
	movq	32984(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%r13d, %r13d
	testq	%rdx, %rdx
	jne	.L806
	jmp	.L807
	.p2align 4,,10
	.p2align 3
.L837:
	movq	32976(%rbp), %rsi
.L806:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%r13, %rax
	movq	%r12, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L808
	testq	%rax, %rax
	jle	.L836
	addq	%rax, %r8
.L808:
	movq	32984(%rbp), %rdx
	cmpq	%rdx, %r8
	jb	.L837
.L807:
	testl	%ebx, %ebx
	jne	.L838
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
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
.L833:
	movl	$3, %eax
	movq	%r13, %rsi
	movq	%r13, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	xorl	%eax, %eax
.L791:
	addq	$4096, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L831:
	leaq	2(%rdx), %r9
	leaq	3(%rdx), %r8
	movq	%rcx, %rdi
	leaq	4(%rdx), %rax
	addq	$5, %rdx
	jmp	.L793
	.p2align 4,,10
	.p2align 3
.L835:
	movq	$0, 32976(%rbp)
.L805:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	$0, 32984(%rbp)
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$.LC6, %esi
	movq	%rbp, %rdi
	call	fset
	movl	$8, %eax
	jmp	.L791
	.p2align 4,,10
	.p2align 3
.L801:
	movq	%r13, %rdx
	movq	%rbp, %rdi
	movl	$.LC4, %esi
	call	ferr
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	addq	$4096, %rsp
	movl	$7, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.L829:
	movq	%rbp, %rdi
	movl	$.LC2, %esi
	call	fset
	addq	$4096, %rsp
	movl	$4, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.L836:
	movq	%rax, %rdx
	movq	%rbp, %rdi
	movl	$.LC7, %esi
	call	ferr
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%r13, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	addq	$4096, %rsp
	movl	$7, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.L832:
	movq	%rax, %rdx
	movl	$.LC3, %esi
	movq	%rbp, %rdi
	call	ferr
	movl	$7, %eax
	jmp	.L791
.L838:
	movq	%r12, 33016(%rbp)
	xorl	%eax, %eax
	movb	$1, 33024(%rbp)
	jmp	.L791
.L827:
	movl	$4, %edx
	movl	$3, %eax
	movl	$2, %r8d
	xorl	%edi, %edi
	movl	$1, %r9d
	jmp	.L793
.L834:
	movl	$3, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$.LC5, %esi
	movq	%rbp, %rdi
	call	fset
	movl	$4, %eax
	jmp	.L791
	.size	load_memo, .-load_memo
	.p2align 4
	.type	hrdbf_fmt_harbour.part.0, @function
hrdbf_fmt_harbour.part.0:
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
	je	.L847
	movabsq	$4503599627370495, %rax
	andq	40(%rsp), %rax
	movq	%rdi, %rbx
	movq	%rax, 8(%rsp)
	testq	%r9, %r9
	je	.L1081
	btsq	$52, 8(%rsp)
	movq	8(%rsp), %rax
	movl	$2, %edi
	leal	-1075(%r9), %r15d
	subl	$735, %r9d
	movl	%eax, %ecx
	movl	%r9d, %r10d
	shrq	$32, %rax
.L845:
	movl	%ecx, 48(%rsp)
	movl	$340, %esi
	xorl	%r8d, %r8d
	movl	%eax, 52(%rsp)
	movl	%edi, 336(%rsp)
	.p2align 4,,10
	.p2align 3
.L850:
	leal	-1(%rdi), %eax
	leaq	48(%rsp), %rdx
	leaq	52(%rsp,%rax,4), %r11
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L851:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%r11, %rdx
	jne	.L851
	testq	%rax, %rax
	je	.L852
	movl	%edi, %edx
	movl	$1, %r8d
	addl	$1, %edi
	movl	%eax, 48(%rsp,%rdx,4)
.L852:
	subl	$1, %esi
	jne	.L850
	testb	%r8b, %r8b
	je	.L854
	movl	%edi, 336(%rsp)
.L854:
	movl	%r10d, %esi
	testl	%r9d, %r9d
	js	.L855
	leaq	48(%rsp), %rdi
	call	bn_shl
	movl	336(%rsp), %eax
.L856:
	xorl	%ebp, %ebp
	jmp	.L860
	.p2align 4,,10
	.p2align 3
.L861:
	cmpq	$80, %rbp
	je	.L1082
	leaq	48(%rsp), %rdi
	call	bn_divmod_1e9
	movl	%eax, 1264(%rsp,%rbp,4)
	movl	336(%rsp), %eax
	addq	$1, %rbp
.L860:
	movl	%ebp, %r8d
	cmpl	$1, %eax
	jne	.L861
	movl	48(%rsp), %r9d
	testl	%r9d, %r9d
	jne	.L861
	testl	%ebp, %ebp
	jne	.L1083
	movl	16(%rsp), %eax
	testl	%eax, %eax
	je	.L846
	addl	$2, %eax
	cmpl	%eax, 36(%rsp)
	jnb	.L1084
.L847:
	xorl	%eax, %eax
.L839:
	addq	$2312, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L1081:
	testq	%rax, %rax
	jne	.L1085
	movl	16(%rsp), %eax
	testl	%eax, %eax
	je	.L846
	addl	$2, %eax
	cmpl	%eax, 36(%rsp)
	jb	.L847
	movl	$11824, %ecx
	leaq	2(%rdi), %rdx
	movw	%cx, (%rdi)
	movl	16(%rsp), %edi
	leal	-1(%rdi), %ecx
	leaq	3(%rbx,%rcx), %rcx
.L849:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.L849
	jmp	.L839
.L846:
	movl	36(%rsp), %r10d
	testl	%r10d, %r10d
	je	.L847
	movb	$48, (%rbx)
	movl	$1, %eax
	jmp	.L839
.L1085:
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
	jmp	.L845
.L855:
	negl	%esi
	leaq	48(%rsp), %rdi
	call	bn_shr_round
	movl	%eax, %r8d
	movl	336(%rsp), %eax
	cmpl	$1, %r8d
	jbe	.L856
	testl	%eax, %eax
	je	.L955
	leal	-1(%rax), %edx
	movq	%rdi, %rsi
	leaq	52(%rsp,%rdx,4), %rdi
	movl	$1, %edx
.L859:
	movl	(%rsi), %ecx
	addq	$4, %rsi
	addq	%rcx, %rdx
	movl	%edx, -4(%rsi)
	shrq	$32, %rdx
	cmpq	%rdi, %rsi
	jne	.L859
	testq	%rdx, %rdx
	je	.L856
	leal	1(%rax), %edx
.L858:
	movl	$1, 48(%rsp,%rax,4)
	movl	%edx, %eax
	movl	%edx, 336(%rsp)
	jmp	.L856
.L1082:
	movl	$79, %r8d
.L864:
	movl	%r8d, %eax
	movl	$1, %ecx
	movl	$3435973837, %r9d
	movl	1264(%rsp,%rax,4), %esi
.L868:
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
	ja	.L868
	leaq	1584(%rsp), %r13
	leal	-1(%r12), %ecx
	leaq	1585(%rsp), %rax
	movq	%rcx, %r11
	leal	-1(%r12,%r13), %esi
	addq	%rax, %rcx
	movq	%r13, %rax
	jmp	.L870
.L1086:
	movl	%esi, %edx
	subl	%eax, %edx
	movzbl	960(%rsp,%rdx), %edx
.L870:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L1086
	testl	%r8d, %r8d
	je	.L871
	leaq	1264(%rsp), %r14
	leal	-1(%r8), %eax
	movl	$3435973837, %r10d
	leaq	(%r14,%rax,4), %rbp
.L873:
	movl	%r11d, %edi
	movl	0(%rbp), %edx
	addl	$9, %r11d
	movl	%r11d, %ecx
	.p2align 4,,10
	.p2align 3
.L872:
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
	jne	.L872
	leaq	-4(%rbp), %rax
	cmpq	%r14, %rbp
	je	.L1087
	movq	%rax, %rbp
	jmp	.L873
.L1087:
	leal	(%r8,%r8,8), %eax
	addl	%eax, %r12d
.L871:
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
.L875:
	leal	-1(%r8), %eax
	leaq	352(%rsp), %rcx
	leaq	356(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L876:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.L876
	testq	%rax, %rax
	je	.L877
	movl	%r8d, %edx
	movl	$1, %r9d
	addl	$1, %r8d
	movl	%eax, 352(%rsp,%rdx,4)
.L877:
	subl	$1, %edi
	jne	.L875
	testb	%r9b, %r9b
	je	.L879
	movl	%r8d, 640(%rsp)
.L879:
	leal	339(%r15), %ebp
	leaq	352(%rsp), %rdi
	movl	%ebp, %esi
	call	bn_shl
	cmpl	$-1074, %r15d
	movabsq	$4503599627370496, %rax
	setne	%r9b
	cmpq	%rax, 8(%rsp)
	sete	%al
	andb	%al, %r9b
	je	.L880
	movl	$340, %r10d
	xorl	%ebp, %ebp
	movl	$2, %r11d
	movabsq	$18014398509481983, %rax
	movq	%rax, 656(%rsp)
	leaq	656(%rsp), %rdi
	leaq	660(%rsp), %r8
	movl	$2, 944(%rsp)
	.p2align 4,,10
	.p2align 3
.L881:
	leal	-1(%r11), %eax
	movq	%rdi, %rcx
	leaq	(%r8,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L882:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rsi, %rcx
	jne	.L882
	testq	%rax, %rax
	je	.L883
	movl	%r11d, %edx
	movl	%r9d, %ebp
	addl	$1, %r11d
	movl	%eax, 656(%rsp,%rdx,4)
.L883:
	subl	$1, %r10d
	jne	.L881
	testb	%bpl, %bpl
	je	.L885
	movl	%r11d, 944(%rsp)
.L885:
	leal	338(%r15), %esi
	call	bn_shl
.L886:
	leaq	960(%rsp), %r8
	cmpl	$1, %r12d
	je	.L923
	leal	1(%r12), %eax
	leaq	960(%rsp), %r8
	movq	%rbx, 24(%rsp)
	movl	$2, %r14d
	movl	%eax, 32(%rsp)
	leaq	1585(%rsp), %rbp
	movl	$1, %r15d
	movq	%r8, %rbx
.L919:
	movl	%r15d, 4(%rsp)
	movq	%r13, %rdx
	xorl	%esi, %esi
	.p2align 4,,10
	.p2align 3
.L893:
	movzbl	(%rdx), %eax
	leaq	(%rsi,%rsi,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rsi
	cmpq	%rdx, %rbp
	jne	.L893
	cmpb	$53, 0(%rbp)
	ja	.L894
	je	.L1088
.L895:
	movl	32(%rsp), %r10d
	movq	%r10, %rcx
	subq	%r14, %rcx
	cmpq	$9, %rsi
	ja	.L1089
.L897:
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
	je	.L901
	.p2align 4,,10
	.p2align 3
.L900:
	leal	-1(%rdi), %eax
	movq	%rbx, %rcx
	leaq	964(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L902:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.L902
	testq	%rax, %rax
	je	.L903
	movl	%edi, %edx
	movl	$1, %r11d
	addl	$1, %edi
	movl	%eax, 960(%rsp,%rdx,4)
.L903:
	addl	$1, %r9d
	cmpl	%r10d, %r9d
	jne	.L900
	testb	%r11b, %r11b
	je	.L901
	movl	%edi, 1248(%rsp)
.L901:
	movl	%r10d, %esi
	movq	%rbx, %rdi
	call	bn_shl
	movl	1248(%rsp), %esi
	cmpl	944(%rsp), %esi
	je	.L906
	jnb	.L907
	cmpl	640(%rsp), %esi
	jne	.L908
	movl	$-1, %ecx
	leal	-1(%rsi), %eax
	jmp	.L915
	.p2align 4,,10
	.p2align 3
.L918:
	movl	%eax, %edx
	subl	$1, %eax
	movl	352(%rsp,%rdx,4), %edi
	cmpl	%edi, 960(%rsp,%rdx,4)
	jne	.L1090
.L915:
	cmpl	$-1, %eax
	jne	.L918
.L914:
	testb	$1, 8(%rsp)
	je	.L1070
.L908:
	movl	%r14d, %eax
	addq	$1, %r15
	addq	$1, %r14
	addq	$1, %rbp
	cmpl	$17, %eax
	ja	.L1071
	cmpl	%r12d, %eax
	jb	.L919
.L1071:
	movq	%rbx, %r8
	movq	24(%rsp), %rbx
.L923:
	movl	$17, %eax
	cmpl	%eax, %r12d
	cmovbe	%r12d, %eax
	movl	%eax, 4(%rsp)
.L921:
	movl	4(%rsp), %edi
	xorl	%edx, %edx
	xorl	%esi, %esi
.L924:
	movzbl	0(%r13,%rdx), %eax
	leaq	(%rsi,%rsi,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rsi
	cmpl	%edx, %edi
	ja	.L924
	movl	4(%rsp), %eax
	cmpl	%r12d, %eax
	jnb	.L925
	cmpb	$53, 1584(%rsp,%rax)
	ja	.L926
	jne	.L925
	testb	$1, %sil
	jne	.L926
	movl	4(%rsp), %eax
	addl	$1, %eax
	cmpl	%r12d, %eax
	jb	.L927
	jmp	.L925
	.p2align 4,,10
	.p2align 3
.L1091:
	addq	$1, %rax
	cmpl	%eax, %r12d
	jbe	.L925
.L927:
	cmpb	$48, 0(%r13,%rax)
	je	.L1091
.L926:
	addq	$1, %rsi
.L925:
	movabsq	$-3689348814741910323, %r9
	xorl	%ecx, %ecx
.L928:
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
	ja	.L928
	cmpl	4(%rsp), %ecx
	jbe	.L929
	leal	-340(%r12), %eax
	xorl	%ecx, %ecx
	movl	%eax, 20(%rsp)
	testl	%edi, %edi
	je	.L933
	leal	-1(%rdi), %eax
	movl	%edi, %ecx
	movq	%rax, %rdx
	movzbl	960(%rsp,%rax), %eax
	movl	%edx, %edi
.L929:
	xorl	%edx, %edx
	jmp	.L931
.L1092:
	movl	%edi, %eax
	subl	%edx, %eax
	movzbl	960(%rsp,%rax), %eax
.L931:
	movb	%al, 0(%r13,%rdx)
	addq	$1, %rdx
	cmpl	%ecx, %edx
	jb	.L1092
	cmpl	$1, %ecx
	jbe	.L932
.L1093:
	leal	-1(%rcx), %edx
	cmpb	$48, 1584(%rsp,%rdx)
	movq	%rdx, %rax
	jne	.L932
	movl	%eax, %ecx
.L933:
	cmpl	$1, %ecx
	ja	.L1093
.L932:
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
	jle	.L1094
	movl	%ecx, %esi
	cmpq	%rsi, %rax
	jge	.L938
	cmpb	$52, 1584(%rsp,%rax)
	movl	%eax, %ecx
	jbe	.L944
	leal	-1(%rax), %esi
	movq	%rsi, %rax
	addq	%r13, %rsi
	subl	%esi, %eax
	jmp	.L941
.L940:
	movb	$48, (%rsi)
	leaq	-1(%rsi), %r10
	cmpq	%rsi, %r13
	je	.L1095
	movq	%r10, %rsi
.L941:
	movzbl	(%rsi), %r10d
	leal	(%rax,%rsi), %r11d
	cmpb	$57, %r10b
	je	.L940
	movl	%r11d, %eax
	addl	$1, %r10d
	movb	%r10b, 1584(%rsp,%rax)
	jmp	.L944
	.p2align 4,,10
	.p2align 3
.L906:
	leal	-1(%rsi), %eax
	movl	%eax, %edx
	jmp	.L911
	.p2align 4,,10
	.p2align 3
.L913:
	movl	%edx, %ecx
	subl	$1, %edx
	movl	656(%rsp,%rcx,4), %edi
	cmpl	%edi, 960(%rsp,%rcx,4)
	jne	.L1096
.L911:
	cmpl	$-1, %edx
	jne	.L913
	xorl	%ecx, %ecx
	cmpl	%esi, 640(%rsp)
	je	.L915
	jmp	.L914
.L1088:
	testb	$1, %sil
	jne	.L894
	cmpl	%r14d, %r12d
	jbe	.L895
	movq	%r14, %rax
	jmp	.L896
.L1097:
	addq	$1, %rax
	cmpl	%eax, %r12d
	jbe	.L895
.L896:
	cmpb	$48, 0(%r13,%rax)
	je	.L1097
.L894:
	addq	$1, %rsi
	jmp	.L895
.L1089:
	movq	%rsi, %rdx
	movl	$1, %r9d
	.p2align 4,,10
	.p2align 3
.L898:
	movabsq	$-3689348814741910323, %rax
	movq	%rdx, %rdi
	addl	$1, %r9d
	mulq	%rdx
	shrq	$3, %rdx
	cmpq	$99, %rdi
	ja	.L898
	cmpl	%r9d, 4(%rsp)
	jnb	.L897
	movabsq	$-3689348814741910323, %rax
	movq	%r10, %rcx
	mulq	%rsi
	subq	%r15, %rcx
	movq	%rdx, %rsi
	shrq	$3, %rsi
	jmp	.L897
.L1096:
	jnb	.L912
	movl	$-1, %ecx
	cmpl	640(%rsp), %esi
	je	.L915
	jmp	.L908
.L1090:
	jnb	.L917
	cmpl	$1, %ecx
	je	.L1070
.L917:
	testl	%ecx, %ecx
	jne	.L908
	jmp	.L914
.L907:
	cmpl	640(%rsp), %esi
	jne	.L1079
	movl	$1, %ecx
	leal	-1(%rsi), %eax
	jmp	.L915
.L1079:
	jnb	.L908
.L1070:
	movq	%rbx, %r8
	movq	24(%rsp), %rbx
	jmp	.L921
.L912:
	cmpl	640(%rsp), %esi
	jne	.L1079
	movl	$1, %ecx
	jmp	.L915
.L1098:
	leal	-1(%rcx), %esi
	cmpb	$48, 1584(%rsp,%rsi)
	movq	%rsi, %rax
	jne	.L1078
	movl	%eax, %ecx
.L944:
	cmpl	$1, %ecx
	jne	.L1098
.L943:
	xorl	%eax, %eax
	movl	$0, %esi
	cmpb	$48, 1584(%rsp)
	movl	$1, %ecx
	cmovne	%r8, %rax
	cmove	%esi, %edx
	jmp	.L936
	.p2align 4,,10
	.p2align 3
.L880:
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
.L888:
	leal	-1(%r11), %eax
	movq	%rdi, %rcx
	leaq	(%r8,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L889:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.L889
	testq	%rax, %rax
	je	.L890
	movl	%r11d, %edx
	movl	$1, %r9d
	addl	$1, %r11d
	movl	%eax, 656(%rsp,%rdx,4)
.L890:
	subl	$1, %r10d
	jne	.L888
	testb	%r9b, %r9b
	je	.L892
	movl	%r11d, 944(%rsp)
.L892:
	movl	%ebp, %esi
	call	bn_shl
	jmp	.L886
.L938:
	cmpl	$1, %ecx
	je	.L943
.L1078:
	movq	%r8, %rax
.L936:
	movl	20(%rsp), %r14d
	movl	$1, %r8d
	leal	1(%r14), %esi
	testl	%r14d, %r14d
	movslq	%esi, %rsi
	cmovs	%r8, %rsi
.L945:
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
	jg	.L847
	testl	%edx, %edx
	jne	.L1099
	movq	%rbx, %rsi
	movl	$1, %eax
.L947:
	movl	20(%rsp), %edi
	testl	%edi, %edi
	js	.L948
	leal	1(%rdi), %eax
	xorl	%esi, %esi
	movslq	%eax, %r9
.L950:
	leal	(%rdx,%rsi), %edi
	movl	$48, %r8d
	cmpl	%ecx, %esi
	jnb	.L949
	movzbl	0(%r13,%rsi), %r8d
.L949:
	addq	$1, %rsi
	movb	%r8b, (%rbx,%rdi)
	cmpq	%rsi, %r9
	jne	.L950
	addl	%edx, %eax
.L951:
	movl	16(%rsp), %r10d
	testl	%r10d, %r10d
	je	.L839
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
	jmp	.L953
.L973:
	movl	%eax, %edx
.L953:
	movl	$48, %r8d
	testq	%rsi, %rsi
	js	.L952
	leal	(%r9,%rdx), %eax
	cmpl	%ecx, %eax
	jnb	.L952
	movzbl	0(%r13,%rsi), %r8d
.L952:
	leal	1(%rdx), %eax
	movb	%r8b, (%rbx,%rdx)
	addq	$1, %rsi
	cmpl	%r10d, %eax
	jne	.L973
	movl	16(%rsp), %eax
	addl	%edi, %eax
	jmp	.L839
.L1094:
	jne	.L935
	cmpb	$52, 1584(%rsp)
	jbe	.L935
	negl	%esi
	movb	$49, 1584(%rsp)
	movq	%r8, %rax
	movl	$1, %ecx
	movl	%esi, 20(%rsp)
	jmp	.L936
.L935:
	xorl	%edx, %edx
	xorl	%eax, %eax
	movl	$1, %esi
	movl	$1, %ecx
	movb	$48, 1584(%rsp)
	movl	$0, 20(%rsp)
	jmp	.L945
.L1099:
	movb	$45, (%rbx)
	leaq	1(%rbx), %rsi
	movl	$2, %eax
	jmp	.L947
.L1083:
	subl	$1, %r8d
	jmp	.L864
.L1084:
	movl	16(%rsp), %edi
	movl	$11824, %edx
	movw	%dx, (%rbx)
	leaq	2(%rbx), %rdx
	leal	-1(%rdi), %ecx
	leaq	3(%rbx,%rcx), %rcx
.L867:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.L867
	jmp	.L839
.L948:
	movb	$48, (%rsi)
	jmp	.L951
.L955:
	movl	$1, %edx
	jmp	.L858
.L1095:
	movb	$49, 1584(%rsp)
	movl	%r9d, 20(%rsp)
	jmp	.L944
	.size	hrdbf_fmt_harbour.part.0, .-hrdbf_fmt_harbour.part.0
	.p2align 4
	.type	ddec, @function
ddec:
	subq	$56, %rsp
	xorl	%r8d, %r8d
	movabsq	$-3689348814741910323, %r9
	.p2align 4,,10
	.p2align 3
.L1101:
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
	jbe	.L1111
	cmpl	$19, %r8d
	jbe	.L1101
.L1111:
	leaq	32800(%rdi), %r10
	leaq	32959(%rdi), %rsi
	.p2align 4,,10
	.p2align 3
.L1109:
	movb	%cl, 14(%rsp)
	leal	-1(%r8), %r9d
	movq	%r10, %rax
	movb	$0, 15(%rsp)
	jmp	.L1103
	.p2align 4,,10
	.p2align 3
.L1105:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.L1104
.L1103:
	cmpb	$0, (%rax)
	jne	.L1105
	leaq	14(%rsp), %rdx
	cmpq	%rsi, %rax
	jb	.L1106
	jmp	.L1104
	.p2align 4,,10
	.p2align 3
.L1107:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %rdi
	cmpq	%rsi, %rax
	jnb	.L1104
	movzbl	1(%rdx), %ecx
	movq	%rdi, %rdx
.L1106:
	testb	%cl, %cl
	jne	.L1107
.L1104:
	movb	$0, (%rax)
	testl	%r9d, %r9d
	je	.L1100
	leal	-2(%r8), %eax
	movl	%r9d, %r8d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.L1109
.L1100:
	addq	$56, %rsp
	ret
	.size	ddec, .-ddec
	.p2align 4
	.type	dname, @function
dname:
	xorl	%r8d, %r8d
	movl	$63, %r9d
	leaq	32959(%rdi), %rdx
	.p2align 4,,10
	.p2align 3
.L1119:
	movl	%r8d, %eax
	movzbl	(%rsi,%rax), %ecx
	testb	%cl, %cl
	je	.L1118
	leal	-32(%rcx), %eax
	cmpb	$95, %al
	leaq	32800(%rdi), %rax
	cmovnb	%r9d, %ecx
	jmp	.L1121
	.p2align 4,,10
	.p2align 3
.L1123:
	addq	$1, %rax
	cmpq	%rax, %rdx
	jbe	.L1122
.L1121:
	cmpb	$0, (%rax)
	jne	.L1123
	cmpq	%rdx, %rax
	jnb	.L1122
	movb	%cl, (%rax)
	addq	$1, %rax
.L1122:
	addl	$1, %r8d
	movb	$0, (%rax)
	cmpl	$11, %r8d
	jne	.L1119
.L1118:
	ret
	.size	dname, .-dname
	.section	.rodata.str1.1
.LC8:
	.string	"0123456789ABCDEF"
	.text
	.p2align 4
	.type	dhex, @function
dhex:
	movl	%esi, %eax
	subq	$16, %rsp
	shrl	$4, %eax
	movb	$0, 15(%rsp)
	movzbl	.LC8(%rax), %ecx
	leaq	32800(%rdi), %rax
	addq	$32959, %rdi
	movq	%rax, %rdx
	movb	%cl, 14(%rsp)
	jmp	.L1128
	.p2align 4,,10
	.p2align 3
.L1130:
	addq	$1, %rdx
	cmpq	%rdi, %rdx
	jnb	.L1129
.L1128:
	cmpb	$0, (%rdx)
	jne	.L1130
	leaq	14(%rsp), %r8
	cmpq	%rdi, %rdx
	jb	.L1131
	jmp	.L1129
	.p2align 4,,10
	.p2align 3
.L1133:
	movb	%cl, (%rdx)
	addq	$1, %rdx
	leaq	1(%r8), %r9
	cmpq	%rdi, %rdx
	jnb	.L1129
	movzbl	1(%r8), %ecx
	movq	%r9, %r8
.L1131:
	testb	%cl, %cl
	jne	.L1133
.L1129:
	andl	$15, %esi
	movb	$0, (%rdx)
	movzbl	.LC8(%rsi), %edx
	movb	%dl, 14(%rsp)
	jmp	.L1135
	.p2align 4,,10
	.p2align 3
.L1137:
	addq	$1, %rax
	cmpq	%rdi, %rax
	jnb	.L1136
.L1135:
	cmpb	$0, (%rax)
	jne	.L1137
	leaq	14(%rsp), %rdx
	cmpq	%rdi, %rax
	jb	.L1138
	jmp	.L1136
	.p2align 4,,10
	.p2align 3
.L1139:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rdi, %rax
	jnb	.L1136
.L1138:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.L1139
.L1136:
	movb	$0, (%rax)
	addq	$16, %rsp
	ret
	.size	dhex, .-dhex
	.p2align 4
	.globl	hrdbf_close
	.type	hrdbf_close, @function
hrdbf_close:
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
	endbr64
	cmpb	$0, 40(%rdi)
	movl	$6, %eax
	je	.L1148
	movl	16(%rdi), %eax
	movq	$1, 24(%rdi)
	testl	%eax, %eax
	sete	%al
	movb	%al, 39(%rdi)
	movb	%al, 38(%rdi)
	xorl	%eax, %eax
.L1148:
	ret
	.size	hrdbf_top, .-hrdbf_top
	.p2align 4
	.globl	hrdbf_skip
	.type	hrdbf_skip, @function
hrdbf_skip:
	endbr64
	cmpb	$0, 40(%rdi)
	movq	%rdi, %rax
	movl	$6, %r8d
	je	.L1151
	xorl	%r8d, %r8d
	testq	%rsi, %rsi
	je	.L1151
	movb	$0, 38(%rdi)
	movq	24(%rdi), %rdx
	jle	.L1153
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
.L1155:
	movl	$1, %edx
	testl	%edi, %edi
	jne	.L1165
	movb	%dl, 39(%rax)
	xorl	%r8d, %r8d
.L1151:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1153:
	movq	%rsi, %rcx
	negq	%rcx
	cmpq	%rcx, %rdx
	ja	.L1156
	xorl	%edx, %edx
	movq	$1, 24(%rdi)
	xorl	%r8d, %r8d
	movb	$1, 38(%rdi)
	movb	%dl, 39(%rax)
	jmp	.L1151
	.p2align 4,,10
	.p2align 3
.L1165:
	cmpq	%rdi, 24(%rax)
	seta	%dl
	xorl	%r8d, %r8d
	movb	%dl, 39(%rax)
	jmp	.L1151
	.p2align 4,,10
	.p2align 3
.L1156:
	addq	%rsi, %rdx
	movq	%rdx, 24(%rdi)
	movl	16(%rdi), %edi
	jmp	.L1155
	.size	hrdbf_skip, .-hrdbf_skip
	.p2align 4
	.globl	hrdbf_get
	.type	hrdbf_get, @function
hrdbf_get:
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
	je	.L1291
	testl	%esi, %esi
	je	.L1292
	movq	%rdx, %rcx
	movzwl	36(%rdi), %edx
	movq	%rdi, %rax
	cmpl	%esi, %edx
	jb	.L1292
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
	ja	.L1292
	movzwl	34(%rax), %r10d
	subq	$1, %rdx
	movzwl	78(%rsi), %esi
	imulq	%r10, %rdx
	movzwl	32(%rax), %r10d
	addq	%r10, %rsi
	addq	%rsi, %rdx
	addq	(%rax), %rdx
	cmpb	$67, %dil
	je	.L1294
	movl	%edi, %esi
	andl	$-9, %esi
	cmpb	$70, %sil
	je	.L1295
	movzbl	(%rdx), %esi
	cmpb	$77, %dil
	je	.L1296
	cmpb	$68, %dil
	je	.L1297
	cmpb	$4, %r9b
	jne	.L1199
	cmpb	$73, %dil
	je	.L1298
.L1201:
	cmpb	$66, %dil
	je	.L1299
	subl	$61, %edi
	cmpb	$23, %dil
	jbe	.L1300
.L1212:
	movl	%esi, %eax
	andl	$-33, %eax
	cmpb	$84, %al
	je	.L1213
	cmpb	$89, %al
	je	.L1213
	movl	%esi, %eax
	andl	$-9, %eax
	cmpb	$102, %al
	je	.L1292
	leal	-32(%rsi), %ecx
	movl	$5, %r8d
	cmpb	$46, %cl
	ja	.L1291
	movabsq	$-70645769568258, %rax
	sarq	%cl, %rax
	testb	$1, %al
	jne	.L1291
	.p2align 4,,10
	.p2align 3
.L1292:
	xorl	%r8d, %r8d
.L1291:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1199:
	cmpb	$73, %dil
	jne	.L1201
	movq	(%rdx), %rax
	testb	%r8b, %r8b
	movl	$20, %edx
	movq	%rax, 16(%rcx)
	leal	21(%r8), %eax
	cmove	%edx, %eax
	xorl	%r8d, %r8d
	movb	%al, 1(%rcx)
	jmp	.L1291
	.p2align 4,,10
	.p2align 3
.L1294:
	movq	%rdx, 8(%rcx)
	xorl	%r8d, %r8d
	jmp	.L1291
	.p2align 4,,10
	.p2align 3
.L1300:
	movq	$-8388618, %rax
	btq	%rdi, %rax
	jc	.L1212
	movl	(%rdx), %eax
	movl	4(%rdx), %edx
	xorl	%r8d, %r8d
	salq	$32, %rax
	orq	%rdx, %rax
	movq	%rax, 48(%rcx)
	jmp	.L1291
	.p2align 4,,10
	.p2align 3
.L1295:
	movzbl	%r9b, %esi
	xorl	%eax, %eax
	testl	%esi, %esi
	je	.L1292
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	jmp	.L1171
	.p2align 4,,10
	.p2align 3
.L1173:
	leal	1(%rax), %r9d
	addq	$1, %rax
	cmpl	%eax, %esi
	jbe	.L1172
.L1171:
	movzbl	(%rdx,%rax), %edi
	movl	%eax, %r9d
	cmpb	$32, %dil
	je	.L1173
	jmp	.L1174
	.p2align 4,,10
	.p2align 3
.L1220:
	movl	%eax, %esi
.L1174:
	cmpl	%esi, %r9d
	jnb	.L1172
	leal	-1(%rsi), %r10d
	cmpb	$32, (%rdx,%r10)
	movq	%r10, %rax
	je	.L1220
	leal	-43(%rdi), %r10d
	andl	$253, %r10d
	je	.L1216
	movabsq	$9223372036854775807, %rbx
	xorl	%ebp, %ebp
.L1217:
	movl	%r9d, %esi
	subl	%r9d, %eax
	xorl	%r12d, %r12d
	xorl	%r9d, %r9d
	leaq	1(%rdx,%rsi), %r11
	leaq	(%rdx,%rsi), %rdi
	xorl	%r10d, %r10d
	xorl	%edx, %edx
	movabsq	$-3689348814741910323, %r13
	addq	%rax, %r11
	jmp	.L1179
	.p2align 4,,10
	.p2align 3
.L1302:
	testl	%r10d, %r10d
	jne	.L1246
	movl	$1, %r10d
.L1177:
	addq	$1, %rdi
	cmpq	%rdi, %r11
	je	.L1301
.L1179:
	movzbl	(%rdi), %eax
	movq	%rax, %rsi
	cmpb	$46, %al
	je	.L1302
.L1246:
	subl	$48, %eax
	cmpl	$9, %eax
	ja	.L1228
	movl	%eax, %r14d
	movq	%rbx, %rdx
	subq	%r14, %rdx
	movq	%rdx, %rax
	mulq	%r13
	shrq	$3, %rdx
	cmpq	%r9, %rdx
	jb	.L1231
	leaq	(%r9,%r9,4), %rax
	movl	$1, %edx
	leaq	-48(%rsi,%rax,2), %r9
	testl	%r10d, %r10d
	je	.L1177
	addl	$1, %r12d
	movl	%r10d, %edx
	jmp	.L1177
	.p2align 4,,10
	.p2align 3
.L1299:
	movsd	(%rdx), %xmm2
	movapd	%xmm2, %xmm0
	testl	%r8d, %r8d
	je	.L1204
	movsd	.LC0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1205:
	mulsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%r8d, %eax
	jne	.L1205
.L1204:
	comisd	.LC10(%rip), %xmm0
	movb	$20, 1(%rcx)
	ja	.L1206
	movsd	.LC11(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.L1206
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.L1303
	addsd	.LC12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rax
.L1211:
	movq	%rax, 16(%rcx)
	xorl	%r8d, %r8d
	jmp	.L1291
	.p2align 4,,10
	.p2align 3
.L1213:
	movb	$1, 56(%rcx)
	xorl	%r8d, %r8d
	jmp	.L1291
	.p2align 4,,10
	.p2align 3
.L1206:
	movb	$1, 24(%rcx)
	xorl	%r8d, %r8d
	movsd	%xmm2, 32(%rcx)
	jmp	.L1291
	.p2align 4,,10
	.p2align 3
.L1172:
	cmpl	%esi, %r9d
	je	.L1168
	movabsq	$9223372036854775807, %rbx
	movl	%r9d, %eax
	xorl	%ebp, %ebp
	movzbl	(%rdx,%rax), %edi
	leal	-43(%rdi), %eax
	testb	$-3, %al
	jne	.L1176
.L1216:
	movabsq	$-9223372036854775808, %rbx
	xorl	%ebp, %ebp
	addl	$1, %r9d
	movabsq	$9223372036854775807, %rax
	cmpb	$45, %dil
	cmovne	%rax, %rbx
	sete	%bpl
.L1176:
	cmpl	%esi, %r9d
	jnb	.L1228
	leal	-1(%rsi), %eax
	jmp	.L1217
	.p2align 4,,10
	.p2align 3
.L1168:
	xorl	%r8d, %r8d
.L1166:
	popq	%rbx
	movl	%r8d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L1296:
	xorl	%r8d, %r8d
	.p2align 4,,10
	.p2align 3
.L1186:
	movzbl	(%rdx,%r8), %esi
	movl	%r8d, %edi
	cmpb	$32, %sil
	jne	.L1304
	addq	$1, %r8
	cmpq	$10, %r8
	jne	.L1186
	jmp	.L1292
	.p2align 4,,10
	.p2align 3
.L1297:
	leaq	8(%rdx), %rsi
	movq	%rdx, %rax
	.p2align 4,,10
	.p2align 3
.L1196:
	cmpb	$32, (%rax)
	jne	.L1236
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.L1196
	jmp	.L1292
	.p2align 4,,10
	.p2align 3
.L1301:
	testl	%edx, %edx
	je	.L1228
	movzbl	%r8b, %esi
	movl	$5, %r8d
	cmpl	%r12d, %esi
	jb	.L1166
	leal	1(%r12), %eax
	jbe	.L1180
	movabsq	$922337203685477580, %rdi
	cmpq	%rdi, %r9
	jbe	.L1181
	jmp	.L1231
	.p2align 4,,10
	.p2align 3
.L1182:
	cmpq	%rdi, %r9
	ja	.L1231
.L1181:
	leaq	(%r9,%r9,4), %r9
	movl	%eax, %edx
	addl	$1, %eax
	addq	%r9, %r9
	cmpl	%edx, %esi
	jne	.L1182
	testl	%ebp, %ebp
	jne	.L1215
.L1184:
	movq	%r9, %rax
.L1185:
	movq	%rax, 16(%rcx)
	xorl	%r8d, %r8d
	jmp	.L1166
	.p2align 4,,10
	.p2align 3
.L1231:
	movl	$4, %r8d
	jmp	.L1166
	.p2align 4,,10
	.p2align 3
.L1228:
	movl	$5, %r8d
	jmp	.L1166
.L1298:
	movslq	(%rdx), %rax
	testb	%r8b, %r8b
	movl	$10, %edx
	movq	%rax, 16(%rcx)
	leal	11(%r8), %eax
	cmove	%edx, %eax
	xorl	%r8d, %r8d
	movb	%al, 1(%rcx)
	jmp	.L1291
.L1236:
	xorl	%edi, %edi
	.p2align 4,,10
	.p2align 3
.L1195:
	movzbl	(%rdx), %eax
	leal	-48(%rax), %r8d
	cmpb	$9, %r8b
	ja	.L1237
	leal	(%rdi,%rdi,4), %edi
	addq	$1, %rdx
	leal	-48(%rax,%rdi,2), %edi
	cmpq	%rsi, %rdx
	jne	.L1195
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
	ja	.L1291
	cmpl	$9999, %edi
	jbe	.L1291
	testl	%r9d, %r9d
	je	.L1291
	movzbl	days.1(%rdx), %r10d
	cmpl	$2, %eax
	je	.L1305
.L1197:
	movl	$5, %r8d
	cmpl	%r10d, %r9d
	ja	.L1291
	movl	%edi, 40(%rcx)
	xorl	%r8d, %r8d
	jmp	.L1291
.L1304:
	xorl	%r8d, %r8d
	jmp	.L1190
	.p2align 4,,10
	.p2align 3
.L1306:
	subl	$48, %esi
	leaq	(%r8,%r8,4), %r8
	addl	$1, %edi
	movslq	%esi, %rsi
	leaq	(%rsi,%r8,2), %r8
	cmpl	$10, %edi
	je	.L1189
	movl	%edi, %esi
	movzbl	(%rdx,%rsi), %esi
.L1190:
	leal	-48(%rsi), %r9d
	cmpb	$9, %r9b
	jbe	.L1306
.L1237:
	movl	$5, %r8d
	jmp	.L1291
.L1189:
	testq	%r8, %r8
	je	.L1292
	movq	56(%rax), %rdx
	movq	%rdx, %rsi
	shrq	$9, %rsi
	cmpq	%rsi, %r8
	ja	.L1292
	salq	$9, %r8
	cmpq	%r8, %rdx
	jbe	.L1292
	movq	48(%rax), %rsi
	movq	%r8, %rax
	.p2align 4,,10
	.p2align 3
.L1191:
	cmpb	$26, (%rsi,%rax)
	je	.L1192
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L1191
.L1192:
	addq	%r8, %rsi
	subq	%r8, %rax
	xorl	%r8d, %r8d
	movq	%rsi, 8(%rcx)
	movq	%rax, 64(%rcx)
	jmp	.L1291
.L1303:
	subsd	.LC12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rax
	jmp	.L1211
.L1305:
	movl	$3518437209, %eax
	imulq	%rax, %rsi
	shrq	$45, %rsi
	testb	$3, %sil
	jne	.L1197
	movl	$100, %r8d
	movl	%esi, %eax
	xorl	%edx, %edx
	divl	%r8d
	testl	%edx, %edx
	jne	.L1198
	movl	$400, %r8d
	movl	%esi, %eax
	xorl	%edx, %edx
	divl	%r8d
	testl	%edx, %edx
	jne	.L1197
.L1198:
	addl	$1, %r10d
	jmp	.L1197
.L1180:
	testl	%ebp, %ebp
	je	.L1184
	movl	$1, %edx
	movq	%r9, %rax
	salq	$63, %rdx
	cmpq	%rdx, %r9
	je	.L1185
.L1215:
	movq	%r9, %rax
	negq	%rax
	jmp	.L1185
	.size	hrdbf_get, .-hrdbf_get
	.p2align 4
	.globl	hrdbf_deleted
	.type	hrdbf_deleted, @function
hrdbf_deleted:
	endbr64
	cmpb	$0, 40(%rdi)
	movl	$6, %eax
	je	.L1307
	movq	24(%rdi), %rax
	movl	16(%rdi), %ecx
	xorl	%edx, %edx
	cmpq	%rcx, %rax
	ja	.L1309
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	(%rdi), %rax
	cmpb	$42, (%rax,%rdx)
	sete	%dl
.L1309:
	movb	%dl, (%rsi)
	xorl	%eax, %eax
.L1307:
	ret
	.size	hrdbf_deleted, .-hrdbf_deleted
	.section	.rodata.str1.8
	.align 8
.LC13:
	.string	"' numeric content overflows int64"
	.align 8
.LC14:
	.string	"' content is not valid for its type"
	.align 8
.LC15:
	.string	"file has fewer than the 33 header bytes"
	.section	.rodata.str1.1
.LC16:
	.string	"version byte 0x"
	.section	.rodata.str1.8
	.align 8
.LC17:
	.string	" is not 0x03 (dBASE III table without memo; 0x83/0xF5 carry a memo file)"
	.section	.rodata.str1.1
.LC18:
	.string	"implausible header length "
.LC19:
	.string	" or record length "
.LC20:
	.string	" for file size "
.LC21:
	.string	"field descriptor "
	.section	.rodata.str1.8
	.align 8
.LC22:
	.string	" truncated before end of header"
	.align 8
.LC23:
	.string	"more than 2046 field descriptors"
	.section	.rodata.str1.1
.LC24:
	.string	" has an empty name"
.LC25:
	.string	"field '"
.LC26:
	.string	"' has zero width"
.LC27:
	.string	"C field '"
.LC28:
	.string	"' declares decimals"
.LC29:
	.string	"N field '"
.LC30:
	.string	"' width "
.LC31:
	.string	" / decimals "
.LC32:
	.string	" outside supported range"
.LC33:
	.string	"F field '"
.LC34:
	.string	"L field '"
	.section	.rodata.str1.8
	.align 8
.LC35:
	.string	"' width must be 1 with no decimals"
	.section	.rodata.str1.1
.LC36:
	.string	"D field '"
	.section	.rodata.str1.8
	.align 8
.LC37:
	.string	"' width must be 8 with no decimals"
	.section	.rodata.str1.1
.LC38:
	.string	"M field '"
	.section	.rodata.str1.8
	.align 8
.LC39:
	.string	"' width must be 10 with no decimals"
	.section	.rodata.str1.1
.LC40:
	.string	"I field '"
	.section	.rodata.str1.8
	.align 8
.LC41:
	.string	"' width must be 4 or 8 with no more than 17 decimals (binary integer)"
	.section	.rodata.str1.1
.LC42:
	.string	"B field '"
	.section	.rodata.str1.8
	.align 8
.LC43:
	.string	"' width must be 8 with no more than 17 decimals (IEEE double)"
	.section	.rodata.str1.1
.LC44:
	.string	"timestamp field '"
	.section	.rodata.str1.8
	.align 8
.LC45:
	.string	"' width must be 8 (Julian day plus milliseconds)"
	.align 8
.LC46:
	.string	"modification stamp must have width 8, decimals 0 and flag 4"
	.section	.rodata.str1.1
.LC47:
	.string	"' has unsupported type '"
	.section	.rodata.str1.8
	.align 8
.LC48:
	.string	"' (only C/N/D/L/F/I/B/@/T/=, no memo)"
	.align 8
.LC49:
	.string	"field widths exceed the 65535 record limit"
	.align 8
.LC50:
	.string	"field descriptors not terminated by 0x0D"
	.section	.rodata.str1.1
.LC51:
	.string	"table declares no fields"
	.section	.rodata.str1.8
	.align 8
.LC52:
	.string	"field widths plus delete flag sum to "
	.section	.rodata.str1.1
.LC53:
	.string	" but header record length is "
	.section	.rodata.str1.8
	.align 8
.LC54:
	.string	"nonzero byte between field descriptors and header end"
	.section	.rodata.str1.1
.LC55:
	.string	"header record count "
.LC56:
	.string	" exceeds the "
.LC57:
	.string	" records physically present"
	.section	.rodata.str1.8
	.align 8
.LC58:
	.string	"unexpected trailing bytes after the last record (no 0x1A terminator)"
	.section	.rodata.str1.1
.LC59:
	.string	"record "
.LC60:
	.string	" has delete flag 0x"
.LC61:
	.string	" (expected space or '*')"
.LC62:
	.string	" field '"
	.section	.rodata.str1.8
	.align 8
.LC63:
	.string	" (logical byte must be T/F/Y/N/?/space)"
	.section	.rodata.str1.1
.LC64:
	.string	" inside a deleted record"
.LC65:
	.string	"duplicate field name '"
.LC66:
	.string	"'"
	.text
	.p2align 4
	.globl	hrdbf_open_memo
	.type	hrdbf_open_memo, @function
hrdbf_open_memo:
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
	jbe	.L1427
	movzbl	(%rsi), %eax
	movq	%rsi, %rbx
	movq	%rdx, %r12
	movq	%rcx, %r13
	cmpb	$3, %al
	je	.L1315
	testq	%rcx, %rcx
	je	.L1371
	cmpb	$-125, %al
	jne	.L1371
.L1315:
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
	jbe	.L1317
	movzwl	%r14w, %eax
	movq	%rax, 8(%rsp)
	cmpq	%r12, %rax
	ja	.L1317
	testl	%edi, %edi
	je	.L1317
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
.L1352:
	cmpb	$13, (%r9)
	je	.L1428
	cmpq	32(%rsp), %r13
	je	.L1429
	movzwl	hrdbf_open_tmp+36(%rip), %r14d
	cmpw	$2046, %r14w
	je	.L1430
	leal	1(%r14), %edx
	movq	%r14, %r8
	movzwl	%r14w, %r15d
	xorl	%eax, %eax
	movw	%dx, hrdbf_open_tmp+36(%rip)
	salq	$4, %r8
	.p2align 4,,10
	.p2align 3
.L1325:
	movzbl	(%r9,%rax), %ecx
	movb	%cl, hrdbf_open_tmp+64(%r8,%rax)
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L1325
	movq	%r15, %rax
	salq	$4, %rax
	movzbl	hrdbf_open_tmp+64(%rax), %r11d
	testb	%r11b, %r11b
	je	.L1326
	movzwl	%dx, %eax
	cmpw	$1, %dx
	jbe	.L1327
	leal	-1(%rax), %r10d
	leaq	hrdbf_open_tmp+65(%r8), %rbx
	xorl	%esi, %esi
	salq	$4, %r10
	leaq	hrdbf_open_tmp+75(%r8), %rdi
	.p2align 4,,10
	.p2align 3
.L1328:
	movq	%rbx, %rax
	movl	%r11d, %edx
	jmp	.L1331
	.p2align 4,,10
	.p2align 3
.L1432:
	movzbl	(%rax), %edx
	addq	$1, %rax
.L1331:
	movq	%rax, %rcx
	subq	%r8, %rcx
	cmpb	%dl, -1(%rcx,%rsi)
	jne	.L1431
	cmpq	%rdi, %rax
	jne	.L1432
	movl	$.LC65, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC66, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1312
	.p2align 4,,10
	.p2align 3
.L1317:
	movl	$.LC18, %esi
	movq	%rbp, %rdi
	call	dset
	movzwl	hrdbf_open_tmp+32(%rip), %esi
	movq	%rbp, %rdi
	call	ddec
	movl	$.LC19, %esi
	movq	%rbp, %rdi
	call	dcat
	movzwl	hrdbf_open_tmp+34(%rip), %esi
	movq	%rbp, %rdi
	call	ddec
	movl	$.LC20, %esi
	movq	%rbp, %rdi
	call	dcat
	movq	%r12, %rsi
	movq	%rbp, %rdi
	call	ddec
	movl	$1, %eax
.L1312:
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
.L1431:
	addq	$16, %rsi
	cmpq	%r10, %rsi
	jne	.L1328
.L1327:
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
	je	.L1433
	cmpb	$67, %dl
	je	.L1434
	cmpb	$78, %dl
	je	.L1435
	cmpb	$70, %dl
	je	.L1436
	cmpb	$76, %dl
	je	.L1437
	cmpb	$68, %dl
	je	.L1438
	cmpq	$0, 40(%rsp)
	je	.L1341
	cmpb	$77, %dl
	je	.L1439
.L1341:
	cmpb	$73, %dl
	je	.L1440
	cmpb	$66, %dl
	je	.L1441
	cmpb	$64, %dl
	je	.L1376
	cmpb	$84, %dl
	je	.L1376
	cmpb	$61, %dl
	jne	.L1348
	salq	$4, %r15
	cmpw	$8, hrdbf_open_tmp+76(%r15)
	jne	.L1349
	cmpb	$4, 18(%r9)
	je	.L1334
.L1349:
	movl	$.LC46, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$1, %eax
	jmp	.L1312
	.p2align 4,,10
	.p2align 3
.L1427:
	movl	$.LC15, %esi
	call	dset
	movl	$1, %eax
	jmp	.L1312
.L1371:
	movl	$.LC16, %esi
	movq	%rbp, %rdi
	call	dset
	movzbl	(%rbx), %esi
	movq	%rbp, %rdi
	call	dhex
	movl	$.LC17, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	$2, %eax
	jmp	.L1312
.L1434:
	testb	%sil, %sil
	jne	.L1442
.L1334:
	addl	%eax, %r12d
	cmpl	$65535, %r12d
	ja	.L1443
	addq	$32, %r13
	addq	$32, %r9
	cmpq	%r13, 8(%rsp)
	ja	.L1352
	movl	$.LC50, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$1, %eax
	jmp	.L1312
.L1437:
	cmpw	$1, 12(%rcx)
	je	.L1334
	movl	$.LC34, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC35, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1312
	.p2align 4,,10
	.p2align 3
.L1435:
	cmpb	%sil, %al
	jbe	.L1372
	cmpb	$17, %sil
	jbe	.L1334
.L1372:
	movl	$.LC29, %esi
.L1426:
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC30, %esi
	call	dcat
	movq	%r15, %rax
	movq	%rbp, %rdi
	salq	$4, %rax
	movzbl	hrdbf_open_tmp+76(%rax), %esi
	leaq	hrdbf_open_tmp+64(%rax), %r11
	call	ddec
	movl	$.LC31, %esi
	movq	%rbp, %rdi
	call	dcat
	movzbl	13(%r11), %esi
	movq	%rbp, %rdi
	call	ddec
	movl	$.LC32, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	$4, %eax
	jmp	.L1312
	.p2align 4,,10
	.p2align 3
.L1436:
	cmpb	%sil, %al
	jbe	.L1373
	cmpb	$17, %sil
	jbe	.L1334
.L1373:
	movl	$.LC33, %esi
	jmp	.L1426
	.p2align 4,,10
	.p2align 3
.L1438:
	cmpw	$8, 12(%rcx)
	je	.L1334
	movl	$.LC36, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC37, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1312
	.p2align 4,,10
	.p2align 3
.L1429:
	movl	$.LC21, %esi
	movq	%rbp, %rdi
	call	dset
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	movq	%rbp, %rdi
	leaq	1(%rax), %rsi
	call	ddec
	movl	$.LC22, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	$1, %eax
	jmp	.L1312
.L1430:
	movl	$.LC23, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$4, %eax
	jmp	.L1312
.L1428:
	movzwl	hrdbf_open_tmp+36(%rip), %r10d
	movl	%r12d, %ecx
	movq	%r13, %rax
	movzwl	48(%rsp), %r14d
	movq	56(%rsp), %rbx
	movq	64(%rsp), %r12
	movq	40(%rsp), %r13
	testw	%r10w, %r10w
	je	.L1444
	addq	$1, %rax
	cmpl	%ecx, 24(%rsp)
	je	.L1354
	jmp	.L1445
	.p2align 4,,10
	.p2align 3
.L1355:
	addq	$1, %rax
	cmpb	$0, -1(%rbx,%rax)
	jne	.L1446
.L1354:
	cmpq	%rax, 8(%rsp)
	ja	.L1355
	movl	%ecx, %r11d
	movq	%r12, %rax
	xorl	%edx, %edx
	subq	8(%rsp), %rax
	divq	%r11
	movl	16(%rsp), %r9d
	cmpq	%rax, %r9
	ja	.L1447
	movq	%r9, %rax
	imulq	%r11, %rax
	addq	8(%rsp), %rax
	cmpq	%rax, %r12
	je	.L1357
	movq	%r12, %rdx
	subq	%rax, %rdx
	cmpq	$1, %rdx
	jne	.L1358
	cmpb	$26, (%rbx,%rax)
	je	.L1357
.L1358:
	movl	$.LC58, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$1, %eax
	jmp	.L1312
.L1326:
	movl	$.LC21, %esi
	movq	%rbp, %rdi
	call	dset
	movzwl	hrdbf_open_tmp+36(%rip), %esi
	movq	%rbp, %rdi
	call	ddec
	movl	$.LC24, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	$1, %eax
	jmp	.L1312
.L1440:
	leal	-4(%rax), %edx
	andl	$251, %edx
	jne	.L1374
	cmpb	$17, %sil
	jbe	.L1334
.L1374:
	movl	$.LC40, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC41, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1312
	.p2align 4,,10
	.p2align 3
.L1433:
	movl	$.LC25, %esi
	movq	%rbp, %rdi
	call	dset
	movq	%r14, %rax
	movq	%rbp, %rdi
	salq	$4, %rax
	leaq	hrdbf_open_tmp+64(%rax), %rsi
	call	dname
	movl	$.LC26, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1312
.L1376:
	cmpb	$8, %al
	je	.L1334
	movl	$.LC44, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC45, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1312
	.p2align 4,,10
	.p2align 3
.L1441:
	cmpb	$8, %al
	jne	.L1375
	cmpb	$17, %sil
	jbe	.L1334
.L1375:
	movl	$.LC42, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC43, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1312
	.p2align 4,,10
	.p2align 3
.L1439:
	cmpw	$10, 12(%rcx)
	je	.L1334
	movl	$.LC38, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC39, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1312
	.p2align 4,,10
	.p2align 3
.L1446:
	movl	$.LC54, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$1, %eax
	jmp	.L1312
.L1443:
	movl	$.LC49, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$4, %eax
	jmp	.L1312
.L1442:
	movl	$.LC27, %esi
	movq	%rbp, %rdi
	call	dset
	movq	%r14, %rax
	movq	%rbp, %rdi
	salq	$4, %rax
	leaq	hrdbf_open_tmp+64(%rax), %rsi
	call	dname
	movl	$.LC28, %esi
	call	dcat
	movl	$3, %eax
	jmp	.L1312
.L1445:
	movl	$.LC52, %esi
	movq	%rbp, %rdi
	call	dset
	movl	%ecx, %esi
	movq	%rbp, %rdi
	call	ddec
	movl	$.LC53, %esi
	movq	%rbp, %rdi
	call	dcat
	movzwl	hrdbf_open_tmp+34(%rip), %esi
	movq	%rbp, %rdi
	call	ddec
	movl	$1, %eax
	jmp	.L1312
.L1444:
	movl	$.LC51, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$1, %eax
	jmp	.L1312
.L1348:
	movl	$.LC25, %esi
	movq	%rbp, %rdi
	call	dset
	movq	%rbp, %rdi
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	call	dname
	movl	$.LC47, %esi
	call	dcat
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
	call	dcat
	movl	$.LC48, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	$3, %eax
	jmp	.L1312
.L1357:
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
	je	.L1367
	movb	%cl, 40(%rsp)
	movl	%r10d, %r15d
	xchgq	%r11, %r13
	movq	%r12, %r10
	movq	%r9, %r12
	movq	%rbx, %r9
	movq	%r8, %rbx
	movq	%rbp, %r8
.L1366:
	movq	24(%rsp), %rax
	addq	$1, %rbx
	movzbl	(%rax), %eax
	movb	%al, 8(%rsp)
	cmpb	$32, %al
	je	.L1361
	cmpb	$42, %al
	jne	.L1448
.L1361:
	movl	$1, %esi
	movq	%rbx, hrdbf_open_tmp+24(%rip)
	movq	%rbx, %rbp
	movl	%esi, %ebx
	jmp	.L1365
.L1362:
	addl	$1, %ebx
	cmpl	32(%rsp), %ebx
	ja	.L1449
.L1365:
	leaq	80(%rsp), %rdx
	movl	%ebx, %esi
	movl	$hrdbf_open_tmp, %edi
	movq	%r11, 72(%rsp)
	movq	%r10, 64(%rsp)
	movq	%r9, 56(%rsp)
	movq	%r8, 48(%rsp)
	call	hrdbf_get
	movq	48(%rsp), %r8
	movq	56(%rsp), %r9
	testl	%eax, %eax
	movq	64(%rsp), %r10
	movq	72(%rsp), %r11
	je	.L1362
	xchgq	%rbp, %r8
	movl	$.LC59, %esi
	movl	%eax, (%rsp)
	movq	%rbp, %rdi
	call	dset
	movq	%r8, %rsi
	movq	%rbp, %rdi
	call	ddec
	movl	$.LC62, %esi
	movq	%rbp, %rdi
	leal	-1(%rbx), %r10d
	call	dcat
	leal	3(%rbx), %esi
	movq	%rbp, %rdi
	salq	$4, %rsi
	addq	$hrdbf_open_tmp, %rsi
	call	dname
	movl	(%rsp), %eax
	movl	$.LC14, %edx
	movl	$.LC13, %esi
	cmpl	$4, %eax
	cmovne	%rdx, %rsi
	call	dcat
	movl	%r10d, %edx
	movl	(%rsp), %eax
	salq	$4, %rdx
	cmpb	$76, hrdbf_open_tmp+75(%rdx)
	je	.L1450
.L1364:
	cmpb	$42, 8(%rsp)
	jne	.L1312
	movl	$.LC64, %esi
	movq	%rbp, %rdi
	movl	%eax, (%rsp)
	call	dcat
	movl	(%rsp), %eax
	jmp	.L1312
.L1449:
	addq	%r13, 24(%rsp)
	movq	%rbp, %rbx
	cmpq	%rbp, %r12
	jne	.L1366
	movzbl	40(%rsp), %ecx
	movq	%r10, %r12
	movq	%r8, %rbp
	movq	%r9, %rbx
	movl	%r15d, %r10d
	movq	%r11, %r13
.L1367:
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
.L1360:
	cmpl	%ecx, %esi
	jbe	.L1451
	leaq	-11(%rax), %rdx
.L1368:
	movzbl	hrdbf_open_tmp(%rdx), %edi
	movb	%dil, 0(%rbp,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.L1368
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
	jmp	.L1360
.L1447:
	movl	$.LC55, %esi
	movq	%rbp, %rdi
	call	dset
	movl	hrdbf_open_tmp+16(%rip), %esi
	movq	%rbp, %rdi
	call	ddec
	movl	$.LC56, %esi
	movq	%rbp, %rdi
	call	dcat
	movzwl	hrdbf_open_tmp+32(%rip), %edx
	movq	%r12, %rax
	movq	%rbp, %rdi
	movzwl	hrdbf_open_tmp+34(%rip), %ecx
	subq	%rdx, %rax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, %rsi
	call	ddec
	movl	$.LC57, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	$1, %eax
	jmp	.L1312
.L1451:
	movb	$1, 40(%rbp)
	xorl	%eax, %eax
	jmp	.L1312
.L1448:
	movq	%r8, %rdi
	movl	$.LC59, %esi
	movq	%r8, %rbp
	call	dset
	movq	%r8, %rdi
	movq	%rbx, %rsi
	call	ddec
	movl	$.LC60, %esi
	movq	%rbp, %rdi
	call	dcat
	movzbl	8(%rsp), %esi
	movq	%rbp, %rdi
	call	dhex
	movl	$.LC61, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	$5, %eax
	jmp	.L1312
.L1450:
	movl	$.LC63, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	(%rsp), %eax
	jmp	.L1364
	.size	hrdbf_open_memo, .-hrdbf_open_memo
	.p2align 4
	.globl	hrdbf_open
	.type	hrdbf_open, @function
hrdbf_open:
	endbr64
	xorl	%r8d, %r8d
	xorl	%ecx, %ecx
	jmp	hrdbf_open_memo
	.size	hrdbf_open, .-hrdbf_open
	.p2align 4
	.globl	hrv_date
	.type	hrv_date, @function
hrv_date:
	endbr64
	movl	%edi, %edx
	movl	$11, %eax
	ret
	.size	hrv_date, .-hrv_date
	.p2align 4
	.globl	hrv_number
	.type	hrv_number, @function
hrv_number:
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
	endbr64
	movzbl	%dil, %edx
	cmpb	$12, %dil
	jbe	.L1473
	movl	$4, %eax
	cmpl	$17, %edx
	jne	.L1455
.L1473:
	cmpl	$12, %edx
	je	.L1480
	cmpl	$5, %edx
	je	.L1459
	shrq	$8, %rdi
	movl	$4, %eax
	jne	.L1481
	xorl	%eax, %eax
	cmpl	$11, %edx
	jne	.L1455
	movl	$4, %eax
	cmpq	$99991231, %rsi
	ja	.L1455
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.L1455
	movabsq	$3777893186295716171, %rdx
	movq	%rsi, %rax
	mulq	%rdx
	movl	$4, %eax
	movq	%rdx, %rcx
	shrq	$11, %rcx
	leal	-1(%rcx), %edx
	cmpl	$9998, %edx
	ja	.L1455
	movabsq	$2951479051793528259, %r8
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
	je	.L1472
	cmpl	$11, %edx
	ja	.L1472
	movl	days.0(,%rdx,4), %eax
	cmpl	$2, %r8d
	je	.L1482
.L1461:
	cmpl	%esi, %eax
	setb	%al
	movzbl	%al, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1480:
	movq	%rdi, %rcx
	movl	$4, %eax
	shrq	$32, %rcx
	jne	.L1455
	movq	%rdi, %rdx
	shrq	$16, %rdx
	jne	.L1483
.L1455:
	ret
	.p2align 4,,10
	.p2align 3
.L1459:
	movabsq	$-9223372036854775803, %rax
	cmpq	%rax, %rdi
	setne	%al
	shrq	$63, %rdi
	andl	%edi, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1483:
	testb	$-1, %dh
	jne	.L1455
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
.L1481:
	ret
	.p2align 4,,10
	.p2align 3
.L1472:
	movl	$4, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1482:
	testb	$3, %cl
	jne	.L1461
	imull	$-1030792151, %ecx, %ecx
	movl	%ecx, %edx
	rorl	$2, %edx
	cmpl	$42949672, %edx
	jbe	.L1462
	addl	$1, %eax
	jmp	.L1461
.L1462:
	rorl	$4, %ecx
	cmpl	$10737419, %ecx
	adcl	$0, %eax
	jmp	.L1461
	.size	hrv_validate, .-hrv_validate
	.p2align 4
	.globl	hrv_valtype
	.type	hrv_valtype, @function
hrv_valtype:
	endbr64
	movzbl	%dil, %edx
	movl	$63, %eax
	cmpb	$17, %dil
	ja	.L1484
	movzbl	CSWTCH.750(%rdx), %eax
.L1484:
	ret
	.size	hrv_valtype, .-hrv_valtype
	.p2align 4
	.globl	hrv_i64
	.type	hrv_i64, @function
hrv_i64:
	endbr64
	movq	%rdi, %r9
	movq	%rsi, %r10
	movq	%rdx, %r11
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1487
	movzbl	%r9b, %edx
	cmpb	$12, %r9b
	je	.L1497
	testl	%edx, %edx
	je	.L1490
	cmpl	$9, %edx
	je	.L1490
	movl	$1, %eax
.L1487:
	ret
	.p2align 4,,10
	.p2align 3
.L1497:
	testl	$65280, %r9d
	jne	.L1498
.L1490:
	movq	%r10, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.L1498:
	movl	$2, %eax
	ret
	.size	hrv_i64, .-hrv_i64
	.p2align 4
	.globl	hrv_equal
	.type	hrv_equal, @function
hrv_equal:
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
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1499
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1499
	movzbl	%r9b, %r13d
	movzbl	%r11b, %r12d
	cmpb	$11, %r9b
	jne	.L1501
	cmpl	$11, %r12d
	jne	.L1501
.L1512:
	xorl	%edx, %edx
	cmpq	%rbp, %r10
	sete	%dl
	movl	%edx, (%rbx)
.L1499:
	addq	$40, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L1501:
	cmpl	$1, %r13d
	je	.L1515
	cmpl	$1, %r12d
	je	.L1515
	cmpl	$3, %r13d
	jne	.L1504
	cmpl	$3, %r12d
	jne	.L1504
	testq	%r10, %r10
	sete	%dl
	testq	%rbp, %rbp
	setne	%cl
	xorl	%ecx, %edx
	movzbl	%dl, %edx
	movl	%edx, (%rbx)
	jmp	.L1499
	.p2align 4,,10
	.p2align 3
.L1515:
	xorl	%edx, %edx
	cmpl	%r13d, %r12d
	sete	%dl
	movl	%edx, (%rbx)
	jmp	.L1499
	.p2align 4,,10
	.p2align 3
.L1504:
	movq	%r9, %rdi
	movq	%r10, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1508
	cmpl	$12, %r13d
	je	.L1538
	testl	%r13d, %r13d
	je	.L1507
	cmpl	$9, %r13d
	jne	.L1508
.L1507:
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1508
	cmpl	$12, %r12d
	je	.L1539
	testl	%r12d, %r12d
	je	.L1512
	cmpl	$9, %r12d
	je	.L1512
	.p2align 4,,10
	.p2align 3
.L1508:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r10, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	je	.L1540
.L1514:
	movl	$1, %eax
	jmp	.L1499
	.p2align 4,,10
	.p2align 3
.L1538:
	testl	$65280, %r9d
	je	.L1507
	jmp	.L1508
	.p2align 4,,10
	.p2align 3
.L1540:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L1514
	xorl	%edx, %edx
	movsd	16(%rsp), %xmm0
	ucomisd	24(%rsp), %xmm0
	setnp	%dl
	cmovne	%eax, %edx
	movl	%edx, (%rbx)
	jmp	.L1499
	.p2align 4,,10
	.p2align 3
.L1539:
	testl	$65280, %r11d
	je	.L1512
	jmp	.L1508
	.size	hrv_equal, .-hrv_equal
	.p2align 4
	.globl	hrv_compare
	.type	hrv_compare, @function
hrv_compare:
	endbr64
	pushq	%r12
	movq	%rdi, %r9
	movq	%rsi, %r12
	movq	%rdx, %r10
	pushq	%rbp
	movq	%r8, %r11
	movq	%rcx, %rbp
	subq	$40, %rsp
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1541
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	je	.L1562
.L1541:
	addq	$40, %rsp
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L1562:
	movq	%r9, %rdi
	movq	%r12, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1543
	movzbl	%r9b, %eax
	cmpb	$12, %r9b
	je	.L1563
	testl	%eax, %eax
	je	.L1545
	cmpl	$9, %eax
	je	.L1545
	.p2align 4,,10
	.p2align 3
.L1543:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r12, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	je	.L1564
.L1551:
	addq	$40, %rsp
	movl	$1, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L1564:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L1551
	movsd	16(%rsp), %xmm1
	movsd	24(%rsp), %xmm0
	movq	$-1, %rdx
	comisd	%xmm1, %xmm0
	ja	.L1552
	xorl	%edx, %edx
	comisd	%xmm0, %xmm1
	seta	%dl
.L1552:
	movq	%rdx, (%r11)
	jmp	.L1541
	.p2align 4,,10
	.p2align 3
.L1563:
	testl	$65280, %r9d
	jne	.L1543
.L1545:
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1543
	movzbl	%r10b, %edx
	cmpb	$12, %r10b
	je	.L1565
	testl	%edx, %edx
	je	.L1548
	cmpl	$9, %edx
	jne	.L1543
.L1548:
	xorl	%edx, %edx
	cmpq	%rbp, %r12
	movq	$-1, %rcx
	setg	%dl
	cmovl	%rcx, %rdx
	movq	%rdx, (%r11)
	jmp	.L1541
	.p2align 4,,10
	.p2align 3
.L1565:
	testl	$65280, %r10d
	je	.L1548
	jmp	.L1543
	.size	hrv_compare, .-hrv_compare
	.p2align 4
	.globl	hrv_empty
	.type	hrv_empty, @function
hrv_empty:
	endbr64
	movq	%rdi, %r9
	movq	%rsi, %r10
	movq	%rdx, %r11
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1566
	movzbl	%r9b, %ecx
	cmpb	$17, %r9b
	ja	.L1570
	movl	$1, %edx
	salq	%cl, %rdx
	testl	$137737, %edx
	jne	.L1568
	cmpl	$1, %ecx
	je	.L1571
.L1570:
	movl	$1, %eax
.L1566:
	ret
	.p2align 4,,10
	.p2align 3
.L1568:
	xorl	%edx, %edx
	testq	%r10, %r10
	sete	%dl
	movl	%edx, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.L1571:
	movl	$1, (%r11)
	ret
	.size	hrv_empty, .-hrv_empty
	.p2align 4
	.globl	hrv_render
	.type	hrv_render, @function
hrv_render:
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
	call	hrv_validate
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.L1572
	movq	%r11, %rcx
	movzbl	%r10b, %eax
	cmpb	$11, %r10b
	je	.L1619
	cmpl	$12, %eax
	jne	.L1598
	movl	%r10d, %r14d
	movl	%r10d, %eax
	negq	%rcx
	movl	$1, %esi
	shrl	$16, %r14d
	testq	%r11, %r11
	movzbl	%ah, %eax
	movabsq	$-3689348814741910323, %r13
	cmovns	%r11, %rcx
	movl	%eax, %r10d
	.p2align 4,,10
	.p2align 3
.L1580:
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
	ja	.L1580
	cmpl	%r12d, %r10d
	jb	.L1620
	movl	$1, %esi
.L1581:
	leal	1(%rsi,%r10), %eax
.L1582:
	movq	%r11, %rdx
	shrq	$63, %rdx
	addl	%edx, %eax
	movl	%r14d, %edx
	cmpq	%rbx, %rdx
	ja	.L1583
	movq	%rdx, 0(%rbp)
	cmpl	%r14d, %eax
	ja	.L1621
	subl	%eax, %r14d
	je	.L1591
	leal	-1(%r14), %edx
	movq	%r9, %rax
	leaq	1(%r9,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.L1590:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L1590
.L1591:
	testq	%r11, %r11
	jns	.L1589
	movl	%r14d, %eax
	addl	$1, %r14d
	movb	$45, (%r9,%rax)
.L1589:
	testl	%esi, %esi
	je	.L1592
	leal	-1(%rsi,%r10), %eax
	leal	(%r14,%rax), %edi
	jmp	.L1594
	.p2align 4,,10
	.p2align 3
.L1602:
	movl	%edx, %eax
.L1594:
	movl	%edi, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%r12d, %eax
	jnb	.L1593
	movl	%eax, %ecx
	movzbl	(%rsp,%rcx), %ecx
.L1593:
	movb	%cl, (%r9,%rdx)
	leal	-1(%rax), %edx
	cmpl	%r10d, %eax
	jne	.L1602
	addl	%esi, %r14d
.L1592:
	testl	%r10d, %r10d
	je	.L1572
	movl	%r14d, %eax
	leal	(%r14,%r10), %esi
	movb	$46, (%r9,%rax)
	leal	-1(%r10), %eax
	.p2align 4,,10
	.p2align 3
.L1596:
	movl	%esi, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%r12d, %eax
	jnb	.L1595
	movl	%eax, %ecx
	movzbl	(%rsp,%rcx), %ecx
.L1595:
	movb	%cl, (%r9,%rdx)
	subl	$1, %eax
	jnb	.L1596
.L1572:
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
.L1619:
	cmpq	$7, %rbx
	jbe	.L1583
	movq	$8, 0(%rbp)
	testq	%r11, %r11
	jne	.L1576
	movl	$36, %edx
	.p2align 4,,10
	.p2align 3
.L1578:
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
	jne	.L1578
	jmp	.L1572
	.p2align 4,,10
	.p2align 3
.L1598:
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
.L1620:
	movl	%r12d, %esi
	subl	%r10d, %esi
	testl	%r10d, %r10d
	jne	.L1581
	movl	%esi, %eax
	jmp	.L1582
	.p2align 4,,10
	.p2align 3
.L1583:
	movl	$3, %r8d
	jmp	.L1572
	.p2align 4,,10
	.p2align 3
.L1576:
	movq	%r11, %rax
	movb	$47, 2(%r9)
	movabsq	$3777893186295716171, %rdx
	movabsq	$2951479051793528259, %rdi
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
	jmp	.L1572
	.p2align 4,,10
	.p2align 3
.L1621:
	testl	%r14d, %r14d
	je	.L1572
	leal	-1(%r14), %eax
	leaq	1(%r9,%rax), %rax
	.p2align 4,,10
	.p2align 3
.L1586:
	movb	$42, (%r9)
	addq	$1, %r9
	cmpq	%r9, %rax
	jne	.L1586
	jmp	.L1572
	.size	hrv_render, .-hrv_render
	.p2align 4
	.globl	hrv_arith
	.type	hrv_arith, @function
hrv_arith:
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
	call	hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1622
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1622
	leal	-43(%rbx), %eax
	movq	%r9, %r14
	andl	$-3, %eax
	movl	%eax, %r15d
	je	.L1662
	cmpl	$42, %ebx
	je	.L1662
	cmpl	$47, %ebx
	je	.L1637
	cmpl	$37, %ebx
	je	.L1664
	movl	$1, %r10d
	cmpl	$94, %ebx
	je	.L1664
.L1622:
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
.L1662:
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1637
	movzbl	%r11b, %eax
	cmpb	$12, %r11b
	je	.L1685
	testl	%eax, %eax
	je	.L1628
	cmpl	$9, %eax
	je	.L1628
	.p2align 4,,10
	.p2align 3
.L1637:
	leaq	16(%rsp), %rcx
	leaq	32(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1622
	leaq	24(%rsp), %rcx
	leaq	40(%rsp), %rdx
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1622
	movsd	40(%rsp), %xmm1
	cmpl	$43, %ebx
	je	.L1686
	testl	%r15d, %r15d
	je	.L1687
	cmpl	$42, %ebx
	je	.L1688
	ucomisd	.LC9(%rip), %xmm1
	jp	.L1663
	je	.L1657
.L1663:
	movsd	32(%rsp), %xmm0
	movl	$517, %eax
	divsd	%xmm1, %xmm0
.L1640:
	movq	%rax, (%r14)
	movsd	%xmm0, 8(%r14)
	jmp	.L1622
	.p2align 4,,10
	.p2align 3
.L1685:
	testl	$65280, %r11d
	jne	.L1637
.L1628:
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1637
	movzbl	%r12b, %eax
	cmpb	$12, %r12b
	je	.L1689
	testl	%eax, %eax
	je	.L1631
	cmpl	$9, %eax
	jne	.L1637
.L1631:
	movq	$0, (%r14)
	cmpl	$43, %ebx
	je	.L1690
	testl	%r15d, %r15d
	je	.L1691
	imulq	%rbp, %r13
	movq	%r13, 8(%r14)
	jmp	.L1622
	.p2align 4,,10
	.p2align 3
.L1664:
	movq	%rsp, %rcx
	leaq	8(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1622
	leaq	4(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1622
	movsd	16(%rsp), %xmm0
	cmpl	$37, %ebx
	jne	.L1646
	ucomisd	.LC9(%rip), %xmm0
	jp	.L1647
	jne	.L1647
	movq	$0, (%r14)
	movq	$0, 8(%r14)
	jmp	.L1622
	.p2align 4,,10
	.p2align 3
.L1689:
	testl	$65280, %r12d
	je	.L1631
	jmp	.L1637
	.p2align 4,,10
	.p2align 3
.L1688:
	movl	$255, %edx
	movl	24(%rsp), %eax
	addl	16(%rsp), %eax
	cmpl	%edx, %eax
	movsd	32(%rsp), %xmm0
	cmova	%rdx, %rax
	mulsd	%xmm1, %xmm0
	salq	$8, %rax
	orq	$5, %rax
	jmp	.L1640
	.p2align 4,,10
	.p2align 3
.L1657:
	movl	$5, %r10d
	jmp	.L1622
	.p2align 4,,10
	.p2align 3
.L1686:
	addsd	32(%rsp), %xmm1
	movapd	%xmm1, %xmm0
.L1683:
	movl	24(%rsp), %eax
	movl	16(%rsp), %edx
	cmpl	%edx, %eax
	cmovb	%rdx, %rax
	salq	$8, %rax
	orq	$5, %rax
	jmp	.L1640
	.p2align 4,,10
	.p2align 3
.L1687:
	movsd	32(%rsp), %xmm0
	subsd	%xmm1, %xmm0
	jmp	.L1683
	.p2align 4,,10
	.p2align 3
.L1690:
	addq	%rbp, %r13
	movq	%r13, 8(%r14)
	jmp	.L1622
.L1646:
	movsd	8(%rsp), %xmm1
	movq	%xmm0, %rcx
	movabsq	$9223372036854775807, %rax
	movq	%xmm1, %rsi
	movq	%xmm1, %rdx
	andq	%rax, %rsi
	andq	%rcx, %rax
	testq	%rdx, %rdx
	js	.L1692
	testq	%rsi, %rsi
	jne	.L1656
.L1651:
	movabsq	$4607182418800017408, %rdx
	testq	%rax, %rax
	je	.L1649
	testq	%rcx, %rcx
	movl	$0, %edx
	movabsq	$9218868437227405312, %rax
	cmovs	%rax, %rdx
	.p2align 4,,10
	.p2align 3
.L1649:
	movq	$517, (%r14)
	movq	%rdx, 8(%r14)
	jmp	.L1622
.L1691:
	subq	%r13, %rbp
	xorl	%r10d, %r10d
	movq	%rbp, 8(%r14)
	jmp	.L1622
.L1647:
	movsd	8(%rsp), %xmm1
	movsd	%xmm0, 32(%rsp)
	movsd	%xmm1, 24(%rsp)
#APP
# 101 "runtime/hrvalue.c" 1
	fldl 32(%rsp)
	fldl 24(%rsp)
	1: fprem
	fnstsw %ax
	test $4,%ah
	jnz 1b
	fstpl 40(%rsp)
	fstp %st(0)
# 0 "" 2
#NO_APP
	movq	40(%rsp), %rdx
	jmp	.L1649
.L1692:
	testq	%rsi, %rsi
	je	.L1651
	movabsq	$4841369599423283199, %rdx
	movq	%rax, %xmm2
	cmpq	%rdx, %rax
	ja	.L1652
	cvttsd2siq	%xmm2, %rdx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rdx, %xmm1
	ucomisd	%xmm2, %xmm1
	jp	.L1659
	je	.L1652
.L1659:
	movl	$4095, %edx
	salq	$51, %rdx
	jmp	.L1649
.L1656:
	movsd	%xmm1, 24(%rsp)
	movsd	%xmm0, 32(%rsp)
#APP
# 107 "runtime/hrvalue.c" 1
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
# 0 "" 2
#NO_APP
	movq	40(%rsp), %rdx
	jmp	.L1649
.L1652:
	movq	%rsi, 24(%rsp)
	movsd	%xmm0, 32(%rsp)
#APP
# 107 "runtime/hrvalue.c" 1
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
# 0 "" 2
#NO_APP
	movabsq	$4841369599423283199, %rdx
	movsd	40(%rsp), %xmm1
	cmpq	%rdx, %rax
	ja	.L1684
	cvttsd2siq	%xmm2, %rax
	testb	$1, %al
	je	.L1684
	pxor	%xmm0, %xmm0
	subsd	%xmm1, %xmm0
	movq	%xmm0, %rdx
	jmp	.L1649
.L1684:
	movq	%xmm1, %rdx
	jmp	.L1649
	.size	hrv_arith, .-hrv_arith
	.section	.rodata.str1.1
.LC68:
	.string	"DBF unknown value error"
	.text
	.p2align 4
	.globl	hrv_error_name
	.type	hrv_error_name, @function
hrv_error_name:
	endbr64
	movl	$.LC68, %eax
	cmpl	$5, %edi
	ja	.L1693
	movl	%edi, %edi
	movq	CSWTCH.777(,%rdi,8), %rax
.L1693:
	ret
	.size	hrv_error_name, .-hrv_error_name
	.p2align 4
	.globl	hrdbf_fmt_fixed
	.type	hrdbf_fmt_fixed, @function
hrdbf_fmt_fixed:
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
	ja	.L1699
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
	je	.L1699
	movabsq	$4503599627370495, %rcx
	andq	%rcx, %rax
	testq	%rdx, %rdx
	je	.L1794
	btsq	$52, %rax
	subl	$1075, %edx
	movl	$2, %edi
	movl	%eax, %ecx
	movslq	%edx, %r9
	shrq	$32, %rax
.L1703:
	movl	%ecx, 224(%rsp)
	leaq	224(%rsp), %r14
	movl	%eax, 228(%rsp)
	movl	%edi, 512(%rsp)
	testl	%ebx, %ebx
	je	.L1710
	xorl	%r10d, %r10d
	xorl	%r8d, %r8d
	leaq	224(%rsp), %r14
	.p2align 4,,10
	.p2align 3
.L1709:
	leal	-1(%rdi), %eax
	movq	%r14, %rdx
	leaq	228(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1711:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rdx, %rsi
	jne	.L1711
	testq	%rax, %rax
	je	.L1712
	movl	%edi, %edx
	movl	$1, %r10d
	addl	$1, %edi
	movl	%eax, 224(%rsp,%rdx,4)
.L1712:
	addl	$1, %r8d
	cmpl	%r8d, %ebx
	jne	.L1709
	testb	%r10b, %r10b
	je	.L1710
	movl	%edi, 512(%rsp)
.L1710:
	movl	%ebx, %esi
	addq	%r9, %rsi
	js	.L1715
	movq	%r14, %rdi
	call	bn_shl
	movl	512(%rsp), %r10d
.L1716:
	xorl	%r12d, %r12d
	jmp	.L1722
	.p2align 4,,10
	.p2align 3
.L1723:
	cmpq	$48, %r12
	je	.L1795
	movq	%r14, %rdi
	call	bn_divmod_1e9
	movl	512(%rsp), %r10d
	movl	%eax, 32(%rsp,%r12,4)
	addq	$1, %r12
.L1722:
	movl	%r12d, %r13d
	cmpl	$1, %r10d
	jne	.L1723
	movl	224(%rsp), %eax
	testl	%eax, %eax
	jne	.L1723
	testl	%r12d, %r12d
	jne	.L1796
	movl	$0, 32(%rsp)
	movl	$48, %edx
	movb	$48, 22(%rsp)
.L1728:
	leal	-1(%r10), %eax
	leaq	528(%rsp), %r14
	movq	%rax, %r11
	leaq	529(%rsp,%rax), %rcx
	leal	-1(%r10,%r14), %esi
	movq	%r14, %rax
	jmp	.L1731
	.p2align 4,,10
	.p2align 3
.L1797:
	movl	%esi, %edx
	subl	%eax, %edx
	movzbl	22(%rsp,%rdx), %edx
.L1731:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L1797
	testl	%r13d, %r13d
	je	.L1732
	leaq	32(%rsp), %r15
	leal	-1(%r13), %eax
	movl	$3435973837, %r9d
	leaq	(%r15,%rax,4), %r12
	.p2align 4,,10
	.p2align 3
.L1734:
	movl	%r11d, %edi
	movl	(%r12), %edx
	addl	$9, %r11d
	movl	%r11d, %ecx
	.p2align 4,,10
	.p2align 3
.L1733:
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
	jne	.L1733
	leaq	-4(%r12), %rax
	cmpq	%r12, %r15
	je	.L1798
	movq	%rax, %r12
	jmp	.L1734
	.p2align 4,,10
	.p2align 3
.L1699:
	xorl	%eax, %eax
.L1696:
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
.L1794:
	testq	%rax, %rax
	jne	.L1799
	cmpq	$0, 8(%rsp)
	jne	.L1800
	xorl	%edx, %edx
.L1704:
	testl	%ebx, %ebx
	je	.L1705
	leal	2(%rdx,%rbx), %esi
	cmpl	4(%rsp), %esi
	ja	.L1699
	movl	%edx, %eax
	movb	$48, 0(%rbp,%rax)
	leal	2(%rdx), %eax
	addl	$1, %edx
	movb	$46, 0(%rbp,%rdx)
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.L1707:
	movl	%edx, %ecx
	addl	$1, %edx
	movb	$48, 0(%rbp,%rcx)
	cmpl	%edx, %esi
	jne	.L1707
	addl	%ebx, %eax
	jmp	.L1696
.L1800:
	movl	4(%rsp), %edx
	testl	%edx, %edx
	je	.L1699
	movb	$45, 0(%rbp)
	movl	$1, %edx
	jmp	.L1704
.L1715:
	negl	%esi
	movq	%r14, %rdi
	call	bn_shr_round
	movl	512(%rsp), %r10d
	cmpl	$3, %eax
	je	.L1801
	cmpl	$2, %eax
	jne	.L1716
	movl	224(%rsp), %ecx
	movl	%ecx, %edx
	andl	$1, %edx
	je	.L1716
	testl	%r10d, %r10d
	je	.L1749
.L1719:
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.L1721
	.p2align 4,,10
	.p2align 3
.L1802:
	movl	(%r14,%rdx,4), %ecx
.L1721:
	addq	%rcx, %rax
	movl	%eax, (%r14,%rdx,4)
	addq	$1, %rdx
	shrq	$32, %rax
	cmpl	%edx, %r10d
	ja	.L1802
	testq	%rax, %rax
	je	.L1716
	movl	%r10d, %eax
	addl	$1, %r10d
.L1718:
	movl	%r10d, 512(%rsp)
	movl	$1, 224(%rsp,%rax,4)
	jmp	.L1716
	.p2align 4,,10
	.p2align 3
.L1798:
	leal	0(%r13,%r13,8), %eax
	addl	%eax, %r10d
.L1732:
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
	ja	.L1699
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	.L1737
	movb	$45, 0(%rbp)
	movl	$1, %edx
.L1737:
	cmpl	%r10d, %ebx
	jnb	.L1738
	testl	%eax, %eax
	je	.L1754
	addl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.L1740:
	movzbl	(%r14), %esi
	movl	%edx, %ecx
	addl	$1, %edx
	addq	$1, %r14
	movb	%sil, 0(%rbp,%rcx)
	cmpl	%eax, %edx
	jne	.L1740
.L1739:
	testl	%ebx, %ebx
	je	.L1696
.L1741:
	cmpl	%r10d, %ebx
	movl	%r10d, %edi
	leal	1(%rax), %edx
	movl	%eax, %ecx
	cmovbe	%ebx, %edi
	movb	$46, 0(%rbp,%rcx)
	subl	%edi, %ebx
	je	.L1742
	leal	1(%rbx,%rax), %esi
	movl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.L1743:
	movl	%eax, %ecx
	addl	$1, %eax
	movb	$48, 0(%rbp,%rcx)
	cmpl	%esi, %eax
	jne	.L1743
	addl	%ebx, %edx
.L1742:
	subl	%edi, %r10d
	leal	(%rdi,%rdx), %eax
	subl	%edx, %r10d
	.p2align 4,,10
	.p2align 3
.L1744:
	leal	(%r10,%rdx), %esi
	movl	%edx, %ecx
	addl	$1, %edx
	movzbl	528(%rsp,%rsi), %esi
	movb	%sil, 0(%rbp,%rcx)
	cmpl	%eax, %edx
	jne	.L1744
	jmp	.L1696
.L1795:
	movl	220(%rsp), %ecx
	movl	$47, %r13d
.L1726:
	movl	$1, %esi
	movl	$3435973837, %r8d
	.p2align 4,,10
	.p2align 3
.L1729:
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
	ja	.L1729
	jmp	.L1728
.L1799:
	movl	%eax, %ecx
	shrq	$32, %rax
	movl	$0, %edx
	movq	$-1074, %r9
	cmpq	$1, %rax
	sbbl	%edi, %edi
	addl	$2, %edi
	testq	%rax, %rax
	cmove	%edx, %eax
	jmp	.L1703
.L1705:
	leal	1(%rdx), %eax
	cmpl	4(%rsp), %eax
	ja	.L1699
	movb	$48, 0(%rbp,%rdx)
	jmp	.L1696
.L1738:
	movb	$48, 0(%rbp,%rdx)
	leal	1(%rdx), %eax
	jmp	.L1741
.L1801:
	testl	%r10d, %r10d
	je	.L1748
	movl	224(%rsp), %ecx
	jmp	.L1719
.L1754:
	movl	%edx, %eax
	jmp	.L1739
.L1749:
	xorl	%eax, %eax
	movl	%edx, %r10d
	jmp	.L1718
.L1748:
	xorl	%eax, %eax
	movl	$1, %r10d
	jmp	.L1718
.L1796:
	leal	-1(%r12), %eax
	movl	32(%rsp,%rax,4), %ecx
	movq	%rax, %r13
	jmp	.L1726
	.size	hrdbf_fmt_fixed, .-hrdbf_fmt_fixed
	.p2align 4
	.globl	hrdbf_fmt_harbour
	.type	hrdbf_fmt_harbour, @function
hrdbf_fmt_harbour:
	endbr64
	cmpl	$32, %edx
	ja	.L1804
	jmp	hrdbf_fmt_harbour.part.0
	.p2align 4,,10
	.p2align 3
.L1804:
	xorl	%eax, %eax
	ret
	.size	hrdbf_fmt_harbour, .-hrdbf_fmt_harbour
	.p2align 4
	.globl	hrdbf_write_char
	.type	hrdbf_write_char, @function
hrdbf_write_char:
	endbr64
	cmpb	$67, 11(%rsi)
	movl	$3, %eax
	jne	.L1805
	movzwl	14(%rsi), %eax
	addq	%rax, %rdi
	movzbl	12(%rsi), %eax
	cmpq	%rcx, %rax
	cmovbe	%rax, %rcx
	testq	%rcx, %rcx
	je	.L1807
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1808:
	movzbl	(%rdx,%rax), %r8d
	movb	%r8b, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L1808
	movzbl	12(%rsi), %eax
.L1807:
	cmpq	%rcx, %rax
	jbe	.L1810
	.p2align 4,,10
	.p2align 3
.L1809:
	movb	$32, (%rdi,%rcx)
	movzbl	12(%rsi), %eax
	addq	$1, %rcx
	cmpq	%rcx, %rax
	ja	.L1809
.L1810:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1805:
	ret
	.size	hrdbf_write_char, .-hrdbf_write_char
	.p2align 4
	.globl	hrdbf_write_number_scaled
	.type	hrdbf_write_number_scaled, @function
hrdbf_write_number_scaled:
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
	jne	.L1818
	movzbl	13(%r9), %r14d
	movl	$4, %eax
	cmpb	$17, %r14b
	ja	.L1818
	movzbl	12(%r9), %r12d
	cmpl	$17, %ecx
	ja	.L1845
	cmpb	%r12b, %r14b
	jnb	.L1845
	movq	%rdi, %r11
	movq	%rdx, %rsi
	xorl	%r8d, %r8d
	testq	%rdx, %rdx
	jns	.L1820
	negq	%rsi
	movl	$1, %r8d
.L1820:
	movzbl	%r14b, %r13d
	cmpl	%ecx, %r13d
	jb	.L1873
	jbe	.L1824
	movl	%r13d, %edi
	subl	%ecx, %edi
	je	.L1824
	movabsq	$1844674407370955161, %rdx
	cmpq	%rdx, %rsi
	ja	.L1825
	xorl	%eax, %eax
	jmp	.L1826
	.p2align 4,,10
	.p2align 3
.L1828:
	cmpq	%rdx, %rsi
	ja	.L1825
.L1826:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%eax, %edi
	jne	.L1828
	jmp	.L1824
	.p2align 4,,10
	.p2align 3
.L1845:
	movl	$4, %eax
.L1818:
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
.L1873:
	subl	%r13d, %ecx
	je	.L1822
	movl	$1, %edi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1823:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%eax, %ecx
	jne	.L1823
	movq	%rsi, %rax
	xorl	%edx, %edx
	divq	%rdi
	shrq	%rdi
	movq	%rax, %rsi
	cmpq	%rdx, %rdi
	ja	.L1824
.L1822:
	addq	$1, %rsi
.L1824:
	movabsq	$-3689348814741910323, %rbx
	movq	%rsp, %rdi
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L1829:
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
	ja	.L1829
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
	jb	.L1874
	testl	%r8d, %r8d
	je	.L1835
	movb	$45, 48(%rsp)
.L1835:
	cmpl	%ecx, %r13d
	jnb	.L1836
	testl	%ebx, %ebx
	je	.L1849
	movl	%edx, %r9d
	addl	%r8d, %r10d
	jmp	.L1838
	.p2align 4,,10
	.p2align 3
.L1875:
	movl	%r10d, %eax
	movl	%esi, %r8d
	subl	%esi, %eax
	movzbl	(%rsp,%rax), %eax
.L1838:
	leal	1(%r8), %esi
	movl	%r8d, %r8d
	movb	%al, 48(%rsp,%r8)
	cmpl	%esi, %edx
	jne	.L1875
.L1837:
	testb	%r14b, %r14b
	je	.L1839
	cmpl	%ecx, %r13d
	movl	%r9d, %edx
	leal	1(%r9), %eax
	cmovbe	%r13d, %ecx
	movb	$46, 48(%rsp,%rdx)
	subl	%ecx, %r13d
	je	.L1840
	leal	1(%r9,%r13), %edi
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.L1841:
	movl	%edx, %esi
	addl	$1, %edx
	movb	$48, 48(%rsp,%rsi)
	cmpl	%edx, %edi
	jne	.L1841
	addl	%r13d, %eax
.L1840:
	leal	(%rcx,%rax), %r9d
	leal	-1(%rcx,%rax), %esi
	.p2align 4,,10
	.p2align 3
.L1842:
	movl	%esi, %ecx
	movl	%eax, %edx
	subl	%eax, %ecx
	addl	$1, %eax
	movzbl	(%rsp,%rcx), %ecx
	movb	%cl, 48(%rsp,%rdx)
	cmpl	%eax, %r9d
	jne	.L1842
.L1839:
	leaq	48(%rsp), %r8
	movl	%r15d, %ecx
	movl	%r12d, %edx
	movl	%ebp, %esi
	movq	%r11, %rdi
	call	put_number.isra.0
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
.L1874:
	xorl	%eax, %eax
	leaq	(%r11,%r15), %rdx
	.p2align 4,,10
	.p2align 3
.L1833:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %edi
	ja	.L1833
	xorl	%eax, %eax
.L1876:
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
.L1836:
	leal	1(%r8), %r9d
	movl	%r8d, %r8d
	movb	$48, 48(%rsp,%r8)
	jmp	.L1837
	.p2align 4,,10
	.p2align 3
.L1825:
	movzwl	14(%r9), %edx
	xorl	%eax, %eax
	addq	%r11, %rdx
	.p2align 4,,10
	.p2align 3
.L1827:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %r12d
	ja	.L1827
	xorl	%eax, %eax
	jmp	.L1876
.L1849:
	movl	%r8d, %r9d
	jmp	.L1837
	.size	hrdbf_write_number_scaled, .-hrdbf_write_number_scaled
	.p2align 4
	.globl	hrdbf_write_number_double
	.type	hrdbf_write_number_double, @function
hrdbf_write_number_double:
	endbr64
	movzbl	11(%rsi), %edx
	movl	$3, %eax
	andl	$-9, %edx
	cmpb	$70, %dl
	jne	.L1885
	pushq	%rbp
	movl	$4, %eax
	pushq	%rbx
	movq	%rsi, %rbx
	subq	$408, %rsp
	movzbl	13(%rsi), %edx
	cmpb	$17, %dl
	ja	.L1877
	cmpb	12(%rsi), %dl
	jnb	.L1877
	movq	%rdi, %rbp
	movl	$400, %esi
	movq	%rsp, %rdi
	call	hrdbf_fmt_harbour.part.0
	movl	%eax, %r9d
	movl	$5, %eax
	testl	%r9d, %r9d
	je	.L1877
	movzwl	14(%rbx), %ecx
	movzbl	12(%rbx), %edx
	movq	%rsp, %r8
	movq	%rbp, %rdi
	movzbl	11(%rbx), %esi
	call	put_number.isra.0
.L1877:
	addq	$408, %rsp
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1885:
	ret
	.size	hrdbf_write_number_double, .-hrdbf_write_number_double
	.p2align 4
	.globl	hrdbf_write_date
	.type	hrdbf_write_date, @function
hrdbf_write_date:
	endbr64
	cmpb	$68, 11(%rsi)
	movl	%edx, %ecx
	movl	$3, %r8d
	jne	.L1888
	movzwl	14(%rsi), %eax
	addq	%rdi, %rax
	testl	%edx, %edx
	je	.L1903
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
	ja	.L1888
	cmpl	$9999, %ecx
	jbe	.L1888
	testl	%edi, %edi
	je	.L1888
	leal	-2(%rdx), %ecx
	movl	$31, %r10d
	cmpl	$9, %ecx
	jbe	.L1904
.L1892:
	movl	$3518437209, %esi
	imulq	%r9, %rsi
	shrq	$45, %rsi
	cmpl	$2, %edx
	je	.L1905
.L1893:
	movl	$5, %r8d
	cmpl	%edi, %r10d
	jb	.L1888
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
.L1888:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1903:
	leaq	8(%rax), %rdx
	.p2align 4,,10
	.p2align 3
.L1891:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L1891
	xorl	%r8d, %r8d
	jmp	.L1888
	.p2align 4,,10
	.p2align 3
.L1904:
	movl	CSWTCH.786(,%rcx,4), %r10d
	jmp	.L1892
	.p2align 4,,10
	.p2align 3
.L1905:
	testb	$3, %sil
	jne	.L1893
	imull	$-1030792151, %esi, %ecx
	movl	%ecx, %r8d
	rorl	$2, %r8d
	cmpl	$42949672, %r8d
	ja	.L1894
	rorl	$4, %ecx
	cmpl	$10737418, %ecx
	ja	.L1893
.L1894:
	addl	$1, %r10d
	jmp	.L1893
	.size	hrdbf_write_date, .-hrdbf_write_date
	.p2align 4
	.globl	hrdbf_write_logical
	.type	hrdbf_write_logical, @function
hrdbf_write_logical:
	endbr64
	cmpb	$76, 11(%rsi)
	movl	$3, %eax
	jne	.L1906
	cmpb	$1, %dl
	movzwl	14(%rsi), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rdi,%rdx)
	xorl	%eax, %eax
.L1906:
	ret
	.size	hrdbf_write_logical, .-hrdbf_write_logical
	.p2align 4
	.globl	hrdbf_write_blank
	.type	hrdbf_write_blank, @function
hrdbf_write_blank:
	endbr64
	movzbl	11(%rsi), %eax
	movzwl	14(%rsi), %edx
	cmpb	$67, %al
	je	.L1912
	cmpb	$78, %al
	je	.L1912
	subl	$64, %eax
	cmpb	$20, %al
	ja	.L1920
	movl	$1053269, %ecx
	btq	%rax, %rcx
	jc	.L1919
.L1920:
	movl	$3, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1912:
	subl	$64, %eax
	movl	$32, %ecx
	cmpb	$20, %al
	jbe	.L1919
.L1915:
	movzbl	12(%rsi), %esi
	testl	%esi, %esi
	je	.L1918
	leaq	(%rdi,%rdx), %rax
	subl	$1, %esi
	leaq	1(%rdi,%rdx), %rdx
	addq	%rsi, %rdx
	.p2align 4,,10
	.p2align 3
.L1917:
	movb	%cl, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L1917
.L1918:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1919:
	movzbl	%al, %eax
	movzbl	CSWTCH.789(,%rax,4), %ecx
	jmp	.L1915
	.size	hrdbf_write_blank, .-hrdbf_write_blank
	.p2align 4
	.globl	hrdbf_write_ts
	.type	hrdbf_write_ts, @function
hrdbf_write_ts:
	endbr64
	movzwl	14(%rsi), %eax
	movq	%rdx, %rcx
	shrq	$32, %rcx
	addq	%rax, %rdi
	movzbl	11(%rsi), %eax
	cmpb	$64, %al
	je	.L1934
	movl	$3, %r8d
	cmpb	$84, %al
	jne	.L1929
.L1934:
	movq	%rdi, %rax
	leaq	4(%rdi), %rsi
.L1932:
	movb	%cl, (%rax)
	addq	$1, %rax
	shrq	$8, %rcx
	cmpq	%rsi, %rax
	jne	.L1932
	movl	%edx, 4(%rdi)
	xorl	%r8d, %r8d
.L1929:
	movl	%r8d, %eax
	ret
	.size	hrdbf_write_ts, .-hrdbf_write_ts
	.p2align 4
	.globl	hrdbf_write_double_raw
	.type	hrdbf_write_double_raw, @function
hrdbf_write_double_raw:
	endbr64
	cmpb	$66, 11(%rsi)
	movq	%xmm0, %rdx
	movl	$3, %eax
	jne	.L1939
	cmpb	$8, 12(%rsi)
	jne	.L1939
	movzwl	14(%rsi), %ecx
	xorl	%eax, %eax
	leaq	(%rdi,%rcx), %rsi
	.p2align 4,,10
	.p2align 3
.L1941:
	leal	0(,%rax,8), %ecx
	movq	%rdx, %rdi
	shrq	%cl, %rdi
	movb	%dil, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L1941
	xorl	%eax, %eax
.L1939:
	ret
	.size	hrdbf_write_double_raw, .-hrdbf_write_double_raw
	.p2align 4
	.globl	hrdbf_write_int64_scaled
	.type	hrdbf_write_int64_scaled, @function
hrdbf_write_int64_scaled:
	endbr64
	movq	%rsi, %r9
	movq	%rdi, %r8
	movq	%rdx, %rsi
	movl	$3, %eax
	cmpb	$73, 11(%r9)
	jne	.L1945
	cmpb	$8, 12(%r9)
	jne	.L1945
	movl	$4, %eax
	cmpl	$17, %ecx
	ja	.L1945
	movzbl	13(%r9), %edi
	cmpl	%edi, %ecx
	ja	.L1947
	subl	%ecx, %edi
	je	.L1948
	movabsq	$922337203685477580, %rcx
	movabsq	$1844674407370955160, %r10
	leaq	(%rdx,%rcx), %rdx
	cmpq	%r10, %rdx
	ja	.L1945
	xorl	%eax, %eax
	jmp	.L1949
	.p2align 4,,10
	.p2align 3
.L1954:
	leaq	(%rsi,%rcx), %rdx
	cmpq	%r10, %rdx
	ja	.L1963
.L1949:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%edi, %eax
	jne	.L1954
.L1948:
	movzwl	14(%r9), %edx
	leaq	(%r8,%rdx), %rax
	leaq	8(%r8,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.L1955:
	movb	%sil, (%rax)
	addq	$1, %rax
	shrq	$8, %rsi
	cmpq	%rdx, %rax
	jne	.L1955
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1963:
	movl	$4, %eax
.L1945:
	ret
	.p2align 4,,10
	.p2align 3
.L1947:
	subl	%edi, %ecx
	je	.L1961
	xorl	%eax, %eax
	movl	$1, %edi
	.p2align 4,,10
	.p2align 3
.L1951:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%ecx, %eax
	jne	.L1951
	movq	%rsi, %rax
	cqto
	idivq	%rdi
	movq	%rdx, %rcx
	negq	%rcx
	cmovs	%rdx, %rcx
	addq	%rcx, %rcx
	cmpq	%rcx, %rdi
	jg	.L1950
	sarq	$63, %rsi
	orq	$1, %rsi
	addq	%rsi, %rax
.L1950:
	movzwl	14(%r9), %ecx
	leaq	(%r8,%rcx), %rdx
	leaq	8(%r8,%rcx), %rcx
	.p2align 4,,10
	.p2align 3
.L1953:
	movb	%al, (%rdx)
	addq	$1, %rdx
	shrq	$8, %rax
	cmpq	%rdx, %rcx
	jne	.L1953
	xorl	%eax, %eax
	ret
.L1961:
	movq	%rdx, %rax
	jmp	.L1950
	.size	hrdbf_write_int64_scaled, .-hrdbf_write_int64_scaled
	.p2align 4
	.globl	hrdbf_write_int64_double
	.type	hrdbf_write_int64_double, @function
hrdbf_write_int64_double:
	endbr64
	cmpb	$73, 11(%rsi)
	movl	$3, %eax
	jne	.L1970
	cmpb	$8, 12(%rsi)
	jne	.L1970
	movzbl	13(%rsi), %edx
	testl	%edx, %edx
	je	.L1972
	movsd	.LC0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1973:
	mulsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%edx, %eax
	jne	.L1973
.L1972:
	comisd	.LC69(%rip), %xmm0
	movl	$4, %eax
	ja	.L1970
	movsd	.LC70(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.L1970
	cvttsd2siq	%xmm0, %rdx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rdx, %xmm1
	subsd	%xmm1, %xmm0
	comisd	.LC12(%rip), %xmm0
	jnb	.L1991
	movsd	.LC71(%rip), %xmm1
	comisd	%xmm0, %xmm1
	adcq	$-1, %rdx
.L1976:
	movzwl	14(%rsi), %ecx
	leaq	(%rdi,%rcx), %rax
	leaq	8(%rdi,%rcx), %rcx
	.p2align 4,,10
	.p2align 3
.L1978:
	movb	%dl, (%rax)
	addq	$1, %rax
	shrq	$8, %rdx
	cmpq	%rcx, %rax
	jne	.L1978
	xorl	%eax, %eax
.L1970:
	ret
	.p2align 4,,10
	.p2align 3
.L1991:
	addq	$1, %rdx
	jmp	.L1976
	.size	hrdbf_write_int64_double, .-hrdbf_write_int64_double
	.p2align 4
	.globl	hrdbf_write_int32_scaled
	.type	hrdbf_write_int32_scaled, @function
hrdbf_write_int32_scaled:
	endbr64
	movq	%rsi, %r8
	movq	%rdi, %r9
	movq	%rdx, %rsi
	movl	$3, %eax
	cmpb	$73, 11(%r8)
	jne	.L1992
	cmpb	$4, 12(%r8)
	jne	.L1992
	movzbl	13(%r8), %r10d
	cmpl	$17, %ecx
	ja	.L2010
	cmpb	$17, %r10b
	ja	.L2010
	movzbl	%r10b, %edx
	cmpl	%edx, %ecx
	ja	.L1994
	subl	%ecx, %edx
	je	.L1995
	movabsq	$922337203685477580, %rdi
	movabsq	$1844674407370955160, %r10
	leaq	(%rsi,%rdi), %rax
	cmpq	%r10, %rax
	ja	.L2010
	xorl	%eax, %eax
	jmp	.L1996
	.p2align 4,,10
	.p2align 3
.L2002:
	leaq	(%rsi,%rdi), %rcx
	cmpq	%r10, %rcx
	ja	.L2010
.L1996:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%edx, %eax
	jne	.L2002
.L1995:
	movl	$2147483648, %edx
	movzwl	14(%r8), %eax
	addq	%rsi, %rdx
	shrq	$32, %rdx
	leaq	(%r9,%rax), %rcx
	movl	$4, %eax
	jne	.L1992
	movl	%esi, (%rcx)
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1992:
	ret
	.p2align 4,,10
	.p2align 3
.L2010:
	movl	$4, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1994:
	subl	%edx, %ecx
	je	.L1997
	xorl	%eax, %eax
	movl	$1, %edi
	.p2align 4,,10
	.p2align 3
.L1998:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%ecx, %eax
	jne	.L1998
	movq	%rsi, %rax
	cqto
	idivq	%rdi
	movq	%rax, %r11
	testb	%r10b, %r10b
	je	.L1999
	movq	%rdx, %rcx
	negq	%rcx
	cmovs	%rdx, %rcx
	addq	%rcx, %rcx
	cmpq	%rdi, %rcx
	jl	.L1999
	sarq	$63, %rsi
	orq	$1, %rsi
	addq	%rsi, %r11
.L1999:
	movl	$2147483648, %edx
	movzwl	14(%r8), %eax
	addq	%r11, %rdx
	shrq	$32, %rdx
	leaq	(%r9,%rax), %rcx
	movl	$4, %eax
	jne	.L1992
	movl	%r11d, (%rcx)
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1997:
	movq	%rsi, %r11
	jmp	.L1999
	.size	hrdbf_write_int32_scaled, .-hrdbf_write_int32_scaled
	.p2align 4
	.globl	hrdbf_write_int32_double
	.type	hrdbf_write_int32_double, @function
hrdbf_write_int32_double:
	endbr64
	cmpb	$73, 11(%rsi)
	movl	$3, %eax
	jne	.L2022
	cmpb	$4, 12(%rsi)
	jne	.L2022
	movzbl	13(%rsi), %edx
	testl	%edx, %edx
	je	.L2024
	movsd	.LC0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2025:
	mulsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%edx, %eax
	jne	.L2025
	comisd	.LC72(%rip), %xmm0
	movl	$4, %eax
	ja	.L2022
	movsd	.LC73(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.L2022
	cvttsd2siq	%xmm0, %rcx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rcx, %xmm1
	subsd	%xmm1, %xmm0
	comisd	.LC12(%rip), %xmm0
	jnb	.L2043
	movsd	.LC71(%rip), %xmm1
	comisd	%xmm0, %xmm1
	adcq	$-1, %rcx
.L2027:
	movzwl	14(%rsi), %eax
	movl	$2147483648, %edx
	addq	%rcx, %rdx
	addq	%rax, %rdi
	shrq	$32, %rdx
	movl	$4, %eax
	jne	.L2022
	movl	%ecx, (%rdi)
	xorl	%eax, %eax
.L2022:
	ret
	.p2align 4,,10
	.p2align 3
.L2043:
	addq	$1, %rcx
	jmp	.L2027
	.p2align 4,,10
	.p2align 3
.L2024:
	comisd	.LC72(%rip), %xmm0
	movl	$4, %eax
	ja	.L2022
	movsd	.LC73(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.L2022
	cvttsd2siq	%xmm0, %rcx
	jmp	.L2027
	.size	hrdbf_write_int32_double, .-hrdbf_write_int32_double
	.p2align 4
	.globl	hrdbf_write_memo_ptr
	.type	hrdbf_write_memo_ptr, @function
hrdbf_write_memo_ptr:
	endbr64
	cmpb	$77, 11(%rsi)
	movl	$3, %eax
	jne	.L2044
	cmpb	$10, 12(%rsi)
	jne	.L2044
	movzwl	14(%rsi), %eax
	addq	%rax, %rdi
	movq	%rdi, %rax
	leaq	10(%rdi), %rcx
	.p2align 4,,10
	.p2align 3
.L2046:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L2046
	movl	$10, %ecx
	movl	$3435973837, %r10d
	testl	%edx, %edx
	je	.L2049
	.p2align 4,,10
	.p2align 3
.L2047:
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
	jbe	.L2049
	testl	%r9d, %r9d
	jne	.L2047
.L2049:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2044:
	ret
	.size	hrdbf_write_memo_ptr, .-hrdbf_write_memo_ptr
	.p2align 4
	.globl	hrdbf_write_deleted
	.type	hrdbf_write_deleted, @function
hrdbf_write_deleted:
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
	je	.L2065
	xorl	%edx, %edx
	movq	33000(%rdi), %rdi
	movl	$3, %eax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movb	$0, 33008(%r8)
	movq	$0, 33000(%r8)
	testq	%rax, %rax
	js	.L2077
.L2065:
	xorl	%r9d, %r9d
.L2064:
	cmpb	$0, 33024(%r8)
	je	.L2066
	xorl	%edx, %edx
	movq	33016(%r8), %rdi
	movl	$3, %eax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	movl	$7, %eax
	movb	$0, 33024(%r8)
	movq	$0, 33016(%r8)
	cmovs	%eax, %r9d
.L2066:
	movq	32976(%r8), %rdi
	testq	%rdi, %rdi
	je	.L2067
	movq	32984(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2070
	movq	$0, 32976(%r8)
	movq	$0, 32984(%r8)
.L2067:
	movq	32960(%r8), %rdi
	testq	%rdi, %rdi
	je	.L2062
	movq	32968(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2070
	movq	$0, 32960(%r8)
	movq	$0, 32968(%r8)
.L2062:
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2077:
	movl	$7, %r9d
	jmp	.L2064
	.p2align 4,,10
	.p2align 3
.L2070:
	movl	$7, %r9d
	movl	%r9d, %eax
	ret
	.size	hrdbf_file_close, .-hrdbf_file_close
	.section	.rodata.str1.8
	.align 8
.LC74:
	.string	"OS open failed (missing file, permission or sharing conflict)"
	.section	.rodata.str1.1
.LC75:
	.string	"OS seek failed"
.LC76:
	.string	"file size "
.LC77:
	.string	" exceeds the 1 GiB limit"
	.section	.rodata.str1.8
	.align 8
.LC78:
	.string	"out of memory snapshotting the file"
	.section	.rodata.str1.1
.LC79:
	.string	"OS read failed"
	.section	.rodata.str1.8
	.align 8
.LC80:
	.string	"file changed size while being read"
	.text
	.p2align 4
	.type	hrdbf_file_open.part.0, @function
hrdbf_file_open.part.0:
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
.L2079:
	movq	%r8, %rax
	movq	%r13, %rsi
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r12
	cmpq	$-4, %rax
	je	.L2079
	testq	%rax, %rax
	js	.L2118
	movl	$8, %r8d
	xorl	%ebx, %ebx
	movl	$2, %edx
	movq	%r12, %rdi
	movq	%r8, %rax
	movq	%rbx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$.LC75, %esi
	movq	%rax, %r15
	movq	%rax, %rdx
	testq	%rax, %rax
	js	.L2116
	cmpq	$32, %rax
	jle	.L2119
	cmpq	$1073741824, %rax
	jg	.L2120
	movq	%r8, %rax
	movq	%rbx, %rsi
	movq	%rbx, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2121
	movq	%r15, 32968(%rbp)
	xorl	%r9d, %r9d
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movl	$34, %r10d
	movl	$9, %eax
	movl	$3, %edx
	movq	$-1, %r8
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4095, %rax
	jb	.L2088
	movq	$0, 32960(%rbp)
.L2089:
	movq	$0, 32968(%rbp)
	movq	%rbp, %rdi
	movl	$.LC78, %esi
	call	fset
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$8, %r10d
	testq	%rax, %rax
	js	.L2117
	.p2align 4,,10
	.p2align 3
.L2083:
	movq	%rbp, %rdi
	call	hrdbf_file_close
	testl	%eax, %eax
	cmovne	%eax, %r10d
.L2078:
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
.L2125:
	movq	%rax, %rdx
	movl	$.LC79, %esi
.L2116:
	movq	%rbp, %rdi
	call	ferr
.L2115:
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%rbx, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %r10d
	jmp	.L2083
	.p2align 4,,10
	.p2align 3
.L2088:
	movq	%rax, 32960(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.L2089
	movq	32968(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%ebx, %ebx
	testq	%rdx, %rdx
	jne	.L2090
	.p2align 4,,10
	.p2align 3
.L2091:
	leaq	15(%rsp), %rsi
	xorl	%r8d, %r8d
	movl	$1, %edx
	.p2align 4,,10
	.p2align 3
.L2094:
	movq	%r8, %rax
	movq	%r12, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L2094
	testq	%rax, %rax
	jne	.L2122
	movq	32960(%rbp), %rsi
	cmpb	$-125, (%rsi)
	je	.L2123
.L2096:
	movq	32976(%rbp), %rcx
	movq	32968(%rbp), %rdx
	movq	%rbp, %rdi
	movq	32984(%rbp), %r8
	call	hrdbf_open_memo
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L2097
	movl	32992(%rbp), %eax
	testl	%eax, %eax
	jne	.L2124
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L2078
	.p2align 4,,10
	.p2align 3
.L2117:
	movl	$7, %r10d
	jmp	.L2083
	.p2align 4,,10
	.p2align 3
.L2126:
	movq	32960(%rbp), %rsi
.L2090:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%rbx, %rax
	movq	%r12, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L2092
	testq	%rax, %rax
	jle	.L2125
	addq	%rax, %r8
.L2092:
	movq	32968(%rbp), %rdx
	cmpq	%r8, %rdx
	ja	.L2126
	jmp	.L2091
	.p2align 4,,10
	.p2align 3
.L2120:
	movq	%rbp, %rdi
	movl	$.LC76, %esi
	call	fset
	movq	%r15, %rsi
	movq	%rbp, %rdi
	call	fdec
	movq	%rbp, %rdi
	movl	$.LC77, %esi
	call	fcat
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%rbx, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$4, %r10d
	testq	%rax, %rax
	jns	.L2083
	jmp	.L2117
	.p2align 4,,10
	.p2align 3
.L2119:
	movq	%rbp, %rdi
	movl	$.LC15, %esi
	call	fset
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%rbx, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$1, %r10d
	testq	%rax, %rax
	jns	.L2083
	jmp	.L2117
.L2118:
	movq	%rax, %rdx
	movl	$.LC74, %esi
	movq	%rbp, %rdi
	call	ferr
	movl	$7, %r10d
	jmp	.L2078
.L2123:
	movl	%r14d, %edx
	movq	%r13, %rsi
	movq	%rbp, %rdi
	call	load_memo
	movl	%eax, %r10d
	testl	%eax, %eax
	je	.L2127
.L2097:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L2083
	jmp	.L2117
.L2121:
	movl	$.LC75, %esi
	movq	%rbp, %rdi
	call	fset
	jmp	.L2115
.L2122:
	movq	%rbp, %rdi
	movl	$.LC80, %esi
	call	fset
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%r8, %rsi
	movq	%r8, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L2117
.L2127:
	movq	32960(%rbp), %rsi
	jmp	.L2096
.L2124:
	movq	%r12, 33000(%rbp)
	movb	$1, 33008(%rbp)
	jmp	.L2078
	.size	hrdbf_file_open.part.0, .-hrdbf_file_open.part.0
	.p2align 4
	.type	hrdbf_app_exit, @function
hrdbf_app_exit:
	pushq	%rbx
	movl	$hrdbf_wa_tab, %r10d
	movl	$11, %ebx
	.p2align 4,,10
	.p2align 3
.L2135:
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
	je	.L2130
	movq	33248(%r10), %rsi
	movq	%rbx, %rax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2130
	movq	$0, 33232(%r10)
	movq	$0, 33248(%r10)
.L2130:
	movq	33240(%r10), %rdi
	testq	%rdi, %rdi
	je	.L2133
	movq	33256(%r10), %rsi
	movq	%rbx, %rax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2133
	movq	$0, 33240(%r10)
	movq	$0, 33256(%r10)
.L2133:
	movq	%r10, %rdi
	addq	$41576, %r10
	call	hrdbf_file_close
	cmpq	$hrdbf_wa_tab+332608, %r10
	jne	.L2135
	xorl	%edx, %edx
	movl	$60, %eax
	movl	$1, %edi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	.size	hrdbf_app_exit, .-hrdbf_app_exit
	.p2align 4
	.type	hrdbf_app_fail, @function
hrdbf_app_fail:
	xorl	%edx, %edx
	cmpb	$0, (%rdi)
	movq	%rdi, %rsi
	je	.L2139
	.p2align 4,,10
	.p2align 3
.L2140:
	addq	$1, %rdx
	cmpb	$0, (%rsi,%rdx)
	jne	.L2140
.L2139:
	movl	$1, %eax
	movl	$2, %edi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	call	hrdbf_app_exit
	.size	hrdbf_app_fail, .-hrdbf_app_fail
	.section	.rodata.str1.1
.LC81:
	.string	"hbc: DBF no workarea is open\n"
	.section	.rodata.str1.8
	.align 8
.LC82:
	.string	"hbc: DBF field decoding failed\n"
	.align 8
.LC83:
	.string	"hbc: DBF field string allocation failed\n"
	.align 8
.LC84:
	.string	"hbc: DBF memo string allocation failed\n"
	.text
	.p2align 4
	.type	hrdbf_app_get_ord, @function
hrdbf_app_get_ord:
	pushq	%rbx
	subq	$336, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L2167
	testq	%rdi, %rdi
	jle	.L2145
	leaq	hrdbf_wa_tab(%rax), %r8
	movzwl	36(%r8), %eax
	cmpq	%rdi, %rax
	jge	.L2146
.L2145:
	movl	$1, %eax
	xorl	%edx, %edx
.L2147:
	addq	$336, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L2146:
	movq	%rsi, %rbx
	movq	%rsp, %rdx
	movl	%edi, %esi
	movq	%r8, %rdi
	call	hrdbf_get
	testl	%eax, %eax
	jne	.L2168
	movzbl	(%rsp), %ecx
	cmpb	$67, %cl
	je	.L2169
	cmpb	$77, %cl
	je	.L2170
	cmpb	$66, %cl
	je	.L2171
	subl	$61, %ecx
	cmpb	$23, %cl
	ja	.L2160
	movl	$1, %eax
	salq	%cl, %rax
	testl	$135712, %eax
	jne	.L2159
	testl	$8388617, %eax
	jne	.L2161
	cmpb	$7, %cl
	je	.L2172
.L2160:
	movzbl	56(%rsp), %edx
	movl	$3, %eax
	jmp	.L2147
	.p2align 4,,10
	.p2align 3
.L2170:
	movq	8(%rsp), %rdi
	leaq	80(%rsp), %rax
	movb	$0, 80(%rsp)
	movq	64(%rsp), %rsi
	testq	%rdi, %rdi
	cmove	%rax, %rdi
	call	*%rbx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.L2173
.L2157:
	addq	$336, %rsp
	movl	$4, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L2169:
	movq	8(%rsp), %rdi
	movzbl	1(%rsp), %esi
	testq	%rdi, %rdi
	je	.L2174
.L2150:
	call	*%rbx
	movq	%rax, %rdx
	testq	%rax, %rax
	jne	.L2157
	movl	$.LC83, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2171:
	cmpb	$0, 24(%rsp)
	jne	.L2175
.L2159:
	movzbl	2(%rsp), %eax
	movzbl	1(%rsp), %edx
	salq	$8, %rax
	salq	$16, %rdx
	orq	%rdx, %rax
	movq	16(%rsp), %rdx
	orq	$12, %rax
	jmp	.L2147
	.p2align 4,,10
	.p2align 3
.L2175:
	movzbl	2(%rsp), %eax
	movq	32(%rsp), %rdx
	salq	$8, %rax
	orq	$5, %rax
	jmp	.L2147
	.p2align 4,,10
	.p2align 3
.L2174:
	leaq	80(%rsp), %rax
	leaq	(%rax,%rsi), %rdx
	testq	%rsi, %rsi
	je	.L2153
	.p2align 4,,10
	.p2align 3
.L2152:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L2152
.L2153:
	leaq	80(%rsp), %rdi
	jmp	.L2150
	.p2align 4,,10
	.p2align 3
.L2161:
	movq	48(%rsp), %rdx
	movl	$17, %eax
	jmp	.L2147
.L2172:
	movl	40(%rsp), %edx
	movl	$11, %eax
	jmp	.L2147
.L2167:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
.L2168:
	movl	$.LC82, %edi
	call	hrdbf_app_fail
.L2173:
	movl	$.LC84, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_get_ord, .-hrdbf_app_get_ord
	.section	.rodata.str1.1
.LC85:
	.string	"\n"
	.text
	.p2align 4
	.type	hrdbf_app_field_missing, @function
hrdbf_app_field_missing:
	pushq	%rbx
	movl	$1, %ebx
	movq	%rdi, %r8
	movq	%rsi, %r9
	movl	$2, %edi
	movq	%rbx, %rax
	movl	$hrdbf_app_pre_field, %esi
	movl	$43, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rbx, %rax
	movq	%r8, %rsi
	movq	%r9, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$.LC85, %esi
	movq	%rbx, %rax
	movq	%rbx, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$41576, %r10, %r10
	leaq	hrdbf_wa_tab+33192(%r10), %rdi
	call	hrntx_file_close
	leaq	hrdbf_wa_tab(%r10), %rdi
	call	hrdbf_file_close
	xorl	%edx, %edx
	movl	$60, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	.size	hrdbf_app_field_missing, .-hrdbf_app_field_missing
	.section	.rodata.str1.1
.LC86:
	.string	"table format not supported"
	.section	.rodata.str1.8
	.align 8
.LC87:
	.string	"hbc: DBF filename length outside supported range\n"
	.align 8
.LC88:
	.string	"hbc: DBF filename contains NUL\n"
	.section	.rodata.str1.1
.LC89:
	.string	"hbc: DBF index close failed\n"
	.section	.rodata.str1.8
	.align 8
.LC90:
	.string	"hbc: DBF open mode outside supported range\n"
	.align 8
.LC91:
	.string	"hbc: DBF alias longer than 63 characters\n"
	.align 8
.LC92:
	.string	"hbc: DBF alias already in use by another open workarea\n"
	.section	.rodata.str1.1
.LC93:
	.string	"hbc: DBF open rejected: "
	.section	.rodata.str1.8
	.align 8
.LC94:
	.string	"hbc: DBF only 8 workareas are supported (USE NEW with all of them open)\n"
	.text
	.p2align 4
	.type	hrdbf_app_open_impl, @function
hrdbf_app_open_impl:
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
	je	.L2179
	movl	$hrdbf_wa_tab+40, %ecx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2181:
	cmpb	$0, (%rcx)
	je	.L2180
	addl	$1, %eax
	addq	$41576, %rcx
	cmpl	$8, %eax
	jne	.L2181
	movl	$.LC94, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2180:
	movl	%eax, hrdbf_wa_cur(%rip)
.L2179:
	leaq	-1(%rsi), %rax
	cmpq	$4094, %rax
	ja	.L2264
	xorl	%r10d, %r10d
	jmp	.L2183
	.p2align 4,,10
	.p2align 3
.L2231:
	movq	%rbx, %r10
.L2183:
	movzbl	0(%rbp,%r10), %eax
	testb	%al, %al
	je	.L2265
	leaq	1(%r10), %rbx
	movb	%al, 96(%rsp,%r10)
	leaq	96(%rsp), %r13
	cmpq	%rbx, %rsi
	jne	.L2231
	movl	hrdbf_wa_cur(%rip), %r15d
	movq	%r9, 24(%rsp)
	movq	%r8, 16(%rsp)
	imulq	$41576, %r15, %r14
	movq	%r11, 8(%rsp)
	movb	$0, 96(%rsp,%rsi)
	leaq	hrdbf_wa_tab+33192(%r14), %rdi
	call	hrntx_file_close
	movq	8(%rsp), %r11
	movq	16(%rsp), %r8
	testl	%eax, %eax
	movq	24(%rsp), %r9
	jne	.L2266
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
	ja	.L2267
	sete	%al
	xorl	%ecx, %ecx
	movzbl	%al, %eax
	movl	%eax, 41500(%rdi)
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2188:
	movzbl	0(%rbp,%rax), %esi
	movq	%rax, %rdx
	addq	$1, %rax
	cmpb	$47, %sil
	cmove	%rax, %rcx
	cmpq	%rdx, %r10
	jne	.L2188
	cmpq	%rbx, %rcx
	jnb	.L2189
	movq	%rcx, %rax
	jmp	.L2191
	.p2align 4,,10
	.p2align 3
.L2232:
	movq	%rdx, %rax
.L2191:
	cmpb	$46, 0(%rbp,%rax)
	leaq	1(%rax), %rdx
	cmove	%rax, %rbx
	cmpq	%r10, %rax
	jne	.L2232
	imulq	$41576, %r15, %rax
	movq	%rbx, hrdbf_wa_tab+37392(%rax)
	testq	%rbx, %rbx
	je	.L2192
.L2229:
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.L2194:
	movzbl	0(%rbp,%rdx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %esi
	cmpb	$26, %r10b
	cmovb	%esi, %eax
	movb	%al, hrdbf_wa_tab+33292(%r14,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	ja	.L2194
	testq	%r9, %r9
	je	.L2268
.L2195:
	xorl	%eax, %eax
	leaq	31(%rsp), %rsi
	testq	%r12, %r12
	jne	.L2198
	jmp	.L2196
	.p2align 4,,10
	.p2align 3
.L2200:
	cmpq	$63, %rax
	je	.L2201
.L2198:
	movzbl	(%r9,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r10b
	cmovb	%ecx, %edx
	movb	%dl, (%rsi,%rax)
	cmpq	%rax, %r12
	jne	.L2200
.L2196:
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	jmp	.L2208
	.p2align 4,,10
	.p2align 3
.L2204:
	addq	$1, %rcx
	addq	$41576, %rdx
	cmpq	$8, %rcx
	je	.L2269
.L2208:
	cmpq	%rcx, %r15
	je	.L2204
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.L2204
	cmpq	%r12, hrdbf_wa_tab+41568(%rdx)
	jne	.L2204
	testq	%r12, %r12
	je	.L2205
	xorl	%eax, %eax
	leaq	32(%rsp), %rsi
	jmp	.L2207
	.p2align 4,,10
	.p2align 3
.L2270:
	addq	$1, %rax
	cmpq	%rax, %r12
	je	.L2205
.L2207:
	movzbl	(%rsi,%rax), %r11d
	cmpb	%r11b, hrdbf_wa_tab+41504(%rax,%rdx)
	je	.L2270
	cmpq	%rax, %r12
	jne	.L2204
.L2205:
	movl	$.LC92, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2269:
	xorl	%eax, %eax
	leaq	32(%rsp), %rsi
	testq	%r12, %r12
	je	.L2212
	.p2align 4,,10
	.p2align 3
.L2209:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, hrdbf_wa_tab+41504(%r14,%rax)
	addq	$1, %rax
	cmpq	%rax, %r12
	jne	.L2209
.L2212:
	imulq	$41576, %r15, %rbp
	movq	%rdi, 8(%rsp)
	movl	%r8d, %r10d
	addq	$hrdbf_wa_tab, %rbp
	movq	%r12, 41568(%rbp)
	movb	$0, 33025(%rbp)
	call	hrdbf_file_close
	movq	8(%rsp), %rdi
	testl	%eax, %eax
	jne	.L2210
	movl	%r10d, %edx
	movq	%r13, %rsi
	call	hrdbf_file_open.part.0
	testl	%eax, %eax
	jne	.L2210
	movl	33288(%rbp), %ecx
	testl	%ecx, %ecx
	je	.L2178
	leaq	4(%rbx), %rax
	cmpq	$4095, %rax
	jbe	.L2271
.L2178:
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
.L2268:
	cmpq	%rbx, %rcx
	jnb	.L2233
	movq	%rbx, %r12
	leaq	31(%rsp), %rsi
	leaq	0(%rbp,%rcx), %r10
	xorl	%eax, %eax
	subq	%rcx, %r12
	jmp	.L2197
	.p2align 4,,10
	.p2align 3
.L2203:
	cmpq	$63, %rax
	je	.L2201
.L2197:
	movzbl	(%r10,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r9d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r9b
	cmovb	%ecx, %edx
	movb	%dl, (%rsi,%rax)
	cmpq	%r12, %rax
	jne	.L2203
	jmp	.L2196
	.p2align 4,,10
	.p2align 3
.L2201:
	movl	$.LC91, %edi
	call	hrdbf_app_fail
.L2271:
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
.L2223:
	movq	%r9, %rax
	movq	%r13, %rsi
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.L2223
	cmpq	$-2, %rax
	je	.L2178
	cmpq	$-20, %rax
	je	.L2178
	testq	%rax, %rax
	js	.L2224
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2224:
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$41576, %rbp, %rax
	movl	hrdbf_wa_tab+41500(%rax), %edx
	leaq	hrdbf_wa_tab(%rax), %r12
	testl	%edx, %edx
	je	.L2225
	movl	$4, 41496(%r12)
	jmp	.L2178
.L2192:
	testq	%r9, %r9
	jne	.L2195
.L2233:
	xorl	%r12d, %r12d
	jmp	.L2196
.L2189:
	imulq	$41576, %r15, %rax
	movq	%rbx, hrdbf_wa_tab+37392(%rax)
	jmp	.L2229
.L2225:
	leaq	hrdbf_wa_tab+33192(%rax), %r10
	movq	%r10, %rdi
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L2226
	movl	$1, %ecx
	movq	%r12, %rdx
	movq	%r13, %rsi
	movq	%r10, %rdi
	call	hrntx_file_open.part.0
	movl	hrdbf_wa_cur(%rip), %ebp
	testl	%eax, %eax
	jne	.L2226
	movl	hrdbf_wa_cur(%rip), %ecx
	addq	$5, %rbx
	xorl	%eax, %eax
	imulq	$41576, %rcx, %rcx
	movl	$1, hrdbf_wa_tab+41496(%rcx)
.L2228:
	movzbl	0(%r13,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37400(%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.L2228
	jmp	.L2178
.L2226:
	imulq	$41576, %rbp, %rbp
	movl	$3, hrdbf_wa_tab+41496(%rbp)
	jmp	.L2178
.L2265:
	movl	$.LC88, %edi
	call	hrdbf_app_fail
.L2264:
	movl	$.LC87, %edi
	call	hrdbf_app_fail
.L2210:
	imulq	$41576, %r15, %r15
	leaq	hrdbf_wa_tab+32800(%r14), %r8
	cmpb	$0, hrdbf_wa_tab+33025(%r15)
	je	.L2215
	leaq	hrdbf_wa_tab+33025(%r14), %r8
.L2215:
	cmpb	$0, (%r8)
	jne	.L2216
	subl	$2, %eax
	movl	$.LC86, %r8d
	cmpl	$6, %eax
	ja	.L2216
	movq	CSWTCH.831(,%rax,8), %r8
.L2216:
	xorl	%edx, %edx
.L2217:
	addq	$1, %rdx
	cmpb	$0, .LC93(%rdx)
	jne	.L2217
	movl	$1, %eax
	movl	$2, %edi
	movl	$.LC93, %esi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	xorl	%edx, %edx
	cmpb	$0, (%r8)
	je	.L2218
.L2219:
	addq	$1, %rdx
	cmpb	$0, (%r8,%rdx)
	jne	.L2219
.L2218:
	movl	$1, %r9d
	movl	$2, %edi
	movq	%r8, %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$.LC85, %esi
	movq	%r9, %rax
	movq	%r9, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	call	hrdbf_app_exit
.L2267:
	movl	$.LC90, %edi
	call	hrdbf_app_fail
.L2266:
	movl	$.LC89, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_open_impl, .-hrdbf_app_open_impl
	.p2align 4
	.globl	hrdbf_file_open
	.type	hrdbf_file_open, @function
hrdbf_file_open:
	endbr64
	pushq	%r12
	movq	%rdi, %r10
	movl	%edx, %r12d
	pushq	%rbp
	movq	%rsi, %rbp
	subq	$8, %rsp
	movb	$0, 33025(%rdi)
	call	hrdbf_file_close
	testl	%eax, %eax
	jne	.L2272
	addq	$8, %rsp
	movl	%r12d, %edx
	movq	%rbp, %rsi
	movq	%r10, %rdi
	popq	%rbp
	popq	%r12
	jmp	hrdbf_file_open.part.0
	.p2align 4,,10
	.p2align 3
.L2272:
	addq	$8, %rsp
	popq	%rbp
	popq	%r12
	ret
	.size	hrdbf_file_open, .-hrdbf_file_open
	.p2align 4
	.globl	hrdbf_file_write_record
	.type	hrdbf_file_write_record, @function
hrdbf_file_write_record:
	endbr64
	movl	32992(%rdi), %edx
	movq	%rdi, %r8
	movl	$6, %eax
	testl	%edx, %edx
	je	.L2275
	cmpb	$0, 33008(%rdi)
	je	.L2275
	cmpb	$0, 40(%rdi)
	je	.L2275
	movl	$1, %eax
	testq	%rsi, %rsi
	je	.L2275
	movl	16(%rdi), %edx
	cmpq	%rsi, %rdx
	jb	.L2275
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
	je	.L2279
	.p2align 4,,10
	.p2align 3
.L2277:
	movq	33000(%r8), %rdi
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L2277
	testq	%rax, %rax
	jle	.L2285
	cmpq	%rdx, %rax
	ja	.L2285
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L2277
.L2279:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2285:
	movl	$7, %eax
.L2275:
	ret
	.size	hrdbf_file_write_record, .-hrdbf_file_write_record
	.p2align 4
	.globl	hrdbf_file_append
	.type	hrdbf_file_append, @function
hrdbf_file_append:
	endbr64
	movl	32992(%rdi), %eax
	testl	%eax, %eax
	je	.L2294
	cmpb	$0, 33008(%rdi)
	je	.L2294
	cmpb	$0, 40(%rdi)
	je	.L2294
	jmp	hrdbf_file_append.part.0
	.p2align 4,,10
	.p2align 3
.L2294:
	movl	$6, %eax
	ret
	.size	hrdbf_file_append, .-hrdbf_file_append
	.p2align 4
	.globl	hrdbf_file_write_memo
	.type	hrdbf_file_write_memo, @function
hrdbf_file_write_memo:
	endbr64
	movl	32992(%rdi), %eax
	testl	%eax, %eax
	je	.L2299
	cmpb	$0, 33024(%rdi)
	je	.L2299
	cmpb	$0, 40(%rdi)
	je	.L2299
	jmp	hrdbf_file_write_memo.part.0
	.p2align 4,,10
	.p2align 3
.L2299:
	movl	$6, %eax
	ret
	.size	hrdbf_file_write_memo, .-hrdbf_file_write_memo
	.p2align 4
	.globl	hrntx_close
	.type	hrntx_close, @function
hrntx_close:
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
	jle	.L2401
	testl	%r10d, %r10d
	je	.L2309
	movq	(%rdi), %r14
	movq	16(%rdi), %r13
	xorl	%r8d, %r8d
	.p2align 4,,10
	.p2align 3
.L2314:
	movl	%r10d, %edi
	subl	%r8d, %edi
	shrl	%edi
	leal	(%rdi,%r8), %eax
	movl	4(%r13,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.L2344
	xorl	%eax, %eax
	addq	%r14, %rcx
	jmp	.L2313
	.p2align 4,,10
	.p2align 3
.L2311:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2344
.L2313:
	movzbl	(%rsi,%rax), %r15d
	cmpb	%r15b, (%rcx,%rax)
	je	.L2311
	jb	.L2344
	leal	1(%rdi), %r8d
.L2310:
	cmpl	%r10d, %r8d
	jb	.L2314
	cmpl	%r12d, %r8d
	jnb	.L2334
	movl	%r8d, %eax
	leaq	0(%r13,%rax,8), %rax
.L2317:
	movl	4(%rax), %ecx
	testq	%rdx, %rdx
	je	.L2319
	xorl	%eax, %eax
	addq	%r14, %rcx
	jmp	.L2320
	.p2align 4,,10
	.p2align 3
.L2402:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2319
.L2320:
	movzbl	(%rsi,%rax), %edi
	cmpb	%dil, (%rcx,%rax)
	je	.L2402
.L2334:
	testl	%ebx, %ebx
	je	.L2305
	testl	%ebp, %ebp
	jne	.L2403
	movl	%r8d, %r12d
.L2305:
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
.L2344:
	movl	%edi, %r10d
	jmp	.L2310
.L2401:
	testl	%r10d, %r10d
	je	.L2404
	movq	(%rdi), %r14
	movq	16(%rdi), %r13
	xorl	%r8d, %r8d
	.p2align 4,,10
	.p2align 3
.L2331:
	movl	%r10d, %edi
	subl	%r8d, %edi
	shrl	%edi
	leal	(%rdi,%r8), %eax
	movl	4(%r13,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.L2348
	xorl	%eax, %eax
	addq	%r14, %rcx
	jmp	.L2330
	.p2align 4,,10
	.p2align 3
.L2328:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2348
.L2330:
	movzbl	(%rsi,%rax), %r15d
	cmpb	%r15b, (%rcx,%rax)
	je	.L2328
	jnb	.L2348
	leal	1(%rdi), %r8d
.L2327:
	cmpl	%r10d, %r8d
	jb	.L2331
	cmpl	%r12d, %r8d
	jnb	.L2334
	movl	%r8d, %eax
	leaq	0(%r13,%rax,8), %rax
.L2333:
	movl	4(%rax), %ecx
	testq	%rdx, %rdx
	je	.L2335
	xorl	%eax, %eax
	addq	%r14, %rcx
	jmp	.L2336
	.p2align 4,,10
	.p2align 3
.L2405:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2335
.L2336:
	movzbl	(%rsi,%rax), %edi
	cmpb	%dil, (%rcx,%rax)
	je	.L2405
	jmp	.L2334
	.p2align 4,,10
	.p2align 3
.L2348:
	movl	%edi, %r10d
	jmp	.L2327
.L2403:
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
.L2319:
	movl	$1, (%r9)
	movl	%r8d, %r12d
	testl	%ebp, %ebp
	je	.L2305
	movl	24(%r11), %r9d
	cmpl	%r8d, %r9d
	jbe	.L2337
	.p2align 4,,10
	.p2align 3
.L2326:
	movl	%r9d, %edi
	subl	%r8d, %edi
	shrl	%edi
	leal	(%rdi,%r8), %eax
	movl	4(%r13,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.L2322
	xorl	%eax, %eax
	addq	%r14, %rcx
	jmp	.L2325
	.p2align 4,,10
	.p2align 3
.L2323:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2322
.L2325:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, (%rcx,%rax)
	je	.L2323
	jnb	.L2322
	movl	%edi, %r9d
.L2324:
	cmpl	%r9d, %r8d
	jb	.L2326
.L2337:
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
.L2322:
	leal	1(%rdi), %r8d
	jmp	.L2324
.L2335:
	movl	$1, (%r9)
	movl	%r8d, %r12d
	testl	%ebp, %ebp
	je	.L2305
	movl	24(%r11), %r9d
	.p2align 4,,10
	.p2align 3
.L2396:
	cmpl	%r9d, %r8d
	jnb	.L2337
	movl	%r9d, %edi
	subl	%r8d, %edi
	shrl	%edi
	leal	(%rdi,%r8), %eax
	movl	4(%r13,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.L2338
	xorl	%eax, %eax
	addq	%r14, %rcx
	jmp	.L2341
	.p2align 4,,10
	.p2align 3
.L2339:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2338
.L2341:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, (%rcx,%rax)
	je	.L2339
	jb	.L2338
	movl	%edi, %r9d
	jmp	.L2396
.L2338:
	leal	1(%rdi), %r8d
	jmp	.L2396
.L2309:
	testl	%r12d, %r12d
	je	.L2305
	movq	16(%rdi), %r13
	movq	(%rdi), %r14
	xorl	%r8d, %r8d
	movq	%r13, %rax
	jmp	.L2317
.L2404:
	testl	%r12d, %r12d
	je	.L2305
	movq	16(%rdi), %r13
	movq	(%rdi), %r14
	xorl	%r8d, %r8d
	movq	%r13, %rax
	jmp	.L2333
	.size	hrntx_seek, .-hrntx_seek
	.p2align 4
	.globl	hrntx_build
	.type	hrntx_build, @function
hrntx_build:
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
	je	.L2410
	movq	%rsi, %r13
	testq	%rsi, %rsi
	je	.L2410
	cmpb	$0, 40(%rcx)
	movq	%rcx, %r14
	je	.L2410
	cmpw	$0, 16(%rsp)
	je	.L2410
	movq	%r8, %rbp
	testq	%r8, %r8
	je	.L2410
	movl	%edx, %ecx
	movq	%rcx, %rdx
	movq	%rcx, 32(%rsp)
	salq	$4, %rdx
	cmpq	%r9, %rdx
	ja	.L2410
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
	jne	.L2449
	testb	%cl, %cl
	jne	.L2410
.L2449:
	movzwl	18(%r13), %edi
	movw	%di, 108(%rsp)
	testw	%di, %di
	je	.L2410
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
	ja	.L2410
	movq	%rsi, %rax
	addq	$1, %rax
	movq	%rax, 48(%rsp)
	movq	32(%rsp), %rax
	cmpq	%rsi, %rax
	ja	.L2412
	testq	%rax, %rax
	je	.L2479
.L2413:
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
	jmp	.L2419
	.p2align 4,,10
	.p2align 3
.L2415:
	addq	$1, %rbx
	movq	%rdx, 8(%r14)
	movq	%r8, %r13
	addq	$16, %r14
	cmpq	%rbx, %r12
	jbe	.L2480
.L2419:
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
	je	.L2415
	movl	(%rdx), %edi
	movl	4(%rdx), %esi
	movl	%edi, %eax
	orl	%esi, %eax
	je	.L2481
	movq	%r13, %rdx
	movq	%r9, 24(%rsp)
	movq	%r8, 8(%rsp)
	call	hrntx_ts_key.part.0
	movq	24(%rsp), %r9
	movq	8(%rsp), %r8
.L2418:
	movq	%r13, %rdx
	jmp	.L2415
.L2412:
	movq	56(%rsp), %rdi
	movq	%rdi, %rax
	imulq	%rdi, %rax
	cmpq	%rax, 32(%rsp)
	jbe	.L2413
	.p2align 4,,10
	.p2align 3
.L2410:
	xorl	%eax, %eax
.L2406:
	addq	$136, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L2480:
	cmpq	$1, 32(%rsp)
	movq	40(%rsp), %rbx
	movq	64(%rsp), %r12
	movq	72(%rsp), %r13
	movq	80(%rsp), %r15
	movq	88(%rsp), %rbp
	jbe	.L2444
	movq	%r12, 24(%rsp)
	movl	32(%r15), %r10d
	leaq	16(%rbp), %r9
	movl	$1, %ecx
	movq	32(%rsp), %r11
	.p2align 4,,10
	.p2align 3
.L2431:
	movl	(%r9), %r8d
	movq	8(%r9), %rdx
	movq	%r9, %r12
	testl	%r10d, %r10d
	je	.L2422
	.p2align 4,,10
	.p2align 3
.L2421:
	movl	-16(%r12), %r14d
	movq	-8(%r12), %rsi
	movq	%r12, %rdi
	xorl	%eax, %eax
	movl	%r14d, 8(%rsp)
	.p2align 4,,10
	.p2align 3
.L2427:
	movzbl	(%rsi,%rax), %r14d
	cmpb	%r14b, (%rdx,%rax)
	jne	.L2482
	addq	$1, %rax
	cmpq	%rax, %rbx
	ja	.L2427
	movl	8(%rsp), %r14d
	cmpl	%r8d, %r14d
	jbe	.L2425
.L2426:
	movdqu	-16(%r12), %xmm0
	subq	$16, %r12
	movups	%xmm0, 16(%r12)
	cmpq	%rbp, %r12
	jne	.L2421
	jmp	.L2423
	.p2align 4,,10
	.p2align 3
.L2422:
	movl	-16(%r12), %r14d
	movq	-8(%r12), %rsi
	movq	%r12, %rdi
	xorl	%eax, %eax
	movl	%r14d, 8(%rsp)
	.p2align 4,,10
	.p2align 3
.L2430:
	movzbl	(%rsi,%rax), %r14d
	cmpb	%r14b, (%rdx,%rax)
	jne	.L2483
	addq	$1, %rax
	cmpq	%rax, %rbx
	ja	.L2430
	movl	8(%rsp), %r14d
	cmpl	%r8d, %r14d
	jbe	.L2425
.L2429:
	movdqu	-16(%r12), %xmm1
	subq	$16, %r12
	movups	%xmm1, 16(%r12)
	cmpq	%r12, %rbp
	jne	.L2422
.L2423:
	movq	%rbp, %rdi
	.p2align 4,,10
	.p2align 3
.L2425:
	addq	$1, %rcx
	movl	%r8d, (%rdi)
	addq	$16, %r9
	movq	%rdx, 8(%rdi)
	cmpq	%rcx, %r11
	jne	.L2431
	movq	24(%rsp), %r12
.L2444:
	movq	32(%rsp), %rax
	movq	56(%rsp), %rcx
	xorl	%edx, %edx
	leaq	1(%rax,%rcx), %rax
	divq	48(%rsp)
	movq	%rax, 64(%rsp)
	cmpq	%rcx, %rax
	ja	.L2410
	cmpq	$1, %rax
	jbe	.L2414
	movl	32(%r15), %esi
	testl	%esi, %esi
	jne	.L2410
.L2414:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2433:
	movzbl	0(%r13,%rax), %edx
	movb	%dl, (%r12,%rax)
	addq	$1, %rax
	cmpq	$1024, %rax
	jne	.L2433
	movq	64(%rsp), %rax
	testq	%rax, %rax
	je	.L2434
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
.L2437:
	movq	80(%rsp), %rcx
	cmpq	%rcx, 24(%rsp)
	je	.L2484
	movzbl	108(%rsp), %eax
	movzwl	16(%rsp), %ebx
	movb	%al, 0(%r13)
	movzbl	110(%rsp), %eax
	movb	%al, 1(%r13)
	movq	56(%rsp), %rax
	movq	%rax, 8(%rsp)
.L2436:
	movq	40(%rsp), %rax
	movq	88(%rsp), %rdi
	xorl	%r15d, %r15d
	salq	$4, %rax
	leaq	(%rdi,%rax), %rbp
	.p2align 4,,10
	.p2align 3
.L2439:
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
	call	nxputslot
	popq	%r11
	popq	%rax
	cmpq	%r15, 8(%rsp)
	jne	.L2439
.L2440:
	pushq	%rbx
	movq	%r12, %rcx
	movq	%r14, %rdx
	movq	%r13, %rdi
	pushq	$0
	movq	24(%rsp), %rsi
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	addq	$1024, %r13
	call	nxputslot
	movq	40(%rsp), %rax
	movq	64(%rsp), %rcx
	addq	%rcx, 56(%rsp)
	subq	%rcx, 88(%rsp)
	addq	$1, %rax
	popq	%rdx
	popq	%rcx
	cmpq	%rax, 64(%rsp)
	je	.L2485
	movq	%rax, 24(%rsp)
	jmp	.L2437
	.p2align 4,,10
	.p2align 3
.L2483:
	jb	.L2429
	jmp	.L2425
	.p2align 4,,10
	.p2align 3
.L2482:
	jb	.L2425
	jmp	.L2426
.L2484:
	movq	72(%rsp), %rax
	cmpq	%rax, 56(%rsp)
	jb	.L2410
	movzbl	%ah, %ecx
	movb	%al, 0(%r13)
	movzwl	16(%rsp), %ebx
	movb	%cl, 1(%r13)
	testq	%rax, %rax
	jne	.L2446
	movq	$0, 8(%rsp)
	jmp	.L2440
.L2481:
	movq	%r13, %rdx
	.p2align 4,,10
	.p2align 3
.L2417:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %r8
	jne	.L2417
	jmp	.L2418
.L2446:
	movq	72(%rsp), %rax
	movq	%rax, 8(%rsp)
	jmp	.L2436
.L2485:
	movq	64(%rsp), %rdi
	movq	120(%rsp), %r12
	movq	88(%rsp), %rbp
	cmpq	$1, %rdi
	je	.L2434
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
	jmp	.L2441
.L2448:
	movq	%r8, %r15
.L2441:
	leaq	-1(%r15), %rsi
	cmpq	%r14, 32(%rsp)
	jbe	.L2410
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
	call	nxputslot
	addq	64(%rsp), %r14
	leaq	1(%r15), %r8
	popq	%r9
	popq	%r10
	cmpq	%r15, 24(%rsp)
	jne	.L2448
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
	call	nxputslot
	movq	%r13, %rax
	movl	%r13d, %ecx
	movl	%r13d, %edx
	shrl	$16, %ecx
	movzbl	%ah, %esi
	shrl	$24, %edx
	popq	%rax
	movl	$2, %eax
	popq	%rdi
.L2442:
	addq	64(%rsp), %rax
	movb	$0, 4(%r12)
	movb	%sil, 5(%r12)
	salq	$10, %rax
	movb	%cl, 6(%r12)
	movb	%dl, 7(%r12)
	jmp	.L2406
.L2479:
	movq	$1, 64(%rsp)
	jmp	.L2414
.L2434:
	movl	$4, %esi
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.L2442
	.size	hrntx_build, .-hrntx_build
	.p2align 4
	.globl	hrcdx_build
	.type	hrcdx_build, @function
hrcdx_build:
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
	je	.L2491
	movq	%rsi, %rbp
	testq	%rsi, %rsi
	je	.L2491
	cmpb	$0, 40(%rcx)
	movq	%rcx, %rbx
	je	.L2491
	testw	%r14w, %r14w
	je	.L2491
	movq	%r8, %r13
	testq	%r8, %r8
	je	.L2491
	movl	%r11d, %r10d
	movq	%r10, %rax
	salq	$4, %rax
	cmpq	%r9, %rax
	ja	.L2491
	movl	(%rsi), %eax
	movq	8(%rcx), %rdx
	cmpl	$1023, %eax
	jbe	.L2491
	testl	$511, %eax
	jne	.L2491
	subq	$512, %rdx
	cmpq	%rdx, %rax
	ja	.L2491
	movq	%rdi, %r12
	leaq	(%rsi,%rax), %rdi
	cmpw	$3, (%rdi)
	jne	.L2491
	cmpw	$1, 2(%rsi,%rax)
	jne	.L2491
	leaq	128(%rsp), %rdx
	movl	$10, %esi
	movq	%r10, 16(%rsp)
	movl	%r11d, 8(%rsp)
	movq	$512, 120(%rsp)
	movq	%rdi, (%rsp)
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L2491
	leaq	116(%rsp), %rax
	xorl	%edx, %edx
	movl	$10, %ecx
	pushq	%rax
	movq	8(%rsp), %rdi
	leaq	128(%rsp), %r9
	leaq	168(%rsp), %r8
	leaq	136(%rsp), %rsi
	call	cxkey
	popq	%rdx
	testl	%eax, %eax
	jne	.L2491
	movl	116(%rsp), %eax
	movl	%eax, %ecx
	movq	8(%rbx), %rax
	movl	%ecx, 36(%rsp)
	cmpl	$1023, %ecx
	jbe	.L2491
	testl	$511, %ecx
	jne	.L2491
	subq	$512, %rax
	movq	%rcx, 40(%rsp)
	cmpq	%rax, %rcx
	ja	.L2491
	movq	16(%rsp), %r10
	movl	8(%rsp), %r11d
	movl	$1, %eax
	movl	$1, %esi
	movl	%eax, %ecx
	testq	%r10, %r10
	cmove	%eax, %r11d
	jmp	.L2494
	.p2align 4,,10
	.p2align 3
.L2496:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.L2495
.L2494:
	movl	%esi, %edx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%edx, %r11d
	ja	.L2496
.L2495:
	movzwl	%r14w, %esi
	movl	$16, %edx
	movl	%ecx, %eax
	movl	$3, %r8d
	movl	%esi, 88(%rsp)
	cmpl	%edx, %ecx
	cmovb	%edx, %eax
	movl	$1, %edx
.L2530:
	movl	$1, %ecx
	jmp	.L2497
	.p2align 4,,10
	.p2align 3
.L2499:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.L2498
.L2497:
	movl	%edx, %edi
	sall	%cl, %edi
	subl	$1, %edi
	cmpl	%edi, %esi
	ja	.L2499
	movl	%ecx, %edi
	leal	0(,%r8,4), %ecx
	subl	%edi, %ecx
	addl	%ecx, %ecx
	cmpl	$32, %ecx
	ja	.L2498
	cmpl	%ecx, %eax
	ja	.L2498
	movl	%edx, %r9d
	sall	%cl, %r9d
	subl	$1, %r9d
	cmpl	16(%rbx), %r9d
	jnb	.L2570
.L2498:
	cmpl	$6, %r8d
	je	.L2491
	addl	$1, %r8d
	jmp	.L2530
	.p2align 4,,10
	.p2align 3
.L2491:
	xorl	%eax, %eax
.L2486:
	addq	$424, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L2570:
	movzwl	%r14w, %esi
	movl	%r8d, %eax
	movl	%ecx, 72(%rsp)
	leaq	8(%rsi), %r11
	leaq	(%rsi,%rax), %rcx
	movq	%rax, 56(%rsp)
	movq	%r11, 64(%rsp)
	cmpq	$488, %rcx
	ja	.L2491
	cmpq	$500, %r11
	ja	.L2491
	movl	$488, %eax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, 16(%rsp)
	testq	%r10, %r10
	je	.L2532
	movq	%rax, %rcx
	xorl	%edx, %edx
	leaq	-1(%r10,%rax), %rax
	divq	%rcx
	xorl	%edx, %edx
	movq	%rax, (%rsp)
	movl	$500, %eax
	divq	%r11
	cmpq	(%rsp), %rax
	jb	.L2491
.L2500:
	movzwl	%r15w, %eax
	movq	%r13, %r9
	xorl	%ecx, %ecx
	addq	$4, %rax
	salq	$4, %rax
	leaq	(%rbx,%rax), %r11
	jmp	.L2501
.L2502:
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
.L2501:
	cmpq	%r10, %rcx
	jb	.L2502
	movl	$16, %r15d
	movl	$1, %ebx
.L2503:
	cmpq	%r10, %rbx
	jnb	.L2571
	movl	0(%r13,%r15), %r11d
	movq	8(%r13,%r15), %rdx
	movq	%r15, %r9
.L2504:
	movl	-16(%r13,%r9), %eax
	movq	-8(%r13,%r9), %rcx
	movl	%edi, 8(%rsp)
	movl	%eax, 24(%rsp)
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2508:
	movzbl	(%rcx,%rax), %edi
	cmpb	%dil, (%rdx,%rax)
	jne	.L2572
	addq	$1, %rax
	cmpq	%rax, %rsi
	ja	.L2508
	xorl	%eax, %eax
	movl	8(%rsp), %edi
	cmpl	24(%rsp), %r11d
	setb	%al
.L2510:
	testl	%eax, %eax
	je	.L2505
	movdqu	-16(%r13,%r9), %xmm0
	movups	%xmm0, 0(%r13,%r9)
	subq	$16, %r9
	jne	.L2504
.L2505:
	addq	%r13, %r9
	addq	$1, %rbx
	addq	$16, %r15
	movl	%r11d, (%r9)
	movq	%rdx, 8(%r9)
	jmp	.L2503
.L2532:
	movq	$1, (%rsp)
	jmp	.L2500
.L2572:
	sbbl	%eax, %eax
	movl	8(%rsp), %edi
	shrl	$31, %eax
	jmp	.L2510
.L2571:
	movq	40(%rsp), %rcx
	xorl	%eax, %eax
	addq	$1024, %rcx
	movq	%rcx, 24(%rsp)
.L2512:
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, (%r12,%rax)
	addq	$1, %rax
	cmpq	%rax, 24(%rsp)
	ja	.L2512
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
.L2513:
	cmpq	%r15, (%rsp)
	je	.L2573
	cmpq	%r15, 48(%rsp)
	je	.L2534
	movq	16(%rsp), %rax
	leaq	(%rax,%rbp), %r14
	movq	%r14, 8(%rsp)
.L2514:
	movq	8(%rsp), %r9
	movq	%rdx, %rax
	leaq	512(%rdx), %r11
	movq	%r9, %rcx
	subq	%rbp, %rcx
	movq	%rcx, %rbx
	movq	%r9, %rcx
	.p2align 4,,10
	.p2align 3
.L2515:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %r11
	jne	.L2515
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
	je	.L2535
	movl	32(%rsp), %eax
	subl	$1024, %eax
.L2516:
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
	je	.L2522
	movq	8(%rsp), %rcx
	movq	96(%rsp), %rax
	movq	%rbp, %r9
	salq	$4, %r9
	salq	$4, %rcx
	leaq	(%rax,%rdx), %rbx
	addq	%r13, %r9
	leaq	0(%r13,%rcx), %rax
	movq	%rax, 8(%rsp)
.L2521:
	movq	%rsi, 104(%rsp)
	movl	(%r9), %ebp
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2519:
	leal	0(,%rax,8), %ecx
	movq	%rbp, %rsi
	shrq	%cl, %rsi
	movb	%sil, 24(%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %r8d
	ja	.L2519
	movq	104(%rsp), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2520:
	movq	8(%r9), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	jne	.L2520
	addq	$16, %r9
	subq	%rsi, %rbx
	addq	56(%rsp), %rdx
	cmpq	%r9, 8(%rsp)
	jne	.L2521
.L2522:
	addl	$512, 32(%rsp)
	addq	$1, %r15
	movq	%r14, %rbp
	movq	%r11, %rdx
	jmp	.L2513
.L2535:
	orl	$-1, %eax
	jmp	.L2516
.L2534:
	movq	16(%rsp), %rax
	movq	%r10, 8(%rsp)
	leaq	(%rax,%rbp), %r14
	jmp	.L2514
.L2573:
	movq	24(%rsp), %rcx
	movq	(%rsp), %rax
	movq	%rcx, %rbx
	cmpq	$1, %rax
	jbe	.L2524
	salq	$9, %rax
	leaq	(%rax,%rcx), %rbx
	leaq	(%r12,%rbx), %rdx
	leaq	512(%rdx), %rcx
	movq	%rdx, %rax
.L2525:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L2525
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
.L2528:
	cmpq	%r11, %r15
	movq	%r14, %rcx
	leaq	(%r9,%rbp), %r8
	movq	%r9, %rdx
	cmove	%r10, %rcx
	salq	$4, %rcx
	leaq	-16(%r13,%rcx), %rdi
	xorl	%ecx, %ecx
.L2527:
	movq	8(%rdi), %r9
	movzbl	(%r9,%rcx), %r9d
	movb	%r9b, 12(%r8,%rcx)
	addq	$1, %rcx
	cmpl	%ecx, 88(%rsp)
	ja	.L2527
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
	jne	.L2528
.L2524:
	movq	40(%rsp), %rax
	movq	(%rsp), %rcx
	movl	%ebx, (%r12,%rax)
	xorl	%eax, %eax
	cmpq	$1, %rcx
	seta	%al
	addq	%rcx, %rax
	salq	$9, %rax
	addq	24(%rsp), %rax
	jmp	.L2486
	.size	hrcdx_build, .-hrcdx_build
	.p2align 4
	.type	hrntx_file_rebuild, @function
hrntx_file_rebuild:
	movq	(%rdi), %rdx
	testq	%rdx, %rdx
	je	.L2599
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
	je	.L2576
	movq	56(%rbx), %rax
	movq	40(%rdi), %rdi
	movq	$512, 72(%rsp)
	cmpq	$2047, %rax
	jbe	.L2631
	testl	$511, %eax
	jne	.L2631
	movl	(%rdi), %edx
	cmpl	$1023, %edx
	jbe	.L2631
	testl	$511, %edx
	jne	.L2631
	subq	$512, %rax
	cmpq	%rax, %rdx
	jbe	.L2635
	.p2align 4,,10
	.p2align 3
.L2631:
	movl	$1, %r8d
.L2574:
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
.L2576:
	movzwl	18(%rdx), %edx
	testl	%ebp, %ebp
	jne	.L2587
	movl	$4, %r8d
	testw	%dx, %dx
	je	.L2574
	movq	$1, 32(%rsp)
	movq	$2048, 16(%rsp)
.L2588:
	movzwl	30(%rbx), %eax
	salq	$4, %rax
	movzbl	75(%rax,%r12), %eax
	cmpb	$64, %al
	je	.L2604
	movq	$0, 24(%rsp)
	cmpb	$84, %al
	je	.L2604
.L2590:
	movl	$9, %r14d
	movq	16(%rsp), %rsi
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$34, %r10d
	movq	$-1, %r8
	movl	$3, %edx
	movq	%r14, %rax
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r13
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L2630
	testq	%r13, %r13
	je	.L2630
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
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r14
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L2592
	testq	%r14, %r14
	je	.L2592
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
	call	hrntx_build
	popq	%rcx
	popq	%rsi
	movq	%rax, %r15
	testq	%rax, %rax
	jne	.L2595
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r13, %rdi
	movq	%r15, %rdx
	movq	%r8, %rax
.L2633:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	40(%rsp), %rsi
	movq	%r8, %rax
	subq	8(%rsp), %rsi
	movq	%r14, %rdi
	addq	32(%rsp), %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$1, %r8d
	jmp	.L2574
	.p2align 4,,10
	.p2align 3
.L2587:
	movzwl	%dx, %ecx
	leal	-1(%rbp,%rdx), %eax
	xorl	%edx, %edx
	movl	$4, %r8d
	divq	%rcx
	cmpq	%rcx, %rax
	ja	.L2574
	cmpq	$1, %rax
	jbe	.L2589
	leaq	2(%rax), %rdx
	addq	$9, %rax
	salq	$10, %rdx
	shrq	$3, %rax
	movq	%rdx, 16(%rsp)
	movq	%rax, 32(%rsp)
	jmp	.L2588
.L2581:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r14, %rdi
	movq	24(%rsp), %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
	.p2align 4,,10
	.p2align 3
#NO_APP
.L2630:
	movl	$8, %r8d
	jmp	.L2574
	.p2align 4,,10
	.p2align 3
.L2604:
	movq	%rbp, %rax
	salq	$4, %rax
	addq	%rbp, %rax
	movq	%rax, 24(%rsp)
	jmp	.L2590
	.p2align 4,,10
	.p2align 3
.L2599:
	movl	$6, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2592:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r13, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$8, %r8d
	jmp	.L2574
	.p2align 4,,10
	.p2align 3
.L2635:
	leaq	(%rdi,%rdx), %r13
	movl	$10, %esi
	leaq	80(%rsp), %rdx
	movq	%r13, %rdi
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L2631
	leaq	68(%rsp), %rax
	leaq	112(%rsp), %rbp
	xorl	%edx, %edx
	movq	%r13, %rdi
	pushq	%rax
	movq	%rbp, %r8
	movl	$10, %ecx
	leaq	80(%rsp), %r9
	leaq	88(%rsp), %rsi
	call	cxkey
	popq	%r10
	testl	%eax, %eax
	jne	.L2631
	movl	68(%rsp), %ecx
	movq	%rcx, %rax
	cmpl	$1023, %ecx
	jbe	.L2631
	andl	$511, %eax
	movl	%eax, 16(%rsp)
	jne	.L2631
	movq	56(%rbx), %rax
	subq	$1024, %rax
	cmpq	%rcx, %rax
	jb	.L2631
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
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r14
	cmpq	$-4095, %rax
	jnb	.L2630
	testq	%rax, %rax
	je	.L2630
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
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r13
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L2581
	testq	%r13, %r13
	je	.L2581
	movq	40(%rbx), %rsi
	movq	%r15, %r9
	movq	%r13, %r8
	movq	%r12, %rcx
	movq	%rbx, %rdx
	movq	%r14, %rdi
	call	hrcdx_build
	movq	%rax, %r15
	testq	%rax, %rax
	jne	.L2583
	movl	$11, %r8d
	movq	24(%rsp), %rsi
	movq	%r14, %rdi
	movq	%r15, %rdx
	movq	%r8, %rax
.L2632:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	32(%rsp), %rsi
	movq	%r8, %rax
	movq	%r13, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L2631
	.p2align 4,,10
	.p2align 3
.L2595:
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
	call	hrntx_open
	movl	%eax, %r8d
	popq	%rax
	popq	%rdx
	testl	%r8d, %r8d
	jne	.L2636
	movq	40(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L2597
	movq	56(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2597:
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L2598
	movq	64(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2598:
	movq	%r13, 40(%rbx)
	movq	56(%rsp), %rax
	movq	%r15, 56(%rbx)
	movq	%r14, 48(%rbx)
.L2634:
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
	jmp	.L2574
	.p2align 4,,10
	.p2align 3
.L2589:
	movq	$1, 32(%rsp)
	addq	$1, %rax
	salq	$10, %rax
	movq	%rax, 16(%rsp)
	jmp	.L2588
.L2636:
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r13, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.L2633
.L2583:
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
	call	hrcdx_open
	popq	%rdi
	popq	%r9
	movl	%eax, %r8d
	testl	%eax, %eax
	je	.L2584
	movl	$11, %r8d
	movq	24(%rsp), %rsi
	movq	%r14, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.L2632
.L2584:
	movq	40(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L2585
	movq	56(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2585:
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L2586
	movq	64(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2586:
	movq	%r14, 40(%rbx)
	movq	32(%rsp), %rax
	movq	%r15, 56(%rbx)
	movq	%r13, 48(%rbx)
	jmp	.L2634
	.size	hrntx_file_rebuild, .-hrntx_file_rebuild
	.section	.rodata.str1.8
	.align 8
.LC95:
	.string	"hbc: DBF NTX index rebuild failed\n"
	.text
	.p2align 4
	.type	hrdbf_app_rebuild_index, @function
hrdbf_app_rebuild_index:
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$41576, %rbp, %rdi
	cmpq	$0, hrdbf_wa_tab+33192(%rdi)
	je	.L2637
	leaq	hrdbf_wa_tab(%rdi), %rbx
	addq	$hrdbf_wa_tab+33192, %rdi
	movq	%rbx, %rsi
	call	hrntx_file_rebuild
	testl	%eax, %eax
	jne	.L2648
	movl	33216(%rbx), %ecx
	movq	24(%rbx), %rsi
	movq	%rcx, 33272(%rbx)
	testq	%rcx, %rcx
	je	.L2640
	movq	33208(%rbx), %rdi
	xorl	%eax, %eax
	jmp	.L2642
	.p2align 4,,10
	.p2align 3
.L2641:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.L2640
.L2642:
	movl	(%rdi,%rax,8), %edx
	cmpq	%rsi, %rdx
	jne	.L2641
	imulq	$41576, %rbp, %rbp
	movq	%rax, hrdbf_wa_tab+33272(%rbp)
.L2640:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.L2637:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	ret
.L2648:
	movl	$.LC95, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_rebuild_index, .-hrdbf_app_rebuild_index
	.section	.rodata.str1.1
.LC96:
	.string	"hbc: DBF index flush failed\n"
.LC97:
	.string	"hbc: DBF/NTX close failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_close
	.type	hrdbf_app_close, @function
hrdbf_app_close:
	endbr64
	movl	hrdbf_wa_cur(%rip), %r10d
	pushq	%rbp
	pushq	%rbx
	imulq	$41576, %r10, %rbx
	leaq	hrdbf_wa_tab+33192(%rbx), %rbp
	leaq	hrdbf_wa_tab+37400(%rbx), %rsi
	movq	%rbp, %rdi
	call	hrntx_file_flush
	testl	%eax, %eax
	jne	.L2653
	addq	$hrdbf_wa_tab, %rbx
	movq	%rbp, %rdi
	call	hrntx_file_close
	movq	%rbx, %rdi
	movl	%eax, %ebp
	call	hrdbf_file_close
	movb	$0, 37400(%rbx)
	movq	$0, 33272(%rbx)
	orl	%eax, %ebp
	movq	$0, 33280(%rbx)
	movq	$0, 41496(%rbx)
	movq	$0, 41568(%rbx)
	jne	.L2654
	popq	%rbx
	popq	%rbp
	ret
.L2653:
	movl	$.LC96, %edi
	call	hrdbf_app_fail
.L2654:
	movl	$.LC97, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_close, .-hrdbf_app_close
	.p2align 4
	.globl	hrdbf_app_close_all
	.type	hrdbf_app_close_all, @function
hrdbf_app_close_all:
	endbr64
	pushq	%rbx
	xorl	%ebx, %ebx
	.p2align 4,,10
	.p2align 3
.L2656:
	movl	%ebx, hrdbf_wa_cur(%rip)
	addl	$1, %ebx
	call	hrdbf_app_close
	cmpl	$8, %ebx
	jne	.L2656
	movl	$0, hrdbf_wa_cur(%rip)
	popq	%rbx
	ret
	.size	hrdbf_app_close_all, .-hrdbf_app_close_all
	.p2align 4
	.globl	hrdbf_app_alias_stage
	.type	hrdbf_app_alias_stage, @function
hrdbf_app_alias_stage:
	endbr64
	cmpq	$63, %rsi
	ja	.L2660
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.L2662
	.p2align 4,,10
	.p2align 3
.L2661:
	movzbl	(%rdi,%rax), %edx
	addq	$1, %rax
	movb	%dl, hrdbf_app_stage-1(%rax)
	cmpq	%rax, %rsi
	jne	.L2661
.L2662:
	movq	%rsi, hrdbf_app_stage_len(%rip)
	movl	$1, hrdbf_app_stage_set(%rip)
	ret
.L2660:
	movl	$.LC91, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_alias_stage, .-hrdbf_app_alias_stage
	.p2align 4
	.globl	hrdbf_app_open
	.type	hrdbf_app_open, @function
hrdbf_app_open:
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
	call	hrdbf_app_open_impl
	addq	$24, %rsp
	ret
	.size	hrdbf_app_open, .-hrdbf_app_open
	.section	.rodata.str1.8
	.align 8
.LC98:
	.string	"hbc: DBF SELECT outside the 8 supported workareas\n"
	.align 8
.LC99:
	.string	"hbc: DBF SELECT 0 with all 8 supported workareas open\n"
	.text
	.p2align 4
	.globl	hrdbf_app_select
	.type	hrdbf_app_select, @function
hrdbf_app_select:
	endbr64
	testq	%rdi, %rdi
	jne	.L2671
	movl	$hrdbf_wa_tab+40, %eax
	.p2align 4,,10
	.p2align 3
.L2673:
	cmpb	$0, (%rax)
	je	.L2672
	addl	$1, %edi
	addq	$41576, %rax
	cmpl	$8, %edi
	jne	.L2673
	movl	$.LC99, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2671:
	leaq	-1(%rdi), %rax
	cmpq	$7, %rax
	ja	.L2679
	subl	$1, %edi
.L2672:
	movl	%edi, hrdbf_wa_cur(%rip)
	ret
.L2679:
	movl	$.LC98, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_select, .-hrdbf_app_select
	.p2align 4
	.globl	hrdbf_app_alias_area
	.type	hrdbf_app_alias_area, @function
hrdbf_app_alias_area:
	endbr64
	xorl	%ecx, %ecx
	xorl	%r10d, %r10d
	jmp	.L2686
	.p2align 4,,10
	.p2align 3
.L2681:
	addl	$1, %r10d
	addq	$41576, %rcx
	cmpl	$8, %r10d
	je	.L2693
.L2686:
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.L2681
	cmpq	%rsi, hrdbf_wa_tab+41568(%rcx)
	jne	.L2681
	testq	%rsi, %rsi
	je	.L2682
	xorl	%edx, %edx
	jmp	.L2685
	.p2align 4,,10
	.p2align 3
.L2694:
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	je	.L2682
.L2685:
	movzbl	(%rdi,%rdx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	cmpb	%al, hrdbf_wa_tab+41504(%rdx,%rcx)
	je	.L2694
	cmpq	%rsi, %rdx
	jne	.L2681
.L2682:
	leal	1(%r10), %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2693:
	xorl	%eax, %eax
	ret
	.size	hrdbf_app_alias_area, .-hrdbf_app_alias_area
	.section	.rodata.str1.8
	.align 8
.LC100:
	.string	"hbc: DBF SELECT: alias is not open\n"
	.text
	.p2align 4
	.globl	hrdbf_app_select_alias
	.type	hrdbf_app_select_alias, @function
hrdbf_app_select_alias:
	endbr64
	call	hrdbf_app_alias_area
	testq	%rax, %rax
	je	.L2697
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	ret
.L2697:
	movl	$.LC100, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_select_alias, .-hrdbf_app_select_alias
	.p2align 4
	.globl	hrdbf_app_alias_enter
	.type	hrdbf_app_alias_enter, @function
hrdbf_app_alias_enter:
	endbr64
	call	hrdbf_app_alias_area
	testq	%rax, %rax
	je	.L2698
	movl	hrdbf_wa_cur(%rip), %edx
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	leaq	1(%rdx), %rax
.L2698:
	ret
	.size	hrdbf_app_alias_enter, .-hrdbf_app_alias_enter
	.p2align 4
	.globl	hrdbf_app_selected
	.type	hrdbf_app_selected, @function
hrdbf_app_selected:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	addq	$1, %rax
	ret
	.size	hrdbf_app_selected, .-hrdbf_app_selected
	.p2align 4
	.globl	hrdbf_app_used
	.type	hrdbf_app_used, @function
hrdbf_app_used:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	setne	%al
	movzbl	%al, %eax
	ret
	.size	hrdbf_app_used, .-hrdbf_app_used
	.section	.rodata.str1.1
.LC101:
	.string	""
	.section	.rodata.str1.8
	.align 8
.LC102:
	.string	"hbc: DBF alias string allocation failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_alias
	.type	hrdbf_app_alias, @function
hrdbf_app_alias:
	endbr64
	subq	$8, %rsp
	movq	%rsi, %rdx
	movl	hrdbf_wa_cur(%rip), %eax
	testq	%rdi, %rdi
	jne	.L2706
	movl	%eax, %edi
	imulq	$41576, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	jne	.L2713
.L2711:
	xorl	%esi, %esi
	movl	$.LC101, %edi
.L2708:
	call	*%rdx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.L2714
	movl	$4, %eax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L2706:
	subq	$1, %rdi
	cmpq	$7, %rdi
	ja	.L2711
	imulq	$41576, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	je	.L2711
.L2713:
	movq	41568(%rdi), %rsi
	addq	$41504, %rdi
	jmp	.L2708
.L2714:
	movl	$.LC102, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_alias, .-hrdbf_app_alias
	.p2align 4
	.globl	hrdbf_app_setdel
	.type	hrdbf_app_setdel, @function
hrdbf_app_setdel:
	endbr64
	movslq	hrdbf_app_set_del(%rip), %rax
	testq	%rdi, %rdi
	js	.L2715
	setne	%dl
	movzbl	%dl, %edx
	movl	%edx, hrdbf_app_set_del(%rip)
.L2715:
	ret
	.size	hrdbf_app_setdel, .-hrdbf_app_setdel
	.section	.rodata.str1.8
	.align 8
.LC103:
	.string	"hbc: SET DELETED ON with an active index order is outside the admitted subset\n"
	.text
	.p2align 4
	.globl	hrdbf_app_top
	.type	hrdbf_app_top, @function
hrdbf_app_top:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rdi
	je	.L2730
	movl	hrdbf_app_set_del(%rip), %r8d
	movl	$0, 33280(%rdi)
	testl	%r8d, %r8d
	jne	.L2731
	cmpq	$0, 33192(%rdi)
	je	.L2726
	movl	33284(%rdi), %ecx
	testl	%ecx, %ecx
	jne	.L2727
.L2726:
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
.L2727:
	movq	$0, 33272(%rdi)
	call	hrdbf_app_order_sync
	movl	33216(%rdi), %eax
	testl	%eax, %eax
	sete	38(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.L2731:
	cmpq	$0, 33192(%rdi)
	je	.L2720
	movl	33284(%rdi), %esi
	testl	%esi, %esi
	jne	.L2721
.L2720:
	imulq	$41576, %rax, %rcx
	movl	hrdbf_wa_tab+16(%rcx), %edi
	testq	%rdi, %rdi
	je	.L2728
	movzwl	hrdbf_wa_tab+32(%rcx), %edx
	movzwl	hrdbf_wa_tab+34(%rcx), %r8d
	addq	hrdbf_wa_tab(%rcx), %rdx
	movl	$1, %ecx
	jmp	.L2723
	.p2align 4,,10
	.p2align 3
.L2724:
	leaq	1(%rcx), %rsi
	addq	%r8, %rdx
	cmpq	%rdi, %rcx
	je	.L2732
	movq	%rsi, %rcx
.L2723:
	cmpb	$42, (%rdx)
	je	.L2724
	cmpq	%rdi, %rcx
	seta	%dl
.L2722:
	imulq	$41576, %rax, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movb	%dl, hrdbf_wa_tab+39(%rax)
	movb	%dl, hrdbf_wa_tab+38(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L2732:
	cmpq	%rcx, %rsi
	movq	%rsi, %rcx
	seta	%dl
	jmp	.L2722
.L2728:
	movl	$1, %edx
	movl	$1, %ecx
	jmp	.L2722
.L2730:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
.L2721:
	movl	$.LC103, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_top, .-hrdbf_app_top
	.p2align 4
	.globl	hrdbf_app_bottom
	.type	hrdbf_app_bottom, @function
hrdbf_app_bottom:
	endbr64
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$41576, %rdi, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.L2748
	movl	$0, 33280(%rax)
	movl	hrdbf_app_set_del(%rip), %esi
	testl	%esi, %esi
	jne	.L2749
	cmpq	$0, 33192(%rax)
	je	.L2740
	movl	33284(%rax), %edx
	testl	%edx, %edx
	je	.L2740
	movl	33216(%rax), %r8d
	xorl	%ecx, %ecx
	leal	-1(%r8), %edx
	testl	%r8d, %r8d
	cmove	%rcx, %rdx
	movq	%rdx, 33272(%rax)
	call	hrdbf_app_order_sync
	testl	%r8d, %r8d
	sete	%al
	imulq	$41576, %rdi, %rdi
	movb	%al, hrdbf_wa_tab+38(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.L2740:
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
.L2749:
	cmpq	$0, 33192(%rax)
	je	.L2736
	movl	33284(%rax), %ecx
	testl	%ecx, %ecx
	jne	.L2750
.L2736:
	imulq	$41576, %rdi, %rax
	movl	hrdbf_wa_tab+16(%rax), %r9d
	leaq	hrdbf_wa_tab(%rax), %rdx
	movq	%r9, %rcx
	jmp	.L2738
	.p2align 4,,10
	.p2align 3
.L2752:
	movzwl	34(%rdx), %eax
	movzwl	32(%rdx), %r8d
	leaq	-1(%rcx), %rsi
	imulq	%rsi, %rax
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%r8)
	jne	.L2751
	movq	%rsi, %rcx
.L2738:
	testq	%rcx, %rcx
	jne	.L2752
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
.L2751:
	imulq	$41576, %rdi, %rdi
	xorl	%eax, %eax
	movq	%rcx, 24(%rdx)
	movb	$0, 39(%rdx)
	movb	%al, hrdbf_wa_tab+38(%rdi)
	ret
.L2748:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
.L2750:
	movl	$.LC103, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_bottom, .-hrdbf_app_bottom
	.p2align 4
	.globl	hrdbf_app_skip
	.type	hrdbf_app_skip, @function
hrdbf_app_skip:
	endbr64
	movl	hrdbf_wa_cur(%rip), %r9d
	movq	%rdi, %rsi
	imulq	$41576, %r9, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.L2795
	movl	hrdbf_app_set_del(%rip), %r8d
	movl	$0, 33280(%rax)
	testl	%r8d, %r8d
	jne	.L2796
	cmpq	$0, 33192(%rax)
	je	.L2768
	movl	33284(%rax), %edx
	testl	%edx, %edx
	je	.L2768
	testq	%rdi, %rdi
	je	.L2753
	movb	$0, 38(%rax)
	jle	.L2770
	movl	33216(%rax), %edx
	movq	33272(%rax), %rcx
	movq	%rdx, %rdi
	subq	33272(%rax), %rdi
	addq	%rsi, %rcx
	cmpq	%rsi, %rdi
	cmovnb	%rcx, %rdx
	movq	%rdx, 33272(%rax)
.L2772:
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.L2768:
	imulq	$41576, %r9, %rdi
	addq	$hrdbf_wa_tab, %rdi
	jmp	hrdbf_skip
	.p2align 4,,10
	.p2align 3
.L2796:
	cmpq	$0, 33192(%rax)
	je	.L2756
	movl	33284(%rax), %edi
	testl	%edi, %edi
	jne	.L2797
.L2756:
	testq	%rsi, %rsi
	jne	.L2798
.L2753:
	ret
	.p2align 4,,10
	.p2align 3
.L2798:
	imulq	$41576, %r9, %rdx
	movq	%rsi, %r8
	addq	$hrdbf_wa_tab, %rdx
	movb	$0, 38(%rdx)
	testq	%rsi, %rsi
	jle	.L2758
	movl	16(%rdx), %edi
	movq	24(%rdx), %rcx
	.p2align 4,,10
	.p2align 3
.L2776:
	cmpq	%rcx, %rdi
	jnb	.L2759
	jmp	.L2799
	.p2align 4,,10
	.p2align 3
.L2801:
	movzwl	34(%rdx), %eax
	imulq	%rsi, %rax
	movzwl	32(%rdx), %esi
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%rsi)
	jne	.L2800
.L2759:
	movq	%rcx, %rsi
	addq	$1, %rcx
	cmpq	%rcx, %rdi
	jnb	.L2801
	imulq	$41576, %r9, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movb	$1, hrdbf_wa_tab+39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L2770:
	movq	%rdi, %rcx
	movq	33272(%rax), %rdx
	negq	%rcx
	cmpq	%rcx, %rdx
	jnb	.L2773
	movq	$0, 33272(%rax)
	movb	$1, 38(%rax)
	jmp	.L2772
	.p2align 4,,10
	.p2align 3
.L2800:
	movq	%rcx, 24(%rdx)
	subq	$1, %r8
	jne	.L2776
.L2793:
	movb	$0, 39(%rdx)
	ret
.L2773:
	addq	%rdi, %rdx
	movq	%rdx, 33272(%rax)
	jmp	.L2772
.L2758:
	movl	16(%rdx), %edi
	movq	24(%rdx), %rcx
	negq	%rsi
	leal	1(%rdi), %r10d
	.p2align 4,,10
	.p2align 3
.L2774:
	cmpq	%r10, %rcx
	cmova	%r10, %rcx
	jmp	.L2765
	.p2align 4,,10
	.p2align 3
.L2762:
	movzwl	34(%rdx), %eax
	subq	$2, %r8
	imulq	%r8, %rax
	movzwl	32(%rdx), %r8d
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%r8)
	jne	.L2802
.L2765:
	movq	%rcx, %r8
	subq	$1, %rcx
	jne	.L2762
	movl	%edi, %edx
	testq	%rdx, %rdx
	je	.L2778
	imulq	$41576, %r9, %rcx
	leaq	1(%rdx), %r8
	movzwl	hrdbf_wa_tab+32(%rcx), %eax
	movzwl	hrdbf_wa_tab+34(%rcx), %esi
	addq	hrdbf_wa_tab(%rcx), %rax
	movl	$1, %ecx
	jmp	.L2764
	.p2align 4,,10
	.p2align 3
.L2767:
	leaq	1(%rcx), %rdi
	addq	%rsi, %rax
	cmpq	%rcx, %rdx
	je	.L2779
	movq	%rdi, %rcx
.L2764:
	cmpb	$42, (%rax)
	je	.L2767
.L2763:
	imulq	$41576, %r9, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movl	$1, %ecx
	movw	%cx, hrdbf_wa_tab+38(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L2802:
	movq	%rcx, 24(%rdx)
	subq	$1, %rsi
	jne	.L2774
	jmp	.L2793
.L2799:
	imulq	$41576, %r9, %r9
	movb	$1, hrdbf_wa_tab+39(%r9)
	ret
.L2778:
	movl	$1, %ecx
	jmp	.L2763
.L2779:
	movq	%r8, %rcx
	jmp	.L2763
.L2795:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
.L2797:
	movl	$.LC103, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_skip, .-hrdbf_app_skip
	.section	.rodata.str1.8
	.align 8
.LC104:
	.string	"hbc: DBF index creation failed (format or I/O)\n"
	.align 8
.LC105:
	.string	"hbc: DBF INDEX ON over more than one index page is outside this increment (the oracle's page split follows the physical record order, probe mp1)\n"
	.align 8
.LC106:
	.string	"hbc: DBF INDEX ON over this field type is outside this increment (character, date and timestamp keys)\n"
	.align 8
.LC107:
	.string	"hbc: DBF index filename length outside supported range\n"
	.align 8
.LC108:
	.string	"hbc: DBF index filename contains NUL\n"
	.align 8
.LC109:
	.string	"hbc: DBF index key field not found in the open table\n"
	.align 8
.LC110:
	.string	"hbc: DBF INDEX ON over a numeric field is outside this increment (negative-key encoding measured, unimplemented)\n"
	.align 8
.LC111:
	.string	"hbc: DBF index creation on a shared=.T. open is outside this increment (index lock protocol)\n"
	.text
	.p2align 4
	.globl	hrdbf_app_indexon
	.type	hrdbf_app_indexon, @function
hrdbf_app_indexon:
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
	je	.L2936
	leaq	-1(%rcx), %rax
	cmpq	$4090, %rax
	ja	.L2937
	movq	%rdi, %rbp
	movq	%rsi, %rbx
	movq	%rdx, %rdi
	xorl	%eax, %eax
	xorl	%edx, %edx
	jmp	.L2805
	.p2align 4,,10
	.p2align 3
.L2862:
	movq	%r12, %rax
.L2805:
	movzbl	(%rdi,%rax), %esi
	testb	%sil, %sil
	je	.L2938
	leaq	1(%rax), %r12
	cmpb	$47, %sil
	movb	%sil, 160(%rsp,%rax)
	leaq	160(%rsp), %r14
	cmove	%r12, %rdx
	cmpq	%r12, %rcx
	jne	.L2862
	cmpq	%r12, %rdx
	jnb	.L2808
	addq	%rdi, %rdx
	xorl	%ecx, %ecx
	addq	%r12, %rdi
	movl	$1, %esi
	.p2align 4,,10
	.p2align 3
.L2810:
	cmpb	$46, (%rdx)
	cmove	%rsi, %rcx
	addq	$1, %rdx
	cmpq	%rdi, %rdx
	jne	.L2810
	testq	%rcx, %rcx
	je	.L2808
.L2811:
	imulq	$41576, (%rsp), %r8
	movb	$0, 160(%rsp,%r12)
	movzwl	hrdbf_wa_tab+36(%r8), %r10d
	leaq	hrdbf_wa_tab(%r8), %rax
	movq	%rax, 48(%rsp)
	testq	%r10, %r10
	je	.L2812
	cmpq	$11, %rbx
	ja	.L2812
	movq	%r8, %r9
	xorl	%r13d, %r13d
	.p2align 4,,10
	.p2align 3
.L2813:
	xorl	%edx, %edx
	testq	%rbx, %rbx
	jne	.L2821
	jmp	.L2822
	.p2align 4,,10
	.p2align 3
.L2939:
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
	jne	.L2815
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	jbe	.L2814
	cmpq	$10, %rdx
	ja	.L2814
.L2821:
	movzbl	hrdbf_wa_tab+64(%r9,%rdx), %eax
	testb	%al, %al
	jne	.L2939
.L2815:
	cmpq	%rdx, %rbx
	je	.L2822
.L2819:
	addq	$1, %r13
	addq	$16, %r9
	cmpq	%r10, %r13
	jb	.L2813
.L2812:
	movl	$.LC109, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2814:
	cmpq	%rdx, %rbx
	jne	.L2819
	cmpq	$11, %rbx
	je	.L2820
.L2822:
	movq	%r13, %rax
	salq	$4, %rax
	leaq	hrdbf_wa_tab(%r8,%rax), %rax
	cmpb	$0, 64(%rax,%rdx)
	jne	.L2819
.L2820:
	imulq	$41576, (%rsp), %rdx
	movl	%r13d, %eax
	movl	%r13d, 8(%rsp)
	addq	$4, %rax
	salq	$4, %rax
	leaq	hrdbf_wa_tab(%rax,%rdx), %rcx
	movzbl	11(%rcx), %esi
	movl	%esi, %eax
	cmpb	$78, %sil
	je	.L2940
	subl	$64, %eax
	cmpb	$20, %al
	ja	.L2823
	cmpl	$64, %esi
	movq	$-1048602, %r9
	setne	%dil
	cmpl	$84, %esi
	setne	%sil
	btq	%rax, %r9
	jc	.L2823
	movl	hrdbf_wa_tab+41500(%rdx), %r11d
	testl	%r11d, %r11d
	jne	.L2941
	testb	%dil, %dil
	je	.L2864
	testb	%sil, %sil
	je	.L2864
	movzbl	12(%rcx), %ecx
	movl	$1022, %eax
	xorl	%edx, %edx
	addl	$10, %ecx
	divl	%ecx
	subl	$1, %eax
	andl	$-2, %eax
.L2826:
	imulq	$41576, (%rsp), %rcx
	leaq	hrdbf_wa_tab(%rcx), %rdx
	cmpl	%eax, hrdbf_wa_tab+16(%rcx)
	ja	.L2942
	leaq	33192(%r8), %rax
	cmpq	$0, 33192(%rdx)
	movq	%rdx, 16(%rsp)
	leaq	hrdbf_wa_tab+33192(%r8), %r15
	movq	%rax, 24(%rsp)
	je	.L2828
	leaq	hrdbf_wa_tab+37400(%r8), %rsi
	movq	%r15, %rdi
	call	hrntx_file_flush
	movq	16(%rsp), %rdx
	testl	%eax, %eax
	jne	.L2943
	movq	%r15, %rdi
	movq	%rdx, 16(%rsp)
	call	hrntx_file_close
	movq	16(%rsp), %rdx
	testl	%eax, %eax
	jne	.L2944
	cmpb	$0, 40(%rdx)
	movb	$0, 37400(%rdx)
	movl	$0, 33284(%rdx)
	movq	$0, 33272(%rdx)
	jne	.L2828
.L2831:
	movl	$.LC104, %edi
.L2833:
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2828:
	imulq	$41576, (%rsp), %rax
	movzwl	hrdbf_wa_tab+36(%rax), %edx
	leaq	hrdbf_wa_tab(%rax), %rcx
	cmpl	8(%rsp), %edx
	jbe	.L2831
	leaq	-1(%rbx), %rdx
	cmpq	$254, %rdx
	ja	.L2831
	movl	8(%rsp), %edi
	leaq	4(%rdi), %rdx
	movq	%rdi, 80(%rsp)
	salq	$4, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rsi
	movzbl	11(%rsi), %edx
	movl	%edx, %eax
	subl	$64, %eax
	cmpb	$20, %al
	ja	.L2834
	cmpl	$64, %edx
	movq	$-1048602, %r9
	setne	%dil
	cmpl	$84, %edx
	setne	%r8b
	btq	%rax, %r9
	jc	.L2834
	testb	%r8b, %r8b
	je	.L2835
	testb	%dil, %dil
	je	.L2835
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
	ja	.L2836
	movq	$0, 72(%rsp)
	movl	%edx, %eax
	movq	%rax, 64(%rsp)
.L2838:
	movl	$34, %r10d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$3, %edx
	movq	$-1, %r8
	movl	$9, %eax
	movl	$2048, %esi
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %rsi
	addq	$4095, %rax
	cmpq	$4094, %rax
	jbe	.L2831
	movq	%rsi, 8(%rsp)
	testq	%rsi, %rsi
	je	.L2831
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
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, 16(%rsp)
	movq	%rax, %rdi
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L2841
	movq	8(%rsp), %rax
	leaq	2048(%rax), %rdx
	testq	%rdi, %rdi
	je	.L2841
	.p2align 4,,10
	.p2align 3
.L2843:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L2843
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
	shrw	%ax
	movb	%al, 20(%rdi)
	leaq	22(%rdi), %rax
.L2844:
	movzbl	-22(%rbp,%rax), %ecx
	addq	$1, %rax
	movb	%cl, -1(%rax)
	cmpq	%rdx, %rax
	jne	.L2844
	cmpq	$0, 40(%rsp)
	je	.L2845
	movq	8(%rsp), %rax
	movb	$1, 280(%rax)
.L2845:
	movzwl	60(%rsp), %ecx
	movq	8(%rsp), %rbx
	movzwl	58(%rsp), %esi
	leaq	4(%rcx,%rcx), %rdx
	leaq	1026(%rbx), %rax
	leaq	1028(%rbx,%rcx,2), %rcx
.L2846:
	movb	%dl, (%rax)
	addq	$2, %rax
	movb	%dh, -1(%rax)
	addq	%rsi, %rdx
	cmpq	%rax, %rcx
	jne	.L2846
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
	call	hrntx_build
	popq	%rsi
	popq	%rdi
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.L2848
	movl	$11, %r8d
	movl	$2048, %esi
	movq	%rbp, %rdi
	movq	%r13, %rdx
	movq	%r8, %rax
.L2934:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	16(%rsp), %rdi
	movq	32(%rsp), %rsi
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$.LC104, %edi
	jmp	.L2833
	.p2align 4,,10
	.p2align 3
.L2808:
	movb	$46, 160(%rsp,%r12)
	leaq	5(%rax), %r12
	movb	$110, 162(%rsp,%rax)
	movb	$116, 163(%rsp,%rax)
	movb	$120, 164(%rsp,%rax)
	jmp	.L2811
.L2864:
	movl	$36, %eax
	jmp	.L2826
.L2835:
	imulq	$41576, (%rsp), %rax
	movl	hrdbf_wa_tab+16(%rax), %eax
	cmpl	$36, %eax
	ja	.L2836
	movq	%rax, 64(%rsp)
	cmpl	$64, %edx
	je	.L2868
	cmpl	$84, %edx
	je	.L2868
	movw	$25, 58(%rsp)
	movw	$36, 60(%rsp)
	movw	$17, 62(%rsp)
	movq	$0, 72(%rsp)
	jmp	.L2838
	.p2align 4,,10
	.p2align 3
.L2868:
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
	jmp	.L2838
.L2836:
	movl	$.LC105, %edi
	jmp	.L2833
.L2823:
	movl	$.LC106, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2834:
	movl	$.LC106, %edi
	jmp	.L2833
.L2841:
	movq	8(%rsp), %rdi
	movl	$11, %eax
	movl	$2048, %esi
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L2831
.L2938:
	movl	$.LC108, %edi
	call	hrdbf_app_fail
.L2848:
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
	call	hrntx_open
	popq	%rdx
	popq	%rcx
	testl	%eax, %eax
	jne	.L2945
	movl	$438, %r10d
	movl	$257, %r9d
	movl	$524865, %edx
	movq	$-100, %rdi
.L2850:
	movq	%r9, %rax
	movq	%r14, %rsi
#APP
# 8 "runtime/hrntx_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L2850
	xorl	%r10d, %r10d
	movl	$18, %r9d
	movq	%rax, %rdi
	testq	%rax, %rax
	js	.L2946
.L2851:
	movq	8(%rsp), %rax
	movq	%r13, %rdx
	subq	%r10, %rdx
	leaq	(%rax,%r10), %rsi
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L2852
	testq	%rax, %rax
	jle	.L2947
	addq	%rax, %r10
.L2852:
	cmpq	%r10, %r13
	ja	.L2851
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2935
	imulq	$41576, (%rsp), %rax
	movq	hrdbf_wa_tab+33232(%rax), %rdi
	addq	$hrdbf_wa_tab, %rax
	testq	%rdi, %rdi
	je	.L2855
	movq	33248(%rax), %rsi
	movl	$11, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2855:
	imulq	$41576, (%rsp), %rax
	movq	hrdbf_wa_tab+33240(%rax), %rdi
	addq	$hrdbf_wa_tab, %rax
	testq	%rdi, %rdi
	je	.L2856
	movq	33256(%rax), %rsi
	xorl	%edx, %edx
	movl	$11, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2856:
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
.L2857:
	movzbl	(%r14,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37400(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %r12
	jne	.L2857
	imulq	$41576, %rsi, %rsi
	movl	$1, hrdbf_wa_tab+33284(%rsi)
	call	hrdbf_app_top
	addq	$4264, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L2946:
	movl	$11, %r8d
	movq	8(%rsp), %rdi
	movl	$2048, %esi
	movq	%r10, %rdx
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	16(%rsp), %rdi
	movq	32(%rsp), %rsi
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L2831
.L2947:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2935:
	movl	$11, %r8d
	movq	8(%rsp), %rdi
	movl	$2048, %esi
	movq	%r8, %rax
	jmp	.L2934
.L2945:
	movl	$11, %r8d
	movq	8(%rsp), %rdi
	movl	$2048, %esi
	movq	%rbx, %rdx
	movq	%r8, %rax
	jmp	.L2934
.L2937:
	movl	$.LC107, %edi
	call	hrdbf_app_fail
.L2943:
	movl	$.LC96, %edi
	call	hrdbf_app_fail
.L2944:
	movl	$.LC89, %edi
	call	hrdbf_app_fail
.L2940:
	movl	$.LC110, %edi
	call	hrdbf_app_fail
.L2936:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
.L2941:
	movl	$.LC111, %edi
	call	hrdbf_app_fail
.L2942:
	movl	$.LC105, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_indexon, .-hrdbf_app_indexon
	.section	.rodata.str1.8
	.align 8
.LC112:
	.string	"hbc: CDX direct character key field width must be <=240\n"
	.align 8
.LC113:
	.string	"hbc: DBF index read-only open rejected (subset, format, DBF mismatch, size or I/O)\n"
	.align 8
.LC114:
	.string	"hbc: structural CDX on a readonly=.F. open is outside this increment (index maintenance)\n"
	.align 8
.LC115:
	.string	"hbc: structural CDX present but not admitted (one tag, subset, size or format)\n"
	.align 8
.LC116:
	.string	"hbc: structural CDX on a shared=.T. open is outside this increment (index lock protocol)\n"
	.align 8
.LC117:
	.string	"hbc: DBF index on a shared=.T. open is outside this increment (index lock protocol)\n"
	.align 8
.LC118:
	.string	"hbc: DBF index only one index is supported\n"
	.text
	.p2align 4
	.globl	hrdbf_app_order_add
	.type	hrdbf_app_order_add, @function
hrdbf_app_order_add:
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
	je	.L2996
	leaq	-1(%rsi), %rax
	movq	%rsi, %rbx
	cmpq	$4090, %rax
	ja	.L2997
	xorl	%edx, %edx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2950:
	movzbl	(%rdi,%rax), %ecx
	testb	%cl, %cl
	je	.L2998
	movb	%cl, (%rsp,%rax)
	addq	$1, %rax
	cmpb	$47, %cl
	cmove	%rax, %rdx
	cmpq	%rbx, %rax
	jne	.L2950
	movq	%rbx, %rax
	xorl	%ecx, %ecx
	cmpq	%rbx, %rdx
	jnb	.L2953
	movl	$1, %esi
	.p2align 4,,10
	.p2align 3
.L2955:
	cmpb	$46, (%rdi,%rdx)
	cmove	%rdx, %rax
	cmove	%esi, %ecx
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	jne	.L2955
.L2953:
	imulq	$41576, %r10, %r8
	movl	hrdbf_wa_tab+33288(%r8), %r12d
	testl	%r12d, %r12d
	jne	.L2999
.L2956:
	imulq	$41576, %r10, %rax
	leaq	hrdbf_wa_tab(%rax), %rdx
	movl	hrdbf_wa_tab+41500(%rax), %eax
	testl	%eax, %eax
	jne	.L3000
	cmpq	$0, 33192(%rdx)
	jne	.L3001
	testl	%ecx, %ecx
	je	.L3002
.L2967:
	imulq	$41576, %r10, %rbp
	movb	$0, (%rsp,%rbx)
	leaq	hrdbf_wa_tab(%rbp), %r13
	addq	$hrdbf_wa_tab+33192, %rbp
	movq	%rbp, %rdi
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L2969
	movl	%r12d, %ecx
	movq	%r13, %rdx
	movq	%rsp, %rsi
	movq	%rbp, %rdi
	call	hrntx_file_open.part.0
	testl	%eax, %eax
	jne	.L3003
	movl	hrdbf_wa_cur(%rip), %esi
	xorl	%eax, %eax
	imulq	$41576, %rsi, %rcx
	.p2align 4,,10
	.p2align 3
.L2973:
	movzbl	(%rsp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37400(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %rbx
	jne	.L2973
	imulq	$41576, %rsi, %rsi
	movl	$1, hrdbf_wa_tab+33284(%rsi)
	call	hrdbf_app_top
.L2962:
	addq	$4104, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L2999:
	cmpq	%rax, hrdbf_wa_tab+37392(%r8)
	jne	.L2956
	testq	%rax, %rax
	je	.L2957
	movl	$1, %r9d
	xorl	%esi, %esi
	xorl	%r13d, %r13d
	.p2align 4,,10
	.p2align 3
.L2960:
	movzbl	(%rdi,%rsi), %edx
	leal	-97(%rdx), %ebp
	leal	-32(%rdx), %r11d
	cmpb	$26, %bpl
	cmovb	%r11d, %edx
	cmpb	%dl, hrdbf_wa_tab+33292(%r8,%rsi)
	cmovne	%r13d, %r9d
	addq	$1, %rsi
	cmpq	%rsi, %rax
	jne	.L2960
	testl	%r9d, %r9d
	je	.L2956
.L2957:
	imulq	$41576, %r10, %rdx
	movl	hrdbf_wa_tab+41496(%rdx), %eax
	addq	$hrdbf_wa_tab, %rdx
	cmpl	$1, %eax
	je	.L3004
	cmpl	$2, %eax
	je	.L3005
	cmpl	$3, %eax
	je	.L3006
	cmpl	$4, %eax
	jne	.L2956
	movl	$.LC116, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L3002:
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
	jmp	.L2967
.L3004:
	movl	$1, 33284(%rdx)
	call	hrdbf_app_top
	jmp	.L2962
.L2998:
	movl	$.LC108, %edi
	call	hrdbf_app_fail
.L3000:
	movl	$.LC117, %edi
	call	hrdbf_app_fail
.L3003:
	movl	hrdbf_wa_cur(%rip), %r10d
.L2969:
	imulq	$41576, %r10, %r10
	cmpl	$0, hrdbf_wa_tab+33288(%r10)
	je	.L2978
	cmpl	$3, %eax
	je	.L2977
.L2978:
	movl	$.LC113, %edi
.L2971:
	call	hrdbf_app_fail
.L2977:
	movl	$.LC112, %edi
	jmp	.L2971
.L3006:
	movl	$.LC115, %edi
	call	hrdbf_app_fail
.L3005:
	movl	$.LC114, %edi
	call	hrdbf_app_fail
.L3001:
	movl	$.LC118, %edi
	call	hrdbf_app_fail
.L2997:
	movl	$.LC107, %edi
	call	hrdbf_app_fail
.L2996:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_order_add, .-hrdbf_app_order_add
	.p2align 4
	.globl	hrdbf_app_order_clear
	.type	hrdbf_app_order_clear, @function
hrdbf_app_order_clear:
	endbr64
	movl	hrdbf_wa_cur(%rip), %esi
	pushq	%rbp
	pushq	%rbx
	imulq	$41576, %rsi, %rsi
	cmpb	$0, hrdbf_wa_tab+40(%rsi)
	je	.L3012
	leaq	hrdbf_wa_tab+33192(%rsi), %rbp
	leaq	hrdbf_wa_tab(%rsi), %rbx
	addq	$hrdbf_wa_tab+37400, %rsi
	movq	%rbp, %rdi
	call	hrntx_file_flush
	testl	%eax, %eax
	jne	.L3013
	movq	%rbp, %rdi
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L3014
	movl	$0, 33284(%rbx)
	movq	$0, 33272(%rbx)
	movb	$0, 37400(%rbx)
	popq	%rbx
	popq	%rbp
	ret
.L3012:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
.L3014:
	movl	$.LC89, %edi
	call	hrdbf_app_fail
.L3013:
	movl	$.LC96, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_order_clear, .-hrdbf_app_order_clear
	.p2align 4
	.globl	hrdbf_app_set_found
	.type	hrdbf_app_set_found, @function
hrdbf_app_set_found:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L3017
	xorl	%eax, %eax
	testq	%rdi, %rdi
	setne	%al
	movl	%eax, 33280(%rdx)
	ret
.L3017:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_set_found, .-hrdbf_app_set_found
	.p2align 4
	.globl	hrdbf_app_found
	.type	hrdbf_app_found, @function
hrdbf_app_found:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L3020
	movl	33280(%rdx), %eax
	ret
.L3020:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_found, .-hrdbf_app_found
	.section	.rodata.str1.8
	.align 8
.LC119:
	.string	"hbc: DBF index seek requires an open index\n"
	.text
	.p2align 4
	.globl	hrdbf_app_seek
	.type	hrdbf_app_seek, @function
hrdbf_app_seek:
	endbr64
	pushq	%rbp
	pushq	%rbx
	subq	$16, %rsp
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$41576, %rbp, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L3028
	leaq	hrdbf_wa_tab(%rax), %rbx
	cmpq	$0, 33192(%rbx)
	je	.L3023
	movl	33284(%rbx), %r8d
	testl	%r8d, %r8d
	je	.L3023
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
	call	hrntx_seek
	movl	%eax, %eax
	movq	%rax, 33272(%rbx)
	movl	12(%rsp), %eax
	movl	%eax, 33280(%rbx)
	call	hrdbf_app_order_sync
	movl	33288(%rbx), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.L3025
	movl	33216(%rbx), %eax
	testl	%eax, %eax
	sete	%al
.L3025:
	imulq	$41576, %rbp, %rbp
	movb	%al, hrdbf_wa_tab+38(%rbp)
	movslq	12(%rsp), %rax
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	ret
.L3023:
	movl	$.LC119, %edi
	call	hrdbf_app_fail
.L3028:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_seek, .-hrdbf_app_seek
	.section	.rodata.str1.8
	.align 8
.LC120:
	.string	"hbc: DBF index seek expects a character key value\n"
	.align 8
.LC121:
	.string	"hbc: DBF date seek on a descending timestamp index is unmeasured\n"
	.text
	.p2align 4
	.globl	hrdbf_app_seek_dyn
	.type	hrdbf_app_seek_dyn, @function
hrdbf_app_seek_dyn:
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
	je	.L3091
	movq	%rdi, %rbx
	movq	%rsi, %rdi
	leaq	hrdbf_wa_tab(%rcx), %rsi
	cmpq	$0, 33192(%rsi)
	je	.L3031
	movl	33284(%rsi), %esi
	testl	%esi, %esi
	je	.L3031
	movzbl	%bl, %eax
	leal	-2(%rax), %esi
	andl	$-3, %esi
	je	.L3092
	testl	%eax, %eax
	je	.L3046
	cmpl	$9, %eax
	je	.L3046
	cmpl	$5, %eax
	je	.L3093
	cmpl	$12, %eax
	je	.L3094
	addq	$hrdbf_wa_tab+33192, %rcx
	cmpl	$17, %eax
	sete	%sil
	cmpl	$11, %eax
	sete	%r8b
	orl	%r8d, %esi
	testq	%rdi, %rdi
	sete	%r8b
	andb	%sil, %r8b
	jne	.L3095
	cmpl	$17, %eax
	je	.L3096
	testb	%sil, %sil
	jne	.L3097
.L3056:
	imulq	$41576, %rdx, %rdx
	movl	24(%rcx), %eax
	movq	%rax, %r8
	leaq	hrdbf_wa_tab(%rdx), %rdi
	movq	%rax, hrdbf_wa_tab+33272(%rdx)
	movl	$0, hrdbf_wa_tab+33280(%rdx)
	call	hrdbf_app_order_sync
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
.L3092:
	testq	%rdi, %rdi
	je	.L3098
	movq	-8(%rdi), %rsi
	addq	$296, %rsp
	movq	%r13, %rcx
	movq	%r12, %rdx
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	jmp	hrdbf_app_seek
	.p2align 4,,10
	.p2align 3
.L3093:
	testq	%rbx, %rbx
	js	.L3099
.L3039:
	movq	%rdi, %xmm0
	comisd	.LC10(%rip), %xmm0
	movabsq	$9223372036854775807, %rdi
	jbe	.L3090
	.p2align 4,,10
	.p2align 3
.L3046:
	imulq	$41576, %rdx, %rdx
	movzwl	hrdbf_wa_tab+33220(%rdx), %esi
	movq	%rsp, %rdx
	call	hrdbf_app_pad_ll
	movq	%r13, %rcx
	movq	%r12, %rdx
	movq	%rsp, %rdi
	movq	%rax, %rsi
	call	hrdbf_app_seek
.L3029:
	addq	$296, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L3095:
	cmpl	$11, %eax
	jne	.L3056
	imulq	$41576, %rdx, %r9
	movzwl	hrdbf_wa_tab+33222(%r9), %eax
	cmpw	$2045, %ax
	ja	.L3056
	movzwl	%ax, %esi
	addq	$4, %rax
	salq	$4, %rax
	cmpb	$68, hrdbf_wa_tab+11(%r9,%rax)
	jne	.L3056
.L3051:
	imulq	$41576, %rdx, %rax
	addq	$4, %rsi
	salq	$4, %rsi
	movzbl	hrdbf_wa_tab+11(%rsi,%rax), %eax
	cmpb	$64, %al
	je	.L3063
	cmpb	$84, %al
	je	.L3063
	cmpb	$68, %al
	jne	.L3056
	testb	%r8b, %r8b
	je	.L3059
	movabsq	$2314885530818453536, %rax
	movq	%rsp, %rbp
	movq	%rax, (%rsp)
	.p2align 4,,10
	.p2align 3
.L3061:
	movq	%r13, %rcx
	movq	%r12, %rdx
	movl	$8, %esi
	movq	%rbp, %rdi
	call	hrdbf_app_seek
	jmp	.L3029
	.p2align 4,,10
	.p2align 3
.L3094:
	movzbl	%bh, %ebx
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rdi, %xmm0
	leal	-1(%rbx), %eax
	testl	%ebx, %ebx
	je	.L3044
	movsd	.LC0(%rip), %xmm1
	.p2align 4,,10
	.p2align 3
.L3045:
	divsd	%xmm1, %xmm0
	subl	$1, %eax
	jnb	.L3045
.L3044:
	comisd	.LC10(%rip), %xmm0
	movabsq	$9223372036854775807, %rdi
	ja	.L3046
.L3090:
	movsd	.LC11(%rip), %xmm1
	addq	$1, %rdi
	comisd	%xmm0, %xmm1
	ja	.L3046
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.L3100
	addsd	.LC12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.L3046
	.p2align 4,,10
	.p2align 3
.L3099:
	movq	(%rdi), %rdi
	jmp	.L3039
	.p2align 4,,10
	.p2align 3
.L3097:
	imulq	$41576, %rdx, %rax
	movzwl	hrdbf_wa_tab+33222(%rax), %eax
	movzwl	%ax, %esi
	cmpw	$2045, %ax
	ja	.L3056
	jmp	.L3051
	.p2align 4,,10
	.p2align 3
.L3096:
	movq	%rdi, %rax
	movl	%edi, %esi
	movq	%rsp, %rbp
	shrq	$32, %rax
	movl	%eax, %r8d
	orl	%edi, %eax
	je	.L3101
	movq	%rbp, %rdx
	movl	%r8d, %edi
	call	hrntx_ts_key.part.0
.L3055:
	movq	%r13, %rcx
	movq	%r12, %rdx
	movl	$17, %esi
	movq	%rbp, %rdi
	call	hrdbf_app_seek
	jmp	.L3029
	.p2align 4,,10
	.p2align 3
.L3100:
	subsd	.LC12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.L3046
	.p2align 4,,10
	.p2align 3
.L3063:
	imulq	$41576, %rdx, %rdx
	movl	hrdbf_wa_tab+33224(%rdx), %eax
	testl	%eax, %eax
	jg	.L3102
	movq	%rsp, %rbp
	leaq	7(%rsp), %rdx
	movl	$3435973837, %esi
	.p2align 4,,10
	.p2align 3
.L3058:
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
	jne	.L3058
	jmp	.L3061
.L3101:
	movq	%rbp, %rax
	leaq	17(%rsp), %rdx
	.p2align 4,,10
	.p2align 3
.L3054:
	movb	$48, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L3054
	jmp	.L3055
.L3059:
	movq	%rsp, %rbp
	leaq	7(%rsp), %rdx
	movl	$3435973837, %esi
	.p2align 4,,10
	.p2align 3
.L3060:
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
	jne	.L3060
	jmp	.L3061
.L3031:
	movl	$.LC119, %edi
	call	hrdbf_app_fail
.L3091:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
.L3098:
	movl	$.LC120, %edi
	call	hrdbf_app_fail
.L3102:
	movl	$.LC121, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_seek_dyn, .-hrdbf_app_seek_dyn
	.p2align 4
	.globl	hrdbf_app_recno
	.type	hrdbf_app_recno, @function
hrdbf_app_recno:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L3105
	movq	24(%rdx), %rax
	ret
.L3105:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_recno, .-hrdbf_app_recno
	.p2align 4
	.globl	hrdbf_app_valtype_pos
	.type	hrdbf_app_valtype_pos, @function
hrdbf_app_valtype_pos:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	addq	$3, %rdi
	salq	$4, %rdi
	imulq	$41576, %rax, %rax
	movzbl	hrdbf_wa_tab+11(%rdi,%rax), %edx
	movl	%edx, %ecx
	andl	$-5, %ecx
	cmpb	$66, %cl
	je	.L3108
	cmpb	$73, %dl
	jne	.L3110
.L3108:
	movl	$hrdbf_app_vt_n, %eax
.L3107:
	movl	$1, %edx
	ret
	.p2align 4,,10
	.p2align 3
.L3110:
	cmpb	$64, %dl
	jne	.L3111
.L3109:
	movl	$hrdbf_app_vt_t, %eax
	movl	$1, %edx
	ret
	.p2align 4,,10
	.p2align 3
.L3111:
	cmpb	$61, %dl
	je	.L3109
	leaq	hrdbf_wa_tab+11(%rdi,%rax), %rax
	jmp	.L3107
	.size	hrdbf_app_valtype_pos, .-hrdbf_app_valtype_pos
	.p2align 4
	.globl	hrdbf_app_lastrec
	.type	hrdbf_app_lastrec, @function
hrdbf_app_lastrec:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L3114
	movl	16(%rdx), %eax
	ret
.L3114:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_lastrec, .-hrdbf_app_lastrec
	.p2align 4
	.globl	hrdbf_app_reccount
	.type	hrdbf_app_reccount, @function
hrdbf_app_reccount:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	xorl	%r8d, %r8d
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L3115
	movl	hrdbf_wa_tab+16(%rax), %r8d
.L3115:
	movq	%r8, %rax
	ret
	.size	hrdbf_app_reccount, .-hrdbf_app_reccount
	.p2align 4
	.globl	hrdbf_app_fcount
	.type	hrdbf_app_fcount, @function
hrdbf_app_fcount:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L3120
	movzwl	36(%rdx), %eax
	ret
.L3120:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_fcount, .-hrdbf_app_fcount
	.p2align 4
	.globl	hrdbf_app_goto
	.type	hrdbf_app_goto, @function
hrdbf_app_goto:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rcx
	je	.L3127
	movl	$0, 33280(%rcx)
	testq	%rdi, %rdi
	jle	.L3123
	movl	16(%rcx), %ecx
	xorl	%edx, %edx
	cmpq	%rdi, %rcx
	jb	.L3123
.L3124:
	imulq	$41576, %rax, %rax
	addq	$hrdbf_wa_tab, %rax
	cmpq	$0, 33192(%rax)
	movq	%rdi, 24(%rax)
	movb	%dl, 39(%rax)
	movb	%dl, 38(%rax)
	je	.L3121
	movl	33284(%rax), %eax
	testl	%eax, %eax
	jne	.L3128
.L3121:
	ret
	.p2align 4,,10
	.p2align 3
.L3123:
	imulq	$41576, %rax, %rdx
	movl	hrdbf_wa_tab+16(%rdx), %edi
	movl	$1, %edx
	addq	$1, %rdi
	jmp	.L3124
	.p2align 4,,10
	.p2align 3
.L3128:
	jmp	hrdbf_app_cursor_replant
.L3127:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_goto, .-hrdbf_app_goto
	.p2align 4
	.globl	hrdbf_app_ordselect
	.type	hrdbf_app_ordselect, @function
hrdbf_app_ordselect:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rcx
	je	.L3138
	testq	%rdi, %rdi
	jle	.L3131
	cmpq	$0, 33192(%rcx)
	je	.L3139
	cmpq	$1, %rdi
	jne	.L3131
	movl	$1, 33284(%rcx)
	movq	24(%rcx), %rdi
	jmp	hrdbf_app_cursor_replant
	.p2align 4,,10
	.p2align 3
.L3139:
	movl	41496(%rcx), %edx
	cmpl	$2, %edx
	je	.L3140
	cmpl	$3, %edx
	je	.L3141
	cmpl	$4, %edx
	je	.L3142
.L3131:
	imulq	$41576, %rax, %rax
	movl	$0, hrdbf_wa_tab+33284(%rax)
	ret
.L3138:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
.L3142:
	movl	$.LC116, %edi
	call	hrdbf_app_fail
.L3141:
	movl	$.LC115, %edi
	call	hrdbf_app_fail
.L3140:
	movl	$.LC114, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_ordselect, .-hrdbf_app_ordselect
	.p2align 4
	.globl	hrdbf_app_bof
	.type	hrdbf_app_bof, @function
hrdbf_app_bof:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L3145
	movzbl	38(%rdx), %eax
	ret
.L3145:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_bof, .-hrdbf_app_bof
	.p2align 4
	.globl	hrdbf_app_eof
	.type	hrdbf_app_eof, @function
hrdbf_app_eof:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L3148
	movzbl	39(%rdx), %eax
	ret
.L3148:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_eof, .-hrdbf_app_eof
	.p2align 4
	.globl	hrdbf_app_deleted
	.type	hrdbf_app_deleted, @function
hrdbf_app_deleted:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rcx
	je	.L3153
	movq	24(%rcx), %rdx
	movl	16(%rcx), %esi
	xorl	%r8d, %r8d
	cmpq	%rsi, %rdx
	ja	.L3149
	movzwl	34(%rcx), %esi
	subq	$1, %rdx
	movzwl	32(%rcx), %ecx
	xorl	%r8d, %r8d
	imulq	%rsi, %rdx
	addq	hrdbf_wa_tab(%rax), %rdx
	cmpb	$42, (%rdx,%rcx)
	sete	%r8b
.L3149:
	movq	%r8, %rax
	ret
.L3153:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_deleted, .-hrdbf_app_deleted
	.p2align 4
	.globl	hrdbf_app_get
	.type	hrdbf_app_get, @function
hrdbf_app_get:
	endbr64
	jmp	hrdbf_app_get_ord
	.size	hrdbf_app_get, .-hrdbf_app_get
	.p2align 4
	.globl	hrdbf_app_get_name
	.type	hrdbf_app_get_name, @function
hrdbf_app_get_name:
	endbr64
	pushq	%rbp
	movq	%rsi, %r9
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$41576, %rsi, %rsi
	cmpb	$0, hrdbf_wa_tab+40(%rsi)
	je	.L3156
	movzwl	hrdbf_wa_tab+36(%rsi), %ebx
	movq	%rdi, %r10
	testl	%ebx, %ebx
	je	.L3158
	movq	%rdx, %rbp
	addq	$hrdbf_wa_tab+64, %rsi
	xorl	%r11d, %r11d
	.p2align 4,,10
	.p2align 3
.L3168:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L3159:
	cmpb	$0, (%rsi,%rax)
	je	.L3160
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L3159
.L3160:
	cmpq	%rax, %r9
	je	.L3178
.L3162:
	addl	$1, %r11d
	addq	$16, %rsi
	cmpl	%r11d, %ebx
	jne	.L3168
.L3158:
	movq	%r9, %rsi
	movq	%r10, %rdi
	call	hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.L3178:
	testq	%r9, %r9
	je	.L3163
	xorl	%ecx, %ecx
	jmp	.L3167
	.p2align 4,,10
	.p2align 3
.L3179:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.L3163
.L3167:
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
	je	.L3179
	cmpq	%rcx, %r9
	jne	.L3162
.L3163:
	addq	$8, %rsp
	movq	%rbp, %rsi
	leal	1(%r11), %edi
	popq	%rbx
	popq	%rbp
	jmp	hrdbf_app_get_ord
.L3156:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_get_name, .-hrdbf_app_get_name
	.section	.rodata.str1.8
	.align 8
.LC122:
	.string	"hbc: DBF field write requires a readonly=.F. open\n"
	.align 8
.LC123:
	.string	"hbc: DBF record mutation on a table with a modification stamp is outside this increment\n"
	.align 8
.LC124:
	.string	"hbc: DBF field ordinal outside the open area\n"
	.align 8
.LC125:
	.string	"hbc: DBF memo write requires a writable memo table open\n"
	.align 8
.LC126:
	.string	"hbc: DBF memo write commit failed\n"
	.align 8
.LC127:
	.string	"hbc: DBF field write type mismatch\n"
	.align 8
.LC128:
	.string	"hbc: DBF field write encoding rejected\n"
	.align 8
.LC129:
	.string	"hbc: DBF field write commit failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_fieldput
	.type	hrdbf_app_fieldput, @function
hrdbf_app_fieldput:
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
	je	.L3297
	leaq	hrdbf_wa_tab(%rcx), %r13
	movl	32992(%r13), %eax
	testl	%eax, %eax
	je	.L3182
	movq	%rdx, %r8
	movzwl	36(%r13), %edx
	movq	%rdi, %r12
	movq	%rdx, %rdi
	testl	%edx, %edx
	je	.L3184
	subl	$1, %edx
	leaq	hrdbf_wa_tab+75(%rcx), %rax
	salq	$4, %rdx
	leaq	hrdbf_wa_tab+91(%rcx,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.L3186:
	cmpb	$61, (%rax)
	je	.L3298
	addq	$16, %rax
	cmpq	%rdx, %rax
	jne	.L3186
	testq	%r12, %r12
	jle	.L3184
	cmpq	%r12, %rdi
	jl	.L3184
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
	je	.L3188
	ja	.L3189
	cmpb	$67, %al
	je	.L3190
	jbe	.L3299
	cmpb	$68, %al
	jne	.L3300
	cmpl	$11, %r10d
	je	.L3301
.L3218:
	cmpl	$1, %r10d
	jne	.L3194
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_blank
.L3207:
	cmpl	$3, %eax
	je	.L3194
	testl	%eax, %eax
	jne	.L3302
.L3220:
	imulq	$41576, %rbx, %rbx
	movq	%r13, %rdi
	addq	$hrdbf_wa_tab, %rbx
	movq	24(%rbx), %rsi
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.L3303
	cmpq	$0, 33192(%rbx)
	je	.L3180
	movzwl	33222(%rbx), %eax
	addq	$1, %rax
	cmpq	%r12, %rax
	je	.L3304
.L3180:
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L3189:
	cmpb	$77, %al
	je	.L3197
	jbe	.L3305
	cmpb	$78, %al
	je	.L3196
	cmpb	$84, %al
	jne	.L3194
.L3192:
	cmpl	$17, %r10d
	je	.L3306
	cmpl	$11, %r10d
	jne	.L3194
	movl	%r8d, %esi
	xorl	%edx, %edx
	testl	%r8d, %r8d
	je	.L3216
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
	jbe	.L3307
	movabsq	$737869762948382065, %rdx
	movq	%rcx, %rdi
	shrq	$4, %rdi
	movq	%rdi, %rax
	mulq	%rdx
	leaq	(%rdx,%rdx,4), %rax
	movq	%rdx, %rdi
	leaq	-457(%r8), %rdx
	movabsq	$-3689348814741910323, %r8
	leaq	(%rax,%rax,4), %rax
	salq	$4, %rax
	subq	%rax, %rcx
	movq	%rdx, %rax
	mulq	%r8
	shrq	$2, %rdx
.L3247:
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
	movabsq	$2951479051793528259, %rdx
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
.L3216:
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_ts
	jmp	.L3207
	.p2align 4,,10
	.p2align 3
.L3305:
	cmpb	$76, %al
	jne	.L3194
	cmpl	$3, %r10d
	jne	.L3218
	imulq	$41576, %rbx, %rax
	addq	$4, %r9
	salq	$4, %r9
	cmpq	$1, %r8
	movzwl	hrdbf_wa_tab+14(%r9,%rax), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, 0(%rbp,%rdx)
	jmp	.L3220
	.p2align 4,,10
	.p2align 3
.L3300:
	cmpb	$70, %al
	jne	.L3194
.L3196:
	cmpl	$12, %r10d
	je	.L3308
	testl	%r10d, %r10d
	je	.L3251
	cmpl	$9, %r10d
	je	.L3251
	cmpl	$5, %r10d
	jne	.L3218
	testq	%rsi, %rsi
	jns	.L3212
	movq	(%r8), %r8
.L3212:
	movq	%r8, %xmm0
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_number_double
	jmp	.L3207
	.p2align 4,,10
	.p2align 3
.L3299:
	cmpb	$64, %al
	je	.L3192
	cmpb	$66, %al
	jne	.L3194
	cmpl	$12, %r10d
	je	.L3309
	testl	%r10d, %r10d
	je	.L3252
	cmpl	$9, %r10d
	je	.L3252
	cmpl	$5, %r10d
	jne	.L3194
	testq	%rsi, %rsi
	js	.L3310
.L3228:
	imulq	$41576, %rbx, %rax
	addq	$4, %r9
	salq	$4, %r9
	leaq	hrdbf_wa_tab(%r9,%rax), %rax
	cmpb	$8, 12(%rax)
	movzwl	14(%rax), %edx
	jne	.L3194
	xorl	%eax, %eax
	leaq	0(%rbp,%rdx), %rsi
	.p2align 4,,10
	.p2align 3
.L3229:
	leal	0(,%rax,8), %ecx
	movq	%r8, %rdx
	shrq	%cl, %rdx
	movb	%dl, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L3229
	jmp	.L3220
.L3304:
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	jmp	hrdbf_app_rebuild_index
	.p2align 4,,10
	.p2align 3
.L3197:
	leal	-2(%r10), %eax
	andl	$-3, %eax
	jne	.L3239
	movq	-8(%r8), %r9
	testq	%r9, %r9
	je	.L3292
	cmpb	$0, 33024(%rdx)
	je	.L3242
	leaq	12(%rsp), %rcx
	movq	%r9, %rdx
	movq	%r8, %rsi
	movq	%r13, %rdi
	call	hrdbf_file_write_memo.part.0
	cmpl	$6, %eax
	je	.L3242
	testl	%eax, %eax
	jne	.L3311
	movl	12(%rsp), %edx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_memo_ptr
	jmp	.L3207
.L3239:
	cmpl	$1, %r10d
	jne	.L3194
.L3292:
	xorl	%edx, %edx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_memo_ptr
	jmp	.L3207
.L3188:
	cmpb	$8, 12(%rcx)
	je	.L3312
	cmpl	$12, %r10d
	je	.L3313
	testl	%r10d, %r10d
	je	.L3254
	cmpl	$9, %r10d
	je	.L3254
	cmpl	$5, %r10d
	jne	.L3194
	testq	%rsi, %rsi
	jns	.L3238
	movq	(%r8), %r8
.L3238:
	movq	%r8, %xmm0
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_int32_double
	jmp	.L3207
	.p2align 4,,10
	.p2align 3
.L3190:
	leal	-2(%r10), %eax
	andl	$-3, %eax
	jne	.L3218
	movzbl	12(%rcx), %edx
	movq	-8(%r8), %rax
	movzwl	14(%rcx), %edi
	addq	%rbp, %rdi
	cmpq	%rax, %rdx
	cmovbe	%rdx, %rax
	testq	%rax, %rax
	je	.L3201
	movq	%rdi, %rcx
	leaq	(%r8,%rax), %rsi
	subq	%r8, %rcx
	.p2align 4,,10
	.p2align 3
.L3202:
	movzbl	(%r8), %edx
	movb	%dl, (%rcx,%r8)
	addq	$1, %r8
	cmpq	%r8, %rsi
	jne	.L3202
	imulq	$41576, %rbx, %rcx
	leaq	4(%r9), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+12(%rdx,%rcx), %edx
.L3201:
	cmpq	%rax, %rdx
	jbe	.L3220
	imulq	$41576, %rbx, %rcx
	leaq	4(%r9), %rdx
	salq	$4, %rdx
	leaq	hrdbf_wa_tab(%rdx,%rcx), %rcx
	.p2align 4,,10
	.p2align 3
.L3204:
	movb	$32, (%rdi,%rax)
	movzbl	12(%rcx), %edx
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.L3204
	jmp	.L3220
.L3309:
	movl	%esi, %eax
	pxor	%xmm0, %xmm0
	movzbl	%ah, %esi
	cvtsi2sdq	%r8, %xmm0
	leal	-1(%rsi), %eax
	testl	%esi, %esi
	je	.L3222
	movsd	.LC0(%rip), %xmm1
	.p2align 4,,10
	.p2align 3
.L3223:
	divsd	%xmm1, %xmm0
	subl	$1, %eax
	jnb	.L3223
.L3222:
	imulq	$41576, %rbx, %rax
	addq	$4, %r9
	salq	$4, %r9
	leaq	hrdbf_wa_tab(%r9,%rax), %rax
	cmpb	$8, 12(%rax)
	movzwl	14(%rax), %edx
	jne	.L3194
	movzwl	%dx, %ecx
	movq	%xmm0, %rax
	xorl	%edx, %edx
	leaq	0(%rbp,%rcx), %rsi
.L3224:
	leal	0(,%rdx,8), %ecx
	movq	%rax, %rdi
	shrq	%cl, %rdi
	movb	%dil, (%rsi,%rdx)
	addq	$1, %rdx
	cmpq	$8, %rdx
	jne	.L3224
	jmp	.L3220
.L3307:
	movabsq	$737869762948382065, %rdx
	subq	$1, %rcx
	movq	%rcx, %rdi
	shrq	$4, %rdi
	movq	%rdi, %rax
	mulq	%rdx
	leaq	(%rdx,%rdx,4), %rax
	movq	%rdx, %rdi
	leaq	1379(%r8), %rdx
	movabsq	$-3689348814741910323, %r8
	leaq	(%rax,%rax,4), %rax
	salq	$4, %rax
	subq	%rax, %rcx
	movq	%rdx, %rax
	mulq	%r8
	shrq	$2, %rdx
	jmp	.L3247
.L3308:
	movl	%esi, %eax
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	movzbl	%ah, %ecx
	call	hrdbf_write_number_scaled
	jmp	.L3207
.L3306:
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_ts
	jmp	.L3207
.L3301:
	movl	%r8d, %edx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_date
	jmp	.L3207
.L3310:
	movq	(%r8), %r8
	jmp	.L3228
.L3254:
	xorl	%ecx, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_int32_scaled
	jmp	.L3207
.L3312:
	cmpl	$12, %r10d
	je	.L3314
	testl	%r10d, %r10d
	je	.L3253
	cmpl	$9, %r10d
	je	.L3253
	cmpl	$5, %r10d
	jne	.L3194
	testq	%rsi, %rsi
	jns	.L3234
	movq	(%r8), %r8
.L3234:
	movq	%r8, %xmm0
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_int64_double
	jmp	.L3207
.L3251:
	xorl	%ecx, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_number_scaled
	jmp	.L3207
.L3252:
	imulq	$41576, %rbx, %rdx
	leaq	4(%r9), %rax
	salq	$4, %rax
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	cmpb	$8, 12(%rax)
	movzwl	14(%rax), %edx
	jne	.L3194
	pxor	%xmm2, %xmm2
	xorl	%eax, %eax
	leaq	0(%rbp,%rdx), %rsi
	cvtsi2sdq	%r8, %xmm2
	movq	%xmm2, %rdi
.L3227:
	leal	0(,%rax,8), %ecx
	movq	%rdi, %rdx
	shrq	%cl, %rdx
	movb	%dl, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L3227
	jmp	.L3220
.L3313:
	movl	%esi, %eax
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	movzbl	%ah, %ecx
	call	hrdbf_write_int32_scaled
	jmp	.L3207
.L3253:
	xorl	%ecx, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_int64_scaled
	jmp	.L3207
.L3314:
	movl	%esi, %eax
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	movzbl	%ah, %ecx
	call	hrdbf_write_int64_scaled
	jmp	.L3207
.L3298:
	movl	$.LC123, %edi
	call	hrdbf_app_fail
.L3242:
	movl	$.LC125, %edi
	call	hrdbf_app_fail
.L3194:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
.L3311:
	movl	$.LC126, %edi
	call	hrdbf_app_fail
.L3303:
	movl	$.LC129, %edi
	call	hrdbf_app_fail
.L3184:
	movl	$.LC124, %edi
	call	hrdbf_app_fail
.L3182:
	movl	$.LC122, %edi
	call	hrdbf_app_fail
.L3297:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
.L3302:
	movl	$.LC128, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_fieldput, .-hrdbf_app_fieldput
	.section	.rodata.str1.8
	.align 8
.LC130:
	.string	"hbc: DBF delete/recall requires a readonly=.F. open\n"
	.align 8
.LC131:
	.string	"hbc: DBF delete commit failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_delete
	.type	hrdbf_app_delete, @function
hrdbf_app_delete:
	endbr64
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$41576, %rsi, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.L3329
	movl	32992(%rax), %ecx
	testl	%ecx, %ecx
	je	.L3330
	movq	24(%rax), %rcx
	movl	16(%rax), %edi
	cmpq	%rdi, %rcx
	jbe	.L3331
.L3315:
	ret
	.p2align 4,,10
	.p2align 3
.L3331:
	movzwl	36(%rax), %edi
	testl	%edi, %edi
	je	.L3319
	subl	$1, %edi
	leaq	hrdbf_wa_tab+75(%rdx), %rax
	salq	$4, %rdi
	leaq	hrdbf_wa_tab+91(%rdx,%rdi), %rdx
	.p2align 4,,10
	.p2align 3
.L3321:
	cmpb	$61, (%rax)
	je	.L3332
	addq	$16, %rax
	cmpq	%rdx, %rax
	jne	.L3321
.L3319:
	imulq	$41576, %rsi, %rsi
	subq	$1, %rcx
	movzwl	hrdbf_wa_tab+34(%rsi), %eax
	leaq	hrdbf_wa_tab(%rsi), %rdi
	imulq	%rax, %rcx
	movzwl	hrdbf_wa_tab+32(%rsi), %eax
	addq	hrdbf_wa_tab+32960(%rsi), %rcx
	movb	$42, (%rcx,%rax)
	movq	24(%rdi), %rsi
	call	hrdbf_file_write_record
	testl	%eax, %eax
	je	.L3315
	movl	$.LC131, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L3332:
	movl	$.LC123, %edi
	call	hrdbf_app_fail
.L3330:
	movl	$.LC130, %edi
	call	hrdbf_app_fail
.L3329:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_delete, .-hrdbf_app_delete
	.section	.rodata.str1.8
	.align 8
.LC132:
	.string	"hbc: DBF recall commit failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_recall
	.type	hrdbf_app_recall, @function
hrdbf_app_recall:
	endbr64
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$41576, %rsi, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.L3347
	movl	32992(%rax), %ecx
	testl	%ecx, %ecx
	je	.L3348
	movq	24(%rax), %rcx
	movl	16(%rax), %edi
	cmpq	%rdi, %rcx
	jbe	.L3349
.L3333:
	ret
	.p2align 4,,10
	.p2align 3
.L3349:
	movzwl	36(%rax), %edi
	testl	%edi, %edi
	je	.L3337
	subl	$1, %edi
	leaq	hrdbf_wa_tab+75(%rdx), %rax
	salq	$4, %rdi
	leaq	hrdbf_wa_tab+91(%rdx,%rdi), %rdx
	.p2align 4,,10
	.p2align 3
.L3339:
	cmpb	$61, (%rax)
	je	.L3350
	addq	$16, %rax
	cmpq	%rdx, %rax
	jne	.L3339
.L3337:
	imulq	$41576, %rsi, %rsi
	subq	$1, %rcx
	movzwl	hrdbf_wa_tab+34(%rsi), %eax
	leaq	hrdbf_wa_tab(%rsi), %rdi
	imulq	%rax, %rcx
	movzwl	hrdbf_wa_tab+32(%rsi), %eax
	addq	hrdbf_wa_tab+32960(%rsi), %rcx
	movb	$32, (%rcx,%rax)
	movq	24(%rdi), %rsi
	call	hrdbf_file_write_record
	testl	%eax, %eax
	je	.L3333
	movl	$.LC132, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L3350:
	movl	$.LC123, %edi
	call	hrdbf_app_fail
.L3348:
	movl	$.LC130, %edi
	call	hrdbf_app_fail
.L3347:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_recall, .-hrdbf_app_recall
	.p2align 4
	.globl	hrdbf_app_commit
	.type	hrdbf_app_commit, @function
hrdbf_app_commit:
	endbr64
	ret
	.size	hrdbf_app_commit, .-hrdbf_app_commit
	.p2align 4
	.globl	hrdbf_app_set_name
	.type	hrdbf_app_set_name, @function
hrdbf_app_set_name:
	endbr64
	movq	%rsi, %r9
	movl	hrdbf_wa_cur(%rip), %esi
	pushq	%r12
	pushq	%rbp
	imulq	$41576, %rsi, %rsi
	pushq	%rbx
	cmpb	$0, hrdbf_wa_tab+40(%rsi)
	je	.L3379
	leaq	hrdbf_wa_tab(%rsi), %rax
	movl	32992(%rax), %r8d
	testl	%r8d, %r8d
	je	.L3354
	movzwl	36(%rax), %ebx
	movq	%rdi, %r10
	testl	%ebx, %ebx
	je	.L3356
	movq	%rdx, %r11
	leal	-1(%rbx), %edx
	leaq	hrdbf_wa_tab+75(%rsi), %rax
	movq	%rcx, %r12
	salq	$4, %rdx
	leaq	hrdbf_wa_tab+91(%rsi,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.L3358:
	cmpb	$61, (%rax)
	je	.L3380
	addq	$16, %rax
	cmpq	%rdx, %rax
	jne	.L3358
	addq	$hrdbf_wa_tab+64, %rsi
	xorl	%ebp, %ebp
	.p2align 4,,10
	.p2align 3
.L3368:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L3359:
	cmpb	$0, (%rsi,%rax)
	je	.L3360
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L3359
.L3360:
	cmpq	%rax, %r9
	je	.L3381
.L3362:
	addl	$1, %ebp
	addq	$16, %rsi
	cmpl	%ebx, %ebp
	jne	.L3368
.L3356:
	movq	%r9, %rsi
	movq	%r10, %rdi
	call	hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.L3381:
	testq	%r9, %r9
	je	.L3363
	xorl	%ecx, %ecx
	jmp	.L3367
	.p2align 4,,10
	.p2align 3
.L3382:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.L3363
.L3367:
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
	je	.L3382
	cmpq	%r9, %rcx
	jne	.L3362
.L3363:
	popq	%rbx
	leal	1(%rbp), %edi
	movq	%r12, %rdx
	popq	%rbp
	movq	%r11, %rsi
	popq	%r12
	jmp	hrdbf_app_fieldput
.L3380:
	movl	$.LC123, %edi
	call	hrdbf_app_fail
.L3354:
	movl	$.LC122, %edi
	call	hrdbf_app_fail
.L3379:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_set_name, .-hrdbf_app_set_name
	.section	.rodata.str1.1
.LC133:
	.string	"hbc: DBF append failed\n"
	.section	.rodata.str1.8
	.align 8
.LC134:
	.string	"hbc: DBF append blank fill failed\n"
	.align 8
.LC135:
	.string	"hbc: DBF append blank commit failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_append
	.type	hrdbf_app_append, @function
hrdbf_app_append:
	endbr64
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$24, %rsp
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$41576, %rbp, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.L3409
	leaq	hrdbf_wa_tab(%rdx), %rax
	movl	32992(%rax), %ecx
	testl	%ecx, %ecx
	je	.L3385
	movzwl	36(%rax), %ecx
	testl	%ecx, %ecx
	je	.L3387
	subl	$1, %ecx
	leaq	hrdbf_wa_tab+75(%rdx), %rax
	salq	$4, %rcx
	leaq	hrdbf_wa_tab+91(%rdx,%rcx), %rdx
	.p2align 4,,10
	.p2align 3
.L3389:
	cmpb	$61, (%rax)
	je	.L3410
	addq	$16, %rax
	cmpq	%rdx, %rax
	jne	.L3389
.L3387:
	imulq	$41576, %rbp, %rbx
	cmpb	$0, hrdbf_wa_tab+33008(%rbx)
	leaq	hrdbf_wa_tab(%rbx), %r12
	je	.L3391
	leaq	12(%rsp), %rsi
	movq	%r12, %rdi
	call	hrdbf_file_append.part.0
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.L3391
	movl	12(%rsp), %r13d
	movzwl	34(%r12), %eax
	leaq	hrdbf_wa_tab+64(%rbx), %r9
	leal	-1(%r13), %edi
	imulq	%rax, %rdi
	movzwl	32(%r12), %eax
	addq	%rax, %rdi
	addq	32960(%r12), %rdi
	cmpw	$0, 36(%r12)
	je	.L3397
	.p2align 4,,10
	.p2align 3
.L3396:
	movq	%r9, %rsi
	call	hrdbf_write_blank
	testl	%eax, %eax
	je	.L3395
	cmpl	$3, %eax
	jne	.L3411
.L3395:
	movzwl	hrdbf_wa_tab+36(%rbx), %eax
	addl	$1, %r8d
	addq	$16, %r9
	cmpl	%r8d, %eax
	ja	.L3396
.L3397:
	movq	%r13, %rsi
	movq	%r12, %rdi
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.L3412
	imulq	$41576, %rbp, %rbp
	movl	$0, hrdbf_wa_tab+33280(%rbp)
	call	hrdbf_app_rebuild_index
	addq	$24, %rsp
	movq	%r13, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L3391:
	movl	$.LC133, %edi
	call	hrdbf_app_fail
.L3410:
	movl	$.LC123, %edi
	call	hrdbf_app_fail
.L3411:
	movl	$.LC134, %edi
	call	hrdbf_app_fail
.L3412:
	movl	$.LC135, %edi
	call	hrdbf_app_fail
.L3385:
	movl	$.LC122, %edi
	call	hrdbf_app_fail
.L3409:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_append, .-hrdbf_app_append
	.section	.rodata.str1.8
	.align 8
.LC136:
	.string	"hbc: DBF scalar render rejected\n"
	.text
	.p2align 4
	.globl	hrdbf_app_render
	.type	hrdbf_app_render, @function
hrdbf_app_render:
	endbr64
	subq	$24, %rsp
	movl	$256, %ecx
	movq	$0, 8(%rsp)
	leaq	8(%rsp), %r8
	call	hrv_render
	testl	%eax, %eax
	jne	.L3416
	movq	8(%rsp), %rax
	addq	$24, %rsp
	ret
.L3416:
	movl	$.LC136, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_render, .-hrdbf_app_render
	.section	.rodata.str1.8
	.align 8
.LC137:
	.string	"hbc: DBF decimal numeric cannot enter I64 operation\n"
	.align 8
.LC138:
	.string	"hbc: DBF scalar cannot enter I64 operation\n"
	.text
	.p2align 4
	.globl	hrdbf_app_integer
	.type	hrdbf_app_integer, @function
hrdbf_app_integer:
	endbr64
	subq	$8, %rsp
	movq	%rdi, %r9
	movq	%rsi, %r10
	call	hrv_validate
	testl	%eax, %eax
	jne	.L3418
	movzbl	%r9b, %eax
	cmpb	$12, %r9b
	je	.L3434
	testl	%eax, %eax
	je	.L3426
	cmpl	$9, %eax
	jne	.L3422
.L3426:
	movq	%r10, %rax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L3434:
	testl	$65280, %r9d
	je	.L3426
.L3421:
	movl	$.LC137, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L3418:
	cmpl	$2, %eax
	je	.L3421
.L3422:
	movl	$.LC138, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_integer, .-hrdbf_app_integer
	.section	.rodata.str1.8
	.align 8
.LC139:
	.string	"hbc: DBF scalar comparison is outside this increment\n"
	.text
	.p2align 4
	.globl	hrdbf_app_equal
	.type	hrdbf_app_equal, @function
hrdbf_app_equal:
	endbr64
	subq	$24, %rsp
	leaq	12(%rsp), %r8
	call	hrv_equal
	testl	%eax, %eax
	jne	.L3438
	movslq	12(%rsp), %rax
	addq	$24, %rsp
	ret
.L3438:
	movl	$.LC139, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_equal, .-hrdbf_app_equal
	.section	.rodata.str1.8
	.align 8
.LC140:
	.string	"hbc: DBF invalid Date comparison\n"
	.text
	.p2align 4
	.globl	hrdbf_app_compare
	.type	hrdbf_app_compare, @function
hrdbf_app_compare:
	endbr64
	subq	$40, %rsp
	movq	%rsi, %r9
	cmpb	$11, %dil
	jne	.L3440
	cmpb	$11, %dl
	je	.L3447
.L3440:
	leaq	24(%rsp), %r8
	movq	%r9, %rsi
	call	hrv_compare
	testl	%eax, %eax
	jne	.L3448
	movq	24(%rsp), %rax
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L3447:
	movq	%rcx, 8(%rsp)
	movq	%rdx, (%rsp)
	call	hrv_validate
	movq	(%rsp), %rdx
	movq	8(%rsp), %rcx
	testl	%eax, %eax
	jne	.L3442
	movq	%rdx, %rdi
	movq	%rcx, %rsi
	movq	%rcx, (%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L3442
	movq	(%rsp), %rcx
	xorl	%eax, %eax
	movq	$-1, %rdx
	cmpq	%rcx, %r9
	seta	%al
	cmovb	%rdx, %rax
	addq	$40, %rsp
	ret
.L3448:
	movl	$.LC139, %edi
	call	hrdbf_app_fail
.L3442:
	movl	$.LC140, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_compare, .-hrdbf_app_compare
	.section	.rodata.str1.8
	.align 8
.LC141:
	.string	"hbc: DBF scalar Empty rejected\n"
	.text
	.p2align 4
	.globl	hrdbf_app_empty
	.type	hrdbf_app_empty, @function
hrdbf_app_empty:
	endbr64
	movzbl	%dil, %eax
	leal	-2(%rax), %edx
	andl	$-3, %edx
	jne	.L3450
	movq	-8(%rsi), %rdx
	testq	%rdx, %rdx
	je	.L3458
	movabsq	$-4294977025, %rcx
	addq	%rsi, %rdx
	jmp	.L3452
	.p2align 4,,10
	.p2align 3
.L3469:
	btq	%rax, %rcx
	jc	.L3462
	addq	$1, %rsi
	cmpq	%rsi, %rdx
	je	.L3458
.L3452:
	movzbl	(%rsi), %eax
	cmpb	$32, %al
	jbe	.L3469
.L3462:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L3450:
	cmpl	$8, %eax
	je	.L3470
	cmpl	$5, %eax
	je	.L3471
	cmpl	$7, %eax
	je	.L3462
	subq	$24, %rsp
	leaq	12(%rsp), %rdx
	call	hrv_empty
	testl	%eax, %eax
	jne	.L3472
	movslq	12(%rsp), %rax
	addq	$24, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L3458:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L3470:
	movl	$1, %eax
	testq	%rsi, %rsi
	je	.L3466
	xorl	%eax, %eax
	cmpq	$0, -8(%rsi)
	sete	%al
	ret
.L3466:
	ret
	.p2align 4,,10
	.p2align 3
.L3471:
	testq	%rdi, %rdi
	js	.L3473
.L3456:
	movq	%rsi, %xmm0
	xorl	%eax, %eax
	movl	$0, %edx
	ucomisd	.LC9(%rip), %xmm0
	setnp	%al
	cmovne	%rdx, %rax
	ret
.L3473:
	movq	(%rsi), %rsi
	jmp	.L3456
.L3472:
	movl	$.LC141, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_empty, .-hrdbf_app_empty
	.section	.rodata.str1.8
	.align 8
.LC142:
	.string	"hbc: DBF arithmetic division by zero\n"
	.align 8
.LC143:
	.string	"hbc: DBF arithmetic on a NIL or non-numeric operand\n"
	.section	.rodata.str1.1
.LC144:
	.string	"hbc: DBF arithmetic rejected\n"
	.text
	.p2align 4
	.globl	hrdbf_app_arith
	.type	hrdbf_app_arith, @function
hrdbf_app_arith:
	endbr64
	subq	$24, %rsp
	movq	%rsp, %r9
	call	hrv_arith
	cmpl	$5, %eax
	je	.L3479
	cmpl	$1, %eax
	je	.L3480
	testl	%eax, %eax
	jne	.L3481
	movq	(%rsp), %rax
	movq	8(%rsp), %rdx
	addq	$24, %rsp
	ret
.L3479:
	movl	$.LC142, %edi
	call	hrdbf_app_fail
.L3481:
	movl	$.LC144, %edi
	call	hrdbf_app_fail
.L3480:
	movl	$.LC143, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_arith, .-hrdbf_app_arith
	.section	.rodata.str1.8
	.align 8
.LC145:
	.string	"hbc: DBF-active dynamic scalar consumer is outside the admitted subset\n"
	.text
	.p2align 4
	.globl	hrdbf_app_unsupported
	.type	hrdbf_app_unsupported, @function
hrdbf_app_unsupported:
	endbr64
	movl	$.LC145, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_unsupported, .-hrdbf_app_unsupported
	.p2align 4
	.globl	hrdbf_app_fieldpos
	.type	hrdbf_app_fieldpos, @function
hrdbf_app_fieldpos:
	endbr64
	movq	%rdi, %r11
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$41576, %rdi, %rdi
	cmpb	$0, hrdbf_wa_tab+40(%rdi)
	je	.L3497
	pushq	%rbp
	movzwl	hrdbf_wa_tab+36(%rdi), %ebp
	pushq	%rbx
	testl	%ebp, %ebp
	je	.L3498
	movq	%rsi, %rbx
	addq	$hrdbf_wa_tab+64, %rdi
	xorl	%r10d, %r10d
	.p2align 4,,10
	.p2align 3
.L3496:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L3485:
	cmpb	$0, (%rdi,%rax)
	je	.L3505
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L3485
	cmpq	$11, %rbx
	je	.L3489
.L3488:
	addl	$1, %r10d
	addq	$16, %rdi
	cmpl	%r10d, %ebp
	jne	.L3496
.L3498:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L3505:
	cmpq	%rax, %rbx
	jne	.L3488
	testq	%rbx, %rbx
	je	.L3495
.L3489:
	xorl	%esi, %esi
	jmp	.L3490
	.p2align 4,,10
	.p2align 3
.L3494:
	addq	$1, %rsi
	cmpq	%rsi, %rax
	jbe	.L3491
.L3490:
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
	je	.L3494
.L3491:
	cmpq	%rsi, %rax
	jne	.L3488
.L3495:
	leal	1(%r10), %eax
	popq	%rbx
	popq	%rbp
	ret
.L3497:
	movq	$-1, %rax
	ret
	.size	hrdbf_app_fieldpos, .-hrdbf_app_fieldpos
	.section	.rodata.str1.8
	.align 8
.LC146:
	.string	"unsupported table version or header flags"
	.section	.rodata.str1.1
.LC147:
	.string	"unsupported field type"
	.section	.rodata.str1.8
	.align 8
.LC148:
	.string	"size or field-count limit exceeded"
	.section	.rodata.str1.1
.LC149:
	.string	"record content invalid"
.LC150:
	.string	"I/O error"
.LC151:
	.string	"out of memory"
	.section	.rodata
	.align 32
	.type	CSWTCH.831, @object
	.size	CSWTCH.831, 56
CSWTCH.831:
	.quad	.LC146
	.quad	.LC147
	.quad	.LC148
	.quad	.LC149
	.quad	.LC86
	.quad	.LC150
	.quad	.LC151
	.align 32
	.type	CSWTCH.789, @object
	.size	CSWTCH.789, 84
CSWTCH.789:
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
	.type	CSWTCH.786, @object
	.size	CSWTCH.786, 40
CSWTCH.786:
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
	.section	.rodata.str1.1
.LC152:
	.string	"ok"
	.section	.rodata.str1.8
	.align 8
.LC153:
	.string	"DBF value type outside admitted operation"
	.align 8
.LC154:
	.string	"DBF decimal numeric cannot enter I64 operation"
	.align 8
.LC155:
	.string	"DBF value output buffer too short"
	.align 8
.LC156:
	.string	"DBF value tag or metadata invalid"
	.align 8
.LC157:
	.string	"DBF arithmetic division by zero"
	.section	.rodata
	.align 32
	.type	CSWTCH.777, @object
	.size	CSWTCH.777, 48
CSWTCH.777:
	.quad	.LC152
	.quad	.LC153
	.quad	.LC154
	.quad	.LC155
	.quad	.LC156
	.quad	.LC157
	.align 16
	.type	CSWTCH.750, @object
	.size	CSWTCH.750, 18
CSWTCH.750:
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
	.type	days.0, @object
	.size	days.0, 48
days.0:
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
	.type	days.1, @object
	.size	days.1, 12
days.1:
	.ascii	"\037\034\037\036\037\036\037\037\036\037\036\037"
	.align 32
	.type	hrdbf_app_pre_field, @object
	.size	hrdbf_app_pre_field, 44
hrdbf_app_pre_field:
	.string	"hbc: DBF field not found in the open area: "
	.type	hrdbf_app_vt_t, @object
	.size	hrdbf_app_vt_t, 1
hrdbf_app_vt_t:
	.byte	84
	.type	hrdbf_app_vt_n, @object
	.size	hrdbf_app_vt_n, 1
hrdbf_app_vt_n:
	.byte	78
	.local	hrdbf_app_set_del
	.comm	hrdbf_app_set_del,4,4
	.local	hrdbf_app_stage_set
	.comm	hrdbf_app_stage_set,4,4
	.local	hrdbf_app_stage_len
	.comm	hrdbf_app_stage_len,8,8
	.local	hrdbf_app_stage
	.comm	hrdbf_app_stage,64,32
	.local	hrdbf_wa_cur
	.comm	hrdbf_wa_cur,4,4
	.local	hrdbf_wa_tab
	.comm	hrdbf_wa_tab,332608,32
	.local	hrdbf_open_tmp
	.comm	hrdbf_open_tmp,32960,32
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC0:
	.long	0
	.long	1076101120
	.align 8
.LC9:
	.long	0
	.long	0
	.align 8
.LC10:
	.long	-798530048
	.long	1138748221
	.align 8
.LC11:
	.long	-798530048
	.long	-1008735427
	.align 8
.LC12:
	.long	0
	.long	1071644672
	.align 8
.LC69:
	.long	0
	.long	1138753536
	.align 8
.LC70:
	.long	0
	.long	-1008730112
	.align 8
.LC71:
	.long	0
	.long	-1075838976
	.align 8
.LC72:
	.long	-4194304
	.long	1105199103
	.align 8
.LC73:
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
