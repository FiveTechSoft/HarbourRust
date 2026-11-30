	.text
	.p2align 4
	.type	hrdbf_local_dset, @function
hrdbf_local_dset:
.Lhrdbf_entry_hrdbf_local_dset:
	leaq	32778(%rdi), %rax
	addq	$32937, %rdi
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
	leaq	32778(%rdi), %rax
	addq	$32937, %rdi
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
	leaq	32977(%rdi), %rax
	addq	$33136, %rdi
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
	leaq	32977(%rdi), %rax
	addq	$33136, %rdi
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
	.type	hrdbf_local_nxvisit, @function
hrdbf_local_nxvisit:
.Lhrdbf_entry_hrdbf_local_nxvisit:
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
	ja	.Lhrdbf_88
	movl	%esi, %ebx
	testl	%esi, %esi
	je	.Lhrdbf_88
	testl	$1023, %esi
	jne	.Lhrdbf_88
	movq	8(%rax), %rax
	movq	%rdi, %rbp
	movl	%esi, %edi
	subq	$1024, %rax
	cmpq	%rax, %rdi
	ja	.Lhrdbf_88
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
	jne	.Lhrdbf_88
	orl	%edx, %ecx
	leaq	(%r12,%rdi), %r14
	movb	%cl, (%rax)
	movzwl	(%r14), %r13d
	movzwl	32(%rbp), %eax
	cmpw	%r13w, %ax
	jb	.Lhrdbf_88
	testw	%r13w, %r13w
	jne	.Lhrdbf_112
	testl	%esi, %esi
	je	.Lhrdbf_112
	.p2align 4,,10
	.p2align 3
.Lhrdbf_88:
	movl	$1, %eax
.Lhrdbf_84:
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
.Lhrdbf_112:
	leal	4(%rax,%rax), %eax
	xorl	%r11d, %r11d
	leaq	4(%r14), %r15
	movl	%eax, 8(%rsp)
.Lhrdbf_93:
	movzwl	%r11w, %eax
	movzwl	2(%r14,%rax,2), %r8d
	movq	%r8, %rax
	cmpl	8(%rsp), %r8d
	jl	.Lhrdbf_88
	movzwl	34(%rbp), %edx
	addq	%rdx, %rax
	movq	%rdx, %rdi
	cmpq	$1024, %rax
	ja	.Lhrdbf_88
	testw	%r11w, %r11w
	je	.Lhrdbf_90
	leal	-1(%r11), %edx
	leaq	2(%r14), %rax
	movzwl	%dx, %edx
	leal	(%r8,%rdi), %r10d
	leaq	(%r15,%rdx,2), %r9
	.p2align 4,,10
	.p2align 3
.Lhrdbf_92:
	movzwl	(%rax), %edx
	leal	(%rdx,%rdi), %ecx
	cmpl	%ecx, %r8d
	jge	.Lhrdbf_91
	cmpl	%r10d, %edx
	jl	.Lhrdbf_88
.Lhrdbf_91:
	addq	$2, %rax
	cmpq	%r9, %rax
	jne	.Lhrdbf_92
.Lhrdbf_90:
	addl	$1, %r11d
	cmpw	%r13w, %r11w
	jbe	.Lhrdbf_93
	movzwl	2(%r14), %eax
	movl	(%r14,%rax), %r15d
	testl	%r15d, %r15d
	jne	.Lhrdbf_94
	movl	40(%rbp), %eax
	testl	%eax, %eax
	js	.Lhrdbf_128
	cmpl	%esi, %eax
	jne	.Lhrdbf_88
.Lhrdbf_94:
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
.Lhrdbf_108:
	movzwl	2(%r13), %ecx
	movl	(%r14,%rcx), %esi
	movq	%rcx, %r8
	testl	%esi, %esi
	setne	%al
	cmpb	23(%rsp), %al
	jne	.Lhrdbf_88
	testl	%r15d, %r15d
	jne	.Lhrdbf_96
