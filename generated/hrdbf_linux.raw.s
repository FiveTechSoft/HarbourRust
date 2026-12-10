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
	.type	nxvisit, @function
nxvisit:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$56, %rsp
	movq	(%rdi), %rax
	movq	(%rax), %r12
	cmpl	$63, %edx
	ja	.L88
	movl	%esi, %ebx
	testl	%esi, %esi
	je	.L88
	testl	$1023, %esi
	jne	.L88
	movq	8(%rax), %rax
	movq	%rdi, %rbp
	movl	%esi, %edi
	subq	$1024, %rax
	cmpq	%rax, %rdi
	ja	.L88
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
	jne	.L88
	orl	%edx, %ecx
	leaq	(%r12,%rdi), %r14
	movb	%cl, (%rax)
	movzwl	(%r14), %r13d
	movzwl	32(%rbp), %eax
	cmpw	%r13w, %ax
	jb	.L88
	testw	%r13w, %r13w
	jne	.L112
	testl	%esi, %esi
	je	.L112
	.p2align 4,,10
	.p2align 3
.L88:
	movl	$1, %eax
.L84:
	addq	$56, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L112:
	leal	4(%rax,%rax), %eax
	xorl	%r11d, %r11d
	leaq	4(%r14), %r15
	movl	%eax, 8(%rsp)
.L93:
	movzwl	%r11w, %eax
	movzwl	2(%r14,%rax,2), %r8d
	movq	%r8, %rax
	cmpl	8(%rsp), %r8d
	jl	.L88
	movzwl	34(%rbp), %edx
	addq	%rdx, %rax
	movq	%rdx, %rdi
	cmpq	$1024, %rax
	ja	.L88
	testw	%r11w, %r11w
	je	.L90
	leal	-1(%r11), %edx
	leaq	2(%r14), %rax
	movzwl	%dx, %edx
	leal	(%r8,%rdi), %r10d
	leaq	(%r15,%rdx,2), %r9
	.p2align 4,,10
	.p2align 3
.L92:
	movzwl	(%rax), %edx
	leal	(%rdx,%rdi), %ecx
	cmpl	%ecx, %r8d
	jge	.L91
	cmpl	%r10d, %edx
	jl	.L88
.L91:
	addq	$2, %rax
	cmpq	%r9, %rax
	jne	.L92
.L90:
	addl	$1, %r11d
	cmpw	%r13w, %r11w
	jbe	.L93
	movzwl	2(%r14), %eax
	movl	(%r14,%rax), %r15d
	testl	%r15d, %r15d
	jne	.L94
	movl	40(%rbp), %eax
	testl	%eax, %eax
	js	.L128
	cmpl	%esi, %eax
	jne	.L88
.L94:
	testl	%r15d, %r15d
	movzwl	%r13w, %eax
	movq	%r14, %r13
	setne	23(%rsp)
	addq	%rax, %rax
	leaq	2(%r14,%rax), %rcx
	addq	%r14, %rax
	movq	%rax, 8(%rsp)
	leal	1(%rsi), %eax
	movq	%rcx, 24(%rsp)
	movl	%eax, 40(%rsp)
.L108:
	movzwl	2(%r13), %ecx
	movl	(%r14,%rcx), %esi
	movq	%rcx, %r8
	testl	%esi, %esi
	setne	%al
	cmpb	23(%rsp), %al
	jne	.L88
	testl	%r15d, %r15d
	jne	.L96
.L99:
	cmpq	%r13, 8(%rsp)
	je	.L97
	movl	4(%r14,%rcx), %eax
	testl	%eax, %eax
	je	.L101
	movq	8(%rbp), %rdx
	movl	16(%rdx), %edx
	cmpl	%eax, %edx
	jb	.L101
	cmpl	36(%rbp), %edx
	jbe	.L101
	leal	-1(%rax), %esi
	movl	$1, %edx
	movl	%esi, %ecx
	andl	$7, %ecx
	sall	%cl, %edx
	movl	%edx, %ecx
	movl	%esi, %edx
	shrl	$3, %edx
	addq	24(%rbp), %rdx
	movzbl	(%rdx), %edi
	testb	%cl, %dil
	jne	.L101
	orl	%ecx, %edi
	movzwl	%r8w, %r8d
	movb	%dil, (%rdx)
	movq	0(%rbp), %rdi
	leal	8(%rbx,%r8), %r10d
	movq	8(%rbp), %rdx
	movzwl	30(%rdi), %r8d
	movzwl	28(%rdi), %r9d
	movq	(%rdx), %rcx
	salq	$4, %r8
	movzwl	78(%r8,%rdx), %r11d
	movzwl	32(%rdx), %r8d
	movzwl	34(%rdx), %edx
	addq	%r8, %r11
	movl	%r10d, %r8d
	imulq	%rsi, %rdx
	addq	%rdx, %r11
	testq	%r9, %r9
	je	.L102
	xorl	%edx, %edx
	leaq	(%r12,%r8), %rsi
	addq	%r11, %rcx
	jmp	.L103
	.p2align 4,,10
	.p2align 3
.L130:
	addq	$1, %rdx
	cmpq	%rdx, %r9
	je	.L129
.L103:
	movzbl	(%rcx,%rdx), %r11d
	cmpb	%r11b, (%rsi,%rdx)
	je	.L130
.L101:
	movl	$4, %eax
	jmp	.L84
.L96:
	movl	40(%rsp), %edx
	movq	%rbp, %rdi
	movl	%ecx, 44(%rsp)
	movq	%rcx, 32(%rsp)
	call	nxvisit
	movq	32(%rsp), %rcx
	movl	44(%rsp), %r8d
	testl	%eax, %eax
	je	.L99
	jmp	.L84
	.p2align 4,,10
	.p2align 3
.L129:
	movl	36(%rbp), %edx
	testl	%edx, %edx
	jne	.L111
.L127:
	movq	16(%rdi), %rsi
.L106:
	movl	%edx, %ecx
	addl	$1, %edx
	addq	$2, %r13
	leaq	(%rsi,%rcx,8), %rcx
	movl	%eax, (%rcx)
	movl	%r10d, 4(%rcx)
	movl	%edx, 36(%rbp)
	cmpq	%r13, 24(%rsp)
	jne	.L108
.L97:
	xorl	%eax, %eax
	jmp	.L84
.L128:
	movl	%esi, 40(%rbp)
	jmp	.L94
.L111:
	movq	16(%rdi), %rsi
	leal	-1(%rdx), %ecx
	addq	%r12, %r9
	leaq	(%rsi,%rcx,8), %rcx
	movl	4(%rcx), %edi
	movl	(%rcx), %r11d
	addq	%rdi, %r9
	leaq	(%r12,%rdi), %rcx
	movq	%r9, 32(%rsp)
	jmp	.L107
.L105:
	addq	$1, %rcx
	cmpq	32(%rsp), %rcx
	je	.L109
.L107:
	movq	%rcx, %r9
	subq	%rdi, %r9
	movzbl	(%r9,%r8), %r9d
	cmpb	%r9b, (%rcx)
	je	.L105
	jb	.L106
	jmp	.L88
.L102:
	movl	36(%rbp), %edx
	testl	%edx, %edx
	je	.L127
	movq	16(%rdi), %rsi
	leal	-1(%rdx), %ecx
	movl	(%rsi,%rcx,8), %r11d
.L109:
	cmpl	%r11d, %eax
	ja	.L106
	jmp	.L88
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
	ja	.L131
	movq	%rsi, %rax
	testq	%rsi, %rsi
	je	.L131
	testl	$1023, %edx
	jne	.L131
	testq	%rbp, %rbp
	je	.L131
	cmpb	$0, 40(%rbp)
	je	.L131
	cmpw	$6, (%rsi)
	movl	$2, %r10d
	jne	.L131
	cmpw	$0, 16(%rsi)
	jne	.L131
	movq	%rdi, %rbx
	movq	$-260, %rcx
	jmp	.L134
	.p2align 4,,10
	.p2align 3
.L133:
	addq	$1, %rcx
	cmpq	$486, %rcx
	je	.L195
.L134:
	cmpq	$11, %rcx
	jbe	.L133
	cmpb	$0, 538(%rax,%rcx)
	je	.L133
.L167:
	movl	$2, %r10d
.L131:
	addq	$72, %rsp
	movl	%r10d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L195:
	movzwl	14(%rax), %r15d
	movl	$1, %r10d
	leal	-1(%r15), %ecx
	cmpw	$254, %cx
	ja	.L131
	leal	8(%r15), %edi
	movw	%di, 2(%rsp)
	cmpw	%di, 12(%rax)
	jne	.L131
	movzwl	18(%rax), %esi
	leal	-1(%rsi), %ecx
	movw	%si, 4(%rsp)
	cmpw	$509, %cx
	ja	.L131
	movl	%esi, %ecx
	shrw	%cx
	cmpw	20(%rax), %cx
	jne	.L131
	leal	1(%rsi), %ecx
	movzwl	%di, %edi
	xorl	%r12d, %r12d
	movzwl	%cx, %esi
	addq	%rcx, %rcx
	imulq	%rdi, %rsi
	andl	$131070, %ecx
	leaq	2(%rsi,%rcx), %rcx
	cmpq	$1024, %rcx
	jbe	.L135
	jmp	.L131
	.p2align 4,,10
	.p2align 3
.L136:
	addq	$1, %r12
	cmpq	$256, %r12
	je	.L167
.L135:
	cmpb	$0, 22(%rax,%r12)
	jne	.L136
	testq	%r12, %r12
	je	.L167
	movzwl	36(%rbp), %esi
	movw	%si, 6(%rsp)
	testq	%rsi, %rsi
	je	.L167
	movq	%rdx, 8(%rsp)
	movq	%rbp, %r13
	xorl	%r14d, %r14d
	movq	%rsi, %rdx
.L137:
	xorl	%esi, %esi
	jmp	.L146
	.p2align 4,,10
	.p2align 3
.L196:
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
	jne	.L139
	addq	$1, %rsi
	cmpq	%r12, %rsi
	jnb	.L138
	cmpq	$10, %rsi
	ja	.L138
.L146:
	movzbl	64(%r13,%rsi), %ecx
	testb	%cl, %cl
	jne	.L196
.L139:
	cmpq	%r12, %rsi
	je	.L151
.L143:
	addq	$1, %r14
	addq	$16, %r13
	cmpq	%rdx, %r14
	jne	.L137
	jmp	.L167
.L138:
	cmpq	%r12, %rsi
	jne	.L143
	cmpq	$11, %rsi
	je	.L144
.L151:
	movq	%r14, %rcx
	salq	$4, %rcx
	addq	%rbp, %rcx
	cmpb	$0, 64(%rsi,%rcx)
	jne	.L143
.L144:
	movq	8(%rsp), %rdx
	movl	%r14d, %esi
	cmpw	%r14w, 6(%rsp)
	je	.L167
	movq	%r14, %rcx
	movl	$2, %r10d
	salq	$4, %rcx
	addq	%rbp, %rcx
	cmpb	$67, 75(%rcx)
	jne	.L131
	movzbl	76(%rcx), %ecx
	cmpw	%r15w, %cx
	jne	.L131
	movl	16(%rbp), %ecx
	cmpq	%r9, %rcx
	ja	.L173
	testq	%r8, %r8
	jne	.L174
	testl	%ecx, %ecx
	jne	.L173
.L174:
	movq	%rdx, %rdi
	addq	$7, %rcx
	shrq	$10, %rdi
	shrq	$3, %rcx
	addq	$7, %rdi
	shrq	$3, %rdi
	cmpq	$0, 128(%rsp)
	je	.L173
	addq	%rdi, %rcx
	cmpq	136(%rsp), %rcx
	ja	.L173
	movq	128(%rsp), %r9
	addq	%r9, %rcx
.L148:
	movb	$0, (%r9)
	addq	$1, %r9
	cmpq	%r9, %rcx
	jne	.L148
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
	jne	.L149
	movl	52(%rsp), %eax
	cmpl	16(%rbp), %eax
	je	.L150
	movl	$4, %r10d
.L149:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	jmp	.L131
.L150:
	movl	%eax, 24(%rbx)
	jmp	.L131
.L173:
	movl	$3, %r10d
	jmp	.L131
	.size	hrntx_open, .-hrntx_open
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
.L199:
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	.L198
	movzbl	(%rdi,%rax), %edx
.L198:
	movb	%dl, 8(%rsi,%rax)
	addq	$1, %rax
	cmpl	%eax, %ecx
	ja	.L199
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
	jne	.L210
	movl	%r10d, %r15d
	subl	$1, %r15d
	cmpb	$5, %r15b
	jbe	.L212
.L210:
	movl	$1, %eax
.L204:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L212:
	movl	%esi, %edi
	movl	%r9d, %esi
	addl	%ecx, %r9d
	movl	$1, %eax
	addl	%r14d, %r9d
	leal	0(,%r10,8), %edx
	cmpl	%edx, %r9d
	jne	.L204
	movl	$1, %edx
	salq	%cl, %rdx
	subl	$1, %edx
	cmpl	%r11d, %edx
	jne	.L204
	movl	%eax, %edx
	movl	%esi, %ecx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%edx, %ebx
	jne	.L204
	movl	%r14d, %ecx
	sall	%cl, %eax
	subl	$1, %eax
	cmpl	%r12d, %eax
	setne	%al
	cmpl	%edi, %ebx
	setb	%dl
	orb	%dl, %al
	jne	.L210
	cmpl	%edi, %r12d
	jb	.L210
	xorl	%edx, %edx
	movl	$488, %eax
	divl	%r10d
	cmpl	%eax, %r13d
	seta	%al
	cmpw	$488, %bp
	seta	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	jmp	.L204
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
	je	.L214
	movl	%ebx, %ecx
	xorl	%esi, %esi
	imull	%edx, %ecx
	leal	24(%rcx), %eax
	leal	24(%rcx,%rdx), %r12d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L215:
	movl	%eax, %edx
	addl	$1, %eax
	movzbl	(%rdi,%rdx), %edx
	salq	%cl, %rdx
	addl	$8, %ecx
	orq	%rdx, %rsi
	cmpl	%r12d, %eax
	jne	.L215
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
	jne	.L216
	testl	%edx, %edx
	je	.L216
.L218:
	popq	%rbx
	movl	$1, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L216:
	addl	%ebp, %ecx
	shrq	%cl, %rsi
	andl	%esi, %eax
	movl	%eax, %ebx
	leal	(%rdx,%rax), %eax
	cmpl	%eax, %r11d
	jb	.L218
.L224:
	movl	%r11d, %esi
	movq	(%r9), %rcx
	subl	%eax, %esi
	movl	%esi, %ebp
	cmpq	%rbp, %rcx
	jb	.L218
	movzwl	(%r10), %eax
	movl	16(%r10), %r10d
	subq	%rbp, %rcx
	imulq	%r10, %rax
	addq	$24, %rax
	cmpq	%rax, %rcx
	jb	.L218
	movq	%rcx, (%r9)
	testl	%esi, %esi
	je	.L219
	xorl	%eax, %eax
	jmp	.L220
	.p2align 4,,10
	.p2align 3
.L237:
	movq	(%r9), %rcx
.L220:
	leaq	(%rdi,%rax), %rsi
	movzbl	(%rsi,%rcx), %esi
	leal	(%rdx,%rax), %ecx
	addq	$1, %rax
	movb	%sil, (%r8,%rcx)
	cmpq	%rax, %rbp
	jne	.L237
