	.file	"hrdbf_embedded_windows.c"
	.text
	.p2align 4
	.def	dset;	.scl	3;	.type	32;	.endef
dset:
	leaq	32778(%rcx), %rax
	leaq	32937(%rcx), %r8
	jmp	.L2
	.p2align 4,,10
	.p2align 3
.L4:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%r8, %rax
	jnb	.L3
.L2:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.L4
.L3:
	movb	$0, (%rax)
	ret
	.p2align 4
	.def	dcat;	.scl	3;	.type	32;	.endef
dcat:
	leaq	32778(%rcx), %rax
	addq	$32937, %rcx
	jmp	.L7
	.p2align 4,,10
	.p2align 3
.L9:
	addq	$1, %rax
	cmpq	%rax, %rcx
	jbe	.L8
.L7:
	cmpb	$0, (%rax)
	jne	.L9
	jmp	.L13
	.p2align 4,,10
	.p2align 3
.L11:
	movb	%r8b, (%rax)
	addq	$1, %rdx
	addq	$1, %rax
.L13:
	cmpq	%rax, %rcx
	jbe	.L8
	movzbl	(%rdx), %r8d
	testb	%r8b, %r8b
	jne	.L11
.L8:
	movb	$0, (%rax)
	ret
	.p2align 4
	.def	hrv_to_double;	.scl	3;	.type	32;	.endef
hrv_to_double:
	pushq	%rbp
	movq	(%rcx), %rax
	movq	%rdx, %r10
	movq	8(%rcx), %rcx
	movl	%eax, %edx
	movq	%rsp, %rbp
	andq	$-16, %rsp
	andl	$255, %edx
	je	.L24
	cmpl	$9, %edx
	je	.L24
	cmpl	$12, %edx
	je	.L30
	movl	$1, %r9d
	cmpl	$5, %edx
	je	.L31
	leave
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L24:
	pxor	%xmm0, %xmm0
	xorl	%r9d, %r9d
	cvtsi2sdq	%rcx, %xmm0
	movl	%r9d, %eax
	movsd	%xmm0, (%r10)
	movl	$0, (%r8)
	leave
	ret
	.p2align 4,,10
	.p2align 3
.L31:
	movq	%rcx, %r11
	testq	%rax, %rax
	js	.L32
	shrq	$8, %rax
	movl	$2, %edx
	testl	%eax, %eax
	cmove	%edx, %eax
.L22:
	xorl	%r9d, %r9d
	movq	%r11, (%r10)
	movl	%eax, (%r8)
	movl	%r9d, %eax
	leave
	ret
	.p2align 4,,10
	.p2align 3
.L30:
	pxor	%xmm0, %xmm0
	movzbl	%ah, %edx
	cvtsi2sdq	%rcx, %xmm0
	testb	$-1, %ah
	je	.L19
	movsd	.LC0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L20:
	divsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%edx, %eax
	jne	.L20
.L19:
	xorl	%r9d, %r9d
	movsd	%xmm0, (%r10)
	movl	%r9d, %eax
	movl	%edx, (%r8)
	leave
	ret
	.p2align 4,,10
	.p2align 3
.L32:
	movq	(%rcx), %r11
	movzwl	8(%rcx), %eax
	jmp	.L22
	.p2align 4
	.def	bn_shl;	.scl	3;	.type	32;	.endef
bn_shl:
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movl	%edx, %ebx
	movl	288(%rcx), %r12d
	shrl	$5, %ebx
	leal	(%r12,%rbx), %r10d
	cmpl	$71, %r10d
	ja	.L33
	movl	%edx, %ebp
	movq	%rcx, %r8
	movl	%edx, %r11d
	andl	$31, %ebp
	je	.L36
	testl	%r12d, %r12d
	je	.L37
	movl	$32, %esi
	leal	-1(%r12), %edx
	movq	%rcx, %rax
	xorl	%r10d, %r10d
	subl	%ebp, %esi
	leaq	4(%rcx,%rdx,4), %rdi
	.p2align 4,,10
	.p2align 3
.L38:
	movl	(%rax), %r9d
	movl	%ebp, %ecx
	addq	$4, %rax
	movl	%r9d, %edx
	sall	%cl, %edx
	movl	%esi, %ecx
	orl	%r10d, %edx
	movl	%r9d, %r10d
	movl	%edx, -4(%rax)
	shrl	%cl, %r10d
	cmpq	%rdi, %rax
	jne	.L38
	testl	%r10d, %r10d
	je	.L42
	leal	1(%r12), %eax
	movl	%r12d, %r12d
	movl	%eax, 288(%r8)
	movl	%r10d, (%r8,%r12,4)
.L42:
	cmpl	$31, %r11d
	jbe	.L33
	movl	288(%r8), %r10d
	leal	-1(%r10), %edx
	addl	%ebx, %r10d
	jmp	.L47
	.p2align 4,,10
	.p2align 3
.L36:
	cmpl	$31, %edx
	jbe	.L33
	leal	-1(%r12), %edx
	testl	%r12d, %r12d
	je	.L40
.L47:
	movl	%edx, %eax
	addl	%ebx, %edx
	leaq	(%r8,%rax,4), %rax
	.p2align 4,,10
	.p2align 3
.L43:
	movl	(%rax), %r9d
	movl	%edx, %ecx
	subl	$1, %edx
	movl	%r9d, (%r8,%rcx,4)
	movq	%rax, %rcx
	subq	$4, %rax
	cmpq	%r8, %rcx
	jne	.L43
.L40:
	testl	%ebx, %ebx
	je	.L46
	leal	-1(%rbx), %edx
	movq	%r8, %rax
	leaq	4(%r8,%rdx,4), %rdx
	.p2align 4,,10
	.p2align 3
.L45:
	movl	$0, (%rax)
	addq	$4, %rax
	cmpq	%rax, %rdx
	jne	.L45
.L46:
	movl	%r10d, 288(%r8)
.L33:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L37:
	cmpl	$31, %edx
	jbe	.L33
	movl	%ebx, %r10d
	jmp	.L40
	.p2align 4
	.def	bn_divmod_1e9;	.scl	3;	.type	32;	.endef
bn_divmod_1e9:
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movl	288(%rcx), %edi
	testl	%edi, %edi
	je	.L66
	leal	-1(%rdi), %r9d
	movq	%rcx, %r11
	xorl	%r8d, %r8d
	movabsq	$19342813113834067, %rsi
	movl	%r9d, %eax
	leaq	(%rcx,%rax,4), %r10
	movq	%r10, %rcx
	.p2align 4,,10
	.p2align 3
.L63:
	movq	%r8, %rax
	movl	(%rcx), %r8d
	movq	%rcx, %rbx
	subq	$4, %rcx
	salq	$32, %rax
	orq	%rax, %r8
	movq	%r8, %rdx
	shrq	$9, %rdx
	movq	%rdx, %rax
	mulq	%rsi
	shrq	$11, %rdx
	movl	%edx, 4(%rcx)
	imulq	$1000000000, %rdx, %rdx
	subq	%rdx, %r8
	cmpq	%r11, %rbx
	jne	.L63
	movl	%r8d, %eax
	cmpl	$1, %edi
	jne	.L64
	jmp	.L61
	.p2align 4,,10
	.p2align 3
.L65:
	movl	%r9d, 288(%r11)
	subq	$4, %r10
	subl	$1, %r9d
	je	.L61
.L64:
	movl	(%r10), %edx
	testl	%edx, %edx
	je	.L65
.L61:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
	.p2align 3
.L66:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4
	.def	hrdbfw_device_eq;	.scl	3;	.type	32;	.endef
hrdbfw_device_eq:
	testq	%rdx, %rdx
	je	.L87
	pushq	%rbx
	movq	%rdx, %r11
	movq	%rcx, %rbx
	xorl	%ecx, %ecx
	jmp	.L74
	.p2align 4,,10
	.p2align 3
.L79:
	movzwl	(%rbx,%rcx,2), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpl	$26, %r10d
	cmovb	%r9d, %eax
	cmpl	%eax, %edx
	jne	.L81
	addq	$1, %rcx
	cmpq	%rcx, %r11
	je	.L78
.L74:
	movzbl	(%r8,%rcx), %edx
	testb	%dl, %dl
	jne	.L79
.L81:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L78:
	addq	%r11, %r8
	xorl	%eax, %eax
	popq	%rbx
	cmpb	$0, (%r8)
	sete	%al
	ret
.L87:
	xorl	%eax, %eax
	cmpb	$0, (%r8)
	sete	%al
	ret
	.p2align 4
	.def	fset;	.scl	3;	.type	32;	.endef
fset:
	leaq	fsink(%rip), %r9
	movq	%r9, %rax
	leaq	159(%r9), %r8
	jmp	.L89
	.p2align 4,,10
	.p2align 3
.L91:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%r8, %rax
	jnb	.L90
.L89:
	movzbl	(%rcx), %edx
	testb	%dl, %dl
	jne	.L91
.L90:
	movb	$0, (%rax)
	subq	%r9, %rax
	movl	%eax, fsink_len(%rip)
	ret
	.p2align 4
	.def	fcat;	.scl	3;	.type	32;	.endef
fcat:
	movl	fsink_len(%rip), %eax
	leaq	fsink(%rip), %r9
	leaq	159(%r9), %r8
	addq	%r9, %rax
	cmpq	%r8, %rax
	jb	.L93
	jmp	.L94
	.p2align 4,,10
	.p2align 3
.L95:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%r8, %rax
	jnb	.L94
.L93:
	movzbl	(%rcx), %edx
	testb	%dl, %dl
	jne	.L95
.L94:
	movb	$0, (%rax)
	subq	%r9, %rax
	movl	%eax, fsink_len(%rip)
	ret
	.p2align 4
	.def	nxvisit;	.scl	3;	.type	32;	.endef
nxvisit:
	cmpl	$63, %r8d
	ja	.L140
	movl	%edx, %r9d
	testl	%edx, %edx
	je	.L140
	testl	$1023, %edx
	jne	.L140
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	movl	%edx, %edi
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$88, %rsp
	movq	(%rcx), %r10
	movq	8(%r10), %rax
	subq	$1024, %rax
	cmpq	%rax, %rdi
	ja	.L101
	movl	%edx, %ecx
	movl	%r9d, %eax
	movl	$1, %edx
	shrl	$10, %ecx
	shrl	$13, %eax
	addq	16(%rbx), %rax
	andl	$7, %ecx
	sall	%cl, %edx
	movzbl	(%rax), %ecx
	testb	%dl, %cl
	jne	.L101
	movq	(%r10), %r14
	orl	%ecx, %edx
	movb	%dl, (%rax)
	movzwl	32(%rbx), %eax
	addq	%r14, %rdi
	movzwl	(%rdi), %r13d
	cmpw	%ax, %r13w
	ja	.L101
	testw	%r13w, %r13w
	jne	.L125
	testl	%r8d, %r8d
	je	.L125
	.p2align 4,,10
	.p2align 3
.L101:
	movl	$1, %eax
.L97:
	addq	$88, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L140:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L125:
	leal	4(%rax,%rax), %eax
	xorl	%r12d, %r12d
	leaq	4(%rdi), %r15
	movl	%eax, 40(%rsp)
.L106:
	movzwl	%r12w, %eax
	movzwl	2(%rdi,%rax,2), %r11d
	movq	%r11, %rax
	cmpl	40(%rsp), %r11d
	jl	.L101
	movzwl	34(%rbx), %edx
	addq	%rdx, %rax
	movq	%rdx, %r10
	cmpq	$1024, %rax
	ja	.L101
	testw	%r12w, %r12w
	je	.L103
	leal	-1(%r12), %edx
	leaq	2(%rdi), %rax
	movzwl	%dx, %edx
	leal	(%r11,%r10), %ebp
	leaq	(%r15,%rdx,2), %rsi
	.p2align 4,,10
	.p2align 3
.L105:
	movzwl	(%rax), %edx
	leal	(%rdx,%r10), %ecx
	cmpl	%ecx, %r11d
	jge	.L104
	cmpl	%ebp, %edx
	jl	.L101
.L104:
	addq	$2, %rax
	cmpq	%rsi, %rax
	jne	.L105
.L103:
	addl	$1, %r12d
	cmpw	%r12w, %r13w
	jnb	.L106
	movzwl	2(%rdi), %eax
	movl	(%rdi,%rax), %ebp
	testl	%ebp, %ebp
	jne	.L107
	movl	40(%rbx), %eax
	testl	%eax, %eax
	js	.L144
	cmpl	%r8d, %eax
	jne	.L101
.L107:
	testl	%ebp, %ebp
	movzwl	%r13w, %eax
	movq	%rdi, %rsi
	movl	$1, %r15d
	setne	55(%rsp)
	addq	%rax, %rax
	leaq	2(%rdi,%rax), %rcx
	addq	%rdi, %rax
	movq	%rax, 40(%rsp)
	leal	1(%r8), %eax
	movl	%eax, 64(%rsp)
	leal	8(%r9), %eax
	movq	%rcx, 56(%rsp)
	movl	%eax, 68(%rsp)
.L121:
	movzwl	2(%rsi), %r13d
	movl	(%rdi,%r13), %edx
	movq	%r13, %r12
	testl	%edx, %edx
	setne	%al
	cmpb	55(%rsp), %al
	jne	.L101
	testl	%ebp, %ebp
	jne	.L109
.L112:
	cmpq	%rsi, 40(%rsp)
	je	.L110
	movl	4(%rdi,%r13), %edx
	testl	%edx, %edx
	je	.L114
	movq	8(%rbx), %rax
	movl	16(%rax), %eax
	cmpl	%edx, %eax
	jb	.L114
	cmpl	36(%rbx), %eax
	jbe	.L114
	leal	-1(%rdx), %r8d
	movl	%r15d, %r10d
	movl	%r8d, %ecx
	andl	$7, %ecx
	sall	%cl, %r10d
	movl	%r8d, %ecx
	shrl	$3, %ecx
	addq	24(%rbx), %rcx
	movzbl	(%rcx), %r9d
	testb	%r10b, %r9b
	jne	.L114
	orl	%r10d, %r9d
	movzwl	%r12w, %eax
	addl	68(%rsp), %eax
	movb	%r9b, (%rcx)
	movq	(%rbx), %r10
	movq	8(%rbx), %rcx
	movzwl	30(%r10), %r9d
	movzwl	28(%r10), %r12d
	movq	(%rcx), %r13
	salq	$4, %r9
	movzwl	56(%r9,%rcx), %r11d
	movzwl	32(%rcx), %r9d
	movzwl	34(%rcx), %ecx
	addq	%r11, %r9
	movl	%eax, %r11d
	imulq	%rcx, %r8
	addq	%r9, %r8
	testq	%r12, %r12
	je	.L115
	xorl	%ecx, %ecx
	leaq	(%r14,%r11), %r9
	addq	%r13, %r8
	jmp	.L116
	.p2align 4,,10
	.p2align 3
.L146:
	addq	$1, %rcx
	cmpq	%rcx, %r12
	je	.L145
.L116:
	movzbl	(%r8,%rcx), %r13d
	cmpb	%r13b, (%r9,%rcx)
	je	.L146
.L114:
	movl	$4, %eax
	jmp	.L97
.L109:
	movl	64(%rsp), %r8d
	movq	%rbx, %rcx
	call	nxvisit
	testl	%eax, %eax
	je	.L112
	jmp	.L97
	.p2align 4,,10
	.p2align 3
.L145:
	movl	36(%rbx), %ecx
	testl	%ecx, %ecx
	jne	.L124
.L143:
	movq	16(%r10), %r9
.L119:
	movl	%ecx, %r8d
	addl	$1, %ecx
	addq	$2, %rsi
	leaq	(%r9,%r8,8), %r8
	movl	%edx, (%r8)
	movl	%eax, 4(%r8)
	movl	%ecx, 36(%rbx)
	cmpq	%rsi, 56(%rsp)
	jne	.L121
.L110:
	xorl	%eax, %eax
	jmp	.L97
.L144:
	movl	%r8d, 40(%rbx)
	jmp	.L107
.L124:
	movq	16(%r10), %r9
	leal	-1(%rcx), %r8d
	addq	%r14, %r12
	leaq	(%r9,%r8,8), %r8
	movl	4(%r8), %r10d
	movl	(%r8), %r13d
	addq	%r10, %r12
	leaq	(%r14,%r10), %r8
	movq	%r12, 72(%rsp)
	jmp	.L120
.L118:
	addq	$1, %r8
	cmpq	72(%rsp), %r8
	je	.L122
.L120:
	movq	%r8, %r12
	subq	%r10, %r12
	movzbl	(%r12,%r11), %r12d
	cmpb	%r12b, (%r8)
	je	.L118
	jb	.L119
	jmp	.L101
.L115:
	movl	36(%rbx), %ecx
	testl	%ecx, %ecx
	je	.L143
	movq	16(%r10), %r9
	leal	-1(%rcx), %r8d
	movl	(%r9,%r8,8), %r13d
.L122:
	cmpl	%r13d, %edx
	ja	.L119
	jmp	.L101
	.p2align 4
	.globl	hrntx_open
	.def	hrntx_open;	.scl	2;	.type	32;	.endef
hrntx_open:
	leaq	-2048(%r8), %rax
	movq	$0, (%rcx)
	cmpq	$67106816, %rax
	movq	$0, 8(%rcx)
	movl	$1, %eax
	movq	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	ja	.L168
	testq	%rdx, %rdx
	je	.L168
	testl	$1023, %r8d
	jne	.L169
	testq	%r9, %r9
	je	.L169
	cmpb	$0, 40(%r9)
	je	.L211
	cmpw	$6, (%rdx)
	movl	$2, %eax
	jne	.L211
	cmpw	$0, 16(%rdx)
	jne	.L211
	pushq	%r15
	movq	$-260, %rax
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$104, %rsp
	jmp	.L150
	.p2align 4,,10
	.p2align 3
.L149:
	addq	$1, %rax
	cmpq	$486, %rax
	je	.L214
.L150:
	cmpq	$11, %rax
	jbe	.L149
	cmpb	$0, 538(%rdx,%rax)
	je	.L149
.L183:
	movl	$2, %eax
.L147:
	addq	$104, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L168:
	ret
	.p2align 4,,10
	.p2align 3
.L211:
	ret
	.p2align 4,,10
	.p2align 3
.L169:
	ret
.L214:
	movzwl	14(%rdx), %r13d
	movl	$1, %eax
	leal	-1(%r13), %ecx
	cmpw	$254, %cx
	ja	.L147
	leal	8(%r13), %r14d
	cmpw	%r14w, 12(%rdx)
	jne	.L147
	movzwl	18(%rdx), %r15d
	leal	-1(%r15), %ecx
	cmpw	$509, %cx
	ja	.L147
	movl	%r15d, %ecx
	shrw	%cx
	cmpw	20(%rdx), %cx
	jne	.L147
	leal	1(%r15), %ecx
	movzwl	%r14w, %r11d
	xorl	%edi, %edi
	movzwl	%cx, %r10d
	addq	%rcx, %rcx
	imulq	%r11, %r10
	andl	$131070, %ecx
	leaq	2(%r10,%rcx), %rcx
	cmpq	$1024, %rcx
	jbe	.L151
	jmp	.L147
	.p2align 4,,10
	.p2align 3
.L152:
	addq	$1, %rdi
	cmpq	$256, %rdi
	je	.L183
.L151:
	cmpb	$0, 22(%rdx,%rdi)
	jne	.L152
	testq	%rdi, %rdi
	je	.L183
	movzwl	36(%r9), %eax
	movw	%ax, 46(%rsp)
	testq	%rax, %rax
	je	.L183
	movq	%r8, 192(%rsp)
	movq	%r9, %rbp
	xorl	%r12d, %r12d
	movq	%rax, %r8
.L153:
	xorl	%ecx, %ecx
	jmp	.L162
	.p2align 4,,10
	.p2align 3
.L215:
	leal	-97(%rax), %r11d
	leal	-32(%rax), %r10d
	cmpb	$26, %r11b
	cmovb	%r10d, %eax
	movzbl	22(%rdx,%rcx), %r10d
	leal	-97(%r10), %esi
	leal	-32(%r10), %r11d
	cmpb	$26, %sil
	cmovb	%r11d, %r10d
	cmpb	%al, %r10b
	jne	.L155
	addq	$1, %rcx
	cmpq	%rdi, %rcx
	jnb	.L154
	cmpq	$10, %rcx
	ja	.L154
.L162:
	movzbl	42(%rbp,%rcx), %eax
	testb	%al, %al
	jne	.L215
.L155:
	cmpq	%rdi, %rcx
	je	.L167
.L159:
	addq	$1, %r12
	addq	$16, %rbp
	cmpq	%r8, %r12
	jne	.L153
	jmp	.L183
.L154:
	cmpq	%rdi, %rcx
	jne	.L159
	cmpq	$11, %rcx
	je	.L160
.L167:
	movq	%r12, %rax
	salq	$4, %rax
	addq	%r9, %rax
	cmpb	$0, 42(%rcx,%rax)
	jne	.L159
.L160:
	movq	192(%rsp), %r8
	movl	%r12d, %r10d
	cmpw	%r12w, 46(%rsp)
	je	.L183
	movq	%r12, %rcx
	movl	$2, %eax
	salq	$4, %rcx
	addq	%r9, %rcx
	cmpb	$67, 53(%rcx)
	jne	.L147
	movzbl	54(%rcx), %ecx
	cmpw	%r13w, %cx
	jne	.L147
	movl	16(%r9), %eax
	cmpq	216(%rsp), %rax
	ja	.L189
	cmpq	$0, 208(%rsp)
	jne	.L190
	testl	%eax, %eax
	jne	.L189
.L190:
	movq	%r8, %rcx
	addq	$7, %rax
	shrq	$10, %rcx
	shrq	$3, %rax
	addq	$7, %rcx
	shrq	$3, %rcx
	cmpq	$0, 224(%rsp)
	je	.L189
	addq	%rcx, %rax
	cmpq	232(%rsp), %rax
	ja	.L189
	movq	224(%rsp), %r11
	addq	%r11, %rax
.L164:
	movb	$0, (%r11)
	addq	$1, %r11
	cmpq	%r11, %rax
	jne	.L164
	movq	208(%rsp), %rax
	movq	%r8, 8(%rbx)
	xorl	%r8d, %r8d
	movq	%rdx, (%rbx)
	movq	%rax, 16(%rbx)
	movq	224(%rsp), %rax
	movw	%r13w, 28(%rbx)
	movq	%rax, 64(%rsp)
	movq	224(%rsp), %rax
	movw	%r10w, 30(%rbx)
	movl	4(%rdx), %edx
	addq	%rcx, %rax
	leaq	48(%rsp), %rcx
	movq	%rbx, 48(%rsp)
	movq	%rax, 72(%rsp)
	movl	$4294967295, %eax
	salq	$32, %rax
	movq	%r9, 56(%rsp)
	movq	%r9, 200(%rsp)
	movw	%r15w, 80(%rsp)
	movw	%r14w, 82(%rsp)
	movq	%rax, 84(%rsp)
	call	nxvisit
	testl	%eax, %eax
	jne	.L165
	movq	200(%rsp), %r9
	movl	84(%rsp), %edx
	cmpl	16(%r9), %edx
	je	.L166
	movl	$4, %eax
.L165:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	jmp	.L147
.L166:
	movl	%edx, 24(%rbx)
	jmp	.L147
.L189:
	movl	$3, %eax
	jmp	.L147
	.p2align 4
	.def	nxputslot;	.scl	3;	.type	32;	.endef
nxputslot:
	movq	%rdx, %r11
	pushq	%rbx
	movl	48(%rsp), %edx
	movq	%rcx, %r10
	imulq	%r11, %r9
	movl	72(%rsp), %eax
	movq	64(%rsp), %rcx
	movzbl	%dh, %ebx
	addq	%r9, %r8
	movw	%r8w, 2(%r10,%r11,2)
	leaq	(%r10,%r8), %r9
	movl	%edx, %r11d
	shrl	$24, %edx
	movb	%dl, 3(%r9)
	movl	56(%rsp), %edx
	shrl	$16, %r11d
	movb	$0, (%r9)
	movb	%bl, 1(%r9)
	movb	%r11b, 2(%r9)
	movl	%edx, 4(%r10,%r8)
	movzwl	%ax, %r8d
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L218:
	xorl	%edx, %edx
	testq	%rcx, %rcx
	je	.L217
	movzbl	(%rcx,%rax), %edx
.L217:
	movb	%dl, 8(%r9,%rax)
	addq	$1, %rax
	cmpl	%eax, %r8d
	ja	.L218
	popq	%rbx
	ret
	.p2align 4
	.def	cxleaf_header;	.scl	3;	.type	32;	.endef
cxleaf_header:
	pushq	%r15
	movl	%edx, %r10d
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movzwl	2(%rcx), %r14d
	movw	%r14w, (%r8)
	movzwl	12(%rcx), %r12d
	movw	%r12w, 2(%r8)
	movl	14(%rcx), %edi
	movl	%edi, 20(%r8)
	movzbl	18(%rcx), %ebp
	movl	%ebp, 24(%r8)
	movzbl	19(%rcx), %r13d
	movl	%r13d, 28(%r8)
	movzbl	20(%rcx), %edx
	movl	%edx, 4(%r8)
	movzbl	21(%rcx), %ebx
	leal	-1(%rdx), %eax
	cmpl	$31, %eax
	movl	%ebx, 8(%r8)
	movzbl	22(%rcx), %r15d
	leal	-1(%rbx), %eax
	movl	%r15d, 12(%r8)
	movzbl	23(%rcx), %esi
	movl	%esi, 16(%r8)
	seta	%r8b
	cmpb	$7, %al
	seta	%al
	orl	%r8d, %eax
	leal	-1(%r15), %r8d
	cmpb	$7, %r8b
	seta	%r8b
	orb	%r8b, %al
	jne	.L229
	movl	%esi, %ecx
	subl	$1, %ecx
	cmpb	$5, %cl
	jbe	.L231
.L229:
	movl	$1, %eax
.L223:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L231:
	movl	%ebx, %r9d
	addl	%edx, %ebx
	movl	%r15d, %r11d
	movl	$1, %eax
	addl	%ebx, %r15d
	leal	0(,%rsi,8), %ecx
	cmpl	%ecx, %r15d
	jne	.L223
	movl	$1, %r8d
	movl	%edx, %ecx
	salq	%cl, %r8
	subl	$1, %r8d
	cmpl	%edi, %r8d
	jne	.L223
	movl	%eax, %edx
	movl	%r9d, %ecx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%edx, %ebp
	jne	.L223
	movl	%r11d, %ecx
	sall	%cl, %eax
	subl	$1, %eax
	cmpl	%r13d, %eax
	setne	%dl
	cmpl	%r10d, %ebp
	setb	%al
	orb	%al, %dl
	jne	.L229
	cmpl	%r10d, %r13d
	jb	.L229
	xorl	%edx, %edx
	movl	$488, %eax
	divl	%esi
	cmpl	%eax, %r14d
	seta	%al
	cmpw	$488, %r12w
	seta	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	jmp	.L223
	.p2align 4
	.def	cxkey;	.scl	3;	.type	32;	.endef
cxkey:
	pushq	%r12
	movq	%rcx, %r11
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	%rdx, %rbx
	movl	16(%rdx), %edx
	movq	80(%rsp), %rdi
	movq	88(%rsp), %rsi
	movl	20(%rbx), %ebp
	testl	%edx, %edx
	je	.L233
	movl	%r8d, %ecx
	xorl	%r10d, %r10d
	imull	%edx, %ecx
	leal	24(%rcx), %eax
	leal	24(%rcx,%rdx), %r12d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L234:
	movl	%eax, %edx
	addl	$1, %eax
	movzbl	(%r11,%rdx), %edx
	salq	%cl, %rdx
	addl	$8, %ecx
	orq	%rdx, %r10
	cmpl	%r12d, %eax
	jne	.L234
	movq	96(%rsp), %rax
	andl	%r10d, %ebp
	movq	%r10, %rdx
	movl	%ebp, (%rax)
	movl	4(%rbx), %ecx
	shrq	%cl, %rdx
	andl	24(%rbx), %edx
	testl	%r8d, %r8d
	jne	.L235
	testl	%edx, %edx
	je	.L235
.L237:
	popq	%rbx
	movl	$1, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L235:
	addl	8(%rbx), %ecx
	shrq	%cl, %r10
	andl	28(%rbx), %r10d
	leal	(%rdx,%r10), %eax
	cmpl	%eax, %r9d
	jb	.L237
.L243:
	movl	%r9d, %r8d
	movq	(%rsi), %rcx
	subl	%eax, %r8d
	movl	%r8d, %ebp
	cmpq	%rbp, %rcx
	jb	.L237
	movzwl	(%rbx), %eax
	movl	16(%rbx), %ebx
	subq	%rbp, %rcx
	imulq	%rbx, %rax
	addq	$24, %rax
	cmpq	%rax, %rcx
	jb	.L237
	movq	%rcx, (%rsi)
	testl	%r8d, %r8d
	je	.L238
	xorl	%eax, %eax
	jmp	.L239
	.p2align 4,,10
	.p2align 3
.L256:
	movq	(%rsi), %rcx
.L239:
	leaq	(%r11,%rax), %r8
	movzbl	(%r8,%rcx), %r8d
	leal	(%rdx,%rax), %ecx
	addq	$1, %rax
	movb	%r8b, (%rdi,%rcx)
	cmpq	%rax, %rbp
	jne	.L256
.L238:
	movl	%r9d, %eax
	subl	%r10d, %eax
	cmpl	%eax, %r9d
	jbe	.L242
	movl	%eax, %edx
	leal	-1(%r10), %ecx
	leaq	(%rdi,%rdx), %rax
	leaq	1(%rdi,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.L241:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L241
.L242:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L233:
	movq	96(%rsp), %rax
	xorl	%r10d, %r10d
	movl	$0, (%rax)
	xorl	%eax, %eax
	jmp	.L243
	.p2align 4
	.def	cxvisit;	.scl	3;	.type	32;	.endef
cxvisit:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$408, %rsp
	movq	$512, 104(%rsp)
	cmpl	$64, %r8d
	je	.L260
	cmpl	$1023, %edx
	ja	.L311
.L260:
	movl	$1, %r12d
.L257:
	addq	$408, %rsp
	movl	%r12d, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L311:
	movl	%edx, %ebp
	andl	$511, %ebp
	jne	.L260
	movq	8(%rcx), %rax
	movl	%edx, %esi
	movq	%rcx, %rbx
	subq	$512, %rax
	cmpq	%rsi, %rax
	jb	.L260
	movl	%edx, %ecx
	movl	$1, %eax
	shrl	$9, %ecx
	andl	$7, %ecx
	sall	%cl, %eax
	movl	%eax, %ecx
	movl	%edx, %eax
	shrl	$12, %eax
	addq	32(%rbx), %rax
	movzbl	(%rax), %r9d
	testb	%cl, %r9b
	jne	.L260
	orl	%r9d, %ecx
	movb	%cl, (%rax)
	addq	(%rbx), %rsi
	xorl	%ecx, %ecx
	testl	%r8d, %r8d
	movzwl	(%rsi), %eax
	sete	%cl
	movl	%eax, %r9d
	cmpl	%eax, %ecx
	je	.L261
	cmpl	$1, %r8d
	movl	$2, %ecx
	adcl	$0, %ecx
	cmpl	%eax, %ecx
	jne	.L260
.L261:
	movl	%r8d, %eax
	movl	4(%rsi), %r10d
	leaq	(%rbx,%rax,4), %rax
	movl	56(%rax), %ecx
	testl	%ecx, %ecx
	je	.L312
	cmpl	%r10d, %ecx
	jne	.L260
	cmpl	%edx, 312(%rax)
	jne	.L260
.L283:
	movl	8(%rsi), %ecx
	cmpl	$-1, %ecx
	je	.L265
	cmpl	$1023, %ecx
	jbe	.L260
	testl	$511, %ecx
	jne	.L260
	movq	8(%rbx), %rdi
	movl	%ecx, %r11d
	leaq	-512(%rdi), %r10
	cmpq	%r10, %r11
	ja	.L260
.L265:
	movzwl	2(%rsi), %r13d
	andl	$2, %r9d
	movl	%edx, 56(%rax)
	movl	%ecx, 312(%rax)
	movq	%r13, %rdi
	je	.L266
	movl	52(%rbx), %eax
	testl	%eax, %eax
	js	.L313
	cmpl	%r8d, %eax
	jne	.L260
.L268:
	movq	24(%rbx), %rax
	leaq	112(%rsp), %r15
	movq	%rsi, %rcx
	movq	%r15, %r8
	movzwl	28(%rax), %edx
	call	cxleaf_header
	movl	%eax, %r12d
	testl	%eax, %eax
	jne	.L257
	testl	%r13d, %r13d
	je	.L278
	leaq	100(%rsp), %rax
	movw	%di, 94(%rsp)
	movq	24(%rbx), %r14
	leaq	144(%rsp), %rbp
	movq	%rax, 72(%rsp)
	leaq	104(%rsp), %rax
	movq	%rax, 80(%rsp)
.L269:
	movq	72(%rsp), %rax
	movzwl	28(%r14), %r9d
	movl	%r12d, %r8d
	movq	%r15, %rdx
	movq	%rbp, 32(%rsp)
	movq	%rsi, %rcx
	movq	%rax, 48(%rsp)
	movq	80(%rsp), %rax
	movq	%rax, 40(%rsp)
	call	cxkey
	testl	%eax, %eax
	jne	.L288
	movl	100(%rsp), %eax
	testl	%eax, %eax
	je	.L271
	movq	16(%rbx), %rdx
	movl	16(%rdx), %edx
	cmpl	%edx, %eax
	ja	.L271
	cmpl	48(%rbx), %edx
	jbe	.L271
	subl	$1, %eax
	movl	$1, %edi
	movl	%eax, %ecx
	shrl	$3, %eax
	addq	40(%rbx), %rax
	andl	$7, %ecx
	movzbl	(%rax), %edx
	sall	%cl, %edi
	testb	%dil, %dl
	jne	.L271
	orl	%edi, %edx
	movb	%dl, (%rax)
	movq	16(%rbx), %rdx
	movl	100(%rsp), %r9d
	movq	24(%rbx), %r14
	movzwl	34(%rdx), %ecx
	movq	(%rdx), %r10
	leal	-1(%r9), %eax
	imull	%ecx, %eax
	movzwl	32(%rdx), %ecx
	addl	%ecx, %eax
	movzwl	30(%r14), %ecx
	salq	$4, %rcx
	movzwl	56(%rcx,%rdx), %ecx
	addl	%ecx, %eax
	movzwl	28(%r14), %ecx
	movl	%eax, 88(%rsp)
	movl	%eax, %edx
	testq	%rcx, %rcx
	je	.L272
	xorl	%eax, %eax
	leaq	(%r10,%rdx), %r8
	jmp	.L273
.L315:
	leaq	1(%rax), %rdx
	cmpq	%rdx, %rcx
	je	.L314
	movq	%rdx, %rax
.L273:
	movzbl	(%r8,%rax), %edi
	cmpb	%dil, 0(%rbp,%rax)
	je	.L315
.L271:
	movl	$4, %r12d
	jmp	.L257
	.p2align 4,,10
	.p2align 3
.L312:
	cmpl	$-1, %r10d
	jne	.L260
	jmp	.L283
.L266:
	testl	%r13d, %r13d
	je	.L260
	movq	24(%rbx), %rax
	xorl	%edx, %edx
	movzwl	28(%rax), %ecx
	movl	$500, %eax
	leal	8(%rcx), %r10d
	divl	%r10d
	cmpl	%r13d, %eax
	jb	.L260
	movl	48(%rbx), %r9d
	movzwl	%cx, %edx
	leal	1(%r8), %r15d
	movl	%ecx, %eax
.L281:
	addl	$8, %eax
	movl	%r15d, %r8d
	movq	%rbx, %rcx
	movl	%r9d, %r14d
	imull	%ebp, %eax
	leal	12(%rax), %edi
	addq	%rsi, %rdi
	movl	4(%rdx,%rdi), %edx
	bswap	%edx
	call	cxvisit
	movl	%eax, %r12d
	testl	%eax, %eax
	jne	.L257
	movl	48(%rbx), %r9d
	cmpl	%r14d, %r9d
	je	.L260
	movq	24(%rbx), %rdx
	leal	-1(%r9), %eax
	movq	16(%rdx), %rcx
	movzwl	28(%rdx), %edx
	leaq	(%rcx,%rax,8), %r10
	movl	(%rdi,%rdx), %eax
	movq	%rdx, %r8
	movl	4(%r10), %ecx
	bswap	%eax
	cmpl	%eax, (%r10)
	jne	.L260
	movq	16(%rbx), %rax
	movq	(%rax), %r10
	testq	%rdx, %rdx
	je	.L279
	xorl	%eax, %eax
	addq	%r10, %rcx
	jmp	.L280
	.p2align 4,,10
	.p2align 3
.L316:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L279
.L280:
	movzbl	(%rcx,%rax), %r11d
	cmpb	%r11b, (%rdi,%rax)
	je	.L316
	jmp	.L260
.L313:
	movl	%r8d, 52(%rbx)
	jmp	.L268
.L279:
	addl	$1, %ebp
	cmpl	%ebp, %r13d
	je	.L257
	movzwl	%r8w, %eax
	jmp	.L281
.L314:
	movl	48(%rbx), %edx
	testl	%edx, %edx
	jne	.L286
.L310:
	movq	16(%r14), %rcx
.L276:
	movl	%edx, %eax
	movl	88(%rsp), %edi
	addl	$1, %edx
	addl	$1, %r12d
	leaq	(%rcx,%rax,8), %rax
	movl	%r9d, (%rax)
	movl	%edi, 4(%rax)
	movl	%edx, 48(%rbx)
	cmpl	%r12d, %r13d
	jne	.L269
	movzwl	94(%rsp), %edi
.L278:
	movl	128(%rsp), %edx
	movq	104(%rsp), %rax
	xorl	%r12d, %r12d
	imulq	%rdi, %rdx
	subq	$24, %rax
	subq	%rdx, %rax
	movzwl	114(%rsp), %edx
	cmpq	%rdx, %rax
	setne	%r12b
	jmp	.L257
.L286:
	movq	16(%r14), %rcx
	leal	-1(%rdx), %r8d
	leaq	(%rcx,%r8,8), %r8
	movl	4(%r8), %r11d
	movl	(%r8), %edi
	xorl	%r8d, %r8d
	addq	%r11, %r10
	jmp	.L277
.L275:
	leaq	1(%r8), %r11
	cmpq	%rax, %r8
	je	.L284
	movq	%r11, %r8
.L277:
	movzbl	0(%rbp,%r8), %r11d
	cmpb	%r11b, (%r10,%r8)
	je	.L275
	jb	.L276
	jmp	.L260
.L272:
	movl	48(%rbx), %edx
	testl	%edx, %edx
	je	.L310
	movq	16(%r14), %rcx
	leal	-1(%rdx), %eax
	movl	(%rcx,%rax,8), %edi
.L284:
	cmpl	%edi, %r9d
	ja	.L276
	jmp	.L260
.L288:
	movl	%eax, %r12d
	jmp	.L257
	.p2align 4
	.def	cxheader;	.scl	3;	.type	32;	.endef
cxheader:
	movzbl	14(%rcx), %r9d
	movl	$2, %eax
	cmpl	%edx, %r9d
	jne	.L317
	cmpb	$1, 15(%rcx)
	jne	.L317
	cmpw	$1024, 16(%rcx)
	jne	.L317
	cmpw	$512, 18(%rcx)
	jne	.L317
	cmpw	$0, 502(%rcx)
	jne	.L317
	movl	%r8d, %edx
	movl	$20, %eax
	xorl	$1, %edx
	andl	$1, %edx
	jmp	.L320
	.p2align 4,,10
	.p2align 3
.L340:
	cmpl	$23, %eax
	ja	.L327
.L319:
	addq	$1, %rax
	cmpq	$502, %rax
	je	.L339
.L320:
	cmpb	$0, (%rcx,%rax)
	je	.L319
	testb	%dl, %dl
	je	.L340
.L327:
	movl	$2, %eax
.L317:
	ret
.L339:
	testl	%r8d, %r8d
	je	.L321
	cmpb	$82, 20(%rcx)
	movl	$2, %eax
	jne	.L317
	cmpb	$67, 21(%rcx)
	jne	.L317
	cmpb	$72, 22(%rcx)
	jne	.L317
	cmpb	$66, 23(%rcx)
	jne	.L317
.L321:
	cmpw	$1, 506(%rcx)
	movl	$2, %eax
	jne	.L317
	movzwl	504(%rcx), %edx
	cmpw	%dx, 510(%rcx)
	jne	.L317
	xorl	%eax, %eax
	cmpw	$0, 508(%rcx)
	setne	%al
	addl	%eax, %eax
	ret
	.p2align 4
	.def	hrdbf_app_order_sync;	.scl	3;	.type	32;	.endef
hrdbf_app_order_sync:
	movl	hrdbf_wa_cur(%rip), %ecx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33848, %rcx, %rdx
	addq	%rax, %rdx
	movq	33216(%rdx), %r8
	movl	33160(%rdx), %r9d
	cmpq	%r9, %r8
	jnb	.L342
	movq	33152(%rdx), %rdx
	movl	(%rdx,%r8,8), %edx
.L343:
	imulq	$33848, %rcx, %rcx
	addq	%rcx, %rax
	cmpq	%r9, %r8
	movq	%rdx, 24(%rax)
	setnb	39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L342:
	movl	16(%rdx), %edx
	addq	$1, %rdx
	jmp	.L343
	.p2align 4
	.def	hrdbf_app_pad_ll;	.scl	3;	.type	32;	.endef
hrdbf_app_pad_ll:
	pushq	%rbp
	movl	%edx, %r11d
	movq	%rcx, %r9
	pushq	%rdi
	movq	%rcx, %rdi
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	testq	%rcx, %rcx
	js	.L363
	jne	.L346
	movb	$48, (%rsp)
	movl	$1, %ecx
	subq	$1, %r11
	je	.L348
.L347:
	leaq	(%r8,%r9), %rdx
	leaq	(%rdx,%r11), %r10
	.p2align 4,,10
	.p2align 3
.L352:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%r10, %rdx
	jne	.L352
	addq	%r9, %r11
.L348:
	movq	%rsp, %r10
	addq	%r11, %r8
	leaq	(%r10,%rcx), %rdx
	.p2align 4,,10
	.p2align 3
.L353:
	movzbl	-1(%rdx), %r9d
	subq	$1, %rdx
	addq	$1, %r8
	movb	%r9b, -1(%r8)
	cmpq	%r10, %rdx
	jne	.L353
	addq	$40, %rsp
	leaq	(%rcx,%r11), %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L363:
	negq	%r9
.L346:
	xorl	%ecx, %ecx
	leaq	-1(%rsp), %rbp
	movabsq	$-3689348814741910323, %rsi
	.p2align 4,,10
	.p2align 3
.L349:
	movq	%r9, %rax
	movq	%rcx, %rbx
	addq	$1, %rcx
	mulq	%rsi
	movq	%r9, %rax
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %r10
	addq	%r10, %r10
	subq	%r10, %rax
	addl	$48, %eax
	movb	%al, 0(%rbp,%rcx)
	movq	%r9, %rax
	movq	%rdx, %r9
	cmpq	$9, %rax
	ja	.L349
	testq	%rdi, %rdi
	jns	.L355
	movb	$45, (%r8)
	addq	$2, %rbx
	movl	$1, %r9d
.L350:
	subq	%rbx, %r11
	jne	.L347
	movq	%r9, %r11
	jmp	.L348
.L355:
	movq	%rcx, %rbx
	xorl	%r9d, %r9d
	jmp	.L350
	.p2align 4
	.def	hrdbf_app_cursor_replant;	.scl	3;	.type	32;	.endef
hrdbf_app_cursor_replant:
	movl	hrdbf_wa_cur(%rip), %r10d
	leaq	hrdbf_wa_tab(%rip), %r11
	movq	%rcx, %r8
	imulq	$33848, %r10, %rax
	addq	%r11, %rax
	movl	33160(%rax), %ecx
	testl	%ecx, %ecx
	je	.L369
	movq	33152(%rax), %r9
	xorl	%eax, %eax
	jmp	.L368
	.p2align 4,,10
	.p2align 3
.L366:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.L365
.L368:
	movl	(%r9,%rax,8), %edx
	cmpq	%r8, %rdx
	jne	.L366
	imulq	$33848, %r10, %r10
	movq	%rax, 33216(%r11,%r10)
	ret
.L369:
	xorl	%ecx, %ecx
.L365:
	imulq	$33848, %r10, %r10
	movq	%rcx, 33216(%r11,%r10)
	ret
	.p2align 4
	.def	hrntx_file_close;	.scl	3;	.type	32;	.endef
hrntx_file_close:
	pushq	%r12
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$40, %rsp
	movq	$0, (%rcx)
	movq	$0, 8(%rcx)
	movq	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	movq	64(%rcx), %rcx
	testq	%rcx, %rcx
	je	.L374
	movq	$0, 64(%rbx)
	call	*__imp_CloseHandle(%rip)
	testl	%eax, %eax
	je	.L386
.L374:
	xorl	%r12d, %r12d
.L373:
	movq	32(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L375
	xorl	%edx, %edx
	movl	$32768, %r8d
	call	*__imp_VirtualFree(%rip)
	testl	%eax, %eax
	jne	.L387
	movl	$7, %r12d
.L375:
	movq	40(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L371
	xorl	%edx, %edx
	movl	$32768, %r8d
	call	*__imp_VirtualFree(%rip)
	testl	%eax, %eax
	je	.L378
	movq	$0, 40(%rbx)
	movq	$0, 56(%rbx)
.L371:
	addq	$40, %rsp
	movl	%r12d, %eax
	popq	%rbx
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L387:
	movq	$0, 32(%rbx)
	movq	$0, 48(%rbx)
	jmp	.L375
	.p2align 4,,10
	.p2align 3
.L386:
	movl	$7, %r12d
	jmp	.L373
	.p2align 4,,10
	.p2align 3
.L378:
	movl	$7, %r12d
	addq	$40, %rsp
	movl	%r12d, %eax
	popq	%rbx
	popq	%r12
	ret
	.p2align 4
	.def	hrdbf_app_write;	.scl	3;	.type	32;	.endef
hrdbf_app_write:
	pushq	%r12
	movq	%rcx, %r12
	pushq	%rbx
	xorl	%ebx, %ebx
	subq	$72, %rsp
	cmpb	$0, (%rcx)
	je	.L389
	.p2align 4,,10
	.p2align 3
.L390:
	addq	$1, %rbx
	cmpb	$0, (%r12,%rbx)
	jne	.L390
.L389:
	movl	$-12, %ecx
	call	*__imp_GetStdHandle(%rip)
	leaq	60(%rsp), %r9
	movl	%ebx, %r8d
	movq	%r12, %rdx
	movq	$0, 32(%rsp)
	movq	%rax, %rcx
	call	*__imp_WriteFile(%rip)
	addq	$72, %rsp
	popq	%rbx
	popq	%r12
	ret
	.p2align 4
	.def	write_at;	.scl	3;	.type	32;	.endef
write_at:
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	movq	%rcx, %rdi
	pushq	%rsi
	movq	%r8, %rsi
	xorl	%r8d, %r8d
	pushq	%rbx
	movq	%r9, %rbx
	xorl	%r9d, %r9d
	subq	$64, %rsp
	movq	32968(%rcx), %rcx
	call	*__imp_SetFilePointerEx(%rip)
	testl	%eax, %eax
	je	.L397
	movq	__imp_WriteFile(%rip), %rbp
	leaq	60(%rsp), %r12
	testq	%rbx, %rbx
	jne	.L398
	jmp	.L399
	.p2align 4,,10
	.p2align 3
.L410:
	movl	60(%rsp), %eax
	testl	%eax, %eax
	je	.L397
	cmpq	%rax, %rbx
	jb	.L397
	addq	%rax, %rsi
	subq	%rax, %rbx
	je	.L399
.L398:
	movq	32968(%rdi), %rcx
	movq	%r12, %r9
	movl	%ebx, %r8d
	movq	%rsi, %rdx
	movl	$0, 60(%rsp)
	movq	$0, 32(%rsp)
	call	*%rbp
	testl	%eax, %eax
	jne	.L410
.L397:
	addq	$64, %rsp
	movl	$7, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L399:
	addq	$64, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4
	.def	hrdbf_get.part.0;	.scl	3;	.type	32;	.endef
hrdbf_get.part.0:
	leal	-1(%rdx), %eax
	pushq	%r14
	xorl	%r11d, %r11d
	salq	$4, %rax
	pushq	%r13
	addq	%rcx, %rax
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movzbl	53(%rax), %r9d
	movb	%r9b, (%r8)
	movzbl	54(%rax), %ebx
	movb	%bl, 1(%r8)
	movzbl	55(%rax), %r10d
	movb	%r10b, 2(%r8)
	movq	24(%rcx), %rdx
	movl	16(%rcx), %esi
	cmpq	%rsi, %rdx
	ja	.L411
	movzwl	34(%rcx), %esi
	subq	$1, %rdx
	movzwl	56(%rax), %eax
	imulq	%rsi, %rdx
	movzwl	32(%rcx), %esi
	addq	%rsi, %rdx
	addq	%rax, %rdx
	addq	(%rcx), %rdx
	cmpb	$67, %r9b
	je	.L491
	cmpb	$78, %r9b
	je	.L492
	movzbl	(%rdx), %ecx
	cmpb	$68, %r9b
	je	.L493
	movl	%ecx, %eax
	andl	$-33, %eax
	cmpb	$84, %al
	je	.L438
	cmpb	$89, %al
	je	.L438
	movl	%ecx, %eax
	andl	$-9, %eax
	cmpb	$102, %al
	je	.L411
	subl	$32, %ecx
	movl	$5, %r11d
	cmpb	$46, %cl
	ja	.L411
	movabsq	$70645769568257, %r11
	shrq	%cl, %r11
	notq	%r11
	sall	$31, %r11d
	sarl	$31, %r11d
	andl	$5, %r11d
.L411:
	popq	%rbx
	movl	%r11d, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L438:
	xorl	%r11d, %r11d
	popq	%rbx
	popq	%rsi
	movb	$1, 28(%r8)
	popq	%rdi
	movl	%r11d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L492:
	movzbl	%bl, %ecx
	testl	%ecx, %ecx
	je	.L415
	movq	%rdx, %r9
	xorl	%eax, %eax
	jmp	.L416
	.p2align 4,,10
	.p2align 3
.L417:
	addl	$1, %eax
	addq	$1, %r9
	cmpl	%eax, %ecx
	je	.L415
.L416:
	movzbl	(%r9), %r11d
	cmpb	$32, %r11b
	je	.L417
	jmp	.L419
	.p2align 4,,10
	.p2align 3
.L443:
	movl	%r9d, %ecx
.L419:
	cmpl	%eax, %ecx
	jbe	.L418
	leal	-1(%rcx), %ebx
	cmpb	$32, (%rdx,%rbx)
	movq	%rbx, %r9
	je	.L443
	leal	-43(%r11), %ebx
	andl	$253, %ebx
	je	.L421
	movabsq	$9223372036854775807, %rdi
	xorl	%r12d, %r12d
.L441:
	movl	%eax, %ecx
	subl	%eax, %r9d
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	leaq	1(%rdx,%rcx), %rax
	leaq	(%rdx,%rcx), %r11
	xorl	%esi, %esi
	xorl	%edx, %edx
	movabsq	$-3689348814741910323, %r13
	addq	%rax, %r9
	jmp	.L425
	.p2align 4,,10
	.p2align 3
.L495:
	testl	%esi, %esi
	jne	.L462
	movl	$1, %esi
.L423:
	addq	$1, %r11
	cmpq	%r11, %r9
	je	.L494
.L425:
	movzbl	(%r11), %eax
	movq	%rax, %rcx
	cmpb	$46, %al
	je	.L495
.L462:
	subl	$48, %eax
	cmpl	$9, %eax
	ja	.L455
	movl	%eax, %r14d
	movq	%rdi, %rdx
	subq	%r14, %rdx
	movq	%rdx, %rax
	mulq	%r13
	shrq	$3, %rdx
	cmpq	%rbx, %rdx
	jb	.L452
	leaq	(%rbx,%rbx,4), %rax
	movl	$1, %edx
	leaq	-48(%rcx,%rax,2), %rbx
	testl	%esi, %esi
	je	.L423
	addl	$1, %ebp
	movl	%esi, %edx
	jmp	.L423
	.p2align 4,,10
	.p2align 3
.L491:
	popq	%rbx
	movl	%r11d, %eax
	popq	%rsi
	movq	%rdx, 8(%r8)
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L493:
	leaq	8(%rdx), %rcx
	movq	%rdx, %rax
	.p2align 4,,10
	.p2align 3
.L434:
	cmpb	$32, (%rax)
	jne	.L454
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.L434
	movl	$0, 24(%r8)
	xorl	%r11d, %r11d
	jmp	.L411
	.p2align 4,,10
	.p2align 3
.L455:
	movl	$5, %r11d
	jmp	.L411
	.p2align 4,,10
	.p2align 3
.L454:
	xorl	%r9d, %r9d
	.p2align 4,,10
	.p2align 3
.L433:
	movzbl	(%rdx), %eax
	leal	-48(%rax), %r10d
	cmpb	$9, %r10b
	ja	.L455
	leal	(%r9,%r9,4), %r9d
	addq	$1, %rdx
	leal	-48(%rax,%r9,2), %r9d
	cmpq	%rcx, %rdx
	jne	.L433
	movl	%r9d, %ecx
	movl	$5, %r11d
	imulq	$1374389535, %rcx, %rdx
	shrq	$37, %rdx
	movl	%edx, %eax
	imulq	$1374389535, %rax, %rax
	shrq	$37, %rax
	imull	$100, %eax, %r10d
	movl	%edx, %eax
	imull	$100, %edx, %edx
	subl	%r10d, %eax
	movl	%r9d, %r10d
	subl	%edx, %r10d
	leal	-1(%rax), %edx
	cmpl	$9999, %r9d
	jbe	.L411
	cmpl	$11, %edx
	ja	.L411
	testl	%r10d, %r10d
	je	.L411
	leaq	days.1(%rip), %r11
	movzbl	(%r11,%rdx), %edx
	cmpl	$2, %eax
	je	.L496
.L436:
	movl	$5, %r11d
	cmpl	%edx, %r10d
	ja	.L411
	movl	%r9d, 24(%r8)
	xorl	%r11d, %r11d
	jmp	.L411
	.p2align 4,,10
	.p2align 3
.L421:
	movabsq	$9223372036854775807, %r9
	cmpb	$45, %r11b
	sete	%dil
	sete	%r12b
	addl	$1, %eax
	movzbl	%dil, %edi
	movzbl	%r12b, %r12d
	addq	%r9, %rdi
.L422:
	cmpl	%eax, %ecx
	jbe	.L455
	leal	-1(%rcx), %r9d
	jmp	.L441
	.p2align 4,,10
	.p2align 3
.L452:
	movl	$4, %r11d
	jmp	.L411
	.p2align 4,,10
	.p2align 3
.L494:
	movl	$5, %r11d
	testl	%edx, %edx
	je	.L411
	cmpl	%ebp, %r10d
	jb	.L411
	leal	1(%rbp), %eax
	jbe	.L426
	movabsq	$922337203685477580, %rcx
	cmpq	%rcx, %rbx
	jbe	.L427
	jmp	.L452
	.p2align 4,,10
	.p2align 3
.L428:
	cmpq	%rcx, %rbx
	ja	.L452
.L427:
	leaq	(%rbx,%rbx,4), %rbx
	movl	%eax, %edx
	addl	$1, %eax
	addq	%rbx, %rbx
	cmpl	%edx, %r10d
	jne	.L428
	testl	%r12d, %r12d
	jne	.L440
.L431:
	movq	%rbx, 16(%r8)
	xorl	%r11d, %r11d
	jmp	.L411
.L418:
	je	.L415
	movl	%eax, %r9d
	movzbl	(%rdx,%r9), %r11d
	leal	-43(%r11), %r9d
	andl	$253, %r9d
	je	.L421
	movabsq	$9223372036854775807, %rdi
	xorl	%r12d, %r12d
	jmp	.L422
	.p2align 4,,10
	.p2align 3
.L415:
	movq	$0, 16(%r8)
	xorl	%r11d, %r11d
	jmp	.L411
.L496:
	movl	$3518437209, %eax
	imulq	%rax, %rcx
	shrq	$45, %rcx
	testb	$3, %cl
	jne	.L436
	imull	$-1030792151, %ecx, %ecx
	movl	%ecx, %eax
	rorl	$2, %eax
	cmpl	$42949672, %eax
	ja	.L437
	rorl	$4, %ecx
	cmpl	$10737418, %ecx
	ja	.L436
.L437:
	addl	$1, %edx
	jmp	.L436
.L426:
	testl	%r12d, %r12d
	je	.L431
	movabsq	$-9223372036854775808, %rax
	cmpq	%rax, %rbx
	je	.L431
.L440:
	negq	%rbx
	jmp	.L431
	.p2align 4
	.def	cxmark.isra.0;	.scl	3;	.type	32;	.endef
cxmark.isra.0:
	movq	%rcx, %r8
	movl	%edx, %ecx
	shrl	$3, %edx
	movl	$1, %eax
	andl	$7, %ecx
	addq	%r8, %rdx
	sall	%cl, %eax
	movzbl	(%rdx), %ecx
	testb	%al, %cl
	jne	.L497
	orl	%ecx, %eax
	movb	%al, (%rdx)
.L497:
	ret
	.p2align 4
	.globl	hrcdx_open
	.def	hrcdx_open;	.scl	2;	.type	32;	.endef
hrcdx_open:
	pushq	%r15
	leaq	-2048(%r8), %rax
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$968, %rsp
	movq	$0, (%rcx)
	movq	$512, 88(%rsp)
	movq	$0, 8(%rcx)
	movq	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	cmpq	$67106816, %rax
	ja	.L503
	movq	%rdx, %rdi
	testq	%rdx, %rdx
	je	.L503
	movq	%r8, %rsi
	testl	$511, %r8d
	jne	.L503
	movq	%r9, %rbp
	testq	%r9, %r9
	je	.L503
	cmpb	$0, 40(%r9)
	je	.L503
	movq	%rcx, %rbx
	movl	$1, %r8d
	movl	$224, %edx
	movq	%rdi, %rcx
	call	cxheader
	testl	%eax, %eax
	jne	.L499
	cmpw	$10, 12(%rdi)
	movl	$2, %eax
	jne	.L499
	cmpw	$1, 510(%rdi)
	jne	.L499
	cmpb	$0, 512(%rdi)
	jne	.L499
	movl	(%rdi), %r12d
	cmpl	$1023, %r12d
	jbe	.L503
	testl	$511, %r12d
	jne	.L503
	movl	%r12d, %edx
	leaq	-512(%rsi), %r13
	cmpq	%r13, %rdx
	ja	.L503
	leaq	(%rdi,%rdx), %r14
	cmpw	$3, (%r14)
	jne	.L499
	cmpw	$1, 2(%rdi,%rdx)
	jne	.L499
	cmpl	$-1, 4(%rdi,%rdx)
	jne	.L503
	cmpl	$-1, 8(%rdi,%rdx)
	jne	.L503
	leaq	96(%rsp), %r10
	movl	$10, %edx
	movq	%r14, %rcx
	movq	%r10, %r8
	movq	%r10, 72(%rsp)
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L499
	leaq	84(%rsp), %rax
	movq	72(%rsp), %r10
	xorl	%r8d, %r8d
	movq	%r14, %rcx
	movq	%rax, 48(%rsp)
	leaq	128(%rsp), %r15
	leaq	88(%rsp), %rax
	movl	$10, %r9d
	movq	%rax, 40(%rsp)
	movq	%r10, %rdx
	movq	%r15, 32(%rsp)
	call	cxkey
	testl	%eax, %eax
	jne	.L499
	movl	112(%rsp), %eax
	leal	24(%rax), %edx
	movq	88(%rsp), %rax
	subq	%rdx, %rax
	movzwl	98(%rsp), %edx
	cmpq	%rdx, %rax
	jne	.L503
	movl	84(%rsp), %eax
	cmpl	$1023, %eax
	jbe	.L503
	testl	$511, %eax
	jne	.L503
	movl	%eax, %r11d
	cmpq	%r11, %r13
	jb	.L503
	leaq	-1024(%rsi), %rdx
	cmpq	%r11, %rdx
	jb	.L503
	cmpl	%r12d, %eax
	je	.L503
	leal	512(%rax), %r10d
	cmpl	%r12d, %r10d
	je	.L503
	movabsq	$-8646911293074243583, %rdx
	xorl	%eax, %eax
	jmp	.L504
.L577:
	movq	%rdx, %r14
	shrq	%cl, %r14
	movq	%r14, %rcx
	andb	$1, %cl
	je	.L541
	addq	$1, %rax
	cmpq	$10, %rax
	je	.L576
.L504:
	movzbl	(%r15,%rax), %ecx
	subl	$32, %ecx
	cmpb	$63, %cl
	jbe	.L577
.L541:
	movl	$2, %eax
	jmp	.L499
	.p2align 4,,10
	.p2align 3
.L503:
	movl	$1, %eax
.L499:
	addq	$968, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L576:
	xorl	%r8d, %r8d
	leaq	(%rdi,%r11), %rcx
	movl	$96, %edx
	call	cxheader
	testl	%eax, %eax
	jne	.L499
	movzwl	510(%rdi,%r11), %eax
	leaq	-2(%rax), %rdx
	cmpq	$254, %rdx
	ja	.L541
	movl	%r10d, %edx
	leaq	(%rdx,%rax), %rcx
	cmpb	$0, -1(%rdi,%rcx)
	jne	.L541
	cmpb	$0, (%rdi,%rcx)
	jne	.L541
	xorl	%ecx, %ecx
	leaq	(%rdi,%rdx), %r14
	subq	$1, %rax
.L505:
	cmpb	$0, (%r14,%rcx)
	je	.L541
	addq	$1, %rcx
	cmpq	%rcx, %rax
	ja	.L505
	movzwl	36(%rbp), %ecx
	xorl	%r9d, %r9d
	movl	%ecx, 72(%rsp)
	movq	%rcx, %r8
.L506:
	cmpq	%r9, %r8
	jbe	.L541
	movq	%r9, %r10
	xorl	%edx, %edx
	salq	$4, %r10
	addq	%rbp, %r10
.L515:
	movzbl	42(%r10,%rdx), %ecx
	testb	%cl, %cl
	je	.L509
	leal	-97(%rcx), %r13d
	cmpb	$25, %r13b
	ja	.L510
	subl	$32, %ecx
.L510:
	movzbl	(%r14,%rdx), %r13d
	leal	-97(%r13), %r15d
	cmpb	$25, %r15b
	ja	.L511
	subl	$32, %r13d
.L511:
	cmpb	%cl, %r13b
	jne	.L509
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.L507
	cmpq	$11, %rdx
	jne	.L515
	cmpq	$11, %rax
	jne	.L509
.L513:
	cmpl	%r9d, 72(%rsp)
	je	.L541
	cmpb	$67, 53(%r10)
	jne	.L541
	movzbl	54(%r10), %eax
	cmpb	$-16, %al
	ja	.L540
	cmpw	12(%rdi,%r11), %ax
	jne	.L541
	movl	16(%rbp), %eax
	cmpq	1080(%rsp), %rax
	ja	.L545
	cmpq	$0, 1072(%rsp)
	jne	.L547
	testl	%eax, %eax
	jne	.L545
.L547:
	movq	%rsi, %r11
	addq	$7, %rax
	shrq	$9, %r11
	shrq	$3, %rax
	addq	$7, %r11
	shrq	$3, %r11
	cmpq	$0, 1088(%rsp)
	je	.L545
	addq	%r11, %rax
	cmpq	1096(%rsp), %rax
	ja	.L545
	xorl	%edx, %edx
.L517:
	movq	1088(%rsp), %rcx
	movb	$0, (%rcx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.L517
	movzbl	(%rcx), %eax
	testb	$1, %al
	jne	.L518
	orl	$1, %eax
	movb	%al, (%rcx)
.L518:
	testb	$2, %al
	jne	.L519
	movq	1088(%rsp), %rcx
	orl	$2, %eax
	movb	%al, (%rcx)
.L519:
	movq	1088(%rsp), %rcx
	movl	%r12d, %edx
	shrl	$9, %edx
	call	cxmark.isra.0
	movl	84(%rsp), %edx
	movq	1088(%rsp), %rcx
	shrl	$9, %edx
	call	cxmark.isra.0
	movl	84(%rsp), %edx
	movq	1088(%rsp), %rcx
	shrl	$9, %edx
	addl	$1, %edx
	call	cxmark.isra.0
	movq	0(%rbp), %rax
	movq	%rdi, 384(%rsp)
	leaq	640(%rsp), %rdx
	movq	%rbp, 400(%rsp)
	movq	%rax, (%rbx)
	movq	8(%rbp), %rax
	movq	%rbx, 408(%rsp)
	movq	%rax, 8(%rbx)
	movq	1072(%rsp), %rax
	movl	$0, 24(%rbx)
	movq	%rax, 16(%rbx)
	movzbl	54(%r10), %eax
	movw	%r9w, 30(%rbx)
	movw	%ax, 28(%rbx)
	movq	1088(%rsp), %rax
	movq	%rsi, 392(%rsp)
	leaq	384(%rsp), %rsi
	addq	%rax, %r11
	movq	%rax, 416(%rsp)
	movl	$4294967295, %eax
	movq	%r11, 424(%rsp)
	salq	$32, %rax
	movq	%rax, 432(%rsp)
	movq	%rsi, %rax
.L520:
	movl	$0, 312(%rax)
	addq	$4, %rax
	movl	$0, 52(%rax)
	cmpq	%rdx, %rax
	jne	.L520
	movl	84(%rsp), %eax
	xorl	%r8d, %r8d
	movq	%rsi, %rcx
	movl	(%rdi,%rax), %edx
	call	cxvisit
	testl	%eax, %eax
	je	.L578
.L521:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	jmp	.L499
.L507:
	cmpq	$11, %rax
	je	.L513
	movq	%r9, %rdx
	salq	$4, %rdx
	addq	%rbp, %rdx
	cmpb	$0, 42(%rdx,%rax)
	je	.L513
.L509:
	addq	$1, %r9
	jmp	.L506
.L545:
	movl	$3, %eax
	jmp	.L499
.L540:
	movl	$5, %eax
	jmp	.L499
.L578:
	movl	432(%rsp), %ecx
	movl	$4, %eax
	cmpl	16(%rbp), %ecx
	jne	.L521
	xorl	%edx, %edx
	jmp	.L523
.L579:
	cmpq	$63, %rdx
	ja	.L548
.L523:
	movl	56(%rsi,%rdx,4), %eax
	testl	%eax, %eax
	je	.L522
	xorl	%eax, %eax
	cmpl	$-1, 312(%rsi,%rdx,4)
	setne	%al
.L522:
	addq	$1, %rdx
	testb	$1, %al
	je	.L579
.L548:
	testl	%eax, %eax
	jne	.L521
	movl	%ecx, 24(%rbx)
	jmp	.L499
	.p2align 4
	.def	hrdbfw_release.isra.0;	.scl	3;	.type	32;	.endef
hrdbfw_release.isra.0:
	movl	$32768, %r8d
	xorl	%edx, %edx
	jmp	*__imp_VirtualFree(%rip)
	.p2align 4
	.def	put_number.isra.0;	.scl	3;	.type	32;	.endef
put_number.isra.0:
	movl	48(%rsp), %r10d
	movl	$3, %eax
	cmpb	$78, %dl
	jne	.L581
	movzwl	%r9w, %r9d
	movzbl	%r8b, %edx
	addq	%r9, %rcx
	cmpl	%r10d, %edx
	jb	.L602
	subl	%r10d, %edx
	je	.L587
	leal	-1(%rdx), %r9d
	movq	%rcx, %rax
	addq	%rcx, %r9
	.p2align 4,,10
	.p2align 3
.L588:
	movq	%rax, %r8
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%r9, %r8
	jne	.L588
.L587:
	testl	%r10d, %r10d
	je	.L586
	movq	40(%rsp), %r11
	leal	-1(%r10), %eax
	leaq	1(%r11,%rax), %r10
	subl	%r11d, %edx
	movq	%r11, %rax
	.p2align 4,,10
	.p2align 3
.L589:
	movzbl	(%rax), %r9d
	leal	(%rdx,%rax), %r8d
	addq	$1, %rax
	movb	%r9b, (%rcx,%r8)
	cmpq	%r10, %rax
	jne	.L589
.L586:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L581:
	ret
	.p2align 4,,10
	.p2align 3
.L602:
	movzbl	%r8b, %r8d
	leaq	(%rcx,%r8), %rax
	testl	%edx, %edx
	je	.L586
	.p2align 4,,10
	.p2align 3
.L585:
	movb	$42, (%rcx)
	addq	$1, %rcx
	cmpq	%rax, %rcx
	je	.L586
	movb	$42, (%rcx)
	addq	$1, %rcx
	cmpq	%rax, %rcx
	jne	.L585
	jmp	.L586
	.p2align 4
	.def	hrdbf_write_number_scaled.part.0;	.scl	3;	.type	32;	.endef
hrdbf_write_number_scaled.part.0:
	pushq	%r14
	movl	$4, %eax
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$160, %rsp
	movzbl	13(%rdx), %r13d
	cmpb	$17, %r13b
	ja	.L603
	movq	%rcx, %r12
	movq	%rdx, %rbx
	movq	%r8, %rcx
	movzbl	12(%rdx), %r8d
	cmpl	$17, %r9d
	ja	.L629
	cmpb	%r8b, %r13b
	jnb	.L629
	xorl	%r11d, %r11d
	testq	%rcx, %rcx
	jns	.L605
	negq	%rcx
	movl	$1, %r11d
.L605:
	movzbl	%r13b, %ebp
	cmpl	%ebp, %r9d
	jbe	.L606
	movl	%r9d, %eax
	subl	%ebp, %eax
	je	.L607
	xorl	%edx, %edx
	movl	$1, %r9d
	.p2align 4,,10
	.p2align 3
.L608:
	leaq	(%r9,%r9,4), %r9
	addl	$1, %edx
	addq	%r9, %r9
	cmpl	%edx, %eax
	jne	.L608
	movq	%rcx, %rax
	xorl	%edx, %edx
	divq	%r9
	shrq	%r9
	movq	%rax, %rcx
	cmpq	%r9, %rdx
	jb	.L609
.L607:
	addq	$1, %rcx
.L609:
	leaq	48(%rsp), %r9
	xorl	%r10d, %r10d
	movabsq	$-3689348814741910323, %rdi
	.p2align 4,,10
	.p2align 3
.L614:
	movq	%rcx, %rax
	movl	%r10d, %esi
	addq	$1, %r9
	addl	$1, %r10d
	mulq	%rdi
	movq	%rcx, %rax
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %r14
	addq	%r14, %r14
	subq	%r14, %rax
	movq	%rcx, %r14
	movq	%rdx, %rcx
	addl	$48, %eax
	movb	%al, -1(%r9)
	cmpq	$9, %r14
	ja	.L614
	movl	%r10d, %r14d
	movl	$1, %edx
	movl	$0, %ecx
	movzbl	%r8b, %edi
	subl	%ebp, %r14d
	cmpl	%r10d, %ebp
	movzwl	14(%rbx), %r9d
	cmovnb	%edx, %r14d
	testb	%r13b, %r13b
	leal	1(%rbp), %edx
	cmove	%ecx, %edx
	leal	(%r14,%r11), %ecx
	addl	%ecx, %edx
	cmpl	%edi, %edx
	ja	.L657
	testl	%r11d, %r11d
	je	.L620
	movb	$45, 96(%rsp)
.L620:
	cmpl	%r10d, %ebp
	jb	.L658
	leal	1(%r11), %edx
	movl	%r11d, %r11d
	movb	$48, 96(%rsp,%r11)
.L622:
	testb	%r13b, %r13b
	je	.L624
	cmpl	%r10d, %ebp
	movl	%edx, %ecx
	leal	1(%rdx), %eax
	cmovbe	%ebp, %r10d
	movb	$46, 96(%rsp,%rcx)
	subl	%r10d, %ebp
	je	.L625
	leal	1(%rbp,%rdx), %r11d
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.L626:
	movl	%edx, %ecx
	addl	$1, %edx
	movb	$48, 96(%rsp,%rcx)
	cmpl	%r11d, %edx
	jne	.L626
	addl	%ebp, %eax
.L625:
	leal	(%r10,%rax), %edx
	leal	-1(%r10,%rax), %r11d
	.p2align 4,,10
	.p2align 3
.L627:
	movl	%r11d, %r10d
	movl	%eax, %ecx
	subl	%eax, %r10d
	addl	$1, %eax
	movzbl	48(%rsp,%r10), %r10d
	movb	%r10b, 96(%rsp,%rcx)
	cmpl	%edx, %eax
	jne	.L627
.L624:
	leaq	96(%rsp), %rax
	movzbl	11(%rbx), %r10d
	movl	%edx, 40(%rsp)
	movq	%r12, %rcx
	movq	%rax, 32(%rsp)
	movl	%r10d, %edx
	call	put_number.isra.0
.L603:
	addq	$160, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L629:
	movl	$4, %eax
	jmp	.L603
	.p2align 4,,10
	.p2align 3
.L606:
	jnb	.L609
	movl	%ebp, %r10d
	subl	%r9d, %r10d
	je	.L609
	movabsq	$1844674407370955161, %rdx
	cmpq	%rdx, %rcx
	ja	.L610
	xorl	%eax, %eax
	jmp	.L611
	.p2align 4,,10
	.p2align 3
.L613:
	cmpq	%rdx, %rcx
	ja	.L610
.L611:
	leaq	(%rcx,%rcx,4), %rcx
	addl	$1, %eax
	addq	%rcx, %rcx
	cmpl	%eax, %r10d
	jne	.L613
	jmp	.L609
	.p2align 4,,10
	.p2align 3
.L658:
	testl	%r14d, %r14d
	je	.L633
	movl	%ecx, %edx
	addl	%r11d, %esi
	jmp	.L623
	.p2align 4,,10
	.p2align 3
.L659:
	movl	%esi, %eax
	movl	%edi, %r11d
	subl	%edi, %eax
	movzbl	48(%rsp,%rax), %eax
.L623:
	leal	1(%r11), %edi
	movl	%r11d, %r11d
	movb	%al, 96(%rsp,%r11)
	cmpl	%ecx, %edi
	jne	.L659
	jmp	.L622
	.p2align 4,,10
	.p2align 3
.L657:
	xorl	%eax, %eax
	leaq	(%r12,%r9), %rdx
	.p2align 4,,10
	.p2align 3
.L618:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %edi
	ja	.L618
	xorl	%eax, %eax
	jmp	.L603
	.p2align 4,,10
	.p2align 3
.L610:
	movzwl	14(%rbx), %edx
	xorl	%eax, %eax
	addq	%r12, %rdx
	.p2align 4,,10
	.p2align 3
.L612:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %r8d
	ja	.L612
	xorl	%eax, %eax
	jmp	.L603
.L633:
	movl	%r11d, %edx
	jmp	.L622
	.p2align 4
	.def	bn_shr_round;	.scl	3;	.type	32;	.endef
bn_shr_round:
	xorl	%eax, %eax
	testl	%edx, %edx
	je	.L709
	pushq	%rdi
	movq	%rcx, %r9
	movl	%edx, %r8d
	pushq	%rsi
	pushq	%rbx
	movl	288(%rcx), %r11d
	movl	%r11d, %r10d
	sall	$5, %r10d
	cmpl	%edx, %r10d
	jbe	.L712
	leal	-1(%rdx), %ecx
	cmpl	%ecx, %r10d
	ja	.L668
	xorl	%edx, %edx
	cmpl	$1, %r8d
	je	.L670
.L669:
	xorl	%ecx, %ecx
	jmp	.L673
	.p2align 4,,10
	.p2align 3
.L672:
	leal	1(%rcx), %eax
	addl	$2, %ecx
	cmpl	%ecx, %r8d
	jbe	.L713
	movl	%eax, %ecx
.L673:
	cmpl	%ecx, %r10d
	jbe	.L672
	movl	%ecx, %eax
	shrl	$5, %eax
	movl	(%r9,%rax,4), %eax
	shrl	%cl, %eax
	andl	$1, %eax
	je	.L672
.L671:
	leal	(%rax,%rdx,2), %eax
	cmpl	$31, %r8d
	jbe	.L670
	movl	%r8d, %esi
	shrl	$5, %esi
	cmpl	%esi, %r11d
	jbe	.L678
	leal	-1(%r11), %ecx
	movq	%r9, %rdx
	movl	%esi, %r10d
	subl	%esi, %ecx
	leaq	4(%r9,%rcx,4), %rbx
	.p2align 4,,10
	.p2align 3
.L677:
	movl	(%rdx,%r10,4), %ecx
	addq	$4, %rdx
	movl	%ecx, -4(%rdx)
	cmpq	%rbx, %rdx
	jne	.L677
.L678:
	movl	%r11d, %edx
	subl	%esi, %edx
	movl	%edx, 288(%r9)
	cmpl	%edx, %r11d
	jbe	.L670
	movl	%edx, %ecx
	leal	-1(%rsi), %r10d
	leaq	(%r9,%rcx,4), %rdx
	addq	%r10, %rcx
	leaq	4(%r9,%rcx,4), %rcx
	.p2align 4,,10
	.p2align 3
.L679:
	movl	$0, (%rdx)
	addq	$4, %rdx
	cmpq	%rcx, %rdx
	jne	.L679
.L670:
	movl	%r8d, %r11d
	andl	$31, %r11d
	je	.L660
	movl	288(%r9), %ecx
	leal	-1(%rcx), %edi
	cmpl	$1, %ecx
	jbe	.L680
	movl	$32, %ebx
	subl	$2, %ecx
	movq	%r9, %rdx
	subl	%r11d, %ebx
	leaq	4(%r9,%rcx,4), %rsi
	.p2align 4,,10
	.p2align 3
.L681:
	movl	(%rdx), %r8d
	movl	4(%rdx), %r10d
	movl	%r11d, %ecx
	addq	$4, %rdx
	shrl	%cl, %r8d
	movl	%ebx, %ecx
	sall	%cl, %r10d
	orl	%r10d, %r8d
	movl	%r8d, -4(%rdx)
	cmpq	%rdx, %rsi
	jne	.L681
	movl	%edi, %r8d
	movl	%r11d, %ecx
	movl	(%r9,%r8,4), %edx
	shrl	%cl, %edx
	movl	%edx, (%r9,%r8,4)
	testl	%edx, %edx
	jne	.L660
	movl	%edi, 288(%r9)
	jmp	.L660
	.p2align 4,,10
	.p2align 3
.L712:
	testl	%r10d, %r10d
	je	.L663
	xorl	%r11d, %r11d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L665:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%r9,%rdx,4), %edx
	shrl	%cl, %edx
	andl	$1, %edx
	cmovne	%edx, %eax
	cmovne	%ecx, %r11d
	addl	$1, %ecx
	cmpl	%ecx, %r10d
	jne	.L665
	testl	%eax, %eax
	je	.L663
	xorl	%ebx, %ebx
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L666:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%r9,%rdx,4), %edx
	shrl	%cl, %edx
	addl	$1, %ecx
	andl	$1, %edx
	addl	%edx, %ebx
	cmpl	%ecx, %r10d
	jne	.L666
	subl	$1, %r8d
	cmpl	%r11d, %r8d
	ja	.L663
	jne	.L688
	movl	$2, %eax
	cmpl	$1, %ebx
	je	.L663
.L688:
	movl	$3, %eax
	.p2align 4,,10
	.p2align 3
.L663:
	movl	$1, 288(%r9)
	movl	$0, (%r9)
.L660:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
	.p2align 3
.L709:
	ret
	.p2align 4,,10
	.p2align 3
.L668:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%r9,%rdx,4), %edx
	shrl	%cl, %edx
	andl	$1, %edx
	cmpl	$1, %r8d
	jne	.L669
	jmp	.L671
	.p2align 4,,10
	.p2align 3
.L713:
	xorl	%eax, %eax
	jmp	.L671
.L680:
	movl	%r11d, %ecx
	shrl	%cl, (%r9,%rdi,4)
	jmp	.L660
	.p2align 4
	.def	fdec;	.scl	3;	.type	32;	.endef
fdec:
	pushq	%rsi
	movq	%rcx, %r8
	xorl	%r10d, %r10d
	movabsq	$-3689348814741910323, %r9
	pushq	%rbx
	subq	$56, %rsp
	.p2align 4,,10
	.p2align 3
.L715:
	movq	%r8, %rax
	movq	%r8, %rcx
	mulq	%r9
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %rcx
	movl	%r10d, %eax
	addl	$1, %r10d
	addl	$48, %ecx
	movb	%cl, 16(%rsp,%rax)
	movq	%r8, %rax
	movq	%rdx, %r8
	cmpq	$9, %rax
	jbe	.L723
	cmpl	$19, %r10d
	jbe	.L715
.L723:
	leaq	fsink(%rip), %rbx
	movl	fsink_len(%rip), %edx
	leaq	14(%rsp), %rsi
	leaq	159(%rbx), %r9
	.p2align 4,,10
	.p2align 3
.L721:
	movl	%edx, %eax
	movb	%cl, 14(%rsp)
	leal	-1(%r10), %r11d
	movq	%rsi, %rdx
	addq	%rbx, %rax
	movb	$0, 15(%rsp)
	cmpq	%r9, %rax
	jb	.L717
	jmp	.L718
	.p2align 4,,10
	.p2align 3
.L719:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %r8
	cmpq	%r9, %rax
	jnb	.L718
	movzbl	1(%rdx), %ecx
	movq	%r8, %rdx
.L717:
	testb	%cl, %cl
	jne	.L719
.L718:
	movb	$0, (%rax)
	subq	%rbx, %rax
	movl	%eax, fsink_len(%rip)
	movl	%eax, %edx
	testl	%r11d, %r11d
	je	.L714
	leal	-2(%r10), %eax
	movl	%r11d, %r10d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.L721
	.p2align 4,,10
	.p2align 3
.L714:
	addq	$56, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4
	.def	hrdbf_app_exit;	.scl	3;	.type	32;	.endef
hrdbf_app_exit:
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	leaq	33136+hrdbf_wa_tab(%rip), %rbx
	leaq	270784(%rbx), %rsi
	subq	$40, %rsp
	movq	__imp_CloseHandle(%rip), %rbp
	movq	__imp_VirtualFree(%rip), %rdi
	.p2align 4,,10
	.p2align 3
.L735:
	movq	%rbx, %rcx
	call	hrntx_file_close
	movq	-168(%rbx), %rcx
	xorl	%eax, %eax
	movq	$0, -33136(%rbx)
	movq	$0, -33128(%rbx)
	movl	$0, -33120(%rbx)
	movq	$0, -33112(%rbx)
	movw	%ax, -33100(%rbx)
	movb	$0, -33096(%rbx)
	movb	$1, -33098(%rbx)
	movb	$1, -33097(%rbx)
	movl	$0, -176(%rbx)
	testq	%rcx, %rcx
	je	.L731
	movq	$0, -168(%rbx)
	call	*%rbp
.L731:
	movq	-192(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L733
	xorl	%edx, %edx
	movl	$32768, %r8d
	call	*%rdi
	testl	%eax, %eax
	je	.L733
	movq	$0, -192(%rbx)
	movq	$0, -184(%rbx)
.L733:
	addq	$33848, %rbx
	cmpq	%rsi, %rbx
	jne	.L735
	movl	$1, %ecx
	call	*__imp_ExitProcess(%rip)
	.p2align 4
	.def	hrdbf_app_fail;	.scl	3;	.type	32;	.endef
hrdbf_app_fail:
	subq	$40, %rsp
	call	hrdbf_app_write
	call	hrdbf_app_exit
	.p2align 4
	.def	hrdbf_fmt_harbour.part.0;	.scl	3;	.type	32;	.endef
hrdbf_fmt_harbour.part.0:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%xmm2, %r12
	pushq	%rbp
	shrq	$52, %r12
	pushq	%rdi
	andl	$2047, %r12d
	pushq	%rsi
	pushq	%rbx
	subq	$2328, %rsp
	movl	%edx, 2408(%rsp)
	movl	%r9d, 2424(%rsp)
	movq	%xmm2, 56(%rsp)
	cmpq	$2047, %r12
	je	.L754
	movabsq	$4503599627370495, %rax
	andq	56(%rsp), %rax
	movq	%rcx, %rsi
	movq	%rax, 40(%rsp)
	testq	%r12, %r12
	je	.L992
	btsq	$52, 40(%rsp)
	movq	40(%rsp), %rax
	leal	-1075(%r12), %r15d
	movl	$2, %r10d
	subl	$735, %r12d
	movq	%rax, 64(%rsp)
.L752:
	movl	%r10d, 352(%rsp)
	movl	$340, %r9d
	xorl	%r11d, %r11d
	leaq	64(%rsp), %rdi
	leaq	68(%rsp), %rbx
	.p2align 4,,10
	.p2align 3
.L757:
	leal	-1(%r10), %eax
	movq	%rdi, %rcx
	leaq	(%rbx,%rax,4), %r8
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L758:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%r8, %rcx
	jne	.L758
	testq	%rax, %rax
	je	.L759
	movl	%r10d, %edx
	movl	$1, %r11d
	addl	$1, %r10d
	movl	%eax, 64(%rsp,%rdx,4)
.L759:
	subl	$1, %r9d
	jne	.L757
	testb	%r11b, %r11b
	je	.L761
	movl	%r10d, 352(%rsp)
.L761:
	testl	%r12d, %r12d
	js	.L762
	movl	%r12d, %edx
	movq	%rdi, %rcx
	call	bn_shl
.L989:
	movl	352(%rsp), %eax
.L765:
	xorl	%ebx, %ebx
	jmp	.L763
	.p2align 4,,10
	.p2align 3
.L768:
	cmpq	$80, %rbx
	je	.L993
	movq	%rdi, %rcx
	call	bn_divmod_1e9
	movl	%eax, 1280(%rsp,%rbx,4)
	movl	352(%rsp), %eax
	addq	$1, %rbx
.L763:
	movl	%ebx, %r10d
	cmpl	$1, %eax
	jne	.L768
	movl	64(%rsp), %ebp
	testl	%ebp, %ebp
	jne	.L768
	testl	%ebx, %ebx
	jne	.L994
	movl	2424(%rsp), %ebx
	testl	%ebx, %ebx
	je	.L753
	movl	2424(%rsp), %eax
	addl	$2, %eax
	cmpl	%eax, 2408(%rsp)
	jnb	.L995
.L754:
	xorl	%eax, %eax
.L746:
	addq	$2328, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.L992:
	testq	%rax, %rax
	jne	.L996
	movl	2424(%rsp), %r13d
	testl	%r13d, %r13d
	je	.L753
	movl	2424(%rsp), %eax
	addl	$2, %eax
	cmpl	%eax, 2408(%rsp)
	jb	.L754
	movl	2424(%rsp), %edi
	movl	$11824, %ecx
	leaq	2(%rsi), %rdx
	movw	%cx, (%rsi)
	leal	-1(%rdi), %ecx
	leaq	3(%rsi,%rcx), %rcx
.L756:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.L756
	jmp	.L746
.L753:
	movl	2408(%rsp), %r12d
	testl	%r12d, %r12d
	je	.L754
	movb	$48, (%rsi)
	movl	$1, %eax
	jmp	.L746
.L996:
	movq	40(%rsp), %rax
	movl	$-734, %r12d
	movl	$-1074, %r15d
	movq	%rax, 64(%rsp)
	shrq	$32, %rax
	cmpq	$1, %rax
	sbbl	%r10d, %r10d
	addl	$2, %r10d
	jmp	.L752
.L762:
	movl	$-340, %edx
	movq	%rdi, %rcx
	subl	%r15d, %edx
	call	bn_shr_round
	cmpl	$1, %eax
	jbe	.L989
	movl	352(%rsp), %eax
	testl	%eax, %eax
	je	.L861
	leal	-1(%rax), %edx
	movq	%rdi, %r8
	leaq	(%rbx,%rdx,4), %r9
	movl	$1, %edx
.L767:
	movl	(%r8), %ecx
	addq	$4, %r8
	addq	%rcx, %rdx
	movl	%edx, -4(%r8)
	shrq	$32, %rdx
	cmpq	%r9, %r8
	jne	.L767
	testq	%rdx, %rdx
	je	.L765
	leal	1(%rax), %edx
.L766:
	movl	%eax, %eax
	movl	%edx, 352(%rsp)
	movl	$1, 64(%rsp,%rax,4)
	movl	%edx, %eax
	jmp	.L765
.L993:
	movl	$79, %r10d
.L771:
	movl	%r10d, %eax
	movl	$1, %edx
	leaq	975(%rsp), %rbx
	movl	$3435973837, %r11d
	movl	1280(%rsp,%rax,4), %ecx
.L775:
	movl	%ecx, %r8d
	movl	%ecx, %eax
	movl	%edx, %r12d
	imulq	%r11, %r8
	shrq	$35, %r8
	leal	(%r8,%r8,4), %r9d
	addl	%r9d, %r9d
	subl	%r9d, %eax
	movl	%ecx, %r9d
	movl	%r8d, %ecx
	movq	%rdx, %r8
	addl	$48, %eax
	movb	%al, (%rbx,%rdx)
	addq	$1, %rdx
	cmpl	$9, %r9d
	ja	.L775
	leaq	1600(%rsp), %r13
	addq	%r13, %r8
	movq	%r13, %rdx
	leal	-1(%r12,%r13), %ecx
	jmp	.L777
.L997:
	movl	%ecx, %eax
	subl	%edx, %eax
	movzbl	976(%rsp,%rax), %eax
.L777:
	movb	%al, (%rdx)
	addq	$1, %rdx
	cmpq	%r8, %rdx
	jne	.L997
	testl	%r10d, %r10d
	je	.L778
	leal	-1(%r10), %eax
	leal	-1(%r12), %edi
	movl	$3435973837, %ebx
	leaq	1280(%rsp), %r14
	leaq	(%r14,%rax,4), %rbp
.L780:
	movl	%edi, %r9d
	movl	0(%rbp), %edx
	addl	$9, %edi
	movl	%edi, %ecx
	.p2align 4,,10
	.p2align 3
.L779:
	movl	%edx, %eax
	movl	%ecx, %r8d
	subl	$1, %ecx
	imulq	%rbx, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %r11d
	addl	%r11d, %r11d
	subl	%r11d, %edx
	addl	$48, %edx
	movb	%dl, 1600(%rsp,%r8)
	movl	%eax, %edx
	cmpl	%r9d, %ecx
	jne	.L779
	leaq	-4(%rbp), %rax
	cmpq	%rbp, %r14
	je	.L998
	movq	%rax, %rbp
	jmp	.L780
.L998:
	leal	(%r10,%r10,8), %eax
	addl	%eax, %r12d
.L778:
	leal	-341(%r12), %eax
	xorl	%r10d, %r10d
	movl	$340, %r9d
	movl	%eax, 52(%rsp)
	movq	40(%rsp), %rax
	leaq	368(%rsp), %r11
	leaq	372(%rsp), %rbx
	leaq	(%rax,%rax), %rbp
	leaq	1(%rbp), %rax
	movq	%rax, 368(%rsp)
	shrq	$32, %rax
	setne	%r10b
	xorl	%edi, %edi
	addl	$1, %r10d
	movl	%r10d, 656(%rsp)
	.p2align 4,,10
	.p2align 3
.L782:
	leal	-1(%r10), %eax
	movq	%r11, %rcx
	leaq	(%rbx,%rax,4), %r8
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L783:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %r8
	jne	.L783
	testq	%rax, %rax
	je	.L784
	movl	%r10d, %edx
	movl	$1, %edi
	addl	$1, %r10d
	movl	%eax, 368(%rsp,%rdx,4)
.L784:
	subl	$1, %r9d
	jne	.L782
	testb	%dil, %dil
	je	.L786
	movl	%r10d, 656(%rsp)
.L786:
	leal	339(%r15), %r14d
	movq	%r11, %rcx
	movl	%r14d, %edx
	call	bn_shl
	cmpl	$-1074, %r15d
	movabsq	$4503599627370496, %rax
	setne	%r11b
	cmpq	%rax, 40(%rsp)
	sete	%al
	andb	%al, %r11b
	je	.L787
	movl	$340, %ebx
	xorl	%ebp, %ebp
	movl	$2, %edi
	movabsq	$18014398509481983, %rax
	movq	%rax, 672(%rsp)
	leaq	672(%rsp), %r9
	leaq	676(%rsp), %r10
	movl	$2, 960(%rsp)
	.p2align 4,,10
	.p2align 3
.L788:
	leal	-1(%rdi), %eax
	movq	%r9, %rcx
	leaq	(%r10,%rax,4), %r8
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L789:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %r8
	jne	.L789
	testq	%rax, %rax
	je	.L790
	movl	%edi, %edx
	movl	%r11d, %ebp
	addl	$1, %edi
	movl	%eax, 672(%rsp,%rdx,4)
.L790:
	subl	$1, %ebx
	jne	.L788
	testb	%bpl, %bpl
	je	.L792
	movl	%edi, 960(%rsp)
.L792:
	leal	338(%r15), %edx
	movq	%r9, %rcx
	call	bn_shl
.L793:
	leaq	976(%rsp), %rbx
	cmpl	$1, %r12d
	je	.L800
	movq	%rsi, 2400(%rsp)
	movl	$1, %ebp
	movl	%r12d, %esi
	leaq	1601(%rsp), %rdi
	leaq	976(%rsp), %rbx
.L827:
	movq	%r13, %rcx
	xorl	%r8d, %r8d
	.p2align 4,,10
	.p2align 3
.L801:
	movzbl	(%rcx), %eax
	leaq	(%r8,%r8,4), %rdx
	addq	$1, %rcx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rdx,2), %r8
	cmpq	%rcx, %rdi
	jne	.L801
	cmpb	$53, (%rdi)
	ja	.L802
	je	.L999
.L803:
	movl	%r12d, %r11d
	subl	%ebp, %r11d
	cmpq	$9, %r8
	ja	.L1000
.L805:
	xorl	%r9d, %r9d
	movq	%r8, 976(%rsp)
	shrq	$32, %r8
	leaq	980(%rsp), %r14
	setne	%r9b
	xorl	%r10d, %r10d
	xorl	%r15d, %r15d
	addl	$1, %r9d
	movl	%r9d, 1264(%rsp)
	testl	%r11d, %r11d
	je	.L809
	.p2align 4,,10
	.p2align 3
.L808:
	leal	-1(%r9), %eax
	movq	%rbx, %rdx
	leaq	(%r14,%rax,4), %rcx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L810:
	movl	(%rdx), %r8d
	addq	$4, %rdx
	leaq	(%r8,%r8,4), %r8
	addq	%r8, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rcx, %rdx
	jne	.L810
	testq	%rax, %rax
	je	.L811
	movl	%r9d, %edx
	movl	$1, %r15d
	addl	$1, %r9d
	movl	%eax, 976(%rsp,%rdx,4)
.L811:
	addl	$1, %r10d
	cmpl	%r11d, %r10d
	jne	.L808
	testb	%r15b, %r15b
	je	.L809
	movl	%r9d, 1264(%rsp)
.L809:
	movl	%r11d, %edx
	movq	%rbx, %rcx
	call	bn_shl
	movl	1264(%rsp), %r8d
	cmpl	960(%rsp), %r8d
	je	.L814
	jnb	.L815
	cmpl	656(%rsp), %r8d
	jne	.L816
	movl	$-1, %ecx
	leal	-1(%r8), %eax
	jmp	.L823
	.p2align 4,,10
	.p2align 3
.L826:
	movl	%eax, %edx
	subl	$1, %eax
	movl	368(%rsp,%rdx,4), %r14d
	cmpl	%r14d, 976(%rsp,%rdx,4)
	jne	.L1001
.L823:
	cmpl	$-1, %eax
	jne	.L826
.L822:
	testb	$1, 40(%rsp)
	je	.L981
.L816:
	addl	$1, %ebp
	subl	$1, %esi
	addq	$1, %rdi
	cmpl	$17, %ebp
	ja	.L982
	cmpl	%r12d, %ebp
	jb	.L827
.L982:
	movq	2400(%rsp), %rsi
.L800:
	cmpl	$17, %r12d
	movl	$17, %ebp
	cmovbe	%r12d, %ebp
.L829:
	xorl	%edx, %edx
	xorl	%r8d, %r8d
.L830:
	movzbl	0(%r13,%rdx), %eax
	leaq	(%r8,%r8,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %r8
	cmpl	%edx, %ebp
	ja	.L830
	cmpl	%r12d, %ebp
	jnb	.L831
	movl	%ebp, %eax
	cmpb	$53, 1600(%rsp,%rax)
	ja	.L832
	jne	.L831
	testb	$1, %r8b
	jne	.L832
	leal	1(%rbp), %edx
	cmpl	%r12d, %edx
	jnb	.L831
	leal	-2(%r12), %eax
	leaq	0(%r13,%rdx), %rcx
	subl	%ebp, %eax
	leaq	1(%r13,%rdx), %rdx
	addq	%rdx, %rax
	jmp	.L833
.L1002:
	addq	$1, %rcx
	cmpq	%rcx, %rax
	je	.L831
.L833:
	cmpb	$48, (%rcx)
	je	.L1002
.L832:
	addq	$1, %r8
.L831:
	movabsq	$-3689348814741910323, %r10
	xorl	%ecx, %ecx
.L834:
	movq	%r8, %rax
	movl	%ecx, %r9d
	addq	$1, %rbx
	addl	$1, %ecx
	mulq	%r10
	movq	%r8, %rax
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %r11
	addq	%r11, %r11
	subq	%r11, %rax
	movq	%r8, %r11
	movq	%rdx, %r8
	addl	$48, %eax
	movb	%al, -1(%rbx)
	cmpq	$9, %r11
	ja	.L834
	cmpl	%ebp, %ecx
	jbe	.L835
	leal	-340(%r12), %eax
	xorl	%ecx, %ecx
	movl	%eax, 52(%rsp)
	testl	%r9d, %r9d
	je	.L839
	leal	-1(%r9), %eax
	movl	%r9d, %ecx
	movq	%rax, %rdx
	movzbl	976(%rsp,%rax), %eax
	movl	%edx, %r9d
.L835:
	xorl	%edx, %edx
	jmp	.L837
.L1003:
	movl	%r9d, %eax
	subl	%edx, %eax
	movzbl	976(%rsp,%rax), %eax
.L837:
	movb	%al, 0(%r13,%rdx)
	addq	$1, %rdx
	cmpl	%ecx, %edx
	jb	.L1003
	cmpl	$1, %ecx
	jbe	.L838
.L1004:
	leal	-1(%rcx), %edx
	cmpb	$48, 1600(%rsp,%rdx)
	movq	%rdx, %rax
	jne	.L838
	movl	%eax, %ecx
.L839:
	cmpl	$1, %ecx
	ja	.L1004
.L838:
	movl	2424(%rsp), %edi
	movq	56(%rsp), %rax
	leal	1(%rdi), %r9d
	movl	52(%rsp), %edi
	shrq	$63, %rax
	movl	%eax, %r10d
	leal	(%rdi,%r9), %r8d
	testl	%r8d, %r8d
	jle	.L1005
	cmpl	%ecx, %r8d
	jge	.L844
	movslq	%r8d, %rdx
	cmpb	$52, 1600(%rsp,%rdx)
	jbe	.L850
	leal	-1(%r8), %edx
	movq	%rdx, %rcx
	addq	%r13, %rdx
	subl	%edx, %ecx
	movl	%ecx, %r11d
	jmp	.L847
.L846:
	movb	$48, (%rdx)
	leaq	-1(%rdx), %rcx
	cmpq	%rdx, %r13
	je	.L1006
	movq	%rcx, %rdx
.L847:
	movzbl	(%rdx), %ecx
	leal	(%r11,%rdx), %ebx
	cmpb	$57, %cl
	je	.L846
	movl	%ebx, %edx
	addl	$1, %ecx
	movb	%cl, 1600(%rsp,%rdx)
	jmp	.L850
	.p2align 4,,10
	.p2align 3
.L1008:
	leal	-1(%r8), %ecx
	cmpb	$48, 1600(%rsp,%rcx)
	movq	%rcx, %rdx
	jne	.L1007
	movl	%edx, %r8d
.L850:
	cmpl	$1, %r8d
	jne	.L1008
.L849:
	xorl	%edx, %edx
	cmpb	$48, 1600(%rsp)
	movl	$1, %ecx
	cmove	%edx, %eax
	cmove	%edx, %r10d
	jmp	.L842
	.p2align 4,,10
	.p2align 3
.L814:
	leal	-1(%r8), %eax
	movl	%eax, %edx
	jmp	.L819
	.p2align 4,,10
	.p2align 3
.L821:
	movl	%edx, %ecx
	subl	$1, %edx
	movl	672(%rsp,%rcx,4), %r14d
	cmpl	%r14d, 976(%rsp,%rcx,4)
	jne	.L1009
.L819:
	cmpl	$-1, %edx
	jne	.L821
	xorl	%ecx, %ecx
	cmpl	%r8d, 656(%rsp)
	je	.L823
	jmp	.L822
.L999:
	testb	$1, %r8b
	jne	.L802
	leal	1(%rbp), %eax
	cmpl	%r12d, %eax
	jnb	.L803
	leal	-3(%rsi), %edx
	leaq	1(%rdi), %rax
	leaq	2(%rdi,%rdx), %rdx
	jmp	.L804
.L1010:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L803
.L804:
	cmpb	$48, (%rax)
	je	.L1010
.L802:
	movl	%r12d, %r11d
	addq	$1, %r8
	subl	%ebp, %r11d
	cmpq	$9, %r8
	jbe	.L805
.L1000:
	movq	%r8, %rdx
	movl	$1, %r9d
	.p2align 4,,10
	.p2align 3
.L806:
	movabsq	$-3689348814741910323, %rax
	movq	%rdx, %rcx
	addl	$1, %r9d
	mulq	%rdx
	shrq	$3, %rdx
	cmpq	$99, %rcx
	ja	.L806
	cmpl	%ebp, %r9d
	jbe	.L805
	movabsq	$-3689348814741910323, %rax
	movl	%esi, %r11d
	mulq	%r8
	movq	%rdx, %r8
	shrq	$3, %r8
	jmp	.L805
.L1001:
	jnb	.L825
	cmpl	$1, %ecx
	je	.L981
.L825:
	testl	%ecx, %ecx
	jne	.L816
	jmp	.L822
.L1009:
	jnb	.L820
	movl	$-1, %ecx
	cmpl	656(%rsp), %r8d
	je	.L823
	jmp	.L816
.L815:
	cmpl	656(%rsp), %r8d
	jne	.L990
	movl	$1, %ecx
	leal	-1(%r8), %eax
	jmp	.L823
.L990:
	jnb	.L816
.L981:
	movq	2400(%rsp), %rsi
	jmp	.L829
.L820:
	cmpl	656(%rsp), %r8d
	jne	.L990
	movl	$1, %ecx
	jmp	.L823
.L787:
	subq	$1, %rbp
	xorl	%edi, %edi
	movl	$340, %ebx
	movq	%rbp, 672(%rsp)
	shrq	$32, %rbp
	leaq	672(%rsp), %r9
	leaq	676(%rsp), %r10
	setne	%dil
	addl	$1, %edi
	movl	%edi, 960(%rsp)
	.p2align 4,,10
	.p2align 3
.L795:
	leal	-1(%rdi), %eax
	movq	%r9, %rcx
	leaq	(%r10,%rax,4), %r8
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L796:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%r8, %rcx
	jne	.L796
	testq	%rax, %rax
	je	.L797
	movl	%edi, %edx
	movl	$1, %r11d
	addl	$1, %edi
	movl	%eax, 672(%rsp,%rdx,4)
.L797:
	subl	$1, %ebx
	jne	.L795
	testb	%r11b, %r11b
	je	.L799
	movl	%edi, 960(%rsp)
.L799:
	movl	%r14d, %edx
	movq	%r9, %rcx
	call	bn_shl
	jmp	.L793
.L844:
	cmpl	$1, %ecx
	je	.L849
.L842:
	movl	52(%rsp), %edi
	movl	$1, %r8d
	leal	1(%rdi), %edx
	testl	%edi, %edi
	cmovs	%r8d, %edx
.L851:
	movl	2424(%rsp), %r11d
	leal	(%rdx,%r9), %r8d
	testl	%r11d, %r11d
	cmovne	%r8d, %edx
	addl	%edx, %eax
	movl	$400, %edx
	cmpl	$400, 2408(%rsp)
	cmovle	2408(%rsp), %edx
	cmpl	%edx, %eax
	jg	.L754
	testl	%r10d, %r10d
	je	.L875
	movb	$45, (%rsi)
	leaq	1(%rsi), %rdx
	movl	$2, %eax
.L853:
	movl	52(%rsp), %edi
	testl	%edi, %edi
	js	.L854
	leal	1(%rdi), %eax
	xorl	%edx, %edx
	movslq	%eax, %rbx
.L856:
	leal	(%r10,%rdx), %r8d
	movl	$48, %r11d
	cmpl	%ecx, %edx
	jnb	.L855
	movzbl	0(%r13,%rdx), %r11d
.L855:
	addq	$1, %rdx
	movb	%r11b, (%rsi,%r8)
	cmpq	%rdx, %rbx
	jne	.L856
	addl	%r10d, %eax
.L857:
	movl	2424(%rsp), %r8d
	testl	%r8d, %r8d
	je	.L746
	movl	52(%rsp), %edi
	movl	%eax, %edx
	movl	%eax, %r11d
	movb	$46, (%rsi,%rdx)
	leal	(%r9,%rdi), %ebx
	leal	1(%rdi), %edx
	subl	%edi, %r11d
	jmp	.L859
.L1012:
	cmpl	%ecx, %edx
	jnb	.L877
	movslq	%edx, %r10
	movzbl	1600(%rsp,%r10), %r10d
.L858:
	addl	$1, %edx
	movb	%r10b, (%rsi,%r8)
	cmpl	%edx, %ebx
	je	.L1011
.L859:
	leal	(%r11,%rdx), %r8d
	testl	%edx, %edx
	jns	.L1012
.L877:
	movl	$48, %r10d
	jmp	.L858
.L875:
	movq	%rsi, %rdx
	movl	$1, %eax
	jmp	.L853
.L1005:
	jne	.L841
	cmpb	$52, 1600(%rsp)
	jbe	.L841
	movl	2424(%rsp), %edi
	movb	$49, 1600(%rsp)
	movl	$1, %ecx
	negl	%edi
	movl	%edi, 52(%rsp)
	jmp	.L842
.L841:
	xorl	%r10d, %r10d
	xorl	%eax, %eax
	movl	$1, %edx
	movl	$1, %ecx
	movb	$48, 1600(%rsp)
	movl	$0, 52(%rsp)
	jmp	.L851
.L854:
	movb	$48, (%rdx)
	jmp	.L857
.L1011:
	addl	%r9d, %eax
	jmp	.L746
.L994:
	subl	$1, %r10d
	jmp	.L771
.L995:
	movl	2424(%rsp), %edi
	movl	$11824, %edx
	movw	%dx, (%rsi)
	leaq	2(%rsi), %rdx
	leal	-1(%rdi), %ecx
	leaq	3(%rsi,%rcx), %rcx
.L774:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.L774
	jmp	.L746
.L1007:
	movl	%r8d, %ecx
	jmp	.L842
.L861:
	movl	$1, %edx
	jmp	.L766
.L1006:
	addl	$1, 52(%rsp)
	movb	$49, 1600(%rsp)
	jmp	.L850
	.p2align 4
	.def	hrdbf_write_number_double.part.0;	.scl	3;	.type	32;	.endef
hrdbf_write_number_double.part.0:
	movzbl	13(%rdx), %r9d
	movl	$4, %eax
	cmpb	$17, %r9b
	ja	.L1020
	pushq	%r12
	pushq	%rsi
	pushq	%rbx
	movq	%rdx, %rbx
	subq	$448, %rsp
	cmpb	12(%rdx), %r9b
	jnb	.L1013
	leaq	48(%rsp), %rsi
	movl	$400, %edx
	movq	%rcx, %r12
	movq	%rsi, %rcx
	call	hrdbf_fmt_harbour.part.0
	movl	%eax, %edx
	movl	$5, %eax
	testl	%edx, %edx
	je	.L1013
	movzbl	11(%rbx), %r10d
	movl	%edx, 40(%rsp)
	movq	%r12, %rcx
	movq	%rsi, 32(%rsp)
	movzwl	14(%rbx), %r9d
	movzbl	12(%rbx), %r8d
	movl	%r10d, %edx
	call	put_number.isra.0
.L1013:
	addq	$448, %rsp
	popq	%rbx
	popq	%rsi
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L1020:
	ret
	.section .rdata,"dr"
.LC1:
	.ascii " (win32 error \0"
	.text
	.p2align 4
	.def	werr;	.scl	3;	.type	32;	.endef
werr:
	pushq	%rsi
	leaq	fsink(%rip), %rsi
	movl	%edx, %r8d
	pushq	%rbx
	movq	%rsi, %rax
	leaq	159(%rsi), %rbx
	subq	$40, %rsp
	jmp	.L1024
	.p2align 4,,10
	.p2align 3
.L1026:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%rbx, %rax
	jnb	.L1025
.L1024:
	movzbl	(%rcx), %edx
	testb	%dl, %dl
	jne	.L1026
.L1025:
	movb	$0, (%rax)
	subq	%rsi, %rax
	movl	%eax, %edx
	movl	%eax, %eax
	addq	%rsi, %rax
	cmpq	%rbx, %rax
	jnb	.L1027
	movl	$32, %ecx
	leaq	.LC1(%rip), %rdx
	.p2align 4,,10
	.p2align 3
.L1029:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rbx, %rax
	jnb	.L1033
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.L1029
.L1033:
	movl	%eax, %edx
	subl	%esi, %edx
.L1027:
	movb	$0, (%rax)
	movl	%r8d, %ecx
	movl	%edx, fsink_len(%rip)
	call	fdec
	movl	fsink_len(%rip), %eax
	addq	%rsi, %rax
	cmpq	%rbx, %rax
	jnb	.L1030
	movb	$41, (%rax)
	addq	$1, %rax
.L1030:
	movb	$0, (%rax)
	subq	%rsi, %rax
	movl	%eax, fsink_len(%rip)
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4
	.def	hrdbf_file_append.part.0;	.scl	3;	.type	32;	.endef
hrdbf_file_append.part.0:
	pushq	%r15
	movl	$4, %r15d
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$56, %rsp
	movzwl	34(%rcx), %esi
	movl	16(%rcx), %r12d
	movzwl	32(%rcx), %eax
	imulq	%rsi, %r12
	addq	$1, %rsi
	addq	%rax, %r12
	leaq	(%r12,%rsi), %rbp
	cmpq	$1073741824, %rbp
	ja	.L1034
	movq	%rcx, %rbx
	movq	%rdx, %rdi
	movl	$4, %r9d
	xorl	%ecx, %ecx
	movl	$12288, %r8d
	movq	%rbp, %rdx
	call	*__imp_VirtualAlloc(%rip)
	movq	%rax, %r13
	testq	%rax, %rax
	je	.L1042
	xorl	%edx, %edx
	xorl	%eax, %eax
	cmpq	$0, 32952(%rbx)
	je	.L1039
	.p2align 4,,10
	.p2align 3
.L1036:
	movq	32944(%rbx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, 0(%r13,%rax)
	leal	1(%rdx), %eax
	movq	%rax, %rdx
	cmpq	32952(%rbx), %rax
	jb	.L1036
.L1039:
	leaq	0(%r13,%r12), %r14
	xorl	%eax, %eax
	cmpw	$0, 34(%rbx)
	movq	%r14, %rdx
	je	.L1038
	.p2align 4,,10
	.p2align 3
.L1037:
	movb	$32, (%r14,%rax)
	movzwl	34(%rbx), %ecx
	addq	$1, %rax
	movq	%rcx, %rdx
	cmpl	%eax, %ecx
	ja	.L1037
	addq	%r14, %rdx
.L1038:
	movb	$26, (%rdx)
	leaq	32(%rsp), %rcx
	call	*__imp_GetSystemTime(%rip)
	movzbl	32(%rsp), %eax
	movl	$7, %r9d
	movq	%rbx, %rcx
	leaq	1(%r13), %r8
	movl	$1, %edx
	subl	$108, %eax
	movb	%al, 1(%r13)
	movzwl	34(%rsp), %eax
	movb	%al, 2(%r13)
	movzwl	38(%rsp), %eax
	movb	%al, 3(%r13)
	movl	16(%rbx), %eax
	movb	$0, 28(%r13)
	addl	$1, %eax
	movl	%eax, 4(%r13)
	call	write_at
	movl	%eax, %r15d
	testl	%eax, %eax
	je	.L1054
.L1040:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r13, %rcx
	call	*__imp_VirtualFree(%rip)
.L1034:
	addq	$56, %rsp
	movl	%r15d, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L1054:
	movl	$1, %r9d
	leaq	28(%r13), %r8
	movl	$28, %edx
	movq	%rbx, %rcx
	call	write_at
	movl	%eax, %r15d
	testl	%eax, %eax
	jne	.L1040
	movq	%rsi, %r9
	movq	%r14, %r8
	movq	%r12, %rdx
	movq	%rbx, %rcx
	call	write_at
	movl	%eax, %r15d
	testl	%eax, %eax
	jne	.L1040
	xorl	%edx, %edx
	movq	32944(%rbx), %rcx
	movl	$32768, %r8d
	call	*__imp_VirtualFree(%rip)
	testl	%eax, %eax
	je	.L1045
	movl	16(%rbx), %eax
	xorl	%edx, %edx
	movq	%r13, (%rbx)
	movq	%r13, 32944(%rbx)
	leal	1(%rax), %esi
	movq	%rbp, 32952(%rbx)
	movq	%rbp, 8(%rbx)
	movl	%esi, 16(%rbx)
	movq	%rsi, 24(%rbx)
	movw	%dx, 38(%rbx)
	movl	%esi, (%rdi)
	jmp	.L1034
	.p2align 4,,10
	.p2align 3
.L1042:
	movl	$8, %r15d
	jmp	.L1034
.L1045:
	movl	$7, %r15d
	jmp	.L1040
	.p2align 4
	.def	ddec;	.scl	3;	.type	32;	.endef
ddec:
	pushq	%rsi
	movq	%rcx, %r8
	movq	%rdx, %r9
	xorl	%r10d, %r10d
	movabsq	$-3689348814741910323, %r11
	pushq	%rbx
	subq	$56, %rsp
	.p2align 4,,10
	.p2align 3
.L1056:
	movq	%r9, %rax
	movq	%r9, %rcx
	mulq	%r11
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %rcx
	movl	%r10d, %eax
	addl	$1, %r10d
	addl	$48, %ecx
	movb	%cl, 16(%rsp,%rax)
	movq	%r9, %rax
	movq	%rdx, %r9
	cmpq	$9, %rax
	jbe	.L1066
	cmpl	$19, %r10d
	jbe	.L1056
.L1066:
	leaq	32778(%r8), %rbx
	leaq	14(%rsp), %rsi
	addq	$32937, %r8
	.p2align 4,,10
	.p2align 3
.L1064:
	movb	%cl, 14(%rsp)
	leal	-1(%r10), %r11d
	movq	%rbx, %rax
	movb	$0, 15(%rsp)
	jmp	.L1058
	.p2align 4,,10
	.p2align 3
.L1060:
	addq	$1, %rax
	cmpq	%r8, %rax
	jnb	.L1059
.L1058:
	cmpb	$0, (%rax)
	jne	.L1060
	movq	%rsi, %rdx
	cmpq	%r8, %rax
	jb	.L1061
	jmp	.L1059
	.p2align 4,,10
	.p2align 3
.L1062:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %r9
	cmpq	%r8, %rax
	jnb	.L1059
	movzbl	1(%rdx), %ecx
	movq	%r9, %rdx
.L1061:
	testb	%cl, %cl
	jne	.L1062
.L1059:
	movb	$0, (%rax)
	testl	%r11d, %r11d
	je	.L1055
	leal	-2(%r10), %eax
	movl	%r11d, %r10d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.L1064
.L1055:
	addq	$56, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4
	.def	dname;	.scl	3;	.type	32;	.endef
dname:
	pushq	%rbx
	movq	%rcx, %r10
	movq	%rdx, %r11
	xorl	%r9d, %r9d
	movl	$63, %ebx
	leaq	32937(%rcx), %r8
	subq	$16, %rsp
	.p2align 4,,10
	.p2align 3
.L1074:
	movl	%r9d, %eax
	movzbl	(%r11,%rax), %eax
	testb	%al, %al
	je	.L1073
	leal	-32(%rax), %edx
	movb	$0, 15(%rsp)
	cmpb	$95, %dl
	cmovnb	%ebx, %eax
	movb	%al, 14(%rsp)
	leaq	32778(%r10), %rax
	jmp	.L1076
	.p2align 4,,10
	.p2align 3
.L1078:
	addq	$1, %rax
	cmpq	%rax, %r8
	jbe	.L1077
.L1076:
	cmpb	$0, (%rax)
	jne	.L1078
	leaq	14(%rsp), %rdx
	cmpq	%rax, %r8
	ja	.L1079
	jmp	.L1077
	.p2align 4,,10
	.p2align 3
.L1080:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rax, %r8
	jbe	.L1077
.L1079:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.L1080
.L1077:
	addl	$1, %r9d
	movb	$0, (%rax)
	cmpl	$11, %r9d
	jne	.L1074
.L1073:
	addq	$16, %rsp
	popq	%rbx
	ret
	.section .rdata,"dr"
.LC2:
	.ascii "hbc: DBF no workarea is open\12\0"
	.align 8
.LC3:
	.ascii "hbc: DBF field decoding failed\12\0"
	.align 8
.LC4:
	.ascii "hbc: DBF field string allocation failed\12\0"
	.text
	.p2align 4
	.def	hrdbfw_app_get_ord;	.scl	3;	.type	32;	.endef
hrdbfw_app_get_ord:
	pushq	%r12
	movq	%rcx, %r12
	pushq	%rbx
	subq	$328, %rsp
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$33848, %rcx, %rax
	leaq	hrdbf_wa_tab(%rip), %rcx
	addq	%rax, %rcx
	cmpb	$0, 40(%rcx)
	je	.L1106
	testq	%rdx, %rdx
	jle	.L1089
	movq	%r8, %rbx
	movzwl	36(%rcx), %r8d
	movq	%r8, %rax
	cmpq	%rdx, %r8
	jge	.L1090
.L1089:
	movq	$1, (%r12)
	movq	$0, 8(%r12)
.L1087:
	addq	$328, %rsp
	movq	%r12, %rax
	popq	%rbx
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L1090:
	movl	$85, %r8d
	movb	$0, 60(%rsp)
	movw	%r8w, 32(%rsp)
	movb	$0, 34(%rsp)
	movq	$0, 40(%rsp)
	movq	$0, 48(%rsp)
	movl	$0, 56(%rsp)
	cmpl	%eax, %edx
	ja	.L1102
	leaq	32(%rsp), %r8
	call	hrdbf_get.part.0
	testl	%eax, %eax
	jne	.L1107
	movzbl	32(%rsp), %eax
	cmpb	$67, %al
	jne	.L1094
	movq	40(%rsp), %rcx
	movzbl	33(%rsp), %r8d
	testq	%rcx, %rcx
	je	.L1108
.L1095:
	movq	%r8, %rdx
	call	*%rbx
	testq	%rax, %rax
	je	.L1109
	movq	%rax, 8(%r12)
	movq	%r12, %rax
	movq	$4, (%r12)
	addq	$328, %rsp
	popq	%rbx
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L1094:
	cmpb	$78, %al
	je	.L1110
	cmpb	$68, %al
	jne	.L1111
	movl	56(%rsp), %eax
	movq	$11, (%r12)
	movq	%rax, 8(%r12)
	jmp	.L1087
	.p2align 4,,10
	.p2align 3
.L1102:
	xorl	%eax, %eax
.L1092:
	movq	%rax, 8(%r12)
	movq	%r12, %rax
	movq	$3, (%r12)
	addq	$328, %rsp
	popq	%rbx
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L1111:
	movzbl	60(%rsp), %eax
	jmp	.L1092
	.p2align 4,,10
	.p2align 3
.L1110:
	movzbl	34(%rsp), %eax
	movzbl	33(%rsp), %edx
	salq	$8, %rax
	salq	$16, %rdx
	orq	%rdx, %rax
	orq	$12, %rax
	movq	%rax, (%r12)
	movq	48(%rsp), %rax
	movq	%rax, 8(%r12)
	jmp	.L1087
	.p2align 4,,10
	.p2align 3
.L1108:
	leaq	64(%rsp), %rcx
	movq	%rcx, %rax
	leaq	(%rcx,%r8), %rdx
	testq	%r8, %r8
	je	.L1098
	.p2align 4,,10
	.p2align 3
.L1097:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L1097
.L1098:
	movq	%rcx, 40(%rsp)
	jmp	.L1095
.L1106:
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
.L1107:
	leaq	.LC3(%rip), %rcx
	call	hrdbf_app_fail
.L1109:
	leaq	.LC4(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.LC5:
	.ascii "0123456789ABCDEF\0"
	.text
	.p2align 4
	.def	dhex;	.scl	3;	.type	32;	.endef
dhex:
	pushq	%rbx
	movl	%edx, %eax
	leaq	.LC5(%rip), %rbx
	movl	%edx, %r11d
	shrl	$4, %eax
	subq	$16, %rsp
	movzbl	(%rbx,%rax), %r8d
	leaq	32778(%rcx), %rax
	addq	$32937, %rcx
	movb	$0, 15(%rsp)
	movq	%rax, %rdx
	movb	%r8b, 14(%rsp)
	jmp	.L1113
	.p2align 4,,10
	.p2align 3
.L1115:
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jnb	.L1114
.L1113:
	cmpb	$0, (%rdx)
	jne	.L1115
	leaq	14(%rsp), %r9
	cmpq	%rcx, %rdx
	jb	.L1116
	jmp	.L1114
	.p2align 4,,10
	.p2align 3
.L1118:
	movb	%r8b, (%rdx)
	addq	$1, %rdx
	leaq	1(%r9), %r10
	cmpq	%rcx, %rdx
	jnb	.L1114
	movzbl	1(%r9), %r8d
	movq	%r10, %r9
.L1116:
	testb	%r8b, %r8b
	jne	.L1118
.L1114:
	andl	$15, %r11d
	movb	$0, (%rdx)
	movzbl	(%rbx,%r11), %edx
	movb	%dl, 14(%rsp)
	jmp	.L1120
	.p2align 4,,10
	.p2align 3
.L1122:
	addq	$1, %rax
	cmpq	%rcx, %rax
	jnb	.L1121
.L1120:
	cmpb	$0, (%rax)
	jne	.L1122
	leaq	14(%rsp), %rdx
	cmpq	%rcx, %rax
	jb	.L1123
	jmp	.L1121
	.p2align 4,,10
	.p2align 3
.L1124:
	movb	%r8b, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rcx, %rax
	jnb	.L1121
.L1123:
	movzbl	(%rdx), %r8d
	testb	%r8b, %r8b
	jne	.L1124
.L1121:
	movb	$0, (%rax)
	addq	$16, %rsp
	popq	%rbx
	ret
	.section .rdata,"dr"
.LC6:
	.ascii "CON\0"
.LC7:
	.ascii "PRN\0"
.LC8:
	.ascii "AUX\0"
.LC9:
	.ascii "NUL\0"
.LC10:
	.ascii "CONIN$\0"
.LC11:
	.ascii "CONOUT$\0"
.LC12:
	.ascii "CLOCK$\0"
.LC13:
	.ascii "COM\0"
.LC14:
	.ascii "LPT\0"
	.text
	.p2align 4
	.def	hrdbfw_path.part.0;	.scl	3;	.type	32;	.endef
hrdbfw_path.part.0:
	pushq	%r15
	movq	%rdx, %r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	movzbl	(%rcx), %eax
	testb	%al, %al
	je	.L1202
	js	.L1136
	movabsq	$-4611681598906040321, %r8
	xorl	%ebx, %ebx
	jmp	.L1135
	.p2align 4,,10
	.p2align 3
.L1204:
	movl	%eax, %edx
	andl	$-65, %edx
	cmpb	$60, %dl
	je	.L1136
.L1140:
	movw	%ax, (%r15,%rbx,2)
	addq	$1, %rbx
	movzbl	(%rcx,%rbx), %eax
	testb	%al, %al
	je	.L1203
	testb	%al, %al
	js	.L1136
	cmpq	$258, %rbx
	ja	.L1136
.L1135:
	cmpb	$63, %al
	ja	.L1204
	btq	%rax, %r8
	jc	.L1136
	cmpb	$60, %al
	je	.L1136
	cmpb	$58, %al
	jne	.L1139
	cmpq	$1, %rbx
	jne	.L1136
	movzbl	(%rcx), %eax
	andl	$-33, %eax
	subl	$65, %eax
	cmpb	$25, %al
	ja	.L1136
	movl	$58, %eax
	jmp	.L1140
	.p2align 4,,10
	.p2align 3
.L1139:
	cmpb	$47, %al
	jne	.L1140
	movl	$92, %eax
	jmp	.L1140
	.p2align 4,,10
	.p2align 3
.L1210:
	leaq	(%r15,%rax,2), %r12
	movzwl	(%r12), %r13d
	cmpw	$46, %r13w
	je	.L1146
	.p2align 4,,10
	.p2align 3
.L1136:
	xorl	%eax, %eax
.L1132:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L1203:
	xorl	%eax, %eax
	xorl	%r14d, %r14d
	leaq	.LC6(%rip), %rdi
	movw	%ax, (%r15,%rbx,2)
	leaq	.LC7(%rip), %rbp
	xorl	%eax, %eax
	jmp	.L1161
	.p2align 4,,10
	.p2align 3
.L1206:
	addq	$1, %r14
.L1143:
	cmpq	%r14, %rbx
	jb	.L1205
.L1161:
	cmpq	%r14, %rbx
	je	.L1142
	cmpw	$92, (%r15,%r14,2)
	jne	.L1206
.L1142:
	movq	%r14, %rsi
	subq	%rax, %rsi
	je	.L1144
	movzwl	-2(%r15,%r14,2), %edx
	cmpw	$32, %dx
	je	.L1145
	cmpw	$46, %dx
	je	.L1145
	leaq	(%r15,%rax,2), %r12
	movzwl	(%r12), %r13d
.L1146:
	movl	%r13d, %edx
	xorl	%eax, %eax
	jmp	.L1148
	.p2align 4,,10
	.p2align 3
.L1149:
	movzwl	(%r12,%rax,2), %edx
.L1148:
	cmpw	$46, %dx
	je	.L1207
	addq	$1, %rax
	cmpq	%rax, %rsi
	jne	.L1149
	cmpw	$32, -2(%r12,%rsi,2)
	jne	.L1151
	.p2align 4,,10
	.p2align 3
.L1155:
	subq	$1, %rsi
	je	.L1151
.L1154:
	cmpw	$32, -2(%r12,%rsi,2)
	je	.L1155
.L1151:
	movq	%rdi, %r8
	movq	%rsi, %rdx
	movq	%r12, %rcx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L1136
	movq	%rbp, %r8
	movq	%rsi, %rdx
	movq	%r12, %rcx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L1136
	leaq	.LC8(%rip), %r8
	movq	%rsi, %rdx
	movq	%r12, %rcx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L1136
	leaq	.LC9(%rip), %r8
	movq	%rsi, %rdx
	movq	%r12, %rcx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L1136
	leaq	.LC10(%rip), %r8
	movq	%rsi, %rdx
	movq	%r12, %rcx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L1136
	leaq	.LC11(%rip), %r8
	movq	%rsi, %rdx
	movq	%r12, %rcx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L1136
	leaq	.LC12(%rip), %r8
	movq	%rsi, %rdx
	movq	%r12, %rcx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L1136
	cmpq	$4, %rsi
	jne	.L1144
	movzwl	6(%r12), %eax
	subl	$48, %eax
	cmpw	$9, %ax
	ja	.L1144
	movzwl	%r13w, %eax
	xorl	%ecx, %ecx
	movl	$67, %edx
	jmp	.L1158
.L1208:
	leaq	.LC13(%rip), %rax
	movzbl	(%rax,%rcx), %edx
	testb	%dl, %dl
	je	.L1166
	movzwl	(%r12,%rcx,2), %eax
.L1158:
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpl	$26, %r9d
	cmovb	%r8d, %eax
	cmpl	%eax, %edx
	jne	.L1166
	addq	$1, %rcx
	cmpq	$3, %rcx
	jne	.L1208
	jmp	.L1136
.L1166:
	xorl	%edx, %edx
	movl	$76, %eax
	jmp	.L1160
.L1209:
	movzwl	(%r12,%rdx,2), %r13d
.L1160:
	movzwl	%r13w, %ecx
	leal	-97(%rcx), %r9d
	leal	-32(%rcx), %r8d
	cmpl	$26, %r9d
	cmovb	%r8d, %ecx
	cmpl	%ecx, %eax
	jne	.L1144
	addq	$1, %rdx
	cmpq	$3, %rdx
	je	.L1136
	leaq	.LC14(%rip), %rax
	movzbl	(%rax,%rdx), %eax
	testb	%al, %al
	jne	.L1209
	.p2align 4,,10
	.p2align 3
.L1144:
	leaq	1(%r14), %rax
	movq	%rax, %r14
	jmp	.L1143
	.p2align 4,,10
	.p2align 3
.L1145:
	cmpq	$1, %rsi
	je	.L1210
	cmpq	$2, %rsi
	jne	.L1136
	addq	%rax, %rax
	leaq	(%r15,%rax), %r12
	cmpw	$46, (%r12)
	jne	.L1136
	movzwl	2(%r15,%rax), %r13d
	cmpw	$46, %r13w
	je	.L1146
	jmp	.L1136
	.p2align 4,,10
	.p2align 3
.L1207:
	movq	%rax, %rsi
	testq	%rax, %rax
	jne	.L1154
	jmp	.L1151
.L1205:
	cmpw	$92, (%r15)
	je	.L1136
	movl	$1, %eax
	cmpq	$1, %rbx
	je	.L1132
	cmpw	$58, 2(%r15)
	jne	.L1132
	cmpq	$2, %rbx
	je	.L1136
	cmpw	$92, 4(%r15)
	jne	.L1136
	jmp	.L1132
.L1202:
	xorl	%edx, %edx
	xorl	%eax, %eax
	movw	%dx, (%r15)
	jmp	.L1132
	.p2align 4
	.def	hrntx_file_flush.part.0;	.scl	3;	.type	32;	.endef
hrntx_file_flush.part.0:
	movzbl	(%rdx), %eax
	testb	%al, %al
	je	.L1256
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	movq	%rcx, %rsi
	movq	%rdx, %rcx
	pushq	%rbx
	subq	$616, %rsp
	cmpb	$92, %al
	je	.L1257
	cmpb	$47, %al
	jne	.L1216
	cmpb	$47, 1(%rdx)
	je	.L1254
.L1216:
	leaq	80(%rsp), %r12
	movq	%r12, %rdx
	call	hrdbfw_path.part.0
	testl	%eax, %eax
	je	.L1254
	movq	64(%rsi), %rcx
	testq	%rcx, %rcx
	je	.L1219
	movq	$0, 64(%rsi)
	call	*__imp_CloseHandle(%rip)
.L1219:
	movq	%r12, %rcx
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	movl	$1073741824, %edx
	movq	$0, 48(%rsp)
	movl	$128, 40(%rsp)
	movl	$3, 32(%rsp)
	call	*__imp_CreateFileW(%rip)
	movq	%rax, %r12
	cmpq	$-1, %rax
	je	.L1254
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	xorl	%edx, %edx
	movq	%rax, %rcx
	call	*__imp_SetFilePointerEx(%rip)
	testl	%eax, %eax
	je	.L1223
	movq	__imp_SetEndOfFile(%rip), %rbp
	movq	%r12, %rcx
	call	*%rbp
	testl	%eax, %eax
	je	.L1223
	movq	48(%rsi), %r8
	movq	__imp_WriteFile(%rip), %rdi
	xorl	%ebx, %ebx
	leaq	76(%rsp), %r13
	testq	%r8, %r8
	jne	.L1221
	jmp	.L1222
	.p2align 4,,10
	.p2align 3
.L1258:
	movl	76(%rsp), %eax
	testl	%eax, %eax
	je	.L1223
	movq	48(%rsi), %r8
	addq	%rax, %rbx
	cmpq	%rbx, %r8
	jbe	.L1222
.L1221:
	movq	32(%rsi), %rdx
	subl	%ebx, %r8d
	movq	%r13, %r9
	movq	%r12, %rcx
	movl	$0, 76(%rsp)
	movq	$0, 32(%rsp)
	addq	%rbx, %rdx
	call	*%rdi
	testl	%eax, %eax
	jne	.L1258
.L1223:
	movq	%r12, %rcx
.L1255:
	call	*__imp_CloseHandle(%rip)
.L1254:
	movl	$7, %eax
.L1211:
	addq	$616, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L1257:
	cmpb	$92, 1(%rdx)
	jne	.L1216
	jmp	.L1254
	.p2align 4,,10
	.p2align 3
.L1256:
	movl	$7, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1222:
	movq	%r12, %rcx
	call	*%rbp
	movq	%r12, %rcx
	testl	%eax, %eax
	je	.L1255
	call	*__imp_CloseHandle(%rip)
	testl	%eax, %eax
	je	.L1254
	movl	$0, 72(%rsi)
	xorl	%eax, %eax
	jmp	.L1211
	.section .rdata,"dr"
	.align 8
.LC15:
	.ascii "path is not a supported plain file path (reserved device name or characters)\0"
	.align 8
.LC16:
	.ascii "OS open failed (2=missing, 5=access denied, 32=another program has it open)\0"
.LC17:
	.ascii "GetFileSizeEx failed\0"
	.align 8
.LC18:
	.ascii "file has fewer than the 33 header bytes\0"
.LC19:
	.ascii "file size \0"
.LC20:
	.ascii " exceeds the 1 GiB limit\0"
	.align 8
.LC21:
	.ascii "file size is not a whole number of pages\0"
	.align 8
.LC22:
	.ascii "out of memory snapshotting the file\0"
.LC23:
	.ascii "OS read failed\0"
	.align 8
.LC24:
	.ascii "file changed size while being read\0"
	.text
	.p2align 4
	.def	hrdbfw_snapshot;	.scl	3;	.type	32;	.endef
hrdbfw_snapshot:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$632, %rsp
	movzbl	(%rcx), %eax
	movl	752(%rsp), %ebp
	testb	%al, %al
	je	.L1263
	movq	%rdx, %rsi
	movq	%r8, %rbx
	movq	%r9, %rdi
	cmpb	$92, %al
	je	.L1307
	cmpb	$47, %al
	jne	.L1264
	cmpb	$47, 1(%rcx)
	je	.L1263
.L1264:
	leaq	96(%rsp), %r12
	movq	%r12, %rdx
	call	hrdbfw_path.part.0
	testl	%eax, %eax
	je	.L1263
	cmpl	$2, %ebp
	je	.L1284
	xorl	%r8d, %r8d
	movl	$-1073741824, %edx
	cmpl	$1, %ebp
	movl	$-2147483648, %eax
	cmovne	%eax, %edx
.L1267:
	movq	%r12, %rcx
	movl	$128, 40(%rsp)
	xorl	%r9d, %r9d
	movq	$0, 48(%rsp)
	movl	$3, 32(%rsp)
	call	*__imp_CreateFileW(%rip)
	movq	%rax, %r12
	cmpq	$-1, %rax
	je	.L1308
	movq	%rax, (%rdi)
	movq	__imp_GetFileSizeEx(%rip), %r14
	leaq	80(%rsp), %rdx
	movq	%rax, %rcx
	call	*%r14
	testl	%eax, %eax
	je	.L1309
	movq	80(%rsp), %r10
	cmpq	736(%rsp), %r10
	jl	.L1310
	cmpq	$1073741824, %r10
	jg	.L1311
	movl	744(%rsp), %eax
	testl	%eax, %eax
	je	.L1272
	movq	%r10, %rax
	movl	744(%rsp), %ecx
	cqto
	idivq	%rcx
	testq	%rdx, %rdx
	jne	.L1312
.L1272:
	movq	%r10, %rdx
	movq	%r10, (%rbx)
	movl	$4, %r9d
	xorl	%ecx, %ecx
	movl	$12288, %r8d
	call	*__imp_VirtualAlloc(%rip)
	movq	%rax, (%rsi)
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.L1273
	movq	(%rbx), %r8
	movq	__imp_ReadFile(%rip), %rdi
	xorl	%r15d, %r15d
	leaq	76(%rsp), %rbp
	movq	__imp_GetLastError(%rip), %r13
	testq	%r8, %r8
	jne	.L1274
	jmp	.L1275
	.p2align 4,,10
	.p2align 3
.L1279:
	movl	76(%rsp), %eax
	testl	%eax, %eax
	je	.L1306
	movq	(%rbx), %r8
	movl	%eax, %edx
	movq	%r8, %rax
	subq	%r15, %rax
	cmpq	%rax, %rdx
	ja	.L1313
	addq	%rdx, %r15
	cmpq	%r15, %r8
	jbe	.L1275
	movq	(%rsi), %rdx
.L1274:
	addq	%r15, %rdx
	subl	%r15d, %r8d
	movq	%rbp, %r9
	movq	%r12, %rcx
	movl	$0, 76(%rsp)
	movq	$0, 32(%rsp)
	call	*%rdi
	testl	%eax, %eax
	jne	.L1279
	call	*%r13
	testl	%eax, %eax
	je	.L1279
	.p2align 4,,10
	.p2align 3
.L1306:
	movl	%eax, %edx
	leaq	.LC23(%rip), %rcx
	movl	$7, %r13d
	call	werr
	jmp	.L1259
	.p2align 4,,10
	.p2align 3
.L1307:
	cmpb	$92, 1(%rcx)
	jne	.L1264
	.p2align 4,,10
	.p2align 3
.L1263:
	leaq	.LC15(%rip), %rcx
	movl	$7, %r13d
	call	fset
.L1259:
	addq	$632, %rsp
	movl	%r13d, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L1284:
	movl	$3, %r8d
	movl	$-2147483648, %edx
	jmp	.L1267
	.p2align 4,,10
	.p2align 3
.L1310:
	leaq	.LC18(%rip), %rcx
	movl	$1, %r13d
	call	fset
	jmp	.L1259
	.p2align 4,,10
	.p2align 3
.L1275:
	movl	$0, 76(%rsp)
	leaq	75(%rsp), %rdx
	movq	%rbp, %r9
	movq	%r12, %rcx
	movq	$0, 32(%rsp)
	movl	$1, %r8d
	call	*%rdi
	testl	%eax, %eax
	je	.L1314
	movl	76(%rsp), %r13d
	testl	%r13d, %r13d
	jne	.L1283
	leaq	88(%rsp), %rdx
	movq	%r12, %rcx
	call	*%r14
	testl	%eax, %eax
	je	.L1283
	movq	80(%rsp), %rax
	cmpq	%rax, 88(%rsp)
	je	.L1259
.L1283:
	leaq	.LC24(%rip), %rcx
	movl	$7, %r13d
	call	fset
	jmp	.L1259
	.p2align 4,,10
	.p2align 3
.L1311:
	leaq	.LC19(%rip), %rcx
	movl	$1, %r13d
	call	fset
	movq	80(%rsp), %rcx
	call	fdec
	leaq	.LC20(%rip), %rcx
	call	fcat
	jmp	.L1259
	.p2align 4,,10
	.p2align 3
.L1313:
	xorl	%eax, %eax
	jmp	.L1306
	.p2align 4,,10
	.p2align 3
.L1309:
	call	*__imp_GetLastError(%rip)
	leaq	.LC17(%rip), %rcx
	movl	$7, %r13d
	movl	%eax, %edx
	call	werr
	jmp	.L1259
	.p2align 4,,10
	.p2align 3
.L1308:
	call	*__imp_GetLastError(%rip)
	leaq	.LC16(%rip), %rcx
	movl	$7, %r13d
	movl	%eax, %edx
	call	werr
	jmp	.L1259
	.p2align 4,,10
	.p2align 3
.L1312:
	leaq	.LC21(%rip), %rcx
	movl	$1, %r13d
	call	fset
	jmp	.L1259
.L1273:
	leaq	.LC22(%rip), %rcx
	movl	$8, %r13d
	call	fset
	jmp	.L1259
.L1314:
	call	*__imp_GetLastError(%rip)
	jmp	.L1306
	.p2align 4
	.def	hrntx_file_open.part.0;	.scl	3;	.type	32;	.endef
hrntx_file_open.part.0:
	pushq	%r13
	pushq	%r12
	movq	%rcx, %r12
	movq	%rdx, %rcx
	pushq	%rbp
	leaq	32(%r12), %rdx
	pushq	%rdi
	pushq	%rsi
	movq	%r8, %rsi
	leaq	48(%r12), %r8
	pushq	%rbx
	movl	%r9d, %ebx
	subq	$72, %rsp
	movl	%r9d, 76(%r12)
	leaq	64(%r12), %r9
	testl	%ebx, %ebx
	je	.L1337
	movl	$0, 48(%rsp)
	movl	$512, 40(%rsp)
	movq	$2048, 32(%rsp)
	call	hrdbfw_snapshot
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.L1318
	movl	16(%rsi), %ecx
	movq	48(%r12), %rax
	movl	$512, %r8d
	leaq	0(,%rcx,8), %rdi
.L1321:
	movl	$4, %r13d
	cmpq	$67108864, %rdi
	ja	.L1318
	xorl	%edx, %edx
	leaq	7(%rcx), %rbp
	movl	$4, %r9d
	xorl	%ecx, %ecx
	divq	%r8
	shrq	$3, %rbp
	movl	$12288, %r8d
	leaq	0(%rbp,%rdi), %rdx
	leaq	7(%rax), %r13
	shrq	$3, %r13
	addq	%r13, %rdx
	movq	%rdx, 56(%r12)
	call	*__imp_VirtualAlloc(%rip)
	movq	%rax, 40(%r12)
	testq	%rax, %rax
	je	.L1325
	testl	%ebx, %ebx
	leaq	hrntx_open(%rip), %rdx
	movq	%rsi, %r9
	movq	%r12, %rcx
	leaq	hrcdx_open(%rip), %r10
	movq	%rax, 32(%rsp)
	movq	48(%r12), %r8
	cmove	%rdx, %r10
	addq	%rax, %rdi
	addq	%r13, %rbp
	movq	32(%r12), %rdx
	movq	%rdi, 48(%rsp)
	movl	16(%rsi), %edi
	movq	%rbp, 56(%rsp)
	movq	%rdi, 40(%rsp)
	call	*%r10
	movl	%eax, %r13d
	testl	%eax, %eax
	je	.L1315
	cmpl	$5, %eax
	sete	%r13b
	movzbl	%r13b, %r13d
	leal	1(%r13,%r13), %r13d
	.p2align 4,,10
	.p2align 3
.L1318:
	movq	%r12, %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	cmovne	%eax, %r13d
.L1315:
	addq	$72, %rsp
	movl	%r13d, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L1337:
	movl	$0, 48(%rsp)
	movl	$1024, 40(%rsp)
	movq	$2048, 32(%rsp)
	call	hrdbfw_snapshot
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.L1318
	movl	16(%rsi), %ecx
	movq	48(%r12), %rax
	movl	$1024, %r8d
	leaq	0(,%rcx,8), %rdi
	jmp	.L1321
	.p2align 4,,10
	.p2align 3
.L1325:
	movl	$8, %r13d
	jmp	.L1318
	.p2align 4
	.globl	hrdbf_close
	.def	hrdbf_close;	.scl	2;	.type	32;	.endef
hrdbf_close:
	movq	$0, (%rcx)
	movq	$0, 8(%rcx)
	movl	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	movl	$16842752, 36(%rcx)
	movb	$0, 40(%rcx)
	ret
	.p2align 4
	.globl	hrdbf_top
	.def	hrdbf_top;	.scl	2;	.type	32;	.endef
hrdbf_top:
	cmpb	$0, 40(%rcx)
	movl	$6, %eax
	je	.L1339
	movl	16(%rcx), %eax
	movq	$1, 24(%rcx)
	testl	%eax, %eax
	sete	%al
	movb	%al, 39(%rcx)
	movb	%al, 38(%rcx)
	xorl	%eax, %eax
.L1339:
	ret
	.p2align 4
	.globl	hrdbf_skip
	.def	hrdbf_skip;	.scl	2;	.type	32;	.endef
hrdbf_skip:
	cmpb	$0, 40(%rcx)
	movl	$6, %eax
	je	.L1342
	xorl	%eax, %eax
	testq	%rdx, %rdx
	je	.L1342
	movb	$0, 38(%rcx)
	movq	24(%rcx), %rax
	jle	.L1344
	movl	16(%rcx), %r8d
	movq	%r8, %r10
	movq	%r8, %r9
	addq	$1, %r8
	subq	%rax, %r10
	addq	%rdx, %rax
	addq	$1, %r10
	cmpq	%rdx, %r10
	cmovb	%r8, %rax
	movq	%rax, 24(%rcx)
.L1346:
	movl	$1, %eax
	testl	%r9d, %r9d
	jne	.L1356
	movb	%al, 39(%rcx)
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1342:
	ret
	.p2align 4,,10
	.p2align 3
.L1344:
	movq	%rdx, %r8
	negq	%r8
	cmpq	%r8, %rax
	ja	.L1347
	xorl	%eax, %eax
	movq	$1, 24(%rcx)
	movb	%al, 39(%rcx)
	xorl	%eax, %eax
	movb	$1, 38(%rcx)
	ret
	.p2align 4,,10
	.p2align 3
.L1356:
	cmpq	%r9, 24(%rcx)
	seta	%al
	movb	%al, 39(%rcx)
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1347:
	addq	%rax, %rdx
	movl	16(%rcx), %r9d
	movq	%rdx, 24(%rcx)
	jmp	.L1346
	.p2align 4
	.globl	hrdbf_get
	.def	hrdbf_get;	.scl	2;	.type	32;	.endef
hrdbf_get:
	movl	$85, %eax
	movb	$0, 28(%r8)
	movw	%ax, (%r8)
	movb	$0, 2(%r8)
	movq	$0, 8(%r8)
	movq	$0, 16(%r8)
	movl	$0, 24(%r8)
	cmpb	$0, 40(%rcx)
	je	.L1359
	testl	%edx, %edx
	je	.L1361
	movzwl	36(%rcx), %eax
	cmpl	%edx, %eax
	jb	.L1361
	jmp	hrdbf_get.part.0
	.p2align 4,,10
	.p2align 3
.L1361:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1359:
	movl	$6, %eax
	ret
	.p2align 4
	.globl	hrdbf_deleted
	.def	hrdbf_deleted;	.scl	2;	.type	32;	.endef
hrdbf_deleted:
	cmpb	$0, 40(%rcx)
	movl	$6, %eax
	je	.L1362
	movq	24(%rcx), %rax
	movl	16(%rcx), %r9d
	xorl	%r8d, %r8d
	cmpq	%r9, %rax
	ja	.L1364
	movzwl	34(%rcx), %r8d
	subq	$1, %rax
	imulq	%r8, %rax
	movzwl	32(%rcx), %r8d
	addq	(%rcx), %rax
	cmpb	$42, (%rax,%r8)
	sete	%r8b
.L1364:
	movb	%r8b, (%rdx)
	xorl	%eax, %eax
.L1362:
	ret
	.section .rdata,"dr"
	.align 8
.LC25:
	.ascii "' content is not valid for its type\0"
	.align 8
.LC26:
	.ascii "' numeric content overflows int64\0"
.LC27:
	.ascii "version byte 0x\0"
	.align 8
.LC28:
	.ascii " is not 0x03 (dBASE III table without memo; 0x83/0xF5 carry a memo file)\0"
.LC29:
	.ascii "implausible header length \0"
.LC30:
	.ascii " or record length \0"
.LC31:
	.ascii " for file size \0"
.LC32:
	.ascii "field descriptor \0"
	.align 8
.LC33:
	.ascii " truncated before end of header\0"
	.align 8
.LC34:
	.ascii "more than 2046 field descriptors\0"
.LC35:
	.ascii " has an empty name\0"
.LC36:
	.ascii "field '\0"
.LC37:
	.ascii "' has zero width\0"
.LC38:
	.ascii "C field '\0"
.LC39:
	.ascii "' declares decimals\0"
.LC40:
	.ascii "N field '\0"
.LC41:
	.ascii "' width \0"
.LC42:
	.ascii " / decimals \0"
.LC43:
	.ascii " outside supported range\0"
.LC44:
	.ascii "L field '\0"
	.align 8
.LC45:
	.ascii "' width must be 1 with no decimals\0"
.LC46:
	.ascii "D field '\0"
	.align 8
.LC47:
	.ascii "' width must be 8 with no decimals\0"
.LC48:
	.ascii "' has unsupported type '\0"
.LC49:
	.ascii "' (only C/N/D/L, no memo)\0"
	.align 8
.LC50:
	.ascii "field widths exceed the 65535 record limit\0"
	.align 8
.LC51:
	.ascii "field descriptors not terminated by 0x0D\0"
.LC52:
	.ascii "table declares no fields\0"
	.align 8
.LC53:
	.ascii "field widths plus delete flag sum to \0"
.LC54:
	.ascii " but header record length is \0"
	.align 8
.LC55:
	.ascii "nonzero byte between field descriptors and header end\0"
.LC56:
	.ascii "header record count \0"
.LC57:
	.ascii " exceeds the \0"
.LC58:
	.ascii " records physically present\0"
	.align 8
.LC59:
	.ascii "unexpected trailing bytes after the last record (no 0x1A terminator)\0"
.LC60:
	.ascii "record \0"
.LC61:
	.ascii " has delete flag 0x\0"
.LC62:
	.ascii " (expected space or '*')\0"
.LC63:
	.ascii " field '\0"
	.align 8
.LC64:
	.ascii " (logical byte must be T/F/Y/N/?/space)\0"
.LC65:
	.ascii " inside a deleted record\0"
.LC66:
	.ascii "duplicate field name '\0"
.LC67:
	.ascii "'\0"
	.text
	.p2align 4
	.globl	hrdbf_open
	.def	hrdbf_open;	.scl	2;	.type	32;	.endef
hrdbf_open:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%rcx, %r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$104, %rsp
	movb	$0, 32778(%rcx)
	movb	$0, 32778+hrdbf_open_tmp(%rip)
	movq	$0, (%rcx)
	movq	$0, 8(%rcx)
	movl	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	movl	$16842752, 36(%rcx)
	movb	$0, 40(%rcx)
	movq	$0, hrdbf_open_tmp(%rip)
	movq	$0, 8+hrdbf_open_tmp(%rip)
	movl	$0, 16+hrdbf_open_tmp(%rip)
	movq	$0, 24+hrdbf_open_tmp(%rip)
	movl	$16842752, 36+hrdbf_open_tmp(%rip)
	movb	$0, 40+hrdbf_open_tmp(%rip)
	cmpq	$32, %r8
	jbe	.L1445
	cmpb	$3, (%rdx)
	movq	%rdx, %rbx
	jne	.L1446
	movzwl	8(%rdx), %eax
	movq	%r8, %r13
	movw	%ax, 32+hrdbf_open_tmp(%rip)
	movzwl	10(%rdx), %edi
	movw	%di, 34+hrdbf_open_tmp(%rip)
	movl	4(%rdx), %ebp
	movl	%edi, 56(%rsp)
	movl	%ebp, 16+hrdbf_open_tmp(%rip)
	cmpw	$32, %ax
	jbe	.L1371
	movq	%rax, 40(%rsp)
	testl	%edi, %edi
	je	.L1371
	cmpq	%r8, %rax
	ja	.L1371
	movq	40(%rsp), %rax
	movl	%ebp, 60(%rsp)
	movl	$1, %ecx
	leaq	32(%rbx), %rsi
	movq	%r8, 192(%rsp)
	leaq	hrdbf_open_tmp(%rip), %rdi
	subq	$32, %rax
	movq	%rbx, 184(%rsp)
	movl	%ecx, %ebx
	andq	$-32, %rax
	addq	$32, %rax
	movq	%rax, 48(%rsp)
	movl	$32, %eax
	movq	%rax, %r13
.L1395:
	cmpb	$13, (%rsi)
	je	.L1447
	cmpq	48(%rsp), %r13
	je	.L1448
	movzwl	36+hrdbf_open_tmp(%rip), %eax
	cmpw	$2046, %ax
	je	.L1449
	leal	1(%rax), %ecx
	movq	%rax, %r10
	movq	%rax, 32(%rsp)
	movzwl	%ax, %r15d
	movw	%cx, 36+hrdbf_open_tmp(%rip)
	salq	$4, %r10
	xorl	%eax, %eax
	leaq	(%rdi,%r10), %r8
	.p2align 4,,10
	.p2align 3
.L1379:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, 42(%r8,%rax)
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L1379
	movq	%r15, %rax
	salq	$4, %rax
	movzbl	42(%rax,%rdi), %ebp
	testb	%bpl, %bpl
	je	.L1380
	movzwl	%cx, %eax
	cmpw	$1, %cx
	jbe	.L1381
	movq	32(%rsp), %r9
	leal	-1(%rax), %r11d
	leaq	43(%rdi,%r10), %r14
	xorl	%r8d, %r8d
	leaq	53+hrdbf_open_tmp(%rip), %rax
	salq	$4, %r11
	negq	%r9
	addq	%rax, %r10
	salq	$4, %r9
	.p2align 4,,10
	.p2align 3
.L1382:
	movq	%r14, %rax
	movl	%ebp, %edx
	jmp	.L1385
	.p2align 4,,10
	.p2align 3
.L1451:
	movzbl	(%rax), %edx
	addq	$1, %rax
.L1385:
	leaq	(%rax,%r9), %rcx
	cmpb	%dl, -1(%rcx,%r8)
	jne	.L1450
	cmpq	%rax, %r10
	jne	.L1451
	leaq	.LC66(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movq	32(%rsp), %rax
	movq	%r12, %rcx
	salq	$4, %rax
	leaq	42(%rdi,%rax), %rdx
	call	dname
	leaq	.LC67(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movl	$1, %eax
	jmp	.L1367
	.p2align 4,,10
	.p2align 3
.L1371:
	leaq	.LC29(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movzwl	32+hrdbf_open_tmp(%rip), %edx
	movq	%r12, %rcx
	call	ddec
	leaq	.LC30(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movzwl	34+hrdbf_open_tmp(%rip), %edx
	movq	%r12, %rcx
	call	ddec
	leaq	.LC31(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movq	%r13, %rdx
	movq	%r12, %rcx
	call	ddec
	movl	$1, %eax
.L1367:
	addq	$104, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L1450:
	addq	$16, %r8
	cmpq	%r8, %r11
	jne	.L1382
.L1381:
	leaq	2(%r15), %rax
	movzbl	11(%rsi), %ecx
	salq	$4, %rax
	addq	%rdi, %rax
	movb	%cl, 21(%rax)
	movzbl	16(%rsi), %edx
	leaq	21(%rax), %r14
	movb	%dl, 22(%rax)
	movzbl	17(%rsi), %r8d
	movw	%bx, 24(%rax)
	movb	%r8b, 23(%rax)
	testb	%dl, %dl
	je	.L1452
	cmpb	$67, %cl
	je	.L1453
	cmpb	$78, %cl
	je	.L1454
	cmpb	$76, %cl
	je	.L1455
	cmpb	$68, %cl
	jne	.L1392
	cmpw	$8, 22(%rax)
	je	.L1388
	leaq	.LC46(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movq	32(%rsp), %rax
	movq	%r12, %rcx
	salq	$4, %rax
	leaq	42(%rdi,%rax), %rdx
	call	dname
	leaq	.LC47(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movl	$1, %eax
	jmp	.L1367
	.p2align 4,,10
	.p2align 3
.L1445:
	leaq	.LC18(%rip), %rdx
	call	dset
	movl	$1, %eax
	jmp	.L1367
.L1446:
	leaq	.LC27(%rip), %rdx
	call	dset
	movzbl	(%rbx), %edx
	movq	%r12, %rcx
	call	dhex
	leaq	.LC28(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movl	$2, %eax
	jmp	.L1367
.L1453:
	testb	%r8b, %r8b
	jne	.L1456
.L1388:
	addl	%edx, %ebx
	cmpl	$65535, %ebx
	ja	.L1457
	addq	$32, %r13
	addq	$32, %rsi
	cmpq	%r13, 40(%rsp)
	ja	.L1395
	leaq	.LC51(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movl	$1, %eax
	jmp	.L1367
.L1454:
	cmpb	$17, %r8b
	ja	.L1419
	cmpb	%r8b, %dl
	ja	.L1388
.L1419:
	leaq	.LC40(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movq	32(%rsp), %rax
	movq	%r12, %rcx
	salq	$4, %rax
	leaq	42(%rdi,%rax), %rdx
	call	dname
	leaq	.LC41(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movq	%r15, %rax
	movq	%r12, %rcx
	addq	$2, %rax
	salq	$4, %rax
	addq	%rax, %rdi
	movzbl	22(%rdi), %edx
	call	ddec
	leaq	.LC42(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movzbl	23(%rdi), %edx
	movq	%r12, %rcx
	call	ddec
	leaq	.LC43(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movl	$4, %eax
	jmp	.L1367
	.p2align 4,,10
	.p2align 3
.L1455:
	cmpw	$1, 22(%rax)
	je	.L1388
	leaq	.LC44(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movq	32(%rsp), %rax
	movq	%r12, %rcx
	salq	$4, %rax
	leaq	42(%rdi,%rax), %rdx
	call	dname
	leaq	.LC45(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movl	$1, %eax
	jmp	.L1367
	.p2align 4,,10
	.p2align 3
.L1448:
	leaq	.LC32(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movzwl	36+hrdbf_open_tmp(%rip), %eax
	movq	%r12, %rcx
	leaq	1(%rax), %rdx
	call	ddec
	leaq	.LC33(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movl	$1, %eax
	jmp	.L1367
.L1449:
	leaq	.LC34(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movl	$4, %eax
	jmp	.L1367
.L1447:
	cmpw	$0, 36+hrdbf_open_tmp(%rip)
	movl	%ebx, %esi
	movq	%r13, %rax
	movl	60(%rsp), %ebp
	movq	184(%rsp), %rbx
	movq	192(%rsp), %r13
	je	.L1458
	addq	$1, %rax
	cmpl	%esi, 56(%rsp)
	je	.L1397
	jmp	.L1459
	.p2align 4,,10
	.p2align 3
.L1398:
	addq	$1, %rax
	cmpb	$0, -1(%rbx,%rax)
	jne	.L1460
.L1397:
	cmpq	%rax, 40(%rsp)
	ja	.L1398
	movl	%esi, %ecx
	movq	%r13, %rax
	xorl	%edx, %edx
	subq	40(%rsp), %rax
	divq	%rcx
	movl	%ebp, %r8d
	cmpq	%rax, %r8
	ja	.L1461
	movq	%rcx, %rax
	imulq	%r8, %rax
	addq	40(%rsp), %rax
	cmpq	%rax, %r13
	je	.L1400
	movq	%r13, %rdx
	subq	%rax, %rdx
	cmpq	$1, %rdx
	jne	.L1401
	cmpb	$26, (%rbx,%rax)
	je	.L1400
.L1401:
	leaq	.LC59(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movl	$1, %eax
	jmp	.L1367
.L1380:
	leaq	.LC32(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movzwl	36+hrdbf_open_tmp(%rip), %edx
	movq	%r12, %rcx
	call	ddec
	leaq	.LC35(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movl	$1, %eax
	jmp	.L1367
.L1452:
	leaq	.LC36(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movq	32(%rsp), %rax
	movq	%r12, %rcx
	salq	$4, %rax
	leaq	42(%rdi,%rax), %rdx
	call	dname
	leaq	.LC37(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movl	$1, %eax
	jmp	.L1367
.L1460:
	leaq	.LC55(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movl	$1, %eax
	jmp	.L1367
.L1457:
	leaq	.LC50(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movl	$4, %eax
	jmp	.L1367
.L1456:
	leaq	.LC38(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movq	32(%rsp), %rax
	movq	%r12, %rcx
	salq	$4, %rax
	leaq	42(%rdi,%rax), %rdx
	call	dname
	leaq	.LC39(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movl	$3, %eax
	jmp	.L1367
.L1459:
	leaq	.LC53(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movl	%esi, %edx
	movq	%r12, %rcx
	call	ddec
	leaq	.LC54(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movzwl	34+hrdbf_open_tmp(%rip), %edx
	movq	%r12, %rcx
	call	ddec
	movl	$1, %eax
	jmp	.L1367
.L1458:
	leaq	.LC52(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movl	$1, %eax
	jmp	.L1367
.L1392:
	leaq	.LC36(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movq	32(%rsp), %rax
	movq	%r12, %rcx
	salq	$4, %rax
	leaq	42(%rdi,%rax), %rdx
	call	dname
	leaq	.LC48(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movzbl	(%r14), %eax
	movq	%r12, %rcx
	movb	$0, 65(%rsp)
	leal	-32(%rax), %edx
	cmpb	$95, %dl
	movl	$63, %edx
	cmovnb	%edx, %eax
	leaq	64(%rsp), %rdx
	movb	%al, 64(%rsp)
	call	dcat
	leaq	.LC49(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movl	$3, %eax
	jmp	.L1367
.L1400:
	testl	%ebp, %ebp
	movq	%rbx, hrdbf_open_tmp(%rip)
	sete	%al
	movq	%r13, 8+hrdbf_open_tmp(%rip)
	movb	$1, 40+hrdbf_open_tmp(%rip)
	movq	$1, 24+hrdbf_open_tmp(%rip)
	movb	%al, 39+hrdbf_open_tmp(%rip)
	movb	%al, 38+hrdbf_open_tmp(%rip)
	testq	%r8, %r8
	je	.L1416
	xorl	%r13d, %r13d
	leaq	hrdbf_open_tmp(%rip), %rbp
	leaq	64(%rsp), %r8
.L1405:
	movzwl	34+hrdbf_open_tmp(%rip), %eax
	movzwl	32+hrdbf_open_tmp(%rip), %edx
	imulq	%r13, %rax
	addq	$1, %r13
	addq	%rbx, %rax
	movzbl	(%rax,%rdx), %edi
	cmpb	$32, %dil
	je	.L1403
	cmpb	$42, %dil
	jne	.L1462
.L1403:
	cmpw	$0, 36+hrdbf_open_tmp(%rip)
	movq	%r13, 24+hrdbf_open_tmp(%rip)
	movl	$1, %esi
	movq	%rbp, %r14
	jne	.L1404
	jmp	.L1411
	.p2align 4,,10
	.p2align 3
.L1407:
	movl	%esi, %edx
	movq	%rbp, %rcx
	call	hrdbf_get.part.0
	testl	%eax, %eax
	jne	.L1463
	movzwl	36+hrdbf_open_tmp(%rip), %eax
	addl	$1, %esi
	cmpl	%esi, %eax
	jb	.L1411
.L1404:
	movl	$85, %eax
	cmpb	$0, 40+hrdbf_open_tmp(%rip)
	movb	$0, 92(%rsp)
	movw	%ax, 64(%rsp)
	movb	$0, 66(%rsp)
	movq	$0, 72(%rsp)
	movq	$0, 80(%rsp)
	movl	$0, 88(%rsp)
	jne	.L1407
	leaq	.LC60(%rip), %rdx
	movq	%r12, %rcx
	leal	-1(%rsi), %ebx
	call	dset
	movq	%r13, %rdx
	movq	%r12, %rcx
	call	ddec
	leaq	.LC63(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	leal	1(%rsi), %eax
	movq	%r12, %rcx
	salq	$4, %rax
	leaq	10(%rbp,%rax), %rdx
	call	dname
	movl	$6, %eax
	leaq	.LC25(%rip), %rdx
.L1408:
	movq	%r12, %rcx
	movl	%eax, 32(%rsp)
	call	dcat
	movl	%ebx, %edx
	movl	32(%rsp), %eax
	salq	$4, %rdx
	cmpb	$76, 53(%rdx,%rbp)
	je	.L1464
.L1410:
	cmpb	$42, %dil
	jne	.L1367
	leaq	.LC65(%rip), %rdx
	movq	%r12, %rcx
	movl	%eax, 32(%rsp)
	call	dcat
	movl	32(%rsp), %eax
	jmp	.L1367
.L1411:
	movl	16+hrdbf_open_tmp(%rip), %edx
	movq	%rdx, %rax
	cmpq	%r13, %rdx
	ja	.L1405
	cmpb	$0, 40+hrdbf_open_tmp(%rip)
	je	.L1412
.L1402:
	movq	$1, 24+hrdbf_open_tmp(%rip)
	testl	%eax, %eax
	sete	%dl
	movb	%dl, 39+hrdbf_open_tmp(%rip)
	movb	%dl, 38+hrdbf_open_tmp(%rip)
.L1412:
	movl	%eax, 16(%r12)
	movq	24+hrdbf_open_tmp(%rip), %rax
	xorl	%r8d, %r8d
	movq	hrdbf_open_tmp(%rip), %rdx
	movq	%rax, 24(%r12)
	movzwl	32+hrdbf_open_tmp(%rip), %eax
	movq	%rdx, (%r12)
	movq	8+hrdbf_open_tmp(%rip), %rdx
	movw	%ax, 32(%r12)
	movzwl	34+hrdbf_open_tmp(%rip), %eax
	movq	%rdx, 8(%r12)
	leaq	hrdbf_open_tmp(%rip), %rdx
	movw	%ax, 34(%r12)
	movzwl	36+hrdbf_open_tmp(%rip), %eax
	movw	%ax, 36(%r12)
	movzbl	38+hrdbf_open_tmp(%rip), %eax
	movzwl	36+hrdbf_open_tmp(%rip), %r9d
	movb	%al, 38(%r12)
	movzbl	39+hrdbf_open_tmp(%rip), %eax
	movb	%al, 39(%r12)
	movl	$53, %eax
.L1413:
	cmpl	%r8d, %r9d
	jbe	.L1465
	leaq	-11(%rax), %rcx
.L1414:
	movzbl	(%r14,%rcx), %r10d
	movb	%r10b, (%r12,%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rax
	jne	.L1414
	movzbl	53(%rdx), %ecx
	addl	$1, %r8d
	addq	$16, %rdx
	movb	%cl, (%r12,%rax)
	movzbl	38(%rdx), %ecx
	movb	%cl, 1(%r12,%rax)
	movzbl	39(%rdx), %ecx
	movb	%cl, 2(%r12,%rax)
	movzwl	40(%rdx), %ecx
	movw	%cx, 3(%r12,%rax)
	addq	$16, %rax
	jmp	.L1413
.L1464:
	leaq	.LC64(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movl	32(%rsp), %eax
	jmp	.L1410
.L1465:
	movb	$0, 32778(%r12)
	xorl	%eax, %eax
	movb	$1, 40(%r12)
	jmp	.L1367
.L1461:
	leaq	.LC56(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movl	16+hrdbf_open_tmp(%rip), %edx
	movq	%r12, %rcx
	call	ddec
	leaq	.LC57(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movzwl	32+hrdbf_open_tmp(%rip), %edx
	movzwl	34+hrdbf_open_tmp(%rip), %ecx
	movq	%r13, %rax
	subq	%rdx, %rax
	xorl	%edx, %edx
	divq	%rcx
	movq	%r12, %rcx
	movq	%rax, %rdx
	call	ddec
	leaq	.LC58(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movl	$1, %eax
	jmp	.L1367
.L1462:
	leaq	.LC60(%rip), %rdx
	movq	%r12, %rcx
	call	dset
	movq	%r13, %rdx
	movq	%r12, %rcx
	call	ddec
	leaq	.LC61(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movzbl	%dil, %edx
	movq	%r12, %rcx
	call	dhex
	leaq	.LC62(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	movl	$5, %eax
	jmp	.L1367
.L1416:
	xorl	%eax, %eax
	leaq	hrdbf_open_tmp(%rip), %r14
	jmp	.L1402
.L1463:
	leaq	.LC60(%rip), %rdx
	movq	%r12, %rcx
	movl	%eax, 32(%rsp)
	leal	-1(%rsi), %ebx
	call	dset
	movq	%r13, %rdx
	movq	%r12, %rcx
	call	ddec
	leaq	.LC63(%rip), %rdx
	movq	%r12, %rcx
	call	dcat
	leal	1(%rsi), %edx
	movq	%r12, %rcx
	salq	$4, %rdx
	leaq	10(%rbp,%rdx), %rdx
	call	dname
	movl	32(%rsp), %eax
	leaq	.LC25(%rip), %rdx
	leaq	.LC26(%rip), %rcx
	cmpl	$4, %eax
	cmove	%rcx, %rdx
	jmp	.L1408
	.p2align 4
	.globl	hrv_date
	.def	hrv_date;	.scl	2;	.type	32;	.endef
hrv_date:
	movl	%edx, %edx
	movq	$11, (%rcx)
	movq	%rcx, %rax
	movq	%rdx, 8(%rcx)
	ret
	.p2align 4
	.globl	hrv_number
	.def	hrv_number;	.scl	2;	.type	32;	.endef
hrv_number:
	movl	%r9d, %r9d
	movl	%r8d, %r8d
	movq	%rdx, 8(%rcx)
	movq	%rcx, %rax
	salq	$8, %r9
	salq	$16, %r8
	orq	%r8, %r9
	orq	$12, %r9
	movq	%r9, (%rcx)
	ret
	.p2align 4
	.globl	hrv_validate
	.def	hrv_validate;	.scl	2;	.type	32;	.endef
hrv_validate:
	pushq	%rbp
	movq	(%rcx), %rax
	movl	$4, %r8d
	movq	8(%rcx), %rcx
	movzbl	%al, %edx
	movq	%rsp, %rbp
	andq	$-16, %rsp
	cmpl	$12, %edx
	ja	.L1468
	je	.L1499
	cmpl	$5, %edx
	je	.L1472
	shrq	$8, %rax
	jne	.L1468
	xorl	%r8d, %r8d
	cmpl	$11, %edx
	jne	.L1468
	movl	$4, %r8d
	cmpq	$99991231, %rcx
	ja	.L1468
	xorl	%r8d, %r8d
	testq	%rcx, %rcx
	je	.L1468
	movq	%rcx, %rax
	movl	$4, %r8d
	movabsq	$3777893186295716171, %rdx
	mulq	%rdx
	shrq	$11, %rdx
	leal	-1(%rdx), %eax
	movq	%rdx, %r9
	cmpl	$9998, %eax
	ja	.L1468
	movabsq	$2951479051793528259, %r10
	movq	%rcx, %rax
	shrq	$2, %rax
	mulq	%r10
	movq	%rdx, %r8
	shrq	$4, %rdx
	movq	%rdx, %rax
	shrq	$2, %r8
	mulq	%r10
	movq	%rdx, %rax
	andq	$-4, %rdx
	shrq	$2, %rax
	addq	%rdx, %rax
	movq	%r8, %rdx
	leaq	(%rax,%rax,4), %rax
	salq	$2, %rax
	subq	%rax, %rdx
	leaq	(%r8,%r8,4), %rax
	leaq	(%rax,%rax,4), %rax
	salq	$2, %rax
	subq	%rax, %rcx
	leal	-1(%rdx), %eax
	cmpl	$11, %eax
	ja	.L1486
	testq	%rcx, %rcx
	je	.L1486
	leaq	days.0(%rip), %r8
	movl	(%r8,%rax,4), %eax
	cmpl	$2, %edx
	je	.L1500
.L1474:
	xorl	%r8d, %r8d
	cmpl	%ecx, %eax
	setb	%r8b
	sall	$2, %r8d
.L1468:
	leave
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1499:
	movq	%rax, %rdx
	shrq	$32, %rdx
	jne	.L1468
	movq	%rax, %rdx
	shrq	$16, %rdx
	je	.L1468
	movl	%edx, %r8d
	andl	$65280, %r8d
	jne	.L1486
	movzbl	%ah, %eax
	cmpl	$17, %eax
	ja	.L1486
	cmpl	%edx, %eax
	jb	.L1468
.L1486:
	leave
	movl	$4, %r8d
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1472:
	testq	%rax, %rax
	jns	.L1481
	movabsq	$-9223372036854775803, %rdx
	cmpq	%rdx, %rax
	jne	.L1468
.L1481:
	leave
	xorl	%r8d, %r8d
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1500:
	testb	$3, %r9b
	jne	.L1474
	imull	$-1030792151, %r9d, %r9d
	movl	%r9d, %edx
	rorl	$2, %edx
	cmpl	$42949672, %edx
	jbe	.L1475
	addl	$1, %eax
	jmp	.L1474
.L1475:
	rorl	$4, %r9d
	cmpl	$10737419, %r9d
	adcl	$0, %eax
	jmp	.L1474
	.p2align 4
	.globl	hrv_valtype
	.def	hrv_valtype;	.scl	2;	.type	32;	.endef
hrv_valtype:
	pushq	%rbp
	movzbl	(%rcx), %eax
	movl	$63, %r8d
	movq	%rsp, %rbp
	andq	$-16, %rsp
	cmpl	$12, %eax
	ja	.L1501
	leaq	CSWTCH.564(%rip), %rdx
	movzbl	(%rdx,%rax), %r8d
.L1501:
	leave
	movl	%r8d, %eax
	ret
	.p2align 4
	.globl	hrv_i64
	.def	hrv_i64;	.scl	2;	.type	32;	.endef
hrv_i64:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rsi
	pushq	%rbx
	movq	%rdx, %rbx
	andq	$-16, %rsp
	subq	$48, %rsp
	movq	(%rcx), %r11
	movq	8(%rcx), %rsi
	leaq	32(%rsp), %rcx
	movq	%r11, 32(%rsp)
	movq	%rsi, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1506
	movzbl	%r11b, %edx
	cmpb	$12, %r11b
	je	.L1517
	testl	%edx, %edx
	je	.L1509
	cmpl	$9, %edx
	je	.L1509
	movl	$1, %eax
.L1506:
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1517:
	testl	$65280, %r11d
	jne	.L1518
.L1509:
	movq	%rsi, (%rbx)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1518:
	movl	$2, %eax
	jmp	.L1506
	.p2align 4
	.globl	hrv_equal
	.def	hrv_equal;	.scl	2;	.type	32;	.endef
hrv_equal:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	%r8, %rbx
	andq	$-16, %rsp
	subq	$80, %rsp
	movq	(%rcx), %r11
	movq	8(%rcx), %rsi
	leaq	32(%rsp), %r12
	movq	(%rdx), %rdi
	movq	8(%rdx), %r13
	movq	%r12, %rcx
	movq	%r11, 32(%rsp)
	movq	%rsi, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1519
	movq	%r12, %rcx
	movq	%rdi, 32(%rsp)
	movq	%r13, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1519
	movzbl	%r11b, %r15d
	movzbl	%dil, %r14d
	cmpb	$11, %r11b
	jne	.L1521
	cmpl	$11, %r14d
	jne	.L1521
.L1532:
	xorl	%edx, %edx
	cmpq	%r13, %rsi
	sete	%dl
	movl	%edx, (%rbx)
.L1519:
	leaq	-56(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1521:
	cmpl	$1, %r15d
	je	.L1535
	cmpl	$1, %r14d
	je	.L1535
	cmpl	$3, %r15d
	jne	.L1524
	cmpl	$3, %r14d
	jne	.L1524
	testq	%rsi, %rsi
	sete	%dl
	testq	%r13, %r13
	setne	%cl
	xorl	%ecx, %edx
	movzbl	%dl, %edx
	movl	%edx, (%rbx)
	jmp	.L1519
	.p2align 4,,10
	.p2align 3
.L1535:
	xorl	%edx, %edx
	cmpl	%r15d, %r14d
	sete	%dl
	movl	%edx, (%rbx)
	jmp	.L1519
	.p2align 4,,10
	.p2align 3
.L1524:
	movq	%r12, %rcx
	movq	%r11, 32(%rsp)
	movq	%rsi, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1528
	cmpl	$12, %r15d
	je	.L1558
	testl	%r15d, %r15d
	je	.L1527
	cmpl	$9, %r15d
	jne	.L1528
.L1527:
	movq	%r12, %rcx
	movq	%rdi, 32(%rsp)
	movq	%r13, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1528
	cmpl	$12, %r14d
	je	.L1559
	testl	%r14d, %r14d
	je	.L1532
	cmpl	$9, %r14d
	je	.L1532
	.p2align 4,,10
	.p2align 3
.L1528:
	leaq	64(%rsp), %rdx
	leaq	56(%rsp), %r8
	movq	%r12, %rcx
	movq	%r11, 32(%rsp)
	movq	%rsi, 40(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	je	.L1560
.L1534:
	movl	$1, %eax
	jmp	.L1519
	.p2align 4,,10
	.p2align 3
.L1558:
	testl	$65280, %r11d
	je	.L1527
	jmp	.L1528
	.p2align 4,,10
	.p2align 3
.L1560:
	leaq	72(%rsp), %rdx
	leaq	60(%rsp), %r8
	movq	%r12, %rcx
	movq	%rdi, 32(%rsp)
	movq	%r13, 40(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L1534
	xorl	%edx, %edx
	movsd	64(%rsp), %xmm0
	ucomisd	72(%rsp), %xmm0
	setnp	%dl
	cmovne	%eax, %edx
	movl	%edx, (%rbx)
	jmp	.L1519
	.p2align 4,,10
	.p2align 3
.L1559:
	testl	$65280, %edi
	je	.L1532
	jmp	.L1528
	.p2align 4
	.globl	hrv_compare
	.def	hrv_compare;	.scl	2;	.type	32;	.endef
hrv_compare:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	%r8, %rbx
	andq	$-16, %rsp
	subq	$80, %rsp
	movq	(%rcx), %r11
	movq	8(%rcx), %r12
	leaq	32(%rsp), %r13
	movq	(%rdx), %rsi
	movq	8(%rdx), %rdi
	movq	%r13, %rcx
	movq	%r11, 32(%rsp)
	movq	%r12, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1561
	movq	%r13, %rcx
	movq	%rsi, 32(%rsp)
	movq	%rdi, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	je	.L1582
.L1561:
	leaq	-40(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1582:
	movq	%r13, %rcx
	movq	%r11, 32(%rsp)
	movq	%r12, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1563
	movzbl	%r11b, %eax
	cmpb	$12, %r11b
	je	.L1583
	testl	%eax, %eax
	je	.L1565
	cmpl	$9, %eax
	je	.L1565
	.p2align 4,,10
	.p2align 3
.L1563:
	leaq	64(%rsp), %rdx
	leaq	56(%rsp), %r8
	movq	%r13, %rcx
	movq	%r11, 32(%rsp)
	movq	%r12, 40(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	je	.L1584
.L1571:
	leaq	-40(%rbp), %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1584:
	leaq	72(%rsp), %rdx
	leaq	60(%rsp), %r8
	movq	%r13, %rcx
	movq	%rsi, 32(%rsp)
	movq	%rdi, 40(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L1571
	movsd	64(%rsp), %xmm1
	movsd	72(%rsp), %xmm0
	movq	$-1, %rdx
	comisd	%xmm1, %xmm0
	ja	.L1572
	xorl	%edx, %edx
	comisd	%xmm0, %xmm1
	seta	%dl
.L1572:
	movq	%rdx, (%rbx)
	jmp	.L1561
	.p2align 4,,10
	.p2align 3
.L1583:
	testl	$65280, %r11d
	jne	.L1563
.L1565:
	movq	%r13, %rcx
	movq	%rsi, 32(%rsp)
	movq	%rdi, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1563
	movzbl	%sil, %edx
	cmpb	$12, %sil
	je	.L1585
	testl	%edx, %edx
	je	.L1568
	cmpl	$9, %edx
	jne	.L1563
.L1568:
	xorl	%edx, %edx
	cmpq	%rdi, %r12
	movq	$-1, %rcx
	setg	%dl
	cmovl	%rcx, %rdx
	movq	%rdx, (%rbx)
	jmp	.L1561
	.p2align 4,,10
	.p2align 3
.L1585:
	testl	$65280, %esi
	je	.L1568
	jmp	.L1563
	.p2align 4
	.globl	hrv_empty
	.def	hrv_empty;	.scl	2;	.type	32;	.endef
hrv_empty:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rsi
	movq	%rdx, %rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$48, %rsp
	movq	(%rcx), %r11
	movq	8(%rcx), %rbx
	leaq	32(%rsp), %rcx
	movq	%r11, 32(%rsp)
	movq	%rbx, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1586
	movzbl	%r11b, %ecx
	cmpb	$12, %r11b
	ja	.L1590
	movl	$1, %edx
	salq	%cl, %rdx
	testl	$6665, %edx
	jne	.L1588
	andl	$2, %edx
	jne	.L1592
.L1590:
	movl	$1, %eax
.L1586:
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1588:
	xorl	%edx, %edx
	testq	%rbx, %rbx
	sete	%dl
	movl	%edx, (%rsi)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1592:
	movl	$1, (%rsi)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4
	.globl	hrv_render
	.def	hrv_render;	.scl	2;	.type	32;	.endef
hrv_render:
	pushq	%rbp
	movq	%rdx, %r11
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	movq	%r9, %rdi
	pushq	%rsi
	movq	%r8, %rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$96, %rsp
	movq	(%rcx), %rbx
	movq	8(%rcx), %r13
	leaq	48(%rsp), %rcx
	movq	%rbx, 48(%rsp)
	movq	%r13, 56(%rsp)
	call	hrv_validate
	movl	%eax, %r12d
	testl	%eax, %eax
	jne	.L1593
	movq	%r13, %rcx
	movzbl	%bl, %eax
	cmpb	$11, %bl
	je	.L1640
	cmpl	$12, %eax
	jne	.L1619
	movl	%ebx, %eax
	negq	%rcx
	movzbl	%bh, %ebx
	movl	$1, %r10d
	shrl	$16, %eax
	testq	%r13, %r13
	leaq	63(%rsp), %r14
	movabsq	$-3689348814741910323, %r9
	movl	%eax, 44(%rsp)
	cmovns	%r13, %rcx
	.p2align 4,,10
	.p2align 3
.L1601:
	movq	%rcx, %rax
	movl	%r10d, %r8d
	mulq	%r9
	movq	%rcx, %rax
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %r15
	addq	%r15, %r15
	subq	%r15, %rax
	addl	$48, %eax
	movb	%al, (%r14,%r10)
	movq	%rcx, %rax
	addq	$1, %r10
	movq	%rdx, %rcx
	cmpq	$9, %rax
	ja	.L1601
	cmpl	%ebx, %r8d
	ja	.L1641
	movl	$1, %r9d
.L1602:
	leal	1(%r9,%rbx), %eax
.L1603:
	movq	%r13, %rdx
	shrq	$63, %rdx
	addl	%edx, %eax
	movl	44(%rsp), %edx
	cmpq	%rsi, %rdx
	ja	.L1604
	movq	%rdx, (%rdi)
	cmpl	%edx, %eax
	ja	.L1642
	movl	44(%rsp), %r10d
	subl	%eax, %r10d
	je	.L1612
	leal	-1(%r10), %edx
	movq	%r11, %rax
	leaq	1(%r11,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.L1611:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L1611
.L1612:
	testq	%r13, %r13
	jns	.L1610
	movl	%r10d, %eax
	addl	$1, %r10d
	movb	$45, (%r11,%rax)
.L1610:
	testl	%r9d, %r9d
	je	.L1613
	leal	-1(%r9,%rbx), %eax
	leal	(%r10,%rax), %esi
	jmp	.L1615
	.p2align 4,,10
	.p2align 3
.L1623:
	movl	%edx, %eax
.L1615:
	movl	%esi, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%eax, %r8d
	jbe	.L1614
	movl	%eax, %ecx
	movzbl	64(%rsp,%rcx), %ecx
.L1614:
	movb	%cl, (%r11,%rdx)
	leal	-1(%rax), %edx
	cmpl	%eax, %ebx
	jne	.L1623
	addl	%r9d, %r10d
.L1613:
	testl	%ebx, %ebx
	je	.L1593
	movl	%r10d, %eax
	leal	(%r10,%rbx), %r9d
	movb	$46, (%r11,%rax)
	leal	-1(%rbx), %eax
	.p2align 4,,10
	.p2align 3
.L1617:
	movl	%r9d, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%eax, %r8d
	jbe	.L1616
	movl	%eax, %ecx
	movzbl	64(%rsp,%rcx), %ecx
.L1616:
	movb	%cl, (%r11,%rdx)
	subl	$1, %eax
	jnb	.L1617
.L1593:
	leaq	-56(%rbp), %rsp
	movl	%r12d, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1640:
	cmpq	$7, %rsi
	jbe	.L1604
	movq	$8, (%rdi)
	testq	%r13, %r13
	je	.L1599
	movq	%r13, %rax
	movb	$47, 2(%r11)
	movabsq	$3777893186295716171, %rdx
	movabsq	$2951479051793528259, %r9
	mulq	%rdx
	movq	%r13, %rax
	movb	$47, 5(%r11)
	shrq	$2, %rax
	movq	%rdx, %rcx
	mulq	%r9
	shrq	$11, %rcx
	movq	%rdx, %r8
	shrq	$4, %rdx
	movq	%rdx, %rax
	shrq	$2, %r8
	mulq	%r9
	movq	%rdx, %rax
	andq	$-4, %rdx
	shrq	$2, %rax
	addq	%rdx, %rax
	movq	%r8, %rdx
	leaq	(%rax,%rax,4), %rax
	salq	$2, %rax
	subq	%rax, %rdx
	leaq	(%r8,%r8,4), %rax
	movl	$3435973837, %r8d
	leaq	(%rax,%rax,4), %rax
	salq	$2, %rax
	subq	%rax, %r13
	movl	%edx, %eax
	imulq	%r8, %rax
	shrq	$35, %rax
	leal	48(%rax), %r9d
	leal	(%rax,%rax,4), %eax
	addl	%eax, %eax
	movb	%r9b, (%r11)
	subl	%eax, %edx
	movl	%r13d, %eax
	imulq	%r8, %rax
	addl	$48, %edx
	movb	%dl, 1(%r11)
	shrq	$35, %rax
	leal	48(%rax), %edx
	leal	(%rax,%rax,4), %eax
	addl	%eax, %eax
	movb	%dl, 3(%r11)
	subl	%eax, %r13d
	movl	%ecx, %eax
	imulq	%r8, %rax
	addl	$48, %r13d
	movb	%r13b, 4(%r11)
	shrq	$35, %rax
	movl	%eax, %edx
	imulq	%r8, %rdx
	shrq	$35, %rdx
	leal	(%rdx,%rdx,4), %r8d
	movl	%eax, %edx
	leal	(%rax,%rax,4), %eax
	addl	%r8d, %r8d
	addl	%eax, %eax
	subl	%r8d, %edx
	addl	$48, %edx
	subl	%eax, %ecx
	addl	$48, %ecx
	movb	%dl, 6(%r11)
	movb	%cl, 7(%r11)
	jmp	.L1593
	.p2align 4,,10
	.p2align 3
.L1619:
	movl	$1, %r12d
	jmp	.L1593
	.p2align 4,,10
	.p2align 3
.L1643:
	movl	$32, %eax
	cmpl	$5, %ecx
	je	.L1618
.L1598:
	movb	%al, (%r11,%rcx)
	addq	$1, %rcx
	cmpq	$8, %rcx
	je	.L1593
.L1599:
	cmpl	$2, %ecx
	jne	.L1643
.L1618:
	movl	$47, %eax
	jmp	.L1598
	.p2align 4,,10
	.p2align 3
.L1641:
	movl	%r8d, %r9d
	subl	%ebx, %r9d
	testl	%ebx, %ebx
	jne	.L1602
	movl	%r9d, %eax
	jmp	.L1603
	.p2align 4,,10
	.p2align 3
.L1604:
	movl	$3, %r12d
	jmp	.L1593
	.p2align 4,,10
	.p2align 3
.L1642:
	movl	%edx, %eax
	testl	%edx, %edx
	je	.L1593
	subl	$1, %eax
	leaq	1(%r11,%rax), %rax
	.p2align 4,,10
	.p2align 3
.L1607:
	movb	$42, (%r11)
	addq	$1, %r11
	cmpq	%r11, %rax
	jne	.L1607
	jmp	.L1593
	.p2align 4
	.globl	hrv_arith
	.def	hrv_arith;	.scl	2;	.type	32;	.endef
hrv_arith:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	movq	%r9, %rsi
	pushq	%rbx
	movl	%ecx, %ebx
	andq	$-16, %rsp
	subq	$96, %rsp
	movq	(%rdx), %r11
	movq	8(%rdx), %r14
	leaq	32(%rsp), %r15
	movq	(%r8), %rdi
	movq	8(%r8), %r12
	movq	%r15, %rcx
	movq	%r11, 32(%rsp)
	movq	%r14, 40(%rsp)
	call	hrv_validate
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.L1644
	movq	%r15, %rcx
	movq	%rdi, 32(%rsp)
	movq	%r12, 40(%rsp)
	call	hrv_validate
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.L1644
	leal	-43(%rbx), %r13d
	andl	$-3, %r13d
	je	.L1684
	cmpl	$42, %ebx
	je	.L1684
	cmpl	$47, %ebx
	je	.L1659
	cmpl	$37, %ebx
	je	.L1686
	movl	$1, %r8d
	cmpl	$94, %ebx
	je	.L1686
.L1644:
	leaq	-56(%rbp), %rsp
	movl	%r8d, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1684:
	movq	%r15, %rcx
	movq	%r11, 32(%rsp)
	movq	%r14, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1659
	movzbl	%r11b, %eax
	cmpb	$12, %r11b
	je	.L1706
	testl	%eax, %eax
	je	.L1650
	cmpl	$9, %eax
	je	.L1650
	.p2align 4,,10
	.p2align 3
.L1659:
	leaq	64(%rsp), %r8
	leaq	80(%rsp), %rdx
	movq	%r15, %rcx
	movq	%r11, 32(%rsp)
	movq	%r14, 40(%rsp)
	call	hrv_to_double
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.L1644
	leaq	72(%rsp), %r8
	leaq	88(%rsp), %rdx
	movq	%r15, %rcx
	movq	%rdi, 32(%rsp)
	movq	%r12, 40(%rsp)
	call	hrv_to_double
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.L1644
	movsd	88(%rsp), %xmm0
	cmpl	$43, %ebx
	je	.L1707
	testl	%r13d, %r13d
	je	.L1708
	cmpl	$42, %ebx
	je	.L1709
	ucomisd	.LC68(%rip), %xmm0
	jp	.L1685
	jne	.L1685
	movl	$5, %r8d
	jmp	.L1644
	.p2align 4,,10
	.p2align 3
.L1706:
	testl	$65280, %r11d
	jne	.L1659
.L1650:
	movq	%r15, %rcx
	movq	%rdi, 32(%rsp)
	movq	%r12, 40(%rsp)
	call	hrv_validate
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.L1659
	movzbl	%dil, %eax
	cmpb	$12, %dil
	je	.L1710
	testl	%eax, %eax
	je	.L1653
	cmpl	$9, %eax
	jne	.L1659
.L1653:
	movq	$0, (%rsi)
	cmpl	$43, %ebx
	je	.L1711
	testl	%r13d, %r13d
	je	.L1712
	imulq	%r14, %r12
	movq	%r12, 8(%rsi)
	jmp	.L1644
	.p2align 4,,10
	.p2align 3
.L1686:
	leaq	48(%rsp), %r8
	leaq	56(%rsp), %rdx
	movq	%r15, %rcx
	movq	%r11, 32(%rsp)
	movq	%r14, 40(%rsp)
	call	hrv_to_double
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.L1644
	leaq	52(%rsp), %r8
	leaq	64(%rsp), %rdx
	movq	%r15, %rcx
	movq	%rdi, 32(%rsp)
	movq	%r12, 40(%rsp)
	call	hrv_to_double
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.L1644
	movsd	64(%rsp), %xmm0
	cmpl	$37, %ebx
	jne	.L1668
	ucomisd	.LC68(%rip), %xmm0
	jp	.L1669
	jne	.L1669
	movq	$0, (%rsi)
	movq	$0, 8(%rsi)
	jmp	.L1644
	.p2align 4,,10
	.p2align 3
.L1710:
	testl	$65280, %edi
	je	.L1653
	jmp	.L1659
	.p2align 4,,10
	.p2align 3
.L1709:
	mulsd	80(%rsp), %xmm0
	movl	72(%rsp), %eax
	movl	$255, %ecx
	addl	64(%rsp), %eax
	cmpl	$255, %eax
	cmova	%rcx, %rax
	salq	$8, %rax
	movq	%xmm0, %rdx
	orq	$5, %rax
	.p2align 4,,10
	.p2align 3
.L1662:
	movq	%rax, (%rsi)
	movq	%rdx, 8(%rsi)
	jmp	.L1644
	.p2align 4,,10
	.p2align 3
.L1685:
	movsd	80(%rsp), %xmm1
	movl	$517, %eax
	divsd	%xmm0, %xmm1
	movq	%xmm1, %rdx
	jmp	.L1662
	.p2align 4,,10
	.p2align 3
.L1707:
	addsd	80(%rsp), %xmm0
	movq	%xmm0, %rdx
.L1705:
	movl	64(%rsp), %eax
	cmpl	%eax, 72(%rsp)
	cmovnb	72(%rsp), %eax
	movl	%eax, %eax
	salq	$8, %rax
	orq	$5, %rax
	jmp	.L1662
	.p2align 4,,10
	.p2align 3
.L1708:
	movsd	80(%rsp), %xmm1
	subsd	%xmm0, %xmm1
	movq	%xmm1, %rdx
	jmp	.L1705
	.p2align 4,,10
	.p2align 3
.L1711:
	addq	%r14, %r12
	movq	%r12, 8(%rsi)
	jmp	.L1644
.L1668:
	movq	56(%rsp), %rcx
	movq	%xmm0, %r9
	movabsq	$9223372036854775807, %rax
	movq	%rcx, %r10
	andq	%rax, %r10
	andq	%r9, %rax
	testq	%rcx, %rcx
	js	.L1713
	testq	%r10, %r10
	jne	.L1678
.L1673:
	movabsq	$4607182418800017408, %rdx
	testq	%rax, %rax
	je	.L1671
	testq	%r9, %r9
	movl	$0, %edx
	movabsq	$9218868437227405312, %rax
	cmovs	%rax, %rdx
	.p2align 4,,10
	.p2align 3
.L1671:
	movq	$517, (%rsi)
	movq	%rdx, 8(%rsi)
	jmp	.L1644
.L1712:
	subq	%r12, %r14
	xorl	%r8d, %r8d
	movq	%r14, 8(%rsi)
	jmp	.L1644
.L1669:
	movsd	56(%rsp), %xmm1
	movsd	%xmm0, 80(%rsp)
	movsd	%xmm1, 72(%rsp)
/APP
 # 101 "runtime/hrvalue.c" 1
	fldl 80(%rsp)
	fldl 72(%rsp)
	1: fprem
	fnstsw %ax
	test $4,%ah
	jnz 1b
	fstpl 88(%rsp)
	fstp %st(0)
 # 0 "" 2
/NO_APP
	movq	88(%rsp), %rdx
	jmp	.L1671
.L1713:
	testq	%r10, %r10
	je	.L1673
	movabsq	$4841369599423283199, %rdx
	movq	%rax, %xmm1
	cmpq	%rdx, %rax
	ja	.L1674
	cvttsd2siq	%xmm1, %rdx
	pxor	%xmm2, %xmm2
	cvtsi2sdq	%rdx, %xmm2
	ucomisd	%xmm1, %xmm2
	jp	.L1681
	jne	.L1681
.L1674:
	movq	%r10, 72(%rsp)
	movsd	%xmm0, 80(%rsp)
/APP
 # 107 "runtime/hrvalue.c" 1
	fldl 80(%rsp)
	fldl 72(%rsp)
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
	fstpl 88(%rsp)
 # 0 "" 2
/NO_APP
	movabsq	$4841369599423283199, %rcx
	movq	88(%rsp), %rdx
	cmpq	%rcx, %rax
	ja	.L1671
	cvttsd2siq	%xmm1, %rax
	testb	$1, %al
	je	.L1671
	movq	%rdx, %xmm3
	pxor	%xmm0, %xmm0
	subsd	%xmm3, %xmm0
	movq	%xmm0, %rdx
	jmp	.L1671
.L1678:
	movq	%rcx, 72(%rsp)
	movsd	%xmm0, 80(%rsp)
/APP
 # 107 "runtime/hrvalue.c" 1
	fldl 80(%rsp)
	fldl 72(%rsp)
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
	fstpl 88(%rsp)
 # 0 "" 2
/NO_APP
	movq	88(%rsp), %rdx
	jmp	.L1671
.L1681:
	movl	$4095, %edx
	salq	$51, %rdx
	jmp	.L1671
	.section .rdata,"dr"
.LC70:
	.ascii "DBF unknown value error\0"
	.align 8
.LC71:
	.ascii "DBF value output buffer too short\0"
	.align 8
.LC72:
	.ascii "DBF value type outside admitted operation\0"
.LC73:
	.ascii "ok\0"
	.align 8
.LC74:
	.ascii "DBF value tag or metadata invalid\0"
	.align 8
.LC75:
	.ascii "DBF decimal numeric cannot enter I64 operation\0"
	.align 8
.LC76:
	.ascii "DBF arithmetic division by zero\0"
	.text
	.p2align 4
	.globl	hrv_error_name
	.def	hrv_error_name;	.scl	2;	.type	32;	.endef
hrv_error_name:
	leaq	.LC71(%rip), %rax
	cmpl	$3, %ecx
	je	.L1714
	ja	.L1716
	leaq	.LC72(%rip), %rax
	cmpl	$1, %ecx
	je	.L1714
	leaq	.LC75(%rip), %rax
	cmpl	$2, %ecx
	jne	.L1727
.L1714:
	ret
	.p2align 4,,10
	.p2align 3
.L1727:
	testl	%ecx, %ecx
	leaq	.LC73(%rip), %rdx
	leaq	.LC70(%rip), %rax
	cmove	%rdx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.L1716:
	leaq	.LC74(%rip), %rax
	cmpl	$4, %ecx
	je	.L1714
	cmpl	$5, %ecx
	leaq	.LC76(%rip), %rdx
	leaq	.LC70(%rip), %rax
	cmove	%rdx, %rax
	ret
	.p2align 4
	.globl	hrdbf_fmt_fixed
	.def	hrdbf_fmt_fixed;	.scl	2;	.type	32;	.endef
hrdbf_fmt_fixed:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$920, %rsp
	movl	%edx, 1000(%rsp)
	cmpl	$32, %r9d
	ja	.L1731
	movq	%xmm2, %r11
	movq	%xmm2, %rdi
	movq	%xmm2, %rax
	shrq	$52, %r11
	shrq	$63, %rdi
	andl	$2047, %r11d
	movq	%rdi, 40(%rsp)
	cmpq	$2047, %r11
	je	.L1731
	movabsq	$4503599627370495, %rdx
	movq	%rcx, %rsi
	movl	%r9d, %ebx
	andq	%rdx, %rax
	testq	%r11, %r11
	je	.L1826
	btsq	$52, %rax
	subl	$1075, %r11d
	movl	$2, %r9d
	movq	%rax, 256(%rsp)
.L1735:
	movl	%r9d, 544(%rsp)
	leaq	256(%rsp), %rbp
	testl	%ebx, %ebx
	je	.L1742
	xorl	%r12d, %r12d
	xorl	%r10d, %r10d
	leaq	256(%rsp), %rbp
	leaq	260(%rsp), %rdi
	.p2align 4,,10
	.p2align 3
.L1741:
	leal	-1(%r9), %eax
	movq	%rbp, %rdx
	leaq	(%rdi,%rax,4), %r8
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1743:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rdx, %r8
	jne	.L1743
	testq	%rax, %rax
	je	.L1744
	movl	%r9d, %edx
	movl	$1, %r12d
	addl	$1, %r9d
	movl	%eax, 256(%rsp,%rdx,4)
.L1744:
	addl	$1, %r10d
	cmpl	%r10d, %ebx
	jne	.L1741
	testb	%r12b, %r12b
	je	.L1742
	movl	%r9d, 544(%rsp)
.L1742:
	movl	%r11d, %edx
	addl	%ebx, %edx
	js	.L1747
	movq	%rbp, %rcx
	call	bn_shl
	movl	544(%rsp), %edi
.L1748:
	xorl	%r12d, %r12d
	jmp	.L1754
	.p2align 4,,10
	.p2align 3
.L1755:
	cmpq	$48, %r12
	je	.L1827
	movq	%rbp, %rcx
	call	bn_divmod_1e9
	movl	544(%rsp), %edi
	movl	%eax, 64(%rsp,%r12,4)
	addq	$1, %r12
.L1754:
	movl	%r12d, %r13d
	cmpl	$1, %edi
	jne	.L1755
	movl	256(%rsp), %eax
	testl	%eax, %eax
	jne	.L1755
	testl	%r12d, %r12d
	jne	.L1828
	movl	$0, 64(%rsp)
	movl	$48, %edx
	movb	$48, 54(%rsp)
.L1760:
	leaq	560(%rsp), %r14
	movl	%edi, %ecx
	addq	%r14, %rcx
	movq	%r14, %rax
	leal	-1(%rdi,%r14), %r8d
	jmp	.L1763
	.p2align 4,,10
	.p2align 3
.L1829:
	movl	%r8d, %edx
	subl	%eax, %edx
	movzbl	54(%rsp,%rdx), %edx
.L1763:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L1829
	testl	%r13d, %r13d
	je	.L1764
	leaq	64(%rsp), %r15
	leal	-1(%r13), %eax
	movl	$3435973837, %r9d
	leaq	(%r15,%rax,4), %r12
	leal	-1(%rdi), %ebp
	.p2align 4,,10
	.p2align 3
.L1766:
	movl	%ebp, %r10d
	movl	(%r12), %edx
	addl	$9, %ebp
	movl	%ebp, %ecx
	.p2align 4,,10
	.p2align 3
.L1765:
	movl	%edx, %eax
	movl	%ecx, %r8d
	subl	$1, %ecx
	imulq	%r9, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %r11d
	addl	%r11d, %r11d
	subl	%r11d, %edx
	addl	$48, %edx
	movb	%dl, 560(%rsp,%r8)
	movl	%eax, %edx
	cmpl	%ecx, %r10d
	jne	.L1765
	leaq	-4(%r12), %rax
	cmpq	%r12, %r15
	je	.L1830
	movq	%rax, %r12
	jmp	.L1766
	.p2align 4,,10
	.p2align 3
.L1731:
	xorl	%eax, %eax
.L1728:
	addq	$920, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L1826:
	testq	%rax, %rax
	jne	.L1831
	cmpq	$0, 40(%rsp)
	jne	.L1832
	xorl	%edx, %edx
.L1736:
	testl	%ebx, %ebx
	je	.L1737
	leal	2(%rdx,%rbx), %r8d
	cmpl	1000(%rsp), %r8d
	ja	.L1731
	movl	%edx, %eax
	movb	$48, (%rsi,%rax)
	leal	2(%rdx), %eax
	addl	$1, %edx
	movb	$46, (%rsi,%rdx)
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.L1739:
	movl	%edx, %ecx
	addl	$1, %edx
	movb	$48, (%rsi,%rcx)
	cmpl	%edx, %r8d
	jne	.L1739
	addl	%ebx, %eax
	jmp	.L1728
.L1832:
	movl	1000(%rsp), %edx
	testl	%edx, %edx
	je	.L1731
	movb	$45, (%rcx)
	movl	$1, %edx
	jmp	.L1736
.L1747:
	negl	%edx
	movq	%rbp, %rcx
	call	bn_shr_round
	movl	544(%rsp), %edi
	cmpl	$3, %eax
	je	.L1833
	cmpl	$2, %eax
	jne	.L1748
	movl	256(%rsp), %edx
	movl	%edx, %ecx
	andl	$1, %ecx
	je	.L1748
	testl	%edi, %edi
	je	.L1781
.L1751:
	movq	%rbp, %rcx
	movl	$1, %eax
	xorl	%r8d, %r8d
	jmp	.L1753
	.p2align 4,,10
	.p2align 3
.L1834:
	movl	(%rcx), %edx
.L1753:
	addq	%rdx, %rax
	addl	$1, %r8d
	addq	$4, %rcx
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpl	%edi, %r8d
	jb	.L1834
	testq	%rax, %rax
	je	.L1748
	movl	%edi, %eax
	addl	$1, %edi
.L1750:
	movl	%edi, 544(%rsp)
	movl	$1, 256(%rsp,%rax,4)
	jmp	.L1748
	.p2align 4,,10
	.p2align 3
.L1830:
	leal	0(%r13,%r13,8), %eax
	addl	%eax, %edi
.L1764:
	movl	%edi, %eax
	movl	$1, %edx
	movq	40(%rsp), %r15
	movl	$0, %ecx
	subl	%ebx, %eax
	cmpl	%edi, %ebx
	cmovnb	%edx, %eax
	testl	%ebx, %ebx
	leal	1(%rbx), %edx
	cmovne	%edx, %ecx
	movl	%r15d, %edx
	addl	%eax, %edx
	addl	%ecx, %edx
	cmpl	1000(%rsp), %edx
	ja	.L1731
	xorl	%edx, %edx
	testq	%r15, %r15
	je	.L1769
	movb	$45, (%rsi)
	movl	$1, %edx
.L1769:
	cmpl	%edi, %ebx
	jnb	.L1770
	testl	%eax, %eax
	je	.L1786
	addl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.L1772:
	movzbl	(%r14), %r8d
	movl	%edx, %ecx
	addl	$1, %edx
	addq	$1, %r14
	movb	%r8b, (%rsi,%rcx)
	cmpl	%eax, %edx
	jne	.L1772
.L1771:
	testl	%ebx, %ebx
	je	.L1728
.L1773:
	cmpl	%edi, %ebx
	movl	%edi, %r10d
	leal	1(%rax), %edx
	movl	%eax, %ecx
	cmovbe	%ebx, %r10d
	movb	$46, (%rsi,%rcx)
	subl	%r10d, %ebx
	je	.L1774
	leal	1(%rbx,%rax), %r8d
	movl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.L1775:
	movl	%eax, %ecx
	addl	$1, %eax
	movb	$48, (%rsi,%rcx)
	cmpl	%r8d, %eax
	jne	.L1775
	addl	%ebx, %edx
.L1774:
	subl	%r10d, %edi
	leal	(%r10,%rdx), %eax
	subl	%edx, %edi
	.p2align 4,,10
	.p2align 3
.L1776:
	leal	(%rdi,%rdx), %r8d
	movl	%edx, %ecx
	addl	$1, %edx
	movzbl	560(%rsp,%r8), %r8d
	movb	%r8b, (%rsi,%rcx)
	cmpl	%eax, %edx
	jne	.L1776
	jmp	.L1728
.L1827:
	movl	252(%rsp), %r8d
	movl	$47, %r13d
.L1758:
	movl	$1, %r9d
	leaq	53(%rsp), %r11
	movl	$3435973837, %r10d
	.p2align 4,,10
	.p2align 3
.L1761:
	movl	%r8d, %eax
	movl	%r8d, %edx
	movl	%r9d, %edi
	imulq	%r10, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %ecx
	addl	%ecx, %ecx
	subl	%ecx, %edx
	movl	%r8d, %ecx
	movl	%eax, %r8d
	addl	$48, %edx
	movb	%dl, (%r11,%r9)
	addq	$1, %r9
	cmpl	$9, %ecx
	ja	.L1761
	jmp	.L1760
.L1831:
	movq	%rax, 256(%rsp)
	shrq	$32, %rax
	movl	$-1074, %r11d
	cmpq	$1, %rax
	sbbl	%r9d, %r9d
	addl	$2, %r9d
	jmp	.L1735
.L1737:
	leal	1(%rdx), %eax
	cmpl	1000(%rsp), %eax
	ja	.L1731
	movb	$48, (%rsi,%rdx)
	jmp	.L1728
.L1770:
	movb	$48, (%rsi,%rdx)
	leal	1(%rdx), %eax
	jmp	.L1773
.L1833:
	testl	%edi, %edi
	je	.L1780
	movl	256(%rsp), %edx
	jmp	.L1751
.L1786:
	movl	%edx, %eax
	jmp	.L1771
.L1781:
	xorl	%eax, %eax
	movl	%ecx, %edi
	jmp	.L1750
.L1780:
	xorl	%eax, %eax
	movl	$1, %edi
	jmp	.L1750
.L1828:
	leal	-1(%r12), %eax
	movl	64(%rsp,%rax,4), %r8d
	movq	%rax, %r13
	jmp	.L1758
	.p2align 4
	.globl	hrdbf_fmt_harbour
	.def	hrdbf_fmt_harbour;	.scl	2;	.type	32;	.endef
hrdbf_fmt_harbour:
	cmpl	$32, %r9d
	ja	.L1836
	jmp	hrdbf_fmt_harbour.part.0
	.p2align 4,,10
	.p2align 3
.L1836:
	xorl	%eax, %eax
	ret
	.p2align 4
	.globl	hrdbf_write_char
	.def	hrdbf_write_char;	.scl	2;	.type	32;	.endef
hrdbf_write_char:
	cmpb	$67, 11(%rdx)
	movl	$3, %eax
	jne	.L1837
	movzwl	14(%rdx), %eax
	addq	%rax, %rcx
	movzbl	12(%rdx), %eax
	cmpq	%r9, %rax
	cmovbe	%rax, %r9
	testq	%r9, %r9
	je	.L1839
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1840:
	movzbl	(%r8,%rax), %r10d
	movb	%r10b, (%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %r9
	jne	.L1840
	movzbl	12(%rdx), %eax
.L1839:
	cmpq	%rax, %r9
	jnb	.L1842
	.p2align 4,,10
	.p2align 3
.L1841:
	movb	$32, (%rcx,%r9)
	movzbl	12(%rdx), %eax
	addq	$1, %r9
	cmpq	%r9, %rax
	ja	.L1841
.L1842:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1837:
	ret
	.p2align 4
	.globl	hrdbf_write_number_scaled
	.def	hrdbf_write_number_scaled;	.scl	2;	.type	32;	.endef
hrdbf_write_number_scaled:
	cmpb	$78, 11(%rdx)
	jne	.L1851
	jmp	hrdbf_write_number_scaled.part.0
	.p2align 4,,10
	.p2align 3
.L1851:
	movl	$3, %eax
	ret
	.p2align 4
	.globl	hrdbf_write_number_double
	.def	hrdbf_write_number_double;	.scl	2;	.type	32;	.endef
hrdbf_write_number_double:
	cmpb	$78, 11(%rdx)
	jne	.L1853
	jmp	hrdbf_write_number_double.part.0
	.p2align 4,,10
	.p2align 3
.L1853:
	movl	$3, %eax
	ret
	.p2align 4
	.globl	hrdbf_write_date
	.def	hrdbf_write_date;	.scl	2;	.type	32;	.endef
hrdbf_write_date:
	cmpb	$68, 11(%rdx)
	movl	$3, %r10d
	jne	.L1874
	movzwl	14(%rdx), %eax
	addq	%rax, %rcx
	testl	%r8d, %r8d
	je	.L1877
	movl	%r8d, %r9d
	movl	%r8d, %r11d
	imulq	$1374389535, %r9, %rdx
	shrq	$37, %rdx
	movl	%edx, %eax
	imulq	$1374389535, %rax, %rax
	shrq	$37, %rax
	imull	$100, %eax, %r10d
	movl	%edx, %eax
	imull	$100, %edx, %edx
	subl	%r10d, %eax
	movl	$5, %r10d
	subl	%edx, %r11d
	leal	-1(%rax), %edx
	cmpl	$11, %edx
	ja	.L1874
	cmpl	$9999, %r8d
	jbe	.L1874
	testl	%r11d, %r11d
	je	.L1874
	pushq	%rbx
	movl	$3518437209, %ebx
	imulq	%r9, %rbx
	shrq	$45, %rbx
	cmpl	$2, %eax
	je	.L1858
	movl	%eax, %r8d
	movl	$30, %edx
	andl	$-3, %r8d
	cmpl	$4, %r8d
	je	.L1860
	xorl	%edx, %edx
	cmpl	$9, %r8d
	setne	%dl
	addl	$30, %edx
.L1860:
	movl	$5, %r10d
	cmpl	%r11d, %edx
	jb	.L1854
	imulq	$1801439851, %r9, %r9
	movl	$3435973837, %r10d
	shrq	$54, %r9
	movl	%r9d, %edx
	imulq	%r10, %rdx
	shrq	$35, %rdx
	leal	(%rdx,%rdx,4), %edx
	addl	%edx, %edx
	subl	%edx, %r9d
	movl	%ebx, %edx
	imulq	$1374389535, %rdx, %r8
	addl	$48, %r9d
	movb	%r9b, (%rcx)
	imulq	%r10, %rdx
	shrq	$37, %r8
	movl	%r8d, %r9d
	shrq	$35, %rdx
	imulq	%r10, %r9
	shrq	$35, %r9
	leal	(%r9,%r9,4), %r9d
	addl	%r9d, %r9d
	subl	%r9d, %r8d
	addl	$48, %r8d
	movb	%r8b, 1(%rcx)
	movl	%edx, %r8d
	imulq	%r10, %r8
	shrq	$35, %r8
	leal	(%r8,%r8,4), %r9d
	movl	%edx, %r8d
	leal	(%rdx,%rdx,4), %edx
	addl	%edx, %edx
	addl	%r9d, %r9d
	subl	%edx, %ebx
	movl	%eax, %edx
	subl	%r9d, %r8d
	imulq	%r10, %rdx
	addl	$48, %r8d
	addl	$48, %ebx
	movb	%r8b, 2(%rcx)
	movb	%bl, 3(%rcx)
	shrq	$35, %rdx
	leal	48(%rdx), %r8d
	leal	(%rdx,%rdx,4), %edx
	addl	%edx, %edx
	movb	%r8b, 4(%rcx)
	subl	%edx, %eax
	addl	$48, %eax
	movb	%al, 5(%rcx)
	movl	%r11d, %eax
	imulq	%r10, %rax
	shrq	$35, %rax
	leal	48(%rax), %edx
	leal	(%rax,%rax,4), %eax
	addl	%eax, %eax
	movb	%dl, 6(%rcx)
	subl	%eax, %r11d
	xorl	%r10d, %r10d
	addl	$48, %r11d
	movb	%r11b, 7(%rcx)
.L1854:
	movl	%r10d, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L1877:
	leaq	8(%rcx), %rax
	.p2align 4,,10
	.p2align 3
.L1857:
	movb	$32, (%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rax
	jne	.L1857
	xorl	%r10d, %r10d
.L1874:
	movl	%r10d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1858:
	movl	$28, %edx
	testb	$3, %bl
	jne	.L1860
	imull	$-1030792151, %ebx, %r8d
	movl	$29, %edx
	movl	%r8d, %r10d
	rorl	$2, %r10d
	cmpl	$42949672, %r10d
	ja	.L1860
	rorl	$4, %r8d
	xorl	%edx, %edx
	cmpl	$10737419, %r8d
	setb	%dl
	addl	$28, %edx
	jmp	.L1860
	.p2align 4
	.globl	hrdbf_write_logical
	.def	hrdbf_write_logical;	.scl	2;	.type	32;	.endef
hrdbf_write_logical:
	cmpb	$76, 11(%rdx)
	movl	$3, %eax
	jne	.L1878
	cmpb	$1, %r8b
	movzwl	14(%rdx), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rcx,%rdx)
	xorl	%eax, %eax
.L1878:
	ret
	.p2align 4
	.globl	hrdbf_write_blank
	.def	hrdbf_write_blank;	.scl	2;	.type	32;	.endef
hrdbf_write_blank:
	movzbl	11(%rdx), %eax
	movzwl	14(%rdx), %r8d
	leal	-67(%rax), %r9d
	cmpb	$1, %r9b
	jbe	.L1890
	andl	$-3, %eax
	cmpb	$76, %al
	jne	.L1889
.L1890:
	movzbl	12(%rdx), %r9d
	testl	%r9d, %r9d
	je	.L1888
	leaq	1(%rcx,%r8), %rdx
	leaq	(%rcx,%r8), %rax
	leal	-1(%r9), %ecx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.L1887:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L1887
.L1888:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1889:
	movl	$3, %eax
	ret
	.p2align 4
	.globl	hrdbf_write_deleted
	.def	hrdbf_write_deleted;	.scl	2;	.type	32;	.endef
hrdbf_write_deleted:
	cmpb	$1, %dl
	sbbl	%eax, %eax
	andl	$-10, %eax
	addl	$42, %eax
	movb	%al, (%rcx)
	ret
	.p2align 4
	.globl	hrdbf_file_close
	.def	hrdbf_file_close;	.scl	2;	.type	32;	.endef
hrdbf_file_close:
	pushq	%r12
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$40, %rsp
	movq	$0, (%rcx)
	movq	$0, 8(%rcx)
	movl	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	movl	$16842752, 36(%rcx)
	movb	$0, 40(%rcx)
	movl	$0, 32960(%rcx)
	movq	32968(%rcx), %rcx
	testq	%rcx, %rcx
	je	.L1901
	movq	$0, 32968(%rbx)
	call	*__imp_CloseHandle(%rip)
	testl	%eax, %eax
	je	.L1908
.L1901:
	xorl	%r12d, %r12d
.L1900:
	movq	32944(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L1898
	xorl	%edx, %edx
	movl	$32768, %r8d
	call	*__imp_VirtualFree(%rip)
	testl	%eax, %eax
	je	.L1903
	movq	$0, 32944(%rbx)
	movq	$0, 32952(%rbx)
.L1898:
	addq	$40, %rsp
	movl	%r12d, %eax
	popq	%rbx
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L1908:
	movl	$7, %r12d
	jmp	.L1900
	.p2align 4,,10
	.p2align 3
.L1903:
	movl	$7, %r12d
	addq	$40, %rsp
	movl	%r12d, %eax
	popq	%rbx
	popq	%r12
	ret
	.p2align 4
	.def	hrdbf_file_open.part.0;	.scl	3;	.type	32;	.endef
hrdbf_file_open.part.0:
	pushq	%r13
	xorl	%eax, %eax
	pushq	%r12
	movq	%rcx, %r12
	movq	%rdx, %rcx
	leaq	32968(%r12), %r9
	leaq	32944(%r12), %rdx
	subq	$72, %rsp
	cmpl	$1, %r8d
	movb	$0, fsink(%rip)
	sete	%al
	movl	%r8d, 48(%rsp)
	leaq	32952(%r12), %r8
	movb	$0, 32976(%r12)
	movl	%eax, 32960(%r12)
	movl	$0, 40(%rsp)
	movq	$33, 32(%rsp)
	movl	$0, fsink_len(%rip)
	call	hrdbfw_snapshot
	testl	%eax, %eax
	je	.L1910
	movl	%eax, %r13d
	leaq	fsink(%rip), %rax
	leaq	32976(%r12), %rdx
	leaq	159(%rax), %r8
	jmp	.L1911
	.p2align 4,,10
	.p2align 3
.L1913:
	addq	$1, %rax
	movb	%cl, (%rdx)
	addq	$1, %rdx
	cmpq	%r8, %rax
	je	.L1912
.L1911:
	movzbl	(%rax), %ecx
	testb	%cl, %cl
	jne	.L1913
.L1912:
	movb	$0, (%rdx)
.L1915:
	movq	%r12, %rcx
	call	hrdbf_file_close
	testl	%eax, %eax
	cmovne	%eax, %r13d
	addq	$72, %rsp
	popq	%r12
	movl	%r13d, %eax
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L1910:
	movq	32944(%r12), %rdx
	movq	32952(%r12), %r8
	movq	%r12, %rcx
	call	hrdbf_open
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.L1915
	addq	$72, %rsp
	movl	%r13d, %eax
	popq	%r12
	popq	%r13
	ret
	.section .rdata,"dr"
.LC77:
	.ascii "\12\0"
	.text
	.p2align 4
	.def	hrdbfw_app_field_missing;	.scl	3;	.type	32;	.endef
hrdbfw_app_field_missing:
	pushq	%r12
	movq	%rcx, %r12
	movl	$-12, %ecx
	pushq	%rbp
	movq	%rdx, %rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$64, %rsp
	movq	__imp_GetStdHandle(%rip), %rdi
	call	*%rdi
	leaq	60(%rsp), %rsi
	movq	__imp_WriteFile(%rip), %rbx
	movl	$43, %r8d
	movq	%rsi, %r9
	leaq	hrdbf_app_pre_field(%rip), %rdx
	movq	%rax, %rcx
	movq	$0, 32(%rsp)
	call	*%rbx
	movl	$-12, %ecx
	call	*%rdi
	movq	%rsi, %r9
	movl	%ebp, %r8d
	movq	%r12, %rdx
	movq	$0, 32(%rsp)
	movq	%rax, %rcx
	call	*%rbx
	movl	$-12, %ecx
	call	*%rdi
	movq	%rsi, %r9
	movl	$1, %r8d
	leaq	.LC77(%rip), %rdx
	movq	$0, 32(%rsp)
	movq	%rax, %rcx
	call	*%rbx
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rbx
	imulq	$33848, %rax, %rax
	leaq	33136(%rbx,%rax), %rcx
	call	hrntx_file_close
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$33848, %rcx, %rcx
	addq	%rbx, %rcx
	call	hrdbf_file_close
	movl	$1, %ecx
	call	*__imp_ExitProcess(%rip)
	.section .rdata,"dr"
.LC78:
	.ascii "out of memory\0"
	.align 8
.LC79:
	.ascii "unsupported table version or header flags\0"
.LC80:
	.ascii "unsupported field type\0"
.LC81:
	.ascii "record content invalid\0"
.LC82:
	.ascii "I/O error\0"
	.align 8
.LC83:
	.ascii "size or field-count limit exceeded\0"
.LC84:
	.ascii "table format not supported\0"
	.align 8
.LC85:
	.ascii "hbc: DBF filename length outside supported range\12\0"
	.align 8
.LC86:
	.ascii "hbc: DBF filename contains NUL\12\0"
.LC87:
	.ascii "hbc: DBF index close failed\12\0"
	.align 8
.LC88:
	.ascii "hbc: DBF open mode outside supported range\12\0"
	.align 8
.LC89:
	.ascii "hbc: DBF alias longer than 63 characters\12\0"
	.align 8
.LC90:
	.ascii "hbc: DBF alias already in use by another open workarea\12\0"
.LC91:
	.ascii "hbc: DBF open rejected: \0"
	.align 8
.LC92:
	.ascii "hbc: DBF only 8 workareas are supported (USE NEW with all of them open)\12\0"
	.text
	.p2align 4
	.def	hrdbf_app_open_impl;	.scl	3;	.type	32;	.endef
hrdbf_app_open_impl:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movq	%r9, %rbp
	pushq	%rdi
	movq	%rcx, %rdi
	pushq	%rsi
	pushq	%rbx
	subq	$872, %rsp
	movq	984(%rsp), %r15
	movq	992(%rsp), %r14
	testq	%r8, %r8
	je	.L1922
	leaq	40+hrdbf_wa_tab(%rip), %rcx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L1924:
	cmpb	$0, (%rcx)
	je	.L1923
	addl	$1, %eax
	addq	$33848, %rcx
	cmpl	$8, %eax
	jne	.L1924
	leaq	.LC92(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L1923:
	movl	%eax, hrdbf_wa_cur(%rip)
.L1922:
	leaq	-1(%rdx), %rax
	cmpq	$258, %rax
	ja	.L2024
	xorl	%ebx, %ebx
	jmp	.L1926
	.p2align 4,,10
	.p2align 3
.L1978:
	movq	%rsi, %rbx
.L1926:
	movzbl	(%rdi,%rbx), %eax
	testb	%al, %al
	je	.L2025
	leaq	1(%rbx), %rsi
	movb	%al, 64(%rsp,%rbx)
	leaq	64(%rsp), %r12
	cmpq	%rsi, %rdx
	jne	.L1978
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %r13
	movb	$0, 64(%rsp,%rdx)
	imulq	$33848, %rax, %rax
	leaq	33136(%r13,%rax), %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L2026
	movl	hrdbf_wa_cur(%rip), %ecx
	xorl	%edx, %edx
	imulq	$33848, %rcx, %rax
	addq	%r13, %rax
	testq	%rbp, %rbp
	setne	%dl
	cmpq	$2, 976(%rsp)
	movq	$0, 33216(%rax)
	movq	$0, 33224(%rax)
	movl	$0, 33764(%rax)
	movb	$0, 33504(%rax)
	movl	%edx, 33232(%rax)
	ja	.L2027
	sete	%dl
	xorl	%r8d, %r8d
	movzbl	%dl, %edx
	movl	%edx, 33768(%rax)
	xorl	%eax, %eax
	jmp	.L1932
	.p2align 4,,10
	.p2align 3
.L1930:
	cmpq	%r9, %rbx
	je	.L2028
.L1932:
	movzbl	(%rdi,%rax), %edx
	movq	%rax, %r9
	addq	$1, %rax
	cmpb	$47, %dl
	je	.L1989
	cmpb	$92, %dl
	jne	.L1930
.L1989:
	movq	%rax, %r8
	cmpq	%r9, %rbx
	jne	.L1932
.L2028:
	cmpq	%rsi, %r8
	jnb	.L1933
	movq	%r8, %rax
	jmp	.L1935
	.p2align 4,,10
	.p2align 3
.L1979:
	movq	%rdx, %rax
.L1935:
	cmpb	$46, (%rdi,%rax)
	leaq	1(%rax), %rdx
	cmove	%rax, %rsi
	cmpq	%rbx, %rax
	jne	.L1979
	imulq	$33848, %rcx, %rax
	movq	%rsi, 33496(%r13,%rax)
	testq	%rsi, %rsi
	je	.L1936
.L1976:
	imulq	$33848, %rcx, %r9
	xorl	%edx, %edx
	addq	%r13, %r9
	jmp	.L1938
	.p2align 4,,10
	.p2align 3
.L2030:
	leal	-97(%rax), %r11d
	leal	-32(%rax), %r10d
	cmpb	$26, %r11b
	cmovb	%r10d, %eax
.L1937:
	movb	%al, 33236(%r9,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	jbe	.L2029
.L1938:
	movzbl	(%rdi,%rdx), %eax
	cmpb	$92, %al
	jne	.L2030
	movl	$47, %eax
	jmp	.L1937
	.p2align 4,,10
	.p2align 3
.L2029:
	testq	%r15, %r15
	je	.L2031
.L1939:
	xorl	%eax, %eax
	leaq	335(%rsp), %r9
	testq	%r14, %r14
	jne	.L1942
	jmp	.L1940
	.p2align 4,,10
	.p2align 3
.L1944:
	cmpq	$63, %rax
	je	.L1945
.L1942:
	movzbl	(%r15,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r8d
	cmpb	$26, %r10b
	cmovb	%r8d, %edx
	movb	%dl, (%r9,%rax)
	cmpq	%rax, %r14
	jne	.L1944
.L1940:
	leaq	hrdbf_wa_tab(%rip), %rdx
	xorl	%r8d, %r8d
	jmp	.L1952
	.p2align 4,,10
	.p2align 3
.L1948:
	addq	$1, %r8
	addq	$33848, %rdx
	cmpq	$8, %r8
	je	.L2032
.L1952:
	cmpq	%r8, %rcx
	je	.L1948
	cmpb	$0, 40(%rdx)
	je	.L1948
	cmpq	%r14, 33840(%rdx)
	jne	.L1948
	testq	%r14, %r14
	je	.L1949
	xorl	%eax, %eax
	leaq	336(%rsp), %r9
	jmp	.L1951
	.p2align 4,,10
	.p2align 3
.L2033:
	addq	$1, %rax
	cmpq	%rax, %r14
	je	.L1949
.L1951:
	movzbl	(%r9,%rax), %edi
	cmpb	%dil, 33772(%rdx,%rax)
	je	.L2033
	cmpq	%rax, %r14
	jne	.L1948
.L1949:
	leaq	.LC90(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2032:
	testq	%r14, %r14
	je	.L1957
	imulq	$33848, %rcx, %r8
	xorl	%eax, %eax
	leaq	336(%rsp), %r9
	addq	%r13, %r8
	.p2align 4,,10
	.p2align 3
.L1956:
	movzbl	(%r9,%rax), %edx
	movb	%dl, 33772(%r8,%rax)
	addq	$1, %rax
	cmpq	%rax, %r14
	jne	.L1956
.L1957:
	imulq	$33848, %rcx, %rcx
	movb	$0, fsink(%rip)
	leaq	0(%r13,%rcx), %r15
	movq	%r14, 33840(%r15)
	movq	%r15, %rcx
	movb	$0, 32976(%r15)
	call	hrdbf_file_close
	testl	%eax, %eax
	je	.L2034
.L1954:
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$33848, %rdx, %rdx
	cmpb	$0, 32976(%r13,%rdx)
	je	.L1959
	leaq	32976(%r13,%rdx), %r12
.L1960:
	cmpb	$0, (%r12)
	jne	.L1961
	leaq	.LC82(%rip), %r12
	cmpl	$7, %eax
	je	.L1961
	leaq	.LC78(%rip), %r12
	cmpl	$8, %eax
	je	.L1961
	leaq	.LC83(%rip), %r12
	cmpl	$4, %eax
	je	.L1961
	leaq	.LC79(%rip), %r12
	cmpl	$2, %eax
	je	.L1961
	leaq	.LC80(%rip), %r12
	cmpl	$3, %eax
	je	.L1961
	cmpl	$5, %eax
	leaq	.LC81(%rip), %r12
	leaq	.LC84(%rip), %rax
	cmovne	%rax, %r12
.L1961:
	leaq	.LC91(%rip), %rcx
	call	hrdbf_app_write
	movq	%r12, %rcx
	call	hrdbf_app_write
	leaq	.LC77(%rip), %rcx
	call	hrdbf_app_write
	call	hrdbf_app_exit
	.p2align 4,,10
	.p2align 3
.L2034:
	movl	976(%rsp), %r8d
	movq	%r12, %rdx
	movq	%r15, %rcx
	call	hrdbf_file_open.part.0
	testl	%eax, %eax
	jne	.L1954
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$33848, %rbx, %rax
	movl	33232(%r13,%rax), %edx
	testl	%edx, %edx
	je	.L1921
	leaq	4(%rsi), %rax
	cmpq	$259, %rax
	jbe	.L2035
.L1921:
	addq	$872, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L2031:
	cmpq	%rsi, %r8
	jnb	.L1981
	movq	%rsi, %r14
	xorl	%eax, %eax
	leaq	335(%rsp), %r9
	subq	%r8, %r14
	leaq	(%rdi,%r8), %r11
	jmp	.L1941
	.p2align 4,,10
	.p2align 3
.L1947:
	cmpq	$63, %rax
	je	.L1945
.L1941:
	movzbl	(%r11,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r8d
	cmpb	$26, %r10b
	cmovb	%r8d, %edx
	movb	%dl, (%r9,%rax)
	cmpq	%r14, %rax
	jne	.L1947
	jmp	.L1940
	.p2align 4,,10
	.p2align 3
.L1945:
	leaq	.LC89(%rip), %rcx
	call	hrdbf_app_fail
.L2035:
	movb	$46, 64(%rsp,%rsi)
	movzbl	64(%rsp), %eax
	movb	$99, 65(%rsp,%rsi)
	movb	$100, 66(%rsp,%rsi)
	movb	$120, 67(%rsp,%rsi)
	movb	$0, 68(%rsp,%rsi)
	testb	%al, %al
	je	.L1966
	cmpb	$92, %al
	je	.L2036
	cmpb	$47, %al
	je	.L1970
.L1969:
	leaq	336(%rsp), %r14
	movq	%r12, %rcx
	movq	%r14, %rdx
	call	hrdbfw_path.part.0
	testl	%eax, %eax
	je	.L1966
	movq	%r14, %rcx
	xorl	%r9d, %r9d
	movq	$0, 48(%rsp)
	movl	$1, %r8d
	movl	$128, 40(%rsp)
	movl	$-2147483648, %edx
	movl	$3, 32(%rsp)
	call	*__imp_CreateFileW(%rip)
	movq	%rax, %rcx
	cmpq	$-1, %rax
	je	.L2037
	call	*__imp_CloseHandle(%rip)
.L2023:
	movl	hrdbf_wa_cur(%rip), %ebx
.L1966:
	imulq	$33848, %rbx, %rbx
	leaq	0(%r13,%rbx), %rdi
	movl	33768(%rdi), %eax
	testl	%eax, %eax
	je	.L1973
	movl	$4, 33764(%rdi)
	jmp	.L1921
.L1936:
	testq	%r15, %r15
	jne	.L1939
.L1981:
	xorl	%r14d, %r14d
	jmp	.L1940
.L1933:
	imulq	$33848, %rcx, %rax
	movq	%rsi, 33496(%r13,%rax)
	jmp	.L1976
.L2037:
	call	*__imp_GetLastError(%rip)
	subl	$2, %eax
	cmpl	$1, %eax
	jbe	.L1921
	jmp	.L2023
	.p2align 4,,10
	.p2align 3
.L1970:
	cmpb	$47, 65(%rsp)
	jne	.L1969
	jmp	.L1966
.L1973:
	leaq	33136(%r13,%rbx), %r14
	movq	%r14, %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L1974
	movl	$1, %r9d
	movq	%rdi, %r8
	movq	%r12, %rdx
	movq	%r14, %rcx
	call	hrntx_file_open.part.0
	testl	%eax, %eax
	jne	.L1974
	movl	hrdbf_wa_cur(%rip), %eax
	addq	$5, %rsi
	imulq	$33848, %rax, %rax
	addq	%rax, %r13
	xorl	%eax, %eax
	movl	$1, 33764(%r13)
.L1975:
	movzbl	(%r12,%rax), %edx
	movb	%dl, 33504(%r13,%rax)
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.L1975
	jmp	.L1921
.L2036:
	cmpb	$92, 65(%rsp)
	jne	.L1969
	jmp	.L1966
.L1974:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	movl	$3, 33764(%r13,%rax)
	jmp	.L1921
.L2025:
	leaq	.LC86(%rip), %rcx
	call	hrdbf_app_fail
.L2026:
	leaq	.LC87(%rip), %rcx
	call	hrdbf_app_fail
.L1959:
	leaq	32778(%r13,%rdx), %r12
	jmp	.L1960
.L2024:
	leaq	.LC85(%rip), %rcx
	call	hrdbf_app_fail
.L2027:
	leaq	.LC88(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_file_open
	.def	hrdbf_file_open;	.scl	2;	.type	32;	.endef
hrdbf_file_open:
	pushq	%r13
	movq	%rdx, %r13
	pushq	%r12
	movq	%rcx, %r12
	pushq	%rbx
	movl	%r8d, %ebx
	subq	$32, %rsp
	movb	$0, 32976(%rcx)
	movb	$0, fsink(%rip)
	movq	$0, 8(%rcx)
	movq	$0, (%rcx)
	movl	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	movl	$16842752, 36(%rcx)
	movb	$0, 40(%rcx)
	movl	$0, 32960(%rcx)
	movq	32968(%rcx), %rcx
	testq	%rcx, %rcx
	je	.L2058
	movq	$0, 32968(%r12)
	call	*__imp_CloseHandle(%rip)
	movq	32944(%r12), %rcx
	testl	%eax, %eax
	jne	.L2042
	testq	%rcx, %rcx
	je	.L2038
	xorl	%edx, %edx
	movl	$32768, %r8d
	call	*__imp_VirtualFree(%rip)
	testl	%eax, %eax
	je	.L2038
	movq	$0, 32944(%r12)
	movl	$7, %eax
	movq	$0, 32952(%r12)
	addq	$32, %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L2042:
	testq	%rcx, %rcx
	je	.L2041
.L2040:
	xorl	%edx, %edx
	movl	$32768, %r8d
	call	*__imp_VirtualFree(%rip)
	testl	%eax, %eax
	jne	.L2056
.L2038:
	addq	$32, %rsp
	movl	$7, %eax
	popq	%rbx
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L2058:
	movq	32944(%r12), %rcx
	testq	%rcx, %rcx
	jne	.L2040
.L2041:
	addq	$32, %rsp
	movl	%ebx, %r8d
	movq	%r13, %rdx
	movq	%r12, %rcx
	popq	%rbx
	popq	%r12
	popq	%r13
	jmp	hrdbf_file_open.part.0
	.p2align 4,,10
	.p2align 3
.L2056:
	movq	$0, 32944(%r12)
	movq	$0, 32952(%r12)
	jmp	.L2041
	.p2align 4
	.globl	hrdbf_file_write_record
	.def	hrdbf_file_write_record;	.scl	2;	.type	32;	.endef
hrdbf_file_write_record:
	movl	32960(%rcx), %eax
	testl	%eax, %eax
	je	.L2063
	cmpq	$0, 32968(%rcx)
	je	.L2063
	cmpb	$0, 40(%rcx)
	je	.L2063
	testq	%rdx, %rdx
	je	.L2064
	movl	16(%rcx), %r8d
	movl	$1, %eax
	cmpq	%rdx, %r8
	jnb	.L2066
	ret
	.p2align 4,,10
	.p2align 3
.L2063:
	movl	$6, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2064:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2066:
	movzwl	34(%rcx), %r9d
	subq	$1, %rdx
	movzwl	32(%rcx), %eax
	movq	32944(%rcx), %r8
	imulq	%r9, %rdx
	addq	%rax, %rdx
	addq	%rdx, %r8
	jmp	write_at
	.p2align 4
	.globl	hrdbf_file_append
	.def	hrdbf_file_append;	.scl	2;	.type	32;	.endef
hrdbf_file_append:
	movl	32960(%rcx), %eax
	testl	%eax, %eax
	je	.L2067
	cmpq	$0, 32968(%rcx)
	je	.L2067
	cmpb	$0, 40(%rcx)
	je	.L2067
	jmp	hrdbf_file_append.part.0
	.p2align 4,,10
	.p2align 3
.L2067:
	movl	$6, %eax
	ret
	.p2align 4
	.globl	hrntx_close
	.def	hrntx_close;	.scl	2;	.type	32;	.endef
hrntx_close:
	movq	$0, (%rcx)
	movq	$0, 8(%rcx)
	movq	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	ret
	.p2align 4
	.globl	hrntx_seek
	.def	hrntx_seek;	.scl	2;	.type	32;	.endef
hrntx_seek:
	pushq	%r14
	pushq	%r12
	pushq	%rbp
	movl	%r9d, %ebp
	pushq	%rdi
	pushq	%rsi
	movq	%rcx, %rsi
	movq	%rdx, %rcx
	pushq	%rbx
	movzwl	28(%rsi), %edx
	movq	96(%rsp), %r12
	movl	24(%rsi), %r9d
	cmpq	%r8, %rdx
	movl	$0, (%r12)
	cmova	%r8, %rdx
	testl	%r9d, %r9d
	je	.L2074
	movq	(%rsi), %rdi
	movq	16(%rsi), %rbx
	xorl	%r11d, %r11d
	.p2align 4,,10
	.p2align 3
.L2079:
	movl	%r9d, %r10d
	subl	%r11d, %r10d
	shrl	%r10d
	leal	(%r10,%r11), %eax
	movl	4(%rbx,%rax,8), %r8d
	movq	%rax, %r10
	testq	%rdx, %rdx
	je	.L2092
	xorl	%eax, %eax
	addq	%rdi, %r8
	jmp	.L2078
	.p2align 4,,10
	.p2align 3
.L2076:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2092
.L2078:
	movzbl	(%rcx,%rax), %r14d
	cmpb	%r14b, (%r8,%rax)
	je	.L2076
	jnb	.L2092
	leal	1(%r10), %r11d
.L2075:
	cmpl	%r9d, %r11d
	jb	.L2079
	movl	24(%rsi), %r9d
	cmpl	%r11d, %r9d
	jbe	.L2083
	movl	%r11d, %eax
	leaq	(%rbx,%rax,8), %rax
.L2082:
	movl	4(%rax), %r8d
	testq	%rdx, %rdx
	je	.L2084
	xorl	%eax, %eax
	addq	%rdi, %r8
	jmp	.L2085
	.p2align 4,,10
	.p2align 3
.L2117:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2084
.L2085:
	movzbl	(%rcx,%rax), %r10d
	cmpb	%r10b, (%r8,%rax)
	je	.L2117
.L2083:
	testl	%ebp, %ebp
	je	.L2073
	movl	88(%rsp), %eax
	testl	%eax, %eax
	jne	.L2118
	movl	%r11d, %r9d
.L2073:
	popq	%rbx
	movl	%r9d, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L2092:
	movl	%r10d, %r9d
	jmp	.L2075
.L2084:
	movl	88(%rsp), %r8d
	movl	$1, (%r12)
	movl	%r11d, %r9d
	testl	%r8d, %r8d
	je	.L2073
	movl	24(%rsi), %r10d
	cmpl	%r11d, %r10d
	jbe	.L2086
	.p2align 4,,10
	.p2align 3
.L2091:
	movl	%r10d, %r9d
	subl	%r11d, %r9d
	shrl	%r9d
	leal	(%r9,%r11), %eax
	movl	4(%rbx,%rax,8), %r8d
	movq	%rax, %r9
	testq	%rdx, %rdx
	je	.L2087
	xorl	%eax, %eax
	addq	%rdi, %r8
	jmp	.L2090
	.p2align 4,,10
	.p2align 3
.L2088:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2087
.L2090:
	movzbl	(%rcx,%rax), %esi
	cmpb	%sil, (%r8,%rax)
	je	.L2088
	jb	.L2087
	movl	%r9d, %r10d
.L2089:
	cmpl	%r10d, %r11d
	jb	.L2091
.L2086:
	leal	-1(%r11), %r9d
	popq	%rbx
	popq	%rsi
	movl	%r9d, %eax
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L2087:
	leal	1(%r9), %r11d
	jmp	.L2089
.L2118:
	leal	-1(%r11), %eax
	testl	%r11d, %r11d
	popq	%rbx
	popq	%rsi
	cmovne	%eax, %r9d
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r14
	movl	%r9d, %eax
	ret
.L2074:
	movl	24(%rsi), %r9d
	testl	%r9d, %r9d
	je	.L2073
	movq	16(%rsi), %rbx
	movq	(%rsi), %rdi
	xorl	%r11d, %r11d
	movq	%rbx, %rax
	jmp	.L2082
	.p2align 4
	.globl	hrntx_build
	.def	hrntx_build;	.scl	2;	.type	32;	.endef
hrntx_build:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$144, %rsp
	movq	48(%rbp), %rsi
	testq	%rcx, %rcx
	je	.L2123
	movq	%rdx, %r11
	testq	%rdx, %rdx
	je	.L2123
	cmpb	$0, 40(%r9)
	je	.L2123
	movzwl	28(%r8), %edi
	movw	%di, 80(%rsp)
	testw	%di, %di
	je	.L2123
	testq	%rsi, %rsi
	je	.L2123
	movq	%rcx, %rbx
	movl	16(%r9), %ecx
	movq	%rcx, %rax
	movq	%rcx, 112(%rsp)
	salq	$4, %rax
	cmpq	56(%rbp), %rax
	ja	.L2123
	movzwl	18(%rdx), %edx
	movw	%dx, 86(%rsp)
	testw	%dx, %dx
	je	.L2123
	movzwl	%dx, %r15d
	movzwl	%di, %r10d
	leaq	8(%r10), %rdi
	movq	%r15, %rax
	leaq	4(%r15,%r15), %r12
	movq	%r15, 104(%rsp)
	imulq	%rdi, %rax
	addq	%r12, %rax
	cmpq	$1024, %rax
	ja	.L2123
	movq	%r15, %rdx
	movzwl	30(%r8), %eax
	addq	$1, %rdx
	movq	%rdx, 96(%rsp)
	cmpq	%r15, %rcx
	ja	.L2124
	testq	%rcx, %rcx
	je	.L2169
.L2125:
	salq	$4, %rax
	movzwl	32(%r9), %edx
	movzwl	34(%r9), %r13d
	movzwl	56(%rax,%r9), %eax
	addq	%rdx, %rax
	addq	(%r9), %rax
	movq	112(%rsp), %r9
	movq	%rsi, %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2127:
	leal	1(%rax), %r8d
	addq	$1, %rax
	movq	%rcx, 8(%rdx)
	addq	$16, %rdx
	movl	%r8d, -16(%rdx)
	addq	%r13, %rcx
	cmpq	%rax, %r9
	ja	.L2127
	cmpq	$1, 112(%rsp)
	jbe	.L2146
	movq	%r12, 120(%rsp)
	movq	112(%rsp), %r14
	leaq	16(%rsi), %r15
	movl	$1, %r13d
	movq	%rdi, 128(%rsp)
	.p2align 4,,10
	.p2align 3
.L2134:
	movl	(%r15), %r12d
	movq	8(%r15), %rcx
	movq	%r15, %r8
	.p2align 4,,10
	.p2align 3
.L2129:
	movl	-16(%r8), %r9d
	movq	-8(%r8), %rdx
	movq	%r8, %rdi
	xorl	%eax, %eax
	movl	%r9d, 136(%rsp)
	.p2align 4,,10
	.p2align 3
.L2133:
	movzbl	(%rdx,%rax), %r9d
	cmpb	%r9b, (%rcx,%rax)
	jne	.L2170
	addq	$1, %rax
	cmpq	%rax, %r10
	ja	.L2133
	movl	136(%rsp), %r9d
	cmpl	%r12d, %r9d
	jbe	.L2130
.L2132:
	movdqu	-16(%r8), %xmm0
	subq	$16, %r8
	movups	%xmm0, 16(%r8)
	cmpq	%rsi, %r8
	jne	.L2129
	movq	%rsi, %rdi
	.p2align 4,,10
	.p2align 3
.L2130:
	addq	$1, %r13
	movl	%r12d, (%rdi)
	addq	$16, %r15
	movq	%rcx, 8(%rdi)
	cmpq	%r13, %r14
	jne	.L2134
	movq	128(%rsp), %rdi
	movq	120(%rsp), %r12
.L2146:
	movq	112(%rsp), %rax
	movq	104(%rsp), %rcx
	xorl	%edx, %edx
	leaq	1(%rax,%rcx), %rax
	divq	96(%rsp)
	movq	%rax, 128(%rsp)
	cmpq	%rcx, %rax
	jbe	.L2126
	.p2align 4,,10
	.p2align 3
.L2123:
	xorl	%eax, %eax
.L2119:
	leaq	-56(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	ret
.L2124:
	movq	104(%rsp), %rcx
	movq	%rcx, %rdx
	imulq	%rcx, %rdx
	cmpq	112(%rsp), %rdx
	jnb	.L2125
	jmp	.L2123
.L2169:
	movq	$1, 128(%rsp)
.L2126:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2135:
	movzbl	(%r11,%rax), %edx
	movb	%dl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	$1024, %rax
	jne	.L2135
	movq	128(%rsp), %rax
	testq	%rax, %rax
	je	.L2136
	subq	$1, %rax
	movq	%rsi, 48(%rbp)
	leaq	1024(%rbx), %r15
	movq	%rax, 72(%rsp)
	movq	112(%rsp), %rax
	movq	%r15, %rcx
	movq	%r12, %r15
	movq	$0, 120(%rsp)
	movq	%rcx, %r12
	movq	%rax, 88(%rsp)
	movzwl	86(%rsp), %eax
	movq	$0, 136(%rsp)
	shrw	$8, %ax
	movq	%rbx, 16(%rbp)
	movw	%ax, 84(%rsp)
	movzwl	80(%rsp), %eax
	movl	%eax, 80(%rsp)
	movl	%eax, %ebx
.L2139:
	movq	72(%rsp), %rsi
	cmpq	%rsi, 136(%rsp)
	je	.L2171
	movzbl	86(%rsp), %eax
	movq	104(%rsp), %r13
	movb	%al, (%r12)
	movzbl	84(%rsp), %eax
	movb	%al, 1(%r12)
.L2138:
	movq	120(%rsp), %rax
	xorl	%r14d, %r14d
	salq	$4, %rax
	addq	48(%rbp), %rax
	movq	%rax, %rsi
	.p2align 4,,10
	.p2align 3
.L2141:
	movl	%ebx, 56(%rsp)
	movq	8(%rsi), %rax
	movq	%r14, %rdx
	movq	%rdi, %r9
	movq	%r15, %r8
	movq	%r12, %rcx
	addq	$1, %r14
	addq	$16, %rsi
	movq	%rax, 48(%rsp)
	movl	-16(%rsi), %eax
	movl	$0, 32(%rsp)
	movl	%eax, 40(%rsp)
	call	nxputslot
	cmpq	%r13, %r14
	jne	.L2141
.L2142:
	movl	%ebx, 56(%rsp)
	movq	%r13, %rdx
	movq	%r12, %rcx
	movq	%rdi, %r9
	movq	$0, 48(%rsp)
	movq	%r15, %r8
	addq	$1024, %r12
	movl	$0, 40(%rsp)
	movl	$0, 32(%rsp)
	call	nxputslot
	movq	96(%rsp), %rdx
	addq	%rdx, 120(%rsp)
	addq	$1, 136(%rsp)
	movq	136(%rsp), %rax
	subq	%rdx, 88(%rsp)
	cmpq	128(%rsp), %rax
	jne	.L2139
	movq	128(%rsp), %rax
	movq	16(%rbp), %rbx
	movq	%r15, %r12
	movq	48(%rbp), %rsi
	cmpq	$1, %rax
	je	.L2136
	leaq	1(%rax), %r13
	subl	$1, %eax
	movq	104(%rsp), %r14
	movl	$1, %r15d
	salq	$10, %r13
	leaq	(%rbx,%r13), %rcx
	movw	%ax, (%rcx)
	movq	%rcx, %rbx
	jmp	.L2143
.L2149:
	movq	%rax, %r15
.L2143:
	leaq	-1(%r15), %rdx
	cmpq	%r14, 112(%rsp)
	jbe	.L2123
	movl	80(%rsp), %ecx
	movq	%r14, %rax
	movq	%rdi, %r9
	salq	$4, %rax
	movl	%ecx, 56(%rsp)
	movq	8(%rsi,%rax), %r8
	movq	%rbx, %rcx
	movq	%r8, 48(%rsp)
	movl	(%rsi,%rax), %eax
	movq	%r12, %r8
	movl	%eax, 40(%rsp)
	movl	%r15d, %eax
	sall	$10, %eax
	movl	%eax, 32(%rsp)
	call	nxputslot
	leaq	1(%r15), %rax
	addq	96(%rsp), %r14
	cmpq	128(%rsp), %rax
	jne	.L2149
	movl	80(%rsp), %eax
	movq	%rbx, %rcx
	movq	%rdi, %r9
	movq	%r12, %r8
	movq	$0, 48(%rsp)
	movq	%r15, %rdx
	movq	16(%rbp), %rbx
	movl	%eax, 56(%rsp)
	movl	128(%rsp), %eax
	movl	$0, 40(%rsp)
	sall	$10, %eax
	movl	%eax, 32(%rsp)
	call	nxputslot
	movl	%r13d, %eax
	movb	$0, 4(%rbx)
	shrl	$8, %eax
	movb	%al, 5(%rbx)
	movl	%r13d, %eax
	shrl	$24, %r13d
	movb	%r13b, 7(%rbx)
	shrl	$16, %eax
	movb	%al, 6(%rbx)
	movl	$2, %eax
.L2144:
	addq	128(%rsp), %rax
	salq	$10, %rax
	jmp	.L2119
	.p2align 4,,10
	.p2align 3
.L2170:
	jb	.L2132
	jmp	.L2130
.L2171:
	movq	88(%rsp), %rsi
	cmpq	%rsi, 104(%rsp)
	jb	.L2123
	movl	%esi, %eax
	movb	%sil, (%r12)
	shrw	$8, %ax
	movb	%al, 1(%r12)
	testq	%rsi, %rsi
	jne	.L2148
	xorl	%r13d, %r13d
	jmp	.L2142
.L2148:
	movq	88(%rsp), %r13
	jmp	.L2138
.L2136:
	movl	$1024, 4(%rbx)
	movl	$1, %eax
	jmp	.L2144
	.p2align 4
	.globl	hrcdx_build
	.def	hrcdx_build;	.scl	2;	.type	32;	.endef
hrcdx_build:
	testq	%rcx, %rcx
	je	.L2261
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	movq	%rdx, %rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$496, %rsp
	testq	%rdx, %rdx
	je	.L2177
	cmpb	$0, 40(%r9)
	movq	%r9, %r14
	je	.L2177
	movzwl	28(%r8), %r13d
	testw	%r13w, %r13w
	je	.L2177
	cmpq	$0, 48(%rbp)
	je	.L2177
	movl	16(%r9), %esi
	movq	%rsi, %rax
	movq	%rsi, %r12
	salq	$4, %rax
	cmpq	56(%rbp), %rax
	ja	.L2177
	movl	(%rdx), %eax
	cmpl	$1023, %eax
	jbe	.L2177
	testl	$511, %eax
	jne	.L2177
	movq	%rcx, %rbx
	movq	8(%r9), %rcx
	leaq	-512(%rcx), %rdx
	cmpq	%rdx, %rax
	ja	.L2177
	leaq	(%rdi,%rax), %r15
	cmpw	$3, (%r15)
	jne	.L2177
	cmpw	$1, 2(%rdi,%rax)
	jne	.L2177
	movzwl	30(%r8), %eax
	leaq	208(%rsp), %r10
	movl	$10, %edx
	movq	%r15, %rcx
	movq	%r10, %r8
	movq	%r10, 168(%rsp)
	movw	%ax, 176(%rsp)
	movq	$512, 200(%rsp)
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L2177
	leaq	196(%rsp), %rax
	xorl	%r8d, %r8d
	movl	$10, %r9d
	movq	%r15, %rcx
	movq	%rax, 48(%rsp)
	leaq	200(%rsp), %rax
	movq	168(%rsp), %r10
	movq	%rax, 40(%rsp)
	leaq	240(%rsp), %rax
	movq	%rax, 32(%rsp)
	movq	%r10, %rdx
	call	cxkey
	testl	%eax, %eax
	jne	.L2177
	movl	196(%rsp), %eax
	movl	%eax, 152(%rsp)
	cmpl	$1023, %eax
	jbe	.L2177
	testl	$511, %eax
	jne	.L2177
	movl	%eax, %ecx
	movq	8(%r14), %rax
	movq	%rcx, 144(%rsp)
	subq	$512, %rax
	cmpq	%rax, %rcx
	ja	.L2177
	movl	$1, %eax
	testq	%rsi, %rsi
	movl	$1, %r8d
	cmove	%eax, %r12d
	movl	%eax, %ecx
	jmp	.L2180
	.p2align 4,,10
	.p2align 3
.L2182:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.L2181
.L2180:
	movl	%r8d, %edx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%edx, %r12d
	ja	.L2182
.L2181:
	movzwl	%r13w, %r8d
	movl	$16, %edx
	movl	%ecx, %eax
	cmpl	$16, %ecx
	movl	%r8d, 88(%rsp)
	cmovb	%edx, %eax
	movl	$3, %r9d
	movl	$1, %edx
.L2218:
	movl	$1, %r11d
	jmp	.L2183
	.p2align 4,,10
	.p2align 3
.L2185:
	addl	$1, %r11d
	cmpl	$32, %r11d
	je	.L2184
.L2183:
	movl	%r11d, %ecx
	movl	%edx, %r15d
	sall	%cl, %r15d
	movl	%r15d, %ecx
	subl	$1, %ecx
	cmpl	%ecx, %r8d
	ja	.L2185
	leal	0(,%r9,4), %ecx
	subl	%r11d, %ecx
	addl	%ecx, %ecx
	cmpl	$32, %ecx
	ja	.L2184
	cmpl	%ecx, %eax
	ja	.L2184
	movl	%edx, %r10d
	sall	%cl, %r10d
	subl	$1, %r10d
	cmpl	16(%r14), %r10d
	jnb	.L2264
.L2184:
	cmpl	$6, %r9d
	je	.L2177
	addl	$1, %r9d
	jmp	.L2218
	.p2align 4,,10
	.p2align 3
.L2177:
	xorl	%eax, %eax
.L2172:
	leaq	-56(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L2261:
	xorl	%eax, %eax
	ret
.L2264:
	movzwl	%r13w, %r10d
	movl	%r9d, %eax
	movl	%ecx, 140(%rsp)
	leaq	8(%r10), %r15
	leaq	(%r10,%rax), %rcx
	movq	%rax, 112(%rsp)
	movl	%r9d, 136(%rsp)
	movq	%r15, 104(%rsp)
	cmpq	$488, %rcx
	ja	.L2177
	cmpq	$500, %r15
	ja	.L2177
	movl	$488, %eax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, 168(%rsp)
	testq	%rsi, %rsi
	je	.L2220
	movq	%rax, %rcx
	xorl	%edx, %edx
	leaq	-1(%rsi,%rax), %rax
	divq	%rcx
	xorl	%edx, %edx
	movq	%rax, %r12
	movl	$500, %eax
	divq	%r15
	cmpq	%r12, %rax
	jb	.L2177
.L2186:
	movzwl	176(%rsp), %eax
	movq	48(%rbp), %r8
	xorl	%ecx, %ecx
	addq	$2, %rax
	salq	$4, %rax
	leaq	(%r14,%rax), %r9
	jmp	.L2187
.L2188:
	leal	1(%rcx), %eax
	movzwl	24(%r9), %edx
	addq	$16, %r8
	movl	%eax, -16(%r8)
	movzwl	32(%r14), %eax
	addq	%rdx, %rax
	movzwl	34(%r14), %edx
	imulq	%rcx, %rdx
	addq	$1, %rcx
	addq	%rdx, %rax
	addq	(%r14), %rax
	movq	%rax, -8(%r8)
.L2187:
	cmpq	%rsi, %rcx
	jb	.L2188
	movl	$16, %r15d
	movl	$1, %r14d
.L2189:
	cmpq	%rsi, %r14
	jnb	.L2265
	movq	48(%rbp), %rax
	movq	%r15, %r8
	movl	(%rax,%r15), %r9d
	movq	8(%rax,%r15), %rdx
.L2190:
	movq	48(%rbp), %rax
	movq	%r8, 176(%rsp)
	movl	-16(%rax,%r8), %eax
	movl	%eax, 160(%rsp)
	movq	48(%rbp), %rax
	movq	-8(%rax,%r8), %rcx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2194:
	movzbl	(%rcx,%rax), %r8d
	cmpb	%r8b, (%rdx,%rax)
	jne	.L2266
	addq	$1, %rax
	cmpq	%rax, %r10
	ja	.L2194
	xorl	%eax, %eax
	movq	176(%rsp), %r8
	cmpl	160(%rsp), %r9d
	setb	%al
.L2196:
	testl	%eax, %eax
	je	.L2191
	movq	48(%rbp), %rax
	movdqu	-16(%rax,%r8), %xmm0
	movups	%xmm0, 176(%rsp)
	movups	%xmm0, (%rax,%r8)
	subq	$16, %r8
	jne	.L2190
.L2191:
	addq	48(%rbp), %r8
	addq	$1, %r14
	addq	$16, %r15
	movl	%r9d, (%r8)
	movq	%rdx, 8(%r8)
	jmp	.L2189
.L2220:
	movl	$1, %r12d
	jmp	.L2186
.L2266:
	sbbl	%eax, %eax
	movq	176(%rsp), %r8
	shrl	$31, %eax
	jmp	.L2196
.L2265:
	movq	144(%rsp), %rcx
	xorl	%eax, %eax
	addq	$1024, %rcx
	movq	%rcx, 160(%rsp)
.L2198:
	movzbl	(%rdi,%rax), %edx
	movb	%dl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rax, 160(%rsp)
	ja	.L2198
	movl	$1, %eax
	movq	%rsi, 120(%rsp)
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
	movzbl	140(%rsp), %ecx
	addl	136(%rsp), %r13d
	movq	%rbx, 16(%rbp)
	movw	%r13w, 86(%rsp)
	salq	%cl, %rax
	movl	%r11d, 176(%rsp)
	subl	$1, %eax
	movzbl	%ah, %ecx
	movl	%eax, %edx
	movb	%al, 102(%rsp)
	shrl	$24, %eax
	movl	%ecx, 96(%rsp)
	movl	%r11d, %ecx
	shrl	$16, %edx
	movq	112(%rsp), %r11
	movl	%eax, 92(%rsp)
	movl	$1, %eax
	sall	%cl, %eax
	movb	%dl, 101(%rsp)
	movq	%r14, %rdx
	subl	$1, %eax
	movb	%al, 103(%rsp)
	movl	152(%rsp), %eax
	addl	$1536, %eax
	movl	%eax, 156(%rsp)
	movq	160(%rsp), %rax
	leaq	(%rbx,%rax), %r8
	leaq	-1(%r12), %rax
	movq	%rax, 128(%rsp)
	movl	$512, %eax
	subq	%r10, %rax
	movq	%rax, 72(%rsp)
.L2199:
	cmpq	%r15, %r12
	je	.L2267
	cmpq	%r15, 128(%rsp)
	je	.L2222
	movq	168(%rsp), %rax
	leaq	(%rax,%rdx), %rsi
	movq	%rsi, %r14
.L2200:
	movq	%r14, %rcx
	movl	176(%rsp), %ebx
	movq	%r8, %rax
	leaq	512(%r8), %rdi
	subq	%rdx, %rcx
	.p2align 4,,10
	.p2align 3
.L2201:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdi
	jne	.L2201
	movl	%ecx, %eax
	movl	%ebx, 176(%rsp)
	shrw	$8, %ax
	testq	%r15, %r15
	jne	.L2227
	cmpq	$1, %r12
	jne	.L2227
	movb	$3, (%r8)
	movb	$0, 1(%r8)
	movb	%cl, 2(%r8)
	movb	$-1, 4(%r8)
	movb	$-1, 5(%r8)
	movb	$-1, 6(%r8)
	movb	$-1, 7(%r8)
	movb	%al, 3(%r8)
	orl	$-1, %eax
.L2205:
	movl	%eax, %r9d
	movzbl	%ah, %ebx
	movb	%al, 8(%r8)
	shrl	$24, %eax
	shrl	$16, %r9d
	movb	%al, 11(%r8)
	movl	$488, %eax
	movb	%r9b, 10(%r8)
	movzwl	86(%rsp), %r9d
	movb	%bl, 9(%r8)
	imull	%ecx, %r9d
	subl	%r9d, %eax
	movb	%al, 12(%r8)
	shrw	$8, %ax
	movb	%al, 13(%r8)
	movzbl	102(%rsp), %eax
	movb	%al, 14(%r8)
	movzbl	96(%rsp), %eax
	movb	%al, 15(%r8)
	movzbl	101(%rsp), %eax
	movb	%al, 16(%r8)
	movzbl	92(%rsp), %eax
	movb	%al, 17(%r8)
	movzbl	103(%rsp), %eax
	movb	%al, 18(%r8)
	movb	%al, 19(%r8)
	movzbl	140(%rsp), %eax
	movb	%al, 20(%r8)
	movl	176(%rsp), %eax
	movb	%al, 21(%r8)
	movb	%al, 22(%r8)
	movzbl	136(%rsp), %eax
	movb	%al, 23(%r8)
	testq	%rcx, %rcx
	je	.L2210
	movq	72(%rsp), %rax
	salq	$4, %rdx
	movl	176(%rsp), %ebx
	addq	48(%rbp), %rdx
	leaq	(%rax,%r8), %r13
	movq	%r14, %rax
	movq	%rdx, %r9
	salq	$4, %rax
	addq	48(%rbp), %rax
	movq	%rax, %r14
.L2209:
	movq	%r9, 176(%rsp)
	movl	(%r9), %eax
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.L2207:
	leal	0(,%rdx,8), %ecx
	movq	%rax, %r9
	shrq	%cl, %r9
	movb	%r9b, 24(%r8,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %r11
	jne	.L2207
	movq	176(%rsp), %r9
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2208:
	movq	8(%r9), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, 0(%r13,%rax)
	addq	$1, %rax
	cmpq	%rax, %r10
	jne	.L2208
	addq	$16, %r9
	subq	%r10, %r13
	addq	%rdx, %r8
	cmpq	%r9, %r14
	jne	.L2209
	movl	%ebx, 176(%rsp)
.L2210:
	addq	$1, %r15
	movq	%rsi, %rdx
	movq	%rdi, %r8
	addl	$512, 156(%rsp)
	jmp	.L2199
.L2227:
	movb	$2, (%r8)
	movb	$0, 1(%r8)
	movb	%cl, 2(%r8)
	movb	%al, 3(%r8)
	testq	%r15, %r15
	je	.L2223
	movl	156(%rsp), %eax
	subl	$1024, %eax
.L2204:
	movl	%eax, %r9d
	movzbl	%ah, %ebx
	movb	%al, 4(%r8)
	shrl	$24, %eax
	shrl	$16, %r9d
	movb	%al, 7(%r8)
	cmpq	%r15, 128(%rsp)
	movl	$-1, %eax
	movb	%bl, 5(%r8)
	cmovne	156(%rsp), %eax
	movb	%r9b, 6(%r8)
	jmp	.L2205
.L2222:
	movq	168(%rsp), %rax
	movq	120(%rsp), %r14
	leaq	(%rax,%rdx), %rsi
	jmp	.L2200
.L2267:
	movq	160(%rsp), %rcx
	movq	120(%rsp), %rsi
	movq	16(%rbp), %rbx
	movq	%rcx, %r13
	cmpq	$1, %r12
	jbe	.L2212
	movq	%r12, %rax
	salq	$9, %rax
	movq	%rax, %r13
	addq	%rcx, %r13
	leaq	(%rbx,%r13), %rdx
	leaq	512(%rdx), %rcx
	movq	%rdx, %rax
.L2213:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L2213
	movl	152(%rsp), %eax
	movb	%r12b, 2(%rdx)
	addq	%rdx, %r10
	xorl	%edi, %edi
	movw	$1, (%rdx)
	xorl	%r14d, %r14d
	leaq	-1(%r12), %r11
	movq	%rdx, %r9
	movq	$-256, 3(%rdx)
	movq	168(%rsp), %r15
	addl	$1024, %eax
	movb	$-1, 11(%rdx)
.L2216:
	cmpq	%rdi, %r11
	movq	%r15, %rcx
	movq	48(%rbp), %rdx
	movl	%eax, 176(%rsp)
	cmove	%rsi, %rcx
	salq	$4, %rcx
	leaq	-16(%rdx,%rcx), %r8
	movq	%r9, %rdx
	xorl	%ecx, %ecx
	addq	%r14, %r9
.L2215:
	movq	8(%r8), %rax
	movzbl	(%rax,%rcx), %eax
	movb	%al, 12(%r9,%rcx)
	addq	$1, %rcx
	cmpl	%ecx, 88(%rsp)
	ja	.L2215
	movl	(%r8), %ecx
	movl	176(%rsp), %eax
	movq	%rdx, %r9
	addq	$1, %rdi
	addq	168(%rsp), %r15
	movl	%ecx, %r8d
	movb	%cl, 15(%r10)
	movzbl	%ch, %edx
	shrl	$24, %r8d
	movb	%al, 19(%r10)
	movb	%r8b, 12(%r10)
	movl	%ecx, %r8d
	movl	%eax, %ecx
	shrl	$24, %ecx
	shrl	$16, %r8d
	movb	%dl, 14(%r10)
	movb	%cl, 16(%r10)
	movl	%eax, %ecx
	shrl	$16, %ecx
	movb	%r8b, 13(%r10)
	movb	%cl, 17(%r10)
	movzbl	%ah, %ecx
	addl	$512, %eax
	movb	%cl, 18(%r10)
	movq	104(%rsp), %rcx
	addq	%rcx, %r10
	addq	%rcx, %r14
	cmpq	%rdi, %r12
	jne	.L2216
.L2212:
	movq	144(%rsp), %rax
	movl	%r13d, (%rbx,%rax)
	xorl	%eax, %eax
	cmpq	$1, %r12
	seta	%al
	addq	%r12, %rax
	salq	$9, %rax
	addq	160(%rsp), %rax
	jmp	.L2172
.L2223:
	orl	$-1, %eax
	jmp	.L2204
	.p2align 4
	.def	hrntx_file_rebuild;	.scl	3;	.type	32;	.endef
hrntx_file_rebuild:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	movq	%rdx, %r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$400, %rsp
	movq	(%rcx), %rdx
	testq	%rdx, %rdx
	je	.L2289
	movq	%rcx, %rsi
	movl	16(%r14), %ecx
	movl	76(%rsi), %r8d
	movq	%rcx, %rdi
	leaq	0(,%rcx,8), %rbx
	movq	%rbx, 88(%rsp)
	salq	$4, %rdi
	testl	%r8d, %r8d
	je	.L2270
	movq	48(%rsi), %rax
	movq	32(%rsi), %rdx
	movq	$512, 104(%rsp)
	cmpq	$2047, %rax
	jbe	.L2316
	testl	$511, %eax
	jne	.L2316
	movl	(%rdx), %ecx
	cmpl	$1023, %ecx
	jbe	.L2316
	testl	$511, %ecx
	jne	.L2316
	subq	$512, %rax
	cmpq	%rax, %rcx
	jbe	.L2319
	.p2align 4,,10
	.p2align 3
.L2316:
	movl	$1, %ebx
.L2268:
	leaq	-56(%rbp), %rsp
	movl	%ebx, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L2270:
	movzwl	18(%rdx), %edx
	testl	%ecx, %ecx
	jne	.L2279
	movl	$4, %ebx
	testw	%dx, %dx
	je	.L2268
	movq	$1, 80(%rsp)
	movl	$2048, %edx
.L2280:
	leaq	7(%rcx), %rbx
	movq	__imp_VirtualAlloc(%rip), %r13
	movl	$4, %r9d
	xorl	%ecx, %ecx
	movl	$12288, %r8d
	shrq	$3, %rbx
	call	*%r13
	movq	%rax, %r12
	testq	%rax, %rax
	je	.L2315
	leaq	(%rdi,%rbx), %r15
	addq	80(%rsp), %r15
	movl	$4, %r9d
	xorl	%ecx, %ecx
	movl	$12288, %r8d
	movq	%r15, %rdx
	call	*%r13
	movq	%rax, %r13
	testq	%rax, %rax
	je	.L2320
	movq	%rdi, 40(%rsp)
	movq	%r14, %r9
	movq	%rsi, %r8
	movq	%r12, %rcx
	movq	%rax, 32(%rsp)
	movq	(%rsi), %rdx
	call	hrntx_build
	movq	%rax, %rdi
	testq	%rax, %rax
	je	.L2318
	movq	88(%rsp), %rax
	addq	80(%rsp), %rbx
	movq	%r14, %r9
	movq	%rdi, %r8
	movq	%rbx, 56(%rsp)
	leaq	144(%rsp), %rcx
	movq	%r12, %rdx
	addq	%r13, %rax
	movq	%r13, 32(%rsp)
	movq	%rax, 48(%rsp)
	movl	16(%r14), %eax
	movq	$0, 144(%rsp)
	movq	%rax, 40(%rsp)
	movq	$0, 152(%rsp)
	movq	$0, 160(%rsp)
	movq	$0, 168(%rsp)
	call	hrntx_open
	movl	%eax, %ebx
	testl	%eax, %eax
	jne	.L2318
	movq	64(%rsi), %rcx
	testq	%rcx, %rcx
	je	.L2286
	movq	$0, 64(%rsi)
	call	*__imp_CloseHandle(%rip)
.L2286:
	movq	32(%rsi), %rcx
	testq	%rcx, %rcx
	je	.L2287
	movl	$32768, %r8d
	xorl	%edx, %edx
	call	*__imp_VirtualFree(%rip)
.L2287:
	movq	40(%rsi), %rcx
	testq	%rcx, %rcx
	je	.L2288
	movl	$32768, %r8d
	xorl	%edx, %edx
	call	*__imp_VirtualFree(%rip)
.L2288:
	movdqu	144(%rsp), %xmm0
	movq	%r12, 32(%rsi)
	movdqu	160(%rsp), %xmm1
	movq	%rdi, 48(%rsi)
	movq	%r13, 40(%rsi)
	movq	%r15, 56(%rsi)
	movl	$1, 72(%rsi)
	movups	%xmm0, (%rsi)
	movups	%xmm1, 16(%rsi)
	jmp	.L2268
	.p2align 4,,10
	.p2align 3
.L2279:
	movzwl	%dx, %r8d
	leal	-1(%rcx,%rdx), %eax
	xorl	%edx, %edx
	movl	$4, %ebx
	divq	%r8
	cmpq	%r8, %rax
	ja	.L2268
	cmpq	$1, %rax
	jbe	.L2281
	leaq	2(%rax), %rdx
	addq	$9, %rax
	shrq	$3, %rax
	salq	$10, %rdx
	movq	%rax, 80(%rsp)
	jmp	.L2280
	.p2align 4,,10
	.p2align 3
.L2318:
	movq	__imp_VirtualFree(%rip), %rbx
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r12, %rcx
	call	*%rbx
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r13, %rcx
	call	*%rbx
	movl	$1, %ebx
	jmp	.L2268
	.p2align 4,,10
	.p2align 3
.L2289:
	movl	$6, %ebx
	jmp	.L2268
.L2321:
	movq	%r15, %rcx
	call	hrdbfw_release.isra.0
	.p2align 4,,10
	.p2align 3
.L2315:
	movl	$8, %ebx
	jmp	.L2268
	.p2align 4,,10
	.p2align 3
.L2319:
	leaq	(%rdx,%rcx), %r13
	leaq	112(%rsp), %r15
	movl	$10, %edx
	movq	%r15, %r8
	movq	%r13, %rcx
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L2316
	leaq	100(%rsp), %rax
	xorl	%r8d, %r8d
	movq	%r15, %rdx
	movq	%r13, %rcx
	movq	%rax, 48(%rsp)
	leaq	144(%rsp), %r12
	leaq	104(%rsp), %rax
	movl	$10, %r9d
	movq	%rax, 40(%rsp)
	movq	%r12, 32(%rsp)
	call	cxkey
	testl	%eax, %eax
	jne	.L2316
	movl	100(%rsp), %ecx
	movq	%rcx, %rax
	cmpl	$1023, %ecx
	jbe	.L2316
	testl	$511, %eax
	jne	.L2316
	movq	48(%rsi), %rax
	subq	$1024, %rax
	cmpq	%rcx, %rax
	jb	.L2316
	movzwl	28(%rsi), %r8d
	movl	$500, %eax
	xorl	%edx, %edx
	movq	__imp_VirtualAlloc(%rip), %r13
	movl	$4, %r9d
	addq	$8, %r8
	divq	%r8
	movl	$12288, %r8d
	addq	$2, %rax
	salq	$9, %rax
	leaq	1024(%rcx,%rax), %rdx
	movl	16(%r14), %eax
	xorl	%ecx, %ecx
	movq	%rdx, %rbx
	addq	$7, %rax
	shrq	$9, %rbx
	shrq	$3, %rax
	addq	$7, %rbx
	movq	%rax, 80(%rsp)
	shrq	$3, %rbx
	call	*%r13
	movq	%rax, %r15
	testq	%rax, %rax
	je	.L2315
	movq	80(%rsp), %rax
	movl	$4, %r9d
	movl	$12288, %r8d
	xorl	%ecx, %ecx
	addq	%rdi, %rax
	addq	%rbx, %rax
	movq	%rax, 72(%rsp)
	movq	%rax, %rdx
	call	*%r13
	movq	%rax, %r13
	testq	%rax, %rax
	je	.L2321
	movq	32(%rsi), %rdx
	movq	%rdi, 40(%rsp)
	movq	%r14, %r9
	movq	%rsi, %r8
	movq	%rax, 32(%rsp)
	movq	%r15, %rcx
	call	hrcdx_build
	movq	%rax, %rdi
	testq	%rax, %rax
	je	.L2317
	movq	88(%rsp), %rax
	addq	80(%rsp), %rbx
	movq	%r14, %r9
	movq	%rdi, %r8
	movq	%rbx, 56(%rsp)
	movq	%r15, %rdx
	movq	%r12, %rcx
	addq	%r13, %rax
	movq	%r13, 32(%rsp)
	movq	%rax, 48(%rsp)
	movl	16(%r14), %eax
	movq	$0, 144(%rsp)
	movq	%rax, 40(%rsp)
	movq	$0, 152(%rsp)
	movq	$0, 160(%rsp)
	movq	$0, 168(%rsp)
	call	hrcdx_open
	movl	%eax, %ebx
	testl	%eax, %eax
	jne	.L2317
	movq	64(%rsi), %rcx
	testq	%rcx, %rcx
	je	.L2276
	movq	$0, 64(%rsi)
	call	*__imp_CloseHandle(%rip)
.L2276:
	movq	32(%rsi), %rcx
	testq	%rcx, %rcx
	je	.L2277
	call	hrdbfw_release.isra.0
.L2277:
	movq	40(%rsi), %rcx
	testq	%rcx, %rcx
	je	.L2278
	call	hrdbfw_release.isra.0
.L2278:
	movq	72(%rsp), %rax
	movq	%r15, 32(%rsi)
	movdqu	144(%rsp), %xmm2
	movq	%rdi, 48(%rsi)
	movdqu	160(%rsp), %xmm3
	movq	%r13, 40(%rsi)
	movq	%rax, 56(%rsi)
	movl	$1, 72(%rsi)
	movups	%xmm2, (%rsi)
	movups	%xmm3, 16(%rsi)
	jmp	.L2268
	.p2align 4,,10
	.p2align 3
.L2320:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r12, %rcx
	movl	$8, %ebx
	call	*__imp_VirtualFree(%rip)
	jmp	.L2268
	.p2align 4,,10
	.p2align 3
.L2281:
	movq	$1, 80(%rsp)
	leaq	1(%rax), %rdx
	salq	$10, %rdx
	jmp	.L2280
.L2317:
	movq	%r15, %rcx
	call	hrdbfw_release.isra.0
	movq	%r13, %rcx
	call	hrdbfw_release.isra.0
	jmp	.L2316
	.section .rdata,"dr"
	.align 8
.LC93:
	.ascii "hbc: DBF NTX index rebuild failed\12\0"
	.text
	.p2align 4
	.def	hrdbf_app_rebuild_index;	.scl	3;	.type	32;	.endef
hrdbf_app_rebuild_index:
	pushq	%rsi
	leaq	hrdbf_wa_tab(%rip), %rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	leaq	(%rsi,%rax), %rbx
	cmpq	$0, 33136(%rbx)
	je	.L2322
	leaq	33136(%rsi,%rax), %rcx
	movq	%rbx, %rdx
	call	hrntx_file_rebuild
	testl	%eax, %eax
	jne	.L2333
	movl	hrdbf_wa_cur(%rip), %r10d
	movl	33160(%rbx), %ecx
	imulq	$33848, %r10, %rax
	addq	%rsi, %rax
	movq	%rcx, 33216(%rax)
	movq	24(%rax), %r8
	testq	%rcx, %rcx
	je	.L2325
	movq	33152(%rbx), %r9
	xorl	%eax, %eax
	jmp	.L2327
	.p2align 4,,10
	.p2align 3
.L2326:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.L2325
.L2327:
	movl	(%r9,%rax,8), %edx
	cmpq	%r8, %rdx
	jne	.L2326
	imulq	$33848, %r10, %r10
	movq	%rax, 33216(%rsi,%r10)
.L2325:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.L2322:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
.L2333:
	leaq	.LC93(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.LC94:
	.ascii "hbc: DBF index flush failed\12\0"
.LC95:
	.ascii "hbc: DBF/NTX close failed\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_close
	.def	hrdbfw_app_close;	.scl	2;	.type	32;	.endef
hrdbfw_app_close:
	pushq	%rsi
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	leaq	(%rbx,%rax), %rdx
	leaq	33136(%rbx,%rax), %rcx
	movl	33208(%rdx), %r8d
	testl	%r8d, %r8d
	je	.L2335
	cmpq	$0, 33168(%rdx)
	je	.L2335
	cmpq	$0, 33184(%rdx)
	jne	.L2339
.L2335:
	call	hrntx_file_close
	movl	hrdbf_wa_cur(%rip), %ecx
	movl	%eax, %esi
	imulq	$33848, %rcx, %rcx
	addq	%rbx, %rcx
	call	hrdbf_file_close
	movl	%eax, %r8d
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	addq	%rbx, %rax
	orl	%r8d, %esi
	movq	$0, 33216(%rax)
	movq	$0, 33224(%rax)
	movq	$0, 33764(%rax)
	movb	$0, 33504(%rax)
	movq	$0, 33840(%rax)
	jne	.L2340
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
	.p2align 3
.L2339:
	leaq	33504(%rbx,%rax), %rdx
	call	hrntx_file_flush.part.0
	testl	%eax, %eax
	jne	.L2336
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	leaq	33136(%rbx,%rax), %rcx
	jmp	.L2335
.L2336:
	leaq	.LC94(%rip), %rcx
	call	hrdbf_app_fail
.L2340:
	leaq	.LC95(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_app_close_all
	.def	hrdbf_app_close_all;	.scl	2;	.type	32;	.endef
hrdbf_app_close_all:
	pushq	%rbx
	xorl	%ebx, %ebx
	subq	$32, %rsp
	.p2align 4,,10
	.p2align 3
.L2342:
	movl	%ebx, hrdbf_wa_cur(%rip)
	addl	$1, %ebx
	call	hrdbfw_app_close
	cmpl	$8, %ebx
	jne	.L2342
	movl	$0, hrdbf_wa_cur(%rip)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4
	.globl	hrdbf_app_alias_stage
	.def	hrdbf_app_alias_stage;	.scl	2;	.type	32;	.endef
hrdbf_app_alias_stage:
	cmpq	$63, %rdx
	ja	.L2346
	movq	%rcx, %r8
	xorl	%eax, %eax
	leaq	hrdbf_app_stage(%rip), %r9
	movq	%rdx, %rcx
	testq	%rdx, %rdx
	je	.L2348
	.p2align 4,,10
	.p2align 3
.L2347:
	movzbl	(%r8,%rax), %edx
	movb	%dl, (%r9,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.L2347
.L2348:
	movq	%rcx, hrdbf_app_stage_len(%rip)
	movl	$1, hrdbf_app_stage_set(%rip)
	ret
.L2346:
	subq	$40, %rsp
	leaq	.LC89(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_open
	.def	hrdbfw_app_open;	.scl	2;	.type	32;	.endef
hrdbfw_app_open:
	subq	$72, %rsp
	movl	hrdbf_app_stage_set(%rip), %eax
	movl	$0, %r10d
	movl	$0, hrdbf_app_stage_set(%rip)
	testl	%eax, %eax
	leaq	hrdbf_app_stage(%rip), %rax
	cmove	%r10, %rax
	movq	hrdbf_app_stage_len(%rip), %r10
	movq	$0, hrdbf_app_stage_len(%rip)
	movq	%rax, 40(%rsp)
	movq	112(%rsp), %rax
	movq	%r10, 48(%rsp)
	movq	%rax, 32(%rsp)
	call	hrdbf_app_open_impl
	addq	$72, %rsp
	ret
	.section .rdata,"dr"
	.align 8
.LC96:
	.ascii "hbc: DBF SELECT outside the 8 supported workareas\12\0"
	.align 8
.LC97:
	.ascii "hbc: DBF SELECT 0 with all 8 supported workareas open\12\0"
	.text
	.p2align 4
	.globl	hrdbf_app_select
	.def	hrdbf_app_select;	.scl	2;	.type	32;	.endef
hrdbf_app_select:
	subq	$40, %rsp
	testq	%rcx, %rcx
	jne	.L2359
	leaq	40+hrdbf_wa_tab(%rip), %rdx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2361:
	cmpb	$0, (%rdx)
	je	.L2360
	addl	$1, %eax
	addq	$33848, %rdx
	cmpl	$8, %eax
	jne	.L2361
	leaq	.LC97(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2359:
	leaq	-1(%rcx), %rax
	cmpq	$7, %rax
	ja	.L2368
	subl	$1, %ecx
	movl	%ecx, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L2360:
	movl	%eax, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	ret
.L2368:
	leaq	.LC96(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_app_alias_area
	.def	hrdbf_app_alias_area;	.scl	2;	.type	32;	.endef
hrdbf_app_alias_area:
	pushq	%rbx
	movq	%rdx, %r11
	movq	%rcx, %rbx
	xorl	%r10d, %r10d
	leaq	hrdbf_wa_tab(%rip), %rcx
	jmp	.L2375
	.p2align 4,,10
	.p2align 3
.L2370:
	addl	$1, %r10d
	addq	$33848, %rcx
	cmpl	$8, %r10d
	je	.L2383
.L2375:
	cmpb	$0, 40(%rcx)
	je	.L2370
	cmpq	%r11, 33840(%rcx)
	jne	.L2370
	testq	%r11, %r11
	je	.L2371
	xorl	%edx, %edx
	jmp	.L2374
	.p2align 4,,10
	.p2align 3
.L2384:
	addq	$1, %rdx
	cmpq	%rdx, %r11
	je	.L2371
.L2374:
	movzbl	(%rbx,%rdx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	cmpb	%al, 33772(%rdx,%rcx)
	je	.L2384
	cmpq	%r11, %rdx
	jne	.L2370
.L2371:
	leal	1(%r10), %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L2383:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.section .rdata,"dr"
	.align 8
.LC98:
	.ascii "hbc: DBF SELECT: alias is not open\12\0"
	.text
	.p2align 4
	.globl	hrdbf_app_select_alias
	.def	hrdbf_app_select_alias;	.scl	2;	.type	32;	.endef
hrdbf_app_select_alias:
	subq	$40, %rsp
	call	hrdbf_app_alias_area
	testq	%rax, %rax
	je	.L2388
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	ret
.L2388:
	leaq	.LC98(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_app_alias_enter
	.def	hrdbf_app_alias_enter;	.scl	2;	.type	32;	.endef
hrdbf_app_alias_enter:
	subq	$40, %rsp
	call	hrdbf_app_alias_area
	testq	%rax, %rax
	je	.L2389
	movl	hrdbf_wa_cur(%rip), %edx
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	leaq	1(%rdx), %rax
.L2389:
	addq	$40, %rsp
	ret
	.p2align 4
	.globl	hrdbf_app_selected
	.def	hrdbf_app_selected;	.scl	2;	.type	32;	.endef
hrdbf_app_selected:
	movl	hrdbf_wa_cur(%rip), %eax
	addq	$1, %rax
	ret
	.p2align 4
	.globl	hrdbf_app_used
	.def	hrdbf_app_used;	.scl	2;	.type	32;	.endef
hrdbf_app_used:
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rdx
	imulq	$33848, %rax, %rax
	cmpb	$0, 40(%rdx,%rax)
	setne	%al
	movzbl	%al, %eax
	ret
	.section .rdata,"dr"
.LC99:
	.ascii "\0"
	.align 8
.LC100:
	.ascii "hbc: DBF alias string allocation failed\12\0"
	.text
	.p2align 4
	.globl	hrdbf_app_alias
	.def	hrdbf_app_alias;	.scl	2;	.type	32;	.endef
hrdbf_app_alias:
	pushq	%r12
	movq	%rdx, %rax
	movq	%rcx, %r12
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %edx
	testq	%rax, %rax
	jne	.L2398
	movl	%edx, %eax
	leaq	hrdbf_wa_tab(%rip), %rdx
	leaq	.LC99(%rip), %rcx
	imulq	$33848, %rax, %rax
	addq	%rdx, %rax
	xorl	%edx, %edx
	cmpb	$0, 40(%rax)
	jne	.L2405
.L2400:
	call	*%r8
	testq	%rax, %rax
	je	.L2406
	movq	%rax, 8(%r12)
	movq	%r12, %rax
	movq	$4, (%r12)
	addq	$32, %rsp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L2398:
	subq	$1, %rax
	xorl	%edx, %edx
	leaq	.LC99(%rip), %rcx
	cmpq	$7, %rax
	ja	.L2400
	imulq	$33848, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	leaq	.LC99(%rip), %rcx
	addq	%rdx, %rax
	xorl	%edx, %edx
	cmpb	$0, 40(%rax)
	je	.L2400
.L2405:
	movq	33840(%rax), %rdx
	leaq	33772(%rax), %rcx
	jmp	.L2400
.L2406:
	leaq	.LC100(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_top
	.def	hrdbfw_app_top;	.scl	2;	.type	32;	.endef
hrdbfw_app_top:
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33848, %rdx, %r10
	addq	%rax, %r10
	cmpb	$0, 40(%r10)
	je	.L2413
	cmpq	$0, 33136(%r10)
	movl	$0, 33224(%r10)
	je	.L2409
	movl	33228(%r10), %ecx
	testl	%ecx, %ecx
	jne	.L2410
.L2409:
	imulq	$33848, %rdx, %rdx
	addq	%rdx, %rax
	movl	16(%rax), %edx
	movq	$1, 24(%rax)
	testl	%edx, %edx
	sete	%dl
	movb	%dl, 39(%rax)
	movb	%dl, 38(%rax)
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L2410:
	movq	$0, 33216(%r10)
	call	hrdbf_app_order_sync
	movl	33160(%r10), %eax
	testl	%eax, %eax
	sete	38(%r10)
	addq	$40, %rsp
	ret
.L2413:
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_bottom
	.def	hrdbfw_app_bottom;	.scl	2;	.type	32;	.endef
hrdbfw_app_bottom:
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33848, %rdx, %r10
	addq	%rax, %r10
	cmpb	$0, 40(%r10)
	je	.L2422
	cmpq	$0, 33136(%r10)
	movl	$0, 33224(%r10)
	je	.L2416
	movl	33228(%r10), %ecx
	testl	%ecx, %ecx
	je	.L2416
	movl	33160(%r10), %edx
	testl	%edx, %edx
	leal	-1(%rdx), %eax
	movl	$0, %edx
	cmove	%rdx, %rax
	movq	%rax, 33216(%r10)
	call	hrdbf_app_order_sync
	movl	33160(%r10), %eax
	testl	%eax, %eax
	sete	38(%r10)
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L2416:
	imulq	$33848, %rdx, %rdx
	movl	$1, %ecx
	addq	%rdx, %rax
	movl	16(%rax), %edx
	testl	%edx, %edx
	cmove	%ecx, %edx
	movl	%edx, %ecx
	sete	%dl
	movq	%rcx, 24(%rax)
	movb	%dl, 39(%rax)
	movb	%dl, 38(%rax)
	addq	$40, %rsp
	ret
.L2422:
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_skip
	.def	hrdbfw_app_skip;	.scl	2;	.type	32;	.endef
hrdbfw_app_skip:
	movl	hrdbf_wa_cur(%rip), %r8d
	movq	%rcx, %rdx
	leaq	hrdbf_wa_tab(%rip), %rcx
	imulq	$33848, %r8, %rax
	addq	%rcx, %rax
	cmpb	$0, 40(%rax)
	je	.L2435
	cmpq	$0, 33136(%rax)
	movl	$0, 33224(%rax)
	je	.L2425
	movl	33228(%rax), %r9d
	testl	%r9d, %r9d
	je	.L2425
	testq	%rdx, %rdx
	je	.L2423
	movb	$0, 38(%rax)
	jle	.L2428
	movl	33160(%rax), %ecx
	movq	33216(%rax), %r8
	movq	%rcx, %r9
	subq	33216(%rax), %r9
	addq	%rdx, %r8
	cmpq	%rdx, %r9
	cmovnb	%r8, %rcx
	movq	%rcx, 33216(%rax)
.L2430:
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.L2423:
	ret
	.p2align 4,,10
	.p2align 3
.L2425:
	imulq	$33848, %r8, %r8
	addq	%r8, %rcx
	jmp	hrdbf_skip
	.p2align 4,,10
	.p2align 3
.L2428:
	movq	%rdx, %r8
	movq	33216(%rax), %rcx
	negq	%r8
	cmpq	%r8, %rcx
	jnb	.L2431
	movq	$0, 33216(%rax)
	movb	$1, 38(%rax)
	jmp	.L2430
	.p2align 4,,10
	.p2align 3
.L2431:
	addq	%rdx, %rcx
	movq	%rcx, 33216(%rax)
	jmp	.L2430
.L2435:
	subq	$40, %rsp
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC101:
	.ascii "hbc: CDX direct character key field width must be <=240\12\0"
	.align 8
.LC102:
	.ascii "hbc: DBF index read-only open rejected (subset, format, DBF mismatch, size or I/O)\12\0"
	.align 8
.LC103:
	.ascii "hbc: DBF index filename length outside supported range\12\0"
	.align 8
.LC104:
	.ascii "hbc: DBF index filename contains NUL\12\0"
	.align 8
.LC105:
	.ascii "hbc: structural CDX on a readonly=.F. open is outside this increment (index maintenance)\12\0"
	.align 8
.LC106:
	.ascii "hbc: structural CDX present but not admitted (one tag, subset, size or format)\12\0"
	.align 8
.LC107:
	.ascii "hbc: structural CDX on a shared=.T. open is outside this increment (index lock protocol)\12\0"
	.align 8
.LC108:
	.ascii "hbc: DBF index on a shared=.T. open is outside this increment (index lock protocol)\12\0"
	.align 8
.LC109:
	.ascii "hbc: DBF index only one index is supported\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_order_add
	.def	hrdbfw_app_order_add;	.scl	2;	.type	32;	.endef
hrdbfw_app_order_add:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	leaq	hrdbf_wa_tab(%rip), %rdi
	pushq	%rsi
	pushq	%rbx
	subq	$312, %rsp
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$33848, %r10, %rax
	cmpb	$0, 40(%rdi,%rax)
	je	.L2495
	leaq	-1(%rdx), %rax
	movq	%rdx, %rbx
	cmpq	$254, %rax
	ja	.L2496
	movq	%rcx, %r8
	xorl	%eax, %eax
	xorl	%ecx, %ecx
	jmp	.L2438
	.p2align 4,,10
	.p2align 3
.L2440:
	cmpq	%rbx, %rax
	je	.L2497
.L2438:
	movzbl	(%r8,%rax), %edx
	testb	%dl, %dl
	je	.L2498
	movb	%dl, 32(%rsp,%rax)
	leaq	32(%rsp), %rsi
	addq	$1, %rax
	cmpb	$47, %dl
	je	.L2471
	cmpb	$92, %dl
	jne	.L2440
.L2471:
	movq	%rax, %rcx
	cmpq	%rbx, %rax
	jne	.L2438
.L2497:
	movq	%rbx, %rax
	xorl	%edx, %edx
	cmpq	%rbx, %rcx
	jnb	.L2442
	movl	$1, %r9d
	.p2align 4,,10
	.p2align 3
.L2444:
	cmpb	$46, (%r8,%rcx)
	cmove	%rcx, %rax
	cmove	%r9d, %edx
	addq	$1, %rcx
	cmpq	%rcx, %rbx
	jne	.L2444
.L2442:
	imulq	$33848, %r10, %rbp
	addq	%rdi, %rbp
	movl	33232(%rbp), %r12d
	testl	%r12d, %r12d
	jne	.L2499
.L2445:
	imulq	$33848, %r10, %rax
	addq	%rdi, %rax
	movl	33768(%rax), %ecx
	testl	%ecx, %ecx
	jne	.L2500
	cmpq	$0, 33136(%rax)
	jne	.L2501
	testl	%edx, %edx
	je	.L2502
.L2455:
	imulq	$33848, %r10, %r10
	movb	$0, 32(%rsp,%rbx)
	leaq	33136(%rdi,%r10), %r13
	leaq	(%rdi,%r10), %rbp
	movq	%r13, %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L2457
	movl	%r12d, %r9d
	movq	%rbp, %r8
	movq	%rsi, %rdx
	movq	%r13, %rcx
	call	hrntx_file_open.part.0
	testl	%eax, %eax
	jne	.L2457
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$33848, %r8, %rdx
	addq	%rdi, %rdx
	movl	33232(%rdx), %eax
	testl	%eax, %eax
	je	.L2503
	movb	$0, 33504(%rdx)
.L2463:
	imulq	$33848, %r8, %r8
	movl	$1, 33228(%rdi,%r8)
	call	hrdbfw_app_top
.L2492:
	addq	$312, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L2499:
	cmpq	%rax, 33496(%rbp)
	jne	.L2445
	testq	%rax, %rax
	je	.L2446
	movl	$1, %r9d
	xorl	%r11d, %r11d
	xorl	%r15d, %r15d
	jmp	.L2449
	.p2align 4,,10
	.p2align 3
.L2505:
	leal	-97(%rcx), %r14d
	leal	-32(%rcx), %r13d
	cmpb	$26, %r14b
	cmovb	%r13d, %ecx
.L2447:
	cmpb	%cl, 33236(%rbp,%r11)
	cmovne	%r15d, %r9d
	addq	$1, %r11
	cmpq	%rax, %r11
	je	.L2504
.L2449:
	movzbl	(%r8,%r11), %ecx
	cmpb	$92, %cl
	jne	.L2505
	movl	$47, %ecx
	jmp	.L2447
	.p2align 4,,10
	.p2align 3
.L2503:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2462:
	movzbl	(%rsi,%rax), %ecx
	movb	%cl, 33504(%rdx,%rax)
	movq	%rax, %rcx
	addq	$1, %rax
	cmpq	%rcx, %rbx
	jne	.L2462
	jmp	.L2463
	.p2align 4,,10
	.p2align 3
.L2502:
	cmpl	$1, %r12d
	movb	$46, 32(%rsp,%rbx)
	sbbl	%edx, %edx
	andl	$11, %edx
	addl	$99, %edx
	cmpl	$1, %r12d
	sbbl	%eax, %eax
	movb	%dl, 33(%rsp,%rbx)
	leaq	3(%rbx), %rdx
	andl	$16, %eax
	addl	$100, %eax
	movb	%al, 34(%rsp,%rbx)
	addq	$4, %rbx
	movb	$120, 32(%rsp,%rdx)
	jmp	.L2455
.L2504:
	testl	%r9d, %r9d
	je	.L2445
.L2446:
	imulq	$33848, %r10, %rcx
	addq	%rdi, %rcx
	movl	33764(%rcx), %eax
	cmpl	$1, %eax
	je	.L2506
	cmpl	$2, %eax
	je	.L2507
	cmpl	$3, %eax
	je	.L2508
	cmpl	$4, %eax
	jne	.L2445
	leaq	.LC107(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2506:
	movl	$1, 33228(%rcx)
	call	hrdbfw_app_top
	jmp	.L2492
.L2498:
	leaq	.LC104(%rip), %rcx
	call	hrdbf_app_fail
.L2496:
	leaq	.LC103(%rip), %rcx
	call	hrdbf_app_fail
.L2508:
	leaq	.LC106(%rip), %rcx
	call	hrdbf_app_fail
.L2507:
	leaq	.LC105(%rip), %rcx
	call	hrdbf_app_fail
.L2495:
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
.L2501:
	leaq	.LC109(%rip), %rcx
	call	hrdbf_app_fail
.L2500:
	leaq	.LC108(%rip), %rcx
	call	hrdbf_app_fail
.L2457:
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$33848, %rdx, %rdx
	cmpl	$0, 33232(%rdi,%rdx)
	je	.L2472
	leaq	.LC101(%rip), %rcx
	cmpl	$3, %eax
	je	.L2459
.L2472:
	leaq	.LC102(%rip), %rcx
.L2459:
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_order_clear
	.def	hrdbfw_app_order_clear;	.scl	2;	.type	32;	.endef
hrdbfw_app_order_clear:
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	leaq	(%rbx,%rax), %rdx
	cmpb	$0, 40(%rdx)
	je	.L2515
	movl	33208(%rdx), %r8d
	leaq	33136(%rbx,%rax), %rcx
	testl	%r8d, %r8d
	je	.L2511
	cmpq	$0, 33168(%rdx)
	je	.L2511
	cmpq	$0, 33184(%rdx)
	jne	.L2516
.L2511:
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L2517
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	addq	%rax, %rbx
	movl	$0, 33228(%rbx)
	movq	$0, 33216(%rbx)
	movb	$0, 33504(%rbx)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L2516:
	leaq	33504(%rbx,%rax), %rdx
	call	hrntx_file_flush.part.0
	testl	%eax, %eax
	jne	.L2512
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	leaq	33136(%rbx,%rax), %rcx
	jmp	.L2511
.L2512:
	leaq	.LC94(%rip), %rcx
	call	hrdbf_app_fail
.L2515:
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
.L2517:
	leaq	.LC87(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_app_set_found
	.def	hrdbf_app_set_found;	.scl	2;	.type	32;	.endef
hrdbf_app_set_found:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L2523
	xorl	%edx, %edx
	testq	%rcx, %rcx
	setne	%dl
	movl	%edx, 33224(%rax)
	ret
.L2523:
	subq	$40, %rsp
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_found
	.def	hrdbfw_app_found;	.scl	2;	.type	32;	.endef
hrdbfw_app_found:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L2529
	movl	33224(%rax), %eax
	ret
.L2529:
	subq	$40, %rsp
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC110:
	.ascii "hbc: DBF index seek requires an open index\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_seek
	.def	hrdbfw_app_seek;	.scl	2;	.type	32;	.endef
hrdbfw_app_seek:
	pushq	%rdi
	leaq	hrdbf_wa_tab(%rip), %rdi
	pushq	%rsi
	pushq	%rbx
	subq	$64, %rsp
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$33848, %rsi, %rbx
	leaq	33136(%rdi,%rbx), %r10
	addq	%rdi, %rbx
	cmpb	$0, 40(%rbx)
	je	.L2537
	cmpq	$0, 33136(%rbx)
	je	.L2532
	movl	33228(%rbx), %r11d
	testl	%r11d, %r11d
	je	.L2532
	movq	%r9, %rax
	xorl	%r9d, %r9d
	testq	%r8, %r8
	setne	%r9b
	testq	%rax, %rax
	leaq	60(%rsp), %r8
	setne	%al
	movq	%r8, 40(%rsp)
	movq	%rdx, %r8
	movq	%rcx, %rdx
	movzbl	%al, %eax
	movq	%r10, %rcx
	movl	%eax, 32(%rsp)
	call	hrntx_seek
	movl	%eax, %eax
	movq	%rax, 33216(%rbx)
	movl	60(%rsp), %eax
	movl	%eax, 33224(%rbx)
	call	hrdbf_app_order_sync
	movl	33232(%rbx), %ecx
	xorl	%edx, %edx
	testl	%ecx, %ecx
	jne	.L2534
	movl	33160(%rbx), %eax
	testl	%eax, %eax
	sete	%dl
.L2534:
	imulq	$33848, %rsi, %rax
	movb	%dl, 38(%rdi,%rax)
	movslq	60(%rsp), %rax
	addq	$64, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
.L2532:
	leaq	.LC110(%rip), %rcx
	call	hrdbf_app_fail
.L2537:
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC111:
	.ascii "hbc: DBF index seek expects a character key value\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_seek_dyn
	.def	hrdbfw_app_seek_dyn;	.scl	2;	.type	32;	.endef
hrdbfw_app_seek_dyn:
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	leaq	hrdbf_wa_tab(%rip), %rsi
	pushq	%rbx
	subq	$344, %rsp
	movl	hrdbf_wa_cur(%rip), %r11d
	imulq	$33848, %r11, %r10
	addq	%rsi, %r10
	cmpb	$0, 40(%r10)
	je	.L2578
	cmpq	$0, 33136(%r10)
	je	.L2540
	movl	33228(%r10), %ebx
	testl	%ebx, %ebx
	je	.L2540
	movq	%rcx, %rdi
	movq	%rdx, %rcx
	movq	%r8, %rbx
	movzbl	%dil, %eax
	leal	-2(%rax), %edx
	andl	$-3, %edx
	je	.L2579
	testl	%eax, %eax
	je	.L2555
	cmpl	$9, %eax
	je	.L2555
	cmpl	$5, %eax
	je	.L2580
	cmpl	$12, %eax
	je	.L2581
	movl	33160(%r10), %eax
	movl	$0, 33224(%r10)
	movq	%rax, 33216(%r10)
	call	hrdbf_app_order_sync
	movl	33232(%r10), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	je	.L2582
.L2558:
	imulq	$33848, %r11, %r11
	movb	%al, 38(%rsi,%r11)
	addq	$344, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L2579:
	testq	%rcx, %rcx
	je	.L2583
	movq	-8(%rcx), %rdx
	addq	$344, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	jmp	hrdbfw_app_seek
	.p2align 4,,10
	.p2align 3
.L2581:
	movl	%edi, %eax
	pxor	%xmm0, %xmm0
	movzbl	%ah, %edx
	cvtsi2sdq	%rcx, %xmm0
	leal	-1(%rdx), %eax
	testl	%edx, %edx
	je	.L2553
	movsd	.LC0(%rip), %xmm1
	.p2align 4,,10
	.p2align 3
.L2554:
	divsd	%xmm1, %xmm0
	subl	$1, %eax
	jnb	.L2554
.L2553:
	comisd	.LC112(%rip), %xmm0
	movabsq	$9223372036854775807, %rcx
	ja	.L2555
.L2577:
	movsd	.LC113(%rip), %xmm1
	addq	$1, %rcx
	comisd	%xmm0, %xmm1
	jbe	.L2584
.L2555:
	imulq	$33848, %r11, %r11
	leaq	48(%rsp), %r12
	movq	%r9, 40(%rsp)
	movq	%r12, %r8
	movzwl	33164(%rsi,%r11), %edx
	call	hrdbf_app_pad_ll
	movq	40(%rsp), %r9
	movq	%rbx, %r8
	movq	%r12, %rcx
	movq	%rax, %rdx
	call	hrdbfw_app_seek
	addq	$344, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L2582:
	movl	33160(%r10), %eax
	testl	%eax, %eax
	sete	%al
	jmp	.L2558
	.p2align 4,,10
	.p2align 3
.L2580:
	testq	%rdi, %rdi
	js	.L2585
.L2548:
	movq	%rcx, %xmm0
	comisd	.LC112(%rip), %xmm0
	movabsq	$9223372036854775807, %rcx
	ja	.L2555
	jmp	.L2577
	.p2align 4,,10
	.p2align 3
.L2584:
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.L2586
	addsd	.LC114(%rip), %xmm0
	cvttsd2siq	%xmm0, %rcx
	jmp	.L2555
	.p2align 4,,10
	.p2align 3
.L2585:
	movq	(%rcx), %rcx
	jmp	.L2548
	.p2align 4,,10
	.p2align 3
.L2586:
	subsd	.LC114(%rip), %xmm0
	cvttsd2siq	%xmm0, %rcx
	jmp	.L2555
.L2540:
	leaq	.LC110(%rip), %rcx
	call	hrdbf_app_fail
.L2578:
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
.L2583:
	leaq	.LC111(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_recno
	.def	hrdbfw_app_recno;	.scl	2;	.type	32;	.endef
hrdbfw_app_recno:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L2592
	movq	24(%rax), %rax
	ret
.L2592:
	subq	$40, %rsp
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_lastrec
	.def	hrdbfw_app_lastrec;	.scl	2;	.type	32;	.endef
hrdbfw_app_lastrec:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L2598
	movl	16(%rax), %eax
	ret
.L2598:
	subq	$40, %rsp
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_fcount
	.def	hrdbfw_app_fcount;	.scl	2;	.type	32;	.endef
hrdbfw_app_fcount:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L2604
	movzwl	36(%rax), %eax
	ret
.L2604:
	subq	$40, %rsp
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_goto
	.def	hrdbfw_app_goto;	.scl	2;	.type	32;	.endef
hrdbfw_app_goto:
	movq	%rcx, %r8
	movl	hrdbf_wa_cur(%rip), %ecx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33848, %rcx, %rdx
	addq	%rax, %rdx
	cmpb	$0, 40(%rdx)
	je	.L2614
	movl	$0, 33224(%rdx)
	testq	%r8, %r8
	jle	.L2607
	movl	16(%rdx), %r9d
	cmpq	%r8, %r9
	jnb	.L2608
.L2607:
	imulq	$33848, %rcx, %rdx
	movl	$257, %r9d
	addq	%rax, %rdx
	movl	16(%rdx), %r8d
	movw	%r9w, 38(%rdx)
	addq	$1, %r8
	movq	%r8, 24(%rdx)
.L2609:
	imulq	$33848, %rcx, %rcx
	addq	%rcx, %rax
	cmpq	$0, 33136(%rax)
	je	.L2605
	movl	33228(%rax), %edx
	testl	%edx, %edx
	jne	.L2615
.L2605:
	ret
	.p2align 4,,10
	.p2align 3
.L2608:
	movq	%r8, 24(%rdx)
	xorl	%r8d, %r8d
	movw	%r8w, 38(%rdx)
	jmp	.L2609
	.p2align 4,,10
	.p2align 3
.L2615:
	movq	24(%rax), %rcx
	jmp	hrdbf_app_cursor_replant
.L2614:
	subq	$40, %rsp
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_ordselect
	.def	hrdbfw_app_ordselect;	.scl	2;	.type	32;	.endef
hrdbfw_app_ordselect:
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %r8
	imulq	$33848, %rdx, %rax
	addq	%r8, %rax
	cmpb	$0, 40(%rax)
	je	.L2626
	testq	%rcx, %rcx
	jle	.L2618
	cmpq	$0, 33136(%rax)
	je	.L2627
	cmpq	$1, %rcx
	jne	.L2618
	movl	$1, 33228(%rax)
	movq	24(%rax), %rcx
	addq	$40, %rsp
	jmp	hrdbf_app_cursor_replant
	.p2align 4,,10
	.p2align 3
.L2627:
	movl	33764(%rax), %eax
	cmpl	$2, %eax
	je	.L2628
	cmpl	$3, %eax
	je	.L2629
	cmpl	$4, %eax
	je	.L2630
.L2618:
	imulq	$33848, %rdx, %rdx
	movl	$0, 33228(%r8,%rdx)
	addq	$40, %rsp
	ret
.L2626:
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
.L2630:
	leaq	.LC107(%rip), %rcx
	call	hrdbf_app_fail
.L2629:
	leaq	.LC106(%rip), %rcx
	call	hrdbf_app_fail
.L2628:
	leaq	.LC105(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_bof
	.def	hrdbfw_app_bof;	.scl	2;	.type	32;	.endef
hrdbfw_app_bof:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L2636
	movzbl	38(%rax), %eax
	ret
.L2636:
	subq	$40, %rsp
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_eof
	.def	hrdbfw_app_eof;	.scl	2;	.type	32;	.endef
hrdbfw_app_eof:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L2642
	movzbl	39(%rax), %eax
	ret
.L2642:
	subq	$40, %rsp
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_deleted
	.def	hrdbfw_app_deleted;	.scl	2;	.type	32;	.endef
hrdbfw_app_deleted:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L2650
	movq	24(%rax), %rdx
	movl	16(%rax), %ecx
	xorl	%r8d, %r8d
	cmpq	%rcx, %rdx
	ja	.L2643
	movzwl	34(%rax), %ecx
	subq	$1, %rdx
	xorl	%r8d, %r8d
	imulq	%rcx, %rdx
	movzwl	32(%rax), %ecx
	addq	(%rax), %rdx
	cmpb	$42, (%rdx,%rcx)
	sete	%r8b
.L2643:
	movq	%r8, %rax
	ret
.L2650:
	subq	$40, %rsp
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_get
	.def	hrdbfw_app_get;	.scl	2;	.type	32;	.endef
hrdbfw_app_get:
	pushq	%r12
	movq	%rcx, %r12
	subq	$32, %rsp
	call	hrdbfw_app_get_ord
	addq	$32, %rsp
	movq	%r12, %rax
	popq	%r12
	ret
	.p2align 4
	.globl	hrdbfw_app_get_name
	.def	hrdbfw_app_get_name;	.scl	2;	.type	32;	.endef
hrdbfw_app_get_name:
	pushq	%r13
	movq	%rcx, %r13
	pushq	%r12
	movq	%rdx, %r12
	leaq	hrdbf_wa_tab(%rip), %rdx
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	leaq	(%rdx,%rax), %rcx
	cmpb	$0, 40(%rcx)
	je	.L2654
	movzwl	36(%rcx), %esi
	testl	%esi, %esi
	je	.L2656
	movq	%r9, %rdi
	leaq	42(%rdx,%rax), %r10
	xorl	%ebx, %ebx
	.p2align 4,,10
	.p2align 3
.L2666:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2657:
	cmpb	$0, (%r10,%rax)
	je	.L2658
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L2657
.L2658:
	cmpq	%r8, %rax
	je	.L2677
.L2660:
	addl	$1, %ebx
	addq	$16, %r10
	cmpl	%esi, %ebx
	jne	.L2666
.L2656:
	movq	%r8, %rdx
	movq	%r12, %rcx
	call	hrdbfw_app_field_missing
	.p2align 4,,10
	.p2align 3
.L2677:
	testq	%r8, %r8
	je	.L2661
	xorl	%ecx, %ecx
	jmp	.L2665
	.p2align 4,,10
	.p2align 3
.L2678:
	addq	$1, %rcx
	cmpq	%rcx, %r8
	je	.L2661
.L2665:
	movzbl	(%r12,%rcx), %eax
	leal	-97(%rax), %r11d
	leal	-32(%rax), %edx
	cmpb	$26, %r11b
	cmovb	%edx, %eax
	movzbl	(%r10,%rcx), %edx
	leal	-97(%rdx), %r9d
	leal	-32(%rdx), %r11d
	cmpb	$26, %r9b
	cmovb	%r11d, %edx
	cmpb	%al, %dl
	je	.L2678
	cmpq	%rcx, %r8
	jne	.L2660
.L2661:
	leal	1(%rbx), %edx
	movq	%rdi, %r8
	movq	%r13, %rcx
	call	hrdbfw_app_get_ord
	addq	$32, %rsp
	movq	%r13, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	ret
.L2654:
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC115:
	.ascii "hbc: DBF field write requires a readonly=.F. open\12\0"
	.align 8
.LC116:
	.ascii "hbc: DBF field ordinal outside the open area\12\0"
	.align 8
.LC117:
	.ascii "hbc: DBF field write type mismatch\12\0"
	.align 8
.LC118:
	.ascii "hbc: DBF field write encoding rejected\12\0"
	.align 8
.LC119:
	.ascii "hbc: DBF field write commit failed\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_fieldput
	.def	hrdbfw_app_fieldput;	.scl	2;	.type	32;	.endef
hrdbfw_app_fieldput:
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	leaq	hrdbf_wa_tab(%rip), %rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$33848, %rdi, %rbp
	leaq	(%rsi,%rbp), %r12
	cmpb	$0, 40(%r12)
	je	.L2744
	movl	32960(%r12), %eax
	testl	%eax, %eax
	je	.L2745
	movq	%rcx, %rbx
	testq	%rcx, %rcx
	jle	.L2682
	movzwl	36(%r12), %eax
	cmpq	%rcx, %rax
	jl	.L2682
	leaq	1(%rcx), %rax
	movq	24(%r12), %r9
	movzwl	34(%r12), %r13d
	leaq	-1(%rcx), %r11
	salq	$4, %rax
	leaq	10(%rbp,%rax), %r10
	leaq	-1(%r9), %rcx
	addq	%rbp, %rax
	imulq	%r13, %rcx
	addq	%rsi, %rax
	movzwl	32(%r12), %r13d
	addq	%rsi, %r10
	movzbl	21(%rax), %ebp
	addq	%r13, %rcx
	movzbl	%dl, %r13d
	addq	32944(%r12), %rcx
	cmpb	$76, %bpl
	je	.L2684
	ja	.L2685
	cmpb	$67, %bpl
	je	.L2686
	cmpb	$68, %bpl
	jne	.L2688
	cmpl	$11, %r13d
	je	.L2746
	cmpl	$1, %r13d
	jne	.L2688
	leaq	2(%r11), %rax
	imulq	$33848, %rdi, %r11
	salq	$4, %rax
	addq	%r11, %rax
	addq	%rsi, %rax
	movzbl	22(%rax), %r8d
	movzwl	24(%rax), %edx
	testl	%r8d, %r8d
	je	.L2697
	leaq	(%rcx,%rdx), %rax
	leaq	1(%rcx,%rdx), %rdx
	leal	-1(%r8), %ecx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.L2708:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L2708
.L2693:
	imulq	$33848, %rdi, %rdi
	movq	24(%rsi,%rdi), %r9
.L2697:
	movq	%r9, %rdx
	movq	%r12, %rcx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.L2747
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	addq	%rsi, %rax
	cmpq	$0, 33136(%rax)
	je	.L2679
	movzwl	33166(%rax), %eax
	addq	$1, %rax
	cmpq	%rbx, %rax
	je	.L2748
.L2679:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L2685:
	cmpb	$78, %bpl
	jne	.L2688
	cmpl	$12, %r13d
	je	.L2749
	testl	%r13d, %r13d
	je	.L2717
	cmpl	$9, %r13d
	je	.L2717
	cmpl	$5, %r13d
	je	.L2750
	cmpl	$1, %r13d
	jne	.L2688
	imulq	$33848, %rdi, %rdx
	leaq	2(%r11), %rax
	salq	$4, %rax
	addq	%rdx, %rax
	addq	%rsi, %rax
	movzbl	22(%rax), %r8d
	movzwl	24(%rax), %edx
	testl	%r8d, %r8d
	je	.L2697
	leaq	(%rcx,%rdx), %rax
	leaq	1(%rcx,%rdx), %rdx
	leal	-1(%r8), %ecx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.L2706:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L2706
	jmp	.L2693
	.p2align 4,,10
	.p2align 3
.L2686:
	leal	-2(%r13), %edx
	andl	$-3, %edx
	je	.L2751
	cmpl	$1, %r13d
	jne	.L2688
	movzbl	22(%rax), %r8d
	movzwl	24(%rax), %edx
	testl	%r8d, %r8d
	je	.L2697
	leaq	(%rcx,%rdx), %rax
	leaq	1(%rcx,%rdx), %rdx
	leal	-1(%r8), %ecx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.L2698:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L2698
	jmp	.L2693
	.p2align 4,,10
	.p2align 3
.L2684:
	cmpl	$3, %r13d
	je	.L2752
	cmpl	$1, %r13d
	jne	.L2688
	movzbl	22(%rax), %r8d
	movzwl	24(%rax), %edx
	testl	%r8d, %r8d
	je	.L2697
	leaq	(%rcx,%rdx), %rax
	leaq	1(%rcx,%rdx), %rdx
	leal	-1(%r8), %ecx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.L2711:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L2711
	jmp	.L2693
	.p2align 4,,10
	.p2align 3
.L2749:
	movzbl	%dh, %eax
	movq	%r10, %rdx
	movl	%eax, %r9d
	call	hrdbf_write_number_scaled.part.0
.L2700:
	cmpl	$3, %eax
	je	.L2688
	testl	%eax, %eax
	je	.L2693
	leaq	.LC118(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2752:
	cmpq	$1, %r8
	movzwl	24(%rax), %eax
	sbbl	%edx, %edx
	andl	$-14, %edx
	addl	$84, %edx
	movb	%dl, (%rcx,%rax)
	movq	24(%r12), %r9
	jmp	.L2697
	.p2align 4,,10
	.p2align 3
.L2751:
	movzwl	24(%rax), %edx
	addq	%rdx, %rcx
	movzbl	22(%rax), %edx
	cmpq	%rdx, -8(%r8)
	movq	%rdx, %rax
	cmovbe	-8(%r8), %rax
	testq	%rax, %rax
	je	.L2691
	movq	%rcx, %r9
	leaq	(%r8,%rax), %r10
	subq	%r8, %r9
	.p2align 4,,10
	.p2align 3
.L2692:
	movzbl	(%r8), %edx
	movb	%dl, (%r9,%r8)
	addq	$1, %r8
	cmpq	%r8, %r10
	jne	.L2692
	imulq	$33848, %rdi, %r8
	leaq	2(%r11), %rdx
	salq	$4, %rdx
	addq	%r8, %rdx
	movzbl	22(%rsi,%rdx), %edx
.L2691:
	cmpq	%rdx, %rax
	jnb	.L2693
	imulq	$33848, %rdi, %r8
	leaq	2(%r11), %rdx
	salq	$4, %rdx
	addq	%r8, %rdx
	addq	%rsi, %rdx
	.p2align 4,,10
	.p2align 3
.L2694:
	movb	$32, (%rcx,%rax)
	movzbl	22(%rdx), %r8d
	addq	$1, %rax
	cmpq	%r8, %rax
	jb	.L2694
	jmp	.L2693
	.p2align 4,,10
	.p2align 3
.L2746:
	movq	%r10, %rdx
	call	hrdbf_write_date
	jmp	.L2700
	.p2align 4,,10
	.p2align 3
.L2748:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	jmp	hrdbf_app_rebuild_index
.L2688:
	leaq	.LC117(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2717:
	xorl	%r9d, %r9d
	movq	%r10, %rdx
	call	hrdbf_write_number_scaled.part.0
	jmp	.L2700
	.p2align 4,,10
	.p2align 3
.L2750:
	testq	%rdx, %rdx
	jns	.L2704
	movq	(%r8), %r8
.L2704:
	movq	%r8, %xmm2
	movq	%r10, %rdx
	call	hrdbf_write_number_double.part.0
	jmp	.L2700
.L2682:
	leaq	.LC116(%rip), %rcx
	call	hrdbf_app_fail
.L2744:
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
.L2745:
	leaq	.LC115(%rip), %rcx
	call	hrdbf_app_fail
.L2747:
	leaq	.LC119(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC120:
	.ascii "hbc: DBF delete/recall requires a readonly=.F. open\12\0"
	.align 8
.LC121:
	.ascii "hbc: DBF delete commit failed\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_delete
	.def	hrdbfw_app_delete;	.scl	2;	.type	32;	.endef
hrdbfw_app_delete:
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$33848, %rcx, %rax
	leaq	hrdbf_wa_tab(%rip), %rcx
	addq	%rax, %rcx
	cmpb	$0, 40(%rcx)
	je	.L2761
	movl	32960(%rcx), %eax
	testl	%eax, %eax
	je	.L2762
	movq	24(%rcx), %rax
	movl	16(%rcx), %edx
	cmpq	%rdx, %rax
	jbe	.L2763
.L2753:
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L2763:
	movzwl	34(%rcx), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rcx), %edx
	addq	32944(%rcx), %rax
	movb	$42, (%rax,%rdx)
	movq	24(%rcx), %rdx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	je	.L2753
	leaq	.LC121(%rip), %rcx
	call	hrdbf_app_fail
.L2762:
	leaq	.LC120(%rip), %rcx
	call	hrdbf_app_fail
.L2761:
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC122:
	.ascii "hbc: DBF recall commit failed\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_recall
	.def	hrdbfw_app_recall;	.scl	2;	.type	32;	.endef
hrdbfw_app_recall:
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$33848, %rcx, %rax
	leaq	hrdbf_wa_tab(%rip), %rcx
	addq	%rax, %rcx
	cmpb	$0, 40(%rcx)
	je	.L2772
	movl	32960(%rcx), %eax
	testl	%eax, %eax
	je	.L2773
	movq	24(%rcx), %rax
	movl	16(%rcx), %edx
	cmpq	%rdx, %rax
	jbe	.L2774
.L2764:
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L2774:
	movzwl	34(%rcx), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rcx), %edx
	addq	32944(%rcx), %rax
	movb	$32, (%rax,%rdx)
	movq	24(%rcx), %rdx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	je	.L2764
	leaq	.LC122(%rip), %rcx
	call	hrdbf_app_fail
.L2773:
	leaq	.LC120(%rip), %rcx
	call	hrdbf_app_fail
.L2772:
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_commit
	.def	hrdbfw_app_commit;	.scl	2;	.type	32;	.endef
hrdbfw_app_commit:
	ret
	.p2align 4
	.globl	hrdbfw_app_set_name
	.def	hrdbfw_app_set_name;	.scl	2;	.type	32;	.endef
hrdbfw_app_set_name:
	pushq	%r14
	pushq	%r13
	movq	%rcx, %r13
	leaq	hrdbf_wa_tab(%rip), %rcx
	pushq	%r12
	movq	%rdx, %r12
	pushq	%rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	leaq	(%rcx,%rax), %rdx
	cmpb	$0, 40(%rdx)
	je	.L2800
	movl	32960(%rdx), %r10d
	testl	%r10d, %r10d
	je	.L2778
	movzwl	36(%rdx), %ebx
	testl	%ebx, %ebx
	je	.L2780
	movq	%r8, %r14
	movq	%r9, %rsi
	leaq	42(%rcx,%rax), %r10
	xorl	%r8d, %r8d
	.p2align 4,,10
	.p2align 3
.L2790:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2781:
	cmpb	$0, (%r10,%rax)
	je	.L2782
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L2781
.L2782:
	cmpq	%rax, %r12
	je	.L2801
.L2784:
	addl	$1, %r8d
	addq	$16, %r10
	cmpl	%ebx, %r8d
	jne	.L2790
.L2780:
	movq	%r12, %rdx
	movq	%r13, %rcx
	call	hrdbfw_app_field_missing
	.p2align 4,,10
	.p2align 3
.L2801:
	testq	%r12, %r12
	je	.L2785
	xorl	%ecx, %ecx
	jmp	.L2789
	.p2align 4,,10
	.p2align 3
.L2802:
	addq	$1, %rcx
	cmpq	%rcx, %r12
	je	.L2785
.L2789:
	movzbl	0(%r13,%rcx), %eax
	leal	-97(%rax), %r11d
	leal	-32(%rax), %edx
	cmpb	$26, %r11b
	cmovb	%edx, %eax
	movzbl	(%r10,%rcx), %edx
	leal	-97(%rdx), %r9d
	leal	-32(%rdx), %r11d
	cmpb	$26, %r9b
	cmovb	%r11d, %edx
	cmpb	%al, %dl
	je	.L2802
	cmpq	%rcx, %r12
	jne	.L2784
.L2785:
	addq	$32, %rsp
	leal	1(%r8), %ecx
	movq	%r14, %rdx
	movq	%rsi, %r8
	popq	%rbx
	popq	%rsi
	popq	%r12
	popq	%r13
	popq	%r14
	jmp	hrdbfw_app_fieldput
.L2778:
	leaq	.LC115(%rip), %rcx
	call	hrdbf_app_fail
.L2800:
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.LC123:
	.ascii "hbc: DBF append failed\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_append
	.def	hrdbfw_app_append;	.scl	2;	.type	32;	.endef
hrdbfw_app_append:
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$48, %rsp
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$33848, %rcx, %rcx
	addq	%rbx, %rcx
	cmpb	$0, 40(%rcx)
	je	.L2809
	movl	32960(%rcx), %eax
	testl	%eax, %eax
	je	.L2810
	cmpq	$0, 32968(%rcx)
	je	.L2807
	leaq	44(%rsp), %rdx
	call	hrdbf_file_append.part.0
	testl	%eax, %eax
	jne	.L2807
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	movl	$0, 33224(%rbx,%rax)
	call	hrdbf_app_rebuild_index
	movl	44(%rsp), %eax
	addq	$48, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L2807:
	leaq	.LC123(%rip), %rcx
	call	hrdbf_app_fail
.L2809:
	leaq	.LC2(%rip), %rcx
	call	hrdbf_app_fail
.L2810:
	leaq	.LC115(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC124:
	.ascii "hbc: DBF scalar render rejected\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_render
	.def	hrdbfw_app_render;	.scl	2;	.type	32;	.endef
hrdbfw_app_render:
	pushq	%rbp
	movq	%rdx, %r9
	movq	%r8, %rdx
	movl	$256, %r8d
	movq	%rsp, %rbp
	andq	$-16, %rsp
	subq	$64, %rsp
	movq	%rcx, 32(%rsp)
	leaq	32(%rsp), %rcx
	movq	%r9, 40(%rsp)
	leaq	56(%rsp), %r9
	movq	$0, 56(%rsp)
	call	hrv_render
	testl	%eax, %eax
	jne	.L2814
	movq	56(%rsp), %rax
	leave
	ret
.L2814:
	leaq	.LC124(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC125:
	.ascii "hbc: DBF decimal numeric cannot enter I64 operation\12\0"
	.align 8
.LC126:
	.ascii "hbc: DBF scalar cannot enter I64 operation\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_integer
	.def	hrdbfw_app_integer;	.scl	2;	.type	32;	.endef
hrdbfw_app_integer:
	pushq	%rbp
	movq	%rcx, %r11
	movq	%rsp, %rbp
	pushq	%r12
	movq	%rdx, %r12
	andq	$-16, %rsp
	subq	$48, %rsp
	movq	%rcx, 32(%rsp)
	leaq	32(%rsp), %rcx
	movq	%rdx, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L2816
	movzbl	%r11b, %eax
	cmpb	$12, %r11b
	je	.L2832
	testl	%eax, %eax
	je	.L2824
	cmpl	$9, %eax
	jne	.L2820
.L2824:
	movq	%r12, %rax
	movq	-8(%rbp), %r12
	leave
	ret
	.p2align 4,,10
	.p2align 3
.L2832:
	testl	$65280, %r11d
	je	.L2824
.L2819:
	leaq	.LC125(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2816:
	cmpl	$2, %eax
	je	.L2819
.L2820:
	leaq	.LC126(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC127:
	.ascii "hbc: DBF scalar comparison is outside this increment\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_equal
	.def	hrdbfw_app_equal;	.scl	2;	.type	32;	.endef
hrdbfw_app_equal:
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	subq	$80, %rsp
	movq	%rcx, 48(%rsp)
	leaq	48(%rsp), %rcx
	movq	%rdx, 56(%rsp)
	leaq	32(%rsp), %rdx
	movq	%r8, 32(%rsp)
	leaq	76(%rsp), %r8
	movq	%r9, 40(%rsp)
	call	hrv_equal
	testl	%eax, %eax
	jne	.L2836
	movslq	76(%rsp), %rax
	leave
	ret
.L2836:
	leaq	.LC127(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC128:
	.ascii "hbc: DBF invalid Date comparison\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_compare
	.def	hrdbfw_app_compare;	.scl	2;	.type	32;	.endef
hrdbfw_app_compare:
	pushq	%rbp
	movq	%r8, %r11
	movq	%rsp, %rbp
	pushq	%r12
	pushq	%rsi
	movq	%rdx, %rsi
	pushq	%rbx
	movq	%r9, %rbx
	andq	$-16, %rsp
	subq	$80, %rsp
	movq	%rcx, 48(%rsp)
	movq	%rdx, 56(%rsp)
	cmpb	$11, %cl
	jne	.L2838
	cmpb	$11, %r8b
	je	.L2845
.L2838:
	leaq	32(%rsp), %rdx
	leaq	48(%rsp), %rcx
	movq	%r11, 32(%rsp)
	leaq	72(%rsp), %r8
	movq	%rbx, 40(%rsp)
	call	hrv_compare
	testl	%eax, %eax
	jne	.L2846
	movq	72(%rsp), %rax
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%r12
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L2845:
	leaq	48(%rsp), %r12
	movq	%r12, %rcx
	call	hrv_validate
	testl	%eax, %eax
	jne	.L2840
	movq	%r12, %rcx
	movq	%r11, 48(%rsp)
	movq	%rbx, 56(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L2840
	xorl	%eax, %eax
	cmpq	%rbx, %rsi
	movq	$-1, %rdx
	seta	%al
	cmovb	%rdx, %rax
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%r12
	popq	%rbp
	ret
.L2846:
	leaq	.LC127(%rip), %rcx
	call	hrdbf_app_fail
.L2840:
	leaq	.LC128(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC129:
	.ascii "hbc: DBF scalar Empty rejected\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_empty
	.def	hrdbfw_app_empty;	.scl	2;	.type	32;	.endef
hrdbfw_app_empty:
	pushq	%rbp
	movq	%rdx, %r11
	movq	%rsp, %rbp
	pushq	%rbx
	movzbl	%cl, %ebx
	leal	-2(%rbx), %eax
	andq	$-16, %rsp
	subq	$48, %rsp
	andl	$-3, %eax
	jne	.L2848
	movq	-8(%rdx), %rdx
	testq	%rdx, %rdx
	je	.L2859
	movabsq	$4294977024, %rcx
	addq	%r11, %rdx
	jmp	.L2850
	.p2align 4,,10
	.p2align 3
.L2867:
	btq	%rax, %rcx
	jnc	.L2863
	addq	$1, %r11
	cmpq	%r11, %rdx
	je	.L2859
.L2850:
	movzbl	(%r11), %eax
	cmpb	$32, %al
	jbe	.L2867
.L2863:
	xorl	%eax, %eax
.L2847:
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
	.p2align 3
.L2848:
	cmpl	$8, %ebx
	je	.L2868
	cmpl	$5, %ebx
	je	.L2869
	cmpl	$7, %ebx
	je	.L2863
	movq	%rcx, 32(%rsp)
	leaq	32(%rsp), %rcx
	movq	%rdx, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L2855
	cmpl	$12, %ebx
	ja	.L2855
	movl	$1, %eax
	movl	%ebx, %ecx
	salq	%cl, %rax
	testl	$6665, %eax
	jne	.L2856
	testb	$2, %al
	jne	.L2859
.L2855:
	leaq	.LC129(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2859:
	movq	-8(%rbp), %rbx
	movl	$1, %eax
	leave
	ret
	.p2align 4,,10
	.p2align 3
.L2868:
	movl	$1, %eax
	testq	%rdx, %rdx
	je	.L2847
	xorl	%eax, %eax
	cmpq	$0, -8(%rdx)
	sete	%al
	jmp	.L2847
	.p2align 4,,10
	.p2align 3
.L2869:
	testq	%rcx, %rcx
	js	.L2870
.L2854:
	xorl	%eax, %eax
	movq	%r11, %xmm0
	movl	$0, %edx
	ucomisd	.LC68(%rip), %xmm0
	setnp	%al
	cmovne	%rdx, %rax
	jmp	.L2847
.L2870:
	movq	(%rdx), %r11
	jmp	.L2854
.L2856:
	xorl	%eax, %eax
	testq	%r11, %r11
	sete	%al
	jmp	.L2847
	.section .rdata,"dr"
	.align 8
.LC130:
	.ascii "hbc: DBF arithmetic division by zero\12\0"
	.align 8
.LC131:
	.ascii "hbc: DBF arithmetic on a NIL or non-numeric operand\12\0"
.LC132:
	.ascii "hbc: DBF arithmetic rejected\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_arith
	.def	hrdbfw_app_arith;	.scl	2;	.type	32;	.endef
hrdbfw_app_arith:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r12
	movq	%rcx, %r12
	movq	%rdx, %rcx
	andq	$-16, %rsp
	subq	$80, %rsp
	movq	48(%rbp), %rax
	movq	%r8, 48(%rsp)
	leaq	48(%rsp), %rdx
	leaq	32(%rsp), %r8
	movq	%rax, 32(%rsp)
	movq	56(%rbp), %rax
	movq	%r9, 56(%rsp)
	leaq	64(%rsp), %r9
	movq	%rax, 40(%rsp)
	call	hrv_arith
	cmpl	$5, %eax
	je	.L2876
	cmpl	$1, %eax
	je	.L2877
	testl	%eax, %eax
	jne	.L2878
	movdqu	64(%rsp), %xmm0
	movq	%r12, %rax
	movups	%xmm0, (%r12)
	movq	-8(%rbp), %r12
	leave
	ret
.L2876:
	leaq	.LC130(%rip), %rcx
	call	hrdbf_app_fail
.L2878:
	leaq	.LC132(%rip), %rcx
	call	hrdbf_app_fail
.L2877:
	leaq	.LC131(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC133:
	.ascii "hbc: DBF-active dynamic scalar consumer is outside the admitted subset\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_unsupported
	.def	hrdbfw_app_unsupported;	.scl	2;	.type	32;	.endef
hrdbfw_app_unsupported:
	subq	$40, %rsp
	leaq	.LC133(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
CSWTCH.564:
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
days.1:
	.ascii "\37\34\37\36\37\36\37\37\36\37\36\37"
	.align 32
hrdbf_app_pre_field:
	.ascii "hbc: DBF field not found in the open area: \0"
.lcomm hrdbf_app_stage_set,4,4
.lcomm hrdbf_app_stage_len,8,8
.lcomm hrdbf_app_stage,64,32
.lcomm hrdbf_wa_cur,4,4
.lcomm hrdbf_wa_tab,270784,32
.lcomm fsink_len,4,4
.lcomm fsink,160,32
.lcomm hrdbf_open_tmp,32944,32
	.align 8
.LC0:
	.long	0
	.long	1076101120
	.align 8
.LC68:
	.long	0
	.long	0
	.align 8
.LC112:
	.long	-798530048
	.long	1138748221
	.align 8
.LC113:
	.long	-798530048
	.long	-1008735427
	.align 8
.LC114:
	.long	0
	.long	1071644672
