	.text
	.p2align 4
	.type	hrdbf_local_dset, @function
hrdbf_local_dset:
.Lhrdbf_entry_hrdbf_local_dset:
	leaq	32800(%rdi), %rax
	addq	$32959, %rdi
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
	leaq	32800(%rdi), %rax
	addq	$32959, %rdi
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
	leaq	33025(%rdi), %rax
	addq	$33184, %rdi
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
	leaq	33025(%rdi), %rax
	addq	$33184, %rdi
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
	movzwl	78(%r8,%rdx), %r11d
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
	movzbl	64(%r13,%rsi), %ecx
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
	cmpb	$0, 64(%rsi,%rcx)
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
	cmpb	$67, 75(%rcx)
	jne	.Lhrdbf_131
	movzbl	76(%rcx), %ecx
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
	movzwl	78(%rdx,%rax), %edx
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
	imulq	$41568, %rax, %rdx
	addq	$hrdbf_wa_tab, %rdx
	movq	33264(%rdx), %rcx
	movl	33216(%rdx), %esi
	cmpq	%rsi, %rcx
	jnb	.Lhrdbf_323
	movq	33208(%rdx), %rdx
	movl	(%rdx,%rcx,8), %edx
.Lhrdbf_324:
	imulq	$41568, %rax, %rax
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
	imulq	$41568, %r8, %rax
	movl	hrdbf_wa_tab+33216(%rax), %ecx
	addq	$hrdbf_wa_tab, %rax
	testl	%ecx, %ecx
	je	.Lhrdbf_349
	movq	33208(%rax), %rsi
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
	imulq	$41568, %r8, %r8
	movq	%rax, hrdbf_wa_tab+33264(%r8)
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
	cmpq	$0, 32968(%rbx)
	je	.Lhrdbf_378
	.p2align 4,,10
	.p2align 3
