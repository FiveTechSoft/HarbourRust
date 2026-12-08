	.text
	.p2align 4
hrdbfw_local_dset:
	leaq	32800(%rcx), %rax
	addq	$32959, %rcx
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
	leaq	32800(%rcx), %rax
	addq	$32959, %rcx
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
	movzwl	78(%rcx,%r11), %r10d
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
	movzbl	64(%r12,%r10), %ecx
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
	cmpb	$0, 64(%r10,%r11)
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
	cmpb	$67, 75(%rcx)
	jne	.Lhrdbfw_166
	movzbl	76(%rcx), %ecx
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
	movzwl	78(%rcx,%rdx), %ecx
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
	imulq	$33880, %rcx, %rdx
	addq	%rax, %rdx
	movq	33248(%rdx), %r8
	movl	33192(%rdx), %r9d
	cmpq	%r9, %r8
	jnb	.Lhrdbfw_380
	movq	33184(%rdx), %rdx
	movl	(%rdx,%r8,8), %edx
.Lhrdbfw_381:
	imulq	$33880, %rcx, %rcx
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
	imulq	$33880, %r10, %rax
	addq	%r11, %rax
	movl	33192(%rax), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_413
	movq	33184(%rax), %r9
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
	imulq	$33880, %r10, %r10
	movq	%rax, 33248(%r11,%r10)
	ret
.Lhrdbfw_413:
	xorl	%r8d, %r8d
.Lhrdbfw_410:
	imulq	$33880, %r10, %r10
	movq	%r8, %rax
	movq	%rax, 33248(%r11,%r10)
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
	movq	33000(%rcx), %rcx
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
	movq	33000(%rdi), %rcx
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
	movzbl	64(%r15,%rdx), %r9d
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
	cmpb	$67, 75(%r8)
	jne	.Lhrdbfw_466
	movzbl	76(%r8), %eax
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
	cmpb	$0, 64(%r15,%rax)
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
	leaq	hrdbf_wa_tab+33168(%rip), %rbx
	leaq	271040(%rbx), %rsi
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
	je	.Lhrdbfw_689
	movq	$0, -168(%rbx)
	call	*%rbp
