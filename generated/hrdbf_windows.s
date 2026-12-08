	.text
	.p2align 4
hrdbfw_local_dset:
	leaq	32778(%rcx), %rax
	leaq	32937(%rcx), %r8
	jmp	.Lhrdbfw_2
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_4:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_3
.Lhrdbfw_2:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.Lhrdbfw_4
.Lhrdbfw_3:
	movb	$0, (%rax)
	ret
	.p2align 4
hrdbfw_local_dcat:
	leaq	32778(%rcx), %rax
	addq	$32937, %rcx
	jmp	.Lhrdbfw_7
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_9:
	addq	$1, %rax
	cmpq	%rax, %rcx
	jbe	.Lhrdbfw_8
.Lhrdbfw_7:
	cmpb	$0, (%rax)
	jne	.Lhrdbfw_9
	jmp	.Lhrdbfw_13
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_11:
	movb	%r8b, (%rax)
	addq	$1, %rdx
	addq	$1, %rax
.Lhrdbfw_13:
	cmpq	%rax, %rcx
	jbe	.Lhrdbfw_8
	movzbl	(%rdx), %r8d
	testb	%r8b, %r8b
	jne	.Lhrdbfw_11
.Lhrdbfw_8:
	movb	$0, (%rax)
	ret
	.p2align 4
hrv_to_double:
	pushq	%rbp
	movq	(%rcx), %rax
	movq	%rdx, %r10
	movq	8(%rcx), %rcx
	movl	%eax, %edx
	movq	%rsp, %rbp
	andq	$-16, %rsp
	andl	$255, %edx
	je	.Lhrdbfw_24
	cmpl	$9, %edx
	je	.Lhrdbfw_24
	cmpl	$12, %edx
	je	.Lhrdbfw_30
	movl	$1, %r9d
	cmpl	$5, %edx
	je	.Lhrdbfw_31
	leave
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_24:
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
.Lhrdbfw_31:
	movq	%rcx, %r11
	testq	%rax, %rax
	js	.Lhrdbfw_32
	shrq	$8, %rax
	movl	$2, %edx
	testl	%eax, %eax
	cmove	%edx, %eax
.Lhrdbfw_22:
	xorl	%r9d, %r9d
	movq	%r11, (%r10)
	movl	%eax, (%r8)
	movl	%r9d, %eax
	leave
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_30:
	pxor	%xmm0, %xmm0
	movzbl	%ah, %edx
	cvtsi2sdq	%rcx, %xmm0
	testb	$-1, %ah
	je	.Lhrdbfw_19
	movsd	.Lhrdbfw_C0(%rip), %xmm1
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_20:
	divsd	%xmm1, %xmm0
	addl	$1, %eax
	cmpl	%edx, %eax
	jne	.Lhrdbfw_20
.Lhrdbfw_19:
	xorl	%r9d, %r9d
	movsd	%xmm0, (%r10)
	movl	%r9d, %eax
	movl	%edx, (%r8)
	leave
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_32:
	movq	(%rcx), %r11
	movzwl	8(%rcx), %eax
	jmp	.Lhrdbfw_22
	.p2align 4
hrdbfw_local_bn_shl:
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
	ja	.Lhrdbfw_33
	movl	%edx, %ebp
	movq	%rcx, %r8
	movl	%edx, %r11d
	andl	$31, %ebp
	je	.Lhrdbfw_36
	testl	%r12d, %r12d
	je	.Lhrdbfw_37
	movl	$32, %esi
	leal	-1(%r12), %edx
	movq	%rcx, %rax
	xorl	%r10d, %r10d
	subl	%ebp, %esi
	leaq	4(%rcx,%rdx,4), %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_38:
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
	jne	.Lhrdbfw_38
	testl	%r10d, %r10d
	je	.Lhrdbfw_42
	leal	1(%r12), %eax
	movl	%r12d, %r12d
	movl	%eax, 288(%r8)
	movl	%r10d, (%r8,%r12,4)
.Lhrdbfw_42:
	cmpl	$31, %r11d
	jbe	.Lhrdbfw_33
	movl	288(%r8), %r10d
	leal	-1(%r10), %edx
	addl	%ebx, %r10d
	jmp	.Lhrdbfw_47
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_36:
	cmpl	$31, %edx
	jbe	.Lhrdbfw_33
	leal	-1(%r12), %edx
	testl	%r12d, %r12d
	je	.Lhrdbfw_40
.Lhrdbfw_47:
	movl	%edx, %eax
	addl	%ebx, %edx
	leaq	(%r8,%rax,4), %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_43:
	movl	(%rax), %r9d
	movl	%edx, %ecx
	subl	$1, %edx
	movl	%r9d, (%r8,%rcx,4)
	movq	%rax, %rcx
	subq	$4, %rax
	cmpq	%r8, %rcx
	jne	.Lhrdbfw_43
.Lhrdbfw_40:
	testl	%ebx, %ebx
	je	.Lhrdbfw_46
	leal	-1(%rbx), %edx
	movq	%r8, %rax
	leaq	4(%r8,%rdx,4), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_45:
	movl	$0, (%rax)
	addq	$4, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_45
.Lhrdbfw_46:
	movl	%r10d, 288(%r8)
.Lhrdbfw_33:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_37:
	cmpl	$31, %edx
	jbe	.Lhrdbfw_33
	movl	%ebx, %r10d
	jmp	.Lhrdbfw_40
	.p2align 4
hrdbfw_local_bn_divmod_1e9:
	pushq	%rdi
	pushq	%rsi
	pushq	%rbx
	movl	288(%rcx), %edi
	testl	%edi, %edi
	je	.Lhrdbfw_66
	leal	-1(%rdi), %r9d
	movq	%rcx, %r11
	xorl	%r8d, %r8d
	movabs	$19342813113834067, %rsi
	movl	%r9d, %eax
	leaq	(%rcx,%rax,4), %r10
	movq	%r10, %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_63:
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
	jne	.Lhrdbfw_63
	movl	%r8d, %eax
	cmpl	$1, %edi
	jne	.Lhrdbfw_64
	jmp	.Lhrdbfw_61
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_65:
	movl	%r9d, 288(%r11)
	subq	$4, %r10
	subl	$1, %r9d
	je	.Lhrdbfw_61
.Lhrdbfw_64:
	movl	(%r10), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_65
.Lhrdbfw_61:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_66:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4
hrdbfw_device_eq:
	testq	%rdx, %rdx
	je	.Lhrdbfw_87
	pushq	%rbx
	movq	%rdx, %r11
	movq	%rcx, %rbx
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_74
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_79:
	movzwl	(%rbx,%rcx,2), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpl	$26, %r10d
	cmovb	%r9d, %eax
	cmpl	%eax, %edx
	jne	.Lhrdbfw_81
	addq	$1, %rcx
	cmpq	%rcx, %r11
	je	.Lhrdbfw_78
.Lhrdbfw_74:
	movzbl	(%r8,%rcx), %edx
	testb	%dl, %dl
	jne	.Lhrdbfw_79
.Lhrdbfw_81:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_78:
	addq	%r11, %r8
	xorl	%eax, %eax
	popq	%rbx
	cmpb	$0, (%r8)
	sete	%al
	ret
.Lhrdbfw_87:
	xorl	%eax, %eax
	cmpb	$0, (%r8)
	sete	%al
	ret
	.p2align 4
hrdbfw_local_fset:
	leaq	hrdbfw_local_fsink(%rip), %r9
	movq	%r9, %rax
	leaq	159(%r9), %r8
	jmp	.Lhrdbfw_89
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_91:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_90
.Lhrdbfw_89:
	movzbl	(%rcx), %edx
	testb	%dl, %dl
	jne	.Lhrdbfw_91
.Lhrdbfw_90:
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
	jb	.Lhrdbfw_93
	jmp	.Lhrdbfw_94
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_95:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_94
.Lhrdbfw_93:
	movzbl	(%rcx), %edx
	testb	%dl, %dl
	jne	.Lhrdbfw_95
.Lhrdbfw_94:
	movb	$0, (%rax)
	subq	%r9, %rax
	movl	%eax, hrdbfw_local_fsink_len(%rip)
	ret
	.p2align 4
hrdbfw_local_nxvisit:
	cmpl	$63, %r8d
	ja	.Lhrdbfw_140
	movl	%edx, %r9d
	testl	%edx, %edx
	je	.Lhrdbfw_140
	testl	$1023, %edx
	jne	.Lhrdbfw_140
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
	ja	.Lhrdbfw_101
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
	jne	.Lhrdbfw_101
	movq	(%r10), %r14
	orl	%ecx, %edx
	movb	%dl, (%rax)
	movzwl	32(%rbx), %eax
	addq	%r14, %rdi
	movzwl	(%rdi), %r13d
	cmpw	%ax, %r13w
	ja	.Lhrdbfw_101
	testw	%r13w, %r13w
	jne	.Lhrdbfw_125
	testl	%r8d, %r8d
	je	.Lhrdbfw_125
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_101:
	movl	$1, %eax
.Lhrdbfw_97:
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
.Lhrdbfw_140:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_125:
	leal	4(%rax,%rax), %eax
	xorl	%r12d, %r12d
	leaq	4(%rdi), %r15
	movl	%eax, 40(%rsp)
.Lhrdbfw_106:
	movzwl	%r12w, %eax
	movzwl	2(%rdi,%rax,2), %r11d
	movq	%r11, %rax
	cmpl	40(%rsp), %r11d
	jl	.Lhrdbfw_101
	movzwl	34(%rbx), %edx
	addq	%rdx, %rax
	movq	%rdx, %r10
	cmpq	$1024, %rax
	ja	.Lhrdbfw_101
	testw	%r12w, %r12w
	je	.Lhrdbfw_103
	leal	-1(%r12), %edx
	leaq	2(%rdi), %rax
	movzwl	%dx, %edx
	leal	(%r11,%r10), %ebp
	leaq	(%r15,%rdx,2), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_105:
	movzwl	(%rax), %edx
	leal	(%rdx,%r10), %ecx
	cmpl	%ecx, %r11d
	jge	.Lhrdbfw_104
	cmpl	%ebp, %edx
	jl	.Lhrdbfw_101
.Lhrdbfw_104:
	addq	$2, %rax
	cmpq	%rsi, %rax
	jne	.Lhrdbfw_105
.Lhrdbfw_103:
	addl	$1, %r12d
	cmpw	%r12w, %r13w
	jnb	.Lhrdbfw_106
	movzwl	2(%rdi), %eax
	movl	(%rdi,%rax), %ebp
	testl	%ebp, %ebp
	jne	.Lhrdbfw_107
	movl	40(%rbx), %eax
	testl	%eax, %eax
	js	.Lhrdbfw_144
	cmpl	%r8d, %eax
	jne	.Lhrdbfw_101
.Lhrdbfw_107:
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
.Lhrdbfw_121:
	movzwl	2(%rsi), %r13d
	movl	(%rdi,%r13), %edx
	movq	%r13, %r12
	testl	%edx, %edx
	setne	%al
	cmpb	55(%rsp), %al
	jne	.Lhrdbfw_101
	testl	%ebp, %ebp
	jne	.Lhrdbfw_109
.Lhrdbfw_112:
	cmpq	%rsi, 40(%rsp)
	je	.Lhrdbfw_110
	movl	4(%rdi,%r13), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_114
	movq	8(%rbx), %rax
	movl	16(%rax), %eax
	cmpl	%edx, %eax
	jb	.Lhrdbfw_114
	cmpl	36(%rbx), %eax
	jbe	.Lhrdbfw_114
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
	jne	.Lhrdbfw_114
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
	je	.Lhrdbfw_115
	xorl	%ecx, %ecx
	leaq	(%r14,%r11), %r9
	addq	%r13, %r8
	jmp	.Lhrdbfw_116
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_146:
	addq	$1, %rcx
	cmpq	%rcx, %r12
	je	.Lhrdbfw_145
.Lhrdbfw_116:
	movzbl	(%r8,%rcx), %r13d
	cmpb	%r13b, (%r9,%rcx)
	je	.Lhrdbfw_146
.Lhrdbfw_114:
	movl	$4, %eax
	jmp	.Lhrdbfw_97
.Lhrdbfw_109:
	movl	64(%rsp), %r8d
	movq	%rbx, %rcx
	call	hrdbfw_local_nxvisit
	testl	%eax, %eax
	je	.Lhrdbfw_112
	jmp	.Lhrdbfw_97
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_145:
	movl	36(%rbx), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_124
.Lhrdbfw_143:
	movq	16(%r10), %r9
.Lhrdbfw_119:
	movl	%ecx, %r8d
	addl	$1, %ecx
	addq	$2, %rsi
	leaq	(%r9,%r8,8), %r8
	movl	%edx, (%r8)
	movl	%eax, 4(%r8)
	movl	%ecx, 36(%rbx)
	cmpq	%rsi, 56(%rsp)
	jne	.Lhrdbfw_121
.Lhrdbfw_110:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_97
.Lhrdbfw_144:
	movl	%r8d, 40(%rbx)
	jmp	.Lhrdbfw_107
.Lhrdbfw_124:
	movq	16(%r10), %r9
	leal	-1(%rcx), %r8d
	addq	%r14, %r12
	leaq	(%r9,%r8,8), %r8
	movl	4(%r8), %r10d
	movl	(%r8), %r13d
	addq	%r10, %r12
	leaq	(%r14,%r10), %r8
	movq	%r12, 72(%rsp)
	jmp	.Lhrdbfw_120
.Lhrdbfw_118:
	addq	$1, %r8
	cmpq	72(%rsp), %r8
	je	.Lhrdbfw_122
.Lhrdbfw_120:
	movq	%r8, %r12
	subq	%r10, %r12
	movzbl	(%r12,%r11), %r12d
	cmpb	%r12b, (%r8)
	je	.Lhrdbfw_118
	jb	.Lhrdbfw_119
	jmp	.Lhrdbfw_101
