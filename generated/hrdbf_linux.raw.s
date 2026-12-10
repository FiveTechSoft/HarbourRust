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
	.type	hrdbf_app_order_sync, @function
hrdbf_app_order_sync:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rdx
	addq	$hrdbf_wa_tab, %rdx
	movq	33264(%rdx), %rcx
	movl	33216(%rdx), %esi
	cmpq	%rsi, %rcx
	jnb	.L210
	movq	33208(%rdx), %rdx
	movl	(%rdx,%rcx,8), %edx
.L211:
	imulq	$41568, %rax, %rax
	movq	%rdx, hrdbf_wa_tab+24(%rax)
	addq	$hrdbf_wa_tab, %rax
	cmpq	%rsi, %rcx
	setnb	39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L210:
	movl	16(%rdx), %edx
	addq	$1, %rdx
	jmp	.L211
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
	js	.L231
	jne	.L214
	movb	$48, (%rsp)
	movl	$1, %ecx
	subq	$1, %r9
	je	.L216
.L215:
	leaq	(%r8,%rsi), %rax
	leaq	(%rax,%r9), %rdx
	.p2align 4,,10
	.p2align 3
.L220:
	movb	$48, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L220
	addq	%rsi, %r9
.L216:
	movq	%rsp, %rdi
	leaq	-1(%rsp,%rcx), %rax
	leaq	(%r8,%r9), %rdx
	.p2align 4,,10
	.p2align 3
.L221:
	movzbl	(%rax), %esi
	addq	$1, %rdx
	movb	%sil, -1(%rdx)
	movq	%rax, %rsi
	subq	$1, %rax
	cmpq	%rsi, %rdi
	jne	.L221
	addq	$32, %rsp
	leaq	(%rcx,%r9), %rax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L231:
	negq	%rsi
.L214:
	movabsq	$-3689348814741910323, %rbx
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L217:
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
	ja	.L217
	testq	%r11, %r11
	jns	.L223
	movb	$45, (%r8)
	addq	$2, %r10
	movl	$1, %esi
.L218:
	subq	%r10, %r9
	jne	.L215
	movq	%rsi, %r9
	jmp	.L216
.L223:
	movq	%rcx, %r10
	xorl	%esi, %esi
	jmp	.L218
	.size	hrdbf_app_pad_ll, .-hrdbf_app_pad_ll
	.p2align 4
	.type	hrdbf_app_cursor_replant, @function
hrdbf_app_cursor_replant:
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$41568, %r8, %rax
	movl	hrdbf_wa_tab+33216(%rax), %ecx
	addq	$hrdbf_wa_tab, %rax
	testl	%ecx, %ecx
	je	.L236
	movq	33208(%rax), %rsi
	xorl	%eax, %eax
	jmp	.L235
	.p2align 4,,10
	.p2align 3
.L238:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.L234
.L235:
	movl	(%rsi,%rax,8), %edx
	cmpq	%rdi, %rdx
	jne	.L238
.L234:
	imulq	$41568, %r8, %r8
	movq	%rax, hrdbf_wa_tab+33264(%r8)
	ret
.L236:
	xorl	%eax, %eax
	jmp	.L234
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
	ja	.L240
	addq	$3, %rsi
.L241:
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
.L240:
	subq	$9, %rsi
	cmpq	$3, %rsi
	adcq	$0, %rdi
	jmp	.L241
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
	ja	.L247
	movl	%esi, %ebx
	testl	%esi, %esi
	je	.L247
	testl	$1023, %esi
	jne	.L247
	movq	8(%rax), %rax
	movq	%rdi, %rbp
	movl	%esi, %edi
	subq	$1024, %rax
	cmpq	%rax, %rdi
	ja	.L247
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
	jne	.L247
	orl	%edx, %ecx
	leaq	(%r12,%rdi), %r14
	movb	%cl, (%rax)
	movzwl	(%r14), %r13d
	movzwl	32(%rbp), %eax
	cmpw	%r13w, %ax
	jb	.L247
	testw	%r13w, %r13w
	jne	.L280
	testl	%esi, %esi
	je	.L280
	.p2align 4,,10
	.p2align 3
.L247:
	movl	$1, %eax
.L243:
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
.L280:
	leal	4(%rax,%rax), %eax
	xorl	%r11d, %r11d
	leaq	4(%r14), %r15
	movl	%eax, (%rsp)
.L252:
	movzwl	%r11w, %eax
	movzwl	2(%r14,%rax,2), %r8d
	movq	%r8, %rax
	cmpl	(%rsp), %r8d
	jl	.L247
	movzwl	34(%rbp), %edx
	addq	%rdx, %rax
	movq	%rdx, %rdi
	cmpq	$1024, %rax
	ja	.L247
	testw	%r11w, %r11w
	je	.L249
	leal	-1(%r11), %edx
	leaq	2(%r14), %rax
	movzwl	%dx, %edx
	leal	(%r8,%rdi), %r10d
	leaq	(%r15,%rdx,2), %r9
	.p2align 4,,10
	.p2align 3
.L251:
	movzwl	(%rax), %edx
	leal	(%rdx,%rdi), %ecx
	cmpl	%ecx, %r8d
	jge	.L250
	cmpl	%r10d, %edx
	jl	.L247
.L250:
	addq	$2, %rax
	cmpq	%r9, %rax
	jne	.L251
.L249:
	addl	$1, %r11d
	cmpw	%r13w, %r11w
	jbe	.L252
	movzwl	2(%r14), %eax
	movl	(%r14,%rax), %r15d
	testl	%r15d, %r15d
	jne	.L253
	movl	40(%rbp), %eax
	testl	%eax, %eax
	js	.L301
	cmpl	%esi, %eax
	jne	.L247
.L253:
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
.L276:
	movzwl	2(%r13), %ecx
	movl	(%r14,%rcx), %esi
	movq	%rcx, %r9
	testl	%esi, %esi
	setne	%al
	cmpb	19(%rsp), %al
	jne	.L247
	testl	%r15d, %r15d
	jne	.L255
.L258:
	cmpq	%r13, (%rsp)
	je	.L256
	movl	4(%r14,%rcx), %r8d
	testl	%r8d, %r8d
	je	.L265
	movq	8(%rbp), %rax
	movl	16(%rax), %eax
	cmpl	%r8d, %eax
	jb	.L265
	cmpl	36(%rbp), %eax
	jbe	.L265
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
	jne	.L265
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
	jne	.L302
	movzwl	28(%rsi), %r10d
	testq	%r10, %r10
	je	.L270
	xorl	%eax, %eax
	leaq	(%r12,%r9), %rdi
	jmp	.L271
.L304:
	addq	$1, %rax
	cmpq	%rax, %r10
	je	.L303
.L271:
	movzbl	(%rdx,%rax), %r11d
	cmpb	%r11b, (%rdi,%rax)
	je	.L304
.L265:
	movl	$4, %eax
	jmp	.L243
.L255:
	movl	20(%rsp), %edx
	movq	%rbp, %rdi
	movl	%ecx, 32(%rsp)
	movq	%rcx, 24(%rsp)
	call	nxvisit
	movq	24(%rsp), %rcx
	movl	32(%rsp), %r9d
	testl	%eax, %eax
	je	.L258
	jmp	.L243
	.p2align 4,,10
	.p2align 3
.L301:
	movl	%esi, 40(%rbp)
	jmp	.L253
.L303:
	movl	36(%rbp), %edx
	movq	16(%rsi), %r9
	testl	%edx, %edx
	jne	.L305
.L269:
	movq	16(%rsi), %rax
	movl	%edx, %edi
	addl	$1, %edx
	addq	$2, %r13
	leaq	(%rax,%rdi,8), %rax
	movl	%r8d, (%rax)
	movl	%ecx, 4(%rax)
	movl	%edx, 36(%rbp)
	cmpq	%r13, 8(%rsp)
	jne	.L276
.L256:
	xorl	%eax, %eax
	jmp	.L243
.L302:
	movl	(%rdx), %edi
	movl	4(%rdx), %esi
	movl	%edi, %eax
	orl	%esi, %eax
	je	.L306
	leaq	48(%rsp), %rdx
	movq	%r9, 40(%rsp)
	movl	%r8d, 36(%rsp)
	movl	%ecx, 32(%rsp)
	movq	%rdx, 24(%rsp)
	call	hrntx_ts_key.part.0
	movq	40(%rsp), %r9
	movl	36(%rsp), %r8d
	movl	32(%rsp), %ecx
	movq	24(%rsp), %rdx
.L264:
	xorl	%eax, %eax
	leaq	(%r12,%r9), %rdi
.L266:
	movzbl	(%rdx,%rax), %esi
	cmpb	%sil, (%rdi,%rax)
	jne	.L265
	addq	$1, %rax
	cmpq	$17, %rax
	jne	.L266
	movq	0(%rbp), %rsi
	movl	36(%rbp), %edx
	movq	16(%rsi), %rax
	testl	%edx, %edx
	je	.L269
	leal	-1(%rdx), %r9d
	leaq	(%rax,%r9,8), %r9
	movzwl	28(%rsi), %eax
	movl	(%r9), %r10d
	movl	4(%r9), %r11d
	testq	%rax, %rax
	je	.L273
.L277:
	movq	%rax, 24(%rsp)
	xorl	%r9d, %r9d
	addq	%r12, %r11
	jmp	.L275
.L274:
	addq	$1, %r9
	cmpq	24(%rsp), %r9
	jnb	.L273
.L275:
	movzbl	(%rdi,%r9), %eax
	cmpb	%al, (%r11,%r9)
	je	.L274
	jb	.L269
	jmp	.L247
.L306:
	leaq	48(%rsp), %rdx
	leaq	65(%rsp), %rsi
	movq	%rdx, %rax
.L263:
	movb	$48, (%rax)
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.L263
	jmp	.L264
.L270:
	movl	36(%rbp), %edx
	movq	16(%rsi), %rax
	testl	%edx, %edx
	je	.L269
	leal	-1(%rdx), %edi
	movl	(%rax,%rdi,8), %r10d
.L273:
	cmpl	%r10d, %r8d
	ja	.L269
	jmp	.L247
.L305:
	leal	-1(%rdx), %r10d
	leaq	(%r9,%r10,8), %r9
	movl	(%r9), %r10d
	movl	4(%r9), %r11d
	jmp	.L277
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
	subq	$72, %rsp
	movq	$0, (%rdi)
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	cmpq	$67106816, %rcx
	ja	.L307
	movq	%rsi, %rax
	testq	%rsi, %rsi
	je	.L307
	testl	$1023, %edx
	jne	.L307
	testq	%rbp, %rbp
	je	.L307
	cmpb	$0, 40(%rbp)
	je	.L307
	cmpw	$6, (%rsi)
	movl	$2, %r10d
	jne	.L307
	cmpw	$0, 16(%rsi)
	jne	.L307
	movq	%rdi, %rbx
	movq	$-260, %rcx
	jmp	.L310
	.p2align 4,,10
	.p2align 3
.L309:
	addq	$1, %rcx
	cmpq	$486, %rcx
	je	.L376
.L310:
	cmpq	$11, %rcx
	jbe	.L309
	cmpb	$0, 538(%rax,%rcx)
	je	.L309
.L349:
	movl	$2, %r10d
.L307:
	addq	$72, %rsp
	movl	%r10d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L376:
	movzwl	14(%rax), %r15d
	movl	$1, %r10d
	leal	-1(%r15), %ecx
	cmpw	$254, %cx
	ja	.L307
	leal	8(%r15), %edi
	movw	%di, 2(%rsp)
	cmpw	%di, 12(%rax)
	jne	.L307
	movzwl	18(%rax), %esi
	leal	-1(%rsi), %ecx
	movw	%si, 4(%rsp)
	cmpw	$509, %cx
	ja	.L307
	movl	%esi, %ecx
	shrw	%cx
	cmpw	20(%rax), %cx
	jne	.L307
	leal	1(%rsi), %ecx
	movzwl	%di, %edi
	xorl	%r12d, %r12d
	movzwl	%cx, %esi
	addq	%rcx, %rcx
	imulq	%rdi, %rsi
	andl	$131070, %ecx
	leaq	2(%rsi,%rcx), %rcx
	cmpq	$1024, %rcx
	jbe	.L311
	jmp	.L307
	.p2align 4,,10
	.p2align 3
.L312:
	addq	$1, %r12
	cmpq	$256, %r12
	je	.L349
.L311:
	cmpb	$0, 22(%rax,%r12)
	jne	.L312
	testq	%r12, %r12
	je	.L349
	movzwl	36(%rbp), %esi
	movw	%si, 6(%rsp)
	testq	%rsi, %rsi
	je	.L349
	movq	%rdx, 8(%rsp)
	movq	%rbp, %r13
	xorl	%r14d, %r14d
	movq	%rsi, %rdx
.L313:
	xorl	%esi, %esi
	jmp	.L322
	.p2align 4,,10
	.p2align 3
.L377:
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
	jne	.L315
	addq	$1, %rsi
	cmpq	%r12, %rsi
	jnb	.L314
	cmpq	$10, %rsi
	ja	.L314
.L322:
	movzbl	64(%r13,%rsi), %ecx
	testb	%cl, %cl
	jne	.L377
.L315:
	cmpq	%r12, %rsi
	je	.L330
.L319:
	addq	$1, %r14
	addq	$16, %r13
	cmpq	%rdx, %r14
	jne	.L313
	jmp	.L349
.L314:
	cmpq	%r12, %rsi
	jne	.L319
	cmpq	$11, %rsi
	je	.L320
.L330:
	movq	%r14, %rcx
	salq	$4, %rcx
	addq	%rbp, %rcx
	cmpb	$0, 64(%rsi,%rcx)
	jne	.L319
.L320:
	movq	8(%rsp), %rdx
	movl	%r14d, %esi
	cmpw	%r14w, 6(%rsp)
	je	.L349
	movq	%r14, %rcx
	salq	$4, %rcx
	addq	%rbp, %rcx
	movzbl	75(%rcx), %edi
	cmpb	$64, %dil
	je	.L354
	cmpb	$84, %dil
	je	.L354
	cmpb	$67, %dil
	jne	.L349
	movzbl	76(%rcx), %ecx
	cmpw	%r15w, %cx
	jne	.L349
	xorl	%ecx, %ecx
.L325:
	movl	%ecx, 60(%rsp)
	movl	16(%rbp), %ecx
	cmpq	%r9, %rcx
	ja	.L353
	testq	%r8, %r8
	jne	.L355
	testl	%ecx, %ecx
	jne	.L353
.L355:
	movq	%rdx, %rdi
	addq	$7, %rcx
	shrq	$10, %rdi
	shrq	$3, %rcx
	addq	$7, %rdi
	shrq	$3, %rdi
	cmpq	$0, 128(%rsp)
	je	.L353
	addq	%rdi, %rcx
	cmpq	136(%rsp), %rcx
	ja	.L353
	movq	128(%rsp), %r9
	addq	%r9, %rcx
.L327:
	movb	$0, (%r9)
	addq	$1, %r9
	cmpq	%rcx, %r9
	jne	.L327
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
	call	nxvisit
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L328
	movl	52(%rsp), %eax
	cmpl	16(%rbp), %eax
	je	.L329
	movl	$4, %r10d
.L328:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	jmp	.L307
.L354:
	cmpw	$17, %r15w
	jne	.L349
	movl	$1, %ecx
	jmp	.L325
.L353:
	movl	$3, %r10d
	jmp	.L307
.L329:
	movl	%eax, 24(%rbx)
	jmp	.L307
	.size	hrntx_open, .-hrntx_open
	.p2align 4
	.type	hrntx_file_flush.part.0, @function
hrntx_file_flush.part.0:
	pushq	%rbx
	movq	%rdi, %r9
	xorl	%r10d, %r10d
	movl	$257, %ebx
	movq	$-100, %rdi
	movl	$524290, %edx
	.p2align 4,,10
	.p2align 3
.L379:
	movq	%rbx, %rax
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.L379
	testq	%rax, %rax
	js	.L397
	movq	48(%r9), %rdx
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
	js	.L382
	movq	48(%r9), %rdx
	movl	$18, %ebx
	testq	%rdx, %rdx
	je	.L384
	.p2align 4,,10
	.p2align 3
.L383:
	movq	32(%r9), %rsi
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
	je	.L385
	testq	%rax, %rax
	jle	.L398
	addq	%rax, %r10
.L385:
	movq	48(%r9), %rdx
	cmpq	%r10, %rdx
	ja	.L383
.L384:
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
	js	.L397
	xorl	%eax, %eax
	movl	$0, 64(%r9)
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L382:
	movl	$3, %eax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L397:
	movl	$7, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L398:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %eax
	popq	%rbx
	ret
	.size	hrntx_file_flush.part.0, .-hrntx_file_flush.part.0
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
	ja	.L399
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
	jbe	.L399
	testq	%r13, %r13
	je	.L399
	xorl	%edx, %edx
	xorl	%eax, %eax
	cmpq	$0, 32968(%rbx)
	je	.L404
	.p2align 4,,10
	.p2align 3
.L401:
	movq	32960(%rbx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, 0(%r13,%rax)
	leal	1(%rdx), %eax
	movq	%rax, %rdx
	cmpq	32968(%rbx), %rax
	jb	.L401
.L404:
	leaq	0(%r13,%rbp), %r8
	xorl	%eax, %eax
	cmpw	$0, 34(%rbx)
	movq	%r8, %rdx
	je	.L403
	.p2align 4,,10
	.p2align 3
.L402:
	movb	$32, (%r8,%rax)
	movzwl	34(%rbx), %ecx
	addq	$1, %rax
	movq	%rcx, %rdx
	cmpl	%eax, %ecx
	ja	.L402
	addq	%r8, %rdx
.L403:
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
	js	.L405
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
	jbe	.L439
	subq	$9, %rsi
	cmpq	$3, %rsi
	adcq	$0, %r9
.L407:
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
.L410:
	movq	33000(%rbx), %rdi
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L410
	testq	%rax, %rax
	jle	.L405
	cmpq	%rdx, %rax
	ja	.L405
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L410
	leaq	28(%r13), %rsi
	movl	$18, %r9d
	movl	$1, %edx
.L411:
	movq	33000(%rbx), %rdi
	movl	$28, %r10d
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L411
	cmpq	$1, %rax
	jne	.L405
	movl	$18, %r9d
	movq	%r8, %rsi
	movq	%rbp, %r10
	movq	%r12, %rdx
.L412:
	movq	33000(%rbx), %rdi
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L412
	testq	%rax, %rax
	jle	.L405
	cmpq	%rdx, %rax
	ja	.L405
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L412
	movq	32960(%rbx), %rdi
	movq	32968(%rbx), %rsi
	movl	$11, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L405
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
.L399:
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
.L405:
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
.L439:
	addq	$3, %rsi
	jmp	.L407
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
	je	.L460
	cmpq	$7, 32984(%rdi)
	movq	%rdi, %rbx
	movl	$1, %eax
	jbe	.L440
	movl	(%rdx), %r14d
	testl	%r14d, %r14d
	je	.L440
	movl	%r14d, %r12d
	movq	%rsi, %r15
	salq	$9, %r12
	leaq	(%r12,%rbp), %rax
	leaq	2(%rax), %rsi
	movq	%rax, 8(%rsp)
	movl	$4, %eax
	movq	%rsi, 16(%rsp)
	cmpq	$1073741824, %rsi
	ja	.L440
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
	jbe	.L440
	testq	%r13, %r13
	je	.L440
	movq	32984(%rbx), %rax
	testq	%rax, %rax
	je	.L445
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.L443:
	movq	32976(%rbx), %rax
	movzbl	(%rax,%rdx), %eax
	movb	%al, 0(%r13,%rdx)
	movq	32984(%rbx), %rax
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jb	.L443
	jmp	.L493
	.p2align 4,,10
	.p2align 3
.L460:
	movl	$1, %eax
.L440:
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
.L445:
	movb	$0, 0(%r13,%rax)
	addq	$1, %rax
.L493:
	cmpq	%rax, %r12
	ja	.L445
	leaq	(%r12,%r13), %rsi
	testq	%rbp, %rbp
	je	.L446
	movq	8(%rsp), %rax
	movq	%r15, %rdx
	subq	%rsi, %rdx
	leaq	(%rax,%r13), %rdi
	movq	%rsi, %rax
	.p2align 4,,10
	.p2align 3
.L447:
	movzbl	(%rdx,%rax), %ecx
	addq	$1, %rax
	movb	%cl, -1(%rax)
	cmpq	%rax, %rdi
	jne	.L447
.L446:
	movq	8(%rsp), %rax
	movq	%rbp, %rdx
	movb	$26, 0(%r13,%rax)
	movb	$26, 1(%rax,%r13)
	leaq	513(%rbp), %rax
	shrq	$9, %rax
	addl	%r14d, %eax
	movl	%eax, 0(%r13)
	addq	$2, %rdx
	je	.L448
	movl	$18, %r8d
	movq	%r12, %r10
	.p2align 4,,10
	.p2align 3
.L452:
	movq	33016(%rbx), %rdi
	movq	%r8, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L452
	testq	%rax, %rax
	jle	.L467
	cmpq	%rdx, %rax
	ja	.L467
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L452
.L448:
	movq	%r13, %rsi
	movl	$4, %edx
	xorl	%r10d, %r10d
	movl	$18, %r8d
	.p2align 4,,10
	.p2align 3
.L457:
	movq	33016(%rbx), %rdi
	movq	%r8, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L457
	testq	%rax, %rax
	jle	.L467
	cmpq	%rdx, %rax
	ja	.L467
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L457
	movq	33016(%rbx), %rdi
	movq	16(%rsp), %rsi
	movl	$77, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L494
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
	js	.L495
	movq	16(%rsp), %rax
	movq	%r13, 32976(%rbx)
	movq	%r13, 48(%rbx)
	movq	%rax, 32984(%rbx)
	movq	%rax, 56(%rbx)
	movq	(%rsp), %rax
	movl	%r14d, (%rax)
	xorl	%eax, %eax
	jmp	.L440
	.p2align 4,,10
	.p2align 3
.L467:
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
	jmp	.L440
.L494:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	movq	%r13, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %eax
	jmp	.L440
.L495:
	movq	16(%rsp), %rsi
	movq	%r8, %rax
	movq	%r13, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %eax
	jmp	.L440
	.size	hrdbf_file_write_memo.part.0, .-hrdbf_file_write_memo.part.0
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
	jne	.L496
	orl	%eax, %edx
	movb	%dl, (%rdi)
.L496:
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
	cmpq	$67106816, %rax
	ja	.L502
	movq	%rsi, %r12
	testq	%rsi, %rsi
	je	.L502
	movq	%rdx, %rbp
	testl	$511, %edx
	jne	.L502
	movq	%rcx, %r13
	testq	%rcx, %rcx
	je	.L502
	cmpb	$0, 40(%rcx)
	je	.L502
	movq	%rdi, %rbx
	movl	$1, %edx
	movl	$224, %esi
	movq	%r12, %rdi
	call	cxheader
	testl	%eax, %eax
	jne	.L498
	cmpw	$10, 12(%r12)
	movl	$2, %eax
	jne	.L498
	cmpw	$1, 510(%r12)
	jne	.L498
	cmpb	$0, 512(%r12)
	jne	.L498
	movl	(%r12), %r10d
	cmpl	$1023, %r10d
	jbe	.L502
	testl	$511, %r10d
	jne	.L502
	movl	%r10d, %edx
	leaq	-512(%rbp), %r11
	cmpq	%r11, %rdx
	ja	.L502
	leaq	(%r12,%rdx), %rdi
	cmpw	$3, (%rdi)
	jne	.L498
	cmpw	$1, 2(%r12,%rdx)
	jne	.L498
	cmpl	$-1, 4(%r12,%rdx)
	jne	.L502
	cmpl	$-1, 8(%r12,%rdx)
	jne	.L502
	leaq	64(%rsp), %rdx
	movl	$10, %esi
	movl	%r10d, 24(%rsp)
	movq	%r9, %r15
	movq	%r11, 16(%rsp)
	movq	%rdi, 8(%rsp)
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L498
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
	jne	.L498
	movl	80(%rsp), %eax
	leal	24(%rax), %edx
	movq	56(%rsp), %rax
	subq	%rdx, %rax
	movzwl	66(%rsp), %edx
	cmpq	%rdx, %rax
	jne	.L502
	movl	52(%rsp), %r8d
	cmpl	$1023, %r8d
	jbe	.L502
	testl	$511, %r8d
	jne	.L502
	movq	16(%rsp), %r11
	movl	%r8d, %r9d
	cmpq	%r9, %r11
	jb	.L502
	leaq	-1024(%rbp), %rax
	cmpq	%r9, %rax
	jb	.L502
	movl	24(%rsp), %r10d
	cmpl	%r10d, %r8d
	je	.L502
	leal	512(%r8), %r11d
	cmpl	%r10d, %r11d
	je	.L502
	movabsq	$-8646911293074243583, %rdx
	xorl	%eax, %eax
	jmp	.L503
.L576:
	movq	%rdx, %rsi
	shrq	%cl, %rsi
	movq	%rsi, %rcx
	andb	$1, %cl
	je	.L540
	addq	$1, %rax
	cmpq	$10, %rax
	je	.L575
.L503:
	movzbl	96(%rsp,%rax), %ecx
	movb	%cl, 8(%rsp)
	subl	$32, %ecx
	cmpb	$63, %cl
	jbe	.L576
.L540:
	movl	$2, %eax
	jmp	.L498
	.p2align 4,,10
	.p2align 3
.L502:
	movl	$1, %eax
.L498:
	addq	$936, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L575:
	leaq	(%r12,%r9), %rax
	xorl	%edx, %edx
	movl	$96, %esi
	movq	%rax, %rdi
	movq	%rax, 24(%rsp)
	call	cxheader
	testl	%eax, %eax
	jne	.L498
	movzwl	510(%r12,%r9), %eax
	leaq	-2(%rax), %rdx
	cmpq	$254, %rdx
	ja	.L540
	leaq	(%r11,%rax), %rdx
	cmpb	$0, -1(%r12,%rdx)
	jne	.L540
	cmpb	$0, (%r12,%rdx)
	jne	.L540
	xorl	%edx, %edx
	leaq	(%r12,%r11), %rdi
	subq	$1, %rax
.L504:
	cmpb	$0, (%rdi,%rdx)
	je	.L540
	addq	$1, %rdx
	cmpq	%rdx, %rax
	ja	.L504
	movzwl	36(%r13), %ecx
	xorl	%r11d, %r11d
	movl	%ecx, 36(%rsp)
	movzwl	%cx, %ecx
	movq	%rcx, 40(%rsp)
.L505:
	cmpq	%r11, 40(%rsp)
	jbe	.L540
	movq	%r11, %rdx
	salq	$4, %rdx
	leaq	0(%r13,%rdx), %rcx
	xorl	%edx, %edx
	movq	%rcx, 8(%rsp)
.L514:
	movq	8(%rsp), %rcx
	movzbl	64(%rcx,%rdx), %ecx
	movb	%cl, 16(%rsp)
	testb	%cl, %cl
	je	.L508
	leal	-97(%rcx), %esi
	cmpb	$25, %sil
	ja	.L509
	subl	$32, %ecx
	movb	%cl, 16(%rsp)
.L509:
	movzbl	(%rdi,%rdx), %esi
	leal	-97(%rsi), %ecx
	cmpb	$25, %cl
	ja	.L510
	subl	$32, %esi
.L510:
	cmpb	16(%rsp), %sil
	jne	.L508
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.L506
	cmpq	$11, %rdx
	jne	.L514
	cmpq	$11, %rax
	jne	.L508
.L512:
	cmpl	%r11d, 36(%rsp)
	je	.L540
	movq	8(%rsp), %rax
	cmpb	$67, 75(%rax)
	jne	.L540
	movzbl	76(%rax), %eax
	cmpb	$-16, %al
	ja	.L539
	cmpw	12(%r12,%r9), %ax
	jne	.L540
	movl	16(%r13), %eax
	cmpq	%r15, %rax
	ja	.L544
	testq	%r14, %r14
	jne	.L546
	testl	%eax, %eax
	jne	.L544
.L546:
	movq	%rbp, %r9
	addq	$7, %rax
	shrq	$9, %r9
	shrq	$3, %rax
	addq	$7, %r9
	shrq	$3, %r9
	cmpq	$0, 992(%rsp)
	je	.L544
	addq	%r9, %rax
	cmpq	1000(%rsp), %rax
	ja	.L544
	xorl	%edx, %edx
.L516:
	movq	992(%rsp), %rcx
	movb	$0, (%rcx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.L516
	movzbl	(%rcx), %eax
	testb	$1, %al
	jne	.L517
	orl	$1, %eax
	movb	%al, (%rcx)
.L517:
	testb	$2, %al
	jne	.L518
	movq	992(%rsp), %rcx
	orl	$2, %eax
	movb	%al, (%rcx)
.L518:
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
.L519:
	movl	$0, 312(%rax)
	addq	$4, %rax
	movl	$0, 52(%rax)
	cmpq	%rdx, %rax
	jne	.L519
	movq	24(%rsp), %rax
	xorl	%edx, %edx
	leaq	352(%rsp), %rdi
	movl	(%rax), %esi
	call	cxvisit
	testl	%eax, %eax
	je	.L577
.L520:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	jmp	.L498
.L506:
	cmpq	$11, %rax
	je	.L512
	movq	%r11, %rdx
	salq	$4, %rdx
	addq	%r13, %rdx
	cmpb	$0, 64(%rdx,%rax)
	je	.L512
.L508:
	addq	$1, %r11
	jmp	.L505
.L544:
	movl	$3, %eax
	jmp	.L498
.L539:
	movl	$5, %eax
	jmp	.L498
.L577:
	movl	400(%rsp), %ecx
	movl	$4, %eax
	cmpl	16(%r13), %ecx
	jne	.L520
	xorl	%edx, %edx
	jmp	.L522
.L578:
	cmpq	$63, %rdx
	ja	.L547
.L522:
	movl	408(%rsp,%rdx,4), %eax
	testl	%eax, %eax
	je	.L521
	xorl	%eax, %eax
	cmpl	$-1, 664(%rsp,%rdx,4)
	setne	%al
.L521:
	addq	$1, %rdx
	testb	$1, %al
	je	.L578
.L547:
	testl	%eax, %eax
	jne	.L520
	movl	%ecx, 24(%rbx)
	jmp	.L498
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
	jne	.L579
	movzbl	%dil, %ecx
	cmpl	%r9d, %ecx
	jb	.L599
	subl	%r9d, %ecx
	je	.L585
	leal	-1(%rcx), %edi
	movq	%rdx, %rax
	addq	%rdx, %rdi
	.p2align 4,,10
	.p2align 3
.L586:
	movq	%rax, %rsi
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdi, %rsi
	jne	.L586
.L585:
	testl	%r9d, %r9d
	je	.L584
	leal	-1(%r9), %eax
	leaq	1(%r8,%rax), %rdi
	movl	%ecx, %eax
	subl	%r8d, %eax
	.p2align 4,,10
	.p2align 3
.L587:
	movzbl	(%r8), %esi
	leal	(%rax,%r8), %ecx
	addq	$1, %r8
	movb	%sil, (%rdx,%rcx)
	cmpq	%rdi, %r8
	jne	.L587
.L584:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L579:
	ret
	.p2align 4,,10
	.p2align 3
.L599:
	movq	%rdx, %rax
	movzbl	%dil, %edx
	addq	%rax, %rdx
	testl	%ecx, %ecx
	je	.L584
	.p2align 4,,10
	.p2align 3
.L583:
	movb	$42, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L583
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
	jbe	.L645
	leal	-1(%r8), %edx
	xorl	%r10d, %r10d
	cmpl	%edx, %esi
	ja	.L646
.L607:
	cmpl	$1, %r8d
	je	.L608
	xorl	%ecx, %ecx
	jmp	.L611
	.p2align 4,,10
	.p2align 3
.L609:
	addl	$1, %ecx
	cmpl	%ecx, %edx
	je	.L608
.L611:
	cmpl	%ecx, %esi
	jbe	.L609
	movl	%ecx, %eax
	shrl	$5, %eax
	movl	(%rdi,%rax,4), %eax
	shrl	%cl, %eax
	andl	$1, %eax
	je	.L609
	testl	%r10d, %r10d
	movl	$3, %edx
	cmovne	%edx, %eax
.L622:
	cmpl	$31, %r8d
	jbe	.L616
	movl	%r8d, %r11d
	shrl	$5, %r11d
	cmpl	%r11d, %r9d
	jbe	.L618
	leal	-1(%r9), %ecx
	movq	%rdi, %rdx
	movl	%r11d, %esi
	subl	%r11d, %ecx
	leaq	4(%rdi,%rcx,4), %r10
	.p2align 4,,10
	.p2align 3
.L617:
	movl	(%rdx,%rsi,4), %ecx
	addq	$4, %rdx
	movl	%ecx, -4(%rdx)
	cmpq	%r10, %rdx
	jne	.L617
.L618:
	movl	%r9d, %edx
	subl	%r11d, %edx
	movl	%edx, 288(%rdi)
	cmpl	%edx, %r9d
	jbe	.L616
	movl	%edx, %ecx
	leal	-1(%r11), %esi
	leaq	(%rdi,%rcx,4), %rdx
	addq	%rsi, %rcx
	leaq	4(%rdi,%rcx,4), %rcx
	.p2align 4,,10
	.p2align 3
.L619:
	movl	$0, (%rdx)
	addq	$4, %rdx
	cmpq	%rcx, %rdx
	jne	.L619
.L616:
	andl	$31, %r8d
	jne	.L613
	ret
	.p2align 4,,10
	.p2align 3
.L646:
	movl	%edx, %eax
	movl	%edx, %ecx
	shrl	$5, %eax
	movl	(%rdi,%rax,4), %r10d
	shrl	%cl, %r10d
	andl	$1, %r10d
	jmp	.L607
	.p2align 4,,10
	.p2align 3
.L645:
	xorl	%eax, %eax
	testl	%esi, %esi
	je	.L602
	xorl	%r9d, %r9d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L604:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%rdi,%rdx,4), %edx
	shrl	%cl, %edx
	andl	$1, %edx
	cmovne	%edx, %eax
	cmovne	%ecx, %r9d
	addl	$1, %ecx
	cmpl	%ecx, %esi
	jne	.L604
	testl	%eax, %eax
	je	.L602
	xorl	%r10d, %r10d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L605:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%rdi,%rdx,4), %edx
	shrl	%cl, %edx
	addl	$1, %ecx
	andl	$1, %edx
	addl	%edx, %r10d
	cmpl	%ecx, %esi
	jne	.L605
	subl	$1, %r8d
	cmpl	%r9d, %r8d
	ja	.L602
	sete	%al
	xorl	%edx, %edx
	cmpl	$1, %r10d
	sete	%dl
	andl	%eax, %edx
	movl	$3, %eax
	subl	%edx, %eax
