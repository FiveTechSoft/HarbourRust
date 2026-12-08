	.text
	.p2align 4
hrdbfw_local_dset:
	leaq	32778(%rcx), %rax
	addq	$32937, %rcx
	cmpq	%rcx, %rax
	jb	.Lhrdbfw_2
	jmp	.Lhrdbfw_3
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_4:
	movb	%r8b, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rcx, %rax
	jnb	.Lhrdbfw_3
.Lhrdbfw_2:
	movzbl	(%rdx), %r8d
	testb	%r8b, %r8b
	jne	.Lhrdbfw_4
.Lhrdbfw_3:
	movb	$0, (%rax)
	ret
	.p2align 4
hrdbfw_local_dcat:
	leaq	32778(%rcx), %rax
	addq	$32937, %rcx
	cmpq	%rcx, %rax
	jb	.Lhrdbfw_8
	jmp	.Lhrdbfw_9
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_11:
	addq	$1, %rax
	cmpq	%rcx, %rax
	jnb	.Lhrdbfw_9
.Lhrdbfw_8:
	cmpb	$0, (%rax)
	jne	.Lhrdbfw_11
	jmp	.Lhrdbfw_18
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_13:
	movb	%r8b, (%rax)
	addq	$1, %rdx
	addq	$1, %rax
.Lhrdbfw_18:
	cmpq	%rcx, %rax
	jnb	.Lhrdbfw_9
	movzbl	(%rdx), %r8d
	testb	%r8b, %r8b
	jne	.Lhrdbfw_13
.Lhrdbfw_9:
	movb	$0, (%rax)
	ret
	.p2align 4
hrv_to_double:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	movq	(%rcx), %rbx
	movq	8(%rcx), %r9
	movl	%ebx, %ecx
	andq	$-16, %rsp
	andl	$255, %ecx
	je	.Lhrdbfw_31
	cmpl	$9, %ecx
	je	.Lhrdbfw_31
	cmpl	$12, %ecx
	je	.Lhrdbfw_42
	movl	$1, %r10d
	cmpl	$5, %ecx
	je	.Lhrdbfw_43
	movq	-8(%rbp), %rbx
	movl	%r10d, %eax
	leave
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_31:
	pxor	%xmm0, %xmm0
	xorl	%ecx, %ecx
	cvtsi2sdq	%r9, %xmm0
.Lhrdbfw_22:
	xorl	%r10d, %r10d
	movsd	%xmm0, (%rdx)
	movq	-8(%rbp), %rbx
	movl	%ecx, (%r8)
	movl	%r10d, %eax
	leave
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_43:
	movq	%r9, %rax
	testq	%rbx, %rbx
	js	.Lhrdbfw_44
	shrq	$8, %rbx
	movl	$2, %ecx
	testl	%ebx, %ebx
	cmovne	%ebx, %ecx
.Lhrdbfw_28:
	movq	%rax, %xmm0
	jmp	.Lhrdbfw_22
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_42:
	pxor	%xmm0, %xmm0
	movzbl	%bh, %ecx
	cvtsi2sdq	%r9, %xmm0
	andb	$-1, %bh
	je	.Lhrdbfw_22
	movsd	.Lhrdbfw_C0(%rip), %xmm1
	xorl	%eax, %eax
	testb	$1, %cl
	je	.Lhrdbfw_25
	divsd	%xmm1, %xmm0
	movl	$1, %eax
	cmpl	%ecx, %eax
	je	.Lhrdbfw_22
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_25:
	addl	$2, %eax
	divsd	%xmm1, %xmm0
	divsd	%xmm1, %xmm0
	cmpl	%ecx, %eax
	jne	.Lhrdbfw_25
	jmp	.Lhrdbfw_22
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_44:
	movq	(%r9), %rax
	movzwl	8(%r9), %ecx
	jmp	.Lhrdbfw_28
	.p2align 4
hrdbfw_local_bn_shl:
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
	ja	.Lhrdbfw_45
	movl	%r11d, %esi
	movq	%rcx, %rax
	andl	$31, %esi
	jne	.Lhrdbfw_48
.Lhrdbfw_55:
	cmpl	$31, %r11d
	jbe	.Lhrdbfw_45
	movl	288(%rax), %edx
	leal	-1(%rdx), %ecx
	leal	(%rbx,%rdx), %r10d
	testl	%edx, %edx
	je	.Lhrdbfw_54
.Lhrdbfw_60:
	movl	%ecx, %edx
	addl	%ebx, %ecx
	leaq	(%rax,%rdx,4), %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_58:
	movl	(%rdx), %r9d
	movl	%ecx, %r8d
	subl	$1, %ecx
	movl	%r9d, (%rax,%r8,4)
	movq	%rdx, %r8
	subq	$4, %rdx
	cmpq	%rax, %r8
	jne	.Lhrdbfw_58
.Lhrdbfw_54:
	leal	-1(%rbx), %edx
	movl	$0, (%rax)
	movl	%edx, %ecx
	movl	$1, %edx
	andl	$1, %ecx
	cmpl	%ebx, %edx
	jnb	.Lhrdbfw_78
	testl	%ecx, %ecx
	je	.Lhrdbfw_59
	movl	$2, %edx
	movl	$0, 4(%rax)
	cmpl	%ebx, %edx
	jnb	.Lhrdbfw_78
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_59:
	movl	$0, (%rax,%rdx,4)
	movl	$0, 4(%rax,%rdx,4)
	addq	$2, %rdx
	cmpl	%ebx, %edx
	jb	.Lhrdbfw_59
.Lhrdbfw_78:
	movl	%r10d, 288(%rax)
.Lhrdbfw_45:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_48:
	testl	%ebp, %ebp
	je	.Lhrdbfw_51
	movl	$32, %edi
	movl	%ebp, %r13d
	movq	%rcx, %rdx
	xorl	%r10d, %r10d
	subl	%esi, %edi
	leaq	(%rcx,%r13,4), %r12
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbfw_52:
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
	jne	.Lhrdbfw_52
	testl	%r10d, %r10d
	je	.Lhrdbfw_55
	addl	$1, %ebp
	movl	%ebp, 288(%rax)
	movl	%r10d, (%rax,%r13,4)
	cmpl	$31, %r11d
	jbe	.Lhrdbfw_45
	movl	288(%rax), %r10d
	leal	-1(%r10), %ecx
	addl	%ebx, %r10d
	jmp	.Lhrdbfw_60
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_51:
	cmpl	$31, %r11d
	jbe	.Lhrdbfw_45
	movl	%ebx, %r10d
	jmp	.Lhrdbfw_54
	.p2align 4
hrdbfw_device_eq:
	testq	%rdx, %rdx
	je	.Lhrdbfw_93
	xorl	%r9d, %r9d
	movzbl	(%r8,%r9), %r10d
	testb	%r10b, %r10b
	je	.Lhrdbfw_100
	pushq	%rbx
	jmp	.Lhrdbfw_86
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_102:
	addq	$1, %r9
	cmpq	%r9, %rdx
	je	.Lhrdbfw_85
	movzbl	(%r8,%r9), %r10d
	testb	%r10b, %r10b
	je	.Lhrdbfw_101
.Lhrdbfw_86:
	movzwl	(%rcx,%r9,2), %eax
	leal	-97(%rax), %ebx
	leal	-32(%rax), %r11d
	cmpl	$26, %ebx
	cmovb	%r11d, %eax
	cmpl	%eax, %r10d
	je	.Lhrdbfw_102
.Lhrdbfw_89:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_101:
	cmpq	%r9, %rdx
	jne	.Lhrdbfw_89
.Lhrdbfw_85:
	addq	%rdx, %r8
	xorl	%eax, %eax
	popq	%rbx
	cmpb	$0, (%r8)
	sete	%al
	ret
.Lhrdbfw_100:
	cmpq	%r9, %rdx
	je	.Lhrdbfw_103
	xorl	%eax, %eax
	ret
.Lhrdbfw_103:
	addq	%rdx, %r8
.Lhrdbfw_93:
	xorl	%eax, %eax
	cmpb	$0, (%r8)
	sete	%al
	ret
	.p2align 4
hrdbfw_local_fset:
	leaq	hrdbfw_local_fsink(%rip), %r9
	movq	%r9, %rax
	leaq	159(%r9), %r8
	jmp	.Lhrdbfw_105
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_107:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_106
.Lhrdbfw_105:
	movzbl	(%rcx), %edx
	testb	%dl, %dl
	jne	.Lhrdbfw_107
.Lhrdbfw_106:
	movb	$0, (%rax)
	subq	%r9, %rax
	movl	%eax, hrdbfw_local_fsink_len(%rip)
	ret
	.p2align 4
hrdbfw_local_fcat:
	movl	hrdbfw_local_fsink_len(%rip), %eax
	leaq	hrdbfw_local_fsink(%rip), %r9
	leaq	159(%r9), %r8
	addq	%r9, %rax
	cmpq	%r8, %rax
	jb	.Lhrdbfw_109
	jmp	.Lhrdbfw_110
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_111:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_110
.Lhrdbfw_109:
	movzbl	(%rcx), %edx
	testb	%dl, %dl
	jne	.Lhrdbfw_111
.Lhrdbfw_110:
	movb	$0, (%rax)
	subq	%r9, %rax
	movl	%eax, hrdbfw_local_fsink_len(%rip)
	ret
	.p2align 4
hrdbfw_local_nxvisit:
	cmpl	$64, %r8d
	je	.Lhrdbfw_156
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
	je	.Lhrdbfw_117
	testl	$1023, %edx
	jne	.Lhrdbfw_117
	movq	(%rcx), %r9
	movl	%edx, %edi
	movq	%rcx, %rsi
	movq	8(%r9), %rax
	subq	$1024, %rax
	cmpq	%rdi, %rax
	jb	.Lhrdbfw_117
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
	jne	.Lhrdbfw_117
	movq	(%r9), %rbp
	orl	%edx, %ecx
	movb	%cl, (%rax)
	movzwl	32(%rsi), %eax
	addq	%rbp, %rdi
	movzwl	(%rdi), %r12d
	cmpw	%r12w, %ax
	jb	.Lhrdbfw_117
	testw	%r12w, %r12w
	jne	.Lhrdbfw_139
	testl	%r8d, %r8d
	je	.Lhrdbfw_139
	.p2align 4
	.p2align 3
.Lhrdbfw_117:
	movl	$1, %eax
.Lhrdbfw_113:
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
.Lhrdbfw_139:
	leal	4(%rax,%rax), %r14d
	xorl	%r13d, %r13d
.Lhrdbfw_122:
	movzwl	%r13w, %eax
	leal	2(%rax,%rax), %eax
	cltq
	movzwl	(%rdi,%rax), %r10d
	movq	%r10, %rax
	cmpl	%r14d, %r10d
	jl	.Lhrdbfw_117
	movzwl	34(%rsi), %edx
	addq	%rdx, %rax
	movq	%rdx, %r9
	cmpq	$1024, %rax
	ja	.Lhrdbfw_117
	testw	%r13w, %r13w
	je	.Lhrdbfw_119
	movzwl	%r13w, %edx
	movq	%rdi, %rax
	leal	(%r10,%r9), %r15d
	leaq	(%rdi,%rdx,2), %r11
	.p2align 4
	.p2align 3
.Lhrdbfw_121:
	movzwl	2(%rax), %edx
	leal	(%rdx,%r9), %ecx
	cmpl	%ecx, %r10d
	jge	.Lhrdbfw_120
	cmpl	%r15d, %edx
	jl	.Lhrdbfw_117
.Lhrdbfw_120:
	addq	$2, %rax
	cmpq	%rax, %r11
	jne	.Lhrdbfw_121
.Lhrdbfw_119:
	addl	$1, %r13d
	cmpw	%r13w, %r12w
	jnb	.Lhrdbfw_122
	movzwl	2(%rdi), %eax
	movl	(%rdi,%rax), %r15d
	testl	%r15d, %r15d
	jne	.Lhrdbfw_123
	movl	40(%rsi), %eax
	testl	%eax, %eax
	js	.Lhrdbfw_162
	cmpl	%r8d, %eax
	jne	.Lhrdbfw_117
.Lhrdbfw_123:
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
.Lhrdbfw_125:
	movzwl	2(%r13), %r9d
	movl	(%rdi,%r9), %edx
	movq	%r9, %r14
	testl	%edx, %edx
	setne	%al
	cmpb	47(%rsp), %al
	jne	.Lhrdbfw_117
	testl	%r15d, %r15d
	jne	.Lhrdbfw_126
.Lhrdbfw_129:
	movq	48(%rsp), %rax
	cmpq	%rax, %r13
	je	.Lhrdbfw_127
	movl	4(%rdi,%r9), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_131
	movq	8(%rsi), %rax
	movl	16(%rax), %eax
	cmpl	%r8d, %eax
	jb	.Lhrdbfw_131
	cmpl	%eax, 36(%rsi)
	jnb	.Lhrdbfw_131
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
	jne	.Lhrdbfw_131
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
	movzwl	56(%rcx,%r11), %r10d
	movzwl	32(%r11), %ecx
	addq	%r10, %rcx
	movzwl	34(%r11), %r10d
	movl	56(%rsp), %r11d
	imulq	%rdx, %r10
	addq	%rcx, %r10
	testq	%rax, %rax
	je	.Lhrdbfw_132
	xorl	%edx, %edx
	leaq	0(%rbp,%r11), %rcx
	addq	%r14, %r10
	jmp	.Lhrdbfw_133
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_164:
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.Lhrdbfw_163
.Lhrdbfw_133:
	movzbl	(%r10,%rdx), %r14d
	cmpb	%r14b, (%rcx,%rdx)
	je	.Lhrdbfw_164
.Lhrdbfw_131:
	movl	$4, %eax
	jmp	.Lhrdbfw_113
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_156:
	movl	$1, %eax
	ret
.Lhrdbfw_126:
	leal	1(%r12), %r8d
	movq	%rsi, %rcx
	movq	%r9, 56(%rsp)
	call	hrdbfw_local_nxvisit
	movq	56(%rsp), %r9
	testl	%eax, %eax
	je	.Lhrdbfw_129
	jmp	.Lhrdbfw_113
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_163:
	movl	36(%rsi), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_154
.Lhrdbfw_161:
	movq	16(%r9), %r9
.Lhrdbfw_134:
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
	jne	.Lhrdbfw_125
.Lhrdbfw_127:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_113
.Lhrdbfw_162:
	movl	%r8d, 40(%rsi)
	jmp	.Lhrdbfw_123
.Lhrdbfw_154:
	movq	16(%r9), %r9
	leal	-1(%rdx), %ecx
	addq	%rbp, %rax
	leaq	(%r9,%rcx,8), %r14
	movl	4(%r14), %r10d
	addq	%r10, %rax
	leaq	0(%rbp,%r10), %rcx
	movq	%rax, 72(%rsp)
	jmp	.Lhrdbfw_136
.Lhrdbfw_135:
	movq	72(%rsp), %rax
	addq	$1, %rcx
	cmpq	%rax, %rcx
	je	.Lhrdbfw_165
.Lhrdbfw_136:
	movq	%rcx, %rax
	subq	%r10, %rax
	movzbl	(%rax,%r11), %eax
	cmpb	%al, (%rcx)
	je	.Lhrdbfw_135
	jb	.Lhrdbfw_134
	jmp	.Lhrdbfw_117
.Lhrdbfw_132:
	movl	36(%rsi), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_161
	movq	16(%r9), %r9
	leal	-1(%rdx), %eax
	movl	(%r9,%rax,8), %eax
.Lhrdbfw_137:
	cmpl	%r8d, %eax
	jb	.Lhrdbfw_134
	jmp	.Lhrdbfw_117
.Lhrdbfw_165:
	movl	(%r14), %eax
	jmp	.Lhrdbfw_137
	.p2align 4
	.globl	hrntx_open
hrntx_open:
	movq	%rdx, %rax
	leaq	-2048(%r8), %rdx
	movq	$0, (%rcx)
	cmpq	$67106816, %rdx
	movq	$0, 8(%rcx)
	movl	$1, %edx
	movq	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	ja	.Lhrdbfw_238
	testq	%rax, %rax
	je	.Lhrdbfw_238
	testl	$1023, %r8d
	jne	.Lhrdbfw_238
	testq	%r9, %r9
	je	.Lhrdbfw_238
	cmpb	$0, 40(%r9)
	je	.Lhrdbfw_238
	cmpw	$6, (%rax)
	movl	$2, %edx
	jne	.Lhrdbfw_238
	cmpw	$0, 16(%rax)
	jne	.Lhrdbfw_238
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
.Lhrdbfw_171:
	cmpq	$11, %rdx
	ja	.Lhrdbfw_168
.Lhrdbfw_241:
	addq	$1, %rdx
	cmpq	$11, %rdx
	jbe	.Lhrdbfw_241
.Lhrdbfw_168:
	cmpb	$0, 538(%rax,%rdx)
	jne	.Lhrdbfw_204
	addq	$1, %rdx
	cmpq	$486, %rdx
	jne	.Lhrdbfw_171
	movzwl	14(%rax), %r10d
	movl	$1, %edx
	leal	-1(%r10), %ecx
	cmpw	$254, %cx
	ja	.Lhrdbfw_166
	movzwl	%r10w, %ecx
	movzwl	12(%rax), %esi
	addl	$8, %ecx
	cmpl	%ecx, %esi
	jne	.Lhrdbfw_166
	movzwl	18(%rax), %r11d
	leal	-1(%r11), %ecx
	cmpw	$509, %cx
	ja	.Lhrdbfw_166
	movl	%r11d, %ecx
	shrw $1, %cx
	cmpw	20(%rax), %cx
	jne	.Lhrdbfw_166
	movzwl	%r11w, %edi
	leal	1(%rdi), %ecx
	movslq	%ecx, %rcx
	imulq	%rsi, %rcx
	leal	4(%rdi,%rdi), %esi
	xorl	%edi, %edi
	movslq	%esi, %rsi
	addq	%rsi, %rcx
	cmpq	$1024, %rcx
	jbe	.Lhrdbfw_172
	jmp	.Lhrdbfw_166
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_173:
	addq	$1, %rdi
	cmpq	$256, %rdi
	je	.Lhrdbfw_204
.Lhrdbfw_172:
	cmpb	$0, 22(%rax,%rdi)
	jne	.Lhrdbfw_173
	testq	%rdi, %rdi
	je	.Lhrdbfw_204
	movzwl	36(%r9), %esi
	movq	%rsi, %r13
	testw	%si, %si
	je	.Lhrdbfw_204
	xorl	%edx, %edx
	movw	%r10w, 46(%rsp)
	movq	%r9, %r12
	movw	%r11w, 44(%rsp)
	movq	%rax, 24(%rbp)
	movq	%rdx, %rax
	movq	24(%rbp), %rdx
.Lhrdbfw_174:
	xorl	%r10d, %r10d
	jmp	.Lhrdbfw_183
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_242:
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
	jne	.Lhrdbfw_176
	addq	$1, %r10
	cmpq	%rdi, %r10
	jnb	.Lhrdbfw_175
	cmpq	$11, %r10
	je	.Lhrdbfw_175
.Lhrdbfw_183:
	movzbl	42(%r12,%r10), %ecx
	testb	%cl, %cl
	jne	.Lhrdbfw_242
.Lhrdbfw_176:
	cmpq	%rdi, %r10
	je	.Lhrdbfw_188
.Lhrdbfw_180:
	addq	$1, %rax
	addq	$16, %r12
	cmpq	%rsi, %rax
	jne	.Lhrdbfw_174
	.p2align 4
	.p2align 3
.Lhrdbfw_204:
	movl	$2, %edx
.Lhrdbfw_166:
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
.Lhrdbfw_238:
	movl	%edx, %eax
	ret
.Lhrdbfw_175:
	cmpq	%rdi, %r10
	jne	.Lhrdbfw_180
	cmpq	$11, %r10
	je	.Lhrdbfw_181
.Lhrdbfw_188:
	movq	%rax, %r11
	salq	$4, %r11
	addq	%r9, %r11
	cmpb	$0, 42(%r10,%r11)
	jne	.Lhrdbfw_180
.Lhrdbfw_181:
	movzwl	46(%rsp), %r10d
	movzwl	44(%rsp), %r11d
	movq	%rdx, 24(%rbp)
	movq	%rax, %rdx
	movl	%edx, %esi
	movq	24(%rbp), %rax
	cmpw	%dx, %r13w
	je	.Lhrdbfw_204
	salq	$4, %rdx
	leaq	(%r9,%rdx), %rcx
	movl	$2, %edx
	cmpb	$67, 53(%rcx)
	jne	.Lhrdbfw_166
	movzbl	54(%rcx), %ecx
	cmpw	%cx, %r10w
	jne	.Lhrdbfw_166
	movl	16(%r9), %edx
	cmpq	%rdx, 56(%rbp)
	jb	.Lhrdbfw_210
	testl	%edx, %edx
	je	.Lhrdbfw_211
	cmpq	$0, 48(%rbp)
	je	.Lhrdbfw_210
.Lhrdbfw_211:
	movq	%r8, %rcx
	addq	$7, %rdx
	shrq	$10, %rcx
	shrq	$3, %rdx
	addq	$7, %rcx
	shrq	$3, %rcx
	cmpq	$0, 64(%rbp)
	je	.Lhrdbfw_210
	addq	%rcx, %rdx
	cmpq	%rdx, 72(%rbp)
	jb	.Lhrdbfw_210
	movq	64(%rbp), %rdi
	leaq	(%rdx,%rdi), %r12
	andb	$1, %dl
	je	.Lhrdbfw_185
	movq	64(%rbp), %rdi
	movb	$0, (%rdi)
	addq	$1, %rdi
	cmpq	%r12, %rdi
	je	.Lhrdbfw_234
.Lhrdbfw_185:
	movb	$0, (%rdi)
	addq	$2, %rdi
	movb	$0, -1(%rdi)
	cmpq	%r12, %rdi
	jne	.Lhrdbfw_185
.Lhrdbfw_234:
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
	call	hrdbfw_local_nxvisit
	movl	%eax, %edx
	testl	%eax, %eax
	jne	.Lhrdbfw_186
	movq	40(%rbp), %r9
	movl	84(%rsp), %eax
	cmpl	16(%r9), %eax
	je	.Lhrdbfw_187
	movl	$4, %edx
.Lhrdbfw_186:
	xorl	%eax, %eax
	movq	%rax, (%rbx)
	movq	%rax, 8(%rbx)
	movq	%rax, 16(%rbx)
	movq	%rax, 24(%rbx)
	jmp	.Lhrdbfw_166
.Lhrdbfw_210:
	movl	$3, %edx
	jmp	.Lhrdbfw_166
.Lhrdbfw_187:
	movl	%eax, 24(%rbx)
	jmp	.Lhrdbfw_166
	.p2align 4
hrdbfw_local_nxputslot:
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
	je	.Lhrdbfw_247
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_245:
	movzbl	(%r10,%rax), %ecx
	movb	%cl, 8(%rdx,%rax)
	addq	$1, %rax
	cmpl	%r8d, %eax
	jb	.Lhrdbfw_245
.Lhrdbfw_243:
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_247:
	leal	-1(%r8), %eax
	movb	$0, 8(%rdx)
	andl	$1, %eax
	movl	%eax, %ecx
	movl	$1, %eax
	cmpl	%r8d, %eax
	jnb	.Lhrdbfw_243
	testl	%ecx, %ecx
	je	.Lhrdbfw_244
	movl	$2, %eax
	movb	$0, 9(%rdx)
	cmpl	%r8d, %eax
	jnb	.Lhrdbfw_243
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_244:
	movb	$0, 8(%rdx,%rax)
	movb	$0, 9(%rdx,%rax)
	addq	$2, %rax
	cmpl	%r8d, %eax
	jb	.Lhrdbfw_244
	jmp	.Lhrdbfw_243
	.p2align 4
hrdbfw_local_cxleaf_header:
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
	jne	.Lhrdbfw_263
	movl	%ebx, %r15d
	subl	$1, %r15d
	cmpb	$5, %r15b
	jbe	.Lhrdbfw_265
.Lhrdbfw_263:
	movl	$1, %eax
.Lhrdbfw_257:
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
.Lhrdbfw_265:
	movl	%edx, %r9d
	movl	%r11d, %edx
	addl	%ecx, %r11d
	movl	$1, %eax
	addl	%r14d, %r11d
	leal	0(,%rbx,8), %r8d
	cmpl	%r8d, %r11d
	jne	.Lhrdbfw_257
	movl	$1, %r8d
	salq	%cl, %r8
	subl	$1, %r8d
	cmpl	%esi, %r8d
	jne	.Lhrdbfw_257
	movl	%edx, %ecx
	movl	%eax, %esi
	sall	%cl, %esi
	movl	%esi, %edx
	subl	$1, %edx
	cmpl	%edx, %edi
	jne	.Lhrdbfw_257
	movl	%r14d, %ecx
	sall	%cl, %eax
	subl	$1, %eax
	cmpl	%r12d, %eax
	setne	%al
	cmpl	%r9d, %edi
	setb	%dl
	orb	%dl, %al
	jne	.Lhrdbfw_263
	cmpl	%r9d, %r12d
	jb	.Lhrdbfw_263
	xorl	%edx, %edx
	movl	$488, %eax
	divl	%ebx
	cmpl	%r13d, %eax
	setb	%al
	cmpw	$488, %bp
	seta	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	jmp	.Lhrdbfw_257
	.p2align 4
hrdbfw_local_cxkey:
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
	je	.Lhrdbfw_267
	movl	%r8d, %ecx
	xorl	%r10d, %r10d
	imull	%edx, %ecx
	leal	24(%rcx), %eax
	leal	24(%rcx,%rdx), %ebp
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_268:
	movl	%eax, %edx
	addl	$1, %eax
	movzbl	(%r11,%rdx), %edx
	salq	%cl, %rdx
	addl	$8, %ecx
	orq	%rdx, %r10
	cmpl	%eax, %ebp
	jne	.Lhrdbfw_268
	movl	20(%rbx), %eax
	movq	88(%rsp), %rcx
	movq	%r10, %rdx
	andl	%r10d, %eax
	movl	%eax, (%rcx)
	movl	4(%rbx), %ecx
	shrq	%cl, %rdx
	andl	24(%rbx), %edx
	testl	%r8d, %r8d
	jne	.Lhrdbfw_269
	testl	%edx, %edx
	je	.Lhrdbfw_269
.Lhrdbfw_271:
	popq	%rbx
	movl	$1, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_269:
	addl	8(%rbx), %ecx
	shrq	%cl, %r10
	andl	28(%rbx), %r10d
	leal	(%rdx,%r10), %eax
	cmpl	%eax, %r9d
	jb	.Lhrdbfw_271
.Lhrdbfw_277:
	movl	%r9d, %r8d
	movq	(%rsi), %rcx
	subl	%eax, %r8d
	movl	%r8d, %ebp
	cmpq	%rbp, %rcx
	jb	.Lhrdbfw_271
	movzwl	(%rbx), %eax
	movl	16(%rbx), %ebx
	subq	%rbp, %rcx
	imulq	%rbx, %rax
	addq	$24, %rax
	cmpq	%rax, %rcx
	jb	.Lhrdbfw_271
	movq	%rcx, (%rsi)
	testl	%r8d, %r8d
	je	.Lhrdbfw_272
	xorl	%eax, %eax
	jmp	.Lhrdbfw_273
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_295:
	movq	(%rsi), %rcx
.Lhrdbfw_273:
	leaq	(%r11,%rax), %r8
	movzbl	(%r8,%rcx), %r8d
	leal	(%rdx,%rax), %ecx
	addq	$1, %rax
	movb	%r8b, (%rdi,%rcx)
	cmpq	%rax, %rbp
	jne	.Lhrdbfw_295
.Lhrdbfw_272:
	movl	%r9d, %eax
	subl	%r10d, %eax
	cmpl	%r9d, %eax
	jnb	.Lhrdbfw_276
	movl	%eax, %edx
	leal	-1(%r10), %ecx
	leaq	(%rdi,%rdx), %rax
	leaq	1(%rdi,%rdx), %rdx
	addq	%rcx, %rdx
	movq	%rdx, %rcx
	subq	%rax, %rcx
	andl	$1, %ecx
	je	.Lhrdbfw_275
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbfw_276
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_275:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_275
.Lhrdbfw_276:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_267:
	movq	88(%rsp), %rax
	xorl	%r10d, %r10d
	movl	$0, (%rax)
	xorl	%eax, %eax
	jmp	.Lhrdbfw_277
	.p2align 4
hrdbfw_local_cxvisit:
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
	je	.Lhrdbfw_299
	movl	%edx, %eax
	cmpl	$1023, %edx
	ja	.Lhrdbfw_350
.Lhrdbfw_299:
	movl	$1, %eax
.Lhrdbfw_296:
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
.Lhrdbfw_350:
	movl	%edx, %edi
	andl	$511, %edi
	jne	.Lhrdbfw_299
	movq	%rcx, %rbx
	movq	8(%rcx), %rcx
	movl	%edx, %esi
	leaq	-512(%rcx), %rdx
	cmpq	%rsi, %rdx
	jb	.Lhrdbfw_299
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
	jne	.Lhrdbfw_299
	orl	%ecx, %r9d
	xorl	%ecx, %ecx
	movb	%r9b, (%rdx)
	addq	(%rbx), %rsi
	testl	%r8d, %r8d
	movzwl	(%rsi), %edx
	sete	%cl
	movl	%edx, %r9d
	cmpl	%edx, %ecx
	je	.Lhrdbfw_300
	cmpl	$1, %r8d
	movl	$2, %ecx
	adcl	$0, %ecx
	cmpl	%edx, %ecx
	jne	.Lhrdbfw_299
.Lhrdbfw_300:
	movl	%r8d, %edx
	movl	4(%rsi), %r10d
	leaq	(%rbx,%rdx,4), %rdx
	movl	56(%rdx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_302
	cmpl	%r10d, %ecx
	jne	.Lhrdbfw_299
	cmpl	%eax, 312(%rdx)
	jne	.Lhrdbfw_299
.Lhrdbfw_304:
	movl	8(%rsi), %ecx
	cmpl	$-1, %ecx
	je	.Lhrdbfw_305
	cmpl	$1023, %ecx
	jbe	.Lhrdbfw_299
	testl	$511, %ecx
	jne	.Lhrdbfw_299
	movq	8(%rbx), %r11
	movl	%ecx, %r10d
	subq	$512, %r11
	cmpq	%r10, %r11
	jb	.Lhrdbfw_299
.Lhrdbfw_305:
	movzwl	2(%rsi), %r12d
	andl	$2, %r9d
	movl	%eax, 56(%rdx)
	movl	%ecx, 312(%rdx)
	movq	%r12, %r13
	je	.Lhrdbfw_306
	movl	52(%rbx), %eax
	testl	%eax, %eax
	js	.Lhrdbfw_351
	cmpl	%r8d, %eax
	jne	.Lhrdbfw_299
.Lhrdbfw_308:
	movq	24(%rbx), %rax
	leaq	112(%rsp), %r8
	movq	%rsi, %rcx
	movq	%r8, 88(%rsp)
	movzwl	28(%rax), %r10d
	movl	%r10d, %edx
	call	hrdbfw_local_cxleaf_header
	movl	%eax, %r14d
	testl	%eax, %eax
	jne	.Lhrdbfw_299
	testl	%r12d, %r12d
	je	.Lhrdbfw_317
	leaq	100(%rsp), %rax
	movw	%r13w, 82(%rsp)
	leaq	144(%rsp), %rdi
	movl	%r10d, %r9d
	movq	%rax, 72(%rsp)
	leaq	104(%rsp), %rax
	movq	%rax, 64(%rsp)
.Lhrdbfw_309:
	movq	72(%rsp), %rax
	movq	%rdi, 32(%rsp)
	movl	%r14d, %r8d
	movq	%rsi, %rcx
	movq	88(%rsp), %rdx
	movq	%rax, 48(%rsp)
	movq	64(%rsp), %rax
	movq	%rax, 40(%rsp)
	call	hrdbfw_local_cxkey
	testl	%eax, %eax
	jne	.Lhrdbfw_299
	movl	100(%rsp), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_311
	movq	16(%rbx), %rax
	movl	16(%rax), %eax
	cmpl	%r9d, %eax
	jb	.Lhrdbfw_311
	cmpl	%eax, 48(%rbx)
	jnb	.Lhrdbfw_311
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
	jne	.Lhrdbfw_311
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
	movzwl	56(%rcx,%rdx), %ecx
	addl	%ecx, %eax
	movzwl	28(%r8), %ecx
	movl	%eax, 84(%rsp)
	movl	%eax, %edx
	movq	%rcx, %r13
	testq	%rcx, %rcx
	je	.Lhrdbfw_312
	xorl	%eax, %eax
	leaq	(%r11,%rdx), %r10
	jmp	.Lhrdbfw_313
.Lhrdbfw_353:
	leaq	1(%rax), %rdx
	cmpq	%rdx, %rcx
	je	.Lhrdbfw_352
	movq	%rdx, %rax
.Lhrdbfw_313:
	movzbl	(%r10,%rax), %edx
	cmpb	%dl, (%rdi,%rax)
	je	.Lhrdbfw_353
.Lhrdbfw_311:
	movl	$4, %eax
	jmp	.Lhrdbfw_296
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_302:
	cmpl	$-1, %r10d
	jne	.Lhrdbfw_299
	jmp	.Lhrdbfw_304
.Lhrdbfw_306:
	testl	%r12d, %r12d
	je	.Lhrdbfw_299
	movq	24(%rbx), %rax
	xorl	%edx, %edx
	movzwl	28(%rax), %r10d
	movl	$500, %eax
	leal	8(%r10), %r9d
	movq	%r10, %rcx
	divl	%r9d
	cmpl	%r12d, %eax
	jb	.Lhrdbfw_299
	leal	1(%r8), %eax
	movl	48(%rbx), %r9d
	movl	%eax, 88(%rsp)
.Lhrdbfw_320:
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
	call	hrdbfw_local_cxvisit
	testl	%eax, %eax
	jne	.Lhrdbfw_296
	movl	48(%rbx), %r9d
	cmpl	%r15d, %r9d
	je	.Lhrdbfw_299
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
	jne	.Lhrdbfw_299
	movq	16(%rbx), %rdx
	movq	(%rdx), %r14
	testq	%rcx, %rcx
	je	.Lhrdbfw_318
	movl	%r13d, %r8d
	xorl	%edx, %edx
	addq	%r14, %r10
	addq	%rsi, %r8
	jmp	.Lhrdbfw_319
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_354:
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	je	.Lhrdbfw_318
.Lhrdbfw_319:
	movzbl	(%r10,%rdx), %r15d
	cmpb	%r15b, 12(%rdx,%r8)
	je	.Lhrdbfw_354
	jmp	.Lhrdbfw_299
.Lhrdbfw_351:
	movl	%r8d, 52(%rbx)
	jmp	.Lhrdbfw_308
.Lhrdbfw_318:
	addl	$1, %edi
	cmpl	%edi, %r12d
	je	.Lhrdbfw_296
	movzwl	%r11w, %r10d
	jmp	.Lhrdbfw_320
.Lhrdbfw_352:
	movl	48(%rbx), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_342
.Lhrdbfw_349:
	movq	16(%r8), %rcx
.Lhrdbfw_314:
	movl	%edx, %eax
	addl	$1, %r14d
	addl	$1, %edx
	leaq	(%rcx,%rax,8), %rax
	movl	84(%rsp), %ecx
	movl	%r9d, (%rax)
	movl	%ecx, 4(%rax)
	movl	%edx, 48(%rbx)
	cmpl	%r14d, %r12d
	je	.Lhrdbfw_343
	movzwl	%r13w, %r9d
	jmp	.Lhrdbfw_309
.Lhrdbfw_312:
	movl	48(%rbx), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_349
	movq	16(%r8), %rcx
	leal	-1(%rdx), %eax
	movl	(%rcx,%rax,8), %eax
.Lhrdbfw_321:
	cmpl	%r9d, %eax
	jb	.Lhrdbfw_314
	jmp	.Lhrdbfw_299
.Lhrdbfw_342:
	movq	16(%r8), %rcx
	leal	-1(%rdx), %r10d
	xorl	%r8d, %r8d
	leaq	(%rcx,%r10,8), %r10
	movl	4(%r10), %r15d
	addq	%r15, %r11
	jmp	.Lhrdbfw_316
.Lhrdbfw_315:
	leaq	1(%r8), %r15
	cmpq	%rax, %r8
	je	.Lhrdbfw_355
	movq	%r15, %r8
.Lhrdbfw_316:
	movzbl	(%rdi,%r8), %r15d
	cmpb	%r15b, (%r11,%r8)
	je	.Lhrdbfw_315
	jb	.Lhrdbfw_314
	jmp	.Lhrdbfw_299
.Lhrdbfw_355:
	movl	(%r10), %eax
	jmp	.Lhrdbfw_321
.Lhrdbfw_343:
	movzwl	82(%rsp), %r13d
.Lhrdbfw_317:
	movl	128(%rsp), %edx
	movq	104(%rsp), %rax
	imulq	%r13, %rdx
	subq	$24, %rax
	subq	%rdx, %rax
	movzwl	114(%rsp), %edx
	cmpq	%rdx, %rax
	setne	%al
	movzbl	%al, %eax
	jmp	.Lhrdbfw_296
	.p2align 4
hrdbfw_local_cxheader:
	movzbl	14(%rcx), %r9d
	movl	$2, %eax
	cmpl	%edx, %r9d
	jne	.Lhrdbfw_356
	cmpb	$1, 15(%rcx)
	jne	.Lhrdbfw_356
	cmpw	$1024, 16(%rcx)
	jne	.Lhrdbfw_356
	cmpw	$512, 18(%rcx)
	jne	.Lhrdbfw_356
	cmpw	$0, 502(%rcx)
	jne	.Lhrdbfw_356
	movl	%r8d, %edx
	movl	$20, %eax
	xorl	$1, %edx
	andl	$1, %edx
	.p2align 4
	.p2align 3
.Lhrdbfw_361:
	cmpb	$0, (%rcx,%rax)
	je	.Lhrdbfw_358
.Lhrdbfw_378:
	testb	%dl, %dl
	jne	.Lhrdbfw_368
	cmpq	$23, %rax
	ja	.Lhrdbfw_368
	addq	$1, %rax
	cmpb	$0, (%rcx,%rax)
	jne	.Lhrdbfw_378
.Lhrdbfw_358:
	addq	$1, %rax
	cmpq	$502, %rax
	jne	.Lhrdbfw_361
	testl	%r8d, %r8d
	je	.Lhrdbfw_362
	cmpb	$82, 20(%rcx)
	movl	$2, %eax
	jne	.Lhrdbfw_356
	cmpb	$67, 21(%rcx)
	jne	.Lhrdbfw_356
	cmpb	$72, 22(%rcx)
	jne	.Lhrdbfw_356
	cmpb	$66, 23(%rcx)
	jne	.Lhrdbfw_356
.Lhrdbfw_362:
	cmpw	$1, 506(%rcx)
	movl	$2, %eax
	jne	.Lhrdbfw_356
	movzwl	504(%rcx), %edx
	cmpw	%dx, 510(%rcx)
	jne	.Lhrdbfw_356
	xorl	%eax, %eax
	cmpw	$0, 508(%rcx)
	setne	%al
	addl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_368:
	movl	$2, %eax
.Lhrdbfw_356:
	ret
	.p2align 4
hrdbf_app_order_sync:
	movl	hrdbf_wa_cur(%rip), %ecx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33848, %rcx, %rdx
	addq	%rax, %rdx
	movq	33216(%rdx), %r8
	movl	33160(%rdx), %r9d
	cmpq	%r9, %r8
	jnb	.Lhrdbfw_380
	movq	33152(%rdx), %rdx
	movl	(%rdx,%r8,8), %edx
.Lhrdbfw_381:
	imulq	$33848, %rcx, %rcx
	addq	%rcx, %rax
	cmpq	%r9, %r8
	movq	%rdx, 24(%rax)
	setnb	39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_380:
	movl	16(%rdx), %edx
	addq	$1, %rdx
	jmp	.Lhrdbfw_381
	.p2align 4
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
	js	.Lhrdbfw_407
	je	.Lhrdbfw_408
.Lhrdbfw_384:
	xorl	%ecx, %ecx
	leaq	-1(%rsp), %rdi
	movabs	$-3689348814741910323, %rbx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbfw_387:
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
	ja	.Lhrdbfw_387
	testq	%rsi, %rsi
	jns	.Lhrdbfw_393
	movb	$45, (%r8)
	addq	$2, %r11
	movl	$1, %eax
.Lhrdbfw_388:
	subq	%r11, %r10
	je	.Lhrdbfw_386
.Lhrdbfw_385:
	leaq	(%r8,%rax), %rdx
	leaq	(%r10,%rdx), %r9
	testb	$1, %r10b
	je	.Lhrdbfw_390
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%r9, %rdx
	je	.Lhrdbfw_405
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_390:
	movb	$48, (%rdx)
	addq	$2, %rdx
	movb	$48, -1(%rdx)
	cmpq	%r9, %rdx
	jne	.Lhrdbfw_390
.Lhrdbfw_405:
	addq	%r10, %rax
.Lhrdbfw_386:
	movq	%rsp, %r10
	addq	%rax, %r8
	leaq	(%rcx,%r10), %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_391:
	movzbl	-1(%rdx), %r9d
	subq	$1, %rdx
	addq	$1, %r8
	movb	%r9b, -1(%r8)
	cmpq	%rdx, %r10
	jne	.Lhrdbfw_391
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
.Lhrdbfw_408:
	movb	$48, (%rsp)
	movl	$1, %ecx
	xorl	%eax, %eax
	subq	$1, %r10
	jne	.Lhrdbfw_385
	jmp	.Lhrdbfw_386
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_393:
	movq	%rcx, %r11
	xorl	%eax, %eax
	jmp	.Lhrdbfw_388
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_407:
	negq	%r9
	jmp	.Lhrdbfw_384
	.p2align 4
hrdbf_app_cursor_replant:
	movl	hrdbf_wa_cur(%rip), %r10d
	leaq	hrdbf_wa_tab(%rip), %r11
	imulq	$33848, %r10, %rax
	addq	%r11, %rax
	movl	33160(%rax), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_413
	movq	33152(%rax), %r9
	xorl	%eax, %eax
	jmp	.Lhrdbfw_412
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_415:
	addq	$1, %rax
	cmpq	%r8, %rax
	je	.Lhrdbfw_410
.Lhrdbfw_412:
	movl	(%r9,%rax,8), %edx
	cmpq	%rcx, %rdx
	jne	.Lhrdbfw_415
	imulq	$33848, %r10, %r10
	movq	%rax, 33216(%r11,%r10)
	ret
.Lhrdbfw_413:
	xorl	%r8d, %r8d
.Lhrdbfw_410:
	imulq	$33848, %r10, %r10
	movq	%r8, %rax
	movq	%rax, 33216(%r11,%r10)
	ret
	.p2align 4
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
	je	.Lhrdbfw_419
	movq	$0, 64(%rbx)
	call CloseHandle
	testl	%eax, %eax
	je	.Lhrdbfw_432
.Lhrdbfw_419:
	xorl	%esi, %esi
.Lhrdbfw_418:
	movq	32(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_420
	xorl	%edx, %edx
	movl	$32768, %r8d
	call VirtualFree
	testl	%eax, %eax
	jne	.Lhrdbfw_433
	movl	$7, %esi
.Lhrdbfw_420:
	movq	40(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_416
	xorl	%edx, %edx
	movl	$32768, %r8d
	call VirtualFree
	testl	%eax, %eax
	je	.Lhrdbfw_424
	movq	$0, 40(%rbx)
	movq	$0, 56(%rbx)
.Lhrdbfw_416:
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_433:
	movq	$0, 32(%rbx)
	movq	$0, 48(%rbx)
	jmp	.Lhrdbfw_420
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_432:
	movl	$7, %esi
	jmp	.Lhrdbfw_418
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_424:
	movl	$7, %esi
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4
hrdbfw_local_write_at:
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
	call SetFilePointerEx
	testl	%eax, %eax
	je	.Lhrdbfw_435
	leaq WriteFile(%rip), %rbp
	leaq	60(%rsp), %r12
	testq	%rbx, %rbx
	jne	.Lhrdbfw_438
	jmp	.Lhrdbfw_440
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_452:
	movl	60(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_435
	cmpq	%rax, %rbx
	jb	.Lhrdbfw_435
	addq	%rax, %rsi
	subq	%rax, %rbx
	je	.Lhrdbfw_440
.Lhrdbfw_438:
	movq	32968(%rdi), %rcx
	movq	%r12, %r9
	movl	%ebx, %r8d
	movq	%rsi, %rdx
	movl	$0, 60(%rsp)
	movq	$0, 32(%rsp)
	call	*%rbp
	testl	%eax, %eax
	jne	.Lhrdbfw_452
.Lhrdbfw_435:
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
.Lhrdbfw_440:
	addq	$64, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4
hrdbf_app_write:
	pushq	%rsi
	movq	%rcx, %rsi
	pushq	%rbx
	xorl	%ebx, %ebx
	subq	$72, %rsp
	cmpb	$0, (%rcx)
	je	.Lhrdbfw_454
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_455:
	addq	$1, %rbx
	cmpb	$0, (%rsi,%rbx)
	jne	.Lhrdbfw_455
.Lhrdbfw_454:
	movl	$-12, %ecx
	call GetStdHandle
	leaq	60(%rsp), %r9
	movl	%ebx, %r8d
	movq	%rsi, %rdx
	movq	$0, 32(%rsp)
	movq	%rax, %rcx
	call WriteFile
	addq	$72, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4
hrdbfw_local_cxmark.isra.0:
	movq	%rcx, %rax
	movl	%edx, %ecx
	shrl	$3, %edx
	movl	$1, %r8d
	addq	%rdx, %rax
	andl	$7, %ecx
	movzbl	(%rax), %edx
	sall	%cl, %r8d
	testb	%r8b, %dl
	jne	.Lhrdbfw_459
	orl	%r8d, %edx
	movb	%dl, (%rax)
.Lhrdbfw_459:
	ret
	.p2align 4
	.globl	hrcdx_open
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
	ja	.Lhrdbfw_465
	movq	%rdx, %rdi
	testq	%rdx, %rdx
	je	.Lhrdbfw_465
	movq	%r8, %rsi
	testl	$511, %r8d
	jne	.Lhrdbfw_465
	movq	%r9, %r12
	testq	%r9, %r9
	je	.Lhrdbfw_465
	cmpb	$0, 40(%r9)
	je	.Lhrdbfw_465
	movq	%rcx, %rbx
	movl	$1, %r8d
	movl	$224, %edx
	movq	%rdi, %rcx
	call	hrdbfw_local_cxheader
	testl	%eax, %eax
	jne	.Lhrdbfw_466
	cmpw	$10, 12(%rdi)
	jne	.Lhrdbfw_466
	cmpw	$1, 510(%rdi)
	jne	.Lhrdbfw_466
	cmpb	$0, 512(%rdi)
	jne	.Lhrdbfw_466
	movl	(%rdi), %r13d
	cmpl	$1023, %r13d
	jbe	.Lhrdbfw_465
	testl	$511, %r13d
	jne	.Lhrdbfw_465
	movl	%r13d, %eax
	leaq	-512(%rsi), %r14
	cmpq	%rax, %r14
	jb	.Lhrdbfw_465
	leaq	(%rdi,%rax), %r10
	cmpw	$3, (%r10)
	jne	.Lhrdbfw_466
	cmpw	$1, 2(%rdi,%rax)
	jne	.Lhrdbfw_466
	cmpl	$-1, 4(%rdi,%rax)
	jne	.Lhrdbfw_465
	cmpl	$-1, 8(%rdi,%rax)
	jne	.Lhrdbfw_465
	leaq	128(%rsp), %r11
	movl	$10, %edx
	movq	%r10, %rcx
	movq	%r11, %r8
	movq	%r11, 104(%rsp)
	call	hrdbfw_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbfw_465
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
	call	hrdbfw_local_cxkey
	testl	%eax, %eax
	jne	.Lhrdbfw_465
	movl	144(%rsp), %eax
	leal	24(%rax), %edx
	movq	120(%rsp), %rax
	subq	%rdx, %rax
	movzwl	130(%rsp), %edx
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_465
	movl	116(%rsp), %r10d
	cmpl	$1023, %r10d
	jbe	.Lhrdbfw_465
	testl	$511, %r10d
	jne	.Lhrdbfw_465
	movl	%r10d, %r11d
	cmpq	%r11, %r14
	jb	.Lhrdbfw_465
	leaq	-1024(%rsi), %rax
	cmpq	%r11, %rax
	jb	.Lhrdbfw_465
	cmpl	%r13d, %r10d
	je	.Lhrdbfw_465
	leal	512(%r10), %r9d
	cmpl	%r13d, %r9d
	je	.Lhrdbfw_465
	movabs	$-8646911293074243583, %rcx
	xorl	%eax, %eax
	jmp	.Lhrdbfw_467
.Lhrdbfw_530:
	xorl	%r14d, %r14d
	btq	%rdx, %rcx
	setnc	%r14b
	testq	%r14, %r14
	jne	.Lhrdbfw_466
	addq	$1, %rax
	cmpq	$10, %rax
	je	.Lhrdbfw_529
.Lhrdbfw_467:
	movzbl	(%r15,%rax), %edx
	subl	$32, %edx
	cmpb	$63, %dl
	jbe	.Lhrdbfw_530
	.p2align 4
	.p2align 3
.Lhrdbfw_466:
	movl	$2, %eax
	jmp	.Lhrdbfw_461
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_465:
	movl	$1, %eax
.Lhrdbfw_461:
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
.Lhrdbfw_529:
	leaq	(%rdi,%r11), %rax
	xorl	%r8d, %r8d
	movl	$96, %edx
	movl	%r9d, 104(%rsp)
	movq	%rax, %rcx
	movq	%rax, 72(%rsp)
	call	hrdbfw_local_cxheader
	movl	104(%rsp), %r9d
	testl	%eax, %eax
	jne	.Lhrdbfw_466
	movzwl	510(%rdi,%r11), %eax
	leaq	-2(%rax), %rdx
	cmpq	$254, %rdx
	ja	.Lhrdbfw_466
	leaq	(%r9,%rax), %rdx
	cmpb	$0, -1(%rdi,%rdx)
	jne	.Lhrdbfw_466
	cmpb	$0, (%rdi,%rdx)
	jne	.Lhrdbfw_466
	leaq	(%rdi,%r9), %rcx
	subq	$1, %rax
	xorl	%edx, %edx
	movq	%rcx, 80(%rsp)
.Lhrdbfw_469:
	movq	80(%rsp), %rcx
	cmpb	$0, (%rcx,%rdx)
	je	.Lhrdbfw_466
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jb	.Lhrdbfw_469
	movzwl	36(%r12), %r8d
	movq	%r14, 88(%rsp)
	movq	%r12, %r15
	xorl	%r9d, %r9d
	movl	%r10d, %r14d
	movzwl	%r8w, %ecx
.Lhrdbfw_470:
	cmpq	%rcx, %r9
	jnb	.Lhrdbfw_466
	movq	%r9, 104(%rsp)
	xorl	%edx, %edx
	movq	%rcx, 96(%rsp)
.Lhrdbfw_480:
	movzbl	42(%r15,%rdx), %r9d
	testb	%r9b, %r9b
	je	.Lhrdbfw_524
	leal	-97(%r9), %r10d
	cmpb	$25, %r10b
	ja	.Lhrdbfw_474
	subl	$32, %r9d
.Lhrdbfw_474:
	movq	80(%rsp), %r10
	movzbl	(%r10,%rdx), %r10d
	leal	-97(%r10), %ecx
	cmpb	$25, %cl
	ja	.Lhrdbfw_475
	subl	$32, %r10d
.Lhrdbfw_475:
	cmpb	%r9b, %r10b
	jne	.Lhrdbfw_524
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jnb	.Lhrdbfw_471
	cmpq	$11, %rdx
	jne	.Lhrdbfw_480
	movq	104(%rsp), %r9
	movq	96(%rsp), %rcx
	cmpq	$11, %rax
	jne	.Lhrdbfw_477
.Lhrdbfw_525:
	movl	%r14d, %r10d
	movq	88(%rsp), %r14
	cmpl	%r9d, %r8d
	je	.Lhrdbfw_466
	movq	%r9, %r8
	salq	$4, %r8
	addq	%r12, %r8
	cmpb	$67, 53(%r8)
	jne	.Lhrdbfw_466
	movzbl	54(%r8), %eax
	cmpb	$-16, %al
	ja	.Lhrdbfw_494
	cmpw	12(%rdi,%r11), %ax
	jne	.Lhrdbfw_466
	movl	16(%r12), %eax
	cmpq	%rax, 56(%rbp)
	jb	.Lhrdbfw_498
	cmpq	$0, 48(%rbp)
	jne	.Lhrdbfw_499
	testl	%eax, %eax
	jne	.Lhrdbfw_498
.Lhrdbfw_499:
	movq	%rsi, %r11
	addq	$7, %rax
	shrq	$9, %r11
	shrq	$3, %rax
	addq	$7, %r11
	shrq	$3, %r11
	cmpq	$0, 64(%rbp)
	je	.Lhrdbfw_498
	addq	%r11, %rax
	cmpq	%rax, 72(%rbp)
	jb	.Lhrdbfw_498
	xorl	%edx, %edx
.Lhrdbfw_482:
	movq	64(%rbp), %rcx
	movb	$0, (%rcx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_482
	movzbl	(%rcx), %eax
	testb	$1, %al
	jne	.Lhrdbfw_483
	orl	$1, %eax
	movb	%al, (%rcx)
.Lhrdbfw_483:
	testb	$2, %al
	jne	.Lhrdbfw_484
	movq	64(%rbp), %rcx
	orl	$2, %eax
	movb	%al, (%rcx)
.Lhrdbfw_484:
	movq	64(%rbp), %rcx
	movl	%r13d, %edx
	movq	%r8, 104(%rsp)
	shrl	$9, %r10d
	shrl	$9, %edx
	call	hrdbfw_local_cxmark.isra.0
	movq	64(%rbp), %rcx
	movl	%r10d, %edx
	call	hrdbfw_local_cxmark.isra.0
	movq	64(%rbp), %rcx
	leal	1(%r10), %edx
	call	hrdbfw_local_cxmark.isra.0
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
	movzbl	54(%r8), %eax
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
.Lhrdbfw_485:
	xorl	%ecx, %ecx
	addq	$4, %rax
	movl	%ecx, 308(%rax)
	movl	%ecx, 52(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_485
	movq	72(%rsp), %rax
	xorl	%r8d, %r8d
	movq	%rsi, %rcx
	movl	(%rax), %edx
	call	hrdbfw_local_cxvisit
	testl	%eax, %eax
	je	.Lhrdbfw_531
.Lhrdbfw_486:
	xorl	%edx, %edx
	movq	%rdx, (%rbx)
	movq	%rdx, 8(%rbx)
	movq	%rdx, 16(%rbx)
	movq	%rdx, 24(%rbx)
	jmp	.Lhrdbfw_461
.Lhrdbfw_524:
	movq	104(%rsp), %r9
	movq	96(%rsp), %rcx
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_477
.Lhrdbfw_492:
	cmpb	$0, 42(%r15,%rax)
	je	.Lhrdbfw_525
.Lhrdbfw_477:
	addq	$1, %r9
	addq	$16, %r15
	jmp	.Lhrdbfw_470
.Lhrdbfw_498:
	movl	$3, %eax
	jmp	.Lhrdbfw_461
.Lhrdbfw_471:
	movq	104(%rsp), %r9
	movq	96(%rsp), %rcx
	jne	.Lhrdbfw_477
	cmpq	$11, %rax
	jne	.Lhrdbfw_492
	jmp	.Lhrdbfw_525
.Lhrdbfw_494:
	movl	$5, %eax
	jmp	.Lhrdbfw_461
.Lhrdbfw_531:
	xorl	%eax, %eax
	movl	464(%rsp), %edx
	cmpl	16(%r12), %edx
	setne	%al
	sall	$2, %eax
	jmp	.Lhrdbfw_487
.Lhrdbfw_489:
	movl	56(%rsi,%r14,4), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_488
	xorl	%eax, %eax
	cmpl	$-1, 312(%rsi,%r14,4)
	setne	%al
.Lhrdbfw_488:
	addq	$1, %r14
.Lhrdbfw_487:
	testl	%eax, %eax
	jne	.Lhrdbfw_486
	cmpq	$64, %r14
	jne	.Lhrdbfw_489
	testl	%eax, %eax
	jne	.Lhrdbfw_486
	movl	%edx, 24(%rbx)
	jmp	.Lhrdbfw_461
	.p2align 4
hrdbfw_release.isra.0:
	movl	$32768, %r8d
	xorl	%edx, %edx
	jmp VirtualFree
	.p2align 4
hrdbfw_local_put_number.isra.0:
	movl	%edx, %r10d
	movl	$3, %eax
	movl	48(%rsp), %edx
	cmpb	$78, %r10b
	jne	.Lhrdbfw_533
	movzwl	%r9w, %r9d
	movzbl	%r8b, %eax
	addq	%r9, %rcx
	cmpl	%edx, %eax
	jb	.Lhrdbfw_564
	subl	%edx, %eax
	movl	%eax, %r8d
	je	.Lhrdbfw_539
	movl	%r8d, %r10d
	movq	%rcx, %rax
	leaq	(%r10,%rcx), %r9
	andl	$1, %r10d
	je	.Lhrdbfw_540
	leaq	1(%rcx), %rax
	movb	$32, (%rcx)
	cmpq	%r9, %rax
	je	.Lhrdbfw_539
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_540:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%r9, %rax
	jne	.Lhrdbfw_540
.Lhrdbfw_539:
	testl	%edx, %edx
	je	.Lhrdbfw_538
	movq	40(%rsp), %rax
	movl	%edx, %edx
	addq	40(%rsp), %rdx
	subl	%eax, %r8d
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_541:
	movzbl	(%rax), %r10d
	leal	(%r8,%rax), %r9d
	addq	$1, %rax
	movb	%r10b, (%rcx,%r9)
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_541
.Lhrdbfw_538:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_533:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_564:
	movzbl	%r8b, %r8d
	addq	%rcx, %r8
	testl	%eax, %eax
	je	.Lhrdbfw_538
	movq	%r8, %rax
	subq	%rcx, %rax
	testb	$1, %al
	je	.Lhrdbfw_537
	movb	$42, (%rcx)
	addq	$1, %rcx
	cmpq	%r8, %rcx
	je	.Lhrdbfw_538
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_537:
	movb	$42, (%rcx)
	addq	$2, %rcx
	movb	$42, -1(%rcx)
	cmpq	%r8, %rcx
	jne	.Lhrdbfw_537
	jmp	.Lhrdbfw_538
	.p2align 4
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
	ja	.Lhrdbfw_565
	movq	%rcx, %r13
	movq	%r8, %rcx
	movzbl	12(%rdx), %r8d
	movq	%rdx, %rbx
	cmpb	%r8b, %r12b
	jnb	.Lhrdbfw_592
	cmpl	$17, %r9d
	ja	.Lhrdbfw_592
	xorl	%r11d, %r11d
	testq	%rcx, %rcx
	jns	.Lhrdbfw_567
	negq	%rcx
	movl	$1, %r11d
.Lhrdbfw_567:
	movzbl	%r12b, %r14d
	cmpl	%r9d, %r14d
	jnb	.Lhrdbfw_568
	subl	%r14d, %r9d
	xorl	%eax, %eax
	movl	$1, %r10d
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_569:
	leaq	(%r10,%r10,4), %r10
	addl	$1, %eax
	addq	%r10, %r10
	cmpl	%eax, %r9d
	jne	.Lhrdbfw_569
	movq	%rcx, %rax
	xorl	%edx, %edx
	divq	%r10
	shrq $1, %r10
	movq	%rax, %rcx
	cmpq	%r10, %rdx
	sbbq	$-1, %rcx
.Lhrdbfw_570:
	leaq	48(%rsp), %r10
	xorl	%r9d, %r9d
	movabs	$-3689348814741910323, %rdi
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbfw_574:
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
	ja	.Lhrdbfw_574
	cmpl	%r9d, %r14d
	jb	.Lhrdbfw_575
	movzbl	%r8b, %edx
	leal	2(%r11,%r14), %ecx
	cmpl	%ecx, %edx
	jb	.Lhrdbfw_576
	movl	$1, %edx
	testl	%r11d, %r11d
	je	.Lhrdbfw_578
	movl	%r11d, %r10d
	jmp	.Lhrdbfw_577
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_592:
	movl	$4, %eax
.Lhrdbfw_565:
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
.Lhrdbfw_568:
	cmpl	%r14d, %r9d
	jnb	.Lhrdbfw_570
	movabs	$1844674407370955161, %rdx
	movl	%r14d, %r10d
	xorl	%eax, %eax
	subl	%r9d, %r10d
	jmp	.Lhrdbfw_573
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_571:
	leaq	(%rcx,%rcx,4), %rcx
	addl	$1, %eax
	addq	%rcx, %rcx
	cmpl	%eax, %r10d
	je	.Lhrdbfw_570
.Lhrdbfw_573:
	cmpq	%rcx, %rdx
	jnb	.Lhrdbfw_571
	movzwl	14(%rbx), %eax
	leaq	0(%r13,%rax), %rdx
	leal	-1(%r8), %eax
	andl	$1, %eax
	movb	$42, (%rdx)
	movl	%eax, %ecx
	movl	$1, %eax
	cmpl	%r8d, %eax
	jnb	.Lhrdbfw_582
	testl	%ecx, %ecx
	je	.Lhrdbfw_572
	movl	$2, %eax
	movb	$42, 1(%rdx)
	cmpl	%r8d, %eax
	jnb	.Lhrdbfw_582
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_572:
	movb	$42, (%rdx,%rax)
	addq	$2, %rax
	movb	$42, -1(%rax,%rdx)
	cmpl	%r8d, %eax
	jb	.Lhrdbfw_572
.Lhrdbfw_582:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_565
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_575:
	movl	%r9d, %r10d
	subl	%r14d, %r10d
	testb	%r12b, %r12b
	jne	.Lhrdbfw_624
	xorl	%ecx, %ecx
.Lhrdbfw_579:
	addl	%r10d, %ecx
	movzbl	%r8b, %edx
	addl	%r11d, %ecx
	cmpl	%ecx, %edx
	jb	.Lhrdbfw_576
	movl	$1, %edx
	testl	%r11d, %r11d
	je	.Lhrdbfw_583
.Lhrdbfw_577:
	movb	$45, 96(%rsp)
	movl	$2, %edx
	movl	$1, %r11d
.Lhrdbfw_583:
	cmpl	%r9d, %r14d
	jnb	.Lhrdbfw_578
	leal	(%r11,%r10), %edx
	addl	%r11d, %esi
	jmp	.Lhrdbfw_585
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_625:
	movl	%esi, %eax
	movl	%ecx, %r11d
	subl	%ecx, %eax
	movzbl	48(%rsp,%rax), %eax
.Lhrdbfw_585:
	leal	1(%r11), %ecx
	movl	%r11d, %r11d
	movb	%al, 96(%rsp,%r11)
	cmpl	%ecx, %edx
	jne	.Lhrdbfw_625
	testb	%r12b, %r12b
	jne	.Lhrdbfw_586
.Lhrdbfw_587:
	movzbl	11(%rbx), %eax
	movl	%edx, 40(%rsp)
	leaq	96(%rsp), %rdx
	movq	%r13, %rcx
	movq	%rdx, 32(%rsp)
	movzwl	14(%rbx), %r9d
	movl	%eax, %edx
	call	hrdbfw_local_put_number.isra.0
	jmp	.Lhrdbfw_565
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_576:
	movzwl	14(%rbx), %eax
	leaq	0(%r13,%rax), %rcx
	leal	-1(%rdx), %eax
	andl	$1, %eax
	movb	$42, (%rcx)
	movl	%eax, %r8d
	movl	$1, %eax
	cmpl	%edx, %eax
	jnb	.Lhrdbfw_582
	testl	%r8d, %r8d
	je	.Lhrdbfw_581
	movl	$2, %eax
	movb	$42, 1(%rcx)
	cmpl	%edx, %eax
	jnb	.Lhrdbfw_582
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_581:
	movb	$42, (%rcx,%rax)
	addq	$2, %rax
	movb	$42, -1(%rax,%rcx)
	cmpl	%edx, %eax
	jb	.Lhrdbfw_581
	xorl	%eax, %eax
	jmp	.Lhrdbfw_565
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_578:
	movl	%r11d, %r11d
	movb	$48, 96(%rsp,%r11)
.Lhrdbfw_586:
	cmpl	%r9d, %r14d
	movl	%edx, %ecx
	leal	1(%rdx), %eax
	cmovbe	%r14d, %r9d
	movb	$46, 96(%rsp,%rcx)
	subl	%r9d, %r14d
	je	.Lhrdbfw_588
	leal	1(%rdx,%r14), %r10d
	movl	%eax, %edx
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_589:
	movl	%edx, %ecx
	addl	$1, %edx
	movb	$48, 96(%rsp,%rcx)
	cmpl	%edx, %r10d
	jne	.Lhrdbfw_589
	addl	%r14d, %eax
.Lhrdbfw_588:
	leal	(%r9,%rax), %edx
	leal	-1(%r9,%rax), %r10d
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_590:
	movl	%r10d, %r9d
	movl	%eax, %ecx
	subl	%eax, %r9d
	addl	$1, %eax
	movzbl	48(%rsp,%r9), %r9d
	movb	%r9b, 96(%rsp,%rcx)
	cmpl	%eax, %edx
	jne	.Lhrdbfw_590
	jmp	.Lhrdbfw_587
.Lhrdbfw_624:
	leal	1(%r14), %ecx
	jmp	.Lhrdbfw_579
	.p2align 4
hrdbfw_local_bn_shr_round:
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
	jnb	.Lhrdbfw_669
	leal	-1(%rdx), %ebx
	movl	%ebx, %eax
	shrl	$5, %eax
	movl	(%rcx,%rax,4), %esi
	xorl	%eax, %eax
.Lhrdbfw_633:
	cmpl	%eax, %ebx
	je	.Lhrdbfw_670
.Lhrdbfw_637:
	cmpl	%r10d, %eax
	jb	.Lhrdbfw_634
	addl	$1, %eax
	cmpl	%eax, %ebx
	jne	.Lhrdbfw_637
.Lhrdbfw_670:
	xorl	%r9d, %r9d
	cmpl	$31, %r11d
	jbe	.Lhrdbfw_639
.Lhrdbfw_638:
	movl	%r11d, %ebp
	shrl	$5, %ebp
	cmpl	%edi, %ebp
	jnb	.Lhrdbfw_644
	leal	-1(%rdi), %edx
	movq	%r8, %rax
	movl	%ebp, %ecx
	subl	%ebp, %edx
	leaq	4(%r8,%rdx,4), %r10
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_643:
	movl	(%rax,%rcx,4), %edx
	addq	$4, %rax
	movl	%edx, -4(%rax)
	cmpq	%r10, %rax
	jne	.Lhrdbfw_643
.Lhrdbfw_644:
	movl	%edi, %eax
	subl	%ebp, %eax
	movl	%eax, 288(%r8)
	cmpl	%edi, %eax
	jnb	.Lhrdbfw_642
	movl	%eax, %edx
	leal	-1(%rbp), %ecx
	leaq	(%r8,%rdx,4), %rax
	addq	%rcx, %rdx
	leaq	4(%r8,%rdx,4), %rdx
	movq	%rdx, %rcx
	subq	%rax, %rcx
	andl	$4, %ecx
	je	.Lhrdbfw_645
	movl	$0, (%rax)
	addq	$4, %rax
	cmpq	%rdx, %rax
	je	.Lhrdbfw_642
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_645:
	movl	$0, (%rax)
	addq	$8, %rax
	movl	$0, -4(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_645
.Lhrdbfw_642:
	andl	$31, %r11d
	jne	.Lhrdbfw_671
.Lhrdbfw_649:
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
.Lhrdbfw_634:
	movl	%eax, %edx
	xorl	%r9d, %r9d
	shrl	$5, %edx
	movl	(%r8,%rdx,4), %edx
	btl	%eax, %edx
	setc	%r9b
	addl	$1, %eax
	testl	%r9d, %r9d
	je	.Lhrdbfw_633
	cmpl	$31, %r11d
	ja	.Lhrdbfw_638
	jmp	.Lhrdbfw_639
.Lhrdbfw_671:
	movl	288(%r8), %edi
	.p2align 4
	.p2align 3
.Lhrdbfw_639:
	leal	-1(%rdi), %r12d
	cmpl	$1, %edi
	jbe	.Lhrdbfw_646
	movl	$32, %ebp
	leal	-2(%rdi), %edx
	movq	%r8, %rax
	subl	%r11d, %ebp
	leaq	4(%r8,%rdx,4), %rdi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_647:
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
	jne	.Lhrdbfw_647
	movl	%r12d, %edx
	movl	%r11d, %ecx
	movl	(%r8,%rdx,4), %eax
	shrl	%cl, %eax
	movl	%eax, (%r8,%rdx,4)
	testl	%eax, %eax
	jne	.Lhrdbfw_649
	movl	%r12d, 288(%r8)
	jmp	.Lhrdbfw_649
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_669:
	xorl	%ecx, %ecx
	testl	%r10d, %r10d
	je	.Lhrdbfw_628
	xorl	%r9d, %r9d
	xorl	%eax, %eax
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbfw_630:
	movl	%eax, %edx
	shrl	$5, %edx
	movl	(%r8,%rdx,4), %edx
	btl	%eax, %edx
	setc	%dl
	movzbl	%dl, %edx
	testl	%edx, %edx
	je	.Lhrdbfw_629
	movl	%edx, %ecx
	movl	%eax, %r9d
.Lhrdbfw_629:
	addl	$1, %eax
	cmpl	%eax, %r10d
	jne	.Lhrdbfw_630
	testl	%ecx, %ecx
	je	.Lhrdbfw_628
	xorl	%ebx, %ebx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_631:
	movl	%eax, %edx
	shrl	$5, %edx
	movl	(%r8,%rdx,4), %edx
	btl	%eax, %edx
	setc	%dl
	addl	$1, %eax
	movzbl	%dl, %edx
	addl	%edx, %ebx
	cmpl	%eax, %r10d
	jne	.Lhrdbfw_631
	subl	$1, %r11d
	cmpl	%r11d, %r9d
	jb	.Lhrdbfw_628
	cmpl	%r9d, %r11d
	movl	$3, %ecx
	sete	%dl
	xorl	%eax, %eax
	cmpl	$1, %ebx
	sete	%al
	andl	%edx, %eax
	subl	%eax, %ecx
.Lhrdbfw_628:
	popq	%rbx
	movl	%ecx, %eax
	popq	%rsi
	movl	$0, (%r8)
	movl	$1, 288(%r8)
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
.Lhrdbfw_646:
	movl	%r11d, %ecx
	shrl	%cl, (%r8,%r12,4)
	jmp	.Lhrdbfw_649
	.p2align 4
hrdbfw_local_fdec:
	movabs	$-3689348814741910323, %r9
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
.Lhrdbfw_673:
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
	jbe	.Lhrdbfw_681
	cmpl	$20, %r10d
	jne	.Lhrdbfw_673
.Lhrdbfw_681:
	leaq	hrdbfw_local_fsink(%rip), %rbx
	movl	hrdbfw_local_fsink_len(%rip), %edx
	leaq	14(%rsp), %rsi
	leaq	159(%rbx), %r9
	.p2align 4
	.p2align 3
.Lhrdbfw_679:
	leaq	(%rbx,%rdx), %rax
	movb	%r8b, 14(%rsp)
	leal	-1(%r10), %r11d
	movq	%rsi, %rdx
	movb	$0, 15(%rsp)
	cmpq	%r9, %rax
	jb	.Lhrdbfw_675
	jmp	.Lhrdbfw_676
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_677:
	movb	%r8b, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %rcx
	cmpq	%r9, %rax
	jnb	.Lhrdbfw_676
	movzbl	1(%rdx), %r8d
	movq	%rcx, %rdx
.Lhrdbfw_675:
	testb	%r8b, %r8b
	jne	.Lhrdbfw_677
.Lhrdbfw_676:
	movb	$0, (%rax)
	subq	%rbx, %rax
	movl	%eax, %edx
	testl	%r11d, %r11d
	je	.Lhrdbfw_678
	leal	-2(%r10), %eax
	movl	%r11d, %r10d
	movzbl	16(%rsp,%rax), %r8d
	jmp	.Lhrdbfw_679
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_678:
	movl	%eax, hrdbfw_local_fsink_len(%rip)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4
hrdbf_app_exit:
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	leaq	hrdbf_wa_tab+33136(%rip), %rbx
	leaq	270784(%rbx), %rsi
	subq	$40, %rsp
	leaq CloseHandle(%rip), %rbp
	leaq VirtualFree(%rip), %rdi
	.p2align 4
	.p2align 3
.Lhrdbfw_693:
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
	je	.Lhrdbfw_689
	movq	$0, -168(%rbx)
	call	*%rbp
.Lhrdbfw_689:
	movq	-192(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_691
	xorl	%edx, %edx
	movl	$32768, %r8d
	call	*%rdi
	testl	%eax, %eax
	je	.Lhrdbfw_691
	movq	$0, -192(%rbx)
	movq	$0, -184(%rbx)
.Lhrdbfw_691:
	addq	$33848, %rbx
	cmpq	%rsi, %rbx
	jne	.Lhrdbfw_693
	movl	$1, %ecx
	call ExitProcess
	.p2align 4
hrdbf_app_fail:
	subq	$40, %rsp
	call	hrdbf_app_write
	call	hrdbf_app_exit
	.section .rdata,"dr"
.Lhrdbfw_C1:

.byte 32,40,119,105,110,51,50,32,101,114,114,111,114,32,0
	.text
	.p2align 4
hrdbfw_local_werr:
	pushq	%rsi
	leaq	hrdbfw_local_fsink(%rip), %rsi
	pushq	%rbx
	movq	%rsi, %rax
	leaq	159(%rsi), %rbx
	subq	$40, %rsp
	jmp	.Lhrdbfw_705
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_707:
	movb	%r8b, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%rbx, %rax
	jnb	.Lhrdbfw_706
.Lhrdbfw_705:
	movzbl	(%rcx), %r8d
	testb	%r8b, %r8b
	jne	.Lhrdbfw_707
.Lhrdbfw_706:
	movb	$0, (%rax)
	subl	%esi, %eax
	leaq	(%rsi,%rax), %r8
	cmpq	%rbx, %r8
	jnb	.Lhrdbfw_708
	leaq	.Lhrdbfw_C1(%rip), %rax
	movl	$32, %r9d
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_710:
	movb	%r9b, (%r8)
	addq	$1, %r8
	movq	%rax, %r9
	addq	$1, %rax
	cmpq	%rbx, %r8
	jnb	.Lhrdbfw_716
	movzbl	1(%r9), %r9d
	testb	%r9b, %r9b
	jne	.Lhrdbfw_710
.Lhrdbfw_716:
	movq	%r8, %rax
	subq	%rsi, %rax
.Lhrdbfw_708:
	movb	$0, (%r8)
	movl	%edx, %ecx
	movl	%eax, hrdbfw_local_fsink_len(%rip)
	call	hrdbfw_local_fdec
	movl	hrdbfw_local_fsink_len(%rip), %eax
	addq	%rsi, %rax
	cmpq	%rbx, %rax
	jnb	.Lhrdbfw_712
	movb	$41, (%rax)
	addq	$1, %rax
.Lhrdbfw_712:
	movb	$0, (%rax)
	subq	%rsi, %rax
	movl	%eax, hrdbfw_local_fsink_len(%rip)
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4
hrdbfw_local_ddec:
	pushq	%rbp
	movq	%rcx, %r9
	movq	%rdx, %r8
	xorl	%r10d, %r10d
	movabs	$-3689348814741910323, %r11
	movq	%rsp, %rbp
	pushq	%rsi
	pushq	%rbx
	andq	$-16, %rsp
	subq	$48, %rsp
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbfw_718:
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
	jbe	.Lhrdbfw_729
	cmpl	$20, %r10d
	jne	.Lhrdbfw_718
.Lhrdbfw_729:
	leaq	32937(%r9), %r8
	leaq	32778(%r9), %rbx
	leaq	14(%rsp), %rsi
	.p2align 4
	.p2align 3
.Lhrdbfw_727:
	movb	%cl, 14(%rsp)
	leal	-1(%r10), %r11d
	movq	%rbx, %rax
	movb	$0, 15(%rsp)
	cmpq	%r8, %rbx
	jb	.Lhrdbfw_720
	jmp	.Lhrdbfw_721
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_723:
	addq	$1, %rax
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_721
.Lhrdbfw_720:
	cmpb	$0, (%rax)
	jne	.Lhrdbfw_723
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_721
	movq	%rsi, %rdx
	jmp	.Lhrdbfw_722
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_725:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %r9
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_721
	movzbl	1(%rdx), %ecx
	movq	%r9, %rdx
.Lhrdbfw_722:
	testb	%cl, %cl
	jne	.Lhrdbfw_725
.Lhrdbfw_721:
	movb	$0, (%rax)
	testl	%r11d, %r11d
	je	.Lhrdbfw_717
	leal	-2(%r10), %eax
	movl	%r11d, %r10d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.Lhrdbfw_727
.Lhrdbfw_717:
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4
hrdbfw_local_dname:
	pushq	%rbx
	xorl	%r11d, %r11d
	movl	$63, %ebx
	leaq	32937(%rcx), %r10
	subq	$16, %rsp
	.p2align 4
	.p2align 3
.Lhrdbfw_739:
	movl	%r11d, %eax
	movzbl	(%rdx,%rax), %r8d
	testb	%r8b, %r8b
	je	.Lhrdbfw_738
	leal	-32(%r8), %eax
	movb	$0, 15(%rsp)
	cmpb	$95, %al
	leaq	32778(%rcx), %rax
	cmovnb	%ebx, %r8d
	movb	%r8b, 14(%rsp)
	cmpq	%r10, %rax
	jb	.Lhrdbfw_741
	jmp	.Lhrdbfw_742
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_744:
	addq	$1, %rax
	cmpq	%r10, %rax
	jnb	.Lhrdbfw_742
.Lhrdbfw_741:
	cmpb	$0, (%rax)
	jne	.Lhrdbfw_744
	cmpq	%r10, %rax
	jnb	.Lhrdbfw_742
	leaq	14(%rsp), %r9
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_743:
	movb	%r8b, (%rax)
	addq	$1, %rax
	movq	%r9, %r8
	addq	$1, %r9
	cmpq	%r10, %rax
	jnb	.Lhrdbfw_742
	movzbl	1(%r8), %r8d
	testb	%r8b, %r8b
	jne	.Lhrdbfw_743
.Lhrdbfw_742:
	addl	$1, %r11d
	movb	$0, (%rax)
	cmpl	$11, %r11d
	jne	.Lhrdbfw_739
.Lhrdbfw_738:
	addq	$16, %rsp
	popq	%rbx
	ret
	.p2align 4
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
	ja	.Lhrdbfw_755
	movq	%rcx, %rbx
	movq	%rdx, %r12
	movl	$4, %r9d
	xorl	%ecx, %ecx
	movl	$12288, %r8d
	movq	%r13, %rdx
	call VirtualAlloc
	movq	%rax, %r14
	testq	%rax, %rax
	je	.Lhrdbfw_763
	xorl	%edx, %edx
	xorl	%eax, %eax
	cmpq	$0, 32952(%rbx)
	je	.Lhrdbfw_760
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_757:
	movq	32944(%rbx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%r14,%rax)
	leal	1(%rdx), %eax
	movq	%rax, %rdx
	cmpq	32952(%rbx), %rax
	jb	.Lhrdbfw_757
.Lhrdbfw_760:
	leaq	(%r14,%rsi), %r15
	xorl	%eax, %eax
	cmpw	$0, 34(%rbx)
	movq	%r15, %rdx
	je	.Lhrdbfw_759
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_758:
	movb	$32, (%r15,%rax)
	movzwl	34(%rbx), %ecx
	addq	$1, %rax
	movq	%rcx, %rdx
	cmpl	%ecx, %eax
	jb	.Lhrdbfw_758
	addq	%r15, %rdx
.Lhrdbfw_759:
	movb	$26, (%rdx)
	leaq	32(%rsp), %rcx
	call GetSystemTime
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
	call	hrdbfw_local_write_at
	testl	%eax, %eax
	jne	.Lhrdbfw_781
	movl	$1, %r9d
	leaq	28(%r14), %r8
	movl	$28, %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_write_at
	testl	%eax, %eax
	jne	.Lhrdbfw_781
	movq	%r15, %r8
	movq	%rdi, %r9
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_write_at
	movl	%eax, %r15d
	testl	%eax, %eax
	jne	.Lhrdbfw_781
	xorl	%edx, %edx
	movq	32944(%rbx), %rcx
	leaq VirtualFree(%rip), %rsi
	movl	$32768, %r8d
	call	*%rsi
	testl	%eax, %eax
	je	.Lhrdbfw_761
	movl	16(%rbx), %eax
	xorl	%edx, %edx
	movq	%r14, (%rbx)
	movq	%r14, 32944(%rbx)
	leal	1(%rax), %edi
	movq	%r13, 32952(%rbx)
	movq	%r13, 8(%rbx)
	movl	%edi, 16(%rbx)
	movq	%rdi, 24(%rbx)
	movw	%dx, 38(%rbx)
	movl	%edi, (%r12)
.Lhrdbfw_755:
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
.Lhrdbfw_781:
	leaq VirtualFree(%rip), %rsi
.Lhrdbfw_761:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r14, %rcx
	movl	$7, %r15d
	call	*%rsi
	jmp	.Lhrdbfw_755
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_763:
	movl	$8, %r15d
	jmp	.Lhrdbfw_755
	.section .rdata,"dr"
.Lhrdbfw_C2:

.byte 48,49,50,51,52,53,54,55,56,57,65,66,67,68,69,70,0
	.text
	.p2align 4
hrdbfw_local_dhex:
	pushq	%rbx
	movl	%edx, %eax
	leaq	.Lhrdbfw_C2(%rip), %rbx
	leaq	32937(%rcx), %r8
	shrl	$4, %eax
	subq	$16, %rsp
	movzbl	(%rbx,%rax), %r9d
	leaq	32778(%rcx), %rax
	movb	$0, 15(%rsp)
	movb	%r9b, 14(%rsp)
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_806
	movq	%rax, %rcx
	jmp	.Lhrdbfw_783
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_787:
	addq	$1, %rcx
	cmpq	%r8, %rcx
	jnb	.Lhrdbfw_785
.Lhrdbfw_783:
	cmpb	$0, (%rcx)
	jne	.Lhrdbfw_787
	cmpq	%r8, %rcx
	jnb	.Lhrdbfw_785
	leaq	14(%rsp), %r10
	jmp	.Lhrdbfw_786
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_789:
	movb	%r9b, (%rcx)
	addq	$1, %rcx
	leaq	1(%r10), %r11
	cmpq	%r8, %rcx
	jnb	.Lhrdbfw_785
	movzbl	1(%r10), %r9d
	movq	%r11, %r10
.Lhrdbfw_786:
	testb	%r9b, %r9b
	jne	.Lhrdbfw_789
.Lhrdbfw_785:
	andl	$15, %edx
	movb	$0, (%rcx)
	movzbl	(%rbx,%rdx), %edx
	movb	%dl, 14(%rsp)
	jmp	.Lhrdbfw_790
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_793:
	addq	$1, %rax
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_791
.Lhrdbfw_790:
	cmpb	$0, (%rax)
	jne	.Lhrdbfw_793
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_791
	leaq	14(%rsp), %rcx
	jmp	.Lhrdbfw_792
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_795:
	movb	%dl, (%rax)
	addq	$1, %rax
	leaq	1(%rcx), %r9
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_791
	movzbl	1(%rcx), %edx
	movq	%r9, %rcx
.Lhrdbfw_792:
	testb	%dl, %dl
	jne	.Lhrdbfw_795
.Lhrdbfw_791:
	movb	$0, (%rax)
	addq	$16, %rsp
	popq	%rbx
	ret
.Lhrdbfw_806:
	movb	$0, 32778(%rcx)
	jmp	.Lhrdbfw_791
	.section .rdata,"dr"
.Lhrdbfw_C3:

.byte 67,79,78,0
.Lhrdbfw_C4:

.byte 80,82,78,0
.Lhrdbfw_C5:

.byte 65,85,88,0
.Lhrdbfw_C6:

.byte 78,85,76,0
.Lhrdbfw_C7:

.byte 67,79,78,73,78,36,0
.Lhrdbfw_C8:

.byte 67,79,78,79,85,84,36,0
.Lhrdbfw_C9:

.byte 67,76,79,67,75,36,0
.Lhrdbfw_C10:

.byte 67,79,77,0
.Lhrdbfw_C11:

.byte 76,80,84,0
	.text
	.p2align 4
hrdbfw_path:
	movzbl	(%rcx), %eax
	testb	%al, %al
	je	.Lhrdbfw_885
	pushq	%rdi
	pushq	%rsi
	movq	%rdx, %rsi
	pushq	%rbx
	subq	$32, %rsp
	cmpb	$92, %al
	je	.Lhrdbfw_886
	cmpb	$47, %al
	jne	.Lhrdbfw_813
	cmpb	$47, 1(%rcx)
	je	.Lhrdbfw_816
	movabs	$1152925924128194558, %rdx
	xorl	%ebx, %ebx
	movl	$47, %r8d
	btq	%rax, %rdx
	jnc	.Lhrdbfw_887
	.p2align 4
	.p2align 3
.Lhrdbfw_816:
	xorl	%eax, %eax
.Lhrdbfw_807:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_886:
	xorl	%ebx, %ebx
	cmpb	$92, 1(%rcx)
	je	.Lhrdbfw_816
.Lhrdbfw_820:
	movzbl	%al, %eax
	movl	%eax, %edx
.Lhrdbfw_821:
	movw	%dx, (%rsi,%rbx,2)
	addq	$1, %rbx
	movzbl	(%rcx,%rbx), %eax
	movl	%eax, %r8d
	testb	%al, %al
	je	.Lhrdbfw_888
	cmpq	$259, %rbx
	je	.Lhrdbfw_816
	testb	%al, %al
	js	.Lhrdbfw_816
	cmpb	$60, %al
	jg	.Lhrdbfw_815
.Lhrdbfw_814:
	movabs	$1152925924128194558, %rdx
	btq	%rax, %rdx
	jc	.Lhrdbfw_816
.Lhrdbfw_887:
	cmpb	$58, %al
	jne	.Lhrdbfw_889
	cmpq	$1, %rbx
	jne	.Lhrdbfw_816
	movzbl	(%rcx), %edx
	andl	$-33, %edx
	subl	$65, %edx
	cmpb	$25, %dl
	jbe	.Lhrdbfw_820
	jmp	.Lhrdbfw_816
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_889:
	movl	$92, %edx
	cmpb	$47, %r8b
	je	.Lhrdbfw_821
	jmp	.Lhrdbfw_820
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_813:
	movl	%eax, %r8d
	xorl	%ebx, %ebx
	testb	%al, %al
	js	.Lhrdbfw_816
	cmpb	$60, %al
	jle	.Lhrdbfw_814
.Lhrdbfw_815:
	cmpb	$63, %al
	jle	.Lhrdbfw_890
	cmpb	$124, %al
	je	.Lhrdbfw_816
	jmp	.Lhrdbfw_820
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_890:
	cmpb	$61, %al
	jne	.Lhrdbfw_816
	jmp	.Lhrdbfw_820
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_885:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_888:
	xorl	%eax, %eax
	xorl	%edi, %edi
	movw	%ax, (%rsi,%rbx,2)
	xorl	%eax, %eax
	jmp	.Lhrdbfw_848
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_891:
	addq	$1, %rdi
.Lhrdbfw_827:
	cmpq	%rdi, %rbx
	jb	.Lhrdbfw_829
.Lhrdbfw_848:
	cmpq	%rdi, %rbx
	je	.Lhrdbfw_825
	cmpw	$92, (%rsi,%rdi,2)
	jne	.Lhrdbfw_891
	movq	%rdi, %rdx
	subq	%rax, %rdx
	je	.Lhrdbfw_830
.Lhrdbfw_828:
	movzwl	-2(%rsi,%rdi,2), %ecx
	cmpw	$32, %cx
	je	.Lhrdbfw_831
	cmpw	$46, %cx
	je	.Lhrdbfw_831
	leaq	(%rsi,%rax,2), %rcx
	movzwl	(%rcx), %r8d
.Lhrdbfw_832:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_834
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_893:
	movzwl	(%rcx,%rax,2), %r8d
.Lhrdbfw_834:
	cmpw	$46, %r8w
	je	.Lhrdbfw_892
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_893
	jmp	.Lhrdbfw_838
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_840:
	subq	$1, %rdx
	je	.Lhrdbfw_839
.Lhrdbfw_838:
	cmpw	$32, -2(%rcx,%rdx,2)
	je	.Lhrdbfw_840
.Lhrdbfw_839:
	leaq	.Lhrdbfw_C3(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_816
	leaq	.Lhrdbfw_C4(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_816
	leaq	.Lhrdbfw_C5(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_816
	leaq	.Lhrdbfw_C6(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_816
	leaq	.Lhrdbfw_C7(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_816
	leaq	.Lhrdbfw_C8(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_816
	leaq	.Lhrdbfw_C9(%rip), %r8
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_816
	cmpq	$4, %rdx
	je	.Lhrdbfw_894
	.p2align 4
	.p2align 3
.Lhrdbfw_830:
	leaq	1(%rdi), %rax
	movq	%rax, %rdi
	jmp	.Lhrdbfw_827
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_825:
	movq	%rbx, %rdx
	subq	%rax, %rdx
	jne	.Lhrdbfw_828
.Lhrdbfw_829:
	cmpw	$92, (%rsi)
	je	.Lhrdbfw_816
	movl	$1, %eax
	cmpq	$1, %rbx
	je	.Lhrdbfw_807
	cmpw	$58, 2(%rsi)
	jne	.Lhrdbfw_807
	cmpq	$2, %rbx
	je	.Lhrdbfw_816
	xorl	%eax, %eax
	cmpw	$92, 4(%rsi)
	sete	%al
	jmp	.Lhrdbfw_807
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_831:
	cmpq	$1, %rdx
	je	.Lhrdbfw_895
	cmpq	$2, %rdx
	jne	.Lhrdbfw_816
	addq	%rax, %rax
	leaq	(%rsi,%rax), %rcx
	cmpw	$46, (%rcx)
	jne	.Lhrdbfw_816
	movzwl	2(%rsi,%rax), %r8d
	cmpw	$46, %r8w
	je	.Lhrdbfw_832
	jmp	.Lhrdbfw_816
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_892:
	testq	%rax, %rax
	je	.Lhrdbfw_850
	movq	%rax, %rdx
	jmp	.Lhrdbfw_838
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_895:
	leaq	(%rsi,%rax,2), %rcx
	movzwl	(%rcx), %r8d
	cmpw	$46, %r8w
	jne	.Lhrdbfw_816
	jmp	.Lhrdbfw_832
.Lhrdbfw_850:
	xorl	%edx, %edx
	jmp	.Lhrdbfw_839
.Lhrdbfw_894:
	movzwl	6(%rcx), %eax
	subl	$48, %eax
	cmpw	$9, %ax
	ja	.Lhrdbfw_830
	xorl	%r8d, %r8d
	leaq	.Lhrdbfw_C10(%rip), %r11
.Lhrdbfw_841:
	movzbl	(%r11,%r8), %edx
	testb	%dl, %dl
	je	.Lhrdbfw_852
	movzwl	(%rcx,%r8,2), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpl	$26, %r10d
	cmovb	%r9d, %eax
	cmpl	%eax, %edx
	jne	.Lhrdbfw_852
	addq	$1, %r8
	cmpq	$3, %r8
	jne	.Lhrdbfw_841
	jmp	.Lhrdbfw_816
.Lhrdbfw_852:
	xorl	%r8d, %r8d
	leaq	.Lhrdbfw_C11(%rip), %r11
.Lhrdbfw_845:
	movzbl	(%r11,%r8), %edx
	testb	%dl, %dl
	je	.Lhrdbfw_830
	movzwl	(%rcx,%r8,2), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpl	$26, %r10d
	cmovb	%r9d, %eax
	cmpl	%eax, %edx
	jne	.Lhrdbfw_830
	addq	$1, %r8
	cmpq	$3, %r8
	jne	.Lhrdbfw_845
	jmp	.Lhrdbfw_816
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C12:

.byte 112,97,116,104,32,105,115,32,110,111,116,32,97,32,115,117,112,112,111,114,116,101,100,32,112,108,97,105,110,32,102,105,108,101,32,112,97,116,104,32,40,114,101,115,101,114,118,101,100,32,100,101,118,105,99,101,32,110,97,109,101,32,111,114,32,99,104,97,114,97,99,116,101,114,115,41,0
	.align 8
.Lhrdbfw_C13:

.byte 79,83,32,111,112,101,110,32,102,97,105,108,101,100,32,40,50,61,109,105,115,115,105,110,103,44,32,53,61,97,99,99,101,115,115,32,100,101,110,105,101,100,44,32,51,50,61,97,110,111,116,104,101,114,32,112,114,111,103,114,97,109,32,104,97,115,32,105,116,32,111,112,101,110,41,0
.Lhrdbfw_C14:

.byte 71,101,116,70,105,108,101,83,105,122,101,69,120,32,102,97,105,108,101,100,0
	.align 8
.Lhrdbfw_C15:

.byte 102,105,108,101,32,104,97,115,32,102,101,119,101,114,32,116,104,97,110,32,116,104,101,32,51,51,32,104,101,97,100,101,114,32,98,121,116,101,115,0
.Lhrdbfw_C16:

.byte 102,105,108,101,32,115,105,122,101,32,0
.Lhrdbfw_C17:

.byte 32,101,120,99,101,101,100,115,32,116,104,101,32,49,32,71,105,66,32,108,105,109,105,116,0
	.align 8
.Lhrdbfw_C18:

.byte 102,105,108,101,32,115,105,122,101,32,105,115,32,110,111,116,32,97,32,119,104,111,108,101,32,110,117,109,98,101,114,32,111,102,32,112,97,103,101,115,0
	.align 8
.Lhrdbfw_C19:

.byte 111,117,116,32,111,102,32,109,101,109,111,114,121,32,115,110,97,112,115,104,111,116,116,105,110,103,32,116,104,101,32,102,105,108,101,0
.Lhrdbfw_C20:

.byte 79,83,32,114,101,97,100,32,102,97,105,108,101,100,0
	.align 8
.Lhrdbfw_C21:

.byte 102,105,108,101,32,99,104,97,110,103,101,100,32,115,105,122,101,32,119,104,105,108,101,32,98,101,105,110,103,32,114,101,97,100,0
	.text
	.p2align 4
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
	je	.Lhrdbfw_936
	cmpl	$2, %r13d
	je	.Lhrdbfw_918
	xorl	%r8d, %r8d
	movl	$-2147483648, %edx
	cmpl	$1, %r13d
	movl	$-1073741824, %eax
	cmove	%eax, %edx
.Lhrdbfw_899:
	movq	%rbx, %rcx
	movl	$128, 40(%rsp)
	xorl	%r9d, %r9d
	movq	$0, 48(%rsp)
	movl	$3, 32(%rsp)
	call CreateFileW
	movq	%rax, %rbx
	cmpq	$-1, %rax
	je	.Lhrdbfw_937
	movq	%rax, (%r12)
	leaq GetFileSizeEx(%rip), %r15
	leaq	80(%rsp), %rdx
	movq	%rax, %rcx
	call	*%r15
	testl	%eax, %eax
	je	.Lhrdbfw_938
	movq	80(%rsp), %rcx
	cmpq	48(%rbp), %rcx
	jl	.Lhrdbfw_939
	cmpq	$1073741824, %rcx
	jg	.Lhrdbfw_940
	movl	56(%rbp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_906
	movq	%rcx, %rax
	movl	56(%rbp), %r8d
	cqto
	idivq	%r8
	testq	%rdx, %rdx
	jne	.Lhrdbfw_941
.Lhrdbfw_906:
	movq	%rcx, %rdx
	movq	%rcx, (%rsi)
	xorl	%ecx, %ecx
	movl	$4, %r9d
	movl	$12288, %r8d
	call VirtualAlloc
	movq	%rax, (%rdi)
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.Lhrdbfw_907
	movq	(%rsi), %r8
	leaq ReadFile(%rip), %r12
	leaq	76(%rsp), %r13
	testq	%r8, %r8
	je	.Lhrdbfw_909
	leaq ReadFile(%rip), %r12
	xorl	%r14d, %r14d
	leaq	76(%rsp), %r13
	jmp	.Lhrdbfw_908
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_913:
	movl	76(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_935
	movq	(%rsi), %r8
	movl	%eax, %edx
	movq	%r8, %rax
	subq	%r14, %rax
	cmpq	%rdx, %rax
	jb	.Lhrdbfw_942
	addq	%rdx, %r14
	cmpq	%r8, %r14
	jnb	.Lhrdbfw_909
	movq	(%rdi), %rdx
.Lhrdbfw_908:
	addq	%r14, %rdx
	subl	%r14d, %r8d
	movq	%r13, %r9
	movq	%rbx, %rcx
	movl	$0, 76(%rsp)
	movq	$0, 32(%rsp)
	call	*%r12
	testl	%eax, %eax
	jne	.Lhrdbfw_913
	call GetLastError
	testl	%eax, %eax
	je	.Lhrdbfw_913
	.p2align 4
	.p2align 3
.Lhrdbfw_935:
	movl	%eax, %edx
	leaq	.Lhrdbfw_C20(%rip), %rcx
	call	hrdbfw_local_werr
.Lhrdbfw_898:
	movl	$7, %esi
.Lhrdbfw_896:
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
.Lhrdbfw_918:
	movl	$3, %r8d
	movl	$-2147483648, %edx
	jmp	.Lhrdbfw_899
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_940:
	leaq	.Lhrdbfw_C16(%rip), %rcx
	call	hrdbfw_local_fset
	movq	80(%rsp), %rcx
	call	hrdbfw_local_fdec
	leaq	.Lhrdbfw_C17(%rip), %rcx
	call	hrdbfw_local_fcat
.Lhrdbfw_904:
	movl	$1, %esi
	jmp	.Lhrdbfw_896
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_939:
	leaq	.Lhrdbfw_C15(%rip), %rcx
	call	hrdbfw_local_fset
	jmp	.Lhrdbfw_904
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_936:
	leaq	.Lhrdbfw_C12(%rip), %rcx
	call	hrdbfw_local_fset
	jmp	.Lhrdbfw_898
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_909:
	movl	$0, 76(%rsp)
	leaq	75(%rsp), %rdx
	movq	%r13, %r9
	movq	%rbx, %rcx
	movq	$0, 32(%rsp)
	movl	$1, %r8d
	call	*%r12
	testl	%eax, %eax
	je	.Lhrdbfw_943
	movl	76(%rsp), %esi
	testl	%esi, %esi
	jne	.Lhrdbfw_917
	leaq	88(%rsp), %rdx
	movq	%rbx, %rcx
	call	*%r15
	testl	%eax, %eax
	je	.Lhrdbfw_917
	movq	80(%rsp), %rax
	cmpq	%rax, 88(%rsp)
	je	.Lhrdbfw_896
.Lhrdbfw_917:
	leaq	.Lhrdbfw_C21(%rip), %rcx
	call	hrdbfw_local_fset
	jmp	.Lhrdbfw_898
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_942:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_935
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_938:
	call GetLastError
	leaq	.Lhrdbfw_C14(%rip), %rcx
	movl	%eax, %edx
	call	hrdbfw_local_werr
	jmp	.Lhrdbfw_898
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_937:
	call GetLastError
	leaq	.Lhrdbfw_C13(%rip), %rcx
	movl	%eax, %edx
	call	hrdbfw_local_werr
	jmp	.Lhrdbfw_898
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_941:
	leaq	.Lhrdbfw_C18(%rip), %rcx
	call	hrdbfw_local_fset
	jmp	.Lhrdbfw_904
.Lhrdbfw_907:
	leaq	.Lhrdbfw_C19(%rip), %rcx
	movl	$8, %esi
	call	hrdbfw_local_fset
	jmp	.Lhrdbfw_896
.Lhrdbfw_943:
	call GetLastError
	jmp	.Lhrdbfw_935
	.p2align 4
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
	jne	.Lhrdbfw_951
	movl	%edi, 76(%rbx)
	testl	%edi, %edi
	jne	.Lhrdbfw_947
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
	jne	.Lhrdbfw_949
	movl	16(%rbp), %ecx
	movq	48(%rbx), %rax
	movl	$1024, %r8d
	leaq	0(,%rcx,8), %r12
.Lhrdbfw_952:
	movl	$4, %esi
	cmpq	$67108864, %r12
	ja	.Lhrdbfw_949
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
	call VirtualAlloc
	movq	%rax, 40(%rbx)
	testq	%rax, %rax
	je	.Lhrdbfw_956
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
	je	.Lhrdbfw_944
	cmpl	$5, %eax
	sete	%sil
	movzbl	%sil, %esi
	leal	1(%rsi,%rsi), %esi
	.p2align 4
	.p2align 3
.Lhrdbfw_949:
	movq	%rbx, %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_951
.Lhrdbfw_944:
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
.Lhrdbfw_947:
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
	jne	.Lhrdbfw_949
	movl	16(%rbp), %ecx
	movq	48(%rbx), %rax
	movl	$512, %r8d
	leaq	0(,%rcx,8), %r12
	jmp	.Lhrdbfw_952
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_951:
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
.Lhrdbfw_956:
	movl	$8, %esi
	jmp	.Lhrdbfw_949
	.p2align 4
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
	je	.Lhrdbfw_967
	cmpq	$0, 32(%rcx)
	je	.Lhrdbfw_967
	cmpq	$0, 48(%rcx)
	jne	.Lhrdbfw_1001
.Lhrdbfw_967:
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
.Lhrdbfw_1001:
	leaq	80(%rsp), %rsi
	movq	%rdx, %rcx
	movq	%rsi, %rdx
	call	hrdbfw_path
	testl	%eax, %eax
	je	.Lhrdbfw_975
	movq	64(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_970
	movq	$0, 64(%rbx)
	call CloseHandle
.Lhrdbfw_970:
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	movl	$1073741824, %edx
	movq	%rsi, %rcx
	movq	$0, 48(%rsp)
	movl	$128, 40(%rsp)
	movl	$3, 32(%rsp)
	call CreateFileW
	movq	%rax, %rdi
	cmpq	$-1, %rax
	je	.Lhrdbfw_975
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	xorl	%edx, %edx
	movq	%rax, %rcx
	call SetFilePointerEx
	testl	%eax, %eax
	je	.Lhrdbfw_1000
	leaq SetEndOfFile(%rip), %r14
	movq	%rdi, %rcx
	call	*%r14
	testl	%eax, %eax
	je	.Lhrdbfw_1000
	movq	48(%rbx), %r8
	testq	%r8, %r8
	je	.Lhrdbfw_974
	leaq WriteFile(%rip), %r12
	xorl	%esi, %esi
	leaq	76(%rsp), %r13
	jmp	.Lhrdbfw_973
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1002:
	movl	76(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1000
	movq	48(%rbx), %r8
	addq	%rax, %rsi
	cmpq	%r8, %rsi
	jnb	.Lhrdbfw_974
.Lhrdbfw_973:
	movq	32(%rbx), %rdx
	subl	%esi, %r8d
	movq	%r13, %r9
	movq	%rdi, %rcx
	movl	$0, 76(%rsp)
	movq	$0, 32(%rsp)
	addq	%rsi, %rdx
	call	*%r12
	testl	%eax, %eax
	jne	.Lhrdbfw_1002
.Lhrdbfw_1000:
	movq	%rdi, %rcx
	call CloseHandle
.Lhrdbfw_975:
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
.Lhrdbfw_974:
	movq	%rdi, %rcx
	call	*%r14
	testl	%eax, %eax
	je	.Lhrdbfw_1000
	movq	%rdi, %rcx
	call CloseHandle
	testl	%eax, %eax
	je	.Lhrdbfw_975
	movl	$0, 72(%rbx)
	jmp	.Lhrdbfw_967
	.p2align 4
	.globl	hrdbf_close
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
hrdbf_top:
	cmpb	$0, 40(%rcx)
	movl	$6, %eax
	je	.Lhrdbfw_1004
	movl	16(%rcx), %eax
	movq	$1, 24(%rcx)
	testl	%eax, %eax
	sete	%al
	movb	%al, 39(%rcx)
	movb	%al, 38(%rcx)
	xorl	%eax, %eax
.Lhrdbfw_1004:
	ret
	.p2align 4
	.globl	hrdbf_skip
hrdbf_skip:
	movq	%rcx, %rax
	movl	$6, %ecx
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_1007
	testq	%rdx, %rdx
	je	.Lhrdbfw_1009
	movb	$0, 38(%rax)
	movq	24(%rax), %r8
	jle	.Lhrdbfw_1010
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
.Lhrdbfw_1015:
	movl	$1, %edx
	testl	%r9d, %r9d
	jne	.Lhrdbfw_1024
	movb	%dl, 39(%rax)
.Lhrdbfw_1009:
	xorl	%ecx, %ecx
.Lhrdbfw_1007:
	movl	%ecx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1010:
	movq	%rdx, %rcx
	negq	%rcx
	cmpq	%r8, %rcx
	jb	.Lhrdbfw_1013
	xorl	%edx, %edx
	movq	$1, 24(%rax)
	movb	$1, 38(%rax)
	movb	%dl, 39(%rax)
	jmp	.Lhrdbfw_1009
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1024:
	cmpq	24(%rax), %r9
	setb	%dl
	movb	%dl, 39(%rax)
	jmp	.Lhrdbfw_1009
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1013:
	addq	%r8, %rdx
	movl	16(%rax), %r9d
	movq	%rdx, 24(%rax)
	jmp	.Lhrdbfw_1015
	.p2align 4
	.globl	hrdbf_get
hrdbf_get:
	movl	$85, %eax
	movb	$0, 28(%r8)
	movw	%ax, (%r8)
	movl	$6, %eax
	movb	$0, 2(%r8)
	movq	$0, 8(%r8)
	movq	$0, 16(%r8)
	movl	$0, 24(%r8)
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_1101
	testl	%edx, %edx
	je	.Lhrdbfw_1102
	movzwl	36(%rcx), %eax
	cmpl	%edx, %eax
	jb	.Lhrdbfw_1102
	leal	-1(%rdx), %eax
	salq	$4, %rax
	leaq	(%rcx,%rax), %rdx
	movzbl	53(%rdx), %eax
	movb	%al, (%r8)
	movzbl	54(%rdx), %eax
	movb	%al, 1(%r8)
	movzbl	55(%rdx), %r9d
	movb	%r9b, 2(%r8)
	movq	24(%rcx), %rax
	movl	16(%rcx), %r10d
	cmpq	%rax, %r10
	jb	.Lhrdbfw_1102
	movzwl	34(%rcx), %r10d
	subq	$1, %rax
	movzwl	56(%rdx), %r11d
	imulq	%r10, %rax
	movzwl	32(%rcx), %r10d
	addq	%r11, %r10
	addq	%r10, %rax
	addq	(%rcx), %rax
	movzbl	53(%rdx), %ecx
	cmpb	$67, %cl
	je	.Lhrdbfw_1104
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	cmpb	$78, %cl
	je	.Lhrdbfw_1105
	movzbl	(%rax), %edx
	cmpb	$68, %cl
	je	.Lhrdbfw_1106
	leal	-84(%rdx), %eax
	cmpb	$37, %al
	ja	.Lhrdbfw_1053
	movabs	$141733920801, %rcx
	btq	%rax, %rcx
	jnc	.Lhrdbfw_1054
	movb	$1, 28(%r8)
.Lhrdbfw_1028:
	xorl	%eax, %eax
.Lhrdbfw_1025:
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
.Lhrdbfw_1104:
	movq	%rax, 8(%r8)
	.p2align 4
	.p2align 3
.Lhrdbfw_1102:
	xorl	%eax, %eax
.Lhrdbfw_1101:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1054:
	andl	$-41, %edx
	cmpb	$70, %dl
	je	.Lhrdbfw_1028
.Lhrdbfw_1075:
	movl	$5, %eax
	jmp	.Lhrdbfw_1025
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1053:
	movl	%edx, %eax
	andl	$-41, %eax
	cmpb	$70, %al
	je	.Lhrdbfw_1028
	movzbl	%dl, %eax
	cmpb	$63, %dl
	je	.Lhrdbfw_1028
	cmpl	$32, %eax
	je	.Lhrdbfw_1028
	jmp	.Lhrdbfw_1075
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1105:
	movzbl	54(%rdx), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_1028
	movq	%rax, %r10
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_1032
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1033:
	addl	$1, %ecx
	addq	$1, %r10
	cmpl	%ecx, %edx
	je	.Lhrdbfw_1028
.Lhrdbfw_1032:
	cmpb	$32, (%r10)
	je	.Lhrdbfw_1033
	jmp	.Lhrdbfw_1035
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1057:
	movl	%r10d, %edx
.Lhrdbfw_1035:
	cmpl	%edx, %ecx
	jnb	.Lhrdbfw_1034
	leal	-1(%rdx), %r11d
	cmpb	$32, (%rax,%r11)
	movq	%r11, %r10
	je	.Lhrdbfw_1057
.Lhrdbfw_1036:
	movabs	$9223372036854775807, %r12
	movl	%ecx, %r10d
	xorl	%ebp, %ebp
	movzbl	(%rax,%r10), %r10d
	leal	-43(%r10), %r11d
	andl	$253, %r11d
	jne	.Lhrdbfw_1037
	addl	$1, %ecx
	cmpb	$45, %r10b
	jne	.Lhrdbfw_1037
	movl	$1, %ebp
	addq	$1, %r12
.Lhrdbfw_1037:
	cmpl	%edx, %ecx
	jnb	.Lhrdbfw_1075
	movl	%ecx, %r10d
	subl	$1, %edx
	xorl	%edi, %edi
	xorl	%ebx, %ebx
	subl	%ecx, %edx
	leaq	(%rax,%r10), %r11
	xorl	%esi, %esi
	movabs	$-3689348814741910323, %r13
	leaq	1(%rax,%r10), %rax
	leaq	(%rdx,%rax), %rcx
	xorl	%edx, %edx
	jmp	.Lhrdbfw_1042
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1108:
	testl	%esi, %esi
	jne	.Lhrdbfw_1041
	movl	$1, %esi
.Lhrdbfw_1038:
	addq	$1, %r11
	cmpq	%rcx, %r11
	je	.Lhrdbfw_1107
.Lhrdbfw_1042:
	movzbl	(%r11), %eax
	movq	%rax, %r10
	cmpb	$46, %al
	je	.Lhrdbfw_1108
.Lhrdbfw_1041:
	subl	$48, %eax
	cmpl	$9, %eax
	ja	.Lhrdbfw_1075
.Lhrdbfw_1109:
	movl	%eax, %r14d
	movq	%r12, %rdx
	subq	%r14, %rdx
	movq	%rdx, %rax
	mulq	%r13
	shrq	$3, %rdx
	cmpq	%rbx, %rdx
	jb	.Lhrdbfw_1067
	leaq	(%rbx,%rbx,4), %rax
	leaq	-48(%r10,%rax,2), %rbx
	testl	%esi, %esi
	je	.Lhrdbfw_1064
	addq	$1, %r11
	addl	$1, %edi
	cmpq	%rcx, %r11
	je	.Lhrdbfw_1040
	movzbl	(%r11), %r10d
	movzbl	%r10b, %eax
	subl	$48, %eax
	cmpl	$9, %eax
	jbe	.Lhrdbfw_1109
	jmp	.Lhrdbfw_1075
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1064:
	movl	$1, %edx
	jmp	.Lhrdbfw_1038
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1106:
	leaq	8(%rax), %rcx
	movq	%rax, %rdx
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_1050:
	cmpb	$32, (%rdx)
	jne	.Lhrdbfw_1070
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.Lhrdbfw_1050
	jmp	.Lhrdbfw_1028
.Lhrdbfw_1070:
	xorl	%r9d, %r9d
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1049:
	movzbl	(%rax), %edx
	leal	-48(%rdx), %r10d
	cmpb	$9, %r10b
	ja	.Lhrdbfw_1075
	leal	(%r9,%r9,4), %r9d
	addq	$1, %rax
	leal	-48(%rdx,%r9,2), %r9d
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_1049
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
	ja	.Lhrdbfw_1025
	cmpl	$9999, %r9d
	jbe	.Lhrdbfw_1025
	testl	%r11d, %r11d
	je	.Lhrdbfw_1025
	leaq	hrdbfw_local_days.1(%rip), %rax
	movzbl	(%rax,%rcx), %ebx
	cmpl	$2, %edx
	je	.Lhrdbfw_1110
.Lhrdbfw_1051:
	movl	$5, %eax
	cmpl	%r11d, %ebx
	jb	.Lhrdbfw_1025
	movl	%r9d, 24(%r8)
	jmp	.Lhrdbfw_1028
.Lhrdbfw_1107:
	movl	$5, %eax
	testl	%edx, %edx
	je	.Lhrdbfw_1025
.Lhrdbfw_1040:
	movl	$5, %eax
	cmpl	%edi, %r9d
	jb	.Lhrdbfw_1025
	movabs	$922337203685477580, %rcx
	leal	1(%rdi), %eax
	cmpl	%r9d, %edi
	jb	.Lhrdbfw_1044
	jmp	.Lhrdbfw_1111
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1113:
	leaq	(%rbx,%rbx,4), %rbx
	leal	1(%rax), %edx
	addq	%rbx, %rbx
	cmpl	%eax, %r9d
	je	.Lhrdbfw_1112
	movl	%edx, %eax
.Lhrdbfw_1044:
	cmpq	%rbx, %rcx
	jnb	.Lhrdbfw_1113
.Lhrdbfw_1067:
	movl	$4, %eax
	jmp	.Lhrdbfw_1025
.Lhrdbfw_1034:
	cmpl	%ecx, %edx
	jne	.Lhrdbfw_1036
	jmp	.Lhrdbfw_1028
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1112:
	testl	%ebp, %ebp
	jne	.Lhrdbfw_1055
.Lhrdbfw_1046:
	movq	%rbx, %rax
.Lhrdbfw_1047:
	movq	%rax, 16(%r8)
	jmp	.Lhrdbfw_1028
.Lhrdbfw_1110:
	movl	$3518437209, %eax
	movq	%r10, %rcx
	imulq	%rax, %rcx
	shrq	$45, %rcx
	testb	$3, %cl
	jne	.Lhrdbfw_1051
	movl	$100, %r10d
	movl	%ecx, %eax
	xorl	%edx, %edx
	divl	%r10d
	testl	%edx, %edx
	jne	.Lhrdbfw_1052
	movl	$400, %r10d
	movl	%ecx, %eax
	xorl	%edx, %edx
	divl	%r10d
	testl	%edx, %edx
	jne	.Lhrdbfw_1051
.Lhrdbfw_1052:
	addl	$1, %ebx
	jmp	.Lhrdbfw_1051
.Lhrdbfw_1111:
	testl	%ebp, %ebp
	je	.Lhrdbfw_1046
	movl	$1, %edx
	movq	%rbx, %rax
	salq	$63, %rdx
	cmpq	%rdx, %rbx
	je	.Lhrdbfw_1047
.Lhrdbfw_1055:
	movq	%rbx, %rax
	negq	%rax
	jmp	.Lhrdbfw_1047
	.section .rdata,"dr"
.Lhrdbfw_C22:

.byte 104,98,99,58,32,68,66,70,32,110,111,32,119,111,114,107,97,114,101,97,32,105,115,32,111,112,101,110,10,0
	.align 8
.Lhrdbfw_C23:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,100,101,99,111,100,105,110,103,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C24:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
hrdbfw_app_get_ord:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rsi
	pushq	%rbx
	movq	%rcx, %rbx
	leaq	hrdbf_wa_tab(%rip), %rcx
	andq	$-16, %rsp
	subq	$320, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	addq	%rax, %rcx
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_1137
	testq	%rdx, %rdx
	jle	.Lhrdbfw_1126
	movzwl	36(%rcx), %eax
	cmpq	%rdx, %rax
	jge	.Lhrdbfw_1138
.Lhrdbfw_1126:
	movl	$1, %edx
	xorl	%eax, %eax
.Lhrdbfw_1116:
	movq	%rax, 8(%rbx)
	movq	%rbx, %rax
	movq	%rdx, (%rbx)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1138:
	movq	%r8, %rsi
	leaq	32(%rsp), %r8
	call	hrdbf_get
	movzbl	33(%rsp), %r8d
	testl	%eax, %eax
	jne	.Lhrdbfw_1139
	movzbl	32(%rsp), %eax
	cmpb	$67, %al
	je	.Lhrdbfw_1140
	cmpb	$78, %al
	je	.Lhrdbfw_1141
	cmpb	$68, %al
	je	.Lhrdbfw_1142
	movzbl	60(%rsp), %eax
	movl	$3, %edx
	jmp	.Lhrdbfw_1116
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1140:
	movq	40(%rsp), %rcx
	movzbl	%r8b, %edx
	testq	%rcx, %rcx
	je	.Lhrdbfw_1143
.Lhrdbfw_1119:
	call	*%rsi
	testq	%rax, %rax
	je	.Lhrdbfw_1144
	movl	$4, %edx
	jmp	.Lhrdbfw_1116
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1141:
	movzbl	34(%rsp), %edx
	salq	$16, %r8
	movq	48(%rsp), %rax
	salq	$8, %rdx
	orq	%r8, %rdx
	orq	$12, %rdx
	jmp	.Lhrdbfw_1116
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1142:
	movl	56(%rsp), %eax
	movl	$11, %edx
	jmp	.Lhrdbfw_1116
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1143:
	leaq	64(%rsp), %rcx
	movq	%rcx, %rax
	leaq	(%rcx,%rdx), %r9
	testb	%r8b, %r8b
	je	.Lhrdbfw_1119
	testb	$1, %r9b
	je	.Lhrdbfw_1121
	leaq	65(%rsp), %rax
	movb	$32, (%rcx)
	cmpq	%r9, %rax
	je	.Lhrdbfw_1119
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_1121:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%r9, %rax
	jne	.Lhrdbfw_1121
	jmp	.Lhrdbfw_1119
.Lhrdbfw_1137:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_1139:
	leaq	.Lhrdbfw_C23(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_1144:
	leaq	.Lhrdbfw_C24(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_deleted
hrdbf_deleted:
	cmpb	$0, 40(%rcx)
	movl	$6, %eax
	je	.Lhrdbfw_1145
	movq	24(%rcx), %rax
	movl	16(%rcx), %r9d
	xorl	%r8d, %r8d
	cmpq	%rax, %r9
	jb	.Lhrdbfw_1147
	movzwl	34(%rcx), %r8d
	subq	$1, %rax
	imulq	%r8, %rax
	movzwl	32(%rcx), %r8d
	addq	(%rcx), %rax
	cmpb	$42, (%rax,%r8)
	sete	%r8b
.Lhrdbfw_1147:
	movb	%r8b, (%rdx)
	xorl	%eax, %eax
.Lhrdbfw_1145:
	ret
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C25:

.byte 39,32,110,117,109,101,114,105,99,32,99,111,110,116,101,110,116,32,111,118,101,114,102,108,111,119,115,32,105,110,116,54,52,0
	.align 8
.Lhrdbfw_C26:

.byte 39,32,99,111,110,116,101,110,116,32,105,115,32,110,111,116,32,118,97,108,105,100,32,102,111,114,32,105,116,115,32,116,121,112,101,0
.Lhrdbfw_C27:

.byte 118,101,114,115,105,111,110,32,98,121,116,101,32,48,120,0
	.align 8
.Lhrdbfw_C28:

.byte 32,105,115,32,110,111,116,32,48,120,48,51,32,40,100,66,65,83,69,32,73,73,73,32,116,97,98,108,101,32,119,105,116,104,111,117,116,32,109,101,109,111,59,32,48,120,56,51,47,48,120,70,53,32,99,97,114,114,121,32,97,32,109,101,109,111,32,102,105,108,101,41,0
.Lhrdbfw_C29:

.byte 105,109,112,108,97,117,115,105,98,108,101,32,104,101,97,100,101,114,32,108,101,110,103,116,104,32,0
.Lhrdbfw_C30:

.byte 32,111,114,32,114,101,99,111,114,100,32,108,101,110,103,116,104,32,0
.Lhrdbfw_C31:

.byte 32,102,111,114,32,102,105,108,101,32,115,105,122,101,32,0
.Lhrdbfw_C32:

.byte 102,105,101,108,100,32,100,101,115,99,114,105,112,116,111,114,32,0
	.align 8
.Lhrdbfw_C33:

.byte 32,116,114,117,110,99,97,116,101,100,32,98,101,102,111,114,101,32,101,110,100,32,111,102,32,104,101,97,100,101,114,0
	.align 8
.Lhrdbfw_C34:

.byte 109,111,114,101,32,116,104,97,110,32,50,48,52,54,32,102,105,101,108,100,32,100,101,115,99,114,105,112,116,111,114,115,0
.Lhrdbfw_C35:

.byte 32,104,97,115,32,97,110,32,101,109,112,116,121,32,110,97,109,101,0
.Lhrdbfw_C36:

.byte 100,117,112,108,105,99,97,116,101,32,102,105,101,108,100,32,110,97,109,101,32,39,0
.Lhrdbfw_C37:

.byte 39,0
.Lhrdbfw_C38:

.byte 102,105,101,108,100,32,39,0
.Lhrdbfw_C39:

.byte 39,32,104,97,115,32,122,101,114,111,32,119,105,100,116,104,0
.Lhrdbfw_C40:

.byte 67,32,102,105,101,108,100,32,39,0
.Lhrdbfw_C41:

.byte 39,32,100,101,99,108,97,114,101,115,32,100,101,99,105,109,97,108,115,0
.Lhrdbfw_C42:

.byte 78,32,102,105,101,108,100,32,39,0
.Lhrdbfw_C43:

.byte 39,32,119,105,100,116,104,32,0
.Lhrdbfw_C44:

.byte 32,47,32,100,101,99,105,109,97,108,115,32,0
.Lhrdbfw_C45:

.byte 32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,0
.Lhrdbfw_C46:

.byte 76,32,102,105,101,108,100,32,39,0
	.align 8
.Lhrdbfw_C47:

.byte 39,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,49,32,119,105,116,104,32,110,111,32,100,101,99,105,109,97,108,115,0
.Lhrdbfw_C48:

.byte 68,32,102,105,101,108,100,32,39,0
	.align 8
.Lhrdbfw_C49:

.byte 39,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,56,32,119,105,116,104,32,110,111,32,100,101,99,105,109,97,108,115,0
.Lhrdbfw_C50:

.byte 39,32,104,97,115,32,117,110,115,117,112,112,111,114,116,101,100,32,116,121,112,101,32,39,0
.Lhrdbfw_C51:

.byte 39,32,40,111,110,108,121,32,67,47,78,47,68,47,76,44,32,110,111,32,109,101,109,111,41,0
	.align 8
.Lhrdbfw_C52:

.byte 102,105,101,108,100,32,119,105,100,116,104,115,32,101,120,99,101,101,100,32,116,104,101,32,54,53,53,51,53,32,114,101,99,111,114,100,32,108,105,109,105,116,0
	.align 8
.Lhrdbfw_C53:

.byte 102,105,101,108,100,32,100,101,115,99,114,105,112,116,111,114,115,32,110,111,116,32,116,101,114,109,105,110,97,116,101,100,32,98,121,32,48,120,48,68,0
.Lhrdbfw_C54:

.byte 116,97,98,108,101,32,100,101,99,108,97,114,101,115,32,110,111,32,102,105,101,108,100,115,0
	.align 8
.Lhrdbfw_C55:

.byte 102,105,101,108,100,32,119,105,100,116,104,115,32,112,108,117,115,32,100,101,108,101,116,101,32,102,108,97,103,32,115,117,109,32,116,111,32,0
.Lhrdbfw_C56:

.byte 32,98,117,116,32,104,101,97,100,101,114,32,114,101,99,111,114,100,32,108,101,110,103,116,104,32,105,115,32,0
	.align 8
.Lhrdbfw_C57:

.byte 110,111,110,122,101,114,111,32,98,121,116,101,32,98,101,116,119,101,101,110,32,102,105,101,108,100,32,100,101,115,99,114,105,112,116,111,114,115,32,97,110,100,32,104,101,97,100,101,114,32,101,110,100,0
.Lhrdbfw_C58:

.byte 104,101,97,100,101,114,32,114,101,99,111,114,100,32,99,111,117,110,116,32,0
.Lhrdbfw_C59:

.byte 32,101,120,99,101,101,100,115,32,116,104,101,32,0
.Lhrdbfw_C60:

.byte 32,114,101,99,111,114,100,115,32,112,104,121,115,105,99,97,108,108,121,32,112,114,101,115,101,110,116,0
	.align 8
.Lhrdbfw_C61:

.byte 117,110,101,120,112,101,99,116,101,100,32,116,114,97,105,108,105,110,103,32,98,121,116,101,115,32,97,102,116,101,114,32,116,104,101,32,108,97,115,116,32,114,101,99,111,114,100,32,40,110,111,32,48,120,49,65,32,116,101,114,109,105,110,97,116,111,114,41,0
.Lhrdbfw_C62:

.byte 114,101,99,111,114,100,32,0
.Lhrdbfw_C63:

.byte 32,104,97,115,32,100,101,108,101,116,101,32,102,108,97,103,32,48,120,0
.Lhrdbfw_C64:

.byte 32,40,101,120,112,101,99,116,101,100,32,115,112,97,99,101,32,111,114,32,39,42,39,41,0
.Lhrdbfw_C65:

.byte 32,102,105,101,108,100,32,39,0
	.align 8
.Lhrdbfw_C66:

.byte 32,40,108,111,103,105,99,97,108,32,98,121,116,101,32,109,117,115,116,32,98,101,32,84,47,70,47,89,47,78,47,63,47,115,112,97,99,101,41,0
.Lhrdbfw_C67:

.byte 32,105,110,115,105,100,101,32,97,32,100,101,108,101,116,101,100,32,114,101,99,111,114,100,0
	.text
	.p2align 4
	.globl	hrdbf_open
hrdbf_open:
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
	subq	$112, %rsp
	movb	$0, 32778(%rcx)
	movb	$0, hrdbf_open_tmp+32778(%rip)
	movq	$0, (%rcx)
	movq	$0, 8(%rcx)
	movl	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	movl	$16842752, 36(%rcx)
	movb	$0, 40(%rcx)
	movq	$0, hrdbf_open_tmp(%rip)
	movq	$0, hrdbf_open_tmp+8(%rip)
	movl	$0, hrdbf_open_tmp+16(%rip)
	movq	$0, hrdbf_open_tmp+24(%rip)
	movl	$16842752, hrdbf_open_tmp+36(%rip)
	movb	$0, hrdbf_open_tmp+40(%rip)
	cmpq	$32, %r8
	jbe	.Lhrdbfw_1226
	cmpb	$3, (%rdx)
	movq	%rdx, %rsi
	jne	.Lhrdbfw_1227
	movzwl	8(%rdx), %r12d
	movq	%r8, %rdi
	movw	%r12w, hrdbf_open_tmp+32(%rip)
	movzwl	10(%rdx), %eax
	movw	%ax, hrdbf_open_tmp+34(%rip)
	movl	4(%rdx), %r14d
	movl	%r14d, hrdbf_open_tmp+16(%rip)
	cmpw	$32, %r12w
	jbe	.Lhrdbfw_1155
	movzwl	%r12w, %r8d
	cmpq	%r8, %rdi
	jb	.Lhrdbfw_1155
	testl	%eax, %eax
	je	.Lhrdbfw_1155
	movq	%r8, %rcx
	movl	%eax, 48(%rsp)
	leaq	32(%rsi), %rdx
	movl	$32, %r15d
	andl	$65504, %ecx
	movl	%r14d, 52(%rsp)
	movq	%rsi, %r14
	leaq	hrdbf_open_tmp(%rip), %r13
	movw	%r12w, 46(%rsp)
	movq	%rcx, 64(%rsp)
	movl	$1, %ecx
	movq	%rdi, 32(%rbp)
	movl	%ecx, %edi
.Lhrdbfw_1180:
	cmpb	$13, (%rdx)
	je	.Lhrdbfw_1228
	movq	64(%rsp), %rax
	cmpq	%rax, %r15
	je	.Lhrdbfw_1229
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	cmpw	$2046, %ax
	je	.Lhrdbfw_1230
	leal	1(%rax), %esi
	movzwl	%ax, %ecx
	salq	$4, %rax
	movw	%si, hrdbf_open_tmp+36(%rip)
	leaq	0(%r13,%rax), %r10
	movq	%rax, 72(%rsp)
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1164:
	movzbl	(%rdx,%rax), %r9d
	movb	%r9b, 42(%r10,%rax)
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbfw_1164
	movq	%rcx, %rax
	salq	$4, %rax
	movzbl	42(%rax,%r13), %r12d
	testb	%r12b, %r12b
	je	.Lhrdbfw_1231
	xorl	%r11d, %r11d
	movzwl	%si, %esi
	movq	%r8, 56(%rsp)
	leaq	hrdbf_open_tmp(%rip), %r9
	addl	$1, %r11d
	cmpl	%esi, %r11d
	jnb	.Lhrdbfw_1232
	.p2align 4
	.p2align 3
.Lhrdbfw_1199:
	movl	%r12d, %r8d
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1169
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1234:
	movzbl	42(%r10,%rax), %r8d
.Lhrdbfw_1169:
	cmpb	%r8b, 42(%r9,%rax)
	jne	.Lhrdbfw_1233
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbfw_1234
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C36(%rip), %rdx
	call	hrdbfw_local_dset
	movq	72(%rsp), %rax
	movq	%rbx, %rcx
	leaq	42(%r13,%rax), %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C37(%rip), %rdx
	call	hrdbfw_local_dcat
	jmp	.Lhrdbfw_1152
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1155:
	leaq	.Lhrdbfw_C29(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movzwl	hrdbf_open_tmp+32(%rip), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C30(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movzwl	hrdbf_open_tmp+34(%rip), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C31(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movq	%rdi, %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
.Lhrdbfw_1152:
	movl	$1, %eax
.Lhrdbfw_1150:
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
.Lhrdbfw_1233:
	addl	$1, %r11d
	addq	$16, %r9
	cmpl	%esi, %r11d
	jb	.Lhrdbfw_1199
.Lhrdbfw_1232:
	leaq	2(%rcx), %r9
	movzbl	11(%rdx), %r10d
	movq	56(%rsp), %r8
	salq	$4, %r9
	addq	%r13, %r9
	movb	%r10b, 21(%r9)
	movzbl	16(%rdx), %eax
	movb	%al, 22(%r9)
	movzbl	17(%rdx), %r11d
	movw	%di, 24(%r9)
	movb	%r11b, 23(%r9)
	testb	%al, %al
	je	.Lhrdbfw_1235
	cmpb	$67, %r10b
	je	.Lhrdbfw_1236
	cmpb	$78, %r10b
	je	.Lhrdbfw_1237
	cmpb	$76, %r10b
	je	.Lhrdbfw_1238
	cmpb	$68, %r10b
	jne	.Lhrdbfw_1177
	cmpw	$8, 22(%r9)
	je	.Lhrdbfw_1172
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C48(%rip), %rdx
	call	hrdbfw_local_dset
	movq	72(%rsp), %rax
	movq	%rbx, %rcx
	leaq	42(%r13,%rax), %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C49(%rip), %rdx
	call	hrdbfw_local_dcat
	jmp	.Lhrdbfw_1152
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1226:
	leaq	.Lhrdbfw_C15(%rip), %rdx
	call	hrdbfw_local_dset
	jmp	.Lhrdbfw_1152
.Lhrdbfw_1227:
	leaq	.Lhrdbfw_C27(%rip), %rdx
	call	hrdbfw_local_dset
	movzbl	(%rsi), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_dhex
	leaq	.Lhrdbfw_C28(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movl	$2, %eax
	jmp	.Lhrdbfw_1150
.Lhrdbfw_1236:
	testb	%r11b, %r11b
	jne	.Lhrdbfw_1239
.Lhrdbfw_1172:
	addl	%eax, %edi
	cmpl	$65535, %edi
	ja	.Lhrdbfw_1240
	addq	$32, %r15
	addq	$32, %rdx
	cmpq	%r8, %r15
	jb	.Lhrdbfw_1180
	leaq	.Lhrdbfw_C53(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	jmp	.Lhrdbfw_1152
.Lhrdbfw_1237:
	cmpb	$17, %r11b
	ja	.Lhrdbfw_1201
	cmpb	%al, %r11b
	jb	.Lhrdbfw_1172
.Lhrdbfw_1201:
	movq	%rcx, %rdi
	leaq	.Lhrdbfw_C42(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	addq	$2, %rdi
	movq	72(%rsp), %rax
	movq	%rbx, %rcx
	movq	%rdi, %rsi
	leaq	42(%r13,%rax), %rdx
	salq	$4, %rsi
	call	hrdbfw_local_dname
	addq	%r13, %rsi
	leaq	.Lhrdbfw_C43(%rip), %rdx
	call	hrdbfw_local_dcat
	movzbl	22(%rsi), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C44(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movzbl	23(%rsi), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C45(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
.Lhrdbfw_1163:
	movl	$4, %eax
	jmp	.Lhrdbfw_1150
.Lhrdbfw_1238:
	cmpw	$1, 22(%r9)
	je	.Lhrdbfw_1172
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C46(%rip), %rdx
	call	hrdbfw_local_dset
	movq	72(%rsp), %rax
	movq	%rbx, %rcx
	leaq	42(%r13,%rax), %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C47(%rip), %rdx
	call	hrdbfw_local_dcat
	jmp	.Lhrdbfw_1152
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1229:
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C32(%rip), %rdx
	call	hrdbfw_local_dset
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	movq	%rbx, %rcx
	leaq	1(%rax), %rdx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C33(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	jmp	.Lhrdbfw_1152
.Lhrdbfw_1230:
	leaq	.Lhrdbfw_C34(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	jmp	.Lhrdbfw_1163
.Lhrdbfw_1228:
	movl	%edi, %r11d
	movq	%r14, %rsi
	movl	48(%rsp), %eax
	movzwl	46(%rsp), %r12d
	movzwl	hrdbf_open_tmp+36(%rip), %r9d
	movl	52(%rsp), %r14d
	movq	32(%rbp), %rdi
	testw	%r9w, %r9w
	je	.Lhrdbfw_1241
	addq	$1, %r15
	cmpl	%r11d, %eax
	je	.Lhrdbfw_1182
	jmp	.Lhrdbfw_1242
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1183:
	addq	$1, %r15
	cmpb	$0, -1(%rsi,%r15)
	jne	.Lhrdbfw_1243
.Lhrdbfw_1182:
	cmpq	%r8, %r15
	jb	.Lhrdbfw_1183
	movq	%rdi, %rax
	movl	%r11d, %r10d
	xorl	%edx, %edx
	movl	%r14d, %ecx
	subq	%r8, %rax
	divq	%r10
	cmpq	%rcx, %rax
	jb	.Lhrdbfw_1244
	movq	%rcx, %rax
	imulq	%r10, %rax
	addq	%r8, %rax
	cmpq	%rax, %rdi
	je	.Lhrdbfw_1185
	movq	%rdi, %rdx
	subq	%rax, %rdx
	cmpq	$1, %rdx
	jne	.Lhrdbfw_1186
	cmpb	$26, (%rsi,%rax)
	je	.Lhrdbfw_1185
.Lhrdbfw_1186:
	leaq	.Lhrdbfw_C61(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	jmp	.Lhrdbfw_1152
.Lhrdbfw_1231:
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C32(%rip), %rdx
	call	hrdbfw_local_dset
	movzwl	hrdbf_open_tmp+36(%rip), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C35(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	jmp	.Lhrdbfw_1152
.Lhrdbfw_1235:
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C38(%rip), %rdx
	call	hrdbfw_local_dset
	movq	72(%rsp), %rax
	movq	%rbx, %rcx
	leaq	42(%r13,%rax), %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C39(%rip), %rdx
	call	hrdbfw_local_dcat
	jmp	.Lhrdbfw_1152
.Lhrdbfw_1243:
	leaq	.Lhrdbfw_C57(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	jmp	.Lhrdbfw_1152
.Lhrdbfw_1240:
	leaq	.Lhrdbfw_C52(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	jmp	.Lhrdbfw_1163
.Lhrdbfw_1239:
	leaq	.Lhrdbfw_C40(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movq	72(%rsp), %rax
	movq	%rbx, %rcx
	leaq	42(%r13,%rax), %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C41(%rip), %rdx
	call	hrdbfw_local_dcat
.Lhrdbfw_1173:
	movl	$3, %eax
	jmp	.Lhrdbfw_1150
.Lhrdbfw_1242:
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C55(%rip), %rdx
	call	hrdbfw_local_dset
	movl	%r11d, %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C56(%rip), %rdx
	call	hrdbfw_local_dcat
	movzwl	hrdbf_open_tmp+34(%rip), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	jmp	.Lhrdbfw_1152
.Lhrdbfw_1241:
	leaq	.Lhrdbfw_C54(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	jmp	.Lhrdbfw_1152
.Lhrdbfw_1177:
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C38(%rip), %rdx
	movq	%r9, 64(%rsp)
	call	hrdbfw_local_dset
	movq	72(%rsp), %rax
	movq	%rbx, %rcx
	leaq	42(%r13,%rax), %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C50(%rip), %rdx
	call	hrdbfw_local_dcat
	movq	64(%rsp), %r9
	movb	$0, 81(%rsp)
	movq	%rbx, %rcx
	movzbl	21(%r9), %eax
	leal	-32(%rax), %edx
	cmpb	$95, %dl
	movl	$63, %edx
	cmovnb	%edx, %eax
	leaq	80(%rsp), %rdx
	movb	%al, 80(%rsp)
	call	hrdbfw_local_dcat
	leaq	.Lhrdbfw_C51(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	jmp	.Lhrdbfw_1173
.Lhrdbfw_1185:
	testl	%r14d, %r14d
	movq	%rsi, hrdbf_open_tmp(%rip)
	sete	%al
	xorl	%r11d, %r11d
	movq	%rdi, hrdbf_open_tmp+8(%rip)
	movb	%al, hrdbf_open_tmp+39(%rip)
	movb	%al, hrdbf_open_tmp+38(%rip)
	leaq	(%rsi,%r8), %rax
	movb	$1, hrdbf_open_tmp+40(%rip)
	movq	$1, hrdbf_open_tmp+24(%rip)
	movq	%rax, 72(%rsp)
	testq	%rcx, %rcx
	je	.Lhrdbfw_1223
	movzwl	%r9w, %eax
	movq	%rbx, 16(%rbp)
	leaq	80(%rsp), %r8
	movl	%r14d, %edx
	movl	%eax, 64(%rsp)
	leaq	hrdbf_open_tmp(%rip), %r15
	movq	%rdi, 32(%rbp)
	movq	%rcx, %rdi
	movl	%r12d, %ecx
	movq	%r10, %r12
	movq	%rsi, %r10
	movq	%r11, %rsi
	movq	32(%rbp), %r11
.Lhrdbfw_1195:
	movq	72(%rsp), %rax
	addq	$1, %rsi
	movzbl	(%rax), %r13d
	cmpb	$32, %r13b
	je	.Lhrdbfw_1189
	cmpb	$42, %r13b
	jne	.Lhrdbfw_1245
.Lhrdbfw_1189:
	movq	%r15, 56(%rsp)
	movl	$1, %ebx
	movl	%edx, %eax
	movq	%rsi, %r14
	movq	%rsi, hrdbf_open_tmp+24(%rip)
	movl	%ebx, %edx
	movl	%ecx, %esi
	movl	%eax, %ebx
.Lhrdbfw_1194:
	movq	%r15, %rcx
	movq	%r11, 32(%rbp)
	movq	%r10, 24(%rbp)
	movl	%edx, 52(%rsp)
	call	hrdbf_get
	movl	52(%rsp), %edx
	movq	24(%rbp), %r10
	testl	%eax, %eax
	movq	32(%rbp), %r11
	jne	.Lhrdbfw_1246
	addl	$1, %edx
	cmpl	%edx, 64(%rsp)
	jnb	.Lhrdbfw_1194
	movl	%esi, %ecx
	movq	%r14, %rsi
	addq	%r12, 72(%rsp)
	movq	56(%rsp), %r14
	movl	%ebx, %edx
	cmpq	%rsi, %rdi
	jne	.Lhrdbfw_1195
	movq	%r14, %rax
	movq	16(%rbp), %rbx
	movl	%edx, %r14d
	movl	%ecx, %r12d
	movq	%r10, %rsi
	movq	%r11, %rdi
	movq	%rax, %rdx
	jmp	.Lhrdbfw_1196
.Lhrdbfw_1223:
	leaq	hrdbf_open_tmp(%rip), %rdx
.Lhrdbfw_1196:
	movw	%r12w, 32(%rbx)
	leaq	hrdbf_open_tmp(%rip), %rcx
	xorl	%r10d, %r10d
	movq	$1, hrdbf_open_tmp+24(%rip)
	movq	%rdi, 8(%rbx)
	movq	hrdbf_open_tmp+24(%rip), %rax
	movq	%rsi, (%rbx)
	movq	%rax, 24(%rbx)
	movzwl	hrdbf_open_tmp+34(%rip), %eax
	movl	%r14d, 16(%rbx)
	movw	%ax, 34(%rbx)
	movzwl	hrdbf_open_tmp+36(%rip), %r9d
	movw	%r9w, 36(%rbx)
	movzbl	hrdbf_open_tmp+38(%rip), %eax
	movb	%al, 38(%rbx)
	movzbl	hrdbf_open_tmp+39(%rip), %eax
	movb	%al, 39(%rbx)
	movl	$53, %eax
.Lhrdbfw_1188:
	cmpl	%r9d, %r10d
	jnb	.Lhrdbfw_1247
	leaq	-11(%rax), %r8
.Lhrdbfw_1197:
	movzbl	(%rdx,%r8), %r11d
	movb	%r11b, (%rbx,%r8)
	addq	$1, %r8
	cmpq	%rax, %r8
	jne	.Lhrdbfw_1197
	movzbl	53(%rcx), %r8d
	addl	$1, %r10d
	addq	$16, %rcx
	movb	%r8b, (%rbx,%rax)
	movzbl	38(%rcx), %r8d
	movb	%r8b, 1(%rbx,%rax)
	movzbl	39(%rcx), %r8d
	movb	%r8b, 2(%rbx,%rax)
	movzwl	40(%rcx), %r8d
	movw	%r8w, 3(%rbx,%rax)
	addq	$16, %rax
	jmp	.Lhrdbfw_1188
.Lhrdbfw_1246:
	movq	16(%rbp), %rbx
	movl	%edx, 64(%rsp)
	leaq	.Lhrdbfw_C62(%rip), %rdx
	movl	%eax, 72(%rsp)
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movq	%r14, %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C65(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movl	64(%rsp), %r9d
	movq	%rbx, %rcx
	leal	-1(%r9), %esi
	movq	%rsi, %rdx
	salq	$4, %rdx
	leaq	42(%r15,%rdx), %rdx
	call	hrdbfw_local_dname
	movl	72(%rsp), %eax
	leaq	.Lhrdbfw_C26(%rip), %rdx
	cmpl	$4, %eax
	jne	.Lhrdbfw_1191
	leaq	.Lhrdbfw_C25(%rip), %rdx
.Lhrdbfw_1191:
	movq	%rbx, %rcx
	salq	$4, %rsi
	movl	%eax, 72(%rsp)
	call	hrdbfw_local_dcat
	cmpb	$76, 53(%rsi,%r15)
	movl	72(%rsp), %eax
	je	.Lhrdbfw_1248
.Lhrdbfw_1192:
	cmpb	$42, %r13b
	jne	.Lhrdbfw_1150
	leaq	.Lhrdbfw_C67(%rip), %rdx
	movq	%rbx, %rcx
	movl	%eax, 72(%rsp)
	call	hrdbfw_local_dcat
	movl	72(%rsp), %eax
	jmp	.Lhrdbfw_1150
.Lhrdbfw_1244:
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C58(%rip), %rdx
	call	hrdbfw_local_dset
	movl	hrdbf_open_tmp+16(%rip), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C59(%rip), %rdx
	call	hrdbfw_local_dcat
	movzwl	hrdbf_open_tmp+32(%rip), %edx
	movzwl	hrdbf_open_tmp+34(%rip), %ecx
	movq	%rdi, %rax
	subq	%rdx, %rax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rbx, %rcx
	movq	%rax, %rdx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C60(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	jmp	.Lhrdbfw_1152
.Lhrdbfw_1247:
	movb	$1, 40(%rbx)
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1150
.Lhrdbfw_1245:
	movq	16(%rbp), %rbx
	leaq	.Lhrdbfw_C62(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C63(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movzbl	%r13b, %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_dhex
	leaq	.Lhrdbfw_C64(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movl	$5, %eax
	jmp	.Lhrdbfw_1150
.Lhrdbfw_1248:
	leaq	.Lhrdbfw_C66(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movl	72(%rsp), %eax
	jmp	.Lhrdbfw_1192
	.p2align 4
	.globl	hrv_date
hrv_date:
	movl	%edx, %edx
	movq	$11, (%rcx)
	movq	%rcx, %rax
	movq	%rdx, 8(%rcx)
	ret
	.p2align 4
	.globl	hrv_number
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
hrv_validate:
	pushq	%rbp
	movq	(%rcx), %rdx
	movl	$4, %eax
	movq	8(%rcx), %r8
	movzbl	%dl, %ecx
	movq	%rsp, %rbp
	andq	$-16, %rsp
	cmpl	$12, %ecx
	ja	.Lhrdbfw_1251
	je	.Lhrdbfw_1272
	cmpl	$5, %ecx
	je	.Lhrdbfw_1254
	shrq	$8, %rdx
	jne	.Lhrdbfw_1251
	xorl	%eax, %eax
	cmpl	$11, %ecx
	jne	.Lhrdbfw_1251
	movl	$4, %eax
	cmpq	$99991231, %r8
	ja	.Lhrdbfw_1251
	xorl	%eax, %eax
	testq	%r8, %r8
	je	.Lhrdbfw_1251
	movabs	$3777893186295716171, %rax
	mulq	%r8
	movl	$4, %eax
	shrq	$11, %rdx
	movq	%rdx, %rcx
	leal	-1(%rdx), %edx
	cmpl	$9998, %edx
	ja	.Lhrdbfw_1251
	movabs	$2951479051793528259, %r9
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
	je	.Lhrdbfw_1267
	cmpl	$11, %edx
	ja	.Lhrdbfw_1267
	leaq	hrdbfw_local_days.0(%rip), %rax
	movl	(%rax,%rdx,4), %eax
	cmpq	$2, %r9
	je	.Lhrdbfw_1273
.Lhrdbfw_1256:
	cmpl	%r8d, %eax
	setb	%al
	movzbl	%al, %eax
	sall	$2, %eax
.Lhrdbfw_1251:
	leave
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1272:
	movq	%rdx, %rcx
	shrq	$32, %rcx
	jne	.Lhrdbfw_1251
	movq	%rdx, %rcx
	shrq	$16, %rcx
	je	.Lhrdbfw_1251
	testb	$-1, %ch
	jne	.Lhrdbfw_1251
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
.Lhrdbfw_1254:
	movabs	$-9223372036854775803, %rax
	leave
	cmpq	%rax, %rdx
	setne	%al
	shrq	$63, %rdx
	andl	%edx, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1267:
	leave
	movl	$4, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1273:
	testb	$3, %cl
	jne	.Lhrdbfw_1256
	imull	$-1030792151, %ecx, %ecx
	movl	%ecx, %edx
	rorl	$2, %edx
	cmpl	$42949672, %edx
	jbe	.Lhrdbfw_1257
	addl	$1, %eax
	jmp	.Lhrdbfw_1256
.Lhrdbfw_1257:
	rorl	$4, %ecx
	xorl	%edx, %edx
	cmpl	$10737418, %ecx
	setbe	%dl
	addl	%edx, %eax
	jmp	.Lhrdbfw_1256
	.p2align 4
	.globl	hrv_valtype
hrv_valtype:
	pushq	%rbp
	movzbl	(%rcx), %eax
	movl	$63, %edx
	movq	%rsp, %rbp
	andq	$-16, %rsp
	cmpl	$12, %eax
	ja	.Lhrdbfw_1274
	leaq	hrdbfw_local_CSWTCH.562(%rip), %rdx
	movzbl	(%rdx,%rax), %edx
.Lhrdbfw_1274:
	leave
	movl	%edx, %eax
	ret
	.p2align 4
	.globl	hrv_i64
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
	jne	.Lhrdbfw_1284
	movzbl	%bl, %esi
	cmpl	$12, %esi
	je	.Lhrdbfw_1291
	testl	%esi, %esi
	je	.Lhrdbfw_1282
	cmpl	$9, %esi
	je	.Lhrdbfw_1282
	leaq	-24(%rbp), %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1291:
	andb	$-1, %bh
	jne	.Lhrdbfw_1292
.Lhrdbfw_1282:
	movq	%rdi, (%r11)
.Lhrdbfw_1279:
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1284:
	leaq	-24(%rbp), %rsp
	movl	$4, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1292:
	movl	$2, %eax
	jmp	.Lhrdbfw_1279
	.p2align 4
	.globl	hrv_equal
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
	jne	.Lhrdbfw_1293
	movq	%r12, 48(%rsp)
	movq	%r14, %rcx
	movq	%r13, 56(%rsp)
	call	hrv_validate
	movl	%eax, %r11d
	testl	%eax, %eax
	jne	.Lhrdbfw_1312
	movzbl	%sil, %edx
	movzbl	%r12b, %r15d
	cmpb	$11, %sil
	jne	.Lhrdbfw_1295
	cmpl	$11, %r15d
	jne	.Lhrdbfw_1295
.Lhrdbfw_1308:
	xorl	%eax, %eax
	cmpq	%rdi, %r13
	sete	%al
	movl	%eax, (%rbx)
.Lhrdbfw_1293:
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
.Lhrdbfw_1295:
	cmpl	$1, %edx
	je	.Lhrdbfw_1313
	cmpl	$1, %r15d
	je	.Lhrdbfw_1313
	cmpl	$3, %edx
	jne	.Lhrdbfw_1299
	cmpl	$3, %r15d
	jne	.Lhrdbfw_1299
	testq	%rdi, %rdi
	sete	%al
	testq	%r13, %r13
	setne	%dl
	xorl	%edx, %eax
	movzbl	%al, %eax
	movl	%eax, (%rbx)
	jmp	.Lhrdbfw_1293
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1299:
	movq	%rsi, 48(%rsp)
	movq	%r14, %rcx
	movq	%rdi, 56(%rsp)
	movl	%edx, 44(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_1301
	movl	44(%rsp), %edx
	cmpl	$12, %edx
	je	.Lhrdbfw_1333
	testl	%edx, %edx
	je	.Lhrdbfw_1304
	cmpl	$9, %edx
	je	.Lhrdbfw_1304
.Lhrdbfw_1301:
	movq	%rsi, 48(%rsp)
	leaq	80(%rsp), %rdx
	leaq	72(%rsp), %r8
	movq	%r14, %rcx
	movq	%rdi, 56(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	je	.Lhrdbfw_1334
.Lhrdbfw_1310:
	movl	$1, %r11d
	jmp	.Lhrdbfw_1293
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1333:
	testl	$65280, %esi
	jne	.Lhrdbfw_1301
.Lhrdbfw_1304:
	movq	%r12, 48(%rsp)
	movq	%r14, %rcx
	movq	%r13, 56(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_1301
	cmpl	$12, %r15d
	je	.Lhrdbfw_1335
	testl	%r15d, %r15d
	je	.Lhrdbfw_1308
	cmpl	$9, %r15d
	jne	.Lhrdbfw_1301
	jmp	.Lhrdbfw_1308
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1312:
	movl	$4, %r11d
	jmp	.Lhrdbfw_1293
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1313:
	xorl	%eax, %eax
	cmpl	%edx, %r15d
	sete	%al
	movl	%eax, (%rbx)
	jmp	.Lhrdbfw_1293
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1335:
	testl	$65280, %r12d
	je	.Lhrdbfw_1308
	jmp	.Lhrdbfw_1301
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1334:
	movq	%r12, 48(%rsp)
	leaq	88(%rsp), %rdx
	leaq	76(%rsp), %r8
	movq	%r14, %rcx
	movq	%r13, 56(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbfw_1310
	xorl	%edx, %edx
	movsd	80(%rsp), %xmm0
	ucomisd	88(%rsp), %xmm0
	setnp	%dl
	cmove	%edx, %eax
	movl	%eax, (%rbx)
	jmp	.Lhrdbfw_1293
	.p2align 4
	.globl	hrv_compare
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
	jne	.Lhrdbfw_1336
	movq	%r12, 32(%rsp)
	movq	%rbx, %rcx
	movq	%r13, 40(%rsp)
	call	hrv_validate
	movl	%eax, %r11d
	testl	%eax, %eax
	jne	.Lhrdbfw_1350
	movq	%rsi, 32(%rsp)
	movq	%rbx, %rcx
	movzbl	%sil, %r15d
	movq	%rdi, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_1338
	cmpl	$12, %r15d
	je	.Lhrdbfw_1360
	testl	%r15d, %r15d
	je	.Lhrdbfw_1340
	cmpl	$9, %r15d
	je	.Lhrdbfw_1340
.Lhrdbfw_1338:
	movq	%rsi, 32(%rsp)
	leaq	64(%rsp), %rdx
	leaq	56(%rsp), %r8
	movq	%rbx, %rcx
	movq	%rdi, 40(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	je	.Lhrdbfw_1361
.Lhrdbfw_1346:
	movl	$1, %r11d
.Lhrdbfw_1336:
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
.Lhrdbfw_1360:
	testl	$65280, %esi
	jne	.Lhrdbfw_1338
.Lhrdbfw_1340:
	movq	%r12, 32(%rsp)
	movq	%rbx, %rcx
	movq	%r13, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_1338
	movzbl	%r12b, %eax
	cmpb	$12, %r12b
	je	.Lhrdbfw_1362
	testl	%eax, %eax
	je	.Lhrdbfw_1343
	cmpl	$9, %eax
	jne	.Lhrdbfw_1338
	jmp	.Lhrdbfw_1343
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1350:
	movl	$4, %r11d
	jmp	.Lhrdbfw_1336
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1362:
	testl	$65280, %r12d
	jne	.Lhrdbfw_1338
.Lhrdbfw_1343:
	xorl	%eax, %eax
	cmpq	%r13, %rdi
	movq	$-1, %rdx
	setg	%al
	cmovl	%rdx, %rax
	movq	%rax, (%r14)
	jmp	.Lhrdbfw_1336
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1361:
	movq	%r12, 32(%rsp)
	leaq	72(%rsp), %rdx
	leaq	60(%rsp), %r8
	movq	%rbx, %rcx
	movq	%r13, 40(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbfw_1346
	movsd	64(%rsp), %xmm1
	movsd	72(%rsp), %xmm0
	movq	$-1, %rax
	comisd	%xmm1, %xmm0
	ja	.Lhrdbfw_1347
	xorl	%eax, %eax
	comisd	%xmm0, %xmm1
	seta	%al
.Lhrdbfw_1347:
	movq	%rax, (%r14)
	jmp	.Lhrdbfw_1336
	.p2align 4
	.globl	hrv_empty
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
	jne	.Lhrdbfw_1367
	movzbl	%r11b, %ecx
	cmpb	$12, %r11b
	ja	.Lhrdbfw_1369
	movl	$1, %edx
	salq	%cl, %rdx
	testl	$6665, %edx
	jne	.Lhrdbfw_1365
	cmpl	$1, %ecx
	jne	.Lhrdbfw_1369
	movl	$1, (%rsi)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1365:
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
.Lhrdbfw_1369:
	leaq	-16(%rbp), %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1367:
	leaq	-16(%rbp), %rsp
	movl	$4, %eax
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4
	.globl	hrv_render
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
	jne	.Lhrdbfw_1371
	movzbl	%bl, %r14d
	movl	%eax, %esi
	movq	%r13, %rcx
	cmpl	$11, %r14d
	je	.Lhrdbfw_1429
	cmpl	$12, %r14d
	jne	.Lhrdbfw_1398
	movl	%ebx, %r14d
	movl	$1, %r10d
	movzbl	%bh, %ebx
	movabs	$-3689348814741910323, %r8
	shrl	$16, %r14d
	negq	%rcx
	leaq	47(%rsp), %r9
	cmovs	%r13, %rcx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbfw_1379:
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
	ja	.Lhrdbfw_1379
	movl	%edx, %r9d
	cmpl	%edx, %ebx
	jb	.Lhrdbfw_1430
	movl	$1, %ecx
.Lhrdbfw_1380:
	leal	1(%rcx,%rbx), %eax
.Lhrdbfw_1381:
	movq	%r13, %rdx
	shrq	$63, %rdx
	addl	%edx, %eax
	movl	%r14d, %edx
	cmpq	%rdx, %rdi
	jb	.Lhrdbfw_1382
	movq	%rdx, (%r12)
	cmpl	%eax, %r14d
	jb	.Lhrdbfw_1431
	subl	%eax, %r14d
	movq	%r11, %rax
	movl	%r14d, %edx
	addq	%r11, %rdx
	testl	%r14d, %r14d
	je	.Lhrdbfw_1390
	movq	%rdx, %r8
	subq	%r11, %r8
	andl	$1, %r8d
	je	.Lhrdbfw_1389
	leaq	1(%r11), %rax
	movb	$32, (%r11)
	cmpq	%rdx, %rax
	je	.Lhrdbfw_1390
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_1389:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_1389
.Lhrdbfw_1390:
	testq	%r13, %r13
	jns	.Lhrdbfw_1388
	movl	%r14d, %eax
	addl	$1, %r14d
	movb	$45, (%r11,%rax)
.Lhrdbfw_1388:
	leal	-1(%rbx), %r8d
	leal	(%rcx,%r8), %eax
	leal	(%r14,%rax), %edi
	jmp	.Lhrdbfw_1392
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1402:
	movl	%edx, %eax
.Lhrdbfw_1392:
	movl	%edi, %edx
	movl	$48, %r10d
	subl	%eax, %edx
	cmpl	%r9d, %eax
	jnb	.Lhrdbfw_1391
	movl	%eax, %r10d
	movzbl	48(%rsp,%r10), %r10d
.Lhrdbfw_1391:
	movb	%r10b, (%r11,%rdx)
	leal	-1(%rax), %edx
	cmpl	%ebx, %eax
	jne	.Lhrdbfw_1402
	testl	%eax, %eax
	je	.Lhrdbfw_1371
	leal	(%r14,%rcx), %edx
	movb	$46, (%r11,%rdx)
	leal	(%rax,%rdx), %edx
.Lhrdbfw_1395:
	movl	%edx, %eax
	subl	%r8d, %eax
	cmpl	%r9d, %r8d
	jb	.Lhrdbfw_1393
.Lhrdbfw_1432:
	movb	$48, (%r11,%rax)
	subl	$1, %r8d
	movl	%edx, %eax
	subl	%r8d, %eax
	cmpl	%r9d, %r8d
	jnb	.Lhrdbfw_1432
.Lhrdbfw_1393:
	movl	%r8d, %ecx
	movzbl	48(%rsp,%rcx), %ecx
	movb	%cl, (%r11,%rax)
	subl	$1, %r8d
	jnb	.Lhrdbfw_1395
.Lhrdbfw_1371:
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
.Lhrdbfw_1398:
	movl	$1, %esi
	jmp	.Lhrdbfw_1371
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1429:
	cmpq	$7, %rdi
	jbe	.Lhrdbfw_1382
	movq	$8, (%r12)
	testq	%r13, %r13
	jne	.Lhrdbfw_1375
	movl	$36, %edx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbfw_1377:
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
	jne	.Lhrdbfw_1377
	jmp	.Lhrdbfw_1371
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1430:
	movl	%edx, %ecx
	subl	%ebx, %ecx
	testl	%ebx, %ebx
	jne	.Lhrdbfw_1380
	movl	%ecx, %eax
	jmp	.Lhrdbfw_1381
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1375:
	movabs	$3777893186295716171, %rax
	movb	$47, 2(%r11)
	movabs	$2951479051793528259, %r9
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
	jmp	.Lhrdbfw_1371
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1382:
	movl	$3, %esi
	jmp	.Lhrdbfw_1371
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1431:
	testl	%r14d, %r14d
	je	.Lhrdbfw_1371
	leaq	(%r11,%rdx), %rax
	andl	$1, %edx
	je	.Lhrdbfw_1385
	movb	$42, (%r11)
	addq	$1, %r11
	cmpq	%r11, %rax
	je	.Lhrdbfw_1371
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1385:
	movb	$42, (%r11)
	addq	$2, %r11
	movb	$42, -1(%r11)
	cmpq	%r11, %rax
	jne	.Lhrdbfw_1385
	jmp	.Lhrdbfw_1371
	.p2align 4
	.globl	hrv_arith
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
	jne	.Lhrdbfw_1433
	movq	%r14, 48(%rsp)
	movq	%rbx, %rcx
	movq	%r15, 56(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_1433
	leal	-43(%r11), %r13d
	andl	$-3, %r13d
	movl	%r13d, 44(%rsp)
	je	.Lhrdbfw_1479
	cmpl	$42, %r11d
	je	.Lhrdbfw_1479
	leal	-37(%r11), %ecx
	movl	$1, %r13d
	cmpl	$57, %ecx
	ja	.Lhrdbfw_1433
	movl	$1, %eax
	salq	%cl, %rax
	movq	%rax, %rcx
	andl	$1376, %ecx
	movq	%rcx, 32(%rsp)
	jne	.Lhrdbfw_1447
	movabs	$144115188075855873, %rcx
	testq	%rcx, %rax
	je	.Lhrdbfw_1433
	movq	%rdi, 48(%rsp)
	leaq	72(%rsp), %rdx
	leaq	64(%rsp), %r8
	movq	%rbx, %rcx
	movq	%r12, 56(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbfw_1459
	movq	%r14, 48(%rsp)
	leaq	80(%rsp), %rdx
	leaq	68(%rsp), %r8
	movq	%rbx, %rcx
	movq	%r15, 56(%rsp)
	call	hrv_to_double
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.Lhrdbfw_1459
	movsd	80(%rsp), %xmm0
	cmpl	$37, %r11d
	je	.Lhrdbfw_1494
	movsd	72(%rsp), %xmm1
	movq	%xmm0, %r8
	movabs	$9223372036854775807, %r9
	movabs	$9223372036854775807, %rax
	andq	%r8, %rax
	movq	%xmm1, %rcx
	andq	%rcx, %r9
	testq	%rcx, %rcx
	js	.Lhrdbfw_1495
	testq	%r9, %r9
	jne	.Lhrdbfw_1470
.Lhrdbfw_1465:
	testq	%rax, %rax
	je	.Lhrdbfw_1477
	movabs	$9218868437227405312, %rax
	testq	%r8, %r8
	cmovns	32(%rsp), %rax
	movq	%rax, 32(%rsp)
.Lhrdbfw_1463:
	movq	32(%rsp), %rax
	movq	$517, (%rsi)
	movq	%rax, 8(%rsi)
.Lhrdbfw_1433:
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
.Lhrdbfw_1479:
	movq	%rdi, 48(%rsp)
	movq	%rbx, %rcx
	movzbl	%dil, %r13d
	movq	%r12, 56(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_1447
	cmpl	$12, %r13d
	je	.Lhrdbfw_1496
	testl	%r13d, %r13d
	je	.Lhrdbfw_1439
	cmpl	$9, %r13d
	jne	.Lhrdbfw_1447
.Lhrdbfw_1439:
	movq	%r14, 48(%rsp)
	movq	%rbx, %rcx
	movq	%r15, 56(%rsp)
	call	hrv_validate
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.Lhrdbfw_1447
	movzbl	%r14b, %eax
	cmpb	$12, %r14b
	je	.Lhrdbfw_1497
	testl	%eax, %eax
	je	.Lhrdbfw_1442
	cmpl	$9, %eax
	je	.Lhrdbfw_1442
	.p2align 4
	.p2align 3
.Lhrdbfw_1447:
	movq	%rdi, 48(%rsp)
	leaq	96(%rsp), %rdx
	leaq	80(%rsp), %r8
	movq	%rbx, %rcx
	movq	%r12, 56(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbfw_1459
	movq	%r14, 48(%rsp)
	leaq	104(%rsp), %rdx
	leaq	88(%rsp), %r8
	movq	%rbx, %rcx
	movq	%r15, 56(%rsp)
	call	hrv_to_double
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.Lhrdbfw_1459
	movsd	104(%rsp), %xmm1
	cmpl	$43, %r11d
	je	.Lhrdbfw_1498
	movl	44(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1499
	cmpl	$42, %r11d
	je	.Lhrdbfw_1500
	pxor	%xmm0, %xmm0
	ucomisd	%xmm0, %xmm1
	jp	.Lhrdbfw_1480
	je	.Lhrdbfw_1475
.Lhrdbfw_1480:
	movsd	96(%rsp), %xmm0
	movl	$517, %eax
	divsd	%xmm1, %xmm0
.Lhrdbfw_1453:
	movq	%rax, (%rsi)
	movsd	%xmm0, 8(%rsi)
	jmp	.Lhrdbfw_1433
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1496:
	testl	$65280, %edi
	je	.Lhrdbfw_1439
	jmp	.Lhrdbfw_1447
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1497:
	testl	$65280, %r14d
	jne	.Lhrdbfw_1447
.Lhrdbfw_1442:
	movq	$0, (%rsi)
	cmpl	$43, %r11d
	je	.Lhrdbfw_1501
	movl	44(%rsp), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_1502
	imulq	%r12, %r15
	movq	%r15, 8(%rsi)
	jmp	.Lhrdbfw_1433
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1459:
	movl	$1, %r13d
	jmp	.Lhrdbfw_1433
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1494:
	pxor	%xmm1, %xmm1
	ucomisd	%xmm1, %xmm0
	jp	.Lhrdbfw_1461
	jne	.Lhrdbfw_1461
	movq	$0, (%rsi)
	movq	$0, 8(%rsi)
	jmp	.Lhrdbfw_1433
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1501:
	addq	%r12, %r15
	movq	%r15, 8(%rsi)
	jmp	.Lhrdbfw_1433
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1498:
	addsd	96(%rsp), %xmm1
	movapd	%xmm1, %xmm0
.Lhrdbfw_1492:
	movl	88(%rsp), %eax
	movl	80(%rsp), %ecx
	cmpl	%ecx, %eax
	cmovb	%rcx, %rax
	salq	$8, %rax
	orq	$5, %rax
	jmp	.Lhrdbfw_1453
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1461:
	movsd	72(%rsp), %xmm1
	movsd	%xmm0, 96(%rsp)
	movsd	%xmm1, 88(%rsp)
	fldl 96(%rsp)
	fldl 88(%rsp)
	1: fprem
	fnstsw %ax
	test $4,%ah
	jnz 1b
	fstpl 104(%rsp)
	fstp %st(0)
	movq	104(%rsp), %rax
	movq	%rax, 32(%rsp)
	jmp	.Lhrdbfw_1463
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1475:
	movl	$5, %r13d
	jmp	.Lhrdbfw_1433
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1495:
	testq	%r9, %r9
	je	.Lhrdbfw_1465
	movabs	$4841369599423283199, %rcx
	movq	%rax, %xmm1
	cmpq	%rax, %rcx
	jb	.Lhrdbfw_1466
	cvttsd2siq	%xmm1, %rcx
	pxor	%xmm2, %xmm2
	cvtsi2sdq	%rcx, %xmm2
	ucomisd	%xmm1, %xmm2
	jp	.Lhrdbfw_1476
	je	.Lhrdbfw_1466
.Lhrdbfw_1476:
	movabs	$9221120237041090560, %rax
	movq	%rax, 32(%rsp)
	jmp	.Lhrdbfw_1463
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1499:
	movsd	96(%rsp), %xmm0
	subsd	%xmm1, %xmm0
	jmp	.Lhrdbfw_1492
.Lhrdbfw_1477:
	movabs	$4607182418800017408, %rax
	movq	%rax, 32(%rsp)
	jmp	.Lhrdbfw_1463
.Lhrdbfw_1502:
	subq	%r15, %r12
	movq	%r12, 8(%rsi)
	jmp	.Lhrdbfw_1433
.Lhrdbfw_1500:
	mulsd	96(%rsp), %xmm1
	movl	$255, %ecx
	movl	88(%rsp), %eax
	addl	80(%rsp), %eax
	cmpl	%ecx, %eax
	cmova	%rcx, %rax
	salq	$8, %rax
	movapd	%xmm1, %xmm0
	orq	$5, %rax
	jmp	.Lhrdbfw_1453
.Lhrdbfw_1470:
	movsd	%xmm1, 88(%rsp)
	movsd	%xmm0, 96(%rsp)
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
	movq	104(%rsp), %rax
	movq	%rax, 32(%rsp)
	jmp	.Lhrdbfw_1463
.Lhrdbfw_1466:
	movq	%r9, 88(%rsp)
	movsd	%xmm0, 96(%rsp)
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
	movabs	$4841369599423283199, %rcx
	movsd	104(%rsp), %xmm0
	cmpq	%rax, %rcx
	jb	.Lhrdbfw_1493
	cvttsd2siq	%xmm1, %rax
	testb	$1, %al
	je	.Lhrdbfw_1493
	pxor	%xmm1, %xmm1
	subsd	%xmm0, %xmm1
	movsd	%xmm1, 32(%rsp)
	jmp	.Lhrdbfw_1463
.Lhrdbfw_1493:
	movq	%xmm0, 32(%rsp)
	jmp	.Lhrdbfw_1463
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C70:

.byte 68,66,70,32,118,97,108,117,101,32,116,121,112,101,32,111,117,116,115,105,100,101,32,97,100,109,105,116,116,101,100,32,111,112,101,114,97,116,105,111,110,0
.Lhrdbfw_C71:

.byte 111,107,0
	.align 8
.Lhrdbfw_C72:

.byte 68,66,70,32,100,101,99,105,109,97,108,32,110,117,109,101,114,105,99,32,99,97,110,110,111,116,32,101,110,116,101,114,32,73,54,52,32,111,112,101,114,97,116,105,111,110,0
	.align 8
.Lhrdbfw_C73:

.byte 68,66,70,32,118,97,108,117,101,32,111,117,116,112,117,116,32,98,117,102,102,101,114,32,116,111,111,32,115,104,111,114,116,0
	.align 8
.Lhrdbfw_C74:

.byte 68,66,70,32,118,97,108,117,101,32,116,97,103,32,111,114,32,109,101,116,97,100,97,116,97,32,105,110,118,97,108,105,100,0
	.align 8
.Lhrdbfw_C75:

.byte 68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,100,105,118,105,115,105,111,110,32,98,121,32,122,101,114,111,0
.Lhrdbfw_C76:

.byte 68,66,70,32,117,110,107,110,111,119,110,32,118,97,108,117,101,32,101,114,114,111,114,0
	.text
	.p2align 4
	.globl	hrv_error_name
hrv_error_name:
	leaq	.Lhrdbfw_C73(%rip), %rax
	cmpl	$3, %ecx
	je	.Lhrdbfw_1503
	ja	.Lhrdbfw_1505
	leaq	.Lhrdbfw_C70(%rip), %rax
	cmpl	$1, %ecx
	je	.Lhrdbfw_1503
	cmpl	$2, %ecx
	leaq	.Lhrdbfw_C71(%rip), %rdx
	leaq	.Lhrdbfw_C72(%rip), %rax
	cmovne	%rdx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1505:
	leaq	.Lhrdbfw_C74(%rip), %rax
	cmpl	$4, %ecx
	je	.Lhrdbfw_1503
	cmpl	$5, %ecx
	leaq	.Lhrdbfw_C75(%rip), %rax
	leaq	.Lhrdbfw_C76(%rip), %rdx
	cmovne	%rdx, %rax
.Lhrdbfw_1503:
	ret
	.p2align 4
	.globl	hrdbf_fmt_fixed
hrdbf_fmt_fixed:
	cmpl	$32, %r9d
	ja	.Lhrdbfw_1640
	pushq	%rbp
	movq	%xmm2, %rax
	movq	%rsp, %rbp
	pushq	%r15
	movq	%rax, %r15
	pushq	%r14
	movl	%edx, %r14d
	shrq	$63, %r15
	movabs	$9218868437227405312, %rdx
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
	je	.Lhrdbfw_1517
	movabs	$4503599627370495, %rdx
	movl	%r9d, %edi
	andq	%rax, %rdx
	testq	%rcx, %rcx
	je	.Lhrdbfw_1641
	shrq	$52, %rax
	btsq	$52, %rdx
	movl	$2, 560(%rsp)
	movl	$2, %r8d
	andl	$2047, %eax
	movq	%rdx, 272(%rsp)
	leaq	272(%rsp), %rbx
	subl	$1075, %eax
	testl	%r9d, %r9d
	je	.Lhrdbfw_1522
.Lhrdbfw_1521:
	xorl	%r11d, %r11d
	xorl	%r9d, %r9d
	leaq	272(%rsp), %rbx
	.p2align 4
	.p2align 3
.Lhrdbfw_1529:
	testl	%r8d, %r8d
	je	.Lhrdbfw_1532
	movl	%r8d, %r12d
	movq	%rbx, %rdx
	xorl	%r13d, %r13d
	leaq	(%rbx,%r12,4), %r10
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1530:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%r13, %rcx
	movl	%ecx, -4(%rdx)
	shrq	$32, %rcx
	movq	%rcx, %r13
	cmpq	%r10, %rdx
	jne	.Lhrdbfw_1530
	testq	%rcx, %rcx
	je	.Lhrdbfw_1532
	movl	%ecx, 272(%rsp,%r12,4)
	addl	$1, %r8d
	movl	$1, %r11d
.Lhrdbfw_1532:
	addl	$1, %r9d
	cmpl	%edi, %r9d
	jb	.Lhrdbfw_1529
	testb	%r11b, %r11b
	je	.Lhrdbfw_1522
	movl	%r8d, 560(%rsp)
.Lhrdbfw_1522:
	addl	%edi, %eax
	movl	%eax, %edx
	js	.Lhrdbfw_1642
	movq	%rbx, %rcx
	call	hrdbfw_local_bn_shl
	movl	560(%rsp), %r9d
.Lhrdbfw_1539:
	movabs	$19342813113834067, %r11
	xorl	%r12d, %r12d
	movl	%r12d, %eax
	cmpl	$1, %r9d
	je	.Lhrdbfw_1552
	.p2align 4
	.p2align 3
.Lhrdbfw_1556:
	cmpl	$48, %r12d
	je	.Lhrdbfw_1548
	leal	-1(%r9), %r8d
	testl	%r9d, %r9d
	je	.Lhrdbfw_1643
	movl	%r8d, %eax
	movl	%r9d, %r10d
	movl	272(%rsp,%rax,4), %ecx
.Lhrdbfw_1558:
	leaq	(%rbx,%rax,4), %r9
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1550
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1644:
	movl	%r8d, %edx
	movl	272(%rsp,%rdx,4), %ecx
.Lhrdbfw_1550:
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
	jne	.Lhrdbfw_1644
	movl	%eax, %ecx
	cmpl	$1, %r10d
	je	.Lhrdbfw_1645
	leal	-1(%r10), %edx
	movq	%rdx, %rax
	leaq	(%rbx,%rdx,4), %rdx
	jmp	.Lhrdbfw_1553
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1555:
	subq	$4, %rdx
	cmpl	$1, %eax
	je	.Lhrdbfw_1584
	subl	$1, %eax
.Lhrdbfw_1553:
	movl	(%rdx), %r8d
	movl	%r10d, %r9d
	movl	%eax, %r10d
	testl	%r8d, %r8d
	je	.Lhrdbfw_1555
	movl	%ecx, 80(%rsp,%r12,4)
	addq	$1, %r12
.Lhrdbfw_1647:
	movl	%r12d, %eax
	cmpl	$1, %r9d
	jne	.Lhrdbfw_1556
.Lhrdbfw_1552:
	movl	272(%rsp), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_1557
	xorl	%r8d, %r8d
	movl	$1, %r10d
	cmpl	$48, %eax
	je	.Lhrdbfw_1548
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1558
.Lhrdbfw_1641:
	testq	%rdx, %rdx
	jne	.Lhrdbfw_1646
	testq	%r15, %r15
	je	.Lhrdbfw_1581
	testl	%r14d, %r14d
	je	.Lhrdbfw_1517
	movb	$45, (%rsi)
	movl	$1, %eax
	jmp	.Lhrdbfw_1523
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1584:
	movl	%ecx, 80(%rsp,%r12,4)
	movl	$1, %r9d
	addq	$1, %r12
	jmp	.Lhrdbfw_1647
.Lhrdbfw_1581:
	xorl	%eax, %eax
.Lhrdbfw_1523:
	testl	%edi, %edi
	je	.Lhrdbfw_1524
	leal	2(%rax,%rdi), %r8d
	cmpl	%r8d, %r14d
	jnb	.Lhrdbfw_1648
.Lhrdbfw_1517:
	xorl	%edx, %edx
.Lhrdbfw_1514:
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
.Lhrdbfw_1640:
	xorl	%eax, %eax
	ret
.Lhrdbfw_1646:
	movq	%rdx, 272(%rsp)
	shrq	$32, %rdx
	jne	.Lhrdbfw_1527
	movl	$1, 560(%rsp)
	movl	$1, %r8d
	movl	$-1074, %eax
	testl	%r9d, %r9d
	jne	.Lhrdbfw_1521
.Lhrdbfw_1528:
	movl	$1074, %edx
	leaq	272(%rsp), %rbx
	jmp	.Lhrdbfw_1538
.Lhrdbfw_1643:
	leaq	80(%rsp), %rax
	testb	$1, %r12b
	je	.Lhrdbfw_1547
	movl	$0, (%rax,%r12,4)
	addq	$1, %r12
	cmpl	$48, %r12d
	je	.Lhrdbfw_1548
.Lhrdbfw_1547:
	movl	$0, (%rax,%r12,4)
	movl	$0, 4(%rax,%r12,4)
	addq	$2, %r12
	cmpl	$48, %r12d
	jne	.Lhrdbfw_1547
.Lhrdbfw_1548:
	movl	$48, %r13d
.Lhrdbfw_1579:
	movl	80(%rsp), %eax
	subl	$1, %r13d
.Lhrdbfw_1560:
	movl	%eax, 80(%rsp)
	movl	%r13d, %eax
	movl	$1, %r8d
	leaq	69(%rsp), %r10
	movl	80(%rsp,%rax,4), %ecx
	movl	$3435973837, %r9d
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbfw_1561:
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
	ja	.Lhrdbfw_1561
	leal	-1(%r11), %r10d
	leaq	576(%rsp), %rax
	movl	%r11d, %r9d
	movq	%rax, %r8
	movl	%r10d, %ecx
	jmp	.Lhrdbfw_1563
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1649:
	movl	%ecx, %edx
	movzbl	70(%rsp,%rdx), %edx
.Lhrdbfw_1563:
	subl	$1, %ecx
	movb	%dl, (%r8)
	addq	$1, %r8
	cmpl	$-1, %ecx
	jne	.Lhrdbfw_1649
	testl	%r13d, %r13d
	je	.Lhrdbfw_1564
	movq	%r15, 56(%rsp)
	leaq	80(%rsp), %r12
	leal	-1(%r13), %edx
	movl	$3435973837, %r9d
	movq	%r11, 48(%rsp)
	leaq	(%r12,%rdx,4), %rbx
	movq	%rax, 40(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbfw_1566:
	movl	%r10d, %r15d
	movl	(%rbx), %edx
	addl	$9, %r10d
	movl	%r10d, %ecx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbfw_1565:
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
	jne	.Lhrdbfw_1565
	leaq	-4(%rbx), %rdx
	cmpq	%rbx, %r12
	je	.Lhrdbfw_1650
	movq	%rdx, %rbx
	jmp	.Lhrdbfw_1566
.Lhrdbfw_1650:
	movq	48(%rsp), %r11
	leal	0(%r13,%r13,8), %r9d
	movq	56(%rsp), %r15
	movq	40(%rsp), %rax
	addl	%r11d, %r9d
	cmpl	%r9d, %edi
	jnb	.Lhrdbfw_1630
.Lhrdbfw_1567:
	movl	%r9d, %ecx
	subl	%edi, %ecx
	testl	%edi, %edi
	jne	.Lhrdbfw_1570
	leal	(%rcx,%r15), %edx
	cmpl	%edx, %r14d
	jb	.Lhrdbfw_1517
	xorl	%r11d, %r11d
	testq	%r15, %r15
	je	.Lhrdbfw_1571
	movb	$45, (%rsi)
	movl	$1, %r11d
.Lhrdbfw_1571:
	movl	%ecx, %r8d
	movl	%r11d, %r10d
	addq	%rax, %r8
	subl	%eax, %r10d
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1573:
	movzbl	(%rax), %ebx
	leal	(%r10,%rax), %edx
	addq	$1, %rax
	movb	%bl, (%rsi,%rdx)
	cmpq	%rax, %r8
	jne	.Lhrdbfw_1573
	leal	(%rcx,%r11), %edx
	testl	%edi, %edi
	je	.Lhrdbfw_1514
	jmp	.Lhrdbfw_1574
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1564:
	cmpl	%r11d, %edi
	jb	.Lhrdbfw_1567
.Lhrdbfw_1630:
	leal	2(%rdi,%r15), %edx
	cmpl	%edx, %r14d
	jb	.Lhrdbfw_1517
	testq	%r15, %r15
	jne	.Lhrdbfw_1589
	movq	%rsi, %r8
	movl	$1, %edx
.Lhrdbfw_1569:
	movb	$48, (%r8)
.Lhrdbfw_1574:
	cmpl	%r9d, %edi
	movl	%r9d, %r10d
	leal	1(%rdx), %r8d
	movl	%edx, %eax
	cmovbe	%edi, %r10d
	movb	$46, (%rsi,%rax)
	subl	%r10d, %edi
	je	.Lhrdbfw_1575
	leal	1(%rdi,%rdx), %ecx
	movl	%r8d, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_1576:
	movl	%eax, %edx
	addl	$1, %eax
	movb	$48, (%rsi,%rdx)
	cmpl	%eax, %ecx
	jne	.Lhrdbfw_1576
	addl	%edi, %r8d
.Lhrdbfw_1575:
	subl	%r10d, %r9d
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1577:
	leal	(%rax,%r9), %ecx
	leal	(%r8,%rax), %edx
	addl	$1, %eax
	movzbl	576(%rsp,%rcx), %ecx
	movb	%cl, (%rsi,%rdx)
	cmpl	%r10d, %eax
	jb	.Lhrdbfw_1577
	leal	(%r10,%r8), %edx
	jmp	.Lhrdbfw_1514
.Lhrdbfw_1557:
	testl	%eax, %eax
	jne	.Lhrdbfw_1651
	xorl	%r13d, %r13d
	jmp	.Lhrdbfw_1560
.Lhrdbfw_1642:
	negl	%edx
.Lhrdbfw_1538:
	movq	%rbx, %rcx
	call	hrdbfw_local_bn_shr_round
	movl	560(%rsp), %r9d
	cmpl	$3, %eax
	je	.Lhrdbfw_1540
	cmpl	$2, %eax
	jne	.Lhrdbfw_1539
	testb	$1, 272(%rsp)
	je	.Lhrdbfw_1539
.Lhrdbfw_1540:
	testl	%r9d, %r9d
	je	.Lhrdbfw_1583
	movl	%r9d, %edx
	movq	%rbx, %rcx
	movl	$1, %eax
	leaq	(%rbx,%rdx,4), %r8
.Lhrdbfw_1544:
	movl	(%rcx), %r10d
	addq	$4, %rcx
	addq	%r10, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %r8
	jne	.Lhrdbfw_1544
	testq	%rax, %rax
	je	.Lhrdbfw_1539
	addl	$1, %r9d
.Lhrdbfw_1543:
	movl	%r9d, 560(%rsp)
	movl	$1, 272(%rsp,%rdx,4)
	jmp	.Lhrdbfw_1539
.Lhrdbfw_1589:
	movl	$1, %ecx
.Lhrdbfw_1568:
	movb	$45, (%rsi)
	leaq	1(%rsi), %r8
	movl	$2, %edx
	movl	$1, %r11d
.Lhrdbfw_1572:
	cmpl	%r9d, %edi
	jnb	.Lhrdbfw_1569
	jmp	.Lhrdbfw_1571
.Lhrdbfw_1524:
	leal	1(%rax), %edx
	cmpl	%edx, %r14d
	jb	.Lhrdbfw_1517
	movb	$48, (%rsi,%rax)
	jmp	.Lhrdbfw_1514
.Lhrdbfw_1648:
	movl	%eax, %edx
	movb	$48, (%rsi,%rdx)
	leal	2(%rax), %edx
	addl	$1, %eax
	movb	$46, (%rsi,%rax)
	movl	%edx, %eax
.Lhrdbfw_1525:
	movl	%eax, %ecx
	addl	$1, %eax
	movb	$48, (%rsi,%rcx)
	cmpl	%r8d, %eax
	jne	.Lhrdbfw_1525
	addl	%edi, %edx
	jmp	.Lhrdbfw_1514
.Lhrdbfw_1583:
	movl	$1, %r9d
	xorl	%edx, %edx
	jmp	.Lhrdbfw_1543
.Lhrdbfw_1527:
	movl	$2, 560(%rsp)
	testl	%r9d, %r9d
	je	.Lhrdbfw_1528
	movl	$2, %r8d
	movl	$-1074, %eax
	jmp	.Lhrdbfw_1521
.Lhrdbfw_1645:
	movl	%eax, 80(%rsp,%r12,4)
	addq	$1, %r12
	movl	%r12d, %eax
	jmp	.Lhrdbfw_1552
.Lhrdbfw_1651:
	movl	%eax, %r13d
	jmp	.Lhrdbfw_1579
.Lhrdbfw_1570:
	leal	1(%r9,%r15), %edx
	cmpl	%edx, %r14d
	jb	.Lhrdbfw_1517
	testq	%r15, %r15
	jne	.Lhrdbfw_1568
	movq	%rsi, %r8
	movl	$1, %edx
	xorl	%r11d, %r11d
	jmp	.Lhrdbfw_1572
	.p2align 4
	.globl	hrdbf_fmt_harbour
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
	ja	.Lhrdbfw_1655
	movq	%xmm2, %rbx
	movq	%xmm2, 40(%rsp)
	movabs	$9218868437227405312, %rdx
	movq	%rbx, %rax
	andq	%rdx, %rax
	cmpq	%rdx, %rax
	je	.Lhrdbfw_1655
	movabs	$4503599627370495, %rdx
	movq	%rcx, %r14
	andq	%rbx, %rdx
	movq	%rdx, 56(%rsp)
	testq	%rax, %rax
	je	.Lhrdbfw_1948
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
.Lhrdbfw_1659:
	movl	%edx, 80(%rsp)
	movl	$340, %r9d
	xorl	%esi, %esi
	leaq	80(%rsp), %rbx
	movl	%eax, 84(%rsp)
	movl	%r10d, 368(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbfw_1662:
	testl	%r10d, %r10d
	je	.Lhrdbfw_1665
	movl	%r10d, %edx
	movq	%rbx, %r8
	xorl	%eax, %eax
	leaq	(%rbx,%rdx,4), %r11
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1663:
	movl	(%r8), %edi
	addq	$4, %r8
	leaq	(%rdi,%rdi,4), %rdi
	addq	%rdi, %rax
	movl	%eax, -4(%r8)
	shrq	$32, %rax
	cmpq	%r11, %r8
	jne	.Lhrdbfw_1663
	testq	%rax, %rax
	je	.Lhrdbfw_1665
	movl	%eax, 80(%rsp,%rdx,4)
	addl	$1, %r10d
	movl	$1, %esi
.Lhrdbfw_1665:
	subl	$1, %r9d
	jne	.Lhrdbfw_1662
	testb	%sil, %sil
	je	.Lhrdbfw_1669
	movl	%r10d, 368(%rsp)
.Lhrdbfw_1669:
	testl	%ecx, %ecx
	js	.Lhrdbfw_1670
	movl	%ecx, %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_bn_shl
	movl	368(%rsp), %edx
.Lhrdbfw_1671:
	movabs	$19342813113834067, %rsi
	xorl	%edi, %edi
	xorl	%r11d, %r11d
	movl	%edi, %r10d
	cmpl	$1, %edx
	je	.Lhrdbfw_1683
	.p2align 4
	.p2align 3
.Lhrdbfw_1687:
	cmpl	$80, %edi
	je	.Lhrdbfw_1679
	leal	-1(%rdx), %r8d
	testl	%edx, %edx
	je	.Lhrdbfw_1949
	movl	%r8d, %ecx
	movl	%edx, %r13d
	movl	80(%rsp,%rcx,4), %eax
.Lhrdbfw_1692:
	leaq	(%rbx,%rcx,4), %r9
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_1681
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1950:
	movl	%r8d, %eax
	movl	80(%rsp,%rax,4), %eax
.Lhrdbfw_1681:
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
	jne	.Lhrdbfw_1950
	movl	%ecx, %r8d
	cmpl	$1, %r13d
	je	.Lhrdbfw_1951
	leal	-1(%r13), %edx
	movq	%rdx, %rax
	leaq	(%rbx,%rdx,4), %rcx
	jmp	.Lhrdbfw_1684
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1686:
	subq	$4, %rcx
	movl	$1, %r11d
	cmpl	$1, %eax
	je	.Lhrdbfw_1807
	subl	$1, %eax
.Lhrdbfw_1684:
	movl	(%rcx), %r9d
	movl	%r13d, %edx
	movl	%eax, %r13d
	testl	%r9d, %r9d
	je	.Lhrdbfw_1686
	movl	%r8d, 1296(%rsp,%rdi,4)
	addq	$1, %rdi
.Lhrdbfw_1956:
	movl	%edi, %r10d
	cmpl	$1, %edx
	jne	.Lhrdbfw_1687
.Lhrdbfw_1683:
	movl	80(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1952
	movl	$1, %r13d
	cmpl	$80, %r10d
	je	.Lhrdbfw_1953
	xorl	%r8d, %r8d
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_1692
.Lhrdbfw_1952:
	testb	%r11b, %r11b
	je	.Lhrdbfw_1689
	movl	$1, 368(%rsp)
.Lhrdbfw_1689:
	testl	%r10d, %r10d
	jne	.Lhrdbfw_1691
	testl	%r12d, %r12d
	je	.Lhrdbfw_1660
	leal	2(%r12), %eax
	cmpl	%eax, 24(%rbp)
	jnb	.Lhrdbfw_1954
.Lhrdbfw_1655:
	xorl	%eax, %eax
.Lhrdbfw_1652:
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
.Lhrdbfw_1948:
	testq	%rdx, %rdx
	jne	.Lhrdbfw_1955
	testl	%r12d, %r12d
	je	.Lhrdbfw_1660
	leal	2(%r12), %eax
	cmpl	%eax, 24(%rbp)
	jb	.Lhrdbfw_1655
	movl	$11824, %r11d
	leaq	2(%rcx), %rdx
	movw	%r11w, (%rcx)
	leaq	(%rdx,%r12), %rcx
	andl	$1, %r12d
	je	.Lhrdbfw_1661
	movb	$48, (%rdx)
	leaq	3(%r14), %rdx
	cmpq	%rdx, %rcx
	je	.Lhrdbfw_1652
.Lhrdbfw_1661:
	movb	$48, (%rdx)
	addq	$2, %rdx
	movb	$48, -1(%rdx)
	cmpq	%rdx, %rcx
	jne	.Lhrdbfw_1661
	jmp	.Lhrdbfw_1652
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1807:
	movl	%r8d, 1296(%rsp,%rdi,4)
	movl	$1, %edx
	addq	$1, %rdi
	jmp	.Lhrdbfw_1956
.Lhrdbfw_1955:
	movq	56(%rsp), %rax
	movl	%eax, %edx
	shrq	$32, %rax
	jne	.Lhrdbfw_1957
	movl	$-1074, 72(%rsp)
	xorl	%eax, %eax
	movl	$-734, %ecx
	movl	$1, %r10d
	jmp	.Lhrdbfw_1659
.Lhrdbfw_1949:
	leaq	1296(%rsp), %rax
	testb	$1, %dil
	je	.Lhrdbfw_1678
	movl	$0, (%rax,%rdi,4)
	addq	$1, %rdi
	cmpl	$80, %edi
	je	.Lhrdbfw_1679
.Lhrdbfw_1678:
	movl	$0, (%rax,%rdi,4)
	movl	$0, 4(%rax,%rdi,4)
	addq	$2, %rdi
	cmpl	$80, %edi
	jne	.Lhrdbfw_1678
.Lhrdbfw_1679:
	testb	%r11b, %r11b
	je	.Lhrdbfw_1693
	movl	%edx, 368(%rsp)
.Lhrdbfw_1693:
	movl	$80, %r10d
.Lhrdbfw_1691:
	leal	-1(%r10), %eax
	movl	$1, %ecx
	movl	$3435973837, %ebx
	movl	1296(%rsp,%rax,4), %edx
	movq	%rax, %r9
	leaq	991(%rsp), %rsi
.Lhrdbfw_1696:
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
	ja	.Lhrdbfw_1696
	leaq	1616(%rsp), %rbx
	leal	-1(%r11), %esi
	movl	%r11d, 76(%rsp)
	movq	%rbx, 64(%rsp)
	movq	%rbx, %rcx
	movl	%esi, %edx
	jmp	.Lhrdbfw_1698
.Lhrdbfw_1958:
	movl	%edx, %eax
	movzbl	992(%rsp,%rax), %eax
.Lhrdbfw_1698:
	subl	$1, %edx
	movb	%al, (%rcx)
	addq	$1, %rcx
	cmpl	$-1, %edx
	jne	.Lhrdbfw_1958
	testl	%r9d, %r9d
	je	.Lhrdbfw_1699
	leaq	1296(%rsp), %r13
	leal	-2(%r10), %eax
	movl	$3435973837, %ebx
	leaq	0(%r13,%rax,4), %rdi
.Lhrdbfw_1701:
	movl	%esi, %r9d
	movl	(%rdi), %edx
	addl	$9, %esi
	movl	%esi, %ecx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbfw_1700:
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
	jne	.Lhrdbfw_1700
	leaq	-4(%rdi), %rax
	cmpq	%r13, %rdi
	je	.Lhrdbfw_1959
	movq	%rax, %rdi
	jmp	.Lhrdbfw_1701
.Lhrdbfw_1959:
	leal	-9(%r10,%r10,8), %eax
	addl	%r11d, %eax
	movl	%eax, 76(%rsp)
.Lhrdbfw_1699:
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
.Lhrdbfw_1703:
	testl	%r10d, %r10d
	je	.Lhrdbfw_1706
	movl	%r10d, %edx
	movq	%rsi, %rcx
	xorl	%eax, %eax
	leaq	(%rsi,%rdx,4), %r8
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1704:
	movl	(%rcx), %r9d
	addq	$4, %rcx
	leaq	(%r9,%r9,4), %r9
	addq	%r9, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %r8
	jne	.Lhrdbfw_1704
	testq	%rax, %rax
	je	.Lhrdbfw_1706
	movl	%eax, 384(%rsp,%rdx,4)
	addl	$1, %r10d
	movl	$1, %edi
.Lhrdbfw_1706:
	subl	$1, %ebx
	jne	.Lhrdbfw_1703
	testb	%dil, %dil
	je	.Lhrdbfw_1710
	movl	%r10d, 672(%rsp)
.Lhrdbfw_1710:
	movl	72(%rsp), %edi
	movq	%rsi, %rcx
	leal	339(%rdi), %edx
	movl	%edx, 52(%rsp)
	call	hrdbfw_local_bn_shl
	cmpl	$-1074, %edi
	movl	52(%rsp), %edx
	movabs	$4503599627370496, %rax
	setne	%r13b
	cmpq	%rax, 56(%rsp)
	sete	%al
	andb	%al, %r13b
	je	.Lhrdbfw_1711
	movl	$340, %r11d
	xorl	%r15d, %r15d
	movl	$2, %esi
	movabs	$18014398509481983, %rax
	movq	%rax, 688(%rsp)
	leaq	688(%rsp), %r10
	movl	$2, 976(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbfw_1712:
	testl	%esi, %esi
	je	.Lhrdbfw_1715
	movl	%esi, %edx
	movq	%r10, %rcx
	xorl	%eax, %eax
	leaq	(%r10,%rdx,4), %r8
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1713:
	movl	(%rcx), %r9d
	addq	$4, %rcx
	leaq	(%r9,%r9,4), %r9
	addq	%r9, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %r8
	jne	.Lhrdbfw_1713
	testq	%rax, %rax
	je	.Lhrdbfw_1715
	movl	%eax, 688(%rsp,%rdx,4)
	movl	%r13d, %r15d
	addl	$1, %esi
.Lhrdbfw_1715:
	subl	$1, %r11d
	jne	.Lhrdbfw_1712
	testb	%r15b, %r15b
	je	.Lhrdbfw_1719
	movl	%esi, 976(%rsp)
.Lhrdbfw_1719:
	movl	72(%rsp), %edx
	addl	$338, %edx
.Lhrdbfw_1942:
	movq	%r10, %rcx
	leaq	992(%rsp), %rsi
	call	hrdbfw_local_bn_shl
	cmpl	$1, 76(%rsp)
	je	.Lhrdbfw_1721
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
.Lhrdbfw_1760:
	movq	64(%rsp), %rdx
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1732:
	movzbl	(%rdx), %eax
	leaq	(%rcx,%rcx,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rcx
	cmpq	%rdi, %rdx
	jne	.Lhrdbfw_1732
	cmpb	$53, (%rdi)
	ja	.Lhrdbfw_1733
	je	.Lhrdbfw_1960
.Lhrdbfw_1734:
	movl	%r14d, %r8d
	cmpq	$9, %rcx
	ja	.Lhrdbfw_1812
.Lhrdbfw_1971:
	movl	%ecx, %eax
	xorl	%edx, %edx
	movl	$1, %r10d
.Lhrdbfw_1737:
	movl	%eax, 992(%rsp)
	xorl	%r11d, %r11d
	xorl	%r15d, %r15d
	movl	%edx, 996(%rsp)
	movl	%r10d, 1280(%rsp)
	testl	%r8d, %r8d
	je	.Lhrdbfw_1740
	.p2align 4
	.p2align 3
.Lhrdbfw_1739:
	testl	%r10d, %r10d
	je	.Lhrdbfw_1743
	movl	%r10d, %r9d
	movq	%rsi, %rdx
	xorl	%eax, %eax
	leaq	(%rsi,%r9,4), %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1741:
	movl	(%rdx), %r12d
	addq	$4, %rdx
	leaq	(%r12,%r12,4), %r12
	addq	%r12, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rdx, %rcx
	jne	.Lhrdbfw_1741
	testq	%rax, %rax
	je	.Lhrdbfw_1743
	movl	%eax, 992(%rsp,%r9,4)
	addl	$1, %r10d
	movl	$1, %r15d
.Lhrdbfw_1743:
	addl	$1, %r11d
	cmpl	%r11d, %r8d
	jne	.Lhrdbfw_1739
	testb	%r15b, %r15b
	je	.Lhrdbfw_1740
	movl	%r10d, 1280(%rsp)
.Lhrdbfw_1740:
	movl	%r8d, %edx
	movq	%rsi, %rcx
	call	hrdbfw_local_bn_shl
	movl	1280(%rsp), %eax
	cmpl	%ebx, %eax
	jne	.Lhrdbfw_1946
	leal	-1(%rbx), %edx
	jmp	.Lhrdbfw_1751
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1753:
	movl	%edx, %ecx
	subl	$1, %edx
	movl	688(%rsp,%rcx,4), %r15d
	cmpl	%r15d, 992(%rsp,%rcx,4)
	jne	.Lhrdbfw_1946
.Lhrdbfw_1751:
	cmpl	$-1, %edx
	jne	.Lhrdbfw_1753
	movl	72(%rsp), %ecx
	xorl	%edx, %edx
	cmpl	%ecx, %eax
	jne	.Lhrdbfw_1754
.Lhrdbfw_1750:
	subl	$1, %eax
	jmp	.Lhrdbfw_1755
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1758:
	movl	%eax, %ecx
	subl	$1, %eax
	movl	384(%rsp,%rcx,4), %r15d
	cmpl	%r15d, 992(%rsp,%rcx,4)
	jne	.Lhrdbfw_1961
.Lhrdbfw_1755:
	cmpl	$-1, %eax
	jne	.Lhrdbfw_1758
	xorl	%eax, %eax
.Lhrdbfw_1757:
	testl	%eax, %eax
	sete	%al
.Lhrdbfw_1756:
	testl	%edx, %edx
	je	.Lhrdbfw_1754
	testb	%al, %al
	jne	.Lhrdbfw_1754
.Lhrdbfw_1749:
	addl	$1, %r13d
	subl	$1, %r14d
	addq	$1, %rdi
	cmpl	$18, %r13d
	je	.Lhrdbfw_1932
	movl	76(%rsp), %eax
	cmpl	%eax, %r13d
	jb	.Lhrdbfw_1760
.Lhrdbfw_1932:
	movl	52(%rsp), %ebx
	movq	16(%rbp), %r14
	movl	40(%rbp), %r12d
.Lhrdbfw_1721:
	movl	76(%rsp), %eax
	movl	$17, %r13d
	cmpl	%r13d, %eax
	cmovbe	%eax, %r13d
.Lhrdbfw_1762:
	movq	64(%rsp), %rdx
	movl	%r13d, %r9d
	xorl	%ecx, %ecx
	leaq	(%rdx,%r9), %r10
.Lhrdbfw_1763:
	movzbl	(%rdx), %eax
	leaq	(%rcx,%rcx,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rcx
	cmpq	%rdx, %r10
	jne	.Lhrdbfw_1763
	movl	76(%rsp), %eax
	cmpl	%eax, %r13d
	jnb	.Lhrdbfw_1764
	cmpb	$53, 1616(%rsp,%r9)
	ja	.Lhrdbfw_1765
	jne	.Lhrdbfw_1764
	testb	$1, %cl
	jne	.Lhrdbfw_1765
	movl	76(%rsp), %edi
	leal	1(%r13), %eax
	cmpl	%edi, %eax
	jnb	.Lhrdbfw_1764
	movq	64(%rsp), %r15
	leal	-2(%rdi), %eax
	subl	%r13d, %eax
	leaq	(%r15,%r9), %rdx
	leaq	1(%r15,%r9), %r9
	addq	%r9, %rax
	jmp	.Lhrdbfw_1766
.Lhrdbfw_1962:
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.Lhrdbfw_1764
.Lhrdbfw_1766:
	cmpb	$48, 1(%rdx)
	je	.Lhrdbfw_1962
.Lhrdbfw_1765:
	addq	$1, %rcx
.Lhrdbfw_1764:
	movabs	$-3689348814741910323, %r10
	xorl	%r9d, %r9d
.Lhrdbfw_1767:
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
	ja	.Lhrdbfw_1767
	movl	76(%rsp), %ecx
	cmpl	%r9d, %r13d
	jb	.Lhrdbfw_1768
	subl	$341, %ecx
	movl	%r11d, %r10d
.Lhrdbfw_1769:
	movq	64(%rsp), %rsi
	movl	%r9d, %r11d
	addq	%rsi, %r11
	movq	%rsi, %rdx
	addl	%esi, %r10d
	jmp	.Lhrdbfw_1771
.Lhrdbfw_1963:
	movl	%r10d, %eax
	subl	%edx, %eax
	movzbl	992(%rsp,%rax), %eax
.Lhrdbfw_1771:
	movb	%al, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %r11
	jne	.Lhrdbfw_1963
	cmpl	$1, %r9d
	je	.Lhrdbfw_1772
.Lhrdbfw_1965:
	leal	-1(%r9), %edx
	cmpb	$48, 1616(%rsp,%rdx)
	movq	%rdx, %rax
	jne	.Lhrdbfw_1964
	movl	%eax, %r9d
	cmpl	$1, %r9d
	jne	.Lhrdbfw_1965
.Lhrdbfw_1772:
	leal	1(%rcx,%r12), %r10d
	testl	%r10d, %r10d
	jle	.Lhrdbfw_1775
.Lhrdbfw_1776:
	cmpb	$48, 1616(%rsp)
	movl	$1, %edx
	jne	.Lhrdbfw_1779
	testl	%ecx, %ecx
	jns	.Lhrdbfw_1966
	testl	%r12d, %r12d
	jne	.Lhrdbfw_1791
	movl	24(%rbp), %eax
	testl	%eax, %eax
	jg	.Lhrdbfw_1941
	jmp	.Lhrdbfw_1655
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1819:
	movl	%eax, %edx
.Lhrdbfw_1787:
	cmpl	$1, %edx
	je	.Lhrdbfw_1776
	leal	-1(%rdx), %r8d
	cmpb	$48, 1616(%rsp,%r8)
	movq	%r8, %rax
	je	.Lhrdbfw_1819
.Lhrdbfw_1779:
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
	jns	.Lhrdbfw_1967
	cmpl	%eax, %r9d
	jge	.Lhrdbfw_1655
	movb	$45, (%r14)
	leaq	1(%r14), %r9
	movl	$2, %eax
	movl	$1, %ebx
.Lhrdbfw_1796:
	testl	%ecx, %ecx
	js	.Lhrdbfw_1797
.Lhrdbfw_1790:
	leal	1(%rcx), %r9d
	xorl	%eax, %eax
	movslq	%r9d, %r9
.Lhrdbfw_1799:
	leal	(%rbx,%rax), %r8d
	movl	$48, %r10d
	cmpl	%edx, %eax
	jnb	.Lhrdbfw_1798
	movq	64(%rsp), %rsi
	movzbl	(%rsi,%rax), %r10d
.Lhrdbfw_1798:
	addq	$1, %rax
	movb	%r10b, (%r14,%r8)
	cmpq	%rax, %r9
	jne	.Lhrdbfw_1799
	leal	1(%rbx,%rcx), %eax
.Lhrdbfw_1800:
	testl	%r12d, %r12d
	je	.Lhrdbfw_1652
.Lhrdbfw_1801:
	movl	%eax, %r8d
	addl	$1, %r12d
	movl	%eax, %r10d
	movb	$46, (%r14,%r8)
	leal	(%r12,%rcx), %r11d
	leal	1(%rcx), %r8d
	subl	%ecx, %r10d
	jmp	.Lhrdbfw_1803
.Lhrdbfw_1969:
	cmpl	%edx, %r8d
	jnb	.Lhrdbfw_1821
	movslq	%r8d, %r9
	movzbl	1616(%rsp,%r9), %r9d
.Lhrdbfw_1802:
	addl	$1, %r8d
	movb	%r9b, (%r14,%rcx)
	cmpl	%r8d, %r11d
	je	.Lhrdbfw_1968
.Lhrdbfw_1803:
	leal	(%r10,%r8), %ecx
	testl	%r8d, %r8d
	jns	.Lhrdbfw_1969
.Lhrdbfw_1821:
	movl	$48, %r9d
	jmp	.Lhrdbfw_1802
.Lhrdbfw_1960:
	testb	$1, %cl
	jne	.Lhrdbfw_1733
	movl	76(%rsp), %edx
	leal	1(%r13), %eax
	cmpl	%edx, %eax
	jnb	.Lhrdbfw_1734
	leal	-2(%r14), %eax
	leaq	1(%rdi,%rax), %rdx
	movq	%rdi, %rax
	jmp	.Lhrdbfw_1735
.Lhrdbfw_1970:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbfw_1734
.Lhrdbfw_1735:
	cmpb	$48, 1(%rax)
	je	.Lhrdbfw_1970
.Lhrdbfw_1733:
	addq	$1, %rcx
	movl	%r14d, %r8d
	cmpq	$9, %rcx
	jbe	.Lhrdbfw_1971
.Lhrdbfw_1812:
	movq	%rcx, %rdx
	movl	$1, %r10d
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1736:
	movabs	$-3689348814741910323, %rax
	movq	%rdx, %r9
	addl	$1, %r10d
	mulq	%rdx
	shrq	$3, %rdx
	cmpq	$99, %r9
	ja	.Lhrdbfw_1736
	cmpl	%r10d, %r13d
	jnb	.Lhrdbfw_1738
	movabs	$-3689348814741910323, %rax
	leal	1(%r14), %r8d
	mulq	%rcx
	movq	%rdx, %rcx
	shrq	$3, %rcx
.Lhrdbfw_1738:
	movl	%ecx, %eax
	shrq	$32, %rcx
	movl	%ecx, %edx
	je	.Lhrdbfw_1813
	movl	$2, %r10d
	jmp	.Lhrdbfw_1737
.Lhrdbfw_1946:
	movl	72(%rsp), %ecx
	jb	.Lhrdbfw_1972
	cmpl	%ecx, %eax
	je	.Lhrdbfw_1815
	jnb	.Lhrdbfw_1749
.Lhrdbfw_1931:
	movl	52(%rsp), %ebx
	movq	16(%rbp), %r14
	movl	40(%rbp), %r12d
	jmp	.Lhrdbfw_1762
.Lhrdbfw_1754:
	testb	$1, 56(%rsp)
	jne	.Lhrdbfw_1749
	jmp	.Lhrdbfw_1931
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1972:
	movl	$-1, %edx
	cmpl	%ecx, %eax
	je	.Lhrdbfw_1750
	jmp	.Lhrdbfw_1749
.Lhrdbfw_1961:
	jnb	.Lhrdbfw_1816
	cmpl	$1, %edx
	je	.Lhrdbfw_1931
	movl	$-1, %eax
	jmp	.Lhrdbfw_1757
.Lhrdbfw_1815:
	movl	$1, %edx
	jmp	.Lhrdbfw_1750
.Lhrdbfw_1816:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1756
.Lhrdbfw_1660:
	movl	24(%rbp), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_1655
.Lhrdbfw_1941:
	movb	$48, (%r14)
	movl	$1, %eax
	jmp	.Lhrdbfw_1652
.Lhrdbfw_1670:
	movl	72(%rsp), %eax
	movl	$-340, %edx
	movq	%rbx, %rcx
	subl	%eax, %edx
	call	hrdbfw_local_bn_shr_round
	movl	368(%rsp), %edx
	cmpl	$1, %eax
	jbe	.Lhrdbfw_1671
	testl	%edx, %edx
	je	.Lhrdbfw_1806
	movl	%edx, %ecx
	movq	%rbx, %r8
	movl	$1, %eax
	leaq	(%rbx,%rcx,4), %r9
.Lhrdbfw_1674:
	movl	(%r8), %r10d
	addq	$4, %r8
	addq	%r10, %rax
	movl	%eax, -4(%r8)
	shrq	$32, %rax
	cmpq	%r9, %r8
	jne	.Lhrdbfw_1674
	testq	%rax, %rax
	je	.Lhrdbfw_1671
	addl	$1, %edx
.Lhrdbfw_1673:
	movl	%edx, 368(%rsp)
	movl	$1, 80(%rsp,%rcx,4)
	jmp	.Lhrdbfw_1671
.Lhrdbfw_1964:
	leal	(%rcx,%r12), %eax
	leal	1(%rax), %edx
	movl	%edx, %r10d
	testl	%edx, %edx
	jle	.Lhrdbfw_1775
	cmpl	%edx, %r9d
	jle	.Lhrdbfw_1818
	movslq	%edx, %r9
	cmpb	$52, 1616(%rsp,%r9)
	jbe	.Lhrdbfw_1787
	movq	64(%rsp), %rsi
	movl	%eax, %r9d
	addq	%rsi, %r9
.Lhrdbfw_1786:
	movzbl	(%r9), %r10d
	cmpb	$57, %r10b
	jne	.Lhrdbfw_1973
	subl	$1, %eax
	movb	$48, (%r9)
	subq	$1, %r9
	cmpl	$-1, %eax
	jne	.Lhrdbfw_1786
	movb	$49, 1616(%rsp)
	addl	$1, %ecx
	jmp	.Lhrdbfw_1787
.Lhrdbfw_1768:
	leal	-1(%r11), %eax
	subl	$340, %ecx
	movl	%r11d, %r9d
	movq	%rax, %r10
	movzbl	992(%rsp,%rax), %eax
	jmp	.Lhrdbfw_1769
.Lhrdbfw_1813:
	xorl	%edx, %edx
	movl	$1, %r10d
	jmp	.Lhrdbfw_1737
.Lhrdbfw_1711:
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
.Lhrdbfw_1723:
	testl	%r11d, %r11d
	je	.Lhrdbfw_1726
	movl	%r11d, %ecx
	movq	%r10, %r8
	xorl	%eax, %eax
	leaq	(%r10,%rcx,4), %r9
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1724:
	movl	(%r8), %edi
	addq	$4, %r8
	leaq	(%rdi,%rdi,4), %rdi
	addq	%rdi, %rax
	movl	%eax, -4(%r8)
	shrq	$32, %rax
	cmpq	%r9, %r8
	jne	.Lhrdbfw_1724
	testq	%rax, %rax
	je	.Lhrdbfw_1726
	movl	%eax, 688(%rsp,%rcx,4)
	addl	$1, %r11d
	movl	$1, %r13d
.Lhrdbfw_1726:
	subl	$1, %esi
	jne	.Lhrdbfw_1723
	testb	%r13b, %r13b
	je	.Lhrdbfw_1942
	movl	%r11d, 976(%rsp)
	jmp	.Lhrdbfw_1942
.Lhrdbfw_1775:
	testl	%r10d, %r10d
	jne	.Lhrdbfw_1778
	cmpb	$52, 1616(%rsp)
	jbe	.Lhrdbfw_1778
	movl	%r12d, %ecx
	movb	$49, 1616(%rsp)
	movl	$1, %edx
	negl	%ecx
	jmp	.Lhrdbfw_1779
.Lhrdbfw_1778:
	movb	$48, 1616(%rsp)
	movl	$1, %edx
	xorl	%ecx, %ecx
.Lhrdbfw_1780:
	movl	$400, %eax
	cmpl	%eax, 24(%rbp)
	cmovle	24(%rbp), %eax
	testl	%r12d, %r12d
	je	.Lhrdbfw_1974
	leal	1(%rdx,%r12), %edx
	cmpl	%eax, %edx
	jg	.Lhrdbfw_1655
	movl	$1, %edx
	jmp	.Lhrdbfw_1790
.Lhrdbfw_1967:
	cmpl	%eax, %r9d
	jg	.Lhrdbfw_1655
	movq	%r14, %r9
	movl	$1, %eax
	jmp	.Lhrdbfw_1796
.Lhrdbfw_1968:
	addl	%r12d, %eax
	jmp	.Lhrdbfw_1652
.Lhrdbfw_1953:
	testb	%r11b, %r11b
	je	.Lhrdbfw_1693
	movl	$1, 368(%rsp)
	jmp	.Lhrdbfw_1693
.Lhrdbfw_1954:
	movl	$11824, %edx
	movw	%dx, (%r14)
	leaq	2(%r14), %rdx
	leaq	(%rdx,%r12), %rcx
	andl	$1, %r12d
	je	.Lhrdbfw_1695
	movb	$48, (%rdx)
	leaq	3(%r14), %rdx
	cmpq	%rdx, %rcx
	je	.Lhrdbfw_1652
.Lhrdbfw_1695:
	movb	$48, (%rdx)
	addq	$2, %rdx
	movb	$48, -1(%rdx)
	cmpq	%rdx, %rcx
	jne	.Lhrdbfw_1695
	jmp	.Lhrdbfw_1652
.Lhrdbfw_1797:
	movb	$48, (%r9)
	jmp	.Lhrdbfw_1800
.Lhrdbfw_1957:
	movl	$-1074, 72(%rsp)
	movl	$-734, %ecx
	movl	$2, %r10d
	jmp	.Lhrdbfw_1659
.Lhrdbfw_1951:
	movl	%ecx, 1296(%rsp,%rdi,4)
	addq	$1, %rdi
	movl	%edi, %r10d
	jmp	.Lhrdbfw_1683
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1974:
	cmpl	%eax, %edx
	jg	.Lhrdbfw_1655
	xorl	%ebx, %ebx
	movl	$1, %edx
	jmp	.Lhrdbfw_1790
.Lhrdbfw_1973:
	addl	$1, %r10d
	movb	%r10b, 1616(%rsp,%rax)
	jmp	.Lhrdbfw_1787
.Lhrdbfw_1818:
	movl	%r9d, %edx
	jmp	.Lhrdbfw_1779
.Lhrdbfw_1806:
	movl	$1, %edx
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_1673
.Lhrdbfw_1791:
	movl	$400, %eax
	cmpl	%eax, 24(%rbp)
	cmovle	24(%rbp), %eax
	leal	2(%r12), %edx
	cmpl	%eax, %edx
	jg	.Lhrdbfw_1655
	movb	$48, (%r14)
	movl	$1, %edx
	movl	$1, %eax
	jmp	.Lhrdbfw_1801
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1966:
	leal	1(%rcx), %edx
	jmp	.Lhrdbfw_1780
	.p2align 4
hrdbf_write_number_double.part.0:
	movzbl	13(%rdx), %r9d
	movl	$4, %eax
	cmpb	$17, %r9b
	ja	.Lhrdbfw_1982
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	%rdx, %rbx
	andq	$-16, %rsp
	subq	$448, %rsp
	cmpb	12(%rdx), %r9b
	jnb	.Lhrdbfw_1975
	leaq	48(%rsp), %rdi
	movl	$400, %edx
	movq	%rcx, %rsi
	movq	%rdi, %rcx
	call	hrdbf_fmt_harbour
	movl	%eax, %edx
	movl	$5, %eax
	testl	%edx, %edx
	je	.Lhrdbfw_1975
	movzbl	11(%rbx), %eax
	movl	%edx, 40(%rsp)
	movq	%rsi, %rcx
	movq	%rdi, 32(%rsp)
	movzwl	14(%rbx), %r9d
	movzbl	12(%rbx), %r8d
	movl	%eax, %edx
	call	hrdbfw_local_put_number.isra.0
.Lhrdbfw_1975:
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1982:
	ret
	.p2align 4
	.globl	hrdbf_write_char
hrdbf_write_char:
	cmpb	$67, 11(%rdx)
	movl	$3, %eax
	jne	.Lhrdbfw_1985
	movzwl	14(%rdx), %eax
	addq	%rax, %rcx
	movzbl	12(%rdx), %eax
	cmpq	%r9, %rax
	cmovbe	%rax, %r9
	testq	%r9, %r9
	je	.Lhrdbfw_1987
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1988:
	movzbl	(%r8,%rax), %r10d
	movb	%r10b, (%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %r9
	jne	.Lhrdbfw_1988
	movzbl	12(%rdx), %eax
.Lhrdbfw_1987:
	cmpq	%rax, %r9
	jnb	.Lhrdbfw_1990
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1989:
	movb	$32, (%rcx,%r9)
	movzbl	12(%rdx), %eax
	addq	$1, %r9
	cmpq	%rax, %r9
	jb	.Lhrdbfw_1989
.Lhrdbfw_1990:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1985:
	ret
	.p2align 4
	.globl	hrdbf_write_number_scaled
hrdbf_write_number_scaled:
	cmpb	$78, 11(%rdx)
	jne	.Lhrdbfw_1999
	jmp	hrdbf_write_number_scaled.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1999:
	movl	$3, %eax
	ret
	.p2align 4
	.globl	hrdbf_write_number_double
hrdbf_write_number_double:
	cmpb	$78, 11(%rdx)
	jne	.Lhrdbfw_2001
	jmp	hrdbf_write_number_double.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2001:
	movl	$3, %eax
	ret
	.p2align 4
	.globl	hrdbf_write_date
hrdbf_write_date:
	cmpb	$68, 11(%rdx)
	movl	$3, %r9d
	jne	.Lhrdbfw_2022
	movzwl	14(%rdx), %eax
	addq	%rcx, %rax
	testl	%r8d, %r8d
	je	.Lhrdbfw_2026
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
	ja	.Lhrdbfw_2022
	cmpl	$9999, %r8d
	jbe	.Lhrdbfw_2022
	testl	%r10d, %r10d
	je	.Lhrdbfw_2022
	movl	$3518437209, %r8d
	pushq	%rbx
	imulq	%r11, %r8
	shrq	$45, %r8
	cmpl	$12, %ecx
	je	.Lhrdbfw_2011
	movl	$1, %edx
	movl	$30, %ebx
	salq	%cl, %rdx
	testl	$2640, %edx
	jne	.Lhrdbfw_2007
	movl	$31, %ebx
	cmpl	$2, %ecx
	jne	.Lhrdbfw_2007
	movl	$28, %ebx
	testb	$3, %r8b
	je	.Lhrdbfw_2027
	.p2align 4
	.p2align 3
.Lhrdbfw_2007:
	movl	$5, %r9d
	cmpl	%r10d, %ebx
	jb	.Lhrdbfw_2002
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
.Lhrdbfw_2002:
	movl	%r9d, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2026:
	leaq	8(%rax), %rdx
.Lhrdbfw_2005:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_2005
	xorl	%r9d, %r9d
.Lhrdbfw_2022:
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2027:
	imull	$-1030792151, %r8d, %edx
	movl	$29, %ebx
	rorl	$2, %edx
	cmpl	$42949672, %edx
	ja	.Lhrdbfw_2007
	imull	$-1030792151, %r8d, %edx
	xorl	%ebx, %ebx
	rorl	$4, %edx
	cmpl	$10737419, %edx
	setb	%bl
	addl	$28, %ebx
	jmp	.Lhrdbfw_2007
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2011:
	movl	$31, %ebx
	jmp	.Lhrdbfw_2007
	.p2align 4
	.globl	hrdbf_write_logical
hrdbf_write_logical:
	cmpb	$76, 11(%rdx)
	movl	$3, %eax
	jne	.Lhrdbfw_2028
	cmpb	$1, %r8b
	movzwl	14(%rdx), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rcx,%rdx)
	xorl	%eax, %eax
.Lhrdbfw_2028:
	ret
	.p2align 4
	.globl	hrdbf_write_blank
hrdbf_write_blank:
	movzbl	11(%rdx), %eax
	movzwl	14(%rdx), %r8d
	leal	-67(%rax), %r9d
	cmpb	$1, %r9b
	jbe	.Lhrdbfw_2040
	andl	$-3, %eax
	cmpb	$76, %al
	jne	.Lhrdbfw_2039
.Lhrdbfw_2040:
	movzbl	12(%rdx), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_2038
	leaq	(%rcx,%r8), %rax
	leaq	1(%rcx,%r8), %rdx
	leal	-1(%r9), %ecx
	addq	%rcx, %rdx
	movq	%rdx, %rcx
	subq	%rax, %rcx
	andl	$1, %ecx
	je	.Lhrdbfw_2037
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	je	.Lhrdbfw_2038
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_2037:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_2037
.Lhrdbfw_2038:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2039:
	movl	$3, %eax
	ret
	.p2align 4
	.globl	hrdbf_write_deleted
hrdbf_write_deleted:
	cmpb	$1, %dl
	sbbl	%eax, %eax
	andl	$-10, %eax
	addl	$42, %eax
	movb	%al, (%rcx)
	ret
	.p2align 4
	.globl	hrdbf_file_close
hrdbf_file_close:
	pushq	%rsi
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
	je	.Lhrdbfw_2056
	movq	$0, 32968(%rbx)
	call CloseHandle
	testl	%eax, %eax
	je	.Lhrdbfw_2062
.Lhrdbfw_2056:
	xorl	%esi, %esi
.Lhrdbfw_2055:
	movq	32944(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2053
	xorl	%edx, %edx
	movl	$32768, %r8d
	call VirtualFree
	testl	%eax, %eax
	je	.Lhrdbfw_2060
	movq	$0, 32944(%rbx)
	movq	$0, 32952(%rbx)
.Lhrdbfw_2053:
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2062:
	movl	$7, %esi
	jmp	.Lhrdbfw_2055
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2060:
	movl	$7, %esi
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.section .rdata,"dr"
.Lhrdbfw_C77:

.byte 10,0
	.text
	.p2align 4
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
	leaq GetStdHandle(%rip), %rdi
	call	*%rdi
	leaq	60(%rsp), %rsi
	leaq WriteFile(%rip), %rbx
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
	leaq	.Lhrdbfw_C77(%rip), %rdx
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
	call ExitProcess
	.p2align 4
	.globl	hrdbf_file_open
hrdbf_file_open:
	pushq	%rdi
	movq	%rdx, %rdi
	pushq	%rsi
	movl	%r8d, %esi
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$64, %rsp
	movb	$0, 32976(%rcx)
	movb	$0, hrdbfw_local_fsink(%rip)
	call	hrdbf_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_2073
	xorl	%eax, %eax
	cmpl	$1, %esi
	movb	$0, 32976(%rbx)
	leaq	32944(%rbx), %rdx
	sete	%al
	leaq	32968(%rbx), %r9
	movq	%rdi, %rcx
	movb	$0, hrdbfw_local_fsink(%rip)
	movl	%eax, 32960(%rbx)
	leaq	32952(%rbx), %r8
	movl	%esi, 48(%rsp)
	movl	$0, 40(%rsp)
	movq	$33, 32(%rsp)
	movl	$0, hrdbfw_local_fsink_len(%rip)
	call	hrdbfw_snapshot
	movl	%eax, %esi
	testl	%eax, %eax
	je	.Lhrdbfw_2077
	leaq	32976(%rbx), %rcx
	leaq	33135(%rbx), %rax
	cmpq	%rax, %rcx
	jnb	.Lhrdbfw_2071
	leaq	hrdbfw_local_fsink(%rip), %rdx
	leaq	159(%rdx), %r9
	jmp	.Lhrdbfw_2070
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2072:
	addq	$1, %rdx
	movb	%r8b, (%rcx)
	addq	$1, %rcx
	cmpq	%r9, %rdx
	je	.Lhrdbfw_2071
.Lhrdbfw_2070:
	movzbl	(%rdx), %r8d
	testb	%r8b, %r8b
	jne	.Lhrdbfw_2072
.Lhrdbfw_2071:
	movb	$0, (%rcx)
	movq	%rbx, %rcx
	call	hrdbf_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_2073
.Lhrdbfw_2065:
	addq	$64, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2077:
	movq	32944(%rbx), %rdx
	movq	32952(%rbx), %r8
	movq	%rbx, %rcx
	call	hrdbf_open
	movl	%eax, %esi
	testl	%eax, %eax
	je	.Lhrdbfw_2065
	movq	%rbx, %rcx
	call	hrdbf_file_close
	testl	%eax, %eax
	je	.Lhrdbfw_2065
.Lhrdbfw_2073:
	addq	$64, %rsp
	movl	$7, %esi
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.section .rdata,"dr"
.Lhrdbfw_C78:

.byte 73,47,79,32,101,114,114,111,114,0
.Lhrdbfw_C79:

.byte 111,117,116,32,111,102,32,109,101,109,111,114,121,0
	.align 8
.Lhrdbfw_C80:

.byte 115,105,122,101,32,111,114,32,102,105,101,108,100,45,99,111,117,110,116,32,108,105,109,105,116,32,101,120,99,101,101,100,101,100,0
	.align 8
.Lhrdbfw_C81:

.byte 117,110,115,117,112,112,111,114,116,101,100,32,116,97,98,108,101,32,118,101,114,115,105,111,110,32,111,114,32,104,101,97,100,101,114,32,102,108,97,103,115,0
.Lhrdbfw_C82:

.byte 117,110,115,117,112,112,111,114,116,101,100,32,102,105,101,108,100,32,116,121,112,101,0
.Lhrdbfw_C83:

.byte 116,97,98,108,101,32,102,111,114,109,97,116,32,110,111,116,32,115,117,112,112,111,114,116,101,100,0
.Lhrdbfw_C84:

.byte 114,101,99,111,114,100,32,99,111,110,116,101,110,116,32,105,110,118,97,108,105,100,0
	.align 8
.Lhrdbfw_C85:

.byte 104,98,99,58,32,68,66,70,32,102,105,108,101,110,97,109,101,32,108,101,110,103,116,104,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbfw_C86:

.byte 104,98,99,58,32,68,66,70,32,102,105,108,101,110,97,109,101,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
.Lhrdbfw_C87:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C88:

.byte 104,98,99,58,32,68,66,70,32,111,112,101,110,32,109,111,100,101,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbfw_C89:

.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,108,111,110,103,101,114,32,116,104,97,110,32,54,51,32,99,104,97,114,97,99,116,101,114,115,10,0
	.align 8
.Lhrdbfw_C90:

.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,97,108,114,101,97,100,121,32,105,110,32,117,115,101,32,98,121,32,97,110,111,116,104,101,114,32,111,112,101,110,32,119,111,114,107,97,114,101,97,10,0
.Lhrdbfw_C91:

.byte 104,98,99,58,32,68,66,70,32,111,112,101,110,32,114,101,106,101,99,116,101,100,58,32,0
	.align 8
.Lhrdbfw_C92:

.byte 104,98,99,58,32,68,66,70,32,111,110,108,121,32,56,32,119,111,114,107,97,114,101,97,115,32,97,114,101,32,115,117,112,112,111,114,116,101,100,32,40,85,83,69,32,78,69,87,32,119,105,116,104,32,97,108,108,32,111,102,32,116,104,101,109,32,111,112,101,110,41,10,0
	.text
	.p2align 4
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
	je	.Lhrdbfw_2079
	leaq	hrdbf_wa_tab+40(%rip), %rcx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2081:
	cmpb	$0, (%rcx)
	je	.Lhrdbfw_2080
	addl	$1, %eax
	addq	$33848, %rcx
	cmpl	$8, %eax
	jne	.Lhrdbfw_2081
	leaq	.Lhrdbfw_C92(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2080:
	movl	%eax, hrdbf_wa_cur(%rip)
.Lhrdbfw_2079:
	leaq	-1(%rdx), %rax
	cmpq	$258, %rax
	ja	.Lhrdbfw_2173
	xorl	%ebx, %ebx
	jmp	.Lhrdbfw_2083
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2131:
	movq	%rsi, %rbx
.Lhrdbfw_2083:
	movzbl	(%r12,%rbx), %eax
	testb	%al, %al
	je	.Lhrdbfw_2174
	leaq	1(%rbx), %rsi
	movb	%al, 64(%rsp,%rbx)
	leaq	64(%rsp), %r13
	cmpq	%rsi, %rdx
	jne	.Lhrdbfw_2131
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %r14
	movq	%r10, 56(%rbp)
	movb	$0, 64(%rsp,%rdx)
	imulq	$33848, %rax, %rax
	leaq	33136(%r14,%rax), %rcx
	call	hrntx_file_close
	movq	56(%rbp), %r10
	testl	%eax, %eax
	jne	.Lhrdbfw_2175
	movl	hrdbf_wa_cur(%rip), %ecx
	xorl	%edx, %edx
	imulq	$33848, %rcx, %rax
	addq	%r14, %rax
	testq	%rdi, %rdi
	setne	%dl
	cmpq	$2, 48(%rbp)
	movq	$0, 33216(%rax)
	movq	$0, 33224(%rax)
	movl	$0, 33764(%rax)
	movb	$0, 33504(%rax)
	movl	%edx, 33232(%rax)
	ja	.Lhrdbfw_2176
	sete	%dl
	xorl	%r8d, %r8d
	movzbl	%dl, %edx
	movl	%edx, 33768(%rax)
	xorl	%eax, %eax
	jmp	.Lhrdbfw_2088
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2087:
	cmpq	%r9, %rbx
	je	.Lhrdbfw_2177
.Lhrdbfw_2088:
	movzbl	(%r12,%rax), %edx
	movq	%rax, %r9
	addq	$1, %rax
	cmpb	$47, %dl
	je	.Lhrdbfw_2132
	cmpb	$92, %dl
	jne	.Lhrdbfw_2087
.Lhrdbfw_2132:
	movq	%rax, %r8
	cmpq	%r9, %rbx
	jne	.Lhrdbfw_2088
.Lhrdbfw_2177:
	cmpq	%rsi, %r8
	jnb	.Lhrdbfw_2089
	movq	%r8, %rax
	jmp	.Lhrdbfw_2091
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2134:
	movq	%rdx, %rax
.Lhrdbfw_2091:
	cmpb	$46, (%r12,%rax)
	leaq	1(%rax), %rdx
	cmove	%rax, %rsi
	cmpq	%rax, %rbx
	jne	.Lhrdbfw_2134
	imulq	$33848, %rcx, %rax
	movq	%rsi, 33496(%r14,%rax)
	testq	%rsi, %rsi
	je	.Lhrdbfw_2092
.Lhrdbfw_2129:
	imulq	$33848, %rcx, %rbx
	xorl	%edx, %edx
	addq	%r14, %rbx
	jmp	.Lhrdbfw_2094
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2179:
	leal	-97(%rax), %r11d
	leal	-32(%rax), %r9d
	cmpb	$26, %r11b
	cmovb	%r9d, %eax
	movb	%al, 33236(%rbx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	je	.Lhrdbfw_2178
.Lhrdbfw_2094:
	movzbl	(%r12,%rdx), %eax
	cmpb	$92, %al
	jne	.Lhrdbfw_2179
	movl	$47, %eax
	movb	%al, 33236(%rbx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	jne	.Lhrdbfw_2094
.Lhrdbfw_2178:
	testq	%r10, %r10
	je	.Lhrdbfw_2180
.Lhrdbfw_2096:
	xorl	%eax, %eax
	leaq	335(%rsp), %r9
	testq	%r15, %r15
	jne	.Lhrdbfw_2100
	jmp	.Lhrdbfw_2098
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2102:
	cmpq	$63, %rax
	je	.Lhrdbfw_2103
.Lhrdbfw_2100:
	movzbl	(%r10,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r11d
	leal	-32(%rdx), %r8d
	cmpb	$26, %r11b
	cmovb	%r8d, %edx
	movb	%dl, (%r9,%rax)
	cmpq	%rax, %r15
	jne	.Lhrdbfw_2102
.Lhrdbfw_2097:
	leaq	hrdbf_wa_tab(%rip), %rdx
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_2110
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2106:
	addq	$1, %r8
	addq	$33848, %rdx
	cmpq	$8, %r8
	je	.Lhrdbfw_2181
.Lhrdbfw_2110:
	cmpq	%r8, %rcx
	je	.Lhrdbfw_2106
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_2106
	cmpq	%r15, 33840(%rdx)
	jne	.Lhrdbfw_2106
	testq	%r15, %r15
	je	.Lhrdbfw_2107
	xorl	%eax, %eax
	leaq	336(%rsp), %r9
	jmp	.Lhrdbfw_2109
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2182:
	addq	$1, %rax
	cmpq	%rax, %r15
	je	.Lhrdbfw_2107
.Lhrdbfw_2109:
	movzbl	(%r9,%rax), %edi
	cmpb	%dil, 33772(%rdx,%rax)
	je	.Lhrdbfw_2182
	cmpq	%rax, %r15
	jne	.Lhrdbfw_2106
.Lhrdbfw_2107:
	leaq	.Lhrdbfw_C90(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2181:
	testq	%r15, %r15
	je	.Lhrdbfw_2115
	imulq	$33848, %rcx, %r8
	xorl	%eax, %eax
	leaq	336(%rsp), %r9
	addq	%r14, %r8
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2114:
	movzbl	(%r9,%rax), %edx
	movb	%dl, 33772(%r8,%rax)
	addq	$1, %rax
	cmpq	%rax, %r15
	jne	.Lhrdbfw_2114
.Lhrdbfw_2115:
	imulq	$33848, %rcx, %rcx
	movl	48(%rbp), %r8d
	movq	%r13, %rdx
	addq	%r14, %rcx
	movq	%r15, 33840(%rcx)
	call	hrdbf_file_open
	movl	hrdbf_wa_cur(%rip), %ebx
	testl	%eax, %eax
	jne	.Lhrdbfw_2183
	imulq	$33848, %rbx, %rax
	movl	33232(%r14,%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_2078
	leaq	4(%rsi), %rax
	cmpq	$259, %rax
	jbe	.Lhrdbfw_2184
.Lhrdbfw_2078:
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
.Lhrdbfw_2180:
	cmpq	%rsi, %r8
	jnb	.Lhrdbfw_2098
	movq	%rsi, %r15
	xorl	%eax, %eax
	leaq	335(%rsp), %r9
	subq	%r8, %r15
	leaq	(%r12,%r8), %r11
	jmp	.Lhrdbfw_2099
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2105:
	cmpq	$63, %rax
	je	.Lhrdbfw_2103
.Lhrdbfw_2099:
	movzbl	(%r11,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r8d
	cmpb	$26, %r10b
	cmovb	%r8d, %edx
	movb	%dl, (%r9,%rax)
	cmpq	%r15, %rax
	jne	.Lhrdbfw_2105
	jmp	.Lhrdbfw_2097
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2103:
	leaq	.Lhrdbfw_C89(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2184:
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
	je	.Lhrdbfw_2125
	movq	%rdi, %rcx
	xorl	%r9d, %r9d
	movq	$0, 48(%rsp)
	movl	$1, %r8d
	movl	$128, 40(%rsp)
	movl	$-2147483648, %edx
	movl	$3, 32(%rsp)
	call CreateFileW
	movq	%rax, %rcx
	cmpq	$-1, %rax
	je	.Lhrdbfw_2185
	call CloseHandle
.Lhrdbfw_2172:
	movl	hrdbf_wa_cur(%rip), %ebx
.Lhrdbfw_2125:
	imulq	$33848, %rbx, %rbx
	leaq	(%r14,%rbx), %r8
	movl	33768(%r8), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2126
	movl	$4, 33764(%r8)
	jmp	.Lhrdbfw_2078
.Lhrdbfw_2089:
	imulq	$33848, %rcx, %rax
	movq	%rsi, 33496(%r14,%rax)
	jmp	.Lhrdbfw_2129
.Lhrdbfw_2092:
	testq	%r10, %r10
	jne	.Lhrdbfw_2096
.Lhrdbfw_2098:
	xorl	%r15d, %r15d
	jmp	.Lhrdbfw_2097
.Lhrdbfw_2126:
	movq	%r13, %rdx
	leaq	33136(%r14,%rbx), %rcx
	movl	$1, %r9d
	call	hrntx_file_open
	movl	%eax, %edx
	movl	hrdbf_wa_cur(%rip), %eax
	testl	%edx, %edx
	jne	.Lhrdbfw_2127
	movl	%eax, %edx
	addq	$5, %rsi
	xorl	%eax, %eax
	imulq	$33848, %rdx, %rdx
	addq	%r14, %rdx
	movl	$1, 33764(%rdx)
.Lhrdbfw_2128:
	movzbl	0(%r13,%rax), %ecx
	movb	%cl, 33504(%rdx,%rax)
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.Lhrdbfw_2128
	jmp	.Lhrdbfw_2078
.Lhrdbfw_2185:
	call GetLastError
	subl	$2, %eax
	cmpl	$1, %eax
	jbe	.Lhrdbfw_2078
	jmp	.Lhrdbfw_2172
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2127:
	imulq	$33848, %rax, %rax
	movl	$3, 33764(%r14,%rax)
	jmp	.Lhrdbfw_2078
.Lhrdbfw_2174:
	leaq	.Lhrdbfw_C86(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2173:
	leaq	.Lhrdbfw_C85(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2176:
	leaq	.Lhrdbfw_C88(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2175:
	leaq	.Lhrdbfw_C87(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2183:
	imulq	$33848, %rbx, %rdx
	cmpb	$0, 32976(%r14,%rdx)
	je	.Lhrdbfw_2116
	leaq	32976(%r14,%rdx), %rbx
.Lhrdbfw_2117:
	cmpb	$0, (%rbx)
	jne	.Lhrdbfw_2118
	leaq	.Lhrdbfw_C84(%rip), %rbx
	cmpl	$5, %eax
	je	.Lhrdbfw_2118
	ja	.Lhrdbfw_2119
	leaq	.Lhrdbfw_C82(%rip), %rbx
	cmpl	$3, %eax
	je	.Lhrdbfw_2118
	leaq	.Lhrdbfw_C80(%rip), %rbx
	cmpl	$4, %eax
	je	.Lhrdbfw_2118
	leaq	.Lhrdbfw_C83(%rip), %rbx
	cmpl	$2, %eax
	jne	.Lhrdbfw_2118
	leaq	.Lhrdbfw_C81(%rip), %rbx
.Lhrdbfw_2118:
	leaq	.Lhrdbfw_C91(%rip), %rcx
	call	hrdbf_app_write
	movq	%rbx, %rcx
	call	hrdbf_app_write
	leaq	.Lhrdbfw_C77(%rip), %rcx
	call	hrdbf_app_write
	call	hrdbf_app_exit
.Lhrdbfw_2116:
	leaq	32778(%r14,%rdx), %rbx
	jmp	.Lhrdbfw_2117
.Lhrdbfw_2119:
	leaq	.Lhrdbfw_C78(%rip), %rbx
	cmpl	$7, %eax
	je	.Lhrdbfw_2118
	leaq	.Lhrdbfw_C83(%rip), %rbx
	cmpl	$8, %eax
	jne	.Lhrdbfw_2118
	leaq	.Lhrdbfw_C79(%rip), %rbx
	jmp	.Lhrdbfw_2118
	.p2align 4
	.globl	hrdbf_file_write_record
hrdbf_file_write_record:
	movl	32960(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2190
	cmpq	$0, 32968(%rcx)
	je	.Lhrdbfw_2190
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_2190
	testq	%rdx, %rdx
	je	.Lhrdbfw_2191
	movl	16(%rcx), %r8d
	movl	$1, %eax
	cmpq	%rdx, %r8
	jnb	.Lhrdbfw_2193
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2190:
	movl	$6, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2191:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2193:
	movzwl	34(%rcx), %r9d
	subq	$1, %rdx
	movzwl	32(%rcx), %eax
	movq	32944(%rcx), %r8
	imulq	%r9, %rdx
	addq	%rax, %rdx
	addq	%rdx, %r8
	jmp	hrdbfw_local_write_at
	.p2align 4
	.globl	hrdbf_file_append
hrdbf_file_append:
	movl	32960(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2194
	cmpq	$0, 32968(%rcx)
	je	.Lhrdbfw_2194
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_2194
	jmp	hrdbf_file_append.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2194:
	movl	$6, %eax
	ret
	.p2align 4
	.globl	hrntx_close
hrntx_close:
	movq	$0, (%rcx)
	movq	$0, 8(%rcx)
	movq	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	ret
	.p2align 4
	.globl	hrntx_seek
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
	je	.Lhrdbfw_2201
	movq	(%rsi), %rdi
	movq	16(%rsi), %rbx
	xorl	%r11d, %r11d
	.p2align 4
	.p2align 3
.Lhrdbfw_2206:
	movl	%r9d, %r10d
	subl	%r11d, %r10d
	shrl $1, %r10d
	leal	(%r10,%r11), %eax
	movl	4(%rbx,%rax,8), %r8d
	movq	%rax, %r10
	testq	%rdx, %rdx
	je	.Lhrdbfw_2219
	xorl	%eax, %eax
	addq	%rdi, %r8
	jmp	.Lhrdbfw_2205
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2203:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbfw_2219
.Lhrdbfw_2205:
	movzbl	(%rcx,%rax), %r14d
	cmpb	%r14b, (%r8,%rax)
	je	.Lhrdbfw_2203
	jnb	.Lhrdbfw_2219
	leal	1(%r10), %r11d
.Lhrdbfw_2202:
	cmpl	%r9d, %r11d
	jb	.Lhrdbfw_2206
	movl	24(%rsi), %r9d
	cmpl	%r9d, %r11d
	jnb	.Lhrdbfw_2210
	movl	%r11d, %eax
	leaq	(%rbx,%rax,8), %rax
.Lhrdbfw_2209:
	movl	4(%rax), %r8d
	testq	%rdx, %rdx
	je	.Lhrdbfw_2211
	xorl	%eax, %eax
	addq	%rdi, %r8
	jmp	.Lhrdbfw_2212
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2245:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbfw_2211
.Lhrdbfw_2212:
	movzbl	(%rcx,%rax), %r10d
	cmpb	%r10b, (%r8,%rax)
	je	.Lhrdbfw_2245
.Lhrdbfw_2210:
	testl	%ebp, %ebp
	je	.Lhrdbfw_2220
	movl	88(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2200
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
.Lhrdbfw_2219:
	movl	%r10d, %r9d
	jmp	.Lhrdbfw_2202
.Lhrdbfw_2220:
	movl	%r9d, %r11d
.Lhrdbfw_2200:
	popq	%rbx
	movl	%r11d, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r14
	ret
.Lhrdbfw_2211:
	movl	88(%rsp), %r8d
	movl	$1, (%r12)
	testl	%r8d, %r8d
	je	.Lhrdbfw_2200
	movl	24(%rsi), %r10d
	.p2align 4
	.p2align 3
.Lhrdbfw_2244:
	cmpl	%r10d, %r11d
	jnb	.Lhrdbfw_2213
.Lhrdbfw_2246:
	movl	%r10d, %r9d
	subl	%r11d, %r9d
	shrl $1, %r9d
	leal	(%r9,%r11), %eax
	movl	4(%rbx,%rax,8), %r8d
	movq	%rax, %r9
	testq	%rdx, %rdx
	je	.Lhrdbfw_2214
	xorl	%eax, %eax
	addq	%rdi, %r8
	jmp	.Lhrdbfw_2217
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2215:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbfw_2214
.Lhrdbfw_2217:
	movzbl	(%rcx,%rax), %esi
	cmpb	%sil, (%r8,%rax)
	je	.Lhrdbfw_2215
	jb	.Lhrdbfw_2214
	movl	%r9d, %r10d
	cmpl	%r10d, %r11d
	jb	.Lhrdbfw_2246
.Lhrdbfw_2213:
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
.Lhrdbfw_2214:
	leal	1(%r9), %r11d
	jmp	.Lhrdbfw_2244
.Lhrdbfw_2201:
	movl	24(%rsi), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_2200
	movq	16(%rsi), %rbx
	movl	%r11d, %r9d
	movq	(%rsi), %rdi
	xorl	%r11d, %r11d
	movq	%rbx, %rax
	jmp	.Lhrdbfw_2209
	.p2align 4
	.globl	hrntx_build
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
	je	.Lhrdbfw_2251
	movq	%rdx, %r12
	testq	%rdx, %rdx
	je	.Lhrdbfw_2251
	cmpb	$0, 40(%r9)
	movq	%r9, %rax
	je	.Lhrdbfw_2251
	movzwl	28(%r8), %r9d
	testw	%r9w, %r9w
	je	.Lhrdbfw_2251
	testq	%r11, %r11
	je	.Lhrdbfw_2251
	movl	16(%rax), %r15d
	movq	%r15, %rdx
	salq	$4, %rdx
	cmpq	%rdx, 56(%rbp)
	jb	.Lhrdbfw_2251
	movzwl	18(%r12), %ebx
	movw	%bx, 102(%rsp)
	testw	%bx, %bx
	je	.Lhrdbfw_2251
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
	ja	.Lhrdbfw_2251
	cmpq	%r15, %rcx
	jb	.Lhrdbfw_2252
	testq	%r15, %r15
	je	.Lhrdbfw_2296
.Lhrdbfw_2253:
	movzwl	30(%r8), %edx
	movzwl	34(%rax), %r14d
	movq	%r11, %rcx
	salq	$4, %rdx
	movzwl	56(%rdx,%rax), %r8d
	movzwl	32(%rax), %edx
	addq	%rdx, %r8
	xorl	%edx, %edx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbfw_2255:
	leal	1(%rdx), %r13d
	addq	$1, %rdx
	addq	$16, %rcx
	movl	%r13d, -16(%rcx)
	movq	(%rax), %r13
	addq	%r8, %r13
	addq	%r14, %r8
	movq	%r13, -8(%rcx)
	cmpq	%r15, %rdx
	jb	.Lhrdbfw_2255
	movl	$16, %edx
	movl	$1, %r14d
	movl	%r9d, %ecx
	cmpq	$1, %r15
	je	.Lhrdbfw_2262
	.p2align 4
	.p2align 3
.Lhrdbfw_2256:
	movq	%rdx, 112(%rsp)
	movl	(%r11,%rdx), %r13d
	movq	%rdx, %r9
	movq	8(%r11,%rdx), %r8
	.p2align 4
	.p2align 3
.Lhrdbfw_2257:
	movw	%cx, 120(%rsp)
	movq	-8(%r11,%r9), %rdx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2261:
	movzbl	(%rdx,%rax), %ecx
	cmpb	%cl, (%r8,%rax)
	jne	.Lhrdbfw_2297
	addq	$1, %rax
	cmpq	%r10, %rax
	jb	.Lhrdbfw_2261
	movzwl	120(%rsp), %ecx
	cmpl	-16(%r11,%r9), %r13d
	jnb	.Lhrdbfw_2295
.Lhrdbfw_2260:
	movdqu	-16(%r11,%r9), %xmm0
	movups	%xmm0, (%r11,%r9)
	subq	$16, %r9
	jne	.Lhrdbfw_2257
	movq	112(%rsp), %rdx
	movq	%r11, %r9
	.p2align 4
	.p2align 3
.Lhrdbfw_2258:
	addq	$1, %r14
	movl	%r13d, (%r9)
	addq	$16, %rdx
	movq	%r8, 8(%r9)
	cmpq	%r14, %r15
	jne	.Lhrdbfw_2256
	movl	%ecx, %r9d
.Lhrdbfw_2262:
	movzwl	102(%rsp), %edx
	movq	104(%rsp), %r14
	leaq	1(%rdx), %rcx
	leaq	1(%r15,%r14), %rax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, %r10
	cmpq	%rax, %r14
	jnb	.Lhrdbfw_2254
	.p2align 4
	.p2align 3
.Lhrdbfw_2251:
	xorl	%eax, %eax
.Lhrdbfw_2247:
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
.Lhrdbfw_2252:
	movq	104(%rsp), %rcx
	movq	%rcx, %rdx
	imulq	%rcx, %rdx
	cmpq	%r15, %rdx
	jnb	.Lhrdbfw_2253
	jmp	.Lhrdbfw_2251
.Lhrdbfw_2296:
	movl	$1, %r10d
.Lhrdbfw_2254:
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2263:
	movzbl	(%r12,%rax), %edx
	movb	%dl, (%rdi,%rax)
	addq	$1, %rax
	cmpq	$1024, %rax
	jne	.Lhrdbfw_2263
	testq	%r10, %r10
	je	.Lhrdbfw_2272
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
.Lhrdbfw_2268:
	movq	72(%rsp), %rax
	cmpq	%rax, %r11
	je	.Lhrdbfw_2298
	movzbl	102(%rsp), %eax
	movq	104(%rsp), %r15
	movb	%al, 0(%r13)
	movzbl	100(%rsp), %eax
	movb	%al, 1(%r13)
.Lhrdbfw_2267:
	movq	120(%rsp), %rax
	xorl	%r12d, %r12d
	salq	$4, %rax
	addq	48(%rbp), %rax
	movq	%rax, %rdi
	.p2align 4
	.p2align 3
.Lhrdbfw_2270:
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
	call	hrdbfw_local_nxputslot
	cmpq	%r12, %r15
	jne	.Lhrdbfw_2270
.Lhrdbfw_2271:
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
	call	hrdbfw_local_nxputslot
	movq	80(%rsp), %rax
	movq	88(%rsp), %rdi
	addq	%rdi, 120(%rsp)
	subq	%rdi, 112(%rsp)
	cmpq	%rax, %r11
	jne	.Lhrdbfw_2268
	movq	80(%rsp), %r10
	movq	64(%rsp), %r15
	movq	16(%rbp), %rdi
	movq	48(%rbp), %r11
	cmpq	$1, %r10
	je	.Lhrdbfw_2272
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
	jmp	.Lhrdbfw_2274
.Lhrdbfw_2299:
	cmpq	%r15, %r14
	jnb	.Lhrdbfw_2251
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
	call	hrdbfw_local_nxputslot
	movq	88(%rsp), %rax
	movq	%r13, %rdx
	addq	%rax, %r14
.Lhrdbfw_2274:
	leaq	1(%rdx), %r13
	cmpq	%rbx, %r13
	jne	.Lhrdbfw_2299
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
	call	hrdbfw_local_nxputslot
	movq	%r12, %rax
	movl	%r12d, %ecx
	movl	%r12d, %edx
	movq	120(%rsp), %r10
	shrl	$16, %ecx
	movzbl	%ah, %ebx
	shrl	$24, %edx
	movl	$2, %eax
.Lhrdbfw_2265:
	addq	%r10, %rax
	movb	$0, 4(%rdi)
	movb	%bl, 5(%rdi)
	salq	$10, %rax
	movb	%cl, 6(%rdi)
	movb	%dl, 7(%rdi)
	jmp	.Lhrdbfw_2247
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2297:
	movzwl	120(%rsp), %ecx
	jb	.Lhrdbfw_2260
.Lhrdbfw_2295:
	movq	112(%rsp), %rdx
	addq	%r11, %r9
	jmp	.Lhrdbfw_2258
.Lhrdbfw_2298:
	movq	112(%rsp), %rax
	cmpq	%rax, 104(%rsp)
	jb	.Lhrdbfw_2251
	movq	%r13, %rcx
	movb	%al, 0(%r13)
	movb	%ah, 1(%rcx)
	testq	%rax, %rax
	jne	.Lhrdbfw_2277
	xorl	%r15d, %r15d
	jmp	.Lhrdbfw_2271
.Lhrdbfw_2277:
	movq	112(%rsp), %r15
	jmp	.Lhrdbfw_2267
.Lhrdbfw_2272:
	movl	$4, %ebx
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.Lhrdbfw_2265
	.p2align 4
	.globl	hrcdx_build
hrcdx_build:
	testq	%rcx, %rcx
	je	.Lhrdbfw_2386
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
	je	.Lhrdbfw_2307
	cmpb	$0, 40(%r9)
	movq	%r9, %r13
	je	.Lhrdbfw_2307
	movzwl	28(%r8), %esi
	testw	%si, %si
	je	.Lhrdbfw_2307
	cmpq	$0, 48(%rbp)
	je	.Lhrdbfw_2307
	movl	16(%r9), %edi
	movq	%rdi, %rax
	movq	%rdi, %r14
	salq	$4, %rax
	cmpq	%rax, 56(%rbp)
	jb	.Lhrdbfw_2307
	movl	(%rdx), %eax
	cmpl	$1023, %eax
	ja	.Lhrdbfw_2389
	.p2align 4
	.p2align 3
.Lhrdbfw_2307:
	xorl	%eax, %eax
.Lhrdbfw_2300:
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
.Lhrdbfw_2389:
	testl	$511, %eax
	jne	.Lhrdbfw_2307
	movq	8(%r9), %rdx
	leaq	-512(%rdx), %r15
	cmpq	%rax, %r15
	jb	.Lhrdbfw_2307
	movq	%rcx, %rbx
	leaq	(%r12,%rax), %rcx
	cmpw	$3, (%rcx)
	jne	.Lhrdbfw_2307
	cmpw	$1, 2(%r12,%rax)
	jne	.Lhrdbfw_2307
	movzwl	30(%r8), %eax
	leaq	208(%rsp), %r10
	movl	$10, %edx
	movq	$512, 200(%rsp)
	movq	%r10, %r8
	movq	%rcx, 160(%rsp)
	movw	%ax, 184(%rsp)
	call	hrdbfw_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbfw_2307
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
	call	hrdbfw_local_cxkey
	testl	%eax, %eax
	jne	.Lhrdbfw_2307
	movl	196(%rsp), %r11d
	cmpl	$1023, %r11d
	jbe	.Lhrdbfw_2307
	movl	%r11d, %eax
	movq	%rax, 144(%rsp)
	testl	$511, %r11d
	jne	.Lhrdbfw_2307
	cmpq	%rax, %r15
	jb	.Lhrdbfw_2307
	testl	%edi, %edi
	movl	$1, %edx
	movl	$1, %eax
	movl	$1, %r8d
	cmovne	%edi, %edx
	jmp	.Lhrdbfw_2306
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2309:
	addl	$1, %eax
	cmpl	$32, %eax
	je	.Lhrdbfw_2308
.Lhrdbfw_2306:
	movl	%eax, %ecx
	movl	%r8d, %r10d
	sall	%cl, %r10d
	movl	%r10d, %ecx
	subl	$1, %ecx
	cmpl	%edx, %ecx
	jb	.Lhrdbfw_2309
.Lhrdbfw_2308:
	movzwl	%si, %r8d
	movl	$16, %edx
	movl	$3, %r9d
	movl	%r8d, 120(%rsp)
	cmpl	%edx, %eax
	cmovb	%edx, %eax
	movl	$1, %edx
.Lhrdbfw_2314:
	movl	$1, %ecx
	jmp	.Lhrdbfw_2310
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2312:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.Lhrdbfw_2311
.Lhrdbfw_2310:
	movl	%edx, %r10d
	sall	%cl, %r10d
	subl	$1, %r10d
	cmpl	%r8d, %r10d
	jb	.Lhrdbfw_2312
	movl	%ecx, %r10d
	leal	0(,%r9,4), %ecx
	subl	%r10d, %ecx
	addl	%ecx, %ecx
	cmpl	$32, %ecx
	ja	.Lhrdbfw_2311
	cmpl	%eax, %ecx
	jb	.Lhrdbfw_2311
	movl	%edx, %r15d
	sall	%cl, %r15d
	subl	$1, %r15d
	cmpl	%r14d, %r15d
	jnb	.Lhrdbfw_2313
.Lhrdbfw_2311:
	cmpl	$6, %r9d
	je	.Lhrdbfw_2307
	addl	$1, %r9d
	jmp	.Lhrdbfw_2314
.Lhrdbfw_2386:
	xorl	%eax, %eax
	ret
.Lhrdbfw_2313:
	movzwl	%si, %r8d
	movl	%r9d, %r15d
	movl	%ecx, 140(%rsp)
	movl	%r9d, 136(%rsp)
	leaq	(%r8,%r15), %rcx
	leaq	8(%r8), %r9
	movq	%r9, 128(%rsp)
	cmpq	$488, %rcx
	ja	.Lhrdbfw_2307
	cmpq	$500, %r9
	ja	.Lhrdbfw_2307
	movl	$488, %eax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, 176(%rsp)
	testq	%rdi, %rdi
	je	.Lhrdbfw_2342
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
	jb	.Lhrdbfw_2307
.Lhrdbfw_2315:
	movzwl	184(%rsp), %eax
	movq	48(%rbp), %r9
	xorl	%ecx, %ecx
	addq	$2, %rax
	salq	$4, %rax
	addq	%r13, %rax
	movq	%rax, 184(%rsp)
	jmp	.Lhrdbfw_2316
.Lhrdbfw_2317:
	movq	184(%rsp), %rdx
	leal	1(%rcx), %eax
	addq	$16, %r9
	movl	%eax, -16(%r9)
	movzwl	32(%r13), %eax
	movzwl	24(%rdx), %edx
	addq	%rdx, %rax
	movzwl	34(%r13), %edx
	imulq	%rcx, %rdx
	addq	$1, %rcx
	addq	%rdx, %rax
	addq	0(%r13), %rax
	movq	%rax, -8(%r9)
.Lhrdbfw_2316:
	cmpq	%rdi, %rcx
	jb	.Lhrdbfw_2317
	movl	%r11d, 152(%rsp)
	movl	$16, %ecx
	movl	$1, %r13d
	movl	%r10d, %eax
.Lhrdbfw_2318:
	cmpq	%rdi, %r13
	jnb	.Lhrdbfw_2390
	movq	48(%rbp), %rdx
	movq	%rcx, 184(%rsp)
	movq	%rcx, %r11
	movl	(%rdx,%rcx), %r10d
	movq	8(%rdx,%rcx), %rdx
.Lhrdbfw_2319:
	movq	48(%rbp), %rcx
	movl	%eax, 160(%rsp)
	movq	-8(%rcx,%r11), %r9
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2323:
	movzbl	(%r9,%rcx), %eax
	cmpb	%al, (%rdx,%rcx)
	jne	.Lhrdbfw_2391
	addq	$1, %rcx
	cmpq	%r8, %rcx
	jb	.Lhrdbfw_2323
	movq	48(%rbp), %rcx
	movl	160(%rsp), %eax
	cmpl	-16(%rcx,%r11), %r10d
	jnb	.Lhrdbfw_2384
.Lhrdbfw_2322:
	movq	48(%rbp), %rcx
	movdqu	-16(%rcx,%r11), %xmm0
	movaps	%xmm0, 160(%rsp)
	movups	%xmm0, (%rcx,%r11)
	subq	$16, %r11
	jne	.Lhrdbfw_2319
.Lhrdbfw_2384:
	movq	184(%rsp), %rcx
	addq	48(%rbp), %r11
	addq	$1, %r13
	movl	%r10d, (%r11)
	movq	%rdx, 8(%r11)
	addq	$16, %rcx
	jmp	.Lhrdbfw_2318
.Lhrdbfw_2342:
	movl	$1, %r14d
	jmp	.Lhrdbfw_2315
.Lhrdbfw_2391:
	movl	160(%rsp), %eax
	jb	.Lhrdbfw_2322
	jmp	.Lhrdbfw_2384
.Lhrdbfw_2390:
	movl	%eax, %r10d
	movq	144(%rsp), %rax
	movl	152(%rsp), %r11d
	leaq	1024(%rax), %rdx
	xorl	%eax, %eax
.Lhrdbfw_2325:
	movzbl	(%r12,%rax), %ecx
	movb	%cl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.Lhrdbfw_2325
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
.Lhrdbfw_2326:
	cmpq	%r13, %r14
	je	.Lhrdbfw_2392
	leaq	-1(%r14), %r11
	cmpq	%r13, %r11
	je	.Lhrdbfw_2343
	movq	176(%rsp), %rax
	movq	160(%rsp), %rbx
	leaq	(%rax,%rbx), %r12
	movq	%r12, 184(%rsp)
.Lhrdbfw_2327:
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
.Lhrdbfw_2328:
	movb	$0, (%rcx)
	addq	$2, %rcx
	movb	$0, -1(%rcx)
	cmpq	%rcx, %rdx
	jne	.Lhrdbfw_2328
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
	je	.Lhrdbfw_2344
	movl	152(%rsp), %eax
	leal	-1024(%rax), %ecx
.Lhrdbfw_2329:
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
	je	.Lhrdbfw_2335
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
.Lhrdbfw_2334:
	movq	%rdx, 72(%rsp)
	movl	(%r11), %eax
	xorl	%esi, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2332:
	leal	0(,%rsi,8), %ecx
	movq	%rax, %rdx
	shrq	%cl, %rdx
	movb	%dl, 24(%r9,%rsi)
	addq	$1, %rsi
	cmpq	%rsi, %r15
	jne	.Lhrdbfw_2332
	movq	72(%rsp), %rdx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2333:
	movq	8(%r11), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rax, %r8
	jne	.Lhrdbfw_2333
	addq	$16, %r11
	subq	%r8, %rbx
	addq	%rsi, %r9
	cmpq	%r11, 184(%rsp)
	jne	.Lhrdbfw_2334
	movzwl	160(%rsp), %esi
.Lhrdbfw_2335:
	movq	%r12, 160(%rsp)
	addq	$1, %r13
	movq	%rdx, %r9
	addl	$512, 152(%rsp)
	jmp	.Lhrdbfw_2326
.Lhrdbfw_2344:
	orl	$-1, %ecx
	jmp	.Lhrdbfw_2329
.Lhrdbfw_2343:
	movq	176(%rsp), %rax
	movq	160(%rsp), %rbx
	movq	%rdi, 184(%rsp)
	leaq	(%rax,%rbx), %r12
	jmp	.Lhrdbfw_2327
.Lhrdbfw_2392:
	movq	80(%rsp), %rdx
	movl	92(%rsp), %r11d
	movq	16(%rbp), %rbx
	movq	%rdx, %rcx
	cmpq	$1, %r14
	jbe	.Lhrdbfw_2337
	movq	%r14, %rcx
	salq	$9, %rcx
	addq	%rdx, %rcx
	leaq	(%rbx,%rcx), %r9
	leaq	512(%r9), %r10
	movq	%r9, %rax
.Lhrdbfw_2338:
	movb	$0, (%rax)
	addq	$2, %rax
	movb	$0, -1(%rax)
	cmpq	%rax, %r10
	jne	.Lhrdbfw_2338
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
.Lhrdbfw_2341:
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
.Lhrdbfw_2340:
	movq	8(%r11), %rax
	movzbl	(%rax,%r10), %eax
	movb	%al, 12(%r15,%r10)
	movl	120(%rsp), %eax
	addq	$1, %r10
	cmpl	%eax, %r10d
	jb	.Lhrdbfw_2340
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
	jne	.Lhrdbfw_2341
	movq	184(%rsp), %rdx
	movq	160(%rsp), %rcx
.Lhrdbfw_2337:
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
	jmp	.Lhrdbfw_2300
	.p2align 4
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
	je	.Lhrdbfw_2417
	movl	16(%r14), %ebx
	movq	%rcx, %r15
	movl	76(%rcx), %ecx
	movq	%rbx, %r13
	leaq	0(,%rbx,8), %rsi
	movq	%rsi, 88(%rsp)
	salq	$4, %r13
	testl	%ecx, %ecx
	je	.Lhrdbfw_2395
	movq	48(%r15), %rdi
	movq	32(%r15), %rdx
	movq	$512, 104(%rsp)
	cmpq	$2047, %rdi
	jbe	.Lhrdbfw_2399
	testl	$511, %edi
	jne	.Lhrdbfw_2399
	movl	(%rdx), %eax
	cmpl	$1023, %eax
	jbe	.Lhrdbfw_2399
	testl	$511, %eax
	jne	.Lhrdbfw_2399
	leaq	-512(%rdi), %rcx
	cmpq	%rax, %rcx
	jnb	.Lhrdbfw_2445
	.p2align 4
	.p2align 3
.Lhrdbfw_2399:
	movl	$1, %eax
.Lhrdbfw_2393:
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
.Lhrdbfw_2395:
	movzwl	18(%rdx), %edx
	testl	%ebx, %ebx
	jne	.Lhrdbfw_2406
	movl	$4, %eax
	testw	%dx, %dx
	je	.Lhrdbfw_2393
	movl	$1, %esi
	movl	$2048, %edx
.Lhrdbfw_2407:
	leaq VirtualAlloc(%rip), %r12
	addq	$7, %rbx
	movl	$4, %r9d
	xorl	%ecx, %ecx
	movl	$12288, %r8d
	shrq	$3, %rbx
	call	*%r12
	movq	%rax, %rdi
	testq	%rax, %rax
	je	.Lhrdbfw_2398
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
	je	.Lhrdbfw_2446
	movq	(%r15), %rdx
	movq	%r13, 40(%rsp)
	movq	%r14, %r9
	movq	%r15, %r8
	movq	%rax, 32(%rsp)
	movq	%rdi, %rcx
	call	hrntx_build
	movq	%rax, %r13
	testq	%rax, %rax
	je	.Lhrdbfw_2444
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
	jne	.Lhrdbfw_2444
	movq	64(%r15), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2413
	movq	$0, 64(%r15)
	call CloseHandle
.Lhrdbfw_2413:
	movq	32(%r15), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2414
	movl	$32768, %r8d
	xorl	%edx, %edx
	call VirtualFree
.Lhrdbfw_2414:
	movq	40(%r15), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2415
	movl	$32768, %r8d
	xorl	%edx, %edx
	call VirtualFree
.Lhrdbfw_2415:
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
	jmp	.Lhrdbfw_2393
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2406:
	movzwl	%dx, %ecx
	leal	-1(%rbx,%rdx), %eax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, %rsi
	movl	$4, %eax
	cmpq	%rsi, %rcx
	jb	.Lhrdbfw_2393
	cmpq	$1, %rsi
	jbe	.Lhrdbfw_2408
	leaq	2(%rsi), %rdx
	addq	$9, %rsi
	salq	$10, %rdx
	shrq	$3, %rsi
	jmp	.Lhrdbfw_2407
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2444:
	xorl	%edx, %edx
	movq	%rdi, %rcx
	leaq VirtualFree(%rip), %rbx
	movl	$32768, %r8d
	call	*%rbx
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r12, %rcx
	call	*%rbx
	jmp	.Lhrdbfw_2399
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2417:
	movl	$6, %eax
	jmp	.Lhrdbfw_2393
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2446:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%rdi, %rcx
	call VirtualFree
.Lhrdbfw_2398:
	movl	$8, %eax
	jmp	.Lhrdbfw_2393
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2445:
	leaq	(%rdx,%rax), %r10
	leaq	112(%rsp), %r12
	movl	$10, %edx
	movq	%r12, %r8
	movq	%r10, %rcx
	call	hrdbfw_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbfw_2399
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
	call	hrdbfw_local_cxkey
	testl	%eax, %eax
	jne	.Lhrdbfw_2399
	movl	100(%rsp), %ecx
	movq	%rcx, %rax
	cmpl	$1023, %ecx
	jbe	.Lhrdbfw_2399
	testl	$511, %eax
	jne	.Lhrdbfw_2399
	subq	$1024, %rdi
	cmpq	%rcx, %rdi
	jb	.Lhrdbfw_2399
	movzwl	28(%r15), %r8d
	movl	$500, %eax
	xorl	%edx, %edx
	addq	$7, %rbx
	leaq VirtualAlloc(%rip), %rdi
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
	je	.Lhrdbfw_2398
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
	je	.Lhrdbfw_2447
	movq	32(%r15), %rdx
	movq	%r13, 40(%rsp)
	movq	%r14, %r9
	movq	%r15, %r8
	movq	%rax, 32(%rsp)
	movq	%r12, %rcx
	call	hrcdx_build
	movq	%rax, %r13
	testq	%rax, %rax
	je	.Lhrdbfw_2443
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
	jne	.Lhrdbfw_2443
	movq	64(%r15), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2403
	xorl	%eax, %eax
	movq	%rax, 64(%r15)
	call CloseHandle
.Lhrdbfw_2403:
	movq	32(%r15), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2404
	call	hrdbfw_release.isra.0
.Lhrdbfw_2404:
	movq	40(%r15), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2405
	call	hrdbfw_release.isra.0
.Lhrdbfw_2405:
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
	jmp	.Lhrdbfw_2393
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2408:
	leaq	1(%rsi), %rdx
	movl	$1, %esi
	salq	$10, %rdx
	jmp	.Lhrdbfw_2407
.Lhrdbfw_2443:
	movq	%r12, %rcx
	call	hrdbfw_release.isra.0
	movq	%rdi, %rcx
	call	hrdbfw_release.isra.0
	jmp	.Lhrdbfw_2399
.Lhrdbfw_2447:
	movq	%r12, %rcx
	call	hrdbfw_release.isra.0
	jmp	.Lhrdbfw_2398
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C93:

.byte 104,98,99,58,32,68,66,70,32,78,84,88,32,105,110,100,101,120,32,114,101,98,117,105,108,100,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
hrdbf_app_rebuild_index:
	pushq	%rsi
	leaq	hrdbf_wa_tab(%rip), %rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	leaq	(%rsi,%rax), %rbx
	cmpq	$0, 33136(%rbx)
	je	.Lhrdbfw_2448
	leaq	33136(%rsi,%rax), %rcx
	movq	%rbx, %rdx
	call	hrntx_file_rebuild
	testl	%eax, %eax
	jne	.Lhrdbfw_2459
	movl	hrdbf_wa_cur(%rip), %r10d
	movl	33160(%rbx), %ecx
	imulq	$33848, %r10, %rax
	addq	%rsi, %rax
	movq	%rcx, 33216(%rax)
	movq	24(%rax), %r8
	testq	%rcx, %rcx
	je	.Lhrdbfw_2451
	movq	33152(%rbx), %r9
	xorl	%eax, %eax
	jmp	.Lhrdbfw_2453
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2452:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbfw_2451
.Lhrdbfw_2453:
	movl	(%r9,%rax,8), %edx
	cmpq	%r8, %rdx
	jne	.Lhrdbfw_2452
	imulq	$33848, %r10, %r10
	movq	%rax, 33216(%rsi,%r10)
.Lhrdbfw_2451:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2448:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
.Lhrdbfw_2459:
	leaq	.Lhrdbfw_C93(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.Lhrdbfw_C94:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,108,117,115,104,32,102,97,105,108,101,100,10,0
.Lhrdbfw_C95:

.byte 104,98,99,58,32,68,66,70,47,78,84,88,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_close
hrdbfw_app_close:
	pushq	%rsi
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	leaq	33504(%rbx,%rax), %rdx
	leaq	33136(%rbx,%rax), %rcx
	call	hrntx_file_flush
	testl	%eax, %eax
	jne	.Lhrdbfw_2464
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	leaq	33136(%rbx,%rax), %rcx
	call	hrntx_file_close
	movl	hrdbf_wa_cur(%rip), %ecx
	movl	%eax, %esi
	imulq	$33848, %rcx, %rcx
	addq	%rbx, %rcx
	call	hrdbf_file_close
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$33848, %rdx, %rdx
	addq	%rdx, %rbx
	orl	%esi, %eax
	movq	$0, 33216(%rbx)
	movq	$0, 33224(%rbx)
	movq	$0, 33764(%rbx)
	movb	$0, 33504(%rbx)
	movq	$0, 33840(%rbx)
	jne	.Lhrdbfw_2465
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
.Lhrdbfw_2464:
	leaq	.Lhrdbfw_C94(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2465:
	leaq	.Lhrdbfw_C95(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_close_all
hrdbfw_app_close_all:
	pushq	%rbx
	xorl	%ebx, %ebx
	subq	$32, %rsp
	.p2align 4
	.p2align 3
.Lhrdbfw_2467:
	movl	%ebx, hrdbf_wa_cur(%rip)
	addl	$1, %ebx
	call	hrdbfw_app_close
	cmpl	$8, %ebx
	jne	.Lhrdbfw_2467
	movl	$0, hrdbf_wa_cur(%rip)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4
	.globl	hrdbfw_app_alias_stage
hrdbfw_app_alias_stage:
	cmpq	$63, %rdx
	ja	.Lhrdbfw_2471
	xorl	%eax, %eax
	leaq	hrdbf_app_stage(%rip), %r9
	testq	%rdx, %rdx
	je	.Lhrdbfw_2473
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2472:
	movzbl	(%rcx,%rax), %r8d
	movb	%r8b, (%r9,%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_2472
.Lhrdbfw_2473:
	movq	%rdx, hrdbf_app_stage_len(%rip)
	movl	$1, hrdbf_app_stage_set(%rip)
	ret
.Lhrdbfw_2471:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C89(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_open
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
.Lhrdbfw_C96:

.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,32,111,117,116,115,105,100,101,32,116,104,101,32,56,32,115,117,112,112,111,114,116,101,100,32,119,111,114,107,97,114,101,97,115,10,0
	.align 8
.Lhrdbfw_C97:

.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,32,48,32,119,105,116,104,32,97,108,108,32,56,32,115,117,112,112,111,114,116,101,100,32,119,111,114,107,97,114,101,97,115,32,111,112,101,110,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_select
hrdbf_app_select:
	subq	$40, %rsp
	testq	%rcx, %rcx
	jne	.Lhrdbfw_2484
	leaq	hrdbf_wa_tab+40(%rip), %rax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2486:
	cmpb	$0, (%rax)
	je	.Lhrdbfw_2485
	addl	$1, %ecx
	addq	$33848, %rax
	cmpl	$8, %ecx
	jne	.Lhrdbfw_2486
	leaq	.Lhrdbfw_C97(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2484:
	leaq	-1(%rcx), %rax
	cmpq	$7, %rax
	ja	.Lhrdbfw_2493
	subl	$1, %ecx
.Lhrdbfw_2485:
	movl	%ecx, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	ret
.Lhrdbfw_2493:
	leaq	.Lhrdbfw_C96(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_app_alias_area
hrdbf_app_alias_area:
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %r9
	xorl	%ebx, %ebx
	jmp	.Lhrdbfw_2501
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2495:
	addl	$1, %ebx
	addq	$33848, %r9
	cmpl	$8, %ebx
	je	.Lhrdbfw_2508
.Lhrdbfw_2501:
	cmpb	$0, 40(%r9)
	je	.Lhrdbfw_2495
	cmpq	%rdx, 33840(%r9)
	jne	.Lhrdbfw_2495
	testq	%rdx, %rdx
	je	.Lhrdbfw_2496
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_2499
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2509:
	addq	$1, %r8
	cmpq	%r8, %rdx
	je	.Lhrdbfw_2496
.Lhrdbfw_2499:
	movzbl	(%rcx,%r8), %eax
	leal	-97(%rax), %r11d
	leal	-32(%rax), %r10d
	cmpb	$26, %r11b
	cmovb	%r10d, %eax
	cmpb	%al, 33772(%r8,%r9)
	je	.Lhrdbfw_2509
	cmpq	%r8, %rdx
	jne	.Lhrdbfw_2495
.Lhrdbfw_2496:
	leal	1(%rbx), %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2508:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C98:

.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,58,32,97,108,105,97,115,32,105,115,32,110,111,116,32,111,112,101,110,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_select_alias
hrdbf_app_select_alias:
	subq	$40, %rsp
	call	hrdbf_app_alias_area
	testq	%rax, %rax
	je	.Lhrdbfw_2513
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	ret
.Lhrdbfw_2513:
	leaq	.Lhrdbfw_C98(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_app_alias_enter
hrdbf_app_alias_enter:
	subq	$40, %rsp
	call	hrdbf_app_alias_area
	testq	%rax, %rax
	je	.Lhrdbfw_2514
	movl	hrdbf_wa_cur(%rip), %edx
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	leaq	1(%rdx), %rax
.Lhrdbfw_2514:
	addq	$40, %rsp
	ret
	.p2align 4
	.globl	hrdbf_app_selected
hrdbf_app_selected:
	movl	hrdbf_wa_cur(%rip), %eax
	addq	$1, %rax
	ret
	.p2align 4
	.globl	hrdbf_app_used
hrdbf_app_used:
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rdx
	imulq	$33848, %rax, %rax
	cmpb	$0, 40(%rdx,%rax)
	setne	%al
	movzbl	%al, %eax
	ret
	.section .rdata,"dr"
.Lhrdbfw_C99:

.byte 0
	.align 8
.Lhrdbfw_C100:

.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_alias
hrdbf_app_alias:
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$32, %rsp
	testq	%rdx, %rdx
	jne	.Lhrdbfw_2523
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	leaq	.Lhrdbfw_C99(%rip), %rcx
	imulq	$33848, %rdx, %rdx
	addq	%rax, %rdx
	xorl	%eax, %eax
	cmpb	$0, 40(%rdx)
	jne	.Lhrdbfw_2530
.Lhrdbfw_2525:
	movq	%rax, %rdx
	call	*%r8
	testq	%rax, %rax
	je	.Lhrdbfw_2531
	movq	%rax, 8(%rbx)
	movq	%rbx, %rax
	movq	$4, (%rbx)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2523:
	subq	$1, %rdx
	xorl	%eax, %eax
	leaq	.Lhrdbfw_C99(%rip), %rcx
	cmpq	$7, %rdx
	ja	.Lhrdbfw_2525
	imulq	$33848, %rdx, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	leaq	.Lhrdbfw_C99(%rip), %rcx
	addq	%rax, %rdx
	xorl	%eax, %eax
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_2525
.Lhrdbfw_2530:
	movq	33840(%rdx), %rax
	leaq	33772(%rdx), %rcx
	jmp	.Lhrdbfw_2525
.Lhrdbfw_2531:
	leaq	.Lhrdbfw_C100(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_top
hrdbfw_app_top:
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33848, %rdx, %r10
	addq	%rax, %r10
	cmpb	$0, 40(%r10)
	je	.Lhrdbfw_2538
	cmpq	$0, 33136(%r10)
	movl	$0, 33224(%r10)
	je	.Lhrdbfw_2534
	movl	33228(%r10), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_2535
.Lhrdbfw_2534:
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
.Lhrdbfw_2535:
	movq	$0, 33216(%r10)
	call	hrdbf_app_order_sync
	movl	33160(%r10), %eax
	testl	%eax, %eax
	sete	38(%r10)
	addq	$40, %rsp
	ret
.Lhrdbfw_2538:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_bottom
hrdbfw_app_bottom:
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %r11d
	imulq	$33848, %r11, %r10
	addq	%rbx, %r10
	cmpb	$0, 40(%r10)
	je	.Lhrdbfw_2547
	cmpq	$0, 33136(%r10)
	movl	$0, 33224(%r10)
	je	.Lhrdbfw_2541
	movl	33228(%r10), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_2541
	movl	33160(%r10), %edx
	testl	%edx, %edx
	leal	-1(%rdx), %eax
	movl	$0, %edx
	cmove	%rdx, %rax
	movq	%rax, 33216(%r10)
	call	hrdbf_app_order_sync
	movl	33160(%r10), %eax
	testl	%eax, %eax
	sete	%dl
.Lhrdbfw_2543:
	imulq	$33848, %r11, %r11
	movb	%dl, 38(%rbx,%r11)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2541:
	imulq	$33848, %r11, %rax
	movl	$1, %ecx
	addq	%rbx, %rax
	movl	16(%rax), %edx
	testl	%edx, %edx
	cmovne	%rdx, %rcx
	sete	%dl
	movb	%dl, 39(%rax)
	movq	%rcx, 24(%rax)
	jmp	.Lhrdbfw_2543
.Lhrdbfw_2547:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_skip
hrdbfw_app_skip:
	movl	hrdbf_wa_cur(%rip), %r8d
	movq	%rcx, %rdx
	leaq	hrdbf_wa_tab(%rip), %rcx
	imulq	$33848, %r8, %rax
	addq	%rcx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2560
	cmpq	$0, 33136(%rax)
	movl	$0, 33224(%rax)
	je	.Lhrdbfw_2550
	movl	33228(%rax), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_2550
	testq	%rdx, %rdx
	je	.Lhrdbfw_2548
	movb	$0, 38(%rax)
	movq	33216(%rax), %rcx
	jle	.Lhrdbfw_2553
	movl	33160(%rax), %r8d
	movq	%r8, %r9
	subq	%rcx, %r9
	addq	%rdx, %rcx
	cmpq	%rdx, %r9
	cmovnb	%rcx, %r8
	movq	%r8, 33216(%rax)
.Lhrdbfw_2555:
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2548:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2550:
	imulq	$33848, %r8, %r8
	addq	%r8, %rcx
	jmp	hrdbf_skip
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2553:
	movq	%rdx, %r8
	negq	%r8
	cmpq	%r8, %rcx
	jnb	.Lhrdbfw_2556
	movq	$0, 33216(%rax)
	movb	$1, 38(%rax)
	jmp	.Lhrdbfw_2555
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2556:
	addq	%rcx, %rdx
	movq	%rdx, 33216(%rax)
	jmp	.Lhrdbfw_2555
.Lhrdbfw_2560:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C101:

.byte 104,98,99,58,32,67,68,88,32,100,105,114,101,99,116,32,99,104,97,114,97,99,116,101,114,32,107,101,121,32,102,105,101,108,100,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,60,61,50,52,48,10,0
	.align 8
.Lhrdbfw_C102:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,114,101,97,100,45,111,110,108,121,32,111,112,101,110,32,114,101,106,101,99,116,101,100,32,40,115,117,98,115,101,116,44,32,102,111,114,109,97,116,44,32,68,66,70,32,109,105,115,109,97,116,99,104,44,32,115,105,122,101,32,111,114,32,73,47,79,41,10,0
	.align 8
.Lhrdbfw_C103:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,105,108,101,110,97,109,101,32,108,101,110,103,116,104,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbfw_C104:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,105,108,101,110,97,109,101,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.align 8
.Lhrdbfw_C105:

.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,111,110,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,109,97,105,110,116,101,110,97,110,99,101,41,10,0
	.align 8
.Lhrdbfw_C106:

.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,112,114,101,115,101,110,116,32,98,117,116,32,110,111,116,32,97,100,109,105,116,116,101,100,32,40,111,110,101,32,116,97,103,44,32,115,117,98,115,101,116,44,32,115,105,122,101,32,111,114,32,102,111,114,109,97,116,41,10,0
	.align 8
.Lhrdbfw_C107:

.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
	.align 8
.Lhrdbfw_C108:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
	.align 8
.Lhrdbfw_C109:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,111,110,108,121,32,111,110,101,32,105,110,100,101,120,32,105,115,32,115,117,112,112,111,114,116,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_order_add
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
	imulq	$33848, %r8, %rax
	cmpb	$0, 40(%rdi,%rax)
	je	.Lhrdbfw_2615
	leaq	-1(%rdx), %rax
	cmpq	$254, %rax
	ja	.Lhrdbfw_2616
	xorl	%r10d, %r10d
	xorl	%eax, %eax
	jmp	.Lhrdbfw_2563
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2565:
	cmpq	%rbx, %rdx
	je	.Lhrdbfw_2617
.Lhrdbfw_2588:
	movq	%rbx, %rax
.Lhrdbfw_2563:
	movzbl	(%rcx,%rax), %r9d
	testb	%r9b, %r9b
	je	.Lhrdbfw_2618
	movb	%r9b, 48(%rsp,%rax)
	leaq	48(%rsp), %rsi
	leaq	1(%rax), %rbx
	cmpb	$47, %r9b
	je	.Lhrdbfw_2587
	cmpb	$92, %r9b
	jne	.Lhrdbfw_2565
.Lhrdbfw_2587:
	movq	%rbx, %r10
	cmpq	%rbx, %rdx
	jne	.Lhrdbfw_2588
.Lhrdbfw_2617:
	cmpq	%rbx, %r10
	jnb	.Lhrdbfw_2566
	movq	%rbx, %r11
	xorl	%r12d, %r12d
	jmp	.Lhrdbfw_2568
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2590:
	movq	%rdx, %r10
.Lhrdbfw_2568:
	cmpb	$46, (%rcx,%r10)
	jne	.Lhrdbfw_2567
	movq	%r10, %r11
	movl	$1, %r12d
.Lhrdbfw_2567:
	leaq	1(%r10), %rdx
	cmpq	%r10, %rax
	jne	.Lhrdbfw_2590
	imulq	$33848, %r8, %rdx
	addq	%rdi, %rdx
	movl	33232(%rdx), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_2619
.Lhrdbfw_2570:
	imulq	$33848, %r8, %rdx
	addq	%rdi, %rdx
	movl	33768(%rdx), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_2620
	cmpq	$0, 33136(%rdx)
	jne	.Lhrdbfw_2621
	testl	%r12d, %r12d
	jne	.Lhrdbfw_2581
	movb	$46, 48(%rsp,%rbx)
	leaq	2(%rax), %rcx
	leaq	3(%rax), %rdx
	testl	%r9d, %r9d
	je	.Lhrdbfw_2594
	movl	$99, %r11d
	movl	$100, %r10d
.Lhrdbfw_2582:
	movb	%r11b, 48(%rsp,%rcx)
	leaq	5(%rax), %rbx
	movb	%r10b, 48(%rsp,%rdx)
	movb	$120, 52(%rsp,%rax)
.Lhrdbfw_2581:
	imulq	$33848, %r8, %r8
	movq	%rsi, %rdx
	movb	$0, 48(%rsp,%rbx)
	leaq	33136(%rdi,%r8), %rcx
	addq	%rdi, %r8
	call	hrntx_file_open
	movl	hrdbf_wa_cur(%rip), %r8d
	testl	%eax, %eax
	jne	.Lhrdbfw_2622
	imulq	$33848, %r8, %rcx
	xorl	%eax, %eax
	addq	%rdi, %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2585:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, 33504(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %rbx
	jne	.Lhrdbfw_2585
	imulq	$33848, %r8, %r8
	movl	$1, 33228(%rdi,%r8)
	call	hrdbfw_app_top
.Lhrdbfw_2576:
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
.Lhrdbfw_2619:
	cmpq	%r11, 33496(%rdx)
	jne	.Lhrdbfw_2570
	testq	%r11, %r11
	je	.Lhrdbfw_2572
.Lhrdbfw_2571:
	imulq	$33848, %r8, %rdx
	movl	$1, %r13d
	xorl	%r10d, %r10d
	addq	%rdi, %rdx
	movq	%rdx, 40(%rsp)
	jmp	.Lhrdbfw_2574
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2624:
	leal	-97(%rdx), %r15d
	leal	-32(%rdx), %r14d
	cmpb	$26, %r15b
	cmovb	%r14d, %edx
.Lhrdbfw_2573:
	movq	40(%rsp), %r14
	cmpb	%dl, 33236(%r14,%r10)
	sete	%dl
	addq	$1, %r10
	movzbl	%dl, %edx
	andl	%edx, %r13d
	cmpq	%r10, %r11
	je	.Lhrdbfw_2623
.Lhrdbfw_2574:
	movzbl	(%rcx,%r10), %edx
	cmpb	$92, %dl
	jne	.Lhrdbfw_2624
	movl	$47, %edx
	jmp	.Lhrdbfw_2573
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2594:
	movl	$110, %r11d
	movl	$116, %r10d
	jmp	.Lhrdbfw_2582
.Lhrdbfw_2623:
	testl	%r13d, %r13d
	je	.Lhrdbfw_2570
.Lhrdbfw_2572:
	imulq	$33848, %r8, %rcx
	addq	%rdi, %rcx
	movl	33764(%rcx), %edx
	cmpl	$1, %edx
	je	.Lhrdbfw_2625
	cmpl	$2, %edx
	je	.Lhrdbfw_2626
	cmpl	$3, %edx
	je	.Lhrdbfw_2627
	cmpl	$4, %edx
	jne	.Lhrdbfw_2570
	leaq	.Lhrdbfw_C107(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2566:
	imulq	$33848, %r8, %rdx
	addq	%rdi, %rdx
	movl	33232(%rdx), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_2591
	cmpq	%rbx, 33496(%rdx)
	je	.Lhrdbfw_2592
.Lhrdbfw_2591:
	xorl	%r12d, %r12d
	jmp	.Lhrdbfw_2570
.Lhrdbfw_2592:
	movq	%rbx, %r11
	xorl	%r12d, %r12d
	jmp	.Lhrdbfw_2571
.Lhrdbfw_2625:
	movl	$1, 33228(%rcx)
	call	hrdbfw_app_top
	jmp	.Lhrdbfw_2576
.Lhrdbfw_2618:
	leaq	.Lhrdbfw_C104(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2626:
	leaq	.Lhrdbfw_C105(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2622:
	imulq	$33848, %r8, %rdx
	cmpl	$0, 33232(%rdi,%rdx)
	je	.Lhrdbfw_2595
	leaq	.Lhrdbfw_C101(%rip), %rcx
	cmpl	$3, %eax
	je	.Lhrdbfw_2584
.Lhrdbfw_2595:
	leaq	.Lhrdbfw_C102(%rip), %rcx
.Lhrdbfw_2584:
	call	hrdbf_app_fail
.Lhrdbfw_2620:
	leaq	.Lhrdbfw_C108(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2615:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2627:
	leaq	.Lhrdbfw_C106(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2616:
	leaq	.Lhrdbfw_C103(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2621:
	leaq	.Lhrdbfw_C109(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_order_clear
hrdbfw_app_order_clear:
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	cmpb	$0, 40(%rbx,%rax)
	je	.Lhrdbfw_2633
	leaq	33504(%rbx,%rax), %rdx
	leaq	33136(%rbx,%rax), %rcx
	call	hrntx_file_flush
	testl	%eax, %eax
	jne	.Lhrdbfw_2634
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	leaq	33136(%rbx,%rax), %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_2635
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	addq	%rax, %rbx
	movl	$0, 33228(%rbx)
	movq	$0, 33216(%rbx)
	movb	$0, 33504(%rbx)
	addq	$32, %rsp
	popq	%rbx
	ret
.Lhrdbfw_2633:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2635:
	leaq	.Lhrdbfw_C87(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2634:
	leaq	.Lhrdbfw_C94(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_app_set_found
hrdbf_app_set_found:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33848, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2641
	xorl	%edx, %edx
	testq	%rcx, %rcx
	setne	%dl
	movl	%edx, 33224(%rax)
	ret
.Lhrdbfw_2641:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_found
hrdbfw_app_found:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33848, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2647
	movl	33224(%rax), %eax
	ret
.Lhrdbfw_2647:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C110:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,115,101,101,107,32,114,101,113,117,105,114,101,115,32,97,110,32,111,112,101,110,32,105,110,100,101,120,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_seek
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
	je	.Lhrdbfw_2655
	cmpq	$0, 33136(%rbx)
	je	.Lhrdbfw_2650
	movl	33228(%rbx), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_2650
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
	movq	%rax, 33216(%rbx)
	movl	%r10d, 33224(%rbx)
	call	hrdbf_app_order_sync
	movl	33232(%rbx), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.Lhrdbfw_2652
	movl	33160(%rbx), %eax
	testl	%eax, %eax
	sete	%al
.Lhrdbfw_2652:
	imulq	$33848, %rsi, %rdx
	movb	%al, 38(%rdi,%rdx)
	addq	$64, %rsp
	movslq	%r10d, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
.Lhrdbfw_2650:
	leaq	.Lhrdbfw_C110(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2655:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C111:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,115,101,101,107,32,101,120,112,101,99,116,115,32,97,32,99,104,97,114,97,99,116,101,114,32,107,101,121,32,118,97,108,117,101,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_seek_dyn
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
	imulq	$33848, %r11, %r10
	addq	%rsi, %r10
	cmpb	$0, 40(%r10)
	je	.Lhrdbfw_2701
	cmpq	$0, 33136(%r10)
	je	.Lhrdbfw_2658
	movl	33228(%r10), %ebx
	testl	%ebx, %ebx
	je	.Lhrdbfw_2658
	movq	%rcx, %rax
	movq	%rdx, %rcx
	movq	%r8, %rbx
	movzbl	%al, %edx
	leal	-2(%rdx), %r8d
	andl	$-3, %r8d
	je	.Lhrdbfw_2702
	testl	%edx, %edx
	je	.Lhrdbfw_2673
	cmpl	$9, %edx
	je	.Lhrdbfw_2673
	cmpl	$5, %edx
	je	.Lhrdbfw_2703
	cmpl	$12, %edx
	je	.Lhrdbfw_2704
	movl	33160(%r10), %eax
	movl	$0, 33224(%r10)
	movq	%rax, 33216(%r10)
	call	hrdbf_app_order_sync
	movl	33232(%r10), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	je	.Lhrdbfw_2705
.Lhrdbfw_2676:
	imulq	$33848, %r11, %r11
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
.Lhrdbfw_2702:
	testq	%rcx, %rcx
	je	.Lhrdbfw_2706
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
.Lhrdbfw_2704:
	movzbl	%ah, %eax
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rcx, %xmm0
	leal	-1(%rax), %edx
	testl	%eax, %eax
	je	.Lhrdbfw_2671
	movsd	.Lhrdbfw_C0(%rip), %xmm1
	testb	$1, %al
	jne	.Lhrdbfw_2694
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_2672:
	divsd	%xmm1, %xmm0
	subl	$2, %edx
	divsd	%xmm1, %xmm0
	cmpl	$-1, %edx
	jne	.Lhrdbfw_2672
.Lhrdbfw_2671:
	comisd	.Lhrdbfw_C112(%rip), %xmm0
	movabs	$9223372036854775807, %rcx
	ja	.Lhrdbfw_2673
.Lhrdbfw_2700:
	movsd	.Lhrdbfw_C113(%rip), %xmm1
	addq	$1, %rcx
	comisd	%xmm0, %xmm1
	jbe	.Lhrdbfw_2707
.Lhrdbfw_2673:
	imulq	$33848, %r11, %r11
	leaq	48(%rsp), %rdi
	movq	%r9, 40(%rsp)
	movq	%rdi, %r8
	movzwl	33164(%rsi,%r11), %edx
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
.Lhrdbfw_2705:
	movl	33160(%r10), %eax
	testl	%eax, %eax
	sete	%al
	jmp	.Lhrdbfw_2676
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2703:
	testq	%rax, %rax
	js	.Lhrdbfw_2708
.Lhrdbfw_2666:
	movq	%rcx, %xmm0
	comisd	.Lhrdbfw_C112(%rip), %xmm0
	movabs	$9223372036854775807, %rcx
	ja	.Lhrdbfw_2673
	jmp	.Lhrdbfw_2700
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2694:
	divsd	%xmm1, %xmm0
	subl	$1, %edx
	jnb	.Lhrdbfw_2672
	jmp	.Lhrdbfw_2671
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2707:
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbfw_2709
	addsd	.Lhrdbfw_C114(%rip), %xmm0
	cvttsd2siq	%xmm0, %rcx
	jmp	.Lhrdbfw_2673
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2708:
	movq	(%rcx), %rcx
	jmp	.Lhrdbfw_2666
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2709:
	subsd	.Lhrdbfw_C114(%rip), %xmm0
	cvttsd2siq	%xmm0, %rcx
	jmp	.Lhrdbfw_2673
.Lhrdbfw_2658:
	leaq	.Lhrdbfw_C110(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2701:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2706:
	leaq	.Lhrdbfw_C111(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_recno
hrdbfw_app_recno:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33848, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2715
	movq	24(%rax), %rax
	ret
.Lhrdbfw_2715:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_lastrec
hrdbfw_app_lastrec:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33848, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2721
	movl	16(%rax), %eax
	ret
.Lhrdbfw_2721:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_fcount
hrdbfw_app_fcount:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33848, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2727
	movzwl	36(%rax), %eax
	ret
.Lhrdbfw_2727:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_goto
hrdbfw_app_goto:
	movl	hrdbf_wa_cur(%rip), %r8d
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33848, %r8, %rdx
	addq	%rax, %rdx
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_2737
	movl	$0, 33224(%rdx)
	movl	16(%rdx), %r9d
	testq	%rcx, %rcx
	jle	.Lhrdbfw_2730
	xorl	%edx, %edx
	cmpq	%rcx, %r9
	jb	.Lhrdbfw_2730
.Lhrdbfw_2731:
	imulq	$33848, %r8, %r8
	addq	%r8, %rax
	cmpq	$0, 33136(%rax)
	movq	%rcx, 24(%rax)
	movb	%dl, 39(%rax)
	movb	%dl, 38(%rax)
	je	.Lhrdbfw_2728
	movl	33228(%rax), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_2738
.Lhrdbfw_2728:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2730:
	leaq	1(%r9), %rcx
	movl	$1, %edx
	jmp	.Lhrdbfw_2731
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2738:
	jmp	hrdbf_app_cursor_replant
.Lhrdbfw_2737:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_ordselect
hrdbfw_app_ordselect:
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %r8
	imulq	$33848, %rdx, %rax
	addq	%r8, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2749
	testq	%rcx, %rcx
	jle	.Lhrdbfw_2741
	cmpq	$0, 33136(%rax)
	je	.Lhrdbfw_2750
	cmpq	$1, %rcx
	je	.Lhrdbfw_2745
.Lhrdbfw_2741:
	imulq	$33848, %rdx, %rdx
	movl	$0, 33228(%r8,%rdx)
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2745:
	movl	$1, 33228(%rax)
	movq	24(%rax), %rcx
	addq	$40, %rsp
	jmp	hrdbf_app_cursor_replant
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2750:
	movl	33764(%rax), %eax
	cmpl	$2, %eax
	je	.Lhrdbfw_2751
	cmpl	$3, %eax
	je	.Lhrdbfw_2752
	cmpl	$4, %eax
	jne	.Lhrdbfw_2741
	leaq	.Lhrdbfw_C107(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2749:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2752:
	leaq	.Lhrdbfw_C106(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2751:
	leaq	.Lhrdbfw_C105(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_bof
hrdbfw_app_bof:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33848, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2758
	movzbl	38(%rax), %eax
	ret
.Lhrdbfw_2758:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_eof
hrdbfw_app_eof:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33848, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2764
	movzbl	39(%rax), %eax
	ret
.Lhrdbfw_2764:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_deleted
hrdbfw_app_deleted:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33848, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2772
	movq	24(%rax), %rdx
	movl	16(%rax), %r8d
	xorl	%ecx, %ecx
	cmpq	%rdx, %r8
	jb	.Lhrdbfw_2765
	movzwl	34(%rax), %ecx
	subq	$1, %rdx
	imulq	%rcx, %rdx
	movzwl	32(%rax), %ecx
	addq	(%rax), %rdx
	cmpb	$42, (%rdx,%rcx)
	sete	%cl
	movzbl	%cl, %ecx
.Lhrdbfw_2765:
	movq	%rcx, %rax
	ret
.Lhrdbfw_2772:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_get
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
	imulq	$33848, %rax, %rax
	leaq	(%rdx,%rax), %rcx
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_2776
	movzwl	36(%rcx), %ebp
	testw	%bp, %bp
	je	.Lhrdbfw_2778
	movq	%r9, %r12
	leaq	42(%rdx,%rax), %r10
	xorl	%edi, %edi
	.p2align 4
	.p2align 3
.Lhrdbfw_2788:
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2779:
	cmpb	$0, (%r10,%rax)
	je	.Lhrdbfw_2798
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbfw_2779
	cmpq	$11, %r8
	je	.Lhrdbfw_2797
.Lhrdbfw_2780:
	addl	$1, %edi
	addq	$16, %r10
	cmpl	%ebp, %edi
	jne	.Lhrdbfw_2788
.Lhrdbfw_2778:
	movq	%r8, %rdx
	movq	%rbx, %rcx
	call	hrdbfw_app_field_missing
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2798:
	cmpq	%rax, %r8
	jne	.Lhrdbfw_2780
	testq	%r8, %r8
	je	.Lhrdbfw_2783
.Lhrdbfw_2797:
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_2787
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2799:
	addq	$1, %rcx
	cmpq	%rcx, %r8
	je	.Lhrdbfw_2783
.Lhrdbfw_2787:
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
	je	.Lhrdbfw_2799
	cmpq	%rcx, %r8
	jne	.Lhrdbfw_2780
.Lhrdbfw_2783:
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
.Lhrdbfw_2776:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C115:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,114,101,113,117,105,114,101,115,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,10,0
	.align 8
.Lhrdbfw_C116:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,111,114,100,105,110,97,108,32,111,117,116,115,105,100,101,32,116,104,101,32,111,112,101,110,32,97,114,101,97,10,0
	.align 8
.Lhrdbfw_C117:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,116,121,112,101,32,109,105,115,109,97,116,99,104,10,0
	.align 8
.Lhrdbfw_C118:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,101,110,99,111,100,105,110,103,32,114,101,106,101,99,116,101,100,10,0
	.align 8
.Lhrdbfw_C119:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_fieldput
hrdbfw_app_fieldput:
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	leaq	hrdbf_wa_tab(%rip), %rdi
	pushq	%rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$33848, %rbp, %r12
	leaq	(%rdi,%r12), %rbx
	cmpb	$0, 40(%rbx)
	je	.Lhrdbfw_2888
	movl	32960(%rbx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2889
	movq	%rcx, %rsi
	testq	%rcx, %rcx
	jle	.Lhrdbfw_2803
	movzwl	36(%rbx), %eax
	cmpq	%rcx, %rax
	jl	.Lhrdbfw_2803
	leaq	1(%rcx), %rax
	movq	24(%rbx), %r11
	movzwl	34(%rbx), %r13d
	leaq	-1(%rcx), %r9
	salq	$4, %rax
	leaq	10(%r12,%rax), %r10
	leaq	-1(%r11), %rcx
	addq	%r12, %rax
	imulq	%r13, %rcx
	addq	%rdi, %rax
	movzwl	32(%rbx), %r13d
	addq	%rdi, %r10
	movzbl	21(%rax), %r12d
	addq	%r13, %rcx
	movzbl	%dl, %r13d
	addq	32944(%rbx), %rcx
	cmpb	$76, %r12b
	je	.Lhrdbfw_2805
	ja	.Lhrdbfw_2806
	cmpb	$67, %r12b
	je	.Lhrdbfw_2807
	cmpb	$68, %r12b
	jne	.Lhrdbfw_2809
	cmpl	$11, %r13d
	je	.Lhrdbfw_2890
	cmpl	$1, %r13d
	jne	.Lhrdbfw_2809
	imulq	$33848, %rbp, %rdx
	leaq	2(%r9), %rax
	salq	$4, %rax
	addq	%rdx, %rax
	addq	%rdi, %rax
	movzbl	22(%rax), %r8d
	movzwl	24(%rax), %edx
	testl	%r8d, %r8d
	je	.Lhrdbfw_2818
	leaq	(%rcx,%rdx), %rax
	leaq	1(%rcx,%rdx), %rdx
	leal	-1(%r8), %ecx
	addq	%rcx, %rdx
	movq	%rdx, %rcx
	subq	%rax, %rcx
	andl	$1, %ecx
	je	.Lhrdbfw_2831
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	je	.Lhrdbfw_2814
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_2831:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_2831
	.p2align 4
	.p2align 3
.Lhrdbfw_2814:
	imulq	$33848, %rbp, %rbp
	movq	24(%rdi,%rbp), %r11
	jmp	.Lhrdbfw_2818
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2806:
	cmpb	$78, %r12b
	jne	.Lhrdbfw_2809
	cmpl	$12, %r13d
	je	.Lhrdbfw_2891
	testl	%r13d, %r13d
	je	.Lhrdbfw_2840
	cmpl	$9, %r13d
	je	.Lhrdbfw_2840
	cmpl	$5, %r13d
	je	.Lhrdbfw_2892
	cmpl	$1, %r13d
	jne	.Lhrdbfw_2809
	imulq	$33848, %rbp, %rdx
	leaq	2(%r9), %rax
	salq	$4, %rax
	addq	%rdx, %rax
	addq	%rdi, %rax
	movzbl	22(%rax), %r8d
	movzwl	24(%rax), %edx
	testl	%r8d, %r8d
	je	.Lhrdbfw_2818
	leaq	(%rcx,%rdx), %rax
	leaq	1(%rcx,%rdx), %rdx
	leal	-1(%r8), %ecx
	addq	%rcx, %rdx
	movq	%rdx, %rcx
	subq	%rax, %rcx
	andl	$1, %ecx
	je	.Lhrdbfw_2829
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	je	.Lhrdbfw_2814
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2829:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rdx, %rax
	je	.Lhrdbfw_2814
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_2829
	jmp	.Lhrdbfw_2814
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2805:
	cmpl	$3, %r13d
	je	.Lhrdbfw_2893
	cmpl	$1, %r13d
	jne	.Lhrdbfw_2809
	movzbl	22(%rax), %r8d
	movzwl	24(%rax), %edx
	testl	%r8d, %r8d
	je	.Lhrdbfw_2818
	leaq	(%rcx,%rdx), %rax
	leaq	1(%rcx,%rdx), %rdx
	leal	-1(%r8), %ecx
	addq	%rcx, %rdx
	movq	%rdx, %rcx
	subq	%rax, %rcx
	andl	$1, %ecx
	je	.Lhrdbfw_2834
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	je	.Lhrdbfw_2814
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_2834:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_2834
	jmp	.Lhrdbfw_2814
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2807:
	leal	-2(%r13), %edx
	andl	$-3, %edx
	je	.Lhrdbfw_2894
	cmpl	$1, %r13d
	jne	.Lhrdbfw_2809
	movzbl	22(%rax), %r8d
	movzwl	24(%rax), %edx
	testl	%r8d, %r8d
	je	.Lhrdbfw_2818
	leaq	(%rcx,%rdx), %rax
	leaq	1(%rcx,%rdx), %rdx
	leal	-1(%r8), %ecx
	addq	%rcx, %rdx
	movq	%rdx, %rcx
	subq	%rax, %rcx
	andl	$1, %ecx
	je	.Lhrdbfw_2819
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	je	.Lhrdbfw_2814
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_2819:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_2819
	jmp	.Lhrdbfw_2814
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2893:
	cmpq	$1, %r8
	movzwl	24(%rax), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rcx,%rdx)
	movq	24(%rbx), %r11
	.p2align 4
	.p2align 3
.Lhrdbfw_2818:
	movq	%r11, %rdx
	movq	%rbx, %rcx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.Lhrdbfw_2895
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	addq	%rdi, %rax
	cmpq	$0, 33136(%rax)
	je	.Lhrdbfw_2800
	movzwl	33166(%rax), %eax
	addq	$1, %rax
	cmpq	%rsi, %rax
	je	.Lhrdbfw_2896
.Lhrdbfw_2800:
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
.Lhrdbfw_2894:
	movzwl	24(%rax), %edx
	addq	%rdx, %rcx
	movzbl	22(%rax), %edx
	movq	-8(%r8), %rax
	cmpq	%rax, %rdx
	cmovbe	%rdx, %rax
	testq	%rax, %rax
	je	.Lhrdbfw_2812
	movq	%rcx, %r10
	leaq	(%r8,%rax), %r11
	subq	%r8, %r10
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2813:
	movzbl	(%r8), %edx
	movb	%dl, (%r10,%r8)
	addq	$1, %r8
	cmpq	%r11, %r8
	jne	.Lhrdbfw_2813
	imulq	$33848, %rbp, %r8
	leaq	2(%r9), %rdx
	salq	$4, %rdx
	addq	%r8, %rdx
	movzbl	22(%rdi,%rdx), %edx
.Lhrdbfw_2812:
	cmpq	%rdx, %rax
	jnb	.Lhrdbfw_2814
	imulq	$33848, %rbp, %r8
	leaq	2(%r9), %rdx
	salq	$4, %rdx
	addq	%r8, %rdx
	addq	%rdi, %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2815:
	movb	$32, (%rcx,%rax)
	movzbl	22(%rdx), %r8d
	addq	$1, %rax
	cmpq	%r8, %rax
	jb	.Lhrdbfw_2815
	jmp	.Lhrdbfw_2814
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2891:
	movzbl	%dh, %eax
	movq	%r10, %rdx
	movl	%eax, %r9d
	call	hrdbf_write_number_scaled.part.0
.Lhrdbfw_2822:
	cmpl	$3, %eax
	je	.Lhrdbfw_2809
	testl	%eax, %eax
	je	.Lhrdbfw_2814
	leaq	.Lhrdbfw_C118(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2890:
	movq	%r10, %rdx
	call	hrdbf_write_date
	jmp	.Lhrdbfw_2822
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2896:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	jmp	hrdbf_app_rebuild_index
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2840:
	xorl	%r9d, %r9d
	movq	%r10, %rdx
	call	hrdbf_write_number_scaled.part.0
	jmp	.Lhrdbfw_2822
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2892:
	testq	%rdx, %rdx
	jns	.Lhrdbfw_2826
	movq	(%r8), %r8
.Lhrdbfw_2826:
	movq	%r8, %xmm2
	movq	%r10, %rdx
	call	hrdbf_write_number_double.part.0
	jmp	.Lhrdbfw_2822
.Lhrdbfw_2809:
	leaq	.Lhrdbfw_C117(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2803:
	leaq	.Lhrdbfw_C116(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2895:
	leaq	.Lhrdbfw_C119(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2888:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2889:
	leaq	.Lhrdbfw_C115(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C120:

.byte 104,98,99,58,32,68,66,70,32,100,101,108,101,116,101,47,114,101,99,97,108,108,32,114,101,113,117,105,114,101,115,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,10,0
	.align 8
.Lhrdbfw_C121:

.byte 104,98,99,58,32,68,66,70,32,100,101,108,101,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_delete
hrdbfw_app_delete:
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rcx
	imulq	$33848, %rax, %rax
	addq	%rax, %rcx
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_2905
	movl	32960(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2906
	movq	24(%rcx), %rax
	movl	16(%rcx), %edx
	cmpq	%rax, %rdx
	jnb	.Lhrdbfw_2907
.Lhrdbfw_2897:
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2907:
	movzwl	34(%rcx), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rcx), %edx
	addq	32944(%rcx), %rax
	movb	$42, (%rax,%rdx)
	movq	24(%rcx), %rdx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	je	.Lhrdbfw_2897
	leaq	.Lhrdbfw_C121(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2906:
	leaq	.Lhrdbfw_C120(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2905:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C122:

.byte 104,98,99,58,32,68,66,70,32,114,101,99,97,108,108,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_recall
hrdbfw_app_recall:
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rcx
	imulq	$33848, %rax, %rax
	addq	%rax, %rcx
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_2916
	movl	32960(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2917
	movq	24(%rcx), %rax
	movl	16(%rcx), %edx
	cmpq	%rax, %rdx
	jnb	.Lhrdbfw_2918
.Lhrdbfw_2908:
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2918:
	movzwl	34(%rcx), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rcx), %edx
	addq	32944(%rcx), %rax
	movb	$32, (%rax,%rdx)
	movq	24(%rcx), %rdx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	je	.Lhrdbfw_2908
	leaq	.Lhrdbfw_C122(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2917:
	leaq	.Lhrdbfw_C120(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2916:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_commit
hrdbfw_app_commit:
	ret
	.p2align 4
	.globl	hrdbfw_app_set_name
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
	imulq	$33848, %rax, %rax
	leaq	(%rcx,%rax), %rdx
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_2943
	movl	32960(%rdx), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_2922
	movzwl	36(%rdx), %ebp
	testw	%bp, %bp
	je	.Lhrdbfw_2924
	movq	%r8, %rdi
	movq	%r9, %r12
	leaq	42(%rcx,%rax), %r10
	xorl	%r8d, %r8d
	.p2align 4
	.p2align 3
.Lhrdbfw_2934:
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2925:
	cmpb	$0, (%r10,%rax)
	je	.Lhrdbfw_2944
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbfw_2925
	cmpq	$11, %rbx
	je	.Lhrdbfw_2942
.Lhrdbfw_2926:
	addl	$1, %r8d
	addq	$16, %r10
	cmpl	%r8d, %ebp
	jne	.Lhrdbfw_2934
.Lhrdbfw_2924:
	movq	%rbx, %rdx
	movq	%rsi, %rcx
	call	hrdbfw_app_field_missing
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2944:
	cmpq	%rax, %rbx
	jne	.Lhrdbfw_2926
	testq	%rbx, %rbx
	je	.Lhrdbfw_2929
.Lhrdbfw_2942:
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_2933
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2945:
	addq	$1, %rcx
	cmpq	%rcx, %rbx
	je	.Lhrdbfw_2929
.Lhrdbfw_2933:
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
	je	.Lhrdbfw_2945
	cmpq	%rcx, %rbx
	jne	.Lhrdbfw_2926
.Lhrdbfw_2929:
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
.Lhrdbfw_2922:
	leaq	.Lhrdbfw_C115(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2943:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.Lhrdbfw_C123:

.byte 104,98,99,58,32,68,66,70,32,97,112,112,101,110,100,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_append
hrdbfw_app_append:
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$48, %rsp
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$33848, %rcx, %rcx
	addq	%rbx, %rcx
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_2952
	movl	32960(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2953
	cmpq	$0, 32968(%rcx)
	je	.Lhrdbfw_2950
	leaq	44(%rsp), %rdx
	call	hrdbf_file_append.part.0
	testl	%eax, %eax
	jne	.Lhrdbfw_2950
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
.Lhrdbfw_2950:
	leaq	.Lhrdbfw_C123(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2952:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2953:
	leaq	.Lhrdbfw_C115(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C124:

.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,114,101,110,100,101,114,32,114,101,106,101,99,116,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_render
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
	jne	.Lhrdbfw_2957
	movq	56(%rsp), %rax
	leave
	ret
.Lhrdbfw_2957:
	leaq	.Lhrdbfw_C124(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C125:

.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,99,97,110,110,111,116,32,101,110,116,101,114,32,73,54,52,32,111,112,101,114,97,116,105,111,110,10,0
	.align 8
.Lhrdbfw_C126:

.byte 104,98,99,58,32,68,66,70,32,100,101,99,105,109,97,108,32,110,117,109,101,114,105,99,32,99,97,110,110,111,116,32,101,110,116,101,114,32,73,54,52,32,111,112,101,114,97,116,105,111,110,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_integer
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
	jne	.Lhrdbfw_2963
	cmpl	$12, %esi
	je	.Lhrdbfw_2970
	testl	%esi, %esi
	je	.Lhrdbfw_2966
	cmpl	$9, %esi
	je	.Lhrdbfw_2966
.Lhrdbfw_2963:
	leaq	.Lhrdbfw_C125(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2970:
	testl	$65280, %r11d
	jne	.Lhrdbfw_2971
.Lhrdbfw_2966:
	leaq	-16(%rbp), %rsp
	movq	%rbx, %rax
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2971:
	leaq	.Lhrdbfw_C126(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C127:

.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,99,111,109,112,97,114,105,115,111,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_equal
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
	jne	.Lhrdbfw_2975
	movslq	76(%rsp), %rax
	leave
	ret
.Lhrdbfw_2975:
	leaq	.Lhrdbfw_C127(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C128:

.byte 104,98,99,58,32,68,66,70,32,105,110,118,97,108,105,100,32,68,97,116,101,32,99,111,109,112,97,114,105,115,111,110,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_compare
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
	jne	.Lhrdbfw_2977
	cmpb	$11, %r8b
	je	.Lhrdbfw_2984
.Lhrdbfw_2977:
	movq	%r11, 32(%rsp)
	leaq	32(%rsp), %rdx
	leaq	48(%rsp), %rcx
	movq	%rbx, 40(%rsp)
	leaq	72(%rsp), %r8
	call	hrv_compare
	testl	%eax, %eax
	jne	.Lhrdbfw_2985
	movq	72(%rsp), %rax
.Lhrdbfw_2976:
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2984:
	leaq	48(%rsp), %rdi
	movq	%rdi, %rcx
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_2979
	movq	%r11, 48(%rsp)
	movq	%rdi, %rcx
	movq	%rbx, 56(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_2979
	movq	$-1, %rax
	cmpq	%rbx, %rsi
	jb	.Lhrdbfw_2976
	xorl	%eax, %eax
	cmpq	%rsi, %rbx
	setb	%al
	jmp	.Lhrdbfw_2976
.Lhrdbfw_2985:
	leaq	.Lhrdbfw_C127(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2979:
	leaq	.Lhrdbfw_C128(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C129:

.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,69,109,112,116,121,32,114,101,106,101,99,116,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_empty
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
	jne	.Lhrdbfw_2987
	movq	-8(%rdx), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbfw_2997
	movabs	$-4294977025, %rcx
	addq	%r11, %rdx
	jmp	.Lhrdbfw_2989
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3007:
	btq	%rax, %rcx
	jc	.Lhrdbfw_3001
	addq	$1, %r11
	cmpq	%r11, %rdx
	je	.Lhrdbfw_2997
.Lhrdbfw_2989:
	movzbl	(%r11), %eax
	cmpb	$32, %al
	jbe	.Lhrdbfw_3007
.Lhrdbfw_3001:
	xorl	%eax, %eax
.Lhrdbfw_2986:
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2987:
	cmpl	$8, %ebx
	je	.Lhrdbfw_3008
	cmpl	$5, %ebx
	je	.Lhrdbfw_3009
	cmpl	$7, %ebx
	je	.Lhrdbfw_3001
	movq	%rcx, 32(%rsp)
	leaq	32(%rsp), %rcx
	movq	%rdx, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_2994
	cmpl	$12, %ebx
	ja	.Lhrdbfw_2994
	movl	$1, %eax
	movl	%ebx, %ecx
	salq	%cl, %rax
	testl	$6665, %eax
	jne	.Lhrdbfw_2995
	movl	$1, %eax
	cmpl	$1, %ebx
	je	.Lhrdbfw_2986
.Lhrdbfw_2994:
	leaq	.Lhrdbfw_C129(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2997:
	movq	-8(%rbp), %rbx
	movl	$1, %eax
	leave
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3008:
	movl	$1, %eax
	testq	%rdx, %rdx
	je	.Lhrdbfw_2986
	xorl	%eax, %eax
	cmpq	$0, -8(%rdx)
	sete	%al
	jmp	.Lhrdbfw_2986
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3009:
	testq	%rcx, %rcx
	js	.Lhrdbfw_3010
.Lhrdbfw_2993:
	movq	%r11, %xmm1
	pxor	%xmm0, %xmm0
	xorl	%eax, %eax
	movl	$0, %edx
	ucomisd	%xmm0, %xmm1
	setnp	%al
	cmovne	%rdx, %rax
	jmp	.Lhrdbfw_2986
.Lhrdbfw_2995:
	xorl	%eax, %eax
	testq	%r11, %r11
	sete	%al
	jmp	.Lhrdbfw_2986
.Lhrdbfw_3010:
	movq	(%rdx), %r11
	jmp	.Lhrdbfw_2993
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C130:

.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,100,105,118,105,115,105,111,110,32,98,121,32,122,101,114,111,10,0
	.align 8
.Lhrdbfw_C131:

.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,111,110,32,97,32,78,73,76,32,111,114,32,110,111,110,45,110,117,109,101,114,105,99,32,111,112,101,114,97,110,100,10,0
.Lhrdbfw_C132:

.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,114,101,106,101,99,116,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_arith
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
	je	.Lhrdbfw_3016
	cmpl	$1, %eax
	je	.Lhrdbfw_3017
	testl	%eax, %eax
	jne	.Lhrdbfw_3018
	movdqa	64(%rsp), %xmm0
	movq	%rbx, %rax
	movups	%xmm0, (%rbx)
	movq	-8(%rbp), %rbx
	leave
	ret
.Lhrdbfw_3016:
	leaq	.Lhrdbfw_C130(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3018:
	leaq	.Lhrdbfw_C132(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3017:
	leaq	.Lhrdbfw_C131(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C133:

.byte 104,98,99,58,32,68,66,70,45,97,99,116,105,118,101,32,100,121,110,97,109,105,99,32,115,99,97,108,97,114,32,99,111,110,115,117,109,101,114,32,105,115,32,111,117,116,115,105,100,101,32,116,104,101,32,97,100,109,105,116,116,101,100,32,115,117,98,115,101,116,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_unsupported
hrdbfw_app_unsupported:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C133(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
hrdbfw_local_CSWTCH.562:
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
hrdbfw_local_days.0:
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
hrdbfw_local_days.1:

.byte 31,28,31,30,31,30,31,31,30,31,30,31
	.align 32
hrdbf_app_pre_field:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,110,111,116,32,102,111,117,110,100,32,105,110,32,116,104,101,32,111,112,101,110,32,97,114,101,97,58,32,0
.bss
.balign 4
hrdbf_app_stage_set:
.zero 4
.text

.bss
.balign 8
hrdbf_app_stage_len:
.zero 8
.text

.bss
.balign 32
hrdbf_app_stage:
.zero 64
.text

.bss
.balign 4
hrdbf_wa_cur:
.zero 4
.text

.bss
.balign 32
hrdbf_wa_tab:
.zero 270784
.text

.bss
.balign 4
hrdbfw_local_fsink_len:
.zero 4
.text

.bss
.balign 32
hrdbfw_local_fsink:
.zero 160
.text

.bss
.balign 32
hrdbf_open_tmp:
.zero 32944
.text
	.align 8
.Lhrdbfw_C0:
	.long	0
	.long	1076101120
	.align 8
.Lhrdbfw_C112:
	.long	-798530048
	.long	1138748221
	.align 8
.Lhrdbfw_C113:
	.long	-798530048
	.long	-1008735427
	.align 8
.Lhrdbfw_C114:
	.long	0
	.long	1071644672

.text

hrdbf_app_close:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_close
    leave
    ret

hrdbf_app_open:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %r8, 32(%rsp)
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_open
    leave
    ret

hrdbf_app_top:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_top
    leave
    ret

hrdbf_app_bottom:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_bottom
    leave
    ret

hrdbf_app_skip:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdi, %rcx
    call hrdbfw_app_skip
    leave
    ret

hrdbf_app_order_add:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_order_add
    leave
    ret

hrdbf_app_order_clear:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_order_clear
    leave
    ret

hrdbf_app_found:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_found
    leave
    ret

hrdbf_app_seek:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_seek
    leave
    ret

hrdbf_app_seek_dyn:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_seek_dyn
    leave
    ret

hrdbf_app_recno:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_recno
    leave
    ret

hrdbf_app_lastrec:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_lastrec
    leave
    ret

hrdbf_app_fcount:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_fcount
    leave
    ret

hrdbf_app_goto:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdi, %rcx
    call hrdbfw_app_goto
    leave
    ret

hrdbf_app_ordselect:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdi, %rcx
    call hrdbfw_app_ordselect
    leave
    ret

hrdbf_app_bof:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_bof
    leave
    ret

hrdbf_app_eof:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_eof
    leave
    ret

hrdbf_app_deleted:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_deleted
    leave
    ret

hrdbf_app_fieldput:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_fieldput
    leave
    ret

hrdbf_app_append:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_append
    leave
    ret

hrdbf_app_delete:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_delete
    leave
    ret

hrdbf_app_recall:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_recall
    leave
    ret

hrdbf_app_commit:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_commit
    leave
    ret

hrdbf_app_render:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_render
    leave
    ret

hrdbf_app_integer:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_integer
    leave
    ret

hrdbf_app_equal:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_equal
    leave
    ret

hrdbf_app_compare:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rcx, %r9
    mov %rdx, %r8
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_compare
    leave
    ret

hrdbf_app_empty:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_empty
    leave
    ret

hrdbf_app_unsupported:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_unsupported
    leave
    ret

hrdbf_app_alias_stage:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_alias_stage
    leave
    ret

hrdbf_app_close_all:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_close_all
    leave
    ret

hrdbf_app_get:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    mov %rsi, 48(%rsp)
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r8
    call hrdbfw_app_get
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_get_name:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    mov %rdx, 48(%rsp)
    mov %rsi, %r8
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r9
    call hrdbfw_app_get_name
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_arith:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    mov %rcx, 32(%rsp)
    mov %r8, 40(%rsp)
    mov %rdx, %r9
    mov %rsi, %r8
    mov %rdi, %rdx
    lea 48(%rsp), %rcx
    call hrdbfw_app_arith
    mov 48(%rsp), %rax
    mov 56(%rsp), %rdx
    leave
    ret
hrdbfw_copy_callback:
    push %rbp
    mov %rsp, %rbp
    push %rdi
    push %rsi
    sub $192, %rsp
    movdqu %xmm6, 32(%rsp)
    movdqu %xmm7, 48(%rsp)
    movdqu %xmm8, 64(%rsp)
    movdqu %xmm9, 80(%rsp)
    movdqu %xmm10, 96(%rsp)
    movdqu %xmm11, 112(%rsp)
    movdqu %xmm12, 128(%rsp)
    movdqu %xmm13, 144(%rsp)
    movdqu %xmm14, 160(%rsp)
    movdqu %xmm15, 176(%rsp)
    mov %rcx, %rdi
    mov %rdx, %rsi
    call hbc_strcpy
    movdqu 32(%rsp), %xmm6
    movdqu 48(%rsp), %xmm7
    movdqu 64(%rsp), %xmm8
    movdqu 80(%rsp), %xmm9
    movdqu 96(%rsp), %xmm10
    movdqu 112(%rsp), %xmm11
    movdqu 128(%rsp), %xmm12
    movdqu 144(%rsp), %xmm13
    movdqu 160(%rsp), %xmm14
    movdqu 176(%rsp), %xmm15
    add $192, %rsp
    pop %rsi
    pop %rdi
    pop %rbp
    ret
