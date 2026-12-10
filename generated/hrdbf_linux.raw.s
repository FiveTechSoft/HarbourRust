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
	.type	hrdbf_app_create_new, @function
hrdbf_app_create_new:
	pushq	%r12
	movq	%rdx, %r10
	movl	$2, %r9d
	movl	$438, %edx
	pushq	%rbp
	movq	%rsi, %rbp
	movl	$524481, %esi
	pushq	%rbx
	movq	%rdi, %rbx
	.p2align 4,,10
	.p2align 3
.L220:
	movq	%r9, %rax
	movq	%rbx, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.L220
	xorl	%r9d, %r9d
	testq	%rax, %rax
	js	.L219
	xorl	%r9d, %r9d
	testq	%r10, %r10
	je	.L222
	movl	$1, %r12d
	.p2align 4,,10
	.p2align 3
.L224:
	movq	%r10, %rdx
	leaq	0(%rbp,%r9), %rsi
	movq	%r12, %rax
	movq	%r8, %rdi
	subq	%r9, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L223
	testq	%rax, %rax
	jle	.L222
	addq	%rax, %r9
.L223:
	cmpq	%r9, %r10
	ja	.L224
.L222:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	%r9, %r10
	jne	.L229
	movl	$1, %r9d
	testq	%rax, %rax
	jns	.L219
.L229:
	xorl	%edx, %edx
	movl	$87, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	sarq	$63, %rax
	movq	%rax, %r9
.L219:
	popq	%rbx
	movl	%r9d, %eax
	popq	%rbp
	popq	%r12
	ret
	.size	hrdbf_app_create_new, .-hrdbf_app_create_new
	.p2align 4
	.type	hrdbf_app_order_sync, @function
hrdbf_app_order_sync:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rdx
	addq	$hrdbf_wa_tab, %rdx
	movq	33272(%rdx), %rcx
	movl	33216(%rdx), %esi
	cmpq	%rsi, %rcx
	jnb	.L241
	movq	33208(%rdx), %rdx
	movl	(%rdx,%rcx,8), %edx
.L242:
	imulq	$41576, %rax, %rax
	movq	%rdx, hrdbf_wa_tab+24(%rax)
	addq	$hrdbf_wa_tab, %rax
	cmpq	%rsi, %rcx
	setnb	39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L241:
	movl	16(%rdx), %edx
	addq	$1, %rdx
	jmp	.L242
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
	js	.L262
	jne	.L245
	movb	$48, (%rsp)
	movl	$1, %ecx
	subq	$1, %r9
	je	.L247
.L246:
	leaq	(%r8,%rsi), %rax
	leaq	(%rax,%r9), %rdx
	.p2align 4,,10
	.p2align 3
.L251:
	movb	$48, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L251
	addq	%rsi, %r9
.L247:
	movq	%rsp, %rdi
	leaq	-1(%rsp,%rcx), %rax
	leaq	(%r8,%r9), %rdx
	.p2align 4,,10
	.p2align 3
.L252:
	movzbl	(%rax), %esi
	addq	$1, %rdx
	movb	%sil, -1(%rdx)
	movq	%rax, %rsi
	subq	$1, %rax
	cmpq	%rsi, %rdi
	jne	.L252
	addq	$32, %rsp
	leaq	(%rcx,%r9), %rax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L262:
	negq	%rsi
.L245:
	movabsq	$-3689348814741910323, %rbx
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L248:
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
	ja	.L248
	testq	%r11, %r11
	jns	.L254
	movb	$45, (%r8)
	addq	$2, %r10
	movl	$1, %esi
.L249:
	subq	%r10, %r9
	jne	.L246
	movq	%rsi, %r9
	jmp	.L247
.L254:
	movq	%rcx, %r10
	xorl	%esi, %esi
	jmp	.L249
	.size	hrdbf_app_pad_ll, .-hrdbf_app_pad_ll
	.p2align 4
	.type	hrdbf_app_cursor_replant, @function
hrdbf_app_cursor_replant:
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$41576, %r8, %rax
	movl	hrdbf_wa_tab+33216(%rax), %ecx
	addq	$hrdbf_wa_tab, %rax
	testl	%ecx, %ecx
	je	.L267
	movq	33208(%rax), %rsi
	xorl	%eax, %eax
	jmp	.L266
	.p2align 4,,10
	.p2align 3
.L269:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.L265
.L266:
	movl	(%rsi,%rax,8), %edx
	cmpq	%rdi, %rdx
	jne	.L269
.L265:
	imulq	$41576, %r8, %r8
	movq	%rax, hrdbf_wa_tab+33272(%r8)
	ret
.L267:
	xorl	%eax, %eax
	jmp	.L265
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
	ja	.L271
	addq	$3, %rsi
.L272:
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
.L271:
	subq	$9, %rsi
	cmpq	$3, %rsi
	adcq	$0, %rdi
	jmp	.L272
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
	ja	.L278
	movl	%esi, %ebx
	testl	%esi, %esi
	je	.L278
	testl	$1023, %esi
	jne	.L278
	movq	8(%rax), %rax
	movq	%rdi, %rbp
	movl	%esi, %edi
	subq	$1024, %rax
	cmpq	%rax, %rdi
	ja	.L278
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
	jne	.L278
	orl	%edx, %ecx
	leaq	(%r12,%rdi), %r14
	movb	%cl, (%rax)
	movzwl	(%r14), %r13d
	movzwl	32(%rbp), %eax
	cmpw	%r13w, %ax
	jb	.L278
	testw	%r13w, %r13w
	jne	.L323
	testl	%esi, %esi
	je	.L323
	.p2align 4,,10
	.p2align 3
.L278:
	movl	$1, %eax
.L274:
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
.L323:
	leal	4(%rax,%rax), %eax
	xorl	%r11d, %r11d
	leaq	4(%r14), %r15
	movl	%eax, (%rsp)
.L283:
	movzwl	%r11w, %eax
	movzwl	2(%r14,%rax,2), %r8d
	movq	%r8, %rax
	cmpl	(%rsp), %r8d
	jl	.L278
	movzwl	34(%rbp), %edx
	addq	%rdx, %rax
	movq	%rdx, %rdi
	cmpq	$1024, %rax
	ja	.L278
	testw	%r11w, %r11w
	je	.L280
	leal	-1(%r11), %edx
	leaq	2(%r14), %rax
	movzwl	%dx, %edx
	leal	(%r8,%rdi), %r10d
	leaq	(%r15,%rdx,2), %r9
	.p2align 4,,10
	.p2align 3
.L282:
	movzwl	(%rax), %edx
	leal	(%rdx,%rdi), %ecx
	cmpl	%ecx, %r8d
	jge	.L281
	cmpl	%r10d, %edx
	jl	.L278
.L281:
	addq	$2, %rax
	cmpq	%r9, %rax
	jne	.L282
.L280:
	addl	$1, %r11d
	cmpw	%r11w, %r13w
	jnb	.L283
	movzwl	2(%r14), %eax
	movl	(%r14,%rax), %r15d
	testl	%r15d, %r15d
	jne	.L284
	movl	40(%rbp), %eax
	testl	%eax, %eax
	js	.L357
	cmpl	%esi, %eax
	jne	.L278
.L284:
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
.L312:
	movzwl	2(%r13), %ecx
	movl	(%r14,%rcx), %esi
	movq	%rcx, %r9
	testl	%esi, %esi
	setne	%al
	cmpb	19(%rsp), %al
	jne	.L278
	testl	%r15d, %r15d
	jne	.L286
.L289:
	cmpq	%r13, (%rsp)
	je	.L287
	movl	4(%r14,%rcx), %r8d
	testl	%r8d, %r8d
	je	.L296
	movq	8(%rbp), %rax
	movl	16(%rax), %eax
	cmpl	%r8d, %eax
	jb	.L296
	cmpl	36(%rbp), %eax
	jbe	.L296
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
	jne	.L296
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
	jne	.L358
	movzwl	28(%rsi), %edi
	testq	%rdi, %rdi
	je	.L301
	xorl	%eax, %eax
	leaq	(%r12,%r10), %rdx
	jmp	.L302
.L360:
	addq	$1, %rax
	cmpq	%rax, %rdi
	je	.L359
.L302:
	movzbl	(%rcx,%rax), %r11d
	cmpb	%r11b, (%rdx,%rax)
	je	.L360
.L296:
	movl	$4, %eax
	jmp	.L274
.L286:
	movl	20(%rsp), %edx
	movq	%rbp, %rdi
	movl	%ecx, 32(%rsp)
	movq	%rcx, 24(%rsp)
	call	nxvisit
	movq	24(%rsp), %rcx
	movl	32(%rsp), %r9d
	testl	%eax, %eax
	je	.L289
	jmp	.L274
	.p2align 4,,10
	.p2align 3
.L358:
	movl	(%rcx), %edi
	movl	4(%rcx), %esi
	movl	%edi, %eax
	orl	%esi, %eax
	je	.L361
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
.L295:
	xorl	%eax, %eax
	leaq	(%r12,%r10), %rdx
.L297:
	movzbl	(%rcx,%rax), %esi
	cmpb	%sil, (%rdx,%rax)
	jne	.L296
	addq	$1, %rax
	cmpq	$17, %rax
	jne	.L297
	movq	0(%rbp), %rsi
	movl	36(%rbp), %ecx
	movq	16(%rsi), %rax
	testl	%ecx, %ecx
	jne	.L362
.L300:
	movq	16(%rsi), %rax
	movl	%ecx, %edx
	addl	$1, %ecx
	addq	$2, %r13
	leaq	(%rax,%rdx,8), %rax
	movl	%r8d, (%rax)
	movl	%r9d, 4(%rax)
	movl	%ecx, 36(%rbp)
	cmpq	%r13, 8(%rsp)
	jne	.L312
.L287:
	xorl	%eax, %eax
	jmp	.L274
.L357:
	movl	%esi, 40(%rbp)
	jmp	.L284
.L359:
	movl	36(%rbp), %ecx
	movq	16(%rsi), %rdi
	testl	%ecx, %ecx
	je	.L300
	leal	-1(%rcx), %r10d
	leaq	(%rdi,%r10,8), %rdi
	movl	(%rdi), %r10d
	movl	4(%rdi), %r11d
.L317:
	movq	%rax, 24(%rsp)
	xorl	%edi, %edi
	addq	%r12, %r11
	jmp	.L307
.L305:
	addq	$1, %rdi
	cmpq	24(%rsp), %rdi
	jnb	.L363
.L307:
	movzbl	(%rdx,%rdi), %eax
	cmpb	%al, (%r11,%rdi)
	je	.L305
	sbbl	%eax, %eax
	orl	$1, %eax
	cmpl	$0, 48(%rbp)
	jns	.L314
	xorl	%edx, %edx
	testl	%eax, %eax
	setg	%dl
	movl	%edx, 48(%rbp)
.L314:
	cmpl	$0, 48(%rbp)
	jle	.L309
	cmpl	$-1, %eax
	je	.L278
.L315:
	testb	$1, %al
	jne	.L300
	cmpl	%r10d, %r8d
	ja	.L300
	jmp	.L278
.L361:
	leaq	48(%rsp), %rcx
	leaq	65(%rsp), %rdx
	movq	%rcx, %rax
.L294:
	movb	$48, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L294
	jmp	.L295
.L362:
	leal	-1(%rcx), %edi
	leaq	(%rax,%rdi,8), %rdi
	movzwl	28(%rsi), %eax
	movl	(%rdi), %r10d
	movl	4(%rdi), %r11d
	movl	48(%rbp), %edi
	testq	%rax, %rax
	jne	.L317
.L304:
	xorl	%eax, %eax
	testl	%edi, %edi
	jg	.L315
.L316:
	cmpl	%r10d, %r8d
	ja	.L300
	testl	%eax, %eax
	jne	.L300
	jmp	.L278
.L363:
	xorl	%eax, %eax
	cmpl	$0, 48(%rbp)
	jg	.L315
	jmp	.L316
.L301:
	movl	36(%rbp), %ecx
	movq	16(%rsi), %rax
	testl	%ecx, %ecx
	je	.L300
	leal	-1(%rcx), %edx
	movl	48(%rbp), %edi
	movl	(%rax,%rdx,8), %r10d
	jmp	.L304
.L309:
	cmpl	$1, %eax
	jne	.L316
	jmp	.L278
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
	ja	.L364
	movq	%rsi, %rax
	testq	%rsi, %rsi
	je	.L364
	testl	$1023, %edx
	jne	.L364
	testq	%rbp, %rbp
	je	.L364
	cmpb	$0, 40(%rbp)
	je	.L364
	cmpw	$6, (%rsi)
	movl	$2, %r10d
	jne	.L364
	cmpw	$0, 16(%rsi)
	jne	.L364
	cmpw	$1, 280(%rsi)
	ja	.L364
	movq	%rdi, %rbx
	movq	$-2, %rcx
	jmp	.L367
	.p2align 4,,10
	.p2align 3
.L366:
	addq	$1, %rcx
	cmpq	$744, %rcx
	je	.L443
.L367:
	leaq	-258(%rcx), %rsi
	cmpq	$11, %rsi
	jbe	.L366
	cmpq	$1, %rcx
	jbe	.L366
	cmpb	$0, 280(%rax,%rcx)
	je	.L366
.L409:
	movl	$2, %r10d
.L364:
	addq	$88, %rsp
	movl	%r10d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L443:
	movzwl	14(%rax), %r15d
	movl	$1, %r10d
	leal	-1(%r15), %ecx
	cmpw	$254, %cx
	ja	.L364
	leal	8(%r15), %edi
	movw	%di, 2(%rsp)
	cmpw	%di, 12(%rax)
	jne	.L364
	movzwl	18(%rax), %esi
	leal	-1(%rsi), %ecx
	movw	%si, 4(%rsp)
	cmpw	$509, %cx
	ja	.L364
	movl	%esi, %ecx
	shrw	%cx
	cmpw	%cx, 20(%rax)
	jne	.L364
	leal	1(%rsi), %ecx
	movzwl	%di, %edi
	xorl	%r12d, %r12d
	movzwl	%cx, %esi
	addq	%rcx, %rcx
	imulq	%rdi, %rsi
	andl	$131070, %ecx
	leaq	2(%rsi,%rcx), %rcx
	cmpq	$1024, %rcx
	jbe	.L368
	jmp	.L364
	.p2align 4,,10
	.p2align 3
.L369:
	addq	$1, %r12
	cmpq	$256, %r12
	je	.L409
.L368:
	cmpb	$0, 22(%rax,%r12)
	jne	.L369
	testq	%r12, %r12
	je	.L409
	movzwl	36(%rbp), %edi
	movw	%di, 6(%rsp)
	testq	%rdi, %rdi
	je	.L409
	movq	%rdx, 8(%rsp)
	movq	%rbp, %r13
	xorl	%r14d, %r14d
	movq	%rdi, %rdx
.L370:
	xorl	%esi, %esi
	jmp	.L379
	.p2align 4,,10
	.p2align 3
.L444:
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
	jne	.L372
	addq	$1, %rsi
	cmpq	%r12, %rsi
	jnb	.L371
	cmpq	$10, %rsi
	ja	.L371
.L379:
	movzbl	64(%r13,%rsi), %ecx
	testb	%cl, %cl
	jne	.L444
.L372:
	cmpq	%r12, %rsi
	je	.L388
.L376:
	addq	$1, %r14
	addq	$16, %r13
	cmpq	%rdx, %r14
	jne	.L370
	jmp	.L409
.L371:
	cmpq	%r12, %rsi
	jne	.L376
	cmpq	$11, %rsi
	je	.L377
.L388:
	movq	%r14, %rcx
	salq	$4, %rcx
	addq	%rbp, %rcx
	cmpb	$0, 64(%rsi,%rcx)
	jne	.L376
.L377:
	movq	8(%rsp), %rdx
	movl	%r14d, %esi
	cmpw	%r14w, 6(%rsp)
	je	.L409
	movq	%r14, %rcx
	salq	$4, %rcx
	addq	%rbp, %rcx
	movzbl	75(%rcx), %edi
	cmpb	$64, %dil
	je	.L414
	cmpb	$84, %dil
	je	.L414
	cmpb	$68, %dil
	je	.L445
	cmpb	$67, %dil
	jne	.L409
	movzbl	76(%rcx), %ecx
	cmpw	%cx, %r15w
	jne	.L409
.L442:
	xorl	%ecx, %ecx
.L382:
	movl	%ecx, 60(%rsp)
	movl	16(%rbp), %ecx
	cmpq	%r9, %rcx
	ja	.L413
	testq	%r8, %r8
	jne	.L415
	testl	%ecx, %ecx
	jne	.L413
.L415:
	movq	%rdx, %rdi
	addq	$7, %rcx
	shrq	$10, %rdi
	shrq	$3, %rcx
	addq	$7, %rdi
	shrq	$3, %rdi
	cmpq	$0, 144(%rsp)
	je	.L413
	addq	%rdi, %rcx
	cmpq	152(%rsp), %rcx
	ja	.L413
	movq	144(%rsp), %r9
	addq	%r9, %rcx
.L385:
	movb	$0, (%r9)
	addq	$1, %r9
	cmpq	%rcx, %r9
	jne	.L385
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
	jne	.L386
	movl	52(%rsp), %eax
	cmpl	16(%rbp), %eax
	je	.L387
	movl	$4, %r10d
.L386:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L364
.L414:
	cmpw	$17, %r15w
	jne	.L409
	movl	$1, %ecx
	jmp	.L382
.L387:
	movl	%eax, 24(%rbx)
	xorl	%eax, %eax
	cmpl	$0, 64(%rsp)
	setg	%al
	movl	%eax, 32(%rbx)
	jmp	.L364
.L413:
	movl	$3, %r10d
	jmp	.L364
.L445:
	cmpw	$8, %r15w
	je	.L442
	jmp	.L409
	.size	hrntx_open, .-hrntx_open
	.p2align 4
	.type	hrntx_file_flush, @function
hrntx_file_flush:
	movl	72(%rdi), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	je	.L468
	cmpq	$0, 40(%rdi)
	movq	%rdi, %r9
	je	.L468
	cmpq	$0, 56(%rdi)
	je	.L468
	pushq	%rbx
	xorl	%r10d, %r10d
	movl	$257, %ebx
	movq	$-100, %rdi
	movl	$524290, %edx
	.p2align 4,,10
	.p2align 3
.L448:
	movq	%rbx, %rax
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.L448
	testq	%rax, %rax
	js	.L471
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
	js	.L450
	movq	56(%r9), %rdx
	movl	$18, %ebx
	testq	%rdx, %rdx
	je	.L452
	.p2align 4,,10
	.p2align 3
.L451:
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
	je	.L453
	testq	%rax, %rax
	jle	.L472
	addq	%rax, %r10
.L453:
	movq	56(%r9), %rdx
	cmpq	%r10, %rdx
	ja	.L451
.L452:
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
	js	.L471
	movl	$0, 72(%r9)
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L468:
	ret
	.p2align 4,,10
	.p2align 3
.L472:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L471:
	movl	$7, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L450:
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
	ja	.L473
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
	jbe	.L473
	testq	%r13, %r13
	je	.L473
	xorl	%edx, %edx
	xorl	%eax, %eax
	cmpq	$0, 32968(%rbx)
	je	.L478
	.p2align 4,,10
	.p2align 3
