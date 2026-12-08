	.file	"hrdbf_embedded_windows.c"
	.text
	.p2align 4
	.def	dset;	.scl	3;	.type	32;	.endef
dset:
	leaq	32800(%rcx), %rax
	addq	$32959, %rcx
	cmpq	%rcx, %rax
	jb	.L2
	jmp	.L3
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L4:
	movb	%r8b, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rcx, %rax
	jnb	.L3
.L2:
	movzbl	(%rdx), %r8d
	testb	%r8b, %r8b
	jne	.L4
.L3:
	movb	$0, (%rax)
	ret
	.p2align 4
	.def	dcat;	.scl	3;	.type	32;	.endef
dcat:
	leaq	32800(%rcx), %rax
	addq	$32959, %rcx
	cmpq	%rcx, %rax
	jb	.L8
	jmp	.L9
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L11:
	addq	$1, %rax
	cmpq	%rcx, %rax
	jnb	.L9
.L8:
	cmpb	$0, (%rax)
	jne	.L11
	jmp	.L18
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L13:
	movb	%r8b, (%rax)
	addq	$1, %rdx
	addq	$1, %rax
.L18:
	cmpq	%rcx, %rax
	jnb	.L9
	movzbl	(%rdx), %r8d
	testb	%r8b, %r8b
	jne	.L13
.L9:
	movb	$0, (%rax)
	ret
	.p2align 4
	.def	hrv_to_double;	.scl	3;	.type	32;	.endef
hrv_to_double:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	movq	(%rcx), %rbx
	movq	8(%rcx), %r9
	movl	%ebx, %ecx
	andq	$-16, %rsp
	andl	$255, %ecx
	je	.L31
	cmpl	$9, %ecx
	je	.L31
	cmpl	$12, %ecx
	je	.L42
	movl	$1, %r10d
	cmpl	$5, %ecx
	je	.L43
	movq	-8(%rbp), %rbx
	movl	%r10d, %eax
	leave
	ret
	.p2align 4,,10
	.p2align 3
.L31:
	pxor	%xmm0, %xmm0
	xorl	%ecx, %ecx
	cvtsi2sdq	%r9, %xmm0
.L22:
	xorl	%r10d, %r10d
	movsd	%xmm0, (%rdx)
	movq	-8(%rbp), %rbx
	movl	%ecx, (%r8)
	movl	%r10d, %eax
	leave
	ret
	.p2align 4,,10
	.p2align 3
.L43:
	movq	%r9, %rax
	testq	%rbx, %rbx
	js	.L44
	shrq	$8, %rbx
	movl	$2, %ecx
	testl	%ebx, %ebx
	cmovne	%ebx, %ecx
.L28:
	movq	%rax, %xmm0
	jmp	.L22
	.p2align 4,,10
	.p2align 3
.L42:
	pxor	%xmm0, %xmm0
	movzbl	%bh, %ecx
	cvtsi2sdq	%r9, %xmm0
	andb	$-1, %bh
	je	.L22
	movsd	.LC0(%rip), %xmm1
	xorl	%eax, %eax
	testb	$1, %cl
	je	.L25
	divsd	%xmm1, %xmm0
	movl	$1, %eax
	cmpl	%ecx, %eax
	je	.L22
	.p2align 4
	.p2align 4
	.p2align 3
.L25:
	addl	$2, %eax
	divsd	%xmm1, %xmm0
	divsd	%xmm1, %xmm0
	cmpl	%ecx, %eax
	jne	.L25
	jmp	.L22
	.p2align 4,,10
	.p2align 3
.L44:
	movq	(%r9), %rax
	movzwl	8(%r9), %ecx
	jmp	.L28
	.p2align 4
	.def	bn_shl;	.scl	3;	.type	32;	.endef
bn_shl:
	pushq	%r13
	movl	%edx, %r11d
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movl	%edx, %ebx
	movl	288(%rcx), %ebp
	shrl	$5, %ebx
	leal	0(%rbp,%rbx), %edx
	cmpl	$71, %edx
	ja	.L45
	movl	%r11d, %esi
	movq	%rcx, %rax
	andl	$31, %esi
	jne	.L48
.L55:
	cmpl	$31, %r11d
	jbe	.L45
	movl	288(%rax), %edx
	leal	-1(%rdx), %ecx
	leal	(%rbx,%rdx), %r10d
	testl	%edx, %edx
	je	.L54
.L60:
	movl	%ecx, %edx
	addl	%ebx, %ecx
	leaq	(%rax,%rdx,4), %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.L58:
	movl	(%rdx), %r9d
	movl	%ecx, %r8d
	subl	$1, %ecx
	movl	%r9d, (%rax,%r8,4)
	movq	%rdx, %r8
	subq	$4, %rdx
	cmpq	%rax, %r8
	jne	.L58
.L54:
	leal	-1(%rbx), %edx
	movl	$0, (%rax)
	movl	%edx, %ecx
	movl	$1, %edx
	andl	$1, %ecx
	cmpl	%ebx, %edx
	jnb	.L78
	testl	%ecx, %ecx
	je	.L59
	movl	$2, %edx
	movl	$0, 4(%rax)
	cmpl	%ebx, %edx
	jnb	.L78
	.p2align 5
	.p2align 4
	.p2align 3
.L59:
	movl	$0, (%rax,%rdx,4)
	movl	$0, 4(%rax,%rdx,4)
	addq	$2, %rdx
	cmpl	%ebx, %edx
	jb	.L59
.L78:
	movl	%r10d, 288(%rax)
.L45:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L48:
	testl	%ebp, %ebp
	je	.L51
	movl	$32, %edi
	movl	%ebp, %r13d
	movq	%rcx, %rdx
	xorl	%r10d, %r10d
	subl	%esi, %edi
	leaq	(%rcx,%r13,4), %r12
	.p2align 6
	.p2align 4
	.p2align 3
.L52:
	movl	(%rdx), %r9d
	movl	%esi, %ecx
	addq	$4, %rdx
	movl	%r9d, %r8d
	sall	%cl, %r8d
	movl	%edi, %ecx
	orl	%r10d, %r8d
	movl	%r9d, %r10d
	movl	%r8d, -4(%rdx)
	shrl	%cl, %r10d
	cmpq	%r12, %rdx
	jne	.L52
	testl	%r10d, %r10d
	je	.L55
	addl	$1, %ebp
	movl	%ebp, 288(%rax)
	movl	%r10d, (%rax,%r13,4)
	cmpl	$31, %r11d
	jbe	.L45
	movl	288(%rax), %r10d
	leal	-1(%r10), %ecx
	addl	%ebx, %r10d
	jmp	.L60
	.p2align 4,,10
	.p2align 3
.L51:
	cmpl	$31, %r11d
	jbe	.L45
	movl	%ebx, %r10d
	jmp	.L54
	.p2align 4
	.def	hrdbfw_device_eq;	.scl	3;	.type	32;	.endef
hrdbfw_device_eq:
	testq	%rdx, %rdx
	je	.L93
	xorl	%r9d, %r9d
	movzbl	(%r8,%r9), %r10d
	testb	%r10b, %r10b
	je	.L100
	pushq	%rbx
	jmp	.L86
	.p2align 4,,10
	.p2align 3
.L102:
	addq	$1, %r9
	cmpq	%r9, %rdx
	je	.L85
	movzbl	(%r8,%r9), %r10d
	testb	%r10b, %r10b
	je	.L101
.L86:
	movzwl	(%rcx,%r9,2), %eax
	leal	-97(%rax), %ebx
	leal	-32(%rax), %r11d
	cmpl	$26, %ebx
	cmovb	%r11d, %eax
	cmpl	%eax, %r10d
	je	.L102
.L89:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L101:
	cmpq	%r9, %rdx
	jne	.L89
.L85:
	addq	%rdx, %r8
	xorl	%eax, %eax
	popq	%rbx
	cmpb	$0, (%r8)
	sete	%al
	ret
.L100:
	cmpq	%r9, %rdx
	je	.L103
	xorl	%eax, %eax
	ret
.L103:
	addq	%rdx, %r8
.L93:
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
	jmp	.L105
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L107:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%r8, %rax
	jnb	.L106
.L105:
	movzbl	(%rcx), %edx
	testb	%dl, %dl
	jne	.L107
.L106:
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
	jb	.L109
	jmp	.L110
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L111:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%r8, %rax
	jnb	.L110
.L109:
	movzbl	(%rcx), %edx
	testb	%dl, %dl
	jne	.L111
.L110:
	movb	$0, (%rax)
	subq	%r9, %rax
	movl	%eax, fsink_len(%rip)
	ret
	.p2align 4
	.def	nxvisit;	.scl	3;	.type	32;	.endef
nxvisit:
	cmpl	$64, %r8d
	je	.L156
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movl	%edx, %ebx
	subq	$88, %rsp
	testl	%edx, %edx
	je	.L117
	testl	$1023, %edx
	jne	.L117
	movq	(%rcx), %r9
	movl	%edx, %edi
	movq	%rcx, %rsi
	movq	8(%r9), %rax
	subq	$1024, %rax
	cmpq	%rdi, %rax
	jb	.L117
	movl	%edx, %ecx
	movl	%ebx, %eax
	movl	$1, %edx
	shrl	$10, %ecx
	shrl	$13, %eax
	addq	16(%rsi), %rax
	andl	$7, %ecx
	sall	%cl, %edx
	movzbl	(%rax), %ecx
	testb	%dl, %cl
	jne	.L117
	movq	(%r9), %rbp
	orl	%edx, %ecx
	movb	%cl, (%rax)
	movzwl	32(%rsi), %eax
	addq	%rbp, %rdi
	movzwl	(%rdi), %r12d
	cmpw	%r12w, %ax
	jb	.L117
	testw	%r12w, %r12w
	jne	.L139
	testl	%r8d, %r8d
	je	.L139
	.p2align 4
	.p2align 3
.L117:
	movl	$1, %eax
.L113:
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
.L139:
	leal	4(%rax,%rax), %r14d
	xorl	%r13d, %r13d
.L122:
	movzwl	%r13w, %eax
	leal	2(%rax,%rax), %eax
	cltq
	movzwl	(%rdi,%rax), %r10d
	movq	%r10, %rax
	cmpl	%r14d, %r10d
	jl	.L117
	movzwl	34(%rsi), %edx
	addq	%rdx, %rax
	movq	%rdx, %r9
	cmpq	$1024, %rax
	ja	.L117
	testw	%r13w, %r13w
	je	.L119
	movzwl	%r13w, %edx
	movq	%rdi, %rax
	leal	(%r10,%r9), %r15d
	leaq	(%rdi,%rdx,2), %r11
	.p2align 4
	.p2align 3
.L121:
	movzwl	2(%rax), %edx
	leal	(%rdx,%r9), %ecx
	cmpl	%ecx, %r10d
	jge	.L120
	cmpl	%r15d, %edx
	jl	.L117
.L120:
	addq	$2, %rax
	cmpq	%rax, %r11
	jne	.L121
.L119:
	addl	$1, %r13d
	cmpw	%r13w, %r12w
	jnb	.L122
	movzwl	2(%rdi), %eax
	movl	(%rdi,%rax), %r15d
	testl	%r15d, %r15d
	jne	.L123
	movl	40(%rsi), %eax
	testl	%eax, %eax
	js	.L162
	cmpl	%r8d, %eax
	jne	.L117
.L123:
	testl	%r15d, %r15d
	movzwl	%r12w, %eax
	movq	%rdi, %r13
	movl	%r8d, %r12d
	setne	47(%rsp)
	addq	%rax, %rax
	leaq	2(%rdi,%rax), %rcx
	addq	%rdi, %rax
	movq	%rcx, 64(%rsp)
	movq	%rax, 48(%rsp)
.L125:
	movzwl	2(%r13), %r9d
	movl	(%rdi,%r9), %edx
	movq	%r9, %r14
	testl	%edx, %edx
	setne	%al
	cmpb	47(%rsp), %al
	jne	.L117
	testl	%r15d, %r15d
	jne	.L126
.L129:
	movq	48(%rsp), %rax
	cmpq	%rax, %r13
	je	.L127
	movl	4(%rdi,%r9), %r8d
	testl	%r8d, %r8d
	je	.L131
	movq	8(%rsi), %rax
	movl	16(%rax), %eax
	cmpl	%r8d, %eax
	jb	.L131
	cmpl	%eax, 36(%rsi)
	jnb	.L131
	leal	-1(%r8), %edx
	movl	$1, %eax
	movl	%edx, %ecx
	andl	$7, %ecx
	sall	%cl, %eax
	movl	%eax, %ecx
	movl	%edx, %eax
	shrl	$3, %eax
	addq	24(%rsi), %rax
	movzbl	(%rax), %r9d
	testb	%cl, %r9b
	jne	.L131
	orl	%ecx, %r9d
	leal	8(%rbx,%r14), %r14d
	movb	%r9b, (%rax)
	movq	(%rsi), %r9
	movq	8(%rsi), %r11
	movl	%r14d, 56(%rsp)
	movzwl	30(%r9), %ecx
	movzwl	28(%r9), %eax
	movq	(%r11), %r14
	salq	$4, %rcx
	movzwl	78(%rcx,%r11), %r10d
	movzwl	32(%r11), %ecx
	addq	%r10, %rcx
	movzwl	34(%r11), %r10d
	movl	56(%rsp), %r11d
	imulq	%rdx, %r10
	addq	%rcx, %r10
	testq	%rax, %rax
	je	.L132
	xorl	%edx, %edx
	leaq	0(%rbp,%r11), %rcx
	addq	%r14, %r10
	jmp	.L133
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L164:
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.L163
.L133:
	movzbl	(%r10,%rdx), %r14d
	cmpb	%r14b, (%rcx,%rdx)
	je	.L164
.L131:
	movl	$4, %eax
	jmp	.L113
	.p2align 4,,10
	.p2align 3
.L156:
	movl	$1, %eax
	ret
.L126:
	leal	1(%r12), %r8d
	movq	%rsi, %rcx
	movq	%r9, 56(%rsp)
	call	nxvisit
	movq	56(%rsp), %r9
	testl	%eax, %eax
	je	.L129
	jmp	.L113
	.p2align 4,,10
	.p2align 3
.L163:
	movl	36(%rsi), %edx
	testl	%edx, %edx
	jne	.L154
.L161:
	movq	16(%r9), %r9
.L134:
	movl	%edx, %eax
	movl	56(%rsp), %ecx
	addl	$1, %edx
	addq	$2, %r13
	leaq	(%r9,%rax,8), %rax
	movl	%r8d, (%rax)
	movl	%ecx, 4(%rax)
	movq	64(%rsp), %rax
	movl	%edx, 36(%rsi)
	cmpq	%rax, %r13
	jne	.L125
.L127:
	xorl	%eax, %eax
	jmp	.L113
.L162:
	movl	%r8d, 40(%rsi)
	jmp	.L123
.L154:
	movq	16(%r9), %r9
	leal	-1(%rdx), %ecx
	addq	%rbp, %rax
	leaq	(%r9,%rcx,8), %r14
	movl	4(%r14), %r10d
	addq	%r10, %rax
	leaq	0(%rbp,%r10), %rcx
	movq	%rax, 72(%rsp)
	jmp	.L136
.L135:
	movq	72(%rsp), %rax
	addq	$1, %rcx
	cmpq	%rax, %rcx
	je	.L165
.L136:
	movq	%rcx, %rax
	subq	%r10, %rax
	movzbl	(%rax,%r11), %eax
	cmpb	%al, (%rcx)
	je	.L135
	jb	.L134
	jmp	.L117
.L132:
	movl	36(%rsi), %edx
	testl	%edx, %edx
	je	.L161
	movq	16(%r9), %r9
	leal	-1(%rdx), %eax
	movl	(%r9,%rax,8), %eax
.L137:
	cmpl	%r8d, %eax
	jb	.L134
	jmp	.L117
.L165:
	movl	(%r14), %eax
	jmp	.L137
	.p2align 4
	.globl	hrntx_open
	.def	hrntx_open;	.scl	2;	.type	32;	.endef
hrntx_open:
	movq	%rdx, %rax
	leaq	-2048(%r8), %rdx
	movq	$0, (%rcx)
	cmpq	$67106816, %rdx
	movq	$0, 8(%rcx)
	movl	$1, %edx
	movq	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	ja	.L238
	testq	%rax, %rax
	je	.L238
	testl	$1023, %r8d
	jne	.L238
	testq	%r9, %r9
	je	.L238
	cmpb	$0, 40(%r9)
	je	.L238
	cmpw	$6, (%rax)
	movl	$2, %edx
	jne	.L238
	cmpw	$0, 16(%rax)
	jne	.L238
	pushq	%rbp
	movq	$-260, %rdx
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	andq	$-16, %rsp
	subq	$96, %rsp
	.p2align 4
	.p2align 3
.L171:
	cmpq	$11, %rdx
	ja	.L168
.L241:
	addq	$1, %rdx
	cmpq	$11, %rdx
	jbe	.L241
.L168:
	cmpb	$0, 538(%rax,%rdx)
	jne	.L204
	addq	$1, %rdx
	cmpq	$486, %rdx
	jne	.L171
	movzwl	14(%rax), %r10d
	movl	$1, %edx
	leal	-1(%r10), %ecx
	cmpw	$254, %cx
	ja	.L166
	movzwl	%r10w, %ecx
	movzwl	12(%rax), %esi
	addl	$8, %ecx
	cmpl	%ecx, %esi
	jne	.L166
	movzwl	18(%rax), %r11d
	leal	-1(%r11), %ecx
	cmpw	$509, %cx
	ja	.L166
	movl	%r11d, %ecx
	shrw	%cx
	cmpw	20(%rax), %cx
	jne	.L166
	movzwl	%r11w, %edi
	leal	1(%rdi), %ecx
	movslq	%ecx, %rcx
	imulq	%rsi, %rcx
	leal	4(%rdi,%rdi), %esi
	xorl	%edi, %edi
	movslq	%esi, %rsi
	addq	%rsi, %rcx
	cmpq	$1024, %rcx
	jbe	.L172
	jmp	.L166
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L173:
	addq	$1, %rdi
	cmpq	$256, %rdi
	je	.L204
.L172:
	cmpb	$0, 22(%rax,%rdi)
	jne	.L173
	testq	%rdi, %rdi
	je	.L204
	movzwl	36(%r9), %esi
	movq	%rsi, %r13
	testw	%si, %si
	je	.L204
	xorl	%edx, %edx
	movw	%r10w, 46(%rsp)
	movq	%r9, %r12
	movw	%r11w, 44(%rsp)
	movq	%rax, 24(%rbp)
	movq	%rdx, %rax
	movq	24(%rbp), %rdx
.L174:
	xorl	%r10d, %r10d
	jmp	.L183
	.p2align 4,,10
	.p2align 3
.L242:
	leal	-97(%rcx), %r14d
	leal	-32(%rcx), %r11d
	cmpb	$26, %r14b
	cmovb	%r11d, %ecx
	movzbl	22(%rdx,%r10), %r11d
	leal	-97(%r11), %r15d
	leal	-32(%r11), %r14d
	cmpb	$26, %r15b
	cmovb	%r14d, %r11d
	cmpb	%cl, %r11b
	jne	.L176
	addq	$1, %r10
	cmpq	%rdi, %r10
	jnb	.L175
	cmpq	$11, %r10
	je	.L175
.L183:
	movzbl	64(%r12,%r10), %ecx
	testb	%cl, %cl
	jne	.L242
.L176:
	cmpq	%rdi, %r10
	je	.L188
.L180:
	addq	$1, %rax
	addq	$16, %r12
	cmpq	%rsi, %rax
	jne	.L174
	.p2align 4
	.p2align 3
.L204:
	movl	$2, %edx
.L166:
	leaq	-56(%rbp), %rsp
	movl	%edx, %eax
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
.L238:
	movl	%edx, %eax
	ret
.L175:
	cmpq	%rdi, %r10
	jne	.L180
	cmpq	$11, %r10
	je	.L181
.L188:
	movq	%rax, %r11
	salq	$4, %r11
	addq	%r9, %r11
	cmpb	$0, 64(%r10,%r11)
	jne	.L180
.L181:
	movzwl	46(%rsp), %r10d
	movzwl	44(%rsp), %r11d
	movq	%rdx, 24(%rbp)
	movq	%rax, %rdx
	movl	%edx, %esi
	movq	24(%rbp), %rax
	cmpw	%dx, %r13w
	je	.L204
	salq	$4, %rdx
	leaq	(%r9,%rdx), %rcx
	movl	$2, %edx
	cmpb	$67, 75(%rcx)
	jne	.L166
	movzbl	76(%rcx), %ecx
	cmpw	%cx, %r10w
	jne	.L166
	movl	16(%r9), %edx
	cmpq	%rdx, 56(%rbp)
	jb	.L210
	testl	%edx, %edx
	je	.L211
	cmpq	$0, 48(%rbp)
	je	.L210
.L211:
	movq	%r8, %rcx
	addq	$7, %rdx
	shrq	$10, %rcx
	shrq	$3, %rdx
	addq	$7, %rcx
	shrq	$3, %rcx
	cmpq	$0, 64(%rbp)
	je	.L210
	addq	%rcx, %rdx
	cmpq	%rdx, 72(%rbp)
	jb	.L210
	movq	64(%rbp), %rdi
	leaq	(%rdx,%rdi), %r12
	andb	$1, %dl
	je	.L185
	movq	64(%rbp), %rdi
	movb	$0, (%rdi)
	addq	$1, %rdi
	cmpq	%r12, %rdi
	je	.L234
.L185:
	movb	$0, (%rdi)
	addq	$2, %rdi
	movb	$0, -1(%rdi)
	cmpq	%r12, %rdi
	jne	.L185
.L234:
	movq	48(%rbp), %rdi
	movw	%si, 30(%rbx)
	movq	64(%rbp), %rsi
	movq	%r8, 8(%rbx)
	xorl	%r8d, %r8d
	movw	%r10w, 28(%rbx)
	addl	$8, %r10d
	movq	%rax, (%rbx)
	addq	%rsi, %rcx
	movq	%rdi, 16(%rbx)
	movl	4(%rax), %edx
	movq	%rsi, 64(%rsp)
	movl	$4294967295, %esi
	movq	%rcx, 72(%rsp)
	salq	$32, %rsi
	leaq	48(%rsp), %rcx
	movq	%rbx, 48(%rsp)
	movq	%r9, 56(%rsp)
	movq	%r9, 40(%rbp)
	movw	%r11w, 80(%rsp)
	movw	%r10w, 82(%rsp)
	movq	%rsi, 84(%rsp)
	call	nxvisit
	movl	%eax, %edx
	testl	%eax, %eax
	jne	.L186
	movq	40(%rbp), %r9
	movl	84(%rsp), %eax
	cmpl	16(%r9), %eax
	je	.L187
	movl	$4, %edx
.L186:
	xorl	%eax, %eax
	movq	%rax, (%rbx)
	movq	%rax, 8(%rbx)
	movq	%rax, 16(%rbx)
	movq	%rax, 24(%rbx)
	jmp	.L166
.L210:
	movl	$3, %edx
	jmp	.L166
.L187:
	movl	%eax, 24(%rbx)
	jmp	.L166
	.p2align 4
	.def	nxputslot;	.scl	3;	.type	32;	.endef
nxputslot:
	imulq	%rdx, %r9
	pushq	%rbx
	movl	48(%rsp), %ebx
	movl	72(%rsp), %eax
	movq	64(%rsp), %r10
	addq	%r9, %r8
	movl	%ebx, %r9d
	movw	%r8w, 2(%rcx,%rdx,2)
	shrl	$16, %r9d
	leaq	(%rcx,%r8), %rdx
	movb	%r9b, 2(%rdx)
	movl	56(%rsp), %r9d
	movb	%bh, 1(%rdx)
	shrl	$24, %ebx
	movb	$0, (%rdx)
	movb	%bl, 3(%rdx)
	movl	%r9d, 4(%rcx,%r8)
	movzwl	%ax, %r8d
	testq	%r10, %r10
	je	.L247
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L245:
	movzbl	(%r10,%rax), %ecx
	movb	%cl, 8(%rdx,%rax)
	addq	$1, %rax
	cmpl	%r8d, %eax
	jb	.L245
.L243:
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L247:
	leal	-1(%r8), %eax
	movb	$0, 8(%rdx)
	andl	$1, %eax
	movl	%eax, %ecx
	movl	$1, %eax
	cmpl	%r8d, %eax
	jnb	.L243
	testl	%ecx, %ecx
	je	.L244
	movl	$2, %eax
	movb	$0, 9(%rdx)
	cmpl	%r8d, %eax
	jnb	.L243
	.p2align 5
	.p2align 4
	.p2align 3
.L244:
	movb	$0, 8(%rdx,%rax)
	movb	$0, 9(%rdx,%rax)
	addq	$2, %rax
	cmpl	%r8d, %eax
	jb	.L244
	jmp	.L243
	.p2align 4
	.def	cxleaf_header;	.scl	3;	.type	32;	.endef
cxleaf_header:
	pushq	%r15
	movq	%rcx, %rax
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movzwl	2(%rcx), %r13d
	movw	%r13w, (%r8)
	movzwl	12(%rcx), %ebp
	movw	%bp, 2(%r8)
	movl	14(%rcx), %esi
	movl	%esi, 20(%r8)
	movzbl	18(%rcx), %edi
	movl	%edi, 24(%r8)
	movzbl	19(%rcx), %r12d
	movl	%r12d, 28(%r8)
	movzbl	20(%rcx), %ecx
	movl	%ecx, 4(%r8)
	movzbl	21(%rax), %r11d
	movl	%r11d, 8(%r8)
	movzbl	22(%rax), %r14d
	movl	%r14d, 12(%r8)
	movzbl	23(%rax), %ebx
	leal	-1(%rcx), %eax
	cmpl	$31, %eax
	movl	%ebx, 16(%r8)
	leal	-1(%r11), %r8d
	seta	%al
	cmpb	$7, %r8b
	seta	%r8b
	orl	%r8d, %eax
	leal	-1(%r14), %r8d
	cmpb	$7, %r8b
	seta	%r8b
	orb	%al, %r8b
	jne	.L263
	movl	%ebx, %r15d
	subl	$1, %r15d
	cmpb	$5, %r15b
	jbe	.L265
.L263:
	movl	$1, %eax
.L257:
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
.L265:
	movl	%edx, %r9d
	movl	%r11d, %edx
	addl	%ecx, %r11d
	movl	$1, %eax
	addl	%r14d, %r11d
	leal	0(,%rbx,8), %r8d
	cmpl	%r8d, %r11d
	jne	.L257
	movl	$1, %r8d
	salq	%cl, %r8
	subl	$1, %r8d
	cmpl	%esi, %r8d
	jne	.L257
	movl	%edx, %ecx
	movl	%eax, %esi
	sall	%cl, %esi
	movl	%esi, %edx
	subl	$1, %edx
	cmpl	%edx, %edi
	jne	.L257
	movl	%r14d, %ecx
	sall	%cl, %eax
	subl	$1, %eax
	cmpl	%r12d, %eax
	setne	%al
	cmpl	%r9d, %edi
	setb	%dl
	orb	%dl, %al
	jne	.L263
	cmpl	%r9d, %r12d
	jb	.L263
	xorl	%edx, %edx
	movl	$488, %eax
	divl	%ebx
	cmpl	%r13d, %eax
	setb	%al
	cmpw	$488, %bp
	seta	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	jmp	.L257
	.p2align 4
	.def	cxkey;	.scl	3;	.type	32;	.endef
cxkey:
	pushq	%rbp
	movq	%rcx, %r11
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	%rdx, %rbx
	movl	16(%rdx), %edx
	movq	72(%rsp), %rdi
	movq	80(%rsp), %rsi
	testl	%edx, %edx
	je	.L267
	movl	%r8d, %ecx
	xorl	%r10d, %r10d
	imull	%edx, %ecx
	leal	24(%rcx), %eax
	leal	24(%rcx,%rdx), %ebp
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L268:
	movl	%eax, %edx
	addl	$1, %eax
	movzbl	(%r11,%rdx), %edx
	salq	%cl, %rdx
	addl	$8, %ecx
	orq	%rdx, %r10
	cmpl	%eax, %ebp
	jne	.L268
	movl	20(%rbx), %eax
	movq	88(%rsp), %rcx
	movq	%r10, %rdx
	andl	%r10d, %eax
	movl	%eax, (%rcx)
	movl	4(%rbx), %ecx
	shrq	%cl, %rdx
	andl	24(%rbx), %edx
	testl	%r8d, %r8d
	jne	.L269
	testl	%edx, %edx
	je	.L269
.L271:
	popq	%rbx
	movl	$1, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L269:
	addl	8(%rbx), %ecx
	shrq	%cl, %r10
	andl	28(%rbx), %r10d
	leal	(%rdx,%r10), %eax
	cmpl	%eax, %r9d
	jb	.L271
.L277:
	movl	%r9d, %r8d
	movq	(%rsi), %rcx
	subl	%eax, %r8d
	movl	%r8d, %ebp
	cmpq	%rbp, %rcx
	jb	.L271
	movzwl	(%rbx), %eax
	movl	16(%rbx), %ebx
	subq	%rbp, %rcx
	imulq	%rbx, %rax
	addq	$24, %rax
	cmpq	%rax, %rcx
	jb	.L271
	movq	%rcx, (%rsi)
	testl	%r8d, %r8d
	je	.L272
	xorl	%eax, %eax
	jmp	.L273
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L295:
	movq	(%rsi), %rcx
.L273:
	leaq	(%r11,%rax), %r8
	movzbl	(%r8,%rcx), %r8d
	leal	(%rdx,%rax), %ecx
	addq	$1, %rax
	movb	%r8b, (%rdi,%rcx)
	cmpq	%rax, %rbp
	jne	.L295
.L272:
	movl	%r9d, %eax
	subl	%r10d, %eax
	cmpl	%r9d, %eax
	jnb	.L276
	movl	%eax, %edx
	leal	-1(%r10), %ecx
	leaq	(%rdi,%rdx), %rax
	leaq	1(%rdi,%rdx), %rdx
	addq	%rcx, %rdx
	movq	%rdx, %rcx
	subq	%rax, %rcx
	andl	$1, %ecx
	je	.L275
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L276
	.p2align 4
	.p2align 4
	.p2align 3
.L275:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rax, %rdx
	jne	.L275
.L276:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L267:
	movq	88(%rsp), %rax
	xorl	%r10d, %r10d
	movl	$0, (%rax)
	xorl	%eax, %eax
	jmp	.L277
	.p2align 4
	.def	cxvisit;	.scl	3;	.type	32;	.endef
cxvisit:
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
	subq	$400, %rsp
	movq	$512, 104(%rsp)
	cmpl	$64, %r8d
	je	.L299
	movl	%edx, %eax
	cmpl	$1023, %edx
	ja	.L350
.L299:
	movl	$1, %eax
.L296:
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
.L350:
	movl	%edx, %edi
	andl	$511, %edi
	jne	.L299
	movq	%rcx, %rbx
	movq	8(%rcx), %rcx
	movl	%edx, %esi
	leaq	-512(%rcx), %rdx
	cmpq	%rsi, %rdx
	jb	.L299
	movl	%eax, %ecx
	movl	$1, %edx
	shrl	$9, %ecx
	andl	$7, %ecx
	sall	%cl, %edx
	movl	%edx, %ecx
	movl	%eax, %edx
	shrl	$12, %edx
	addq	32(%rbx), %rdx
	movzbl	(%rdx), %r9d
	testb	%cl, %r9b
	jne	.L299
	orl	%ecx, %r9d
	xorl	%ecx, %ecx
	movb	%r9b, (%rdx)
	addq	(%rbx), %rsi
	testl	%r8d, %r8d
	movzwl	(%rsi), %edx
	sete	%cl
	movl	%edx, %r9d
	cmpl	%edx, %ecx
	je	.L300
	cmpl	$1, %r8d
	movl	$2, %ecx
	adcl	$0, %ecx
	cmpl	%edx, %ecx
	jne	.L299
.L300:
	movl	%r8d, %edx
	movl	4(%rsi), %r10d
	leaq	(%rbx,%rdx,4), %rdx
	movl	56(%rdx), %ecx
	testl	%ecx, %ecx
	je	.L302
	cmpl	%r10d, %ecx
	jne	.L299
	cmpl	%eax, 312(%rdx)
	jne	.L299
.L304:
	movl	8(%rsi), %ecx
	cmpl	$-1, %ecx
	je	.L305
	cmpl	$1023, %ecx
	jbe	.L299
	testl	$511, %ecx
	jne	.L299
	movq	8(%rbx), %r11
	movl	%ecx, %r10d
	subq	$512, %r11
	cmpq	%r10, %r11
	jb	.L299
.L305:
	movzwl	2(%rsi), %r12d
	andl	$2, %r9d
	movl	%eax, 56(%rdx)
	movl	%ecx, 312(%rdx)
	movq	%r12, %r13
	je	.L306
	movl	52(%rbx), %eax
	testl	%eax, %eax
	js	.L351
	cmpl	%r8d, %eax
	jne	.L299
.L308:
	movq	24(%rbx), %rax
	leaq	112(%rsp), %r8
	movq	%rsi, %rcx
	movq	%r8, 88(%rsp)
	movzwl	28(%rax), %r10d
	movl	%r10d, %edx
	call	cxleaf_header
	movl	%eax, %r14d
	testl	%eax, %eax
	jne	.L299
	testl	%r12d, %r12d
	je	.L317
	leaq	100(%rsp), %rax
	movw	%r13w, 82(%rsp)
	leaq	144(%rsp), %rdi
	movl	%r10d, %r9d
	movq	%rax, 72(%rsp)
	leaq	104(%rsp), %rax
	movq	%rax, 64(%rsp)
.L309:
	movq	72(%rsp), %rax
	movq	%rdi, 32(%rsp)
	movl	%r14d, %r8d
	movq	%rsi, %rcx
	movq	88(%rsp), %rdx
	movq	%rax, 48(%rsp)
	movq	64(%rsp), %rax
	movq	%rax, 40(%rsp)
	call	cxkey
	testl	%eax, %eax
	jne	.L299
	movl	100(%rsp), %r9d
	testl	%r9d, %r9d
	je	.L311
	movq	16(%rbx), %rax
	movl	16(%rax), %eax
	cmpl	%r9d, %eax
	jb	.L311
	cmpl	%eax, 48(%rbx)
	jnb	.L311
	leal	-1(%r9), %r10d
	movl	$1, %eax
	movl	%r10d, %ecx
	andl	$7, %ecx
	sall	%cl, %eax
	movl	%eax, %ecx
	movl	%r10d, %eax
	shrl	$3, %eax
	addq	40(%rbx), %rax
	movzbl	(%rax), %edx
	testb	%cl, %dl
	jne	.L311
	orl	%ecx, %edx
	movb	%dl, (%rax)
	movq	16(%rbx), %rdx
	movq	24(%rbx), %r8
	movzwl	34(%rdx), %eax
	movzwl	32(%rdx), %ecx
	movq	(%rdx), %r11
	imull	%r10d, %eax
	addl	%ecx, %eax
	movzwl	30(%r8), %ecx
	salq	$4, %rcx
	movzwl	78(%rcx,%rdx), %ecx
	addl	%ecx, %eax
	movzwl	28(%r8), %ecx
	movl	%eax, 84(%rsp)
	movl	%eax, %edx
	movq	%rcx, %r13
	testq	%rcx, %rcx
	je	.L312
	xorl	%eax, %eax
	leaq	(%r11,%rdx), %r10
	jmp	.L313
.L353:
	leaq	1(%rax), %rdx
	cmpq	%rdx, %rcx
	je	.L352
	movq	%rdx, %rax
.L313:
	movzbl	(%r10,%rax), %edx
	cmpb	%dl, (%rdi,%rax)
	je	.L353
.L311:
	movl	$4, %eax
	jmp	.L296
	.p2align 4,,10
	.p2align 3
.L302:
	cmpl	$-1, %r10d
	jne	.L299
	jmp	.L304
.L306:
	testl	%r12d, %r12d
	je	.L299
	movq	24(%rbx), %rax
	xorl	%edx, %edx
	movzwl	28(%rax), %r10d
	movl	$500, %eax
	leal	8(%r10), %r9d
	movq	%r10, %rcx
	divl	%r9d
	cmpl	%r12d, %eax
	jb	.L299
	leal	1(%r8), %eax
	movl	48(%rbx), %r9d
	movl	%eax, 88(%rsp)
.L320:
	leal	8(%r10), %eax
	movl	88(%rsp), %r8d
	movl	%r9d, %r15d
	imull	%edi, %eax
	leal	12(%rax), %r14d
	movl	%eax, %r13d
	addq	%rsi, %r14
	movl	4(%r14,%rcx), %edx
	movq	%rbx, %rcx
	bswap	%edx
	call	cxvisit
	testl	%eax, %eax
	jne	.L296
	movl	48(%rbx), %r9d
	cmpl	%r15d, %r9d
	je	.L299
	movq	24(%rbx), %rcx
	leal	-1(%r9), %edx
	movq	16(%rcx), %r8
	movzwl	28(%rcx), %ecx
	leaq	(%r8,%rdx,8), %r8
	movl	(%r14,%rcx), %edx
	movq	%rcx, %r11
	movl	4(%r8), %r10d
	bswap	%edx
	cmpl	%edx, (%r8)
	jne	.L299
	movq	16(%rbx), %rdx
	movq	(%rdx), %r14
	testq	%rcx, %rcx
	je	.L318
	movl	%r13d, %r8d
	xorl	%edx, %edx
	addq	%r14, %r10
	addq	%rsi, %r8
	jmp	.L319
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L354:
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	je	.L318
.L319:
	movzbl	(%r10,%rdx), %r15d
	cmpb	%r15b, 12(%rdx,%r8)
	je	.L354
	jmp	.L299
.L351:
	movl	%r8d, 52(%rbx)
	jmp	.L308
.L318:
	addl	$1, %edi
	cmpl	%edi, %r12d
	je	.L296
	movzwl	%r11w, %r10d
	jmp	.L320
.L352:
	movl	48(%rbx), %edx
	testl	%edx, %edx
	jne	.L342
.L349:
	movq	16(%r8), %rcx
.L314:
	movl	%edx, %eax
	addl	$1, %r14d
	addl	$1, %edx
	leaq	(%rcx,%rax,8), %rax
	movl	84(%rsp), %ecx
	movl	%r9d, (%rax)
	movl	%ecx, 4(%rax)
	movl	%edx, 48(%rbx)
	cmpl	%r14d, %r12d
	je	.L343
	movzwl	%r13w, %r9d
	jmp	.L309
.L312:
	movl	48(%rbx), %edx
	testl	%edx, %edx
	je	.L349
	movq	16(%r8), %rcx
	leal	-1(%rdx), %eax
	movl	(%rcx,%rax,8), %eax
.L321:
	cmpl	%r9d, %eax
	jb	.L314
	jmp	.L299
.L342:
	movq	16(%r8), %rcx
	leal	-1(%rdx), %r10d
	xorl	%r8d, %r8d
	leaq	(%rcx,%r10,8), %r10
	movl	4(%r10), %r15d
	addq	%r15, %r11
	jmp	.L316
.L315:
	leaq	1(%r8), %r15
	cmpq	%rax, %r8
	je	.L355
	movq	%r15, %r8
.L316:
	movzbl	(%rdi,%r8), %r15d
	cmpb	%r15b, (%r11,%r8)
	je	.L315
	jb	.L314
	jmp	.L299
.L355:
	movl	(%r10), %eax
	jmp	.L321
.L343:
	movzwl	82(%rsp), %r13d
.L317:
	movl	128(%rsp), %edx
	movq	104(%rsp), %rax
	imulq	%r13, %rdx
	subq	$24, %rax
	subq	%rdx, %rax
	movzwl	114(%rsp), %edx
	cmpq	%rdx, %rax
	setne	%al
	movzbl	%al, %eax
	jmp	.L296
	.p2align 4
	.def	cxheader;	.scl	3;	.type	32;	.endef
cxheader:
	movzbl	14(%rcx), %r9d
	movl	$2, %eax
	cmpl	%edx, %r9d
	jne	.L356
	cmpb	$1, 15(%rcx)
	jne	.L356
	cmpw	$1024, 16(%rcx)
	jne	.L356
	cmpw	$512, 18(%rcx)
	jne	.L356
	cmpw	$0, 502(%rcx)
	jne	.L356
	movl	%r8d, %edx
	movl	$20, %eax
	xorl	$1, %edx
	andl	$1, %edx
	.p2align 4
	.p2align 3
.L361:
	cmpb	$0, (%rcx,%rax)
	je	.L358
.L378:
	testb	%dl, %dl
	jne	.L368
	cmpq	$23, %rax
	ja	.L368
	addq	$1, %rax
	cmpb	$0, (%rcx,%rax)
	jne	.L378
.L358:
	addq	$1, %rax
	cmpq	$502, %rax
	jne	.L361
	testl	%r8d, %r8d
	je	.L362
	cmpb	$82, 20(%rcx)
	movl	$2, %eax
	jne	.L356
	cmpb	$67, 21(%rcx)
	jne	.L356
	cmpb	$72, 22(%rcx)
	jne	.L356
	cmpb	$66, 23(%rcx)
	jne	.L356
.L362:
	cmpw	$1, 506(%rcx)
	movl	$2, %eax
	jne	.L356
	movzwl	504(%rcx), %edx
	cmpw	%dx, 510(%rcx)
	jne	.L356
	xorl	%eax, %eax
	cmpw	$0, 508(%rcx)
	setne	%al
	addl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L368:
	movl	$2, %eax
.L356:
	ret
	.p2align 4
	.def	hrdbf_app_order_sync;	.scl	3;	.type	32;	.endef
hrdbf_app_order_sync:
	movl	hrdbf_wa_cur(%rip), %ecx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %rcx, %rdx
	addq	%rax, %rdx
	movq	33248(%rdx), %r8
	movl	33192(%rdx), %r9d
	cmpq	%r9, %r8
	jnb	.L380
	movq	33184(%rdx), %rdx
	movl	(%rdx,%r8,8), %edx
.L381:
	imulq	$33880, %rcx, %rcx
	addq	%rcx, %rax
	cmpq	%r9, %r8
	movq	%rdx, 24(%rax)
	setnb	39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.L380:
	movl	16(%rdx), %edx
	addq	$1, %rdx
	jmp	.L381
	.p2align 4
	.def	hrdbf_app_pad_ll;	.scl	3;	.type	32;	.endef
hrdbf_app_pad_ll:
	pushq	%rbp
	movl	%edx, %r10d
	movq	%rcx, %r9
	movq	%rsp, %rbp
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	movq	%rcx, %rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$32, %rsp
	testq	%rcx, %rcx
	js	.L407
	je	.L408
.L384:
	xorl	%ecx, %ecx
	leaq	-1(%rsp), %rdi
	movabsq	$-3689348814741910323, %rbx
	.p2align 6
	.p2align 4
	.p2align 3
.L387:
	movq	%r9, %rax
	movq	%rcx, %r11
	addq	$1, %rcx
	mulq	%rbx
	movq	%r9, %rax
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %r12
	addq	%r12, %r12
	subq	%r12, %rax
	addl	$48, %eax
	movb	%al, (%rdi,%rcx)
	movq	%r9, %rax
	movq	%rdx, %r9
	cmpq	$9, %rax
	ja	.L387
	testq	%rsi, %rsi
	jns	.L393
	movb	$45, (%r8)
	addq	$2, %r11
	movl	$1, %eax
.L388:
	subq	%r11, %r10
	je	.L386
.L385:
	leaq	(%r8,%rax), %rdx
	leaq	(%r10,%rdx), %r9
	testb	$1, %r10b
	je	.L390
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%r9, %rdx
	je	.L405
	.p2align 4
	.p2align 4
	.p2align 3
.L390:
	movb	$48, (%rdx)
	addq	$2, %rdx
	movb	$48, -1(%rdx)
	cmpq	%r9, %rdx
	jne	.L390
.L405:
	addq	%r10, %rax
.L386:
	movq	%rsp, %r10
	addq	%rax, %r8
	leaq	(%rcx,%r10), %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.L391:
	movzbl	-1(%rdx), %r9d
	subq	$1, %rdx
	addq	$1, %r8
	movb	%r9b, -1(%r8)
	cmpq	%rdx, %r10
	jne	.L391
	leaq	-32(%rbp), %rsp
	addq	%rcx, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L408:
	movb	$48, (%rsp)
	movl	$1, %ecx
	xorl	%eax, %eax
	subq	$1, %r10
	jne	.L385
	jmp	.L386
	.p2align 4,,10
	.p2align 3
.L393:
	movq	%rcx, %r11
	xorl	%eax, %eax
	jmp	.L388
	.p2align 4,,10
	.p2align 3
.L407:
	negq	%r9
	jmp	.L384
	.p2align 4
	.def	hrdbf_app_cursor_replant;	.scl	3;	.type	32;	.endef
hrdbf_app_cursor_replant:
	movl	hrdbf_wa_cur(%rip), %r10d
	leaq	hrdbf_wa_tab(%rip), %r11
	imulq	$33880, %r10, %rax
	addq	%r11, %rax
	movl	33192(%rax), %r8d
	testl	%r8d, %r8d
	je	.L413
	movq	33184(%rax), %r9
	xorl	%eax, %eax
	jmp	.L412
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L415:
	addq	$1, %rax
	cmpq	%r8, %rax
	je	.L410
.L412:
	movl	(%r9,%rax,8), %edx
	cmpq	%rcx, %rdx
	jne	.L415
	imulq	$33880, %r10, %r10
	movq	%rax, 33248(%r11,%r10)
	ret
.L413:
	xorl	%r8d, %r8d
.L410:
	imulq	$33880, %r10, %r10
	movq	%r8, %rax
	movq	%rax, 33248(%r11,%r10)
	ret
	.p2align 4
	.def	hrntx_file_close;	.scl	3;	.type	32;	.endef
hrntx_file_close:
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$40, %rsp
	movq	$0, (%rcx)
	movq	$0, 8(%rcx)
	movq	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	movq	64(%rcx), %rcx
	testq	%rcx, %rcx
	je	.L419
	movq	$0, 64(%rbx)
	call	*__imp_CloseHandle(%rip)
	testl	%eax, %eax
	je	.L432
.L419:
	xorl	%esi, %esi
.L418:
	movq	32(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L420
	xorl	%edx, %edx
	movl	$32768, %r8d
	call	*__imp_VirtualFree(%rip)
	testl	%eax, %eax
	jne	.L433
	movl	$7, %esi
.L420:
	movq	40(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L416
	xorl	%edx, %edx
	movl	$32768, %r8d
	call	*__imp_VirtualFree(%rip)
	testl	%eax, %eax
	je	.L424
	movq	$0, 40(%rbx)
	movq	$0, 56(%rbx)
.L416:
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
	.p2align 3
.L433:
	movq	$0, 32(%rbx)
	movq	$0, 48(%rbx)
	jmp	.L420
	.p2align 4,,10
	.p2align 3
.L432:
	movl	$7, %esi
	jmp	.L418
	.p2align 4,,10
	.p2align 3
.L424:
	movl	$7, %esi
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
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
	movq	33000(%rcx), %rcx
	call	*__imp_SetFilePointerEx(%rip)
	testl	%eax, %eax
	je	.L435
	movq	__imp_WriteFile(%rip), %rbp
	leaq	60(%rsp), %r12
	testq	%rbx, %rbx
	jne	.L438
	jmp	.L440
	.p2align 4,,10
	.p2align 3
.L452:
	movl	60(%rsp), %eax
	testl	%eax, %eax
	je	.L435
	cmpq	%rax, %rbx
	jb	.L435
	addq	%rax, %rsi
	subq	%rax, %rbx
	je	.L440
.L438:
	movq	33000(%rdi), %rcx
	movq	%r12, %r9
	movl	%ebx, %r8d
	movq	%rsi, %rdx
	movl	$0, 60(%rsp)
	movq	$0, 32(%rsp)
	call	*%rbp
	testl	%eax, %eax
	jne	.L452
.L435:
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
.L440:
	addq	$64, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4
	.def	hrdbf_app_write;	.scl	3;	.type	32;	.endef
hrdbf_app_write:
	pushq	%rsi
	movq	%rcx, %rsi
	pushq	%rbx
	xorl	%ebx, %ebx
	subq	$72, %rsp
	cmpb	$0, (%rcx)
	je	.L454
	.p2align 4
	.p2align 4
	.p2align 3
.L455:
	addq	$1, %rbx
	cmpb	$0, (%rsi,%rbx)
	jne	.L455
.L454:
	movl	$-12, %ecx
	call	*__imp_GetStdHandle(%rip)
	leaq	60(%rsp), %r9
	movl	%ebx, %r8d
	movq	%rsi, %rdx
	movq	$0, 32(%rsp)
	movq	%rax, %rcx
	call	*__imp_WriteFile(%rip)
	addq	$72, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4
	.def	cxmark.isra.0;	.scl	3;	.type	32;	.endef
cxmark.isra.0:
	movq	%rcx, %rax
	movl	%edx, %ecx
	shrl	$3, %edx
	movl	$1, %r8d
	addq	%rdx, %rax
	andl	$7, %ecx
	movzbl	(%rax), %edx
	sall	%cl, %r8d
	testb	%r8b, %dl
	jne	.L459
	orl	%r8d, %edx
	movb	%dl, (%rax)
.L459:
	ret
	.p2align 4
	.globl	hrcdx_open
	.def	hrcdx_open;	.scl	2;	.type	32;	.endef
hrcdx_open:
	pushq	%rbp
	leaq	-2048(%r8), %rax
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$992, %rsp
	movq	$0, (%rcx)
	movq	$512, 120(%rsp)
	movq	$0, 8(%rcx)
	movq	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	cmpq	$67106816, %rax
	ja	.L465
	movq	%rdx, %rdi
	testq	%rdx, %rdx
	je	.L465
	movq	%r8, %rsi
	testl	$511, %r8d
	jne	.L465
	movq	%r9, %r12
	testq	%r9, %r9
	je	.L465
	cmpb	$0, 40(%r9)
	je	.L465
	movq	%rcx, %rbx
	movl	$1, %r8d
	movl	$224, %edx
	movq	%rdi, %rcx
	call	cxheader
	testl	%eax, %eax
	jne	.L466
	cmpw	$10, 12(%rdi)
	jne	.L466
	cmpw	$1, 510(%rdi)
	jne	.L466
	cmpb	$0, 512(%rdi)
	jne	.L466
	movl	(%rdi), %r13d
	cmpl	$1023, %r13d
	jbe	.L465
	testl	$511, %r13d
	jne	.L465
	movl	%r13d, %eax
	leaq	-512(%rsi), %r14
	cmpq	%rax, %r14
	jb	.L465
	leaq	(%rdi,%rax), %r10
	cmpw	$3, (%r10)
	jne	.L466
	cmpw	$1, 2(%rdi,%rax)
	jne	.L466
	cmpl	$-1, 4(%rdi,%rax)
	jne	.L465
	cmpl	$-1, 8(%rdi,%rax)
	jne	.L465
	leaq	128(%rsp), %r11
	movl	$10, %edx
	movq	%r10, %rcx
	movq	%r11, %r8
	movq	%r11, 104(%rsp)
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L465
	leaq	116(%rsp), %rax
	movq	104(%rsp), %rdx
	xorl	%r8d, %r8d
	movq	%r10, %rcx
	movq	%rax, 48(%rsp)
	leaq	160(%rsp), %r15
	leaq	120(%rsp), %rax
	movl	$10, %r9d
	movq	%rax, 40(%rsp)
	movq	%r15, 32(%rsp)
	call	cxkey
	testl	%eax, %eax
	jne	.L465
	movl	144(%rsp), %eax
	leal	24(%rax), %edx
	movq	120(%rsp), %rax
	subq	%rdx, %rax
	movzwl	130(%rsp), %edx
	cmpq	%rdx, %rax
	jne	.L465
	movl	116(%rsp), %r10d
	cmpl	$1023, %r10d
	jbe	.L465
	testl	$511, %r10d
	jne	.L465
	movl	%r10d, %r11d
	cmpq	%r11, %r14
	jb	.L465
	leaq	-1024(%rsi), %rax
	cmpq	%r11, %rax
	jb	.L465
	cmpl	%r13d, %r10d
	je	.L465
	leal	512(%r10), %r9d
	cmpl	%r13d, %r9d
	je	.L465
	movabsq	$-8646911293074243583, %rcx
	xorl	%eax, %eax
	jmp	.L467
.L530:
	xorl	%r14d, %r14d
	btq	%rdx, %rcx
	setnc	%r14b
	testq	%r14, %r14
	jne	.L466
	addq	$1, %rax
	cmpq	$10, %rax
	je	.L529
.L467:
	movzbl	(%r15,%rax), %edx
	subl	$32, %edx
	cmpb	$63, %dl
	jbe	.L530
	.p2align 4
	.p2align 3
.L466:
	movl	$2, %eax
	jmp	.L461
	.p2align 4,,10
	.p2align 3
.L465:
	movl	$1, %eax
.L461:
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
.L529:
	leaq	(%rdi,%r11), %rax
	xorl	%r8d, %r8d
	movl	$96, %edx
	movl	%r9d, 104(%rsp)
	movq	%rax, %rcx
	movq	%rax, 72(%rsp)
	call	cxheader
	movl	104(%rsp), %r9d
	testl	%eax, %eax
	jne	.L466
	movzwl	510(%rdi,%r11), %eax
	leaq	-2(%rax), %rdx
	cmpq	$254, %rdx
	ja	.L466
	leaq	(%r9,%rax), %rdx
	cmpb	$0, -1(%rdi,%rdx)
	jne	.L466
	cmpb	$0, (%rdi,%rdx)
	jne	.L466
	leaq	(%rdi,%r9), %rcx
	subq	$1, %rax
	xorl	%edx, %edx
	movq	%rcx, 80(%rsp)
.L469:
	movq	80(%rsp), %rcx
	cmpb	$0, (%rcx,%rdx)
	je	.L466
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jb	.L469
	movzwl	36(%r12), %r8d
	movq	%r14, 88(%rsp)
	movq	%r12, %r15
	xorl	%r9d, %r9d
	movl	%r10d, %r14d
	movzwl	%r8w, %ecx
.L470:
	cmpq	%rcx, %r9
	jnb	.L466
	movq	%r9, 104(%rsp)
	xorl	%edx, %edx
	movq	%rcx, 96(%rsp)
.L480:
	movzbl	64(%r15,%rdx), %r9d
	testb	%r9b, %r9b
	je	.L524
	leal	-97(%r9), %r10d
	cmpb	$25, %r10b
	ja	.L474
	subl	$32, %r9d
.L474:
	movq	80(%rsp), %r10
	movzbl	(%r10,%rdx), %r10d
	leal	-97(%r10), %ecx
	cmpb	$25, %cl
	ja	.L475
	subl	$32, %r10d
.L475:
	cmpb	%r9b, %r10b
	jne	.L524
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jnb	.L471
	cmpq	$11, %rdx
	jne	.L480
	movq	104(%rsp), %r9
	movq	96(%rsp), %rcx
	cmpq	$11, %rax
	jne	.L477
.L525:
	movl	%r14d, %r10d
	movq	88(%rsp), %r14
	cmpl	%r9d, %r8d
	je	.L466
	movq	%r9, %r8
	salq	$4, %r8
	addq	%r12, %r8
	cmpb	$67, 75(%r8)
	jne	.L466
	movzbl	76(%r8), %eax
	cmpb	$-16, %al
	ja	.L494
	cmpw	12(%rdi,%r11), %ax
	jne	.L466
	movl	16(%r12), %eax
	cmpq	%rax, 56(%rbp)
	jb	.L498
	cmpq	$0, 48(%rbp)
	jne	.L499
	testl	%eax, %eax
	jne	.L498
.L499:
	movq	%rsi, %r11
	addq	$7, %rax
	shrq	$9, %r11
	shrq	$3, %rax
	addq	$7, %r11
	shrq	$3, %r11
	cmpq	$0, 64(%rbp)
	je	.L498
	addq	%r11, %rax
	cmpq	%rax, 72(%rbp)
	jb	.L498
	xorl	%edx, %edx
.L482:
	movq	64(%rbp), %rcx
	movb	$0, (%rcx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.L482
	movzbl	(%rcx), %eax
	testb	$1, %al
	jne	.L483
	orl	$1, %eax
	movb	%al, (%rcx)
.L483:
	testb	$2, %al
	jne	.L484
	movq	64(%rbp), %rcx
	orl	$2, %eax
	movb	%al, (%rcx)
.L484:
	movq	64(%rbp), %rcx
	movl	%r13d, %edx
	movq	%r8, 104(%rsp)
	shrl	$9, %r10d
	shrl	$9, %edx
	call	cxmark.isra.0
	movq	64(%rbp), %rcx
	movl	%r10d, %edx
	call	cxmark.isra.0
	movq	64(%rbp), %rcx
	leal	1(%r10), %edx
	call	cxmark.isra.0
	movq	(%r12), %rax
	xorl	%r8d, %r8d
	movq	%rdi, 416(%rsp)
	movq	%r12, 432(%rsp)
	leaq	672(%rsp), %rdx
	movq	%rax, (%rbx)
	movq	8(%r12), %rax
	movl	%r8d, 24(%rbx)
	movq	104(%rsp), %r8
	movq	%rax, 8(%rbx)
	movq	48(%rbp), %rax
	movq	%rbx, 440(%rsp)
	movq	%rax, 16(%rbx)
	movzbl	76(%r8), %eax
	movw	%r9w, 30(%rbx)
	movw	%ax, 28(%rbx)
	movq	64(%rbp), %rax
	movq	%rsi, 424(%rsp)
	leaq	416(%rsp), %rsi
	addq	%rax, %r11
	movq	%rax, 448(%rsp)
	movl	$4294967295, %eax
	movq	%r11, 456(%rsp)
	salq	$32, %rax
	movq	%rax, 464(%rsp)
	movq	%rsi, %rax
.L485:
	xorl	%ecx, %ecx
	addq	$4, %rax
	movl	%ecx, 308(%rax)
	movl	%ecx, 52(%rax)
	cmpq	%rdx, %rax
	jne	.L485
	movq	72(%rsp), %rax
	xorl	%r8d, %r8d
	movq	%rsi, %rcx
	movl	(%rax), %edx
	call	cxvisit
	testl	%eax, %eax
	je	.L531
.L486:
	xorl	%edx, %edx
	movq	%rdx, (%rbx)
	movq	%rdx, 8(%rbx)
	movq	%rdx, 16(%rbx)
	movq	%rdx, 24(%rbx)
	jmp	.L461
.L524:
	movq	104(%rsp), %r9
	movq	96(%rsp), %rcx
	cmpq	%rdx, %rax
	jne	.L477
.L492:
	cmpb	$0, 64(%r15,%rax)
	je	.L525
.L477:
	addq	$1, %r9
	addq	$16, %r15
	jmp	.L470
.L498:
	movl	$3, %eax
	jmp	.L461
.L471:
	movq	104(%rsp), %r9
	movq	96(%rsp), %rcx
	jne	.L477
	cmpq	$11, %rax
	jne	.L492
	jmp	.L525
.L494:
	movl	$5, %eax
	jmp	.L461
.L531:
	xorl	%eax, %eax
	movl	464(%rsp), %edx
	cmpl	16(%r12), %edx
	setne	%al
	sall	$2, %eax
	jmp	.L487
.L489:
	movl	56(%rsi,%r14,4), %eax
	testl	%eax, %eax
	je	.L488
	xorl	%eax, %eax
	cmpl	$-1, 312(%rsi,%r14,4)
	setne	%al
.L488:
	addq	$1, %r14
.L487:
	testl	%eax, %eax
	jne	.L486
	cmpq	$64, %r14
	jne	.L489
	testl	%eax, %eax
	jne	.L486
	movl	%edx, 24(%rbx)
	jmp	.L461
	.p2align 4
	.def	hrdbfw_release.isra.0;	.scl	3;	.type	32;	.endef
hrdbfw_release.isra.0:
	movl	$32768, %r8d
	xorl	%edx, %edx
	jmp	*__imp_VirtualFree(%rip)
	.p2align 4
	.def	put_number.isra.0;	.scl	3;	.type	32;	.endef
put_number.isra.0:
	movl	%edx, %r10d
	movl	$3, %eax
	movl	48(%rsp), %edx
	cmpb	$78, %r10b
	jne	.L533
	movzwl	%r9w, %r9d
	movzbl	%r8b, %eax
	addq	%r9, %rcx
	cmpl	%edx, %eax
	jb	.L564
	subl	%edx, %eax
	movl	%eax, %r8d
	je	.L539
	movl	%r8d, %r10d
	movq	%rcx, %rax
	leaq	(%r10,%rcx), %r9
	andl	$1, %r10d
	je	.L540
	leaq	1(%rcx), %rax
	movb	$32, (%rcx)
	cmpq	%r9, %rax
	je	.L539
	.p2align 4
	.p2align 4
	.p2align 3
.L540:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%r9, %rax
	jne	.L540
.L539:
	testl	%edx, %edx
	je	.L538
	movq	40(%rsp), %rax
	movl	%edx, %edx
	addq	40(%rsp), %rdx
	subl	%eax, %r8d
	.p2align 5
	.p2align 4
	.p2align 3
.L541:
	movzbl	(%rax), %r10d
	leal	(%r8,%rax), %r9d
	addq	$1, %rax
	movb	%r10b, (%rcx,%r9)
	cmpq	%rdx, %rax
	jne	.L541
.L538:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L533:
	ret
	.p2align 4,,10
	.p2align 3
.L564:
	movzbl	%r8b, %r8d
	addq	%rcx, %r8
	testl	%eax, %eax
	je	.L538
	movq	%r8, %rax
	subq	%rcx, %rax
	testb	$1, %al
	je	.L537
	movb	$42, (%rcx)
	addq	$1, %rcx
	cmpq	%r8, %rcx
	je	.L538
	.p2align 4
	.p2align 4
	.p2align 3
.L537:
	movb	$42, (%rcx)
	addq	$2, %rcx
	movb	$42, -1(%rcx)
	cmpq	%r8, %rcx
	jne	.L537
	jmp	.L538
	.p2align 4
	.def	hrdbf_write_number_scaled.part.0;	.scl	3;	.type	32;	.endef
hrdbf_write_number_scaled.part.0:
	pushq	%rbp
	movl	$4, %eax
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$160, %rsp
	movzbl	13(%rdx), %r12d
	cmpb	$17, %r12b
	ja	.L565
	movq	%rcx, %r13
	movq	%r8, %rcx
	movzbl	12(%rdx), %r8d
	movq	%rdx, %rbx
	cmpb	%r8b, %r12b
	jnb	.L592
	cmpl	$17, %r9d
	ja	.L592
	xorl	%r11d, %r11d
	testq	%rcx, %rcx
	jns	.L567
	negq	%rcx
	movl	$1, %r11d
.L567:
	movzbl	%r12b, %r14d
	cmpl	%r9d, %r14d
	jnb	.L568
	subl	%r14d, %r9d
	xorl	%eax, %eax
	movl	$1, %r10d
	.p2align 4
	.p2align 4
	.p2align 3
.L569:
	leaq	(%r10,%r10,4), %r10
	addl	$1, %eax
	addq	%r10, %r10
	cmpl	%eax, %r9d
	jne	.L569
	movq	%rcx, %rax
	xorl	%edx, %edx
	divq	%r10
	shrq	%r10
	movq	%rax, %rcx
	cmpq	%r10, %rdx
	sbbq	$-1, %rcx
.L570:
	leaq	48(%rsp), %r10
	xorl	%r9d, %r9d
	movabsq	$-3689348814741910323, %rdi
	.p2align 6
	.p2align 4
	.p2align 3
.L574:
	movq	%rcx, %rax
	movl	%r9d, %esi
	addq	$1, %r10
	addl	$1, %r9d
	mulq	%rdi
	movq	%rcx, %rax
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %r15
	addq	%r15, %r15
	subq	%r15, %rax
	movq	%rcx, %r15
	movq	%rdx, %rcx
	addl	$48, %eax
	movb	%al, -1(%r10)
	cmpq	$9, %r15
	ja	.L574
	cmpl	%r9d, %r14d
	jb	.L575
	movzbl	%r8b, %edx
	leal	2(%r11,%r14), %ecx
	cmpl	%ecx, %edx
	jb	.L576
	movl	$1, %edx
	testl	%r11d, %r11d
	je	.L578
	movl	%r11d, %r10d
	jmp	.L577
	.p2align 4,,10
	.p2align 3
.L592:
	movl	$4, %eax
.L565:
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
.L568:
	cmpl	%r14d, %r9d
	jnb	.L570
	movabsq	$1844674407370955161, %rdx
	movl	%r14d, %r10d
	xorl	%eax, %eax
	subl	%r9d, %r10d
	jmp	.L573
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L571:
	leaq	(%rcx,%rcx,4), %rcx
	addl	$1, %eax
	addq	%rcx, %rcx
	cmpl	%eax, %r10d
	je	.L570
.L573:
	cmpq	%rcx, %rdx
	jnb	.L571
	movzwl	14(%rbx), %eax
	leaq	0(%r13,%rax), %rdx
	leal	-1(%r8), %eax
	andl	$1, %eax
	movb	$42, (%rdx)
	movl	%eax, %ecx
	movl	$1, %eax
	cmpl	%r8d, %eax
	jnb	.L582
	testl	%ecx, %ecx
	je	.L572
	movl	$2, %eax
	movb	$42, 1(%rdx)
	cmpl	%r8d, %eax
	jnb	.L582
	.p2align 5
	.p2align 4
	.p2align 3
.L572:
	movb	$42, (%rdx,%rax)
	addq	$2, %rax
	movb	$42, -1(%rax,%rdx)
	cmpl	%r8d, %eax
	jb	.L572
.L582:
	xorl	%eax, %eax
	jmp	.L565
	.p2align 4,,10
	.p2align 3
.L575:
	movl	%r9d, %r10d
	subl	%r14d, %r10d
	testb	%r12b, %r12b
	jne	.L624
	xorl	%ecx, %ecx
.L579:
	addl	%r10d, %ecx
	movzbl	%r8b, %edx
	addl	%r11d, %ecx
	cmpl	%ecx, %edx
	jb	.L576
	movl	$1, %edx
	testl	%r11d, %r11d
	je	.L583
.L577:
	movb	$45, 96(%rsp)
	movl	$2, %edx
	movl	$1, %r11d
.L583:
	cmpl	%r9d, %r14d
	jnb	.L578
	leal	(%r11,%r10), %edx
	addl	%r11d, %esi
	jmp	.L585
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L625:
	movl	%esi, %eax
	movl	%ecx, %r11d
	subl	%ecx, %eax
	movzbl	48(%rsp,%rax), %eax
.L585:
	leal	1(%r11), %ecx
	movl	%r11d, %r11d
	movb	%al, 96(%rsp,%r11)
	cmpl	%ecx, %edx
	jne	.L625
	testb	%r12b, %r12b
	jne	.L586
.L587:
	movzbl	11(%rbx), %eax
	movl	%edx, 40(%rsp)
	leaq	96(%rsp), %rdx
	movq	%r13, %rcx
	movq	%rdx, 32(%rsp)
	movzwl	14(%rbx), %r9d
	movl	%eax, %edx
	call	put_number.isra.0
	jmp	.L565
	.p2align 4,,10
	.p2align 3
.L576:
	movzwl	14(%rbx), %eax
	leaq	0(%r13,%rax), %rcx
	leal	-1(%rdx), %eax
	andl	$1, %eax
	movb	$42, (%rcx)
	movl	%eax, %r8d
	movl	$1, %eax
	cmpl	%edx, %eax
	jnb	.L582
	testl	%r8d, %r8d
	je	.L581
	movl	$2, %eax
	movb	$42, 1(%rcx)
	cmpl	%edx, %eax
	jnb	.L582
	.p2align 5
	.p2align 4
	.p2align 3
.L581:
	movb	$42, (%rcx,%rax)
	addq	$2, %rax
	movb	$42, -1(%rax,%rcx)
	cmpl	%edx, %eax
	jb	.L581
	xorl	%eax, %eax
	jmp	.L565
	.p2align 4,,10
	.p2align 3
.L578:
	movl	%r11d, %r11d
	movb	$48, 96(%rsp,%r11)
.L586:
	cmpl	%r9d, %r14d
	movl	%edx, %ecx
	leal	1(%rdx), %eax
	cmovbe	%r14d, %r9d
	movb	$46, 96(%rsp,%rcx)
	subl	%r9d, %r14d
	je	.L588
	leal	1(%rdx,%r14), %r10d
	movl	%eax, %edx
	.p2align 4
	.p2align 4
	.p2align 3
.L589:
	movl	%edx, %ecx
	addl	$1, %edx
	movb	$48, 96(%rsp,%rcx)
	cmpl	%edx, %r10d
	jne	.L589
	addl	%r14d, %eax
.L588:
	leal	(%r9,%rax), %edx
	leal	-1(%r9,%rax), %r10d
	.p2align 5
	.p2align 4
	.p2align 3
.L590:
	movl	%r10d, %r9d
	movl	%eax, %ecx
	subl	%eax, %r9d
	addl	$1, %eax
	movzbl	48(%rsp,%r9), %r9d
	movb	%r9b, 96(%rsp,%rcx)
	cmpl	%eax, %edx
	jne	.L590
	jmp	.L587
.L624:
	leal	1(%r14), %ecx
	jmp	.L579
	.p2align 4
	.def	bn_shr_round;	.scl	3;	.type	32;	.endef
bn_shr_round:
	pushq	%r12
	movq	%rcx, %r8
	movl	%edx, %r11d
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movl	288(%rcx), %edi
	movl	%edi, %r10d
	sall	$5, %r10d
	cmpl	%r10d, %edx
	jnb	.L669
	leal	-1(%rdx), %ebx
	movl	%ebx, %eax
	shrl	$5, %eax
	movl	(%rcx,%rax,4), %esi
	xorl	%eax, %eax
.L633:
	cmpl	%eax, %ebx
	je	.L670
.L637:
	cmpl	%r10d, %eax
	jb	.L634
	addl	$1, %eax
	cmpl	%eax, %ebx
	jne	.L637
.L670:
	xorl	%r9d, %r9d
	cmpl	$31, %r11d
	jbe	.L639
.L638:
	movl	%r11d, %ebp
	shrl	$5, %ebp
	cmpl	%edi, %ebp
	jnb	.L644
	leal	-1(%rdi), %edx
	movq	%r8, %rax
	movl	%ebp, %ecx
	subl	%ebp, %edx
	leaq	4(%r8,%rdx,4), %r10
	.p2align 4
	.p2align 4
	.p2align 3
.L643:
	movl	(%rax,%rcx,4), %edx
	addq	$4, %rax
	movl	%edx, -4(%rax)
	cmpq	%r10, %rax
	jne	.L643
.L644:
	movl	%edi, %eax
	subl	%ebp, %eax
	movl	%eax, 288(%r8)
	cmpl	%edi, %eax
	jnb	.L642
	movl	%eax, %edx
	leal	-1(%rbp), %ecx
	leaq	(%r8,%rdx,4), %rax
	addq	%rcx, %rdx
	leaq	4(%r8,%rdx,4), %rdx
	movq	%rdx, %rcx
	subq	%rax, %rcx
	andl	$4, %ecx
	je	.L645
	movl	$0, (%rax)
	addq	$4, %rax
	cmpq	%rdx, %rax
	je	.L642
	.p2align 5
	.p2align 4
	.p2align 3
.L645:
	movl	$0, (%rax)
	addq	$8, %rax
	movl	$0, -4(%rax)
	cmpq	%rdx, %rax
	jne	.L645
.L642:
	andl	$31, %r11d
	jne	.L671
.L649:
	xorl	%eax, %eax
	btl	%ebx, %esi
	popq	%rbx
	popq	%rsi
	setc	%al
	popq	%rdi
	popq	%rbp
	leal	(%r9,%rax,2), %ecx
	popq	%r12
	movl	%ecx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L634:
	movl	%eax, %edx
	xorl	%r9d, %r9d
	shrl	$5, %edx
	movl	(%r8,%rdx,4), %edx
	btl	%eax, %edx
	setc	%r9b
	addl	$1, %eax
	testl	%r9d, %r9d
	je	.L633
	cmpl	$31, %r11d
	ja	.L638
	jmp	.L639
.L671:
	movl	288(%r8), %edi
	.p2align 4
	.p2align 3
.L639:
	leal	-1(%rdi), %r12d
	cmpl	$1, %edi
	jbe	.L646
	movl	$32, %ebp
	leal	-2(%rdi), %edx
	movq	%r8, %rax
	subl	%r11d, %ebp
	leaq	4(%r8,%rdx,4), %rdi
	.p2align 5
	.p2align 4
	.p2align 3
.L647:
	movl	(%rax), %edx
	movl	4(%rax), %r10d
	movl	%r11d, %ecx
	addq	$4, %rax
	shrl	%cl, %edx
	movl	%ebp, %ecx
	sall	%cl, %r10d
	orl	%r10d, %edx
	movl	%edx, -4(%rax)
	cmpq	%rax, %rdi
	jne	.L647
	movl	%r12d, %edx
	movl	%r11d, %ecx
	movl	(%r8,%rdx,4), %eax
	shrl	%cl, %eax
	movl	%eax, (%r8,%rdx,4)
	testl	%eax, %eax
	jne	.L649
	movl	%r12d, 288(%r8)
	jmp	.L649
	.p2align 4,,10
	.p2align 3
.L669:
	xorl	%ecx, %ecx
	testl	%r10d, %r10d
	je	.L628
	xorl	%r9d, %r9d
	xorl	%eax, %eax
	.p2align 6
	.p2align 4
	.p2align 3
.L630:
	movl	%eax, %edx
	shrl	$5, %edx
	movl	(%r8,%rdx,4), %edx
	btl	%eax, %edx
	setc	%dl
	movzbl	%dl, %edx
	testl	%edx, %edx
	je	.L629
	movl	%edx, %ecx
	movl	%eax, %r9d
.L629:
	addl	$1, %eax
	cmpl	%eax, %r10d
	jne	.L630
	testl	%ecx, %ecx
	je	.L628
	xorl	%ebx, %ebx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L631:
	movl	%eax, %edx
	shrl	$5, %edx
	movl	(%r8,%rdx,4), %edx
	btl	%eax, %edx
	setc	%dl
	addl	$1, %eax
	movzbl	%dl, %edx
	addl	%edx, %ebx
	cmpl	%eax, %r10d
	jne	.L631
	subl	$1, %r11d
	cmpl	%r11d, %r9d
	jb	.L628
	cmpl	%r9d, %r11d
	movl	$3, %ecx
	sete	%dl
	xorl	%eax, %eax
	cmpl	$1, %ebx
	sete	%al
	andl	%edx, %eax
	subl	%eax, %ecx
.L628:
	popq	%rbx
	movl	%ecx, %eax
	popq	%rsi
	movl	$0, (%r8)
	movl	$1, 288(%r8)
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
.L646:
	movl	%r11d, %ecx
	shrl	%cl, (%r8,%r12,4)
	jmp	.L649
	.p2align 4
	.def	fdec;	.scl	3;	.type	32;	.endef
fdec:
	movabsq	$-3689348814741910323, %r9
	pushq	%rbp
	xorl	%r10d, %r10d
	movq	%rsp, %rbp
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$48, %rsp
	.p2align 6
	.p2align 4
	.p2align 3
.L673:
	movq	%rcx, %rax
	movq	%rcx, %r8
	mulq	%r9
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %r8
	movl	%r10d, %eax
	addl	$1, %r10d
	addl	$48, %r8d
	movb	%r8b, 16(%rsp,%rax)
	movq	%rcx, %rax
	movq	%rdx, %rcx
	cmpq	$9, %rax
	jbe	.L681
	cmpl	$20, %r10d
	jne	.L673
.L681:
	leaq	fsink(%rip), %rbx
	movl	fsink_len(%rip), %edx
	leaq	14(%rsp), %rsi
	leaq	159(%rbx), %r9
	.p2align 4
	.p2align 3
.L679:
	leaq	(%rbx,%rdx), %rax
	movb	%r8b, 14(%rsp)
	leal	-1(%r10), %r11d
	movq	%rsi, %rdx
	movb	$0, 15(%rsp)
	cmpq	%r9, %rax
	jb	.L675
	jmp	.L676
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L677:
	movb	%r8b, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %rcx
	cmpq	%r9, %rax
	jnb	.L676
	movzbl	1(%rdx), %r8d
	movq	%rcx, %rdx
.L675:
	testb	%r8b, %r8b
	jne	.L677
.L676:
	movb	$0, (%rax)
	subq	%rbx, %rax
	movl	%eax, %edx
	testl	%r11d, %r11d
	je	.L678
	leal	-2(%r10), %eax
	movl	%r11d, %r10d
	movzbl	16(%rsp,%rax), %r8d
	jmp	.L679
	.p2align 4,,10
	.p2align 3
.L678:
	movl	%eax, fsink_len(%rip)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4
	.def	hrdbf_app_exit;	.scl	3;	.type	32;	.endef
hrdbf_app_exit:
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	leaq	33168+hrdbf_wa_tab(%rip), %rbx
	leaq	271040(%rbx), %rsi
	subq	$40, %rsp
	movq	__imp_CloseHandle(%rip), %rbp
	movq	__imp_VirtualFree(%rip), %rdi
	.p2align 4
	.p2align 3
.L693:
	movq	%rbx, %rcx
	call	hrntx_file_close
	movq	-168(%rbx), %rcx
	xorl	%eax, %eax
	movq	$0, -33168(%rbx)
	movq	$0, -33160(%rbx)
	movl	$0, -33152(%rbx)
	movq	$0, -33144(%rbx)
	movw	%ax, -33132(%rbx)
	movb	$0, -33128(%rbx)
	movq	$0, -33120(%rbx)
	movq	$0, -33112(%rbx)
	movb	$1, -33130(%rbx)
	movb	$1, -33129(%rbx)
	movl	$0, -176(%rbx)
	testq	%rcx, %rcx
	je	.L689
	movq	$0, -168(%rbx)
	call	*%rbp
.L689:
	movq	-208(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L691
	xorl	%edx, %edx
	movl	$32768, %r8d
	call	*%rdi
	testl	%eax, %eax
	je	.L691
	movq	$0, -208(%rbx)
	movq	$0, -200(%rbx)
.L691:
	addq	$33880, %rbx
	cmpq	%rsi, %rbx
	jne	.L693
	movl	$1, %ecx
	call	*__imp_ExitProcess(%rip)
	.p2align 4
	.def	hrdbf_app_fail;	.scl	3;	.type	32;	.endef
hrdbf_app_fail:
	subq	$40, %rsp
	call	hrdbf_app_write
	call	hrdbf_app_exit
	.section .rdata,"dr"
.LC1:
	.ascii " (win32 error \0"
	.text
	.p2align 4
	.def	werr;	.scl	3;	.type	32;	.endef
werr:
	pushq	%rsi
	leaq	fsink(%rip), %rsi
	pushq	%rbx
	movq	%rsi, %rax
	leaq	159(%rsi), %rbx
	subq	$40, %rsp
	jmp	.L705
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L707:
	movb	%r8b, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%rbx, %rax
	jnb	.L706
.L705:
	movzbl	(%rcx), %r8d
	testb	%r8b, %r8b
	jne	.L707
.L706:
	movb	$0, (%rax)
	subl	%esi, %eax
	leaq	(%rsi,%rax), %r8
	cmpq	%rbx, %r8
	jnb	.L708
	leaq	.LC1(%rip), %rax
	movl	$32, %r9d
	.p2align 5
	.p2align 4
	.p2align 3
.L710:
	movb	%r9b, (%r8)
	addq	$1, %r8
	movq	%rax, %r9
	addq	$1, %rax
	cmpq	%rbx, %r8
	jnb	.L716
	movzbl	1(%r9), %r9d
	testb	%r9b, %r9b
	jne	.L710
.L716:
	movq	%r8, %rax
	subq	%rsi, %rax
.L708:
	movb	$0, (%r8)
	movl	%edx, %ecx
	movl	%eax, fsink_len(%rip)
	call	fdec
	movl	fsink_len(%rip), %eax
	addq	%rsi, %rax
	cmpq	%rbx, %rax
	jnb	.L712
	movb	$41, (%rax)
	addq	$1, %rax
.L712:
	movb	$0, (%rax)
	subq	%rsi, %rax
	movl	%eax, fsink_len(%rip)
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4
	.def	ddec;	.scl	3;	.type	32;	.endef
ddec:
	pushq	%rbp
	movq	%rcx, %r9
	movq	%rdx, %r8
	xorl	%r10d, %r10d
	movabsq	$-3689348814741910323, %r11
	movq	%rsp, %rbp
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$48, %rsp
	.p2align 6
	.p2align 4
	.p2align 3
.L718:
	movq	%r8, %rax
	movq	%r8, %rcx
	mulq	%r11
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
	jbe	.L729
	cmpl	$20, %r10d
	jne	.L718
.L729:
	leaq	32959(%r9), %r8
	leaq	32800(%r9), %rbx
	leaq	14(%rsp), %rsi
	.p2align 4
	.p2align 3
.L727:
	movb	%cl, 14(%rsp)
	leal	-1(%r10), %r11d
	movq	%rbx, %rax
	movb	$0, 15(%rsp)
	cmpq	%r8, %rbx
	jb	.L720
	jmp	.L721
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L723:
	addq	$1, %rax
	cmpq	%r8, %rax
	jnb	.L721
.L720:
	cmpb	$0, (%rax)
	jne	.L723
	cmpq	%r8, %rax
	jnb	.L721
	movq	%rsi, %rdx
	jmp	.L722
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L725:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %r9
	cmpq	%r8, %rax
	jnb	.L721
	movzbl	1(%rdx), %ecx
	movq	%r9, %rdx
.L722:
	testb	%cl, %cl
	jne	.L725
.L721:
	movb	$0, (%rax)
	testl	%r11d, %r11d
	je	.L717
	leal	-2(%r10), %eax
	movl	%r11d, %r10d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.L727
.L717:
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4
	.def	dname;	.scl	3;	.type	32;	.endef
dname:
	pushq	%rbx
	xorl	%r11d, %r11d
	movl	$63, %ebx
	leaq	32959(%rcx), %r10
	subq	$16, %rsp
	.p2align 4
	.p2align 3
.L739:
	movl	%r11d, %eax
	movzbl	(%rdx,%rax), %r8d
	testb	%r8b, %r8b
	je	.L738
	leal	-32(%r8), %eax
	movb	$0, 15(%rsp)
	cmpb	$95, %al
	leaq	32800(%rcx), %rax
	cmovnb	%ebx, %r8d
	movb	%r8b, 14(%rsp)
	cmpq	%r10, %rax
	jb	.L741
	jmp	.L742
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L744:
	addq	$1, %rax
	cmpq	%r10, %rax
	jnb	.L742
.L741:
	cmpb	$0, (%rax)
	jne	.L744
	cmpq	%r10, %rax
	jnb	.L742
	leaq	14(%rsp), %r9
	.p2align 5
	.p2align 4
	.p2align 3
.L743:
	movb	%r8b, (%rax)
	addq	$1, %rax
	movq	%r9, %r8
	addq	$1, %r9
	cmpq	%r10, %rax
	jnb	.L742
	movzbl	1(%r8), %r8d
	testb	%r8b, %r8b
	jne	.L743
.L742:
	addl	$1, %r11d
	movb	$0, (%rax)
	cmpl	$11, %r11d
	jne	.L739
.L738:
	addq	$16, %rsp
	popq	%rbx
	ret
	.p2align 4
	.def	hrdbf_file_append.part.0;	.scl	3;	.type	32;	.endef
hrdbf_file_append.part.0:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	movl	$4, %r15d
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$48, %rsp
	movzwl	34(%rcx), %edi
	movl	16(%rcx), %esi
	movzwl	32(%rcx), %eax
	imulq	%rdi, %rsi
	addq	$1, %rdi
	addq	%rax, %rsi
	leaq	(%rsi,%rdi), %r13
	cmpq	$1073741824, %r13
	ja	.L755
	movq	%rcx, %rbx
	movq	%rdx, %r12
	movl	$4, %r9d
	xorl	%ecx, %ecx
	movl	$12288, %r8d
	movq	%r13, %rdx
	call	*__imp_VirtualAlloc(%rip)
	movq	%rax, %r14
	testq	%rax, %rax
	je	.L763
	xorl	%edx, %edx
	xorl	%eax, %eax
	cmpq	$0, 32968(%rbx)
	je	.L760
	.p2align 5
	.p2align 4
	.p2align 3
.L757:
	movq	32960(%rbx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%r14,%rax)
	leal	1(%rdx), %eax
	movq	%rax, %rdx
	cmpq	32968(%rbx), %rax
	jb	.L757
.L760:
	leaq	(%r14,%rsi), %r15
	xorl	%eax, %eax
	cmpw	$0, 34(%rbx)
	movq	%r15, %rdx
	je	.L759
	.p2align 5
	.p2align 4
	.p2align 3
.L758:
	movb	$32, (%r15,%rax)
	movzwl	34(%rbx), %ecx
	addq	$1, %rax
	movq	%rcx, %rdx
	cmpl	%ecx, %eax
	jb	.L758
	addq	%r15, %rdx
.L759:
	movb	$26, (%rdx)
	leaq	32(%rsp), %rcx
	call	*__imp_GetSystemTime(%rip)
	movzbl	32(%rsp), %eax
	movl	$7, %r9d
	movq	%rbx, %rcx
	leaq	1(%r14), %r8
	movl	$1, %edx
	subl	$108, %eax
	movb	%al, 1(%r14)
	movzwl	34(%rsp), %eax
	movb	%al, 2(%r14)
	movzwl	38(%rsp), %eax
	movb	%al, 3(%r14)
	movl	16(%rbx), %eax
	movb	$0, 28(%r14)
	addl	$1, %eax
	movl	%eax, 4(%r14)
	call	write_at
	testl	%eax, %eax
	jne	.L781
	movl	$1, %r9d
	leaq	28(%r14), %r8
	movl	$28, %edx
	movq	%rbx, %rcx
	call	write_at
	testl	%eax, %eax
	jne	.L781
	movq	%r15, %r8
	movq	%rdi, %r9
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	call	write_at
	movl	%eax, %r15d
	testl	%eax, %eax
	jne	.L781
	xorl	%edx, %edx
	movq	32960(%rbx), %rcx
	movq	__imp_VirtualFree(%rip), %rsi
	movl	$32768, %r8d
	call	*%rsi
	testl	%eax, %eax
	je	.L761
	movl	16(%rbx), %eax
	xorl	%edx, %edx
	movq	%r14, (%rbx)
	movq	%r14, 32960(%rbx)
	leal	1(%rax), %edi
	movq	%r13, 32968(%rbx)
	movq	%r13, 8(%rbx)
	movl	%edi, 16(%rbx)
	movq	%rdi, 24(%rbx)
	movw	%dx, 38(%rbx)
	movl	%edi, (%r12)
.L755:
	leaq	-56(%rbp), %rsp
	movl	%r15d, %eax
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
.L781:
	movq	__imp_VirtualFree(%rip), %rsi
.L761:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r14, %rcx
	movl	$7, %r15d
	call	*%rsi
	jmp	.L755
	.p2align 4,,10
	.p2align 3
.L763:
	movl	$8, %r15d
	jmp	.L755
	.section .rdata,"dr"
.LC2:
	.ascii "0123456789ABCDEF\0"
	.text
	.p2align 4
	.def	dhex;	.scl	3;	.type	32;	.endef
dhex:
	pushq	%rbx
	movl	%edx, %eax
	leaq	.LC2(%rip), %rbx
	leaq	32959(%rcx), %r8
	shrl	$4, %eax
	subq	$16, %rsp
	movzbl	(%rbx,%rax), %r9d
	leaq	32800(%rcx), %rax
	movb	$0, 15(%rsp)
	movb	%r9b, 14(%rsp)
	cmpq	%r8, %rax
	jnb	.L806
	movq	%rax, %rcx
	jmp	.L783
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L787:
	addq	$1, %rcx
	cmpq	%r8, %rcx
	jnb	.L785
.L783:
	cmpb	$0, (%rcx)
	jne	.L787
	cmpq	%r8, %rcx
	jnb	.L785
	leaq	14(%rsp), %r10
	jmp	.L786
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L789:
	movb	%r9b, (%rcx)
	addq	$1, %rcx
	leaq	1(%r10), %r11
	cmpq	%r8, %rcx
	jnb	.L785
	movzbl	1(%r10), %r9d
	movq	%r11, %r10
.L786:
	testb	%r9b, %r9b
	jne	.L789
.L785:
	andl	$15, %edx
	movb	$0, (%rcx)
	movzbl	(%rbx,%rdx), %edx
	movb	%dl, 14(%rsp)
	jmp	.L790
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L793:
	addq	$1, %rax
	cmpq	%r8, %rax
	jnb	.L791
.L790:
	cmpb	$0, (%rax)
	jne	.L793
	cmpq	%r8, %rax
	jnb	.L791
	leaq	14(%rsp), %rcx
	jmp	.L792
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L795:
	movb	%dl, (%rax)
	addq	$1, %rax
	leaq	1(%rcx), %r9
	cmpq	%r8, %rax
	jnb	.L791
	movzbl	1(%rcx), %edx
	movq	%r9, %rcx
.L792:
	testb	%dl, %dl
	jne	.L795
.L791:
	movb	$0, (%rax)
	addq	$16, %rsp
	popq	%rbx
	ret
.L806:
	movb	$0, 32800(%rcx)
	jmp	.L791
	.section .rdata,"dr"
.LC3:
	.ascii "CON\0"
.LC4:
	.ascii "PRN\0"
.LC5:
	.ascii "AUX\0"
.LC6:
	.ascii "NUL\0"
.LC7:
	.ascii "CONIN$\0"
.LC8:
	.ascii "CONOUT$\0"
.LC9:
	.ascii "CLOCK$\0"
.LC10:
	.ascii "COM\0"
.LC11:
	.ascii "LPT\0"
	.text
	.p2align 4
	.def	hrdbfw_path;	.scl	3;	.type	32;	.endef
hrdbfw_path:
	movzbl	(%rcx), %eax
	testb	%al, %al
	je	.L885
	pushq	%rdi
	pushq	%rsi
	movq	%rdx, %rsi
	pushq	%rbx
	subq	$32, %rsp
	cmpb	$92, %al
	je	.L886
	cmpb	$47, %al
	jne	.L813
	cmpb	$47, 1(%rcx)
	je	.L816
	movabsq	$1152925924128194558, %rdx
	xorl	%ebx, %ebx
	movl	$47, %r8d
	btq	%rax, %rdx
	jnc	.L887
	.p2align 4
	.p2align 3
.L816:
	xorl	%eax, %eax
.L807:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
	.p2align 3
.L886:
	xorl	%ebx, %ebx
	cmpb	$92, 1(%rcx)
	je	.L816
.L820:
	movsbw	%al, %dx
.L821:
	movw	%dx, (%rsi,%rbx,2)
	addq	$1, %rbx
	movzbl	(%rcx,%rbx), %eax
	movl	%eax, %r8d
	testb	%al, %al
	je	.L888
	cmpq	$259, %rbx
	je	.L816
	testb	%al, %al
	js	.L816
	cmpb	$60, %al
	jg	.L815
.L814:
	movabsq	$1152925924128194558, %rdx
	btq	%rax, %rdx
	jc	.L816
.L887:
	cmpb	$58, %al
	jne	.L889
	cmpq	$1, %rbx
	jne	.L816
	movzbl	(%rcx), %edx
	andl	$-33, %edx
	subl	$65, %edx
	cmpb	$25, %dl
	jbe	.L820
	jmp	.L816
	.p2align 4,,10
	.p2align 3
.L889:
	movl	$92, %edx
	cmpb	$47, %r8b
	je	.L821
	jmp	.L820
	.p2align 4,,10
	.p2align 3
.L813:
	movl	%eax, %r8d
	xorl	%ebx, %ebx
	testb	%al, %al
	js	.L816
	cmpb	$60, %al
	jle	.L814
.L815:
	cmpb	$63, %al
	jle	.L890
	cmpb	$124, %al
	je	.L816
	jmp	.L820
	.p2align 4,,10
	.p2align 3
.L890:
	cmpb	$61, %al
	jne	.L816
	jmp	.L820
	.p2align 4,,10
	.p2align 3
.L885:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L888:
	xorl	%eax, %eax
	xorl	%edi, %edi
	movw	%ax, (%rsi,%rbx,2)
	xorl	%eax, %eax
	jmp	.L848
	.p2align 4,,10
	.p2align 3
.L891:
	addq	$1, %rdi
.L827:
	cmpq	%rdi, %rbx
	jb	.L829
.L848:
	cmpq	%rdi, %rbx
	je	.L825
	cmpw	$92, (%rsi,%rdi,2)
	jne	.L891
	movq	%rdi, %rdx
	subq	%rax, %rdx
	je	.L830
.L828:
	movzwl	-2(%rsi,%rdi,2), %ecx
	cmpw	$32, %cx
	je	.L831
	cmpw	$46, %cx
	je	.L831
	leaq	(%rsi,%rax,2), %rcx
	movzwl	(%rcx), %r8d
.L832:
	xorl	%eax, %eax
	jmp	.L834
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L893:
	movzwl	(%rcx,%rax,2), %r8d
.L834:
	cmpw	$46, %r8w
	je	.L892
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.L893
	jmp	.L838
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L840:
	subq	$1, %rdx
	je	.L839
.L838:
	cmpw	$32, -2(%rcx,%rdx,2)
	je	.L840
.L839:
	leaq	.LC3(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L816
	leaq	.LC4(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L816
	leaq	.LC5(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L816
	leaq	.LC6(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L816
	leaq	.LC7(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L816
	leaq	.LC8(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L816
	leaq	.LC9(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.L816
	cmpq	$4, %rdx
	je	.L894
	.p2align 4
	.p2align 3
.L830:
	leaq	1(%rdi), %rax
	movq	%rax, %rdi
	jmp	.L827
	.p2align 4,,10
	.p2align 3
.L825:
	movq	%rbx, %rdx
	subq	%rax, %rdx
	jne	.L828
.L829:
	cmpw	$92, (%rsi)
	je	.L816
	movl	$1, %eax
	cmpq	$1, %rbx
	je	.L807
	cmpw	$58, 2(%rsi)
	jne	.L807
	cmpq	$2, %rbx
	je	.L816
	xorl	%eax, %eax
	cmpw	$92, 4(%rsi)
	sete	%al
	jmp	.L807
	.p2align 4,,10
	.p2align 3
.L831:
	cmpq	$1, %rdx
	je	.L895
	cmpq	$2, %rdx
	jne	.L816
	addq	%rax, %rax
	leaq	(%rsi,%rax), %rcx
	cmpw	$46, (%rcx)
	jne	.L816
	movzwl	2(%rsi,%rax), %r8d
	cmpw	$46, %r8w
	je	.L832
	jmp	.L816
	.p2align 4,,10
	.p2align 3
.L892:
	testq	%rax, %rax
	je	.L850
	movq	%rax, %rdx
	jmp	.L838
	.p2align 4,,10
	.p2align 3
.L895:
	leaq	(%rsi,%rax,2), %rcx
	movzwl	(%rcx), %r8d
	cmpw	$46, %r8w
	jne	.L816
	jmp	.L832
.L850:
	xorl	%edx, %edx
	jmp	.L839
.L894:
	movzwl	6(%rcx), %eax
	subl	$48, %eax
	cmpw	$9, %ax
	ja	.L830
	xorl	%r8d, %r8d
	leaq	.LC10(%rip), %r11
.L841:
	movzbl	(%r11,%r8), %edx
	testb	%dl, %dl
	je	.L852
	movzwl	(%rcx,%r8,2), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpl	$26, %r10d
	cmovb	%r9d, %eax
	cmpl	%eax, %edx
	jne	.L852
	addq	$1, %r8
	cmpq	$3, %r8
	jne	.L841
	jmp	.L816
.L852:
	xorl	%r8d, %r8d
	leaq	.LC11(%rip), %r11
.L845:
	movzbl	(%r11,%r8), %edx
	testb	%dl, %dl
	je	.L830
	movzwl	(%rcx,%r8,2), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpl	$26, %r10d
	cmovb	%r9d, %eax
	cmpl	%eax, %edx
	jne	.L830
	addq	$1, %r8
	cmpq	$3, %r8
	jne	.L845
	jmp	.L816
	.section .rdata,"dr"
	.align 8
.LC12:
	.ascii "path is not a supported plain file path (reserved device name or characters)\0"
	.align 8
.LC13:
	.ascii "OS open failed (2=missing, 5=access denied, 32=another program has it open)\0"
.LC14:
	.ascii "GetFileSizeEx failed\0"
	.align 8
.LC15:
	.ascii "file has fewer than the 33 header bytes\0"
.LC16:
	.ascii "file size \0"
.LC17:
	.ascii " exceeds the 1 GiB limit\0"
	.align 8
.LC18:
	.ascii "file size is not a whole number of pages\0"
	.align 8
.LC19:
	.ascii "out of memory snapshotting the file\0"
.LC20:
	.ascii "OS read failed\0"
	.align 8
.LC21:
	.ascii "file changed size while being read\0"
	.text
	.p2align 4
	.def	hrdbfw_snapshot;	.scl	3;	.type	32;	.endef
hrdbfw_snapshot:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%r9, %r12
	pushq	%rdi
	movq	%rdx, %rdi
	pushq	%rsi
	movq	%r8, %rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$624, %rsp
	movl	64(%rbp), %r13d
	leaq	96(%rsp), %rbx
	movq	%rbx, %rdx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.L936
	cmpl	$2, %r13d
	je	.L918
	xorl	%r8d, %r8d
	movl	$-2147483648, %edx
	cmpl	$1, %r13d
	movl	$-1073741824, %eax
	cmove	%eax, %edx
.L899:
	movq	%rbx, %rcx
	movl	$128, 40(%rsp)
	xorl	%r9d, %r9d
	movq	$0, 48(%rsp)
	movl	$3, 32(%rsp)
	call	*__imp_CreateFileW(%rip)
	movq	%rax, %rbx
	cmpq	$-1, %rax
	je	.L937
	movq	%rax, (%r12)
	movq	__imp_GetFileSizeEx(%rip), %r15
	leaq	80(%rsp), %rdx
	movq	%rax, %rcx
	call	*%r15
	testl	%eax, %eax
	je	.L938
	movq	80(%rsp), %rcx
	cmpq	48(%rbp), %rcx
	jl	.L939
	cmpq	$1073741824, %rcx
	jg	.L940
	movl	56(%rbp), %eax
	testl	%eax, %eax
	je	.L906
	movq	%rcx, %rax
	movl	56(%rbp), %r8d
	cqto
	idivq	%r8
	testq	%rdx, %rdx
	jne	.L941
.L906:
	movq	%rcx, %rdx
	movq	%rcx, (%rsi)
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	call	*__imp_VirtualAlloc(%rip)
	movq	%rax, (%rdi)
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.L907
	movq	(%rsi), %r8
	movq	__imp_ReadFile(%rip), %r12
	leaq	76(%rsp), %r13
	testq	%r8, %r8
	je	.L909
	movq	__imp_ReadFile(%rip), %r12
	xorl	%r14d, %r14d
	leaq	76(%rsp), %r13
	jmp	.L908
	.p2align 4,,10
	.p2align 3
.L913:
	movl	76(%rsp), %eax
	testl	%eax, %eax
	je	.L935
	movq	(%rsi), %r8
	movl	%eax, %edx
	movq	%r8, %rax
	subq	%r14, %rax
	cmpq	%rdx, %rax
	jb	.L942
	addq	%rdx, %r14
	cmpq	%r8, %r14
	jnb	.L909
	movq	(%rdi), %rdx
.L908:
	addq	%r14, %rdx
	subl	%r14d, %r8d
	movq	%r13, %r9
	movq	%rbx, %rcx
	movl	$0, 76(%rsp)
	movq	$0, 32(%rsp)
	call	*%r12
	testl	%eax, %eax
	jne	.L913
	call	*__imp_GetLastError(%rip)
	testl	%eax, %eax
	je	.L913
	.p2align 4
	.p2align 3
.L935:
	movl	%eax, %edx
	leaq	.LC20(%rip), %rcx
	call	werr
.L898:
	movl	$7, %esi
.L896:
	leaq	-56(%rbp), %rsp
	movl	%esi, %eax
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
.L918:
	movl	$3, %r8d
	movl	$-2147483648, %edx
	jmp	.L899
	.p2align 4,,10
	.p2align 3
.L940:
	leaq	.LC16(%rip), %rcx
	call	fset
	movq	80(%rsp), %rcx
	call	fdec
	leaq	.LC17(%rip), %rcx
	call	fcat
.L904:
	movl	$1, %esi
	jmp	.L896
	.p2align 4,,10
	.p2align 3
.L939:
	leaq	.LC15(%rip), %rcx
	call	fset
	jmp	.L904
	.p2align 4,,10
	.p2align 3
.L936:
	leaq	.LC12(%rip), %rcx
	call	fset
	jmp	.L898
	.p2align 4,,10
	.p2align 3
.L909:
	movl	$0, 76(%rsp)
	leaq	75(%rsp), %rdx
	movq	%r13, %r9
	movq	%rbx, %rcx
	movq	$0, 32(%rsp)
	movl	$1, %r8d
	call	*%r12
	testl	%eax, %eax
	je	.L943
	movl	76(%rsp), %esi
	testl	%esi, %esi
	jne	.L917
	leaq	88(%rsp), %rdx
	movq	%rbx, %rcx
	call	*%r15
	testl	%eax, %eax
	je	.L917
	movq	80(%rsp), %rax
	cmpq	%rax, 88(%rsp)
	je	.L896
.L917:
	leaq	.LC21(%rip), %rcx
	call	fset
	jmp	.L898
	.p2align 4,,10
	.p2align 3
.L942:
	xorl	%eax, %eax
	jmp	.L935
	.p2align 4,,10
	.p2align 3
.L938:
	call	*__imp_GetLastError(%rip)
	leaq	.LC14(%rip), %rcx
	movl	%eax, %edx
	call	werr
	jmp	.L898
	.p2align 4,,10
	.p2align 3
.L937:
	call	*__imp_GetLastError(%rip)
	leaq	.LC13(%rip), %rcx
	movl	%eax, %edx
	call	werr
	jmp	.L898
	.p2align 4,,10
	.p2align 3
.L941:
	leaq	.LC18(%rip), %rcx
	call	fset
	jmp	.L904
.L907:
	leaq	.LC19(%rip), %rcx
	movl	$8, %esi
	call	fset
	jmp	.L896
.L943:
	call	*__imp_GetLastError(%rip)
	jmp	.L935
	.p2align 4
	.def	hrntx_file_open;	.scl	3;	.type	32;	.endef
hrntx_file_open:
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movq	%r8, %rbp
	pushq	%rdi
	movl	%r9d, %edi
	pushq	%rsi
	movq	%rdx, %rsi
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$72, %rsp
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L951
	movl	%edi, 76(%rbx)
	testl	%edi, %edi
	jne	.L947
	movl	$0, 48(%rsp)
	movq	%rsi, %rcx
	leaq	32(%rbx), %rdx
	leaq	64(%rbx), %r9
	movl	$1024, 40(%rsp)
	leaq	48(%rbx), %r8
	movq	$2048, 32(%rsp)
	call	hrdbfw_snapshot
	movl	%eax, %esi
	testl	%eax, %eax
	jne	.L949
	movl	16(%rbp), %ecx
	movq	48(%rbx), %rax
	movl	$1024, %r8d
	leaq	0(,%rcx,8), %r12
.L952:
	movl	$4, %esi
	cmpq	$67108864, %r12
	ja	.L949
	xorl	%edx, %edx
	leaq	7(%rcx), %r13
	movl	$4, %r9d
	xorl	%ecx, %ecx
	divq	%r8
	shrq	$3, %r13
	movl	$12288, %r8d
	leaq	0(%r13,%r12), %rdx
	addq	$7, %rax
	shrq	$3, %rax
	addq	%rax, %rdx
	movq	%rax, %rsi
	movq	%rdx, 56(%rbx)
	call	*__imp_VirtualAlloc(%rip)
	movq	%rax, 40(%rbx)
	testq	%rax, %rax
	je	.L956
	testl	%edi, %edi
	leaq	hrcdx_open(%rip), %rdx
	movq	%rbp, %r9
	movq	%rbx, %rcx
	leaq	hrntx_open(%rip), %r10
	cmovne	%rdx, %r10
	addq	%r13, %rsi
	addq	%rax, %r12
	movq	32(%rbx), %rdx
	movq	%rsi, 56(%rsp)
	movq	%r12, 48(%rsp)
	movl	16(%rbp), %edi
	movq	%rax, 32(%rsp)
	movq	%rdi, 40(%rsp)
	movq	48(%rbx), %r8
	call	*%r10
	movl	%eax, %esi
	testl	%eax, %eax
	je	.L944
	cmpl	$5, %eax
	sete	%sil
	movzbl	%sil, %esi
	leal	1(%rsi,%rsi), %esi
	.p2align 4
	.p2align 3
.L949:
	movq	%rbx, %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L951
.L944:
	addq	$72, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L947:
	movl	$0, 48(%rsp)
	movq	%rsi, %rcx
	leaq	32(%rbx), %rdx
	leaq	64(%rbx), %r9
	movl	$512, 40(%rsp)
	leaq	48(%rbx), %r8
	movq	$2048, 32(%rsp)
	call	hrdbfw_snapshot
	movl	%eax, %esi
	testl	%eax, %eax
	jne	.L949
	movl	16(%rbp), %ecx
	movq	48(%rbx), %rax
	movl	$512, %r8d
	leaq	0(,%rcx,8), %r12
	jmp	.L952
	.p2align 4,,10
	.p2align 3
.L951:
	addq	$72, %rsp
	movl	$7, %esi
	popq	%rbx
	movl	%esi, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L956:
	movl	$8, %esi
	jmp	.L949
	.p2align 4
	.def	hrntx_file_flush;	.scl	3;	.type	32;	.endef
hrntx_file_flush:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	andq	$-16, %rsp
	subq	$608, %rsp
	movl	72(%rcx), %eax
	testl	%eax, %eax
	je	.L967
	cmpq	$0, 32(%rcx)
	je	.L967
	cmpq	$0, 48(%rcx)
	jne	.L1001
.L967:
	leaq	-48(%rbp), %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1001:
	leaq	80(%rsp), %rsi
	movq	%rdx, %rcx
	movq	%rsi, %rdx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.L975
	movq	64(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L970
	movq	$0, 64(%rbx)
	call	*__imp_CloseHandle(%rip)
.L970:
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	movl	$1073741824, %edx
	movq	%rsi, %rcx
	movq	$0, 48(%rsp)
	movl	$128, 40(%rsp)
	movl	$3, 32(%rsp)
	call	*__imp_CreateFileW(%rip)
	movq	%rax, %rdi
	cmpq	$-1, %rax
	je	.L975
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	xorl	%edx, %edx
	movq	%rax, %rcx
	call	*__imp_SetFilePointerEx(%rip)
	testl	%eax, %eax
	je	.L1000
	movq	__imp_SetEndOfFile(%rip), %r14
	movq	%rdi, %rcx
	call	*%r14
	testl	%eax, %eax
	je	.L1000
	movq	48(%rbx), %r8
	testq	%r8, %r8
	je	.L974
	movq	__imp_WriteFile(%rip), %r12
	xorl	%esi, %esi
	leaq	76(%rsp), %r13
	jmp	.L973
	.p2align 4,,10
	.p2align 3
.L1002:
	movl	76(%rsp), %eax
	testl	%eax, %eax
	je	.L1000
	movq	48(%rbx), %r8
	addq	%rax, %rsi
	cmpq	%r8, %rsi
	jnb	.L974
.L973:
	movq	32(%rbx), %rdx
	subl	%esi, %r8d
	movq	%r13, %r9
	movq	%rdi, %rcx
	movl	$0, 76(%rsp)
	movq	$0, 32(%rsp)
	addq	%rsi, %rdx
	call	*%r12
	testl	%eax, %eax
	jne	.L1002
.L1000:
	movq	%rdi, %rcx
	call	*__imp_CloseHandle(%rip)
.L975:
	leaq	-48(%rbp), %rsp
	movl	$7, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L974:
	movq	%rdi, %rcx
	call	*%r14
	testl	%eax, %eax
	je	.L1000
	movq	%rdi, %rcx
	call	*__imp_CloseHandle(%rip)
	testl	%eax, %eax
	je	.L975
	movl	$0, 72(%rbx)
	jmp	.L967
	.p2align 4
	.globl	hrdbf_close
	.def	hrdbf_close;	.scl	2;	.type	32;	.endef
hrdbf_close:
	movq	$0, (%rcx)
	movq	$0, 8(%rcx)
	movl	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	movq	$0, 48(%rcx)
	movq	$0, 56(%rcx)
	movl	$16842752, 36(%rcx)
	movb	$0, 40(%rcx)
	ret
	.p2align 4
	.globl	hrdbf_top
	.def	hrdbf_top;	.scl	2;	.type	32;	.endef
hrdbf_top:
	cmpb	$0, 40(%rcx)
	movl	$6, %eax
	je	.L1004
	movl	16(%rcx), %eax
	movq	$1, 24(%rcx)
	testl	%eax, %eax
	sete	%al
	movb	%al, 39(%rcx)
	movb	%al, 38(%rcx)
	xorl	%eax, %eax
.L1004:
	ret
	.p2align 4
	.globl	hrdbf_skip
	.def	hrdbf_skip;	.scl	2;	.type	32;	.endef
hrdbf_skip:
	movq	%rcx, %rax
	movl	$6, %ecx
	cmpb	$0, 40(%rax)
	je	.L1007
	testq	%rdx, %rdx
	je	.L1009
	movb	$0, 38(%rax)
	movq	24(%rax), %r8
	jle	.L1010
	movl	16(%rax), %ecx
	movq	%rcx, %r10
	movq	%rcx, %r9
	addq	$1, %rcx
	subq	%r8, %r10
	addq	%rdx, %r8
	addq	$1, %r10
	cmpq	%rdx, %r10
	cmovnb	%r8, %rcx
	movq	%rcx, 24(%rax)
.L1015:
	movl	$1, %edx
	testl	%r9d, %r9d
	jne	.L1024
	movb	%dl, 39(%rax)
.L1009:
	xorl	%ecx, %ecx
.L1007:
	movl	%ecx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1010:
	movq	%rdx, %rcx
	negq	%rcx
	cmpq	%r8, %rcx
	jb	.L1013
	xorl	%edx, %edx
	movq	$1, 24(%rax)
	movb	$1, 38(%rax)
	movb	%dl, 39(%rax)
	jmp	.L1009
	.p2align 4,,10
	.p2align 3
.L1024:
	cmpq	24(%rax), %r9
	setb	%dl
	movb	%dl, 39(%rax)
	jmp	.L1009
	.p2align 4,,10
	.p2align 3
.L1013:
	addq	%r8, %rdx
	movl	16(%rax), %r9d
	movq	%rdx, 24(%rax)
	jmp	.L1015
	.p2align 4
	.globl	hrdbf_get
	.def	hrdbf_get;	.scl	2;	.type	32;	.endef
hrdbf_get:
	movl	$85, %eax
	movb	$0, 28(%r8)
	movw	%ax, (%r8)
	movl	$6, %eax
	movb	$0, 2(%r8)
	movq	$0, 8(%r8)
	movq	$0, 16(%r8)
	movl	$0, 24(%r8)
	movq	$0, 32(%r8)
	cmpb	$0, 40(%rcx)
	je	.L1118
	testl	%edx, %edx
	je	.L1119
	movzwl	36(%rcx), %eax
	cmpl	%edx, %eax
	jb	.L1119
	subl	$1, %edx
	salq	$4, %rdx
	addq	%rcx, %rdx
	movzbl	75(%rdx), %eax
	movb	%al, (%r8)
	movzbl	76(%rdx), %eax
	movb	%al, 1(%r8)
	movzbl	77(%rdx), %r9d
	movb	%r9b, 2(%r8)
	movq	24(%rcx), %rax
	movl	16(%rcx), %r10d
	cmpq	%rax, %r10
	jb	.L1119
	movzwl	34(%rcx), %r10d
	subq	$1, %rax
	movzwl	78(%rdx), %r11d
	imulq	%r10, %rax
	movzwl	32(%rcx), %r10d
	addq	%r11, %r10
	addq	%r10, %rax
	movzbl	75(%rdx), %r10d
	addq	(%rcx), %rax
	cmpb	$67, %r10b
	je	.L1121
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	cmpb	$78, %r10b
	je	.L1122
	cmpb	$77, %r10b
	je	.L1123
	cmpb	$68, %r10b
	je	.L1124
	movzbl	(%rax), %eax
	leal	-84(%rax), %edx
	cmpb	$37, %dl
	ja	.L1061
	movabsq	$141733920801, %rcx
	btq	%rdx, %rcx
	jnc	.L1062
	movb	$1, 28(%r8)
.L1028:
	xorl	%eax, %eax
.L1025:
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
.L1121:
	movq	%rax, 8(%r8)
	.p2align 4
	.p2align 3
.L1119:
	xorl	%eax, %eax
.L1118:
	ret
	.p2align 4,,10
	.p2align 3
.L1062:
	andl	$-41, %eax
	cmpb	$70, %al
	je	.L1028
	.p2align 4
	.p2align 3
.L1085:
	movl	$5, %eax
	jmp	.L1025
	.p2align 4,,10
	.p2align 3
.L1061:
	movl	%eax, %edx
	andl	$-41, %edx
	cmpb	$70, %dl
	je	.L1028
	movzbl	%al, %edx
	cmpb	$63, %al
	je	.L1028
	cmpl	$32, %edx
	je	.L1028
	jmp	.L1085
	.p2align 4,,10
	.p2align 3
.L1122:
	movzbl	76(%rdx), %edx
	testl	%edx, %edx
	je	.L1028
	movq	%rax, %r10
	xorl	%ecx, %ecx
	jmp	.L1032
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1033:
	addl	$1, %ecx
	addq	$1, %r10
	cmpl	%ecx, %edx
	je	.L1028
.L1032:
	cmpb	$32, (%r10)
	je	.L1033
	jmp	.L1035
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1065:
	movl	%r10d, %edx
.L1035:
	cmpl	%edx, %ecx
	jnb	.L1034
	leal	-1(%rdx), %r11d
	cmpb	$32, (%rax,%r11)
	movq	%r11, %r10
	je	.L1065
.L1036:
	movabsq	$9223372036854775807, %r12
	movl	%ecx, %r10d
	xorl	%ebp, %ebp
	movzbl	(%rax,%r10), %r10d
	leal	-43(%r10), %r11d
	andl	$253, %r11d
	jne	.L1037
	addl	$1, %ecx
	cmpb	$45, %r10b
	jne	.L1037
	movl	$1, %ebp
	addq	$1, %r12
.L1037:
	cmpl	%edx, %ecx
	jnb	.L1085
	movl	%ecx, %r11d
	subl	$1, %edx
	xorl	%edi, %edi
	xorl	%ebx, %ebx
	leaq	1(%rax,%r11), %rsi
	subl	%ecx, %edx
	leaq	(%rax,%r11), %r10
	movabsq	$-3689348814741910323, %r13
	addq	%rdx, %rsi
	xorl	%r11d, %r11d
	xorl	%edx, %edx
	jmp	.L1042
	.p2align 4,,10
	.p2align 3
.L1126:
	testl	%ebx, %ebx
	jne	.L1041
	movl	$1, %ebx
.L1038:
	addq	$1, %r10
	cmpq	%rsi, %r10
	je	.L1125
.L1042:
	movzbl	(%r10), %eax
	movq	%rax, %rcx
	cmpb	$46, %al
	je	.L1126
.L1041:
	subl	$48, %eax
	cmpl	$9, %eax
	ja	.L1085
.L1127:
	movl	%eax, %r14d
	movq	%r12, %rdx
	subq	%r14, %rdx
	movq	%rdx, %rax
	mulq	%r13
	shrq	$3, %rdx
	cmpq	%r11, %rdx
	jb	.L1075
	leaq	(%r11,%r11,4), %rax
	leaq	-48(%rcx,%rax,2), %r11
	testl	%ebx, %ebx
	je	.L1072
	addq	$1, %r10
	addl	$1, %edi
	cmpq	%rsi, %r10
	je	.L1040
	movzbl	(%r10), %ecx
	movzbl	%cl, %eax
	subl	$48, %eax
	cmpl	$9, %eax
	jbe	.L1127
	jmp	.L1085
	.p2align 4,,10
	.p2align 3
.L1072:
	movl	$1, %edx
	jmp	.L1038
	.p2align 4,,10
	.p2align 3
.L1123:
	xorl	%r9d, %r9d
	.p2align 5
	.p2align 4
	.p2align 3
.L1048:
	cmpb	$32, (%rax,%r9)
	jne	.L1128
	addq	$1, %r9
	cmpq	$10, %r9
	jne	.L1048
	jmp	.L1028
.L1128:
	leaq	1(%rax,%r9), %r11
	leaq	(%rax,%r9), %rdx
	movl	$9, %eax
	subl	%r9d, %eax
	xorl	%r9d, %r9d
	addq	%rax, %r11
	.p2align 6
	.p2align 4
	.p2align 3
.L1050:
	movzbl	(%rdx), %eax
	leal	-48(%rax), %r10d
	cmpb	$9, %r10b
	ja	.L1085
	subl	$48, %eax
	leaq	(%r9,%r9,4), %r9
	addq	$1, %rdx
	cltq
	leaq	(%rax,%r9,2), %r9
	cmpq	%r11, %rdx
	jne	.L1050
	testq	%r9, %r9
	je	.L1028
	movq	56(%rcx), %rdx
	movq	%rdx, %rax
	shrq	$9, %rax
	cmpq	%r9, %rax
	jb	.L1028
	salq	$9, %r9
	cmpq	%rdx, %r9
	jnb	.L1028
	movq	48(%rcx), %rcx
	movq	%r9, %rax
	jmp	.L1053
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L1055:
	addq	$1, %rax
	cmpq	%rdx, %rax
	jnb	.L1054
.L1053:
	cmpb	$26, (%rcx,%rax)
	jne	.L1055
.L1054:
	addq	%r9, %rcx
	subq	%r9, %rax
	movq	%rcx, 8(%r8)
	movq	%rax, 32(%r8)
	jmp	.L1028
	.p2align 4,,10
	.p2align 3
.L1124:
	leaq	8(%rax), %rcx
	movq	%rax, %rdx
	.p2align 4
	.p2align 4
	.p2align 3
.L1058:
	cmpb	$32, (%rdx)
	jne	.L1080
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.L1058
	jmp	.L1028
.L1080:
	xorl	%r9d, %r9d
	.p2align 5
	.p2align 4
	.p2align 3
.L1057:
	movzbl	(%rax), %edx
	leal	-48(%rdx), %r10d
	cmpb	$9, %r10b
	ja	.L1085
	leal	(%r9,%r9,4), %r9d
	addq	$1, %rax
	leal	-48(%rdx,%r9,2), %r9d
	cmpq	%rcx, %rax
	jne	.L1057
	movl	%r9d, %r10d
	movl	%r9d, %r11d
	imulq	$1374389535, %r10, %rax
	shrq	$37, %rax
	movl	%eax, %edx
	imulq	$1374389535, %rdx, %rdx
	shrq	$37, %rdx
	imull	$100, %edx, %ecx
	movl	%eax, %edx
	imull	$100, %eax, %eax
	subl	%ecx, %edx
	leal	-1(%rdx), %ecx
	subl	%eax, %r11d
	movl	$5, %eax
	cmpl	$11, %ecx
	ja	.L1025
	cmpl	$9999, %r9d
	jbe	.L1025
	testl	%r11d, %r11d
	je	.L1025
	leaq	days.1(%rip), %rax
	movzbl	(%rax,%rcx), %ebx
	cmpl	$2, %edx
	je	.L1129
.L1059:
	movl	$5, %eax
	cmpl	%r11d, %ebx
	jb	.L1025
	movl	%r9d, 24(%r8)
	jmp	.L1028
.L1125:
	movl	$5, %eax
	testl	%edx, %edx
	je	.L1025
.L1040:
	movl	$5, %eax
	cmpl	%edi, %r9d
	jb	.L1025
	movabsq	$922337203685477580, %rcx
	leal	1(%rdi), %eax
	cmpl	%r9d, %edi
	jb	.L1044
	jmp	.L1130
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1132:
	leaq	(%r11,%r11,4), %r11
	leal	1(%rax), %edx
	addq	%r11, %r11
	cmpl	%eax, %r9d
	je	.L1131
	movl	%edx, %eax
.L1044:
	cmpq	%r11, %rcx
	jnb	.L1132
.L1075:
	movl	$4, %eax
	jmp	.L1025
.L1034:
	jne	.L1036
	jmp	.L1028
	.p2align 4,,10
	.p2align 3
.L1131:
	testl	%ebp, %ebp
	jne	.L1063
.L1046:
	movq	%r11, %rax
.L1047:
	movq	%rax, 16(%r8)
	jmp	.L1028
.L1129:
	movl	$3518437209, %eax
	movq	%r10, %rcx
	imulq	%rax, %rcx
	shrq	$45, %rcx
	testb	$3, %cl
	jne	.L1059
	movl	$100, %r10d
	movl	%ecx, %eax
	xorl	%edx, %edx
	divl	%r10d
	testl	%edx, %edx
	jne	.L1060
	movl	$400, %r10d
	movl	%ecx, %eax
	xorl	%edx, %edx
	divl	%r10d
	testl	%edx, %edx
	jne	.L1059
.L1060:
	addl	$1, %ebx
	jmp	.L1059
.L1130:
	testl	%ebp, %ebp
	je	.L1046
	movl	$1, %edx
	movq	%r11, %rax
	salq	$63, %rdx
	cmpq	%rdx, %r11
	je	.L1047
.L1063:
	movq	%r11, %rax
	negq	%rax
	jmp	.L1047
	.section .rdata,"dr"
.LC22:
	.ascii "hbc: DBF no workarea is open\12\0"
	.align 8
.LC23:
	.ascii "hbc: DBF field decoding failed\12\0"
	.align 8
.LC24:
	.ascii "hbc: DBF field string allocation failed\12\0"
	.align 8
.LC25:
	.ascii "hbc: DBF memo string allocation failed\12\0"
	.text
	.p2align 4
	.def	hrdbfw_app_get_ord;	.scl	3;	.type	32;	.endef
hrdbfw_app_get_ord:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	leaq	hrdbf_wa_tab(%rip), %rcx
	andq	$-16, %rsp
	subq	$336, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33880, %rax, %rax
	addq	%rax, %rcx
	cmpb	$0, 40(%rcx)
	je	.L1159
	testq	%rdx, %rdx
	jle	.L1135
	movzwl	36(%rcx), %eax
	cmpq	%rdx, %rax
	jge	.L1136
.L1135:
	movq	$1, (%rbx)
	movq	$0, 8(%rbx)
.L1133:
	leaq	-16(%rbp), %rsp
	movq	%rbx, %rax
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1136:
	movq	%r8, %rsi
	leaq	32(%rsp), %r8
	call	hrdbf_get
	movzbl	33(%rsp), %edx
	movq	40(%rsp), %rcx
	testl	%eax, %eax
	jne	.L1160
	movzbl	32(%rsp), %eax
	cmpb	$67, %al
	je	.L1161
	cmpb	$77, %al
	je	.L1162
	cmpb	$78, %al
	je	.L1163
	cmpb	$68, %al
	je	.L1164
	movzbl	60(%rsp), %eax
	movq	$3, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.L1133
	.p2align 4,,10
	.p2align 3
.L1162:
	testq	%rcx, %rcx
	leaq	80(%rsp), %rax
	movb	$0, 80(%rsp)
	movq	64(%rsp), %rdx
	cmove	%rax, %rcx
	call	*%rsi
	testq	%rax, %rax
	je	.L1165
.L1147:
	movq	%rax, 8(%rbx)
	movq	%rbx, %rax
	movq	$4, (%rbx)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1161:
	movzbl	%dl, %r8d
	testq	%rcx, %rcx
	je	.L1166
.L1140:
	movq	%r8, %rdx
	call	*%rsi
	testq	%rax, %rax
	jne	.L1147
	leaq	.LC24(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L1166:
	leaq	80(%rsp), %rcx
	movq	%rcx, %rax
	leaq	(%rcx,%r8), %r9
	testb	%dl, %dl
	je	.L1140
	testb	$1, %r9b
	je	.L1142
	leaq	81(%rsp), %rax
	movb	$32, (%rcx)
	cmpq	%rax, %r9
	je	.L1140
	.p2align 4
	.p2align 4
	.p2align 3
.L1142:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rax, %r9
	jne	.L1142
	jmp	.L1140
	.p2align 4,,10
	.p2align 3
.L1163:
	movzbl	34(%rsp), %eax
	salq	$16, %rdx
	salq	$8, %rax
	orq	%rdx, %rax
	orq	$12, %rax
	movq	%rax, (%rbx)
	movq	48(%rsp), %rax
	movq	%rax, 8(%rbx)
	jmp	.L1133
	.p2align 4,,10
	.p2align 3
.L1164:
	movl	56(%rsp), %eax
	movq	$11, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.L1133
.L1159:
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
.L1160:
	leaq	.LC23(%rip), %rcx
	call	hrdbf_app_fail
.L1165:
	leaq	.LC25(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_deleted
	.def	hrdbf_deleted;	.scl	2;	.type	32;	.endef
hrdbf_deleted:
	cmpb	$0, 40(%rcx)
	movl	$6, %eax
	je	.L1167
	movq	24(%rcx), %rax
	movl	16(%rcx), %r9d
	xorl	%r8d, %r8d
	cmpq	%rax, %r9
	jb	.L1169
	movzwl	34(%rcx), %r8d
	subq	$1, %rax
	imulq	%r8, %rax
	movzwl	32(%rcx), %r8d
	addq	(%rcx), %rax
	cmpb	$42, (%rax,%r8)
	sete	%r8b
.L1169:
	movb	%r8b, (%rdx)
	xorl	%eax, %eax
.L1167:
	ret
	.section .rdata,"dr"
	.align 8
.LC26:
	.ascii "' numeric content overflows int64\0"
	.align 8
.LC27:
	.ascii "' content is not valid for its type\0"
.LC28:
	.ascii "version byte 0x\0"
	.align 8
.LC29:
	.ascii " is not 0x03 (dBASE III table without memo; 0x83/0xF5 carry a memo file)\0"
.LC30:
	.ascii "implausible header length \0"
.LC31:
	.ascii " or record length \0"
.LC32:
	.ascii " for file size \0"
.LC33:
	.ascii "field descriptor \0"
	.align 8
.LC34:
	.ascii " truncated before end of header\0"
	.align 8
.LC35:
	.ascii "more than 2046 field descriptors\0"
.LC36:
	.ascii " has an empty name\0"
.LC37:
	.ascii "duplicate field name '\0"
.LC38:
	.ascii "'\0"
.LC39:
	.ascii "field '\0"
.LC40:
	.ascii "' has zero width\0"
.LC41:
	.ascii "C field '\0"
.LC42:
	.ascii "' declares decimals\0"
.LC43:
	.ascii "N field '\0"
.LC44:
	.ascii "' width \0"
.LC45:
	.ascii " / decimals \0"
.LC46:
	.ascii " outside supported range\0"
.LC47:
	.ascii "L field '\0"
	.align 8
.LC48:
	.ascii "' width must be 1 with no decimals\0"
.LC49:
	.ascii "D field '\0"
	.align 8
.LC50:
	.ascii "' width must be 8 with no decimals\0"
.LC51:
	.ascii "M field '\0"
	.align 8
.LC52:
	.ascii "' width must be 10 with no decimals\0"
.LC53:
	.ascii "' has unsupported type '\0"
.LC54:
	.ascii "' (only C/N/D/L, no memo)\0"
	.align 8
.LC55:
	.ascii "field widths exceed the 65535 record limit\0"
	.align 8
.LC56:
	.ascii "field descriptors not terminated by 0x0D\0"
.LC57:
	.ascii "table declares no fields\0"
	.align 8
.LC58:
	.ascii "field widths plus delete flag sum to \0"
.LC59:
	.ascii " but header record length is \0"
	.align 8
.LC60:
	.ascii "nonzero byte between field descriptors and header end\0"
.LC61:
	.ascii "header record count \0"
.LC62:
	.ascii " exceeds the \0"
.LC63:
	.ascii " records physically present\0"
	.align 8
.LC64:
	.ascii "unexpected trailing bytes after the last record (no 0x1A terminator)\0"
.LC65:
	.ascii "record \0"
.LC66:
	.ascii " has delete flag 0x\0"
.LC67:
	.ascii " (expected space or '*')\0"
.LC68:
	.ascii " field '\0"
	.align 8
.LC69:
	.ascii " (logical byte must be T/F/Y/N/?/space)\0"
.LC70:
	.ascii " inside a deleted record\0"
	.text
	.p2align 4
	.globl	hrdbf_open_memo
	.def	hrdbf_open_memo;	.scl	2;	.type	32;	.endef
hrdbf_open_memo:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	andq	$-16, %rsp
	addq	$-128, %rsp
	movb	$0, 32800(%rcx)
	movb	$0, 32800+hrdbf_open_tmp(%rip)
	movq	$0, (%rcx)
	movq	$0, 8(%rcx)
	movl	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	movq	$0, 48(%rcx)
	movq	$0, 56(%rcx)
	movl	$16842752, 36(%rcx)
	movb	$0, 40(%rcx)
	movq	$0, hrdbf_open_tmp(%rip)
	movq	$0, 8+hrdbf_open_tmp(%rip)
	movl	$0, 16+hrdbf_open_tmp(%rip)
	movq	$0, 24+hrdbf_open_tmp(%rip)
	movq	$0, 48+hrdbf_open_tmp(%rip)
	movq	$0, 56+hrdbf_open_tmp(%rip)
	movl	$16842752, 36+hrdbf_open_tmp(%rip)
	movb	$0, 40+hrdbf_open_tmp(%rip)
	cmpq	$32, %r8
	jbe	.L1263
	movzbl	(%rdx), %eax
	movq	%rdx, %rsi
	movq	%r8, %rdi
	cmpb	$3, %al
	je	.L1175
	cmpb	$-125, %al
	jne	.L1225
	testq	%r9, %r9
	je	.L1225
.L1175:
	movq	48(%rbp), %rax
	movq	%r9, 48+hrdbf_open_tmp(%rip)
	movq	%rax, 56+hrdbf_open_tmp(%rip)
	movzwl	8(%rsi), %r12d
	movw	%r12w, 32+hrdbf_open_tmp(%rip)
	movzwl	10(%rsi), %eax
	movw	%ax, 34+hrdbf_open_tmp(%rip)
	movl	4(%rsi), %r14d
	movl	%r14d, 16+hrdbf_open_tmp(%rip)
	cmpw	$32, %r12w
	jbe	.L1178
	movzwl	%r12w, %r15d
	cmpq	%r15, %rdi
	jb	.L1178
	testl	%eax, %eax
	je	.L1178
	movq	%r15, %rcx
	movl	%eax, 48(%rsp)
	movl	$1, %r11d
	leaq	32(%rsi), %rdx
	andl	$65504, %ecx
	movq	%rsi, 24(%rbp)
	leaq	hrdbf_open_tmp(%rip), %r13
	movw	%r12w, 46(%rsp)
	movq	%rdi, 32(%rbp)
	movq	%rcx, 72(%rsp)
	movl	$32, %ecx
	movl	%r14d, 52(%rsp)
	movl	%r11d, %r14d
	movq	%r9, 40(%rbp)
	movq	%rcx, %r9
.L1204:
	cmpb	$13, (%rdx)
	je	.L1264
	movq	72(%rsp), %rax
	cmpq	%rax, %r9
	je	.L1265
	movzwl	36+hrdbf_open_tmp(%rip), %eax
	cmpw	$2046, %ax
	je	.L1266
	leal	1(%rax), %esi
	movq	%rax, %r12
	movq	%rax, 64(%rsp)
	movzwl	%ax, %ecx
	movw	%si, 36+hrdbf_open_tmp(%rip)
	salq	$4, %r12
	xorl	%eax, %eax
	leaq	0(%r13,%r12), %r10
	.p2align 5
	.p2align 4
	.p2align 3
.L1187:
	movzbl	(%rdx,%rax), %r8d
	movb	%r8b, 64(%r10,%rax)
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L1187
	movq	%rcx, %rax
	salq	$4, %rax
	movzbl	64(%rax,%r13), %edi
	testb	%dil, %dil
	je	.L1267
	xorl	%r11d, %r11d
	movzwl	%si, %esi
	movq	%r15, 56(%rsp)
	leaq	hrdbf_open_tmp(%rip), %r8
	addl	$1, %r11d
	cmpl	%esi, %r11d
	jnb	.L1268
	.p2align 4
	.p2align 3
.L1223:
	movl	%edi, %r15d
	xorl	%eax, %eax
	jmp	.L1192
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1270:
	movzbl	64(%r10,%rax), %r15d
.L1192:
	cmpb	%r15b, 64(%r8,%rax)
	jne	.L1269
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L1270
	movq	%rbx, %rcx
	leaq	.LC37(%rip), %rdx
	call	dset
	movq	64(%rsp), %rdx
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%r13, %rdx
	call	dname
	leaq	.LC38(%rip), %rdx
	call	dcat
	jmp	.L1174
	.p2align 4,,10
	.p2align 3
.L1178:
	leaq	.LC30(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movzwl	32+hrdbf_open_tmp(%rip), %edx
	movq	%rbx, %rcx
	call	ddec
	leaq	.LC31(%rip), %rdx
	movq	%rbx, %rcx
	call	dcat
	movzwl	34+hrdbf_open_tmp(%rip), %edx
	movq	%rbx, %rcx
	call	ddec
	leaq	.LC32(%rip), %rdx
	movq	%rbx, %rcx
	call	dcat
	movq	%rdi, %rdx
	movq	%rbx, %rcx
	call	ddec
.L1174:
	movl	$1, %eax
.L1172:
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
.L1269:
	addl	$1, %r11d
	addq	$16, %r8
	cmpl	%esi, %r11d
	jb	.L1223
.L1268:
	leaq	4(%rcx), %rax
	movzbl	11(%rdx), %r10d
	movq	56(%rsp), %r15
	salq	$4, %rax
	addq	%r13, %rax
	movb	%r10b, 11(%rax)
	movzbl	16(%rdx), %r8d
	movb	%r8b, 12(%rax)
	movzbl	17(%rdx), %r11d
	movw	%r14w, 14(%rax)
	movb	%r11b, 13(%rax)
	testb	%r8b, %r8b
	je	.L1271
	cmpb	$67, %r10b
	je	.L1272
	cmpb	$78, %r10b
	je	.L1273
	cmpb	$76, %r10b
	je	.L1274
	cmpb	$68, %r10b
	je	.L1275
	cmpb	$77, %r10b
	jne	.L1201
	cmpq	$0, 40(%rbp)
	je	.L1201
	cmpw	$10, 12(%rax)
	je	.L1195
	movq	%rbx, %rcx
	leaq	.LC51(%rip), %rdx
	call	dset
	leaq	64(%r13,%r12), %rdx
	movq	%rbx, %rcx
	call	dname
	leaq	.LC52(%rip), %rdx
	call	dcat
	jmp	.L1174
	.p2align 4,,10
	.p2align 3
.L1263:
	leaq	.LC15(%rip), %rdx
	call	dset
	jmp	.L1174
.L1225:
	leaq	.LC28(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movzbl	(%rsi), %edx
	movq	%rbx, %rcx
	call	dhex
	leaq	.LC29(%rip), %rdx
	movq	%rbx, %rcx
	call	dcat
	movl	$2, %eax
	jmp	.L1172
.L1272:
	testb	%r11b, %r11b
	jne	.L1276
.L1195:
	addl	%r8d, %r14d
	cmpl	$65535, %r14d
	ja	.L1277
	addq	$32, %r9
	addq	$32, %rdx
	cmpq	%r15, %r9
	jb	.L1204
	leaq	.LC56(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	jmp	.L1174
.L1275:
	cmpw	$8, 12(%rax)
	je	.L1195
	movq	%rbx, %rcx
	leaq	.LC49(%rip), %rdx
	call	dset
	leaq	64(%r13,%r12), %rdx
	movq	%rbx, %rcx
	call	dname
	leaq	.LC50(%rip), %rdx
	call	dcat
	jmp	.L1174
	.p2align 4,,10
	.p2align 3
.L1273:
	cmpb	$17, %r11b
	ja	.L1226
	cmpb	%r8b, %r11b
	jb	.L1195
.L1226:
	movq	%rcx, %rdi
	leaq	.LC43(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	addq	$4, %rdi
	movq	%rbx, %rcx
	leaq	64(%r13,%r12), %rdx
	call	dname
	movq	%rdi, %rsi
	leaq	.LC44(%rip), %rdx
	call	dcat
	salq	$4, %rsi
	movq	%rbx, %rcx
	addq	%r13, %rsi
	movzbl	12(%rsi), %edx
	call	ddec
	leaq	.LC45(%rip), %rdx
	movq	%rbx, %rcx
	call	dcat
	movzbl	13(%rsi), %edx
	movq	%rbx, %rcx
	call	ddec
	leaq	.LC46(%rip), %rdx
	movq	%rbx, %rcx
	call	dcat
.L1186:
	movl	$4, %eax
	jmp	.L1172
.L1274:
	cmpw	$1, 12(%rax)
	je	.L1195
	movq	%rbx, %rcx
	leaq	.LC47(%rip), %rdx
	call	dset
	leaq	64(%r13,%r12), %rdx
	movq	%rbx, %rcx
	call	dname
	leaq	.LC48(%rip), %rdx
	call	dcat
	jmp	.L1174
	.p2align 4,,10
	.p2align 3
.L1264:
	movq	%r9, %rcx
	movl	%r14d, %r11d
	movl	48(%rsp), %eax
	movl	52(%rsp), %r14d
	movzwl	36+hrdbf_open_tmp(%rip), %r9d
	movzwl	46(%rsp), %r12d
	movq	24(%rbp), %rsi
	movq	32(%rbp), %rdi
	testw	%r9w, %r9w
	je	.L1278
	movq	%rcx, %rdx
	addq	$1, %rdx
	cmpl	%r11d, %eax
	je	.L1206
	jmp	.L1279
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L1207:
	addq	$1, %rdx
	cmpb	$0, -1(%rsi,%rdx)
	jne	.L1280
.L1206:
	cmpq	%r15, %rdx
	jb	.L1207
	movl	%r11d, %edx
	movq	%rdi, %rax
	movl	%r14d, %ecx
	movq	%rdx, %r11
	movq	%rdx, 72(%rsp)
	subq	%r15, %rax
	xorl	%edx, %edx
	divq	%r11
	cmpq	%rcx, %rax
	jb	.L1281
	movq	72(%rsp), %rax
	imulq	%rcx, %rax
	addq	%r15, %rax
	cmpq	%rax, %rdi
	je	.L1209
	movq	%rdi, %rdx
	subq	%rax, %rdx
	cmpq	$1, %rdx
	jne	.L1210
	cmpb	$26, (%rsi,%rax)
	je	.L1209
.L1210:
	leaq	.LC64(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	jmp	.L1174
	.p2align 4,,10
	.p2align 3
.L1265:
	movq	%rbx, %rcx
	leaq	.LC33(%rip), %rdx
	call	dset
	movzwl	36+hrdbf_open_tmp(%rip), %eax
	movq	%rbx, %rcx
	leaq	1(%rax), %rdx
	call	ddec
	leaq	.LC34(%rip), %rdx
	movq	%rbx, %rcx
	call	dcat
	jmp	.L1174
.L1266:
	leaq	.LC35(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	jmp	.L1186
.L1267:
	movq	%rbx, %rcx
	leaq	.LC33(%rip), %rdx
	call	dset
	movzwl	36+hrdbf_open_tmp(%rip), %edx
	movq	%rbx, %rcx
	call	ddec
	leaq	.LC36(%rip), %rdx
	movq	%rbx, %rcx
	call	dcat
	jmp	.L1174
.L1271:
	movq	%rbx, %rcx
	leaq	.LC39(%rip), %rdx
	call	dset
	leaq	64(%r13,%r12), %rdx
	movq	%rbx, %rcx
	call	dname
	leaq	.LC40(%rip), %rdx
	call	dcat
	jmp	.L1174
.L1279:
	movq	%rbx, %rcx
	leaq	.LC58(%rip), %rdx
	call	dset
	movl	%r11d, %edx
	movq	%rbx, %rcx
	call	ddec
	movq	%rbx, %rcx
	leaq	.LC59(%rip), %rdx
	call	dcat
	movzwl	34+hrdbf_open_tmp(%rip), %edx
	movq	%rbx, %rcx
	call	ddec
	jmp	.L1174
.L1278:
	leaq	.LC57(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	jmp	.L1174
.L1277:
	leaq	.LC55(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	jmp	.L1186
.L1276:
	leaq	.LC41(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	leaq	64(%r13,%r12), %rdx
	movq	%rbx, %rcx
	call	dname
	leaq	.LC42(%rip), %rdx
	call	dcat
.L1196:
	movl	$3, %eax
	jmp	.L1172
.L1201:
	movq	%rcx, %rdi
	leaq	.LC39(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movq	%rbx, %rcx
	leaq	64(%r13,%r12), %rdx
	call	dname
	leaq	.LC53(%rip), %rdx
	call	dcat
	movq	%rdi, %rax
	movb	$0, 81(%rsp)
	movq	%rbx, %rcx
	salq	$4, %rax
	movzbl	75(%rax,%r13), %eax
	leal	-32(%rax), %edx
	cmpb	$95, %dl
	movl	$63, %edx
	cmovnb	%edx, %eax
	leaq	80(%rsp), %rdx
	movb	%al, 80(%rsp)
	call	dcat
	leaq	.LC54(%rip), %rdx
	movq	%rbx, %rcx
	call	dcat
	jmp	.L1196
.L1280:
	leaq	.LC60(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	jmp	.L1174
.L1209:
	testl	%r14d, %r14d
	movq	%rsi, hrdbf_open_tmp(%rip)
	leaq	(%rsi,%r15), %rdx
	sete	%al
	xorl	%r10d, %r10d
	movq	%rdi, 8+hrdbf_open_tmp(%rip)
	movb	$1, 40+hrdbf_open_tmp(%rip)
	movq	$1, 24+hrdbf_open_tmp(%rip)
	movb	%al, 39+hrdbf_open_tmp(%rip)
	movb	%al, 38+hrdbf_open_tmp(%rip)
	testq	%rcx, %rcx
	je	.L1260
	movzwl	%r9w, %eax
	movq	%rbx, 16(%rbp)
	movq	%rdi, %r11
	leaq	80(%rsp), %r8
	movq	%rsi, 24(%rbp)
	movq	%r10, %rsi
	movq	24(%rbp), %r10
	movq	%rdx, %rdi
	movl	%eax, 64(%rsp)
	movl	%r12d, %eax
	movl	%r14d, %edx
	movq	%rcx, %r12
	leaq	hrdbf_open_tmp(%rip), %r15
	movl	%eax, %ecx
.L1219:
	movzbl	(%rdi), %r13d
	addq	$1, %rsi
	cmpb	$32, %r13b
	je	.L1213
	cmpb	$42, %r13b
	jne	.L1282
.L1213:
	movq	%r15, 56(%rsp)
	movl	$1, %ebx
	movl	%edx, %eax
	movq	%rdi, %r14
	movq	%rsi, 24+hrdbf_open_tmp(%rip)
	movl	%ebx, %edx
	movq	%rsi, %rdi
	movl	%eax, %ebx
	movl	%ecx, %esi
.L1218:
	movq	%r15, %rcx
	movq	%r11, 32(%rbp)
	movq	%r10, 24(%rbp)
	movl	%edx, 52(%rsp)
	call	hrdbf_get
	movl	52(%rsp), %edx
	movq	24(%rbp), %r10
	testl	%eax, %eax
	movq	32(%rbp), %r11
	jne	.L1283
	addl	$1, %edx
	cmpl	%edx, 64(%rsp)
	jnb	.L1218
	movq	72(%rsp), %rax
	movl	%esi, %ecx
	movq	%rdi, %rsi
	movq	%r14, %rdi
	movl	%ebx, %edx
	movq	56(%rsp), %r14
	addq	%rax, %rdi
	cmpq	%rsi, %r12
	jne	.L1219
	movq	%r11, %rdi
	movq	16(%rbp), %rbx
	movq	%r14, %r11
	movl	%ecx, %r12d
	movq	%r10, %rsi
	movl	%edx, %r14d
	jmp	.L1220
.L1260:
	leaq	hrdbf_open_tmp(%rip), %r11
.L1220:
	movw	%r12w, 32(%rbx)
	leaq	hrdbf_open_tmp(%rip), %rdx
	xorl	%r9d, %r9d
	movq	$1, 24+hrdbf_open_tmp(%rip)
	movq	%rdi, 8(%rbx)
	movq	24+hrdbf_open_tmp(%rip), %rax
	movq	%rsi, (%rbx)
	movq	%rax, 24(%rbx)
	movzwl	34+hrdbf_open_tmp(%rip), %eax
	movl	%r14d, 16(%rbx)
	movw	%ax, 34(%rbx)
	movzwl	36+hrdbf_open_tmp(%rip), %r8d
	movw	%r8w, 36(%rbx)
	movzbl	38+hrdbf_open_tmp(%rip), %eax
	movb	%al, 38(%rbx)
	movzbl	39+hrdbf_open_tmp(%rip), %eax
	movb	%al, 39(%rbx)
	movq	48+hrdbf_open_tmp(%rip), %rax
	movq	%rax, 48(%rbx)
	movq	56+hrdbf_open_tmp(%rip), %rax
	movq	%rax, 56(%rbx)
	movl	$75, %eax
.L1212:
	cmpl	%r8d, %r9d
	jnb	.L1284
	leaq	-11(%rax), %rcx
.L1221:
	movzbl	(%r11,%rcx), %r10d
	movb	%r10b, (%rbx,%rcx)
	addq	$1, %rcx
	cmpq	%rax, %rcx
	jne	.L1221
	movzbl	75(%rdx), %ecx
	addl	$1, %r9d
	addq	$16, %rdx
	movb	%cl, (%rbx,%rax)
	movzbl	60(%rdx), %ecx
	movb	%cl, 1(%rbx,%rax)
	movzbl	61(%rdx), %ecx
	movb	%cl, 2(%rbx,%rax)
	movzwl	62(%rdx), %ecx
	movw	%cx, 3(%rbx,%rax)
	addq	$16, %rax
	jmp	.L1212
.L1283:
	movq	16(%rbp), %rbx
	movl	%edx, 64(%rsp)
	leaq	.LC65(%rip), %rdx
	movl	%eax, 72(%rsp)
	movq	%rbx, %rcx
	call	dset
	movq	%rdi, %rdx
	movq	%rbx, %rcx
	call	ddec
	leaq	.LC68(%rip), %rdx
	movq	%rbx, %rcx
	call	dcat
	movl	64(%rsp), %r9d
	movq	%rbx, %rcx
	leal	3(%r9), %edx
	leal	-1(%r9), %esi
	salq	$4, %rdx
	addq	%r15, %rdx
	call	dname
	movl	72(%rsp), %eax
	leaq	.LC27(%rip), %rdx
	cmpl	$4, %eax
	jne	.L1215
	leaq	.LC26(%rip), %rdx
.L1215:
	movq	%rbx, %rcx
	movl	%eax, 72(%rsp)
	call	dcat
	movl	%esi, %edx
	movl	72(%rsp), %eax
	salq	$4, %rdx
	cmpb	$76, 75(%rdx,%r15)
	je	.L1285
.L1216:
	cmpb	$42, %r13b
	jne	.L1172
	leaq	.LC70(%rip), %rdx
	movq	%rbx, %rcx
	movl	%eax, 72(%rsp)
	call	dcat
	movl	72(%rsp), %eax
	jmp	.L1172
.L1281:
	movq	%rbx, %rcx
	leaq	.LC61(%rip), %rdx
	call	dset
	movl	16+hrdbf_open_tmp(%rip), %edx
	movq	%rbx, %rcx
	call	ddec
	movq	%rbx, %rcx
	leaq	.LC62(%rip), %rdx
	call	dcat
	movzwl	32+hrdbf_open_tmp(%rip), %edx
	movzwl	34+hrdbf_open_tmp(%rip), %ecx
	movq	%rdi, %rax
	subq	%rdx, %rax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rbx, %rcx
	movq	%rax, %rdx
	call	ddec
	leaq	.LC63(%rip), %rdx
	movq	%rbx, %rcx
	call	dcat
	jmp	.L1174
.L1284:
	movb	$1, 40(%rbx)
	xorl	%eax, %eax
	jmp	.L1172
.L1282:
	movq	16(%rbp), %rbx
	leaq	.LC65(%rip), %rdx
	movq	%rbx, %rcx
	call	dset
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	call	ddec
	leaq	.LC66(%rip), %rdx
	movq	%rbx, %rcx
	call	dcat
	movzbl	%r13b, %edx
	movq	%rbx, %rcx
	call	dhex
	leaq	.LC67(%rip), %rdx
	movq	%rbx, %rcx
	call	dcat
	movl	$5, %eax
	jmp	.L1172
.L1285:
	leaq	.LC69(%rip), %rdx
	movq	%rbx, %rcx
	call	dcat
	movl	72(%rsp), %eax
	jmp	.L1216
	.p2align 4
	.globl	hrdbf_open
	.def	hrdbf_open;	.scl	2;	.type	32;	.endef
hrdbf_open:
	subq	$56, %rsp
	xorl	%r9d, %r9d
	movq	$0, 32(%rsp)
	call	hrdbf_open_memo
	addq	$56, %rsp
	ret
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
	movq	(%rcx), %rdx
	movl	$4, %eax
	movq	8(%rcx), %r8
	movzbl	%dl, %ecx
	movq	%rsp, %rbp
	andq	$-16, %rsp
	cmpl	$12, %ecx
	ja	.L1290
	je	.L1311
	cmpl	$5, %ecx
	je	.L1293
	shrq	$8, %rdx
	jne	.L1290
	xorl	%eax, %eax
	cmpl	$11, %ecx
	jne	.L1290
	movl	$4, %eax
	cmpq	$99991231, %r8
	ja	.L1290
	xorl	%eax, %eax
	testq	%r8, %r8
	je	.L1290
	movabsq	$3777893186295716171, %rax
	mulq	%r8
	movl	$4, %eax
	shrq	$11, %rdx
	movq	%rdx, %rcx
	leal	-1(%rdx), %edx
	cmpl	$9998, %edx
	ja	.L1290
	movabsq	$2951479051793528259, %r9
	movq	%r8, %rax
	shrq	$2, %rax
	mulq	%r9
	movq	%rdx, %r10
	shrq	$4, %rdx
	movq	%rdx, %rax
	shrq	$2, %r10
	mulq	%r9
	movq	%rdx, %r9
	andq	$-4, %rdx
	shrq	$2, %r9
	leaq	(%rdx,%r9), %rax
	movq	%r10, %r9
	leaq	(%rax,%rax,4), %rax
	salq	$2, %rax
	subq	%rax, %r9
	leaq	(%r10,%r10,4), %rax
	leaq	(%rax,%rax,4), %rax
	leal	-1(%r9), %edx
	salq	$2, %rax
	subq	%rax, %r8
	je	.L1306
	cmpl	$11, %edx
	ja	.L1306
	leaq	days.0(%rip), %rax
	movl	(%rax,%rdx,4), %eax
	cmpq	$2, %r9
	je	.L1312
.L1295:
	cmpl	%r8d, %eax
	setb	%al
	movzbl	%al, %eax
	sall	$2, %eax
.L1290:
	leave
	ret
	.p2align 4,,10
	.p2align 3
.L1311:
	movq	%rdx, %rcx
	shrq	$32, %rcx
	jne	.L1290
	movq	%rdx, %rcx
	shrq	$16, %rcx
	je	.L1290
	testb	$-1, %ch
	jne	.L1290
	leave
	movzbl	%dh, %edx
	cmpl	%ecx, %edx
	setnb	%al
	cmpl	$17, %edx
	seta	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1293:
	movabsq	$-9223372036854775803, %rax
	leave
	cmpq	%rax, %rdx
	setne	%al
	shrq	$63, %rdx
	andl	%edx, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1306:
	leave
	movl	$4, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L1312:
	testb	$3, %cl
	jne	.L1295
	imull	$-1030792151, %ecx, %ecx
	movl	%ecx, %edx
	rorl	$2, %edx
	cmpl	$42949672, %edx
	jbe	.L1296
	addl	$1, %eax
	jmp	.L1295
.L1296:
	rorl	$4, %ecx
	xorl	%edx, %edx
	cmpl	$10737418, %ecx
	setbe	%dl
	addl	%edx, %eax
	jmp	.L1295
	.p2align 4
	.globl	hrv_valtype
	.def	hrv_valtype;	.scl	2;	.type	32;	.endef
hrv_valtype:
	pushq	%rbp
	movzbl	(%rcx), %eax
	movl	$63, %edx
	movq	%rsp, %rbp
	andq	$-16, %rsp
	cmpl	$12, %eax
	ja	.L1313
	leaq	CSWTCH.578(%rip), %rdx
	movzbl	(%rdx,%rax), %edx
.L1313:
	leave
	movl	%edx, %eax
	ret
	.p2align 4
	.globl	hrv_i64
	.def	hrv_i64;	.scl	2;	.type	32;	.endef
hrv_i64:
	pushq	%rbp
	movq	%rdx, %r11
	movq	%rsp, %rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$48, %rsp
	movq	(%rcx), %rbx
	movq	8(%rcx), %rdi
	leaq	32(%rsp), %rcx
	movq	%rbx, 32(%rsp)
	movq	%rdi, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1323
	movzbl	%bl, %esi
	cmpl	$12, %esi
	je	.L1330
	testl	%esi, %esi
	je	.L1321
	cmpl	$9, %esi
	je	.L1321
	leaq	-24(%rbp), %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1330:
	andb	$-1, %bh
	jne	.L1331
.L1321:
	movq	%rdi, (%r11)
.L1318:
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1323:
	leaq	-24(%rbp), %rsp
	movl	$4, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1331:
	movl	$2, %eax
	jmp	.L1318
	.p2align 4
	.globl	hrv_equal
	.def	hrv_equal;	.scl	2;	.type	32;	.endef
hrv_equal:
	pushq	%rbp
	movl	$4, %r11d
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
	subq	$96, %rsp
	movq	(%rcx), %rsi
	movq	8(%rcx), %rdi
	movq	(%rdx), %r12
	movq	8(%rdx), %r13
	leaq	48(%rsp), %r14
	movq	%rsi, 48(%rsp)
	movq	%r14, %rcx
	movq	%rdi, 56(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1332
	movq	%r12, 48(%rsp)
	movq	%r14, %rcx
	movq	%r13, 56(%rsp)
	call	hrv_validate
	movl	%eax, %r11d
	testl	%eax, %eax
	jne	.L1351
	movzbl	%sil, %edx
	movzbl	%r12b, %r15d
	cmpb	$11, %sil
	jne	.L1334
	cmpl	$11, %r15d
	jne	.L1334
.L1347:
	xorl	%eax, %eax
	cmpq	%rdi, %r13
	sete	%al
	movl	%eax, (%rbx)
.L1332:
	leaq	-56(%rbp), %rsp
	movl	%r11d, %eax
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
.L1334:
	cmpl	$1, %edx
	je	.L1352
	cmpl	$1, %r15d
	je	.L1352
	cmpl	$3, %edx
	jne	.L1338
	cmpl	$3, %r15d
	jne	.L1338
	testq	%rdi, %rdi
	sete	%al
	testq	%r13, %r13
	setne	%dl
	xorl	%edx, %eax
	movzbl	%al, %eax
	movl	%eax, (%rbx)
	jmp	.L1332
	.p2align 4,,10
	.p2align 3
.L1338:
	movq	%rsi, 48(%rsp)
	movq	%r14, %rcx
	movq	%rdi, 56(%rsp)
	movl	%edx, 44(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1340
	movl	44(%rsp), %edx
	cmpl	$12, %edx
	je	.L1372
	testl	%edx, %edx
	je	.L1343
	cmpl	$9, %edx
	je	.L1343
.L1340:
	movq	%rsi, 48(%rsp)
	leaq	80(%rsp), %rdx
	leaq	72(%rsp), %r8
	movq	%r14, %rcx
	movq	%rdi, 56(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	je	.L1373
.L1349:
	movl	$1, %r11d
	jmp	.L1332
	.p2align 4,,10
	.p2align 3
.L1372:
	testl	$65280, %esi
	jne	.L1340
.L1343:
	movq	%r12, 48(%rsp)
	movq	%r14, %rcx
	movq	%r13, 56(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1340
	cmpl	$12, %r15d
	je	.L1374
	testl	%r15d, %r15d
	je	.L1347
	cmpl	$9, %r15d
	jne	.L1340
	jmp	.L1347
	.p2align 4,,10
	.p2align 3
.L1351:
	movl	$4, %r11d
	jmp	.L1332
	.p2align 4,,10
	.p2align 3
.L1352:
	xorl	%eax, %eax
	cmpl	%edx, %r15d
	sete	%al
	movl	%eax, (%rbx)
	jmp	.L1332
	.p2align 4,,10
	.p2align 3
.L1374:
	testl	$65280, %r12d
	je	.L1347
	jmp	.L1340
	.p2align 4,,10
	.p2align 3
.L1373:
	movq	%r12, 48(%rsp)
	leaq	88(%rsp), %rdx
	leaq	76(%rsp), %r8
	movq	%r14, %rcx
	movq	%r13, 56(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L1349
	xorl	%edx, %edx
	movsd	80(%rsp), %xmm0
	ucomisd	88(%rsp), %xmm0
	setnp	%dl
	cmove	%edx, %eax
	movl	%eax, (%rbx)
	jmp	.L1332
	.p2align 4
	.globl	hrv_compare
	.def	hrv_compare;	.scl	2;	.type	32;	.endef
hrv_compare:
	pushq	%rbp
	movl	$4, %r11d
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	movq	%r8, %r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$80, %rsp
	movq	(%rcx), %rsi
	movq	8(%rcx), %rdi
	movq	(%rdx), %r12
	movq	8(%rdx), %r13
	leaq	32(%rsp), %rbx
	movq	%rsi, 32(%rsp)
	movq	%rbx, %rcx
	movq	%rdi, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1375
	movq	%r12, 32(%rsp)
	movq	%rbx, %rcx
	movq	%r13, 40(%rsp)
	call	hrv_validate
	movl	%eax, %r11d
	testl	%eax, %eax
	jne	.L1389
	movq	%rsi, 32(%rsp)
	movq	%rbx, %rcx
	movzbl	%sil, %r15d
	movq	%rdi, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1377
	cmpl	$12, %r15d
	je	.L1399
	testl	%r15d, %r15d
	je	.L1379
	cmpl	$9, %r15d
	je	.L1379
.L1377:
	movq	%rsi, 32(%rsp)
	leaq	64(%rsp), %rdx
	leaq	56(%rsp), %r8
	movq	%rbx, %rcx
	movq	%rdi, 40(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	je	.L1400
.L1385:
	movl	$1, %r11d
.L1375:
	leaq	-56(%rbp), %rsp
	movl	%r11d, %eax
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
.L1399:
	testl	$65280, %esi
	jne	.L1377
.L1379:
	movq	%r12, 32(%rsp)
	movq	%rbx, %rcx
	movq	%r13, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1377
	movzbl	%r12b, %eax
	cmpb	$12, %r12b
	je	.L1401
	testl	%eax, %eax
	je	.L1382
	cmpl	$9, %eax
	jne	.L1377
	jmp	.L1382
	.p2align 4,,10
	.p2align 3
.L1389:
	movl	$4, %r11d
	jmp	.L1375
	.p2align 4,,10
	.p2align 3
.L1401:
	testl	$65280, %r12d
	jne	.L1377
.L1382:
	xorl	%eax, %eax
	cmpq	%r13, %rdi
	movq	$-1, %rdx
	setg	%al
	cmovl	%rdx, %rax
	movq	%rax, (%r14)
	jmp	.L1375
	.p2align 4,,10
	.p2align 3
.L1400:
	movq	%r12, 32(%rsp)
	leaq	72(%rsp), %rdx
	leaq	60(%rsp), %r8
	movq	%rbx, %rcx
	movq	%r13, 40(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L1385
	movsd	64(%rsp), %xmm1
	movsd	72(%rsp), %xmm0
	movq	$-1, %rax
	comisd	%xmm1, %xmm0
	ja	.L1386
	xorl	%eax, %eax
	comisd	%xmm0, %xmm1
	seta	%al
.L1386:
	movq	%rax, (%r14)
	jmp	.L1375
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
	jne	.L1406
	movzbl	%r11b, %ecx
	cmpb	$12, %r11b
	ja	.L1408
	movl	$1, %edx
	salq	%cl, %rdx
	testl	$6665, %edx
	jne	.L1404
	cmpl	$1, %ecx
	jne	.L1408
	movl	$1, (%rsi)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1404:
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
.L1408:
	leaq	-16(%rbp), %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L1406:
	leaq	-16(%rbp), %rsp
	movl	$4, %eax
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
	movq	%r9, %r12
	pushq	%rdi
	movq	%r8, %rdi
	pushq	%rsi
	movl	$4, %esi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$80, %rsp
	movq	(%rcx), %rbx
	movq	8(%rcx), %r13
	leaq	32(%rsp), %rcx
	movq	%rbx, 32(%rsp)
	movq	%r13, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1410
	movzbl	%bl, %r14d
	movl	%eax, %esi
	movq	%r13, %rcx
	cmpl	$11, %r14d
	je	.L1468
	cmpl	$12, %r14d
	jne	.L1437
	movl	%ebx, %r14d
	movl	$1, %r10d
	movzbl	%bh, %ebx
	movabsq	$-3689348814741910323, %r8
	shrl	$16, %r14d
	negq	%rcx
	leaq	47(%rsp), %r9
	cmovs	%r13, %rcx
	.p2align 6
	.p2align 4
	.p2align 3
.L1418:
	movq	%rcx, %rax
	mulq	%r8
	movq	%rcx, %rax
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %r15
	addq	%r15, %r15
	subq	%r15, %rax
	addl	$48, %eax
	movb	%al, (%r9,%r10)
	movq	%rcx, %rax
	movq	%rdx, %rcx
	movq	%r10, %rdx
	addq	$1, %r10
	cmpq	$9, %rax
	ja	.L1418
	movl	%edx, %r9d
	cmpl	%edx, %ebx
	jb	.L1469
	movl	$1, %ecx
.L1419:
	leal	1(%rcx,%rbx), %eax
.L1420:
	movq	%r13, %rdx
	shrq	$63, %rdx
	addl	%edx, %eax
	movl	%r14d, %edx
	cmpq	%rdx, %rdi
	jb	.L1421
	movq	%rdx, (%r12)
	cmpl	%eax, %r14d
	jb	.L1470
	subl	%eax, %r14d
	movq	%r11, %rax
	movl	%r14d, %edx
	addq	%r11, %rdx
	testl	%r14d, %r14d
	je	.L1429
	movq	%rdx, %r8
	subq	%r11, %r8
	andl	$1, %r8d
	je	.L1428
	leaq	1(%r11), %rax
	movb	$32, (%r11)
	cmpq	%rdx, %rax
	je	.L1429
	.p2align 4
	.p2align 4
	.p2align 3
.L1428:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rdx, %rax
	jne	.L1428
.L1429:
	testq	%r13, %r13
	jns	.L1427
	movl	%r14d, %eax
	addl	$1, %r14d
	movb	$45, (%r11,%rax)
.L1427:
	leal	-1(%rbx), %r8d
	leal	(%rcx,%r8), %eax
	leal	(%r14,%rax), %edi
	jmp	.L1431
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L1441:
	movl	%edx, %eax
.L1431:
	movl	%edi, %edx
	movl	$48, %r10d
	subl	%eax, %edx
	cmpl	%r9d, %eax
	jnb	.L1430
	movl	%eax, %r10d
	movzbl	48(%rsp,%r10), %r10d
.L1430:
	movb	%r10b, (%r11,%rdx)
	leal	-1(%rax), %edx
	cmpl	%ebx, %eax
	jne	.L1441
	testl	%eax, %eax
	je	.L1410
	leal	(%r14,%rcx), %edx
	movb	$46, (%r11,%rdx)
	leal	(%rax,%rdx), %edx
.L1434:
	movl	%edx, %eax
	subl	%r8d, %eax
	cmpl	%r9d, %r8d
	jb	.L1432
.L1471:
	movb	$48, (%r11,%rax)
	subl	$1, %r8d
	movl	%edx, %eax
	subl	%r8d, %eax
	cmpl	%r9d, %r8d
	jnb	.L1471
.L1432:
	movl	%r8d, %ecx
	movzbl	48(%rsp,%rcx), %ecx
	movb	%cl, (%r11,%rax)
	subl	$1, %r8d
	jnb	.L1434
.L1410:
	leaq	-56(%rbp), %rsp
	movl	%esi, %eax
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
.L1437:
	movl	$1, %esi
	jmp	.L1410
	.p2align 4,,10
	.p2align 3
.L1468:
	cmpq	$7, %rdi
	jbe	.L1421
	movq	$8, (%r12)
	testq	%r13, %r13
	jne	.L1414
	movl	$36, %edx
	.p2align 6
	.p2align 4
	.p2align 3
.L1416:
	movq	%rdx, %rax
	shrq	%cl, %rax
	andl	$1, %eax
	cmpq	$1, %rax
	sbbl	%eax, %eax
	andl	$-15, %eax
	addl	$47, %eax
	movb	%al, (%r11,%rcx)
	addq	$1, %rcx
	cmpq	$8, %rcx
	jne	.L1416
	jmp	.L1410
	.p2align 4,,10
	.p2align 3
.L1469:
	movl	%edx, %ecx
	subl	%ebx, %ecx
	testl	%ebx, %ebx
	jne	.L1419
	movl	%ecx, %eax
	jmp	.L1420
	.p2align 4,,10
	.p2align 3
.L1414:
	movabsq	$3777893186295716171, %rax
	movb	$47, 2(%r11)
	movabsq	$2951479051793528259, %r9
	mulq	%r13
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
	jmp	.L1410
	.p2align 4,,10
	.p2align 3
.L1421:
	movl	$3, %esi
	jmp	.L1410
	.p2align 4,,10
	.p2align 3
.L1470:
	testl	%r14d, %r14d
	je	.L1410
	leaq	(%r11,%rdx), %rax
	andl	$1, %edx
	je	.L1424
	movb	$42, (%r11)
	addq	$1, %r11
	cmpq	%r11, %rax
	je	.L1410
	.p2align 5
	.p2align 4
	.p2align 3
.L1424:
	movb	$42, (%r11)
	addq	$2, %r11
	movb	$42, -1(%r11)
	cmpq	%r11, %rax
	jne	.L1424
	jmp	.L1410
	.p2align 4
	.globl	hrv_arith
	.def	hrv_arith;	.scl	2;	.type	32;	.endef
hrv_arith:
	pushq	%rbp
	movl	%ecx, %r11d
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	movl	$4, %r13d
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	movq	%r9, %rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$112, %rsp
	movq	(%rdx), %rdi
	movq	8(%rdx), %r12
	movq	(%r8), %r14
	movq	8(%r8), %r15
	leaq	48(%rsp), %rbx
	movq	%rdi, 48(%rsp)
	movq	%rbx, %rcx
	movq	%r12, 56(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1472
	movq	%r14, 48(%rsp)
	movq	%rbx, %rcx
	movq	%r15, 56(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1472
	leal	-43(%r11), %r13d
	andl	$-3, %r13d
	movl	%r13d, 44(%rsp)
	je	.L1518
	cmpl	$42, %r11d
	je	.L1518
	leal	-37(%r11), %ecx
	movl	$1, %r13d
	cmpl	$57, %ecx
	ja	.L1472
	movl	$1, %eax
	salq	%cl, %rax
	movq	%rax, %rcx
	andl	$1376, %ecx
	movq	%rcx, 32(%rsp)
	jne	.L1486
	movabsq	$144115188075855873, %rcx
	testq	%rcx, %rax
	je	.L1472
	movq	%rdi, 48(%rsp)
	leaq	72(%rsp), %rdx
	leaq	64(%rsp), %r8
	movq	%rbx, %rcx
	movq	%r12, 56(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L1498
	movq	%r14, 48(%rsp)
	leaq	80(%rsp), %rdx
	leaq	68(%rsp), %r8
	movq	%rbx, %rcx
	movq	%r15, 56(%rsp)
	call	hrv_to_double
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.L1498
	movsd	80(%rsp), %xmm0
	cmpl	$37, %r11d
	je	.L1533
	movsd	72(%rsp), %xmm1
	movq	%xmm0, %r8
	movabsq	$9223372036854775807, %r9
	movabsq	$9223372036854775807, %rax
	andq	%r8, %rax
	movq	%xmm1, %rcx
	andq	%rcx, %r9
	testq	%rcx, %rcx
	js	.L1534
	testq	%r9, %r9
	jne	.L1509
.L1504:
	testq	%rax, %rax
	je	.L1516
	movabsq	$9218868437227405312, %rax
	testq	%r8, %r8
	cmovns	32(%rsp), %rax
	movq	%rax, 32(%rsp)
.L1502:
	movq	32(%rsp), %rax
	movq	$517, (%rsi)
	movq	%rax, 8(%rsi)
.L1472:
	leaq	-56(%rbp), %rsp
	movl	%r13d, %eax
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
.L1518:
	movq	%rdi, 48(%rsp)
	movq	%rbx, %rcx
	movzbl	%dil, %r13d
	movq	%r12, 56(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L1486
	cmpl	$12, %r13d
	je	.L1535
	testl	%r13d, %r13d
	je	.L1478
	cmpl	$9, %r13d
	jne	.L1486
.L1478:
	movq	%r14, 48(%rsp)
	movq	%rbx, %rcx
	movq	%r15, 56(%rsp)
	call	hrv_validate
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.L1486
	movzbl	%r14b, %eax
	cmpb	$12, %r14b
	je	.L1536
	testl	%eax, %eax
	je	.L1481
	cmpl	$9, %eax
	je	.L1481
	.p2align 4
	.p2align 3
.L1486:
	movq	%rdi, 48(%rsp)
	leaq	96(%rsp), %rdx
	leaq	80(%rsp), %r8
	movq	%rbx, %rcx
	movq	%r12, 56(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	jne	.L1498
	movq	%r14, 48(%rsp)
	leaq	104(%rsp), %rdx
	leaq	88(%rsp), %r8
	movq	%rbx, %rcx
	movq	%r15, 56(%rsp)
	call	hrv_to_double
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.L1498
	movsd	104(%rsp), %xmm1
	cmpl	$43, %r11d
	je	.L1537
	movl	44(%rsp), %eax
	testl	%eax, %eax
	je	.L1538
	cmpl	$42, %r11d
	je	.L1539
	pxor	%xmm0, %xmm0
	ucomisd	%xmm0, %xmm1
	jp	.L1519
	je	.L1514
.L1519:
	movsd	96(%rsp), %xmm0
	movl	$517, %eax
	divsd	%xmm1, %xmm0
.L1492:
	movq	%rax, (%rsi)
	movsd	%xmm0, 8(%rsi)
	jmp	.L1472
	.p2align 4,,10
	.p2align 3
.L1535:
	testl	$65280, %edi
	je	.L1478
	jmp	.L1486
	.p2align 4,,10
	.p2align 3
.L1536:
	testl	$65280, %r14d
	jne	.L1486
.L1481:
	movq	$0, (%rsi)
	cmpl	$43, %r11d
	je	.L1540
	movl	44(%rsp), %edx
	testl	%edx, %edx
	je	.L1541
	imulq	%r12, %r15
	movq	%r15, 8(%rsi)
	jmp	.L1472
	.p2align 4,,10
	.p2align 3
.L1498:
	movl	$1, %r13d
	jmp	.L1472
	.p2align 4,,10
	.p2align 3
.L1533:
	pxor	%xmm1, %xmm1
	ucomisd	%xmm1, %xmm0
	jp	.L1500
	jne	.L1500
	movq	$0, (%rsi)
	movq	$0, 8(%rsi)
	jmp	.L1472
	.p2align 4,,10
	.p2align 3
.L1540:
	addq	%r12, %r15
	movq	%r15, 8(%rsi)
	jmp	.L1472
	.p2align 4,,10
	.p2align 3
.L1537:
	addsd	96(%rsp), %xmm1
	movapd	%xmm1, %xmm0
.L1531:
	movl	88(%rsp), %eax
	movl	80(%rsp), %ecx
	cmpl	%ecx, %eax
	cmovb	%rcx, %rax
	salq	$8, %rax
	orq	$5, %rax
	jmp	.L1492
	.p2align 4,,10
	.p2align 3
.L1500:
	movsd	72(%rsp), %xmm1
	movsd	%xmm0, 96(%rsp)
	movsd	%xmm1, 88(%rsp)
/APP
 # 101 "runtime/hrvalue.c" 1
	fldl 96(%rsp)
	fldl 88(%rsp)
	1: fprem
	fnstsw %ax
	test $4,%ah
	jnz 1b
	fstpl 104(%rsp)
	fstp %st(0)
 # 0 "" 2
/NO_APP
	movq	104(%rsp), %rax
	movq	%rax, 32(%rsp)
	jmp	.L1502
	.p2align 4,,10
	.p2align 3
.L1514:
	movl	$5, %r13d
	jmp	.L1472
	.p2align 4,,10
	.p2align 3
.L1534:
	testq	%r9, %r9
	je	.L1504
	movabsq	$4841369599423283199, %rcx
	movq	%rax, %xmm1
	cmpq	%rax, %rcx
	jb	.L1505
	cvttsd2siq	%xmm1, %rcx
	pxor	%xmm2, %xmm2
	cvtsi2sdq	%rcx, %xmm2
	ucomisd	%xmm1, %xmm2
	jp	.L1515
	je	.L1505
.L1515:
	movabsq	$9221120237041090560, %rax
	movq	%rax, 32(%rsp)
	jmp	.L1502
	.p2align 4,,10
	.p2align 3
.L1538:
	movsd	96(%rsp), %xmm0
	subsd	%xmm1, %xmm0
	jmp	.L1531
.L1516:
	movabsq	$4607182418800017408, %rax
	movq	%rax, 32(%rsp)
	jmp	.L1502
.L1541:
	subq	%r15, %r12
	movq	%r12, 8(%rsi)
	jmp	.L1472
.L1539:
	mulsd	96(%rsp), %xmm1
	movl	$255, %ecx
	movl	88(%rsp), %eax
	addl	80(%rsp), %eax
	cmpl	%ecx, %eax
	cmova	%rcx, %rax
	salq	$8, %rax
	movapd	%xmm1, %xmm0
	orq	$5, %rax
	jmp	.L1492
.L1509:
	movsd	%xmm1, 88(%rsp)
	movsd	%xmm0, 96(%rsp)
/APP
 # 107 "runtime/hrvalue.c" 1
	fldl 96(%rsp)
	fldl 88(%rsp)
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
	fstpl 104(%rsp)
 # 0 "" 2
/NO_APP
	movq	104(%rsp), %rax
	movq	%rax, 32(%rsp)
	jmp	.L1502
.L1505:
	movq	%r9, 88(%rsp)
	movsd	%xmm0, 96(%rsp)
/APP
 # 107 "runtime/hrvalue.c" 1
	fldl 96(%rsp)
	fldl 88(%rsp)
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
	fstpl 104(%rsp)
 # 0 "" 2
/NO_APP
	movabsq	$4841369599423283199, %rcx
	movsd	104(%rsp), %xmm0
	cmpq	%rax, %rcx
	jb	.L1532
	cvttsd2siq	%xmm1, %rax
	testb	$1, %al
	je	.L1532
	pxor	%xmm1, %xmm1
	subsd	%xmm0, %xmm1
	movsd	%xmm1, 32(%rsp)
	jmp	.L1502
.L1532:
	movq	%xmm0, 32(%rsp)
	jmp	.L1502
	.section .rdata,"dr"
	.align 8
.LC73:
	.ascii "DBF value type outside admitted operation\0"
.LC74:
	.ascii "ok\0"
	.align 8
.LC75:
	.ascii "DBF decimal numeric cannot enter I64 operation\0"
	.align 8
.LC76:
	.ascii "DBF value output buffer too short\0"
	.align 8
.LC77:
	.ascii "DBF value tag or metadata invalid\0"
	.align 8
.LC78:
	.ascii "DBF arithmetic division by zero\0"
.LC79:
	.ascii "DBF unknown value error\0"
	.text
	.p2align 4
	.globl	hrv_error_name
	.def	hrv_error_name;	.scl	2;	.type	32;	.endef
hrv_error_name:
	leaq	.LC76(%rip), %rax
	cmpl	$3, %ecx
	je	.L1542
	ja	.L1544
	leaq	.LC73(%rip), %rax
	cmpl	$1, %ecx
	je	.L1542
	cmpl	$2, %ecx
	leaq	.LC74(%rip), %rdx
	leaq	.LC75(%rip), %rax
	cmovne	%rdx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.L1544:
	leaq	.LC77(%rip), %rax
	cmpl	$4, %ecx
	je	.L1542
	cmpl	$5, %ecx
	leaq	.LC78(%rip), %rax
	leaq	.LC79(%rip), %rdx
	cmovne	%rdx, %rax
.L1542:
	ret
	.p2align 4
	.globl	hrdbf_fmt_fixed
	.def	hrdbf_fmt_fixed;	.scl	2;	.type	32;	.endef
hrdbf_fmt_fixed:
	cmpl	$32, %r9d
	ja	.L1679
	pushq	%rbp
	movq	%xmm2, %rax
	movq	%rsp, %rbp
	pushq	%r15
	movq	%rax, %r15
	pushq	%r14
	movl	%edx, %r14d
	shrq	$63, %r15
	movabsq	$9218868437227405312, %rdx
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	movq	%rcx, %rsi
	movq	%rax, %rcx
	pushq	%rbx
	andq	%rdx, %rcx
	andq	$-16, %rsp
	subq	$928, %rsp
	cmpq	%rdx, %rcx
	je	.L1556
	movabsq	$4503599627370495, %rdx
	movl	%r9d, %edi
	andq	%rax, %rdx
	testq	%rcx, %rcx
	je	.L1680
	shrq	$52, %rax
	btsq	$52, %rdx
	movl	$2, 560(%rsp)
	movl	$2, %r8d
	andl	$2047, %eax
	movq	%rdx, 272(%rsp)
	leaq	272(%rsp), %rbx
	subl	$1075, %eax
	testl	%r9d, %r9d
	je	.L1561
.L1560:
	xorl	%r11d, %r11d
	xorl	%r9d, %r9d
	leaq	272(%rsp), %rbx
	.p2align 4
	.p2align 3
.L1568:
	testl	%r8d, %r8d
	je	.L1571
	movl	%r8d, %r12d
	movq	%rbx, %rdx
	xorl	%r13d, %r13d
	leaq	(%rbx,%r12,4), %r10
	.p2align 5
	.p2align 4
	.p2align 3
.L1569:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%r13, %rcx
	movl	%ecx, -4(%rdx)
	shrq	$32, %rcx
	movq	%rcx, %r13
	cmpq	%r10, %rdx
	jne	.L1569
	testq	%rcx, %rcx
	je	.L1571
	movl	%ecx, 272(%rsp,%r12,4)
	addl	$1, %r8d
	movl	$1, %r11d
.L1571:
	addl	$1, %r9d
	cmpl	%edi, %r9d
	jb	.L1568
	testb	%r11b, %r11b
	je	.L1561
	movl	%r8d, 560(%rsp)
.L1561:
	addl	%edi, %eax
	movl	%eax, %edx
	js	.L1681
	movq	%rbx, %rcx
	call	bn_shl
	movl	560(%rsp), %r9d
.L1578:
	movabsq	$19342813113834067, %r11
	xorl	%r12d, %r12d
	movl	%r12d, %eax
	cmpl	$1, %r9d
	je	.L1591
	.p2align 4
	.p2align 3
.L1595:
	cmpl	$48, %r12d
	je	.L1587
	leal	-1(%r9), %r8d
	testl	%r9d, %r9d
	je	.L1682
	movl	%r8d, %eax
	movl	%r9d, %r10d
	movl	272(%rsp,%rax,4), %ecx
.L1597:
	leaq	(%rbx,%rax,4), %r9
	xorl	%eax, %eax
	jmp	.L1589
	.p2align 4,,10
	.p2align 3
.L1683:
	movl	%r8d, %edx
	movl	272(%rsp,%rdx,4), %ecx
.L1589:
	salq	$32, %rax
	subl	$1, %r8d
	subq	$4, %r9
	orq	%rax, %rcx
	movq	%rcx, %rdx
	shrq	$9, %rdx
	movq	%rdx, %rax
	mulq	%r11
	movq	%rcx, %rax
	shrq	$11, %rdx
	movl	%edx, 4(%r9)
	imulq	$1000000000, %rdx, %rdx
	subq	%rdx, %rax
	cmpl	$-1, %r8d
	jne	.L1683
	movl	%eax, %ecx
	cmpl	$1, %r10d
	je	.L1684
	leal	-1(%r10), %edx
	movq	%rdx, %rax
	leaq	(%rbx,%rdx,4), %rdx
	jmp	.L1592
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1594:
	subq	$4, %rdx
	cmpl	$1, %eax
	je	.L1623
	subl	$1, %eax
.L1592:
	movl	(%rdx), %r8d
	movl	%r10d, %r9d
	movl	%eax, %r10d
	testl	%r8d, %r8d
	je	.L1594
	movl	%ecx, 80(%rsp,%r12,4)
	addq	$1, %r12
.L1686:
	movl	%r12d, %eax
	cmpl	$1, %r9d
	jne	.L1595
.L1591:
	movl	272(%rsp), %ecx
	testl	%ecx, %ecx
	je	.L1596
	xorl	%r8d, %r8d
	movl	$1, %r10d
	cmpl	$48, %eax
	je	.L1587
	xorl	%eax, %eax
	jmp	.L1597
.L1680:
	testq	%rdx, %rdx
	jne	.L1685
	testq	%r15, %r15
	je	.L1620
	testl	%r14d, %r14d
	je	.L1556
	movb	$45, (%rsi)
	movl	$1, %eax
	jmp	.L1562
	.p2align 4,,10
	.p2align 3
.L1623:
	movl	%ecx, 80(%rsp,%r12,4)
	movl	$1, %r9d
	addq	$1, %r12
	jmp	.L1686
.L1620:
	xorl	%eax, %eax
.L1562:
	testl	%edi, %edi
	je	.L1563
	leal	2(%rax,%rdi), %r8d
	cmpl	%r8d, %r14d
	jnb	.L1687
.L1556:
	xorl	%edx, %edx
.L1553:
	leaq	-56(%rbp), %rsp
	movl	%edx, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	ret
.L1679:
	xorl	%eax, %eax
	ret
.L1685:
	movq	%rdx, 272(%rsp)
	shrq	$32, %rdx
	jne	.L1566
	movl	$1, 560(%rsp)
	movl	$1, %r8d
	movl	$-1074, %eax
	testl	%r9d, %r9d
	jne	.L1560
.L1567:
	movl	$1074, %edx
	leaq	272(%rsp), %rbx
	jmp	.L1577
.L1682:
	leaq	80(%rsp), %rax
	testb	$1, %r12b
	je	.L1586
	movl	$0, (%rax,%r12,4)
	addq	$1, %r12
	cmpl	$48, %r12d
	je	.L1587
.L1586:
	movl	$0, (%rax,%r12,4)
	movl	$0, 4(%rax,%r12,4)
	addq	$2, %r12
	cmpl	$48, %r12d
	jne	.L1586
.L1587:
	movl	$48, %r13d
.L1618:
	movl	80(%rsp), %eax
	subl	$1, %r13d
.L1599:
	movl	%eax, 80(%rsp)
	movl	%r13d, %eax
	movl	$1, %r8d
	leaq	69(%rsp), %r10
	movl	80(%rsp,%rax,4), %ecx
	movl	$3435973837, %r9d
	.p2align 6
	.p2align 4
	.p2align 3
.L1600:
	movl	%ecx, %eax
	movl	%ecx, %edx
	movl	%ecx, %ebx
	imulq	%r9, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %r11d
	movl	%eax, %ecx
	addl	%r11d, %r11d
	subl	%r11d, %edx
	movq	%r8, %r11
	addl	$48, %edx
	movb	%dl, (%r10,%r8)
	leaq	1(%r8), %r8
	cmpl	$9, %ebx
	ja	.L1600
	leal	-1(%r11), %r10d
	leaq	576(%rsp), %rax
	movl	%r11d, %r9d
	movq	%rax, %r8
	movl	%r10d, %ecx
	jmp	.L1602
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1688:
	movl	%ecx, %edx
	movzbl	70(%rsp,%rdx), %edx
.L1602:
	subl	$1, %ecx
	movb	%dl, (%r8)
	addq	$1, %r8
	cmpl	$-1, %ecx
	jne	.L1688
	testl	%r13d, %r13d
	je	.L1603
	movq	%r15, 56(%rsp)
	leaq	80(%rsp), %r12
	leal	-1(%r13), %edx
	movl	$3435973837, %r9d
	movq	%r11, 48(%rsp)
	leaq	(%r12,%rdx,4), %rbx
	movq	%rax, 40(%rsp)
	.p2align 4
	.p2align 3
.L1605:
	movl	%r10d, %r15d
	movl	(%rbx), %edx
	addl	$9, %r10d
	movl	%r10d, %ecx
	.p2align 6
	.p2align 4
	.p2align 3
.L1604:
	movl	%edx, %eax
	movl	%ecx, %r11d
	subl	$1, %ecx
	imulq	%r9, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %r8d
	addl	%r8d, %r8d
	subl	%r8d, %edx
	addl	$48, %edx
	movb	%dl, 576(%rsp,%r11)
	movl	%eax, %edx
	cmpl	%ecx, %r15d
	jne	.L1604
	leaq	-4(%rbx), %rdx
	cmpq	%rbx, %r12
	je	.L1689
	movq	%rdx, %rbx
	jmp	.L1605
.L1689:
	movq	48(%rsp), %r11
	leal	0(%r13,%r13,8), %r9d
	movq	56(%rsp), %r15
	movq	40(%rsp), %rax
	addl	%r11d, %r9d
	cmpl	%r9d, %edi
	jnb	.L1669
.L1606:
	movl	%r9d, %ecx
	subl	%edi, %ecx
	testl	%edi, %edi
	jne	.L1609
	leal	(%rcx,%r15), %edx
	cmpl	%edx, %r14d
	jb	.L1556
	xorl	%r11d, %r11d
	testq	%r15, %r15
	je	.L1610
	movb	$45, (%rsi)
	movl	$1, %r11d
.L1610:
	movl	%ecx, %r8d
	movl	%r11d, %r10d
	addq	%rax, %r8
	subl	%eax, %r10d
	.p2align 5
	.p2align 4
	.p2align 3
.L1612:
	movzbl	(%rax), %ebx
	leal	(%r10,%rax), %edx
	addq	$1, %rax
	movb	%bl, (%rsi,%rdx)
	cmpq	%rax, %r8
	jne	.L1612
	leal	(%rcx,%r11), %edx
	testl	%edi, %edi
	je	.L1553
	jmp	.L1613
	.p2align 4,,10
	.p2align 3
.L1603:
	cmpl	%r11d, %edi
	jb	.L1606
.L1669:
	leal	2(%rdi,%r15), %edx
	cmpl	%edx, %r14d
	jb	.L1556
	testq	%r15, %r15
	jne	.L1628
	movq	%rsi, %r8
	movl	$1, %edx
.L1608:
	movb	$48, (%r8)
.L1613:
	cmpl	%r9d, %edi
	movl	%r9d, %r10d
	leal	1(%rdx), %r8d
	movl	%edx, %eax
	cmovbe	%edi, %r10d
	movb	$46, (%rsi,%rax)
	subl	%r10d, %edi
	je	.L1614
	leal	1(%rdi,%rdx), %ecx
	movl	%r8d, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.L1615:
	movl	%eax, %edx
	addl	$1, %eax
	movb	$48, (%rsi,%rdx)
	cmpl	%eax, %ecx
	jne	.L1615
	addl	%edi, %r8d
.L1614:
	subl	%r10d, %r9d
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L1616:
	leal	(%rax,%r9), %ecx
	leal	(%r8,%rax), %edx
	addl	$1, %eax
	movzbl	576(%rsp,%rcx), %ecx
	movb	%cl, (%rsi,%rdx)
	cmpl	%r10d, %eax
	jb	.L1616
	leal	(%r10,%r8), %edx
	jmp	.L1553
.L1596:
	testl	%eax, %eax
	jne	.L1690
	xorl	%r13d, %r13d
	jmp	.L1599
.L1681:
	negl	%edx
.L1577:
	movq	%rbx, %rcx
	call	bn_shr_round
	movl	560(%rsp), %r9d
	cmpl	$3, %eax
	je	.L1579
	cmpl	$2, %eax
	jne	.L1578
	testb	$1, 272(%rsp)
	je	.L1578
.L1579:
	testl	%r9d, %r9d
	je	.L1622
	movl	%r9d, %edx
	movq	%rbx, %rcx
	movl	$1, %eax
	leaq	(%rbx,%rdx,4), %r8
.L1583:
	movl	(%rcx), %r10d
	addq	$4, %rcx
	addq	%r10, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %r8
	jne	.L1583
	testq	%rax, %rax
	je	.L1578
	addl	$1, %r9d
.L1582:
	movl	%r9d, 560(%rsp)
	movl	$1, 272(%rsp,%rdx,4)
	jmp	.L1578
.L1628:
	movl	$1, %ecx
.L1607:
	movb	$45, (%rsi)
	leaq	1(%rsi), %r8
	movl	$2, %edx
	movl	$1, %r11d
.L1611:
	cmpl	%r9d, %edi
	jnb	.L1608
	jmp	.L1610
.L1563:
	leal	1(%rax), %edx
	cmpl	%edx, %r14d
	jb	.L1556
	movb	$48, (%rsi,%rax)
	jmp	.L1553
.L1687:
	movl	%eax, %edx
	movb	$48, (%rsi,%rdx)
	leal	2(%rax), %edx
	addl	$1, %eax
	movb	$46, (%rsi,%rax)
	movl	%edx, %eax
.L1564:
	movl	%eax, %ecx
	addl	$1, %eax
	movb	$48, (%rsi,%rcx)
	cmpl	%r8d, %eax
	jne	.L1564
	addl	%edi, %edx
	jmp	.L1553
.L1622:
	movl	$1, %r9d
	xorl	%edx, %edx
	jmp	.L1582
.L1566:
	movl	$2, 560(%rsp)
	testl	%r9d, %r9d
	je	.L1567
	movl	$2, %r8d
	movl	$-1074, %eax
	jmp	.L1560
.L1684:
	movl	%eax, 80(%rsp,%r12,4)
	addq	$1, %r12
	movl	%r12d, %eax
	jmp	.L1591
.L1690:
	movl	%eax, %r13d
	jmp	.L1618
.L1609:
	leal	1(%r9,%r15), %edx
	cmpl	%edx, %r14d
	jb	.L1556
	testq	%r15, %r15
	jne	.L1607
	movq	%rsi, %r8
	movl	$1, %edx
	xorl	%r11d, %r11d
	jmp	.L1611
	.p2align 4
	.globl	hrdbf_fmt_harbour
	.def	hrdbf_fmt_harbour;	.scl	2;	.type	32;	.endef
hrdbf_fmt_harbour:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movl	%r9d, %r12d
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$2336, %rsp
	movl	%edx, 24(%rbp)
	cmpl	$32, %r12d
	ja	.L1694
	movq	%xmm2, %rbx
	movq	%xmm2, 40(%rsp)
	movabsq	$9218868437227405312, %rdx
	movq	%rbx, %rax
	andq	%rdx, %rax
	cmpq	%rdx, %rax
	je	.L1694
	movabsq	$4503599627370495, %rdx
	movq	%rcx, %r14
	andq	%rbx, %rdx
	movq	%rdx, 56(%rsp)
	testq	%rax, %rax
	je	.L1987
	movq	40(%rsp), %rcx
	btsq	$52, 56(%rsp)
	movl	$2, %r10d
	shrq	$52, %rcx
	andl	$2047, %ecx
	leal	-1075(%rcx), %eax
	subl	$735, %ecx
	movl	%eax, 72(%rsp)
	movq	56(%rsp), %rax
	movl	%eax, %edx
	shrq	$32, %rax
.L1698:
	movl	%edx, 80(%rsp)
	movl	$340, %r9d
	xorl	%esi, %esi
	leaq	80(%rsp), %rbx
	movl	%eax, 84(%rsp)
	movl	%r10d, 368(%rsp)
	.p2align 4
	.p2align 3
.L1701:
	testl	%r10d, %r10d
	je	.L1704
	movl	%r10d, %edx
	movq	%rbx, %r8
	xorl	%eax, %eax
	leaq	(%rbx,%rdx,4), %r11
	.p2align 5
	.p2align 4
	.p2align 3
.L1702:
	movl	(%r8), %edi
	addq	$4, %r8
	leaq	(%rdi,%rdi,4), %rdi
	addq	%rdi, %rax
	movl	%eax, -4(%r8)
	shrq	$32, %rax
	cmpq	%r11, %r8
	jne	.L1702
	testq	%rax, %rax
	je	.L1704
	movl	%eax, 80(%rsp,%rdx,4)
	addl	$1, %r10d
	movl	$1, %esi
.L1704:
	subl	$1, %r9d
	jne	.L1701
	testb	%sil, %sil
	je	.L1708
	movl	%r10d, 368(%rsp)
.L1708:
	testl	%ecx, %ecx
	js	.L1709
	movl	%ecx, %edx
	movq	%rbx, %rcx
	call	bn_shl
	movl	368(%rsp), %edx
.L1710:
	movabsq	$19342813113834067, %rsi
	xorl	%edi, %edi
	xorl	%r11d, %r11d
	movl	%edi, %r10d
	cmpl	$1, %edx
	je	.L1722
	.p2align 4
	.p2align 3
.L1726:
	cmpl	$80, %edi
	je	.L1718
	leal	-1(%rdx), %r8d
	testl	%edx, %edx
	je	.L1988
	movl	%r8d, %ecx
	movl	%edx, %r13d
	movl	80(%rsp,%rcx,4), %eax
.L1731:
	leaq	(%rbx,%rcx,4), %r9
	xorl	%ecx, %ecx
	jmp	.L1720
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L1989:
	movl	%r8d, %eax
	movl	80(%rsp,%rax,4), %eax
.L1720:
	salq	$32, %rcx
	subl	$1, %r8d
	subq	$4, %r9
	orq	%rax, %rcx
	movq	%rcx, %rdx
	shrq	$9, %rdx
	movq	%rdx, %rax
	mulq	%rsi
	shrq	$11, %rdx
	movl	%edx, 4(%r9)
	imulq	$1000000000, %rdx, %rdx
	subq	%rdx, %rcx
	cmpl	$-1, %r8d
	jne	.L1989
	movl	%ecx, %r8d
	cmpl	$1, %r13d
	je	.L1990
	leal	-1(%r13), %edx
	movq	%rdx, %rax
	leaq	(%rbx,%rdx,4), %rcx
	jmp	.L1723
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1725:
	subq	$4, %rcx
	movl	$1, %r11d
	cmpl	$1, %eax
	je	.L1846
	subl	$1, %eax
.L1723:
	movl	(%rcx), %r9d
	movl	%r13d, %edx
	movl	%eax, %r13d
	testl	%r9d, %r9d
	je	.L1725
	movl	%r8d, 1296(%rsp,%rdi,4)
	addq	$1, %rdi
.L1995:
	movl	%edi, %r10d
	cmpl	$1, %edx
	jne	.L1726
.L1722:
	movl	80(%rsp), %eax
	testl	%eax, %eax
	je	.L1991
	movl	$1, %r13d
	cmpl	$80, %r10d
	je	.L1992
	xorl	%r8d, %r8d
	xorl	%ecx, %ecx
	jmp	.L1731
.L1991:
	testb	%r11b, %r11b
	je	.L1728
	movl	$1, 368(%rsp)
.L1728:
	testl	%r10d, %r10d
	jne	.L1730
	testl	%r12d, %r12d
	je	.L1699
	leal	2(%r12), %eax
	cmpl	%eax, 24(%rbp)
	jnb	.L1993
.L1694:
	xorl	%eax, %eax
.L1691:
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
.L1987:
	testq	%rdx, %rdx
	jne	.L1994
	testl	%r12d, %r12d
	je	.L1699
	leal	2(%r12), %eax
	cmpl	%eax, 24(%rbp)
	jb	.L1694
	movl	$11824, %r11d
	leaq	2(%rcx), %rdx
	movw	%r11w, (%rcx)
	leaq	(%rdx,%r12), %rcx
	andl	$1, %r12d
	je	.L1700
	movb	$48, (%rdx)
	leaq	3(%r14), %rdx
	cmpq	%rdx, %rcx
	je	.L1691
.L1700:
	movb	$48, (%rdx)
	addq	$2, %rdx
	movb	$48, -1(%rdx)
	cmpq	%rdx, %rcx
	jne	.L1700
	jmp	.L1691
	.p2align 4,,10
	.p2align 3
.L1846:
	movl	%r8d, 1296(%rsp,%rdi,4)
	movl	$1, %edx
	addq	$1, %rdi
	jmp	.L1995
.L1994:
	movq	56(%rsp), %rax
	movl	%eax, %edx
	shrq	$32, %rax
	jne	.L1996
	movl	$-1074, 72(%rsp)
	xorl	%eax, %eax
	movl	$-734, %ecx
	movl	$1, %r10d
	jmp	.L1698
.L1988:
	leaq	1296(%rsp), %rax
	testb	$1, %dil
	je	.L1717
	movl	$0, (%rax,%rdi,4)
	addq	$1, %rdi
	cmpl	$80, %edi
	je	.L1718
.L1717:
	movl	$0, (%rax,%rdi,4)
	movl	$0, 4(%rax,%rdi,4)
	addq	$2, %rdi
	cmpl	$80, %edi
	jne	.L1717
.L1718:
	testb	%r11b, %r11b
	je	.L1732
	movl	%edx, 368(%rsp)
.L1732:
	movl	$80, %r10d
.L1730:
	leal	-1(%r10), %eax
	movl	$1, %ecx
	movl	$3435973837, %ebx
	movl	1296(%rsp,%rax,4), %edx
	movq	%rax, %r9
	leaq	991(%rsp), %rsi
.L1735:
	movl	%edx, %r8d
	movl	%edx, %eax
	movl	%edx, %edi
	imulq	%rbx, %r8
	shrq	$35, %r8
	leal	(%r8,%r8,4), %r11d
	movl	%r8d, %edx
	addl	%r11d, %r11d
	subl	%r11d, %eax
	movq	%rcx, %r11
	addl	$48, %eax
	movb	%al, (%rsi,%rcx)
	leaq	1(%rcx), %rcx
	cmpl	$9, %edi
	ja	.L1735
	leaq	1616(%rsp), %rbx
	leal	-1(%r11), %esi
	movl	%r11d, 76(%rsp)
	movq	%rbx, 64(%rsp)
	movq	%rbx, %rcx
	movl	%esi, %edx
	jmp	.L1737
.L1997:
	movl	%edx, %eax
	movzbl	992(%rsp,%rax), %eax
.L1737:
	subl	$1, %edx
	movb	%al, (%rcx)
	addq	$1, %rcx
	cmpl	$-1, %edx
	jne	.L1997
	testl	%r9d, %r9d
	je	.L1738
	leaq	1296(%rsp), %r13
	leal	-2(%r10), %eax
	movl	$3435973837, %ebx
	leaq	0(%r13,%rax,4), %rdi
.L1740:
	movl	%esi, %r9d
	movl	(%rdi), %edx
	addl	$9, %esi
	movl	%esi, %ecx
	.p2align 6
	.p2align 4
	.p2align 3
.L1739:
	movl	%edx, %eax
	movl	%ecx, %r8d
	subl	$1, %ecx
	imulq	%rbx, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %r15d
	addl	%r15d, %r15d
	subl	%r15d, %edx
	addl	$48, %edx
	movb	%dl, 1616(%rsp,%r8)
	movl	%eax, %edx
	cmpl	%r9d, %ecx
	jne	.L1739
	leaq	-4(%rdi), %rax
	cmpq	%r13, %rdi
	je	.L1998
	movq	%rax, %rdi
	jmp	.L1740
.L1998:
	leal	-9(%r10,%r10,8), %eax
	addl	%r11d, %eax
	movl	%eax, 76(%rsp)
.L1738:
	movq	56(%rsp), %rax
	xorl	%r10d, %r10d
	movl	$340, %ebx
	leaq	384(%rsp), %rsi
	leaq	(%rax,%rax), %r15
	leaq	1(%r15), %rax
	movq	%rax, 384(%rsp)
	shrq	$32, %rax
	setne	%r10b
	xorl	%edi, %edi
	addl	$1, %r10d
	movl	%r10d, 672(%rsp)
	.p2align 4
	.p2align 3
.L1742:
	testl	%r10d, %r10d
	je	.L1745
	movl	%r10d, %edx
	movq	%rsi, %rcx
	xorl	%eax, %eax
	leaq	(%rsi,%rdx,4), %r8
	.p2align 5
	.p2align 4
	.p2align 3
.L1743:
	movl	(%rcx), %r9d
	addq	$4, %rcx
	leaq	(%r9,%r9,4), %r9
	addq	%r9, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %r8
	jne	.L1743
	testq	%rax, %rax
	je	.L1745
	movl	%eax, 384(%rsp,%rdx,4)
	addl	$1, %r10d
	movl	$1, %edi
.L1745:
	subl	$1, %ebx
	jne	.L1742
	testb	%dil, %dil
	je	.L1749
	movl	%r10d, 672(%rsp)
.L1749:
	movl	72(%rsp), %edi
	movq	%rsi, %rcx
	leal	339(%rdi), %edx
	movl	%edx, 52(%rsp)
	call	bn_shl
	cmpl	$-1074, %edi
	movl	52(%rsp), %edx
	movabsq	$4503599627370496, %rax
	setne	%r13b
	cmpq	%rax, 56(%rsp)
	sete	%al
	andb	%al, %r13b
	je	.L1750
	movl	$340, %r11d
	xorl	%r15d, %r15d
	movl	$2, %esi
	movabsq	$18014398509481983, %rax
	movq	%rax, 688(%rsp)
	leaq	688(%rsp), %r10
	movl	$2, 976(%rsp)
	.p2align 4
	.p2align 3
.L1751:
	testl	%esi, %esi
	je	.L1754
	movl	%esi, %edx
	movq	%r10, %rcx
	xorl	%eax, %eax
	leaq	(%r10,%rdx,4), %r8
	.p2align 5
	.p2align 4
	.p2align 3
.L1752:
	movl	(%rcx), %r9d
	addq	$4, %rcx
	leaq	(%r9,%r9,4), %r9
	addq	%r9, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %r8
	jne	.L1752
	testq	%rax, %rax
	je	.L1754
	movl	%eax, 688(%rsp,%rdx,4)
	movl	%r13d, %r15d
	addl	$1, %esi
.L1754:
	subl	$1, %r11d
	jne	.L1751
	testb	%r15b, %r15b
	je	.L1758
	movl	%esi, 976(%rsp)
.L1758:
	movl	72(%rsp), %edx
	addl	$338, %edx
.L1981:
	movq	%r10, %rcx
	leaq	992(%rsp), %rsi
	call	bn_shl
	cmpl	$1, 76(%rsp)
	je	.L1760
	movl	672(%rsp), %eax
	movl	76(%rsp), %esi
	movl	%r12d, 40(%rbp)
	movl	$1, %r13d
	movl	%ebx, 52(%rsp)
	leal	-1(%rsi), %r8d
	movl	%eax, 72(%rsp)
	movq	64(%rsp), %rsi
	movl	976(%rsp), %eax
	movq	%r14, 16(%rbp)
	movl	%r8d, %r14d
	leaq	1(%rsi), %rdi
	leaq	992(%rsp), %rsi
	movl	%eax, %ebx
.L1799:
	movq	64(%rsp), %rdx
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L1771:
	movzbl	(%rdx), %eax
	leaq	(%rcx,%rcx,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rcx
	cmpq	%rdi, %rdx
	jne	.L1771
	cmpb	$53, (%rdi)
	ja	.L1772
	je	.L1999
.L1773:
	movl	%r14d, %r8d
	cmpq	$9, %rcx
	ja	.L1851
.L2010:
	movl	%ecx, %eax
	xorl	%edx, %edx
	movl	$1, %r10d
.L1776:
	movl	%eax, 992(%rsp)
	xorl	%r11d, %r11d
	xorl	%r15d, %r15d
	movl	%edx, 996(%rsp)
	movl	%r10d, 1280(%rsp)
	testl	%r8d, %r8d
	je	.L1779
	.p2align 4
	.p2align 3
.L1778:
	testl	%r10d, %r10d
	je	.L1782
	movl	%r10d, %r9d
	movq	%rsi, %rdx
	xorl	%eax, %eax
	leaq	(%rsi,%r9,4), %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.L1780:
	movl	(%rdx), %r12d
	addq	$4, %rdx
	leaq	(%r12,%r12,4), %r12
	addq	%r12, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rdx, %rcx
	jne	.L1780
	testq	%rax, %rax
	je	.L1782
	movl	%eax, 992(%rsp,%r9,4)
	addl	$1, %r10d
	movl	$1, %r15d
.L1782:
	addl	$1, %r11d
	cmpl	%r11d, %r8d
	jne	.L1778
	testb	%r15b, %r15b
	je	.L1779
	movl	%r10d, 1280(%rsp)
.L1779:
	movl	%r8d, %edx
	movq	%rsi, %rcx
	call	bn_shl
	movl	1280(%rsp), %eax
	cmpl	%ebx, %eax
	jne	.L1985
	leal	-1(%rbx), %edx
	jmp	.L1790
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1792:
	movl	%edx, %ecx
	subl	$1, %edx
	movl	688(%rsp,%rcx,4), %r15d
	cmpl	%r15d, 992(%rsp,%rcx,4)
	jne	.L1985
.L1790:
	cmpl	$-1, %edx
	jne	.L1792
	movl	72(%rsp), %ecx
	xorl	%edx, %edx
	cmpl	%ecx, %eax
	jne	.L1793
.L1789:
	subl	$1, %eax
	jmp	.L1794
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1797:
	movl	%eax, %ecx
	subl	$1, %eax
	movl	384(%rsp,%rcx,4), %r15d
	cmpl	%r15d, 992(%rsp,%rcx,4)
	jne	.L2000
.L1794:
	cmpl	$-1, %eax
	jne	.L1797
	xorl	%eax, %eax
.L1796:
	testl	%eax, %eax
	sete	%al
.L1795:
	testl	%edx, %edx
	je	.L1793
	testb	%al, %al
	jne	.L1793
.L1788:
	addl	$1, %r13d
	subl	$1, %r14d
	addq	$1, %rdi
	cmpl	$18, %r13d
	je	.L1971
	movl	76(%rsp), %eax
	cmpl	%eax, %r13d
	jb	.L1799
.L1971:
	movl	52(%rsp), %ebx
	movq	16(%rbp), %r14
	movl	40(%rbp), %r12d
.L1760:
	movl	76(%rsp), %eax
	movl	$17, %r13d
	cmpl	%r13d, %eax
	cmovbe	%eax, %r13d
.L1801:
	movq	64(%rsp), %rdx
	movl	%r13d, %r9d
	xorl	%ecx, %ecx
	leaq	(%rdx,%r9), %r10
.L1802:
	movzbl	(%rdx), %eax
	leaq	(%rcx,%rcx,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rcx
	cmpq	%rdx, %r10
	jne	.L1802
	movl	76(%rsp), %eax
	cmpl	%eax, %r13d
	jnb	.L1803
	cmpb	$53, 1616(%rsp,%r9)
	ja	.L1804
	jne	.L1803
	testb	$1, %cl
	jne	.L1804
	movl	76(%rsp), %edi
	leal	1(%r13), %eax
	cmpl	%edi, %eax
	jnb	.L1803
	movq	64(%rsp), %r15
	leal	-2(%rdi), %eax
	subl	%r13d, %eax
	leaq	(%r15,%r9), %rdx
	leaq	1(%r15,%r9), %r9
	addq	%r9, %rax
	jmp	.L1805
.L2001:
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.L1803
.L1805:
	cmpb	$48, 1(%rdx)
	je	.L2001
.L1804:
	addq	$1, %rcx
.L1803:
	movabsq	$-3689348814741910323, %r10
	xorl	%r9d, %r9d
.L1806:
	movq	%rcx, %rax
	movl	%r9d, %r11d
	addq	$1, %rsi
	addl	$1, %r9d
	mulq	%r10
	movq	%rcx, %rax
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %r8
	addq	%r8, %r8
	subq	%r8, %rax
	movq	%rcx, %r8
	movq	%rdx, %rcx
	addl	$48, %eax
	movb	%al, -1(%rsi)
	cmpq	$9, %r8
	ja	.L1806
	movl	76(%rsp), %ecx
	cmpl	%r9d, %r13d
	jb	.L1807
	subl	$341, %ecx
	movl	%r11d, %r10d
.L1808:
	movq	64(%rsp), %rsi
	movl	%r9d, %r11d
	addq	%rsi, %r11
	movq	%rsi, %rdx
	addl	%esi, %r10d
	jmp	.L1810
.L2002:
	movl	%r10d, %eax
	subl	%edx, %eax
	movzbl	992(%rsp,%rax), %eax
.L1810:
	movb	%al, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %r11
	jne	.L2002
	cmpl	$1, %r9d
	je	.L1811
.L2004:
	leal	-1(%r9), %edx
	cmpb	$48, 1616(%rsp,%rdx)
	movq	%rdx, %rax
	jne	.L2003
	movl	%eax, %r9d
	cmpl	$1, %r9d
	jne	.L2004
.L1811:
	leal	1(%rcx,%r12), %r10d
	testl	%r10d, %r10d
	jle	.L1814
.L1815:
	cmpb	$48, 1616(%rsp)
	movl	$1, %edx
	jne	.L1818
	testl	%ecx, %ecx
	jns	.L2005
	testl	%r12d, %r12d
	jne	.L1830
	movl	24(%rbp), %eax
	testl	%eax, %eax
	jg	.L1980
	jmp	.L1694
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1858:
	movl	%eax, %edx
.L1826:
	cmpl	$1, %edx
	je	.L1815
	leal	-1(%rdx), %r8d
	cmpb	$48, 1616(%rsp,%r8)
	movq	%r8, %rax
	je	.L1858
.L1818:
	xorl	%eax, %eax
	testl	%ecx, %ecx
	cmovns	%ecx, %eax
	testl	%r12d, %r12d
	leal	1(%rax), %r9d
	leal	2(%r12,%rax), %eax
	cmovne	%eax, %r9d
	movl	$400, %eax
	cmpl	%eax, 24(%rbp)
	cmovle	24(%rbp), %eax
	cmpq	$0, 40(%rsp)
	jns	.L2006
	cmpl	%eax, %r9d
	jge	.L1694
	movb	$45, (%r14)
	leaq	1(%r14), %r9
	movl	$2, %eax
	movl	$1, %ebx
.L1835:
	testl	%ecx, %ecx
	js	.L1836
.L1829:
	leal	1(%rcx), %r9d
	xorl	%eax, %eax
	movslq	%r9d, %r9
.L1838:
	leal	(%rbx,%rax), %r8d
	movl	$48, %r10d
	cmpl	%edx, %eax
	jnb	.L1837
	movq	64(%rsp), %rsi
	movzbl	(%rsi,%rax), %r10d
.L1837:
	addq	$1, %rax
	movb	%r10b, (%r14,%r8)
	cmpq	%rax, %r9
	jne	.L1838
	leal	1(%rbx,%rcx), %eax
.L1839:
	testl	%r12d, %r12d
	je	.L1691
.L1840:
	movl	%eax, %r8d
	addl	$1, %r12d
	movl	%eax, %r10d
	movb	$46, (%r14,%r8)
	leal	(%r12,%rcx), %r11d
	leal	1(%rcx), %r8d
	subl	%ecx, %r10d
	jmp	.L1842
.L2008:
	cmpl	%edx, %r8d
	jnb	.L1860
	movslq	%r8d, %r9
	movzbl	1616(%rsp,%r9), %r9d
.L1841:
	addl	$1, %r8d
	movb	%r9b, (%r14,%rcx)
	cmpl	%r8d, %r11d
	je	.L2007
.L1842:
	leal	(%r10,%r8), %ecx
	testl	%r8d, %r8d
	jns	.L2008
.L1860:
	movl	$48, %r9d
	jmp	.L1841
.L1999:
	testb	$1, %cl
	jne	.L1772
	movl	76(%rsp), %edx
	leal	1(%r13), %eax
	cmpl	%edx, %eax
	jnb	.L1773
	leal	-2(%r14), %eax
	leaq	1(%rdi,%rax), %rdx
	movq	%rdi, %rax
	jmp	.L1774
.L2009:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L1773
.L1774:
	cmpb	$48, 1(%rax)
	je	.L2009
.L1772:
	addq	$1, %rcx
	movl	%r14d, %r8d
	cmpq	$9, %rcx
	jbe	.L2010
.L1851:
	movq	%rcx, %rdx
	movl	$1, %r10d
	.p2align 5
	.p2align 4
	.p2align 3
.L1775:
	movabsq	$-3689348814741910323, %rax
	movq	%rdx, %r9
	addl	$1, %r10d
	mulq	%rdx
	shrq	$3, %rdx
	cmpq	$99, %r9
	ja	.L1775
	cmpl	%r10d, %r13d
	jnb	.L1777
	movabsq	$-3689348814741910323, %rax
	leal	1(%r14), %r8d
	mulq	%rcx
	movq	%rdx, %rcx
	shrq	$3, %rcx
.L1777:
	movl	%ecx, %eax
	shrq	$32, %rcx
	movl	%ecx, %edx
	je	.L1852
	movl	$2, %r10d
	jmp	.L1776
.L1985:
	movl	72(%rsp), %ecx
	jb	.L2011
	cmpl	%ecx, %eax
	je	.L1854
	jnb	.L1788
.L1970:
	movl	52(%rsp), %ebx
	movq	16(%rbp), %r14
	movl	40(%rbp), %r12d
	jmp	.L1801
.L1793:
	testb	$1, 56(%rsp)
	jne	.L1788
	jmp	.L1970
	.p2align 4,,10
	.p2align 3
.L2011:
	movl	$-1, %edx
	cmpl	%ecx, %eax
	je	.L1789
	jmp	.L1788
.L2000:
	jnb	.L1855
	cmpl	$1, %edx
	je	.L1970
	movl	$-1, %eax
	jmp	.L1796
.L1854:
	movl	$1, %edx
	jmp	.L1789
.L1855:
	xorl	%eax, %eax
	jmp	.L1795
.L1699:
	movl	24(%rbp), %r10d
	testl	%r10d, %r10d
	je	.L1694
.L1980:
	movb	$48, (%r14)
	movl	$1, %eax
	jmp	.L1691
.L1709:
	movl	72(%rsp), %eax
	movl	$-340, %edx
	movq	%rbx, %rcx
	subl	%eax, %edx
	call	bn_shr_round
	movl	368(%rsp), %edx
	cmpl	$1, %eax
	jbe	.L1710
	testl	%edx, %edx
	je	.L1845
	movl	%edx, %ecx
	movq	%rbx, %r8
	movl	$1, %eax
	leaq	(%rbx,%rcx,4), %r9
.L1713:
	movl	(%r8), %r10d
	addq	$4, %r8
	addq	%r10, %rax
	movl	%eax, -4(%r8)
	shrq	$32, %rax
	cmpq	%r9, %r8
	jne	.L1713
	testq	%rax, %rax
	je	.L1710
	addl	$1, %edx
.L1712:
	movl	%edx, 368(%rsp)
	movl	$1, 80(%rsp,%rcx,4)
	jmp	.L1710
.L2003:
	leal	(%rcx,%r12), %eax
	leal	1(%rax), %edx
	movl	%edx, %r10d
	testl	%edx, %edx
	jle	.L1814
	cmpl	%edx, %r9d
	jle	.L1857
	movslq	%edx, %r9
	cmpb	$52, 1616(%rsp,%r9)
	jbe	.L1826
	movq	64(%rsp), %rsi
	movl	%eax, %r9d
	addq	%rsi, %r9
.L1825:
	movzbl	(%r9), %r10d
	cmpb	$57, %r10b
	jne	.L2012
	subl	$1, %eax
	movb	$48, (%r9)
	subq	$1, %r9
	cmpl	$-1, %eax
	jne	.L1825
	movb	$49, 1616(%rsp)
	addl	$1, %ecx
	jmp	.L1826
.L1807:
	leal	-1(%r11), %eax
	subl	$340, %ecx
	movl	%r11d, %r9d
	movq	%rax, %r10
	movzbl	992(%rsp,%rax), %eax
	jmp	.L1808
.L1852:
	xorl	%edx, %edx
	movl	$1, %r10d
	jmp	.L1776
.L1750:
	subq	$1, %r15
	xorl	%r11d, %r11d
	movl	$340, %esi
	movq	%r15, 688(%rsp)
	shrq	$32, %r15
	leaq	688(%rsp), %r10
	setne	%r11b
	addl	$1, %r11d
	movl	%r11d, 976(%rsp)
	.p2align 4
	.p2align 3
.L1762:
	testl	%r11d, %r11d
	je	.L1765
	movl	%r11d, %ecx
	movq	%r10, %r8
	xorl	%eax, %eax
	leaq	(%r10,%rcx,4), %r9
	.p2align 5
	.p2align 4
	.p2align 3
.L1763:
	movl	(%r8), %edi
	addq	$4, %r8
	leaq	(%rdi,%rdi,4), %rdi
	addq	%rdi, %rax
	movl	%eax, -4(%r8)
	shrq	$32, %rax
	cmpq	%r9, %r8
	jne	.L1763
	testq	%rax, %rax
	je	.L1765
	movl	%eax, 688(%rsp,%rcx,4)
	addl	$1, %r11d
	movl	$1, %r13d
.L1765:
	subl	$1, %esi
	jne	.L1762
	testb	%r13b, %r13b
	je	.L1981
	movl	%r11d, 976(%rsp)
	jmp	.L1981
.L1814:
	testl	%r10d, %r10d
	jne	.L1817
	cmpb	$52, 1616(%rsp)
	jbe	.L1817
	movl	%r12d, %ecx
	movb	$49, 1616(%rsp)
	movl	$1, %edx
	negl	%ecx
	jmp	.L1818
.L1817:
	movb	$48, 1616(%rsp)
	movl	$1, %edx
	xorl	%ecx, %ecx
.L1819:
	movl	$400, %eax
	cmpl	%eax, 24(%rbp)
	cmovle	24(%rbp), %eax
	testl	%r12d, %r12d
	je	.L2013
	leal	1(%rdx,%r12), %edx
	cmpl	%eax, %edx
	jg	.L1694
	movl	$1, %edx
	jmp	.L1829
.L2006:
	cmpl	%eax, %r9d
	jg	.L1694
	movq	%r14, %r9
	movl	$1, %eax
	jmp	.L1835
.L2007:
	addl	%r12d, %eax
	jmp	.L1691
.L1992:
	testb	%r11b, %r11b
	je	.L1732
	movl	$1, 368(%rsp)
	jmp	.L1732
.L1993:
	movl	$11824, %edx
	movw	%dx, (%r14)
	leaq	2(%r14), %rdx
	leaq	(%rdx,%r12), %rcx
	andl	$1, %r12d
	je	.L1734
	movb	$48, (%rdx)
	leaq	3(%r14), %rdx
	cmpq	%rdx, %rcx
	je	.L1691
.L1734:
	movb	$48, (%rdx)
	addq	$2, %rdx
	movb	$48, -1(%rdx)
	cmpq	%rdx, %rcx
	jne	.L1734
	jmp	.L1691
.L1836:
	movb	$48, (%r9)
	jmp	.L1839
.L1996:
	movl	$-1074, 72(%rsp)
	movl	$-734, %ecx
	movl	$2, %r10d
	jmp	.L1698
.L1990:
	movl	%ecx, 1296(%rsp,%rdi,4)
	addq	$1, %rdi
	movl	%edi, %r10d
	jmp	.L1722
	.p2align 4,,10
	.p2align 3
.L2013:
	cmpl	%eax, %edx
	jg	.L1694
	xorl	%ebx, %ebx
	movl	$1, %edx
	jmp	.L1829
.L2012:
	addl	$1, %r10d
	movb	%r10b, 1616(%rsp,%rax)
	jmp	.L1826
.L1857:
	movl	%r9d, %edx
	jmp	.L1818
.L1845:
	movl	$1, %edx
	xorl	%ecx, %ecx
	jmp	.L1712
.L1830:
	movl	$400, %eax
	cmpl	%eax, 24(%rbp)
	cmovle	24(%rbp), %eax
	leal	2(%r12), %edx
	cmpl	%eax, %edx
	jg	.L1694
	movb	$48, (%r14)
	movl	$1, %edx
	movl	$1, %eax
	jmp	.L1840
	.p2align 4,,10
	.p2align 3
.L2005:
	leal	1(%rcx), %edx
	jmp	.L1819
	.p2align 4
	.def	hrdbf_write_number_double.part.0;	.scl	3;	.type	32;	.endef
hrdbf_write_number_double.part.0:
	movzbl	13(%rdx), %r9d
	movl	$4, %eax
	cmpb	$17, %r9b
	ja	.L2021
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	%rdx, %rbx
	andq	$-16, %rsp
	subq	$448, %rsp
	cmpb	12(%rdx), %r9b
	jnb	.L2014
	leaq	48(%rsp), %rdi
	movl	$400, %edx
	movq	%rcx, %rsi
	movq	%rdi, %rcx
	call	hrdbf_fmt_harbour
	movl	%eax, %edx
	movl	$5, %eax
	testl	%edx, %edx
	je	.L2014
	movzbl	11(%rbx), %eax
	movl	%edx, 40(%rsp)
	movq	%rsi, %rcx
	movq	%rdi, 32(%rsp)
	movzwl	14(%rbx), %r9d
	movzbl	12(%rbx), %r8d
	movl	%eax, %edx
	call	put_number.isra.0
.L2014:
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L2021:
	ret
	.p2align 4
	.globl	hrdbf_write_char
	.def	hrdbf_write_char;	.scl	2;	.type	32;	.endef
hrdbf_write_char:
	cmpb	$67, 11(%rdx)
	movl	$3, %eax
	jne	.L2024
	movzwl	14(%rdx), %eax
	addq	%rax, %rcx
	movzbl	12(%rdx), %eax
	cmpq	%r9, %rax
	cmovbe	%rax, %r9
	testq	%r9, %r9
	je	.L2026
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L2027:
	movzbl	(%r8,%rax), %r10d
	movb	%r10b, (%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %r9
	jne	.L2027
	movzbl	12(%rdx), %eax
.L2026:
	cmpq	%rax, %r9
	jnb	.L2029
	.p2align 5
	.p2align 4
	.p2align 3
.L2028:
	movb	$32, (%rcx,%r9)
	movzbl	12(%rdx), %eax
	addq	$1, %r9
	cmpq	%rax, %r9
	jb	.L2028
.L2029:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2024:
	ret
	.p2align 4
	.globl	hrdbf_write_number_scaled
	.def	hrdbf_write_number_scaled;	.scl	2;	.type	32;	.endef
hrdbf_write_number_scaled:
	cmpb	$78, 11(%rdx)
	jne	.L2038
	jmp	hrdbf_write_number_scaled.part.0
	.p2align 4,,10
	.p2align 3
.L2038:
	movl	$3, %eax
	ret
	.p2align 4
	.globl	hrdbf_write_number_double
	.def	hrdbf_write_number_double;	.scl	2;	.type	32;	.endef
hrdbf_write_number_double:
	cmpb	$78, 11(%rdx)
	jne	.L2040
	jmp	hrdbf_write_number_double.part.0
	.p2align 4,,10
	.p2align 3
.L2040:
	movl	$3, %eax
	ret
	.p2align 4
	.globl	hrdbf_write_date
	.def	hrdbf_write_date;	.scl	2;	.type	32;	.endef
hrdbf_write_date:
	cmpb	$68, 11(%rdx)
	movl	$3, %r9d
	jne	.L2061
	movzwl	14(%rdx), %eax
	addq	%rcx, %rax
	testl	%r8d, %r8d
	je	.L2065
	movl	%r8d, %r11d
	movl	%r8d, %r10d
	imulq	$1374389535, %r11, %rdx
	shrq	$37, %rdx
	movl	%edx, %ecx
	imulq	$1374389535, %rcx, %rcx
	shrq	$37, %rcx
	imull	$100, %ecx, %r9d
	movl	%edx, %ecx
	imull	$100, %edx, %edx
	subl	%r9d, %ecx
	movl	$5, %r9d
	subl	%edx, %r10d
	leal	-1(%rcx), %edx
	cmpl	$11, %edx
	ja	.L2061
	cmpl	$9999, %r8d
	jbe	.L2061
	testl	%r10d, %r10d
	je	.L2061
	movl	$3518437209, %r8d
	pushq	%rbx
	imulq	%r11, %r8
	shrq	$45, %r8
	cmpl	$12, %ecx
	je	.L2050
	movl	$1, %edx
	movl	$30, %ebx
	salq	%cl, %rdx
	testl	$2640, %edx
	jne	.L2046
	movl	$31, %ebx
	cmpl	$2, %ecx
	jne	.L2046
	movl	$28, %ebx
	testb	$3, %r8b
	je	.L2066
	.p2align 4
	.p2align 3
.L2046:
	movl	$5, %r9d
	cmpl	%r10d, %ebx
	jb	.L2041
	imulq	$1801439851, %r11, %rdx
	movl	$3435973837, %r11d
	shrq	$54, %rdx
	movl	%edx, %r9d
	imulq	%r11, %r9
	shrq	$35, %r9
	leal	(%r9,%r9,4), %r9d
	addl	%r9d, %r9d
	subl	%r9d, %edx
	addl	$48, %edx
	movb	%dl, (%rax)
	movl	%r8d, %edx
	imulq	$1374389535, %rdx, %r9
	imulq	%r11, %rdx
	shrq	$37, %r9
	movl	%r9d, %ebx
	shrq	$35, %rdx
	imulq	%r11, %rbx
	shrq	$35, %rbx
	leal	(%rbx,%rbx,4), %ebx
	addl	%ebx, %ebx
	subl	%ebx, %r9d
	addl	$48, %r9d
	movb	%r9b, 1(%rax)
	movl	%edx, %r9d
	imulq	%r11, %r9
	shrq	$35, %r9
	leal	(%r9,%r9,4), %ebx
	movl	%edx, %r9d
	leal	(%rdx,%rdx,4), %edx
	addl	%edx, %edx
	addl	%ebx, %ebx
	subl	%edx, %r8d
	movl	%ecx, %edx
	subl	%ebx, %r9d
	imulq	%r11, %rdx
	addl	$48, %r8d
	addl	$48, %r9d
	movb	%r8b, 3(%rax)
	movb	%r9b, 2(%rax)
	shrq	$35, %rdx
	leal	48(%rdx), %r8d
	leal	(%rdx,%rdx,4), %edx
	addl	%edx, %edx
	movb	%r8b, 4(%rax)
	subl	%edx, %ecx
	movl	%r10d, %edx
	imulq	%r11, %rdx
	addl	$48, %ecx
	movb	%cl, 5(%rax)
	shrq	$35, %rdx
	leal	48(%rdx), %ecx
	leal	(%rdx,%rdx,4), %edx
	addl	%edx, %edx
	movb	%cl, 6(%rax)
	subl	%edx, %r10d
	xorl	%r9d, %r9d
	addl	$48, %r10d
	movb	%r10b, 7(%rax)
.L2041:
	movl	%r9d, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L2065:
	leaq	8(%rax), %rdx
.L2044:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rdx, %rax
	jne	.L2044
	xorl	%r9d, %r9d
.L2061:
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2066:
	imull	$-1030792151, %r8d, %edx
	movl	$29, %ebx
	rorl	$2, %edx
	cmpl	$42949672, %edx
	ja	.L2046
	imull	$-1030792151, %r8d, %edx
	xorl	%ebx, %ebx
	rorl	$4, %edx
	cmpl	$10737419, %edx
	setb	%bl
	addl	$28, %ebx
	jmp	.L2046
	.p2align 4,,10
	.p2align 3
.L2050:
	movl	$31, %ebx
	jmp	.L2046
	.p2align 4
	.globl	hrdbf_write_logical
	.def	hrdbf_write_logical;	.scl	2;	.type	32;	.endef
hrdbf_write_logical:
	cmpb	$76, 11(%rdx)
	movl	$3, %eax
	jne	.L2067
	cmpb	$1, %r8b
	movzwl	14(%rdx), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rcx,%rdx)
	xorl	%eax, %eax
.L2067:
	ret
	.p2align 4
	.globl	hrdbf_write_blank
	.def	hrdbf_write_blank;	.scl	2;	.type	32;	.endef
hrdbf_write_blank:
	movzbl	11(%rdx), %eax
	movzwl	14(%rdx), %r8d
	leal	-67(%rax), %r9d
	cmpb	$1, %r9b
	jbe	.L2079
	andl	$-3, %eax
	cmpb	$76, %al
	jne	.L2078
.L2079:
	movzbl	12(%rdx), %r9d
	testl	%r9d, %r9d
	je	.L2077
	leaq	(%rcx,%r8), %rax
	leaq	1(%rcx,%r8), %rdx
	leal	-1(%r9), %ecx
	addq	%rcx, %rdx
	movq	%rdx, %rcx
	subq	%rax, %rcx
	andl	$1, %ecx
	je	.L2076
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	je	.L2077
	.p2align 4
	.p2align 4
	.p2align 3
.L2076:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rdx, %rax
	jne	.L2076
.L2077:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2078:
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
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$40, %rsp
	movq	$0, (%rcx)
	movq	$0, 8(%rcx)
	movl	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	movq	$0, 48(%rcx)
	movq	$0, 56(%rcx)
	movl	$16842752, 36(%rcx)
	movb	$0, 40(%rcx)
	movl	$0, 32992(%rcx)
	movq	33000(%rcx), %rcx
	testq	%rcx, %rcx
	je	.L2095
	movq	$0, 33000(%rbx)
	call	*__imp_CloseHandle(%rip)
	testl	%eax, %eax
	je	.L2101
.L2095:
	xorl	%esi, %esi
.L2094:
	movq	32960(%rbx), %rcx
	testq	%rcx, %rcx
	je	.L2092
	xorl	%edx, %edx
	movl	$32768, %r8d
	call	*__imp_VirtualFree(%rip)
	testl	%eax, %eax
	je	.L2099
	movq	$0, 32960(%rbx)
	movq	$0, 32968(%rbx)
.L2092:
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
	.p2align 3
.L2101:
	movl	$7, %esi
	jmp	.L2094
	.p2align 4,,10
	.p2align 3
.L2099:
	movl	$7, %esi
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.section .rdata,"dr"
.LC80:
	.ascii "\12\0"
	.text
	.p2align 4
	.def	hrdbfw_app_field_missing;	.scl	3;	.type	32;	.endef
hrdbfw_app_field_missing:
	pushq	%r12
	movq	%rdx, %r12
	pushq	%rbp
	movq	%rcx, %rbp
	movl	$-12, %ecx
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
	movl	%r12d, %r8d
	movq	%rbp, %rdx
	movq	$0, 32(%rsp)
	movq	%rax, %rcx
	call	*%rbx
	movl	$-12, %ecx
	call	*%rdi
	movq	%rsi, %r9
	movl	$1, %r8d
	leaq	.LC80(%rip), %rdx
	movq	$0, 32(%rsp)
	movq	%rax, %rcx
	call	*%rbx
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rbx
	imulq	$33880, %rax, %rax
	leaq	33168(%rbx,%rax), %rcx
	call	hrntx_file_close
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$33880, %rcx, %rcx
	addq	%rbx, %rcx
	call	hrdbf_file_close
	movl	$1, %ecx
	call	*__imp_ExitProcess(%rip)
	.p2align 4
	.globl	hrdbf_file_open
	.def	hrdbf_file_open;	.scl	2;	.type	32;	.endef
hrdbf_file_open:
	pushq	%rdi
	movq	%rdx, %rdi
	pushq	%rsi
	movl	%r8d, %esi
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$64, %rsp
	movb	$0, 33008(%rcx)
	movb	$0, fsink(%rip)
	call	hrdbf_file_close
	testl	%eax, %eax
	jne	.L2112
	xorl	%eax, %eax
	cmpl	$1, %esi
	movb	$0, 33008(%rbx)
	leaq	32960(%rbx), %rdx
	sete	%al
	leaq	33000(%rbx), %r9
	movq	%rdi, %rcx
	movb	$0, fsink(%rip)
	movl	%eax, 32992(%rbx)
	leaq	32968(%rbx), %r8
	movl	%esi, 48(%rsp)
	movl	$0, 40(%rsp)
	movq	$33, 32(%rsp)
	movl	$0, fsink_len(%rip)
	call	hrdbfw_snapshot
	movl	%eax, %esi
	testl	%eax, %eax
	je	.L2116
	leaq	33008(%rbx), %rcx
	leaq	33167(%rbx), %rax
	cmpq	%rax, %rcx
	jnb	.L2110
	leaq	fsink(%rip), %rdx
	leaq	159(%rdx), %r9
	jmp	.L2109
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2111:
	addq	$1, %rdx
	movb	%r8b, (%rcx)
	addq	$1, %rcx
	cmpq	%r9, %rdx
	je	.L2110
.L2109:
	movzbl	(%rdx), %r8d
	testb	%r8b, %r8b
	jne	.L2111
.L2110:
	movb	$0, (%rcx)
	movq	%rbx, %rcx
	call	hrdbf_file_close
	testl	%eax, %eax
	jne	.L2112
.L2104:
	addq	$64, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
	.p2align 3
.L2116:
	movq	32960(%rbx), %rdx
	movq	32968(%rbx), %r8
	movq	%rbx, %rcx
	call	hrdbf_open
	movl	%eax, %esi
	testl	%eax, %eax
	je	.L2104
	movq	%rbx, %rcx
	call	hrdbf_file_close
	testl	%eax, %eax
	je	.L2104
.L2112:
	addq	$64, %rsp
	movl	$7, %esi
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.section .rdata,"dr"
.LC81:
	.ascii "I/O error\0"
.LC82:
	.ascii "out of memory\0"
	.align 8
.LC83:
	.ascii "size or field-count limit exceeded\0"
	.align 8
.LC84:
	.ascii "unsupported table version or header flags\0"
.LC85:
	.ascii "unsupported field type\0"
.LC86:
	.ascii "table format not supported\0"
.LC87:
	.ascii "record content invalid\0"
	.align 8
.LC88:
	.ascii "hbc: DBF filename length outside supported range\12\0"
	.align 8
.LC89:
	.ascii "hbc: DBF filename contains NUL\12\0"
.LC90:
	.ascii "hbc: DBF index close failed\12\0"
	.align 8
.LC91:
	.ascii "hbc: DBF open mode outside supported range\12\0"
	.align 8
.LC92:
	.ascii "hbc: DBF alias longer than 63 characters\12\0"
	.align 8
.LC93:
	.ascii "hbc: DBF alias already in use by another open workarea\12\0"
.LC94:
	.ascii "hbc: DBF open rejected: \0"
	.align 8
.LC95:
	.ascii "hbc: DBF only 8 workareas are supported (USE NEW with all of them open)\12\0"
	.text
	.p2align 4
	.def	hrdbf_app_open_impl;	.scl	3;	.type	32;	.endef
hrdbf_app_open_impl:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%rcx, %r12
	pushq	%rdi
	movq	%r9, %rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$864, %rsp
	movq	56(%rbp), %r10
	movq	64(%rbp), %r15
	testq	%r8, %r8
	je	.L2118
	leaq	40+hrdbf_wa_tab(%rip), %rcx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L2120:
	cmpb	$0, (%rcx)
	je	.L2119
	addl	$1, %eax
	addq	$33880, %rcx
	cmpl	$8, %eax
	jne	.L2120
	leaq	.LC95(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2119:
	movl	%eax, hrdbf_wa_cur(%rip)
.L2118:
	leaq	-1(%rdx), %rax
	cmpq	$258, %rax
	ja	.L2212
	xorl	%ebx, %ebx
	jmp	.L2122
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2170:
	movq	%rsi, %rbx
.L2122:
	movzbl	(%r12,%rbx), %eax
	testb	%al, %al
	je	.L2213
	leaq	1(%rbx), %rsi
	movb	%al, 64(%rsp,%rbx)
	leaq	64(%rsp), %r13
	cmpq	%rsi, %rdx
	jne	.L2170
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %r14
	movq	%r10, 56(%rbp)
	movb	$0, 64(%rsp,%rdx)
	imulq	$33880, %rax, %rax
	leaq	33168(%r14,%rax), %rcx
	call	hrntx_file_close
	movq	56(%rbp), %r10
	testl	%eax, %eax
	jne	.L2214
	movl	hrdbf_wa_cur(%rip), %ecx
	xorl	%edx, %edx
	imulq	$33880, %rcx, %rax
	addq	%r14, %rax
	testq	%rdi, %rdi
	setne	%dl
	cmpq	$2, 48(%rbp)
	movq	$0, 33248(%rax)
	movq	$0, 33256(%rax)
	movl	$0, 33796(%rax)
	movb	$0, 33536(%rax)
	movl	%edx, 33264(%rax)
	ja	.L2215
	sete	%dl
	xorl	%r8d, %r8d
	movzbl	%dl, %edx
	movl	%edx, 33800(%rax)
	xorl	%eax, %eax
	jmp	.L2127
	.p2align 4,,10
	.p2align 3
.L2126:
	cmpq	%r9, %rbx
	je	.L2216
.L2127:
	movzbl	(%r12,%rax), %edx
	movq	%rax, %r9
	addq	$1, %rax
	cmpb	$47, %dl
	je	.L2171
	cmpb	$92, %dl
	jne	.L2126
.L2171:
	movq	%rax, %r8
	cmpq	%r9, %rbx
	jne	.L2127
.L2216:
	cmpq	%rsi, %r8
	jnb	.L2128
	movq	%r8, %rax
	jmp	.L2130
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2173:
	movq	%rdx, %rax
.L2130:
	cmpb	$46, (%r12,%rax)
	leaq	1(%rax), %rdx
	cmove	%rax, %rsi
	cmpq	%rax, %rbx
	jne	.L2173
	imulq	$33880, %rcx, %rax
	movq	%rsi, 33528(%r14,%rax)
	testq	%rsi, %rsi
	je	.L2131
.L2168:
	imulq	$33880, %rcx, %rbx
	xorl	%edx, %edx
	addq	%r14, %rbx
	jmp	.L2133
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L2218:
	leal	-97(%rax), %r11d
	leal	-32(%rax), %r9d
	cmpb	$26, %r11b
	cmovb	%r9d, %eax
	movb	%al, 33268(%rbx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	je	.L2217
.L2133:
	movzbl	(%r12,%rdx), %eax
	cmpb	$92, %al
	jne	.L2218
	movl	$47, %eax
	movb	%al, 33268(%rbx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	jne	.L2133
.L2217:
	testq	%r10, %r10
	je	.L2219
.L2135:
	xorl	%eax, %eax
	leaq	335(%rsp), %r9
	testq	%r15, %r15
	jne	.L2139
	jmp	.L2137
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L2141:
	cmpq	$63, %rax
	je	.L2142
.L2139:
	movzbl	(%r10,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r11d
	leal	-32(%rdx), %r8d
	cmpb	$26, %r11b
	cmovb	%r8d, %edx
	movb	%dl, (%r9,%rax)
	cmpq	%rax, %r15
	jne	.L2141
.L2136:
	leaq	hrdbf_wa_tab(%rip), %rdx
	xorl	%r8d, %r8d
	jmp	.L2149
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2145:
	addq	$1, %r8
	addq	$33880, %rdx
	cmpq	$8, %r8
	je	.L2220
.L2149:
	cmpq	%r8, %rcx
	je	.L2145
	cmpb	$0, 40(%rdx)
	je	.L2145
	cmpq	%r15, 33872(%rdx)
	jne	.L2145
	testq	%r15, %r15
	je	.L2146
	xorl	%eax, %eax
	leaq	336(%rsp), %r9
	jmp	.L2148
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2221:
	addq	$1, %rax
	cmpq	%rax, %r15
	je	.L2146
.L2148:
	movzbl	(%r9,%rax), %edi
	cmpb	%dil, 33804(%rdx,%rax)
	je	.L2221
	cmpq	%rax, %r15
	jne	.L2145
.L2146:
	leaq	.LC93(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2220:
	testq	%r15, %r15
	je	.L2154
	imulq	$33880, %rcx, %r8
	xorl	%eax, %eax
	leaq	336(%rsp), %r9
	addq	%r14, %r8
	.p2align 5
	.p2align 4
	.p2align 3
.L2153:
	movzbl	(%r9,%rax), %edx
	movb	%dl, 33804(%r8,%rax)
	addq	$1, %rax
	cmpq	%rax, %r15
	jne	.L2153
.L2154:
	imulq	$33880, %rcx, %rcx
	movl	48(%rbp), %r8d
	movq	%r13, %rdx
	addq	%r14, %rcx
	movq	%r15, 33872(%rcx)
	call	hrdbf_file_open
	movl	hrdbf_wa_cur(%rip), %ebx
	testl	%eax, %eax
	jne	.L2222
	imulq	$33880, %rbx, %rax
	movl	33264(%r14,%rax), %edx
	testl	%edx, %edx
	je	.L2117
	leaq	4(%rsi), %rax
	cmpq	$259, %rax
	jbe	.L2223
.L2117:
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
.L2219:
	cmpq	%rsi, %r8
	jnb	.L2137
	movq	%rsi, %r15
	xorl	%eax, %eax
	leaq	335(%rsp), %r9
	subq	%r8, %r15
	leaq	(%r12,%r8), %r11
	jmp	.L2138
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L2144:
	cmpq	$63, %rax
	je	.L2142
.L2138:
	movzbl	(%r11,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r8d
	cmpb	$26, %r10b
	cmovb	%r8d, %edx
	movb	%dl, (%r9,%rax)
	cmpq	%r15, %rax
	jne	.L2144
	jmp	.L2136
	.p2align 4,,10
	.p2align 3
.L2142:
	leaq	.LC92(%rip), %rcx
	call	hrdbf_app_fail
.L2223:
	leaq	336(%rsp), %rdi
	movq	%r13, %rcx
	movb	$46, 64(%rsp,%rsi)
	movq	%rdi, %rdx
	movb	$99, 65(%rsp,%rsi)
	movb	$100, 66(%rsp,%rsi)
	movb	$120, 67(%rsp,%rsi)
	movb	$0, 68(%rsp,%rsi)
	call	hrdbfw_path
	testl	%eax, %eax
	je	.L2164
	movq	%rdi, %rcx
	xorl	%r9d, %r9d
	movq	$0, 48(%rsp)
	movl	$1, %r8d
	movl	$128, 40(%rsp)
	movl	$-2147483648, %edx
	movl	$3, 32(%rsp)
	call	*__imp_CreateFileW(%rip)
	movq	%rax, %rcx
	cmpq	$-1, %rax
	je	.L2224
	call	*__imp_CloseHandle(%rip)
.L2211:
	movl	hrdbf_wa_cur(%rip), %ebx
.L2164:
	imulq	$33880, %rbx, %rbx
	leaq	(%r14,%rbx), %r8
	movl	33800(%r8), %eax
	testl	%eax, %eax
	je	.L2165
	movl	$4, 33796(%r8)
	jmp	.L2117
.L2128:
	imulq	$33880, %rcx, %rax
	movq	%rsi, 33528(%r14,%rax)
	jmp	.L2168
.L2131:
	testq	%r10, %r10
	jne	.L2135
.L2137:
	xorl	%r15d, %r15d
	jmp	.L2136
.L2165:
	movq	%r13, %rdx
	leaq	33168(%r14,%rbx), %rcx
	movl	$1, %r9d
	call	hrntx_file_open
	movl	%eax, %edx
	movl	hrdbf_wa_cur(%rip), %eax
	testl	%edx, %edx
	jne	.L2166
	movl	%eax, %edx
	addq	$5, %rsi
	xorl	%eax, %eax
	imulq	$33880, %rdx, %rdx
	addq	%r14, %rdx
	movl	$1, 33796(%rdx)
.L2167:
	movzbl	0(%r13,%rax), %ecx
	movb	%cl, 33536(%rdx,%rax)
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.L2167
	jmp	.L2117
.L2224:
	call	*__imp_GetLastError(%rip)
	subl	$2, %eax
	cmpl	$1, %eax
	jbe	.L2117
	jmp	.L2211
	.p2align 4,,10
	.p2align 3
.L2166:
	imulq	$33880, %rax, %rax
	movl	$3, 33796(%r14,%rax)
	jmp	.L2117
.L2213:
	leaq	.LC89(%rip), %rcx
	call	hrdbf_app_fail
.L2212:
	leaq	.LC88(%rip), %rcx
	call	hrdbf_app_fail
.L2215:
	leaq	.LC91(%rip), %rcx
	call	hrdbf_app_fail
.L2214:
	leaq	.LC90(%rip), %rcx
	call	hrdbf_app_fail
.L2222:
	imulq	$33880, %rbx, %rdx
	cmpb	$0, 33008(%r14,%rdx)
	je	.L2155
	leaq	33008(%r14,%rdx), %rbx
.L2156:
	cmpb	$0, (%rbx)
	jne	.L2157
	leaq	.LC87(%rip), %rbx
	cmpl	$5, %eax
	je	.L2157
	ja	.L2158
	leaq	.LC85(%rip), %rbx
	cmpl	$3, %eax
	je	.L2157
	leaq	.LC83(%rip), %rbx
	cmpl	$4, %eax
	je	.L2157
	leaq	.LC86(%rip), %rbx
	cmpl	$2, %eax
	jne	.L2157
	leaq	.LC84(%rip), %rbx
.L2157:
	leaq	.LC94(%rip), %rcx
	call	hrdbf_app_write
	movq	%rbx, %rcx
	call	hrdbf_app_write
	leaq	.LC80(%rip), %rcx
	call	hrdbf_app_write
	call	hrdbf_app_exit
.L2155:
	leaq	32800(%r14,%rdx), %rbx
	jmp	.L2156
.L2158:
	leaq	.LC81(%rip), %rbx
	cmpl	$7, %eax
	je	.L2157
	leaq	.LC86(%rip), %rbx
	cmpl	$8, %eax
	jne	.L2157
	leaq	.LC82(%rip), %rbx
	jmp	.L2157
	.p2align 4
	.globl	hrdbf_file_write_record
	.def	hrdbf_file_write_record;	.scl	2;	.type	32;	.endef
hrdbf_file_write_record:
	movl	32992(%rcx), %eax
	testl	%eax, %eax
	je	.L2229
	cmpq	$0, 33000(%rcx)
	je	.L2229
	cmpb	$0, 40(%rcx)
	je	.L2229
	testq	%rdx, %rdx
	je	.L2230
	movl	16(%rcx), %r8d
	movl	$1, %eax
	cmpq	%rdx, %r8
	jnb	.L2232
	ret
	.p2align 4,,10
	.p2align 3
.L2229:
	movl	$6, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2230:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2232:
	movzwl	34(%rcx), %r9d
	subq	$1, %rdx
	movzwl	32(%rcx), %eax
	movq	32960(%rcx), %r8
	imulq	%r9, %rdx
	addq	%rax, %rdx
	addq	%rdx, %r8
	jmp	write_at
	.p2align 4
	.globl	hrdbf_file_append
	.def	hrdbf_file_append;	.scl	2;	.type	32;	.endef
hrdbf_file_append:
	movl	32992(%rcx), %eax
	testl	%eax, %eax
	je	.L2233
	cmpq	$0, 33000(%rcx)
	je	.L2233
	cmpb	$0, 40(%rcx)
	je	.L2233
	jmp	hrdbf_file_append.part.0
	.p2align 4,,10
	.p2align 3
.L2233:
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
	je	.L2240
	movq	(%rsi), %rdi
	movq	16(%rsi), %rbx
	xorl	%r11d, %r11d
	.p2align 4
	.p2align 3
.L2245:
	movl	%r9d, %r10d
	subl	%r11d, %r10d
	shrl	%r10d
	leal	(%r10,%r11), %eax
	movl	4(%rbx,%rax,8), %r8d
	movq	%rax, %r10
	testq	%rdx, %rdx
	je	.L2258
	xorl	%eax, %eax
	addq	%rdi, %r8
	jmp	.L2244
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2242:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2258
.L2244:
	movzbl	(%rcx,%rax), %r14d
	cmpb	%r14b, (%r8,%rax)
	je	.L2242
	jnb	.L2258
	leal	1(%r10), %r11d
.L2241:
	cmpl	%r9d, %r11d
	jb	.L2245
	movl	24(%rsi), %r9d
	cmpl	%r9d, %r11d
	jnb	.L2249
	movl	%r11d, %eax
	leaq	(%rbx,%rax,8), %rax
.L2248:
	movl	4(%rax), %r8d
	testq	%rdx, %rdx
	je	.L2250
	xorl	%eax, %eax
	addq	%rdi, %r8
	jmp	.L2251
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2284:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2250
.L2251:
	movzbl	(%rcx,%rax), %r10d
	cmpb	%r10b, (%r8,%rax)
	je	.L2284
.L2249:
	testl	%ebp, %ebp
	je	.L2259
	movl	88(%rsp), %eax
	testl	%eax, %eax
	je	.L2239
	subl	$1, %r11d
	popq	%rbx
	popq	%rsi
	cmovc	%r9d, %r11d
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r14
	movl	%r11d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L2258:
	movl	%r10d, %r9d
	jmp	.L2241
.L2259:
	movl	%r9d, %r11d
.L2239:
	popq	%rbx
	movl	%r11d, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r14
	ret
.L2250:
	movl	88(%rsp), %r8d
	movl	$1, (%r12)
	testl	%r8d, %r8d
	je	.L2239
	movl	24(%rsi), %r10d
	.p2align 4
	.p2align 3
.L2283:
	cmpl	%r10d, %r11d
	jnb	.L2252
.L2285:
	movl	%r10d, %r9d
	subl	%r11d, %r9d
	shrl	%r9d
	leal	(%r9,%r11), %eax
	movl	4(%rbx,%rax,8), %r8d
	movq	%rax, %r9
	testq	%rdx, %rdx
	je	.L2253
	xorl	%eax, %eax
	addq	%rdi, %r8
	jmp	.L2256
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2254:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.L2253
.L2256:
	movzbl	(%rcx,%rax), %esi
	cmpb	%sil, (%r8,%rax)
	je	.L2254
	jb	.L2253
	movl	%r9d, %r10d
	cmpl	%r10d, %r11d
	jb	.L2285
.L2252:
	subl	$1, %r11d
	popq	%rbx
	popq	%rsi
	movl	%r11d, %eax
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.L2253:
	leal	1(%r9), %r11d
	jmp	.L2283
.L2240:
	movl	24(%rsi), %r11d
	testl	%r11d, %r11d
	je	.L2239
	movq	16(%rsi), %rbx
	movl	%r11d, %r9d
	movq	(%rsi), %rdi
	xorl	%r11d, %r11d
	movq	%rbx, %rax
	jmp	.L2248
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
	addq	$-128, %rsp
	movq	48(%rbp), %r11
	testq	%rcx, %rcx
	je	.L2290
	movq	%rdx, %r12
	testq	%rdx, %rdx
	je	.L2290
	cmpb	$0, 40(%r9)
	movq	%r9, %rax
	je	.L2290
	movzwl	28(%r8), %r9d
	testw	%r9w, %r9w
	je	.L2290
	testq	%r11, %r11
	je	.L2290
	movl	16(%rax), %r15d
	movq	%r15, %rdx
	salq	$4, %rdx
	cmpq	%rdx, 56(%rbp)
	jb	.L2290
	movzwl	18(%r12), %ebx
	movw	%bx, 102(%rsp)
	testw	%bx, %bx
	je	.L2290
	movq	%rcx, %rdi
	movzwl	%r9w, %r10d
	movzwl	%bx, %ecx
	leaq	8(%r10), %rsi
	movq	%rcx, %rdx
	leaq	4(%rcx,%rcx), %rbx
	movq	%rcx, 104(%rsp)
	imulq	%rsi, %rdx
	addq	%rbx, %rdx
	cmpq	$1024, %rdx
	ja	.L2290
	cmpq	%r15, %rcx
	jb	.L2291
	testq	%r15, %r15
	je	.L2335
.L2292:
	movzwl	30(%r8), %edx
	movzwl	34(%rax), %r14d
	movq	%r11, %rcx
	salq	$4, %rdx
	movzwl	78(%rdx,%rax), %r8d
	movzwl	32(%rax), %edx
	addq	%rdx, %r8
	xorl	%edx, %edx
	.p2align 6
	.p2align 4
	.p2align 3
.L2294:
	leal	1(%rdx), %r13d
	addq	$1, %rdx
	addq	$16, %rcx
	movl	%r13d, -16(%rcx)
	movq	(%rax), %r13
	addq	%r8, %r13
	addq	%r14, %r8
	movq	%r13, -8(%rcx)
	cmpq	%r15, %rdx
	jb	.L2294
	movl	$16, %edx
	movl	$1, %r14d
	movl	%r9d, %ecx
	cmpq	$1, %r15
	je	.L2301
	.p2align 4
	.p2align 3
.L2295:
	movq	%rdx, 112(%rsp)
	movl	(%r11,%rdx), %r13d
	movq	%rdx, %r9
	movq	8(%r11,%rdx), %r8
	.p2align 4
	.p2align 3
.L2296:
	movw	%cx, 120(%rsp)
	movq	-8(%r11,%r9), %rdx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L2300:
	movzbl	(%rdx,%rax), %ecx
	cmpb	%cl, (%r8,%rax)
	jne	.L2336
	addq	$1, %rax
	cmpq	%r10, %rax
	jb	.L2300
	movzwl	120(%rsp), %ecx
	cmpl	-16(%r11,%r9), %r13d
	jnb	.L2334
.L2299:
	movdqu	-16(%r11,%r9), %xmm0
	movups	%xmm0, (%r11,%r9)
	subq	$16, %r9
	jne	.L2296
	movq	112(%rsp), %rdx
	movq	%r11, %r9
	.p2align 4
	.p2align 3
.L2297:
	addq	$1, %r14
	movl	%r13d, (%r9)
	addq	$16, %rdx
	movq	%r8, 8(%r9)
	cmpq	%r14, %r15
	jne	.L2295
	movl	%ecx, %r9d
.L2301:
	movzwl	102(%rsp), %edx
	movq	104(%rsp), %r14
	leaq	1(%rdx), %rcx
	leaq	1(%r15,%r14), %rax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, %r10
	cmpq	%rax, %r14
	jnb	.L2293
	.p2align 4
	.p2align 3
.L2290:
	xorl	%eax, %eax
.L2286:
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
.L2291:
	movq	104(%rsp), %rcx
	movq	%rcx, %rdx
	imulq	%rcx, %rdx
	cmpq	%r15, %rdx
	jnb	.L2292
	jmp	.L2290
.L2335:
	movl	$1, %r10d
.L2293:
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L2302:
	movzbl	(%r12,%rax), %edx
	movb	%dl, (%rdi,%rax)
	addq	$1, %rax
	cmpq	$1024, %rax
	jne	.L2302
	testq	%r10, %r10
	je	.L2311
	movzwl	102(%rsp), %eax
	movq	%r15, 112(%rsp)
	leaq	1024(%rdi), %r13
	movzwl	%r9w, %r14d
	movq	$0, 120(%rsp)
	movq	%rax, %rdx
	addq	$1, %rax
	movq	%r15, 64(%rsp)
	shrw	$8, %dx
	movq	%rax, 88(%rsp)
	leaq	-1(%r10), %rax
	movw	%dx, 100(%rsp)
	movq	%r10, 80(%rsp)
	movq	%rdi, 16(%rbp)
	movq	%rax, 72(%rsp)
	xorl	%eax, %eax
	movq	%r11, 48(%rbp)
	movq	%rax, %r11
.L2307:
	movq	72(%rsp), %rax
	cmpq	%rax, %r11
	je	.L2337
	movzbl	102(%rsp), %eax
	movq	104(%rsp), %r15
	movb	%al, 0(%r13)
	movzbl	100(%rsp), %eax
	movb	%al, 1(%r13)
.L2306:
	movq	120(%rsp), %rax
	xorl	%r12d, %r12d
	salq	$4, %rax
	addq	48(%rbp), %rax
	movq	%rax, %rdi
	.p2align 4
	.p2align 3
.L2309:
	movl	%r14d, 56(%rsp)
	movq	8(%rdi), %rax
	movq	%r12, %rdx
	movq	%rsi, %r9
	movq	%rbx, %r8
	movq	%r13, %rcx
	addq	$1, %r12
	addq	$16, %rdi
	movq	%rax, 48(%rsp)
	movl	-16(%rdi), %eax
	movl	$0, 32(%rsp)
	movl	%eax, 40(%rsp)
	call	nxputslot
	cmpq	%r12, %r15
	jne	.L2309
.L2310:
	movl	%r14d, 56(%rsp)
	movq	%r13, %rcx
	movq	%rsi, %r9
	movq	%rbx, %r8
	movq	$0, 48(%rsp)
	movq	%r15, %rdx
	addq	$1, %r11
	addq	$1024, %r13
	movl	$0, 40(%rsp)
	movl	$0, 32(%rsp)
	call	nxputslot
	movq	80(%rsp), %rax
	movq	88(%rsp), %rdi
	addq	%rdi, 120(%rsp)
	subq	%rdi, 112(%rsp)
	cmpq	%rax, %r11
	jne	.L2307
	movq	80(%rsp), %r10
	movq	64(%rsp), %r15
	movq	16(%rbp), %rdi
	movq	48(%rbp), %r11
	cmpq	$1, %r10
	je	.L2311
	leaq	1(%r10), %r12
	leal	-1(%r10), %eax
	movq	%rsi, 120(%rsp)
	xorl	%edx, %edx
	salq	$10, %r12
	movl	%r14d, %esi
	movq	104(%rsp), %r14
	leaq	(%rdi,%r12), %rcx
	movq	%r12, 112(%rsp)
	movq	%rbx, %rdi
	movq	%r10, %rbx
	movw	%ax, (%rcx)
	movq	%rcx, %r12
	jmp	.L2313
.L2338:
	cmpq	%r15, %r14
	jnb	.L2290
	movq	%r14, %r8
	movl	%esi, 56(%rsp)
	movq	%r12, %rcx
	salq	$4, %r8
	movq	8(%r11,%r8), %r9
	movq	%r9, 48(%rsp)
	movl	(%r11,%r8), %r8d
	movq	120(%rsp), %r9
	movl	%r8d, 40(%rsp)
	movl	%r13d, %r8d
	sall	$10, %r8d
	movl	%r8d, 32(%rsp)
	movq	%rdi, %r8
	call	nxputslot
	movq	88(%rsp), %rax
	movq	%r13, %rdx
	addq	%rax, %r14
.L2313:
	leaq	1(%rdx), %r13
	cmpq	%rbx, %r13
	jne	.L2338
	movq	%rbx, %r10
	movl	%esi, %r14d
	movq	%rdi, %rbx
	movq	120(%rsp), %rsi
	movl	%r10d, %eax
	movq	16(%rbp), %rdi
	movl	%r14d, 56(%rsp)
	movq	%r12, %rcx
	sall	$10, %eax
	movq	112(%rsp), %r12
	movq	%rbx, %r8
	movq	%rsi, %r9
	movl	%eax, 32(%rsp)
	movq	$0, 48(%rsp)
	movl	$0, 40(%rsp)
	movq	%r10, 120(%rsp)
	call	nxputslot
	movq	%r12, %rax
	movl	%r12d, %ecx
	movl	%r12d, %edx
	movq	120(%rsp), %r10
	shrl	$16, %ecx
	movzbl	%ah, %ebx
	shrl	$24, %edx
	movl	$2, %eax
.L2304:
	addq	%r10, %rax
	movb	$0, 4(%rdi)
	movb	%bl, 5(%rdi)
	salq	$10, %rax
	movb	%cl, 6(%rdi)
	movb	%dl, 7(%rdi)
	jmp	.L2286
	.p2align 4,,10
	.p2align 3
.L2336:
	movzwl	120(%rsp), %ecx
	jb	.L2299
.L2334:
	movq	112(%rsp), %rdx
	addq	%r11, %r9
	jmp	.L2297
.L2337:
	movq	112(%rsp), %rax
	cmpq	%rax, 104(%rsp)
	jb	.L2290
	movq	%r13, %rcx
	movb	%al, 0(%r13)
	movb	%ah, 1(%rcx)
	testq	%rax, %rax
	jne	.L2316
	xorl	%r15d, %r15d
	jmp	.L2310
.L2316:
	movq	112(%rsp), %r15
	jmp	.L2306
.L2311:
	movl	$4, %ebx
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.L2304
	.p2align 4
	.globl	hrcdx_build
	.def	hrcdx_build;	.scl	2;	.type	32;	.endef
hrcdx_build:
	testq	%rcx, %rcx
	je	.L2425
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%rdx, %r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$496, %rsp
	testq	%rdx, %rdx
	je	.L2346
	cmpb	$0, 40(%r9)
	movq	%r9, %r13
	je	.L2346
	movzwl	28(%r8), %esi
	testw	%si, %si
	je	.L2346
	cmpq	$0, 48(%rbp)
	je	.L2346
	movl	16(%r9), %edi
	movq	%rdi, %rax
	movq	%rdi, %r14
	salq	$4, %rax
	cmpq	%rax, 56(%rbp)
	jb	.L2346
	movl	(%rdx), %eax
	cmpl	$1023, %eax
	ja	.L2428
	.p2align 4
	.p2align 3
.L2346:
	xorl	%eax, %eax
.L2339:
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
.L2428:
	testl	$511, %eax
	jne	.L2346
	movq	8(%r9), %rdx
	leaq	-512(%rdx), %r15
	cmpq	%rax, %r15
	jb	.L2346
	movq	%rcx, %rbx
	leaq	(%r12,%rax), %rcx
	cmpw	$3, (%rcx)
	jne	.L2346
	cmpw	$1, 2(%r12,%rax)
	jne	.L2346
	movzwl	30(%r8), %eax
	leaq	208(%rsp), %r10
	movl	$10, %edx
	movq	$512, 200(%rsp)
	movq	%r10, %r8
	movq	%rcx, 160(%rsp)
	movw	%ax, 184(%rsp)
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L2346
	leaq	196(%rsp), %rax
	xorl	%r8d, %r8d
	movl	$10, %r9d
	movq	%r10, %rdx
	movq	%rax, 48(%rsp)
	leaq	200(%rsp), %rax
	movq	160(%rsp), %rcx
	movq	%rax, 40(%rsp)
	leaq	240(%rsp), %rax
	movq	%rax, 32(%rsp)
	call	cxkey
	testl	%eax, %eax
	jne	.L2346
	movl	196(%rsp), %r11d
	cmpl	$1023, %r11d
	jbe	.L2346
	movl	%r11d, %eax
	movq	%rax, 144(%rsp)
	testl	$511, %r11d
	jne	.L2346
	cmpq	%rax, %r15
	jb	.L2346
	testl	%edi, %edi
	movl	$1, %edx
	movl	$1, %eax
	movl	$1, %r8d
	cmovne	%edi, %edx
	jmp	.L2345
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2348:
	addl	$1, %eax
	cmpl	$32, %eax
	je	.L2347
.L2345:
	movl	%eax, %ecx
	movl	%r8d, %r10d
	sall	%cl, %r10d
	movl	%r10d, %ecx
	subl	$1, %ecx
	cmpl	%edx, %ecx
	jb	.L2348
.L2347:
	movzwl	%si, %r8d
	movl	$16, %edx
	movl	$3, %r9d
	movl	%r8d, 120(%rsp)
	cmpl	%edx, %eax
	cmovb	%edx, %eax
	movl	$1, %edx
.L2353:
	movl	$1, %ecx
	jmp	.L2349
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2351:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.L2350
.L2349:
	movl	%edx, %r10d
	sall	%cl, %r10d
	subl	$1, %r10d
	cmpl	%r8d, %r10d
	jb	.L2351
	movl	%ecx, %r10d
	leal	0(,%r9,4), %ecx
	subl	%r10d, %ecx
	addl	%ecx, %ecx
	cmpl	$32, %ecx
	ja	.L2350
	cmpl	%eax, %ecx
	jb	.L2350
	movl	%edx, %r15d
	sall	%cl, %r15d
	subl	$1, %r15d
	cmpl	%r14d, %r15d
	jnb	.L2352
.L2350:
	cmpl	$6, %r9d
	je	.L2346
	addl	$1, %r9d
	jmp	.L2353
.L2425:
	xorl	%eax, %eax
	ret
.L2352:
	movzwl	%si, %r8d
	movl	%r9d, %r15d
	movl	%ecx, 140(%rsp)
	movl	%r9d, 136(%rsp)
	leaq	(%r8,%r15), %rcx
	leaq	8(%r8), %r9
	movq	%r9, 128(%rsp)
	cmpq	$488, %rcx
	ja	.L2346
	cmpq	$500, %r9
	ja	.L2346
	movl	$488, %eax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, 176(%rsp)
	testq	%rdi, %rdi
	je	.L2381
	movq	%rax, %rdx
	leaq	-1(%rdi,%rax), %rax
	movq	%rdx, %rcx
	xorl	%edx, %edx
	divq	%rcx
	xorl	%edx, %edx
	movq	%rax, %r14
	movl	$500, %eax
	divq	%r9
	cmpq	%r14, %rax
	jb	.L2346
.L2354:
	movzwl	184(%rsp), %eax
	movq	48(%rbp), %r9
	xorl	%ecx, %ecx
	addq	$4, %rax
	salq	$4, %rax
	addq	%r13, %rax
	movq	%rax, 184(%rsp)
	jmp	.L2355
.L2356:
	movq	184(%rsp), %rdx
	leal	1(%rcx), %eax
	addq	$16, %r9
	movl	%eax, -16(%r9)
	movzwl	32(%r13), %eax
	movzwl	14(%rdx), %edx
	addq	%rdx, %rax
	movzwl	34(%r13), %edx
	imulq	%rcx, %rdx
	addq	$1, %rcx
	addq	%rdx, %rax
	addq	0(%r13), %rax
	movq	%rax, -8(%r9)
.L2355:
	cmpq	%rdi, %rcx
	jb	.L2356
	movl	%r11d, 152(%rsp)
	movl	$16, %ecx
	movl	$1, %r13d
	movl	%r10d, %eax
.L2357:
	cmpq	%rdi, %r13
	jnb	.L2429
	movq	48(%rbp), %rdx
	movq	%rcx, 184(%rsp)
	movq	%rcx, %r11
	movl	(%rdx,%rcx), %r10d
	movq	8(%rdx,%rcx), %rdx
.L2358:
	movq	48(%rbp), %rcx
	movl	%eax, 160(%rsp)
	movq	-8(%rcx,%r11), %r9
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L2362:
	movzbl	(%r9,%rcx), %eax
	cmpb	%al, (%rdx,%rcx)
	jne	.L2430
	addq	$1, %rcx
	cmpq	%r8, %rcx
	jb	.L2362
	movq	48(%rbp), %rcx
	movl	160(%rsp), %eax
	cmpl	-16(%rcx,%r11), %r10d
	jnb	.L2423
.L2361:
	movq	48(%rbp), %rcx
	movdqu	-16(%rcx,%r11), %xmm0
	movaps	%xmm0, 160(%rsp)
	movups	%xmm0, (%rcx,%r11)
	subq	$16, %r11
	jne	.L2358
.L2423:
	movq	184(%rsp), %rcx
	addq	48(%rbp), %r11
	addq	$1, %r13
	movl	%r10d, (%r11)
	movq	%rdx, 8(%r11)
	addq	$16, %rcx
	jmp	.L2357
.L2381:
	movl	$1, %r14d
	jmp	.L2354
.L2430:
	movl	160(%rsp), %eax
	jb	.L2361
	jmp	.L2423
.L2429:
	movl	%eax, %r10d
	movq	144(%rsp), %rax
	movl	152(%rsp), %r11d
	leaq	1024(%rax), %rdx
	xorl	%eax, %eax
.L2364:
	movzbl	(%r12,%rax), %ecx
	movb	%cl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.L2364
	cmpq	$1, %r14
	leal	1536(%r11), %eax
	movl	%r11d, 92(%rsp)
	movzbl	140(%rsp), %ecx
	sete	124(%rsp)
	leaq	(%rbx,%rdx), %r9
	xorl	%r13d, %r13d
	movl	%eax, 152(%rsp)
	xorl	%eax, %eax
	movq	%rax, 160(%rsp)
	movl	$1, %eax
	salq	%cl, %rax
	movq	%rdx, 80(%rsp)
	subl	$1, %eax
	movq	%rbx, 16(%rbp)
	movl	%eax, %ecx
	movl	%eax, 116(%rsp)
	shrl	$16, %eax
	shrl	$8, %ecx
	movl	%eax, 108(%rsp)
	movl	$1, %eax
	movl	%ecx, 112(%rsp)
	movl	%r10d, %ecx
	sall	%cl, %eax
	subl	$1, %eax
	movb	%al, 107(%rsp)
	movl	$512, %eax
	subq	%r8, %rax
	movq	%rax, 96(%rsp)
.L2365:
	cmpq	%r13, %r14
	je	.L2431
	leaq	-1(%r14), %r11
	cmpq	%r13, %r11
	je	.L2382
	movq	176(%rsp), %rax
	movq	160(%rsp), %rbx
	leaq	(%rax,%rbx), %r12
	movq	%r12, 184(%rsp)
.L2366:
	movq	160(%rsp), %rbx
	movq	184(%rsp), %rax
	movq	%r9, %rcx
	leaq	512(%r9), %rdx
	subq	%rbx, %rax
	movq	%rax, %rbx
	movq	184(%rsp), %rax
	.p2align 4
	.p2align 4
	.p2align 3
.L2367:
	movb	$0, (%rcx)
	addq	$2, %rcx
	movb	$0, -1(%rcx)
	cmpq	%rcx, %rdx
	jne	.L2367
	xorl	%ecx, %ecx
	movq	%rax, 184(%rsp)
	testq	%r13, %r13
	movl	124(%rsp), %eax
	sete	%cl
	movb	$0, 1(%r9)
	andl	%eax, %ecx
	movb	%bl, 2(%r9)
	addl	$2, %ecx
	movb	%cl, (%r9)
	movq	%r9, %rcx
	movb	%bh, 3(%rcx)
	testq	%r13, %r13
	je	.L2383
	movl	152(%rsp), %eax
	leal	-1024(%rax), %ecx
.L2368:
	movq	%r9, %rax
	movb	%cl, 4(%r9)
	movb	%ch, 5(%rax)
	movl	%ecx, %eax
	shrl	$24, %ecx
	movb	%cl, 7(%r9)
	shrl	$16, %eax
	movl	$-1, %ecx
	cmpq	%r13, %r11
	cmovne	152(%rsp), %ecx
	movb	%al, 6(%r9)
	movq	%r9, %rax
	movb	%cl, 8(%r9)
	movl	%ecx, %r11d
	movb	%ch, 9(%rax)
	movzwl	136(%rsp), %eax
	shrl	$16, %r11d
	shrl	$24, %ecx
	movb	%r11b, 10(%r9)
	leal	(%rsi,%rax), %r11d
	movb	%cl, 11(%r9)
	movl	$488, %ecx
	movq	%r9, %rax
	imull	%ebx, %r11d
	subl	%r11d, %ecx
	movb	%cl, 12(%r9)
	movb	%ch, 13(%rax)
	movl	116(%rsp), %eax
	movzbl	112(%rsp), %ecx
	movb	%r10b, 21(%r9)
	movb	%al, 14(%r9)
	shrl	$24, %eax
	movb	%al, 17(%r9)
	movzbl	107(%rsp), %eax
	movb	%cl, 15(%r9)
	movzbl	108(%rsp), %ecx
	movb	%al, 18(%r9)
	movb	%al, 19(%r9)
	movzbl	140(%rsp), %eax
	movb	%cl, 16(%r9)
	movb	%al, 20(%r9)
	movzbl	136(%rsp), %eax
	movb	%r10b, 22(%r9)
	movb	%al, 23(%r9)
	testq	%rbx, %rbx
	je	.L2374
	movq	96(%rsp), %rax
	movq	48(%rbp), %rcx
	movq	160(%rsp), %r11
	movw	%si, 160(%rsp)
	leaq	(%rax,%r9), %rbx
	movq	184(%rsp), %rax
	salq	$4, %r11
	addq	48(%rbp), %r11
	salq	$4, %rax
	addq	%rax, %rcx
	movq	%rcx, 184(%rsp)
.L2373:
	movq	%rdx, 72(%rsp)
	movl	(%r11), %eax
	xorl	%esi, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.L2371:
	leal	0(,%rsi,8), %ecx
	movq	%rax, %rdx
	shrq	%cl, %rdx
	movb	%dl, 24(%r9,%rsi)
	addq	$1, %rsi
	cmpq	%rsi, %r15
	jne	.L2371
	movq	72(%rsp), %rdx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L2372:
	movq	8(%r11), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rax, %r8
	jne	.L2372
	addq	$16, %r11
	subq	%r8, %rbx
	addq	%rsi, %r9
	cmpq	%r11, 184(%rsp)
	jne	.L2373
	movzwl	160(%rsp), %esi
.L2374:
	movq	%r12, 160(%rsp)
	addq	$1, %r13
	movq	%rdx, %r9
	addl	$512, 152(%rsp)
	jmp	.L2365
.L2383:
	orl	$-1, %ecx
	jmp	.L2368
.L2382:
	movq	176(%rsp), %rax
	movq	160(%rsp), %rbx
	movq	%rdi, 184(%rsp)
	leaq	(%rax,%rbx), %r12
	jmp	.L2366
.L2431:
	movq	80(%rsp), %rdx
	movl	92(%rsp), %r11d
	movq	16(%rbp), %rbx
	movq	%rdx, %rcx
	cmpq	$1, %r14
	jbe	.L2376
	movq	%r14, %rcx
	salq	$9, %rcx
	addq	%rdx, %rcx
	leaq	(%rbx,%rcx), %r9
	leaq	512(%r9), %r10
	movq	%r9, %rax
.L2377:
	movb	$0, (%rax)
	addq	$2, %rax
	movb	$0, -1(%rax)
	cmpq	%rax, %r10
	jne	.L2377
	movw	$1, (%r9)
	addq	%r9, %r8
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	leal	1024(%r11), %eax
	leaq	-1(%r14), %r11
	movb	%r14b, 2(%r9)
	movq	176(%rsp), %rsi
	movq	$-256, 3(%r9)
	movb	$-1, 11(%r9)
	movq	%r11, 152(%rsp)
	movq	%rdx, 184(%rsp)
	movq	%rcx, 160(%rsp)
.L2380:
	cmpq	%r13, 152(%rsp)
	movq	%rsi, %r10
	movq	48(%rbp), %rdx
	movl	%eax, 140(%rsp)
	cmove	%rdi, %r10
	movq	160(%rsp), %rcx
	leaq	(%r9,%r12), %r15
	salq	$4, %r10
	leaq	-16(%rdx,%r10), %r11
	movq	184(%rsp), %rdx
	xorl	%r10d, %r10d
.L2379:
	movq	8(%r11), %rax
	movzbl	(%rax,%r10), %eax
	movb	%al, 12(%r15,%r10)
	movl	120(%rsp), %eax
	addq	$1, %r10
	cmpl	%eax, %r10d
	jb	.L2379
	movl	(%r11), %r10d
	movl	140(%rsp), %eax
	addq	$1, %r13
	movq	%rdx, 184(%rsp)
	movq	%rcx, 160(%rsp)
	movq	%r8, %rcx
	movl	%r10d, %r11d
	movl	%r10d, %edx
	shrl	$24, %r11d
	movb	%r11b, 12(%r8)
	movl	%r10d, %r11d
	shrl	$16, %r11d
	movb	%r11b, 13(%r8)
	movb	%dh, 14(%rcx)
	movq	%r8, %rdx
	movb	%r10b, 15(%r8)
	movl	%eax, %r10d
	shrl	$24, %r10d
	movb	%r10b, 16(%r8)
	movl	%eax, %r10d
	shrl	$16, %r10d
	movb	%r10b, 17(%r8)
	movb	%ah, 18(%rdx)
	movq	128(%rsp), %rdx
	addl	$512, %eax
	movb	$0, 19(%r8)
	addq	%rdx, %r12
	addq	%rdx, %r8
	movq	176(%rsp), %rdx
	addq	%rdx, %rsi
	cmpq	%r13, %r14
	jne	.L2380
	movq	184(%rsp), %rdx
	movq	160(%rsp), %rcx
.L2376:
	movq	144(%rsp), %rax
	addq	%rax, %rbx
	movl	%ecx, %eax
	shrl	$16, %eax
	movb	%ch, 1(%rbx)
	shrl	$24, %ecx
	movb	%al, 2(%rbx)
	xorl	%eax, %eax
	cmpq	$1, %r14
	seta	%al
	movb	$0, (%rbx)
	addq	%r14, %rax
	movb	%cl, 3(%rbx)
	salq	$9, %rax
	addq	%rdx, %rax
	jmp	.L2339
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
	je	.L2456
	movl	16(%r14), %ebx
	movq	%rcx, %r15
	movl	76(%rcx), %ecx
	movq	%rbx, %r13
	leaq	0(,%rbx,8), %rsi
	movq	%rsi, 88(%rsp)
	salq	$4, %r13
	testl	%ecx, %ecx
	je	.L2434
	movq	48(%r15), %rdi
	movq	32(%r15), %rdx
	movq	$512, 104(%rsp)
	cmpq	$2047, %rdi
	jbe	.L2438
	testl	$511, %edi
	jne	.L2438
	movl	(%rdx), %eax
	cmpl	$1023, %eax
	jbe	.L2438
	testl	$511, %eax
	jne	.L2438
	leaq	-512(%rdi), %rcx
	cmpq	%rax, %rcx
	jnb	.L2484
	.p2align 4
	.p2align 3
.L2438:
	movl	$1, %eax
.L2432:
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
.L2434:
	movzwl	18(%rdx), %edx
	testl	%ebx, %ebx
	jne	.L2445
	movl	$4, %eax
	testw	%dx, %dx
	je	.L2432
	movl	$1, %esi
	movl	$2048, %edx
.L2446:
	movq	__imp_VirtualAlloc(%rip), %r12
	addq	$7, %rbx
	movl	$4, %r9d
	xorl	%ecx, %ecx
	movl	$12288, %r8d
	shrq	$3, %rbx
	call	*%r12
	movq	%rax, %rdi
	testq	%rax, %rax
	je	.L2437
	leaq	0(%r13,%rbx), %rax
	movl	$4, %r9d
	movl	$12288, %r8d
	xorl	%ecx, %ecx
	addq	%rsi, %rax
	movq	%rax, 80(%rsp)
	movq	%rax, %rdx
	call	*%r12
	movq	%rax, %r12
	testq	%rax, %rax
	je	.L2485
	movq	(%r15), %rdx
	movq	%r13, 40(%rsp)
	movq	%r14, %r9
	movq	%r15, %r8
	movq	%rax, 32(%rsp)
	movq	%rdi, %rcx
	call	hrntx_build
	movq	%rax, %r13
	testq	%rax, %rax
	je	.L2483
	movq	88(%rsp), %rax
	addq	%rsi, %rbx
	pxor	%xmm0, %xmm0
	movq	%r14, %r9
	movq	%rbx, 56(%rsp)
	movq	%r13, %r8
	movq	%rdi, %rdx
	leaq	144(%rsp), %rcx
	addq	%r12, %rax
	movaps	%xmm0, 144(%rsp)
	movq	%rax, 48(%rsp)
	movl	16(%r14), %eax
	movq	%r12, 32(%rsp)
	movq	%rax, 40(%rsp)
	movaps	%xmm0, 160(%rsp)
	call	hrntx_open
	testl	%eax, %eax
	jne	.L2483
	movq	64(%r15), %rcx
	testq	%rcx, %rcx
	je	.L2452
	movq	$0, 64(%r15)
	call	*__imp_CloseHandle(%rip)
.L2452:
	movq	32(%r15), %rcx
	testq	%rcx, %rcx
	je	.L2453
	movl	$32768, %r8d
	xorl	%edx, %edx
	call	*__imp_VirtualFree(%rip)
.L2453:
	movq	40(%r15), %rcx
	testq	%rcx, %rcx
	je	.L2454
	movl	$32768, %r8d
	xorl	%edx, %edx
	call	*__imp_VirtualFree(%rip)
.L2454:
	movq	80(%rsp), %rax
	movq	%rdi, 32(%r15)
	movdqa	144(%rsp), %xmm1
	movq	%r13, 48(%r15)
	movdqa	160(%rsp), %xmm2
	movq	%rax, 56(%r15)
	xorl	%eax, %eax
	movq	%r12, 40(%r15)
	movl	$1, 72(%r15)
	movups	%xmm1, (%r15)
	movups	%xmm2, 16(%r15)
	jmp	.L2432
	.p2align 4,,10
	.p2align 3
.L2445:
	movzwl	%dx, %ecx
	leal	-1(%rbx,%rdx), %eax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, %rsi
	movl	$4, %eax
	cmpq	%rsi, %rcx
	jb	.L2432
	cmpq	$1, %rsi
	jbe	.L2447
	leaq	2(%rsi), %rdx
	addq	$9, %rsi
	salq	$10, %rdx
	shrq	$3, %rsi
	jmp	.L2446
	.p2align 4,,10
	.p2align 3
.L2483:
	xorl	%edx, %edx
	movq	%rdi, %rcx
	movq	__imp_VirtualFree(%rip), %rbx
	movl	$32768, %r8d
	call	*%rbx
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r12, %rcx
	call	*%rbx
	jmp	.L2438
	.p2align 4,,10
	.p2align 3
.L2456:
	movl	$6, %eax
	jmp	.L2432
	.p2align 4,,10
	.p2align 3
.L2485:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%rdi, %rcx
	call	*__imp_VirtualFree(%rip)
.L2437:
	movl	$8, %eax
	jmp	.L2432
	.p2align 4,,10
	.p2align 3
.L2484:
	leaq	(%rdx,%rax), %r10
	leaq	112(%rsp), %r12
	movl	$10, %edx
	movq	%r12, %r8
	movq	%r10, %rcx
	call	cxleaf_header
	testl	%eax, %eax
	jne	.L2438
	leaq	100(%rsp), %rax
	xorl	%r8d, %r8d
	movq	%r12, %rdx
	movq	%r10, %rcx
	movq	%rax, 48(%rsp)
	leaq	144(%rsp), %rsi
	leaq	104(%rsp), %rax
	movl	$10, %r9d
	movq	%rax, 40(%rsp)
	movq	%rsi, 32(%rsp)
	call	cxkey
	testl	%eax, %eax
	jne	.L2438
	movl	100(%rsp), %ecx
	movq	%rcx, %rax
	cmpl	$1023, %ecx
	jbe	.L2438
	testl	$511, %eax
	jne	.L2438
	subq	$1024, %rdi
	cmpq	%rcx, %rdi
	jb	.L2438
	movzwl	28(%r15), %r8d
	movl	$500, %eax
	xorl	%edx, %edx
	addq	$7, %rbx
	movq	__imp_VirtualAlloc(%rip), %rdi
	movl	$4, %r9d
	shrq	$3, %rbx
	addq	$8, %r8
	divq	%r8
	movl	$12288, %r8d
	addq	$2, %rax
	salq	$9, %rax
	addq	%rcx, %rax
	xorl	%ecx, %ecx
	movq	%rax, %rdx
	shrq	$9, %rdx
	addq	$9, %rdx
	shrq	$3, %rdx
	movq	%rdx, 80(%rsp)
	leaq	1024(%rax), %rdx
	call	*%rdi
	movq	%rax, %r12
	testq	%rax, %rax
	je	.L2437
	movq	80(%rsp), %rdx
	leaq	0(%r13,%rbx), %rax
	movl	$4, %r9d
	xorl	%ecx, %ecx
	movl	$12288, %r8d
	addq	%rdx, %rax
	movq	%rax, 72(%rsp)
	movq	%rax, %rdx
	call	*%rdi
	movq	%rax, %rdi
	testq	%rax, %rax
	je	.L2486
	movq	32(%r15), %rdx
	movq	%r13, 40(%rsp)
	movq	%r14, %r9
	movq	%r15, %r8
	movq	%rax, 32(%rsp)
	movq	%r12, %rcx
	call	hrcdx_build
	movq	%rax, %r13
	testq	%rax, %rax
	je	.L2482
	movq	80(%rsp), %rax
	pxor	%xmm0, %xmm0
	movq	%r14, %r9
	movq	%r13, %r8
	movaps	%xmm0, 144(%rsp)
	movq	%r12, %rdx
	movq	%rsi, %rcx
	addq	%rbx, %rax
	movaps	%xmm0, 160(%rsp)
	movq	%rax, 56(%rsp)
	movq	88(%rsp), %rax
	addq	%rdi, %rax
	movq	%rax, 48(%rsp)
	movl	16(%r14), %eax
	movq	%rdi, 32(%rsp)
	movq	%rax, 40(%rsp)
	call	hrcdx_open
	testl	%eax, %eax
	jne	.L2482
	movq	64(%r15), %rcx
	testq	%rcx, %rcx
	je	.L2442
	xorl	%eax, %eax
	movq	%rax, 64(%r15)
	call	*__imp_CloseHandle(%rip)
.L2442:
	movq	32(%r15), %rcx
	testq	%rcx, %rcx
	je	.L2443
	call	hrdbfw_release.isra.0
.L2443:
	movq	40(%r15), %rcx
	testq	%rcx, %rcx
	je	.L2444
	call	hrdbfw_release.isra.0
.L2444:
	movq	72(%rsp), %rax
	movq	%r12, 32(%r15)
	movdqa	144(%rsp), %xmm3
	movq	%r13, 48(%r15)
	movdqa	160(%rsp), %xmm4
	movq	%rax, 56(%r15)
	xorl	%eax, %eax
	movq	%rdi, 40(%r15)
	movl	$1, 72(%r15)
	movups	%xmm3, (%r15)
	movups	%xmm4, 16(%r15)
	jmp	.L2432
	.p2align 4,,10
	.p2align 3
.L2447:
	leaq	1(%rsi), %rdx
	movl	$1, %esi
	salq	$10, %rdx
	jmp	.L2446
.L2482:
	movq	%r12, %rcx
	call	hrdbfw_release.isra.0
	movq	%rdi, %rcx
	call	hrdbfw_release.isra.0
	jmp	.L2438
.L2486:
	movq	%r12, %rcx
	call	hrdbfw_release.isra.0
	jmp	.L2437
	.section .rdata,"dr"
	.align 8
.LC96:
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
	imulq	$33880, %rax, %rax
	leaq	(%rsi,%rax), %rbx
	cmpq	$0, 33168(%rbx)
	je	.L2487
	leaq	33168(%rsi,%rax), %rcx
	movq	%rbx, %rdx
	call	hrntx_file_rebuild
	testl	%eax, %eax
	jne	.L2498
	movl	hrdbf_wa_cur(%rip), %r10d
	movl	33192(%rbx), %ecx
	imulq	$33880, %r10, %rax
	addq	%rsi, %rax
	movq	%rcx, 33248(%rax)
	movq	24(%rax), %r8
	testq	%rcx, %rcx
	je	.L2490
	movq	33184(%rbx), %r9
	xorl	%eax, %eax
	jmp	.L2492
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2491:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.L2490
.L2492:
	movl	(%r9,%rax,8), %edx
	cmpq	%r8, %rdx
	jne	.L2491
	imulq	$33880, %r10, %r10
	movq	%rax, 33248(%rsi,%r10)
.L2490:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.L2487:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
.L2498:
	leaq	.LC96(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.LC97:
	.ascii "hbc: DBF index flush failed\12\0"
.LC98:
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
	imulq	$33880, %rax, %rax
	leaq	33536(%rbx,%rax), %rdx
	leaq	33168(%rbx,%rax), %rcx
	call	hrntx_file_flush
	testl	%eax, %eax
	jne	.L2503
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33880, %rax, %rax
	leaq	33168(%rbx,%rax), %rcx
	call	hrntx_file_close
	movl	hrdbf_wa_cur(%rip), %ecx
	movl	%eax, %esi
	imulq	$33880, %rcx, %rcx
	addq	%rbx, %rcx
	call	hrdbf_file_close
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$33880, %rdx, %rdx
	addq	%rdx, %rbx
	orl	%esi, %eax
	movq	$0, 33248(%rbx)
	movq	$0, 33256(%rbx)
	movq	$0, 33796(%rbx)
	movb	$0, 33536(%rbx)
	movq	$0, 33872(%rbx)
	jne	.L2504
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
.L2503:
	leaq	.LC97(%rip), %rcx
	call	hrdbf_app_fail
.L2504:
	leaq	.LC98(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_close_all
	.def	hrdbfw_app_close_all;	.scl	2;	.type	32;	.endef
hrdbfw_app_close_all:
	pushq	%rbx
	xorl	%ebx, %ebx
	subq	$32, %rsp
	.p2align 4
	.p2align 3
.L2506:
	movl	%ebx, hrdbf_wa_cur(%rip)
	addl	$1, %ebx
	call	hrdbfw_app_close
	cmpl	$8, %ebx
	jne	.L2506
	movl	$0, hrdbf_wa_cur(%rip)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4
	.globl	hrdbfw_app_alias_stage
	.def	hrdbfw_app_alias_stage;	.scl	2;	.type	32;	.endef
hrdbfw_app_alias_stage:
	cmpq	$63, %rdx
	ja	.L2510
	xorl	%eax, %eax
	leaq	hrdbf_app_stage(%rip), %r9
	testq	%rdx, %rdx
	je	.L2512
	.p2align 5
	.p2align 4
	.p2align 3
.L2511:
	movzbl	(%rcx,%rax), %r8d
	movb	%r8b, (%r9,%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.L2511
.L2512:
	movq	%rdx, hrdbf_app_stage_len(%rip)
	movl	$1, hrdbf_app_stage_set(%rip)
	ret
.L2510:
	subq	$40, %rsp
	leaq	.LC92(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_open
	.def	hrdbfw_app_open;	.scl	2;	.type	32;	.endef
hrdbfw_app_open:
	subq	$72, %rsp
	movl	hrdbf_app_stage_set(%rip), %r10d
	xorl	%eax, %eax
	movl	$0, hrdbf_app_stage_set(%rip)
	testl	%r10d, %r10d
	leaq	hrdbf_app_stage(%rip), %r10
	cmovne	%r10, %rax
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
.LC99:
	.ascii "hbc: DBF SELECT outside the 8 supported workareas\12\0"
	.align 8
.LC100:
	.ascii "hbc: DBF SELECT 0 with all 8 supported workareas open\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_select
	.def	hrdbfw_app_select;	.scl	2;	.type	32;	.endef
hrdbfw_app_select:
	subq	$40, %rsp
	testq	%rcx, %rcx
	jne	.L2523
	leaq	40+hrdbf_wa_tab(%rip), %rax
	.p2align 5
	.p2align 4
	.p2align 3
.L2525:
	cmpb	$0, (%rax)
	je	.L2524
	addl	$1, %ecx
	addq	$33880, %rax
	cmpl	$8, %ecx
	jne	.L2525
	leaq	.LC100(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2523:
	leaq	-1(%rcx), %rax
	cmpq	$7, %rax
	ja	.L2532
	subl	$1, %ecx
.L2524:
	movl	%ecx, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	ret
.L2532:
	leaq	.LC99(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_alias_area
	.def	hrdbfw_app_alias_area;	.scl	2;	.type	32;	.endef
hrdbfw_app_alias_area:
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %r9
	xorl	%ebx, %ebx
	jmp	.L2540
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2534:
	addl	$1, %ebx
	addq	$33880, %r9
	cmpl	$8, %ebx
	je	.L2547
.L2540:
	cmpb	$0, 40(%r9)
	je	.L2534
	cmpq	%rdx, 33872(%r9)
	jne	.L2534
	testq	%rdx, %rdx
	je	.L2535
	xorl	%r8d, %r8d
	jmp	.L2538
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L2548:
	addq	$1, %r8
	cmpq	%r8, %rdx
	je	.L2535
.L2538:
	movzbl	(%rcx,%r8), %eax
	leal	-97(%rax), %r11d
	leal	-32(%rax), %r10d
	cmpb	$26, %r11b
	cmovb	%r10d, %eax
	cmpb	%al, 33804(%r8,%r9)
	je	.L2548
	cmpq	%r8, %rdx
	jne	.L2534
.L2535:
	leal	1(%rbx), %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L2547:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.section .rdata,"dr"
	.align 8
.LC101:
	.ascii "hbc: DBF SELECT: alias is not open\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_select_alias
	.def	hrdbfw_app_select_alias;	.scl	2;	.type	32;	.endef
hrdbfw_app_select_alias:
	subq	$40, %rsp
	call	hrdbfw_app_alias_area
	testq	%rax, %rax
	je	.L2552
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	ret
.L2552:
	leaq	.LC101(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_alias_enter
	.def	hrdbfw_app_alias_enter;	.scl	2;	.type	32;	.endef
hrdbfw_app_alias_enter:
	subq	$40, %rsp
	call	hrdbfw_app_alias_area
	testq	%rax, %rax
	je	.L2553
	movl	hrdbf_wa_cur(%rip), %edx
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	leaq	1(%rdx), %rax
.L2553:
	addq	$40, %rsp
	ret
	.p2align 4
	.globl	hrdbfw_app_selected
	.def	hrdbfw_app_selected;	.scl	2;	.type	32;	.endef
hrdbfw_app_selected:
	movl	hrdbf_wa_cur(%rip), %eax
	addq	$1, %rax
	ret
	.p2align 4
	.globl	hrdbfw_app_used
	.def	hrdbfw_app_used;	.scl	2;	.type	32;	.endef
hrdbfw_app_used:
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rdx
	imulq	$33880, %rax, %rax
	cmpb	$0, 40(%rdx,%rax)
	setne	%al
	movzbl	%al, %eax
	ret
	.section .rdata,"dr"
.LC102:
	.ascii "\0"
	.align 8
.LC103:
	.ascii "hbc: DBF alias string allocation failed\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_alias
	.def	hrdbfw_app_alias;	.scl	2;	.type	32;	.endef
hrdbfw_app_alias:
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$32, %rsp
	testq	%rdx, %rdx
	jne	.L2562
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	leaq	.LC102(%rip), %rcx
	imulq	$33880, %rdx, %rdx
	addq	%rax, %rdx
	xorl	%eax, %eax
	cmpb	$0, 40(%rdx)
	jne	.L2569
.L2564:
	movq	%rax, %rdx
	call	*%r8
	testq	%rax, %rax
	je	.L2570
	movq	%rax, 8(%rbx)
	movq	%rbx, %rax
	movq	$4, (%rbx)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L2562:
	subq	$1, %rdx
	xorl	%eax, %eax
	leaq	.LC102(%rip), %rcx
	cmpq	$7, %rdx
	ja	.L2564
	imulq	$33880, %rdx, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	leaq	.LC102(%rip), %rcx
	addq	%rax, %rdx
	xorl	%eax, %eax
	cmpb	$0, 40(%rdx)
	je	.L2564
.L2569:
	movq	33872(%rdx), %rax
	leaq	33804(%rdx), %rcx
	jmp	.L2564
.L2570:
	leaq	.LC103(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_app_setdel
	.def	hrdbf_app_setdel;	.scl	2;	.type	32;	.endef
hrdbf_app_setdel:
	movslq	hrdbf_app_set_del(%rip), %rax
	testq	%rcx, %rcx
	js	.L2571
	setne	%dl
	movzbl	%dl, %edx
	movl	%edx, hrdbf_app_set_del(%rip)
.L2571:
	ret
	.section .rdata,"dr"
	.align 8
.LC104:
	.ascii "hbc: SET DELETED ON with an active index order is outside the admitted subset\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_top
	.def	hrdbfw_app_top;	.scl	2;	.type	32;	.endef
hrdbfw_app_top:
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %r8d
	leaq	hrdbf_wa_tab(%rip), %rcx
	imulq	$33880, %r8, %r10
	addq	%rcx, %r10
	cmpb	$0, 40(%r10)
	je	.L2590
	movl	hrdbf_app_set_del(%rip), %r11d
	movq	33168(%r10), %rax
	movl	$0, 33256(%r10)
	testl	%r11d, %r11d
	jne	.L2591
	testq	%rax, %rax
	je	.L2582
	movl	33260(%r10), %r9d
	testl	%r9d, %r9d
	jne	.L2583
.L2582:
	imulq	$33880, %r8, %r8
	addq	%r8, %rcx
	movl	16(%rcx), %edx
	movq	$1, 24(%rcx)
	testl	%edx, %edx
	sete	%al
	movb	%al, 39(%rcx)
	movb	%al, 38(%rcx)
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L2583:
	movq	$0, 33248(%r10)
	call	hrdbf_app_order_sync
	movl	33192(%r10), %eax
	testl	%eax, %eax
	sete	38(%r10)
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L2591:
	testq	%rax, %rax
	je	.L2579
	movl	33260(%r10), %r10d
	testl	%r10d, %r10d
	jne	.L2592
.L2579:
	imulq	$33880, %r8, %rdx
	addq	%rcx, %rdx
	movl	16(%rdx), %r10d
	testq	%r10, %r10
	je	.L2584
	movzwl	32(%rdx), %eax
	movzwl	34(%rdx), %r11d
	addq	(%rdx), %rax
	movl	$1, %edx
	jmp	.L2578
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2580:
	leaq	1(%rdx), %r9
	addq	%r11, %rax
	cmpq	%rdx, %r10
	je	.L2585
	movq	%r9, %rdx
.L2578:
	cmpb	$42, (%rax)
	je	.L2580
	cmpq	%rdx, %r10
	movq	%rdx, %r9
	setb	%al
.L2577:
	imulq	$33880, %r8, %r8
	addq	%rcx, %r8
	movq	%r9, 24(%r8)
	movb	%al, 39(%r8)
	movb	%al, 38(%r8)
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L2585:
	movl	$1, %eax
	jmp	.L2577
.L2584:
	movl	$1, %eax
	movl	$1, %r9d
	jmp	.L2577
.L2590:
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
.L2592:
	leaq	.LC104(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_bottom
	.def	hrdbfw_app_bottom;	.scl	2;	.type	32;	.endef
hrdbfw_app_bottom:
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %r11d
	imulq	$33880, %r11, %r10
	addq	%rbx, %r10
	cmpb	$0, 40(%r10)
	je	.L2612
	movl	hrdbf_app_set_del(%rip), %r8d
	movq	33168(%r10), %rax
	movl	$0, 33256(%r10)
	testl	%r8d, %r8d
	jne	.L2613
	testq	%rax, %rax
	je	.L2600
	movl	33260(%r10), %edx
	testl	%edx, %edx
	je	.L2600
	movl	33192(%r10), %edx
	testl	%edx, %edx
	leal	-1(%rdx), %eax
	movl	$0, %edx
	cmove	%rdx, %rax
	movq	%rax, 33248(%r10)
	call	hrdbf_app_order_sync
	movl	33192(%r10), %eax
	testl	%eax, %eax
	sete	%al
.L2599:
	imulq	$33880, %r11, %r11
	movb	%al, 38(%rbx,%r11)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L2600:
	imulq	$33880, %r11, %rdx
	movl	$1, %ecx
	addq	%rbx, %rdx
	movl	16(%rdx), %eax
	testl	%eax, %eax
	cmovne	%rax, %rcx
	sete	%al
	movb	%al, 39(%rdx)
	movq	%rcx, 24(%rdx)
	jmp	.L2599
	.p2align 4,,10
	.p2align 3
.L2613:
	testq	%rax, %rax
	je	.L2596
	movl	33260(%r10), %ecx
	testl	%ecx, %ecx
	jne	.L2614
.L2596:
	imulq	$33880, %r11, %rdx
	addq	%rbx, %rdx
	movl	16(%rdx), %r10d
	movq	%r10, %rcx
	jmp	.L2598
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L2616:
	movzwl	34(%rdx), %eax
	movzwl	32(%rdx), %r9d
	leaq	-1(%rcx), %r8
	imulq	%r8, %rax
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%r9)
	jne	.L2615
	movq	%r8, %rcx
.L2598:
	testq	%rcx, %rcx
	jne	.L2616
	imulq	$33880, %r11, %rax
	addq	$1, %r10
	addq	%rbx, %rax
	movq	%r10, 24(%rax)
	movb	$1, 39(%rax)
	movl	$1, %eax
	jmp	.L2599
	.p2align 4,,10
	.p2align 3
.L2615:
	movq	%rcx, 24(%rdx)
	xorl	%eax, %eax
	movb	$0, 39(%rdx)
	jmp	.L2599
.L2612:
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
.L2614:
	leaq	.LC104(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_skip
	.def	hrdbfw_app_skip;	.scl	2;	.type	32;	.endef
hrdbfw_app_skip:
	pushq	%rsi
	movq	%rcx, %r9
	leaq	hrdbf_wa_tab(%rip), %rcx
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %r11d
	imulq	$33880, %r11, %rax
	addq	%rcx, %rax
	cmpb	$0, 40(%rax)
	je	.L2660
	movl	hrdbf_app_set_del(%rip), %r10d
	movq	33168(%rax), %rdx
	movl	$0, 33256(%rax)
	testl	%r10d, %r10d
	jne	.L2661
	testq	%rdx, %rdx
	je	.L2633
	movl	33260(%rax), %edx
	testl	%edx, %edx
	je	.L2633
	testq	%r9, %r9
	je	.L2617
	movb	$0, 38(%rax)
	movq	33248(%rax), %rdx
	jle	.L2635
	movl	33192(%rax), %ecx
	movq	%rcx, %r8
	subq	%rdx, %r8
	addq	%r9, %rdx
	cmpq	%r9, %r8
	cmovnb	%rdx, %rcx
	movq	%rcx, 33248(%rax)
.L2637:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.L2633:
	imulq	$33880, %r11, %r11
	addq	$40, %rsp
	movq	%r9, %rdx
	popq	%rbx
	popq	%rsi
	addq	%r11, %rcx
	jmp	hrdbf_skip
	.p2align 4,,10
	.p2align 3
.L2661:
	testq	%rdx, %rdx
	je	.L2620
	movl	33260(%rax), %r8d
	testl	%r8d, %r8d
	jne	.L2662
.L2620:
	testq	%r9, %r9
	je	.L2617
	imulq	$33880, %r11, %r8
	movq	%r9, %rbx
	addq	%rcx, %r8
	movl	16(%r8), %r10d
	movq	24(%r8), %rdx
	movb	$0, 38(%r8)
	testq	%r9, %r9
	jle	.L2622
	.p2align 4
	.p2align 3
.L2626:
	cmpq	%rdx, %r10
	jnb	.L2623
	jmp	.L2663
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L2665:
	movzwl	34(%r8), %eax
	imulq	%r9, %rax
	movzwl	32(%r8), %r9d
	addq	(%r8), %rax
	cmpb	$42, (%rax,%r9)
	jne	.L2664
.L2623:
	movq	%rdx, %r9
	addq	$1, %rdx
	cmpq	%rdx, %r10
	jnb	.L2665
	imulq	$33880, %r11, %r11
	addq	%rcx, %r11
	movq	%rdx, 24(%r11)
	movb	$1, 39(%r11)
.L2617:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
	.p2align 3
.L2635:
	movq	%r9, %rcx
	negq	%rcx
	cmpq	%rcx, %rdx
	jnb	.L2638
	movq	$0, 33248(%rax)
	movb	$1, 38(%rax)
	jmp	.L2637
	.p2align 4,,10
	.p2align 3
.L2664:
	movq	%rdx, 24(%r8)
	subq	$1, %rbx
	jne	.L2626
.L2659:
	movb	$0, 39(%r8)
	jmp	.L2617
.L2638:
	addq	%rdx, %r9
	movq	%r9, 33248(%rax)
	jmp	.L2637
.L2622:
	negq	%r9
	leal	1(%r10), %esi
.L2632:
	cmpq	%rsi, %rdx
	cmova	%rsi, %rdx
	jmp	.L2631
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L2627:
	movzwl	34(%r8), %ebx
	subq	$2, %rax
	imulq	%rbx, %rax
	movzwl	32(%r8), %ebx
	addq	(%r8), %rax
	cmpb	$42, (%rax,%rbx)
	jne	.L2666
.L2631:
	movq	%rdx, %rax
	subq	$1, %rdx
	jne	.L2627
	movl	%r10d, %r9d
	testl	%r10d, %r10d
	je	.L2639
	imulq	$33880, %r11, %rdx
	addq	%rcx, %rdx
	movzwl	32(%rdx), %eax
	movzwl	34(%rdx), %r8d
	addq	(%rdx), %rax
	movl	$1, %edx
	jmp	.L2629
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2630:
	addq	$1, %rdx
	addq	%r8, %rax
	cmpq	%rdx, %r9
	jb	.L2628
.L2629:
	cmpb	$42, (%rax)
	je	.L2630
.L2628:
	imulq	$33880, %r11, %rax
	addq	%rcx, %rax
	movl	$1, %ecx
	movq	%rdx, 24(%rax)
	movw	%cx, 38(%rax)
	jmp	.L2617
.L2666:
	movq	%rdx, 24(%r8)
	subq	$1, %r9
	jne	.L2632
	jmp	.L2659
.L2663:
	imulq	$33880, %r11, %r11
	movb	$1, 39(%rcx,%r11)
	jmp	.L2617
.L2639:
	movl	$1, %edx
	jmp	.L2628
.L2660:
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
.L2662:
	leaq	.LC104(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC105:
	.ascii "hbc: CDX direct character key field width must be <=240\12\0"
	.align 8
.LC106:
	.ascii "hbc: DBF index read-only open rejected (subset, format, DBF mismatch, size or I/O)\12\0"
	.align 8
.LC107:
	.ascii "hbc: DBF index filename length outside supported range\12\0"
	.align 8
.LC108:
	.ascii "hbc: DBF index filename contains NUL\12\0"
	.align 8
.LC109:
	.ascii "hbc: structural CDX on a readonly=.F. open is outside this increment (index maintenance)\12\0"
	.align 8
.LC110:
	.ascii "hbc: structural CDX present but not admitted (one tag, subset, size or format)\12\0"
	.align 8
.LC111:
	.ascii "hbc: structural CDX on a shared=.T. open is outside this increment (index lock protocol)\12\0"
	.align 8
.LC112:
	.ascii "hbc: DBF index on a shared=.T. open is outside this increment (index lock protocol)\12\0"
	.align 8
.LC113:
	.ascii "hbc: DBF index only one index is supported\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_order_add
	.def	hrdbfw_app_order_add;	.scl	2;	.type	32;	.endef
hrdbfw_app_order_add:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rdi
	leaq	hrdbf_wa_tab(%rip), %rdi
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$320, %rsp
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$33880, %r8, %rax
	cmpb	$0, 40(%rdi,%rax)
	je	.L2721
	leaq	-1(%rdx), %rax
	cmpq	$254, %rax
	ja	.L2722
	xorl	%r10d, %r10d
	xorl	%eax, %eax
	jmp	.L2669
	.p2align 4,,10
	.p2align 3
.L2671:
	cmpq	%rbx, %rdx
	je	.L2723
.L2694:
	movq	%rbx, %rax
.L2669:
	movzbl	(%rcx,%rax), %r9d
	testb	%r9b, %r9b
	je	.L2724
	movb	%r9b, 48(%rsp,%rax)
	leaq	48(%rsp), %rsi
	leaq	1(%rax), %rbx
	cmpb	$47, %r9b
	je	.L2693
	cmpb	$92, %r9b
	jne	.L2671
.L2693:
	movq	%rbx, %r10
	cmpq	%rbx, %rdx
	jne	.L2694
.L2723:
	cmpq	%rbx, %r10
	jnb	.L2672
	movq	%rbx, %r11
	xorl	%r12d, %r12d
	jmp	.L2674
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L2696:
	movq	%rdx, %r10
.L2674:
	cmpb	$46, (%rcx,%r10)
	jne	.L2673
	movq	%r10, %r11
	movl	$1, %r12d
.L2673:
	leaq	1(%r10), %rdx
	cmpq	%r10, %rax
	jne	.L2696
	imulq	$33880, %r8, %rdx
	addq	%rdi, %rdx
	movl	33264(%rdx), %r9d
	testl	%r9d, %r9d
	jne	.L2725
.L2676:
	imulq	$33880, %r8, %rdx
	addq	%rdi, %rdx
	movl	33800(%rdx), %ecx
	testl	%ecx, %ecx
	jne	.L2726
	cmpq	$0, 33168(%rdx)
	jne	.L2727
	testl	%r12d, %r12d
	jne	.L2687
	movb	$46, 48(%rsp,%rbx)
	leaq	2(%rax), %rcx
	leaq	3(%rax), %rdx
	testl	%r9d, %r9d
	je	.L2700
	movl	$99, %r11d
	movl	$100, %r10d
.L2688:
	movb	%r11b, 48(%rsp,%rcx)
	leaq	5(%rax), %rbx
	movb	%r10b, 48(%rsp,%rdx)
	movb	$120, 52(%rsp,%rax)
.L2687:
	imulq	$33880, %r8, %r8
	movq	%rsi, %rdx
	movb	$0, 48(%rsp,%rbx)
	leaq	33168(%rdi,%r8), %rcx
	addq	%rdi, %r8
	call	hrntx_file_open
	movl	hrdbf_wa_cur(%rip), %r8d
	testl	%eax, %eax
	jne	.L2728
	imulq	$33880, %r8, %rcx
	xorl	%eax, %eax
	addq	%rdi, %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.L2691:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, 33536(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %rbx
	jne	.L2691
	imulq	$33880, %r8, %r8
	movl	$1, 33260(%rdi,%r8)
	call	hrdbfw_app_top
.L2682:
	leaq	-56(%rbp), %rsp
	movl	$1, %eax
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
.L2725:
	cmpq	%r11, 33528(%rdx)
	jne	.L2676
	testq	%r11, %r11
	je	.L2678
.L2677:
	imulq	$33880, %r8, %rdx
	movl	$1, %r13d
	xorl	%r10d, %r10d
	addq	%rdi, %rdx
	movq	%rdx, 40(%rsp)
	jmp	.L2680
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L2730:
	leal	-97(%rdx), %r15d
	leal	-32(%rdx), %r14d
	cmpb	$26, %r15b
	cmovb	%r14d, %edx
.L2679:
	movq	40(%rsp), %r14
	cmpb	%dl, 33268(%r14,%r10)
	sete	%dl
	addq	$1, %r10
	movzbl	%dl, %edx
	andl	%edx, %r13d
	cmpq	%r10, %r11
	je	.L2729
.L2680:
	movzbl	(%rcx,%r10), %edx
	cmpb	$92, %dl
	jne	.L2730
	movl	$47, %edx
	jmp	.L2679
	.p2align 4,,10
	.p2align 3
.L2700:
	movl	$110, %r11d
	movl	$116, %r10d
	jmp	.L2688
.L2729:
	testl	%r13d, %r13d
	je	.L2676
.L2678:
	imulq	$33880, %r8, %rcx
	addq	%rdi, %rcx
	movl	33796(%rcx), %edx
	cmpl	$1, %edx
	je	.L2731
	cmpl	$2, %edx
	je	.L2732
	cmpl	$3, %edx
	je	.L2733
	cmpl	$4, %edx
	jne	.L2676
	leaq	.LC111(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2672:
	imulq	$33880, %r8, %rdx
	addq	%rdi, %rdx
	movl	33264(%rdx), %r9d
	testl	%r9d, %r9d
	je	.L2697
	cmpq	%rbx, 33528(%rdx)
	je	.L2698
.L2697:
	xorl	%r12d, %r12d
	jmp	.L2676
.L2698:
	movq	%rbx, %r11
	xorl	%r12d, %r12d
	jmp	.L2677
.L2731:
	movl	$1, 33260(%rcx)
	call	hrdbfw_app_top
	jmp	.L2682
.L2724:
	leaq	.LC108(%rip), %rcx
	call	hrdbf_app_fail
.L2732:
	leaq	.LC109(%rip), %rcx
	call	hrdbf_app_fail
.L2728:
	imulq	$33880, %r8, %rdx
	cmpl	$0, 33264(%rdi,%rdx)
	je	.L2701
	leaq	.LC105(%rip), %rcx
	cmpl	$3, %eax
	je	.L2690
.L2701:
	leaq	.LC106(%rip), %rcx
.L2690:
	call	hrdbf_app_fail
.L2726:
	leaq	.LC112(%rip), %rcx
	call	hrdbf_app_fail
.L2721:
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
.L2733:
	leaq	.LC110(%rip), %rcx
	call	hrdbf_app_fail
.L2722:
	leaq	.LC107(%rip), %rcx
	call	hrdbf_app_fail
.L2727:
	leaq	.LC113(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_order_clear
	.def	hrdbfw_app_order_clear;	.scl	2;	.type	32;	.endef
hrdbfw_app_order_clear:
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33880, %rax, %rax
	cmpb	$0, 40(%rbx,%rax)
	je	.L2739
	leaq	33536(%rbx,%rax), %rdx
	leaq	33168(%rbx,%rax), %rcx
	call	hrntx_file_flush
	testl	%eax, %eax
	jne	.L2740
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33880, %rax, %rax
	leaq	33168(%rbx,%rax), %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.L2741
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33880, %rax, %rax
	addq	%rax, %rbx
	movl	$0, 33260(%rbx)
	movq	$0, 33248(%rbx)
	movb	$0, 33536(%rbx)
	addq	$32, %rsp
	popq	%rbx
	ret
.L2739:
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
.L2741:
	leaq	.LC90(%rip), %rcx
	call	hrdbf_app_fail
.L2740:
	leaq	.LC97(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_app_set_found
	.def	hrdbf_app_set_found;	.scl	2;	.type	32;	.endef
hrdbf_app_set_found:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L2747
	xorl	%edx, %edx
	testq	%rcx, %rcx
	setne	%dl
	movl	%edx, 33256(%rax)
	ret
.L2747:
	subq	$40, %rsp
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_found
	.def	hrdbfw_app_found;	.scl	2;	.type	32;	.endef
hrdbfw_app_found:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L2753
	movl	33256(%rax), %eax
	ret
.L2753:
	subq	$40, %rsp
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC114:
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
	imulq	$33880, %rsi, %rbx
	leaq	33168(%rdi,%rbx), %r10
	addq	%rdi, %rbx
	cmpb	$0, 40(%rbx)
	je	.L2761
	cmpq	$0, 33168(%rbx)
	je	.L2756
	movl	33260(%rbx), %r11d
	testl	%r11d, %r11d
	je	.L2756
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
	movl	60(%rsp), %r10d
	movl	%eax, %eax
	movq	%rax, 33248(%rbx)
	movl	%r10d, 33256(%rbx)
	call	hrdbf_app_order_sync
	movl	33264(%rbx), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.L2758
	movl	33192(%rbx), %eax
	testl	%eax, %eax
	sete	%al
.L2758:
	imulq	$33880, %rsi, %rdx
	movb	%al, 38(%rdi,%rdx)
	addq	$64, %rsp
	movslq	%r10d, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
.L2756:
	leaq	.LC114(%rip), %rcx
	call	hrdbf_app_fail
.L2761:
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC115:
	.ascii "hbc: DBF index seek expects a character key value\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_seek_dyn
	.def	hrdbfw_app_seek_dyn;	.scl	2;	.type	32;	.endef
hrdbfw_app_seek_dyn:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rdi
	pushq	%rsi
	leaq	hrdbf_wa_tab(%rip), %rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$336, %rsp
	movl	hrdbf_wa_cur(%rip), %r11d
	imulq	$33880, %r11, %r10
	addq	%rsi, %r10
	cmpb	$0, 40(%r10)
	je	.L2807
	cmpq	$0, 33168(%r10)
	je	.L2764
	movl	33260(%r10), %ebx
	testl	%ebx, %ebx
	je	.L2764
	movq	%rcx, %rax
	movq	%rdx, %rcx
	movq	%r8, %rbx
	movzbl	%al, %edx
	leal	-2(%rdx), %r8d
	andl	$-3, %r8d
	je	.L2808
	testl	%edx, %edx
	je	.L2779
	cmpl	$9, %edx
	je	.L2779
	cmpl	$5, %edx
	je	.L2809
	cmpl	$12, %edx
	je	.L2810
	movl	33192(%r10), %eax
	movl	$0, 33256(%r10)
	movq	%rax, 33248(%r10)
	call	hrdbf_app_order_sync
	movl	33264(%r10), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	je	.L2811
.L2782:
	imulq	$33880, %r11, %r11
	movb	%al, 38(%rsi,%r11)
	leaq	-24(%rbp), %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L2808:
	testq	%rcx, %rcx
	je	.L2812
	movq	-8(%rcx), %rdx
	leaq	-24(%rbp), %rsp
	movq	%rbx, %r8
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	jmp	hrdbfw_app_seek
	.p2align 4,,10
	.p2align 3
.L2810:
	movzbl	%ah, %eax
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rcx, %xmm0
	leal	-1(%rax), %edx
	testl	%eax, %eax
	je	.L2777
	movsd	.LC0(%rip), %xmm1
	testb	$1, %al
	jne	.L2800
	.p2align 4
	.p2align 4
	.p2align 3
.L2778:
	divsd	%xmm1, %xmm0
	subl	$2, %edx
	divsd	%xmm1, %xmm0
	cmpl	$-1, %edx
	jne	.L2778
.L2777:
	comisd	.LC116(%rip), %xmm0
	movabsq	$9223372036854775807, %rcx
	ja	.L2779
.L2806:
	movsd	.LC117(%rip), %xmm1
	addq	$1, %rcx
	comisd	%xmm0, %xmm1
	jbe	.L2813
.L2779:
	imulq	$33880, %r11, %r11
	leaq	48(%rsp), %rdi
	movq	%r9, 40(%rsp)
	movq	%rdi, %r8
	movzwl	33196(%rsi,%r11), %edx
	call	hrdbf_app_pad_ll
	movq	40(%rsp), %r9
	movq	%rbx, %r8
	movq	%rdi, %rcx
	movq	%rax, %rdx
	call	hrdbfw_app_seek
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L2811:
	movl	33192(%r10), %eax
	testl	%eax, %eax
	sete	%al
	jmp	.L2782
	.p2align 4,,10
	.p2align 3
.L2809:
	testq	%rax, %rax
	js	.L2814
.L2772:
	movq	%rcx, %xmm0
	comisd	.LC116(%rip), %xmm0
	movabsq	$9223372036854775807, %rcx
	ja	.L2779
	jmp	.L2806
	.p2align 4,,10
	.p2align 3
.L2800:
	divsd	%xmm1, %xmm0
	subl	$1, %edx
	jnb	.L2778
	jmp	.L2777
	.p2align 4,,10
	.p2align 3
.L2813:
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.L2815
	addsd	.LC118(%rip), %xmm0
	cvttsd2siq	%xmm0, %rcx
	jmp	.L2779
	.p2align 4,,10
	.p2align 3
.L2814:
	movq	(%rcx), %rcx
	jmp	.L2772
	.p2align 4,,10
	.p2align 3
.L2815:
	subsd	.LC118(%rip), %xmm0
	cvttsd2siq	%xmm0, %rcx
	jmp	.L2779
.L2764:
	leaq	.LC114(%rip), %rcx
	call	hrdbf_app_fail
.L2807:
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
.L2812:
	leaq	.LC115(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_recno
	.def	hrdbfw_app_recno;	.scl	2;	.type	32;	.endef
hrdbfw_app_recno:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L2821
	movq	24(%rax), %rax
	ret
.L2821:
	subq	$40, %rsp
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_lastrec
	.def	hrdbfw_app_lastrec;	.scl	2;	.type	32;	.endef
hrdbfw_app_lastrec:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L2827
	movl	16(%rax), %eax
	ret
.L2827:
	subq	$40, %rsp
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_fcount
	.def	hrdbfw_app_fcount;	.scl	2;	.type	32;	.endef
hrdbfw_app_fcount:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L2833
	movzwl	36(%rax), %eax
	ret
.L2833:
	subq	$40, %rsp
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_goto
	.def	hrdbfw_app_goto;	.scl	2;	.type	32;	.endef
hrdbfw_app_goto:
	movl	hrdbf_wa_cur(%rip), %r8d
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %r8, %rdx
	addq	%rax, %rdx
	cmpb	$0, 40(%rdx)
	je	.L2843
	movl	$0, 33256(%rdx)
	movl	16(%rdx), %r9d
	testq	%rcx, %rcx
	jle	.L2836
	xorl	%edx, %edx
	cmpq	%rcx, %r9
	jb	.L2836
.L2837:
	imulq	$33880, %r8, %r8
	addq	%r8, %rax
	cmpq	$0, 33168(%rax)
	movq	%rcx, 24(%rax)
	movb	%dl, 39(%rax)
	movb	%dl, 38(%rax)
	je	.L2834
	movl	33260(%rax), %eax
	testl	%eax, %eax
	jne	.L2844
.L2834:
	ret
	.p2align 4,,10
	.p2align 3
.L2836:
	leaq	1(%r9), %rcx
	movl	$1, %edx
	jmp	.L2837
	.p2align 4,,10
	.p2align 3
.L2844:
	jmp	hrdbf_app_cursor_replant
.L2843:
	subq	$40, %rsp
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_ordselect
	.def	hrdbfw_app_ordselect;	.scl	2;	.type	32;	.endef
hrdbfw_app_ordselect:
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %r8
	imulq	$33880, %rdx, %rax
	addq	%r8, %rax
	cmpb	$0, 40(%rax)
	je	.L2855
	testq	%rcx, %rcx
	jle	.L2847
	cmpq	$0, 33168(%rax)
	je	.L2856
	cmpq	$1, %rcx
	je	.L2851
.L2847:
	imulq	$33880, %rdx, %rdx
	movl	$0, 33260(%r8,%rdx)
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L2851:
	movl	$1, 33260(%rax)
	movq	24(%rax), %rcx
	addq	$40, %rsp
	jmp	hrdbf_app_cursor_replant
	.p2align 4,,10
	.p2align 3
.L2856:
	movl	33796(%rax), %eax
	cmpl	$2, %eax
	je	.L2857
	cmpl	$3, %eax
	je	.L2858
	cmpl	$4, %eax
	jne	.L2847
	leaq	.LC111(%rip), %rcx
	call	hrdbf_app_fail
.L2855:
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
.L2858:
	leaq	.LC110(%rip), %rcx
	call	hrdbf_app_fail
.L2857:
	leaq	.LC109(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_bof
	.def	hrdbfw_app_bof;	.scl	2;	.type	32;	.endef
hrdbfw_app_bof:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L2864
	movzbl	38(%rax), %eax
	ret
.L2864:
	subq	$40, %rsp
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_eof
	.def	hrdbfw_app_eof;	.scl	2;	.type	32;	.endef
hrdbfw_app_eof:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L2870
	movzbl	39(%rax), %eax
	ret
.L2870:
	subq	$40, %rsp
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_deleted
	.def	hrdbfw_app_deleted;	.scl	2;	.type	32;	.endef
hrdbfw_app_deleted:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.L2878
	movq	24(%rax), %rdx
	movl	16(%rax), %r8d
	xorl	%ecx, %ecx
	cmpq	%rdx, %r8
	jb	.L2871
	movzwl	34(%rax), %ecx
	subq	$1, %rdx
	imulq	%rcx, %rdx
	movzwl	32(%rax), %ecx
	addq	(%rax), %rdx
	cmpb	$42, (%rdx,%rcx)
	sete	%cl
	movzbl	%cl, %ecx
.L2871:
	movq	%rcx, %rax
	ret
.L2878:
	subq	$40, %rsp
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_get
	.def	hrdbfw_app_get;	.scl	2;	.type	32;	.endef
hrdbfw_app_get:
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$32, %rsp
	call	hrdbfw_app_get_ord
	addq	$32, %rsp
	movq	%rbx, %rax
	popq	%rbx
	ret
	.p2align 4
	.globl	hrdbfw_app_get_name
	.def	hrdbfw_app_get_name;	.scl	2;	.type	32;	.endef
hrdbfw_app_get_name:
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	movq	%rcx, %rsi
	pushq	%rbx
	movq	%rdx, %rbx
	leaq	hrdbf_wa_tab(%rip), %rdx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33880, %rax, %rax
	leaq	(%rdx,%rax), %rcx
	cmpb	$0, 40(%rcx)
	je	.L2882
	movzwl	36(%rcx), %ebp
	testw	%bp, %bp
	je	.L2884
	movq	%r9, %r12
	leaq	64(%rdx,%rax), %r10
	xorl	%edi, %edi
	.p2align 4
	.p2align 3
.L2894:
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L2885:
	cmpb	$0, (%r10,%rax)
	je	.L2904
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L2885
	cmpq	$11, %r8
	je	.L2903
.L2886:
	addl	$1, %edi
	addq	$16, %r10
	cmpl	%ebp, %edi
	jne	.L2894
.L2884:
	movq	%r8, %rdx
	movq	%rbx, %rcx
	call	hrdbfw_app_field_missing
	.p2align 4,,10
	.p2align 3
.L2904:
	cmpq	%rax, %r8
	jne	.L2886
	testq	%r8, %r8
	je	.L2889
.L2903:
	xorl	%ecx, %ecx
	jmp	.L2893
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L2905:
	addq	$1, %rcx
	cmpq	%rcx, %r8
	je	.L2889
.L2893:
	movzbl	(%rbx,%rcx), %eax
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
	je	.L2905
	cmpq	%rcx, %r8
	jne	.L2886
.L2889:
	leal	1(%rdi), %edx
	movq	%r12, %r8
	movq	%rsi, %rcx
	call	hrdbfw_app_get_ord
	addq	$32, %rsp
	movq	%rsi, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
.L2882:
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC119:
	.ascii "hbc: DBF field write requires a readonly=.F. open\12\0"
	.align 8
.LC120:
	.ascii "hbc: DBF field ordinal outside the open area\12\0"
	.align 8
.LC121:
	.ascii "hbc: DBF field write type mismatch\12\0"
	.align 8
.LC122:
	.ascii "hbc: DBF field write encoding rejected\12\0"
	.align 8
.LC123:
	.ascii "hbc: DBF field write commit failed\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_fieldput
	.def	hrdbfw_app_fieldput;	.scl	2;	.type	32;	.endef
hrdbfw_app_fieldput:
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	leaq	hrdbf_wa_tab(%rip), %rsi
	pushq	%rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$33880, %rbp, %rax
	leaq	(%rsi,%rax), %rdi
	cmpb	$0, 40(%rdi)
	je	.L2994
	movl	32992(%rdi), %r9d
	testl	%r9d, %r9d
	je	.L2995
	movq	%rcx, %rbx
	testq	%rcx, %rcx
	jle	.L2909
	movq	%rdx, %rcx
	movzwl	36(%rdi), %edx
	cmpq	%rbx, %rdx
	jl	.L2909
	movq	24(%rdi), %r10
	leaq	3(%rbx), %rdx
	movzwl	34(%rdi), %r11d
	leaq	-1(%rbx), %r9
	salq	$4, %rdx
	addq	%rax, %rdx
	leaq	-1(%r10), %rax
	imulq	%r11, %rax
	addq	%rsi, %rdx
	movzwl	32(%rdi), %r11d
	movzbl	11(%rdx), %r12d
	addq	%r11, %rax
	movzbl	%cl, %r11d
	addq	32960(%rdi), %rax
	cmpb	$76, %r12b
	je	.L2911
	ja	.L2912
	cmpb	$67, %r12b
	je	.L2913
	cmpb	$68, %r12b
	jne	.L2915
	cmpl	$11, %r11d
	je	.L2996
	cmpl	$1, %r11d
	jne	.L2915
	imulq	$33880, %rbp, %rcx
	leaq	4(%r9), %rdx
	salq	$4, %rdx
	addq	%rcx, %rdx
	addq	%rsi, %rdx
	movzbl	12(%rdx), %ecx
	movzwl	14(%rdx), %r8d
	testl	%ecx, %ecx
	je	.L2924
	subl	$1, %ecx
	leaq	(%rax,%r8), %rdx
	leaq	1(%rax,%r8), %rax
	addq	%rcx, %rax
	movq	%rax, %rcx
	subq	%rdx, %rcx
	andl	$1, %ecx
	je	.L2937
	movb	$32, (%rdx)
	addq	$1, %rdx
	cmpq	%rax, %rdx
	je	.L2920
	.p2align 4
	.p2align 4
	.p2align 3
.L2937:
	movb	$32, (%rdx)
	addq	$2, %rdx
	movb	$32, -1(%rdx)
	cmpq	%rax, %rdx
	jne	.L2937
	.p2align 4
	.p2align 3
.L2920:
	imulq	$33880, %rbp, %rbp
	movq	24(%rsi,%rbp), %r10
	jmp	.L2924
	.p2align 4,,10
	.p2align 3
.L2912:
	cmpb	$78, %r12b
	jne	.L2915
	cmpl	$12, %r11d
	je	.L2997
	testl	%r11d, %r11d
	je	.L2946
	cmpl	$9, %r11d
	je	.L2946
	cmpl	$5, %r11d
	je	.L2998
	cmpl	$1, %r11d
	jne	.L2915
	imulq	$33880, %rbp, %rcx
	leaq	4(%r9), %rdx
	salq	$4, %rdx
	addq	%rcx, %rdx
	addq	%rsi, %rdx
	movzbl	12(%rdx), %ecx
	movzwl	14(%rdx), %r8d
	testl	%ecx, %ecx
	je	.L2924
	subl	$1, %ecx
	leaq	(%rax,%r8), %rdx
	leaq	1(%rax,%r8), %rax
	addq	%rcx, %rax
	movq	%rax, %rcx
	subq	%rdx, %rcx
	andl	$1, %ecx
	je	.L2935
	movb	$32, (%rdx)
	addq	$1, %rdx
	cmpq	%rax, %rdx
	je	.L2920
	.p2align 5
	.p2align 4
	.p2align 3
.L2935:
	movb	$32, (%rdx)
	addq	$2, %rdx
	movb	$32, -1(%rdx)
	cmpq	%rax, %rdx
	je	.L2920
	movb	$32, (%rdx)
	addq	$2, %rdx
	movb	$32, -1(%rdx)
	cmpq	%rax, %rdx
	jne	.L2935
	jmp	.L2920
	.p2align 4,,10
	.p2align 3
.L2911:
	cmpl	$3, %r11d
	je	.L2999
	cmpl	$1, %r11d
	jne	.L2915
	movzbl	12(%rdx), %ecx
	movzwl	14(%rdx), %r8d
	testl	%ecx, %ecx
	je	.L2924
	subl	$1, %ecx
	leaq	(%rax,%r8), %rdx
	leaq	1(%rax,%r8), %rax
	addq	%rcx, %rax
	movq	%rax, %rcx
	subq	%rdx, %rcx
	andl	$1, %ecx
	je	.L2940
	movb	$32, (%rdx)
	addq	$1, %rdx
	cmpq	%rax, %rdx
	je	.L2920
	.p2align 4
	.p2align 4
	.p2align 3
.L2940:
	movb	$32, (%rdx)
	addq	$2, %rdx
	movb	$32, -1(%rdx)
	cmpq	%rax, %rdx
	jne	.L2940
	jmp	.L2920
	.p2align 4,,10
	.p2align 3
.L2913:
	leal	-2(%r11), %ecx
	andl	$-3, %ecx
	je	.L3000
	cmpl	$1, %r11d
	jne	.L2915
	movzbl	12(%rdx), %ecx
	movzwl	14(%rdx), %r8d
	testl	%ecx, %ecx
	je	.L2924
	subl	$1, %ecx
	leaq	(%rax,%r8), %rdx
	leaq	1(%rax,%r8), %rax
	addq	%rcx, %rax
	movq	%rax, %rcx
	subq	%rdx, %rcx
	andl	$1, %ecx
	je	.L2925
	movb	$32, (%rdx)
	addq	$1, %rdx
	cmpq	%rax, %rdx
	je	.L2920
	.p2align 4
	.p2align 4
	.p2align 3
.L2925:
	movb	$32, (%rdx)
	addq	$2, %rdx
	movb	$32, -1(%rdx)
	cmpq	%rax, %rdx
	jne	.L2925
	jmp	.L2920
	.p2align 4,,10
	.p2align 3
.L2999:
	cmpq	$1, %r8
	movzwl	14(%rdx), %ecx
	sbbl	%edx, %edx
	andl	$-14, %edx
	addl	$84, %edx
	movb	%dl, (%rax,%rcx)
	movq	24(%rdi), %r10
	.p2align 4
	.p2align 3
.L2924:
	movq	%r10, %rdx
	movq	%rdi, %rcx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.L3001
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33880, %rax, %rax
	addq	%rsi, %rax
	cmpq	$0, 33168(%rax)
	je	.L2906
	movzwl	33198(%rax), %eax
	addq	$1, %rax
	cmpq	%rbx, %rax
	je	.L3002
.L2906:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L3000:
	movzwl	14(%rdx), %ecx
	movzbl	12(%rdx), %edx
	addq	%rax, %rcx
	movq	-8(%r8), %rax
	cmpq	%rax, %rdx
	cmovbe	%rdx, %rax
	testq	%rax, %rax
	je	.L2918
	movq	%rcx, %r10
	leaq	(%r8,%rax), %r11
	subq	%r8, %r10
	.p2align 5
	.p2align 4
	.p2align 3
.L2919:
	movzbl	(%r8), %edx
	movb	%dl, (%r10,%r8)
	addq	$1, %r8
	cmpq	%r11, %r8
	jne	.L2919
	imulq	$33880, %rbp, %r8
	leaq	4(%r9), %rdx
	salq	$4, %rdx
	addq	%r8, %rdx
	movzbl	12(%rsi,%rdx), %edx
.L2918:
	cmpq	%rdx, %rax
	jnb	.L2920
	imulq	$33880, %rbp, %r8
	leaq	4(%r9), %rdx
	salq	$4, %rdx
	addq	%r8, %rdx
	addq	%rsi, %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.L2921:
	movb	$32, (%rcx,%rax)
	movzbl	12(%rdx), %r8d
	addq	$1, %rax
	cmpq	%r8, %rax
	jb	.L2921
	jmp	.L2920
	.p2align 4,,10
	.p2align 3
.L2997:
	movzbl	%ch, %ecx
	movl	%ecx, %r9d
	movq	%rax, %rcx
	call	hrdbf_write_number_scaled.part.0
.L2928:
	cmpl	$3, %eax
	je	.L2915
	testl	%eax, %eax
	je	.L2920
	leaq	.LC122(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L2996:
	movq	%rax, %rcx
	call	hrdbf_write_date
	jmp	.L2928
	.p2align 4,,10
	.p2align 3
.L3002:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	jmp	hrdbf_app_rebuild_index
	.p2align 4,,10
	.p2align 3
.L2946:
	xorl	%r9d, %r9d
	movq	%rax, %rcx
	call	hrdbf_write_number_scaled.part.0
	jmp	.L2928
	.p2align 4,,10
	.p2align 3
.L2998:
	testq	%rcx, %rcx
	jns	.L2932
	movq	(%r8), %r8
.L2932:
	movq	%r8, %xmm2
	movq	%rax, %rcx
	call	hrdbf_write_number_double.part.0
	jmp	.L2928
.L2915:
	leaq	.LC121(%rip), %rcx
	call	hrdbf_app_fail
.L2909:
	leaq	.LC120(%rip), %rcx
	call	hrdbf_app_fail
.L3001:
	leaq	.LC123(%rip), %rcx
	call	hrdbf_app_fail
.L2994:
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
.L2995:
	leaq	.LC119(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC124:
	.ascii "hbc: DBF delete/recall requires a readonly=.F. open\12\0"
	.align 8
.LC125:
	.ascii "hbc: DBF delete commit failed\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_delete
	.def	hrdbfw_app_delete;	.scl	2;	.type	32;	.endef
hrdbfw_app_delete:
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rcx
	imulq	$33880, %rax, %rax
	addq	%rax, %rcx
	cmpb	$0, 40(%rcx)
	je	.L3011
	movl	32992(%rcx), %eax
	testl	%eax, %eax
	je	.L3012
	movq	24(%rcx), %rax
	movl	16(%rcx), %edx
	cmpq	%rax, %rdx
	jnb	.L3013
.L3003:
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L3013:
	movzwl	34(%rcx), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rcx), %edx
	addq	32960(%rcx), %rax
	movb	$42, (%rax,%rdx)
	movq	24(%rcx), %rdx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	je	.L3003
	leaq	.LC125(%rip), %rcx
	call	hrdbf_app_fail
.L3012:
	leaq	.LC124(%rip), %rcx
	call	hrdbf_app_fail
.L3011:
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC126:
	.ascii "hbc: DBF recall commit failed\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_recall
	.def	hrdbfw_app_recall;	.scl	2;	.type	32;	.endef
hrdbfw_app_recall:
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rcx
	imulq	$33880, %rax, %rax
	addq	%rax, %rcx
	cmpb	$0, 40(%rcx)
	je	.L3022
	movl	32992(%rcx), %eax
	testl	%eax, %eax
	je	.L3023
	movq	24(%rcx), %rax
	movl	16(%rcx), %edx
	cmpq	%rax, %rdx
	jnb	.L3024
.L3014:
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L3024:
	movzwl	34(%rcx), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rcx), %edx
	addq	32960(%rcx), %rax
	movb	$32, (%rax,%rdx)
	movq	24(%rcx), %rdx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	je	.L3014
	leaq	.LC126(%rip), %rcx
	call	hrdbf_app_fail
.L3023:
	leaq	.LC124(%rip), %rcx
	call	hrdbf_app_fail
.L3022:
	leaq	.LC22(%rip), %rcx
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
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	movq	%rcx, %rsi
	leaq	hrdbf_wa_tab(%rip), %rcx
	pushq	%rbx
	movq	%rdx, %rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33880, %rax, %rax
	leaq	(%rcx,%rax), %rdx
	cmpb	$0, 40(%rdx)
	je	.L3049
	movl	32992(%rdx), %r10d
	testl	%r10d, %r10d
	je	.L3028
	movzwl	36(%rdx), %ebp
	testw	%bp, %bp
	je	.L3030
	movq	%r8, %rdi
	movq	%r9, %r12
	leaq	64(%rcx,%rax), %r10
	xorl	%r8d, %r8d
	.p2align 4
	.p2align 3
.L3040:
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L3031:
	cmpb	$0, (%r10,%rax)
	je	.L3050
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L3031
	cmpq	$11, %rbx
	je	.L3048
.L3032:
	addl	$1, %r8d
	addq	$16, %r10
	cmpl	%r8d, %ebp
	jne	.L3040
.L3030:
	movq	%rbx, %rdx
	movq	%rsi, %rcx
	call	hrdbfw_app_field_missing
	.p2align 4,,10
	.p2align 3
.L3050:
	cmpq	%rax, %rbx
	jne	.L3032
	testq	%rbx, %rbx
	je	.L3035
.L3048:
	xorl	%ecx, %ecx
	jmp	.L3039
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L3051:
	addq	$1, %rcx
	cmpq	%rcx, %rbx
	je	.L3035
.L3039:
	movzbl	(%rsi,%rcx), %eax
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
	je	.L3051
	cmpq	%rcx, %rbx
	jne	.L3032
.L3035:
	addq	$32, %rsp
	leal	1(%r8), %ecx
	movq	%rdi, %rdx
	movq	%r12, %r8
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	jmp	hrdbfw_app_fieldput
.L3028:
	leaq	.LC119(%rip), %rcx
	call	hrdbf_app_fail
.L3049:
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.LC127:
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
	imulq	$33880, %rcx, %rcx
	addq	%rbx, %rcx
	cmpb	$0, 40(%rcx)
	je	.L3058
	movl	32992(%rcx), %eax
	testl	%eax, %eax
	je	.L3059
	cmpq	$0, 33000(%rcx)
	je	.L3056
	leaq	44(%rsp), %rdx
	call	hrdbf_file_append.part.0
	testl	%eax, %eax
	jne	.L3056
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33880, %rax, %rax
	movl	$0, 33256(%rbx,%rax)
	call	hrdbf_app_rebuild_index
	movl	44(%rsp), %eax
	addq	$48, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.L3056:
	leaq	.LC127(%rip), %rcx
	call	hrdbf_app_fail
.L3058:
	leaq	.LC22(%rip), %rcx
	call	hrdbf_app_fail
.L3059:
	leaq	.LC119(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC128:
	.ascii "hbc: DBF scalar render rejected\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_render
	.def	hrdbfw_app_render;	.scl	2;	.type	32;	.endef
hrdbfw_app_render:
	pushq	%rbp
	movq	%rdx, %rax
	movq	%r8, %rdx
	movl	$256, %r8d
	movq	%rsp, %rbp
	andq	$-16, %rsp
	subq	$64, %rsp
	movq	%rcx, 32(%rsp)
	leaq	56(%rsp), %r9
	leaq	32(%rsp), %rcx
	movq	$0, 56(%rsp)
	movq	%rax, 40(%rsp)
	call	hrv_render
	testl	%eax, %eax
	jne	.L3063
	movq	56(%rsp), %rax
	leave
	ret
.L3063:
	leaq	.LC128(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC129:
	.ascii "hbc: DBF scalar cannot enter I64 operation\12\0"
	.align 8
.LC130:
	.ascii "hbc: DBF decimal numeric cannot enter I64 operation\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_integer
	.def	hrdbfw_app_integer;	.scl	2;	.type	32;	.endef
hrdbfw_app_integer:
	pushq	%rbp
	movq	%rcx, %r11
	movq	%rsp, %rbp
	pushq	%rsi
	movzbl	%cl, %esi
	pushq	%rbx
	movq	%rdx, %rbx
	andq	$-16, %rsp
	subq	$48, %rsp
	movq	%rcx, 32(%rsp)
	leaq	32(%rsp), %rcx
	movq	%rdx, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L3069
	cmpl	$12, %esi
	je	.L3076
	testl	%esi, %esi
	je	.L3072
	cmpl	$9, %esi
	je	.L3072
.L3069:
	leaq	.LC129(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L3076:
	testl	$65280, %r11d
	jne	.L3077
.L3072:
	leaq	-16(%rbp), %rsp
	movq	%rbx, %rax
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L3077:
	leaq	.LC130(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC131:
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
	jne	.L3081
	movslq	76(%rsp), %rax
	leave
	ret
.L3081:
	leaq	.LC131(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC132:
	.ascii "hbc: DBF invalid Date comparison\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_compare
	.def	hrdbfw_app_compare;	.scl	2;	.type	32;	.endef
hrdbfw_app_compare:
	pushq	%rbp
	movq	%r8, %r11
	movq	%rsp, %rbp
	pushq	%rdi
	pushq	%rsi
	movq	%rdx, %rsi
	pushq	%rbx
	movq	%r9, %rbx
	andq	$-16, %rsp
	subq	$80, %rsp
	movq	%rcx, 48(%rsp)
	movq	%rdx, 56(%rsp)
	cmpb	$11, %cl
	jne	.L3083
	cmpb	$11, %r8b
	je	.L3090
.L3083:
	movq	%r11, 32(%rsp)
	leaq	32(%rsp), %rdx
	leaq	48(%rsp), %rcx
	movq	%rbx, 40(%rsp)
	leaq	72(%rsp), %r8
	call	hrv_compare
	testl	%eax, %eax
	jne	.L3091
	movq	72(%rsp), %rax
.L3082:
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L3090:
	leaq	48(%rsp), %rdi
	movq	%rdi, %rcx
	call	hrv_validate
	testl	%eax, %eax
	jne	.L3085
	movq	%r11, 48(%rsp)
	movq	%rdi, %rcx
	movq	%rbx, 56(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L3085
	movq	$-1, %rax
	cmpq	%rbx, %rsi
	jb	.L3082
	xorl	%eax, %eax
	cmpq	%rsi, %rbx
	setb	%al
	jmp	.L3082
.L3091:
	leaq	.LC131(%rip), %rcx
	call	hrdbf_app_fail
.L3085:
	leaq	.LC132(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC133:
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
	jne	.L3093
	movq	-8(%rdx), %rdx
	testq	%rdx, %rdx
	je	.L3103
	movabsq	$-4294977025, %rcx
	addq	%r11, %rdx
	jmp	.L3095
	.p2align 4,,10
	.p2align 3
.L3113:
	btq	%rax, %rcx
	jc	.L3107
	addq	$1, %r11
	cmpq	%r11, %rdx
	je	.L3103
.L3095:
	movzbl	(%r11), %eax
	cmpb	$32, %al
	jbe	.L3113
.L3107:
	xorl	%eax, %eax
.L3092:
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
	.p2align 3
.L3093:
	cmpl	$8, %ebx
	je	.L3114
	cmpl	$5, %ebx
	je	.L3115
	cmpl	$7, %ebx
	je	.L3107
	movq	%rcx, 32(%rsp)
	leaq	32(%rsp), %rcx
	movq	%rdx, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.L3100
	cmpl	$12, %ebx
	ja	.L3100
	movl	$1, %eax
	movl	%ebx, %ecx
	salq	%cl, %rax
	testl	$6665, %eax
	jne	.L3101
	movl	$1, %eax
	cmpl	$1, %ebx
	je	.L3092
.L3100:
	leaq	.LC133(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.L3103:
	movq	-8(%rbp), %rbx
	movl	$1, %eax
	leave
	ret
	.p2align 4,,10
	.p2align 3
.L3114:
	movl	$1, %eax
	testq	%rdx, %rdx
	je	.L3092
	xorl	%eax, %eax
	cmpq	$0, -8(%rdx)
	sete	%al
	jmp	.L3092
	.p2align 4,,10
	.p2align 3
.L3115:
	testq	%rcx, %rcx
	js	.L3116
.L3099:
	movq	%r11, %xmm1
	pxor	%xmm0, %xmm0
	xorl	%eax, %eax
	movl	$0, %edx
	ucomisd	%xmm0, %xmm1
	setnp	%al
	cmovne	%rdx, %rax
	jmp	.L3092
.L3101:
	xorl	%eax, %eax
	testq	%r11, %r11
	sete	%al
	jmp	.L3092
.L3116:
	movq	(%rdx), %r11
	jmp	.L3099
	.section .rdata,"dr"
	.align 8
.LC134:
	.ascii "hbc: DBF arithmetic division by zero\12\0"
	.align 8
.LC135:
	.ascii "hbc: DBF arithmetic on a NIL or non-numeric operand\12\0"
.LC136:
	.ascii "hbc: DBF arithmetic rejected\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_arith
	.def	hrdbfw_app_arith;	.scl	2;	.type	32;	.endef
hrdbfw_app_arith:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	movq	%rcx, %rbx
	movq	%rdx, %rcx
	andq	$-16, %rsp
	subq	$80, %rsp
	movq	56(%rbp), %rdx
	movq	48(%rbp), %rax
	movq	%r8, 48(%rsp)
	leaq	32(%rsp), %r8
	movq	%r9, 56(%rsp)
	leaq	64(%rsp), %r9
	movq	%rdx, 40(%rsp)
	leaq	48(%rsp), %rdx
	movq	%rax, 32(%rsp)
	call	hrv_arith
	cmpl	$5, %eax
	je	.L3122
	cmpl	$1, %eax
	je	.L3123
	testl	%eax, %eax
	jne	.L3124
	movdqa	64(%rsp), %xmm0
	movq	%rbx, %rax
	movups	%xmm0, (%rbx)
	movq	-8(%rbp), %rbx
	leave
	ret
.L3122:
	leaq	.LC134(%rip), %rcx
	call	hrdbf_app_fail
.L3124:
	leaq	.LC136(%rip), %rcx
	call	hrdbf_app_fail
.L3123:
	leaq	.LC135(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.LC137:
	.ascii "hbc: DBF-active dynamic scalar consumer is outside the admitted subset\12\0"
	.text
	.p2align 4
	.globl	hrdbfw_app_unsupported
	.def	hrdbfw_app_unsupported;	.scl	2;	.type	32;	.endef
hrdbfw_app_unsupported:
	subq	$40, %rsp
	leaq	.LC137(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_fieldpos
	.def	hrdbfw_app_fieldpos;	.scl	2;	.type	32;	.endef
hrdbfw_app_fieldpos:
	movl	hrdbf_wa_cur(%rip), %eax
	pushq	%rbp
	pushq	%rdi
	movq	%rdx, %rdi
	leaq	hrdbf_wa_tab(%rip), %rdx
	imulq	$33880, %rax, %rax
	pushq	%rsi
	movq	%rcx, %rsi
	pushq	%rbx
	leaq	(%rdx,%rax), %rcx
	cmpb	$0, 40(%rcx)
	je	.L3140
	movzwl	36(%rcx), %ebp
	testw	%bp, %bp
	je	.L3141
	leaq	64(%rdx,%rax), %r9
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L3139:
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.L3129:
	cmpb	$0, (%r9,%rax)
	je	.L3145
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.L3129
	cmpq	$11, %rdi
	je	.L3133
.L3132:
	addl	$1, %ebx
	addq	$16, %r9
	cmpl	%ebx, %ebp
	jne	.L3139
.L3141:
	xorl	%eax, %eax
.L3127:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.L3145:
	cmpq	%rax, %rdi
	jne	.L3132
	testq	%rdi, %rdi
	je	.L3135
.L3133:
	xorl	%r8d, %r8d
	jmp	.L3134
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L3138:
	addq	$1, %r8
	cmpq	%rax, %r8
	je	.L3135
.L3134:
	movzbl	(%r9,%r8), %edx
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r10b
	cmovb	%ecx, %edx
	movzbl	(%rsi,%r8), %ecx
	leal	-97(%rcx), %r11d
	leal	-32(%rcx), %r10d
	cmpb	$26, %r11b
	cmovb	%r10d, %ecx
	cmpb	%dl, %cl
	je	.L3138
	cmpq	%rax, %r8
	jne	.L3132
.L3135:
	leal	1(%rbx), %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
.L3140:
	movq	$-1, %rax
	jmp	.L3127
	.section .rdata,"dr"
	.align 8
CSWTCH.578:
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
.lcomm hrdbf_app_set_del,4,4
.lcomm hrdbf_app_stage_set,4,4
.lcomm hrdbf_app_stage_len,8,8
.lcomm hrdbf_app_stage,64,32
.lcomm hrdbf_wa_cur,4,4
.lcomm hrdbf_wa_tab,271040,32
.lcomm fsink_len,4,4
.lcomm fsink,160,32
.lcomm hrdbf_open_tmp,32960,32
	.align 8
.LC0:
	.long	0
	.long	1076101120
	.align 8
.LC116:
	.long	-798530048
	.long	1138748221
	.align 8
.LC117:
	.long	-798530048
	.long	-1008735427
	.align 8
.LC118:
	.long	0
	.long	1071644672