.L602:
	movl	$1, 288(%rdi)
	movl	$0, (%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.L608:
	leal	(%r10,%r10), %eax
	jmp	.L622
	.p2align 4,,10
	.p2align 3
.L613:
	movl	288(%rdi), %ecx
	pushq	%rbx
	leal	-1(%rcx), %ebx
	cmpl	$1, %ecx
	jbe	.L620
	movl	$32, %r10d
	subl	$2, %ecx
	movq	%rdi, %rdx
	subl	%r8d, %r10d
	leaq	4(%rdi,%rcx,4), %r11
	.p2align 4,,10
	.p2align 3
.L621:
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
	jne	.L621
	movl	%ebx, %esi
	movl	%r8d, %ecx
	movl	(%rdi,%rsi,4), %edx
	shrl	%cl, %edx
	movl	%edx, (%rdi,%rsi,4)
	testl	%edx, %edx
	je	.L647
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L647:
	movl	%ebx, 288(%rdi)
	popq	%rbx
	ret
.L620:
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
.L649:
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
	jbe	.L659
	cmpl	$19, %r8d
	jbe	.L649
.L659:
	leaq	33025(%rdi), %r10
	leaq	33184(%rdi), %rsi
	.p2align 4,,10
	.p2align 3
.L657:
	movb	%cl, 14(%rsp)
	leal	-1(%r8), %r9d
	movq	%r10, %rax
	movb	$0, 15(%rsp)
	jmp	.L651
	.p2align 4,,10
	.p2align 3
.L653:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.L652
.L651:
	cmpb	$0, (%rax)
	jne	.L653
	leaq	14(%rsp), %rdx
	cmpq	%rsi, %rax
	jb	.L654
	jmp	.L652
	.p2align 4,,10
	.p2align 3
.L655:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %rdi
	cmpq	%rsi, %rax
	jnb	.L652
	movzbl	1(%rdx), %ecx
	movq	%rdi, %rdx
.L654:
	testb	%cl, %cl
	jne	.L655
.L652:
	movb	$0, (%rax)
	testl	%r9d, %r9d
	je	.L648
	leal	-2(%r8), %eax
	movl	%r9d, %r8d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.L657
.L648:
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
	jmp	.L667
	.p2align 4,,10
	.p2align 3
.L669:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rsi
	cmpq	%rbx, %rax
	jnb	.L668
.L667:
	movzbl	(%rsi), %ecx
	testb	%cl, %cl
	jne	.L669
.L668:
	movb	$0, (%rax)
	movq	%r11, %rax
	jmp	.L671
	.p2align 4,,10
	.p2align 3
.L673:
	addq	$1, %rax
	cmpq	%rbx, %rax
	jnb	.L672
.L671:
	cmpb	$0, (%rax)
	jne	.L673
	cmpq	%rax, %rbx
	jbe	.L672
	movl	$32, %esi
	movl	$.LC1, %ecx
	.p2align 4,,10
	.p2align 3
.L674:
	movb	%sil, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%rbx, %rax
	jnb	.L672
	movzbl	(%rcx), %esi
	testb	%sil, %sil
	jne	.L674
.L672:
	movq	%rdx, %rsi
	movb	$0, (%rax)
	negq	%rsi
	cmovs	%rdx, %rsi
	call	fdec
	jmp	.L675
	.p2align 4,,10
	.p2align 3
.L677:
	addq	$1, %r11
	cmpq	%rbx, %r11
	jnb	.L676
.L675:
	cmpb	$0, (%r11)
	jne	.L677
	cmpq	%r11, %rbx
	jbe	.L676
	movb	$41, (%r11)
	addq	$1, %r11
.L676:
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
	jne	.L683
	jmp	.L718
	.p2align 4,,10
	.p2align 3
.L721:
	cmpb	$47, %al
	movzbl	1(%r8,%rdx), %eax
	leaq	1(%rdx), %rcx
	cmove	%r9, %rdi
	testb	%al, %al
	je	.L719
.L687:
	cmpq	$4091, %rcx
	je	.L720
	movq	%rcx, %rdx
.L683:
	movb	%al, (%rsi,%rdx)
	cmpb	$46, %al
	jne	.L721
	movzbl	1(%r8,%rdx), %eax
	movq	%rdx, %rdi
	leaq	1(%rdx), %rcx
	testb	%al, %al
	jne	.L687
.L719:
	cmpq	$-1, %rdi
	je	.L722
	leaq	1(%rdi), %r9
	leaq	2(%rdi), %r8
	leaq	3(%rdi), %rax
	leaq	4(%rdi), %rdx
.L684:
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
.L689:
	movq	%r8, %rax
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r12
	cmpq	$-4, %rax
	je	.L689
	testq	%rax, %rax
	js	.L723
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
	js	.L692
	movq	%r8, %rax
	movq	%r14, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L692
	testq	%r13, %r13
	je	.L724
	cmpq	$1073741824, %r13
	jg	.L725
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
	jnb	.L726
	movq	%rax, 32976(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.L696
	movq	32984(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%r13d, %r13d
	testq	%rdx, %rdx
	jne	.L697
	jmp	.L698
	.p2align 4,,10
	.p2align 3
.L728:
	movq	32976(%rbp), %rsi
.L697:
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
	je	.L699
	testq	%rax, %rax
	jle	.L727
	addq	%rax, %r8
.L699:
	movq	32984(%rbp), %rdx
	cmpq	%rdx, %r8
	jb	.L728
.L698:
	testl	%ebx, %ebx
	jne	.L729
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
.L724:
	movl	$3, %eax
	movq	%r13, %rsi
	movq	%r13, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	xorl	%eax, %eax
.L682:
	addq	$4096, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L722:
	leaq	2(%rdx), %r9
	leaq	3(%rdx), %r8
	movq	%rcx, %rdi
	leaq	4(%rdx), %rax
	addq	$5, %rdx
	jmp	.L684
	.p2align 4,,10
	.p2align 3
.L726:
	movq	$0, 32976(%rbp)
.L696:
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
	jmp	.L682
	.p2align 4,,10
	.p2align 3
.L692:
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
.L720:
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
.L727:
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
.L723:
	movq	%rax, %rdx
	movl	$.LC3, %esi
	movq	%rbp, %rdi
	call	ferr
	movl	$7, %eax
	jmp	.L682
.L729:
	movq	%r12, 33016(%rbp)
	xorl	%eax, %eax
	movb	$1, 33024(%rbp)
	jmp	.L682
.L718:
	movl	$4, %edx
	movl	$3, %eax
	movl	$2, %r8d
	xorl	%edi, %edi
	movl	$1, %r9d
	jmp	.L684
.L725:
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
	jmp	.L682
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
	je	.L738
	movabsq	$4503599627370495, %rax
	andq	40(%rsp), %rax
	movq	%rdi, %rbx
	movq	%rax, 8(%rsp)
	testq	%r9, %r9
	je	.L972
	btsq	$52, 8(%rsp)
	movq	8(%rsp), %rax
	movl	$2, %edi
	leal	-1075(%r9), %r15d
	subl	$735, %r9d
	movl	%eax, %ecx
	movl	%r9d, %r10d
	shrq	$32, %rax
.L736:
	movl	%ecx, 48(%rsp)
	movl	$340, %esi
	xorl	%r8d, %r8d
	movl	%eax, 52(%rsp)
	movl	%edi, 336(%rsp)
	.p2align 4,,10
	.p2align 3
.L741:
	leal	-1(%rdi), %eax
	leaq	48(%rsp), %rdx
	leaq	52(%rsp,%rax,4), %r11
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L742:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%r11, %rdx
	jne	.L742
	testq	%rax, %rax
	je	.L743
	movl	%edi, %edx
	movl	$1, %r8d
	addl	$1, %edi
	movl	%eax, 48(%rsp,%rdx,4)
.L743:
	subl	$1, %esi
	jne	.L741
	testb	%r8b, %r8b
	je	.L745
	movl	%edi, 336(%rsp)
.L745:
	movl	%r10d, %esi
	testl	%r9d, %r9d
	js	.L746
	leaq	48(%rsp), %rdi
	call	bn_shl
	movl	336(%rsp), %eax
.L747:
	xorl	%ebp, %ebp
	jmp	.L751
	.p2align 4,,10
	.p2align 3
.L752:
	cmpq	$80, %rbp
	je	.L973
	leaq	48(%rsp), %rdi
	call	bn_divmod_1e9
	movl	%eax, 1264(%rsp,%rbp,4)
	movl	336(%rsp), %eax
	addq	$1, %rbp
.L751:
	movl	%ebp, %r8d
	cmpl	$1, %eax
	jne	.L752
	movl	48(%rsp), %r9d
	testl	%r9d, %r9d
	jne	.L752
	testl	%ebp, %ebp
	jne	.L974
	movl	16(%rsp), %eax
	testl	%eax, %eax
	je	.L737
	addl	$2, %eax
	cmpl	%eax, 36(%rsp)
	jnb	.L975
.L738:
	xorl	%eax, %eax
.L730:
	addq	$2312, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L972:
	testq	%rax, %rax
	jne	.L976
	movl	16(%rsp), %eax
	testl	%eax, %eax
	je	.L737
	addl	$2, %eax
	cmpl	%eax, 36(%rsp)
	jb	.L738
	movl	$11824, %ecx
	leaq	2(%rdi), %rdx
	movw	%cx, (%rdi)
	movl	16(%rsp), %edi
	leal	-1(%rdi), %ecx
	leaq	3(%rbx,%rcx), %rcx
.L740:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.L740
	jmp	.L730
.L737:
	movl	36(%rsp), %r10d
	testl	%r10d, %r10d
	je	.L738
	movb	$48, (%rbx)
	movl	$1, %eax
	jmp	.L730
.L976:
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
	jmp	.L736
.L746:
	negl	%esi
	leaq	48(%rsp), %rdi
	call	bn_shr_round
	movl	%eax, %r8d
	movl	336(%rsp), %eax
	cmpl	$1, %r8d
	jbe	.L747
	testl	%eax, %eax
	je	.L846
	leal	-1(%rax), %edx
	movq	%rdi, %rsi
	leaq	52(%rsp,%rdx,4), %rdi
	movl	$1, %edx
.L750:
	movl	(%rsi), %ecx
	addq	$4, %rsi
	addq	%rcx, %rdx
	movl	%edx, -4(%rsi)
	shrq	$32, %rdx
	cmpq	%rdi, %rsi
	jne	.L750
	testq	%rdx, %rdx
	je	.L747
	leal	1(%rax), %edx
.L749:
	movl	$1, 48(%rsp,%rax,4)
	movl	%edx, %eax
	movl	%edx, 336(%rsp)
	jmp	.L747
.L973:
	movl	$79, %r8d
.L755:
	movl	%r8d, %eax
	movl	$1, %ecx
	movl	$3435973837, %r9d
	movl	1264(%rsp,%rax,4), %esi
.L759:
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
	ja	.L759
	leaq	1584(%rsp), %r13
	leal	-1(%r12), %ecx
	leaq	1585(%rsp), %rax
	movq	%rcx, %r11
	leal	-1(%r12,%r13), %esi
	addq	%rax, %rcx
	movq	%r13, %rax
	jmp	.L761
.L977:
	movl	%esi, %edx
	subl	%eax, %edx
	movzbl	960(%rsp,%rdx), %edx
.L761:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L977
	testl	%r8d, %r8d
	je	.L762
	leaq	1264(%rsp), %r14
	leal	-1(%r8), %eax
	movl	$3435973837, %r10d
	leaq	(%r14,%rax,4), %rbp
.L764:
	movl	%r11d, %edi
	movl	0(%rbp), %edx
	addl	$9, %r11d
	movl	%r11d, %ecx
	.p2align 4,,10
	.p2align 3
.L763:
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
	jne	.L763
	leaq	-4(%rbp), %rax
	cmpq	%r14, %rbp
	je	.L978
	movq	%rax, %rbp
	jmp	.L764
.L978:
	leal	(%r8,%r8,8), %eax
	addl	%eax, %r12d
.L762:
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
.L766:
	leal	-1(%r8), %eax
	leaq	352(%rsp), %rcx
	leaq	356(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L767:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.L767
	testq	%rax, %rax
	je	.L768
	movl	%r8d, %edx
	movl	$1, %r9d
	addl	$1, %r8d
	movl	%eax, 352(%rsp,%rdx,4)
.L768:
	subl	$1, %edi
	jne	.L766
	testb	%r9b, %r9b
	je	.L770
	movl	%r8d, 640(%rsp)
.L770:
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
	je	.L771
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
.L772:
	leal	-1(%r11), %eax
	movq	%rdi, %rcx
	leaq	(%r8,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L773:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rsi, %rcx
	jne	.L773
	testq	%rax, %rax
	je	.L774
	movl	%r11d, %edx
	movl	%r9d, %ebp
	addl	$1, %r11d
	movl	%eax, 656(%rsp,%rdx,4)
.L774:
	subl	$1, %r10d
	jne	.L772
	testb	%bpl, %bpl
	je	.L776
	movl	%r11d, 944(%rsp)
.L776:
	leal	338(%r15), %esi
	call	bn_shl
.L777:
	leaq	960(%rsp), %r8
	cmpl	$1, %r12d
	je	.L814
	leal	1(%r12), %eax
	leaq	960(%rsp), %r8
	movq	%rbx, 24(%rsp)
	movl	$2, %r14d
	movl	%eax, 32(%rsp)
	leaq	1585(%rsp), %rbp
	movl	$1, %r15d
	movq	%r8, %rbx
.L810:
	movl	%r15d, 4(%rsp)
	movq	%r13, %rdx
	xorl	%esi, %esi
	.p2align 4,,10
	.p2align 3
.L784:
	movzbl	(%rdx), %eax
	leaq	(%rsi,%rsi,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rsi
	cmpq	%rdx, %rbp
	jne	.L784
	cmpb	$53, 0(%rbp)
	ja	.L785
	je	.L979
.L786:
	movl	32(%rsp), %r10d
	movq	%r10, %rcx
	subq	%r14, %rcx
	cmpq	$9, %rsi
	ja	.L980
.L788:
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
	je	.L792
	.p2align 4,,10
	.p2align 3
.L791:
	leal	-1(%rdi), %eax
	movq	%rbx, %rcx
	leaq	964(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L793:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.L793
	testq	%rax, %rax
	je	.L794
	movl	%edi, %edx
	movl	$1, %r11d
	addl	$1, %edi
	movl	%eax, 960(%rsp,%rdx,4)
.L794:
	addl	$1, %r9d
	cmpl	%r10d, %r9d
	jne	.L791
	testb	%r11b, %r11b
	je	.L792
	movl	%edi, 1248(%rsp)
.L792:
	movl	%r10d, %esi
	movq	%rbx, %rdi
	call	bn_shl
	movl	1248(%rsp), %esi
	cmpl	944(%rsp), %esi
	je	.L797
	jnb	.L798
	cmpl	640(%rsp), %esi
	jne	.L799
	movl	$-1, %ecx
	leal	-1(%rsi), %eax
	jmp	.L806
	.p2align 4,,10
	.p2align 3
.L809:
	movl	%eax, %edx
	subl	$1, %eax
	movl	352(%rsp,%rdx,4), %edi
	cmpl	%edi, 960(%rsp,%rdx,4)
	jne	.L981
.L806:
	cmpl	$-1, %eax
	jne	.L809
.L805:
	testb	$1, 8(%rsp)
	je	.L961
.L799:
	movl	%r14d, %eax
	addq	$1, %r15
	addq	$1, %r14
	addq	$1, %rbp
	cmpl	$17, %eax
	ja	.L962
	cmpl	%r12d, %eax
	jb	.L810
.L962:
	movq	%rbx, %r8
	movq	24(%rsp), %rbx
.L814:
	movl	$17, %eax
	cmpl	%eax, %r12d
	cmovbe	%r12d, %eax
	movl	%eax, 4(%rsp)
.L812:
	movl	4(%rsp), %edi
	xorl	%edx, %edx
	xorl	%esi, %esi
.L815:
	movzbl	0(%r13,%rdx), %eax
	leaq	(%rsi,%rsi,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rsi
	cmpl	%edx, %edi
	ja	.L815
	movl	4(%rsp), %eax
	cmpl	%r12d, %eax
	jnb	.L816
	cmpb	$53, 1584(%rsp,%rax)
	ja	.L817
	jne	.L816
	testb	$1, %sil
	jne	.L817
	movl	4(%rsp), %eax
	addl	$1, %eax
	cmpl	%r12d, %eax
	jb	.L818
	jmp	.L816
	.p2align 4,,10
	.p2align 3
.L982:
	addq	$1, %rax
	cmpl	%eax, %r12d
	jbe	.L816
.L818:
	cmpb	$48, 0(%r13,%rax)
	je	.L982
.L817:
	addq	$1, %rsi
.L816:
	movabsq	$-3689348814741910323, %r9
	xorl	%ecx, %ecx
.L819:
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
	ja	.L819
	cmpl	4(%rsp), %ecx
	jbe	.L820
	leal	-340(%r12), %eax
	xorl	%ecx, %ecx
	movl	%eax, 20(%rsp)
	testl	%edi, %edi
	je	.L824
	leal	-1(%rdi), %eax
	movl	%edi, %ecx
	movq	%rax, %rdx
	movzbl	960(%rsp,%rax), %eax
	movl	%edx, %edi
.L820:
	xorl	%edx, %edx
	jmp	.L822
.L983:
	movl	%edi, %eax
	subl	%edx, %eax
	movzbl	960(%rsp,%rax), %eax
.L822:
	movb	%al, 0(%r13,%rdx)
	addq	$1, %rdx
	cmpl	%ecx, %edx
	jb	.L983
	cmpl	$1, %ecx
	jbe	.L823
.L984:
	leal	-1(%rcx), %edx
	cmpb	$48, 1584(%rsp,%rdx)
	movq	%rdx, %rax
	jne	.L823
	movl	%eax, %ecx
.L824:
	cmpl	$1, %ecx
	ja	.L984
.L823:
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
	jle	.L985
	movl	%ecx, %esi
	cmpq	%rsi, %rax
	jge	.L829
	cmpb	$52, 1584(%rsp,%rax)
	movl	%eax, %ecx
	jbe	.L835
	leal	-1(%rax), %esi
	movq	%rsi, %rax
	addq	%r13, %rsi
	subl	%esi, %eax
	jmp	.L832
.L831:
	movb	$48, (%rsi)
	leaq	-1(%rsi), %r10
	cmpq	%rsi, %r13
	je	.L986
	movq	%r10, %rsi
.L832:
	movzbl	(%rsi), %r10d
	leal	(%rax,%rsi), %r11d
	cmpb	$57, %r10b
	je	.L831
	movl	%r11d, %eax
	addl	$1, %r10d
	movb	%r10b, 1584(%rsp,%rax)
	jmp	.L835
	.p2align 4,,10
	.p2align 3
.L797:
	leal	-1(%rsi), %eax
	movl	%eax, %edx
	jmp	.L802
	.p2align 4,,10
	.p2align 3
.L804:
	movl	%edx, %ecx
	subl	$1, %edx
	movl	656(%rsp,%rcx,4), %edi
	cmpl	%edi, 960(%rsp,%rcx,4)
	jne	.L987
.L802:
	cmpl	$-1, %edx
	jne	.L804
	xorl	%ecx, %ecx
	cmpl	%esi, 640(%rsp)
	je	.L806
	jmp	.L805
.L979:
	testb	$1, %sil
	jne	.L785
	cmpl	%r14d, %r12d
	jbe	.L786
	movq	%r14, %rax
	jmp	.L787
.L988:
	addq	$1, %rax
	cmpl	%eax, %r12d
	jbe	.L786
.L787:
	cmpb	$48, 0(%r13,%rax)
	je	.L988
.L785:
	addq	$1, %rsi
	jmp	.L786
.L980:
	movq	%rsi, %rdx
	movl	$1, %r9d
	.p2align 4,,10
	.p2align 3
.L789:
	movabsq	$-3689348814741910323, %rax
	movq	%rdx, %rdi
	addl	$1, %r9d
	mulq	%rdx
	shrq	$3, %rdx
	cmpq	$99, %rdi
	ja	.L789
	cmpl	%r9d, 4(%rsp)
	jnb	.L788
	movabsq	$-3689348814741910323, %rax
	movq	%r10, %rcx
	mulq	%rsi
	subq	%r15, %rcx
	movq	%rdx, %rsi
	shrq	$3, %rsi
	jmp	.L788
.L987:
	jnb	.L803
	movl	$-1, %ecx
	cmpl	640(%rsp), %esi
	je	.L806
	jmp	.L799
.L981:
	jnb	.L808
	cmpl	$1, %ecx
	je	.L961
.L808:
	testl	%ecx, %ecx
	jne	.L799
	jmp	.L805
.L798:
	cmpl	640(%rsp), %esi
	jne	.L970
	movl	$1, %ecx
	leal	-1(%rsi), %eax
	jmp	.L806
.L970:
	jnb	.L799
.L961:
	movq	%rbx, %r8
	movq	24(%rsp), %rbx
	jmp	.L812
.L803:
	cmpl	640(%rsp), %esi
	jne	.L970
	movl	$1, %ecx
	jmp	.L806
.L989:
	leal	-1(%rcx), %esi
	cmpb	$48, 1584(%rsp,%rsi)
	movq	%rsi, %rax
	jne	.L969
	movl	%eax, %ecx
.L835:
	cmpl	$1, %ecx
	jne	.L989
.L834:
	xorl	%eax, %eax
	movl	$0, %esi
	cmpb	$48, 1584(%rsp)
	movl	$1, %ecx
	cmovne	%r8, %rax
	cmove	%esi, %edx
	jmp	.L827
	.p2align 4,,10
	.p2align 3
.L771:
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
.L779:
	leal	-1(%r11), %eax
	movq	%rdi, %rcx
	leaq	(%r8,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L780:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.L780
	testq	%rax, %rax
	je	.L781
	movl	%r11d, %edx
	movl	$1, %r9d
	addl	$1, %r11d
	movl	%eax, 656(%rsp,%rdx,4)
.L781:
	subl	$1, %r10d
	jne	.L779
	testb	%r9b, %r9b
	je	.L783
	movl	%r11d, 944(%rsp)
.L783:
	movl	%ebp, %esi
	call	bn_shl
	jmp	.L777
.L829:
	cmpl	$1, %ecx
	je	.L834
.L969:
	movq	%r8, %rax
.L827:
	movl	20(%rsp), %r14d
	movl	$1, %r8d
	leal	1(%r14), %esi
	testl	%r14d, %r14d
	movslq	%esi, %rsi
	cmovs	%r8, %rsi
.L836:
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
	jg	.L738
	testl	%edx, %edx
	jne	.L990
	movq	%rbx, %rsi
	movl	$1, %eax
.L838:
	movl	20(%rsp), %edi
	testl	%edi, %edi
	js	.L839
	leal	1(%rdi), %eax
	xorl	%esi, %esi
	movslq	%eax, %r9
.L841:
	leal	(%rdx,%rsi), %edi
	movl	$48, %r8d
	cmpl	%ecx, %esi
	jnb	.L840
	movzbl	0(%r13,%rsi), %r8d
.L840:
	addq	$1, %rsi
	movb	%r8b, (%rbx,%rdi)
	cmpq	%rsi, %r9
	jne	.L841
	addl	%edx, %eax
.L842:
	movl	16(%rsp), %r10d
	testl	%r10d, %r10d
	je	.L730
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
	jmp	.L844
.L864:
	movl	%eax, %edx
.L844:
	movl	$48, %r8d
	testq	%rsi, %rsi
	js	.L843
	leal	(%r9,%rdx), %eax
	cmpl	%ecx, %eax
	jnb	.L843
	movzbl	0(%r13,%rsi), %r8d
.L843:
	leal	1(%rdx), %eax
	movb	%r8b, (%rbx,%rdx)
	addq	$1, %rsi
	cmpl	%r10d, %eax
	jne	.L864
	movl	16(%rsp), %eax
	addl	%edi, %eax
	jmp	.L730
.L985:
	jne	.L826
	cmpb	$52, 1584(%rsp)
	jbe	.L826
	negl	%esi
	movb	$49, 1584(%rsp)
	movq	%r8, %rax
	movl	$1, %ecx
	movl	%esi, 20(%rsp)
	jmp	.L827
.L826:
	xorl	%edx, %edx
	xorl	%eax, %eax
	movl	$1, %esi
	movl	$1, %ecx
	movb	$48, 1584(%rsp)
	movl	$0, 20(%rsp)
	jmp	.L836
.L990:
	movb	$45, (%rbx)
	leaq	1(%rbx), %rsi
	movl	$2, %eax
	jmp	.L838
.L974:
	subl	$1, %r8d
	jmp	.L755
.L975:
	movl	16(%rsp), %edi
	movl	$11824, %edx
	movw	%dx, (%rbx)
	leaq	2(%rbx), %rdx
	leal	-1(%rdi), %ecx
	leaq	3(%rbx,%rcx), %rcx
.L758:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.L758
	jmp	.L730
.L839:
	movb	$48, (%rsi)
	jmp	.L842
.L846:
	movl	$1, %edx
	jmp	.L749
.L986:
	movb	$49, 1584(%rsp)
	movl	%r9d, 20(%rsp)
	jmp	.L835
	.size	hrdbf_fmt_harbour.part.0, .-hrdbf_fmt_harbour.part.0
	.p2align 4
	.type	ddec, @function
ddec:
	subq	$56, %rsp
	xorl	%r8d, %r8d
	movabsq	$-3689348814741910323, %r9
	.p2align 4,,10
	.p2align 3
.L992:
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
	jbe	.L1002
	cmpl	$19, %r8d
	jbe	.L992
.L1002:
	leaq	32800(%rdi), %r10
	leaq	32959(%rdi), %rsi
	.p2align 4,,10
	.p2align 3
.L1000:
	movb	%cl, 14(%rsp)
	leal	-1(%r8), %r9d
	movq	%r10, %rax
	movb	$0, 15(%rsp)
	jmp	.L994
	.p2align 4,,10
	.p2align 3
.L996:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.L995
.L994:
	cmpb	$0, (%rax)
	jne	.L996
	leaq	14(%rsp), %rdx
	cmpq	%rsi, %rax
	jb	.L997
	jmp	.L995
	.p2align 4,,10
	.p2align 3
.L998:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %rdi
	cmpq	%rsi, %rax
	jnb	.L995
	movzbl	1(%rdx), %ecx
	movq	%rdi, %rdx
.L997:
	testb	%cl, %cl
	jne	.L998
.L995:
	movb	$0, (%rax)
	testl	%r9d, %r9d
	je	.L991
	leal	-2(%r8), %eax
	movl	%r9d, %r8d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.L1000
.L991:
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
.L1010:
	movl	%r8d, %eax
	movzbl	(%rsi,%rax), %ecx
	testb	%cl, %cl
	je	.L1009
	leal	-32(%rcx), %eax
	cmpb	$95, %al
	leaq	32800(%rdi), %rax
	cmovnb	%r9d, %ecx
	jmp	.L1012
	.p2align 4,,10
	.p2align 3
.L1014:
	addq	$1, %rax
	cmpq	%rax, %rdx
	jbe	.L1013
.L1012:
	cmpb	$0, (%rax)
	jne	.L1014
	cmpq	%rdx, %rax
	jnb	.L1013
	movb	%cl, (%rax)
	addq	$1, %rax
.L1013:
	addl	$1, %r8d
	movb	$0, (%rax)
	cmpl	$11, %r8d
	jne	.L1010
.L1009:
	ret
	.size	dname, .-dname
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
	movl	%ecx, 68(%rdi)
	movq	$-100, %rdi
	.p2align 4,,10
	.p2align 3
.L1019:
	movq	%r8, %rax
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L1019
	movq	%rax, %rbx
	testq	%rax, %rax
	js	.L1076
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
	js	.L1022
	leaq	-2048(%rax), %rax
	cmpq	$67106816, %rax
	ja	.L1080
	cmpl	$1, %r12d
	movq	%r13, %rax
	sbbq	%rcx, %rcx
	cqto
	andl	$512, %ecx
	addq	$512, %rcx
	idivq	%rcx
	movq	%rdx, %r15
	testq	%rdx, %rdx
	jne	.L1027
	movq	%r8, %rax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1028
	movq	%r13, 48(%rbp)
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
	jb	.L1029
	movq	$0, 32(%rbp)
.L1030:
	movq	$0, 48(%rbp)
	jmp	.L1073
	.p2align 4,,10
	.p2align 3
.L1080:
	movl	$3, %eax
	movq	%rsi, %rdx
.L1079:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$1, %r8d
	testq	%rax, %rax
	js	.L1074
.L1025:
	movq	32(%rbp), %r10
	movq	$0, 0(%rbp)
	movq	$0, 8(%rbp)
	movq	$0, 16(%rbp)
	movq	$0, 24(%rbp)
	testq	%r10, %r10
	je	.L1047
	movl	$11, %r9d
	movq	48(%rbp), %rsi
	xorl	%edx, %edx
	movq	%r10, %rdi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1048
	movq	40(%rbp), %rdi
	movq	$0, 32(%rbp)
	movq	$0, 48(%rbp)
	testq	%rdi, %rdi
	je	.L1018
	movq	56(%rbp), %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1076
.L1075:
	movq	$0, 40(%rbp)
	movq	$0, 56(%rbp)
.L1018:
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
.L1048:
	movq	40(%rbp), %rdi
	testq	%rdi, %rdi
	je	.L1076
	movq	56(%rbp), %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1076
	movq	$0, 40(%rbp)
	movq	$0, 56(%rbp)
.L1076:
	movl	$7, %r8d
	jmp	.L1018
	.p2align 4,,10
	.p2align 3
.L1022:
	movl	$3, %eax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %r8d
	jmp	.L1025
.L1028:
	movl	$3, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %r8d
	jmp	.L1025
.L1034:
	movl	$3, %eax
	movq	%r9, %rsi
	movq	%r9, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L1074:
	movl	$7, %r8d
	jmp	.L1025
	.p2align 4,,10
	.p2align 3
.L1047:
	movq	40(%rbp), %rdi
	testq	%rdi, %rdi
	je	.L1018
	movq	56(%rbp), %rsi
	movl	$11, %eax
	movq	%r10, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L1075
	jmp	.L1076
	.p2align 4,,10
	.p2align 3
.L1027:
	movl	$3, %eax
	movq	%rsi, %rdx
	jmp	.L1079
	.p2align 4,,10
	.p2align 3
.L1029:
	movq	%rax, 32(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.L1030
	movq	48(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	movq	%rbx, %rdi
	testq	%rdx, %rdx
	jne	.L1031
	jmp	.L1032
	.p2align 4,,10
	.p2align 3
.L1081:
	movq	32(%rbp), %rsi
.L1031:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L1033
	testq	%rax, %rax
	jle	.L1034
	addq	%rax, %r8
.L1033:
	movq	48(%rbp), %rdx
	cmpq	%r8, %rdx
	ja	.L1081
	movq	%rdi, %rbx
.L1032:
	leaq	31(%rsp), %rsi
	xorl	%r8d, %r8d
	movl	$1, %edx
	movq	%rbx, %rdi
	.p2align 4,,10
	.p2align 3
.L1035:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L1035
	movq	%rdi, %rbx
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.L1036
	cmpl	$1, %r12d
	movl	16(%r14), %esi
	movq	48(%rbp), %rax
	sbbq	%rcx, %rcx
	andl	$512, %ecx
	leaq	0(,%rsi,8), %r15
	addq	$512, %rcx
	cmpq	$8388608, %rsi
	ja	.L1038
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
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4095, %rax
	jb	.L1039
	movq	$0, 40(%rbp)
.L1040:
	movq	$0, 56(%rbp)
.L1073:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$8, %r8d
	testq	%rax, %rax
	jns	.L1025
	jmp	.L1074
.L1038:
	movl	$3, %eax
	movq	%r13, %rsi
	movq	%r13, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$4, %r8d
	testq	%rax, %rax
	jns	.L1025
	jmp	.L1074
.L1036:
	movl	$3, %eax
	movq	%r8, %rsi
	movq	%r8, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %r8d
	jmp	.L1025
.L1039:
	movq	%rax, 40(%rbp)
	testq	%rax, %rax
	je	.L1040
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
	je	.L1044
	cmpl	$5, %r8d
	jne	.L1079
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$3, %r8d
	testq	%rax, %rax
	jns	.L1025
	jmp	.L1074
	.p2align 4,,10
	.p2align 3
.L1044:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L1018
	jmp	.L1074
	.size	hrntx_file_open.part.0, .-hrntx_file_open.part.0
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
	jmp	.L1083
	.p2align 4,,10
	.p2align 3
.L1085:
	addq	$1, %rdx
	cmpq	%rdi, %rdx
	jnb	.L1084
.L1083:
	cmpb	$0, (%rdx)
	jne	.L1085
	leaq	14(%rsp), %r8
	cmpq	%rdi, %rdx
	jb	.L1086
	jmp	.L1084
	.p2align 4,,10
	.p2align 3
.L1088:
	movb	%cl, (%rdx)
	addq	$1, %rdx
	leaq	1(%r8), %r9
	cmpq	%rdi, %rdx
	jnb	.L1084
	movzbl	1(%r8), %ecx
	movq	%r9, %r8
.L1086:
	testb	%cl, %cl
	jne	.L1088
.L1084:
	andl	$15, %esi
	movb	$0, (%rdx)
	movzbl	.LC8(%rsi), %edx
	movb	%dl, 14(%rsp)
	jmp	.L1090
	.p2align 4,,10
	.p2align 3
.L1092:
	addq	$1, %rax
	cmpq	%rdi, %rax
	jnb	.L1091
.L1090:
	cmpb	$0, (%rax)
	jne	.L1092
	leaq	14(%rsp), %rdx
	cmpq	%rdi, %rax
	jb	.L1093
	jmp	.L1091
	.p2align 4,,10
	.p2align 3
.L1094:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rdi, %rax
	jnb	.L1091
.L1093:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.L1094
.L1091:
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
	je	.L1103
	movl	16(%rdi), %eax
	movq	$1, 24(%rdi)
	testl	%eax, %eax
	sete	%al
	movb	%al, 39(%rdi)
	movb	%al, 38(%rdi)
	xorl	%eax, %eax
.L1103:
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
	je	.L1106
	xorl	%r8d, %r8d
	testq	%rsi, %rsi
	je	.L1106
	movb	$0, 38(%rdi)
	movq	24(%rdi), %rdx
	jle	.L1108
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
.L1110:
	movl	$1, %edx
	testl	%edi, %edi
	jne	.L1120
	movb	%dl, 39(%rax)
	xorl	%r8d, %r8d
.L1106:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1108:
	movq	%rsi, %rcx
	negq	%rcx
	cmpq	%rcx, %rdx
	ja	.L1111
	xorl	%edx, %edx
	movq	$1, 24(%rdi)
	xorl	%r8d, %r8d
	movb	$1, 38(%rdi)
	movb	%dl, 39(%rax)
	jmp	.L1106
	.p2align 4,,10
	.p2align 3
.L1120:
	cmpq	%rdi, 24(%rax)
	seta	%dl
	xorl	%r8d, %r8d
	movb	%dl, 39(%rax)
	jmp	.L1106
	.p2align 4,,10
	.p2align 3
.L1111:
	addq	%rsi, %rdx
	movq	%rdx, 24(%rdi)
	movl	16(%rdi), %edi
	jmp	.L1110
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
	je	.L1248
	testl	%esi, %esi
	je	.L1249
	movq	%rdx, %rcx
	movzwl	36(%rdi), %edx
	movq	%rdi, %rax
	cmpl	%esi, %edx
	jb	.L1249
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
	ja	.L1249
	movzwl	34(%rax), %r10d
	subq	$1, %rdx
	movzwl	78(%rsi), %esi
	imulq	%r10, %rdx
	movzwl	32(%rax), %r10d
	addq	%r10, %rsi
	addq	%rsi, %rdx
	addq	(%rax), %rdx
	cmpb	$67, %dil
	je	.L1251
	movl	%edi, %esi
	andl	$-9, %esi
	cmpb	$70, %sil
	je	.L1252
	movzbl	(%rdx), %esi
	cmpb	$77, %dil
	je	.L1253
	cmpb	$68, %dil
	je	.L1254
	cmpb	$4, %r9b
	jne	.L1154
	cmpb	$73, %dil
	je	.L1255
.L1156:
	cmpb	$66, %dil
	je	.L1256
	cmpb	$64, %dil
	je	.L1204
	cmpb	$84, %dil
	je	.L1204
	movl	%esi, %eax
	andl	$-33, %eax
	cmpb	$84, %al
	je	.L1169
	cmpb	$89, %al
	je	.L1169
	movl	%esi, %eax
	andl	$-9, %eax
	cmpb	$102, %al
	je	.L1249
	subl	$32, %esi
	movl	$5, %r8d
	cmpb	$46, %sil
	ja	.L1248
	movabsq	$-70645769568258, %rax
	btq	%rsi, %rax
	jc	.L1248
	.p2align 4,,10
	.p2align 3
.L1249:
	xorl	%r8d, %r8d
.L1248:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1154:
	cmpb	$73, %dil
	jne	.L1156
	movq	(%rdx), %rax
	testb	%r8b, %r8b
	movl	$20, %edx
	movq	%rax, 16(%rcx)
	leal	21(%r8), %eax
	cmove	%edx, %eax
	xorl	%r8d, %r8d
	movb	%al, 1(%rcx)
	jmp	.L1248
	.p2align 4,,10
	.p2align 3
.L1251:
	movq	%rdx, 8(%rcx)
	xorl	%r8d, %r8d
	jmp	.L1248
	.p2align 4,,10
	.p2align 3
.L1204:
	movl	(%rdx), %eax
	movl	4(%rdx), %edx
	xorl	%r8d, %r8d
	salq	$32, %rax
	orq	%rdx, %rax
	movq	%rax, 48(%rcx)
	jmp	.L1248
	.p2align 4,,10
	.p2align 3
.L1252:
	movzbl	%r9b, %esi
	xorl	%eax, %eax
	testl	%esi, %esi
	je	.L1249
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	jmp	.L1126
	.p2align 4,,10
	.p2align 3
.L1128:
	leal	1(%rax), %r10d
	addq	$1, %rax
	cmpl	%eax, %esi
	jbe	.L1127
.L1126:
	movzbl	(%rdx,%rax), %r9d
	movl	%eax, %r10d
	cmpb	$32, %r9b
	je	.L1128
	jmp	.L1129
	.p2align 4,,10
	.p2align 3
.L1176:
	movl	%edi, %esi
.L1129:
	cmpl	%esi, %r10d
	jnb	.L1127
	leal	-1(%rsi), %eax
	cmpb	$32, (%rdx,%rax)
	movq	%rax, %rdi
	je	.L1176
	movabsq	$9223372036854775807, %rbx
	leal	-43(%r9), %eax
	xorl	%ebp, %ebp
	testb	$-3, %al
	jne	.L1173
.L1172:
	movabsq	$-9223372036854775808, %rbx
	xorl	%ebp, %ebp
	addl	$1, %r10d
	movabsq	$9223372036854775807, %rax
	cmpb	$45, %r9b
	cmovne	%rax, %rbx
	sete	%bpl
.L1131:
	cmpl	%esi, %r10d
	jnb	.L1184
	leal	-1(%rsi), %edi
.L1173:
	movl	%r10d, %eax
	subl	%r10d, %edi
	xorl	%r12d, %r12d
	xorl	%r10d, %r10d
	leaq	(%rdx,%rax), %r9
	leaq	1(%rdx,%rax), %rax
	xorl	%r11d, %r11d
	xorl	%edx, %edx
	movabsq	$-3689348814741910323, %r13
	addq	%rax, %rdi
	jmp	.L1134
	.p2align 4,,10
	.p2align 3
.L1258:
	testl	%r11d, %r11d
	jne	.L1202
	movl	$1, %r11d
.L1132:
	addq	$1, %r9
	cmpq	%r9, %rdi
	je	.L1257
.L1134:
	movzbl	(%r9), %eax
	movq	%rax, %rsi
	cmpb	$46, %al
	je	.L1258
.L1202:
	subl	$48, %eax
	cmpl	$9, %eax
	ja	.L1184
	movl	%eax, %r14d
	movq	%rbx, %rdx
	subq	%r14, %rdx
	movq	%rdx, %rax
	mulq	%r13
	shrq	$3, %rdx
	cmpq	%r10, %rdx
	jb	.L1187
	leaq	(%r10,%r10,4), %rax
	movl	$1, %edx
	leaq	-48(%rsi,%rax,2), %r10
	testl	%r11d, %r11d
	je	.L1132
	addl	$1, %r12d
	movl	%r11d, %edx
	jmp	.L1132
	.p2align 4,,10
	.p2align 3
.L1256:
	movsd	(%rdx), %xmm2
	movapd	%xmm2, %xmm0
	testl	%r8d, %r8d
	je	.L1159
	movsd	.LC0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1160:
	mulsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%r8d, %eax
	jne	.L1160
.L1159:
	comisd	.LC10(%rip), %xmm0
	movb	$20, 1(%rcx)
	ja	.L1161
	movsd	.LC11(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.L1161
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.L1259
	addsd	.LC12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rax
.L1166:
	movq	%rax, 16(%rcx)
	xorl	%r8d, %r8d
	jmp	.L1248
	.p2align 4,,10
	.p2align 3
.L1169:
	movb	$1, 56(%rcx)
	xorl	%r8d, %r8d
	jmp	.L1248
	.p2align 4,,10
	.p2align 3
.L1161:
	movb	$1, 24(%rcx)
	xorl	%r8d, %r8d
	movsd	%xmm2, 32(%rcx)
	jmp	.L1248
	.p2align 4,,10
	.p2align 3
.L1127:
	cmpl	%esi, %r10d
	je	.L1123
	movabsq	$9223372036854775807, %rbx
	movl	%r10d, %eax
	xorl	%ebp, %ebp
	movzbl	(%rdx,%rax), %r9d
	leal	-43(%r9), %eax
	testb	$-3, %al
	je	.L1172
	jmp	.L1131
	.p2align 4,,10
	.p2align 3
.L1123:
	xorl	%r8d, %r8d
.L1121:
	popq	%rbx
	movl	%r8d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L1253:
	xorl	%r8d, %r8d
	.p2align 4,,10
	.p2align 3
.L1141:
	movzbl	(%rdx,%r8), %esi
	movl	%r8d, %edi
	cmpb	$32, %sil
	jne	.L1260
	addq	$1, %r8
	cmpq	$10, %r8
	jne	.L1141
	jmp	.L1249
	.p2align 4,,10
	.p2align 3
.L1254:
	leaq	8(%rdx), %rsi
	movq	%rdx, %rax
	.p2align 4,,10
	.p2align 3
.L1151:
	cmpb	$32, (%rax)
	jne	.L1192
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.L1151
	jmp	.L1249
	.p2align 4,,10
	.p2align 3
.L1257:
	testl	%edx, %edx
	je	.L1184
	movzbl	%r8b, %esi
	movl	$5, %r8d
	cmpl	%r12d, %esi
	jb	.L1121
	leal	1(%r12), %eax
	jbe	.L1135
	movabsq	$922337203685477580, %rdi
	cmpq	%rdi, %r10
	jbe	.L1136
	jmp	.L1187
	.p2align 4,,10
	.p2align 3
.L1137:
	cmpq	%rdi, %r10
	ja	.L1187
.L1136:
	leaq	(%r10,%r10,4), %r10
	movl	%eax, %edx
	addl	$1, %eax
	addq	%r10, %r10
	cmpl	%edx, %esi
	jne	.L1137
	testl	%ebp, %ebp
	jne	.L1171
.L1139:
	movq	%r10, %rax
.L1140:
	movq	%rax, 16(%rcx)
	xorl	%r8d, %r8d
	jmp	.L1121
	.p2align 4,,10
	.p2align 3
.L1187:
	movl	$4, %r8d
	jmp	.L1121
	.p2align 4,,10
	.p2align 3
.L1184:
	movl	$5, %r8d
	jmp	.L1121
.L1255:
	movslq	(%rdx), %rax
	testb	%r8b, %r8b
	movl	$10, %edx
	movq	%rax, 16(%rcx)
	leal	11(%r8), %eax
	cmove	%edx, %eax
	xorl	%r8d, %r8d
	movb	%al, 1(%rcx)
	jmp	.L1248
.L1192:
	xorl	%edi, %edi
	.p2align 4,,10
	.p2align 3
.L1150:
	movzbl	(%rdx), %eax
	leal	-48(%rax), %r8d
	cmpb	$9, %r8b
	ja	.L1193
	leal	(%rdi,%rdi,4), %edi
	addq	$1, %rdx
	leal	-48(%rax,%rdi,2), %edi
	cmpq	%rsi, %rdx
	jne	.L1150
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
	ja	.L1248
	cmpl	$9999, %edi
	jbe	.L1248
	testl	%r9d, %r9d
	je	.L1248
	movzbl	days.1(%rdx), %r10d
	cmpl	$2, %eax
	je	.L1261
.L1152:
	movl	$5, %r8d
	cmpl	%r10d, %r9d
	ja	.L1248
	movl	%edi, 40(%rcx)
	xorl	%r8d, %r8d
	jmp	.L1248
.L1260:
	xorl	%r8d, %r8d
	jmp	.L1145
	.p2align 4,,10
	.p2align 3
.L1262:
	subl	$48, %esi
	leaq	(%r8,%r8,4), %r8
	addl	$1, %edi
	movslq	%esi, %rsi
	leaq	(%rsi,%r8,2), %r8
	cmpl	$10, %edi
	je	.L1144
	movl	%edi, %esi
	movzbl	(%rdx,%rsi), %esi
.L1145:
	leal	-48(%rsi), %r9d
	cmpb	$9, %r9b
	jbe	.L1262
.L1193:
	movl	$5, %r8d
	jmp	.L1248
.L1144:
	testq	%r8, %r8
	je	.L1249
	movq	56(%rax), %rdx
	movq	%rdx, %rsi
	shrq	$9, %rsi
	cmpq	%rsi, %r8
	ja	.L1249
	salq	$9, %r8
	cmpq	%r8, %rdx
	jbe	.L1249
	movq	48(%rax), %rsi
	movq	%r8, %rax
	.p2align 4,,10
	.p2align 3
.L1146:
	cmpb	$26, (%rsi,%rax)
	je	.L1147
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L1146
.L1147:
	addq	%r8, %rsi
	subq	%r8, %rax
	xorl	%r8d, %r8d
	movq	%rsi, 8(%rcx)
	movq	%rax, 64(%rcx)
	jmp	.L1248
.L1259:
	subsd	.LC12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rax
	jmp	.L1166
.L1261:
	movl	$3518437209, %eax
	imulq	%rax, %rsi
	shrq	$45, %rsi
	testb	$3, %sil
	jne	.L1152
	movl	$100, %r8d
	movl	%esi, %eax
	xorl	%edx, %edx
	divl	%r8d
	testl	%edx, %edx
	jne	.L1153
	movl	$400, %r8d
	movl	%esi, %eax
	xorl	%edx, %edx
	divl	%r8d
	testl	%edx, %edx
	jne	.L1152
.L1153:
	addl	$1, %r10d
	jmp	.L1152
.L1135:
	testl	%ebp, %ebp
	je	.L1139
	movl	$1, %edx
	movq	%r10, %rax
	salq	$63, %rdx
	cmpq	%rdx, %r10
	je	.L1140
.L1171:
	movq	%r10, %rax
	negq	%rax
	jmp	.L1140
	.size	hrdbf_get, .-hrdbf_get
	.p2align 4
	.globl	hrdbf_deleted
	.type	hrdbf_deleted, @function
hrdbf_deleted:
	endbr64
	cmpb	$0, 40(%rdi)
	movl	$6, %eax
	je	.L1263
	movq	24(%rdi), %rax
	movl	16(%rdi), %ecx
	xorl	%edx, %edx
	cmpq	%rcx, %rax
	ja	.L1265
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	(%rdi), %rax
	cmpb	$42, (%rax,%rdx)
	sete	%dl
.L1265:
	movb	%dl, (%rsi)
	xorl	%eax, %eax
.L1263:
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
	.section	.rodata.str1.1
.LC46:
	.string	"' has unsupported type '"
	.section	.rodata.str1.8
	.align 8
.LC47:
	.string	"' (only C/N/D/L/F/I/B/@/T, no memo)"
	.align 8
.LC48:
	.string	"field widths exceed the 65535 record limit"
	.align 8
.LC49:
	.string	"field descriptors not terminated by 0x0D"
	.section	.rodata.str1.1
.LC50:
	.string	"table declares no fields"
	.section	.rodata.str1.8
	.align 8
.LC51:
	.string	"field widths plus delete flag sum to "
	.section	.rodata.str1.1
.LC52:
	.string	" but header record length is "
	.section	.rodata.str1.8
	.align 8
.LC53:
	.string	"nonzero byte between field descriptors and header end"
	.section	.rodata.str1.1
.LC54:
	.string	"header record count "
.LC55:
	.string	" exceeds the "
.LC56:
	.string	" records physically present"
	.section	.rodata.str1.8
	.align 8
.LC57:
	.string	"unexpected trailing bytes after the last record (no 0x1A terminator)"
	.section	.rodata.str1.1
.LC58:
	.string	"record "
.LC59:
	.string	" has delete flag 0x"
.LC60:
	.string	" (expected space or '*')"
.LC61:
	.string	" field '"
	.section	.rodata.str1.8
	.align 8
.LC62:
	.string	" (logical byte must be T/F/Y/N/?/space)"
	.section	.rodata.str1.1
.LC63:
	.string	" inside a deleted record"
.LC64:
	.string	"duplicate field name '"
.LC65:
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
	jbe	.L1381
	movzbl	(%rsi), %eax
	movq	%rsi, %rbx
	movq	%rdx, %r12
	movq	%rcx, %r13
	cmpb	$3, %al
	je	.L1271
	testq	%rcx, %rcx
	je	.L1325
	cmpb	$-125, %al
	jne	.L1325
.L1271:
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
	jbe	.L1273
	movzwl	%r14w, %eax
	movq	%rax, 8(%rsp)
	cmpq	%r12, %rax
	ja	.L1273
	testl	%edi, %edi
	je	.L1273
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
.L1306:
	cmpb	$13, (%r9)
	je	.L1382
	cmpq	32(%rsp), %r13
	je	.L1383
	movzwl	hrdbf_open_tmp+36(%rip), %r14d
	cmpw	$2046, %r14w
	je	.L1384
	leal	1(%r14), %edx
	movq	%r14, %r8
	movzwl	%r14w, %r15d
	xorl	%eax, %eax
	movw	%dx, hrdbf_open_tmp+36(%rip)
	salq	$4, %r8
	.p2align 4,,10
	.p2align 3
.L1281:
	movzbl	(%r9,%rax), %ecx
	movb	%cl, hrdbf_open_tmp+64(%r8,%rax)
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L1281
	movq	%r15, %rax
	salq	$4, %rax
	movzbl	hrdbf_open_tmp+64(%rax), %r11d
	testb	%r11b, %r11b
	je	.L1282
	movzwl	%dx, %eax
	cmpw	$1, %dx
	jbe	.L1283
	leal	-1(%rax), %r10d
	leaq	hrdbf_open_tmp+65(%r8), %rbx
	xorl	%esi, %esi
	salq	$4, %r10
	leaq	hrdbf_open_tmp+75(%r8), %rdi
	.p2align 4,,10
	.p2align 3
.L1284:
	movq	%rbx, %rax
	movl	%r11d, %edx
	jmp	.L1287
	.p2align 4,,10
	.p2align 3
.L1386:
	movzbl	(%rax), %edx
	addq	$1, %rax
.L1287:
	movq	%rax, %rcx
	subq	%r8, %rcx
	cmpb	%dl, -1(%rcx,%rsi)
	jne	.L1385
	cmpq	%rdi, %rax
	jne	.L1386
	movl	$.LC64, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC65, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1268
	.p2align 4,,10
	.p2align 3
.L1273:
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
.L1268:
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
.L1385:
	addq	$16, %rsi
	cmpq	%r10, %rsi
	jne	.L1284
.L1283:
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
	je	.L1387
	cmpb	$67, %cl
	je	.L1388
	cmpb	$78, %cl
	je	.L1389
	cmpb	$70, %cl
	je	.L1390
	cmpb	$76, %cl
	je	.L1391
	cmpb	$68, %cl
	je	.L1392
	cmpq	$0, 40(%rsp)
	je	.L1297
	cmpb	$77, %cl
	je	.L1393
.L1297:
	cmpb	$73, %cl
	je	.L1394
	cmpb	$66, %cl
	je	.L1395
	cmpb	$64, %cl
	je	.L1330
	cmpb	$84, %cl
	jne	.L1302
.L1330:
	cmpb	$8, %al
	je	.L1290
	movl	$.LC44, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC45, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1268
	.p2align 4,,10
	.p2align 3
.L1381:
	movl	$.LC15, %esi
	call	dset
	movl	$1, %eax
	jmp	.L1268
.L1325:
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
	jmp	.L1268
.L1388:
	testb	%sil, %sil
	jne	.L1396
.L1290:
	addl	%eax, %r12d
	cmpl	$65535, %r12d
	ja	.L1397
	addq	$32, %r13
	addq	$32, %r9
	cmpq	%r13, 8(%rsp)
	ja	.L1306
	movl	$.LC49, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$1, %eax
	jmp	.L1268
.L1391:
	cmpw	$1, 12(%rdx)
	je	.L1290
	movl	$.LC34, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC35, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1268
	.p2align 4,,10
	.p2align 3
.L1389:
	cmpb	%sil, %al
	jbe	.L1326
	cmpb	$17, %sil
	jbe	.L1290
.L1326:
	movl	$.LC29, %esi
.L1380:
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
	jmp	.L1268
	.p2align 4,,10
	.p2align 3
.L1390:
	cmpb	%sil, %al
	jbe	.L1327
	cmpb	$17, %sil
	jbe	.L1290
.L1327:
	movl	$.LC33, %esi
	jmp	.L1380
	.p2align 4,,10
	.p2align 3
.L1392:
	cmpw	$8, 12(%rdx)
	je	.L1290
	movl	$.LC36, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC37, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1268
	.p2align 4,,10
	.p2align 3
.L1282:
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
	jmp	.L1268
.L1383:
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
	jmp	.L1268
.L1384:
	movl	$.LC23, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$4, %eax
	jmp	.L1268
.L1382:
	movzwl	hrdbf_open_tmp+36(%rip), %r10d
	movl	%r12d, %ecx
	movq	%r13, %rax
	movzwl	48(%rsp), %r14d
	movq	56(%rsp), %rbx
	movq	64(%rsp), %r12
	movq	40(%rsp), %r13
	testw	%r10w, %r10w
	je	.L1398
	addq	$1, %rax
	cmpl	%ecx, 24(%rsp)
	je	.L1308
	jmp	.L1399
	.p2align 4,,10
	.p2align 3
.L1309:
	addq	$1, %rax
	cmpb	$0, -1(%rbx,%rax)
	jne	.L1400
.L1308:
	cmpq	%rax, 8(%rsp)
	ja	.L1309
	movl	%ecx, %r11d
	movq	%r12, %rax
	xorl	%edx, %edx
	subq	8(%rsp), %rax
	divq	%r11
	movl	16(%rsp), %r9d
	cmpq	%rax, %r9
	ja	.L1401
	movq	%r9, %rax
	imulq	%r11, %rax
	addq	8(%rsp), %rax
	cmpq	%rax, %r12
	je	.L1311
	movq	%r12, %rdx
	subq	%rax, %rdx
	cmpq	$1, %rdx
	jne	.L1312
	cmpb	$26, (%rbx,%rax)
	je	.L1311
.L1312:
	movl	$.LC57, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$1, %eax
	jmp	.L1268
.L1393:
	cmpw	$10, 12(%rdx)
	je	.L1290
	movl	$.LC38, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC39, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1268
	.p2align 4,,10
	.p2align 3
.L1395:
	cmpb	$8, %al
	jne	.L1329
	cmpb	$17, %sil
	jbe	.L1290
.L1329:
	movl	$.LC42, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC43, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1268
	.p2align 4,,10
	.p2align 3
.L1394:
	leal	-4(%rax), %edx
	andl	$251, %edx
	jne	.L1328
	cmpb	$17, %sil
	jbe	.L1290
.L1328:
	movl	$.LC40, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC41, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1268
	.p2align 4,,10
	.p2align 3
.L1387:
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
	jmp	.L1268
.L1400:
	movl	$.LC53, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$1, %eax
	jmp	.L1268
.L1397:
	movl	$.LC48, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$4, %eax
	jmp	.L1268
.L1396:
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
	jmp	.L1268
.L1399:
	movl	$.LC51, %esi
	movq	%rbp, %rdi
	call	dset
	movl	%ecx, %esi
	movq	%rbp, %rdi
	call	ddec
	movl	$.LC52, %esi
	movq	%rbp, %rdi
	call	dcat
	movzwl	hrdbf_open_tmp+34(%rip), %esi
	movq	%rbp, %rdi
	call	ddec
	movl	$1, %eax
	jmp	.L1268
.L1398:
	movl	$.LC50, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$1, %eax
	jmp	.L1268
.L1302:
	movl	$.LC25, %esi
	movq	%rbp, %rdi
	call	dset
	movq	%rbp, %rdi
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	call	dname
	movl	$.LC46, %esi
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
	movl	$.LC47, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	$3, %eax
	jmp	.L1268
.L1311:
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
	je	.L1321
	movb	%cl, 40(%rsp)
	movl	%r10d, %r15d
	xchgq	%r11, %r13
	movq	%r12, %r10
	movq	%r9, %r12
	movq	%rbx, %r9
	movq	%r8, %rbx
	movq	%rbp, %r8
.L1320:
	movq	24(%rsp), %rax
	addq	$1, %rbx
	movzbl	(%rax), %eax
	movb	%al, 8(%rsp)
	cmpb	$32, %al
	je	.L1315
	cmpb	$42, %al
	jne	.L1402
.L1315:
	movl	$1, %esi
	movq	%rbx, hrdbf_open_tmp+24(%rip)
	movq	%rbx, %rbp
	movl	%esi, %ebx
	jmp	.L1319
.L1316:
	addl	$1, %ebx
	cmpl	32(%rsp), %ebx
	ja	.L1403
.L1319:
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
	je	.L1316
	xchgq	%rbp, %r8
	movl	$.LC58, %esi
	movl	%eax, (%rsp)
	movq	%rbp, %rdi
	call	dset
	movq	%r8, %rsi
	movq	%rbp, %rdi
	call	ddec
	movl	$.LC61, %esi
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
	je	.L1404
.L1318:
	cmpb	$42, 8(%rsp)
	jne	.L1268
	movl	$.LC63, %esi
	movq	%rbp, %rdi
	movl	%eax, (%rsp)
	call	dcat
	movl	(%rsp), %eax
	jmp	.L1268
.L1403:
	addq	%r13, 24(%rsp)
	movq	%rbp, %rbx
	cmpq	%rbp, %r12
	jne	.L1320
	movzbl	40(%rsp), %ecx
	movq	%r10, %r12
	movq	%r8, %rbp
	movq	%r9, %rbx
	movl	%r15d, %r10d
	movq	%r11, %r13
.L1321:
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
.L1314:
	cmpl	%ecx, %esi
	jbe	.L1405
	leaq	-11(%rax), %rdx
.L1322:
	movzbl	hrdbf_open_tmp(%rdx), %edi
	movb	%dil, 0(%rbp,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.L1322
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
	jmp	.L1314
.L1401:
	movl	$.LC54, %esi
	movq	%rbp, %rdi
	call	dset
	movl	hrdbf_open_tmp+16(%rip), %esi
	movq	%rbp, %rdi
	call	ddec
	movl	$.LC55, %esi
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
	movl	$.LC56, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	$1, %eax
	jmp	.L1268
.L1405:
	movb	$1, 40(%rbp)
	xorl	%eax, %eax
	jmp	.L1268
.L1402:
	movq	%r8, %rdi
	movl	$.LC58, %esi
	movq	%r8, %rbp
	call	dset
	movq	%r8, %rdi
	movq	%rbx, %rsi
	call	ddec
	movl	$.LC59, %esi
	movq	%rbp, %rdi
	call	dcat
	movzbl	8(%rsp), %esi
	movq	%rbp, %rdi
	call	dhex
	movl	$.LC60, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	$5, %eax
	jmp	.L1268
.L1404:
	movl	$.LC62, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	(%rsp), %eax
	jmp	.L1318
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
	jbe	.L1427
	movl	$4, %eax
	cmpl	$17, %edx
	jne	.L1409
.L1427:
	cmpl	$12, %edx
	je	.L1434
	cmpl	$5, %edx
	je	.L1413
	shrq	$8, %rdi
	movl	$4, %eax
	jne	.L1435
	xorl	%eax, %eax
	cmpl	$11, %edx
	jne	.L1409
	movl	$4, %eax
	cmpq	$99991231, %rsi
	ja	.L1409
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.L1409
	movabsq	$3777893186295716171, %rdx
	movq	%rsi, %rax
	mulq	%rdx
	movl	$4, %eax
	movq	%rdx, %rcx
	shrq	$11, %rcx
	leal	-1(%rcx), %edx
	cmpl	$9998, %edx
	ja	.L1409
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
	je	.L1426
	cmpl	$11, %edx
	ja	.L1426
	movl	days.0(,%rdx,4), %eax
	cmpl	$2, %r8d
	je	.L1436
.L1415:
	cmpl	%esi, %eax
	setb	%al
	movzbl	%al, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1434:
	movq	%rdi, %rcx
	movl	$4, %eax
	shrq	$32, %rcx
	jne	.L1409
	movq	%rdi, %rdx
	shrq	$16, %rdx
	jne	.L1437
.L1409:
	ret
	.p2align 4,,10
	.p2align 3
.L1413:
	movabsq	$-9223372036854775803, %rax
	cmpq	%rax, %rdi
	setne	%al
	shrq	$63, %rdi
	andl	%edi, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1437:
	testb	$-1, %dh
	jne	.L1409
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
.L1435:
	ret
	.p2align 4,,10
	.p2align 3
.L1426:
	movl	$4, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1436:
	testb	$3, %cl
	jne	.L1415
	imull	$-1030792151, %ecx, %ecx
	movl	%ecx, %edx
	rorl	$2, %edx
	cmpl	$42949672, %edx
	jbe	.L1416
	addl	$1, %eax
	jmp	.L1415
.L1416:
	rorl	$4, %ecx
	cmpl	$10737419, %ecx
	adcl	$0, %eax
	jmp	.L1415
	.size	hrv_validate, .-hrv_validate
	.p2align 4
	.globl	hrv_valtype
	.type	hrv_valtype, @function
hrv_valtype:
	endbr64
	movzbl	%dil, %edx
	movl	$63, %eax
	cmpb	$17, %dil
	ja	.L1438
	movzbl	CSWTCH.696(%rdx), %eax
.L1438:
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
	jne	.L1441
	movzbl	%r9b, %edx
	cmpb	$12, %r9b
	je	.L1451
	testl	%edx, %edx
	je	.L1444
	cmpl	$9, %edx
	je	.L1444
	movl	$1, %eax
.L1441:
	ret
	.p2align 4,,10
	.p2align 3
.L1451:
	testl	$65280, %r9d
	jne	.L1452
.L1444:
	movq	%r10, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.L1452:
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
	jne	.L1453
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1453
	movzbl	%r9b, %r13d
	movzbl	%r11b, %r12d
	cmpb	$11, %r9b
	jne	.L1455
	cmpl	$11, %r12d
	jne	.L1455
.L1466:
	xorl	%edx, %edx
	cmpq	%rbp, %r10
	sete	%dl
	movl	%edx, (%rbx)
.L1453:
	addq	$40, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L1455:
	cmpl	$1, %r13d
	je	.L1469
	cmpl	$1, %r12d
	je	.L1469
	cmpl	$3, %r13d
	jne	.L1458
	cmpl	$3, %r12d
	jne	.L1458
	testq	%r10, %r10
	sete	%dl
	testq	%rbp, %rbp
	setne	%cl
	xorl	%ecx, %edx
	movzbl	%dl, %edx
	movl	%edx, (%rbx)
	jmp	.L1453
	.p2align 4,,10
	.p2align 3
.L1469:
	xorl	%edx, %edx
	cmpl	%r13d, %r12d
	sete	%dl
	movl	%edx, (%rbx)
	jmp	.L1453
	.p2align 4,,10
	.p2align 3
.L1458:
	movq	%r9, %rdi
	movq	%r10, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1462
	cmpl	$12, %r13d
	je	.L1492
	testl	%r13d, %r13d
	je	.L1461
	cmpl	$9, %r13d
	jne	.L1462
.L1461:
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1462
	cmpl	$12, %r12d
	je	.L1493
	testl	%r12d, %r12d
	je	.L1466
	cmpl	$9, %r12d
	je	.L1466
	.p2align 4,,10
	.p2align 3
.L1462:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r10, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	je	.L1494
.L1468:
	movl	$1, %eax
	jmp	.L1453
	.p2align 4,,10
	.p2align 3
.L1492:
	testl	$65280, %r9d
	je	.L1461
	jmp	.L1462
	.p2align 4,,10
	.p2align 3
.L1494:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L1468
	xorl	%edx, %edx
	movsd	16(%rsp), %xmm0
	ucomisd	24(%rsp), %xmm0
	setnp	%dl
	cmovne	%eax, %edx
	movl	%edx, (%rbx)
	jmp	.L1453
	.p2align 4,,10
	.p2align 3
.L1493:
	testl	$65280, %r11d
	je	.L1466
	jmp	.L1462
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
	jne	.L1495
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	je	.L1516
.L1495:
	addq	$40, %rsp
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L1516:
	movq	%r9, %rdi
	movq	%r12, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1497
	movzbl	%r9b, %eax
	cmpb	$12, %r9b
	je	.L1517
	testl	%eax, %eax
	je	.L1499
	cmpl	$9, %eax
	je	.L1499
	.p2align 4,,10
	.p2align 3
.L1497:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r12, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	je	.L1518
.L1505:
	addq	$40, %rsp
	movl	$1, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L1518:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L1505
	movsd	16(%rsp), %xmm1
	movsd	24(%rsp), %xmm0
	movq	$-1, %rdx
	comisd	%xmm1, %xmm0
	ja	.L1506
	xorl	%edx, %edx
	comisd	%xmm0, %xmm1
	seta	%dl
.L1506:
	movq	%rdx, (%r11)
	jmp	.L1495
	.p2align 4,,10
	.p2align 3
.L1517:
	testl	$65280, %r9d
	jne	.L1497
.L1499:
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1497
	movzbl	%r10b, %edx
	cmpb	$12, %r10b
	je	.L1519
	testl	%edx, %edx
	je	.L1502
	cmpl	$9, %edx
	jne	.L1497
.L1502:
	xorl	%edx, %edx
	cmpq	%rbp, %r12
	movq	$-1, %rcx
	setg	%dl
	cmovl	%rcx, %rdx
	movq	%rdx, (%r11)
	jmp	.L1495
	.p2align 4,,10
	.p2align 3
.L1519:
	testl	$65280, %r10d
	je	.L1502
	jmp	.L1497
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
	jne	.L1520
	movzbl	%r9b, %ecx
	cmpb	$17, %r9b
	ja	.L1524
	movl	$1, %edx
	salq	%cl, %rdx
	testl	$137737, %edx
	jne	.L1522
	cmpl	$1, %ecx
	je	.L1525
.L1524:
	movl	$1, %eax
.L1520:
	ret
	.p2align 4,,10
	.p2align 3
.L1522:
	xorl	%edx, %edx
	testq	%r10, %r10
	sete	%dl
	movl	%edx, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.L1525:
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
	jne	.L1526
	movq	%r11, %rcx
	movzbl	%r10b, %eax
	cmpb	$11, %r10b
	je	.L1573
	cmpl	$12, %eax
	jne	.L1552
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
.L1534:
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
	ja	.L1534
	cmpl	%r12d, %r10d
	jb	.L1574
	movl	$1, %esi
.L1535:
	leal	1(%rsi,%r10), %eax
.L1536:
	movq	%r11, %rdx
	shrq	$63, %rdx
	addl	%edx, %eax
	movl	%r14d, %edx
	cmpq	%rbx, %rdx
	ja	.L1537
	movq	%rdx, 0(%rbp)
	cmpl	%r14d, %eax
	ja	.L1575
	subl	%eax, %r14d
	je	.L1545
	leal	-1(%r14), %edx
	movq	%r9, %rax
	leaq	1(%r9,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.L1544:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L1544
.L1545:
	testq	%r11, %r11
	jns	.L1543
	movl	%r14d, %eax
	addl	$1, %r14d
	movb	$45, (%r9,%rax)
.L1543:
	testl	%esi, %esi
	je	.L1546
	leal	-1(%rsi,%r10), %eax
	leal	(%r14,%rax), %edi
	jmp	.L1548
	.p2align 4,,10
	.p2align 3
.L1556:
	movl	%edx, %eax
.L1548:
	movl	%edi, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%r12d, %eax
	jnb	.L1547
	movl	%eax, %ecx
	movzbl	(%rsp,%rcx), %ecx
.L1547:
	movb	%cl, (%r9,%rdx)
	leal	-1(%rax), %edx
	cmpl	%r10d, %eax
	jne	.L1556
	addl	%esi, %r14d
.L1546:
	testl	%r10d, %r10d
	je	.L1526
	movl	%r14d, %eax
	leal	(%r14,%r10), %esi
	movb	$46, (%r9,%rax)
	leal	-1(%r10), %eax
	.p2align 4,,10
	.p2align 3
.L1550:
	movl	%esi, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%r12d, %eax
	jnb	.L1549
	movl	%eax, %ecx
	movzbl	(%rsp,%rcx), %ecx
.L1549:
	movb	%cl, (%r9,%rdx)
	subl	$1, %eax
	jnb	.L1550
.L1526:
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
.L1573:
	cmpq	$7, %rbx
	jbe	.L1537
	movq	$8, 0(%rbp)
	testq	%r11, %r11
	jne	.L1530
	movl	$36, %edx
	.p2align 4,,10
	.p2align 3
.L1532:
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
	jne	.L1532
	jmp	.L1526
	.p2align 4,,10
	.p2align 3
.L1552:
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
.L1574:
	movl	%r12d, %esi
	subl	%r10d, %esi
	testl	%r10d, %r10d
	jne	.L1535
	movl	%esi, %eax
	jmp	.L1536
	.p2align 4,,10
	.p2align 3
.L1537:
	movl	$3, %r8d
	jmp	.L1526
	.p2align 4,,10
	.p2align 3
.L1530:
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
	jmp	.L1526
	.p2align 4,,10
	.p2align 3
.L1575:
	testl	%r14d, %r14d
	je	.L1526
	leal	-1(%r14), %eax
	leaq	1(%r9,%rax), %rax
	.p2align 4,,10
	.p2align 3
.L1540:
	movb	$42, (%r9)
	addq	$1, %r9
	cmpq	%r9, %rax
	jne	.L1540
	jmp	.L1526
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
	jne	.L1576
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1576
	leal	-43(%rbx), %eax
	movq	%r9, %r14
	andl	$-3, %eax
	movl	%eax, %r15d
	je	.L1616
	cmpl	$42, %ebx
	je	.L1616
	cmpl	$47, %ebx
	je	.L1591
	cmpl	$37, %ebx
	je	.L1618
	movl	$1, %r10d
	cmpl	$94, %ebx
	je	.L1618
.L1576:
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
.L1616:
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1591
	movzbl	%r11b, %eax
	cmpb	$12, %r11b
	je	.L1639
	testl	%eax, %eax
	je	.L1582
	cmpl	$9, %eax
	je	.L1582
	.p2align 4,,10
	.p2align 3
.L1591:
	leaq	16(%rsp), %rcx
	leaq	32(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1576
	leaq	24(%rsp), %rcx
	leaq	40(%rsp), %rdx
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1576
	movsd	40(%rsp), %xmm1
	cmpl	$43, %ebx
	je	.L1640
	testl	%r15d, %r15d
	je	.L1641
	cmpl	$42, %ebx
	je	.L1642
	ucomisd	.LC9(%rip), %xmm1
	jp	.L1617
	je	.L1611
.L1617:
	movsd	32(%rsp), %xmm0
	movl	$517, %eax
	divsd	%xmm1, %xmm0
.L1594:
	movq	%rax, (%r14)
	movsd	%xmm0, 8(%r14)
	jmp	.L1576
	.p2align 4,,10
	.p2align 3
.L1639:
	testl	$65280, %r11d
	jne	.L1591
.L1582:
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1591
	movzbl	%r12b, %eax
	cmpb	$12, %r12b
	je	.L1643
	testl	%eax, %eax
	je	.L1585
	cmpl	$9, %eax
	jne	.L1591
.L1585:
	movq	$0, (%r14)
	cmpl	$43, %ebx
	je	.L1644
	testl	%r15d, %r15d
	je	.L1645
	imulq	%rbp, %r13
	movq	%r13, 8(%r14)
	jmp	.L1576
	.p2align 4,,10
	.p2align 3
.L1618:
	movq	%rsp, %rcx
	leaq	8(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1576
	leaq	4(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1576
	movsd	16(%rsp), %xmm0
	cmpl	$37, %ebx
	jne	.L1600
	ucomisd	.LC9(%rip), %xmm0
	jp	.L1601
	jne	.L1601
	movq	$0, (%r14)
	movq	$0, 8(%r14)
	jmp	.L1576
	.p2align 4,,10
	.p2align 3
.L1643:
	testl	$65280, %r12d
	je	.L1585
	jmp	.L1591
	.p2align 4,,10
	.p2align 3
.L1642:
	movl	$255, %edx
	movl	24(%rsp), %eax
	addl	16(%rsp), %eax
	cmpl	%edx, %eax
	movsd	32(%rsp), %xmm0
	cmova	%rdx, %rax
	mulsd	%xmm1, %xmm0
	salq	$8, %rax
	orq	$5, %rax
	jmp	.L1594
	.p2align 4,,10
	.p2align 3
.L1611:
	movl	$5, %r10d
	jmp	.L1576
	.p2align 4,,10
	.p2align 3
.L1640:
	addsd	32(%rsp), %xmm1
	movapd	%xmm1, %xmm0
.L1637:
	movl	24(%rsp), %eax
	movl	16(%rsp), %edx
	cmpl	%edx, %eax
	cmovb	%rdx, %rax
	salq	$8, %rax
	orq	$5, %rax
	jmp	.L1594
	.p2align 4,,10
	.p2align 3
.L1641:
	movsd	32(%rsp), %xmm0
	subsd	%xmm1, %xmm0
	jmp	.L1637
	.p2align 4,,10
	.p2align 3
.L1644:
	addq	%rbp, %r13
	movq	%r13, 8(%r14)
	jmp	.L1576
.L1600:
	movsd	8(%rsp), %xmm1
	movq	%xmm0, %rcx
	movabsq	$9223372036854775807, %rax
	movq	%xmm1, %rsi
	movq	%xmm1, %rdx
	andq	%rax, %rsi
	andq	%rcx, %rax
	testq	%rdx, %rdx
	js	.L1646
	testq	%rsi, %rsi
	jne	.L1610
.L1605:
	movabsq	$4607182418800017408, %rdx
	testq	%rax, %rax
	je	.L1603
	testq	%rcx, %rcx
	movl	$0, %edx
	movabsq	$9218868437227405312, %rax
	cmovs	%rax, %rdx
	.p2align 4,,10
	.p2align 3
.L1603:
	movq	$517, (%r14)
	movq	%rdx, 8(%r14)
	jmp	.L1576
.L1645:
	subq	%r13, %rbp
	xorl	%r10d, %r10d
	movq	%rbp, 8(%r14)
	jmp	.L1576
.L1601:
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
	jmp	.L1603
.L1646:
	testq	%rsi, %rsi
	je	.L1605
	movabsq	$4841369599423283199, %rdx
	movq	%rax, %xmm2
	cmpq	%rdx, %rax
	ja	.L1606
	cvttsd2siq	%xmm2, %rdx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rdx, %xmm1
	ucomisd	%xmm2, %xmm1
	jp	.L1613
	je	.L1606
.L1613:
	movl	$4095, %edx
	salq	$51, %rdx
	jmp	.L1603
.L1610:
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
	jmp	.L1603
.L1606:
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
	ja	.L1638
	cvttsd2siq	%xmm2, %rax
	testb	$1, %al
	je	.L1638
	pxor	%xmm0, %xmm0
	subsd	%xmm1, %xmm0
	movq	%xmm0, %rdx
	jmp	.L1603
.L1638:
	movq	%xmm1, %rdx
	jmp	.L1603
	.size	hrv_arith, .-hrv_arith
	.section	.rodata.str1.1
.LC67:
	.string	"DBF unknown value error"
	.text
	.p2align 4
	.globl	hrv_error_name
	.type	hrv_error_name, @function
hrv_error_name:
	endbr64
	movl	$.LC67, %eax
	cmpl	$5, %edi
	ja	.L1647
	movl	%edi, %edi
	movq	CSWTCH.723(,%rdi,8), %rax
.L1647:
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
	ja	.L1653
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
	je	.L1653
	movabsq	$4503599627370495, %rcx
	andq	%rcx, %rax
	testq	%rdx, %rdx
	je	.L1748
	btsq	$52, %rax
	subl	$1075, %edx
	movl	$2, %edi
	movl	%eax, %ecx
	movslq	%edx, %r9
	shrq	$32, %rax
.L1657:
	movl	%ecx, 224(%rsp)
	leaq	224(%rsp), %r14
	movl	%eax, 228(%rsp)
	movl	%edi, 512(%rsp)
	testl	%ebx, %ebx
	je	.L1664
	xorl	%r10d, %r10d
	xorl	%r8d, %r8d
	leaq	224(%rsp), %r14
	.p2align 4,,10
	.p2align 3
.L1663:
	leal	-1(%rdi), %eax
	movq	%r14, %rdx
	leaq	228(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1665:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rdx, %rsi
	jne	.L1665
	testq	%rax, %rax
	je	.L1666
	movl	%edi, %edx
	movl	$1, %r10d
	addl	$1, %edi
	movl	%eax, 224(%rsp,%rdx,4)
.L1666:
	addl	$1, %r8d
	cmpl	%r8d, %ebx
	jne	.L1663
	testb	%r10b, %r10b
	je	.L1664
	movl	%edi, 512(%rsp)
.L1664:
	movl	%ebx, %esi
	addq	%r9, %rsi
	js	.L1669
	movq	%r14, %rdi
	call	bn_shl
	movl	512(%rsp), %r10d
.L1670:
	xorl	%r12d, %r12d
	jmp	.L1676
	.p2align 4,,10
	.p2align 3
.L1677:
	cmpq	$48, %r12
	je	.L1749
	movq	%r14, %rdi
	call	bn_divmod_1e9
	movl	512(%rsp), %r10d
	movl	%eax, 32(%rsp,%r12,4)
	addq	$1, %r12
.L1676:
	movl	%r12d, %r13d
	cmpl	$1, %r10d
	jne	.L1677
	movl	224(%rsp), %eax
	testl	%eax, %eax
	jne	.L1677
	testl	%r12d, %r12d
	jne	.L1750
	movl	$0, 32(%rsp)
	movl	$48, %edx
	movb	$48, 22(%rsp)
.L1682:
	leal	-1(%r10), %eax
	leaq	528(%rsp), %r14
	movq	%rax, %r11
	leaq	529(%rsp,%rax), %rcx
	leal	-1(%r10,%r14), %esi
	movq	%r14, %rax
	jmp	.L1685
	.p2align 4,,10
	.p2align 3
.L1751:
	movl	%esi, %edx
	subl	%eax, %edx
	movzbl	22(%rsp,%rdx), %edx
.L1685:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L1751
	testl	%r13d, %r13d
	je	.L1686
	leaq	32(%rsp), %r15
	leal	-1(%r13), %eax
	movl	$3435973837, %r9d
	leaq	(%r15,%rax,4), %r12
	.p2align 4,,10
	.p2align 3
.L1688:
	movl	%r11d, %edi
	movl	(%r12), %edx
	addl	$9, %r11d
	movl	%r11d, %ecx
	.p2align 4,,10
	.p2align 3
.L1687:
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
	jne	.L1687
	leaq	-4(%r12), %rax
	cmpq	%r12, %r15
	je	.L1752
	movq	%rax, %r12
	jmp	.L1688
	.p2align 4,,10
	.p2align 3
.L1653:
	xorl	%eax, %eax
.L1650:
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
.L1748:
	testq	%rax, %rax
	jne	.L1753
	cmpq	$0, 8(%rsp)
	jne	.L1754
	xorl	%edx, %edx
.L1658:
	testl	%ebx, %ebx
	je	.L1659
	leal	2(%rdx,%rbx), %esi
	cmpl	4(%rsp), %esi
	ja	.L1653
	movl	%edx, %eax
	movb	$48, 0(%rbp,%rax)
	leal	2(%rdx), %eax
	addl	$1, %edx
	movb	$46, 0(%rbp,%rdx)
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.L1661:
	movl	%edx, %ecx
	addl	$1, %edx
	movb	$48, 0(%rbp,%rcx)
	cmpl	%edx, %esi
	jne	.L1661
	addl	%ebx, %eax
	jmp	.L1650
.L1754:
	movl	4(%rsp), %edx
	testl	%edx, %edx
	je	.L1653
	movb	$45, 0(%rbp)
	movl	$1, %edx
	jmp	.L1658
.L1669:
	negl	%esi
	movq	%r14, %rdi
	call	bn_shr_round
	movl	512(%rsp), %r10d
	cmpl	$3, %eax
	je	.L1755
	cmpl	$2, %eax
	jne	.L1670
	movl	224(%rsp), %ecx
	movl	%ecx, %edx
	andl	$1, %edx
	je	.L1670
	testl	%r10d, %r10d
	je	.L1703
.L1673:
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.L1675
	.p2align 4,,10
	.p2align 3
.L1756:
	movl	(%r14,%rdx,4), %ecx
.L1675:
	addq	%rcx, %rax
	movl	%eax, (%r14,%rdx,4)
	addq	$1, %rdx
	shrq	$32, %rax
	cmpl	%edx, %r10d
	ja	.L1756
	testq	%rax, %rax
	je	.L1670
	movl	%r10d, %eax
	addl	$1, %r10d
.L1672:
	movl	%r10d, 512(%rsp)
	movl	$1, 224(%rsp,%rax,4)
	jmp	.L1670
	.p2align 4,,10
	.p2align 3
.L1752:
	leal	0(%r13,%r13,8), %eax
	addl	%eax, %r10d
.L1686:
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
	ja	.L1653
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	.L1691
	movb	$45, 0(%rbp)
	movl	$1, %edx
.L1691:
	cmpl	%r10d, %ebx
	jnb	.L1692
	testl	%eax, %eax
	je	.L1708
	addl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.L1694:
	movzbl	(%r14), %esi
	movl	%edx, %ecx
	addl	$1, %edx
	addq	$1, %r14
	movb	%sil, 0(%rbp,%rcx)
	cmpl	%eax, %edx
	jne	.L1694
.L1693:
	testl	%ebx, %ebx
	je	.L1650
.L1695:
	cmpl	%r10d, %ebx
	movl	%r10d, %edi
	leal	1(%rax), %edx
	movl	%eax, %ecx
	cmovbe	%ebx, %edi
	movb	$46, 0(%rbp,%rcx)
	subl	%edi, %ebx
	je	.L1696
	leal	1(%rbx,%rax), %esi
	movl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.L1697:
	movl	%eax, %ecx
	addl	$1, %eax
	movb	$48, 0(%rbp,%rcx)
	cmpl	%esi, %eax
	jne	.L1697
	addl	%ebx, %edx
.L1696:
	subl	%edi, %r10d
	leal	(%rdi,%rdx), %eax
	subl	%edx, %r10d
	.p2align 4,,10
	.p2align 3
.L1698:
	leal	(%r10,%rdx), %esi
	movl	%edx, %ecx
	addl	$1, %edx
	movzbl	528(%rsp,%rsi), %esi
	movb	%sil, 0(%rbp,%rcx)
	cmpl	%eax, %edx
	jne	.L1698
	jmp	.L1650
.L1749:
	movl	220(%rsp), %ecx
	movl	$47, %r13d
.L1680:
	movl	$1, %esi
	movl	$3435973837, %r8d
	.p2align 4,,10
	.p2align 3
.L1683:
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
	ja	.L1683
	jmp	.L1682
.L1753:
	movl	%eax, %ecx
	shrq	$32, %rax
	movl	$0, %edx
	movq	$-1074, %r9
	cmpq	$1, %rax
	sbbl	%edi, %edi
	addl	$2, %edi
	testq	%rax, %rax
	cmove	%edx, %eax
	jmp	.L1657
.L1659:
	leal	1(%rdx), %eax
	cmpl	4(%rsp), %eax
	ja	.L1653
	movb	$48, 0(%rbp,%rdx)
	jmp	.L1650
.L1692:
	movb	$48, 0(%rbp,%rdx)
	leal	1(%rdx), %eax
	jmp	.L1695
.L1755:
	testl	%r10d, %r10d
	je	.L1702
	movl	224(%rsp), %ecx
	jmp	.L1673
.L1708:
	movl	%edx, %eax
	jmp	.L1693
.L1703:
	xorl	%eax, %eax
	movl	%edx, %r10d
	jmp	.L1672
.L1702:
	xorl	%eax, %eax
	movl	$1, %r10d
	jmp	.L1672
.L1750:
	leal	-1(%r12), %eax
	movl	32(%rsp,%rax,4), %ecx
	movq	%rax, %r13
	jmp	.L1680
	.size	hrdbf_fmt_fixed, .-hrdbf_fmt_fixed
	.p2align 4
	.globl	hrdbf_fmt_harbour
	.type	hrdbf_fmt_harbour, @function
hrdbf_fmt_harbour:
	endbr64
	cmpl	$32, %edx
	ja	.L1758
	jmp	hrdbf_fmt_harbour.part.0
	.p2align 4,,10
	.p2align 3
.L1758:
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
	jne	.L1759
	movzwl	14(%rsi), %eax
	addq	%rax, %rdi
	movzbl	12(%rsi), %eax
	cmpq	%rcx, %rax
	cmovbe	%rax, %rcx
	testq	%rcx, %rcx
	je	.L1761
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1762:
	movzbl	(%rdx,%rax), %r8d
	movb	%r8b, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L1762
	movzbl	12(%rsi), %eax
.L1761:
	cmpq	%rcx, %rax
	jbe	.L1764
	.p2align 4,,10
	.p2align 3
.L1763:
	movb	$32, (%rdi,%rcx)
	movzbl	12(%rsi), %eax
	addq	$1, %rcx
	cmpq	%rcx, %rax
	ja	.L1763
.L1764:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1759:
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
	jne	.L1772
	movzbl	13(%r9), %r14d
	movl	$4, %eax
	cmpb	$17, %r14b
	ja	.L1772
	movzbl	12(%r9), %r12d
	cmpl	$17, %ecx
	ja	.L1799
	cmpb	%r12b, %r14b
	jnb	.L1799
	movq	%rdi, %r11
	movq	%rdx, %rsi
	xorl	%r8d, %r8d
	testq	%rdx, %rdx
	jns	.L1774
	negq	%rsi
	movl	$1, %r8d
.L1774:
	movzbl	%r14b, %r13d
	cmpl	%ecx, %r13d
	jb	.L1827
	jbe	.L1778
	movl	%r13d, %edi
	subl	%ecx, %edi
	je	.L1778
	movabsq	$1844674407370955161, %rdx
	cmpq	%rdx, %rsi
	ja	.L1779
	xorl	%eax, %eax
	jmp	.L1780
	.p2align 4,,10
	.p2align 3
.L1782:
	cmpq	%rdx, %rsi
	ja	.L1779
.L1780:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%eax, %edi
	jne	.L1782
	jmp	.L1778
	.p2align 4,,10
	.p2align 3
.L1799:
	movl	$4, %eax
.L1772:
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
.L1827:
	subl	%r13d, %ecx
	je	.L1776
	movl	$1, %edi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1777:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%eax, %ecx
	jne	.L1777
	movq	%rsi, %rax
	xorl	%edx, %edx
	divq	%rdi
	shrq	%rdi
	movq	%rax, %rsi
	cmpq	%rdx, %rdi
	ja	.L1778
.L1776:
	addq	$1, %rsi
.L1778:
	movabsq	$-3689348814741910323, %rbx
	movq	%rsp, %rdi
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L1783:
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
	ja	.L1783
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
	jb	.L1828
	testl	%r8d, %r8d
	je	.L1789
	movb	$45, 48(%rsp)
.L1789:
	cmpl	%ecx, %r13d
	jnb	.L1790
	testl	%ebx, %ebx
	je	.L1803
	movl	%edx, %r9d
	addl	%r8d, %r10d
	jmp	.L1792
	.p2align 4,,10
	.p2align 3
.L1829:
	movl	%r10d, %eax
	movl	%esi, %r8d
	subl	%esi, %eax
	movzbl	(%rsp,%rax), %eax
.L1792:
	leal	1(%r8), %esi
	movl	%r8d, %r8d
	movb	%al, 48(%rsp,%r8)
	cmpl	%esi, %edx
	jne	.L1829
.L1791:
	testb	%r14b, %r14b
	je	.L1793
	cmpl	%ecx, %r13d
	movl	%r9d, %edx
	leal	1(%r9), %eax
	cmovbe	%r13d, %ecx
	movb	$46, 48(%rsp,%rdx)
	subl	%ecx, %r13d
	je	.L1794
	leal	1(%r9,%r13), %edi
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.L1795:
	movl	%edx, %esi
	addl	$1, %edx
	movb	$48, 48(%rsp,%rsi)
	cmpl	%edx, %edi
	jne	.L1795
	addl	%r13d, %eax
.L1794:
	leal	(%rcx,%rax), %r9d
	leal	-1(%rcx,%rax), %esi
	.p2align 4,,10
	.p2align 3
.L1796:
	movl	%esi, %ecx
	movl	%eax, %edx
	subl	%eax, %ecx
	addl	$1, %eax
	movzbl	(%rsp,%rcx), %ecx
	movb	%cl, 48(%rsp,%rdx)
	cmpl	%eax, %r9d
	jne	.L1796
.L1793:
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
.L1828:
	xorl	%eax, %eax
	leaq	(%r11,%r15), %rdx
	.p2align 4,,10
	.p2align 3
.L1787:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %edi
	ja	.L1787
	xorl	%eax, %eax
.L1830:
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
.L1790:
	leal	1(%r8), %r9d
	movl	%r8d, %r8d
	movb	$48, 48(%rsp,%r8)
	jmp	.L1791
	.p2align 4,,10
	.p2align 3
.L1779:
	movzwl	14(%r9), %edx
	xorl	%eax, %eax
	addq	%r11, %rdx
	.p2align 4,,10
	.p2align 3
.L1781:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %r12d
	ja	.L1781
	xorl	%eax, %eax
	jmp	.L1830
.L1803:
	movl	%r8d, %r9d
	jmp	.L1791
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
	jne	.L1839
	pushq	%rbp
	movl	$4, %eax
	pushq	%rbx
	movq	%rsi, %rbx
	subq	$408, %rsp
	movzbl	13(%rsi), %edx
	cmpb	$17, %dl
	ja	.L1831
	cmpb	12(%rsi), %dl
	jnb	.L1831
	movq	%rdi, %rbp
	movl	$400, %esi
	movq	%rsp, %rdi
	call	hrdbf_fmt_harbour.part.0
	movl	%eax, %r9d
	movl	$5, %eax
	testl	%r9d, %r9d
	je	.L1831
	movzwl	14(%rbx), %ecx
	movzbl	12(%rbx), %edx
	movq	%rsp, %r8
	movq	%rbp, %rdi
	movzbl	11(%rbx), %esi
	call	put_number.isra.0
.L1831:
	addq	$408, %rsp
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1839:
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
	jne	.L1842
	movzwl	14(%rsi), %eax
	addq	%rdi, %rax
	testl	%edx, %edx
	je	.L1857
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
	ja	.L1842
	cmpl	$9999, %ecx
	jbe	.L1842
	testl	%edi, %edi
	je	.L1842
	leal	-2(%rdx), %ecx
	movl	$31, %r10d
	cmpl	$9, %ecx
	jbe	.L1858
.L1846:
	movl	$3518437209, %esi
	imulq	%r9, %rsi
	shrq	$45, %rsi
	cmpl	$2, %edx
	je	.L1859
.L1847:
	movl	$5, %r8d
	cmpl	%edi, %r10d
	jb	.L1842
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
.L1842:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1857:
	leaq	8(%rax), %rdx
	.p2align 4,,10
	.p2align 3
.L1845:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L1845
	xorl	%r8d, %r8d
	jmp	.L1842
	.p2align 4,,10
	.p2align 3
.L1858:
	movl	CSWTCH.732(,%rcx,4), %r10d
	jmp	.L1846
	.p2align 4,,10
	.p2align 3
.L1859:
	testb	$3, %sil
	jne	.L1847
	imull	$-1030792151, %esi, %ecx
	movl	%ecx, %r8d
	rorl	$2, %r8d
	cmpl	$42949672, %r8d
	ja	.L1848
	rorl	$4, %ecx
	cmpl	$10737418, %ecx
	ja	.L1847
.L1848:
	addl	$1, %r10d
	jmp	.L1847
	.size	hrdbf_write_date, .-hrdbf_write_date
	.p2align 4
	.globl	hrdbf_write_logical
	.type	hrdbf_write_logical, @function
hrdbf_write_logical:
	endbr64
	cmpb	$76, 11(%rsi)
	movl	$3, %eax
	jne	.L1860
	cmpb	$1, %dl
	movzwl	14(%rsi), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rdi,%rdx)
	xorl	%eax, %eax
.L1860:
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
	je	.L1866
	cmpb	$78, %al
	je	.L1866
	subl	$64, %eax
	cmpb	$20, %al
	ja	.L1874
	movl	$1053269, %ecx
	btq	%rax, %rcx
	jc	.L1873
.L1874:
	movl	$3, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1866:
	subl	$64, %eax
	movl	$32, %ecx
	cmpb	$20, %al
	jbe	.L1873
.L1869:
	movzbl	12(%rsi), %esi
	testl	%esi, %esi
	je	.L1872
	leaq	(%rdi,%rdx), %rax
	subl	$1, %esi
	leaq	1(%rdi,%rdx), %rdx
	addq	%rsi, %rdx
	.p2align 4,,10
	.p2align 3
.L1871:
	movb	%cl, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L1871
.L1872:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1873:
	movzbl	%al, %eax
	movzbl	CSWTCH.735(,%rax,4), %ecx
	jmp	.L1869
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
	je	.L1888
	movl	$3, %r8d
	cmpb	$84, %al
	jne	.L1883
.L1888:
	movq	%rdi, %rax
	leaq	4(%rdi), %rsi
.L1886:
	movb	%cl, (%rax)
	addq	$1, %rax
	shrq	$8, %rcx
	cmpq	%rsi, %rax
	jne	.L1886
	movl	%edx, 4(%rdi)
	xorl	%r8d, %r8d
.L1883:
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
	jne	.L1893
	cmpb	$8, 12(%rsi)
	jne	.L1893
	movzwl	14(%rsi), %ecx
	xorl	%eax, %eax
	leaq	(%rdi,%rcx), %rsi
	.p2align 4,,10
	.p2align 3
.L1895:
	leal	0(,%rax,8), %ecx
	movq	%rdx, %rdi
	shrq	%cl, %rdi
	movb	%dil, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L1895
	xorl	%eax, %eax
.L1893:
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
	jne	.L1899
	cmpb	$8, 12(%r9)
	jne	.L1899
	movl	$4, %eax
	cmpl	$17, %ecx
	ja	.L1899
	movzbl	13(%r9), %edi
	cmpl	%edi, %ecx
	ja	.L1901
	subl	%ecx, %edi
	je	.L1902
	movabsq	$922337203685477580, %rcx
	movabsq	$1844674407370955160, %r10
	leaq	(%rdx,%rcx), %rdx
	cmpq	%r10, %rdx
	ja	.L1899
	xorl	%eax, %eax
	jmp	.L1903
	.p2align 4,,10
	.p2align 3
.L1908:
	leaq	(%rsi,%rcx), %rdx
	cmpq	%r10, %rdx
	ja	.L1917
.L1903:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%edi, %eax
	jne	.L1908
.L1902:
	movzwl	14(%r9), %edx
	leaq	(%r8,%rdx), %rax
	leaq	8(%r8,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.L1909:
	movb	%sil, (%rax)
	addq	$1, %rax
	shrq	$8, %rsi
	cmpq	%rdx, %rax
	jne	.L1909
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1917:
	movl	$4, %eax
.L1899:
	ret
	.p2align 4,,10
	.p2align 3
.L1901:
	subl	%edi, %ecx
	je	.L1915
	xorl	%eax, %eax
	movl	$1, %edi
	.p2align 4,,10
	.p2align 3
.L1905:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%ecx, %eax
	jne	.L1905
	movq	%rsi, %rax
	cqto
	idivq	%rdi
	movq	%rdx, %rcx
	negq	%rcx
	cmovs	%rdx, %rcx
	addq	%rcx, %rcx
	cmpq	%rcx, %rdi
	jg	.L1904
	sarq	$63, %rsi
	orq	$1, %rsi
	addq	%rsi, %rax
.L1904:
	movzwl	14(%r9), %ecx
	leaq	(%r8,%rcx), %rdx
	leaq	8(%r8,%rcx), %rcx
	.p2align 4,,10
	.p2align 3
.L1907:
	movb	%al, (%rdx)
	addq	$1, %rdx
	shrq	$8, %rax
	cmpq	%rdx, %rcx
	jne	.L1907
	xorl	%eax, %eax
	ret
.L1915:
	movq	%rdx, %rax
	jmp	.L1904
	.size	hrdbf_write_int64_scaled, .-hrdbf_write_int64_scaled
	.p2align 4
	.globl	hrdbf_write_int64_double
	.type	hrdbf_write_int64_double, @function
hrdbf_write_int64_double:
	endbr64
	cmpb	$73, 11(%rsi)
	movl	$3, %eax
	jne	.L1924
	cmpb	$8, 12(%rsi)
	jne	.L1924
	movzbl	13(%rsi), %edx
	testl	%edx, %edx
	je	.L1926
	movsd	.LC0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1927:
	mulsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%edx, %eax
	jne	.L1927
.L1926:
	comisd	.LC68(%rip), %xmm0
	movl	$4, %eax
	ja	.L1924
	movsd	.LC69(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.L1924
	cvttsd2siq	%xmm0, %rdx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rdx, %xmm1
	subsd	%xmm1, %xmm0
	comisd	.LC12(%rip), %xmm0
	jnb	.L1945
	movsd	.LC70(%rip), %xmm1
	comisd	%xmm0, %xmm1
	adcq	$-1, %rdx
.L1930:
	movzwl	14(%rsi), %ecx
	leaq	(%rdi,%rcx), %rax
	leaq	8(%rdi,%rcx), %rcx
	.p2align 4,,10
	.p2align 3
.L1932:
	movb	%dl, (%rax)
	addq	$1, %rax
	shrq	$8, %rdx
	cmpq	%rcx, %rax
	jne	.L1932
	xorl	%eax, %eax
.L1924:
	ret
	.p2align 4,,10
	.p2align 3
.L1945:
	addq	$1, %rdx
	jmp	.L1930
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
	jne	.L1946
	cmpb	$4, 12(%r8)
	jne	.L1946
	movzbl	13(%r8), %r10d
	cmpl	$17, %ecx
	ja	.L1964
	cmpb	$17, %r10b
	ja	.L1964
	movzbl	%r10b, %edx
	cmpl	%edx, %ecx
	ja	.L1948
	subl	%ecx, %edx
	je	.L1949
	movabsq	$922337203685477580, %rdi
	movabsq	$1844674407370955160, %r10
	leaq	(%rsi,%rdi), %rax
	cmpq	%r10, %rax
	ja	.L1964
	xorl	%eax, %eax
	jmp	.L1950
	.p2align 4,,10
	.p2align 3
.L1956:
	leaq	(%rsi,%rdi), %rcx
	cmpq	%r10, %rcx
	ja	.L1964
.L1950:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%edx, %eax
	jne	.L1956
.L1949:
	movl	$2147483648, %edx
	movzwl	14(%r8), %eax
	addq	%rsi, %rdx
	shrq	$32, %rdx
	leaq	(%r9,%rax), %rcx
	movl	$4, %eax
	jne	.L1946
	movl	%esi, (%rcx)
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1946:
	ret
	.p2align 4,,10
	.p2align 3
.L1964:
	movl	$4, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1948:
	subl	%edx, %ecx
	je	.L1951
	xorl	%eax, %eax
	movl	$1, %edi
	.p2align 4,,10
	.p2align 3
.L1952:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%ecx, %eax
	jne	.L1952
	movq	%rsi, %rax
	cqto
	idivq	%rdi
	movq	%rax, %r11
	testb	%r10b, %r10b
	je	.L1953
	movq	%rdx, %rcx
	negq	%rcx
	cmovs	%rdx, %rcx
	addq	%rcx, %rcx
	cmpq	%rdi, %rcx
	jl	.L1953
	sarq	$63, %rsi
	orq	$1, %rsi
	addq	%rsi, %r11
.L1953:
	movl	$2147483648, %edx
	movzwl	14(%r8), %eax
	addq	%r11, %rdx
	shrq	$32, %rdx
	leaq	(%r9,%rax), %rcx
	movl	$4, %eax
	jne	.L1946
	movl	%r11d, (%rcx)
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1951:
	movq	%rsi, %r11
	jmp	.L1953
	.size	hrdbf_write_int32_scaled, .-hrdbf_write_int32_scaled
	.p2align 4
	.globl	hrdbf_write_int32_double
	.type	hrdbf_write_int32_double, @function
hrdbf_write_int32_double:
	endbr64
	cmpb	$73, 11(%rsi)
	movl	$3, %eax
	jne	.L1976
	cmpb	$4, 12(%rsi)
	jne	.L1976
	movzbl	13(%rsi), %edx
	testl	%edx, %edx
	je	.L1978
	movsd	.LC0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1979:
	mulsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%edx, %eax
	jne	.L1979
	comisd	.LC71(%rip), %xmm0
	movl	$4, %eax
	ja	.L1976
	movsd	.LC72(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.L1976
	cvttsd2siq	%xmm0, %rcx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rcx, %xmm1
	subsd	%xmm1, %xmm0
	comisd	.LC12(%rip), %xmm0
	jnb	.L1997
	movsd	.LC70(%rip), %xmm1
	comisd	%xmm0, %xmm1
	adcq	$-1, %rcx
.L1981:
	movzwl	14(%rsi), %eax
	movl	$2147483648, %edx
	addq	%rcx, %rdx
	addq	%rax, %rdi
	shrq	$32, %rdx
	movl	$4, %eax
	jne	.L1976
	movl	%ecx, (%rdi)
	xorl	%eax, %eax
.L1976:
	ret
	.p2align 4,,10
	.p2align 3
.L1997:
	addq	$1, %rcx
	jmp	.L1981
	.p2align 4,,10
	.p2align 3
.L1978:
	comisd	.LC71(%rip), %xmm0
	movl	$4, %eax
	ja	.L1976
	movsd	.LC72(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.L1976
	cvttsd2siq	%xmm0, %rcx
	jmp	.L1981
	.size	hrdbf_write_int32_double, .-hrdbf_write_int32_double
	.p2align 4
	.globl	hrdbf_write_memo_ptr
	.type	hrdbf_write_memo_ptr, @function
hrdbf_write_memo_ptr:
	endbr64
	cmpb	$77, 11(%rsi)
	movl	$3, %eax
	jne	.L1998
	cmpb	$10, 12(%rsi)
	jne	.L1998
	movzwl	14(%rsi), %eax
	addq	%rax, %rdi
	movq	%rdi, %rax
	leaq	10(%rdi), %rcx
	.p2align 4,,10
	.p2align 3
.L2000:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L2000
	movl	$10, %ecx
	movl	$3435973837, %r10d
	testl	%edx, %edx
	je	.L2003
	.p2align 4,,10
	.p2align 3
.L2001:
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
	jbe	.L2003
	testl	%r9d, %r9d
	jne	.L2001
.L2003:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1998:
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
	je	.L2019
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
	js	.L2031
.L2019:
	xorl	%r9d, %r9d
.L2018:
	cmpb	$0, 33024(%r8)
	je	.L2020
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
.L2020:
	movq	32976(%r8), %rdi
	testq	%rdi, %rdi
	je	.L2021
	movq	32984(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2024
	movq	$0, 32976(%r8)
	movq	$0, 32984(%r8)
.L2021:
	movq	32960(%r8), %rdi
	testq	%rdi, %rdi
	je	.L2016
	movq	32968(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2024
	movq	$0, 32960(%r8)
	movq	$0, 32968(%r8)
.L2016:
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2031:
	movl	$7, %r9d
	jmp	.L2018
	.p2align 4,,10
	.p2align 3
.L2024:
	movl	$7, %r9d
	movl	%r9d, %eax
	ret
	.size	hrdbf_file_close, .-hrdbf_file_close
	.section	.rodata.str1.8
	.align 8
.LC73:
	.string	"OS open failed (missing file, permission or sharing conflict)"
	.section	.rodata.str1.1
.LC74:
	.string	"OS seek failed"
.LC75:
	.string	"file size "
.LC76:
	.string	" exceeds the 1 GiB limit"
	.section	.rodata.str1.8
	.align 8
.LC77:
	.string	"out of memory snapshotting the file"
	.section	.rodata.str1.1
.LC78:
	.string	"OS read failed"
	.section	.rodata.str1.8
	.align 8
.LC79:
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
.L2033:
	movq	%r8, %rax
	movq	%r13, %rsi
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r12
	cmpq	$-4, %rax
	je	.L2033
	testq	%rax, %rax
	js	.L2072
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
	movl	$.LC74, %esi
	movq	%rax, %r15
	movq	%rax, %rdx
	testq	%rax, %rax
	js	.L2070
	cmpq	$32, %rax
	jle	.L2073
	cmpq	$1073741824, %rax
	jg	.L2074
	movq	%r8, %rax
	movq	%rbx, %rsi
	movq	%rbx, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2075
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
	jb	.L2042
	movq	$0, 32960(%rbp)
.L2043:
	movq	$0, 32968(%rbp)
	movq	%rbp, %rdi
	movl	$.LC77, %esi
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
	js	.L2071
	.p2align 4,,10
	.p2align 3
.L2037:
	movq	%rbp, %rdi
	call	hrdbf_file_close
	testl	%eax, %eax
	cmovne	%eax, %r10d
.L2032:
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
.L2079:
	movq	%rax, %rdx
	movl	$.LC78, %esi
.L2070:
	movq	%rbp, %rdi
	call	ferr
.L2069:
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
	jmp	.L2037
	.p2align 4,,10
	.p2align 3
.L2042:
	movq	%rax, 32960(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.L2043
	movq	32968(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%ebx, %ebx
	testq	%rdx, %rdx
	jne	.L2044
	.p2align 4,,10
	.p2align 3
.L2045:
	leaq	15(%rsp), %rsi
	xorl	%r8d, %r8d
	movl	$1, %edx
	.p2align 4,,10
	.p2align 3
.L2048:
	movq	%r8, %rax
	movq	%r12, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L2048
	testq	%rax, %rax
	jne	.L2076
	movq	32960(%rbp), %rsi
	cmpb	$-125, (%rsi)
	je	.L2077
.L2050:
	movq	32976(%rbp), %rcx
	movq	32968(%rbp), %rdx
	movq	%rbp, %rdi
	movq	32984(%rbp), %r8
	call	hrdbf_open_memo
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L2051
	movl	32992(%rbp), %eax
	testl	%eax, %eax
	jne	.L2078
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
	jns	.L2032
	.p2align 4,,10
	.p2align 3
.L2071:
	movl	$7, %r10d
	jmp	.L2037
	.p2align 4,,10
	.p2align 3
.L2080:
	movq	32960(%rbp), %rsi
.L2044:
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
	je	.L2046
	testq	%rax, %rax
	jle	.L2079
	addq	%rax, %r8
.L2046:
	movq	32968(%rbp), %rdx
	cmpq	%r8, %rdx
	ja	.L2080
	jmp	.L2045
	.p2align 4,,10
	.p2align 3
.L2074:
	movq	%rbp, %rdi
	movl	$.LC75, %esi
	call	fset
	movq	%r15, %rsi
	movq	%rbp, %rdi
	call	fdec
	movq	%rbp, %rdi
	movl	$.LC76, %esi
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
	jns	.L2037
	jmp	.L2071
	.p2align 4,,10
	.p2align 3
.L2073:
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
	jns	.L2037
	jmp	.L2071
.L2072:
	movq	%rax, %rdx
	movl	$.LC73, %esi
	movq	%rbp, %rdi
	call	ferr
	movl	$7, %r10d
	jmp	.L2032
.L2077:
	movl	%r14d, %edx
	movq	%r13, %rsi
	movq	%rbp, %rdi
	call	load_memo
	movl	%eax, %r10d
	testl	%eax, %eax
	je	.L2081
.L2051:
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
	jns	.L2037
	jmp	.L2071
.L2075:
	movl	$.LC74, %esi
	movq	%rbp, %rdi
	call	fset
	jmp	.L2069
.L2076:
	movq	%rbp, %rdi
	movl	$.LC79, %esi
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
	jmp	.L2071
.L2081:
	movq	32960(%rbp), %rsi
	jmp	.L2050
.L2078:
	movq	%r12, 33000(%rbp)
	movb	$1, 33008(%rbp)
	jmp	.L2032
	.size	hrdbf_file_open.part.0, .-hrdbf_file_open.part.0
	.p2align 4
	.type	hrdbf_app_exit, @function
hrdbf_app_exit:
	pushq	%rbx
	movl	$hrdbf_wa_tab, %r10d
	movl	$11, %ebx
	.p2align 4,,10
	.p2align 3
.L2089:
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
	je	.L2084
	movq	33240(%r10), %rsi
	movq	%rbx, %rax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2084
	movq	$0, 33224(%r10)
	movq	$0, 33240(%r10)
.L2084:
	movq	33232(%r10), %rdi
	testq	%rdi, %rdi
	je	.L2087
	movq	33248(%r10), %rsi
	movq	%rbx, %rax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2087
	movq	$0, 33232(%r10)
	movq	$0, 33248(%r10)
.L2087:
	movq	%r10, %rdi
	addq	$41568, %r10
	call	hrdbf_file_close
	cmpq	$hrdbf_wa_tab+332544, %r10
	jne	.L2089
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
	je	.L2093
	.p2align 4,,10
	.p2align 3
.L2094:
	addq	$1, %rdx
	cmpb	$0, (%rsi,%rdx)
	jne	.L2094
.L2093:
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
.LC80:
	.string	"hbc: DBF no workarea is open\n"
	.section	.rodata.str1.8
	.align 8
.LC81:
	.string	"hbc: DBF field decoding failed\n"
	.align 8
.LC82:
	.string	"hbc: DBF field string allocation failed\n"
	.align 8
.LC83:
	.string	"hbc: DBF memo string allocation failed\n"
	.text
	.p2align 4
	.type	hrdbf_app_get_ord, @function
hrdbf_app_get_ord:
	pushq	%rbx
	subq	$336, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L2121
	testq	%rdi, %rdi
	jle	.L2099
	leaq	hrdbf_wa_tab(%rax), %r8
	movzwl	36(%r8), %eax
	cmpq	%rdi, %rax
	jge	.L2100
.L2099:
	movl	$1, %eax
	xorl	%edx, %edx
.L2101:
	addq	$336, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L2100:
	movq	%rsi, %rbx
	movq	%rsp, %rdx
	movl	%edi, %esi
	movq	%r8, %rdi
	call	hrdbf_get
	testl	%eax, %eax
	jne	.L2122
	movzbl	(%rsp), %ecx
	cmpb	$67, %cl
	je	.L2123
	cmpb	$77, %cl
	je	.L2124
	cmpb	$66, %cl
	je	.L2125
	subl	$64, %ecx
	cmpb	$20, %cl
	ja	.L2114
	movl	$1, %eax
	salq	%cl, %rax
	testl	$16964, %eax
	jne	.L2113
	testl	$1048577, %eax
	jne	.L2115
	cmpb	$4, %cl
	je	.L2126
.L2114:
	movzbl	56(%rsp), %edx
	movl	$3, %eax
	jmp	.L2101
	.p2align 4,,10
	.p2align 3
.L2124:
	movq	8(%rsp), %rdi
	leaq	80(%rsp), %rax
	movb	$0, 80(%rsp)
	movq	64(%rsp), %rsi
	testq	%rdi, %rdi
	cmove	%rax, %rdi
	call	*%rbx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.L2127
.L2111:
	addq	$336, %rsp
	movl	$4, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L2123:
	movq	8(%rsp), %rdi
	movzbl	1(%rsp), %esi
	testq	%rdi, %rdi
	je	.L2128
.L2104:
	call	*%rbx
	movq	%rax, %rdx
	testq	%rax, %rax
	jne	.L2111
	movl	$.LC82, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2125:
	cmpb	$0, 24(%rsp)
	jne	.L2129
.L2113:
	movzbl	2(%rsp), %eax
	movzbl	1(%rsp), %edx
	salq	$8, %rax
	salq	$16, %rdx
	orq	%rdx, %rax
	movq	16(%rsp), %rdx
	orq	$12, %rax
	jmp	.L2101
	.p2align 4,,10
	.p2align 3
.L2129:
	movzbl	2(%rsp), %eax
	movq	32(%rsp), %rdx
	salq	$8, %rax
	orq	$5, %rax
	jmp	.L2101
	.p2align 4,,10
	.p2align 3
.L2128:
	leaq	80(%rsp), %rax
	leaq	(%rax,%rsi), %rdx
	testq	%rsi, %rsi
	je	.L2107
	.p2align 4,,10
	.p2align 3
.L2106:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L2106
.L2107:
	leaq	80(%rsp), %rdi
	jmp	.L2104
.L2115:
	movq	48(%rsp), %rdx
	movl	$17, %eax
	jmp	.L2101
.L2126:
	movl	40(%rsp), %edx
	movl	$11, %eax
	jmp	.L2101
.L2121:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
.L2122:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
.L2127:
	movl	$.LC83, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_get_ord, .-hrdbf_app_get_ord
	.section	.rodata.str1.1
.LC84:
	.string	"\n"
	.text
	.p2align 4
	.type	hrdbf_app_field_missing, @function
hrdbf_app_field_missing:
	movl	$1, %r8d
	movq	%rdi, %r9
	movq	%rsi, %r10
	movl	$2, %edi
	movq	%r8, %rax
	movl	$hrdbf_app_pre_field, %esi
	movl	$43, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%r8, %rax
	movq	%r9, %rsi
	movq	%r10, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$.LC84, %esi
	movq	%r8, %rax
	movq	%r8, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$41568, %r8, %rax
	leaq	hrdbf_wa_tab(%rax), %r9
	movq	$0, hrdbf_wa_tab+33192(%rax)
	movq	$0, hrdbf_wa_tab+33200(%rax)
	movq	$0, hrdbf_wa_tab+33208(%rax)
	movq	$0, hrdbf_wa_tab+33216(%rax)
	movq	33224(%r9), %rdi
	testq	%rdi, %rdi
	je	.L2132
	movq	33240(%r9), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2132
	movq	$0, 33224(%r9)
	movq	$0, 33240(%r9)
.L2132:
	imulq	$41568, %r8, %r8
	addq	$hrdbf_wa_tab, %r8
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.L2135
	movq	33248(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2135
	movq	$0, 33232(%r8)
	movq	$0, 33248(%r8)
.L2135:
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$41568, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	call	hrdbf_file_close
	xorl	%edx, %edx
	movl	$60, %eax
	movl	$1, %edi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	.size	hrdbf_app_field_missing, .-hrdbf_app_field_missing
	.section	.rodata.str1.1
.LC85:
	.string	"table format not supported"
	.section	.rodata.str1.8
	.align 8
.LC86:
	.string	"hbc: DBF filename length outside supported range\n"
	.align 8
.LC87:
	.string	"hbc: DBF filename contains NUL\n"
	.section	.rodata.str1.1
.LC88:
	.string	"hbc: DBF index close failed\n"
	.section	.rodata.str1.8
	.align 8
.LC89:
	.string	"hbc: DBF open mode outside supported range\n"
	.align 8
.LC90:
	.string	"hbc: DBF alias longer than 63 characters\n"
	.align 8
.LC91:
	.string	"hbc: DBF alias already in use by another open workarea\n"
	.section	.rodata.str1.1
.LC92:
	.string	"hbc: DBF open rejected: "
	.section	.rodata.str1.8
	.align 8
.LC93:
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
	subq	$88, %rsp
	movq	4240(%rsp), %rbp
	movq	%rcx, 8(%rsp)
	movq	%rdi, %r10
	movq	%r8, (%rsp)
	testq	%rdx, %rdx
	je	.L2138
	movl	$hrdbf_wa_tab+40, %edx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2140:
	cmpb	$0, (%rdx)
	je	.L2139
	addl	$1, %eax
	addq	$41568, %rdx
	cmpl	$8, %eax
	jne	.L2140
	movl	$.LC93, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2139:
	movl	%eax, hrdbf_wa_cur(%rip)
.L2138:
	leaq	-1(%rsi), %rax
	cmpq	$4094, %rax
	ja	.L2244
	xorl	%r8d, %r8d
	jmp	.L2142
	.p2align 4,,10
	.p2align 3
.L2203:
	movq	%rbx, %r8
.L2142:
	movzbl	(%r10,%r8), %eax
	testb	%al, %al
	je	.L2245
	leaq	1(%r8), %rbx
	movb	%al, 80(%rsp,%r8)
	leaq	80(%rsp), %r12
	cmpq	%rbx, %rsi
	jne	.L2203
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
	je	.L2246
	movl	$11, %r15d
	movq	33240(%r13), %rsi
	xorl	%edx, %edx
	movq	%r14, %rdi
	movq	%r15, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2247
	movq	33232(%r13), %rdi
	movq	$0, 33224(%r13)
	movq	$0, 33240(%r13)
	testq	%rdi, %rdi
	je	.L2242
	movq	33248(%r13), %rsi
	movq	%r15, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2151
.L2241:
	movq	$0, 33232(%r13)
	movq	$0, 33248(%r13)
.L2242:
	movl	hrdbf_wa_cur(%rip), %r15d
.L2146:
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
	ja	.L2248
	sete	%dl
	xorl	%esi, %esi
	movzbl	%dl, %edx
	movl	%edx, 41492(%rax)
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2154:
	movzbl	(%r10,%rax), %ecx
	movq	%rax, %rdx
	addq	$1, %rax
	cmpb	$47, %cl
	cmove	%rax, %rsi
	cmpq	%rdx, %r8
	jne	.L2154
	cmpq	%rbx, %rsi
	jnb	.L2155
	movq	%rsi, %rax
	jmp	.L2157
	.p2align 4,,10
	.p2align 3
.L2204:
	movq	%rdx, %rax
.L2157:
	cmpb	$46, (%r10,%rax)
	leaq	1(%rax), %rdx
	cmove	%rax, %rbx
	cmpq	%r8, %rax
	jne	.L2204
	imulq	$41568, %r15, %rax
	movq	%rbx, hrdbf_wa_tab+37384(%rax)
	testq	%rbx, %rbx
	je	.L2158
.L2201:
	imulq	$41568, %r15, %r11
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.L2160:
	movzbl	(%r10,%rdx), %eax
	leal	-97(%rax), %edi
	leal	-32(%rax), %ecx
	cmpb	$26, %dil
	cmovb	%ecx, %eax
	movb	%al, hrdbf_wa_tab+33284(%r11,%rdx)
	addq	$1, %rdx
	cmpq	%rbx, %rdx
	jb	.L2160
	testq	%r9, %r9
	je	.L2249
.L2161:
	xorl	%eax, %eax
	leaq	15(%rsp), %r8
	testq	%rbp, %rbp
	jne	.L2164
	jmp	.L2162
	.p2align 4,,10
	.p2align 3
.L2166:
	cmpq	$63, %rax
	je	.L2167
.L2164:
	movzbl	(%r9,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %esi
	leal	-32(%rdx), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %edx
	movb	%dl, (%r8,%rax)
	cmpq	%rax, %rbp
	jne	.L2166
.L2162:
	xorl	%edx, %edx
	xorl	%esi, %esi
	jmp	.L2174
	.p2align 4,,10
	.p2align 3
.L2170:
	addq	$1, %rsi
	addq	$41568, %rdx
	cmpq	$8, %rsi
	je	.L2250
.L2174:
	cmpq	%rsi, %r15
	je	.L2170
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.L2170
	cmpq	%rbp, hrdbf_wa_tab+41560(%rdx)
	jne	.L2170
	testq	%rbp, %rbp
	je	.L2171
	xorl	%eax, %eax
	leaq	16(%rsp), %rcx
	jmp	.L2173
	.p2align 4,,10
	.p2align 3
.L2251:
	addq	$1, %rax
	cmpq	%rax, %rbp
	je	.L2171
.L2173:
	movzbl	(%rcx,%rax), %edi
	cmpb	%dil, hrdbf_wa_tab+41496(%rdx,%rax)
	je	.L2251
	cmpq	%rax, %rbp
	jne	.L2170
.L2171:
	movl	$.LC91, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2247:
	movq	33232(%r13), %rdi
	testq	%rdi, %rdi
	je	.L2151
	movq	33248(%r13), %rsi
	movq	%r15, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2151
	movq	$0, 33232(%r13)
	movq	$0, 33248(%r13)
.L2151:
	movl	$.LC88, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2250:
	testq	%rbp, %rbp
	je	.L2179
	imulq	$41568, %r15, %rdi
	xorl	%eax, %eax
	leaq	16(%rsp), %rsi
	.p2align 4,,10
	.p2align 3
.L2178:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, hrdbf_wa_tab+41496(%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbp
	jne	.L2178
.L2179:
	imulq	$41568, %r15, %r13
	movl	(%rsp), %r10d
	leaq	hrdbf_wa_tab(%r13), %r14
	movq	%rbp, 41560(%r14)
	movq	%r14, %rdi
	movb	$0, 33025(%r14)
	call	hrdbf_file_close
	testl	%eax, %eax
	jne	.L2176
	movl	%r10d, %edx
	movq	%r12, %rsi
	movq	%r14, %rdi
	call	hrdbf_file_open.part.0
	testl	%eax, %eax
	jne	.L2176
	movl	33280(%r14), %ecx
	testl	%ecx, %ecx
	je	.L2137
	leaq	4(%rbx), %rax
	cmpq	$4095, %rax
	jbe	.L2252
.L2137:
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
.L2246:
	movq	33232(%r13), %rdi
	testq	%rdi, %rdi
	je	.L2146
	movq	33248(%r13), %rsi
	movl	$11, %eax
	movq	%r14, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L2241
	jmp	.L2151
	.p2align 4,,10
	.p2align 3
.L2249:
	cmpq	%rbx, %rsi
	jnb	.L2205
	movq	%rbx, %rbp
	leaq	15(%rsp), %r8
	leaq	(%r10,%rsi), %r9
	xorl	%eax, %eax
	subq	%rsi, %rbp
	jmp	.L2163
	.p2align 4,,10
	.p2align 3
.L2169:
	cmpq	$63, %rax
	je	.L2167
.L2163:
	movzbl	(%r9,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %esi
	leal	-32(%rdx), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %edx
	movb	%dl, (%r8,%rax)
	cmpq	%rbp, %rax
	jne	.L2169
	jmp	.L2162
	.p2align 4,,10
	.p2align 3
.L2167:
	movl	$.LC90, %edi
	call	hrdbf_app_fail
.L2252:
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
.L2190:
	movq	%r9, %rax
	movq	%r12, %rsi
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L2190
	movq	%rax, %r8
	cmpq	$-2, %rax
	je	.L2137
	cmpq	$-20, %rax
	je	.L2137
	testq	%rax, %rax
	js	.L2191
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2191:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	movl	hrdbf_wa_tab+41492(%rax), %edx
	leaq	hrdbf_wa_tab(%rax), %r8
	testl	%edx, %edx
	je	.L2192
	movl	$4, 41488(%r8)
	jmp	.L2137
.L2158:
	testq	%r9, %r9
	jne	.L2161
.L2205:
	xorl	%ebp, %ebp
	jmp	.L2162
.L2155:
	imulq	$41568, %r15, %rax
	movq	%rbx, hrdbf_wa_tab+37384(%rax)
	jmp	.L2201
.L2192:
	leaq	hrdbf_wa_tab+33192(%rax), %r10
	movq	$0, hrdbf_wa_tab+33192(%rax)
	movq	$0, 8(%r10)
	movq	$0, 16(%r10)
	movq	$0, 24(%r10)
	movq	33224(%r8), %rbp
	testq	%rbp, %rbp
	je	.L2193
	movl	$11, %r9d
	movq	33240(%r8), %rsi
	xorl	%edx, %edx
	movq	%rbp, %rdi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2253
	movq	33232(%r8), %rdi
	movq	$0, 33224(%r8)
	movq	$0, 33240(%r8)
	testq	%rdi, %rdi
	je	.L2198
	movq	33248(%r8), %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2196
.L2243:
	movq	$0, 33232(%r8)
	movq	$0, 33248(%r8)
.L2198:
	movl	$1, %ecx
	movq	%r8, %rdx
	movq	%r12, %rsi
	movq	%r10, %rdi
	call	hrntx_file_open.part.0
	testl	%eax, %eax
	jne	.L2196
	movl	hrdbf_wa_cur(%rip), %ecx
	addq	$5, %rbx
	xorl	%eax, %eax
	imulq	$41568, %rcx, %rcx
	movl	$1, hrdbf_wa_tab+41488(%rcx)
.L2200:
	movzbl	(%r12,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37392(%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.L2200
	jmp	.L2137
.L2253:
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.L2196
	movq	33248(%r8), %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2196
	movq	$0, 33232(%r8)
	movq	$0, 33248(%r8)
.L2196:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	movl	$3, hrdbf_wa_tab+41488(%rax)
	jmp	.L2137
.L2193:
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.L2198
	movq	33248(%r8), %rsi
	movl	$11, %eax
	movq	%rbp, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L2243
	jmp	.L2196
.L2245:
	movl	$.LC87, %edi
	call	hrdbf_app_fail
.L2248:
	movl	$.LC89, %edi
	call	hrdbf_app_fail
.L2176:
	imulq	$41568, %r15, %rcx
	leaq	hrdbf_wa_tab+32800(%r13), %r8
	cmpb	$0, hrdbf_wa_tab+33025(%rcx)
	je	.L2182
	leaq	hrdbf_wa_tab+33025(%r13), %r8
.L2182:
	cmpb	$0, (%r8)
	jne	.L2183
	subl	$2, %eax
	movl	$.LC85, %r8d
	cmpl	$6, %eax
	ja	.L2183
	movq	CSWTCH.776(,%rax,8), %r8
.L2183:
	xorl	%edx, %edx
.L2184:
	addq	$1, %rdx
	cmpb	$0, .LC92(%rdx)
	jne	.L2184
	movl	$1, %eax
	movl	$2, %edi
	movl	$.LC92, %esi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	xorl	%edx, %edx
	cmpb	$0, (%r8)
	je	.L2185
.L2186:
	addq	$1, %rdx
	cmpb	$0, (%r8,%rdx)
	jne	.L2186
.L2185:
	movl	$1, %r9d
	movl	$2, %edi
	movq	%r8, %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$.LC84, %esi
	movq	%r9, %rax
	movq	%r9, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	call	hrdbf_app_exit
.L2244:
	movl	$.LC86, %edi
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
	jne	.L2254
	addq	$8, %rsp
	movl	%r12d, %edx
	movq	%rbp, %rsi
	movq	%r10, %rdi
	popq	%rbp
	popq	%r12
	jmp	hrdbf_file_open.part.0
	.p2align 4,,10
	.p2align 3
.L2254:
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
	je	.L2257
	cmpb	$0, 33008(%rdi)
	je	.L2257
	cmpb	$0, 40(%rdi)
	je	.L2257
	movl	$1, %eax
	testq	%rsi, %rsi
	je	.L2257
	movl	16(%rdi), %edx
	cmpq	%rsi, %rdx
	jb	.L2257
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
	je	.L2261
	.p2align 4,,10
	.p2align 3
.L2259:
	movq	33000(%r8), %rdi
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L2259
	testq	%rax, %rax
	jle	.L2267
	cmpq	%rdx, %rax
	ja	.L2267
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L2259
.L2261:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2267:
	movl	$7, %eax
.L2257:
	ret
	.size	hrdbf_file_write_record, .-hrdbf_file_write_record
	.p2align 4
	.globl	hrdbf_file_append
	.type	hrdbf_file_append, @function
hrdbf_file_append:
	endbr64
	movl	32992(%rdi), %eax
	testl	%eax, %eax
	je	.L2276
	cmpb	$0, 33008(%rdi)
	je	.L2276
	cmpb	$0, 40(%rdi)
	je	.L2276
	jmp	hrdbf_file_append.part.0
	.p2align 4,,10
	.p2align 3
.L2276:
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
	je	.L2281
	cmpb	$0, 33024(%rdi)
	je	.L2281
	cmpb	$0, 40(%rdi)
	je	.L2281
	jmp	hrdbf_file_write_memo.part.0
	.p2align 4,,10
	.p2align 3
.L2281:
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
	ret
	.size	hrntx_close, .-hrntx_close
	.p2align 4
	.globl	hrntx_seek
	.type	hrntx_seek, @function
hrntx_seek:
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
	je	.L2288
	movq	(%rdi), %r9
	movq	16(%rdi), %r8
	xorl	%r10d, %r10d
	.p2align 4,,10
	.p2align 3
.L2293:
	movl	%r11d, %edi
	subl	%r10d, %edi
	shrl	%edi
	leal	(%rdi,%r10), %eax
	movl	4(%r8,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.L2306
	xorl	%eax, %eax
	addq	%r9, %rcx
	jmp	.L2292
	.p2align 4,,10
	.p2align 3
.L2290:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2306
.L2292:
	movzbl	(%rsi,%rax), %r14d
	cmpb	%r14b, (%rcx,%rax)
	je	.L2290
	jnb	.L2306
	leal	1(%rdi), %r10d
.L2289:
	cmpl	%r11d, %r10d
	jb	.L2293
	movl	24(%rbx), %r11d
	cmpl	%r10d, %r11d
	jbe	.L2297
	movl	%r10d, %eax
	leaq	(%r8,%rax,8), %rax
.L2296:
	movl	4(%rax), %ecx
	testq	%rdx, %rdx
	je	.L2298
	xorl	%eax, %eax
	addq	%r9, %rcx
	jmp	.L2299
	.p2align 4,,10
	.p2align 3
.L2331:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2298
.L2299:
	movzbl	(%rsi,%rax), %edi
	cmpb	%dil, (%rcx,%rax)
	je	.L2331
.L2297:
	testl	%ebp, %ebp
	je	.L2287
	testl	%r12d, %r12d
	jne	.L2332
	movl	%r10d, %r11d
.L2287:
	popq	%rbx
	movl	%r11d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L2306:
	movl	%edi, %r11d
	jmp	.L2289
.L2298:
	movl	$1, 0(%r13)
	movl	%r10d, %r11d
	testl	%r12d, %r12d
	je	.L2287
	movl	24(%rbx), %r11d
	cmpl	%r10d, %r11d
	jbe	.L2300
	.p2align 4,,10
	.p2align 3
.L2305:
	movl	%r11d, %edi
	subl	%r10d, %edi
	shrl	%edi
	leal	(%rdi,%r10), %eax
	movl	4(%r8,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.L2301
	xorl	%eax, %eax
	addq	%r9, %rcx
	jmp	.L2304
	.p2align 4,,10
	.p2align 3
.L2302:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2301
.L2304:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, (%rcx,%rax)
	je	.L2302
	jb	.L2301
	movl	%edi, %r11d
.L2303:
	cmpl	%r11d, %r10d
	jb	.L2305
.L2300:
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
.L2301:
	leal	1(%rdi), %r10d
	jmp	.L2303
.L2332:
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
.L2288:
	movl	24(%rdi), %r11d
	testl	%r11d, %r11d
	je	.L2287
	movq	16(%rdi), %r8
	movq	(%rdi), %r9
	xorl	%r10d, %r10d
	movq	%r8, %rax
	jmp	.L2296
	.size	hrntx_seek, .-hrntx_seek
	.p2align 4
	.globl	hrntx_build
	.type	hrntx_build, @function
hrntx_build:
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
	je	.L2337
	testq	%r13, %r13
	je	.L2337
	cmpb	$0, 40(%rax)
	je	.L2337
	cmpw	$0, 8(%rsp)
	je	.L2337
	movq	%r8, %r12
	testq	%r8, %r8
	je	.L2337
	movl	%ecx, %ebx
	movq	%rbx, %rcx
	movq	%rbx, 24(%rsp)
	salq	$4, %rcx
	cmpq	%r9, %rcx
	ja	.L2337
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
	jne	.L2369
	testb	%sil, %sil
	jne	.L2337
.L2369:
	movzwl	18(%r13), %esi
	movw	%si, 78(%rsp)
	testw	%si, %si
	je	.L2337
	movzwl	8(%rsp), %ebx
	movzwl	%si, %edi
	movq	%rdi, %rdx
	leaq	4(%rdi,%rdi), %r14
	movq	%rdi, 48(%rsp)
	leaq	8(%rbx), %r15
	imulq	%r15, %rdx
	addq	%r14, %rdx
	cmpq	$1024, %rdx
	ja	.L2337
	leaq	1(%rdi), %rsi
	movq	%rsi, 56(%rsp)
	movq	24(%rsp), %rsi
	cmpq	%rdi, %rsi
	ja	.L2339
	testq	%rsi, %rsi
	je	.L2397
.L2340:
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
	jmp	.L2346
	.p2align 4,,10
	.p2align 3
.L2342:
	addq	$1, %rbx
	movq	%rdi, 8(%r15)
	movq	%r8, %r14
	addq	$16, %r15
	cmpq	%rbx, %r12
	jbe	.L2398
.L2346:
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
	je	.L2342
	movl	4(%rdi), %esi
	movl	(%rdi), %edi
	movl	%edi, %ecx
	orl	%esi, %ecx
	je	.L2399
	movq	%r14, %rdx
	movq	%rax, 16(%rsp)
	movq	%r8, (%rsp)
	call	hrntx_ts_key.part.0
	movq	16(%rsp), %rax
	movq	(%rsp), %r8
.L2345:
	movq	%r14, %rdi
	jmp	.L2342
.L2398:
	cmpq	$1, 24(%rsp)
	movq	32(%rsp), %rbx
	movq	40(%rsp), %r15
	movq	64(%rsp), %r14
	movq	80(%rsp), %rbp
	movq	88(%rsp), %r13
	movq	96(%rsp), %r12
	jbe	.L2365
	movq	%r15, 16(%rsp)
	movq	24(%rsp), %r15
	leaq	16(%r12), %r10
	movl	$1, %r11d
	.p2align 4,,10
	.p2align 3
.L2353:
	movl	(%r10), %r9d
	movq	8(%r10), %rcx
	movq	%r10, %rsi
	.p2align 4,,10
	.p2align 3
.L2348:
	movl	-16(%rsi), %edi
	movq	-8(%rsi), %rdx
	movq	%rsi, %r8
	xorl	%eax, %eax
	movl	%edi, (%rsp)
	.p2align 4,,10
	.p2align 3
.L2352:
	movzbl	(%rdx,%rax), %edi
	cmpb	%dil, (%rcx,%rax)
	jne	.L2400
	addq	$1, %rax
	cmpq	%rax, %rbx
	ja	.L2352
	movl	(%rsp), %edi
	cmpl	%r9d, %edi
	jbe	.L2349
.L2351:
	movdqu	-16(%rsi), %xmm0
	subq	$16, %rsi
	movups	%xmm0, 16(%rsi)
	cmpq	%rsi, %r12
	jne	.L2348
	movq	%r12, %r8
	.p2align 4,,10
	.p2align 3
.L2349:
	addq	$1, %r11
	movl	%r9d, (%r8)
	addq	$16, %r10
	movq	%rcx, 8(%r8)
	cmpq	%r11, %r15
	jne	.L2353
	movq	16(%rsp), %r15
.L2365:
	movq	24(%rsp), %rax
	movq	48(%rsp), %rbx
	xorl	%edx, %edx
	leaq	1(%rax,%rbx), %rax
	divq	56(%rsp)
	movq	%rax, 32(%rsp)
	cmpq	%rbx, %rax
	jbe	.L2341
	.p2align 4,,10
	.p2align 3
.L2337:
	xorl	%eax, %eax
.L2333:
	addq	$120, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L2339:
	movq	48(%rsp), %rsi
	movq	%rsi, %rdx
	imulq	%rsi, %rdx
	cmpq	%rdx, 24(%rsp)
	jbe	.L2340
	jmp	.L2337
.L2399:
	movq	%r14, %rsi
	.p2align 4,,10
	.p2align 3
.L2344:
	movb	$48, (%rsi)
	addq	$1, %rsi
	cmpq	%rsi, %r8
	jne	.L2344
	jmp	.L2345
.L2397:
	movq	$1, 32(%rsp)
.L2341:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2354:
	movzbl	0(%r13,%rax), %edx
	movb	%dl, 0(%rbp,%rax)
	addq	$1, %rax
	cmpq	$1024, %rax
	jne	.L2354
	movq	32(%rsp), %rax
	testq	%rax, %rax
	je	.L2355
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
.L2358:
	movq	80(%rsp), %rbx
	cmpq	%rbx, 16(%rsp)
	je	.L2401
	movzbl	78(%rsp), %eax
	movzwl	8(%rsp), %ebx
	movb	%al, 0(%r13)
	movzbl	96(%rsp), %eax
	movb	%al, 1(%r13)
	movq	48(%rsp), %rax
	movq	%rax, (%rsp)
.L2357:
	movq	40(%rsp), %rax
	movq	88(%rsp), %rsi
	xorl	%r12d, %r12d
	salq	$4, %rax
	leaq	(%rsi,%rax), %rbp
	.p2align 4,,10
	.p2align 3
.L2360:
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
	call	nxputslot
	popq	%r10
	popq	%r11
	cmpq	(%rsp), %r12
	jne	.L2360
.L2361:
	pushq	%rbx
	movq	%r15, %rcx
	movq	%r13, %rdi
	xorl	%r9d, %r9d
	pushq	$0
	movq	16(%rsp), %rsi
	xorl	%r8d, %r8d
	movq	%r14, %rdx
	addq	$1024, %r13
	call	nxputslot
	movq	72(%rsp), %rcx
	addq	$1, 32(%rsp)
	addq	%rcx, 56(%rsp)
	movq	32(%rsp), %rax
	subq	%rcx, 80(%rsp)
	popq	%rbp
	popq	%r12
	cmpq	32(%rsp), %rax
	jne	.L2358
	movq	32(%rsp), %rax
	movq	104(%rsp), %rbp
	movl	%ebx, (%rsp)
	movq	88(%rsp), %r12
	cmpq	$1, %rax
	je	.L2355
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
	jmp	.L2362
.L2368:
	movq	%rdx, %rbp
.L2362:
	leaq	-1(%rbp), %rsi
	cmpq	%rbx, 24(%rsp)
	jbe	.L2337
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
	call	nxputslot
	addq	72(%rsp), %rbx
	leaq	1(%rbp), %rdx
	popq	%r8
	popq	%r9
	cmpq	32(%rsp), %rdx
	jne	.L2368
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
.L2363:
	addq	32(%rsp), %rax
	movb	$0, 4(%rbp)
	movb	%sil, 5(%rbp)
	salq	$10, %rax
	movb	%cl, 6(%rbp)
	movb	%dl, 7(%rbp)
	jmp	.L2333
	.p2align 4,,10
	.p2align 3
.L2400:
	jb	.L2351
	jmp	.L2349
.L2401:
	movq	64(%rsp), %rax
	movq	48(%rsp), %rbx
	cmpq	%rbx, %rax
	ja	.L2337
	movzbl	%ah, %ebx
	movb	%al, 0(%r13)
	movb	%bl, 1(%r13)
	movzwl	8(%rsp), %ebx
	testq	%rax, %rax
	jne	.L2367
	movq	$0, (%rsp)
	jmp	.L2361
.L2367:
	movq	64(%rsp), %rax
	movq	%rax, (%rsp)
	jmp	.L2357
.L2355:
	movl	$4, %esi
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.L2363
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
	je	.L2407
	movq	%rsi, %rbp
	testq	%rsi, %rsi
	je	.L2407
	cmpb	$0, 40(%rcx)
	movq	%rcx, %rbx
	je	.L2407
	testw	%r14w, %r14w
	je	.L2407
	movq	%r8, %r13
	testq	%r8, %r8
	je	.L2407
	movl	%r11d, %r10d
	movq	%r10, %rax
	salq	$4, %rax
	cmpq	%r9, %rax
	ja	.L2407
	movl	(%rsi), %eax
	movq	8(%rcx), %rdx
	cmpl	$1023, %eax
	jbe	.L2407
	testl	$511, %eax
	jne	.L2407
	subq	$512, %rdx
	cmpq	%rdx, %rax
	ja	.L2407
	movq	%rdi, %r12
	leaq	(%rsi,%rax), %rdi
	cmpw	$3, (%rdi)
	jne	.L2407
	cmpw	$1, 2(%rsi,%rax)
	jne	.L2407
	leaq	128(%rsp), %rdx
	movl	$10, %esi
	movq	%r10, 16(%rsp)
	movl	%r11d, 8(%rsp)
	movq	$512, 120(%rsp)
	movq	%rdi, (%rsp)
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L2407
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
	jne	.L2407
	movl	116(%rsp), %eax
	movl	%eax, %ecx
	movq	8(%rbx), %rax
	movl	%ecx, 36(%rsp)
	cmpl	$1023, %ecx
	jbe	.L2407
	testl	$511, %ecx
	jne	.L2407
	subq	$512, %rax
	movq	%rcx, 40(%rsp)
	cmpq	%rax, %rcx
	ja	.L2407
	movq	16(%rsp), %r10
	movl	8(%rsp), %r11d
	movl	$1, %eax
	movl	$1, %esi
	movl	%eax, %ecx
	testq	%r10, %r10
	cmove	%eax, %r11d
	jmp	.L2410
	.p2align 4,,10
	.p2align 3
.L2412:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.L2411
.L2410:
	movl	%esi, %edx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%edx, %r11d
	ja	.L2412
.L2411:
	movzwl	%r14w, %esi
	movl	$16, %edx
	movl	%ecx, %eax
	movl	$3, %r8d
	movl	%esi, 88(%rsp)
	cmpl	%edx, %ecx
	cmovb	%edx, %eax
	movl	$1, %edx
.L2446:
	movl	$1, %ecx
	jmp	.L2413
	.p2align 4,,10
	.p2align 3
.L2415:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.L2414
.L2413:
	movl	%edx, %edi
	sall	%cl, %edi
	subl	$1, %edi
	cmpl	%edi, %esi
	ja	.L2415
	movl	%ecx, %edi
	leal	0(,%r8,4), %ecx
	subl	%edi, %ecx
	addl	%ecx, %ecx
	cmpl	$32, %ecx
	ja	.L2414
	cmpl	%ecx, %eax
	ja	.L2414
	movl	%edx, %r9d
	sall	%cl, %r9d
	subl	$1, %r9d
	cmpl	16(%rbx), %r9d
	jnb	.L2486
.L2414:
	cmpl	$6, %r8d
	je	.L2407
	addl	$1, %r8d
	jmp	.L2446
	.p2align 4,,10
	.p2align 3
.L2407:
	xorl	%eax, %eax
.L2402:
	addq	$424, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L2486:
	movzwl	%r14w, %esi
	movl	%r8d, %eax
	movl	%ecx, 72(%rsp)
	leaq	8(%rsi), %r11
	leaq	(%rsi,%rax), %rcx
	movq	%rax, 56(%rsp)
	movq	%r11, 64(%rsp)
	cmpq	$488, %rcx
	ja	.L2407
	cmpq	$500, %r11
	ja	.L2407
	movl	$488, %eax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, 16(%rsp)
	testq	%r10, %r10
	je	.L2448
	movq	%rax, %rcx
	xorl	%edx, %edx
	leaq	-1(%r10,%rax), %rax
	divq	%rcx
	xorl	%edx, %edx
	movq	%rax, (%rsp)
	movl	$500, %eax
	divq	%r11
	cmpq	(%rsp), %rax
	jb	.L2407
.L2416:
	movzwl	%r15w, %eax
	movq	%r13, %r9
	xorl	%ecx, %ecx
	addq	$4, %rax
	salq	$4, %rax
	leaq	(%rbx,%rax), %r11
	jmp	.L2417
.L2418:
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
.L2417:
	cmpq	%r10, %rcx
	jb	.L2418
	movl	$16, %r15d
	movl	$1, %ebx
.L2419:
	cmpq	%r10, %rbx
	jnb	.L2487
	movl	0(%r13,%r15), %r11d
	movq	8(%r13,%r15), %rdx
	movq	%r15, %r9
.L2420:
	movl	-16(%r13,%r9), %eax
	movq	-8(%r13,%r9), %rcx
	movl	%edi, 8(%rsp)
	movl	%eax, 24(%rsp)
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2424:
	movzbl	(%rcx,%rax), %edi
	cmpb	%dil, (%rdx,%rax)
	jne	.L2488
	addq	$1, %rax
	cmpq	%rax, %rsi
	ja	.L2424
	xorl	%eax, %eax
	movl	8(%rsp), %edi
	cmpl	24(%rsp), %r11d
	setb	%al
.L2426:
	testl	%eax, %eax
	je	.L2421
	movdqu	-16(%r13,%r9), %xmm0
	movups	%xmm0, 0(%r13,%r9)
	subq	$16, %r9
	jne	.L2420
.L2421:
	addq	%r13, %r9
	addq	$1, %rbx
	addq	$16, %r15
	movl	%r11d, (%r9)
	movq	%rdx, 8(%r9)
	jmp	.L2419
.L2448:
	movq	$1, (%rsp)
	jmp	.L2416
.L2488:
	sbbl	%eax, %eax
	movl	8(%rsp), %edi
	shrl	$31, %eax
	jmp	.L2426
.L2487:
	movq	40(%rsp), %rcx
	xorl	%eax, %eax
	addq	$1024, %rcx
	movq	%rcx, 24(%rsp)
.L2428:
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, (%r12,%rax)
	addq	$1, %rax
	cmpq	%rax, 24(%rsp)
	ja	.L2428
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
.L2429:
	cmpq	%r15, (%rsp)
	je	.L2489
	cmpq	%r15, 48(%rsp)
	je	.L2450
	movq	16(%rsp), %rax
	leaq	(%rax,%rbp), %r14
	movq	%r14, 8(%rsp)
.L2430:
	movq	8(%rsp), %r9
	movq	%rdx, %rax
	leaq	512(%rdx), %r11
	movq	%r9, %rcx
	subq	%rbp, %rcx
	movq	%rcx, %rbx
	movq	%r9, %rcx
	.p2align 4,,10
	.p2align 3
.L2431:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %r11
	jne	.L2431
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
	je	.L2451
	movl	32(%rsp), %eax
	subl	$1024, %eax
.L2432:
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
	je	.L2438
	movq	8(%rsp), %rcx
	movq	96(%rsp), %rax
	movq	%rbp, %r9
	salq	$4, %r9
	salq	$4, %rcx
	leaq	(%rax,%rdx), %rbx
	addq	%r13, %r9
	leaq	0(%r13,%rcx), %rax
	movq	%rax, 8(%rsp)
.L2437:
	movq	%rsi, 104(%rsp)
	movl	(%r9), %ebp
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2435:
	leal	0(,%rax,8), %ecx
	movq	%rbp, %rsi
	shrq	%cl, %rsi
	movb	%sil, 24(%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %r8d
	ja	.L2435
	movq	104(%rsp), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2436:
	movq	8(%r9), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	jne	.L2436
	addq	$16, %r9
	subq	%rsi, %rbx
	addq	56(%rsp), %rdx
	cmpq	%r9, 8(%rsp)
	jne	.L2437
.L2438:
	addl	$512, 32(%rsp)
	addq	$1, %r15
	movq	%r14, %rbp
	movq	%r11, %rdx
	jmp	.L2429
.L2451:
	orl	$-1, %eax
	jmp	.L2432
.L2450:
	movq	16(%rsp), %rax
	movq	%r10, 8(%rsp)
	leaq	(%rax,%rbp), %r14
	jmp	.L2430
.L2489:
	movq	24(%rsp), %rcx
	movq	(%rsp), %rax
	movq	%rcx, %rbx
	cmpq	$1, %rax
	jbe	.L2440
	salq	$9, %rax
	leaq	(%rax,%rcx), %rbx
	leaq	(%r12,%rbx), %rdx
	leaq	512(%rdx), %rcx
	movq	%rdx, %rax
.L2441:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L2441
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
.L2444:
	cmpq	%r11, %r15
	movq	%r14, %rcx
	leaq	(%r9,%rbp), %r8
	movq	%r9, %rdx
	cmove	%r10, %rcx
	salq	$4, %rcx
	leaq	-16(%r13,%rcx), %rdi
	xorl	%ecx, %ecx
.L2443:
	movq	8(%rdi), %r9
	movzbl	(%r9,%rcx), %r9d
	movb	%r9b, 12(%r8,%rcx)
	addq	$1, %rcx
	cmpl	%ecx, 88(%rsp)
	ja	.L2443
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
	jne	.L2444
.L2440:
	movq	40(%rsp), %rax
	movq	(%rsp), %rcx
	movl	%ebx, (%r12,%rax)
	xorl	%eax, %eax
	cmpq	$1, %rcx
	seta	%al
	addq	%rcx, %rax
	salq	$9, %rax
	addq	24(%rsp), %rax
	jmp	.L2402
	.size	hrcdx_build, .-hrcdx_build
	.p2align 4
	.type	hrntx_file_rebuild, @function
hrntx_file_rebuild:
	movq	(%rdi), %rdx
	testq	%rdx, %rdx
	je	.L2515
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
	je	.L2492
	movq	48(%rbx), %rax
	movq	32(%rdi), %rdi
	movq	$512, 72(%rsp)
	cmpq	$2047, %rax
	jbe	.L2547
	testl	$511, %eax
	jne	.L2547
	movl	(%rdi), %edx
	cmpl	$1023, %edx
	jbe	.L2547
	testl	$511, %edx
	jne	.L2547
	subq	$512, %rax
	cmpq	%rax, %rdx
	jbe	.L2550
	.p2align 4,,10
	.p2align 3
.L2547:
	movl	$1, %r8d
.L2490:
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
.L2492:
	movzwl	18(%rdx), %edx
	testl	%ebp, %ebp
	jne	.L2503
	movl	$4, %r8d
	testw	%dx, %dx
	je	.L2490
	movq	$1, 32(%rsp)
	movq	$2048, 16(%rsp)
.L2504:
	movzwl	30(%rbx), %eax
	salq	$4, %rax
	movzbl	75(%rax,%r12), %eax
	cmpb	$64, %al
	je	.L2520
	movq	$0, 24(%rsp)
	cmpb	$84, %al
	je	.L2520
.L2506:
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
	jbe	.L2546
	testq	%r13, %r13
	je	.L2546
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
	jbe	.L2508
	testq	%r14, %r14
	je	.L2508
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
	jne	.L2511
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r13, %rdi
	movq	%r15, %rdx
	movq	%r8, %rax
.L2549:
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
	jmp	.L2490
	.p2align 4,,10
	.p2align 3
.L2503:
	movzwl	%dx, %ecx
	leal	-1(%rbp,%rdx), %eax
	xorl	%edx, %edx
	movl	$4, %r8d
	divq	%rcx
	cmpq	%rcx, %rax
	ja	.L2490
	cmpq	$1, %rax
	jbe	.L2505
	leaq	2(%rax), %rdx
	addq	$9, %rax
	salq	$10, %rdx
	shrq	$3, %rax
	movq	%rdx, 16(%rsp)
	movq	%rax, 32(%rsp)
	jmp	.L2504
.L2497:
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
.L2546:
	movl	$8, %r8d
	jmp	.L2490
	.p2align 4,,10
	.p2align 3
.L2520:
	movq	%rbp, %rax
	salq	$4, %rax
	addq	%rbp, %rax
	movq	%rax, 24(%rsp)
	jmp	.L2506
	.p2align 4,,10
	.p2align 3
.L2515:
	movl	$6, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2508:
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
	jmp	.L2490
	.p2align 4,,10
	.p2align 3
.L2550:
	leaq	(%rdi,%rdx), %r13
	movl	$10, %esi
	leaq	80(%rsp), %rdx
	movq	%r13, %rdi
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L2547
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
	jne	.L2547
	movl	68(%rsp), %ecx
	movq	%rcx, %rax
	cmpl	$1023, %ecx
	jbe	.L2547
	andl	$511, %eax
	movl	%eax, 16(%rsp)
	jne	.L2547
	movq	48(%rbx), %rax
	subq	$1024, %rax
	cmpq	%rcx, %rax
	jb	.L2547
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
	jnb	.L2546
	testq	%rax, %rax
	je	.L2546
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
	jbe	.L2497
	testq	%r13, %r13
	je	.L2497
	movq	32(%rbx), %rsi
	movq	%r15, %r9
	movq	%r13, %r8
	movq	%r12, %rcx
	movq	%rbx, %rdx
	movq	%r14, %rdi
	call	hrcdx_build
	movq	%rax, %r15
	testq	%rax, %rax
	jne	.L2499
	movl	$11, %r8d
	movq	24(%rsp), %rsi
	movq	%r14, %rdi
	movq	%r15, %rdx
	movq	%r8, %rax
.L2548:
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
	jmp	.L2547
	.p2align 4,,10
	.p2align 3
.L2511:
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
	call	hrntx_open
	movl	%eax, %r8d
	popq	%rax
	popq	%rdx
	testl	%r8d, %r8d
	jne	.L2551
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L2513
	movq	48(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2513:
	movq	40(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L2514
	movq	56(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2514:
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
	jmp	.L2490
	.p2align 4,,10
	.p2align 3
.L2505:
	movq	$1, 32(%rsp)
	addq	$1, %rax
	salq	$10, %rax
	movq	%rax, 16(%rsp)
	jmp	.L2504
.L2551:
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r13, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.L2549
.L2499:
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
	call	hrcdx_open
	popq	%rdi
	popq	%r9
	movl	%eax, %r8d
	testl	%eax, %eax
	je	.L2500
	movl	$11, %r8d
	movq	24(%rsp), %rsi
	movq	%r14, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.L2548
.L2500:
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L2501
	movq	48(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2501:
	movq	40(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L2502
	movq	56(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2502:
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
	jmp	.L2490
	.size	hrntx_file_rebuild, .-hrntx_file_rebuild
	.section	.rodata.str1.8
	.align 8
.LC94:
	.string	"hbc: DBF NTX index rebuild failed\n"
	.text
	.p2align 4
	.type	hrdbf_app_rebuild_index, @function
hrdbf_app_rebuild_index:
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$41568, %rbp, %rdi
	cmpq	$0, hrdbf_wa_tab+33192(%rdi)
	je	.L2552
	leaq	hrdbf_wa_tab(%rdi), %rbx
	addq	$hrdbf_wa_tab+33192, %rdi
	movq	%rbx, %rsi
	call	hrntx_file_rebuild
	testl	%eax, %eax
	jne	.L2563
	movl	33216(%rbx), %ecx
	movq	24(%rbx), %rsi
	movq	%rcx, 33264(%rbx)
	testq	%rcx, %rcx
	je	.L2555
	movq	33208(%rbx), %rdi
	xorl	%eax, %eax
	jmp	.L2557
	.p2align 4,,10
	.p2align 3
.L2556:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.L2555
.L2557:
	movl	(%rdi,%rax,8), %edx
	cmpq	%rsi, %rdx
	jne	.L2556
	imulq	$41568, %rbp, %rbp
	movq	%rax, hrdbf_wa_tab+33264(%rbp)
.L2555:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.L2552:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	ret
.L2563:
	movl	$.LC94, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_rebuild_index, .-hrdbf_app_rebuild_index
	.section	.rodata.str1.1
.LC95:
	.string	"hbc: DBF index flush failed\n"
.LC96:
	.string	"hbc: DBF/NTX close failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_close
	.type	hrdbf_app_close, @function
hrdbf_app_close:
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
	je	.L2565
	cmpq	$0, hrdbf_wa_tab+33224(%rsi)
	je	.L2565
	cmpq	$0, hrdbf_wa_tab+33240(%rsi)
	je	.L2565
	addq	$hrdbf_wa_tab+37392, %rsi
	movq	%rbp, %rdi
	call	hrntx_file_flush.part.0
	testl	%eax, %eax
	jne	.L2581
.L2565:
	imulq	$41568, %rbx, %r8
	movq	$0, hrdbf_wa_tab(%r12)
	movq	$0, 8(%rbp)
	movq	$0, 16(%rbp)
	addq	$hrdbf_wa_tab, %r8
	movq	$0, 24(%rbp)
	xorl	%ebp, %ebp
	movq	33224(%r8), %rdi
	testq	%rdi, %rdi
	je	.L2566
	movq	33240(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %ebp
	testq	%rax, %rax
	js	.L2566
	movq	$0, 33224(%r8)
	xorl	%ebp, %ebp
	movq	$0, 33240(%r8)
.L2566:
	imulq	$41568, %rbx, %rbx
	addq	$hrdbf_wa_tab, %rbx
	movq	33232(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L2567
	movq	33248(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2568
	movq	$0, 33232(%rbx)
	movq	$0, 33248(%rbx)
.L2567:
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$41568, %r10, %r10
	addq	$hrdbf_wa_tab, %r10
	movq	%r10, %rdi
	call	hrdbf_file_close
	movb	$0, 37392(%r10)
	movq	$0, 33264(%r10)
	orl	%ebp, %eax
	movq	$0, 33272(%r10)
	movq	$0, 41488(%r10)
	movq	$0, 41560(%r10)
	jne	.L2570
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
.L2581:
	movl	$.LC95, %edi
	call	hrdbf_app_fail
.L2568:
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$41568, %r10, %r10
	addq	$hrdbf_wa_tab, %r10
	movq	%r10, %rdi
	call	hrdbf_file_close
	movb	$0, 37392(%r10)
	movq	$0, 33264(%r10)
	movq	$0, 33272(%r10)
	movq	$0, 41488(%r10)
	movq	$0, 41560(%r10)
.L2570:
	movl	$.LC96, %edi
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
.L2583:
	movl	%ebx, hrdbf_wa_cur(%rip)
	addl	$1, %ebx
	call	hrdbf_app_close
	cmpl	$8, %ebx
	jne	.L2583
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
	ja	.L2587
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.L2589
	.p2align 4,,10
	.p2align 3
.L2588:
	movzbl	(%rdi,%rax), %edx
	addq	$1, %rax
	movb	%dl, hrdbf_app_stage-1(%rax)
	cmpq	%rax, %rsi
	jne	.L2588
.L2589:
	movq	%rsi, hrdbf_app_stage_len(%rip)
	movl	$1, hrdbf_app_stage_set(%rip)
	ret
.L2587:
	movl	$.LC90, %edi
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
.LC97:
	.string	"hbc: DBF SELECT outside the 8 supported workareas\n"
	.align 8
.LC98:
	.string	"hbc: DBF SELECT 0 with all 8 supported workareas open\n"
	.text
	.p2align 4
	.globl	hrdbf_app_select
	.type	hrdbf_app_select, @function
hrdbf_app_select:
	endbr64
	testq	%rdi, %rdi
	jne	.L2598
	movl	$hrdbf_wa_tab+40, %eax
	.p2align 4,,10
	.p2align 3
.L2600:
	cmpb	$0, (%rax)
	je	.L2599
	addl	$1, %edi
	addq	$41568, %rax
	cmpl	$8, %edi
	jne	.L2600
	movl	$.LC98, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2598:
	leaq	-1(%rdi), %rax
	cmpq	$7, %rax
	ja	.L2606
	subl	$1, %edi
.L2599:
	movl	%edi, hrdbf_wa_cur(%rip)
	ret
.L2606:
	movl	$.LC97, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_select, .-hrdbf_app_select
	.p2align 4
	.globl	hrdbf_app_alias_area
	.type	hrdbf_app_alias_area, @function
hrdbf_app_alias_area:
	endbr64
	xorl	%ecx, %ecx
	xorl	%r10d, %r10d
	jmp	.L2613
	.p2align 4,,10
	.p2align 3
.L2608:
	addl	$1, %r10d
	addq	$41568, %rcx
	cmpl	$8, %r10d
	je	.L2620
.L2613:
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.L2608
	cmpq	%rsi, hrdbf_wa_tab+41560(%rcx)
	jne	.L2608
	testq	%rsi, %rsi
	je	.L2609
	xorl	%edx, %edx
	jmp	.L2612
	.p2align 4,,10
	.p2align 3
.L2621:
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	je	.L2609
.L2612:
	movzbl	(%rdi,%rdx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	cmpb	%al, hrdbf_wa_tab+41496(%rdx,%rcx)
	je	.L2621
	cmpq	%rsi, %rdx
	jne	.L2608
.L2609:
	leal	1(%r10), %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2620:
	xorl	%eax, %eax
	ret
	.size	hrdbf_app_alias_area, .-hrdbf_app_alias_area
	.section	.rodata.str1.8
	.align 8
.LC99:
	.string	"hbc: DBF SELECT: alias is not open\n"
	.text
	.p2align 4
	.globl	hrdbf_app_select_alias
	.type	hrdbf_app_select_alias, @function
hrdbf_app_select_alias:
	endbr64
	call	hrdbf_app_alias_area
	testq	%rax, %rax
	je	.L2624
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	ret
.L2624:
	movl	$.LC99, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_select_alias, .-hrdbf_app_select_alias
	.p2align 4
	.globl	hrdbf_app_alias_enter
	.type	hrdbf_app_alias_enter, @function
hrdbf_app_alias_enter:
	endbr64
	call	hrdbf_app_alias_area
	testq	%rax, %rax
	je	.L2625
	movl	hrdbf_wa_cur(%rip), %edx
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	leaq	1(%rdx), %rax
.L2625:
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
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	setne	%al
	movzbl	%al, %eax
	ret
	.size	hrdbf_app_used, .-hrdbf_app_used
	.section	.rodata.str1.1
.LC100:
	.string	""
	.section	.rodata.str1.8
	.align 8
.LC101:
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
	jne	.L2633
	movl	%eax, %edi
	imulq	$41568, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	jne	.L2640
.L2638:
	xorl	%esi, %esi
	movl	$.LC100, %edi
.L2635:
	call	*%rdx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.L2641
	movl	$4, %eax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L2633:
	subq	$1, %rdi
	cmpq	$7, %rdi
	ja	.L2638
	imulq	$41568, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	je	.L2638
.L2640:
	movq	41560(%rdi), %rsi
	addq	$41496, %rdi
	jmp	.L2635
.L2641:
	movl	$.LC101, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_alias, .-hrdbf_app_alias
	.p2align 4
	.globl	hrdbf_app_setdel
	.type	hrdbf_app_setdel, @function
hrdbf_app_setdel:
	endbr64
	movslq	hrdbf_app_set_del(%rip), %rax
	testq	%rdi, %rdi
	js	.L2642
	setne	%dl
	movzbl	%dl, %edx
	movl	%edx, hrdbf_app_set_del(%rip)
.L2642:
	ret
	.size	hrdbf_app_setdel, .-hrdbf_app_setdel
	.section	.rodata.str1.8
	.align 8
.LC102:
	.string	"hbc: SET DELETED ON with an active index order is outside the admitted subset\n"
	.text
	.p2align 4
	.globl	hrdbf_app_top
	.type	hrdbf_app_top, @function
hrdbf_app_top:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rdi
	je	.L2657
	movl	hrdbf_app_set_del(%rip), %r8d
	movl	$0, 33272(%rdi)
	testl	%r8d, %r8d
	jne	.L2658
	cmpq	$0, 33192(%rdi)
	je	.L2653
	movl	33276(%rdi), %ecx
	testl	%ecx, %ecx
	jne	.L2654
.L2653:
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
.L2654:
	movq	$0, 33264(%rdi)
	call	hrdbf_app_order_sync
	movl	33216(%rdi), %eax
	testl	%eax, %eax
	sete	38(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.L2658:
	cmpq	$0, 33192(%rdi)
	je	.L2647
	movl	33276(%rdi), %esi
	testl	%esi, %esi
	jne	.L2648
.L2647:
	imulq	$41568, %rax, %rcx
	movl	hrdbf_wa_tab+16(%rcx), %edi
	testq	%rdi, %rdi
	je	.L2655
	movzwl	hrdbf_wa_tab+32(%rcx), %edx
	movzwl	hrdbf_wa_tab+34(%rcx), %r8d
	addq	hrdbf_wa_tab(%rcx), %rdx
	movl	$1, %ecx
	jmp	.L2650
	.p2align 4,,10
	.p2align 3
.L2651:
	leaq	1(%rcx), %rsi
	addq	%r8, %rdx
	cmpq	%rdi, %rcx
	je	.L2659
	movq	%rsi, %rcx
.L2650:
	cmpb	$42, (%rdx)
	je	.L2651
	cmpq	%rdi, %rcx
	seta	%dl
.L2649:
	imulq	$41568, %rax, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movb	%dl, hrdbf_wa_tab+39(%rax)
	movb	%dl, hrdbf_wa_tab+38(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L2659:
	cmpq	%rcx, %rsi
	movq	%rsi, %rcx
	seta	%dl
	jmp	.L2649
.L2655:
	movl	$1, %edx
	movl	$1, %ecx
	jmp	.L2649
.L2657:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
.L2648:
	movl	$.LC102, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_top, .-hrdbf_app_top
	.p2align 4
	.globl	hrdbf_app_bottom
	.type	hrdbf_app_bottom, @function
hrdbf_app_bottom:
	endbr64
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$41568, %rdi, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.L2675
	movl	$0, 33272(%rax)
	movl	hrdbf_app_set_del(%rip), %esi
	testl	%esi, %esi
	jne	.L2676
	cmpq	$0, 33192(%rax)
	je	.L2667
	movl	33276(%rax), %edx
	testl	%edx, %edx
	je	.L2667
	movl	33216(%rax), %r8d
	xorl	%ecx, %ecx
	leal	-1(%r8), %edx
	testl	%r8d, %r8d
	cmove	%rcx, %rdx
	movq	%rdx, 33264(%rax)
	call	hrdbf_app_order_sync
	testl	%r8d, %r8d
	sete	%al
	imulq	$41568, %rdi, %rdi
	movb	%al, hrdbf_wa_tab+38(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.L2667:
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
.L2676:
	cmpq	$0, 33192(%rax)
	je	.L2663
	movl	33276(%rax), %ecx
	testl	%ecx, %ecx
	jne	.L2677
.L2663:
	imulq	$41568, %rdi, %rax
	movl	hrdbf_wa_tab+16(%rax), %r9d
	leaq	hrdbf_wa_tab(%rax), %rdx
	movq	%r9, %rcx
	jmp	.L2665
	.p2align 4,,10
	.p2align 3
.L2679:
	movzwl	34(%rdx), %eax
	movzwl	32(%rdx), %r8d
	leaq	-1(%rcx), %rsi
	imulq	%rsi, %rax
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%r8)
	jne	.L2678
	movq	%rsi, %rcx
.L2665:
	testq	%rcx, %rcx
	jne	.L2679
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
.L2678:
	imulq	$41568, %rdi, %rdi
	xorl	%eax, %eax
	movq	%rcx, 24(%rdx)
	movb	$0, 39(%rdx)
	movb	%al, hrdbf_wa_tab+38(%rdi)
	ret
.L2675:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
.L2677:
	movl	$.LC102, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_bottom, .-hrdbf_app_bottom
	.p2align 4
	.globl	hrdbf_app_skip
	.type	hrdbf_app_skip, @function
hrdbf_app_skip:
	endbr64
	movl	hrdbf_wa_cur(%rip), %r9d
	movq	%rdi, %rsi
	imulq	$41568, %r9, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.L2722
	movl	hrdbf_app_set_del(%rip), %r8d
	movl	$0, 33272(%rax)
	testl	%r8d, %r8d
	jne	.L2723
	cmpq	$0, 33192(%rax)
	je	.L2695
	movl	33276(%rax), %edx
	testl	%edx, %edx
	je	.L2695
	testq	%rdi, %rdi
	je	.L2680
	movb	$0, 38(%rax)
	jle	.L2697
	movl	33216(%rax), %edx
	movq	33264(%rax), %rcx
	movq	%rdx, %rdi
	subq	33264(%rax), %rdi
	addq	%rsi, %rcx
	cmpq	%rsi, %rdi
	cmovnb	%rcx, %rdx
	movq	%rdx, 33264(%rax)
.L2699:
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.L2695:
	imulq	$41568, %r9, %rdi
	addq	$hrdbf_wa_tab, %rdi
	jmp	hrdbf_skip
	.p2align 4,,10
	.p2align 3
.L2723:
	cmpq	$0, 33192(%rax)
	je	.L2683
	movl	33276(%rax), %edi
	testl	%edi, %edi
	jne	.L2724
.L2683:
	testq	%rsi, %rsi
	jne	.L2725
.L2680:
	ret
	.p2align 4,,10
	.p2align 3
.L2725:
	imulq	$41568, %r9, %rdx
	movq	%rsi, %r8
	addq	$hrdbf_wa_tab, %rdx
	movb	$0, 38(%rdx)
	testq	%rsi, %rsi
	jle	.L2685
	movl	16(%rdx), %edi
	movq	24(%rdx), %rcx
	.p2align 4,,10
	.p2align 3
.L2703:
	cmpq	%rcx, %rdi
	jnb	.L2686
	jmp	.L2726
	.p2align 4,,10
	.p2align 3
.L2728:
	movzwl	34(%rdx), %eax
	imulq	%rsi, %rax
	movzwl	32(%rdx), %esi
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%rsi)
	jne	.L2727
.L2686:
	movq	%rcx, %rsi
	addq	$1, %rcx
	cmpq	%rcx, %rdi
	jnb	.L2728
	imulq	$41568, %r9, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movb	$1, hrdbf_wa_tab+39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L2697:
	movq	%rdi, %rcx
	movq	33264(%rax), %rdx
	negq	%rcx
	cmpq	%rcx, %rdx
	jnb	.L2700
	movq	$0, 33264(%rax)
	movb	$1, 38(%rax)
	jmp	.L2699
	.p2align 4,,10
	.p2align 3
.L2727:
	movq	%rcx, 24(%rdx)
	subq	$1, %r8
	jne	.L2703
.L2720:
	movb	$0, 39(%rdx)
	ret
.L2700:
	addq	%rdi, %rdx
	movq	%rdx, 33264(%rax)
	jmp	.L2699
.L2685:
	movl	16(%rdx), %edi
	movq	24(%rdx), %rcx
	negq	%rsi
	leal	1(%rdi), %r10d
	.p2align 4,,10
	.p2align 3
.L2701:
	cmpq	%r10, %rcx
	cmova	%r10, %rcx
	jmp	.L2692
	.p2align 4,,10
	.p2align 3
.L2689:
	movzwl	34(%rdx), %eax
	subq	$2, %r8
	imulq	%r8, %rax
	movzwl	32(%rdx), %r8d
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%r8)
	jne	.L2729
.L2692:
	movq	%rcx, %r8
	subq	$1, %rcx
	jne	.L2689
	movl	%edi, %edx
	testq	%rdx, %rdx
	je	.L2705
	imulq	$41568, %r9, %rcx
	leaq	1(%rdx), %r8
	movzwl	hrdbf_wa_tab+32(%rcx), %eax
	movzwl	hrdbf_wa_tab+34(%rcx), %esi
	addq	hrdbf_wa_tab(%rcx), %rax
	movl	$1, %ecx
	jmp	.L2691
	.p2align 4,,10
	.p2align 3
.L2694:
	leaq	1(%rcx), %rdi
	addq	%rsi, %rax
	cmpq	%rcx, %rdx
	je	.L2706
	movq	%rdi, %rcx
.L2691:
	cmpb	$42, (%rax)
	je	.L2694
.L2690:
	imulq	$41568, %r9, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movl	$1, %ecx
	movw	%cx, hrdbf_wa_tab+38(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L2729:
	movq	%rcx, 24(%rdx)
	subq	$1, %rsi
	jne	.L2701
	jmp	.L2720
.L2726:
	imulq	$41568, %r9, %r9
	movb	$1, hrdbf_wa_tab+39(%r9)
	ret
.L2705:
	movl	$1, %ecx
	jmp	.L2690
.L2706:
	movq	%r8, %rcx
	jmp	.L2690
.L2722:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
.L2724:
	movl	$.LC102, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_skip, .-hrdbf_app_skip
	.section	.rodata.str1.8
	.align 8
.LC103:
	.string	"hbc: CDX direct character key field width must be <=240\n"
	.align 8
.LC104:
	.string	"hbc: DBF index read-only open rejected (subset, format, DBF mismatch, size or I/O)\n"
	.align 8
.LC105:
	.string	"hbc: DBF index filename length outside supported range\n"
	.align 8
.LC106:
	.string	"hbc: DBF index filename contains NUL\n"
	.align 8
.LC107:
	.string	"hbc: structural CDX on a readonly=.F. open is outside this increment (index maintenance)\n"
	.align 8
.LC108:
	.string	"hbc: structural CDX present but not admitted (one tag, subset, size or format)\n"
	.align 8
.LC109:
	.string	"hbc: structural CDX on a shared=.T. open is outside this increment (index lock protocol)\n"
	.align 8
.LC110:
	.string	"hbc: DBF index on a shared=.T. open is outside this increment (index lock protocol)\n"
	.align 8
.LC111:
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
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$41568, %r8, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L2792
	leaq	-1(%rsi), %rax
	movq	%rsi, %rbx
	cmpq	$4090, %rax
	ja	.L2793
	xorl	%edx, %edx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2732:
	movzbl	(%rdi,%rax), %ecx
	testb	%cl, %cl
	je	.L2794
	movb	%cl, (%rsp,%rax)
	addq	$1, %rax
	cmpb	$47, %cl
	cmove	%rax, %rdx
	cmpq	%rbx, %rax
	jne	.L2732
	movq	%rbx, %rax
	xorl	%ecx, %ecx
	cmpq	%rbx, %rdx
	jnb	.L2735
	movl	$1, %esi
	.p2align 4,,10
	.p2align 3
.L2737:
	cmpb	$46, (%rdi,%rdx)
	cmove	%rdx, %rax
	cmove	%esi, %ecx
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	jne	.L2737
.L2735:
	imulq	$41568, %r8, %r10
	movl	hrdbf_wa_tab+33280(%r10), %r9d
	testl	%r9d, %r9d
	jne	.L2795
.L2738:
	imulq	$41568, %r8, %rax
	leaq	hrdbf_wa_tab(%rax), %rdx
	movl	hrdbf_wa_tab+41492(%rax), %eax
	testl	%eax, %eax
	jne	.L2796
	cmpq	$0, 33192(%rdx)
	jne	.L2797
	testl	%ecx, %ecx
	je	.L2798
.L2749:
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
	je	.L2751
	movl	$11, %r8d
	movq	33240(%r10), %rsi
	xorl	%edx, %edx
	movq	%r12, %rdi
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2799
	movq	33232(%r10), %rdi
	movq	$0, 33224(%r10)
	movq	$0, 33240(%r10)
	testq	%rdi, %rdi
	je	.L2756
	movq	33248(%r10), %rsi
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2759
.L2791:
	movq	$0, 33232(%r10)
	movq	$0, 33248(%r10)
.L2756:
	movl	%r9d, %ecx
	movq	%r10, %rdx
	movq	%rsp, %rsi
	movq	%rbp, %rdi
	call	hrntx_file_open.part.0
	testl	%eax, %eax
	jne	.L2800
	movl	hrdbf_wa_cur(%rip), %esi
	xorl	%eax, %eax
	imulq	$41568, %rsi, %rcx
	.p2align 4,,10
	.p2align 3
.L2760:
	movzbl	(%rsp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37392(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %rbx
	jne	.L2760
	imulq	$41568, %rsi, %rsi
	movl	$1, hrdbf_wa_tab+33276(%rsi)
	call	hrdbf_app_top
.L2789:
	addq	$4104, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L2795:
	cmpq	%rax, hrdbf_wa_tab+37384(%r10)
	jne	.L2738
	testq	%rax, %rax
	je	.L2739
	movl	$1, %r11d
	xorl	%esi, %esi
	xorl	%r13d, %r13d
	.p2align 4,,10
	.p2align 3
.L2742:
	movzbl	(%rdi,%rsi), %edx
	leal	-97(%rdx), %r12d
	leal	-32(%rdx), %ebp
	cmpb	$26, %r12b
	cmovb	%ebp, %edx
	cmpb	%dl, hrdbf_wa_tab+33284(%r10,%rsi)
	cmovne	%r13d, %r11d
	addq	$1, %rsi
	cmpq	%rax, %rsi
	jne	.L2742
	testl	%r11d, %r11d
	je	.L2738
.L2739:
	imulq	$41568, %r8, %rdx
	movl	hrdbf_wa_tab+41488(%rdx), %eax
	addq	$hrdbf_wa_tab, %rdx
	cmpl	$1, %eax
	je	.L2801
	cmpl	$2, %eax
	je	.L2802
	cmpl	$3, %eax
	je	.L2803
	cmpl	$4, %eax
	jne	.L2738
	movl	$.LC109, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2798:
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
	jmp	.L2749
	.p2align 4,,10
	.p2align 3
.L2799:
	movq	33232(%r10), %rdi
	testq	%rdi, %rdi
	je	.L2759
	movq	33248(%r10), %rsi
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2759
	movq	$0, 33232(%r10)
	movl	$.LC104, %edi
	movq	$0, 33248(%r10)
.L2754:
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2751:
	movq	33232(%r10), %rdi
	testq	%rdi, %rdi
	je	.L2756
	movq	33248(%r10), %rsi
	movl	$11, %eax
	movq	%r12, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L2791
.L2759:
	movl	$.LC104, %edi
	jmp	.L2754
	.p2align 4,,10
	.p2align 3
.L2801:
	movl	$1, 33276(%rdx)
	call	hrdbf_app_top
	jmp	.L2789
.L2794:
	movl	$.LC106, %edi
	call	hrdbf_app_fail
.L2802:
	movl	$.LC107, %edi
	call	hrdbf_app_fail
.L2793:
	movl	$.LC105, %edi
	call	hrdbf_app_fail
.L2800:
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$41568, %rdx, %rdx
	cmpl	$0, hrdbf_wa_tab+33280(%rdx)
	je	.L2759
	cmpl	$3, %eax
	jne	.L2759
	movl	$.LC103, %edi
	jmp	.L2754
.L2796:
	movl	$.LC110, %edi
	call	hrdbf_app_fail
.L2803:
	movl	$.LC108, %edi
	call	hrdbf_app_fail
.L2792:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
.L2797:
	movl	$.LC111, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_order_add, .-hrdbf_app_order_add
	.p2align 4
	.globl	hrdbf_app_order_clear
	.type	hrdbf_app_order_clear, @function
hrdbf_app_order_clear:
	endbr64
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$41568, %rbx, %rsi
	cmpb	$0, hrdbf_wa_tab+40(%rsi)
	je	.L2824
	leaq	hrdbf_wa_tab(%rsi), %rax
	leaq	33192(%rsi), %r12
	movl	33256(%rax), %edx
	leaq	hrdbf_wa_tab+33192(%rsi), %rbp
	testl	%edx, %edx
	je	.L2806
	cmpq	$0, 33224(%rax)
	je	.L2806
	cmpq	$0, 33240(%rax)
	je	.L2806
	addq	$hrdbf_wa_tab+37392, %rsi
	movq	%rbp, %rdi
	call	hrntx_file_flush.part.0
	testl	%eax, %eax
	jne	.L2825
.L2806:
	imulq	$41568, %rbx, %r8
	movq	$0, hrdbf_wa_tab(%r12)
	movq	$0, 8(%rbp)
	movq	$0, 16(%rbp)
	addq	$hrdbf_wa_tab, %r8
	movq	$0, 24(%rbp)
	movq	33224(%r8), %r10
	testq	%r10, %r10
	je	.L2807
	movl	$11, %r9d
	movq	33240(%r8), %rsi
	xorl	%edx, %edx
	movq	%r10, %rdi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2808
	movq	33232(%r8), %rdi
	movq	$0, 33224(%r8)
	movq	$0, 33240(%r8)
	testq	%rdi, %rdi
	je	.L2826
	movq	33248(%r8), %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2814
.L2823:
	movq	$0, 33232(%r8)
	movl	hrdbf_wa_cur(%rip), %ebx
	movq	$0, 33248(%r8)
.L2813:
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
.L2808:
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.L2814
	movq	33248(%r8), %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2814
	movq	$0, 33232(%r8)
	movq	$0, 33248(%r8)
.L2814:
	movl	$.LC88, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2807:
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.L2813
	movq	33248(%r8), %rsi
	movl	$11, %eax
	movq	%r10, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L2823
	jmp	.L2814
	.p2align 4,,10
	.p2align 3
.L2826:
	movl	hrdbf_wa_cur(%rip), %ebx
	jmp	.L2813
.L2825:
	movl	$.LC95, %edi
	call	hrdbf_app_fail
.L2824:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_order_clear, .-hrdbf_app_order_clear
	.p2align 4
	.globl	hrdbf_app_set_found
	.type	hrdbf_app_set_found, @function
hrdbf_app_set_found:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L2829
	xorl	%eax, %eax
	testq	%rdi, %rdi
	setne	%al
	movl	%eax, 33272(%rdx)
	ret
.L2829:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_set_found, .-hrdbf_app_set_found
	.p2align 4
	.globl	hrdbf_app_found
	.type	hrdbf_app_found, @function
hrdbf_app_found:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L2832
	movl	33272(%rdx), %eax
	ret
.L2832:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_found, .-hrdbf_app_found
	.section	.rodata.str1.8
	.align 8
.LC112:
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
	imulq	$41568, %rbp, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L2840
	leaq	hrdbf_wa_tab(%rax), %rbx
	cmpq	$0, 33192(%rbx)
	je	.L2835
	movl	33276(%rbx), %r8d
	testl	%r8d, %r8d
	je	.L2835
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
	movq	%rax, 33264(%rbx)
	movl	12(%rsp), %eax
	movl	%eax, 33272(%rbx)
	call	hrdbf_app_order_sync
	movl	33280(%rbx), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.L2837
	movl	33216(%rbx), %eax
	testl	%eax, %eax
	sete	%al
.L2837:
	imulq	$41568, %rbp, %rbp
	movb	%al, hrdbf_wa_tab+38(%rbp)
	movslq	12(%rsp), %rax
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	ret
.L2835:
	movl	$.LC112, %edi
	call	hrdbf_app_fail
.L2840:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_seek, .-hrdbf_app_seek
	.section	.rodata.str1.8
	.align 8
.LC113:
	.string	"hbc: DBF index seek expects a character key value\n"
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
	imulq	$41568, %rdx, %rcx
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.L2902
	movq	%rdi, %rbx
	movq	%rsi, %rdi
	leaq	hrdbf_wa_tab(%rcx), %rsi
	cmpq	$0, 33192(%rsi)
	je	.L2843
	movl	33276(%rsi), %eax
	testl	%eax, %eax
	je	.L2843
	movzbl	%bl, %eax
	leal	-2(%rax), %esi
	andl	$-3, %esi
	je	.L2903
	testl	%eax, %eax
	je	.L2858
	cmpl	$9, %eax
	je	.L2858
	cmpl	$5, %eax
	je	.L2904
	cmpl	$12, %eax
	je	.L2905
	addq	$hrdbf_wa_tab+33192, %rcx
	cmpl	$17, %eax
	sete	%sil
	cmpl	$11, %eax
	sete	%r8b
	orl	%r8d, %esi
	testq	%rdi, %rdi
	jne	.L2861
	testb	%sil, %sil
	jne	.L2866
.L2861:
	cmpl	$17, %eax
	je	.L2906
	testb	%sil, %sil
	je	.L2866
	imulq	$41568, %rdx, %rax
	movzwl	hrdbf_wa_tab+33222(%rax), %eax
	cmpw	$2045, %ax
	ja	.L2866
	imulq	$2598, %rdx, %rsi
	leaq	4(%rax,%rsi), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+11(%rax), %eax
	cmpb	$64, %al
	je	.L2876
	cmpb	$84, %al
	jne	.L2866
.L2876:
	movq	%rsp, %rbp
	leaq	7(%rsp), %rdx
	movl	$3435973837, %esi
	.p2align 4,,10
	.p2align 3
.L2868:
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
	jne	.L2868
	movq	%r13, %rcx
	movq	%r12, %rdx
	movl	$8, %esi
	movq	%rbp, %rdi
	call	hrdbf_app_seek
	jmp	.L2841
	.p2align 4,,10
	.p2align 3
.L2903:
	testq	%rdi, %rdi
	je	.L2907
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
.L2904:
	testq	%rbx, %rbx
	js	.L2908
.L2851:
	movq	%rdi, %xmm0
	comisd	.LC10(%rip), %xmm0
	movabsq	$9223372036854775807, %rdi
	jbe	.L2901
	.p2align 4,,10
	.p2align 3
.L2858:
	imulq	$41568, %rdx, %rdx
	movzwl	hrdbf_wa_tab+33220(%rdx), %esi
	movq	%rsp, %rdx
	call	hrdbf_app_pad_ll
	movq	%r13, %rcx
	movq	%r12, %rdx
	movq	%rsp, %rdi
	movq	%rax, %rsi
	call	hrdbf_app_seek
.L2841:
	addq	$296, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L2866:
	imulq	$41568, %rdx, %rdx
	movl	24(%rcx), %eax
	movq	%rax, %r8
	leaq	hrdbf_wa_tab(%rdx), %rdi
	movq	%rax, hrdbf_wa_tab+33264(%rdx)
	movl	$0, hrdbf_wa_tab+33272(%rdx)
	call	hrdbf_app_order_sync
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
.L2905:
	movzbl	%bh, %ebx
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rdi, %xmm0
	leal	-1(%rbx), %eax
	testl	%ebx, %ebx
	je	.L2856
	movsd	.LC0(%rip), %xmm1
	.p2align 4,,10
	.p2align 3
.L2857:
	divsd	%xmm1, %xmm0
	subl	$1, %eax
	jnb	.L2857
.L2856:
	comisd	.LC10(%rip), %xmm0
	movabsq	$9223372036854775807, %rdi
	ja	.L2858
.L2901:
	movsd	.LC11(%rip), %xmm1
	addq	$1, %rdi
	comisd	%xmm0, %xmm1
	ja	.L2858
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.L2909
	addsd	.LC12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.L2858
	.p2align 4,,10
	.p2align 3
.L2908:
	movq	(%rdi), %rdi
	jmp	.L2851
	.p2align 4,,10
	.p2align 3
.L2906:
	movq	%rdi, %rax
	movl	%edi, %esi
	movq	%rsp, %rbp
	shrq	$32, %rax
	movl	%eax, %r8d
	orl	%edi, %eax
	je	.L2910
	movq	%rbp, %rdx
	movl	%r8d, %edi
	call	hrntx_ts_key.part.0
.L2865:
	movq	%r13, %rcx
	movq	%r12, %rdx
	movl	$17, %esi
	movq	%rbp, %rdi
	call	hrdbf_app_seek
	jmp	.L2841
	.p2align 4,,10
	.p2align 3
.L2909:
	subsd	.LC12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.L2858
.L2910:
	movq	%rbp, %rax
	leaq	17(%rsp), %rdx
	.p2align 4,,10
	.p2align 3
.L2864:
	movb	$48, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L2864
	jmp	.L2865
.L2843:
	movl	$.LC112, %edi
	call	hrdbf_app_fail
.L2902:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
.L2907:
	movl	$.LC113, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_seek_dyn, .-hrdbf_app_seek_dyn
	.p2align 4
	.globl	hrdbf_app_recno
	.type	hrdbf_app_recno, @function
hrdbf_app_recno:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L2913
	movq	24(%rdx), %rax
	ret
.L2913:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_recno, .-hrdbf_app_recno
	.p2align 4
	.globl	hrdbf_app_valtype_pos
	.type	hrdbf_app_valtype_pos, @function
hrdbf_app_valtype_pos:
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
	je	.L2916
	cmpb	$73, %dl
	jne	.L2919
.L2916:
	movl	$hrdbf_app_vt_n, %r8d
.L2915:
	movq	%r8, %rax
	movl	$1, %edx
	ret
	.p2align 4,,10
	.p2align 3
.L2919:
	movl	$hrdbf_app_vt_t, %r8d
	cmpb	$64, %dl
	je	.L2915
	leaq	4(%rsi,%rax), %r8
	salq	$4, %r8
	addq	$hrdbf_wa_tab+11, %r8
	jmp	.L2915
	.size	hrdbf_app_valtype_pos, .-hrdbf_app_valtype_pos
	.p2align 4
	.globl	hrdbf_app_lastrec
	.type	hrdbf_app_lastrec, @function
hrdbf_app_lastrec:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L2922
	movl	16(%rdx), %eax
	ret
.L2922:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_lastrec, .-hrdbf_app_lastrec
	.p2align 4
	.globl	hrdbf_app_reccount
	.type	hrdbf_app_reccount, @function
hrdbf_app_reccount:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	xorl	%r8d, %r8d
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L2923
	movl	hrdbf_wa_tab+16(%rax), %r8d
.L2923:
	movq	%r8, %rax
	ret
	.size	hrdbf_app_reccount, .-hrdbf_app_reccount
	.p2align 4
	.globl	hrdbf_app_fcount
	.type	hrdbf_app_fcount, @function
hrdbf_app_fcount:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L2928
	movzwl	36(%rdx), %eax
	ret
.L2928:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_fcount, .-hrdbf_app_fcount
	.p2align 4
	.globl	hrdbf_app_goto
	.type	hrdbf_app_goto, @function
hrdbf_app_goto:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rcx
	je	.L2935
	movl	$0, 33272(%rcx)
	testq	%rdi, %rdi
	jle	.L2931
	movl	16(%rcx), %ecx
	xorl	%edx, %edx
	cmpq	%rdi, %rcx
	jb	.L2931
.L2932:
	imulq	$41568, %rax, %rax
	addq	$hrdbf_wa_tab, %rax
	cmpq	$0, 33192(%rax)
	movq	%rdi, 24(%rax)
	movb	%dl, 39(%rax)
	movb	%dl, 38(%rax)
	je	.L2929
	movl	33276(%rax), %eax
	testl	%eax, %eax
	jne	.L2936
.L2929:
	ret
	.p2align 4,,10
	.p2align 3
.L2931:
	imulq	$41568, %rax, %rdx
	movl	hrdbf_wa_tab+16(%rdx), %edi
	movl	$1, %edx
	addq	$1, %rdi
	jmp	.L2932
	.p2align 4,,10
	.p2align 3
.L2936:
	jmp	hrdbf_app_cursor_replant
.L2935:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_goto, .-hrdbf_app_goto
	.p2align 4
	.globl	hrdbf_app_ordselect
	.type	hrdbf_app_ordselect, @function
hrdbf_app_ordselect:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rcx
	je	.L2946
	testq	%rdi, %rdi
	jle	.L2939
	cmpq	$0, 33192(%rcx)
	je	.L2947
	cmpq	$1, %rdi
	jne	.L2939
	movl	$1, 33276(%rcx)
	movq	24(%rcx), %rdi
	jmp	hrdbf_app_cursor_replant
	.p2align 4,,10
	.p2align 3
.L2947:
	movl	41488(%rcx), %edx
	cmpl	$2, %edx
	je	.L2948
	cmpl	$3, %edx
	je	.L2949
	cmpl	$4, %edx
	je	.L2950
.L2939:
	imulq	$41568, %rax, %rax
	movl	$0, hrdbf_wa_tab+33276(%rax)
	ret
.L2946:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
.L2950:
	movl	$.LC109, %edi
	call	hrdbf_app_fail
.L2949:
	movl	$.LC108, %edi
	call	hrdbf_app_fail
.L2948:
	movl	$.LC107, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_ordselect, .-hrdbf_app_ordselect
	.p2align 4
	.globl	hrdbf_app_bof
	.type	hrdbf_app_bof, @function
hrdbf_app_bof:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L2953
	movzbl	38(%rdx), %eax
	ret
.L2953:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_bof, .-hrdbf_app_bof
	.p2align 4
	.globl	hrdbf_app_eof
	.type	hrdbf_app_eof, @function
hrdbf_app_eof:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L2956
	movzbl	39(%rdx), %eax
	ret
.L2956:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_eof, .-hrdbf_app_eof
	.p2align 4
	.globl	hrdbf_app_deleted
	.type	hrdbf_app_deleted, @function
hrdbf_app_deleted:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rcx
	je	.L2961
	movq	24(%rcx), %rdx
	movl	16(%rcx), %esi
	xorl	%r8d, %r8d
	cmpq	%rsi, %rdx
	ja	.L2957
	movzwl	34(%rcx), %esi
	subq	$1, %rdx
	movzwl	32(%rcx), %ecx
	xorl	%r8d, %r8d
	imulq	%rsi, %rdx
	addq	hrdbf_wa_tab(%rax), %rdx
	cmpb	$42, (%rdx,%rcx)
	sete	%r8b
.L2957:
	movq	%r8, %rax
	ret
.L2961:
	movl	$.LC80, %edi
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
	movq	%rdx, %rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.L2964
	movzwl	hrdbf_wa_tab+36(%rdx), %ebx
	movq	%rdi, %r11
	movq	%rsi, %r9
	testl	%ebx, %ebx
	je	.L2966
	imulq	$2598, %rax, %rax
	xorl	%r10d, %r10d
	salq	$4, %rax
	leaq	hrdbf_wa_tab+64(%rax), %rsi
	.p2align 4,,10
	.p2align 3
.L2976:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2967:
	cmpb	$0, (%rsi,%rax)
	je	.L2968
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L2967
.L2968:
	cmpq	%rax, %r9
	je	.L2986
.L2970:
	addl	$1, %r10d
	addq	$16, %rsi
	cmpl	%r10d, %ebx
	jne	.L2976
.L2966:
	movq	%r9, %rsi
	movq	%r11, %rdi
	call	hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.L2986:
	testq	%r9, %r9
	je	.L2971
	xorl	%ecx, %ecx
	jmp	.L2975
	.p2align 4,,10
	.p2align 3
.L2987:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.L2971
.L2975:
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
	je	.L2987
	cmpq	%rcx, %r9
	jne	.L2970
.L2971:
	addq	$8, %rsp
	movq	%rbp, %rsi
	leal	1(%r10), %edi
	popq	%rbx
	popq	%rbp
	jmp	hrdbf_app_get_ord
.L2964:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_get_name, .-hrdbf_app_get_name
	.section	.rodata.str1.8
	.align 8
.LC114:
	.string	"hbc: DBF field write requires a readonly=.F. open\n"
	.align 8
.LC115:
	.string	"hbc: DBF field ordinal outside the open area\n"
	.align 8
.LC116:
	.string	"hbc: DBF memo write requires a writable memo table open\n"
	.align 8
.LC117:
	.string	"hbc: DBF memo write commit failed\n"
	.align 8
.LC118:
	.string	"hbc: DBF field write type mismatch\n"
	.align 8
.LC119:
	.string	"hbc: DBF field write encoding rejected\n"
	.align 8
.LC120:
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
	imulq	$41568, %rbx, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L3101
	leaq	hrdbf_wa_tab(%rax), %r13
	movl	32992(%r13), %eax
	testl	%eax, %eax
	je	.L3102
	movq	%rdi, %r12
	testq	%rdi, %rdi
	jle	.L2991
	movzwl	36(%r13), %eax
	cmpq	%rdi, %rax
	jl	.L2991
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
	je	.L2993
	ja	.L2994
	cmpb	$67, %al
	je	.L2995
	jbe	.L3103
	cmpb	$68, %al
	jne	.L3104
	cmpl	$11, %edi
	je	.L3105
.L3023:
	cmpl	$1, %edi
	jne	.L2999
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_blank
.L3012:
	cmpl	$3, %eax
	je	.L2999
	testl	%eax, %eax
	jne	.L3106
.L3025:
	imulq	$41568, %rbx, %rbx
	movq	%r13, %rdi
	addq	$hrdbf_wa_tab, %rbx
	movq	24(%rbx), %rsi
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.L3107
	cmpq	$0, 33192(%rbx)
	je	.L2988
	movzwl	33222(%rbx), %eax
	addq	$1, %rax
	cmpq	%r12, %rax
	je	.L3108
.L2988:
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L2994:
	cmpb	$77, %al
	je	.L3002
	jbe	.L3109
	cmpb	$78, %al
	je	.L3001
	cmpb	$84, %al
	jne	.L2999
.L2997:
	cmpl	$17, %edi
	je	.L3110
	cmpl	$11, %edi
	jne	.L2999
	movl	%r8d, %edi
	xorl	%edx, %edx
	testl	%r8d, %r8d
	je	.L3021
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
	jbe	.L3111
	movabsq	$737869762948382065, %rdx
	movq	%rcx, %r8
	shrq	$4, %r8
	movq	%r8, %rax
	mulq	%rdx
	leaq	(%rdx,%rdx,4), %rax
	movq	%rdx, %r8
	leaq	-457(%rsi), %rdx
	movabsq	$-3689348814741910323, %rsi
	leaq	(%rax,%rax,4), %rax
	salq	$4, %rax
	subq	%rax, %rcx
	movq	%rdx, %rax
	mulq	%rsi
	shrq	$2, %rdx
.L3052:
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
	movabsq	$2951479051793528259, %rdx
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
.L3021:
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_ts
	jmp	.L3012
	.p2align 4,,10
	.p2align 3
.L3109:
	cmpb	$76, %al
	jne	.L2999
	cmpl	$3, %edi
	jne	.L3023
	imulq	$2598, %rbx, %rax
	leaq	4(%rsi,%rax), %rax
	salq	$4, %rax
	cmpq	$1, %r8
	movzwl	hrdbf_wa_tab+14(%rax), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, 0(%rbp,%rdx)
	jmp	.L3025
	.p2align 4,,10
	.p2align 3
.L3104:
	cmpb	$70, %al
	jne	.L2999
.L3001:
	cmpl	$12, %edi
	je	.L3112
	testl	%edi, %edi
	je	.L3056
	cmpl	$9, %edi
	je	.L3056
	cmpl	$5, %edi
	jne	.L3023
	testq	%rcx, %rcx
	jns	.L3017
	movq	(%r8), %r8
.L3017:
	movq	%r8, %xmm0
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_number_double
	jmp	.L3012
	.p2align 4,,10
	.p2align 3
.L3103:
	cmpb	$64, %al
	je	.L2997
	cmpb	$66, %al
	jne	.L2999
	cmpl	$12, %edi
	je	.L3113
	testl	%edi, %edi
	je	.L3057
	cmpl	$9, %edi
	je	.L3057
	cmpl	$5, %edi
	jne	.L2999
	testq	%rcx, %rcx
	js	.L3114
.L3033:
	imulq	$2598, %rbx, %rax
	leaq	4(%rsi,%rax), %rax
	salq	$4, %rax
	movzwl	hrdbf_wa_tab+14(%rax), %edx
	addq	$hrdbf_wa_tab, %rax
	cmpb	$8, 12(%rax)
	jne	.L2999
	xorl	%eax, %eax
	leaq	0(%rbp,%rdx), %rsi
	.p2align 4,,10
	.p2align 3
.L3034:
	leal	0(,%rax,8), %ecx
	movq	%r8, %rdx
	shrq	%cl, %rdx
	movb	%dl, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L3034
	jmp	.L3025
	.p2align 4,,10
	.p2align 3
.L3108:
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	jmp	hrdbf_app_rebuild_index
	.p2align 4,,10
	.p2align 3
.L3002:
	leal	-2(%rdi), %eax
	andl	$-3, %eax
	jne	.L3044
	movq	-8(%r8), %rdx
	testq	%rdx, %rdx
	je	.L3096
	cmpb	$0, 33024(%r13)
	je	.L3047
	leaq	12(%rsp), %rcx
	movq	%r8, %rsi
	movq	%r13, %rdi
	call	hrdbf_file_write_memo.part.0
	cmpl	$6, %eax
	je	.L3047
	testl	%eax, %eax
	jne	.L3115
	movl	12(%rsp), %edx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_memo_ptr
	jmp	.L3012
	.p2align 4,,10
	.p2align 3
.L3044:
	cmpl	$1, %edi
	jne	.L2999
	xorl	%edx, %edx
.L3096:
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_memo_ptr
	jmp	.L3012
	.p2align 4,,10
	.p2align 3
.L2993:
	cmpb	$8, 12(%r14)
	je	.L3116
	cmpl	$12, %edi
	je	.L3117
	testl	%edi, %edi
	je	.L3059
	cmpl	$9, %edi
	je	.L3059
	cmpl	$5, %edi
	jne	.L2999
	testq	%rcx, %rcx
	jns	.L3043
	movq	(%r8), %r8
.L3043:
	movq	%r8, %xmm0
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_int32_double
	jmp	.L3012
	.p2align 4,,10
	.p2align 3
.L2995:
	leal	-2(%rdi), %eax
	andl	$-3, %eax
	jne	.L3023
	movzbl	12(%r14), %edx
	movq	-8(%r8), %rax
	movzwl	14(%r14), %ecx
	addq	%rbp, %rcx
	cmpq	%rax, %rdx
	cmovbe	%rdx, %rax
	testq	%rax, %rax
	je	.L3006
	movq	%rcx, %rdi
	leaq	(%r8,%rax), %r9
	subq	%r8, %rdi
	.p2align 4,,10
	.p2align 3
.L3007:
	movzbl	(%r8), %edx
	movb	%dl, (%rdi,%r8)
	addq	$1, %r8
	cmpq	%r8, %r9
	jne	.L3007
	imulq	$2598, %rbx, %rdx
	leaq	4(%rsi,%rdx), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+12(%rdx), %edx
.L3006:
	cmpq	%rax, %rdx
	jbe	.L3025
	imulq	$2598, %rbx, %rdx
	leaq	4(%rsi,%rdx), %rsi
	salq	$4, %rsi
	addq	$hrdbf_wa_tab, %rsi
	.p2align 4,,10
	.p2align 3
.L3009:
	movb	$32, (%rcx,%rax)
	movzbl	12(%rsi), %edx
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.L3009
	jmp	.L3025
	.p2align 4,,10
	.p2align 3
.L3113:
	pxor	%xmm0, %xmm0
	movzbl	%ch, %ecx
	cvtsi2sdq	%r8, %xmm0
	leal	-1(%rcx), %eax
	testl	%ecx, %ecx
	je	.L3027
	movsd	.LC0(%rip), %xmm1
	.p2align 4,,10
	.p2align 3
.L3028:
	divsd	%xmm1, %xmm0
	subl	$1, %eax
	jnb	.L3028
.L3027:
	imulq	$2598, %rbx, %rax
	leaq	4(%rsi,%rax), %rax
	salq	$4, %rax
	movzwl	hrdbf_wa_tab+14(%rax), %edx
	addq	$hrdbf_wa_tab, %rax
	cmpb	$8, 12(%rax)
	jne	.L2999
	movzwl	%dx, %ecx
	movq	%xmm0, %rax
	xorl	%edx, %edx
	leaq	0(%rbp,%rcx), %rsi
	.p2align 4,,10
	.p2align 3
.L3029:
	leal	0(,%rdx,8), %ecx
	movq	%rax, %rdi
	shrq	%cl, %rdi
	movb	%dil, (%rsi,%rdx)
	addq	$1, %rdx
	cmpq	$8, %rdx
	jne	.L3029
	jmp	.L3025
	.p2align 4,,10
	.p2align 3
.L3111:
	movabsq	$737869762948382065, %rdx
	subq	$1, %rcx
	movq	%rcx, %r8
	shrq	$4, %r8
	movq	%r8, %rax
	mulq	%rdx
	leaq	(%rdx,%rdx,4), %rax
	movq	%rdx, %r8
	leaq	1379(%rsi), %rdx
	movabsq	$-3689348814741910323, %rsi
	leaq	(%rax,%rax,4), %rax
	salq	$4, %rax
	subq	%rax, %rcx
	movq	%rdx, %rax
	mulq	%rsi
	shrq	$2, %rdx
	jmp	.L3052
	.p2align 4,,10
	.p2align 3
.L3112:
	movzbl	%ch, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_number_scaled
	jmp	.L3012
	.p2align 4,,10
	.p2align 3
.L3105:
	movl	%r8d, %edx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_date
	jmp	.L3012
	.p2align 4,,10
	.p2align 3
.L3110:
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_ts
	jmp	.L3012
	.p2align 4,,10
	.p2align 3
.L3114:
	movq	(%r8), %r8
	jmp	.L3033
	.p2align 4,,10
	.p2align 3
.L3059:
	xorl	%ecx, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_int32_scaled
	jmp	.L3012
	.p2align 4,,10
	.p2align 3
.L3116:
	cmpl	$12, %edi
	je	.L3118
	testl	%edi, %edi
	je	.L3058
	cmpl	$9, %edi
	je	.L3058
	cmpl	$5, %edi
	jne	.L2999
	testq	%rcx, %rcx
	jns	.L3039
	movq	(%r8), %r8
.L3039:
	movq	%r8, %xmm0
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_int64_double
	jmp	.L3012
	.p2align 4,,10
	.p2align 3
.L3056:
	xorl	%ecx, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_number_scaled
	jmp	.L3012
	.p2align 4,,10
	.p2align 3
.L3057:
	imulq	$2598, %rbx, %rax
	leaq	4(%rsi,%rax), %rax
	salq	$4, %rax
	movzwl	hrdbf_wa_tab+14(%rax), %edx
	addq	$hrdbf_wa_tab, %rax
	cmpb	$8, 12(%rax)
	jne	.L2999
	pxor	%xmm2, %xmm2
	xorl	%eax, %eax
	leaq	0(%rbp,%rdx), %rsi
	cvtsi2sdq	%r8, %xmm2
	movq	%xmm2, %rdi
	.p2align 4,,10
	.p2align 3
.L3032:
	leal	0(,%rax,8), %ecx
	movq	%rdi, %rdx
	shrq	%cl, %rdx
	movb	%dl, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L3032
	jmp	.L3025
	.p2align 4,,10
	.p2align 3
.L3117:
	movzbl	%ch, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_int32_scaled
	jmp	.L3012
	.p2align 4,,10
	.p2align 3
.L3058:
	xorl	%ecx, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_int64_scaled
	jmp	.L3012
.L3118:
	movzbl	%ch, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_int64_scaled
	jmp	.L3012
.L3047:
	movl	$.LC116, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2999:
	movl	$.LC118, %edi
	call	hrdbf_app_fail
.L2991:
	movl	$.LC115, %edi
	call	hrdbf_app_fail
.L3107:
	movl	$.LC120, %edi
	call	hrdbf_app_fail
.L3102:
	movl	$.LC114, %edi
	call	hrdbf_app_fail
.L3101:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
.L3106:
	movl	$.LC119, %edi
	call	hrdbf_app_fail
.L3115:
	movl	$.LC117, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_fieldput, .-hrdbf_app_fieldput
	.section	.rodata.str1.8
	.align 8
.LC121:
	.string	"hbc: DBF delete/recall requires a readonly=.F. open\n"
	.align 8
.LC122:
	.string	"hbc: DBF delete commit failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_delete
	.type	hrdbf_app_delete, @function
hrdbf_app_delete:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdi
	je	.L3126
	movl	32992(%rdi), %eax
	testl	%eax, %eax
	je	.L3127
	movq	24(%rdi), %rax
	movl	16(%rdi), %edx
	cmpq	%rdx, %rax
	jbe	.L3128
.L3119:
	ret
	.p2align 4,,10
	.p2align 3
.L3128:
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	32960(%rdi), %rax
	movb	$42, (%rax,%rdx)
	movq	24(%rdi), %rsi
	call	hrdbf_file_write_record
	testl	%eax, %eax
	je	.L3119
	movl	$.LC122, %edi
	call	hrdbf_app_fail
.L3127:
	movl	$.LC121, %edi
	call	hrdbf_app_fail
.L3126:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_delete, .-hrdbf_app_delete
	.section	.rodata.str1.8
	.align 8
.LC123:
	.string	"hbc: DBF recall commit failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_recall
	.type	hrdbf_app_recall, @function
hrdbf_app_recall:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdi
	je	.L3136
	movl	32992(%rdi), %eax
	testl	%eax, %eax
	je	.L3137
	movq	24(%rdi), %rax
	movl	16(%rdi), %edx
	cmpq	%rdx, %rax
	jbe	.L3138
.L3129:
	ret
	.p2align 4,,10
	.p2align 3
.L3138:
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	32960(%rdi), %rax
	movb	$32, (%rax,%rdx)
	movq	24(%rdi), %rsi
	call	hrdbf_file_write_record
	testl	%eax, %eax
	je	.L3129
	movl	$.LC123, %edi
	call	hrdbf_app_fail
.L3137:
	movl	$.LC121, %edi
	call	hrdbf_app_fail
.L3136:
	movl	$.LC80, %edi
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
	movl	hrdbf_wa_cur(%rip), %eax
	pushq	%r12
	movq	%rcx, %r12
	pushq	%rbp
	imulq	$41568, %rax, %rcx
	pushq	%rbx
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.L3164
	movq	%rdx, %rbp
	leaq	hrdbf_wa_tab(%rcx), %rdx
	movl	32992(%rdx), %ecx
	testl	%ecx, %ecx
	je	.L3142
	movzwl	36(%rdx), %ebx
	movq	%rdi, %r11
	movq	%rsi, %r9
	testl	%ebx, %ebx
	je	.L3144
	imulq	$2598, %rax, %rax
	xorl	%r10d, %r10d
	salq	$4, %rax
	leaq	hrdbf_wa_tab+64(%rax), %rsi
	.p2align 4,,10
	.p2align 3
.L3154:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L3145:
	cmpb	$0, (%rsi,%rax)
	je	.L3146
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L3145
.L3146:
	cmpq	%rax, %r9
	je	.L3165
.L3148:
	addl	$1, %r10d
	addq	$16, %rsi
	cmpl	%r10d, %ebx
	jne	.L3154
.L3144:
	movq	%r9, %rsi
	movq	%r11, %rdi
	call	hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.L3165:
	testq	%r9, %r9
	je	.L3149
	xorl	%ecx, %ecx
	jmp	.L3153
	.p2align 4,,10
	.p2align 3
.L3166:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.L3149
.L3153:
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
	je	.L3166
	cmpq	%rcx, %r9
	jne	.L3148
.L3149:
	popq	%rbx
	movq	%r12, %rdx
	leal	1(%r10), %edi
	movq	%rbp, %rsi
	popq	%rbp
	popq	%r12
	jmp	hrdbf_app_fieldput
.L3142:
	movl	$.LC114, %edi
	call	hrdbf_app_fail
.L3164:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_set_name, .-hrdbf_app_set_name
	.section	.rodata.str1.1
.LC124:
	.string	"hbc: DBF append failed\n"
	.section	.rodata.str1.8
	.align 8
.LC125:
	.string	"hbc: DBF append blank fill failed\n"
	.align 8
.LC126:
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
	movl	hrdbf_wa_cur(%rip), %r12d
	imulq	$41568, %r12, %rbx
	cmpb	$0, hrdbf_wa_tab+40(%rbx)
	je	.L3187
	leaq	hrdbf_wa_tab(%rbx), %rbp
	movl	32992(%rbp), %eax
	testl	%eax, %eax
	je	.L3188
	cmpb	$0, 33008(%rbp)
	je	.L3171
	leaq	12(%rsp), %rsi
	movq	%rbp, %rdi
	call	hrdbf_file_append.part.0
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.L3171
	movl	12(%rsp), %r13d
	movzwl	34(%rbp), %eax
	leal	-1(%r13), %edi
	imulq	%rax, %rdi
	movzwl	32(%rbp), %eax
	addq	%rax, %rdi
	addq	32960(%rbp), %rdi
	cmpw	$0, 36(%rbp)
	je	.L3177
	imulq	$2598, %r12, %rax
	salq	$4, %rax
	leaq	hrdbf_wa_tab+64(%rax), %r9
	.p2align 4,,10
	.p2align 3
.L3176:
	movq	%r9, %rsi
	call	hrdbf_write_blank
	testl	%eax, %eax
	je	.L3175
	cmpl	$3, %eax
	jne	.L3189
.L3175:
	movzwl	hrdbf_wa_tab+36(%rbx), %eax
	addl	$1, %r8d
	addq	$16, %r9
	cmpl	%r8d, %eax
	ja	.L3176
.L3177:
	movq	%r13, %rsi
	movq	%rbp, %rdi
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.L3190
	imulq	$41568, %r12, %r12
	movl	$0, hrdbf_wa_tab+33272(%r12)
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
.L3171:
	movl	$.LC124, %edi
	call	hrdbf_app_fail
.L3189:
	movl	$.LC125, %edi
	call	hrdbf_app_fail
.L3190:
	movl	$.LC126, %edi
	call	hrdbf_app_fail
.L3188:
	movl	$.LC114, %edi
	call	hrdbf_app_fail
.L3187:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_append, .-hrdbf_app_append
	.section	.rodata.str1.8
	.align 8
.LC127:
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
	jne	.L3194
	movq	8(%rsp), %rax
	addq	$24, %rsp
	ret
.L3194:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_render, .-hrdbf_app_render
	.section	.rodata.str1.8
	.align 8
.LC128:
	.string	"hbc: DBF decimal numeric cannot enter I64 operation\n"
	.align 8
.LC129:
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
	jne	.L3196
	movzbl	%r9b, %eax
	cmpb	$12, %r9b
	je	.L3212
	testl	%eax, %eax
	je	.L3204
	cmpl	$9, %eax
	jne	.L3200
.L3204:
	movq	%r10, %rax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L3212:
	testl	$65280, %r9d
	je	.L3204
.L3199:
	movl	$.LC128, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L3196:
	cmpl	$2, %eax
	je	.L3199
.L3200:
	movl	$.LC129, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_integer, .-hrdbf_app_integer
	.section	.rodata.str1.8
	.align 8
.LC130:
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
	jne	.L3216
	movslq	12(%rsp), %rax
	addq	$24, %rsp
	ret
.L3216:
	movl	$.LC130, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_equal, .-hrdbf_app_equal
	.section	.rodata.str1.8
	.align 8
.LC131:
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
	jne	.L3218
	cmpb	$11, %dl
	je	.L3225
.L3218:
	leaq	24(%rsp), %r8
	movq	%r9, %rsi
	call	hrv_compare
	testl	%eax, %eax
	jne	.L3226
	movq	24(%rsp), %rax
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L3225:
	movq	%rcx, 8(%rsp)
	movq	%rdx, (%rsp)
	call	hrv_validate
	movq	(%rsp), %rdx
	movq	8(%rsp), %rcx
	testl	%eax, %eax
	jne	.L3220
	movq	%rdx, %rdi
	movq	%rcx, %rsi
	movq	%rcx, (%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L3220
	movq	(%rsp), %rcx
	xorl	%eax, %eax
	movq	$-1, %rdx
	cmpq	%rcx, %r9
	seta	%al
	cmovb	%rdx, %rax
	addq	$40, %rsp
	ret
.L3226:
	movl	$.LC130, %edi
	call	hrdbf_app_fail
.L3220:
	movl	$.LC131, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_compare, .-hrdbf_app_compare
	.section	.rodata.str1.8
	.align 8
.LC132:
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
	jne	.L3228
	movq	-8(%rsi), %rdx
	testq	%rdx, %rdx
	je	.L3236
	movabsq	$-4294977025, %rcx
	addq	%rsi, %rdx
	jmp	.L3230
	.p2align 4,,10
	.p2align 3
.L3247:
	btq	%rax, %rcx
	jc	.L3240
	addq	$1, %rsi
	cmpq	%rsi, %rdx
	je	.L3236
.L3230:
	movzbl	(%rsi), %eax
	cmpb	$32, %al
	jbe	.L3247
.L3240:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L3228:
	cmpl	$8, %eax
	je	.L3248
	cmpl	$5, %eax
	je	.L3249
	cmpl	$7, %eax
	je	.L3240
	subq	$24, %rsp
	leaq	12(%rsp), %rdx
	call	hrv_empty
	testl	%eax, %eax
	jne	.L3250
	movslq	12(%rsp), %rax
	addq	$24, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L3236:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L3248:
	movl	$1, %eax
	testq	%rsi, %rsi
	je	.L3244
	xorl	%eax, %eax
	cmpq	$0, -8(%rsi)
	sete	%al
	ret
.L3244:
	ret
	.p2align 4,,10
	.p2align 3
.L3249:
	testq	%rdi, %rdi
	js	.L3251
.L3234:
	movq	%rsi, %xmm0
	xorl	%eax, %eax
	movl	$0, %edx
	ucomisd	.LC9(%rip), %xmm0
	setnp	%al
	cmovne	%rdx, %rax
	ret
.L3251:
	movq	(%rsi), %rsi
	jmp	.L3234
.L3250:
	movl	$.LC132, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_empty, .-hrdbf_app_empty
	.section	.rodata.str1.8
	.align 8
.LC133:
	.string	"hbc: DBF arithmetic division by zero\n"
	.align 8
.LC134:
	.string	"hbc: DBF arithmetic on a NIL or non-numeric operand\n"
	.section	.rodata.str1.1
.LC135:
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
	je	.L3257
	cmpl	$1, %eax
	je	.L3258
	testl	%eax, %eax
	jne	.L3259
	movq	(%rsp), %rax
	movq	8(%rsp), %rdx
	addq	$24, %rsp
	ret
.L3257:
	movl	$.LC133, %edi
	call	hrdbf_app_fail
.L3259:
	movl	$.LC135, %edi
	call	hrdbf_app_fail
.L3258:
	movl	$.LC134, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_arith, .-hrdbf_app_arith
	.section	.rodata.str1.8
	.align 8
.LC136:
	.string	"hbc: DBF-active dynamic scalar consumer is outside the admitted subset\n"
	.text
	.p2align 4
	.globl	hrdbf_app_unsupported
	.type	hrdbf_app_unsupported, @function
hrdbf_app_unsupported:
	endbr64
	movl	$.LC136, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_unsupported, .-hrdbf_app_unsupported
	.p2align 4
	.globl	hrdbf_app_fieldpos
	.type	hrdbf_app_fieldpos, @function
hrdbf_app_fieldpos:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.L3275
	pushq	%rbp
	movzwl	hrdbf_wa_tab+36(%rdx), %ebp
	pushq	%rbx
	testl	%ebp, %ebp
	je	.L3276
	imulq	$2598, %rax, %rax
	movq	%rdi, %r11
	movq	%rsi, %rbx
	xorl	%r10d, %r10d
	salq	$4, %rax
	leaq	hrdbf_wa_tab+64(%rax), %rdi
	.p2align 4,,10
	.p2align 3
.L3274:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L3263:
	cmpb	$0, (%rdi,%rax)
	je	.L3283
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L3263
	cmpq	$11, %rbx
	je	.L3267
.L3266:
	addl	$1, %r10d
	addq	$16, %rdi
	cmpl	%r10d, %ebp
	jne	.L3274
.L3276:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L3283:
	cmpq	%rax, %rbx
	jne	.L3266
	testq	%rbx, %rbx
	je	.L3273
.L3267:
	xorl	%esi, %esi
	jmp	.L3268
	.p2align 4,,10
	.p2align 3
.L3272:
	addq	$1, %rsi
	cmpq	%rsi, %rax
	jbe	.L3269
.L3268:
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
	je	.L3272
.L3269:
	cmpq	%rsi, %rax
	jne	.L3266
.L3273:
	leal	1(%r10), %eax
	popq	%rbx
	popq	%rbp
	ret
.L3275:
	movq	$-1, %rax
	ret
	.size	hrdbf_app_fieldpos, .-hrdbf_app_fieldpos
	.section	.rodata.str1.8
	.align 8
.LC137:
	.string	"unsupported table version or header flags"
	.section	.rodata.str1.1
.LC138:
	.string	"unsupported field type"
	.section	.rodata.str1.8
	.align 8
.LC139:
	.string	"size or field-count limit exceeded"
	.section	.rodata.str1.1
.LC140:
	.string	"record content invalid"
.LC141:
	.string	"I/O error"
.LC142:
	.string	"out of memory"
	.section	.rodata
	.align 32
	.type	CSWTCH.776, @object
	.size	CSWTCH.776, 56
CSWTCH.776:
	.quad	.LC137
	.quad	.LC138
	.quad	.LC139
	.quad	.LC140
	.quad	.LC85
	.quad	.LC141
	.quad	.LC142
	.align 32
	.type	CSWTCH.735, @object
	.size	CSWTCH.735, 84
CSWTCH.735:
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
	.type	CSWTCH.732, @object
	.size	CSWTCH.732, 40
CSWTCH.732:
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
.LC143:
	.string	"ok"
	.section	.rodata.str1.8
	.align 8
.LC144:
	.string	"DBF value type outside admitted operation"
	.align 8
.LC145:
	.string	"DBF decimal numeric cannot enter I64 operation"
	.align 8
.LC146:
	.string	"DBF value output buffer too short"
	.align 8
.LC147:
	.string	"DBF value tag or metadata invalid"
	.align 8
.LC148:
	.string	"DBF arithmetic division by zero"
	.section	.rodata
	.align 32
	.type	CSWTCH.723, @object
	.size	CSWTCH.723, 48
CSWTCH.723:
	.quad	.LC143
	.quad	.LC144
	.quad	.LC145
	.quad	.LC146
	.quad	.LC147
	.quad	.LC148
	.align 16
	.type	CSWTCH.696, @object
	.size	CSWTCH.696, 18
CSWTCH.696:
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
	.comm	hrdbf_wa_tab,332544,32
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
.LC68:
	.long	0
	.long	1138753536
	.align 8
.LC69:
	.long	0
	.long	-1008730112
	.align 8
.LC70:
	.long	0
	.long	-1075838976
	.align 8
.LC71:
	.long	-4194304
	.long	1105199103
	.align 8
.LC72:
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