.Lhrdbfw_115:
	movl	36(%rbx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_143
	movq	16(%r10), %r9
	leal	-1(%rcx), %r8d
	movl	(%r9,%r8,8), %r13d
.Lhrdbfw_122:
	cmpl	%r13d, %edx
	ja	.Lhrdbfw_119
	jmp	.Lhrdbfw_101
	.p2align 4
	.globl	hrntx_open
hrntx_open:
	leaq	-2048(%r8), %rax
	movq	$0, (%rcx)
	cmpq	$67106816, %rax
	movq	$0, 8(%rcx)
	movl	$1, %eax
	movq	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	ja	.Lhrdbfw_168
	testq	%rdx, %rdx
	je	.Lhrdbfw_168
	testl	$1023, %r8d
	jne	.Lhrdbfw_169
	testq	%r9, %r9
	je	.Lhrdbfw_169
	cmpb	$0, 40(%r9)
	je	.Lhrdbfw_211
	cmpw	$6, (%rdx)
	movl	$2, %eax
	jne	.Lhrdbfw_211
	cmpw	$0, 16(%rdx)
	jne	.Lhrdbfw_211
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
	jmp	.Lhrdbfw_150
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_149:
	addq	$1, %rax
	cmpq	$486, %rax
	je	.Lhrdbfw_214
.Lhrdbfw_150:
	cmpq	$11, %rax
	jbe	.Lhrdbfw_149
	cmpb	$0, 538(%rdx,%rax)
	je	.Lhrdbfw_149
.Lhrdbfw_183:
	movl	$2, %eax
.Lhrdbfw_147:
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
.Lhrdbfw_168:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_211:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_169:
	ret
.Lhrdbfw_214:
	movzwl	14(%rdx), %r13d
	movl	$1, %eax
	leal	-1(%r13), %ecx
	cmpw	$254, %cx
	ja	.Lhrdbfw_147
	leal	8(%r13), %r14d
	cmpw	%r14w, 12(%rdx)
	jne	.Lhrdbfw_147
	movzwl	18(%rdx), %r15d
	leal	-1(%r15), %ecx
	cmpw	$509, %cx
	ja	.Lhrdbfw_147
	movl	%r15d, %ecx
	shrw $1, %cx
	cmpw	20(%rdx), %cx
	jne	.Lhrdbfw_147
	leal	1(%r15), %ecx
	movzwl	%r14w, %r11d
	xorl	%edi, %edi
	movzwl	%cx, %r10d
	addq	%rcx, %rcx
	imulq	%r11, %r10
	andl	$131070, %ecx
	leaq	2(%r10,%rcx), %rcx
	cmpq	$1024, %rcx
	jbe	.Lhrdbfw_151
	jmp	.Lhrdbfw_147
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_152:
	addq	$1, %rdi
	cmpq	$256, %rdi
	je	.Lhrdbfw_183
.Lhrdbfw_151:
	cmpb	$0, 22(%rdx,%rdi)
	jne	.Lhrdbfw_152
	testq	%rdi, %rdi
	je	.Lhrdbfw_183
	movzwl	36(%r9), %eax
	movw	%ax, 46(%rsp)
	testq	%rax, %rax
	je	.Lhrdbfw_183
	movq	%r8, 192(%rsp)
	movq	%r9, %rbp
	xorl	%r12d, %r12d
	movq	%rax, %r8
.Lhrdbfw_153:
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_162
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_215:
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
	jne	.Lhrdbfw_155
	addq	$1, %rcx
	cmpq	%rdi, %rcx
	jnb	.Lhrdbfw_154
	cmpq	$10, %rcx
	ja	.Lhrdbfw_154
.Lhrdbfw_162:
	movzbl	42(%rbp,%rcx), %eax
	testb	%al, %al
	jne	.Lhrdbfw_215
.Lhrdbfw_155:
	cmpq	%rdi, %rcx
	je	.Lhrdbfw_167
.Lhrdbfw_159:
	addq	$1, %r12
	addq	$16, %rbp
	cmpq	%r8, %r12
	jne	.Lhrdbfw_153
	jmp	.Lhrdbfw_183
.Lhrdbfw_154:
	cmpq	%rdi, %rcx
	jne	.Lhrdbfw_159
	cmpq	$11, %rcx
	je	.Lhrdbfw_160
.Lhrdbfw_167:
	movq	%r12, %rax
	salq	$4, %rax
	addq	%r9, %rax
	cmpb	$0, 42(%rcx,%rax)
	jne	.Lhrdbfw_159
.Lhrdbfw_160:
	movq	192(%rsp), %r8
	movl	%r12d, %r10d
	cmpw	%r12w, 46(%rsp)
	je	.Lhrdbfw_183
	movq	%r12, %rcx
	movl	$2, %eax
	salq	$4, %rcx
	addq	%r9, %rcx
	cmpb	$67, 53(%rcx)
	jne	.Lhrdbfw_147
	movzbl	54(%rcx), %ecx
	cmpw	%r13w, %cx
	jne	.Lhrdbfw_147
	movl	16(%r9), %eax
	cmpq	216(%rsp), %rax
	ja	.Lhrdbfw_189
	cmpq	$0, 208(%rsp)
	jne	.Lhrdbfw_190
	testl	%eax, %eax
	jne	.Lhrdbfw_189
.Lhrdbfw_190:
	movq	%r8, %rcx
	addq	$7, %rax
	shrq	$10, %rcx
	shrq	$3, %rax
	addq	$7, %rcx
	shrq	$3, %rcx
	cmpq	$0, 224(%rsp)
	je	.Lhrdbfw_189
	addq	%rcx, %rax
	cmpq	232(%rsp), %rax
	ja	.Lhrdbfw_189
	movq	224(%rsp), %r11
	addq	%r11, %rax
.Lhrdbfw_164:
	movb	$0, (%r11)
	addq	$1, %r11
	cmpq	%r11, %rax
	jne	.Lhrdbfw_164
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
	call	hrdbfw_local_nxvisit
	testl	%eax, %eax
	jne	.Lhrdbfw_165
	movq	200(%rsp), %r9
	movl	84(%rsp), %edx
	cmpl	16(%r9), %edx
	je	.Lhrdbfw_166
	movl	$4, %eax
.Lhrdbfw_165:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	jmp	.Lhrdbfw_147
.Lhrdbfw_166:
	movl	%edx, 24(%rbx)
	jmp	.Lhrdbfw_147
.Lhrdbfw_189:
	movl	$3, %eax
	jmp	.Lhrdbfw_147
	.p2align 4
hrdbfw_local_nxputslot:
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
.Lhrdbfw_218:
	xorl	%edx, %edx
	testq	%rcx, %rcx
	je	.Lhrdbfw_217
	movzbl	(%rcx,%rax), %edx
.Lhrdbfw_217:
	movb	%dl, 8(%r9,%rax)
	addq	$1, %rax
	cmpl	%eax, %r8d
	ja	.Lhrdbfw_218
	popq	%rbx
	ret
	.p2align 4
hrdbfw_local_cxleaf_header:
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
	jne	.Lhrdbfw_229
	movl	%esi, %ecx
	subl	$1, %ecx
	cmpb	$5, %cl
	jbe	.Lhrdbfw_231
.Lhrdbfw_229:
	movl	$1, %eax
.Lhrdbfw_223:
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
.Lhrdbfw_231:
	movl	%ebx, %r9d
	addl	%edx, %ebx
	movl	%r15d, %r11d
	movl	$1, %eax
	addl	%ebx, %r15d
	leal	0(,%rsi,8), %ecx
	cmpl	%ecx, %r15d
	jne	.Lhrdbfw_223
	movl	$1, %r8d
	movl	%edx, %ecx
	salq	%cl, %r8
	subl	$1, %r8d
	cmpl	%edi, %r8d
	jne	.Lhrdbfw_223
	movl	%eax, %edx
	movl	%r9d, %ecx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%edx, %ebp
	jne	.Lhrdbfw_223
	movl	%r11d, %ecx
	sall	%cl, %eax
	subl	$1, %eax
	cmpl	%r13d, %eax
	setne	%dl
	cmpl	%r10d, %ebp
	setb	%al
	orb	%al, %dl
	jne	.Lhrdbfw_229
	cmpl	%r10d, %r13d
	jb	.Lhrdbfw_229
	xorl	%edx, %edx
	movl	$488, %eax
	divl	%esi
	cmpl	%eax, %r14d
	seta	%al
	cmpw	$488, %r12w
	seta	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	jmp	.Lhrdbfw_223
	.p2align 4
hrdbfw_local_cxkey:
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
	je	.Lhrdbfw_233
	movl	%r8d, %ecx
	xorl	%r10d, %r10d
	imull	%edx, %ecx
	leal	24(%rcx), %eax
	leal	24(%rcx,%rdx), %r12d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_234:
	movl	%eax, %edx
	addl	$1, %eax
	movzbl	(%r11,%rdx), %edx
	salq	%cl, %rdx
	addl	$8, %ecx
	orq	%rdx, %r10
	cmpl	%r12d, %eax
	jne	.Lhrdbfw_234
	movq	96(%rsp), %rax
	andl	%r10d, %ebp
	movq	%r10, %rdx
	movl	%ebp, (%rax)
	movl	4(%rbx), %ecx
	shrq	%cl, %rdx
	andl	24(%rbx), %edx
	testl	%r8d, %r8d
	jne	.Lhrdbfw_235
	testl	%edx, %edx
	je	.Lhrdbfw_235
.Lhrdbfw_237:
	popq	%rbx
	movl	$1, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_235:
	addl	8(%rbx), %ecx
	shrq	%cl, %r10
	andl	28(%rbx), %r10d
	leal	(%rdx,%r10), %eax
	cmpl	%eax, %r9d
	jb	.Lhrdbfw_237
.Lhrdbfw_243:
	movl	%r9d, %r8d
	movq	(%rsi), %rcx
	subl	%eax, %r8d
	movl	%r8d, %ebp
	cmpq	%rbp, %rcx
	jb	.Lhrdbfw_237
	movzwl	(%rbx), %eax
	movl	16(%rbx), %ebx
	subq	%rbp, %rcx
	imulq	%rbx, %rax
	addq	$24, %rax
	cmpq	%rax, %rcx
	jb	.Lhrdbfw_237
	movq	%rcx, (%rsi)
	testl	%r8d, %r8d
	je	.Lhrdbfw_238
	xorl	%eax, %eax
	jmp	.Lhrdbfw_239
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_256:
	movq	(%rsi), %rcx
.Lhrdbfw_239:
	leaq	(%r11,%rax), %r8
	movzbl	(%r8,%rcx), %r8d
	leal	(%rdx,%rax), %ecx
	addq	$1, %rax
	movb	%r8b, (%rdi,%rcx)
	cmpq	%rax, %rbp
	jne	.Lhrdbfw_256
.Lhrdbfw_238:
	movl	%r9d, %eax
	subl	%r10d, %eax
	cmpl	%eax, %r9d
	jbe	.Lhrdbfw_242
	movl	%eax, %edx
	leal	-1(%r10), %ecx
	leaq	(%rdi,%rdx), %rax
	leaq	1(%rdi,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_241:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_241
.Lhrdbfw_242:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_233:
	movq	96(%rsp), %rax
	xorl	%r10d, %r10d
	movl	$0, (%rax)
	xorl	%eax, %eax
	jmp	.Lhrdbfw_243
	.p2align 4
hrdbfw_local_cxvisit:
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
	je	.Lhrdbfw_260
	cmpl	$1023, %edx
	ja	.Lhrdbfw_311
.Lhrdbfw_260:
	movl	$1, %r12d
.Lhrdbfw_257:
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
.Lhrdbfw_311:
	movl	%edx, %ebp
	andl	$511, %ebp
	jne	.Lhrdbfw_260
	movq	8(%rcx), %rax
	movl	%edx, %esi
	movq	%rcx, %rbx
	subq	$512, %rax
	cmpq	%rsi, %rax
	jb	.Lhrdbfw_260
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
	jne	.Lhrdbfw_260
	orl	%r9d, %ecx
	movb	%cl, (%rax)
	addq	(%rbx), %rsi
	xorl	%ecx, %ecx
	testl	%r8d, %r8d
	movzwl	(%rsi), %eax
	sete	%cl
	movl	%eax, %r9d
	cmpl	%eax, %ecx
	je	.Lhrdbfw_261
	cmpl	$1, %r8d
	movl	$2, %ecx
	adcl	$0, %ecx
	cmpl	%eax, %ecx
	jne	.Lhrdbfw_260
.Lhrdbfw_261:
	movl	%r8d, %eax
	movl	4(%rsi), %r10d
	leaq	(%rbx,%rax,4), %rax
	movl	56(%rax), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_312
	cmpl	%r10d, %ecx
	jne	.Lhrdbfw_260
	cmpl	%edx, 312(%rax)
	jne	.Lhrdbfw_260
.Lhrdbfw_283:
	movl	8(%rsi), %ecx
	cmpl	$-1, %ecx
	je	.Lhrdbfw_265
	cmpl	$1023, %ecx
	jbe	.Lhrdbfw_260
	testl	$511, %ecx
	jne	.Lhrdbfw_260
	movq	8(%rbx), %rdi
	movl	%ecx, %r11d
	leaq	-512(%rdi), %r10
	cmpq	%r10, %r11
	ja	.Lhrdbfw_260
.Lhrdbfw_265:
	movzwl	2(%rsi), %r13d
	andl	$2, %r9d
	movl	%edx, 56(%rax)
	movl	%ecx, 312(%rax)
	movq	%r13, %rdi
	je	.Lhrdbfw_266
	movl	52(%rbx), %eax
	testl	%eax, %eax
	js	.Lhrdbfw_313
	cmpl	%r8d, %eax
	jne	.Lhrdbfw_260
.Lhrdbfw_268:
	movq	24(%rbx), %rax
	leaq	112(%rsp), %r15
	movq	%rsi, %rcx
	movq	%r15, %r8
	movzwl	28(%rax), %edx
	call	hrdbfw_local_cxleaf_header
	movl	%eax, %r12d
	testl	%eax, %eax
	jne	.Lhrdbfw_257
	testl	%r13d, %r13d
	je	.Lhrdbfw_278
	leaq	100(%rsp), %rax
	movw	%di, 94(%rsp)
	movq	24(%rbx), %r14
	leaq	144(%rsp), %rbp
	movq	%rax, 72(%rsp)
	leaq	104(%rsp), %rax
	movq	%rax, 80(%rsp)
.Lhrdbfw_269:
	movq	72(%rsp), %rax
	movzwl	28(%r14), %r9d
	movl	%r12d, %r8d
	movq	%r15, %rdx
	movq	%rbp, 32(%rsp)
	movq	%rsi, %rcx
	movq	%rax, 48(%rsp)
	movq	80(%rsp), %rax
	movq	%rax, 40(%rsp)
	call	hrdbfw_local_cxkey
	testl	%eax, %eax
	jne	.Lhrdbfw_288
	movl	100(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_271
	movq	16(%rbx), %rdx
	movl	16(%rdx), %edx
	cmpl	%edx, %eax
	ja	.Lhrdbfw_271
	cmpl	48(%rbx), %edx
	jbe	.Lhrdbfw_271
	subl	$1, %eax
	movl	$1, %edi
	movl	%eax, %ecx
	shrl	$3, %eax
	addq	40(%rbx), %rax
	andl	$7, %ecx
	movzbl	(%rax), %edx
	sall	%cl, %edi
	testb	%dil, %dl
	jne	.Lhrdbfw_271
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
	je	.Lhrdbfw_272
	xorl	%eax, %eax
	leaq	(%r10,%rdx), %r8
	jmp	.Lhrdbfw_273
.Lhrdbfw_315:
	leaq	1(%rax), %rdx
	cmpq	%rdx, %rcx
	je	.Lhrdbfw_314
	movq	%rdx, %rax
.Lhrdbfw_273:
	movzbl	(%r8,%rax), %edi
	cmpb	%dil, 0(%rbp,%rax)
	je	.Lhrdbfw_315
.Lhrdbfw_271:
	movl	$4, %r12d
	jmp	.Lhrdbfw_257
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_312:
	cmpl	$-1, %r10d
	jne	.Lhrdbfw_260
	jmp	.Lhrdbfw_283
.Lhrdbfw_266:
	testl	%r13d, %r13d
	je	.Lhrdbfw_260
	movq	24(%rbx), %rax
	xorl	%edx, %edx
	movzwl	28(%rax), %ecx
	movl	$500, %eax
	leal	8(%rcx), %r10d
	divl	%r10d
	cmpl	%r13d, %eax
	jb	.Lhrdbfw_260
	movl	48(%rbx), %r9d
	movzwl	%cx, %edx
	leal	1(%r8), %r15d
	movl	%ecx, %eax
.Lhrdbfw_281:
	addl	$8, %eax
	movl	%r15d, %r8d
	movq	%rbx, %rcx
	movl	%r9d, %r14d
	imull	%ebp, %eax
	leal	12(%rax), %edi
	addq	%rsi, %rdi
	movl	4(%rdx,%rdi), %edx
	bswap	%edx
	call	hrdbfw_local_cxvisit
	movl	%eax, %r12d
	testl	%eax, %eax
	jne	.Lhrdbfw_257
	movl	48(%rbx), %r9d
	cmpl	%r14d, %r9d
	je	.Lhrdbfw_260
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
	jne	.Lhrdbfw_260
	movq	16(%rbx), %rax
	movq	(%rax), %r10
	testq	%rdx, %rdx
	je	.Lhrdbfw_279
	xorl	%eax, %eax
	addq	%r10, %rcx
	jmp	.Lhrdbfw_280
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_316:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbfw_279
.Lhrdbfw_280:
	movzbl	(%rcx,%rax), %r11d
	cmpb	%r11b, (%rdi,%rax)
	je	.Lhrdbfw_316
	jmp	.Lhrdbfw_260
.Lhrdbfw_313:
	movl	%r8d, 52(%rbx)
	jmp	.Lhrdbfw_268
.Lhrdbfw_279:
	addl	$1, %ebp
	cmpl	%ebp, %r13d
	je	.Lhrdbfw_257
	movzwl	%r8w, %eax
	jmp	.Lhrdbfw_281
.Lhrdbfw_314:
	movl	48(%rbx), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_286
.Lhrdbfw_310:
	movq	16(%r14), %rcx
.Lhrdbfw_276:
	movl	%edx, %eax
	movl	88(%rsp), %edi
	addl	$1, %edx
	addl	$1, %r12d
	leaq	(%rcx,%rax,8), %rax
	movl	%r9d, (%rax)
	movl	%edi, 4(%rax)
	movl	%edx, 48(%rbx)
	cmpl	%r12d, %r13d
	jne	.Lhrdbfw_269
	movzwl	94(%rsp), %edi
.Lhrdbfw_278:
	movl	128(%rsp), %edx
	movq	104(%rsp), %rax
	xorl	%r12d, %r12d
	imulq	%rdi, %rdx
	subq	$24, %rax
	subq	%rdx, %rax
	movzwl	114(%rsp), %edx
	cmpq	%rdx, %rax
	setne	%r12b
	jmp	.Lhrdbfw_257
.Lhrdbfw_286:
	movq	16(%r14), %rcx
	leal	-1(%rdx), %r8d
	leaq	(%rcx,%r8,8), %r8
	movl	4(%r8), %r11d
	movl	(%r8), %edi
	xorl	%r8d, %r8d
	addq	%r11, %r10
	jmp	.Lhrdbfw_277
.Lhrdbfw_275:
	leaq	1(%r8), %r11
	cmpq	%rax, %r8
	je	.Lhrdbfw_284
	movq	%r11, %r8
.Lhrdbfw_277:
	movzbl	0(%rbp,%r8), %r11d
	cmpb	%r11b, (%r10,%r8)
	je	.Lhrdbfw_275
	jb	.Lhrdbfw_276
	jmp	.Lhrdbfw_260
.Lhrdbfw_272:
	movl	48(%rbx), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_310
	movq	16(%r14), %rcx
	leal	-1(%rdx), %eax
	movl	(%rcx,%rax,8), %edi
.Lhrdbfw_284:
	cmpl	%edi, %r9d
	ja	.Lhrdbfw_276
	jmp	.Lhrdbfw_260
.Lhrdbfw_288:
	movl	%eax, %r12d
	jmp	.Lhrdbfw_257
	.p2align 4
hrdbfw_local_cxheader:
	movzbl	14(%rcx), %r9d
	movl	$2, %eax
	cmpl	%edx, %r9d
	jne	.Lhrdbfw_317
	cmpb	$1, 15(%rcx)
	jne	.Lhrdbfw_317
	cmpw	$1024, 16(%rcx)
	jne	.Lhrdbfw_317
	cmpw	$512, 18(%rcx)
	jne	.Lhrdbfw_317
	cmpw	$0, 502(%rcx)
	jne	.Lhrdbfw_317
	movl	%r8d, %edx
	movl	$20, %eax
	xorl	$1, %edx
	andl	$1, %edx
	jmp	.Lhrdbfw_320
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_340:
	cmpl	$23, %eax
	ja	.Lhrdbfw_327
.Lhrdbfw_319:
	addq	$1, %rax
	cmpq	$502, %rax
	je	.Lhrdbfw_339
.Lhrdbfw_320:
	cmpb	$0, (%rcx,%rax)
	je	.Lhrdbfw_319
	testb	%dl, %dl
	je	.Lhrdbfw_340
.Lhrdbfw_327:
	movl	$2, %eax
.Lhrdbfw_317:
	ret
.Lhrdbfw_339:
	testl	%r8d, %r8d
	je	.Lhrdbfw_321
	cmpb	$82, 20(%rcx)
	movl	$2, %eax
	jne	.Lhrdbfw_317
	cmpb	$67, 21(%rcx)
	jne	.Lhrdbfw_317
	cmpb	$72, 22(%rcx)
	jne	.Lhrdbfw_317
	cmpb	$66, 23(%rcx)
	jne	.Lhrdbfw_317
.Lhrdbfw_321:
	cmpw	$1, 506(%rcx)
	movl	$2, %eax
	jne	.Lhrdbfw_317
	movzwl	504(%rcx), %edx
	cmpw	%dx, 510(%rcx)
	jne	.Lhrdbfw_317
	xorl	%eax, %eax
	cmpw	$0, 508(%rcx)
	setne	%al
	addl	%eax, %eax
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
	jnb	.Lhrdbfw_342
	movq	33152(%rdx), %rdx
	movl	(%rdx,%r8,8), %edx
.Lhrdbfw_343:
	imulq	$33848, %rcx, %rcx
	addq	%rcx, %rax
	cmpq	%r9, %r8
	movq	%rdx, 24(%rax)
	setnb	39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_342:
	movl	16(%rdx), %edx
	addq	$1, %rdx
	jmp	.Lhrdbfw_343
	.p2align 4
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
	js	.Lhrdbfw_363
	jne	.Lhrdbfw_346
	movb	$48, (%rsp)
	movl	$1, %ecx
	subq	$1, %r11
	je	.Lhrdbfw_348
.Lhrdbfw_347:
	leaq	(%r8,%r9), %rdx
	leaq	(%rdx,%r11), %r10
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_352:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%r10, %rdx
	jne	.Lhrdbfw_352
	addq	%r9, %r11
.Lhrdbfw_348:
	movq	%rsp, %r10
	addq	%r11, %r8
	leaq	(%r10,%rcx), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_353:
	movzbl	-1(%rdx), %r9d
	subq	$1, %rdx
	addq	$1, %r8
	movb	%r9b, -1(%r8)
	cmpq	%r10, %rdx
	jne	.Lhrdbfw_353
	addq	$40, %rsp
	leaq	(%rcx,%r11), %rax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_363:
	negq	%r9
.Lhrdbfw_346:
	xorl	%ecx, %ecx
	leaq	-1(%rsp), %rbp
	movabs	$-3689348814741910323, %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_349:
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
	ja	.Lhrdbfw_349
	testq	%rdi, %rdi
	jns	.Lhrdbfw_355
	movb	$45, (%r8)
	addq	$2, %rbx
	movl	$1, %r9d
.Lhrdbfw_350:
	subq	%rbx, %r11
	jne	.Lhrdbfw_347
	movq	%r9, %r11
	jmp	.Lhrdbfw_348
.Lhrdbfw_355:
	movq	%rcx, %rbx
	xorl	%r9d, %r9d
	jmp	.Lhrdbfw_350
	.p2align 4
hrdbf_app_cursor_replant:
	movl	hrdbf_wa_cur(%rip), %r10d
	leaq	hrdbf_wa_tab(%rip), %r11
	movq	%rcx, %r8
	imulq	$33848, %r10, %rax
	addq	%r11, %rax
	movl	33160(%rax), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_369
	movq	33152(%rax), %r9
	xorl	%eax, %eax
	jmp	.Lhrdbfw_368
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_366:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbfw_365
.Lhrdbfw_368:
	movl	(%r9,%rax,8), %edx
	cmpq	%r8, %rdx
	jne	.Lhrdbfw_366
	imulq	$33848, %r10, %r10
	movq	%rax, 33216(%r11,%r10)
	ret
.Lhrdbfw_369:
	xorl	%ecx, %ecx
.Lhrdbfw_365:
	imulq	$33848, %r10, %r10
	movq	%rcx, 33216(%r11,%r10)
	ret
	.p2align 4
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
	je	.Lhrdbfw_374
	movq	$0, 64(%rbx)
	call CloseHandle
	testl	%eax, %eax
	je	.Lhrdbfw_386
.Lhrdbfw_374:
	xorl	%r12d, %r12d
.Lhrdbfw_373:
	movq	32(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_375
	xorl	%edx, %edx
	movl	$32768, %r8d
	call VirtualFree
	testl	%eax, %eax
	jne	.Lhrdbfw_387
	movl	$7, %r12d
.Lhrdbfw_375:
	movq	40(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_371
	xorl	%edx, %edx
	movl	$32768, %r8d
	call VirtualFree
	testl	%eax, %eax
	je	.Lhrdbfw_378
	movq	$0, 40(%rbx)
	movq	$0, 56(%rbx)
.Lhrdbfw_371:
	addq	$40, %rsp
	movl	%r12d, %eax
	popq	%rbx
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_387:
	movq	$0, 32(%rbx)
	movq	$0, 48(%rbx)
	jmp	.Lhrdbfw_375
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_386:
	movl	$7, %r12d
	jmp	.Lhrdbfw_373
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_378:
	movl	$7, %r12d
	addq	$40, %rsp
	movl	%r12d, %eax
	popq	%rbx
	popq	%r12
	ret
	.p2align 4
hrdbf_app_write:
	pushq	%r12
	movq	%rcx, %r12
	pushq	%rbx
	xorl	%ebx, %ebx
	subq	$72, %rsp
	cmpb	$0, (%rcx)
	je	.Lhrdbfw_389
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_390:
	addq	$1, %rbx
	cmpb	$0, (%r12,%rbx)
	jne	.Lhrdbfw_390
.Lhrdbfw_389:
	movl	$-12, %ecx
	call GetStdHandle
	leaq	60(%rsp), %r9
	movl	%ebx, %r8d
	movq	%r12, %rdx
	movq	$0, 32(%rsp)
	movq	%rax, %rcx
	call WriteFile
	addq	$72, %rsp
	popq	%rbx
	popq	%r12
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
	je	.Lhrdbfw_397
	leaq WriteFile(%rip), %rbp
	leaq	60(%rsp), %r12
	testq	%rbx, %rbx
	jne	.Lhrdbfw_398
	jmp	.Lhrdbfw_399
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_410:
	movl	60(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_397
	cmpq	%rax, %rbx
	jb	.Lhrdbfw_397
	addq	%rax, %rsi
	subq	%rax, %rbx
	je	.Lhrdbfw_399
.Lhrdbfw_398:
	movq	32968(%rdi), %rcx
	movq	%r12, %r9
	movl	%ebx, %r8d
	movq	%rsi, %rdx
	movl	$0, 60(%rsp)
	movq	$0, 32(%rsp)
	call	*%rbp
	testl	%eax, %eax
	jne	.Lhrdbfw_410
.Lhrdbfw_397:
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
.Lhrdbfw_399:
	addq	$64, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	ret
	.p2align 4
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
	ja	.Lhrdbfw_411
	movzwl	34(%rcx), %esi
	subq	$1, %rdx
	movzwl	56(%rax), %eax
	imulq	%rsi, %rdx
	movzwl	32(%rcx), %esi
	addq	%rsi, %rdx
	addq	%rax, %rdx
	addq	(%rcx), %rdx
	cmpb	$67, %r9b
	je	.Lhrdbfw_491
	cmpb	$78, %r9b
	je	.Lhrdbfw_492
	movzbl	(%rdx), %ecx
	cmpb	$68, %r9b
	je	.Lhrdbfw_493
	movl	%ecx, %eax
	andl	$-33, %eax
	cmpb	$84, %al
	je	.Lhrdbfw_438
	cmpb	$89, %al
	je	.Lhrdbfw_438
	movl	%ecx, %eax
	andl	$-9, %eax
	cmpb	$102, %al
	je	.Lhrdbfw_411
	subl	$32, %ecx
	movl	$5, %r11d
	cmpb	$46, %cl
	ja	.Lhrdbfw_411
	movabs	$70645769568257, %r11
	shrq	%cl, %r11
	notq	%r11
	sall	$31, %r11d
	sarl	$31, %r11d
	andl	$5, %r11d
.Lhrdbfw_411:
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
.Lhrdbfw_438:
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
.Lhrdbfw_492:
	movzbl	%bl, %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_415
	movq	%rdx, %r9
	xorl	%eax, %eax
	jmp	.Lhrdbfw_416
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_417:
	addl	$1, %eax
	addq	$1, %r9
	cmpl	%eax, %ecx
	je	.Lhrdbfw_415
.Lhrdbfw_416:
	movzbl	(%r9), %r11d
	cmpb	$32, %r11b
	je	.Lhrdbfw_417
	jmp	.Lhrdbfw_419
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_443:
	movl	%r9d, %ecx
.Lhrdbfw_419:
	cmpl	%eax, %ecx
	jbe	.Lhrdbfw_418
	leal	-1(%rcx), %ebx
	cmpb	$32, (%rdx,%rbx)
	movq	%rbx, %r9
	je	.Lhrdbfw_443
	leal	-43(%r11), %ebx
	andl	$253, %ebx
	je	.Lhrdbfw_421
	movabs	$9223372036854775807, %rdi
	xorl	%r12d, %r12d
.Lhrdbfw_441:
	movl	%eax, %ecx
	subl	%eax, %r9d
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	leaq	1(%rdx,%rcx), %rax
	leaq	(%rdx,%rcx), %r11
	xorl	%esi, %esi
	xorl	%edx, %edx
	movabs	$-3689348814741910323, %r13
	addq	%rax, %r9
	jmp	.Lhrdbfw_425
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_495:
	testl	%esi, %esi
	jne	.Lhrdbfw_462
	movl	$1, %esi
.Lhrdbfw_423:
	addq	$1, %r11
	cmpq	%r11, %r9
	je	.Lhrdbfw_494
.Lhrdbfw_425:
	movzbl	(%r11), %eax
	movq	%rax, %rcx
	cmpb	$46, %al
	je	.Lhrdbfw_495
.Lhrdbfw_462:
	subl	$48, %eax
	cmpl	$9, %eax
	ja	.Lhrdbfw_455
	movl	%eax, %r14d
	movq	%rdi, %rdx
	subq	%r14, %rdx
	movq	%rdx, %rax
	mulq	%r13
	shrq	$3, %rdx
	cmpq	%rbx, %rdx
	jb	.Lhrdbfw_452
	leaq	(%rbx,%rbx,4), %rax
	movl	$1, %edx
	leaq	-48(%rcx,%rax,2), %rbx
	testl	%esi, %esi
	je	.Lhrdbfw_423
	addl	$1, %ebp
	movl	%esi, %edx
	jmp	.Lhrdbfw_423
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_491:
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
.Lhrdbfw_493:
	leaq	8(%rdx), %rcx
	movq	%rdx, %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_434:
	cmpb	$32, (%rax)
	jne	.Lhrdbfw_454
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_434
	movl	$0, 24(%r8)
	xorl	%r11d, %r11d
	jmp	.Lhrdbfw_411
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_455:
	movl	$5, %r11d
	jmp	.Lhrdbfw_411
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_454:
	xorl	%r9d, %r9d
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_433:
	movzbl	(%rdx), %eax
	leal	-48(%rax), %r10d
	cmpb	$9, %r10b
	ja	.Lhrdbfw_455
	leal	(%r9,%r9,4), %r9d
	addq	$1, %rdx
	leal	-48(%rax,%r9,2), %r9d
	cmpq	%rcx, %rdx
	jne	.Lhrdbfw_433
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
	jbe	.Lhrdbfw_411
	cmpl	$11, %edx
	ja	.Lhrdbfw_411
	testl	%r10d, %r10d
	je	.Lhrdbfw_411
	leaq	hrdbfw_local_days.1(%rip), %r11
	movzbl	(%r11,%rdx), %edx
	cmpl	$2, %eax
	je	.Lhrdbfw_496
.Lhrdbfw_436:
	movl	$5, %r11d
	cmpl	%edx, %r10d
	ja	.Lhrdbfw_411
	movl	%r9d, 24(%r8)
	xorl	%r11d, %r11d
	jmp	.Lhrdbfw_411
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_421:
	movabs	$9223372036854775807, %r9
	cmpb	$45, %r11b
	sete	%dil
	sete	%r12b
	addl	$1, %eax
	movzbl	%dil, %edi
	movzbl	%r12b, %r12d
	addq	%r9, %rdi
.Lhrdbfw_422:
	cmpl	%eax, %ecx
	jbe	.Lhrdbfw_455
	leal	-1(%rcx), %r9d
	jmp	.Lhrdbfw_441
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_452:
	movl	$4, %r11d
	jmp	.Lhrdbfw_411
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_494:
	movl	$5, %r11d
	testl	%edx, %edx
	je	.Lhrdbfw_411
	cmpl	%ebp, %r10d
	jb	.Lhrdbfw_411
	leal	1(%rbp), %eax
	jbe	.Lhrdbfw_426
	movabs	$922337203685477580, %rcx
	cmpq	%rcx, %rbx
	jbe	.Lhrdbfw_427
	jmp	.Lhrdbfw_452
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_428:
	cmpq	%rcx, %rbx
	ja	.Lhrdbfw_452
.Lhrdbfw_427:
	leaq	(%rbx,%rbx,4), %rbx
	movl	%eax, %edx
	addl	$1, %eax
	addq	%rbx, %rbx
	cmpl	%edx, %r10d
	jne	.Lhrdbfw_428
	testl	%r12d, %r12d
	jne	.Lhrdbfw_440
.Lhrdbfw_431:
	movq	%rbx, 16(%r8)
	xorl	%r11d, %r11d
	jmp	.Lhrdbfw_411
.Lhrdbfw_418:
	je	.Lhrdbfw_415
	movl	%eax, %r9d
	movzbl	(%rdx,%r9), %r11d
	leal	-43(%r11), %r9d
	andl	$253, %r9d
	je	.Lhrdbfw_421
	movabs	$9223372036854775807, %rdi
	xorl	%r12d, %r12d
	jmp	.Lhrdbfw_422
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_415:
	movq	$0, 16(%r8)
	xorl	%r11d, %r11d
	jmp	.Lhrdbfw_411
.Lhrdbfw_496:
	movl	$3518437209, %eax
	imulq	%rax, %rcx
	shrq	$45, %rcx
	testb	$3, %cl
	jne	.Lhrdbfw_436
	imull	$-1030792151, %ecx, %ecx
	movl	%ecx, %eax
	rorl	$2, %eax
	cmpl	$42949672, %eax
	ja	.Lhrdbfw_437
	rorl	$4, %ecx
	cmpl	$10737418, %ecx
	ja	.Lhrdbfw_436
.Lhrdbfw_437:
	addl	$1, %edx
	jmp	.Lhrdbfw_436
.Lhrdbfw_426:
	testl	%r12d, %r12d
	je	.Lhrdbfw_431
	movabs	$-9223372036854775808, %rax
	cmpq	%rax, %rbx
	je	.Lhrdbfw_431
.Lhrdbfw_440:
	negq	%rbx
	jmp	.Lhrdbfw_431
	.p2align 4
hrdbfw_local_cxmark.isra.0:
	movq	%rcx, %r8
	movl	%edx, %ecx
	shrl	$3, %edx
	movl	$1, %eax
	andl	$7, %ecx
	addq	%r8, %rdx
	sall	%cl, %eax
	movzbl	(%rdx), %ecx
	testb	%al, %cl
	jne	.Lhrdbfw_497
	orl	%ecx, %eax
	movb	%al, (%rdx)
.Lhrdbfw_497:
	ret
	.p2align 4
	.globl	hrcdx_open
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
	ja	.Lhrdbfw_503
	movq	%rdx, %rdi
	testq	%rdx, %rdx
	je	.Lhrdbfw_503
	movq	%r8, %rsi
	testl	$511, %r8d
	jne	.Lhrdbfw_503
	movq	%r9, %rbp
	testq	%r9, %r9
	je	.Lhrdbfw_503
	cmpb	$0, 40(%r9)
	je	.Lhrdbfw_503
	movq	%rcx, %rbx
	movl	$1, %r8d
	movl	$224, %edx
	movq	%rdi, %rcx
	call	hrdbfw_local_cxheader
	testl	%eax, %eax
	jne	.Lhrdbfw_499
	cmpw	$10, 12(%rdi)
	movl	$2, %eax
	jne	.Lhrdbfw_499
	cmpw	$1, 510(%rdi)
	jne	.Lhrdbfw_499
	cmpb	$0, 512(%rdi)
	jne	.Lhrdbfw_499
	movl	(%rdi), %r12d
	cmpl	$1023, %r12d
	jbe	.Lhrdbfw_503
	testl	$511, %r12d
	jne	.Lhrdbfw_503
	movl	%r12d, %edx
	leaq	-512(%rsi), %r13
	cmpq	%r13, %rdx
	ja	.Lhrdbfw_503
	leaq	(%rdi,%rdx), %r14
	cmpw	$3, (%r14)
	jne	.Lhrdbfw_499
	cmpw	$1, 2(%rdi,%rdx)
	jne	.Lhrdbfw_499
	cmpl	$-1, 4(%rdi,%rdx)
	jne	.Lhrdbfw_503
	cmpl	$-1, 8(%rdi,%rdx)
	jne	.Lhrdbfw_503
	leaq	96(%rsp), %r10
	movl	$10, %edx
	movq	%r14, %rcx
	movq	%r10, %r8
	movq	%r10, 72(%rsp)
	call	hrdbfw_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbfw_499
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
	call	hrdbfw_local_cxkey
	testl	%eax, %eax
	jne	.Lhrdbfw_499
	movl	112(%rsp), %eax
	leal	24(%rax), %edx
	movq	88(%rsp), %rax
	subq	%rdx, %rax
	movzwl	98(%rsp), %edx
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_503
	movl	84(%rsp), %eax
	cmpl	$1023, %eax
	jbe	.Lhrdbfw_503
	testl	$511, %eax
	jne	.Lhrdbfw_503
	movl	%eax, %r11d
	cmpq	%r11, %r13
	jb	.Lhrdbfw_503
	leaq	-1024(%rsi), %rdx
	cmpq	%r11, %rdx
	jb	.Lhrdbfw_503
	cmpl	%r12d, %eax
	je	.Lhrdbfw_503
	leal	512(%rax), %r10d
	cmpl	%r12d, %r10d
	je	.Lhrdbfw_503
	movabs	$-8646911293074243583, %rdx
	xorl	%eax, %eax
	jmp	.Lhrdbfw_504
.Lhrdbfw_577:
	movq	%rdx, %r14
	shrq	%cl, %r14
	movq	%r14, %rcx
	andb	$1, %cl
	je	.Lhrdbfw_541
	addq	$1, %rax
	cmpq	$10, %rax
	je	.Lhrdbfw_576
.Lhrdbfw_504:
	movzbl	(%r15,%rax), %ecx
	subl	$32, %ecx
	cmpb	$63, %cl
	jbe	.Lhrdbfw_577
.Lhrdbfw_541:
	movl	$2, %eax
	jmp	.Lhrdbfw_499
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_503:
	movl	$1, %eax
.Lhrdbfw_499:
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
.Lhrdbfw_576:
	xorl	%r8d, %r8d
	leaq	(%rdi,%r11), %rcx
	movl	$96, %edx
	call	hrdbfw_local_cxheader
	testl	%eax, %eax
	jne	.Lhrdbfw_499
	movzwl	510(%rdi,%r11), %eax
	leaq	-2(%rax), %rdx
	cmpq	$254, %rdx
	ja	.Lhrdbfw_541
	movl	%r10d, %edx
	leaq	(%rdx,%rax), %rcx
	cmpb	$0, -1(%rdi,%rcx)
	jne	.Lhrdbfw_541
	cmpb	$0, (%rdi,%rcx)
	jne	.Lhrdbfw_541
	xorl	%ecx, %ecx
	leaq	(%rdi,%rdx), %r14
	subq	$1, %rax
.Lhrdbfw_505:
	cmpb	$0, (%r14,%rcx)
	je	.Lhrdbfw_541
	addq	$1, %rcx
	cmpq	%rcx, %rax
	ja	.Lhrdbfw_505
	movzwl	36(%rbp), %ecx
	xorl	%r9d, %r9d
	movl	%ecx, 72(%rsp)
	movq	%rcx, %r8
.Lhrdbfw_506:
	cmpq	%r9, %r8
	jbe	.Lhrdbfw_541
	movq	%r9, %r10
	xorl	%edx, %edx
	salq	$4, %r10
	addq	%rbp, %r10
.Lhrdbfw_515:
	movzbl	42(%r10,%rdx), %ecx
	testb	%cl, %cl
	je	.Lhrdbfw_509
	leal	-97(%rcx), %r13d
	cmpb	$25, %r13b
	ja	.Lhrdbfw_510
	subl	$32, %ecx
.Lhrdbfw_510:
	movzbl	(%r14,%rdx), %r13d
	leal	-97(%r13), %r15d
	cmpb	$25, %r15b
	ja	.Lhrdbfw_511
	subl	$32, %r13d
.Lhrdbfw_511:
	cmpb	%cl, %r13b
	jne	.Lhrdbfw_509
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.Lhrdbfw_507
	cmpq	$11, %rdx
	jne	.Lhrdbfw_515
	cmpq	$11, %rax
	jne	.Lhrdbfw_509
.Lhrdbfw_513:
	cmpl	%r9d, 72(%rsp)
	je	.Lhrdbfw_541
	cmpb	$67, 53(%r10)
	jne	.Lhrdbfw_541
	movzbl	54(%r10), %eax
	cmpb	$-16, %al
	ja	.Lhrdbfw_540
	cmpw	12(%rdi,%r11), %ax
	jne	.Lhrdbfw_541
	movl	16(%rbp), %eax
	cmpq	1080(%rsp), %rax
	ja	.Lhrdbfw_545
	cmpq	$0, 1072(%rsp)
	jne	.Lhrdbfw_547
	testl	%eax, %eax
	jne	.Lhrdbfw_545
.Lhrdbfw_547:
	movq	%rsi, %r11
	addq	$7, %rax
	shrq	$9, %r11
	shrq	$3, %rax
	addq	$7, %r11
	shrq	$3, %r11
	cmpq	$0, 1088(%rsp)
	je	.Lhrdbfw_545
	addq	%r11, %rax
	cmpq	1096(%rsp), %rax
	ja	.Lhrdbfw_545
	xorl	%edx, %edx
.Lhrdbfw_517:
	movq	1088(%rsp), %rcx
	movb	$0, (%rcx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_517
	movzbl	(%rcx), %eax
	testb	$1, %al
	jne	.Lhrdbfw_518
	orl	$1, %eax
	movb	%al, (%rcx)
.Lhrdbfw_518:
	testb	$2, %al
	jne	.Lhrdbfw_519
	movq	1088(%rsp), %rcx
	orl	$2, %eax
	movb	%al, (%rcx)
.Lhrdbfw_519:
	movq	1088(%rsp), %rcx
	movl	%r12d, %edx
	shrl	$9, %edx
	call	hrdbfw_local_cxmark.isra.0
	movl	84(%rsp), %edx
	movq	1088(%rsp), %rcx
	shrl	$9, %edx
	call	hrdbfw_local_cxmark.isra.0
	movl	84(%rsp), %edx
	movq	1088(%rsp), %rcx
	shrl	$9, %edx
	addl	$1, %edx
	call	hrdbfw_local_cxmark.isra.0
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
.Lhrdbfw_520:
	movl	$0, 312(%rax)
	addq	$4, %rax
	movl	$0, 52(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_520
	movl	84(%rsp), %eax
	xorl	%r8d, %r8d
	movq	%rsi, %rcx
	movl	(%rdi,%rax), %edx
	call	hrdbfw_local_cxvisit
	testl	%eax, %eax
	je	.Lhrdbfw_578
.Lhrdbfw_521:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	jmp	.Lhrdbfw_499
.Lhrdbfw_507:
	cmpq	$11, %rax
	je	.Lhrdbfw_513
	movq	%r9, %rdx
	salq	$4, %rdx
	addq	%rbp, %rdx
	cmpb	$0, 42(%rdx,%rax)
	je	.Lhrdbfw_513
.Lhrdbfw_509:
	addq	$1, %r9
	jmp	.Lhrdbfw_506
.Lhrdbfw_545:
	movl	$3, %eax
	jmp	.Lhrdbfw_499
.Lhrdbfw_540:
	movl	$5, %eax
	jmp	.Lhrdbfw_499
.Lhrdbfw_578:
	movl	432(%rsp), %ecx
	movl	$4, %eax
	cmpl	16(%rbp), %ecx
	jne	.Lhrdbfw_521
	xorl	%edx, %edx
	jmp	.Lhrdbfw_523
.Lhrdbfw_579:
	cmpq	$63, %rdx
	ja	.Lhrdbfw_548
.Lhrdbfw_523:
	movl	56(%rsi,%rdx,4), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_522
	xorl	%eax, %eax
	cmpl	$-1, 312(%rsi,%rdx,4)
	setne	%al
.Lhrdbfw_522:
	addq	$1, %rdx
	testb	$1, %al
	je	.Lhrdbfw_579
.Lhrdbfw_548:
	testl	%eax, %eax
	jne	.Lhrdbfw_521
	movl	%ecx, 24(%rbx)
	jmp	.Lhrdbfw_499
	.p2align 4
hrdbfw_release.isra.0:
	movl	$32768, %r8d
	xorl	%edx, %edx
	jmp VirtualFree
	.p2align 4
hrdbfw_local_put_number.isra.0:
	movl	48(%rsp), %r10d
	movl	$3, %eax
	cmpb	$78, %dl
	jne	.Lhrdbfw_581
	movzwl	%r9w, %r9d
	movzbl	%r8b, %edx
	addq	%r9, %rcx
	cmpl	%r10d, %edx
	jb	.Lhrdbfw_602
	subl	%r10d, %edx
	je	.Lhrdbfw_587
	leal	-1(%rdx), %r9d
	movq	%rcx, %rax
	addq	%rcx, %r9
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_588:
	movq	%rax, %r8
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%r9, %r8
	jne	.Lhrdbfw_588
.Lhrdbfw_587:
	testl	%r10d, %r10d
	je	.Lhrdbfw_586
	movq	40(%rsp), %r11
	leal	-1(%r10), %eax
	leaq	1(%r11,%rax), %r10
	subl	%r11d, %edx
	movq	%r11, %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_589:
	movzbl	(%rax), %r9d
	leal	(%rdx,%rax), %r8d
	addq	$1, %rax
	movb	%r9b, (%rcx,%r8)
	cmpq	%r10, %rax
	jne	.Lhrdbfw_589
.Lhrdbfw_586:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_581:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_602:
	movzbl	%r8b, %r8d
	leaq	(%rcx,%r8), %rax
	testl	%edx, %edx
	je	.Lhrdbfw_586
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_585:
	movb	$42, (%rcx)
	addq	$1, %rcx
	cmpq	%rax, %rcx
	je	.Lhrdbfw_586
	movb	$42, (%rcx)
	addq	$1, %rcx
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_585
	jmp	.Lhrdbfw_586
	.p2align 4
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
	ja	.Lhrdbfw_603
	movq	%rcx, %r12
	movq	%rdx, %rbx
	movq	%r8, %rcx
	movzbl	12(%rdx), %r8d
	cmpl	$17, %r9d
	ja	.Lhrdbfw_629
	cmpb	%r8b, %r13b
	jnb	.Lhrdbfw_629
	xorl	%r11d, %r11d
	testq	%rcx, %rcx
	jns	.Lhrdbfw_605
	negq	%rcx
	movl	$1, %r11d
.Lhrdbfw_605:
	movzbl	%r13b, %ebp
	cmpl	%ebp, %r9d
	jbe	.Lhrdbfw_606
	movl	%r9d, %eax
	subl	%ebp, %eax
	je	.Lhrdbfw_607
	xorl	%edx, %edx
	movl	$1, %r9d
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_608:
	leaq	(%r9,%r9,4), %r9
	addl	$1, %edx
	addq	%r9, %r9
	cmpl	%edx, %eax
	jne	.Lhrdbfw_608
	movq	%rcx, %rax
	xorl	%edx, %edx
	divq	%r9
	shrq $1, %r9
	movq	%rax, %rcx
	cmpq	%r9, %rdx
	jb	.Lhrdbfw_609
.Lhrdbfw_607:
	addq	$1, %rcx
.Lhrdbfw_609:
	leaq	48(%rsp), %r9
	xorl	%r10d, %r10d
	movabs	$-3689348814741910323, %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_614:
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
	ja	.Lhrdbfw_614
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
	ja	.Lhrdbfw_657
	testl	%r11d, %r11d
	je	.Lhrdbfw_620
	movb	$45, 96(%rsp)
.Lhrdbfw_620:
	cmpl	%r10d, %ebp
	jb	.Lhrdbfw_658
	leal	1(%r11), %edx
	movl	%r11d, %r11d
	movb	$48, 96(%rsp,%r11)
.Lhrdbfw_622:
	testb	%r13b, %r13b
	je	.Lhrdbfw_624
	cmpl	%r10d, %ebp
	movl	%edx, %ecx
	leal	1(%rdx), %eax
	cmovbe	%ebp, %r10d
	movb	$46, 96(%rsp,%rcx)
	subl	%r10d, %ebp
	je	.Lhrdbfw_625
	leal	1(%rbp,%rdx), %r11d
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_626:
	movl	%edx, %ecx
	addl	$1, %edx
	movb	$48, 96(%rsp,%rcx)
	cmpl	%r11d, %edx
	jne	.Lhrdbfw_626
	addl	%ebp, %eax
.Lhrdbfw_625:
	leal	(%r10,%rax), %edx
	leal	-1(%r10,%rax), %r11d
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_627:
	movl	%r11d, %r10d
	movl	%eax, %ecx
	subl	%eax, %r10d
	addl	$1, %eax
	movzbl	48(%rsp,%r10), %r10d
	movb	%r10b, 96(%rsp,%rcx)
	cmpl	%edx, %eax
	jne	.Lhrdbfw_627
.Lhrdbfw_624:
	leaq	96(%rsp), %rax
	movzbl	11(%rbx), %r10d
	movl	%edx, 40(%rsp)
	movq	%r12, %rcx
	movq	%rax, 32(%rsp)
	movl	%r10d, %edx
	call	hrdbfw_local_put_number.isra.0
.Lhrdbfw_603:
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
.Lhrdbfw_629:
	movl	$4, %eax
	jmp	.Lhrdbfw_603
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_606:
	jnb	.Lhrdbfw_609
	movl	%ebp, %r10d
	subl	%r9d, %r10d
	je	.Lhrdbfw_609
	movabs	$1844674407370955161, %rdx
	cmpq	%rdx, %rcx
	ja	.Lhrdbfw_610
	xorl	%eax, %eax
	jmp	.Lhrdbfw_611
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_613:
	cmpq	%rdx, %rcx
	ja	.Lhrdbfw_610
.Lhrdbfw_611:
	leaq	(%rcx,%rcx,4), %rcx
	addl	$1, %eax
	addq	%rcx, %rcx
	cmpl	%eax, %r10d
	jne	.Lhrdbfw_613
	jmp	.Lhrdbfw_609
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_658:
	testl	%r14d, %r14d
	je	.Lhrdbfw_633
	movl	%ecx, %edx
	addl	%r11d, %esi
	jmp	.Lhrdbfw_623
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_659:
	movl	%esi, %eax
	movl	%edi, %r11d
	subl	%edi, %eax
	movzbl	48(%rsp,%rax), %eax
.Lhrdbfw_623:
	leal	1(%r11), %edi
	movl	%r11d, %r11d
	movb	%al, 96(%rsp,%r11)
	cmpl	%ecx, %edi
	jne	.Lhrdbfw_659
	jmp	.Lhrdbfw_622
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_657:
	xorl	%eax, %eax
	leaq	(%r12,%r9), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_618:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %edi
	ja	.Lhrdbfw_618
	xorl	%eax, %eax
	jmp	.Lhrdbfw_603
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_610:
	movzwl	14(%rbx), %edx
	xorl	%eax, %eax
	addq	%r12, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_612:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %r8d
	ja	.Lhrdbfw_612
	xorl	%eax, %eax
	jmp	.Lhrdbfw_603
.Lhrdbfw_633:
	movl	%r11d, %edx
	jmp	.Lhrdbfw_622
	.p2align 4
hrdbfw_local_bn_shr_round:
	xorl	%eax, %eax
	testl	%edx, %edx
	je	.Lhrdbfw_709
	pushq	%rdi
	movq	%rcx, %r9
	movl	%edx, %r8d
	pushq	%rsi
	pushq	%rbx
	movl	288(%rcx), %r11d
	movl	%r11d, %r10d
	sall	$5, %r10d
	cmpl	%edx, %r10d
	jbe	.Lhrdbfw_712
	leal	-1(%rdx), %ecx
	cmpl	%ecx, %r10d
	ja	.Lhrdbfw_668
	xorl	%edx, %edx
	cmpl	$1, %r8d
	je	.Lhrdbfw_670
.Lhrdbfw_669:
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_673
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_672:
	leal	1(%rcx), %eax
	addl	$2, %ecx
	cmpl	%ecx, %r8d
	jbe	.Lhrdbfw_713
	movl	%eax, %ecx
.Lhrdbfw_673:
	cmpl	%ecx, %r10d
	jbe	.Lhrdbfw_672
	movl	%ecx, %eax
	shrl	$5, %eax
	movl	(%r9,%rax,4), %eax
	shrl	%cl, %eax
	andl	$1, %eax
	je	.Lhrdbfw_672
.Lhrdbfw_671:
	leal	(%rax,%rdx,2), %eax
	cmpl	$31, %r8d
	jbe	.Lhrdbfw_670
	movl	%r8d, %esi
	shrl	$5, %esi
	cmpl	%esi, %r11d
	jbe	.Lhrdbfw_678
	leal	-1(%r11), %ecx
	movq	%r9, %rdx
	movl	%esi, %r10d
	subl	%esi, %ecx
	leaq	4(%r9,%rcx,4), %rbx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_677:
	movl	(%rdx,%r10,4), %ecx
	addq	$4, %rdx
	movl	%ecx, -4(%rdx)
	cmpq	%rbx, %rdx
	jne	.Lhrdbfw_677
.Lhrdbfw_678:
	movl	%r11d, %edx
	subl	%esi, %edx
	movl	%edx, 288(%r9)
	cmpl	%edx, %r11d
	jbe	.Lhrdbfw_670
	movl	%edx, %ecx
	leal	-1(%rsi), %r10d
	leaq	(%r9,%rcx,4), %rdx
	addq	%r10, %rcx
	leaq	4(%r9,%rcx,4), %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_679:
	movl	$0, (%rdx)
	addq	$4, %rdx
	cmpq	%rcx, %rdx
	jne	.Lhrdbfw_679
.Lhrdbfw_670:
	movl	%r8d, %r11d
	andl	$31, %r11d
	je	.Lhrdbfw_660
	movl	288(%r9), %ecx
	leal	-1(%rcx), %edi
	cmpl	$1, %ecx
	jbe	.Lhrdbfw_680
	movl	$32, %ebx
	subl	$2, %ecx
	movq	%r9, %rdx
	subl	%r11d, %ebx
	leaq	4(%r9,%rcx,4), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_681:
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
	jne	.Lhrdbfw_681
	movl	%edi, %r8d
	movl	%r11d, %ecx
	movl	(%r9,%r8,4), %edx
	shrl	%cl, %edx
	movl	%edx, (%r9,%r8,4)
	testl	%edx, %edx
	jne	.Lhrdbfw_660
	movl	%edi, 288(%r9)
	jmp	.Lhrdbfw_660
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_712:
	testl	%r10d, %r10d
	je	.Lhrdbfw_663
	xorl	%r11d, %r11d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_665:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%r9,%rdx,4), %edx
	shrl	%cl, %edx
	andl	$1, %edx
	cmovne	%edx, %eax
	cmovne	%ecx, %r11d
	addl	$1, %ecx
	cmpl	%ecx, %r10d
	jne	.Lhrdbfw_665
	testl	%eax, %eax
	je	.Lhrdbfw_663
	xorl	%ebx, %ebx
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_666:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%r9,%rdx,4), %edx
	shrl	%cl, %edx
	addl	$1, %ecx
	andl	$1, %edx
	addl	%edx, %ebx
	cmpl	%ecx, %r10d
	jne	.Lhrdbfw_666
	subl	$1, %r8d
	cmpl	%r11d, %r8d
	ja	.Lhrdbfw_663
	jne	.Lhrdbfw_688
	movl	$2, %eax
	cmpl	$1, %ebx
	je	.Lhrdbfw_663
.Lhrdbfw_688:
	movl	$3, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_663:
	movl	$1, 288(%r9)
	movl	$0, (%r9)
.Lhrdbfw_660:
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_709:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_668:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%r9,%rdx,4), %edx
	shrl	%cl, %edx
	andl	$1, %edx
	cmpl	$1, %r8d
	jne	.Lhrdbfw_669
	jmp	.Lhrdbfw_671
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_713:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_671
.Lhrdbfw_680:
	movl	%r11d, %ecx
	shrl	%cl, (%r9,%rdi,4)
	jmp	.Lhrdbfw_660
	.p2align 4
hrdbfw_local_fdec:
	pushq	%rsi
	movq	%rcx, %r8
	xorl	%r10d, %r10d
	movabs	$-3689348814741910323, %r9
	pushq	%rbx
	subq	$56, %rsp
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_715:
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
	jbe	.Lhrdbfw_723
	cmpl	$19, %r10d
	jbe	.Lhrdbfw_715
.Lhrdbfw_723:
	leaq	hrdbfw_local_fsink(%rip), %rbx
	movl	hrdbfw_local_fsink_len(%rip), %edx
	leaq	14(%rsp), %rsi
	leaq	159(%rbx), %r9
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_721:
	movl	%edx, %eax
	movb	%cl, 14(%rsp)
	leal	-1(%r10), %r11d
	movq	%rsi, %rdx
	addq	%rbx, %rax
	movb	$0, 15(%rsp)
	cmpq	%r9, %rax
	jb	.Lhrdbfw_717
	jmp	.Lhrdbfw_718
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_719:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %r8
	cmpq	%r9, %rax
	jnb	.Lhrdbfw_718
	movzbl	1(%rdx), %ecx
	movq	%r8, %rdx
.Lhrdbfw_717:
	testb	%cl, %cl
	jne	.Lhrdbfw_719
.Lhrdbfw_718:
	movb	$0, (%rax)
	subq	%rbx, %rax
	movl	%eax, hrdbfw_local_fsink_len(%rip)
	movl	%eax, %edx
	testl	%r11d, %r11d
	je	.Lhrdbfw_714
	leal	-2(%r10), %eax
	movl	%r11d, %r10d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.Lhrdbfw_721
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_714:
	addq	$56, %rsp
	popq	%rbx
	popq	%rsi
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
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_735:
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
	je	.Lhrdbfw_731
	movq	$0, -168(%rbx)
	call	*%rbp
.Lhrdbfw_731:
	movq	-192(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_733
	xorl	%edx, %edx
	movl	$32768, %r8d
	call	*%rdi
	testl	%eax, %eax
	je	.Lhrdbfw_733
	movq	$0, -192(%rbx)
	movq	$0, -184(%rbx)
.Lhrdbfw_733:
	addq	$33848, %rbx
	cmpq	%rsi, %rbx
	jne	.Lhrdbfw_735
	movl	$1, %ecx
	call ExitProcess
	.p2align 4
hrdbf_app_fail:
	subq	$40, %rsp
	call	hrdbf_app_write
	call	hrdbf_app_exit
	.p2align 4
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
	je	.Lhrdbfw_754
	movabs	$4503599627370495, %rax
	andq	56(%rsp), %rax
	movq	%rcx, %rsi
	movq	%rax, 40(%rsp)
	testq	%r12, %r12
	je	.Lhrdbfw_992
	btsq	$52, 40(%rsp)
	movq	40(%rsp), %rax
	leal	-1075(%r12), %r15d
	movl	$2, %r10d
	subl	$735, %r12d
	movq	%rax, 64(%rsp)
.Lhrdbfw_752:
	movl	%r10d, 352(%rsp)
	movl	$340, %r9d
	xorl	%r11d, %r11d
	leaq	64(%rsp), %rdi
	leaq	68(%rsp), %rbx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_757:
	leal	-1(%r10), %eax
	movq	%rdi, %rcx
	leaq	(%rbx,%rax,4), %r8
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_758:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%r8, %rcx
	jne	.Lhrdbfw_758
	testq	%rax, %rax
	je	.Lhrdbfw_759
	movl	%r10d, %edx
	movl	$1, %r11d
	addl	$1, %r10d
	movl	%eax, 64(%rsp,%rdx,4)
.Lhrdbfw_759:
	subl	$1, %r9d
	jne	.Lhrdbfw_757
	testb	%r11b, %r11b
	je	.Lhrdbfw_761
	movl	%r10d, 352(%rsp)
.Lhrdbfw_761:
	testl	%r12d, %r12d
	js	.Lhrdbfw_762
	movl	%r12d, %edx
	movq	%rdi, %rcx
	call	hrdbfw_local_bn_shl
.Lhrdbfw_989:
	movl	352(%rsp), %eax
.Lhrdbfw_765:
	xorl	%ebx, %ebx
	jmp	.Lhrdbfw_763
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_768:
	cmpq	$80, %rbx
	je	.Lhrdbfw_993
	movq	%rdi, %rcx
	call	hrdbfw_local_bn_divmod_1e9
	movl	%eax, 1280(%rsp,%rbx,4)
	movl	352(%rsp), %eax
	addq	$1, %rbx
.Lhrdbfw_763:
	movl	%ebx, %r10d
	cmpl	$1, %eax
	jne	.Lhrdbfw_768
	movl	64(%rsp), %ebp
	testl	%ebp, %ebp
	jne	.Lhrdbfw_768
	testl	%ebx, %ebx
	jne	.Lhrdbfw_994
	movl	2424(%rsp), %ebx
	testl	%ebx, %ebx
	je	.Lhrdbfw_753
	movl	2424(%rsp), %eax
	addl	$2, %eax
	cmpl	%eax, 2408(%rsp)
	jnb	.Lhrdbfw_995
.Lhrdbfw_754:
	xorl	%eax, %eax
.Lhrdbfw_746:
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
.Lhrdbfw_992:
	testq	%rax, %rax
	jne	.Lhrdbfw_996
	movl	2424(%rsp), %r13d
	testl	%r13d, %r13d
	je	.Lhrdbfw_753
	movl	2424(%rsp), %eax
	addl	$2, %eax
	cmpl	%eax, 2408(%rsp)
	jb	.Lhrdbfw_754
	movl	2424(%rsp), %edi
	movl	$11824, %ecx
	leaq	2(%rsi), %rdx
	movw	%cx, (%rsi)
	leal	-1(%rdi), %ecx
	leaq	3(%rsi,%rcx), %rcx
.Lhrdbfw_756:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.Lhrdbfw_756
	jmp	.Lhrdbfw_746
.Lhrdbfw_753:
	movl	2408(%rsp), %r12d
	testl	%r12d, %r12d
	je	.Lhrdbfw_754
	movb	$48, (%rsi)
	movl	$1, %eax
	jmp	.Lhrdbfw_746
.Lhrdbfw_996:
	movq	40(%rsp), %rax
	movl	$-734, %r12d
	movl	$-1074, %r15d
	movq	%rax, 64(%rsp)
	shrq	$32, %rax
	cmpq	$1, %rax
	sbbl	%r10d, %r10d
	addl	$2, %r10d
	jmp	.Lhrdbfw_752
.Lhrdbfw_762:
	movl	$-340, %edx
	movq	%rdi, %rcx
	subl	%r15d, %edx
	call	hrdbfw_local_bn_shr_round
	cmpl	$1, %eax
	jbe	.Lhrdbfw_989
	movl	352(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_861
	leal	-1(%rax), %edx
	movq	%rdi, %r8
	leaq	(%rbx,%rdx,4), %r9
	movl	$1, %edx
.Lhrdbfw_767:
	movl	(%r8), %ecx
	addq	$4, %r8
	addq	%rcx, %rdx
	movl	%edx, -4(%r8)
	shrq	$32, %rdx
	cmpq	%r9, %r8
	jne	.Lhrdbfw_767
	testq	%rdx, %rdx
	je	.Lhrdbfw_765
	leal	1(%rax), %edx
.Lhrdbfw_766:
	movl	%eax, %eax
	movl	%edx, 352(%rsp)
	movl	$1, 64(%rsp,%rax,4)
	movl	%edx, %eax
	jmp	.Lhrdbfw_765
.Lhrdbfw_993:
	movl	$79, %r10d
.Lhrdbfw_771:
	movl	%r10d, %eax
	movl	$1, %edx
	leaq	975(%rsp), %rbx
	movl	$3435973837, %r11d
	movl	1280(%rsp,%rax,4), %ecx
.Lhrdbfw_775:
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
	ja	.Lhrdbfw_775
	leaq	1600(%rsp), %r13
	addq	%r13, %r8
	movq	%r13, %rdx
	leal	-1(%r12,%r13), %ecx
	jmp	.Lhrdbfw_777
.Lhrdbfw_997:
	movl	%ecx, %eax
	subl	%edx, %eax
	movzbl	976(%rsp,%rax), %eax
.Lhrdbfw_777:
	movb	%al, (%rdx)
	addq	$1, %rdx
	cmpq	%r8, %rdx
	jne	.Lhrdbfw_997
	testl	%r10d, %r10d
	je	.Lhrdbfw_778
	leal	-1(%r10), %eax
	leal	-1(%r12), %edi
	movl	$3435973837, %ebx
	leaq	1280(%rsp), %r14
	leaq	(%r14,%rax,4), %rbp
.Lhrdbfw_780:
	movl	%edi, %r9d
	movl	0(%rbp), %edx
	addl	$9, %edi
	movl	%edi, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_779:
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
	jne	.Lhrdbfw_779
	leaq	-4(%rbp), %rax
	cmpq	%rbp, %r14
	je	.Lhrdbfw_998
	movq	%rax, %rbp
	jmp	.Lhrdbfw_780
.Lhrdbfw_998:
	leal	(%r10,%r10,8), %eax
	addl	%eax, %r12d
.Lhrdbfw_778:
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
.Lhrdbfw_782:
	leal	-1(%r10), %eax
	movq	%r11, %rcx
	leaq	(%rbx,%rax,4), %r8
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_783:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %r8
	jne	.Lhrdbfw_783
	testq	%rax, %rax
	je	.Lhrdbfw_784
	movl	%r10d, %edx
	movl	$1, %edi
	addl	$1, %r10d
	movl	%eax, 368(%rsp,%rdx,4)
.Lhrdbfw_784:
	subl	$1, %r9d
	jne	.Lhrdbfw_782
	testb	%dil, %dil
	je	.Lhrdbfw_786
	movl	%r10d, 656(%rsp)
.Lhrdbfw_786:
	leal	339(%r15), %r14d
	movq	%r11, %rcx
	movl	%r14d, %edx
	call	hrdbfw_local_bn_shl
	cmpl	$-1074, %r15d
	movabs	$4503599627370496, %rax
	setne	%r11b
	cmpq	%rax, 40(%rsp)
	sete	%al
	andb	%al, %r11b
	je	.Lhrdbfw_787
	movl	$340, %ebx
	xorl	%ebp, %ebp
	movl	$2, %edi
	movabs	$18014398509481983, %rax
	movq	%rax, 672(%rsp)
	leaq	672(%rsp), %r9
	leaq	676(%rsp), %r10
	movl	$2, 960(%rsp)
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_788:
	leal	-1(%rdi), %eax
	movq	%r9, %rcx
	leaq	(%r10,%rax,4), %r8
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_789:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %r8
	jne	.Lhrdbfw_789
	testq	%rax, %rax
	je	.Lhrdbfw_790
	movl	%edi, %edx
	movl	%r11d, %ebp
	addl	$1, %edi
	movl	%eax, 672(%rsp,%rdx,4)
.Lhrdbfw_790:
	subl	$1, %ebx
	jne	.Lhrdbfw_788
	testb	%bpl, %bpl
	je	.Lhrdbfw_792
	movl	%edi, 960(%rsp)
.Lhrdbfw_792:
	leal	338(%r15), %edx
	movq	%r9, %rcx
	call	hrdbfw_local_bn_shl
.Lhrdbfw_793:
	leaq	976(%rsp), %rbx
	cmpl	$1, %r12d
	je	.Lhrdbfw_800
	movq	%rsi, 2400(%rsp)
	movl	$1, %ebp
	movl	%r12d, %esi
	leaq	1601(%rsp), %rdi
	leaq	976(%rsp), %rbx
.Lhrdbfw_827:
	movq	%r13, %rcx
	xorl	%r8d, %r8d
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_801:
	movzbl	(%rcx), %eax
	leaq	(%r8,%r8,4), %rdx
	addq	$1, %rcx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rdx,2), %r8
	cmpq	%rcx, %rdi
	jne	.Lhrdbfw_801
	cmpb	$53, (%rdi)
	ja	.Lhrdbfw_802
	je	.Lhrdbfw_999
.Lhrdbfw_803:
	movl	%r12d, %r11d
	subl	%ebp, %r11d
	cmpq	$9, %r8
	ja	.Lhrdbfw_1000
.Lhrdbfw_805:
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
	je	.Lhrdbfw_809
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_808:
	leal	-1(%r9), %eax
	movq	%rbx, %rdx
	leaq	(%r14,%rax,4), %rcx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_810:
	movl	(%rdx), %r8d
	addq	$4, %rdx
	leaq	(%r8,%r8,4), %r8
	addq	%r8, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rcx, %rdx
	jne	.Lhrdbfw_810
	testq	%rax, %rax
	je	.Lhrdbfw_811
	movl	%r9d, %edx
	movl	$1, %r15d
	addl	$1, %r9d
	movl	%eax, 976(%rsp,%rdx,4)
.Lhrdbfw_811:
	addl	$1, %r10d
	cmpl	%r11d, %r10d
	jne	.Lhrdbfw_808
	testb	%r15b, %r15b
	je	.Lhrdbfw_809
	movl	%r9d, 1264(%rsp)
.Lhrdbfw_809:
	movl	%r11d, %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_bn_shl
	movl	1264(%rsp), %r8d
	cmpl	960(%rsp), %r8d
	je	.Lhrdbfw_814
	jnb	.Lhrdbfw_815
	cmpl	656(%rsp), %r8d
	jne	.Lhrdbfw_816
	movl	$-1, %ecx
	leal	-1(%r8), %eax
	jmp	.Lhrdbfw_823
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_826:
	movl	%eax, %edx
	subl	$1, %eax
	movl	368(%rsp,%rdx,4), %r14d
	cmpl	%r14d, 976(%rsp,%rdx,4)
	jne	.Lhrdbfw_1001
.Lhrdbfw_823:
	cmpl	$-1, %eax
	jne	.Lhrdbfw_826
.Lhrdbfw_822:
	testb	$1, 40(%rsp)
	je	.Lhrdbfw_981
.Lhrdbfw_816:
	addl	$1, %ebp
	subl	$1, %esi
	addq	$1, %rdi
	cmpl	$17, %ebp
	ja	.Lhrdbfw_982
	cmpl	%r12d, %ebp
	jb	.Lhrdbfw_827
.Lhrdbfw_982:
	movq	2400(%rsp), %rsi
.Lhrdbfw_800:
	cmpl	$17, %r12d
	movl	$17, %ebp
	cmovbe	%r12d, %ebp
.Lhrdbfw_829:
	xorl	%edx, %edx
	xorl	%r8d, %r8d
.Lhrdbfw_830:
	movzbl	0(%r13,%rdx), %eax
	leaq	(%r8,%r8,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %r8
	cmpl	%edx, %ebp
	ja	.Lhrdbfw_830
	cmpl	%r12d, %ebp
	jnb	.Lhrdbfw_831
	movl	%ebp, %eax
	cmpb	$53, 1600(%rsp,%rax)
	ja	.Lhrdbfw_832
	jne	.Lhrdbfw_831
	testb	$1, %r8b
	jne	.Lhrdbfw_832
	leal	1(%rbp), %edx
	cmpl	%r12d, %edx
	jnb	.Lhrdbfw_831
	leal	-2(%r12), %eax
	leaq	0(%r13,%rdx), %rcx
	subl	%ebp, %eax
	leaq	1(%r13,%rdx), %rdx
	addq	%rdx, %rax
	jmp	.Lhrdbfw_833
.Lhrdbfw_1002:
	addq	$1, %rcx
	cmpq	%rcx, %rax
	je	.Lhrdbfw_831
.Lhrdbfw_833:
	cmpb	$48, (%rcx)
	je	.Lhrdbfw_1002
.Lhrdbfw_832:
	addq	$1, %r8
.Lhrdbfw_831:
	movabs	$-3689348814741910323, %r10
	xorl	%ecx, %ecx
.Lhrdbfw_834:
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
	ja	.Lhrdbfw_834
	cmpl	%ebp, %ecx
	jbe	.Lhrdbfw_835
	leal	-340(%r12), %eax
	xorl	%ecx, %ecx
	movl	%eax, 52(%rsp)
	testl	%r9d, %r9d
	je	.Lhrdbfw_839
	leal	-1(%r9), %eax
	movl	%r9d, %ecx
	movq	%rax, %rdx
	movzbl	976(%rsp,%rax), %eax
	movl	%edx, %r9d
.Lhrdbfw_835:
	xorl	%edx, %edx
	jmp	.Lhrdbfw_837
.Lhrdbfw_1003:
	movl	%r9d, %eax
	subl	%edx, %eax
	movzbl	976(%rsp,%rax), %eax
.Lhrdbfw_837:
	movb	%al, 0(%r13,%rdx)
	addq	$1, %rdx
	cmpl	%ecx, %edx
	jb	.Lhrdbfw_1003
	cmpl	$1, %ecx
	jbe	.Lhrdbfw_838
.Lhrdbfw_1004:
	leal	-1(%rcx), %edx
	cmpb	$48, 1600(%rsp,%rdx)
	movq	%rdx, %rax
	jne	.Lhrdbfw_838
	movl	%eax, %ecx
.Lhrdbfw_839:
	cmpl	$1, %ecx
	ja	.Lhrdbfw_1004
.Lhrdbfw_838:
	movl	2424(%rsp), %edi
	movq	56(%rsp), %rax
	leal	1(%rdi), %r9d
	movl	52(%rsp), %edi
	shrq	$63, %rax
	movl	%eax, %r10d
	leal	(%rdi,%r9), %r8d
	testl	%r8d, %r8d
	jle	.Lhrdbfw_1005
	cmpl	%ecx, %r8d
	jge	.Lhrdbfw_844
	movslq	%r8d, %rdx
	cmpb	$52, 1600(%rsp,%rdx)
	jbe	.Lhrdbfw_850
	leal	-1(%r8), %edx
	movq	%rdx, %rcx
	addq	%r13, %rdx
	subl	%edx, %ecx
	movl	%ecx, %r11d
	jmp	.Lhrdbfw_847
.Lhrdbfw_846:
	movb	$48, (%rdx)
	leaq	-1(%rdx), %rcx
	cmpq	%rdx, %r13
	je	.Lhrdbfw_1006
	movq	%rcx, %rdx
.Lhrdbfw_847:
	movzbl	(%rdx), %ecx
	leal	(%r11,%rdx), %ebx
	cmpb	$57, %cl
	je	.Lhrdbfw_846
	movl	%ebx, %edx
	addl	$1, %ecx
	movb	%cl, 1600(%rsp,%rdx)
	jmp	.Lhrdbfw_850
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1008:
	leal	-1(%r8), %ecx
	cmpb	$48, 1600(%rsp,%rcx)
	movq	%rcx, %rdx
	jne	.Lhrdbfw_1007
	movl	%edx, %r8d
.Lhrdbfw_850:
	cmpl	$1, %r8d
	jne	.Lhrdbfw_1008
.Lhrdbfw_849:
	xorl	%edx, %edx
	cmpb	$48, 1600(%rsp)
	movl	$1, %ecx
	cmove	%edx, %eax
	cmove	%edx, %r10d
	jmp	.Lhrdbfw_842
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_814:
	leal	-1(%r8), %eax
	movl	%eax, %edx
	jmp	.Lhrdbfw_819
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_821:
	movl	%edx, %ecx
	subl	$1, %edx
	movl	672(%rsp,%rcx,4), %r14d
	cmpl	%r14d, 976(%rsp,%rcx,4)
	jne	.Lhrdbfw_1009
.Lhrdbfw_819:
	cmpl	$-1, %edx
	jne	.Lhrdbfw_821
	xorl	%ecx, %ecx
	cmpl	%r8d, 656(%rsp)
	je	.Lhrdbfw_823
	jmp	.Lhrdbfw_822
.Lhrdbfw_999:
	testb	$1, %r8b
	jne	.Lhrdbfw_802
	leal	1(%rbp), %eax
	cmpl	%r12d, %eax
	jnb	.Lhrdbfw_803
	leal	-3(%rsi), %edx
	leaq	1(%rdi), %rax
	leaq	2(%rdi,%rdx), %rdx
	jmp	.Lhrdbfw_804
.Lhrdbfw_1010:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbfw_803
.Lhrdbfw_804:
	cmpb	$48, (%rax)
	je	.Lhrdbfw_1010
.Lhrdbfw_802:
	movl	%r12d, %r11d
	addq	$1, %r8
	subl	%ebp, %r11d
	cmpq	$9, %r8
	jbe	.Lhrdbfw_805
.Lhrdbfw_1000:
	movq	%r8, %rdx
	movl	$1, %r9d
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_806:
	movabs	$-3689348814741910323, %rax
	movq	%rdx, %rcx
	addl	$1, %r9d
	mulq	%rdx
	shrq	$3, %rdx
	cmpq	$99, %rcx
	ja	.Lhrdbfw_806
	cmpl	%ebp, %r9d
	jbe	.Lhrdbfw_805
	movabs	$-3689348814741910323, %rax
	movl	%esi, %r11d
	mulq	%r8
	movq	%rdx, %r8
	shrq	$3, %r8
	jmp	.Lhrdbfw_805
.Lhrdbfw_1001:
	jnb	.Lhrdbfw_825
	cmpl	$1, %ecx
	je	.Lhrdbfw_981
.Lhrdbfw_825:
	testl	%ecx, %ecx
	jne	.Lhrdbfw_816
	jmp	.Lhrdbfw_822
.Lhrdbfw_1009:
	jnb	.Lhrdbfw_820
	movl	$-1, %ecx
	cmpl	656(%rsp), %r8d
	je	.Lhrdbfw_823
	jmp	.Lhrdbfw_816
.Lhrdbfw_815:
	cmpl	656(%rsp), %r8d
	jne	.Lhrdbfw_990
	movl	$1, %ecx
	leal	-1(%r8), %eax
	jmp	.Lhrdbfw_823
.Lhrdbfw_990:
	jnb	.Lhrdbfw_816
.Lhrdbfw_981:
	movq	2400(%rsp), %rsi
	jmp	.Lhrdbfw_829
.Lhrdbfw_820:
	cmpl	656(%rsp), %r8d
	jne	.Lhrdbfw_990
	movl	$1, %ecx
	jmp	.Lhrdbfw_823
.Lhrdbfw_787:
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
.Lhrdbfw_795:
	leal	-1(%rdi), %eax
	movq	%r9, %rcx
	leaq	(%r10,%rax,4), %r8
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_796:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%r8, %rcx
	jne	.Lhrdbfw_796
	testq	%rax, %rax
	je	.Lhrdbfw_797
	movl	%edi, %edx
	movl	$1, %r11d
	addl	$1, %edi
	movl	%eax, 672(%rsp,%rdx,4)
.Lhrdbfw_797:
	subl	$1, %ebx
	jne	.Lhrdbfw_795
	testb	%r11b, %r11b
	je	.Lhrdbfw_799
	movl	%edi, 960(%rsp)
.Lhrdbfw_799:
	movl	%r14d, %edx
	movq	%r9, %rcx
	call	hrdbfw_local_bn_shl
	jmp	.Lhrdbfw_793
.Lhrdbfw_844:
	cmpl	$1, %ecx
	je	.Lhrdbfw_849
.Lhrdbfw_842:
	movl	52(%rsp), %edi
	movl	$1, %r8d
	leal	1(%rdi), %edx
	testl	%edi, %edi
	cmovs	%r8d, %edx
.Lhrdbfw_851:
	movl	2424(%rsp), %r11d
	leal	(%rdx,%r9), %r8d
	testl	%r11d, %r11d
	cmovne	%r8d, %edx
	addl	%edx, %eax
	movl	$400, %edx
	cmpl	$400, 2408(%rsp)
	cmovle	2408(%rsp), %edx
	cmpl	%edx, %eax
	jg	.Lhrdbfw_754
	testl	%r10d, %r10d
	je	.Lhrdbfw_875
	movb	$45, (%rsi)
	leaq	1(%rsi), %rdx
	movl	$2, %eax
.Lhrdbfw_853:
	movl	52(%rsp), %edi
	testl	%edi, %edi
	js	.Lhrdbfw_854
	leal	1(%rdi), %eax
	xorl	%edx, %edx
	movslq	%eax, %rbx
.Lhrdbfw_856:
	leal	(%r10,%rdx), %r8d
	movl	$48, %r11d
	cmpl	%ecx, %edx
	jnb	.Lhrdbfw_855
	movzbl	0(%r13,%rdx), %r11d
.Lhrdbfw_855:
	addq	$1, %rdx
	movb	%r11b, (%rsi,%r8)
	cmpq	%rdx, %rbx
	jne	.Lhrdbfw_856
	addl	%r10d, %eax
.Lhrdbfw_857:
	movl	2424(%rsp), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_746
	movl	52(%rsp), %edi
	movl	%eax, %edx
	movl	%eax, %r11d
	movb	$46, (%rsi,%rdx)
	leal	(%r9,%rdi), %ebx
	leal	1(%rdi), %edx
	subl	%edi, %r11d
	jmp	.Lhrdbfw_859
.Lhrdbfw_1012:
	cmpl	%ecx, %edx
	jnb	.Lhrdbfw_877
	movslq	%edx, %r10
	movzbl	1600(%rsp,%r10), %r10d
.Lhrdbfw_858:
	addl	$1, %edx
	movb	%r10b, (%rsi,%r8)
	cmpl	%edx, %ebx
	je	.Lhrdbfw_1011
.Lhrdbfw_859:
	leal	(%r11,%rdx), %r8d
	testl	%edx, %edx
	jns	.Lhrdbfw_1012
.Lhrdbfw_877:
	movl	$48, %r10d
	jmp	.Lhrdbfw_858
.Lhrdbfw_875:
	movq	%rsi, %rdx
	movl	$1, %eax
	jmp	.Lhrdbfw_853
.Lhrdbfw_1005:
	jne	.Lhrdbfw_841
	cmpb	$52, 1600(%rsp)
	jbe	.Lhrdbfw_841
	movl	2424(%rsp), %edi
	movb	$49, 1600(%rsp)
	movl	$1, %ecx
	negl	%edi
	movl	%edi, 52(%rsp)
	jmp	.Lhrdbfw_842
.Lhrdbfw_841:
	xorl	%r10d, %r10d
	xorl	%eax, %eax
	movl	$1, %edx
	movl	$1, %ecx
	movb	$48, 1600(%rsp)
	movl	$0, 52(%rsp)
	jmp	.Lhrdbfw_851
.Lhrdbfw_854:
	movb	$48, (%rdx)
	jmp	.Lhrdbfw_857
.Lhrdbfw_1011:
	addl	%r9d, %eax
	jmp	.Lhrdbfw_746
.Lhrdbfw_994:
	subl	$1, %r10d
	jmp	.Lhrdbfw_771
.Lhrdbfw_995:
	movl	2424(%rsp), %edi
	movl	$11824, %edx
	movw	%dx, (%rsi)
	leaq	2(%rsi), %rdx
	leal	-1(%rdi), %ecx
	leaq	3(%rsi,%rcx), %rcx
.Lhrdbfw_774:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.Lhrdbfw_774
	jmp	.Lhrdbfw_746
.Lhrdbfw_1007:
	movl	%r8d, %ecx
	jmp	.Lhrdbfw_842
.Lhrdbfw_861:
	movl	$1, %edx
	jmp	.Lhrdbfw_766
.Lhrdbfw_1006:
	addl	$1, 52(%rsp)
	movb	$49, 1600(%rsp)
	jmp	.Lhrdbfw_850
	.p2align 4
hrdbf_write_number_double.part.0:
	movzbl	13(%rdx), %r9d
	movl	$4, %eax
	cmpb	$17, %r9b
	ja	.Lhrdbfw_1020
	pushq	%r12
	pushq	%rsi
	pushq	%rbx
	movq	%rdx, %rbx
	subq	$448, %rsp
	cmpb	12(%rdx), %r9b
	jnb	.Lhrdbfw_1013
	leaq	48(%rsp), %rsi
	movl	$400, %edx
	movq	%rcx, %r12
	movq	%rsi, %rcx
	call	hrdbf_fmt_harbour.part.0
	movl	%eax, %edx
	movl	$5, %eax
	testl	%edx, %edx
	je	.Lhrdbfw_1013
	movzbl	11(%rbx), %r10d
	movl	%edx, 40(%rsp)
	movq	%r12, %rcx
	movq	%rsi, 32(%rsp)
	movzwl	14(%rbx), %r9d
	movzbl	12(%rbx), %r8d
	movl	%r10d, %edx
	call	hrdbfw_local_put_number.isra.0
.Lhrdbfw_1013:
	addq	$448, %rsp
	popq	%rbx
	popq	%rsi
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1020:
	ret
	.section .rdata,"dr"
.Lhrdbfw_C1:

.byte 32,40,119,105,110,51,50,32,101,114,114,111,114,32,0
	.text
	.p2align 4
hrdbfw_local_werr:
	pushq	%rsi
	leaq	hrdbfw_local_fsink(%rip), %rsi
	movl	%edx, %r8d
	pushq	%rbx
	movq	%rsi, %rax
	leaq	159(%rsi), %rbx
	subq	$40, %rsp
	jmp	.Lhrdbfw_1024
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1026:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%rbx, %rax
	jnb	.Lhrdbfw_1025
.Lhrdbfw_1024:
	movzbl	(%rcx), %edx
	testb	%dl, %dl
	jne	.Lhrdbfw_1026
.Lhrdbfw_1025:
	movb	$0, (%rax)
	subq	%rsi, %rax
	movl	%eax, %edx
	movl	%eax, %eax
	addq	%rsi, %rax
	cmpq	%rbx, %rax
	jnb	.Lhrdbfw_1027
	movl	$32, %ecx
	leaq	.Lhrdbfw_C1(%rip), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1029:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rbx, %rax
	jnb	.Lhrdbfw_1033
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.Lhrdbfw_1029
.Lhrdbfw_1033:
	movl	%eax, %edx
	subl	%esi, %edx
.Lhrdbfw_1027:
	movb	$0, (%rax)
	movl	%r8d, %ecx
	movl	%edx, hrdbfw_local_fsink_len(%rip)
	call	hrdbfw_local_fdec
	movl	hrdbfw_local_fsink_len(%rip), %eax
	addq	%rsi, %rax
	cmpq	%rbx, %rax
	jnb	.Lhrdbfw_1030
	movb	$41, (%rax)
	addq	$1, %rax
.Lhrdbfw_1030:
	movb	$0, (%rax)
	subq	%rsi, %rax
	movl	%eax, hrdbfw_local_fsink_len(%rip)
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4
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
	ja	.Lhrdbfw_1034
	movq	%rcx, %rbx
	movq	%rdx, %rdi
	movl	$4, %r9d
	xorl	%ecx, %ecx
	movl	$12288, %r8d
	movq	%rbp, %rdx
	call VirtualAlloc
	movq	%rax, %r13
	testq	%rax, %rax
	je	.Lhrdbfw_1042
	xorl	%edx, %edx
	xorl	%eax, %eax
	cmpq	$0, 32952(%rbx)
	je	.Lhrdbfw_1039
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1036:
	movq	32944(%rbx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, 0(%r13,%rax)
	leal	1(%rdx), %eax
	movq	%rax, %rdx
	cmpq	32952(%rbx), %rax
	jb	.Lhrdbfw_1036
.Lhrdbfw_1039:
	leaq	0(%r13,%r12), %r14
	xorl	%eax, %eax
	cmpw	$0, 34(%rbx)
	movq	%r14, %rdx
	je	.Lhrdbfw_1038
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1037:
	movb	$32, (%r14,%rax)
	movzwl	34(%rbx), %ecx
	addq	$1, %rax
	movq	%rcx, %rdx
	cmpl	%eax, %ecx
	ja	.Lhrdbfw_1037
	addq	%r14, %rdx
.Lhrdbfw_1038:
	movb	$26, (%rdx)
	leaq	32(%rsp), %rcx
	call GetSystemTime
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
	call	hrdbfw_local_write_at
	movl	%eax, %r15d
	testl	%eax, %eax
	je	.Lhrdbfw_1054
.Lhrdbfw_1040:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r13, %rcx
	call VirtualFree
.Lhrdbfw_1034:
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
.Lhrdbfw_1054:
	movl	$1, %r9d
	leaq	28(%r13), %r8
	movl	$28, %edx
	movq	%rbx, %rcx
	call	hrdbfw_local_write_at
	movl	%eax, %r15d
	testl	%eax, %eax
	jne	.Lhrdbfw_1040
	movq	%rsi, %r9
	movq	%r14, %r8
	movq	%r12, %rdx
	movq	%rbx, %rcx
	call	hrdbfw_local_write_at
	movl	%eax, %r15d
	testl	%eax, %eax
	jne	.Lhrdbfw_1040
	xorl	%edx, %edx
	movq	32944(%rbx), %rcx
	movl	$32768, %r8d
	call VirtualFree
	testl	%eax, %eax
	je	.Lhrdbfw_1045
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
	jmp	.Lhrdbfw_1034
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1042:
	movl	$8, %r15d
	jmp	.Lhrdbfw_1034
.Lhrdbfw_1045:
	movl	$7, %r15d
	jmp	.Lhrdbfw_1040
	.p2align 4
hrdbfw_local_ddec:
	pushq	%rsi
	movq	%rcx, %r8
	movq	%rdx, %r9
	xorl	%r10d, %r10d
	movabs	$-3689348814741910323, %r11
	pushq	%rbx
	subq	$56, %rsp
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1056:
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
	jbe	.Lhrdbfw_1066
	cmpl	$19, %r10d
	jbe	.Lhrdbfw_1056
.Lhrdbfw_1066:
	leaq	32778(%r8), %rbx
	leaq	14(%rsp), %rsi
	addq	$32937, %r8
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1064:
	movb	%cl, 14(%rsp)
	leal	-1(%r10), %r11d
	movq	%rbx, %rax
	movb	$0, 15(%rsp)
	jmp	.Lhrdbfw_1058
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1060:
	addq	$1, %rax
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_1059
.Lhrdbfw_1058:
	cmpb	$0, (%rax)
	jne	.Lhrdbfw_1060
	movq	%rsi, %rdx
	cmpq	%r8, %rax
	jb	.Lhrdbfw_1061
	jmp	.Lhrdbfw_1059
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1062:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %r9
	cmpq	%r8, %rax
	jnb	.Lhrdbfw_1059
	movzbl	1(%rdx), %ecx
	movq	%r9, %rdx
.Lhrdbfw_1061:
	testb	%cl, %cl
	jne	.Lhrdbfw_1062
.Lhrdbfw_1059:
	movb	$0, (%rax)
	testl	%r11d, %r11d
	je	.Lhrdbfw_1055
	leal	-2(%r10), %eax
	movl	%r11d, %r10d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.Lhrdbfw_1064
.Lhrdbfw_1055:
	addq	$56, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4
hrdbfw_local_dname:
	pushq	%rbx
	movq	%rcx, %r10
	movq	%rdx, %r11
	xorl	%r9d, %r9d
	movl	$63, %ebx
	leaq	32937(%rcx), %r8
	subq	$16, %rsp
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1074:
	movl	%r9d, %eax
	movzbl	(%r11,%rax), %eax
	testb	%al, %al
	je	.Lhrdbfw_1073
	leal	-32(%rax), %edx
	movb	$0, 15(%rsp)
	cmpb	$95, %dl
	cmovnb	%ebx, %eax
	movb	%al, 14(%rsp)
	leaq	32778(%r10), %rax
	jmp	.Lhrdbfw_1076
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1078:
	addq	$1, %rax
	cmpq	%rax, %r8
	jbe	.Lhrdbfw_1077
.Lhrdbfw_1076:
	cmpb	$0, (%rax)
	jne	.Lhrdbfw_1078
	leaq	14(%rsp), %rdx
	cmpq	%rax, %r8
	ja	.Lhrdbfw_1079
	jmp	.Lhrdbfw_1077
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1080:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rax, %r8
	jbe	.Lhrdbfw_1077
.Lhrdbfw_1079:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.Lhrdbfw_1080
.Lhrdbfw_1077:
	addl	$1, %r9d
	movb	$0, (%rax)
	cmpl	$11, %r9d
	jne	.Lhrdbfw_1074
.Lhrdbfw_1073:
	addq	$16, %rsp
	popq	%rbx
	ret
	.section .rdata,"dr"
.Lhrdbfw_C2:

.byte 104,98,99,58,32,68,66,70,32,110,111,32,119,111,114,107,97,114,101,97,32,105,115,32,111,112,101,110,10,0
	.align 8
.Lhrdbfw_C3:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,100,101,99,111,100,105,110,103,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbfw_C4:

.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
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
	je	.Lhrdbfw_1106
	testq	%rdx, %rdx
	jle	.Lhrdbfw_1089
	movq	%r8, %rbx
	movzwl	36(%rcx), %r8d
	movq	%r8, %rax
	cmpq	%rdx, %r8
	jge	.Lhrdbfw_1090
.Lhrdbfw_1089:
	movq	$1, (%r12)
	movq	$0, 8(%r12)
.Lhrdbfw_1087:
	addq	$328, %rsp
	movq	%r12, %rax
	popq	%rbx
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1090:
	movl	$85, %r8d
	movb	$0, 60(%rsp)
	movw	%r8w, 32(%rsp)
	movb	$0, 34(%rsp)
	movq	$0, 40(%rsp)
	movq	$0, 48(%rsp)
	movl	$0, 56(%rsp)
	cmpl	%eax, %edx
	ja	.Lhrdbfw_1102
	leaq	32(%rsp), %r8
	call	hrdbf_get.part.0
	testl	%eax, %eax
	jne	.Lhrdbfw_1107
	movzbl	32(%rsp), %eax
	cmpb	$67, %al
	jne	.Lhrdbfw_1094
	movq	40(%rsp), %rcx
	movzbl	33(%rsp), %r8d
	testq	%rcx, %rcx
	je	.Lhrdbfw_1108
.Lhrdbfw_1095:
	movq	%r8, %rdx
	call	*%rbx
	testq	%rax, %rax
	je	.Lhrdbfw_1109
	movq	%rax, 8(%r12)
	movq	%r12, %rax
	movq	$4, (%r12)
	addq	$328, %rsp
	popq	%rbx
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1094:
	cmpb	$78, %al
	je	.Lhrdbfw_1110
	cmpb	$68, %al
	jne	.Lhrdbfw_1111
	movl	56(%rsp), %eax
	movq	$11, (%r12)
	movq	%rax, 8(%r12)
	jmp	.Lhrdbfw_1087
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1102:
	xorl	%eax, %eax
.Lhrdbfw_1092:
	movq	%rax, 8(%r12)
	movq	%r12, %rax
	movq	$3, (%r12)
	addq	$328, %rsp
	popq	%rbx
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1111:
	movzbl	60(%rsp), %eax
	jmp	.Lhrdbfw_1092
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1110:
	movzbl	34(%rsp), %eax
	movzbl	33(%rsp), %edx
	salq	$8, %rax
	salq	$16, %rdx
	orq	%rdx, %rax
	orq	$12, %rax
	movq	%rax, (%r12)
	movq	48(%rsp), %rax
	movq	%rax, 8(%r12)
	jmp	.Lhrdbfw_1087
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1108:
	leaq	64(%rsp), %rcx
	movq	%rcx, %rax
	leaq	(%rcx,%r8), %rdx
	testq	%r8, %r8
	je	.Lhrdbfw_1098
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1097:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_1097
.Lhrdbfw_1098:
	movq	%rcx, 40(%rsp)
	jmp	.Lhrdbfw_1095
.Lhrdbfw_1106:
	leaq	.Lhrdbfw_C2(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_1107:
	leaq	.Lhrdbfw_C3(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_1109:
	leaq	.Lhrdbfw_C4(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
.Lhrdbfw_C5:

.byte 48,49,50,51,52,53,54,55,56,57,65,66,67,68,69,70,0
	.text
	.p2align 4
hrdbfw_local_dhex:
	pushq	%rbx
	movl	%edx, %eax
	leaq	.Lhrdbfw_C5(%rip), %rbx
	movl	%edx, %r11d
	shrl	$4, %eax
	subq	$16, %rsp
	movzbl	(%rbx,%rax), %r8d
	leaq	32778(%rcx), %rax
	addq	$32937, %rcx
	movb	$0, 15(%rsp)
	movq	%rax, %rdx
	movb	%r8b, 14(%rsp)
	jmp	.Lhrdbfw_1113
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1115:
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jnb	.Lhrdbfw_1114
.Lhrdbfw_1113:
	cmpb	$0, (%rdx)
	jne	.Lhrdbfw_1115
	leaq	14(%rsp), %r9
	cmpq	%rcx, %rdx
	jb	.Lhrdbfw_1116
	jmp	.Lhrdbfw_1114
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1118:
	movb	%r8b, (%rdx)
	addq	$1, %rdx
	leaq	1(%r9), %r10
	cmpq	%rcx, %rdx
	jnb	.Lhrdbfw_1114
	movzbl	1(%r9), %r8d
	movq	%r10, %r9
.Lhrdbfw_1116:
	testb	%r8b, %r8b
	jne	.Lhrdbfw_1118
.Lhrdbfw_1114:
	andl	$15, %r11d
	movb	$0, (%rdx)
	movzbl	(%rbx,%r11), %edx
	movb	%dl, 14(%rsp)
	jmp	.Lhrdbfw_1120
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1122:
	addq	$1, %rax
	cmpq	%rcx, %rax
	jnb	.Lhrdbfw_1121
.Lhrdbfw_1120:
	cmpb	$0, (%rax)
	jne	.Lhrdbfw_1122
	leaq	14(%rsp), %rdx
	cmpq	%rcx, %rax
	jb	.Lhrdbfw_1123
	jmp	.Lhrdbfw_1121
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1124:
	movb	%r8b, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rcx, %rax
	jnb	.Lhrdbfw_1121
.Lhrdbfw_1123:
	movzbl	(%rdx), %r8d
	testb	%r8b, %r8b
	jne	.Lhrdbfw_1124
.Lhrdbfw_1121:
	movb	$0, (%rax)
	addq	$16, %rsp
	popq	%rbx
	ret
	.section .rdata,"dr"
.Lhrdbfw_C6:

.byte 67,79,78,0
.Lhrdbfw_C7:

.byte 80,82,78,0
.Lhrdbfw_C8:

.byte 65,85,88,0
.Lhrdbfw_C9:

.byte 78,85,76,0
.Lhrdbfw_C10:

.byte 67,79,78,73,78,36,0
.Lhrdbfw_C11:

.byte 67,79,78,79,85,84,36,0
.Lhrdbfw_C12:

.byte 67,76,79,67,75,36,0
.Lhrdbfw_C13:

.byte 67,79,77,0
.Lhrdbfw_C14:

.byte 76,80,84,0
	.text
	.p2align 4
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
	je	.Lhrdbfw_1202
	js	.Lhrdbfw_1136
	movabs	$-4611681598906040321, %r8
	xorl	%ebx, %ebx
	jmp	.Lhrdbfw_1135
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1204:
	movl	%eax, %edx
	andl	$-65, %edx
	cmpb	$60, %dl
	je	.Lhrdbfw_1136
.Lhrdbfw_1140:
	movw	%ax, (%r15,%rbx,2)
	addq	$1, %rbx
	movzbl	(%rcx,%rbx), %eax
	testb	%al, %al
	je	.Lhrdbfw_1203
	testb	%al, %al
	js	.Lhrdbfw_1136
	cmpq	$258, %rbx
	ja	.Lhrdbfw_1136
.Lhrdbfw_1135:
	cmpb	$63, %al
	ja	.Lhrdbfw_1204
	btq	%rax, %r8
	jc	.Lhrdbfw_1136
	cmpb	$60, %al
	je	.Lhrdbfw_1136
	cmpb	$58, %al
	jne	.Lhrdbfw_1139
	cmpq	$1, %rbx
	jne	.Lhrdbfw_1136
	movzbl	(%rcx), %eax
	andl	$-33, %eax
	subl	$65, %eax
	cmpb	$25, %al
	ja	.Lhrdbfw_1136
	movl	$58, %eax
	jmp	.Lhrdbfw_1140
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1139:
	cmpb	$47, %al
	jne	.Lhrdbfw_1140
	movl	$92, %eax
	jmp	.Lhrdbfw_1140
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1210:
	leaq	(%r15,%rax,2), %r12
	movzwl	(%r12), %r13d
	cmpw	$46, %r13w
	je	.Lhrdbfw_1146
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1136:
	xorl	%eax, %eax
.Lhrdbfw_1132:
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
.Lhrdbfw_1203:
	xorl	%eax, %eax
	xorl	%r14d, %r14d
	leaq	.Lhrdbfw_C6(%rip), %rdi
	movw	%ax, (%r15,%rbx,2)
	leaq	.Lhrdbfw_C7(%rip), %rbp
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1161
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1206:
	addq	$1, %r14
.Lhrdbfw_1143:
	cmpq	%r14, %rbx
	jb	.Lhrdbfw_1205
.Lhrdbfw_1161:
	cmpq	%r14, %rbx
	je	.Lhrdbfw_1142
	cmpw	$92, (%r15,%r14,2)
	jne	.Lhrdbfw_1206
.Lhrdbfw_1142:
	movq	%r14, %rsi
	subq	%rax, %rsi
	je	.Lhrdbfw_1144
	movzwl	-2(%r15,%r14,2), %edx
	cmpw	$32, %dx
	je	.Lhrdbfw_1145
	cmpw	$46, %dx
	je	.Lhrdbfw_1145
	leaq	(%r15,%rax,2), %r12
	movzwl	(%r12), %r13d
.Lhrdbfw_1146:
	movl	%r13d, %edx
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1148
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1149:
	movzwl	(%r12,%rax,2), %edx
.Lhrdbfw_1148:
	cmpw	$46, %dx
	je	.Lhrdbfw_1207
	addq	$1, %rax
	cmpq	%rax, %rsi
	jne	.Lhrdbfw_1149
	cmpw	$32, -2(%r12,%rsi,2)
	jne	.Lhrdbfw_1151
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1155:
	subq	$1, %rsi
	je	.Lhrdbfw_1151
.Lhrdbfw_1154:
	cmpw	$32, -2(%r12,%rsi,2)
	je	.Lhrdbfw_1155
.Lhrdbfw_1151:
	movq	%rdi, %r8
	movq	%rsi, %rdx
	movq	%r12, %rcx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_1136
	movq	%rbp, %r8
	movq	%rsi, %rdx
	movq	%r12, %rcx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_1136
	leaq	.Lhrdbfw_C8(%rip), %r8
	movq	%rsi, %rdx
	movq	%r12, %rcx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_1136
	leaq	.Lhrdbfw_C9(%rip), %r8
	movq	%rsi, %rdx
	movq	%r12, %rcx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_1136
	leaq	.Lhrdbfw_C10(%rip), %r8
	movq	%rsi, %rdx
	movq	%r12, %rcx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_1136
	leaq	.Lhrdbfw_C11(%rip), %r8
	movq	%rsi, %rdx
	movq	%r12, %rcx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_1136
	leaq	.Lhrdbfw_C12(%rip), %r8
	movq	%rsi, %rdx
	movq	%r12, %rcx
	call	hrdbfw_device_eq
	testl	%eax, %eax
	jne	.Lhrdbfw_1136
	cmpq	$4, %rsi
	jne	.Lhrdbfw_1144
	movzwl	6(%r12), %eax
	subl	$48, %eax
	cmpw	$9, %ax
	ja	.Lhrdbfw_1144
	movzwl	%r13w, %eax
	xorl	%ecx, %ecx
	movl	$67, %edx
	jmp	.Lhrdbfw_1158
.Lhrdbfw_1208:
	leaq	.Lhrdbfw_C13(%rip), %rax
	movzbl	(%rax,%rcx), %edx
	testb	%dl, %dl
	je	.Lhrdbfw_1166
	movzwl	(%r12,%rcx,2), %eax
.Lhrdbfw_1158:
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpl	$26, %r9d
	cmovb	%r8d, %eax
	cmpl	%eax, %edx
	jne	.Lhrdbfw_1166
	addq	$1, %rcx
	cmpq	$3, %rcx
	jne	.Lhrdbfw_1208
	jmp	.Lhrdbfw_1136
.Lhrdbfw_1166:
	xorl	%edx, %edx
	movl	$76, %eax
	jmp	.Lhrdbfw_1160
.Lhrdbfw_1209:
	movzwl	(%r12,%rdx,2), %r13d
.Lhrdbfw_1160:
	movzwl	%r13w, %ecx
	leal	-97(%rcx), %r9d
	leal	-32(%rcx), %r8d
	cmpl	$26, %r9d
	cmovb	%r8d, %ecx
	cmpl	%ecx, %eax
	jne	.Lhrdbfw_1144
	addq	$1, %rdx
	cmpq	$3, %rdx
	je	.Lhrdbfw_1136
	leaq	.Lhrdbfw_C14(%rip), %rax
	movzbl	(%rax,%rdx), %eax
	testb	%al, %al
	jne	.Lhrdbfw_1209
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1144:
	leaq	1(%r14), %rax
	movq	%rax, %r14
	jmp	.Lhrdbfw_1143
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1145:
	cmpq	$1, %rsi
	je	.Lhrdbfw_1210
	cmpq	$2, %rsi
	jne	.Lhrdbfw_1136
	addq	%rax, %rax
	leaq	(%r15,%rax), %r12
	cmpw	$46, (%r12)
	jne	.Lhrdbfw_1136
	movzwl	2(%r15,%rax), %r13d
	cmpw	$46, %r13w
	je	.Lhrdbfw_1146
	jmp	.Lhrdbfw_1136
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1207:
	movq	%rax, %rsi
	testq	%rax, %rax
	jne	.Lhrdbfw_1154
	jmp	.Lhrdbfw_1151
.Lhrdbfw_1205:
	cmpw	$92, (%r15)
	je	.Lhrdbfw_1136
	movl	$1, %eax
	cmpq	$1, %rbx
	je	.Lhrdbfw_1132
	cmpw	$58, 2(%r15)
	jne	.Lhrdbfw_1132
	cmpq	$2, %rbx
	je	.Lhrdbfw_1136
	cmpw	$92, 4(%r15)
	jne	.Lhrdbfw_1136
	jmp	.Lhrdbfw_1132
.Lhrdbfw_1202:
	xorl	%edx, %edx
	xorl	%eax, %eax
	movw	%dx, (%r15)
	jmp	.Lhrdbfw_1132
	.p2align 4
hrntx_file_flush.part.0:
	movzbl	(%rdx), %eax
	testb	%al, %al
	je	.Lhrdbfw_1256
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
	je	.Lhrdbfw_1257
	cmpb	$47, %al
	jne	.Lhrdbfw_1216
	cmpb	$47, 1(%rdx)
	je	.Lhrdbfw_1254
.Lhrdbfw_1216:
	leaq	80(%rsp), %r12
	movq	%r12, %rdx
	call	hrdbfw_path.part.0
	testl	%eax, %eax
	je	.Lhrdbfw_1254
	movq	64(%rsi), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_1219
	movq	$0, 64(%rsi)
	call CloseHandle
.Lhrdbfw_1219:
	movq	%r12, %rcx
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	movl	$1073741824, %edx
	movq	$0, 48(%rsp)
	movl	$128, 40(%rsp)
	movl	$3, 32(%rsp)
	call CreateFileW
	movq	%rax, %r12
	cmpq	$-1, %rax
	je	.Lhrdbfw_1254
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	xorl	%edx, %edx
	movq	%rax, %rcx
	call SetFilePointerEx
	testl	%eax, %eax
	je	.Lhrdbfw_1223
	leaq SetEndOfFile(%rip), %rbp
	movq	%r12, %rcx
	call	*%rbp
	testl	%eax, %eax
	je	.Lhrdbfw_1223
	movq	48(%rsi), %r8
	leaq WriteFile(%rip), %rdi
	xorl	%ebx, %ebx
	leaq	76(%rsp), %r13
	testq	%r8, %r8
	jne	.Lhrdbfw_1221
	jmp	.Lhrdbfw_1222
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1258:
	movl	76(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1223
	movq	48(%rsi), %r8
	addq	%rax, %rbx
	cmpq	%rbx, %r8
	jbe	.Lhrdbfw_1222
.Lhrdbfw_1221:
	movq	32(%rsi), %rdx
	subl	%ebx, %r8d
	movq	%r13, %r9
	movq	%r12, %rcx
	movl	$0, 76(%rsp)
	movq	$0, 32(%rsp)
	addq	%rbx, %rdx
	call	*%rdi
	testl	%eax, %eax
	jne	.Lhrdbfw_1258
.Lhrdbfw_1223:
	movq	%r12, %rcx
.Lhrdbfw_1255:
	call CloseHandle
.Lhrdbfw_1254:
	movl	$7, %eax
.Lhrdbfw_1211:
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
.Lhrdbfw_1257:
	cmpb	$92, 1(%rdx)
	jne	.Lhrdbfw_1216
	jmp	.Lhrdbfw_1254
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1256:
	movl	$7, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1222:
	movq	%r12, %rcx
	call	*%rbp
	movq	%r12, %rcx
	testl	%eax, %eax
	je	.Lhrdbfw_1255
	call CloseHandle
	testl	%eax, %eax
	je	.Lhrdbfw_1254
	movl	$0, 72(%rsi)
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1211
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C15:

.byte 112,97,116,104,32,105,115,32,110,111,116,32,97,32,115,117,112,112,111,114,116,101,100,32,112,108,97,105,110,32,102,105,108,101,32,112,97,116,104,32,40,114,101,115,101,114,118,101,100,32,100,101,118,105,99,101,32,110,97,109,101,32,111,114,32,99,104,97,114,97,99,116,101,114,115,41,0
	.align 8
.Lhrdbfw_C16:

.byte 79,83,32,111,112,101,110,32,102,97,105,108,101,100,32,40,50,61,109,105,115,115,105,110,103,44,32,53,61,97,99,99,101,115,115,32,100,101,110,105,101,100,44,32,51,50,61,97,110,111,116,104,101,114,32,112,114,111,103,114,97,109,32,104,97,115,32,105,116,32,111,112,101,110,41,0
.Lhrdbfw_C17:

.byte 71,101,116,70,105,108,101,83,105,122,101,69,120,32,102,97,105,108,101,100,0
	.align 8
.Lhrdbfw_C18:

.byte 102,105,108,101,32,104,97,115,32,102,101,119,101,114,32,116,104,97,110,32,116,104,101,32,51,51,32,104,101,97,100,101,114,32,98,121,116,101,115,0
.Lhrdbfw_C19:

.byte 102,105,108,101,32,115,105,122,101,32,0
.Lhrdbfw_C20:

.byte 32,101,120,99,101,101,100,115,32,116,104,101,32,49,32,71,105,66,32,108,105,109,105,116,0
	.align 8
.Lhrdbfw_C21:

.byte 102,105,108,101,32,115,105,122,101,32,105,115,32,110,111,116,32,97,32,119,104,111,108,101,32,110,117,109,98,101,114,32,111,102,32,112,97,103,101,115,0
	.align 8
.Lhrdbfw_C22:

.byte 111,117,116,32,111,102,32,109,101,109,111,114,121,32,115,110,97,112,115,104,111,116,116,105,110,103,32,116,104,101,32,102,105,108,101,0
.Lhrdbfw_C23:

.byte 79,83,32,114,101,97,100,32,102,97,105,108,101,100,0
	.align 8
.Lhrdbfw_C24:

.byte 102,105,108,101,32,99,104,97,110,103,101,100,32,115,105,122,101,32,119,104,105,108,101,32,98,101,105,110,103,32,114,101,97,100,0
	.text
	.p2align 4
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
	je	.Lhrdbfw_1263
	movq	%rdx, %rsi
	movq	%r8, %rbx
	movq	%r9, %rdi
	cmpb	$92, %al
	je	.Lhrdbfw_1307
	cmpb	$47, %al
	jne	.Lhrdbfw_1264
	cmpb	$47, 1(%rcx)
	je	.Lhrdbfw_1263
.Lhrdbfw_1264:
	leaq	96(%rsp), %r12
	movq	%r12, %rdx
	call	hrdbfw_path.part.0
	testl	%eax, %eax
	je	.Lhrdbfw_1263
	cmpl	$2, %ebp
	je	.Lhrdbfw_1284
	xorl	%r8d, %r8d
	movl	$-1073741824, %edx
	cmpl	$1, %ebp
	movl	$-2147483648, %eax
	cmovne	%eax, %edx
.Lhrdbfw_1267:
	movq	%r12, %rcx
	movl	$128, 40(%rsp)
	xorl	%r9d, %r9d
	movq	$0, 48(%rsp)
	movl	$3, 32(%rsp)
	call CreateFileW
	movq	%rax, %r12
	cmpq	$-1, %rax
	je	.Lhrdbfw_1308
	movq	%rax, (%rdi)
	leaq GetFileSizeEx(%rip), %r14
	leaq	80(%rsp), %rdx
	movq	%rax, %rcx
	call	*%r14
	testl	%eax, %eax
	je	.Lhrdbfw_1309
	movq	80(%rsp), %r10
	cmpq	736(%rsp), %r10
	jl	.Lhrdbfw_1310
	cmpq	$1073741824, %r10
	jg	.Lhrdbfw_1311
	movl	744(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1272
	movq	%r10, %rax
	movl	744(%rsp), %ecx
	cqto
	idivq	%rcx
	testq	%rdx, %rdx
	jne	.Lhrdbfw_1312
.Lhrdbfw_1272:
	movq	%r10, %rdx
	movq	%r10, (%rbx)
	movl	$4, %r9d
	xorl	%ecx, %ecx
	movl	$12288, %r8d
	call VirtualAlloc
	movq	%rax, (%rsi)
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.Lhrdbfw_1273
	movq	(%rbx), %r8
	leaq ReadFile(%rip), %rdi
	xorl	%r15d, %r15d
	leaq	76(%rsp), %rbp
	leaq GetLastError(%rip), %r13
	testq	%r8, %r8
	jne	.Lhrdbfw_1274
	jmp	.Lhrdbfw_1275
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1279:
	movl	76(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1306
	movq	(%rbx), %r8
	movl	%eax, %edx
	movq	%r8, %rax
	subq	%r15, %rax
	cmpq	%rax, %rdx
	ja	.Lhrdbfw_1313
	addq	%rdx, %r15
	cmpq	%r15, %r8
	jbe	.Lhrdbfw_1275
	movq	(%rsi), %rdx
.Lhrdbfw_1274:
	addq	%r15, %rdx
	subl	%r15d, %r8d
	movq	%rbp, %r9
	movq	%r12, %rcx
	movl	$0, 76(%rsp)
	movq	$0, 32(%rsp)
	call	*%rdi
	testl	%eax, %eax
	jne	.Lhrdbfw_1279
	call	*%r13
	testl	%eax, %eax
	je	.Lhrdbfw_1279
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1306:
	movl	%eax, %edx
	leaq	.Lhrdbfw_C23(%rip), %rcx
	movl	$7, %r13d
	call	hrdbfw_local_werr
	jmp	.Lhrdbfw_1259
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1307:
	cmpb	$92, 1(%rcx)
	jne	.Lhrdbfw_1264
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1263:
	leaq	.Lhrdbfw_C15(%rip), %rcx
	movl	$7, %r13d
	call	hrdbfw_local_fset
.Lhrdbfw_1259:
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
.Lhrdbfw_1284:
	movl	$3, %r8d
	movl	$-2147483648, %edx
	jmp	.Lhrdbfw_1267
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1310:
	leaq	.Lhrdbfw_C18(%rip), %rcx
	movl	$1, %r13d
	call	hrdbfw_local_fset
	jmp	.Lhrdbfw_1259
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1275:
	movl	$0, 76(%rsp)
	leaq	75(%rsp), %rdx
	movq	%rbp, %r9
	movq	%r12, %rcx
	movq	$0, 32(%rsp)
	movl	$1, %r8d
	call	*%rdi
	testl	%eax, %eax
	je	.Lhrdbfw_1314
	movl	76(%rsp), %r13d
	testl	%r13d, %r13d
	jne	.Lhrdbfw_1283
	leaq	88(%rsp), %rdx
	movq	%r12, %rcx
	call	*%r14
	testl	%eax, %eax
	je	.Lhrdbfw_1283
	movq	80(%rsp), %rax
	cmpq	%rax, 88(%rsp)
	je	.Lhrdbfw_1259
.Lhrdbfw_1283:
	leaq	.Lhrdbfw_C24(%rip), %rcx
	movl	$7, %r13d
	call	hrdbfw_local_fset
	jmp	.Lhrdbfw_1259
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1311:
	leaq	.Lhrdbfw_C19(%rip), %rcx
	movl	$1, %r13d
	call	hrdbfw_local_fset
	movq	80(%rsp), %rcx
	call	hrdbfw_local_fdec
	leaq	.Lhrdbfw_C20(%rip), %rcx
	call	hrdbfw_local_fcat
	jmp	.Lhrdbfw_1259
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1313:
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1306
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1309:
	call GetLastError
	leaq	.Lhrdbfw_C17(%rip), %rcx
	movl	$7, %r13d
	movl	%eax, %edx
	call	hrdbfw_local_werr
	jmp	.Lhrdbfw_1259
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1308:
	call GetLastError
	leaq	.Lhrdbfw_C16(%rip), %rcx
	movl	$7, %r13d
	movl	%eax, %edx
	call	hrdbfw_local_werr
	jmp	.Lhrdbfw_1259
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1312:
	leaq	.Lhrdbfw_C21(%rip), %rcx
	movl	$1, %r13d
	call	hrdbfw_local_fset
	jmp	.Lhrdbfw_1259
.Lhrdbfw_1273:
	leaq	.Lhrdbfw_C22(%rip), %rcx
	movl	$8, %r13d
	call	hrdbfw_local_fset
	jmp	.Lhrdbfw_1259
.Lhrdbfw_1314:
	call GetLastError
	jmp	.Lhrdbfw_1306
	.p2align 4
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
	je	.Lhrdbfw_1337
	movl	$0, 48(%rsp)
	movl	$512, 40(%rsp)
	movq	$2048, 32(%rsp)
	call	hrdbfw_snapshot
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.Lhrdbfw_1318
	movl	16(%rsi), %ecx
	movq	48(%r12), %rax
	movl	$512, %r8d
	leaq	0(,%rcx,8), %rdi
.Lhrdbfw_1321:
	movl	$4, %r13d
	cmpq	$67108864, %rdi
	ja	.Lhrdbfw_1318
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
	call VirtualAlloc
	movq	%rax, 40(%r12)
	testq	%rax, %rax
	je	.Lhrdbfw_1325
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
	je	.Lhrdbfw_1315
	cmpl	$5, %eax
	sete	%r13b
	movzbl	%r13b, %r13d
	leal	1(%r13,%r13), %r13d
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1318:
	movq	%r12, %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	cmovne	%eax, %r13d
.Lhrdbfw_1315:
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
.Lhrdbfw_1337:
	movl	$0, 48(%rsp)
	movl	$1024, 40(%rsp)
	movq	$2048, 32(%rsp)
	call	hrdbfw_snapshot
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.Lhrdbfw_1318
	movl	16(%rsi), %ecx
	movq	48(%r12), %rax
	movl	$1024, %r8d
	leaq	0(,%rcx,8), %rdi
	jmp	.Lhrdbfw_1321
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1325:
	movl	$8, %r13d
	jmp	.Lhrdbfw_1318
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
	je	.Lhrdbfw_1339
	movl	16(%rcx), %eax
	movq	$1, 24(%rcx)
	testl	%eax, %eax
	sete	%al
	movb	%al, 39(%rcx)
	movb	%al, 38(%rcx)
	xorl	%eax, %eax
.Lhrdbfw_1339:
	ret
	.p2align 4
	.globl	hrdbf_skip
hrdbf_skip:
	cmpb	$0, 40(%rcx)
	movl	$6, %eax
	je	.Lhrdbfw_1342
	xorl	%eax, %eax
	testq	%rdx, %rdx
	je	.Lhrdbfw_1342
	movb	$0, 38(%rcx)
	movq	24(%rcx), %rax
	jle	.Lhrdbfw_1344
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
.Lhrdbfw_1346:
	movl	$1, %eax
	testl	%r9d, %r9d
	jne	.Lhrdbfw_1356
	movb	%al, 39(%rcx)
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1342:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1344:
	movq	%rdx, %r8
	negq	%r8
	cmpq	%r8, %rax
	ja	.Lhrdbfw_1347
	xorl	%eax, %eax
	movq	$1, 24(%rcx)
	movb	%al, 39(%rcx)
	xorl	%eax, %eax
	movb	$1, 38(%rcx)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1356:
	cmpq	%r9, 24(%rcx)
	seta	%al
	movb	%al, 39(%rcx)
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1347:
	addq	%rax, %rdx
	movl	16(%rcx), %r9d
	movq	%rdx, 24(%rcx)
	jmp	.Lhrdbfw_1346
	.p2align 4
	.globl	hrdbf_get
hrdbf_get:
	movl	$85, %eax
	movb	$0, 28(%r8)
	movw	%ax, (%r8)
	movb	$0, 2(%r8)
	movq	$0, 8(%r8)
	movq	$0, 16(%r8)
	movl	$0, 24(%r8)
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_1359
	testl	%edx, %edx
	je	.Lhrdbfw_1361
	movzwl	36(%rcx), %eax
	cmpl	%edx, %eax
	jb	.Lhrdbfw_1361
	jmp	hrdbf_get.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1361:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1359:
	movl	$6, %eax
	ret
	.p2align 4
	.globl	hrdbf_deleted
hrdbf_deleted:
	cmpb	$0, 40(%rcx)
	movl	$6, %eax
	je	.Lhrdbfw_1362
	movq	24(%rcx), %rax
	movl	16(%rcx), %r9d
	xorl	%r8d, %r8d
	cmpq	%r9, %rax
	ja	.Lhrdbfw_1364
	movzwl	34(%rcx), %r8d
	subq	$1, %rax
	imulq	%r8, %rax
	movzwl	32(%rcx), %r8d
	addq	(%rcx), %rax
	cmpb	$42, (%rax,%r8)
	sete	%r8b
.Lhrdbfw_1364:
	movb	%r8b, (%rdx)
	xorl	%eax, %eax
.Lhrdbfw_1362:
	ret
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C25:

.byte 39,32,99,111,110,116,101,110,116,32,105,115,32,110,111,116,32,118,97,108,105,100,32,102,111,114,32,105,116,115,32,116,121,112,101,0
	.align 8
.Lhrdbfw_C26:

.byte 39,32,110,117,109,101,114,105,99,32,99,111,110,116,101,110,116,32,111,118,101,114,102,108,111,119,115,32,105,110,116,54,52,0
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

.byte 102,105,101,108,100,32,39,0
.Lhrdbfw_C37:

.byte 39,32,104,97,115,32,122,101,114,111,32,119,105,100,116,104,0
.Lhrdbfw_C38:

.byte 67,32,102,105,101,108,100,32,39,0
.Lhrdbfw_C39:

.byte 39,32,100,101,99,108,97,114,101,115,32,100,101,99,105,109,97,108,115,0
.Lhrdbfw_C40:

.byte 78,32,102,105,101,108,100,32,39,0
.Lhrdbfw_C41:

.byte 39,32,119,105,100,116,104,32,0
.Lhrdbfw_C42:

.byte 32,47,32,100,101,99,105,109,97,108,115,32,0
.Lhrdbfw_C43:

.byte 32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,0
.Lhrdbfw_C44:

.byte 76,32,102,105,101,108,100,32,39,0
	.align 8
.Lhrdbfw_C45:

.byte 39,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,49,32,119,105,116,104,32,110,111,32,100,101,99,105,109,97,108,115,0
.Lhrdbfw_C46:

.byte 68,32,102,105,101,108,100,32,39,0
	.align 8
.Lhrdbfw_C47:

.byte 39,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,56,32,119,105,116,104,32,110,111,32,100,101,99,105,109,97,108,115,0
.Lhrdbfw_C48:

.byte 39,32,104,97,115,32,117,110,115,117,112,112,111,114,116,101,100,32,116,121,112,101,32,39,0
.Lhrdbfw_C49:

.byte 39,32,40,111,110,108,121,32,67,47,78,47,68,47,76,44,32,110,111,32,109,101,109,111,41,0
	.align 8
.Lhrdbfw_C50:

.byte 102,105,101,108,100,32,119,105,100,116,104,115,32,101,120,99,101,101,100,32,116,104,101,32,54,53,53,51,53,32,114,101,99,111,114,100,32,108,105,109,105,116,0
	.align 8
.Lhrdbfw_C51:

.byte 102,105,101,108,100,32,100,101,115,99,114,105,112,116,111,114,115,32,110,111,116,32,116,101,114,109,105,110,97,116,101,100,32,98,121,32,48,120,48,68,0
.Lhrdbfw_C52:

.byte 116,97,98,108,101,32,100,101,99,108,97,114,101,115,32,110,111,32,102,105,101,108,100,115,0
	.align 8
.Lhrdbfw_C53:

.byte 102,105,101,108,100,32,119,105,100,116,104,115,32,112,108,117,115,32,100,101,108,101,116,101,32,102,108,97,103,32,115,117,109,32,116,111,32,0
.Lhrdbfw_C54:

.byte 32,98,117,116,32,104,101,97,100,101,114,32,114,101,99,111,114,100,32,108,101,110,103,116,104,32,105,115,32,0
	.align 8
.Lhrdbfw_C55:

.byte 110,111,110,122,101,114,111,32,98,121,116,101,32,98,101,116,119,101,101,110,32,102,105,101,108,100,32,100,101,115,99,114,105,112,116,111,114,115,32,97,110,100,32,104,101,97,100,101,114,32,101,110,100,0
.Lhrdbfw_C56:

.byte 104,101,97,100,101,114,32,114,101,99,111,114,100,32,99,111,117,110,116,32,0
.Lhrdbfw_C57:

.byte 32,101,120,99,101,101,100,115,32,116,104,101,32,0
.Lhrdbfw_C58:

.byte 32,114,101,99,111,114,100,115,32,112,104,121,115,105,99,97,108,108,121,32,112,114,101,115,101,110,116,0
	.align 8
.Lhrdbfw_C59:

.byte 117,110,101,120,112,101,99,116,101,100,32,116,114,97,105,108,105,110,103,32,98,121,116,101,115,32,97,102,116,101,114,32,116,104,101,32,108,97,115,116,32,114,101,99,111,114,100,32,40,110,111,32,48,120,49,65,32,116,101,114,109,105,110,97,116,111,114,41,0
.Lhrdbfw_C60:

.byte 114,101,99,111,114,100,32,0
.Lhrdbfw_C61:

.byte 32,104,97,115,32,100,101,108,101,116,101,32,102,108,97,103,32,48,120,0
.Lhrdbfw_C62:

.byte 32,40,101,120,112,101,99,116,101,100,32,115,112,97,99,101,32,111,114,32,39,42,39,41,0
.Lhrdbfw_C63:

.byte 32,102,105,101,108,100,32,39,0
	.align 8
.Lhrdbfw_C64:

.byte 32,40,108,111,103,105,99,97,108,32,98,121,116,101,32,109,117,115,116,32,98,101,32,84,47,70,47,89,47,78,47,63,47,115,112,97,99,101,41,0
.Lhrdbfw_C65:

.byte 32,105,110,115,105,100,101,32,97,32,100,101,108,101,116,101,100,32,114,101,99,111,114,100,0
.Lhrdbfw_C66:

.byte 100,117,112,108,105,99,97,116,101,32,102,105,101,108,100,32,110,97,109,101,32,39,0
.Lhrdbfw_C67:

.byte 39,0
	.text
	.p2align 4
	.globl	hrdbf_open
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
	jbe	.Lhrdbfw_1445
	cmpb	$3, (%rdx)
	movq	%rdx, %rbx
	jne	.Lhrdbfw_1446
	movzwl	8(%rdx), %eax
	movq	%r8, %r13
	movw	%ax, hrdbf_open_tmp+32(%rip)
	movzwl	10(%rdx), %edi
	movw	%di, hrdbf_open_tmp+34(%rip)
	movl	4(%rdx), %ebp
	movl	%edi, 56(%rsp)
	movl	%ebp, hrdbf_open_tmp+16(%rip)
	cmpw	$32, %ax
	jbe	.Lhrdbfw_1371
	movq	%rax, 40(%rsp)
	testl	%edi, %edi
	je	.Lhrdbfw_1371
	cmpq	%r8, %rax
	ja	.Lhrdbfw_1371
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
.Lhrdbfw_1395:
	cmpb	$13, (%rsi)
	je	.Lhrdbfw_1447
	cmpq	48(%rsp), %r13
	je	.Lhrdbfw_1448
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	cmpw	$2046, %ax
	je	.Lhrdbfw_1449
	leal	1(%rax), %ecx
	movq	%rax, %r10
	movq	%rax, 32(%rsp)
	movzwl	%ax, %r15d
	movw	%cx, hrdbf_open_tmp+36(%rip)
	salq	$4, %r10
	xorl	%eax, %eax
	leaq	(%rdi,%r10), %r8
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1379:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, 42(%r8,%rax)
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbfw_1379
	movq	%r15, %rax
	salq	$4, %rax
	movzbl	42(%rax,%rdi), %ebp
	testb	%bpl, %bpl
	je	.Lhrdbfw_1380
	movzwl	%cx, %eax
	cmpw	$1, %cx
	jbe	.Lhrdbfw_1381
	movq	32(%rsp), %r9
	leal	-1(%rax), %r11d
	leaq	43(%rdi,%r10), %r14
	xorl	%r8d, %r8d
	leaq	hrdbf_open_tmp+53(%rip), %rax
	salq	$4, %r11
	negq	%r9
	addq	%rax, %r10
	salq	$4, %r9
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1382:
	movq	%r14, %rax
	movl	%ebp, %edx
	jmp	.Lhrdbfw_1385
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1451:
	movzbl	(%rax), %edx
	addq	$1, %rax
.Lhrdbfw_1385:
	leaq	(%rax,%r9), %rcx
	cmpb	%dl, -1(%rcx,%r8)
	jne	.Lhrdbfw_1450
	cmpq	%rax, %r10
	jne	.Lhrdbfw_1451
	leaq	.Lhrdbfw_C66(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movq	32(%rsp), %rax
	movq	%r12, %rcx
	salq	$4, %rax
	leaq	42(%rdi,%rax), %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C67(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbfw_1367
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1371:
	leaq	.Lhrdbfw_C29(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movzwl	hrdbf_open_tmp+32(%rip), %edx
	movq	%r12, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C30(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movzwl	hrdbf_open_tmp+34(%rip), %edx
	movq	%r12, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C31(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movq	%r13, %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_ddec
	movl	$1, %eax
.Lhrdbfw_1367:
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
.Lhrdbfw_1450:
	addq	$16, %r8
	cmpq	%r8, %r11
	jne	.Lhrdbfw_1382
.Lhrdbfw_1381:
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
	je	.Lhrdbfw_1452
	cmpb	$67, %cl
	je	.Lhrdbfw_1453
	cmpb	$78, %cl
	je	.Lhrdbfw_1454
	cmpb	$76, %cl
	je	.Lhrdbfw_1455
	cmpb	$68, %cl
	jne	.Lhrdbfw_1392
	cmpw	$8, 22(%rax)
	je	.Lhrdbfw_1388
	leaq	.Lhrdbfw_C46(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movq	32(%rsp), %rax
	movq	%r12, %rcx
	salq	$4, %rax
	leaq	42(%rdi,%rax), %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C47(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbfw_1367
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1445:
	leaq	.Lhrdbfw_C18(%rip), %rdx
	call	hrdbfw_local_dset
	movl	$1, %eax
	jmp	.Lhrdbfw_1367
.Lhrdbfw_1446:
	leaq	.Lhrdbfw_C27(%rip), %rdx
	call	hrdbfw_local_dset
	movzbl	(%rbx), %edx
	movq	%r12, %rcx
	call	hrdbfw_local_dhex
	leaq	.Lhrdbfw_C28(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movl	$2, %eax
	jmp	.Lhrdbfw_1367
.Lhrdbfw_1453:
	testb	%r8b, %r8b
	jne	.Lhrdbfw_1456
.Lhrdbfw_1388:
	addl	%edx, %ebx
	cmpl	$65535, %ebx
	ja	.Lhrdbfw_1457
	addq	$32, %r13
	addq	$32, %rsi
	cmpq	%r13, 40(%rsp)
	ja	.Lhrdbfw_1395
	leaq	.Lhrdbfw_C51(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movl	$1, %eax
	jmp	.Lhrdbfw_1367
.Lhrdbfw_1454:
	cmpb	$17, %r8b
	ja	.Lhrdbfw_1419
	cmpb	%r8b, %dl
	ja	.Lhrdbfw_1388
.Lhrdbfw_1419:
	leaq	.Lhrdbfw_C40(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movq	32(%rsp), %rax
	movq	%r12, %rcx
	salq	$4, %rax
	leaq	42(%rdi,%rax), %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C41(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movq	%r15, %rax
	movq	%r12, %rcx
	addq	$2, %rax
	salq	$4, %rax
	addq	%rax, %rdi
	movzbl	22(%rdi), %edx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C42(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movzbl	23(%rdi), %edx
	movq	%r12, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C43(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movl	$4, %eax
	jmp	.Lhrdbfw_1367
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1455:
	cmpw	$1, 22(%rax)
	je	.Lhrdbfw_1388
	leaq	.Lhrdbfw_C44(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movq	32(%rsp), %rax
	movq	%r12, %rcx
	salq	$4, %rax
	leaq	42(%rdi,%rax), %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C45(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbfw_1367
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1448:
	leaq	.Lhrdbfw_C32(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	movq	%r12, %rcx
	leaq	1(%rax), %rdx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C33(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbfw_1367
.Lhrdbfw_1449:
	leaq	.Lhrdbfw_C34(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movl	$4, %eax
	jmp	.Lhrdbfw_1367
.Lhrdbfw_1447:
	cmpw	$0, hrdbf_open_tmp+36(%rip)
	movl	%ebx, %esi
	movq	%r13, %rax
	movl	60(%rsp), %ebp
	movq	184(%rsp), %rbx
	movq	192(%rsp), %r13
	je	.Lhrdbfw_1458
	addq	$1, %rax
	cmpl	%esi, 56(%rsp)
	je	.Lhrdbfw_1397
	jmp	.Lhrdbfw_1459
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1398:
	addq	$1, %rax
	cmpb	$0, -1(%rbx,%rax)
	jne	.Lhrdbfw_1460
.Lhrdbfw_1397:
	cmpq	%rax, 40(%rsp)
	ja	.Lhrdbfw_1398
	movl	%esi, %ecx
	movq	%r13, %rax
	xorl	%edx, %edx
	subq	40(%rsp), %rax
	divq	%rcx
	movl	%ebp, %r8d
	cmpq	%rax, %r8
	ja	.Lhrdbfw_1461
	movq	%rcx, %rax
	imulq	%r8, %rax
	addq	40(%rsp), %rax
	cmpq	%rax, %r13
	je	.Lhrdbfw_1400
	movq	%r13, %rdx
	subq	%rax, %rdx
	cmpq	$1, %rdx
	jne	.Lhrdbfw_1401
	cmpb	$26, (%rbx,%rax)
	je	.Lhrdbfw_1400
.Lhrdbfw_1401:
	leaq	.Lhrdbfw_C59(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movl	$1, %eax
	jmp	.Lhrdbfw_1367
.Lhrdbfw_1380:
	leaq	.Lhrdbfw_C32(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movzwl	hrdbf_open_tmp+36(%rip), %edx
	movq	%r12, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C35(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbfw_1367
.Lhrdbfw_1452:
	leaq	.Lhrdbfw_C36(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movq	32(%rsp), %rax
	movq	%r12, %rcx
	salq	$4, %rax
	leaq	42(%rdi,%rax), %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C37(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbfw_1367
.Lhrdbfw_1460:
	leaq	.Lhrdbfw_C55(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movl	$1, %eax
	jmp	.Lhrdbfw_1367
.Lhrdbfw_1457:
	leaq	.Lhrdbfw_C50(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movl	$4, %eax
	jmp	.Lhrdbfw_1367
.Lhrdbfw_1456:
	leaq	.Lhrdbfw_C38(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movq	32(%rsp), %rax
	movq	%r12, %rcx
	salq	$4, %rax
	leaq	42(%rdi,%rax), %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C39(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movl	$3, %eax
	jmp	.Lhrdbfw_1367
.Lhrdbfw_1459:
	leaq	.Lhrdbfw_C53(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movl	%esi, %edx
	movq	%r12, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C54(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movzwl	hrdbf_open_tmp+34(%rip), %edx
	movq	%r12, %rcx
	call	hrdbfw_local_ddec
	movl	$1, %eax
	jmp	.Lhrdbfw_1367
.Lhrdbfw_1458:
	leaq	.Lhrdbfw_C52(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movl	$1, %eax
	jmp	.Lhrdbfw_1367
.Lhrdbfw_1392:
	leaq	.Lhrdbfw_C36(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movq	32(%rsp), %rax
	movq	%r12, %rcx
	salq	$4, %rax
	leaq	42(%rdi,%rax), %rdx
	call	hrdbfw_local_dname
	leaq	.Lhrdbfw_C48(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movzbl	(%r14), %eax
	movq	%r12, %rcx
	movb	$0, 65(%rsp)
	leal	-32(%rax), %edx
	cmpb	$95, %dl
	movl	$63, %edx
	cmovnb	%edx, %eax
	leaq	64(%rsp), %rdx
	movb	%al, 64(%rsp)
	call	hrdbfw_local_dcat
	leaq	.Lhrdbfw_C49(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movl	$3, %eax
	jmp	.Lhrdbfw_1367
.Lhrdbfw_1400:
	testl	%ebp, %ebp
	movq	%rbx, hrdbf_open_tmp(%rip)
	sete	%al
	movq	%r13, hrdbf_open_tmp+8(%rip)
	movb	$1, hrdbf_open_tmp+40(%rip)
	movq	$1, hrdbf_open_tmp+24(%rip)
	movb	%al, hrdbf_open_tmp+39(%rip)
	movb	%al, hrdbf_open_tmp+38(%rip)
	testq	%r8, %r8
	je	.Lhrdbfw_1416
	xorl	%r13d, %r13d
	leaq	hrdbf_open_tmp(%rip), %rbp
	leaq	64(%rsp), %r8
.Lhrdbfw_1405:
	movzwl	hrdbf_open_tmp+34(%rip), %eax
	movzwl	hrdbf_open_tmp+32(%rip), %edx
	imulq	%r13, %rax
	addq	$1, %r13
	addq	%rbx, %rax
	movzbl	(%rax,%rdx), %edi
	cmpb	$32, %dil
	je	.Lhrdbfw_1403
	cmpb	$42, %dil
	jne	.Lhrdbfw_1462
.Lhrdbfw_1403:
	cmpw	$0, hrdbf_open_tmp+36(%rip)
	movq	%r13, hrdbf_open_tmp+24(%rip)
	movl	$1, %esi
	movq	%rbp, %r14
	jne	.Lhrdbfw_1404
	jmp	.Lhrdbfw_1411
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1407:
	movl	%esi, %edx
	movq	%rbp, %rcx
	call	hrdbf_get.part.0
	testl	%eax, %eax
	jne	.Lhrdbfw_1463
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	addl	$1, %esi
	cmpl	%esi, %eax
	jb	.Lhrdbfw_1411
.Lhrdbfw_1404:
	movl	$85, %eax
	cmpb	$0, hrdbf_open_tmp+40(%rip)
	movb	$0, 92(%rsp)
	movw	%ax, 64(%rsp)
	movb	$0, 66(%rsp)
	movq	$0, 72(%rsp)
	movq	$0, 80(%rsp)
	movl	$0, 88(%rsp)
	jne	.Lhrdbfw_1407
	leaq	.Lhrdbfw_C60(%rip), %rdx
	movq	%r12, %rcx
	leal	-1(%rsi), %ebx
	call	hrdbfw_local_dset
	movq	%r13, %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C63(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	leal	1(%rsi), %eax
	movq	%r12, %rcx
	salq	$4, %rax
	leaq	10(%rbp,%rax), %rdx
	call	hrdbfw_local_dname
	movl	$6, %eax
	leaq	.Lhrdbfw_C25(%rip), %rdx
.Lhrdbfw_1408:
	movq	%r12, %rcx
	movl	%eax, 32(%rsp)
	call	hrdbfw_local_dcat
	movl	%ebx, %edx
	movl	32(%rsp), %eax
	salq	$4, %rdx
	cmpb	$76, 53(%rdx,%rbp)
	je	.Lhrdbfw_1464
.Lhrdbfw_1410:
	cmpb	$42, %dil
	jne	.Lhrdbfw_1367
	leaq	.Lhrdbfw_C65(%rip), %rdx
	movq	%r12, %rcx
	movl	%eax, 32(%rsp)
	call	hrdbfw_local_dcat
	movl	32(%rsp), %eax
	jmp	.Lhrdbfw_1367
.Lhrdbfw_1411:
	movl	hrdbf_open_tmp+16(%rip), %edx
	movq	%rdx, %rax
	cmpq	%r13, %rdx
	ja	.Lhrdbfw_1405
	cmpb	$0, hrdbf_open_tmp+40(%rip)
	je	.Lhrdbfw_1412
.Lhrdbfw_1402:
	movq	$1, hrdbf_open_tmp+24(%rip)
	testl	%eax, %eax
	sete	%dl
	movb	%dl, hrdbf_open_tmp+39(%rip)
	movb	%dl, hrdbf_open_tmp+38(%rip)
.Lhrdbfw_1412:
	movl	%eax, 16(%r12)
	movq	hrdbf_open_tmp+24(%rip), %rax
	xorl	%r8d, %r8d
	movq	hrdbf_open_tmp(%rip), %rdx
	movq	%rax, 24(%r12)
	movzwl	hrdbf_open_tmp+32(%rip), %eax
	movq	%rdx, (%r12)
	movq	hrdbf_open_tmp+8(%rip), %rdx
	movw	%ax, 32(%r12)
	movzwl	hrdbf_open_tmp+34(%rip), %eax
	movq	%rdx, 8(%r12)
	leaq	hrdbf_open_tmp(%rip), %rdx
	movw	%ax, 34(%r12)
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	movw	%ax, 36(%r12)
	movzbl	hrdbf_open_tmp+38(%rip), %eax
	movzwl	hrdbf_open_tmp+36(%rip), %r9d
	movb	%al, 38(%r12)
	movzbl	hrdbf_open_tmp+39(%rip), %eax
	movb	%al, 39(%r12)
	movl	$53, %eax
.Lhrdbfw_1413:
	cmpl	%r8d, %r9d
	jbe	.Lhrdbfw_1465
	leaq	-11(%rax), %rcx
.Lhrdbfw_1414:
	movzbl	(%r14,%rcx), %r10d
	movb	%r10b, (%r12,%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_1414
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
	jmp	.Lhrdbfw_1413
.Lhrdbfw_1464:
	leaq	.Lhrdbfw_C64(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movl	32(%rsp), %eax
	jmp	.Lhrdbfw_1410
.Lhrdbfw_1465:
	movb	$0, 32778(%r12)
	xorl	%eax, %eax
	movb	$1, 40(%r12)
	jmp	.Lhrdbfw_1367
.Lhrdbfw_1461:
	leaq	.Lhrdbfw_C56(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movl	hrdbf_open_tmp+16(%rip), %edx
	movq	%r12, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C57(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movzwl	hrdbf_open_tmp+32(%rip), %edx
	movzwl	hrdbf_open_tmp+34(%rip), %ecx
	movq	%r13, %rax
	subq	%rdx, %rax
	xorl	%edx, %edx
	divq	%rcx
	movq	%r12, %rcx
	movq	%rax, %rdx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C58(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbfw_1367
.Lhrdbfw_1462:
	leaq	.Lhrdbfw_C60(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dset
	movq	%r13, %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C61(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movzbl	%dil, %edx
	movq	%r12, %rcx
	call	hrdbfw_local_dhex
	leaq	.Lhrdbfw_C62(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	movl	$5, %eax
	jmp	.Lhrdbfw_1367
.Lhrdbfw_1416:
	xorl	%eax, %eax
	leaq	hrdbf_open_tmp(%rip), %r14
	jmp	.Lhrdbfw_1402
.Lhrdbfw_1463:
	leaq	.Lhrdbfw_C60(%rip), %rdx
	movq	%r12, %rcx
	movl	%eax, 32(%rsp)
	leal	-1(%rsi), %ebx
	call	hrdbfw_local_dset
	movq	%r13, %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_ddec
	leaq	.Lhrdbfw_C63(%rip), %rdx
	movq	%r12, %rcx
	call	hrdbfw_local_dcat
	leal	1(%rsi), %edx
	movq	%r12, %rcx
	salq	$4, %rdx
	leaq	10(%rbp,%rdx), %rdx
	call	hrdbfw_local_dname
	movl	32(%rsp), %eax
	leaq	.Lhrdbfw_C25(%rip), %rdx
	leaq	.Lhrdbfw_C26(%rip), %rcx
	cmpl	$4, %eax
	cmove	%rcx, %rdx
	jmp	.Lhrdbfw_1408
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
	movq	(%rcx), %rax
	movl	$4, %r8d
	movq	8(%rcx), %rcx
	movzbl	%al, %edx
	movq	%rsp, %rbp
	andq	$-16, %rsp
	cmpl	$12, %edx
	ja	.Lhrdbfw_1468
	je	.Lhrdbfw_1499
	cmpl	$5, %edx
	je	.Lhrdbfw_1472
	shrq	$8, %rax
	jne	.Lhrdbfw_1468
	xorl	%r8d, %r8d
	cmpl	$11, %edx
	jne	.Lhrdbfw_1468
	movl	$4, %r8d
	cmpq	$99991231, %rcx
	ja	.Lhrdbfw_1468
	xorl	%r8d, %r8d
	testq	%rcx, %rcx
	je	.Lhrdbfw_1468
	movq	%rcx, %rax
	movl	$4, %r8d
	movabs	$3777893186295716171, %rdx
	mulq	%rdx
	shrq	$11, %rdx
	leal	-1(%rdx), %eax
	movq	%rdx, %r9
	cmpl	$9998, %eax
	ja	.Lhrdbfw_1468
	movabs	$2951479051793528259, %r10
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
	ja	.Lhrdbfw_1486
	testq	%rcx, %rcx
	je	.Lhrdbfw_1486
	leaq	hrdbfw_local_days.0(%rip), %r8
	movl	(%r8,%rax,4), %eax
	cmpl	$2, %edx
	je	.Lhrdbfw_1500
.Lhrdbfw_1474:
	xorl	%r8d, %r8d
	cmpl	%ecx, %eax
	setb	%r8b
	sall	$2, %r8d
.Lhrdbfw_1468:
	leave
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1499:
	movq	%rax, %rdx
	shrq	$32, %rdx
	jne	.Lhrdbfw_1468
	movq	%rax, %rdx
	shrq	$16, %rdx
	je	.Lhrdbfw_1468
	movl	%edx, %r8d
	andl	$65280, %r8d
	jne	.Lhrdbfw_1486
	movzbl	%ah, %eax
	cmpl	$17, %eax
	ja	.Lhrdbfw_1486
	cmpl	%edx, %eax
	jb	.Lhrdbfw_1468
.Lhrdbfw_1486:
	leave
	movl	$4, %r8d
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1472:
	testq	%rax, %rax
	jns	.Lhrdbfw_1481
	movabs	$-9223372036854775803, %rdx
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_1468
.Lhrdbfw_1481:
	leave
	xorl	%r8d, %r8d
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1500:
	testb	$3, %r9b
	jne	.Lhrdbfw_1474
	imull	$-1030792151, %r9d, %r9d
	movl	%r9d, %edx
	rorl	$2, %edx
	cmpl	$42949672, %edx
	jbe	.Lhrdbfw_1475
	addl	$1, %eax
	jmp	.Lhrdbfw_1474
.Lhrdbfw_1475:
	rorl	$4, %r9d
	cmpl	$10737419, %r9d
	adcl	$0, %eax
	jmp	.Lhrdbfw_1474
	.p2align 4
	.globl	hrv_valtype
hrv_valtype:
	pushq	%rbp
	movzbl	(%rcx), %eax
	movl	$63, %r8d
	movq	%rsp, %rbp
	andq	$-16, %rsp
	cmpl	$12, %eax
	ja	.Lhrdbfw_1501
	leaq	hrdbfw_local_CSWTCH.564(%rip), %rdx
	movzbl	(%rdx,%rax), %r8d
.Lhrdbfw_1501:
	leave
	movl	%r8d, %eax
	ret
	.p2align 4
	.globl	hrv_i64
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
	jne	.Lhrdbfw_1506
	movzbl	%r11b, %edx
	cmpb	$12, %r11b
	je	.Lhrdbfw_1517
	testl	%edx, %edx
	je	.Lhrdbfw_1509
	cmpl	$9, %edx
	je	.Lhrdbfw_1509
	movl	$1, %eax
.Lhrdbfw_1506:
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1517:
	testl	$65280, %r11d
	jne	.Lhrdbfw_1518
.Lhrdbfw_1509:
	movq	%rsi, (%rbx)
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1518:
	movl	$2, %eax
	jmp	.Lhrdbfw_1506
	.p2align 4
	.globl	hrv_equal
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
	jne	.Lhrdbfw_1519
	movq	%r12, %rcx
	movq	%rdi, 32(%rsp)
	movq	%r13, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_1519
	movzbl	%r11b, %r15d
	movzbl	%dil, %r14d
	cmpb	$11, %r11b
	jne	.Lhrdbfw_1521
	cmpl	$11, %r14d
	jne	.Lhrdbfw_1521
.Lhrdbfw_1532:
	xorl	%edx, %edx
	cmpq	%r13, %rsi
	sete	%dl
	movl	%edx, (%rbx)
.Lhrdbfw_1519:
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
.Lhrdbfw_1521:
	cmpl	$1, %r15d
	je	.Lhrdbfw_1535
	cmpl	$1, %r14d
	je	.Lhrdbfw_1535
	cmpl	$3, %r15d
	jne	.Lhrdbfw_1524
	cmpl	$3, %r14d
	jne	.Lhrdbfw_1524
	testq	%rsi, %rsi
	sete	%dl
	testq	%r13, %r13
	setne	%cl
	xorl	%ecx, %edx
	movzbl	%dl, %edx
	movl	%edx, (%rbx)
	jmp	.Lhrdbfw_1519
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1535:
	xorl	%edx, %edx
	cmpl	%r15d, %r14d
	sete	%dl
	movl	%edx, (%rbx)
	jmp	.Lhrdbfw_1519
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1524:
	movq	%r12, %rcx
	movq	%r11, 32(%rsp)
	movq	%rsi, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_1528
	cmpl	$12, %r15d
	je	.Lhrdbfw_1558
	testl	%r15d, %r15d
	je	.Lhrdbfw_1527
	cmpl	$9, %r15d
	jne	.Lhrdbfw_1528
.Lhrdbfw_1527:
	movq	%r12, %rcx
	movq	%rdi, 32(%rsp)
	movq	%r13, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_1528
	cmpl	$12, %r14d
	je	.Lhrdbfw_1559
	testl	%r14d, %r14d
	je	.Lhrdbfw_1532
	cmpl	$9, %r14d
	je	.Lhrdbfw_1532
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1528:
	leaq	64(%rsp), %rdx
	leaq	56(%rsp), %r8
	movq	%r12, %rcx
	movq	%r11, 32(%rsp)
	movq	%rsi, 40(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	je	.Lhrdbfw_1560
.Lhrdbfw_1534:
	movl	$1, %eax
	jmp	.Lhrdbfw_1519
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1558:
	testl	$65280, %r11d
	je	.Lhrdbfw_1527
	jmp	.Lhrdbfw_1528
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1560:
	leaq	72(%rsp), %rdx
	leaq	60(%rsp), %r8
	movq	%r12, %rcx
	movq	%rdi, 32(%rsp)
	movq	%r13, 40(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbfw_1534
	xorl	%edx, %edx
	movsd	64(%rsp), %xmm0
	ucomisd	72(%rsp), %xmm0
	setnp	%dl
	cmovne	%eax, %edx
	movl	%edx, (%rbx)
	jmp	.Lhrdbfw_1519
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1559:
	testl	$65280, %edi
	je	.Lhrdbfw_1532
	jmp	.Lhrdbfw_1528
	.p2align 4
	.globl	hrv_compare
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
	jne	.Lhrdbfw_1561
	movq	%r13, %rcx
	movq	%rsi, 32(%rsp)
	movq	%rdi, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	je	.Lhrdbfw_1582
.Lhrdbfw_1561:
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
.Lhrdbfw_1582:
	movq	%r13, %rcx
	movq	%r11, 32(%rsp)
	movq	%r12, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_1563
	movzbl	%r11b, %eax
	cmpb	$12, %r11b
	je	.Lhrdbfw_1583
	testl	%eax, %eax
	je	.Lhrdbfw_1565
	cmpl	$9, %eax
	je	.Lhrdbfw_1565
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1563:
	leaq	64(%rsp), %rdx
	leaq	56(%rsp), %r8
	movq	%r13, %rcx
	movq	%r11, 32(%rsp)
	movq	%r12, 40(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	je	.Lhrdbfw_1584
.Lhrdbfw_1571:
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
.Lhrdbfw_1584:
	leaq	72(%rsp), %rdx
	leaq	60(%rsp), %r8
	movq	%r13, %rcx
	movq	%rsi, 32(%rsp)
	movq	%rdi, 40(%rsp)
	call	hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbfw_1571
	movsd	64(%rsp), %xmm1
	movsd	72(%rsp), %xmm0
	movq	$-1, %rdx
	comisd	%xmm1, %xmm0
	ja	.Lhrdbfw_1572
	xorl	%edx, %edx
	comisd	%xmm0, %xmm1
	seta	%dl
.Lhrdbfw_1572:
	movq	%rdx, (%rbx)
	jmp	.Lhrdbfw_1561
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1583:
	testl	$65280, %r11d
	jne	.Lhrdbfw_1563
.Lhrdbfw_1565:
	movq	%r13, %rcx
	movq	%rsi, 32(%rsp)
	movq	%rdi, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_1563
	movzbl	%sil, %edx
	cmpb	$12, %sil
	je	.Lhrdbfw_1585
	testl	%edx, %edx
	je	.Lhrdbfw_1568
	cmpl	$9, %edx
	jne	.Lhrdbfw_1563
.Lhrdbfw_1568:
	xorl	%edx, %edx
	cmpq	%rdi, %r12
	movq	$-1, %rcx
	setg	%dl
	cmovl	%rcx, %rdx
	movq	%rdx, (%rbx)
	jmp	.Lhrdbfw_1561
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1585:
	testl	$65280, %esi
	je	.Lhrdbfw_1568
	jmp	.Lhrdbfw_1563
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
	jne	.Lhrdbfw_1586
	movzbl	%r11b, %ecx
	cmpb	$12, %r11b
	ja	.Lhrdbfw_1590
	movl	$1, %edx
	salq	%cl, %rdx
	testl	$6665, %edx
	jne	.Lhrdbfw_1588
	andl	$2, %edx
	jne	.Lhrdbfw_1592
.Lhrdbfw_1590:
	movl	$1, %eax
.Lhrdbfw_1586:
	leaq	-16(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1588:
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
.Lhrdbfw_1592:
	movl	$1, (%rsi)
	leaq	-16(%rbp), %rsp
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
	jne	.Lhrdbfw_1593
	movq	%r13, %rcx
	movzbl	%bl, %eax
	cmpb	$11, %bl
	je	.Lhrdbfw_1640
	cmpl	$12, %eax
	jne	.Lhrdbfw_1619
	movl	%ebx, %eax
	negq	%rcx
	movzbl	%bh, %ebx
	movl	$1, %r10d
	shrl	$16, %eax
	testq	%r13, %r13
	leaq	63(%rsp), %r14
	movabs	$-3689348814741910323, %r9
	movl	%eax, 44(%rsp)
	cmovns	%r13, %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1601:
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
	ja	.Lhrdbfw_1601
	cmpl	%ebx, %r8d
	ja	.Lhrdbfw_1641
	movl	$1, %r9d
.Lhrdbfw_1602:
	leal	1(%r9,%rbx), %eax
.Lhrdbfw_1603:
	movq	%r13, %rdx
	shrq	$63, %rdx
	addl	%edx, %eax
	movl	44(%rsp), %edx
	cmpq	%rsi, %rdx
	ja	.Lhrdbfw_1604
	movq	%rdx, (%rdi)
	cmpl	%edx, %eax
	ja	.Lhrdbfw_1642
	movl	44(%rsp), %r10d
	subl	%eax, %r10d
	je	.Lhrdbfw_1612
	leal	-1(%r10), %edx
	movq	%r11, %rax
	leaq	1(%r11,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1611:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_1611
.Lhrdbfw_1612:
	testq	%r13, %r13
	jns	.Lhrdbfw_1610
	movl	%r10d, %eax
	addl	$1, %r10d
	movb	$45, (%r11,%rax)
.Lhrdbfw_1610:
	testl	%r9d, %r9d
	je	.Lhrdbfw_1613
	leal	-1(%r9,%rbx), %eax
	leal	(%r10,%rax), %esi
	jmp	.Lhrdbfw_1615
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1623:
	movl	%edx, %eax
.Lhrdbfw_1615:
	movl	%esi, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%eax, %r8d
	jbe	.Lhrdbfw_1614
	movl	%eax, %ecx
	movzbl	64(%rsp,%rcx), %ecx
.Lhrdbfw_1614:
	movb	%cl, (%r11,%rdx)
	leal	-1(%rax), %edx
	cmpl	%eax, %ebx
	jne	.Lhrdbfw_1623
	addl	%r9d, %r10d
.Lhrdbfw_1613:
	testl	%ebx, %ebx
	je	.Lhrdbfw_1593
	movl	%r10d, %eax
	leal	(%r10,%rbx), %r9d
	movb	$46, (%r11,%rax)
	leal	-1(%rbx), %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1617:
	movl	%r9d, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%eax, %r8d
	jbe	.Lhrdbfw_1616
	movl	%eax, %ecx
	movzbl	64(%rsp,%rcx), %ecx
.Lhrdbfw_1616:
	movb	%cl, (%r11,%rdx)
	subl	$1, %eax
	jnb	.Lhrdbfw_1617
.Lhrdbfw_1593:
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
.Lhrdbfw_1640:
	cmpq	$7, %rsi
	jbe	.Lhrdbfw_1604
	movq	$8, (%rdi)
	testq	%r13, %r13
	je	.Lhrdbfw_1599
	movq	%r13, %rax
	movb	$47, 2(%r11)
	movabs	$3777893186295716171, %rdx
	movabs	$2951479051793528259, %r9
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
	jmp	.Lhrdbfw_1593
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1619:
	movl	$1, %r12d
	jmp	.Lhrdbfw_1593
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1643:
	movl	$32, %eax
	cmpl	$5, %ecx
	je	.Lhrdbfw_1618
.Lhrdbfw_1598:
	movb	%al, (%r11,%rcx)
	addq	$1, %rcx
	cmpq	$8, %rcx
	je	.Lhrdbfw_1593
.Lhrdbfw_1599:
	cmpl	$2, %ecx
	jne	.Lhrdbfw_1643
.Lhrdbfw_1618:
	movl	$47, %eax
	jmp	.Lhrdbfw_1598
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1641:
	movl	%r8d, %r9d
	subl	%ebx, %r9d
	testl	%ebx, %ebx
	jne	.Lhrdbfw_1602
	movl	%r9d, %eax
	jmp	.Lhrdbfw_1603
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1604:
	movl	$3, %r12d
	jmp	.Lhrdbfw_1593
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1642:
	movl	%edx, %eax
	testl	%edx, %edx
	je	.Lhrdbfw_1593
	subl	$1, %eax
	leaq	1(%r11,%rax), %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1607:
	movb	$42, (%r11)
	addq	$1, %r11
	cmpq	%r11, %rax
	jne	.Lhrdbfw_1607
	jmp	.Lhrdbfw_1593
	.p2align 4
	.globl	hrv_arith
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
	jne	.Lhrdbfw_1644
	movq	%r15, %rcx
	movq	%rdi, 32(%rsp)
	movq	%r12, 40(%rsp)
	call	hrv_validate
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.Lhrdbfw_1644
	leal	-43(%rbx), %r13d
	andl	$-3, %r13d
	je	.Lhrdbfw_1684
	cmpl	$42, %ebx
	je	.Lhrdbfw_1684
	cmpl	$47, %ebx
	je	.Lhrdbfw_1659
	cmpl	$37, %ebx
	je	.Lhrdbfw_1686
	movl	$1, %r8d
	cmpl	$94, %ebx
	je	.Lhrdbfw_1686
.Lhrdbfw_1644:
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
.Lhrdbfw_1684:
	movq	%r15, %rcx
	movq	%r11, 32(%rsp)
	movq	%r14, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_1659
	movzbl	%r11b, %eax
	cmpb	$12, %r11b
	je	.Lhrdbfw_1706
	testl	%eax, %eax
	je	.Lhrdbfw_1650
	cmpl	$9, %eax
	je	.Lhrdbfw_1650
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1659:
	leaq	64(%rsp), %r8
	leaq	80(%rsp), %rdx
	movq	%r15, %rcx
	movq	%r11, 32(%rsp)
	movq	%r14, 40(%rsp)
	call	hrv_to_double
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.Lhrdbfw_1644
	leaq	72(%rsp), %r8
	leaq	88(%rsp), %rdx
	movq	%r15, %rcx
	movq	%rdi, 32(%rsp)
	movq	%r12, 40(%rsp)
	call	hrv_to_double
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.Lhrdbfw_1644
	movsd	88(%rsp), %xmm0
	cmpl	$43, %ebx
	je	.Lhrdbfw_1707
	testl	%r13d, %r13d
	je	.Lhrdbfw_1708
	cmpl	$42, %ebx
	je	.Lhrdbfw_1709
	ucomisd	.Lhrdbfw_C68(%rip), %xmm0
	jp	.Lhrdbfw_1685
	jne	.Lhrdbfw_1685
	movl	$5, %r8d
	jmp	.Lhrdbfw_1644
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1706:
	testl	$65280, %r11d
	jne	.Lhrdbfw_1659
.Lhrdbfw_1650:
	movq	%r15, %rcx
	movq	%rdi, 32(%rsp)
	movq	%r12, 40(%rsp)
	call	hrv_validate
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.Lhrdbfw_1659
	movzbl	%dil, %eax
	cmpb	$12, %dil
	je	.Lhrdbfw_1710
	testl	%eax, %eax
	je	.Lhrdbfw_1653
	cmpl	$9, %eax
	jne	.Lhrdbfw_1659
.Lhrdbfw_1653:
	movq	$0, (%rsi)
	cmpl	$43, %ebx
	je	.Lhrdbfw_1711
	testl	%r13d, %r13d
	je	.Lhrdbfw_1712
	imulq	%r14, %r12
	movq	%r12, 8(%rsi)
	jmp	.Lhrdbfw_1644
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1686:
	leaq	48(%rsp), %r8
	leaq	56(%rsp), %rdx
	movq	%r15, %rcx
	movq	%r11, 32(%rsp)
	movq	%r14, 40(%rsp)
	call	hrv_to_double
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.Lhrdbfw_1644
	leaq	52(%rsp), %r8
	leaq	64(%rsp), %rdx
	movq	%r15, %rcx
	movq	%rdi, 32(%rsp)
	movq	%r12, 40(%rsp)
	call	hrv_to_double
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.Lhrdbfw_1644
	movsd	64(%rsp), %xmm0
	cmpl	$37, %ebx
	jne	.Lhrdbfw_1668
	ucomisd	.Lhrdbfw_C68(%rip), %xmm0
	jp	.Lhrdbfw_1669
	jne	.Lhrdbfw_1669
	movq	$0, (%rsi)
	movq	$0, 8(%rsi)
	jmp	.Lhrdbfw_1644
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1710:
	testl	$65280, %edi
	je	.Lhrdbfw_1653
	jmp	.Lhrdbfw_1659
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1709:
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
.Lhrdbfw_1662:
	movq	%rax, (%rsi)
	movq	%rdx, 8(%rsi)
	jmp	.Lhrdbfw_1644
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1685:
	movsd	80(%rsp), %xmm1
	movl	$517, %eax
	divsd	%xmm0, %xmm1
	movq	%xmm1, %rdx
	jmp	.Lhrdbfw_1662
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1707:
	addsd	80(%rsp), %xmm0
	movq	%xmm0, %rdx
.Lhrdbfw_1705:
	movl	64(%rsp), %eax
	cmpl	%eax, 72(%rsp)
	cmovnb	72(%rsp), %eax
	movl	%eax, %eax
	salq	$8, %rax
	orq	$5, %rax
	jmp	.Lhrdbfw_1662
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1708:
	movsd	80(%rsp), %xmm1
	subsd	%xmm0, %xmm1
	movq	%xmm1, %rdx
	jmp	.Lhrdbfw_1705
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1711:
	addq	%r14, %r12
	movq	%r12, 8(%rsi)
	jmp	.Lhrdbfw_1644
.Lhrdbfw_1668:
	movq	56(%rsp), %rcx
	movq	%xmm0, %r9
	movabs	$9223372036854775807, %rax
	movq	%rcx, %r10
	andq	%rax, %r10
	andq	%r9, %rax
	testq	%rcx, %rcx
	js	.Lhrdbfw_1713
	testq	%r10, %r10
	jne	.Lhrdbfw_1678
.Lhrdbfw_1673:
	movabs	$4607182418800017408, %rdx
	testq	%rax, %rax
	je	.Lhrdbfw_1671
	testq	%r9, %r9
	movl	$0, %edx
	movabs	$9218868437227405312, %rax
	cmovs	%rax, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1671:
	movq	$517, (%rsi)
	movq	%rdx, 8(%rsi)
	jmp	.Lhrdbfw_1644
.Lhrdbfw_1712:
	subq	%r12, %r14
	xorl	%r8d, %r8d
	movq	%r14, 8(%rsi)
	jmp	.Lhrdbfw_1644
.Lhrdbfw_1669:
	movsd	56(%rsp), %xmm1
	movsd	%xmm0, 80(%rsp)
	movsd	%xmm1, 72(%rsp)
	fldl 80(%rsp)
	fldl 72(%rsp)
	1: fprem
	fnstsw %ax
	test $4,%ah
	jnz 1b
	fstpl 88(%rsp)
	fstp %st(0)
	movq	88(%rsp), %rdx
	jmp	.Lhrdbfw_1671
.Lhrdbfw_1713:
	testq	%r10, %r10
	je	.Lhrdbfw_1673
	movabs	$4841369599423283199, %rdx
	movq	%rax, %xmm1
	cmpq	%rdx, %rax
	ja	.Lhrdbfw_1674
	cvttsd2siq	%xmm1, %rdx
	pxor	%xmm2, %xmm2
	cvtsi2sdq	%rdx, %xmm2
	ucomisd	%xmm1, %xmm2
	jp	.Lhrdbfw_1681
	jne	.Lhrdbfw_1681
.Lhrdbfw_1674:
	movq	%r10, 72(%rsp)
	movsd	%xmm0, 80(%rsp)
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
	movabs	$4841369599423283199, %rcx
	movq	88(%rsp), %rdx
	cmpq	%rcx, %rax
	ja	.Lhrdbfw_1671
	cvttsd2siq	%xmm1, %rax
	testb	$1, %al
	je	.Lhrdbfw_1671
	movq	%rdx, %xmm3
	pxor	%xmm0, %xmm0
	subsd	%xmm3, %xmm0
	movq	%xmm0, %rdx
	jmp	.Lhrdbfw_1671
.Lhrdbfw_1678:
	movq	%rcx, 72(%rsp)
	movsd	%xmm0, 80(%rsp)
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
	movq	88(%rsp), %rdx
	jmp	.Lhrdbfw_1671
.Lhrdbfw_1681:
	movl	$4095, %edx
	salq	$51, %rdx
	jmp	.Lhrdbfw_1671
	.section .rdata,"dr"
.Lhrdbfw_C70:

.byte 68,66,70,32,117,110,107,110,111,119,110,32,118,97,108,117,101,32,101,114,114,111,114,0
	.align 8
.Lhrdbfw_C71:

.byte 68,66,70,32,118,97,108,117,101,32,111,117,116,112,117,116,32,98,117,102,102,101,114,32,116,111,111,32,115,104,111,114,116,0
	.align 8
.Lhrdbfw_C72:

.byte 68,66,70,32,118,97,108,117,101,32,116,121,112,101,32,111,117,116,115,105,100,101,32,97,100,109,105,116,116,101,100,32,111,112,101,114,97,116,105,111,110,0
.Lhrdbfw_C73:

.byte 111,107,0
	.align 8
.Lhrdbfw_C74:

.byte 68,66,70,32,118,97,108,117,101,32,116,97,103,32,111,114,32,109,101,116,97,100,97,116,97,32,105,110,118,97,108,105,100,0
	.align 8
.Lhrdbfw_C75:

.byte 68,66,70,32,100,101,99,105,109,97,108,32,110,117,109,101,114,105,99,32,99,97,110,110,111,116,32,101,110,116,101,114,32,73,54,52,32,111,112,101,114,97,116,105,111,110,0
	.align 8
.Lhrdbfw_C76:

.byte 68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,100,105,118,105,115,105,111,110,32,98,121,32,122,101,114,111,0
	.text
	.p2align 4
	.globl	hrv_error_name
hrv_error_name:
	leaq	.Lhrdbfw_C71(%rip), %rax
	cmpl	$3, %ecx
	je	.Lhrdbfw_1714
	ja	.Lhrdbfw_1716
	leaq	.Lhrdbfw_C72(%rip), %rax
	cmpl	$1, %ecx
	je	.Lhrdbfw_1714
	leaq	.Lhrdbfw_C75(%rip), %rax
	cmpl	$2, %ecx
	jne	.Lhrdbfw_1727
.Lhrdbfw_1714:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1727:
	testl	%ecx, %ecx
	leaq	.Lhrdbfw_C73(%rip), %rdx
	leaq	.Lhrdbfw_C70(%rip), %rax
	cmove	%rdx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1716:
	leaq	.Lhrdbfw_C74(%rip), %rax
	cmpl	$4, %ecx
	je	.Lhrdbfw_1714
	cmpl	$5, %ecx
	leaq	.Lhrdbfw_C76(%rip), %rdx
	leaq	.Lhrdbfw_C70(%rip), %rax
	cmove	%rdx, %rax
	ret
	.p2align 4
	.globl	hrdbf_fmt_fixed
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
	ja	.Lhrdbfw_1731
	movq	%xmm2, %r11
	movq	%xmm2, %rdi
	movq	%xmm2, %rax
	shrq	$52, %r11
	shrq	$63, %rdi
	andl	$2047, %r11d
	movq	%rdi, 40(%rsp)
	cmpq	$2047, %r11
	je	.Lhrdbfw_1731
	movabs	$4503599627370495, %rdx
	movq	%rcx, %rsi
	movl	%r9d, %ebx
	andq	%rdx, %rax
	testq	%r11, %r11
	je	.Lhrdbfw_1826
	btsq	$52, %rax
	subl	$1075, %r11d
	movl	$2, %r9d
	movq	%rax, 256(%rsp)
.Lhrdbfw_1735:
	movl	%r9d, 544(%rsp)
	leaq	256(%rsp), %rbp
	testl	%ebx, %ebx
	je	.Lhrdbfw_1742
	xorl	%r12d, %r12d
	xorl	%r10d, %r10d
	leaq	256(%rsp), %rbp
	leaq	260(%rsp), %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1741:
	leal	-1(%r9), %eax
	movq	%rbp, %rdx
	leaq	(%rdi,%rax,4), %r8
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1743:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rdx, %r8
	jne	.Lhrdbfw_1743
	testq	%rax, %rax
	je	.Lhrdbfw_1744
	movl	%r9d, %edx
	movl	$1, %r12d
	addl	$1, %r9d
	movl	%eax, 256(%rsp,%rdx,4)
.Lhrdbfw_1744:
	addl	$1, %r10d
	cmpl	%r10d, %ebx
	jne	.Lhrdbfw_1741
	testb	%r12b, %r12b
	je	.Lhrdbfw_1742
	movl	%r9d, 544(%rsp)
.Lhrdbfw_1742:
	movl	%r11d, %edx
	addl	%ebx, %edx
	js	.Lhrdbfw_1747
	movq	%rbp, %rcx
	call	hrdbfw_local_bn_shl
	movl	544(%rsp), %edi
.Lhrdbfw_1748:
	xorl	%r12d, %r12d
	jmp	.Lhrdbfw_1754
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1755:
	cmpq	$48, %r12
	je	.Lhrdbfw_1827
	movq	%rbp, %rcx
	call	hrdbfw_local_bn_divmod_1e9
	movl	544(%rsp), %edi
	movl	%eax, 64(%rsp,%r12,4)
	addq	$1, %r12
.Lhrdbfw_1754:
	movl	%r12d, %r13d
	cmpl	$1, %edi
	jne	.Lhrdbfw_1755
	movl	256(%rsp), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_1755
	testl	%r12d, %r12d
	jne	.Lhrdbfw_1828
	movl	$0, 64(%rsp)
	movl	$48, %edx
	movb	$48, 54(%rsp)
.Lhrdbfw_1760:
	leaq	560(%rsp), %r14
	movl	%edi, %ecx
	addq	%r14, %rcx
	movq	%r14, %rax
	leal	-1(%rdi,%r14), %r8d
	jmp	.Lhrdbfw_1763
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1829:
	movl	%r8d, %edx
	subl	%eax, %edx
	movzbl	54(%rsp,%rdx), %edx
.Lhrdbfw_1763:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_1829
	testl	%r13d, %r13d
	je	.Lhrdbfw_1764
	leaq	64(%rsp), %r15
	leal	-1(%r13), %eax
	movl	$3435973837, %r9d
	leaq	(%r15,%rax,4), %r12
	leal	-1(%rdi), %ebp
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1766:
	movl	%ebp, %r10d
	movl	(%r12), %edx
	addl	$9, %ebp
	movl	%ebp, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1765:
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
	jne	.Lhrdbfw_1765
	leaq	-4(%r12), %rax
	cmpq	%r12, %r15
	je	.Lhrdbfw_1830
	movq	%rax, %r12
	jmp	.Lhrdbfw_1766
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1731:
	xorl	%eax, %eax
.Lhrdbfw_1728:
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
.Lhrdbfw_1826:
	testq	%rax, %rax
	jne	.Lhrdbfw_1831
	cmpq	$0, 40(%rsp)
	jne	.Lhrdbfw_1832
	xorl	%edx, %edx
.Lhrdbfw_1736:
	testl	%ebx, %ebx
	je	.Lhrdbfw_1737
	leal	2(%rdx,%rbx), %r8d
	cmpl	1000(%rsp), %r8d
	ja	.Lhrdbfw_1731
	movl	%edx, %eax
	movb	$48, (%rsi,%rax)
	leal	2(%rdx), %eax
	addl	$1, %edx
	movb	$46, (%rsi,%rdx)
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1739:
	movl	%edx, %ecx
	addl	$1, %edx
	movb	$48, (%rsi,%rcx)
	cmpl	%edx, %r8d
	jne	.Lhrdbfw_1739
	addl	%ebx, %eax
	jmp	.Lhrdbfw_1728
.Lhrdbfw_1832:
	movl	1000(%rsp), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_1731
	movb	$45, (%rcx)
	movl	$1, %edx
	jmp	.Lhrdbfw_1736
.Lhrdbfw_1747:
	negl	%edx
	movq	%rbp, %rcx
	call	hrdbfw_local_bn_shr_round
	movl	544(%rsp), %edi
	cmpl	$3, %eax
	je	.Lhrdbfw_1833
	cmpl	$2, %eax
	jne	.Lhrdbfw_1748
	movl	256(%rsp), %edx
	movl	%edx, %ecx
	andl	$1, %ecx
	je	.Lhrdbfw_1748
	testl	%edi, %edi
	je	.Lhrdbfw_1781
.Lhrdbfw_1751:
	movq	%rbp, %rcx
	movl	$1, %eax
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_1753
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1834:
	movl	(%rcx), %edx
.Lhrdbfw_1753:
	addq	%rdx, %rax
	addl	$1, %r8d
	addq	$4, %rcx
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpl	%edi, %r8d
	jb	.Lhrdbfw_1834
	testq	%rax, %rax
	je	.Lhrdbfw_1748
	movl	%edi, %eax
	addl	$1, %edi
.Lhrdbfw_1750:
	movl	%edi, 544(%rsp)
	movl	$1, 256(%rsp,%rax,4)
	jmp	.Lhrdbfw_1748
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1830:
	leal	0(%r13,%r13,8), %eax
	addl	%eax, %edi
.Lhrdbfw_1764:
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
	ja	.Lhrdbfw_1731
	xorl	%edx, %edx
	testq	%r15, %r15
	je	.Lhrdbfw_1769
	movb	$45, (%rsi)
	movl	$1, %edx
.Lhrdbfw_1769:
	cmpl	%edi, %ebx
	jnb	.Lhrdbfw_1770
	testl	%eax, %eax
	je	.Lhrdbfw_1786
	addl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1772:
	movzbl	(%r14), %r8d
	movl	%edx, %ecx
	addl	$1, %edx
	addq	$1, %r14
	movb	%r8b, (%rsi,%rcx)
	cmpl	%eax, %edx
	jne	.Lhrdbfw_1772
.Lhrdbfw_1771:
	testl	%ebx, %ebx
	je	.Lhrdbfw_1728
.Lhrdbfw_1773:
	cmpl	%edi, %ebx
	movl	%edi, %r10d
	leal	1(%rax), %edx
	movl	%eax, %ecx
	cmovbe	%ebx, %r10d
	movb	$46, (%rsi,%rcx)
	subl	%r10d, %ebx
	je	.Lhrdbfw_1774
	leal	1(%rbx,%rax), %r8d
	movl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1775:
	movl	%eax, %ecx
	addl	$1, %eax
	movb	$48, (%rsi,%rcx)
	cmpl	%r8d, %eax
	jne	.Lhrdbfw_1775
	addl	%ebx, %edx
.Lhrdbfw_1774:
	subl	%r10d, %edi
	leal	(%r10,%rdx), %eax
	subl	%edx, %edi
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1776:
	leal	(%rdi,%rdx), %r8d
	movl	%edx, %ecx
	addl	$1, %edx
	movzbl	560(%rsp,%r8), %r8d
	movb	%r8b, (%rsi,%rcx)
	cmpl	%eax, %edx
	jne	.Lhrdbfw_1776
	jmp	.Lhrdbfw_1728
.Lhrdbfw_1827:
	movl	252(%rsp), %r8d
	movl	$47, %r13d
.Lhrdbfw_1758:
	movl	$1, %r9d
	leaq	53(%rsp), %r11
	movl	$3435973837, %r10d
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1761:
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
	ja	.Lhrdbfw_1761
	jmp	.Lhrdbfw_1760
.Lhrdbfw_1831:
	movq	%rax, 256(%rsp)
	shrq	$32, %rax
	movl	$-1074, %r11d
	cmpq	$1, %rax
	sbbl	%r9d, %r9d
	addl	$2, %r9d
	jmp	.Lhrdbfw_1735
.Lhrdbfw_1737:
	leal	1(%rdx), %eax
	cmpl	1000(%rsp), %eax
	ja	.Lhrdbfw_1731
	movb	$48, (%rsi,%rdx)
	jmp	.Lhrdbfw_1728
.Lhrdbfw_1770:
	movb	$48, (%rsi,%rdx)
	leal	1(%rdx), %eax
	jmp	.Lhrdbfw_1773
.Lhrdbfw_1833:
	testl	%edi, %edi
	je	.Lhrdbfw_1780
	movl	256(%rsp), %edx
	jmp	.Lhrdbfw_1751
.Lhrdbfw_1786:
	movl	%edx, %eax
	jmp	.Lhrdbfw_1771
.Lhrdbfw_1781:
	xorl	%eax, %eax
	movl	%ecx, %edi
	jmp	.Lhrdbfw_1750
.Lhrdbfw_1780:
	xorl	%eax, %eax
	movl	$1, %edi
	jmp	.Lhrdbfw_1750
.Lhrdbfw_1828:
	leal	-1(%r12), %eax
	movl	64(%rsp,%rax,4), %r8d
	movq	%rax, %r13
	jmp	.Lhrdbfw_1758
	.p2align 4
	.globl	hrdbf_fmt_harbour
hrdbf_fmt_harbour:
	cmpl	$32, %r9d
	ja	.Lhrdbfw_1836
	jmp	hrdbf_fmt_harbour.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1836:
	xorl	%eax, %eax
	ret
	.p2align 4
	.globl	hrdbf_write_char
hrdbf_write_char:
	cmpb	$67, 11(%rdx)
	movl	$3, %eax
	jne	.Lhrdbfw_1837
	movzwl	14(%rdx), %eax
	addq	%rax, %rcx
	movzbl	12(%rdx), %eax
	cmpq	%r9, %rax
	cmovbe	%rax, %r9
	testq	%r9, %r9
	je	.Lhrdbfw_1839
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1840:
	movzbl	(%r8,%rax), %r10d
	movb	%r10b, (%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %r9
	jne	.Lhrdbfw_1840
	movzbl	12(%rdx), %eax
.Lhrdbfw_1839:
	cmpq	%rax, %r9
	jnb	.Lhrdbfw_1842
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1841:
	movb	$32, (%rcx,%r9)
	movzbl	12(%rdx), %eax
	addq	$1, %r9
	cmpq	%r9, %rax
	ja	.Lhrdbfw_1841
.Lhrdbfw_1842:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1837:
	ret
	.p2align 4
	.globl	hrdbf_write_number_scaled
hrdbf_write_number_scaled:
	cmpb	$78, 11(%rdx)
	jne	.Lhrdbfw_1851
	jmp	hrdbf_write_number_scaled.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1851:
	movl	$3, %eax
	ret
	.p2align 4
	.globl	hrdbf_write_number_double
hrdbf_write_number_double:
	cmpb	$78, 11(%rdx)
	jne	.Lhrdbfw_1853
	jmp	hrdbf_write_number_double.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1853:
	movl	$3, %eax
	ret
	.p2align 4
	.globl	hrdbf_write_date
hrdbf_write_date:
	cmpb	$68, 11(%rdx)
	movl	$3, %r10d
	jne	.Lhrdbfw_1874
	movzwl	14(%rdx), %eax
	addq	%rax, %rcx
	testl	%r8d, %r8d
	je	.Lhrdbfw_1877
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
	ja	.Lhrdbfw_1874
	cmpl	$9999, %r8d
	jbe	.Lhrdbfw_1874
	testl	%r11d, %r11d
	je	.Lhrdbfw_1874
	pushq	%rbx
	movl	$3518437209, %ebx
	imulq	%r9, %rbx
	shrq	$45, %rbx
	cmpl	$2, %eax
	je	.Lhrdbfw_1858
	movl	%eax, %r8d
	movl	$30, %edx
	andl	$-3, %r8d
	cmpl	$4, %r8d
	je	.Lhrdbfw_1860
	xorl	%edx, %edx
	cmpl	$9, %r8d
	setne	%dl
	addl	$30, %edx
.Lhrdbfw_1860:
	movl	$5, %r10d
	cmpl	%r11d, %edx
	jb	.Lhrdbfw_1854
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
.Lhrdbfw_1854:
	movl	%r10d, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1877:
	leaq	8(%rcx), %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1857:
	movb	$32, (%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rax
	jne	.Lhrdbfw_1857
	xorl	%r10d, %r10d
.Lhrdbfw_1874:
	movl	%r10d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1858:
	movl	$28, %edx
	testb	$3, %bl
	jne	.Lhrdbfw_1860
	imull	$-1030792151, %ebx, %r8d
	movl	$29, %edx
	movl	%r8d, %r10d
	rorl	$2, %r10d
	cmpl	$42949672, %r10d
	ja	.Lhrdbfw_1860
	rorl	$4, %r8d
	xorl	%edx, %edx
	cmpl	$10737419, %r8d
	setb	%dl
	addl	$28, %edx
	jmp	.Lhrdbfw_1860
	.p2align 4
	.globl	hrdbf_write_logical
hrdbf_write_logical:
	cmpb	$76, 11(%rdx)
	movl	$3, %eax
	jne	.Lhrdbfw_1878
	cmpb	$1, %r8b
	movzwl	14(%rdx), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rcx,%rdx)
	xorl	%eax, %eax
.Lhrdbfw_1878:
	ret
	.p2align 4
	.globl	hrdbf_write_blank
hrdbf_write_blank:
	movzbl	11(%rdx), %eax
	movzwl	14(%rdx), %r8d
	leal	-67(%rax), %r9d
	cmpb	$1, %r9b
	jbe	.Lhrdbfw_1890
	andl	$-3, %eax
	cmpb	$76, %al
	jne	.Lhrdbfw_1889
.Lhrdbfw_1890:
	movzbl	12(%rdx), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_1888
	leaq	1(%rcx,%r8), %rdx
	leaq	(%rcx,%r8), %rax
	leal	-1(%r9), %ecx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1887:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_1887
.Lhrdbfw_1888:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1889:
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
	je	.Lhrdbfw_1901
	movq	$0, 32968(%rbx)
	call CloseHandle
	testl	%eax, %eax
	je	.Lhrdbfw_1908
.Lhrdbfw_1901:
	xorl	%r12d, %r12d
.Lhrdbfw_1900:
	movq	32944(%rbx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_1898
	xorl	%edx, %edx
	movl	$32768, %r8d
	call VirtualFree
	testl	%eax, %eax
	je	.Lhrdbfw_1903
	movq	$0, 32944(%rbx)
	movq	$0, 32952(%rbx)
.Lhrdbfw_1898:
	addq	$40, %rsp
	movl	%r12d, %eax
	popq	%rbx
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1908:
	movl	$7, %r12d
	jmp	.Lhrdbfw_1900
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1903:
	movl	$7, %r12d
	addq	$40, %rsp
	movl	%r12d, %eax
	popq	%rbx
	popq	%r12
	ret
	.p2align 4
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
	movb	$0, hrdbfw_local_fsink(%rip)
	sete	%al
	movl	%r8d, 48(%rsp)
	leaq	32952(%r12), %r8
	movb	$0, 32976(%r12)
	movl	%eax, 32960(%r12)
	movl	$0, 40(%rsp)
	movq	$33, 32(%rsp)
	movl	$0, hrdbfw_local_fsink_len(%rip)
	call	hrdbfw_snapshot
	testl	%eax, %eax
	je	.Lhrdbfw_1910
	movl	%eax, %r13d
	leaq	hrdbfw_local_fsink(%rip), %rax
	leaq	32976(%r12), %rdx
	leaq	159(%rax), %r8
	jmp	.Lhrdbfw_1911
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1913:
	addq	$1, %rax
	movb	%cl, (%rdx)
	addq	$1, %rdx
	cmpq	%r8, %rax
	je	.Lhrdbfw_1912
.Lhrdbfw_1911:
	movzbl	(%rax), %ecx
	testb	%cl, %cl
	jne	.Lhrdbfw_1913
.Lhrdbfw_1912:
	movb	$0, (%rdx)
.Lhrdbfw_1915:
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
.Lhrdbfw_1910:
	movq	32944(%r12), %rdx
	movq	32952(%r12), %r8
	movq	%r12, %rcx
	call	hrdbf_open
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	.Lhrdbfw_1915
	addq	$72, %rsp
	movl	%r13d, %eax
	popq	%r12
	popq	%r13
	ret
	.section .rdata,"dr"
.Lhrdbfw_C77:

.byte 10,0
	.text
	.p2align 4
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
	movl	%ebp, %r8d
	movq	%r12, %rdx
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
	.section .rdata,"dr"
.Lhrdbfw_C78:

.byte 111,117,116,32,111,102,32,109,101,109,111,114,121,0
	.align 8
.Lhrdbfw_C79:

.byte 117,110,115,117,112,112,111,114,116,101,100,32,116,97,98,108,101,32,118,101,114,115,105,111,110,32,111,114,32,104,101,97,100,101,114,32,102,108,97,103,115,0
.Lhrdbfw_C80:

.byte 117,110,115,117,112,112,111,114,116,101,100,32,102,105,101,108,100,32,116,121,112,101,0
.Lhrdbfw_C81:

.byte 114,101,99,111,114,100,32,99,111,110,116,101,110,116,32,105,110,118,97,108,105,100,0
.Lhrdbfw_C82:

.byte 73,47,79,32,101,114,114,111,114,0
	.align 8
.Lhrdbfw_C83:

.byte 115,105,122,101,32,111,114,32,102,105,101,108,100,45,99,111,117,110,116,32,108,105,109,105,116,32,101,120,99,101,101,100,101,100,0
.Lhrdbfw_C84:

.byte 116,97,98,108,101,32,102,111,114,109,97,116,32,110,111,116,32,115,117,112,112,111,114,116,101,100,0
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
	je	.Lhrdbfw_1922
	leaq	hrdbf_wa_tab+40(%rip), %rcx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1924:
	cmpb	$0, (%rcx)
	je	.Lhrdbfw_1923
	addl	$1, %eax
	addq	$33848, %rcx
	cmpl	$8, %eax
	jne	.Lhrdbfw_1924
	leaq	.Lhrdbfw_C92(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1923:
	movl	%eax, hrdbf_wa_cur(%rip)
.Lhrdbfw_1922:
	leaq	-1(%rdx), %rax
	cmpq	$258, %rax
	ja	.Lhrdbfw_2024
	xorl	%ebx, %ebx
	jmp	.Lhrdbfw_1926
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1978:
	movq	%rsi, %rbx
.Lhrdbfw_1926:
	movzbl	(%rdi,%rbx), %eax
	testb	%al, %al
	je	.Lhrdbfw_2025
	leaq	1(%rbx), %rsi
	movb	%al, 64(%rsp,%rbx)
	leaq	64(%rsp), %r12
	cmpq	%rsi, %rdx
	jne	.Lhrdbfw_1978
	movl	hrdbf_wa_cur(%rip), %eax
	leaq	hrdbf_wa_tab(%rip), %r13
	movb	$0, 64(%rsp,%rdx)
	imulq	$33848, %rax, %rax
	leaq	33136(%r13,%rax), %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_2026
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
	ja	.Lhrdbfw_2027
	sete	%dl
	xorl	%r8d, %r8d
	movzbl	%dl, %edx
	movl	%edx, 33768(%rax)
	xorl	%eax, %eax
	jmp	.Lhrdbfw_1932
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1930:
	cmpq	%r9, %rbx
	je	.Lhrdbfw_2028
.Lhrdbfw_1932:
	movzbl	(%rdi,%rax), %edx
	movq	%rax, %r9
	addq	$1, %rax
	cmpb	$47, %dl
	je	.Lhrdbfw_1989
	cmpb	$92, %dl
	jne	.Lhrdbfw_1930
.Lhrdbfw_1989:
	movq	%rax, %r8
	cmpq	%r9, %rbx
	jne	.Lhrdbfw_1932
.Lhrdbfw_2028:
	cmpq	%rsi, %r8
	jnb	.Lhrdbfw_1933
	movq	%r8, %rax
	jmp	.Lhrdbfw_1935
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1979:
	movq	%rdx, %rax
.Lhrdbfw_1935:
	cmpb	$46, (%rdi,%rax)
	leaq	1(%rax), %rdx
	cmove	%rax, %rsi
	cmpq	%rbx, %rax
	jne	.Lhrdbfw_1979
	imulq	$33848, %rcx, %rax
	movq	%rsi, 33496(%r13,%rax)
	testq	%rsi, %rsi
	je	.Lhrdbfw_1936
.Lhrdbfw_1976:
	imulq	$33848, %rcx, %r9
	xorl	%edx, %edx
	addq	%r13, %r9
	jmp	.Lhrdbfw_1938
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2030:
	leal	-97(%rax), %r11d
	leal	-32(%rax), %r10d
	cmpb	$26, %r11b
	cmovb	%r10d, %eax
.Lhrdbfw_1937:
	movb	%al, 33236(%r9,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	jbe	.Lhrdbfw_2029
.Lhrdbfw_1938:
	movzbl	(%rdi,%rdx), %eax
	cmpb	$92, %al
	jne	.Lhrdbfw_2030
	movl	$47, %eax
	jmp	.Lhrdbfw_1937
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2029:
	testq	%r15, %r15
	je	.Lhrdbfw_2031
.Lhrdbfw_1939:
	xorl	%eax, %eax
	leaq	335(%rsp), %r9
	testq	%r14, %r14
	jne	.Lhrdbfw_1942
	jmp	.Lhrdbfw_1940
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1944:
	cmpq	$63, %rax
	je	.Lhrdbfw_1945
.Lhrdbfw_1942:
	movzbl	(%r15,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r8d
	cmpb	$26, %r10b
	cmovb	%r8d, %edx
	movb	%dl, (%r9,%rax)
	cmpq	%rax, %r14
	jne	.Lhrdbfw_1944
.Lhrdbfw_1940:
	leaq	hrdbf_wa_tab(%rip), %rdx
	xorl	%r8d, %r8d
	jmp	.Lhrdbfw_1952
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1948:
	addq	$1, %r8
	addq	$33848, %rdx
	cmpq	$8, %r8
	je	.Lhrdbfw_2032
.Lhrdbfw_1952:
	cmpq	%r8, %rcx
	je	.Lhrdbfw_1948
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_1948
	cmpq	%r14, 33840(%rdx)
	jne	.Lhrdbfw_1948
	testq	%r14, %r14
	je	.Lhrdbfw_1949
	xorl	%eax, %eax
	leaq	336(%rsp), %r9
	jmp	.Lhrdbfw_1951
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2033:
	addq	$1, %rax
	cmpq	%rax, %r14
	je	.Lhrdbfw_1949
.Lhrdbfw_1951:
	movzbl	(%r9,%rax), %edi
	cmpb	%dil, 33772(%rdx,%rax)
	je	.Lhrdbfw_2033
	cmpq	%rax, %r14
	jne	.Lhrdbfw_1948
.Lhrdbfw_1949:
	leaq	.Lhrdbfw_C90(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2032:
	testq	%r14, %r14
	je	.Lhrdbfw_1957
	imulq	$33848, %rcx, %r8
	xorl	%eax, %eax
	leaq	336(%rsp), %r9
	addq	%r13, %r8
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1956:
	movzbl	(%r9,%rax), %edx
	movb	%dl, 33772(%r8,%rax)
	addq	$1, %rax
	cmpq	%rax, %r14
	jne	.Lhrdbfw_1956
.Lhrdbfw_1957:
	imulq	$33848, %rcx, %rcx
	movb	$0, hrdbfw_local_fsink(%rip)
	leaq	0(%r13,%rcx), %r15
	movq	%r14, 33840(%r15)
	movq	%r15, %rcx
	movb	$0, 32976(%r15)
	call	hrdbf_file_close
	testl	%eax, %eax
	je	.Lhrdbfw_2034
.Lhrdbfw_1954:
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$33848, %rdx, %rdx
	cmpb	$0, 32976(%r13,%rdx)
	je	.Lhrdbfw_1959
	leaq	32976(%r13,%rdx), %r12
.Lhrdbfw_1960:
	cmpb	$0, (%r12)
	jne	.Lhrdbfw_1961
	leaq	.Lhrdbfw_C82(%rip), %r12
	cmpl	$7, %eax
	je	.Lhrdbfw_1961
	leaq	.Lhrdbfw_C78(%rip), %r12
	cmpl	$8, %eax
	je	.Lhrdbfw_1961
	leaq	.Lhrdbfw_C83(%rip), %r12
	cmpl	$4, %eax
	je	.Lhrdbfw_1961
	leaq	.Lhrdbfw_C79(%rip), %r12
	cmpl	$2, %eax
	je	.Lhrdbfw_1961
	leaq	.Lhrdbfw_C80(%rip), %r12
	cmpl	$3, %eax
	je	.Lhrdbfw_1961
	cmpl	$5, %eax
	leaq	.Lhrdbfw_C81(%rip), %r12
	leaq	.Lhrdbfw_C84(%rip), %rax
	cmovne	%rax, %r12
.Lhrdbfw_1961:
	leaq	.Lhrdbfw_C91(%rip), %rcx
	call	hrdbf_app_write
	movq	%r12, %rcx
	call	hrdbf_app_write
	leaq	.Lhrdbfw_C77(%rip), %rcx
	call	hrdbf_app_write
	call	hrdbf_app_exit
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2034:
	movl	976(%rsp), %r8d
	movq	%r12, %rdx
	movq	%r15, %rcx
	call	hrdbf_file_open.part.0
	testl	%eax, %eax
	jne	.Lhrdbfw_1954
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$33848, %rbx, %rax
	movl	33232(%r13,%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbfw_1921
	leaq	4(%rsi), %rax
	cmpq	$259, %rax
	jbe	.Lhrdbfw_2035
.Lhrdbfw_1921:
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
.Lhrdbfw_2031:
	cmpq	%rsi, %r8
	jnb	.Lhrdbfw_1981
	movq	%rsi, %r14
	xorl	%eax, %eax
	leaq	335(%rsp), %r9
	subq	%r8, %r14
	leaq	(%rdi,%r8), %r11
	jmp	.Lhrdbfw_1941
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1947:
	cmpq	$63, %rax
	je	.Lhrdbfw_1945
.Lhrdbfw_1941:
	movzbl	(%r11,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %r8d
	cmpb	$26, %r10b
	cmovb	%r8d, %edx
	movb	%dl, (%r9,%rax)
	cmpq	%r14, %rax
	jne	.Lhrdbfw_1947
	jmp	.Lhrdbfw_1940
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1945:
	leaq	.Lhrdbfw_C89(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2035:
	movb	$46, 64(%rsp,%rsi)
	movzbl	64(%rsp), %eax
	movb	$99, 65(%rsp,%rsi)
	movb	$100, 66(%rsp,%rsi)
	movb	$120, 67(%rsp,%rsi)
	movb	$0, 68(%rsp,%rsi)
	testb	%al, %al
	je	.Lhrdbfw_1966
	cmpb	$92, %al
	je	.Lhrdbfw_2036
	cmpb	$47, %al
	je	.Lhrdbfw_1970
.Lhrdbfw_1969:
	leaq	336(%rsp), %r14
	movq	%r12, %rcx
	movq	%r14, %rdx
	call	hrdbfw_path.part.0
	testl	%eax, %eax
	je	.Lhrdbfw_1966
	movq	%r14, %rcx
	xorl	%r9d, %r9d
	movq	$0, 48(%rsp)
	movl	$1, %r8d
	movl	$128, 40(%rsp)
	movl	$-2147483648, %edx
	movl	$3, 32(%rsp)
	call CreateFileW
	movq	%rax, %rcx
	cmpq	$-1, %rax
	je	.Lhrdbfw_2037
	call CloseHandle
.Lhrdbfw_2023:
	movl	hrdbf_wa_cur(%rip), %ebx
.Lhrdbfw_1966:
	imulq	$33848, %rbx, %rbx
	leaq	0(%r13,%rbx), %rdi
	movl	33768(%rdi), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_1973
	movl	$4, 33764(%rdi)
	jmp	.Lhrdbfw_1921
.Lhrdbfw_1936:
	testq	%r15, %r15
	jne	.Lhrdbfw_1939
.Lhrdbfw_1981:
	xorl	%r14d, %r14d
	jmp	.Lhrdbfw_1940
.Lhrdbfw_1933:
	imulq	$33848, %rcx, %rax
	movq	%rsi, 33496(%r13,%rax)
	jmp	.Lhrdbfw_1976
.Lhrdbfw_2037:
	call GetLastError
	subl	$2, %eax
	cmpl	$1, %eax
	jbe	.Lhrdbfw_1921
	jmp	.Lhrdbfw_2023
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_1970:
	cmpb	$47, 65(%rsp)
	jne	.Lhrdbfw_1969
	jmp	.Lhrdbfw_1966
.Lhrdbfw_1973:
	leaq	33136(%r13,%rbx), %r14
	movq	%r14, %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_1974
	movl	$1, %r9d
	movq	%rdi, %r8
	movq	%r12, %rdx
	movq	%r14, %rcx
	call	hrntx_file_open.part.0
	testl	%eax, %eax
	jne	.Lhrdbfw_1974
	movl	hrdbf_wa_cur(%rip), %eax
	addq	$5, %rsi
	imulq	$33848, %rax, %rax
	addq	%rax, %r13
	xorl	%eax, %eax
	movl	$1, 33764(%r13)
.Lhrdbfw_1975:
	movzbl	(%r12,%rax), %edx
	movb	%dl, 33504(%r13,%rax)
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.Lhrdbfw_1975
	jmp	.Lhrdbfw_1921
.Lhrdbfw_2036:
	cmpb	$92, 65(%rsp)
	jne	.Lhrdbfw_1969
	jmp	.Lhrdbfw_1966
.Lhrdbfw_1974:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	movl	$3, 33764(%r13,%rax)
	jmp	.Lhrdbfw_1921
.Lhrdbfw_2025:
	leaq	.Lhrdbfw_C86(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2026:
	leaq	.Lhrdbfw_C87(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_1959:
	leaq	32778(%r13,%rdx), %r12
	jmp	.Lhrdbfw_1960
.Lhrdbfw_2024:
	leaq	.Lhrdbfw_C85(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2027:
	leaq	.Lhrdbfw_C88(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_file_open
hrdbf_file_open:
	pushq	%r13
	movq	%rdx, %r13
	pushq	%r12
	movq	%rcx, %r12
	pushq	%rbx
	movl	%r8d, %ebx
	subq	$32, %rsp
	movb	$0, 32976(%rcx)
	movb	$0, hrdbfw_local_fsink(%rip)
	movq	$0, 8(%rcx)
	movq	$0, (%rcx)
	movl	$0, 16(%rcx)
	movq	$0, 24(%rcx)
	movl	$16842752, 36(%rcx)
	movb	$0, 40(%rcx)
	movl	$0, 32960(%rcx)
	movq	32968(%rcx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2058
	movq	$0, 32968(%r12)
	call CloseHandle
	movq	32944(%r12), %rcx
	testl	%eax, %eax
	jne	.Lhrdbfw_2042
	testq	%rcx, %rcx
	je	.Lhrdbfw_2038
	xorl	%edx, %edx
	movl	$32768, %r8d
	call VirtualFree
	testl	%eax, %eax
	je	.Lhrdbfw_2038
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
.Lhrdbfw_2042:
	testq	%rcx, %rcx
	je	.Lhrdbfw_2041
.Lhrdbfw_2040:
	xorl	%edx, %edx
	movl	$32768, %r8d
	call VirtualFree
	testl	%eax, %eax
	jne	.Lhrdbfw_2056
.Lhrdbfw_2038:
	addq	$32, %rsp
	movl	$7, %eax
	popq	%rbx
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2058:
	movq	32944(%r12), %rcx
	testq	%rcx, %rcx
	jne	.Lhrdbfw_2040
.Lhrdbfw_2041:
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
.Lhrdbfw_2056:
	movq	$0, 32944(%r12)
	movq	$0, 32952(%r12)
	jmp	.Lhrdbfw_2041
	.p2align 4
	.globl	hrdbf_file_write_record
hrdbf_file_write_record:
	movl	32960(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2063
	cmpq	$0, 32968(%rcx)
	je	.Lhrdbfw_2063
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_2063
	testq	%rdx, %rdx
	je	.Lhrdbfw_2064
	movl	16(%rcx), %r8d
	movl	$1, %eax
	cmpq	%rdx, %r8
	jnb	.Lhrdbfw_2066
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2063:
	movl	$6, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2064:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2066:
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
	je	.Lhrdbfw_2067
	cmpq	$0, 32968(%rcx)
	je	.Lhrdbfw_2067
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_2067
	jmp	hrdbf_file_append.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2067:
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
	je	.Lhrdbfw_2074
	movq	(%rsi), %rdi
	movq	16(%rsi), %rbx
	xorl	%r11d, %r11d
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2079:
	movl	%r9d, %r10d
	subl	%r11d, %r10d
	shrl $1, %r10d
	leal	(%r10,%r11), %eax
	movl	4(%rbx,%rax,8), %r8d
	movq	%rax, %r10
	testq	%rdx, %rdx
	je	.Lhrdbfw_2092
	xorl	%eax, %eax
	addq	%rdi, %r8
	jmp	.Lhrdbfw_2078
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2076:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbfw_2092
.Lhrdbfw_2078:
	movzbl	(%rcx,%rax), %r14d
	cmpb	%r14b, (%r8,%rax)
	je	.Lhrdbfw_2076
	jnb	.Lhrdbfw_2092
	leal	1(%r10), %r11d
.Lhrdbfw_2075:
	cmpl	%r9d, %r11d
	jb	.Lhrdbfw_2079
	movl	24(%rsi), %r9d
	cmpl	%r11d, %r9d
	jbe	.Lhrdbfw_2083
	movl	%r11d, %eax
	leaq	(%rbx,%rax,8), %rax
.Lhrdbfw_2082:
	movl	4(%rax), %r8d
	testq	%rdx, %rdx
	je	.Lhrdbfw_2084
	xorl	%eax, %eax
	addq	%rdi, %r8
	jmp	.Lhrdbfw_2085
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2117:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbfw_2084
.Lhrdbfw_2085:
	movzbl	(%rcx,%rax), %r10d
	cmpb	%r10b, (%r8,%rax)
	je	.Lhrdbfw_2117
.Lhrdbfw_2083:
	testl	%ebp, %ebp
	je	.Lhrdbfw_2073
	movl	88(%rsp), %eax
	testl	%eax, %eax
	jne	.Lhrdbfw_2118
	movl	%r11d, %r9d
.Lhrdbfw_2073:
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
.Lhrdbfw_2092:
	movl	%r10d, %r9d
	jmp	.Lhrdbfw_2075
.Lhrdbfw_2084:
	movl	88(%rsp), %r8d
	movl	$1, (%r12)
	movl	%r11d, %r9d
	testl	%r8d, %r8d
	je	.Lhrdbfw_2073
	movl	24(%rsi), %r10d
	cmpl	%r11d, %r10d
	jbe	.Lhrdbfw_2086
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2091:
	movl	%r10d, %r9d
	subl	%r11d, %r9d
	shrl $1, %r9d
	leal	(%r9,%r11), %eax
	movl	4(%rbx,%rax,8), %r8d
	movq	%rax, %r9
	testq	%rdx, %rdx
	je	.Lhrdbfw_2087
	xorl	%eax, %eax
	addq	%rdi, %r8
	jmp	.Lhrdbfw_2090
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2088:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbfw_2087
.Lhrdbfw_2090:
	movzbl	(%rcx,%rax), %esi
	cmpb	%sil, (%r8,%rax)
	je	.Lhrdbfw_2088
	jb	.Lhrdbfw_2087
	movl	%r9d, %r10d
.Lhrdbfw_2089:
	cmpl	%r10d, %r11d
	jb	.Lhrdbfw_2091
.Lhrdbfw_2086:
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
.Lhrdbfw_2087:
	leal	1(%r9), %r11d
	jmp	.Lhrdbfw_2089
.Lhrdbfw_2118:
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
.Lhrdbfw_2074:
	movl	24(%rsi), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_2073
	movq	16(%rsi), %rbx
	movq	(%rsi), %rdi
	xorl	%r11d, %r11d
	movq	%rbx, %rax
	jmp	.Lhrdbfw_2082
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
	subq	$144, %rsp
	movq	48(%rbp), %rsi
	testq	%rcx, %rcx
	je	.Lhrdbfw_2123
	movq	%rdx, %r11
	testq	%rdx, %rdx
	je	.Lhrdbfw_2123
	cmpb	$0, 40(%r9)
	je	.Lhrdbfw_2123
	movzwl	28(%r8), %edi
	movw	%di, 80(%rsp)
	testw	%di, %di
	je	.Lhrdbfw_2123
	testq	%rsi, %rsi
	je	.Lhrdbfw_2123
	movq	%rcx, %rbx
	movl	16(%r9), %ecx
	movq	%rcx, %rax
	movq	%rcx, 112(%rsp)
	salq	$4, %rax
	cmpq	56(%rbp), %rax
	ja	.Lhrdbfw_2123
	movzwl	18(%rdx), %edx
	movw	%dx, 86(%rsp)
	testw	%dx, %dx
	je	.Lhrdbfw_2123
	movzwl	%dx, %r15d
	movzwl	%di, %r10d
	leaq	8(%r10), %rdi
	movq	%r15, %rax
	leaq	4(%r15,%r15), %r12
	movq	%r15, 104(%rsp)
	imulq	%rdi, %rax
	addq	%r12, %rax
	cmpq	$1024, %rax
	ja	.Lhrdbfw_2123
	movq	%r15, %rdx
	movzwl	30(%r8), %eax
	addq	$1, %rdx
	movq	%rdx, 96(%rsp)
	cmpq	%r15, %rcx
	ja	.Lhrdbfw_2124
	testq	%rcx, %rcx
	je	.Lhrdbfw_2169
.Lhrdbfw_2125:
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
.Lhrdbfw_2127:
	leal	1(%rax), %r8d
	addq	$1, %rax
	movq	%rcx, 8(%rdx)
	addq	$16, %rdx
	movl	%r8d, -16(%rdx)
	addq	%r13, %rcx
	cmpq	%rax, %r9
	ja	.Lhrdbfw_2127
	cmpq	$1, 112(%rsp)
	jbe	.Lhrdbfw_2146
	movq	%r12, 120(%rsp)
	movq	112(%rsp), %r14
	leaq	16(%rsi), %r15
	movl	$1, %r13d
	movq	%rdi, 128(%rsp)
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2134:
	movl	(%r15), %r12d
	movq	8(%r15), %rcx
	movq	%r15, %r8
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2129:
	movl	-16(%r8), %r9d
	movq	-8(%r8), %rdx
	movq	%r8, %rdi
	xorl	%eax, %eax
	movl	%r9d, 136(%rsp)
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2133:
	movzbl	(%rdx,%rax), %r9d
	cmpb	%r9b, (%rcx,%rax)
	jne	.Lhrdbfw_2170
	addq	$1, %rax
	cmpq	%rax, %r10
	ja	.Lhrdbfw_2133
	movl	136(%rsp), %r9d
	cmpl	%r12d, %r9d
	jbe	.Lhrdbfw_2130
.Lhrdbfw_2132:
	movdqu	-16(%r8), %xmm0
	subq	$16, %r8
	movups	%xmm0, 16(%r8)
	cmpq	%rsi, %r8
	jne	.Lhrdbfw_2129
	movq	%rsi, %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2130:
	addq	$1, %r13
	movl	%r12d, (%rdi)
	addq	$16, %r15
	movq	%rcx, 8(%rdi)
	cmpq	%r13, %r14
	jne	.Lhrdbfw_2134
	movq	128(%rsp), %rdi
	movq	120(%rsp), %r12
.Lhrdbfw_2146:
	movq	112(%rsp), %rax
	movq	104(%rsp), %rcx
	xorl	%edx, %edx
	leaq	1(%rax,%rcx), %rax
	divq	96(%rsp)
	movq	%rax, 128(%rsp)
	cmpq	%rcx, %rax
	jbe	.Lhrdbfw_2126
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2123:
	xorl	%eax, %eax
.Lhrdbfw_2119:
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
.Lhrdbfw_2124:
	movq	104(%rsp), %rcx
	movq	%rcx, %rdx
	imulq	%rcx, %rdx
	cmpq	112(%rsp), %rdx
	jnb	.Lhrdbfw_2125
	jmp	.Lhrdbfw_2123
.Lhrdbfw_2169:
	movq	$1, 128(%rsp)
.Lhrdbfw_2126:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2135:
	movzbl	(%r11,%rax), %edx
	movb	%dl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	$1024, %rax
	jne	.Lhrdbfw_2135
	movq	128(%rsp), %rax
	testq	%rax, %rax
	je	.Lhrdbfw_2136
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
.Lhrdbfw_2139:
	movq	72(%rsp), %rsi
	cmpq	%rsi, 136(%rsp)
	je	.Lhrdbfw_2171
	movzbl	86(%rsp), %eax
	movq	104(%rsp), %r13
	movb	%al, (%r12)
	movzbl	84(%rsp), %eax
	movb	%al, 1(%r12)
.Lhrdbfw_2138:
	movq	120(%rsp), %rax
	xorl	%r14d, %r14d
	salq	$4, %rax
	addq	48(%rbp), %rax
	movq	%rax, %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2141:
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
	call	hrdbfw_local_nxputslot
	cmpq	%r13, %r14
	jne	.Lhrdbfw_2141
.Lhrdbfw_2142:
	movl	%ebx, 56(%rsp)
	movq	%r13, %rdx
	movq	%r12, %rcx
	movq	%rdi, %r9
	movq	$0, 48(%rsp)
	movq	%r15, %r8
	addq	$1024, %r12
	movl	$0, 40(%rsp)
	movl	$0, 32(%rsp)
	call	hrdbfw_local_nxputslot
	movq	96(%rsp), %rdx
	addq	%rdx, 120(%rsp)
	addq	$1, 136(%rsp)
	movq	136(%rsp), %rax
	subq	%rdx, 88(%rsp)
	cmpq	128(%rsp), %rax
	jne	.Lhrdbfw_2139
	movq	128(%rsp), %rax
	movq	16(%rbp), %rbx
	movq	%r15, %r12
	movq	48(%rbp), %rsi
	cmpq	$1, %rax
	je	.Lhrdbfw_2136
	leaq	1(%rax), %r13
	subl	$1, %eax
	movq	104(%rsp), %r14
	movl	$1, %r15d
	salq	$10, %r13
	leaq	(%rbx,%r13), %rcx
	movw	%ax, (%rcx)
	movq	%rcx, %rbx
	jmp	.Lhrdbfw_2143
.Lhrdbfw_2149:
	movq	%rax, %r15
.Lhrdbfw_2143:
	leaq	-1(%r15), %rdx
	cmpq	%r14, 112(%rsp)
	jbe	.Lhrdbfw_2123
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
	call	hrdbfw_local_nxputslot
	leaq	1(%r15), %rax
	addq	96(%rsp), %r14
	cmpq	128(%rsp), %rax
	jne	.Lhrdbfw_2149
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
	call	hrdbfw_local_nxputslot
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
.Lhrdbfw_2144:
	addq	128(%rsp), %rax
	salq	$10, %rax
	jmp	.Lhrdbfw_2119
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2170:
	jb	.Lhrdbfw_2132
	jmp	.Lhrdbfw_2130
.Lhrdbfw_2171:
	movq	88(%rsp), %rsi
	cmpq	%rsi, 104(%rsp)
	jb	.Lhrdbfw_2123
	movl	%esi, %eax
	movb	%sil, (%r12)
	shrw	$8, %ax
	movb	%al, 1(%r12)
	testq	%rsi, %rsi
	jne	.Lhrdbfw_2148
	xorl	%r13d, %r13d
	jmp	.Lhrdbfw_2142
.Lhrdbfw_2148:
	movq	88(%rsp), %r13
	jmp	.Lhrdbfw_2138
.Lhrdbfw_2136:
	movl	$1024, 4(%rbx)
	movl	$1, %eax
	jmp	.Lhrdbfw_2144
	.p2align 4
	.globl	hrcdx_build
hrcdx_build:
	testq	%rcx, %rcx
	je	.Lhrdbfw_2261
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
	je	.Lhrdbfw_2177
	cmpb	$0, 40(%r9)
	movq	%r9, %r14
	je	.Lhrdbfw_2177
	movzwl	28(%r8), %r13d
	testw	%r13w, %r13w
	je	.Lhrdbfw_2177
	cmpq	$0, 48(%rbp)
	je	.Lhrdbfw_2177
	movl	16(%r9), %esi
	movq	%rsi, %rax
	movq	%rsi, %r12
	salq	$4, %rax
	cmpq	56(%rbp), %rax
	ja	.Lhrdbfw_2177
	movl	(%rdx), %eax
	cmpl	$1023, %eax
	jbe	.Lhrdbfw_2177
	testl	$511, %eax
	jne	.Lhrdbfw_2177
	movq	%rcx, %rbx
	movq	8(%r9), %rcx
	leaq	-512(%rcx), %rdx
	cmpq	%rdx, %rax
	ja	.Lhrdbfw_2177
	leaq	(%rdi,%rax), %r15
	cmpw	$3, (%r15)
	jne	.Lhrdbfw_2177
	cmpw	$1, 2(%rdi,%rax)
	jne	.Lhrdbfw_2177
	movzwl	30(%r8), %eax
	leaq	208(%rsp), %r10
	movl	$10, %edx
	movq	%r15, %rcx
	movq	%r10, %r8
	movq	%r10, 168(%rsp)
	movw	%ax, 176(%rsp)
	movq	$512, 200(%rsp)
	call	hrdbfw_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbfw_2177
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
	call	hrdbfw_local_cxkey
	testl	%eax, %eax
	jne	.Lhrdbfw_2177
	movl	196(%rsp), %eax
	movl	%eax, 152(%rsp)
	cmpl	$1023, %eax
	jbe	.Lhrdbfw_2177
	testl	$511, %eax
	jne	.Lhrdbfw_2177
	movl	%eax, %ecx
	movq	8(%r14), %rax
	movq	%rcx, 144(%rsp)
	subq	$512, %rax
	cmpq	%rax, %rcx
	ja	.Lhrdbfw_2177
	movl	$1, %eax
	testq	%rsi, %rsi
	movl	$1, %r8d
	cmove	%eax, %r12d
	movl	%eax, %ecx
	jmp	.Lhrdbfw_2180
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2182:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.Lhrdbfw_2181
.Lhrdbfw_2180:
	movl	%r8d, %edx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%edx, %r12d
	ja	.Lhrdbfw_2182
.Lhrdbfw_2181:
	movzwl	%r13w, %r8d
	movl	$16, %edx
	movl	%ecx, %eax
	cmpl	$16, %ecx
	movl	%r8d, 88(%rsp)
	cmovb	%edx, %eax
	movl	$3, %r9d
	movl	$1, %edx
.Lhrdbfw_2218:
	movl	$1, %r11d
	jmp	.Lhrdbfw_2183
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2185:
	addl	$1, %r11d
	cmpl	$32, %r11d
	je	.Lhrdbfw_2184
.Lhrdbfw_2183:
	movl	%r11d, %ecx
	movl	%edx, %r15d
	sall	%cl, %r15d
	movl	%r15d, %ecx
	subl	$1, %ecx
	cmpl	%ecx, %r8d
	ja	.Lhrdbfw_2185
	leal	0(,%r9,4), %ecx
	subl	%r11d, %ecx
	addl	%ecx, %ecx
	cmpl	$32, %ecx
	ja	.Lhrdbfw_2184
	cmpl	%ecx, %eax
	ja	.Lhrdbfw_2184
	movl	%edx, %r10d
	sall	%cl, %r10d
	subl	$1, %r10d
	cmpl	16(%r14), %r10d
	jnb	.Lhrdbfw_2264
.Lhrdbfw_2184:
	cmpl	$6, %r9d
	je	.Lhrdbfw_2177
	addl	$1, %r9d
	jmp	.Lhrdbfw_2218
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2177:
	xorl	%eax, %eax
.Lhrdbfw_2172:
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
.Lhrdbfw_2261:
	xorl	%eax, %eax
	ret
.Lhrdbfw_2264:
	movzwl	%r13w, %r10d
	movl	%r9d, %eax
	movl	%ecx, 140(%rsp)
	leaq	8(%r10), %r15
	leaq	(%r10,%rax), %rcx
	movq	%rax, 112(%rsp)
	movl	%r9d, 136(%rsp)
	movq	%r15, 104(%rsp)
	cmpq	$488, %rcx
	ja	.Lhrdbfw_2177
	cmpq	$500, %r15
	ja	.Lhrdbfw_2177
	movl	$488, %eax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, 168(%rsp)
	testq	%rsi, %rsi
	je	.Lhrdbfw_2220
	movq	%rax, %rcx
	xorl	%edx, %edx
	leaq	-1(%rsi,%rax), %rax
	divq	%rcx
	xorl	%edx, %edx
	movq	%rax, %r12
	movl	$500, %eax
	divq	%r15
	cmpq	%r12, %rax
	jb	.Lhrdbfw_2177
.Lhrdbfw_2186:
	movzwl	176(%rsp), %eax
	movq	48(%rbp), %r8
	xorl	%ecx, %ecx
	addq	$2, %rax
	salq	$4, %rax
	leaq	(%r14,%rax), %r9
	jmp	.Lhrdbfw_2187
.Lhrdbfw_2188:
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
.Lhrdbfw_2187:
	cmpq	%rsi, %rcx
	jb	.Lhrdbfw_2188
	movl	$16, %r15d
	movl	$1, %r14d
.Lhrdbfw_2189:
	cmpq	%rsi, %r14
	jnb	.Lhrdbfw_2265
	movq	48(%rbp), %rax
	movq	%r15, %r8
	movl	(%rax,%r15), %r9d
	movq	8(%rax,%r15), %rdx
.Lhrdbfw_2190:
	movq	48(%rbp), %rax
	movq	%r8, 176(%rsp)
	movl	-16(%rax,%r8), %eax
	movl	%eax, 160(%rsp)
	movq	48(%rbp), %rax
	movq	-8(%rax,%r8), %rcx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2194:
	movzbl	(%rcx,%rax), %r8d
	cmpb	%r8b, (%rdx,%rax)
	jne	.Lhrdbfw_2266
	addq	$1, %rax
	cmpq	%rax, %r10
	ja	.Lhrdbfw_2194
	xorl	%eax, %eax
	movq	176(%rsp), %r8
	cmpl	160(%rsp), %r9d
	setb	%al
.Lhrdbfw_2196:
	testl	%eax, %eax
	je	.Lhrdbfw_2191
	movq	48(%rbp), %rax
	movdqu	-16(%rax,%r8), %xmm0
	movups	%xmm0, 176(%rsp)
	movups	%xmm0, (%rax,%r8)
	subq	$16, %r8
	jne	.Lhrdbfw_2190
.Lhrdbfw_2191:
	addq	48(%rbp), %r8
	addq	$1, %r14
	addq	$16, %r15
	movl	%r9d, (%r8)
	movq	%rdx, 8(%r8)
	jmp	.Lhrdbfw_2189
.Lhrdbfw_2220:
	movl	$1, %r12d
	jmp	.Lhrdbfw_2186
.Lhrdbfw_2266:
	sbbl	%eax, %eax
	movq	176(%rsp), %r8
	shrl	$31, %eax
	jmp	.Lhrdbfw_2196
.Lhrdbfw_2265:
	movq	144(%rsp), %rcx
	xorl	%eax, %eax
	addq	$1024, %rcx
	movq	%rcx, 160(%rsp)
.Lhrdbfw_2198:
	movzbl	(%rdi,%rax), %edx
	movb	%dl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rax, 160(%rsp)
	ja	.Lhrdbfw_2198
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
.Lhrdbfw_2199:
	cmpq	%r15, %r12
	je	.Lhrdbfw_2267
	cmpq	%r15, 128(%rsp)
	je	.Lhrdbfw_2222
	movq	168(%rsp), %rax
	leaq	(%rax,%rdx), %rsi
	movq	%rsi, %r14
.Lhrdbfw_2200:
	movq	%r14, %rcx
	movl	176(%rsp), %ebx
	movq	%r8, %rax
	leaq	512(%r8), %rdi
	subq	%rdx, %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2201:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdi
	jne	.Lhrdbfw_2201
	movl	%ecx, %eax
	movl	%ebx, 176(%rsp)
	shrw	$8, %ax
	testq	%r15, %r15
	jne	.Lhrdbfw_2227
	cmpq	$1, %r12
	jne	.Lhrdbfw_2227
	movb	$3, (%r8)
	movb	$0, 1(%r8)
	movb	%cl, 2(%r8)
	movb	$-1, 4(%r8)
	movb	$-1, 5(%r8)
	movb	$-1, 6(%r8)
	movb	$-1, 7(%r8)
	movb	%al, 3(%r8)
	orl	$-1, %eax
.Lhrdbfw_2205:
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
	je	.Lhrdbfw_2210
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
.Lhrdbfw_2209:
	movq	%r9, 176(%rsp)
	movl	(%r9), %eax
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2207:
	leal	0(,%rdx,8), %ecx
	movq	%rax, %r9
	shrq	%cl, %r9
	movb	%r9b, 24(%r8,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %r11
	jne	.Lhrdbfw_2207
	movq	176(%rsp), %r9
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2208:
	movq	8(%r9), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, 0(%r13,%rax)
	addq	$1, %rax
	cmpq	%rax, %r10
	jne	.Lhrdbfw_2208
	addq	$16, %r9
	subq	%r10, %r13
	addq	%rdx, %r8
	cmpq	%r9, %r14
	jne	.Lhrdbfw_2209
	movl	%ebx, 176(%rsp)
.Lhrdbfw_2210:
	addq	$1, %r15
	movq	%rsi, %rdx
	movq	%rdi, %r8
	addl	$512, 156(%rsp)
	jmp	.Lhrdbfw_2199
.Lhrdbfw_2227:
	movb	$2, (%r8)
	movb	$0, 1(%r8)
	movb	%cl, 2(%r8)
	movb	%al, 3(%r8)
	testq	%r15, %r15
	je	.Lhrdbfw_2223
	movl	156(%rsp), %eax
	subl	$1024, %eax
.Lhrdbfw_2204:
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
	jmp	.Lhrdbfw_2205
.Lhrdbfw_2222:
	movq	168(%rsp), %rax
	movq	120(%rsp), %r14
	leaq	(%rax,%rdx), %rsi
	jmp	.Lhrdbfw_2200
.Lhrdbfw_2267:
	movq	160(%rsp), %rcx
	movq	120(%rsp), %rsi
	movq	16(%rbp), %rbx
	movq	%rcx, %r13
	cmpq	$1, %r12
	jbe	.Lhrdbfw_2212
	movq	%r12, %rax
	salq	$9, %rax
	movq	%rax, %r13
	addq	%rcx, %r13
	leaq	(%rbx,%r13), %rdx
	leaq	512(%rdx), %rcx
	movq	%rdx, %rax
.Lhrdbfw_2213:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_2213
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
.Lhrdbfw_2216:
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
.Lhrdbfw_2215:
	movq	8(%r8), %rax
	movzbl	(%rax,%rcx), %eax
	movb	%al, 12(%r9,%rcx)
	addq	$1, %rcx
	cmpl	%ecx, 88(%rsp)
	ja	.Lhrdbfw_2215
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
	jne	.Lhrdbfw_2216
.Lhrdbfw_2212:
	movq	144(%rsp), %rax
	movl	%r13d, (%rbx,%rax)
	xorl	%eax, %eax
	cmpq	$1, %r12
	seta	%al
	addq	%r12, %rax
	salq	$9, %rax
	addq	160(%rsp), %rax
	jmp	.Lhrdbfw_2172
.Lhrdbfw_2223:
	orl	$-1, %eax
	jmp	.Lhrdbfw_2204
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
	je	.Lhrdbfw_2289
	movq	%rcx, %rsi
	movl	16(%r14), %ecx
	movl	76(%rsi), %r8d
	movq	%rcx, %rdi
	leaq	0(,%rcx,8), %rbx
	movq	%rbx, 88(%rsp)
	salq	$4, %rdi
	testl	%r8d, %r8d
	je	.Lhrdbfw_2270
	movq	48(%rsi), %rax
	movq	32(%rsi), %rdx
	movq	$512, 104(%rsp)
	cmpq	$2047, %rax
	jbe	.Lhrdbfw_2316
	testl	$511, %eax
	jne	.Lhrdbfw_2316
	movl	(%rdx), %ecx
	cmpl	$1023, %ecx
	jbe	.Lhrdbfw_2316
	testl	$511, %ecx
	jne	.Lhrdbfw_2316
	subq	$512, %rax
	cmpq	%rax, %rcx
	jbe	.Lhrdbfw_2319
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2316:
	movl	$1, %ebx
.Lhrdbfw_2268:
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
.Lhrdbfw_2270:
	movzwl	18(%rdx), %edx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_2279
	movl	$4, %ebx
	testw	%dx, %dx
	je	.Lhrdbfw_2268
	movq	$1, 80(%rsp)
	movl	$2048, %edx
.Lhrdbfw_2280:
	leaq	7(%rcx), %rbx
	leaq VirtualAlloc(%rip), %r13
	movl	$4, %r9d
	xorl	%ecx, %ecx
	movl	$12288, %r8d
	shrq	$3, %rbx
	call	*%r13
	movq	%rax, %r12
	testq	%rax, %rax
	je	.Lhrdbfw_2315
	leaq	(%rdi,%rbx), %r15
	addq	80(%rsp), %r15
	movl	$4, %r9d
	xorl	%ecx, %ecx
	movl	$12288, %r8d
	movq	%r15, %rdx
	call	*%r13
	movq	%rax, %r13
	testq	%rax, %rax
	je	.Lhrdbfw_2320
	movq	%rdi, 40(%rsp)
	movq	%r14, %r9
	movq	%rsi, %r8
	movq	%r12, %rcx
	movq	%rax, 32(%rsp)
	movq	(%rsi), %rdx
	call	hrntx_build
	movq	%rax, %rdi
	testq	%rax, %rax
	je	.Lhrdbfw_2318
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
	jne	.Lhrdbfw_2318
	movq	64(%rsi), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2286
	movq	$0, 64(%rsi)
	call CloseHandle
.Lhrdbfw_2286:
	movq	32(%rsi), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2287
	movl	$32768, %r8d
	xorl	%edx, %edx
	call VirtualFree
.Lhrdbfw_2287:
	movq	40(%rsi), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2288
	movl	$32768, %r8d
	xorl	%edx, %edx
	call VirtualFree
.Lhrdbfw_2288:
	movdqu	144(%rsp), %xmm0
	movq	%r12, 32(%rsi)
	movdqu	160(%rsp), %xmm1
	movq	%rdi, 48(%rsi)
	movq	%r13, 40(%rsi)
	movq	%r15, 56(%rsi)
	movl	$1, 72(%rsi)
	movups	%xmm0, (%rsi)
	movups	%xmm1, 16(%rsi)
	jmp	.Lhrdbfw_2268
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2279:
	movzwl	%dx, %r8d
	leal	-1(%rcx,%rdx), %eax
	xorl	%edx, %edx
	movl	$4, %ebx
	divq	%r8
	cmpq	%r8, %rax
	ja	.Lhrdbfw_2268
	cmpq	$1, %rax
	jbe	.Lhrdbfw_2281
	leaq	2(%rax), %rdx
	addq	$9, %rax
	shrq	$3, %rax
	salq	$10, %rdx
	movq	%rax, 80(%rsp)
	jmp	.Lhrdbfw_2280
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2318:
	leaq VirtualFree(%rip), %rbx
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r12, %rcx
	call	*%rbx
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r13, %rcx
	call	*%rbx
	movl	$1, %ebx
	jmp	.Lhrdbfw_2268
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2289:
	movl	$6, %ebx
	jmp	.Lhrdbfw_2268
.Lhrdbfw_2321:
	movq	%r15, %rcx
	call	hrdbfw_release.isra.0
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2315:
	movl	$8, %ebx
	jmp	.Lhrdbfw_2268
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2319:
	leaq	(%rdx,%rcx), %r13
	leaq	112(%rsp), %r15
	movl	$10, %edx
	movq	%r15, %r8
	movq	%r13, %rcx
	call	hrdbfw_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbfw_2316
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
	call	hrdbfw_local_cxkey
	testl	%eax, %eax
	jne	.Lhrdbfw_2316
	movl	100(%rsp), %ecx
	movq	%rcx, %rax
	cmpl	$1023, %ecx
	jbe	.Lhrdbfw_2316
	testl	$511, %eax
	jne	.Lhrdbfw_2316
	movq	48(%rsi), %rax
	subq	$1024, %rax
	cmpq	%rcx, %rax
	jb	.Lhrdbfw_2316
	movzwl	28(%rsi), %r8d
	movl	$500, %eax
	xorl	%edx, %edx
	leaq VirtualAlloc(%rip), %r13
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
	je	.Lhrdbfw_2315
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
	je	.Lhrdbfw_2321
	movq	32(%rsi), %rdx
	movq	%rdi, 40(%rsp)
	movq	%r14, %r9
	movq	%rsi, %r8
	movq	%rax, 32(%rsp)
	movq	%r15, %rcx
	call	hrcdx_build
	movq	%rax, %rdi
	testq	%rax, %rax
	je	.Lhrdbfw_2317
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
	jne	.Lhrdbfw_2317
	movq	64(%rsi), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2276
	movq	$0, 64(%rsi)
	call CloseHandle
.Lhrdbfw_2276:
	movq	32(%rsi), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2277
	call	hrdbfw_release.isra.0
.Lhrdbfw_2277:
	movq	40(%rsi), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbfw_2278
	call	hrdbfw_release.isra.0
.Lhrdbfw_2278:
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
	jmp	.Lhrdbfw_2268
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2320:
	movl	$32768, %r8d
	xorl	%edx, %edx
	movq	%r12, %rcx
	movl	$8, %ebx
	call VirtualFree
	jmp	.Lhrdbfw_2268
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2281:
	movq	$1, 80(%rsp)
	leaq	1(%rax), %rdx
	salq	$10, %rdx
	jmp	.Lhrdbfw_2280
.Lhrdbfw_2317:
	movq	%r15, %rcx
	call	hrdbfw_release.isra.0
	movq	%r13, %rcx
	call	hrdbfw_release.isra.0
	jmp	.Lhrdbfw_2316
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
	je	.Lhrdbfw_2322
	leaq	33136(%rsi,%rax), %rcx
	movq	%rbx, %rdx
	call	hrntx_file_rebuild
	testl	%eax, %eax
	jne	.Lhrdbfw_2333
	movl	hrdbf_wa_cur(%rip), %r10d
	movl	33160(%rbx), %ecx
	imulq	$33848, %r10, %rax
	addq	%rsi, %rax
	movq	%rcx, 33216(%rax)
	movq	24(%rax), %r8
	testq	%rcx, %rcx
	je	.Lhrdbfw_2325
	movq	33152(%rbx), %r9
	xorl	%eax, %eax
	jmp	.Lhrdbfw_2327
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2326:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbfw_2325
.Lhrdbfw_2327:
	movl	(%r9,%rax,8), %edx
	cmpq	%r8, %rdx
	jne	.Lhrdbfw_2326
	imulq	$33848, %r10, %r10
	movq	%rax, 33216(%rsi,%r10)
.Lhrdbfw_2325:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2322:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
.Lhrdbfw_2333:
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
	leaq	(%rbx,%rax), %rdx
	leaq	33136(%rbx,%rax), %rcx
	movl	33208(%rdx), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbfw_2335
	cmpq	$0, 33168(%rdx)
	je	.Lhrdbfw_2335
	cmpq	$0, 33184(%rdx)
	jne	.Lhrdbfw_2339
.Lhrdbfw_2335:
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
	jne	.Lhrdbfw_2340
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2339:
	leaq	33504(%rbx,%rax), %rdx
	call	hrntx_file_flush.part.0
	testl	%eax, %eax
	jne	.Lhrdbfw_2336
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	leaq	33136(%rbx,%rax), %rcx
	jmp	.Lhrdbfw_2335
.Lhrdbfw_2336:
	leaq	.Lhrdbfw_C94(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2340:
	leaq	.Lhrdbfw_C95(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_close_all
hrdbfw_app_close_all:
	pushq	%rbx
	xorl	%ebx, %ebx
	subq	$32, %rsp
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2342:
	movl	%ebx, hrdbf_wa_cur(%rip)
	addl	$1, %ebx
	call	hrdbfw_app_close
	cmpl	$8, %ebx
	jne	.Lhrdbfw_2342
	movl	$0, hrdbf_wa_cur(%rip)
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4
	.globl	hrdbf_app_close_all
hrdbf_app_close_all:
	push %rbp
	mov %rsp, %rbp
	sub $32, %rsp
	call hrdbfw_app_close_all
	leave
	ret

	.p2align 4
	.globl	hrdbfw_app_alias_stage
hrdbfw_app_alias_stage:
	cmpq	$63, %rdx
	ja	.Lhrdbfw_2346
	movq	%rcx, %r8
	xorl	%eax, %eax
	leaq	hrdbf_app_stage(%rip), %r9
	movq	%rdx, %rcx
	testq	%rdx, %rdx
	je	.Lhrdbfw_2348
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2347:
	movzbl	(%r8,%rax), %edx
	movb	%dl, (%r9,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbfw_2347
.Lhrdbfw_2348:
	movq	%rcx, hrdbf_app_stage_len(%rip)
	movl	$1, hrdbf_app_stage_set(%rip)
	ret
	.p2align 4
	.globl	hrdbf_app_alias_stage
hrdbf_app_alias_stage:
	push %rbp
	mov %rsp, %rbp
	sub $32, %rsp
	mov %rsi, %rdx
	mov %rdi, %rcx
	call hrdbfw_app_alias_stage
	leave
	ret

.Lhrdbfw_2346:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C89(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_open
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
	jne	.Lhrdbfw_2359
	leaq	hrdbf_wa_tab+40(%rip), %rdx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2361:
	cmpb	$0, (%rdx)
	je	.Lhrdbfw_2360
	addl	$1, %eax
	addq	$33848, %rdx
	cmpl	$8, %eax
	jne	.Lhrdbfw_2361
	leaq	.Lhrdbfw_C97(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2359:
	leaq	-1(%rcx), %rax
	cmpq	$7, %rax
	ja	.Lhrdbfw_2368
	subl	$1, %ecx
	movl	%ecx, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2360:
	movl	%eax, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	ret
.Lhrdbfw_2368:
	leaq	.Lhrdbfw_C96(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_app_alias_area
hrdbf_app_alias_area:
	pushq	%rbx
	movq	%rdx, %r11
	movq	%rcx, %rbx
	xorl	%r10d, %r10d
	leaq	hrdbf_wa_tab(%rip), %rcx
	jmp	.Lhrdbfw_2375
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2370:
	addl	$1, %r10d
	addq	$33848, %rcx
	cmpl	$8, %r10d
	je	.Lhrdbfw_2383
.Lhrdbfw_2375:
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_2370
	cmpq	%r11, 33840(%rcx)
	jne	.Lhrdbfw_2370
	testq	%r11, %r11
	je	.Lhrdbfw_2371
	xorl	%edx, %edx
	jmp	.Lhrdbfw_2374
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2384:
	addq	$1, %rdx
	cmpq	%rdx, %r11
	je	.Lhrdbfw_2371
.Lhrdbfw_2374:
	movzbl	(%rbx,%rdx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	cmpb	%al, 33772(%rdx,%rcx)
	je	.Lhrdbfw_2384
	cmpq	%r11, %rdx
	jne	.Lhrdbfw_2370
.Lhrdbfw_2371:
	leal	1(%r10), %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2383:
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
	je	.Lhrdbfw_2388
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	addq	$40, %rsp
	ret
.Lhrdbfw_2388:
	leaq	.Lhrdbfw_C98(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_app_alias_enter
hrdbf_app_alias_enter:
	subq	$40, %rsp
	call	hrdbf_app_alias_area
	testq	%rax, %rax
	je	.Lhrdbfw_2389
	movl	hrdbf_wa_cur(%rip), %edx
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	leaq	1(%rdx), %rax
.Lhrdbfw_2389:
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
	pushq	%r12
	movq	%rdx, %rax
	movq	%rcx, %r12
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %edx
	testq	%rax, %rax
	jne	.Lhrdbfw_2398
	movl	%edx, %eax
	leaq	hrdbf_wa_tab(%rip), %rdx
	leaq	.Lhrdbfw_C99(%rip), %rcx
	imulq	$33848, %rax, %rax
	addq	%rdx, %rax
	xorl	%edx, %edx
	cmpb	$0, 40(%rax)
	jne	.Lhrdbfw_2405
.Lhrdbfw_2400:
	call	*%r8
	testq	%rax, %rax
	je	.Lhrdbfw_2406
	movq	%rax, 8(%r12)
	movq	%r12, %rax
	movq	$4, (%r12)
	addq	$32, %rsp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2398:
	subq	$1, %rax
	xorl	%edx, %edx
	leaq	.Lhrdbfw_C99(%rip), %rcx
	cmpq	$7, %rax
	ja	.Lhrdbfw_2400
	imulq	$33848, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	leaq	.Lhrdbfw_C99(%rip), %rcx
	addq	%rdx, %rax
	xorl	%edx, %edx
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2400
.Lhrdbfw_2405:
	movq	33840(%rax), %rdx
	leaq	33772(%rax), %rcx
	jmp	.Lhrdbfw_2400
.Lhrdbfw_2406:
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
	je	.Lhrdbfw_2413
	cmpq	$0, 33136(%r10)
	movl	$0, 33224(%r10)
	je	.Lhrdbfw_2409
	movl	33228(%r10), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_2410
.Lhrdbfw_2409:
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
.Lhrdbfw_2410:
	movq	$0, 33216(%r10)
	call	hrdbf_app_order_sync
	movl	33160(%r10), %eax
	testl	%eax, %eax
	sete	38(%r10)
	addq	$40, %rsp
	ret
.Lhrdbfw_2413:
	leaq	.Lhrdbfw_C2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_bottom
hrdbfw_app_bottom:
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %edx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33848, %rdx, %r10
	addq	%rax, %r10
	cmpb	$0, 40(%r10)
	je	.Lhrdbfw_2422
	cmpq	$0, 33136(%r10)
	movl	$0, 33224(%r10)
	je	.Lhrdbfw_2416
	movl	33228(%r10), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbfw_2416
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
.Lhrdbfw_2416:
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
.Lhrdbfw_2422:
	leaq	.Lhrdbfw_C2(%rip), %rcx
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
	je	.Lhrdbfw_2435
	cmpq	$0, 33136(%rax)
	movl	$0, 33224(%rax)
	je	.Lhrdbfw_2425
	movl	33228(%rax), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbfw_2425
	testq	%rdx, %rdx
	je	.Lhrdbfw_2423
	movb	$0, 38(%rax)
	jle	.Lhrdbfw_2428
	movl	33160(%rax), %ecx
	movq	33216(%rax), %r8
	movq	%rcx, %r9
	subq	33216(%rax), %r9
	addq	%rdx, %r8
	cmpq	%rdx, %r9
	cmovnb	%r8, %rcx
	movq	%rcx, 33216(%rax)
.Lhrdbfw_2430:
	jmp	hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2423:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2425:
	imulq	$33848, %r8, %r8
	addq	%r8, %rcx
	jmp	hrdbf_skip
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2428:
	movq	%rdx, %r8
	movq	33216(%rax), %rcx
	negq	%r8
	cmpq	%r8, %rcx
	jnb	.Lhrdbfw_2431
	movq	$0, 33216(%rax)
	movb	$1, 38(%rax)
	jmp	.Lhrdbfw_2430
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2431:
	addq	%rdx, %rcx
	movq	%rcx, 33216(%rax)
	jmp	.Lhrdbfw_2430
.Lhrdbfw_2435:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C2(%rip), %rcx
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
	je	.Lhrdbfw_2495
	leaq	-1(%rdx), %rax
	movq	%rdx, %rbx
	cmpq	$254, %rax
	ja	.Lhrdbfw_2496
	movq	%rcx, %r8
	xorl	%eax, %eax
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_2438
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2440:
	cmpq	%rbx, %rax
	je	.Lhrdbfw_2497
.Lhrdbfw_2438:
	movzbl	(%r8,%rax), %edx
	testb	%dl, %dl
	je	.Lhrdbfw_2498
	movb	%dl, 32(%rsp,%rax)
	leaq	32(%rsp), %rsi
	addq	$1, %rax
	cmpb	$47, %dl
	je	.Lhrdbfw_2471
	cmpb	$92, %dl
	jne	.Lhrdbfw_2440
.Lhrdbfw_2471:
	movq	%rax, %rcx
	cmpq	%rbx, %rax
	jne	.Lhrdbfw_2438
.Lhrdbfw_2497:
	movq	%rbx, %rax
	xorl	%edx, %edx
	cmpq	%rbx, %rcx
	jnb	.Lhrdbfw_2442
	movl	$1, %r9d
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2444:
	cmpb	$46, (%r8,%rcx)
	cmove	%rcx, %rax
	cmove	%r9d, %edx
	addq	$1, %rcx
	cmpq	%rcx, %rbx
	jne	.Lhrdbfw_2444
.Lhrdbfw_2442:
	imulq	$33848, %r10, %rbp
	addq	%rdi, %rbp
	movl	33232(%rbp), %r12d
	testl	%r12d, %r12d
	jne	.Lhrdbfw_2499
.Lhrdbfw_2445:
	imulq	$33848, %r10, %rax
	addq	%rdi, %rax
	movl	33768(%rax), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbfw_2500
	cmpq	$0, 33136(%rax)
	jne	.Lhrdbfw_2501
	testl	%edx, %edx
	je	.Lhrdbfw_2502
.Lhrdbfw_2455:
	imulq	$33848, %r10, %r10
	movb	$0, 32(%rsp,%rbx)
	leaq	33136(%rdi,%r10), %r13
	leaq	(%rdi,%r10), %rbp
	movq	%r13, %rcx
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_2457
	movl	%r12d, %r9d
	movq	%rbp, %r8
	movq	%rsi, %rdx
	movq	%r13, %rcx
	call	hrntx_file_open.part.0
	testl	%eax, %eax
	jne	.Lhrdbfw_2457
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$33848, %r8, %rdx
	addq	%rdi, %rdx
	movl	33232(%rdx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2503
	movb	$0, 33504(%rdx)
.Lhrdbfw_2463:
	imulq	$33848, %r8, %r8
	movl	$1, 33228(%rdi,%r8)
	call	hrdbfw_app_top
.Lhrdbfw_2492:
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
.Lhrdbfw_2499:
	cmpq	%rax, 33496(%rbp)
	jne	.Lhrdbfw_2445
	testq	%rax, %rax
	je	.Lhrdbfw_2446
	movl	$1, %r9d
	xorl	%r11d, %r11d
	xorl	%r15d, %r15d
	jmp	.Lhrdbfw_2449
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2505:
	leal	-97(%rcx), %r14d
	leal	-32(%rcx), %r13d
	cmpb	$26, %r14b
	cmovb	%r13d, %ecx
.Lhrdbfw_2447:
	cmpb	%cl, 33236(%rbp,%r11)
	cmovne	%r15d, %r9d
	addq	$1, %r11
	cmpq	%rax, %r11
	je	.Lhrdbfw_2504
.Lhrdbfw_2449:
	movzbl	(%r8,%r11), %ecx
	cmpb	$92, %cl
	jne	.Lhrdbfw_2505
	movl	$47, %ecx
	jmp	.Lhrdbfw_2447
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2503:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2462:
	movzbl	(%rsi,%rax), %ecx
	movb	%cl, 33504(%rdx,%rax)
	movq	%rax, %rcx
	addq	$1, %rax
	cmpq	%rcx, %rbx
	jne	.Lhrdbfw_2462
	jmp	.Lhrdbfw_2463
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2502:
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
	jmp	.Lhrdbfw_2455
.Lhrdbfw_2504:
	testl	%r9d, %r9d
	je	.Lhrdbfw_2445
.Lhrdbfw_2446:
	imulq	$33848, %r10, %rcx
	addq	%rdi, %rcx
	movl	33764(%rcx), %eax
	cmpl	$1, %eax
	je	.Lhrdbfw_2506
	cmpl	$2, %eax
	je	.Lhrdbfw_2507
	cmpl	$3, %eax
	je	.Lhrdbfw_2508
	cmpl	$4, %eax
	jne	.Lhrdbfw_2445
	leaq	.Lhrdbfw_C107(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2506:
	movl	$1, 33228(%rcx)
	call	hrdbfw_app_top
	jmp	.Lhrdbfw_2492
.Lhrdbfw_2498:
	leaq	.Lhrdbfw_C104(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2496:
	leaq	.Lhrdbfw_C103(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2508:
	leaq	.Lhrdbfw_C106(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2507:
	leaq	.Lhrdbfw_C105(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2495:
	leaq	.Lhrdbfw_C2(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2501:
	leaq	.Lhrdbfw_C109(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2500:
	leaq	.Lhrdbfw_C108(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2457:
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$33848, %rdx, %rdx
	cmpl	$0, 33232(%rdi,%rdx)
	je	.Lhrdbfw_2472
	leaq	.Lhrdbfw_C101(%rip), %rcx
	cmpl	$3, %eax
	je	.Lhrdbfw_2459
.Lhrdbfw_2472:
	leaq	.Lhrdbfw_C102(%rip), %rcx
.Lhrdbfw_2459:
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_order_clear
hrdbfw_app_order_clear:
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rip), %rbx
	subq	$32, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	leaq	(%rbx,%rax), %rdx
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_2515
	movl	33208(%rdx), %r8d
	leaq	33136(%rbx,%rax), %rcx
	testl	%r8d, %r8d
	je	.Lhrdbfw_2511
	cmpq	$0, 33168(%rdx)
	je	.Lhrdbfw_2511
	cmpq	$0, 33184(%rdx)
	jne	.Lhrdbfw_2516
.Lhrdbfw_2511:
	call	hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbfw_2517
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
.Lhrdbfw_2516:
	leaq	33504(%rbx,%rax), %rdx
	call	hrntx_file_flush.part.0
	testl	%eax, %eax
	jne	.Lhrdbfw_2512
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	leaq	33136(%rbx,%rax), %rcx
	jmp	.Lhrdbfw_2511
.Lhrdbfw_2512:
	leaq	.Lhrdbfw_C94(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2515:
	leaq	.Lhrdbfw_C2(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2517:
	leaq	.Lhrdbfw_C87(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbf_app_set_found
hrdbf_app_set_found:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2523
	xorl	%edx, %edx
	testq	%rcx, %rcx
	setne	%dl
	movl	%edx, 33224(%rax)
	ret
.Lhrdbfw_2523:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_found
hrdbfw_app_found:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2529
	movl	33224(%rax), %eax
	ret
.Lhrdbfw_2529:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C2(%rip), %rcx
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
	je	.Lhrdbfw_2537
	cmpq	$0, 33136(%rbx)
	je	.Lhrdbfw_2532
	movl	33228(%rbx), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbfw_2532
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
	jne	.Lhrdbfw_2534
	movl	33160(%rbx), %eax
	testl	%eax, %eax
	sete	%dl
.Lhrdbfw_2534:
	imulq	$33848, %rsi, %rax
	movb	%dl, 38(%rdi,%rax)
	movslq	60(%rsp), %rax
	addq	$64, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
.Lhrdbfw_2532:
	leaq	.Lhrdbfw_C110(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2537:
	leaq	.Lhrdbfw_C2(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C111:

.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,115,101,101,107,32,101,120,112,101,99,116,115,32,97,32,99,104,97,114,97,99,116,101,114,32,107,101,121,32,118,97,108,117,101,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_seek_dyn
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
	je	.Lhrdbfw_2578
	cmpq	$0, 33136(%r10)
	je	.Lhrdbfw_2540
	movl	33228(%r10), %ebx
	testl	%ebx, %ebx
	je	.Lhrdbfw_2540
	movq	%rcx, %rdi
	movq	%rdx, %rcx
	movq	%r8, %rbx
	movzbl	%dil, %eax
	leal	-2(%rax), %edx
	andl	$-3, %edx
	je	.Lhrdbfw_2579
	testl	%eax, %eax
	je	.Lhrdbfw_2555
	cmpl	$9, %eax
	je	.Lhrdbfw_2555
	cmpl	$5, %eax
	je	.Lhrdbfw_2580
	cmpl	$12, %eax
	je	.Lhrdbfw_2581
	movl	33160(%r10), %eax
	movl	$0, 33224(%r10)
	movq	%rax, 33216(%r10)
	call	hrdbf_app_order_sync
	movl	33232(%r10), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	je	.Lhrdbfw_2582
.Lhrdbfw_2558:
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
.Lhrdbfw_2579:
	testq	%rcx, %rcx
	je	.Lhrdbfw_2583
	movq	-8(%rcx), %rdx
	addq	$344, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%r12
	jmp	hrdbfw_app_seek
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2581:
	movl	%edi, %eax
	pxor	%xmm0, %xmm0
	movzbl	%ah, %edx
	cvtsi2sdq	%rcx, %xmm0
	leal	-1(%rdx), %eax
	testl	%edx, %edx
	je	.Lhrdbfw_2553
	movsd	.Lhrdbfw_C0(%rip), %xmm1
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2554:
	divsd	%xmm1, %xmm0
	subl	$1, %eax
	jnb	.Lhrdbfw_2554
.Lhrdbfw_2553:
	comisd	.Lhrdbfw_C112(%rip), %xmm0
	movabs	$9223372036854775807, %rcx
	ja	.Lhrdbfw_2555
.Lhrdbfw_2577:
	movsd	.Lhrdbfw_C113(%rip), %xmm1
	addq	$1, %rcx
	comisd	%xmm0, %xmm1
	jbe	.Lhrdbfw_2584
.Lhrdbfw_2555:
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
.Lhrdbfw_2582:
	movl	33160(%r10), %eax
	testl	%eax, %eax
	sete	%al
	jmp	.Lhrdbfw_2558
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2580:
	testq	%rdi, %rdi
	js	.Lhrdbfw_2585
.Lhrdbfw_2548:
	movq	%rcx, %xmm0
	comisd	.Lhrdbfw_C112(%rip), %xmm0
	movabs	$9223372036854775807, %rcx
	ja	.Lhrdbfw_2555
	jmp	.Lhrdbfw_2577
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2584:
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbfw_2586
	addsd	.Lhrdbfw_C114(%rip), %xmm0
	cvttsd2siq	%xmm0, %rcx
	jmp	.Lhrdbfw_2555
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2585:
	movq	(%rcx), %rcx
	jmp	.Lhrdbfw_2548
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2586:
	subsd	.Lhrdbfw_C114(%rip), %xmm0
	cvttsd2siq	%xmm0, %rcx
	jmp	.Lhrdbfw_2555
.Lhrdbfw_2540:
	leaq	.Lhrdbfw_C110(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2578:
	leaq	.Lhrdbfw_C2(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2583:
	leaq	.Lhrdbfw_C111(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_recno
hrdbfw_app_recno:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2592
	movq	24(%rax), %rax
	ret
.Lhrdbfw_2592:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_lastrec
hrdbfw_app_lastrec:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2598
	movl	16(%rax), %eax
	ret
.Lhrdbfw_2598:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_fcount
hrdbfw_app_fcount:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2604
	movzwl	36(%rax), %eax
	ret
.Lhrdbfw_2604:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_goto
hrdbfw_app_goto:
	movq	%rcx, %r8
	movl	hrdbf_wa_cur(%rip), %ecx
	leaq	hrdbf_wa_tab(%rip), %rax
	imulq	$33848, %rcx, %rdx
	addq	%rax, %rdx
	cmpb	$0, 40(%rdx)
	je	.Lhrdbfw_2614
	movl	$0, 33224(%rdx)
	testq	%r8, %r8
	jle	.Lhrdbfw_2607
	movl	16(%rdx), %r9d
	cmpq	%r8, %r9
	jnb	.Lhrdbfw_2608
.Lhrdbfw_2607:
	imulq	$33848, %rcx, %rdx
	movl	$257, %r9d
	addq	%rax, %rdx
	movl	16(%rdx), %r8d
	movw	%r9w, 38(%rdx)
	addq	$1, %r8
	movq	%r8, 24(%rdx)
.Lhrdbfw_2609:
	imulq	$33848, %rcx, %rcx
	addq	%rcx, %rax
	cmpq	$0, 33136(%rax)
	je	.Lhrdbfw_2605
	movl	33228(%rax), %edx
	testl	%edx, %edx
	jne	.Lhrdbfw_2615
.Lhrdbfw_2605:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2608:
	movq	%r8, 24(%rdx)
	xorl	%r8d, %r8d
	movw	%r8w, 38(%rdx)
	jmp	.Lhrdbfw_2609
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2615:
	movq	24(%rax), %rcx
	jmp	hrdbf_app_cursor_replant
.Lhrdbfw_2614:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C2(%rip), %rcx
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
	je	.Lhrdbfw_2626
	testq	%rcx, %rcx
	jle	.Lhrdbfw_2618
	cmpq	$0, 33136(%rax)
	je	.Lhrdbfw_2627
	cmpq	$1, %rcx
	jne	.Lhrdbfw_2618
	movl	$1, 33228(%rax)
	movq	24(%rax), %rcx
	addq	$40, %rsp
	jmp	hrdbf_app_cursor_replant
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2627:
	movl	33764(%rax), %eax
	cmpl	$2, %eax
	je	.Lhrdbfw_2628
	cmpl	$3, %eax
	je	.Lhrdbfw_2629
	cmpl	$4, %eax
	je	.Lhrdbfw_2630
.Lhrdbfw_2618:
	imulq	$33848, %rdx, %rdx
	movl	$0, 33228(%r8,%rdx)
	addq	$40, %rsp
	ret
.Lhrdbfw_2626:
	leaq	.Lhrdbfw_C2(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2630:
	leaq	.Lhrdbfw_C107(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2629:
	leaq	.Lhrdbfw_C106(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2628:
	leaq	.Lhrdbfw_C105(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_bof
hrdbfw_app_bof:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2636
	movzbl	38(%rax), %eax
	ret
.Lhrdbfw_2636:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_eof
hrdbfw_app_eof:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2642
	movzbl	39(%rax), %eax
	ret
.Lhrdbfw_2642:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_deleted
hrdbfw_app_deleted:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rdx
	leaq	hrdbf_wa_tab(%rip), %rax
	addq	%rdx, %rax
	cmpb	$0, 40(%rax)
	je	.Lhrdbfw_2650
	movq	24(%rax), %rdx
	movl	16(%rax), %ecx
	xorl	%r8d, %r8d
	cmpq	%rcx, %rdx
	ja	.Lhrdbfw_2643
	movzwl	34(%rax), %ecx
	subq	$1, %rdx
	xorl	%r8d, %r8d
	imulq	%rcx, %rdx
	movzwl	32(%rax), %ecx
	addq	(%rax), %rdx
	cmpb	$42, (%rdx,%rcx)
	sete	%r8b
.Lhrdbfw_2643:
	movq	%r8, %rax
	ret
.Lhrdbfw_2650:
	subq	$40, %rsp
	leaq	.Lhrdbfw_C2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_get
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
	je	.Lhrdbfw_2654
	movzwl	36(%rcx), %esi
	testl	%esi, %esi
	je	.Lhrdbfw_2656
	movq	%r9, %rdi
	leaq	42(%rdx,%rax), %r10
	xorl	%ebx, %ebx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2666:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2657:
	cmpb	$0, (%r10,%rax)
	je	.Lhrdbfw_2658
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbfw_2657
.Lhrdbfw_2658:
	cmpq	%r8, %rax
	je	.Lhrdbfw_2677
.Lhrdbfw_2660:
	addl	$1, %ebx
	addq	$16, %r10
	cmpl	%esi, %ebx
	jne	.Lhrdbfw_2666
.Lhrdbfw_2656:
	movq	%r8, %rdx
	movq	%r12, %rcx
	call	hrdbfw_app_field_missing
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2677:
	testq	%r8, %r8
	je	.Lhrdbfw_2661
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_2665
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2678:
	addq	$1, %rcx
	cmpq	%rcx, %r8
	je	.Lhrdbfw_2661
.Lhrdbfw_2665:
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
	je	.Lhrdbfw_2678
	cmpq	%rcx, %r8
	jne	.Lhrdbfw_2660
.Lhrdbfw_2661:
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
.Lhrdbfw_2654:
	leaq	.Lhrdbfw_C2(%rip), %rcx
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
	pushq	%rsi
	leaq	hrdbf_wa_tab(%rip), %rsi
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$33848, %rdi, %rbp
	leaq	(%rsi,%rbp), %r12
	cmpb	$0, 40(%r12)
	je	.Lhrdbfw_2744
	movl	32960(%r12), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2745
	movq	%rcx, %rbx
	testq	%rcx, %rcx
	jle	.Lhrdbfw_2682
	movzwl	36(%r12), %eax
	cmpq	%rcx, %rax
	jl	.Lhrdbfw_2682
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
	je	.Lhrdbfw_2684
	ja	.Lhrdbfw_2685
	cmpb	$67, %bpl
	je	.Lhrdbfw_2686
	cmpb	$68, %bpl
	jne	.Lhrdbfw_2688
	cmpl	$11, %r13d
	je	.Lhrdbfw_2746
	cmpl	$1, %r13d
	jne	.Lhrdbfw_2688
	leaq	2(%r11), %rax
	imulq	$33848, %rdi, %r11
	salq	$4, %rax
	addq	%r11, %rax
	addq	%rsi, %rax
	movzbl	22(%rax), %r8d
	movzwl	24(%rax), %edx
	testl	%r8d, %r8d
	je	.Lhrdbfw_2697
	leaq	(%rcx,%rdx), %rax
	leaq	1(%rcx,%rdx), %rdx
	leal	-1(%r8), %ecx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2708:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_2708
.Lhrdbfw_2693:
	imulq	$33848, %rdi, %rdi
	movq	24(%rsi,%rdi), %r9
.Lhrdbfw_2697:
	movq	%r9, %rdx
	movq	%r12, %rcx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	jne	.Lhrdbfw_2747
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$33848, %rax, %rax
	addq	%rsi, %rax
	cmpq	$0, 33136(%rax)
	je	.Lhrdbfw_2679
	movzwl	33166(%rax), %eax
	addq	$1, %rax
	cmpq	%rbx, %rax
	je	.Lhrdbfw_2748
.Lhrdbfw_2679:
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
.Lhrdbfw_2685:
	cmpb	$78, %bpl
	jne	.Lhrdbfw_2688
	cmpl	$12, %r13d
	je	.Lhrdbfw_2749
	testl	%r13d, %r13d
	je	.Lhrdbfw_2717
	cmpl	$9, %r13d
	je	.Lhrdbfw_2717
	cmpl	$5, %r13d
	je	.Lhrdbfw_2750
	cmpl	$1, %r13d
	jne	.Lhrdbfw_2688
	imulq	$33848, %rdi, %rdx
	leaq	2(%r11), %rax
	salq	$4, %rax
	addq	%rdx, %rax
	addq	%rsi, %rax
	movzbl	22(%rax), %r8d
	movzwl	24(%rax), %edx
	testl	%r8d, %r8d
	je	.Lhrdbfw_2697
	leaq	(%rcx,%rdx), %rax
	leaq	1(%rcx,%rdx), %rdx
	leal	-1(%r8), %ecx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2706:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbfw_2706
	jmp	.Lhrdbfw_2693
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2686:
	leal	-2(%r13), %edx
	andl	$-3, %edx
	je	.Lhrdbfw_2751
	cmpl	$1, %r13d
	jne	.Lhrdbfw_2688
	movzbl	22(%rax), %r8d
	movzwl	24(%rax), %edx
	testl	%r8d, %r8d
	je	.Lhrdbfw_2697
	leaq	(%rcx,%rdx), %rax
	leaq	1(%rcx,%rdx), %rdx
	leal	-1(%r8), %ecx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2698:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_2698
	jmp	.Lhrdbfw_2693
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2684:
	cmpl	$3, %r13d
	je	.Lhrdbfw_2752
	cmpl	$1, %r13d
	jne	.Lhrdbfw_2688
	movzbl	22(%rax), %r8d
	movzwl	24(%rax), %edx
	testl	%r8d, %r8d
	je	.Lhrdbfw_2697
	leaq	(%rcx,%rdx), %rax
	leaq	1(%rcx,%rdx), %rdx
	leal	-1(%r8), %ecx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2711:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbfw_2711
	jmp	.Lhrdbfw_2693
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2749:
	movzbl	%dh, %eax
	movq	%r10, %rdx
	movl	%eax, %r9d
	call	hrdbf_write_number_scaled.part.0
.Lhrdbfw_2700:
	cmpl	$3, %eax
	je	.Lhrdbfw_2688
	testl	%eax, %eax
	je	.Lhrdbfw_2693
	leaq	.Lhrdbfw_C118(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2752:
	cmpq	$1, %r8
	movzwl	24(%rax), %eax
	sbbl	%edx, %edx
	andl	$-14, %edx
	addl	$84, %edx
	movb	%dl, (%rcx,%rax)
	movq	24(%r12), %r9
	jmp	.Lhrdbfw_2697
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2751:
	movzwl	24(%rax), %edx
	addq	%rdx, %rcx
	movzbl	22(%rax), %edx
	cmpq	%rdx, -8(%r8)
	movq	%rdx, %rax
	cmovbe	-8(%r8), %rax
	testq	%rax, %rax
	je	.Lhrdbfw_2691
	movq	%rcx, %r9
	leaq	(%r8,%rax), %r10
	subq	%r8, %r9
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2692:
	movzbl	(%r8), %edx
	movb	%dl, (%r9,%r8)
	addq	$1, %r8
	cmpq	%r8, %r10
	jne	.Lhrdbfw_2692
	imulq	$33848, %rdi, %r8
	leaq	2(%r11), %rdx
	salq	$4, %rdx
	addq	%r8, %rdx
	movzbl	22(%rsi,%rdx), %edx
.Lhrdbfw_2691:
	cmpq	%rdx, %rax
	jnb	.Lhrdbfw_2693
	imulq	$33848, %rdi, %r8
	leaq	2(%r11), %rdx
	salq	$4, %rdx
	addq	%r8, %rdx
	addq	%rsi, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2694:
	movb	$32, (%rcx,%rax)
	movzbl	22(%rdx), %r8d
	addq	$1, %rax
	cmpq	%r8, %rax
	jb	.Lhrdbfw_2694
	jmp	.Lhrdbfw_2693
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2746:
	movq	%r10, %rdx
	call	hrdbf_write_date
	jmp	.Lhrdbfw_2700
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2748:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	jmp	hrdbf_app_rebuild_index
.Lhrdbfw_2688:
	leaq	.Lhrdbfw_C117(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2717:
	xorl	%r9d, %r9d
	movq	%r10, %rdx
	call	hrdbf_write_number_scaled.part.0
	jmp	.Lhrdbfw_2700
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2750:
	testq	%rdx, %rdx
	jns	.Lhrdbfw_2704
	movq	(%r8), %r8
.Lhrdbfw_2704:
	movq	%r8, %xmm2
	movq	%r10, %rdx
	call	hrdbf_write_number_double.part.0
	jmp	.Lhrdbfw_2700
.Lhrdbfw_2682:
	leaq	.Lhrdbfw_C116(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2744:
	leaq	.Lhrdbfw_C2(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2745:
	leaq	.Lhrdbfw_C115(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2747:
	leaq	.Lhrdbfw_C119(%rip), %rcx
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
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$33848, %rcx, %rax
	leaq	hrdbf_wa_tab(%rip), %rcx
	addq	%rax, %rcx
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_2761
	movl	32960(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2762
	movq	24(%rcx), %rax
	movl	16(%rcx), %edx
	cmpq	%rdx, %rax
	jbe	.Lhrdbfw_2763
.Lhrdbfw_2753:
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2763:
	movzwl	34(%rcx), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rcx), %edx
	addq	32944(%rcx), %rax
	movb	$42, (%rax,%rdx)
	movq	24(%rcx), %rdx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	je	.Lhrdbfw_2753
	leaq	.Lhrdbfw_C121(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2762:
	leaq	.Lhrdbfw_C120(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2761:
	leaq	.Lhrdbfw_C2(%rip), %rcx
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
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$33848, %rcx, %rax
	leaq	hrdbf_wa_tab(%rip), %rcx
	addq	%rax, %rcx
	cmpb	$0, 40(%rcx)
	je	.Lhrdbfw_2772
	movl	32960(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2773
	movq	24(%rcx), %rax
	movl	16(%rcx), %edx
	cmpq	%rdx, %rax
	jbe	.Lhrdbfw_2774
.Lhrdbfw_2764:
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2774:
	movzwl	34(%rcx), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rcx), %edx
	addq	32944(%rcx), %rax
	movb	$32, (%rax,%rdx)
	movq	24(%rcx), %rdx
	call	hrdbf_file_write_record
	testl	%eax, %eax
	je	.Lhrdbfw_2764
	leaq	.Lhrdbfw_C122(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2773:
	leaq	.Lhrdbfw_C120(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2772:
	leaq	.Lhrdbfw_C2(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4
	.globl	hrdbfw_app_commit
hrdbfw_app_commit:
	ret
	.p2align 4
	.globl	hrdbfw_app_set_name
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
	je	.Lhrdbfw_2800
	movl	32960(%rdx), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbfw_2778
	movzwl	36(%rdx), %ebx
	testl	%ebx, %ebx
	je	.Lhrdbfw_2780
	movq	%r8, %r14
	movq	%r9, %rsi
	leaq	42(%rcx,%rax), %r10
	xorl	%r8d, %r8d
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2790:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2781:
	cmpb	$0, (%r10,%rax)
	je	.Lhrdbfw_2782
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbfw_2781
.Lhrdbfw_2782:
	cmpq	%rax, %r12
	je	.Lhrdbfw_2801
.Lhrdbfw_2784:
	addl	$1, %r8d
	addq	$16, %r10
	cmpl	%ebx, %r8d
	jne	.Lhrdbfw_2790
.Lhrdbfw_2780:
	movq	%r12, %rdx
	movq	%r13, %rcx
	call	hrdbfw_app_field_missing
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2801:
	testq	%r12, %r12
	je	.Lhrdbfw_2785
	xorl	%ecx, %ecx
	jmp	.Lhrdbfw_2789
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2802:
	addq	$1, %rcx
	cmpq	%rcx, %r12
	je	.Lhrdbfw_2785
.Lhrdbfw_2789:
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
	je	.Lhrdbfw_2802
	cmpq	%rcx, %r12
	jne	.Lhrdbfw_2784
.Lhrdbfw_2785:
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
.Lhrdbfw_2778:
	leaq	.Lhrdbfw_C115(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2800:
	leaq	.Lhrdbfw_C2(%rip), %rcx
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
	je	.Lhrdbfw_2809
	movl	32960(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbfw_2810
	cmpq	$0, 32968(%rcx)
	je	.Lhrdbfw_2807
	leaq	44(%rsp), %rdx
	call	hrdbf_file_append.part.0
	testl	%eax, %eax
	jne	.Lhrdbfw_2807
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
.Lhrdbfw_2807:
	leaq	.Lhrdbfw_C123(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2809:
	leaq	.Lhrdbfw_C2(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2810:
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
	jne	.Lhrdbfw_2814
	movq	56(%rsp), %rax
	leave
	ret
.Lhrdbfw_2814:
	leaq	.Lhrdbfw_C124(%rip), %rcx
	call	hrdbf_app_fail
	.section .rdata,"dr"
	.align 8
.Lhrdbfw_C125:

.byte 104,98,99,58,32,68,66,70,32,100,101,99,105,109,97,108,32,110,117,109,101,114,105,99,32,99,97,110,110,111,116,32,101,110,116,101,114,32,73,54,52,32,111,112,101,114,97,116,105,111,110,10,0
	.align 8
.Lhrdbfw_C126:

.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,99,97,110,110,111,116,32,101,110,116,101,114,32,73,54,52,32,111,112,101,114,97,116,105,111,110,10,0
	.text
	.p2align 4
	.globl	hrdbfw_app_integer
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
	jne	.Lhrdbfw_2816
	movzbl	%r11b, %eax
	cmpb	$12, %r11b
	je	.Lhrdbfw_2832
	testl	%eax, %eax
	je	.Lhrdbfw_2824
	cmpl	$9, %eax
	jne	.Lhrdbfw_2820
.Lhrdbfw_2824:
	movq	%r12, %rax
	movq	-8(%rbp), %r12
	leave
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2832:
	testl	$65280, %r11d
	je	.Lhrdbfw_2824
.Lhrdbfw_2819:
	leaq	.Lhrdbfw_C125(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2816:
	cmpl	$2, %eax
	je	.Lhrdbfw_2819
.Lhrdbfw_2820:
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
	jne	.Lhrdbfw_2836
	movslq	76(%rsp), %rax
	leave
	ret
.Lhrdbfw_2836:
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
	jne	.Lhrdbfw_2838
	cmpb	$11, %r8b
	je	.Lhrdbfw_2845
.Lhrdbfw_2838:
	leaq	32(%rsp), %rdx
	leaq	48(%rsp), %rcx
	movq	%r11, 32(%rsp)
	leaq	72(%rsp), %r8
	movq	%rbx, 40(%rsp)
	call	hrv_compare
	testl	%eax, %eax
	jne	.Lhrdbfw_2846
	movq	72(%rsp), %rax
	leaq	-24(%rbp), %rsp
	popq	%rbx
	popq	%rsi
	popq	%r12
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2845:
	leaq	48(%rsp), %r12
	movq	%r12, %rcx
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_2840
	movq	%r12, %rcx
	movq	%r11, 48(%rsp)
	movq	%rbx, 56(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_2840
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
.Lhrdbfw_2846:
	leaq	.Lhrdbfw_C127(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2840:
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
	jne	.Lhrdbfw_2848
	movq	-8(%rdx), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbfw_2859
	movabs	$4294977024, %rcx
	addq	%r11, %rdx
	jmp	.Lhrdbfw_2850
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2867:
	btq	%rax, %rcx
	jnc	.Lhrdbfw_2863
	addq	$1, %r11
	cmpq	%r11, %rdx
	je	.Lhrdbfw_2859
.Lhrdbfw_2850:
	movzbl	(%r11), %eax
	cmpb	$32, %al
	jbe	.Lhrdbfw_2867
.Lhrdbfw_2863:
	xorl	%eax, %eax
.Lhrdbfw_2847:
	movq	-8(%rbp), %rbx
	leave
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2848:
	cmpl	$8, %ebx
	je	.Lhrdbfw_2868
	cmpl	$5, %ebx
	je	.Lhrdbfw_2869
	cmpl	$7, %ebx
	je	.Lhrdbfw_2863
	movq	%rcx, 32(%rsp)
	leaq	32(%rsp), %rcx
	movq	%rdx, 40(%rsp)
	call	hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbfw_2855
	cmpl	$12, %ebx
	ja	.Lhrdbfw_2855
	movl	$1, %eax
	movl	%ebx, %ecx
	salq	%cl, %rax
	testl	$6665, %eax
	jne	.Lhrdbfw_2856
	testb	$2, %al
	jne	.Lhrdbfw_2859
.Lhrdbfw_2855:
	leaq	.Lhrdbfw_C129(%rip), %rcx
	call	hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2859:
	movq	-8(%rbp), %rbx
	movl	$1, %eax
	leave
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2868:
	movl	$1, %eax
	testq	%rdx, %rdx
	je	.Lhrdbfw_2847
	xorl	%eax, %eax
	cmpq	$0, -8(%rdx)
	sete	%al
	jmp	.Lhrdbfw_2847
	.p2align 4,,10
	.p2align 3
.Lhrdbfw_2869:
	testq	%rcx, %rcx
	js	.Lhrdbfw_2870
.Lhrdbfw_2854:
	xorl	%eax, %eax
	movq	%r11, %xmm0
	movl	$0, %edx
	ucomisd	.Lhrdbfw_C68(%rip), %xmm0
	setnp	%al
	cmovne	%rdx, %rax
	jmp	.Lhrdbfw_2847
.Lhrdbfw_2870:
	movq	(%rdx), %r11
	jmp	.Lhrdbfw_2854
.Lhrdbfw_2856:
	xorl	%eax, %eax
	testq	%r11, %r11
	sete	%al
	jmp	.Lhrdbfw_2847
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
	je	.Lhrdbfw_2876
	cmpl	$1, %eax
	je	.Lhrdbfw_2877
	testl	%eax, %eax
	jne	.Lhrdbfw_2878
	movdqu	64(%rsp), %xmm0
	movq	%r12, %rax
	movups	%xmm0, (%r12)
	movq	-8(%rbp), %r12
	leave
	ret
.Lhrdbfw_2876:
	leaq	.Lhrdbfw_C130(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2878:
	leaq	.Lhrdbfw_C132(%rip), %rcx
	call	hrdbf_app_fail
.Lhrdbfw_2877:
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
hrdbfw_local_CSWTCH.564:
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
.Lhrdbfw_C68:
	.long	0
	.long	0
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