.Lhrdbf_375:
	movq	32960(%rbx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, 0(%r13,%rax)
	leal	1(%rdx), %eax
	movq	%rax, %rdx
	cmpq	32968(%rbx), %rax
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
	movq	33000(%rbx), %rdi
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
	movq	33000(%rbx), %rdi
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
	movq	33000(%rbx), %rdi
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
	movq	32960(%rbx), %rdi
	movq	32968(%rbx), %rsi
	movl	$11, %eax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_379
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
	.type	hrdbf_file_write_memo.part.0, @function
hrdbf_file_write_memo.part.0:
.Lhrdbf_entry_hrdbf_file_write_memo.part.0:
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
	je	.Lhrdbf_434
	cmpq	$7, 32984(%rdi)
	movq	%rdi, %rbx
	movl	$1, %eax
	jbe	.Lhrdbf_414
	movl	(%rdx), %r14d
	testl	%r14d, %r14d
	je	.Lhrdbf_414
	movl	%r14d, %r12d
	movq	%rsi, %r15
	salq	$9, %r12
	leaq	(%r12,%rbp), %rax
	leaq	2(%rax), %rsi
	movq	%rax, 8(%rsp)
	movl	$4, %eax
	movq	%rsi, 16(%rsp)
	cmpq	$1073741824, %rsi
	ja	.Lhrdbf_414
	movl	$9, %r13d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$3, %edx
	movl	$34, %r10d
	movq	$-1, %r8
	movq	%r13, %rax
	syscall
	leaq	4095(%rax), %rdx
	movq	%rax, %r13
	movl	$8, %eax
	cmpq	$4094, %rdx
	jbe	.Lhrdbf_414
	testq	%r13, %r13
	je	.Lhrdbf_414
	movq	32984(%rbx), %rax
	testq	%rax, %rax
	je	.Lhrdbf_419
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_417:
	movq	32976(%rbx), %rax
	movzbl	(%rax,%rdx), %eax
	movb	%al, 0(%r13,%rdx)
	movq	32984(%rbx), %rax
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jb	.Lhrdbf_417
	jmp	.Lhrdbf_467
	.p2align 4,,10
	.p2align 3
.Lhrdbf_434:
	movl	$1, %eax
.Lhrdbf_414:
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
.Lhrdbf_419:
	movb	$0, 0(%r13,%rax)
	addq	$1, %rax
.Lhrdbf_467:
	cmpq	%rax, %r12
	ja	.Lhrdbf_419
	leaq	(%r12,%r13), %rsi
	testq	%rbp, %rbp
	je	.Lhrdbf_420
	movq	8(%rsp), %rax
	movq	%r15, %rdx
	subq	%rsi, %rdx
	leaq	(%rax,%r13), %rdi
	movq	%rsi, %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_421:
	movzbl	(%rdx,%rax), %ecx
	addq	$1, %rax
	movb	%cl, -1(%rax)
	cmpq	%rax, %rdi
	jne	.Lhrdbf_421
.Lhrdbf_420:
	movq	8(%rsp), %rax
	movq	%rbp, %rdx
	movb	$26, 0(%r13,%rax)
	movb	$26, 1(%rax,%r13)
	leaq	513(%rbp), %rax
	shrq	$9, %rax
	addl	%r14d, %eax
	movl	%eax, 0(%r13)
	addq	$2, %rdx
	je	.Lhrdbf_422
	movl	$18, %r8d
	movq	%r12, %r10
	.p2align 4,,10
	.p2align 3
.Lhrdbf_426:
	movq	33016(%rbx), %rdi
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_426
	testq	%rax, %rax
	jle	.Lhrdbf_441
	cmpq	%rdx, %rax
	ja	.Lhrdbf_441
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_426
.Lhrdbf_422:
	movq	%r13, %rsi
	movl	$4, %edx
	xorl	%r10d, %r10d
	movl	$18, %r8d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_431:
	movq	33016(%rbx), %rdi
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_431
	testq	%rax, %rax
	jle	.Lhrdbf_441
	cmpq	%rdx, %rax
	ja	.Lhrdbf_441
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_431
	movq	33016(%rbx), %rdi
	movq	16(%rsp), %rsi
	movl	$77, %eax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_468
	movl	$11, %r8d
	movq	32976(%rbx), %rdi
	movq	32984(%rbx), %rsi
	movq	%r8, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_469
	movq	16(%rsp), %rax
	movq	%r13, 32976(%rbx)
	movq	%r13, 48(%rbx)
	movq	%rax, 32984(%rbx)
	movq	%rax, 56(%rbx)
	movq	(%rsp), %rax
	movl	%r14d, (%rax)
	xorl	%eax, %eax
	jmp	.Lhrdbf_414
	.p2align 4,,10
	.p2align 3
.Lhrdbf_441:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r13, %rdi
	syscall
	movl	$7, %eax
	jmp	.Lhrdbf_414
.Lhrdbf_468:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	movq	%r13, %rdi
	syscall
	movl	$7, %eax
	jmp	.Lhrdbf_414
.Lhrdbf_469:
	movq	16(%rsp), %rsi
	movq	%r8, %rax
	movq	%r13, %rdi
	syscall
	movl	$7, %eax
	jmp	.Lhrdbf_414
	.size	hrdbf_file_write_memo.part.0, .-hrdbf_file_write_memo.part.0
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
	jne	.Lhrdbf_470
	orl	%eax, %edx
	movb	%dl, (%rdi)
.Lhrdbf_470:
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
	ja	.Lhrdbf_476
	movq	%rsi, %r12
	testq	%rsi, %rsi
	je	.Lhrdbf_476
	movq	%rdx, %rbp
	testl	$511, %edx
	jne	.Lhrdbf_476
	movq	%rcx, %r13
	testq	%rcx, %rcx
	je	.Lhrdbf_476
	cmpb	$0, 40(%rcx)
	je	.Lhrdbf_476
	movq	%rdi, %rbx
	movl	$1, %edx
	movl	$224, %esi
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_local_cxheader
	testl	%eax, %eax
	jne	.Lhrdbf_472
	cmpw	$10, 12(%r12)
	movl	$2, %eax
	jne	.Lhrdbf_472
	cmpw	$1, 510(%r12)
	jne	.Lhrdbf_472
	cmpb	$0, 512(%r12)
	jne	.Lhrdbf_472
	movl	(%r12), %r10d
	cmpl	$1023, %r10d
	jbe	.Lhrdbf_476
	testl	$511, %r10d
	jne	.Lhrdbf_476
	movl	%r10d, %edx
	leaq	-512(%rbp), %r11
	cmpq	%r11, %rdx
	ja	.Lhrdbf_476
	leaq	(%r12,%rdx), %rdi
	cmpw	$3, (%rdi)
	jne	.Lhrdbf_472
	cmpw	$1, 2(%r12,%rdx)
	jne	.Lhrdbf_472
	cmpl	$-1, 4(%r12,%rdx)
	jne	.Lhrdbf_476
	cmpl	$-1, 8(%r12,%rdx)
	jne	.Lhrdbf_476
	leaq	64(%rsp), %rdx
	movl	$10, %esi
	movl	%r10d, 24(%rsp)
	movq	%r9, %r15
	movq	%r11, 16(%rsp)
	movq	%rdi, 8(%rsp)
	call .Lhrdbf_entry_hrdbf_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbf_472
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
	jne	.Lhrdbf_472
	movl	80(%rsp), %eax
	leal	24(%rax), %edx
	movq	56(%rsp), %rax
	subq	%rdx, %rax
	movzwl	66(%rsp), %edx
	cmpq	%rdx, %rax
	jne	.Lhrdbf_476
	movl	52(%rsp), %r8d
	cmpl	$1023, %r8d
	jbe	.Lhrdbf_476
	testl	$511, %r8d
	jne	.Lhrdbf_476
	movq	16(%rsp), %r11
	movl	%r8d, %r9d
	cmpq	%r9, %r11
	jb	.Lhrdbf_476
	leaq	-1024(%rbp), %rax
	cmpq	%r9, %rax
	jb	.Lhrdbf_476
	movl	24(%rsp), %r10d
	cmpl	%r10d, %r8d
	je	.Lhrdbf_476
	leal	512(%r8), %r11d
	cmpl	%r10d, %r11d
	je	.Lhrdbf_476
	movabs	$-8646911293074243583, %rdx
	xorl	%eax, %eax
	jmp	.Lhrdbf_477
.Lhrdbf_550:
	movq	%rdx, %rsi
	shrq	%cl, %rsi
	movq	%rsi, %rcx
	andb	$1, %cl
	je	.Lhrdbf_514
	addq	$1, %rax
	cmpq	$10, %rax
	je	.Lhrdbf_549
.Lhrdbf_477:
	movzbl	96(%rsp,%rax), %ecx
	movb	%cl, 8(%rsp)
	subl	$32, %ecx
	cmpb	$63, %cl
	jbe	.Lhrdbf_550
.Lhrdbf_514:
	movl	$2, %eax
	jmp	.Lhrdbf_472
	.p2align 4,,10
	.p2align 3
.Lhrdbf_476:
	movl	$1, %eax
.Lhrdbf_472:
	addq	$936, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_549:
	leaq	(%r12,%r9), %rax
	xorl	%edx, %edx
	movl	$96, %esi
	movq	%rax, %rdi
	movq	%rax, 24(%rsp)
	call .Lhrdbf_entry_hrdbf_local_cxheader
	testl	%eax, %eax
	jne	.Lhrdbf_472
	movzwl	510(%r12,%r9), %eax
	leaq	-2(%rax), %rdx
	cmpq	$254, %rdx
	ja	.Lhrdbf_514
	leaq	(%r11,%rax), %rdx
	cmpb	$0, -1(%r12,%rdx)
	jne	.Lhrdbf_514
	cmpb	$0, (%r12,%rdx)
	jne	.Lhrdbf_514
	xorl	%edx, %edx
	leaq	(%r12,%r11), %rdi
	subq	$1, %rax
.Lhrdbf_478:
	cmpb	$0, (%rdi,%rdx)
	je	.Lhrdbf_514
	addq	$1, %rdx
	cmpq	%rdx, %rax
	ja	.Lhrdbf_478
	movzwl	36(%r13), %ecx
	xorl	%r11d, %r11d
	movl	%ecx, 36(%rsp)
	movzwl	%cx, %ecx
	movq	%rcx, 40(%rsp)
.Lhrdbf_479:
	cmpq	%r11, 40(%rsp)
	jbe	.Lhrdbf_514
	movq	%r11, %rdx
	salq	$4, %rdx
	leaq	0(%r13,%rdx), %rcx
	xorl	%edx, %edx
	movq	%rcx, 8(%rsp)
.Lhrdbf_488:
	movq	8(%rsp), %rcx
	movzbl	64(%rcx,%rdx), %ecx
	movb	%cl, 16(%rsp)
	testb	%cl, %cl
	je	.Lhrdbf_482
	leal	-97(%rcx), %esi
	cmpb	$25, %sil
	ja	.Lhrdbf_483
	subl	$32, %ecx
	movb	%cl, 16(%rsp)
.Lhrdbf_483:
	movzbl	(%rdi,%rdx), %esi
	leal	-97(%rsi), %ecx
	cmpb	$25, %cl
	ja	.Lhrdbf_484
	subl	$32, %esi
.Lhrdbf_484:
	cmpb	16(%rsp), %sil
	jne	.Lhrdbf_482
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.Lhrdbf_480
	cmpq	$11, %rdx
	jne	.Lhrdbf_488
	cmpq	$11, %rax
	jne	.Lhrdbf_482
.Lhrdbf_486:
	cmpl	%r11d, 36(%rsp)
	je	.Lhrdbf_514
	movq	8(%rsp), %rax
	cmpb	$67, 75(%rax)
	jne	.Lhrdbf_514
	movzbl	76(%rax), %eax
	cmpb	$-16, %al
	ja	.Lhrdbf_513
	cmpw	12(%r12,%r9), %ax
	jne	.Lhrdbf_514
	movl	16(%r13), %eax
	cmpq	%r15, %rax
	ja	.Lhrdbf_518
	testq	%r14, %r14
	jne	.Lhrdbf_520
	testl	%eax, %eax
	jne	.Lhrdbf_518
.Lhrdbf_520:
	movq	%rbp, %r9
	addq	$7, %rax
	shrq	$9, %r9
	shrq	$3, %rax
	addq	$7, %r9
	shrq	$3, %r9
	cmpq	$0, 992(%rsp)
	je	.Lhrdbf_518
	addq	%r9, %rax
	cmpq	1000(%rsp), %rax
	ja	.Lhrdbf_518
	xorl	%edx, %edx
.Lhrdbf_490:
	movq	992(%rsp), %rcx
	movb	$0, (%rcx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.Lhrdbf_490
	movzbl	(%rcx), %eax
	testb	$1, %al
	jne	.Lhrdbf_491
	orl	$1, %eax
	movb	%al, (%rcx)
.Lhrdbf_491:
	testb	$2, %al
	jne	.Lhrdbf_492
	movq	992(%rsp), %rcx
	orl	$2, %eax
	movb	%al, (%rcx)
.Lhrdbf_492:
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
.Lhrdbf_493:
	movl	$0, 312(%rax)
	addq	$4, %rax
	movl	$0, 52(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbf_493
	movq	24(%rsp), %rax
	xorl	%edx, %edx
	leaq	352(%rsp), %rdi
	movl	(%rax), %esi
	call .Lhrdbf_entry_hrdbf_local_cxvisit
	testl	%eax, %eax
	je	.Lhrdbf_551
.Lhrdbf_494:
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	jmp	.Lhrdbf_472
.Lhrdbf_480:
	cmpq	$11, %rax
	je	.Lhrdbf_486
	movq	%r11, %rdx
	salq	$4, %rdx
	addq	%r13, %rdx
	cmpb	$0, 64(%rdx,%rax)
	je	.Lhrdbf_486
.Lhrdbf_482:
	addq	$1, %r11
	jmp	.Lhrdbf_479
.Lhrdbf_518:
	movl	$3, %eax
	jmp	.Lhrdbf_472
.Lhrdbf_513:
	movl	$5, %eax
	jmp	.Lhrdbf_472
.Lhrdbf_551:
	movl	400(%rsp), %ecx
	movl	$4, %eax
	cmpl	16(%r13), %ecx
	jne	.Lhrdbf_494
	xorl	%edx, %edx
	jmp	.Lhrdbf_496
.Lhrdbf_552:
	cmpq	$63, %rdx
	ja	.Lhrdbf_521
.Lhrdbf_496:
	movl	408(%rsp,%rdx,4), %eax
	testl	%eax, %eax
	je	.Lhrdbf_495
	xorl	%eax, %eax
	cmpl	$-1, 664(%rsp,%rdx,4)
	setne	%al
.Lhrdbf_495:
	addq	$1, %rdx
	testb	$1, %al
	je	.Lhrdbf_552
.Lhrdbf_521:
	testl	%eax, %eax
	jne	.Lhrdbf_494
	movl	%ecx, 24(%rbx)
	jmp	.Lhrdbf_472
	.size	hrcdx_open, .-hrcdx_open
	.p2align 4
	.type	hrdbf_local_put_number.isra.0, @function
hrdbf_local_put_number.isra.0:
.Lhrdbf_entry_hrdbf_local_put_number.isra.0:
	movl	%esi, %r11d
	movl	$3, %r10d
	movl	%edx, %esi
	cmpb	$78, %r11b
	jne	.Lhrdbf_553
	movzwl	%cx, %ecx
	leaq	(%rdi,%rcx), %rdx
	movzbl	%sil, %ecx
	cmpl	%r9d, %ecx
	jb	.Lhrdbf_574
	subl	%r9d, %ecx
	je	.Lhrdbf_559
	leal	-1(%rcx), %edi
	movq	%rdx, %rax
	addq	%rdx, %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_560:
	movq	%rax, %rsi
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdi, %rsi
	jne	.Lhrdbf_560
.Lhrdbf_559:
	testl	%r9d, %r9d
	je	.Lhrdbf_558
	leal	-1(%r9), %eax
	leaq	1(%r8,%rax), %rdi
	movl	%ecx, %eax
	subl	%r8d, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_561:
	movzbl	(%r8), %esi
	leal	(%rax,%r8), %ecx
	addq	$1, %r8
	movb	%sil, (%rdx,%rcx)
	cmpq	%rdi, %r8
	jne	.Lhrdbf_561
.Lhrdbf_558:
	xorl	%r10d, %r10d
.Lhrdbf_553:
	movl	%r10d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_574:
	movq	%rdx, %rax
	movzbl	%sil, %edx
	addq	%rax, %rdx
	testl	%ecx, %ecx
	je	.Lhrdbf_558
	.p2align 4,,10
	.p2align 3
.Lhrdbf_557:
	movb	$42, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_558
	movb	$42, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_557
	jmp	.Lhrdbf_558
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
	ja	.Lhrdbf_575
	movzbl	12(%rsi), %r12d
	movq	%rsi, %r10
	cmpl	$17, %ecx
	ja	.Lhrdbf_601
	cmpb	%r12b, %r13b
	jnb	.Lhrdbf_601
	movq	%rdi, %rbp
	movq	%rdx, %rsi
	xorl	%r8d, %r8d
	testq	%rdx, %rdx
	jns	.Lhrdbf_577
	negq	%rsi
	movl	$1, %r8d
.Lhrdbf_577:
	movzbl	%r13b, %ebx
	cmpl	%ebx, %ecx
	jbe	.Lhrdbf_578
	subl	%ebx, %ecx
	je	.Lhrdbf_579
	xorl	%eax, %eax
	movl	$1, %edi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_580:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%eax, %ecx
	jne	.Lhrdbf_580
	movq	%rsi, %rax
	xorl	%edx, %edx
	divq	%rdi
	shrq $1, %rdi
	movq	%rax, %rsi
	cmpq	%rdi, %rdx
	jb	.Lhrdbf_581
.Lhrdbf_579:
	addq	$1, %rsi
.Lhrdbf_581:
	movabs	$-3689348814741910323, %r9
	movq	%rsp, %rdi
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_586:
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
	ja	.Lhrdbf_586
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
	ja	.Lhrdbf_629
	testl	%r8d, %r8d
	je	.Lhrdbf_592
	movb	$45, 48(%rsp)
.Lhrdbf_592:
	cmpl	%ecx, %ebx
	jb	.Lhrdbf_630
	leal	1(%r8), %r9d
	movl	%r8d, %r8d
	movb	$48, 48(%rsp,%r8)
.Lhrdbf_594:
	testb	%r13b, %r13b
	je	.Lhrdbf_596
	cmpl	%ecx, %ebx
	movl	%r9d, %edx
	leal	1(%r9), %eax
	cmovbe	%ebx, %ecx
	movb	$46, 48(%rsp,%rdx)
	subl	%ecx, %ebx
	je	.Lhrdbf_597
	leal	1(%rbx,%r9), %edi
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_598:
	movl	%edx, %esi
	addl	$1, %edx
	movb	$48, 48(%rsp,%rsi)
	cmpl	%edx, %edi
	jne	.Lhrdbf_598
	addl	%ebx, %eax
.Lhrdbf_597:
	leal	(%rcx,%rax), %r9d
	leal	-1(%rcx,%rax), %esi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_599:
	movl	%esi, %ecx
	movl	%eax, %edx
	subl	%eax, %ecx
	addl	$1, %eax
	movzbl	(%rsp,%rcx), %ecx
	movb	%cl, 48(%rsp,%rdx)
	cmpl	%eax, %r9d
	jne	.Lhrdbf_599
.Lhrdbf_596:
	movzbl	11(%r10), %esi
	leaq	48(%rsp), %r8
	movl	%r14d, %ecx
	movl	%r12d, %edx
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_put_number.isra.0
.Lhrdbf_575:
	addq	$112, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_601:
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
.Lhrdbf_578:
	jnb	.Lhrdbf_581
	movl	%ebx, %edi
	subl	%ecx, %edi
	je	.Lhrdbf_581
	movabs	$1844674407370955161, %rdx
	cmpq	%rdx, %rsi
	ja	.Lhrdbf_582
	xorl	%eax, %eax
	jmp	.Lhrdbf_583
	.p2align 4,,10
	.p2align 3
.Lhrdbf_585:
	cmpq	%rdx, %rsi
	ja	.Lhrdbf_582
.Lhrdbf_583:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%eax, %edi
	jne	.Lhrdbf_585
	jmp	.Lhrdbf_581
	.p2align 4,,10
	.p2align 3
.Lhrdbf_630:
	testl	%r9d, %r9d
	je	.Lhrdbf_605
	movl	%edx, %r9d
	addl	%r8d, %r11d
	jmp	.Lhrdbf_595
	.p2align 4,,10
	.p2align 3
.Lhrdbf_631:
	movl	%r11d, %eax
	movl	%esi, %r8d
	subl	%esi, %eax
	movzbl	(%rsp,%rax), %eax
.Lhrdbf_595:
	leal	1(%r8), %esi
	movl	%r8d, %r8d
	movb	%al, 48(%rsp,%r8)
	cmpl	%esi, %edx
	jne	.Lhrdbf_631
	jmp	.Lhrdbf_594
	.p2align 4,,10
	.p2align 3
.Lhrdbf_629:
	xorl	%eax, %eax
	leaq	0(%rbp,%r14), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_590:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %edi
	ja	.Lhrdbf_590
	xorl	%eax, %eax
.Lhrdbf_632:
	addq	$112, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_582:
	movzwl	14(%r10), %edx
	xorl	%eax, %eax
	addq	%rbp, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_584:
	movb	$42, (%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %r12d
	ja	.Lhrdbf_584
	xorl	%eax, %eax
	jmp	.Lhrdbf_632
.Lhrdbf_605:
	movl	%r8d, %r9d
	jmp	.Lhrdbf_594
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
	jbe	.Lhrdbf_678
	leal	-1(%r8), %edx
	xorl	%r10d, %r10d
	cmpl	%edx, %esi
	ja	.Lhrdbf_679
.Lhrdbf_640:
	cmpl	$1, %r8d
	je	.Lhrdbf_641
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_644
	.p2align 4,,10
	.p2align 3
.Lhrdbf_642:
	addl	$1, %ecx
	cmpl	%ecx, %edx
	je	.Lhrdbf_641
.Lhrdbf_644:
	cmpl	%ecx, %esi
	jbe	.Lhrdbf_642
	movl	%ecx, %eax
	shrl	$5, %eax
	movl	(%rdi,%rax,4), %eax
	shrl	%cl, %eax
	andl	$1, %eax
	je	.Lhrdbf_642
	testl	%r10d, %r10d
	movl	$3, %edx
	cmovne	%edx, %eax
.Lhrdbf_655:
	cmpl	$31, %r8d
	jbe	.Lhrdbf_649
	movl	%r8d, %r11d
	shrl	$5, %r11d
	cmpl	%r11d, %r9d
	jbe	.Lhrdbf_651
	leal	-1(%r9), %ecx
	movq	%rdi, %rdx
	movl	%r11d, %esi
	subl	%r11d, %ecx
	leaq	4(%rdi,%rcx,4), %r10
	.p2align 4,,10
	.p2align 3
.Lhrdbf_650:
	movl	(%rdx,%rsi,4), %ecx
	addq	$4, %rdx
	movl	%ecx, -4(%rdx)
	cmpq	%r10, %rdx
	jne	.Lhrdbf_650
.Lhrdbf_651:
	movl	%r9d, %edx
	subl	%r11d, %edx
	movl	%edx, 288(%rdi)
	cmpl	%edx, %r9d
	jbe	.Lhrdbf_649
	movl	%edx, %ecx
	leal	-1(%r11), %esi
	leaq	(%rdi,%rcx,4), %rdx
	addq	%rsi, %rcx
	leaq	4(%rdi,%rcx,4), %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_652:
	movl	$0, (%rdx)
	addq	$4, %rdx
	cmpq	%rcx, %rdx
	jne	.Lhrdbf_652
.Lhrdbf_649:
	andl	$31, %r8d
	jne	.Lhrdbf_646
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_679:
	movl	%edx, %eax
	movl	%edx, %ecx
	shrl	$5, %eax
	movl	(%rdi,%rax,4), %r10d
	shrl	%cl, %r10d
	andl	$1, %r10d
	jmp	.Lhrdbf_640
	.p2align 4,,10
	.p2align 3
.Lhrdbf_678:
	xorl	%eax, %eax
	testl	%esi, %esi
	je	.Lhrdbf_635
	xorl	%r9d, %r9d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_637:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%rdi,%rdx,4), %edx
	shrl	%cl, %edx
	andl	$1, %edx
	cmovne	%edx, %eax
	cmovne	%ecx, %r9d
	addl	$1, %ecx
	cmpl	%ecx, %esi
	jne	.Lhrdbf_637
	testl	%eax, %eax
	je	.Lhrdbf_635
	xorl	%r10d, %r10d
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_638:
	movl	%ecx, %edx
	shrl	$5, %edx
	movl	(%rdi,%rdx,4), %edx
	shrl	%cl, %edx
	addl	$1, %ecx
	andl	$1, %edx
	addl	%edx, %r10d
	cmpl	%ecx, %esi
	jne	.Lhrdbf_638
	subl	$1, %r8d
	cmpl	%r9d, %r8d
	ja	.Lhrdbf_635
	sete	%al
	xorl	%edx, %edx
	cmpl	$1, %r10d
	sete	%dl
	andl	%eax, %edx
	movl	$3, %eax
	subl	%edx, %eax
.Lhrdbf_635:
	movl	$1, 288(%rdi)
	movl	$0, (%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_641:
	leal	(%r10,%r10), %eax
	jmp	.Lhrdbf_655
	.p2align 4,,10
	.p2align 3
.Lhrdbf_646:
	movl	288(%rdi), %ecx
	pushq	%rbx
	leal	-1(%rcx), %ebx
	cmpl	$1, %ecx
	jbe	.Lhrdbf_653
	movl	$32, %r10d
	subl	$2, %ecx
	movq	%rdi, %rdx
	subl	%r8d, %r10d
	leaq	4(%rdi,%rcx,4), %r11
	.p2align 4,,10
	.p2align 3
.Lhrdbf_654:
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
	jne	.Lhrdbf_654
	movl	%ebx, %esi
	movl	%r8d, %ecx
	movl	(%rdi,%rsi,4), %edx
	shrl	%cl, %edx
	movl	%edx, (%rdi,%rsi,4)
	testl	%edx, %edx
	je	.Lhrdbf_680
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_680:
	movl	%ebx, 288(%rdi)
	popq	%rbx
	ret
.Lhrdbf_653:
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
.Lhrdbf_682:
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
	jbe	.Lhrdbf_692
	cmpl	$19, %r8d
	jbe	.Lhrdbf_682
.Lhrdbf_692:
	leaq	33025(%rdi), %r10
	leaq	33184(%rdi), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_690:
	movb	%cl, 14(%rsp)
	leal	-1(%r8), %r9d
	movq	%r10, %rax
	movb	$0, 15(%rsp)
	jmp	.Lhrdbf_684
	.p2align 4,,10
	.p2align 3
.Lhrdbf_686:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_685
.Lhrdbf_684:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_686
	leaq	14(%rsp), %rdx
	cmpq	%rsi, %rax
	jb	.Lhrdbf_687
	jmp	.Lhrdbf_685
	.p2align 4,,10
	.p2align 3
.Lhrdbf_688:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %rdi
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_685
	movzbl	1(%rdx), %ecx
	movq	%rdi, %rdx
.Lhrdbf_687:
	testb	%cl, %cl
	jne	.Lhrdbf_688
.Lhrdbf_685:
	movb	$0, (%rax)
	testl	%r9d, %r9d
	je	.Lhrdbf_681
	leal	-2(%r8), %eax
	movl	%r9d, %r8d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.Lhrdbf_690
.Lhrdbf_681:
	addq	$56, %rsp
	ret
	.size	hrdbf_local_fdec, .-hrdbf_local_fdec
	.section	.rodata
.Lhrdbf_C1:
	.string	" (errno "
	.text
	.p2align 4
	.type	hrdbf_local_ferr, @function
hrdbf_local_ferr:
.Lhrdbf_entry_hrdbf_local_ferr:
	leaq	33025(%rdi), %r11
	pushq	%rbx
	leaq	33184(%rdi), %rbx
	movq	%r11, %rax
	jmp	.Lhrdbf_700
	.p2align 4,,10
	.p2align 3
.Lhrdbf_702:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rsi
	cmpq	%rbx, %rax
	jnb	.Lhrdbf_701
.Lhrdbf_700:
	movzbl	(%rsi), %ecx
	testb	%cl, %cl
	jne	.Lhrdbf_702
.Lhrdbf_701:
	movb	$0, (%rax)
	movq	%r11, %rax
	jmp	.Lhrdbf_704
	.p2align 4,,10
	.p2align 3
.Lhrdbf_706:
	addq	$1, %rax
	cmpq	%rbx, %rax
	jnb	.Lhrdbf_705
.Lhrdbf_704:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_706
	cmpq	%rax, %rbx
	jbe	.Lhrdbf_705
	movl	$32, %esi
	movl	$.Lhrdbf_C1, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_707:
	movb	%sil, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%rbx, %rax
	jnb	.Lhrdbf_705
	movzbl	(%rcx), %esi
	testb	%sil, %sil
	jne	.Lhrdbf_707
.Lhrdbf_705:
	movq	%rdx, %rsi
	movb	$0, (%rax)
	negq	%rsi
	cmovs	%rdx, %rsi
	call .Lhrdbf_entry_hrdbf_local_fdec
	jmp	.Lhrdbf_708
	.p2align 4,,10
	.p2align 3
.Lhrdbf_710:
	addq	$1, %r11
	cmpq	%rbx, %r11
	jnb	.Lhrdbf_709
.Lhrdbf_708:
	cmpb	$0, (%r11)
	jne	.Lhrdbf_710
	cmpq	%r11, %rbx
	jbe	.Lhrdbf_709
	movb	$41, (%r11)
	addq	$1, %r11
.Lhrdbf_709:
	movb	$0, (%r11)
	popq	%rbx
	ret
	.size	hrdbf_local_ferr, .-hrdbf_local_ferr
	.section	.rodata
.Lhrdbf_C2:
	.string	"memo file path too long"
	.section	.rodata
	.align 8
.Lhrdbf_C3:
	.string	"memo table: the .dbt file next to the table cannot be opened"
	.section	.rodata
.Lhrdbf_C4:
	.string	"OS seek failed on the .dbt"
	.section	.rodata
	.align 8
.Lhrdbf_C5:
	.string	"the .dbt exceeds the 1 GiB limit"
	.align 8
.Lhrdbf_C6:
	.string	"out of memory snapshotting the .dbt"
	.section	.rodata
.Lhrdbf_C7:
	.string	"OS read failed on the .dbt"
	.text
	.p2align 4
	.type	hrdbf_local_load_memo, @function
hrdbf_local_load_memo:
.Lhrdbf_entry_hrdbf_local_load_memo:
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
	jne	.Lhrdbf_716
	jmp	.Lhrdbf_751
	.p2align 4,,10
	.p2align 3
.Lhrdbf_754:
	cmpb	$47, %al
	movzbl	1(%r8,%rdx), %eax
	leaq	1(%rdx), %rcx
	cmove	%r9, %rdi
	testb	%al, %al
	je	.Lhrdbf_752
.Lhrdbf_720:
	cmpq	$4091, %rcx
	je	.Lhrdbf_753
	movq	%rcx, %rdx
.Lhrdbf_716:
	movb	%al, (%rsi,%rdx)
	cmpb	$46, %al
	jne	.Lhrdbf_754
	movzbl	1(%r8,%rdx), %eax
	movq	%rdx, %rdi
	leaq	1(%rdx), %rcx
	testb	%al, %al
	jne	.Lhrdbf_720
.Lhrdbf_752:
	cmpq	$-1, %rdi
	je	.Lhrdbf_755
	leaq	1(%rdi), %r9
	leaq	2(%rdi), %r8
	leaq	3(%rdi), %rax
	leaq	4(%rdi), %rdx
.Lhrdbf_717:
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
.Lhrdbf_722:
	movq	%r8, %rax
	syscall
	movq	%rax, %r12
	cmpq	$-4, %rax
	je	.Lhrdbf_722
	testq	%rax, %rax
	js	.Lhrdbf_756
	movl	$8, %r8d
	xorl	%r14d, %r14d
	movl	$2, %edx
	movq	%r12, %rdi
	movq	%r8, %rax
	movq	%r14, %rsi
	syscall
	movq	%rax, %r13
	testq	%rax, %rax
	js	.Lhrdbf_725
	movq	%r8, %rax
	movq	%r14, %rdx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_725
	testq	%r13, %r13
	je	.Lhrdbf_757
	cmpq	$1073741824, %r13
	jg	.Lhrdbf_758
	movq	%r13, 32984(%rbp)
	xorl	%r9d, %r9d
	movq	%r14, %rdi
	movq	%r13, %rsi
	movl	$34, %r10d
	movl	$9, %eax
	movl	$3, %edx
	movq	$-1, %r8
	syscall
	cmpq	$-4095, %rax
	jnb	.Lhrdbf_759
	movq	%rax, 32976(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.Lhrdbf_729
	movq	32984(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%r13d, %r13d
	testq	%rdx, %rdx
	jne	.Lhrdbf_730
	jmp	.Lhrdbf_731
	.p2align 4,,10
	.p2align 3
.Lhrdbf_761:
	movq	32976(%rbp), %rsi
.Lhrdbf_730:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%r13, %rax
	movq	%r12, %rdi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_732
	testq	%rax, %rax
	jle	.Lhrdbf_760
	addq	%rax, %r8
.Lhrdbf_732:
	movq	32984(%rbp), %rdx
	cmpq	%rdx, %r8
	jb	.Lhrdbf_761
.Lhrdbf_731:
	testl	%ebx, %ebx
	jne	.Lhrdbf_762
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
	syscall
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
.Lhrdbf_757:
	movl	$3, %eax
	movq	%r13, %rsi
	movq	%r13, %rdx
	syscall
	xorl	%eax, %eax
.Lhrdbf_715:
	addq	$4096, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_755:
	leaq	2(%rdx), %r9
	leaq	3(%rdx), %r8
	movq	%rcx, %rdi
	leaq	4(%rdx), %rax
	addq	$5, %rdx
	jmp	.Lhrdbf_717
	.p2align 4,,10
	.p2align 3
.Lhrdbf_759:
	movq	$0, 32976(%rbp)
.Lhrdbf_729:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	$0, 32984(%rbp)
	movq	%rdx, %rsi
	syscall
	movl	$.Lhrdbf_C6, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fset
	movl	$8, %eax
	jmp	.Lhrdbf_715
	.p2align 4,,10
	.p2align 3
.Lhrdbf_725:
	movq	%r13, %rdx
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C4, %esi
	call .Lhrdbf_entry_hrdbf_local_ferr
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
	syscall
	addq	$4096, %rsp
	movl	$7, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbf_753:
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C2, %esi
	call .Lhrdbf_entry_hrdbf_local_fset
	addq	$4096, %rsp
	movl	$4, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbf_760:
	movq	%rax, %rdx
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C7, %esi
	call .Lhrdbf_entry_hrdbf_local_ferr
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%r13, %rdx
	syscall
	addq	$4096, %rsp
	movl	$7, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbf_756:
	movq	%rax, %rdx
	movl	$.Lhrdbf_C3, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ferr
	movl	$7, %eax
	jmp	.Lhrdbf_715
.Lhrdbf_762:
	movq	%r12, 33016(%rbp)
	xorl	%eax, %eax
	movb	$1, 33024(%rbp)
	jmp	.Lhrdbf_715
.Lhrdbf_751:
	movl	$4, %edx
	movl	$3, %eax
	movl	$2, %r8d
	xorl	%edi, %edi
	movl	$1, %r9d
	jmp	.Lhrdbf_717
.Lhrdbf_758:
	movl	$3, %eax
	syscall
	movl	$.Lhrdbf_C5, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fset
	movl	$4, %eax
	jmp	.Lhrdbf_715
	.size	hrdbf_local_load_memo, .-hrdbf_local_load_memo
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
	je	.Lhrdbf_771
	movabs	$4503599627370495, %rax
	andq	40(%rsp), %rax
	movq	%rdi, %rbx
	movq	%rax, 8(%rsp)
	testq	%r9, %r9
	je	.Lhrdbf_1005
	btsq	$52, 8(%rsp)
	movq	8(%rsp), %rax
	movl	$2, %edi
	leal	-1075(%r9), %r15d
	subl	$735, %r9d
	movl	%eax, %ecx
	movl	%r9d, %r10d
	shrq	$32, %rax
.Lhrdbf_769:
	movl	%ecx, 48(%rsp)
	movl	$340, %esi
	xorl	%r8d, %r8d
	movl	%eax, 52(%rsp)
	movl	%edi, 336(%rsp)
	.p2align 4,,10
	.p2align 3
.Lhrdbf_774:
	leal	-1(%rdi), %eax
	leaq	48(%rsp), %rdx
	leaq	52(%rsp,%rax,4), %r11
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_775:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%r11, %rdx
	jne	.Lhrdbf_775
	testq	%rax, %rax
	je	.Lhrdbf_776
	movl	%edi, %edx
	movl	$1, %r8d
	addl	$1, %edi
	movl	%eax, 48(%rsp,%rdx,4)
.Lhrdbf_776:
	subl	$1, %esi
	jne	.Lhrdbf_774
	testb	%r8b, %r8b
	je	.Lhrdbf_778
	movl	%edi, 336(%rsp)
.Lhrdbf_778:
	movl	%r10d, %esi
	testl	%r9d, %r9d
	js	.Lhrdbf_779
	leaq	48(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	movl	336(%rsp), %eax
.Lhrdbf_780:
	xorl	%ebp, %ebp
	jmp	.Lhrdbf_784
	.p2align 4,,10
	.p2align 3
.Lhrdbf_785:
	cmpq	$80, %rbp
	je	.Lhrdbf_1006
	leaq	48(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_divmod_1e9
	movl	%eax, 1264(%rsp,%rbp,4)
	movl	336(%rsp), %eax
	addq	$1, %rbp
.Lhrdbf_784:
	movl	%ebp, %r8d
	cmpl	$1, %eax
	jne	.Lhrdbf_785
	movl	48(%rsp), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_785
	testl	%ebp, %ebp
	jne	.Lhrdbf_1007
	movl	16(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_770
	addl	$2, %eax
	cmpl	%eax, 36(%rsp)
	jnb	.Lhrdbf_1008
.Lhrdbf_771:
	xorl	%eax, %eax
.Lhrdbf_763:
	addq	$2312, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_1005:
	testq	%rax, %rax
	jne	.Lhrdbf_1009
	movl	16(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_770
	addl	$2, %eax
	cmpl	%eax, 36(%rsp)
	jb	.Lhrdbf_771
	movl	$11824, %ecx
	leaq	2(%rdi), %rdx
	movw	%cx, (%rdi)
	movl	16(%rsp), %edi
	leal	-1(%rdi), %ecx
	leaq	3(%rbx,%rcx), %rcx
.Lhrdbf_773:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_773
	jmp	.Lhrdbf_763
.Lhrdbf_770:
	movl	36(%rsp), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_771
	movb	$48, (%rbx)
	movl	$1, %eax
	jmp	.Lhrdbf_763
.Lhrdbf_1009:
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
	jmp	.Lhrdbf_769
.Lhrdbf_779:
	negl	%esi
	leaq	48(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shr_round
	movl	%eax, %r8d
	movl	336(%rsp), %eax
	cmpl	$1, %r8d
	jbe	.Lhrdbf_780
	testl	%eax, %eax
	je	.Lhrdbf_879
	leal	-1(%rax), %edx
	movq	%rdi, %rsi
	leaq	52(%rsp,%rdx,4), %rdi
	movl	$1, %edx
.Lhrdbf_783:
	movl	(%rsi), %ecx
	addq	$4, %rsi
	addq	%rcx, %rdx
	movl	%edx, -4(%rsi)
	shrq	$32, %rdx
	cmpq	%rdi, %rsi
	jne	.Lhrdbf_783
	testq	%rdx, %rdx
	je	.Lhrdbf_780
	leal	1(%rax), %edx
.Lhrdbf_782:
	movl	$1, 48(%rsp,%rax,4)
	movl	%edx, %eax
	movl	%edx, 336(%rsp)
	jmp	.Lhrdbf_780
.Lhrdbf_1006:
	movl	$79, %r8d
.Lhrdbf_788:
	movl	%r8d, %eax
	movl	$1, %ecx
	movl	$3435973837, %r9d
	movl	1264(%rsp,%rax,4), %esi
.Lhrdbf_792:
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
	ja	.Lhrdbf_792
	leaq	1584(%rsp), %r13
	leal	-1(%r12), %ecx
	leaq	1585(%rsp), %rax
	movq	%rcx, %r11
	leal	-1(%r12,%r13), %esi
	addq	%rax, %rcx
	movq	%r13, %rax
	jmp	.Lhrdbf_794
.Lhrdbf_1010:
	movl	%esi, %edx
	subl	%eax, %edx
	movzbl	960(%rsp,%rdx), %edx
.Lhrdbf_794:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_1010
	testl	%r8d, %r8d
	je	.Lhrdbf_795
	leaq	1264(%rsp), %r14
	leal	-1(%r8), %eax
	movl	$3435973837, %r10d
	leaq	(%r14,%rax,4), %rbp
.Lhrdbf_797:
	movl	%r11d, %edi
	movl	0(%rbp), %edx
	addl	$9, %r11d
	movl	%r11d, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_796:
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
	jne	.Lhrdbf_796
	leaq	-4(%rbp), %rax
	cmpq	%r14, %rbp
	je	.Lhrdbf_1011
	movq	%rax, %rbp
	jmp	.Lhrdbf_797
.Lhrdbf_1011:
	leal	(%r8,%r8,8), %eax
	addl	%eax, %r12d
.Lhrdbf_795:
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
.Lhrdbf_799:
	leal	-1(%r8), %eax
	leaq	352(%rsp), %rcx
	leaq	356(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_800:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.Lhrdbf_800
	testq	%rax, %rax
	je	.Lhrdbf_801
	movl	%r8d, %edx
	movl	$1, %r9d
	addl	$1, %r8d
	movl	%eax, 352(%rsp,%rdx,4)
.Lhrdbf_801:
	subl	$1, %edi
	jne	.Lhrdbf_799
	testb	%r9b, %r9b
	je	.Lhrdbf_803
	movl	%r8d, 640(%rsp)
.Lhrdbf_803:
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
	je	.Lhrdbf_804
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
.Lhrdbf_805:
	leal	-1(%r11), %eax
	movq	%rdi, %rcx
	leaq	(%r8,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_806:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rsi, %rcx
	jne	.Lhrdbf_806
	testq	%rax, %rax
	je	.Lhrdbf_807
	movl	%r11d, %edx
	movl	%r9d, %ebp
	addl	$1, %r11d
	movl	%eax, 656(%rsp,%rdx,4)
.Lhrdbf_807:
	subl	$1, %r10d
	jne	.Lhrdbf_805
	testb	%bpl, %bpl
	je	.Lhrdbf_809
	movl	%r11d, 944(%rsp)
.Lhrdbf_809:
	leal	338(%r15), %esi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
.Lhrdbf_810:
	leaq	960(%rsp), %r8
	cmpl	$1, %r12d
	je	.Lhrdbf_847
	leal	1(%r12), %eax
	leaq	960(%rsp), %r8
	movq	%rbx, 24(%rsp)
	movl	$2, %r14d
	movl	%eax, 32(%rsp)
	leaq	1585(%rsp), %rbp
	movl	$1, %r15d
	movq	%r8, %rbx
.Lhrdbf_843:
	movl	%r15d, 4(%rsp)
	movq	%r13, %rdx
	xorl	%esi, %esi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_817:
	movzbl	(%rdx), %eax
	leaq	(%rsi,%rsi,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rsi
	cmpq	%rdx, %rbp
	jne	.Lhrdbf_817
	cmpb	$53, 0(%rbp)
	ja	.Lhrdbf_818
	je	.Lhrdbf_1012
.Lhrdbf_819:
	movl	32(%rsp), %r10d
	movq	%r10, %rcx
	subq	%r14, %rcx
	cmpq	$9, %rsi
	ja	.Lhrdbf_1013
.Lhrdbf_821:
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
	je	.Lhrdbf_825
	.p2align 4,,10
	.p2align 3
.Lhrdbf_824:
	leal	-1(%rdi), %eax
	movq	%rbx, %rcx
	leaq	964(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_826:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.Lhrdbf_826
	testq	%rax, %rax
	je	.Lhrdbf_827
	movl	%edi, %edx
	movl	$1, %r11d
	addl	$1, %edi
	movl	%eax, 960(%rsp,%rdx,4)
.Lhrdbf_827:
	addl	$1, %r9d
	cmpl	%r10d, %r9d
	jne	.Lhrdbf_824
	testb	%r11b, %r11b
	je	.Lhrdbf_825
	movl	%edi, 1248(%rsp)
.Lhrdbf_825:
	movl	%r10d, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	movl	1248(%rsp), %esi
	cmpl	944(%rsp), %esi
	je	.Lhrdbf_830
	jnb	.Lhrdbf_831
	cmpl	640(%rsp), %esi
	jne	.Lhrdbf_832
	movl	$-1, %ecx
	leal	-1(%rsi), %eax
	jmp	.Lhrdbf_839
	.p2align 4,,10
	.p2align 3
.Lhrdbf_842:
	movl	%eax, %edx
	subl	$1, %eax
	movl	352(%rsp,%rdx,4), %edi
	cmpl	%edi, 960(%rsp,%rdx,4)
	jne	.Lhrdbf_1014
.Lhrdbf_839:
	cmpl	$-1, %eax
	jne	.Lhrdbf_842
.Lhrdbf_838:
	testb	$1, 8(%rsp)
	je	.Lhrdbf_994
.Lhrdbf_832:
	movl	%r14d, %eax
	addq	$1, %r15
	addq	$1, %r14
	addq	$1, %rbp
	cmpl	$17, %eax
	ja	.Lhrdbf_995
	cmpl	%r12d, %eax
	jb	.Lhrdbf_843
.Lhrdbf_995:
	movq	%rbx, %r8
	movq	24(%rsp), %rbx
.Lhrdbf_847:
	movl	$17, %eax
	cmpl	%eax, %r12d
	cmovbe	%r12d, %eax
	movl	%eax, 4(%rsp)
.Lhrdbf_845:
	movl	4(%rsp), %edi
	xorl	%edx, %edx
	xorl	%esi, %esi
.Lhrdbf_848:
	movzbl	0(%r13,%rdx), %eax
	leaq	(%rsi,%rsi,4), %rcx
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rcx,2), %rsi
	cmpl	%edx, %edi
	ja	.Lhrdbf_848
	movl	4(%rsp), %eax
	cmpl	%r12d, %eax
	jnb	.Lhrdbf_849
	cmpb	$53, 1584(%rsp,%rax)
	ja	.Lhrdbf_850
	jne	.Lhrdbf_849
	testb	$1, %sil
	jne	.Lhrdbf_850
	movl	4(%rsp), %eax
	addl	$1, %eax
	cmpl	%r12d, %eax
	jb	.Lhrdbf_851
	jmp	.Lhrdbf_849
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1015:
	addq	$1, %rax
	cmpl	%eax, %r12d
	jbe	.Lhrdbf_849
.Lhrdbf_851:
	cmpb	$48, 0(%r13,%rax)
	je	.Lhrdbf_1015
.Lhrdbf_850:
	addq	$1, %rsi
.Lhrdbf_849:
	movabs	$-3689348814741910323, %r9
	xorl	%ecx, %ecx
.Lhrdbf_852:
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
	ja	.Lhrdbf_852
	cmpl	4(%rsp), %ecx
	jbe	.Lhrdbf_853
	leal	-340(%r12), %eax
	xorl	%ecx, %ecx
	movl	%eax, 20(%rsp)
	testl	%edi, %edi
	je	.Lhrdbf_857
	leal	-1(%rdi), %eax
	movl	%edi, %ecx
	movq	%rax, %rdx
	movzbl	960(%rsp,%rax), %eax
	movl	%edx, %edi
.Lhrdbf_853:
	xorl	%edx, %edx
	jmp	.Lhrdbf_855
.Lhrdbf_1016:
	movl	%edi, %eax
	subl	%edx, %eax
	movzbl	960(%rsp,%rax), %eax
.Lhrdbf_855:
	movb	%al, 0(%r13,%rdx)
	addq	$1, %rdx
	cmpl	%ecx, %edx
	jb	.Lhrdbf_1016
	cmpl	$1, %ecx
	jbe	.Lhrdbf_856
.Lhrdbf_1017:
	leal	-1(%rcx), %edx
	cmpb	$48, 1584(%rsp,%rdx)
	movq	%rdx, %rax
	jne	.Lhrdbf_856
	movl	%eax, %ecx
.Lhrdbf_857:
	cmpl	$1, %ecx
	ja	.Lhrdbf_1017
.Lhrdbf_856:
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
	jle	.Lhrdbf_1018
	movl	%ecx, %esi
	cmpq	%rsi, %rax
	jge	.Lhrdbf_862
	cmpb	$52, 1584(%rsp,%rax)
	movl	%eax, %ecx
	jbe	.Lhrdbf_868
	leal	-1(%rax), %esi
	movq	%rsi, %rax
	addq	%r13, %rsi
	subl	%esi, %eax
	jmp	.Lhrdbf_865
.Lhrdbf_864:
	movb	$48, (%rsi)
	leaq	-1(%rsi), %r10
	cmpq	%rsi, %r13
	je	.Lhrdbf_1019
	movq	%r10, %rsi
.Lhrdbf_865:
	movzbl	(%rsi), %r10d
	leal	(%rax,%rsi), %r11d
	cmpb	$57, %r10b
	je	.Lhrdbf_864
	movl	%r11d, %eax
	addl	$1, %r10d
	movb	%r10b, 1584(%rsp,%rax)
	jmp	.Lhrdbf_868
	.p2align 4,,10
	.p2align 3
.Lhrdbf_830:
	leal	-1(%rsi), %eax
	movl	%eax, %edx
	jmp	.Lhrdbf_835
	.p2align 4,,10
	.p2align 3
.Lhrdbf_837:
	movl	%edx, %ecx
	subl	$1, %edx
	movl	656(%rsp,%rcx,4), %edi
	cmpl	%edi, 960(%rsp,%rcx,4)
	jne	.Lhrdbf_1020
.Lhrdbf_835:
	cmpl	$-1, %edx
	jne	.Lhrdbf_837
	xorl	%ecx, %ecx
	cmpl	%esi, 640(%rsp)
	je	.Lhrdbf_839
	jmp	.Lhrdbf_838
.Lhrdbf_1012:
	testb	$1, %sil
	jne	.Lhrdbf_818
	cmpl	%r14d, %r12d
	jbe	.Lhrdbf_819
	movq	%r14, %rax
	jmp	.Lhrdbf_820
.Lhrdbf_1021:
	addq	$1, %rax
	cmpl	%eax, %r12d
	jbe	.Lhrdbf_819
.Lhrdbf_820:
	cmpb	$48, 0(%r13,%rax)
	je	.Lhrdbf_1021
.Lhrdbf_818:
	addq	$1, %rsi
	jmp	.Lhrdbf_819
.Lhrdbf_1013:
	movq	%rsi, %rdx
	movl	$1, %r9d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_822:
	movabs	$-3689348814741910323, %rax
	movq	%rdx, %rdi
	addl	$1, %r9d
	mulq	%rdx
	shrq	$3, %rdx
	cmpq	$99, %rdi
	ja	.Lhrdbf_822
	cmpl	%r9d, 4(%rsp)
	jnb	.Lhrdbf_821
	movabs	$-3689348814741910323, %rax
	movq	%r10, %rcx
	mulq	%rsi
	subq	%r15, %rcx
	movq	%rdx, %rsi
	shrq	$3, %rsi
	jmp	.Lhrdbf_821
.Lhrdbf_1020:
	jnb	.Lhrdbf_836
	movl	$-1, %ecx
	cmpl	640(%rsp), %esi
	je	.Lhrdbf_839
	jmp	.Lhrdbf_832
.Lhrdbf_1014:
	jnb	.Lhrdbf_841
	cmpl	$1, %ecx
	je	.Lhrdbf_994
.Lhrdbf_841:
	testl	%ecx, %ecx
	jne	.Lhrdbf_832
	jmp	.Lhrdbf_838
.Lhrdbf_831:
	cmpl	640(%rsp), %esi
	jne	.Lhrdbf_1003
	movl	$1, %ecx
	leal	-1(%rsi), %eax
	jmp	.Lhrdbf_839
.Lhrdbf_1003:
	jnb	.Lhrdbf_832
.Lhrdbf_994:
	movq	%rbx, %r8
	movq	24(%rsp), %rbx
	jmp	.Lhrdbf_845
.Lhrdbf_836:
	cmpl	640(%rsp), %esi
	jne	.Lhrdbf_1003
	movl	$1, %ecx
	jmp	.Lhrdbf_839
.Lhrdbf_1022:
	leal	-1(%rcx), %esi
	cmpb	$48, 1584(%rsp,%rsi)
	movq	%rsi, %rax
	jne	.Lhrdbf_1002
	movl	%eax, %ecx
.Lhrdbf_868:
	cmpl	$1, %ecx
	jne	.Lhrdbf_1022
.Lhrdbf_867:
	xorl	%eax, %eax
	movl	$0, %esi
	cmpb	$48, 1584(%rsp)
	movl	$1, %ecx
	cmovne	%r8, %rax
	cmove	%esi, %edx
	jmp	.Lhrdbf_860
	.p2align 4,,10
	.p2align 3
.Lhrdbf_804:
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
.Lhrdbf_812:
	leal	-1(%r11), %eax
	movq	%rdi, %rcx
	leaq	(%r8,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_813:
	movl	(%rcx), %edx
	addq	$4, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rdx, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.Lhrdbf_813
	testq	%rax, %rax
	je	.Lhrdbf_814
	movl	%r11d, %edx
	movl	$1, %r9d
	addl	$1, %r11d
	movl	%eax, 656(%rsp,%rdx,4)
.Lhrdbf_814:
	subl	$1, %r10d
	jne	.Lhrdbf_812
	testb	%r9b, %r9b
	je	.Lhrdbf_816
	movl	%r11d, 944(%rsp)
.Lhrdbf_816:
	movl	%ebp, %esi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	jmp	.Lhrdbf_810
.Lhrdbf_862:
	cmpl	$1, %ecx
	je	.Lhrdbf_867
.Lhrdbf_1002:
	movq	%r8, %rax
.Lhrdbf_860:
	movl	20(%rsp), %r14d
	movl	$1, %r8d
	leal	1(%r14), %esi
	testl	%r14d, %r14d
	movslq	%esi, %rsi
	cmovs	%r8, %rsi
.Lhrdbf_869:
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
	jg	.Lhrdbf_771
	testl	%edx, %edx
	jne	.Lhrdbf_1023
	movq	%rbx, %rsi
	movl	$1, %eax
.Lhrdbf_871:
	movl	20(%rsp), %edi
	testl	%edi, %edi
	js	.Lhrdbf_872
	leal	1(%rdi), %eax
	xorl	%esi, %esi
	movslq	%eax, %r9
.Lhrdbf_874:
	leal	(%rdx,%rsi), %edi
	movl	$48, %r8d
	cmpl	%ecx, %esi
	jnb	.Lhrdbf_873
	movzbl	0(%r13,%rsi), %r8d
.Lhrdbf_873:
	addq	$1, %rsi
	movb	%r8b, (%rbx,%rdi)
	cmpq	%rsi, %r9
	jne	.Lhrdbf_874
	addl	%edx, %eax
.Lhrdbf_875:
	movl	16(%rsp), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_763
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
	jmp	.Lhrdbf_877
.Lhrdbf_897:
	movl	%eax, %edx
.Lhrdbf_877:
	movl	$48, %r8d
	testq	%rsi, %rsi
	js	.Lhrdbf_876
	leal	(%r9,%rdx), %eax
	cmpl	%ecx, %eax
	jnb	.Lhrdbf_876
	movzbl	0(%r13,%rsi), %r8d
.Lhrdbf_876:
	leal	1(%rdx), %eax
	movb	%r8b, (%rbx,%rdx)
	addq	$1, %rsi
	cmpl	%r10d, %eax
	jne	.Lhrdbf_897
	movl	16(%rsp), %eax
	addl	%edi, %eax
	jmp	.Lhrdbf_763
.Lhrdbf_1018:
	jne	.Lhrdbf_859
	cmpb	$52, 1584(%rsp)
	jbe	.Lhrdbf_859
	negl	%esi
	movb	$49, 1584(%rsp)
	movq	%r8, %rax
	movl	$1, %ecx
	movl	%esi, 20(%rsp)
	jmp	.Lhrdbf_860
.Lhrdbf_859:
	xorl	%edx, %edx
	xorl	%eax, %eax
	movl	$1, %esi
	movl	$1, %ecx
	movb	$48, 1584(%rsp)
	movl	$0, 20(%rsp)
	jmp	.Lhrdbf_869
.Lhrdbf_1023:
	movb	$45, (%rbx)
	leaq	1(%rbx), %rsi
	movl	$2, %eax
	jmp	.Lhrdbf_871
.Lhrdbf_1007:
	subl	$1, %r8d
	jmp	.Lhrdbf_788
.Lhrdbf_1008:
	movl	16(%rsp), %edi
	movl	$11824, %edx
	movw	%dx, (%rbx)
	leaq	2(%rbx), %rdx
	leal	-1(%rdi), %ecx
	leaq	3(%rbx,%rcx), %rcx
.Lhrdbf_791:
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.Lhrdbf_791
	jmp	.Lhrdbf_763
.Lhrdbf_872:
	movb	$48, (%rsi)
	jmp	.Lhrdbf_875
.Lhrdbf_879:
	movl	$1, %edx
	jmp	.Lhrdbf_782
.Lhrdbf_1019:
	movb	$49, 1584(%rsp)
	movl	%r9d, 20(%rsp)
	jmp	.Lhrdbf_868
	.size	hrdbf_fmt_harbour.part.0, .-hrdbf_fmt_harbour.part.0
	.p2align 4
	.type	hrdbf_write_number_double.part.0, @function
hrdbf_write_number_double.part.0:
.Lhrdbf_entry_hrdbf_write_number_double.part.0:
	movzbl	13(%rsi), %edx
	movl	$4, %eax
	cmpb	$17, %dl
	ja	.Lhrdbf_1031
	pushq	%rbp
	pushq	%rbx
	movq	%rsi, %rbx
	subq	$408, %rsp
	cmpb	12(%rsi), %dl
	jnb	.Lhrdbf_1024
	movq	%rdi, %rbp
	movl	$400, %esi
	movq	%rsp, %rdi
	call .Lhrdbf_entry_hrdbf_fmt_harbour.part.0
	movl	%eax, %r9d
	movl	$5, %eax
	testl	%r9d, %r9d
	je	.Lhrdbf_1024
	movzwl	14(%rbx), %ecx
	movzbl	12(%rbx), %edx
	movq	%rsp, %r8
	movq	%rbp, %rdi
	movzbl	11(%rbx), %esi
	call .Lhrdbf_entry_hrdbf_local_put_number.isra.0
.Lhrdbf_1024:
	addq	$408, %rsp
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1031:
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
.Lhrdbf_1035:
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
	jbe	.Lhrdbf_1045
	cmpl	$19, %r8d
	jbe	.Lhrdbf_1035
.Lhrdbf_1045:
	leaq	32800(%rdi), %r10
	leaq	32959(%rdi), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1043:
	movb	%cl, 14(%rsp)
	leal	-1(%r8), %r9d
	movq	%r10, %rax
	movb	$0, 15(%rsp)
	jmp	.Lhrdbf_1037
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1039:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_1038
.Lhrdbf_1037:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_1039
	leaq	14(%rsp), %rdx
	cmpq	%rsi, %rax
	jb	.Lhrdbf_1040
	jmp	.Lhrdbf_1038
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1041:
	movb	%cl, (%rax)
	addq	$1, %rax
	leaq	1(%rdx), %rdi
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_1038
	movzbl	1(%rdx), %ecx
	movq	%rdi, %rdx
.Lhrdbf_1040:
	testb	%cl, %cl
	jne	.Lhrdbf_1041
.Lhrdbf_1038:
	movb	$0, (%rax)
	testl	%r9d, %r9d
	je	.Lhrdbf_1034
	leal	-2(%r8), %eax
	movl	%r9d, %r8d
	movzbl	16(%rsp,%rax), %ecx
	jmp	.Lhrdbf_1043
.Lhrdbf_1034:
	addq	$56, %rsp
	ret
	.size	hrdbf_local_ddec, .-hrdbf_local_ddec
	.p2align 4
	.type	hrdbf_local_dname, @function
hrdbf_local_dname:
.Lhrdbf_entry_hrdbf_local_dname:
	xorl	%r8d, %r8d
	movl	$63, %r9d
	leaq	32959(%rdi), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1053:
	movl	%r8d, %eax
	movzbl	(%rsi,%rax), %ecx
	testb	%cl, %cl
	je	.Lhrdbf_1052
	leal	-32(%rcx), %eax
	cmpb	$95, %al
	leaq	32800(%rdi), %rax
	cmovnb	%r9d, %ecx
	jmp	.Lhrdbf_1055
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1057:
	addq	$1, %rax
	cmpq	%rax, %rdx
	jbe	.Lhrdbf_1056
.Lhrdbf_1055:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_1057
	cmpq	%rdx, %rax
	jnb	.Lhrdbf_1056
	movb	%cl, (%rax)
	addq	$1, %rax
.Lhrdbf_1056:
	addl	$1, %r8d
	movb	$0, (%rax)
	cmpl	$11, %r8d
	jne	.Lhrdbf_1053
.Lhrdbf_1052:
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
.Lhrdbf_1062:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_1062
	movq	%rax, %rbx
	testq	%rax, %rax
	js	.Lhrdbf_1119
	movl	$8, %r8d
	xorl	%esi, %esi
	movl	$2, %edx
	movq	%rbx, %rdi
	movq	%r8, %rax
	syscall
	movq	%rax, %r13
	testq	%rax, %rax
	js	.Lhrdbf_1065
	leaq	-2048(%rax), %rax
	cmpq	$67106816, %rax
	ja	.Lhrdbf_1123
	cmpl	$1, %r12d
	movq	%r13, %rax
	sbbq	%rcx, %rcx
	cqto
	andl	$512, %ecx
	addq	$512, %rcx
	idivq	%rcx
	movq	%rdx, %r15
	testq	%rdx, %rdx
	jne	.Lhrdbf_1070
	movq	%r8, %rax
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1071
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
	jb	.Lhrdbf_1072
	movq	$0, 32(%rbp)
.Lhrdbf_1073:
	movq	$0, 48(%rbp)
	jmp	.Lhrdbf_1116
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1123:
	movl	$3, %eax
	movq	%rsi, %rdx
.Lhrdbf_1122:
	syscall
	movl	$1, %r8d
	testq	%rax, %rax
	js	.Lhrdbf_1117
.Lhrdbf_1068:
	movq	32(%rbp), %r10
	movq	$0, 0(%rbp)
	movq	$0, 8(%rbp)
	movq	$0, 16(%rbp)
	movq	$0, 24(%rbp)
	testq	%r10, %r10
	je	.Lhrdbf_1090
	movl	$11, %r9d
	movq	48(%rbp), %rsi
	xorl	%edx, %edx
	movq	%r10, %rdi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1091
	movq	40(%rbp), %rdi
	movq	$0, 32(%rbp)
	movq	$0, 48(%rbp)
	testq	%rdi, %rdi
	je	.Lhrdbf_1061
	movq	56(%rbp), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1119
.Lhrdbf_1118:
	movq	$0, 40(%rbp)
	movq	$0, 56(%rbp)
.Lhrdbf_1061:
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
.Lhrdbf_1091:
	movq	40(%rbp), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1119
	movq	56(%rbp), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1119
	movq	$0, 40(%rbp)
	movq	$0, 56(%rbp)
.Lhrdbf_1119:
	movl	$7, %r8d
	jmp	.Lhrdbf_1061
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1065:
	movl	$3, %eax
	movq	%rsi, %rdx
	syscall
	movl	$7, %r8d
	jmp	.Lhrdbf_1068
.Lhrdbf_1071:
	movl	$3, %eax
	syscall
	movl	$7, %r8d
	jmp	.Lhrdbf_1068
.Lhrdbf_1077:
	movl	$3, %eax
	movq	%r9, %rsi
	movq	%r9, %rdx
	syscall
.Lhrdbf_1117:
	movl	$7, %r8d
	jmp	.Lhrdbf_1068
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1090:
	movq	40(%rbp), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1061
	movq	56(%rbp), %rsi
	movl	$11, %eax
	movq	%r10, %rdx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_1118
	jmp	.Lhrdbf_1119
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1070:
	movl	$3, %eax
	movq	%rsi, %rdx
	jmp	.Lhrdbf_1122
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1072:
	movq	%rax, 32(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.Lhrdbf_1073
	movq	48(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	movq	%rbx, %rdi
	testq	%rdx, %rdx
	jne	.Lhrdbf_1074
	jmp	.Lhrdbf_1075
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1124:
	movq	32(%rbp), %rsi
.Lhrdbf_1074:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_1076
	testq	%rax, %rax
	jle	.Lhrdbf_1077
	addq	%rax, %r8
.Lhrdbf_1076:
	movq	48(%rbp), %rdx
	cmpq	%r8, %rdx
	ja	.Lhrdbf_1124
	movq	%rdi, %rbx
.Lhrdbf_1075:
	leaq	31(%rsp), %rsi
	xorl	%r8d, %r8d
	movl	$1, %edx
	movq	%rbx, %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1078:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_1078
	movq	%rdi, %rbx
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.Lhrdbf_1079
	cmpl	$1, %r12d
	movl	16(%r14), %esi
	movq	48(%rbp), %rax
	sbbq	%rcx, %rcx
	andl	$512, %ecx
	leaq	0(,%rsi,8), %r15
	addq	$512, %rcx
	cmpq	$8388608, %rsi
	ja	.Lhrdbf_1081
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
	jb	.Lhrdbf_1082
	movq	$0, 40(%rbp)
.Lhrdbf_1083:
	movq	$0, 56(%rbp)
.Lhrdbf_1116:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
	syscall
	movl	$8, %r8d
	testq	%rax, %rax
	jns	.Lhrdbf_1068
	jmp	.Lhrdbf_1117
.Lhrdbf_1081:
	movl	$3, %eax
	movq	%r13, %rsi
	movq	%r13, %rdx
	syscall
	movl	$4, %r8d
	testq	%rax, %rax
	jns	.Lhrdbf_1068
	jmp	.Lhrdbf_1117
.Lhrdbf_1079:
	movl	$3, %eax
	movq	%r8, %rsi
	movq	%r8, %rdx
	syscall
	movl	$7, %r8d
	jmp	.Lhrdbf_1068
.Lhrdbf_1082:
	movq	%rax, 40(%rbp)
	testq	%rax, %rax
	je	.Lhrdbf_1083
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
	je	.Lhrdbf_1087
	cmpl	$5, %r8d
	jne	.Lhrdbf_1122
	syscall
	movl	$3, %r8d
	testq	%rax, %rax
	jns	.Lhrdbf_1068
	jmp	.Lhrdbf_1117
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1087:
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_1061
	jmp	.Lhrdbf_1117
	.size	hrntx_file_open.part.0, .-hrntx_file_open.part.0
	.section	.rodata
.Lhrdbf_C8:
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
	movzbl	.Lhrdbf_C8(%rax), %ecx
	leaq	32800(%rdi), %rax
	addq	$32959, %rdi
	movq	%rax, %rdx
	movb	%cl, 14(%rsp)
	jmp	.Lhrdbf_1126
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1128:
	addq	$1, %rdx
	cmpq	%rdi, %rdx
	jnb	.Lhrdbf_1127
.Lhrdbf_1126:
	cmpb	$0, (%rdx)
	jne	.Lhrdbf_1128
	leaq	14(%rsp), %r8
	cmpq	%rdi, %rdx
	jb	.Lhrdbf_1129
	jmp	.Lhrdbf_1127
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1131:
	movb	%cl, (%rdx)
	addq	$1, %rdx
	leaq	1(%r8), %r9
	cmpq	%rdi, %rdx
	jnb	.Lhrdbf_1127
	movzbl	1(%r8), %ecx
	movq	%r9, %r8
.Lhrdbf_1129:
	testb	%cl, %cl
	jne	.Lhrdbf_1131
.Lhrdbf_1127:
	andl	$15, %esi
	movb	$0, (%rdx)
	movzbl	.Lhrdbf_C8(%rsi), %edx
	movb	%dl, 14(%rsp)
	jmp	.Lhrdbf_1133
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1135:
	addq	$1, %rax
	cmpq	%rdi, %rax
	jnb	.Lhrdbf_1134
.Lhrdbf_1133:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_1135
	leaq	14(%rsp), %rdx
	cmpq	%rdi, %rax
	jb	.Lhrdbf_1136
	jmp	.Lhrdbf_1134
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1137:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rdi, %rax
	jnb	.Lhrdbf_1134
.Lhrdbf_1136:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.Lhrdbf_1137
.Lhrdbf_1134:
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
.Lhrdbf_entry_hrdbf_top:
	endbr64
	cmpb	$0, 40(%rdi)
	movl	$6, %eax
	je	.Lhrdbf_1146
	movl	16(%rdi), %eax
	movq	$1, 24(%rdi)
	testl	%eax, %eax
	sete	%al
	movb	%al, 39(%rdi)
	movb	%al, 38(%rdi)
	xorl	%eax, %eax
.Lhrdbf_1146:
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
	je	.Lhrdbf_1149
	xorl	%r8d, %r8d
	testq	%rsi, %rsi
	je	.Lhrdbf_1149
	movb	$0, 38(%rdi)
	movq	24(%rdi), %rdx
	jle	.Lhrdbf_1151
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
.Lhrdbf_1153:
	movl	$1, %edx
	testl	%edi, %edi
	jne	.Lhrdbf_1163
	movb	%dl, 39(%rax)
	xorl	%r8d, %r8d
.Lhrdbf_1149:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1151:
	movq	%rsi, %rcx
	negq	%rcx
	cmpq	%rcx, %rdx
	ja	.Lhrdbf_1154
	xorl	%edx, %edx
	movq	$1, 24(%rdi)
	xorl	%r8d, %r8d
	movb	$1, 38(%rdi)
	movb	%dl, 39(%rax)
	jmp	.Lhrdbf_1149
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1163:
	cmpq	%rdi, 24(%rax)
	seta	%dl
	xorl	%r8d, %r8d
	movb	%dl, 39(%rax)
	jmp	.Lhrdbf_1149
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1154:
	addq	%rsi, %rdx
	movq	%rdx, 24(%rdi)
	movl	16(%rdi), %edi
	jmp	.Lhrdbf_1153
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
	movq	$0, 32(%rdx)
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_1262
	testl	%esi, %esi
	je	.Lhrdbf_1263
	movq	%rdx, %rcx
	movzwl	36(%rdi), %edx
	movq	%rdi, %rax
	cmpl	%esi, %edx
	jb	.Lhrdbf_1263
	subl	$1, %esi
	salq	$4, %rsi
	addq	%rdi, %rsi
	movzbl	75(%rsi), %edi
	movb	%dil, (%rcx)
	movzbl	76(%rsi), %r10d
	movb	%r10b, 1(%rcx)
	movzbl	77(%rsi), %r8d
	movb	%r8b, 2(%rcx)
	movq	24(%rax), %rdx
	movl	16(%rax), %r9d
	cmpq	%r9, %rdx
	ja	.Lhrdbf_1263
	movzwl	34(%rax), %r9d
	subq	$1, %rdx
	movzwl	78(%rsi), %esi
	imulq	%r9, %rdx
	movzwl	32(%rax), %r9d
	addq	%r9, %rsi
	addq	%rsi, %rdx
	addq	(%rax), %rdx
	cmpb	$67, %dil
	je	.Lhrdbf_1266
	cmpb	$78, %dil
	je	.Lhrdbf_1267
	movzbl	(%rdx), %esi
	cmpb	$77, %dil
	je	.Lhrdbf_1268
	cmpb	$68, %dil
	je	.Lhrdbf_1269
	movl	%esi, %eax
	andl	$-33, %eax
	cmpb	$84, %al
	je	.Lhrdbf_1197
	cmpb	$89, %al
	je	.Lhrdbf_1197
	movl	%esi, %eax
	andl	$-9, %eax
	cmpb	$102, %al
	je	.Lhrdbf_1263
	subl	$32, %esi
	movl	$5, %r8d
	cmpb	$46, %sil
	ja	.Lhrdbf_1262
	movabs	$-70645769568258, %rax
	btq	%rsi, %rax
	jc	.Lhrdbf_1262
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1263:
	xorl	%r8d, %r8d
.Lhrdbf_1262:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1197:
	movb	$1, 28(%rcx)
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1262
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1266:
	movq	%rdx, 8(%rcx)
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1262
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1267:
	movzbl	%r10b, %esi
	testl	%esi, %esi
	je	.Lhrdbf_1263
	movq	%rdx, %rdi
	xorl	%eax, %eax
	jmp	.Lhrdbf_1169
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1170:
	addl	$1, %eax
	addq	$1, %rdi
	cmpl	%eax, %esi
	je	.Lhrdbf_1263
.Lhrdbf_1169:
	movzbl	(%rdi), %r9d
	cmpb	$32, %r9b
	je	.Lhrdbf_1170
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	jmp	.Lhrdbf_1172
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1203:
	movl	%edi, %esi
.Lhrdbf_1172:
	cmpl	%eax, %esi
	jbe	.Lhrdbf_1171
	leal	-1(%rsi), %r10d
	cmpb	$32, (%rdx,%r10)
	movq	%r10, %rdi
	je	.Lhrdbf_1203
	leal	-43(%r9), %r10d
	andl	$253, %r10d
	je	.Lhrdbf_1200
	movabs	$9223372036854775807, %rbx
	xorl	%ebp, %ebp
.Lhrdbf_1201:
	movl	%eax, %esi
	subl	%eax, %edi
	xorl	%r12d, %r12d
	xorl	%r10d, %r10d
	leaq	1(%rdx,%rsi), %rax
	leaq	(%rdx,%rsi), %r9
	xorl	%r11d, %r11d
	xorl	%edx, %edx
	movabs	$-3689348814741910323, %r13
	addq	%rax, %rdi
	jmp	.Lhrdbf_1177
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1271:
	testl	%r11d, %r11d
	jne	.Lhrdbf_1225
	movl	$1, %r11d
.Lhrdbf_1175:
	addq	$1, %r9
	cmpq	%r9, %rdi
	je	.Lhrdbf_1270
.Lhrdbf_1177:
	movzbl	(%r9), %eax
	movq	%rax, %rsi
	cmpb	$46, %al
	je	.Lhrdbf_1271
.Lhrdbf_1225:
	subl	$48, %eax
	cmpl	$9, %eax
	ja	.Lhrdbf_1211
	movl	%eax, %r14d
	movq	%rbx, %rdx
	subq	%r14, %rdx
	movq	%rdx, %rax
	mulq	%r13
	shrq	$3, %rdx
	cmpq	%r10, %rdx
	jb	.Lhrdbf_1214
	leaq	(%r10,%r10,4), %rax
	movl	$1, %edx
	leaq	-48(%rsi,%rax,2), %r10
	testl	%r11d, %r11d
	je	.Lhrdbf_1175
	addl	$1, %r12d
	movl	%r11d, %edx
	jmp	.Lhrdbf_1175
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1268:
	xorl	%r8d, %r8d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1184:
	movzbl	(%rdx,%r8), %esi
	movl	%r8d, %edi
	cmpb	$32, %sil
	jne	.Lhrdbf_1272
	addq	$1, %r8
	cmpq	$10, %r8
	jne	.Lhrdbf_1184
	jmp	.Lhrdbf_1263
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1269:
	leaq	8(%rdx), %rsi
	movq	%rdx, %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1194:
	cmpb	$32, (%rax)
	jne	.Lhrdbf_1218
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.Lhrdbf_1194
	jmp	.Lhrdbf_1263
.Lhrdbf_1171:
	je	.Lhrdbf_1166
	movabs	$9223372036854775807, %rbx
	movl	%eax, %edi
	xorl	%ebp, %ebp
	movzbl	(%rdx,%rdi), %r9d
	leal	-43(%r9), %edi
	andl	$253, %edi
	jne	.Lhrdbf_1174
.Lhrdbf_1200:
	movabs	$-9223372036854775808, %rbx
	xorl	%ebp, %ebp
	addl	$1, %eax
	movabs	$9223372036854775807, %rdi
	cmpb	$45, %r9b
	cmovne	%rdi, %rbx
	sete	%bpl
.Lhrdbf_1174:
	cmpl	%eax, %esi
	jbe	.Lhrdbf_1211
	leal	-1(%rsi), %edi
	jmp	.Lhrdbf_1201
.Lhrdbf_1218:
	xorl	%edi, %edi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1193:
	movzbl	(%rdx), %eax
	leal	-48(%rax), %r8d
	cmpb	$9, %r8b
	ja	.Lhrdbf_1219
	leal	(%rdi,%rdi,4), %edi
	addq	$1, %rdx
	leal	-48(%rax,%rdi,2), %edi
	cmpq	%rsi, %rdx
	jne	.Lhrdbf_1193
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
	jbe	.Lhrdbf_1262
	cmpl	$11, %edx
	ja	.Lhrdbf_1262
	testl	%r9d, %r9d
	je	.Lhrdbf_1262
	movzbl	hrdbf_local_days.1(%rdx), %r10d
	cmpl	$2, %eax
	je	.Lhrdbf_1273
.Lhrdbf_1195:
	movl	$5, %r8d
	cmpl	%r10d, %r9d
	ja	.Lhrdbf_1262
	movl	%edi, 24(%rcx)
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1262
.Lhrdbf_1272:
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1188
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1274:
	subl	$48, %esi
	leaq	(%r8,%r8,4), %r8
	addl	$1, %edi
	movslq	%esi, %rsi
	leaq	(%rsi,%r8,2), %r8
	cmpl	$10, %edi
	je	.Lhrdbf_1187
	movl	%edi, %esi
	movzbl	(%rdx,%rsi), %esi
.Lhrdbf_1188:
	leal	-48(%rsi), %r9d
	cmpb	$9, %r9b
	jbe	.Lhrdbf_1274
.Lhrdbf_1219:
	movl	$5, %r8d
	jmp	.Lhrdbf_1262
.Lhrdbf_1270:
	testl	%edx, %edx
	je	.Lhrdbf_1211
	movzbl	%r8b, %esi
	movl	$5, %r8d
	cmpl	%r12d, %esi
	jb	.Lhrdbf_1164
	leal	1(%r12), %eax
	jbe	.Lhrdbf_1178
	movabs	$922337203685477580, %rdi
	cmpq	%rdi, %r10
	jbe	.Lhrdbf_1179
	jmp	.Lhrdbf_1214
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1180:
	cmpq	%rdi, %r10
	ja	.Lhrdbf_1214
.Lhrdbf_1179:
	leaq	(%r10,%r10,4), %r10
	movl	%eax, %edx
	addl	$1, %eax
	addq	%r10, %r10
	cmpl	%edx, %esi
	jne	.Lhrdbf_1180
	testl	%ebp, %ebp
	jne	.Lhrdbf_1199
.Lhrdbf_1182:
	movq	%r10, %rax
.Lhrdbf_1183:
	movq	%rax, 16(%rcx)
	xorl	%r8d, %r8d
.Lhrdbf_1164:
	popq	%rbx
	movl	%r8d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbf_1214:
	movl	$4, %r8d
	jmp	.Lhrdbf_1164
.Lhrdbf_1187:
	testq	%r8, %r8
	je	.Lhrdbf_1263
	movq	56(%rax), %rdx
	movq	%rdx, %rsi
	shrq	$9, %rsi
	cmpq	%rsi, %r8
	ja	.Lhrdbf_1263
	salq	$9, %r8
	cmpq	%r8, %rdx
	jbe	.Lhrdbf_1263
	movq	48(%rax), %rsi
	movq	%r8, %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1189:
	cmpb	$26, (%rsi,%rax)
	je	.Lhrdbf_1275
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_1189
.Lhrdbf_1190:
	addq	%r8, %rsi
	subq	%r8, %rdx
	xorl	%r8d, %r8d
	movq	%rsi, 8(%rcx)
	movq	%rdx, 32(%rcx)
	jmp	.Lhrdbf_1262
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1166:
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1164
.Lhrdbf_1211:
	movl	$5, %r8d
	jmp	.Lhrdbf_1164
.Lhrdbf_1273:
	movl	$3518437209, %eax
	imulq	%rax, %rsi
	shrq	$45, %rsi
	testb	$3, %sil
	jne	.Lhrdbf_1195
	movl	$100, %r8d
	movl	%esi, %eax
	xorl	%edx, %edx
	divl	%r8d
	testl	%edx, %edx
	jne	.Lhrdbf_1196
	movl	$400, %r8d
	movl	%esi, %eax
	xorl	%edx, %edx
	divl	%r8d
	testl	%edx, %edx
	jne	.Lhrdbf_1195
.Lhrdbf_1196:
	addl	$1, %r10d
	jmp	.Lhrdbf_1195
.Lhrdbf_1275:
	movq	%rax, %rdx
	jmp	.Lhrdbf_1190
.Lhrdbf_1178:
	testl	%ebp, %ebp
	je	.Lhrdbf_1182
	movl	$1, %edx
	movq	%r10, %rax
	salq	$63, %rdx
	cmpq	%rdx, %r10
	je	.Lhrdbf_1183
.Lhrdbf_1199:
	movq	%r10, %rax
	negq	%rax
	jmp	.Lhrdbf_1183
	.size	hrdbf_get, .-hrdbf_get
	.p2align 4
	.globl	hrdbf_deleted
	.type	hrdbf_deleted, @function
hrdbf_deleted:
.Lhrdbf_entry_hrdbf_deleted:
	endbr64
	cmpb	$0, 40(%rdi)
	movl	$6, %eax
	je	.Lhrdbf_1276
	movq	24(%rdi), %rax
	movl	16(%rdi), %ecx
	xorl	%edx, %edx
	cmpq	%rcx, %rax
	ja	.Lhrdbf_1278
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	(%rdi), %rax
	cmpb	$42, (%rax,%rdx)
	sete	%dl
.Lhrdbf_1278:
	movb	%dl, (%rsi)
	xorl	%eax, %eax
.Lhrdbf_1276:
	ret
	.size	hrdbf_deleted, .-hrdbf_deleted
	.section	.rodata
	.align 8
.Lhrdbf_C9:
	.string	"' numeric content overflows int64"
	.align 8
.Lhrdbf_C10:
	.string	"' content is not valid for its type"
	.align 8
.Lhrdbf_C11:
	.string	"file has fewer than the 33 header bytes"
	.section	.rodata
.Lhrdbf_C12:
	.string	"version byte 0x"
	.section	.rodata
	.align 8
.Lhrdbf_C13:
	.string	" is not 0x03 (dBASE III table without memo; 0x83/0xF5 carry a memo file)"
	.section	.rodata
.Lhrdbf_C14:
	.string	"implausible header length "
.Lhrdbf_C15:
	.string	" or record length "
.Lhrdbf_C16:
	.string	" for file size "
.Lhrdbf_C17:
	.string	"field descriptor "
	.section	.rodata
	.align 8
.Lhrdbf_C18:
	.string	" truncated before end of header"
	.align 8
.Lhrdbf_C19:
	.string	"more than 2046 field descriptors"
	.section	.rodata
.Lhrdbf_C20:
	.string	" has an empty name"
.Lhrdbf_C21:
	.string	"field '"
.Lhrdbf_C22:
	.string	"' has zero width"
.Lhrdbf_C23:
	.string	"C field '"
.Lhrdbf_C24:
	.string	"' declares decimals"
.Lhrdbf_C25:
	.string	"N field '"
.Lhrdbf_C26:
	.string	"' width "
.Lhrdbf_C27:
	.string	" / decimals "
.Lhrdbf_C28:
	.string	" outside supported range"
.Lhrdbf_C29:
	.string	"L field '"
	.section	.rodata
	.align 8
.Lhrdbf_C30:
	.string	"' width must be 1 with no decimals"
	.section	.rodata
.Lhrdbf_C31:
	.string	"D field '"
	.section	.rodata
	.align 8
.Lhrdbf_C32:
	.string	"' width must be 8 with no decimals"
	.section	.rodata
.Lhrdbf_C33:
	.string	"M field '"
	.section	.rodata
	.align 8
.Lhrdbf_C34:
	.string	"' width must be 10 with no decimals"
	.section	.rodata
.Lhrdbf_C35:
	.string	"' has unsupported type '"
.Lhrdbf_C36:
	.string	"' (only C/N/D/L, no memo)"
	.section	.rodata
	.align 8
.Lhrdbf_C37:
	.string	"field widths exceed the 65535 record limit"
	.align 8
.Lhrdbf_C38:
	.string	"field descriptors not terminated by 0x0D"
	.section	.rodata
.Lhrdbf_C39:
	.string	"table declares no fields"
	.section	.rodata
	.align 8
.Lhrdbf_C40:
	.string	"field widths plus delete flag sum to "
	.section	.rodata
.Lhrdbf_C41:
	.string	" but header record length is "
	.section	.rodata
	.align 8
.Lhrdbf_C42:
	.string	"nonzero byte between field descriptors and header end"
	.section	.rodata
.Lhrdbf_C43:
	.string	"header record count "
.Lhrdbf_C44:
	.string	" exceeds the "
.Lhrdbf_C45:
	.string	" records physically present"
	.section	.rodata
	.align 8
.Lhrdbf_C46:
	.string	"unexpected trailing bytes after the last record (no 0x1A terminator)"
	.section	.rodata
.Lhrdbf_C47:
	.string	"record "
.Lhrdbf_C48:
	.string	" has delete flag 0x"
.Lhrdbf_C49:
	.string	" (expected space or '*')"
.Lhrdbf_C50:
	.string	" field '"
	.section	.rodata
	.align 8
.Lhrdbf_C51:
	.string	" (logical byte must be T/F/Y/N/?/space)"
	.section	.rodata
.Lhrdbf_C52:
	.string	" inside a deleted record"
.Lhrdbf_C53:
	.string	"duplicate field name '"
.Lhrdbf_C54:
	.string	"'"
	.text
	.p2align 4
	.globl	hrdbf_open_memo
	.type	hrdbf_open_memo, @function
hrdbf_open_memo:
.Lhrdbf_entry_hrdbf_open_memo:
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
	jbe	.Lhrdbf_1369
	movzbl	(%rsi), %eax
	movq	%rsi, %rbx
	movq	%rdx, %r12
	movq	%rcx, %r13
	cmpb	$3, %al
	je	.Lhrdbf_1284
	testq	%rcx, %rcx
	je	.Lhrdbf_1330
	cmpb	$-125, %al
	jne	.Lhrdbf_1330
.Lhrdbf_1284:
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
	jbe	.Lhrdbf_1286
	movzwl	%r14w, %eax
	movq	%rax, 16(%rsp)
	cmpq	%r12, %rax
	ja	.Lhrdbf_1286
	testl	%edi, %edi
	je	.Lhrdbf_1286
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
.Lhrdbf_1311:
	cmpb	$13, (%r9)
	je	.Lhrdbf_1370
	cmpq	32(%rsp), %r12
	je	.Lhrdbf_1371
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	cmpw	$2046, %ax
	je	.Lhrdbf_1372
	leal	1(%rax), %ecx
	movzwl	%ax, %r8d
	movzwl	%ax, %r15d
	xorl	%eax, %eax
	movw	%cx, hrdbf_open_tmp+36(%rip)
	salq	$4, %r8
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1294:
	movzbl	(%r9,%rax), %edx
	movb	%dl, hrdbf_open_tmp+64(%r8,%rax)
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_1294
	movq	%r15, %rax
	salq	$4, %rax
	movzbl	hrdbf_open_tmp+64(%rax), %r11d
	testb	%r11b, %r11b
	je	.Lhrdbf_1295
	movzwl	%cx, %eax
	cmpw	$1, %cx
	jbe	.Lhrdbf_1296
	leal	-1(%rax), %r10d
	leaq	hrdbf_open_tmp+65(%r8), %r14
	xorl	%esi, %esi
	salq	$4, %r10
	leaq	hrdbf_open_tmp+75(%r8), %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1297:
	movq	%r14, %rax
	movl	%r11d, %edx
	jmp	.Lhrdbf_1300
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1374:
	movzbl	(%rax), %edx
	addq	$1, %rax
.Lhrdbf_1300:
	movq	%rax, %rcx
	subq	%r8, %rcx
	cmpb	%dl, -1(%rcx,%rsi)
	jne	.Lhrdbf_1373
	cmpq	%rdi, %rax
	jne	.Lhrdbf_1374
	movl	$.Lhrdbf_C53, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C54, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1281
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1286:
	movl	$.Lhrdbf_C14, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movzwl	hrdbf_open_tmp+32(%rip), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C15, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzwl	hrdbf_open_tmp+34(%rip), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C16, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movq	%r12, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$1, %eax
.Lhrdbf_1281:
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
.Lhrdbf_1373:
	addq	$16, %rsi
	cmpq	%r10, %rsi
	jne	.Lhrdbf_1297
.Lhrdbf_1296:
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
	je	.Lhrdbf_1375
	cmpb	$67, %cl
	je	.Lhrdbf_1376
	cmpb	$78, %cl
	je	.Lhrdbf_1377
	cmpb	$76, %cl
	je	.Lhrdbf_1378
	cmpb	$68, %cl
	je	.Lhrdbf_1379
	cmpb	$77, %cl
	jne	.Lhrdbf_1308
	testq	%r13, %r13
	je	.Lhrdbf_1308
	cmpw	$10, 12(%rdx)
	je	.Lhrdbf_1303
	movl	$.Lhrdbf_C33, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C34, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1281
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1369:
	movl	$.Lhrdbf_C11, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1281
.Lhrdbf_1330:
	movl	$.Lhrdbf_C12, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movzbl	(%rbx), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dhex
	movl	$.Lhrdbf_C13, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$2, %eax
	jmp	.Lhrdbf_1281
.Lhrdbf_1376:
	testb	%sil, %sil
	jne	.Lhrdbf_1380
.Lhrdbf_1303:
	addl	%eax, %ebx
	cmpl	$65535, %ebx
	ja	.Lhrdbf_1381
	addq	$32, %r12
	addq	$32, %r9
	cmpq	%r12, 16(%rsp)
	ja	.Lhrdbf_1311
	movl	$.Lhrdbf_C38, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1281
.Lhrdbf_1379:
	cmpw	$8, 12(%rdx)
	je	.Lhrdbf_1303
	movl	$.Lhrdbf_C31, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C32, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1281
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1377:
	cmpb	%sil, %al
	jbe	.Lhrdbf_1331
	cmpb	$17, %sil
	jbe	.Lhrdbf_1303
.Lhrdbf_1331:
	movl	$.Lhrdbf_C25, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C26, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movq	%r15, %rax
	movq	%rbp, %rdi
	salq	$4, %rax
	movzbl	hrdbf_open_tmp+76(%rax), %esi
	leaq	hrdbf_open_tmp+64(%rax), %r11
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C27, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzbl	13(%r11), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C28, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$4, %eax
	jmp	.Lhrdbf_1281
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1378:
	cmpw	$1, 12(%rdx)
	je	.Lhrdbf_1303
	movl	$.Lhrdbf_C29, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C30, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1281
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1295:
	movl	$.Lhrdbf_C17, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movzwl	hrdbf_open_tmp+36(%rip), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C20, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1281
.Lhrdbf_1371:
	movl	$.Lhrdbf_C17, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	movq	%rbp, %rdi
	leaq	1(%rax), %rsi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C18, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1281
.Lhrdbf_1372:
	movl	$.Lhrdbf_C19, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$4, %eax
	jmp	.Lhrdbf_1281
.Lhrdbf_1370:
	movzwl	hrdbf_open_tmp+36(%rip), %r10d
	movl	%ebx, %ecx
	movq	%r12, %rax
	movzwl	46(%rsp), %r14d
	movq	48(%rsp), %rbx
	movq	56(%rsp), %r12
	testw	%r10w, %r10w
	je	.Lhrdbf_1382
	addq	$1, %rax
	cmpl	%ecx, 24(%rsp)
	je	.Lhrdbf_1313
	jmp	.Lhrdbf_1383
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1314:
	addq	$1, %rax
	cmpb	$0, -1(%rbx,%rax)
	jne	.Lhrdbf_1384
.Lhrdbf_1313:
	cmpq	%rax, 16(%rsp)
	ja	.Lhrdbf_1314
	movl	%ecx, %r11d
	movq	%r12, %rax
	xorl	%edx, %edx
	subq	16(%rsp), %rax
	divq	%r11
	movl	40(%rsp), %r9d
	cmpq	%rax, %r9
	ja	.Lhrdbf_1385
	movq	%r9, %rax
	imulq	%r11, %rax
	addq	16(%rsp), %rax
	cmpq	%rax, %r12
	je	.Lhrdbf_1316
	movq	%r12, %rdx
	subq	%rax, %rdx
	cmpq	$1, %rdx
	jne	.Lhrdbf_1317
	cmpb	$26, (%rbx,%rax)
	je	.Lhrdbf_1316
.Lhrdbf_1317:
	movl	$.Lhrdbf_C46, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1281
.Lhrdbf_1375:
	movl	$.Lhrdbf_C21, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C22, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1281
.Lhrdbf_1308:
	movl	$.Lhrdbf_C21, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	%rbp, %rdi
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C35, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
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
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$.Lhrdbf_C36, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$3, %eax
	jmp	.Lhrdbf_1281
.Lhrdbf_1381:
	movl	$.Lhrdbf_C37, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$4, %eax
	jmp	.Lhrdbf_1281
.Lhrdbf_1380:
	movl	$.Lhrdbf_C23, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%r8), %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C24, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$3, %eax
	jmp	.Lhrdbf_1281
.Lhrdbf_1383:
	movl	$.Lhrdbf_C40, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	%ecx, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C41, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzwl	hrdbf_open_tmp+34(%rip), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$1, %eax
	jmp	.Lhrdbf_1281
.Lhrdbf_1382:
	movl	$.Lhrdbf_C39, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1281
.Lhrdbf_1384:
	movl	$.Lhrdbf_C42, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	$1, %eax
	jmp	.Lhrdbf_1281
.Lhrdbf_1316:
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
	je	.Lhrdbf_1326
	movb	%cl, 46(%rsp)
	movl	%r14d, %r15d
	xchgq	%r11, %r13
	movl	%r10d, %r14d
	movq	%r12, %r10
	movq	%r9, %r12
	movq	%rbx, %r9
	movq	%r8, %rbx
	movq	%rbp, %r8
.Lhrdbf_1325:
	movq	24(%rsp), %rax
	addq	$1, %rbx
	movzbl	(%rax), %eax
	movb	%al, 16(%rsp)
	cmpb	$32, %al
	je	.Lhrdbf_1320
	cmpb	$42, %al
	jne	.Lhrdbf_1386
.Lhrdbf_1320:
	movl	$1, %esi
	movq	%rbx, hrdbf_open_tmp+24(%rip)
	movq	%rbx, %rbp
	movl	%esi, %ebx
	jmp	.Lhrdbf_1324
.Lhrdbf_1321:
	addl	$1, %ebx
	cmpl	%ebx, 32(%rsp)
	jb	.Lhrdbf_1387
.Lhrdbf_1324:
	leaq	80(%rsp), %rdx
	movl	%ebx, %esi
	movl	$hrdbf_open_tmp, %edi
	movq	%r11, 72(%rsp)
	movq	%r10, 64(%rsp)
	movq	%r9, 56(%rsp)
	movq	%r8, 48(%rsp)
	call .Lhrdbf_entry_hrdbf_get
	movq	48(%rsp), %r8
	movq	56(%rsp), %r9
	testl	%eax, %eax
	movq	64(%rsp), %r10
	movq	72(%rsp), %r11
	je	.Lhrdbf_1321
	xchgq	%rbp, %r8
	movl	$.Lhrdbf_C47, %esi
	movl	%eax, 8(%rsp)
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	%r8, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C50, %esi
	movq	%rbp, %rdi
	leal	-1(%rbx), %r10d
	call .Lhrdbf_entry_hrdbf_local_dcat
	leal	3(%rbx), %esi
	movq	%rbp, %rdi
	salq	$4, %rsi
	addq	$hrdbf_open_tmp, %rsi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	8(%rsp), %eax
	movl	$.Lhrdbf_C10, %edx
	movl	$.Lhrdbf_C9, %esi
	cmpl	$4, %eax
	cmovne	%rdx, %rsi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	%r10d, %edx
	movl	8(%rsp), %eax
	salq	$4, %rdx
	cmpb	$76, hrdbf_open_tmp+75(%rdx)
	je	.Lhrdbf_1388
.Lhrdbf_1323:
	cmpb	$42, 16(%rsp)
	jne	.Lhrdbf_1281
	movl	$.Lhrdbf_C52, %esi
	movq	%rbp, %rdi
	movl	%eax, 8(%rsp)
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	8(%rsp), %eax
	jmp	.Lhrdbf_1281
.Lhrdbf_1387:
	addq	%r13, 24(%rsp)
	movq	%rbp, %rbx
	cmpq	%rbp, %r12
	jne	.Lhrdbf_1325
	movzbl	46(%rsp), %ecx
	movq	%r10, %r12
	movq	%r8, %rbp
	movl	%r14d, %r10d
	movq	%r9, %rbx
	movl	%r15d, %r14d
	movq	%r11, %r13
.Lhrdbf_1326:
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
.Lhrdbf_1319:
	cmpl	%ecx, %esi
	jbe	.Lhrdbf_1389
	leaq	-11(%rax), %rdx
.Lhrdbf_1327:
	movzbl	hrdbf_open_tmp(%rdx), %edi
	movb	%dil, 0(%rbp,%rdx)
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jne	.Lhrdbf_1327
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
	jmp	.Lhrdbf_1319
.Lhrdbf_1385:
	movl	$.Lhrdbf_C43, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	hrdbf_open_tmp+16(%rip), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C44, %esi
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
	movl	$.Lhrdbf_C45, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$1, %eax
	jmp	.Lhrdbf_1281
.Lhrdbf_1389:
	movb	$1, 40(%rbp)
	xorl	%eax, %eax
	jmp	.Lhrdbf_1281
.Lhrdbf_1386:
	movq	%r8, %rdi
	movl	$.Lhrdbf_C47, %esi
	movq	%r8, %rbp
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	%r8, %rdi
	movq	%rbx, %rsi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C48, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzbl	16(%rsp), %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dhex
	movl	$.Lhrdbf_C49, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$5, %eax
	jmp	.Lhrdbf_1281
.Lhrdbf_1388:
	movl	$.Lhrdbf_C51, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	8(%rsp), %eax
	jmp	.Lhrdbf_1323
	.size	hrdbf_open_memo, .-hrdbf_open_memo
	.p2align 4
	.globl	hrdbf_open
	.type	hrdbf_open, @function
hrdbf_open:
.Lhrdbf_entry_hrdbf_open:
	endbr64
	xorl	%r8d, %r8d
	xorl	%ecx, %ecx
	jmp .Lhrdbf_entry_hrdbf_open_memo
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
	ja	.Lhrdbf_1393
	je	.Lhrdbf_1413
	cmpl	$5, %edx
	je	.Lhrdbf_1396
	shrq	$8, %rdi
	jne	.Lhrdbf_1414
	xorl	%eax, %eax
	cmpl	$11, %edx
	jne	.Lhrdbf_1393
	movl	$4, %eax
	cmpq	$99991231, %rsi
	ja	.Lhrdbf_1393
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_1393
	movabs	$3777893186295716171, %rdx
	movq	%rsi, %rax
	mulq	%rdx
	movl	$4, %eax
	movq	%rdx, %rcx
	shrq	$11, %rcx
	leal	-1(%rcx), %edx
	cmpl	$9998, %edx
	ja	.Lhrdbf_1393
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
	ja	.Lhrdbf_1409
	testq	%rsi, %rsi
	je	.Lhrdbf_1409
	movl	hrdbf_local_days.0(,%rax,4), %eax
	cmpl	$2, %edx
	je	.Lhrdbf_1415
.Lhrdbf_1398:
	cmpl	%esi, %eax
	setb	%al
	movzbl	%al, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1413:
	movq	%rdi, %rcx
	shrq	$32, %rcx
	jne	.Lhrdbf_1393
	movq	%rdi, %rdx
	shrq	$16, %rdx
	jne	.Lhrdbf_1416
.Lhrdbf_1393:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1396:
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
.Lhrdbf_1416:
	testb	$-1, %dh
	jne	.Lhrdbf_1393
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
.Lhrdbf_1414:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1409:
	movl	$4, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1415:
	testb	$3, %cl
	jne	.Lhrdbf_1398
	imull	$-1030792151, %ecx, %ecx
	movl	%ecx, %edx
	rorl	$2, %edx
	cmpl	$42949672, %edx
	jbe	.Lhrdbf_1399
	addl	$1, %eax
	jmp	.Lhrdbf_1398
.Lhrdbf_1399:
	rorl	$4, %ecx
	cmpl	$10737419, %ecx
	adcl	$0, %eax
	jmp	.Lhrdbf_1398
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
	ja	.Lhrdbf_1417
	movzbl	hrdbf_local_CSWTCH.640(%rdx), %eax
.Lhrdbf_1417:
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
	jne	.Lhrdbf_1420
	movzbl	%r9b, %edx
	cmpb	$12, %r9b
	je	.Lhrdbf_1430
	testl	%edx, %edx
	je	.Lhrdbf_1423
	cmpl	$9, %edx
	je	.Lhrdbf_1423
	movl	$1, %eax
.Lhrdbf_1420:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1430:
	testl	$65280, %r9d
	jne	.Lhrdbf_1431
.Lhrdbf_1423:
	movq	%r10, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1431:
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
	jne	.Lhrdbf_1432
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1432
	movzbl	%r9b, %r13d
	movzbl	%r11b, %r12d
	cmpb	$11, %r9b
	jne	.Lhrdbf_1434
	cmpl	$11, %r12d
	jne	.Lhrdbf_1434
.Lhrdbf_1445:
	xorl	%edx, %edx
	cmpq	%rbp, %r10
	sete	%dl
	movl	%edx, (%rbx)
.Lhrdbf_1432:
	addq	$40, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1434:
	cmpl	$1, %r13d
	je	.Lhrdbf_1448
	cmpl	$1, %r12d
	je	.Lhrdbf_1448
	cmpl	$3, %r13d
	jne	.Lhrdbf_1437
	cmpl	$3, %r12d
	jne	.Lhrdbf_1437
	testq	%r10, %r10
	sete	%dl
	testq	%rbp, %rbp
	setne	%cl
	xorl	%ecx, %edx
	movzbl	%dl, %edx
	movl	%edx, (%rbx)
	jmp	.Lhrdbf_1432
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1448:
	xorl	%edx, %edx
	cmpl	%r13d, %r12d
	sete	%dl
	movl	%edx, (%rbx)
	jmp	.Lhrdbf_1432
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1437:
	movq	%r9, %rdi
	movq	%r10, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1441
	cmpl	$12, %r13d
	je	.Lhrdbf_1471
	testl	%r13d, %r13d
	je	.Lhrdbf_1440
	cmpl	$9, %r13d
	jne	.Lhrdbf_1441
.Lhrdbf_1440:
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1441
	cmpl	$12, %r12d
	je	.Lhrdbf_1472
	testl	%r12d, %r12d
	je	.Lhrdbf_1445
	cmpl	$9, %r12d
	je	.Lhrdbf_1445
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1441:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r10, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	je	.Lhrdbf_1473
.Lhrdbf_1447:
	movl	$1, %eax
	jmp	.Lhrdbf_1432
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1471:
	testl	$65280, %r9d
	je	.Lhrdbf_1440
	jmp	.Lhrdbf_1441
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1473:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbf_1447
	xorl	%edx, %edx
	movsd	16(%rsp), %xmm0
	ucomisd	24(%rsp), %xmm0
	setnp	%dl
	cmovne	%eax, %edx
	movl	%edx, (%rbx)
	jmp	.Lhrdbf_1432
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1472:
	testl	$65280, %r11d
	je	.Lhrdbf_1445
	jmp	.Lhrdbf_1441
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
	jne	.Lhrdbf_1474
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	je	.Lhrdbf_1495
.Lhrdbf_1474:
	addq	$40, %rsp
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1495:
	movq	%r9, %rdi
	movq	%r12, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1476
	movzbl	%r9b, %eax
	cmpb	$12, %r9b
	je	.Lhrdbf_1496
	testl	%eax, %eax
	je	.Lhrdbf_1478
	cmpl	$9, %eax
	je	.Lhrdbf_1478
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1476:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r12, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	je	.Lhrdbf_1497
.Lhrdbf_1484:
	addq	$40, %rsp
	movl	$1, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1497:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbf_1484
	movsd	16(%rsp), %xmm1
	movsd	24(%rsp), %xmm0
	movq	$-1, %rdx
	comisd	%xmm1, %xmm0
	ja	.Lhrdbf_1485
	xorl	%edx, %edx
	comisd	%xmm0, %xmm1
	seta	%dl
.Lhrdbf_1485:
	movq	%rdx, (%r11)
	jmp	.Lhrdbf_1474
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1496:
	testl	$65280, %r9d
	jne	.Lhrdbf_1476
.Lhrdbf_1478:
	movq	%r10, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1476
	movzbl	%r10b, %edx
	cmpb	$12, %r10b
	je	.Lhrdbf_1498
	testl	%edx, %edx
	je	.Lhrdbf_1481
	cmpl	$9, %edx
	jne	.Lhrdbf_1476
.Lhrdbf_1481:
	xorl	%edx, %edx
	cmpq	%rbp, %r12
	movq	$-1, %rcx
	setg	%dl
	cmovl	%rcx, %rdx
	movq	%rdx, (%r11)
	jmp	.Lhrdbf_1474
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1498:
	testl	$65280, %r10d
	je	.Lhrdbf_1481
	jmp	.Lhrdbf_1476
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
	jne	.Lhrdbf_1499
	movzbl	%r9b, %ecx
	cmpb	$12, %r9b
	ja	.Lhrdbf_1503
	movl	$1, %edx
	salq	%cl, %rdx
	testl	$6665, %edx
	jne	.Lhrdbf_1501
	cmpl	$1, %ecx
	je	.Lhrdbf_1504
.Lhrdbf_1503:
	movl	$1, %eax
.Lhrdbf_1499:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1501:
	xorl	%edx, %edx
	testq	%r10, %r10
	sete	%dl
	movl	%edx, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1504:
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
	jne	.Lhrdbf_1505
	movq	%r11, %rcx
	movzbl	%r10b, %eax
	cmpb	$11, %r10b
	je	.Lhrdbf_1552
	cmpl	$12, %eax
	jne	.Lhrdbf_1531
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
.Lhrdbf_1513:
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
	ja	.Lhrdbf_1513
	cmpl	%r12d, %r10d
	jb	.Lhrdbf_1553
	movl	$1, %esi
.Lhrdbf_1514:
	leal	1(%rsi,%r10), %eax
.Lhrdbf_1515:
	movq	%r11, %rdx
	shrq	$63, %rdx
	addl	%edx, %eax
	movl	%r14d, %edx
	cmpq	%rbx, %rdx
	ja	.Lhrdbf_1516
	movq	%rdx, 0(%rbp)
	cmpl	%r14d, %eax
	ja	.Lhrdbf_1554
	subl	%eax, %r14d
	je	.Lhrdbf_1524
	leal	-1(%r14), %edx
	movq	%r9, %rax
	leaq	1(%r9,%rdx), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1523:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1523
.Lhrdbf_1524:
	testq	%r11, %r11
	jns	.Lhrdbf_1522
	movl	%r14d, %eax
	addl	$1, %r14d
	movb	$45, (%r9,%rax)
.Lhrdbf_1522:
	testl	%esi, %esi
	je	.Lhrdbf_1525
	leal	-1(%rsi,%r10), %eax
	leal	(%r14,%rax), %edi
	jmp	.Lhrdbf_1527
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1535:
	movl	%edx, %eax
.Lhrdbf_1527:
	movl	%edi, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%r12d, %eax
	jnb	.Lhrdbf_1526
	movl	%eax, %ecx
	movzbl	(%rsp,%rcx), %ecx
.Lhrdbf_1526:
	movb	%cl, (%r9,%rdx)
	leal	-1(%rax), %edx
	cmpl	%r10d, %eax
	jne	.Lhrdbf_1535
	addl	%esi, %r14d
.Lhrdbf_1525:
	testl	%r10d, %r10d
	je	.Lhrdbf_1505
	movl	%r14d, %eax
	leal	(%r14,%r10), %esi
	movb	$46, (%r9,%rax)
	leal	-1(%r10), %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1529:
	movl	%esi, %edx
	movl	$48, %ecx
	subl	%eax, %edx
	cmpl	%r12d, %eax
	jnb	.Lhrdbf_1528
	movl	%eax, %ecx
	movzbl	(%rsp,%rcx), %ecx
.Lhrdbf_1528:
	movb	%cl, (%r9,%rdx)
	subl	$1, %eax
	jnb	.Lhrdbf_1529
.Lhrdbf_1505:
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
.Lhrdbf_1552:
	cmpq	$7, %rbx
	jbe	.Lhrdbf_1516
	movq	$8, 0(%rbp)
	testq	%r11, %r11
	jne	.Lhrdbf_1509
	movl	$36, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1511:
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
	jne	.Lhrdbf_1511
	jmp	.Lhrdbf_1505
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1531:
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
.Lhrdbf_1553:
	movl	%r12d, %esi
	subl	%r10d, %esi
	testl	%r10d, %r10d
	jne	.Lhrdbf_1514
	movl	%esi, %eax
	jmp	.Lhrdbf_1515
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1516:
	movl	$3, %r8d
	jmp	.Lhrdbf_1505
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1509:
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
	jmp	.Lhrdbf_1505
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1554:
	testl	%r14d, %r14d
	je	.Lhrdbf_1505
	leal	-1(%r14), %eax
	leaq	1(%r9,%rax), %rax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1519:
	movb	$42, (%r9)
	addq	$1, %r9
	cmpq	%r9, %rax
	jne	.Lhrdbf_1519
	jmp	.Lhrdbf_1505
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
	jne	.Lhrdbf_1555
	movq	%r12, %rdi
	movq	%r13, %rsi
	call .Lhrdbf_entry_hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1555
	leal	-43(%rbx), %eax
	movq	%r9, %r14
	andl	$-3, %eax
	movl	%eax, %r15d
	je	.Lhrdbf_1595
	cmpl	$42, %ebx
	je	.Lhrdbf_1595
	cmpl	$47, %ebx
	je	.Lhrdbf_1570
	cmpl	$37, %ebx
	je	.Lhrdbf_1597
	movl	$1, %r10d
	cmpl	$94, %ebx
	je	.Lhrdbf_1597
.Lhrdbf_1555:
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
.Lhrdbf_1595:
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1570
	movzbl	%r11b, %eax
	cmpb	$12, %r11b
	je	.Lhrdbf_1618
	testl	%eax, %eax
	je	.Lhrdbf_1561
	cmpl	$9, %eax
	je	.Lhrdbf_1561
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1570:
	leaq	16(%rsp), %rcx
	leaq	32(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1555
	leaq	24(%rsp), %rcx
	leaq	40(%rsp), %rdx
	movq	%r12, %rdi
	movq	%r13, %rsi
	call .Lhrdbf_entry_hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1555
	movsd	40(%rsp), %xmm1
	cmpl	$43, %ebx
	je	.Lhrdbf_1619
	testl	%r15d, %r15d
	je	.Lhrdbf_1620
	cmpl	$42, %ebx
	je	.Lhrdbf_1621
	ucomisd	.Lhrdbf_C55(%rip), %xmm1
	jp	.Lhrdbf_1596
	je	.Lhrdbf_1590
.Lhrdbf_1596:
	movsd	32(%rsp), %xmm0
	movl	$517, %eax
	divsd	%xmm1, %xmm0
.Lhrdbf_1573:
	movq	%rax, (%r14)
	movsd	%xmm0, 8(%r14)
	jmp	.Lhrdbf_1555
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1618:
	testl	$65280, %r11d
	jne	.Lhrdbf_1570
.Lhrdbf_1561:
	movq	%r12, %rdi
	movq	%r13, %rsi
	call .Lhrdbf_entry_hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1570
	movzbl	%r12b, %eax
	cmpb	$12, %r12b
	je	.Lhrdbf_1622
	testl	%eax, %eax
	je	.Lhrdbf_1564
	cmpl	$9, %eax
	jne	.Lhrdbf_1570
.Lhrdbf_1564:
	movq	$0, (%r14)
	cmpl	$43, %ebx
	je	.Lhrdbf_1623
	testl	%r15d, %r15d
	je	.Lhrdbf_1624
	imulq	%rbp, %r13
	movq	%r13, 8(%r14)
	jmp	.Lhrdbf_1555
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1597:
	movq	%rsp, %rcx
	leaq	8(%rsp), %rdx
	movq	%r11, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1555
	leaq	4(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r12, %rdi
	movq	%r13, %rsi
	call .Lhrdbf_entry_hrv_to_double
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1555
	movsd	16(%rsp), %xmm0
	cmpl	$37, %ebx
	jne	.Lhrdbf_1579
	ucomisd	.Lhrdbf_C55(%rip), %xmm0
	jp	.Lhrdbf_1580
	jne	.Lhrdbf_1580
	movq	$0, (%r14)
	movq	$0, 8(%r14)
	jmp	.Lhrdbf_1555
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1622:
	testl	$65280, %r12d
	je	.Lhrdbf_1564
	jmp	.Lhrdbf_1570
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1621:
	movl	$255, %edx
	movl	24(%rsp), %eax
	addl	16(%rsp), %eax
	cmpl	%edx, %eax
	movsd	32(%rsp), %xmm0
	cmova	%rdx, %rax
	mulsd	%xmm1, %xmm0
	salq	$8, %rax
	orq	$5, %rax
	jmp	.Lhrdbf_1573
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1590:
	movl	$5, %r10d
	jmp	.Lhrdbf_1555
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1619:
	addsd	32(%rsp), %xmm1
	movapd	%xmm1, %xmm0
.Lhrdbf_1616:
	movl	24(%rsp), %eax
	movl	16(%rsp), %edx
	cmpl	%edx, %eax
	cmovb	%rdx, %rax
	salq	$8, %rax
	orq	$5, %rax
	jmp	.Lhrdbf_1573
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1620:
	movsd	32(%rsp), %xmm0
	subsd	%xmm1, %xmm0
	jmp	.Lhrdbf_1616
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1623:
	addq	%rbp, %r13
	movq	%r13, 8(%r14)
	jmp	.Lhrdbf_1555
.Lhrdbf_1579:
	movsd	8(%rsp), %xmm1
	movq	%xmm0, %rcx
	movabs	$9223372036854775807, %rax
	movq	%xmm1, %rsi
	movq	%xmm1, %rdx
	andq	%rax, %rsi
	andq	%rcx, %rax
	testq	%rdx, %rdx
	js	.Lhrdbf_1625
	testq	%rsi, %rsi
	jne	.Lhrdbf_1589
.Lhrdbf_1584:
	movabs	$4607182418800017408, %rdx
	testq	%rax, %rax
	je	.Lhrdbf_1582
	testq	%rcx, %rcx
	movl	$0, %edx
	movabs	$9218868437227405312, %rax
	cmovs	%rax, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1582:
	movq	$517, (%r14)
	movq	%rdx, 8(%r14)
	jmp	.Lhrdbf_1555
.Lhrdbf_1624:
	subq	%r13, %rbp
	xorl	%r10d, %r10d
	movq	%rbp, 8(%r14)
	jmp	.Lhrdbf_1555
.Lhrdbf_1580:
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
	jmp	.Lhrdbf_1582
.Lhrdbf_1625:
	testq	%rsi, %rsi
	je	.Lhrdbf_1584
	movabs	$4841369599423283199, %rdx
	movq	%rax, %xmm2
	cmpq	%rdx, %rax
	ja	.Lhrdbf_1585
	cvttsd2siq	%xmm2, %rdx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rdx, %xmm1
	ucomisd	%xmm2, %xmm1
	jp	.Lhrdbf_1592
	je	.Lhrdbf_1585
.Lhrdbf_1592:
	movl	$4095, %edx
	salq	$51, %rdx
	jmp	.Lhrdbf_1582
.Lhrdbf_1589:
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
	jmp	.Lhrdbf_1582
.Lhrdbf_1585:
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
	ja	.Lhrdbf_1617
	cvttsd2siq	%xmm2, %rax
	testb	$1, %al
	je	.Lhrdbf_1617
	pxor	%xmm0, %xmm0
	subsd	%xmm1, %xmm0
	movq	%xmm0, %rdx
	jmp	.Lhrdbf_1582
.Lhrdbf_1617:
	movq	%xmm1, %rdx
	jmp	.Lhrdbf_1582
	.size	hrv_arith, .-hrv_arith
	.section	.rodata
.Lhrdbf_C57:
	.string	"DBF unknown value error"
	.text
	.p2align 4
	.globl	hrv_error_name
	.type	hrv_error_name, @function
hrv_error_name:
.Lhrdbf_entry_hrv_error_name:
	endbr64
	movl	$.Lhrdbf_C57, %eax
	cmpl	$5, %edi
	ja	.Lhrdbf_1626
	movl	%edi, %edi
	movq	hrdbf_local_CSWTCH.667(,%rdi,8), %rax
.Lhrdbf_1626:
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
	ja	.Lhrdbf_1632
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
	je	.Lhrdbf_1632
	movabs	$4503599627370495, %rcx
	andq	%rcx, %rax
	testq	%rdx, %rdx
	je	.Lhrdbf_1727
	btsq	$52, %rax
	subl	$1075, %edx
	movl	$2, %edi
	movl	%eax, %ecx
	movslq	%edx, %r9
	shrq	$32, %rax
.Lhrdbf_1636:
	movl	%ecx, 224(%rsp)
	leaq	224(%rsp), %r14
	movl	%eax, 228(%rsp)
	movl	%edi, 512(%rsp)
	testl	%ebx, %ebx
	je	.Lhrdbf_1643
	xorl	%r10d, %r10d
	xorl	%r8d, %r8d
	leaq	224(%rsp), %r14
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1642:
	leal	-1(%rdi), %eax
	movq	%r14, %rdx
	leaq	228(%rsp,%rax,4), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1644:
	movl	(%rdx), %ecx
	addq	$4, %rdx
	leaq	(%rcx,%rcx,4), %rcx
	addq	%rcx, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rdx, %rsi
	jne	.Lhrdbf_1644
	testq	%rax, %rax
	je	.Lhrdbf_1645
	movl	%edi, %edx
	movl	$1, %r10d
	addl	$1, %edi
	movl	%eax, 224(%rsp,%rdx,4)
.Lhrdbf_1645:
	addl	$1, %r8d
	cmpl	%r8d, %ebx
	jne	.Lhrdbf_1642
	testb	%r10b, %r10b
	je	.Lhrdbf_1643
	movl	%edi, 512(%rsp)
.Lhrdbf_1643:
	movl	%ebx, %esi
	addq	%r9, %rsi
	js	.Lhrdbf_1648
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	movl	512(%rsp), %r10d
.Lhrdbf_1649:
	xorl	%r12d, %r12d
	jmp	.Lhrdbf_1655
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1656:
	cmpq	$48, %r12
	je	.Lhrdbf_1728
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_divmod_1e9
	movl	512(%rsp), %r10d
	movl	%eax, 32(%rsp,%r12,4)
	addq	$1, %r12
.Lhrdbf_1655:
	movl	%r12d, %r13d
	cmpl	$1, %r10d
	jne	.Lhrdbf_1656
	movl	224(%rsp), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_1656
	testl	%r12d, %r12d
	jne	.Lhrdbf_1729
	movl	$0, 32(%rsp)
	movl	$48, %edx
	movb	$48, 22(%rsp)
.Lhrdbf_1661:
	leal	-1(%r10), %eax
	leaq	528(%rsp), %r14
	movq	%rax, %r11
	leaq	529(%rsp,%rax), %rcx
	leal	-1(%r10,%r14), %esi
	movq	%r14, %rax
	jmp	.Lhrdbf_1664
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1730:
	movl	%esi, %edx
	subl	%eax, %edx
	movzbl	22(%rsp,%rdx), %edx
.Lhrdbf_1664:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_1730
	testl	%r13d, %r13d
	je	.Lhrdbf_1665
	leaq	32(%rsp), %r15
	leal	-1(%r13), %eax
	movl	$3435973837, %r9d
	leaq	(%r15,%rax,4), %r12
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1667:
	movl	%r11d, %edi
	movl	(%r12), %edx
	addl	$9, %r11d
	movl	%r11d, %ecx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1666:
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
	jne	.Lhrdbf_1666
	leaq	-4(%r12), %rax
	cmpq	%r12, %r15
	je	.Lhrdbf_1731
	movq	%rax, %r12
	jmp	.Lhrdbf_1667
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1632:
	xorl	%eax, %eax
.Lhrdbf_1629:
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
.Lhrdbf_1727:
	testq	%rax, %rax
	jne	.Lhrdbf_1732
	cmpq	$0, 8(%rsp)
	jne	.Lhrdbf_1733
	xorl	%edx, %edx
.Lhrdbf_1637:
	testl	%ebx, %ebx
	je	.Lhrdbf_1638
	leal	2(%rdx,%rbx), %esi
	cmpl	4(%rsp), %esi
	ja	.Lhrdbf_1632
	movl	%edx, %eax
	movb	$48, 0(%rbp,%rax)
	leal	2(%rdx), %eax
	addl	$1, %edx
	movb	$46, 0(%rbp,%rdx)
	movl	%eax, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1640:
	movl	%edx, %ecx
	addl	$1, %edx
	movb	$48, 0(%rbp,%rcx)
	cmpl	%edx, %esi
	jne	.Lhrdbf_1640
	addl	%ebx, %eax
	jmp	.Lhrdbf_1629
.Lhrdbf_1733:
	movl	4(%rsp), %edx
	testl	%edx, %edx
	je	.Lhrdbf_1632
	movb	$45, 0(%rbp)
	movl	$1, %edx
	jmp	.Lhrdbf_1637
.Lhrdbf_1648:
	negl	%esi
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shr_round
	movl	512(%rsp), %r10d
	cmpl	$3, %eax
	je	.Lhrdbf_1734
	cmpl	$2, %eax
	jne	.Lhrdbf_1649
	movl	224(%rsp), %ecx
	movl	%ecx, %edx
	andl	$1, %edx
	je	.Lhrdbf_1649
	testl	%r10d, %r10d
	je	.Lhrdbf_1682
.Lhrdbf_1652:
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.Lhrdbf_1654
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1735:
	movl	(%r14,%rdx,4), %ecx
.Lhrdbf_1654:
	addq	%rcx, %rax
	movl	%eax, (%r14,%rdx,4)
	addq	$1, %rdx
	shrq	$32, %rax
	cmpl	%edx, %r10d
	ja	.Lhrdbf_1735
	testq	%rax, %rax
	je	.Lhrdbf_1649
	movl	%r10d, %eax
	addl	$1, %r10d
.Lhrdbf_1651:
	movl	%r10d, 512(%rsp)
	movl	$1, 224(%rsp,%rax,4)
	jmp	.Lhrdbf_1649
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1731:
	leal	0(%r13,%r13,8), %eax
	addl	%eax, %r10d
.Lhrdbf_1665:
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
	ja	.Lhrdbf_1632
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	.Lhrdbf_1670
	movb	$45, 0(%rbp)
	movl	$1, %edx
.Lhrdbf_1670:
	cmpl	%r10d, %ebx
	jnb	.Lhrdbf_1671
	testl	%eax, %eax
	je	.Lhrdbf_1687
	addl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1673:
	movzbl	(%r14), %esi
	movl	%edx, %ecx
	addl	$1, %edx
	addq	$1, %r14
	movb	%sil, 0(%rbp,%rcx)
	cmpl	%eax, %edx
	jne	.Lhrdbf_1673
.Lhrdbf_1672:
	testl	%ebx, %ebx
	je	.Lhrdbf_1629
.Lhrdbf_1674:
	cmpl	%r10d, %ebx
	movl	%r10d, %edi
	leal	1(%rax), %edx
	movl	%eax, %ecx
	cmovbe	%ebx, %edi
	movb	$46, 0(%rbp,%rcx)
	subl	%edi, %ebx
	je	.Lhrdbf_1675
	leal	1(%rbx,%rax), %esi
	movl	%edx, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1676:
	movl	%eax, %ecx
	addl	$1, %eax
	movb	$48, 0(%rbp,%rcx)
	cmpl	%esi, %eax
	jne	.Lhrdbf_1676
	addl	%ebx, %edx
.Lhrdbf_1675:
	subl	%edi, %r10d
	leal	(%rdi,%rdx), %eax
	subl	%edx, %r10d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1677:
	leal	(%r10,%rdx), %esi
	movl	%edx, %ecx
	addl	$1, %edx
	movzbl	528(%rsp,%rsi), %esi
	movb	%sil, 0(%rbp,%rcx)
	cmpl	%eax, %edx
	jne	.Lhrdbf_1677
	jmp	.Lhrdbf_1629
.Lhrdbf_1728:
	movl	220(%rsp), %ecx
	movl	$47, %r13d
.Lhrdbf_1659:
	movl	$1, %esi
	movl	$3435973837, %r8d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1662:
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
	ja	.Lhrdbf_1662
	jmp	.Lhrdbf_1661
.Lhrdbf_1732:
	movl	%eax, %ecx
	shrq	$32, %rax
	movl	$0, %edx
	movq	$-1074, %r9
	cmpq	$1, %rax
	sbbl	%edi, %edi
	addl	$2, %edi
	testq	%rax, %rax
	cmove	%edx, %eax
	jmp	.Lhrdbf_1636
.Lhrdbf_1638:
	leal	1(%rdx), %eax
	cmpl	4(%rsp), %eax
	ja	.Lhrdbf_1632
	movb	$48, 0(%rbp,%rdx)
	jmp	.Lhrdbf_1629
.Lhrdbf_1671:
	movb	$48, 0(%rbp,%rdx)
	leal	1(%rdx), %eax
	jmp	.Lhrdbf_1674
.Lhrdbf_1734:
	testl	%r10d, %r10d
	je	.Lhrdbf_1681
	movl	224(%rsp), %ecx
	jmp	.Lhrdbf_1652
.Lhrdbf_1687:
	movl	%edx, %eax
	jmp	.Lhrdbf_1672
.Lhrdbf_1682:
	xorl	%eax, %eax
	movl	%edx, %r10d
	jmp	.Lhrdbf_1651
.Lhrdbf_1681:
	xorl	%eax, %eax
	movl	$1, %r10d
	jmp	.Lhrdbf_1651
.Lhrdbf_1729:
	leal	-1(%r12), %eax
	movl	32(%rsp,%rax,4), %ecx
	movq	%rax, %r13
	jmp	.Lhrdbf_1659
	.size	hrdbf_fmt_fixed, .-hrdbf_fmt_fixed
	.p2align 4
	.globl	hrdbf_fmt_harbour
	.type	hrdbf_fmt_harbour, @function
hrdbf_fmt_harbour:
.Lhrdbf_entry_hrdbf_fmt_harbour:
	endbr64
	cmpl	$32, %edx
	ja	.Lhrdbf_1737
	jmp .Lhrdbf_entry_hrdbf_fmt_harbour.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1737:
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
	jne	.Lhrdbf_1738
	movzwl	14(%rsi), %eax
	addq	%rax, %rdi
	movzbl	12(%rsi), %eax
	cmpq	%rcx, %rax
	cmovbe	%rax, %rcx
	testq	%rcx, %rcx
	je	.Lhrdbf_1740
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1741:
	movzbl	(%rdx,%rax), %r8d
	movb	%r8b, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_1741
	movzbl	12(%rsi), %eax
.Lhrdbf_1740:
	cmpq	%rcx, %rax
	jbe	.Lhrdbf_1743
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1742:
	movb	$32, (%rdi,%rcx)
	movzbl	12(%rsi), %eax
	addq	$1, %rcx
	cmpq	%rcx, %rax
	ja	.Lhrdbf_1742
.Lhrdbf_1743:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1738:
	ret
	.size	hrdbf_write_char, .-hrdbf_write_char
	.p2align 4
	.globl	hrdbf_write_number_scaled
	.type	hrdbf_write_number_scaled, @function
hrdbf_write_number_scaled:
.Lhrdbf_entry_hrdbf_write_number_scaled:
	endbr64
	cmpb	$78, 11(%rsi)
	jne	.Lhrdbf_1752
	jmp .Lhrdbf_entry_hrdbf_write_number_scaled.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1752:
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
	jne	.Lhrdbf_1754
	jmp .Lhrdbf_entry_hrdbf_write_number_double.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1754:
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
	jne	.Lhrdbf_1755
	movzwl	14(%rsi), %eax
	addq	%rdi, %rax
	testl	%edx, %edx
	je	.Lhrdbf_1770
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
	ja	.Lhrdbf_1755
	cmpl	$9999, %ecx
	jbe	.Lhrdbf_1755
	testl	%edi, %edi
	je	.Lhrdbf_1755
	leal	-2(%rdx), %ecx
	movl	$31, %r10d
	cmpl	$9, %ecx
	jbe	.Lhrdbf_1771
.Lhrdbf_1759:
	movl	$3518437209, %esi
	imulq	%r9, %rsi
	shrq	$45, %rsi
	cmpl	$2, %edx
	je	.Lhrdbf_1772
.Lhrdbf_1760:
	movl	$5, %r8d
	cmpl	%edi, %r10d
	jb	.Lhrdbf_1755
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
.Lhrdbf_1755:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1770:
	leaq	8(%rax), %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1758:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1758
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1755
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1771:
	movl	hrdbf_local_CSWTCH.676(,%rcx,4), %r10d
	jmp	.Lhrdbf_1759
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1772:
	testb	$3, %sil
	jne	.Lhrdbf_1760
	imull	$-1030792151, %esi, %ecx
	movl	%ecx, %r8d
	rorl	$2, %r8d
	cmpl	$42949672, %r8d
	ja	.Lhrdbf_1761
	rorl	$4, %ecx
	cmpl	$10737418, %ecx
	ja	.Lhrdbf_1760
.Lhrdbf_1761:
	addl	$1, %r10d
	jmp	.Lhrdbf_1760
	.size	hrdbf_write_date, .-hrdbf_write_date
	.p2align 4
	.globl	hrdbf_write_logical
	.type	hrdbf_write_logical, @function
hrdbf_write_logical:
.Lhrdbf_entry_hrdbf_write_logical:
	endbr64
	cmpb	$76, 11(%rsi)
	movl	$3, %eax
	jne	.Lhrdbf_1773
	cmpb	$1, %dl
	movzwl	14(%rsi), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rdi,%rdx)
	xorl	%eax, %eax
.Lhrdbf_1773:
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
	jbe	.Lhrdbf_1785
	andl	$-3, %eax
	cmpb	$76, %al
	jne	.Lhrdbf_1784
.Lhrdbf_1785:
	movzbl	12(%rsi), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_1783
	leaq	(%rdi,%rdx), %rax
	subl	$1, %ecx
	leaq	1(%rdi,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1782:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1782
.Lhrdbf_1783:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1784:
	movl	$3, %eax
	ret
	.size	hrdbf_write_blank, .-hrdbf_write_blank
	.p2align 4
	.globl	hrdbf_write_memo_ptr
	.type	hrdbf_write_memo_ptr, @function
hrdbf_write_memo_ptr:
.Lhrdbf_entry_hrdbf_write_memo_ptr:
	endbr64
	cmpb	$77, 11(%rsi)
	movl	$3, %eax
	jne	.Lhrdbf_1790
	cmpb	$10, 12(%rsi)
	jne	.Lhrdbf_1790
	movzwl	14(%rsi), %eax
	addq	%rax, %rdi
	movq	%rdi, %rax
	leaq	10(%rdi), %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1792:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_1792
	movl	$10, %ecx
	movl	$3435973837, %r10d
	testl	%edx, %edx
	je	.Lhrdbf_1795
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1793:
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
	jbe	.Lhrdbf_1795
	testl	%r9d, %r9d
	jne	.Lhrdbf_1793
.Lhrdbf_1795:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1790:
	ret
	.size	hrdbf_write_memo_ptr, .-hrdbf_write_memo_ptr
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
	je	.Lhrdbf_1811
	xorl	%edx, %edx
	movq	33000(%rdi), %rdi
	movl	$3, %eax
	movq	%rdx, %rsi
	syscall
	movb	$0, 33008(%r8)
	movq	$0, 33000(%r8)
	testq	%rax, %rax
	js	.Lhrdbf_1823
.Lhrdbf_1811:
	xorl	%r9d, %r9d
.Lhrdbf_1810:
	cmpb	$0, 33024(%r8)
	je	.Lhrdbf_1812
	xorl	%edx, %edx
	movq	33016(%r8), %rdi
	movl	$3, %eax
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	movl	$7, %eax
	movb	$0, 33024(%r8)
	movq	$0, 33016(%r8)
	cmovs	%eax, %r9d
.Lhrdbf_1812:
	movq	32976(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1813
	movq	32984(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1816
	movq	$0, 32976(%r8)
	movq	$0, 32984(%r8)
.Lhrdbf_1813:
	movq	32960(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1808
	movq	32968(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1816
	movq	$0, 32960(%r8)
	movq	$0, 32968(%r8)
.Lhrdbf_1808:
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1823:
	movl	$7, %r9d
	jmp	.Lhrdbf_1810
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1816:
	movl	$7, %r9d
	movl	%r9d, %eax
	ret
	.size	hrdbf_file_close, .-hrdbf_file_close
	.section	.rodata
	.align 8
.Lhrdbf_C58:
	.string	"OS open failed (missing file, permission or sharing conflict)"
	.section	.rodata
.Lhrdbf_C59:
	.string	"OS seek failed"
.Lhrdbf_C60:
	.string	"file size "
.Lhrdbf_C61:
	.string	" exceeds the 1 GiB limit"
	.section	.rodata
	.align 8
.Lhrdbf_C62:
	.string	"out of memory snapshotting the file"
	.section	.rodata
.Lhrdbf_C63:
	.string	"OS read failed"
	.section	.rodata
	.align 8
.Lhrdbf_C64:
	.string	"file changed size while being read"
	.text
	.p2align 4
	.type	hrdbf_file_open.part.0, @function
hrdbf_file_open.part.0:
.Lhrdbf_entry_hrdbf_file_open.part.0:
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
.Lhrdbf_1825:
	movq	%r8, %rax
	movq	%r13, %rsi
	syscall
	movq	%rax, %r12
	cmpq	$-4, %rax
	je	.Lhrdbf_1825
	testq	%rax, %rax
	js	.Lhrdbf_1864
	movl	$8, %r8d
	xorl	%ebx, %ebx
	movl	$2, %edx
	movq	%r12, %rdi
	movq	%r8, %rax
	movq	%rbx, %rsi
	syscall
	movl	$.Lhrdbf_C59, %esi
	movq	%rax, %r15
	movq	%rax, %rdx
	testq	%rax, %rax
	js	.Lhrdbf_1862
	cmpq	$32, %rax
	jle	.Lhrdbf_1865
	cmpq	$1073741824, %rax
	jg	.Lhrdbf_1866
	movq	%r8, %rax
	movq	%rbx, %rsi
	movq	%rbx, %rdx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1867
	movq	%r15, 32968(%rbp)
	xorl	%r9d, %r9d
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movl	$34, %r10d
	movl	$9, %eax
	movl	$3, %edx
	movq	$-1, %r8
	syscall
	cmpq	$-4095, %rax
	jb	.Lhrdbf_1834
	movq	$0, 32960(%rbp)
.Lhrdbf_1835:
	movq	$0, 32968(%rbp)
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C62, %esi
	call .Lhrdbf_entry_hrdbf_local_fset
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
	syscall
	movl	$8, %r10d
	testq	%rax, %rax
	js	.Lhrdbf_1863
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1829:
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_file_close
	testl	%eax, %eax
	cmovne	%eax, %r10d
.Lhrdbf_1824:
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
.Lhrdbf_1871:
	movq	%rax, %rdx
	movl	$.Lhrdbf_C63, %esi
.Lhrdbf_1862:
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ferr
.Lhrdbf_1861:
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%rbx, %rdx
	syscall
	movl	$7, %r10d
	jmp	.Lhrdbf_1829
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1834:
	movq	%rax, 32960(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.Lhrdbf_1835
	movq	32968(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%ebx, %ebx
	testq	%rdx, %rdx
	jne	.Lhrdbf_1836
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1837:
	leaq	15(%rsp), %rsi
	xorl	%r8d, %r8d
	movl	$1, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1840:
	movq	%r8, %rax
	movq	%r12, %rdi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_1840
	testq	%rax, %rax
	jne	.Lhrdbf_1868
	movq	32960(%rbp), %rsi
	cmpb	$-125, (%rsi)
	je	.Lhrdbf_1869
.Lhrdbf_1842:
	movq	32976(%rbp), %rcx
	movq	32968(%rbp), %rdx
	movq	%rbp, %rdi
	movq	32984(%rbp), %r8
	call .Lhrdbf_entry_hrdbf_open_memo
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1843
	movl	32992(%rbp), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_1870
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_1824
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1863:
	movl	$7, %r10d
	jmp	.Lhrdbf_1829
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1872:
	movq	32960(%rbp), %rsi
.Lhrdbf_1836:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%rbx, %rax
	movq	%r12, %rdi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_1838
	testq	%rax, %rax
	jle	.Lhrdbf_1871
	addq	%rax, %r8
.Lhrdbf_1838:
	movq	32968(%rbp), %rdx
	cmpq	%r8, %rdx
	ja	.Lhrdbf_1872
	jmp	.Lhrdbf_1837
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1866:
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C60, %esi
	call .Lhrdbf_entry_hrdbf_local_fset
	movq	%r15, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fdec
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C61, %esi
	call .Lhrdbf_entry_hrdbf_local_fcat
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%rbx, %rdx
	syscall
	movl	$4, %r10d
	testq	%rax, %rax
	jns	.Lhrdbf_1829
	jmp	.Lhrdbf_1863
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1865:
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C11, %esi
	call .Lhrdbf_entry_hrdbf_local_fset
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rbx, %rsi
	movq	%rbx, %rdx
	syscall
	movl	$1, %r10d
	testq	%rax, %rax
	jns	.Lhrdbf_1829
	jmp	.Lhrdbf_1863
.Lhrdbf_1864:
	movq	%rax, %rdx
	movl	$.Lhrdbf_C58, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ferr
	movl	$7, %r10d
	jmp	.Lhrdbf_1824
.Lhrdbf_1869:
	movl	%r14d, %edx
	movq	%r13, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_load_memo
	movl	%eax, %r10d
	testl	%eax, %eax
	je	.Lhrdbf_1873
.Lhrdbf_1843:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_1829
	jmp	.Lhrdbf_1863
.Lhrdbf_1867:
	movl	$.Lhrdbf_C59, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fset
	jmp	.Lhrdbf_1861
.Lhrdbf_1868:
	movq	%rbp, %rdi
	movl	$.Lhrdbf_C64, %esi
	call .Lhrdbf_entry_hrdbf_local_fset
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%r8, %rsi
	movq	%r8, %rdx
	syscall
	jmp	.Lhrdbf_1863
.Lhrdbf_1873:
	movq	32960(%rbp), %rsi
	jmp	.Lhrdbf_1842
.Lhrdbf_1870:
	movq	%r12, 33000(%rbp)
	movb	$1, 33008(%rbp)
	jmp	.Lhrdbf_1824
	.size	hrdbf_file_open.part.0, .-hrdbf_file_open.part.0
	.p2align 4
	.type	hrdbf_app_exit, @function
hrdbf_app_exit:
.Lhrdbf_entry_hrdbf_app_exit:
	pushq	%rbx
	movl	$hrdbf_wa_tab, %r10d
	movl	$11, %ebx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1881:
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
	je	.Lhrdbf_1876
	movq	33240(%r10), %rsi
	movq	%rbx, %rax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1876
	movq	$0, 33224(%r10)
	movq	$0, 33240(%r10)
.Lhrdbf_1876:
	movq	33232(%r10), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1879
	movq	33248(%r10), %rsi
	movq	%rbx, %rax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1879
	movq	$0, 33232(%r10)
	movq	$0, 33248(%r10)
.Lhrdbf_1879:
	movq	%r10, %rdi
	addq	$41568, %r10
	call .Lhrdbf_entry_hrdbf_file_close
	cmpq	$hrdbf_wa_tab+332544, %r10
	jne	.Lhrdbf_1881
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
	je	.Lhrdbf_1885
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1886:
	addq	$1, %rdx
	cmpb	$0, (%rsi,%rdx)
	jne	.Lhrdbf_1886
.Lhrdbf_1885:
	movl	$1, %eax
	movl	$2, %edi
	syscall
	call .Lhrdbf_entry_hrdbf_app_exit
	.size	hrdbf_app_fail, .-hrdbf_app_fail
	.section	.rodata
.Lhrdbf_C65:
	.byte 104,98,99,58,32,68,66,70,32,110,111,32,119,111,114,107,97,114,101,97,32,105,115,32,111,112,101,110,10,0
	.section	.rodata
	.align 8
.Lhrdbf_C66:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,100,101,99,111,100,105,110,103,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C67:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C68:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_app_get_ord, @function
hrdbf_app_get_ord:
.Lhrdbf_entry_hrdbf_app_get_ord:
	pushq	%rbx
	subq	$304, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_1910
	testq	%rdi, %rdi
	jle	.Lhrdbf_1891
	leaq	hrdbf_wa_tab(%rax), %r8
	movzwl	36(%r8), %eax
	cmpq	%rdi, %rax
	jge	.Lhrdbf_1892
.Lhrdbf_1891:
	movl	$1, %eax
	xorl	%edx, %edx
.Lhrdbf_1893:
	addq	$304, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1892:
	movq	%rsi, %rbx
	movq	%rsp, %rdx
	movl	%edi, %esi
	movq	%r8, %rdi
	call .Lhrdbf_entry_hrdbf_get
	testl	%eax, %eax
	jne	.Lhrdbf_1911
	movzbl	(%rsp), %eax
	cmpb	$67, %al
	je	.Lhrdbf_1912
	cmpb	$77, %al
	je	.Lhrdbf_1913
	cmpb	$78, %al
	je	.Lhrdbf_1914
	cmpb	$68, %al
	je	.Lhrdbf_1915
	movzbl	28(%rsp), %edx
	movl	$3, %eax
	jmp	.Lhrdbf_1893
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1913:
	movq	8(%rsp), %rdi
	leaq	48(%rsp), %rax
	movb	$0, 48(%rsp)
	movq	32(%rsp), %rsi
	testq	%rdi, %rdi
	cmove	%rax, %rdi
	call	*%rbx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.Lhrdbf_1916
.Lhrdbf_1903:
	addq	$304, %rsp
	movl	$4, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1912:
	movq	8(%rsp), %rdi
	movzbl	1(%rsp), %esi
	testq	%rdi, %rdi
	je	.Lhrdbf_1917
.Lhrdbf_1896:
	call	*%rbx
	movq	%rax, %rdx
	testq	%rax, %rax
	jne	.Lhrdbf_1903
	movl	$.Lhrdbf_C67, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1917:
	leaq	48(%rsp), %rax
	leaq	(%rax,%rsi), %rdx
	testq	%rsi, %rsi
	je	.Lhrdbf_1899
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1898:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1898
.Lhrdbf_1899:
	leaq	48(%rsp), %rdi
	jmp	.Lhrdbf_1896
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1914:
	movzbl	2(%rsp), %eax
	movzbl	1(%rsp), %edx
	salq	$8, %rax
	salq	$16, %rdx
	orq	%rdx, %rax
	movq	16(%rsp), %rdx
	orq	$12, %rax
	jmp	.Lhrdbf_1893
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1915:
	movl	24(%rsp), %edx
	movl	$11, %eax
	jmp	.Lhrdbf_1893
.Lhrdbf_1910:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_1911:
	movl	$.Lhrdbf_C66, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_1916:
	movl	$.Lhrdbf_C68, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_get_ord, .-hrdbf_app_get_ord
	.section	.rodata
.Lhrdbf_C69:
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
	movl	$.Lhrdbf_C69, %esi
	movq	%r8, %rax
	movq	%r8, %rdx
	syscall
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$41568, %r8, %rax
	leaq	hrdbf_wa_tab(%rax), %r9
	movq	$0, hrdbf_wa_tab+33192(%rax)
	movq	$0, hrdbf_wa_tab+33200(%rax)
	movq	$0, hrdbf_wa_tab+33208(%rax)
	movq	$0, hrdbf_wa_tab+33216(%rax)
	movq	33224(%r9), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1920
	movq	33240(%r9), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1920
	movq	$0, 33224(%r9)
	movq	$0, 33240(%r9)
.Lhrdbf_1920:
	imulq	$41568, %r8, %r8
	addq	$hrdbf_wa_tab, %r8
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1923
	movq	33248(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1923
	movq	$0, 33232(%r8)
	movq	$0, 33248(%r8)
.Lhrdbf_1923:
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$41568, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	call .Lhrdbf_entry_hrdbf_file_close
	xorl	%edx, %edx
	movl	$60, %eax
	movl	$1, %edi
	movq	%rdx, %rsi
	syscall
	.size	hrdbf_app_field_missing, .-hrdbf_app_field_missing
	.section	.rodata
.Lhrdbf_C70:
	.string	"table format not supported"
	.section	.rodata
	.align 8
.Lhrdbf_C71:
	.byte 104,98,99,58,32,68,66,70,32,102,105,108,101,110,97,109,101,32,108,101,110,103,116,104,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbf_C72:
	.byte 104,98,99,58,32,68,66,70,32,102,105,108,101,110,97,109,101,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.section	.rodata
.Lhrdbf_C73:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.section	.rodata
	.align 8
.Lhrdbf_C74:
	.byte 104,98,99,58,32,68,66,70,32,111,112,101,110,32,109,111,100,101,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbf_C75:
	.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,108,111,110,103,101,114,32,116,104,97,110,32,54,51,32,99,104,97,114,97,99,116,101,114,115,10,0
	.align 8
.Lhrdbf_C76:
	.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,97,108,114,101,97,100,121,32,105,110,32,117,115,101,32,98,121,32,97,110,111,116,104,101,114,32,111,112,101,110,32,119,111,114,107,97,114,101,97,10,0
	.section	.rodata
.Lhrdbf_C77:
	.string	"hbc: DBF open rejected: "
	.section	.rodata
	.align 8
.Lhrdbf_C78:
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
	je	.Lhrdbf_1926
	movl	$hrdbf_wa_tab+40, %edx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1928:
	cmpb	$0, (%rdx)
	je	.Lhrdbf_1927
	addl	$1, %eax
	addq	$41568, %rdx
	cmpl	$8, %eax
	jne	.Lhrdbf_1928
	movl	$.Lhrdbf_C78, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1927:
	movl	%eax, hrdbf_wa_cur(%rip)
.Lhrdbf_1926:
	leaq	-1(%rsi), %rax
	cmpq	$4094, %rax
	ja	.Lhrdbf_2032
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1930
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1991:
	movq	%rbx, %r8
.Lhrdbf_1930:
	movzbl	(%r10,%r8), %eax
	testb	%al, %al
	je	.Lhrdbf_2033
	leaq	1(%r8), %rbx
	movb	%al, 80(%rsp,%r8)
	leaq	80(%rsp), %r12
	cmpq	%rbx, %rsi
	jne	.Lhrdbf_1991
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
	je	.Lhrdbf_2034
	movl	$11, %r15d
	movq	33240(%r13), %rsi
	xorl	%edx, %edx
	movq	%r14, %rdi
	movq	%r15, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2035
	movq	33232(%r13), %rdi
	movq	$0, 33224(%r13)
	movq	$0, 33240(%r13)
	testq	%rdi, %rdi
	je	.Lhrdbf_2030
	movq	33248(%r13), %rsi
	movq	%r15, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1939
.Lhrdbf_2029:
	movq	$0, 33232(%r13)
	movq	$0, 33248(%r13)
.Lhrdbf_2030:
	movl	hrdbf_wa_cur(%rip), %r15d
.Lhrdbf_1934:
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
	ja	.Lhrdbf_2036
	sete	%dl
	xorl	%esi, %esi
	movzbl	%dl, %edx
	movl	%edx, 41492(%rax)
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1942:
	movzbl	(%r10,%rax), %ecx
	movq	%rax, %rdx
	addq	$1, %rax
	cmpb	$47, %cl
	cmove	%rax, %rsi
	cmpq	%rdx, %r8
	jne	.Lhrdbf_1942
	cmpq	%rbx, %rsi
	jnb	.Lhrdbf_1943
	movq	%rsi, %rax
	jmp	.Lhrdbf_1945
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1992:
	movq	%rdx, %rax
.Lhrdbf_1945:
	cmpb	$46, (%r10,%rax)
	leaq	1(%rax), %rdx
	cmove	%rax, %rbx
	cmpq	%r8, %rax
	jne	.Lhrdbf_1992
	imulq	$41568, %r15, %rax
	movq	%rbx, hrdbf_wa_tab+37384(%rax)
	testq	%rbx, %rbx
	je	.Lhrdbf_1946
.Lhrdbf_1989:
	imulq	$41568, %r15, %r11
	xorl	%edx, %edx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1948:
	movzbl	(%r10,%rdx), %eax
	leal	-97(%rax), %edi
	leal	-32(%rax), %ecx
	cmpb	$26, %dil
	cmovb	%ecx, %eax
	movb	%al, hrdbf_wa_tab+33284(%r11,%rdx)
	addq	$1, %rdx
	cmpq	%rbx, %rdx
	jb	.Lhrdbf_1948
	testq	%r9, %r9
	je	.Lhrdbf_2037
.Lhrdbf_1949:
	xorl	%eax, %eax
	leaq	15(%rsp), %r8
	testq	%rbp, %rbp
	jne	.Lhrdbf_1952
	jmp	.Lhrdbf_1950
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1954:
	cmpq	$63, %rax
	je	.Lhrdbf_1955
.Lhrdbf_1952:
	movzbl	(%r9,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %esi
	leal	-32(%rdx), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %edx
	movb	%dl, (%r8,%rax)
	cmpq	%rax, %rbp
	jne	.Lhrdbf_1954
.Lhrdbf_1950:
	xorl	%edx, %edx
	xorl	%esi, %esi
	jmp	.Lhrdbf_1962
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1958:
	addq	$1, %rsi
	addq	$41568, %rdx
	cmpq	$8, %rsi
	je	.Lhrdbf_2038
.Lhrdbf_1962:
	cmpq	%rsi, %r15
	je	.Lhrdbf_1958
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.Lhrdbf_1958
	cmpq	%rbp, hrdbf_wa_tab+41560(%rdx)
	jne	.Lhrdbf_1958
	testq	%rbp, %rbp
	je	.Lhrdbf_1959
	xorl	%eax, %eax
	leaq	16(%rsp), %rcx
	jmp	.Lhrdbf_1961
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2039:
	addq	$1, %rax
	cmpq	%rax, %rbp
	je	.Lhrdbf_1959
.Lhrdbf_1961:
	movzbl	(%rcx,%rax), %edi
	cmpb	%dil, hrdbf_wa_tab+41496(%rdx,%rax)
	je	.Lhrdbf_2039
	cmpq	%rax, %rbp
	jne	.Lhrdbf_1958
.Lhrdbf_1959:
	movl	$.Lhrdbf_C76, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2035:
	movq	33232(%r13), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1939
	movq	33248(%r13), %rsi
	movq	%r15, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1939
	movq	$0, 33232(%r13)
	movq	$0, 33248(%r13)
.Lhrdbf_1939:
	movl	$.Lhrdbf_C73, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2038:
	testq	%rbp, %rbp
	je	.Lhrdbf_1967
	imulq	$41568, %r15, %rdi
	xorl	%eax, %eax
	leaq	16(%rsp), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1966:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, hrdbf_wa_tab+41496(%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbp
	jne	.Lhrdbf_1966
.Lhrdbf_1967:
	imulq	$41568, %r15, %r13
	movl	(%rsp), %r10d
	leaq	hrdbf_wa_tab(%r13), %r14
	movq	%rbp, 41560(%r14)
	movq	%r14, %rdi
	movb	$0, 33025(%r14)
	call .Lhrdbf_entry_hrdbf_file_close
	testl	%eax, %eax
	jne	.Lhrdbf_1964
	movl	%r10d, %edx
	movq	%r12, %rsi
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_file_open.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_1964
	movl	33280(%r14), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_1925
	leaq	4(%rbx), %rax
	cmpq	$4095, %rax
	jbe	.Lhrdbf_2040
.Lhrdbf_1925:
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
.Lhrdbf_2034:
	movq	33232(%r13), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1934
	movq	33248(%r13), %rsi
	movl	$11, %eax
	movq	%r14, %rdx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_2029
	jmp	.Lhrdbf_1939
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2037:
	cmpq	%rbx, %rsi
	jnb	.Lhrdbf_1993
	movq	%rbx, %rbp
	leaq	15(%rsp), %r8
	leaq	(%r10,%rsi), %r9
	xorl	%eax, %eax
	subq	%rsi, %rbp
	jmp	.Lhrdbf_1951
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1957:
	cmpq	$63, %rax
	je	.Lhrdbf_1955
.Lhrdbf_1951:
	movzbl	(%r9,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %esi
	leal	-32(%rdx), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %edx
	movb	%dl, (%r8,%rax)
	cmpq	%rbp, %rax
	jne	.Lhrdbf_1957
	jmp	.Lhrdbf_1950
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1955:
	movl	$.Lhrdbf_C75, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2040:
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
.Lhrdbf_1978:
	movq	%r9, %rax
	movq	%r12, %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_1978
	movq	%rax, %r8
	cmpq	$-2, %rax
	je	.Lhrdbf_1925
	cmpq	$-20, %rax
	je	.Lhrdbf_1925
	testq	%rax, %rax
	js	.Lhrdbf_1979
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
	syscall
.Lhrdbf_1979:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	movl	hrdbf_wa_tab+41492(%rax), %edx
	leaq	hrdbf_wa_tab(%rax), %r8
	testl	%edx, %edx
	je	.Lhrdbf_1980
	movl	$4, 41488(%r8)
	jmp	.Lhrdbf_1925
.Lhrdbf_1946:
	testq	%r9, %r9
	jne	.Lhrdbf_1949
.Lhrdbf_1993:
	xorl	%ebp, %ebp
	jmp	.Lhrdbf_1950
.Lhrdbf_1943:
	imulq	$41568, %r15, %rax
	movq	%rbx, hrdbf_wa_tab+37384(%rax)
	jmp	.Lhrdbf_1989
.Lhrdbf_1980:
	leaq	hrdbf_wa_tab+33192(%rax), %r10
	movq	$0, hrdbf_wa_tab+33192(%rax)
	movq	$0, 8(%r10)
	movq	$0, 16(%r10)
	movq	$0, 24(%r10)
	movq	33224(%r8), %rbp
	testq	%rbp, %rbp
	je	.Lhrdbf_1981
	movl	$11, %r9d
	movq	33240(%r8), %rsi
	xorl	%edx, %edx
	movq	%rbp, %rdi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2041
	movq	33232(%r8), %rdi
	movq	$0, 33224(%r8)
	movq	$0, 33240(%r8)
	testq	%rdi, %rdi
	je	.Lhrdbf_1986
	movq	33248(%r8), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1984
.Lhrdbf_2031:
	movq	$0, 33232(%r8)
	movq	$0, 33248(%r8)
.Lhrdbf_1986:
	movl	$1, %ecx
	movq	%r8, %rdx
	movq	%r12, %rsi
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrntx_file_open.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_1984
	movl	hrdbf_wa_cur(%rip), %ecx
	addq	$5, %rbx
	xorl	%eax, %eax
	imulq	$41568, %rcx, %rcx
	movl	$1, hrdbf_wa_tab+41488(%rcx)
.Lhrdbf_1988:
	movzbl	(%r12,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37392(%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.Lhrdbf_1988
	jmp	.Lhrdbf_1925
.Lhrdbf_2041:
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1984
	movq	33248(%r8), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1984
	movq	$0, 33232(%r8)
	movq	$0, 33248(%r8)
.Lhrdbf_1984:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	movl	$3, hrdbf_wa_tab+41488(%rax)
	jmp	.Lhrdbf_1925
.Lhrdbf_1981:
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1986
	movq	33248(%r8), %rsi
	movl	$11, %eax
	movq	%rbp, %rdx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_2031
	jmp	.Lhrdbf_1984
.Lhrdbf_2033:
	movl	$.Lhrdbf_C72, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2036:
	movl	$.Lhrdbf_C74, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_1964:
	imulq	$41568, %r15, %rcx
	leaq	hrdbf_wa_tab+32800(%r13), %r8
	cmpb	$0, hrdbf_wa_tab+33025(%rcx)
	je	.Lhrdbf_1970
	leaq	hrdbf_wa_tab+33025(%r13), %r8
.Lhrdbf_1970:
	cmpb	$0, (%r8)
	jne	.Lhrdbf_1971
	subl	$2, %eax
	movl	$.Lhrdbf_C70, %r8d
	cmpl	$6, %eax
	ja	.Lhrdbf_1971
	movq	hrdbf_local_CSWTCH.707(,%rax,8), %r8
.Lhrdbf_1971:
	xorl	%edx, %edx
.Lhrdbf_1972:
	addq	$1, %rdx
	cmpb	$0, .Lhrdbf_C77(%rdx)
	jne	.Lhrdbf_1972
	movl	$1, %eax
	movl	$2, %edi
	movl	$.Lhrdbf_C77, %esi
	syscall
	xorl	%edx, %edx
	cmpb	$0, (%r8)
	je	.Lhrdbf_1973
.Lhrdbf_1974:
	addq	$1, %rdx
	cmpb	$0, (%r8,%rdx)
	jne	.Lhrdbf_1974
.Lhrdbf_1973:
	movl	$1, %r9d
	movl	$2, %edi
	movq	%r8, %rsi
	movq	%r9, %rax
	syscall
	movl	$.Lhrdbf_C69, %esi
	movq	%r9, %rax
	movq	%r9, %rdx
	syscall
	call .Lhrdbf_entry_hrdbf_app_exit
.Lhrdbf_2032:
	movl	$.Lhrdbf_C71, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_open_impl, .-hrdbf_app_open_impl
	.p2align 4
	.globl	hrdbf_file_open
	.type	hrdbf_file_open, @function
hrdbf_file_open:
.Lhrdbf_entry_hrdbf_file_open:
	endbr64
	pushq	%r12
	movq	%rdi, %r10
	movl	%edx, %r12d
	pushq	%rbp
	movq	%rsi, %rbp
	subq	$8, %rsp
	movb	$0, 33025(%rdi)
	call .Lhrdbf_entry_hrdbf_file_close
	testl	%eax, %eax
	jne	.Lhrdbf_2042
	addq	$8, %rsp
	movl	%r12d, %edx
	movq	%rbp, %rsi
	movq	%r10, %rdi
	popq	%rbp
	popq	%r12
	jmp .Lhrdbf_entry_hrdbf_file_open.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2042:
	addq	$8, %rsp
	popq	%rbp
	popq	%r12
	ret
	.size	hrdbf_file_open, .-hrdbf_file_open
	.p2align 4
	.globl	hrdbf_file_write_record
	.type	hrdbf_file_write_record, @function
hrdbf_file_write_record:
.Lhrdbf_entry_hrdbf_file_write_record:
	endbr64
	movl	32992(%rdi), %edx
	movq	%rdi, %r8
	movl	$6, %eax
	testl	%edx, %edx
	je	.Lhrdbf_2045
	cmpb	$0, 33008(%rdi)
	je	.Lhrdbf_2045
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_2045
	movl	$1, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_2045
	movl	16(%rdi), %edx
	cmpq	%rsi, %rdx
	jb	.Lhrdbf_2045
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
	je	.Lhrdbf_2049
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2047:
	movq	33000(%r8), %rdi
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_2047
	testq	%rax, %rax
	jle	.Lhrdbf_2055
	cmpq	%rdx, %rax
	ja	.Lhrdbf_2055
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_2047
.Lhrdbf_2049:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2055:
	movl	$7, %eax
.Lhrdbf_2045:
	ret
	.size	hrdbf_file_write_record, .-hrdbf_file_write_record
	.p2align 4
	.globl	hrdbf_file_append
	.type	hrdbf_file_append, @function
hrdbf_file_append:
.Lhrdbf_entry_hrdbf_file_append:
	endbr64
	movl	32992(%rdi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_2064
	cmpb	$0, 33008(%rdi)
	je	.Lhrdbf_2064
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_2064
	jmp .Lhrdbf_entry_hrdbf_file_append.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2064:
	movl	$6, %eax
	ret
	.size	hrdbf_file_append, .-hrdbf_file_append
	.p2align 4
	.globl	hrdbf_file_write_memo
	.type	hrdbf_file_write_memo, @function
hrdbf_file_write_memo:
.Lhrdbf_entry_hrdbf_file_write_memo:
	endbr64
	movl	32992(%rdi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_2069
	cmpb	$0, 33024(%rdi)
	je	.Lhrdbf_2069
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_2069
	jmp .Lhrdbf_entry_hrdbf_file_write_memo.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2069:
	movl	$6, %eax
	ret
	.size	hrdbf_file_write_memo, .-hrdbf_file_write_memo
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
	je	.Lhrdbf_2076
	movq	(%rdi), %r9
	movq	16(%rdi), %r8
	xorl	%r10d, %r10d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2081:
	movl	%r11d, %edi
	subl	%r10d, %edi
	shrl $1, %edi
	leal	(%rdi,%r10), %eax
	movl	4(%r8,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.Lhrdbf_2094
	xorl	%eax, %eax
	addq	%r9, %rcx
	jmp	.Lhrdbf_2080
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2078:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_2094
.Lhrdbf_2080:
	movzbl	(%rsi,%rax), %r14d
	cmpb	%r14b, (%rcx,%rax)
	je	.Lhrdbf_2078
	jnb	.Lhrdbf_2094
	leal	1(%rdi), %r10d
.Lhrdbf_2077:
	cmpl	%r11d, %r10d
	jb	.Lhrdbf_2081
	movl	24(%rbx), %r11d
	cmpl	%r10d, %r11d
	jbe	.Lhrdbf_2085
	movl	%r10d, %eax
	leaq	(%r8,%rax,8), %rax
.Lhrdbf_2084:
	movl	4(%rax), %ecx
	testq	%rdx, %rdx
	je	.Lhrdbf_2086
	xorl	%eax, %eax
	addq	%r9, %rcx
	jmp	.Lhrdbf_2087
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2119:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_2086
.Lhrdbf_2087:
	movzbl	(%rsi,%rax), %edi
	cmpb	%dil, (%rcx,%rax)
	je	.Lhrdbf_2119
.Lhrdbf_2085:
	testl	%ebp, %ebp
	je	.Lhrdbf_2075
	testl	%r12d, %r12d
	jne	.Lhrdbf_2120
	movl	%r10d, %r11d
.Lhrdbf_2075:
	popq	%rbx
	movl	%r11d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2094:
	movl	%edi, %r11d
	jmp	.Lhrdbf_2077
.Lhrdbf_2086:
	movl	$1, 0(%r13)
	movl	%r10d, %r11d
	testl	%r12d, %r12d
	je	.Lhrdbf_2075
	movl	24(%rbx), %r11d
	cmpl	%r10d, %r11d
	jbe	.Lhrdbf_2088
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2093:
	movl	%r11d, %edi
	subl	%r10d, %edi
	shrl $1, %edi
	leal	(%rdi,%r10), %eax
	movl	4(%r8,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.Lhrdbf_2089
	xorl	%eax, %eax
	addq	%r9, %rcx
	jmp	.Lhrdbf_2092
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2090:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_2089
.Lhrdbf_2092:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, (%rcx,%rax)
	je	.Lhrdbf_2090
	jb	.Lhrdbf_2089
	movl	%edi, %r11d
.Lhrdbf_2091:
	cmpl	%r11d, %r10d
	jb	.Lhrdbf_2093
.Lhrdbf_2088:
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
.Lhrdbf_2089:
	leal	1(%rdi), %r10d
	jmp	.Lhrdbf_2091
.Lhrdbf_2120:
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
.Lhrdbf_2076:
	movl	24(%rdi), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbf_2075
	movq	16(%rdi), %r8
	movq	(%rdi), %r9
	xorl	%r10d, %r10d
	movq	%r8, %rax
	jmp	.Lhrdbf_2084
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
	je	.Lhrdbf_2125
	movq	%rsi, %r10
	testq	%rsi, %rsi
	je	.Lhrdbf_2125
	cmpb	$0, 40(%rax)
	je	.Lhrdbf_2125
	movq	%rdi, %rbp
	movzwl	24(%rsp), %edi
	testw	%di, %di
	je	.Lhrdbf_2125
	cmpq	$0, 16(%rsp)
	je	.Lhrdbf_2125
	movl	%ecx, %ebx
	movq	%rbx, %rcx
	movq	%rbx, 56(%rsp)
	salq	$4, %rcx
	cmpq	%r9, %rcx
	ja	.Lhrdbf_2125
	movzwl	18(%rsi), %ecx
	movw	%cx, 100(%rsp)
	testw	%cx, %cx
	je	.Lhrdbf_2125
	movzwl	%cx, %r11d
	movzwl	%di, %esi
	leaq	8(%rsi), %r13
	movq	%r11, %rcx
	leaq	4(%r11,%r11), %r12
	movq	%r11, 64(%rsp)
	imulq	%r13, %rcx
	addq	%r12, %rcx
	cmpq	$1024, %rcx
	ja	.Lhrdbf_2125
	leaq	1(%r11), %rdi
	movq	%rdi, 72(%rsp)
	cmpq	%r11, %rbx
	ja	.Lhrdbf_2126
	testq	%rbx, %rbx
	je	.Lhrdbf_2171
.Lhrdbf_2127:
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
.Lhrdbf_2129:
	leal	1(%rax), %r8d
	addq	$1, %rax
	movq	%rcx, 8(%rdx)
	addq	$16, %rdx
	movl	%r8d, -16(%rdx)
	addq	%rdi, %rcx
	cmpq	%rax, %r9
	ja	.Lhrdbf_2129
	cmpq	$1, 56(%rsp)
	jbe	.Lhrdbf_2148
	movq	16(%rsp), %r11
	movq	%r13, 32(%rsp)
	movl	$1, %r15d
	movq	56(%rsp), %r13
	leaq	16(%r11), %r14
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2136:
	movl	(%r14), %ebx
	movq	8(%r14), %rcx
	movq	%r14, %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2131:
	movl	-16(%rdi), %r8d
	movq	-8(%rdi), %rdx
	movq	%rdi, %r9
	xorl	%eax, %eax
	movl	%r8d, 8(%rsp)
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2135:
	movzbl	(%rdx,%rax), %r8d
	cmpb	%r8b, (%rcx,%rax)
	jne	.Lhrdbf_2172
	addq	$1, %rax
	cmpq	%rax, %rsi
	ja	.Lhrdbf_2135
	movl	8(%rsp), %r8d
	cmpl	%ebx, %r8d
	jbe	.Lhrdbf_2132
.Lhrdbf_2134:
	movdqu	-16(%rdi), %xmm0
	subq	$16, %rdi
	movups	%xmm0, 16(%rdi)
	cmpq	%rdi, %r11
	jne	.Lhrdbf_2131
	movq	%r11, %r9
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2132:
	addq	$1, %r15
	movl	%ebx, (%r9)
	addq	$16, %r14
	movq	%rcx, 8(%r9)
	cmpq	%r15, %r13
	jne	.Lhrdbf_2136
	movq	32(%rsp), %r13
.Lhrdbf_2148:
	movq	56(%rsp), %rax
	movq	64(%rsp), %rbx
	xorl	%edx, %edx
	leaq	1(%rax,%rbx), %rax
	divq	72(%rsp)
	movq	%rax, 40(%rsp)
	cmpq	%rbx, %rax
	jbe	.Lhrdbf_2128
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2125:
	xorl	%eax, %eax
.Lhrdbf_2121:
	addq	$120, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_2126:
	movq	64(%rsp), %rbx
	movq	%rbx, %rcx
	imulq	%rbx, %rcx
	cmpq	%rcx, 56(%rsp)
	jbe	.Lhrdbf_2127
	jmp	.Lhrdbf_2125
.Lhrdbf_2171:
	movq	$1, 40(%rsp)
.Lhrdbf_2128:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2137:
	movzbl	(%r10,%rax), %edx
	movb	%dl, 0(%rbp,%rax)
	addq	$1, %rax
	cmpq	$1024, %rax
	jne	.Lhrdbf_2137
	movq	40(%rsp), %rax
	testq	%rax, %rax
	je	.Lhrdbf_2138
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
.Lhrdbf_2141:
	movq	32(%rsp), %rbx
	cmpq	%rbx, 88(%rsp)
	je	.Lhrdbf_2173
	movzbl	100(%rsp), %eax
	movzwl	24(%rsp), %ebx
	movb	%al, (%r15)
	movzbl	102(%rsp), %eax
	movb	%al, 1(%r15)
	movq	64(%rsp), %rax
	movq	%rax, 8(%rsp)
.Lhrdbf_2140:
	movq	48(%rsp), %rax
	movq	16(%rsp), %rdi
	xorl	%r14d, %r14d
	salq	$4, %rax
	leaq	(%rdi,%rax), %rbp
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2143:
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
	jne	.Lhrdbf_2143
.Lhrdbf_2144:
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
	jne	.Lhrdbf_2141
	movq	40(%rsp), %rax
	movq	104(%rsp), %rbp
	movl	%ebx, 8(%rsp)
	cmpq	$1, %rax
	je	.Lhrdbf_2138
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
	jmp	.Lhrdbf_2145
.Lhrdbf_2151:
	movq	%rdx, %r12
.Lhrdbf_2145:
	leaq	-1(%r12), %rsi
	cmpq	%rbx, 56(%rsp)
	jbe	.Lhrdbf_2125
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
	jne	.Lhrdbf_2151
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
.Lhrdbf_2146:
	addq	40(%rsp), %rax
	movb	$0, 4(%rbp)
	movb	%sil, 5(%rbp)
	salq	$10, %rax
	movb	%cl, 6(%rbp)
	movb	%dl, 7(%rbp)
	jmp	.Lhrdbf_2121
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2172:
	jb	.Lhrdbf_2134
	jmp	.Lhrdbf_2132
.Lhrdbf_2173:
	movq	80(%rsp), %rax
	cmpq	%rax, 64(%rsp)
	jb	.Lhrdbf_2125
	movzbl	%ah, %ebx
	movb	%al, (%r15)
	movb	%bl, 1(%r15)
	movzwl	24(%rsp), %ebx
	testq	%rax, %rax
	jne	.Lhrdbf_2150
	movq	$0, 8(%rsp)
	jmp	.Lhrdbf_2144
.Lhrdbf_2150:
	movq	80(%rsp), %rax
	movq	%rax, 8(%rsp)
	jmp	.Lhrdbf_2140
.Lhrdbf_2138:
	movl	$4, %esi
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	movl	$1, %eax
	jmp	.Lhrdbf_2146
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
	je	.Lhrdbf_2179
	movq	%rsi, %rbp
	testq	%rsi, %rsi
	je	.Lhrdbf_2179
	cmpb	$0, 40(%rcx)
	movq	%rcx, %rbx
	je	.Lhrdbf_2179
	testw	%r14w, %r14w
	je	.Lhrdbf_2179
	movq	%r8, %r13
	testq	%r8, %r8
	je	.Lhrdbf_2179
	movl	%r11d, %r10d
	movq	%r10, %rax
	salq	$4, %rax
	cmpq	%r9, %rax
	ja	.Lhrdbf_2179
	movl	(%rsi), %eax
	movq	8(%rcx), %rdx
	cmpl	$1023, %eax
	jbe	.Lhrdbf_2179
	testl	$511, %eax
	jne	.Lhrdbf_2179
	subq	$512, %rdx
	cmpq	%rdx, %rax
	ja	.Lhrdbf_2179
	movq	%rdi, %r12
	leaq	(%rsi,%rax), %rdi
	cmpw	$3, (%rdi)
	jne	.Lhrdbf_2179
	cmpw	$1, 2(%rsi,%rax)
	jne	.Lhrdbf_2179
	leaq	128(%rsp), %rdx
	movl	$10, %esi
	movq	%r10, 16(%rsp)
	movl	%r11d, 8(%rsp)
	movq	$512, 120(%rsp)
	movq	%rdi, (%rsp)
	call .Lhrdbf_entry_hrdbf_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbf_2179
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
	jne	.Lhrdbf_2179
	movl	116(%rsp), %eax
	movl	%eax, %ecx
	movq	8(%rbx), %rax
	movl	%ecx, 36(%rsp)
	cmpl	$1023, %ecx
	jbe	.Lhrdbf_2179
	testl	$511, %ecx
	jne	.Lhrdbf_2179
	subq	$512, %rax
	movq	%rcx, 40(%rsp)
	cmpq	%rax, %rcx
	ja	.Lhrdbf_2179
	movq	16(%rsp), %r10
	movl	8(%rsp), %r11d
	movl	$1, %eax
	movl	$1, %esi
	movl	%eax, %ecx
	testq	%r10, %r10
	cmove	%eax, %r11d
	jmp	.Lhrdbf_2182
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2184:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.Lhrdbf_2183
.Lhrdbf_2182:
	movl	%esi, %edx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%edx, %r11d
	ja	.Lhrdbf_2184
.Lhrdbf_2183:
	movzwl	%r14w, %esi
	movl	$16, %edx
	movl	%ecx, %eax
	movl	$3, %r8d
	movl	%esi, 88(%rsp)
	cmpl	%edx, %ecx
	cmovb	%edx, %eax
	movl	$1, %edx
.Lhrdbf_2218:
	movl	$1, %ecx
	jmp	.Lhrdbf_2185
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2187:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.Lhrdbf_2186
.Lhrdbf_2185:
	movl	%edx, %edi
	sall	%cl, %edi
	subl	$1, %edi
	cmpl	%edi, %esi
	ja	.Lhrdbf_2187
	movl	%ecx, %edi
	leal	0(,%r8,4), %ecx
	subl	%edi, %ecx
	addl	%ecx, %ecx
	cmpl	$32, %ecx
	ja	.Lhrdbf_2186
	cmpl	%ecx, %eax
	ja	.Lhrdbf_2186
	movl	%edx, %r9d
	sall	%cl, %r9d
	subl	$1, %r9d
	cmpl	16(%rbx), %r9d
	jnb	.Lhrdbf_2258
.Lhrdbf_2186:
	cmpl	$6, %r8d
	je	.Lhrdbf_2179
	addl	$1, %r8d
	jmp	.Lhrdbf_2218
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2179:
	xorl	%eax, %eax
.Lhrdbf_2174:
	addq	$424, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_2258:
	movzwl	%r14w, %esi
	movl	%r8d, %eax
	movl	%ecx, 72(%rsp)
	leaq	8(%rsi), %r11
	leaq	(%rsi,%rax), %rcx
	movq	%rax, 56(%rsp)
	movq	%r11, 64(%rsp)
	cmpq	$488, %rcx
	ja	.Lhrdbf_2179
	cmpq	$500, %r11
	ja	.Lhrdbf_2179
	movl	$488, %eax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, 16(%rsp)
	testq	%r10, %r10
	je	.Lhrdbf_2220
	movq	%rax, %rcx
	xorl	%edx, %edx
	leaq	-1(%r10,%rax), %rax
	divq	%rcx
	xorl	%edx, %edx
	movq	%rax, (%rsp)
	movl	$500, %eax
	divq	%r11
	cmpq	(%rsp), %rax
	jb	.Lhrdbf_2179
.Lhrdbf_2188:
	movzwl	%r15w, %eax
	movq	%r13, %r9
	xorl	%ecx, %ecx
	addq	$4, %rax
	salq	$4, %rax
	leaq	(%rbx,%rax), %r11
	jmp	.Lhrdbf_2189
.Lhrdbf_2190:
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
.Lhrdbf_2189:
	cmpq	%r10, %rcx
	jb	.Lhrdbf_2190
	movl	$16, %r15d
	movl	$1, %ebx
.Lhrdbf_2191:
	cmpq	%r10, %rbx
	jnb	.Lhrdbf_2259
	movl	0(%r13,%r15), %r11d
	movq	8(%r13,%r15), %rdx
	movq	%r15, %r9
.Lhrdbf_2192:
	movl	-16(%r13,%r9), %eax
	movq	-8(%r13,%r9), %rcx
	movl	%edi, 8(%rsp)
	movl	%eax, 24(%rsp)
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2196:
	movzbl	(%rcx,%rax), %edi
	cmpb	%dil, (%rdx,%rax)
	jne	.Lhrdbf_2260
	addq	$1, %rax
	cmpq	%rax, %rsi
	ja	.Lhrdbf_2196
	xorl	%eax, %eax
	movl	8(%rsp), %edi
	cmpl	24(%rsp), %r11d
	setb	%al
.Lhrdbf_2198:
	testl	%eax, %eax
	je	.Lhrdbf_2193
	movdqu	-16(%r13,%r9), %xmm0
	movups	%xmm0, 0(%r13,%r9)
	subq	$16, %r9
	jne	.Lhrdbf_2192
.Lhrdbf_2193:
	addq	%r13, %r9
	addq	$1, %rbx
	addq	$16, %r15
	movl	%r11d, (%r9)
	movq	%rdx, 8(%r9)
	jmp	.Lhrdbf_2191
.Lhrdbf_2220:
	movq	$1, (%rsp)
	jmp	.Lhrdbf_2188
.Lhrdbf_2260:
	sbbl	%eax, %eax
	movl	8(%rsp), %edi
	shrl	$31, %eax
	jmp	.Lhrdbf_2198
.Lhrdbf_2259:
	movq	40(%rsp), %rcx
	xorl	%eax, %eax
	addq	$1024, %rcx
	movq	%rcx, 24(%rsp)
.Lhrdbf_2200:
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, (%r12,%rax)
	addq	$1, %rax
	cmpq	%rax, 24(%rsp)
	ja	.Lhrdbf_2200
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
.Lhrdbf_2201:
	cmpq	%r15, (%rsp)
	je	.Lhrdbf_2261
	cmpq	%r15, 48(%rsp)
	je	.Lhrdbf_2222
	movq	16(%rsp), %rax
	leaq	(%rax,%rbp), %r14
	movq	%r14, 8(%rsp)
.Lhrdbf_2202:
	movq	8(%rsp), %r9
	movq	%rdx, %rax
	leaq	512(%rdx), %r11
	movq	%r9, %rcx
	subq	%rbp, %rcx
	movq	%rcx, %rbx
	movq	%r9, %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2203:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %r11
	jne	.Lhrdbf_2203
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
	je	.Lhrdbf_2223
	movl	32(%rsp), %eax
	subl	$1024, %eax
.Lhrdbf_2204:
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
	je	.Lhrdbf_2210
	movq	8(%rsp), %rcx
	movq	96(%rsp), %rax
	movq	%rbp, %r9
	salq	$4, %r9
	salq	$4, %rcx
	leaq	(%rax,%rdx), %rbx
	addq	%r13, %r9
	leaq	0(%r13,%rcx), %rax
	movq	%rax, 8(%rsp)
.Lhrdbf_2209:
	movq	%rsi, 104(%rsp)
	movl	(%r9), %ebp
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2207:
	leal	0(,%rax,8), %ecx
	movq	%rbp, %rsi
	shrq	%cl, %rsi
	movb	%sil, 24(%rdx,%rax)
	addq	$1, %rax
	cmpl	%eax, %r8d
	ja	.Lhrdbf_2207
	movq	104(%rsp), %rsi
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2208:
	movq	8(%r9), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	jne	.Lhrdbf_2208
	addq	$16, %r9
	subq	%rsi, %rbx
	addq	56(%rsp), %rdx
	cmpq	%r9, 8(%rsp)
	jne	.Lhrdbf_2209
.Lhrdbf_2210:
	addl	$512, 32(%rsp)
	addq	$1, %r15
	movq	%r14, %rbp
	movq	%r11, %rdx
	jmp	.Lhrdbf_2201
.Lhrdbf_2223:
	orl	$-1, %eax
	jmp	.Lhrdbf_2204
.Lhrdbf_2222:
	movq	16(%rsp), %rax
	movq	%r10, 8(%rsp)
	leaq	(%rax,%rbp), %r14
	jmp	.Lhrdbf_2202
.Lhrdbf_2261:
	movq	24(%rsp), %rcx
	movq	(%rsp), %rax
	movq	%rcx, %rbx
	cmpq	$1, %rax
	jbe	.Lhrdbf_2212
	salq	$9, %rax
	leaq	(%rax,%rcx), %rbx
	leaq	(%r12,%rbx), %rdx
	leaq	512(%rdx), %rcx
	movq	%rdx, %rax
.Lhrdbf_2213:
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_2213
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
.Lhrdbf_2216:
	cmpq	%r11, %r15
	movq	%r14, %rcx
	leaq	(%r9,%rbp), %r8
	movq	%r9, %rdx
	cmove	%r10, %rcx
	salq	$4, %rcx
	leaq	-16(%r13,%rcx), %rdi
	xorl	%ecx, %ecx
.Lhrdbf_2215:
	movq	8(%rdi), %r9
	movzbl	(%r9,%rcx), %r9d
	movb	%r9b, 12(%r8,%rcx)
	addq	$1, %rcx
	cmpl	%ecx, 88(%rsp)
	ja	.Lhrdbf_2215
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
	jne	.Lhrdbf_2216
.Lhrdbf_2212:
	movq	40(%rsp), %rax
	movq	(%rsp), %rcx
	movl	%ebx, (%r12,%rax)
	xorl	%eax, %eax
	cmpq	$1, %rcx
	seta	%al
	addq	%rcx, %rax
	salq	$9, %rax
	addq	24(%rsp), %rax
	jmp	.Lhrdbf_2174
	.size	hrcdx_build, .-hrcdx_build
	.p2align 4
	.type	hrntx_file_rebuild, @function
hrntx_file_rebuild:
.Lhrdbf_entry_hrntx_file_rebuild:
	movq	(%rdi), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbf_2284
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
	je	.Lhrdbf_2264
	movq	48(%rbx), %rax
	movq	32(%rdi), %rdi
	movq	$512, 56(%rsp)
	cmpq	$2047, %rax
	jbe	.Lhrdbf_2312
	testl	$511, %eax
	jne	.Lhrdbf_2312
	movl	(%rdi), %edx
	cmpl	$1023, %edx
	jbe	.Lhrdbf_2312
	testl	$511, %edx
	jne	.Lhrdbf_2312
	subq	$512, %rax
	cmpq	%rax, %rdx
	jbe	.Lhrdbf_2315
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2312:
	movl	$1, %r8d
.Lhrdbf_2262:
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
.Lhrdbf_2264:
	movzwl	18(%rdx), %edx
	testl	%ebp, %ebp
	jne	.Lhrdbf_2275
	movl	$4, %r8d
	testw	%dx, %dx
	je	.Lhrdbf_2262
	movq	$1, 16(%rsp)
	movq	$2048, 8(%rsp)
.Lhrdbf_2276:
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
	jbe	.Lhrdbf_2311
	testq	%r13, %r13
	je	.Lhrdbf_2311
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
	jbe	.Lhrdbf_2278
	testq	%r14, %r14
	je	.Lhrdbf_2278
	movq	(%rbx), %rsi
	movq	%r15, %r9
	movq	%r14, %r8
	movq	%r12, %rcx
	movq	%rbx, %rdx
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrntx_build
	movq	%rax, %r15
	testq	%rax, %rax
	jne	.Lhrdbf_2280
	movl	$11, %r8d
	movq	8(%rsp), %rsi
	movq	%r13, %rdi
	movq	%r15, %rdx
	movq	%r8, %rax
.Lhrdbf_2314:
	syscall
	movq	24(%rsp), %rsi
	movq	%r8, %rax
	subq	(%rsp), %rsi
	movq	%r14, %rdi
	addq	16(%rsp), %rsi
	syscall
	movl	$1, %r8d
	jmp	.Lhrdbf_2262
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2275:
	movzwl	%dx, %ecx
	leal	-1(%rbp,%rdx), %eax
	xorl	%edx, %edx
	movl	$4, %r8d
	divq	%rcx
	cmpq	%rcx, %rax
	ja	.Lhrdbf_2262
	cmpq	$1, %rax
	jbe	.Lhrdbf_2277
	leaq	2(%rax), %rdx
	addq	$9, %rax
	salq	$10, %rdx
	shrq	$3, %rax
	movq	%rdx, 8(%rsp)
	movq	%rax, 16(%rsp)
	jmp	.Lhrdbf_2276
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2278:
	movq	8(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r13, %rdi
	syscall
	movl	$8, %r8d
	jmp	.Lhrdbf_2262
.Lhrdbf_2269:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r14, %rdi
	movq	16(%rsp), %rsi
	syscall
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2311:
	movl	$8, %r8d
	jmp	.Lhrdbf_2262
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2284:
	movl	$6, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2315:
	leaq	(%rdi,%rdx), %r13
	movl	$10, %esi
	leaq	64(%rsp), %rdx
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrdbf_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbf_2312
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
	jne	.Lhrdbf_2312
	movl	52(%rsp), %ecx
	movq	%rcx, %rax
	cmpl	$1023, %ecx
	jbe	.Lhrdbf_2312
	andl	$511, %eax
	movl	%eax, 8(%rsp)
	jne	.Lhrdbf_2312
	movq	48(%rbx), %rax
	subq	$1024, %rax
	cmpq	%rcx, %rax
	jb	.Lhrdbf_2312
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
	jnb	.Lhrdbf_2311
	testq	%rax, %rax
	je	.Lhrdbf_2311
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
	jbe	.Lhrdbf_2269
	testq	%r13, %r13
	je	.Lhrdbf_2269
	movq	32(%rbx), %rsi
	movq	%r15, %r9
	movq	%r13, %r8
	movq	%r12, %rcx
	movq	%rbx, %rdx
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrcdx_build
	movq	%rax, %r15
	testq	%rax, %rax
	jne	.Lhrdbf_2271
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r14, %rdi
	movq	%r15, %rdx
	movq	%r8, %rax
.Lhrdbf_2313:
	syscall
	movq	24(%rsp), %rsi
	movq	%r8, %rax
	movq	%r13, %rdi
	syscall
	jmp	.Lhrdbf_2312
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2277:
	movq	$1, 16(%rsp)
	addq	$1, %rax
	salq	$10, %rax
	movq	%rax, 8(%rsp)
	jmp	.Lhrdbf_2276
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2280:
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
	jne	.Lhrdbf_2316
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2282
	movq	48(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_2282:
	movq	40(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2283
	movq	56(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_2283:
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
	jmp	.Lhrdbf_2262
.Lhrdbf_2316:
	movl	$11, %r8d
	movq	8(%rsp), %rsi
	movq	%r13, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.Lhrdbf_2314
.Lhrdbf_2271:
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
	je	.Lhrdbf_2272
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r14, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.Lhrdbf_2313
.Lhrdbf_2272:
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2273
	movq	48(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_2273:
	movq	40(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2274
	movq	56(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_2274:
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
	jmp	.Lhrdbf_2262
	.size	hrntx_file_rebuild, .-hrntx_file_rebuild
	.section	.rodata
	.align 8
.Lhrdbf_C79:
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
	imulq	$41568, %rbp, %rdi
	cmpq	$0, hrdbf_wa_tab+33192(%rdi)
	je	.Lhrdbf_2317
	leaq	hrdbf_wa_tab(%rdi), %rbx
	addq	$hrdbf_wa_tab+33192, %rdi
	movq	%rbx, %rsi
	call .Lhrdbf_entry_hrntx_file_rebuild
	testl	%eax, %eax
	jne	.Lhrdbf_2328
	movl	33216(%rbx), %ecx
	movq	24(%rbx), %rsi
	movq	%rcx, 33264(%rbx)
	testq	%rcx, %rcx
	je	.Lhrdbf_2320
	movq	33208(%rbx), %rdi
	xorl	%eax, %eax
	jmp	.Lhrdbf_2322
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2321:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbf_2320
.Lhrdbf_2322:
	movl	(%rdi,%rax,8), %edx
	cmpq	%rsi, %rdx
	jne	.Lhrdbf_2321
	imulq	$41568, %rbp, %rbp
	movq	%rax, hrdbf_wa_tab+33264(%rbp)
.Lhrdbf_2320:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	jmp .Lhrdbf_entry_hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2317:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_2328:
	movl	$.Lhrdbf_C79, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_rebuild_index, .-hrdbf_app_rebuild_index
	.section	.rodata
.Lhrdbf_C80:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,108,117,115,104,32,102,97,105,108,101,100,10,0
.Lhrdbf_C81:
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
	imulq	$41568, %rbx, %rsi
	movl	hrdbf_wa_tab+33256(%rsi), %eax
	leaq	33192(%rsi), %r12
	leaq	hrdbf_wa_tab+33192(%rsi), %rbp
	testl	%eax, %eax
	je	.Lhrdbf_2330
	cmpq	$0, hrdbf_wa_tab+33224(%rsi)
	je	.Lhrdbf_2330
	cmpq	$0, hrdbf_wa_tab+33240(%rsi)
	je	.Lhrdbf_2330
	addq	$hrdbf_wa_tab+37392, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_flush.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_2346
.Lhrdbf_2330:
	imulq	$41568, %rbx, %r8
	movq	$0, hrdbf_wa_tab(%r12)
	movq	$0, 8(%rbp)
	movq	$0, 16(%rbp)
	addq	$hrdbf_wa_tab, %r8
	movq	$0, 24(%rbp)
	xorl	%ebp, %ebp
	movq	33224(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2331
	movq	33240(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	movl	$7, %ebp
	testq	%rax, %rax
	js	.Lhrdbf_2331
	movq	$0, 33224(%r8)
	xorl	%ebp, %ebp
	movq	$0, 33240(%r8)
.Lhrdbf_2331:
	imulq	$41568, %rbx, %rbx
	addq	$hrdbf_wa_tab, %rbx
	movq	33232(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2332
	movq	33248(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2333
	movq	$0, 33232(%rbx)
	movq	$0, 33248(%rbx)
.Lhrdbf_2332:
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$41568, %r10, %r10
	addq	$hrdbf_wa_tab, %r10
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrdbf_file_close
	movb	$0, 37392(%r10)
	movq	$0, 33264(%r10)
	orl	%ebp, %eax
	movq	$0, 33272(%r10)
	movq	$0, 41488(%r10)
	movq	$0, 41560(%r10)
	jne	.Lhrdbf_2335
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
.Lhrdbf_2346:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2333:
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$41568, %r10, %r10
	addq	$hrdbf_wa_tab, %r10
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrdbf_file_close
	movb	$0, 37392(%r10)
	movq	$0, 33264(%r10)
	movq	$0, 33272(%r10)
	movq	$0, 41488(%r10)
	movq	$0, 41560(%r10)
.Lhrdbf_2335:
	movl	$.Lhrdbf_C81, %edi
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
.Lhrdbf_2348:
	movl	%ebx, hrdbf_wa_cur(%rip)
	addl	$1, %ebx
	call .Lhrdbf_entry_hrdbf_app_close
	cmpl	$8, %ebx
	jne	.Lhrdbf_2348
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
	ja	.Lhrdbf_2352
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_2354
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2353:
	movzbl	(%rdi,%rax), %edx
	addq	$1, %rax
	movb	%dl, hrdbf_app_stage-1(%rax)
	cmpq	%rax, %rsi
	jne	.Lhrdbf_2353
.Lhrdbf_2354:
	movq	%rsi, hrdbf_app_stage_len(%rip)
	movl	$1, hrdbf_app_stage_set(%rip)
	ret
.Lhrdbf_2352:
	movl	$.Lhrdbf_C75, %edi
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
.Lhrdbf_C82:
	.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,32,111,117,116,115,105,100,101,32,116,104,101,32,56,32,115,117,112,112,111,114,116,101,100,32,119,111,114,107,97,114,101,97,115,10,0
	.align 8
.Lhrdbf_C83:
	.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,32,48,32,119,105,116,104,32,97,108,108,32,56,32,115,117,112,112,111,114,116,101,100,32,119,111,114,107,97,114,101,97,115,32,111,112,101,110,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_select
	.type	hrdbf_app_select, @function
hrdbf_app_select:
.Lhrdbf_entry_hrdbf_app_select:
	endbr64
	testq	%rdi, %rdi
	jne	.Lhrdbf_2363
	movl	$hrdbf_wa_tab+40, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2365:
	cmpb	$0, (%rax)
	je	.Lhrdbf_2364
	addl	$1, %edi
	addq	$41568, %rax
	cmpl	$8, %edi
	jne	.Lhrdbf_2365
	movl	$.Lhrdbf_C83, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2363:
	leaq	-1(%rdi), %rax
	cmpq	$7, %rax
	ja	.Lhrdbf_2371
	subl	$1, %edi
.Lhrdbf_2364:
	movl	%edi, hrdbf_wa_cur(%rip)
	ret
.Lhrdbf_2371:
	movl	$.Lhrdbf_C82, %edi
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
	jmp	.Lhrdbf_2378
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2373:
	addl	$1, %r10d
	addq	$41568, %rcx
	cmpl	$8, %r10d
	je	.Lhrdbf_2385
.Lhrdbf_2378:
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.Lhrdbf_2373
	cmpq	%rsi, hrdbf_wa_tab+41560(%rcx)
	jne	.Lhrdbf_2373
	testq	%rsi, %rsi
	je	.Lhrdbf_2374
	xorl	%edx, %edx
	jmp	.Lhrdbf_2377
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2386:
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	je	.Lhrdbf_2374
.Lhrdbf_2377:
	movzbl	(%rdi,%rdx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	cmpb	%al, hrdbf_wa_tab+41496(%rdx,%rcx)
	je	.Lhrdbf_2386
	cmpq	%rsi, %rdx
	jne	.Lhrdbf_2373
.Lhrdbf_2374:
	leal	1(%r10), %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2385:
	xorl	%eax, %eax
	ret
	.size	hrdbf_app_alias_area, .-hrdbf_app_alias_area
	.section	.rodata
	.align 8
.Lhrdbf_C84:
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
	je	.Lhrdbf_2389
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	ret
.Lhrdbf_2389:
	movl	$.Lhrdbf_C84, %edi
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
	je	.Lhrdbf_2390
	movl	hrdbf_wa_cur(%rip), %edx
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	leaq	1(%rdx), %rax
.Lhrdbf_2390:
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
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	setne	%al
	movzbl	%al, %eax
	ret
	.size	hrdbf_app_used, .-hrdbf_app_used
	.section	.rodata
.Lhrdbf_C85:
	.string	""
	.section	.rodata
	.align 8
.Lhrdbf_C86:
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
	jne	.Lhrdbf_2398
	movl	%eax, %edi
	imulq	$41568, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	jne	.Lhrdbf_2405
.Lhrdbf_2403:
	xorl	%esi, %esi
	movl	$.Lhrdbf_C85, %edi
.Lhrdbf_2400:
	call	*%rdx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.Lhrdbf_2406
	movl	$4, %eax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2398:
	subq	$1, %rdi
	cmpq	$7, %rdi
	ja	.Lhrdbf_2403
	imulq	$41568, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_2403
.Lhrdbf_2405:
	movq	41560(%rdi), %rsi
	addq	$41496, %rdi
	jmp	.Lhrdbf_2400
.Lhrdbf_2406:
	movl	$.Lhrdbf_C86, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_alias, .-hrdbf_app_alias
	.p2align 4
	.globl	hrdbf_app_setdel
	.type	hrdbf_app_setdel, @function
hrdbf_app_setdel:
.Lhrdbf_entry_hrdbf_app_setdel:
	endbr64
	movslq	hrdbf_app_set_del(%rip), %rax
	testq	%rdi, %rdi
	js	.Lhrdbf_2407
	setne	%dl
	movzbl	%dl, %edx
	movl	%edx, hrdbf_app_set_del(%rip)
.Lhrdbf_2407:
	ret
	.size	hrdbf_app_setdel, .-hrdbf_app_setdel
	.section	.rodata
	.align 8
.Lhrdbf_C87:
	.byte 104,98,99,58,32,83,69,84,32,68,69,76,69,84,69,68,32,79,78,32,119,105,116,104,32,97,110,32,97,99,116,105,118,101,32,105,110,100,101,120,32,111,114,100,101,114,32,105,115,32,111,117,116,115,105,100,101,32,116,104,101,32,97,100,109,105,116,116,101,100,32,115,117,98,115,101,116,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_top
	.type	hrdbf_app_top, @function
hrdbf_app_top:
.Lhrdbf_entry_hrdbf_app_top:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rdi
	je	.Lhrdbf_2422
	movl	hrdbf_app_set_del(%rip), %r8d
	movl	$0, 33272(%rdi)
	testl	%r8d, %r8d
	jne	.Lhrdbf_2423
	cmpq	$0, 33192(%rdi)
	je	.Lhrdbf_2418
	movl	33276(%rdi), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_2419
.Lhrdbf_2418:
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
.Lhrdbf_2419:
	movq	$0, 33264(%rdi)
	call .Lhrdbf_entry_hrdbf_app_order_sync
	movl	33216(%rdi), %eax
	testl	%eax, %eax
	sete	38(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2423:
	cmpq	$0, 33192(%rdi)
	je	.Lhrdbf_2412
	movl	33276(%rdi), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_2413
.Lhrdbf_2412:
	imulq	$41568, %rax, %rcx
	movl	hrdbf_wa_tab+16(%rcx), %edi
	testq	%rdi, %rdi
	je	.Lhrdbf_2420
	movzwl	hrdbf_wa_tab+32(%rcx), %edx
	movzwl	hrdbf_wa_tab+34(%rcx), %r8d
	addq	hrdbf_wa_tab(%rcx), %rdx
	movl	$1, %ecx
	jmp	.Lhrdbf_2415
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2416:
	leaq	1(%rcx), %rsi
	addq	%r8, %rdx
	cmpq	%rdi, %rcx
	je	.Lhrdbf_2424
	movq	%rsi, %rcx
.Lhrdbf_2415:
	cmpb	$42, (%rdx)
	je	.Lhrdbf_2416
	cmpq	%rdi, %rcx
	seta	%dl
.Lhrdbf_2414:
	imulq	$41568, %rax, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movb	%dl, hrdbf_wa_tab+39(%rax)
	movb	%dl, hrdbf_wa_tab+38(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2424:
	cmpq	%rcx, %rsi
	movq	%rsi, %rcx
	seta	%dl
	jmp	.Lhrdbf_2414
.Lhrdbf_2420:
	movl	$1, %edx
	movl	$1, %ecx
	jmp	.Lhrdbf_2414
.Lhrdbf_2422:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2413:
	movl	$.Lhrdbf_C87, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_top, .-hrdbf_app_top
	.p2align 4
	.globl	hrdbf_app_bottom
	.type	hrdbf_app_bottom, @function
hrdbf_app_bottom:
.Lhrdbf_entry_hrdbf_app_bottom:
	endbr64
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$41568, %rdi, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.Lhrdbf_2440
	movl	$0, 33272(%rax)
	movl	hrdbf_app_set_del(%rip), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_2441
	cmpq	$0, 33192(%rax)
	je	.Lhrdbf_2432
	movl	33276(%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbf_2432
	movl	33216(%rax), %r8d
	xorl	%ecx, %ecx
	leal	-1(%r8), %edx
	testl	%r8d, %r8d
	cmove	%rcx, %rdx
	movq	%rdx, 33264(%rax)
	call .Lhrdbf_entry_hrdbf_app_order_sync
	testl	%r8d, %r8d
	sete	%al
	imulq	$41568, %rdi, %rdi
	movb	%al, hrdbf_wa_tab+38(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2432:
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
.Lhrdbf_2441:
	cmpq	$0, 33192(%rax)
	je	.Lhrdbf_2428
	movl	33276(%rax), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_2442
.Lhrdbf_2428:
	imulq	$41568, %rdi, %rax
	movl	hrdbf_wa_tab+16(%rax), %r9d
	leaq	hrdbf_wa_tab(%rax), %rdx
	movq	%r9, %rcx
	jmp	.Lhrdbf_2430
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2444:
	movzwl	34(%rdx), %eax
	movzwl	32(%rdx), %r8d
	leaq	-1(%rcx), %rsi
	imulq	%rsi, %rax
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%r8)
	jne	.Lhrdbf_2443
	movq	%rsi, %rcx
.Lhrdbf_2430:
	testq	%rcx, %rcx
	jne	.Lhrdbf_2444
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
.Lhrdbf_2443:
	imulq	$41568, %rdi, %rdi
	xorl	%eax, %eax
	movq	%rcx, 24(%rdx)
	movb	$0, 39(%rdx)
	movb	%al, hrdbf_wa_tab+38(%rdi)
	ret
.Lhrdbf_2440:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2442:
	movl	$.Lhrdbf_C87, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_bottom, .-hrdbf_app_bottom
	.p2align 4
	.globl	hrdbf_app_skip
	.type	hrdbf_app_skip, @function
hrdbf_app_skip:
.Lhrdbf_entry_hrdbf_app_skip:
	endbr64
	movl	hrdbf_wa_cur(%rip), %r9d
	movq	%rdi, %rsi
	imulq	$41568, %r9, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.Lhrdbf_2487
	movl	hrdbf_app_set_del(%rip), %r8d
	movl	$0, 33272(%rax)
	testl	%r8d, %r8d
	jne	.Lhrdbf_2488
	cmpq	$0, 33192(%rax)
	je	.Lhrdbf_2460
	movl	33276(%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbf_2460
	testq	%rdi, %rdi
	je	.Lhrdbf_2445
	movb	$0, 38(%rax)
	jle	.Lhrdbf_2462
	movl	33216(%rax), %edx
	movq	33264(%rax), %rcx
	movq	%rdx, %rdi
	subq	33264(%rax), %rdi
	addq	%rsi, %rcx
	cmpq	%rsi, %rdi
	cmovnb	%rcx, %rdx
	movq	%rdx, 33264(%rax)
.Lhrdbf_2464:
	jmp .Lhrdbf_entry_hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2460:
	imulq	$41568, %r9, %rdi
	addq	$hrdbf_wa_tab, %rdi
	jmp .Lhrdbf_entry_hrdbf_skip
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2488:
	cmpq	$0, 33192(%rax)
	je	.Lhrdbf_2448
	movl	33276(%rax), %edi
	testl	%edi, %edi
	jne	.Lhrdbf_2489
.Lhrdbf_2448:
	testq	%rsi, %rsi
	jne	.Lhrdbf_2490
.Lhrdbf_2445:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2490:
	imulq	$41568, %r9, %rdx
	movq	%rsi, %r8
	addq	$hrdbf_wa_tab, %rdx
	movb	$0, 38(%rdx)
	testq	%rsi, %rsi
	jle	.Lhrdbf_2450
	movl	16(%rdx), %edi
	movq	24(%rdx), %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2468:
	cmpq	%rcx, %rdi
	jnb	.Lhrdbf_2451
	jmp	.Lhrdbf_2491
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2493:
	movzwl	34(%rdx), %eax
	imulq	%rsi, %rax
	movzwl	32(%rdx), %esi
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%rsi)
	jne	.Lhrdbf_2492
.Lhrdbf_2451:
	movq	%rcx, %rsi
	addq	$1, %rcx
	cmpq	%rcx, %rdi
	jnb	.Lhrdbf_2493
	imulq	$41568, %r9, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movb	$1, hrdbf_wa_tab+39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2462:
	movq	%rdi, %rcx
	movq	33264(%rax), %rdx
	negq	%rcx
	cmpq	%rcx, %rdx
	jnb	.Lhrdbf_2465
	movq	$0, 33264(%rax)
	movb	$1, 38(%rax)
	jmp	.Lhrdbf_2464
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2492:
	movq	%rcx, 24(%rdx)
	subq	$1, %r8
	jne	.Lhrdbf_2468
.Lhrdbf_2485:
	movb	$0, 39(%rdx)
	ret
.Lhrdbf_2465:
	addq	%rdi, %rdx
	movq	%rdx, 33264(%rax)
	jmp	.Lhrdbf_2464
.Lhrdbf_2450:
	movl	16(%rdx), %edi
	movq	24(%rdx), %rcx
	negq	%rsi
	leal	1(%rdi), %r10d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2466:
	cmpq	%r10, %rcx
	cmova	%r10, %rcx
	jmp	.Lhrdbf_2457
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2454:
	movzwl	34(%rdx), %eax
	subq	$2, %r8
	imulq	%r8, %rax
	movzwl	32(%rdx), %r8d
	addq	(%rdx), %rax
	cmpb	$42, (%rax,%r8)
	jne	.Lhrdbf_2494
.Lhrdbf_2457:
	movq	%rcx, %r8
	subq	$1, %rcx
	jne	.Lhrdbf_2454
	movl	%edi, %edx
	testq	%rdx, %rdx
	je	.Lhrdbf_2470
	imulq	$41568, %r9, %rcx
	leaq	1(%rdx), %r8
	movzwl	hrdbf_wa_tab+32(%rcx), %eax
	movzwl	hrdbf_wa_tab+34(%rcx), %esi
	addq	hrdbf_wa_tab(%rcx), %rax
	movl	$1, %ecx
	jmp	.Lhrdbf_2456
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2459:
	leaq	1(%rcx), %rdi
	addq	%rsi, %rax
	cmpq	%rcx, %rdx
	je	.Lhrdbf_2471
	movq	%rdi, %rcx
.Lhrdbf_2456:
	cmpb	$42, (%rax)
	je	.Lhrdbf_2459
.Lhrdbf_2455:
	imulq	$41568, %r9, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movl	$1, %ecx
	movw	%cx, hrdbf_wa_tab+38(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2494:
	movq	%rcx, 24(%rdx)
	subq	$1, %rsi
	jne	.Lhrdbf_2466
	jmp	.Lhrdbf_2485
.Lhrdbf_2491:
	imulq	$41568, %r9, %r9
	movb	$1, hrdbf_wa_tab+39(%r9)
	ret
.Lhrdbf_2470:
	movl	$1, %ecx
	jmp	.Lhrdbf_2455
.Lhrdbf_2471:
	movq	%r8, %rcx
	jmp	.Lhrdbf_2455
.Lhrdbf_2487:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2489:
	movl	$.Lhrdbf_C87, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_skip, .-hrdbf_app_skip
	.section	.rodata
	.align 8
.Lhrdbf_C88:
	.byte 104,98,99,58,32,67,68,88,32,100,105,114,101,99,116,32,99,104,97,114,97,99,116,101,114,32,107,101,121,32,102,105,101,108,100,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,60,61,50,52,48,10,0
	.align 8
.Lhrdbf_C89:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,114,101,97,100,45,111,110,108,121,32,111,112,101,110,32,114,101,106,101,99,116,101,100,32,40,115,117,98,115,101,116,44,32,102,111,114,109,97,116,44,32,68,66,70,32,109,105,115,109,97,116,99,104,44,32,115,105,122,101,32,111,114,32,73,47,79,41,10,0
	.align 8
.Lhrdbf_C90:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,105,108,101,110,97,109,101,32,108,101,110,103,116,104,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbf_C91:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,105,108,101,110,97,109,101,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.align 8
.Lhrdbf_C92:
	.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,111,110,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,109,97,105,110,116,101,110,97,110,99,101,41,10,0
	.align 8
.Lhrdbf_C93:
	.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,112,114,101,115,101,110,116,32,98,117,116,32,110,111,116,32,97,100,109,105,116,116,101,100,32,40,111,110,101,32,116,97,103,44,32,115,117,98,115,101,116,44,32,115,105,122,101,32,111,114,32,102,111,114,109,97,116,41,10,0
	.align 8
.Lhrdbf_C94:
	.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
	.align 8
.Lhrdbf_C95:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
	.align 8
.Lhrdbf_C96:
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
	imulq	$41568, %r8, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_2557
	leaq	-1(%rsi), %rax
	movq	%rsi, %rbx
	cmpq	$4090, %rax
	ja	.Lhrdbf_2558
	xorl	%edx, %edx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2497:
	movzbl	(%rdi,%rax), %ecx
	testb	%cl, %cl
	je	.Lhrdbf_2559
	movb	%cl, (%rsp,%rax)
	addq	$1, %rax
	cmpb	$47, %cl
	cmove	%rax, %rdx
	cmpq	%rbx, %rax
	jne	.Lhrdbf_2497
	movq	%rbx, %rax
	xorl	%ecx, %ecx
	cmpq	%rbx, %rdx
	jnb	.Lhrdbf_2500
	movl	$1, %esi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2502:
	cmpb	$46, (%rdi,%rdx)
	cmove	%rdx, %rax
	cmove	%esi, %ecx
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	jne	.Lhrdbf_2502
.Lhrdbf_2500:
	imulq	$41568, %r8, %r10
	movl	hrdbf_wa_tab+33280(%r10), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_2560
.Lhrdbf_2503:
	imulq	$41568, %r8, %rax
	leaq	hrdbf_wa_tab(%rax), %rdx
	movl	hrdbf_wa_tab+41492(%rax), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_2561
	cmpq	$0, 33192(%rdx)
	jne	.Lhrdbf_2562
	testl	%ecx, %ecx
	je	.Lhrdbf_2563
.Lhrdbf_2514:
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
	je	.Lhrdbf_2516
	movl	$11, %r8d
	movq	33240(%r10), %rsi
	xorl	%edx, %edx
	movq	%r12, %rdi
	movq	%r8, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2564
	movq	33232(%r10), %rdi
	movq	$0, 33224(%r10)
	movq	$0, 33240(%r10)
	testq	%rdi, %rdi
	je	.Lhrdbf_2521
	movq	33248(%r10), %rsi
	movq	%r8, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2524
.Lhrdbf_2556:
	movq	$0, 33232(%r10)
	movq	$0, 33248(%r10)
.Lhrdbf_2521:
	movl	%r9d, %ecx
	movq	%r10, %rdx
	movq	%rsp, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_open.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_2565
	movl	hrdbf_wa_cur(%rip), %esi
	xorl	%eax, %eax
	imulq	$41568, %rsi, %rcx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2525:
	movzbl	(%rsp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+37392(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %rbx
	jne	.Lhrdbf_2525
	imulq	$41568, %rsi, %rsi
	movl	$1, hrdbf_wa_tab+33276(%rsi)
	call .Lhrdbf_entry_hrdbf_app_top
.Lhrdbf_2554:
	addq	$4104, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2560:
	cmpq	%rax, hrdbf_wa_tab+37384(%r10)
	jne	.Lhrdbf_2503
	testq	%rax, %rax
	je	.Lhrdbf_2504
	movl	$1, %r11d
	xorl	%esi, %esi
	xorl	%r13d, %r13d
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2507:
	movzbl	(%rdi,%rsi), %edx
	leal	-97(%rdx), %r12d
	leal	-32(%rdx), %ebp
	cmpb	$26, %r12b
	cmovb	%ebp, %edx
	cmpb	%dl, hrdbf_wa_tab+33284(%r10,%rsi)
	cmovne	%r13d, %r11d
	addq	$1, %rsi
	cmpq	%rax, %rsi
	jne	.Lhrdbf_2507
	testl	%r11d, %r11d
	je	.Lhrdbf_2503
.Lhrdbf_2504:
	imulq	$41568, %r8, %rdx
	movl	hrdbf_wa_tab+41488(%rdx), %eax
	addq	$hrdbf_wa_tab, %rdx
	cmpl	$1, %eax
	je	.Lhrdbf_2566
	cmpl	$2, %eax
	je	.Lhrdbf_2567
	cmpl	$3, %eax
	je	.Lhrdbf_2568
	cmpl	$4, %eax
	jne	.Lhrdbf_2503
	movl	$.Lhrdbf_C94, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2563:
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
	jmp	.Lhrdbf_2514
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2564:
	movq	33232(%r10), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2524
	movq	33248(%r10), %rsi
	movq	%r8, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2524
	movq	$0, 33232(%r10)
	movl	$.Lhrdbf_C89, %edi
	movq	$0, 33248(%r10)
.Lhrdbf_2519:
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2516:
	movq	33232(%r10), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2521
	movq	33248(%r10), %rsi
	movl	$11, %eax
	movq	%r12, %rdx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_2556
.Lhrdbf_2524:
	movl	$.Lhrdbf_C89, %edi
	jmp	.Lhrdbf_2519
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2566:
	movl	$1, 33276(%rdx)
	call .Lhrdbf_entry_hrdbf_app_top
	jmp	.Lhrdbf_2554
.Lhrdbf_2559:
	movl	$.Lhrdbf_C91, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2567:
	movl	$.Lhrdbf_C92, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2558:
	movl	$.Lhrdbf_C90, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2565:
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$41568, %rdx, %rdx
	cmpl	$0, hrdbf_wa_tab+33280(%rdx)
	je	.Lhrdbf_2524
	cmpl	$3, %eax
	jne	.Lhrdbf_2524
	movl	$.Lhrdbf_C88, %edi
	jmp	.Lhrdbf_2519
.Lhrdbf_2561:
	movl	$.Lhrdbf_C95, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2568:
	movl	$.Lhrdbf_C93, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2557:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2562:
	movl	$.Lhrdbf_C96, %edi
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
	imulq	$41568, %rbx, %rsi
	cmpb	$0, hrdbf_wa_tab+40(%rsi)
	je	.Lhrdbf_2589
	leaq	hrdbf_wa_tab(%rsi), %rax
	leaq	33192(%rsi), %r12
	movl	33256(%rax), %edx
	leaq	hrdbf_wa_tab+33192(%rsi), %rbp
	testl	%edx, %edx
	je	.Lhrdbf_2571
	cmpq	$0, 33224(%rax)
	je	.Lhrdbf_2571
	cmpq	$0, 33240(%rax)
	je	.Lhrdbf_2571
	addq	$hrdbf_wa_tab+37392, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_flush.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_2590
.Lhrdbf_2571:
	imulq	$41568, %rbx, %r8
	movq	$0, hrdbf_wa_tab(%r12)
	movq	$0, 8(%rbp)
	movq	$0, 16(%rbp)
	addq	$hrdbf_wa_tab, %r8
	movq	$0, 24(%rbp)
	movq	33224(%r8), %r10
	testq	%r10, %r10
	je	.Lhrdbf_2572
	movl	$11, %r9d
	movq	33240(%r8), %rsi
	xorl	%edx, %edx
	movq	%r10, %rdi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2573
	movq	33232(%r8), %rdi
	movq	$0, 33224(%r8)
	movq	$0, 33240(%r8)
	testq	%rdi, %rdi
	je	.Lhrdbf_2591
	movq	33248(%r8), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2579
.Lhrdbf_2588:
	movq	$0, 33232(%r8)
	movl	hrdbf_wa_cur(%rip), %ebx
	movq	$0, 33248(%r8)
.Lhrdbf_2578:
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
.Lhrdbf_2573:
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2579
	movq	33248(%r8), %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2579
	movq	$0, 33232(%r8)
	movq	$0, 33248(%r8)
.Lhrdbf_2579:
	movl	$.Lhrdbf_C73, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2572:
	movq	33232(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2578
	movq	33248(%r8), %rsi
	movl	$11, %eax
	movq	%r10, %rdx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_2588
	jmp	.Lhrdbf_2579
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2591:
	movl	hrdbf_wa_cur(%rip), %ebx
	jmp	.Lhrdbf_2578
.Lhrdbf_2590:
	movl	$.Lhrdbf_C80, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2589:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_order_clear, .-hrdbf_app_order_clear
	.p2align 4
	.globl	hrdbf_app_set_found
	.type	hrdbf_app_set_found, @function
hrdbf_app_set_found:
.Lhrdbf_entry_hrdbf_app_set_found:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2594
	xorl	%eax, %eax
	testq	%rdi, %rdi
	setne	%al
	movl	%eax, 33272(%rdx)
	ret
.Lhrdbf_2594:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_set_found, .-hrdbf_app_set_found
	.p2align 4
	.globl	hrdbf_app_found
	.type	hrdbf_app_found, @function
hrdbf_app_found:
.Lhrdbf_entry_hrdbf_app_found:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2597
	movl	33272(%rdx), %eax
	ret
.Lhrdbf_2597:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_found, .-hrdbf_app_found
	.section	.rodata
	.align 8
.Lhrdbf_C97:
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
	imulq	$41568, %rbp, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_2605
	leaq	hrdbf_wa_tab(%rax), %rbx
	cmpq	$0, 33192(%rbx)
	je	.Lhrdbf_2600
	movl	33276(%rbx), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_2600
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
	call .Lhrdbf_entry_hrntx_seek
	movl	%eax, %eax
	movq	%rax, 33264(%rbx)
	movl	12(%rsp), %eax
	movl	%eax, 33272(%rbx)
	call .Lhrdbf_entry_hrdbf_app_order_sync
	movl	33280(%rbx), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.Lhrdbf_2602
	movl	33216(%rbx), %eax
	testl	%eax, %eax
	sete	%al
.Lhrdbf_2602:
	imulq	$41568, %rbp, %rbp
	movb	%al, hrdbf_wa_tab+38(%rbp)
	movslq	12(%rsp), %rax
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_2600:
	movl	$.Lhrdbf_C97, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2605:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_seek, .-hrdbf_app_seek
	.section	.rodata
	.align 8
.Lhrdbf_C98:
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
	imulq	$41568, %rsi, %rcx
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.Lhrdbf_2644
	leaq	hrdbf_wa_tab(%rcx), %r8
	cmpq	$0, 33192(%r8)
	je	.Lhrdbf_2608
	movl	33276(%r8), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbf_2608
	movq	%rdx, %r12
	movzbl	%al, %edx
	leal	-2(%rdx), %r9d
	andl	$-3, %r9d
	je	.Lhrdbf_2645
	testl	%edx, %edx
	je	.Lhrdbf_2623
	cmpl	$9, %edx
	je	.Lhrdbf_2623
	cmpl	$5, %edx
	je	.Lhrdbf_2646
	cmpl	$12, %edx
	je	.Lhrdbf_2647
	movl	hrdbf_wa_tab+33216(%rcx), %eax
	movl	$0, 33272(%r8)
	movq	%rax, 33264(%r8)
	movq	%rax, %rdi
	call .Lhrdbf_entry_hrdbf_app_order_sync
	orl	33280(%r8), %edi
	sete	38(%r8)
	addq	$296, %rsp
	xorl	%eax, %eax
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2645:
	testq	%rdi, %rdi
	je	.Lhrdbf_2648
	movq	-8(%rdi), %rsi
	addq	$296, %rsp
	movq	%r13, %rcx
	movq	%r12, %rdx
	popq	%r12
	popq	%r13
	jmp .Lhrdbf_entry_hrdbf_app_seek
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2647:
	movzbl	%ah, %eax
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rdi, %xmm0
	leal	-1(%rax), %edx
	testl	%eax, %eax
	je	.Lhrdbf_2621
	movsd	.Lhrdbf_C0(%rip), %xmm1
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2622:
	divsd	%xmm1, %xmm0
	subl	$1, %edx
	jnb	.Lhrdbf_2622
.Lhrdbf_2621:
	comisd	.Lhrdbf_C99(%rip), %xmm0
	movabs	$9223372036854775807, %rdi
	ja	.Lhrdbf_2623
.Lhrdbf_2643:
	movsd	.Lhrdbf_C100(%rip), %xmm1
	addq	$1, %rdi
	comisd	%xmm0, %xmm1
	jbe	.Lhrdbf_2649
.Lhrdbf_2623:
	imulq	$41568, %rsi, %rsi
	movq	%rsp, %rdx
	movzwl	hrdbf_wa_tab+33220(%rsi), %esi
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
.Lhrdbf_2646:
	testq	%rax, %rax
	js	.Lhrdbf_2650
.Lhrdbf_2616:
	movq	%rdi, %xmm0
	comisd	.Lhrdbf_C99(%rip), %xmm0
	movabs	$9223372036854775807, %rdi
	ja	.Lhrdbf_2623
	jmp	.Lhrdbf_2643
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2649:
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_2651
	addsd	.Lhrdbf_C101(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.Lhrdbf_2623
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2650:
	movq	(%rdi), %rdi
	jmp	.Lhrdbf_2616
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2651:
	subsd	.Lhrdbf_C101(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.Lhrdbf_2623
.Lhrdbf_2608:
	movl	$.Lhrdbf_C97, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2644:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2648:
	movl	$.Lhrdbf_C98, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_seek_dyn, .-hrdbf_app_seek_dyn
	.p2align 4
	.globl	hrdbf_app_recno
	.type	hrdbf_app_recno, @function
hrdbf_app_recno:
.Lhrdbf_entry_hrdbf_app_recno:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2654
	movq	24(%rdx), %rax
	ret
.Lhrdbf_2654:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_recno, .-hrdbf_app_recno
	.p2align 4
	.globl	hrdbf_app_lastrec
	.type	hrdbf_app_lastrec, @function
hrdbf_app_lastrec:
.Lhrdbf_entry_hrdbf_app_lastrec:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2657
	movl	16(%rdx), %eax
	ret
.Lhrdbf_2657:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_lastrec, .-hrdbf_app_lastrec
	.p2align 4
	.globl	hrdbf_app_fcount
	.type	hrdbf_app_fcount, @function
hrdbf_app_fcount:
.Lhrdbf_entry_hrdbf_app_fcount:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2660
	movzwl	36(%rdx), %eax
	ret
.Lhrdbf_2660:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_fcount, .-hrdbf_app_fcount
	.p2align 4
	.globl	hrdbf_app_goto
	.type	hrdbf_app_goto, @function
hrdbf_app_goto:
.Lhrdbf_entry_hrdbf_app_goto:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rcx
	je	.Lhrdbf_2667
	movl	$0, 33272(%rcx)
	testq	%rdi, %rdi
	jle	.Lhrdbf_2663
	movl	16(%rcx), %ecx
	xorl	%edx, %edx
	cmpq	%rdi, %rcx
	jb	.Lhrdbf_2663
.Lhrdbf_2664:
	imulq	$41568, %rax, %rax
	addq	$hrdbf_wa_tab, %rax
	cmpq	$0, 33192(%rax)
	movq	%rdi, 24(%rax)
	movb	%dl, 39(%rax)
	movb	%dl, 38(%rax)
	je	.Lhrdbf_2661
	movl	33276(%rax), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_2668
.Lhrdbf_2661:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2663:
	imulq	$41568, %rax, %rdx
	movl	hrdbf_wa_tab+16(%rdx), %edi
	movl	$1, %edx
	addq	$1, %rdi
	jmp	.Lhrdbf_2664
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2668:
	jmp .Lhrdbf_entry_hrdbf_app_cursor_replant
.Lhrdbf_2667:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_goto, .-hrdbf_app_goto
	.p2align 4
	.globl	hrdbf_app_ordselect
	.type	hrdbf_app_ordselect, @function
hrdbf_app_ordselect:
.Lhrdbf_entry_hrdbf_app_ordselect:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rcx
	je	.Lhrdbf_2678
	testq	%rdi, %rdi
	jle	.Lhrdbf_2671
	cmpq	$0, 33192(%rcx)
	je	.Lhrdbf_2679
	cmpq	$1, %rdi
	jne	.Lhrdbf_2671
	movl	$1, 33276(%rcx)
	movq	24(%rcx), %rdi
	jmp .Lhrdbf_entry_hrdbf_app_cursor_replant
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2679:
	movl	41488(%rcx), %edx
	cmpl	$2, %edx
	je	.Lhrdbf_2680
	cmpl	$3, %edx
	je	.Lhrdbf_2681
	cmpl	$4, %edx
	je	.Lhrdbf_2682
.Lhrdbf_2671:
	imulq	$41568, %rax, %rax
	movl	$0, hrdbf_wa_tab+33276(%rax)
	ret
.Lhrdbf_2678:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2682:
	movl	$.Lhrdbf_C94, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2681:
	movl	$.Lhrdbf_C93, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2680:
	movl	$.Lhrdbf_C92, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_ordselect, .-hrdbf_app_ordselect
	.p2align 4
	.globl	hrdbf_app_bof
	.type	hrdbf_app_bof, @function
hrdbf_app_bof:
.Lhrdbf_entry_hrdbf_app_bof:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2685
	movzbl	38(%rdx), %eax
	ret
.Lhrdbf_2685:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_bof, .-hrdbf_app_bof
	.p2align 4
	.globl	hrdbf_app_eof
	.type	hrdbf_app_eof, @function
hrdbf_app_eof:
.Lhrdbf_entry_hrdbf_app_eof:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_2688
	movzbl	39(%rdx), %eax
	ret
.Lhrdbf_2688:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_eof, .-hrdbf_app_eof
	.p2align 4
	.globl	hrdbf_app_deleted
	.type	hrdbf_app_deleted, @function
hrdbf_app_deleted:
.Lhrdbf_entry_hrdbf_app_deleted:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rcx
	je	.Lhrdbf_2693
	movq	24(%rcx), %rdx
	movl	16(%rcx), %esi
	xorl	%r8d, %r8d
	cmpq	%rsi, %rdx
	ja	.Lhrdbf_2689
	movzwl	34(%rcx), %esi
	subq	$1, %rdx
	movzwl	32(%rcx), %ecx
	xorl	%r8d, %r8d
	imulq	%rsi, %rdx
	addq	hrdbf_wa_tab(%rax), %rdx
	cmpb	$42, (%rdx,%rcx)
	sete	%r8b
.Lhrdbf_2689:
	movq	%r8, %rax
	ret
.Lhrdbf_2693:
	movl	$.Lhrdbf_C65, %edi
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
	imulq	$41568, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.Lhrdbf_2696
	movzwl	hrdbf_wa_tab+36(%rdx), %ebx
	movq	%rdi, %r11
	movq	%rsi, %r9
	testl	%ebx, %ebx
	je	.Lhrdbf_2698
	imulq	$2598, %rax, %rax
	xorl	%r10d, %r10d
	salq	$4, %rax
	leaq	hrdbf_wa_tab+64(%rax), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2708:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2699:
	cmpb	$0, (%rsi,%rax)
	je	.Lhrdbf_2700
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_2699
.Lhrdbf_2700:
	cmpq	%rax, %r9
	je	.Lhrdbf_2718
.Lhrdbf_2702:
	addl	$1, %r10d
	addq	$16, %rsi
	cmpl	%r10d, %ebx
	jne	.Lhrdbf_2708
.Lhrdbf_2698:
	movq	%r9, %rsi
	movq	%r11, %rdi
	call .Lhrdbf_entry_hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2718:
	testq	%r9, %r9
	je	.Lhrdbf_2703
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_2707
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2719:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.Lhrdbf_2703
.Lhrdbf_2707:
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
	je	.Lhrdbf_2719
	cmpq	%rcx, %r9
	jne	.Lhrdbf_2702
.Lhrdbf_2703:
	addq	$8, %rsp
	movq	%rbp, %rsi
	leal	1(%r10), %edi
	popq	%rbx
	popq	%rbp
	jmp .Lhrdbf_entry_hrdbf_app_get_ord
.Lhrdbf_2696:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_get_name, .-hrdbf_app_get_name
	.section	.rodata
	.align 8
.Lhrdbf_C102:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,114,101,113,117,105,114,101,115,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,10,0
	.align 8
.Lhrdbf_C103:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,111,114,100,105,110,97,108,32,111,117,116,115,105,100,101,32,116,104,101,32,111,112,101,110,32,97,114,101,97,10,0
	.align 8
.Lhrdbf_C104:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,119,114,105,116,101,32,114,101,113,117,105,114,101,115,32,97,32,119,114,105,116,97,98,108,101,32,109,101,109,111,32,116,97,98,108,101,32,111,112,101,110,10,0
	.align 8
.Lhrdbf_C105:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,119,114,105,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C106:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,116,121,112,101,32,109,105,115,109,97,116,99,104,10,0
	.align 8
.Lhrdbf_C107:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,101,110,99,111,100,105,110,103,32,114,101,106,101,99,116,101,100,10,0
	.align 8
.Lhrdbf_C108:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_fieldput
	.type	hrdbf_app_fieldput, @function
hrdbf_app_fieldput:
.Lhrdbf_entry_hrdbf_app_fieldput:
	endbr64
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$16, %rsp
	movl	hrdbf_wa_cur(%rip), %r13d
	imulq	$41568, %r13, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_2795
	leaq	hrdbf_wa_tab(%rax), %r12
	movl	32992(%r12), %eax
	testl	%eax, %eax
	je	.Lhrdbf_2796
	movq	%rdi, %rbx
	testq	%rdi, %rdi
	jle	.Lhrdbf_2723
	movzwl	36(%r12), %eax
	cmpq	%rdi, %rax
	jl	.Lhrdbf_2723
	movq	%rsi, %rcx
	movq	24(%r12), %rsi
	movq	%rdx, %r8
	leaq	-1(%rdi), %rdi
	imulq	$2598, %r13, %rax
	movzwl	34(%r12), %edx
	movzbl	%cl, %r9d
	leaq	-1(%rsi), %rbp
	imulq	%rdx, %rbp
	movzwl	32(%r12), %edx
	leaq	3(%rbx,%rax), %r14
	salq	$4, %r14
	addq	$hrdbf_wa_tab, %r14
	addq	%rdx, %rbp
	addq	32960(%r12), %rbp
	movzbl	11(%r14), %edx
	cmpb	$76, %dl
	je	.Lhrdbf_2725
	ja	.Lhrdbf_2726
	cmpb	$67, %dl
	je	.Lhrdbf_2727
	cmpb	$68, %dl
	jne	.Lhrdbf_2729
	cmpl	$11, %r9d
	je	.Lhrdbf_2797
	cmpl	$1, %r9d
	jne	.Lhrdbf_2729
	imulq	$2598, %r13, %rax
	leaq	4(%rdi,%rax), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+12(%rax), %ecx
	movzwl	hrdbf_wa_tab+14(%rax), %edx
	testl	%ecx, %ecx
	je	.Lhrdbf_2739
	leaq	0(%rbp,%rdx), %rax
	subl	$1, %ecx
	leaq	1(%rbp,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2750:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_2750
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2735:
	imulq	$41568, %r13, %rax
	movq	hrdbf_wa_tab+24(%rax), %rsi
.Lhrdbf_2739:
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_file_write_record
	testl	%eax, %eax
	jne	.Lhrdbf_2798
	imulq	$41568, %r13, %r13
	cmpq	$0, hrdbf_wa_tab+33192(%r13)
	je	.Lhrdbf_2720
	movzwl	hrdbf_wa_tab+33222(%r13), %eax
	addq	$1, %rax
	cmpq	%rbx, %rax
	je	.Lhrdbf_2799
.Lhrdbf_2720:
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2726:
	cmpb	$77, %dl
	je	.Lhrdbf_2730
	cmpb	$78, %dl
	jne	.Lhrdbf_2729
	cmpl	$12, %r9d
	je	.Lhrdbf_2800
	testl	%r9d, %r9d
	je	.Lhrdbf_2764
	cmpl	$9, %r9d
	je	.Lhrdbf_2764
	cmpl	$5, %r9d
	je	.Lhrdbf_2801
	cmpl	$1, %r9d
	jne	.Lhrdbf_2729
	imulq	$2598, %r13, %rax
	leaq	4(%rdi,%rax), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+12(%rax), %ecx
	movzwl	hrdbf_wa_tab+14(%rax), %edx
	testl	%ecx, %ecx
	je	.Lhrdbf_2739
	leaq	0(%rbp,%rdx), %rax
	subl	$1, %ecx
	leaq	1(%rbp,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2748:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_2748
	jmp	.Lhrdbf_2735
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2727:
	leal	-2(%r9), %edx
	andl	$-3, %edx
	je	.Lhrdbf_2802
	cmpl	$1, %r9d
	jne	.Lhrdbf_2729
	movzbl	12(%r14), %ecx
	movzwl	14(%r14), %edx
	testl	%ecx, %ecx
	je	.Lhrdbf_2739
	leaq	0(%rbp,%rdx), %rax
	subl	$1, %ecx
	leaq	1(%rbp,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2740:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_2740
	jmp	.Lhrdbf_2735
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2730:
	leal	-2(%r9), %eax
	andl	$-3, %eax
	jne	.Lhrdbf_2754
	movq	-8(%r8), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbf_2794
	cmpb	$0, 33024(%r12)
	je	.Lhrdbf_2757
	leaq	12(%rsp), %rcx
	movq	%r8, %rsi
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_file_write_memo.part.0
	cmpl	$6, %eax
	je	.Lhrdbf_2757
	testl	%eax, %eax
	jne	.Lhrdbf_2803
	movl	12(%rsp), %edx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_memo_ptr
	jmp	.Lhrdbf_2742
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2754:
	cmpl	$1, %r9d
	jne	.Lhrdbf_2729
	xorl	%edx, %edx
.Lhrdbf_2794:
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_memo_ptr
.Lhrdbf_2742:
	cmpl	$3, %eax
	je	.Lhrdbf_2729
	testl	%eax, %eax
	je	.Lhrdbf_2735
	movl	$.Lhrdbf_C107, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2725:
	cmpl	$3, %r9d
	je	.Lhrdbf_2804
	cmpl	$1, %r9d
	jne	.Lhrdbf_2729
	movzbl	12(%r14), %ecx
	movzwl	14(%r14), %edx
	testl	%ecx, %ecx
	je	.Lhrdbf_2739
	leaq	0(%rbp,%rdx), %rax
	subl	$1, %ecx
	leaq	1(%rbp,%rdx), %rdx
	addq	%rcx, %rdx
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2753:
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_2753
	jmp	.Lhrdbf_2735
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2799:
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	jmp .Lhrdbf_entry_hrdbf_app_rebuild_index
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2804:
	cmpq	$1, %r8
	movzwl	14(%r14), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, 0(%rbp,%rdx)
	movq	24(%r12), %rsi
	jmp	.Lhrdbf_2739
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2802:
	movzbl	12(%r14), %edx
	movq	-8(%r8), %rax
	movzwl	14(%r14), %ecx
	addq	%rbp, %rcx
	cmpq	%rax, %rdx
	cmovbe	%rdx, %rax
	testq	%rax, %rax
	je	.Lhrdbf_2733
	movq	%rcx, %rsi
	leaq	(%r8,%rax), %r9
	subq	%r8, %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2734:
	movzbl	(%r8), %edx
	movb	%dl, (%rsi,%r8)
	addq	$1, %r8
	cmpq	%r9, %r8
	jne	.Lhrdbf_2734
	imulq	$2598, %r13, %rdx
	leaq	4(%rdi,%rdx), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+12(%rdx), %edx
.Lhrdbf_2733:
	cmpq	%rdx, %rax
	jnb	.Lhrdbf_2735
	imulq	$2598, %r13, %rdx
	leaq	4(%rdi,%rdx), %rsi
	salq	$4, %rsi
	addq	$hrdbf_wa_tab, %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2736:
	movb	$32, (%rcx,%rax)
	movzbl	12(%rsi), %edx
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.Lhrdbf_2736
	jmp	.Lhrdbf_2735
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2764:
	xorl	%ecx, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_number_scaled.part.0
	jmp	.Lhrdbf_2742
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2797:
	movl	%r8d, %edx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_date
	jmp	.Lhrdbf_2742
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2800:
	movzbl	%ch, %ecx
	movq	%r8, %rdx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_number_scaled.part.0
	jmp	.Lhrdbf_2742
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2801:
	testq	%rcx, %rcx
	jns	.Lhrdbf_2746
	movq	(%r8), %r8
.Lhrdbf_2746:
	movq	%r8, %xmm0
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_write_number_double.part.0
	jmp	.Lhrdbf_2742
.Lhrdbf_2757:
	movl	$.Lhrdbf_C104, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2729:
	movl	$.Lhrdbf_C106, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2723:
	movl	$.Lhrdbf_C103, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2795:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2796:
	movl	$.Lhrdbf_C102, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2798:
	movl	$.Lhrdbf_C108, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2803:
	movl	$.Lhrdbf_C105, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_fieldput, .-hrdbf_app_fieldput
	.section	.rodata
	.align 8
.Lhrdbf_C109:
	.byte 104,98,99,58,32,68,66,70,32,100,101,108,101,116,101,47,114,101,99,97,108,108,32,114,101,113,117,105,114,101,115,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,10,0
	.align 8
.Lhrdbf_C110:
	.byte 104,98,99,58,32,68,66,70,32,100,101,108,101,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_delete
	.type	hrdbf_app_delete, @function
hrdbf_app_delete:
.Lhrdbf_entry_hrdbf_app_delete:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdi
	je	.Lhrdbf_2812
	movl	32992(%rdi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_2813
	movq	24(%rdi), %rax
	movl	16(%rdi), %edx
	cmpq	%rdx, %rax
	jbe	.Lhrdbf_2814
.Lhrdbf_2805:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2814:
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	32960(%rdi), %rax
	movb	$42, (%rax,%rdx)
	movq	24(%rdi), %rsi
	call .Lhrdbf_entry_hrdbf_file_write_record
	testl	%eax, %eax
	je	.Lhrdbf_2805
	movl	$.Lhrdbf_C110, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2813:
	movl	$.Lhrdbf_C109, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2812:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_delete, .-hrdbf_app_delete
	.section	.rodata
	.align 8
.Lhrdbf_C111:
	.byte 104,98,99,58,32,68,66,70,32,114,101,99,97,108,108,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_recall
	.type	hrdbf_app_recall, @function
hrdbf_app_recall:
.Lhrdbf_entry_hrdbf_app_recall:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdi
	je	.Lhrdbf_2822
	movl	32992(%rdi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_2823
	movq	24(%rdi), %rax
	movl	16(%rdi), %edx
	cmpq	%rdx, %rax
	jbe	.Lhrdbf_2824
.Lhrdbf_2815:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2824:
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	32960(%rdi), %rax
	movb	$32, (%rax,%rdx)
	movq	24(%rdi), %rsi
	call .Lhrdbf_entry_hrdbf_file_write_record
	testl	%eax, %eax
	je	.Lhrdbf_2815
	movl	$.Lhrdbf_C111, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2823:
	movl	$.Lhrdbf_C109, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2822:
	movl	$.Lhrdbf_C65, %edi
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
	imulq	$41568, %rax, %rcx
	pushq	%rbx
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.Lhrdbf_2850
	movq	%rdx, %rbp
	leaq	hrdbf_wa_tab(%rcx), %rdx
	movl	32992(%rdx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_2828
	movzwl	36(%rdx), %ebx
	movq	%rdi, %r11
	movq	%rsi, %r9
	testl	%ebx, %ebx
	je	.Lhrdbf_2830
	imulq	$2598, %rax, %rax
	xorl	%r10d, %r10d
	salq	$4, %rax
	leaq	hrdbf_wa_tab+64(%rax), %rsi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2840:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2831:
	cmpb	$0, (%rsi,%rax)
	je	.Lhrdbf_2832
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_2831
.Lhrdbf_2832:
	cmpq	%rax, %r9
	je	.Lhrdbf_2851
.Lhrdbf_2834:
	addl	$1, %r10d
	addq	$16, %rsi
	cmpl	%r10d, %ebx
	jne	.Lhrdbf_2840
.Lhrdbf_2830:
	movq	%r9, %rsi
	movq	%r11, %rdi
	call .Lhrdbf_entry_hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2851:
	testq	%r9, %r9
	je	.Lhrdbf_2835
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_2839
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2852:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.Lhrdbf_2835
.Lhrdbf_2839:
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
	je	.Lhrdbf_2852
	cmpq	%rcx, %r9
	jne	.Lhrdbf_2834
.Lhrdbf_2835:
	popq	%rbx
	movq	%r12, %rdx
	leal	1(%r10), %edi
	movq	%rbp, %rsi
	popq	%rbp
	popq	%r12
	jmp .Lhrdbf_entry_hrdbf_app_fieldput
.Lhrdbf_2828:
	movl	$.Lhrdbf_C102, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2850:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_set_name, .-hrdbf_app_set_name
	.section	.rodata
.Lhrdbf_C112:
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
	imulq	$41568, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_2859
	leaq	hrdbf_wa_tab(%rax), %rbx
	movl	32992(%rbx), %eax
	testl	%eax, %eax
	je	.Lhrdbf_2860
	cmpb	$0, 33008(%rbx)
	je	.Lhrdbf_2857
	leaq	12(%rsp), %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_file_append.part.0
	testl	%eax, %eax
	jne	.Lhrdbf_2857
	movl	$0, 33272(%rbx)
	call .Lhrdbf_entry_hrdbf_app_rebuild_index
	movl	12(%rsp), %eax
	addq	$16, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2857:
	movl	$.Lhrdbf_C112, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2860:
	movl	$.Lhrdbf_C102, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2859:
	movl	$.Lhrdbf_C65, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_append, .-hrdbf_app_append
	.section	.rodata
	.align 8
.Lhrdbf_C113:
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
	jne	.Lhrdbf_2864
	movq	8(%rsp), %rax
	addq	$24, %rsp
	ret
.Lhrdbf_2864:
	movl	$.Lhrdbf_C113, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_render, .-hrdbf_app_render
	.section	.rodata
	.align 8
.Lhrdbf_C114:
	.byte 104,98,99,58,32,68,66,70,32,100,101,99,105,109,97,108,32,110,117,109,101,114,105,99,32,99,97,110,110,111,116,32,101,110,116,101,114,32,73,54,52,32,111,112,101,114,97,116,105,111,110,10,0
	.align 8
.Lhrdbf_C115:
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
	jne	.Lhrdbf_2866
	movzbl	%r9b, %eax
	cmpb	$12, %r9b
	je	.Lhrdbf_2882
	testl	%eax, %eax
	je	.Lhrdbf_2874
	cmpl	$9, %eax
	jne	.Lhrdbf_2870
.Lhrdbf_2874:
	movq	%r10, %rax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2882:
	testl	$65280, %r9d
	je	.Lhrdbf_2874
.Lhrdbf_2869:
	movl	$.Lhrdbf_C114, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2866:
	cmpl	$2, %eax
	je	.Lhrdbf_2869
.Lhrdbf_2870:
	movl	$.Lhrdbf_C115, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_integer, .-hrdbf_app_integer
	.section	.rodata
	.align 8
.Lhrdbf_C116:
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
	jne	.Lhrdbf_2886
	movslq	12(%rsp), %rax
	addq	$24, %rsp
	ret
.Lhrdbf_2886:
	movl	$.Lhrdbf_C116, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_equal, .-hrdbf_app_equal
	.section	.rodata
	.align 8
.Lhrdbf_C117:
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
	jne	.Lhrdbf_2888
	cmpb	$11, %dl
	je	.Lhrdbf_2895
.Lhrdbf_2888:
	leaq	24(%rsp), %r8
	movq	%r9, %rsi
	call .Lhrdbf_entry_hrv_compare
	testl	%eax, %eax
	jne	.Lhrdbf_2896
	movq	24(%rsp), %rax
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2895:
	movq	%rcx, 8(%rsp)
	movq	%rdx, (%rsp)
	call .Lhrdbf_entry_hrv_validate
	movq	(%rsp), %rdx
	movq	8(%rsp), %rcx
	testl	%eax, %eax
	jne	.Lhrdbf_2890
	movq	%rdx, %rdi
	movq	%rcx, %rsi
	movq	%rcx, (%rsp)
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_2890
	movq	(%rsp), %rcx
	xorl	%eax, %eax
	movq	$-1, %rdx
	cmpq	%rcx, %r9
	seta	%al
	cmovb	%rdx, %rax
	addq	$40, %rsp
	ret
.Lhrdbf_2896:
	movl	$.Lhrdbf_C116, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2890:
	movl	$.Lhrdbf_C117, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_compare, .-hrdbf_app_compare
	.section	.rodata
	.align 8
.Lhrdbf_C118:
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
	jne	.Lhrdbf_2898
	movq	-8(%rsi), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbf_2908
	movabs	$-4294977025, %rcx
	addq	%rsi, %rdx
	jmp	.Lhrdbf_2900
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2920:
	btq	%rax, %rcx
	jc	.Lhrdbf_2912
	addq	$1, %r9
	cmpq	%r9, %rdx
	je	.Lhrdbf_2908
.Lhrdbf_2900:
	movzbl	(%r9), %eax
	cmpb	$32, %al
	jbe	.Lhrdbf_2920
.Lhrdbf_2912:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2898:
	cmpl	$8, %r10d
	je	.Lhrdbf_2921
	cmpl	$5, %r10d
	je	.Lhrdbf_2922
	cmpl	$7, %r10d
	je	.Lhrdbf_2912
	subq	$8, %rsp
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_2905
	cmpl	$12, %r10d
	ja	.Lhrdbf_2905
	movl	$1, %eax
	movl	%r10d, %ecx
	salq	%cl, %rax
	testl	$6665, %eax
	jne	.Lhrdbf_2906
	cmpl	$1, %r10d
	je	.Lhrdbf_2913
.Lhrdbf_2905:
	movl	$.Lhrdbf_C118, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2908:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2921:
	movl	$1, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_2917
	xorl	%eax, %eax
	cmpq	$0, -8(%rsi)
	sete	%al
	ret
.Lhrdbf_2917:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2922:
	testq	%rdi, %rdi
	js	.Lhrdbf_2923
.Lhrdbf_2904:
	movq	%r9, %xmm0
	xorl	%eax, %eax
	movl	$0, %edx
	ucomisd	.Lhrdbf_C55(%rip), %xmm0
	setnp	%al
	cmovne	%rdx, %rax
	ret
.Lhrdbf_2923:
	movq	(%rsi), %r9
	jmp	.Lhrdbf_2904
.Lhrdbf_2906:
	xorl	%eax, %eax
	testq	%r9, %r9
	sete	%al
.Lhrdbf_2897:
	addq	$8, %rsp
	ret
.Lhrdbf_2913:
	movl	$1, %eax
	jmp	.Lhrdbf_2897
	.size	hrdbf_app_empty, .-hrdbf_app_empty
	.section	.rodata
	.align 8
.Lhrdbf_C119:
	.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,100,105,118,105,115,105,111,110,32,98,121,32,122,101,114,111,10,0
	.align 8
.Lhrdbf_C120:
	.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,111,110,32,97,32,78,73,76,32,111,114,32,110,111,110,45,110,117,109,101,114,105,99,32,111,112,101,114,97,110,100,10,0
	.section	.rodata
.Lhrdbf_C121:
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
	je	.Lhrdbf_2929
	cmpl	$1, %eax
	je	.Lhrdbf_2930
	testl	%eax, %eax
	jne	.Lhrdbf_2931
	movq	(%rsp), %rax
	movq	8(%rsp), %rdx
	addq	$24, %rsp
	ret
.Lhrdbf_2929:
	movl	$.Lhrdbf_C119, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2931:
	movl	$.Lhrdbf_C121, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2930:
	movl	$.Lhrdbf_C120, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_arith, .-hrdbf_app_arith
	.section	.rodata
	.align 8
.Lhrdbf_C122:
	.byte 104,98,99,58,32,68,66,70,45,97,99,116,105,118,101,32,100,121,110,97,109,105,99,32,115,99,97,108,97,114,32,99,111,110,115,117,109,101,114,32,105,115,32,111,117,116,115,105,100,101,32,116,104,101,32,97,100,109,105,116,116,101,100,32,115,117,98,115,101,116,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_unsupported
	.type	hrdbf_app_unsupported, @function
hrdbf_app_unsupported:
.Lhrdbf_entry_hrdbf_app_unsupported:
	endbr64
	movl	$.Lhrdbf_C122, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_unsupported, .-hrdbf_app_unsupported
	.p2align 4
	.globl	hrdbf_app_fieldpos
	.type	hrdbf_app_fieldpos, @function
hrdbf_app_fieldpos:
.Lhrdbf_entry_hrdbf_app_fieldpos:
	endbr64
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$41568, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.Lhrdbf_2947
	pushq	%rbp
	movzwl	hrdbf_wa_tab+36(%rdx), %ebp
	pushq	%rbx
	testl	%ebp, %ebp
	je	.Lhrdbf_2948
	imulq	$2598, %rax, %rax
	movq	%rdi, %r11
	movq	%rsi, %rbx
	xorl	%r10d, %r10d
	salq	$4, %rax
	leaq	hrdbf_wa_tab+64(%rax), %rdi
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2946:
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2935:
	cmpb	$0, (%rdi,%rax)
	je	.Lhrdbf_2955
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_2935
	cmpq	$11, %rbx
	je	.Lhrdbf_2939
.Lhrdbf_2938:
	addl	$1, %r10d
	addq	$16, %rdi
	cmpl	%r10d, %ebp
	jne	.Lhrdbf_2946
.Lhrdbf_2948:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2955:
	cmpq	%rax, %rbx
	jne	.Lhrdbf_2938
	testq	%rbx, %rbx
	je	.Lhrdbf_2945
.Lhrdbf_2939:
	xorl	%esi, %esi
	jmp	.Lhrdbf_2940
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2944:
	addq	$1, %rsi
	cmpq	%rsi, %rax
	jbe	.Lhrdbf_2941
.Lhrdbf_2940:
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
	je	.Lhrdbf_2944
.Lhrdbf_2941:
	cmpq	%rsi, %rax
	jne	.Lhrdbf_2938
.Lhrdbf_2945:
	leal	1(%r10), %eax
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_2947:
	movq	$-1, %rax
	ret
	.size	hrdbf_app_fieldpos, .-hrdbf_app_fieldpos
	.section	.rodata
	.align 8
.Lhrdbf_C123:
	.string	"unsupported table version or header flags"
	.section	.rodata
.Lhrdbf_C124:
	.string	"unsupported field type"
	.section	.rodata
	.align 8
.Lhrdbf_C125:
	.string	"size or field-count limit exceeded"
	.section	.rodata
.Lhrdbf_C126:
	.string	"record content invalid"
.Lhrdbf_C127:
	.string	"I/O error"
.Lhrdbf_C128:
	.string	"out of memory"
	.section	.rodata
	.align 32
	.type	hrdbf_local_CSWTCH.707, @object
	.size	hrdbf_local_CSWTCH.707, 56
hrdbf_local_CSWTCH.707:
.Lhrdbf_entry_hrdbf_local_CSWTCH.707:
	.quad	.Lhrdbf_C123
	.quad	.Lhrdbf_C124
	.quad	.Lhrdbf_C125
	.quad	.Lhrdbf_C126
	.quad	.Lhrdbf_C70
	.quad	.Lhrdbf_C127
	.quad	.Lhrdbf_C128
	.align 32
	.type	hrdbf_local_CSWTCH.676, @object
	.size	hrdbf_local_CSWTCH.676, 40
hrdbf_local_CSWTCH.676:
.Lhrdbf_entry_hrdbf_local_CSWTCH.676:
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
.Lhrdbf_C129:
	.string	"ok"
	.section	.rodata
	.align 8
.Lhrdbf_C130:
	.string	"DBF value type outside admitted operation"
	.align 8
.Lhrdbf_C131:
	.string	"DBF decimal numeric cannot enter I64 operation"
	.align 8
.Lhrdbf_C132:
	.string	"DBF value output buffer too short"
	.align 8
.Lhrdbf_C133:
	.string	"DBF value tag or metadata invalid"
	.align 8
.Lhrdbf_C134:
	.string	"DBF arithmetic division by zero"
	.section	.rodata
	.align 32
	.type	hrdbf_local_CSWTCH.667, @object
	.size	hrdbf_local_CSWTCH.667, 48
hrdbf_local_CSWTCH.667:
.Lhrdbf_entry_hrdbf_local_CSWTCH.667:
	.quad	.Lhrdbf_C129
	.quad	.Lhrdbf_C130
	.quad	.Lhrdbf_C131
	.quad	.Lhrdbf_C132
	.quad	.Lhrdbf_C133
	.quad	.Lhrdbf_C134
	.align 8
	.type	hrdbf_local_CSWTCH.640, @object
	.size	hrdbf_local_CSWTCH.640, 13
hrdbf_local_CSWTCH.640:
.Lhrdbf_entry_hrdbf_local_CSWTCH.640:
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
hrdbf_app_set_del:
.Lhrdbf_entry_hrdbf_app_set_del:
.zero 4
.text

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
.zero 332544
.text

.bss
.balign 32
hrdbf_open_tmp:
.Lhrdbf_entry_hrdbf_open_tmp:
.zero 32960
.text
	.section	.rodata
	.align 8
.Lhrdbf_C0:
	.long	0
	.long	1076101120
	.align 8
.Lhrdbf_C55:
	.long	0
	.long	0
	.align 8
.Lhrdbf_C99:
	.long	-798530048
	.long	1138748221
	.align 8
.Lhrdbf_C100:
	.long	-798530048
	.long	-1008735427
	.align 8
.Lhrdbf_C101:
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