.L475:
	movq	32960(%rbx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, 0(%r13,%rax)
	leal	1(%rdx), %eax
	movq	%rax, %rdx
	cmpq	32968(%rbx), %rax
	jb	.L475
.L478:
	leaq	0(%r13,%rbp), %r8
	xorl	%eax, %eax
	cmpw	$0, 34(%rbx)
	movq	%r8, %rdx
	je	.L477
	.p2align 4,,10
	.p2align 3
.L476:
	movb	$32, (%r8,%rax)
	movzwl	34(%rbx), %ecx
	addq	$1, %rax
	movq	%rcx, %rdx
	cmpl	%eax, %ecx
	ja	.L476
	addq	%r8, %rdx
.L477:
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
	js	.L479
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
	jbe	.L513
	subq	$9, %rsi
	cmpq	$3, %rsi
	adcq	$0, %r9
.L481:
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
.L484:
	movq	33000(%rbx), %rdi
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L484
	testq	%rax, %rax
	jle	.L479
	cmpq	%rdx, %rax
	ja	.L479
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L484
	leaq	28(%r13), %rsi
	movl	$18, %r9d
	movl	$1, %edx
.L485:
	movq	33000(%rbx), %rdi
	movl	$28, %r10d
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L485
	cmpq	$1, %rax
	jne	.L479
	movl	$18, %r9d
	movq	%r8, %rsi
	movq	%rbp, %r10
	movq	%r12, %rdx
.L486:
	movq	33000(%rbx), %rdi
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L486
	testq	%rax, %rax
	jle	.L479
	cmpq	%rdx, %rax
	ja	.L479
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L486
	movq	32960(%rbx), %rdi
	movq	32968(%rbx), %rsi
	movl	$11, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L479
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
.L473:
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
.L479:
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
.L513:
	addq	$3, %rsi
	jmp	.L481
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
	je	.L534
	cmpq	$7, 32984(%rdi)
	movq	%rdi, %rbx
	movl	$1, %eax
	jbe	.L514
	movl	(%rdx), %r14d
	testl	%r14d, %r14d
	je	.L514
	movl	%r14d, %r12d
	movq	%rsi, %r15
	salq	$9, %r12
	leaq	(%r12,%rbp), %rax
	leaq	2(%rax), %rsi
	movq	%rax, 8(%rsp)
	movl	$4, %eax
	movq	%rsi, 16(%rsp)
	cmpq	$1073741824, %rsi
	ja	.L514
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
	jbe	.L514
	testq	%r13, %r13
	je	.L514
	movq	32984(%rbx), %rax
	testq	%rax, %rax
	je	.L519
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.L517:
	movq	32976(%rbx), %rax
	movzbl	(%rax,%rdx), %eax
	movb	%al, 0(%r13,%rdx)
	movq	32984(%rbx), %rax
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jb	.L517
	jmp	.L567
	.p2align 4,,10
	.p2align 3
.L534:
	movl	$1, %eax
.L514:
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
.L519:
	movb	$0, 0(%r13,%rax)
	addq	$1, %rax
.L567:
	cmpq	%rax, %r12
	ja	.L519
	leaq	(%r12,%r13), %rsi
	testq	%rbp, %rbp
	je	.L520
	movq	8(%rsp), %rax
	movq	%r15, %rdx
	subq	%rsi, %rdx
	leaq	(%rax,%r13), %rdi
	movq	%rsi, %rax
	.p2align 4,,10
	.p2align 3
.L521:
	movzbl	(%rdx,%rax), %ecx
	addq	$1, %rax
	movb	%cl, -1(%rax)
	cmpq	%rax, %rdi
	jne	.L521
.L520:
	movq	8(%rsp), %rax
	movq	%rbp, %rdx
	movb	$26, 0(%r13,%rax)
	movb	$26, 1(%rax,%r13)
	leaq	513(%rbp), %rax
	shrq	$9, %rax
	addl	%r14d, %eax
	movl	%eax, 0(%r13)
	addq	$2, %rdx
	je	.L522
	movl	$18, %r8d
	movq	%r12, %r10
	.p2align 4,,10
	.p2align 3
.L526:
	movq	33016(%rbx), %rdi
	movq	%r8, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L526
	testq	%rax, %rax
	jle	.L541
	cmpq	%rdx, %rax
	ja	.L541
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L526
.L522:
	movq	%r13, %rsi
	movl	$4, %edx
	xorl	%r10d, %r10d
	movl	$18, %r8d
	.p2align 4,,10
	.p2align 3
.L531:
	movq	33016(%rbx), %rdi
	movq	%r8, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L531
	testq	%rax, %rax
	jle	.L541
	cmpq	%rdx, %rax
	ja	.L541
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L531
	movq	33016(%rbx), %rdi
	movq	16(%rsp), %rsi
	movl	$77, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L568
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
	js	.L569
	movq	16(%rsp), %rax
	movq	%r13, 32976(%rbx)
	movq	%r13, 48(%rbx)
	movq	%rax, 32984(%rbx)
	movq	%rax, 56(%rbx)
	movq	(%rsp), %rax
	movl	%r14d, (%rax)
	xorl	%eax, %eax
	jmp	.L514
	.p2align 4,,10
	.p2align 3
.L541:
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
	jmp	.L514
.L568:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	movq	%r13, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %eax
	jmp	.L514
.L569:
	movq	16(%rsp), %rsi
	movq	%r8, %rax
	movq	%r13, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %eax
	jmp	.L514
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
.L571:
	movq	%r8, %rax
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L571
	movq	%rax, %rbx
	testq	%rax, %rax
	js	.L598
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
	js	.L573
	leaq	-2048(%rax), %rax
	cmpq	$67106816, %rax
	ja	.L624
	cmpl	$1, %r12d
	movq	%r13, %rax
	sbbq	%rcx, %rcx
	cqto
	andl	$512, %ecx
	addq	$512, %rcx
	idivq	%rcx
	movq	%rdx, %r15
	testq	%rdx, %rdx
	jne	.L578
	movq	%r8, %rax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L579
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
	jb	.L580
	movq	$0, 40(%rbp)
.L581:
	movq	$0, 56(%rbp)
	jmp	.L619
	.p2align 4,,10
	.p2align 3
.L624:
	movl	$3, %eax
	movq	%rsi, %rdx
.L623:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$1, %r10d
	testq	%rax, %rax
	js	.L620
.L576:
	movq	%rbp, %rdi
	call	hrntx_file_close
	testl	%eax, %eax
	cmovne	%eax, %r10d
.L570:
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
.L573:
	movl	$3, %eax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %r10d
	jmp	.L576
.L579:
	movl	$3, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %r10d
	jmp	.L576
.L585:
	movl	$3, %eax
	movq	%r9, %rsi
	movq	%r9, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L620:
	movl	$7, %r10d
	jmp	.L576
	.p2align 4,,10
	.p2align 3
.L598:
	movl	$7, %r10d
	jmp	.L570
	.p2align 4,,10
	.p2align 3
.L578:
	movl	$3, %eax
	movq	%rsi, %rdx
	jmp	.L623
	.p2align 4,,10
	.p2align 3
.L580:
	movq	%rax, 40(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.L581
	movq	56(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	movq	%rbx, %rdi
	testq	%rdx, %rdx
	jne	.L582
	jmp	.L583
	.p2align 4,,10
	.p2align 3
.L625:
	movq	40(%rbp), %rsi
.L582:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L584
	testq	%rax, %rax
	jle	.L585
	addq	%rax, %r8
.L584:
	movq	56(%rbp), %rdx
	cmpq	%r8, %rdx
	ja	.L625
	movq	%rdi, %rbx
.L583:
	leaq	31(%rsp), %rsi
	xorl	%r8d, %r8d
	movl	$1, %edx
	movq	%rbx, %rdi
	.p2align 4,,10
	.p2align 3
.L586:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L586
	movq	%rdi, %rbx
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.L587
	cmpl	$1, %r12d
	movl	16(%r14), %esi
	movq	56(%rbp), %rax
	sbbq	%rcx, %rcx
	andl	$512, %ecx
	leaq	0(,%rsi,8), %r15
	addq	$512, %rcx
	cmpq	$8388608, %rsi
	ja	.L589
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
	jb	.L590
	movq	$0, 48(%rbp)
.L591:
	movq	$0, 64(%rbp)
.L619:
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
	jns	.L576
	jmp	.L620
.L589:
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
	jns	.L576
	jmp	.L620
.L587:
	movl	$3, %eax
	movq	%r8, %rsi
	movq	%r8, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %r10d
	jmp	.L576
.L590:
	movq	%rax, 48(%rbp)
	testq	%rax, %rax
	je	.L591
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
	je	.L595
	cmpl	$5, %r10d
	jne	.L623
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$3, %r10d
	testq	%rax, %rax
	jns	.L576
	jmp	.L620
	.p2align 4,,10
	.p2align 3
.L595:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L570
	jmp	.L620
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
	jne	.L626
	orl	%eax, %edx
	movb	%dl, (%rdi)
.L626:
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
	ja	.L632
	movq	%rsi, %r12
	testq	%rsi, %rsi
	je	.L632
	movq	%rdx, %rbp
	testl	$511, %edx
	jne	.L632
	movq	%rcx, %r13
	testq	%rcx, %rcx
	je	.L632
	cmpb	$0, 40(%rcx)
	je	.L632
	movq	%rdi, %rbx
	movl	$1, %edx
	movl	$224, %esi
	movq	%r12, %rdi
	call	cxheader
	testl	%eax, %eax
	jne	.L628
	cmpw	$10, 12(%r12)
	movl	$2, %eax
	jne	.L628
	cmpw	$1, 510(%r12)
	jne	.L628
	cmpb	$0, 512(%r12)
	jne	.L628
	movl	(%r12), %r10d
	cmpl	$1023, %r10d
	jbe	.L632
	testl	$511, %r10d
	jne	.L632
	movl	%r10d, %edx
	leaq	-512(%rbp), %r11
	cmpq	%r11, %rdx
	ja	.L632
	leaq	(%r12,%rdx), %rdi
	cmpw	$3, (%rdi)
	jne	.L628
	cmpw	$1, 2(%r12,%rdx)
	jne	.L628
	cmpl	$-1, 4(%r12,%rdx)
	jne	.L632
	cmpl	$-1, 8(%r12,%rdx)
	jne	.L632
	leaq	64(%rsp), %rdx
	movl	$10, %esi
	movl	%r10d, 24(%rsp)
	movq	%r9, %r15
	movq	%r11, 16(%rsp)
	movq	%rdi, 8(%rsp)
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L628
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
	jne	.L628
	movl	80(%rsp), %eax
	leal	24(%rax), %edx
	movq	56(%rsp), %rax
	subq	%rdx, %rax
	movzwl	66(%rsp), %edx
	cmpq	%rdx, %rax
	jne	.L632
	movl	52(%rsp), %r8d
	cmpl	$1023, %r8d
	jbe	.L632
	testl	$511, %r8d
	jne	.L632
	movq	16(%rsp), %r11
	movl	%r8d, %r9d
	cmpq	%r9, %r11
	jb	.L632
	leaq	-1024(%rbp), %rax
	cmpq	%r9, %rax
	jb	.L632
	movl	24(%rsp), %r10d
	cmpl	%r10d, %r8d
	je	.L632
	leal	512(%r8), %r11d
	cmpl	%r10d, %r11d
	je	.L632
	movabsq	$-8646911293074243583, %rdx
	xorl	%eax, %eax
	jmp	.L633
.L706:
	movq	%rdx, %rsi
	shrq	%cl, %rsi
	movq	%rsi, %rcx
	andb	$1, %cl
	je	.L670
	addq	$1, %rax
	cmpq	$10, %rax
	je	.L705
.L633:
	movzbl	96(%rsp,%rax), %ecx
	movb	%cl, 8(%rsp)
	subl	$32, %ecx
	cmpb	$63, %cl
	jbe	.L706
.L670:
	movl	$2, %eax
	jmp	.L628
	.p2align 4,,10
	.p2align 3
.L632:
	movl	$1, %eax
.L628:
	addq	$936, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L705:
	leaq	(%r12,%r9), %rax
	xorl	%edx, %edx
	movl	$96, %esi
	movq	%rax, %rdi
	movq	%rax, 24(%rsp)
	call	cxheader
	testl	%eax, %eax
	jne	.L628
	movzwl	510(%r12,%r9), %eax
	leaq	-2(%rax), %rdx
	cmpq	$254, %rdx
	ja	.L670
	leaq	(%r11,%rax), %rdx
	cmpb	$0, -1(%r12,%rdx)
	jne	.L670
	cmpb	$0, (%r12,%rdx)
	jne	.L670
	xorl	%edx, %edx
	leaq	(%r12,%r11), %rdi
	subq	$1, %rax
.L634:
	cmpb	$0, (%rdi,%rdx)
	je	.L670
	addq	$1, %rdx
	cmpq	%rdx, %rax
	ja	.L634
	movzwl	36(%r13), %ecx
	xorl	%r11d, %r11d
	movl	%ecx, 36(%rsp)
	movzwl	%cx, %ecx
	movq	%rcx, 40(%rsp)
.L635:
	cmpq	%r11, 40(%rsp)
	jbe	.L670
	movq	%r11, %rdx
	salq	$4, %rdx
	leaq	0(%r13,%rdx), %rcx
	xorl	%edx, %edx
	movq	%rcx, 8(%rsp)
.L644:
	movq	8(%rsp), %rcx
	movzbl	64(%rcx,%rdx), %ecx
	movb	%cl, 16(%rsp)
	testb	%cl, %cl
	je	.L638
	leal	-97(%rcx), %esi
	cmpb	$25, %sil
	ja	.L639
	subl	$32, %ecx
	movb	%cl, 16(%rsp)
.L639:
	movzbl	(%rdi,%rdx), %esi
	leal	-97(%rsi), %ecx
	cmpb	$25, %cl
	ja	.L640
	subl	$32, %esi
.L640:
	cmpb	16(%rsp), %sil
	jne	.L638
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.L636
	cmpq	$11, %rdx
	jne	.L644
	cmpq	$11, %rax
	jne	.L638
.L642:
	cmpl	%r11d, 36(%rsp)
	je	.L670
	movq	8(%rsp), %rax
	cmpb	$67, 75(%rax)
	jne	.L670
	movzbl	76(%rax), %eax
	cmpb	$-16, %al
	ja	.L669
	cmpw	12(%r12,%r9), %ax
	jne	.L670
	movl	16(%r13), %eax
	cmpq	%r15, %rax
	ja	.L674
	testq	%r14, %r14
	jne	.L676
	testl	%eax, %eax
	jne	.L674
.L676:
	movq	%rbp, %r9
	addq	$7, %rax
	shrq	$9, %r9
	shrq	$3, %rax
	addq	$7, %r9
	shrq	$3, %r9
	cmpq	$0, 992(%rsp)
	je	.L674
	addq	%r9, %rax
	cmpq	1000(%rsp), %rax
	ja	.L674
	xorl	%edx, %edx
.L646:
	movq	992(%rsp), %rcx
	movb	$0, (%rcx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.L646
	movzbl	(%rcx), %eax
	testb	$1, %al
	jne	.L647
	orl	$1, %eax
	movb	%al, (%rcx)
.L647:
	testb	$2, %al
	jne	.L648
	movq	992(%rsp), %rcx
	orl	$2, %eax
	movb	%al, (%rcx)
.L648:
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
.L649:
	movl	$0, 312(%rax)
	addq	$4, %rax
	movl	$0, 52(%rax)
	cmpq	%rdx, %rax
	jne	.L649
	movq	24(%rsp), %rax
	xorl	%edx, %edx
	leaq	352(%rsp), %rdi
	movl	(%rax), %esi
	call	cxvisit
	testl	%eax, %eax
	je	.L707
.L650:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L628
.L636:
	cmpq	$11, %rax
	je	.L642
	movq	%r11, %rdx
	salq	$4, %rdx
	addq	%r13, %rdx
	cmpb	$0, 64(%rdx,%rax)
	je	.L642
.L638:
	addq	$1, %r11
	jmp	.L635
.L674:
	movl	$3, %eax
	jmp	.L628
.L669:
	movl	$5, %eax
	jmp	.L628
.L707:
	movl	400(%rsp), %ecx
	movl	$4, %eax
	cmpl	16(%r13), %ecx
	jne	.L650
	xorl	%edx, %edx
	jmp	.L652
.L708:
	cmpq	$63, %rdx
	ja	.L677
.L652:
	movl	408(%rsp,%rdx,4), %eax
	testl	%eax, %eax
	je	.L651
	xorl	%eax, %eax
	cmpl	$-1, 664(%rsp,%rdx,4)
	setne	%al
.L651:
	addq	$1, %rdx
	testb	$1, %al
	je	.L708
.L677:
	testl	%eax, %eax
	jne	.L650
	movl	%ecx, 24(%rbx)
	jmp	.L628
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
	jne	.L709
	movzbl	%dil, %ecx
	cmpl	%r9d, %ecx
	jb	.L729
	subl	%r9d, %ecx
	je	.L715
	leal	-1(%rcx), %edi
	movq	%rdx, %rax
	addq	%rdx, %rdi
	.p2align 4,,10
	.p2align 3
.L716:
	movq	%rax, %rsi
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdi, %rsi
	jne	.L716
.L715:
	testl	%r9d, %r9d
	je	.L714
	leal	-1(%r9), %eax
	leaq	1(%r8,%rax), %rdi
	movl	%ecx, %eax
	subl	%r8d, %eax
	.p2align 4,,10
	.p2align 3
.L717:
	movzbl	(%r8), %esi
	leal	(%rax,%r8), %ecx
	addq	$1, %r8
	movb	%sil, (%rdx,%rcx)
	cmpq	%rdi, %r8
	jne	.L717
.L714:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L709:
	ret
	.p2align 4,,10
	.p2align 3
.L729:
	movq	%rdx, %rax
	movzbl	%dil, %edx
	addq	%rax, %rdx
	testl	%ecx, %ecx
	je	.L714
	.p2align 4,,10
	.p2align 3
.L713:
	movb	$42, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L713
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
	jbe	.L775
	leal	-1(%r8), %edx
	xorl	%r10d, %r10d
	cmpl	%edx, %esi
	ja	.L776
.L737:
	cmpl	$1, %r8d
	je	.L738
	xorl	%ecx, %ecx
	jmp	.L741
	.p2align 4,,10
	.p2align 3
.L739:
	addl	$1, %ecx
	cmpl	%ecx, %edx
	je	.L738
.L741:
	cmpl	%ecx, %esi
	jbe	.L739
	movl	%ecx, %eax
	shrl	$5, %eax
	movl	(%rdi,%rax,4), %eax
	shrl	%cl, %eax
	andl	$1, %eax
	je	.L739
	testl	%r10d, %r10d
	movl	$3, %edx
	cmovne	%edx, %eax
.L752:
	cmpl	$31, %r8d
	jbe	.L746
	movl	%r8d, %r11d
	shrl	$5, %r11d
	cmpl	%r11d, %r9d
	jbe	.L748
	leal	-1(%r9), %ecx
	movq	%rdi, %rdx
	movl	%r11d, %esi
	subl	%r11d, %ecx
	leaq	4(%rdi,%rcx,4), %r10
	.p2align 4,,10
	.p2align 3
.L747:
	movl	(%rdx,%rsi,4), %ecx
	addq	$4, %rdx
	movl	%ecx, -4(%rdx)
	cmpq	%r10, %rdx
	jne	.L747
.L748:
	movl	%r9d, %edx
	subl	%r11d, %edx
	movl	%edx, 288(%rdi)
	cmpl	%edx, %r9d
	jbe	.L746
	movl	%edx, %ecx
	leal	-1(%r11), %esi
	leaq	(%rdi,%rcx,4), %rdx
	addq	%rsi, %rcx
	leaq	4(%rdi,%rcx,4), %rcx
	.p2align 4,,10
	.p2align 3
.L749:
	movl	$0, (%rdx)
	addq	$4, %rdx
	cmpq	%rcx, %rdx
	jne	.L749
.L746:
	andl	$31, %r8d
	jne	.L743
	ret
	.p2align 4,,10
	.p2align 3
.L776:
	movl	%edx, %eax
	movl	%edx, %ecx
	shrl	$5, %eax
	movl	(%rdi,%rax,4), %r10d
	shrl	%cl, %r10d
	andl	$1, %r10d
	jmp	.L737
	.p2align 4,,10
	.p2align 3
.L775:
	xorl	%eax, %eax
	testl	%esi, %esi
	je	.L732
	xorl	%r9d, %r9d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L734:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%rdi,%rdx,4), %edx
	shrl	%cl, %edx
	andl	$1, %edx
	cmovne	%edx, %eax
	cmovne	%ecx, %r9d
	addl	$1, %ecx
	cmpl	%ecx, %esi
	jne	.L734
	testl	%eax, %eax
	je	.L732
	xorl	%r10d, %r10d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L735:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%rdi,%rdx,4), %edx
	shrl	%cl, %edx
	addl	$1, %ecx
	andl	$1, %edx
	addl	%edx, %r10d
	cmpl	%ecx, %esi
	jne	.L735
	subl	$1, %r8d
	cmpl	%r9d, %r8d
	ja	.L732
	sete	%al
	xorl	%edx, %edx
	cmpl	$1, %r10d
	sete	%dl
	andl	%eax, %edx
	movl	$3, %eax
	subl	%edx, %eax
.L732:
	movl	$1, 288(%rdi)
	movl	$0, (%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.L738:
	leal	(%r10,%r10), %eax
	jmp	.L752
	.p2align 4,,10
	.p2align 3
.L743:
	movl	288(%rdi), %ecx
	pushq	%rbx
	leal	-1(%rcx), %ebx
	cmpl	$1, %ecx
	jbe	.L750
	movl	$32, %r10d
	subl	$2, %ecx
	movq	%rdi, %rdx
	subl	%r8d, %r10d
	leaq	4(%rdi,%rcx,4), %r11
	.p2align 4,,10
	.p2align 3
.L751:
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
	jne	.L751
	movl	%ebx, %esi
	movl	%r8d, %ecx
	movl	(%rdi,%rsi,4), %edx
	shrl	%cl, %edx
	movl	%edx, (%rdi,%rsi,4)
	testl	%edx, %edx
	je	.L777
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L777:
	movl	%ebx, 288(%rdi)
	popq	%rbx
	ret
.L750:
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
.L779:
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
	jbe	.L789
	cmpl	$19, %r8d
	jbe	.L779
.L789:
	leaq	33025(%rdi), %r10
	leaq	33184(%rdi), %rsi
	.p2align 4,,10
	.p2align 3
.L787:
	movb	%cl, 14(%rsp)
	leal	-1(%r8), %r9d
	movq	%r10, %rax
	movb	$0, 15(%rsp)
	jmp	.L781
	.p2align 4,,10
	.p2align 3
.L783:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.L782
.L781:
	cmpb	$0, (%rax)
	jne	.L783
	leaq	14(%rsp), %rdx
	cmpq	%rsi, %rax
	jb	.L784
	jmp	.L782
	.p2align 4,,10
	.p2align 3
.L785:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %rdi
	cmpq	%rsi, %rax
	jnb	.L782
	movzbl	1(%rdx), %ecx
	movq	%rdi, %rdx
.L784:
	testb	%cl, %cl
	jne	.L785
.L782:
	movb	$0, (%rax)
	testl	%r9d, %r9d
	je	.L778
	leal	-2(%r8), %eax
	movl	%r9d, %r8d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.L787
.L778:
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
	jmp	.L797
	.p2align 4,,10
	.p2align 3
.L799:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rsi
	cmpq	%rbx, %rax
	jnb	.L798
.L797:
	movzbl	(%rsi), %ecx
	testb	%cl, %cl
	jne	.L799
.L798:
	movb	$0, (%rax)
	movq	%r11, %rax
	jmp	.L801
	.p2align 4,,10
	.p2align 3
.L803:
	addq	$1, %rax
	cmpq	%rbx, %rax
	jnb	.L802
.L801:
	cmpb	$0, (%rax)
	jne	.L803
	cmpq	%rax, %rbx
	jbe	.L802
	movl	$32, %esi
	movl	$.LC1, %ecx
	.p2align 4,,10
	.p2align 3
.L804:
	movb	%sil, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%rbx, %rax
	jnb	.L802
	movzbl	(%rcx), %esi
	testb	%sil, %sil
	jne	.L804
.L802:
	movq	%rdx, %rsi
	movb	$0, (%rax)
	negq	%rsi
	cmovs	%rdx, %rsi
	call	fdec
	jmp	.L805
	.p2align 4,,10
	.p2align 3
.L807:
	addq	$1, %r11
	cmpq	%rbx, %r11
	jnb	.L806
.L805:
	cmpb	$0, (%r11)
	jne	.L807
	cmpq	%r11, %rbx
	jbe	.L806
	movb	$41, (%r11)
	addq	$1, %r11
.L806:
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
	jne	.L813
	jmp	.L848
	.p2align 4,,10
	.p2align 3
.L851:
	cmpb	$47, %al
	movzbl	1(%r8,%rdx), %eax
	leaq	1(%rdx), %rcx
	cmove	%r9, %rdi
	testb	%al, %al
	je	.L849
.L817:
	cmpq	$4091, %rcx
	je	.L850
	movq	%rcx, %rdx
.L813:
	movb	%al, (%rsi,%rdx)
	cmpb	$46, %al
	jne	.L851
	movzbl	1(%r8,%rdx), %eax
	movq	%rdx, %rdi
	leaq	1(%rdx), %rcx
	testb	%al, %al
	jne	.L817
.L849:
	cmpq	$-1, %rdi
	je	.L852
	leaq	1(%rdi), %r9
	leaq	2(%rdi), %r8
	leaq	3(%rdi), %rax
	leaq	4(%rdi), %rdx
.L814:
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
.L819:
	movq	%r8, %rax
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r12
	cmpq	$-4, %rax
	je	.L819
	testq	%rax, %rax
	js	.L853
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
	js	.L822
	movq	%r8, %rax
	movq	%r14, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L822
	testq	%r13, %r13
	je	.L854
	cmpq	$1073741824, %r13
	jg	.L855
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
	jnb	.L856
	movq	%rax, 32976(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.L826
	movq	32984(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%r13d, %r13d
	testq	%rdx, %rdx
	jne	.L827
	jmp	.L828
	.p2align 4,,10
	.p2align 3
.L858:
	movq	32976(%rbp), %rsi
.L827:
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
	je	.L829
	testq	%rax, %rax
	jle	.L857
	addq	%rax, %r8
.L829:
	movq	32984(%rbp), %rdx
	cmpq	%rdx, %r8
	jb	.L858
.L828:
	testl	%ebx, %ebx
	jne	.L859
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
.L854:
	movl	$3, %eax
	movq	%r13, %rsi
	movq	%r13, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	xorl	%eax, %eax
.L812:
	addq	$4096, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L852:
	leaq	2(%rdx), %r9
	leaq	3(%rdx), %r8
	movq	%rcx, %rdi
	leaq	4(%rdx), %rax
	addq	$5, %rdx
	jmp	.L814
	.p2align 4,,10
	.p2align 3
.L856:
	movq	$0, 32976(%rbp)
.L826:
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
	jmp	.L812
	.p2align 4,,10
	.p2align 3
.L822:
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
.L850:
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
.L857:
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
.L853:
	movq	%rax, %rdx
	movl	$.LC3, %esi
	movq	%rbp, %rdi
	call	ferr
	movl	$7, %eax
	jmp	.L812
.L859:
	movq	%r12, 33016(%rbp)
	xorl	%eax, %eax
	movb	$1, 33024(%rbp)
	jmp	.L812
.L848:
	movl	$4, %edx
	movl	$3, %eax
	movl	$2, %r8d
	xorl	%edi, %edi
	movl	$1, %r9d
	jmp	.L814
.L855:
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
	jmp	.L812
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
	je	.L868
	movabsq	$4503599627370495, %rax
	andq	40(%rsp), %rax
	movq	%rdi, %rbx
	movq	%rax, 8(%rsp)
	testq	%r9, %r9
	je	.L1102
	btsq	$52, 8(%rsp)
	movq	8(%rsp), %rax
	movl	$2, %edi
	leal	-1075(%r9), %r15d
	subl	$735, %r9d
	movl	%eax, %ecx
	movl	%r9d, %r10d
	shrq	$32, %rax
.L866:
	movl	%ecx, 48(%rsp)
	movl	$340, %esi
	xorl	%r8d, %r8d
	movl	%eax, 52(%rsp)
	movl	%edi, 336(%rsp)
	.p2align 4,,10
	.p2align 3
.L871:
	leal	-1(%rdi), %eax
	leaq	48(%rsp), %rdx
	leaq	52(%rsp,%rax,4), %r11
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L872:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%r11, %rdx
	jne	.L872
	testq	%rax, %rax
	je	.L873
	movl	%edi, %edx
	movl	$1, %r8d
	addl	$1, %edi
	movl	%eax, 48(%rsp,%rdx,4)
.L873:
	subl	$1, %esi
	jne	.L871
	testb	%r8b, %r8b
	je	.L875
	movl	%edi, 336(%rsp)
.L875:
	movl	%r10d, %esi
	testl	%r9d, %r9d
	js	.L876
	leaq	48(%rsp), %rdi
	call	bn_shl
	movl	336(%rsp), %eax
.L877:
	xorl	%ebp, %ebp
	jmp	.L881
	.p2align 4,,10
	.p2align 3
.L882:
	cmpq	$80, %rbp
	je	.L1103
	leaq	48(%rsp), %rdi
	call	bn_divmod_1e9
	movl	%eax, 1264(%rsp,%rbp,4)
	movl	336(%rsp), %eax
	addq	$1, %rbp
.L881:
	movl	%ebp, %r8d
	cmpl	$1, %eax
	jne	.L882
	movl	48(%rsp), %r9d
	testl	%r9d, %r9d
	jne	.L882
	testl	%ebp, %ebp
	jne	.L1104
	movl	16(%rsp), %eax
	testl	%eax, %eax
	je	.L867
	addl	$2, %eax
	cmpl	%eax, 36(%rsp)
	jnb	.L1105
.L868:
	xorl	%eax, %eax
.L860:
	addq	$2312, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L1102:
	testq	%rax, %rax
	jne	.L1106
	movl	16(%rsp), %eax
	testl	%eax, %eax
	je	.L867
	addl	$2, %eax
	cmpl	%eax, 36(%rsp)
	jb	.L868
	movl	$11824, %ecx
	leaq	2(%rdi), %rdx
	movw	%cx, (%rdi)
	movl	16(%rsp), %edi
	leal	-1(%rdi), %ecx
	leaq	3(%rbx,%rcx), %rcx
.L870:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.L870
	jmp	.L860
.L867:
	movl	36(%rsp), %r10d
	testl	%r10d, %r10d
	je	.L868
	movb	$48, (%rbx)
	movl	$1, %eax
	jmp	.L860
.L1106:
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
	jmp	.L866
.L876:
	negl	%esi
	leaq	48(%rsp), %rdi
	call	bn_shr_round
	movl	%eax, %r8d
	movl	336(%rsp), %eax
	cmpl	$1, %r8d
	jbe	.L877
	testl	%eax, %eax
	je	.L976
	leal	-1(%rax), %edx
	movq	%rdi, %rsi
	leaq	52(%rsp,%rdx,4), %rdi
	movl	$1, %edx
.L880:
	movl	(%rsi), %ecx
	addq	$4, %rsi
	addq	%rcx, %rdx
	movl	%edx, -4(%rsi)
	shrq	$32, %rdx
	cmpq	%rdi, %rsi
	jne	.L880
	testq	%rdx, %rdx
	je	.L877
	leal	1(%rax), %edx
.L879:
	movl	$1, 48(%rsp,%rax,4)
	movl	%edx, %eax
	movl	%edx, 336(%rsp)
	jmp	.L877
.L1103:
	movl	$79, %r8d
.L885:
	movl	%r8d, %eax
	movl	$1, %ecx
	movl	$3435973837, %r9d
	movl	1264(%rsp,%rax,4), %esi
.L889:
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
	ja	.L889
	leaq	1584(%rsp), %r13
	leal	-1(%r12), %ecx
	leaq	1585(%rsp), %rax
	movq	%rcx, %r11
	leal	-1(%r12,%r13), %esi
	addq	%rax, %rcx
	movq	%r13, %rax
	jmp	.L891
.L1107:
	movl	%esi, %edx
	subl	%eax, %edx
	movzbl	960(%rsp,%rdx), %edx
.L891:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L1107
	testl	%r8d, %r8d
	je	.L892
	leaq	1264(%rsp), %r14
	leal	-1(%r8), %eax
	movl	$3435973837, %r10d
	leaq	(%r14,%rax,4), %rbp
.L894:
	movl	%r11d, %edi
	movl	0(%rbp), %edx
	addl	$9, %r11d
	movl	%r11d, %ecx
	.p2align 4,,10
	.p2align 3
.L893:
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
	jne	.L893
	leaq	-4(%rbp), %rax
	cmpq	%r14, %rbp
	je	.L1108
	movq	%rax, %rbp
	jmp	.L894
.L1108:
	leal	(%r8,%r8,8), %eax
	addl	%eax, %r12d
.L892:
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
.L896:
	leal	-1(%r8), %eax
	leaq	352(%rsp), %rcx
	leaq	356(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L897:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.L897
	testq	%rax, %rax
	je	.L898
	movl	%r8d, %edx
	movl	$1, %r9d
	addl	$1, %r8d
	movl	%eax, 352(%rsp,%rdx,4)
.L898:
	subl	$1, %edi
	jne	.L896
	testb	%r9b, %r9b
	je	.L900
	movl	%r8d, 640(%rsp)
.L900:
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
	je	.L901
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
.L902:
	leal	-1(%r11), %eax
	movq	%rdi, %rcx
	leaq	(%r8,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L903:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rsi, %rcx
	jne	.L903
	testq	%rax, %rax
	je	.L904
	movl	%r11d, %edx
	movl	%r9d, %ebp
	addl	$1, %r11d
	movl	%eax, 656(%rsp,%rdx,4)
.L904:
	subl	$1, %r10d
	jne	.L902
	testb	%bpl, %bpl
	je	.L906
	movl	%r11d, 944(%rsp)
.L906:
	leal	338(%r15), %esi
	call	bn_shl
.L907:
	leaq	960(%rsp), %r8
	cmpl	$1, %r12d
	je	.L944
	leal	1(%r12), %eax
	leaq	960(%rsp), %r8
	movq	%rbx, 24(%rsp)
	movl	$2, %r14d
	movl	%eax, 32(%rsp)
	leaq	1585(%rsp), %rbp
	movl	$1, %r15d
	movq	%r8, %rbx
.L940:
	movl	%r15d, 4(%rsp)
	movq	%r13, %rdx
	xorl	%esi, %esi
	.p2align 4,,10
	.p2align 3
.L914:
	movzbl	(%rdx), %eax
	leaq	(%rsi,%rsi,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rsi
	cmpq	%rdx, %rbp
	jne	.L914
	cmpb	$53, 0(%rbp)
	ja	.L915
	je	.L1109
.L916:
	movl	32(%rsp), %r10d
	movq	%r10, %rcx
	subq	%r14, %rcx
	cmpq	$9, %rsi
	ja	.L1110
.L918:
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
	je	.L922
	.p2align 4,,10
	.p2align 3
.L921:
	leal	-1(%rdi), %eax
	movq	%rbx, %rcx
	leaq	964(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L923:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.L923
	testq	%rax, %rax
	je	.L924
	movl	%edi, %edx
	movl	$1, %r11d
	addl	$1, %edi
	movl	%eax, 960(%rsp,%rdx,4)
.L924:
	addl	$1, %r9d
	cmpl	%r10d, %r9d
	jne	.L921
	testb	%r11b, %r11b
	je	.L922
	movl	%edi, 1248(%rsp)
.L922:
	movl	%r10d, %esi
	movq	%rbx, %rdi
	call	bn_shl
	movl	1248(%rsp), %esi
	cmpl	944(%rsp), %esi
	je	.L927
	jnb	.L928
	cmpl	640(%rsp), %esi
	jne	.L929
	movl	$-1, %ecx
	leal	-1(%rsi), %eax
	jmp	.L936
	.p2align 4,,10
	.p2align 3
.L939:
	movl	%eax, %edx
	subl	$1, %eax
	movl	352(%rsp,%rdx,4), %edi
	cmpl	%edi, 960(%rsp,%rdx,4)
	jne	.L1111
.L936:
	cmpl	$-1, %eax
	jne	.L939
.L935:
	testb	$1, 8(%rsp)
	je	.L1091
.L929:
	movl	%r14d, %eax
	addq	$1, %r15
	addq	$1, %r14
	addq	$1, %rbp
	cmpl	$17, %eax
	ja	.L1092
	cmpl	%r12d, %eax
	jb	.L940
.L1092:
	movq	%rbx, %r8
	movq	24(%rsp), %rbx
.L944:
	movl	$17, %eax
	cmpl	%eax, %r12d
	cmovbe	%r12d, %eax
	movl	%eax, 4(%rsp)
.L942:
	movl	4(%rsp), %edi
	xorl	%edx, %edx
	xorl	%esi, %esi
.L945:
	movzbl	0(%r13,%rdx), %eax
	leaq	(%rsi,%rsi,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rsi
	cmpl	%edx, %edi
	ja	.L945
	movl	4(%rsp), %eax
	cmpl	%r12d, %eax
	jnb	.L946
	cmpb	$53, 1584(%rsp,%rax)
	ja	.L947
	jne	.L946
	testb	$1, %sil
	jne	.L947
	movl	4(%rsp), %eax
	addl	$1, %eax
	cmpl	%r12d, %eax
	jb	.L948
	jmp	.L946
	.p2align 4,,10
	.p2align 3
.L1112:
	addq	$1, %rax
	cmpl	%eax, %r12d
	jbe	.L946
.L948:
	cmpb	$48, 0(%r13,%rax)
	je	.L1112
.L947:
	addq	$1, %rsi
.L946:
	movabsq	$-3689348814741910323, %r9
	xorl	%ecx, %ecx
.L949:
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
	ja	.L949
	cmpl	4(%rsp), %ecx
	jbe	.L950
	leal	-340(%r12), %eax
	xorl	%ecx, %ecx
	movl	%eax, 20(%rsp)
	testl	%edi, %edi
	je	.L954
	leal	-1(%rdi), %eax
	movl	%edi, %ecx
	movq	%rax, %rdx
	movzbl	960(%rsp,%rax), %eax
	movl	%edx, %edi
.L950:
	xorl	%edx, %edx
	jmp	.L952
.L1113:
	movl	%edi, %eax
	subl	%edx, %eax
	movzbl	960(%rsp,%rax), %eax
.L952:
	movb	%al, 0(%r13,%rdx)
	addq	$1, %rdx
	cmpl	%ecx, %edx
	jb	.L1113
	cmpl	$1, %ecx
	jbe	.L953
.L1114:
	leal	-1(%rcx), %edx
	cmpb	$48, 1584(%rsp,%rdx)
	movq	%rdx, %rax
	jne	.L953
	movl	%eax, %ecx
.L954:
	cmpl	$1, %ecx
	ja	.L1114
.L953:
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
	jle	.L1115
	movl	%ecx, %esi
	cmpq	%rsi, %rax
	jge	.L959
	cmpb	$52, 1584(%rsp,%rax)
	movl	%eax, %ecx
	jbe	.L965
	leal	-1(%rax), %esi
	movq	%rsi, %rax
	addq	%r13, %rsi
	subl	%esi, %eax
	jmp	.L962
.L961:
	movb	$48, (%rsi)
	leaq	-1(%rsi), %r10
	cmpq	%rsi, %r13
	je	.L1116
	movq	%r10, %rsi
.L962:
	movzbl	(%rsi), %r10d
	leal	(%rax,%rsi), %r11d
	cmpb	$57, %r10b
	je	.L961
	movl	%r11d, %eax
	addl	$1, %r10d
	movb	%r10b, 1584(%rsp,%rax)
	jmp	.L965
	.p2align 4,,10
	.p2align 3
.L927:
	leal	-1(%rsi), %eax
	movl	%eax, %edx
	jmp	.L932
	.p2align 4,,10
	.p2align 3
.L934:
	movl	%edx, %ecx
	subl	$1, %edx
	movl	656(%rsp,%rcx,4), %edi
	cmpl	%edi, 960(%rsp,%rcx,4)
	jne	.L1117
.L932:
	cmpl	$-1, %edx
	jne	.L934
	xorl	%ecx, %ecx
	cmpl	%esi, 640(%rsp)
	je	.L936
	jmp	.L935
.L1109:
	testb	$1, %sil
	jne	.L915
	cmpl	%r14d, %r12d
	jbe	.L916
	movq	%r14, %rax
	jmp	.L917
.L1118:
	addq	$1, %rax
	cmpl	%eax, %r12d
	jbe	.L916
.L917:
	cmpb	$48, 0(%r13,%rax)
	je	.L1118
.L915:
	addq	$1, %rsi
	jmp	.L916
.L1110:
	movq	%rsi, %rdx
	movl	$1, %r9d
	.p2align 4,,10
	.p2align 3
.L919:
	movabsq	$-3689348814741910323, %rax
	movq	%rdx, %rdi
	addl	$1, %r9d
	mulq	%rdx
	shrq	$3, %rdx
	cmpq	$99, %rdi
	ja	.L919
	cmpl	%r9d, 4(%rsp)
	jnb	.L918
	movabsq	$-3689348814741910323, %rax
	movq	%r10, %rcx
	mulq	%rsi
	subq	%r15, %rcx
	movq	%rdx, %rsi
	shrq	$3, %rsi
	jmp	.L918
.L1117:
	jnb	.L933
	movl	$-1, %ecx
	cmpl	640(%rsp), %esi
	je	.L936
	jmp	.L929
.L1111:
	jnb	.L938
	cmpl	$1, %ecx
	je	.L1091
.L938:
	testl	%ecx, %ecx
	jne	.L929
	jmp	.L935
.L928:
	cmpl	640(%rsp), %esi
	jne	.L1100
	movl	$1, %ecx
	leal	-1(%rsi), %eax
	jmp	.L936
.L1100:
	jnb	.L929
.L1091:
	movq	%rbx, %r8
	movq	24(%rsp), %rbx
	jmp	.L942
.L933:
	cmpl	640(%rsp), %esi
	jne	.L1100
	movl	$1, %ecx
	jmp	.L936
.L1119:
	leal	-1(%rcx), %esi
	cmpb	$48, 1584(%rsp,%rsi)
	movq	%rsi, %rax
	jne	.L1099
	movl	%eax, %ecx
.L965:
	cmpl	$1, %ecx
	jne	.L1119
.L964:
	xorl	%eax, %eax
	movl	$0, %esi
	cmpb	$48, 1584(%rsp)
	movl	$1, %ecx
	cmovne	%r8, %rax
	cmove	%esi, %edx
	jmp	.L957
	.p2align 4,,10
	.p2align 3
.L901:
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
.L909:
	leal	-1(%r11), %eax
	movq	%rdi, %rcx
	leaq	(%r8,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L910:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.L910
	testq	%rax, %rax
	je	.L911
	movl	%r11d, %edx
	movl	$1, %r9d
	addl	$1, %r11d
	movl	%eax, 656(%rsp,%rdx,4)
.L911:
	subl	$1, %r10d
	jne	.L909
	testb	%r9b, %r9b
	je	.L913
	movl	%r11d, 944(%rsp)
.L913:
	movl	%ebp, %esi
	call	bn_shl
	jmp	.L907
.L959:
	cmpl	$1, %ecx
	je	.L964
.L1099:
	movq	%r8, %rax
.L957:
	movl	20(%rsp), %r14d
	movl	$1, %r8d
	leal	1(%r14), %esi
	testl	%r14d, %r14d
	movslq	%esi, %rsi
	cmovs	%r8, %rsi
.L966:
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
	jg	.L868
	testl	%edx, %edx
	jne	.L1120
	movq	%rbx, %rsi
	movl	$1, %eax
.L968:
	movl	20(%rsp), %edi
	testl	%edi, %edi
	js	.L969
	leal	1(%rdi), %eax
	xorl	%esi, %esi
	movslq	%eax, %r9
.L971:
	leal	(%rdx,%rsi), %edi
	movl	$48, %r8d
	cmpl	%ecx, %esi
	jnb	.L970
	movzbl	0(%r13,%rsi), %r8d
.L970:
	addq	$1, %rsi
	movb	%r8b, (%rbx,%rdi)
	cmpq	%rsi, %r9
	jne	.L971
	addl	%edx, %eax
.L972:
	movl	16(%rsp), %r10d
	testl	%r10d, %r10d
	je	.L860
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
	jmp	.L974
.L994:
	movl	%eax, %edx
.L974:
	movl	$48, %r8d
	testq	%rsi, %rsi
	js	.L973
	leal	(%r9,%rdx), %eax
	cmpl	%ecx, %eax
	jnb	.L973
	movzbl	0(%r13,%rsi), %r8d
.L973:
	leal	1(%rdx), %eax
	movb	%r8b, (%rbx,%rdx)
	addq	$1, %rsi
	cmpl	%r10d, %eax
	jne	.L994
	movl	16(%rsp), %eax
	addl	%edi, %eax
	jmp	.L860
.L1115:
	jne	.L956
	cmpb	$52, 1584(%rsp)
	jbe	.L956
	negl	%esi
	movb	$49, 1584(%rsp)
	movq	%r8, %rax
	movl	$1, %ecx
	movl	%esi, 20(%rsp)
	jmp	.L957
.L956:
	xorl	%edx, %edx
	xorl	%eax, %eax
	movl	$1, %esi
	movl	$1, %ecx
	movb	$48, 1584(%rsp)
	movl	$0, 20(%rsp)
	jmp	.L966
.L1120:
	movb	$45, (%rbx)
	leaq	1(%rbx), %rsi
	movl	$2, %eax
	jmp	.L968
.L1104:
	subl	$1, %r8d
	jmp	.L885
.L1105:
	movl	16(%rsp), %edi
	movl	$11824, %edx
	movw	%dx, (%rbx)
	leaq	2(%rbx), %rdx
	leal	-1(%rdi), %ecx
	leaq	3(%rbx,%rcx), %rcx
.L888:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.L888
	jmp	.L860
.L969:
	movb	$48, (%rsi)
	jmp	.L972
.L976:
	movl	$1, %edx
	jmp	.L879
.L1116:
	movb	$49, 1584(%rsp)
	movl	%r9d, 20(%rsp)
	jmp	.L965
	.size	hrdbf_fmt_harbour.part.0, .-hrdbf_fmt_harbour.part.0
	.p2align 4
	.type	ddec, @function
ddec:
	subq	$56, %rsp
	xorl	%r8d, %r8d
	movabsq	$-3689348814741910323, %r9
	.p2align 4,,10
	.p2align 3
.L1122:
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
	jbe	.L1132
	cmpl	$19, %r8d
	jbe	.L1122
.L1132:
	leaq	32800(%rdi), %r10
	leaq	32959(%rdi), %rsi
	.p2align 4,,10
	.p2align 3
.L1130:
	movb	%cl, 14(%rsp)
	leal	-1(%r8), %r9d
	movq	%r10, %rax
	movb	$0, 15(%rsp)
	jmp	.L1124
	.p2align 4,,10
	.p2align 3
.L1126:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.L1125
.L1124:
	cmpb	$0, (%rax)
	jne	.L1126
	leaq	14(%rsp), %rdx
	cmpq	%rsi, %rax
	jb	.L1127
	jmp	.L1125
	.p2align 4,,10
	.p2align 3
.L1128:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %rdi
	cmpq	%rsi, %rax
	jnb	.L1125
	movzbl	1(%rdx), %ecx
	movq	%rdi, %rdx
.L1127:
	testb	%cl, %cl
	jne	.L1128
.L1125:
	movb	$0, (%rax)
	testl	%r9d, %r9d
	je	.L1121
	leal	-2(%r8), %eax
	movl	%r9d, %r8d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.L1130
.L1121:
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
.L1140:
	movl	%r8d, %eax
	movzbl	(%rsi,%rax), %ecx
	testb	%cl, %cl
	je	.L1139
	leal	-32(%rcx), %eax
	cmpb	$95, %al
	leaq	32800(%rdi), %rax
	cmovnb	%r9d, %ecx
	jmp	.L1142
	.p2align 4,,10
	.p2align 3
.L1144:
	addq	$1, %rax
	cmpq	%rax, %rdx
	jbe	.L1143
.L1142:
	cmpb	$0, (%rax)
	jne	.L1144
	cmpq	%rdx, %rax
	jnb	.L1143
	movb	%cl, (%rax)
	addq	$1, %rax
.L1143:
	addl	$1, %r8d
	movb	$0, (%rax)
	cmpl	$11, %r8d
	jne	.L1140
.L1139:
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
	jmp	.L1149
	.p2align 4,,10
	.p2align 3
.L1151:
	addq	$1, %rdx
	cmpq	%rdi, %rdx
	jnb	.L1150
.L1149:
	cmpb	$0, (%rdx)
	jne	.L1151
	leaq	14(%rsp), %r8
	cmpq	%rdi, %rdx
	jb	.L1152
	jmp	.L1150
	.p2align 4,,10
	.p2align 3
.L1154:
	movb	%cl, (%rdx)
	addq	$1, %rdx
	leaq	1(%r8), %r9
	cmpq	%rdi, %rdx
	jnb	.L1150
	movzbl	1(%r8), %ecx
	movq	%r9, %r8
.L1152:
	testb	%cl, %cl
	jne	.L1154
.L1150:
	andl	$15, %esi
	movb	$0, (%rdx)
	movzbl	.LC8(%rsi), %edx
	movb	%dl, 14(%rsp)
	jmp	.L1156
	.p2align 4,,10
	.p2align 3
.L1158:
	addq	$1, %rax
	cmpq	%rdi, %rax
	jnb	.L1157
.L1156:
	cmpb	$0, (%rax)
	jne	.L1158
	leaq	14(%rsp), %rdx
	cmpq	%rdi, %rax
	jb	.L1159
	jmp	.L1157
	.p2align 4,,10
	.p2align 3
.L1160:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rdi, %rax
	jnb	.L1157
.L1159:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.L1160
.L1157:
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
	je	.L1169
	movl	16(%rdi), %eax
	movq	$1, 24(%rdi)
	testl	%eax, %eax
	sete	%al
	movb	%al, 39(%rdi)
	movb	%al, 38(%rdi)
	xorl	%eax, %eax
.L1169:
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
	je	.L1172
	xorl	%r8d, %r8d
	testq	%rsi, %rsi
	je	.L1172
	movb	$0, 38(%rdi)
	movq	24(%rdi), %rdx
	jle	.L1174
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
.L1176:
	movl	$1, %edx
	testl	%edi, %edi
	jne	.L1186
	movb	%dl, 39(%rax)
	xorl	%r8d, %r8d
.L1172:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1174:
	movq	%rsi, %rcx
	negq	%rcx
	cmpq	%rcx, %rdx
	ja	.L1177
	xorl	%edx, %edx
	movq	$1, 24(%rdi)
	xorl	%r8d, %r8d
	movb	$1, 38(%rdi)
	movb	%dl, 39(%rax)
	jmp	.L1172
	.p2align 4,,10
	.p2align 3
.L1186:
	cmpq	%rdi, 24(%rax)
	seta	%dl
	xorl	%r8d, %r8d
	movb	%dl, 39(%rax)
	jmp	.L1172
	.p2align 4,,10
	.p2align 3
.L1177:
	addq	%rsi, %rdx
	movq	%rdx, 24(%rdi)
	movl	16(%rdi), %edi
	jmp	.L1176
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
	je	.L1315
	testl	%esi, %esi
	je	.L1316
	movq	%rdx, %rcx
	movzwl	36(%rdi), %edx
	movq	%rdi, %rax
	cmpl	%esi, %edx
	jb	.L1316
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
	ja	.L1316
	movzwl	34(%rax), %r10d
	subq	$1, %rdx
	movzwl	78(%rsi), %esi
	imulq	%r10, %rdx
	movzwl	32(%rax), %r10d
	addq	%r10, %rsi
	addq	%rsi, %rdx
	addq	(%rax), %rdx
	cmpb	$67, %dil
	je	.L1318
	movl	%edi, %esi
	andl	$-9, %esi
	cmpb	$70, %sil
	je	.L1319
	movzbl	(%rdx), %esi
	cmpb	$77, %dil
	je	.L1320
	cmpb	$68, %dil
	je	.L1321
	cmpb	$4, %r9b
	jne	.L1220
	cmpb	$73, %dil
	je	.L1322
.L1222:
	cmpb	$66, %dil
	je	.L1323
	subl	$61, %edi
	cmpb	$23, %dil
	jbe	.L1324
.L1233:
	movl	%esi, %eax
	andl	$-33, %eax
	cmpb	$84, %al
	je	.L1234
	cmpb	$89, %al
	je	.L1234
	movl	%esi, %eax
	andl	$-9, %eax
	cmpb	$102, %al
	je	.L1316
	leal	-32(%rsi), %ecx
	movl	$5, %r8d
	cmpb	$46, %cl
	ja	.L1315
	movabsq	$-70645769568258, %rax
	sarq	%cl, %rax
	testb	$1, %al
	jne	.L1315
	.p2align 4,,10
	.p2align 3
.L1316:
	xorl	%r8d, %r8d
.L1315:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1220:
	cmpb	$73, %dil
	jne	.L1222
	movq	(%rdx), %rax
	testb	%r8b, %r8b
	movl	$20, %edx
	movq	%rax, 16(%rcx)
	leal	21(%r8), %eax
	cmove	%edx, %eax
	xorl	%r8d, %r8d
	movb	%al, 1(%rcx)
	jmp	.L1315
	.p2align 4,,10
	.p2align 3
.L1318:
	movq	%rdx, 8(%rcx)
	xorl	%r8d, %r8d
	jmp	.L1315
	.p2align 4,,10
	.p2align 3
.L1324:
	movq	$-8388618, %rax
	btq	%rdi, %rax
	jc	.L1233
	movl	(%rdx), %eax
	movl	4(%rdx), %edx
	xorl	%r8d, %r8d
	salq	$32, %rax
	orq	%rdx, %rax
	movq	%rax, 48(%rcx)
	jmp	.L1315
	.p2align 4,,10
	.p2align 3
.L1319:
	movzbl	%r9b, %esi
	xorl	%eax, %eax
	testl	%esi, %esi
	je	.L1316
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	jmp	.L1192
	.p2align 4,,10
	.p2align 3
.L1194:
	leal	1(%rax), %r10d
	addq	$1, %rax
	cmpl	%eax, %esi
	jbe	.L1193
.L1192:
	movzbl	(%rdx,%rax), %r9d
	movl	%eax, %r10d
	cmpb	$32, %r9b
	je	.L1194
	jmp	.L1195
	.p2align 4,,10
	.p2align 3
.L1241:
	movl	%edi, %esi
.L1195:
	cmpl	%esi, %r10d
	jnb	.L1193
	leal	-1(%rsi), %eax
	cmpb	$32, (%rdx,%rax)
	movq	%rax, %rdi
	je	.L1241
	movabsq	$9223372036854775807, %rbx
	leal	-43(%r9), %eax
	xorl	%ebp, %ebp
	testb	$-3, %al
	jne	.L1238
.L1237:
	movabsq	$-9223372036854775808, %rbx
	xorl	%ebp, %ebp
	addl	$1, %r10d
	movabsq	$9223372036854775807, %rax
	cmpb	$45, %r9b
	cmovne	%rax, %rbx
	sete	%bpl
.L1197:
	cmpl	%esi, %r10d
	jnb	.L1249
	leal	-1(%rsi), %edi
.L1238:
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
	jmp	.L1200
	.p2align 4,,10
	.p2align 3
.L1326:
	testl	%r11d, %r11d
	jne	.L1267
	movl	$1, %r11d
.L1198:
	addq	$1, %r9
	cmpq	%rdi, %r9
	je	.L1325
.L1200:
	movzbl	(%r9), %eax
	movq	%rax, %rsi
	cmpb	$46, %al
	je	.L1326
.L1267:
	subl	$48, %eax
	cmpl	$9, %eax
	ja	.L1249
	movl	%eax, %r14d
	movq	%rbx, %rdx
	subq	%r14, %rdx
	movq	%rdx, %rax
	mulq	%r13
	shrq	$3, %rdx
	cmpq	%r10, %rdx
	jb	.L1252
	leaq	(%r10,%r10,4), %rax
	movl	$1, %edx
	leaq	-48(%rsi,%rax,2), %r10
	testl	%r11d, %r11d
	je	.L1198
	addl	$1, %r12d
	movl	%r11d, %edx
	jmp	.L1198
	.p2align 4,,10
	.p2align 3
.L1323:
	movsd	(%rdx), %xmm2
	movapd	%xmm2, %xmm0
	testl	%r8d, %r8d
	je	.L1225
	movsd	.LC0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1226:
	mulsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%r8d, %eax
	jne	.L1226
.L1225:
	comisd	.LC10(%rip), %xmm0
	movb	$20, 1(%rcx)
	ja	.L1227
	movsd	.LC11(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.L1227
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.L1327
	addsd	.LC12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rax
.L1232:
	movq	%rax, 16(%rcx)
	xorl	%r8d, %r8d
	jmp	.L1315
	.p2align 4,,10
	.p2align 3
.L1234:
	movb	$1, 56(%rcx)
	xorl	%r8d, %r8d
	jmp	.L1315
	.p2align 4,,10
	.p2align 3
.L1227:
	movb	$1, 24(%rcx)
	xorl	%r8d, %r8d
	movsd	%xmm2, 32(%rcx)
	jmp	.L1315
	.p2align 4,,10
	.p2align 3
.L1193:
	cmpl	%esi, %r10d
	je	.L1189
	movabsq	$9223372036854775807, %rbx
	movl	%r10d, %eax
	xorl	%ebp, %ebp
	movzbl	(%rdx,%rax), %r9d
	leal	-43(%r9), %eax
	testb	$-3, %al
	je	.L1237
	jmp	.L1197
	.p2align 4,,10
	.p2align 3
.L1189:
	xorl	%r8d, %r8d
.L1187:
	popq	%rbx
	movl	%r8d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L1320:
	xorl	%r8d, %r8d
	cmpb	$4, %r9b
	je	.L1328
	.p2align 4,,10
	.p2align 3
.L1208:
	movzbl	(%rdx,%r8), %esi
	movl	%r8d, %edi
	cmpb	$32, %sil
	jne	.L1329
	addq	$1, %r8
	cmpq	$10, %r8
	jne	.L1208
	jmp	.L1316
	.p2align 4,,10
	.p2align 3
.L1321:
	leaq	8(%rdx), %rsi
	movq	%rdx, %rax
	.p2align 4,,10
	.p2align 3
.L1217:
	cmpb	$32, (%rax)
	jne	.L1257
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.L1217
	jmp	.L1316
	.p2align 4,,10
	.p2align 3
.L1325:
	testl	%edx, %edx
	je	.L1249
	movzbl	%r8b, %esi
	movl	$5, %r8d
	cmpl	%r12d, %esi
	jb	.L1187
	leal	1(%r12), %eax
	jbe	.L1201
	movabsq	$922337203685477580, %rdi
	cmpq	%rdi, %r10
	jbe	.L1202
	jmp	.L1252
	.p2align 4,,10
	.p2align 3
.L1203:
	cmpq	%rdi, %r10
	ja	.L1252
.L1202:
	leaq	(%r10,%r10,4), %r10
	movl	%eax, %edx
	addl	$1, %eax
	addq	%r10, %r10
	cmpl	%edx, %esi
	jne	.L1203
	testl	%ebp, %ebp
	jne	.L1236
.L1205:
	movq	%r10, %rax
.L1206:
	movq	%rax, 16(%rcx)
	xorl	%r8d, %r8d
	jmp	.L1187
	.p2align 4,,10
	.p2align 3
.L1252:
	movl	$4, %r8d
	jmp	.L1187
	.p2align 4,,10
	.p2align 3
.L1249:
	movl	$5, %r8d
	jmp	.L1187
.L1322:
	movslq	(%rdx), %rax
	testb	%r8b, %r8b
	movl	$10, %edx
	movq	%rax, 16(%rcx)
	leal	11(%r8), %eax
	cmove	%edx, %eax
	xorl	%r8d, %r8d
	movb	%al, 1(%rcx)
	jmp	.L1315
.L1257:
	xorl	%edi, %edi
	.p2align 4,,10
	.p2align 3
.L1216:
	movzbl	(%rdx), %eax
	leal	-48(%rax), %r8d
	cmpb	$9, %r8b
	ja	.L1258
	leal	(%rdi,%rdi,4), %edi
	addq	$1, %rdx
	leal	-48(%rax,%rdi,2), %edi
	cmpq	%rdx, %rsi
	jne	.L1216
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
	ja	.L1315
	cmpl	$9999, %edi
	jbe	.L1315
	testl	%r9d, %r9d
	je	.L1315
	movzbl	days.1(%rdx), %r10d
	cmpl	$2, %eax
	je	.L1330
.L1218:
	movl	$5, %r8d
	cmpl	%r10d, %r9d
	ja	.L1315
	movl	%edi, 40(%rcx)
	xorl	%r8d, %r8d
	jmp	.L1315
.L1329:
	xorl	%r8d, %r8d
	jmp	.L1211
	.p2align 4,,10
	.p2align 3
.L1331:
	subl	$48, %esi
	leaq	(%r8,%r8,4), %r8
	addl	$1, %edi
	movslq	%esi, %rsi
	leaq	(%rsi,%r8,2), %r8
	cmpl	$10, %edi
	je	.L1209
	movl	%edi, %esi
	movzbl	(%rdx,%rsi), %esi
.L1211:
	leal	-48(%rsi), %r9d
	cmpb	$9, %r9b
	jbe	.L1331
.L1258:
	movl	$5, %r8d
	jmp	.L1315
.L1328:
	movl	(%rdx), %r8d
.L1209:
	testq	%r8, %r8
	je	.L1316
	movq	56(%rax), %rdx
	movq	%rdx, %rsi
	shrq	$9, %rsi
	cmpq	%rsi, %r8
	ja	.L1316
	salq	$9, %r8
	cmpq	%r8, %rdx
	jbe	.L1316
	movq	48(%rax), %rsi
	movq	%r8, %rax
	.p2align 4,,10
	.p2align 3
.L1212:
	cmpb	$26, (%rsi,%rax)
	je	.L1213
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L1212
.L1213:
	addq	%r8, %rsi
	subq	%r8, %rax
	xorl	%r8d, %r8d
	movq	%rsi, 8(%rcx)
	movq	%rax, 64(%rcx)
	jmp	.L1315
.L1327:
	subsd	.LC12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rax
	jmp	.L1232
.L1330:
	movl	$3518437209, %eax
	imulq	%rax, %rsi
	shrq	$45, %rsi
	testb	$3, %sil
	jne	.L1218
	movl	$100, %r8d
	movl	%esi, %eax
	xorl	%edx, %edx
	divl	%r8d
	testl	%edx, %edx
	jne	.L1219
	movl	$400, %r8d
	movl	%esi, %eax
	xorl	%edx, %edx
	divl	%r8d
	testl	%edx, %edx
	jne	.L1218
.L1219:
	addl	$1, %r10d
	jmp	.L1218
.L1201:
	testl	%ebp, %ebp
	je	.L1205
	movl	$1, %edx
	movq	%r10, %rax
	salq	$63, %rdx
	cmpq	%rdx, %r10
	je	.L1206
.L1236:
	movq	%r10, %rax
	negq	%rax
	jmp	.L1206
	.size	hrdbf_get, .-hrdbf_get
	.p2align 4
	.globl	hrdbf_deleted
	.type	hrdbf_deleted, @function
hrdbf_deleted:
	endbr64
	cmpb	$0, 40(%rdi)
	movl	$6, %eax
	je	.L1332
	movq	24(%rdi), %rax
	movl	16(%rdi), %ecx
	xorl	%edx, %edx
	cmpq	%rcx, %rax
	ja	.L1334
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	(%rdi), %rax
	cmpb	$42, (%rax,%rdx)
	sete	%dl
.L1334:
	movb	%dl, (%rsi)
	xorl	%eax, %eax
.L1332:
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
	.string	"' width must be 4 or 10 with no decimals"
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
	jbe	.L1457
	movzbl	(%rsi), %eax
	movq	%rsi, %rbx
	movq	%rdx, %r12
	movq	%rcx, %r13
	cmpb	$3, %al
	je	.L1340
	testq	%rcx, %rcx
	je	.L1397
	cmpb	$-125, %al
	jne	.L1397
.L1340:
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
	jbe	.L1342
	movzwl	%r14w, %eax
	movq	%rax, 8(%rsp)
	cmpq	%r12, %rax
	ja	.L1342
	testl	%edi, %edi
	je	.L1342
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
.L1378:
	cmpb	$13, (%r9)
	je	.L1458
	cmpq	32(%rsp), %r13
	je	.L1459
	movzwl	hrdbf_open_tmp+36(%rip), %r14d
	cmpw	$2046, %r14w
	je	.L1460
	leal	1(%r14), %edx
	movq	%r14, %r8
	movzwl	%r14w, %r15d
	xorl	%eax, %eax
	movw	%dx, hrdbf_open_tmp+36(%rip)
	salq	$4, %r8
	.p2align 4,,10
	.p2align 3
.L1350:
	movzbl	(%r9,%rax), %ecx
	movb	%cl, hrdbf_open_tmp+64(%r8,%rax)
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L1350
	movq	%r15, %rax
	salq	$4, %rax
	movzbl	hrdbf_open_tmp+64(%rax), %r11d
	testb	%r11b, %r11b
	je	.L1351
	movzwl	%dx, %eax
	cmpw	$1, %dx
	jbe	.L1352
	leal	-1(%rax), %r10d
	leaq	hrdbf_open_tmp+65(%r8), %rbx
	xorl	%esi, %esi
	salq	$4, %r10
	leaq	hrdbf_open_tmp+75(%r8), %rdi
	.p2align 4,,10
	.p2align 3
.L1353:
	movq	%rbx, %rax
	movl	%r11d, %edx
	jmp	.L1356
	.p2align 4,,10
	.p2align 3
.L1462:
	movzbl	(%rax), %edx
	addq	$1, %rax
.L1356:
	movq	%rax, %rcx
	subq	%r8, %rcx
	cmpb	%dl, -1(%rcx,%rsi)
	jne	.L1461
	cmpq	%rdi, %rax
	jne	.L1462
	movl	$.LC65, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC66, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1337
	.p2align 4,,10
	.p2align 3
.L1342:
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
.L1337:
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
.L1461:
	addq	$16, %rsi
	cmpq	%r10, %rsi
	jne	.L1353
.L1352:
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
	je	.L1463
	cmpb	$67, %dl
	je	.L1464
	cmpb	$78, %dl
	je	.L1465
	cmpb	$70, %dl
	je	.L1466
	cmpb	$76, %dl
	je	.L1467
	cmpb	$68, %dl
	je	.L1468
	cmpq	$0, 40(%rsp)
	je	.L1366
	cmpb	$77, %dl
	je	.L1469
.L1366:
	cmpb	$73, %dl
	je	.L1470
	cmpb	$66, %dl
	je	.L1471
	cmpb	$64, %dl
	je	.L1403
	cmpb	$84, %dl
	je	.L1403
	cmpb	$61, %dl
	jne	.L1374
	salq	$4, %r15
	cmpw	$8, hrdbf_open_tmp+76(%r15)
	jne	.L1375
	cmpb	$4, 18(%r9)
	je	.L1359
.L1375:
	movl	$.LC46, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$1, %eax
	jmp	.L1337
	.p2align 4,,10
	.p2align 3
.L1457:
	movl	$.LC15, %esi
	call	dset
	movl	$1, %eax
	jmp	.L1337
.L1397:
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
	jmp	.L1337
.L1464:
	testb	%sil, %sil
	jne	.L1472
.L1359:
	addl	%eax, %r12d
	cmpl	$65535, %r12d
	ja	.L1473
	addq	$32, %r13
	addq	$32, %r9
	cmpq	%r13, 8(%rsp)
	ja	.L1378
	movl	$.LC50, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$1, %eax
	jmp	.L1337
.L1467:
	cmpw	$1, 12(%rcx)
	je	.L1359
	movl	$.LC34, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC35, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1337
	.p2align 4,,10
	.p2align 3
.L1465:
	cmpb	%sil, %al
	jbe	.L1398
	cmpb	$17, %sil
	jbe	.L1359
.L1398:
	movl	$.LC29, %esi
.L1456:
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
	jmp	.L1337
	.p2align 4,,10
	.p2align 3
.L1466:
	cmpb	%sil, %al
	jbe	.L1399
	cmpb	$17, %sil
	jbe	.L1359
.L1399:
	movl	$.LC33, %esi
	jmp	.L1456
	.p2align 4,,10
	.p2align 3
.L1468:
	cmpw	$8, 12(%rcx)
	je	.L1359
	movl	$.LC36, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC37, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1337
	.p2align 4,,10
	.p2align 3
.L1459:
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
	jmp	.L1337
.L1460:
	movl	$.LC23, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$4, %eax
	jmp	.L1337
.L1458:
	movzwl	hrdbf_open_tmp+36(%rip), %r10d
	movl	%r12d, %ecx
	movq	%r13, %rax
	movzwl	48(%rsp), %r14d
	movq	56(%rsp), %rbx
	movq	64(%rsp), %r12
	movq	40(%rsp), %r13
	testw	%r10w, %r10w
	je	.L1474
	addq	$1, %rax
	cmpl	%ecx, 24(%rsp)
	je	.L1380
	jmp	.L1475
	.p2align 4,,10
	.p2align 3
.L1381:
	addq	$1, %rax
	cmpb	$0, -1(%rbx,%rax)
	jne	.L1476
.L1380:
	cmpq	%rax, 8(%rsp)
	ja	.L1381
	movl	%ecx, %r11d
	movq	%r12, %rax
	xorl	%edx, %edx
	subq	8(%rsp), %rax
	divq	%r11
	movl	16(%rsp), %r9d
	cmpq	%rax, %r9
	ja	.L1477
	movq	%r9, %rax
	imulq	%r11, %rax
	addq	8(%rsp), %rax
	cmpq	%rax, %r12
	je	.L1383
	movq	%r12, %rdx
	subq	%rax, %rdx
	cmpq	$1, %rdx
	jne	.L1384
	cmpb	$26, (%rbx,%rax)
	je	.L1383
.L1384:
	movl	$.LC58, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$1, %eax
	jmp	.L1337
.L1351:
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
	jmp	.L1337
.L1470:
	leal	-4(%rax), %edx
	andl	$251, %edx
	jne	.L1401
	cmpb	$17, %sil
	jbe	.L1359
.L1401:
	movl	$.LC40, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC41, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1337
	.p2align 4,,10
	.p2align 3
.L1463:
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
	jmp	.L1337
.L1403:
	cmpb	$8, %al
	je	.L1359
	movl	$.LC44, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC45, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1337
	.p2align 4,,10
	.p2align 3
.L1471:
	cmpb	$17, %sil
	ja	.L1402
	cmpb	$8, %al
	je	.L1359
.L1402:
	movl	$.LC42, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC43, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1337
	.p2align 4,,10
	.p2align 3
.L1469:
	cmpb	$4, %al
	setne	%cl
	cmpb	$10, %al
	setne	%dl
	testb	%dl, %cl
	jne	.L1400
	testb	%sil, %sil
	je	.L1359
.L1400:
	movl	$.LC38, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC39, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1337
.L1476:
	movl	$.LC54, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$1, %eax
	jmp	.L1337
.L1473:
	movl	$.LC49, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$4, %eax
	jmp	.L1337
.L1472:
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
	jmp	.L1337
.L1475:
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
	jmp	.L1337
.L1474:
	movl	$.LC51, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$1, %eax
	jmp	.L1337
.L1374:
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
	jmp	.L1337
.L1383:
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
	je	.L1393
	movb	%cl, 40(%rsp)
	movl	%r10d, %r15d
	xchgq	%r11, %r13
	movq	%r12, %r10
	movq	%r9, %r12
	movq	%rbx, %r9
	movq	%r8, %rbx
	movq	%rbp, %r8
.L1392:
	movq	24(%rsp), %rax
	addq	$1, %rbx
	movzbl	(%rax), %eax
	movb	%al, 8(%rsp)
	cmpb	$32, %al
	je	.L1387
	cmpb	$42, %al
	jne	.L1478
.L1387:
	movl	$1, %esi
	movq	%rbx, hrdbf_open_tmp+24(%rip)
	movq	%rbx, %rbp
	movl	%esi, %ebx
	jmp	.L1391
.L1388:
	addl	$1, %ebx
	cmpl	%ebx, 32(%rsp)
	jb	.L1479
.L1391:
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
	je	.L1388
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
	je	.L1480
.L1390:
	cmpb	$42, 8(%rsp)
	jne	.L1337
	movl	$.LC64, %esi
	movq	%rbp, %rdi
	movl	%eax, (%rsp)
	call	dcat
	movl	(%rsp), %eax
	jmp	.L1337
.L1479:
	addq	%r13, 24(%rsp)
	movq	%rbp, %rbx
	cmpq	%rbp, %r12
	jne	.L1392
	movzbl	40(%rsp), %ecx
	movq	%r10, %r12
	movq	%r8, %rbp
	movq	%r9, %rbx
	movl	%r15d, %r10d
	movq	%r11, %r13
.L1393:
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
.L1386:
	cmpl	%ecx, %esi
	jbe	.L1481
	leaq	-11(%rax), %rdx
.L1394:
	movzbl	hrdbf_open_tmp(%rdx), %edi
	movb	%dil, 0(%rbp,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.L1394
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
	jmp	.L1386
.L1477:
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
	jmp	.L1337
.L1481:
	movb	$1, 40(%rbp)
	xorl	%eax, %eax
	jmp	.L1337
.L1478:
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
	jmp	.L1337
.L1480:
	movl	$.LC63, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	(%rsp), %eax
	jmp	.L1390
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
	jbe	.L1503
	movl	$4, %eax
	cmpl	$17, %edx
	jne	.L1485
.L1503:
	cmpl	$12, %edx
	je	.L1510
	cmpl	$5, %edx
	je	.L1489
	shrq	$8, %rdi
	movl	$4, %eax
	jne	.L1511
	xorl	%eax, %eax
	cmpl	$11, %edx
	jne	.L1485
	movl	$4, %eax
	cmpq	$99991231, %rsi
	ja	.L1485
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.L1485
	movabsq	$3777893186295716171, %rdx
	movq	%rsi, %rax
	mulq	%rdx
	movl	$4, %eax
	movq	%rdx, %rcx
	shrq	$11, %rcx
	leal	-1(%rcx), %edx
	cmpl	$9998, %edx
	ja	.L1485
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
	je	.L1502
	cmpl	$11, %edx
	ja	.L1502
	movl	days.0(,%rdx,4), %eax
	cmpl	$2, %r8d
	je	.L1512
.L1491:
	cmpl	%esi, %eax
	setb	%al
	movzbl	%al, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1510:
	movq	%rdi, %rcx
	movl	$4, %eax
	shrq	$32, %rcx
	jne	.L1485
	movq	%rdi, %rdx
	shrq	$16, %rdx
	jne	.L1513
.L1485:
	ret
	.p2align 4,,10
	.p2align 3
.L1489:
	movabsq	$-9223372036854775803, %rax
	cmpq	%rax, %rdi
	setne	%al
	shrq	$63, %rdi
	andl	%edi, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1513:
	testb	$-1, %dh
	jne	.L1485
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
.L1511:
	ret
	.p2align 4,,10
	.p2align 3
.L1502:
	movl	$4, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1512:
	testb	$3, %cl
	jne	.L1491
	imull	$-1030792151, %ecx, %ecx
	movl	%ecx, %edx
	rorl	$2, %edx
	cmpl	$42949672, %edx
	jbe	.L1492
	addl	$1, %eax
	jmp	.L1491
.L1492:
	rorl	$4, %ecx
	cmpl	$10737419, %ecx
	adcl	$0, %eax
	jmp	.L1491
	.size	hrv_validate, .-hrv_validate
	.p2align 4
	.globl	hrv_valtype
	.type	hrv_valtype, @function
hrv_valtype:
	endbr64
	movzbl	%dil, %edx
	movl	$63, %eax
	cmpb	$17, %dil
	ja	.L1514
	movzbl	CSWTCH.779(%rdx), %eax
.L1514:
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
	jne	.L1517
	movzbl	%r9b, %edx
	cmpb	$12, %r9b
	je	.L1527
	testl	%edx, %edx
	je	.L1520
	cmpl	$9, %edx
	je	.L1520
	movl	$1, %eax
.L1517:
	ret
	.p2align 4,,10
	.p2align 3
.L1527:
	testl	$65280, %r9d
	jne	.L1528
.L1520:
	movq	%r10, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.L1528:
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
	jne	.L1529
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1529
	movzbl	%r9b, %r13d
	movzbl	%r11b, %r12d
	cmpb	$11, %r9b
	jne	.L1531
	cmpl	$11, %r12d
	jne	.L1531
.L1542:
	xorl	%edx, %edx
	cmpq	%rbp, %r10
	sete	%dl
	movl	%edx, (%rbx)
.L1529:
	addq	$40, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L1531:
	cmpl	$1, %r13d
	je	.L1545
	cmpl	$1, %r12d
	je	.L1545
	cmpl	$3, %r13d
	jne	.L1534
	cmpl	$3, %r12d
	jne	.L1534
	testq	%r10, %r10
	sete	%dl
	testq	%rbp, %rbp
	setne	%cl
	xorl	%ecx, %edx
	movzbl	%dl, %edx
	movl	%edx, (%rbx)
	jmp	.L1529
	.p2align 4,,10
	.p2align 3
.L1545:
	xorl	%edx, %edx
	cmpl	%r13d, %r12d
	sete	%dl
	movl	%edx, (%rbx)
	jmp	.L1529
	.p2align 4,,10
	.p2align 3
.L1534:
	movq	%r9, %rdi
	movq	%r10, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1538
	cmpl	$12, %r13d
	je	.L1568
	testl	%r13d, %r13d
	je	.L1537
	cmpl	$9, %r13d
	jne	.L1538
.L1537:
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1538
	cmpl	$12, %r12d
	je	.L1569
	testl	%r12d, %r12d
	je	.L1542
	cmpl	$9, %r12d
	je	.L1542
	.p2align 4,,10
	.p2align 3
.L1538:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r10, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	je	.L1570
.L1544:
	movl	$1, %eax
	jmp	.L1529
	.p2align 4,,10
	.p2align 3
.L1568:
	testl	$65280, %r9d
	je	.L1537
	jmp	.L1538
	.p2align 4,,10
	.p2align 3
.L1570:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L1544
	xorl	%edx, %edx
	movsd	16(%rsp), %xmm0
	ucomisd	24(%rsp), %xmm0
	setnp	%dl
	cmovne	%eax, %edx
	movl	%edx, (%rbx)
	jmp	.L1529
	.p2align 4,,10
	.p2align 3
.L1569:
	testl	$65280, %r11d
	je	.L1542
	jmp	.L1538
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
	jne	.L1571
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	je	.L1592
.L1571:
	addq	$40, %rsp
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L1592:
	movq	%r9, %rdi
	movq	%r12, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1573
	movzbl	%r9b, %eax
	cmpb	$12, %r9b
	je	.L1593
	testl	%eax, %eax
	je	.L1575
	cmpl	$9, %eax
	je	.L1575
	.p2align 4,,10
	.p2align 3
.L1573:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r12, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	je	.L1594
.L1581:
	addq	$40, %rsp
	movl	$1, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L1594:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L1581
	movsd	16(%rsp), %xmm1
	movsd	24(%rsp), %xmm0
	movq	$-1, %rdx
	comisd	%xmm1, %xmm0
	ja	.L1582
	xorl	%edx, %edx
	comisd	%xmm0, %xmm1
	seta	%dl
.L1582:
	movq	%rdx, (%r11)
	jmp	.L1571
	.p2align 4,,10
	.p2align 3
.L1593:
	testl	$65280, %r9d
	jne	.L1573
.L1575:
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1573
	movzbl	%r10b, %edx
	cmpb	$12, %r10b
	je	.L1595
	testl	%edx, %edx
	je	.L1578
	cmpl	$9, %edx
	jne	.L1573
.L1578:
	xorl	%edx, %edx
	cmpq	%rbp, %r12
	movq	$-1, %rcx
	setg	%dl
	cmovl	%rcx, %rdx
	movq	%rdx, (%r11)
	jmp	.L1571
	.p2align 4,,10
	.p2align 3
.L1595:
	testl	$65280, %r10d
	je	.L1578
	jmp	.L1573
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
	jne	.L1596
	movzbl	%r9b, %ecx
	cmpb	$17, %r9b
	ja	.L1600
	movl	$1, %edx
	salq	%cl, %rdx
	testl	$137737, %edx
	jne	.L1598
	cmpl	$1, %ecx
	je	.L1601
.L1600:
	movl	$1, %eax
.L1596:
	ret
	.p2align 4,,10
	.p2align 3
.L1598:
	xorl	%edx, %edx
	testq	%r10, %r10
	sete	%dl
	movl	%edx, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.L1601:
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
	jne	.L1602
	movq	%r11, %rcx
	movzbl	%r10b, %eax
	cmpb	$11, %r10b
	je	.L1649
	cmpl	$12, %eax
	jne	.L1628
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
.L1610:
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
	ja	.L1610
	cmpl	%r12d, %r10d
	jb	.L1650
	movl	$1, %esi
.L1611:
	leal	1(%rsi,%r10), %eax
.L1612:
	movq	%r11, %rdx
	shrq	$63, %rdx
	addl	%edx, %eax
	movl	%r14d, %edx
	cmpq	%rbx, %rdx
	ja	.L1613
	movq	%rdx, 0(%rbp)
	cmpl	%r14d, %eax
	ja	.L1651
	subl	%eax, %r14d
	je	.L1621
	leal	-1(%r14), %edx
	movq	%r9, %rax
	leaq	1(%r9,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.L1620:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L1620
.L1621:
	testq	%r11, %r11
	jns	.L1619
	movl	%r14d, %eax
	addl	$1, %r14d
	movb	$45, (%r9,%rax)
.L1619:
	testl	%esi, %esi
	je	.L1622
	leal	-1(%rsi,%r10), %eax
	leal	(%r14,%rax), %edi
	jmp	.L1624
	.p2align 4,,10
	.p2align 3
.L1632:
	movl	%edx, %eax
.L1624:
	movl	%edi, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%r12d, %eax
	jnb	.L1623
	movl	%eax, %ecx
	movzbl	(%rsp,%rcx), %ecx
.L1623:
	movb	%cl, (%r9,%rdx)
	leal	-1(%rax), %edx
	cmpl	%r10d, %eax
	jne	.L1632
	addl	%esi, %r14d
.L1622:
	testl	%r10d, %r10d
	je	.L1602
	movl	%r14d, %eax
	leal	(%r14,%r10), %esi
	movb	$46, (%r9,%rax)
	leal	-1(%r10), %eax
	.p2align 4,,10
	.p2align 3
.L1626:
	movl	%esi, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%r12d, %eax
	jnb	.L1625
	movl	%eax, %ecx
	movzbl	(%rsp,%rcx), %ecx
.L1625:
	movb	%cl, (%r9,%rdx)
	subl	$1, %eax
	jnb	.L1626
.L1602:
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
.L1649:
	cmpq	$7, %rbx
	jbe	.L1613
	movq	$8, 0(%rbp)
	testq	%r11, %r11
	jne	.L1606
	movl	$36, %edx
	.p2align 4,,10
	.p2align 3
.L1608:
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
	jne	.L1608
	jmp	.L1602
	.p2align 4,,10
	.p2align 3
.L1628:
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
.L1650:
	movl	%r12d, %esi
	subl	%r10d, %esi
	testl	%r10d, %r10d
	jne	.L1611
	movl	%esi, %eax
	jmp	.L1612
	.p2align 4,,10
	.p2align 3
.L1613:
	movl	$3, %r8d
	jmp	.L1602
	.p2align 4,,10
	.p2align 3
.L1606:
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
	jmp	.L1602
	.p2align 4,,10
	.p2align 3
.L1651:
	testl	%r14d, %r14d
	je	.L1602
	leal	-1(%r14), %eax
	leaq	1(%r9,%rax), %rax
	.p2align 4,,10
	.p2align 3
.L1616:
	movb	$42, (%r9)
	addq	$1, %r9
	cmpq	%r9, %rax
	jne	.L1616
	jmp	.L1602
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
	jne	.L1652
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1652
	leal	-43(%rbx), %eax
	movq	%r9, %r14
	andl	$-3, %eax
	movl	%eax, %r15d
	je	.L1692
	cmpl	$42, %ebx
	je	.L1692
	cmpl	$47, %ebx
	je	.L1667
	cmpl	$37, %ebx
	je	.L1694
	movl	$1, %r10d
	cmpl	$94, %ebx
	je	.L1694
.L1652:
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
.L1692:
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1667
	movzbl	%r11b, %eax
	cmpb	$12, %r11b
	je	.L1715
	testl	%eax, %eax
	je	.L1658
	cmpl	$9, %eax
	je	.L1658
	.p2align 4,,10
	.p2align 3
.L1667:
	leaq	16(%rsp), %rcx
	leaq	32(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1652
	leaq	24(%rsp), %rcx
	leaq	40(%rsp), %rdx
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1652
	movsd	40(%rsp), %xmm1
	cmpl	$43, %ebx
	je	.L1716
	testl	%r15d, %r15d
	je	.L1717
	cmpl	$42, %ebx
	je	.L1718
	ucomisd	.LC9(%rip), %xmm1
	jp	.L1693
	je	.L1687
.L1693:
	movsd	32(%rsp), %xmm0
	movl	$517, %eax
	divsd	%xmm1, %xmm0
.L1670:
	movq	%rax, (%r14)
	movsd	%xmm0, 8(%r14)
	jmp	.L1652
	.p2align 4,,10
	.p2align 3
.L1715:
	testl	$65280, %r11d
	jne	.L1667
.L1658:
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1667
	movzbl	%r12b, %eax
	cmpb	$12, %r12b
	je	.L1719
	testl	%eax, %eax
	je	.L1661
	cmpl	$9, %eax
	jne	.L1667
.L1661:
	movq	$0, (%r14)
	cmpl	$43, %ebx
	je	.L1720
	testl	%r15d, %r15d
	je	.L1721
	imulq	%rbp, %r13
	movq	%r13, 8(%r14)
	jmp	.L1652
	.p2align 4,,10
	.p2align 3
.L1694:
	movq	%rsp, %rcx
	leaq	8(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1652
	leaq	4(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1652
	movsd	16(%rsp), %xmm0
	cmpl	$37, %ebx
	jne	.L1676
	ucomisd	.LC9(%rip), %xmm0
	jp	.L1677
	jne	.L1677
	movq	$0, (%r14)
	movq	$0, 8(%r14)
	jmp	.L1652
	.p2align 4,,10
	.p2align 3
.L1719:
	testl	$65280, %r12d
	je	.L1661
	jmp	.L1667
	.p2align 4,,10
	.p2align 3
.L1718:
	movl	$255, %edx
	movl	24(%rsp), %eax
	addl	16(%rsp), %eax
	cmpl	%edx, %eax
	movsd	32(%rsp), %xmm0
	cmova	%rdx, %rax
	mulsd	%xmm1, %xmm0
	salq	$8, %rax
	orq	$5, %rax
	jmp	.L1670
	.p2align 4,,10
	.p2align 3
.L1687:
	movl	$5, %r10d
	jmp	.L1652
	.p2align 4,,10
	.p2align 3
.L1716:
	addsd	32(%rsp), %xmm1
	movapd	%xmm1, %xmm0
.L1713:
	movl	24(%rsp), %eax
	movl	16(%rsp), %edx
	cmpl	%edx, %eax
	cmovb	%rdx, %rax
	salq	$8, %rax
	orq	$5, %rax
	jmp	.L1670
	.p2align 4,,10
	.p2align 3
.L1717:
	movsd	32(%rsp), %xmm0
	subsd	%xmm1, %xmm0
	jmp	.L1713
	.p2align 4,,10
	.p2align 3
.L1720:
	addq	%rbp, %r13
	movq	%r13, 8(%r14)
	jmp	.L1652
.L1676:
	movsd	8(%rsp), %xmm1
	movq	%xmm0, %rcx
	movabsq	$9223372036854775807, %rax
	movq	%xmm1, %rsi
	movq	%xmm1, %rdx
	andq	%rax, %rsi
	andq	%rcx, %rax
	testq	%rdx, %rdx
	js	.L1722
	testq	%rsi, %rsi
	jne	.L1686
.L1681:
	movabsq	$4607182418800017408, %rdx
	testq	%rax, %rax
	je	.L1679
	testq	%rcx, %rcx
	movl	$0, %edx
	movabsq	$9218868437227405312, %rax
	cmovs	%rax, %rdx
	.p2align 4,,10
	.p2align 3
.L1679:
	movq	$517, (%r14)
	movq	%rdx, 8(%r14)
	jmp	.L1652
.L1721:
	subq	%r13, %rbp
	xorl	%r10d, %r10d
	movq	%rbp, 8(%r14)
	jmp	.L1652
.L1677:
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
	jmp	.L1679
.L1722:
	testq	%rsi, %rsi
	je	.L1681
	movabsq	$4841369599423283199, %rdx
	movq	%rax, %xmm2
	cmpq	%rdx, %rax
	ja	.L1682
	cvttsd2siq	%xmm2, %rdx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rdx, %xmm1
	ucomisd	%xmm2, %xmm1
	jp	.L1689
	je	.L1682
.L1689:
	movl	$4095, %edx
	salq	$51, %rdx
	jmp	.L1679
.L1686:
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
	jmp	.L1679
.L1682:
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
	ja	.L1714
	cvttsd2siq	%xmm2, %rax
	testb	$1, %al
	je	.L1714
	pxor	%xmm0, %xmm0
	subsd	%xmm1, %xmm0
	movq	%xmm0, %rdx
	jmp	.L1679
.L1714:
	movq	%xmm1, %rdx
	jmp	.L1679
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
	ja	.L1723
	movl	%edi, %edi
	movq	CSWTCH.806(,%rdi,8), %rax
.L1723:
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
	ja	.L1729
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
	je	.L1729
	movabsq	$4503599627370495, %rcx
	andq	%rcx, %rax
	testq	%rdx, %rdx
	je	.L1824
	btsq	$52, %rax
	subl	$1075, %edx
	movl	$2, %edi
	movl	%eax, %ecx
	movslq	%edx, %r9
	shrq	$32, %rax
.L1733:
	movl	%ecx, 224(%rsp)
	leaq	224(%rsp), %r14
	movl	%eax, 228(%rsp)
	movl	%edi, 512(%rsp)
	testl	%ebx, %ebx
	je	.L1740
	xorl	%r10d, %r10d
	xorl	%r8d, %r8d
	leaq	224(%rsp), %r14
	.p2align 4,,10
	.p2align 3
.L1739:
	leal	-1(%rdi), %eax
	movq	%r14, %rdx
	leaq	228(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1741:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rdx, %rsi
	jne	.L1741
	testq	%rax, %rax
	je	.L1742
	movl	%edi, %edx
	movl	$1, %r10d
	addl	$1, %edi
	movl	%eax, 224(%rsp,%rdx,4)
.L1742:
	addl	$1, %r8d
	cmpl	%r8d, %ebx
	jne	.L1739
	testb	%r10b, %r10b
	je	.L1740
	movl	%edi, 512(%rsp)
.L1740:
	movl	%ebx, %esi
	addq	%r9, %rsi
	js	.L1745
	movq	%r14, %rdi
	call	bn_shl
	movl	512(%rsp), %r10d
.L1746:
	xorl	%r12d, %r12d
	jmp	.L1752
	.p2align 4,,10
	.p2align 3
.L1753:
	cmpq	$48, %r12
	je	.L1825
	movq	%r14, %rdi
	call	bn_divmod_1e9
	movl	512(%rsp), %r10d
	movl	%eax, 32(%rsp,%r12,4)
	addq	$1, %r12
.L1752:
	movl	%r12d, %r13d
	cmpl	$1, %r10d
	jne	.L1753
	movl	224(%rsp), %eax
	testl	%eax, %eax
	jne	.L1753
	testl	%r12d, %r12d
	jne	.L1826
	movl	$0, 32(%rsp)
	movl	$48, %edx
	movb	$48, 22(%rsp)
.L1758:
	leal	-1(%r10), %eax
	leaq	528(%rsp), %r14
	movq	%rax, %r11
	leaq	529(%rsp,%rax), %rcx
	leal	-1(%r10,%r14), %esi
	movq	%r14, %rax
	jmp	.L1761
	.p2align 4,,10
	.p2align 3
.L1827:
	movl	%esi, %edx
	subl	%eax, %edx
	movzbl	22(%rsp,%rdx), %edx
.L1761:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L1827
	testl	%r13d, %r13d
	je	.L1762
	leaq	32(%rsp), %r15
	leal	-1(%r13), %eax
	movl	$3435973837, %r9d
	leaq	(%r15,%rax,4), %r12
	.p2align 4,,10
	.p2align 3
.L1764:
	movl	%r11d, %edi
	movl	(%r12), %edx
	addl	$9, %r11d
	movl	%r11d, %ecx
	.p2align 4,,10
	.p2align 3
.L1763:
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
	jne	.L1763
	leaq	-4(%r12), %rax
	cmpq	%r12, %r15
	je	.L1828
	movq	%rax, %r12
	jmp	.L1764
	.p2align 4,,10
	.p2align 3
.L1729:
	xorl	%eax, %eax
.L1726:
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
.L1824:
	testq	%rax, %rax
	jne	.L1829
	cmpq	$0, 8(%rsp)
	jne	.L1830
	xorl	%edx, %edx
.L1734:
	testl	%ebx, %ebx
	je	.L1735
	leal	2(%rdx,%rbx), %esi
	cmpl	4(%rsp), %esi
	ja	.L1729
	movl	%edx, %eax
	movb	$48, 0(%rbp,%rax)
	leal	2(%rdx), %eax
	addl	$1, %edx
	movb	$46, 0(%rbp,%rdx)
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.L1737:
	movl	%edx, %ecx
	addl	$1, %edx
	movb	$48, 0(%rbp,%rcx)
	cmpl	%edx, %esi
	jne	.L1737
	addl	%ebx, %eax
	jmp	.L1726
.L1830:
	movl	4(%rsp), %edx
	testl	%edx, %edx
	je	.L1729
	movb	$45, 0(%rbp)
	movl	$1, %edx
	jmp	.L1734
.L1745:
	negl	%esi
	movq	%r14, %rdi
	call	bn_shr_round
	movl	512(%rsp), %r10d
	cmpl	$3, %eax
	je	.L1831
	cmpl	$2, %eax
	jne	.L1746
	movl	224(%rsp), %ecx
	movl	%ecx, %edx
	andl	$1, %edx
	je	.L1746
	testl	%r10d, %r10d
	je	.L1779
.L1749:
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.L1751
	.p2align 4,,10
	.p2align 3
.L1832:
	movl	(%r14,%rdx,4), %ecx
.L1751:
	addq	%rcx, %rax
	movl	%eax, (%r14,%rdx,4)
	addq	$1, %rdx
	shrq	$32, %rax
	cmpl	%edx, %r10d
	ja	.L1832
	testq	%rax, %rax
	je	.L1746
	movl	%r10d, %eax
	addl	$1, %r10d
.L1748:
	movl	%r10d, 512(%rsp)
	movl	$1, 224(%rsp,%rax,4)
	jmp	.L1746
	.p2align 4,,10
	.p2align 3
.L1828:
	leal	0(%r13,%r13,8), %eax
	addl	%eax, %r10d
.L1762:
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
	ja	.L1729
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	.L1767
	movb	$45, 0(%rbp)
	movl	$1, %edx
.L1767:
	cmpl	%r10d, %ebx
	jnb	.L1768
	testl	%eax, %eax
	je	.L1784
	addl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.L1770:
	movzbl	(%r14), %esi
	movl	%edx, %ecx
	addl	$1, %edx
	addq	$1, %r14
	movb	%sil, 0(%rbp,%rcx)
	cmpl	%eax, %edx
	jne	.L1770
.L1769:
	testl	%ebx, %ebx
	je	.L1726
.L1771:
	cmpl	%r10d, %ebx
	movl	%r10d, %edi
	leal	1(%rax), %edx
	movl	%eax, %ecx
	cmovbe	%ebx, %edi
	movb	$46, 0(%rbp,%rcx)
	subl	%edi, %ebx
	je	.L1772
	leal	1(%rbx,%rax), %esi
	movl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.L1773:
	movl	%eax, %ecx
	addl	$1, %eax
	movb	$48, 0(%rbp,%rcx)
	cmpl	%esi, %eax
	jne	.L1773
	addl	%ebx, %edx
.L1772:
	subl	%edi, %r10d
	leal	(%rdi,%rdx), %eax
	subl	%edx, %r10d
	.p2align 4,,10
	.p2align 3
.L1774:
	leal	(%r10,%rdx), %esi
	movl	%edx, %ecx
	addl	$1, %edx
	movzbl	528(%rsp,%rsi), %esi
	movb	%sil, 0(%rbp,%rcx)
	cmpl	%eax, %edx
	jne	.L1774
	jmp	.L1726
.L1825:
	movl	220(%rsp), %ecx
	movl	$47, %r13d
.L1756:
	movl	$1, %esi
	movl	$3435973837, %r8d
	.p2align 4,,10
	.p2align 3
.L1759:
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
	ja	.L1759
	jmp	.L1758
.L1829:
	movl	%eax, %ecx
	shrq	$32, %rax
	movl	$0, %edx
	movq	$-1074, %r9
	cmpq	$1, %rax
	sbbl	%edi, %edi
	addl	$2, %edi
	testq	%rax, %rax
	cmove	%edx, %eax
	jmp	.L1733
.L1735:
	leal	1(%rdx), %eax
	cmpl	4(%rsp), %eax
	ja	.L1729
	movb	$48, 0(%rbp,%rdx)
	jmp	.L1726
.L1768:
	movb	$48, 0(%rbp,%rdx)
	leal	1(%rdx), %eax
	jmp	.L1771
.L1831:
	testl	%r10d, %r10d
	je	.L1778
	movl	224(%rsp), %ecx
	jmp	.L1749
.L1784:
	movl	%edx, %eax
	jmp	.L1769
.L1779:
	xorl	%eax, %eax
	movl	%edx, %r10d
	jmp	.L1748
.L1778:
	xorl	%eax, %eax
	movl	$1, %r10d
	jmp	.L1748
.L1826:
	leal	-1(%r12), %eax
	movl	32(%rsp,%rax,4), %ecx
	movq	%rax, %r13
	jmp	.L1756
	.size	hrdbf_fmt_fixed, .-hrdbf_fmt_fixed
	.p2align 4
	.globl	hrdbf_fmt_harbour
	.type	hrdbf_fmt_harbour, @function
hrdbf_fmt_harbour:
	endbr64
	cmpl	$32, %edx
	ja	.L1834
	jmp	hrdbf_fmt_harbour.part.0
	.p2align 4,,10
	.p2align 3
.L1834:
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
	jne	.L1835
	movzwl	14(%rsi), %eax
	addq	%rax, %rdi
	movzbl	12(%rsi), %eax
	cmpq	%rcx, %rax
	cmovbe	%rax, %rcx
	testq	%rcx, %rcx
	je	.L1837
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1838:
	movzbl	(%rdx,%rax), %r8d
	movb	%r8b, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L1838
	movzbl	12(%rsi), %eax
.L1837:
	cmpq	%rcx, %rax
	jbe	.L1840
	.p2align 4,,10
	.p2align 3
.L1839:
	movb	$32, (%rdi,%rcx)
	movzbl	12(%rsi), %eax
	addq	$1, %rcx
	cmpq	%rcx, %rax
	ja	.L1839
.L1840:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1835:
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
	jne	.L1848
	movzbl	13(%r9), %r14d
	movl	$4, %eax
	cmpb	$17, %r14b
	ja	.L1848
	movzbl	12(%r9), %r12d
	cmpl	$17, %ecx
	ja	.L1875
	cmpb	%r12b, %r14b
	jnb	.L1875
	movq	%rdi, %r11
	movq	%rdx, %rsi
	xorl	%r8d, %r8d
	testq	%rdx, %rdx
	jns	.L1850
	negq	%rsi
	movl	$1, %r8d
.L1850:
	movzbl	%r14b, %r13d
	cmpl	%ecx, %r13d
	jb	.L1903
	jbe	.L1854
	movl	%r13d, %edi
	subl	%ecx, %edi
	je	.L1854
	movabsq	$1844674407370955161, %rdx
	cmpq	%rdx, %rsi
	ja	.L1855
	xorl	%eax, %eax
	jmp	.L1856
	.p2align 4,,10
	.p2align 3
.L1858:
	cmpq	%rdx, %rsi
	ja	.L1855
.L1856:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%eax, %edi
	jne	.L1858
	jmp	.L1854
	.p2align 4,,10
	.p2align 3
.L1875:
	movl	$4, %eax
.L1848:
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
.L1903:
	subl	%r13d, %ecx
	je	.L1852
	movl	$1, %edi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1853:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%eax, %ecx
	jne	.L1853
	movq	%rsi, %rax
	xorl	%edx, %edx
	divq	%rdi
	shrq	%rdi
	movq	%rax, %rsi
	cmpq	%rdx, %rdi
	ja	.L1854
.L1852:
	addq	$1, %rsi
.L1854:
	movabsq	$-3689348814741910323, %rbx
	movq	%rsp, %rdi
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L1859:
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
	ja	.L1859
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
	jb	.L1904
	testl	%r8d, %r8d
	je	.L1865
	movb	$45, 48(%rsp)
.L1865:
	cmpl	%ecx, %r13d
	jnb	.L1866
	testl	%ebx, %ebx
	je	.L1879
	movl	%edx, %r9d
	addl	%r8d, %r10d
	jmp	.L1868
	.p2align 4,,10
	.p2align 3
.L1905:
	movl	%r10d, %eax
	movl	%esi, %r8d
	subl	%esi, %eax
	movzbl	(%rsp,%rax), %eax
.L1868:
	leal	1(%r8), %esi
	movl	%r8d, %r8d
	movb	%al, 48(%rsp,%r8)
	cmpl	%esi, %edx
	jne	.L1905
.L1867:
	testb	%r14b, %r14b
	je	.L1869
	cmpl	%ecx, %r13d
	movl	%r9d, %edx
	leal	1(%r9), %eax
	cmovbe	%r13d, %ecx
	movb	$46, 48(%rsp,%rdx)
	subl	%ecx, %r13d
	je	.L1870
	leal	1(%r9,%r13), %edi
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.L1871:
	movl	%edx, %esi
	addl	$1, %edx
	movb	$48, 48(%rsp,%rsi)
	cmpl	%edx, %edi
	jne	.L1871
	addl	%r13d, %eax
.L1870:
	leal	(%rcx,%rax), %r9d
	leal	-1(%rcx,%rax), %esi
	.p2align 4,,10
	.p2align 3
.L1872:
	movl	%esi, %ecx
	movl	%eax, %edx
	subl	%eax, %ecx
	addl	$1, %eax
	movzbl	(%rsp,%rcx), %ecx
	movb	%cl, 48(%rsp,%rdx)
	cmpl	%eax, %r9d
	jne	.L1872
.L1869:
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
.L1904:
	xorl	%eax, %eax
	leaq	(%r11,%r15), %rdx
	.p2align 4,,10
	.p2align 3
.L1863:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %edi
	ja	.L1863
	xorl	%eax, %eax
.L1906:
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
.L1866:
	leal	1(%r8), %r9d
	movl	%r8d, %r8d
	movb	$48, 48(%rsp,%r8)
	jmp	.L1867
	.p2align 4,,10
	.p2align 3
.L1855:
	movzwl	14(%r9), %edx
	xorl	%eax, %eax
	addq	%r11, %rdx
	.p2align 4,,10
	.p2align 3
.L1857:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %r12d
	ja	.L1857
	xorl	%eax, %eax
	jmp	.L1906
.L1879:
	movl	%r8d, %r9d
	jmp	.L1867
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
	jne	.L1915
	pushq	%rbp
	movl	$4, %eax
	pushq	%rbx
	movq	%rsi, %rbx
	subq	$408, %rsp
	movzbl	13(%rsi), %edx
	cmpb	$17, %dl
	ja	.L1907
	cmpb	12(%rsi), %dl
	jnb	.L1907
	movq	%rdi, %rbp
	movl	$400, %esi
	movq	%rsp, %rdi
	call	hrdbf_fmt_harbour.part.0
	movl	%eax, %r9d
	movl	$5, %eax
	testl	%r9d, %r9d
	je	.L1907
	movzwl	14(%rbx), %ecx
	movzbl	12(%rbx), %edx
	movq	%rsp, %r8
	movq	%rbp, %rdi
	movzbl	11(%rbx), %esi
	call	put_number.isra.0
.L1907:
	addq	$408, %rsp
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1915:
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
	jne	.L1918
	movzwl	14(%rsi), %eax
	addq	%rdi, %rax
	testl	%edx, %edx
	je	.L1933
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
	ja	.L1918
	cmpl	$9999, %ecx
	jbe	.L1918
	testl	%edi, %edi
	je	.L1918
	leal	-2(%rdx), %ecx
	movl	$31, %r10d
	cmpl	$9, %ecx
	jbe	.L1934
.L1922:
	movl	$3518437209, %esi
	imulq	%r9, %rsi
	shrq	$45, %rsi
	cmpl	$2, %edx
	je	.L1935
.L1923:
	movl	$5, %r8d
	cmpl	%edi, %r10d
	jb	.L1918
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
.L1918:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1933:
	leaq	8(%rax), %rdx
	.p2align 4,,10
	.p2align 3
.L1921:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L1921
	xorl	%r8d, %r8d
	jmp	.L1918
	.p2align 4,,10
	.p2align 3
.L1934:
	movl	CSWTCH.815(,%rcx,4), %r10d
	jmp	.L1922
	.p2align 4,,10
	.p2align 3
.L1935:
	testb	$3, %sil
	jne	.L1923
	imull	$-1030792151, %esi, %ecx
	movl	%ecx, %r8d
	rorl	$2, %r8d
	cmpl	$42949672, %r8d
	ja	.L1924
	rorl	$4, %ecx
	cmpl	$10737418, %ecx
	ja	.L1923
.L1924:
	addl	$1, %r10d
	jmp	.L1923
	.size	hrdbf_write_date, .-hrdbf_write_date
	.p2align 4
	.globl	hrdbf_write_logical
	.type	hrdbf_write_logical, @function
hrdbf_write_logical:
	endbr64
	cmpb	$76, 11(%rsi)
	movl	$3, %eax
	jne	.L1936
	cmpb	$1, %dl
	movzwl	14(%rsi), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rdi,%rdx)
	xorl	%eax, %eax
.L1936:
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
	je	.L1942
	cmpb	$78, %al
	je	.L1942
	subl	$64, %eax
	cmpb	$20, %al
	ja	.L1950
	movl	$1053269, %ecx
	btq	%rax, %rcx
	jc	.L1949
.L1950:
	movl	$3, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1942:
	subl	$64, %eax
	movl	$32, %ecx
	cmpb	$20, %al
	jbe	.L1949
.L1945:
	movzbl	12(%rsi), %esi
	testl	%esi, %esi
	je	.L1948
	leaq	(%rdi,%rdx), %rax
	subl	$1, %esi
	leaq	1(%rdi,%rdx), %rdx
	addq	%rsi, %rdx
	.p2align 4,,10
	.p2align 3
.L1947:
	movb	%cl, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L1947
.L1948:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1949:
	movzbl	%al, %eax
	movzbl	CSWTCH.818(,%rax,4), %ecx
	jmp	.L1945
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
	je	.L1964
	movl	$3, %r8d
	cmpb	$84, %al
	jne	.L1959
.L1964:
	movq	%rdi, %rax
	leaq	4(%rdi), %rsi
.L1962:
	movb	%cl, (%rax)
	addq	$1, %rax
	shrq	$8, %rcx
	cmpq	%rsi, %rax
	jne	.L1962
	movl	%edx, 4(%rdi)
	xorl	%r8d, %r8d
.L1959:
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
	jne	.L1969
	cmpb	$8, 12(%rsi)
	jne	.L1969
	movzwl	14(%rsi), %ecx
	xorl	%eax, %eax
	leaq	(%rdi,%rcx), %rsi
	.p2align 4,,10
	.p2align 3
.L1971:
	leal	0(,%rax,8), %ecx
	movq	%rdx, %rdi
	shrq	%cl, %rdi
	movb	%dil, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L1971
	xorl	%eax, %eax
.L1969:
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
	jne	.L1975
	cmpb	$8, 12(%r9)
	jne	.L1975
	movl	$4, %eax
	cmpl	$17, %ecx
	ja	.L1975
	movzbl	13(%r9), %edi
	cmpl	%edi, %ecx
	ja	.L1977
	subl	%ecx, %edi
	je	.L1978
	movabsq	$922337203685477580, %rcx
	movabsq	$1844674407370955160, %r10
	leaq	(%rdx,%rcx), %rdx
	cmpq	%r10, %rdx
	ja	.L1975
	xorl	%eax, %eax
	jmp	.L1979
	.p2align 4,,10
	.p2align 3
.L1984:
	leaq	(%rsi,%rcx), %rdx
	cmpq	%r10, %rdx
	ja	.L1993
.L1979:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%edi, %eax
	jne	.L1984
.L1978:
	movzwl	14(%r9), %edx
	leaq	(%r8,%rdx), %rax
	leaq	8(%r8,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.L1985:
	movb	%sil, (%rax)
	addq	$1, %rax
	shrq	$8, %rsi
	cmpq	%rdx, %rax
	jne	.L1985
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1993:
	movl	$4, %eax
.L1975:
	ret
	.p2align 4,,10
	.p2align 3
.L1977:
	subl	%edi, %ecx
	je	.L1991
	xorl	%eax, %eax
	movl	$1, %edi
	.p2align 4,,10
	.p2align 3
.L1981:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%ecx, %eax
	jne	.L1981
	movq	%rsi, %rax
	cqto
	idivq	%rdi
	movq	%rdx, %rcx
	negq	%rcx
	cmovs	%rdx, %rcx
	addq	%rcx, %rcx
	cmpq	%rcx, %rdi
	jg	.L1980
	sarq	$63, %rsi
	orq	$1, %rsi
	addq	%rsi, %rax
.L1980:
	movzwl	14(%r9), %ecx
	leaq	(%r8,%rcx), %rdx
	leaq	8(%r8,%rcx), %rcx
	.p2align 4,,10
	.p2align 3
.L1983:
	movb	%al, (%rdx)
	addq	$1, %rdx
	shrq	$8, %rax
	cmpq	%rdx, %rcx
	jne	.L1983
	xorl	%eax, %eax
	ret
.L1991:
	movq	%rdx, %rax
	jmp	.L1980
	.size	hrdbf_write_int64_scaled, .-hrdbf_write_int64_scaled
	.p2align 4
	.globl	hrdbf_write_int64_double
	.type	hrdbf_write_int64_double, @function
hrdbf_write_int64_double:
	endbr64
	cmpb	$73, 11(%rsi)
	movl	$3, %eax
	jne	.L2000
	cmpb	$8, 12(%rsi)
	jne	.L2000
	movzbl	13(%rsi), %edx
	testl	%edx, %edx
	je	.L2002
	movsd	.LC0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2003:
	mulsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%edx, %eax
	jne	.L2003
.L2002:
	comisd	.LC69(%rip), %xmm0
	movl	$4, %eax
	ja	.L2000
	movsd	.LC70(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.L2000
	cvttsd2siq	%xmm0, %rdx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rdx, %xmm1
	subsd	%xmm1, %xmm0
	comisd	.LC12(%rip), %xmm0
	jnb	.L2021
	movsd	.LC71(%rip), %xmm1
	comisd	%xmm0, %xmm1
	adcq	$-1, %rdx
.L2006:
	movzwl	14(%rsi), %ecx
	leaq	(%rdi,%rcx), %rax
	leaq	8(%rdi,%rcx), %rcx
	.p2align 4,,10
	.p2align 3
.L2008:
	movb	%dl, (%rax)
	addq	$1, %rax
	shrq	$8, %rdx
	cmpq	%rcx, %rax
	jne	.L2008
	xorl	%eax, %eax
.L2000:
	ret
	.p2align 4,,10
	.p2align 3
.L2021:
	addq	$1, %rdx
	jmp	.L2006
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
	jne	.L2022
	cmpb	$4, 12(%r8)
	jne	.L2022
	movzbl	13(%r8), %r10d
	cmpl	$17, %ecx
	ja	.L2040
	cmpb	$17, %r10b
	ja	.L2040
	movzbl	%r10b, %edx
	cmpl	%edx, %ecx
	ja	.L2024
	subl	%ecx, %edx
	je	.L2025
	movabsq	$922337203685477580, %rdi
	movabsq	$1844674407370955160, %r10
	leaq	(%rsi,%rdi), %rax
	cmpq	%r10, %rax
	ja	.L2040
	xorl	%eax, %eax
	jmp	.L2026
	.p2align 4,,10
	.p2align 3
.L2032:
	leaq	(%rsi,%rdi), %rcx
	cmpq	%r10, %rcx
	ja	.L2040
.L2026:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%edx, %eax
	jne	.L2032
.L2025:
	movl	$2147483648, %edx
	movzwl	14(%r8), %eax
	addq	%rsi, %rdx
	shrq	$32, %rdx
	leaq	(%r9,%rax), %rcx
	movl	$4, %eax
	jne	.L2022
	movl	%esi, (%rcx)
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2022:
	ret
	.p2align 4,,10
	.p2align 3
.L2040:
	movl	$4, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2024:
	subl	%edx, %ecx
	je	.L2027
	xorl	%eax, %eax
	movl	$1, %edi
	.p2align 4,,10
	.p2align 3
.L2028:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%ecx, %eax
	jne	.L2028
	movq	%rsi, %rax
	cqto
	idivq	%rdi
	movq	%rax, %r11
	testb	%r10b, %r10b
	je	.L2029
	movq	%rdx, %rcx
	negq	%rcx
	cmovs	%rdx, %rcx
	addq	%rcx, %rcx
	cmpq	%rdi, %rcx
	jl	.L2029
	sarq	$63, %rsi
	orq	$1, %rsi
	addq	%rsi, %r11
.L2029:
	movl	$2147483648, %edx
	movzwl	14(%r8), %eax
	addq	%r11, %rdx
	shrq	$32, %rdx
	leaq	(%r9,%rax), %rcx
	movl	$4, %eax
	jne	.L2022
	movl	%r11d, (%rcx)
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2027:
	movq	%rsi, %r11
	jmp	.L2029
	.size	hrdbf_write_int32_scaled, .-hrdbf_write_int32_scaled
	.p2align 4
	.globl	hrdbf_write_int32_double
	.type	hrdbf_write_int32_double, @function
hrdbf_write_int32_double:
	endbr64
	cmpb	$73, 11(%rsi)
	movl	$3, %eax
	jne	.L2052
	cmpb	$4, 12(%rsi)
	jne	.L2052
	movzbl	13(%rsi), %edx
	testl	%edx, %edx
	je	.L2054
	movsd	.LC0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2055:
	mulsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%edx, %eax
	jne	.L2055
	comisd	.LC72(%rip), %xmm0
	movl	$4, %eax
	ja	.L2052
	movsd	.LC73(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.L2052
	cvttsd2siq	%xmm0, %rcx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rcx, %xmm1
	subsd	%xmm1, %xmm0
	comisd	.LC12(%rip), %xmm0
	jnb	.L2073
	movsd	.LC71(%rip), %xmm1
	comisd	%xmm0, %xmm1
	adcq	$-1, %rcx
.L2057:
	movzwl	14(%rsi), %eax
	movl	$2147483648, %edx
	addq	%rcx, %rdx
	addq	%rax, %rdi
	shrq	$32, %rdx
	movl	$4, %eax
	jne	.L2052
	movl	%ecx, (%rdi)
	xorl	%eax, %eax
.L2052:
	ret
	.p2align 4,,10
	.p2align 3
.L2073:
	addq	$1, %rcx
	jmp	.L2057
	.p2align 4,,10
	.p2align 3
.L2054:
	comisd	.LC72(%rip), %xmm0
	movl	$4, %eax
	ja	.L2052
	movsd	.LC73(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.L2052
	cvttsd2siq	%xmm0, %rcx
	jmp	.L2057
	.size	hrdbf_write_int32_double, .-hrdbf_write_int32_double
	.p2align 4
	.globl	hrdbf_write_memo_ptr
	.type	hrdbf_write_memo_ptr, @function
hrdbf_write_memo_ptr:
	endbr64
	cmpb	$77, 11(%rsi)
	movl	$3, %eax
	jne	.L2074
	cmpb	$10, 12(%rsi)
	jne	.L2074
	movzwl	14(%rsi), %eax
	addq	%rax, %rdi
	movq	%rdi, %rax
	leaq	10(%rdi), %rcx
	.p2align 4,,10
	.p2align 3
.L2076:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L2076
	movl	$10, %ecx
	movl	$3435973837, %r10d
	testl	%edx, %edx
	je	.L2079
	.p2align 4,,10
	.p2align 3
.L2077:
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
	jbe	.L2079
	testl	%r9d, %r9d
	jne	.L2077
.L2079:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2074:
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
	je	.L2095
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
	js	.L2107
.L2095:
	xorl	%r9d, %r9d
.L2094:
	cmpb	$0, 33024(%r8)
	je	.L2096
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
.L2096:
	movq	32976(%r8), %rdi
	testq	%rdi, %rdi
	je	.L2097
	movq	32984(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2100
	movq	$0, 32976(%r8)
	movq	$0, 32984(%r8)
.L2097:
	movq	32960(%r8), %rdi
	testq	%rdi, %rdi
	je	.L2092
	movq	32968(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2100
	movq	$0, 32960(%r8)
	movq	$0, 32968(%r8)
.L2092:
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2107:
	movl	$7, %r9d
	jmp	.L2094
	.p2align 4,,10
	.p2align 3
.L2100:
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
.L2109:
	movq	%r8, %rax
	movq	%r13, %rsi
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r12
	cmpq	$-4, %rax
	je	.L2109
	testq	%rax, %rax
	js	.L2148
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
	js	.L2146
	cmpq	$32, %rax
	jle	.L2149
	cmpq	$1073741824, %rax
	jg	.L2150
	movq	%r8, %rax
	movq	%rbx, %rsi
	movq	%rbx, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2151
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
	jb	.L2118
	movq	$0, 32960(%rbp)
.L2119:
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
	js	.L2147
	.p2align 4,,10
	.p2align 3
.L2113:
	movq	%rbp, %rdi
	call	hrdbf_file_close
	testl	%eax, %eax
	cmovne	%eax, %r10d
.L2108:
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
.L2155:
	movq	%rax, %rdx
	movl	$.LC79, %esi
.L2146:
	movq	%rbp, %rdi
	call	ferr
.L2145:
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
	jmp	.L2113
	.p2align 4,,10
	.p2align 3
.L2118:
	movq	%rax, 32960(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.L2119
	movq	32968(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%ebx, %ebx
	testq	%rdx, %rdx
	jne	.L2120
	.p2align 4,,10
	.p2align 3
.L2121:
	leaq	15(%rsp), %rsi
	xorl	%r8d, %r8d
	movl	$1, %edx
	.p2align 4,,10
	.p2align 3
.L2124:
	movq	%r8, %rax
	movq	%r12, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L2124
	testq	%rax, %rax
	jne	.L2152
	movq	32960(%rbp), %rsi
	cmpb	$-125, (%rsi)
	je	.L2153
.L2126:
	movq	32976(%rbp), %rcx
	movq	32968(%rbp), %rdx
	movq	%rbp, %rdi
	movq	32984(%rbp), %r8
	call	hrdbf_open_memo
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L2127
	movl	32992(%rbp), %eax
	testl	%eax, %eax
	jne	.L2154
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
	jns	.L2108
	.p2align 4,,10
	.p2align 3
.L2147:
	movl	$7, %r10d
	jmp	.L2113
	.p2align 4,,10
	.p2align 3
.L2156:
	movq	32960(%rbp), %rsi
.L2120:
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
	je	.L2122
	testq	%rax, %rax
	jle	.L2155
	addq	%rax, %r8
.L2122:
	movq	32968(%rbp), %rdx
	cmpq	%r8, %rdx
	ja	.L2156
	jmp	.L2121
	.p2align 4,,10
	.p2align 3
.L2150:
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
	jns	.L2113
	jmp	.L2147
	.p2align 4,,10
	.p2align 3
.L2149:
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
	jns	.L2113
	jmp	.L2147
.L2148:
	movq	%rax, %rdx
	movl	$.LC74, %esi
	movq	%rbp, %rdi
	call	ferr
	movl	$7, %r10d
	jmp	.L2108
.L2153:
	movl	%r14d, %edx
	movq	%r13, %rsi
	movq	%rbp, %rdi
	call	load_memo
	movl	%eax, %r10d
	testl	%eax, %eax
	je	.L2157
.L2127:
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
	jns	.L2113
	jmp	.L2147
.L2151:
	movl	$.LC75, %esi
	movq	%rbp, %rdi
	call	fset
	jmp	.L2145
.L2152:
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
	jmp	.L2147
.L2157:
	movq	32960(%rbp), %rsi
	jmp	.L2126
.L2154:
	movq	%r12, 33000(%rbp)
	movb	$1, 33008(%rbp)
	jmp	.L2108
	.size	hrdbf_file_open.part.0, .-hrdbf_file_open.part.0
	.p2align 4
	.type	hrdbf_app_exit, @function
hrdbf_app_exit:
	pushq	%rbx
	movl	$hrdbf_wa_tab, %r10d
	movl	$11, %ebx
	.p2align 4,,10
	.p2align 3
.L2165:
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
	je	.L2160
	movq	33248(%r10), %rsi
	movq	%rbx, %rax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2160
	movq	$0, 33232(%r10)
	movq	$0, 33248(%r10)
.L2160:
	movq	33240(%r10), %rdi
	testq	%rdi, %rdi
	je	.L2163
	movq	33256(%r10), %rsi
	movq	%rbx, %rax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2163
	movq	$0, 33240(%r10)
	movq	$0, 33256(%r10)
.L2163:
	movq	%r10, %rdi
	addq	$41576, %r10
	call	hrdbf_file_close
	cmpq	$hrdbf_wa_tab+332608, %r10
	jne	.L2165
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
	je	.L2169
	.p2align 4,,10
	.p2align 3
.L2170:
	addq	$1, %rdx
	cmpb	$0, (%rsi,%rdx)
	jne	.L2170
.L2169:
	movl	$1, %eax
	movl	$2, %edi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	call	hrdbf_app_exit
	.size	hrdbf_app_fail, .-hrdbf_app_fail
	.section	.rodata.str1.8
	.align 8
.LC81:
	.string	"hbc: DBF record mutation on a table with a modification stamp is outside this increment\n"
	.align 8
.LC82:
	.string	"hbc: DBF record mutation on a table with a four-byte memo pointer is outside this increment\n"
	.text
	.p2align 4
	.type	hrdbf_app_guard_record_layout, @function
hrdbf_app_guard_record_layout:
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$41576, %rsi, %rsi
	movzwl	hrdbf_wa_tab+36(%rsi), %ecx
	testl	%ecx, %ecx
	je	.L2173
	leal	-1(%rcx), %edi
	movq	%rsi, %rax
	leaq	hrdbf_wa_tab+75(%rsi), %rdx
	salq	$4, %rdi
	leaq	hrdbf_wa_tab+91(%rdi,%rsi), %rcx
	.p2align 4,,10
	.p2align 3
.L2176:
	cmpb	$61, (%rdx)
	je	.L2184
	addq	$16, %rdx
	cmpq	%rcx, %rdx
	jne	.L2176
	leaq	16(%rdi,%rsi), %rdx
	jmp	.L2178
	.p2align 4,,10
	.p2align 3
.L2177:
	addq	$16, %rax
	cmpq	%rdx, %rax
	je	.L2173
.L2178:
	cmpb	$77, hrdbf_wa_tab+75(%rax)
	jne	.L2177
	cmpb	$4, hrdbf_wa_tab+76(%rax)
	jne	.L2177
	movl	$.LC82, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2173:
	ret
.L2184:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_guard_record_layout, .-hrdbf_app_guard_record_layout
	.section	.rodata.str1.1
.LC83:
	.string	"hbc: DBF no workarea is open\n"
	.section	.rodata.str1.8
	.align 8
.LC84:
	.string	"hbc: DBF field decoding failed\n"
	.align 8
.LC85:
	.string	"hbc: DBF field string allocation failed\n"
	.align 8
.LC86:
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
	je	.L2209
	testq	%rdi, %rdi
	jle	.L2187
	leaq	hrdbf_wa_tab(%rax), %r8
	movzwl	36(%r8), %eax
	cmpq	%rdi, %rax
	jge	.L2188
.L2187:
	movl	$1, %eax
	xorl	%edx, %edx
.L2189:
	addq	$336, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L2188:
	movq	%rsi, %rbx
	movq	%rsp, %rdx
	movl	%edi, %esi
	movq	%r8, %rdi
	call	hrdbf_get
	testl	%eax, %eax
	jne	.L2210
	movzbl	(%rsp), %ecx
	cmpb	$67, %cl
	je	.L2211
	cmpb	$77, %cl
	je	.L2212
	cmpb	$66, %cl
	je	.L2213
	subl	$61, %ecx
	cmpb	$23, %cl
	ja	.L2202
	movl	$1, %eax
	salq	%cl, %rax
	testl	$135712, %eax
	jne	.L2201
	testl	$8388617, %eax
	jne	.L2203
	cmpb	$7, %cl
	je	.L2214
.L2202:
	movzbl	56(%rsp), %edx
	movl	$3, %eax
	jmp	.L2189
	.p2align 4,,10
	.p2align 3
.L2212:
	movq	8(%rsp), %rdi
	leaq	80(%rsp), %rax
	movb	$0, 80(%rsp)
	movq	64(%rsp), %rsi
	testq	%rdi, %rdi
	cmove	%rax, %rdi
	call	*%rbx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.L2215
.L2199:
	addq	$336, %rsp
	movl	$4, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L2211:
	movq	8(%rsp), %rdi
	movzbl	1(%rsp), %esi
	testq	%rdi, %rdi
	je	.L2216
.L2192:
	call	*%rbx
	movq	%rax, %rdx
	testq	%rax, %rax
	jne	.L2199
	movl	$.LC85, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2213:
	cmpb	$0, 24(%rsp)
	jne	.L2217
.L2201:
	movzbl	2(%rsp), %eax
	movzbl	1(%rsp), %edx
	salq	$8, %rax
	salq	$16, %rdx
	orq	%rdx, %rax
	movq	16(%rsp), %rdx
	orq	$12, %rax
	jmp	.L2189
	.p2align 4,,10
	.p2align 3
.L2217:
	movzbl	2(%rsp), %eax
	movq	32(%rsp), %rdx
	salq	$8, %rax
	orq	$5, %rax
	jmp	.L2189
	.p2align 4,,10
	.p2align 3
.L2216:
	leaq	80(%rsp), %rax
	leaq	(%rax,%rsi), %rdx
	testq	%rsi, %rsi
	je	.L2195
	.p2align 4,,10
	.p2align 3
.L2194:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L2194
.L2195:
	leaq	80(%rsp), %rdi
	jmp	.L2192
	.p2align 4,,10
	.p2align 3
.L2203:
	movq	48(%rsp), %rdx
	movl	$17, %eax
	jmp	.L2189
.L2214:
	movl	40(%rsp), %edx
	movl	$11, %eax
	jmp	.L2189
.L2209:
	movl	$.LC83, %edi
	call	hrdbf_app_fail
.L2210:
	movl	$.LC84, %edi
	call	hrdbf_app_fail
.L2215:
	movl	$.LC86, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_get_ord, .-hrdbf_app_get_ord
	.section	.rodata.str1.1
.LC87:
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
	movl	$.LC87, %esi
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
.LC88:
	.string	"table format not supported"
	.section	.rodata.str1.8
	.align 8
.LC89:
	.string	"hbc: DBF filename length outside supported range\n"
	.align 8
.LC90:
	.string	"hbc: DBF filename contains NUL\n"
	.section	.rodata.str1.1
.LC91:
	.string	"hbc: DBF index close failed\n"
	.section	.rodata.str1.8
	.align 8
.LC92:
	.string	"hbc: DBF open mode outside supported range\n"
	.align 8
.LC93:
	.string	"hbc: DBF alias longer than 63 characters\n"
	.align 8
.LC94:
	.string	"hbc: DBF alias already in use by another open workarea\n"
	.section	.rodata.str1.1
.LC95:
	.string	"hbc: DBF open rejected: "
	.section	.rodata.str1.8
	.align 8
.LC96:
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
	je	.L2221
	movl	$hrdbf_wa_tab+40, %ecx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2223:
	cmpb	$0, (%rcx)
	je	.L2222
	addl	$1, %eax
	addq	$41576, %rcx
	cmpl	$8, %eax
	jne	.L2223
	movl	$.LC96, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2222:
	movl	%eax, hrdbf_wa_cur(%rip)
.L2221:
	leaq	-1(%rsi), %rax
	cmpq	$4094, %rax
	ja	.L2308
	xorl	%r10d, %r10d
	jmp	.L2225
	.p2align 4,,10
	.p2align 3
.L2274:
	movq	%rbx, %r10
.L2225:
	movzbl	0(%rbp,%r10), %eax
	testb	%al, %al
	je	.L2309
	leaq	1(%r10), %rbx
	movb	%al, 96(%rsp,%r10)
	leaq	96(%rsp), %r13
	cmpq	%rbx, %rsi
	jne	.L2274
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
	jne	.L2310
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
	ja	.L2311
	sete	%al
	xorl	%ecx, %ecx
	movzbl	%al, %eax
	movl	%eax, 41500(%rdi)
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2230:
	movzbl	0(%rbp,%rax), %esi
	movq	%rax, %rdx
	addq	$1, %rax
	cmpb	$47, %sil
	cmove	%rax, %rcx
	cmpq	%rdx, %r10
	jne	.L2230
	cmpq	%rbx, %rcx
	jnb	.L2231
	movq	%rcx, %rax
	jmp	.L2233
	.p2align 4,,10
	.p2align 3
.L2275:
	movq	%rdx, %rax
.L2233:
	cmpb	$46, 0(%rbp,%rax)
	leaq	1(%rax), %rdx
	cmove	%rax, %rbx
	cmpq	%r10, %rax
	jne	.L2275
	imulq	$41576, %r15, %rax
	movq	%rbx, hrdbf_wa_tab+37392(%rax)
	testq	%rbx, %rbx
	je	.L2234
.L2272:
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.L2236:
	movzbl	0(%rbp,%rdx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %esi
	cmpb	$26, %r10b
	cmovb	%esi, %eax
	movb	%al, hrdbf_wa_tab+33292(%r14,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	ja	.L2236
	testq	%r9, %r9
	je	.L2312
.L2237:
	xorl	%eax, %eax
	leaq	31(%rsp), %rsi
	testq	%r12, %r12
	jne	.L2240
	jmp	.L2238
	.p2align 4,,10
	.p2align 3
.L2242:
	cmpq	$63, %rax
	je	.L2243
.L2240:
	movzbl	(%r9,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r10b
	cmovb	%ecx, %edx
	movb	%dl, (%rsi,%rax)
	cmpq	%rax, %r12
	jne	.L2242
.L2238:
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	jmp	.L2250
	.p2align 4,,10
	.p2align 3
.L2246:
	addq	$1, %rcx
	addq	$41576, %rdx
	cmpq	$8, %rcx
	je	.L2313
.L2250:
	cmpq	%rcx, %r15
	je	.L2246
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.L2246
	cmpq	%r12, hrdbf_wa_tab+41568(%rdx)
	jne	.L2246
	testq	%r12, %r12
	je	.L2247
	xorl	%eax, %eax
	leaq	32(%rsp), %rsi
	jmp	.L2249
	.p2align 4,,10
	.p2align 3
.L2314:
	addq	$1, %rax
	cmpq	%rax, %r12
	je	.L2247
.L2249:
	movzbl	(%rsi,%rax), %r11d
	cmpb	%r11b, hrdbf_wa_tab+41504(%rdx,%rax)
	je	.L2314
	cmpq	%rax, %r12
	jne	.L2246
.L2247:
	movl	$.LC94, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2313:
	xorl	%eax, %eax
	leaq	32(%rsp), %rsi
	testq	%r12, %r12
	je	.L2254
	.p2align 4,,10
	.p2align 3
.L2251:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, hrdbf_wa_tab+41504(%r14,%rax)
	addq	$1, %rax
	cmpq	%rax, %r12
	jne	.L2251
.L2254:
	imulq	$41576, %r15, %rbp
	movq	%rdi, 8(%rsp)
	movl	%r8d, %r10d
	addq	$hrdbf_wa_tab, %rbp
	movq	%r12, 41568(%rbp)
	movb	$0, 33025(%rbp)
	call	hrdbf_file_close
	movq	8(%rsp), %rdi
	testl	%eax, %eax
	jne	.L2252
	movl	%r10d, %edx
	movq	%r13, %rsi
	call	hrdbf_file_open.part.0
	testl	%eax, %eax
	jne	.L2252
	movl	33288(%rbp), %ecx
	salq	$12, %r15
	movb	$0, hrdbf_app_struct_path(%r15)
	testl	%ecx, %ecx
	je	.L2220
	leaq	4(%rbx), %rax
	cmpq	$4095, %rax
	ja	.L2220
	movb	$46, 96(%rsp,%rbx)
	xorl	%eax, %eax
	movb	$99, 97(%rsp,%rbx)
	movb	$100, 98(%rsp,%rbx)
	movb	$120, 99(%rsp,%rbx)
	movb	$0, 100(%rsp,%rbx)
	addq	$5, %rbx
	.p2align 4,,10
	.p2align 3
.L2265:
	movzbl	0(%r13,%rax), %edx
	movb	%dl, hrdbf_app_struct_path(%rax,%r15)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.L2265
	xorl	%r10d, %r10d
	movl	$257, %r9d
	movl	$524288, %edx
	movq	$-100, %rdi
	.p2align 4,,10
	.p2align 3
.L2266:
	movq	%r9, %rax
	movq	%r13, %rsi
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.L2266
	cmpq	$-2, %rax
	je	.L2220
	cmpq	$-20, %rax
	je	.L2220
	testq	%rax, %rax
	js	.L2267
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2267:
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$41576, %rbp, %rax
	movl	hrdbf_wa_tab+41500(%rax), %edx
	leaq	hrdbf_wa_tab(%rax), %r12
	testl	%edx, %edx
	je	.L2268
	movl	$4, 41496(%r12)
.L2220:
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
.L2312:
	cmpq	%rbx, %rcx
	jnb	.L2276
	movq	%rbx, %r12
	leaq	31(%rsp), %rsi
	leaq	0(%rbp,%rcx), %r10
	xorl	%eax, %eax
	subq	%rcx, %r12
	jmp	.L2239
	.p2align 4,,10
	.p2align 3
.L2245:
	cmpq	$63, %rax
	je	.L2243
.L2239:
	movzbl	(%r10,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r9d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r9b
	cmovb	%ecx, %edx
	movb	%dl, (%rsi,%rax)
	cmpq	%rax, %r12
	jne	.L2245
	jmp	.L2238
	.p2align 4,,10
	.p2align 3
.L2243:
	movl	$.LC93, %edi
	call	hrdbf_app_fail
.L2234:
	testq	%r9, %r9
	jne	.L2237
.L2276:
	xorl	%r12d, %r12d
	jmp	.L2238
.L2231:
	imulq	$41576, %r15, %rax
	movq	%rbx, hrdbf_wa_tab+37392(%rax)
	jmp	.L2272
.L2268:
	leaq	hrdbf_wa_tab+33192(%rax), %r10
	movq	%r10, %rdi
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L2269
	movl	$1, %ecx
	movq	%r12, %rdx
	movq	%r13, %rsi
	movq	%r10, %rdi
	call	hrntx_file_open.part.0
	movl	hrdbf_wa_cur(%rip), %ebp
	testl	%eax, %eax
	jne	.L2269
	movl	hrdbf_wa_cur(%rip), %ecx
	xorl	%eax, %eax
	imulq	$41576, %rcx, %rcx
	movl	$1, hrdbf_wa_tab+41496(%rcx)
.L2271:
	movzbl	0(%r13,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37400(%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.L2271
	jmp	.L2220
.L2269:
	imulq	$41576, %rbp, %rbp
	movl	$3, hrdbf_wa_tab+41496(%rbp)
	jmp	.L2220
.L2309:
	movl	$.LC90, %edi
	call	hrdbf_app_fail
.L2310:
	movl	$.LC91, %edi
	call	hrdbf_app_fail
.L2308:
	movl	$.LC89, %edi
	call	hrdbf_app_fail
.L2252:
	imulq	$41576, %r15, %r15
	leaq	hrdbf_wa_tab+32800(%r14), %r8
	cmpb	$0, hrdbf_wa_tab+33025(%r15)
	je	.L2257
	leaq	hrdbf_wa_tab+33025(%r14), %r8
.L2257:
	cmpb	$0, (%r8)
	jne	.L2258
	subl	$2, %eax
	movl	$.LC88, %r8d
	cmpl	$6, %eax
	ja	.L2258
	movq	CSWTCH.860(,%rax,8), %r8
.L2258:
	xorl	%edx, %edx
.L2259:
	addq	$1, %rdx
	cmpb	$0, .LC95(%rdx)
	jne	.L2259
	movl	$1, %eax
	movl	$2, %edi
	movl	$.LC95, %esi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	xorl	%edx, %edx
	cmpb	$0, (%r8)
	je	.L2260
.L2261:
	addq	$1, %rdx
	cmpb	$0, (%r8,%rdx)
	jne	.L2261
.L2260:
	movl	$1, %r9d
	movl	$2, %edi
	movq	%r8, %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$.LC87, %esi
	movq	%r9, %rax
	movq	%r9, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	call	hrdbf_app_exit
.L2311:
	movl	$.LC92, %edi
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
	jne	.L2315
	addq	$8, %rsp
	movl	%r12d, %edx
	movq	%rbp, %rsi
	movq	%r10, %rdi
	popq	%rbp
	popq	%r12
	jmp	hrdbf_file_open.part.0
	.p2align 4,,10
	.p2align 3
.L2315:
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
	je	.L2318
	cmpb	$0, 33008(%rdi)
	je	.L2318
	cmpb	$0, 40(%rdi)
	je	.L2318
	movl	$1, %eax
	testq	%rsi, %rsi
	je	.L2318
	movl	16(%rdi), %edx
	cmpq	%rsi, %rdx
	jb	.L2318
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
	je	.L2322
	.p2align 4,,10
	.p2align 3
.L2320:
	movq	33000(%r8), %rdi
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L2320
	testq	%rax, %rax
	jle	.L2328
	cmpq	%rdx, %rax
	ja	.L2328
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L2320
.L2322:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2328:
	movl	$7, %eax
.L2318:
	ret
	.size	hrdbf_file_write_record, .-hrdbf_file_write_record
	.p2align 4
	.globl	hrdbf_file_append
	.type	hrdbf_file_append, @function
hrdbf_file_append:
	endbr64
	movl	32992(%rdi), %eax
	testl	%eax, %eax
	je	.L2337
	cmpb	$0, 33008(%rdi)
	je	.L2337
	cmpb	$0, 40(%rdi)
	je	.L2337
	jmp	hrdbf_file_append.part.0
	.p2align 4,,10
	.p2align 3
.L2337:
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
	je	.L2342
	cmpb	$0, 33024(%rdi)
	je	.L2342
	cmpb	$0, 40(%rdi)
	je	.L2342
	jmp	hrdbf_file_write_memo.part.0
	.p2align 4,,10
	.p2align 3
.L2342:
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
	jle	.L2444
	testl	%r10d, %r10d
	je	.L2352
	movq	(%rdi), %r14
	movq	16(%rdi), %r13
	xorl	%r8d, %r8d
	.p2align 4,,10
	.p2align 3
.L2357:
	movl	%r10d, %edi
	subl	%r8d, %edi
	shrl	%edi
	leal	(%rdi,%r8), %eax
	movl	4(%r13,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.L2387
	xorl	%eax, %eax
	addq	%r14, %rcx
	jmp	.L2356
	.p2align 4,,10
	.p2align 3
.L2354:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2387
.L2356:
	movzbl	(%rsi,%rax), %r15d
	cmpb	%r15b, (%rcx,%rax)
	je	.L2354
	jb	.L2387
	leal	1(%rdi), %r8d
.L2353:
	cmpl	%r10d, %r8d
	jb	.L2357
	cmpl	%r12d, %r8d
	jnb	.L2377
	movl	%r8d, %eax
	leaq	0(%r13,%rax,8), %rax
.L2360:
	movl	4(%rax), %ecx
	testq	%rdx, %rdx
	je	.L2362
	xorl	%eax, %eax
	addq	%r14, %rcx
	jmp	.L2363
	.p2align 4,,10
	.p2align 3
.L2445:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2362
.L2363:
	movzbl	(%rsi,%rax), %edi
	cmpb	%dil, (%rcx,%rax)
	je	.L2445
.L2377:
	testl	%ebx, %ebx
	je	.L2348
	testl	%ebp, %ebp
	jne	.L2446
	movl	%r8d, %r12d
.L2348:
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
.L2387:
	movl	%edi, %r10d
	jmp	.L2353
.L2444:
	testl	%r10d, %r10d
	je	.L2447
	movq	(%rdi), %r14
	movq	16(%rdi), %r13
	xorl	%r8d, %r8d
	.p2align 4,,10
	.p2align 3
.L2374:
	movl	%r10d, %edi
	subl	%r8d, %edi
	shrl	%edi
	leal	(%rdi,%r8), %eax
	movl	4(%r13,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.L2391
	xorl	%eax, %eax
	addq	%r14, %rcx
	jmp	.L2373
	.p2align 4,,10
	.p2align 3
.L2371:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2391
.L2373:
	movzbl	(%rsi,%rax), %r15d
	cmpb	%r15b, (%rcx,%rax)
	je	.L2371
	jnb	.L2391
	leal	1(%rdi), %r8d
.L2370:
	cmpl	%r10d, %r8d
	jb	.L2374
	cmpl	%r12d, %r8d
	jnb	.L2377
	movl	%r8d, %eax
	leaq	0(%r13,%rax,8), %rax
.L2376:
	movl	4(%rax), %ecx
	testq	%rdx, %rdx
	je	.L2378
	xorl	%eax, %eax
	addq	%r14, %rcx
	jmp	.L2379
	.p2align 4,,10
	.p2align 3
.L2448:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2378
.L2379:
	movzbl	(%rsi,%rax), %edi
	cmpb	%dil, (%rcx,%rax)
	je	.L2448
	jmp	.L2377
	.p2align 4,,10
	.p2align 3
.L2391:
	movl	%edi, %r10d
	jmp	.L2370
.L2446:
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
.L2362:
	movl	$1, (%r9)
	movl	%r8d, %r12d
	testl	%ebp, %ebp
	je	.L2348
	movl	24(%r11), %r9d
	cmpl	%r8d, %r9d
	jbe	.L2380
	.p2align 4,,10
	.p2align 3
.L2369:
	movl	%r9d, %edi
	subl	%r8d, %edi
	shrl	%edi
	leal	(%rdi,%r8), %eax
	movl	4(%r13,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.L2365
	xorl	%eax, %eax
	addq	%r14, %rcx
	jmp	.L2368
	.p2align 4,,10
	.p2align 3
.L2366:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2365
.L2368:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, (%rcx,%rax)
	je	.L2366
	jnb	.L2365
	movl	%edi, %r9d
.L2367:
	cmpl	%r9d, %r8d
	jb	.L2369
.L2380:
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
.L2365:
	leal	1(%rdi), %r8d
	jmp	.L2367
.L2378:
	movl	$1, (%r9)
	movl	%r8d, %r12d
	testl	%ebp, %ebp
	je	.L2348
	movl	24(%r11), %r9d
	.p2align 4,,10
	.p2align 3
.L2439:
	cmpl	%r9d, %r8d
	jnb	.L2380
	movl	%r9d, %edi
	subl	%r8d, %edi
	shrl	%edi
	leal	(%rdi,%r8), %eax
	movl	4(%r13,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.L2381
	xorl	%eax, %eax
	addq	%r14, %rcx
	jmp	.L2384
	.p2align 4,,10
	.p2align 3
.L2382:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2381
.L2384:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, (%rcx,%rax)
	je	.L2382
	jb	.L2381
	movl	%edi, %r9d
	jmp	.L2439
.L2381:
	leal	1(%rdi), %r8d
	jmp	.L2439
.L2352:
	testl	%r12d, %r12d
	je	.L2348
	movq	16(%rdi), %r13
	movq	(%rdi), %r14
	xorl	%r8d, %r8d
	movq	%r13, %rax
	jmp	.L2360
.L2447:
	testl	%r12d, %r12d
	je	.L2348
	movq	16(%rdi), %r13
	movq	(%rdi), %r14
	xorl	%r8d, %r8d
	movq	%r13, %rax
	jmp	.L2376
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
	je	.L2453
	movq	%rsi, %r13
	testq	%rsi, %rsi
	je	.L2453
	cmpb	$0, 40(%rcx)
	movq	%rcx, %r14
	je	.L2453
	cmpw	$0, 16(%rsp)
	je	.L2453
	movq	%r8, %rbp
	testq	%r8, %r8
	je	.L2453
	movl	%edx, %ecx
	movq	%rcx, %rdx
	movq	%rcx, 32(%rsp)
	salq	$4, %rdx
	cmpq	%r9, %rdx
	ja	.L2453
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
	jne	.L2492
	testb	%cl, %cl
	jne	.L2453
.L2492:
	movzwl	18(%r13), %edi
	movw	%di, 108(%rsp)
	testw	%di, %di
	je	.L2453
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
	ja	.L2453
	movq	%rsi, %rax
	addq	$1, %rax
	movq	%rax, 48(%rsp)
	movq	32(%rsp), %rax
	cmpq	%rsi, %rax
	ja	.L2455
	testq	%rax, %rax
	je	.L2522
.L2456:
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
	jmp	.L2462
	.p2align 4,,10
	.p2align 3
.L2458:
	addq	$1, %rbx
	movq	%rdx, 8(%r14)
	movq	%r8, %r13
	addq	$16, %r14
	cmpq	%rbx, %r12
	jbe	.L2523
.L2462:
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
	je	.L2458
	movl	(%rdx), %edi
	movl	4(%rdx), %esi
	movl	%edi, %eax
	orl	%esi, %eax
	je	.L2524
	movq	%r13, %rdx
	movq	%r9, 24(%rsp)
	movq	%r8, 8(%rsp)
	call	hrntx_ts_key.part.0
	movq	24(%rsp), %r9
	movq	8(%rsp), %r8
.L2461:
	movq	%r13, %rdx
	jmp	.L2458
.L2455:
	movq	56(%rsp), %rdi
	movq	%rdi, %rax
	imulq	%rdi, %rax
	cmpq	%rax, 32(%rsp)
	jbe	.L2456
	.p2align 4,,10
	.p2align 3
.L2453:
	xorl	%eax, %eax
.L2449:
	addq	$136, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L2523:
	cmpq	$1, 32(%rsp)
	movq	40(%rsp), %rbx
	movq	64(%rsp), %r12
	movq	72(%rsp), %r13
	movq	80(%rsp), %r15
	movq	88(%rsp), %rbp
	jbe	.L2487
	movq	%r12, 24(%rsp)
	movl	32(%r15), %r10d
	leaq	16(%rbp), %r9
	movl	$1, %ecx
	movq	32(%rsp), %r11
	.p2align 4,,10
	.p2align 3
.L2474:
	movl	(%r9), %r8d
	movq	8(%r9), %rdx
	movq	%r9, %r12
	testl	%r10d, %r10d
	je	.L2465
	.p2align 4,,10
	.p2align 3
.L2464:
	movl	-16(%r12), %r14d
	movq	-8(%r12), %rsi
	movq	%r12, %rdi
	xorl	%eax, %eax
	movl	%r14d, 8(%rsp)
	.p2align 4,,10
	.p2align 3
.L2470:
	movzbl	(%rsi,%rax), %r14d
	cmpb	%r14b, (%rdx,%rax)
	jne	.L2525
	addq	$1, %rax
	cmpq	%rax, %rbx
	ja	.L2470
	movl	8(%rsp), %r14d
	cmpl	%r8d, %r14d
	jbe	.L2468
.L2469:
	movdqu	-16(%r12), %xmm0
	subq	$16, %r12
	movups	%xmm0, 16(%r12)
	cmpq	%rbp, %r12
	jne	.L2464
	jmp	.L2466
	.p2align 4,,10
	.p2align 3
.L2465:
	movl	-16(%r12), %r14d
	movq	-8(%r12), %rsi
	movq	%r12, %rdi
	xorl	%eax, %eax
	movl	%r14d, 8(%rsp)
	.p2align 4,,10
	.p2align 3
.L2473:
	movzbl	(%rsi,%rax), %r14d
	cmpb	%r14b, (%rdx,%rax)
	jne	.L2526
	addq	$1, %rax
	cmpq	%rax, %rbx
	ja	.L2473
	movl	8(%rsp), %r14d
	cmpl	%r8d, %r14d
	jbe	.L2468
.L2472:
	movdqu	-16(%r12), %xmm1
	subq	$16, %r12
	movups	%xmm1, 16(%r12)
	cmpq	%r12, %rbp
	jne	.L2465
.L2466:
	movq	%rbp, %rdi
	.p2align 4,,10
	.p2align 3
.L2468:
	addq	$1, %rcx
	movl	%r8d, (%rdi)
	addq	$16, %r9
	movq	%rdx, 8(%rdi)
	cmpq	%rcx, %r11
	jne	.L2474
	movq	24(%rsp), %r12
.L2487:
	movq	32(%rsp), %rax
	movq	56(%rsp), %rcx
	xorl	%edx, %edx
	leaq	1(%rax,%rcx), %rax
	divq	48(%rsp)
	movq	%rax, 64(%rsp)
	cmpq	%rcx, %rax
	ja	.L2453
	cmpq	$1, %rax
	jbe	.L2457
	movl	32(%r15), %esi
	testl	%esi, %esi
	jne	.L2453
.L2457:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2476:
	movzbl	0(%r13,%rax), %edx
	movb	%dl, (%r12,%rax)
	addq	$1, %rax
	cmpq	$1024, %rax
	jne	.L2476
	movq	64(%rsp), %rax
	testq	%rax, %rax
	je	.L2477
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
.L2480:
	movq	80(%rsp), %rcx
	cmpq	%rcx, 24(%rsp)
	je	.L2527
	movzbl	108(%rsp), %eax
	movzwl	16(%rsp), %ebx
	movb	%al, 0(%r13)
	movzbl	110(%rsp), %eax
	movb	%al, 1(%r13)
	movq	56(%rsp), %rax
	movq	%rax, 8(%rsp)
.L2479:
	movq	40(%rsp), %rax
	movq	88(%rsp), %rdi
	xorl	%r15d, %r15d
	salq	$4, %rax
	leaq	(%rdi,%rax), %rbp
	.p2align 4,,10
	.p2align 3
.L2482:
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
	jne	.L2482
.L2483:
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
	je	.L2528
	movq	%rax, 24(%rsp)
	jmp	.L2480
	.p2align 4,,10
	.p2align 3
.L2526:
	jb	.L2472
	jmp	.L2468
	.p2align 4,,10
	.p2align 3
.L2525:
	jb	.L2468
	jmp	.L2469
.L2527:
	movq	72(%rsp), %rax
	cmpq	%rax, 56(%rsp)
	jb	.L2453
	movzbl	%ah, %ecx
	movb	%al, 0(%r13)
	movzwl	16(%rsp), %ebx
	movb	%cl, 1(%r13)
	testq	%rax, %rax
	jne	.L2489
	movq	$0, 8(%rsp)
	jmp	.L2483
.L2524:
	movq	%r13, %rdx
	.p2align 4,,10
	.p2align 3
.L2460:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %r8
	jne	.L2460
	jmp	.L2461
.L2489:
	movq	72(%rsp), %rax
	movq	%rax, 8(%rsp)
	jmp	.L2479
.L2528:
	movq	64(%rsp), %rdi
	movq	120(%rsp), %r12
	movq	88(%rsp), %rbp
	cmpq	$1, %rdi
	je	.L2477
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
	jmp	.L2484
.L2491:
	movq	%r8, %r15
.L2484:
	leaq	-1(%r15), %rsi
	cmpq	%r14, 32(%rsp)
	jbe	.L2453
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
	jne	.L2491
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
.L2485:
	addq	64(%rsp), %rax
	movb	$0, 4(%r12)
	movb	%sil, 5(%r12)
	salq	$10, %rax
	movb	%cl, 6(%r12)
	movb	%dl, 7(%r12)
	jmp	.L2449
.L2522:
	movq	$1, 64(%rsp)
	jmp	.L2457
.L2477:
	movl	$4, %esi
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.L2485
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
	movq	%rdx, %r12
	pushq	%rbp
	pushq	%rbx
	subq	$440, %rsp
	testq	%rsi, %rsi
	movzwl	28(%rcx), %r14d
	movzwl	30(%rcx), %r10d
	sete	%al
	cmpq	$3, %rdx
	movl	16(%r8), %r15d
	setbe	%dl
	orb	%dl, %al
	jne	.L2534
	movq	%rdi, %r13
	testq	%rdi, %rdi
	je	.L2534
	cmpb	$0, 40(%r8)
	movq	%r8, %rbx
	je	.L2534
	testw	%r14w, %r14w
	je	.L2534
	testq	%r9, %r9
	je	.L2534
	movl	%r15d, %eax
	movq	%rax, (%rsp)
	salq	$4, %rax
	cmpq	496(%rsp), %rax
	ja	.L2534
	movl	(%rsi), %eax
	movq	%rsi, %rbp
	cmpl	$1023, %eax
	jbe	.L2534
	testl	$511, %eax
	jne	.L2534
	leaq	-512(%r12), %rsi
	movq	%rsi, 8(%rsp)
	cmpq	%rsi, %rax
	ja	.L2534
	leaq	0(%rbp,%rax), %rdi
	cmpw	$3, (%rdi)
	jne	.L2534
	cmpw	$1, 2(%rbp,%rax)
	jne	.L2534
	leaq	144(%rsp), %rdx
	movl	$10, %esi
	movq	%r9, 32(%rsp)
	movl	%r10d, 24(%rsp)
	movq	$512, 136(%rsp)
	movq	%rdi, 16(%rsp)
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L2534
	leaq	132(%rsp), %rax
	xorl	%edx, %edx
	movl	$10, %ecx
	pushq	%rax
	movq	24(%rsp), %rdi
	leaq	144(%rsp), %r9
	leaq	184(%rsp), %r8
	leaq	152(%rsp), %rsi
	call	cxkey
	popq	%rdx
	testl	%eax, %eax
	jne	.L2534
	movl	132(%rsp), %eax
	movl	%eax, 28(%rsp)
	cmpl	$1023, %eax
	jbe	.L2534
	movl	%eax, %esi
	movq	%rsi, 40(%rsp)
	testl	$511, %eax
	jne	.L2534
	movq	%rsi, %rax
	movq	8(%rsp), %rsi
	cmpq	%rsi, %rax
	ja	.L2534
	subq	%rax, %r12
	cmpq	$1023, %r12
	jbe	.L2534
	movl	$1, %eax
	cmpq	$0, (%rsp)
	movl	24(%rsp), %r10d
	movl	$1, %esi
	cmove	%eax, %r15d
	movq	32(%rsp), %r11
	movl	%eax, %ecx
	jmp	.L2537
.L2539:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.L2538
.L2537:
	movl	%esi, %edx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%edx, %r15d
	ja	.L2539
.L2538:
	movzwl	%r14w, %esi
	movl	$16, %edx
	movl	%ecx, %eax
	movl	$3, %edi
	movl	%esi, 24(%rsp)
	cmpl	%edx, %ecx
	cmovb	%edx, %eax
	movl	$1, %edx
.L2572:
	movl	$1, %ecx
	jmp	.L2540
	.p2align 4,,10
	.p2align 3
.L2542:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.L2541
.L2540:
	movl	%edx, %esi
	sall	%cl, %esi
	subl	$1, %esi
	cmpl	%esi, 24(%rsp)
	ja	.L2542
	movl	%ecx, %esi
	leal	0(,%rdi,4), %ecx
	subl	%esi, %ecx
	addl	%ecx, %ecx
	cmpl	$32, %ecx
	ja	.L2541
	cmpl	%ecx, %eax
	ja	.L2541
	movl	%edx, %r8d
	sall	%cl, %r8d
	subl	$1, %r8d
	cmpl	16(%rbx), %r8d
	jnb	.L2617
.L2541:
	cmpl	$6, %edi
	je	.L2534
	addl	$1, %edi
	jmp	.L2572
	.p2align 4,,10
	.p2align 3
.L2534:
	xorl	%eax, %eax
.L2529:
	addq	$440, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L2617:
	movzwl	%r14w, %r15d
	movl	%edi, %eax
	movl	%ecx, 48(%rsp)
	movl	%esi, 52(%rsp)
	leaq	(%r15,%rax), %rcx
	leaq	8(%r15), %rsi
	movl	%edi, 8(%rsp)
	movq	%rax, 72(%rsp)
	movq	%rsi, 80(%rsp)
	cmpq	$488, %rcx
	ja	.L2534
	cmpq	$500, %rsi
	ja	.L2534
	movl	$488, %eax
	xorl	%edx, %edx
	movq	(%rsp), %rdi
	divq	%rcx
	movq	%rax, 16(%rsp)
	testq	%rdi, %rdi
	je	.L2574
	movq	%rax, %rdx
	leaq	-1(%rdi,%rax), %rax
	movq	%rdx, %rdi
	xorl	%edx, %edx
	divq	%rdi
	xorl	%edx, %edx
	movq	%rax, %r12
	movl	$500, %eax
	divq	%rsi
	cmpq	%r12, %rax
	jb	.L2534
.L2543:
	movzwl	%r10w, %eax
	movq	%r11, %rsi
	xorl	%edx, %edx
	addq	$4, %rax
	salq	$4, %rax
	leaq	(%rbx,%rax), %rdi
	jmp	.L2544
.L2545:
	leal	1(%rdx), %eax
	movzwl	14(%rdi), %ecx
	addq	$16, %rsi
	movl	%eax, -16(%rsi)
	movzwl	32(%rbx), %eax
	addq	%rcx, %rax
	movzwl	34(%rbx), %ecx
	imulq	%rdx, %rcx
	addq	$1, %rdx
	addq	%rcx, %rax
	addq	(%rbx), %rax
	movq	%rax, -8(%rsi)
.L2544:
	cmpq	(%rsp), %rdx
	jb	.L2545
	movl	$16, %r9d
	movl	$1, %r10d
.L2546:
	cmpq	(%rsp), %r10
	jnb	.L2618
	movl	(%r11,%r9), %edi
	movq	8(%r11,%r9), %rcx
	movq	%r9, %rdx
.L2547:
	movl	-16(%r11,%rdx), %r8d
	movq	-8(%r11,%rdx), %rsi
	xorl	%eax, %eax
.L2551:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, (%rcx,%rax)
	jne	.L2619
	addq	$1, %rax
	cmpq	%rax, %r15
	ja	.L2551
	xorl	%eax, %eax
	cmpl	%r8d, %edi
	setb	%al
.L2553:
	testl	%eax, %eax
	je	.L2548
	movdqu	-16(%r11,%rdx), %xmm0
	movups	%xmm0, (%r11,%rdx)
	subq	$16, %rdx
	jne	.L2547
.L2548:
	addq	%r11, %rdx
	addq	$1, %r10
	addq	$16, %r9
	movl	%edi, (%rdx)
	movq	%rcx, 8(%rdx)
	jmp	.L2546
.L2574:
	movl	$1, %r12d
	jmp	.L2543
.L2619:
	sbbl	%eax, %eax
	shrl	$31, %eax
	jmp	.L2553
.L2618:
	movq	40(%rsp), %rbx
	xorl	%eax, %eax
	leaq	1024(%rbx), %r9
.L2555:
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, 0(%r13,%rax)
	addq	$1, %rax
	cmpq	%rax, %r9
	ja	.L2555
	movzbl	48(%rsp), %ecx
	movl	$1, %eax
	xorl	%edi, %edi
	xorl	%r10d, %r10d
	addl	8(%rsp), %r14d
	movq	%r13, 104(%rsp)
	salq	%cl, %rax
	movzbl	52(%rsp), %ecx
	movw	%r14w, 102(%rsp)
	subl	$1, %eax
	movq	%r9, 112(%rsp)
	movzbl	%ah, %ebx
	movl	%eax, %edx
	movb	%al, 100(%rsp)
	shrl	$24, %eax
	movl	%eax, 96(%rsp)
	movl	$1, %eax
	shrl	$16, %edx
	sall	%cl, %eax
	movl	%ebx, 92(%rsp)
	leaq	-1(%r12), %rbx
	subl	$1, %eax
	movb	%dl, 101(%rsp)
	movb	%al, 91(%rsp)
	movl	28(%rsp), %eax
	movq	%rbx, 64(%rsp)
	leal	1536(%rax), %ebp
	leaq	0(%r13,%r9), %rax
.L2556:
	cmpq	%r10, %r12
	je	.L2620
	cmpq	%r10, 64(%rsp)
	je	.L2576
	movq	16(%rsp), %rbx
	leaq	(%rbx,%rdi), %r9
	movq	%r9, %rbx
.L2557:
	subq	%rdi, %rbx
	movq	%rax, %rdx
	leaq	512(%rax), %r8
.L2558:
	movb	$0, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %r8
	jne	.L2558
	testq	%r10, %r10
	movb	$0, 1(%rax)
	sete	%cl
	xorl	%edx, %edx
	cmpq	$1, %r12
	movb	%bl, 2(%rax)
	sete	%dl
	movb	%bh, 3(%rax)
	andl	%ecx, %edx
	addl	$2, %edx
	movb	%dl, (%rax)
	testq	%r10, %r10
	je	.L2577
	leal	-1024(%rbp), %edx
.L2559:
	movzbl	100(%rsp), %esi
	movl	%edx, %ecx
	movb	%dl, 4(%rax)
	movl	$512, %r13d
	movb	%dh, 5(%rax)
	shrl	$24, %edx
	shrl	$16, %ecx
	cmpq	%r10, 64(%rsp)
	movb	%sil, 14(%rax)
	movzbl	92(%rsp), %esi
	movb	%dl, 7(%rax)
	movl	$-1, %edx
	movb	%sil, 15(%rax)
	movzbl	101(%rsp), %esi
	cmovne	%ebp, %edx
	movb	%cl, 6(%rax)
	movb	%sil, 16(%rax)
	movzbl	96(%rsp), %esi
	movl	%edx, %ecx
	shrl	$16, %ecx
	movb	%dl, 8(%rax)
	movb	%sil, 17(%rax)
	movzbl	91(%rsp), %esi
	movb	%cl, 10(%rax)
	movzwl	102(%rsp), %ecx
	movb	%sil, 18(%rax)
	movb	%sil, 19(%rax)
	movzbl	48(%rsp), %esi
	imull	%ebx, %ecx
	movb	%dh, 9(%rax)
	shrl	$24, %edx
	movb	%sil, 20(%rax)
	movl	52(%rsp), %esi
	movb	%dl, 11(%rax)
	movl	$488, %edx
	subl	%ecx, %edx
	movb	%sil, 21(%rax)
	movb	%sil, 22(%rax)
	movzbl	8(%rsp), %esi
	movb	%dl, 12(%rax)
	movb	%dh, 13(%rax)
	movq	$0, 56(%rsp)
	movq	$0, 32(%rsp)
	movb	%sil, 23(%rax)
	movq	%rdi, %rsi
	salq	$4, %rsi
.L2561:
	cmpq	%rbx, 32(%rsp)
	je	.L2621
	movq	56(%rsp), %rdi
	movl	(%r11,%rsi), %r14d
	movq	%rax, 120(%rsp)
	xorl	%edx, %edx
	addq	%rax, %rdi
.L2562:
	leal	0(,%rdx,8), %ecx
	movq	%r14, %rax
	shrq	%cl, %rax
	movb	%al, 24(%rdi,%rdx)
	addq	$1, %rdx
	cmpl	%edx, 8(%rsp)
	ja	.L2562
	movq	120(%rsp), %rax
	subq	%r15, %r13
	xorl	%edx, %edx
	leaq	0(%r13,%rax), %rdi
.L2563:
	movq	8(%r11,%rsi), %rcx
	movzbl	(%rcx,%rdx), %ecx
	movb	%cl, (%rdi,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %r15
	jne	.L2563
	movq	72(%rsp), %rdx
	addq	$1, 32(%rsp)
	addq	$16, %rsi
	addq	%rdx, 56(%rsp)
	jmp	.L2561
.L2621:
	addq	$1, %r10
	addl	$512, %ebp
	movq	%r9, %rdi
	movq	%r8, %rax
	jmp	.L2556
.L2577:
	orl	$-1, %edx
	jmp	.L2559
.L2576:
	movq	16(%rsp), %rsi
	movq	(%rsp), %rbx
	leaq	(%rsi,%rdi), %r9
	jmp	.L2557
.L2620:
	movq	112(%rsp), %r9
	movq	104(%rsp), %r13
	movq	%r9, 8(%rsp)
	cmpq	$1, %r12
	jbe	.L2566
	movq	%r12, %rax
	salq	$9, %rax
	addq	%r9, %rax
	movq	%rax, 8(%rsp)
	leaq	0(%r13,%rax), %rcx
	xorl	%eax, %eax
.L2567:
	movb	$0, (%rcx,%rax)
	addq	$1, %rax
	cmpq	$512, %rax
	jne	.L2567
	movl	28(%rsp), %eax
	movw	$1, (%rcx)
	leaq	(%rcx,%r15), %rdx
	xorl	%ebp, %ebp
	movb	%r12b, 2(%rcx)
	movq	16(%rsp), %r15
	xorl	%r10d, %r10d
	movq	%rcx, %r8
	movb	$-1, 11(%rcx)
	addl	$1024, %eax
	leaq	-1(%r12), %r14
	movq	$-256, 3(%rcx)
.L2570:
	movq	(%rsp), %rsi
	cmpq	%r10, %r14
	movq	%r8, %rcx
	leaq	(%r8,%rbp), %r8
	cmovne	%r15, %rsi
	salq	$4, %rsi
	leaq	-16(%r11,%rsi), %rdi
	xorl	%esi, %esi
.L2569:
	movq	8(%rdi), %rbx
	movzbl	(%rbx,%rsi), %ebx
	movb	%bl, 12(%r8,%rsi)
	addq	$1, %rsi
	cmpl	%esi, 24(%rsp)
	ja	.L2569
	movl	(%rdi), %ebx
	addq	$1, %r10
	movb	%ah, 18(%rdx)
	movq	%rcx, %r8
	movb	%al, 19(%rdx)
	addq	16(%rsp), %r15
	movl	%ebx, %esi
	movb	%bh, 14(%rdx)
	shrl	$24, %esi
	movb	%bl, 15(%rdx)
	movb	%sil, 12(%rdx)
	movl	%ebx, %esi
	movq	80(%rsp), %rbx
	shrl	$16, %esi
	movb	%sil, 13(%rdx)
	movl	%eax, %esi
	addq	%rbx, %rbp
	shrl	$24, %esi
	movb	%sil, 16(%rdx)
	movl	%eax, %esi
	addl	$512, %eax
	shrl	$16, %esi
	movb	%sil, 17(%rdx)
	addq	%rbx, %rdx
	cmpq	%r10, %r12
	jne	.L2570
.L2566:
	movq	40(%rsp), %rax
	movl	8(%rsp), %ebx
	movl	%ebx, 0(%r13,%rax)
	xorl	%eax, %eax
	cmpq	$1, %r12
	seta	%al
	addq	%r12, %rax
	salq	$9, %rax
	addq	%r9, %rax
	jmp	.L2529
	.size	hrcdx_build, .-hrcdx_build
	.p2align 4
	.type	hrntx_file_rebuild, @function
hrntx_file_rebuild:
	movq	(%rdi), %rdx
	testq	%rdx, %rdx
	je	.L2647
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
	leaq	0(,%rbp,8), %rcx
	movq	%rbp, %r15
	movq	%rcx, 8(%rsp)
	movl	76(%rdi), %ecx
	salq	$4, %r15
	testl	%ecx, %ecx
	je	.L2624
	movq	56(%rbx), %rax
	movq	40(%rdi), %rdi
	movq	$512, 72(%rsp)
	cmpq	$2047, %rax
	jbe	.L2679
	testl	$511, %eax
	jne	.L2679
	movl	(%rdi), %edx
	cmpl	$1023, %edx
	jbe	.L2679
	testl	$511, %edx
	jne	.L2679
	subq	$512, %rax
	cmpq	%rax, %rdx
	jbe	.L2683
	.p2align 4,,10
	.p2align 3
.L2679:
	movl	$1, %r8d
.L2622:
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
.L2624:
	movzwl	18(%rdx), %edx
	testl	%ebp, %ebp
	jne	.L2635
	movl	$4, %r8d
	testw	%dx, %dx
	je	.L2622
	movq	$1, 32(%rsp)
	movq	$2048, 16(%rsp)
.L2636:
	movzwl	30(%rbx), %eax
	salq	$4, %rax
	movzbl	75(%rax,%r12), %eax
	cmpb	$64, %al
	je	.L2652
	movq	$0, 24(%rsp)
	cmpb	$84, %al
	je	.L2652
.L2638:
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
	jbe	.L2678
	testq	%r13, %r13
	je	.L2678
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
	jbe	.L2640
	testq	%r14, %r14
	je	.L2640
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
	jne	.L2643
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r13, %rdi
	movq	%r15, %rdx
	movq	%r8, %rax
.L2681:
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
	jmp	.L2622
	.p2align 4,,10
	.p2align 3
.L2635:
	movzwl	%dx, %ecx
	leal	-1(%rbp,%rdx), %eax
	xorl	%edx, %edx
	movl	$4, %r8d
	divq	%rcx
	cmpq	%rcx, %rax
	ja	.L2622
	cmpq	$1, %rax
	jbe	.L2637
	leaq	2(%rax), %rdx
	addq	$9, %rax
	salq	$10, %rdx
	shrq	$3, %rax
	movq	%rdx, 16(%rsp)
	movq	%rax, 32(%rsp)
	jmp	.L2636
.L2629:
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
.L2678:
	movl	$8, %r8d
	jmp	.L2622
	.p2align 4,,10
	.p2align 3
.L2652:
	movq	%rbp, %rax
	salq	$4, %rax
	addq	%rbp, %rax
	movq	%rax, 24(%rsp)
	jmp	.L2638
	.p2align 4,,10
	.p2align 3
.L2647:
	movl	$6, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2640:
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
	jmp	.L2622
	.p2align 4,,10
	.p2align 3
.L2683:
	leaq	(%rdi,%rdx), %r13
	movl	$10, %esi
	leaq	80(%rsp), %rdx
	movq	%r13, %rdi
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L2679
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
	popq	%rdx
	testl	%eax, %eax
	jne	.L2679
	movl	68(%rsp), %ecx
	movq	%rcx, %rax
	cmpl	$1023, %ecx
	jbe	.L2679
	andl	$511, %eax
	movl	%eax, 16(%rsp)
	jne	.L2679
	movq	56(%rbx), %rax
	subq	$1024, %rax
	cmpq	%rcx, %rax
	jb	.L2679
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
	jnb	.L2678
	testq	%rax, %rax
	je	.L2678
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
	jbe	.L2629
	testq	%r13, %r13
	je	.L2629
	movq	56(%rbx), %rdx
	movq	40(%rbx), %rsi
	pushq	%r10
	movq	%r13, %r9
	pushq	%r15
	movq	%r12, %r8
	movq	%rbx, %rcx
	movq	%r14, %rdi
	call	hrcdx_build
	popq	%r11
	movq	%rax, %r15
	popq	%rax
	testq	%r15, %r15
	jne	.L2631
	movl	$11, %r8d
	movq	24(%rsp), %rsi
	movq	%r14, %rdi
	movq	%r15, %rdx
	movq	%r8, %rax
.L2680:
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
	jmp	.L2679
	.p2align 4,,10
	.p2align 3
.L2643:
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
	jne	.L2684
	movq	40(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L2645
	movq	56(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2645:
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L2646
	movq	64(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2646:
	movq	%r13, 40(%rbx)
	movq	56(%rsp), %rax
	movq	%r15, 56(%rbx)
	movq	%r14, 48(%rbx)
.L2682:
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
	jmp	.L2622
	.p2align 4,,10
	.p2align 3
.L2637:
	movq	$1, 32(%rsp)
	addq	$1, %rax
	salq	$10, %rax
	movq	%rax, 16(%rsp)
	jmp	.L2636
.L2684:
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r13, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.L2681
.L2631:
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
	je	.L2632
	movl	$11, %r8d
	movq	24(%rsp), %rsi
	movq	%r14, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.L2680
.L2632:
	movq	40(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L2633
	movq	56(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2633:
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L2634
	movq	64(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2634:
	movq	%r14, 40(%rbx)
	movq	32(%rsp), %rax
	movq	%r15, 56(%rbx)
	movq	%r13, 48(%rbx)
	jmp	.L2682
	.size	hrntx_file_rebuild, .-hrntx_file_rebuild
	.section	.rodata.str1.8
	.align 8
.LC97:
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
	je	.L2685
	leaq	hrdbf_wa_tab(%rdi), %rbx
	addq	$hrdbf_wa_tab+33192, %rdi
	movq	%rbx, %rsi
	call	hrntx_file_rebuild
	testl	%eax, %eax
	jne	.L2696
	movl	33216(%rbx), %ecx
	movq	24(%rbx), %rsi
	movq	%rcx, 33272(%rbx)
	testq	%rcx, %rcx
	je	.L2688
	movq	33208(%rbx), %rdi
	xorl	%eax, %eax
	jmp	.L2690
	.p2align 4,,10
	.p2align 3
.L2689:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.L2688
.L2690:
	movl	(%rdi,%rax,8), %edx
	cmpq	%rsi, %rdx
	jne	.L2689
	imulq	$41576, %rbp, %rbp
	movq	%rax, hrdbf_wa_tab+33272(%rbp)
.L2688:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.L2685:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	ret
.L2696:
	movl	$.LC97, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_rebuild_index, .-hrdbf_app_rebuild_index
	.section	.rodata.str1.8
	.align 8
.LC98:
	.string	"hbc: DBF memo creation path is invalid\n"
	.align 8
.LC99:
	.string	"hbc: DBF memo creation path contains NUL\n"
	.align 8
.LC100:
	.string	"hbc: DBF and memo paths must differ\n"
	.align 8
.LC101:
	.string	"hbc: DBF memo auxiliary creation failed and its incomplete file could not be removed\n"
	.align 8
.LC102:
	.string	"hbc: DBF memo auxiliary creation failed (new files only)\n"
	.align 8
.LC103:
	.string	"hbc: DBF memo table creation failed and rollback could not remove all new files\n"
	.align 8
.LC104:
	.string	"hbc: DBF memo table creation failed (new files only)\n"
	.text
	.p2align 4
	.globl	hrdbf_app_creatememo
	.type	hrdbf_app_creatememo, @function
hrdbf_app_creatememo:
	endbr64
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	subq	$4096, %rsp
	orq	$0, (%rsp)
	subq	$4096, %rsp
	orq	$0, (%rsp)
	leaq	-1(%rsi), %rax
	cmpq	$4090, %rax
	ja	.L2698
	cmpb	$47, -1(%rdi,%rsi)
	je	.L2698
	movq	%rdx, %rbp
	movq	%rcx, %r12
	xorl	%eax, %eax
	jmp	.L2699
	.p2align 4,,10
	.p2align 3
.L2715:
	movq	%rdx, %rax
.L2699:
	movzbl	(%rdi,%rax), %edx
	testb	%dl, %dl
	je	.L2721
	movb	%dl, (%rsp,%rax)
	leaq	1(%rax), %rdx
	cmpq	%rdx, %rsi
	jne	.L2715
	movb	$0, (%rsp,%rdx)
	movq	%rdx, %rsi
	.p2align 4,,10
	.p2align 3
.L2703:
	movq	%rsi, %rcx
	leaq	-1(%rsi), %rsi
	movzbl	-1(%rsp,%rcx), %edi
	cmpb	$47, %dil
	je	.L2701
	cmpb	$46, %dil
	je	.L2702
	testq	%rsi, %rsi
	jne	.L2703
.L2701:
	leaq	2(%rax), %rcx
.L2704:
	xorl	%eax, %eax
	leaq	4096(%rsp), %r13
	.p2align 4,,10
	.p2align 3
.L2708:
	movzbl	(%rsp,%rax), %esi
	movb	%sil, 0(%r13,%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L2708
.L2706:
	movb	$46, 4096(%rsp,%rdx)
	movl	$hrdbf_app_empty_memo, %esi
	movq	%r13, %rdi
	movb	$100, 4096(%rsp,%rcx)
	movb	$98, 4098(%rsp,%rdx)
	movb	$116, 4099(%rsp,%rdx)
	movb	$0, 4100(%rsp,%rdx)
	movl	$512, %edx
	call	hrdbf_app_create_new
	testl	%eax, %eax
	js	.L2722
	je	.L2723
	movq	%r12, %rdx
	movq	%rbp, %rsi
	movq	%rsp, %rdi
	call	hrdbf_app_create_new
	movl	%eax, %r8d
	testl	%eax, %eax
	jle	.L2724
	addq	$8192, %rsp
	movl	$1, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L2724:
	xorl	%edx, %edx
	movl	$87, %eax
	movq	%r13, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2717
	testl	%r8d, %r8d
	js	.L2717
	movl	$.LC104, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2702:
	subq	%rsi, %rdx
	cmpq	$4, %rdx
	jne	.L2707
	cmpb	$100, (%rsp,%rcx)
	je	.L2725
.L2707:
	movq	%rsi, %rdx
	testq	%rsi, %rsi
	jne	.L2704
	movl	$1, %ecx
	leaq	4096(%rsp), %r13
	jmp	.L2706
	.p2align 4,,10
	.p2align 3
.L2717:
	movl	$.LC103, %edi
	call	hrdbf_app_fail
.L2725:
	cmpb	$98, 1(%rsp,%rcx)
	jne	.L2707
	cmpb	$116, 2(%rsp,%rcx)
	jne	.L2707
	movl	$.LC100, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2721:
	movl	$.LC99, %edi
	call	hrdbf_app_fail
.L2698:
	movl	$.LC98, %edi
	call	hrdbf_app_fail
.L2723:
	movl	$.LC102, %edi
	call	hrdbf_app_fail
.L2722:
	movl	$.LC101, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_creatememo, .-hrdbf_app_creatememo
	.section	.rodata.str1.1
.LC105:
	.string	"hbc: DBF index flush failed\n"
.LC106:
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
	jne	.L2730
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
	jne	.L2731
	popq	%rbx
	popq	%rbp
	ret
.L2730:
	movl	$.LC105, %edi
	call	hrdbf_app_fail
.L2731:
	movl	$.LC106, %edi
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
.L2733:
	movl	%ebx, hrdbf_wa_cur(%rip)
	addl	$1, %ebx
	call	hrdbf_app_close
	cmpl	$8, %ebx
	jne	.L2733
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
	ja	.L2737
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.L2739
	.p2align 4,,10
	.p2align 3
.L2738:
	movzbl	(%rdi,%rax), %edx
	addq	$1, %rax
	movb	%dl, hrdbf_app_stage-1(%rax)
	cmpq	%rax, %rsi
	jne	.L2738
.L2739:
	movq	%rsi, hrdbf_app_stage_len(%rip)
	movl	$1, hrdbf_app_stage_set(%rip)
	ret
.L2737:
	movl	$.LC93, %edi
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
.LC107:
	.string	"hbc: DBF SELECT outside the 8 supported workareas\n"
	.align 8
.LC108:
	.string	"hbc: DBF SELECT 0 with all 8 supported workareas open\n"
	.text
	.p2align 4
	.globl	hrdbf_app_select
	.type	hrdbf_app_select, @function
hrdbf_app_select:
	endbr64
	testq	%rdi, %rdi
	jne	.L2748
	movl	$hrdbf_wa_tab+40, %eax
	.p2align 4,,10
	.p2align 3
.L2750:
	cmpb	$0, (%rax)
	je	.L2749
	addl	$1, %edi
	addq	$41576, %rax
	cmpl	$8, %edi
	jne	.L2750
	movl	$.LC108, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2748:
	leaq	-1(%rdi), %rax
	cmpq	$7, %rax
	ja	.L2756
	subl	$1, %edi
.L2749:
	movl	%edi, hrdbf_wa_cur(%rip)
	ret
.L2756:
	movl	$.LC107, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_select, .-hrdbf_app_select
	.p2align 4
	.globl	hrdbf_app_alias_area
	.type	hrdbf_app_alias_area, @function
hrdbf_app_alias_area:
	endbr64
	xorl	%ecx, %ecx
	xorl	%r10d, %r10d
	jmp	.L2763
	.p2align 4,,10
	.p2align 3
.L2758:
	addl	$1, %r10d
	addq	$41576, %rcx
	cmpl	$8, %r10d
	je	.L2770
.L2763:
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.L2758
	cmpq	%rsi, hrdbf_wa_tab+41568(%rcx)
	jne	.L2758
	testq	%rsi, %rsi
	je	.L2759
	xorl	%edx, %edx
	jmp	.L2762
	.p2align 4,,10
	.p2align 3
.L2771:
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	je	.L2759
.L2762:
	movzbl	(%rdi,%rdx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	cmpb	%al, hrdbf_wa_tab+41504(%rdx,%rcx)
	je	.L2771
	cmpq	%rsi, %rdx
	jne	.L2758
.L2759:
	leal	1(%r10), %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2770:
	xorl	%eax, %eax
	ret
	.size	hrdbf_app_alias_area, .-hrdbf_app_alias_area
	.section	.rodata.str1.8
	.align 8
.LC109:
	.string	"hbc: DBF SELECT: alias is not open\n"
	.text
	.p2align 4
	.globl	hrdbf_app_select_alias
	.type	hrdbf_app_select_alias, @function
hrdbf_app_select_alias:
	endbr64
	call	hrdbf_app_alias_area
	testq	%rax, %rax
	je	.L2774
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	ret
.L2774:
	movl	$.LC109, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_select_alias, .-hrdbf_app_select_alias
	.p2align 4
	.globl	hrdbf_app_alias_enter
	.type	hrdbf_app_alias_enter, @function
hrdbf_app_alias_enter:
	endbr64
	call	hrdbf_app_alias_area
	testq	%rax, %rax
	je	.L2775
	movl	hrdbf_wa_cur(%rip), %edx
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	leaq	1(%rdx), %rax
.L2775:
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
.LC110:
	.string	""
	.section	.rodata.str1.8
	.align 8
.LC111:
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
	jne	.L2783
	movl	%eax, %edi
	imulq	$41576, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	jne	.L2790
.L2788:
	xorl	%esi, %esi
	movl	$.LC110, %edi
.L2785:
	call	*%rdx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.L2791
	movl	$4, %eax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L2783:
	subq	$1, %rdi
	cmpq	$7, %rdi
	ja	.L2788
	imulq	$41576, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	je	.L2788
.L2790:
	movq	41568(%rdi), %rsi
	addq	$41504, %rdi
	jmp	.L2785
.L2791:
	movl	$.LC111, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_alias, .-hrdbf_app_alias
	.p2align 4
	.globl	hrdbf_app_setdel
	.type	hrdbf_app_setdel, @function
hrdbf_app_setdel:
	endbr64
	movslq	hrdbf_app_set_del(%rip), %rax
	testq	%rdi, %rdi
	js	.L2792
	setne	%dl
	movzbl	%dl, %edx
	movl	%edx, hrdbf_app_set_del(%rip)
.L2792:
	ret
	.size	hrdbf_app_setdel, .-hrdbf_app_setdel
	.section	.rodata.str1.8
	.align 8
.LC112:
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
	je	.L2807
	movl	hrdbf_app_set_del(%rip), %r8d
	movl	$0, 33280(%rdi)
	testl	%r8d, %r8d
	jne	.L2808
	cmpq	$0, 33192(%rdi)
	je	.L2803
	movl	33284(%rdi), %ecx
	testl	%ecx, %ecx
	jne	.L2804
.L2803:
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
.L2804:
	movq	$0, 33272(%rdi)
	call	hrdbf_app_order_sync
	movl	33216(%rdi), %eax
	testl	%eax, %eax
	sete	38(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.L2808:
	cmpq	$0, 33192(%rdi)
	je	.L2797
	movl	33284(%rdi), %esi
	testl	%esi, %esi
	jne	.L2798
.L2797:
	imulq	$41576, %rax, %rcx
	movl	hrdbf_wa_tab+16(%rcx), %edi
	testq	%rdi, %rdi
	je	.L2805
	movzwl	hrdbf_wa_tab+32(%rcx), %edx
	movzwl	hrdbf_wa_tab+34(%rcx), %r8d
	addq	hrdbf_wa_tab(%rcx), %rdx
	movl	$1, %ecx
	jmp	.L2800
	.p2align 4,,10
	.p2align 3
.L2801:
	leaq	1(%rcx), %rsi
	addq	%r8, %rdx
	cmpq	%rdi, %rcx
	je	.L2809
	movq	%rsi, %rcx
.L2800:
	cmpb	$42, (%rdx)
	je	.L2801
	cmpq	%rdi, %rcx
	seta	%dl
.L2799:
	imulq	$41576, %rax, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movb	%dl, hrdbf_wa_tab+39(%rax)
	movb	%dl, hrdbf_wa_tab+38(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L2809:
	cmpq	%rcx, %rsi
	movq	%rsi, %rcx
	seta	%dl
	jmp	.L2799
.L2805:
	movl	$1, %edx
	movl	$1, %ecx
	jmp	.L2799
.L2807:
	movl	$.LC83, %edi
	call	hrdbf_app_fail
.L2798:
	movl	$.LC112, %edi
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
	je	.L2825
	movl	$0, 33280(%rax)
	movl	hrdbf_app_set_del(%rip), %esi
	testl	%esi, %esi
	jne	.L2826
	cmpq	$0, 33192(%rax)
	je	.L2817
	movl	33284(%rax), %edx
	testl	%edx, %edx
	je	.L2817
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
.L2817:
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
.L2826:
	cmpq	$0, 33192(%rax)
	je	.L2813
	movl	33284(%rax), %ecx
	testl	%ecx, %ecx
	jne	.L2827
.L2813:
	imulq	$41576, %rdi, %rax
	movl	hrdbf_wa_tab+16(%rax), %r9d
	leaq	hrdbf_wa_tab(%rax), %rdx
	movq	%r9, %rcx
	jmp	.L2815
	.p2align 4,,10
	.p2align 3
.L2829:
	movzwl	34(%rdx), %eax
	movzwl	32(%rdx), %r8d
	leaq	-1(%rcx), %rsi
	imulq	%rsi, %rax
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%r8)
	jne	.L2828
	movq	%rsi, %rcx
.L2815:
	testq	%rcx, %rcx
	jne	.L2829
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
.L2828:
	imulq	$41576, %rdi, %rdi
	xorl	%eax, %eax
	movq	%rcx, 24(%rdx)
	movb	$0, 39(%rdx)
	movb	%al, hrdbf_wa_tab+38(%rdi)
	ret
.L2825:
	movl	$.LC83, %edi
	call	hrdbf_app_fail
.L2827:
	movl	$.LC112, %edi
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
	je	.L2872
	movl	hrdbf_app_set_del(%rip), %r8d
	movl	$0, 33280(%rax)
	testl	%r8d, %r8d
	jne	.L2873
	cmpq	$0, 33192(%rax)
	je	.L2845
	movl	33284(%rax), %edx
	testl	%edx, %edx
	je	.L2845
	testq	%rdi, %rdi
	je	.L2830
	movb	$0, 38(%rax)
	jle	.L2847
	movl	33216(%rax), %edx
	movq	33272(%rax), %rcx
	movq	%rdx, %rdi
	subq	33272(%rax), %rdi
	addq	%rsi, %rcx
	cmpq	%rsi, %rdi
	cmovnb	%rcx, %rdx
	movq	%rdx, 33272(%rax)
.L2849:
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.L2845:
	imulq	$41576, %r9, %rdi
	addq	$hrdbf_wa_tab, %rdi
	jmp	hrdbf_skip
	.p2align 4,,10
	.p2align 3
.L2873:
	cmpq	$0, 33192(%rax)
	je	.L2833
	movl	33284(%rax), %edi
	testl	%edi, %edi
	jne	.L2874
.L2833:
	testq	%rsi, %rsi
	jne	.L2875
.L2830:
	ret
	.p2align 4,,10
	.p2align 3
.L2875:
	imulq	$41576, %r9, %rdx
	movq	%rsi, %r8
	addq	$hrdbf_wa_tab, %rdx
	movb	$0, 38(%rdx)
	testq	%rsi, %rsi
	jle	.L2835
	movl	16(%rdx), %edi
	movq	24(%rdx), %rcx
	.p2align 4,,10
	.p2align 3
.L2853:
	cmpq	%rcx, %rdi
	jnb	.L2836
	jmp	.L2876
	.p2align 4,,10
	.p2align 3
.L2878:
	movzwl	34(%rdx), %eax
	imulq	%rsi, %rax
	movzwl	32(%rdx), %esi
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%rsi)
	jne	.L2877
.L2836:
	movq	%rcx, %rsi
	addq	$1, %rcx
	cmpq	%rcx, %rdi
	jnb	.L2878
	imulq	$41576, %r9, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movb	$1, hrdbf_wa_tab+39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L2847:
	movq	%rdi, %rcx
	movq	33272(%rax), %rdx
	negq	%rcx
	cmpq	%rcx, %rdx
	jnb	.L2850
	movq	$0, 33272(%rax)
	movb	$1, 38(%rax)
	jmp	.L2849
	.p2align 4,,10
	.p2align 3
.L2877:
	movq	%rcx, 24(%rdx)
	subq	$1, %r8
	jne	.L2853
.L2870:
	movb	$0, 39(%rdx)
	ret
.L2850:
	addq	%rdi, %rdx
	movq	%rdx, 33272(%rax)
	jmp	.L2849
.L2835:
	movl	16(%rdx), %edi
	movq	24(%rdx), %rcx
	negq	%rsi
	leal	1(%rdi), %r10d
	.p2align 4,,10
	.p2align 3
.L2851:
	cmpq	%r10, %rcx
	cmova	%r10, %rcx
	jmp	.L2842
	.p2align 4,,10
	.p2align 3
.L2839:
	movzwl	34(%rdx), %eax
	subq	$2, %r8
	imulq	%r8, %rax
	movzwl	32(%rdx), %r8d
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%r8)
	jne	.L2879
.L2842:
	movq	%rcx, %r8
	subq	$1, %rcx
	jne	.L2839
	movl	%edi, %edx
	testq	%rdx, %rdx
	je	.L2855
	imulq	$41576, %r9, %rcx
	leaq	1(%rdx), %r8
	movzwl	hrdbf_wa_tab+32(%rcx), %eax
	movzwl	hrdbf_wa_tab+34(%rcx), %esi
	addq	hrdbf_wa_tab(%rcx), %rax
	movl	$1, %ecx
	jmp	.L2841
	.p2align 4,,10
	.p2align 3
.L2844:
	leaq	1(%rcx), %rdi
	addq	%rsi, %rax
	cmpq	%rcx, %rdx
	je	.L2856
	movq	%rdi, %rcx
.L2841:
	cmpb	$42, (%rax)
	je	.L2844
.L2840:
	imulq	$41576, %r9, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movl	$1, %ecx
	movw	%cx, hrdbf_wa_tab+38(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L2879:
	movq	%rcx, 24(%rdx)
	subq	$1, %rsi
	jne	.L2851
	jmp	.L2870
.L2876:
	imulq	$41576, %r9, %r9
	movb	$1, hrdbf_wa_tab+39(%r9)
	ret
.L2855:
	movl	$1, %ecx
	jmp	.L2840
.L2856:
	movq	%r8, %rcx
	jmp	.L2840
.L2872:
	movl	$.LC83, %edi
	call	hrdbf_app_fail
.L2874:
	movl	$.LC112, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_skip, .-hrdbf_app_skip
	.section	.rodata.str1.8
	.align 8
.LC113:
	.string	"hbc: DBF index creation failed (format or I/O)\n"
	.align 8
.LC114:
	.string	"hbc: DBF INDEX ON over more than one index page is outside this increment (the oracle's page split follows the physical record order, probe mp1)\n"
	.align 8
.LC115:
	.string	"hbc: DBF INDEX ON over this field type is outside this increment (character, date and timestamp keys)\n"
	.align 8
.LC116:
	.string	"hbc: DBF index filename length outside supported range\n"
	.align 8
.LC117:
	.string	"hbc: DBF index filename contains NUL\n"
	.align 8
.LC118:
	.string	"hbc: DBF index key field not found in the open table\n"
	.align 8
.LC119:
	.string	"hbc: DBF INDEX ON over a numeric field is outside this increment (negative-key encoding measured, unimplemented)\n"
	.align 8
.LC120:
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
	je	.L3013
	leaq	-1(%rcx), %rax
	cmpq	$4090, %rax
	ja	.L3014
	movq	%rdi, %rbp
	movq	%rsi, %rbx
	movq	%rdx, %rdi
	xorl	%eax, %eax
	xorl	%edx, %edx
	jmp	.L2882
	.p2align 4,,10
	.p2align 3
.L2939:
	movq	%r12, %rax
.L2882:
	movzbl	(%rdi,%rax), %esi
	testb	%sil, %sil
	je	.L3015
	leaq	1(%rax), %r12
	cmpb	$47, %sil
	movb	%sil, 160(%rsp,%rax)
	leaq	160(%rsp), %r14
	cmove	%r12, %rdx
	cmpq	%r12, %rcx
	jne	.L2939
	cmpq	%r12, %rdx
	jnb	.L2885
	addq	%rdi, %rdx
	xorl	%ecx, %ecx
	addq	%r12, %rdi
	movl	$1, %esi
	.p2align 4,,10
	.p2align 3
.L2887:
	cmpb	$46, (%rdx)
	cmove	%rsi, %rcx
	addq	$1, %rdx
	cmpq	%rdi, %rdx
	jne	.L2887
	testq	%rcx, %rcx
	je	.L2885
.L2888:
	imulq	$41576, (%rsp), %r8
	movb	$0, 160(%rsp,%r12)
	movzwl	hrdbf_wa_tab+36(%r8), %r10d
	leaq	hrdbf_wa_tab(%r8), %rax
	movq	%rax, 48(%rsp)
	testq	%r10, %r10
	je	.L2889
	cmpq	$11, %rbx
	ja	.L2889
	movq	%r8, %r9
	xorl	%r13d, %r13d
	.p2align 4,,10
	.p2align 3
.L2890:
	xorl	%edx, %edx
	testq	%rbx, %rbx
	jne	.L2898
	jmp	.L2899
	.p2align 4,,10
	.p2align 3
.L3016:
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
	jne	.L2892
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	jbe	.L2891
	cmpq	$10, %rdx
	ja	.L2891
.L2898:
	movzbl	hrdbf_wa_tab+64(%r9,%rdx), %eax
	testb	%al, %al
	jne	.L3016
.L2892:
	cmpq	%rdx, %rbx
	je	.L2899
.L2896:
	addq	$1, %r13
	addq	$16, %r9
	cmpq	%r10, %r13
	jb	.L2890
.L2889:
	movl	$.LC118, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2891:
	cmpq	%rdx, %rbx
	jne	.L2896
	cmpq	$11, %rbx
	je	.L2897
.L2899:
	movq	%r13, %rax
	salq	$4, %rax
	leaq	hrdbf_wa_tab(%r8,%rax), %rax
	cmpb	$0, 64(%rax,%rdx)
	jne	.L2896
.L2897:
	imulq	$41576, (%rsp), %rdx
	movl	%r13d, %eax
	movl	%r13d, 8(%rsp)
	addq	$4, %rax
	salq	$4, %rax
	leaq	hrdbf_wa_tab(%rax,%rdx), %rcx
	movzbl	11(%rcx), %esi
	movl	%esi, %eax
	cmpb	$78, %sil
	je	.L3017
	subl	$64, %eax
	cmpb	$20, %al
	ja	.L2900
	cmpl	$64, %esi
	movq	$-1048602, %r9
	setne	%dil
	cmpl	$84, %esi
	setne	%sil
	btq	%rax, %r9
	jc	.L2900
	movl	hrdbf_wa_tab+41500(%rdx), %r11d
	testl	%r11d, %r11d
	jne	.L3018
	testb	%dil, %dil
	je	.L2941
	testb	%sil, %sil
	je	.L2941
	movzbl	12(%rcx), %ecx
	movl	$1022, %eax
	xorl	%edx, %edx
	addl	$10, %ecx
	divl	%ecx
	subl	$1, %eax
	andl	$-2, %eax
.L2903:
	imulq	$41576, (%rsp), %rcx
	leaq	hrdbf_wa_tab(%rcx), %rdx
	cmpl	%eax, hrdbf_wa_tab+16(%rcx)
	ja	.L3019
	leaq	33192(%r8), %rax
	cmpq	$0, 33192(%rdx)
	movq	%rdx, 16(%rsp)
	leaq	hrdbf_wa_tab+33192(%r8), %r15
	movq	%rax, 24(%rsp)
	je	.L2905
	leaq	hrdbf_wa_tab+37400(%r8), %rsi
	movq	%r15, %rdi
	call	hrntx_file_flush
	movq	16(%rsp), %rdx
	testl	%eax, %eax
	jne	.L3020
	movq	%r15, %rdi
	movq	%rdx, 16(%rsp)
	call	hrntx_file_close
	movq	16(%rsp), %rdx
	testl	%eax, %eax
	jne	.L3021
	cmpb	$0, 40(%rdx)
	movb	$0, 37400(%rdx)
	movl	$0, 33284(%rdx)
	movq	$0, 33272(%rdx)
	jne	.L2905
.L2908:
	movl	$.LC113, %edi
.L2910:
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2905:
	imulq	$41576, (%rsp), %rax
	movzwl	hrdbf_wa_tab+36(%rax), %edx
	leaq	hrdbf_wa_tab(%rax), %rcx
	cmpl	8(%rsp), %edx
	jbe	.L2908
	leaq	-1(%rbx), %rdx
	cmpq	$254, %rdx
	ja	.L2908
	movl	8(%rsp), %edi
	leaq	4(%rdi), %rdx
	movq	%rdi, 80(%rsp)
	salq	$4, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rsi
	movzbl	11(%rsi), %edx
	movl	%edx, %eax
	subl	$64, %eax
	cmpb	$20, %al
	ja	.L2911
	cmpl	$64, %edx
	movq	$-1048602, %r9
	setne	%dil
	cmpl	$84, %edx
	setne	%r8b
	btq	%rax, %r9
	jc	.L2911
	testb	%r8b, %r8b
	je	.L2912
	testb	%dil, %dil
	je	.L2912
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
	ja	.L2913
	movq	$0, 72(%rsp)
	movl	%edx, %eax
	movq	%rax, 64(%rsp)
.L2915:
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
	jbe	.L2908
	movq	%rsi, 8(%rsp)
	testq	%rsi, %rsi
	je	.L2908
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
	jbe	.L2918
	movq	8(%rsp), %rax
	leaq	2048(%rax), %rdx
	testq	%rdi, %rdi
	je	.L2918
	.p2align 4,,10
	.p2align 3
.L2920:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L2920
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
.L2921:
	movzbl	-22(%rbp,%rax), %ecx
	addq	$1, %rax
	movb	%cl, -1(%rax)
	cmpq	%rdx, %rax
	jne	.L2921
	cmpq	$0, 40(%rsp)
	je	.L2922
	movq	8(%rsp), %rax
	movb	$1, 280(%rax)
.L2922:
	movzwl	60(%rsp), %ecx
	movq	8(%rsp), %rbx
	movzwl	58(%rsp), %esi
	leaq	4(%rcx,%rcx), %rdx
	leaq	1026(%rbx), %rax
	leaq	1028(%rbx,%rcx,2), %rcx
.L2923:
	movb	%dl, (%rax)
	addq	$2, %rax
	movb	%dh, -1(%rax)
	addq	%rsi, %rdx
	cmpq	%rax, %rcx
	jne	.L2923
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
	jne	.L2925
	movl	$11, %r8d
	movl	$2048, %esi
	movq	%rbp, %rdi
	movq	%r13, %rdx
	movq	%r8, %rax
.L3011:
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
	movl	$.LC113, %edi
	jmp	.L2910
	.p2align 4,,10
	.p2align 3
.L2885:
	movb	$46, 160(%rsp,%r12)
	leaq	5(%rax), %r12
	movb	$110, 162(%rsp,%rax)
	movb	$116, 163(%rsp,%rax)
	movb	$120, 164(%rsp,%rax)
	jmp	.L2888
.L2941:
	movl	$36, %eax
	jmp	.L2903
.L2912:
	imulq	$41576, (%rsp), %rax
	movl	hrdbf_wa_tab+16(%rax), %eax
	cmpl	$36, %eax
	ja	.L2913
	movq	%rax, 64(%rsp)
	cmpl	$64, %edx
	je	.L2945
	cmpl	$84, %edx
	je	.L2945
	movw	$25, 58(%rsp)
	movw	$36, 60(%rsp)
	movw	$17, 62(%rsp)
	movq	$0, 72(%rsp)
	jmp	.L2915
	.p2align 4,,10
	.p2align 3
.L2945:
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
	jmp	.L2915
.L2913:
	movl	$.LC114, %edi
	jmp	.L2910
.L2900:
	movl	$.LC115, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2911:
	movl	$.LC115, %edi
	jmp	.L2910
.L2918:
	movq	8(%rsp), %rdi
	movl	$11, %eax
	movl	$2048, %esi
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L2908
.L3015:
	movl	$.LC117, %edi
	call	hrdbf_app_fail
.L2925:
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
	jne	.L3022
	movl	$438, %r10d
	movl	$257, %r9d
	movl	$524865, %edx
	movq	$-100, %rdi
.L2927:
	movq	%r9, %rax
	movq	%r14, %rsi
#APP
# 8 "runtime/hrntx_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L2927
	xorl	%r10d, %r10d
	movl	$18, %r9d
	movq	%rax, %rdi
	testq	%rax, %rax
	js	.L3023
.L2928:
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
	je	.L2929
	testq	%rax, %rax
	jle	.L3024
	addq	%rax, %r10
.L2929:
	cmpq	%r10, %r13
	ja	.L2928
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L3012
	imulq	$41576, (%rsp), %rax
	movq	hrdbf_wa_tab+33232(%rax), %rdi
	addq	$hrdbf_wa_tab, %rax
	testq	%rdi, %rdi
	je	.L2932
	movq	33248(%rax), %rsi
	movl	$11, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2932:
	imulq	$41576, (%rsp), %rax
	movq	hrdbf_wa_tab+33240(%rax), %rdi
	addq	$hrdbf_wa_tab, %rax
	testq	%rdi, %rdi
	je	.L2933
	movq	33256(%rax), %rsi
	xorl	%edx, %edx
	movl	$11, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2933:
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
.L2934:
	movzbl	(%r14,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37400(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %r12
	jne	.L2934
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
.L3023:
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
	jmp	.L2908
.L3024:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L3012:
	movl	$11, %r8d
	movq	8(%rsp), %rdi
	movl	$2048, %esi
	movq	%r8, %rax
	jmp	.L3011
.L3022:
	movl	$11, %r8d
	movq	8(%rsp), %rdi
	movl	$2048, %esi
	movq	%rbx, %rdx
	movq	%r8, %rax
	jmp	.L3011
.L3014:
	movl	$.LC116, %edi
	call	hrdbf_app_fail
.L3020:
	movl	$.LC105, %edi
	call	hrdbf_app_fail
.L3021:
	movl	$.LC91, %edi
	call	hrdbf_app_fail
.L3017:
	movl	$.LC119, %edi
	call	hrdbf_app_fail
.L3013:
	movl	$.LC83, %edi
	call	hrdbf_app_fail
.L3018:
	movl	$.LC120, %edi
	call	hrdbf_app_fail
.L3019:
	movl	$.LC114, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_indexon, .-hrdbf_app_indexon
	.section	.rodata.str1.8
	.align 8
.LC121:
	.string	"hbc: INDEX ON TAG requires a DBFCDX workarea\n"
	.align 8
.LC122:
	.string	"hbc: INDEX ON TAG requires a writable exclusive DBFCDX workarea\n"
	.align 8
.LC123:
	.string	"hbc: adding a tag to an existing CDX is outside this increment\n"
	.align 8
.LC124:
	.string	"hbc: CDX field and tag names must be 1 to 10 characters\n"
	.align 8
.LC125:
	.string	"hbc: CDX tag requires an ordinary identifier\n"
	.align 8
.LC126:
	.string	"hbc: first structural CDX tag requires a character field\n"
	.align 8
.LC127:
	.string	"hbc: first structural CDX tag exceeds the single-leaf subset\n"
	.align 8
.LC128:
	.string	"hbc: DBF already declares a structural index\n"
	.align 8
.LC129:
	.string	"hbc: CDX creation allocation failed\n"
	.align 8
.LC130:
	.string	"hbc: CDX single-leaf image construction failed\n"
	.align 8
.LC131:
	.string	"hbc: CDX creation failed and the incomplete new index could not be removed\n"
	.align 8
.LC132:
	.string	"hbc: CDX exclusive creation failed; existing files are not replaced\n"
	.align 8
.LC133:
	.string	"hbc: CDX reopen failed and the new index could not be removed\n"
	.align 8
.LC134:
	.string	"hbc: CDX creation could not reopen the new tag\n"
	.align 8
.LC135:
	.string	"hbc: DBF structural flag write failed and the new CDX could not be removed\n"
	.align 8
.LC136:
	.string	"hbc: CDX creation could not mark the DBF header\n"
	.text
	.p2align 4
	.globl	hrdbf_app_indextag
	.type	hrdbf_app_indextag, @function
hrdbf_app_indextag:
	endbr64
	pushq	%r15
	pxor	%xmm0, %xmm0
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movq	%rdi, %rbp
	pushq	%rbx
	subq	$136, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rcx, 8(%rsp)
	imulq	$41576, %rax, %r8
	movq	%rax, 16(%rsp)
	salq	$12, %rax
	movq	%rax, 48(%rsp)
	leaq	hrdbf_app_struct_path(%rax), %r13
	movq	$0, 112(%rsp)
	movzwl	hrdbf_wa_tab+36(%r8), %eax
	leaq	hrdbf_wa_tab(%r8), %rdi
	movaps	%xmm0, 80(%rsp)
	cmpb	$0, hrdbf_wa_tab+40(%r8)
	movq	%rdi, 40(%rsp)
	movq	%rax, (%rsp)
	movaps	%xmm0, 96(%rsp)
	je	.L3098
	leaq	hrdbf_wa_tab(%r8), %rax
	movl	33288(%rax), %r11d
	testl	%r11d, %r11d
	je	.L3099
	movl	hrdbf_wa_tab+32992(%r8), %r10d
	testl	%r10d, %r10d
	je	.L3028
	movl	hrdbf_wa_tab+41500(%r8), %r9d
	testl	%r9d, %r9d
	jne	.L3028
	movq	48(%rsp), %rax
	cmpb	$0, hrdbf_app_struct_path(%rax)
	je	.L3028
	movq	hrdbf_wa_tab+33192(%r8), %r12
	testq	%r12, %r12
	jne	.L3031
	movq	%rsi, %rbx
	movq	%rdx, %r14
	xorl	%r10d, %r10d
	movl	$257, %r15d
	movq	$-100, %rdi
	movl	$524288, %edx
	movq	%r13, %rsi
	.p2align 4,,10
	.p2align 3
.L3032:
	movq	%r15, %rax
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3032
	movq	%rsi, %r13
	movq	%rax, %r9
	cmpq	$-2, %rax
	je	.L3078
	cmpq	$-20, %rax
	je	.L3078
	testq	%rax, %rax
	js	.L3031
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r9, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L3031:
	movl	$.LC123, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L3078:
	movq	8(%rsp), %rax
	subq	$1, %rax
	cmpq	$9, %rax
	ja	.L3035
	leaq	-1(%rbx), %rax
	cmpq	$9, %rax
	ja	.L3035
	movq	8(%rsp), %rax
	movq	%r14, %rdx
	movabsq	$-149533581247488, %rsi
	leaq	(%rax,%r14), %rcx
	.p2align 4,,10
	.p2align 3
.L3041:
	movzbl	(%rdx), %eax
	subl	$48, %eax
	cmpb	$47, %al
	jbe	.L3100
.L3039:
	movl	$.LC125, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L3100:
	btq	%rax, %rsi
	jc	.L3039
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.L3041
	imulq	$41576, 16(%rsp), %rax
	movzwl	hrdbf_wa_tab+36(%rax), %r9d
	testq	%r9, %r9
	je	.L3074
	addq	$hrdbf_wa_tab+64, %r8
	xorl	%edi, %edi
	.p2align 4,,10
	.p2align 3
.L3049:
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.L3043:
	movzbl	(%r8,%rdx), %eax
	leal	-97(%rax), %esi
	leal	-32(%rax), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %eax
	cmpb	%al, 0(%rbp,%rdx)
	jne	.L3101
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	jne	.L3043
.L3044:
	cmpb	$0, (%r8,%rdx)
	je	.L3076
.L3047:
	addq	$1, %rdi
	addq	$16, %r8
	cmpq	%rdi, %r9
	jne	.L3049
.L3042:
	cmpq	%rdi, (%rsp)
	je	.L3050
.L3048:
	imulq	$41576, 16(%rsp), %rsi
	movq	(%rsp), %rax
	addq	$4, %rax
	salq	$4, %rax
	leaq	hrdbf_wa_tab(%rax,%rsi), %rax
	cmpb	$67, 11(%rax)
	jne	.L3050
	movzbl	12(%rax), %ecx
	movb	%cl, 62(%rsp)
	cmpb	$-16, %cl
	ja	.L3051
	addl	$4, %ecx
	movl	$488, %eax
	xorl	%edx, %edx
	divl	%ecx
	leaq	hrdbf_wa_tab(%rsi), %r15
	cmpl	%eax, hrdbf_wa_tab+16(%rsi)
	ja	.L3051
	movq	32960(%r15), %rax
	movzbl	28(%rax), %eax
	movb	%al, 63(%rsp)
	testb	$1, %al
	jne	.L3102
	movl	$34, %r10d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$3, %edx
	movq	$-1, %r8
	movl	$9, %eax
	movl	$3072, %esi
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	leaq	4095(%rax), %rcx
	cmpq	$4095, %rcx
	cmovnb	%rax, %r12
	cmovb	%rdi, %rax
	movq	%rax, 32(%rsp)
	movl	16(%r15), %eax
	addl	$1, %eax
	movq	%rax, %rsi
	movl	$9, %eax
	salq	$4, %rsi
	movq	%rsi, 24(%rsp)
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r15
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L3055
	cmpq	$0, 32(%rsp)
	je	.L3055
	testq	%r15, %r15
	je	.L3055
	movzbl	62(%rsp), %eax
	movq	8(%rsp), %rsi
	movl	$1, %edi
	movq	%r12, %rdx
	movl	$1024, (%r12)
	movw	%ax, 108(%rsp)
	movzwl	(%rsp), %eax
	subq	%rsi, %rdx
	movl	$1112032082, 20(%r12)
	leaq	1536(%rdx), %rcx
	movw	%ax, 110(%rsp)
	movabsq	$144119586153824266, %rax
	movq	%rax, 12(%r12)
	movabsq	$-4294901757, %rax
	movq	%rax, 1024(%r12)
	movl	$485, %eax
	movl	$65537, 504(%r12)
	subl	%esi, %eax
	movb	%al, 1036(%r12)
	movabsq	$1157160121948700417, %rax
	movq	%rax, 1037(%r12)
	movl	$10, %eax
	movw	%di, 510(%r12)
	subl	%esi, %eax
	movl	$-1, 1032(%r12)
	sall	$4, %eax
	movl	$197636, 1045(%r12)
	movb	$6, 1049(%r12)
	movb	%al, 1050(%r12)
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L3058:
	movzbl	(%r14,%rax), %edx
	movb	%dl, (%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	ja	.L3058
	movzbl	62(%rsp), %eax
	movl	$4, %ecx
	movl	$256, %esi
	movl	$2560, 1536(%r12)
	movl	$90112, 1549(%r12)
	movw	%cx, 1553(%r12)
	movb	$2, 1555(%r12)
	movw	%si, 2041(%r12)
	movb	$0, 2043(%r12)
	movb	$0, 2047(%r12)
	movb	%al, 1548(%r12)
	leal	1(%rbx), %eax
	movb	%al, 2040(%r12)
	movb	%al, 2046(%r12)
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L3059:
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, 2048(%r12,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	ja	.L3059
	subq	$8, %rsp
	movl	$3072, %edx
	movq	%r15, %r9
	movq	%r12, %rsi
	pushq	32(%rsp)
	movq	56(%rsp), %r8
	movq	%r12, %rdi
	leaq	96(%rsp), %rcx
	call	hrcdx_build
	movq	%rax, %rbx
	popq	%rax
	popq	%rdx
	cmpq	$3072, %rbx
	jne	.L3103
	movl	$3072, %edx
	movq	%r12, %rsi
	movq	%r13, %rdi
	call	hrdbf_app_create_new
	testl	%eax, %eax
	js	.L3104
	je	.L3105
	movl	$11, %r8d
	movq	32(%rsp), %rdi
	xorl	%edx, %edx
	movq	%rbx, %rsi
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	24(%rsp), %rsi
	movq	%r8, %rax
	movq	%r15, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$41576, %r10, %r10
	addq	$hrdbf_wa_tab+33192, %r10
	movq	%r10, %rdi
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L3066
	movq	40(%rsp), %rdx
	movl	$1, %ecx
	movq	%r13, %rsi
	movq	%r10, %rdi
	call	hrntx_file_open.part.0
	testl	%eax, %eax
	jne	.L3066
	movzbl	63(%rsp), %eax
	leaq	79(%rsp), %rsi
	movl	$1, %edx
	movl	$18, %r9d
	imulq	$41576, 16(%rsp), %r8
	orl	$1, %eax
	movb	%al, 79(%rsp)
	addq	$hrdbf_wa_tab, %r8
	.p2align 4,,10
	.p2align 3
.L3068:
	movq	33000(%r8), %rdi
	movl	$28, %r10d
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L3068
	cmpq	$1, %rax
	je	.L3069
	xorl	%edx, %edx
	movl	$87, %eax
	movq	%r13, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L3106
	movl	$.LC136, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L3101:
	cmpq	%rdx, %rbx
	jne	.L3047
	jmp	.L3044
	.p2align 4,,10
	.p2align 3
.L3066:
	xorl	%edx, %edx
	movl	$87, %eax
	movq	%r13, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L3107
	movl	$.LC134, %edi
	call	hrdbf_app_fail
.L3076:
	movq	%rdi, (%rsp)
	jmp	.L3048
.L3107:
	movl	$.LC133, %edi
	call	hrdbf_app_fail
.L3106:
	movl	$.LC135, %edi
	call	hrdbf_app_fail
.L3069:
	movq	32960(%r8), %rax
	movzbl	79(%rsp), %edx
	movl	hrdbf_wa_cur(%rip), %esi
	movb	%dl, 28(%rax)
	movq	48(%rsp), %rax
	imulq	$41576, %rsi, %rcx
	movzbl	hrdbf_app_struct_path(%rax), %edx
	xorl	%eax, %eax
	movb	%dl, hrdbf_wa_tab+37400(%rcx)
	testb	%dl, %dl
	je	.L3072
	.p2align 4,,10
	.p2align 3
.L3073:
	addq	$1, %rax
	movzbl	0(%r13,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37400(%rcx,%rax)
	testb	%dl, %dl
	jne	.L3073
.L3072:
	imulq	$41576, %rsi, %rax
	movl	$1, hrdbf_wa_tab+41496(%rax)
	movl	$1, hrdbf_wa_tab+33284(%rax)
	call	hrdbf_app_top
	addq	$136, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L3074:
	xorl	%edi, %edi
	jmp	.L3042
.L3055:
	movl	$.LC129, %edi
	call	hrdbf_app_fail
.L3105:
	movl	$.LC132, %edi
	call	hrdbf_app_fail
.L3104:
	movl	$.LC131, %edi
	call	hrdbf_app_fail
.L3103:
	movl	$.LC130, %edi
	call	hrdbf_app_fail
.L3051:
	movl	$.LC127, %edi
	call	hrdbf_app_fail
.L3035:
	movl	$.LC124, %edi
	call	hrdbf_app_fail
.L3028:
	movl	$.LC122, %edi
	call	hrdbf_app_fail
.L3102:
	movl	$.LC128, %edi
	call	hrdbf_app_fail
.L3098:
	movl	$.LC83, %edi
	call	hrdbf_app_fail
.L3050:
	movl	$.LC126, %edi
	call	hrdbf_app_fail
.L3099:
	movl	$.LC121, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_indextag, .-hrdbf_app_indextag
	.section	.rodata.str1.8
	.align 8
.LC137:
	.string	"hbc: CDX direct character key field width must be <=240\n"
	.align 8
.LC138:
	.string	"hbc: DBF index read-only open rejected (subset, format, DBF mismatch, size or I/O)\n"
	.align 8
.LC139:
	.string	"hbc: structural CDX on a readonly=.F. open is outside this increment (index maintenance)\n"
	.align 8
.LC140:
	.string	"hbc: structural CDX present but not admitted (one tag, subset, size or format)\n"
	.align 8
.LC141:
	.string	"hbc: structural CDX on a shared=.T. open is outside this increment (index lock protocol)\n"
	.align 8
.LC142:
	.string	"hbc: DBF index on a shared=.T. open is outside this increment (index lock protocol)\n"
	.align 8
.LC143:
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
	je	.L3156
	leaq	-1(%rsi), %rax
	movq	%rsi, %rbx
	cmpq	$4090, %rax
	ja	.L3157
	xorl	%edx, %edx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L3110:
	movzbl	(%rdi,%rax), %ecx
	testb	%cl, %cl
	je	.L3158
	movb	%cl, (%rsp,%rax)
	addq	$1, %rax
	cmpb	$47, %cl
	cmove	%rax, %rdx
	cmpq	%rbx, %rax
	jne	.L3110
	movq	%rbx, %rax
	xorl	%ecx, %ecx
	cmpq	%rbx, %rdx
	jnb	.L3113
	movl	$1, %esi
	.p2align 4,,10
	.p2align 3
.L3115:
	cmpb	$46, (%rdi,%rdx)
	cmove	%rdx, %rax
	cmove	%esi, %ecx
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	jne	.L3115
.L3113:
	imulq	$41576, %r10, %r8
	movl	hrdbf_wa_tab+33288(%r8), %r12d
	testl	%r12d, %r12d
	jne	.L3159
.L3116:
	imulq	$41576, %r10, %rax
	leaq	hrdbf_wa_tab(%rax), %rdx
	movl	hrdbf_wa_tab+41500(%rax), %eax
	testl	%eax, %eax
	jne	.L3160
	cmpq	$0, 33192(%rdx)
	jne	.L3161
	testl	%ecx, %ecx
	je	.L3162
.L3127:
	imulq	$41576, %r10, %rbp
	movb	$0, (%rsp,%rbx)
	leaq	hrdbf_wa_tab(%rbp), %r13
	addq	$hrdbf_wa_tab+33192, %rbp
	movq	%rbp, %rdi
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L3129
	movl	%r12d, %ecx
	movq	%r13, %rdx
	movq	%rsp, %rsi
	movq	%rbp, %rdi
	call	hrntx_file_open.part.0
	testl	%eax, %eax
	jne	.L3163
	movl	hrdbf_wa_cur(%rip), %esi
	xorl	%eax, %eax
	imulq	$41576, %rsi, %rcx
	.p2align 4,,10
	.p2align 3
.L3133:
	movzbl	(%rsp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37400(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %rbx
	jne	.L3133
	imulq	$41576, %rsi, %rsi
	movl	$1, hrdbf_wa_tab+33284(%rsi)
	call	hrdbf_app_top
.L3122:
	addq	$4104, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L3159:
	cmpq	%rax, hrdbf_wa_tab+37392(%r8)
	jne	.L3116
	testq	%rax, %rax
	je	.L3117
	movl	$1, %r9d
	xorl	%esi, %esi
	xorl	%r13d, %r13d
	.p2align 4,,10
	.p2align 3
.L3120:
	movzbl	(%rdi,%rsi), %edx
	leal	-97(%rdx), %ebp
	leal	-32(%rdx), %r11d
	cmpb	$26, %bpl
	cmovb	%r11d, %edx
	cmpb	%dl, hrdbf_wa_tab+33292(%r8,%rsi)
	cmovne	%r13d, %r9d
	addq	$1, %rsi
	cmpq	%rsi, %rax
	jne	.L3120
	testl	%r9d, %r9d
	je	.L3116
.L3117:
	imulq	$41576, %r10, %rdx
	movl	hrdbf_wa_tab+41496(%rdx), %eax
	addq	$hrdbf_wa_tab, %rdx
	cmpl	$1, %eax
	je	.L3164
	cmpl	$2, %eax
	je	.L3165
	cmpl	$3, %eax
	je	.L3166
	cmpl	$4, %eax
	jne	.L3116
	movl	$.LC141, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L3162:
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
	jmp	.L3127
.L3164:
	movl	$1, 33284(%rdx)
	call	hrdbf_app_top
	jmp	.L3122
.L3158:
	movl	$.LC117, %edi
	call	hrdbf_app_fail
.L3160:
	movl	$.LC142, %edi
	call	hrdbf_app_fail
.L3163:
	movl	hrdbf_wa_cur(%rip), %r10d
.L3129:
	imulq	$41576, %r10, %r10
	cmpl	$0, hrdbf_wa_tab+33288(%r10)
	je	.L3138
	cmpl	$3, %eax
	je	.L3137
.L3138:
	movl	$.LC138, %edi
.L3131:
	call	hrdbf_app_fail
.L3137:
	movl	$.LC137, %edi
	jmp	.L3131
.L3166:
	movl	$.LC140, %edi
	call	hrdbf_app_fail
.L3165:
	movl	$.LC139, %edi
	call	hrdbf_app_fail
.L3161:
	movl	$.LC143, %edi
	call	hrdbf_app_fail
.L3157:
	movl	$.LC116, %edi
	call	hrdbf_app_fail
.L3156:
	movl	$.LC83, %edi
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
	je	.L3172
	leaq	hrdbf_wa_tab+33192(%rsi), %rbp
	leaq	hrdbf_wa_tab(%rsi), %rbx
	addq	$hrdbf_wa_tab+37400, %rsi
	movq	%rbp, %rdi
	call	hrntx_file_flush
	testl	%eax, %eax
	jne	.L3173
	movq	%rbp, %rdi
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L3174
	movl	$0, 33284(%rbx)
	movq	$0, 33272(%rbx)
	movb	$0, 37400(%rbx)
	popq	%rbx
	popq	%rbp
	ret
.L3172:
	movl	$.LC83, %edi
	call	hrdbf_app_fail
.L3174:
	movl	$.LC91, %edi
	call	hrdbf_app_fail
.L3173:
	movl	$.LC105, %edi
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
	je	.L3177
	xorl	%eax, %eax
	testq	%rdi, %rdi
	setne	%al
	movl	%eax, 33280(%rdx)
	ret
.L3177:
	movl	$.LC83, %edi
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
	je	.L3180
	movl	33280(%rdx), %eax
	ret
.L3180:
	movl	$.LC83, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_found, .-hrdbf_app_found
	.section	.rodata.str1.8
	.align 8
.LC144:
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
	je	.L3188
	leaq	hrdbf_wa_tab(%rax), %rbx
	cmpq	$0, 33192(%rbx)
	je	.L3183
	movl	33284(%rbx), %r8d
	testl	%r8d, %r8d
	je	.L3183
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
	jne	.L3185
	movl	33216(%rbx), %eax
	testl	%eax, %eax
	sete	%al
.L3185:
	imulq	$41576, %rbp, %rbp
	movb	%al, hrdbf_wa_tab+38(%rbp)
	movslq	12(%rsp), %rax
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	ret
.L3183:
	movl	$.LC144, %edi
	call	hrdbf_app_fail
.L3188:
	movl	$.LC83, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_seek, .-hrdbf_app_seek
	.section	.rodata.str1.8
	.align 8
.LC145:
	.string	"hbc: DBF index seek expects a character key value\n"
	.align 8
.LC146:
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
	je	.L3251
	movq	%rdi, %rbx
	movq	%rsi, %rdi
	leaq	hrdbf_wa_tab(%rcx), %rsi
	cmpq	$0, 33192(%rsi)
	je	.L3191
	movl	33284(%rsi), %esi
	testl	%esi, %esi
	je	.L3191
	movzbl	%bl, %eax
	leal	-2(%rax), %esi
	andl	$-3, %esi
	je	.L3252
	testl	%eax, %eax
	je	.L3206
	cmpl	$9, %eax
	je	.L3206
	cmpl	$5, %eax
	je	.L3253
	cmpl	$12, %eax
	je	.L3254
	addq	$hrdbf_wa_tab+33192, %rcx
	cmpl	$17, %eax
	sete	%sil
	cmpl	$11, %eax
	sete	%r8b
	orl	%r8d, %esi
	testq	%rdi, %rdi
	sete	%r8b
	andb	%sil, %r8b
	jne	.L3255
	cmpl	$17, %eax
	je	.L3256
	testb	%sil, %sil
	jne	.L3257
.L3216:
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
.L3252:
	testq	%rdi, %rdi
	je	.L3258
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
.L3253:
	testq	%rbx, %rbx
	js	.L3259
.L3199:
	movq	%rdi, %xmm0
	comisd	.LC10(%rip), %xmm0
	movabsq	$9223372036854775807, %rdi
	jbe	.L3250
	.p2align 4,,10
	.p2align 3
.L3206:
	imulq	$41576, %rdx, %rdx
	movzwl	hrdbf_wa_tab+33220(%rdx), %esi
	movq	%rsp, %rdx
	call	hrdbf_app_pad_ll
	movq	%r13, %rcx
	movq	%r12, %rdx
	movq	%rsp, %rdi
	movq	%rax, %rsi
	call	hrdbf_app_seek
.L3189:
	addq	$296, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L3255:
	cmpl	$11, %eax
	jne	.L3216
	imulq	$41576, %rdx, %r9
	movzwl	hrdbf_wa_tab+33222(%r9), %eax
	cmpw	$2045, %ax
	ja	.L3216
	movzwl	%ax, %esi
	addq	$4, %rax
	salq	$4, %rax
	cmpb	$68, hrdbf_wa_tab+11(%r9,%rax)
	jne	.L3216
.L3211:
	imulq	$41576, %rdx, %rax
	addq	$4, %rsi
	salq	$4, %rsi
	movzbl	hrdbf_wa_tab+11(%rsi,%rax), %eax
	cmpb	$64, %al
	je	.L3223
	cmpb	$84, %al
	je	.L3223
	cmpb	$68, %al
	jne	.L3216
	testb	%r8b, %r8b
	je	.L3219
	movabsq	$2314885530818453536, %rax
	movq	%rsp, %rbp
	movq	%rax, (%rsp)
	.p2align 4,,10
	.p2align 3
.L3221:
	movq	%r13, %rcx
	movq	%r12, %rdx
	movl	$8, %esi
	movq	%rbp, %rdi
	call	hrdbf_app_seek
	jmp	.L3189
	.p2align 4,,10
	.p2align 3
.L3254:
	movzbl	%bh, %ebx
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rdi, %xmm0
	leal	-1(%rbx), %eax
	testl	%ebx, %ebx
	je	.L3204
	movsd	.LC0(%rip), %xmm1
	.p2align 4,,10
	.p2align 3
.L3205:
	divsd	%xmm1, %xmm0
	subl	$1, %eax
	jnb	.L3205
.L3204:
	comisd	.LC10(%rip), %xmm0
	movabsq	$9223372036854775807, %rdi
	ja	.L3206
.L3250:
	movsd	.LC11(%rip), %xmm1
	addq	$1, %rdi
	comisd	%xmm0, %xmm1
	ja	.L3206
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.L3260
	addsd	.LC12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.L3206
	.p2align 4,,10
	.p2align 3
.L3259:
	movq	(%rdi), %rdi
	jmp	.L3199
	.p2align 4,,10
	.p2align 3
.L3257:
	imulq	$41576, %rdx, %rax
	movzwl	hrdbf_wa_tab+33222(%rax), %eax
	movzwl	%ax, %esi
	cmpw	$2045, %ax
	ja	.L3216
	jmp	.L3211
	.p2align 4,,10
	.p2align 3
.L3256:
	movq	%rdi, %rax
	movl	%edi, %esi
	movq	%rsp, %rbp
	shrq	$32, %rax
	movl	%eax, %r8d
	orl	%edi, %eax
	je	.L3261
	movq	%rbp, %rdx
	movl	%r8d, %edi
	call	hrntx_ts_key.part.0
.L3215:
	movq	%r13, %rcx
	movq	%r12, %rdx
	movl	$17, %esi
	movq	%rbp, %rdi
	call	hrdbf_app_seek
	jmp	.L3189
	.p2align 4,,10
	.p2align 3
.L3260:
	subsd	.LC12(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.L3206
	.p2align 4,,10
	.p2align 3
.L3223:
	imulq	$41576, %rdx, %rdx
	movl	hrdbf_wa_tab+33224(%rdx), %eax
	testl	%eax, %eax
	jg	.L3262
	movq	%rsp, %rbp
	leaq	7(%rsp), %rdx
	movl	$3435973837, %esi
	.p2align 4,,10
	.p2align 3
.L3218:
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
	jne	.L3218
	jmp	.L3221
.L3261:
	movq	%rbp, %rax
	leaq	17(%rsp), %rdx
	.p2align 4,,10
	.p2align 3
.L3214:
	movb	$48, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L3214
	jmp	.L3215
.L3219:
	movq	%rsp, %rbp
	leaq	7(%rsp), %rdx
	movl	$3435973837, %esi
	.p2align 4,,10
	.p2align 3
.L3220:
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
	jne	.L3220
	jmp	.L3221
.L3191:
	movl	$.LC144, %edi
	call	hrdbf_app_fail
.L3251:
	movl	$.LC83, %edi
	call	hrdbf_app_fail
.L3258:
	movl	$.LC145, %edi
	call	hrdbf_app_fail
.L3262:
	movl	$.LC146, %edi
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
	je	.L3265
	movq	24(%rdx), %rax
	ret
.L3265:
	movl	$.LC83, %edi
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
	je	.L3268
	cmpb	$73, %dl
	jne	.L3270
.L3268:
	movl	$hrdbf_app_vt_n, %eax
.L3267:
	movl	$1, %edx
	ret
	.p2align 4,,10
	.p2align 3
.L3270:
	cmpb	$64, %dl
	jne	.L3271
.L3269:
	movl	$hrdbf_app_vt_t, %eax
	movl	$1, %edx
	ret
	.p2align 4,,10
	.p2align 3
.L3271:
	cmpb	$61, %dl
	je	.L3269
	leaq	hrdbf_wa_tab+11(%rdi,%rax), %rax
	jmp	.L3267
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
	je	.L3274
	movl	16(%rdx), %eax
	ret
.L3274:
	movl	$.LC83, %edi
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
	je	.L3275
	movl	hrdbf_wa_tab+16(%rax), %r8d
.L3275:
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
	je	.L3280
	movzwl	36(%rdx), %eax
	ret
.L3280:
	movl	$.LC83, %edi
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
	je	.L3287
	movl	$0, 33280(%rcx)
	testq	%rdi, %rdi
	jle	.L3283
	movl	16(%rcx), %ecx
	xorl	%edx, %edx
	cmpq	%rdi, %rcx
	jb	.L3283
.L3284:
	imulq	$41576, %rax, %rax
	addq	$hrdbf_wa_tab, %rax
	cmpq	$0, 33192(%rax)
	movq	%rdi, 24(%rax)
	movb	%dl, 39(%rax)
	movb	%dl, 38(%rax)
	je	.L3281
	movl	33284(%rax), %eax
	testl	%eax, %eax
	jne	.L3288
.L3281:
	ret
	.p2align 4,,10
	.p2align 3
.L3283:
	imulq	$41576, %rax, %rdx
	movl	hrdbf_wa_tab+16(%rdx), %edi
	movl	$1, %edx
	addq	$1, %rdi
	jmp	.L3284
	.p2align 4,,10
	.p2align 3
.L3288:
	jmp	hrdbf_app_cursor_replant
.L3287:
	movl	$.LC83, %edi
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
	je	.L3298
	testq	%rdi, %rdi
	jle	.L3291
	cmpq	$0, 33192(%rcx)
	je	.L3299
	cmpq	$1, %rdi
	jne	.L3291
	movl	$1, 33284(%rcx)
	movq	24(%rcx), %rdi
	jmp	hrdbf_app_cursor_replant
	.p2align 4,,10
	.p2align 3
.L3299:
	movl	41496(%rcx), %edx
	cmpl	$2, %edx
	je	.L3300
	cmpl	$3, %edx
	je	.L3301
	cmpl	$4, %edx
	je	.L3302
.L3291:
	imulq	$41576, %rax, %rax
	movl	$0, hrdbf_wa_tab+33284(%rax)
	ret
.L3298:
	movl	$.LC83, %edi
	call	hrdbf_app_fail
.L3302:
	movl	$.LC141, %edi
	call	hrdbf_app_fail
.L3301:
	movl	$.LC140, %edi
	call	hrdbf_app_fail
.L3300:
	movl	$.LC139, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_ordselect, .-hrdbf_app_ordselect
	.section	.rodata.str1.8
	.align 8
.LC147:
	.string	"hbc: DBCMD/2001 ORDKEY: Workarea not in use\n"
	.align 8
.LC148:
	.string	"hbc: IndexKey() requires an active NTX order, not CDX\n"
	.align 8
.LC149:
	.string	"hbc: IndexKey() encountered an invalid NTX expression\n"
	.text
	.p2align 4
	.globl	hrdbf_app_indexkey
	.type	hrdbf_app_indexkey, @function
hrdbf_app_indexkey:
	endbr64
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L3314
	leaq	hrdbf_wa_tab(%rax), %rdx
	movl	33284(%rdx), %ecx
	testl	%ecx, %ecx
	je	.L3311
	movq	33192(%rdx), %rax
	testq	%rax, %rax
	je	.L3311
	movl	33268(%rdx), %edx
	testl	%edx, %edx
	jne	.L3315
	leaq	22(%rax), %r8
	xorl	%edx, %edx
	jmp	.L3307
	.p2align 4,,10
	.p2align 3
.L3309:
	addq	$1, %rdx
	cmpq	$256, %rdx
	je	.L3308
.L3307:
	cmpb	$0, 22(%rax,%rdx)
	jne	.L3309
	movq	%r8, %rax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L3311:
	movl	$.LC110, %r8d
	xorl	%edx, %edx
	addq	$8, %rsp
	movq	%r8, %rax
	ret
.L3314:
	movl	$.LC147, %edi
	call	hrdbf_app_fail
.L3308:
	movl	$.LC149, %edi
	call	hrdbf_app_fail
.L3315:
	movl	$.LC148, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_indexkey, .-hrdbf_app_indexkey
	.p2align 4
	.globl	hrdbf_app_bof
	.type	hrdbf_app_bof, @function
hrdbf_app_bof:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L3318
	movzbl	38(%rdx), %eax
	ret
.L3318:
	movl	$.LC83, %edi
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
	je	.L3321
	movzbl	39(%rdx), %eax
	ret
.L3321:
	movl	$.LC83, %edi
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
	je	.L3326
	movq	24(%rcx), %rdx
	movl	16(%rcx), %esi
	xorl	%r8d, %r8d
	cmpq	%rsi, %rdx
	ja	.L3322
	movzwl	34(%rcx), %esi
	subq	$1, %rdx
	movzwl	32(%rcx), %ecx
	xorl	%r8d, %r8d
	imulq	%rsi, %rdx
	addq	hrdbf_wa_tab(%rax), %rdx
	cmpb	$42, (%rdx,%rcx)
	sete	%r8b
.L3322:
	movq	%r8, %rax
	ret
.L3326:
	movl	$.LC83, %edi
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
	je	.L3329
	movzwl	hrdbf_wa_tab+36(%rsi), %ebx
	movq	%rdi, %r10
	testl	%ebx, %ebx
	je	.L3331
	movq	%rdx, %rbp
	addq	$hrdbf_wa_tab+64, %rsi
	xorl	%r11d, %r11d
	.p2align 4,,10
	.p2align 3
.L3341:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L3332:
	cmpb	$0, (%rsi,%rax)
	je	.L3333
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L3332
.L3333:
	cmpq	%rax, %r9
	je	.L3351
.L3335:
	addl	$1, %r11d
	addq	$16, %rsi
	cmpl	%r11d, %ebx
	jne	.L3341
.L3331:
	movq	%r9, %rsi
	movq	%r10, %rdi
	call	hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.L3351:
	testq	%r9, %r9
	je	.L3336
	xorl	%ecx, %ecx
	jmp	.L3340
	.p2align 4,,10
	.p2align 3
.L3352:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.L3336
.L3340:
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
	je	.L3352
	cmpq	%rcx, %r9
	jne	.L3335
.L3336:
	addq	$8, %rsp
	movq	%rbp, %rsi
	leal	1(%r11), %edi
	popq	%rbx
	popq	%rbp
	jmp	hrdbf_app_get_ord
.L3329:
	movl	$.LC83, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_get_name, .-hrdbf_app_get_name
	.section	.rodata.str1.8
	.align 8
.LC150:
	.string	"hbc: DBF field write requires a readonly=.F. open\n"
	.align 8
.LC151:
	.string	"hbc: DBF field ordinal outside the open area\n"
	.align 8
.LC152:
	.string	"hbc: DBF memo write requires a writable memo table open\n"
	.align 8
.LC153:
	.string	"hbc: DBF memo write commit failed\n"
	.align 8
.LC154:
	.string	"hbc: DBF field write type mismatch\n"
	.align 8
.LC155:
	.string	"hbc: DBF field write encoding rejected\n"
	.align 8
.LC156:
	.string	"hbc: DBF field write commit failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_fieldput
	.type	hrdbf_app_fieldput, @function
hrdbf_app_fieldput:
	endbr64
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$41576, %rbx, %r12
	cmpb	$0, hrdbf_wa_tab+40(%r12)
	je	.L3466
	leaq	hrdbf_wa_tab(%r12), %r13
	movl	32992(%r13), %eax
	testl	%eax, %eax
	je	.L3467
	movq	%rdi, %rbp
	movq	%rsi, 8(%rsp)
	movq	%rdx, %r14
	call	hrdbf_app_guard_record_layout
	testq	%rbp, %rbp
	jle	.L3356
	movzwl	36(%r13), %eax
	movq	8(%rsp), %rcx
	cmpq	%rbp, %rax
	jl	.L3356
	leaq	3(%rbp), %rax
	movzwl	34(%r13), %esi
	leaq	-1(%rbp), %rdx
	salq	$4, %rax
	leaq	hrdbf_wa_tab(%r12,%rax), %r15
	movq	24(%r13), %rax
	subq	$1, %rax
	imulq	%rsi, %rax
	movzwl	32(%r13), %esi
	addq	%rsi, %rax
	addq	32960(%r13), %rax
	movzbl	%cl, %esi
	movq	%rax, %r12
	movzbl	11(%r15), %eax
	cmpb	$73, %al
	je	.L3358
	ja	.L3359
	cmpb	$67, %al
	je	.L3360
	jbe	.L3468
	cmpb	$68, %al
	jne	.L3469
	cmpl	$11, %esi
	je	.L3470
.L3388:
	cmpl	$1, %esi
	jne	.L3364
	movq	%r15, %rsi
	movq	%r12, %rdi
	call	hrdbf_write_blank
.L3377:
	cmpl	$3, %eax
	je	.L3364
	testl	%eax, %eax
	jne	.L3471
.L3390:
	imulq	$41576, %rbx, %rbx
	movq	%r13, %rdi
	addq	$hrdbf_wa_tab, %rbx
	movq	24(%rbx), %rsi
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.L3472
	cmpq	$0, 33192(%rbx)
	je	.L3353
	movzwl	33222(%rbx), %eax
	addq	$1, %rax
	cmpq	%rbp, %rax
	je	.L3473
.L3353:
	addq	$40, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L3359:
	cmpb	$77, %al
	je	.L3367
	jbe	.L3474
	cmpb	$78, %al
	je	.L3366
	cmpb	$84, %al
	jne	.L3364
.L3362:
	cmpl	$17, %esi
	je	.L3475
	cmpl	$11, %esi
	jne	.L3364
	movl	%r14d, %edi
	xorl	%edx, %edx
	testl	%r14d, %r14d
	je	.L3386
	movl	%r14d, %r14d
	movl	$3518437209, %ecx
	imulq	%r14, %rcx
	imulq	$1374389535, %r14, %r14
	shrq	$45, %rcx
	shrq	$37, %r14
	movl	%r14d, %edx
	imulq	$1374389535, %rdx, %rdx
	shrq	$37, %rdx
	imull	$100, %edx, %eax
	movl	%r14d, %edx
	subl	%eax, %edx
	movl	%edx, %eax
	leaq	(%rax,%rax,8), %rax
	movq	%rax, %rsi
	salq	$4, %rsi
	addq	%rax, %rsi
	cmpl	$2, %edx
	jbe	.L3476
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
.L3417:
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
	movq	%rsi, %rdx
	shrq	$2, %rcx
	subq	%rcx, %rdx
	salq	$32, %rdx
.L3386:
	movq	%r15, %rsi
	movq	%r12, %rdi
	call	hrdbf_write_ts
	jmp	.L3377
	.p2align 4,,10
	.p2align 3
.L3474:
	cmpb	$76, %al
	jne	.L3364
	cmpl	$3, %esi
	jne	.L3388
	imulq	$41576, %rbx, %rax
	addq	$4, %rdx
	salq	$4, %rdx
	cmpq	$1, %r14
	movzwl	hrdbf_wa_tab+14(%rdx,%rax), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%r12,%rdx)
	jmp	.L3390
	.p2align 4,,10
	.p2align 3
.L3469:
	cmpb	$70, %al
	jne	.L3364
.L3366:
	cmpl	$12, %esi
	je	.L3477
	testl	%esi, %esi
	je	.L3421
	cmpl	$9, %esi
	je	.L3421
	cmpl	$5, %esi
	jne	.L3388
	testq	%rcx, %rcx
	jns	.L3382
	movq	(%r14), %r14
.L3382:
	movq	%r14, %xmm0
	movq	%r15, %rsi
	movq	%r12, %rdi
	call	hrdbf_write_number_double
	jmp	.L3377
	.p2align 4,,10
	.p2align 3
.L3468:
	cmpb	$64, %al
	je	.L3362
	cmpb	$66, %al
	jne	.L3364
	cmpl	$12, %esi
	je	.L3478
	testl	%esi, %esi
	je	.L3422
	cmpl	$9, %esi
	je	.L3422
	cmpl	$5, %esi
	jne	.L3364
	testq	%rcx, %rcx
	js	.L3479
.L3398:
	imulq	$41576, %rbx, %rax
	addq	$4, %rdx
	salq	$4, %rdx
	leaq	hrdbf_wa_tab(%rdx,%rax), %rax
	cmpb	$8, 12(%rax)
	movzwl	14(%rax), %edx
	jne	.L3364
	xorl	%eax, %eax
	leaq	(%r12,%rdx), %rsi
	.p2align 4,,10
	.p2align 3
.L3399:
	leal	0(,%rax,8), %ecx
	movq	%r14, %rdx
	shrq	%cl, %rdx
	movb	%dl, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L3399
	jmp	.L3390
	.p2align 4,,10
	.p2align 3
.L3473:
	addq	$40, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp	hrdbf_app_rebuild_index
	.p2align 4,,10
	.p2align 3
.L3367:
	leal	-2(%rsi), %eax
	andl	$-3, %eax
	jne	.L3409
	movq	-8(%r14), %rdx
	testq	%rdx, %rdx
	je	.L3461
	cmpb	$0, 33024(%r13)
	je	.L3412
	leaq	28(%rsp), %rcx
	movq	%r14, %rsi
	movq	%r13, %rdi
	call	hrdbf_file_write_memo.part.0
	cmpl	$6, %eax
	je	.L3412
	testl	%eax, %eax
	jne	.L3480
	movl	28(%rsp), %edx
	movq	%r15, %rsi
	movq	%r12, %rdi
	call	hrdbf_write_memo_ptr
	jmp	.L3377
	.p2align 4,,10
	.p2align 3
.L3409:
	cmpl	$1, %esi
	jne	.L3364
	xorl	%edx, %edx
.L3461:
	movq	%r15, %rsi
	movq	%r12, %rdi
	call	hrdbf_write_memo_ptr
	jmp	.L3377
	.p2align 4,,10
	.p2align 3
.L3358:
	cmpb	$8, 12(%r15)
	je	.L3481
	cmpl	$12, %esi
	je	.L3482
	testl	%esi, %esi
	je	.L3424
	cmpl	$9, %esi
	je	.L3424
	cmpl	$5, %esi
	jne	.L3364
	testq	%rcx, %rcx
	jns	.L3408
	movq	(%r14), %r14
.L3408:
	movq	%r14, %xmm0
	movq	%r15, %rsi
	movq	%r12, %rdi
	call	hrdbf_write_int32_double
	jmp	.L3377
	.p2align 4,,10
	.p2align 3
.L3360:
	leal	-2(%rsi), %eax
	andl	$-3, %eax
	jne	.L3388
	movzbl	12(%r15), %ecx
	movq	-8(%r14), %rax
	movzwl	14(%r15), %r8d
	addq	%r12, %r8
	cmpq	%rax, %rcx
	cmovbe	%rcx, %rax
	testq	%rax, %rax
	je	.L3371
	movq	%r8, %rsi
	leaq	(%r14,%rax), %rdi
	subq	%r14, %rsi
	.p2align 4,,10
	.p2align 3
.L3372:
	movzbl	(%r14), %ecx
	movb	%cl, (%rsi,%r14)
	addq	$1, %r14
	cmpq	%r14, %rdi
	jne	.L3372
	imulq	$41576, %rbx, %rsi
	leaq	4(%rdx), %rcx
	salq	$4, %rcx
	movzbl	hrdbf_wa_tab+12(%rcx,%rsi), %ecx
.L3371:
	cmpq	%rax, %rcx
	jbe	.L3390
	leaq	4(%rdx), %rcx
	imulq	$41576, %rbx, %rdx
	salq	$4, %rcx
	leaq	hrdbf_wa_tab(%rcx,%rdx), %rcx
	.p2align 4,,10
	.p2align 3
.L3374:
	movb	$32, (%r8,%rax)
	movzbl	12(%rcx), %edx
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.L3374
	jmp	.L3390
	.p2align 4,,10
	.p2align 3
.L3478:
	pxor	%xmm0, %xmm0
	movzbl	%ch, %ecx
	cvtsi2sdq	%r14, %xmm0
	leal	-1(%rcx), %eax
	testl	%ecx, %ecx
	je	.L3392
	movsd	.LC0(%rip), %xmm1
	.p2align 4,,10
	.p2align 3
.L3393:
	divsd	%xmm1, %xmm0
	subl	$1, %eax
	jnb	.L3393
.L3392:
	imulq	$41576, %rbx, %rax
	addq	$4, %rdx
	salq	$4, %rdx
	leaq	hrdbf_wa_tab(%rdx,%rax), %rax
	cmpb	$8, 12(%rax)
	movzwl	14(%rax), %edx
	jne	.L3364
	movzwl	%dx, %ecx
	movq	%xmm0, %rax
	xorl	%edx, %edx
	leaq	(%r12,%rcx), %rsi
	.p2align 4,,10
	.p2align 3
.L3394:
	leal	0(,%rdx,8), %ecx
	movq	%rax, %rdi
	shrq	%cl, %rdi
	movb	%dil, (%rsi,%rdx)
	addq	$1, %rdx
	cmpq	$8, %rdx
	jne	.L3394
	jmp	.L3390
	.p2align 4,,10
	.p2align 3
.L3476:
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
	jmp	.L3417
	.p2align 4,,10
	.p2align 3
.L3477:
	movzbl	%ch, %ecx
	movq	%r14, %rdx
	movq	%r15, %rsi
	movq	%r12, %rdi
	call	hrdbf_write_number_scaled
	jmp	.L3377
	.p2align 4,,10
	.p2align 3
.L3470:
	movl	%r14d, %edx
	movq	%r15, %rsi
	movq	%r12, %rdi
	call	hrdbf_write_date
	jmp	.L3377
	.p2align 4,,10
	.p2align 3
.L3475:
	movq	%r14, %rdx
	movq	%r15, %rsi
	movq	%r12, %rdi
	call	hrdbf_write_ts
	jmp	.L3377
	.p2align 4,,10
	.p2align 3
.L3479:
	movq	(%r14), %r14
	jmp	.L3398
	.p2align 4,,10
	.p2align 3
.L3424:
	xorl	%ecx, %ecx
	movq	%r14, %rdx
	movq	%r15, %rsi
	movq	%r12, %rdi
	call	hrdbf_write_int32_scaled
	jmp	.L3377
	.p2align 4,,10
	.p2align 3
.L3481:
	cmpl	$12, %esi
	je	.L3483
	testl	%esi, %esi
	je	.L3423
	cmpl	$9, %esi
	je	.L3423
	cmpl	$5, %esi
	jne	.L3364
	testq	%rcx, %rcx
	jns	.L3404
	movq	(%r14), %r14
.L3404:
	movq	%r14, %xmm0
	movq	%r15, %rsi
	movq	%r12, %rdi
	call	hrdbf_write_int64_double
	jmp	.L3377
	.p2align 4,,10
	.p2align 3
.L3421:
	xorl	%ecx, %ecx
	movq	%r14, %rdx
	movq	%r15, %rsi
	movq	%r12, %rdi
	call	hrdbf_write_number_scaled
	jmp	.L3377
	.p2align 4,,10
	.p2align 3
.L3422:
	imulq	$41576, %rbx, %rax
	addq	$4, %rdx
	salq	$4, %rdx
	leaq	hrdbf_wa_tab(%rdx,%rax), %rax
	cmpb	$8, 12(%rax)
	movzwl	14(%rax), %edx
	jne	.L3364
	pxor	%xmm2, %xmm2
	xorl	%eax, %eax
	leaq	(%r12,%rdx), %rsi
	cvtsi2sdq	%r14, %xmm2
	movq	%xmm2, %rdi
	.p2align 4,,10
	.p2align 3
.L3397:
	leal	0(,%rax,8), %ecx
	movq	%rdi, %rdx
	shrq	%cl, %rdx
	movb	%dl, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.L3397
	jmp	.L3390
	.p2align 4,,10
	.p2align 3
.L3482:
	movzbl	%ch, %ecx
	movq	%r14, %rdx
	movq	%r15, %rsi
	movq	%r12, %rdi
	call	hrdbf_write_int32_scaled
	jmp	.L3377
	.p2align 4,,10
	.p2align 3
.L3423:
	xorl	%ecx, %ecx
	movq	%r14, %rdx
	movq	%r15, %rsi
	movq	%r12, %rdi
	call	hrdbf_write_int64_scaled
	jmp	.L3377
.L3483:
	movzbl	%ch, %ecx
	movq	%r14, %rdx
	movq	%r15, %rsi
	movq	%r12, %rdi
	call	hrdbf_write_int64_scaled
	jmp	.L3377
.L3412:
	movl	$.LC152, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L3364:
	movl	$.LC154, %edi
	call	hrdbf_app_fail
.L3356:
	movl	$.LC151, %edi
	call	hrdbf_app_fail
.L3472:
	movl	$.LC156, %edi
	call	hrdbf_app_fail
.L3467:
	movl	$.LC150, %edi
	call	hrdbf_app_fail
.L3466:
	movl	$.LC83, %edi
	call	hrdbf_app_fail
.L3471:
	movl	$.LC155, %edi
	call	hrdbf_app_fail
.L3480:
	movl	$.LC153, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_fieldput, .-hrdbf_app_fieldput
	.section	.rodata.str1.8
	.align 8
.LC157:
	.string	"hbc: DBF delete/recall requires a readonly=.F. open\n"
	.align 8
.LC158:
	.string	"hbc: DBF delete commit failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_delete
	.type	hrdbf_app_delete, @function
hrdbf_app_delete:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	pushq	%rbp
	pushq	%rbx
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L3492
	leaq	hrdbf_wa_tab(%rax), %rbp
	movl	32992(%rbp), %eax
	testl	%eax, %eax
	je	.L3493
	movq	24(%rbp), %rbx
	movl	16(%rbp), %eax
	cmpq	%rax, %rbx
	jbe	.L3494
.L3484:
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L3494:
	call	hrdbf_app_guard_record_layout
	movzwl	34(%rbp), %eax
	subq	$1, %rbx
	movq	%rbp, %rdi
	imulq	%rax, %rbx
	movzwl	32(%rbp), %eax
	addq	32960(%rbp), %rbx
	movb	$42, (%rbx,%rax)
	movq	24(%rbp), %rsi
	call	hrdbf_file_write_record
	testl	%eax, %eax
	je	.L3484
	movl	$.LC158, %edi
	call	hrdbf_app_fail
.L3493:
	movl	$.LC157, %edi
	call	hrdbf_app_fail
.L3492:
	movl	$.LC83, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_delete, .-hrdbf_app_delete
	.section	.rodata.str1.8
	.align 8
.LC159:
	.string	"hbc: DBF recall commit failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_recall
	.type	hrdbf_app_recall, @function
hrdbf_app_recall:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	pushq	%rbp
	pushq	%rbx
	imulq	$41576, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L3503
	leaq	hrdbf_wa_tab(%rax), %rbp
	movl	32992(%rbp), %eax
	testl	%eax, %eax
	je	.L3504
	movq	24(%rbp), %rbx
	movl	16(%rbp), %eax
	cmpq	%rax, %rbx
	jbe	.L3505
.L3495:
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L3505:
	call	hrdbf_app_guard_record_layout
	movzwl	34(%rbp), %eax
	subq	$1, %rbx
	movq	%rbp, %rdi
	imulq	%rax, %rbx
	movzwl	32(%rbp), %eax
	addq	32960(%rbp), %rbx
	movb	$32, (%rbx,%rax)
	movq	24(%rbp), %rsi
	call	hrdbf_file_write_record
	testl	%eax, %eax
	je	.L3495
	movl	$.LC159, %edi
	call	hrdbf_app_fail
.L3504:
	movl	$.LC157, %edi
	call	hrdbf_app_fail
.L3503:
	movl	$.LC83, %edi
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
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movq	%rsi, %rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$41576, %rsi, %rbx
	cmpb	$0, hrdbf_wa_tab+40(%rbx)
	je	.L3533
	leaq	hrdbf_wa_tab(%rbx), %r15
	movl	32992(%r15), %eax
	testl	%eax, %eax
	je	.L3534
	movq	%rdi, %r12
	movq	%rdx, %r13
	movq	%rcx, %r14
	call	hrdbf_app_guard_record_layout
	movzwl	36(%r15), %r9d
	testl	%r9d, %r9d
	je	.L3510
	leaq	hrdbf_wa_tab+64(%rbx), %rsi
	xorl	%r10d, %r10d
	.p2align 4,,10
	.p2align 3
.L3520:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L3511:
	cmpb	$0, (%rsi,%rax)
	je	.L3512
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L3511
.L3512:
	cmpq	%rax, %rbp
	je	.L3535
.L3514:
	addl	$1, %r10d
	addq	$16, %rsi
	cmpl	%r10d, %r9d
	jne	.L3520
.L3510:
	movq	%rbp, %rsi
	movq	%r12, %rdi
	call	hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.L3535:
	testq	%rbp, %rbp
	je	.L3515
	xorl	%ecx, %ecx
	jmp	.L3519
	.p2align 4,,10
	.p2align 3
.L3536:
	addq	$1, %rcx
	cmpq	%rcx, %rbp
	je	.L3515
.L3519:
	movzbl	(%r12,%rcx), %eax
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
	je	.L3536
	cmpq	%rcx, %rbp
	jne	.L3514
.L3515:
	addq	$8, %rsp
	movq	%r14, %rdx
	leal	1(%r10), %edi
	movq	%r13, %rsi
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp	hrdbf_app_fieldput
.L3534:
	movl	$.LC150, %edi
	call	hrdbf_app_fail
.L3533:
	movl	$.LC83, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_set_name, .-hrdbf_app_set_name
	.section	.rodata.str1.1
.LC160:
	.string	"hbc: DBF append failed\n"
	.section	.rodata.str1.8
	.align 8
.LC161:
	.string	"hbc: DBF append blank fill failed\n"
	.align 8
.LC162:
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
	imulq	$41576, %r12, %rbx
	cmpb	$0, hrdbf_wa_tab+40(%rbx)
	je	.L3558
	leaq	hrdbf_wa_tab(%rbx), %rbp
	movl	32992(%rbp), %eax
	testl	%eax, %eax
	je	.L3559
	call	hrdbf_app_guard_record_layout
	cmpb	$0, 33008(%rbp)
	je	.L3541
	leaq	12(%rsp), %rsi
	movq	%rbp, %rdi
	call	hrdbf_file_append.part.0
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.L3541
	movl	12(%rsp), %r13d
	movzwl	34(%rbp), %eax
	leaq	hrdbf_wa_tab+64(%rbx), %r9
	leal	-1(%r13), %edi
	imulq	%rax, %rdi
	movzwl	32(%rbp), %eax
	addq	%rax, %rdi
	addq	32960(%rbp), %rdi
	cmpw	$0, 36(%rbp)
	je	.L3547
	.p2align 4,,10
	.p2align 3
.L3546:
	movq	%r9, %rsi
	call	hrdbf_write_blank
	testl	%eax, %eax
	je	.L3545
	cmpl	$3, %eax
	jne	.L3560
.L3545:
	movzwl	hrdbf_wa_tab+36(%rbx), %eax
	addl	$1, %r8d
	addq	$16, %r9
	cmpl	%r8d, %eax
	ja	.L3546
.L3547:
	movq	%r13, %rsi
	movq	%rbp, %rdi
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.L3561
	imulq	$41576, %r12, %r12
	movl	$0, hrdbf_wa_tab+33280(%r12)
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
.L3541:
	movl	$.LC160, %edi
	call	hrdbf_app_fail
.L3560:
	movl	$.LC161, %edi
	call	hrdbf_app_fail
.L3561:
	movl	$.LC162, %edi
	call	hrdbf_app_fail
.L3559:
	movl	$.LC150, %edi
	call	hrdbf_app_fail
.L3558:
	movl	$.LC83, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_append, .-hrdbf_app_append
	.section	.rodata.str1.8
	.align 8
.LC163:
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
	jne	.L3565
	movq	8(%rsp), %rax
	addq	$24, %rsp
	ret
.L3565:
	movl	$.LC163, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_render, .-hrdbf_app_render
	.section	.rodata.str1.8
	.align 8
.LC164:
	.string	"hbc: DBF decimal numeric cannot enter I64 operation\n"
	.align 8
.LC165:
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
	jne	.L3567
	movzbl	%r9b, %eax
	cmpb	$12, %r9b
	je	.L3583
	testl	%eax, %eax
	je	.L3575
	cmpl	$9, %eax
	jne	.L3571
.L3575:
	movq	%r10, %rax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L3583:
	testl	$65280, %r9d
	je	.L3575
.L3570:
	movl	$.LC164, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L3567:
	cmpl	$2, %eax
	je	.L3570
.L3571:
	movl	$.LC165, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_integer, .-hrdbf_app_integer
	.section	.rodata.str1.8
	.align 8
.LC166:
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
	jne	.L3587
	movslq	12(%rsp), %rax
	addq	$24, %rsp
	ret
.L3587:
	movl	$.LC166, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_equal, .-hrdbf_app_equal
	.section	.rodata.str1.8
	.align 8
.LC167:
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
	jne	.L3589
	cmpb	$11, %dl
	je	.L3596
.L3589:
	leaq	24(%rsp), %r8
	movq	%r9, %rsi
	call	hrv_compare
	testl	%eax, %eax
	jne	.L3597
	movq	24(%rsp), %rax
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L3596:
	movq	%rcx, 8(%rsp)
	movq	%rdx, (%rsp)
	call	hrv_validate
	movq	(%rsp), %rdx
	movq	8(%rsp), %rcx
	testl	%eax, %eax
	jne	.L3591
	movq	%rdx, %rdi
	movq	%rcx, %rsi
	movq	%rcx, (%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L3591
	movq	(%rsp), %rcx
	xorl	%eax, %eax
	movq	$-1, %rdx
	cmpq	%rcx, %r9
	seta	%al
	cmovb	%rdx, %rax
	addq	$40, %rsp
	ret
.L3597:
	movl	$.LC166, %edi
	call	hrdbf_app_fail
.L3591:
	movl	$.LC167, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_compare, .-hrdbf_app_compare
	.section	.rodata.str1.8
	.align 8
.LC168:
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
	jne	.L3599
	movq	-8(%rsi), %rdx
	testq	%rdx, %rdx
	je	.L3607
	movabsq	$-4294977025, %rcx
	addq	%rsi, %rdx
	jmp	.L3601
	.p2align 4,,10
	.p2align 3
.L3618:
	btq	%rax, %rcx
	jc	.L3611
	addq	$1, %rsi
	cmpq	%rsi, %rdx
	je	.L3607
.L3601:
	movzbl	(%rsi), %eax
	cmpb	$32, %al
	jbe	.L3618
.L3611:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L3599:
	cmpl	$8, %eax
	je	.L3619
	cmpl	$5, %eax
	je	.L3620
	cmpl	$7, %eax
	je	.L3611
	subq	$24, %rsp
	leaq	12(%rsp), %rdx
	call	hrv_empty
	testl	%eax, %eax
	jne	.L3621
	movslq	12(%rsp), %rax
	addq	$24, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L3607:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L3619:
	movl	$1, %eax
	testq	%rsi, %rsi
	je	.L3615
	xorl	%eax, %eax
	cmpq	$0, -8(%rsi)
	sete	%al
	ret
.L3615:
	ret
	.p2align 4,,10
	.p2align 3
.L3620:
	testq	%rdi, %rdi
	js	.L3622
.L3605:
	movq	%rsi, %xmm0
	xorl	%eax, %eax
	movl	$0, %edx
	ucomisd	.LC9(%rip), %xmm0
	setnp	%al
	cmovne	%rdx, %rax
	ret
.L3622:
	movq	(%rsi), %rsi
	jmp	.L3605
.L3621:
	movl	$.LC168, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_empty, .-hrdbf_app_empty
	.section	.rodata.str1.8
	.align 8
.LC169:
	.string	"hbc: DBF arithmetic division by zero\n"
	.align 8
.LC170:
	.string	"hbc: DBF arithmetic on a NIL or non-numeric operand\n"
	.section	.rodata.str1.1
.LC171:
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
	je	.L3628
	cmpl	$1, %eax
	je	.L3629
	testl	%eax, %eax
	jne	.L3630
	movq	(%rsp), %rax
	movq	8(%rsp), %rdx
	addq	$24, %rsp
	ret
.L3628:
	movl	$.LC169, %edi
	call	hrdbf_app_fail
.L3630:
	movl	$.LC171, %edi
	call	hrdbf_app_fail
.L3629:
	movl	$.LC170, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_arith, .-hrdbf_app_arith
	.section	.rodata.str1.8
	.align 8
.LC172:
	.string	"hbc: DBF-active dynamic scalar consumer is outside the admitted subset\n"
	.text
	.p2align 4
	.globl	hrdbf_app_unsupported
	.type	hrdbf_app_unsupported, @function
hrdbf_app_unsupported:
	endbr64
	movl	$.LC172, %edi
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
	je	.L3646
	pushq	%rbp
	movzwl	hrdbf_wa_tab+36(%rdi), %ebp
	pushq	%rbx
	testl	%ebp, %ebp
	je	.L3647
	movq	%rsi, %rbx
	addq	$hrdbf_wa_tab+64, %rdi
	xorl	%r10d, %r10d
	.p2align 4,,10
	.p2align 3
.L3645:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L3634:
	cmpb	$0, (%rdi,%rax)
	je	.L3654
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L3634
	cmpq	$11, %rbx
	je	.L3638
.L3637:
	addl	$1, %r10d
	addq	$16, %rdi
	cmpl	%r10d, %ebp
	jne	.L3645
.L3647:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L3654:
	cmpq	%rax, %rbx
	jne	.L3637
	testq	%rbx, %rbx
	je	.L3644
.L3638:
	xorl	%esi, %esi
	jmp	.L3639
	.p2align 4,,10
	.p2align 3
.L3643:
	addq	$1, %rsi
	cmpq	%rsi, %rax
	jbe	.L3640
.L3639:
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
	je	.L3643
.L3640:
	cmpq	%rsi, %rax
	jne	.L3637
.L3644:
	leal	1(%r10), %eax
	popq	%rbx
	popq	%rbp
	ret
.L3646:
	movq	$-1, %rax
	ret
	.size	hrdbf_app_fieldpos, .-hrdbf_app_fieldpos
	.section	.rodata.str1.8
	.align 8
.LC173:
	.string	"unsupported table version or header flags"
	.section	.rodata.str1.1
.LC174:
	.string	"unsupported field type"
	.section	.rodata.str1.8
	.align 8
.LC175:
	.string	"size or field-count limit exceeded"
	.section	.rodata.str1.1
.LC176:
	.string	"record content invalid"
.LC177:
	.string	"I/O error"
.LC178:
	.string	"out of memory"
	.section	.rodata
	.align 32
	.type	CSWTCH.860, @object
	.size	CSWTCH.860, 56
CSWTCH.860:
	.quad	.LC173
	.quad	.LC174
	.quad	.LC175
	.quad	.LC176
	.quad	.LC88
	.quad	.LC177
	.quad	.LC178
	.align 32
	.type	CSWTCH.818, @object
	.size	CSWTCH.818, 84
CSWTCH.818:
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
	.type	CSWTCH.815, @object
	.size	CSWTCH.815, 40
CSWTCH.815:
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
.LC179:
	.string	"ok"
	.section	.rodata.str1.8
	.align 8
.LC180:
	.string	"DBF value type outside admitted operation"
	.align 8
.LC181:
	.string	"DBF decimal numeric cannot enter I64 operation"
	.align 8
.LC182:
	.string	"DBF value output buffer too short"
	.align 8
.LC183:
	.string	"DBF value tag or metadata invalid"
	.align 8
.LC184:
	.string	"DBF arithmetic division by zero"
	.section	.rodata
	.align 32
	.type	CSWTCH.806, @object
	.size	CSWTCH.806, 48
CSWTCH.806:
	.quad	.LC179
	.quad	.LC180
	.quad	.LC181
	.quad	.LC182
	.quad	.LC183
	.quad	.LC184
	.align 16
	.type	CSWTCH.779, @object
	.size	CSWTCH.779, 18
CSWTCH.779:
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
	.align 32
	.type	hrdbf_app_empty_memo, @object
	.size	hrdbf_app_empty_memo, 512
hrdbf_app_empty_memo:
	.string	"\001"
	.string	""
	.string	""
	.string	""
	.string	"\002"
	.string	""
	.string	"Harbour"
	.zero	496
	.local	hrdbf_app_struct_path
	.comm	hrdbf_app_struct_path,32768,32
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