.Lhrdbf_99:
	cmpq	%r13, 8(%rsp)
	je	.Lhrdbf_97
	movl	4(%r14,%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbf_101
	movq	8(%rbp), %rdx
	movl	16(%rdx), %edx
	cmpl	%eax, %edx
	jb	.Lhrdbf_101
	cmpl	36(%rbp), %edx
	jbe	.Lhrdbf_101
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
	jne	.Lhrdbf_101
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
	movzwl	56(%r8,%rdx), %r11d
	movzwl	32(%rdx), %r8d
	movzwl	34(%rdx), %edx
	addq	%r8, %r11
	movl	%r10d, %r8d
	imulq	%rsi, %rdx
	addq	%rdx, %r11
	testq	%r9, %r9
	je	.Lhrdbf_102
	xorl	%edx, %edx
	leaq	(%r12,%r8), %rsi
	addq	%r11, %rcx
	jmp	.Lhrdbf_103
	.p2align 4,,10
	.p2align 3
.Lhrdbf_130:
	addq	$1, %rdx
	cmpq	%rdx, %r9
	je	.Lhrdbf_129
.Lhrdbf_103:
	movzbl	(%rcx,%rdx), %r11d
	cmpb	%r11b, (%rsi,%rdx)
	je	.Lhrdbf_130
.Lhrdbf_101:
	movl	$4, %eax
	jmp	.Lhrdbf_84
.Lhrdbf_96:
	movl	40(%rsp), %edx
	movq	%rbp, %rdi
	movl	%ecx, 44(%rsp)
	movq	%rcx, 32(%rsp)
	call .Lhrdbf_entry_hrdbf_local_nxvisit
	movq	32(%rsp), %rcx
	movl	44(%rsp), %r8d
	testl	%eax, %eax
	je	.Lhrdbf_99
	jmp	.Lhrdbf_84
	.p2align 4,,10
	.p2align 3
.Lhrdbf_129:
	movl	36(%rbp), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_111
.Lhrdbf_127:
	movq	16(%rdi), %rsi
.Lhrdbf_106:
	movl	%edx, %ecx
	addl	$1, %edx
	addq	$2, %r13
	leaq	(%rsi,%rcx,8), %rcx
	movl	%eax, (%rcx)
	movl	%r10d, 4(%rcx)
	movl	%edx, 36(%rbp)
	cmpq	%r13, 24(%rsp)
	jne	.Lhrdbf_108
.Lhrdbf_97:
	xorl	%eax, %eax
	jmp	.Lhrdbf_84
.Lhrdbf_128:
	movl	%esi, 40(%rbp)
	jmp	.Lhrdbf_94
.Lhrdbf_111:
	movq	16(%rdi), %rsi
	leal	-1(%rdx), %ecx
	addq	%r12, %r9
	leaq	(%rsi,%rcx,8), %rcx
	movl	4(%rcx), %edi
	movl	(%rcx), %r11d
	addq	%rdi, %r9
	leaq	(%r12,%rdi), %rcx
	movq	%r9, 32(%rsp)
	jmp	.Lhrdbf_107
.Lhrdbf_105:
	addq	$1, %rcx
	cmpq	32(%rsp), %rcx
	je	.Lhrdbf_109
.Lhrdbf_107:
	movq	%rcx, %r9
	subq	%rdi, %r9
	movzbl	(%r9,%r8), %r9d
	cmpb	%r9b, (%rcx)
	je	.Lhrdbf_105
	jb	.Lhrdbf_106
	jmp	.Lhrdbf_88
.Lhrdbf_102:
	movl	36(%rbp), %edx
	testl	%edx, %edx
	je	.Lhrdbf_127
	movq	16(%rdi), %rsi
	leal	-1(%rdx), %ecx
	movl	(%rsi,%rcx,8), %r11d
.Lhrdbf_109:
	cmpl	%r11d, %eax
	ja	.Lhrdbf_106
	jmp	.Lhrdbf_88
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
	ja	.Lhrdbf_131
	movq	%rsi, %rax
	testq	%rsi, %rsi
	je	.Lhrdbf_131
	testl	$1023, %edx
	jne	.Lhrdbf_131
	testq	%rbp, %rbp
	je	.Lhrdbf_131
	cmpb	$0, 40(%rbp)
	je	.Lhrdbf_131
	cmpw	$6, (%rsi)
	movl	$2, %r10d
	jne	.Lhrdbf_131
	cmpw	$0, 16(%rsi)
	jne	.Lhrdbf_131
	movq	%rdi, %rbx
	movq	$-260, %rcx
	jmp	.Lhrdbf_134
	.p2align 4,,10
	.p2align 3
.Lhrdbf_133:
	addq	$1, %rcx
	cmpq	$486, %rcx
	je	.Lhrdbf_195
.Lhrdbf_134:
	cmpq	$11, %rcx
	jbe	.Lhrdbf_133
	cmpb	$0, 538(%rax,%rcx)
	je	.Lhrdbf_133
.Lhrdbf_167:
	movl	$2, %r10d
.Lhrdbf_131:
	addq	$72, %rsp
	movl	%r10d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_195:
	movzwl	14(%rax), %r15d
	movl	$1, %r10d
	leal	-1(%r15), %ecx
	cmpw	$254, %cx
	ja	.Lhrdbf_131
	leal	8(%r15), %edi
	movw	%di, 2(%rsp)
	cmpw	%di, 12(%rax)
	jne	.Lhrdbf_131
	movzwl	18(%rax), %esi
	leal	-1(%rsi), %ecx
	movw	%si, 4(%rsp)
	cmpw	$509, %cx
	ja	.Lhrdbf_131
	movl	%esi, %ecx
	shrw $1, %cx
	cmpw	20(%rax), %cx
	jne	.Lhrdbf_131
	leal	1(%rsi), %ecx
	movzwl	%di, %edi
	xorl	%r12d, %r12d
	movzwl	%cx, %esi
	addq	%rcx, %rcx
	imulq	%rdi, %rsi
	andl	$131070, %ecx
	leaq	2(%rsi,%rcx), %rcx
	cmpq	$1024, %rcx
	jbe	.Lhrdbf_135
	jmp	.Lhrdbf_131
	.p2align 4,,10
	.p2align 3
.Lhrdbf_136:
	addq	$1, %r12
	cmpq	$256, %r12
	je	.Lhrdbf_167
.Lhrdbf_135:
	cmpb	$0, 22(%rax,%r12)
	jne	.Lhrdbf_136
	testq	%r12, %r12
	je	.Lhrdbf_167
	movzwl	36(%rbp), %esi
	movw	%si, 6(%rsp)
	testq	%rsi, %rsi
	je	.Lhrdbf_167
	movq	%rdx, 8(%rsp)
	movq	%rbp, %r13
	xorl	%r14d, %r14d
	movq	%rsi, %rdx
.Lhrdbf_137:
	xorl	%esi, %esi
	jmp	.Lhrdbf_146
	.p2align 4,,10
	.p2align 3
.Lhrdbf_196:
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
	jne	.Lhrdbf_139
	addq	$1, %rsi
	cmpq	%r12, %rsi
	jnb	.Lhrdbf_138
	cmpq	$10, %rsi
	ja	.Lhrdbf_138
.Lhrdbf_146:
	movzbl	42(%r13,%rsi), %ecx
	testb	%cl, %cl
	jne	.Lhrdbf_196
.Lhrdbf_139:
	cmpq	%r12, %rsi
	je	.Lhrdbf_151
.Lhrdbf_143:
	addq	$1, %r14
	addq	$16, %r13
	cmpq	%rdx, %r14
	jne	.Lhrdbf_137
	jmp	.Lhrdbf_167
.Lhrdbf_138:
	cmpq	%r12, %rsi
	jne	.Lhrdbf_143
	cmpq	$11, %rsi
	je	.Lhrdbf_144
.Lhrdbf_151:
	movq	%r14, %rcx
	salq	$4, %rcx
	addq	%rbp, %rcx
	cmpb	$0, 42(%rsi,%rcx)
	jne	.Lhrdbf_143
.Lhrdbf_144:
	movq	8(%rsp), %rdx
	movl	%r14d, %esi
	cmpw	%r14w, 6(%rsp)
	je	.Lhrdbf_167
	movq	%r14, %rcx
	movl	$2, %r10d
	salq	$4, %rcx
	addq	%rbp, %rcx
	cmpb	$67, 53(%rcx)
	jne	.Lhrdbf_131
	movzbl	54(%rcx), %ecx
	cmpw	%r15w, %cx
	jne	.Lhrdbf_131
	movl	16(%rbp), %ecx
	cmpq	%r9, %rcx
	ja	.Lhrdbf_173
	testq	%r8, %r8
	jne	.Lhrdbf_174
	testl	%ecx, %ecx
	jne	.Lhrdbf_173
.Lhrdbf_174:
	movq	%rdx, %rdi
	addq	$7, %rcx
	shrq	$10, %rdi
	shrq	$3, %rcx
	addq	$7, %rdi
	shrq	$3, %rdi
	cmpq	$0, 128(%rsp)
	je	.Lhrdbf_173
	addq	%rdi, %rcx
	cmpq	136(%rsp), %rcx
	ja	.Lhrdbf_173
	movq	128(%rsp), %r9
	addq	%r9, %rcx
.Lhrdbf_148:
	movb	$0, (%r9)
	addq	$1, %r9
	cmpq	%r9, %rcx
	jne	.Lhrdbf_148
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
	jne	.Lhrdbf_149
	movl	52(%rsp), %eax
	cmpl	16(%rbp), %eax
	je	.Lhrdbf_150
	movl	$4, %r10d
.Lhrdbf_149:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	jmp	.Lhrdbf_131
.Lhrdbf_150:
	movl	%eax, 24(%rbx)
	jmp	.Lhrdbf_131
.Lhrdbf_173:
	movl	$3, %r10d
	jmp	.Lhrdbf_131
	.size	hrntx_open, .-hrntx_open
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
.Lhrdbf_199:
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	.Lhrdbf_198
	movzbl	(%rdi,%rax), %edx
.Lhrdbf_198:
	movb	%dl, 8(%rsi,%rax)
	addq	$1, %rax
	cmpl	%eax, %ecx
	ja	.Lhrdbf_199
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
	jne	.Lhrdbf_210
	movl	%r10d, %r15d
	subl	$1, %r15d
	cmpb	$5, %r15b
	jbe	.Lhrdbf_212
.Lhrdbf_210:
	movl	$1, %eax
.Lhrdbf_204:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_212:
	movl	%esi, %edi
	movl	%r9d, %esi
	addl	%ecx, %r9d
	movl	$1, %eax
	addl	%r14d, %r9d
	leal	0(,%r10,8), %edx
	cmpl	%edx, %r9d
	jne	.Lhrdbf_204
	movl	$1, %edx
	salq	%cl, %rdx
	subl	$1, %edx
	cmpl	%r11d, %edx
	jne	.Lhrdbf_204
	movl	%eax, %edx
	movl	%esi, %ecx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%edx, %ebx
	jne	.Lhrdbf_204
	movl	%r14d, %ecx
	sall	%cl, %eax
	subl	$1, %eax
	cmpl	%r12d, %eax
	setne	%al
	cmpl	%edi, %ebx
	setb	%dl
	orb	%dl, %al
	jne	.Lhrdbf_210
	cmpl	%edi, %r12d
	jb	.Lhrdbf_210
	xorl	%edx, %edx
	movl	$488, %eax
	divl	%r10d
	cmpl	%eax, %r13d
	seta	%al
	cmpw	$488, %bp
	seta	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	jmp	.Lhrdbf_204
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
	je	.Lhrdbf_214
	movl	%ebx, %ecx
	xorl	%esi, %esi
	imull	%edx, %ecx
	leal	24(%rcx), %eax
	leal	24(%rcx,%rdx), %r12d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_215:
	movl	%eax, %edx
	addl	$1, %eax
	movzbl	(%rdi,%rdx), %edx
	salq	%cl, %rdx
	addl	$8, %ecx
	orq	%rdx, %rsi
	cmpl	%r12d, %eax
	jne	.Lhrdbf_215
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
	jne	.Lhrdbf_216
	testl	%edx, %edx
	je	.Lhrdbf_216
.Lhrdbf_218:
	popq	%rbx
	movl	$1, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_216:
	addl	%ebp, %ecx
	shrq	%cl, %rsi
	andl	%esi, %eax
	movl	%eax, %ebx
	leal	(%rdx,%rax), %eax
	cmpl	%eax, %r11d
	jb	.Lhrdbf_218
.Lhrdbf_224:
	movl	%r11d, %esi
	movq	(%r9), %rcx
	subl	%eax, %esi
	movl	%esi, %ebp
	cmpq	%rbp, %rcx
	jb	.Lhrdbf_218
	movzwl	(%r10), %eax
	movl	16(%r10), %r10d
	subq	%rbp, %rcx
	imulq	%r10, %rax
	addq	$24, %rax
	cmpq	%rax, %rcx
	jb	.Lhrdbf_218
	movq	%rcx, (%r9)
	testl	%esi, %esi
	je	.Lhrdbf_219
	xorl	%eax, %eax
	jmp	.Lhrdbf_220
	.p2align 4,,10
	.p2align 3
.Lhrdbf_237:
	movq	(%r9), %rcx
.Lhrdbf_220:
	leaq	(%rdi,%rax), %rsi
	movzbl	(%rsi,%rcx), %esi
	leal	(%rdx,%rax), %ecx
	addq	$1, %rax
	movb	%sil, (%r8,%rcx)
	cmpq	%rax, %rbp
	jne	.Lhrdbf_237
.Lhrdbf_219:
	movl	%r11d, %eax
	subl	%ebx, %eax
	cmpl	%eax, %r11d
	jbe	.Lhrdbf_223
	movl	%eax, %edx
	leal	-1(%rbx), %ecx
	leaq	(%r8,%rdx), %rax
	leaq	1(%r8,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_222:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_222
.Lhrdbf_223:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_214:
	movq	32(%rsp), %rax
	xorl	%ebx, %ebx
	movl	$0, (%rax)
	xorl	%eax, %eax
	jmp	.Lhrdbf_224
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
	je	.Lhrdbf_241
	movl	%esi, %eax
	movq	%rdi, %rbx
	movl	%edx, %esi
	movq	8(%rdi), %rdx
	cmpl	$1023, %eax
	ja	.Lhrdbf_293
.Lhrdbf_241:
	movl	$1, %r12d
.Lhrdbf_238:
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
.Lhrdbf_293:
	movl	%eax, %r15d
	andl	$511, %r15d
	jne	.Lhrdbf_241
	movl	%eax, %ebp
	subq	$512, %rdx
	cmpq	%rbp, %rdx
	jb	.Lhrdbf_241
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
	jne	.Lhrdbf_241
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
	je	.Lhrdbf_242
	cmpl	$1, %esi
	movl	$2, %ecx
	adcl	$0, %ecx
	cmpl	%edx, %ecx
	jne	.Lhrdbf_241
.Lhrdbf_242:
	movl	%esi, %edx
	movl	4(%rbp), %r8d
	movl	8(%rbp), %r9d
	leaq	(%rbx,%rdx,4), %rdx
	movl	56(%rdx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_294
	cmpl	%r8d, %ecx
	jne	.Lhrdbf_241
	cmpl	%eax, 312(%rdx)
	jne	.Lhrdbf_241
.Lhrdbf_264:
	cmpl	$-1, %r9d
	je	.Lhrdbf_246
	movq	8(%rbx), %rcx
	cmpl	$1023, %r9d
	jbe	.Lhrdbf_241
	testl	$511, %r9d
	jne	.Lhrdbf_241
	movl	%r9d, %r8d
	subq	$512, %rcx
	cmpq	%rcx, %r8
	ja	.Lhrdbf_241
.Lhrdbf_246:
	andl	$2, %edi
	movl	%eax, 56(%rdx)
	movzwl	%r13w, %r14d
	movl	%r9d, 312(%rdx)
	je	.Lhrdbf_247
	movl	52(%rbx), %eax
	testl	%eax, %eax
	js	.Lhrdbf_295
	cmpl	%esi, %eax
	jne	.Lhrdbf_241
.Lhrdbf_249:
	movq	24(%rbx), %rax
	leaq	32(%rsp), %rdx
	movq	%rbp, %rdi
	movzwl	28(%rax), %r15d
	movl	%r15d, %esi
	call .Lhrdbf_entry_hrdbf_local_cxleaf_header
	movl	%eax, %r12d
	testl	%eax, %eax
	jne	.Lhrdbf_238
	testl	%r14d, %r14d
	je	.Lhrdbf_259
	movl	%r15d, %ecx
.Lhrdbf_250:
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
	jne	.Lhrdbf_269
	movl	20(%rsp), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_252
	movq	16(%rbx), %rax
	movl	16(%rax), %eax
	cmpl	%eax, %r8d
	ja	.Lhrdbf_252
	cmpl	48(%rbx), %eax
	jbe	.Lhrdbf_252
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
	jne	.Lhrdbf_252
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
	movzwl	56(%rdx,%rax), %edx
	addl	%edi, %edx
	movq	%rdx, %rdi
	testq	%rcx, %rcx
	je	.Lhrdbf_253
	xorl	%eax, %eax
	leaq	(%r10,%rdx), %rsi
	jmp	.Lhrdbf_254
.Lhrdbf_297:
	leaq	1(%rax), %rdx
	cmpq	%rdx, %rcx
	je	.Lhrdbf_296
	movq	%rdx, %rax
.Lhrdbf_254:
	movzbl	(%rsi,%rax), %edx
	cmpb	%dl, 64(%rsp,%rax)
	je	.Lhrdbf_297
.Lhrdbf_252:
	movl	$4, %r12d
	jmp	.Lhrdbf_238
	.p2align 4,,10
	.p2align 3
.Lhrdbf_294:
	cmpl	$-1, %r8d
	jne	.Lhrdbf_241
	jmp	.Lhrdbf_264
.Lhrdbf_247:
	testl	%r14d, %r14d
	je	.Lhrdbf_241
	movq	24(%rbx), %rax
	xorl	%edx, %edx
	movzwl	28(%rax), %ecx
	movl	$500, %eax
	leal	8(%rcx), %r8d
	divl	%r8d
	cmpl	%r14d, %eax
	jb	.Lhrdbf_241
	leal	1(%rsi), %r13d
	movl	48(%rbx), %edi
	movl	%r14d, 12(%rsp)
	movzwl	%cx, %edx
	movl	%r13d, %r14d
	movq	%rbp, %r13
	movq	%rbx, %rbp
.Lhrdbf_262:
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
	jne	.Lhrdbf_290
	movl	48(%rbp), %edi
	cmpl	%r12d, %edi
	je	.Lhrdbf_241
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
	jne	.Lhrdbf_241
	movq	16(%rbp), %rax
	movq	(%rax), %r9
	testq	%rdx, %rdx
	je	.Lhrdbf_260
	movl	%ebx, %ecx
	xorl	%eax, %eax
	addq	%r9, %rsi
	addq	%r13, %rcx
	jmp	.Lhrdbf_261
	.p2align 4,,10
	.p2align 3
.Lhrdbf_298:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_260
.Lhrdbf_261:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, 12(%rax,%rcx)
	je	.Lhrdbf_298
	jmp	.Lhrdbf_241
.Lhrdbf_295:
	movl	%esi, 52(%rbx)
	jmp	.Lhrdbf_249
.Lhrdbf_260:
	addl	$1, %r15d
	cmpl	%r15d, 12(%rsp)
	je	.Lhrdbf_290
	movzwl	%r11w, %ecx
	jmp	.Lhrdbf_262
.Lhrdbf_296:
	movl	48(%rbx), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_267
.Lhrdbf_292:
	movq	16(%r11), %rcx
.Lhrdbf_257:
	movl	%edx, %eax
	addl	$1, %r12d
	addl	$1, %edx
	leaq	(%rcx,%rax,8), %rax
	movl	%r8d, (%rax)
	movl	%edi, 4(%rax)
	movl	%edx, 48(%rbx)
	cmpl	%r12d, %r14d
	je	.Lhrdbf_259
	movzwl	%r9w, %ecx
	jmp	.Lhrdbf_250
.Lhrdbf_290:
	movl	%r10d, %r12d
	jmp	.Lhrdbf_238
.Lhrdbf_253:
	movl	48(%rbx), %edx
	testl	%edx, %edx
	je	.Lhrdbf_292
	movq	16(%r11), %rcx
	leal	-1(%rdx), %eax
	movl	(%rcx,%rax,8), %r11d
.Lhrdbf_265:
	cmpl	%r11d, %r8d
	ja	.Lhrdbf_257
	jmp	.Lhrdbf_241
.Lhrdbf_267:
	movq	16(%r11), %rcx
	leal	-1(%rdx), %esi
	leaq	(%rcx,%rsi,8), %rsi
	movl	4(%rsi), %r15d
	movl	(%rsi), %r11d
	xorl	%esi, %esi
	addq	%r15, %r10
	jmp	.Lhrdbf_258
.Lhrdbf_256:
	leaq	1(%rsi), %r15
	cmpq	%rax, %rsi
	je	.Lhrdbf_265
	movq	%r15, %rsi
.Lhrdbf_258:
	movzbl	64(%rsp,%rsi), %r15d
	cmpb	%r15b, (%r10,%rsi)
	je	.Lhrdbf_256
	jb	.Lhrdbf_257
	jmp	.Lhrdbf_241
.Lhrdbf_269:
	movl	%eax, %r12d
	jmp	.Lhrdbf_238
.Lhrdbf_259:
	movl	48(%rsp), %edx
	movq	24(%rsp), %rax
	xorl	%r12d, %r12d
	imulq	%r13, %rdx
	subq	$24, %rax
	subq	%rdx, %rax
	movzwl	34(%rsp), %edx
	cmpq	%rdx, %rax
	setne	%r12b
	jmp	.Lhrdbf_238
	.size	hrdbf_local_cxvisit, .-hrdbf_local_cxvisit
	.p2align 4
	.type	hrdbf_local_cxheader, @function
hrdbf_local_cxheader:
.Lhrdbf_entry_hrdbf_local_cxheader:
	movzbl	14(%rdi), %ecx
	movl	$2, %eax
	cmpl	%esi, %ecx
	jne	.Lhrdbf_299
	cmpb	$1, 15(%rdi)
	jne	.Lhrdbf_299
	cmpw	$1024, 16(%rdi)
	jne	.Lhrdbf_299
	cmpw	$512, 18(%rdi)
	jne	.Lhrdbf_299
	cmpw	$0, 502(%rdi)
	jne	.Lhrdbf_299
	movl	%edx, %ecx
	movl	$20, %eax
	xorl	$1, %ecx
	andl	$1, %ecx
	jmp	.Lhrdbf_302
	.p2align 4,,10
	.p2align 3
.Lhrdbf_321:
	cmpl	$23, %eax
	ja	.Lhrdbf_309
.Lhrdbf_301:
	addq	$1, %rax
	cmpq	$502, %rax
	je	.Lhrdbf_320
.Lhrdbf_302:
	cmpb	$0, (%rdi,%rax)
	je	.Lhrdbf_301
	testb	%cl, %cl
	je	.Lhrdbf_321
.Lhrdbf_309:
	movl	$2, %eax
.Lhrdbf_299:
	ret
.Lhrdbf_320:
	testl	%edx, %edx
	je	.Lhrdbf_303
	cmpb	$82, 20(%rdi)
	movl	$2, %eax
	jne	.Lhrdbf_299
	cmpb	$67, 21(%rdi)
	jne	.Lhrdbf_299
	cmpb	$72, 22(%rdi)
	jne	.Lhrdbf_299
	cmpb	$66, 23(%rdi)
	jne	.Lhrdbf_299
.Lhrdbf_303:
	cmpw	$1, 506(%rdi)
	movl	$2, %eax
	jne	.Lhrdbf_299
	movzwl	504(%rdi), %esi
	cmpw	%si, 510(%rdi)
	jne	.Lhrdbf_299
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
	imulq	$41520, %rax, %rdx
	addq	$hrdbf_wa_tab, %rdx
	movq	33216(%rdx), %rcx
	movl	33168(%rdx), %esi
	cmpq	%rsi, %rcx
	jnb	.Lhrdbf_323
	movq	33160(%rdx), %rdx
	movl	(%rdx,%rcx,8), %edx
.Lhrdbf_324:
	imulq	$41520, %rax, %rax
	movq	%rdx, hrdbf_wa_tab+24(%rax)
	addq	$hrdbf_wa_tab, %rax
	cmpq	%rsi, %rcx
	setnb	39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_323:
	movl	16(%rdx), %edx
	addq	$1, %rdx
	jmp	.Lhrdbf_324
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
	js	.Lhrdbf_344
	jne	.Lhrdbf_327
	movb	$48, (%rsp)
	movl	$1, %ecx
	subq	$1, %r9
	je	.Lhrdbf_329
.Lhrdbf_328:
	leaq	(%r8,%rsi), %rax
	leaq	(%rax,%r9), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_333:
	movb	$48, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_333
	addq	%rsi, %r9
.Lhrdbf_329:
	movq	%rsp, %rdi
	leaq	-1(%rsp,%rcx), %rax
	leaq	(%r8,%r9), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_334:
	movzbl	(%rax), %esi
	addq	$1, %rdx
	movb	%sil, -1(%rdx)
	movq	%rax, %rsi
	subq	$1, %rax
	cmpq	%rsi, %rdi
	jne	.Lhrdbf_334
	addq	$32, %rsp
	leaq	(%rcx,%r9), %rax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_344:
	negq	%rsi
.Lhrdbf_327:
	movabs	$-3689348814741910323, %rbx
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_330:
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
	ja	.Lhrdbf_330
	testq	%r11, %r11
	jns	.Lhrdbf_336
	movb	$45, (%r8)
	addq	$2, %r10
	movl	$1, %esi
.Lhrdbf_331:
	subq	%r10, %r9
	jne	.Lhrdbf_328
	movq	%rsi, %r9
	jmp	.Lhrdbf_329
.Lhrdbf_336:
	movq	%rcx, %r10
	xorl	%esi, %esi
	jmp	.Lhrdbf_331
	.size	hrdbf_app_pad_ll, .-hrdbf_app_pad_ll
	.p2align 4
	.type	hrdbf_app_cursor_replant, @function
hrdbf_app_cursor_replant:
.Lhrdbf_entry_hrdbf_app_cursor_replant:
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$41520, %r8, %rax
	movl	hrdbf_wa_tab+33168(%rax), %ecx
	addq	$hrdbf_wa_tab, %rax
	testl	%ecx, %ecx
	je	.Lhrdbf_349
	movq	33160(%rax), %rsi
	xorl	%eax, %eax
	jmp	.Lhrdbf_348
	.p2align 4,,10
	.p2align 3
.Lhrdbf_351:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbf_347
.Lhrdbf_348:
	movl	(%rsi,%rax,8), %edx
	cmpq	%rdi, %rdx
	jne	.Lhrdbf_351
.Lhrdbf_347:
	imulq	$41520, %r8, %r8
	movq	%rax, hrdbf_wa_tab+33216(%r8)
	ret
.Lhrdbf_349:
	xorl	%eax, %eax
	jmp	.Lhrdbf_347
	.size	hrdbf_app_cursor_replant, .-hrdbf_app_cursor_replant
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
.Lhrdbf_353:
	movq	%rbx, %rax
	syscall
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.Lhrdbf_353
	testq	%rax, %rax
	js	.Lhrdbf_371
	movq	48(%r9), %rdx
	xorl	%r10d, %r10d
	xorl	%esi, %esi
	movl	$77, %eax
	movq	%r8, %rdi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_356
	movq	48(%r9), %rdx
	movl	$18, %ebx
	testq	%rdx, %rdx
	je	.Lhrdbf_358
	.p2align 4,,10
	.p2align 3
.Lhrdbf_357:
	movq	32(%r9), %rsi
	subq	%r10, %rdx
	movq	%rbx, %rax
	movq	%r8, %rdi
	addq	%r10, %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_359
	testq	%rax, %rax
	jle	.Lhrdbf_372
	addq	%rax, %r10
.Lhrdbf_359:
	movq	48(%r9), %rdx
	cmpq	%r10, %rdx
	ja	.Lhrdbf_357
.Lhrdbf_358:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_371
	xorl	%eax, %eax
	movl	$0, 64(%r9)
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_356:
	movl	$3, %eax
	movq	%rsi, %rdx
	syscall
.Lhrdbf_371:
	movl	$7, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_372:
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
	ja	.Lhrdbf_373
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
	jbe	.Lhrdbf_373
	testq	%r13, %r13
	je	.Lhrdbf_373
	xorl	%edx, %edx
	xorl	%eax, %eax
	cmpq	$0, 32952(%rbx)
	je	.Lhrdbf_378
	.p2align 4,,10
	.p2align 3
.Lhrdbf_375:
	movq	32944(%rbx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, 0(%r13,%rax)
	leal	1(%rdx), %eax
	movq	%rax, %rdx
	cmpq	32952(%rbx), %rax
	jb	.Lhrdbf_375
.Lhrdbf_378:
	leaq	0(%r13,%rbp), %r8
	xorl	%eax, %eax
	cmpw	$0, 34(%rbx)
	movq	%r8, %rdx
	je	.Lhrdbf_377
	.p2align 4,,10
	.p2align 3
.Lhrdbf_376:
	movb	$32, (%r8,%rax)
	movzwl	34(%rbx), %ecx
	addq	$1, %rax
	movq	%rcx, %rdx
	cmpl	%eax, %ecx
	ja	.Lhrdbf_376
	addq	%r8, %rdx
.Lhrdbf_377:
	movb	$26, (%rdx)
	xorl	%edx, %edx
	movq	%rsp, %rsi
	movl	$228, %eax
	movq	%rdx, %rdi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_379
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
	jbe	.Lhrdbf_413
	subq	$9, %rsi
	cmpq	$3, %rsi
	adcq	$0, %r9
.Lhrdbf_381:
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
.Lhrdbf_384:
	movq	32968(%rbx), %rdi
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_384
	testq	%rax, %rax
	jle	.Lhrdbf_379
	cmpq	%rdx, %rax
	ja	.Lhrdbf_379
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_384
	leaq	28(%r13), %rsi
	movl	$18, %r9d
	movl	$1, %edx
.Lhrdbf_385:
	movq	32968(%rbx), %rdi
	movl	$28, %r10d
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_385
	cmpq	$1, %rax
	jne	.Lhrdbf_379
	movl	$18, %r9d
	movq	%r8, %rsi
	movq	%rbp, %r10
	movq	%r12, %rdx
.Lhrdbf_386:
	movq	32968(%rbx), %rdi
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_386
	testq	%rax, %rax
	jle	.Lhrdbf_379
	cmpq	%rdx, %rax
	ja	.Lhrdbf_379
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_386
	movq	32944(%rbx), %rdi
	movq	32952(%rbx), %rsi
	movl	$11, %eax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_379
	movl	16(%rbx), %eax
	xorl	%edx, %edx
	movq	%r13, (%rbx)
	movq	%r13, 32944(%rbx)
	leal	1(%rax), %edi
	movq	%r14, 32952(%rbx)
	xorl	%eax, %eax
	movq	%r14, 8(%rbx)
	movl	%edi, 16(%rbx)
	movq	%rdi, 24(%rbx)
	movw	%dx, 38(%rbx)
	movl	%edi, (%r15)
.Lhrdbf_373:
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
.Lhrdbf_379:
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
.Lhrdbf_413:
	addq	$3, %rsi
	jmp	.Lhrdbf_381
	.size	hrdbf_file_append.part.0, .-hrdbf_file_append.part.0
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
	jne	.Lhrdbf_414
	orl	%eax, %edx
	movb	%dl, (%rdi)
.Lhrdbf_414:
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
	ja	.Lhrdbf_420
	movq	%rsi, %r12
	testq	%rsi, %rsi
	je	.Lhrdbf_420
	movq	%rdx, %rbp
	testl	$511, %edx
	jne	.Lhrdbf_420
	movq	%rcx, %r13
	testq	%rcx, %rcx
	je	.Lhrdbf_420
	cmpb	$0, 40(%rcx)
	je	.Lhrdbf_420
	movq	%rdi, %rbx
	movl	$1, %edx
	movl	$224, %esi
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_local_cxheader
	testl	%eax, %eax
	jne	.Lhrdbf_416
	cmpw	$10, 12(%r12)
	movl	$2, %eax
	jne	.Lhrdbf_416
	cmpw	$1, 510(%r12)
	jne	.Lhrdbf_416
	cmpb	$0, 512(%r12)
	jne	.Lhrdbf_416
	movl	(%r12), %r10d
	cmpl	$1023, %r10d
	jbe	.Lhrdbf_420
	testl	$511, %r10d
	jne	.Lhrdbf_420
	movl	%r10d, %edx
	leaq	-512(%rbp), %r11
	cmpq	%r11, %rdx
	ja	.Lhrdbf_420
	leaq	(%r12,%rdx), %rdi
	cmpw	$3, (%rdi)
	jne	.Lhrdbf_416
	cmpw	$1, 2(%r12,%rdx)
	jne	.Lhrdbf_416
	cmpl	$-1, 4(%r12,%rdx)
	jne	.Lhrdbf_420
	cmpl	$-1, 8(%r12,%rdx)
	jne	.Lhrdbf_420
	leaq	64(%rsp), %rdx
	movl	$10, %esi
	movl	%r10d, 24(%rsp)
	movq	%r9, %r15
	movq	%r11, 16(%rsp)
	movq	%rdi, 8(%rsp)
	call .Lhrdbf_entry_hrdbf_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbf_416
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
	jne	.Lhrdbf_416
	movl	80(%rsp), %eax
	leal	24(%rax), %edx
	movq	56(%rsp), %rax
	subq	%rdx, %rax
	movzwl	66(%rsp), %edx
	cmpq	%rdx, %rax
	jne	.Lhrdbf_420
	movl	52(%rsp), %r8d
	cmpl	$1023, %r8d
	jbe	.Lhrdbf_420
	testl	$511, %r8d
	jne	.Lhrdbf_420
	movq	16(%rsp), %r11
	movl	%r8d, %r9d
	cmpq	%r9, %r11
	jb	.Lhrdbf_420
	leaq	-1024(%rbp), %rax
	cmpq	%r9, %rax
	jb	.Lhrdbf_420
	movl	24(%rsp), %r10d
	cmpl	%r10d, %r8d
	je	.Lhrdbf_420
	leal	512(%r8), %r11d
	cmpl	%r10d, %r11d
	je	.Lhrdbf_420
	movabs	$-8646911293074243583, %rdx
	xorl	%eax, %eax
	jmp	.Lhrdbf_421
.Lhrdbf_494:
	movq	%rdx, %rsi
	shrq	%cl, %rsi
	movq	%rsi, %rcx
	andb	$1, %cl
	je	.Lhrdbf_458
	addq	$1, %rax
	cmpq	$10, %rax
	je	.Lhrdbf_493
.Lhrdbf_421:
	movzbl	96(%rsp,%rax), %ecx
	movb	%cl, 8(%rsp)
	subl	$32, %ecx
	cmpb	$63, %cl
	jbe	.Lhrdbf_494
.Lhrdbf_458:
	movl	$2, %eax
	jmp	.Lhrdbf_416
	.p2align 4,,10
	.p2align 3
.Lhrdbf_420:
	movl	$1, %eax
.Lhrdbf_416:
	addq	$936, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_493:
	leaq	(%r12,%r9), %rax
	xorl	%edx, %edx
	movl	$96, %esi
	movq	%rax, %rdi
	movq	%rax, 24(%rsp)
	call .Lhrdbf_entry_hrdbf_local_cxheader
	testl	%eax, %eax
	jne	.Lhrdbf_416
	movzwl	510(%r12,%r9), %eax
	leaq	-2(%rax), %rdx
	cmpq	$254, %rdx
	ja	.Lhrdbf_458
	leaq	(%r11,%rax), %rdx
	cmpb	$0, -1(%r12,%rdx)
	jne	.Lhrdbf_458
	cmpb	$0, (%r12,%rdx)
	jne	.Lhrdbf_458
	xorl	%edx, %edx
	leaq	(%r12,%r11), %rdi
	subq	$1, %rax
.Lhrdbf_422:
	cmpb	$0, (%rdi,%rdx)
	je	.Lhrdbf_458
	addq	$1, %rdx
	cmpq	%rdx, %rax
	ja	.Lhrdbf_422
	movzwl	36(%r13), %ecx
	xorl	%r11d, %r11d
	movl	%ecx, 36(%rsp)
	movzwl	%cx, %ecx
	movq	%rcx, 40(%rsp)
.Lhrdbf_423:
	cmpq	%r11, 40(%rsp)
	jbe	.Lhrdbf_458
	movq	%r11, %rdx
	salq	$4, %rdx
	leaq	0(%r13,%rdx), %rcx
	xorl	%edx, %edx
	movq	%rcx, 8(%rsp)
.Lhrdbf_432:
	movq	8(%rsp), %rcx
	movzbl	42(%rcx,%rdx), %ecx
	movb	%cl, 16(%rsp)
	testb	%cl, %cl
	je	.Lhrdbf_426
	leal	-97(%rcx), %esi
	cmpb	$25, %sil
	ja	.Lhrdbf_427
	subl	$32, %ecx
	movb	%cl, 16(%rsp)
.Lhrdbf_427:
	movzbl	(%rdi,%rdx), %esi
	leal	-97(%rsi), %ecx
	cmpb	$25, %cl
	ja	.Lhrdbf_428
	subl	$32, %esi
.Lhrdbf_428:
	cmpb	16(%rsp), %sil
	jne	.Lhrdbf_426
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.Lhrdbf_424
	cmpq	$11, %rdx
	jne	.Lhrdbf_432
	cmpq	$11, %rax
	jne	.Lhrdbf_426
.Lhrdbf_430:
	cmpl	%r11d, 36(%rsp)
	je	.Lhrdbf_458
	movq	8(%rsp), %rax
	cmpb	$67, 53(%rax)
	jne	.Lhrdbf_458
	movzbl	54(%rax), %eax
	cmpb	$-16, %al
	ja	.Lhrdbf_457
	cmpw	12(%r12,%r9), %ax
	jne	.Lhrdbf_458
	movl	16(%r13), %eax
	cmpq	%r15, %rax
	ja	.Lhrdbf_462
	testq	%r14, %r14
	jne	.Lhrdbf_464
	testl	%eax, %eax
	jne	.Lhrdbf_462
.Lhrdbf_464:
	movq	%rbp, %r9
	addq	$7, %rax
	shrq	$9, %r9
	shrq	$3, %rax
	addq	$7, %r9
	shrq	$3, %r9
	cmpq	$0, 992(%rsp)
	je	.Lhrdbf_462
	addq	%r9, %rax
	cmpq	1000(%rsp), %rax
	ja	.Lhrdbf_462
	xorl	%edx, %edx
.Lhrdbf_434:
	movq	992(%rsp), %rcx
	movb	$0, (%rcx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.Lhrdbf_434
	movzbl	(%rcx), %eax
	testb	$1, %al
	jne	.Lhrdbf_435
	orl	$1, %eax
	movb	%al, (%rcx)
.Lhrdbf_435:
	testb	$2, %al
	jne	.Lhrdbf_436
	movq	992(%rsp), %rcx
	orl	$2, %eax
	movb	%al, (%rcx)
.Lhrdbf_436:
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
	movzbl	54(%rax), %eax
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
.Lhrdbf_437:
	movl	$0, 312(%rax)
	addq	$4, %rax
	movl	$0, 52(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbf_437
	movq	24(%rsp), %rax
	xorl	%edx, %edx
	leaq	352(%rsp), %rdi
	movl	(%rax), %esi
	call .Lhrdbf_entry_hrdbf_local_cxvisit
	testl	%eax, %eax
	je	.Lhrdbf_495
.Lhrdbf_438:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	jmp	.Lhrdbf_416
.Lhrdbf_424:
	cmpq	$11, %rax
	je	.Lhrdbf_430
	movq	%r11, %rdx
	salq	$4, %rdx
	addq	%r13, %rdx
	cmpb	$0, 42(%rdx,%rax)
	je	.Lhrdbf_430
.Lhrdbf_426:
	addq	$1, %r11
	jmp	.Lhrdbf_423
.Lhrdbf_462:
	movl	$3, %eax
	jmp	.Lhrdbf_416
.Lhrdbf_457:
	movl	$5, %eax
	jmp	.Lhrdbf_416
.Lhrdbf_495:
	movl	400(%rsp), %ecx
	movl	$4, %eax
	cmpl	16(%r13), %ecx
	jne	.Lhrdbf_438
	xorl	%edx, %edx
	jmp	.Lhrdbf_440
.Lhrdbf_496:
	cmpq	$63, %rdx
	ja	.Lhrdbf_465
.Lhrdbf_440:
	movl	408(%rsp,%rdx,4), %eax
	testl	%eax, %eax
	je	.Lhrdbf_439
	xorl	%eax, %eax
	cmpl	$-1, 664(%rsp,%rdx,4)
	setne	%al
.Lhrdbf_439:
	addq	$1, %rdx
	testb	$1, %al
	je	.Lhrdbf_496
.Lhrdbf_465:
	testl	%eax, %eax
	jne	.Lhrdbf_438
	movl	%ecx, 24(%rbx)
	jmp	.Lhrdbf_416
	.size	hrcdx_open, .-hrcdx_open
	.p2align 4
	.type	hrdbf_local_put_number.isra.0, @function
hrdbf_local_put_number.isra.0:
.Lhrdbf_entry_hrdbf_local_put_number.isra.0:
	movl	%esi, %r11d
	movl	$3, %r10d
	movl	%edx, %esi
	cmpb	$78, %r11b
	jne	.Lhrdbf_497
	movzwl	%cx, %ecx
	leaq	(%rdi,%rcx), %rdx
	movzbl	%sil, %ecx
	cmpl	%r9d, %ecx
	jb	.Lhrdbf_518
	subl	%r9d, %ecx
	je	.Lhrdbf_503
	leal	-1(%rcx), %edi
	movq	%rdx, %rax
	addq	%rdx, %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_504:
	movq	%rax, %rsi
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdi, %rsi
	jne	.Lhrdbf_504
.Lhrdbf_503:
	testl	%r9d, %r9d
	je	.Lhrdbf_502
	leal	-1(%r9), %eax
	leaq	1(%r8,%rax), %rdi
	movl	%ecx, %eax
	subl	%r8d, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_505:
	movzbl	(%r8), %esi
	leal	(%rax,%r8), %ecx
	addq	$1, %r8
	movb	%sil, (%rdx,%rcx)
	cmpq	%rdi, %r8
	jne	.Lhrdbf_505
.Lhrdbf_502:
	xorl	%r10d, %r10d
.Lhrdbf_497:
	movl	%r10d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_518:
	movq	%rdx, %rax
	movzbl	%sil, %edx
	addq	%rax, %rdx
	testl	%ecx, %ecx
	je	.Lhrdbf_502
	.p2align 4,,10
	.p2align 3
.Lhrdbf_501:
	movb	$42, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_502
	movb	$42, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_501
	jmp	.Lhrdbf_502
	.size	hrdbf_local_put_number.isra.0, .-hrdbf_local_put_number.isra.0
	.p2align 4
	.type	hrdbf_write_number_scaled.part.0, @function
hrdbf_write_number_scaled.part.0:
.Lhrdbf_entry_hrdbf_write_number_scaled.part.0:
	pushq	%r14
	movl	$4, %eax
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$112, %rsp
	movzbl	13(%rsi), %r13d
	cmpb	$17, %r13b
	ja	.Lhrdbf_519
	movzbl	12(%rsi), %r12d
	movq	%rsi, %r10
	cmpl	$17, %ecx
	ja	.Lhrdbf_545
	cmpb	%r12b, %r13b
	jnb	.Lhrdbf_545
	movq	%rdi, %rbp
	movq	%rdx, %rsi
	xorl	%r8d, %r8d
	testq	%rdx, %rdx
	jns	.Lhrdbf_521
	negq	%rsi
	movl	$1, %r8d
.Lhrdbf_521:
	movzbl	%r13b, %ebx
	cmpl	%ebx, %ecx
	jbe	.Lhrdbf_522
	subl	%ebx, %ecx
	je	.Lhrdbf_523
	xorl	%eax, %eax
	movl	$1, %edi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_524:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%eax, %ecx
	jne	.Lhrdbf_524
	movq	%rsi, %rax
	xorl	%edx, %edx
	divq	%rdi
	shrq $1, %rdi
	movq	%rax, %rsi
	cmpq	%rdi, %rdx
	jb	.Lhrdbf_525
.Lhrdbf_523:
	addq	$1, %rsi
.Lhrdbf_525:
	movabs	$-3689348814741910323, %r9
	movq	%rsp, %rdi
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_530:
	movq	%rsi, %rax
	movl	%ecx, %r11d
	addq	$1, %rdi
	addl	$1, %ecx
	mulq	%r9
	movq	%rsi, %rax
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %r14
	addq	%r14, %r14
	subq	%r14, %rax
	movq	%rsi, %r14
	movq	%rdx, %rsi
	addl	$48, %eax
	movb	%al, -1(%rdi)
	cmpq	$9, %r14
	ja	.Lhrdbf_530
	movl	%ecx, %r9d
	movl	$1, %edx
	leal	1(%rbx), %esi
	movzbl	%r12b, %edi
	subl	%ebx, %r9d
	cmpl	%ecx, %ebx
	movzwl	14(%r10), %r14d
	cmovnb	%edx, %r9d
	xorl	%edx, %edx
	testb	%r13b, %r13b
	cmove	%edx, %esi
	leal	(%r9,%r8), %edx
	addl	%edx, %esi
	cmpl	%edi, %esi
	ja	.Lhrdbf_573
	testl	%r8d, %r8d
	je	.Lhrdbf_536
	movb	$45, 48(%rsp)
.Lhrdbf_536:
	cmpl	%ecx, %ebx
	jb	.Lhrdbf_574
	leal	1(%r8), %r9d
	movl	%r8d, %r8d
	movb	$48, 48(%rsp,%r8)
.Lhrdbf_538:
	testb	%r13b, %r13b
	je	.Lhrdbf_540
	cmpl	%ecx, %ebx
	movl	%r9d, %edx
	leal	1(%r9), %eax
	cmovbe	%ebx, %ecx
	movb	$46, 48(%rsp,%rdx)
	subl	%ecx, %ebx
	je	.Lhrdbf_541
	leal	1(%rbx,%r9), %edi
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_542:
	movl	%edx, %esi
	addl	$1, %edx
	movb	$48, 48(%rsp,%rsi)
	cmpl	%edx, %edi
	jne	.Lhrdbf_542
	addl	%ebx, %eax
.Lhrdbf_541:
	leal	(%rcx,%rax), %r9d
	leal	-1(%rcx,%rax), %esi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_543:
	movl	%esi, %ecx
	movl	%eax, %edx
	subl	%eax, %ecx
	addl	$1, %eax
	movzbl	(%rsp,%rcx), %ecx
	movb	%cl, 48(%rsp,%rdx)
	cmpl	%eax, %r9d
	jne	.Lhrdbf_543
.Lhrdbf_540:
	movzbl	11(%r10), %esi
	leaq	48(%rsp), %r8
	movl	%r14d, %ecx
	movl	%r12d, %edx
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_put_number.isra.0
.Lhrdbf_519:
	addq	$112, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_545:
	addq	$112, %rsp
	movl	$4, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_522:
	jnb	.Lhrdbf_525
	movl	%ebx, %edi
	subl	%ecx, %edi
	je	.Lhrdbf_525
	movabs	$1844674407370955161, %rdx
	cmpq	%rdx, %rsi
	ja	.Lhrdbf_526
	xorl	%eax, %eax
	jmp	.Lhrdbf_527
	.p2align 4,,10
	.p2align 3
.Lhrdbf_529:
	cmpq	%rdx, %rsi
	ja	.Lhrdbf_526
.Lhrdbf_527:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%eax, %edi
	jne	.Lhrdbf_529
	jmp	.Lhrdbf_525
	.p2align 4,,10
	.p2align 3
.Lhrdbf_574:
	testl	%r9d, %r9d
	je	.Lhrdbf_549
	movl	%edx, %r9d
	addl	%r8d, %r11d
	jmp	.Lhrdbf_539
	.p2align 4,,10
	.p2align 3
.Lhrdbf_575:
	movl	%r11d, %eax
	movl	%esi, %r8d
	subl	%esi, %eax
	movzbl	(%rsp,%rax), %eax
.Lhrdbf_539:
	leal	1(%r8), %esi
	movl	%r8d, %r8d
	movb	%al, 48(%rsp,%r8)
	cmpl	%esi, %edx
	jne	.Lhrdbf_575
	jmp	.Lhrdbf_538
	.p2align 4,,10
	.p2align 3
.Lhrdbf_573:
	xorl	%eax, %eax
	leaq	0(%rbp,%r14), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_534:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %edi
	ja	.Lhrdbf_534
	xorl	%eax, %eax
.Lhrdbf_576:
	addq	$112, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_526:
	movzwl	14(%r10), %edx
	xorl	%eax, %eax
	addq	%rbp, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_528:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %r12d
	ja	.Lhrdbf_528
	xorl	%eax, %eax
	jmp	.Lhrdbf_576
.Lhrdbf_549:
	movl	%r8d, %r9d
	jmp	.Lhrdbf_538
	.size	hrdbf_write_number_scaled.part.0, .-hrdbf_write_number_scaled.part.0
	.p2align 4
	.type	hrdbf_local_bn_shr_round, @function
hrdbf_local_bn_shr_round:
.Lhrdbf_entry_hrdbf_local_bn_shr_round:
	movl	288(%rdi), %r9d
	movl	%esi, %r8d
	movl	%r9d, %esi
	sall	$5, %esi
	cmpl	%r8d, %esi
	jbe	.Lhrdbf_622
	leal	-1(%r8), %edx
	xorl	%r10d, %r10d
	cmpl	%edx, %esi
	ja	.Lhrdbf_623
.Lhrdbf_584:
	cmpl	$1, %r8d
	je	.Lhrdbf_585
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_588
	.p2align 4,,10
	.p2align 3
.Lhrdbf_586:
	addl	$1, %ecx
	cmpl	%ecx, %edx
	je	.Lhrdbf_585
.Lhrdbf_588:
	cmpl	%ecx, %esi
	jbe	.Lhrdbf_586
	movl	%ecx, %eax
	shrl	$5, %eax
	movl	(%rdi,%rax,4), %eax
	shrl	%cl, %eax
	andl	$1, %eax
	je	.Lhrdbf_586
	testl	%r10d, %r10d
	movl	$3, %edx
	cmovne	%edx, %eax
.Lhrdbf_599:
	cmpl	$31, %r8d
	jbe	.Lhrdbf_593
	movl	%r8d, %r11d
	shrl	$5, %r11d
	cmpl	%r11d, %r9d
	jbe	.Lhrdbf_595
	leal	-1(%r9), %ecx
	movq	%rdi, %rdx
	movl	%r11d, %esi
	subl	%r11d, %ecx
	leaq	4(%rdi,%rcx,4), %r10
	.p2align 4,,10
	.p2align 3
.Lhrdbf_594:
	movl	(%rdx,%rsi,4), %ecx
	addq	$4, %rdx
	movl	%ecx, -4(%rdx)
	cmpq	%r10, %rdx
	jne	.Lhrdbf_594
.Lhrdbf_595:
	movl	%r9d, %edx
	subl	%r11d, %edx
	movl	%edx, 288(%rdi)
	cmpl	%edx, %r9d
	jbe	.Lhrdbf_593
	movl	%edx, %ecx
	leal	-1(%r11), %esi
	leaq	(%rdi,%rcx,4), %rdx
	addq	%rsi, %rcx
	leaq	4(%rdi,%rcx,4), %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_596:
	movl	$0, (%rdx)
	addq	$4, %rdx
	cmpq	%rcx, %rdx
	jne	.Lhrdbf_596
.Lhrdbf_593:
	andl	$31, %r8d
	jne	.Lhrdbf_590
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_623:
	movl	%edx, %eax
	movl	%edx, %ecx
	shrl	$5, %eax
	movl	(%rdi,%rax,4), %r10d
	shrl	%cl, %r10d
	andl	$1, %r10d
	jmp	.Lhrdbf_584
	.p2align 4,,10
	.p2align 3
.Lhrdbf_622:
	xorl	%eax, %eax
	testl	%esi, %esi
	je	.Lhrdbf_579
	xorl	%r9d, %r9d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_581:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%rdi,%rdx,4), %edx
	shrl	%cl, %edx
	andl	$1, %edx
	cmovne	%edx, %eax
	cmovne	%ecx, %r9d
	addl	$1, %ecx
	cmpl	%ecx, %esi
	jne	.Lhrdbf_581
	testl	%eax, %eax
	je	.Lhrdbf_579
	xorl	%r10d, %r10d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_582:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%rdi,%rdx,4), %edx
	shrl	%cl, %edx
	addl	$1, %ecx
	andl	$1, %edx
	addl	%edx, %r10d
	cmpl	%ecx, %esi
	jne	.Lhrdbf_582
	subl	$1, %r8d
	cmpl	%r9d, %r8d
	ja	.Lhrdbf_579
	sete	%al
	xorl	%edx, %edx
	cmpl	$1, %r10d
	sete	%dl
	andl	%eax, %edx
	movl	$3, %eax
	subl	%edx, %eax
.Lhrdbf_579:
	movl	$1, 288(%rdi)
	movl	$0, (%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_585:
	leal	(%r10,%r10), %eax
	jmp	.Lhrdbf_599
	.p2align 4,,10
	.p2align 3
.Lhrdbf_590:
	movl	288(%rdi), %ecx
	pushq	%rbx
	leal	-1(%rcx), %ebx
	cmpl	$1, %ecx
	jbe	.Lhrdbf_597
	movl	$32, %r10d
	subl	$2, %ecx
	movq	%rdi, %rdx
	subl	%r8d, %r10d
	leaq	4(%rdi,%rcx,4), %r11
	.p2align 4,,10
	.p2align 3
.Lhrdbf_598:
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
	jne	.Lhrdbf_598
	movl	%ebx, %esi
	movl	%r8d, %ecx
	movl	(%rdi,%rsi,4), %edx
	shrl	%cl, %edx
	movl	%edx, (%rdi,%rsi,4)
	testl	%edx, %edx
	je	.Lhrdbf_624
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_624:
	movl	%ebx, 288(%rdi)
	popq	%rbx
	ret
.Lhrdbf_597:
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
.Lhrdbf_626:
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
	jbe	.Lhrdbf_636
	cmpl	$19, %r8d
	jbe	.Lhrdbf_626
.Lhrdbf_636:
	leaq	32977(%rdi), %r10
	leaq	33136(%rdi), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_634:
	movb	%cl, 14(%rsp)
	leal	-1(%r8), %r9d
	movq	%r10, %rax
	movb	$0, 15(%rsp)
	jmp	.Lhrdbf_628
	.p2align 4,,10
	.p2align 3
.Lhrdbf_630:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_629
.Lhrdbf_628:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_630
	leaq	14(%rsp), %rdx
	cmpq	%rsi, %rax
	jb	.Lhrdbf_631
	jmp	.Lhrdbf_629
	.p2align 4,,10
	.p2align 3
.Lhrdbf_632:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %rdi
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_629
	movzbl	1(%rdx), %ecx
	movq	%rdi, %rdx
.Lhrdbf_631:
	testb	%cl, %cl
	jne	.Lhrdbf_632
.Lhrdbf_629:
	movb	$0, (%rax)
	testl	%r9d, %r9d
	je	.Lhrdbf_625
	leal	-2(%r8), %eax
	movl	%r9d, %r8d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.Lhrdbf_634
.Lhrdbf_625:
	addq	$56, %rsp
	ret
	.size	hrdbf_local_fdec, .-hrdbf_local_fdec
	.p2align 4
	.type	hrdbf_app_exit, @function
hrdbf_app_exit:
.Lhrdbf_entry_hrdbf_app_exit:
	movl	$hrdbf_wa_tab, %r8d
	movl	$11, %r9d
	xorl	%edx, %edx
	movl	$3, %r10d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_654:
	movq	33176(%r8), %rdi
	xorl	%ecx, %ecx
	xorl	%esi, %esi
	movq	$0, 33144(%r8)
	movq	$0, 33152(%r8)
	movq	$0, 33160(%r8)
	movl	$0, 33168(%r8)
	movw	%cx, 33172(%r8)
	movw	%si, 33174(%r8)
	testq	%rdi, %rdi
	je	.Lhrdbf_645
	movq	33192(%r8), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_645
	movq	$0, 33176(%r8)
	movq	$0, 33192(%r8)
.Lhrdbf_645:
	movq	33184(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_648
	movq	33200(%r8), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_648
	movq	$0, 33184(%r8)
	movq	$0, 33200(%r8)
.Lhrdbf_648:
	xorl	%eax, %eax
	cmpb	$0, 32976(%r8)
	movq	$0, (%r8)
	movq	$0, 8(%r8)
	movl	$0, 16(%r8)
	movq	$0, 24(%r8)
	movw	%ax, 36(%r8)
	movb	$0, 40(%r8)
	movb	$1, 38(%r8)
	movb	$1, 39(%r8)
	movl	$0, 32960(%r8)
	je	.Lhrdbf_650
	movq	32968(%r8), %rdi
	movq	%r10, %rax
	movq	%rdx, %rsi
	syscall
	movb	$0, 32976(%r8)
	movq	$0, 32968(%r8)
.Lhrdbf_650:
	movq	32944(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_652
	movq	32952(%r8), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_652
	movq	$0, 32944(%r8)
	movq	$0, 32952(%r8)
.Lhrdbf_652:
	addq	$41520, %r8
	cmpq	$hrdbf_wa_tab+332160, %r8
	jne	.Lhrdbf_654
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
	je	.Lhrdbf_657
	.p2align 4,,10
	.p2align 3
.Lhrdbf_658:
	addq	$1, %rdx
	cmpb	$0, (%rsi,%rdx)
	jne	.Lhrdbf_658
.Lhrdbf_657:
	movl	$1, %eax
	movl	$2, %edi
	syscall
	call .Lhrdbf_entry_hrdbf_app_exit
	.size	hrdbf_app_fail, .-hrdbf_app_fail
	.section	.rodata
.Lhrdbf_C1:
	.string	" (errno "
	.text
	.p2align 4
	.type	hrdbf_local_ferr, @function
hrdbf_local_ferr:
.Lhrdbf_entry_hrdbf_local_ferr:
	leaq	32977(%rdi), %r11
	pushq	%rbx
	leaq	33136(%rdi), %rbx
	movq	%r11, %rax
	jmp	.Lhrdbf_662
	.p2align 4,,10
	.p2align 3
.Lhrdbf_664:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rsi
	cmpq	%rbx, %rax
	jnb	.Lhrdbf_663
.Lhrdbf_662:
	movzbl	(%rsi), %ecx
	testb	%cl, %cl
	jne	.Lhrdbf_664
.Lhrdbf_663:
	movb	$0, (%rax)
	movq	%r11, %rax
	jmp	.Lhrdbf_666
	.p2align 4,,10
	.p2align 3
.Lhrdbf_668:
	addq	$1, %rax
	cmpq	%rbx, %rax
	jnb	.Lhrdbf_667
.Lhrdbf_666:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_668
	cmpq	%rax, %rbx
	jbe	.Lhrdbf_667
	movl	$32, %esi
	movl	$.Lhrdbf_C1, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_669:
	movb	%sil, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%rbx, %rax
	jnb	.Lhrdbf_667
	movzbl	(%rcx), %esi
	testb	%sil, %sil
	jne	.Lhrdbf_669
.Lhrdbf_667:
	movq	%rdx, %rsi
	movb	$0, (%rax)
	negq	%rsi
	cmovs	%rdx, %rsi
	call .Lhrdbf_entry_hrdbf_local_fdec
	jmp	.Lhrdbf_670
	.p2align 4,,10
	.p2align 3
.Lhrdbf_672:
	addq	$1, %r11
	cmpq	%rbx, %r11
	jnb	.Lhrdbf_671
.Lhrdbf_670:
	cmpb	$0, (%r11)
	jne	.Lhrdbf_672
	cmpq	%r11, %rbx
	jbe	.Lhrdbf_671
	movb	$41, (%r11)
	addq	$1, %r11
.Lhrdbf_671:
	movb	$0, (%r11)
	popq	%rbx
	ret
	.size	hrdbf_local_ferr, .-hrdbf_local_ferr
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
	je	.Lhrdbf_685
	movabs	$4503599627370495, %rax
	andq	40(%rsp), %rax
	movq	%rdi, %rbx
	movq	%rax, 8(%rsp)
	testq	%r9, %r9
	je	.Lhrdbf_919
	btsq	$52, 8(%rsp)
	movq	8(%rsp), %rax
	movl	$2, %edi
	leal	-1075(%r9), %r15d
	subl	$735, %r9d
	movl	%eax, %ecx
	movl	%r9d, %r10d
	shrq	$32, %rax
.Lhrdbf_683:
	movl	%ecx, 48(%rsp)
	movl	$340, %esi
	xorl	%r8d, %r8d
	movl	%eax, 52(%rsp)
	movl	%edi, 336(%rsp)
	.p2align 4,,10
	.p2align 3
.Lhrdbf_688:
	leal	-1(%rdi), %eax
	leaq	48(%rsp), %rdx
	leaq	52(%rsp,%rax,4), %r11
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_689:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%r11, %rdx
	jne	.Lhrdbf_689
	testq	%rax, %rax
	je	.Lhrdbf_690
	movl	%edi, %edx
	movl	$1, %r8d
	addl	$1, %edi
	movl	%eax, 48(%rsp,%rdx,4)
.Lhrdbf_690:
	subl	$1, %esi
	jne	.Lhrdbf_688
	testb	%r8b, %r8b
	je	.Lhrdbf_692
	movl	%edi, 336(%rsp)
.Lhrdbf_692:
	movl	%r10d, %esi
	testl	%r9d, %r9d
	js	.Lhrdbf_693
	leaq	48(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	movl	336(%rsp), %eax
.Lhrdbf_694:
	xorl	%ebp, %ebp
	jmp	.Lhrdbf_698
	.p2align 4,,10
	.p2align 3
.Lhrdbf_699:
	cmpq	$80, %rbp
	je	.Lhrdbf_920
	leaq	48(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_divmod_1e9
	movl	%eax, 1264(%rsp,%rbp,4)
	movl	336(%rsp), %eax
	addq	$1, %rbp
.Lhrdbf_698:
	movl	%ebp, %r8d
	cmpl	$1, %eax
	jne	.Lhrdbf_699
	movl	48(%rsp), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_699
	testl	%ebp, %ebp
	jne	.Lhrdbf_921
	movl	16(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_684
	addl	$2, %eax
	cmpl	%eax, 36(%rsp)
	jnb	.Lhrdbf_922
.Lhrdbf_685:
	xorl	%eax, %eax
.Lhrdbf_677:
	addq	$2312, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_919:
	testq	%rax, %rax
	jne	.Lhrdbf_923
	movl	16(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_684
	addl	$2, %eax
	cmpl	%eax, 36(%rsp)
	jb	.Lhrdbf_685
	movl	$11824, %ecx
	leaq	2(%rdi), %rdx
	movw	%cx, (%rdi)
	movl	16(%rsp), %edi
	leal	-1(%rdi), %ecx
	leaq	3(%rbx,%rcx), %rcx
.Lhrdbf_687:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_687
	jmp	.Lhrdbf_677
.Lhrdbf_684:
	movl	36(%rsp), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_685
	movb	$48, (%rbx)
	movl	$1, %eax
	jmp	.Lhrdbf_677
.Lhrdbf_923:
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
	jmp	.Lhrdbf_683
.Lhrdbf_693:
	negl	%esi
	leaq	48(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shr_round
	movl	%eax, %r8d
	movl	336(%rsp), %eax
	cmpl	$1, %r8d
	jbe	.Lhrdbf_694
	testl	%eax, %eax
	je	.Lhrdbf_793
	leal	-1(%rax), %edx
	movq	%rdi, %rsi
	leaq	52(%rsp,%rdx,4), %rdi
	movl	$1, %edx
.Lhrdbf_697:
	movl	(%rsi), %ecx
	addq	$4, %rsi
	addq	%rcx, %rdx
	movl	%edx, -4(%rsi)
	shrq	$32, %rdx
	cmpq	%rdi, %rsi
	jne	.Lhrdbf_697
	testq	%rdx, %rdx
	je	.Lhrdbf_694
	leal	1(%rax), %edx
.Lhrdbf_696:
	movl	$1, 48(%rsp,%rax,4)
	movl	%edx, %eax
	movl	%edx, 336(%rsp)
	jmp	.Lhrdbf_694
.Lhrdbf_920:
	movl	$79, %r8d
.Lhrdbf_702:
	movl	%r8d, %eax
	movl	$1, %ecx
	movl	$3435973837, %r9d
	movl	1264(%rsp,%rax,4), %esi
.Lhrdbf_706:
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
	ja	.Lhrdbf_706
	leaq	1584(%rsp), %r13
	leal	-1(%r12), %ecx
	leaq	1585(%rsp), %rax
	movq	%rcx, %r11
	leal	-1(%r12,%r13), %esi
	addq	%rax, %rcx
	movq	%r13, %rax
	jmp	.Lhrdbf_708
.Lhrdbf_924:
	movl	%esi, %edx
	subl	%eax, %edx
	movzbl	960(%rsp,%rdx), %edx
.Lhrdbf_708:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_924
	testl	%r8d, %r8d
	je	.Lhrdbf_709
	leaq	1264(%rsp), %r14
	leal	-1(%r8), %eax
	movl	$3435973837, %r10d
	leaq	(%r14,%rax,4), %rbp
.Lhrdbf_711:
	movl	%r11d, %edi
	movl	0(%rbp), %edx
	addl	$9, %r11d
	movl	%r11d, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_710:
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
	jne	.Lhrdbf_710
	leaq	-4(%rbp), %rax
	cmpq	%r14, %rbp
	je	.Lhrdbf_925
	movq	%rax, %rbp
	jmp	.Lhrdbf_711
.Lhrdbf_925:
	leal	(%r8,%r8,8), %eax
	addl	%eax, %r12d
.Lhrdbf_709:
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
.Lhrdbf_713:
	leal	-1(%r8), %eax
	leaq	352(%rsp), %rcx
	leaq	356(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_714:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.Lhrdbf_714
	testq	%rax, %rax
	je	.Lhrdbf_715
	movl	%r8d, %edx
	movl	$1, %r9d
	addl	$1, %r8d
	movl	%eax, 352(%rsp,%rdx,4)
.Lhrdbf_715:
	subl	$1, %edi
	jne	.Lhrdbf_713
	testb	%r9b, %r9b
	je	.Lhrdbf_717
	movl	%r8d, 640(%rsp)
.Lhrdbf_717:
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
	je	.Lhrdbf_718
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
.Lhrdbf_719:
	leal	-1(%r11), %eax
	movq	%rdi, %rcx
	leaq	(%r8,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_720:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rsi, %rcx
	jne	.Lhrdbf_720
	testq	%rax, %rax
	je	.Lhrdbf_721
	movl	%r11d, %edx
	movl	%r9d, %ebp
	addl	$1, %r11d
	movl	%eax, 656(%rsp,%rdx,4)
.Lhrdbf_721:
	subl	$1, %r10d
	jne	.Lhrdbf_719
	testb	%bpl, %bpl
	je	.Lhrdbf_723
	movl	%r11d, 944(%rsp)
.Lhrdbf_723:
	leal	338(%r15), %esi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
.Lhrdbf_724:
	leaq	960(%rsp), %r8
	cmpl	$1, %r12d
	je	.Lhrdbf_761
	leal	1(%r12), %eax
	leaq	960(%rsp), %r8
	movq	%rbx, 24(%rsp)
	movl	$2, %r14d
	movl	%eax, 32(%rsp)
	leaq	1585(%rsp), %rbp
	movl	$1, %r15d
	movq	%r8, %rbx
.Lhrdbf_757:
	movl	%r15d, 4(%rsp)
	movq	%r13, %rdx
	xorl	%esi, %esi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_731:
	movzbl	(%rdx), %eax
	leaq	(%rsi,%rsi,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rsi
	cmpq	%rdx, %rbp
	jne	.Lhrdbf_731
	cmpb	$53, 0(%rbp)
	ja	.Lhrdbf_732
	je	.Lhrdbf_926
.Lhrdbf_733:
	movl	32(%rsp), %r10d
	movq	%r10, %rcx
	subq	%r14, %rcx
	cmpq	$9, %rsi
	ja	.Lhrdbf_927
.Lhrdbf_735:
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
	je	.Lhrdbf_739
	.p2align 4,,10
	.p2align 3
.Lhrdbf_738:
	leal	-1(%rdi), %eax
	movq	%rbx, %rcx
	leaq	964(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_740:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.Lhrdbf_740
	testq	%rax, %rax
	je	.Lhrdbf_741
	movl	%edi, %edx
	movl	$1, %r11d
	addl	$1, %edi
	movl	%eax, 960(%rsp,%rdx,4)
.Lhrdbf_741:
	addl	$1, %r9d
	cmpl	%r10d, %r9d
	jne	.Lhrdbf_738
	testb	%r11b, %r11b
	je	.Lhrdbf_739
	movl	%edi, 1248(%rsp)
.Lhrdbf_739:
	movl	%r10d, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	movl	1248(%rsp), %esi
	cmpl	944(%rsp), %esi
	je	.Lhrdbf_744
	jnb	.Lhrdbf_745
	cmpl	640(%rsp), %esi
	jne	.Lhrdbf_746
	movl	$-1, %ecx
	leal	-1(%rsi), %eax
	jmp	.Lhrdbf_753
	.p2align 4,,10
	.p2align 3
.Lhrdbf_756:
	movl	%eax, %edx
	subl	$1, %eax
	movl	352(%rsp,%rdx,4), %edi
	cmpl	%edi, 960(%rsp,%rdx,4)
	jne	.Lhrdbf_928
.Lhrdbf_753:
	cmpl	$-1, %eax
	jne	.Lhrdbf_756
.Lhrdbf_752:
	testb	$1, 8(%rsp)
	je	.Lhrdbf_908
.Lhrdbf_746:
	movl	%r14d, %eax
	addq	$1, %r15
	addq	$1, %r14
	addq	$1, %rbp
	cmpl	$17, %eax
	ja	.Lhrdbf_909
	cmpl	%r12d, %eax
	jb	.Lhrdbf_757
.Lhrdbf_909:
	movq	%rbx, %r8
	movq	24(%rsp), %rbx
.Lhrdbf_761:
	movl	$17, %eax
	cmpl	%eax, %r12d
	cmovbe	%r12d, %eax
	movl	%eax, 4(%rsp)
.Lhrdbf_759:
	movl	4(%rsp), %edi
	xorl	%edx, %edx
	xorl	%esi, %esi
.Lhrdbf_762:
	movzbl	0(%r13,%rdx), %eax
	leaq	(%rsi,%rsi,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rsi
	cmpl	%edx, %edi
	ja	.Lhrdbf_762
	movl	4(%rsp), %eax
	cmpl	%r12d, %eax
	jnb	.Lhrdbf_763
	cmpb	$53, 1584(%rsp,%rax)
	ja	.Lhrdbf_764
	jne	.Lhrdbf_763
	testb	$1, %sil
	jne	.Lhrdbf_764
	movl	4(%rsp), %eax
	addl	$1, %eax
	cmpl	%r12d, %eax
	jb	.Lhrdbf_765
	jmp	.Lhrdbf_763
	.p2align 4,,10
	.p2align 3
.Lhrdbf_929:
	addq	$1, %rax
	cmpl	%eax, %r12d
	jbe	.Lhrdbf_763
.Lhrdbf_765:
	cmpb	$48, 0(%r13,%rax)
	je	.Lhrdbf_929
.Lhrdbf_764:
	addq	$1, %rsi
.Lhrdbf_763:
	movabs	$-3689348814741910323, %r9
	xorl	%ecx, %ecx
.Lhrdbf_766:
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
	ja	.Lhrdbf_766
	cmpl	4(%rsp), %ecx
	jbe	.Lhrdbf_767
	leal	-340(%r12), %eax
	xorl	%ecx, %ecx
	movl	%eax, 20(%rsp)
	testl	%edi, %edi
	je	.Lhrdbf_771
	leal	-1(%rdi), %eax
	movl	%edi, %ecx
	movq	%rax, %rdx
	movzbl	960(%rsp,%rax), %eax
	movl	%edx, %edi
.Lhrdbf_767:
	xorl	%edx, %edx
	jmp	.Lhrdbf_769
.Lhrdbf_930:
	movl	%edi, %eax
	subl	%edx, %eax
	movzbl	960(%rsp,%rax), %eax
.Lhrdbf_769:
	movb	%al, 0(%r13,%rdx)
	addq	$1, %rdx
	cmpl	%ecx, %edx
	jb	.Lhrdbf_930
	cmpl	$1, %ecx
	jbe	.Lhrdbf_770
.Lhrdbf_931:
	leal	-1(%rcx), %edx
	cmpb	$48, 1584(%rsp,%rdx)
	movq	%rdx, %rax
	jne	.Lhrdbf_770
	movl	%eax, %ecx
.Lhrdbf_771:
	cmpl	$1, %ecx
	ja	.Lhrdbf_931
.Lhrdbf_770:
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
	jle	.Lhrdbf_932
	movl	%ecx, %esi
	cmpq	%rsi, %rax
	jge	.Lhrdbf_776
	cmpb	$52, 1584(%rsp,%rax)
	movl	%eax, %ecx
	jbe	.Lhrdbf_782
	leal	-1(%rax), %esi
	movq	%rsi, %rax
	addq	%r13, %rsi
	subl	%esi, %eax
	jmp	.Lhrdbf_779
.Lhrdbf_778:
	movb	$48, (%rsi)
	leaq	-1(%rsi), %r10
	cmpq	%rsi, %r13
	je	.Lhrdbf_933
	movq	%r10, %rsi
.Lhrdbf_779:
	movzbl	(%rsi), %r10d
	leal	(%rax,%rsi), %r11d
	cmpb	$57, %r10b
	je	.Lhrdbf_778
	movl	%r11d, %eax
	addl	$1, %r10d
	movb	%r10b, 1584(%rsp,%rax)
	jmp	.Lhrdbf_782
	.p2align 4,,10
	.p2align 3
.Lhrdbf_744:
	leal	-1(%rsi), %eax
	movl	%eax, %edx
	jmp	.Lhrdbf_749
	.p2align 4,,10
	.p2align 3
.Lhrdbf_751:
	movl	%edx, %ecx
	subl	$1, %edx
	movl	656(%rsp,%rcx,4), %edi
	cmpl	%edi, 960(%rsp,%rcx,4)
	jne	.Lhrdbf_934
.Lhrdbf_749:
	cmpl	$-1, %edx
	jne	.Lhrdbf_751
	xorl	%ecx, %ecx
	cmpl	%esi, 640(%rsp)
	je	.Lhrdbf_753
	jmp	.Lhrdbf_752
.Lhrdbf_926:
	testb	$1, %sil
	jne	.Lhrdbf_732
	cmpl	%r14d, %r12d
	jbe	.Lhrdbf_733
	movq	%r14, %rax
	jmp	.Lhrdbf_734
.Lhrdbf_935:
	addq	$1, %rax
	cmpl	%eax, %r12d
	jbe	.Lhrdbf_733
.Lhrdbf_734:
	cmpb	$48, 0(%r13,%rax)
	je	.Lhrdbf_935
.Lhrdbf_732:
	addq	$1, %rsi
	jmp	.Lhrdbf_733
.Lhrdbf_927:
	movq	%rsi, %rdx
	movl	$1, %r9d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_736:
	movabs	$-3689348814741910323, %rax
	movq	%rdx, %rdi
	addl	$1, %r9d
	mulq	%rdx
	shrq	$3, %rdx
	cmpq	$99, %rdi
	ja	.Lhrdbf_736
	cmpl	%r9d, 4(%rsp)
	jnb	.Lhrdbf_735
	movabs	$-3689348814741910323, %rax
	movq	%r10, %rcx
	mulq	%rsi
	subq	%r15, %rcx
	movq	%rdx, %rsi
	shrq	$3, %rsi
	jmp	.Lhrdbf_735
.Lhrdbf_934:
	jnb	.Lhrdbf_750
	movl	$-1, %ecx
	cmpl	640(%rsp), %esi
	je	.Lhrdbf_753
	jmp	.Lhrdbf_746
.Lhrdbf_928:
	jnb	.Lhrdbf_755
	cmpl	$1, %ecx
	je	.Lhrdbf_908
.Lhrdbf_755:
	testl	%ecx, %ecx
	jne	.Lhrdbf_746
	jmp	.Lhrdbf_752
.Lhrdbf_745:
	cmpl	640(%rsp), %esi
	jne	.Lhrdbf_917
	movl	$1, %ecx
	leal	-1(%rsi), %eax
	jmp	.Lhrdbf_753
.Lhrdbf_917:
	jnb	.Lhrdbf_746
.Lhrdbf_908:
	movq	%rbx, %r8
	movq	24(%rsp), %rbx
	jmp	.Lhrdbf_759
.Lhrdbf_750:
	cmpl	640(%rsp), %esi
	jne	.Lhrdbf_917
	movl	$1, %ecx
	jmp	.Lhrdbf_753
.Lhrdbf_936:
	leal	-1(%rcx), %esi
	cmpb	$48, 1584(%rsp,%rsi)
	movq	%rsi, %rax
	jne	.Lhrdbf_916
	movl	%eax, %ecx
.Lhrdbf_782:
	cmpl	$1, %ecx
	jne	.Lhrdbf_936
.Lhrdbf_781:
	xorl	%eax, %eax
	movl	$0, %esi
	cmpb	$48, 1584(%rsp)
	movl	$1, %ecx
	cmovne	%r8, %rax
	cmove	%esi, %edx
	jmp	.Lhrdbf_774
	.p2align 4,,10
	.p2align 3
.Lhrdbf_718:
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
.Lhrdbf_726:
	leal	-1(%r11), %eax
	movq	%rdi, %rcx
	leaq	(%r8,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_727:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.Lhrdbf_727
	testq	%rax, %rax
	je	.Lhrdbf_728
	movl	%r11d, %edx
	movl	$1, %r9d
	addl	$1, %r11d
	movl	%eax, 656(%rsp,%rdx,4)
.Lhrdbf_728:
	subl	$1, %r10d
	jne	.Lhrdbf_726
	testb	%r9b, %r9b
	je	.Lhrdbf_730
	movl	%r11d, 944(%rsp)
.Lhrdbf_730:
	movl	%ebp, %esi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	jmp	.Lhrdbf_724
.Lhrdbf_776:
	cmpl	$1, %ecx
	je	.Lhrdbf_781
.Lhrdbf_916:
	movq	%r8, %rax
.Lhrdbf_774:
	movl	20(%rsp), %r14d
	movl	$1, %r8d
	leal	1(%r14), %esi
	testl	%r14d, %r14d
	movslq	%esi, %rsi
	cmovs	%r8, %rsi
.Lhrdbf_783:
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
	jg	.Lhrdbf_685
	testl	%edx, %edx
	jne	.Lhrdbf_937
	movq	%rbx, %rsi
	movl	$1, %eax
.Lhrdbf_785:
	movl	20(%rsp), %edi
	testl	%edi, %edi
	js	.Lhrdbf_786
	leal	1(%rdi), %eax
	xorl	%esi, %esi
	movslq	%eax, %r9
.Lhrdbf_788:
	leal	(%rdx,%rsi), %edi
	movl	$48, %r8d
	cmpl	%ecx, %esi
	jnb	.Lhrdbf_787
	movzbl	0(%r13,%rsi), %r8d
.Lhrdbf_787:
	addq	$1, %rsi
	movb	%r8b, (%rbx,%rdi)
	cmpq	%rsi, %r9
	jne	.Lhrdbf_788
	addl	%edx, %eax
.Lhrdbf_789:
	movl	16(%rsp), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_677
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
	jmp	.Lhrdbf_791
.Lhrdbf_811:
	movl	%eax, %edx
.Lhrdbf_791:
	movl	$48, %r8d
	testq	%rsi, %rsi
	js	.Lhrdbf_790
	leal	(%r9,%rdx), %eax
	cmpl	%ecx, %eax
	jnb	.Lhrdbf_790
	movzbl	0(%r13,%rsi), %r8d
.Lhrdbf_790:
	leal	1(%rdx), %eax
	movb	%r8b, (%rbx,%rdx)
	addq	$1, %rsi
	cmpl	%r10d, %eax
	jne	.Lhrdbf_811
	movl	16(%rsp), %eax
	addl	%edi, %eax
	jmp	.Lhrdbf_677
.Lhrdbf_932:
	jne	.Lhrdbf_773
	cmpb	$52, 1584(%rsp)
	jbe	.Lhrdbf_773
	negl	%esi
	movb	$49, 1584(%rsp)
	movq	%r8, %rax
	movl	$1, %ecx
	movl	%esi, 20(%rsp)
	jmp	.Lhrdbf_774
.Lhrdbf_773:
	xorl	%edx, %edx
	xorl	%eax, %eax
	movl	$1, %esi
	movl	$1, %ecx
	movb	$48, 1584(%rsp)
	movl	$0, 20(%rsp)
	jmp	.Lhrdbf_783
.Lhrdbf_937:
	movb	$45, (%rbx)
	leaq	1(%rbx), %rsi
	movl	$2, %eax
	jmp	.Lhrdbf_785
.Lhrdbf_921:
	subl	$1, %r8d
	jmp	.Lhrdbf_702
.Lhrdbf_922:
	movl	16(%rsp), %edi
	movl	$11824, %edx
	movw	%dx, (%rbx)
	leaq	2(%rbx), %rdx
	leal	-1(%rdi), %ecx
	leaq	3(%rbx,%rcx), %rcx
.Lhrdbf_705:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.Lhrdbf_705
	jmp	.Lhrdbf_677
.Lhrdbf_786:
	movb	$48, (%rsi)
	jmp	.Lhrdbf_789
.Lhrdbf_793:
	movl	$1, %edx
	jmp	.Lhrdbf_696
.Lhrdbf_933:
	movb	$49, 1584(%rsp)
	movl	%r9d, 20(%rsp)
	jmp	.Lhrdbf_782
	.size	hrdbf_fmt_harbour.part.0, .-hrdbf_fmt_harbour.part.0
	.p2align 4
	.type	hrdbf_write_number_double.part.0, @function
hrdbf_write_number_double.part.0:
.Lhrdbf_entry_hrdbf_write_number_double.part.0:
	movzbl	13(%rsi), %edx
	movl	$4, %eax
	cmpb	$17, %dl
	ja	.Lhrdbf_945
	pushq	%rbp
	pushq	%rbx
	movq	%rsi, %rbx
	subq	$408, %rsp
	cmpb	12(%rsi), %dl
	jnb	.Lhrdbf_938
	movq	%rdi, %rbp
	movl	$400, %esi
	movq	%rsp, %rdi
	call .Lhrdbf_entry_hrdbf_fmt_harbour.part.0
	movl	%eax, %r9d
	movl	$5, %eax
	testl	%r9d, %r9d
	je	.Lhrdbf_938
	movzwl	14(%rbx), %ecx
	movzbl	12(%rbx), %edx
	movq	%rsp, %r8
	movq	%rbp, %rdi
	movzbl	11(%rbx), %esi
	call .Lhrdbf_entry_hrdbf_local_put_number.isra.0
.Lhrdbf_938:
	addq	$408, %rsp
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_945:
	ret
	.size	hrdbf_write_number_double.part.0, .-hrdbf_write_number_double.part.0
	.p2align 4
	.type	hrdbf_local_ddec, @function
hrdbf_local_ddec:
.Lhrdbf_entry_hrdbf_local_ddec:
	subq	$56, %rsp
	xorl	%r8d, %r8d
	movabs	$-3689348814741910323, %r9
	.p2align 4,,10
	.p2align 3
.Lhrdbf_949:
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
	jbe	.Lhrdbf_959
	cmpl	$19, %r8d
	jbe	.Lhrdbf_949
.Lhrdbf_959:
	leaq	32778(%rdi), %r10
	leaq	32937(%rdi), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_957:
	movb	%cl, 14(%rsp)
	leal	-1(%r8), %r9d
	movq	%r10, %rax
	movb	$0, 15(%rsp)
	jmp	.Lhrdbf_951
	.p2align 4,,10
	.p2align 3
.Lhrdbf_953:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_952
.Lhrdbf_951:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_953
	leaq	14(%rsp), %rdx
	cmpq	%rsi, %rax
	jb	.Lhrdbf_954
	jmp	.Lhrdbf_952
	.p2align 4,,10
	.p2align 3
.Lhrdbf_955:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %rdi
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_952
	movzbl	1(%rdx), %ecx
	movq	%rdi, %rdx
.Lhrdbf_954:
	testb	%cl, %cl
	jne	.Lhrdbf_955
.Lhrdbf_952:
	movb	$0, (%rax)
	testl	%r9d, %r9d
	je	.Lhrdbf_948
	leal	-2(%r8), %eax
	movl	%r9d, %r8d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.Lhrdbf_957
.Lhrdbf_948:
	addq	$56, %rsp
	ret
	.size	hrdbf_local_ddec, .-hrdbf_local_ddec
	.p2align 4
	.type	hrdbf_local_dname, @function
hrdbf_local_dname:
.Lhrdbf_entry_hrdbf_local_dname:
	xorl	%r8d, %r8d
	movl	$63, %r9d
	leaq	32937(%rdi), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_967:
	movl	%r8d, %eax
	movzbl	(%rsi,%rax), %ecx
	testb	%cl, %cl
	je	.Lhrdbf_966
	leal	-32(%rcx), %eax
	cmpb	$95, %al
	leaq	32778(%rdi), %rax
	cmovnb	%r9d, %ecx
	jmp	.Lhrdbf_969
	.p2align 4,,10
	.p2align 3
.Lhrdbf_971:
	addq	$1, %rax
	cmpq	%rax, %rdx
	jbe	.Lhrdbf_970
.Lhrdbf_969:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_971
	cmpq	%rdx, %rax
	jnb	.Lhrdbf_970
	movb	%cl, (%rax)
	addq	$1, %rax
.Lhrdbf_970:
	addl	$1, %r8d
	movb	$0, (%rax)
	cmpl	$11, %r8d
	jne	.Lhrdbf_967
.Lhrdbf_966:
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
.Lhrdbf_976:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_976
	movq	%rax, %rbx
	testq	%rax, %rax
	js	.Lhrdbf_1033
	movl	$8, %r8d
	xorl	%esi, %esi
	movl	$2, %edx
	movq	%rbx, %rdi
	movq	%r8, %rax
	syscall
	movq	%rax, %r13
	testq	%rax, %rax
	js	.Lhrdbf_979
	leaq	-2048(%rax), %rax
	cmpq	$67106816, %rax
	ja	.Lhrdbf_1037
	cmpl	$1, %r12d
	movq	%r13, %rax
	sbbq	%rcx, %rcx
	cqto
	andl	$512, %ecx
	addq	$512, %rcx
	idivq	%rcx
	movq	%rdx, %r15
	testq	%rdx, %rdx
	jne	.Lhrdbf_984
	movq	%r8, %rax
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_985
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
	jb	.Lhrdbf_986
	movq	$0, 32(%rbp)
.Lhrdbf_987:
	movq	$0, 48(%rbp)
	jmp	.Lhrdbf_1030
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1037:
	movl	$3, %eax
	movq	%rsi, %rdx
.Lhrdbf_1036:
	syscall
	movl	$1, %r8d
	testq	%rax, %rax
	js	.Lhrdbf_1031
.Lhrdbf_982:
	movq	32(%rbp), %r10
	movq	$0, 0(%rbp)
	movq	$0, 8(%rbp)
	movq	$0, 16(%rbp)
	movq	$0, 24(%rbp)
	testq	%r10, %r10
	je	.Lhrdbf_1004
	movl	$11, %r9d
	movq	48(%rbp), %rsi
	xorl	%edx, %edx
	movq	%r10, %rdi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1005
	movq	40(%rbp), %rdi
	movq	$0, 32(%rbp)
	movq	$0, 48(%rbp)
	testq	%rdi, %rdi
	je	.Lhrdbf_975
	movq	56(%rbp), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1033
.Lhrdbf_1032:
	movq	$0, 40(%rbp)
	movq	$0, 56(%rbp)
.Lhrdbf_975:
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
.Lhrdbf_1005:
	movq	40(%rbp), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1033
	movq	56(%rbp), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1033
	movq	$0, 40(%rbp)
	movq	$0, 56(%rbp)
.Lhrdbf_1033:
	movl	$7, %r8d
	jmp	.Lhrdbf_975
	.p2align 4,,10
	.p2align 3
.Lhrdbf_979:
	movl	$3, %eax
	movq	%rsi, %rdx
	syscall
	movl	$7, %r8d
	jmp	.Lhrdbf_982
.Lhrdbf_985:
	movl	$3, %eax
	syscall
	movl	$7, %r8d
	jmp	.Lhrdbf_982
.Lhrdbf_991:
	movl	$3, %eax
	movq	%r9, %rsi
	movq	%r9, %rdx
	syscall
.Lhrdbf_1031:
	movl	$7, %r8d
	jmp	.Lhrdbf_982
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1004:
	movq	40(%rbp), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_975
	movq	56(%rbp), %rsi
	movl	$11, %eax
	movq	%r10, %rdx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_1032
	jmp	.Lhrdbf_1033
	.p2align 4,,10
	.p2align 3
.Lhrdbf_984:
	movl	$3, %eax
	movq	%rsi, %rdx
	jmp	.Lhrdbf_1036
	.p2align 4,,10
	.p2align 3
.Lhrdbf_986:
	movq	%rax, 32(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.Lhrdbf_987
	movq	48(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	movq	%rbx, %rdi
	testq	%rdx, %rdx
	jne	.Lhrdbf_988
	jmp	.Lhrdbf_989
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1038:
	movq	32(%rbp), %rsi
.Lhrdbf_988:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_990
	testq	%rax, %rax
	jle	.Lhrdbf_991
	addq	%rax, %r8
.Lhrdbf_990:
	movq	48(%rbp), %rdx
	cmpq	%r8, %rdx
	ja	.Lhrdbf_1038
	movq	%rdi, %rbx
.Lhrdbf_989:
	leaq	31(%rsp), %rsi
	xorl	%r8d, %r8d
	movl	$1, %edx
	movq	%rbx, %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_992:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_992
	movq	%rdi, %rbx
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.Lhrdbf_993
	cmpl	$1, %r12d
	movl	16(%r14), %esi
	movq	48(%rbp), %rax
	sbbq	%rcx, %rcx
	andl	$512, %ecx
	leaq	0(,%rsi,8), %r15
	addq	$512, %rcx
	cmpq	$8388608, %rsi
	ja	.Lhrdbf_995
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
	jb	.Lhrdbf_996
	movq	$0, 40(%rbp)
.Lhrdbf_997:
	movq	$0, 56(%rbp)
.Lhrdbf_1030:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
	syscall
	movl	$8, %r8d
	testq	%rax, %rax
	jns	.Lhrdbf_982
	jmp	.Lhrdbf_1031
.Lhrdbf_995:
	movl	$3, %eax
	movq	%r13, %rsi
	movq	%r13, %rdx
	syscall
	movl	$4, %r8d
	testq	%rax, %rax
	jns	.Lhrdbf_982
	jmp	.Lhrdbf_1031
.Lhrdbf_993:
	movl	$3, %eax
	movq	%r8, %rsi
	movq	%r8, %rdx
	syscall
	movl	$7, %r8d
	jmp	.Lhrdbf_982
.Lhrdbf_996:
	movq	%rax, 40(%rbp)
	testq	%rax, %rax
	je	.Lhrdbf_997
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
	je	.Lhrdbf_1001
	cmpl	$5, %r8d
	jne	.Lhrdbf_1036
	syscall
	movl	$3, %r8d
	testq	%rax, %rax
	jns	.Lhrdbf_982
	jmp	.Lhrdbf_1031
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1001:
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_975
	jmp	.Lhrdbf_1031
	.size	hrntx_file_open.part.0, .-hrntx_file_open.part.0
	.section	.rodata
.Lhrdbf_C2:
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
	movzbl	.Lhrdbf_C2(%rax), %ecx
	leaq	32778(%rdi), %rax
	addq	$32937, %rdi
	movq	%rax, %rdx
	movb	%cl, 14(%rsp)
	jmp	.Lhrdbf_1040
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1042:
	addq	$1, %rdx
	cmpq	%rdi, %rdx
	jnb	.Lhrdbf_1041
.Lhrdbf_1040:
	cmpb	$0, (%rdx)
	jne	.Lhrdbf_1042
	leaq	14(%rsp), %r8
	cmpq	%rdi, %rdx
	jb	.Lhrdbf_1043
	jmp	.Lhrdbf_1041
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1045:
	movb	%cl, (%rdx)
	addq	$1, %rdx
	leaq	1(%r8), %r9
	cmpq	%rdi, %rdx
	jnb	.Lhrdbf_1041
	movzbl	1(%r8), %ecx
	movq	%r9, %r8
.Lhrdbf_1043:
	testb	%cl, %cl
	jne	.Lhrdbf_1045
.Lhrdbf_1041:
	andl	$15, %esi
	movb	$0, (%rdx)
	movzbl	.Lhrdbf_C2(%rsi), %edx
	movb	%dl, 14(%rsp)
	jmp	.Lhrdbf_1047
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1049:
	addq	$1, %rax
	cmpq	%rdi, %rax
	jnb	.Lhrdbf_1048
.Lhrdbf_1047:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_1049
	leaq	14(%rsp), %rdx
	cmpq	%rdi, %rax
	jb	.Lhrdbf_1050
	jmp	.Lhrdbf_1048
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1051:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rdi, %rax
	jnb	.Lhrdbf_1048
.Lhrdbf_1050:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.Lhrdbf_1051
.Lhrdbf_1048:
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
	je	.Lhrdbf_1060
	movl	16(%rdi), %eax
	movq	$1, 24(%rdi)
	testl	%eax, %eax
	sete	%al
	movb	%al, 39(%rdi)
	movb	%al, 38(%rdi)
	xorl	%eax, %eax
.Lhrdbf_1060:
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
	je	.Lhrdbf_1063
	xorl	%r8d, %r8d
	testq	%rsi, %rsi
	je	.Lhrdbf_1063
	movb	$0, 38(%rdi)
	movq	24(%rdi), %rdx
	jle	.Lhrdbf_1065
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
.Lhrdbf_1067:
	movl	$1, %edx
	testl	%edi, %edi
	jne	.Lhrdbf_1077
	movb	%dl, 39(%rax)
	xorl	%r8d, %r8d
.Lhrdbf_1063:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1065:
	movq	%rsi, %rcx
	negq	%rcx
	cmpq	%rcx, %rdx
	ja	.Lhrdbf_1068
	xorl	%edx, %edx
	movq	$1, 24(%rdi)
	xorl	%r8d, %r8d
	movb	$1, 38(%rdi)
	movb	%dl, 39(%rax)
	jmp	.Lhrdbf_1063
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1077:
	cmpq	%rdi, 24(%rax)
	seta	%dl
	xorl	%r8d, %r8d
	movb	%dl, 39(%rax)
	jmp	.Lhrdbf_1063
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1068:
	addq	%rsi, %rdx
	movq	%rdx, 24(%rdi)
	movl	16(%rdi), %edi
	jmp	.Lhrdbf_1067
	.size	hrdbf_skip, .-hrdbf_skip
	.p2align 4
	.globl	hrdbf_get
	.type	hrdbf_get, @function
hrdbf_get:
.Lhrdbf_entry_hrdbf_get:
	endbr64
	movl	$85, %eax
	movb	$0, 28(%rdx)
	movl	$6, %r8d
	movw	%ax, (%rdx)
	movb	$0, 2(%rdx)
	movq	$0, 8(%rdx)
	movq	$0, 16(%rdx)
	movl	$0, 24(%rdx)
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_1157
	testl	%esi, %esi
	je	.Lhrdbf_1158
	movq	%rdx, %rcx
	movzwl	36(%rdi), %edx
	movq	%rdi, %rax
	cmpl	%esi, %edx
	jb	.Lhrdbf_1158
	leal	-1(%rsi), %edx
	salq	$4, %rdx
	addq	%rdi, %rdx
	movzbl	53(%rdx), %r8d
	movb	%r8b, (%rcx)
	movzbl	54(%rdx), %edi
	movb	%dil, 1(%rcx)
	movzbl	55(%rdx), %r9d
	movb	%r9b, 2(%rcx)
	movq	24(%rax), %rsi
	movl	16(%rax), %r10d
	cmpq	%r10, %rsi
	ja	.Lhrdbf_1158
	movzwl	34(%rax), %r10d
	subq	$1, %rsi
	movzwl	56(%rdx), %edx
	imulq	%r10, %rsi
	movzwl	32(%rax), %r10d
	addq	%r10, %rdx
	addq	%rdx, %rsi
	addq	(%rax), %rsi
	cmpb	$67, %r8b
	je	.Lhrdbf_1161
	cmpb	$78, %r8b
	je	.Lhrdbf_1162
	movzbl	(%rsi), %eax
	cmpb	$68, %r8b
	je	.Lhrdbf_1163
	movl	%eax, %edx
	andl	$-33, %edx
	cmpb	$84, %dl
	je	.Lhrdbf_1104
	cmpb	$89, %dl
	je	.Lhrdbf_1104
	movl	%eax, %edx
	andl	$-9, %edx
	cmpb	$102, %dl
	je	.Lhrdbf_1158
	subl	$32, %eax
	movl	$5, %r8d
	cmpb	$46, %al
	ja	.Lhrdbf_1157
	movabs	$-70645769568258, %rdx
	btq	%rax, %rdx
	jc	.Lhrdbf_1157
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1158:
	xorl	%r8d, %r8d
.Lhrdbf_1157:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1104:
	xorl	%r8d, %r8d
	movb	$1, 28(%rcx)
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1161:
	movq	%rsi, 8(%rcx)
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1157
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1162:
	testl	%edi, %edi
	je	.Lhrdbf_1158
	movq	%rsi, %rdx
	xorl	%eax, %eax
	jmp	.Lhrdbf_1083
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1084:
	addl	$1, %eax
	addq	$1, %rdx
	cmpl	%eax, %edi
	je	.Lhrdbf_1158
.Lhrdbf_1083:
	movzbl	(%rdx), %r8d
	cmpb	$32, %r8b
	je	.Lhrdbf_1084
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	jmp	.Lhrdbf_1086
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1110:
	movl	%edx, %edi
.Lhrdbf_1086:
	cmpl	%edi, %eax
	jnb	.Lhrdbf_1085
	leal	-1(%rdi), %r10d
	cmpb	$32, (%rsi,%r10)
	movq	%r10, %rdx
	je	.Lhrdbf_1110
	leal	-43(%r8), %edx
	andl	$253, %edx
	jne	.Lhrdbf_1130
	cmpb	$45, %r8b
	sete	%dl
.Lhrdbf_1108:
	movabs	$-9223372036854775808, %rbp
	movl	%edx, %r12d
	addl	$1, %eax
	andl	$1, %r12d
	testb	%dl, %dl
	movabs	$9223372036854775807, %rdx
	cmove	%rdx, %rbp
.Lhrdbf_1088:
	cmpl	%eax, %edi
	jbe	.Lhrdbf_1115
	movl	%eax, %edx
	movzbl	(%rsi,%rdx), %r8d
.Lhrdbf_1107:
	addl	$1, %eax
	xorl	%edx, %edx
	xorl	%r13d, %r13d
	xorl	%r11d, %r11d
	movq	%rax, %r10
	addq	%rax, %rsi
	xorl	%ebx, %ebx
	movabs	$-3689348814741910323, %r14
	subl	%esi, %r10d
	jmp	.Lhrdbf_1092
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1164:
	testl	%ebx, %ebx
	jne	.Lhrdbf_1131
	movl	$1, %ebx
.Lhrdbf_1089:
	leal	(%r10,%rsi), %eax
	cmpl	%eax, %edi
	jbe	.Lhrdbf_1091
	movzbl	(%rsi), %r8d
	addq	$1, %rsi
.Lhrdbf_1092:
	movzbl	%r8b, %eax
	cmpb	$46, %r8b
	je	.Lhrdbf_1164
.Lhrdbf_1131:
	subl	$48, %eax
	cmpl	$9, %eax
	ja	.Lhrdbf_1115
	movl	%eax, %r15d
	movq	%rbp, %rdx
	subq	%r15, %rdx
	movq	%rdx, %rax
	mulq	%r14
	shrq	$3, %rdx
	cmpq	%r11, %rdx
	jb	.Lhrdbf_1121
	leaq	(%r11,%r11,4), %rax
	movl	$1, %edx
	leaq	-48(%r8,%rax,2), %r11
	testl	%ebx, %ebx
	je	.Lhrdbf_1089
	addl	$1, %r13d
	movl	%ebx, %edx
	jmp	.Lhrdbf_1089
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1163:
	leaq	8(%rsi), %rdx
	movq	%rsi, %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1101:
	cmpb	$32, (%rax)
	jne	.Lhrdbf_1123
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1101
	jmp	.Lhrdbf_1158
.Lhrdbf_1123:
	xorl	%r9d, %r9d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1100:
	movzbl	(%rsi), %eax
	leal	-48(%rax), %edi
	cmpb	$9, %dil
	ja	.Lhrdbf_1124
	leal	(%r9,%r9,4), %edi
	addq	$1, %rsi
	leal	-48(%rax,%rdi,2), %r9d
	cmpq	%rdx, %rsi
	jne	.Lhrdbf_1100
	movl	%r9d, %esi
	movl	$5, %r8d
	imulq	$1374389535, %rsi, %rdx
	shrq	$37, %rdx
	movl	%edx, %eax
	imulq	$1374389535, %rax, %rax
	shrq	$37, %rax
	imull	$100, %eax, %edi
	movl	%edx, %eax
	imull	$100, %edx, %edx
	subl	%edi, %eax
	movl	%r9d, %edi
	subl	%edx, %edi
	leal	-1(%rax), %edx
	cmpl	$9999, %r9d
	jbe	.Lhrdbf_1157
	cmpl	$11, %edx
	ja	.Lhrdbf_1157
	testl	%edi, %edi
	je	.Lhrdbf_1157
	movzbl	hrdbf_local_days.1(%rdx), %r10d
	cmpl	$2, %eax
	je	.Lhrdbf_1165
.Lhrdbf_1102:
	movl	$5, %r8d
	cmpl	%r10d, %edi
	ja	.Lhrdbf_1157
	movl	%r9d, 24(%rcx)
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1157
.Lhrdbf_1091:
	movl	$5, %r8d
	testl	%edx, %edx
	je	.Lhrdbf_1078
	cmpl	%r13d, %r9d
	jb	.Lhrdbf_1078
	leal	1(%r13), %eax
	jbe	.Lhrdbf_1093
	movabs	$922337203685477580, %rsi
	cmpq	%rsi, %r11
	jbe	.Lhrdbf_1094
	jmp	.Lhrdbf_1121
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1095:
	cmpq	%rsi, %r11
	ja	.Lhrdbf_1121
.Lhrdbf_1094:
	leaq	(%r11,%r11,4), %r11
	movl	%eax, %edx
	addl	$1, %eax
	addq	%r11, %r11
	cmpl	%edx, %r9d
	jne	.Lhrdbf_1095
	testl	%r12d, %r12d
	jne	.Lhrdbf_1106
.Lhrdbf_1097:
	movq	%r11, %rax
.Lhrdbf_1098:
	movq	%rax, 16(%rcx)
	xorl	%r8d, %r8d
.Lhrdbf_1078:
	popq	%rbx
	movl	%r8d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_1121:
	movl	$4, %r8d
	jmp	.Lhrdbf_1078
.Lhrdbf_1085:
	je	.Lhrdbf_1080
	movabs	$9223372036854775807, %rbp
	movl	%eax, %edx
	xorl	%r12d, %r12d
	movzbl	(%rsi,%rdx), %edx
	leal	-43(%rdx), %r8d
	andl	$253, %r8d
	jne	.Lhrdbf_1088
	cmpb	$45, %dl
	sete	%dl
	jmp	.Lhrdbf_1108
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1080:
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1078
.Lhrdbf_1115:
	movl	$5, %r8d
	jmp	.Lhrdbf_1078
.Lhrdbf_1130:
	movabs	$9223372036854775807, %rbp
	xorl	%r12d, %r12d
	jmp	.Lhrdbf_1107
.Lhrdbf_1124:
	movl	$5, %r8d
	jmp	.Lhrdbf_1157
.Lhrdbf_1165:
	movl	$3518437209, %eax
	imulq	%rax, %rsi
	shrq	$45, %rsi
	testb	$3, %sil
	jne	.Lhrdbf_1102
	movl	$100, %r8d
	movl	%esi, %eax
	xorl	%edx, %edx
	divl	%r8d
	testl	%edx, %edx
	jne	.Lhrdbf_1103
	movl	$400, %r8d
	movl	%esi, %eax
	xorl	%edx, %edx
	divl	%r8d
	testl	%edx, %edx
	jne	.Lhrdbf_1102
.Lhrdbf_1103:
	addl	$1, %r10d
	jmp	.Lhrdbf_1102
.Lhrdbf_1093:
	testl	%r12d, %r12d
	je	.Lhrdbf_1097
	movl	$1, %edx
	movq	%r11, %rax
	salq	$63, %rdx
	cmpq	%rdx, %r11
	je	.Lhrdbf_1098
.Lhrdbf_1106:
	movq	%r11, %rax
	negq	%rax
	jmp	.Lhrdbf_1098
	.size	hrdbf_get, .-hrdbf_get
	.section	.rodata
.Lhrdbf_C3:
	.byte 104,98,99,58,32,68,66,70,32,110,111,32,119,111,114,107,97,114,101,97,32,105,115,32,111,112,101,110,10,0
	.section	.rodata
	.align 8
.Lhrdbf_C4:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,100,101,99,111,100,105,110,103,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C5:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_app_get_ord, @function
hrdbf_app_get_ord:
.Lhrdbf_entry_hrdbf_app_get_ord:
	pushq	%rbx
	subq	$288, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41520, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_1183
	testq	%rdi, %rdi
	jle	.Lhrdbf_1178
	leaq	hrdbf_wa_tab(%rax), %r8
	movzwl	36(%r8), %eax
	cmpq	%rdi, %rax
	jge	.Lhrdbf_1184
.Lhrdbf_1178:
	movl	$1, %eax
	xorl	%edx, %edx
.Lhrdbf_1168:
	addq	$288, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1184:
	movq	%rsi, %rbx
	movq	%rsp, %rdx
	movl	%edi, %esi
	movq	%r8, %rdi
	call .Lhrdbf_entry_hrdbf_get
	testl	%eax, %eax
	jne	.Lhrdbf_1185
	movzbl	(%rsp), %eax
	cmpb	$67, %al
	je	.Lhrdbf_1186
	cmpb	$78, %al
	je	.Lhrdbf_1187
	cmpb	$68, %al
	je	.Lhrdbf_1188
	movzbl	28(%rsp), %edx
	addq	$288, %rsp
	movl	$3, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1186:
	movq	8(%rsp), %rdi
	movzbl	1(%rsp), %esi
	testq	%rdi, %rdi
	je	.Lhrdbf_1189
.Lhrdbf_1171:
	call	*%rbx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.Lhrdbf_1190
	addq	$288, %rsp
	movl	$4, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1187:
	movzbl	2(%rsp), %eax
	movzbl	1(%rsp), %edx
	salq	$8, %rax
	salq	$16, %rdx
	orq	%rdx, %rax
	movq	16(%rsp), %rdx
	orq	$12, %rax
	jmp	.Lhrdbf_1168
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1188:
	movl	24(%rsp), %edx
	movl	$11, %eax
	jmp	.Lhrdbf_1168
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1189:
	leaq	32(%rsp), %rax
	leaq	(%rax,%rsi), %rdx
	testq	%rsi, %rsi
	je	.Lhrdbf_1174
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1173:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1173
.Lhrdbf_1174:
	leaq	32(%rsp), %rdi
	jmp	.Lhrdbf_1171
.Lhrdbf_1183:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_1185:
	movl	$.Lhrdbf_C4, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_1190:
	movl	$.Lhrdbf_C5, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_get_ord, .-hrdbf_app_get_ord
	.p2align 4
	.globl	hrdbf_deleted
	.type	hrdbf_deleted, @function
hrdbf_deleted:
.Lhrdbf_entry_hrdbf_deleted:
	endbr64
	cmpb	$0, 40(%rdi)
	movl	$6, %eax
	je	.Lhrdbf_1191
	movq	24(%rdi), %rax
	movl	16(%rdi), %ecx
	xorl	%edx, %edx
	cmpq	%rcx, %rax
	ja	.Lhrdbf_1193
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	(%rdi), %rax
	cmpb	$42, (%rax,%rdx)
	sete	%dl
.Lhrdbf_1193:
	movb	%dl, (%rsi)
	xorl	%eax, %eax
.Lhrdbf_1191:
	ret
	.size	hrdbf_deleted, .-hrdbf_deleted
	.section	.rodata
	.align 8
.Lhrdbf_C6:
	.string	"' numeric content overflows int64"
	.align 8
.Lhrdbf_C7:
	.string	"' content is not valid for its type"
	.align 8
.Lhrdbf_C8:
	.string	"file has fewer than the 33 header bytes"
	.section	.rodata
.Lhrdbf_C9:
	.string	"version byte 0x"
	.section	.rodata
	.align 8
.Lhrdbf_C10:
	.string	" is not 0x03 (dBASE III table without memo; 0x83/0xF5 carry a memo file)"
	.section	.rodata
.Lhrdbf_C11:
	.string	"implausible header length "
.Lhrdbf_C12:
	.string	" or record length "
.Lhrdbf_C13:
	.string	" for file size "
.Lhrdbf_C14:
	.string	"field descriptor "
	.section	.rodata
	.align 8
.Lhrdbf_C15:
	.string	" truncated before end of header"
	.align 8
.Lhrdbf_C16:
	.string	"more than 2046 field descriptors"
	.section	.rodata
.Lhrdbf_C17:
	.string	" has an empty name"
.Lhrdbf_C18:
	.string	"field '"
.Lhrdbf_C19:
	.string	"' has zero width"
.Lhrdbf_C20:
	.string	"C field '"
.Lhrdbf_C21:
	.string	"' declares decimals"
.Lhrdbf_C22:
	.string	"N field '"
.Lhrdbf_C23:
	.string	"' width "
.Lhrdbf_C24:
	.string	" / decimals "
.Lhrdbf_C25:
	.string	" outside supported range"
.Lhrdbf_C26:
	.string	"L field '"
	.section	.rodata
	.align 8
.Lhrdbf_C27:
	.string	"' width must be 1 with no decimals"
	.section	.rodata
.Lhrdbf_C28:
	.string	"D field '"
	.section	.rodata
	.align 8
.Lhrdbf_C29:
	.string	"' width must be 8 with no decimals"
	.section	.rodata
.Lhrdbf_C30:
	.string	"' has unsupported type '"
.Lhrdbf_C31:
	.string	"' (only C/N/D/L, no memo)"
	.section	.rodata
	.align 8
.Lhrdbf_C32:
	.string	"field widths exceed the 65535 record limit"
	.align 8
.Lhrdbf_C33:
	.string	"field descriptors not terminated by 0x0D"
	.section	.rodata
.Lhrdbf_C34:
	.string	"table declares no fields"
	.section	.rodata
	.align 8
.Lhrdbf_C35:
	.string	"field widths plus delete flag sum to "
	.section	.rodata
.Lhrdbf_C36:
	.string	" but header record length is "
	.section	.rodata
	.align 8
.Lhrdbf_C37:
	.string	"nonzero byte between field descriptors and header end"
	.section	.rodata
.Lhrdbf_C38:
	.string	"header record count "
.Lhrdbf_C39:
	.string	" exceeds the "
.Lhrdbf_C40:
	.string	" records physically present"
	.section	.rodata
	.align 8
.Lhrdbf_C41:
	.string	"unexpected trailing bytes after the last record (no 0x1A terminator)"
	.section	.rodata
.Lhrdbf_C42:
	.string	"record "
.Lhrdbf_C43:
	.string	" has delete flag 0x"
.Lhrdbf_C44:
	.string	" (expected space or '*')"
.Lhrdbf_C45:
	.string	" field '"
	.section	.rodata
	.align 8
.Lhrdbf_C46:
	.string	" (logical byte must be T/F/Y/N/?/space)"
	.section	.rodata
.Lhrdbf_C47:
	.string	" inside a deleted record"
.Lhrdbf_C48:
	.string	"duplicate field name '"
.Lhrdbf_C49:
	.string	"'"
	.text
	.p2align 4
	.globl	hrdbf_open
	.type	hrdbf_open, @function
hrdbf_open:
.Lhrdbf_entry_hrdbf_open:
	endbr64
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movq	%rdi, %rbp
	pushq	%rbx
	subq	$104, %rsp
	movb	$0, 32778(%rdi)
	movb	$0, hrdbf_open_tmp+32778(%rip)
	movq	$0, (%rdi)
	movq	$0, 8(%rdi)
	movl	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movl	$16842752, 36(%rdi)
	movb	$0, 40(%rdi)
	movq	$0, hrdbf_open_tmp(%rip)
	movq	$0, hrdbf_open_tmp+8(%rip)
	movl	$0, hrdbf_open_tmp+16(%rip)
	movq	$0, hrdbf_open_tmp+24(%rip)
	movl	$16842752, hrdbf_open_tmp+36(%rip)
	movb	$0, hrdbf_open_tmp+40(%rip)
	cmpq	$32, %rdx
	jbe	.Lhrdbf_1269
	cmpb	$3, (%rsi)
	movq	%rsi, %rbx
	jne	.Lhrdbf_1270
	movzwl	8(%rsi), %r13d
	movq	%rdx, %r12
	movw	%r13w, hrdbf_open_tmp+32(%rip)
	movzwl	10(%rsi), %edi
	movw	%di, hrdbf_open_tmp+34(%rip)
	movl	4(%rsi), %eax
	movl	%edi, %r14d
	movl	%edi, 8(%rsp)
	movl	%eax, 24(%rsp)
	movl	%eax, hrdbf_open_tmp+16(%rip)
	cmpw	$32, %r13w
	jbe	.Lhrdbf_1200
	movzwl	%r13w, %eax
	movq	%rax, (%rsp)
	testl	%edi, %edi
	je	.Lhrdbf_1200
	cmpq	%rdx, %rax
	ja	.Lhrdbf_1200
	movq	(%rsp), %rax
	movw	%r13w, 30(%rsp)
	movl	$1, %edi
	leaq	32(%rsi), %r9
	movq	%rsi, 32(%rsp)
	movl	%edi, %ebx
	subq	$32, %rax
	movq	%rdx, 40(%rsp)
	andq	$-32, %rax
	addq	$32, %rax
	movq	%rax, 16(%rsp)
	movl	$32, %eax
	movq	%rax, %r12
.Lhrdbf_1224:
	cmpb	$13, (%r9)
	je	.Lhrdbf_1271
	cmpq	16(%rsp), %r12
	je	.Lhrdbf_1272
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	cmpw	$2046, %ax
	je	.Lhrdbf_1273
	leal	1(%rax), %ecx
	movzwl	%ax, %r8d
	movzwl	%ax, %r15d
	xorl	%eax, %eax
	movw	%cx, hrdbf_open_tmp+36(%rip)
	salq	$4, %r8
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1208:
	movzbl	(%r9,%rax), %edx
	movb	%dl, hrdbf_open_tmp+42(%r8,%rax)
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_1208
	movq	%r15, %rax
	salq	$4, %rax
	movzbl	hrdbf_open_tmp+42(%rax), %r11d
	testb	%r11b, %r11b
	je	.Lhrdbf_1209
	movzwl	%cx, %eax
	cmpw	$1, %cx
	jbe	.Lhrdbf_1210
	leal	-1(%rax), %r10d
	leaq	hrdbf_open_tmp+43(%r8), %r13
	xorl	%esi, %esi
	salq	$4, %r10
	leaq	hrdbf_open_tmp+53(%r8), %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1211:
	movq	%r13, %rax
	movl	%r11d, %edx
	jmp	.Lhrdbf_1214
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1275:
	movzbl	(%rax), %edx
	addq	$1, %rax
.Lhrdbf_1214:
	movq	%rax, %rcx
	subq	%r8, %rcx
	cmpb	%dl, -1(%rcx,%rsi)
	jne	.Lhrdbf_1274
	cmpq	%rdi, %rax
	jne	.Lhrdbf_1275
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C48, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	%rbp, %rdi
	leaq	hrdbf_open_tmp+42(%r8), %rsi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C49, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	addq	$104, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1200:
	movl	$.Lhrdbf_C11, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movzwl	hrdbf_open_tmp+32(%rip), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C12, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzwl	hrdbf_open_tmp+34(%rip), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C13, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movq	%r12, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$1, %eax
.Lhrdbf_1196:
	addq	$104, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1274:
	addq	$16, %rsi
	cmpq	%r10, %rsi
	jne	.Lhrdbf_1211
.Lhrdbf_1210:
	movq	%r15, %rax
	movzbl	11(%r9), %ecx
	salq	$4, %rax
	leaq	hrdbf_open_tmp+32(%rax), %rdx
	leaq	hrdbf_open_tmp+53(%rax), %r10
	movb	%cl, 21(%rdx)
	movzbl	16(%r9), %eax
	movb	%al, 22(%rdx)
	movzbl	17(%r9), %esi
	movw	%bx, 24(%rdx)
	movb	%sil, 23(%rdx)
	testb	%al, %al
	je	.Lhrdbf_1276
	cmpb	$67, %cl
	je	.Lhrdbf_1277
	cmpb	$78, %cl
	je	.Lhrdbf_1278
	cmpb	$76, %cl
	je	.Lhrdbf_1279
	cmpb	$68, %cl
	jne	.Lhrdbf_1221
	cmpw	$8, 22(%rdx)
	je	.Lhrdbf_1217
	movl	$.Lhrdbf_C28, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+42(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C29, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1196
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1269:
	movl	$.Lhrdbf_C8, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	addq	$104, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_1270:
	movl	$.Lhrdbf_C9, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	movzbl	(%rbx), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dhex
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C10, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	addq	$104, %rsp
	movl	$2, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_1277:
	testb	%sil, %sil
	jne	.Lhrdbf_1280
.Lhrdbf_1217:
	addl	%eax, %ebx
	cmpl	$65535, %ebx
	ja	.Lhrdbf_1281
	addq	$32, %r12
	addq	$32, %r9
	cmpq	%r12, (%rsp)
	ja	.Lhrdbf_1224
	movl	$.Lhrdbf_C33, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1196
.Lhrdbf_1278:
	cmpb	$17, %sil
	ja	.Lhrdbf_1243
	cmpb	%sil, %al
	ja	.Lhrdbf_1217
.Lhrdbf_1243:
	movl	$.Lhrdbf_C22, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+42(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C23, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movq	%r15, %rax
	movq	%rbp, %rdi
	salq	$4, %rax
	movzbl	hrdbf_open_tmp+54(%rax), %esi
	leaq	hrdbf_open_tmp+32(%rax), %r11
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C24, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzbl	23(%r11), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C25, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$4, %eax
	jmp	.Lhrdbf_1196
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1279:
	cmpw	$1, 22(%rdx)
	je	.Lhrdbf_1217
	movl	$.Lhrdbf_C26, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+42(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C27, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1196
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1272:
	movl	$.Lhrdbf_C14, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	movq	%rbp, %rdi
	leaq	1(%rax), %rsi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C15, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1196
.Lhrdbf_1273:
	movl	$.Lhrdbf_C16, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$4, %eax
	jmp	.Lhrdbf_1196
.Lhrdbf_1271:
	movzwl	hrdbf_open_tmp+36(%rip), %r11d
	movl	%ebx, %ecx
	movq	%r12, %rax
	movzwl	30(%rsp), %r13d
	movq	32(%rsp), %rbx
	movq	40(%rsp), %r12
	testw	%r11w, %r11w
	je	.Lhrdbf_1282
	addq	$1, %rax
	cmpl	%ecx, 8(%rsp)
	je	.Lhrdbf_1226
	jmp	.Lhrdbf_1283
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1227:
	addq	$1, %rax
	cmpb	$0, -1(%rbx,%rax)
	jne	.Lhrdbf_1284
.Lhrdbf_1226:
	cmpq	%rax, (%rsp)
	ja	.Lhrdbf_1227
	movl	%ecx, %r10d
	movq	%r12, %rax
	xorl	%edx, %edx
	subq	(%rsp), %rax
	divq	%r10
	movl	24(%rsp), %r8d
	cmpq	%rax, %r8
	ja	.Lhrdbf_1285
	movq	%r8, %rax
	imulq	%r10, %rax
	addq	(%rsp), %rax
	cmpq	%rax, %r12
	je	.Lhrdbf_1229
	movq	%r12, %rdx
	subq	%rax, %rdx
	cmpq	$1, %rdx
	jne	.Lhrdbf_1230
	cmpb	$26, (%rbx,%rax)
	je	.Lhrdbf_1229
.Lhrdbf_1230:
	movl	$.Lhrdbf_C41, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1196
.Lhrdbf_1209:
	movl	$.Lhrdbf_C14, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movzwl	hrdbf_open_tmp+36(%rip), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C17, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1196
.Lhrdbf_1276:
	movl	$.Lhrdbf_C18, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+42(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C19, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1196
.Lhrdbf_1284:
	movl	$.Lhrdbf_C37, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1196
.Lhrdbf_1281:
	movl	$.Lhrdbf_C32, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$4, %eax
	jmp	.Lhrdbf_1196
.Lhrdbf_1280:
	movl	$.Lhrdbf_C20, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+42(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C21, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$3, %eax
	jmp	.Lhrdbf_1196
.Lhrdbf_1283:
	movl	$.Lhrdbf_C35, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	%ecx, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C36, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzwl	hrdbf_open_tmp+34(%rip), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$1, %eax
	jmp	.Lhrdbf_1196
.Lhrdbf_1282:
	movl	$.Lhrdbf_C34, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1196
.Lhrdbf_1221:
	movl	$.Lhrdbf_C18, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	%rbp, %rdi
	leaq	hrdbf_open_tmp+42(%r8), %rsi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C30, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzbl	(%r10), %eax
	leaq	64(%rsp), %rsi
	movq	%rbp, %rdi
	movb	$0, 65(%rsp)
	leal	-32(%rax), %edx
	cmpb	$95, %dl
	movl	$63, %edx
	cmovnb	%edx, %eax
	movb	%al, 64(%rsp)
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$.Lhrdbf_C31, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$3, %eax
	jmp	.Lhrdbf_1196
.Lhrdbf_1229:
	movq	(%rsp), %rax
	cmpl	$0, 24(%rsp)
	movq	%rbx, hrdbf_open_tmp(%rip)
	sete	%r9b
	xorl	%r15d, %r15d
	movq	%r12, hrdbf_open_tmp+8(%rip)
	addq	%rbx, %rax
	movb	$1, hrdbf_open_tmp+40(%rip)
	movq	%rax, 8(%rsp)
	movzwl	%r11w, %eax
	movq	$1, hrdbf_open_tmp+24(%rip)
	movb	%r9b, hrdbf_open_tmp+39(%rip)
	movb	%r9b, hrdbf_open_tmp+38(%rip)
	movl	%eax, 16(%rsp)
	testq	%r8, %r8
	je	.Lhrdbf_1239
	movw	%r14w, 30(%rsp)
	movl	%r13d, %r14d
	movl	%r11d, %r13d
	movq	%rbx, %r11
	movq	%r12, 32(%rsp)
	movq	%r10, %r12
	movq	%rbp, %r10
	movq	%r8, %rbp
.Lhrdbf_1238:
	movq	8(%rsp), %rax
	addq	$1, %r15
	movzbl	(%rax), %eax
	movb	%al, (%rsp)
	cmpb	$32, %al
	je	.Lhrdbf_1233
	cmpb	$42, %al
	jne	.Lhrdbf_1286
.Lhrdbf_1233:
	movq	%r15, hrdbf_open_tmp+24(%rip)
	movl	$1, %ebx
	jmp	.Lhrdbf_1237
.Lhrdbf_1234:
	addl	$1, %ebx
	cmpl	%ebx, 16(%rsp)
	jb	.Lhrdbf_1287
.Lhrdbf_1237:
	leaq	64(%rsp), %rdx
	movl	%ebx, %esi
	movl	$hrdbf_open_tmp, %edi
	movq	%r11, 56(%rsp)
	movq	%r10, 48(%rsp)
	movb	%r9b, 40(%rsp)
	call .Lhrdbf_entry_hrdbf_get
	movzbl	40(%rsp), %r9d
	movq	48(%rsp), %r10
	testl	%eax, %eax
	movq	56(%rsp), %r11
	je	.Lhrdbf_1234
	movq	%r10, %rdi
	movl	$.Lhrdbf_C42, %esi
	movl	%eax, 24(%rsp)
	movq	%r10, %rbp
	movl	%ebx, 8(%rsp)
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	%r10, %rdi
	movq	%r15, %rsi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C45, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	8(%rsp), %ecx
	movq	%rbp, %rdi
	leal	1(%rcx), %esi
	leal	-1(%rcx), %r10d
	salq	$4, %rsi
	addq	$hrdbf_open_tmp+10, %rsi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	24(%rsp), %eax
	movl	$.Lhrdbf_C7, %edx
	movl	$.Lhrdbf_C6, %esi
	cmpl	$4, %eax
	cmovne	%rdx, %rsi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	%r10d, %edx
	movl	24(%rsp), %eax
	salq	$4, %rdx
	cmpb	$76, hrdbf_open_tmp+53(%rdx)
	je	.Lhrdbf_1288
.Lhrdbf_1236:
	cmpb	$42, (%rsp)
	jne	.Lhrdbf_1196
	movl	$.Lhrdbf_C47, %esi
	movq	%rbp, %rdi
	movl	%eax, (%rsp)
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	(%rsp), %eax
	jmp	.Lhrdbf_1196
.Lhrdbf_1287:
	addq	%r12, 8(%rsp)
	cmpq	%r15, %rbp
	jne	.Lhrdbf_1238
	movq	%r11, %rbx
	movq	32(%rsp), %r12
	movl	%r13d, %r11d
	movl	%r14d, %r13d
	movzwl	30(%rsp), %r14d
	movq	%r10, %rbp
.Lhrdbf_1239:
	movl	24(%rsp), %eax
	movw	%r13w, 32(%rbp)
	xorl	%ecx, %ecx
	movq	$1, hrdbf_open_tmp+24(%rip)
	movw	%r14w, 34(%rbp)
	movq	%rbx, 0(%rbp)
	movq	%r12, 8(%rbp)
	movq	$1, 24(%rbp)
	movb	%r9b, 38(%rbp)
	movb	%r9b, 39(%rbp)
	movw	%r11w, 36(%rbp)
	movzwl	hrdbf_open_tmp+36(%rip), %esi
	movl	%eax, 16(%rbp)
	movl	$53, %eax
.Lhrdbf_1232:
	cmpl	%ecx, %esi
	jbe	.Lhrdbf_1289
	leaq	-11(%rax), %rdx
.Lhrdbf_1240:
	movzbl	hrdbf_open_tmp(%rdx), %edi
	movb	%dil, 0(%rbp,%rdx)
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jne	.Lhrdbf_1240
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
	jmp	.Lhrdbf_1232
.Lhrdbf_1285:
	movl	$.Lhrdbf_C38, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	hrdbf_open_tmp+16(%rip), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C39, %esi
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
	movl	$.Lhrdbf_C40, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1196
.Lhrdbf_1289:
	movb	$1, 40(%rbp)
	xorl	%eax, %eax
	jmp	.Lhrdbf_1196
.Lhrdbf_1286:
	movq	%r10, %rdi
	movl	$.Lhrdbf_C42, %esi
	movq	%r10, %rbp
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	%r15, %rsi
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C43, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzbl	(%rsp), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dhex
	movl	$.Lhrdbf_C44, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$5, %eax
	jmp	.Lhrdbf_1196
.Lhrdbf_1288:
	movl	$.Lhrdbf_C46, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	24(%rsp), %eax
	jmp	.Lhrdbf_1236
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
	movl	$4, %eax
	cmpl	$12, %edx
	ja	.Lhrdbf_1292
	je	.Lhrdbf_1312
	cmpl	$5, %edx
	je	.Lhrdbf_1295
	shrq	$8, %rdi
	jne	.Lhrdbf_1313
	xorl	%eax, %eax
	cmpl	$11, %edx
	jne	.Lhrdbf_1292
	movl	$4, %eax
	cmpq	$99991231, %rsi
	ja	.Lhrdbf_1292
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_1292
	movabs	$3777893186295716171, %rdx
	movq	%rsi, %rax
	mulq	%rdx
	movl	$4, %eax
	movq	%rdx, %rcx
	shrq	$11, %rcx
	leal	-1(%rcx), %edx
	cmpl	$9998, %edx
	ja	.Lhrdbf_1292
	movabs	$2951479051793528259, %r8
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
	ja	.Lhrdbf_1308
	testq	%rsi, %rsi
	je	.Lhrdbf_1308
	movl	hrdbf_local_days.0(,%rax,4), %eax
	cmpl	$2, %edx
	je	.Lhrdbf_1314
.Lhrdbf_1297:
	cmpl	%esi, %eax
	setb	%al
	movzbl	%al, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1312:
	movq	%rdi, %rcx
	shrq	$32, %rcx
	jne	.Lhrdbf_1292
	movq	%rdi, %rdx
	shrq	$16, %rdx
	jne	.Lhrdbf_1315
.Lhrdbf_1292:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1295:
	movabs	$-9223372036854775803, %rax
	movq	%rdi, %rdx
	shrq	$63, %rdx
	cmpq	%rax, %rdi
	setne	%al
	andl	%edx, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1315:
	testb	$-1, %dh
	jne	.Lhrdbf_1292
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
.Lhrdbf_1313:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1308:
	movl	$4, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1314:
	testb	$3, %cl
	jne	.Lhrdbf_1297
	imull	$-1030792151, %ecx, %ecx
	movl	%ecx, %edx
	rorl	$2, %edx
	cmpl	$42949672, %edx
	jbe	.Lhrdbf_1298
	addl	$1, %eax
	jmp	.Lhrdbf_1297
.Lhrdbf_1298:
	rorl	$4, %ecx
	cmpl	$10737419, %ecx
	adcl	$0, %eax
	jmp	.Lhrdbf_1297
	.size	hrv_validate, .-hrv_validate
	.p2align 4
	.globl	hrv_valtype
	.type	hrv_valtype, @function
hrv_valtype:
.Lhrdbf_entry_hrv_valtype:
	endbr64
	movzbl	%dil, %edx
	movl	$63, %eax
	cmpb	$12, %dil
	ja	.Lhrdbf_1316
	movzbl	hrdbf_local_CSWTCH.598(%rdx), %eax
.Lhrdbf_1316:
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
	jne	.Lhrdbf_1319
	movzbl	%r9b, %edx
	cmpb	$12, %r9b
	je	.Lhrdbf_1329
	testl	%edx, %edx
	je	.Lhrdbf_1322
	cmpl	$9, %edx
	je	.Lhrdbf_1322
	movl	$1, %eax
.Lhrdbf_1319:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1329:
	testl	$65280, %r9d
	jne	.Lhrdbf_1330
.Lhrdbf_1322:
	movq	%r10, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1330:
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
	jne	.Lhrdbf_1331
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1331
	movzbl	%r9b, %r13d
	movzbl	%r11b, %r12d
	cmpb	$11, %r9b
	jne	.Lhrdbf_1333
	cmpl	$11, %r12d
	jne	.Lhrdbf_1333
.Lhrdbf_1344:
	xorl	%edx, %edx
	cmpq	%rbp, %r10
	sete	%dl
	movl	%edx, (%rbx)
.Lhrdbf_1331:
	addq	$40, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1333:
	cmpl	$1, %r13d
	je	.Lhrdbf_1347
	cmpl	$1, %r12d
	je	.Lhrdbf_1347
	cmpl	$3, %r13d
	jne	.Lhrdbf_1336
	cmpl	$3, %r12d
	jne	.Lhrdbf_1336
	testq	%r10, %r10
	sete	%dl
	testq	%rbp, %rbp
	setne	%cl
	xorl	%ecx, %edx
	movzbl	%dl, %edx
	movl	%edx, (%rbx)
	jmp	.Lhrdbf_1331
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1347:
	xorl	%edx, %edx
	cmpl	%r13d, %r12d
	sete	%dl
	movl	%edx, (%rbx)
	jmp	.Lhrdbf_1331
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1336:
	movq	%r9, %rdi
	movq	%r10, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1340
	cmpl	$12, %r13d
	je	.Lhrdbf_1370
	testl	%r13d, %r13d
	je	.Lhrdbf_1339
	cmpl	$9, %r13d
	jne	.Lhrdbf_1340
.Lhrdbf_1339:
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1340
	cmpl	$12, %r12d
	je	.Lhrdbf_1371
	testl	%r12d, %r12d
	je	.Lhrdbf_1344
	cmpl	$9, %r12d
	je	.Lhrdbf_1344
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1340:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r10, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	je	.Lhrdbf_1372
.Lhrdbf_1346:
	movl	$1, %eax
	jmp	.Lhrdbf_1331
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1370:
	testl	$65280, %r9d
	je	.Lhrdbf_1339
	jmp	.Lhrdbf_1340
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1372:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbf_1346
	xorl	%edx, %edx
	movsd	16(%rsp), %xmm0
	ucomisd	24(%rsp), %xmm0
	setnp	%dl
	cmovne	%eax, %edx
	movl	%edx, (%rbx)
	jmp	.Lhrdbf_1331
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1371:
	testl	$65280, %r11d
	je	.Lhrdbf_1344
	jmp	.Lhrdbf_1340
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
	jne	.Lhrdbf_1373
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	je	.Lhrdbf_1394
.Lhrdbf_1373:
	addq	$40, %rsp
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1394:
	movq	%r9, %rdi
	movq	%r12, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1375
	movzbl	%r9b, %eax
	cmpb	$12, %r9b
	je	.Lhrdbf_1395
	testl	%eax, %eax
	je	.Lhrdbf_1377
	cmpl	$9, %eax
	je	.Lhrdbf_1377
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1375:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r12, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	je	.Lhrdbf_1396
.Lhrdbf_1383:
	addq	$40, %rsp
	movl	$1, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1396:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbf_1383
	movsd	16(%rsp), %xmm1
	movsd	24(%rsp), %xmm0
	movq	$-1, %rdx
	comisd	%xmm1, %xmm0
	ja	.Lhrdbf_1384
	xorl	%edx, %edx
	comisd	%xmm0, %xmm1
	seta	%dl
.Lhrdbf_1384:
	movq	%rdx, (%r11)
	jmp	.Lhrdbf_1373
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1395:
	testl	$65280, %r9d
	jne	.Lhrdbf_1375
.Lhrdbf_1377:
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1375
	movzbl	%r10b, %edx
	cmpb	$12, %r10b
	je	.Lhrdbf_1397
	testl	%edx, %edx
	je	.Lhrdbf_1380
	cmpl	$9, %edx
	jne	.Lhrdbf_1375
.Lhrdbf_1380:
	xorl	%edx, %edx
	cmpq	%rbp, %r12
	movq	$-1, %rcx
	setg	%dl
	cmovl	%rcx, %rdx
	movq	%rdx, (%r11)
	jmp	.Lhrdbf_1373
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1397:
	testl	$65280, %r10d
	je	.Lhrdbf_1380
	jmp	.Lhrdbf_1375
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
	jne	.Lhrdbf_1398
	movzbl	%r9b, %ecx
	cmpb	$12, %r9b
	ja	.Lhrdbf_1402
	movl	$1, %edx
	salq	%cl, %rdx
	testl	$6665, %edx
	jne	.Lhrdbf_1400
	cmpl	$1, %ecx
	je	.Lhrdbf_1403
.Lhrdbf_1402:
	movl	$1, %eax
.Lhrdbf_1398:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1400:
	xorl	%edx, %edx
	testq	%r10, %r10
	sete	%dl
	movl	%edx, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1403:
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
	jne	.Lhrdbf_1404
	movq	%r11, %rcx
	movzbl	%r10b, %eax
	cmpb	$11, %r10b
	je	.Lhrdbf_1451
	cmpl	$12, %eax
	jne	.Lhrdbf_1430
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
.Lhrdbf_1412:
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
	ja	.Lhrdbf_1412
	cmpl	%r12d, %r10d
	jb	.Lhrdbf_1452
	movl	$1, %esi
.Lhrdbf_1413:
	leal	1(%rsi,%r10), %eax
.Lhrdbf_1414:
	movq	%r11, %rdx
	shrq	$63, %rdx
	addl	%edx, %eax
	movl	%r14d, %edx
	cmpq	%rbx, %rdx
	ja	.Lhrdbf_1415
	movq	%rdx, 0(%rbp)
	cmpl	%r14d, %eax
	ja	.Lhrdbf_1453
	subl	%eax, %r14d
	je	.Lhrdbf_1423
	leal	-1(%r14), %edx
	movq	%r9, %rax
	leaq	1(%r9,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1422:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1422
.Lhrdbf_1423:
	testq	%r11, %r11
	jns	.Lhrdbf_1421
	movl	%r14d, %eax
	addl	$1, %r14d
	movb	$45, (%r9,%rax)
.Lhrdbf_1421:
	testl	%esi, %esi
	je	.Lhrdbf_1424
	leal	-1(%rsi,%r10), %eax
	leal	(%r14,%rax), %edi
	jmp	.Lhrdbf_1426
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1434:
	movl	%edx, %eax
.Lhrdbf_1426:
	movl	%edi, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%r12d, %eax
	jnb	.Lhrdbf_1425
	movl	%eax, %ecx
	movzbl	(%rsp,%rcx), %ecx
.Lhrdbf_1425:
	movb	%cl, (%r9,%rdx)
	leal	-1(%rax), %edx
	cmpl	%r10d, %eax
	jne	.Lhrdbf_1434
	addl	%esi, %r14d
.Lhrdbf_1424:
	testl	%r10d, %r10d
	je	.Lhrdbf_1404
	movl	%r14d, %eax
	leal	(%r14,%r10), %esi
	movb	$46, (%r9,%rax)
	leal	-1(%r10), %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1428:
	movl	%esi, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%r12d, %eax
	jnb	.Lhrdbf_1427
	movl	%eax, %ecx
	movzbl	(%rsp,%rcx), %ecx
.Lhrdbf_1427:
	movb	%cl, (%r9,%rdx)
	subl	$1, %eax
	jnb	.Lhrdbf_1428
.Lhrdbf_1404:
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
.Lhrdbf_1451:
	cmpq	$7, %rbx
	jbe	.Lhrdbf_1415
	movq	$8, 0(%rbp)
	testq	%r11, %r11
	jne	.Lhrdbf_1408
	movl	$36, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1410:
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
	jne	.Lhrdbf_1410
	jmp	.Lhrdbf_1404
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1430:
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
.Lhrdbf_1452:
	movl	%r12d, %esi
	subl	%r10d, %esi
	testl	%r10d, %r10d
	jne	.Lhrdbf_1413
	movl	%esi, %eax
	jmp	.Lhrdbf_1414
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1415:
	movl	$3, %r8d
	jmp	.Lhrdbf_1404
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1408:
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
	jmp	.Lhrdbf_1404
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1453:
	testl	%r14d, %r14d
	je	.Lhrdbf_1404
	leal	-1(%r14), %eax
	leaq	1(%r9,%rax), %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1418:
	movb	$42, (%r9)
	addq	$1, %r9
	cmpq	%r9, %rax
	jne	.Lhrdbf_1418
	jmp	.Lhrdbf_1404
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
	jne	.Lhrdbf_1454
	movq	%r12, %rdi
	movq	%r13, %rsi
	call .Lhrdbf_entry_hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1454
	leal	-43(%rbx), %eax
	movq	%r9, %r14
	andl	$-3, %eax
	movl	%eax, %r15d
	je	.Lhrdbf_1494
	cmpl	$42, %ebx
	je	.Lhrdbf_1494
	cmpl	$47, %ebx
	je	.Lhrdbf_1469
	cmpl	$37, %ebx
	je	.Lhrdbf_1496
	movl	$1, %r10d
	cmpl	$94, %ebx
	je	.Lhrdbf_1496
.Lhrdbf_1454:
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
.Lhrdbf_1494:
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1469
	movzbl	%r11b, %eax
	cmpb	$12, %r11b
	je	.Lhrdbf_1517
	testl	%eax, %eax
	je	.Lhrdbf_1460
	cmpl	$9, %eax
	je	.Lhrdbf_1460
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1469:
	leaq	16(%rsp), %rcx
	leaq	32(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1454
	leaq	24(%rsp), %rcx
	leaq	40(%rsp), %rdx
	movq	%r12, %rdi
	movq	%r13, %rsi
	call .Lhrdbf_entry_hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1454
	movsd	40(%rsp), %xmm1
	cmpl	$43, %ebx
	je	.Lhrdbf_1518
	testl	%r15d, %r15d
	je	.Lhrdbf_1519
	cmpl	$42, %ebx
	je	.Lhrdbf_1520
	ucomisd	.Lhrdbf_C50(%rip), %xmm1
	jp	.Lhrdbf_1495
	je	.Lhrdbf_1489
.Lhrdbf_1495:
	movsd	32(%rsp), %xmm0
	movl	$517, %eax
	divsd	%xmm1, %xmm0
.Lhrdbf_1472:
	movq	%rax, (%r14)
	movsd	%xmm0, 8(%r14)
	jmp	.Lhrdbf_1454
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1517:
	testl	$65280, %r11d
	jne	.Lhrdbf_1469
.Lhrdbf_1460:
	movq	%r12, %rdi
	movq	%r13, %rsi
	call .Lhrdbf_entry_hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1469
	movzbl	%r12b, %eax
	cmpb	$12, %r12b
	je	.Lhrdbf_1521
	testl	%eax, %eax
	je	.Lhrdbf_1463
	cmpl	$9, %eax
	jne	.Lhrdbf_1469
.Lhrdbf_1463:
	movq	$0, (%r14)
	cmpl	$43, %ebx
	je	.Lhrdbf_1522
	testl	%r15d, %r15d
	je	.Lhrdbf_1523
	imulq	%rbp, %r13
	movq	%r13, 8(%r14)
	jmp	.Lhrdbf_1454
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1496:
	movq	%rsp, %rcx
	leaq	8(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1454
	leaq	4(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r12, %rdi
	movq	%r13, %rsi
	call .Lhrdbf_entry_hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1454
	movsd	16(%rsp), %xmm0
	cmpl	$37, %ebx
	jne	.Lhrdbf_1478
	ucomisd	.Lhrdbf_C50(%rip), %xmm0
	jp	.Lhrdbf_1479
	jne	.Lhrdbf_1479
	movq	$0, (%r14)
	movq	$0, 8(%r14)
	jmp	.Lhrdbf_1454
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1521:
	testl	$65280, %r12d
	je	.Lhrdbf_1463
	jmp	.Lhrdbf_1469
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1520:
	movl	$255, %edx
	movl	24(%rsp), %eax
	addl	16(%rsp), %eax
	cmpl	%edx, %eax
	movsd	32(%rsp), %xmm0
	cmova	%rdx, %rax
	mulsd	%xmm1, %xmm0
	salq	$8, %rax
	orq	$5, %rax
	jmp	.Lhrdbf_1472
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1489:
	movl	$5, %r10d
	jmp	.Lhrdbf_1454
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1518:
	addsd	32(%rsp), %xmm1
	movapd	%xmm1, %xmm0
.Lhrdbf_1515:
	movl	24(%rsp), %eax
	movl	16(%rsp), %edx
	cmpl	%edx, %eax
	cmovb	%rdx, %rax
	salq	$8, %rax
	orq	$5, %rax
	jmp	.Lhrdbf_1472
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1519:
	movsd	32(%rsp), %xmm0
	subsd	%xmm1, %xmm0
	jmp	.Lhrdbf_1515
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1522:
	addq	%rbp, %r13
	movq	%r13, 8(%r14)
	jmp	.Lhrdbf_1454
.Lhrdbf_1478:
	movsd	8(%rsp), %xmm1
	movq	%xmm0, %rcx
	movabs	$9223372036854775807, %rax
	movq	%xmm1, %rsi
	movq	%xmm1, %rdx
	andq	%rax, %rsi
	andq	%rcx, %rax
	testq	%rdx, %rdx
	js	.Lhrdbf_1524
	testq	%rsi, %rsi
	jne	.Lhrdbf_1488
.Lhrdbf_1483:
	movabs	$4607182418800017408, %rdx
	testq	%rax, %rax
	je	.Lhrdbf_1481
	testq	%rcx, %rcx
	movl	$0, %edx
	movabs	$9218868437227405312, %rax
	cmovs	%rax, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1481:
	movq	$517, (%r14)
	movq	%rdx, 8(%r14)
	jmp	.Lhrdbf_1454
.Lhrdbf_1523:
	subq	%r13, %rbp
	xorl	%r10d, %r10d
	movq	%rbp, 8(%r14)
	jmp	.Lhrdbf_1454
.Lhrdbf_1479:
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
	jmp	.Lhrdbf_1481
.Lhrdbf_1524:
	testq	%rsi, %rsi
	je	.Lhrdbf_1483
	movabs	$4841369599423283199, %rdx
	movq	%rax, %xmm2
	cmpq	%rdx, %rax
	ja	.Lhrdbf_1484
	cvttsd2siq	%xmm2, %rdx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rdx, %xmm1
	ucomisd	%xmm2, %xmm1
	jp	.Lhrdbf_1491
	je	.Lhrdbf_1484
.Lhrdbf_1491:
	movl	$4095, %edx
	salq	$51, %rdx
	jmp	.Lhrdbf_1481
.Lhrdbf_1488:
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
	jmp	.Lhrdbf_1481
.Lhrdbf_1484:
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
	ja	.Lhrdbf_1516
	cvttsd2siq	%xmm2, %rax
	testb	$1, %al
	je	.Lhrdbf_1516
	pxor	%xmm0, %xmm0
	subsd	%xmm1, %xmm0
	movq	%xmm0, %rdx
	jmp	.Lhrdbf_1481
.Lhrdbf_1516:
	movq	%xmm1, %rdx
	jmp	.Lhrdbf_1481
	.size	hrv_arith, .-hrv_arith
	.section	.rodata
.Lhrdbf_C52:
	.string	"DBF unknown value error"
	.text
	.p2align 4
	.globl	hrv_error_name
	.type	hrv_error_name, @function
hrv_error_name:
.Lhrdbf_entry_hrv_error_name:
	endbr64
	movl	$.Lhrdbf_C52, %eax
	cmpl	$5, %edi
	ja	.Lhrdbf_1525
	movl	%edi, %edi
	movq	hrdbf_local_CSWTCH.625(,%rdi,8), %rax
.Lhrdbf_1525:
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
	ja	.Lhrdbf_1531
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
	je	.Lhrdbf_1531
	movabs	$4503599627370495, %rcx
	andq	%rcx, %rax
	testq	%rdx, %rdx
	je	.Lhrdbf_1626
	btsq	$52, %rax
	subl	$1075, %edx
	movl	$2, %edi
	movl	%eax, %ecx
	movslq	%edx, %r9
	shrq	$32, %rax
.Lhrdbf_1535:
	movl	%ecx, 224(%rsp)
	leaq	224(%rsp), %r14
	movl	%eax, 228(%rsp)
	movl	%edi, 512(%rsp)
	testl	%ebx, %ebx
	je	.Lhrdbf_1542
	xorl	%r10d, %r10d
	xorl	%r8d, %r8d
	leaq	224(%rsp), %r14
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1541:
	leal	-1(%rdi), %eax
	movq	%r14, %rdx
	leaq	228(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1543:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rdx, %rsi
	jne	.Lhrdbf_1543
	testq	%rax, %rax
	je	.Lhrdbf_1544
	movl	%edi, %edx
	movl	$1, %r10d
	addl	$1, %edi
	movl	%eax, 224(%rsp,%rdx,4)
.Lhrdbf_1544:
	addl	$1, %r8d
	cmpl	%r8d, %ebx
	jne	.Lhrdbf_1541
	testb	%r10b, %r10b
	je	.Lhrdbf_1542
	movl	%edi, 512(%rsp)
.Lhrdbf_1542:
	movl	%ebx, %esi
	addq	%r9, %rsi
	js	.Lhrdbf_1547
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	movl	512(%rsp), %r10d
.Lhrdbf_1548:
	xorl	%r12d, %r12d
	jmp	.Lhrdbf_1554
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1555:
	cmpq	$48, %r12
	je	.Lhrdbf_1627
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_divmod_1e9
	movl	512(%rsp), %r10d
	movl	%eax, 32(%rsp,%r12,4)
	addq	$1, %r12
.Lhrdbf_1554:
	movl	%r12d, %r13d
	cmpl	$1, %r10d
	jne	.Lhrdbf_1555
	movl	224(%rsp), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_1555
	testl	%r12d, %r12d
	jne	.Lhrdbf_1628
	movl	$0, 32(%rsp)
	movl	$48, %edx
	movb	$48, 22(%rsp)
.Lhrdbf_1560:
	leal	-1(%r10), %eax
	leaq	528(%rsp), %r14
	movq	%rax, %r11
	leaq	529(%rsp,%rax), %rcx
	leal	-1(%r10,%r14), %esi
	movq	%r14, %rax
	jmp	.Lhrdbf_1563
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1629:
	movl	%esi, %edx
	subl	%eax, %edx
	movzbl	22(%rsp,%rdx), %edx
.Lhrdbf_1563:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_1629
	testl	%r13d, %r13d
	je	.Lhrdbf_1564
	leaq	32(%rsp), %r15
	leal	-1(%r13), %eax
	movl	$3435973837, %r9d
	leaq	(%r15,%rax,4), %r12
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1566:
	movl	%r11d, %edi
	movl	(%r12), %edx
	addl	$9, %r11d
	movl	%r11d, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1565:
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
	jne	.Lhrdbf_1565
	leaq	-4(%r12), %rax
	cmpq	%r12, %r15
	je	.Lhrdbf_1630
	movq	%rax, %r12
	jmp	.Lhrdbf_1566
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1531:
	xorl	%eax, %eax
.Lhrdbf_1528:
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
.Lhrdbf_1626:
	testq	%rax, %rax
	jne	.Lhrdbf_1631
	cmpq	$0, 8(%rsp)
	jne	.Lhrdbf_1632
	xorl	%edx, %edx
.Lhrdbf_1536:
	testl	%ebx, %ebx
	je	.Lhrdbf_1537
	leal	2(%rdx,%rbx), %esi
	cmpl	4(%rsp), %esi
	ja	.Lhrdbf_1531
	movl	%edx, %eax
	movb	$48, 0(%rbp,%rax)
	leal	2(%rdx), %eax
	addl	$1, %edx
	movb	$46, 0(%rbp,%rdx)
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1539:
	movl	%edx, %ecx
	addl	$1, %edx
	movb	$48, 0(%rbp,%rcx)
	cmpl	%edx, %esi
	jne	.Lhrdbf_1539
	addl	%ebx, %eax
	jmp	.Lhrdbf_1528
.Lhrdbf_1632:
	movl	4(%rsp), %edx
	testl	%edx, %edx
	je	.Lhrdbf_1531
	movb	$45, 0(%rbp)
	movl	$1, %edx
	jmp	.Lhrdbf_1536
.Lhrdbf_1547:
	negl	%esi
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shr_round
	movl	512(%rsp), %r10d
	cmpl	$3, %eax
	je	.Lhrdbf_1633
	cmpl	$2, %eax
	jne	.Lhrdbf_1548
	movl	224(%rsp), %ecx
	movl	%ecx, %edx
	andl	$1, %edx
	je	.Lhrdbf_1548
	testl	%r10d, %r10d
	je	.Lhrdbf_1581
.Lhrdbf_1551:
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.Lhrdbf_1553
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1634:
	movl	(%r14,%rdx,4), %ecx
.Lhrdbf_1553:
	addq	%rcx, %rax
	movl	%eax, (%r14,%rdx,4)
	addq	$1, %rdx
	shrq	$32, %rax
	cmpl	%edx, %r10d
	ja	.Lhrdbf_1634
	testq	%rax, %rax
	je	.Lhrdbf_1548
	movl	%r10d, %eax
	addl	$1, %r10d
.Lhrdbf_1550:
	movl	%r10d, 512(%rsp)
	movl	$1, 224(%rsp,%rax,4)
	jmp	.Lhrdbf_1548
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1630:
	leal	0(%r13,%r13,8), %eax
	addl	%eax, %r10d
.Lhrdbf_1564:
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
	ja	.Lhrdbf_1531
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	.Lhrdbf_1569
	movb	$45, 0(%rbp)
	movl	$1, %edx
.Lhrdbf_1569:
	cmpl	%r10d, %ebx
	jnb	.Lhrdbf_1570
	testl	%eax, %eax
	je	.Lhrdbf_1586
	addl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1572:
	movzbl	(%r14), %esi
	movl	%edx, %ecx
	addl	$1, %edx
	addq	$1, %r14
	movb	%sil, 0(%rbp,%rcx)
	cmpl	%eax, %edx
	jne	.Lhrdbf_1572
.Lhrdbf_1571:
	testl	%ebx, %ebx
	je	.Lhrdbf_1528
.Lhrdbf_1573:
	cmpl	%r10d, %ebx
	movl	%r10d, %edi
	leal	1(%rax), %edx
	movl	%eax, %ecx
	cmovbe	%ebx, %edi
	movb	$46, 0(%rbp,%rcx)
	subl	%edi, %ebx
	je	.Lhrdbf_1574
	leal	1(%rbx,%rax), %esi
	movl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1575:
	movl	%eax, %ecx
	addl	$1, %eax
	movb	$48, 0(%rbp,%rcx)
	cmpl	%esi, %eax
	jne	.Lhrdbf_1575
	addl	%ebx, %edx
.Lhrdbf_1574:
	subl	%edi, %r10d
	leal	(%rdi,%rdx), %eax
	subl	%edx, %r10d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1576:
	leal	(%r10,%rdx), %esi
	movl	%edx, %ecx
	addl	$1, %edx
	movzbl	528(%rsp,%rsi), %esi
	movb	%sil, 0(%rbp,%rcx)
	cmpl	%eax, %edx
	jne	.Lhrdbf_1576
	jmp	.Lhrdbf_1528
.Lhrdbf_1627:
	movl	220(%rsp), %ecx
	movl	$47, %r13d
.Lhrdbf_1558:
	movl	$1, %esi
	movl	$3435973837, %r8d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1561:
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
	ja	.Lhrdbf_1561
	jmp	.Lhrdbf_1560
.Lhrdbf_1631:
	movl	%eax, %ecx
	shrq	$32, %rax
	movl	$0, %edx
	movq	$-1074, %r9
	cmpq	$1, %rax
	sbbl	%edi, %edi
	addl	$2, %edi
	testq	%rax, %rax
	cmove	%edx, %eax
	jmp	.Lhrdbf_1535
.Lhrdbf_1537:
	leal	1(%rdx), %eax
	cmpl	4(%rsp), %eax
	ja	.Lhrdbf_1531
	movb	$48, 0(%rbp,%rdx)
	jmp	.Lhrdbf_1528
.Lhrdbf_1570:
	movb	$48, 0(%rbp,%rdx)
	leal	1(%rdx), %eax
	jmp	.Lhrdbf_1573
.Lhrdbf_1633:
	testl	%r10d, %r10d
	je	.Lhrdbf_1580
	movl	224(%rsp), %ecx
	jmp	.Lhrdbf_1551
.Lhrdbf_1586:
	movl	%edx, %eax
	jmp	.Lhrdbf_1571
.Lhrdbf_1581:
	xorl	%eax, %eax
	movl	%edx, %r10d
	jmp	.Lhrdbf_1550
.Lhrdbf_1580:
	xorl	%eax, %eax
	movl	$1, %r10d
	jmp	.Lhrdbf_1550
.Lhrdbf_1628:
	leal	-1(%r12), %eax
	movl	32(%rsp,%rax,4), %ecx
	movq	%rax, %r13
	jmp	.Lhrdbf_1558
	.size	hrdbf_fmt_fixed, .-hrdbf_fmt_fixed
	.p2align 4
	.globl	hrdbf_fmt_harbour
	.type	hrdbf_fmt_harbour, @function
hrdbf_fmt_harbour:
.Lhrdbf_entry_hrdbf_fmt_harbour:
	endbr64
	cmpl	$32, %edx
	ja	.Lhrdbf_1636
	jmp .Lhrdbf_entry_hrdbf_fmt_harbour.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1636:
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
	jne	.Lhrdbf_1637
	movzwl	14(%rsi), %eax
	addq	%rax, %rdi
	movzbl	12(%rsi), %eax
	cmpq	%rcx, %rax
	cmovbe	%rax, %rcx
	testq	%rcx, %rcx
	je	.Lhrdbf_1639
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1640:
	movzbl	(%rdx,%rax), %r8d
	movb	%r8b, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_1640
	movzbl	12(%rsi), %eax
.Lhrdbf_1639:
	cmpq	%rcx, %rax
	jbe	.Lhrdbf_1642
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1641:
	movb	$32, (%rdi,%rcx)
	movzbl	12(%rsi), %eax
	addq	$1, %rcx
	cmpq	%rcx, %rax
	ja	.Lhrdbf_1641
.Lhrdbf_1642:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1637:
	ret
	.size	hrdbf_write_char, .-hrdbf_write_char
	.p2align 4
	.globl	hrdbf_write_number_scaled
	.type	hrdbf_write_number_scaled, @function
hrdbf_write_number_scaled:
.Lhrdbf_entry_hrdbf_write_number_scaled:
	endbr64
	cmpb	$78, 11(%rsi)
	jne	.Lhrdbf_1651
	jmp .Lhrdbf_entry_hrdbf_write_number_scaled.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1651:
	movl	$3, %eax
	ret
	.size	hrdbf_write_number_scaled, .-hrdbf_write_number_scaled
	.p2align 4
	.globl	hrdbf_write_number_double
	.type	hrdbf_write_number_double, @function
hrdbf_write_number_double:
.Lhrdbf_entry_hrdbf_write_number_double:
	endbr64
	cmpb	$78, 11(%rsi)
	jne	.Lhrdbf_1653
	jmp .Lhrdbf_entry_hrdbf_write_number_double.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1653:
	movl	$3, %eax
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
	jne	.Lhrdbf_1654
	movzwl	14(%rsi), %eax
	addq	%rdi, %rax
	testl	%edx, %edx
	je	.Lhrdbf_1669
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
	ja	.Lhrdbf_1654
	cmpl	$9999, %ecx
	jbe	.Lhrdbf_1654
	testl	%edi, %edi
	je	.Lhrdbf_1654
	leal	-2(%rdx), %ecx
	movl	$31, %r10d
	cmpl	$9, %ecx
	jbe	.Lhrdbf_1670
.Lhrdbf_1658:
	movl	$3518437209, %esi
	imulq	%r9, %rsi
	shrq	$45, %rsi
	cmpl	$2, %edx
	je	.Lhrdbf_1671
.Lhrdbf_1659:
	movl	$5, %r8d
	cmpl	%edi, %r10d
	jb	.Lhrdbf_1654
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
.Lhrdbf_1654:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1669:
	leaq	8(%rax), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1657:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1657
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1654
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1670:
	movl	hrdbf_local_CSWTCH.634(,%rcx,4), %r10d
	jmp	.Lhrdbf_1658
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1671:
	testb	$3, %sil
	jne	.Lhrdbf_1659
	imull	$-1030792151, %esi, %ecx
	movl	%ecx, %r8d
	rorl	$2, %r8d
	cmpl	$42949672, %r8d
	ja	.Lhrdbf_1660
	rorl	$4, %ecx
	cmpl	$10737418, %ecx
	ja	.Lhrdbf_1659
.Lhrdbf_1660:
	addl	$1, %r10d
	jmp	.Lhrdbf_1659
	.size	hrdbf_write_date, .-hrdbf_write_date
	.p2align 4
	.globl	hrdbf_write_logical
	.type	hrdbf_write_logical, @function
hrdbf_write_logical:
.Lhrdbf_entry_hrdbf_write_logical:
	endbr64
	cmpb	$76, 11(%rsi)
	movl	$3, %eax
	jne	.Lhrdbf_1672
	cmpb	$1, %dl
	movzwl	14(%rsi), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rdi,%rdx)
	xorl	%eax, %eax
.Lhrdbf_1672:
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
	leal	-67(%rax), %ecx
	cmpb	$1, %cl
	jbe	.Lhrdbf_1684
	andl	$-3, %eax
	cmpb	$76, %al
	jne	.Lhrdbf_1683
.Lhrdbf_1684:
	movzbl	12(%rsi), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_1682
	leaq	(%rdi,%rdx), %rax
	subl	$1, %ecx
	leaq	1(%rdi,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1681:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1681
.Lhrdbf_1682:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1683:
	movl	$3, %eax
	ret
	.size	hrdbf_write_blank, .-hrdbf_write_blank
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
	cmpb	$0, 32976(%rdi)
	movq	$0, (%rdi)
	movq	%rdi, %r8
	movq	$0, 8(%rdi)
	movl	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movl	$16842752, 36(%rdi)
	movb	$0, 40(%rdi)
	movl	$0, 32960(%rdi)
	je	.Lhrdbf_1695
	xorl	%edx, %edx
	movq	32968(%rdi), %rdi
	movl	$3, %eax
	movq	%rdx, %rsi
	syscall
	movb	$0, 32976(%r8)
	movq	$0, 32968(%r8)
	testq	%rax, %rax
	js	.Lhrdbf_1701
.Lhrdbf_1695:
	xorl	%r9d, %r9d
.Lhrdbf_1694:
	movq	32944(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1692
	movq	32952(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1697
	movq	$0, 32944(%r8)
	movq	$0, 32952(%r8)
.Lhrdbf_1692:
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1701:
	movl	$7, %r9d
	jmp	.Lhrdbf_1694
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1697:
	movl	$7, %r9d
	movl	%r9d, %eax
	ret
	.size	hrdbf_file_close, .-hrdbf_file_close
	.section	.rodata
	.align 8
.Lhrdbf_C53:
	.string	"OS open failed (missing file, permission or sharing conflict)"
	.section	.rodata
.Lhrdbf_C54:
	.string	"OS seek failed"
.Lhrdbf_C55:
	.string	"file size "
.Lhrdbf_C56:
	.string	" exceeds the 1 GiB limit"
	.section	.rodata
	.align 8
.Lhrdbf_C57:
	.string	"out of memory snapshotting the file"
	.section	.rodata
.Lhrdbf_C58:
	.string	"OS read failed"
	.section	.rodata
	.align 8
.Lhrdbf_C59:
	.string	"file changed size while being read"
	.text
	.p2align 4
	.type	hrdbf_file_open.part.0, @function
hrdbf_file_open.part.0:
.Lhrdbf_entry_hrdbf_file_open.part.0:
	pushq	%r13
	xorl	%eax, %eax
	movl	$0, %r10d
	movl	$257, %r8d
	pushq	%r12
	pushq	%rbp
	movq	%rdi, %rbp
	pushq	%rbx
	subq	$24, %rsp
	cmpl	$1, %edx
	movb	$0, 32977(%rdi)
	sete	%al
	movl	%eax, 32960(%rdi)
	sete	%al
	movq	$-100, %rdi
	movzbl	%al, %eax
	leaq	524288(%rax,%rax), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1703:
	movq	%r8, %rax
	syscall
	movq	%rax, %r12
	cmpq	$-4, %rax
	je	.Lhrdbf_1703
	testq	%rax, %rax
	js	.Lhrdbf_1741
	movl	$8, %r8d
	xorl	%ebx, %ebx
	movl	$2, %edx
	movq	%r12, %rdi
	movq	%r8, %rax
	movq	%rbx, %rsi
	syscall
	movl	$.Lhrdbf_C54, %esi
	movq	%rax, %r13
	movq	%rax, %rdx
	testq	%rax, %rax
	js	.Lhrdbf_1739
	cmpq	$32, %rax
	jle	.Lhrdbf_1742
	cmpq	$1073741824, %rax
	jg	.Lhrdbf_1743
	movq	%r8, %rax
	movq	%rbx, %rsi
	movq	%rbx, %rdx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1744
	movq	%r13, 32952(%rbp)
	xorl	%r9d, %r9d
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movl	$34, %r10d
	movl	$9, %eax
	movl	$3, %edx
	movq	$-1, %r8
	syscall
	cmpq	$-4095, %rax
	jb	.Lhrdbf_1712
	movq	$0, 32944(%rbp)
.Lhrdbf_1713:
	movq	$0, 32952(%rbp)
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C57, %esi
	call .Lhrdbf_entry_hrdbf_local_fset
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
	syscall
	movl	$8, %r10d
	testq	%rax, %rax
	js	.Lhrdbf_1740
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1707:
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_file_close
	testl	%eax, %eax
	cmovne	%eax, %r10d
.Lhrdbf_1702:
	addq	$24, %rsp
	movl	%r10d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1747:
	movq	%rax, %rdx
	movl	$.Lhrdbf_C58, %esi
.Lhrdbf_1739:
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ferr
.Lhrdbf_1738:
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%rbx, %rdx
	syscall
	movl	$7, %r10d
	jmp	.Lhrdbf_1707
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1712:
	movq	%rax, 32944(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.Lhrdbf_1713
	movq	32952(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%ebx, %ebx
	testq	%rdx, %rdx
	jne	.Lhrdbf_1714
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1715:
	leaq	15(%rsp), %rsi
	xorl	%r8d, %r8d
	movl	$1, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1718:
	movq	%r8, %rax
	movq	%r12, %rdi
	syscall
	movq	%rax, %rbx
	cmpq	$-4, %rax
	je	.Lhrdbf_1718
	testq	%rax, %rax
	jne	.Lhrdbf_1745
	movq	32952(%rbp), %rdx
	movq	32944(%rbp), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_open
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1720
	movl	32960(%rbp), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_1746
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%rbx, %rdx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_1702
	jmp	.Lhrdbf_1740
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1748:
	movq	32944(%rbp), %rsi
.Lhrdbf_1714:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%rbx, %rax
	movq	%r12, %rdi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_1716
	testq	%rax, %rax
	jle	.Lhrdbf_1747
	addq	%rax, %r8
.Lhrdbf_1716:
	movq	32952(%rbp), %rdx
	cmpq	%r8, %rdx
	ja	.Lhrdbf_1748
	jmp	.Lhrdbf_1715
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1743:
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C55, %esi
	call .Lhrdbf_entry_hrdbf_local_fset
	movq	%r13, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fdec
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C56, %esi
	call .Lhrdbf_entry_hrdbf_local_fcat
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%rbx, %rdx
	syscall
	movl	$4, %r10d
	testq	%rax, %rax
	jns	.Lhrdbf_1707
	jmp	.Lhrdbf_1740
.Lhrdbf_1745:
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C59, %esi
	call .Lhrdbf_entry_hrdbf_local_fset
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%r8, %rsi
	movq	%r8, %rdx
	syscall
.Lhrdbf_1740:
	movl	$7, %r10d
	jmp	.Lhrdbf_1707
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1742:
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C8, %esi
	call .Lhrdbf_entry_hrdbf_local_fset
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%rbx, %rdx
	syscall
	movl	$1, %r10d
	testq	%rax, %rax
	jns	.Lhrdbf_1707
	jmp	.Lhrdbf_1740
.Lhrdbf_1741:
	movq	%rax, %rdx
	movl	$.Lhrdbf_C53, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ferr
	movl	$7, %r10d
	jmp	.Lhrdbf_1702
.Lhrdbf_1744:
	movl	$.Lhrdbf_C54, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fset
	jmp	.Lhrdbf_1738
.Lhrdbf_1720:
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%rbx, %rdx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_1707
	jmp	.Lhrdbf_1740
.Lhrdbf_1746:
	movq	%r12, 32968(%rbp)
	movb	$1, 32976(%rbp)
	jmp	.Lhrdbf_1702
	.size	hrdbf_file_open.part.0, .-hrdbf_file_open.part.0
	.section	.rodata
.Lhrdbf_C60:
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
	movl	$.Lhrdbf_C60, %esi
	movq	%r8, %rax
	movq	%r8, %rdx
	syscall
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$41520, %r8, %rax
	leaq	hrdbf_wa_tab(%rax), %r9
	movq	$0, hrdbf_wa_tab+33144(%rax)
	movq	$0, hrdbf_wa_tab+33152(%rax)
	movq	$0, hrdbf_wa_tab+33160(%rax)
	movq	$0, hrdbf_wa_tab+33168(%rax)
	movq	33176(%r9), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1751
	movq	33192(%r9), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1751
	movq	$0, 33176(%r9)
	movq	$0, 33192(%r9)
.Lhrdbf_1751:
	imulq	$41520, %r8, %r8
	addq	$hrdbf_wa_tab, %r8
	movq	33184(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1754
	movq	33200(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1754
	movq	$0, 33184(%r8)
	movq	$0, 33200(%r8)
.Lhrdbf_1754:
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$41520, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	call .Lhrdbf_entry_hrdbf_file_close
	xorl	%edx, %edx
	movl	$60, %eax
	movl	$1, %edi
	movq	%rdx, %rsi
	syscall
	.size	hrdbf_app_field_missing, .-hrdbf_app_field_missing
	.section	.rodata
.Lhrdbf_C61:
	.string	"table format not supported"
	.section	.rodata
	.align 8
.Lhrdbf_C62:
	.byte 104,98,99,58,32,68,66,70,32,102,105,108,101,110,97,109,101,32,108,101,110,103,116,104,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbf_C63:
	.byte 104,98,99,58,32,68,66,70,32,102,105,108,101,110,97,109,101,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.section	.rodata
.Lhrdbf_C64:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.section	.rodata
	.align 8
.Lhrdbf_C65:
	.byte 104,98,99,58,32,68,66,70,32,111,112,101,110,32,109,111,100,101,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbf_C66:
	.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,108,111,110,103,101,114,32,116,104,97,110,32,54,51,32,99,104,97,114,97,99,116,101,114,115,10,0
	.align 8
.Lhrdbf_C67:
	.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,97,108,114,101,97,100,121,32,105,110,32,117,115,101,32,98,121,32,97,110,111,116,104,101,114,32,111,112,101,110,32,119,111,114,107,97,114,101,97,10,0
	.section	.rodata
.Lhrdbf_C68:
	.string	"hbc: DBF open rejected: "
	.section	.rodata
	.align 8
.Lhrdbf_C69:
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
	je	.Lhrdbf_1757
	movl	$hrdbf_wa_tab+40, %edx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1759:
	cmpb	$0, (%rdx)
	je	.Lhrdbf_1758
	addl	$1, %eax
	addq	$41520, %rdx
	cmpl	$8, %eax
	jne	.Lhrdbf_1759
	movl	$.Lhrdbf_C69, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1758:
	movl	%eax, hrdbf_wa_cur(%rip)
.Lhrdbf_1757:
	leaq	-1(%rsi), %rax
	cmpq	$4094, %rax
	ja	.Lhrdbf_1863
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1761
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1822:
	movq	%rbx, %r8
.Lhrdbf_1761:
	movzbl	(%r10,%r8), %eax
	testb	%al, %al
	je	.Lhrdbf_1864
	leaq	1(%r8), %rbx
	movb	%al, 80(%rsp,%r8)
	leaq	80(%rsp), %r12
	cmpq	%rbx, %rsi
	jne	.Lhrdbf_1822
	movl	hrdbf_wa_cur(%rip), %r15d
	movb	$0, 80(%rsp,%rbx)
	imulq	$41520, %r15, %r13
	movq	$0, hrdbf_wa_tab+33144(%r13)
	movq	$0, hrdbf_wa_tab+33152(%r13)
	movq	$0, hrdbf_wa_tab+33160(%r13)
	movq	$0, hrdbf_wa_tab+33168(%r13)
	addq	$hrdbf_wa_tab, %r13
	movq	33176(%r13), %r14
	testq	%r14, %r14
	je	.Lhrdbf_1865
	movl	$11, %r15d
	movq	33192(%r13), %rsi
	xorl	%edx, %edx
	movq	%r14, %rdi
	movq	%r15, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1866
	movq	33184(%r13), %rdi
	movq	$0, 33176(%r13)
	movq	$0, 33192(%r13)
	testq	%rdi, %rdi
	je	.Lhrdbf_1861
	movq	33200(%r13), %rsi
	movq	%r15, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1770
.Lhrdbf_1860:
	movq	$0, 33184(%r13)
	movq	$0, 33200(%r13)
.Lhrdbf_1861:
	movl	hrdbf_wa_cur(%rip), %r15d
.Lhrdbf_1765:
	imulq	$41520, %r15, %rax
	xorl	%edx, %edx
	addq	$hrdbf_wa_tab, %rax
	cmpq	$0, 8(%rsp)
	setne	%dl
	cmpq	$2, (%rsp)
	movq	$0, 33216(%rax)
	movq	$0, 33224(%rax)
	movl	$0, 41440(%rax)
	movb	$0, 37344(%rax)
	movl	%edx, 33232(%rax)
	ja	.Lhrdbf_1867
	sete	%dl
	xorl	%esi, %esi
	movzbl	%dl, %edx
	movl	%edx, 41444(%rax)
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1773:
	movzbl	(%r10,%rax), %ecx
	movq	%rax, %rdx
	addq	$1, %rax
	cmpb	$47, %cl
	cmove	%rax, %rsi
	cmpq	%rdx, %r8
	jne	.Lhrdbf_1773
	cmpq	%rbx, %rsi
	jnb	.Lhrdbf_1774
	movq	%rsi, %rax
	jmp	.Lhrdbf_1776
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1823:
	movq	%rdx, %rax
.Lhrdbf_1776:
	cmpb	$46, (%r10,%rax)
	leaq	1(%rax), %rdx
	cmove	%rax, %rbx
	cmpq	%r8, %rax
	jne	.Lhrdbf_1823
	imulq	$41520, %r15, %rax
	movq	%rbx, hrdbf_wa_tab+37336(%rax)
	testq	%rbx, %rbx
	je	.Lhrdbf_1777
.Lhrdbf_1820:
	imulq	$41520, %r15, %r11
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1779:
	movzbl	(%r10,%rdx), %eax
	leal	-97(%rax), %edi
	leal	-32(%rax), %ecx
	cmpb	$26, %dil
	cmovb	%ecx, %eax
	movb	%al, hrdbf_wa_tab+33236(%r11,%rdx)
	addq	$1, %rdx
	cmpq	%rbx, %rdx
	jb	.Lhrdbf_1779
	testq	%r9, %r9
	je	.Lhrdbf_1868
.Lhrdbf_1780:
	xorl	%eax, %eax
	leaq	15(%rsp), %r8
	testq	%rbp, %rbp
	jne	.Lhrdbf_1783
	jmp	.Lhrdbf_1781
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1785:
	cmpq	$63, %rax
	je	.Lhrdbf_1786
.Lhrdbf_1783:
	movzbl	(%r9,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %esi
	leal	-32(%rdx), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %edx
	movb	%dl, (%r8,%rax)
	cmpq	%rax, %rbp
	jne	.Lhrdbf_1785
.Lhrdbf_1781:
	xorl	%edx, %edx
	xorl	%esi, %esi
	jmp	.Lhrdbf_1793
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1789:
	addq	$1, %rsi
	addq	$41520, %rdx
	cmpq	$8, %rsi
	je	.Lhrdbf_1869
.Lhrdbf_1793:
	cmpq	%rsi, %r15
	je	.Lhrdbf_1789
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.Lhrdbf_1789
	cmpq	%rbp, hrdbf_wa_tab+41512(%rdx)
	jne	.Lhrdbf_1789
	testq	%rbp, %rbp
	je	.Lhrdbf_1790
	xorl	%eax, %eax
	leaq	16(%rsp), %rcx
	jmp	.Lhrdbf_1792
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1870:
	addq	$1, %rax
	cmpq	%rax, %rbp
	je	.Lhrdbf_1790
.Lhrdbf_1792:
	movzbl	(%rcx,%rax), %edi
	cmpb	%dil, hrdbf_wa_tab+41448(%rdx,%rax)
	je	.Lhrdbf_1870
	cmpq	%rax, %rbp
	jne	.Lhrdbf_1789
.Lhrdbf_1790:
	movl	$.Lhrdbf_C67, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1866:
	movq	33184(%r13), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1770
	movq	33200(%r13), %rsi
	movq	%r15, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1770
	movq	$0, 33184(%r13)
	movq	$0, 33200(%r13)
.Lhrdbf_1770:
	movl	$.Lhrdbf_C64, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1869:
	testq	%rbp, %rbp
	je	.Lhrdbf_1798
	imulq	$41520, %r15, %rdi
	xorl	%eax, %eax
	leaq	16(%rsp), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1797:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, hrdbf_wa_tab+41448(%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbp
	jne	.Lhrdbf_1797
.Lhrdbf_1798:
	imulq	$41520, %r15, %r13
	movl	(%rsp), %r10d
	leaq	hrdbf_wa_tab(%r13), %r14
	movq	%rbp, 41512(%r14)
	movq	%r14, %rdi
	movb	$0, 32977(%r14)
	call .Lhrdbf_entry_hrdbf_file_close
	testl	%eax, %eax
	jne	.Lhrdbf_1795
	movl	%r10d, %edx
	movq	%r12, %rsi
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_file_open.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_1795
	movl	33232(%r14), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_1756
	leaq	4(%rbx), %rax
	cmpq	$4095, %rax
	jbe	.Lhrdbf_1871
.Lhrdbf_1756:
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
.Lhrdbf_1865:
	movq	33184(%r13), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1765
	movq	33200(%r13), %rsi
	movl	$11, %eax
	movq	%r14, %rdx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_1860
	jmp	.Lhrdbf_1770
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1868:
	cmpq	%rbx, %rsi
	jnb	.Lhrdbf_1824
	movq	%rbx, %rbp
	leaq	15(%rsp), %r8
	leaq	(%r10,%rsi), %r9
	xorl	%eax, %eax
	subq	%rsi, %rbp
	jmp	.Lhrdbf_1782
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1788:
	cmpq	$63, %rax
	je	.Lhrdbf_1786
.Lhrdbf_1782:
	movzbl	(%r9,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %esi
	leal	-32(%rdx), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %edx
	movb	%dl, (%r8,%rax)
	cmpq	%rbp, %rax
	jne	.Lhrdbf_1788
	jmp	.Lhrdbf_1781
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1786:
	movl	$.Lhrdbf_C66, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_1871:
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
.Lhrdbf_1809:
	movq	%r9, %rax
	movq	%r12, %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_1809
	movq	%rax, %r8
	cmpq	$-2, %rax
	je	.Lhrdbf_1756
	cmpq	$-20, %rax
	je	.Lhrdbf_1756
	testq	%rax, %rax
	js	.Lhrdbf_1810
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
	syscall
.Lhrdbf_1810:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41520, %rax, %rax
	movl	hrdbf_wa_tab+41444(%rax), %edx
	leaq	hrdbf_wa_tab(%rax), %r8
	testl	%edx, %edx
	je	.Lhrdbf_1811
	movl	$4, 41440(%r8)
	jmp	.Lhrdbf_1756
.Lhrdbf_1777:
	testq	%r9, %r9
	jne	.Lhrdbf_1780
.Lhrdbf_1824:
	xorl	%ebp, %ebp
	jmp	.Lhrdbf_1781
.Lhrdbf_1774:
	imulq	$41520, %r15, %rax
	movq	%rbx, hrdbf_wa_tab+37336(%rax)
	jmp	.Lhrdbf_1820
.Lhrdbf_1811:
	leaq	hrdbf_wa_tab+33144(%rax), %r10
	movq	$0, hrdbf_wa_tab+33144(%rax)
	movq	$0, 8(%r10)
	movq	$0, 16(%r10)
	movq	$0, 24(%r10)
	movq	33176(%r8), %rbp
	testq	%rbp, %rbp
	je	.Lhrdbf_1812
	movl	$11, %r9d
	movq	33192(%r8), %rsi
	xorl	%edx, %edx
	movq	%rbp, %rdi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1872
	movq	33184(%r8), %rdi
	movq	$0, 33176(%r8)
	movq	$0, 33192(%r8)
	testq	%rdi, %rdi
	je	.Lhrdbf_1817
	movq	33200(%r8), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1815
.Lhrdbf_1862:
	movq	$0, 33184(%r8)
	movq	$0, 33200(%r8)
.Lhrdbf_1817:
	movl	$1, %ecx
	movq	%r8, %rdx
	movq	%r12, %rsi
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrntx_file_open.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_1815
	movl	hrdbf_wa_cur(%rip), %ecx
	addq	$5, %rbx
	xorl	%eax, %eax
	imulq	$41520, %rcx, %rcx
	movl	$1, hrdbf_wa_tab+41440(%rcx)
.Lhrdbf_1819:
	movzbl	(%r12,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37344(%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.Lhrdbf_1819
	jmp	.Lhrdbf_1756
.Lhrdbf_1872:
	movq	33184(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1815
	movq	33200(%r8), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1815
	movq	$0, 33184(%r8)
	movq	$0, 33200(%r8)
.Lhrdbf_1815:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41520, %rax, %rax
	movl	$3, hrdbf_wa_tab+41440(%rax)
	jmp	.Lhrdbf_1756
.Lhrdbf_1812:
	movq	33184(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1817
	movq	33200(%r8), %rsi
	movl	$11, %eax
	movq	%rbp, %rdx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_1862
	jmp	.Lhrdbf_1815
.Lhrdbf_1864:
	movl	$.Lhrdbf_C63, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_1867:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_1795:
	imulq	$41520, %r15, %rcx
	leaq	hrdbf_wa_tab+32778(%r13), %r8
	cmpb	$0, hrdbf_wa_tab+32977(%rcx)
	je	.Lhrdbf_1801
	leaq	hrdbf_wa_tab+32977(%r13), %r8
.Lhrdbf_1801:
	cmpb	$0, (%r8)
	jne	.Lhrdbf_1802
	subl	$2, %eax
	movl	$.Lhrdbf_C61, %r8d
	cmpl	$6, %eax
	ja	.Lhrdbf_1802
	movq	hrdbf_local_CSWTCH.662(,%rax,8), %r8
.Lhrdbf_1802:
	xorl	%edx, %edx
.Lhrdbf_1803:
	addq	$1, %rdx
	cmpb	$0, .Lhrdbf_C68(%rdx)
	jne	.Lhrdbf_1803
	movl	$1, %eax
	movl	$2, %edi
	movl	$.Lhrdbf_C68, %esi
	syscall
	xorl	%edx, %edx
	cmpb	$0, (%r8)
	je	.Lhrdbf_1804
.Lhrdbf_1805:
	addq	$1, %rdx
	cmpb	$0, (%r8,%rdx)
	jne	.Lhrdbf_1805
.Lhrdbf_1804:
	movl	$1, %r9d
	movl	$2, %edi
	movq	%r8, %rsi
	movq	%r9, %rax
	syscall
	movl	$.Lhrdbf_C60, %esi
	movq	%r9, %rax
	movq	%r9, %rdx
	syscall
	call .Lhrdbf_entry_hrdbf_app_exit
.Lhrdbf_1863:
	movl	$.Lhrdbf_C62, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_open_impl, .-hrdbf_app_open_impl
	.p2align 4
	.globl	hrdbf_file_open
	.type	hrdbf_file_open, @function
hrdbf_file_open:
.Lhrdbf_entry_hrdbf_file_open:
	endbr64
	movb	$0, 32977(%rdi)
	movq	%rdi, %r8
	movq	%rsi, %r10
	movl	%edx, %r9d
	cmpb	$0, 32976(%rdi)
	movq	$0, (%rdi)
	movq	$0, 8(%rdi)
	movl	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movl	$16842752, 36(%rdi)
	movb	$0, 40(%rdi)
	movl	$0, 32960(%rdi)
	jne	.Lhrdbf_1874
	movq	32944(%rdi), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1876
	movq	32952(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1873
.Lhrdbf_1882:
	movq	$0, 32944(%r8)
	movq	$0, 32952(%r8)
.Lhrdbf_1876:
	movl	%r9d, %edx
	movq	%r10, %rsi
	movq	%r8, %rdi
	jmp .Lhrdbf_entry_hrdbf_file_open.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1874:
	xorl	%edx, %edx
	movq	32968(%rdi), %rdi
	movl	$3, %eax
	movq	%rdx, %rsi
	syscall
	movb	$0, 32976(%r8)
	movq	32944(%r8), %rdi
	movq	$0, 32968(%r8)
	testq	%rax, %rax
	js	.Lhrdbf_1886
	testq	%rdi, %rdi
	je	.Lhrdbf_1876
	movq	32952(%r8), %rsi
	movl	$11, %eax
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_1882
.Lhrdbf_1873:
	movl	$7, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1886:
	testq	%rdi, %rdi
	je	.Lhrdbf_1873
	movq	32952(%r8), %rsi
	movl	$11, %eax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1873
	movq	$0, 32944(%r8)
	movl	$7, %eax
	movq	$0, 32952(%r8)
	ret
	.size	hrdbf_file_open, .-hrdbf_file_open
	.p2align 4
	.globl	hrdbf_file_write_record
	.type	hrdbf_file_write_record, @function
hrdbf_file_write_record:
.Lhrdbf_entry_hrdbf_file_write_record:
	endbr64
	movl	32960(%rdi), %edx
	movq	%rdi, %r8
	movl	$6, %eax
	testl	%edx, %edx
	je	.Lhrdbf_1887
	cmpb	$0, 32976(%rdi)
	je	.Lhrdbf_1887
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_1887
	movl	$1, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_1887
	movl	16(%rdi), %edx
	cmpq	%rsi, %rdx
	jb	.Lhrdbf_1887
	leaq	-1(%rsi), %r10
	movzwl	34(%rdi), %edx
	movzwl	32(%rdi), %eax
	movl	$18, %r9d
	movq	%r10, %rsi
	imulq	%rdx, %rsi
	leaq	(%rsi,%rax), %r10
	movq	32944(%rdi), %rsi
	addq	%r10, %rsi
	testq	%rdx, %rdx
	je	.Lhrdbf_1891
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1889:
	movq	32968(%r8), %rdi
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_1889
	testq	%rax, %rax
	jle	.Lhrdbf_1897
	cmpq	%rdx, %rax
	ja	.Lhrdbf_1897
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_1889
.Lhrdbf_1891:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1897:
	movl	$7, %eax
.Lhrdbf_1887:
	ret
	.size	hrdbf_file_write_record, .-hrdbf_file_write_record
	.p2align 4
	.globl	hrdbf_file_append
	.type	hrdbf_file_append, @function
hrdbf_file_append:
.Lhrdbf_entry_hrdbf_file_append:
	endbr64
	movl	32960(%rdi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_1906
	cmpb	$0, 32976(%rdi)
	je	.Lhrdbf_1906
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_1906
	jmp .Lhrdbf_entry_hrdbf_file_append.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1906:
	movl	$6, %eax
	ret
	.size	hrdbf_file_append, .-hrdbf_file_append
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
	je	.Lhrdbf_1913
	movq	(%rdi), %r9
	movq	16(%rdi), %r8
	xorl	%r10d, %r10d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1918:
	movl	%r11d, %edi
	subl	%r10d, %edi
	shrl $1, %edi
	leal	(%rdi,%r10), %eax
	movl	4(%r8,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.Lhrdbf_1931
	xorl	%eax, %eax
	addq	%r9, %rcx
	jmp	.Lhrdbf_1917
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1915:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_1931
.Lhrdbf_1917:
	movzbl	(%rsi,%rax), %r14d
	cmpb	%r14b, (%rcx,%rax)
	je	.Lhrdbf_1915
	jnb	.Lhrdbf_1931
	leal	1(%rdi), %r10d
.Lhrdbf_1914:
	cmpl	%r11d, %r10d
	jb	.Lhrdbf_1918
	movl	24(%rbx), %r11d
	cmpl	%r10d, %r11d
	jbe	.Lhrdbf_1922
	movl	%r10d, %eax
	leaq	(%r8,%rax,8), %rax
.Lhrdbf_1921:
	movl	4(%rax), %ecx
	testq	%rdx, %rdx
	je	.Lhrdbf_1923
	xorl	%eax, %eax
	addq	%r9, %rcx
	jmp	.Lhrdbf_1924
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1956:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_1923
.Lhrdbf_1924:
	movzbl	(%rsi,%rax), %edi
	cmpb	%dil, (%rcx,%rax)
	je	.Lhrdbf_1956
.Lhrdbf_1922:
	testl	%ebp, %ebp
	je	.Lhrdbf_1912
	testl	%r12d, %r12d
	jne	.Lhrdbf_1957
	movl	%r10d, %r11d
.Lhrdbf_1912:
	popq	%rbx
	movl	%r11d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1931:
	movl	%edi, %r11d
	jmp	.Lhrdbf_1914
.Lhrdbf_1923:
	movl	$1, 0(%r13)
	movl	%r10d, %r11d
	testl	%r12d, %r12d
	je	.Lhrdbf_1912
	movl	24(%rbx), %r11d
	cmpl	%r10d, %r11d
	jbe	.Lhrdbf_1925
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1930:
	movl	%r11d, %edi
	subl	%r10d, %edi
	shrl $1, %edi
	leal	(%rdi,%r10), %eax
	movl	4(%r8,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.Lhrdbf_1926
	xorl	%eax, %eax
	addq	%r9, %rcx
	jmp	.Lhrdbf_1929
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1927:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_1926
.Lhrdbf_1929:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, (%rcx,%rax)
	je	.Lhrdbf_1927
	jb	.Lhrdbf_1926
	movl	%edi, %r11d
.Lhrdbf_1928:
	cmpl	%r11d, %r10d
	jb	.Lhrdbf_1930
.Lhrdbf_1925:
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
.Lhrdbf_1926:
	leal	1(%rdi), %r10d
	jmp	.Lhrdbf_1928
.Lhrdbf_1957:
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
.Lhrdbf_1913:
	movl	24(%rdi), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbf_1912
	movq	16(%rdi), %r8
	movq	(%rdi), %r9
	xorl	%r10d, %r10d
	movq	%r8, %rax
	jmp	.Lhrdbf_1921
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
	je	.Lhrdbf_1962
	movq	%rsi, %r10
	testq	%rsi, %rsi
	je	.Lhrdbf_1962
	cmpb	$0, 40(%rax)
	je	.Lhrdbf_1962
	movq	%rdi, %rbp
	movzwl	24(%rsp), %edi
	testw	%di, %di
	je	.Lhrdbf_1962
	cmpq	$0, 16(%rsp)
	je	.Lhrdbf_1962
	movl	%ecx, %ebx
	movq	%rbx, %rcx
	movq	%rbx, 56(%rsp)
	salq	$4, %rcx
	cmpq	%r9, %rcx
	ja	.Lhrdbf_1962
	movzwl	18(%rsi), %ecx
	movw	%cx, 100(%rsp)
	testw	%cx, %cx
	je	.Lhrdbf_1962
	movzwl	%cx, %r11d
	movzwl	%di, %esi
	leaq	8(%rsi), %r13
	movq	%r11, %rcx
	leaq	4(%r11,%r11), %r12
	movq	%r11, 64(%rsp)
	imulq	%r13, %rcx
	addq	%r12, %rcx
	cmpq	$1024, %rcx
	ja	.Lhrdbf_1962
	leaq	1(%r11), %rdi
	movq	%rdi, 72(%rsp)
	cmpq	%r11, %rbx
	ja	.Lhrdbf_1963
	testq	%rbx, %rbx
	je	.Lhrdbf_2008
.Lhrdbf_1964:
	salq	$4, %rdx
	movzwl	32(%rax), %ecx
	movq	56(%rsp), %r9
	movzwl	56(%rdx,%rax), %edx
	movzwl	34(%rax), %edi
	addq	%rdx, %rcx
	movq	16(%rsp), %rdx
	addq	(%rax), %rcx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1966:
	leal	1(%rax), %r8d
	addq	$1, %rax
	movq	%rcx, 8(%rdx)
	addq	$16, %rdx
	movl	%r8d, -16(%rdx)
	addq	%rdi, %rcx
	cmpq	%rax, %r9
	ja	.Lhrdbf_1966
	cmpq	$1, 56(%rsp)
	jbe	.Lhrdbf_1985
	movq	16(%rsp), %r11
	movq	%r13, 32(%rsp)
	movl	$1, %r15d
	movq	56(%rsp), %r13
	leaq	16(%r11), %r14
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1973:
	movl	(%r14), %ebx
	movq	8(%r14), %rcx
	movq	%r14, %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1968:
	movl	-16(%rdi), %r8d
	movq	-8(%rdi), %rdx
	movq	%rdi, %r9
	xorl	%eax, %eax
	movl	%r8d, 8(%rsp)
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1972:
	movzbl	(%rdx,%rax), %r8d
	cmpb	%r8b, (%rcx,%rax)
	jne	.Lhrdbf_2009
	addq	$1, %rax
	cmpq	%rax, %rsi
	ja	.Lhrdbf_1972
	movl	8(%rsp), %r8d
	cmpl	%ebx, %r8d
	jbe	.Lhrdbf_1969
.Lhrdbf_1971:
	movdqu	-16(%rdi), %xmm0
	subq	$16, %rdi
	movups	%xmm0, 16(%rdi)
	cmpq	%rdi, %r11
	jne	.Lhrdbf_1968
	movq	%r11, %r9
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1969:
	addq	$1, %r15
	movl	%ebx, (%r9)
	addq	$16, %r14
	movq	%rcx, 8(%r9)
	cmpq	%r15, %r13
	jne	.Lhrdbf_1973
	movq	32(%rsp), %r13
.Lhrdbf_1985:
	movq	56(%rsp), %rax
	movq	64(%rsp), %rbx
	xorl	%edx, %edx
	leaq	1(%rax,%rbx), %rax
	divq	72(%rsp)
	movq	%rax, 40(%rsp)
	cmpq	%rbx, %rax
	jbe	.Lhrdbf_1965
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1962:
	xorl	%eax, %eax
.Lhrdbf_1958:
	addq	$120, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_1963:
	movq	64(%rsp), %rbx
	movq	%rbx, %rcx
	imulq	%rbx, %rcx
	cmpq	%rcx, 56(%rsp)
	jbe	.Lhrdbf_1964
	jmp	.Lhrdbf_1962
.Lhrdbf_2008:
	movq	$1, 40(%rsp)
.Lhrdbf_1965:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1974:
	movzbl	(%r10,%rax), %edx
	movb	%dl, 0(%rbp,%rax)
	addq	$1, %rax
	cmpq	$1024, %rax
	jne	.Lhrdbf_1974
	movq	40(%rsp), %rax
	testq	%rax, %rax
	je	.Lhrdbf_1975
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
.Lhrdbf_1978:
	movq	32(%rsp), %rbx
	cmpq	%rbx, 88(%rsp)
	je	.Lhrdbf_2010
	movzbl	100(%rsp), %eax
	movzwl	24(%rsp), %ebx
	movb	%al, (%r15)
	movzbl	102(%rsp), %eax
	movb	%al, 1(%r15)
	movq	64(%rsp), %rax
	movq	%rax, 8(%rsp)
.Lhrdbf_1977:
	movq	48(%rsp), %rax
	movq	16(%rsp), %rdi
	xorl	%r14d, %r14d
	salq	$4, %rax
	leaq	(%rdi,%rax), %rbp
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1980:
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
	call .Lhrdbf_entry_hrdbf_local_nxputslot
	popq	%r10
	popq	%r11
	cmpq	8(%rsp), %r14
	jne	.Lhrdbf_1980
.Lhrdbf_1981:
	pushq	%rbx
	movq	%r15, %rdi
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	pushq	$0
	movq	24(%rsp), %rsi
	movq	%r13, %rcx
	movq	%r12, %rdx
	addq	$1024, %r15
	call .Lhrdbf_entry_hrdbf_local_nxputslot
	movq	88(%rsp), %rsi
	addq	$1, 48(%rsp)
	addq	%rsi, 64(%rsp)
	movq	48(%rsp), %rax
	subq	%rsi, 96(%rsp)
	popq	%rbp
	popq	%r14
	cmpq	40(%rsp), %rax
	jne	.Lhrdbf_1978
	movq	40(%rsp), %rax
	movq	104(%rsp), %rbp
	movl	%ebx, 8(%rsp)
	cmpq	$1, %rax
	je	.Lhrdbf_1975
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
	jmp	.Lhrdbf_1982
.Lhrdbf_1988:
	movq	%rdx, %r12
.Lhrdbf_1982:
	leaq	-1(%r12), %rsi
	cmpq	%rbx, 56(%rsp)
	jbe	.Lhrdbf_1962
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
	call .Lhrdbf_entry_hrdbf_local_nxputslot
	addq	88(%rsp), %rbx
	leaq	1(%r12), %rdx
	popq	%r8
	popq	%r9
	cmpq	40(%rsp), %rdx
	jne	.Lhrdbf_1988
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
	call .Lhrdbf_entry_hrdbf_local_nxputslot
	movq	%r15, %rax
	movl	%r15d, %ecx
	movl	%r15d, %edx
	shrl	$16, %ecx
	movzbl	%ah, %esi
	shrl	$24, %edx
	popq	%rax
	movl	$2, %eax
	popq	%rdi
.Lhrdbf_1983:
	addq	40(%rsp), %rax
	movb	$0, 4(%rbp)
	movb	%sil, 5(%rbp)
	salq	$10, %rax
	movb	%cl, 6(%rbp)
	movb	%dl, 7(%rbp)
	jmp	.Lhrdbf_1958
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2009:
	jb	.Lhrdbf_1971
	jmp	.Lhrdbf_1969
.Lhrdbf_2010:
	movq	80(%rsp), %rax
	cmpq	%rax, 64(%rsp)
	jb	.Lhrdbf_1962
	movzbl	%ah, %ebx
	movb	%al, (%r15)
	movb	%bl, 1(%r15)
	movzwl	24(%rsp), %ebx
	testq	%rax, %rax
	jne	.Lhrdbf_1987
	movq	$0, 8(%rsp)
	jmp	.Lhrdbf_1981
.Lhrdbf_1987:
	movq	80(%rsp), %rax
	movq	%rax, 8(%rsp)
	jmp	.Lhrdbf_1977
.Lhrdbf_1975:
	movl	$4, %esi
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.Lhrdbf_1983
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
	je	.Lhrdbf_2016
	movq	%rsi, %rbp
	testq	%rsi, %rsi
	je	.Lhrdbf_2016
	cmpb	$0, 40(%rcx)
	movq	%rcx, %rbx
	je	.Lhrdbf_2016
	testw	%r14w, %r14w
	je	.Lhrdbf_2016
	movq	%r8, %r13
	testq	%r8, %r8
	je	.Lhrdbf_2016
	movl	%r11d, %r10d
	movq	%r10, %rax
	salq	$4, %rax
	cmpq	%r9, %rax
	ja	.Lhrdbf_2016
	movl	(%rsi), %eax
	movq	8(%rcx), %rdx
	cmpl	$1023, %eax
	jbe	.Lhrdbf_2016
	testl	$511, %eax
	jne	.Lhrdbf_2016
	subq	$512, %rdx
	cmpq	%rdx, %rax
	ja	.Lhrdbf_2016
	movq	%rdi, %r12
	leaq	(%rsi,%rax), %rdi
	cmpw	$3, (%rdi)
	jne	.Lhrdbf_2016
	cmpw	$1, 2(%rsi,%rax)
	jne	.Lhrdbf_2016
	leaq	128(%rsp), %rdx
	movl	$10, %esi
	movq	%r10, 16(%rsp)
	movl	%r11d, 8(%rsp)
	movq	$512, 120(%rsp)
	movq	%rdi, (%rsp)
	call .Lhrdbf_entry_hrdbf_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbf_2016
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
	jne	.Lhrdbf_2016
	movl	116(%rsp), %eax
	movl	%eax, %ecx
	movq	8(%rbx), %rax
	movl	%ecx, 36(%rsp)
	cmpl	$1023, %ecx
	jbe	.Lhrdbf_2016
	testl	$511, %ecx
	jne	.Lhrdbf_2016
	subq	$512, %rax
	movq	%rcx, 40(%rsp)
	cmpq	%rax, %rcx
	ja	.Lhrdbf_2016
	movq	16(%rsp), %r10
	movl	8(%rsp), %r11d
	movl	$1, %eax
	movl	$1, %esi
	movl	%eax, %ecx
	testq	%r10, %r10
	cmove	%eax, %r11d
	jmp	.Lhrdbf_2019
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2021:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.Lhrdbf_2020
.Lhrdbf_2019:
	movl	%esi, %edx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%edx, %r11d
	ja	.Lhrdbf_2021
.Lhrdbf_2020:
	movzwl	%r14w, %esi
	movl	$16, %edx
	movl	%ecx, %eax
	movl	$3, %r8d
	movl	%esi, 88(%rsp)
	cmpl	%edx, %ecx
	cmovb	%edx, %eax
	movl	$1, %edx
.Lhrdbf_2055:
	movl	$1, %ecx
	jmp	.Lhrdbf_2022
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2024:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.Lhrdbf_2023
.Lhrdbf_2022:
	movl	%edx, %edi
	sall	%cl, %edi
	subl	$1, %edi
	cmpl	%edi, %esi
	ja	.Lhrdbf_2024
	movl	%ecx, %edi
	leal	0(,%r8,4), %ecx
	subl	%edi, %ecx
	addl	%ecx, %ecx
	cmpl	$32, %ecx
	ja	.Lhrdbf_2023
	cmpl	%ecx, %eax
	ja	.Lhrdbf_2023
	movl	%edx, %r9d
	sall	%cl, %r9d
	subl	$1, %r9d
	cmpl	16(%rbx), %r9d
	jnb	.Lhrdbf_2095
.Lhrdbf_2023:
	cmpl	$6, %r8d
	je	.Lhrdbf_2016
	addl	$1, %r8d
	jmp	.Lhrdbf_2055
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2016:
	xorl	%eax, %eax
.Lhrdbf_2011:
	addq	$424, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_2095:
	movzwl	%r14w, %esi
	movl	%r8d, %eax
	movl	%ecx, 72(%rsp)
	leaq	8(%rsi), %r11
	leaq	(%rsi,%rax), %rcx
	movq	%rax, 56(%rsp)
	movq	%r11, 64(%rsp)
	cmpq	$488, %rcx
	ja	.Lhrdbf_2016
	cmpq	$500, %r11
	ja	.Lhrdbf_2016
	movl	$488, %eax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, 16(%rsp)
	testq	%r10, %r10
	je	.Lhrdbf_2057
	movq	%rax, %rcx
	xorl	%edx, %edx
	leaq	-1(%r10,%rax), %rax
	divq	%rcx
	xorl	%edx, %edx
	movq	%rax, (%rsp)
	movl	$500, %eax
	divq	%r11
	cmpq	(%rsp), %rax
	jb	.Lhrdbf_2016
.Lhrdbf_2025:
	movzwl	%r15w, %eax
	movq	%r13, %r9
	xorl	%ecx, %ecx
	addq	$2, %rax
	salq	$4, %rax
	leaq	(%rbx,%rax), %r11
	jmp	.Lhrdbf_2026
.Lhrdbf_2027:
	leal	1(%rcx), %eax
	movzwl	24(%r11), %edx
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
.Lhrdbf_2026:
	cmpq	%r10, %rcx
	jb	.Lhrdbf_2027
	movl	$16, %r15d
	movl	$1, %ebx
.Lhrdbf_2028:
	cmpq	%r10, %rbx
	jnb	.Lhrdbf_2096
	movl	0(%r13,%r15), %r11d
	movq	8(%r13,%r15), %rdx
	movq	%r15, %r9
.Lhrdbf_2029:
	movl	-16(%r13,%r9), %eax
	movq	-8(%r13,%r9), %rcx
	movl	%edi, 8(%rsp)
	movl	%eax, 24(%rsp)
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2033:
	movzbl	(%rcx,%rax), %edi
	cmpb	%dil, (%rdx,%rax)
	jne	.Lhrdbf_2097
	addq	$1, %rax
	cmpq	%rax, %rsi
	ja	.Lhrdbf_2033
	xorl	%eax, %eax
	movl	8(%rsp), %edi
	cmpl	24(%rsp), %r11d
	setb	%al
.Lhrdbf_2035:
	testl	%eax, %eax
	je	.Lhrdbf_2030
	movdqu	-16(%r13,%r9), %xmm0
	movups	%xmm0, 0(%r13,%r9)
	subq	$16, %r9
	jne	.Lhrdbf_2029
.Lhrdbf_2030:
	addq	%r13, %r9
	addq	$1, %rbx
	addq	$16, %r15
	movl	%r11d, (%r9)
	movq	%rdx, 8(%r9)
	jmp	.Lhrdbf_2028
.Lhrdbf_2057:
	movq	$1, (%rsp)
	jmp	.Lhrdbf_2025
.Lhrdbf_2097:
	sbbl	%eax, %eax
	movl	8(%rsp), %edi
	shrl	$31, %eax
	jmp	.Lhrdbf_2035
.Lhrdbf_2096:
	movq	40(%rsp), %rcx
	xorl	%eax, %eax
	addq	$1024, %rcx
	movq	%rcx, 24(%rsp)
.Lhrdbf_2037:
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, (%r12,%rax)
	addq	$1, %rax
	cmpq	%rax, 24(%rsp)
	ja	.Lhrdbf_2037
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
.Lhrdbf_2038:
	cmpq	%r15, (%rsp)
	je	.Lhrdbf_2098
	cmpq	%r15, 48(%rsp)
	je	.Lhrdbf_2059
	movq	16(%rsp), %rax
	leaq	(%rax,%rbp), %r14
	movq	%r14, 8(%rsp)
.Lhrdbf_2039:
	movq	8(%rsp), %r9
	movq	%rdx, %rax
	leaq	512(%rdx), %r11
	movq	%r9, %rcx
	subq	%rbp, %rcx
	movq	%rcx, %rbx
	movq	%r9, %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2040:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %r11
	jne	.Lhrdbf_2040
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
	je	.Lhrdbf_2060
	movl	32(%rsp), %eax
	subl	$1024, %eax
.Lhrdbf_2041:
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
	je	.Lhrdbf_2047
	movq	8(%rsp), %rcx
	movq	96(%rsp), %rax
	movq	%rbp, %r9
	salq	$4, %r9
	salq	$4, %rcx
	leaq	(%rax,%rdx), %rbx
	addq	%r13, %r9
	leaq	0(%r13,%rcx), %rax
	movq	%rax, 8(%rsp)
.Lhrdbf_2046:
	movq	%rsi, 104(%rsp)
	movl	(%r9), %ebp
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2044:
	leal	0(,%rax,8), %ecx
	movq	%rbp, %rsi
	shrq	%cl, %rsi
	movb	%sil, 24(%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %r8d
	ja	.Lhrdbf_2044
	movq	104(%rsp), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2045:
	movq	8(%r9), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	jne	.Lhrdbf_2045
	addq	$16, %r9
	subq	%rsi, %rbx
	addq	56(%rsp), %rdx
	cmpq	%r9, 8(%rsp)
	jne	.Lhrdbf_2046
.Lhrdbf_2047:
	addl	$512, 32(%rsp)
	addq	$1, %r15
	movq	%r14, %rbp
	movq	%r11, %rdx
	jmp	.Lhrdbf_2038
.Lhrdbf_2060:
	orl	$-1, %eax
	jmp	.Lhrdbf_2041
.Lhrdbf_2059:
	movq	16(%rsp), %rax
	movq	%r10, 8(%rsp)
	leaq	(%rax,%rbp), %r14
	jmp	.Lhrdbf_2039
.Lhrdbf_2098:
	movq	24(%rsp), %rcx
	movq	(%rsp), %rax
	movq	%rcx, %rbx
	cmpq	$1, %rax
	jbe	.Lhrdbf_2049
	salq	$9, %rax
	leaq	(%rax,%rcx), %rbx
	leaq	(%r12,%rbx), %rdx
	leaq	512(%rdx), %rcx
	movq	%rdx, %rax
.Lhrdbf_2050:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_2050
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
.Lhrdbf_2053:
	cmpq	%r11, %r15
	movq	%r14, %rcx
	leaq	(%r9,%rbp), %r8
	movq	%r9, %rdx
	cmove	%r10, %rcx
	salq	$4, %rcx
	leaq	-16(%r13,%rcx), %rdi
	xorl	%ecx, %ecx
.Lhrdbf_2052:
	movq	8(%rdi), %r9
	movzbl	(%r9,%rcx), %r9d
	movb	%r9b, 12(%r8,%rcx)
	addq	$1, %rcx
	cmpl	%ecx, 88(%rsp)
	ja	.Lhrdbf_2052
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
	jne	.Lhrdbf_2053
.Lhrdbf_2049:
	movq	40(%rsp), %rax
	movq	(%rsp), %rcx
	movl	%ebx, (%r12,%rax)
	xorl	%eax, %eax
	cmpq	$1, %rcx
	seta	%al
	addq	%rcx, %rax
	salq	$9, %rax
	addq	24(%rsp), %rax
	jmp	.Lhrdbf_2011
	.size	hrcdx_build, .-hrcdx_build
	.p2align 4
	.type	hrntx_file_rebuild, @function
hrntx_file_rebuild:
.Lhrdbf_entry_hrntx_file_rebuild:
	movq	(%rdi), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbf_2121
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
	je	.Lhrdbf_2101
	movq	48(%rbx), %rax
	movq	32(%rdi), %rdi
	movq	$512, 56(%rsp)
	cmpq	$2047, %rax
	jbe	.Lhrdbf_2149
	testl	$511, %eax
	jne	.Lhrdbf_2149
	movl	(%rdi), %edx
	cmpl	$1023, %edx
	jbe	.Lhrdbf_2149
	testl	$511, %edx
	jne	.Lhrdbf_2149
	subq	$512, %rax
	cmpq	%rax, %rdx
	jbe	.Lhrdbf_2152
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2149:
	movl	$1, %r8d
.Lhrdbf_2099:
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
.Lhrdbf_2101:
	movzwl	18(%rdx), %edx
	testl	%ebp, %ebp
	jne	.Lhrdbf_2112
	movl	$4, %r8d
	testw	%dx, %dx
	je	.Lhrdbf_2099
	movq	$1, 16(%rsp)
	movq	$2048, 8(%rsp)
.Lhrdbf_2113:
	movl	$9, %r14d
	movq	8(%rsp), %rsi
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
	jbe	.Lhrdbf_2148
	testq	%r13, %r13
	je	.Lhrdbf_2148
	addq	$7, %rbp
	movq	%r14, %rax
	shrq	$3, %rbp
	leaq	(%r15,%rbp), %rsi
	movq	%rsi, 24(%rsp)
	addq	16(%rsp), %rsi
	movq	%rsi, 32(%rsp)
	syscall
	movq	%rax, %r14
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_2115
	testq	%r14, %r14
	je	.Lhrdbf_2115
	movq	(%rbx), %rsi
	movq	%r15, %r9
	movq	%r14, %r8
	movq	%r12, %rcx
	movq	%rbx, %rdx
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrntx_build
	movq	%rax, %r15
	testq	%rax, %rax
	jne	.Lhrdbf_2117
	movl	$11, %r8d
	movq	8(%rsp), %rsi
	movq	%r13, %rdi
	movq	%r15, %rdx
	movq	%r8, %rax
.Lhrdbf_2151:
	syscall
	movq	24(%rsp), %rsi
	movq	%r8, %rax
	subq	(%rsp), %rsi
	movq	%r14, %rdi
	addq	16(%rsp), %rsi
	syscall
	movl	$1, %r8d
	jmp	.Lhrdbf_2099
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2112:
	movzwl	%dx, %ecx
	leal	-1(%rbp,%rdx), %eax
	xorl	%edx, %edx
	movl	$4, %r8d
	divq	%rcx
	cmpq	%rcx, %rax
	ja	.Lhrdbf_2099
	cmpq	$1, %rax
	jbe	.Lhrdbf_2114
	leaq	2(%rax), %rdx
	addq	$9, %rax
	salq	$10, %rdx
	shrq	$3, %rax
	movq	%rdx, 8(%rsp)
	movq	%rax, 16(%rsp)
	jmp	.Lhrdbf_2113
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2115:
	movq	8(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r13, %rdi
	syscall
	movl	$8, %r8d
	jmp	.Lhrdbf_2099
.Lhrdbf_2106:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r14, %rdi
	movq	16(%rsp), %rsi
	syscall
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2148:
	movl	$8, %r8d
	jmp	.Lhrdbf_2099
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2121:
	movl	$6, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2152:
	leaq	(%rdi,%rdx), %r13
	movl	$10, %esi
	leaq	64(%rsp), %rdx
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrdbf_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbf_2149
	leaq	52(%rsp), %rax
	leaq	96(%rsp), %rbp
	movq	%r13, %rdi
	xorl	%edx, %edx
	pushq	%rax
	movq	%rbp, %r8
	movl	$10, %ecx
	leaq	64(%rsp), %r9
	leaq	72(%rsp), %rsi
	call .Lhrdbf_entry_hrdbf_local_cxkey
	popq	%rdi
	testl	%eax, %eax
	jne	.Lhrdbf_2149
	movl	52(%rsp), %ecx
	movq	%rcx, %rax
	cmpl	$1023, %ecx
	jbe	.Lhrdbf_2149
	andl	$511, %eax
	movl	%eax, 8(%rsp)
	jne	.Lhrdbf_2149
	movq	48(%rbx), %rax
	subq	$1024, %rax
	cmpq	%rcx, %rax
	jb	.Lhrdbf_2149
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
	syscall
	movq	%rax, %r14
	cmpq	$-4095, %rax
	jnb	.Lhrdbf_2148
	testq	%rax, %rax
	je	.Lhrdbf_2148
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
	syscall
	movq	%rax, %r13
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_2106
	testq	%r13, %r13
	je	.Lhrdbf_2106
	movq	32(%rbx), %rsi
	movq	%r15, %r9
	movq	%r13, %r8
	movq	%r12, %rcx
	movq	%rbx, %rdx
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrcdx_build
	movq	%rax, %r15
	testq	%rax, %rax
	jne	.Lhrdbf_2108
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r14, %rdi
	movq	%r15, %rdx
	movq	%r8, %rax
.Lhrdbf_2150:
	syscall
	movq	24(%rsp), %rsi
	movq	%r8, %rax
	movq	%r13, %rdi
	syscall
	jmp	.Lhrdbf_2149
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2114:
	movq	$1, 16(%rsp)
	addq	$1, %rax
	salq	$10, %rax
	movq	%rax, 8(%rsp)
	jmp	.Lhrdbf_2113
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2117:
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
	call .Lhrdbf_entry_hrntx_open
	movl	%eax, %r8d
	popq	%rax
	popq	%rdx
	testl	%r8d, %r8d
	jne	.Lhrdbf_2153
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2119
	movq	48(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_2119:
	movq	40(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2120
	movq	56(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_2120:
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
	jmp	.Lhrdbf_2099
.Lhrdbf_2153:
	movl	$11, %r8d
	movq	8(%rsp), %rsi
	movq	%r13, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.Lhrdbf_2151
.Lhrdbf_2108:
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
	call .Lhrdbf_entry_hrcdx_open
	popq	%rcx
	popq	%rsi
	movl	%eax, %r8d
	testl	%eax, %eax
	je	.Lhrdbf_2109
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r14, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.Lhrdbf_2150
.Lhrdbf_2109:
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2110
	movq	48(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_2110:
	movq	40(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2111
	movq	56(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_2111:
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
	jmp	.Lhrdbf_2099
	.size	hrntx_file_rebuild, .-hrntx_file_rebuild
	.section	.rodata
	.align 8
.Lhrdbf_C70:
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
	imulq	$41520, %rbp, %rdi
	cmpq	$0, hrdbf_wa_tab+33144(%rdi)
	je	.Lhrdbf_2154
	leaq	hrdbf_wa_tab(%rdi), %rbx
	addq	$hrdbf_wa_tab+33144, %rdi
	movq	%rbx, %rsi
	call .Lhrdbf_entry_hrntx_file_rebuild
	testl	%eax, %eax
	jne	.Lhrdbf_2165
	movl	33168(%rbx), %ecx
	movq	24(%rbx), %rsi
	movq	%rcx, 33216(%rbx)
	testq	%rcx, %rcx
	je	.Lhrdbf_2157
	movq	33160(%rbx), %rdi
	xorl	%eax, %eax
	jmp	.Lhrdbf_2159
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2158:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbf_2157
.Lhrdbf_2159:
	movl	(%rdi,%rax,8), %edx
	cmpq	%rsi, %rdx
	jne	.Lhrdbf_2158
	imulq	$41520, %rbp, %rbp
	movq	%rax, hrdbf_wa_tab+33216(%rbp)
.Lhrdbf_2157:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	jmp .Lhrdbf_entry_hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2154:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_2165:
	movl	$.Lhrdbf_C70, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_rebuild_index, .-hrdbf_app_rebuild_index
	.section	.rodata
.Lhrdbf_C71:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,108,117,115,104,32,102,97,105,108,101,100,10,0
.Lhrdbf_C72:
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
	imulq	$41520, %rbx, %rsi
	movl	hrdbf_wa_tab+33208(%rsi), %eax
	leaq	33144(%rsi), %r12
	leaq	hrdbf_wa_tab+33144(%rsi), %rbp
	testl	%eax, %eax
	je	.Lhrdbf_2167
	cmpq	$0, hrdbf_wa_tab+33176(%rsi)
	je	.Lhrdbf_2167
	cmpq	$0, hrdbf_wa_tab+33192(%rsi)
	je	.Lhrdbf_2167
	addq	$hrdbf_wa_tab+37344, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_flush.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_2183
.Lhrdbf_2167:
	imulq	$41520, %rbx, %r8
	movq	$0, hrdbf_wa_tab(%r12)
	movq	$0, 8(%rbp)
	movq	$0, 16(%rbp)
	addq	$hrdbf_wa_tab, %r8
	movq	$0, 24(%rbp)
	xorl	%ebp, %ebp
	movq	33176(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2168
	movq	33192(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	movl	$7, %ebp
	testq	%rax, %rax
	js	.Lhrdbf_2168
	movq	$0, 33176(%r8)
	xorl	%ebp, %ebp
	movq	$0, 33192(%r8)
.Lhrdbf_2168:
	imulq	$41520, %rbx, %rbx
	addq	$hrdbf_wa_tab, %rbx
	movq	33184(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2169
	movq	33200(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2170
	movq	$0, 33184(%rbx)
	movq	$0, 33200(%rbx)
.Lhrdbf_2169:
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$41520, %r10, %r10
	addq	$hrdbf_wa_tab, %r10
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrdbf_file_close
	movb	$0, 37344(%r10)
	movq	$0, 33216(%r10)
	orl	%ebp, %eax
	movq	$0, 33224(%r10)
	movq	$0, 41440(%r10)
	movq	$0, 41512(%r10)
	jne	.Lhrdbf_2172
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
.Lhrdbf_2183:
	movl	$.Lhrdbf_C71, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2170:
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$41520, %r10, %r10
	addq	$hrdbf_wa_tab, %r10
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrdbf_file_close
	movb	$0, 37344(%r10)
	movq	$0, 33216(%r10)
	movq	$0, 33224(%r10)
	movq	$0, 41440(%r10)
	movq	$0, 41512(%r10)
.Lhrdbf_2172:
	movl	$.Lhrdbf_C72, %edi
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
.Lhrdbf_2185:
	movl	%ebx, hrdbf_wa_cur(%rip)
	addl	$1, %ebx
	call .Lhrdbf_entry_hrdbf_app_close
	cmpl	$8, %ebx
	jne	.Lhrdbf_2185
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
	ja	.Lhrdbf_2189
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_2191
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2190:
	movzbl	(%rdi,%rax), %edx
	addq	$1, %rax
	movb	%dl, hrdbf_app_stage-1(%rax)
	cmpq	%rax, %rsi
	jne	.Lhrdbf_2190
.Lhrdbf_2191:
	movq	%rsi, hrdbf_app_stage_len(%rip)
	movl	$1, hrdbf_app_stage_set(%rip)
	ret
.Lhrdbf_2189:
	movl	$.Lhrdbf_C66, %edi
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
.Lhrdbf_C73:
	.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,32,111,117,116,115,105,100,101,32,116,104,101,32,56,32,115,117,112,112,111,114,116,101,100,32,119,111,114,107,97,114,101,97,115,10,0
	.align 8
.Lhrdbf_C74:
	.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,32,48,32,119,105,116,104,32,97,108,108,32,56,32,115,117,112,112,111,114,116,101,100,32,119,111,114,107,97,114,101,97,115,32,111,112,101,110,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_select
	.type	hrdbf_app_select, @function
hrdbf_app_select:
.Lhrdbf_entry_hrdbf_app_select:
	endbr64
	testq	%rdi, %rdi
	jne	.Lhrdbf_2200
	movl	$hrdbf_wa_tab+40, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2202:
	cmpb	$0, (%rax)
	je	.Lhrdbf_2201
	addl	$1, %edi
	addq	$41520, %rax
	cmpl	$8, %edi
	jne	.Lhrdbf_2202
	movl	$.Lhrdbf_C74, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2200:
	leaq	-1(%rdi), %rax
	cmpq	$7, %rax
	ja	.Lhrdbf_2208
	subl	$1, %edi
.Lhrdbf_2201:
	movl	%edi, hrdbf_wa_cur(%rip)
	ret
.Lhrdbf_2208:
	movl	$.Lhrdbf_C73, %edi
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
	jmp	.Lhrdbf_2215
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2210:
	addl	$1, %r10d
	addq	$41520, %rcx
	cmpl	$8, %r10d
	je	.Lhrdbf_2222
.Lhrdbf_2215:
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.Lhrdbf_2210
	cmpq	%rsi, hrdbf_wa_tab+41512(%rcx)
	jne	.Lhrdbf_2210
	testq	%rsi, %rsi
	je	.Lhrdbf_2211
	xorl	%edx, %edx
	jmp	.Lhrdbf_2214
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2223:
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	je	.Lhrdbf_2211
.Lhrdbf_2214:
	movzbl	(%rdi,%rdx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	cmpb	%al, hrdbf_wa_tab+41448(%rdx,%rcx)
	je	.Lhrdbf_2223
	cmpq	%rsi, %rdx
	jne	.Lhrdbf_2210
.Lhrdbf_2211:
	leal	1(%r10), %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2222:
	xorl	%eax, %eax
	ret
	.size	hrdbf_app_alias_area, .-hrdbf_app_alias_area
	.section	.rodata
	.align 8
.Lhrdbf_C75:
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
	je	.Lhrdbf_2226
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	ret
.Lhrdbf_2226:
	movl	$.Lhrdbf_C75, %edi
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
	je	.Lhrdbf_2227
	movl	hrdbf_wa_cur(%rip), %edx
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	leaq	1(%rdx), %rax
.Lhrdbf_2227:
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
	imulq	$41520, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	setne	%al
	movzbl	%al, %eax
	ret
	.size	hrdbf_app_used, .-hrdbf_app_used
	.section	.rodata
.Lhrdbf_C76:
	.string	""
	.section	.rodata
	.align 8
.Lhrdbf_C77:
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
	jne	.Lhrdbf_2235
	movl	%eax, %edi
	imulq	$41520, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	jne	.Lhrdbf_2242
.Lhrdbf_2240:
	xorl	%esi, %esi
	movl	$.Lhrdbf_C76, %edi
.Lhrdbf_2237:
	call	*%rdx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.Lhrdbf_2243
	movl	$4, %eax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2235:
	subq	$1, %rdi
	cmpq	$7, %rdi
	ja	.Lhrdbf_2240
	imulq	$41520, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_2240
.Lhrdbf_2242:
	movq	41512(%rdi), %rsi
	addq	$41448, %rdi
	jmp	.Lhrdbf_2237
.Lhrdbf_2243:
	movl	$.Lhrdbf_C77, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_alias, .-hrdbf_app_alias
	.p2align 4
	.globl	hrdbf_app_top
	.type	hrdbf_app_top, @function
hrdbf_app_top:
.Lhrdbf_entry_hrdbf_app_top:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41520, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rdi
	je	.Lhrdbf_2249
	cmpq	$0, 33144(%rdi)
	movl	$0, 33224(%rdi)
	je	.Lhrdbf_2246
	movl	33228(%rdi), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_2247
.Lhrdbf_2246:
	imulq	$41520, %rax, %rax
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
.Lhrdbf_2247:
	movq	$0, 33216(%rdi)
	call .Lhrdbf_entry_hrdbf_app_order_sync
	movl	33168(%rdi), %eax
	testl	%eax, %eax
	sete	38(%rdi)
	ret
.Lhrdbf_2249:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_top, .-hrdbf_app_top
	.p2align 4
	.globl	hrdbf_app_bottom
	.type	hrdbf_app_bottom, @function
hrdbf_app_bottom:
.Lhrdbf_entry_hrdbf_app_bottom:
	endbr64
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$41520, %rdi, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.Lhrdbf_2257
	cmpq	$0, 33144(%rax)
	movl	$0, 33224(%rax)
	je	.Lhrdbf_2252
	movl	33228(%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbf_2252
	movl	33168(%rax), %r8d
	xorl	%ecx, %ecx
	leal	-1(%r8), %edx
	testl	%r8d, %r8d
	cmove	%rcx, %rdx
	movq	%rdx, 33216(%rax)
	call .Lhrdbf_entry_hrdbf_app_order_sync
	testl	%r8d, %r8d
	sete	%dl
	imulq	$41520, %rdi, %rdi
	movb	%dl, hrdbf_wa_tab+38(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2252:
	imulq	$41520, %rdi, %rax
	movl	$1, %ecx
	movl	hrdbf_wa_tab+16(%rax), %edx
	addq	$hrdbf_wa_tab, %rax
	testl	%edx, %edx
	cmovne	%edx, %ecx
	sete	%dl
	imulq	$41520, %rdi, %rdi
	movb	%dl, 39(%rax)
	movl	%ecx, %esi
	movq	%rsi, 24(%rax)
	movb	%dl, hrdbf_wa_tab+38(%rdi)
	ret
.Lhrdbf_2257:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_bottom, .-hrdbf_app_bottom
	.p2align 4
	.globl	hrdbf_app_skip
	.type	hrdbf_app_skip, @function
hrdbf_app_skip:
.Lhrdbf_entry_hrdbf_app_skip:
	endbr64
	movq	%rdi, %rsi
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$41520, %rdi, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.Lhrdbf_2267
	cmpq	$0, 33144(%rax)
	movl	$0, 33224(%rax)
	je	.Lhrdbf_2260
	movl	33228(%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbf_2260
	testq	%rsi, %rsi
	je	.Lhrdbf_2258
	movb	$0, 38(%rax)
	jle	.Lhrdbf_2263
	movl	33168(%rax), %edx
	movq	33216(%rax), %rcx
	movq	%rdx, %rdi
	subq	33216(%rax), %rdi
	addq	%rsi, %rcx
	cmpq	%rsi, %rdi
	cmovnb	%rcx, %rdx
	movq	%rdx, 33216(%rax)
.Lhrdbf_2265:
	jmp .Lhrdbf_entry_hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2258:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2260:
	imulq	$41520, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	jmp .Lhrdbf_entry_hrdbf_skip
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2263:
	movq	%rsi, %rcx
	movq	33216(%rax), %rdx
	negq	%rcx
	cmpq	%rcx, %rdx
	jnb	.Lhrdbf_2266
	movq	$0, 33216(%rax)
	movb	$1, 38(%rax)
	jmp	.Lhrdbf_2265
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2266:
	addq	%rsi, %rdx
	movq	%rdx, 33216(%rax)
	jmp	.Lhrdbf_2265
.Lhrdbf_2267:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_skip, .-hrdbf_app_skip
	.section	.rodata
	.align 8
.Lhrdbf_C78:
	.byte 104,98,99,58,32,67,68,88,32,100,105,114,101,99,116,32,99,104,97,114,97,99,116,101,114,32,107,101,121,32,102,105,101,108,100,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,60,61,50,52,48,10,0
	.align 8
.Lhrdbf_C79:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,114,101,97,100,45,111,110,108,121,32,111,112,101,110,32,114,101,106,101,99,116,101,100,32,40,115,117,98,115,101,116,44,32,102,111,114,109,97,116,44,32,68,66,70,32,109,105,115,109,97,116,99,104,44,32,115,105,122,101,32,111,114,32,73,47,79,41,10,0
	.align 8
.Lhrdbf_C80:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,105,108,101,110,97,109,101,32,108,101,110,103,116,104,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbf_C81:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,105,108,101,110,97,109,101,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.align 8
.Lhrdbf_C82:
	.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,111,110,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,109,97,105,110,116,101,110,97,110,99,101,41,10,0
	.align 8
.Lhrdbf_C83:
	.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,112,114,101,115,101,110,116,32,98,117,116,32,110,111,116,32,97,100,109,105,116,116,101,100,32,40,111,110,101,32,116,97,103,44,32,115,117,98,115,101,116,44,32,115,105,122,101,32,111,114,32,102,111,114,109,97,116,41,10,0
	.align 8
.Lhrdbf_C84:
	.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
	.align 8
.Lhrdbf_C85:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
	.align 8
.Lhrdbf_C86:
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
	imulq	$41520, %r8, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_2332
	leaq	-1(%rsi), %rax
	movq	%rsi, %rbx
	cmpq	$4090, %rax
	ja	.Lhrdbf_2333
	xorl	%edx, %edx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2270:
	movzbl	(%rdi,%rax), %ecx
	testb	%cl, %cl
	je	.Lhrdbf_2334
	movb	%cl, (%rsp,%rax)
	addq	$1, %rax
	cmpb	$47, %cl
	cmove	%rax, %rdx
	cmpq	%rbx, %rax
	jne	.Lhrdbf_2270
	movq	%rbx, %rax
	xorl	%ecx, %ecx
	cmpq	%rbx, %rdx
	jnb	.Lhrdbf_2273
	movl	$1, %esi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2275:
	cmpb	$46, (%rdi,%rdx)
	cmove	%rdx, %rax
	cmove	%esi, %ecx
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	jne	.Lhrdbf_2275
.Lhrdbf_2273:
	imulq	$41520, %r8, %r10
	movl	hrdbf_wa_tab+33232(%r10), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_2335
.Lhrdbf_2276:
	imulq	$41520, %r8, %rax
	movl	hrdbf_wa_tab+41444(%rax), %esi
	leaq	hrdbf_wa_tab(%rax), %rdx
	testl	%esi, %esi
	jne	.Lhrdbf_2336
	cmpq	$0, 33144(%rdx)
	jne	.Lhrdbf_2337
	testl	%ecx, %ecx
	je	.Lhrdbf_2338
.Lhrdbf_2287:
	imulq	$41520, %r8, %r8
	movb	$0, (%rsp,%rbx)
	leaq	hrdbf_wa_tab+33144(%r8), %rbp
	leaq	hrdbf_wa_tab(%r8), %r10
	movq	$0, hrdbf_wa_tab+33144(%r8)
	movq	$0, 8(%rbp)
	movq	$0, 16(%rbp)
	movq	$0, 24(%rbp)
	movq	33176(%r10), %r12
	testq	%r12, %r12
	je	.Lhrdbf_2289
	movl	$11, %r8d
	movq	33192(%r10), %rsi
	xorl	%edx, %edx
	movq	%r12, %rdi
	movq	%r8, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2339
	movq	33184(%r10), %rdi
	movq	$0, 33176(%r10)
	movq	$0, 33192(%r10)
	testq	%rdi, %rdi
	je	.Lhrdbf_2294
	movq	33200(%r10), %rsi
	movq	%r8, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2297
.Lhrdbf_2331:
	movq	$0, 33184(%r10)
	movq	$0, 33200(%r10)
.Lhrdbf_2294:
	movl	%r9d, %ecx
	movq	%r10, %rdx
	movq	%rsp, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_open.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_2340
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$41520, %rsi, %rcx
	movl	hrdbf_wa_tab+33232(%rcx), %edx
	leaq	hrdbf_wa_tab(%rcx), %rax
	testl	%edx, %edx
	jne	.Lhrdbf_2298
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2299:
	movzbl	(%rsp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37344(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %rbx
	jne	.Lhrdbf_2299
.Lhrdbf_2300:
	imulq	$41520, %rsi, %rsi
	movl	$1, hrdbf_wa_tab+33228(%rsi)
	call .Lhrdbf_entry_hrdbf_app_top
.Lhrdbf_2329:
	addq	$4104, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2335:
	cmpq	%rax, hrdbf_wa_tab+37336(%r10)
	jne	.Lhrdbf_2276
	testq	%rax, %rax
	je	.Lhrdbf_2277
	movl	$1, %r11d
	xorl	%esi, %esi
	xorl	%r13d, %r13d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2280:
	movzbl	(%rdi,%rsi), %edx
	leal	-97(%rdx), %r12d
	leal	-32(%rdx), %ebp
	cmpb	$26, %r12b
	cmovb	%ebp, %edx
	cmpb	%dl, hrdbf_wa_tab+33236(%r10,%rsi)
	cmovne	%r13d, %r11d
	addq	$1, %rsi
	cmpq	%rax, %rsi
	jne	.Lhrdbf_2280
	testl	%r11d, %r11d
	je	.Lhrdbf_2276
.Lhrdbf_2277:
	imulq	$41520, %r8, %rdx
	movl	hrdbf_wa_tab+41440(%rdx), %eax
	addq	$hrdbf_wa_tab, %rdx
	cmpl	$1, %eax
	je	.Lhrdbf_2341
	cmpl	$2, %eax
	je	.Lhrdbf_2342
	cmpl	$3, %eax
	je	.Lhrdbf_2343
	cmpl	$4, %eax
	jne	.Lhrdbf_2276
	movl	$.Lhrdbf_C84, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2338:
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
	jmp	.Lhrdbf_2287
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2339:
	movq	33184(%r10), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2297
	movq	33200(%r10), %rsi
	movq	%r8, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2297
	movq	$0, 33184(%r10)
	movl	$.Lhrdbf_C79, %edi
	movq	$0, 33200(%r10)
.Lhrdbf_2292:
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2298:
	movb	$0, 37344(%rax)
	jmp	.Lhrdbf_2300
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2289:
	movq	33184(%r10), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2294
	movq	33200(%r10), %rsi
	movl	$11, %eax
	movq	%r12, %rdx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_2331
.Lhrdbf_2297:
	movl	$.Lhrdbf_C79, %edi
	jmp	.Lhrdbf_2292
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2341:
	movl	$1, 33228(%rdx)
	call .Lhrdbf_entry_hrdbf_app_top
	jmp	.Lhrdbf_2329
.Lhrdbf_2334:
	movl	$.Lhrdbf_C81, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2342:
	movl	$.Lhrdbf_C82, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2333:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2340:
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$41520, %rdx, %rdx
	cmpl	$0, hrdbf_wa_tab+33232(%rdx)
	je	.Lhrdbf_2297
	cmpl	$3, %eax
	jne	.Lhrdbf_2297
	movl	$.Lhrdbf_C78, %edi
	jmp	.Lhrdbf_2292
.Lhrdbf_2336:
	movl	$.Lhrdbf_C85, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2343:
	movl	$.Lhrdbf_C83, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2332:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2337:
	movl	$.Lhrdbf_C86, %edi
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
	imulq	$41520, %rbx, %rsi
	cmpb	$0, hrdbf_wa_tab+40(%rsi)
	je	.Lhrdbf_2364
	leaq	hrdbf_wa_tab(%rsi), %rax
	leaq	33144(%rsi), %r12
	movl	33208(%rax), %edx
	leaq	hrdbf_wa_tab+33144(%rsi), %rbp
	testl	%edx, %edx
	je	.Lhrdbf_2346
	cmpq	$0, 33176(%rax)
	je	.Lhrdbf_2346
	cmpq	$0, 33192(%rax)
	je	.Lhrdbf_2346
	addq	$hrdbf_wa_tab+37344, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_flush.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_2365
.Lhrdbf_2346:
	imulq	$41520, %rbx, %r8
	movq	$0, hrdbf_wa_tab(%r12)
	movq	$0, 8(%rbp)
	movq	$0, 16(%rbp)
	addq	$hrdbf_wa_tab, %r8
	movq	$0, 24(%rbp)
	movq	33176(%r8), %r10
	testq	%r10, %r10
	je	.Lhrdbf_2347
	movl	$11, %r9d
	movq	33192(%r8), %rsi
	xorl	%edx, %edx
	movq	%r10, %rdi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2348
	movq	33184(%r8), %rdi
	movq	$0, 33176(%r8)
	movq	$0, 33192(%r8)
	testq	%rdi, %rdi
	je	.Lhrdbf_2366
	movq	33200(%r8), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2354
.Lhrdbf_2363:
	movq	$0, 33184(%r8)
	movl	hrdbf_wa_cur(%rip), %ebx
	movq	$0, 33200(%r8)
.Lhrdbf_2353:
	imulq	$41520, %rbx, %rbx
	movl	$0, hrdbf_wa_tab+33228(%rbx)
	movq	$0, hrdbf_wa_tab+33216(%rbx)
	movb	$0, hrdbf_wa_tab+37344(%rbx)
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2348:
	movq	33184(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2354
	movq	33200(%r8), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2354
	movq	$0, 33184(%r8)
	movq	$0, 33200(%r8)
.Lhrdbf_2354:
	movl	$.Lhrdbf_C64, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2347:
	movq	33184(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2353
	movq	33200(%r8), %rsi
	movl	$11, %eax
	movq	%r10, %rdx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_2363
	jmp	.Lhrdbf_2354
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2366:
	movl	hrdbf_wa_cur(%rip), %ebx
	jmp	.Lhrdbf_2353
.Lhrdbf_2365:
	movl	$.Lhrdbf_C71, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2364:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_order_clear, .-hrdbf_app_order_clear
	.p2align 4
	.globl	hrdbf_app_set_found
	.type	hrdbf_app_set_found, @function
hrdbf_app_set_found:
.Lhrdbf_entry_hrdbf_app_set_found:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41520, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2369
	xorl	%eax, %eax
	testq	%rdi, %rdi
	setne	%al
	movl	%eax, 33224(%rdx)
	ret
.Lhrdbf_2369:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_set_found, .-hrdbf_app_set_found
	.p2align 4
	.globl	hrdbf_app_found
	.type	hrdbf_app_found, @function
hrdbf_app_found:
.Lhrdbf_entry_hrdbf_app_found:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41520, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2372
	movl	33224(%rdx), %eax
	ret
.Lhrdbf_2372:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_found, .-hrdbf_app_found
	.section	.rodata
	.align 8
.Lhrdbf_C87:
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
	imulq	$41520, %rbp, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_2380
	leaq	hrdbf_wa_tab(%rax), %rbx
	cmpq	$0, 33144(%rbx)
	je	.Lhrdbf_2375
	movl	33228(%rbx), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_2375
	xorl	%r8d, %r8d
	testq	%rcx, %rcx
	leaq	hrdbf_wa_tab+33144(%rax), %r10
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
	movq	%rax, 33216(%rbx)
	movl	12(%rsp), %eax
	movl	%eax, 33224(%rbx)
	call .Lhrdbf_entry_hrdbf_app_order_sync
	movl	33232(%rbx), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.Lhrdbf_2377
	movl	33168(%rbx), %eax
	testl	%eax, %eax
	sete	%al
.Lhrdbf_2377:
	imulq	$41520, %rbp, %rbp
	movb	%al, hrdbf_wa_tab+38(%rbp)
	movslq	12(%rsp), %rax
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_2375:
	movl	$.Lhrdbf_C87, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2380:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_seek, .-hrdbf_app_seek
	.section	.rodata
	.align 8
.Lhrdbf_C88:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,115,101,101,107,32,101,120,112,101,99,116,115,32,97,32,99,104,97,114,97,99,116,101,114,32,107,101,121,32,118,97,108,117,101,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_seek_dyn
	.type	hrdbf_app_seek_dyn, @function
hrdbf_app_seek_dyn:
.Lhrdbf_entry_hrdbf_app_seek_dyn:
	endbr64
	pushq	%r13
	movq	%rdi, %rax
	movq	%rsi, %rdi
	movq	%rcx, %r13
	pushq	%r12
	subq	$296, %rsp
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$41520, %rsi, %rcx
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.Lhrdbf_2419
	leaq	hrdbf_wa_tab(%rcx), %r8
	cmpq	$0, 33144(%r8)
	je	.Lhrdbf_2383
	movl	33228(%r8), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbf_2383
	movq	%rdx, %r12
	movzbl	%al, %edx
	leal	-2(%rdx), %r9d
	andl	$-3, %r9d
	je	.Lhrdbf_2420
	testl	%edx, %edx
	je	.Lhrdbf_2398
	cmpl	$9, %edx
	je	.Lhrdbf_2398
	cmpl	$5, %edx
	je	.Lhrdbf_2421
	cmpl	$12, %edx
	je	.Lhrdbf_2422
	movl	hrdbf_wa_tab+33168(%rcx), %eax
	movl	$0, 33224(%r8)
	movq	%rax, 33216(%r8)
	movq	%rax, %rdi
	call .Lhrdbf_entry_hrdbf_app_order_sync
	orl	33232(%r8), %edi
	sete	38(%r8)
	addq	$296, %rsp
	xorl	%eax, %eax
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2420:
	testq	%rdi, %rdi
	je	.Lhrdbf_2423
	movq	-8(%rdi), %rsi
	addq	$296, %rsp
	movq	%r13, %rcx
	movq	%r12, %rdx
	popq	%r12
	popq	%r13
	jmp .Lhrdbf_entry_hrdbf_app_seek
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2422:
	movzbl	%ah, %eax
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rdi, %xmm0
	leal	-1(%rax), %edx
	testl	%eax, %eax
	je	.Lhrdbf_2396
	movsd	.Lhrdbf_C0(%rip), %xmm1
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2397:
	divsd	%xmm1, %xmm0
	subl	$1, %edx
	jnb	.Lhrdbf_2397
.Lhrdbf_2396:
	comisd	.Lhrdbf_C89(%rip), %xmm0
	movabs	$9223372036854775807, %rdi
	ja	.Lhrdbf_2398
.Lhrdbf_2418:
	movsd	.Lhrdbf_C90(%rip), %xmm1
	addq	$1, %rdi
	comisd	%xmm0, %xmm1
	jbe	.Lhrdbf_2424
.Lhrdbf_2398:
	imulq	$41520, %rsi, %rsi
	movq	%rsp, %rdx
	movzwl	hrdbf_wa_tab+33172(%rsi), %esi
	call .Lhrdbf_entry_hrdbf_app_pad_ll
	movq	%r13, %rcx
	movq	%r12, %rdx
	movq	%rsp, %rdi
	movq	%rax, %rsi
	call .Lhrdbf_entry_hrdbf_app_seek
	addq	$296, %rsp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2421:
	testq	%rax, %rax
	js	.Lhrdbf_2425
.Lhrdbf_2391:
	movq	%rdi, %xmm0
	comisd	.Lhrdbf_C89(%rip), %xmm0
	movabs	$9223372036854775807, %rdi
	ja	.Lhrdbf_2398
	jmp	.Lhrdbf_2418
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2424:
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_2426
	addsd	.Lhrdbf_C91(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.Lhrdbf_2398
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2425:
	movq	(%rdi), %rdi
	jmp	.Lhrdbf_2391
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2426:
	subsd	.Lhrdbf_C91(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.Lhrdbf_2398
.Lhrdbf_2383:
	movl	$.Lhrdbf_C87, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2419:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2423:
	movl	$.Lhrdbf_C88, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_seek_dyn, .-hrdbf_app_seek_dyn
	.p2align 4
	.globl	hrdbf_app_recno
	.type	hrdbf_app_recno, @function
hrdbf_app_recno:
.Lhrdbf_entry_hrdbf_app_recno:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41520, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2429
	movq	24(%rdx), %rax
	ret
.Lhrdbf_2429:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_recno, .-hrdbf_app_recno
	.p2align 4
	.globl	hrdbf_app_lastrec
	.type	hrdbf_app_lastrec, @function
hrdbf_app_lastrec:
.Lhrdbf_entry_hrdbf_app_lastrec:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41520, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2432
	movl	16(%rdx), %eax
	ret
.Lhrdbf_2432:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_lastrec, .-hrdbf_app_lastrec
	.p2align 4
	.globl	hrdbf_app_fcount
	.type	hrdbf_app_fcount, @function
hrdbf_app_fcount:
.Lhrdbf_entry_hrdbf_app_fcount:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41520, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2435
	movzwl	36(%rdx), %eax
	ret
.Lhrdbf_2435:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_fcount, .-hrdbf_app_fcount
	.p2align 4
	.globl	hrdbf_app_goto
	.type	hrdbf_app_goto, @function
hrdbf_app_goto:
.Lhrdbf_entry_hrdbf_app_goto:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41520, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rcx
	je	.Lhrdbf_2442
	movl	$0, 33224(%rcx)
	testq	%rdi, %rdi
	jle	.Lhrdbf_2438
	movl	16(%rcx), %ecx
	xorl	%edx, %edx
	cmpq	%rdi, %rcx
	jb	.Lhrdbf_2438
.Lhrdbf_2439:
	imulq	$41520, %rax, %rax
	addq	$hrdbf_wa_tab, %rax
	cmpq	$0, 33144(%rax)
	movq	%rdi, 24(%rax)
	movb	%dl, 39(%rax)
	movb	%dl, 38(%rax)
	je	.Lhrdbf_2436
	movl	33228(%rax), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_2443
.Lhrdbf_2436:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2438:
	imulq	$41520, %rax, %rdx
	movl	hrdbf_wa_tab+16(%rdx), %edi
	movl	$1, %edx
	addq	$1, %rdi
	jmp	.Lhrdbf_2439
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2443:
	jmp .Lhrdbf_entry_hrdbf_app_cursor_replant
.Lhrdbf_2442:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_goto, .-hrdbf_app_goto
	.p2align 4
	.globl	hrdbf_app_ordselect
	.type	hrdbf_app_ordselect, @function
hrdbf_app_ordselect:
.Lhrdbf_entry_hrdbf_app_ordselect:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41520, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rcx
	je	.Lhrdbf_2453
	testq	%rdi, %rdi
	jle	.Lhrdbf_2446
	cmpq	$0, 33144(%rcx)
	je	.Lhrdbf_2454
	cmpq	$1, %rdi
	jne	.Lhrdbf_2446
	movl	$1, 33228(%rcx)
	movq	24(%rcx), %rdi
	jmp .Lhrdbf_entry_hrdbf_app_cursor_replant
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2454:
	movl	41440(%rcx), %edx
	cmpl	$2, %edx
	je	.Lhrdbf_2455
	cmpl	$3, %edx
	je	.Lhrdbf_2456
	cmpl	$4, %edx
	je	.Lhrdbf_2457
.Lhrdbf_2446:
	imulq	$41520, %rax, %rax
	movl	$0, hrdbf_wa_tab+33228(%rax)
	ret
.Lhrdbf_2453:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2457:
	movl	$.Lhrdbf_C84, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2456:
	movl	$.Lhrdbf_C83, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2455:
	movl	$.Lhrdbf_C82, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_ordselect, .-hrdbf_app_ordselect
	.p2align 4
	.globl	hrdbf_app_bof
	.type	hrdbf_app_bof, @function
hrdbf_app_bof:
.Lhrdbf_entry_hrdbf_app_bof:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41520, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2460
	movzbl	38(%rdx), %eax
	ret
.Lhrdbf_2460:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_bof, .-hrdbf_app_bof
	.p2align 4
	.globl	hrdbf_app_eof
	.type	hrdbf_app_eof, @function
hrdbf_app_eof:
.Lhrdbf_entry_hrdbf_app_eof:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41520, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2463
	movzbl	39(%rdx), %eax
	ret
.Lhrdbf_2463:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_eof, .-hrdbf_app_eof
	.p2align 4
	.globl	hrdbf_app_deleted
	.type	hrdbf_app_deleted, @function
hrdbf_app_deleted:
.Lhrdbf_entry_hrdbf_app_deleted:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41520, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rcx
	je	.Lhrdbf_2468
	movq	24(%rcx), %rdx
	movl	16(%rcx), %esi
	xorl	%r8d, %r8d
	cmpq	%rsi, %rdx
	ja	.Lhrdbf_2464
	movzwl	34(%rcx), %esi
	subq	$1, %rdx
	movzwl	32(%rcx), %ecx
	xorl	%r8d, %r8d
	imulq	%rsi, %rdx
	addq	hrdbf_wa_tab(%rax), %rdx
	cmpb	$42, (%rdx,%rcx)
	sete	%r8b
.Lhrdbf_2464:
	movq	%r8, %rax
	ret
.Lhrdbf_2468:
	movl	$.Lhrdbf_C3, %edi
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
	imulq	$41520, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.Lhrdbf_2471
	movzwl	hrdbf_wa_tab+36(%rdx), %r11d
	movq	%rdi, %r10
	movq	%rsi, %r9
	testl	%r11d, %r11d
	je	.Lhrdbf_2473
	imulq	$2595, %rax, %rsi
	xorl	%ebx, %ebx
	salq	$4, %rsi
	addq	$hrdbf_wa_tab+42, %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2483:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2474:
	cmpb	$0, (%rsi,%rax)
	je	.Lhrdbf_2475
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_2474
.Lhrdbf_2475:
	cmpq	%rax, %r9
	je	.Lhrdbf_2493
.Lhrdbf_2477:
	addl	$1, %ebx
	addq	$16, %rsi
	cmpl	%ebx, %r11d
	jne	.Lhrdbf_2483
.Lhrdbf_2473:
	movq	%r9, %rsi
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2493:
	testq	%r9, %r9
	je	.Lhrdbf_2478
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_2482
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2494:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.Lhrdbf_2478
.Lhrdbf_2482:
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
	je	.Lhrdbf_2494
	cmpq	%rcx, %r9
	jne	.Lhrdbf_2477
.Lhrdbf_2478:
	addq	$8, %rsp
	leal	1(%rbx), %edi
	movq	%rbp, %rsi
	popq	%rbx
	popq	%rbp
	jmp .Lhrdbf_entry_hrdbf_app_get_ord
.Lhrdbf_2471:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_get_name, .-hrdbf_app_get_name
	.section	.rodata
	.align 8
.Lhrdbf_C92:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,114,101,113,117,105,114,101,115,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,10,0
	.align 8
.Lhrdbf_C93:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,111,114,100,105,110,97,108,32,111,117,116,115,105,100,101,32,116,104,101,32,111,112,101,110,32,97,114,101,97,10,0
	.align 8
.Lhrdbf_C94:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,116,121,112,101,32,109,105,115,109,97,116,99,104,10,0
	.align 8
.Lhrdbf_C95:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,101,110,99,111,100,105,110,103,32,114,101,106,101,99,116,101,100,10,0
	.align 8
.Lhrdbf_C96:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_fieldput
	.type	hrdbf_app_fieldput, @function
hrdbf_app_fieldput:
.Lhrdbf_entry_hrdbf_app_fieldput:
	endbr64
	pushq	%r12
	pushq	%rbp
	movl	hrdbf_wa_cur(%rip), %ebp
	pushq	%rbx
	imulq	$41520, %rbp, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_2560
	leaq	hrdbf_wa_tab(%rax), %r12
	movl	32960(%r12), %eax
	testl	%eax, %eax
	je	.Lhrdbf_2561
	movq	%rdi, %rbx
	testq	%rdi, %rdi
	jle	.Lhrdbf_2498
	movzwl	36(%r12), %eax
	cmpq	%rdi, %rax
	jl	.Lhrdbf_2498
	movq	24(%r12), %r9
	movq	%rdx, %r8
	movq	%rsi, %rcx
	leaq	-1(%rdi), %r10
	imulq	$2595, %rbp, %rax
	movzwl	34(%r12), %edx
	movzbl	%cl, %r11d
	leaq	1(%rdi,%rax), %rsi
	leaq	-1(%r9), %rdi
	imulq	%rdx, %rdi
	leaq	1(%rbx,%rax), %rax
	movzwl	32(%r12), %edx
	salq	$4, %rsi
	salq	$4, %rax
	addq	$hrdbf_wa_tab+10, %rsi
	addq	$hrdbf_wa_tab, %rax
	addq	%rdx, %rdi
	movzbl	21(%rax), %edx
	addq	32944(%r12), %rdi
	cmpb	$76, %dl
	je	.Lhrdbf_2500
	ja	.Lhrdbf_2501
	cmpb	$67, %dl
	je	.Lhrdbf_2502
	cmpb	$68, %dl
	jne	.Lhrdbf_2504
	cmpl	$11, %r11d
	je	.Lhrdbf_2562
	cmpl	$1, %r11d
	jne	.Lhrdbf_2504
	imulq	$2595, %rbp, %rax
	leaq	2(%r10,%rax), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+22(%rax), %ecx
	movzwl	hrdbf_wa_tab+24(%rax), %edx
	testl	%ecx, %ecx
	je	.Lhrdbf_2513
	leaq	(%rdi,%rdx), %rax
	subl	$1, %ecx
	leaq	1(%rdi,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2524:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_2524
.Lhrdbf_2509:
	imulq	$41520, %rbp, %rax
	movq	hrdbf_wa_tab+24(%rax), %r9
.Lhrdbf_2513:
	movq	%r9, %rsi
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_file_write_record
	testl	%eax, %eax
	jne	.Lhrdbf_2563
	imulq	$41520, %rbp, %rbp
	cmpq	$0, hrdbf_wa_tab+33144(%rbp)
	je	.Lhrdbf_2495
	movzwl	hrdbf_wa_tab+33174(%rbp), %eax
	addq	$1, %rax
	cmpq	%rbx, %rax
	je	.Lhrdbf_2564
.Lhrdbf_2495:
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2501:
	cmpb	$78, %dl
	jne	.Lhrdbf_2504
	cmpl	$12, %r11d
	je	.Lhrdbf_2565
	testl	%r11d, %r11d
	je	.Lhrdbf_2533
	cmpl	$9, %r11d
	je	.Lhrdbf_2533
	cmpl	$5, %r11d
	je	.Lhrdbf_2566
	cmpl	$1, %r11d
	jne	.Lhrdbf_2504
	imulq	$2595, %rbp, %rax
	leaq	2(%r10,%rax), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+22(%rax), %ecx
	movzwl	hrdbf_wa_tab+24(%rax), %edx
	testl	%ecx, %ecx
	je	.Lhrdbf_2513
	leaq	(%rdi,%rdx), %rax
	subl	$1, %ecx
	leaq	1(%rdi,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2522:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_2522
	jmp	.Lhrdbf_2509
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2502:
	leal	-2(%r11), %edx
	andl	$-3, %edx
	je	.Lhrdbf_2567
	cmpl	$1, %r11d
	jne	.Lhrdbf_2504
	movzbl	22(%rax), %ecx
	movzwl	24(%rax), %edx
	testl	%ecx, %ecx
	je	.Lhrdbf_2513
	leaq	(%rdi,%rdx), %rax
	subl	$1, %ecx
	leaq	1(%rdi,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2514:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_2514
	jmp	.Lhrdbf_2509
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2500:
	cmpl	$3, %r11d
	je	.Lhrdbf_2568
	cmpl	$1, %r11d
	jne	.Lhrdbf_2504
	movzbl	22(%rax), %ecx
	movzwl	24(%rax), %edx
	testl	%ecx, %ecx
	je	.Lhrdbf_2513
	leaq	(%rdi,%rdx), %rax
	subl	$1, %ecx
	leaq	1(%rdi,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2527:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_2527
	jmp	.Lhrdbf_2509
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2568:
	cmpq	$1, %r8
	movzwl	24(%rax), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rdi,%rdx)
	movq	24(%r12), %r9
	jmp	.Lhrdbf_2513
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2567:
	movzbl	22(%rax), %edx
	movzwl	24(%rax), %ecx
	movq	-8(%r8), %rax
	addq	%rdi, %rcx
	cmpq	%rax, %rdx
	cmovbe	%rdx, %rax
	testq	%rax, %rax
	je	.Lhrdbf_2507
	movq	%rcx, %rsi
	leaq	(%r8,%rax), %rdi
	subq	%r8, %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2508:
	movzbl	(%r8), %edx
	movb	%dl, (%rsi,%r8)
	addq	$1, %r8
	cmpq	%r8, %rdi
	jne	.Lhrdbf_2508
	imulq	$2595, %rbp, %rdx
	leaq	2(%r10,%rdx), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+22(%rdx), %edx
.Lhrdbf_2507:
	cmpq	%rax, %rdx
	jbe	.Lhrdbf_2509
	imulq	$2595, %rbp, %rdx
	leaq	2(%r10,%rdx), %rsi
	salq	$4, %rsi
	addq	$hrdbf_wa_tab, %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2510:
	movb	$32, (%rcx,%rax)
	movzbl	22(%rsi), %edx
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.Lhrdbf_2510
	jmp	.Lhrdbf_2509
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2562:
	movl	%r8d, %edx
	call .Lhrdbf_entry_hrdbf_write_date
.Lhrdbf_2516:
	cmpl	$3, %eax
	je	.Lhrdbf_2504
	testl	%eax, %eax
	je	.Lhrdbf_2509
	movl	$.Lhrdbf_C95, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2565:
	movzbl	%ch, %ecx
	movq	%r8, %rdx
	call .Lhrdbf_entry_hrdbf_write_number_scaled.part.0
	jmp	.Lhrdbf_2516
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2564:
	popq	%rbx
	popq	%rbp
	popq	%r12
	jmp .Lhrdbf_entry_hrdbf_app_rebuild_index
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2533:
	xorl	%ecx, %ecx
	movq	%r8, %rdx
	call .Lhrdbf_entry_hrdbf_write_number_scaled.part.0
	jmp	.Lhrdbf_2516
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2566:
	testq	%rcx, %rcx
	jns	.Lhrdbf_2520
	movq	(%r8), %r8
.Lhrdbf_2520:
	movq	%r8, %xmm0
	call .Lhrdbf_entry_hrdbf_write_number_double.part.0
	jmp	.Lhrdbf_2516
.Lhrdbf_2504:
	movl	$.Lhrdbf_C94, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2498:
	movl	$.Lhrdbf_C93, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2560:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2561:
	movl	$.Lhrdbf_C92, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2563:
	movl	$.Lhrdbf_C96, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_fieldput, .-hrdbf_app_fieldput
	.section	.rodata
	.align 8
.Lhrdbf_C97:
	.byte 104,98,99,58,32,68,66,70,32,100,101,108,101,116,101,47,114,101,99,97,108,108,32,114,101,113,117,105,114,101,115,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,10,0
	.align 8
.Lhrdbf_C98:
	.byte 104,98,99,58,32,68,66,70,32,100,101,108,101,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_delete
	.type	hrdbf_app_delete, @function
hrdbf_app_delete:
.Lhrdbf_entry_hrdbf_app_delete:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41520, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdi
	je	.Lhrdbf_2576
	movl	32960(%rdi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_2577
	movq	24(%rdi), %rax
	movl	16(%rdi), %edx
	cmpq	%rdx, %rax
	jbe	.Lhrdbf_2578
.Lhrdbf_2569:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2578:
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	32944(%rdi), %rax
	movb	$42, (%rax,%rdx)
	movq	24(%rdi), %rsi
	call .Lhrdbf_entry_hrdbf_file_write_record
	testl	%eax, %eax
	je	.Lhrdbf_2569
	movl	$.Lhrdbf_C98, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2577:
	movl	$.Lhrdbf_C97, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2576:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_delete, .-hrdbf_app_delete
	.section	.rodata
	.align 8
.Lhrdbf_C99:
	.byte 104,98,99,58,32,68,66,70,32,114,101,99,97,108,108,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_recall
	.type	hrdbf_app_recall, @function
hrdbf_app_recall:
.Lhrdbf_entry_hrdbf_app_recall:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41520, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdi
	je	.Lhrdbf_2586
	movl	32960(%rdi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_2587
	movq	24(%rdi), %rax
	movl	16(%rdi), %edx
	cmpq	%rdx, %rax
	jbe	.Lhrdbf_2588
.Lhrdbf_2579:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2588:
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	32944(%rdi), %rax
	movb	$32, (%rax,%rdx)
	movq	24(%rdi), %rsi
	call .Lhrdbf_entry_hrdbf_file_write_record
	testl	%eax, %eax
	je	.Lhrdbf_2579
	movl	$.Lhrdbf_C99, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2587:
	movl	$.Lhrdbf_C97, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2586:
	movl	$.Lhrdbf_C3, %edi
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
	imulq	$41520, %rax, %rcx
	pushq	%rbx
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.Lhrdbf_2614
	movq	%rdx, %r11
	leaq	hrdbf_wa_tab(%rcx), %rdx
	movl	32960(%rdx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_2592
	movzwl	36(%rdx), %ebx
	movq	%rdi, %r10
	movq	%rsi, %r9
	testl	%ebx, %ebx
	je	.Lhrdbf_2594
	imulq	$2595, %rax, %rsi
	xorl	%ebp, %ebp
	salq	$4, %rsi
	addq	$hrdbf_wa_tab+42, %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2604:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2595:
	cmpb	$0, (%rsi,%rax)
	je	.Lhrdbf_2596
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_2595
.Lhrdbf_2596:
	cmpq	%rax, %r9
	je	.Lhrdbf_2615
.Lhrdbf_2598:
	addl	$1, %ebp
	addq	$16, %rsi
	cmpl	%ebp, %ebx
	jne	.Lhrdbf_2604
.Lhrdbf_2594:
	movq	%r9, %rsi
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2615:
	testq	%r9, %r9
	je	.Lhrdbf_2599
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_2603
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2616:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.Lhrdbf_2599
.Lhrdbf_2603:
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
	je	.Lhrdbf_2616
	cmpq	%rcx, %r9
	jne	.Lhrdbf_2598
.Lhrdbf_2599:
	popq	%rbx
	leal	1(%rbp), %edi
	movq	%r12, %rdx
	popq	%rbp
	movq	%r11, %rsi
	popq	%r12
	jmp .Lhrdbf_entry_hrdbf_app_fieldput
.Lhrdbf_2592:
	movl	$.Lhrdbf_C92, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2614:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_set_name, .-hrdbf_app_set_name
	.section	.rodata
.Lhrdbf_C100:
	.byte 104,98,99,58,32,68,66,70,32,97,112,112,101,110,100,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_append
	.type	hrdbf_app_append, @function
hrdbf_app_append:
.Lhrdbf_entry_hrdbf_app_append:
	endbr64
	pushq	%rbx
	subq	$16, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41520, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_2623
	leaq	hrdbf_wa_tab(%rax), %rbx
	movl	32960(%rbx), %eax
	testl	%eax, %eax
	je	.Lhrdbf_2624
	cmpb	$0, 32976(%rbx)
	je	.Lhrdbf_2621
	leaq	12(%rsp), %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_file_append.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_2621
	movl	$0, 33224(%rbx)
	call .Lhrdbf_entry_hrdbf_app_rebuild_index
	movl	12(%rsp), %eax
	addq	$16, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2621:
	movl	$.Lhrdbf_C100, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2624:
	movl	$.Lhrdbf_C92, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2623:
	movl	$.Lhrdbf_C3, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_append, .-hrdbf_app_append
	.section	.rodata
	.align 8
.Lhrdbf_C101:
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
	jne	.Lhrdbf_2628
	movq	8(%rsp), %rax
	addq	$24, %rsp
	ret
.Lhrdbf_2628:
	movl	$.Lhrdbf_C101, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_render, .-hrdbf_app_render
	.section	.rodata
	.align 8
.Lhrdbf_C102:
	.byte 104,98,99,58,32,68,66,70,32,100,101,99,105,109,97,108,32,110,117,109,101,114,105,99,32,99,97,110,110,111,116,32,101,110,116,101,114,32,73,54,52,32,111,112,101,114,97,116,105,111,110,10,0
	.align 8
.Lhrdbf_C103:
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
	jne	.Lhrdbf_2630
	movzbl	%r9b, %eax
	cmpb	$12, %r9b
	je	.Lhrdbf_2646
	testl	%eax, %eax
	je	.Lhrdbf_2638
	cmpl	$9, %eax
	jne	.Lhrdbf_2634
.Lhrdbf_2638:
	movq	%r10, %rax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2646:
	testl	$65280, %r9d
	je	.Lhrdbf_2638
.Lhrdbf_2633:
	movl	$.Lhrdbf_C102, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2630:
	cmpl	$2, %eax
	je	.Lhrdbf_2633
.Lhrdbf_2634:
	movl	$.Lhrdbf_C103, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_integer, .-hrdbf_app_integer
	.section	.rodata
	.align 8
.Lhrdbf_C104:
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
	jne	.Lhrdbf_2650
	movslq	12(%rsp), %rax
	addq	$24, %rsp
	ret
.Lhrdbf_2650:
	movl	$.Lhrdbf_C104, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_equal, .-hrdbf_app_equal
	.section	.rodata
	.align 8
.Lhrdbf_C105:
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
	jne	.Lhrdbf_2652
	cmpb	$11, %dl
	je	.Lhrdbf_2659
.Lhrdbf_2652:
	leaq	24(%rsp), %r8
	movq	%r9, %rsi
	call .Lhrdbf_entry_hrv_compare
	testl	%eax, %eax
	jne	.Lhrdbf_2660
	movq	24(%rsp), %rax
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2659:
	movq	%rcx, 8(%rsp)
	movq	%rdx, (%rsp)
	call .Lhrdbf_entry_hrv_validate
	movq	(%rsp), %rdx
	movq	8(%rsp), %rcx
	testl	%eax, %eax
	jne	.Lhrdbf_2654
	movq	%rdx, %rdi
	movq	%rcx, %rsi
	movq	%rcx, (%rsp)
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_2654
	movq	(%rsp), %rcx
	xorl	%eax, %eax
	movq	$-1, %rdx
	cmpq	%rcx, %r9
	seta	%al
	cmovb	%rdx, %rax
	addq	$40, %rsp
	ret
.Lhrdbf_2660:
	movl	$.Lhrdbf_C104, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2654:
	movl	$.Lhrdbf_C105, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_compare, .-hrdbf_app_compare
	.section	.rodata
	.align 8
.Lhrdbf_C106:
	.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,69,109,112,116,121,32,114,101,106,101,99,116,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_empty
	.type	hrdbf_app_empty, @function
hrdbf_app_empty:
.Lhrdbf_entry_hrdbf_app_empty:
	endbr64
	movzbl	%dil, %r10d
	movq	%rsi, %r9
	leal	-2(%r10), %eax
	andl	$-3, %eax
	jne	.Lhrdbf_2662
	movq	-8(%rsi), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbf_2672
	movabs	$-4294977025, %rcx
	addq	%rsi, %rdx
	jmp	.Lhrdbf_2664
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2684:
	btq	%rax, %rcx
	jc	.Lhrdbf_2676
	addq	$1, %r9
	cmpq	%r9, %rdx
	je	.Lhrdbf_2672
.Lhrdbf_2664:
	movzbl	(%r9), %eax
	cmpb	$32, %al
	jbe	.Lhrdbf_2684
.Lhrdbf_2676:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2662:
	cmpl	$8, %r10d
	je	.Lhrdbf_2685
	cmpl	$5, %r10d
	je	.Lhrdbf_2686
	cmpl	$7, %r10d
	je	.Lhrdbf_2676
	subq	$8, %rsp
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_2669
	cmpl	$12, %r10d
	ja	.Lhrdbf_2669
	movl	$1, %eax
	movl	%r10d, %ecx
	salq	%cl, %rax
	testl	$6665, %eax
	jne	.Lhrdbf_2670
	cmpl	$1, %r10d
	je	.Lhrdbf_2677
.Lhrdbf_2669:
	movl	$.Lhrdbf_C106, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2672:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2685:
	movl	$1, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_2681
	xorl	%eax, %eax
	cmpq	$0, -8(%rsi)
	sete	%al
	ret
.Lhrdbf_2681:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2686:
	testq	%rdi, %rdi
	js	.Lhrdbf_2687
.Lhrdbf_2668:
	movq	%r9, %xmm0
	xorl	%eax, %eax
	movl	$0, %edx
	ucomisd	.Lhrdbf_C50(%rip), %xmm0
	setnp	%al
	cmovne	%rdx, %rax
	ret
.Lhrdbf_2687:
	movq	(%rsi), %r9
	jmp	.Lhrdbf_2668
.Lhrdbf_2670:
	xorl	%eax, %eax
	testq	%r9, %r9
	sete	%al
.Lhrdbf_2661:
	addq	$8, %rsp
	ret
.Lhrdbf_2677:
	movl	$1, %eax
	jmp	.Lhrdbf_2661
	.size	hrdbf_app_empty, .-hrdbf_app_empty
	.section	.rodata
	.align 8
.Lhrdbf_C107:
	.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,100,105,118,105,115,105,111,110,32,98,121,32,122,101,114,111,10,0
	.align 8
.Lhrdbf_C108:
	.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,111,110,32,97,32,78,73,76,32,111,114,32,110,111,110,45,110,117,109,101,114,105,99,32,111,112,101,114,97,110,100,10,0
	.section	.rodata
.Lhrdbf_C109:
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
	je	.Lhrdbf_2693
	cmpl	$1, %eax
	je	.Lhrdbf_2694
	testl	%eax, %eax
	jne	.Lhrdbf_2695
	movq	(%rsp), %rax
	movq	8(%rsp), %rdx
	addq	$24, %rsp
	ret
.Lhrdbf_2693:
	movl	$.Lhrdbf_C107, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2695:
	movl	$.Lhrdbf_C109, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2694:
	movl	$.Lhrdbf_C108, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_arith, .-hrdbf_app_arith
	.section	.rodata
	.align 8
.Lhrdbf_C110:
	.byte 104,98,99,58,32,68,66,70,45,97,99,116,105,118,101,32,100,121,110,97,109,105,99,32,115,99,97,108,97,114,32,99,111,110,115,117,109,101,114,32,105,115,32,111,117,116,115,105,100,101,32,116,104,101,32,97,100,109,105,116,116,101,100,32,115,117,98,115,101,116,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_unsupported
	.type	hrdbf_app_unsupported, @function
hrdbf_app_unsupported:
.Lhrdbf_entry_hrdbf_app_unsupported:
	endbr64
	movl	$.Lhrdbf_C110, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_unsupported, .-hrdbf_app_unsupported
	.p2align 4
	.globl	hrdbf_app_fieldpos
	.type	hrdbf_app_fieldpos, @function
hrdbf_app_fieldpos:
.Lhrdbf_entry_hrdbf_app_fieldpos:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41520, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.Lhrdbf_2711
	pushq	%rbp
	pushq	%rbx
	movzwl	hrdbf_wa_tab+36(%rdx), %ebx
	testl	%ebx, %ebx
	je	.Lhrdbf_2712
	imulq	$2595, %rax, %rax
	movq	%rdi, %r10
	movq	%rsi, %r11
	xorl	%ebp, %ebp
	salq	$4, %rax
	leaq	hrdbf_wa_tab+42(%rax), %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2710:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2699:
	cmpb	$0, (%rdi,%rax)
	je	.Lhrdbf_2719
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_2699
	cmpq	$11, %r11
	je	.Lhrdbf_2703
.Lhrdbf_2702:
	addl	$1, %ebp
	addq	$16, %rdi
	cmpl	%ebp, %ebx
	jne	.Lhrdbf_2710
.Lhrdbf_2712:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2719:
	cmpq	%rax, %r11
	jne	.Lhrdbf_2702
	testq	%r11, %r11
	je	.Lhrdbf_2709
.Lhrdbf_2703:
	xorl	%esi, %esi
	jmp	.Lhrdbf_2704
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2708:
	addq	$1, %rsi
	cmpq	%rsi, %rax
	jbe	.Lhrdbf_2705
.Lhrdbf_2704:
	movzbl	(%rdi,%rsi), %edx
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r8b
	cmovb	%ecx, %edx
	movzbl	(%r10,%rsi), %ecx
	leal	-97(%rcx), %r9d
	leal	-32(%rcx), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %ecx
	cmpb	%dl, %cl
	je	.Lhrdbf_2708
.Lhrdbf_2705:
	cmpq	%rsi, %rax
	jne	.Lhrdbf_2702
.Lhrdbf_2709:
	leal	1(%rbp), %eax
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_2711:
	movq	$-1, %rax
	ret
	.size	hrdbf_app_fieldpos, .-hrdbf_app_fieldpos
	.section	.rodata
	.align 8
.Lhrdbf_C111:
	.string	"unsupported table version or header flags"
	.section	.rodata
.Lhrdbf_C112:
	.string	"unsupported field type"
	.section	.rodata
	.align 8
.Lhrdbf_C113:
	.string	"size or field-count limit exceeded"
	.section	.rodata
.Lhrdbf_C114:
	.string	"record content invalid"
.Lhrdbf_C115:
	.string	"I/O error"
.Lhrdbf_C116:
	.string	"out of memory"
	.section	.rodata
	.align 32
	.type	hrdbf_local_CSWTCH.662, @object
	.size	hrdbf_local_CSWTCH.662, 56
hrdbf_local_CSWTCH.662:
.Lhrdbf_entry_hrdbf_local_CSWTCH.662:
	.quad	.Lhrdbf_C111
	.quad	.Lhrdbf_C112
	.quad	.Lhrdbf_C113
	.quad	.Lhrdbf_C114
	.quad	.Lhrdbf_C61
	.quad	.Lhrdbf_C115
	.quad	.Lhrdbf_C116
	.align 32
	.type	hrdbf_local_CSWTCH.634, @object
	.size	hrdbf_local_CSWTCH.634, 40
hrdbf_local_CSWTCH.634:
.Lhrdbf_entry_hrdbf_local_CSWTCH.634:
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
.Lhrdbf_C117:
	.string	"ok"
	.section	.rodata
	.align 8
.Lhrdbf_C118:
	.string	"DBF value type outside admitted operation"
	.align 8
.Lhrdbf_C119:
	.string	"DBF decimal numeric cannot enter I64 operation"
	.align 8
.Lhrdbf_C120:
	.string	"DBF value output buffer too short"
	.align 8
.Lhrdbf_C121:
	.string	"DBF value tag or metadata invalid"
	.align 8
.Lhrdbf_C122:
	.string	"DBF arithmetic division by zero"
	.section	.rodata
	.align 32
	.type	hrdbf_local_CSWTCH.625, @object
	.size	hrdbf_local_CSWTCH.625, 48
hrdbf_local_CSWTCH.625:
.Lhrdbf_entry_hrdbf_local_CSWTCH.625:
	.quad	.Lhrdbf_C117
	.quad	.Lhrdbf_C118
	.quad	.Lhrdbf_C119
	.quad	.Lhrdbf_C120
	.quad	.Lhrdbf_C121
	.quad	.Lhrdbf_C122
	.align 8
	.type	hrdbf_local_CSWTCH.598, @object
	.size	hrdbf_local_CSWTCH.598, 13
hrdbf_local_CSWTCH.598:
.Lhrdbf_entry_hrdbf_local_CSWTCH.598:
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
.zero 332160
.text

.bss
.balign 32
hrdbf_open_tmp:
.Lhrdbf_entry_hrdbf_open_tmp:
.zero 32944
.text
	.section	.rodata
	.align 8
.Lhrdbf_C0:
	.long	0
	.long	1076101120
	.align 8
.Lhrdbf_C50:
	.long	0
	.long	0
	.align 8
.Lhrdbf_C89:
	.long	-798530048
	.long	1138748221
	.align 8
.Lhrdbf_C90:
	.long	-798530048
	.long	-1008735427
	.align 8
.Lhrdbf_C91:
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