.Lhrdbfw_689:
	movq	-208(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_691
	xorl	%edx, %edx
	movl	$32768, %r8d
	call	*%rdi
	testl	%eax, %eax
	je	.Lhrdbfw_691
	movq	$0, -208(%rbx)
	movq	$0, -200(%rbx)
.Lhrdbfw_691:
	addq	$33880, %rbx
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
	leaq	32959(%r9), %r8
	leaq	32800(%r9), %rbx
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
	leaq	32959(%rcx), %r10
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
	leaq	32800(%rcx), %rax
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
	cmpq	$0, 32968(%rbx)
	je	.Lhrdbfw_760
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_757:
	movq	32960(%rbx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%r14,%rax)
	leal	1(%rdx), %eax
	movq	%rax, %rdx
	cmpq	32968(%rbx), %rax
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
	movq	32960(%rbx), %rcx
	leaq VirtualFree(%rip), %rsi
	movl	$32768, %r8d
	call	*%rsi
	testl	%eax, %eax
	je	.Lhrdbfw_761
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
	leaq	32959(%rcx), %r8
	shrl	$4, %eax
	subq	$16, %rsp
	movzbl	(%rbx,%rax), %r9d
	leaq	32800(%rcx), %rax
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
	movb	$0, 32800(%rcx)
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
	movq	$0, 48(%rcx)
	movq	$0, 56(%rcx)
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
	movq	$0, 32(%r8)
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_1118
	testl	%edx, %edx
	je	.Lhrdbfw_1119
	movzwl	36(%rcx), %eax
	cmpl	%edx, %eax
	jb	.Lhrdbfw_1119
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
	jb	.Lhrdbfw_1119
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
	je	.Lhrdbfw_1121
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	cmpb	$78, %r10b
	je	.Lhrdbfw_1122
	cmpb	$77, %r10b
	je	.Lhrdbfw_1123
	cmpb	$68, %r10b
	je	.Lhrdbfw_1124
	movzbl	(%rax), %eax
	leal	-84(%rax), %edx
	cmpb	$37, %dl
	ja	.Lhrdbfw_1061
	movabs	$141733920801, %rcx
	btq	%rdx, %rcx
	jnc	.Lhrdbfw_1062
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
.Lhrdbfw_1121:
	movq	%rax, 8(%r8)
	.p2align 4
	.p2align 3
.Lhrdbfw_1119:
	xorl	%eax, %eax
.Lhrdbfw_1118:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1062:
	andl	$-41, %eax
	cmpb	$70, %al
	je	.Lhrdbfw_1028
	.p2align 4
	.p2align 3
.Lhrdbfw_1085:
	movl	$5, %eax
	jmp	.Lhrdbfw_1025
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1061:
	movl	%eax, %edx
	andl	$-41, %edx
	cmpb	$70, %dl
	je	.Lhrdbfw_1028
	movzbl	%al, %edx
	cmpb	$63, %al
	je	.Lhrdbfw_1028
	cmpl	$32, %edx
	je	.Lhrdbfw_1028
	jmp	.Lhrdbfw_1085
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1122:
	movzbl	76(%rdx), %edx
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
.Lhrdbfw_1065:
	movl	%r10d, %edx
.Lhrdbfw_1035:
	cmpl	%edx, %ecx
	jnb	.Lhrdbfw_1034
	leal	-1(%rdx), %r11d
	cmpb	$32, (%rax,%r11)
	movq	%r11, %r10
	je	.Lhrdbfw_1065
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
	jnb	.Lhrdbfw_1085
	movl	%ecx, %r11d
	subl	$1, %edx
	xorl	%edi, %edi
	xorl	%ebx, %ebx
	leaq	1(%rax,%r11), %rsi
	subl	%ecx, %edx
	leaq	(%rax,%r11), %r10
	movabs	$-3689348814741910323, %r13
	addq	%rdx, %rsi
	xorl	%r11d, %r11d
	xorl	%edx, %edx
	jmp	.Lhrdbfw_1042
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1126:
	testl	%ebx, %ebx
	jne	.Lhrdbfw_1041
	movl	$1, %ebx
.Lhrdbfw_1038:
	addq	$1, %r10
	cmpq	%rsi, %r10
	je	.Lhrdbfw_1125
.Lhrdbfw_1042:
	movzbl	(%r10), %eax
	movq	%rax, %rcx
	cmpb	$46, %al
	je	.Lhrdbfw_1126
.Lhrdbfw_1041:
	subl	$48, %eax
	cmpl	$9, %eax
	ja	.Lhrdbfw_1085
.Lhrdbfw_1127:
	movl	%eax, %r14d
	movq	%r12, %rdx
	subq	%r14, %rdx
	movq	%rdx, %rax
	mulq	%r13
	shrq	$3, %rdx
	cmpq	%r11, %rdx
	jb	.Lhrdbfw_1075
	leaq	(%r11,%r11,4), %rax
	leaq	-48(%rcx,%rax,2), %r11
	testl	%ebx, %ebx
	je	.Lhrdbfw_1072
	addq	$1, %r10
	addl	$1, %edi
	cmpq	%rsi, %r10
	je	.Lhrdbfw_1040
	movzbl	(%r10), %ecx
	movzbl	%cl, %eax
	subl	$48, %eax
	cmpl	$9, %eax
	jbe	.Lhrdbfw_1127
	jmp	.Lhrdbfw_1085
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1072:
	movl	$1, %edx
	jmp	.Lhrdbfw_1038
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1123:
	xorl	%r9d, %r9d
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1048:
	cmpb	$32, (%rax,%r9)
	jne	.Lhrdbfw_1128
	addq	$1, %r9
	cmpq	$10, %r9
	jne	.Lhrdbfw_1048
	jmp	.Lhrdbfw_1028
.Lhrdbfw_1128:
	leaq	1(%rax,%r9), %r11
	leaq	(%rax,%r9), %rdx
	movl	$9, %eax
	subl	%r9d, %eax
	xorl	%r9d, %r9d
	addq	%rax, %r11
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbfw_1050:
	movzbl	(%rdx), %eax
	leal	-48(%rax), %r10d
	cmpb	$9, %r10b
	ja	.Lhrdbfw_1085
	subl	$48, %eax
	leaq	(%r9,%r9,4), %r9
	addq	$1, %rdx
	cltq
	leaq	(%rax,%r9,2), %r9
	cmpq	%r11, %rdx
	jne	.Lhrdbfw_1050
	testq	%r9, %r9
	je	.Lhrdbfw_1028
	movq	56(%rcx), %rdx
	movq	%rdx, %rax
	shrq	$9, %rax
	cmpq	%r9, %rax
	jb	.Lhrdbfw_1028
	salq	$9, %r9
	cmpq	%rdx, %r9
	jnb	.Lhrdbfw_1028
	movq	48(%rcx), %rcx
	movq	%r9, %rax
	jmp	.Lhrdbfw_1053
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1055:
	addq	$1, %rax
	cmpq	%rdx, %rax
	jnb	.Lhrdbfw_1054
.Lhrdbfw_1053:
	cmpb	$26, (%rcx,%rax)
	jne	.Lhrdbfw_1055
.Lhrdbfw_1054:
	addq	%r9, %rcx
	subq	%r9, %rax
	movq	%rcx, 8(%r8)
	movq	%rax, 32(%r8)
	jmp	.Lhrdbfw_1028
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1124:
	leaq	8(%rax), %rcx
	movq	%rax, %rdx
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_1058:
	cmpb	$32, (%rdx)
	jne	.Lhrdbfw_1080
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.Lhrdbfw_1058
	jmp	.Lhrdbfw_1028
.Lhrdbfw_1080:
	xorl	%r9d, %r9d
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1057:
	movzbl	(%rax), %edx
	leal	-48(%rdx), %r10d
	cmpb	$9, %r10b
	ja	.Lhrdbfw_1085
	leal	(%r9,%r9,4), %r9d
	addq	$1, %rax
	leal	-48(%rdx,%r9,2), %r9d
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_1057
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
	je	.Lhrdbfw_1129
.Lhrdbfw_1059:
	movl	$5, %eax
	cmpl	%r11d, %ebx
	jb	.Lhrdbfw_1025
	movl	%r9d, 24(%r8)
	jmp	.Lhrdbfw_1028
.Lhrdbfw_1125:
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
	jmp	.Lhrdbfw_1130
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1132:
	leaq	(%r11,%r11,4), %r11
	leal	1(%rax), %edx
	addq	%r11, %r11
	cmpl	%eax, %r9d
	je	.Lhrdbfw_1131
	movl	%edx, %eax
.Lhrdbfw_1044:
	cmpq	%r11, %rcx
	jnb	.Lhrdbfw_1132
.Lhrdbfw_1075:
	movl	$4, %eax
	jmp	.Lhrdbfw_1025
.Lhrdbfw_1034:
	jne	.Lhrdbfw_1036
	jmp	.Lhrdbfw_1028
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1131:
	testl	%ebp, %ebp
	jne	.Lhrdbfw_1063
.Lhrdbfw_1046:
	movq	%r11, %rax
.Lhrdbfw_1047:
	movq	%rax, 16(%r8)
	jmp	.Lhrdbfw_1028
.Lhrdbfw_1129:
	movl	$3518437209, %eax
	movq	%r10, %rcx
	imulq	%rax, %rcx
	shrq	$45, %rcx
	testb	$3, %cl
	jne	.Lhrdbfw_1059
	movl	$100, %r10d
	movl	%ecx, %eax
	xorl	%edx, %edx
	divl	%r10d
	testl	%edx, %edx
	jne	.Lhrdbfw_1060
	movl	$400, %r10d
	movl	%ecx, %eax
	xorl	%edx, %edx
	divl	%r10d
	testl	%edx, %edx
	jne	.Lhrdbfw_1059
.Lhrdbfw_1060:
	addl	$1, %ebx
	jmp	.Lhrdbfw_1059
.Lhrdbfw_1130:
	testl	%ebp, %ebp
	je	.Lhrdbfw_1046
	movl	$1, %edx
	movq	%r11, %rax
	salq	$63, %rdx
	cmpq	%rdx, %r11
	je	.Lhrdbfw_1047
.Lhrdbfw_1063:
	movq	%r11, %rax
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
	.align 8
.Lhrdbfw_C25:

.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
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
	subq	$336, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33880, %rax, %rax
	addq	%rax, %rcx
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_1159
	testq	%rdx, %rdx
	jle	.Lhrdbfw_1135
	movzwl	36(%rcx), %eax
	cmpq	%rdx, %rax
	jge	.Lhrdbfw_1136
.Lhrdbfw_1135:
	movq	$1, (%rbx)
	movq	$0, 8(%rbx)
.Lhrdbfw_1133:
	leaq	-16(%rbp), %rsp
	movq	%rbx, %rax
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1136:
	movq	%r8, %rsi
	leaq	32(%rsp), %r8
	call	hrdbf_get
	movzbl	33(%rsp), %edx
	movq	40(%rsp), %rcx
	testl	%eax, %eax
	jne	.Lhrdbfw_1160
	movzbl	32(%rsp), %eax
	cmpb	$67, %al
	je	.Lhrdbfw_1161
	cmpb	$77, %al
	je	.Lhrdbfw_1162
	cmpb	$78, %al
	je	.Lhrdbfw_1163
	cmpb	$68, %al
	je	.Lhrdbfw_1164
	movzbl	60(%rsp), %eax
	movq	$3, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_1133
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1162:
	testq	%rcx, %rcx
	leaq	80(%rsp), %rax
	movb	$0, 80(%rsp)
	movq	64(%rsp), %rdx
	cmove	%rax, %rcx
	call	*%rsi
	testq	%rax, %rax
	je	.Lhrdbfw_1165
.Lhrdbfw_1147:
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
.Lhrdbfw_1161:
	movzbl	%dl, %r8d
	testq	%rcx, %rcx
	je	.Lhrdbfw_1166
.Lhrdbfw_1140:
	movq	%r8, %rdx
	call	*%rsi
	testq	%rax, %rax
	jne	.Lhrdbfw_1147
	leaq	.Lhrdbfw_C24(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1166:
	leaq	80(%rsp), %rcx
	movq	%rcx, %rax
	leaq	(%rcx,%r8), %r9
	testb	%dl, %dl
	je	.Lhrdbfw_1140
	testb	$1, %r9b
	je	.Lhrdbfw_1142
	leaq	81(%rsp), %rax
	movb	$32, (%rcx)
	cmpq	%rax, %r9
	je	.Lhrdbfw_1140
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_1142:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rax, %r9
	jne	.Lhrdbfw_1142
	jmp	.Lhrdbfw_1140
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1163:
	movzbl	34(%rsp), %eax
	salq	$16, %rdx
	salq	$8, %rax
	orq	%rdx, %rax
	orq	$12, %rax
	movq	%rax, (%rbx)
	movq	48(%rsp), %rax
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_1133
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1164:
	movl	56(%rsp), %eax
	movq	$11, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.Lhrdbfw_1133
.Lhrdbfw_1159:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_1160:
	leaq	.Lhrdbfw_C23(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_1165:
	leaq	.Lhrdbfw_C25(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_deleted
hrdbf_deleted:
	cmpb	$0, 40(%rcx)
	movl	$6, %eax
	je	.Lhrdbfw_1167
	movq	24(%rcx), %rax
	movl	16(%rcx), %r9d
	xorl	%r8d, %r8d
	cmpq	%rax, %r9
	jb	.Lhrdbfw_1169
	movzwl	34(%rcx), %r8d
	subq	$1, %rax
	imulq	%r8, %rax
	movzwl	32(%rcx), %r8d
	addq	(%rcx), %rax
	cmpb	$42, (%rax,%r8)
	sete	%r8b
.Lhrdbfw_1169:
	movb	%r8b, (%rdx)
	xorl	%eax, %eax
.Lhrdbfw_1167:
	ret
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C26:

.byte 39,32,110,117,109,101,114,105,99,32,99,111,110,116,101,110,116,32,111,118,101,114,102,108,111,119,115,32,105,110,116,54,52,0
	.align 8
.Lhrdbfw_C27:

.byte 39,32,99,111,110,116,101,110,116,32,105,115,32,110,111,116,32,118,97,108,105,100,32,102,111,114,32,105,116,115,32,116,121,112,101,0
.Lhrdbfw_C28:

.byte 118,101,114,115,105,111,110,32,98,121,116,101,32,48,120,0
	.align 8
.Lhrdbfw_C29:

.byte 32,105,115,32,110,111,116,32,48,120,48,51,32,40,100,66,65,83,69,32,73,73,73,32,116,97,98,108,101,32,119,105,116,104,111,117,116,32,109,101,109,111,59,32,48,120,56,51,47,48,120,70,53,32,99,97,114,114,121,32,97,32,109,101,109,111,32,102,105,108,101,41,0
.Lhrdbfw_C30:

.byte 105,109,112,108,97,117,115,105,98,108,101,32,104,101,97,100,101,114,32,108,101,110,103,116,104,32,0
.Lhrdbfw_C31:

.byte 32,111,114,32,114,101,99,111,114,100,32,108,101,110,103,116,104,32,0
.Lhrdbfw_C32:

.byte 32,102,111,114,32,102,105,108,101,32,115,105,122,101,32,0
.Lhrdbfw_C33:

.byte 102,105,101,108,100,32,100,101,115,99,114,105,112,116,111,114,32,0
	.align 8
.Lhrdbfw_C34:

.byte 32,116,114,117,110,99,97,116,101,100,32,98,101,102,111,114,101,32,101,110,100,32,111,102,32,104,101,97,100,101,114,0
	.align 8
.Lhrdbfw_C35:

.byte 109,111,114,101,32,116,104,97,110,32,50,48,52,54,32,102,105,101,108,100,32,100,101,115,99,114,105,112,116,111,114,115,0
.Lhrdbfw_C36:

.byte 32,104,97,115,32,97,110,32,101,109,112,116,121,32,110,97,109,101,0
.Lhrdbfw_C37:

.byte 100,117,112,108,105,99,97,116,101,32,102,105,101,108,100,32,110,97,109,101,32,39,0
.Lhrdbfw_C38:

.byte 39,0
.Lhrdbfw_C39:

.byte 102,105,101,108,100,32,39,0
.Lhrdbfw_C40:

.byte 39,32,104,97,115,32,122,101,114,111,32,119,105,100,116,104,0
.Lhrdbfw_C41:

.byte 67,32,102,105,101,108,100,32,39,0
.Lhrdbfw_C42:

.byte 39,32,100,101,99,108,97,114,101,115,32,100,101,99,105,109,97,108,115,0
.Lhrdbfw_C43:

.byte 78,32,102,105,101,108,100,32,39,0
.Lhrdbfw_C44:

.byte 39,32,119,105,100,116,104,32,0
.Lhrdbfw_C45:

.byte 32,47,32,100,101,99,105,109,97,108,115,32,0
.Lhrdbfw_C46:

.byte 32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,0
.Lhrdbfw_C47:

.byte 76,32,102,105,101,108,100,32,39,0
	.align 8
.Lhrdbfw_C48:

.byte 39,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,49,32,119,105,116,104,32,110,111,32,100,101,99,105,109,97,108,115,0
.Lhrdbfw_C49:

.byte 68,32,102,105,101,108,100,32,39,0
	.align 8
.Lhrdbfw_C50:

.byte 39,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,56,32,119,105,116,104,32,110,111,32,100,101,99,105,109,97,108,115,0
.Lhrdbfw_C51:

.byte 77,32,102,105,101,108,100,32,39,0
	.align 8
.Lhrdbfw_C52:

.byte 39,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,49,48,32,119,105,116,104,32,110,111,32,100,101,99,105,109,97,108,115,0
.Lhrdbfw_C53:

.byte 39,32,104,97,115,32,117,110,115,117,112,112,111,114,116,101,100,32,116,121,112,101,32,39,0
.Lhrdbfw_C54:

.byte 39,32,40,111,110,108,121,32,67,47,78,47,68,47,76,44,32,110,111,32,109,101,109,111,41,0
	.align 8
.Lhrdbfw_C55:

.byte 102,105,101,108,100,32,119,105,100,116,104,115,32,101,120,99,101,101,100,32,116,104,101,32,54,53,53,51,53,32,114,101,99,111,114,100,32,108,105,109,105,116,0
	.align 8
.Lhrdbfw_C56:

.byte 102,105,101,108,100,32,100,101,115,99,114,105,112,116,111,114,115,32,110,111,116,32,116,101,114,109,105,110,97,116,101,100,32,98,121,32,48,120,48,68,0
.Lhrdbfw_C57:

.byte 116,97,98,108,101,32,100,101,99,108,97,114,101,115,32,110,111,32,102,105,101,108,100,115,0
	.align 8
.Lhrdbfw_C58:

.byte 102,105,101,108,100,32,119,105,100,116,104,115,32,112,108,117,115,32,100,101,108,101,116,101,32,102,108,97,103,32,115,117,109,32,116,111,32,0
.Lhrdbfw_C59:

.byte 32,98,117,116,32,104,101,97,100,101,114,32,114,101,99,111,114,100,32,108,101,110,103,116,104,32,105,115,32,0
	.align 8
.Lhrdbfw_C60:

.byte 110,111,110,122,101,114,111,32,98,121,116,101,32,98,101,116,119,101,101,110,32,102,105,101,108,100,32,100,101,115,99,114,105,112,116,111,114,115,32,97,110,100,32,104,101,97,100,101,114,32,101,110,100,0
.Lhrdbfw_C61:

.byte 104,101,97,100,101,114,32,114,101,99,111,114,100,32,99,111,117,110,116,32,0
.Lhrdbfw_C62:

.byte 32,101,120,99,101,101,100,115,32,116,104,101,32,0
.Lhrdbfw_C63:

.byte 32,114,101,99,111,114,100,115,32,112,104,121,115,105,99,97,108,108,121,32,112,114,101,115,101,110,116,0
	.align 8
.Lhrdbfw_C64:

.byte 117,110,101,120,112,101,99,116,101,100,32,116,114,97,105,108,105,110,103,32,98,121,116,101,115,32,97,102,116,101,114,32,116,104,101,32,108,97,115,116,32,114,101,99,111,114,100,32,40,110,111,32,48,120,49,65,32,116,101,114,109,105,110,97,116,111,114,41,0
.Lhrdbfw_C65:

.byte 114,101,99,111,114,100,32,0
.Lhrdbfw_C66:

.byte 32,104,97,115,32,100,101,108,101,116,101,32,102,108,97,103,32,48,120,0
.Lhrdbfw_C67:

.byte 32,40,101,120,112,101,99,116,101,100,32,115,112,97,99,101,32,111,114,32,39,42,39,41,0
.Lhrdbfw_C68:

.byte 32,102,105,101,108,100,32,39,0
	.align 8
.Lhrdbfw_C69:

.byte 32,40,108,111,103,105,99,97,108,32,98,121,116,101,32,109,117,115,116,32,98,101,32,84,47,70,47,89,47,78,47,63,47,115,112,97,99,101,41,0
.Lhrdbfw_C70:

.byte 32,105,110,115,105,100,101,32,97,32,100,101,108,101,116,101,100,32,114,101,99,111,114,100,0
	.text
	.p2align 4
	.globl	hrdbf_open_memo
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
	movb	$0, hrdbf_open_tmp+32800(%rip)
	movq	$0, (%rcx)
	movq	$0, 8(%rcx)
	movl	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	movq	$0, 48(%rcx)
	movq	$0, 56(%rcx)
	movl	$16842752, 36(%rcx)
	movb	$0, 40(%rcx)
	movq	$0, hrdbf_open_tmp(%rip)
	movq	$0, hrdbf_open_tmp+8(%rip)
	movl	$0, hrdbf_open_tmp+16(%rip)
	movq	$0, hrdbf_open_tmp+24(%rip)
	movq	$0, hrdbf_open_tmp+48(%rip)
	movq	$0, hrdbf_open_tmp+56(%rip)
	movl	$16842752, hrdbf_open_tmp+36(%rip)
	movb	$0, hrdbf_open_tmp+40(%rip)
	cmpq	$32, %r8
	jbe	.Lhrdbfw_1263
	movzbl	(%rdx), %eax
	movq	%rdx, %rsi
	movq	%r8, %rdi
	cmpb	$3, %al
	je	.Lhrdbfw_1175
	cmpb	$-125, %al
	jne	.Lhrdbfw_1225
	testq	%r9, %r9
	je	.Lhrdbfw_1225
.Lhrdbfw_1175:
	movq	48(%rbp), %rax
	movq	%r9, hrdbf_open_tmp+48(%rip)
	movq	%rax, hrdbf_open_tmp+56(%rip)
	movzwl	8(%rsi), %r12d
	movw	%r12w, hrdbf_open_tmp+32(%rip)
	movzwl	10(%rsi), %eax
	movw	%ax, hrdbf_open_tmp+34(%rip)
	movl	4(%rsi), %r14d
	movl	%r14d, hrdbf_open_tmp+16(%rip)
	cmpw	$32, %r12w
	jbe	.Lhrdbfw_1178
	movzwl	%r12w, %r15d
	cmpq	%r15, %rdi
	jb	.Lhrdbfw_1178
	testl	%eax, %eax
	je	.Lhrdbfw_1178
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
.Lhrdbfw_1204:
	cmpb	$13, (%rdx)
	je	.Lhrdbfw_1264
	movq	72(%rsp), %rax
	cmpq	%rax, %r9
	je	.Lhrdbfw_1265
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	cmpw	$2046, %ax
	je	.Lhrdbfw_1266
	leal	1(%rax), %esi
	movq	%rax, %r12
	movq	%rax, 64(%rsp)
	movzwl	%ax, %ecx
	movw	%si, hrdbf_open_tmp+36(%rip)
	salq	$4, %r12
	xorl	%eax, %eax
	leaq	0(%r13,%r12), %r10
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1187:
	movzbl	(%rdx,%rax), %r8d
	movb	%r8b, 64(%r10,%rax)
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbfw_1187
	movq	%rcx, %rax
	salq	$4, %rax
	movzbl	64(%rax,%r13), %edi
	testb	%dil, %dil
	je	.Lhrdbfw_1267
	xorl	%r11d, %r11d
	movzwl	%si, %esi
	movq	%r15, 56(%rsp)
	leaq	hrdbf_open_tmp(%rip), %r8
	addl	$1, %r11d
	cmpl	%esi, %r11d
	jnb	.Lhrdbfw_1268
	.p2align 4
	.p2align 3
.Lhrdbfw_1223:
	movl	%edi, %r15d
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1192
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1270:
	movzbl	64(%r10,%rax), %r15d
.Lhrdbfw_1192:
	cmpb	%r15b, 64(%r8,%rax)
	jne	.Lhrdbfw_1269
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbfw_1270
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C37(%rip), %rdx
	call	hrdbfw_local_dset
	movq	64(%rsp), %rdx
	movq	%rbx, %rcx
	addq	$4, %rdx
	salq	$4, %rdx
	addq	%r13, %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C38(%rip), %rdx
	call	hrdbfw_local_dcat
	jmp	.Lhrdbfw_1174
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1178:
	leaq	.Lhrdbfw_C30(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movzwl	hrdbf_open_tmp+32(%rip), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C31(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movzwl	hrdbf_open_tmp+34(%rip), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C32(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movq	%rdi, %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
.Lhrdbfw_1174:
	movl	$1, %eax
.Lhrdbfw_1172:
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
.Lhrdbfw_1269:
	addl	$1, %r11d
	addq	$16, %r8
	cmpl	%esi, %r11d
	jb	.Lhrdbfw_1223
.Lhrdbfw_1268:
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
	je	.Lhrdbfw_1271
	cmpb	$67, %r10b
	je	.Lhrdbfw_1272
	cmpb	$78, %r10b
	je	.Lhrdbfw_1273
	cmpb	$76, %r10b
	je	.Lhrdbfw_1274
	cmpb	$68, %r10b
	je	.Lhrdbfw_1275
	cmpb	$77, %r10b
	jne	.Lhrdbfw_1201
	cmpq	$0, 40(%rbp)
	je	.Lhrdbfw_1201
	cmpw	$10, 12(%rax)
	je	.Lhrdbfw_1195
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C51(%rip), %rdx
	call	hrdbfw_local_dset
	leaq	64(%r13,%r12), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C52(%rip), %rdx
	call	hrdbfw_local_dcat
	jmp	.Lhrdbfw_1174
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1263:
	leaq	.Lhrdbfw_C15(%rip), %rdx
	call	hrdbfw_local_dset
	jmp	.Lhrdbfw_1174
.Lhrdbfw_1225:
	leaq	.Lhrdbfw_C28(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movzbl	(%rsi), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_dhex
	leaq	.Lhrdbfw_C29(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movl	$2, %eax
	jmp	.Lhrdbfw_1172
.Lhrdbfw_1272:
	testb	%r11b, %r11b
	jne	.Lhrdbfw_1276
.Lhrdbfw_1195:
	addl	%r8d, %r14d
	cmpl	$65535, %r14d
	ja	.Lhrdbfw_1277
	addq	$32, %r9
	addq	$32, %rdx
	cmpq	%r15, %r9
	jb	.Lhrdbfw_1204
	leaq	.Lhrdbfw_C56(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	jmp	.Lhrdbfw_1174
.Lhrdbfw_1275:
	cmpw	$8, 12(%rax)
	je	.Lhrdbfw_1195
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C49(%rip), %rdx
	call	hrdbfw_local_dset
	leaq	64(%r13,%r12), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C50(%rip), %rdx
	call	hrdbfw_local_dcat
	jmp	.Lhrdbfw_1174
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1273:
	cmpb	$17, %r11b
	ja	.Lhrdbfw_1226
	cmpb	%r8b, %r11b
	jb	.Lhrdbfw_1195
.Lhrdbfw_1226:
	movq	%rcx, %rdi
	leaq	.Lhrdbfw_C43(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	addq	$4, %rdi
	movq	%rbx, %rcx
	leaq	64(%r13,%r12), %rdx
	call	hrdbfw_local_dname
	movq	%rdi, %rsi
	leaq	.Lhrdbfw_C44(%rip), %rdx
	call	hrdbfw_local_dcat
	salq	$4, %rsi
	movq	%rbx, %rcx
	addq	%r13, %rsi
	movzbl	12(%rsi), %edx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C45(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movzbl	13(%rsi), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C46(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
.Lhrdbfw_1186:
	movl	$4, %eax
	jmp	.Lhrdbfw_1172
.Lhrdbfw_1274:
	cmpw	$1, 12(%rax)
	je	.Lhrdbfw_1195
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C47(%rip), %rdx
	call	hrdbfw_local_dset
	leaq	64(%r13,%r12), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C48(%rip), %rdx
	call	hrdbfw_local_dcat
	jmp	.Lhrdbfw_1174
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1264:
	movq	%r9, %rcx
	movl	%r14d, %r11d
	movl	48(%rsp), %eax
	movl	52(%rsp), %r14d
	movzwl	hrdbf_open_tmp+36(%rip), %r9d
	movzwl	46(%rsp), %r12d
	movq	24(%rbp), %rsi
	movq	32(%rbp), %rdi
	testw	%r9w, %r9w
	je	.Lhrdbfw_1278
	movq	%rcx, %rdx
	addq	$1, %rdx
	cmpl	%r11d, %eax
	je	.Lhrdbfw_1206
	jmp	.Lhrdbfw_1279
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1207:
	addq	$1, %rdx
	cmpb	$0, -1(%rsi,%rdx)
	jne	.Lhrdbfw_1280
.Lhrdbfw_1206:
	cmpq	%r15, %rdx
	jb	.Lhrdbfw_1207
	movl	%r11d, %edx
	movq	%rdi, %rax
	movl	%r14d, %ecx
	movq	%rdx, %r11
	movq	%rdx, 72(%rsp)
	subq	%r15, %rax
	xorl	%edx, %edx
	divq	%r11
	cmpq	%rcx, %rax
	jb	.Lhrdbfw_1281
	movq	72(%rsp), %rax
	imulq	%rcx, %rax
	addq	%r15, %rax
	cmpq	%rax, %rdi
	je	.Lhrdbfw_1209
	movq	%rdi, %rdx
	subq	%rax, %rdx
	cmpq	$1, %rdx
	jne	.Lhrdbfw_1210
	cmpb	$26, (%rsi,%rax)
	je	.Lhrdbfw_1209
.Lhrdbfw_1210:
	leaq	.Lhrdbfw_C64(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	jmp	.Lhrdbfw_1174
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1265:
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C33(%rip), %rdx
	call	hrdbfw_local_dset
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	movq	%rbx, %rcx
	leaq	1(%rax), %rdx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C34(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	jmp	.Lhrdbfw_1174
.Lhrdbfw_1266:
	leaq	.Lhrdbfw_C35(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	jmp	.Lhrdbfw_1186
.Lhrdbfw_1267:
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C33(%rip), %rdx
	call	hrdbfw_local_dset
	movzwl	hrdbf_open_tmp+36(%rip), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C36(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	jmp	.Lhrdbfw_1174
.Lhrdbfw_1271:
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C39(%rip), %rdx
	call	hrdbfw_local_dset
	leaq	64(%r13,%r12), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C40(%rip), %rdx
	call	hrdbfw_local_dcat
	jmp	.Lhrdbfw_1174
.Lhrdbfw_1279:
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C58(%rip), %rdx
	call	hrdbfw_local_dset
	movl	%r11d, %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C59(%rip), %rdx
	call	hrdbfw_local_dcat
	movzwl	hrdbf_open_tmp+34(%rip), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	jmp	.Lhrdbfw_1174
.Lhrdbfw_1278:
	leaq	.Lhrdbfw_C57(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	jmp	.Lhrdbfw_1174
.Lhrdbfw_1277:
	leaq	.Lhrdbfw_C55(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	jmp	.Lhrdbfw_1186
.Lhrdbfw_1276:
	leaq	.Lhrdbfw_C41(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	leaq	64(%r13,%r12), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C42(%rip), %rdx
	call	hrdbfw_local_dcat
.Lhrdbfw_1196:
	movl	$3, %eax
	jmp	.Lhrdbfw_1172
.Lhrdbfw_1201:
	movq	%rcx, %rdi
	leaq	.Lhrdbfw_C39(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movq	%rbx, %rcx
	leaq	64(%r13,%r12), %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C53(%rip), %rdx
	call	hrdbfw_local_dcat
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
	call	hrdbfw_local_dcat
	leaq	.Lhrdbfw_C54(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	jmp	.Lhrdbfw_1196
.Lhrdbfw_1280:
	leaq	.Lhrdbfw_C60(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	jmp	.Lhrdbfw_1174
.Lhrdbfw_1209:
	testl	%r14d, %r14d
	movq	%rsi, hrdbf_open_tmp(%rip)
	leaq	(%rsi,%r15), %rdx
	sete	%al
	xorl	%r10d, %r10d
	movq	%rdi, hrdbf_open_tmp+8(%rip)
	movb	$1, hrdbf_open_tmp+40(%rip)
	movq	$1, hrdbf_open_tmp+24(%rip)
	movb	%al, hrdbf_open_tmp+39(%rip)
	movb	%al, hrdbf_open_tmp+38(%rip)
	testq	%rcx, %rcx
	je	.Lhrdbfw_1260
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
.Lhrdbfw_1219:
	movzbl	(%rdi), %r13d
	addq	$1, %rsi
	cmpb	$32, %r13b
	je	.Lhrdbfw_1213
	cmpb	$42, %r13b
	jne	.Lhrdbfw_1282
.Lhrdbfw_1213:
	movq	%r15, 56(%rsp)
	movl	$1, %ebx
	movl	%edx, %eax
	movq	%rdi, %r14
	movq	%rsi, hrdbf_open_tmp+24(%rip)
	movl	%ebx, %edx
	movq	%rsi, %rdi
	movl	%eax, %ebx
	movl	%ecx, %esi
.Lhrdbfw_1218:
	movq	%r15, %rcx
	movq	%r11, 32(%rbp)
	movq	%r10, 24(%rbp)
	movl	%edx, 52(%rsp)
	call	hrdbf_get
	movl	52(%rsp), %edx
	movq	24(%rbp), %r10
	testl	%eax, %eax
	movq	32(%rbp), %r11
	jne	.Lhrdbfw_1283
	addl	$1, %edx
	cmpl	%edx, 64(%rsp)
	jnb	.Lhrdbfw_1218
	movq	72(%rsp), %rax
	movl	%esi, %ecx
	movq	%rdi, %rsi
	movq	%r14, %rdi
	movl	%ebx, %edx
	movq	56(%rsp), %r14
	addq	%rax, %rdi
	cmpq	%rsi, %r12
	jne	.Lhrdbfw_1219
	movq	%r11, %rdi
	movq	16(%rbp), %rbx
	movq	%r14, %r11
	movl	%ecx, %r12d
	movq	%r10, %rsi
	movl	%edx, %r14d
	jmp	.Lhrdbfw_1220
.Lhrdbfw_1260:
	leaq	hrdbf_open_tmp(%rip), %r11
.Lhrdbfw_1220:
	movw	%r12w, 32(%rbx)
	leaq	hrdbf_open_tmp(%rip), %rdx
	xorl	%r9d, %r9d
	movq	$1, hrdbf_open_tmp+24(%rip)
	movq	%rdi, 8(%rbx)
	movq	hrdbf_open_tmp+24(%rip), %rax
	movq	%rsi, (%rbx)
	movq	%rax, 24(%rbx)
	movzwl	hrdbf_open_tmp+34(%rip), %eax
	movl	%r14d, 16(%rbx)
	movw	%ax, 34(%rbx)
	movzwl	hrdbf_open_tmp+36(%rip), %r8d
	movw	%r8w, 36(%rbx)
	movzbl	hrdbf_open_tmp+38(%rip), %eax
	movb	%al, 38(%rbx)
	movzbl	hrdbf_open_tmp+39(%rip), %eax
	movb	%al, 39(%rbx)
	movq	hrdbf_open_tmp+48(%rip), %rax
	movq	%rax, 48(%rbx)
	movq	hrdbf_open_tmp+56(%rip), %rax
	movq	%rax, 56(%rbx)
	movl	$75, %eax
.Lhrdbfw_1212:
	cmpl	%r8d, %r9d
	jnb	.Lhrdbfw_1284
	leaq	-11(%rax), %rcx
.Lhrdbfw_1221:
	movzbl	(%r11,%rcx), %r10d
	movb	%r10b, (%rbx,%rcx)
	addq	$1, %rcx
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_1221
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
	jmp	.Lhrdbfw_1212
.Lhrdbfw_1283:
	movq	16(%rbp), %rbx
	movl	%edx, 64(%rsp)
	leaq	.Lhrdbfw_C65(%rip), %rdx
	movl	%eax, 72(%rsp)
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movq	%rdi, %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C68(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movl	64(%rsp), %r9d
	movq	%rbx, %rcx
	leal	3(%r9), %edx
	leal	-1(%r9), %esi
	salq	$4, %rdx
	addq	%r15, %rdx
	call	hrdbfw_local_dname
	movl	72(%rsp), %eax
	leaq	.Lhrdbfw_C27(%rip), %rdx
	cmpl	$4, %eax
	jne	.Lhrdbfw_1215
	leaq	.Lhrdbfw_C26(%rip), %rdx
.Lhrdbfw_1215:
	movq	%rbx, %rcx
	movl	%eax, 72(%rsp)
	call	hrdbfw_local_dcat
	movl	%esi, %edx
	movl	72(%rsp), %eax
	salq	$4, %rdx
	cmpb	$76, 75(%rdx,%r15)
	je	.Lhrdbfw_1285
.Lhrdbfw_1216:
	cmpb	$42, %r13b
	jne	.Lhrdbfw_1172
	leaq	.Lhrdbfw_C70(%rip), %rdx
	movq	%rbx, %rcx
	movl	%eax, 72(%rsp)
	call	hrdbfw_local_dcat
	movl	72(%rsp), %eax
	jmp	.Lhrdbfw_1172
.Lhrdbfw_1281:
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C61(%rip), %rdx
	call	hrdbfw_local_dset
	movl	hrdbf_open_tmp+16(%rip), %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	movq	%rbx, %rcx
	leaq	.Lhrdbfw_C62(%rip), %rdx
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
	leaq	.Lhrdbfw_C63(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	jmp	.Lhrdbfw_1174
.Lhrdbfw_1284:
	movb	$1, 40(%rbx)
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1172
.Lhrdbfw_1282:
	movq	16(%rbp), %rbx
	leaq	.Lhrdbfw_C65(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dset
	movq	%rsi, %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C66(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movzbl	%r13b, %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_dhex
	leaq	.Lhrdbfw_C67(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movl	$5, %eax
	jmp	.Lhrdbfw_1172
.Lhrdbfw_1285:
	leaq	.Lhrdbfw_C69(%rip), %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_dcat
	movl	72(%rsp), %eax
	jmp	.Lhrdbfw_1216
	.p2align 4
	.globl	hrdbf_open
hrdbf_open:
	subq	$56, %rsp
	xorl	%r9d, %r9d
	movq	$0, 32(%rsp)
	call	hrdbf_open_memo
	addq	$56, %rsp
	ret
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
	ja	.Lhrdbfw_1290
	je	.Lhrdbfw_1311
	cmpl	$5, %ecx
	je	.Lhrdbfw_1293
	shrq	$8, %rdx
	jne	.Lhrdbfw_1290
	xorl	%eax, %eax
	cmpl	$11, %ecx
	jne	.Lhrdbfw_1290
	movl	$4, %eax
	cmpq	$99991231, %r8
	ja	.Lhrdbfw_1290
	xorl	%eax, %eax
	testq	%r8, %r8
	je	.Lhrdbfw_1290
	movabs	$3777893186295716171, %rax
	mulq	%r8
	movl	$4, %eax
	shrq	$11, %rdx
	movq	%rdx, %rcx
	leal	-1(%rdx), %edx
	cmpl	$9998, %edx
	ja	.Lhrdbfw_1290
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
	je	.Lhrdbfw_1306
	cmpl	$11, %edx
	ja	.Lhrdbfw_1306
	leaq	hrdbfw_local_days.0(%rip), %rax
	movl	(%rax,%rdx,4), %eax
	cmpq	$2, %r9
	je	.Lhrdbfw_1312
.Lhrdbfw_1295:
	cmpl	%r8d, %eax
	setb	%al
	movzbl	%al, %eax
	sall	$2, %eax
.Lhrdbfw_1290:
	leave
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1311:
	movq	%rdx, %rcx
	shrq	$32, %rcx
	jne	.Lhrdbfw_1290
	movq	%rdx, %rcx
	shrq	$16, %rcx
	je	.Lhrdbfw_1290
	testb	$-1, %ch
	jne	.Lhrdbfw_1290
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
.Lhrdbfw_1293:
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
.Lhrdbfw_1306:
	leave
	movl	$4, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1312:
	testb	$3, %cl
	jne	.Lhrdbfw_1295
	imull	$-1030792151, %ecx, %ecx
	movl	%ecx, %edx
	rorl	$2, %edx
	cmpl	$42949672, %edx
	jbe	.Lhrdbfw_1296
	addl	$1, %eax
	jmp	.Lhrdbfw_1295
.Lhrdbfw_1296:
	rorl	$4, %ecx
	xorl	%edx, %edx
	cmpl	$10737418, %ecx
	setbe	%dl
	addl	%edx, %eax
	jmp	.Lhrdbfw_1295
	.p2align 4
	.globl	hrv_valtype
hrv_valtype:
	pushq	%rbp
	movzbl	(%rcx), %eax
	movl	$63, %edx
	movq	%rsp, %rbp
	andq	$-16, %rsp
	cmpl	$12, %eax
	ja	.Lhrdbfw_1313
	leaq	hrdbfw_local_CSWTCH.578(%rip), %rdx
	movzbl	(%rdx,%rax), %edx
.Lhrdbfw_1313:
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
	jne	.Lhrdbfw_1323
	movzbl	%bl, %esi
	cmpl	$12, %esi
	je	.Lhrdbfw_1330
	testl	%esi, %esi
	je	.Lhrdbfw_1321
	cmpl	$9, %esi
	je	.Lhrdbfw_1321
	leaq	-24(%rbp), %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1330:
	andb	$-1, %bh
	jne	.Lhrdbfw_1331
.Lhrdbfw_1321:
	movq	%rdi, (%r11)
.Lhrdbfw_1318:
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1323:
	leaq	-24(%rbp), %rsp
	movl	$4, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1331:
	movl	$2, %eax
	jmp	.Lhrdbfw_1318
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
	jne	.Lhrdbfw_1332
	movq	%r12, 48(%rsp)
	movq	%r14, %rcx
	movq	%r13, 56(%rsp)
	call	hrv_validate
	movl	%eax, %r11d
	testl	%eax, %eax
	jne	.Lhrdbfw_1351
	movzbl	%sil, %edx
	movzbl	%r12b, %r15d
	cmpb	$11, %sil
	jne	.Lhrdbfw_1334
	cmpl	$11, %r15d
	jne	.Lhrdbfw_1334
.Lhrdbfw_1347:
	xorl	%eax, %eax
	cmpq	%rdi, %r13
	sete	%al
	movl	%eax, (%rbx)
.Lhrdbfw_1332:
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
.Lhrdbfw_1334:
	cmpl	$1, %edx
	je	.Lhrdbfw_1352
	cmpl	$1, %r15d
	je	.Lhrdbfw_1352
	cmpl	$3, %edx
	jne	.Lhrdbfw_1338
	cmpl	$3, %r15d
	jne	.Lhrdbfw_1338
	testq	%rdi, %rdi
	sete	%al
	testq	%r13, %r13
	setne	%dl
	xorl	%edx, %eax
	movzbl	%al, %eax
	movl	%eax, (%rbx)
	jmp	.Lhrdbfw_1332
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1338:
	movq	%rsi, 48(%rsp)
	movq	%r14, %rcx
	movq	%rdi, 56(%rsp)
	movl	%edx, 44(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_1340
	movl	44(%rsp), %edx
	cmpl	$12, %edx
	je	.Lhrdbfw_1372
	testl	%edx, %edx
	je	.Lhrdbfw_1343
	cmpl	$9, %edx
	je	.Lhrdbfw_1343
.Lhrdbfw_1340:
	movq	%rsi, 48(%rsp)
	leaq	80(%rsp), %rdx
	leaq	72(%rsp), %r8
	movq	%r14, %rcx
	movq	%rdi, 56(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	je	.Lhrdbfw_1373
.Lhrdbfw_1349:
	movl	$1, %r11d
	jmp	.Lhrdbfw_1332
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1372:
	testl	$65280, %esi
	jne	.Lhrdbfw_1340
.Lhrdbfw_1343:
	movq	%r12, 48(%rsp)
	movq	%r14, %rcx
	movq	%r13, 56(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_1340
	cmpl	$12, %r15d
	je	.Lhrdbfw_1374
	testl	%r15d, %r15d
	je	.Lhrdbfw_1347
	cmpl	$9, %r15d
	jne	.Lhrdbfw_1340
	jmp	.Lhrdbfw_1347
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1351:
	movl	$4, %r11d
	jmp	.Lhrdbfw_1332
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1352:
	xorl	%eax, %eax
	cmpl	%edx, %r15d
	sete	%al
	movl	%eax, (%rbx)
	jmp	.Lhrdbfw_1332
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1374:
	testl	$65280, %r12d
	je	.Lhrdbfw_1347
	jmp	.Lhrdbfw_1340
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1373:
	movq	%r12, 48(%rsp)
	leaq	88(%rsp), %rdx
	leaq	76(%rsp), %r8
	movq	%r14, %rcx
	movq	%r13, 56(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbfw_1349
	xorl	%edx, %edx
	movsd	80(%rsp), %xmm0
	ucomisd	88(%rsp), %xmm0
	setnp	%dl
	cmove	%edx, %eax
	movl	%eax, (%rbx)
	jmp	.Lhrdbfw_1332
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
	jne	.Lhrdbfw_1375
	movq	%r12, 32(%rsp)
	movq	%rbx, %rcx
	movq	%r13, 40(%rsp)
	call	hrv_validate
	movl	%eax, %r11d
	testl	%eax, %eax
	jne	.Lhrdbfw_1389
	movq	%rsi, 32(%rsp)
	movq	%rbx, %rcx
	movzbl	%sil, %r15d
	movq	%rdi, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_1377
	cmpl	$12, %r15d
	je	.Lhrdbfw_1399
	testl	%r15d, %r15d
	je	.Lhrdbfw_1379
	cmpl	$9, %r15d
	je	.Lhrdbfw_1379
.Lhrdbfw_1377:
	movq	%rsi, 32(%rsp)
	leaq	64(%rsp), %rdx
	leaq	56(%rsp), %r8
	movq	%rbx, %rcx
	movq	%rdi, 40(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	je	.Lhrdbfw_1400
.Lhrdbfw_1385:
	movl	$1, %r11d
.Lhrdbfw_1375:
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
.Lhrdbfw_1399:
	testl	$65280, %esi
	jne	.Lhrdbfw_1377
.Lhrdbfw_1379:
	movq	%r12, 32(%rsp)
	movq	%rbx, %rcx
	movq	%r13, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_1377
	movzbl	%r12b, %eax
	cmpb	$12, %r12b
	je	.Lhrdbfw_1401
	testl	%eax, %eax
	je	.Lhrdbfw_1382
	cmpl	$9, %eax
	jne	.Lhrdbfw_1377
	jmp	.Lhrdbfw_1382
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1389:
	movl	$4, %r11d
	jmp	.Lhrdbfw_1375
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1401:
	testl	$65280, %r12d
	jne	.Lhrdbfw_1377
.Lhrdbfw_1382:
	xorl	%eax, %eax
	cmpq	%r13, %rdi
	movq	$-1, %rdx
	setg	%al
	cmovl	%rdx, %rax
	movq	%rax, (%r14)
	jmp	.Lhrdbfw_1375
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1400:
	movq	%r12, 32(%rsp)
	leaq	72(%rsp), %rdx
	leaq	60(%rsp), %r8
	movq	%rbx, %rcx
	movq	%r13, 40(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbfw_1385
	movsd	64(%rsp), %xmm1
	movsd	72(%rsp), %xmm0
	movq	$-1, %rax
	comisd	%xmm1, %xmm0
	ja	.Lhrdbfw_1386
	xorl	%eax, %eax
	comisd	%xmm0, %xmm1
	seta	%al
.Lhrdbfw_1386:
	movq	%rax, (%r14)
	jmp	.Lhrdbfw_1375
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
	jne	.Lhrdbfw_1406
	movzbl	%r11b, %ecx
	cmpb	$12, %r11b
	ja	.Lhrdbfw_1408
	movl	$1, %edx
	salq	%cl, %rdx
	testl	$6665, %edx
	jne	.Lhrdbfw_1404
	cmpl	$1, %ecx
	jne	.Lhrdbfw_1408
	movl	$1, (%rsi)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1404:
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
.Lhrdbfw_1408:
	leaq	-16(%rbp), %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1406:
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
	jne	.Lhrdbfw_1410
	movzbl	%bl, %r14d
	movl	%eax, %esi
	movq	%r13, %rcx
	cmpl	$11, %r14d
	je	.Lhrdbfw_1468
	cmpl	$12, %r14d
	jne	.Lhrdbfw_1437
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
.Lhrdbfw_1418:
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
	ja	.Lhrdbfw_1418
	movl	%edx, %r9d
	cmpl	%edx, %ebx
	jb	.Lhrdbfw_1469
	movl	$1, %ecx
.Lhrdbfw_1419:
	leal	1(%rcx,%rbx), %eax
.Lhrdbfw_1420:
	movq	%r13, %rdx
	shrq	$63, %rdx
	addl	%edx, %eax
	movl	%r14d, %edx
	cmpq	%rdx, %rdi
	jb	.Lhrdbfw_1421
	movq	%rdx, (%r12)
	cmpl	%eax, %r14d
	jb	.Lhrdbfw_1470
	subl	%eax, %r14d
	movq	%r11, %rax
	movl	%r14d, %edx
	addq	%r11, %rdx
	testl	%r14d, %r14d
	je	.Lhrdbfw_1429
	movq	%rdx, %r8
	subq	%r11, %r8
	andl	$1, %r8d
	je	.Lhrdbfw_1428
	leaq	1(%r11), %rax
	movb	$32, (%r11)
	cmpq	%rdx, %rax
	je	.Lhrdbfw_1429
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_1428:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_1428
.Lhrdbfw_1429:
	testq	%r13, %r13
	jns	.Lhrdbfw_1427
	movl	%r14d, %eax
	addl	$1, %r14d
	movb	$45, (%r11,%rax)
.Lhrdbfw_1427:
	leal	-1(%rbx), %r8d
	leal	(%rcx,%r8), %eax
	leal	(%r14,%rax), %edi
	jmp	.Lhrdbfw_1431
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1441:
	movl	%edx, %eax
.Lhrdbfw_1431:
	movl	%edi, %edx
	movl	$48, %r10d
	subl	%eax, %edx
	cmpl	%r9d, %eax
	jnb	.Lhrdbfw_1430
	movl	%eax, %r10d
	movzbl	48(%rsp,%r10), %r10d
.Lhrdbfw_1430:
	movb	%r10b, (%r11,%rdx)
	leal	-1(%rax), %edx
	cmpl	%ebx, %eax
	jne	.Lhrdbfw_1441
	testl	%eax, %eax
	je	.Lhrdbfw_1410
	leal	(%r14,%rcx), %edx
	movb	$46, (%r11,%rdx)
	leal	(%rax,%rdx), %edx
.Lhrdbfw_1434:
	movl	%edx, %eax
	subl	%r8d, %eax
	cmpl	%r9d, %r8d
	jb	.Lhrdbfw_1432
.Lhrdbfw_1471:
	movb	$48, (%r11,%rax)
	subl	$1, %r8d
	movl	%edx, %eax
	subl	%r8d, %eax
	cmpl	%r9d, %r8d
	jnb	.Lhrdbfw_1471
.Lhrdbfw_1432:
	movl	%r8d, %ecx
	movzbl	48(%rsp,%rcx), %ecx
	movb	%cl, (%r11,%rax)
	subl	$1, %r8d
	jnb	.Lhrdbfw_1434
.Lhrdbfw_1410:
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
.Lhrdbfw_1437:
	movl	$1, %esi
	jmp	.Lhrdbfw_1410
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1468:
	cmpq	$7, %rdi
	jbe	.Lhrdbfw_1421
	movq	$8, (%r12)
	testq	%r13, %r13
	jne	.Lhrdbfw_1414
	movl	$36, %edx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbfw_1416:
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
	jne	.Lhrdbfw_1416
	jmp	.Lhrdbfw_1410
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1469:
	movl	%edx, %ecx
	subl	%ebx, %ecx
	testl	%ebx, %ebx
	jne	.Lhrdbfw_1419
	movl	%ecx, %eax
	jmp	.Lhrdbfw_1420
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1414:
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
	jmp	.Lhrdbfw_1410
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1421:
	movl	$3, %esi
	jmp	.Lhrdbfw_1410
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1470:
	testl	%r14d, %r14d
	je	.Lhrdbfw_1410
	leaq	(%r11,%rdx), %rax
	andl	$1, %edx
	je	.Lhrdbfw_1424
	movb	$42, (%r11)
	addq	$1, %r11
	cmpq	%r11, %rax
	je	.Lhrdbfw_1410
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1424:
	movb	$42, (%r11)
	addq	$2, %r11
	movb	$42, -1(%r11)
	cmpq	%r11, %rax
	jne	.Lhrdbfw_1424
	jmp	.Lhrdbfw_1410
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
	jne	.Lhrdbfw_1472
	movq	%r14, 48(%rsp)
	movq	%rbx, %rcx
	movq	%r15, 56(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_1472
	leal	-43(%r11), %r13d
	andl	$-3, %r13d
	movl	%r13d, 44(%rsp)
	je	.Lhrdbfw_1518
	cmpl	$42, %r11d
	je	.Lhrdbfw_1518
	leal	-37(%r11), %ecx
	movl	$1, %r13d
	cmpl	$57, %ecx
	ja	.Lhrdbfw_1472
	movl	$1, %eax
	salq	%cl, %rax
	movq	%rax, %rcx
	andl	$1376, %ecx
	movq	%rcx, 32(%rsp)
	jne	.Lhrdbfw_1486
	movabs	$144115188075855873, %rcx
	testq	%rcx, %rax
	je	.Lhrdbfw_1472
	movq	%rdi, 48(%rsp)
	leaq	72(%rsp), %rdx
	leaq	64(%rsp), %r8
	movq	%rbx, %rcx
	movq	%r12, 56(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbfw_1498
	movq	%r14, 48(%rsp)
	leaq	80(%rsp), %rdx
	leaq	68(%rsp), %r8
	movq	%rbx, %rcx
	movq	%r15, 56(%rsp)
	call	hrv_to_double
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.Lhrdbfw_1498
	movsd	80(%rsp), %xmm0
	cmpl	$37, %r11d
	je	.Lhrdbfw_1533
	movsd	72(%rsp), %xmm1
	movq	%xmm0, %r8
	movabs	$9223372036854775807, %r9
	movabs	$9223372036854775807, %rax
	andq	%r8, %rax
	movq	%xmm1, %rcx
	andq	%rcx, %r9
	testq	%rcx, %rcx
	js	.Lhrdbfw_1534
	testq	%r9, %r9
	jne	.Lhrdbfw_1509
.Lhrdbfw_1504:
	testq	%rax, %rax
	je	.Lhrdbfw_1516
	movabs	$9218868437227405312, %rax
	testq	%r8, %r8
	cmovns	32(%rsp), %rax
	movq	%rax, 32(%rsp)
.Lhrdbfw_1502:
	movq	32(%rsp), %rax
	movq	$517, (%rsi)
	movq	%rax, 8(%rsi)
.Lhrdbfw_1472:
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
.Lhrdbfw_1518:
	movq	%rdi, 48(%rsp)
	movq	%rbx, %rcx
	movzbl	%dil, %r13d
	movq	%r12, 56(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_1486
	cmpl	$12, %r13d
	je	.Lhrdbfw_1535
	testl	%r13d, %r13d
	je	.Lhrdbfw_1478
	cmpl	$9, %r13d
	jne	.Lhrdbfw_1486
.Lhrdbfw_1478:
	movq	%r14, 48(%rsp)
	movq	%rbx, %rcx
	movq	%r15, 56(%rsp)
	call	hrv_validate
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.Lhrdbfw_1486
	movzbl	%r14b, %eax
	cmpb	$12, %r14b
	je	.Lhrdbfw_1536
	testl	%eax, %eax
	je	.Lhrdbfw_1481
	cmpl	$9, %eax
	je	.Lhrdbfw_1481
	.p2align 4
	.p2align 3
.Lhrdbfw_1486:
	movq	%rdi, 48(%rsp)
	leaq	96(%rsp), %rdx
	leaq	80(%rsp), %r8
	movq	%rbx, %rcx
	movq	%r12, 56(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbfw_1498
	movq	%r14, 48(%rsp)
	leaq	104(%rsp), %rdx
	leaq	88(%rsp), %r8
	movq	%rbx, %rcx
	movq	%r15, 56(%rsp)
	call	hrv_to_double
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.Lhrdbfw_1498
	movsd	104(%rsp), %xmm1
	cmpl	$43, %r11d
	je	.Lhrdbfw_1537
	movl	44(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1538
	cmpl	$42, %r11d
	je	.Lhrdbfw_1539
	pxor	%xmm0, %xmm0
	ucomisd	%xmm0, %xmm1
	jp	.Lhrdbfw_1519
	je	.Lhrdbfw_1514
.Lhrdbfw_1519:
	movsd	96(%rsp), %xmm0
	movl	$517, %eax
	divsd	%xmm1, %xmm0
.Lhrdbfw_1492:
	movq	%rax, (%rsi)
	movsd	%xmm0, 8(%rsi)
	jmp	.Lhrdbfw_1472
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1535:
	testl	$65280, %edi
	je	.Lhrdbfw_1478
	jmp	.Lhrdbfw_1486
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1536:
	testl	$65280, %r14d
	jne	.Lhrdbfw_1486
.Lhrdbfw_1481:
	movq	$0, (%rsi)
	cmpl	$43, %r11d
	je	.Lhrdbfw_1540
	movl	44(%rsp), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_1541
	imulq	%r12, %r15
	movq	%r15, 8(%rsi)
	jmp	.Lhrdbfw_1472
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1498:
	movl	$1, %r13d
	jmp	.Lhrdbfw_1472
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1533:
	pxor	%xmm1, %xmm1
	ucomisd	%xmm1, %xmm0
	jp	.Lhrdbfw_1500
	jne	.Lhrdbfw_1500
	movq	$0, (%rsi)
	movq	$0, 8(%rsi)
	jmp	.Lhrdbfw_1472
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1540:
	addq	%r12, %r15
	movq	%r15, 8(%rsi)
	jmp	.Lhrdbfw_1472
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1537:
	addsd	96(%rsp), %xmm1
	movapd	%xmm1, %xmm0
.Lhrdbfw_1531:
	movl	88(%rsp), %eax
	movl	80(%rsp), %ecx
	cmpl	%ecx, %eax
	cmovb	%rcx, %rax
	salq	$8, %rax
	orq	$5, %rax
	jmp	.Lhrdbfw_1492
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1500:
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
	jmp	.Lhrdbfw_1502
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1514:
	movl	$5, %r13d
	jmp	.Lhrdbfw_1472
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1534:
	testq	%r9, %r9
	je	.Lhrdbfw_1504
	movabs	$4841369599423283199, %rcx
	movq	%rax, %xmm1
	cmpq	%rax, %rcx
	jb	.Lhrdbfw_1505
	cvttsd2siq	%xmm1, %rcx
	pxor	%xmm2, %xmm2
	cvtsi2sdq	%rcx, %xmm2
	ucomisd	%xmm1, %xmm2
	jp	.Lhrdbfw_1515
	je	.Lhrdbfw_1505
.Lhrdbfw_1515:
	movabs	$9221120237041090560, %rax
	movq	%rax, 32(%rsp)
	jmp	.Lhrdbfw_1502
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1538:
	movsd	96(%rsp), %xmm0
	subsd	%xmm1, %xmm0
	jmp	.Lhrdbfw_1531
.Lhrdbfw_1516:
	movabs	$4607182418800017408, %rax
	movq	%rax, 32(%rsp)
	jmp	.Lhrdbfw_1502
.Lhrdbfw_1541:
	subq	%r15, %r12
	movq	%r12, 8(%rsi)
	jmp	.Lhrdbfw_1472
.Lhrdbfw_1539:
	mulsd	96(%rsp), %xmm1
	movl	$255, %ecx
	movl	88(%rsp), %eax
	addl	80(%rsp), %eax
	cmpl	%ecx, %eax
	cmova	%rcx, %rax
	salq	$8, %rax
	movapd	%xmm1, %xmm0
	orq	$5, %rax
	jmp	.Lhrdbfw_1492
.Lhrdbfw_1509:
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
	jmp	.Lhrdbfw_1502
.Lhrdbfw_1505:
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
	jb	.Lhrdbfw_1532
	cvttsd2siq	%xmm1, %rax
	testb	$1, %al
	je	.Lhrdbfw_1532
	pxor	%xmm1, %xmm1
	subsd	%xmm0, %xmm1
	movsd	%xmm1, 32(%rsp)
	jmp	.Lhrdbfw_1502
.Lhrdbfw_1532:
	movq	%xmm0, 32(%rsp)
	jmp	.Lhrdbfw_1502
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C73:

.byte 68,66,70,32,118,97,108,117,101,32,116,121,112,101,32,111,117,116,115,105,100,101,32,97,100,109,105,116,116,101,100,32,111,112,101,114,97,116,105,111,110,0
.Lhrdbfw_C74:

.byte 111,107,0
	.align 8
.Lhrdbfw_C75:

.byte 68,66,70,32,100,101,99,105,109,97,108,32,110,117,109,101,114,105,99,32,99,97,110,110,111,116,32,101,110,116,101,114,32,73,54,52,32,111,112,101,114,97,116,105,111,110,0
	.align 8
.Lhrdbfw_C76:

.byte 68,66,70,32,118,97,108,117,101,32,111,117,116,112,117,116,32,98,117,102,102,101,114,32,116,111,111,32,115,104,111,114,116,0
	.align 8
.Lhrdbfw_C77:

.byte 68,66,70,32,118,97,108,117,101,32,116,97,103,32,111,114,32,109,101,116,97,100,97,116,97,32,105,110,118,97,108,105,100,0
	.align 8
.Lhrdbfw_C78:

.byte 68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,100,105,118,105,115,105,111,110,32,98,121,32,122,101,114,111,0
.Lhrdbfw_C79:

.byte 68,66,70,32,117,110,107,110,111,119,110,32,118,97,108,117,101,32,101,114,114,111,114,0
	.text
	.p2align 4
	.globl	hrv_error_name
hrv_error_name:
	leaq	.Lhrdbfw_C76(%rip), %rax
	cmpl	$3, %ecx
	je	.Lhrdbfw_1542
	ja	.Lhrdbfw_1544
	leaq	.Lhrdbfw_C73(%rip), %rax
	cmpl	$1, %ecx
	je	.Lhrdbfw_1542
	cmpl	$2, %ecx
	leaq	.Lhrdbfw_C74(%rip), %rdx
	leaq	.Lhrdbfw_C75(%rip), %rax
	cmovne	%rdx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1544:
	leaq	.Lhrdbfw_C77(%rip), %rax
	cmpl	$4, %ecx
	je	.Lhrdbfw_1542
	cmpl	$5, %ecx
	leaq	.Lhrdbfw_C78(%rip), %rax
	leaq	.Lhrdbfw_C79(%rip), %rdx
	cmovne	%rdx, %rax
.Lhrdbfw_1542:
	ret
	.p2align 4
	.globl	hrdbf_fmt_fixed
hrdbf_fmt_fixed:
	cmpl	$32, %r9d
	ja	.Lhrdbfw_1679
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
	je	.Lhrdbfw_1556
	movabs	$4503599627370495, %rdx
	movl	%r9d, %edi
	andq	%rax, %rdx
	testq	%rcx, %rcx
	je	.Lhrdbfw_1680
	shrq	$52, %rax
	btsq	$52, %rdx
	movl	$2, 560(%rsp)
	movl	$2, %r8d
	andl	$2047, %eax
	movq	%rdx, 272(%rsp)
	leaq	272(%rsp), %rbx
	subl	$1075, %eax
	testl	%r9d, %r9d
	je	.Lhrdbfw_1561
.Lhrdbfw_1560:
	xorl	%r11d, %r11d
	xorl	%r9d, %r9d
	leaq	272(%rsp), %rbx
	.p2align 4
	.p2align 3
.Lhrdbfw_1568:
	testl	%r8d, %r8d
	je	.Lhrdbfw_1571
	movl	%r8d, %r12d
	movq	%rbx, %rdx
	xorl	%r13d, %r13d
	leaq	(%rbx,%r12,4), %r10
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1569:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%r13, %rcx
	movl	%ecx, -4(%rdx)
	shrq	$32, %rcx
	movq	%rcx, %r13
	cmpq	%r10, %rdx
	jne	.Lhrdbfw_1569
	testq	%rcx, %rcx
	je	.Lhrdbfw_1571
	movl	%ecx, 272(%rsp,%r12,4)
	addl	$1, %r8d
	movl	$1, %r11d
.Lhrdbfw_1571:
	addl	$1, %r9d
	cmpl	%edi, %r9d
	jb	.Lhrdbfw_1568
	testb	%r11b, %r11b
	je	.Lhrdbfw_1561
	movl	%r8d, 560(%rsp)
.Lhrdbfw_1561:
	addl	%edi, %eax
	movl	%eax, %edx
	js	.Lhrdbfw_1681
	movq	%rbx, %rcx
	call	hrdbfw_local_bn_shl
	movl	560(%rsp), %r9d
.Lhrdbfw_1578:
	movabs	$19342813113834067, %r11
	xorl	%r12d, %r12d
	movl	%r12d, %eax
	cmpl	$1, %r9d
	je	.Lhrdbfw_1591
	.p2align 4
	.p2align 3
.Lhrdbfw_1595:
	cmpl	$48, %r12d
	je	.Lhrdbfw_1587
	leal	-1(%r9), %r8d
	testl	%r9d, %r9d
	je	.Lhrdbfw_1682
	movl	%r8d, %eax
	movl	%r9d, %r10d
	movl	272(%rsp,%rax,4), %ecx
.Lhrdbfw_1597:
	leaq	(%rbx,%rax,4), %r9
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1589
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1683:
	movl	%r8d, %edx
	movl	272(%rsp,%rdx,4), %ecx
.Lhrdbfw_1589:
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
	jne	.Lhrdbfw_1683
	movl	%eax, %ecx
	cmpl	$1, %r10d
	je	.Lhrdbfw_1684
	leal	-1(%r10), %edx
	movq	%rdx, %rax
	leaq	(%rbx,%rdx,4), %rdx
	jmp	.Lhrdbfw_1592
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1594:
	subq	$4, %rdx
	cmpl	$1, %eax
	je	.Lhrdbfw_1623
	subl	$1, %eax
.Lhrdbfw_1592:
	movl	(%rdx), %r8d
	movl	%r10d, %r9d
	movl	%eax, %r10d
	testl	%r8d, %r8d
	je	.Lhrdbfw_1594
	movl	%ecx, 80(%rsp,%r12,4)
	addq	$1, %r12
.Lhrdbfw_1686:
	movl	%r12d, %eax
	cmpl	$1, %r9d
	jne	.Lhrdbfw_1595
.Lhrdbfw_1591:
	movl	272(%rsp), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_1596
	xorl	%r8d, %r8d
	movl	$1, %r10d
	cmpl	$48, %eax
	je	.Lhrdbfw_1587
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1597
.Lhrdbfw_1680:
	testq	%rdx, %rdx
	jne	.Lhrdbfw_1685
	testq	%r15, %r15
	je	.Lhrdbfw_1620
	testl	%r14d, %r14d
	je	.Lhrdbfw_1556
	movb	$45, (%rsi)
	movl	$1, %eax
	jmp	.Lhrdbfw_1562
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1623:
	movl	%ecx, 80(%rsp,%r12,4)
	movl	$1, %r9d
	addq	$1, %r12
	jmp	.Lhrdbfw_1686
.Lhrdbfw_1620:
	xorl	%eax, %eax
.Lhrdbfw_1562:
	testl	%edi, %edi
	je	.Lhrdbfw_1563
	leal	2(%rax,%rdi), %r8d
	cmpl	%r8d, %r14d
	jnb	.Lhrdbfw_1687
.Lhrdbfw_1556:
	xorl	%edx, %edx
.Lhrdbfw_1553:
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
.Lhrdbfw_1679:
	xorl	%eax, %eax
	ret
.Lhrdbfw_1685:
	movq	%rdx, 272(%rsp)
	shrq	$32, %rdx
	jne	.Lhrdbfw_1566
	movl	$1, 560(%rsp)
	movl	$1, %r8d
	movl	$-1074, %eax
	testl	%r9d, %r9d
	jne	.Lhrdbfw_1560
.Lhrdbfw_1567:
	movl	$1074, %edx
	leaq	272(%rsp), %rbx
	jmp	.Lhrdbfw_1577
.Lhrdbfw_1682:
	leaq	80(%rsp), %rax
	testb	$1, %r12b
	je	.Lhrdbfw_1586
	movl	$0, (%rax,%r12,4)
	addq	$1, %r12
	cmpl	$48, %r12d
	je	.Lhrdbfw_1587
.Lhrdbfw_1586:
	movl	$0, (%rax,%r12,4)
	movl	$0, 4(%rax,%r12,4)
	addq	$2, %r12
	cmpl	$48, %r12d
	jne	.Lhrdbfw_1586
.Lhrdbfw_1587:
	movl	$48, %r13d
.Lhrdbfw_1618:
	movl	80(%rsp), %eax
	subl	$1, %r13d
.Lhrdbfw_1599:
	movl	%eax, 80(%rsp)
	movl	%r13d, %eax
	movl	$1, %r8d
	leaq	69(%rsp), %r10
	movl	80(%rsp,%rax,4), %ecx
	movl	$3435973837, %r9d
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbfw_1600:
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
	ja	.Lhrdbfw_1600
	leal	-1(%r11), %r10d
	leaq	576(%rsp), %rax
	movl	%r11d, %r9d
	movq	%rax, %r8
	movl	%r10d, %ecx
	jmp	.Lhrdbfw_1602
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1688:
	movl	%ecx, %edx
	movzbl	70(%rsp,%rdx), %edx
.Lhrdbfw_1602:
	subl	$1, %ecx
	movb	%dl, (%r8)
	addq	$1, %r8
	cmpl	$-1, %ecx
	jne	.Lhrdbfw_1688
	testl	%r13d, %r13d
	je	.Lhrdbfw_1603
	movq	%r15, 56(%rsp)
	leaq	80(%rsp), %r12
	leal	-1(%r13), %edx
	movl	$3435973837, %r9d
	movq	%r11, 48(%rsp)
	leaq	(%r12,%rdx,4), %rbx
	movq	%rax, 40(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbfw_1605:
	movl	%r10d, %r15d
	movl	(%rbx), %edx
	addl	$9, %r10d
	movl	%r10d, %ecx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbfw_1604:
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
	jne	.Lhrdbfw_1604
	leaq	-4(%rbx), %rdx
	cmpq	%rbx, %r12
	je	.Lhrdbfw_1689
	movq	%rdx, %rbx
	jmp	.Lhrdbfw_1605
.Lhrdbfw_1689:
	movq	48(%rsp), %r11
	leal	0(%r13,%r13,8), %r9d
	movq	56(%rsp), %r15
	movq	40(%rsp), %rax
	addl	%r11d, %r9d
	cmpl	%r9d, %edi
	jnb	.Lhrdbfw_1669
.Lhrdbfw_1606:
	movl	%r9d, %ecx
	subl	%edi, %ecx
	testl	%edi, %edi
	jne	.Lhrdbfw_1609
	leal	(%rcx,%r15), %edx
	cmpl	%edx, %r14d
	jb	.Lhrdbfw_1556
	xorl	%r11d, %r11d
	testq	%r15, %r15
	je	.Lhrdbfw_1610
	movb	$45, (%rsi)
	movl	$1, %r11d
.Lhrdbfw_1610:
	movl	%ecx, %r8d
	movl	%r11d, %r10d
	addq	%rax, %r8
	subl	%eax, %r10d
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1612:
	movzbl	(%rax), %ebx
	leal	(%r10,%rax), %edx
	addq	$1, %rax
	movb	%bl, (%rsi,%rdx)
	cmpq	%rax, %r8
	jne	.Lhrdbfw_1612
	leal	(%rcx,%r11), %edx
	testl	%edi, %edi
	je	.Lhrdbfw_1553
	jmp	.Lhrdbfw_1613
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1603:
	cmpl	%r11d, %edi
	jb	.Lhrdbfw_1606
.Lhrdbfw_1669:
	leal	2(%rdi,%r15), %edx
	cmpl	%edx, %r14d
	jb	.Lhrdbfw_1556
	testq	%r15, %r15
	jne	.Lhrdbfw_1628
	movq	%rsi, %r8
	movl	$1, %edx
.Lhrdbfw_1608:
	movb	$48, (%r8)
.Lhrdbfw_1613:
	cmpl	%r9d, %edi
	movl	%r9d, %r10d
	leal	1(%rdx), %r8d
	movl	%edx, %eax
	cmovbe	%edi, %r10d
	movb	$46, (%rsi,%rax)
	subl	%r10d, %edi
	je	.Lhrdbfw_1614
	leal	1(%rdi,%rdx), %ecx
	movl	%r8d, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_1615:
	movl	%eax, %edx
	addl	$1, %eax
	movb	$48, (%rsi,%rdx)
	cmpl	%eax, %ecx
	jne	.Lhrdbfw_1615
	addl	%edi, %r8d
.Lhrdbfw_1614:
	subl	%r10d, %r9d
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1616:
	leal	(%rax,%r9), %ecx
	leal	(%r8,%rax), %edx
	addl	$1, %eax
	movzbl	576(%rsp,%rcx), %ecx
	movb	%cl, (%rsi,%rdx)
	cmpl	%r10d, %eax
	jb	.Lhrdbfw_1616
	leal	(%r10,%r8), %edx
	jmp	.Lhrdbfw_1553
.Lhrdbfw_1596:
	testl	%eax, %eax
	jne	.Lhrdbfw_1690
	xorl	%r13d, %r13d
	jmp	.Lhrdbfw_1599
.Lhrdbfw_1681:
	negl	%edx
.Lhrdbfw_1577:
	movq	%rbx, %rcx
	call	hrdbfw_local_bn_shr_round
	movl	560(%rsp), %r9d
	cmpl	$3, %eax
	je	.Lhrdbfw_1579
	cmpl	$2, %eax
	jne	.Lhrdbfw_1578
	testb	$1, 272(%rsp)
	je	.Lhrdbfw_1578
.Lhrdbfw_1579:
	testl	%r9d, %r9d
	je	.Lhrdbfw_1622
	movl	%r9d, %edx
	movq	%rbx, %rcx
	movl	$1, %eax
	leaq	(%rbx,%rdx,4), %r8
.Lhrdbfw_1583:
	movl	(%rcx), %r10d
	addq	$4, %rcx
	addq	%r10, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %r8
	jne	.Lhrdbfw_1583
	testq	%rax, %rax
	je	.Lhrdbfw_1578
	addl	$1, %r9d
.Lhrdbfw_1582:
	movl	%r9d, 560(%rsp)
	movl	$1, 272(%rsp,%rdx,4)
	jmp	.Lhrdbfw_1578
.Lhrdbfw_1628:
	movl	$1, %ecx
.Lhrdbfw_1607:
	movb	$45, (%rsi)
	leaq	1(%rsi), %r8
	movl	$2, %edx
	movl	$1, %r11d
.Lhrdbfw_1611:
	cmpl	%r9d, %edi
	jnb	.Lhrdbfw_1608
	jmp	.Lhrdbfw_1610
.Lhrdbfw_1563:
	leal	1(%rax), %edx
	cmpl	%edx, %r14d
	jb	.Lhrdbfw_1556
	movb	$48, (%rsi,%rax)
	jmp	.Lhrdbfw_1553
.Lhrdbfw_1687:
	movl	%eax, %edx
	movb	$48, (%rsi,%rdx)
	leal	2(%rax), %edx
	addl	$1, %eax
	movb	$46, (%rsi,%rax)
	movl	%edx, %eax
.Lhrdbfw_1564:
	movl	%eax, %ecx
	addl	$1, %eax
	movb	$48, (%rsi,%rcx)
	cmpl	%r8d, %eax
	jne	.Lhrdbfw_1564
	addl	%edi, %edx
	jmp	.Lhrdbfw_1553
.Lhrdbfw_1622:
	movl	$1, %r9d
	xorl	%edx, %edx
	jmp	.Lhrdbfw_1582
.Lhrdbfw_1566:
	movl	$2, 560(%rsp)
	testl	%r9d, %r9d
	je	.Lhrdbfw_1567
	movl	$2, %r8d
	movl	$-1074, %eax
	jmp	.Lhrdbfw_1560
.Lhrdbfw_1684:
	movl	%eax, 80(%rsp,%r12,4)
	addq	$1, %r12
	movl	%r12d, %eax
	jmp	.Lhrdbfw_1591
.Lhrdbfw_1690:
	movl	%eax, %r13d
	jmp	.Lhrdbfw_1618
.Lhrdbfw_1609:
	leal	1(%r9,%r15), %edx
	cmpl	%edx, %r14d
	jb	.Lhrdbfw_1556
	testq	%r15, %r15
	jne	.Lhrdbfw_1607
	movq	%rsi, %r8
	movl	$1, %edx
	xorl	%r11d, %r11d
	jmp	.Lhrdbfw_1611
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
	ja	.Lhrdbfw_1694
	movq	%xmm2, %rbx
	movq	%xmm2, 40(%rsp)
	movabs	$9218868437227405312, %rdx
	movq	%rbx, %rax
	andq	%rdx, %rax
	cmpq	%rdx, %rax
	je	.Lhrdbfw_1694
	movabs	$4503599627370495, %rdx
	movq	%rcx, %r14
	andq	%rbx, %rdx
	movq	%rdx, 56(%rsp)
	testq	%rax, %rax
	je	.Lhrdbfw_1987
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
.Lhrdbfw_1698:
	movl	%edx, 80(%rsp)
	movl	$340, %r9d
	xorl	%esi, %esi
	leaq	80(%rsp), %rbx
	movl	%eax, 84(%rsp)
	movl	%r10d, 368(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbfw_1701:
	testl	%r10d, %r10d
	je	.Lhrdbfw_1704
	movl	%r10d, %edx
	movq	%rbx, %r8
	xorl	%eax, %eax
	leaq	(%rbx,%rdx,4), %r11
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1702:
	movl	(%r8), %edi
	addq	$4, %r8
	leaq	(%rdi,%rdi,4), %rdi
	addq	%rdi, %rax
	movl	%eax, -4(%r8)
	shrq	$32, %rax
	cmpq	%r11, %r8
	jne	.Lhrdbfw_1702
	testq	%rax, %rax
	je	.Lhrdbfw_1704
	movl	%eax, 80(%rsp,%rdx,4)
	addl	$1, %r10d
	movl	$1, %esi
.Lhrdbfw_1704:
	subl	$1, %r9d
	jne	.Lhrdbfw_1701
	testb	%sil, %sil
	je	.Lhrdbfw_1708
	movl	%r10d, 368(%rsp)
.Lhrdbfw_1708:
	testl	%ecx, %ecx
	js	.Lhrdbfw_1709
	movl	%ecx, %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_bn_shl
	movl	368(%rsp), %edx
.Lhrdbfw_1710:
	movabs	$19342813113834067, %rsi
	xorl	%edi, %edi
	xorl	%r11d, %r11d
	movl	%edi, %r10d
	cmpl	$1, %edx
	je	.Lhrdbfw_1722
	.p2align 4
	.p2align 3
.Lhrdbfw_1726:
	cmpl	$80, %edi
	je	.Lhrdbfw_1718
	leal	-1(%rdx), %r8d
	testl	%edx, %edx
	je	.Lhrdbfw_1988
	movl	%r8d, %ecx
	movl	%edx, %r13d
	movl	80(%rsp,%rcx,4), %eax
.Lhrdbfw_1731:
	leaq	(%rbx,%rcx,4), %r9
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_1720
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1989:
	movl	%r8d, %eax
	movl	80(%rsp,%rax,4), %eax
.Lhrdbfw_1720:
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
	jne	.Lhrdbfw_1989
	movl	%ecx, %r8d
	cmpl	$1, %r13d
	je	.Lhrdbfw_1990
	leal	-1(%r13), %edx
	movq	%rdx, %rax
	leaq	(%rbx,%rdx,4), %rcx
	jmp	.Lhrdbfw_1723
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1725:
	subq	$4, %rcx
	movl	$1, %r11d
	cmpl	$1, %eax
	je	.Lhrdbfw_1846
	subl	$1, %eax
.Lhrdbfw_1723:
	movl	(%rcx), %r9d
	movl	%r13d, %edx
	movl	%eax, %r13d
	testl	%r9d, %r9d
	je	.Lhrdbfw_1725
	movl	%r8d, 1296(%rsp,%rdi,4)
	addq	$1, %rdi
.Lhrdbfw_1995:
	movl	%edi, %r10d
	cmpl	$1, %edx
	jne	.Lhrdbfw_1726
.Lhrdbfw_1722:
	movl	80(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1991
	movl	$1, %r13d
	cmpl	$80, %r10d
	je	.Lhrdbfw_1992
	xorl	%r8d, %r8d
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_1731
.Lhrdbfw_1991:
	testb	%r11b, %r11b
	je	.Lhrdbfw_1728
	movl	$1, 368(%rsp)
.Lhrdbfw_1728:
	testl	%r10d, %r10d
	jne	.Lhrdbfw_1730
	testl	%r12d, %r12d
	je	.Lhrdbfw_1699
	leal	2(%r12), %eax
	cmpl	%eax, 24(%rbp)
	jnb	.Lhrdbfw_1993
.Lhrdbfw_1694:
	xorl	%eax, %eax
.Lhrdbfw_1691:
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
.Lhrdbfw_1987:
	testq	%rdx, %rdx
	jne	.Lhrdbfw_1994
	testl	%r12d, %r12d
	je	.Lhrdbfw_1699
	leal	2(%r12), %eax
	cmpl	%eax, 24(%rbp)
	jb	.Lhrdbfw_1694
	movl	$11824, %r11d
	leaq	2(%rcx), %rdx
	movw	%r11w, (%rcx)
	leaq	(%rdx,%r12), %rcx
	andl	$1, %r12d
	je	.Lhrdbfw_1700
	movb	$48, (%rdx)
	leaq	3(%r14), %rdx
	cmpq	%rdx, %rcx
	je	.Lhrdbfw_1691
.Lhrdbfw_1700:
	movb	$48, (%rdx)
	addq	$2, %rdx
	movb	$48, -1(%rdx)
	cmpq	%rdx, %rcx
	jne	.Lhrdbfw_1700
	jmp	.Lhrdbfw_1691
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1846:
	movl	%r8d, 1296(%rsp,%rdi,4)
	movl	$1, %edx
	addq	$1, %rdi
	jmp	.Lhrdbfw_1995
.Lhrdbfw_1994:
	movq	56(%rsp), %rax
	movl	%eax, %edx
	shrq	$32, %rax
	jne	.Lhrdbfw_1996
	movl	$-1074, 72(%rsp)
	xorl	%eax, %eax
	movl	$-734, %ecx
	movl	$1, %r10d
	jmp	.Lhrdbfw_1698
.Lhrdbfw_1988:
	leaq	1296(%rsp), %rax
	testb	$1, %dil
	je	.Lhrdbfw_1717
	movl	$0, (%rax,%rdi,4)
	addq	$1, %rdi
	cmpl	$80, %edi
	je	.Lhrdbfw_1718
.Lhrdbfw_1717:
	movl	$0, (%rax,%rdi,4)
	movl	$0, 4(%rax,%rdi,4)
	addq	$2, %rdi
	cmpl	$80, %edi
	jne	.Lhrdbfw_1717
.Lhrdbfw_1718:
	testb	%r11b, %r11b
	je	.Lhrdbfw_1732
	movl	%edx, 368(%rsp)
.Lhrdbfw_1732:
	movl	$80, %r10d
.Lhrdbfw_1730:
	leal	-1(%r10), %eax
	movl	$1, %ecx
	movl	$3435973837, %ebx
	movl	1296(%rsp,%rax,4), %edx
	movq	%rax, %r9
	leaq	991(%rsp), %rsi
.Lhrdbfw_1735:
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
	ja	.Lhrdbfw_1735
	leaq	1616(%rsp), %rbx
	leal	-1(%r11), %esi
	movl	%r11d, 76(%rsp)
	movq	%rbx, 64(%rsp)
	movq	%rbx, %rcx
	movl	%esi, %edx
	jmp	.Lhrdbfw_1737
.Lhrdbfw_1997:
	movl	%edx, %eax
	movzbl	992(%rsp,%rax), %eax
.Lhrdbfw_1737:
	subl	$1, %edx
	movb	%al, (%rcx)
	addq	$1, %rcx
	cmpl	$-1, %edx
	jne	.Lhrdbfw_1997
	testl	%r9d, %r9d
	je	.Lhrdbfw_1738
	leaq	1296(%rsp), %r13
	leal	-2(%r10), %eax
	movl	$3435973837, %ebx
	leaq	0(%r13,%rax,4), %rdi
.Lhrdbfw_1740:
	movl	%esi, %r9d
	movl	(%rdi), %edx
	addl	$9, %esi
	movl	%esi, %ecx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbfw_1739:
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
	jne	.Lhrdbfw_1739
	leaq	-4(%rdi), %rax
	cmpq	%r13, %rdi
	je	.Lhrdbfw_1998
	movq	%rax, %rdi
	jmp	.Lhrdbfw_1740
.Lhrdbfw_1998:
	leal	-9(%r10,%r10,8), %eax
	addl	%r11d, %eax
	movl	%eax, 76(%rsp)
.Lhrdbfw_1738:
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
.Lhrdbfw_1742:
	testl	%r10d, %r10d
	je	.Lhrdbfw_1745
	movl	%r10d, %edx
	movq	%rsi, %rcx
	xorl	%eax, %eax
	leaq	(%rsi,%rdx,4), %r8
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1743:
	movl	(%rcx), %r9d
	addq	$4, %rcx
	leaq	(%r9,%r9,4), %r9
	addq	%r9, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %r8
	jne	.Lhrdbfw_1743
	testq	%rax, %rax
	je	.Lhrdbfw_1745
	movl	%eax, 384(%rsp,%rdx,4)
	addl	$1, %r10d
	movl	$1, %edi
.Lhrdbfw_1745:
	subl	$1, %ebx
	jne	.Lhrdbfw_1742
	testb	%dil, %dil
	je	.Lhrdbfw_1749
	movl	%r10d, 672(%rsp)
.Lhrdbfw_1749:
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
	je	.Lhrdbfw_1750
	movl	$340, %r11d
	xorl	%r15d, %r15d
	movl	$2, %esi
	movabs	$18014398509481983, %rax
	movq	%rax, 688(%rsp)
	leaq	688(%rsp), %r10
	movl	$2, 976(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbfw_1751:
	testl	%esi, %esi
	je	.Lhrdbfw_1754
	movl	%esi, %edx
	movq	%r10, %rcx
	xorl	%eax, %eax
	leaq	(%r10,%rdx,4), %r8
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1752:
	movl	(%rcx), %r9d
	addq	$4, %rcx
	leaq	(%r9,%r9,4), %r9
	addq	%r9, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %r8
	jne	.Lhrdbfw_1752
	testq	%rax, %rax
	je	.Lhrdbfw_1754
	movl	%eax, 688(%rsp,%rdx,4)
	movl	%r13d, %r15d
	addl	$1, %esi
.Lhrdbfw_1754:
	subl	$1, %r11d
	jne	.Lhrdbfw_1751
	testb	%r15b, %r15b
	je	.Lhrdbfw_1758
	movl	%esi, 976(%rsp)
.Lhrdbfw_1758:
	movl	72(%rsp), %edx
	addl	$338, %edx
.Lhrdbfw_1981:
	movq	%r10, %rcx
	leaq	992(%rsp), %rsi
	call	hrdbfw_local_bn_shl
	cmpl	$1, 76(%rsp)
	je	.Lhrdbfw_1760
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
.Lhrdbfw_1799:
	movq	64(%rsp), %rdx
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1771:
	movzbl	(%rdx), %eax
	leaq	(%rcx,%rcx,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rcx
	cmpq	%rdi, %rdx
	jne	.Lhrdbfw_1771
	cmpb	$53, (%rdi)
	ja	.Lhrdbfw_1772
	je	.Lhrdbfw_1999
.Lhrdbfw_1773:
	movl	%r14d, %r8d
	cmpq	$9, %rcx
	ja	.Lhrdbfw_1851
.Lhrdbfw_2010:
	movl	%ecx, %eax
	xorl	%edx, %edx
	movl	$1, %r10d
.Lhrdbfw_1776:
	movl	%eax, 992(%rsp)
	xorl	%r11d, %r11d
	xorl	%r15d, %r15d
	movl	%edx, 996(%rsp)
	movl	%r10d, 1280(%rsp)
	testl	%r8d, %r8d
	je	.Lhrdbfw_1779
	.p2align 4
	.p2align 3
.Lhrdbfw_1778:
	testl	%r10d, %r10d
	je	.Lhrdbfw_1782
	movl	%r10d, %r9d
	movq	%rsi, %rdx
	xorl	%eax, %eax
	leaq	(%rsi,%r9,4), %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1780:
	movl	(%rdx), %r12d
	addq	$4, %rdx
	leaq	(%r12,%r12,4), %r12
	addq	%r12, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rdx, %rcx
	jne	.Lhrdbfw_1780
	testq	%rax, %rax
	je	.Lhrdbfw_1782
	movl	%eax, 992(%rsp,%r9,4)
	addl	$1, %r10d
	movl	$1, %r15d
.Lhrdbfw_1782:
	addl	$1, %r11d
	cmpl	%r11d, %r8d
	jne	.Lhrdbfw_1778
	testb	%r15b, %r15b
	je	.Lhrdbfw_1779
	movl	%r10d, 1280(%rsp)
.Lhrdbfw_1779:
	movl	%r8d, %edx
	movq	%rsi, %rcx
	call	hrdbfw_local_bn_shl
	movl	1280(%rsp), %eax
	cmpl	%ebx, %eax
	jne	.Lhrdbfw_1985
	leal	-1(%rbx), %edx
	jmp	.Lhrdbfw_1790
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1792:
	movl	%edx, %ecx
	subl	$1, %edx
	movl	688(%rsp,%rcx,4), %r15d
	cmpl	%r15d, 992(%rsp,%rcx,4)
	jne	.Lhrdbfw_1985
.Lhrdbfw_1790:
	cmpl	$-1, %edx
	jne	.Lhrdbfw_1792
	movl	72(%rsp), %ecx
	xorl	%edx, %edx
	cmpl	%ecx, %eax
	jne	.Lhrdbfw_1793
.Lhrdbfw_1789:
	subl	$1, %eax
	jmp	.Lhrdbfw_1794
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1797:
	movl	%eax, %ecx
	subl	$1, %eax
	movl	384(%rsp,%rcx,4), %r15d
	cmpl	%r15d, 992(%rsp,%rcx,4)
	jne	.Lhrdbfw_2000
.Lhrdbfw_1794:
	cmpl	$-1, %eax
	jne	.Lhrdbfw_1797
	xorl	%eax, %eax
.Lhrdbfw_1796:
	testl	%eax, %eax
	sete	%al
.Lhrdbfw_1795:
	testl	%edx, %edx
	je	.Lhrdbfw_1793
	testb	%al, %al
	jne	.Lhrdbfw_1793
.Lhrdbfw_1788:
	addl	$1, %r13d
	subl	$1, %r14d
	addq	$1, %rdi
	cmpl	$18, %r13d
	je	.Lhrdbfw_1971
	movl	76(%rsp), %eax
	cmpl	%eax, %r13d
	jb	.Lhrdbfw_1799
.Lhrdbfw_1971:
	movl	52(%rsp), %ebx
	movq	16(%rbp), %r14
	movl	40(%rbp), %r12d
.Lhrdbfw_1760:
	movl	76(%rsp), %eax
	movl	$17, %r13d
	cmpl	%r13d, %eax
	cmovbe	%eax, %r13d
.Lhrdbfw_1801:
	movq	64(%rsp), %rdx
	movl	%r13d, %r9d
	xorl	%ecx, %ecx
	leaq	(%rdx,%r9), %r10
.Lhrdbfw_1802:
	movzbl	(%rdx), %eax
	leaq	(%rcx,%rcx,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rcx
	cmpq	%rdx, %r10
	jne	.Lhrdbfw_1802
	movl	76(%rsp), %eax
	cmpl	%eax, %r13d
	jnb	.Lhrdbfw_1803
	cmpb	$53, 1616(%rsp,%r9)
	ja	.Lhrdbfw_1804
	jne	.Lhrdbfw_1803
	testb	$1, %cl
	jne	.Lhrdbfw_1804
	movl	76(%rsp), %edi
	leal	1(%r13), %eax
	cmpl	%edi, %eax
	jnb	.Lhrdbfw_1803
	movq	64(%rsp), %r15
	leal	-2(%rdi), %eax
	subl	%r13d, %eax
	leaq	(%r15,%r9), %rdx
	leaq	1(%r15,%r9), %r9
	addq	%r9, %rax
	jmp	.Lhrdbfw_1805
.Lhrdbfw_2001:
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.Lhrdbfw_1803
.Lhrdbfw_1805:
	cmpb	$48, 1(%rdx)
	je	.Lhrdbfw_2001
.Lhrdbfw_1804:
	addq	$1, %rcx
.Lhrdbfw_1803:
	movabs	$-3689348814741910323, %r10
	xorl	%r9d, %r9d
.Lhrdbfw_1806:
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
	ja	.Lhrdbfw_1806
	movl	76(%rsp), %ecx
	cmpl	%r9d, %r13d
	jb	.Lhrdbfw_1807
	subl	$341, %ecx
	movl	%r11d, %r10d
.Lhrdbfw_1808:
	movq	64(%rsp), %rsi
	movl	%r9d, %r11d
	addq	%rsi, %r11
	movq	%rsi, %rdx
	addl	%esi, %r10d
	jmp	.Lhrdbfw_1810
.Lhrdbfw_2002:
	movl	%r10d, %eax
	subl	%edx, %eax
	movzbl	992(%rsp,%rax), %eax
.Lhrdbfw_1810:
	movb	%al, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %r11
	jne	.Lhrdbfw_2002
	cmpl	$1, %r9d
	je	.Lhrdbfw_1811
.Lhrdbfw_2004:
	leal	-1(%r9), %edx
	cmpb	$48, 1616(%rsp,%rdx)
	movq	%rdx, %rax
	jne	.Lhrdbfw_2003
	movl	%eax, %r9d
	cmpl	$1, %r9d
	jne	.Lhrdbfw_2004
.Lhrdbfw_1811:
	leal	1(%rcx,%r12), %r10d
	testl	%r10d, %r10d
	jle	.Lhrdbfw_1814
.Lhrdbfw_1815:
	cmpb	$48, 1616(%rsp)
	movl	$1, %edx
	jne	.Lhrdbfw_1818
	testl	%ecx, %ecx
	jns	.Lhrdbfw_2005
	testl	%r12d, %r12d
	jne	.Lhrdbfw_1830
	movl	24(%rbp), %eax
	testl	%eax, %eax
	jg	.Lhrdbfw_1980
	jmp	.Lhrdbfw_1694
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1858:
	movl	%eax, %edx
.Lhrdbfw_1826:
	cmpl	$1, %edx
	je	.Lhrdbfw_1815
	leal	-1(%rdx), %r8d
	cmpb	$48, 1616(%rsp,%r8)
	movq	%r8, %rax
	je	.Lhrdbfw_1858
.Lhrdbfw_1818:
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
	jns	.Lhrdbfw_2006
	cmpl	%eax, %r9d
	jge	.Lhrdbfw_1694
	movb	$45, (%r14)
	leaq	1(%r14), %r9
	movl	$2, %eax
	movl	$1, %ebx
.Lhrdbfw_1835:
	testl	%ecx, %ecx
	js	.Lhrdbfw_1836
.Lhrdbfw_1829:
	leal	1(%rcx), %r9d
	xorl	%eax, %eax
	movslq	%r9d, %r9
.Lhrdbfw_1838:
	leal	(%rbx,%rax), %r8d
	movl	$48, %r10d
	cmpl	%edx, %eax
	jnb	.Lhrdbfw_1837
	movq	64(%rsp), %rsi
	movzbl	(%rsi,%rax), %r10d
.Lhrdbfw_1837:
	addq	$1, %rax
	movb	%r10b, (%r14,%r8)
	cmpq	%rax, %r9
	jne	.Lhrdbfw_1838
	leal	1(%rbx,%rcx), %eax
.Lhrdbfw_1839:
	testl	%r12d, %r12d
	je	.Lhrdbfw_1691
.Lhrdbfw_1840:
	movl	%eax, %r8d
	addl	$1, %r12d
	movl	%eax, %r10d
	movb	$46, (%r14,%r8)
	leal	(%r12,%rcx), %r11d
	leal	1(%rcx), %r8d
	subl	%ecx, %r10d
	jmp	.Lhrdbfw_1842
.Lhrdbfw_2008:
	cmpl	%edx, %r8d
	jnb	.Lhrdbfw_1860
	movslq	%r8d, %r9
	movzbl	1616(%rsp,%r9), %r9d
.Lhrdbfw_1841:
	addl	$1, %r8d
	movb	%r9b, (%r14,%rcx)
	cmpl	%r8d, %r11d
	je	.Lhrdbfw_2007
.Lhrdbfw_1842:
	leal	(%r10,%r8), %ecx
	testl	%r8d, %r8d
	jns	.Lhrdbfw_2008
.Lhrdbfw_1860:
	movl	$48, %r9d
	jmp	.Lhrdbfw_1841
.Lhrdbfw_1999:
	testb	$1, %cl
	jne	.Lhrdbfw_1772
	movl	76(%rsp), %edx
	leal	1(%r13), %eax
	cmpl	%edx, %eax
	jnb	.Lhrdbfw_1773
	leal	-2(%r14), %eax
	leaq	1(%rdi,%rax), %rdx
	movq	%rdi, %rax
	jmp	.Lhrdbfw_1774
.Lhrdbfw_2009:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbfw_1773
.Lhrdbfw_1774:
	cmpb	$48, 1(%rax)
	je	.Lhrdbfw_2009
.Lhrdbfw_1772:
	addq	$1, %rcx
	movl	%r14d, %r8d
	cmpq	$9, %rcx
	jbe	.Lhrdbfw_2010
.Lhrdbfw_1851:
	movq	%rcx, %rdx
	movl	$1, %r10d
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1775:
	movabs	$-3689348814741910323, %rax
	movq	%rdx, %r9
	addl	$1, %r10d
	mulq	%rdx
	shrq	$3, %rdx
	cmpq	$99, %r9
	ja	.Lhrdbfw_1775
	cmpl	%r10d, %r13d
	jnb	.Lhrdbfw_1777
	movabs	$-3689348814741910323, %rax
	leal	1(%r14), %r8d
	mulq	%rcx
	movq	%rdx, %rcx
	shrq	$3, %rcx
.Lhrdbfw_1777:
	movl	%ecx, %eax
	shrq	$32, %rcx
	movl	%ecx, %edx
	je	.Lhrdbfw_1852
	movl	$2, %r10d
	jmp	.Lhrdbfw_1776
.Lhrdbfw_1985:
	movl	72(%rsp), %ecx
	jb	.Lhrdbfw_2011
	cmpl	%ecx, %eax
	je	.Lhrdbfw_1854
	jnb	.Lhrdbfw_1788
.Lhrdbfw_1970:
	movl	52(%rsp), %ebx
	movq	16(%rbp), %r14
	movl	40(%rbp), %r12d
	jmp	.Lhrdbfw_1801
.Lhrdbfw_1793:
	testb	$1, 56(%rsp)
	jne	.Lhrdbfw_1788
	jmp	.Lhrdbfw_1970
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2011:
	movl	$-1, %edx
	cmpl	%ecx, %eax
	je	.Lhrdbfw_1789
	jmp	.Lhrdbfw_1788
.Lhrdbfw_2000:
	jnb	.Lhrdbfw_1855
	cmpl	$1, %edx
	je	.Lhrdbfw_1970
	movl	$-1, %eax
	jmp	.Lhrdbfw_1796
.Lhrdbfw_1854:
	movl	$1, %edx
	jmp	.Lhrdbfw_1789
.Lhrdbfw_1855:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1795
.Lhrdbfw_1699:
	movl	24(%rbp), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_1694
.Lhrdbfw_1980:
	movb	$48, (%r14)
	movl	$1, %eax
	jmp	.Lhrdbfw_1691
.Lhrdbfw_1709:
	movl	72(%rsp), %eax
	movl	$-340, %edx
	movq	%rbx, %rcx
	subl	%eax, %edx
	call	hrdbfw_local_bn_shr_round
	movl	368(%rsp), %edx
	cmpl	$1, %eax
	jbe	.Lhrdbfw_1710
	testl	%edx, %edx
	je	.Lhrdbfw_1845
	movl	%edx, %ecx
	movq	%rbx, %r8
	movl	$1, %eax
	leaq	(%rbx,%rcx,4), %r9
.Lhrdbfw_1713:
	movl	(%r8), %r10d
	addq	$4, %r8
	addq	%r10, %rax
	movl	%eax, -4(%r8)
	shrq	$32, %rax
	cmpq	%r9, %r8
	jne	.Lhrdbfw_1713
	testq	%rax, %rax
	je	.Lhrdbfw_1710
	addl	$1, %edx
.Lhrdbfw_1712:
	movl	%edx, 368(%rsp)
	movl	$1, 80(%rsp,%rcx,4)
	jmp	.Lhrdbfw_1710
.Lhrdbfw_2003:
	leal	(%rcx,%r12), %eax
	leal	1(%rax), %edx
	movl	%edx, %r10d
	testl	%edx, %edx
	jle	.Lhrdbfw_1814
	cmpl	%edx, %r9d
	jle	.Lhrdbfw_1857
	movslq	%edx, %r9
	cmpb	$52, 1616(%rsp,%r9)
	jbe	.Lhrdbfw_1826
	movq	64(%rsp), %rsi
	movl	%eax, %r9d
	addq	%rsi, %r9
.Lhrdbfw_1825:
	movzbl	(%r9), %r10d
	cmpb	$57, %r10b
	jne	.Lhrdbfw_2012
	subl	$1, %eax
	movb	$48, (%r9)
	subq	$1, %r9
	cmpl	$-1, %eax
	jne	.Lhrdbfw_1825
	movb	$49, 1616(%rsp)
	addl	$1, %ecx
	jmp	.Lhrdbfw_1826
.Lhrdbfw_1807:
	leal	-1(%r11), %eax
	subl	$340, %ecx
	movl	%r11d, %r9d
	movq	%rax, %r10
	movzbl	992(%rsp,%rax), %eax
	jmp	.Lhrdbfw_1808
.Lhrdbfw_1852:
	xorl	%edx, %edx
	movl	$1, %r10d
	jmp	.Lhrdbfw_1776
.Lhrdbfw_1750:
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
.Lhrdbfw_1762:
	testl	%r11d, %r11d
	je	.Lhrdbfw_1765
	movl	%r11d, %ecx
	movq	%r10, %r8
	xorl	%eax, %eax
	leaq	(%r10,%rcx,4), %r9
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_1763:
	movl	(%r8), %edi
	addq	$4, %r8
	leaq	(%rdi,%rdi,4), %rdi
	addq	%rdi, %rax
	movl	%eax, -4(%r8)
	shrq	$32, %rax
	cmpq	%r9, %r8
	jne	.Lhrdbfw_1763
	testq	%rax, %rax
	je	.Lhrdbfw_1765
	movl	%eax, 688(%rsp,%rcx,4)
	addl	$1, %r11d
	movl	$1, %r13d
.Lhrdbfw_1765:
	subl	$1, %esi
	jne	.Lhrdbfw_1762
	testb	%r13b, %r13b
	je	.Lhrdbfw_1981
	movl	%r11d, 976(%rsp)
	jmp	.Lhrdbfw_1981
.Lhrdbfw_1814:
	testl	%r10d, %r10d
	jne	.Lhrdbfw_1817
	cmpb	$52, 1616(%rsp)
	jbe	.Lhrdbfw_1817
	movl	%r12d, %ecx
	movb	$49, 1616(%rsp)
	movl	$1, %edx
	negl	%ecx
	jmp	.Lhrdbfw_1818
.Lhrdbfw_1817:
	movb	$48, 1616(%rsp)
	movl	$1, %edx
	xorl	%ecx, %ecx
.Lhrdbfw_1819:
	movl	$400, %eax
	cmpl	%eax, 24(%rbp)
	cmovle	24(%rbp), %eax
	testl	%r12d, %r12d
	je	.Lhrdbfw_2013
	leal	1(%rdx,%r12), %edx
	cmpl	%eax, %edx
	jg	.Lhrdbfw_1694
	movl	$1, %edx
	jmp	.Lhrdbfw_1829
.Lhrdbfw_2006:
	cmpl	%eax, %r9d
	jg	.Lhrdbfw_1694
	movq	%r14, %r9
	movl	$1, %eax
	jmp	.Lhrdbfw_1835
.Lhrdbfw_2007:
	addl	%r12d, %eax
	jmp	.Lhrdbfw_1691
.Lhrdbfw_1992:
	testb	%r11b, %r11b
	je	.Lhrdbfw_1732
	movl	$1, 368(%rsp)
	jmp	.Lhrdbfw_1732
.Lhrdbfw_1993:
	movl	$11824, %edx
	movw	%dx, (%r14)
	leaq	2(%r14), %rdx
	leaq	(%rdx,%r12), %rcx
	andl	$1, %r12d
	je	.Lhrdbfw_1734
	movb	$48, (%rdx)
	leaq	3(%r14), %rdx
	cmpq	%rdx, %rcx
	je	.Lhrdbfw_1691
.Lhrdbfw_1734:
	movb	$48, (%rdx)
	addq	$2, %rdx
	movb	$48, -1(%rdx)
	cmpq	%rdx, %rcx
	jne	.Lhrdbfw_1734
	jmp	.Lhrdbfw_1691
.Lhrdbfw_1836:
	movb	$48, (%r9)
	jmp	.Lhrdbfw_1839
.Lhrdbfw_1996:
	movl	$-1074, 72(%rsp)
	movl	$-734, %ecx
	movl	$2, %r10d
	jmp	.Lhrdbfw_1698
.Lhrdbfw_1990:
	movl	%ecx, 1296(%rsp,%rdi,4)
	addq	$1, %rdi
	movl	%edi, %r10d
	jmp	.Lhrdbfw_1722
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2013:
	cmpl	%eax, %edx
	jg	.Lhrdbfw_1694
	xorl	%ebx, %ebx
	movl	$1, %edx
	jmp	.Lhrdbfw_1829
.Lhrdbfw_2012:
	addl	$1, %r10d
	movb	%r10b, 1616(%rsp,%rax)
	jmp	.Lhrdbfw_1826
.Lhrdbfw_1857:
	movl	%r9d, %edx
	jmp	.Lhrdbfw_1818
.Lhrdbfw_1845:
	movl	$1, %edx
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_1712
.Lhrdbfw_1830:
	movl	$400, %eax
	cmpl	%eax, 24(%rbp)
	cmovle	24(%rbp), %eax
	leal	2(%r12), %edx
	cmpl	%eax, %edx
	jg	.Lhrdbfw_1694
	movb	$48, (%r14)
	movl	$1, %edx
	movl	$1, %eax
	jmp	.Lhrdbfw_1840
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2005:
	leal	1(%rcx), %edx
	jmp	.Lhrdbfw_1819
	.p2align 4
hrdbf_write_number_double.part.0:
	movzbl	13(%rdx), %r9d
	movl	$4, %eax
	cmpb	$17, %r9b
	ja	.Lhrdbfw_2021
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movq	%rdx, %rbx
	andq	$-16, %rsp
	subq	$448, %rsp
	cmpb	12(%rdx), %r9b
	jnb	.Lhrdbfw_2014
	leaq	48(%rsp), %rdi
	movl	$400, %edx
	movq	%rcx, %rsi
	movq	%rdi, %rcx
	call	hrdbf_fmt_harbour
	movl	%eax, %edx
	movl	$5, %eax
	testl	%edx, %edx
	je	.Lhrdbfw_2014
	movzbl	11(%rbx), %eax
	movl	%edx, 40(%rsp)
	movq	%rsi, %rcx
	movq	%rdi, 32(%rsp)
	movzwl	14(%rbx), %r9d
	movzbl	12(%rbx), %r8d
	movl	%eax, %edx
	call	hrdbfw_local_put_number.isra.0
.Lhrdbfw_2014:
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2021:
	ret
	.p2align 4
	.globl	hrdbf_write_char
hrdbf_write_char:
	cmpb	$67, 11(%rdx)
	movl	$3, %eax
	jne	.Lhrdbfw_2024
	movzwl	14(%rdx), %eax
	addq	%rax, %rcx
	movzbl	12(%rdx), %eax
	cmpq	%r9, %rax
	cmovbe	%rax, %r9
	testq	%r9, %r9
	je	.Lhrdbfw_2026
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2027:
	movzbl	(%r8,%rax), %r10d
	movb	%r10b, (%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %r9
	jne	.Lhrdbfw_2027
	movzbl	12(%rdx), %eax
.Lhrdbfw_2026:
	cmpq	%rax, %r9
	jnb	.Lhrdbfw_2029
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2028:
	movb	$32, (%rcx,%r9)
	movzbl	12(%rdx), %eax
	addq	$1, %r9
	cmpq	%rax, %r9
	jb	.Lhrdbfw_2028
.Lhrdbfw_2029:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2024:
	ret
	.p2align 4
	.globl	hrdbf_write_number_scaled
hrdbf_write_number_scaled:
	cmpb	$78, 11(%rdx)
	jne	.Lhrdbfw_2038
	jmp	hrdbf_write_number_scaled.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2038:
	movl	$3, %eax
	ret
	.p2align 4
	.globl	hrdbf_write_number_double
hrdbf_write_number_double:
	cmpb	$78, 11(%rdx)
	jne	.Lhrdbfw_2040
	jmp	hrdbf_write_number_double.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2040:
	movl	$3, %eax
	ret
	.p2align 4
	.globl	hrdbf_write_date
hrdbf_write_date:
	cmpb	$68, 11(%rdx)
	movl	$3, %r9d
	jne	.Lhrdbfw_2061
	movzwl	14(%rdx), %eax
	addq	%rcx, %rax
	testl	%r8d, %r8d
	je	.Lhrdbfw_2065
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
	ja	.Lhrdbfw_2061
	cmpl	$9999, %r8d
	jbe	.Lhrdbfw_2061
	testl	%r10d, %r10d
	je	.Lhrdbfw_2061
	movl	$3518437209, %r8d
	pushq	%rbx
	imulq	%r11, %r8
	shrq	$45, %r8
	cmpl	$12, %ecx
	je	.Lhrdbfw_2050
	movl	$1, %edx
	movl	$30, %ebx
	salq	%cl, %rdx
	testl	$2640, %edx
	jne	.Lhrdbfw_2046
	movl	$31, %ebx
	cmpl	$2, %ecx
	jne	.Lhrdbfw_2046
	movl	$28, %ebx
	testb	$3, %r8b
	je	.Lhrdbfw_2066
	.p2align 4
	.p2align 3
.Lhrdbfw_2046:
	movl	$5, %r9d
	cmpl	%r10d, %ebx
	jb	.Lhrdbfw_2041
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
.Lhrdbfw_2041:
	movl	%r9d, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2065:
	leaq	8(%rax), %rdx
.Lhrdbfw_2044:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_2044
	xorl	%r9d, %r9d
.Lhrdbfw_2061:
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2066:
	imull	$-1030792151, %r8d, %edx
	movl	$29, %ebx
	rorl	$2, %edx
	cmpl	$42949672, %edx
	ja	.Lhrdbfw_2046
	imull	$-1030792151, %r8d, %edx
	xorl	%ebx, %ebx
	rorl	$4, %edx
	cmpl	$10737419, %edx
	setb	%bl
	addl	$28, %ebx
	jmp	.Lhrdbfw_2046
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2050:
	movl	$31, %ebx
	jmp	.Lhrdbfw_2046
	.p2align 4
	.globl	hrdbf_write_logical
hrdbf_write_logical:
	cmpb	$76, 11(%rdx)
	movl	$3, %eax
	jne	.Lhrdbfw_2067
	cmpb	$1, %r8b
	movzwl	14(%rdx), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rcx,%rdx)
	xorl	%eax, %eax
.Lhrdbfw_2067:
	ret
	.p2align 4
	.globl	hrdbf_write_blank
hrdbf_write_blank:
	movzbl	11(%rdx), %eax
	movzwl	14(%rdx), %r8d
	leal	-67(%rax), %r9d
	cmpb	$1, %r9b
	jbe	.Lhrdbfw_2079
	andl	$-3, %eax
	cmpb	$76, %al
	jne	.Lhrdbfw_2078
.Lhrdbfw_2079:
	movzbl	12(%rdx), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_2077
	leaq	(%rcx,%r8), %rax
	leaq	1(%rcx,%r8), %rdx
	leal	-1(%r9), %ecx
	addq	%rcx, %rdx
	movq	%rdx, %rcx
	subq	%rax, %rcx
	andl	$1, %ecx
	je	.Lhrdbfw_2076
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	je	.Lhrdbfw_2077
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_2076:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_2076
.Lhrdbfw_2077:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2078:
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
	movq	$0, 48(%rcx)
	movq	$0, 56(%rcx)
	movl	$16842752, 36(%rcx)
	movb	$0, 40(%rcx)
	movl	$0, 32992(%rcx)
	movq	33000(%rcx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2095
	movq	$0, 33000(%rbx)
	call CloseHandle
	testl	%eax, %eax
	je	.Lhrdbfw_2101
.Lhrdbfw_2095:
	xorl	%esi, %esi
.Lhrdbfw_2094:
	movq	32960(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2092
	xorl	%edx, %edx
	movl	$32768, %r8d
	call VirtualFree
	testl	%eax, %eax
	je	.Lhrdbfw_2099
	movq	$0, 32960(%rbx)
	movq	$0, 32968(%rbx)
.Lhrdbfw_2092:
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2101:
	movl	$7, %esi
	jmp	.Lhrdbfw_2094
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2099:
	movl	$7, %esi
	addq	$40, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	ret
	.section .rdata,"dr"
.Lhrdbfw_C80:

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
	leaq	.Lhrdbfw_C80(%rip), %rdx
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
	movb	$0, 33008(%rcx)
	movb	$0, hrdbfw_local_fsink(%rip)
	call	hrdbf_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_2112
	xorl	%eax, %eax
	cmpl	$1, %esi
	movb	$0, 33008(%rbx)
	leaq	32960(%rbx), %rdx
	sete	%al
	leaq	33000(%rbx), %r9
	movq	%rdi, %rcx
	movb	$0, hrdbfw_local_fsink(%rip)
	movl	%eax, 32992(%rbx)
	leaq	32968(%rbx), %r8
	movl	%esi, 48(%rsp)
	movl	$0, 40(%rsp)
	movq	$33, 32(%rsp)
	movl	$0, hrdbfw_local_fsink_len(%rip)
	call	hrdbfw_snapshot
	movl	%eax, %esi
	testl	%eax, %eax
	je	.Lhrdbfw_2116
	leaq	33008(%rbx), %rcx
	leaq	33167(%rbx), %rax
	cmpq	%rax, %rcx
	jnb	.Lhrdbfw_2110
	leaq	hrdbfw_local_fsink(%rip), %rdx
	leaq	159(%rdx), %r9
	jmp	.Lhrdbfw_2109
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2111:
	addq	$1, %rdx
	movb	%r8b, (%rcx)
	addq	$1, %rcx
	cmpq	%r9, %rdx
	je	.Lhrdbfw_2110
.Lhrdbfw_2109:
	movzbl	(%rdx), %r8d
	testb	%r8b, %r8b
	jne	.Lhrdbfw_2111
.Lhrdbfw_2110:
	movb	$0, (%rcx)
	movq	%rbx, %rcx
	call	hrdbf_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_2112
.Lhrdbfw_2104:
	addq	$64, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2116:
	movq	32960(%rbx), %rdx
	movq	32968(%rbx), %r8
	movq	%rbx, %rcx
	call	hrdbf_open
	movl	%eax, %esi
	testl	%eax, %eax
	je	.Lhrdbfw_2104
	movq	%rbx, %rcx
	call	hrdbf_file_close
	testl	%eax, %eax
	je	.Lhrdbfw_2104
.Lhrdbfw_2112:
	addq	$64, %rsp
	movl	$7, %esi
	movl	%esi, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.section .rdata,"dr"
.Lhrdbfw_C81:

.byte 73,47,79,32,101,114,114,111,114,0
.Lhrdbfw_C82:

.byte 111,117,116,32,111,102,32,109,101,109,111,114,121,0
	.align 8
.Lhrdbfw_C83:

.byte 115,105,122,101,32,111,114,32,102,105,101,108,100,45,99,111,117,110,116,32,108,105,109,105,116,32,101,120,99,101,101,100,101,100,0
	.align 8
.Lhrdbfw_C84:

.byte 117,110,115,117,112,112,111,114,116,101,100,32,116,97,98,108,101,32,118,101,114,115,105,111,110,32,111,114,32,104,101,97,100,101,114,32,102,108,97,103,115,0
.Lhrdbfw_C85:

.byte 117,110,115,117,112,112,111,114,116,101,100,32,102,105,101,108,100,32,116,121,112,101,0
.Lhrdbfw_C86:

.byte 116,97,98,108,101,32,102,111,114,109,97,116,32,110,111,116,32,115,117,112,112,111,114,116,101,100,0
.Lhrdbfw_C87:

.byte 114,101,99,111,114,100,32,99,111,110,116,101,110,116,32,105,110,118,97,108,105,100,0
	.align 8
.Lhrdbfw_C88:

.byte 104,98,99,58,32,68,66,70,32,102,105,108,101,110,97,109,101,32,108,101,110,103,116,104,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbfw_C89:

.byte 104,98,99,58,32,68,66,70,32,102,105,108,101,110,97,109,101,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
.Lhrdbfw_C90:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C91:

.byte 104,98,99,58,32,68,66,70,32,111,112,101,110,32,109,111,100,101,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbfw_C92:

.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,108,111,110,103,101,114,32,116,104,97,110,32,54,51,32,99,104,97,114,97,99,116,101,114,115,10,0
	.align 8
.Lhrdbfw_C93:

.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,97,108,114,101,97,100,121,32,105,110,32,117,115,101,32,98,121,32,97,110,111,116,104,101,114,32,111,112,101,110,32,119,111,114,107,97,114,101,97,10,0
.Lhrdbfw_C94:

.byte 104,98,99,58,32,68,66,70,32,111,112,101,110,32,114,101,106,101,99,116,101,100,58,32,0
	.align 8
.Lhrdbfw_C95:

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
	je	.Lhrdbfw_2118
	leaq	hrdbf_wa_tab+40(%rip), %rcx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2120:
	cmpb	$0, (%rcx)
	je	.Lhrdbfw_2119
	addl	$1, %eax
	addq	$33880, %rcx
	cmpl	$8, %eax
	jne	.Lhrdbfw_2120
	leaq	.Lhrdbfw_C95(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2119:
	movl	%eax, hrdbf_wa_cur(%rip)
.Lhrdbfw_2118:
	leaq	-1(%rdx), %rax
	cmpq	$258, %rax
	ja	.Lhrdbfw_2212
	xorl	%ebx, %ebx
	jmp	.Lhrdbfw_2122
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2170:
	movq	%rsi, %rbx
.Lhrdbfw_2122:
	movzbl	(%r12,%rbx), %eax
	testb	%al, %al
	je	.Lhrdbfw_2213
	leaq	1(%rbx), %rsi
	movb	%al, 64(%rsp,%rbx)
	leaq	64(%rsp), %r13
	cmpq	%rsi, %rdx
	jne	.Lhrdbfw_2170
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %r14
	movq	%r10, 56(%rbp)
	movb	$0, 64(%rsp,%rdx)
	imulq	$33880, %rax, %rax
	leaq	33168(%r14,%rax), %rcx
	call	hrntx_file_close
	movq	56(%rbp), %r10
	testl	%eax, %eax
	jne	.Lhrdbfw_2214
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
	ja	.Lhrdbfw_2215
	sete	%dl
	xorl	%r8d, %r8d
	movzbl	%dl, %edx
	movl	%edx, 33800(%rax)
	xorl	%eax, %eax
	jmp	.Lhrdbfw_2127
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2126:
	cmpq	%r9, %rbx
	je	.Lhrdbfw_2216
.Lhrdbfw_2127:
	movzbl	(%r12,%rax), %edx
	movq	%rax, %r9
	addq	$1, %rax
	cmpb	$47, %dl
	je	.Lhrdbfw_2171
	cmpb	$92, %dl
	jne	.Lhrdbfw_2126
.Lhrdbfw_2171:
	movq	%rax, %r8
	cmpq	%r9, %rbx
	jne	.Lhrdbfw_2127
.Lhrdbfw_2216:
	cmpq	%rsi, %r8
	jnb	.Lhrdbfw_2128
	movq	%r8, %rax
	jmp	.Lhrdbfw_2130
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2173:
	movq	%rdx, %rax
.Lhrdbfw_2130:
	cmpb	$46, (%r12,%rax)
	leaq	1(%rax), %rdx
	cmove	%rax, %rsi
	cmpq	%rax, %rbx
	jne	.Lhrdbfw_2173
	imulq	$33880, %rcx, %rax
	movq	%rsi, 33528(%r14,%rax)
	testq	%rsi, %rsi
	je	.Lhrdbfw_2131
.Lhrdbfw_2168:
	imulq	$33880, %rcx, %rbx
	xorl	%edx, %edx
	addq	%r14, %rbx
	jmp	.Lhrdbfw_2133
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2218:
	leal	-97(%rax), %r11d
	leal	-32(%rax), %r9d
	cmpb	$26, %r11b
	cmovb	%r9d, %eax
	movb	%al, 33268(%rbx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	je	.Lhrdbfw_2217
.Lhrdbfw_2133:
	movzbl	(%r12,%rdx), %eax
	cmpb	$92, %al
	jne	.Lhrdbfw_2218
	movl	$47, %eax
	movb	%al, 33268(%rbx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	jne	.Lhrdbfw_2133
.Lhrdbfw_2217:
	testq	%r10, %r10
	je	.Lhrdbfw_2219
.Lhrdbfw_2135:
	xorl	%eax, %eax
	leaq	335(%rsp), %r9
	testq	%r15, %r15
	jne	.Lhrdbfw_2139
	jmp	.Lhrdbfw_2137
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2141:
	cmpq	$63, %rax
	je	.Lhrdbfw_2142
.Lhrdbfw_2139:
	movzbl	(%r10,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r11d
	leal	-32(%rdx), %r8d
	cmpb	$26, %r11b
	cmovb	%r8d, %edx
	movb	%dl, (%r9,%rax)
	cmpq	%rax, %r15
	jne	.Lhrdbfw_2141
.Lhrdbfw_2136:
	leaq	hrdbf_wa_tab(%rip), %rdx
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_2149
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2145:
	addq	$1, %r8
	addq	$33880, %rdx
	cmpq	$8, %r8
	je	.Lhrdbfw_2220
.Lhrdbfw_2149:
	cmpq	%r8, %rcx
	je	.Lhrdbfw_2145
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_2145
	cmpq	%r15, 33872(%rdx)
	jne	.Lhrdbfw_2145
	testq	%r15, %r15
	je	.Lhrdbfw_2146
	xorl	%eax, %eax
	leaq	336(%rsp), %r9
	jmp	.Lhrdbfw_2148
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2221:
	addq	$1, %rax
	cmpq	%rax, %r15
	je	.Lhrdbfw_2146
.Lhrdbfw_2148:
	movzbl	(%r9,%rax), %edi
	cmpb	%dil, 33804(%rdx,%rax)
	je	.Lhrdbfw_2221
	cmpq	%rax, %r15
	jne	.Lhrdbfw_2145
.Lhrdbfw_2146:
	leaq	.Lhrdbfw_C93(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2220:
	testq	%r15, %r15
	je	.Lhrdbfw_2154
	imulq	$33880, %rcx, %r8
	xorl	%eax, %eax
	leaq	336(%rsp), %r9
	addq	%r14, %r8
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2153:
	movzbl	(%r9,%rax), %edx
	movb	%dl, 33804(%r8,%rax)
	addq	$1, %rax
	cmpq	%rax, %r15
	jne	.Lhrdbfw_2153
.Lhrdbfw_2154:
	imulq	$33880, %rcx, %rcx
	movl	48(%rbp), %r8d
	movq	%r13, %rdx
	addq	%r14, %rcx
	movq	%r15, 33872(%rcx)
	call	hrdbf_file_open
	movl	hrdbf_wa_cur(%rip), %ebx
	testl	%eax, %eax
	jne	.Lhrdbfw_2222
	imulq	$33880, %rbx, %rax
	movl	33264(%r14,%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_2117
	leaq	4(%rsi), %rax
	cmpq	$259, %rax
	jbe	.Lhrdbfw_2223
.Lhrdbfw_2117:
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
.Lhrdbfw_2219:
	cmpq	%rsi, %r8
	jnb	.Lhrdbfw_2137
	movq	%rsi, %r15
	xorl	%eax, %eax
	leaq	335(%rsp), %r9
	subq	%r8, %r15
	leaq	(%r12,%r8), %r11
	jmp	.Lhrdbfw_2138
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2144:
	cmpq	$63, %rax
	je	.Lhrdbfw_2142
.Lhrdbfw_2138:
	movzbl	(%r11,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r8d
	cmpb	$26, %r10b
	cmovb	%r8d, %edx
	movb	%dl, (%r9,%rax)
	cmpq	%r15, %rax
	jne	.Lhrdbfw_2144
	jmp	.Lhrdbfw_2136
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2142:
	leaq	.Lhrdbfw_C92(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2223:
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
	je	.Lhrdbfw_2164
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
	je	.Lhrdbfw_2224
	call CloseHandle
.Lhrdbfw_2211:
	movl	hrdbf_wa_cur(%rip), %ebx
.Lhrdbfw_2164:
	imulq	$33880, %rbx, %rbx
	leaq	(%r14,%rbx), %r8
	movl	33800(%r8), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2165
	movl	$4, 33796(%r8)
	jmp	.Lhrdbfw_2117
.Lhrdbfw_2128:
	imulq	$33880, %rcx, %rax
	movq	%rsi, 33528(%r14,%rax)
	jmp	.Lhrdbfw_2168
.Lhrdbfw_2131:
	testq	%r10, %r10
	jne	.Lhrdbfw_2135
.Lhrdbfw_2137:
	xorl	%r15d, %r15d
	jmp	.Lhrdbfw_2136
.Lhrdbfw_2165:
	movq	%r13, %rdx
	leaq	33168(%r14,%rbx), %rcx
	movl	$1, %r9d
	call	hrntx_file_open
	movl	%eax, %edx
	movl	hrdbf_wa_cur(%rip), %eax
	testl	%edx, %edx
	jne	.Lhrdbfw_2166
	movl	%eax, %edx
	addq	$5, %rsi
	xorl	%eax, %eax
	imulq	$33880, %rdx, %rdx
	addq	%r14, %rdx
	movl	$1, 33796(%rdx)
.Lhrdbfw_2167:
	movzbl	0(%r13,%rax), %ecx
	movb	%cl, 33536(%rdx,%rax)
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.Lhrdbfw_2167
	jmp	.Lhrdbfw_2117
.Lhrdbfw_2224:
	call GetLastError
	subl	$2, %eax
	cmpl	$1, %eax
	jbe	.Lhrdbfw_2117
	jmp	.Lhrdbfw_2211
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2166:
	imulq	$33880, %rax, %rax
	movl	$3, 33796(%r14,%rax)
	jmp	.Lhrdbfw_2117
.Lhrdbfw_2213:
	leaq	.Lhrdbfw_C89(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2212:
	leaq	.Lhrdbfw_C88(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2215:
	leaq	.Lhrdbfw_C91(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2214:
	leaq	.Lhrdbfw_C90(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2222:
	imulq	$33880, %rbx, %rdx
	cmpb	$0, 33008(%r14,%rdx)
	je	.Lhrdbfw_2155
	leaq	33008(%r14,%rdx), %rbx
.Lhrdbfw_2156:
	cmpb	$0, (%rbx)
	jne	.Lhrdbfw_2157
	leaq	.Lhrdbfw_C87(%rip), %rbx
	cmpl	$5, %eax
	je	.Lhrdbfw_2157
	ja	.Lhrdbfw_2158
	leaq	.Lhrdbfw_C85(%rip), %rbx
	cmpl	$3, %eax
	je	.Lhrdbfw_2157
	leaq	.Lhrdbfw_C83(%rip), %rbx
	cmpl	$4, %eax
	je	.Lhrdbfw_2157
	leaq	.Lhrdbfw_C86(%rip), %rbx
	cmpl	$2, %eax
	jne	.Lhrdbfw_2157
	leaq	.Lhrdbfw_C84(%rip), %rbx
.Lhrdbfw_2157:
	leaq	.Lhrdbfw_C94(%rip), %rcx
	call	hrdbf_app_write
	movq	%rbx, %rcx
	call	hrdbf_app_write
	leaq	.Lhrdbfw_C80(%rip), %rcx
	call	hrdbf_app_write
	call	hrdbf_app_exit
.Lhrdbfw_2155:
	leaq	32800(%r14,%rdx), %rbx
	jmp	.Lhrdbfw_2156
.Lhrdbfw_2158:
	leaq	.Lhrdbfw_C81(%rip), %rbx
	cmpl	$7, %eax
	je	.Lhrdbfw_2157
	leaq	.Lhrdbfw_C86(%rip), %rbx
	cmpl	$8, %eax
	jne	.Lhrdbfw_2157
	leaq	.Lhrdbfw_C82(%rip), %rbx
	jmp	.Lhrdbfw_2157
	.p2align 4
	.globl	hrdbf_file_write_record
hrdbf_file_write_record:
	movl	32992(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2229
	cmpq	$0, 33000(%rcx)
	je	.Lhrdbfw_2229
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_2229
	testq	%rdx, %rdx
	je	.Lhrdbfw_2230
	movl	16(%rcx), %r8d
	movl	$1, %eax
	cmpq	%rdx, %r8
	jnb	.Lhrdbfw_2232
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2229:
	movl	$6, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2230:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2232:
	movzwl	34(%rcx), %r9d
	subq	$1, %rdx
	movzwl	32(%rcx), %eax
	movq	32960(%rcx), %r8
	imulq	%r9, %rdx
	addq	%rax, %rdx
	addq	%rdx, %r8
	jmp	hrdbfw_local_write_at
	.p2align 4
	.globl	hrdbf_file_append
hrdbf_file_append:
	movl	32992(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2233
	cmpq	$0, 33000(%rcx)
	je	.Lhrdbfw_2233
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_2233
	jmp	hrdbf_file_append.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2233:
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
	je	.Lhrdbfw_2240
	movq	(%rsi), %rdi
	movq	16(%rsi), %rbx
	xorl	%r11d, %r11d
	.p2align 4
	.p2align 3
.Lhrdbfw_2245:
	movl	%r9d, %r10d
	subl	%r11d, %r10d
	shrl $1, %r10d
	leal	(%r10,%r11), %eax
	movl	4(%rbx,%rax,8), %r8d
	movq	%rax, %r10
	testq	%rdx, %rdx
	je	.Lhrdbfw_2258
	xorl	%eax, %eax
	addq	%rdi, %r8
	jmp	.Lhrdbfw_2244
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2242:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbfw_2258
.Lhrdbfw_2244:
	movzbl	(%rcx,%rax), %r14d
	cmpb	%r14b, (%r8,%rax)
	je	.Lhrdbfw_2242
	jnb	.Lhrdbfw_2258
	leal	1(%r10), %r11d
.Lhrdbfw_2241:
	cmpl	%r9d, %r11d
	jb	.Lhrdbfw_2245
	movl	24(%rsi), %r9d
	cmpl	%r9d, %r11d
	jnb	.Lhrdbfw_2249
	movl	%r11d, %eax
	leaq	(%rbx,%rax,8), %rax
.Lhrdbfw_2248:
	movl	4(%rax), %r8d
	testq	%rdx, %rdx
	je	.Lhrdbfw_2250
	xorl	%eax, %eax
	addq	%rdi, %r8
	jmp	.Lhrdbfw_2251
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2284:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbfw_2250
.Lhrdbfw_2251:
	movzbl	(%rcx,%rax), %r10d
	cmpb	%r10b, (%r8,%rax)
	je	.Lhrdbfw_2284
.Lhrdbfw_2249:
	testl	%ebp, %ebp
	je	.Lhrdbfw_2259
	movl	88(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2239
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
.Lhrdbfw_2258:
	movl	%r10d, %r9d
	jmp	.Lhrdbfw_2241
.Lhrdbfw_2259:
	movl	%r9d, %r11d
.Lhrdbfw_2239:
	popq	%rbx
	movl	%r11d, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r14
	ret
.Lhrdbfw_2250:
	movl	88(%rsp), %r8d
	movl	$1, (%r12)
	testl	%r8d, %r8d
	je	.Lhrdbfw_2239
	movl	24(%rsi), %r10d
	.p2align 4
	.p2align 3
.Lhrdbfw_2283:
	cmpl	%r10d, %r11d
	jnb	.Lhrdbfw_2252
.Lhrdbfw_2285:
	movl	%r10d, %r9d
	subl	%r11d, %r9d
	shrl $1, %r9d
	leal	(%r9,%r11), %eax
	movl	4(%rbx,%rax,8), %r8d
	movq	%rax, %r9
	testq	%rdx, %rdx
	je	.Lhrdbfw_2253
	xorl	%eax, %eax
	addq	%rdi, %r8
	jmp	.Lhrdbfw_2256
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2254:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbfw_2253
.Lhrdbfw_2256:
	movzbl	(%rcx,%rax), %esi
	cmpb	%sil, (%r8,%rax)
	je	.Lhrdbfw_2254
	jb	.Lhrdbfw_2253
	movl	%r9d, %r10d
	cmpl	%r10d, %r11d
	jb	.Lhrdbfw_2285
.Lhrdbfw_2252:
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
.Lhrdbfw_2253:
	leal	1(%r9), %r11d
	jmp	.Lhrdbfw_2283
.Lhrdbfw_2240:
	movl	24(%rsi), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_2239
	movq	16(%rsi), %rbx
	movl	%r11d, %r9d
	movq	(%rsi), %rdi
	xorl	%r11d, %r11d
	movq	%rbx, %rax
	jmp	.Lhrdbfw_2248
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
	je	.Lhrdbfw_2290
	movq	%rdx, %r12
	testq	%rdx, %rdx
	je	.Lhrdbfw_2290
	cmpb	$0, 40(%r9)
	movq	%r9, %rax
	je	.Lhrdbfw_2290
	movzwl	28(%r8), %r9d
	testw	%r9w, %r9w
	je	.Lhrdbfw_2290
	testq	%r11, %r11
	je	.Lhrdbfw_2290
	movl	16(%rax), %r15d
	movq	%r15, %rdx
	salq	$4, %rdx
	cmpq	%rdx, 56(%rbp)
	jb	.Lhrdbfw_2290
	movzwl	18(%r12), %ebx
	movw	%bx, 102(%rsp)
	testw	%bx, %bx
	je	.Lhrdbfw_2290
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
	ja	.Lhrdbfw_2290
	cmpq	%r15, %rcx
	jb	.Lhrdbfw_2291
	testq	%r15, %r15
	je	.Lhrdbfw_2335
.Lhrdbfw_2292:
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
.Lhrdbfw_2294:
	leal	1(%rdx), %r13d
	addq	$1, %rdx
	addq	$16, %rcx
	movl	%r13d, -16(%rcx)
	movq	(%rax), %r13
	addq	%r8, %r13
	addq	%r14, %r8
	movq	%r13, -8(%rcx)
	cmpq	%r15, %rdx
	jb	.Lhrdbfw_2294
	movl	$16, %edx
	movl	$1, %r14d
	movl	%r9d, %ecx
	cmpq	$1, %r15
	je	.Lhrdbfw_2301
	.p2align 4
	.p2align 3
.Lhrdbfw_2295:
	movq	%rdx, 112(%rsp)
	movl	(%r11,%rdx), %r13d
	movq	%rdx, %r9
	movq	8(%r11,%rdx), %r8
	.p2align 4
	.p2align 3
.Lhrdbfw_2296:
	movw	%cx, 120(%rsp)
	movq	-8(%r11,%r9), %rdx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2300:
	movzbl	(%rdx,%rax), %ecx
	cmpb	%cl, (%r8,%rax)
	jne	.Lhrdbfw_2336
	addq	$1, %rax
	cmpq	%r10, %rax
	jb	.Lhrdbfw_2300
	movzwl	120(%rsp), %ecx
	cmpl	-16(%r11,%r9), %r13d
	jnb	.Lhrdbfw_2334
.Lhrdbfw_2299:
	movdqu	-16(%r11,%r9), %xmm0
	movups	%xmm0, (%r11,%r9)
	subq	$16, %r9
	jne	.Lhrdbfw_2296
	movq	112(%rsp), %rdx
	movq	%r11, %r9
	.p2align 4
	.p2align 3
.Lhrdbfw_2297:
	addq	$1, %r14
	movl	%r13d, (%r9)
	addq	$16, %rdx
	movq	%r8, 8(%r9)
	cmpq	%r14, %r15
	jne	.Lhrdbfw_2295
	movl	%ecx, %r9d
.Lhrdbfw_2301:
	movzwl	102(%rsp), %edx
	movq	104(%rsp), %r14
	leaq	1(%rdx), %rcx
	leaq	1(%r15,%r14), %rax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, %r10
	cmpq	%rax, %r14
	jnb	.Lhrdbfw_2293
	.p2align 4
	.p2align 3
.Lhrdbfw_2290:
	xorl	%eax, %eax
.Lhrdbfw_2286:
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
.Lhrdbfw_2291:
	movq	104(%rsp), %rcx
	movq	%rcx, %rdx
	imulq	%rcx, %rdx
	cmpq	%r15, %rdx
	jnb	.Lhrdbfw_2292
	jmp	.Lhrdbfw_2290
.Lhrdbfw_2335:
	movl	$1, %r10d
.Lhrdbfw_2293:
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2302:
	movzbl	(%r12,%rax), %edx
	movb	%dl, (%rdi,%rax)
	addq	$1, %rax
	cmpq	$1024, %rax
	jne	.Lhrdbfw_2302
	testq	%r10, %r10
	je	.Lhrdbfw_2311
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
.Lhrdbfw_2307:
	movq	72(%rsp), %rax
	cmpq	%rax, %r11
	je	.Lhrdbfw_2337
	movzbl	102(%rsp), %eax
	movq	104(%rsp), %r15
	movb	%al, 0(%r13)
	movzbl	100(%rsp), %eax
	movb	%al, 1(%r13)
.Lhrdbfw_2306:
	movq	120(%rsp), %rax
	xorl	%r12d, %r12d
	salq	$4, %rax
	addq	48(%rbp), %rax
	movq	%rax, %rdi
	.p2align 4
	.p2align 3
.Lhrdbfw_2309:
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
	jne	.Lhrdbfw_2309
.Lhrdbfw_2310:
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
	jne	.Lhrdbfw_2307
	movq	80(%rsp), %r10
	movq	64(%rsp), %r15
	movq	16(%rbp), %rdi
	movq	48(%rbp), %r11
	cmpq	$1, %r10
	je	.Lhrdbfw_2311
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
	jmp	.Lhrdbfw_2313
.Lhrdbfw_2338:
	cmpq	%r15, %r14
	jnb	.Lhrdbfw_2290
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
.Lhrdbfw_2313:
	leaq	1(%rdx), %r13
	cmpq	%rbx, %r13
	jne	.Lhrdbfw_2338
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
.Lhrdbfw_2304:
	addq	%r10, %rax
	movb	$0, 4(%rdi)
	movb	%bl, 5(%rdi)
	salq	$10, %rax
	movb	%cl, 6(%rdi)
	movb	%dl, 7(%rdi)
	jmp	.Lhrdbfw_2286
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2336:
	movzwl	120(%rsp), %ecx
	jb	.Lhrdbfw_2299
.Lhrdbfw_2334:
	movq	112(%rsp), %rdx
	addq	%r11, %r9
	jmp	.Lhrdbfw_2297
.Lhrdbfw_2337:
	movq	112(%rsp), %rax
	cmpq	%rax, 104(%rsp)
	jb	.Lhrdbfw_2290
	movq	%r13, %rcx
	movb	%al, 0(%r13)
	movb	%ah, 1(%rcx)
	testq	%rax, %rax
	jne	.Lhrdbfw_2316
	xorl	%r15d, %r15d
	jmp	.Lhrdbfw_2310
.Lhrdbfw_2316:
	movq	112(%rsp), %r15
	jmp	.Lhrdbfw_2306
.Lhrdbfw_2311:
	movl	$4, %ebx
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.Lhrdbfw_2304
	.p2align 4
	.globl	hrcdx_build
hrcdx_build:
	testq	%rcx, %rcx
	je	.Lhrdbfw_2425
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
	je	.Lhrdbfw_2346
	cmpb	$0, 40(%r9)
	movq	%r9, %r13
	je	.Lhrdbfw_2346
	movzwl	28(%r8), %esi
	testw	%si, %si
	je	.Lhrdbfw_2346
	cmpq	$0, 48(%rbp)
	je	.Lhrdbfw_2346
	movl	16(%r9), %edi
	movq	%rdi, %rax
	movq	%rdi, %r14
	salq	$4, %rax
	cmpq	%rax, 56(%rbp)
	jb	.Lhrdbfw_2346
	movl	(%rdx), %eax
	cmpl	$1023, %eax
	ja	.Lhrdbfw_2428
	.p2align 4
	.p2align 3
.Lhrdbfw_2346:
	xorl	%eax, %eax
.Lhrdbfw_2339:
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
.Lhrdbfw_2428:
	testl	$511, %eax
	jne	.Lhrdbfw_2346
	movq	8(%r9), %rdx
	leaq	-512(%rdx), %r15
	cmpq	%rax, %r15
	jb	.Lhrdbfw_2346
	movq	%rcx, %rbx
	leaq	(%r12,%rax), %rcx
	cmpw	$3, (%rcx)
	jne	.Lhrdbfw_2346
	cmpw	$1, 2(%r12,%rax)
	jne	.Lhrdbfw_2346
	movzwl	30(%r8), %eax
	leaq	208(%rsp), %r10
	movl	$10, %edx
	movq	$512, 200(%rsp)
	movq	%r10, %r8
	movq	%rcx, 160(%rsp)
	movw	%ax, 184(%rsp)
	call	hrdbfw_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbfw_2346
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
	jne	.Lhrdbfw_2346
	movl	196(%rsp), %r11d
	cmpl	$1023, %r11d
	jbe	.Lhrdbfw_2346
	movl	%r11d, %eax
	movq	%rax, 144(%rsp)
	testl	$511, %r11d
	jne	.Lhrdbfw_2346
	cmpq	%rax, %r15
	jb	.Lhrdbfw_2346
	testl	%edi, %edi
	movl	$1, %edx
	movl	$1, %eax
	movl	$1, %r8d
	cmovne	%edi, %edx
	jmp	.Lhrdbfw_2345
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2348:
	addl	$1, %eax
	cmpl	$32, %eax
	je	.Lhrdbfw_2347
.Lhrdbfw_2345:
	movl	%eax, %ecx
	movl	%r8d, %r10d
	sall	%cl, %r10d
	movl	%r10d, %ecx
	subl	$1, %ecx
	cmpl	%edx, %ecx
	jb	.Lhrdbfw_2348
.Lhrdbfw_2347:
	movzwl	%si, %r8d
	movl	$16, %edx
	movl	$3, %r9d
	movl	%r8d, 120(%rsp)
	cmpl	%edx, %eax
	cmovb	%edx, %eax
	movl	$1, %edx
.Lhrdbfw_2353:
	movl	$1, %ecx
	jmp	.Lhrdbfw_2349
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2351:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.Lhrdbfw_2350
.Lhrdbfw_2349:
	movl	%edx, %r10d
	sall	%cl, %r10d
	subl	$1, %r10d
	cmpl	%r8d, %r10d
	jb	.Lhrdbfw_2351
	movl	%ecx, %r10d
	leal	0(,%r9,4), %ecx
	subl	%r10d, %ecx
	addl	%ecx, %ecx
	cmpl	$32, %ecx
	ja	.Lhrdbfw_2350
	cmpl	%eax, %ecx
	jb	.Lhrdbfw_2350
	movl	%edx, %r15d
	sall	%cl, %r15d
	subl	$1, %r15d
	cmpl	%r14d, %r15d
	jnb	.Lhrdbfw_2352
.Lhrdbfw_2350:
	cmpl	$6, %r9d
	je	.Lhrdbfw_2346
	addl	$1, %r9d
	jmp	.Lhrdbfw_2353
.Lhrdbfw_2425:
	xorl	%eax, %eax
	ret
.Lhrdbfw_2352:
	movzwl	%si, %r8d
	movl	%r9d, %r15d
	movl	%ecx, 140(%rsp)
	movl	%r9d, 136(%rsp)
	leaq	(%r8,%r15), %rcx
	leaq	8(%r8), %r9
	movq	%r9, 128(%rsp)
	cmpq	$488, %rcx
	ja	.Lhrdbfw_2346
	cmpq	$500, %r9
	ja	.Lhrdbfw_2346
	movl	$488, %eax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, 176(%rsp)
	testq	%rdi, %rdi
	je	.Lhrdbfw_2381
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
	jb	.Lhrdbfw_2346
.Lhrdbfw_2354:
	movzwl	184(%rsp), %eax
	movq	48(%rbp), %r9
	xorl	%ecx, %ecx
	addq	$4, %rax
	salq	$4, %rax
	addq	%r13, %rax
	movq	%rax, 184(%rsp)
	jmp	.Lhrdbfw_2355
.Lhrdbfw_2356:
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
.Lhrdbfw_2355:
	cmpq	%rdi, %rcx
	jb	.Lhrdbfw_2356
	movl	%r11d, 152(%rsp)
	movl	$16, %ecx
	movl	$1, %r13d
	movl	%r10d, %eax
.Lhrdbfw_2357:
	cmpq	%rdi, %r13
	jnb	.Lhrdbfw_2429
	movq	48(%rbp), %rdx
	movq	%rcx, 184(%rsp)
	movq	%rcx, %r11
	movl	(%rdx,%rcx), %r10d
	movq	8(%rdx,%rcx), %rdx
.Lhrdbfw_2358:
	movq	48(%rbp), %rcx
	movl	%eax, 160(%rsp)
	movq	-8(%rcx,%r11), %r9
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2362:
	movzbl	(%r9,%rcx), %eax
	cmpb	%al, (%rdx,%rcx)
	jne	.Lhrdbfw_2430
	addq	$1, %rcx
	cmpq	%r8, %rcx
	jb	.Lhrdbfw_2362
	movq	48(%rbp), %rcx
	movl	160(%rsp), %eax
	cmpl	-16(%rcx,%r11), %r10d
	jnb	.Lhrdbfw_2423
.Lhrdbfw_2361:
	movq	48(%rbp), %rcx
	movdqu	-16(%rcx,%r11), %xmm0
	movaps	%xmm0, 160(%rsp)
	movups	%xmm0, (%rcx,%r11)
	subq	$16, %r11
	jne	.Lhrdbfw_2358
.Lhrdbfw_2423:
	movq	184(%rsp), %rcx
	addq	48(%rbp), %r11
	addq	$1, %r13
	movl	%r10d, (%r11)
	movq	%rdx, 8(%r11)
	addq	$16, %rcx
	jmp	.Lhrdbfw_2357
.Lhrdbfw_2381:
	movl	$1, %r14d
	jmp	.Lhrdbfw_2354
.Lhrdbfw_2430:
	movl	160(%rsp), %eax
	jb	.Lhrdbfw_2361
	jmp	.Lhrdbfw_2423
.Lhrdbfw_2429:
	movl	%eax, %r10d
	movq	144(%rsp), %rax
	movl	152(%rsp), %r11d
	leaq	1024(%rax), %rdx
	xorl	%eax, %eax
.Lhrdbfw_2364:
	movzbl	(%r12,%rax), %ecx
	movb	%cl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.Lhrdbfw_2364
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
.Lhrdbfw_2365:
	cmpq	%r13, %r14
	je	.Lhrdbfw_2431
	leaq	-1(%r14), %r11
	cmpq	%r13, %r11
	je	.Lhrdbfw_2382
	movq	176(%rsp), %rax
	movq	160(%rsp), %rbx
	leaq	(%rax,%rbx), %r12
	movq	%r12, 184(%rsp)
.Lhrdbfw_2366:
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
.Lhrdbfw_2367:
	movb	$0, (%rcx)
	addq	$2, %rcx
	movb	$0, -1(%rcx)
	cmpq	%rcx, %rdx
	jne	.Lhrdbfw_2367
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
	je	.Lhrdbfw_2383
	movl	152(%rsp), %eax
	leal	-1024(%rax), %ecx
.Lhrdbfw_2368:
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
	je	.Lhrdbfw_2374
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
.Lhrdbfw_2373:
	movq	%rdx, 72(%rsp)
	movl	(%r11), %eax
	xorl	%esi, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2371:
	leal	0(,%rsi,8), %ecx
	movq	%rax, %rdx
	shrq	%cl, %rdx
	movb	%dl, 24(%r9,%rsi)
	addq	$1, %rsi
	cmpq	%rsi, %r15
	jne	.Lhrdbfw_2371
	movq	72(%rsp), %rdx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2372:
	movq	8(%r11), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rax, %r8
	jne	.Lhrdbfw_2372
	addq	$16, %r11
	subq	%r8, %rbx
	addq	%rsi, %r9
	cmpq	%r11, 184(%rsp)
	jne	.Lhrdbfw_2373
	movzwl	160(%rsp), %esi
.Lhrdbfw_2374:
	movq	%r12, 160(%rsp)
	addq	$1, %r13
	movq	%rdx, %r9
	addl	$512, 152(%rsp)
	jmp	.Lhrdbfw_2365
.Lhrdbfw_2383:
	orl	$-1, %ecx
	jmp	.Lhrdbfw_2368
.Lhrdbfw_2382:
	movq	176(%rsp), %rax
	movq	160(%rsp), %rbx
	movq	%rdi, 184(%rsp)
	leaq	(%rax,%rbx), %r12
	jmp	.Lhrdbfw_2366
.Lhrdbfw_2431:
	movq	80(%rsp), %rdx
	movl	92(%rsp), %r11d
	movq	16(%rbp), %rbx
	movq	%rdx, %rcx
	cmpq	$1, %r14
	jbe	.Lhrdbfw_2376
	movq	%r14, %rcx
	salq	$9, %rcx
	addq	%rdx, %rcx
	leaq	(%rbx,%rcx), %r9
	leaq	512(%r9), %r10
	movq	%r9, %rax
.Lhrdbfw_2377:
	movb	$0, (%rax)
	addq	$2, %rax
	movb	$0, -1(%rax)
	cmpq	%rax, %r10
	jne	.Lhrdbfw_2377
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
.Lhrdbfw_2380:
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
.Lhrdbfw_2379:
	movq	8(%r11), %rax
	movzbl	(%rax,%r10), %eax
	movb	%al, 12(%r15,%r10)
	movl	120(%rsp), %eax
	addq	$1, %r10
	cmpl	%eax, %r10d
	jb	.Lhrdbfw_2379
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
	jne	.Lhrdbfw_2380
	movq	184(%rsp), %rdx
	movq	160(%rsp), %rcx
.Lhrdbfw_2376:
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
	jmp	.Lhrdbfw_2339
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
	je	.Lhrdbfw_2456
	movl	16(%r14), %ebx
	movq	%rcx, %r15
	movl	76(%rcx), %ecx
	movq	%rbx, %r13
	leaq	0(,%rbx,8), %rsi
	movq	%rsi, 88(%rsp)
	salq	$4, %r13
	testl	%ecx, %ecx
	je	.Lhrdbfw_2434
	movq	48(%r15), %rdi
	movq	32(%r15), %rdx
	movq	$512, 104(%rsp)
	cmpq	$2047, %rdi
	jbe	.Lhrdbfw_2438
	testl	$511, %edi
	jne	.Lhrdbfw_2438
	movl	(%rdx), %eax
	cmpl	$1023, %eax
	jbe	.Lhrdbfw_2438
	testl	$511, %eax
	jne	.Lhrdbfw_2438
	leaq	-512(%rdi), %rcx
	cmpq	%rax, %rcx
	jnb	.Lhrdbfw_2484
	.p2align 4
	.p2align 3
.Lhrdbfw_2438:
	movl	$1, %eax
.Lhrdbfw_2432:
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
.Lhrdbfw_2434:
	movzwl	18(%rdx), %edx
	testl	%ebx, %ebx
	jne	.Lhrdbfw_2445
	movl	$4, %eax
	testw	%dx, %dx
	je	.Lhrdbfw_2432
	movl	$1, %esi
	movl	$2048, %edx
.Lhrdbfw_2446:
	leaq VirtualAlloc(%rip), %r12
	addq	$7, %rbx
	movl	$4, %r9d
	xorl	%ecx, %ecx
	movl	$12288, %r8d
	shrq	$3, %rbx
	call	*%r12
	movq	%rax, %rdi
	testq	%rax, %rax
	je	.Lhrdbfw_2437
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
	je	.Lhrdbfw_2485
	movq	(%r15), %rdx
	movq	%r13, 40(%rsp)
	movq	%r14, %r9
	movq	%r15, %r8
	movq	%rax, 32(%rsp)
	movq	%rdi, %rcx
	call	hrntx_build
	movq	%rax, %r13
	testq	%rax, %rax
	je	.Lhrdbfw_2483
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
	jne	.Lhrdbfw_2483
	movq	64(%r15), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2452
	movq	$0, 64(%r15)
	call CloseHandle
.Lhrdbfw_2452:
	movq	32(%r15), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2453
	movl	$32768, %r8d
	xorl	%edx, %edx
	call VirtualFree
.Lhrdbfw_2453:
	movq	40(%r15), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2454
	movl	$32768, %r8d
	xorl	%edx, %edx
	call VirtualFree
.Lhrdbfw_2454:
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
	jmp	.Lhrdbfw_2432
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2445:
	movzwl	%dx, %ecx
	leal	-1(%rbx,%rdx), %eax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, %rsi
	movl	$4, %eax
	cmpq	%rsi, %rcx
	jb	.Lhrdbfw_2432
	cmpq	$1, %rsi
	jbe	.Lhrdbfw_2447
	leaq	2(%rsi), %rdx
	addq	$9, %rsi
	salq	$10, %rdx
	shrq	$3, %rsi
	jmp	.Lhrdbfw_2446
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2483:
	xorl	%edx, %edx
	movq	%rdi, %rcx
	leaq VirtualFree(%rip), %rbx
	movl	$32768, %r8d
	call	*%rbx
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r12, %rcx
	call	*%rbx
	jmp	.Lhrdbfw_2438
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2456:
	movl	$6, %eax
	jmp	.Lhrdbfw_2432
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2485:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%rdi, %rcx
	call VirtualFree
.Lhrdbfw_2437:
	movl	$8, %eax
	jmp	.Lhrdbfw_2432
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2484:
	leaq	(%rdx,%rax), %r10
	leaq	112(%rsp), %r12
	movl	$10, %edx
	movq	%r12, %r8
	movq	%r10, %rcx
	call	hrdbfw_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbfw_2438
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
	jne	.Lhrdbfw_2438
	movl	100(%rsp), %ecx
	movq	%rcx, %rax
	cmpl	$1023, %ecx
	jbe	.Lhrdbfw_2438
	testl	$511, %eax
	jne	.Lhrdbfw_2438
	subq	$1024, %rdi
	cmpq	%rcx, %rdi
	jb	.Lhrdbfw_2438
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
	je	.Lhrdbfw_2437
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
	je	.Lhrdbfw_2486
	movq	32(%r15), %rdx
	movq	%r13, 40(%rsp)
	movq	%r14, %r9
	movq	%r15, %r8
	movq	%rax, 32(%rsp)
	movq	%r12, %rcx
	call	hrcdx_build
	movq	%rax, %r13
	testq	%rax, %rax
	je	.Lhrdbfw_2482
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
	jne	.Lhrdbfw_2482
	movq	64(%r15), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2442
	xorl	%eax, %eax
	movq	%rax, 64(%r15)
	call CloseHandle
.Lhrdbfw_2442:
	movq	32(%r15), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2443
	call	hrdbfw_release.isra.0
.Lhrdbfw_2443:
	movq	40(%r15), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2444
	call	hrdbfw_release.isra.0
.Lhrdbfw_2444:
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
	jmp	.Lhrdbfw_2432
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2447:
	leaq	1(%rsi), %rdx
	movl	$1, %esi
	salq	$10, %rdx
	jmp	.Lhrdbfw_2446
.Lhrdbfw_2482:
	movq	%r12, %rcx
	call	hrdbfw_release.isra.0
	movq	%rdi, %rcx
	call	hrdbfw_release.isra.0
	jmp	.Lhrdbfw_2438
.Lhrdbfw_2486:
	movq	%r12, %rcx
	call	hrdbfw_release.isra.0
	jmp	.Lhrdbfw_2437
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C96:

.byte 104,98,99,58,32,68,66,70,32,78,84,88,32,105,110,100,101,120,32,114,101,98,117,105,108,100,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
hrdbf_app_rebuild_index:
	pushq	%rsi
	leaq	hrdbf_wa_tab(%rip), %rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33880, %rax, %rax
	leaq	(%rsi,%rax), %rbx
	cmpq	$0, 33168(%rbx)
	je	.Lhrdbfw_2487
	leaq	33168(%rsi,%rax), %rcx
	movq	%rbx, %rdx
	call	hrntx_file_rebuild
	testl	%eax, %eax
	jne	.Lhrdbfw_2498
	movl	hrdbf_wa_cur(%rip), %r10d
	movl	33192(%rbx), %ecx
	imulq	$33880, %r10, %rax
	addq	%rsi, %rax
	movq	%rcx, 33248(%rax)
	movq	24(%rax), %r8
	testq	%rcx, %rcx
	je	.Lhrdbfw_2490
	movq	33184(%rbx), %r9
	xorl	%eax, %eax
	jmp	.Lhrdbfw_2492
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2491:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbfw_2490
.Lhrdbfw_2492:
	movl	(%r9,%rax,8), %edx
	cmpq	%r8, %rdx
	jne	.Lhrdbfw_2491
	imulq	$33880, %r10, %r10
	movq	%rax, 33248(%rsi,%r10)
.Lhrdbfw_2490:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2487:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
.Lhrdbfw_2498:
	leaq	.Lhrdbfw_C96(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.Lhrdbfw_C97:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,108,117,115,104,32,102,97,105,108,101,100,10,0
.Lhrdbfw_C98:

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
	imulq	$33880, %rax, %rax
	leaq	33536(%rbx,%rax), %rdx
	leaq	33168(%rbx,%rax), %rcx
	call	hrntx_file_flush
	testl	%eax, %eax
	jne	.Lhrdbfw_2503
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
	jne	.Lhrdbfw_2504
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
.Lhrdbfw_2503:
	leaq	.Lhrdbfw_C97(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2504:
	leaq	.Lhrdbfw_C98(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_close_all
hrdbfw_app_close_all:
	pushq	%rbx
	xorl	%ebx, %ebx
	subq	$32, %rsp
	.p2align 4
	.p2align 3
.Lhrdbfw_2506:
	movl	%ebx, hrdbf_wa_cur(%rip)
	addl	$1, %ebx
	call	hrdbfw_app_close
	cmpl	$8, %ebx
	jne	.Lhrdbfw_2506
	movl	$0, hrdbf_wa_cur(%rip)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4
	.globl	hrdbfw_app_alias_stage
hrdbfw_app_alias_stage:
	cmpq	$63, %rdx
	ja	.Lhrdbfw_2510
	xorl	%eax, %eax
	leaq	hrdbf_app_stage(%rip), %r9
	testq	%rdx, %rdx
	je	.Lhrdbfw_2512
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2511:
	movzbl	(%rcx,%rax), %r8d
	movb	%r8b, (%r9,%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_2511
.Lhrdbfw_2512:
	movq	%rdx, hrdbf_app_stage_len(%rip)
	movl	$1, hrdbf_app_stage_set(%rip)
	ret
.Lhrdbfw_2510:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C92(%rip), %rcx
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
.Lhrdbfw_C99:

.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,32,111,117,116,115,105,100,101,32,116,104,101,32,56,32,115,117,112,112,111,114,116,101,100,32,119,111,114,107,97,114,101,97,115,10,0
	.align 8
.Lhrdbfw_C100:

.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,32,48,32,119,105,116,104,32,97,108,108,32,56,32,115,117,112,112,111,114,116,101,100,32,119,111,114,107,97,114,101,97,115,32,111,112,101,110,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_select
hrdbfw_app_select:
	subq	$40, %rsp
	testq	%rcx, %rcx
	jne	.Lhrdbfw_2523
	leaq	hrdbf_wa_tab+40(%rip), %rax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2525:
	cmpb	$0, (%rax)
	je	.Lhrdbfw_2524
	addl	$1, %ecx
	addq	$33880, %rax
	cmpl	$8, %ecx
	jne	.Lhrdbfw_2525
	leaq	.Lhrdbfw_C100(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2523:
	leaq	-1(%rcx), %rax
	cmpq	$7, %rax
	ja	.Lhrdbfw_2532
	subl	$1, %ecx
.Lhrdbfw_2524:
	movl	%ecx, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	ret
.Lhrdbfw_2532:
	leaq	.Lhrdbfw_C99(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_alias_area
hrdbfw_app_alias_area:
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %r9
	xorl	%ebx, %ebx
	jmp	.Lhrdbfw_2540
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2534:
	addl	$1, %ebx
	addq	$33880, %r9
	cmpl	$8, %ebx
	je	.Lhrdbfw_2547
.Lhrdbfw_2540:
	cmpb	$0, 40(%r9)
	je	.Lhrdbfw_2534
	cmpq	%rdx, 33872(%r9)
	jne	.Lhrdbfw_2534
	testq	%rdx, %rdx
	je	.Lhrdbfw_2535
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_2538
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2548:
	addq	$1, %r8
	cmpq	%r8, %rdx
	je	.Lhrdbfw_2535
.Lhrdbfw_2538:
	movzbl	(%rcx,%r8), %eax
	leal	-97(%rax), %r11d
	leal	-32(%rax), %r10d
	cmpb	$26, %r11b
	cmovb	%r10d, %eax
	cmpb	%al, 33804(%r8,%r9)
	je	.Lhrdbfw_2548
	cmpq	%r8, %rdx
	jne	.Lhrdbfw_2534
.Lhrdbfw_2535:
	leal	1(%rbx), %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2547:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C101:

.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,58,32,97,108,105,97,115,32,105,115,32,110,111,116,32,111,112,101,110,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_select_alias
hrdbfw_app_select_alias:
	subq	$40, %rsp
	call	hrdbfw_app_alias_area
	testq	%rax, %rax
	je	.Lhrdbfw_2552
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	ret
.Lhrdbfw_2552:
	leaq	.Lhrdbfw_C101(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_alias_enter
hrdbfw_app_alias_enter:
	subq	$40, %rsp
	call	hrdbfw_app_alias_area
	testq	%rax, %rax
	je	.Lhrdbfw_2553
	movl	hrdbf_wa_cur(%rip), %edx
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	leaq	1(%rdx), %rax
.Lhrdbfw_2553:
	addq	$40, %rsp
	ret
	.p2align 4
	.globl	hrdbfw_app_selected
hrdbfw_app_selected:
	movl	hrdbf_wa_cur(%rip), %eax
	addq	$1, %rax
	ret
	.p2align 4
	.globl	hrdbfw_app_used
hrdbfw_app_used:
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rdx
	imulq	$33880, %rax, %rax
	cmpb	$0, 40(%rdx,%rax)
	setne	%al
	movzbl	%al, %eax
	ret
	.section .rdata,"dr"
.Lhrdbfw_C102:

.byte 0
	.align 8
.Lhrdbfw_C103:

.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_alias
hrdbfw_app_alias:
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$32, %rsp
	testq	%rdx, %rdx
	jne	.Lhrdbfw_2562
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	leaq	.Lhrdbfw_C102(%rip), %rcx
	imulq	$33880, %rdx, %rdx
	addq	%rax, %rdx
	xorl	%eax, %eax
	cmpb	$0, 40(%rdx)
	jne	.Lhrdbfw_2569
.Lhrdbfw_2564:
	movq	%rax, %rdx
	call	*%r8
	testq	%rax, %rax
	je	.Lhrdbfw_2570
	movq	%rax, 8(%rbx)
	movq	%rbx, %rax
	movq	$4, (%rbx)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2562:
	subq	$1, %rdx
	xorl	%eax, %eax
	leaq	.Lhrdbfw_C102(%rip), %rcx
	cmpq	$7, %rdx
	ja	.Lhrdbfw_2564
	imulq	$33880, %rdx, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	leaq	.Lhrdbfw_C102(%rip), %rcx
	addq	%rax, %rdx
	xorl	%eax, %eax
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_2564
.Lhrdbfw_2569:
	movq	33872(%rdx), %rax
	leaq	33804(%rdx), %rcx
	jmp	.Lhrdbfw_2564
.Lhrdbfw_2570:
	leaq	.Lhrdbfw_C103(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_app_setdel
hrdbf_app_setdel:
	movslq	hrdbf_app_set_del(%rip), %rax
	testq	%rcx, %rcx
	js	.Lhrdbfw_2571
	setne	%dl
	movzbl	%dl, %edx
	movl	%edx, hrdbf_app_set_del(%rip)
.Lhrdbfw_2571:
	ret
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C104:

.byte 104,98,99,58,32,83,69,84,32,68,69,76,69,84,69,68,32,79,78,32,119,105,116,104,32,97,110,32,97,99,116,105,118,101,32,105,110,100,101,120,32,111,114,100,101,114,32,105,115,32,111,117,116,115,105,100,101,32,116,104,101,32,97,100,109,105,116,116,101,100,32,115,117,98,115,101,116,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_top
hrdbfw_app_top:
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %r8d
	leaq	hrdbf_wa_tab(%rip), %rcx
	imulq	$33880, %r8, %r10
	addq	%rcx, %r10
	cmpb	$0, 40(%r10)
	je	.Lhrdbfw_2590
	movl	hrdbf_app_set_del(%rip), %r11d
	movq	33168(%r10), %rax
	movl	$0, 33256(%r10)
	testl	%r11d, %r11d
	jne	.Lhrdbfw_2591
	testq	%rax, %rax
	je	.Lhrdbfw_2582
	movl	33260(%r10), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_2583
.Lhrdbfw_2582:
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
.Lhrdbfw_2583:
	movq	$0, 33248(%r10)
	call	hrdbf_app_order_sync
	movl	33192(%r10), %eax
	testl	%eax, %eax
	sete	38(%r10)
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2591:
	testq	%rax, %rax
	je	.Lhrdbfw_2579
	movl	33260(%r10), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbfw_2592
.Lhrdbfw_2579:
	imulq	$33880, %r8, %rdx
	addq	%rcx, %rdx
	movl	16(%rdx), %r10d
	testq	%r10, %r10
	je	.Lhrdbfw_2584
	movzwl	32(%rdx), %eax
	movzwl	34(%rdx), %r11d
	addq	(%rdx), %rax
	movl	$1, %edx
	jmp	.Lhrdbfw_2578
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2580:
	leaq	1(%rdx), %r9
	addq	%r11, %rax
	cmpq	%rdx, %r10
	je	.Lhrdbfw_2585
	movq	%r9, %rdx
.Lhrdbfw_2578:
	cmpb	$42, (%rax)
	je	.Lhrdbfw_2580
	cmpq	%rdx, %r10
	movq	%rdx, %r9
	setb	%al
.Lhrdbfw_2577:
	imulq	$33880, %r8, %r8
	addq	%rcx, %r8
	movq	%r9, 24(%r8)
	movb	%al, 39(%r8)
	movb	%al, 38(%r8)
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2585:
	movl	$1, %eax
	jmp	.Lhrdbfw_2577
.Lhrdbfw_2584:
	movl	$1, %eax
	movl	$1, %r9d
	jmp	.Lhrdbfw_2577
.Lhrdbfw_2590:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2592:
	leaq	.Lhrdbfw_C104(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_bottom
hrdbfw_app_bottom:
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %r11d
	imulq	$33880, %r11, %r10
	addq	%rbx, %r10
	cmpb	$0, 40(%r10)
	je	.Lhrdbfw_2612
	movl	hrdbf_app_set_del(%rip), %r8d
	movq	33168(%r10), %rax
	movl	$0, 33256(%r10)
	testl	%r8d, %r8d
	jne	.Lhrdbfw_2613
	testq	%rax, %rax
	je	.Lhrdbfw_2600
	movl	33260(%r10), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_2600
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
.Lhrdbfw_2599:
	imulq	$33880, %r11, %r11
	movb	%al, 38(%rbx,%r11)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2600:
	imulq	$33880, %r11, %rdx
	movl	$1, %ecx
	addq	%rbx, %rdx
	movl	16(%rdx), %eax
	testl	%eax, %eax
	cmovne	%rax, %rcx
	sete	%al
	movb	%al, 39(%rdx)
	movq	%rcx, 24(%rdx)
	jmp	.Lhrdbfw_2599
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2613:
	testq	%rax, %rax
	je	.Lhrdbfw_2596
	movl	33260(%r10), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_2614
.Lhrdbfw_2596:
	imulq	$33880, %r11, %rdx
	addq	%rbx, %rdx
	movl	16(%rdx), %r10d
	movq	%r10, %rcx
	jmp	.Lhrdbfw_2598
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2616:
	movzwl	34(%rdx), %eax
	movzwl	32(%rdx), %r9d
	leaq	-1(%rcx), %r8
	imulq	%r8, %rax
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%r9)
	jne	.Lhrdbfw_2615
	movq	%r8, %rcx
.Lhrdbfw_2598:
	testq	%rcx, %rcx
	jne	.Lhrdbfw_2616
	imulq	$33880, %r11, %rax
	addq	$1, %r10
	addq	%rbx, %rax
	movq	%r10, 24(%rax)
	movb	$1, 39(%rax)
	movl	$1, %eax
	jmp	.Lhrdbfw_2599
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2615:
	movq	%rcx, 24(%rdx)
	xorl	%eax, %eax
	movb	$0, 39(%rdx)
	jmp	.Lhrdbfw_2599
.Lhrdbfw_2612:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2614:
	leaq	.Lhrdbfw_C104(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_skip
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
	je	.Lhrdbfw_2660
	movl	hrdbf_app_set_del(%rip), %r10d
	movq	33168(%rax), %rdx
	movl	$0, 33256(%rax)
	testl	%r10d, %r10d
	jne	.Lhrdbfw_2661
	testq	%rdx, %rdx
	je	.Lhrdbfw_2633
	movl	33260(%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_2633
	testq	%r9, %r9
	je	.Lhrdbfw_2617
	movb	$0, 38(%rax)
	movq	33248(%rax), %rdx
	jle	.Lhrdbfw_2635
	movl	33192(%rax), %ecx
	movq	%rcx, %r8
	subq	%rdx, %r8
	addq	%r9, %rdx
	cmpq	%r9, %r8
	cmovnb	%rdx, %rcx
	movq	%rcx, 33248(%rax)
.Lhrdbfw_2637:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2633:
	imulq	$33880, %r11, %r11
	addq	$40, %rsp
	movq	%r9, %rdx
	popq	%rbx
	popq	%rsi
	addq	%r11, %rcx
	jmp	hrdbf_skip
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2661:
	testq	%rdx, %rdx
	je	.Lhrdbfw_2620
	movl	33260(%rax), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbfw_2662
.Lhrdbfw_2620:
	testq	%r9, %r9
	je	.Lhrdbfw_2617
	imulq	$33880, %r11, %r8
	movq	%r9, %rbx
	addq	%rcx, %r8
	movl	16(%r8), %r10d
	movq	24(%r8), %rdx
	movb	$0, 38(%r8)
	testq	%r9, %r9
	jle	.Lhrdbfw_2622
	.p2align 4
	.p2align 3
.Lhrdbfw_2626:
	cmpq	%rdx, %r10
	jnb	.Lhrdbfw_2623
	jmp	.Lhrdbfw_2663
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2665:
	movzwl	34(%r8), %eax
	imulq	%r9, %rax
	movzwl	32(%r8), %r9d
	addq	(%r8), %rax
	cmpb	$42, (%rax,%r9)
	jne	.Lhrdbfw_2664
.Lhrdbfw_2623:
	movq	%rdx, %r9
	addq	$1, %rdx
	cmpq	%rdx, %r10
	jnb	.Lhrdbfw_2665
	imulq	$33880, %r11, %r11
	addq	%rcx, %r11
	movq	%rdx, 24(%r11)
	movb	$1, 39(%r11)
.Lhrdbfw_2617:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2635:
	movq	%r9, %rcx
	negq	%rcx
	cmpq	%rcx, %rdx
	jnb	.Lhrdbfw_2638
	movq	$0, 33248(%rax)
	movb	$1, 38(%rax)
	jmp	.Lhrdbfw_2637
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2664:
	movq	%rdx, 24(%r8)
	subq	$1, %rbx
	jne	.Lhrdbfw_2626
.Lhrdbfw_2659:
	movb	$0, 39(%r8)
	jmp	.Lhrdbfw_2617
.Lhrdbfw_2638:
	addq	%rdx, %r9
	movq	%r9, 33248(%rax)
	jmp	.Lhrdbfw_2637
.Lhrdbfw_2622:
	negq	%r9
	leal	1(%r10), %esi
.Lhrdbfw_2632:
	cmpq	%rsi, %rdx
	cmova	%rsi, %rdx
	jmp	.Lhrdbfw_2631
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2627:
	movzwl	34(%r8), %ebx
	subq	$2, %rax
	imulq	%rbx, %rax
	movzwl	32(%r8), %ebx
	addq	(%r8), %rax
	cmpb	$42, (%rax,%rbx)
	jne	.Lhrdbfw_2666
.Lhrdbfw_2631:
	movq	%rdx, %rax
	subq	$1, %rdx
	jne	.Lhrdbfw_2627
	movl	%r10d, %r9d
	testl	%r10d, %r10d
	je	.Lhrdbfw_2639
	imulq	$33880, %r11, %rdx
	addq	%rcx, %rdx
	movzwl	32(%rdx), %eax
	movzwl	34(%rdx), %r8d
	addq	(%rdx), %rax
	movl	$1, %edx
	jmp	.Lhrdbfw_2629
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2630:
	addq	$1, %rdx
	addq	%r8, %rax
	cmpq	%rdx, %r9
	jb	.Lhrdbfw_2628
.Lhrdbfw_2629:
	cmpb	$42, (%rax)
	je	.Lhrdbfw_2630
.Lhrdbfw_2628:
	imulq	$33880, %r11, %rax
	addq	%rcx, %rax
	movl	$1, %ecx
	movq	%rdx, 24(%rax)
	movw	%cx, 38(%rax)
	jmp	.Lhrdbfw_2617
.Lhrdbfw_2666:
	movq	%rdx, 24(%r8)
	subq	$1, %r9
	jne	.Lhrdbfw_2632
	jmp	.Lhrdbfw_2659
.Lhrdbfw_2663:
	imulq	$33880, %r11, %r11
	movb	$1, 39(%rcx,%r11)
	jmp	.Lhrdbfw_2617
.Lhrdbfw_2639:
	movl	$1, %edx
	jmp	.Lhrdbfw_2628
.Lhrdbfw_2660:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2662:
	leaq	.Lhrdbfw_C104(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C105:

.byte 104,98,99,58,32,67,68,88,32,100,105,114,101,99,116,32,99,104,97,114,97,99,116,101,114,32,107,101,121,32,102,105,101,108,100,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,60,61,50,52,48,10,0
	.align 8
.Lhrdbfw_C106:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,114,101,97,100,45,111,110,108,121,32,111,112,101,110,32,114,101,106,101,99,116,101,100,32,40,115,117,98,115,101,116,44,32,102,111,114,109,97,116,44,32,68,66,70,32,109,105,115,109,97,116,99,104,44,32,115,105,122,101,32,111,114,32,73,47,79,41,10,0
	.align 8
.Lhrdbfw_C107:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,105,108,101,110,97,109,101,32,108,101,110,103,116,104,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbfw_C108:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,105,108,101,110,97,109,101,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.align 8
.Lhrdbfw_C109:

.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,111,110,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,109,97,105,110,116,101,110,97,110,99,101,41,10,0
	.align 8
.Lhrdbfw_C110:

.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,112,114,101,115,101,110,116,32,98,117,116,32,110,111,116,32,97,100,109,105,116,116,101,100,32,40,111,110,101,32,116,97,103,44,32,115,117,98,115,101,116,44,32,115,105,122,101,32,111,114,32,102,111,114,109,97,116,41,10,0
	.align 8
.Lhrdbfw_C111:

.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
	.align 8
.Lhrdbfw_C112:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
	.align 8
.Lhrdbfw_C113:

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
	imulq	$33880, %r8, %rax
	cmpb	$0, 40(%rdi,%rax)
	je	.Lhrdbfw_2721
	leaq	-1(%rdx), %rax
	cmpq	$254, %rax
	ja	.Lhrdbfw_2722
	xorl	%r10d, %r10d
	xorl	%eax, %eax
	jmp	.Lhrdbfw_2669
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2671:
	cmpq	%rbx, %rdx
	je	.Lhrdbfw_2723
.Lhrdbfw_2694:
	movq	%rbx, %rax
.Lhrdbfw_2669:
	movzbl	(%rcx,%rax), %r9d
	testb	%r9b, %r9b
	je	.Lhrdbfw_2724
	movb	%r9b, 48(%rsp,%rax)
	leaq	48(%rsp), %rsi
	leaq	1(%rax), %rbx
	cmpb	$47, %r9b
	je	.Lhrdbfw_2693
	cmpb	$92, %r9b
	jne	.Lhrdbfw_2671
.Lhrdbfw_2693:
	movq	%rbx, %r10
	cmpq	%rbx, %rdx
	jne	.Lhrdbfw_2694
.Lhrdbfw_2723:
	cmpq	%rbx, %r10
	jnb	.Lhrdbfw_2672
	movq	%rbx, %r11
	xorl	%r12d, %r12d
	jmp	.Lhrdbfw_2674
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2696:
	movq	%rdx, %r10
.Lhrdbfw_2674:
	cmpb	$46, (%rcx,%r10)
	jne	.Lhrdbfw_2673
	movq	%r10, %r11
	movl	$1, %r12d
.Lhrdbfw_2673:
	leaq	1(%r10), %rdx
	cmpq	%r10, %rax
	jne	.Lhrdbfw_2696
	imulq	$33880, %r8, %rdx
	addq	%rdi, %rdx
	movl	33264(%rdx), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbfw_2725
.Lhrdbfw_2676:
	imulq	$33880, %r8, %rdx
	addq	%rdi, %rdx
	movl	33800(%rdx), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_2726
	cmpq	$0, 33168(%rdx)
	jne	.Lhrdbfw_2727
	testl	%r12d, %r12d
	jne	.Lhrdbfw_2687
	movb	$46, 48(%rsp,%rbx)
	leaq	2(%rax), %rcx
	leaq	3(%rax), %rdx
	testl	%r9d, %r9d
	je	.Lhrdbfw_2700
	movl	$99, %r11d
	movl	$100, %r10d
.Lhrdbfw_2688:
	movb	%r11b, 48(%rsp,%rcx)
	leaq	5(%rax), %rbx
	movb	%r10b, 48(%rsp,%rdx)
	movb	$120, 52(%rsp,%rax)
.Lhrdbfw_2687:
	imulq	$33880, %r8, %r8
	movq	%rsi, %rdx
	movb	$0, 48(%rsp,%rbx)
	leaq	33168(%rdi,%r8), %rcx
	addq	%rdi, %r8
	call	hrntx_file_open
	movl	hrdbf_wa_cur(%rip), %r8d
	testl	%eax, %eax
	jne	.Lhrdbfw_2728
	imulq	$33880, %r8, %rcx
	xorl	%eax, %eax
	addq	%rdi, %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2691:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, 33536(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %rbx
	jne	.Lhrdbfw_2691
	imulq	$33880, %r8, %r8
	movl	$1, 33260(%rdi,%r8)
	call	hrdbfw_app_top
.Lhrdbfw_2682:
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
.Lhrdbfw_2725:
	cmpq	%r11, 33528(%rdx)
	jne	.Lhrdbfw_2676
	testq	%r11, %r11
	je	.Lhrdbfw_2678
.Lhrdbfw_2677:
	imulq	$33880, %r8, %rdx
	movl	$1, %r13d
	xorl	%r10d, %r10d
	addq	%rdi, %rdx
	movq	%rdx, 40(%rsp)
	jmp	.Lhrdbfw_2680
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2730:
	leal	-97(%rdx), %r15d
	leal	-32(%rdx), %r14d
	cmpb	$26, %r15b
	cmovb	%r14d, %edx
.Lhrdbfw_2679:
	movq	40(%rsp), %r14
	cmpb	%dl, 33268(%r14,%r10)
	sete	%dl
	addq	$1, %r10
	movzbl	%dl, %edx
	andl	%edx, %r13d
	cmpq	%r10, %r11
	je	.Lhrdbfw_2729
.Lhrdbfw_2680:
	movzbl	(%rcx,%r10), %edx
	cmpb	$92, %dl
	jne	.Lhrdbfw_2730
	movl	$47, %edx
	jmp	.Lhrdbfw_2679
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2700:
	movl	$110, %r11d
	movl	$116, %r10d
	jmp	.Lhrdbfw_2688
.Lhrdbfw_2729:
	testl	%r13d, %r13d
	je	.Lhrdbfw_2676
.Lhrdbfw_2678:
	imulq	$33880, %r8, %rcx
	addq	%rdi, %rcx
	movl	33796(%rcx), %edx
	cmpl	$1, %edx
	je	.Lhrdbfw_2731
	cmpl	$2, %edx
	je	.Lhrdbfw_2732
	cmpl	$3, %edx
	je	.Lhrdbfw_2733
	cmpl	$4, %edx
	jne	.Lhrdbfw_2676
	leaq	.Lhrdbfw_C111(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2672:
	imulq	$33880, %r8, %rdx
	addq	%rdi, %rdx
	movl	33264(%rdx), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_2697
	cmpq	%rbx, 33528(%rdx)
	je	.Lhrdbfw_2698
.Lhrdbfw_2697:
	xorl	%r12d, %r12d
	jmp	.Lhrdbfw_2676
.Lhrdbfw_2698:
	movq	%rbx, %r11
	xorl	%r12d, %r12d
	jmp	.Lhrdbfw_2677
.Lhrdbfw_2731:
	movl	$1, 33260(%rcx)
	call	hrdbfw_app_top
	jmp	.Lhrdbfw_2682
.Lhrdbfw_2724:
	leaq	.Lhrdbfw_C108(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2732:
	leaq	.Lhrdbfw_C109(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2728:
	imulq	$33880, %r8, %rdx
	cmpl	$0, 33264(%rdi,%rdx)
	je	.Lhrdbfw_2701
	leaq	.Lhrdbfw_C105(%rip), %rcx
	cmpl	$3, %eax
	je	.Lhrdbfw_2690
.Lhrdbfw_2701:
	leaq	.Lhrdbfw_C106(%rip), %rcx
.Lhrdbfw_2690:
	call	hrdbf_app_fail
.Lhrdbfw_2726:
	leaq	.Lhrdbfw_C112(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2721:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2733:
	leaq	.Lhrdbfw_C110(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2722:
	leaq	.Lhrdbfw_C107(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2727:
	leaq	.Lhrdbfw_C113(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_order_clear
hrdbfw_app_order_clear:
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33880, %rax, %rax
	cmpb	$0, 40(%rbx,%rax)
	je	.Lhrdbfw_2739
	leaq	33536(%rbx,%rax), %rdx
	leaq	33168(%rbx,%rax), %rcx
	call	hrntx_file_flush
	testl	%eax, %eax
	jne	.Lhrdbfw_2740
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33880, %rax, %rax
	leaq	33168(%rbx,%rax), %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_2741
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33880, %rax, %rax
	addq	%rax, %rbx
	movl	$0, 33260(%rbx)
	movq	$0, 33248(%rbx)
	movb	$0, 33536(%rbx)
	addq	$32, %rsp
	popq	%rbx
	ret
.Lhrdbfw_2739:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2741:
	leaq	.Lhrdbfw_C90(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2740:
	leaq	.Lhrdbfw_C97(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_app_set_found
hrdbf_app_set_found:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2747
	xorl	%edx, %edx
	testq	%rcx, %rcx
	setne	%dl
	movl	%edx, 33256(%rax)
	ret
.Lhrdbfw_2747:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_found
hrdbfw_app_found:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2753
	movl	33256(%rax), %eax
	ret
.Lhrdbfw_2753:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C114:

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
	imulq	$33880, %rsi, %rbx
	leaq	33168(%rdi,%rbx), %r10
	addq	%rdi, %rbx
	cmpb	$0, 40(%rbx)
	je	.Lhrdbfw_2761
	cmpq	$0, 33168(%rbx)
	je	.Lhrdbfw_2756
	movl	33260(%rbx), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_2756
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
	jne	.Lhrdbfw_2758
	movl	33192(%rbx), %eax
	testl	%eax, %eax
	sete	%al
.Lhrdbfw_2758:
	imulq	$33880, %rsi, %rdx
	movb	%al, 38(%rdi,%rdx)
	addq	$64, %rsp
	movslq	%r10d, %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
.Lhrdbfw_2756:
	leaq	.Lhrdbfw_C114(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2761:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C115:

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
	imulq	$33880, %r11, %r10
	addq	%rsi, %r10
	cmpb	$0, 40(%r10)
	je	.Lhrdbfw_2807
	cmpq	$0, 33168(%r10)
	je	.Lhrdbfw_2764
	movl	33260(%r10), %ebx
	testl	%ebx, %ebx
	je	.Lhrdbfw_2764
	movq	%rcx, %rax
	movq	%rdx, %rcx
	movq	%r8, %rbx
	movzbl	%al, %edx
	leal	-2(%rdx), %r8d
	andl	$-3, %r8d
	je	.Lhrdbfw_2808
	testl	%edx, %edx
	je	.Lhrdbfw_2779
	cmpl	$9, %edx
	je	.Lhrdbfw_2779
	cmpl	$5, %edx
	je	.Lhrdbfw_2809
	cmpl	$12, %edx
	je	.Lhrdbfw_2810
	movl	33192(%r10), %eax
	movl	$0, 33256(%r10)
	movq	%rax, 33248(%r10)
	call	hrdbf_app_order_sync
	movl	33264(%r10), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	je	.Lhrdbfw_2811
.Lhrdbfw_2782:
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
.Lhrdbfw_2808:
	testq	%rcx, %rcx
	je	.Lhrdbfw_2812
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
.Lhrdbfw_2810:
	movzbl	%ah, %eax
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rcx, %xmm0
	leal	-1(%rax), %edx
	testl	%eax, %eax
	je	.Lhrdbfw_2777
	movsd	.Lhrdbfw_C0(%rip), %xmm1
	testb	$1, %al
	jne	.Lhrdbfw_2800
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_2778:
	divsd	%xmm1, %xmm0
	subl	$2, %edx
	divsd	%xmm1, %xmm0
	cmpl	$-1, %edx
	jne	.Lhrdbfw_2778
.Lhrdbfw_2777:
	comisd	.Lhrdbfw_C116(%rip), %xmm0
	movabs	$9223372036854775807, %rcx
	ja	.Lhrdbfw_2779
.Lhrdbfw_2806:
	movsd	.Lhrdbfw_C117(%rip), %xmm1
	addq	$1, %rcx
	comisd	%xmm0, %xmm1
	jbe	.Lhrdbfw_2813
.Lhrdbfw_2779:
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
.Lhrdbfw_2811:
	movl	33192(%r10), %eax
	testl	%eax, %eax
	sete	%al
	jmp	.Lhrdbfw_2782
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2809:
	testq	%rax, %rax
	js	.Lhrdbfw_2814
.Lhrdbfw_2772:
	movq	%rcx, %xmm0
	comisd	.Lhrdbfw_C116(%rip), %xmm0
	movabs	$9223372036854775807, %rcx
	ja	.Lhrdbfw_2779
	jmp	.Lhrdbfw_2806
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2800:
	divsd	%xmm1, %xmm0
	subl	$1, %edx
	jnb	.Lhrdbfw_2778
	jmp	.Lhrdbfw_2777
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2813:
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbfw_2815
	addsd	.Lhrdbfw_C118(%rip), %xmm0
	cvttsd2siq	%xmm0, %rcx
	jmp	.Lhrdbfw_2779
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2814:
	movq	(%rcx), %rcx
	jmp	.Lhrdbfw_2772
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2815:
	subsd	.Lhrdbfw_C118(%rip), %xmm0
	cvttsd2siq	%xmm0, %rcx
	jmp	.Lhrdbfw_2779
.Lhrdbfw_2764:
	leaq	.Lhrdbfw_C114(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2807:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2812:
	leaq	.Lhrdbfw_C115(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_recno
hrdbfw_app_recno:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2821
	movq	24(%rax), %rax
	ret
.Lhrdbfw_2821:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_lastrec
hrdbfw_app_lastrec:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2827
	movl	16(%rax), %eax
	ret
.Lhrdbfw_2827:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_fcount
hrdbfw_app_fcount:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2833
	movzwl	36(%rax), %eax
	ret
.Lhrdbfw_2833:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_goto
hrdbfw_app_goto:
	movl	hrdbf_wa_cur(%rip), %r8d
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %r8, %rdx
	addq	%rax, %rdx
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_2843
	movl	$0, 33256(%rdx)
	movl	16(%rdx), %r9d
	testq	%rcx, %rcx
	jle	.Lhrdbfw_2836
	xorl	%edx, %edx
	cmpq	%rcx, %r9
	jb	.Lhrdbfw_2836
.Lhrdbfw_2837:
	imulq	$33880, %r8, %r8
	addq	%r8, %rax
	cmpq	$0, 33168(%rax)
	movq	%rcx, 24(%rax)
	movb	%dl, 39(%rax)
	movb	%dl, 38(%rax)
	je	.Lhrdbfw_2834
	movl	33260(%rax), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_2844
.Lhrdbfw_2834:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2836:
	leaq	1(%r9), %rcx
	movl	$1, %edx
	jmp	.Lhrdbfw_2837
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2844:
	jmp	hrdbf_app_cursor_replant
.Lhrdbfw_2843:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_ordselect
hrdbfw_app_ordselect:
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %r8
	imulq	$33880, %rdx, %rax
	addq	%r8, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2855
	testq	%rcx, %rcx
	jle	.Lhrdbfw_2847
	cmpq	$0, 33168(%rax)
	je	.Lhrdbfw_2856
	cmpq	$1, %rcx
	je	.Lhrdbfw_2851
.Lhrdbfw_2847:
	imulq	$33880, %rdx, %rdx
	movl	$0, 33260(%r8,%rdx)
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2851:
	movl	$1, 33260(%rax)
	movq	24(%rax), %rcx
	addq	$40, %rsp
	jmp	hrdbf_app_cursor_replant
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2856:
	movl	33796(%rax), %eax
	cmpl	$2, %eax
	je	.Lhrdbfw_2857
	cmpl	$3, %eax
	je	.Lhrdbfw_2858
	cmpl	$4, %eax
	jne	.Lhrdbfw_2847
	leaq	.Lhrdbfw_C111(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2855:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2858:
	leaq	.Lhrdbfw_C110(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2857:
	leaq	.Lhrdbfw_C109(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_bof
hrdbfw_app_bof:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2864
	movzbl	38(%rax), %eax
	ret
.Lhrdbfw_2864:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_eof
hrdbfw_app_eof:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2870
	movzbl	39(%rax), %eax
	ret
.Lhrdbfw_2870:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_deleted
hrdbfw_app_deleted:
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33880, %rdx, %rdx
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2878
	movq	24(%rax), %rdx
	movl	16(%rax), %r8d
	xorl	%ecx, %ecx
	cmpq	%rdx, %r8
	jb	.Lhrdbfw_2871
	movzwl	34(%rax), %ecx
	subq	$1, %rdx
	imulq	%rcx, %rdx
	movzwl	32(%rax), %ecx
	addq	(%rax), %rdx
	cmpb	$42, (%rdx,%rcx)
	sete	%cl
	movzbl	%cl, %ecx
.Lhrdbfw_2871:
	movq	%rcx, %rax
	ret
.Lhrdbfw_2878:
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
	imulq	$33880, %rax, %rax
	leaq	(%rdx,%rax), %rcx
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_2882
	movzwl	36(%rcx), %ebp
	testw	%bp, %bp
	je	.Lhrdbfw_2884
	movq	%r9, %r12
	leaq	64(%rdx,%rax), %r10
	xorl	%edi, %edi
	.p2align 4
	.p2align 3
.Lhrdbfw_2894:
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2885:
	cmpb	$0, (%r10,%rax)
	je	.Lhrdbfw_2904
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbfw_2885
	cmpq	$11, %r8
	je	.Lhrdbfw_2903
.Lhrdbfw_2886:
	addl	$1, %edi
	addq	$16, %r10
	cmpl	%ebp, %edi
	jne	.Lhrdbfw_2894
.Lhrdbfw_2884:
	movq	%r8, %rdx
	movq	%rbx, %rcx
	call	hrdbfw_app_field_missing
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2904:
	cmpq	%rax, %r8
	jne	.Lhrdbfw_2886
	testq	%r8, %r8
	je	.Lhrdbfw_2889
.Lhrdbfw_2903:
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_2893
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2905:
	addq	$1, %rcx
	cmpq	%rcx, %r8
	je	.Lhrdbfw_2889
.Lhrdbfw_2893:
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
	je	.Lhrdbfw_2905
	cmpq	%rcx, %r8
	jne	.Lhrdbfw_2886
.Lhrdbfw_2889:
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
.Lhrdbfw_2882:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C119:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,114,101,113,117,105,114,101,115,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,10,0
	.align 8
.Lhrdbfw_C120:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,111,114,100,105,110,97,108,32,111,117,116,115,105,100,101,32,116,104,101,32,111,112,101,110,32,97,114,101,97,10,0
	.align 8
.Lhrdbfw_C121:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,116,121,112,101,32,109,105,115,109,97,116,99,104,10,0
	.align 8
.Lhrdbfw_C122:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,101,110,99,111,100,105,110,103,32,114,101,106,101,99,116,101,100,10,0
	.align 8
.Lhrdbfw_C123:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_fieldput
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
	je	.Lhrdbfw_2994
	movl	32992(%rdi), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_2995
	movq	%rcx, %rbx
	testq	%rcx, %rcx
	jle	.Lhrdbfw_2909
	movq	%rdx, %rcx
	movzwl	36(%rdi), %edx
	cmpq	%rbx, %rdx
	jl	.Lhrdbfw_2909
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
	je	.Lhrdbfw_2911
	ja	.Lhrdbfw_2912
	cmpb	$67, %r12b
	je	.Lhrdbfw_2913
	cmpb	$68, %r12b
	jne	.Lhrdbfw_2915
	cmpl	$11, %r11d
	je	.Lhrdbfw_2996
	cmpl	$1, %r11d
	jne	.Lhrdbfw_2915
	imulq	$33880, %rbp, %rcx
	leaq	4(%r9), %rdx
	salq	$4, %rdx
	addq	%rcx, %rdx
	addq	%rsi, %rdx
	movzbl	12(%rdx), %ecx
	movzwl	14(%rdx), %r8d
	testl	%ecx, %ecx
	je	.Lhrdbfw_2924
	subl	$1, %ecx
	leaq	(%rax,%r8), %rdx
	leaq	1(%rax,%r8), %rax
	addq	%rcx, %rax
	movq	%rax, %rcx
	subq	%rdx, %rcx
	andl	$1, %ecx
	je	.Lhrdbfw_2937
	movb	$32, (%rdx)
	addq	$1, %rdx
	cmpq	%rax, %rdx
	je	.Lhrdbfw_2920
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_2937:
	movb	$32, (%rdx)
	addq	$2, %rdx
	movb	$32, -1(%rdx)
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_2937
	.p2align 4
	.p2align 3
.Lhrdbfw_2920:
	imulq	$33880, %rbp, %rbp
	movq	24(%rsi,%rbp), %r10
	jmp	.Lhrdbfw_2924
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2912:
	cmpb	$78, %r12b
	jne	.Lhrdbfw_2915
	cmpl	$12, %r11d
	je	.Lhrdbfw_2997
	testl	%r11d, %r11d
	je	.Lhrdbfw_2946
	cmpl	$9, %r11d
	je	.Lhrdbfw_2946
	cmpl	$5, %r11d
	je	.Lhrdbfw_2998
	cmpl	$1, %r11d
	jne	.Lhrdbfw_2915
	imulq	$33880, %rbp, %rcx
	leaq	4(%r9), %rdx
	salq	$4, %rdx
	addq	%rcx, %rdx
	addq	%rsi, %rdx
	movzbl	12(%rdx), %ecx
	movzwl	14(%rdx), %r8d
	testl	%ecx, %ecx
	je	.Lhrdbfw_2924
	subl	$1, %ecx
	leaq	(%rax,%r8), %rdx
	leaq	1(%rax,%r8), %rax
	addq	%rcx, %rax
	movq	%rax, %rcx
	subq	%rdx, %rcx
	andl	$1, %ecx
	je	.Lhrdbfw_2935
	movb	$32, (%rdx)
	addq	$1, %rdx
	cmpq	%rax, %rdx
	je	.Lhrdbfw_2920
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2935:
	movb	$32, (%rdx)
	addq	$2, %rdx
	movb	$32, -1(%rdx)
	cmpq	%rax, %rdx
	je	.Lhrdbfw_2920
	movb	$32, (%rdx)
	addq	$2, %rdx
	movb	$32, -1(%rdx)
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_2935
	jmp	.Lhrdbfw_2920
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2911:
	cmpl	$3, %r11d
	je	.Lhrdbfw_2999
	cmpl	$1, %r11d
	jne	.Lhrdbfw_2915
	movzbl	12(%rdx), %ecx
	movzwl	14(%rdx), %r8d
	testl	%ecx, %ecx
	je	.Lhrdbfw_2924
	subl	$1, %ecx
	leaq	(%rax,%r8), %rdx
	leaq	1(%rax,%r8), %rax
	addq	%rcx, %rax
	movq	%rax, %rcx
	subq	%rdx, %rcx
	andl	$1, %ecx
	je	.Lhrdbfw_2940
	movb	$32, (%rdx)
	addq	$1, %rdx
	cmpq	%rax, %rdx
	je	.Lhrdbfw_2920
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_2940:
	movb	$32, (%rdx)
	addq	$2, %rdx
	movb	$32, -1(%rdx)
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_2940
	jmp	.Lhrdbfw_2920
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2913:
	leal	-2(%r11), %ecx
	andl	$-3, %ecx
	je	.Lhrdbfw_3000
	cmpl	$1, %r11d
	jne	.Lhrdbfw_2915
	movzbl	12(%rdx), %ecx
	movzwl	14(%rdx), %r8d
	testl	%ecx, %ecx
	je	.Lhrdbfw_2924
	subl	$1, %ecx
	leaq	(%rax,%r8), %rdx
	leaq	1(%rax,%r8), %rax
	addq	%rcx, %rax
	movq	%rax, %rcx
	subq	%rdx, %rcx
	andl	$1, %ecx
	je	.Lhrdbfw_2925
	movb	$32, (%rdx)
	addq	$1, %rdx
	cmpq	%rax, %rdx
	je	.Lhrdbfw_2920
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbfw_2925:
	movb	$32, (%rdx)
	addq	$2, %rdx
	movb	$32, -1(%rdx)
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_2925
	jmp	.Lhrdbfw_2920
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2999:
	cmpq	$1, %r8
	movzwl	14(%rdx), %ecx
	sbbl	%edx, %edx
	andl	$-14, %edx
	addl	$84, %edx
	movb	%dl, (%rax,%rcx)
	movq	24(%rdi), %r10
	.p2align 4
	.p2align 3
.Lhrdbfw_2924:
	movq	%r10, %rdx
	movq	%rdi, %rcx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.Lhrdbfw_3001
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33880, %rax, %rax
	addq	%rsi, %rax
	cmpq	$0, 33168(%rax)
	je	.Lhrdbfw_2906
	movzwl	33198(%rax), %eax
	addq	$1, %rax
	cmpq	%rbx, %rax
	je	.Lhrdbfw_3002
.Lhrdbfw_2906:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3000:
	movzwl	14(%rdx), %ecx
	movzbl	12(%rdx), %edx
	addq	%rax, %rcx
	movq	-8(%r8), %rax
	cmpq	%rax, %rdx
	cmovbe	%rdx, %rax
	testq	%rax, %rax
	je	.Lhrdbfw_2918
	movq	%rcx, %r10
	leaq	(%r8,%rax), %r11
	subq	%r8, %r10
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2919:
	movzbl	(%r8), %edx
	movb	%dl, (%r10,%r8)
	addq	$1, %r8
	cmpq	%r11, %r8
	jne	.Lhrdbfw_2919
	imulq	$33880, %rbp, %r8
	leaq	4(%r9), %rdx
	salq	$4, %rdx
	addq	%r8, %rdx
	movzbl	12(%rsi,%rdx), %edx
.Lhrdbfw_2918:
	cmpq	%rdx, %rax
	jnb	.Lhrdbfw_2920
	imulq	$33880, %rbp, %r8
	leaq	4(%r9), %rdx
	salq	$4, %rdx
	addq	%r8, %rdx
	addq	%rsi, %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_2921:
	movb	$32, (%rcx,%rax)
	movzbl	12(%rdx), %r8d
	addq	$1, %rax
	cmpq	%r8, %rax
	jb	.Lhrdbfw_2921
	jmp	.Lhrdbfw_2920
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2997:
	movzbl	%ch, %ecx
	movl	%ecx, %r9d
	movq	%rax, %rcx
	call	hrdbf_write_number_scaled.part.0
.Lhrdbfw_2928:
	cmpl	$3, %eax
	je	.Lhrdbfw_2915
	testl	%eax, %eax
	je	.Lhrdbfw_2920
	leaq	.Lhrdbfw_C122(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2996:
	movq	%rax, %rcx
	call	hrdbf_write_date
	jmp	.Lhrdbfw_2928
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3002:
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	jmp	hrdbf_app_rebuild_index
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2946:
	xorl	%r9d, %r9d
	movq	%rax, %rcx
	call	hrdbf_write_number_scaled.part.0
	jmp	.Lhrdbfw_2928
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2998:
	testq	%rcx, %rcx
	jns	.Lhrdbfw_2932
	movq	(%r8), %r8
.Lhrdbfw_2932:
	movq	%r8, %xmm2
	movq	%rax, %rcx
	call	hrdbf_write_number_double.part.0
	jmp	.Lhrdbfw_2928
.Lhrdbfw_2915:
	leaq	.Lhrdbfw_C121(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2909:
	leaq	.Lhrdbfw_C120(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3001:
	leaq	.Lhrdbfw_C123(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2994:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2995:
	leaq	.Lhrdbfw_C119(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C124:

.byte 104,98,99,58,32,68,66,70,32,100,101,108,101,116,101,47,114,101,99,97,108,108,32,114,101,113,117,105,114,101,115,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,10,0
	.align 8
.Lhrdbfw_C125:

.byte 104,98,99,58,32,68,66,70,32,100,101,108,101,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_delete
hrdbfw_app_delete:
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rcx
	imulq	$33880, %rax, %rax
	addq	%rax, %rcx
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_3011
	movl	32992(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_3012
	movq	24(%rcx), %rax
	movl	16(%rcx), %edx
	cmpq	%rax, %rdx
	jnb	.Lhrdbfw_3013
.Lhrdbfw_3003:
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3013:
	movzwl	34(%rcx), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rcx), %edx
	addq	32960(%rcx), %rax
	movb	$42, (%rax,%rdx)
	movq	24(%rcx), %rdx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	je	.Lhrdbfw_3003
	leaq	.Lhrdbfw_C125(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3012:
	leaq	.Lhrdbfw_C124(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3011:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C126:

.byte 104,98,99,58,32,68,66,70,32,114,101,99,97,108,108,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_recall
hrdbfw_app_recall:
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %rcx
	imulq	$33880, %rax, %rax
	addq	%rax, %rcx
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_3022
	movl	32992(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_3023
	movq	24(%rcx), %rax
	movl	16(%rcx), %edx
	cmpq	%rax, %rdx
	jnb	.Lhrdbfw_3024
.Lhrdbfw_3014:
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3024:
	movzwl	34(%rcx), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rcx), %edx
	addq	32960(%rcx), %rax
	movb	$32, (%rax,%rdx)
	movq	24(%rcx), %rdx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	je	.Lhrdbfw_3014
	leaq	.Lhrdbfw_C126(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3023:
	leaq	.Lhrdbfw_C124(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3022:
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
	imulq	$33880, %rax, %rax
	leaq	(%rcx,%rax), %rdx
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_3049
	movl	32992(%rdx), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_3028
	movzwl	36(%rdx), %ebp
	testw	%bp, %bp
	je	.Lhrdbfw_3030
	movq	%r8, %rdi
	movq	%r9, %r12
	leaq	64(%rcx,%rax), %r10
	xorl	%r8d, %r8d
	.p2align 4
	.p2align 3
.Lhrdbfw_3040:
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_3031:
	cmpb	$0, (%r10,%rax)
	je	.Lhrdbfw_3050
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbfw_3031
	cmpq	$11, %rbx
	je	.Lhrdbfw_3048
.Lhrdbfw_3032:
	addl	$1, %r8d
	addq	$16, %r10
	cmpl	%r8d, %ebp
	jne	.Lhrdbfw_3040
.Lhrdbfw_3030:
	movq	%rbx, %rdx
	movq	%rsi, %rcx
	call	hrdbfw_app_field_missing
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3050:
	cmpq	%rax, %rbx
	jne	.Lhrdbfw_3032
	testq	%rbx, %rbx
	je	.Lhrdbfw_3035
.Lhrdbfw_3048:
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_3039
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3051:
	addq	$1, %rcx
	cmpq	%rcx, %rbx
	je	.Lhrdbfw_3035
.Lhrdbfw_3039:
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
	je	.Lhrdbfw_3051
	cmpq	%rcx, %rbx
	jne	.Lhrdbfw_3032
.Lhrdbfw_3035:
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
.Lhrdbfw_3028:
	leaq	.Lhrdbfw_C119(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3049:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.Lhrdbfw_C127:

.byte 104,98,99,58,32,68,66,70,32,97,112,112,101,110,100,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_append
hrdbfw_app_append:
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$48, %rsp
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$33880, %rcx, %rcx
	addq	%rbx, %rcx
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_3058
	movl	32992(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_3059
	cmpq	$0, 33000(%rcx)
	je	.Lhrdbfw_3056
	leaq	44(%rsp), %rdx
	call	hrdbf_file_append.part.0
	testl	%eax, %eax
	jne	.Lhrdbfw_3056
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
.Lhrdbfw_3056:
	leaq	.Lhrdbfw_C127(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3058:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3059:
	leaq	.Lhrdbfw_C119(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C128:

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
	jne	.Lhrdbfw_3063
	movq	56(%rsp), %rax
	leave
	ret
.Lhrdbfw_3063:
	leaq	.Lhrdbfw_C128(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C129:

.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,99,97,110,110,111,116,32,101,110,116,101,114,32,73,54,52,32,111,112,101,114,97,116,105,111,110,10,0
	.align 8
.Lhrdbfw_C130:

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
	jne	.Lhrdbfw_3069
	cmpl	$12, %esi
	je	.Lhrdbfw_3076
	testl	%esi, %esi
	je	.Lhrdbfw_3072
	cmpl	$9, %esi
	je	.Lhrdbfw_3072
.Lhrdbfw_3069:
	leaq	.Lhrdbfw_C129(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3076:
	testl	$65280, %r11d
	jne	.Lhrdbfw_3077
.Lhrdbfw_3072:
	leaq	-16(%rbp), %rsp
	movq	%rbx, %rax
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3077:
	leaq	.Lhrdbfw_C130(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C131:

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
	jne	.Lhrdbfw_3081
	movslq	76(%rsp), %rax
	leave
	ret
.Lhrdbfw_3081:
	leaq	.Lhrdbfw_C131(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C132:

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
	jne	.Lhrdbfw_3083
	cmpb	$11, %r8b
	je	.Lhrdbfw_3090
.Lhrdbfw_3083:
	movq	%r11, 32(%rsp)
	leaq	32(%rsp), %rdx
	leaq	48(%rsp), %rcx
	movq	%rbx, 40(%rsp)
	leaq	72(%rsp), %r8
	call	hrv_compare
	testl	%eax, %eax
	jne	.Lhrdbfw_3091
	movq	72(%rsp), %rax
.Lhrdbfw_3082:
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3090:
	leaq	48(%rsp), %rdi
	movq	%rdi, %rcx
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_3085
	movq	%r11, 48(%rsp)
	movq	%rdi, %rcx
	movq	%rbx, 56(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_3085
	movq	$-1, %rax
	cmpq	%rbx, %rsi
	jb	.Lhrdbfw_3082
	xorl	%eax, %eax
	cmpq	%rsi, %rbx
	setb	%al
	jmp	.Lhrdbfw_3082
.Lhrdbfw_3091:
	leaq	.Lhrdbfw_C131(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3085:
	leaq	.Lhrdbfw_C132(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C133:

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
	jne	.Lhrdbfw_3093
	movq	-8(%rdx), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbfw_3103
	movabs	$-4294977025, %rcx
	addq	%r11, %rdx
	jmp	.Lhrdbfw_3095
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3113:
	btq	%rax, %rcx
	jc	.Lhrdbfw_3107
	addq	$1, %r11
	cmpq	%r11, %rdx
	je	.Lhrdbfw_3103
.Lhrdbfw_3095:
	movzbl	(%r11), %eax
	cmpb	$32, %al
	jbe	.Lhrdbfw_3113
.Lhrdbfw_3107:
	xorl	%eax, %eax
.Lhrdbfw_3092:
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3093:
	cmpl	$8, %ebx
	je	.Lhrdbfw_3114
	cmpl	$5, %ebx
	je	.Lhrdbfw_3115
	cmpl	$7, %ebx
	je	.Lhrdbfw_3107
	movq	%rcx, 32(%rsp)
	leaq	32(%rsp), %rcx
	movq	%rdx, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_3100
	cmpl	$12, %ebx
	ja	.Lhrdbfw_3100
	movl	$1, %eax
	movl	%ebx, %ecx
	salq	%cl, %rax
	testl	$6665, %eax
	jne	.Lhrdbfw_3101
	movl	$1, %eax
	cmpl	$1, %ebx
	je	.Lhrdbfw_3092
.Lhrdbfw_3100:
	leaq	.Lhrdbfw_C133(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3103:
	movq	-8(%rbp), %rbx
	movl	$1, %eax
	leave
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3114:
	movl	$1, %eax
	testq	%rdx, %rdx
	je	.Lhrdbfw_3092
	xorl	%eax, %eax
	cmpq	$0, -8(%rdx)
	sete	%al
	jmp	.Lhrdbfw_3092
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3115:
	testq	%rcx, %rcx
	js	.Lhrdbfw_3116
.Lhrdbfw_3099:
	movq	%r11, %xmm1
	pxor	%xmm0, %xmm0
	xorl	%eax, %eax
	movl	$0, %edx
	ucomisd	%xmm0, %xmm1
	setnp	%al
	cmovne	%rdx, %rax
	jmp	.Lhrdbfw_3092
.Lhrdbfw_3101:
	xorl	%eax, %eax
	testq	%r11, %r11
	sete	%al
	jmp	.Lhrdbfw_3092
.Lhrdbfw_3116:
	movq	(%rdx), %r11
	jmp	.Lhrdbfw_3099
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C134:

.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,100,105,118,105,115,105,111,110,32,98,121,32,122,101,114,111,10,0
	.align 8
.Lhrdbfw_C135:

.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,111,110,32,97,32,78,73,76,32,111,114,32,110,111,110,45,110,117,109,101,114,105,99,32,111,112,101,114,97,110,100,10,0
.Lhrdbfw_C136:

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
	je	.Lhrdbfw_3122
	cmpl	$1, %eax
	je	.Lhrdbfw_3123
	testl	%eax, %eax
	jne	.Lhrdbfw_3124
	movdqa	64(%rsp), %xmm0
	movq	%rbx, %rax
	movups	%xmm0, (%rbx)
	movq	-8(%rbp), %rbx
	leave
	ret
.Lhrdbfw_3122:
	leaq	.Lhrdbfw_C134(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3124:
	leaq	.Lhrdbfw_C136(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_3123:
	leaq	.Lhrdbfw_C135(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C137:

.byte 104,98,99,58,32,68,66,70,45,97,99,116,105,118,101,32,100,121,110,97,109,105,99,32,115,99,97,108,97,114,32,99,111,110,115,117,109,101,114,32,105,115,32,111,117,116,115,105,100,101,32,116,104,101,32,97,100,109,105,116,116,101,100,32,115,117,98,115,101,116,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_unsupported
hrdbfw_app_unsupported:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C137(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_fieldpos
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
	je	.Lhrdbfw_3140
	movzwl	36(%rcx), %ebp
	testw	%bp, %bp
	je	.Lhrdbfw_3141
	leaq	64(%rdx,%rax), %r9
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.Lhrdbfw_3139:
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbfw_3129:
	cmpb	$0, (%r9,%rax)
	je	.Lhrdbfw_3145
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbfw_3129
	cmpq	$11, %rdi
	je	.Lhrdbfw_3133
.Lhrdbfw_3132:
	addl	$1, %ebx
	addq	$16, %r9
	cmpl	%ebx, %ebp
	jne	.Lhrdbfw_3139
.Lhrdbfw_3141:
	xorl	%eax, %eax
.Lhrdbfw_3127:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3145:
	cmpq	%rax, %rdi
	jne	.Lhrdbfw_3132
	testq	%rdi, %rdi
	je	.Lhrdbfw_3135
.Lhrdbfw_3133:
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_3134
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_3138:
	addq	$1, %r8
	cmpq	%rax, %r8
	je	.Lhrdbfw_3135
.Lhrdbfw_3134:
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
	je	.Lhrdbfw_3138
	cmpq	%rax, %r8
	jne	.Lhrdbfw_3132
.Lhrdbfw_3135:
	leal	1(%rbx), %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
.Lhrdbfw_3140:
	movq	$-1, %rax
	jmp	.Lhrdbfw_3127
	.section .rdata,"dr"
	.align 8
hrdbfw_local_CSWTCH.578:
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
hrdbf_app_set_del:
.zero 4
.text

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
.zero 271040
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
.zero 32960
.text
	.align 8
.Lhrdbfw_C0:
	.long	0
	.long	1076101120
	.align 8
.Lhrdbfw_C116:
	.long	-798530048
	.long	1138748221
	.align 8
.Lhrdbfw_C117:
	.long	-798530048
	.long	-1008735427
	.align 8
.Lhrdbfw_C118:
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

hrdbf_app_fieldpos:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_fieldpos
    leave
    ret

hrdbf_app_select:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdi, %rcx
    call hrdbfw_app_select
    leave
    ret

hrdbf_app_alias_area:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_alias_area
    leave
    ret

hrdbf_app_select_alias:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_select_alias
    leave
    ret

hrdbf_app_alias_enter:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rsi, %rdx
    mov %rdi, %rcx
    call hrdbfw_app_alias_enter
    leave
    ret

hrdbf_app_selected:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_selected
    leave
    ret

hrdbf_app_used:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    call hrdbfw_app_used
    leave
    ret

hrdbf_app_alias:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r8
    call hrdbfw_app_alias
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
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