.L219:
	movl	%r11d, %eax
	subl	%ebx, %eax
	cmpl	%eax, %r11d
	jbe	.L223
	movl	%eax, %edx
	leal	-1(%rbx), %ecx
	leaq	(%r8,%rdx), %rax
	leaq	1(%r8,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.L222:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L222
.L223:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L214:
	movq	32(%rsp), %rax
	xorl	%ebx, %ebx
	movl	$0, (%rax)
	xorl	%eax, %eax
	jmp	.L224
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
	je	.L241
	movl	%esi, %eax
	movq	%rdi, %rbx
	movl	%edx, %esi
	movq	8(%rdi), %rdx
	cmpl	$1023, %eax
	ja	.L293
.L241:
	movl	$1, %r12d
.L238:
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
.L293:
	movl	%eax, %r15d
	andl	$511, %r15d
	jne	.L241
	movl	%eax, %ebp
	subq	$512, %rdx
	cmpq	%rbp, %rdx
	jb	.L241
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
	jne	.L241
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
	je	.L242
	cmpl	$1, %esi
	movl	$2, %ecx
	adcl	$0, %ecx
	cmpl	%edx, %ecx
	jne	.L241
.L242:
	movl	%esi, %edx
	movl	4(%rbp), %r8d
	movl	8(%rbp), %r9d
	leaq	(%rbx,%rdx,4), %rdx
	movl	56(%rdx), %ecx
	testl	%ecx, %ecx
	je	.L294
	cmpl	%r8d, %ecx
	jne	.L241
	cmpl	%eax, 312(%rdx)
	jne	.L241
.L264:
	cmpl	$-1, %r9d
	je	.L246
	movq	8(%rbx), %rcx
	cmpl	$1023, %r9d
	jbe	.L241
	testl	$511, %r9d
	jne	.L241
	movl	%r9d, %r8d
	subq	$512, %rcx
	cmpq	%rcx, %r8
	ja	.L241
.L246:
	andl	$2, %edi
	movl	%eax, 56(%rdx)
	movzwl	%r13w, %r14d
	movl	%r9d, 312(%rdx)
	je	.L247
	movl	52(%rbx), %eax
	testl	%eax, %eax
	js	.L295
	cmpl	%esi, %eax
	jne	.L241
.L249:
	movq	24(%rbx), %rax
	leaq	32(%rsp), %rdx
	movq	%rbp, %rdi
	movzwl	28(%rax), %r15d
	movl	%r15d, %esi
	call	cxleaf_header
	movl	%eax, %r12d
	testl	%eax, %eax
	jne	.L238
	testl	%r14d, %r14d
	je	.L259
	movl	%r15d, %ecx
.L250:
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
	jne	.L269
	movl	20(%rsp), %r8d
	testl	%r8d, %r8d
	je	.L252
	movq	16(%rbx), %rax
	movl	16(%rax), %eax
	cmpl	%eax, %r8d
	ja	.L252
	cmpl	48(%rbx), %eax
	jbe	.L252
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
	jne	.L252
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
	je	.L253
	xorl	%eax, %eax
	leaq	(%r10,%rdx), %rsi
	jmp	.L254
.L297:
	leaq	1(%rax), %rdx
	cmpq	%rdx, %rcx
	je	.L296
	movq	%rdx, %rax
.L254:
	movzbl	(%rsi,%rax), %edx
	cmpb	%dl, 64(%rsp,%rax)
	je	.L297
.L252:
	movl	$4, %r12d
	jmp	.L238
	.p2align 4,,10
	.p2align 3
.L294:
	cmpl	$-1, %r8d
	jne	.L241
	jmp	.L264
.L247:
	testl	%r14d, %r14d
	je	.L241
	movq	24(%rbx), %rax
	xorl	%edx, %edx
	movzwl	28(%rax), %ecx
	movl	$500, %eax
	leal	8(%rcx), %r8d
	divl	%r8d
	cmpl	%r14d, %eax
	jb	.L241
	leal	1(%rsi), %r13d
	movl	48(%rbx), %edi
	movl	%r14d, 12(%rsp)
	movzwl	%cx, %edx
	movl	%r13d, %r14d
	movq	%rbp, %r13
	movq	%rbx, %rbp
.L262:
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
	jne	.L290
	movl	48(%rbp), %edi
	cmpl	%r12d, %edi
	je	.L241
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
	jne	.L241
	movq	16(%rbp), %rax
	movq	(%rax), %r9
	testq	%rdx, %rdx
	je	.L260
	movl	%ebx, %ecx
	xorl	%eax, %eax
	addq	%r9, %rsi
	addq	%r13, %rcx
	jmp	.L261
	.p2align 4,,10
	.p2align 3
.L298:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L260
.L261:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, 12(%rax,%rcx)
	je	.L298
	jmp	.L241
.L295:
	movl	%esi, 52(%rbx)
	jmp	.L249
.L260:
	addl	$1, %r15d
	cmpl	%r15d, 12(%rsp)
	je	.L290
	movzwl	%r11w, %ecx
	jmp	.L262
.L296:
	movl	48(%rbx), %edx
	testl	%edx, %edx
	jne	.L267
.L292:
	movq	16(%r11), %rcx
.L257:
	movl	%edx, %eax
	addl	$1, %r12d
	addl	$1, %edx
	leaq	(%rcx,%rax,8), %rax
	movl	%r8d, (%rax)
	movl	%edi, 4(%rax)
	movl	%edx, 48(%rbx)
	cmpl	%r12d, %r14d
	je	.L259
	movzwl	%r9w, %ecx
	jmp	.L250
.L290:
	movl	%r10d, %r12d
	jmp	.L238
.L253:
	movl	48(%rbx), %edx
	testl	%edx, %edx
	je	.L292
	movq	16(%r11), %rcx
	leal	-1(%rdx), %eax
	movl	(%rcx,%rax,8), %r11d
.L265:
	cmpl	%r11d, %r8d
	ja	.L257
	jmp	.L241
.L267:
	movq	16(%r11), %rcx
	leal	-1(%rdx), %esi
	leaq	(%rcx,%rsi,8), %rsi
	movl	4(%rsi), %r15d
	movl	(%rsi), %r11d
	xorl	%esi, %esi
	addq	%r15, %r10
	jmp	.L258
.L256:
	leaq	1(%rsi), %r15
	cmpq	%rax, %rsi
	je	.L265
	movq	%r15, %rsi
.L258:
	movzbl	64(%rsp,%rsi), %r15d
	cmpb	%r15b, (%r10,%rsi)
	je	.L256
	jb	.L257
	jmp	.L241
.L269:
	movl	%eax, %r12d
	jmp	.L238
.L259:
	movl	48(%rsp), %edx
	movq	24(%rsp), %rax
	xorl	%r12d, %r12d
	imulq	%r13, %rdx
	subq	$24, %rax
	subq	%rdx, %rax
	movzwl	34(%rsp), %edx
	cmpq	%rdx, %rax
	setne	%r12b
	jmp	.L238
	.size	cxvisit, .-cxvisit
	.p2align 4
	.type	cxheader, @function
cxheader:
	movzbl	14(%rdi), %ecx
	movl	$2, %eax
	cmpl	%esi, %ecx
	jne	.L299
	cmpb	$1, 15(%rdi)
	jne	.L299
	cmpw	$1024, 16(%rdi)
	jne	.L299
	cmpw	$512, 18(%rdi)
	jne	.L299
	cmpw	$0, 502(%rdi)
	jne	.L299
	movl	%edx, %ecx
	movl	$20, %eax
	xorl	$1, %ecx
	andl	$1, %ecx
	jmp	.L302
	.p2align 4,,10
	.p2align 3
.L321:
	cmpl	$23, %eax
	ja	.L309
.L301:
	addq	$1, %rax
	cmpq	$502, %rax
	je	.L320
.L302:
	cmpb	$0, (%rdi,%rax)
	je	.L301
	testb	%cl, %cl
	je	.L321
.L309:
	movl	$2, %eax
.L299:
	ret
.L320:
	testl	%edx, %edx
	je	.L303
	cmpb	$82, 20(%rdi)
	movl	$2, %eax
	jne	.L299
	cmpb	$67, 21(%rdi)
	jne	.L299
	cmpb	$72, 22(%rdi)
	jne	.L299
	cmpb	$66, 23(%rdi)
	jne	.L299
.L303:
	cmpw	$1, 506(%rdi)
	movl	$2, %eax
	jne	.L299
	movzwl	504(%rdi), %esi
	cmpw	%si, 510(%rdi)
	jne	.L299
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
	jnb	.L323
	movq	33208(%rdx), %rdx
	movl	(%rdx,%rcx,8), %edx
.L324:
	imulq	$41568, %rax, %rax
	movq	%rdx, hrdbf_wa_tab+24(%rax)
	addq	$hrdbf_wa_tab, %rax
	cmpq	%rsi, %rcx
	setnb	39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L323:
	movl	16(%rdx), %edx
	addq	$1, %rdx
	jmp	.L324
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
	js	.L344
	jne	.L327
	movb	$48, (%rsp)
	movl	$1, %ecx
	subq	$1, %r9
	je	.L329
.L328:
	leaq	(%r8,%rsi), %rax
	leaq	(%rax,%r9), %rdx
	.p2align 4,,10
	.p2align 3
.L333:
	movb	$48, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L333
	addq	%rsi, %r9
.L329:
	movq	%rsp, %rdi
	leaq	-1(%rsp,%rcx), %rax
	leaq	(%r8,%r9), %rdx
	.p2align 4,,10
	.p2align 3
.L334:
	movzbl	(%rax), %esi
	addq	$1, %rdx
	movb	%sil, -1(%rdx)
	movq	%rax, %rsi
	subq	$1, %rax
	cmpq	%rsi, %rdi
	jne	.L334
	addq	$32, %rsp
	leaq	(%rcx,%r9), %rax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L344:
	negq	%rsi
.L327:
	movabsq	$-3689348814741910323, %rbx
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L330:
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
	ja	.L330
	testq	%r11, %r11
	jns	.L336
	movb	$45, (%r8)
	addq	$2, %r10
	movl	$1, %esi
.L331:
	subq	%r10, %r9
	jne	.L328
	movq	%rsi, %r9
	jmp	.L329
.L336:
	movq	%rcx, %r10
	xorl	%esi, %esi
	jmp	.L331
	.size	hrdbf_app_pad_ll, .-hrdbf_app_pad_ll
	.p2align 4
	.type	hrdbf_app_cursor_replant, @function
hrdbf_app_cursor_replant:
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$41568, %r8, %rax
	movl	hrdbf_wa_tab+33216(%rax), %ecx
	addq	$hrdbf_wa_tab, %rax
	testl	%ecx, %ecx
	je	.L349
	movq	33208(%rax), %rsi
	xorl	%eax, %eax
	jmp	.L348
	.p2align 4,,10
	.p2align 3
.L351:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.L347
.L348:
	movl	(%rsi,%rax,8), %edx
	cmpq	%rdi, %rdx
	jne	.L351
.L347:
	imulq	$41568, %r8, %r8
	movq	%rax, hrdbf_wa_tab+33264(%r8)
	ret
.L349:
	xorl	%eax, %eax
	jmp	.L347
	.size	hrdbf_app_cursor_replant, .-hrdbf_app_cursor_replant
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
.L353:
	movq	%rbx, %rax
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.L353
	testq	%rax, %rax
	js	.L371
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
	js	.L356
	movq	48(%r9), %rdx
	movl	$18, %ebx
	testq	%rdx, %rdx
	je	.L358
	.p2align 4,,10
	.p2align 3
.L357:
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
	je	.L359
	testq	%rax, %rax
	jle	.L372
	addq	%rax, %r10
.L359:
	movq	48(%r9), %rdx
	cmpq	%r10, %rdx
	ja	.L357
.L358:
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
	js	.L371
	xorl	%eax, %eax
	movl	$0, 64(%r9)
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L356:
	movl	$3, %eax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L371:
	movl	$7, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L372:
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
	ja	.L373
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
	jbe	.L373
	testq	%r13, %r13
	je	.L373
	xorl	%edx, %edx
	xorl	%eax, %eax
	cmpq	$0, 32968(%rbx)
	je	.L378
	.p2align 4,,10
	.p2align 3
.L375:
	movq	32960(%rbx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, 0(%r13,%rax)
	leal	1(%rdx), %eax
	movq	%rax, %rdx
	cmpq	32968(%rbx), %rax
	jb	.L375
.L378:
	leaq	0(%r13,%rbp), %r8
	xorl	%eax, %eax
	cmpw	$0, 34(%rbx)
	movq	%r8, %rdx
	je	.L377
	.p2align 4,,10
	.p2align 3
.L376:
	movb	$32, (%r8,%rax)
	movzwl	34(%rbx), %ecx
	addq	$1, %rax
	movq	%rcx, %rdx
	cmpl	%eax, %ecx
	ja	.L376
	addq	%r8, %rdx
.L377:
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
	js	.L379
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
	jbe	.L413
	subq	$9, %rsi
	cmpq	$3, %rsi
	adcq	$0, %r9
.L381:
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
.L384:
	movq	33000(%rbx), %rdi
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L384
	testq	%rax, %rax
	jle	.L379
	cmpq	%rdx, %rax
	ja	.L379
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L384
	leaq	28(%r13), %rsi
	movl	$18, %r9d
	movl	$1, %edx
.L385:
	movq	33000(%rbx), %rdi
	movl	$28, %r10d
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L385
	cmpq	$1, %rax
	jne	.L379
	movl	$18, %r9d
	movq	%r8, %rsi
	movq	%rbp, %r10
	movq	%r12, %rdx
.L386:
	movq	33000(%rbx), %rdi
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L386
	testq	%rax, %rax
	jle	.L379
	cmpq	%rdx, %rax
	ja	.L379
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L386
	movq	32960(%rbx), %rdi
	movq	32968(%rbx), %rsi
	movl	$11, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L379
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
.L373:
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
.L379:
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
.L413:
	addq	$3, %rsi
	jmp	.L381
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
	je	.L434
	cmpq	$7, 32984(%rdi)
	movq	%rdi, %rbx
	movl	$1, %eax
	jbe	.L414
	movl	(%rdx), %r14d
	testl	%r14d, %r14d
	je	.L414
	movl	%r14d, %r12d
	movq	%rsi, %r15
	salq	$9, %r12
	leaq	(%r12,%rbp), %rax
	leaq	2(%rax), %rsi
	movq	%rax, 8(%rsp)
	movl	$4, %eax
	movq	%rsi, 16(%rsp)
	cmpq	$1073741824, %rsi
	ja	.L414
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
	jbe	.L414
	testq	%r13, %r13
	je	.L414
	movq	32984(%rbx), %rax
	testq	%rax, %rax
	je	.L419
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.L417:
	movq	32976(%rbx), %rax
	movzbl	(%rax,%rdx), %eax
	movb	%al, 0(%r13,%rdx)
	movq	32984(%rbx), %rax
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jb	.L417
	jmp	.L467
	.p2align 4,,10
	.p2align 3
.L434:
	movl	$1, %eax
.L414:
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
.L419:
	movb	$0, 0(%r13,%rax)
	addq	$1, %rax
.L467:
	cmpq	%rax, %r12
	ja	.L419
	leaq	(%r12,%r13), %rsi
	testq	%rbp, %rbp
	je	.L420
	movq	8(%rsp), %rax
	movq	%r15, %rdx
	subq	%rsi, %rdx
	leaq	(%rax,%r13), %rdi
	movq	%rsi, %rax
	.p2align 4,,10
	.p2align 3
.L421:
	movzbl	(%rdx,%rax), %ecx
	addq	$1, %rax
	movb	%cl, -1(%rax)
	cmpq	%rax, %rdi
	jne	.L421
.L420:
	movq	8(%rsp), %rax
	movq	%rbp, %rdx
	movb	$26, 0(%r13,%rax)
	movb	$26, 1(%rax,%r13)
	leaq	513(%rbp), %rax
	shrq	$9, %rax
	addl	%r14d, %eax
	movl	%eax, 0(%r13)
	addq	$2, %rdx
	je	.L422
	movl	$18, %r8d
	movq	%r12, %r10
	.p2align 4,,10
	.p2align 3
.L426:
	movq	33016(%rbx), %rdi
	movq	%r8, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L426
	testq	%rax, %rax
	jle	.L441
	cmpq	%rdx, %rax
	ja	.L441
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L426
.L422:
	movq	%r13, %rsi
	movl	$4, %edx
	xorl	%r10d, %r10d
	movl	$18, %r8d
	.p2align 4,,10
	.p2align 3
.L431:
	movq	33016(%rbx), %rdi
	movq	%r8, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L431
	testq	%rax, %rax
	jle	.L441
	cmpq	%rdx, %rax
	ja	.L441
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L431
	movq	33016(%rbx), %rdi
	movq	16(%rsp), %rsi
	movl	$77, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L468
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
	js	.L469
	movq	16(%rsp), %rax
	movq	%r13, 32976(%rbx)
	movq	%r13, 48(%rbx)
	movq	%rax, 32984(%rbx)
	movq	%rax, 56(%rbx)
	movq	(%rsp), %rax
	movl	%r14d, (%rax)
	xorl	%eax, %eax
	jmp	.L414
	.p2align 4,,10
	.p2align 3
.L441:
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
	jmp	.L414
.L468:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	movq	%r13, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %eax
	jmp	.L414
.L469:
	movq	16(%rsp), %rsi
	movq	%r8, %rax
	movq	%r13, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %eax
	jmp	.L414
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
	jne	.L470
	orl	%eax, %edx
	movb	%dl, (%rdi)
.L470:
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
	ja	.L476
	movq	%rsi, %r12
	testq	%rsi, %rsi
	je	.L476
	movq	%rdx, %rbp
	testl	$511, %edx
	jne	.L476
	movq	%rcx, %r13
	testq	%rcx, %rcx
	je	.L476
	cmpb	$0, 40(%rcx)
	je	.L476
	movq	%rdi, %rbx
	movl	$1, %edx
	movl	$224, %esi
	movq	%r12, %rdi
	call	cxheader
	testl	%eax, %eax
	jne	.L472
	cmpw	$10, 12(%r12)
	movl	$2, %eax
	jne	.L472
	cmpw	$1, 510(%r12)
	jne	.L472
	cmpb	$0, 512(%r12)
	jne	.L472
	movl	(%r12), %r10d
	cmpl	$1023, %r10d
	jbe	.L476
	testl	$511, %r10d
	jne	.L476
	movl	%r10d, %edx
	leaq	-512(%rbp), %r11
	cmpq	%r11, %rdx
	ja	.L476
	leaq	(%r12,%rdx), %rdi
	cmpw	$3, (%rdi)
	jne	.L472
	cmpw	$1, 2(%r12,%rdx)
	jne	.L472
	cmpl	$-1, 4(%r12,%rdx)
	jne	.L476
	cmpl	$-1, 8(%r12,%rdx)
	jne	.L476
	leaq	64(%rsp), %rdx
	movl	$10, %esi
	movl	%r10d, 24(%rsp)
	movq	%r9, %r15
	movq	%r11, 16(%rsp)
	movq	%rdi, 8(%rsp)
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L472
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
	jne	.L472
	movl	80(%rsp), %eax
	leal	24(%rax), %edx
	movq	56(%rsp), %rax
	subq	%rdx, %rax
	movzwl	66(%rsp), %edx
	cmpq	%rdx, %rax
	jne	.L476
	movl	52(%rsp), %r8d
	cmpl	$1023, %r8d
	jbe	.L476
	testl	$511, %r8d
	jne	.L476
	movq	16(%rsp), %r11
	movl	%r8d, %r9d
	cmpq	%r9, %r11
	jb	.L476
	leaq	-1024(%rbp), %rax
	cmpq	%r9, %rax
	jb	.L476
	movl	24(%rsp), %r10d
	cmpl	%r10d, %r8d
	je	.L476
	leal	512(%r8), %r11d
	cmpl	%r10d, %r11d
	je	.L476
	movabsq	$-8646911293074243583, %rdx
	xorl	%eax, %eax
	jmp	.L477
.L550:
	movq	%rdx, %rsi
	shrq	%cl, %rsi
	movq	%rsi, %rcx
	andb	$1, %cl
	je	.L514
	addq	$1, %rax
	cmpq	$10, %rax
	je	.L549
.L477:
	movzbl	96(%rsp,%rax), %ecx
	movb	%cl, 8(%rsp)
	subl	$32, %ecx
	cmpb	$63, %cl
	jbe	.L550
.L514:
	movl	$2, %eax
	jmp	.L472
	.p2align 4,,10
	.p2align 3
.L476:
	movl	$1, %eax
.L472:
	addq	$936, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L549:
	leaq	(%r12,%r9), %rax
	xorl	%edx, %edx
	movl	$96, %esi
	movq	%rax, %rdi
	movq	%rax, 24(%rsp)
	call	cxheader
	testl	%eax, %eax
	jne	.L472
	movzwl	510(%r12,%r9), %eax
	leaq	-2(%rax), %rdx
	cmpq	$254, %rdx
	ja	.L514
	leaq	(%r11,%rax), %rdx
	cmpb	$0, -1(%r12,%rdx)
	jne	.L514
	cmpb	$0, (%r12,%rdx)
	jne	.L514
	xorl	%edx, %edx
	leaq	(%r12,%r11), %rdi
	subq	$1, %rax
.L478:
	cmpb	$0, (%rdi,%rdx)
	je	.L514
	addq	$1, %rdx
	cmpq	%rdx, %rax
	ja	.L478
	movzwl	36(%r13), %ecx
	xorl	%r11d, %r11d
	movl	%ecx, 36(%rsp)
	movzwl	%cx, %ecx
	movq	%rcx, 40(%rsp)
.L479:
	cmpq	%r11, 40(%rsp)
	jbe	.L514
	movq	%r11, %rdx
	salq	$4, %rdx
	leaq	0(%r13,%rdx), %rcx
	xorl	%edx, %edx
	movq	%rcx, 8(%rsp)
.L488:
	movq	8(%rsp), %rcx
	movzbl	64(%rcx,%rdx), %ecx
	movb	%cl, 16(%rsp)
	testb	%cl, %cl
	je	.L482
	leal	-97(%rcx), %esi
	cmpb	$25, %sil
	ja	.L483
	subl	$32, %ecx
	movb	%cl, 16(%rsp)
.L483:
	movzbl	(%rdi,%rdx), %esi
	leal	-97(%rsi), %ecx
	cmpb	$25, %cl
	ja	.L484
	subl	$32, %esi
.L484:
	cmpb	16(%rsp), %sil
	jne	.L482
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.L480
	cmpq	$11, %rdx
	jne	.L488
	cmpq	$11, %rax
	jne	.L482
.L486:
	cmpl	%r11d, 36(%rsp)
	je	.L514
	movq	8(%rsp), %rax
	cmpb	$67, 75(%rax)
	jne	.L514
	movzbl	76(%rax), %eax
	cmpb	$-16, %al
	ja	.L513
	cmpw	12(%r12,%r9), %ax
	jne	.L514
	movl	16(%r13), %eax
	cmpq	%r15, %rax
	ja	.L518
	testq	%r14, %r14
	jne	.L520
	testl	%eax, %eax
	jne	.L518
.L520:
	movq	%rbp, %r9
	addq	$7, %rax
	shrq	$9, %r9
	shrq	$3, %rax
	addq	$7, %r9
	shrq	$3, %r9
	cmpq	$0, 992(%rsp)
	je	.L518
	addq	%r9, %rax
	cmpq	1000(%rsp), %rax
	ja	.L518
	xorl	%edx, %edx
.L490:
	movq	992(%rsp), %rcx
	movb	$0, (%rcx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.L490
	movzbl	(%rcx), %eax
	testb	$1, %al
	jne	.L491
	orl	$1, %eax
	movb	%al, (%rcx)
.L491:
	testb	$2, %al
	jne	.L492
	movq	992(%rsp), %rcx
	orl	$2, %eax
	movb	%al, (%rcx)
.L492:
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
.L493:
	movl	$0, 312(%rax)
	addq	$4, %rax
	movl	$0, 52(%rax)
	cmpq	%rdx, %rax
	jne	.L493
	movq	24(%rsp), %rax
	xorl	%edx, %edx
	leaq	352(%rsp), %rdi
	movl	(%rax), %esi
	call	cxvisit
	testl	%eax, %eax
	je	.L551
.L494:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	jmp	.L472
.L480:
	cmpq	$11, %rax
	je	.L486
	movq	%r11, %rdx
	salq	$4, %rdx
	addq	%r13, %rdx
	cmpb	$0, 64(%rdx,%rax)
	je	.L486
.L482:
	addq	$1, %r11
	jmp	.L479
.L518:
	movl	$3, %eax
	jmp	.L472
.L513:
	movl	$5, %eax
	jmp	.L472
.L551:
	movl	400(%rsp), %ecx
	movl	$4, %eax
	cmpl	16(%r13), %ecx
	jne	.L494
	xorl	%edx, %edx
	jmp	.L496
.L552:
	cmpq	$63, %rdx
	ja	.L521
.L496:
	movl	408(%rsp,%rdx,4), %eax
	testl	%eax, %eax
	je	.L495
	xorl	%eax, %eax
	cmpl	$-1, 664(%rsp,%rdx,4)
	setne	%al
.L495:
	addq	$1, %rdx
	testb	$1, %al
	je	.L552
.L521:
	testl	%eax, %eax
	jne	.L494
	movl	%ecx, 24(%rbx)
	jmp	.L472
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
	jne	.L553
	movzbl	%dil, %ecx
	cmpl	%r9d, %ecx
	jb	.L573
	subl	%r9d, %ecx
	je	.L559
	leal	-1(%rcx), %edi
	movq	%rdx, %rax
	addq	%rdx, %rdi
	.p2align 4,,10
	.p2align 3
.L560:
	movq	%rax, %rsi
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdi, %rsi
	jne	.L560
.L559:
	testl	%r9d, %r9d
	je	.L558
	leal	-1(%r9), %eax
	leaq	1(%r8,%rax), %rdi
	movl	%ecx, %eax
	subl	%r8d, %eax
	.p2align 4,,10
	.p2align 3
.L561:
	movzbl	(%r8), %esi
	leal	(%rax,%r8), %ecx
	addq	$1, %r8
	movb	%sil, (%rdx,%rcx)
	cmpq	%rdi, %r8
	jne	.L561
.L558:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L553:
	ret
	.p2align 4,,10
	.p2align 3
.L573:
	movq	%rdx, %rax
	movzbl	%dil, %edx
	addq	%rax, %rdx
	testl	%ecx, %ecx
	je	.L558
	.p2align 4,,10
	.p2align 3
.L557:
	movb	$42, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L557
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
	jbe	.L619
	leal	-1(%r8), %edx
	xorl	%r10d, %r10d
	cmpl	%edx, %esi
	ja	.L620
.L581:
	cmpl	$1, %r8d
	je	.L582
	xorl	%ecx, %ecx
	jmp	.L585
	.p2align 4,,10
	.p2align 3
.L583:
	addl	$1, %ecx
	cmpl	%ecx, %edx
	je	.L582
.L585:
	cmpl	%ecx, %esi
	jbe	.L583
	movl	%ecx, %eax
	shrl	$5, %eax
	movl	(%rdi,%rax,4), %eax
	shrl	%cl, %eax
	andl	$1, %eax
	je	.L583
	testl	%r10d, %r10d
	movl	$3, %edx
	cmovne	%edx, %eax
.L596:
	cmpl	$31, %r8d
	jbe	.L590
	movl	%r8d, %r11d
	shrl	$5, %r11d
	cmpl	%r11d, %r9d
	jbe	.L592
	leal	-1(%r9), %ecx
	movq	%rdi, %rdx
	movl	%r11d, %esi
	subl	%r11d, %ecx
	leaq	4(%rdi,%rcx,4), %r10
	.p2align 4,,10
	.p2align 3
.L591:
	movl	(%rdx,%rsi,4), %ecx
	addq	$4, %rdx
	movl	%ecx, -4(%rdx)
	cmpq	%r10, %rdx
	jne	.L591
.L592:
	movl	%r9d, %edx
	subl	%r11d, %edx
	movl	%edx, 288(%rdi)
	cmpl	%edx, %r9d
	jbe	.L590
	movl	%edx, %ecx
	leal	-1(%r11), %esi
	leaq	(%rdi,%rcx,4), %rdx
	addq	%rsi, %rcx
	leaq	4(%rdi,%rcx,4), %rcx
	.p2align 4,,10
	.p2align 3
.L593:
	movl	$0, (%rdx)
	addq	$4, %rdx
	cmpq	%rcx, %rdx
	jne	.L593
.L590:
	andl	$31, %r8d
	jne	.L587
	ret
	.p2align 4,,10
	.p2align 3
.L620:
	movl	%edx, %eax
	movl	%edx, %ecx
	shrl	$5, %eax
	movl	(%rdi,%rax,4), %r10d
	shrl	%cl, %r10d
	andl	$1, %r10d
	jmp	.L581
	.p2align 4,,10
	.p2align 3
.L619:
	xorl	%eax, %eax
	testl	%esi, %esi
	je	.L576
	xorl	%r9d, %r9d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L578:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%rdi,%rdx,4), %edx
	shrl	%cl, %edx
	andl	$1, %edx
	cmovne	%edx, %eax
	cmovne	%ecx, %r9d
	addl	$1, %ecx
	cmpl	%ecx, %esi
	jne	.L578
	testl	%eax, %eax
	je	.L576
	xorl	%r10d, %r10d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L579:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%rdi,%rdx,4), %edx
	shrl	%cl, %edx
	addl	$1, %ecx
	andl	$1, %edx
	addl	%edx, %r10d
	cmpl	%ecx, %esi
	jne	.L579
	subl	$1, %r8d
	cmpl	%r9d, %r8d
	ja	.L576
	sete	%al
	xorl	%edx, %edx
	cmpl	$1, %r10d
	sete	%dl
	andl	%eax, %edx
	movl	$3, %eax
	subl	%edx, %eax
.L576:
	movl	$1, 288(%rdi)
	movl	$0, (%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.L582:
	leal	(%r10,%r10), %eax
	jmp	.L596
	.p2align 4,,10
	.p2align 3
.L587:
	movl	288(%rdi), %ecx
	pushq	%rbx
	leal	-1(%rcx), %ebx
	cmpl	$1, %ecx
	jbe	.L594
	movl	$32, %r10d
	subl	$2, %ecx
	movq	%rdi, %rdx
	subl	%r8d, %r10d
	leaq	4(%rdi,%rcx,4), %r11
	.p2align 4,,10
	.p2align 3
.L595:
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
	jne	.L595
	movl	%ebx, %esi
	movl	%r8d, %ecx
	movl	(%rdi,%rsi,4), %edx
	shrl	%cl, %edx
	movl	%edx, (%rdi,%rsi,4)
	testl	%edx, %edx
	je	.L621
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L621:
	movl	%ebx, 288(%rdi)
	popq	%rbx
	ret
.L594:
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
.L623:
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
	jbe	.L633
	cmpl	$19, %r8d
	jbe	.L623
.L633:
	leaq	33025(%rdi), %r10
	leaq	33184(%rdi), %rsi
	.p2align 4,,10
	.p2align 3
.L631:
	movb	%cl, 14(%rsp)
	leal	-1(%r8), %r9d
	movq	%r10, %rax
	movb	$0, 15(%rsp)
	jmp	.L625
	.p2align 4,,10
	.p2align 3
.L627:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.L626
.L625:
	cmpb	$0, (%rax)
	jne	.L627
	leaq	14(%rsp), %rdx
	cmpq	%rsi, %rax
	jb	.L628
	jmp	.L626
	.p2align 4,,10
	.p2align 3
.L629:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %rdi
	cmpq	%rsi, %rax
	jnb	.L626
	movzbl	1(%rdx), %ecx
	movq	%rdi, %rdx
.L628:
	testb	%cl, %cl
	jne	.L629
.L626:
	movb	$0, (%rax)
	testl	%r9d, %r9d
	je	.L622
	leal	-2(%r8), %eax
	movl	%r9d, %r8d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.L631
.L622:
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
	jmp	.L641
	.p2align 4,,10
	.p2align 3
.L643:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rsi
	cmpq	%rbx, %rax
	jnb	.L642
.L641:
	movzbl	(%rsi), %ecx
	testb	%cl, %cl
	jne	.L643
.L642:
	movb	$0, (%rax)
	movq	%r11, %rax
	jmp	.L645
	.p2align 4,,10
	.p2align 3
.L647:
	addq	$1, %rax
	cmpq	%rbx, %rax
	jnb	.L646
.L645:
	cmpb	$0, (%rax)
	jne	.L647
	cmpq	%rax, %rbx
	jbe	.L646
	movl	$32, %esi
	movl	$.LC1, %ecx
	.p2align 4,,10
	.p2align 3
.L648:
	movb	%sil, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%rbx, %rax
	jnb	.L646
	movzbl	(%rcx), %esi
	testb	%sil, %sil
	jne	.L648
.L646:
	movq	%rdx, %rsi
	movb	$0, (%rax)
	negq	%rsi
	cmovs	%rdx, %rsi
	call	fdec
	jmp	.L649
	.p2align 4,,10
	.p2align 3
.L651:
	addq	$1, %r11
	cmpq	%rbx, %r11
	jnb	.L650
.L649:
	cmpb	$0, (%r11)
	jne	.L651
	cmpq	%r11, %rbx
	jbe	.L650
	movb	$41, (%r11)
	addq	$1, %r11
.L650:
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
	jne	.L657
	jmp	.L692
	.p2align 4,,10
	.p2align 3
.L695:
	cmpb	$47, %al
	movzbl	1(%r8,%rdx), %eax
	leaq	1(%rdx), %rcx
	cmove	%r9, %rdi
	testb	%al, %al
	je	.L693
.L661:
	cmpq	$4091, %rcx
	je	.L694
	movq	%rcx, %rdx
.L657:
	movb	%al, (%rsi,%rdx)
	cmpb	$46, %al
	jne	.L695
	movzbl	1(%r8,%rdx), %eax
	movq	%rdx, %rdi
	leaq	1(%rdx), %rcx
	testb	%al, %al
	jne	.L661
.L693:
	cmpq	$-1, %rdi
	je	.L696
	leaq	1(%rdi), %r9
	leaq	2(%rdi), %r8
	leaq	3(%rdi), %rax
	leaq	4(%rdi), %rdx
.L658:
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
.L663:
	movq	%r8, %rax
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r12
	cmpq	$-4, %rax
	je	.L663
	testq	%rax, %rax
	js	.L697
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
	js	.L666
	movq	%r8, %rax
	movq	%r14, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L666
	testq	%r13, %r13
	je	.L698
	cmpq	$1073741824, %r13
	jg	.L699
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
	jnb	.L700
	movq	%rax, 32976(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.L670
	movq	32984(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%r13d, %r13d
	testq	%rdx, %rdx
	jne	.L671
	jmp	.L672
	.p2align 4,,10
	.p2align 3
.L702:
	movq	32976(%rbp), %rsi
.L671:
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
	je	.L673
	testq	%rax, %rax
	jle	.L701
	addq	%rax, %r8
.L673:
	movq	32984(%rbp), %rdx
	cmpq	%rdx, %r8
	jb	.L702
.L672:
	testl	%ebx, %ebx
	jne	.L703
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
.L698:
	movl	$3, %eax
	movq	%r13, %rsi
	movq	%r13, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	xorl	%eax, %eax
.L656:
	addq	$4096, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L696:
	leaq	2(%rdx), %r9
	leaq	3(%rdx), %r8
	movq	%rcx, %rdi
	leaq	4(%rdx), %rax
	addq	$5, %rdx
	jmp	.L658
	.p2align 4,,10
	.p2align 3
.L700:
	movq	$0, 32976(%rbp)
.L670:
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
	jmp	.L656
	.p2align 4,,10
	.p2align 3
.L666:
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
.L694:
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
.L701:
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
.L697:
	movq	%rax, %rdx
	movl	$.LC3, %esi
	movq	%rbp, %rdi
	call	ferr
	movl	$7, %eax
	jmp	.L656
.L703:
	movq	%r12, 33016(%rbp)
	xorl	%eax, %eax
	movb	$1, 33024(%rbp)
	jmp	.L656
.L692:
	movl	$4, %edx
	movl	$3, %eax
	movl	$2, %r8d
	xorl	%edi, %edi
	movl	$1, %r9d
	jmp	.L658
.L699:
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
	jmp	.L656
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
	je	.L712
	movabsq	$4503599627370495, %rax
	andq	40(%rsp), %rax
	movq	%rdi, %rbx
	movq	%rax, 8(%rsp)
	testq	%r9, %r9
	je	.L946
	btsq	$52, 8(%rsp)
	movq	8(%rsp), %rax
	movl	$2, %edi
	leal	-1075(%r9), %r15d
	subl	$735, %r9d
	movl	%eax, %ecx
	movl	%r9d, %r10d
	shrq	$32, %rax
.L710:
	movl	%ecx, 48(%rsp)
	movl	$340, %esi
	xorl	%r8d, %r8d
	movl	%eax, 52(%rsp)
	movl	%edi, 336(%rsp)
	.p2align 4,,10
	.p2align 3
.L715:
	leal	-1(%rdi), %eax
	leaq	48(%rsp), %rdx
	leaq	52(%rsp,%rax,4), %r11
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L716:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%r11, %rdx
	jne	.L716
	testq	%rax, %rax
	je	.L717
	movl	%edi, %edx
	movl	$1, %r8d
	addl	$1, %edi
	movl	%eax, 48(%rsp,%rdx,4)
.L717:
	subl	$1, %esi
	jne	.L715
	testb	%r8b, %r8b
	je	.L719
	movl	%edi, 336(%rsp)
.L719:
	movl	%r10d, %esi
	testl	%r9d, %r9d
	js	.L720
	leaq	48(%rsp), %rdi
	call	bn_shl
	movl	336(%rsp), %eax
.L721:
	xorl	%ebp, %ebp
	jmp	.L725
	.p2align 4,,10
	.p2align 3
.L726:
	cmpq	$80, %rbp
	je	.L947
	leaq	48(%rsp), %rdi
	call	bn_divmod_1e9
	movl	%eax, 1264(%rsp,%rbp,4)
	movl	336(%rsp), %eax
	addq	$1, %rbp
.L725:
	movl	%ebp, %r8d
	cmpl	$1, %eax
	jne	.L726
	movl	48(%rsp), %r9d
	testl	%r9d, %r9d
	jne	.L726
	testl	%ebp, %ebp
	jne	.L948
	movl	16(%rsp), %eax
	testl	%eax, %eax
	je	.L711
	addl	$2, %eax
	cmpl	%eax, 36(%rsp)
	jnb	.L949
.L712:
	xorl	%eax, %eax
.L704:
	addq	$2312, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L946:
	testq	%rax, %rax
	jne	.L950
	movl	16(%rsp), %eax
	testl	%eax, %eax
	je	.L711
	addl	$2, %eax
	cmpl	%eax, 36(%rsp)
	jb	.L712
	movl	$11824, %ecx
	leaq	2(%rdi), %rdx
	movw	%cx, (%rdi)
	movl	16(%rsp), %edi
	leal	-1(%rdi), %ecx
	leaq	3(%rbx,%rcx), %rcx
.L714:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.L714
	jmp	.L704
.L711:
	movl	36(%rsp), %r10d
	testl	%r10d, %r10d
	je	.L712
	movb	$48, (%rbx)
	movl	$1, %eax
	jmp	.L704
.L950:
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
	jmp	.L710
.L720:
	negl	%esi
	leaq	48(%rsp), %rdi
	call	bn_shr_round
	movl	%eax, %r8d
	movl	336(%rsp), %eax
	cmpl	$1, %r8d
	jbe	.L721
	testl	%eax, %eax
	je	.L820
	leal	-1(%rax), %edx
	movq	%rdi, %rsi
	leaq	52(%rsp,%rdx,4), %rdi
	movl	$1, %edx
.L724:
	movl	(%rsi), %ecx
	addq	$4, %rsi
	addq	%rcx, %rdx
	movl	%edx, -4(%rsi)
	shrq	$32, %rdx
	cmpq	%rdi, %rsi
	jne	.L724
	testq	%rdx, %rdx
	je	.L721
	leal	1(%rax), %edx
.L723:
	movl	$1, 48(%rsp,%rax,4)
	movl	%edx, %eax
	movl	%edx, 336(%rsp)
	jmp	.L721
.L947:
	movl	$79, %r8d
.L729:
	movl	%r8d, %eax
	movl	$1, %ecx
	movl	$3435973837, %r9d
	movl	1264(%rsp,%rax,4), %esi
.L733:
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
	ja	.L733
	leaq	1584(%rsp), %r13
	leal	-1(%r12), %ecx
	leaq	1585(%rsp), %rax
	movq	%rcx, %r11
	leal	-1(%r12,%r13), %esi
	addq	%rax, %rcx
	movq	%r13, %rax
	jmp	.L735
.L951:
	movl	%esi, %edx
	subl	%eax, %edx
	movzbl	960(%rsp,%rdx), %edx
.L735:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L951
	testl	%r8d, %r8d
	je	.L736
	leaq	1264(%rsp), %r14
	leal	-1(%r8), %eax
	movl	$3435973837, %r10d
	leaq	(%r14,%rax,4), %rbp
.L738:
	movl	%r11d, %edi
	movl	0(%rbp), %edx
	addl	$9, %r11d
	movl	%r11d, %ecx
	.p2align 4,,10
	.p2align 3
.L737:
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
	jne	.L737
	leaq	-4(%rbp), %rax
	cmpq	%r14, %rbp
	je	.L952
	movq	%rax, %rbp
	jmp	.L738
.L952:
	leal	(%r8,%r8,8), %eax
	addl	%eax, %r12d
.L736:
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
.L740:
	leal	-1(%r8), %eax
	leaq	352(%rsp), %rcx
	leaq	356(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L741:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.L741
	testq	%rax, %rax
	je	.L742
	movl	%r8d, %edx
	movl	$1, %r9d
	addl	$1, %r8d
	movl	%eax, 352(%rsp,%rdx,4)
.L742:
	subl	$1, %edi
	jne	.L740
	testb	%r9b, %r9b
	je	.L744
	movl	%r8d, 640(%rsp)
.L744:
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
	je	.L745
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
.L746:
	leal	-1(%r11), %eax
	movq	%rdi, %rcx
	leaq	(%r8,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L747:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rsi, %rcx
	jne	.L747
	testq	%rax, %rax
	je	.L748
	movl	%r11d, %edx
	movl	%r9d, %ebp
	addl	$1, %r11d
	movl	%eax, 656(%rsp,%rdx,4)
.L748:
	subl	$1, %r10d
	jne	.L746
	testb	%bpl, %bpl
	je	.L750
	movl	%r11d, 944(%rsp)
.L750:
	leal	338(%r15), %esi
	call	bn_shl
.L751:
	leaq	960(%rsp), %r8
	cmpl	$1, %r12d
	je	.L788
	leal	1(%r12), %eax
	leaq	960(%rsp), %r8
	movq	%rbx, 24(%rsp)
	movl	$2, %r14d
	movl	%eax, 32(%rsp)
	leaq	1585(%rsp), %rbp
	movl	$1, %r15d
	movq	%r8, %rbx
.L784:
	movl	%r15d, 4(%rsp)
	movq	%r13, %rdx
	xorl	%esi, %esi
	.p2align 4,,10
	.p2align 3
.L758:
	movzbl	(%rdx), %eax
	leaq	(%rsi,%rsi,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rsi
	cmpq	%rdx, %rbp
	jne	.L758
	cmpb	$53, 0(%rbp)
	ja	.L759
	je	.L953
.L760:
	movl	32(%rsp), %r10d
	movq	%r10, %rcx
	subq	%r14, %rcx
	cmpq	$9, %rsi
	ja	.L954
.L762:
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
	je	.L766
	.p2align 4,,10
	.p2align 3
.L765:
	leal	-1(%rdi), %eax
	movq	%rbx, %rcx
	leaq	964(%rsp,%rax,4), %rsi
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
	movl	%edi, %edx
	movl	$1, %r11d
	addl	$1, %edi
	movl	%eax, 960(%rsp,%rdx,4)
.L768:
	addl	$1, %r9d
	cmpl	%r10d, %r9d
	jne	.L765
	testb	%r11b, %r11b
	je	.L766
	movl	%edi, 1248(%rsp)
.L766:
	movl	%r10d, %esi
	movq	%rbx, %rdi
	call	bn_shl
	movl	1248(%rsp), %esi
	cmpl	944(%rsp), %esi
	je	.L771
	jnb	.L772
	cmpl	640(%rsp), %esi
	jne	.L773
	movl	$-1, %ecx
	leal	-1(%rsi), %eax
	jmp	.L780
	.p2align 4,,10
	.p2align 3
.L783:
	movl	%eax, %edx
	subl	$1, %eax
	movl	352(%rsp,%rdx,4), %edi
	cmpl	%edi, 960(%rsp,%rdx,4)
	jne	.L955
.L780:
	cmpl	$-1, %eax
	jne	.L783
.L779:
	testb	$1, 8(%rsp)
	je	.L935
.L773:
	movl	%r14d, %eax
	addq	$1, %r15
	addq	$1, %r14
	addq	$1, %rbp
	cmpl	$17, %eax
	ja	.L936
	cmpl	%r12d, %eax
	jb	.L784
.L936:
	movq	%rbx, %r8
	movq	24(%rsp), %rbx
.L788:
	movl	$17, %eax
	cmpl	%eax, %r12d
	cmovbe	%r12d, %eax
	movl	%eax, 4(%rsp)
.L786:
	movl	4(%rsp), %edi
	xorl	%edx, %edx
	xorl	%esi, %esi
.L789:
	movzbl	0(%r13,%rdx), %eax
	leaq	(%rsi,%rsi,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rsi
	cmpl	%edx, %edi
	ja	.L789
	movl	4(%rsp), %eax
	cmpl	%r12d, %eax
	jnb	.L790
	cmpb	$53, 1584(%rsp,%rax)
	ja	.L791
	jne	.L790
	testb	$1, %sil
	jne	.L791
	movl	4(%rsp), %eax
	addl	$1, %eax
	cmpl	%r12d, %eax
	jb	.L792
	jmp	.L790
	.p2align 4,,10
	.p2align 3
.L956:
	addq	$1, %rax
	cmpl	%eax, %r12d
	jbe	.L790
.L792:
	cmpb	$48, 0(%r13,%rax)
	je	.L956
.L791:
	addq	$1, %rsi
.L790:
	movabsq	$-3689348814741910323, %r9
	xorl	%ecx, %ecx
.L793:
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
	ja	.L793
	cmpl	4(%rsp), %ecx
	jbe	.L794
	leal	-340(%r12), %eax
	xorl	%ecx, %ecx
	movl	%eax, 20(%rsp)
	testl	%edi, %edi
	je	.L798
	leal	-1(%rdi), %eax
	movl	%edi, %ecx
	movq	%rax, %rdx
	movzbl	960(%rsp,%rax), %eax
	movl	%edx, %edi
.L794:
	xorl	%edx, %edx
	jmp	.L796
.L957:
	movl	%edi, %eax
	subl	%edx, %eax
	movzbl	960(%rsp,%rax), %eax
.L796:
	movb	%al, 0(%r13,%rdx)
	addq	$1, %rdx
	cmpl	%ecx, %edx
	jb	.L957
	cmpl	$1, %ecx
	jbe	.L797
.L958:
	leal	-1(%rcx), %edx
	cmpb	$48, 1584(%rsp,%rdx)
	movq	%rdx, %rax
	jne	.L797
	movl	%eax, %ecx
.L798:
	cmpl	$1, %ecx
	ja	.L958
.L797:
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
	jle	.L959
	movl	%ecx, %esi
	cmpq	%rsi, %rax
	jge	.L803
	cmpb	$52, 1584(%rsp,%rax)
	movl	%eax, %ecx
	jbe	.L809
	leal	-1(%rax), %esi
	movq	%rsi, %rax
	addq	%r13, %rsi
	subl	%esi, %eax
	jmp	.L806
.L805:
	movb	$48, (%rsi)
	leaq	-1(%rsi), %r10
	cmpq	%rsi, %r13
	je	.L960
	movq	%r10, %rsi
.L806:
	movzbl	(%rsi), %r10d
	leal	(%rax,%rsi), %r11d
	cmpb	$57, %r10b
	je	.L805
	movl	%r11d, %eax
	addl	$1, %r10d
	movb	%r10b, 1584(%rsp,%rax)
	jmp	.L809
	.p2align 4,,10
	.p2align 3
.L771:
	leal	-1(%rsi), %eax
	movl	%eax, %edx
	jmp	.L776
	.p2align 4,,10
	.p2align 3
.L778:
	movl	%edx, %ecx
	subl	$1, %edx
	movl	656(%rsp,%rcx,4), %edi
	cmpl	%edi, 960(%rsp,%rcx,4)
	jne	.L961
.L776:
	cmpl	$-1, %edx
	jne	.L778
	xorl	%ecx, %ecx
	cmpl	%esi, 640(%rsp)
	je	.L780
	jmp	.L779
.L953:
	testb	$1, %sil
	jne	.L759
	cmpl	%r14d, %r12d
	jbe	.L760
	movq	%r14, %rax
	jmp	.L761
.L962:
	addq	$1, %rax
	cmpl	%eax, %r12d
	jbe	.L760
.L761:
	cmpb	$48, 0(%r13,%rax)
	je	.L962
.L759:
	addq	$1, %rsi
	jmp	.L760
.L954:
	movq	%rsi, %rdx
	movl	$1, %r9d
	.p2align 4,,10
	.p2align 3
.L763:
	movabsq	$-3689348814741910323, %rax
	movq	%rdx, %rdi
	addl	$1, %r9d
	mulq	%rdx
	shrq	$3, %rdx
	cmpq	$99, %rdi
	ja	.L763
	cmpl	%r9d, 4(%rsp)
	jnb	.L762
	movabsq	$-3689348814741910323, %rax
	movq	%r10, %rcx
	mulq	%rsi
	subq	%r15, %rcx
	movq	%rdx, %rsi
	shrq	$3, %rsi
	jmp	.L762
.L961:
	jnb	.L777
	movl	$-1, %ecx
	cmpl	640(%rsp), %esi
	je	.L780
	jmp	.L773
.L955:
	jnb	.L782
	cmpl	$1, %ecx
	je	.L935
.L782:
	testl	%ecx, %ecx
	jne	.L773
	jmp	.L779
.L772:
	cmpl	640(%rsp), %esi
	jne	.L944
	movl	$1, %ecx
	leal	-1(%rsi), %eax
	jmp	.L780
.L944:
	jnb	.L773
.L935:
	movq	%rbx, %r8
	movq	24(%rsp), %rbx
	jmp	.L786
.L777:
	cmpl	640(%rsp), %esi
	jne	.L944
	movl	$1, %ecx
	jmp	.L780
.L963:
	leal	-1(%rcx), %esi
	cmpb	$48, 1584(%rsp,%rsi)
	movq	%rsi, %rax
	jne	.L943
	movl	%eax, %ecx
.L809:
	cmpl	$1, %ecx
	jne	.L963
.L808:
	xorl	%eax, %eax
	movl	$0, %esi
	cmpb	$48, 1584(%rsp)
	movl	$1, %ecx
	cmovne	%r8, %rax
	cmove	%esi, %edx
	jmp	.L801
	.p2align 4,,10
	.p2align 3
.L745:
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
.L753:
	leal	-1(%r11), %eax
	movq	%rdi, %rcx
	leaq	(%r8,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L754:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.L754
	testq	%rax, %rax
	je	.L755
	movl	%r11d, %edx
	movl	$1, %r9d
	addl	$1, %r11d
	movl	%eax, 656(%rsp,%rdx,4)
.L755:
	subl	$1, %r10d
	jne	.L753
	testb	%r9b, %r9b
	je	.L757
	movl	%r11d, 944(%rsp)
.L757:
	movl	%ebp, %esi
	call	bn_shl
	jmp	.L751
.L803:
	cmpl	$1, %ecx
	je	.L808
.L943:
	movq	%r8, %rax
.L801:
	movl	20(%rsp), %r14d
	movl	$1, %r8d
	leal	1(%r14), %esi
	testl	%r14d, %r14d
	movslq	%esi, %rsi
	cmovs	%r8, %rsi
.L810:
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
	jg	.L712
	testl	%edx, %edx
	jne	.L964
	movq	%rbx, %rsi
	movl	$1, %eax
.L812:
	movl	20(%rsp), %edi
	testl	%edi, %edi
	js	.L813
	leal	1(%rdi), %eax
	xorl	%esi, %esi
	movslq	%eax, %r9
.L815:
	leal	(%rdx,%rsi), %edi
	movl	$48, %r8d
	cmpl	%ecx, %esi
	jnb	.L814
	movzbl	0(%r13,%rsi), %r8d
.L814:
	addq	$1, %rsi
	movb	%r8b, (%rbx,%rdi)
	cmpq	%rsi, %r9
	jne	.L815
	addl	%edx, %eax
.L816:
	movl	16(%rsp), %r10d
	testl	%r10d, %r10d
	je	.L704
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
	jmp	.L818
.L838:
	movl	%eax, %edx
.L818:
	movl	$48, %r8d
	testq	%rsi, %rsi
	js	.L817
	leal	(%r9,%rdx), %eax
	cmpl	%ecx, %eax
	jnb	.L817
	movzbl	0(%r13,%rsi), %r8d
.L817:
	leal	1(%rdx), %eax
	movb	%r8b, (%rbx,%rdx)
	addq	$1, %rsi
	cmpl	%r10d, %eax
	jne	.L838
	movl	16(%rsp), %eax
	addl	%edi, %eax
	jmp	.L704
.L959:
	jne	.L800
	cmpb	$52, 1584(%rsp)
	jbe	.L800
	negl	%esi
	movb	$49, 1584(%rsp)
	movq	%r8, %rax
	movl	$1, %ecx
	movl	%esi, 20(%rsp)
	jmp	.L801
.L800:
	xorl	%edx, %edx
	xorl	%eax, %eax
	movl	$1, %esi
	movl	$1, %ecx
	movb	$48, 1584(%rsp)
	movl	$0, 20(%rsp)
	jmp	.L810
.L964:
	movb	$45, (%rbx)
	leaq	1(%rbx), %rsi
	movl	$2, %eax
	jmp	.L812
.L948:
	subl	$1, %r8d
	jmp	.L729
.L949:
	movl	16(%rsp), %edi
	movl	$11824, %edx
	movw	%dx, (%rbx)
	leaq	2(%rbx), %rdx
	leal	-1(%rdi), %ecx
	leaq	3(%rbx,%rcx), %rcx
.L732:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.L732
	jmp	.L704
.L813:
	movb	$48, (%rsi)
	jmp	.L816
.L820:
	movl	$1, %edx
	jmp	.L723
.L960:
	movb	$49, 1584(%rsp)
	movl	%r9d, 20(%rsp)
	jmp	.L809
	.size	hrdbf_fmt_harbour.part.0, .-hrdbf_fmt_harbour.part.0
	.p2align 4
	.type	ddec, @function
ddec:
	subq	$56, %rsp
	xorl	%r8d, %r8d
	movabsq	$-3689348814741910323, %r9
	.p2align 4,,10
	.p2align 3
.L966:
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
	jbe	.L976
	cmpl	$19, %r8d
	jbe	.L966
.L976:
	leaq	32800(%rdi), %r10
	leaq	32959(%rdi), %rsi
	.p2align 4,,10
	.p2align 3
.L974:
	movb	%cl, 14(%rsp)
	leal	-1(%r8), %r9d
	movq	%r10, %rax
	movb	$0, 15(%rsp)
	jmp	.L968
	.p2align 4,,10
	.p2align 3
.L970:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.L969
.L968:
	cmpb	$0, (%rax)
	jne	.L970
	leaq	14(%rsp), %rdx
	cmpq	%rsi, %rax
	jb	.L971
	jmp	.L969
	.p2align 4,,10
	.p2align 3
.L972:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %rdi
	cmpq	%rsi, %rax
	jnb	.L969
	movzbl	1(%rdx), %ecx
	movq	%rdi, %rdx
.L971:
	testb	%cl, %cl
	jne	.L972
.L969:
	movb	$0, (%rax)
	testl	%r9d, %r9d
	je	.L965
	leal	-2(%r8), %eax
	movl	%r9d, %r8d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.L974
.L965:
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
.L984:
	movl	%r8d, %eax
	movzbl	(%rsi,%rax), %ecx
	testb	%cl, %cl
	je	.L983
	leal	-32(%rcx), %eax
	cmpb	$95, %al
	leaq	32800(%rdi), %rax
	cmovnb	%r9d, %ecx
	jmp	.L986
	.p2align 4,,10
	.p2align 3
.L988:
	addq	$1, %rax
	cmpq	%rax, %rdx
	jbe	.L987
.L986:
	cmpb	$0, (%rax)
	jne	.L988
	cmpq	%rdx, %rax
	jnb	.L987
	movb	%cl, (%rax)
	addq	$1, %rax
.L987:
	addl	$1, %r8d
	movb	$0, (%rax)
	cmpl	$11, %r8d
	jne	.L984
.L983:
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
.L993:
	movq	%r8, %rax
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L993
	movq	%rax, %rbx
	testq	%rax, %rax
	js	.L1050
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
	js	.L996
	leaq	-2048(%rax), %rax
	cmpq	$67106816, %rax
	ja	.L1054
	cmpl	$1, %r12d
	movq	%r13, %rax
	sbbq	%rcx, %rcx
	cqto
	andl	$512, %ecx
	addq	$512, %rcx
	idivq	%rcx
	movq	%rdx, %r15
	testq	%rdx, %rdx
	jne	.L1001
	movq	%r8, %rax
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1002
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
	jb	.L1003
	movq	$0, 32(%rbp)
.L1004:
	movq	$0, 48(%rbp)
	jmp	.L1047
	.p2align 4,,10
	.p2align 3
.L1054:
	movl	$3, %eax
	movq	%rsi, %rdx
.L1053:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$1, %r8d
	testq	%rax, %rax
	js	.L1048
.L999:
	movq	32(%rbp), %r10
	movq	$0, 0(%rbp)
	movq	$0, 8(%rbp)
	movq	$0, 16(%rbp)
	movq	$0, 24(%rbp)
	testq	%r10, %r10
	je	.L1021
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
	js	.L1022
	movq	40(%rbp), %rdi
	movq	$0, 32(%rbp)
	movq	$0, 48(%rbp)
	testq	%rdi, %rdi
	je	.L992
	movq	56(%rbp), %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1050
.L1049:
	movq	$0, 40(%rbp)
	movq	$0, 56(%rbp)
.L992:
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
.L1022:
	movq	40(%rbp), %rdi
	testq	%rdi, %rdi
	je	.L1050
	movq	56(%rbp), %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1050
	movq	$0, 40(%rbp)
	movq	$0, 56(%rbp)
.L1050:
	movl	$7, %r8d
	jmp	.L992
	.p2align 4,,10
	.p2align 3
.L996:
	movl	$3, %eax
	movq	%rsi, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %r8d
	jmp	.L999
.L1002:
	movl	$3, %eax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %r8d
	jmp	.L999
.L1008:
	movl	$3, %eax
	movq	%r9, %rsi
	movq	%r9, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L1048:
	movl	$7, %r8d
	jmp	.L999
	.p2align 4,,10
	.p2align 3
.L1021:
	movq	40(%rbp), %rdi
	testq	%rdi, %rdi
	je	.L992
	movq	56(%rbp), %rsi
	movl	$11, %eax
	movq	%r10, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L1049
	jmp	.L1050
	.p2align 4,,10
	.p2align 3
.L1001:
	movl	$3, %eax
	movq	%rsi, %rdx
	jmp	.L1053
	.p2align 4,,10
	.p2align 3
.L1003:
	movq	%rax, 32(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.L1004
	movq	48(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	movq	%rbx, %rdi
	testq	%rdx, %rdx
	jne	.L1005
	jmp	.L1006
	.p2align 4,,10
	.p2align 3
.L1055:
	movq	32(%rbp), %rsi
.L1005:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L1007
	testq	%rax, %rax
	jle	.L1008
	addq	%rax, %r8
.L1007:
	movq	48(%rbp), %rdx
	cmpq	%r8, %rdx
	ja	.L1055
	movq	%rdi, %rbx
.L1006:
	leaq	31(%rsp), %rsi
	xorl	%r8d, %r8d
	movl	$1, %edx
	movq	%rbx, %rdi
	.p2align 4,,10
	.p2align 3
.L1009:
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L1009
	movq	%rdi, %rbx
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.L1010
	cmpl	$1, %r12d
	movl	16(%r14), %esi
	movq	48(%rbp), %rax
	sbbq	%rcx, %rcx
	andl	$512, %ecx
	leaq	0(,%rsi,8), %r15
	addq	$512, %rcx
	cmpq	$8388608, %rsi
	ja	.L1012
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
	jb	.L1013
	movq	$0, 40(%rbp)
.L1014:
	movq	$0, 56(%rbp)
.L1047:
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
	jns	.L999
	jmp	.L1048
.L1012:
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
	jns	.L999
	jmp	.L1048
.L1010:
	movl	$3, %eax
	movq	%r8, %rsi
	movq	%r8, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$7, %r8d
	jmp	.L999
.L1013:
	movq	%rax, 40(%rbp)
	testq	%rax, %rax
	je	.L1014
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
	je	.L1018
	cmpl	$5, %r8d
	jne	.L1053
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$3, %r8d
	testq	%rax, %rax
	jns	.L999
	jmp	.L1048
	.p2align 4,,10
	.p2align 3
.L1018:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L992
	jmp	.L1048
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
	jmp	.L1057
	.p2align 4,,10
	.p2align 3
.L1059:
	addq	$1, %rdx
	cmpq	%rdi, %rdx
	jnb	.L1058
.L1057:
	cmpb	$0, (%rdx)
	jne	.L1059
	leaq	14(%rsp), %r8
	cmpq	%rdi, %rdx
	jb	.L1060
	jmp	.L1058
	.p2align 4,,10
	.p2align 3
.L1062:
	movb	%cl, (%rdx)
	addq	$1, %rdx
	leaq	1(%r8), %r9
	cmpq	%rdi, %rdx
	jnb	.L1058
	movzbl	1(%r8), %ecx
	movq	%r9, %r8
.L1060:
	testb	%cl, %cl
	jne	.L1062
.L1058:
	andl	$15, %esi
	movb	$0, (%rdx)
	movzbl	.LC8(%rsi), %edx
	movb	%dl, 14(%rsp)
	jmp	.L1064
	.p2align 4,,10
	.p2align 3
.L1066:
	addq	$1, %rax
	cmpq	%rdi, %rax
	jnb	.L1065
.L1064:
	cmpb	$0, (%rax)
	jne	.L1066
	leaq	14(%rsp), %rdx
	cmpq	%rdi, %rax
	jb	.L1067
	jmp	.L1065
	.p2align 4,,10
	.p2align 3
.L1068:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rdi, %rax
	jnb	.L1065
.L1067:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.L1068
.L1065:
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
	je	.L1077
	movl	16(%rdi), %eax
	movq	$1, 24(%rdi)
	testl	%eax, %eax
	sete	%al
	movb	%al, 39(%rdi)
	movb	%al, 38(%rdi)
	xorl	%eax, %eax
.L1077:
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
	je	.L1080
	xorl	%r8d, %r8d
	testq	%rsi, %rsi
	je	.L1080
	movb	$0, 38(%rdi)
	movq	24(%rdi), %rdx
	jle	.L1082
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
.L1084:
	movl	$1, %edx
	testl	%edi, %edi
	jne	.L1094
	movb	%dl, 39(%rax)
	xorl	%r8d, %r8d
.L1080:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1082:
	movq	%rsi, %rcx
	negq	%rcx
	cmpq	%rcx, %rdx
	ja	.L1085
	xorl	%edx, %edx
	movq	$1, 24(%rdi)
	xorl	%r8d, %r8d
	movb	$1, 38(%rdi)
	movb	%dl, 39(%rax)
	jmp	.L1080
	.p2align 4,,10
	.p2align 3
.L1094:
	cmpq	%rdi, 24(%rax)
	seta	%dl
	xorl	%r8d, %r8d
	movb	%dl, 39(%rax)
	jmp	.L1080
	.p2align 4,,10
	.p2align 3
.L1085:
	addq	%rsi, %rdx
	movq	%rdx, 24(%rdi)
	movl	16(%rdi), %edi
	jmp	.L1084
	.size	hrdbf_skip, .-hrdbf_skip
	.p2align 4
	.globl	hrdbf_get
	.type	hrdbf_get, @function
hrdbf_get:
	endbr64
	movl	$85, %eax
	movb	$0, 28(%rdx)
	movl	$6, %r8d
	movw	%ax, (%rdx)
	movb	$0, 2(%rdx)
	movq	$0, 8(%rdx)
	movq	$0, 16(%rdx)
	movl	$0, 24(%rdx)
	movq	$0, 32(%rdx)
	cmpb	$0, 40(%rdi)
	je	.L1194
	testl	%esi, %esi
	je	.L1195
	movq	%rdx, %rcx
	movzwl	36(%rdi), %edx
	movq	%rdi, %rax
	cmpl	%esi, %edx
	jb	.L1195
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
	ja	.L1195
	movzwl	34(%rax), %r10d
	subq	$1, %rdx
	movzwl	78(%rsi), %esi
	imulq	%r10, %rdx
	movzwl	32(%rax), %r10d
	addq	%r10, %rsi
	addq	%rsi, %rdx
	addq	(%rax), %rdx
	cmpb	$67, %dil
	je	.L1198
	movl	%edi, %esi
	andl	$-9, %esi
	cmpb	$70, %sil
	je	.L1199
	movzbl	(%rdx), %esi
	cmpb	$77, %dil
	je	.L1200
	cmpb	$68, %dil
	je	.L1201
	movl	%esi, %eax
	andl	$-33, %eax
	cmpb	$84, %al
	je	.L1128
	cmpb	$89, %al
	je	.L1128
	movl	%esi, %eax
	andl	$-9, %eax
	cmpb	$102, %al
	je	.L1195
	subl	$32, %esi
	movl	$5, %r8d
	cmpb	$46, %sil
	ja	.L1194
	movabsq	$-70645769568258, %rax
	btq	%rsi, %rax
	jc	.L1194
	.p2align 4,,10
	.p2align 3
.L1195:
	xorl	%r8d, %r8d
.L1194:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1128:
	movb	$1, 28(%rcx)
	xorl	%r8d, %r8d
	jmp	.L1194
	.p2align 4,,10
	.p2align 3
.L1198:
	movq	%rdx, 8(%rcx)
	xorl	%r8d, %r8d
	jmp	.L1194
	.p2align 4,,10
	.p2align 3
.L1199:
	movzbl	%r9b, %esi
	testl	%esi, %esi
	je	.L1195
	movq	%rdx, %rdi
	xorl	%eax, %eax
	jmp	.L1100
	.p2align 4,,10
	.p2align 3
.L1101:
	addl	$1, %eax
	addq	$1, %rdi
	cmpl	%eax, %esi
	je	.L1195
.L1100:
	movzbl	(%rdi), %r9d
	cmpb	$32, %r9b
	je	.L1101
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	jmp	.L1103
	.p2align 4,,10
	.p2align 3
.L1134:
	movl	%edi, %esi
.L1103:
	cmpl	%eax, %esi
	jbe	.L1102
	leal	-1(%rsi), %r10d
	cmpb	$32, (%rdx,%r10)
	movq	%r10, %rdi
	je	.L1134
	leal	-43(%r9), %r10d
	andl	$253, %r10d
	je	.L1131
	movabsq	$9223372036854775807, %rbx
	xorl	%ebp, %ebp
.L1132:
	movl	%eax, %esi
	subl	%eax, %edi
	xorl	%r12d, %r12d
	xorl	%r10d, %r10d
	leaq	1(%rdx,%rsi), %rax
	leaq	(%rdx,%rsi), %r9
	xorl	%r11d, %r11d
	xorl	%edx, %edx
	movabsq	$-3689348814741910323, %r13
	addq	%rax, %rdi
	jmp	.L1108
	.p2align 4,,10
	.p2align 3
.L1203:
	testl	%r11d, %r11d
	jne	.L1157
	movl	$1, %r11d
.L1106:
	addq	$1, %r9
	cmpq	%r9, %rdi
	je	.L1202
.L1108:
	movzbl	(%r9), %eax
	movq	%rax, %rsi
	cmpb	$46, %al
	je	.L1203
.L1157:
	subl	$48, %eax
	cmpl	$9, %eax
	ja	.L1142
	movl	%eax, %r14d
	movq	%rbx, %rdx
	subq	%r14, %rdx
	movq	%rdx, %rax
	mulq	%r13
	shrq	$3, %rdx
	cmpq	%r10, %rdx
	jb	.L1145
	leaq	(%r10,%r10,4), %rax
	movl	$1, %edx
	leaq	-48(%rsi,%rax,2), %r10
	testl	%r11d, %r11d
	je	.L1106
	addl	$1, %r12d
	movl	%r11d, %edx
	jmp	.L1106
	.p2align 4,,10
	.p2align 3
.L1200:
	xorl	%r8d, %r8d
	.p2align 4,,10
	.p2align 3
.L1115:
	movzbl	(%rdx,%r8), %esi
	movl	%r8d, %edi
	cmpb	$32, %sil
	jne	.L1204
	addq	$1, %r8
	cmpq	$10, %r8
	jne	.L1115
	jmp	.L1195
	.p2align 4,,10
	.p2align 3
.L1201:
	leaq	8(%rdx), %rsi
	movq	%rdx, %rax
	.p2align 4,,10
	.p2align 3
.L1125:
	cmpb	$32, (%rax)
	jne	.L1150
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.L1125
	jmp	.L1195
.L1102:
	je	.L1097
	movabsq	$9223372036854775807, %rbx
	movl	%eax, %edi
	xorl	%ebp, %ebp
	movzbl	(%rdx,%rdi), %r9d
	leal	-43(%r9), %edi
	andl	$253, %edi
	jne	.L1105
.L1131:
	movabsq	$-9223372036854775808, %rbx
	xorl	%ebp, %ebp
	addl	$1, %eax
	movabsq	$9223372036854775807, %rdi
	cmpb	$45, %r9b
	cmovne	%rdi, %rbx
	sete	%bpl
.L1105:
	cmpl	%eax, %esi
	jbe	.L1142
	leal	-1(%rsi), %edi
	jmp	.L1132
	.p2align 4,,10
	.p2align 3
.L1202:
	testl	%edx, %edx
	je	.L1142
	movzbl	%r8b, %esi
	movl	$5, %r8d
	cmpl	%r12d, %esi
	jb	.L1095
	leal	1(%r12), %eax
	jbe	.L1109
	movabsq	$922337203685477580, %rdi
	cmpq	%rdi, %r10
	jbe	.L1110
	jmp	.L1145
	.p2align 4,,10
	.p2align 3
.L1111:
	cmpq	%rdi, %r10
	ja	.L1145
.L1110:
	leaq	(%r10,%r10,4), %r10
	movl	%eax, %edx
	addl	$1, %eax
	addq	%r10, %r10
	cmpl	%edx, %esi
	jne	.L1111
	testl	%ebp, %ebp
	jne	.L1130
.L1113:
	movq	%r10, %rax
.L1114:
	movq	%rax, 16(%rcx)
	xorl	%r8d, %r8d
.L1095:
	popq	%rbx
	movl	%r8d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L1145:
	movl	$4, %r8d
	jmp	.L1095
.L1097:
	xorl	%r8d, %r8d
	jmp	.L1095
	.p2align 4,,10
	.p2align 3
.L1142:
	movl	$5, %r8d
	jmp	.L1095
.L1150:
	xorl	%edi, %edi
	.p2align 4,,10
	.p2align 3
.L1124:
	movzbl	(%rdx), %eax
	leal	-48(%rax), %r8d
	cmpb	$9, %r8b
	ja	.L1151
	leal	(%rdi,%rdi,4), %edi
	addq	$1, %rdx
	leal	-48(%rax,%rdi,2), %edi
	cmpq	%rdx, %rsi
	jne	.L1124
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
	cmpl	$9999, %edi
	jbe	.L1194
	cmpl	$11, %edx
	ja	.L1194
	testl	%r9d, %r9d
	je	.L1194
	movzbl	days.1(%rdx), %r10d
	cmpl	$2, %eax
	je	.L1205
.L1126:
	movl	$5, %r8d
	cmpl	%r10d, %r9d
	ja	.L1194
	movl	%edi, 24(%rcx)
	xorl	%r8d, %r8d
	jmp	.L1194
.L1204:
	xorl	%r8d, %r8d
	jmp	.L1119
	.p2align 4,,10
	.p2align 3
.L1206:
	subl	$48, %esi
	leaq	(%r8,%r8,4), %r8
	addl	$1, %edi
	movslq	%esi, %rsi
	leaq	(%rsi,%r8,2), %r8
	cmpl	$10, %edi
	je	.L1118
	movl	%edi, %esi
	movzbl	(%rdx,%rsi), %esi
.L1119:
	leal	-48(%rsi), %r9d
	cmpb	$9, %r9b
	jbe	.L1206
.L1151:
	movl	$5, %r8d
	jmp	.L1194
.L1118:
	testq	%r8, %r8
	je	.L1195
	movq	56(%rax), %rdx
	movq	%rdx, %rsi
	shrq	$9, %rsi
	cmpq	%rsi, %r8
	ja	.L1195
	salq	$9, %r8
	cmpq	%r8, %rdx
	jbe	.L1195
	movq	48(%rax), %rsi
	movq	%r8, %rax
	.p2align 4,,10
	.p2align 3
.L1120:
	cmpb	$26, (%rsi,%rax)
	je	.L1121
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L1120
.L1121:
	addq	%r8, %rsi
	subq	%r8, %rax
	xorl	%r8d, %r8d
	movq	%rsi, 8(%rcx)
	movq	%rax, 32(%rcx)
	jmp	.L1194
.L1205:
	movl	$3518437209, %eax
	imulq	%rax, %rsi
	shrq	$45, %rsi
	testb	$3, %sil
	jne	.L1126
	movl	$100, %r8d
	movl	%esi, %eax
	xorl	%edx, %edx
	divl	%r8d
	testl	%edx, %edx
	jne	.L1127
	movl	$400, %r8d
	movl	%esi, %eax
	xorl	%edx, %edx
	divl	%r8d
	testl	%edx, %edx
	jne	.L1126
.L1127:
	addl	$1, %r10d
	jmp	.L1126
.L1109:
	testl	%ebp, %ebp
	je	.L1113
	movl	$1, %edx
	movq	%r10, %rax
	salq	$63, %rdx
	cmpq	%rdx, %r10
	je	.L1114
.L1130:
	movq	%r10, %rax
	negq	%rax
	jmp	.L1114
	.size	hrdbf_get, .-hrdbf_get
	.p2align 4
	.globl	hrdbf_deleted
	.type	hrdbf_deleted, @function
hrdbf_deleted:
	endbr64
	cmpb	$0, 40(%rdi)
	movl	$6, %eax
	je	.L1207
	movq	24(%rdi), %rax
	movl	16(%rdi), %ecx
	xorl	%edx, %edx
	cmpq	%rcx, %rax
	ja	.L1209
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	(%rdi), %rax
	cmpb	$42, (%rax,%rdx)
	sete	%dl
.L1209:
	movb	%dl, (%rsi)
	xorl	%eax, %eax
.L1207:
	ret
	.size	hrdbf_deleted, .-hrdbf_deleted
	.section	.rodata.str1.8
	.align 8
.LC9:
	.string	"' numeric content overflows int64"
	.align 8
.LC10:
	.string	"' content is not valid for its type"
	.align 8
.LC11:
	.string	"file has fewer than the 33 header bytes"
	.section	.rodata.str1.1
.LC12:
	.string	"version byte 0x"
	.section	.rodata.str1.8
	.align 8
.LC13:
	.string	" is not 0x03 (dBASE III table without memo; 0x83/0xF5 carry a memo file)"
	.section	.rodata.str1.1
.LC14:
	.string	"implausible header length "
.LC15:
	.string	" or record length "
.LC16:
	.string	" for file size "
.LC17:
	.string	"field descriptor "
	.section	.rodata.str1.8
	.align 8
.LC18:
	.string	" truncated before end of header"
	.align 8
.LC19:
	.string	"more than 2046 field descriptors"
	.section	.rodata.str1.1
.LC20:
	.string	" has an empty name"
.LC21:
	.string	"field '"
.LC22:
	.string	"' has zero width"
.LC23:
	.string	"C field '"
.LC24:
	.string	"' declares decimals"
.LC25:
	.string	"N field '"
.LC26:
	.string	"' width "
.LC27:
	.string	" / decimals "
.LC28:
	.string	" outside supported range"
.LC29:
	.string	"F field '"
.LC30:
	.string	"L field '"
	.section	.rodata.str1.8
	.align 8
.LC31:
	.string	"' width must be 1 with no decimals"
	.section	.rodata.str1.1
.LC32:
	.string	"D field '"
	.section	.rodata.str1.8
	.align 8
.LC33:
	.string	"' width must be 8 with no decimals"
	.section	.rodata.str1.1
.LC34:
	.string	"M field '"
	.section	.rodata.str1.8
	.align 8
.LC35:
	.string	"' width must be 10 with no decimals"
	.section	.rodata.str1.1
.LC36:
	.string	"' has unsupported type '"
.LC37:
	.string	"' (only C/N/D/L/F, no memo)"
	.section	.rodata.str1.8
	.align 8
.LC38:
	.string	"field widths exceed the 65535 record limit"
	.align 8
.LC39:
	.string	"field descriptors not terminated by 0x0D"
	.section	.rodata.str1.1
.LC40:
	.string	"table declares no fields"
	.section	.rodata.str1.8
	.align 8
.LC41:
	.string	"field widths plus delete flag sum to "
	.section	.rodata.str1.1
.LC42:
	.string	" but header record length is "
	.section	.rodata.str1.8
	.align 8
.LC43:
	.string	"nonzero byte between field descriptors and header end"
	.section	.rodata.str1.1
.LC44:
	.string	"header record count "
.LC45:
	.string	" exceeds the "
.LC46:
	.string	" records physically present"
	.section	.rodata.str1.8
	.align 8
.LC47:
	.string	"unexpected trailing bytes after the last record (no 0x1A terminator)"
	.section	.rodata.str1.1
.LC48:
	.string	"record "
.LC49:
	.string	" has delete flag 0x"
.LC50:
	.string	" (expected space or '*')"
.LC51:
	.string	" field '"
	.section	.rodata.str1.8
	.align 8
.LC52:
	.string	" (logical byte must be T/F/Y/N/?/space)"
	.section	.rodata.str1.1
.LC53:
	.string	" inside a deleted record"
.LC54:
	.string	"duplicate field name '"
.LC55:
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
	subq	$136, %rsp
	movb	$0, 32800(%rdi)
	movq	%r8, 8(%rsp)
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
	jbe	.L1307
	movzbl	(%rsi), %eax
	movq	%rsi, %rbx
	movq	%rdx, %r12
	movq	%rcx, %r13
	cmpb	$3, %al
	je	.L1215
	testq	%rcx, %rcx
	je	.L1263
	cmpb	$-125, %al
	jne	.L1263
.L1215:
	movq	8(%rsp), %rax
	movq	%r13, hrdbf_open_tmp+48(%rip)
	movq	%rax, hrdbf_open_tmp+56(%rip)
	movzwl	8(%rbx), %r14d
	movw	%r14w, hrdbf_open_tmp+32(%rip)
	movzwl	10(%rbx), %edi
	movw	%di, hrdbf_open_tmp+34(%rip)
	movl	4(%rbx), %eax
	movw	%di, 44(%rsp)
	movl	%edi, 24(%rsp)
	movl	%eax, 40(%rsp)
	movl	%eax, hrdbf_open_tmp+16(%rip)
	cmpw	$32, %r14w
	jbe	.L1217
	movzwl	%r14w, %eax
	movq	%rax, 16(%rsp)
	cmpq	%r12, %rax
	ja	.L1217
	testl	%edi, %edi
	je	.L1217
	movq	16(%rsp), %rax
	movw	%r14w, 46(%rsp)
	movl	$1, %edi
	leaq	32(%rbx), %r9
	movq	%rbx, 48(%rsp)
	movl	%edi, %ebx
	subq	$32, %rax
	movq	%r12, 56(%rsp)
	andq	$-32, %rax
	addq	$32, %rax
	movq	%rax, 32(%rsp)
	movl	$32, %eax
	movq	%rax, %r12
.L1244:
	cmpb	$13, (%r9)
	je	.L1308
	cmpq	32(%rsp), %r12
	je	.L1309
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	cmpw	$2046, %ax
	je	.L1310
	leal	1(%rax), %ecx
	movzwl	%ax, %r8d
	movzwl	%ax, %r15d
	xorl	%eax, %eax
	movw	%cx, hrdbf_open_tmp+36(%rip)
	salq	$4, %r8
	.p2align 4,,10
	.p2align 3
.L1225:
	movzbl	(%r9,%rax), %edx
	movb	%dl, hrdbf_open_tmp+64(%r8,%rax)
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L1225
	movq	%r15, %rax
	salq	$4, %rax
	movzbl	hrdbf_open_tmp+64(%rax), %r11d
	testb	%r11b, %r11b
	je	.L1226
	movzwl	%cx, %eax
	cmpw	$1, %cx
	jbe	.L1227
	leal	-1(%rax), %r10d
	leaq	hrdbf_open_tmp+65(%r8), %r14
	xorl	%esi, %esi
	salq	$4, %r10
	leaq	hrdbf_open_tmp+75(%r8), %rdi
	.p2align 4,,10
	.p2align 3
.L1228:
	movq	%r14, %rax
	movl	%r11d, %edx
	jmp	.L1231
	.p2align 4,,10
	.p2align 3
.L1312:
	movzbl	(%rax), %edx
	addq	$1, %rax
.L1231:
	movq	%rax, %rcx
	subq	%r8, %rcx
	cmpb	%dl, -1(%rcx,%rsi)
	jne	.L1311
	cmpq	%rdi, %rax
	jne	.L1312
	movl	$.LC54, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC55, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1212
	.p2align 4,,10
	.p2align 3
.L1217:
	movl	$.LC14, %esi
	movq	%rbp, %rdi
	call	dset
	movzwl	hrdbf_open_tmp+32(%rip), %esi
	movq	%rbp, %rdi
	call	ddec
	movl	$.LC15, %esi
	movq	%rbp, %rdi
	call	dcat
	movzwl	hrdbf_open_tmp+34(%rip), %esi
	movq	%rbp, %rdi
	call	ddec
	movl	$.LC16, %esi
	movq	%rbp, %rdi
	call	dcat
	movq	%r12, %rsi
	movq	%rbp, %rdi
	call	ddec
	movl	$1, %eax
.L1212:
	addq	$136, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L1311:
	addq	$16, %rsi
	cmpq	%r10, %rsi
	jne	.L1228
.L1227:
	movq	%r15, %rax
	movzbl	11(%r9), %ecx
	salq	$4, %rax
	leaq	hrdbf_open_tmp+64(%rax), %rdx
	movb	%cl, 11(%rdx)
	movzbl	16(%r9), %eax
	movb	%al, 12(%rdx)
	movzbl	17(%r9), %esi
	movw	%bx, 14(%rdx)
	movb	%sil, 13(%rdx)
	testb	%al, %al
	je	.L1313
	cmpb	$67, %cl
	je	.L1314
	cmpb	$78, %cl
	je	.L1315
	cmpb	$70, %cl
	je	.L1316
	cmpb	$76, %cl
	je	.L1317
	cmpb	$68, %cl
	je	.L1318
	testq	%r13, %r13
	je	.L1241
	cmpb	$77, %cl
	jne	.L1241
	cmpw	$10, 12(%rdx)
	je	.L1234
	movl	$.LC34, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC35, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1212
	.p2align 4,,10
	.p2align 3
.L1307:
	movl	$.LC11, %esi
	call	dset
	movl	$1, %eax
	jmp	.L1212
.L1263:
	movl	$.LC12, %esi
	movq	%rbp, %rdi
	call	dset
	movzbl	(%rbx), %esi
	movq	%rbp, %rdi
	call	dhex
	movl	$.LC13, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	$2, %eax
	jmp	.L1212
.L1314:
	testb	%sil, %sil
	jne	.L1319
.L1234:
	addl	%eax, %ebx
	cmpl	$65535, %ebx
	ja	.L1320
	addq	$32, %r12
	addq	$32, %r9
	cmpq	%r12, 16(%rsp)
	ja	.L1244
	movl	$.LC39, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$1, %eax
	jmp	.L1212
.L1317:
	cmpw	$1, 12(%rdx)
	je	.L1234
	movl	$.LC30, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC31, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1212
	.p2align 4,,10
	.p2align 3
.L1315:
	cmpb	%sil, %al
	jbe	.L1264
	cmpb	$17, %sil
	jbe	.L1234
.L1264:
	movl	$.LC25, %esi
.L1306:
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC26, %esi
	call	dcat
	movq	%r15, %rax
	movq	%rbp, %rdi
	salq	$4, %rax
	movzbl	hrdbf_open_tmp+76(%rax), %esi
	leaq	hrdbf_open_tmp+64(%rax), %r11
	call	ddec
	movl	$.LC27, %esi
	movq	%rbp, %rdi
	call	dcat
	movzbl	13(%r11), %esi
	movq	%rbp, %rdi
	call	ddec
	movl	$.LC28, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	$4, %eax
	jmp	.L1212
	.p2align 4,,10
	.p2align 3
.L1316:
	cmpb	%sil, %al
	jbe	.L1265
	cmpb	$17, %sil
	jbe	.L1234
.L1265:
	movl	$.LC29, %esi
	jmp	.L1306
	.p2align 4,,10
	.p2align 3
.L1318:
	cmpw	$8, 12(%rdx)
	je	.L1234
	movl	$.LC32, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC33, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1212
	.p2align 4,,10
	.p2align 3
.L1226:
	movl	$.LC17, %esi
	movq	%rbp, %rdi
	call	dset
	movzwl	hrdbf_open_tmp+36(%rip), %esi
	movq	%rbp, %rdi
	call	ddec
	movl	$.LC20, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	$1, %eax
	jmp	.L1212
.L1309:
	movl	$.LC17, %esi
	movq	%rbp, %rdi
	call	dset
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	movq	%rbp, %rdi
	leaq	1(%rax), %rsi
	call	ddec
	movl	$.LC18, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	$1, %eax
	jmp	.L1212
.L1310:
	movl	$.LC19, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$4, %eax
	jmp	.L1212
.L1308:
	movzwl	hrdbf_open_tmp+36(%rip), %r10d
	movl	%ebx, %ecx
	movq	%r12, %rax
	movzwl	46(%rsp), %r14d
	movq	48(%rsp), %rbx
	movq	56(%rsp), %r12
	testw	%r10w, %r10w
	je	.L1321
	addq	$1, %rax
	cmpl	%ecx, 24(%rsp)
	je	.L1246
	jmp	.L1322
	.p2align 4,,10
	.p2align 3
.L1247:
	addq	$1, %rax
	cmpb	$0, -1(%rbx,%rax)
	jne	.L1323
.L1246:
	cmpq	%rax, 16(%rsp)
	ja	.L1247
	movl	%ecx, %r11d
	movq	%r12, %rax
	xorl	%edx, %edx
	subq	16(%rsp), %rax
	divq	%r11
	movl	40(%rsp), %r9d
	cmpq	%rax, %r9
	ja	.L1324
	movq	%r9, %rax
	imulq	%r11, %rax
	addq	16(%rsp), %rax
	cmpq	%rax, %r12
	je	.L1249
	movq	%r12, %rdx
	subq	%rax, %rdx
	cmpq	$1, %rdx
	jne	.L1250
	cmpb	$26, (%rbx,%rax)
	je	.L1249
.L1250:
	movl	$.LC47, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$1, %eax
	jmp	.L1212
.L1313:
	movl	$.LC21, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC22, %esi
	call	dcat
	movl	$1, %eax
	jmp	.L1212
.L1320:
	movl	$.LC38, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$4, %eax
	jmp	.L1212
.L1319:
	movl	$.LC23, %esi
	movq	%rbp, %rdi
	call	dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call	dname
	movl	$.LC24, %esi
	call	dcat
	movl	$3, %eax
	jmp	.L1212
.L1322:
	movl	$.LC41, %esi
	movq	%rbp, %rdi
	call	dset
	movl	%ecx, %esi
	movq	%rbp, %rdi
	call	ddec
	movl	$.LC42, %esi
	movq	%rbp, %rdi
	call	dcat
	movzwl	hrdbf_open_tmp+34(%rip), %esi
	movq	%rbp, %rdi
	call	ddec
	movl	$1, %eax
	jmp	.L1212
.L1321:
	movl	$.LC40, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$1, %eax
	jmp	.L1212
.L1323:
	movl	$.LC43, %esi
	movq	%rbp, %rdi
	call	dset
	movl	$1, %eax
	jmp	.L1212
.L1324:
	movl	$.LC44, %esi
	movq	%rbp, %rdi
	call	dset
	movl	hrdbf_open_tmp+16(%rip), %esi
	movq	%rbp, %rdi
	call	ddec
	movl	$.LC45, %esi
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
	movl	$.LC46, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	$1, %eax
	jmp	.L1212
.L1249:
	movq	16(%rsp), %rax
	cmpl	$0, 40(%rsp)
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
	je	.L1259
	movb	%cl, 46(%rsp)
	movl	%r14d, %r15d
	xchgq	%r11, %r13
	movl	%r10d, %r14d
	movq	%r12, %r10
	movq	%r9, %r12
	movq	%rbx, %r9
	movq	%r8, %rbx
	movq	%rbp, %r8
.L1258:
	movq	24(%rsp), %rax
	addq	$1, %rbx
	movzbl	(%rax), %eax
	movb	%al, 16(%rsp)
	cmpb	$32, %al
	je	.L1253
	cmpb	$42, %al
	jne	.L1325
.L1253:
	movl	$1, %esi
	movq	%rbx, hrdbf_open_tmp+24(%rip)
	movq	%rbx, %rbp
	movl	%esi, %ebx
	jmp	.L1257
.L1254:
	addl	$1, %ebx
	cmpl	%ebx, 32(%rsp)
	jb	.L1326
.L1257:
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
	je	.L1254
	xchgq	%rbp, %r8
	movl	$.LC48, %esi
	movl	%eax, 8(%rsp)
	movq	%rbp, %rdi
	call	dset
	movq	%r8, %rsi
	movq	%rbp, %rdi
	call	ddec
	movl	$.LC51, %esi
	movq	%rbp, %rdi
	leal	-1(%rbx), %r10d
	call	dcat
	leal	3(%rbx), %esi
	movq	%rbp, %rdi
	salq	$4, %rsi
	addq	$hrdbf_open_tmp, %rsi
	call	dname
	movl	8(%rsp), %eax
	movl	$.LC10, %edx
	movl	$.LC9, %esi
	cmpl	$4, %eax
	cmovne	%rdx, %rsi
	call	dcat
	movl	%r10d, %edx
	movl	8(%rsp), %eax
	salq	$4, %rdx
	cmpb	$76, hrdbf_open_tmp+75(%rdx)
	je	.L1327
.L1256:
	cmpb	$42, 16(%rsp)
	jne	.L1212
	movl	$.LC53, %esi
	movq	%rbp, %rdi
	movl	%eax, 8(%rsp)
	call	dcat
	movl	8(%rsp), %eax
	jmp	.L1212
.L1326:
	addq	%r13, 24(%rsp)
	movq	%rbp, %rbx
	cmpq	%rbp, %r12
	jne	.L1258
	movzbl	46(%rsp), %ecx
	movq	%r10, %r12
	movq	%r8, %rbp
	movl	%r14d, %r10d
	movq	%r9, %rbx
	movl	%r15d, %r14d
	movq	%r11, %r13
.L1259:
	movl	40(%rsp), %eax
	movw	%r14w, 32(%rbp)
	movq	$1, hrdbf_open_tmp+24(%rip)
	movl	%eax, 16(%rbp)
	movzwl	44(%rsp), %eax
	movq	%rbx, 0(%rbp)
	movw	%ax, 34(%rbp)
	movq	8(%rsp), %rax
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
.L1252:
	cmpl	%ecx, %esi
	jbe	.L1328
	leaq	-11(%rax), %rdx
.L1260:
	movzbl	hrdbf_open_tmp(%rdx), %edi
	movb	%dil, 0(%rbp,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.L1260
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
	jmp	.L1252
.L1241:
	movl	$.LC21, %esi
	movq	%rbp, %rdi
	call	dset
	movq	%rbp, %rdi
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	call	dname
	movl	$.LC36, %esi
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
	movl	$.LC37, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	$3, %eax
	jmp	.L1212
.L1328:
	movb	$1, 40(%rbp)
	xorl	%eax, %eax
	jmp	.L1212
.L1325:
	movq	%r8, %rdi
	movl	$.LC48, %esi
	movq	%r8, %rbp
	call	dset
	movq	%r8, %rdi
	movq	%rbx, %rsi
	call	ddec
	movl	$.LC49, %esi
	movq	%rbp, %rdi
	call	dcat
	movzbl	16(%rsp), %esi
	movq	%rbp, %rdi
	call	dhex
	movl	$.LC50, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	$5, %eax
	jmp	.L1212
.L1327:
	movl	$.LC52, %esi
	movq	%rbp, %rdi
	call	dcat
	movl	8(%rsp), %eax
	jmp	.L1256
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
	movl	$4, %eax
	cmpl	$12, %edx
	ja	.L1332
	je	.L1352
	cmpl	$5, %edx
	je	.L1335
	shrq	$8, %rdi
	jne	.L1353
	xorl	%eax, %eax
	cmpl	$11, %edx
	jne	.L1332
	movl	$4, %eax
	cmpq	$99991231, %rsi
	ja	.L1332
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.L1332
	movabsq	$3777893186295716171, %rdx
	movq	%rsi, %rax
	mulq	%rdx
	movl	$4, %eax
	movq	%rdx, %rcx
	shrq	$11, %rcx
	leal	-1(%rcx), %edx
	cmpl	$9998, %edx
	ja	.L1332
	movabsq	$2951479051793528259, %r8
	movq	%rsi, %rax
	shrq	$2, %rax
	mulq	%r8
	movq	%rdx, %rdi
	shrq	$4, %rdx
	movq	%rdx, %rax
	shrq	$2, %rdi
	mulq	%r8
	movq	%rdx, %rax
	andq	$-4, %rdx
	shrq	$2, %rax
	addq	%rdx, %rax
	movq	%rdi, %rdx
	leaq	(%rax,%rax,4), %rax
	salq	$2, %rax
	subq	%rax, %rdx
	leaq	(%rdi,%rdi,4), %rax
	leaq	(%rax,%rax,4), %rax
	salq	$2, %rax
	subq	%rax, %rsi
	leal	-1(%rdx), %eax
	cmpl	$11, %eax
	ja	.L1348
	testq	%rsi, %rsi
	je	.L1348
	movl	days.0(,%rax,4), %eax
	cmpl	$2, %edx
	je	.L1354
.L1337:
	cmpl	%esi, %eax
	setb	%al
	movzbl	%al, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1352:
	movq	%rdi, %rcx
	shrq	$32, %rcx
	jne	.L1332
	movq	%rdi, %rdx
	shrq	$16, %rdx
	jne	.L1355
.L1332:
	ret
	.p2align 4,,10
	.p2align 3
.L1335:
	movabsq	$-9223372036854775803, %rax
	movq	%rdi, %rdx
	shrq	$63, %rdx
	cmpq	%rax, %rdi
	setne	%al
	andl	%edx, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1355:
	testb	$-1, %dh
	jne	.L1332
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
.L1353:
	ret
	.p2align 4,,10
	.p2align 3
.L1348:
	movl	$4, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1354:
	testb	$3, %cl
	jne	.L1337
	imull	$-1030792151, %ecx, %ecx
	movl	%ecx, %edx
	rorl	$2, %edx
	cmpl	$42949672, %edx
	jbe	.L1338
	addl	$1, %eax
	jmp	.L1337
.L1338:
	rorl	$4, %ecx
	cmpl	$10737419, %ecx
	adcl	$0, %eax
	jmp	.L1337
	.size	hrv_validate, .-hrv_validate
	.p2align 4
	.globl	hrv_valtype
	.type	hrv_valtype, @function
hrv_valtype:
	endbr64
	movzbl	%dil, %edx
	movl	$63, %eax
	cmpb	$12, %dil
	ja	.L1356
	movzbl	CSWTCH.640(%rdx), %eax
.L1356:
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
	jne	.L1359
	movzbl	%r9b, %edx
	cmpb	$12, %r9b
	je	.L1369
	testl	%edx, %edx
	je	.L1362
	cmpl	$9, %edx
	je	.L1362
	movl	$1, %eax
.L1359:
	ret
	.p2align 4,,10
	.p2align 3
.L1369:
	testl	$65280, %r9d
	jne	.L1370
.L1362:
	movq	%r10, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.L1370:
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
	jne	.L1371
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1371
	movzbl	%r9b, %r13d
	movzbl	%r11b, %r12d
	cmpb	$11, %r9b
	jne	.L1373
	cmpl	$11, %r12d
	jne	.L1373
.L1384:
	xorl	%edx, %edx
	cmpq	%rbp, %r10
	sete	%dl
	movl	%edx, (%rbx)
.L1371:
	addq	$40, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L1373:
	cmpl	$1, %r13d
	je	.L1387
	cmpl	$1, %r12d
	je	.L1387
	cmpl	$3, %r13d
	jne	.L1376
	cmpl	$3, %r12d
	jne	.L1376
	testq	%r10, %r10
	sete	%dl
	testq	%rbp, %rbp
	setne	%cl
	xorl	%ecx, %edx
	movzbl	%dl, %edx
	movl	%edx, (%rbx)
	jmp	.L1371
	.p2align 4,,10
	.p2align 3
.L1387:
	xorl	%edx, %edx
	cmpl	%r13d, %r12d
	sete	%dl
	movl	%edx, (%rbx)
	jmp	.L1371
	.p2align 4,,10
	.p2align 3
.L1376:
	movq	%r9, %rdi
	movq	%r10, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1380
	cmpl	$12, %r13d
	je	.L1410
	testl	%r13d, %r13d
	je	.L1379
	cmpl	$9, %r13d
	jne	.L1380
.L1379:
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1380
	cmpl	$12, %r12d
	je	.L1411
	testl	%r12d, %r12d
	je	.L1384
	cmpl	$9, %r12d
	je	.L1384
	.p2align 4,,10
	.p2align 3
.L1380:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r10, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	je	.L1412
.L1386:
	movl	$1, %eax
	jmp	.L1371
	.p2align 4,,10
	.p2align 3
.L1410:
	testl	$65280, %r9d
	je	.L1379
	jmp	.L1380
	.p2align 4,,10
	.p2align 3
.L1412:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L1386
	xorl	%edx, %edx
	movsd	16(%rsp), %xmm0
	ucomisd	24(%rsp), %xmm0
	setnp	%dl
	cmovne	%eax, %edx
	movl	%edx, (%rbx)
	jmp	.L1371
	.p2align 4,,10
	.p2align 3
.L1411:
	testl	$65280, %r11d
	je	.L1384
	jmp	.L1380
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
	jne	.L1413
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	je	.L1434
.L1413:
	addq	$40, %rsp
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L1434:
	movq	%r9, %rdi
	movq	%r12, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1415
	movzbl	%r9b, %eax
	cmpb	$12, %r9b
	je	.L1435
	testl	%eax, %eax
	je	.L1417
	cmpl	$9, %eax
	je	.L1417
	.p2align 4,,10
	.p2align 3
.L1415:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r12, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	je	.L1436
.L1423:
	addq	$40, %rsp
	movl	$1, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L1436:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L1423
	movsd	16(%rsp), %xmm1
	movsd	24(%rsp), %xmm0
	movq	$-1, %rdx
	comisd	%xmm1, %xmm0
	ja	.L1424
	xorl	%edx, %edx
	comisd	%xmm0, %xmm1
	seta	%dl
.L1424:
	movq	%rdx, (%r11)
	jmp	.L1413
	.p2align 4,,10
	.p2align 3
.L1435:
	testl	$65280, %r9d
	jne	.L1415
.L1417:
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1415
	movzbl	%r10b, %edx
	cmpb	$12, %r10b
	je	.L1437
	testl	%edx, %edx
	je	.L1420
	cmpl	$9, %edx
	jne	.L1415
.L1420:
	xorl	%edx, %edx
	cmpq	%rbp, %r12
	movq	$-1, %rcx
	setg	%dl
	cmovl	%rcx, %rdx
	movq	%rdx, (%r11)
	jmp	.L1413
	.p2align 4,,10
	.p2align 3
.L1437:
	testl	$65280, %r10d
	je	.L1420
	jmp	.L1415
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
	jne	.L1438
	movzbl	%r9b, %ecx
	cmpb	$12, %r9b
	ja	.L1442
	movl	$1, %edx
	salq	%cl, %rdx
	testl	$6665, %edx
	jne	.L1440
	cmpl	$1, %ecx
	je	.L1443
.L1442:
	movl	$1, %eax
.L1438:
	ret
	.p2align 4,,10
	.p2align 3
.L1440:
	xorl	%edx, %edx
	testq	%r10, %r10
	sete	%dl
	movl	%edx, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.L1443:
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
	jne	.L1444
	movq	%r11, %rcx
	movzbl	%r10b, %eax
	cmpb	$11, %r10b
	je	.L1491
	cmpl	$12, %eax
	jne	.L1470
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
.L1452:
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
	ja	.L1452
	cmpl	%r12d, %r10d
	jb	.L1492
	movl	$1, %esi
.L1453:
	leal	1(%rsi,%r10), %eax
.L1454:
	movq	%r11, %rdx
	shrq	$63, %rdx
	addl	%edx, %eax
	movl	%r14d, %edx
	cmpq	%rbx, %rdx
	ja	.L1455
	movq	%rdx, 0(%rbp)
	cmpl	%r14d, %eax
	ja	.L1493
	subl	%eax, %r14d
	je	.L1463
	leal	-1(%r14), %edx
	movq	%r9, %rax
	leaq	1(%r9,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.L1462:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L1462
.L1463:
	testq	%r11, %r11
	jns	.L1461
	movl	%r14d, %eax
	addl	$1, %r14d
	movb	$45, (%r9,%rax)
.L1461:
	testl	%esi, %esi
	je	.L1464
	leal	-1(%rsi,%r10), %eax
	leal	(%r14,%rax), %edi
	jmp	.L1466
	.p2align 4,,10
	.p2align 3
.L1474:
	movl	%edx, %eax
.L1466:
	movl	%edi, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%r12d, %eax
	jnb	.L1465
	movl	%eax, %ecx
	movzbl	(%rsp,%rcx), %ecx
.L1465:
	movb	%cl, (%r9,%rdx)
	leal	-1(%rax), %edx
	cmpl	%r10d, %eax
	jne	.L1474
	addl	%esi, %r14d
.L1464:
	testl	%r10d, %r10d
	je	.L1444
	movl	%r14d, %eax
	leal	(%r14,%r10), %esi
	movb	$46, (%r9,%rax)
	leal	-1(%r10), %eax
	.p2align 4,,10
	.p2align 3
.L1468:
	movl	%esi, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%r12d, %eax
	jnb	.L1467
	movl	%eax, %ecx
	movzbl	(%rsp,%rcx), %ecx
.L1467:
	movb	%cl, (%r9,%rdx)
	subl	$1, %eax
	jnb	.L1468
.L1444:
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
.L1491:
	cmpq	$7, %rbx
	jbe	.L1455
	movq	$8, 0(%rbp)
	testq	%r11, %r11
	jne	.L1448
	movl	$36, %edx
	.p2align 4,,10
	.p2align 3
.L1450:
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
	jne	.L1450
	jmp	.L1444
	.p2align 4,,10
	.p2align 3
.L1470:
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
.L1492:
	movl	%r12d, %esi
	subl	%r10d, %esi
	testl	%r10d, %r10d
	jne	.L1453
	movl	%esi, %eax
	jmp	.L1454
	.p2align 4,,10
	.p2align 3
.L1455:
	movl	$3, %r8d
	jmp	.L1444
	.p2align 4,,10
	.p2align 3
.L1448:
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
	jmp	.L1444
	.p2align 4,,10
	.p2align 3
.L1493:
	testl	%r14d, %r14d
	je	.L1444
	leal	-1(%r14), %eax
	leaq	1(%r9,%rax), %rax
	.p2align 4,,10
	.p2align 3
.L1458:
	movb	$42, (%r9)
	addq	$1, %r9
	cmpq	%r9, %rax
	jne	.L1458
	jmp	.L1444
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
	jne	.L1494
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1494
	leal	-43(%rbx), %eax
	movq	%r9, %r14
	andl	$-3, %eax
	movl	%eax, %r15d
	je	.L1534
	cmpl	$42, %ebx
	je	.L1534
	cmpl	$47, %ebx
	je	.L1509
	cmpl	$37, %ebx
	je	.L1536
	movl	$1, %r10d
	cmpl	$94, %ebx
	je	.L1536
.L1494:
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
.L1534:
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1509
	movzbl	%r11b, %eax
	cmpb	$12, %r11b
	je	.L1557
	testl	%eax, %eax
	je	.L1500
	cmpl	$9, %eax
	je	.L1500
	.p2align 4,,10
	.p2align 3
.L1509:
	leaq	16(%rsp), %rcx
	leaq	32(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1494
	leaq	24(%rsp), %rcx
	leaq	40(%rsp), %rdx
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1494
	movsd	40(%rsp), %xmm1
	cmpl	$43, %ebx
	je	.L1558
	testl	%r15d, %r15d
	je	.L1559
	cmpl	$42, %ebx
	je	.L1560
	ucomisd	.LC56(%rip), %xmm1
	jp	.L1535
	je	.L1529
.L1535:
	movsd	32(%rsp), %xmm0
	movl	$517, %eax
	divsd	%xmm1, %xmm0
.L1512:
	movq	%rax, (%r14)
	movsd	%xmm0, 8(%r14)
	jmp	.L1494
	.p2align 4,,10
	.p2align 3
.L1557:
	testl	$65280, %r11d
	jne	.L1509
.L1500:
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1509
	movzbl	%r12b, %eax
	cmpb	$12, %r12b
	je	.L1561
	testl	%eax, %eax
	je	.L1503
	cmpl	$9, %eax
	jne	.L1509
.L1503:
	movq	$0, (%r14)
	cmpl	$43, %ebx
	je	.L1562
	testl	%r15d, %r15d
	je	.L1563
	imulq	%rbp, %r13
	movq	%r13, 8(%r14)
	jmp	.L1494
	.p2align 4,,10
	.p2align 3
.L1536:
	movq	%rsp, %rcx
	leaq	8(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call	hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1494
	leaq	4(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1494
	movsd	16(%rsp), %xmm0
	cmpl	$37, %ebx
	jne	.L1518
	ucomisd	.LC56(%rip), %xmm0
	jp	.L1519
	jne	.L1519
	movq	$0, (%r14)
	movq	$0, 8(%r14)
	jmp	.L1494
	.p2align 4,,10
	.p2align 3
.L1561:
	testl	$65280, %r12d
	je	.L1503
	jmp	.L1509
	.p2align 4,,10
	.p2align 3
.L1560:
	movl	$255, %edx
	movl	24(%rsp), %eax
	addl	16(%rsp), %eax
	cmpl	%edx, %eax
	movsd	32(%rsp), %xmm0
	cmova	%rdx, %rax
	mulsd	%xmm1, %xmm0
	salq	$8, %rax
	orq	$5, %rax
	jmp	.L1512
	.p2align 4,,10
	.p2align 3
.L1529:
	movl	$5, %r10d
	jmp	.L1494
	.p2align 4,,10
	.p2align 3
.L1558:
	addsd	32(%rsp), %xmm1
	movapd	%xmm1, %xmm0
.L1555:
	movl	24(%rsp), %eax
	movl	16(%rsp), %edx
	cmpl	%edx, %eax
	cmovb	%rdx, %rax
	salq	$8, %rax
	orq	$5, %rax
	jmp	.L1512
	.p2align 4,,10
	.p2align 3
.L1559:
	movsd	32(%rsp), %xmm0
	subsd	%xmm1, %xmm0
	jmp	.L1555
	.p2align 4,,10
	.p2align 3
.L1562:
	addq	%rbp, %r13
	movq	%r13, 8(%r14)
	jmp	.L1494
.L1518:
	movsd	8(%rsp), %xmm1
	movq	%xmm0, %rcx
	movabsq	$9223372036854775807, %rax
	movq	%xmm1, %rsi
	movq	%xmm1, %rdx
	andq	%rax, %rsi
	andq	%rcx, %rax
	testq	%rdx, %rdx
	js	.L1564
	testq	%rsi, %rsi
	jne	.L1528
.L1523:
	movabsq	$4607182418800017408, %rdx
	testq	%rax, %rax
	je	.L1521
	testq	%rcx, %rcx
	movl	$0, %edx
	movabsq	$9218868437227405312, %rax
	cmovs	%rax, %rdx
	.p2align 4,,10
	.p2align 3
.L1521:
	movq	$517, (%r14)
	movq	%rdx, 8(%r14)
	jmp	.L1494
.L1563:
	subq	%r13, %rbp
	xorl	%r10d, %r10d
	movq	%rbp, 8(%r14)
	jmp	.L1494
.L1519:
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
	jmp	.L1521
.L1564:
	testq	%rsi, %rsi
	je	.L1523
	movabsq	$4841369599423283199, %rdx
	movq	%rax, %xmm2
	cmpq	%rdx, %rax
	ja	.L1524
	cvttsd2siq	%xmm2, %rdx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rdx, %xmm1
	ucomisd	%xmm2, %xmm1
	jp	.L1531
	je	.L1524
.L1531:
	movl	$4095, %edx
	salq	$51, %rdx
	jmp	.L1521
.L1528:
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
	jmp	.L1521
.L1524:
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
	ja	.L1556
	cvttsd2siq	%xmm2, %rax
	testb	$1, %al
	je	.L1556
	pxor	%xmm0, %xmm0
	subsd	%xmm1, %xmm0
	movq	%xmm0, %rdx
	jmp	.L1521
.L1556:
	movq	%xmm1, %rdx
	jmp	.L1521
	.size	hrv_arith, .-hrv_arith
	.section	.rodata.str1.1
.LC58:
	.string	"DBF unknown value error"
	.text
	.p2align 4
	.globl	hrv_error_name
	.type	hrv_error_name, @function
hrv_error_name:
	endbr64
	movl	$.LC58, %eax
	cmpl	$5, %edi
	ja	.L1565
	movl	%edi, %edi
	movq	CSWTCH.667(,%rdi,8), %rax
.L1565:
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
	ja	.L1571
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
	je	.L1571
	movabsq	$4503599627370495, %rcx
	andq	%rcx, %rax
	testq	%rdx, %rdx
	je	.L1666
	btsq	$52, %rax
	subl	$1075, %edx
	movl	$2, %edi
	movl	%eax, %ecx
	movslq	%edx, %r9
	shrq	$32, %rax
.L1575:
	movl	%ecx, 224(%rsp)
	leaq	224(%rsp), %r14
	movl	%eax, 228(%rsp)
	movl	%edi, 512(%rsp)
	testl	%ebx, %ebx
	je	.L1582
	xorl	%r10d, %r10d
	xorl	%r8d, %r8d
	leaq	224(%rsp), %r14
	.p2align 4,,10
	.p2align 3
.L1581:
	leal	-1(%rdi), %eax
	movq	%r14, %rdx
	leaq	228(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1583:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rdx, %rsi
	jne	.L1583
	testq	%rax, %rax
	je	.L1584
	movl	%edi, %edx
	movl	$1, %r10d
	addl	$1, %edi
	movl	%eax, 224(%rsp,%rdx,4)
.L1584:
	addl	$1, %r8d
	cmpl	%r8d, %ebx
	jne	.L1581
	testb	%r10b, %r10b
	je	.L1582
	movl	%edi, 512(%rsp)
.L1582:
	movl	%ebx, %esi
	addq	%r9, %rsi
	js	.L1587
	movq	%r14, %rdi
	call	bn_shl
	movl	512(%rsp), %r10d
.L1588:
	xorl	%r12d, %r12d
	jmp	.L1594
	.p2align 4,,10
	.p2align 3
.L1595:
	cmpq	$48, %r12
	je	.L1667
	movq	%r14, %rdi
	call	bn_divmod_1e9
	movl	512(%rsp), %r10d
	movl	%eax, 32(%rsp,%r12,4)
	addq	$1, %r12
.L1594:
	movl	%r12d, %r13d
	cmpl	$1, %r10d
	jne	.L1595
	movl	224(%rsp), %eax
	testl	%eax, %eax
	jne	.L1595
	testl	%r12d, %r12d
	jne	.L1668
	movl	$0, 32(%rsp)
	movl	$48, %edx
	movb	$48, 22(%rsp)
.L1600:
	leal	-1(%r10), %eax
	leaq	528(%rsp), %r14
	movq	%rax, %r11
	leaq	529(%rsp,%rax), %rcx
	leal	-1(%r10,%r14), %esi
	movq	%r14, %rax
	jmp	.L1603
	.p2align 4,,10
	.p2align 3
.L1669:
	movl	%esi, %edx
	subl	%eax, %edx
	movzbl	22(%rsp,%rdx), %edx
.L1603:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L1669
	testl	%r13d, %r13d
	je	.L1604
	leaq	32(%rsp), %r15
	leal	-1(%r13), %eax
	movl	$3435973837, %r9d
	leaq	(%r15,%rax,4), %r12
	.p2align 4,,10
	.p2align 3
.L1606:
	movl	%r11d, %edi
	movl	(%r12), %edx
	addl	$9, %r11d
	movl	%r11d, %ecx
	.p2align 4,,10
	.p2align 3
.L1605:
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
	jne	.L1605
	leaq	-4(%r12), %rax
	cmpq	%r12, %r15
	je	.L1670
	movq	%rax, %r12
	jmp	.L1606
	.p2align 4,,10
	.p2align 3
.L1571:
	xorl	%eax, %eax
.L1568:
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
.L1666:
	testq	%rax, %rax
	jne	.L1671
	cmpq	$0, 8(%rsp)
	jne	.L1672
	xorl	%edx, %edx
.L1576:
	testl	%ebx, %ebx
	je	.L1577
	leal	2(%rdx,%rbx), %esi
	cmpl	4(%rsp), %esi
	ja	.L1571
	movl	%edx, %eax
	movb	$48, 0(%rbp,%rax)
	leal	2(%rdx), %eax
	addl	$1, %edx
	movb	$46, 0(%rbp,%rdx)
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.L1579:
	movl	%edx, %ecx
	addl	$1, %edx
	movb	$48, 0(%rbp,%rcx)
	cmpl	%edx, %esi
	jne	.L1579
	addl	%ebx, %eax
	jmp	.L1568
.L1672:
	movl	4(%rsp), %edx
	testl	%edx, %edx
	je	.L1571
	movb	$45, 0(%rbp)
	movl	$1, %edx
	jmp	.L1576
.L1587:
	negl	%esi
	movq	%r14, %rdi
	call	bn_shr_round
	movl	512(%rsp), %r10d
	cmpl	$3, %eax
	je	.L1673
	cmpl	$2, %eax
	jne	.L1588
	movl	224(%rsp), %ecx
	movl	%ecx, %edx
	andl	$1, %edx
	je	.L1588
	testl	%r10d, %r10d
	je	.L1621
.L1591:
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.L1593
	.p2align 4,,10
	.p2align 3
.L1674:
	movl	(%r14,%rdx,4), %ecx
.L1593:
	addq	%rcx, %rax
	movl	%eax, (%r14,%rdx,4)
	addq	$1, %rdx
	shrq	$32, %rax
	cmpl	%edx, %r10d
	ja	.L1674
	testq	%rax, %rax
	je	.L1588
	movl	%r10d, %eax
	addl	$1, %r10d
.L1590:
	movl	%r10d, 512(%rsp)
	movl	$1, 224(%rsp,%rax,4)
	jmp	.L1588
	.p2align 4,,10
	.p2align 3
.L1670:
	leal	0(%r13,%r13,8), %eax
	addl	%eax, %r10d
.L1604:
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
	ja	.L1571
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	.L1609
	movb	$45, 0(%rbp)
	movl	$1, %edx
.L1609:
	cmpl	%r10d, %ebx
	jnb	.L1610
	testl	%eax, %eax
	je	.L1626
	addl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.L1612:
	movzbl	(%r14), %esi
	movl	%edx, %ecx
	addl	$1, %edx
	addq	$1, %r14
	movb	%sil, 0(%rbp,%rcx)
	cmpl	%eax, %edx
	jne	.L1612
.L1611:
	testl	%ebx, %ebx
	je	.L1568
.L1613:
	cmpl	%r10d, %ebx
	movl	%r10d, %edi
	leal	1(%rax), %edx
	movl	%eax, %ecx
	cmovbe	%ebx, %edi
	movb	$46, 0(%rbp,%rcx)
	subl	%edi, %ebx
	je	.L1614
	leal	1(%rbx,%rax), %esi
	movl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.L1615:
	movl	%eax, %ecx
	addl	$1, %eax
	movb	$48, 0(%rbp,%rcx)
	cmpl	%esi, %eax
	jne	.L1615
	addl	%ebx, %edx
.L1614:
	subl	%edi, %r10d
	leal	(%rdi,%rdx), %eax
	subl	%edx, %r10d
	.p2align 4,,10
	.p2align 3
.L1616:
	leal	(%r10,%rdx), %esi
	movl	%edx, %ecx
	addl	$1, %edx
	movzbl	528(%rsp,%rsi), %esi
	movb	%sil, 0(%rbp,%rcx)
	cmpl	%eax, %edx
	jne	.L1616
	jmp	.L1568
.L1667:
	movl	220(%rsp), %ecx
	movl	$47, %r13d
.L1598:
	movl	$1, %esi
	movl	$3435973837, %r8d
	.p2align 4,,10
	.p2align 3
.L1601:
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
	ja	.L1601
	jmp	.L1600
.L1671:
	movl	%eax, %ecx
	shrq	$32, %rax
	movl	$0, %edx
	movq	$-1074, %r9
	cmpq	$1, %rax
	sbbl	%edi, %edi
	addl	$2, %edi
	testq	%rax, %rax
	cmove	%edx, %eax
	jmp	.L1575
.L1577:
	leal	1(%rdx), %eax
	cmpl	4(%rsp), %eax
	ja	.L1571
	movb	$48, 0(%rbp,%rdx)
	jmp	.L1568
.L1610:
	movb	$48, 0(%rbp,%rdx)
	leal	1(%rdx), %eax
	jmp	.L1613
.L1673:
	testl	%r10d, %r10d
	je	.L1620
	movl	224(%rsp), %ecx
	jmp	.L1591
.L1626:
	movl	%edx, %eax
	jmp	.L1611
.L1621:
	xorl	%eax, %eax
	movl	%edx, %r10d
	jmp	.L1590
.L1620:
	xorl	%eax, %eax
	movl	$1, %r10d
	jmp	.L1590
.L1668:
	leal	-1(%r12), %eax
	movl	32(%rsp,%rax,4), %ecx
	movq	%rax, %r13
	jmp	.L1598
	.size	hrdbf_fmt_fixed, .-hrdbf_fmt_fixed
	.p2align 4
	.globl	hrdbf_fmt_harbour
	.type	hrdbf_fmt_harbour, @function
hrdbf_fmt_harbour:
	endbr64
	cmpl	$32, %edx
	ja	.L1676
	jmp	hrdbf_fmt_harbour.part.0
	.p2align 4,,10
	.p2align 3
.L1676:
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
	jne	.L1677
	movzwl	14(%rsi), %eax
	addq	%rax, %rdi
	movzbl	12(%rsi), %eax
	cmpq	%rcx, %rax
	cmovbe	%rax, %rcx
	testq	%rcx, %rcx
	je	.L1679
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1680:
	movzbl	(%rdx,%rax), %r8d
	movb	%r8b, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L1680
	movzbl	12(%rsi), %eax
.L1679:
	cmpq	%rcx, %rax
	jbe	.L1682
	.p2align 4,,10
	.p2align 3
.L1681:
	movb	$32, (%rdi,%rcx)
	movzbl	12(%rsi), %eax
	addq	$1, %rcx
	cmpq	%rcx, %rax
	ja	.L1681
.L1682:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1677:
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
	jne	.L1690
	movzbl	13(%r9), %r14d
	movl	$4, %eax
	cmpb	$17, %r14b
	ja	.L1690
	movzbl	12(%r9), %r12d
	cmpl	$17, %ecx
	ja	.L1717
	cmpb	%r12b, %r14b
	jnb	.L1717
	movq	%rdi, %r11
	movq	%rdx, %rsi
	xorl	%r8d, %r8d
	testq	%rdx, %rdx
	jns	.L1692
	negq	%rsi
	movl	$1, %r8d
.L1692:
	movzbl	%r14b, %r13d
	cmpl	%ecx, %r13d
	jb	.L1745
	jbe	.L1696
	movl	%r13d, %edi
	subl	%ecx, %edi
	je	.L1696
	movabsq	$1844674407370955161, %rdx
	cmpq	%rdx, %rsi
	ja	.L1697
	xorl	%eax, %eax
	jmp	.L1698
	.p2align 4,,10
	.p2align 3
.L1700:
	cmpq	%rdx, %rsi
	ja	.L1697
.L1698:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%eax, %edi
	jne	.L1700
	jmp	.L1696
	.p2align 4,,10
	.p2align 3
.L1717:
	movl	$4, %eax
.L1690:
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
.L1745:
	subl	%r13d, %ecx
	je	.L1694
	movl	$1, %edi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1695:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%eax, %ecx
	jne	.L1695
	movq	%rsi, %rax
	xorl	%edx, %edx
	divq	%rdi
	shrq	%rdi
	movq	%rax, %rsi
	cmpq	%rdx, %rdi
	ja	.L1696
.L1694:
	addq	$1, %rsi
.L1696:
	movabsq	$-3689348814741910323, %rbx
	movq	%rsp, %rdi
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L1701:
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
	ja	.L1701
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
	jb	.L1746
	testl	%r8d, %r8d
	je	.L1707
	movb	$45, 48(%rsp)
.L1707:
	cmpl	%ecx, %r13d
	jnb	.L1708
	testl	%ebx, %ebx
	je	.L1721
	movl	%edx, %r9d
	addl	%r8d, %r10d
	jmp	.L1710
	.p2align 4,,10
	.p2align 3
.L1747:
	movl	%r10d, %eax
	movl	%esi, %r8d
	subl	%esi, %eax
	movzbl	(%rsp,%rax), %eax
.L1710:
	leal	1(%r8), %esi
	movl	%r8d, %r8d
	movb	%al, 48(%rsp,%r8)
	cmpl	%esi, %edx
	jne	.L1747
.L1709:
	testb	%r14b, %r14b
	je	.L1711
	cmpl	%ecx, %r13d
	movl	%r9d, %edx
	leal	1(%r9), %eax
	cmovbe	%r13d, %ecx
	movb	$46, 48(%rsp,%rdx)
	subl	%ecx, %r13d
	je	.L1712
	leal	1(%r9,%r13), %edi
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.L1713:
	movl	%edx, %esi
	addl	$1, %edx
	movb	$48, 48(%rsp,%rsi)
	cmpl	%edx, %edi
	jne	.L1713
	addl	%r13d, %eax
.L1712:
	leal	(%rcx,%rax), %r9d
	leal	-1(%rcx,%rax), %esi
	.p2align 4,,10
	.p2align 3
.L1714:
	movl	%esi, %ecx
	movl	%eax, %edx
	subl	%eax, %ecx
	addl	$1, %eax
	movzbl	(%rsp,%rcx), %ecx
	movb	%cl, 48(%rsp,%rdx)
	cmpl	%eax, %r9d
	jne	.L1714
.L1711:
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
.L1746:
	xorl	%eax, %eax
	leaq	(%r11,%r15), %rdx
	.p2align 4,,10
	.p2align 3
.L1705:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %edi
	ja	.L1705
	xorl	%eax, %eax
.L1748:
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
.L1708:
	leal	1(%r8), %r9d
	movl	%r8d, %r8d
	movb	$48, 48(%rsp,%r8)
	jmp	.L1709
	.p2align 4,,10
	.p2align 3
.L1697:
	movzwl	14(%r9), %edx
	xorl	%eax, %eax
	addq	%r11, %rdx
	.p2align 4,,10
	.p2align 3
.L1699:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %r12d
	ja	.L1699
	xorl	%eax, %eax
	jmp	.L1748
.L1721:
	movl	%r8d, %r9d
	jmp	.L1709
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
	jne	.L1757
	pushq	%rbp
	movl	$4, %eax
	pushq	%rbx
	movq	%rsi, %rbx
	subq	$408, %rsp
	movzbl	13(%rsi), %edx
	cmpb	$17, %dl
	ja	.L1749
	cmpb	12(%rsi), %dl
	jnb	.L1749
	movq	%rdi, %rbp
	movl	$400, %esi
	movq	%rsp, %rdi
	call	hrdbf_fmt_harbour.part.0
	movl	%eax, %r9d
	movl	$5, %eax
	testl	%r9d, %r9d
	je	.L1749
	movzwl	14(%rbx), %ecx
	movzbl	12(%rbx), %edx
	movq	%rsp, %r8
	movq	%rbp, %rdi
	movzbl	11(%rbx), %esi
	call	put_number.isra.0
.L1749:
	addq	$408, %rsp
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1757:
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
	jne	.L1760
	movzwl	14(%rsi), %eax
	addq	%rdi, %rax
	testl	%edx, %edx
	je	.L1775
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
	ja	.L1760
	cmpl	$9999, %ecx
	jbe	.L1760
	testl	%edi, %edi
	je	.L1760
	leal	-2(%rdx), %ecx
	movl	$31, %r10d
	cmpl	$9, %ecx
	jbe	.L1776
.L1764:
	movl	$3518437209, %esi
	imulq	%r9, %rsi
	shrq	$45, %rsi
	cmpl	$2, %edx
	je	.L1777
.L1765:
	movl	$5, %r8d
	cmpl	%edi, %r10d
	jb	.L1760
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
.L1760:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1775:
	leaq	8(%rax), %rdx
	.p2align 4,,10
	.p2align 3
.L1763:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L1763
	xorl	%r8d, %r8d
	jmp	.L1760
	.p2align 4,,10
	.p2align 3
.L1776:
	movl	CSWTCH.676(,%rcx,4), %r10d
	jmp	.L1764
	.p2align 4,,10
	.p2align 3
.L1777:
	testb	$3, %sil
	jne	.L1765
	imull	$-1030792151, %esi, %ecx
	movl	%ecx, %r8d
	rorl	$2, %r8d
	cmpl	$42949672, %r8d
	ja	.L1766
	rorl	$4, %ecx
	cmpl	$10737418, %ecx
	ja	.L1765
.L1766:
	addl	$1, %r10d
	jmp	.L1765
	.size	hrdbf_write_date, .-hrdbf_write_date
	.p2align 4
	.globl	hrdbf_write_logical
	.type	hrdbf_write_logical, @function
hrdbf_write_logical:
	endbr64
	cmpb	$76, 11(%rsi)
	movl	$3, %eax
	jne	.L1778
	cmpb	$1, %dl
	movzwl	14(%rsi), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rdi,%rdx)
	xorl	%eax, %eax
.L1778:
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
	je	.L1784
	cmpb	$78, %al
	je	.L1784
	subl	$68, %eax
	movl	$3, %r8d
	cmpb	$8, %al
	ja	.L1783
	movl	$261, %ecx
	btq	%rax, %rcx
	jc	.L1784
.L1783:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1784:
	movzbl	12(%rsi), %ecx
	testl	%ecx, %ecx
	je	.L1788
	leaq	(%rdi,%rdx), %rax
	subl	$1, %ecx
	leaq	1(%rdi,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.L1787:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L1787
.L1788:
	xorl	%r8d, %r8d
	movl	%r8d, %eax
	ret
	.size	hrdbf_write_blank, .-hrdbf_write_blank
	.p2align 4
	.globl	hrdbf_write_memo_ptr
	.type	hrdbf_write_memo_ptr, @function
hrdbf_write_memo_ptr:
	endbr64
	cmpb	$77, 11(%rsi)
	movl	$3, %eax
	jne	.L1799
	cmpb	$10, 12(%rsi)
	jne	.L1799
	movzwl	14(%rsi), %eax
	addq	%rax, %rdi
	movq	%rdi, %rax
	leaq	10(%rdi), %rcx
	.p2align 4,,10
	.p2align 3
.L1801:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L1801
	movl	$10, %ecx
	movl	$3435973837, %r10d
	testl	%edx, %edx
	je	.L1804
	.p2align 4,,10
	.p2align 3
.L1802:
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
	jbe	.L1804
	testl	%r9d, %r9d
	jne	.L1802
.L1804:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1799:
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
	je	.L1820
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
	js	.L1832
.L1820:
	xorl	%r9d, %r9d
.L1819:
	cmpb	$0, 33024(%r8)
	je	.L1821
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
.L1821:
	movq	32976(%r8), %rdi
	testq	%rdi, %rdi
	je	.L1822
	movq	32984(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1825
	movq	$0, 32976(%r8)
	movq	$0, 32984(%r8)
.L1822:
	movq	32960(%r8), %rdi
	testq	%rdi, %rdi
	je	.L1817
	movq	32968(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1825
	movq	$0, 32960(%r8)
	movq	$0, 32968(%r8)
.L1817:
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1832:
	movl	$7, %r9d
	jmp	.L1819
	.p2align 4,,10
	.p2align 3
.L1825:
	movl	$7, %r9d
	movl	%r9d, %eax
	ret
	.size	hrdbf_file_close, .-hrdbf_file_close
	.section	.rodata.str1.8
	.align 8
.LC59:
	.string	"OS open failed (missing file, permission or sharing conflict)"
	.section	.rodata.str1.1
.LC60:
	.string	"OS seek failed"
.LC61:
	.string	"file size "
.LC62:
	.string	" exceeds the 1 GiB limit"
	.section	.rodata.str1.8
	.align 8
.LC63:
	.string	"out of memory snapshotting the file"
	.section	.rodata.str1.1
.LC64:
	.string	"OS read failed"
	.section	.rodata.str1.8
	.align 8
.LC65:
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
.L1834:
	movq	%r8, %rax
	movq	%r13, %rsi
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r12
	cmpq	$-4, %rax
	je	.L1834
	testq	%rax, %rax
	js	.L1873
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
	movl	$.LC60, %esi
	movq	%rax, %r15
	movq	%rax, %rdx
	testq	%rax, %rax
	js	.L1871
	cmpq	$32, %rax
	jle	.L1874
	cmpq	$1073741824, %rax
	jg	.L1875
	movq	%r8, %rax
	movq	%rbx, %rsi
	movq	%rbx, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1876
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
	jb	.L1843
	movq	$0, 32960(%rbp)
.L1844:
	movq	$0, 32968(%rbp)
	movq	%rbp, %rdi
	movl	$.LC63, %esi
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
	js	.L1872
	.p2align 4,,10
	.p2align 3
.L1838:
	movq	%rbp, %rdi
	call	hrdbf_file_close
	testl	%eax, %eax
	cmovne	%eax, %r10d
.L1833:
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
.L1880:
	movq	%rax, %rdx
	movl	$.LC64, %esi
.L1871:
	movq	%rbp, %rdi
	call	ferr
.L1870:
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
	jmp	.L1838
	.p2align 4,,10
	.p2align 3
.L1843:
	movq	%rax, 32960(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.L1844
	movq	32968(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%ebx, %ebx
	testq	%rdx, %rdx
	jne	.L1845
	.p2align 4,,10
	.p2align 3
.L1846:
	leaq	15(%rsp), %rsi
	xorl	%r8d, %r8d
	movl	$1, %edx
	.p2align 4,,10
	.p2align 3
.L1849:
	movq	%r8, %rax
	movq	%r12, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L1849
	testq	%rax, %rax
	jne	.L1877
	movq	32960(%rbp), %rsi
	cmpb	$-125, (%rsi)
	je	.L1878
.L1851:
	movq	32976(%rbp), %rcx
	movq	32968(%rbp), %rdx
	movq	%rbp, %rdi
	movq	32984(%rbp), %r8
	call	hrdbf_open_memo
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.L1852
	movl	32992(%rbp), %eax
	testl	%eax, %eax
	jne	.L1879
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
	jns	.L1833
	.p2align 4,,10
	.p2align 3
.L1872:
	movl	$7, %r10d
	jmp	.L1838
	.p2align 4,,10
	.p2align 3
.L1881:
	movq	32960(%rbp), %rsi
.L1845:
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
	je	.L1847
	testq	%rax, %rax
	jle	.L1880
	addq	%rax, %r8
.L1847:
	movq	32968(%rbp), %rdx
	cmpq	%r8, %rdx
	ja	.L1881
	jmp	.L1846
	.p2align 4,,10
	.p2align 3
.L1875:
	movq	%rbp, %rdi
	movl	$.LC61, %esi
	call	fset
	movq	%r15, %rsi
	movq	%rbp, %rdi
	call	fdec
	movq	%rbp, %rdi
	movl	$.LC62, %esi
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
	jns	.L1838
	jmp	.L1872
	.p2align 4,,10
	.p2align 3
.L1874:
	movq	%rbp, %rdi
	movl	$.LC11, %esi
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
	jns	.L1838
	jmp	.L1872
.L1873:
	movq	%rax, %rdx
	movl	$.LC59, %esi
	movq	%rbp, %rdi
	call	ferr
	movl	$7, %r10d
	jmp	.L1833
.L1878:
	movl	%r14d, %edx
	movq	%r13, %rsi
	movq	%rbp, %rdi
	call	load_memo
	movl	%eax, %r10d
	testl	%eax, %eax
	je	.L1882
.L1852:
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
	jns	.L1838
	jmp	.L1872
.L1876:
	movl	$.LC60, %esi
	movq	%rbp, %rdi
	call	fset
	jmp	.L1870
.L1877:
	movq	%rbp, %rdi
	movl	$.LC65, %esi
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
	jmp	.L1872
.L1882:
	movq	32960(%rbp), %rsi
	jmp	.L1851
.L1879:
	movq	%r12, 33000(%rbp)
	movb	$1, 33008(%rbp)
	jmp	.L1833
	.size	hrdbf_file_open.part.0, .-hrdbf_file_open.part.0
	.p2align 4
	.type	hrdbf_app_exit, @function
hrdbf_app_exit:
	pushq	%rbx
	movl	$hrdbf_wa_tab, %r10d
	movl	$11, %ebx
	.p2align 4,,10
	.p2align 3
.L1890:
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
	je	.L1885
	movq	33240(%r10), %rsi
	movq	%rbx, %rax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1885
	movq	$0, 33224(%r10)
	movq	$0, 33240(%r10)
.L1885:
	movq	33232(%r10), %rdi
	testq	%rdi, %rdi
	je	.L1888
	movq	33248(%r10), %rsi
	movq	%rbx, %rax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1888
	movq	$0, 33232(%r10)
	movq	$0, 33248(%r10)
.L1888:
	movq	%r10, %rdi
	addq	$41568, %r10
	call	hrdbf_file_close
	cmpq	$hrdbf_wa_tab+332544, %r10
	jne	.L1890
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
	je	.L1894
	.p2align 4,,10
	.p2align 3
.L1895:
	addq	$1, %rdx
	cmpb	$0, (%rsi,%rdx)
	jne	.L1895
.L1894:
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
.LC66:
	.string	"hbc: DBF no workarea is open\n"
	.section	.rodata.str1.8
	.align 8
.LC67:
	.string	"hbc: DBF field decoding failed\n"
	.align 8
.LC68:
	.string	"hbc: DBF field string allocation failed\n"
	.align 8
.LC69:
	.string	"hbc: DBF memo string allocation failed\n"
	.text
	.p2align 4
	.type	hrdbf_app_get_ord, @function
hrdbf_app_get_ord:
	pushq	%rbx
	subq	$304, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L1919
	testq	%rdi, %rdi
	jle	.L1900
	leaq	hrdbf_wa_tab(%rax), %r8
	movzwl	36(%r8), %eax
	cmpq	%rdi, %rax
	jge	.L1901
.L1900:
	movl	$1, %eax
	xorl	%edx, %edx
.L1902:
	addq	$304, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L1901:
	movq	%rsi, %rbx
	movq	%rsp, %rdx
	movl	%edi, %esi
	movq	%r8, %rdi
	call	hrdbf_get
	testl	%eax, %eax
	jne	.L1920
	movzbl	(%rsp), %eax
	cmpb	$67, %al
	je	.L1921
	cmpb	$77, %al
	je	.L1922
	movl	%eax, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	je	.L1923
	cmpb	$68, %al
	je	.L1924
	movzbl	28(%rsp), %edx
	movl	$3, %eax
	jmp	.L1902
	.p2align 4,,10
	.p2align 3
.L1922:
	movq	8(%rsp), %rdi
	leaq	48(%rsp), %rax
	movb	$0, 48(%rsp)
	movq	32(%rsp), %rsi
	testq	%rdi, %rdi
	cmove	%rax, %rdi
	call	*%rbx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.L1925
.L1912:
	addq	$304, %rsp
	movl	$4, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L1921:
	movq	8(%rsp), %rdi
	movzbl	1(%rsp), %esi
	testq	%rdi, %rdi
	je	.L1926
.L1905:
	call	*%rbx
	movq	%rax, %rdx
	testq	%rax, %rax
	jne	.L1912
	movl	$.LC68, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L1923:
	movzbl	2(%rsp), %eax
	movzbl	1(%rsp), %edx
	salq	$8, %rax
	salq	$16, %rdx
	orq	%rdx, %rax
	movq	16(%rsp), %rdx
	orq	$12, %rax
	jmp	.L1902
	.p2align 4,,10
	.p2align 3
.L1926:
	leaq	48(%rsp), %rax
	leaq	(%rax,%rsi), %rdx
	testq	%rsi, %rsi
	je	.L1908
	.p2align 4,,10
	.p2align 3
.L1907:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L1907
.L1908:
	leaq	48(%rsp), %rdi
	jmp	.L1905
	.p2align 4,,10
	.p2align 3
.L1924:
	movl	24(%rsp), %edx
	movl	$11, %eax
	jmp	.L1902
.L1919:
	movl	$.LC66, %edi
	call	hrdbf_app_fail
.L1920:
	movl	$.LC67, %edi
	call	hrdbf_app_fail
.L1925:
	movl	$.LC69, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_get_ord, .-hrdbf_app_get_ord
	.section	.rodata.str1.1
.LC70:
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
	movl	$.LC70, %esi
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
	je	.L1929
	movq	33240(%r9), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1929
	movq	$0, 33224(%r9)
	movq	$0, 33240(%r9)
.L1929:
	imulq	$41568, %r8, %r8
	addq	$hrdbf_wa_tab, %r8
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.L1932
	movq	33248(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1932
	movq	$0, 33232(%r8)
	movq	$0, 33248(%r8)
.L1932:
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
.LC71:
	.string	"table format not supported"
	.section	.rodata.str1.8
	.align 8
.LC72:
	.string	"hbc: DBF filename length outside supported range\n"
	.align 8
.LC73:
	.string	"hbc: DBF filename contains NUL\n"
	.section	.rodata.str1.1
.LC74:
	.string	"hbc: DBF index close failed\n"
	.section	.rodata.str1.8
	.align 8
.LC75:
	.string	"hbc: DBF open mode outside supported range\n"
	.align 8
.LC76:
	.string	"hbc: DBF alias longer than 63 characters\n"
	.align 8
.LC77:
	.string	"hbc: DBF alias already in use by another open workarea\n"
	.section	.rodata.str1.1
.LC78:
	.string	"hbc: DBF open rejected: "
	.section	.rodata.str1.8
	.align 8
.LC79:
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
	je	.L1935
	movl	$hrdbf_wa_tab+40, %edx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1937:
	cmpb	$0, (%rdx)
	je	.L1936
	addl	$1, %eax
	addq	$41568, %rdx
	cmpl	$8, %eax
	jne	.L1937
	movl	$.LC79, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L1936:
	movl	%eax, hrdbf_wa_cur(%rip)
.L1935:
	leaq	-1(%rsi), %rax
	cmpq	$4094, %rax
	ja	.L2041
	xorl	%r8d, %r8d
	jmp	.L1939
	.p2align 4,,10
	.p2align 3
.L2000:
	movq	%rbx, %r8
.L1939:
	movzbl	(%r10,%r8), %eax
	testb	%al, %al
	je	.L2042
	leaq	1(%r8), %rbx
	movb	%al, 80(%rsp,%r8)
	leaq	80(%rsp), %r12
	cmpq	%rbx, %rsi
	jne	.L2000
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
	je	.L2043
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
	js	.L2044
	movq	33232(%r13), %rdi
	movq	$0, 33224(%r13)
	movq	$0, 33240(%r13)
	testq	%rdi, %rdi
	je	.L2039
	movq	33248(%r13), %rsi
	movq	%r15, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1948
.L2038:
	movq	$0, 33232(%r13)
	movq	$0, 33248(%r13)
.L2039:
	movl	hrdbf_wa_cur(%rip), %r15d
.L1943:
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
	ja	.L2045
	sete	%dl
	xorl	%esi, %esi
	movzbl	%dl, %edx
	movl	%edx, 41492(%rax)
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1951:
	movzbl	(%r10,%rax), %ecx
	movq	%rax, %rdx
	addq	$1, %rax
	cmpb	$47, %cl
	cmove	%rax, %rsi
	cmpq	%rdx, %r8
	jne	.L1951
	cmpq	%rbx, %rsi
	jnb	.L1952
	movq	%rsi, %rax
	jmp	.L1954
	.p2align 4,,10
	.p2align 3
.L2001:
	movq	%rdx, %rax
.L1954:
	cmpb	$46, (%r10,%rax)
	leaq	1(%rax), %rdx
	cmove	%rax, %rbx
	cmpq	%r8, %rax
	jne	.L2001
	imulq	$41568, %r15, %rax
	movq	%rbx, hrdbf_wa_tab+37384(%rax)
	testq	%rbx, %rbx
	je	.L1955
.L1998:
	imulq	$41568, %r15, %r11
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.L1957:
	movzbl	(%r10,%rdx), %eax
	leal	-97(%rax), %edi
	leal	-32(%rax), %ecx
	cmpb	$26, %dil
	cmovb	%ecx, %eax
	movb	%al, hrdbf_wa_tab+33284(%r11,%rdx)
	addq	$1, %rdx
	cmpq	%rbx, %rdx
	jb	.L1957
	testq	%r9, %r9
	je	.L2046
.L1958:
	xorl	%eax, %eax
	leaq	15(%rsp), %r8
	testq	%rbp, %rbp
	jne	.L1961
	jmp	.L1959
	.p2align 4,,10
	.p2align 3
.L1963:
	cmpq	$63, %rax
	je	.L1964
.L1961:
	movzbl	(%r9,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %esi
	leal	-32(%rdx), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %edx
	movb	%dl, (%r8,%rax)
	cmpq	%rax, %rbp
	jne	.L1963
.L1959:
	xorl	%edx, %edx
	xorl	%esi, %esi
	jmp	.L1971
	.p2align 4,,10
	.p2align 3
.L1967:
	addq	$1, %rsi
	addq	$41568, %rdx
	cmpq	$8, %rsi
	je	.L2047
.L1971:
	cmpq	%rsi, %r15
	je	.L1967
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.L1967
	cmpq	%rbp, hrdbf_wa_tab+41560(%rdx)
	jne	.L1967
	testq	%rbp, %rbp
	je	.L1968
	xorl	%eax, %eax
	leaq	16(%rsp), %rcx
	jmp	.L1970
	.p2align 4,,10
	.p2align 3
.L2048:
	addq	$1, %rax
	cmpq	%rax, %rbp
	je	.L1968
.L1970:
	movzbl	(%rcx,%rax), %edi
	cmpb	%dil, hrdbf_wa_tab+41496(%rdx,%rax)
	je	.L2048
	cmpq	%rax, %rbp
	jne	.L1967
.L1968:
	movl	$.LC77, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2044:
	movq	33232(%r13), %rdi
	testq	%rdi, %rdi
	je	.L1948
	movq	33248(%r13), %rsi
	movq	%r15, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1948
	movq	$0, 33232(%r13)
	movq	$0, 33248(%r13)
.L1948:
	movl	$.LC74, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2047:
	testq	%rbp, %rbp
	je	.L1976
	imulq	$41568, %r15, %rdi
	xorl	%eax, %eax
	leaq	16(%rsp), %rsi
	.p2align 4,,10
	.p2align 3
.L1975:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, hrdbf_wa_tab+41496(%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbp
	jne	.L1975
.L1976:
	imulq	$41568, %r15, %r13
	movl	(%rsp), %r10d
	leaq	hrdbf_wa_tab(%r13), %r14
	movq	%rbp, 41560(%r14)
	movq	%r14, %rdi
	movb	$0, 33025(%r14)
	call	hrdbf_file_close
	testl	%eax, %eax
	jne	.L1973
	movl	%r10d, %edx
	movq	%r12, %rsi
	movq	%r14, %rdi
	call	hrdbf_file_open.part.0
	testl	%eax, %eax
	jne	.L1973
	movl	33280(%r14), %ecx
	testl	%ecx, %ecx
	je	.L1934
	leaq	4(%rbx), %rax
	cmpq	$4095, %rax
	jbe	.L2049
.L1934:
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
.L2043:
	movq	33232(%r13), %rdi
	testq	%rdi, %rdi
	je	.L1943
	movq	33248(%r13), %rsi
	movl	$11, %eax
	movq	%r14, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L2038
	jmp	.L1948
	.p2align 4,,10
	.p2align 3
.L2046:
	cmpq	%rbx, %rsi
	jnb	.L2002
	movq	%rbx, %rbp
	leaq	15(%rsp), %r8
	leaq	(%r10,%rsi), %r9
	xorl	%eax, %eax
	subq	%rsi, %rbp
	jmp	.L1960
	.p2align 4,,10
	.p2align 3
.L1966:
	cmpq	$63, %rax
	je	.L1964
.L1960:
	movzbl	(%r9,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %esi
	leal	-32(%rdx), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %edx
	movb	%dl, (%r8,%rax)
	cmpq	%rbp, %rax
	jne	.L1966
	jmp	.L1959
	.p2align 4,,10
	.p2align 3
.L1964:
	movl	$.LC76, %edi
	call	hrdbf_app_fail
.L2049:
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
.L1987:
	movq	%r9, %rax
	movq	%r12, %rsi
#APP
# 14 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L1987
	movq	%rax, %r8
	cmpq	$-2, %rax
	je	.L1934
	cmpq	$-20, %rax
	je	.L1934
	testq	%rax, %rax
	js	.L1988
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L1988:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	movl	hrdbf_wa_tab+41492(%rax), %edx
	leaq	hrdbf_wa_tab(%rax), %r8
	testl	%edx, %edx
	je	.L1989
	movl	$4, 41488(%r8)
	jmp	.L1934
.L1955:
	testq	%r9, %r9
	jne	.L1958
.L2002:
	xorl	%ebp, %ebp
	jmp	.L1959
.L1952:
	imulq	$41568, %r15, %rax
	movq	%rbx, hrdbf_wa_tab+37384(%rax)
	jmp	.L1998
.L1989:
	leaq	hrdbf_wa_tab+33192(%rax), %r10
	movq	$0, hrdbf_wa_tab+33192(%rax)
	movq	$0, 8(%r10)
	movq	$0, 16(%r10)
	movq	$0, 24(%r10)
	movq	33224(%r8), %rbp
	testq	%rbp, %rbp
	je	.L1990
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
	js	.L2050
	movq	33232(%r8), %rdi
	movq	$0, 33224(%r8)
	movq	$0, 33240(%r8)
	testq	%rdi, %rdi
	je	.L1995
	movq	33248(%r8), %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1993
.L2040:
	movq	$0, 33232(%r8)
	movq	$0, 33248(%r8)
.L1995:
	movl	$1, %ecx
	movq	%r8, %rdx
	movq	%r12, %rsi
	movq	%r10, %rdi
	call	hrntx_file_open.part.0
	testl	%eax, %eax
	jne	.L1993
	movl	hrdbf_wa_cur(%rip), %ecx
	addq	$5, %rbx
	xorl	%eax, %eax
	imulq	$41568, %rcx, %rcx
	movl	$1, hrdbf_wa_tab+41488(%rcx)
.L1997:
	movzbl	(%r12,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37392(%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.L1997
	jmp	.L1934
.L2050:
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.L1993
	movq	33248(%r8), %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L1993
	movq	$0, 33232(%r8)
	movq	$0, 33248(%r8)
.L1993:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	movl	$3, hrdbf_wa_tab+41488(%rax)
	jmp	.L1934
.L1990:
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.L1995
	movq	33248(%r8), %rsi
	movl	$11, %eax
	movq	%rbp, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L2040
	jmp	.L1993
.L2042:
	movl	$.LC73, %edi
	call	hrdbf_app_fail
.L2045:
	movl	$.LC75, %edi
	call	hrdbf_app_fail
.L1973:
	imulq	$41568, %r15, %rcx
	leaq	hrdbf_wa_tab+32800(%r13), %r8
	cmpb	$0, hrdbf_wa_tab+33025(%rcx)
	je	.L1979
	leaq	hrdbf_wa_tab+33025(%r13), %r8
.L1979:
	cmpb	$0, (%r8)
	jne	.L1980
	subl	$2, %eax
	movl	$.LC71, %r8d
	cmpl	$6, %eax
	ja	.L1980
	movq	CSWTCH.707(,%rax,8), %r8
.L1980:
	xorl	%edx, %edx
.L1981:
	addq	$1, %rdx
	cmpb	$0, .LC78(%rdx)
	jne	.L1981
	movl	$1, %eax
	movl	$2, %edi
	movl	$.LC78, %esi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	xorl	%edx, %edx
	cmpb	$0, (%r8)
	je	.L1982
.L1983:
	addq	$1, %rdx
	cmpb	$0, (%r8,%rdx)
	jne	.L1983
.L1982:
	movl	$1, %r9d
	movl	$2, %edi
	movq	%r8, %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$.LC70, %esi
	movq	%r9, %rax
	movq	%r9, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	call	hrdbf_app_exit
.L2041:
	movl	$.LC72, %edi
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
	jne	.L2051
	addq	$8, %rsp
	movl	%r12d, %edx
	movq	%rbp, %rsi
	movq	%r10, %rdi
	popq	%rbp
	popq	%r12
	jmp	hrdbf_file_open.part.0
	.p2align 4,,10
	.p2align 3
.L2051:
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
	je	.L2054
	cmpb	$0, 33008(%rdi)
	je	.L2054
	cmpb	$0, 40(%rdi)
	je	.L2054
	movl	$1, %eax
	testq	%rsi, %rsi
	je	.L2054
	movl	16(%rdi), %edx
	cmpq	%rsi, %rdx
	jb	.L2054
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
	je	.L2058
	.p2align 4,,10
	.p2align 3
.L2056:
	movq	33000(%r8), %rdi
	movq	%r9, %rax
#APP
# 13 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	cmpq	$-4, %rax
	je	.L2056
	testq	%rax, %rax
	jle	.L2064
	cmpq	%rdx, %rax
	ja	.L2064
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.L2056
.L2058:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2064:
	movl	$7, %eax
.L2054:
	ret
	.size	hrdbf_file_write_record, .-hrdbf_file_write_record
	.p2align 4
	.globl	hrdbf_file_append
	.type	hrdbf_file_append, @function
hrdbf_file_append:
	endbr64
	movl	32992(%rdi), %eax
	testl	%eax, %eax
	je	.L2073
	cmpb	$0, 33008(%rdi)
	je	.L2073
	cmpb	$0, 40(%rdi)
	je	.L2073
	jmp	hrdbf_file_append.part.0
	.p2align 4,,10
	.p2align 3
.L2073:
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
	je	.L2078
	cmpb	$0, 33024(%rdi)
	je	.L2078
	cmpb	$0, 40(%rdi)
	je	.L2078
	jmp	hrdbf_file_write_memo.part.0
	.p2align 4,,10
	.p2align 3
.L2078:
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
	je	.L2085
	movq	(%rdi), %r9
	movq	16(%rdi), %r8
	xorl	%r10d, %r10d
	.p2align 4,,10
	.p2align 3
.L2090:
	movl	%r11d, %edi
	subl	%r10d, %edi
	shrl	%edi
	leal	(%rdi,%r10), %eax
	movl	4(%r8,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.L2103
	xorl	%eax, %eax
	addq	%r9, %rcx
	jmp	.L2089
	.p2align 4,,10
	.p2align 3
.L2087:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2103
.L2089:
	movzbl	(%rsi,%rax), %r14d
	cmpb	%r14b, (%rcx,%rax)
	je	.L2087
	jnb	.L2103
	leal	1(%rdi), %r10d
.L2086:
	cmpl	%r11d, %r10d
	jb	.L2090
	movl	24(%rbx), %r11d
	cmpl	%r10d, %r11d
	jbe	.L2094
	movl	%r10d, %eax
	leaq	(%r8,%rax,8), %rax
.L2093:
	movl	4(%rax), %ecx
	testq	%rdx, %rdx
	je	.L2095
	xorl	%eax, %eax
	addq	%r9, %rcx
	jmp	.L2096
	.p2align 4,,10
	.p2align 3
.L2128:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2095
.L2096:
	movzbl	(%rsi,%rax), %edi
	cmpb	%dil, (%rcx,%rax)
	je	.L2128
.L2094:
	testl	%ebp, %ebp
	je	.L2084
	testl	%r12d, %r12d
	jne	.L2129
	movl	%r10d, %r11d
.L2084:
	popq	%rbx
	movl	%r11d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L2103:
	movl	%edi, %r11d
	jmp	.L2086
.L2095:
	movl	$1, 0(%r13)
	movl	%r10d, %r11d
	testl	%r12d, %r12d
	je	.L2084
	movl	24(%rbx), %r11d
	cmpl	%r10d, %r11d
	jbe	.L2097
	.p2align 4,,10
	.p2align 3
.L2102:
	movl	%r11d, %edi
	subl	%r10d, %edi
	shrl	%edi
	leal	(%rdi,%r10), %eax
	movl	4(%r8,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.L2098
	xorl	%eax, %eax
	addq	%r9, %rcx
	jmp	.L2101
	.p2align 4,,10
	.p2align 3
.L2099:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2098
.L2101:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, (%rcx,%rax)
	je	.L2099
	jb	.L2098
	movl	%edi, %r11d
.L2100:
	cmpl	%r11d, %r10d
	jb	.L2102
.L2097:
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
.L2098:
	leal	1(%rdi), %r10d
	jmp	.L2100
.L2129:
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
.L2085:
	movl	24(%rdi), %r11d
	testl	%r11d, %r11d
	je	.L2084
	movq	16(%rdi), %r8
	movq	(%rdi), %r9
	xorl	%r10d, %r10d
	movq	%r8, %rax
	jmp	.L2093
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
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$120, %rsp
	movzwl	28(%rdx), %ebx
	movl	16(%rcx), %ecx
	movq	%r8, 16(%rsp)
	movzwl	30(%rdx), %edx
	movw	%bx, 24(%rsp)
	testq	%rdi, %rdi
	je	.L2134
	movq	%rsi, %r10
	testq	%rsi, %rsi
	je	.L2134
	cmpb	$0, 40(%rax)
	je	.L2134
	movq	%rdi, %rbp
	movzwl	24(%rsp), %edi
	testw	%di, %di
	je	.L2134
	cmpq	$0, 16(%rsp)
	je	.L2134
	movl	%ecx, %ebx
	movq	%rbx, %rcx
	movq	%rbx, 56(%rsp)
	salq	$4, %rcx
	cmpq	%r9, %rcx
	ja	.L2134
	movzwl	18(%rsi), %ecx
	movw	%cx, 100(%rsp)
	testw	%cx, %cx
	je	.L2134
	movzwl	%cx, %r11d
	movzwl	%di, %esi
	leaq	8(%rsi), %r13
	movq	%r11, %rcx
	leaq	4(%r11,%r11), %r12
	movq	%r11, 64(%rsp)
	imulq	%r13, %rcx
	addq	%r12, %rcx
	cmpq	$1024, %rcx
	ja	.L2134
	leaq	1(%r11), %rdi
	movq	%rdi, 72(%rsp)
	cmpq	%r11, %rbx
	ja	.L2135
	testq	%rbx, %rbx
	je	.L2180
.L2136:
	salq	$4, %rdx
	movzwl	32(%rax), %ecx
	movq	56(%rsp), %r9
	movzwl	78(%rdx,%rax), %edx
	movzwl	34(%rax), %edi
	addq	%rdx, %rcx
	movq	16(%rsp), %rdx
	addq	(%rax), %rcx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2138:
	leal	1(%rax), %r8d
	addq	$1, %rax
	movq	%rcx, 8(%rdx)
	addq	$16, %rdx
	movl	%r8d, -16(%rdx)
	addq	%rdi, %rcx
	cmpq	%rax, %r9
	ja	.L2138
	cmpq	$1, 56(%rsp)
	jbe	.L2157
	movq	16(%rsp), %r11
	movq	%r13, 32(%rsp)
	movl	$1, %r15d
	movq	56(%rsp), %r13
	leaq	16(%r11), %r14
	.p2align 4,,10
	.p2align 3
.L2145:
	movl	(%r14), %ebx
	movq	8(%r14), %rcx
	movq	%r14, %rdi
	.p2align 4,,10
	.p2align 3
.L2140:
	movl	-16(%rdi), %r8d
	movq	-8(%rdi), %rdx
	movq	%rdi, %r9
	xorl	%eax, %eax
	movl	%r8d, 8(%rsp)
	.p2align 4,,10
	.p2align 3
.L2144:
	movzbl	(%rdx,%rax), %r8d
	cmpb	%r8b, (%rcx,%rax)
	jne	.L2181
	addq	$1, %rax
	cmpq	%rax, %rsi
	ja	.L2144
	movl	8(%rsp), %r8d
	cmpl	%ebx, %r8d
	jbe	.L2141
.L2143:
	movdqu	-16(%rdi), %xmm0
	subq	$16, %rdi
	movups	%xmm0, 16(%rdi)
	cmpq	%rdi, %r11
	jne	.L2140
	movq	%r11, %r9
	.p2align 4,,10
	.p2align 3
.L2141:
	addq	$1, %r15
	movl	%ebx, (%r9)
	addq	$16, %r14
	movq	%rcx, 8(%r9)
	cmpq	%r15, %r13
	jne	.L2145
	movq	32(%rsp), %r13
.L2157:
	movq	56(%rsp), %rax
	movq	64(%rsp), %rbx
	xorl	%edx, %edx
	leaq	1(%rax,%rbx), %rax
	divq	72(%rsp)
	movq	%rax, 40(%rsp)
	cmpq	%rbx, %rax
	jbe	.L2137
	.p2align 4,,10
	.p2align 3
.L2134:
	xorl	%eax, %eax
.L2130:
	addq	$120, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L2135:
	movq	64(%rsp), %rbx
	movq	%rbx, %rcx
	imulq	%rbx, %rcx
	cmpq	%rcx, 56(%rsp)
	jbe	.L2136
	jmp	.L2134
.L2180:
	movq	$1, 40(%rsp)
.L2137:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2146:
	movzbl	(%r10,%rax), %edx
	movb	%dl, 0(%rbp,%rax)
	addq	$1, %rax
	cmpq	$1024, %rax
	jne	.L2146
	movq	40(%rsp), %rax
	testq	%rax, %rax
	je	.L2147
	subq	$1, %rax
	movq	%rbp, 104(%rsp)
	leaq	1024(%rbp), %r15
	movq	%rax, 88(%rsp)
	movq	56(%rsp), %rax
	movq	$0, 48(%rsp)
	movq	%rax, 80(%rsp)
	movzwl	100(%rsp), %eax
	movq	$0, 32(%rsp)
	shrw	$8, %ax
	movw	%ax, 102(%rsp)
.L2150:
	movq	32(%rsp), %rbx
	cmpq	%rbx, 88(%rsp)
	je	.L2182
	movzbl	100(%rsp), %eax
	movzwl	24(%rsp), %ebx
	movb	%al, (%r15)
	movzbl	102(%rsp), %eax
	movb	%al, 1(%r15)
	movq	64(%rsp), %rax
	movq	%rax, 8(%rsp)
.L2149:
	movq	48(%rsp), %rax
	movq	16(%rsp), %rdi
	xorl	%r14d, %r14d
	salq	$4, %rax
	leaq	(%rdi,%rax), %rbp
	.p2align 4,,10
	.p2align 3
.L2152:
	pushq	%rbx
	movl	0(%rbp), %r9d
	movq	%r14, %rsi
	xorl	%r8d, %r8d
	pushq	8(%rbp)
	movq	%r13, %rcx
	movq	%r12, %rdx
	movq	%r15, %rdi
	addq	$1, %r14
	addq	$16, %rbp
	call	nxputslot
	popq	%r10
	popq	%r11
	cmpq	8(%rsp), %r14
	jne	.L2152
.L2153:
	pushq	%rbx
	movq	%r15, %rdi
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	pushq	$0
	movq	24(%rsp), %rsi
	movq	%r13, %rcx
	movq	%r12, %rdx
	addq	$1024, %r15
	call	nxputslot
	movq	88(%rsp), %rsi
	addq	$1, 48(%rsp)
	addq	%rsi, 64(%rsp)
	movq	48(%rsp), %rax
	subq	%rsi, 96(%rsp)
	popq	%rbp
	popq	%r14
	cmpq	40(%rsp), %rax
	jne	.L2150
	movq	40(%rsp), %rax
	movq	104(%rsp), %rbp
	movl	%ebx, 8(%rsp)
	cmpq	$1, %rax
	je	.L2147
	leaq	1(%rax), %r15
	movl	$1, %r10d
	subl	$1, %eax
	movq	%rbp, 24(%rsp)
	salq	$10, %r15
	movq	64(%rsp), %rbx
	leaq	0(%rbp,%r15), %rdi
	movq	%r12, %rbp
	movq	%r10, %r12
	movw	%ax, (%rdi)
	movq	%rdi, %r14
	jmp	.L2154
.L2160:
	movq	%rdx, %r12
.L2154:
	leaq	-1(%r12), %rsi
	cmpq	%rbx, 56(%rsp)
	jbe	.L2134
	movl	8(%rsp), %eax
	movq	%rbx, %rdx
	movl	%r12d, %r8d
	movq	%r13, %rcx
	salq	$4, %rdx
	sall	$10, %r8d
	movq	%r14, %rdi
	pushq	%rax
	movq	24(%rsp), %rax
	pushq	8(%rax,%rdx)
	movl	(%rax,%rdx), %r9d
	movq	%rbp, %rdx
	call	nxputslot
	addq	88(%rsp), %rbx
	leaq	1(%r12), %rdx
	popq	%r8
	popq	%r9
	cmpq	40(%rsp), %rdx
	jne	.L2160
	movl	8(%rsp), %eax
	movq	%r12, %r10
	movq	%rbp, %r12
	movq	24(%rsp), %rbp
	movq	%r14, %rdi
	movq	%r13, %rcx
	movq	%r12, %rdx
	movq	%r10, %rsi
	pushq	%rax
	xorl	%r9d, %r9d
	pushq	$0
	movl	56(%rsp), %r8d
	sall	$10, %r8d
	call	nxputslot
	movq	%r15, %rax
	movl	%r15d, %ecx
	movl	%r15d, %edx
	shrl	$16, %ecx
	movzbl	%ah, %esi
	shrl	$24, %edx
	popq	%rax
	movl	$2, %eax
	popq	%rdi
.L2155:
	addq	40(%rsp), %rax
	movb	$0, 4(%rbp)
	movb	%sil, 5(%rbp)
	salq	$10, %rax
	movb	%cl, 6(%rbp)
	movb	%dl, 7(%rbp)
	jmp	.L2130
	.p2align 4,,10
	.p2align 3
.L2181:
	jb	.L2143
	jmp	.L2141
.L2182:
	movq	80(%rsp), %rax
	cmpq	%rax, 64(%rsp)
	jb	.L2134
	movzbl	%ah, %ebx
	movb	%al, (%r15)
	movb	%bl, 1(%r15)
	movzwl	24(%rsp), %ebx
	testq	%rax, %rax
	jne	.L2159
	movq	$0, 8(%rsp)
	jmp	.L2153
.L2159:
	movq	80(%rsp), %rax
	movq	%rax, 8(%rsp)
	jmp	.L2149
.L2147:
	movl	$4, %esi
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.L2155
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
	je	.L2188
	movq	%rsi, %rbp
	testq	%rsi, %rsi
	je	.L2188
	cmpb	$0, 40(%rcx)
	movq	%rcx, %rbx
	je	.L2188
	testw	%r14w, %r14w
	je	.L2188
	movq	%r8, %r13
	testq	%r8, %r8
	je	.L2188
	movl	%r11d, %r10d
	movq	%r10, %rax
	salq	$4, %rax
	cmpq	%r9, %rax
	ja	.L2188
	movl	(%rsi), %eax
	movq	8(%rcx), %rdx
	cmpl	$1023, %eax
	jbe	.L2188
	testl	$511, %eax
	jne	.L2188
	subq	$512, %rdx
	cmpq	%rdx, %rax
	ja	.L2188
	movq	%rdi, %r12
	leaq	(%rsi,%rax), %rdi
	cmpw	$3, (%rdi)
	jne	.L2188
	cmpw	$1, 2(%rsi,%rax)
	jne	.L2188
	leaq	128(%rsp), %rdx
	movl	$10, %esi
	movq	%r10, 16(%rsp)
	movl	%r11d, 8(%rsp)
	movq	$512, 120(%rsp)
	movq	%rdi, (%rsp)
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L2188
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
	jne	.L2188
	movl	116(%rsp), %eax
	movl	%eax, %ecx
	movq	8(%rbx), %rax
	movl	%ecx, 36(%rsp)
	cmpl	$1023, %ecx
	jbe	.L2188
	testl	$511, %ecx
	jne	.L2188
	subq	$512, %rax
	movq	%rcx, 40(%rsp)
	cmpq	%rax, %rcx
	ja	.L2188
	movq	16(%rsp), %r10
	movl	8(%rsp), %r11d
	movl	$1, %eax
	movl	$1, %esi
	movl	%eax, %ecx
	testq	%r10, %r10
	cmove	%eax, %r11d
	jmp	.L2191
	.p2align 4,,10
	.p2align 3
.L2193:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.L2192
.L2191:
	movl	%esi, %edx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%edx, %r11d
	ja	.L2193
.L2192:
	movzwl	%r14w, %esi
	movl	$16, %edx
	movl	%ecx, %eax
	movl	$3, %r8d
	movl	%esi, 88(%rsp)
	cmpl	%edx, %ecx
	cmovb	%edx, %eax
	movl	$1, %edx
.L2227:
	movl	$1, %ecx
	jmp	.L2194
	.p2align 4,,10
	.p2align 3
.L2196:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.L2195
.L2194:
	movl	%edx, %edi
	sall	%cl, %edi
	subl	$1, %edi
	cmpl	%edi, %esi
	ja	.L2196
	movl	%ecx, %edi
	leal	0(,%r8,4), %ecx
	subl	%edi, %ecx
	addl	%ecx, %ecx
	cmpl	$32, %ecx
	ja	.L2195
	cmpl	%ecx, %eax
	ja	.L2195
	movl	%edx, %r9d
	sall	%cl, %r9d
	subl	$1, %r9d
	cmpl	16(%rbx), %r9d
	jnb	.L2267
.L2195:
	cmpl	$6, %r8d
	je	.L2188
	addl	$1, %r8d
	jmp	.L2227
	.p2align 4,,10
	.p2align 3
.L2188:
	xorl	%eax, %eax
.L2183:
	addq	$424, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L2267:
	movzwl	%r14w, %esi
	movl	%r8d, %eax
	movl	%ecx, 72(%rsp)
	leaq	8(%rsi), %r11
	leaq	(%rsi,%rax), %rcx
	movq	%rax, 56(%rsp)
	movq	%r11, 64(%rsp)
	cmpq	$488, %rcx
	ja	.L2188
	cmpq	$500, %r11
	ja	.L2188
	movl	$488, %eax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, 16(%rsp)
	testq	%r10, %r10
	je	.L2229
	movq	%rax, %rcx
	xorl	%edx, %edx
	leaq	-1(%r10,%rax), %rax
	divq	%rcx
	xorl	%edx, %edx
	movq	%rax, (%rsp)
	movl	$500, %eax
	divq	%r11
	cmpq	(%rsp), %rax
	jb	.L2188
.L2197:
	movzwl	%r15w, %eax
	movq	%r13, %r9
	xorl	%ecx, %ecx
	addq	$4, %rax
	salq	$4, %rax
	leaq	(%rbx,%rax), %r11
	jmp	.L2198
.L2199:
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
.L2198:
	cmpq	%r10, %rcx
	jb	.L2199
	movl	$16, %r15d
	movl	$1, %ebx
.L2200:
	cmpq	%r10, %rbx
	jnb	.L2268
	movl	0(%r13,%r15), %r11d
	movq	8(%r13,%r15), %rdx
	movq	%r15, %r9
.L2201:
	movl	-16(%r13,%r9), %eax
	movq	-8(%r13,%r9), %rcx
	movl	%edi, 8(%rsp)
	movl	%eax, 24(%rsp)
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2205:
	movzbl	(%rcx,%rax), %edi
	cmpb	%dil, (%rdx,%rax)
	jne	.L2269
	addq	$1, %rax
	cmpq	%rax, %rsi
	ja	.L2205
	xorl	%eax, %eax
	movl	8(%rsp), %edi
	cmpl	24(%rsp), %r11d
	setb	%al
.L2207:
	testl	%eax, %eax
	je	.L2202
	movdqu	-16(%r13,%r9), %xmm0
	movups	%xmm0, 0(%r13,%r9)
	subq	$16, %r9
	jne	.L2201
.L2202:
	addq	%r13, %r9
	addq	$1, %rbx
	addq	$16, %r15
	movl	%r11d, (%r9)
	movq	%rdx, 8(%r9)
	jmp	.L2200
.L2229:
	movq	$1, (%rsp)
	jmp	.L2197
.L2269:
	sbbl	%eax, %eax
	movl	8(%rsp), %edi
	shrl	$31, %eax
	jmp	.L2207
.L2268:
	movq	40(%rsp), %rcx
	xorl	%eax, %eax
	addq	$1024, %rcx
	movq	%rcx, 24(%rsp)
.L2209:
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, (%r12,%rax)
	addq	$1, %rax
	cmpq	%rax, 24(%rsp)
	ja	.L2209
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
.L2210:
	cmpq	%r15, (%rsp)
	je	.L2270
	cmpq	%r15, 48(%rsp)
	je	.L2231
	movq	16(%rsp), %rax
	leaq	(%rax,%rbp), %r14
	movq	%r14, 8(%rsp)
.L2211:
	movq	8(%rsp), %r9
	movq	%rdx, %rax
	leaq	512(%rdx), %r11
	movq	%r9, %rcx
	subq	%rbp, %rcx
	movq	%rcx, %rbx
	movq	%r9, %rcx
	.p2align 4,,10
	.p2align 3
.L2212:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %r11
	jne	.L2212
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
	je	.L2232
	movl	32(%rsp), %eax
	subl	$1024, %eax
.L2213:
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
	je	.L2219
	movq	8(%rsp), %rcx
	movq	96(%rsp), %rax
	movq	%rbp, %r9
	salq	$4, %r9
	salq	$4, %rcx
	leaq	(%rax,%rdx), %rbx
	addq	%r13, %r9
	leaq	0(%r13,%rcx), %rax
	movq	%rax, 8(%rsp)
.L2218:
	movq	%rsi, 104(%rsp)
	movl	(%r9), %ebp
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2216:
	leal	0(,%rax,8), %ecx
	movq	%rbp, %rsi
	shrq	%cl, %rsi
	movb	%sil, 24(%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %r8d
	ja	.L2216
	movq	104(%rsp), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2217:
	movq	8(%r9), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	jne	.L2217
	addq	$16, %r9
	subq	%rsi, %rbx
	addq	56(%rsp), %rdx
	cmpq	%r9, 8(%rsp)
	jne	.L2218
.L2219:
	addl	$512, 32(%rsp)
	addq	$1, %r15
	movq	%r14, %rbp
	movq	%r11, %rdx
	jmp	.L2210
.L2232:
	orl	$-1, %eax
	jmp	.L2213
.L2231:
	movq	16(%rsp), %rax
	movq	%r10, 8(%rsp)
	leaq	(%rax,%rbp), %r14
	jmp	.L2211
.L2270:
	movq	24(%rsp), %rcx
	movq	(%rsp), %rax
	movq	%rcx, %rbx
	cmpq	$1, %rax
	jbe	.L2221
	salq	$9, %rax
	leaq	(%rax,%rcx), %rbx
	leaq	(%r12,%rbx), %rdx
	leaq	512(%rdx), %rcx
	movq	%rdx, %rax
.L2222:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L2222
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
.L2225:
	cmpq	%r11, %r15
	movq	%r14, %rcx
	leaq	(%r9,%rbp), %r8
	movq	%r9, %rdx
	cmove	%r10, %rcx
	salq	$4, %rcx
	leaq	-16(%r13,%rcx), %rdi
	xorl	%ecx, %ecx
.L2224:
	movq	8(%rdi), %r9
	movzbl	(%r9,%rcx), %r9d
	movb	%r9b, 12(%r8,%rcx)
	addq	$1, %rcx
	cmpl	%ecx, 88(%rsp)
	ja	.L2224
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
	jne	.L2225
.L2221:
	movq	40(%rsp), %rax
	movq	(%rsp), %rcx
	movl	%ebx, (%r12,%rax)
	xorl	%eax, %eax
	cmpq	$1, %rcx
	seta	%al
	addq	%rcx, %rax
	salq	$9, %rax
	addq	24(%rsp), %rax
	jmp	.L2183
	.size	hrcdx_build, .-hrcdx_build
	.p2align 4
	.type	hrntx_file_rebuild, @function
hrntx_file_rebuild:
	movq	(%rdi), %rdx
	testq	%rdx, %rdx
	je	.L2293
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%rsi, %r12
	pushq	%rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$360, %rsp
	movl	16(%rsi), %ebp
	movl	68(%rdi), %r8d
	movq	%rbp, %r15
	leaq	0(,%rbp,8), %rcx
	movq	%rcx, (%rsp)
	salq	$4, %r15
	testl	%r8d, %r8d
	je	.L2273
	movq	48(%rbx), %rax
	movq	32(%rdi), %rdi
	movq	$512, 56(%rsp)
	cmpq	$2047, %rax
	jbe	.L2321
	testl	$511, %eax
	jne	.L2321
	movl	(%rdi), %edx
	cmpl	$1023, %edx
	jbe	.L2321
	testl	$511, %edx
	jne	.L2321
	subq	$512, %rax
	cmpq	%rax, %rdx
	jbe	.L2324
	.p2align 4,,10
	.p2align 3
.L2321:
	movl	$1, %r8d
.L2271:
	addq	$360, %rsp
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
.L2273:
	movzwl	18(%rdx), %edx
	testl	%ebp, %ebp
	jne	.L2284
	movl	$4, %r8d
	testw	%dx, %dx
	je	.L2271
	movq	$1, 16(%rsp)
	movq	$2048, 8(%rsp)
.L2285:
	movl	$9, %r14d
	movq	8(%rsp), %rsi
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
	jbe	.L2320
	testq	%r13, %r13
	je	.L2320
	addq	$7, %rbp
	movq	%r14, %rax
	shrq	$3, %rbp
	leaq	(%r15,%rbp), %rsi
	movq	%rsi, 24(%rsp)
	addq	16(%rsp), %rsi
	movq	%rsi, 32(%rsp)
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r14
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L2287
	testq	%r14, %r14
	je	.L2287
	movq	(%rbx), %rsi
	movq	%r15, %r9
	movq	%r14, %r8
	movq	%r12, %rcx
	movq	%rbx, %rdx
	movq	%r13, %rdi
	call	hrntx_build
	movq	%rax, %r15
	testq	%rax, %rax
	jne	.L2289
	movl	$11, %r8d
	movq	8(%rsp), %rsi
	movq	%r13, %rdi
	movq	%r15, %rdx
	movq	%r8, %rax
.L2323:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	24(%rsp), %rsi
	movq	%r8, %rax
	subq	(%rsp), %rsi
	movq	%r14, %rdi
	addq	16(%rsp), %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$1, %r8d
	jmp	.L2271
	.p2align 4,,10
	.p2align 3
.L2284:
	movzwl	%dx, %ecx
	leal	-1(%rbp,%rdx), %eax
	xorl	%edx, %edx
	movl	$4, %r8d
	divq	%rcx
	cmpq	%rcx, %rax
	ja	.L2271
	cmpq	$1, %rax
	jbe	.L2286
	leaq	2(%rax), %rdx
	addq	$9, %rax
	salq	$10, %rdx
	shrq	$3, %rax
	movq	%rdx, 8(%rsp)
	movq	%rax, 16(%rsp)
	jmp	.L2285
	.p2align 4,,10
	.p2align 3
.L2287:
	movq	8(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r13, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movl	$8, %r8d
	jmp	.L2271
.L2278:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r14, %rdi
	movq	16(%rsp), %rsi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
	.p2align 4,,10
	.p2align 3
#NO_APP
.L2320:
	movl	$8, %r8d
	jmp	.L2271
	.p2align 4,,10
	.p2align 3
.L2293:
	movl	$6, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2324:
	leaq	(%rdi,%rdx), %r13
	movl	$10, %esi
	leaq	64(%rsp), %rdx
	movq	%r13, %rdi
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L2321
	leaq	52(%rsp), %rax
	leaq	96(%rsp), %rbp
	movq	%r13, %rdi
	xorl	%edx, %edx
	pushq	%rax
	movq	%rbp, %r8
	movl	$10, %ecx
	leaq	64(%rsp), %r9
	leaq	72(%rsp), %rsi
	call	cxkey
	popq	%rdi
	testl	%eax, %eax
	jne	.L2321
	movl	52(%rsp), %ecx
	movq	%rcx, %rax
	cmpl	$1023, %ecx
	jbe	.L2321
	andl	$511, %eax
	movl	%eax, 8(%rsp)
	jne	.L2321
	movq	48(%rbx), %rax
	subq	$1024, %rax
	cmpq	%rcx, %rax
	jb	.L2321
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
	movq	%rsi, 16(%rsp)
	movl	%eax, 24(%rsp)
	movq	%r13, %rax
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r14
	cmpq	$-4095, %rax
	jnb	.L2320
	testq	%rax, %rax
	je	.L2320
	movq	16(%rsp), %rax
	movl	$34, %r10d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movq	$-1, %r8
	shrq	$9, %rax
	addq	$7, %rax
	shrq	$3, %rax
	movq	%rax, %rcx
	movq	%rax, 32(%rsp)
	movl	24(%rsp), %eax
	addq	$7, %rax
	shrq	$3, %rax
	movq	%rax, 40(%rsp)
	addq	%r15, %rax
	movq	%rax, %rsi
	movq	%r13, %rax
	addq	%rcx, %rsi
	movq	%rsi, 24(%rsp)
#APP
# 15 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	%rax, %r13
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.L2278
	testq	%r13, %r13
	je	.L2278
	movq	32(%rbx), %rsi
	movq	%r15, %r9
	movq	%r13, %r8
	movq	%r12, %rcx
	movq	%rbx, %rdx
	movq	%r14, %rdi
	call	hrcdx_build
	movq	%rax, %r15
	testq	%rax, %rax
	jne	.L2280
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r14, %rdi
	movq	%r15, %rdx
	movq	%r8, %rax
.L2322:
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	movq	24(%rsp), %rsi
	movq	%r8, %rax
	movq	%r13, %rdi
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	jmp	.L2321
	.p2align 4,,10
	.p2align 3
.L2286:
	movq	$1, 16(%rsp)
	addq	$1, %rax
	salq	$10, %rax
	movq	%rax, 8(%rsp)
	jmp	.L2285
	.p2align 4,,10
	.p2align 3
.L2289:
	addq	16(%rsp), %rbp
	pxor	%xmm0, %xmm0
	movq	%r14, %r8
	movq	%r15, %rdx
	movaps	%xmm0, 96(%rsp)
	movl	16(%r12), %r9d
	movq	%r12, %rcx
	movq	%r13, %rsi
	movaps	%xmm0, 112(%rsp)
	pushq	%rbp
	movq	8(%rsp), %rax
	addq	%r14, %rax
	pushq	%rax
	leaq	112(%rsp), %rdi
	call	hrntx_open
	movl	%eax, %r8d
	popq	%rax
	popq	%rdx
	testl	%r8d, %r8d
	jne	.L2325
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L2291
	movq	48(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2291:
	movq	40(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L2292
	movq	56(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2292:
	movq	32(%rsp), %rax
	movdqa	96(%rsp), %xmm1
	movq	%r13, 32(%rbx)
	movdqa	112(%rsp), %xmm2
	movq	%r15, 48(%rbx)
	movq	%r14, 40(%rbx)
	movq	%rax, 56(%rbx)
	movl	$1, 64(%rbx)
	movups	%xmm1, (%rbx)
	movups	%xmm2, 16(%rbx)
	jmp	.L2271
.L2325:
	movl	$11, %r8d
	movq	8(%rsp), %rsi
	movq	%r13, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.L2323
.L2280:
	movl	8(%rsp), %eax
	movl	$8, %ecx
	movq	%rbp, %rdi
	movq	%r13, %r8
	movl	16(%r12), %r9d
	movq	%r14, %rsi
	movq	%r15, %rdx
	rep stosl
	movq	32(%rsp), %rax
	addq	40(%rsp), %rax
	movq	%r12, %rcx
	pushq	%rax
	movq	8(%rsp), %rax
	addq	%r13, %rax
	pushq	%rax
	leaq	112(%rsp), %rdi
	call	hrcdx_open
	popq	%rcx
	popq	%rsi
	movl	%eax, %r8d
	testl	%eax, %eax
	je	.L2281
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r14, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.L2322
.L2281:
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L2282
	movq	48(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2282:
	movq	40(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L2283
	movq	56(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
.L2283:
	movq	24(%rsp), %rax
	movdqa	96(%rsp), %xmm3
	movq	%r14, 32(%rbx)
	movdqa	112(%rsp), %xmm4
	movq	%r15, 48(%rbx)
	movq	%r13, 40(%rbx)
	movq	%rax, 56(%rbx)
	movl	$1, 64(%rbx)
	movups	%xmm3, (%rbx)
	movups	%xmm4, 16(%rbx)
	jmp	.L2271
	.size	hrntx_file_rebuild, .-hrntx_file_rebuild
	.section	.rodata.str1.8
	.align 8
.LC80:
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
	je	.L2326
	leaq	hrdbf_wa_tab(%rdi), %rbx
	addq	$hrdbf_wa_tab+33192, %rdi
	movq	%rbx, %rsi
	call	hrntx_file_rebuild
	testl	%eax, %eax
	jne	.L2337
	movl	33216(%rbx), %ecx
	movq	24(%rbx), %rsi
	movq	%rcx, 33264(%rbx)
	testq	%rcx, %rcx
	je	.L2329
	movq	33208(%rbx), %rdi
	xorl	%eax, %eax
	jmp	.L2331
	.p2align 4,,10
	.p2align 3
.L2330:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.L2329
.L2331:
	movl	(%rdi,%rax,8), %edx
	cmpq	%rsi, %rdx
	jne	.L2330
	imulq	$41568, %rbp, %rbp
	movq	%rax, hrdbf_wa_tab+33264(%rbp)
.L2329:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.L2326:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	ret
.L2337:
	movl	$.LC80, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_rebuild_index, .-hrdbf_app_rebuild_index
	.section	.rodata.str1.1
.LC81:
	.string	"hbc: DBF index flush failed\n"
.LC82:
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
	je	.L2339
	cmpq	$0, hrdbf_wa_tab+33224(%rsi)
	je	.L2339
	cmpq	$0, hrdbf_wa_tab+33240(%rsi)
	je	.L2339
	addq	$hrdbf_wa_tab+37392, %rsi
	movq	%rbp, %rdi
	call	hrntx_file_flush.part.0
	testl	%eax, %eax
	jne	.L2355
.L2339:
	imulq	$41568, %rbx, %r8
	movq	$0, hrdbf_wa_tab(%r12)
	movq	$0, 8(%rbp)
	movq	$0, 16(%rbp)
	addq	$hrdbf_wa_tab, %r8
	movq	$0, 24(%rbp)
	xorl	%ebp, %ebp
	movq	33224(%r8), %rdi
	testq	%rdi, %rdi
	je	.L2340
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
	js	.L2340
	movq	$0, 33224(%r8)
	xorl	%ebp, %ebp
	movq	$0, 33240(%r8)
.L2340:
	imulq	$41568, %rbx, %rbx
	addq	$hrdbf_wa_tab, %rbx
	movq	33232(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L2341
	movq	33248(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2342
	movq	$0, 33232(%rbx)
	movq	$0, 33248(%rbx)
.L2341:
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
	jne	.L2344
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
.L2355:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
.L2342:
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
.L2344:
	movl	$.LC82, %edi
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
.L2357:
	movl	%ebx, hrdbf_wa_cur(%rip)
	addl	$1, %ebx
	call	hrdbf_app_close
	cmpl	$8, %ebx
	jne	.L2357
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
	ja	.L2361
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.L2363
	.p2align 4,,10
	.p2align 3
.L2362:
	movzbl	(%rdi,%rax), %edx
	addq	$1, %rax
	movb	%dl, hrdbf_app_stage-1(%rax)
	cmpq	%rax, %rsi
	jne	.L2362
.L2363:
	movq	%rsi, hrdbf_app_stage_len(%rip)
	movl	$1, hrdbf_app_stage_set(%rip)
	ret
.L2361:
	movl	$.LC76, %edi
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
.LC83:
	.string	"hbc: DBF SELECT outside the 8 supported workareas\n"
	.align 8
.LC84:
	.string	"hbc: DBF SELECT 0 with all 8 supported workareas open\n"
	.text
	.p2align 4
	.globl	hrdbf_app_select
	.type	hrdbf_app_select, @function
hrdbf_app_select:
	endbr64
	testq	%rdi, %rdi
	jne	.L2372
	movl	$hrdbf_wa_tab+40, %eax
	.p2align 4,,10
	.p2align 3
.L2374:
	cmpb	$0, (%rax)
	je	.L2373
	addl	$1, %edi
	addq	$41568, %rax
	cmpl	$8, %edi
	jne	.L2374
	movl	$.LC84, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2372:
	leaq	-1(%rdi), %rax
	cmpq	$7, %rax
	ja	.L2380
	subl	$1, %edi
.L2373:
	movl	%edi, hrdbf_wa_cur(%rip)
	ret
.L2380:
	movl	$.LC83, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_select, .-hrdbf_app_select
	.p2align 4
	.globl	hrdbf_app_alias_area
	.type	hrdbf_app_alias_area, @function
hrdbf_app_alias_area:
	endbr64
	xorl	%ecx, %ecx
	xorl	%r10d, %r10d
	jmp	.L2387
	.p2align 4,,10
	.p2align 3
.L2382:
	addl	$1, %r10d
	addq	$41568, %rcx
	cmpl	$8, %r10d
	je	.L2394
.L2387:
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.L2382
	cmpq	%rsi, hrdbf_wa_tab+41560(%rcx)
	jne	.L2382
	testq	%rsi, %rsi
	je	.L2383
	xorl	%edx, %edx
	jmp	.L2386
	.p2align 4,,10
	.p2align 3
.L2395:
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	je	.L2383
.L2386:
	movzbl	(%rdi,%rdx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	cmpb	%al, hrdbf_wa_tab+41496(%rdx,%rcx)
	je	.L2395
	cmpq	%rsi, %rdx
	jne	.L2382
.L2383:
	leal	1(%r10), %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2394:
	xorl	%eax, %eax
	ret
	.size	hrdbf_app_alias_area, .-hrdbf_app_alias_area
	.section	.rodata.str1.8
	.align 8
.LC85:
	.string	"hbc: DBF SELECT: alias is not open\n"
	.text
	.p2align 4
	.globl	hrdbf_app_select_alias
	.type	hrdbf_app_select_alias, @function
hrdbf_app_select_alias:
	endbr64
	call	hrdbf_app_alias_area
	testq	%rax, %rax
	je	.L2398
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	ret
.L2398:
	movl	$.LC85, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_select_alias, .-hrdbf_app_select_alias
	.p2align 4
	.globl	hrdbf_app_alias_enter
	.type	hrdbf_app_alias_enter, @function
hrdbf_app_alias_enter:
	endbr64
	call	hrdbf_app_alias_area
	testq	%rax, %rax
	je	.L2399
	movl	hrdbf_wa_cur(%rip), %edx
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	leaq	1(%rdx), %rax
.L2399:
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
.LC86:
	.string	""
	.section	.rodata.str1.8
	.align 8
.LC87:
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
	jne	.L2407
	movl	%eax, %edi
	imulq	$41568, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	jne	.L2414
.L2412:
	xorl	%esi, %esi
	movl	$.LC86, %edi
.L2409:
	call	*%rdx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.L2415
	movl	$4, %eax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L2407:
	subq	$1, %rdi
	cmpq	$7, %rdi
	ja	.L2412
	imulq	$41568, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	je	.L2412
.L2414:
	movq	41560(%rdi), %rsi
	addq	$41496, %rdi
	jmp	.L2409
.L2415:
	movl	$.LC87, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_alias, .-hrdbf_app_alias
	.p2align 4
	.globl	hrdbf_app_setdel
	.type	hrdbf_app_setdel, @function
hrdbf_app_setdel:
	endbr64
	movslq	hrdbf_app_set_del(%rip), %rax
	testq	%rdi, %rdi
	js	.L2416
	setne	%dl
	movzbl	%dl, %edx
	movl	%edx, hrdbf_app_set_del(%rip)
.L2416:
	ret
	.size	hrdbf_app_setdel, .-hrdbf_app_setdel
	.section	.rodata.str1.8
	.align 8
.LC88:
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
	je	.L2431
	movl	hrdbf_app_set_del(%rip), %r8d
	movl	$0, 33272(%rdi)
	testl	%r8d, %r8d
	jne	.L2432
	cmpq	$0, 33192(%rdi)
	je	.L2427
	movl	33276(%rdi), %ecx
	testl	%ecx, %ecx
	jne	.L2428
.L2427:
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
.L2428:
	movq	$0, 33264(%rdi)
	call	hrdbf_app_order_sync
	movl	33216(%rdi), %eax
	testl	%eax, %eax
	sete	38(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.L2432:
	cmpq	$0, 33192(%rdi)
	je	.L2421
	movl	33276(%rdi), %esi
	testl	%esi, %esi
	jne	.L2422
.L2421:
	imulq	$41568, %rax, %rcx
	movl	hrdbf_wa_tab+16(%rcx), %edi
	testq	%rdi, %rdi
	je	.L2429
	movzwl	hrdbf_wa_tab+32(%rcx), %edx
	movzwl	hrdbf_wa_tab+34(%rcx), %r8d
	addq	hrdbf_wa_tab(%rcx), %rdx
	movl	$1, %ecx
	jmp	.L2424
	.p2align 4,,10
	.p2align 3
.L2425:
	leaq	1(%rcx), %rsi
	addq	%r8, %rdx
	cmpq	%rdi, %rcx
	je	.L2433
	movq	%rsi, %rcx
.L2424:
	cmpb	$42, (%rdx)
	je	.L2425
	cmpq	%rdi, %rcx
	seta	%dl
.L2423:
	imulq	$41568, %rax, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movb	%dl, hrdbf_wa_tab+39(%rax)
	movb	%dl, hrdbf_wa_tab+38(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L2433:
	cmpq	%rcx, %rsi
	movq	%rsi, %rcx
	seta	%dl
	jmp	.L2423
.L2429:
	movl	$1, %edx
	movl	$1, %ecx
	jmp	.L2423
.L2431:
	movl	$.LC66, %edi
	call	hrdbf_app_fail
.L2422:
	movl	$.LC88, %edi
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
	je	.L2449
	movl	$0, 33272(%rax)
	movl	hrdbf_app_set_del(%rip), %esi
	testl	%esi, %esi
	jne	.L2450
	cmpq	$0, 33192(%rax)
	je	.L2441
	movl	33276(%rax), %edx
	testl	%edx, %edx
	je	.L2441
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
.L2441:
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
.L2450:
	cmpq	$0, 33192(%rax)
	je	.L2437
	movl	33276(%rax), %ecx
	testl	%ecx, %ecx
	jne	.L2451
.L2437:
	imulq	$41568, %rdi, %rax
	movl	hrdbf_wa_tab+16(%rax), %r9d
	leaq	hrdbf_wa_tab(%rax), %rdx
	movq	%r9, %rcx
	jmp	.L2439
	.p2align 4,,10
	.p2align 3
.L2453:
	movzwl	34(%rdx), %eax
	movzwl	32(%rdx), %r8d
	leaq	-1(%rcx), %rsi
	imulq	%rsi, %rax
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%r8)
	jne	.L2452
	movq	%rsi, %rcx
.L2439:
	testq	%rcx, %rcx
	jne	.L2453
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
.L2452:
	imulq	$41568, %rdi, %rdi
	xorl	%eax, %eax
	movq	%rcx, 24(%rdx)
	movb	$0, 39(%rdx)
	movb	%al, hrdbf_wa_tab+38(%rdi)
	ret
.L2449:
	movl	$.LC66, %edi
	call	hrdbf_app_fail
.L2451:
	movl	$.LC88, %edi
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
	je	.L2496
	movl	hrdbf_app_set_del(%rip), %r8d
	movl	$0, 33272(%rax)
	testl	%r8d, %r8d
	jne	.L2497
	cmpq	$0, 33192(%rax)
	je	.L2469
	movl	33276(%rax), %edx
	testl	%edx, %edx
	je	.L2469
	testq	%rdi, %rdi
	je	.L2454
	movb	$0, 38(%rax)
	jle	.L2471
	movl	33216(%rax), %edx
	movq	33264(%rax), %rcx
	movq	%rdx, %rdi
	subq	33264(%rax), %rdi
	addq	%rsi, %rcx
	cmpq	%rsi, %rdi
	cmovnb	%rcx, %rdx
	movq	%rdx, 33264(%rax)
.L2473:
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.L2469:
	imulq	$41568, %r9, %rdi
	addq	$hrdbf_wa_tab, %rdi
	jmp	hrdbf_skip
	.p2align 4,,10
	.p2align 3
.L2497:
	cmpq	$0, 33192(%rax)
	je	.L2457
	movl	33276(%rax), %edi
	testl	%edi, %edi
	jne	.L2498
.L2457:
	testq	%rsi, %rsi
	jne	.L2499
.L2454:
	ret
	.p2align 4,,10
	.p2align 3
.L2499:
	imulq	$41568, %r9, %rdx
	movq	%rsi, %r8
	addq	$hrdbf_wa_tab, %rdx
	movb	$0, 38(%rdx)
	testq	%rsi, %rsi
	jle	.L2459
	movl	16(%rdx), %edi
	movq	24(%rdx), %rcx
	.p2align 4,,10
	.p2align 3
.L2477:
	cmpq	%rcx, %rdi
	jnb	.L2460
	jmp	.L2500
	.p2align 4,,10
	.p2align 3
.L2502:
	movzwl	34(%rdx), %eax
	imulq	%rsi, %rax
	movzwl	32(%rdx), %esi
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%rsi)
	jne	.L2501
.L2460:
	movq	%rcx, %rsi
	addq	$1, %rcx
	cmpq	%rcx, %rdi
	jnb	.L2502
	imulq	$41568, %r9, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movb	$1, hrdbf_wa_tab+39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L2471:
	movq	%rdi, %rcx
	movq	33264(%rax), %rdx
	negq	%rcx
	cmpq	%rcx, %rdx
	jnb	.L2474
	movq	$0, 33264(%rax)
	movb	$1, 38(%rax)
	jmp	.L2473
	.p2align 4,,10
	.p2align 3
.L2501:
	movq	%rcx, 24(%rdx)
	subq	$1, %r8
	jne	.L2477
.L2494:
	movb	$0, 39(%rdx)
	ret
.L2474:
	addq	%rdi, %rdx
	movq	%rdx, 33264(%rax)
	jmp	.L2473
.L2459:
	movl	16(%rdx), %edi
	movq	24(%rdx), %rcx
	negq	%rsi
	leal	1(%rdi), %r10d
	.p2align 4,,10
	.p2align 3
.L2475:
	cmpq	%r10, %rcx
	cmova	%r10, %rcx
	jmp	.L2466
	.p2align 4,,10
	.p2align 3
.L2463:
	movzwl	34(%rdx), %eax
	subq	$2, %r8
	imulq	%r8, %rax
	movzwl	32(%rdx), %r8d
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%r8)
	jne	.L2503
.L2466:
	movq	%rcx, %r8
	subq	$1, %rcx
	jne	.L2463
	movl	%edi, %edx
	testq	%rdx, %rdx
	je	.L2479
	imulq	$41568, %r9, %rcx
	leaq	1(%rdx), %r8
	movzwl	hrdbf_wa_tab+32(%rcx), %eax
	movzwl	hrdbf_wa_tab+34(%rcx), %esi
	addq	hrdbf_wa_tab(%rcx), %rax
	movl	$1, %ecx
	jmp	.L2465
	.p2align 4,,10
	.p2align 3
.L2468:
	leaq	1(%rcx), %rdi
	addq	%rsi, %rax
	cmpq	%rcx, %rdx
	je	.L2480
	movq	%rdi, %rcx
.L2465:
	cmpb	$42, (%rax)
	je	.L2468
.L2464:
	imulq	$41568, %r9, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movl	$1, %ecx
	movw	%cx, hrdbf_wa_tab+38(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L2503:
	movq	%rcx, 24(%rdx)
	subq	$1, %rsi
	jne	.L2475
	jmp	.L2494
.L2500:
	imulq	$41568, %r9, %r9
	movb	$1, hrdbf_wa_tab+39(%r9)
	ret
.L2479:
	movl	$1, %ecx
	jmp	.L2464
.L2480:
	movq	%r8, %rcx
	jmp	.L2464
.L2496:
	movl	$.LC66, %edi
	call	hrdbf_app_fail
.L2498:
	movl	$.LC88, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_skip, .-hrdbf_app_skip
	.section	.rodata.str1.8
	.align 8
.LC89:
	.string	"hbc: CDX direct character key field width must be <=240\n"
	.align 8
.LC90:
	.string	"hbc: DBF index read-only open rejected (subset, format, DBF mismatch, size or I/O)\n"
	.align 8
.LC91:
	.string	"hbc: DBF index filename length outside supported range\n"
	.align 8
.LC92:
	.string	"hbc: DBF index filename contains NUL\n"
	.align 8
.LC93:
	.string	"hbc: structural CDX on a readonly=.F. open is outside this increment (index maintenance)\n"
	.align 8
.LC94:
	.string	"hbc: structural CDX present but not admitted (one tag, subset, size or format)\n"
	.align 8
.LC95:
	.string	"hbc: structural CDX on a shared=.T. open is outside this increment (index lock protocol)\n"
	.align 8
.LC96:
	.string	"hbc: DBF index on a shared=.T. open is outside this increment (index lock protocol)\n"
	.align 8
.LC97:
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
	je	.L2566
	leaq	-1(%rsi), %rax
	movq	%rsi, %rbx
	cmpq	$4090, %rax
	ja	.L2567
	xorl	%edx, %edx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2506:
	movzbl	(%rdi,%rax), %ecx
	testb	%cl, %cl
	je	.L2568
	movb	%cl, (%rsp,%rax)
	addq	$1, %rax
	cmpb	$47, %cl
	cmove	%rax, %rdx
	cmpq	%rbx, %rax
	jne	.L2506
	movq	%rbx, %rax
	xorl	%ecx, %ecx
	cmpq	%rbx, %rdx
	jnb	.L2509
	movl	$1, %esi
	.p2align 4,,10
	.p2align 3
.L2511:
	cmpb	$46, (%rdi,%rdx)
	cmove	%rdx, %rax
	cmove	%esi, %ecx
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	jne	.L2511
.L2509:
	imulq	$41568, %r8, %r10
	movl	hrdbf_wa_tab+33280(%r10), %r9d
	testl	%r9d, %r9d
	jne	.L2569
.L2512:
	imulq	$41568, %r8, %rax
	leaq	hrdbf_wa_tab(%rax), %rdx
	movl	hrdbf_wa_tab+41492(%rax), %eax
	testl	%eax, %eax
	jne	.L2570
	cmpq	$0, 33192(%rdx)
	jne	.L2571
	testl	%ecx, %ecx
	je	.L2572
.L2523:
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
	je	.L2525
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
	js	.L2573
	movq	33232(%r10), %rdi
	movq	$0, 33224(%r10)
	movq	$0, 33240(%r10)
	testq	%rdi, %rdi
	je	.L2530
	movq	33248(%r10), %rsi
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2533
.L2565:
	movq	$0, 33232(%r10)
	movq	$0, 33248(%r10)
.L2530:
	movl	%r9d, %ecx
	movq	%r10, %rdx
	movq	%rsp, %rsi
	movq	%rbp, %rdi
	call	hrntx_file_open.part.0
	testl	%eax, %eax
	jne	.L2574
	movl	hrdbf_wa_cur(%rip), %esi
	xorl	%eax, %eax
	imulq	$41568, %rsi, %rcx
	.p2align 4,,10
	.p2align 3
.L2534:
	movzbl	(%rsp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37392(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %rbx
	jne	.L2534
	imulq	$41568, %rsi, %rsi
	movl	$1, hrdbf_wa_tab+33276(%rsi)
	call	hrdbf_app_top
.L2563:
	addq	$4104, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L2569:
	cmpq	%rax, hrdbf_wa_tab+37384(%r10)
	jne	.L2512
	testq	%rax, %rax
	je	.L2513
	movl	$1, %r11d
	xorl	%esi, %esi
	xorl	%r13d, %r13d
	.p2align 4,,10
	.p2align 3
.L2516:
	movzbl	(%rdi,%rsi), %edx
	leal	-97(%rdx), %r12d
	leal	-32(%rdx), %ebp
	cmpb	$26, %r12b
	cmovb	%ebp, %edx
	cmpb	%dl, hrdbf_wa_tab+33284(%r10,%rsi)
	cmovne	%r13d, %r11d
	addq	$1, %rsi
	cmpq	%rax, %rsi
	jne	.L2516
	testl	%r11d, %r11d
	je	.L2512
.L2513:
	imulq	$41568, %r8, %rdx
	movl	hrdbf_wa_tab+41488(%rdx), %eax
	addq	$hrdbf_wa_tab, %rdx
	cmpl	$1, %eax
	je	.L2575
	cmpl	$2, %eax
	je	.L2576
	cmpl	$3, %eax
	je	.L2577
	cmpl	$4, %eax
	jne	.L2512
	movl	$.LC95, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2572:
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
	jmp	.L2523
	.p2align 4,,10
	.p2align 3
.L2573:
	movq	33232(%r10), %rdi
	testq	%rdi, %rdi
	je	.L2533
	movq	33248(%r10), %rsi
	movq	%r8, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2533
	movq	$0, 33232(%r10)
	movl	$.LC90, %edi
	movq	$0, 33248(%r10)
.L2528:
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2525:
	movq	33232(%r10), %rdi
	testq	%rdi, %rdi
	je	.L2530
	movq	33248(%r10), %rsi
	movl	$11, %eax
	movq	%r12, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L2565
.L2533:
	movl	$.LC90, %edi
	jmp	.L2528
	.p2align 4,,10
	.p2align 3
.L2575:
	movl	$1, 33276(%rdx)
	call	hrdbf_app_top
	jmp	.L2563
.L2568:
	movl	$.LC92, %edi
	call	hrdbf_app_fail
.L2576:
	movl	$.LC93, %edi
	call	hrdbf_app_fail
.L2567:
	movl	$.LC91, %edi
	call	hrdbf_app_fail
.L2574:
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$41568, %rdx, %rdx
	cmpl	$0, hrdbf_wa_tab+33280(%rdx)
	je	.L2533
	cmpl	$3, %eax
	jne	.L2533
	movl	$.LC89, %edi
	jmp	.L2528
.L2570:
	movl	$.LC96, %edi
	call	hrdbf_app_fail
.L2577:
	movl	$.LC94, %edi
	call	hrdbf_app_fail
.L2566:
	movl	$.LC66, %edi
	call	hrdbf_app_fail
.L2571:
	movl	$.LC97, %edi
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
	je	.L2598
	leaq	hrdbf_wa_tab(%rsi), %rax
	leaq	33192(%rsi), %r12
	movl	33256(%rax), %edx
	leaq	hrdbf_wa_tab+33192(%rsi), %rbp
	testl	%edx, %edx
	je	.L2580
	cmpq	$0, 33224(%rax)
	je	.L2580
	cmpq	$0, 33240(%rax)
	je	.L2580
	addq	$hrdbf_wa_tab+37392, %rsi
	movq	%rbp, %rdi
	call	hrntx_file_flush.part.0
	testl	%eax, %eax
	jne	.L2599
.L2580:
	imulq	$41568, %rbx, %r8
	movq	$0, hrdbf_wa_tab(%r12)
	movq	$0, 8(%rbp)
	movq	$0, 16(%rbp)
	addq	$hrdbf_wa_tab, %r8
	movq	$0, 24(%rbp)
	movq	33224(%r8), %r10
	testq	%r10, %r10
	je	.L2581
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
	js	.L2582
	movq	33232(%r8), %rdi
	movq	$0, 33224(%r8)
	movq	$0, 33240(%r8)
	testq	%rdi, %rdi
	je	.L2600
	movq	33248(%r8), %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2588
.L2597:
	movq	$0, 33232(%r8)
	movl	hrdbf_wa_cur(%rip), %ebx
	movq	$0, 33248(%r8)
.L2587:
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
.L2582:
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.L2588
	movq	33248(%r8), %rsi
	movq	%r9, %rax
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	js	.L2588
	movq	$0, 33232(%r8)
	movq	$0, 33248(%r8)
.L2588:
	movl	$.LC74, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2581:
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.L2587
	movq	33248(%r8), %rsi
	movl	$11, %eax
	movq	%r10, %rdx
#APP
# 12 "runtime/hrdbf_file_linux.c" 1
	syscall
# 0 "" 2
#NO_APP
	testq	%rax, %rax
	jns	.L2597
	jmp	.L2588
	.p2align 4,,10
	.p2align 3
.L2600:
	movl	hrdbf_wa_cur(%rip), %ebx
	jmp	.L2587
.L2599:
	movl	$.LC81, %edi
	call	hrdbf_app_fail
.L2598:
	movl	$.LC66, %edi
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
	je	.L2603
	xorl	%eax, %eax
	testq	%rdi, %rdi
	setne	%al
	movl	%eax, 33272(%rdx)
	ret
.L2603:
	movl	$.LC66, %edi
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
	je	.L2606
	movl	33272(%rdx), %eax
	ret
.L2606:
	movl	$.LC66, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_found, .-hrdbf_app_found
	.section	.rodata.str1.8
	.align 8
.LC98:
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
	je	.L2614
	leaq	hrdbf_wa_tab(%rax), %rbx
	cmpq	$0, 33192(%rbx)
	je	.L2609
	movl	33276(%rbx), %r8d
	testl	%r8d, %r8d
	je	.L2609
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
	jne	.L2611
	movl	33216(%rbx), %eax
	testl	%eax, %eax
	sete	%al
.L2611:
	imulq	$41568, %rbp, %rbp
	movb	%al, hrdbf_wa_tab+38(%rbp)
	movslq	12(%rsp), %rax
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	ret
.L2609:
	movl	$.LC98, %edi
	call	hrdbf_app_fail
.L2614:
	movl	$.LC66, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_seek, .-hrdbf_app_seek
	.section	.rodata.str1.8
	.align 8
.LC99:
	.string	"hbc: DBF index seek expects a character key value\n"
	.text
	.p2align 4
	.globl	hrdbf_app_seek_dyn
	.type	hrdbf_app_seek_dyn, @function
hrdbf_app_seek_dyn:
	endbr64
	pushq	%r13
	movq	%rdi, %rax
	movq	%rsi, %rdi
	movq	%rcx, %r13
	pushq	%r12
	subq	$296, %rsp
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$41568, %rsi, %rcx
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.L2653
	leaq	hrdbf_wa_tab(%rcx), %r8
	cmpq	$0, 33192(%r8)
	je	.L2617
	movl	33276(%r8), %r9d
	testl	%r9d, %r9d
	je	.L2617
	movq	%rdx, %r12
	movzbl	%al, %edx
	leal	-2(%rdx), %r9d
	andl	$-3, %r9d
	je	.L2654
	testl	%edx, %edx
	je	.L2632
	cmpl	$9, %edx
	je	.L2632
	cmpl	$5, %edx
	je	.L2655
	cmpl	$12, %edx
	je	.L2656
	movl	hrdbf_wa_tab+33216(%rcx), %eax
	movl	$0, 33272(%r8)
	movq	%rax, 33264(%r8)
	movq	%rax, %rdi
	call	hrdbf_app_order_sync
	orl	33280(%r8), %edi
	sete	38(%r8)
	addq	$296, %rsp
	xorl	%eax, %eax
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L2654:
	testq	%rdi, %rdi
	je	.L2657
	movq	-8(%rdi), %rsi
	addq	$296, %rsp
	movq	%r13, %rcx
	movq	%r12, %rdx
	popq	%r12
	popq	%r13
	jmp	hrdbf_app_seek
	.p2align 4,,10
	.p2align 3
.L2656:
	movzbl	%ah, %eax
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rdi, %xmm0
	leal	-1(%rax), %edx
	testl	%eax, %eax
	je	.L2630
	movsd	.LC0(%rip), %xmm1
	.p2align 4,,10
	.p2align 3
.L2631:
	divsd	%xmm1, %xmm0
	subl	$1, %edx
	jnb	.L2631
.L2630:
	comisd	.LC100(%rip), %xmm0
	movabsq	$9223372036854775807, %rdi
	ja	.L2632
.L2652:
	movsd	.LC101(%rip), %xmm1
	addq	$1, %rdi
	comisd	%xmm0, %xmm1
	jbe	.L2658
.L2632:
	imulq	$41568, %rsi, %rsi
	movq	%rsp, %rdx
	movzwl	hrdbf_wa_tab+33220(%rsi), %esi
	call	hrdbf_app_pad_ll
	movq	%r13, %rcx
	movq	%r12, %rdx
	movq	%rsp, %rdi
	movq	%rax, %rsi
	call	hrdbf_app_seek
	addq	$296, %rsp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L2655:
	testq	%rax, %rax
	js	.L2659
.L2625:
	movq	%rdi, %xmm0
	comisd	.LC100(%rip), %xmm0
	movabsq	$9223372036854775807, %rdi
	ja	.L2632
	jmp	.L2652
	.p2align 4,,10
	.p2align 3
.L2658:
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.L2660
	addsd	.LC102(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.L2632
	.p2align 4,,10
	.p2align 3
.L2659:
	movq	(%rdi), %rdi
	jmp	.L2625
	.p2align 4,,10
	.p2align 3
.L2660:
	subsd	.LC102(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.L2632
.L2617:
	movl	$.LC98, %edi
	call	hrdbf_app_fail
.L2653:
	movl	$.LC66, %edi
	call	hrdbf_app_fail
.L2657:
	movl	$.LC99, %edi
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
	je	.L2663
	movq	24(%rdx), %rax
	ret
.L2663:
	movl	$.LC66, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_recno, .-hrdbf_app_recno
	.p2align 4
	.globl	hrdbf_app_lastrec
	.type	hrdbf_app_lastrec, @function
hrdbf_app_lastrec:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L2666
	movl	16(%rdx), %eax
	ret
.L2666:
	movl	$.LC66, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_lastrec, .-hrdbf_app_lastrec
	.p2align 4
	.globl	hrdbf_app_fcount
	.type	hrdbf_app_fcount, @function
hrdbf_app_fcount:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.L2669
	movzwl	36(%rdx), %eax
	ret
.L2669:
	movl	$.LC66, %edi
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
	je	.L2676
	movl	$0, 33272(%rcx)
	testq	%rdi, %rdi
	jle	.L2672
	movl	16(%rcx), %ecx
	xorl	%edx, %edx
	cmpq	%rdi, %rcx
	jb	.L2672
.L2673:
	imulq	$41568, %rax, %rax
	addq	$hrdbf_wa_tab, %rax
	cmpq	$0, 33192(%rax)
	movq	%rdi, 24(%rax)
	movb	%dl, 39(%rax)
	movb	%dl, 38(%rax)
	je	.L2670
	movl	33276(%rax), %eax
	testl	%eax, %eax
	jne	.L2677
.L2670:
	ret
	.p2align 4,,10
	.p2align 3
.L2672:
	imulq	$41568, %rax, %rdx
	movl	hrdbf_wa_tab+16(%rdx), %edi
	movl	$1, %edx
	addq	$1, %rdi
	jmp	.L2673
	.p2align 4,,10
	.p2align 3
.L2677:
	jmp	hrdbf_app_cursor_replant
.L2676:
	movl	$.LC66, %edi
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
	je	.L2687
	testq	%rdi, %rdi
	jle	.L2680
	cmpq	$0, 33192(%rcx)
	je	.L2688
	cmpq	$1, %rdi
	jne	.L2680
	movl	$1, 33276(%rcx)
	movq	24(%rcx), %rdi
	jmp	hrdbf_app_cursor_replant
	.p2align 4,,10
	.p2align 3
.L2688:
	movl	41488(%rcx), %edx
	cmpl	$2, %edx
	je	.L2689
	cmpl	$3, %edx
	je	.L2690
	cmpl	$4, %edx
	je	.L2691
.L2680:
	imulq	$41568, %rax, %rax
	movl	$0, hrdbf_wa_tab+33276(%rax)
	ret
.L2687:
	movl	$.LC66, %edi
	call	hrdbf_app_fail
.L2691:
	movl	$.LC95, %edi
	call	hrdbf_app_fail
.L2690:
	movl	$.LC94, %edi
	call	hrdbf_app_fail
.L2689:
	movl	$.LC93, %edi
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
	je	.L2694
	movzbl	38(%rdx), %eax
	ret
.L2694:
	movl	$.LC66, %edi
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
	je	.L2697
	movzbl	39(%rdx), %eax
	ret
.L2697:
	movl	$.LC66, %edi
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
	je	.L2702
	movq	24(%rcx), %rdx
	movl	16(%rcx), %esi
	xorl	%r8d, %r8d
	cmpq	%rsi, %rdx
	ja	.L2698
	movzwl	34(%rcx), %esi
	subq	$1, %rdx
	movzwl	32(%rcx), %ecx
	xorl	%r8d, %r8d
	imulq	%rsi, %rdx
	addq	hrdbf_wa_tab(%rax), %rdx
	cmpb	$42, (%rdx,%rcx)
	sete	%r8b
.L2698:
	movq	%r8, %rax
	ret
.L2702:
	movl	$.LC66, %edi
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
	je	.L2705
	movzwl	hrdbf_wa_tab+36(%rdx), %ebx
	movq	%rdi, %r11
	movq	%rsi, %r9
	testl	%ebx, %ebx
	je	.L2707
	imulq	$2598, %rax, %rax
	xorl	%r10d, %r10d
	salq	$4, %rax
	leaq	hrdbf_wa_tab+64(%rax), %rsi
	.p2align 4,,10
	.p2align 3
.L2717:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2708:
	cmpb	$0, (%rsi,%rax)
	je	.L2709
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L2708
.L2709:
	cmpq	%rax, %r9
	je	.L2727
.L2711:
	addl	$1, %r10d
	addq	$16, %rsi
	cmpl	%r10d, %ebx
	jne	.L2717
.L2707:
	movq	%r9, %rsi
	movq	%r11, %rdi
	call	hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.L2727:
	testq	%r9, %r9
	je	.L2712
	xorl	%ecx, %ecx
	jmp	.L2716
	.p2align 4,,10
	.p2align 3
.L2728:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.L2712
.L2716:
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
	je	.L2728
	cmpq	%rcx, %r9
	jne	.L2711
.L2712:
	addq	$8, %rsp
	movq	%rbp, %rsi
	leal	1(%r10), %edi
	popq	%rbx
	popq	%rbp
	jmp	hrdbf_app_get_ord
.L2705:
	movl	$.LC66, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_get_name, .-hrdbf_app_get_name
	.section	.rodata.str1.8
	.align 8
.LC103:
	.string	"hbc: DBF field write requires a readonly=.F. open\n"
	.align 8
.LC104:
	.string	"hbc: DBF field ordinal outside the open area\n"
	.align 8
.LC105:
	.string	"hbc: DBF memo write requires a writable memo table open\n"
	.align 8
.LC106:
	.string	"hbc: DBF memo write commit failed\n"
	.align 8
.LC107:
	.string	"hbc: DBF field write type mismatch\n"
	.align 8
.LC108:
	.string	"hbc: DBF field write encoding rejected\n"
	.align 8
.LC109:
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
	je	.L2795
	leaq	hrdbf_wa_tab(%rax), %r13
	movl	32992(%r13), %eax
	testl	%eax, %eax
	je	.L2796
	movq	%rdi, %r12
	testq	%rdi, %rdi
	jle	.L2732
	movzwl	36(%r13), %eax
	cmpq	%rdi, %rax
	jl	.L2732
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
	cmpb	$76, %al
	je	.L2734
	ja	.L2735
	cmpb	$68, %al
	je	.L2736
	cmpb	$70, %al
	jne	.L2797
.L2737:
	cmpl	$12, %edi
	je	.L2798
	testl	%edi, %edi
	je	.L2767
	cmpl	$9, %edi
	je	.L2767
	cmpl	$5, %edi
	je	.L2799
	.p2align 4,,10
	.p2align 3
.L2755:
	cmpl	$1, %edi
	jne	.L2739
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_blank
.L2747:
	cmpl	$3, %eax
	je	.L2739
	testl	%eax, %eax
	jne	.L2800
.L2757:
	imulq	$41568, %rbx, %rbx
	movq	%r13, %rdi
	addq	$hrdbf_wa_tab, %rbx
	movq	24(%rbx), %rsi
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.L2801
	cmpq	$0, 33192(%rbx)
	je	.L2729
	movzwl	33222(%rbx), %eax
	addq	$1, %rax
	cmpq	%r12, %rax
	je	.L2802
.L2729:
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L2735:
	cmpb	$77, %al
	jne	.L2803
	leal	-2(%rdi), %eax
	andl	$-3, %eax
	je	.L2804
	cmpl	$1, %edi
	jne	.L2739
	xorl	%edx, %edx
.L2791:
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_memo_ptr
	jmp	.L2747
.L2797:
	cmpb	$67, %al
	jne	.L2739
	leal	-2(%rdi), %eax
	andl	$-3, %eax
	jne	.L2755
	imulq	$2598, %rbx, %rax
	leaq	4(%rsi,%rax), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+12(%rax), %edx
	movzwl	hrdbf_wa_tab+14(%rax), %ecx
	movq	-8(%r8), %rax
	addq	%rbp, %rcx
	cmpq	%rax, %rdx
	cmovbe	%rdx, %rax
	testq	%rax, %rax
	je	.L2742
	movq	%rcx, %rdi
	leaq	(%r8,%rax), %r9
	subq	%r8, %rdi
	.p2align 4,,10
	.p2align 3
.L2743:
	movzbl	(%r8), %edx
	movb	%dl, (%rdi,%r8)
	addq	$1, %r8
	cmpq	%r8, %r9
	jne	.L2743
	imulq	$2598, %rbx, %rdx
	leaq	4(%rsi,%rdx), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+12(%rdx), %edx
.L2742:
	cmpq	%rdx, %rax
	jnb	.L2757
	imulq	$2598, %rbx, %rdx
	leaq	4(%rsi,%rdx), %rsi
	salq	$4, %rsi
	addq	$hrdbf_wa_tab, %rsi
	.p2align 4,,10
	.p2align 3
.L2745:
	movb	$32, (%rcx,%rax)
	movzbl	12(%rsi), %edx
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.L2745
	jmp	.L2757
	.p2align 4,,10
	.p2align 3
.L2803:
	cmpb	$78, %al
	je	.L2737
.L2739:
	movl	$.LC107, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2804:
	movq	-8(%r8), %rdx
	testq	%rdx, %rdx
	je	.L2791
	cmpb	$0, 33024(%r13)
	je	.L2761
	leaq	12(%rsp), %rcx
	movq	%r8, %rsi
	movq	%r13, %rdi
	call	hrdbf_file_write_memo.part.0
	cmpl	$6, %eax
	je	.L2761
	testl	%eax, %eax
	jne	.L2805
	movl	12(%rsp), %edx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_memo_ptr
	jmp	.L2747
	.p2align 4,,10
	.p2align 3
.L2736:
	cmpl	$11, %edi
	jne	.L2755
	movl	%r8d, %edx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_date
	jmp	.L2747
	.p2align 4,,10
	.p2align 3
.L2734:
	cmpl	$3, %edi
	jne	.L2755
	cmpq	$1, %r8
	movzwl	14(%r14), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, 0(%rbp,%rdx)
	jmp	.L2757
	.p2align 4,,10
	.p2align 3
.L2802:
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	jmp	hrdbf_app_rebuild_index
	.p2align 4,,10
	.p2align 3
.L2767:
	xorl	%ecx, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_number_scaled
	jmp	.L2747
	.p2align 4,,10
	.p2align 3
.L2798:
	movzbl	%ch, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_number_scaled
	jmp	.L2747
	.p2align 4,,10
	.p2align 3
.L2799:
	testq	%rcx, %rcx
	jns	.L2752
	movq	(%r8), %r8
.L2752:
	movq	%r8, %xmm0
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call	hrdbf_write_number_double
	jmp	.L2747
	.p2align 4,,10
	.p2align 3
.L2761:
	movl	$.LC105, %edi
	call	hrdbf_app_fail
.L2732:
	movl	$.LC104, %edi
	call	hrdbf_app_fail
.L2800:
	movl	$.LC108, %edi
	call	hrdbf_app_fail
.L2801:
	movl	$.LC109, %edi
	call	hrdbf_app_fail
.L2795:
	movl	$.LC66, %edi
	call	hrdbf_app_fail
.L2796:
	movl	$.LC103, %edi
	call	hrdbf_app_fail
.L2805:
	movl	$.LC106, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_fieldput, .-hrdbf_app_fieldput
	.section	.rodata.str1.8
	.align 8
.LC110:
	.string	"hbc: DBF delete/recall requires a readonly=.F. open\n"
	.align 8
.LC111:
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
	je	.L2813
	movl	32992(%rdi), %eax
	testl	%eax, %eax
	je	.L2814
	movq	24(%rdi), %rax
	movl	16(%rdi), %edx
	cmpq	%rdx, %rax
	jbe	.L2815
.L2806:
	ret
	.p2align 4,,10
	.p2align 3
.L2815:
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	32960(%rdi), %rax
	movb	$42, (%rax,%rdx)
	movq	24(%rdi), %rsi
	call	hrdbf_file_write_record
	testl	%eax, %eax
	je	.L2806
	movl	$.LC111, %edi
	call	hrdbf_app_fail
.L2814:
	movl	$.LC110, %edi
	call	hrdbf_app_fail
.L2813:
	movl	$.LC66, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_delete, .-hrdbf_app_delete
	.section	.rodata.str1.8
	.align 8
.LC112:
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
	je	.L2823
	movl	32992(%rdi), %eax
	testl	%eax, %eax
	je	.L2824
	movq	24(%rdi), %rax
	movl	16(%rdi), %edx
	cmpq	%rdx, %rax
	jbe	.L2825
.L2816:
	ret
	.p2align 4,,10
	.p2align 3
.L2825:
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	32960(%rdi), %rax
	movb	$32, (%rax,%rdx)
	movq	24(%rdi), %rsi
	call	hrdbf_file_write_record
	testl	%eax, %eax
	je	.L2816
	movl	$.LC112, %edi
	call	hrdbf_app_fail
.L2824:
	movl	$.LC110, %edi
	call	hrdbf_app_fail
.L2823:
	movl	$.LC66, %edi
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
	je	.L2851
	movq	%rdx, %rbp
	leaq	hrdbf_wa_tab(%rcx), %rdx
	movl	32992(%rdx), %ecx
	testl	%ecx, %ecx
	je	.L2829
	movzwl	36(%rdx), %ebx
	movq	%rdi, %r11
	movq	%rsi, %r9
	testl	%ebx, %ebx
	je	.L2831
	imulq	$2598, %rax, %rax
	xorl	%r10d, %r10d
	salq	$4, %rax
	leaq	hrdbf_wa_tab+64(%rax), %rsi
	.p2align 4,,10
	.p2align 3
.L2841:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2832:
	cmpb	$0, (%rsi,%rax)
	je	.L2833
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L2832
.L2833:
	cmpq	%rax, %r9
	je	.L2852
.L2835:
	addl	$1, %r10d
	addq	$16, %rsi
	cmpl	%r10d, %ebx
	jne	.L2841
.L2831:
	movq	%r9, %rsi
	movq	%r11, %rdi
	call	hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.L2852:
	testq	%r9, %r9
	je	.L2836
	xorl	%ecx, %ecx
	jmp	.L2840
	.p2align 4,,10
	.p2align 3
.L2853:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.L2836
.L2840:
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
	je	.L2853
	cmpq	%rcx, %r9
	jne	.L2835
.L2836:
	popq	%rbx
	movq	%r12, %rdx
	leal	1(%r10), %edi
	movq	%rbp, %rsi
	popq	%rbp
	popq	%r12
	jmp	hrdbf_app_fieldput
.L2829:
	movl	$.LC103, %edi
	call	hrdbf_app_fail
.L2851:
	movl	$.LC66, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_set_name, .-hrdbf_app_set_name
	.section	.rodata.str1.1
.LC113:
	.string	"hbc: DBF append failed\n"
	.text
	.p2align 4
	.globl	hrdbf_app_append
	.type	hrdbf_app_append, @function
hrdbf_app_append:
	endbr64
	pushq	%rbx
	subq	$16, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.L2860
	leaq	hrdbf_wa_tab(%rax), %rbx
	movl	32992(%rbx), %eax
	testl	%eax, %eax
	je	.L2861
	cmpb	$0, 33008(%rbx)
	je	.L2858
	leaq	12(%rsp), %rsi
	movq	%rbx, %rdi
	call	hrdbf_file_append.part.0
	testl	%eax, %eax
	jne	.L2858
	movl	$0, 33272(%rbx)
	call	hrdbf_app_rebuild_index
	movl	12(%rsp), %eax
	addq	$16, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L2858:
	movl	$.LC113, %edi
	call	hrdbf_app_fail
.L2861:
	movl	$.LC103, %edi
	call	hrdbf_app_fail
.L2860:
	movl	$.LC66, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_append, .-hrdbf_app_append
	.section	.rodata.str1.8
	.align 8
.LC114:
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
	jne	.L2865
	movq	8(%rsp), %rax
	addq	$24, %rsp
	ret
.L2865:
	movl	$.LC114, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_render, .-hrdbf_app_render
	.section	.rodata.str1.8
	.align 8
.LC115:
	.string	"hbc: DBF decimal numeric cannot enter I64 operation\n"
	.align 8
.LC116:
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
	jne	.L2867
	movzbl	%r9b, %eax
	cmpb	$12, %r9b
	je	.L2883
	testl	%eax, %eax
	je	.L2875
	cmpl	$9, %eax
	jne	.L2871
.L2875:
	movq	%r10, %rax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L2883:
	testl	$65280, %r9d
	je	.L2875
.L2870:
	movl	$.LC115, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2867:
	cmpl	$2, %eax
	je	.L2870
.L2871:
	movl	$.LC116, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_integer, .-hrdbf_app_integer
	.section	.rodata.str1.8
	.align 8
.LC117:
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
	jne	.L2887
	movslq	12(%rsp), %rax
	addq	$24, %rsp
	ret
.L2887:
	movl	$.LC117, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_equal, .-hrdbf_app_equal
	.section	.rodata.str1.8
	.align 8
.LC118:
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
	jne	.L2889
	cmpb	$11, %dl
	je	.L2896
.L2889:
	leaq	24(%rsp), %r8
	movq	%r9, %rsi
	call	hrv_compare
	testl	%eax, %eax
	jne	.L2897
	movq	24(%rsp), %rax
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L2896:
	movq	%rcx, 8(%rsp)
	movq	%rdx, (%rsp)
	call	hrv_validate
	movq	(%rsp), %rdx
	movq	8(%rsp), %rcx
	testl	%eax, %eax
	jne	.L2891
	movq	%rdx, %rdi
	movq	%rcx, %rsi
	movq	%rcx, (%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L2891
	movq	(%rsp), %rcx
	xorl	%eax, %eax
	movq	$-1, %rdx
	cmpq	%rcx, %r9
	seta	%al
	cmovb	%rdx, %rax
	addq	$40, %rsp
	ret
.L2897:
	movl	$.LC117, %edi
	call	hrdbf_app_fail
.L2891:
	movl	$.LC118, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_compare, .-hrdbf_app_compare
	.section	.rodata.str1.8
	.align 8
.LC119:
	.string	"hbc: DBF scalar Empty rejected\n"
	.text
	.p2align 4
	.globl	hrdbf_app_empty
	.type	hrdbf_app_empty, @function
hrdbf_app_empty:
	endbr64
	movzbl	%dil, %r10d
	movq	%rsi, %r9
	leal	-2(%r10), %eax
	andl	$-3, %eax
	jne	.L2899
	movq	-8(%rsi), %rdx
	testq	%rdx, %rdx
	je	.L2909
	movabsq	$-4294977025, %rcx
	addq	%rsi, %rdx
	jmp	.L2901
	.p2align 4,,10
	.p2align 3
.L2921:
	btq	%rax, %rcx
	jc	.L2913
	addq	$1, %r9
	cmpq	%r9, %rdx
	je	.L2909
.L2901:
	movzbl	(%r9), %eax
	cmpb	$32, %al
	jbe	.L2921
.L2913:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2899:
	cmpl	$8, %r10d
	je	.L2922
	cmpl	$5, %r10d
	je	.L2923
	cmpl	$7, %r10d
	je	.L2913
	subq	$8, %rsp
	call	hrv_validate
	testl	%eax, %eax
	jne	.L2906
	cmpl	$12, %r10d
	ja	.L2906
	movl	$1, %eax
	movl	%r10d, %ecx
	salq	%cl, %rax
	testl	$6665, %eax
	jne	.L2907
	cmpl	$1, %r10d
	je	.L2914
.L2906:
	movl	$.LC119, %edi
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2909:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2922:
	movl	$1, %eax
	testq	%rsi, %rsi
	je	.L2918
	xorl	%eax, %eax
	cmpq	$0, -8(%rsi)
	sete	%al
	ret
.L2918:
	ret
	.p2align 4,,10
	.p2align 3
.L2923:
	testq	%rdi, %rdi
	js	.L2924
.L2905:
	movq	%r9, %xmm0
	xorl	%eax, %eax
	movl	$0, %edx
	ucomisd	.LC56(%rip), %xmm0
	setnp	%al
	cmovne	%rdx, %rax
	ret
.L2924:
	movq	(%rsi), %r9
	jmp	.L2905
.L2907:
	xorl	%eax, %eax
	testq	%r9, %r9
	sete	%al
.L2898:
	addq	$8, %rsp
	ret
.L2914:
	movl	$1, %eax
	jmp	.L2898
	.size	hrdbf_app_empty, .-hrdbf_app_empty
	.section	.rodata.str1.8
	.align 8
.LC120:
	.string	"hbc: DBF arithmetic division by zero\n"
	.align 8
.LC121:
	.string	"hbc: DBF arithmetic on a NIL or non-numeric operand\n"
	.section	.rodata.str1.1
.LC122:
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
	je	.L2930
	cmpl	$1, %eax
	je	.L2931
	testl	%eax, %eax
	jne	.L2932
	movq	(%rsp), %rax
	movq	8(%rsp), %rdx
	addq	$24, %rsp
	ret
.L2930:
	movl	$.LC120, %edi
	call	hrdbf_app_fail
.L2932:
	movl	$.LC122, %edi
	call	hrdbf_app_fail
.L2931:
	movl	$.LC121, %edi
	call	hrdbf_app_fail
	.size	hrdbf_app_arith, .-hrdbf_app_arith
	.section	.rodata.str1.8
	.align 8
.LC123:
	.string	"hbc: DBF-active dynamic scalar consumer is outside the admitted subset\n"
	.text
	.p2align 4
	.globl	hrdbf_app_unsupported
	.type	hrdbf_app_unsupported, @function
hrdbf_app_unsupported:
	endbr64
	movl	$.LC123, %edi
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
	je	.L2948
	pushq	%rbp
	movzwl	hrdbf_wa_tab+36(%rdx), %ebp
	pushq	%rbx
	testl	%ebp, %ebp
	je	.L2949
	imulq	$2598, %rax, %rax
	movq	%rdi, %r11
	movq	%rsi, %rbx
	xorl	%r10d, %r10d
	salq	$4, %rax
	leaq	hrdbf_wa_tab+64(%rax), %rdi
	.p2align 4,,10
	.p2align 3
.L2947:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2936:
	cmpb	$0, (%rdi,%rax)
	je	.L2956
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L2936
	cmpq	$11, %rbx
	je	.L2940
.L2939:
	addl	$1, %r10d
	addq	$16, %rdi
	cmpl	%r10d, %ebp
	jne	.L2947
.L2949:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L2956:
	cmpq	%rax, %rbx
	jne	.L2939
	testq	%rbx, %rbx
	je	.L2946
.L2940:
	xorl	%esi, %esi
	jmp	.L2941
	.p2align 4,,10
	.p2align 3
.L2945:
	addq	$1, %rsi
	cmpq	%rsi, %rax
	jbe	.L2942
.L2941:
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
	je	.L2945
.L2942:
	cmpq	%rsi, %rax
	jne	.L2939
.L2946:
	leal	1(%r10), %eax
	popq	%rbx
	popq	%rbp
	ret
.L2948:
	movq	$-1, %rax
	ret
	.size	hrdbf_app_fieldpos, .-hrdbf_app_fieldpos
	.section	.rodata.str1.8
	.align 8
.LC124:
	.string	"unsupported table version or header flags"
	.section	.rodata.str1.1
.LC125:
	.string	"unsupported field type"
	.section	.rodata.str1.8
	.align 8
.LC126:
	.string	"size or field-count limit exceeded"
	.section	.rodata.str1.1
.LC127:
	.string	"record content invalid"
.LC128:
	.string	"I/O error"
.LC129:
	.string	"out of memory"
	.section	.rodata
	.align 32
	.type	CSWTCH.707, @object
	.size	CSWTCH.707, 56
CSWTCH.707:
	.quad	.LC124
	.quad	.LC125
	.quad	.LC126
	.quad	.LC127
	.quad	.LC71
	.quad	.LC128
	.quad	.LC129
	.align 32
	.type	CSWTCH.676, @object
	.size	CSWTCH.676, 40
CSWTCH.676:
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
.LC130:
	.string	"ok"
	.section	.rodata.str1.8
	.align 8
.LC131:
	.string	"DBF value type outside admitted operation"
	.align 8
.LC132:
	.string	"DBF decimal numeric cannot enter I64 operation"
	.align 8
.LC133:
	.string	"DBF value output buffer too short"
	.align 8
.LC134:
	.string	"DBF value tag or metadata invalid"
	.align 8
.LC135:
	.string	"DBF arithmetic division by zero"
	.section	.rodata
	.align 32
	.type	CSWTCH.667, @object
	.size	CSWTCH.667, 48
CSWTCH.667:
	.quad	.LC130
	.quad	.LC131
	.quad	.LC132
	.quad	.LC133
	.quad	.LC134
	.quad	.LC135
	.align 8
	.type	CSWTCH.640, @object
	.size	CSWTCH.640, 13
CSWTCH.640:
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
.LC56:
	.long	0
	.long	0
	.align 8
.LC100:
	.long	-798530048
	.long	1138748221
	.align 8
.LC101:
	.long	-798530048
	.long	-1008735427
	.align 8
.LC102:
	.long	0
	.long	1071644672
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
