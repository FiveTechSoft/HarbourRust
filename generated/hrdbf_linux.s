	.text
	.p2align 4
	.type	hrdbf_local_dset, @function
hrdbf_local_dset:
.Lhrdbf_entry_hrdbf_local_dset:
	leaq	32800(%rdi), %rax
	addq	$32959, %rdi
	cmpq	%rdi, %rax
	jb	.Lhrdbf_2
	jmp	.Lhrdbf_3
	.p2align 5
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
	cmpq	%rdi, %rax
	jb	.Lhrdbf_8
	jmp	.Lhrdbf_9
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_11:
	addq	$1, %rax
	cmpq	%rdi, %rax
	jnb	.Lhrdbf_9
.Lhrdbf_8:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_11
	jmp	.Lhrdbf_18
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_13:
	movb	%dl, (%rax)
	addq	$1, %rsi
	addq	$1, %rax
.Lhrdbf_18:
	cmpq	%rdi, %rax
	jnb	.Lhrdbf_9
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jne	.Lhrdbf_13
.Lhrdbf_9:
	movb	$0, (%rax)
	ret
	.size	hrdbf_local_dcat, .-hrdbf_local_dcat
	.p2align 4
	.type	hrv_to_double, @function
hrv_to_double:
.Lhrdbf_entry_hrv_to_double:
	movl	%edi, %r8d
	pushq	%rbx
	andl	$255, %r8d
	je	.Lhrdbf_31
	cmpl	$9, %r8d
	je	.Lhrdbf_31
	cmpl	$12, %r8d
	je	.Lhrdbf_42
	movl	$1, %r9d
	cmpl	$5, %r8d
	je	.Lhrdbf_43
	movl	%r9d, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_31:
	pxor	%xmm0, %xmm0
	xorl	%ebx, %ebx
	cvtsi2sdq	%rsi, %xmm0
.Lhrdbf_22:
	xorl	%r9d, %r9d
	movsd	%xmm0, (%rdx)
	movl	%r9d, %eax
	movl	%ebx, (%rcx)
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_43:
	movq	%rsi, %rax
	testq	%rdi, %rdi
	js	.Lhrdbf_44
	shrq	$8, %rdi
	movl	$2, %ebx
	testl	%edi, %edi
	cmovne	%edi, %ebx
.Lhrdbf_28:
	movq	%rax, %xmm0
	jmp	.Lhrdbf_22
	.p2align 4,,10
	.p2align 3
.Lhrdbf_42:
	movl	%edi, %eax
	pxor	%xmm0, %xmm0
	andl	$65280, %edi
	cvtsi2sdq	%rsi, %xmm0
	movzbl	%ah, %ebx
	je	.Lhrdbf_22
	movsd	.Lhrdbf_C0(%rip), %xmm1
	xorl	%eax, %eax
	testb	$1, %bl
	je	.Lhrdbf_25
	divsd	%xmm1, %xmm0
	movl	$1, %eax
	cmpl	%ebx, %eax
	je	.Lhrdbf_22
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_25:
	addl	$2, %eax
	divsd	%xmm1, %xmm0
	divsd	%xmm1, %xmm0
	cmpl	%ebx, %eax
	jne	.Lhrdbf_25
	jmp	.Lhrdbf_22
	.p2align 4,,10
	.p2align 3
.Lhrdbf_44:
	movq	(%rsi), %rax
	movzwl	8(%rsi), %ebx
	jmp	.Lhrdbf_28
	.size	hrv_to_double, .-hrv_to_double
	.p2align 4
	.type	hrdbf_local_bn_shl, @function
hrdbf_local_bn_shl:
.Lhrdbf_entry_hrdbf_local_bn_shl:
	pushq	%r13
	movl	%esi, %r10d
	pushq	%r12
	shrl	$5, %r10d
	pushq	%rbp
	pushq	%rbx
	movl	288(%rdi), %ebp
	leal	0(%rbp,%r10), %edx
	cmpl	$71, %edx
	ja	.Lhrdbf_45
	movl	%esi, %r11d
	movq	%rdi, %rax
	movl	%esi, %r9d
	andl	$31, %r11d
	jne	.Lhrdbf_48
.Lhrdbf_55:
	cmpl	$31, %r9d
	jbe	.Lhrdbf_45
	movl	288(%rax), %edx
	leal	-1(%rdx), %ecx
	leal	(%r10,%rdx), %r8d
	testl	%edx, %edx
	je	.Lhrdbf_54
.Lhrdbf_60:
	movl	%ecx, %edx
	addl	%r10d, %ecx
	leaq	(%rax,%rdx,4), %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_58:
	movl	(%rdx), %edi
	movl	%ecx, %esi
	subl	$1, %ecx
	movl	%edi, (%rax,%rsi,4)
	movq	%rdx, %rsi
	subq	$4, %rdx
	cmpq	%rax, %rsi
	jne	.Lhrdbf_58
.Lhrdbf_54:
	leal	-1(%r10), %edx
	movl	$0, (%rax)
	movl	%edx, %ecx
	movl	$1, %edx
	andl	$1, %ecx
	cmpl	%r10d, %edx
	jnb	.Lhrdbf_78
	testl	%ecx, %ecx
	je	.Lhrdbf_59
	movl	$2, %edx
	movl	$0, 4(%rax)
	cmpl	%r10d, %edx
	jnb	.Lhrdbf_78
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_59:
	movl	$0, (%rax,%rdx,4)
	movl	$0, 4(%rax,%rdx,4)
	addq	$2, %rdx
	cmpl	%r10d, %edx
	jb	.Lhrdbf_59
.Lhrdbf_78:
	movl	%r8d, 288(%rax)
.Lhrdbf_45:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_48:
	testl	%ebp, %ebp
	je	.Lhrdbf_51
	movl	$32, %ebx
	movl	%ebp, %r13d
	movq	%rdi, %rdx
	xorl	%r8d, %r8d
	subl	%r11d, %ebx
	leaq	(%rdi,%r13,4), %r12
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_52:
	movl	(%rdx), %edi
	movl	%r11d, %ecx
	addq	$4, %rdx
	movl	%edi, %esi
	sall	%cl, %esi
	movl	%ebx, %ecx
	orl	%r8d, %esi
	shrl	%cl, %edi
	movl	%esi, -4(%rdx)
	movl	%edi, %r8d
	cmpq	%r12, %rdx
	jne	.Lhrdbf_52
	testl	%edi, %edi
	je	.Lhrdbf_55
	addl	$1, %ebp
	movl	%ebp, 288(%rax)
	movl	%edi, (%rax,%r13,4)
	cmpl	$31, %r9d
	jbe	.Lhrdbf_45
	movl	288(%rax), %r8d
	leal	-1(%r8), %ecx
	addl	%r10d, %r8d
	jmp	.Lhrdbf_60
	.p2align 4,,10
	.p2align 3
.Lhrdbf_51:
	cmpl	$31, %esi
	jbe	.Lhrdbf_45
	movl	%r10d, %r8d
	jmp	.Lhrdbf_54
	.size	hrdbf_local_bn_shl, .-hrdbf_local_bn_shl
	.p2align 4
	.type	hrdbf_local_fset, @function
hrdbf_local_fset:
.Lhrdbf_entry_hrdbf_local_fset:
	leaq	34057(%rdi), %rax
	addq	$34216, %rdi
	cmpq	%rdi, %rax
	jb	.Lhrdbf_81
	jmp	.Lhrdbf_82
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_83:
	movb	%dl, (%rax)
	addq	$1, %rax
	addq	$1, %rsi
	cmpq	%rdi, %rax
	jnb	.Lhrdbf_82
.Lhrdbf_81:
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jne	.Lhrdbf_83
.Lhrdbf_82:
	movb	$0, (%rax)
	ret
	.size	hrdbf_local_fset, .-hrdbf_local_fset
	.p2align 4
	.type	hrdbf_local_fcat, @function
hrdbf_local_fcat:
.Lhrdbf_entry_hrdbf_local_fcat:
	leaq	34057(%rdi), %rax
	addq	$34216, %rdi
	cmpq	%rdi, %rax
	jb	.Lhrdbf_86
	jmp	.Lhrdbf_87
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_89:
	addq	$1, %rax
	cmpq	%rdi, %rax
	jnb	.Lhrdbf_87
.Lhrdbf_86:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_89
	jmp	.Lhrdbf_96
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_91:
	movb	%dl, (%rax)
	addq	$1, %rsi
	addq	$1, %rax
.Lhrdbf_96:
	cmpq	%rdi, %rax
	jnb	.Lhrdbf_87
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jne	.Lhrdbf_91
.Lhrdbf_87:
	movb	$0, (%rax)
	ret
	.size	hrdbf_local_fcat, .-hrdbf_local_fcat
	.p2align 4
	.type	hrdbf_file_stamp, @function
hrdbf_file_stamp:
.Lhrdbf_entry_hrdbf_file_stamp:
	pushq	%rbx
	xorl	%edx, %edx
	movq	%rdi, %r8
	movl	%esi, %ebx
	movl	$228, %eax
	movq	%rdx, %rdi
	subq	$16, %rsp
	movq	%rsp, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_101
	movabs	$1749024623285053783, %rax
	movq	(%rsp), %rcx
	movabs	$3234497591006606311, %r11
	imulq	%rcx
	sarq	$63, %rcx
	movabs	$4137408090565272301, %rax
	sarq	$13, %rdx
	subq	%rcx, %rdx
	leaq	719468(%rdx), %rcx
	mulq	%rcx
	movq	%rdx, %r10
	movq	%rdx, %rdi
	shrq	$15, %r10
	shrq	$15, %rdi
	imulq	$146097, %r10, %rax
	subq	%rax, %rcx
	movabs	$-1896998432287073591, %rax
	mulq	%rcx
	movq	%rcx, %r10
	movq	%rdx, %rsi
	movq	%rdx, %rcx
	movq	%r10, %rdx
	shrq	$2, %rdx
	shrq	$15, %rcx
	movq	%rdx, %rax
	addq	%r10, %rcx
	shrq	$17, %rsi
	mulq	%r11
	movabs	$7429236654343298871, %rax
	shrq	$6, %rdx
	subq	%rdx, %rcx
	subq	%rsi, %rcx
	mulq	%rcx
	movq	%rcx, %rax
	movq	%rcx, %rsi
	shrq	$2, %rsi
	subq	%rdx, %rax
	shrq $1, %rax
	leaq	(%rdx,%rax), %r9
	leaq	(%rdi,%rdi,4), %rax
	leaq	(%rax,%rax,4), %rdi
	shrq	$8, %r9
	movabs	$2070078458244228039, %rax
	mulq	%rsi
	movq	%rsi, %rax
	salq	$4, %rdi
	addq	%r9, %rdi
	shrq	$10, %rdx
	leaq	(%rdx,%r10), %rcx
	mulq	%r11
	leaq	(%r9,%r9,8), %rax
	leaq	(%r9,%rax,8), %rax
	leaq	(%rax,%rax,4), %rax
	movq	%rdx, %rsi
	shrq	$6, %rsi
	subq	%rsi, %rcx
	subq	%rax, %rcx
	movabs	$3858142551364089227, %rax
	leaq	2(%rcx,%rcx,4), %r9
	mulq	%r9
	movq	%rdx, %rsi
	shrq	$5, %rsi
	addq	$1, %rcx
	leaq	(%rsi,%rsi,8), %rax
	movq	%rax, %rdx
	salq	$4, %rdx
	leaq	2(%rax,%rdx), %rdx
	movabs	$-3689348814741910323, %rax
	mulq	%rdx
	shrq	$2, %rdx
	subq	%rdx, %rcx
	cmpq	$1529, %r9
	jbe	.Lhrdbf_103
	subq	$9, %rsi
	cmpq	$3, %rsi
	adcq	$0, %rdi
.Lhrdbf_100:
	movzbl	%bl, %eax
	movzbl	%cl, %ecx
	movzbl	%sil, %esi
	subl	$108, %edi
	sall	$8, %eax
	movzbl	%dil, %edi
	orl	%ecx, %eax
	sall	$8, %eax
	orl	%esi, %eax
	sall	$8, %eax
	orl	%edi, %eax
	movl	%eax, 1(%r8)
	movq	%r8, %rax
	movb	%bh, 5(%rax)
	movl	%ebx, %eax
	shrl	$24, %ebx
	shrl	$16, %eax
	movb	%bl, 7(%r8)
	movb	%al, 6(%r8)
	addq	$16, %rsp
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_103:
	addq	$3, %rsi
	jmp	.Lhrdbf_100
	.p2align 4,,10
	.p2align 3
.Lhrdbf_101:
	addq	$16, %rsp
	movl	$7, %eax
	popq	%rbx
	ret
	.size	hrdbf_file_stamp, .-hrdbf_file_stamp
	.p2align 4
	.type	hrdbf_file_replace_image, @function
hrdbf_file_replace_image:
.Lhrdbf_entry_hrdbf_file_replace_image:
	cmpb	$0, 40(%rdi)
	movl	$6, %eax
	je	.Lhrdbf_127
	movl	34028(%rdi), %ecx
	movq	%rdi, %r8
	testl	%ecx, %ecx
	je	.Lhrdbf_127
	cmpl	$1, 34020(%rdi)
	jne	.Lhrdbf_127
	cmpb	$0, 34040(%rdi)
	je	.Lhrdbf_127
	pushq	%r13
	movl	$1, %eax
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movq	%rdx, %rbx
	movzwl	32(%rdi), %edx
	movq	%rdx, %r10
	cmpq	%rbx, %rdx
	jnb	.Lhrdbf_104
	movq	%rsi, %r9
	movq	%rbx, %rbp
	movl	$2, %r13d
.Lhrdbf_106:
	movl	$18, %r12d
	cmpq	%rbp, %r10
	jnb	.Lhrdbf_112
	.p2align 4
	.p2align 3
.Lhrdbf_110:
	movq	%rbp, %rdx
	movq	34032(%r8), %rdi
	leaq	(%r9,%r10), %rsi
	movq	%r12, %rax
	subq	%r10, %rdx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_107
	testq	%rax, %rax
	jle	.Lhrdbf_109
	cmpq	%rax, %rdx
	jb	.Lhrdbf_109
	addq	%rax, %r10
.Lhrdbf_107:
	cmpq	%rbp, %r10
	jb	.Lhrdbf_110
	movzwl	32(%r8), %edx
.Lhrdbf_112:
	movq	%rdx, %rbp
	xorl	%r10d, %r10d
	cmpl	$1, %r13d
	jne	.Lhrdbf_130
	movl	$77, %r9d
	xorl	%edx, %edx
	.p2align 4
	.p2align 3
.Lhrdbf_113:
	movq	34032(%r8), %rdi
	movq	%r9, %rax
	movq	%rbx, %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_113
	testq	%rax, %rax
	js	.Lhrdbf_109
	xorl	%eax, %eax
.Lhrdbf_104:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_127:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_109:
	popq	%rbx
	movl	$7, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_130:
	movl	$1, %r13d
	jmp	.Lhrdbf_106
	.size	hrdbf_file_replace_image, .-hrdbf_file_replace_image
	.p2align 4
	.type	hrdbf_local_fpt_plan, @function
hrdbf_local_fpt_plan:
.Lhrdbf_entry_hrdbf_local_fpt_plan:
	cmpq	$511, %rsi
	jbe	.Lhrdbf_138
	movq	%rdi, %rax
	movq	%rsi, %rdi
	movzwl	6(%rax), %esi
	movl	(%rax), %eax
	rolw	$8, %si
	movl	%eax, %r11d
	bswap	%r11d
	movzwl	%si, %esi
	movl	%r11d, (%rcx)
	testl	%eax, %eax
	je	.Lhrdbf_138
	testq	%rsi, %rsi
	je	.Lhrdbf_138
	pushq	%rbp
	movq	%rdx, %r10
	xorl	%edx, %edx
	movl	%r11d, %ecx
	pushq	%rbx
	movl	$1073741824, %ebx
	movq	%rbx, %rax
	divq	%rsi
	cmpq	%rcx, %rax
	jb	.Lhrdbf_134
	imulq	%rsi, %rcx
	movq	%rcx, (%r9)
	movq	%rcx, %rbp
	cmpq	%rdi, %rcx
	jb	.Lhrdbf_134
	movl	$4, %ecx
	cmpq	$1073741816, %r10
	ja	.Lhrdbf_131
	leaq	7(%rsi,%r10), %rax
	xorl	%edx, %edx
	divq	%rsi
	xorl	%edx, %edx
	movq	%rax, %rdi
	movq	%rbx, %rax
	subq	%rbp, %rax
	divq	%rsi
	cmpq	%rdi, %rax
	jb	.Lhrdbf_131
	imulq	%rdi, %rsi
	movq	24(%rsp), %rax
	addl	%edi, %r11d
	xorl	%ecx, %ecx
	addq	%rbp, %rsi
	movq	%rsi, (%rax)
	movl	%r11d, (%r8)
	jmp	.Lhrdbf_131
	.p2align 4,,10
	.p2align 3
.Lhrdbf_138:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_134:
	movl	$1, %ecx
.Lhrdbf_131:
	movl	%ecx, %eax
	popq	%rbx
	popq	%rbp
	ret
	.size	hrdbf_local_fpt_plan, .-hrdbf_local_fpt_plan
	.p2align 4
	.type	hrdbf_local_fpt_fill, @function
hrdbf_local_fpt_fill:
.Lhrdbf_entry_hrdbf_local_fpt_fill:
	movq	%rdi, %r9
	bswap	%r8d
	movl	%r8d, (%rdi)
	leaq	(%rdi,%rsi), %r8
	movl	$16777216, (%rdi,%rsi)
	movq	%r8, %rax
	movl	%edx, %edi
	leaq	-4(%r9,%rsi), %rsi
.Lhrdbf_142:
	movb	%dil, 7(%rax)
	subq	$1, %rax
	shrl	$8, %edi
	cmpq	%rax, %rsi
	jne	.Lhrdbf_142
	xorl	%eax, %eax
	testq	%rdx, %rdx
	je	.Lhrdbf_141
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_143:
	movzbl	(%rcx,%rax), %esi
	movb	%sil, 8(%r8,%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_143
.Lhrdbf_141:
	ret
	.size	hrdbf_local_fpt_fill, .-hrdbf_local_fpt_fill
	.p2align 4
	.type	hrntx_index_move, @function
hrntx_index_move:
.Lhrdbf_entry_hrntx_index_move:
	movq	(%rsi), %rcx
	movq	%rdi, %rdx
	movq	%rsi, %rax
	movq	%rcx, (%rdi)
	movq	8(%rsi), %rcx
	movq	%rcx, 8(%rdi)
	movq	16(%rsi), %rcx
	movq	%rcx, 16(%rdi)
	movl	24(%rsi), %ecx
	movl	%ecx, 24(%rdi)
	movl	28(%rsi), %ecx
	movl	%ecx, 28(%rdi)
	movzwl	32(%rsi), %ecx
	movw	%cx, 32(%rdi)
	movl	204(%rsi), %ecx
	movl	%ecx, 204(%rdi)
	movl	200(%rsi), %ecx
	movl	%ecx, 200(%rdi)
	movl	128(%rsi), %ecx
	movl	%ecx, 128(%rdi)
	movq	36(%rsi), %rcx
	movq	%rcx, 36(%rdi)
	movl	44(%rsi), %ecx
	movl	%ecx, 44(%rdi)
	movq	48(%rsi), %rcx
	movq	56(%rsi), %xmm0
	movq	%rcx, 48(%rdi)
	pshufd	$0xe5, %xmm0, %xmm1
	movd	%xmm1, %edi
	movq	%xmm0, 56(%rdx)
	testl	%edi, %edi
	je	.Lhrdbf_150
	addq	$64, %rdi
	movl	$64, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_151:
	movzbl	(%rax,%rcx), %esi
	movb	%sil, (%rdx,%rcx)
	addq	$1, %rcx
	cmpq	%rdi, %rcx
	jne	.Lhrdbf_151
.Lhrdbf_150:
	movq	144(%rax), %xmm0
	movq	136(%rax), %rcx
	pshufd	$0xe5, %xmm0, %xmm2
	movq	%rcx, 136(%rdx)
	movd	%xmm2, %ecx
	movq	%xmm0, 144(%rdx)
	testl	%ecx, %ecx
	je	.Lhrdbf_149
	leaq	(%rcx,%rcx,2), %rcx
	addq	$152, %rdx
	leaq	(%rax,%rcx,2), %rsi
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_153:
	movzwl	152(%rax), %ecx
	addq	$6, %rax
	addq	$6, %rdx
	movw	%cx, -6(%rdx)
	movzwl	148(%rax), %ecx
	movw	%cx, -4(%rdx)
	movzbl	150(%rax), %ecx
	movb	%cl, -2(%rdx)
	cmpq	%rsi, %rax
	jne	.Lhrdbf_153
.Lhrdbf_149:
	ret
	.size	hrntx_index_move, .-hrntx_index_move
	.p2align 4
	.type	hrdbf_local_nxputslot, @function
hrdbf_local_nxputslot:
.Lhrdbf_entry_hrdbf_local_nxputslot:
	imulq	%rsi, %rcx
	movq	%rdi, %r10
	movl	%r8d, %eax
	movl	16(%rsp), %r8d
	movq	8(%rsp), %rdi
	addq	%rdx, %rcx
	movw	%cx, 2(%r10,%rsi,2)
	leaq	(%r10,%rcx), %rdx
	movl	%eax, %esi
	movb	%ah, 1(%rdx)
	shrl	$16, %esi
	shrl	$24, %eax
	movb	%sil, 2(%rdx)
	movzwl	%r8w, %esi
	movb	$0, (%rdx)
	movb	%al, 3(%rdx)
	movl	%r9d, 4(%r10,%rcx)
	testw	%r8w, %r8w
	je	.Lhrdbf_162
	testq	%rdi, %rdi
	je	.Lhrdbf_167
	xorl	%eax, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_165:
	movzbl	(%rdi,%rax), %ecx
	movb	%cl, 8(%rdx,%rax)
	addq	$1, %rax
	cmpl	%esi, %eax
	jb	.Lhrdbf_165
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_167:
	leal	-1(%rsi), %eax
	movb	$0, 8(%rdx)
	andl	$1, %eax
	movl	%eax, %ecx
	movl	$1, %eax
	cmpl	%esi, %eax
	jnb	.Lhrdbf_176
	testl	%ecx, %ecx
	jne	.Lhrdbf_177
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_164:
	movb	$0, 8(%rdx,%rax)
	movb	$0, 9(%rdx,%rax)
	addq	$2, %rax
	cmpl	%esi, %eax
	jb	.Lhrdbf_164
.Lhrdbf_162:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_177:
	movl	$2, %eax
	movb	$0, 9(%rdx)
	cmpl	%esi, %eax
	jb	.Lhrdbf_164
	ret
.Lhrdbf_176:
	ret
	.size	hrdbf_local_nxputslot, .-hrdbf_local_nxputslot
	.p2align 4
	.type	hrdbf_local_nxlayout, @function
hrdbf_local_nxlayout:
.Lhrdbf_entry_hrdbf_local_nxlayout:
	pushq	%r15
	movq	%rdx, %r11
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$88, %rsp
	movq	(%r9), %rdx
	cmpq	$65535, %rdx
	ja	.Lhrdbf_179
	movl	%r8d, %r13d
	leal	1(%rcx), %r8d
	movl	%ecx, %r15d
	movq	%rsi, %rbx
	leaq	1(%r8), %rax
	movq	%r9, %rsi
	leaq	1(%rdx), %r10
	sall	$10, %edx
	leaq	(%rax,%rax), %rcx
	movq	%r10, (%rsi)
	movl	%r15d, %ebp
	movq	%rcx, 16(%rsp)
	leal	8(%r13), %ecx
	movl	%edx, 12(%rsp)
	movq	%rcx, %r9
	testq	%rdi, %rdi
	je	.Lhrdbf_216
	movl	12(%rsp), %r14d
	addl	%eax, %eax
	addq	%rdi, %r14
	leaq	2(%r14), %rdx
	leaq	4(%r14,%rbp,2), %r10
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_183:
	movb	%al, (%rdx)
	addq	$2, %rdx
	movb	%ah, -1(%rdx)
	addl	%r9d, %eax
	cmpq	%rdx, %r10
	jne	.Lhrdbf_183
	cmpq	%r11, %rbp
	jnb	.Lhrdbf_184
.Lhrdbf_182:
	leaq	1(%rbp), %r9
	movq	%r8, %rax
	addq	$1, %r11
	imulq	%r9, %rax
	cmpq	%r11, %rax
	jnb	.Lhrdbf_186
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_185:
	movq	%rax, %r9
	imulq	%r8, %rax
	cmpq	%r11, %rax
	jb	.Lhrdbf_185
	leaq	-1(%r9), %rbp
.Lhrdbf_186:
	addq	%r11, %rbp
	xorl	%edx, %edx
	movq	%rbp, %rax
	divq	%r9
	movq	%rax, %rbp
	cmpq	$1, %rax
	jbe	.Lhrdbf_179
	cmpq	%rax, %r8
	jb	.Lhrdbf_179
	subq	%rax, %r11
	testq	%r14, %r14
	je	.Lhrdbf_190
	leal	-1(%rax), %eax
	movw	%ax, (%r14)
.Lhrdbf_190:
	movq	%r11, %rax
	xorl	%edx, %edx
	movq	%rcx, 72(%rsp)
	xorl	%r10d, %r10d
	divq	%rbp
	movq	%rdi, 48(%rsp)
	movl	%r13d, 56(%rsp)
	movq	%rsi, 64(%rsp)
	movl	%r15d, 60(%rsp)
	xorl	%r12d, %r12d
	movq	%r10, %r15
	movq	%rdx, 40(%rsp)
	movq	%rax, 32(%rsp)
.Lhrdbf_196:
	movq	40(%rsp), %rax
	movq	32(%rsp), %r13
	movq	%r12, %rsi
	movl	56(%rsp), %r8d
	movq	64(%rsp), %r9
	cmpq	%rax, %r15
	movl	60(%rsp), %ecx
	movq	48(%rsp), %rdi
	adcq	$0, %r13
	salq	$4, %rsi
	xorl	%eax, %eax
	addq	%rbx, %rsi
	testq	%rbx, %rbx
	movq	%r13, %rdx
	cmove	%rax, %rsi
	call .Lhrdbf_entry_hrdbf_local_nxlayout
	movl	%eax, %r8d
	testl	%eax, %eax
	je	.Lhrdbf_179
	addq	%r13, %r12
	leaq	1(%r15), %rax
	testq	%r14, %r14
	je	.Lhrdbf_192
	cmpq	%rbp, %rax
	jnb	.Lhrdbf_198
	movq	%r12, %rdx
	salq	$4, %rdx
	addq	%rbx, %rdx
	movq	8(%rdx), %rcx
	movl	(%rdx), %r9d
.Lhrdbf_193:
	movq	%rax, 24(%rsp)
	movl	56(%rsp), %eax
	movq	%r15, %rsi
	movq	%r14, %rdi
	pushq	%rax
	pushq	%rcx
	movq	88(%rsp), %rcx
	movq	32(%rsp), %rdx
	call .Lhrdbf_entry_hrdbf_local_nxputslot
	popq	%rax
	popq	%rdx
	movq	24(%rsp), %rax
.Lhrdbf_192:
	cmpq	%rbp, %rax
	jnb	.Lhrdbf_178
	addq	$1, %r12
	movq	%rax, %r15
	jmp	.Lhrdbf_196
	.p2align 4,,10
	.p2align 3
.Lhrdbf_179:
	movl	$0, 12(%rsp)
.Lhrdbf_178:
	movl	12(%rsp), %eax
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
.Lhrdbf_198:
	xorl	%ecx, %ecx
	xorl	%r9d, %r9d
	jmp	.Lhrdbf_193
	.p2align 4,,10
	.p2align 3
.Lhrdbf_216:
	xorl	%r14d, %r14d
	cmpq	%r11, %rbp
	jb	.Lhrdbf_182
	jmp	.Lhrdbf_178
	.p2align 4,,10
	.p2align 3
.Lhrdbf_184:
	movw	%r11w, (%r14)
	xorl	%ebp, %ebp
	testq	%r11, %r11
	je	.Lhrdbf_189
	movq	16(%rsp), %r12
	movq	%rcx, %r15
	.p2align 4
	.p2align 3
.Lhrdbf_188:
	pushq	%r13
	movl	(%rbx), %r9d
	movq	%rbp, %rsi
	movq	%r15, %rcx
	pushq	8(%rbx)
	xorl	%r8d, %r8d
	movq	%r12, %rdx
	movq	%r14, %rdi
	addq	$1, %rbp
	addq	$16, %rbx
	call .Lhrdbf_entry_hrdbf_local_nxputslot
	popq	%rcx
	popq	%rsi
	cmpq	%rbp, %r11
	jne	.Lhrdbf_188
	movq	%r15, %rcx
.Lhrdbf_189:
	pushq	%r13
	xorl	%r8d, %r8d
	movq	%r14, %rdi
	xorl	%r9d, %r9d
	pushq	$0
	movq	32(%rsp), %rdx
	movq	%r11, %rsi
	call .Lhrdbf_entry_hrdbf_local_nxputslot
	popq	%rdi
	popq	%r8
	jmp	.Lhrdbf_178
	.size	hrdbf_local_nxlayout, .-hrdbf_local_nxlayout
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
	jne	.Lhrdbf_223
	movl	%r10d, %r15d
	subl	$1, %r15d
	cmpb	$5, %r15b
	jbe	.Lhrdbf_225
.Lhrdbf_223:
	movl	$1, %eax
.Lhrdbf_217:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_225:
	movl	%esi, %edi
	movl	%r9d, %esi
	addl	%ecx, %r9d
	movl	$1, %eax
	addl	%r14d, %r9d
	leal	0(,%r10,8), %edx
	cmpl	%edx, %r9d
	jne	.Lhrdbf_217
	movl	$1, %edx
	salq	%cl, %rdx
	subl	$1, %edx
	cmpl	%r11d, %edx
	jne	.Lhrdbf_217
	movl	%eax, %edx
	movl	%esi, %ecx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%edx, %ebx
	jne	.Lhrdbf_217
	movl	%r14d, %ecx
	sall	%cl, %eax
	subl	$1, %eax
	cmpl	%r12d, %eax
	setne	%al
	cmpl	%edi, %ebx
	setb	%dl
	orb	%dl, %al
	jne	.Lhrdbf_223
	cmpl	%edi, %r12d
	jb	.Lhrdbf_223
	xorl	%edx, %edx
	movl	$488, %eax
	divl	%r10d
	cmpl	%r13d, %eax
	setb	%al
	cmpw	$488, %bp
	seta	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	jmp	.Lhrdbf_217
	.size	hrdbf_local_cxleaf_header, .-hrdbf_local_cxleaf_header
	.p2align 4
	.type	hrdbf_local_cxkey, @function
hrdbf_local_cxkey:
.Lhrdbf_entry_hrdbf_local_cxkey:
	pushq	%rbp
	movq	%rsi, %r10
	movl	%ecx, %r11d
	pushq	%rbx
	movl	%edx, %ebx
	movl	16(%rsi), %edx
	testl	%edx, %edx
	je	.Lhrdbf_227
	movl	%ebx, %ecx
	xorl	%esi, %esi
	imull	%edx, %ecx
	leal	24(%rcx), %eax
	leal	24(%rcx,%rdx), %ebp
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_228:
	movl	%eax, %edx
	addl	$1, %eax
	movzbl	(%rdi,%rdx), %edx
	salq	%cl, %rdx
	addl	$8, %ecx
	orq	%rdx, %rsi
	cmpl	%ebp, %eax
	jne	.Lhrdbf_228
	movl	20(%r10), %eax
	movq	24(%rsp), %rcx
	movq	%rsi, %rdx
	andl	%esi, %eax
	movl	%eax, (%rcx)
	movl	4(%r10), %ecx
	shrq	%cl, %rdx
	andl	24(%r10), %edx
	testl	%ebx, %ebx
	jne	.Lhrdbf_229
	testl	%edx, %edx
	je	.Lhrdbf_229
.Lhrdbf_231:
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_229:
	addl	8(%r10), %ecx
	shrq	%cl, %rsi
	andl	28(%r10), %esi
	leal	(%rdx,%rsi), %eax
	cmpl	%eax, %r11d
	jb	.Lhrdbf_231
.Lhrdbf_238:
	movl	%r11d, %ebp
	subl	%eax, %ebp
	movq	(%r9), %rax
	movl	%ebp, %ebx
	cmpq	%rbx, %rax
	jb	.Lhrdbf_231
	movzwl	(%r10), %ecx
	movl	16(%r10), %r10d
	subq	%rbx, %rax
	imulq	%r10, %rcx
	addq	$24, %rcx
	cmpq	%rcx, %rax
	jb	.Lhrdbf_231
	movq	%rax, (%r9)
	testl	%ebp, %ebp
	je	.Lhrdbf_232
	movzbl	(%rdi,%rax), %ecx
	movl	%edx, %eax
	movb	%cl, (%r8,%rax)
	cmpl	$1, %ebp
	je	.Lhrdbf_232
	movl	$1, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_234:
	leaq	(%rdi,%rax), %rcx
	addq	(%r9), %rcx
	movzbl	(%rcx), %r10d
	leal	(%rdx,%rax), %ecx
	addq	$1, %rax
	movb	%r10b, (%r8,%rcx)
	cmpq	%rax, %rbx
	jne	.Lhrdbf_234
.Lhrdbf_232:
	movl	%r11d, %eax
	subl	%esi, %eax
	cmpl	%r11d, %eax
	jnb	.Lhrdbf_237
	movl	%eax, %edx
	leal	-1(%rsi), %ecx
	leaq	(%r8,%rdx), %rax
	leaq	1(%r8,%rdx), %rdx
	addq	%rcx, %rdx
	movq	%rdx, %rcx
	subq	%rax, %rcx
	andl	$1, %ecx
	je	.Lhrdbf_236
	movb	$32, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	je	.Lhrdbf_237
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_236:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbf_236
.Lhrdbf_237:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_227:
	movq	24(%rsp), %rax
	xorl	%esi, %esi
	movl	$0, (%rax)
	xorl	%eax, %eax
	jmp	.Lhrdbf_238
	.size	hrdbf_local_cxkey, .-hrdbf_local_cxkey
	.p2align 4
	.type	hrdbf_local_cxjulian, @function
hrdbf_local_cxjulian:
.Lhrdbf_entry_hrdbf_local_cxjulian:
	movl	%edi, %esi
	xorl	%eax, %eax
	testl	%edi, %edi
	je	.Lhrdbf_260
	movl	%edi, %r10d
	movl	$14, %ecx
	imulq	$1374389535, %r10, %rdi
	shrq	$37, %rdi
	movl	%edi, %eax
	movl	%edi, %r8d
	imulq	$1374389535, %rax, %rax
	imull	$100, %edi, %edi
	shrq	$37, %rax
	imull	$100, %eax, %eax
	subl	%edi, %esi
	subl	%eax, %r8d
	movabs	$3074457345618258603, %rax
	subq	%r8, %rcx
	imulq	%rcx
	movl	$3518437209, %eax
	sarq	$63, %rcx
	imulq	%r10, %rax
	sarq $1, %rdx
	subq	%rcx, %rdx
	shrq	$45, %rax
	subq	%rdx, %rax
	movq	%rdx, %r9
	leaq	4800(%rax), %rcx
	imull	$365, %ecx, %eax
	movq	%rcx, %rdx
	shrq	$4, %rdx
	leal	-32045(%rsi,%rax), %esi
	movq	%rcx, %rax
	shrq	$2, %rcx
	sarq	$2, %rax
	addl	%eax, %esi
	movabs	$737869762948382065, %rax
	mulq	%rdx
	movabs	$2951479051793528259, %rax
	addl	%edx, %esi
	mulq	%rcx
	leaq	(%r9,%r9,2), %rax
	leaq	-3(%r8,%rax,4), %rax
	movl	%esi, %ecx
	leaq	(%rax,%rax,8), %rax
	shrq	$2, %rdx
	subl	%edx, %ecx
	movq	%rax, %rdx
	salq	$4, %rdx
	leaq	2(%rax,%rdx), %rsi
	movabs	$7378697629483820647, %rax
	imulq	%rsi
	sarq	$63, %rsi
	sarq $1, %rdx
	subq	%rsi, %rdx
	leal	(%rcx,%rdx), %eax
.Lhrdbf_260:
	ret
	.size	hrdbf_local_cxjulian, .-hrdbf_local_cxjulian
	.p2align 4
	.type	hrdbf_local_cxheader, @function
hrdbf_local_cxheader:
.Lhrdbf_entry_hrdbf_local_cxheader:
	movl	%esi, %r9d
	movl	%edx, %esi
	movzbl	14(%rdi), %edx
	movq	%rdi, %rax
	movl	%edx, %r8d
	movl	%edx, %edi
	andl	$242, %r8d
	testl	%esi, %esi
	cmove	%r8d, %edx
	movl	$2, %r8d
	cmpl	%r9d, %edx
	jne	.Lhrdbf_264
	cmpb	$1, 15(%rax)
	jne	.Lhrdbf_264
	movl	%esi, %r9d
	xorl	$1, %r9d
	cmpw	502(%rax), %r9w
	jb	.Lhrdbf_264
	movzwl	16(%rax), %edx
	testl	%ecx, %ecx
	jne	.Lhrdbf_293
	cmpw	$1024, %dx
	jne	.Lhrdbf_264
	cmpw	$512, 18(%rax)
	jne	.Lhrdbf_264
.Lhrdbf_292:
	orl	%ecx, %r9d
	movl	$20, %edx
	andl	$1, %r9d
.Lhrdbf_272:
	cmpb	$0, (%rax,%rdx)
	je	.Lhrdbf_269
.Lhrdbf_294:
	cmpq	$23, %rdx
	ja	.Lhrdbf_282
	testb	%r9b, %r9b
	jne	.Lhrdbf_282
	addq	$1, %rdx
	cmpb	$0, (%rax,%rdx)
	jne	.Lhrdbf_294
.Lhrdbf_269:
	addq	$1, %rdx
	cmpq	$502, %rdx
	jne	.Lhrdbf_272
	xorl	$1, %ecx
	testl	%esi, %ecx
	je	.Lhrdbf_273
	cmpb	$82, 20(%rax)
	movl	$2, %r8d
	jne	.Lhrdbf_264
	cmpb	$67, 21(%rax)
	jne	.Lhrdbf_264
	cmpb	$72, 22(%rax)
	jne	.Lhrdbf_264
	cmpb	$66, 23(%rax)
	jne	.Lhrdbf_264
.Lhrdbf_273:
	andl	$8, %edi
	jne	.Lhrdbf_274
	cmpw	$1, 506(%rax)
	movl	$2, %r8d
	jne	.Lhrdbf_264
.Lhrdbf_274:
	movzwl	504(%rax), %esi
	movl	$2, %r8d
	cmpw	%si, 510(%rax)
	jne	.Lhrdbf_264
	xorl	%r8d, %r8d
	cmpw	$0, 508(%rax)
	setne	%r8b
	addl	%r8d, %r8d
.Lhrdbf_264:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_293:
	testw	%dx, %dx
	jne	.Lhrdbf_264
	cmpw	$0, 18(%rax)
	je	.Lhrdbf_292
	jmp	.Lhrdbf_264
	.p2align 4,,10
	.p2align 3
.Lhrdbf_282:
	movl	$2, %r8d
	movl	%r8d, %eax
	ret
	.size	hrdbf_local_cxheader, .-hrdbf_local_cxheader
	.p2align 4
	.type	hrcdx_seed_first, @function
hrcdx_seed_first:
.Lhrdbf_entry_hrcdx_seed_first:
	pushq	%rbp
	movq	%rsi, %r10
	movq	%rdx, %rsi
	pushq	%rbx
	movl	24(%rsp), %ebp
	movl	$1024, (%rdi)
	movl	$31457290, 12(%rdi)
	testl	%ebp, %ebp
	jne	.Lhrdbf_296
	movq	.Lhrdbf_C4(%rip), %rax
	movq	%rax, 16(%rdi)
.Lhrdbf_296:
	movq	.Lhrdbf_C7(%rip), %rax
	movq	%rdi, %rdx
	movzwl	.Lhrdbf_C6(%rip), %ebx
	movl	$65537, 504(%rdi)
	subq	%rsi, %rdx
	movb	$6, 1049(%rdi)
	movq	%rax, 1024(%rdi)
	movl	$485, %eax
	leaq	1536(%rdx), %r11
	subl	%esi, %eax
	movw	%bx, 510(%rdi)
	movb	%al, 1036(%rdi)
	movabs	$1157160121948700417, %rax
	movq	%rax, 1037(%rdi)
	movl	$10, %eax
	movl	$-1, 1032(%rdi)
	subl	%esi, %eax
	movl	$197636, 1045(%rdi)
	sall	$4, %eax
	movb	%al, 1050(%rdi)
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_301
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_300:
	movzbl	(%r10,%rax), %edx
	movb	%dl, (%r11,%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	jne	.Lhrdbf_300
.Lhrdbf_301:
	movl	$352, %eax
	movw	%r9w, 1548(%rdi)
	movl	$2560, 1536(%rdi)
	movw	%ax, 1550(%rdi)
	testl	%ebp, %ebp
	jne	.Lhrdbf_299
	movl	$33555456, 1552(%rdi)
.Lhrdbf_299:
	leal	1(%r8), %eax
	movw	%bx, 2042(%rdi)
	movw	%ax, 2040(%rdi)
	movw	%ax, 2046(%rdi)
	xorl	%eax, %eax
	testq	%r8, %r8
	je	.Lhrdbf_295
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_302:
	movzbl	(%rcx,%rax), %edx
	movb	%dl, 2048(%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %r8
	jne	.Lhrdbf_302
.Lhrdbf_295:
	popq	%rbx
	popq	%rbp
	ret
	.size	hrcdx_seed_first, .-hrcdx_seed_first
	.p2align 4
	.type	hrntx_reverse_view, @function
hrntx_reverse_view:
.Lhrdbf_entry_hrntx_reverse_view:
	pushq	%r12
	movq	%rdi, %r11
	pushq	%rbp
	pushq	%rbx
	movl	24(%rdi), %ebx
	movl	%ebx, %ecx
	shrl $1, %ecx
	je	.Lhrdbf_344
	movq	16(%rdi), %r9
	movl	%ecx, %ecx
	leal	-1(%rbx), %edx
	movq	%r9, %rax
	leaq	(%r9,%rcx,8), %r10
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_313:
	movl	%edx, %ecx
	movq	(%rax), %rdi
	addq	$8, %rax
	subl	$1, %edx
	leaq	(%r9,%rcx,8), %rcx
	movq	(%rcx), %r8
	movq	%r8, -8(%rax)
	movq	%rdi, (%rcx)
	cmpq	%r10, %rax
	jne	.Lhrdbf_313
	testl	%esi, %esi
	jne	.Lhrdbf_312
.Lhrdbf_326:
	xorl	%edx, %edx
	leal	1(%rdx), %r10d
	cmpl	%ebx, %r10d
	jnb	.Lhrdbf_312
	.p2align 4
	.p2align 3
.Lhrdbf_346:
	movq	16(%r11), %rdi
	movzwl	28(%r11), %ecx
	movl	%edx, %eax
	movq	(%r11), %r8
	movl	4(%rdi,%rax,8), %esi
	leaq	(%rdi,%rax,8), %rbp
	testq	%rcx, %rcx
	je	.Lhrdbf_319
	leaq	(%r8,%rsi), %r12
	movl	12(%rbp), %r9d
	addq	%rcx, %r8
	addq	%rsi, %r8
.Lhrdbf_317:
	movq	%r12, %rax
	jmp	.Lhrdbf_322
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_320:
	addq	$1, %rax
	cmpq	%rax, %r8
	je	.Lhrdbf_345
.Lhrdbf_322:
	movq	%rax, %rcx
	subq	%rsi, %rcx
	movzbl	(%rcx,%r9), %ecx
	cmpb	%cl, (%rax)
	je	.Lhrdbf_320
	movl	%r10d, %r9d
	subl	%edx, %r9d
	shrl $1, %r9d
	je	.Lhrdbf_325
.Lhrdbf_318:
	addl	%edx, %r9d
	movl	%edx, %eax
	leal	-1(%r10,%rdx), %ebp
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_324:
	movl	%eax, %edx
	leaq	(%rdi,%rdx,8), %rcx
	movl	%ebp, %edx
	subl	%eax, %edx
	movq	(%rcx), %rsi
	addl	$1, %eax
	leaq	(%rdi,%rdx,8), %rdx
	movq	(%rdx), %r8
	movq	%r8, (%rcx)
	movq	%rsi, (%rdx)
	cmpl	%r9d, %eax
	jne	.Lhrdbf_324
.Lhrdbf_325:
	cmpl	%ebx, %r10d
	jnb	.Lhrdbf_312
	movl	%r10d, %edx
	leal	1(%rdx), %r10d
	cmpl	%ebx, %r10d
	jb	.Lhrdbf_346
.Lhrdbf_312:
	movl	204(%r11), %edx
	movl	200(%r11), %ecx
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	testl	%edx, %edx
	popq	%r12
	sete	%al
	movl	%eax, 204(%r11)
	xorl	%eax, %eax
	testl	%ecx, %ecx
	sete	%al
	movl	%eax, 200(%r11)
	ret
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_319:
	addl	$1, %r10d
	cmpl	%ebx, %r10d
	jb	.Lhrdbf_319
.Lhrdbf_316:
	movl	%r10d, %r9d
	subl	%edx, %r9d
	shrl $1, %r9d
	jne	.Lhrdbf_318
	jmp	.Lhrdbf_312
	.p2align 4,,10
	.p2align 3
.Lhrdbf_345:
	addl	$1, %r10d
	addq	$8, %rbp
	cmpl	%ebx, %r10d
	jnb	.Lhrdbf_316
	movl	12(%rbp), %r9d
	jmp	.Lhrdbf_317
.Lhrdbf_344:
	testl	%esi, %esi
	jne	.Lhrdbf_312
	testl	%ebx, %ebx
	je	.Lhrdbf_312
	jmp	.Lhrdbf_326
	.size	hrntx_reverse_view, .-hrntx_reverse_view
	.p2align 4
	.type	hrntx_file_flush, @function
hrntx_file_flush:
.Lhrdbf_entry_hrntx_file_flush:
	movl	1912(%rdi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_368
	cmpq	$0, 1880(%rdi)
	movq	%rdi, %r9
	je	.Lhrdbf_368
	cmpq	$0, 1896(%rdi)
	je	.Lhrdbf_368
	pushq	%rbx
	xorl	%r10d, %r10d
	movl	$257, %ebx
	movq	$-100, %rdi
	movl	$524290, %edx
	.p2align 4
	.p2align 3
.Lhrdbf_349:
	movq	%rbx, %rax
	syscall
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.Lhrdbf_349
	testq	%rax, %rax
	js	.Lhrdbf_351
	movq	1896(%r9), %rdx
	xorl	%r10d, %r10d
	xorl	%esi, %esi
	movq	%r8, %rdi
	movl	$77, %eax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_352
	movq	1896(%r9), %rdx
	movl	$18, %ebx
	testq	%rdx, %rdx
	je	.Lhrdbf_354
	.p2align 4
	.p2align 3
.Lhrdbf_353:
	movq	1880(%r9), %rsi
	subq	%r10, %rdx
	movq	%rbx, %rax
	movq	%r8, %rdi
	addq	%r10, %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_356
	testq	%rax, %rax
	jle	.Lhrdbf_372
	addq	%rax, %r10
.Lhrdbf_356:
	movq	1896(%r9), %rdx
	cmpq	%rdx, %r10
	jb	.Lhrdbf_353
.Lhrdbf_354:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_351
	movl	$0, 1912(%r9)
	xorl	%eax, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_368:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_372:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rdx, %rsi
	syscall
.Lhrdbf_351:
	movl	$7, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_352:
	movl	$3, %eax
	movq	%rsi, %rdx
	syscall
	jmp	.Lhrdbf_351
	.size	hrntx_file_flush, .-hrntx_file_flush
	.section	.rodata
.Lhrdbf_C12:
	.string	"DBFNTX"
.Lhrdbf_C13:
	.string	"DBFCDX"
	.text
	.p2align 4
	.type	hrdbf_driver_mode, @function
hrdbf_driver_mode:
.Lhrdbf_entry_hrdbf_driver_mode:
	movl	$2, %ecx
	testq	%rsi, %rsi
	je	.Lhrdbf_373
	testq	%rdi, %rdi
	je	.Lhrdbf_378
	cmpq	$6, %rsi
	jne	.Lhrdbf_378
	movl	$1, %ecx
	movl	$1, %esi
	xorl	%edx, %edx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_376:
	movzbl	(%rdi,%rdx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	xorl	%r8d, %r8d
	cmpb	%al, .Lhrdbf_C12(%rdx)
	sete	%r8b
	andl	%r8d, %esi
	cmpb	%al, .Lhrdbf_C13(%rdx)
	sete	%al
	addq	$1, %rdx
	movzbl	%al, %eax
	andl	%eax, %ecx
	cmpq	$6, %rdx
	jne	.Lhrdbf_376
	testl	%esi, %esi
	jne	.Lhrdbf_379
	testl	%ecx, %ecx
	je	.Lhrdbf_378
.Lhrdbf_373:
	movl	%ecx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_379:
	xorl	%ecx, %ecx
	movl	%ecx, %eax
	ret
.Lhrdbf_378:
	movl	$-1, %ecx
	jmp	.Lhrdbf_373
	.size	hrdbf_driver_mode, .-hrdbf_driver_mode
	.p2align 4
	.type	hrdbf_app_create_new, @function
hrdbf_app_create_new:
.Lhrdbf_entry_hrdbf_app_create_new:
	pushq	%r12
	movq	%rdx, %r10
	movl	$2, %r9d
	movl	$438, %edx
	pushq	%rbp
	movq	%rsi, %rbp
	movl	$524481, %esi
	pushq	%rbx
	movq	%rdi, %rbx
	.p2align 4
	.p2align 3
.Lhrdbf_383:
	movq	%r9, %rax
	movq	%rbx, %rdi
	syscall
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.Lhrdbf_383
	xorl	%edx, %edx
	testq	%rax, %rax
	js	.Lhrdbf_382
	xorl	%r9d, %r9d
	testq	%r10, %r10
	je	.Lhrdbf_385
	movl	$1, %r12d
	.p2align 4
	.p2align 3
.Lhrdbf_387:
	movq	%r10, %rdx
	leaq	0(%rbp,%r9), %rsi
	movq	%r12, %rax
	movq	%r8, %rdi
	subq	%r9, %rdx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_386
	testq	%rax, %rax
	jle	.Lhrdbf_385
	addq	%rax, %r9
.Lhrdbf_386:
	cmpq	%r10, %r9
	jb	.Lhrdbf_387
.Lhrdbf_385:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
	syscall
	cmpq	%r9, %r10
	jne	.Lhrdbf_392
	movl	$1, %edx
	testq	%rax, %rax
	jns	.Lhrdbf_382
.Lhrdbf_392:
	xorl	%edx, %edx
	movl	$87, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
	syscall
	cqto
.Lhrdbf_382:
	popq	%rbx
	movl	%edx, %eax
	popq	%rbp
	popq	%r12
	ret
	.size	hrdbf_app_create_new, .-hrdbf_app_create_new
	.p2align 4
	.type	hrdbf_app_find_bag, @function
hrdbf_app_find_bag:
.Lhrdbf_entry_hrdbf_app_find_bag:
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$160912, %r8, %r8
	movl	hrdbf_wa_tab+119220(%r8), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbf_411
	addq	$hrdbf_wa_tab+123576, %r8
	xorl	%eax, %eax
	.p2align 4
	.p2align 3
.Lhrdbf_410:
	movzbl	(%r8), %ecx
	xorl	%edx, %edx
	testb	%cl, %cl
	jne	.Lhrdbf_405
	jmp	.Lhrdbf_416
	.p2align 4,,10
	.p2align 3
.Lhrdbf_417:
	cmpb	%cl, %sil
	jne	.Lhrdbf_408
	addq	$1, %rdx
	movzbl	(%r8,%rdx), %ecx
	testb	%cl, %cl
	je	.Lhrdbf_407
.Lhrdbf_405:
	movzbl	(%rdi,%rdx), %esi
	testb	%sil, %sil
	jne	.Lhrdbf_417
.Lhrdbf_408:
	addl	$1, %eax
	addq	$4096, %r8
	cmpl	%r9d, %eax
	jne	.Lhrdbf_410
.Lhrdbf_411:
	movl	$-1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_407:
	addq	%rdi, %rdx
.Lhrdbf_406:
	cmpb	$0, (%rdx)
	jne	.Lhrdbf_408
	ret
.Lhrdbf_416:
	movq	%rdi, %rdx
	jmp	.Lhrdbf_406
	.size	hrdbf_app_find_bag, .-hrdbf_app_find_bag
	.p2align 4
	.type	hrdbf_app_clear_view, @function
hrdbf_app_clear_view:
.Lhrdbf_entry_hrdbf_app_clear_view:
	movl	hrdbf_wa_cur(%rip), %r8d
	movl	$hrdbf_wa_tab+32, %ecx
	imulq	$160912, %r8, %rax
	leaq	hrdbf_wa_tab(,%r8,4), %rdi
	movl	$0, hrdbf_wa_tab+156476(%rax)
	movq	$0, hrdbf_wa_tab+156800(%rax)
	movq	$0, hrdbf_wa_tab+160904(%rax)
	movq	$0, hrdbf_wa_tab+119244(%rax)
	movq	$0, hrdbf_wa_tab+119256(%rax)
	movq	$0, hrdbf_wa_tab+156640(%rax)
	movq	$0, hrdbf_wa_tab+156648(%rax)
	movq	$0, hrdbf_wa_tab+156656(%rax)
	movq	$0, hrdbf_wa_tab+156664(%rax)
	movq	$0, hrdbf_wa_tab+156672(%rax)
	movq	$0, hrdbf_wa_tab+156680(%rax)
	movq	$0, hrdbf_wa_tab+156688(%rax)
	movq	$0, hrdbf_wa_tab+156696(%rax)
	movq	$0, hrdbf_wa_tab+156704(%rax)
	.p2align 4
	.p2align 3
.Lhrdbf_422:
	movl	$0, 156640(%rdi)
	movl	156672(%rdi), %esi
	movl	$0, 156672(%rdi)
	movb	$0, 156672(%rcx,%r8)
	testl	%esi, %esi
	je	.Lhrdbf_419
	leaq	-32(%rcx), %rax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_421:
	movl	156672(%rax), %edx
	cmpl	%edx, %esi
	jnb	.Lhrdbf_420
	subl	$1, %edx
	movl	%edx, 156672(%rax)
.Lhrdbf_420:
	addq	$4, %rax
	cmpq	%rcx, %rax
	jne	.Lhrdbf_421
.Lhrdbf_419:
	addq	$160912, %rcx
	addq	$160912, %rdi
	cmpq	$hrdbf_wa_tab+1287328, %rcx
	jne	.Lhrdbf_422
	ret
	.size	hrdbf_app_clear_view, .-hrdbf_app_clear_view
	.p2align 4
	.type	hrdbf_app_order_sync, @function
hrdbf_app_order_sync:
.Lhrdbf_entry_hrdbf_app_order_sync:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rdi
	leaq	hrdbf_wa_tab(%rdi), %rcx
	movl	119216(%rcx), %r8d
	movq	119224(%rcx), %rsi
	movl	$0, 119240(%rcx)
	movq	%r8, %rdx
	salq	$4, %rdx
	subq	%r8, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rdi,%rdx), %rdi
	movl	34248(%rdi), %edx
	cmpq	%rdx, %rsi
	jnb	.Lhrdbf_429
	movq	34240(%rdi), %rcx
	movl	(%rcx,%rsi,8), %ecx
.Lhrdbf_430:
	imulq	$160912, %rax, %rax
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	addq	$hrdbf_wa_tab, %rax
	cmpq	%rdx, %rsi
	setnb	39(%rax)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_429:
	movl	16(%rcx), %ecx
	addq	$1, %rcx
	jmp	.Lhrdbf_430
	.size	hrdbf_app_order_sync, .-hrdbf_app_order_sync
	.p2align 4
	.type	hrdbf_app_scope_match, @function
hrdbf_app_scope_match:
.Lhrdbf_entry_hrdbf_app_scope_match:
	pushq	%rbx
	movq	%rdi, %r8
	movl	16(%rsi), %edi
	movq	%rsi, %rax
	testl	%edi, %edi
	je	.Lhrdbf_432
	movl	24(%r8), %esi
	xorl	%ecx, %ecx
	cmpq	%rsi, %rdx
	jnb	.Lhrdbf_431
	movq	16(%r8), %r11
	movl	20(%rax), %r9d
	movq	(%r8), %rbx
	movl	4(%r11,%rdx,8), %esi
	testq	%r9, %r9
	je	.Lhrdbf_436
	xorl	%ecx, %ecx
	leaq	(%rbx,%rsi), %r10
	jmp	.Lhrdbf_438
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_459:
	addq	$1, %rcx
	cmpq	%r9, %rcx
	je	.Lhrdbf_436
.Lhrdbf_438:
	movzbl	(%r10,%rcx), %edi
	movzbl	28(%rax,%rcx), %esi
	cmpb	%dil, %sil
	je	.Lhrdbf_459
	movl	204(%r8), %ecx
	cmpb	%sil, %dil
	jb	.Lhrdbf_439
	testl	%ecx, %ecx
	je	.Lhrdbf_436
	xorl	%ecx, %ecx
.Lhrdbf_431:
	movl	%ecx, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_432:
	movl	560(%rsi), %esi
	movl	$1, %ecx
	testl	%esi, %esi
	je	.Lhrdbf_431
	movl	24(%r8), %esi
	xorl	%ecx, %ecx
	cmpq	%rsi, %rdx
	jnb	.Lhrdbf_431
	movq	(%r8), %rbx
	movq	16(%r8), %r11
.Lhrdbf_435:
	movl	564(%rax), %ecx
	movl	4(%r11,%rdx,8), %esi
	testq	%rcx, %rcx
	je	.Lhrdbf_448
	xorl	%edx, %edx
	addq	%rbx, %rsi
	jmp	.Lhrdbf_442
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_440:
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	je	.Lhrdbf_448
.Lhrdbf_442:
	movzbl	572(%rax,%rdx), %ebx
	cmpb	%bl, (%rsi,%rdx)
	je	.Lhrdbf_440
	movl	204(%r8), %eax
	jnb	.Lhrdbf_441
	xorl	%ecx, %ecx
	testl	%eax, %eax
	sete	%cl
	jmp	.Lhrdbf_431
	.p2align 4,,10
	.p2align 3
.Lhrdbf_439:
	testl	%ecx, %ecx
	je	.Lhrdbf_431
	.p2align 4
	.p2align 3
.Lhrdbf_436:
	movl	560(%rax), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_435
.Lhrdbf_448:
	movl	$1, %ecx
	popq	%rbx
	movl	%ecx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_441:
	xorl	%ecx, %ecx
	testl	%eax, %eax
	setne	%cl
	jmp	.Lhrdbf_431
	.size	hrdbf_app_scope_match, .-hrdbf_app_scope_match
	.p2align 4
	.type	hrdbf_app_pad_ll, @function
hrdbf_app_pad_ll:
.Lhrdbf_entry_hrdbf_app_pad_ll:
	pushq	%rbp
	movq	%rdx, %r8
	movl	%esi, %ebp
	movq	%rdi, %rsi
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$40, %rsp
	testq	%rdi, %rdi
	js	.Lhrdbf_482
	je	.Lhrdbf_483
.Lhrdbf_462:
	xorl	%ecx, %ecx
	leaq	-1(%rsp), %r11
	movabs	$-3689348814741910323, %r10
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_465:
	movq	%rsi, %rax
	movq	%rcx, %r9
	addq	$1, %rcx
	mulq	%r10
	movq	%rsi, %rax
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rdi
	addq	%rdi, %rdi
	subq	%rdi, %rax
	addl	$48, %eax
	movb	%al, (%r11,%rcx)
	movq	%rsi, %rax
	movq	%rdx, %rsi
	cmpq	$9, %rax
	ja	.Lhrdbf_465
	testq	%rbx, %rbx
	jns	.Lhrdbf_471
	movb	$45, (%r8)
	addq	$2, %r9
	movl	$1, %eax
.Lhrdbf_466:
	cmpq	%rbp, %r9
	jnb	.Lhrdbf_463
	subq	%r9, %rbp
.Lhrdbf_464:
	leaq	(%r8,%rax), %rdx
	leaq	0(%rbp,%rdx), %rsi
	testb	$1, %bpl
	je	.Lhrdbf_468
	movb	$48, (%rdx)
	addq	$1, %rdx
	cmpq	%rsi, %rdx
	je	.Lhrdbf_480
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_468:
	movb	$48, (%rdx)
	addq	$2, %rdx
	movb	$48, -1(%rdx)
	cmpq	%rsi, %rdx
	jne	.Lhrdbf_468
.Lhrdbf_480:
	addq	%rbp, %rax
.Lhrdbf_463:
	movq	%rsp, %rdi
	leaq	-1(%rsp,%rcx), %rdx
	addq	%rax, %r8
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_469:
	movzbl	(%rdx), %esi
	addq	$1, %r8
	movb	%sil, -1(%r8)
	movq	%rdx, %rsi
	subq	$1, %rdx
	cmpq	%rsi, %rdi
	jne	.Lhrdbf_469
	addq	$40, %rsp
	addq	%rcx, %rax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_483:
	movb	$48, (%rsp)
	cmpl	$1, %ebp
	jbe	.Lhrdbf_470
	subq	$1, %rbp
	movl	$1, %ecx
	xorl	%eax, %eax
	jmp	.Lhrdbf_464
	.p2align 4,,10
	.p2align 3
.Lhrdbf_471:
	movq	%rcx, %r9
	xorl	%eax, %eax
	jmp	.Lhrdbf_466
	.p2align 4,,10
	.p2align 3
.Lhrdbf_482:
	negq	%rsi
	jmp	.Lhrdbf_462
	.p2align 4,,10
	.p2align 3
.Lhrdbf_470:
	xorl	%eax, %eax
	movl	$1, %ecx
	jmp	.Lhrdbf_463
	.size	hrdbf_app_pad_ll, .-hrdbf_app_pad_ll
	.p2align 4
	.type	hrdbf_app_relation_shape, @function
hrdbf_app_relation_shape:
.Lhrdbf_entry_hrdbf_app_relation_shape:
	movzwl	36(%rdi), %ecx
	movq	%rdi, %rax
	xorl	%edi, %edi
	cmpl	%esi, %ecx
	jb	.Lhrdbf_484
	movl	119236(%rdx), %ecx
	subl	$1, %esi
	testl	%ecx, %ecx
	je	.Lhrdbf_486
	movl	119216(%rdx), %r8d
	movq	%r8, %rcx
	salq	$4, %rcx
	subq	%r8, %rcx
	salq	$7, %rcx
	addq	%rdx, %rcx
	cmpq	$0, 34224(%rcx)
	je	.Lhrdbf_486
	movzwl	34254(%rcx), %r8d
	cmpw	36(%rdx), %r8w
	jnb	.Lhrdbf_484
	salq	$4, %rsi
	addq	%rsi, %rax
	movzbl	75(%rax), %esi
	cmpb	$67, %sil
	je	.Lhrdbf_499
	cmpb	$78, %sil
	jne	.Lhrdbf_484
	cmpb	$16, 76(%rax)
	ja	.Lhrdbf_484
	salq	$4, %r8
	addq	%r8, %rdx
	cmpb	$78, 75(%rdx)
	jne	.Lhrdbf_484
	movzbl	77(%rax), %eax
	cmpb	%al, 77(%rdx)
	jne	.Lhrdbf_484
	movl	34352(%rcx), %eax
	cmpl	$2, %eax
	sete	%dil
	cmpl	$7, %eax
	sete	%al
	orl	%eax, %edi
	movzbl	%dil, %edi
.Lhrdbf_484:
	movl	%edi, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_486:
	salq	$4, %rsi
	xorl	%edi, %edi
	addq	%rax, %rsi
	cmpb	$78, 75(%rsi)
	jne	.Lhrdbf_484
	cmpb	$0, 77(%rsi)
	jne	.Lhrdbf_484
	xorl	%edi, %edi
	cmpb	$16, 76(%rsi)
	setbe	%dil
	jmp	.Lhrdbf_484
	.p2align 4,,10
	.p2align 3
.Lhrdbf_499:
	salq	$4, %r8
	cmpb	$67, 75(%r8,%rdx)
	jne	.Lhrdbf_484
	movzbl	76(%rax), %eax
	cmpw	%ax, 34252(%rcx)
	jne	.Lhrdbf_484
	movl	34352(%rcx), %eax
	xorl	%edi, %edi
	testl	%eax, %eax
	sete	%dil
	jmp	.Lhrdbf_484
	.size	hrdbf_app_relation_shape, .-hrdbf_app_relation_shape
	.p2align 4
	.type	hrdbf_app_relation_reaches, @function
hrdbf_app_relation_reaches:
.Lhrdbf_entry_hrdbf_app_relation_reaches:
	movl	$1, %eax
	cmpl	%esi, %edi
	je	.Lhrdbf_508
	pushq	%r13
	xorl	%eax, %eax
	pushq	%r12
	movl	%edx, %r12d
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	btl	%edi, %edx
	jc	.Lhrdbf_500
	btsl	%edi, %r12d
	movl	%edi, %edi
	movl	%esi, %r13d
	xorl	%ebx, %ebx
	imulq	$160912, %rdi, %rbp
	jmp	.Lhrdbf_503
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_502:
	addq	$1, %rbx
	cmpq	$8, %rbx
	je	.Lhrdbf_511
.Lhrdbf_503:
	movl	hrdbf_wa_tab+156640(%rbp,%rbx,4), %eax
	testl	%eax, %eax
	je	.Lhrdbf_502
	movl	%r12d, %edx
	movl	%r13d, %esi
	movl	%ebx, %edi
	call .Lhrdbf_entry_hrdbf_app_relation_reaches
	testl	%eax, %eax
	je	.Lhrdbf_502
.Lhrdbf_500:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_511:
	addq	$8, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_508:
	ret
	.size	hrdbf_app_relation_reaches, .-hrdbf_app_relation_reaches
	.p2align 4
	.type	hrdbf_app_fieldmeta, @function
hrdbf_app_fieldmeta:
.Lhrdbf_entry_hrdbf_app_fieldmeta:
	movl	hrdbf_wa_cur(%rip), %ecx
	cmpl	$1, %esi
	movl	$0, %eax
	movl	$hrdbf_metadata_empty.0, %edx
	cmova	%rax, %rdx
	imulq	$160912, %rcx, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_524
	testq	%rdi, %rdi
	je	.Lhrdbf_524
	movzwl	hrdbf_wa_tab+36(%rax), %r8d
	xorl	%eax, %eax
	cmpq	%rdi, %r8
	jb	.Lhrdbf_514
	subq	$1, %rdi
	cmpl	$2, %esi
	je	.Lhrdbf_515
	ja	.Lhrdbf_516
	testl	%esi, %esi
	je	.Lhrdbf_530
	imulq	$10057, %rcx, %rcx
	movl	$1, %eax
	addq	%rdi, %rcx
	salq	$4, %rcx
	leaq	hrdbf_wa_tab+75(%rcx), %rdx
	jmp	.Lhrdbf_514
	.p2align 4,,10
	.p2align 3
.Lhrdbf_524:
	xorl	%eax, %eax
.Lhrdbf_514:
	xchgq	%rdx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_516:
	cmpl	$3, %esi
	jne	.Lhrdbf_514
	imulq	$10057, %rcx, %rcx
	leaq	4(%rdi,%rcx), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+13(%rdx), %edx
	jmp	.Lhrdbf_514
	.p2align 4,,10
	.p2align 3
.Lhrdbf_515:
	imulq	$10057, %rcx, %rcx
	leaq	4(%rdi,%rcx), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+12(%rdx), %edx
	jmp	.Lhrdbf_514
	.p2align 4,,10
	.p2align 3
.Lhrdbf_530:
	imulq	$10057, %rcx, %rcx
	leaq	4(%rdi,%rcx), %rdx
	addq	%rcx, %rdi
	salq	$4, %rdx
	salq	$4, %rdi
	addq	$hrdbf_wa_tab, %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_521:
	cmpb	$0, hrdbf_wa_tab+64(%rdi,%rax)
	je	.Lhrdbf_514
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_521
	jmp	.Lhrdbf_514
	.size	hrdbf_app_fieldmeta, .-hrdbf_app_fieldmeta
	.p2align 4
	.type	hrdbf_transfer_memo_profile, @function
hrdbf_transfer_memo_profile:
.Lhrdbf_entry_hrdbf_transfer_memo_profile:
	xorl	%esi, %esi
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_601
	movq	%rdi, %rax
	movq	32960(%rdi), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_601
	movq	48(%rax), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbf_601
	cmpq	32976(%rax), %rdx
	je	.Lhrdbf_607
.Lhrdbf_601:
	movl	%esi, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_607:
	movq	32984(%rax), %rcx
	cmpq	$511, %rcx
	jbe	.Lhrdbf_601
	cmpb	$0, 14(%rdi)
	jne	.Lhrdbf_601
	cmpb	$0, 15(%rdi)
	jne	.Lhrdbf_601
	cmpb	$1, 28(%rdi)
	ja	.Lhrdbf_601
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$24, %rsp
	movzbl	(%rdi), %r8d
	cmpb	$-125, %r8b
	je	.Lhrdbf_608
	cmpb	$-11, %r8b
	jne	.Lhrdbf_531
	movl	(%rdx), %esi
	bswap	%esi
	movl	%esi, %r10d
	movzwl	6(%rdx), %esi
	rolw	$8, %si
	movzwl	%si, %r14d
	testq	%r14, %r14
	sete	%sil
.Lhrdbf_534:
	testq	%r10, %r10
	je	.Lhrdbf_575
	testb	%sil, %sil
	jne	.Lhrdbf_575
	movq	%r10, %rsi
	imulq	%r14, %rsi
	cmpq	%rcx, %rsi
	jb	.Lhrdbf_575
	cmpq	$1073741824, %rsi
	ja	.Lhrdbf_575
	movzwl	36(%rax), %ebp
	testl	%ebp, %ebp
	je	.Lhrdbf_575
	cmpb	$-125, %r8b
	movl	$10, %ebx
	movl	$4, %r9d
	movzwl	%bp, %r11d
	cmovne	%r9d, %ebx
	movl	$261, %r13d
	salq	$4, %r11
	xorl	%esi, %esi
	xorl	%r12d, %r12d
	jmp	.Lhrdbf_537
	.p2align 4,,10
	.p2align 3
.Lhrdbf_535:
	cmpb	$67, %r9b
	je	.Lhrdbf_536
	cmpb	$78, %r9b
	je	.Lhrdbf_536
	subl	$68, %r9d
	cmpb	$8, %r9b
	ja	.Lhrdbf_575
	btq	%r9, %r13
	jnc	.Lhrdbf_575
.Lhrdbf_536:
	addq	$16, %rsi
	cmpq	%r11, %rsi
	je	.Lhrdbf_609
.Lhrdbf_537:
	cmpb	$0, 50(%rdi,%rsi,2)
	jne	.Lhrdbf_575
	movzbl	75(%rax,%rsi), %r9d
	cmpb	$77, %r9b
	jne	.Lhrdbf_535
	movzbl	76(%rax,%rsi), %r9d
	cmpl	%ebx, %r9d
	jne	.Lhrdbf_575
	movl	$1, %r12d
	jmp	.Lhrdbf_536
.Lhrdbf_615:
	movl	$9, %edi
	leaq	1(%r10,%rsi), %r15
	movb	%dl, 23(%rsp)
	leaq	(%r10,%rsi), %rcx
	subl	%esi, %edi
	addq	%rdi, %r15
	xorl	%edi, %edi
	jmp	.Lhrdbf_546
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_611:
	leaq	(%rdi,%rdi,4), %rsi
	addq	$1, %rcx
	leaq	-48(%rdx,%rsi,2), %rdi
	cmpq	%rcx, %r15
	je	.Lhrdbf_610
.Lhrdbf_546:
	movzbl	(%rcx), %edx
	leal	-48(%rdx), %esi
	cmpb	$9, %sil
	jbe	.Lhrdbf_611
	.p2align 4
	.p2align 3
.Lhrdbf_575:
	xorl	%esi, %esi
.Lhrdbf_531:
	addq	$24, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_608:
	movl	(%rdx), %r10d
	movl	$512, %r14d
	jmp	.Lhrdbf_534
.Lhrdbf_609:
	xorl	%esi, %esi
	testl	%r12d, %r12d
	je	.Lhrdbf_531
	leal	-1(%rbp), %esi
	leaq	75(%rax), %rbx
	salq	$4, %rsi
	leaq	91(%rax,%rsi), %r15
	movl	%r8d, %esi
	movq	%r10, %r8
	jmp	.Lhrdbf_554
.Lhrdbf_538:
	addq	$16, %rbx
	cmpq	%r15, %rbx
	je	.Lhrdbf_612
.Lhrdbf_554:
	cmpb	$77, (%rbx)
	jne	.Lhrdbf_538
	movl	16(%rax), %r12d
	testl	%r12d, %r12d
	je	.Lhrdbf_538
	movzwl	32(%rax), %r10d
	movzwl	3(%rbx), %edi
	xorl	%ebp, %ebp
	movq	%r15, %r11
	movzwl	34(%rax), %r13d
	movzbl	1(%rbx), %r9d
	addq	%rdi, %r10
	addq	(%rax), %r10
.Lhrdbf_553:
	cmpb	$4, %r9b
	jne	.Lhrdbf_613
.Lhrdbf_539:
	movl	(%r10), %edi
	testq	%rdi, %rdi
	je	.Lhrdbf_614
.Lhrdbf_543:
	cmpq	%r8, %rdi
	jnb	.Lhrdbf_575
	imulq	%r14, %rdi
	cmpq	%rcx, %rdi
	jnb	.Lhrdbf_575
	cmpq	$511, %rdi
	jbe	.Lhrdbf_575
	cmpb	$-125, %sil
	je	.Lhrdbf_549
.Lhrdbf_550:
	addl	$1, %ebp
	addq	%r13, %r10
	cmpl	%r12d, %ebp
	jne	.Lhrdbf_553
.Lhrdbf_604:
	movq	%r11, %r15
	jmp	.Lhrdbf_538
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_552:
	addq	$1, %rdi
	cmpq	%rcx, %rdi
	jnb	.Lhrdbf_551
.Lhrdbf_549:
	cmpb	$26, (%rdx,%rdi)
	jne	.Lhrdbf_552
.Lhrdbf_551:
	cmpq	%rdi, %rcx
	jne	.Lhrdbf_550
	xorl	%esi, %esi
	jmp	.Lhrdbf_531
	.p2align 4,,10
	.p2align 3
.Lhrdbf_613:
	movq	%rcx, 8(%rsp)
	movq	%rdx, (%rsp)
	movl	%esi, %edx
.Lhrdbf_540:
	xorl	%esi, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_541:
	cmpb	$32, (%r10,%rsi)
	jne	.Lhrdbf_615
	addq	$1, %rsi
	cmpq	$10, %rsi
	jne	.Lhrdbf_541
	addl	$1, %ebp
	addq	%r13, %r10
	cmpl	%ebp, %r12d
	jne	.Lhrdbf_540
.Lhrdbf_605:
	movl	%edx, %esi
	movq	8(%rsp), %rcx
	movq	(%rsp), %rdx
	movq	%r11, %r15
	jmp	.Lhrdbf_538
	.p2align 4,,10
	.p2align 3
.Lhrdbf_610:
	movzbl	23(%rsp), %edx
	testq	%rdi, %rdi
	je	.Lhrdbf_616
	movl	%edx, %esi
	movq	8(%rsp), %rcx
	movq	(%rsp), %rdx
	jmp	.Lhrdbf_543
.Lhrdbf_614:
	addl	$1, %ebp
	addq	%r13, %r10
	cmpl	%r12d, %ebp
	jne	.Lhrdbf_539
	jmp	.Lhrdbf_604
.Lhrdbf_616:
	addl	$1, %ebp
	addq	%r13, %r10
	cmpl	%r12d, %ebp
	jne	.Lhrdbf_540
	jmp	.Lhrdbf_605
.Lhrdbf_612:
	movl	$1, %esi
	jmp	.Lhrdbf_531
	.size	hrdbf_transfer_memo_profile, .-hrdbf_transfer_memo_profile
	.p2align 4
	.type	hrdbf_transfer_plain_profile, @function
hrdbf_transfer_plain_profile:
.Lhrdbf_entry_hrdbf_transfer_plain_profile:
	xorl	%edx, %edx
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_617
	movq	32960(%rdi), %rax
	testq	%rax, %rax
	je	.Lhrdbf_617
	cmpb	$3, (%rax)
	je	.Lhrdbf_632
.Lhrdbf_617:
	movl	%edx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_632:
	cmpb	$0, 14(%rax)
	jne	.Lhrdbf_617
	cmpb	$0, 15(%rax)
	jne	.Lhrdbf_617
	movzbl	28(%rax), %ecx
	notl	%esi
	testl	%ecx, %esi
	jne	.Lhrdbf_617
	cmpq	$0, 48(%rdi)
	jne	.Lhrdbf_617
	movzwl	36(%rdi), %esi
	testw	%si, %si
	je	.Lhrdbf_627
	salq	$4, %rsi
	xorl	%edx, %edx
	movq	$-2572, %r8
	jmp	.Lhrdbf_619
	.p2align 4,,10
	.p2align 3
.Lhrdbf_633:
	btq	%rcx, %r8
	jc	.Lhrdbf_630
	cmpb	$0, 50(%rax,%rdx,2)
	jne	.Lhrdbf_630
	addq	$16, %rdx
	cmpq	%rdx, %rsi
	je	.Lhrdbf_627
.Lhrdbf_619:
	movzbl	75(%rdi,%rdx), %ecx
	subl	$67, %ecx
	cmpb	$11, %cl
	jbe	.Lhrdbf_633
.Lhrdbf_630:
	xorl	%edx, %edx
	movl	%edx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_627:
	movl	$1, %edx
	jmp	.Lhrdbf_617
	.size	hrdbf_transfer_plain_profile, .-hrdbf_transfer_plain_profile
	.p2align 4
	.type	hrdbf_transfer_project, @function
hrdbf_transfer_project:
.Lhrdbf_entry_hrdbf_transfer_project:
	movl	$0, 512(%rdx)
	testq	%rdi, %rdi
	je	.Lhrdbf_679
	movq	8(%rdi), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbf_679
	movq	(%rdi), %r11
	testq	%r11, %r11
	je	.Lhrdbf_681
	pushq	%r15
	xorl	%eax, %eax
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%rsi, %r12
	xorl	%esi, %esi
	pushq	%rbp
	movq	%rdx, %rbp
	pushq	%rbx
	subq	$16, %rsp
	cmpq	$3072, %rcx
	jbe	.Lhrdbf_638
	jmp	.Lhrdbf_642
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_641:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbf_640
.Lhrdbf_638:
	cmpb	$44, (%r11,%rax)
	jne	.Lhrdbf_641
	cmpq	%rax, %rsi
	je	.Lhrdbf_642
.Lhrdbf_640:
	movq	%rax, %r14
	subq	%rsi, %r14
	cmpq	$11, %r14
	ja	.Lhrdbf_642
	movl	512(%rbp), %edx
	cmpl	$255, %edx
	ja	.Lhrdbf_642
	movzwl	36(%r12), %ebx
	testl	%ebx, %ebx
	je	.Lhrdbf_642
	leaq	(%r11,%rsi), %r13
	leaq	64(%r12), %r9
	xorl	%r10d, %r10d
	movq	%rcx, %rsi
	.p2align 4
	.p2align 3
.Lhrdbf_652:
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_643:
	cmpb	$0, (%r9,%rcx)
	je	.Lhrdbf_644
	addq	$1, %rcx
	cmpq	$11, %rcx
	jne	.Lhrdbf_643
.Lhrdbf_644:
	cmpq	%rcx, %r14
	je	.Lhrdbf_684
.Lhrdbf_646:
	addl	$1, %r10d
	addq	$16, %r9
	cmpl	%ebx, %r10d
	jne	.Lhrdbf_652
.Lhrdbf_642:
	addq	$16, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_684:
	movq	%rsi, (%rsp)
	xorl	%r8d, %r8d
	movq	%r14, 8(%rsp)
	jmp	.Lhrdbf_650
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_686:
	addq	$1, %r8
	cmpq	%r8, %rcx
	je	.Lhrdbf_685
.Lhrdbf_650:
	movzbl	(%r9,%r8), %esi
	leal	-97(%rsi), %r14d
	leal	-32(%rsi), %edi
	cmpb	$26, %r14b
	cmovb	%edi, %esi
	movzbl	0(%r13,%r8), %edi
	leal	-97(%rdi), %r15d
	leal	-32(%rdi), %r14d
	cmpb	$26, %r15b
	cmovb	%r14d, %edi
	cmpb	%sil, %dil
	je	.Lhrdbf_686
	movq	(%rsp), %rsi
	movq	8(%rsp), %r14
	cmpq	%r8, %rcx
	jne	.Lhrdbf_646
	movq	%rsi, %rcx
	jmp	.Lhrdbf_651
	.p2align 4,,10
	.p2align 3
.Lhrdbf_685:
	movq	(%rsp), %rcx
.Lhrdbf_651:
	cmpl	%r10d, %ebx
	je	.Lhrdbf_642
	xorl	%ebx, %ebx
	testl	%edx, %edx
	je	.Lhrdbf_653
	movl	%edx, %ebx
	leal	1(%r10), %r8d
	movq	%rbp, %rsi
	leaq	0(%rbp,%rbx,2), %r9
	jmp	.Lhrdbf_654
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_687:
	addq	$2, %rsi
	cmpq	%rsi, %r9
	je	.Lhrdbf_653
.Lhrdbf_654:
	movzwl	(%rsi), %edi
	cmpl	%r8d, %edi
	jne	.Lhrdbf_687
	jmp	.Lhrdbf_642
.Lhrdbf_653:
	addl	$1, %edx
	addl	$1, %r10d
	movl	%edx, 512(%rbp)
	movw	%r10w, 0(%rbp,%rbx,2)
	cmpq	%rax, %rcx
	je	.Lhrdbf_637
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbf_642
	cmpq	%rcx, %rax
	jnb	.Lhrdbf_637
	movq	%rax, %rsi
	jmp	.Lhrdbf_638
.Lhrdbf_637:
	addq	$16, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_681:
	xorl	%eax, %eax
	ret
.Lhrdbf_679:
	movl	$1, %eax
	ret
	.size	hrdbf_transfer_project, .-hrdbf_transfer_project
	.p2align 4
	.type	hrdbf_transfer_options_ok, @function
hrdbf_transfer_options_ok:
.Lhrdbf_entry_hrdbf_transfer_options_ok:
	movl	$1, %eax
	testq	%rdi, %rdi
	je	.Lhrdbf_688
	xorl	%eax, %eax
	cmpq	$1, 48(%rdi)
	jbe	.Lhrdbf_698
.Lhrdbf_688:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_698:
	movq	32(%rdi), %rdx
	cmpq	$3, %rdx
	ja	.Lhrdbf_688
	movq	40(%rdi), %rcx
	testq	%rcx, %rcx
	js	.Lhrdbf_688
	cmpq	$2, %rdx
	je	.Lhrdbf_699
	testq	%rcx, %rcx
	sete	%al
	cmpq	$1, %rdx
	sete	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_699:
	testq	%rcx, %rcx
	je	.Lhrdbf_688
	xorl	%eax, %eax
	cmpq	$0, 24(%rdi)
	sete	%al
	ret
	.size	hrdbf_transfer_options_ok, .-hrdbf_transfer_options_ok
	.section	.rodata
.Lhrdbf_C14:
	.string	".csv"
.Lhrdbf_C15:
	.string	".txt"
.Lhrdbf_C16:
	.string	".sdf"
	.text
	.p2align 4
	.type	hrdbf_text_path, @function
hrdbf_text_path:
.Lhrdbf_entry_hrdbf_text_path:
	leaq	-1(%rsi), %rax
	movl	%edx, %r10d
	movq	%rcx, %r9
	xorl	%edx, %edx
	movq	%rsi, %rcx
	cmpq	$4094, %rax
	jbe	.Lhrdbf_701
	jmp	.Lhrdbf_703
	.p2align 4,,10
	.p2align 3
.Lhrdbf_732:
	cmpb	$46, %al
	leaq	1(%rdx), %rax
	cmove	%rdx, %rcx
	cmpq	%rax, %rsi
	je	.Lhrdbf_731
.Lhrdbf_723:
	movq	%rax, %rdx
.Lhrdbf_701:
	movzbl	(%rdi,%rdx), %eax
	testb	%al, %al
	je	.Lhrdbf_703
	movb	%al, (%r9,%rdx)
	cmpb	$47, %al
	je	.Lhrdbf_722
	cmpb	$92, %al
	jne	.Lhrdbf_732
.Lhrdbf_722:
	leaq	1(%rdx), %rax
	movq	%rsi, %rcx
	cmpq	%rax, %rsi
	jne	.Lhrdbf_723
.Lhrdbf_731:
	movzbl	-1(%rdi,%rax), %esi
	cmpb	$47, %sil
	je	.Lhrdbf_703
	cmpb	$92, %sil
	je	.Lhrdbf_703
	cmpq	%rax, %rcx
	je	.Lhrdbf_733
	movq	%rax, %rdx
	subq	%rcx, %rdx
	cmpq	$4, %rdx
	jne	.Lhrdbf_703
	movzbl	1(%rdi,%rcx), %edx
	leal	-97(%rdx), %esi
	testl	%r8d, %r8d
	jne	.Lhrdbf_734
	cmpb	$25, %sil
	ja	.Lhrdbf_713
	cmpb	$99, %dl
	je	.Lhrdbf_720
.Lhrdbf_710:
	subl	$32, %edx
.Lhrdbf_718:
	cmpb	$84, %dl
	jne	.Lhrdbf_703
	movzbl	2(%rdi,%rcx), %edx
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %esi
	cmpb	$26, %r8b
	cmovb	%esi, %edx
	cmpb	$88, %dl
	jne	.Lhrdbf_703
	movzbl	3(%rdi,%rcx), %edx
	leal	-97(%rdx), %esi
	leal	-32(%rdx), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %edx
	cmpb	$84, %dl
	jne	.Lhrdbf_703
.Lhrdbf_730:
	movq	%rax, %rdx
	jmp	.Lhrdbf_707
.Lhrdbf_734:
	cmpb	$25, %sil
	ja	.Lhrdbf_709
	cmpb	$115, %dl
	jne	.Lhrdbf_710
.Lhrdbf_719:
	movzbl	2(%rdi,%rcx), %edx
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %esi
	cmpb	$26, %r8b
	cmovb	%esi, %edx
	cmpb	$68, %dl
	jne	.Lhrdbf_703
	movzbl	3(%rdi,%rcx), %edx
	leal	-97(%rdx), %esi
	leal	-32(%rdx), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %edx
	cmpb	$70, %dl
	je	.Lhrdbf_730
.Lhrdbf_703:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_733:
	movl	$.Lhrdbf_C15, %ecx
	testl	%r10d, %r10d
	je	.Lhrdbf_735
.Lhrdbf_706:
	addq	$5, %rdx
	cmpq	$4095, %rdx
	ja	.Lhrdbf_703
	movl	(%rcx), %ecx
	movl	%ecx, (%r9,%rax)
.Lhrdbf_707:
	movb	$0, (%r9,%rdx)
	movl	$1, %eax
	ret
.Lhrdbf_735:
	testl	%r8d, %r8d
	movl	$.Lhrdbf_C14, %ecx
	movl	$.Lhrdbf_C16, %esi
	cmovne	%rsi, %rcx
	jmp	.Lhrdbf_706
.Lhrdbf_713:
	cmpb	$67, %dl
	jne	.Lhrdbf_718
.Lhrdbf_720:
	movzbl	2(%rdi,%rcx), %edx
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %esi
	cmpb	$26, %r8b
	cmovb	%esi, %edx
	cmpb	$83, %dl
	jne	.Lhrdbf_703
	movzbl	3(%rdi,%rcx), %edx
	leal	-97(%rdx), %esi
	leal	-32(%rdx), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %edx
	cmpb	$86, %dl
	jne	.Lhrdbf_703
	jmp	.Lhrdbf_730
	.p2align 4,,10
	.p2align 3
.Lhrdbf_709:
	cmpb	$83, %dl
	jne	.Lhrdbf_718
	jmp	.Lhrdbf_719
	.size	hrdbf_text_path, .-hrdbf_text_path
	.p2align 4
	.type	hrdbf_file_write_memo_locked.part.0, @function
hrdbf_file_write_memo_locked.part.0:
.Lhrdbf_entry_hrdbf_file_write_memo_locked.part.0:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$32, %rsp
	movq	32976(%rdi), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_739
	movq	32984(%rbx), %rax
	cmpq	$7, %rax
	jbe	.Lhrdbf_739
	movq	%rdx, %rbp
	movq	(%rbx), %rdx
	movq	%rsi, %r12
	movq	%rcx, %r13
	cmpb	$-11, (%rdx)
	je	.Lhrdbf_826
	movl	(%rdi), %esi
	leal	-1(%rsi), %edx
	movl	%esi, 8(%rsp)
	cmpl	$2097151, %edx
	ja	.Lhrdbf_739
	salq	$9, %rsi
	movq	%rsi, 16(%rsp)
	cmpq	%rax, %rsi
	jb	.Lhrdbf_739
	movl	$4, %eax
	cmpq	$1073741822, %rsi
	ja	.Lhrdbf_736
	movl	$1073741822, %edx
	subq	%rsi, %rdx
	cmpq	%rbp, %rdx
	jb	.Lhrdbf_736
	leaq	2(%rbp), %r14
	movl	$9, %r15d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	addq	%r14, %rsi
	movl	$34, %r10d
	movl	$3, %edx
	movq	%r15, %rax
	movq	%rsi, 24(%rsp)
	movq	$-1, %r8
	syscall
	movq	%rax, %r15
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_742
	testq	%r15, %r15
	je	.Lhrdbf_742
	movq	32984(%rbx), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbf_753
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_754:
	movq	32976(%rbx), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, (%r15,%rax)
	movq	32984(%rbx), %rdx
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.Lhrdbf_754
.Lhrdbf_753:
	movq	16(%rsp), %r10
	leaq	(%r15,%rdx), %rax
	leaq	(%r15,%r10), %rsi
	cmpq	%r10, %rdx
	jnb	.Lhrdbf_759
	movq	%rsi, %rdx
	subq	%rax, %rdx
	andl	$1, %edx
	je	.Lhrdbf_758
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	je	.Lhrdbf_759
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_758:
	movb	$0, (%rax)
	addq	$2, %rax
	movb	$0, -1(%rax)
	cmpq	%rax, %rsi
	jne	.Lhrdbf_758
.Lhrdbf_759:
	leaq	0(%rbp,%r10), %rcx
	movq	%rsi, %rax
	subq	%rsi, %r12
	addq	%r15, %rcx
	testq	%rbp, %rbp
	je	.Lhrdbf_757
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_761:
	movzbl	(%r12,%rax), %edx
	addq	$1, %rax
	movb	%dl, -1(%rax)
	cmpq	%rax, %rcx
	jne	.Lhrdbf_761
.Lhrdbf_757:
	movq	24(%rsp), %rax
	addq	$513, %rbp
	movl	$6682, %edx
	movl	$18, %r8d
	shrq	$9, %rbp
	addl	8(%rsp), %ebp
	movw	%dx, -2(%r15,%rax)
	movl	%ebp, 12(%rsp)
	movl	%ebp, (%r15)
	.p2align 4
	.p2align 3
.Lhrdbf_760:
	movq	34048(%rbx), %rdi
	movq	%r8, %rax
	movq	%r14, %rdx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_760
	testq	%rax, %rax
	jle	.Lhrdbf_775
	cmpq	%rax, %r14
	jb	.Lhrdbf_775
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %r14
	jne	.Lhrdbf_760
	movq	%r15, %rsi
	movl	$4, %edx
	movl	$18, %r8d
	.p2align 4
	.p2align 3
.Lhrdbf_769:
	movq	34048(%rbx), %rdi
	movq	%r14, %r10
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_769
	testq	%rax, %rax
	jle	.Lhrdbf_775
	cmpq	%rax, %rdx
	jb	.Lhrdbf_775
	addq	%rax, %rsi
	addq	%rax, %r14
	subq	%rax, %rdx
	jne	.Lhrdbf_769
	movq	34048(%rbx), %rdi
	movq	24(%rsp), %rsi
	movl	$77, %eax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_827
	movl	$11, %r8d
	movq	32976(%rbx), %rdi
	movq	32984(%rbx), %rsi
	movq	%r8, %rax
	syscall
	movq	24(%rsp), %rsi
	testq	%rax, %rax
	js	.Lhrdbf_828
	movq	%r15, 32976(%rbx)
	movl	8(%rsp), %eax
	movq	%rsi, 32984(%rbx)
	movq	%r15, 48(%rbx)
	movq	%rsi, 56(%rbx)
.Lhrdbf_751:
	movl	%eax, 0(%r13)
	xorl	%eax, %eax
	jmp	.Lhrdbf_736
	.p2align 4,,10
	.p2align 3
.Lhrdbf_739:
	movl	$1, %eax
.Lhrdbf_736:
	addq	$32, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_826:
	leaq	24(%rsp), %rdx
	leaq	8(%rsp), %rcx
	movq	%rax, %rsi
	pushq	%rdx
	movq	%rbp, %rdx
	leaq	24(%rsp), %r9
	leaq	20(%rsp), %r8
	call .Lhrdbf_entry_hrdbf_local_fpt_plan
	popq	%rcx
	testl	%eax, %eax
	jne	.Lhrdbf_736
	movl	$9, %r14d
	movq	24(%rsp), %rsi
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$34, %r10d
	movq	$-1, %r8
	movl	$3, %edx
	movq	%r14, %rax
	syscall
	movq	%rax, %r14
	cmpq	$-4095, %rax
	jnb	.Lhrdbf_742
	testq	%rax, %rax
	je	.Lhrdbf_742
	xorl	%eax, %eax
	cmpq	$0, 32984(%rbx)
	je	.Lhrdbf_746
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_743:
	movq	32976(%rbx), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, (%r14,%rax)
	addq	$1, %rax
	cmpq	32984(%rbx), %rax
	jb	.Lhrdbf_743
.Lhrdbf_746:
	movq	16(%rsp), %r10
	movl	12(%rsp), %r8d
	movq	%rbp, %rdx
	movq	%r12, %rcx
	movq	%r14, %rdi
	movq	%r10, %rsi
	call .Lhrdbf_entry_hrdbf_local_fpt_fill
	movq	24(%rsp), %rdx
	leaq	(%r14,%r10), %rsi
	movl	$18, %r8d
	subq	%r10, %rdx
	je	.Lhrdbf_745
	.p2align 4
	.p2align 3
.Lhrdbf_744:
	movq	34048(%rbx), %rdi
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_744
	testq	%rax, %rax
	jle	.Lhrdbf_825
	cmpq	%rax, %rdx
	jb	.Lhrdbf_825
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_744
.Lhrdbf_745:
	movq	%r14, %rsi
	movl	$4, %edx
	xorl	%r10d, %r10d
	movl	$18, %r8d
	.p2align 4
	.p2align 3
.Lhrdbf_747:
	movq	34048(%rbx), %rdi
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_747
	testq	%rax, %rax
	jle	.Lhrdbf_825
	cmpq	%rax, %rdx
	jb	.Lhrdbf_825
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_747
	movq	32976(%rbx), %rdi
	movq	32984(%rbx), %rsi
	movl	$11, %eax
	syscall
	movq	24(%rsp), %rsi
	testq	%rax, %rax
	js	.Lhrdbf_749
	movq	%r14, 32976(%rbx)
	movl	8(%rsp), %eax
	movq	%rsi, 32984(%rbx)
	movq	%r14, 48(%rbx)
	movq	%rsi, 56(%rbx)
	jmp	.Lhrdbf_751
	.p2align 4,,10
	.p2align 3
.Lhrdbf_742:
	addq	$32, %rsp
	movl	$8, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_775:
	movl	$11, %eax
	movq	24(%rsp), %rsi
	movq	%r15, %rdi
	xorl	%edx, %edx
	syscall
.Lhrdbf_752:
	movl	$7, %eax
	jmp	.Lhrdbf_736
	.p2align 4,,10
	.p2align 3
.Lhrdbf_825:
	movq	24(%rsp), %rsi
.Lhrdbf_749:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r14, %rdi
	syscall
	jmp	.Lhrdbf_752
.Lhrdbf_827:
	movq	24(%rsp), %rsi
	movl	$11, %eax
	movq	%r15, %rdi
	syscall
	jmp	.Lhrdbf_752
.Lhrdbf_828:
	movq	%r8, %rax
	movq	%r15, %rdi
	syscall
	jmp	.Lhrdbf_752
	.size	hrdbf_file_write_memo_locked.part.0, .-hrdbf_file_write_memo_locked.part.0
	.p2align 4
	.type	hrntx_ts_key.part.0, @function
hrntx_ts_key.part.0:
.Lhrdbf_entry_hrntx_ts_key.part.0:
	movl	%edi, %edi
	pushq	%r15
	movl	%esi, %r9d
	movabs	$4137408090565272301, %rax
	subq	$1721120, %rdi
	pushq	%r14
	movabs	$3234497591006606311, %r10
	pushq	%r13
	pushq	%r12
	movq	%rdx, %r12
	mulq	%rdi
	pushq	%rbp
	pushq	%rbx
	movq	%rdx, %rcx
	movq	%rdx, %r8
	shrq	$15, %rcx
	imulq	$146097, %rcx, %rax
	subq	$40, %rsp
	subq	%rax, %rdi
	movabs	$-1896998432287073591, %rax
	mulq	%rdi
	movq	%rdi, %rcx
	movq	%rdx, %rsi
	movq	%rdx, %rdi
	movq	%rcx, %rdx
	shrq	$2, %rdx
	shrq	$15, %rsi
	movq	%rdx, %rax
	addq	%rcx, %rsi
	shrq	$17, %rdi
	mulq	%r10
	movabs	$7429236654343298871, %rax
	shrq	$6, %rdx
	subq	%rdx, %rsi
	subq	%rdi, %rsi
	mulq	%rsi
	movq	%rsi, %rax
	shrq	$2, %rsi
	subq	%rdx, %rax
	shrq $1, %rax
	leaq	(%rdx,%rax), %rdi
	movq	%r8, %rdx
	shrq	$15, %rdx
	shrq	$8, %rdi
	leaq	(%rdx,%rdx,4), %rax
	leaq	(%rax,%rax,4), %r8
	movabs	$2070078458244228039, %rax
	mulq	%rsi
	movq	%rsi, %rax
	salq	$4, %r8
	addq	%rdi, %r8
	shrq	$10, %rdx
	addq	%rdx, %rcx
	mulq	%r10
	leaq	(%rdi,%rdi,8), %rax
	leaq	(%rdi,%rax,8), %rax
	leaq	(%rax,%rax,4), %rax
	movq	%rdx, %rsi
	shrq	$6, %rsi
	subq	%rsi, %rcx
	subq	%rax, %rcx
	movabs	$3858142551364089227, %rax
	leaq	2(%rcx,%rcx,4), %rsi
	mulq	%rsi
	movq	%rdx, %rdi
	shrq	$5, %rdi
	addq	$1, %rcx
	leaq	(%rdi,%rdi,8), %rax
	movq	%rax, %rdx
	salq	$4, %rdx
	leaq	2(%rax,%rdx), %rdx
	movabs	$-3689348814741910323, %rax
	mulq	%rdx
	shrq	$2, %rdx
	subq	%rdx, %rcx
	cmpq	$1529, %rsi
	ja	.Lhrdbf_830
	addq	$3, %rdi
.Lhrdbf_831:
	movl	%r9d, %edx
	movl	%r9d, %ebx
	movl	$2290649225, %esi
	imulq	$274877907, %rdx, %rdx
	movq	%rdx, %rax
	shrq	$38, %rdx
	shrq	$38, %rax
	imull	$1000, %eax, %eax
	subl	%eax, %ebx
	movl	%edx, %eax
	imulq	%rsi, %rax
	movq	%rax, %r11
	shrq	$37, %r11
	movl	%r11d, %r10d
	imull	$60, %r11d, %r9d
	movq	%r11, %rax
	imulq	%rsi, %r10
	subl	%r9d, %edx
	movabs	$2951479051793528259, %r9
	movq	%r10, %rsi
	movl	%edx, %r14d
	shrq	$37, %rsi
	imull	$60, %esi, %edx
	movq	%rsi, %r10
	movl	$3435973837, %esi
	subl	%edx, %eax
	movq	%r8, %rdx
	movl	%eax, %r13d
	shrq	$3, %rdx
	movabs	$2361183241434822607, %rax
	mulq	%rdx
	shrq	$4, %rdx
	movl	%edx, %eax
	imulq	%rsi, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %eax
	addl	%eax, %eax
	subl	%eax, %edx
	movq	%r8, %rax
	shrq	$2, %rax
	movl	%edx, 12(%rsp)
	mulq	%r9
	shrq	$2, %rdx
	movl	%edx, %r9d
	movl	%edx, %r15d
	imulq	%rsi, %r9
	shrq	$35, %r9
	leal	(%r9,%r9,4), %eax
	movabs	$-3689348814741910323, %r9
	addl	%eax, %eax
	subl	%eax, %r15d
	movq	%r8, %rax
	mulq	%r9
	movl	%r15d, 16(%rsp)
	shrq	$3, %rdx
	movl	%edx, %eax
	movl	%edx, %r11d
	imulq	%rsi, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %eax
	addl	%eax, %eax
	subl	%eax, %r11d
	movl	%r8d, %eax
	imulq	%rsi, %rax
	movl	%r11d, 20(%rsp)
	movl	%r14d, %r11d
	imulq	%rsi, %r11
	shrq	$35, %rax
	leal	(%rax,%rax,4), %eax
	shrq	$35, %r11
	addl	%eax, %eax
	subl	%eax, %r8d
	movq	%rdi, %rax
	mulq	%r9
	movzbl	%r8b, %r8d
	movq	%rdx, %rbp
	shrq	$3, %rbp
	leaq	0(%rbp,%rbp,4), %rax
	movzbl	%bpl, %ebp
	addq	%rax, %rax
	subq	%rax, %rdi
	movq	%rcx, %rax
	mulq	%r9
	movl	%r10d, %r9d
	movzbl	%dil, %edi
	imulq	%rsi, %r9
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rax
	shrq	$35, %r9
	movzbl	%dl, %edx
	addq	%rax, %rax
	subq	%rax, %rcx
	leal	(%r9,%r9,4), %eax
	movzbl	%r9b, %r9d
	addl	%eax, %eax
	movzbl	%cl, %ecx
	subl	%eax, %r10d
	movl	%r10d, 24(%rsp)
	movl	%r13d, %r10d
	imulq	%rsi, %r10
	shrq	$35, %r10
	leal	(%r10,%r10,4), %eax
	movzbl	%r10b, %r10d
	addl	%eax, %eax
	subl	%eax, %r13d
	leal	(%r11,%r11,4), %eax
	movzbl	%r11b, %r11d
	addl	%eax, %eax
	movzbl	%r13b, %r13d
	subl	%eax, %r14d
	movl	%ebx, %eax
	movl	%r14d, 28(%rsp)
	imulq	$1374389535, %rax, %r14
	imulq	%rsi, %rax
	shrq	$37, %r14
	shrq	$35, %rax
	movzbl	%r14b, %r14d
	movl	%eax, %r15d
	imulq	%rsi, %r15
	movl	%eax, %esi
	leal	(%rax,%rax,4), %eax
	shrq	$35, %r15
	leal	(%r15,%r15,4), %r15d
	addl	%r15d, %r15d
	subl	%r15d, %esi
	salq	$8, %rcx
	addl	%eax, %eax
	orq	%rdx, %rcx
	movzbl	20(%rsp), %edx
	subl	%eax, %ebx
	salq	$8, %rcx
	addl	$48, %ebx
	orq	%rdi, %rcx
	movl	$808464432, %edi
	movb	%bl, 16(%r12)
	salq	$8, %rcx
	movd	%edi, %xmm1
	orq	%rbp, %rcx
	pshufd	$0, %xmm1, %xmm1
	salq	$8, %rcx
	orq	%r8, %rcx
	salq	$8, %rcx
	orq	%rdx, %rcx
	movzbl	16(%rsp), %edx
	salq	$8, %rcx
	orq	%rdx, %rcx
	movzbl	12(%rsp), %edx
	salq	$8, %rcx
	orq	%rdx, %rcx
	movzbl	%sil, %edx
	movzbl	28(%rsp), %esi
	salq	$8, %rdx
	movq	%rcx, %xmm0
	orq	%r14, %rdx
	salq	$8, %rdx
	orq	%rsi, %rdx
	movzbl	24(%rsp), %esi
	salq	$8, %rdx
	orq	%r11, %rdx
	salq	$8, %rdx
	orq	%r13, %rdx
	salq	$8, %rdx
	orq	%r10, %rdx
	salq	$8, %rdx
	orq	%rsi, %rdx
	salq	$8, %rdx
	orq	%r9, %rdx
	movq	%rdx, %xmm2
	punpcklqdq	%xmm2, %xmm0
	paddb	%xmm1, %xmm0
	movups	%xmm0, (%r12)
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
.Lhrdbf_830:
	subq	$9, %rdi
	cmpq	$3, %rdi
	adcq	$0, %r8
	jmp	.Lhrdbf_831
	.size	hrntx_ts_key.part.0, .-hrntx_ts_key.part.0
	.p2align 4
	.type	hrdbf_file_append_ex.part.0, @function
hrdbf_file_append_ex.part.0:
.Lhrdbf_entry_hrdbf_file_append_ex.part.0:
	pushq	%r15
	movl	$4, %r9d
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$24, %rsp
	movzwl	34(%rdi), %r12d
	movl	16(%rdi), %ebp
	movzwl	32(%rdi), %eax
	movq	%rsi, (%rsp)
	imulq	%r12, %rbp
	addq	$1, %r12
	addq	%rax, %rbp
	leaq	0(%rbp,%r12), %r15
	cmpq	$1073741824, %r15
	ja	.Lhrdbf_833
	movl	$9, %r13d
	movq	%rdi, %rbx
	movl	%edx, %r14d
	xorl	%r9d, %r9d
	movl	$34, %r10d
	xorl	%edi, %edi
	movl	$3, %edx
	movq	%r13, %rax
	movq	$-1, %r8
	movq	%r15, %rsi
	syscall
	movq	%rax, %r13
	leaq	4095(%rax), %rax
	movl	$8, %r9d
	cmpq	$4094, %rax
	jbe	.Lhrdbf_833
	testq	%r13, %r13
	je	.Lhrdbf_833
	cmpq	$0, 32968(%rbx)
	je	.Lhrdbf_835
	xorl	%edx, %edx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_836:
	movq	32960(%rbx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, 0(%r13,%rax)
	leal	1(%rdx), %eax
	movq	%rax, %rdx
	cmpq	32968(%rbx), %rax
	jb	.Lhrdbf_836
.Lhrdbf_835:
	cmpw	$0, 34(%rbx)
	leaq	0(%r13,%rbp), %r8
	je	.Lhrdbf_837
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_838:
	movb	$32, (%r8,%rax)
	movzwl	34(%rbx), %edx
	addq	$1, %rax
	cmpl	%edx, %eax
	jb	.Lhrdbf_838
.Lhrdbf_837:
	movq	(%rbx), %rax
	cmpb	$-11, (%rax)
	je	.Lhrdbf_878
.Lhrdbf_839:
	movzwl	34(%rbx), %eax
	movq	%r13, %rdi
	movq	%r8, 8(%rsp)
	movb	$26, (%r8,%rax)
	movl	16(%rbx), %eax
	leal	1(%rax), %esi
	call .Lhrdbf_entry_hrdbf_file_stamp
	movl	%eax, %r9d
	testl	%eax, %eax
	jne	.Lhrdbf_843
	testl	%r14d, %r14d
	movq	8(%rsp), %r8
	je	.Lhrdbf_879
.Lhrdbf_844:
	leaq	1(%r13), %rsi
	movl	$7, %edx
	movl	$1, %r10d
	movl	$18, %r14d
	.p2align 4
	.p2align 3
.Lhrdbf_847:
	movq	34032(%rbx), %rdi
	movq	%r14, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_847
	testq	%rax, %rax
	jle	.Lhrdbf_843
	cmpq	%rax, %rdx
	jb	.Lhrdbf_843
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_847
	leaq	28(%r13), %rsi
	movl	$1, %edx
	movl	$28, %r10d
	movl	$18, %r14d
	.p2align 4
	.p2align 3
.Lhrdbf_850:
	movq	34032(%rbx), %rdi
	movq	%r14, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_850
	testq	%rax, %rax
	jle	.Lhrdbf_843
	cmpq	%rax, %rdx
	jb	.Lhrdbf_843
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_850
	movl	$18, %r14d
	movq	%r8, %rsi
	movq	%r12, %rdx
	movq	%rbp, %r10
	.p2align 4
	.p2align 3
.Lhrdbf_849:
	movq	34032(%rbx), %rdi
	movq	%r14, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_849
	testq	%rax, %rax
	jle	.Lhrdbf_843
	cmpq	%rax, %rdx
	jb	.Lhrdbf_843
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_849
	movq	32960(%rbx), %rdi
	movq	32968(%rbx), %rsi
	movl	$11, %eax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_843
	movl	16(%rbx), %eax
	xorl	%edx, %edx
	movq	%r13, (%rbx)
	movq	%r13, 32960(%rbx)
	leal	1(%rax), %ecx
	movq	%r15, 32968(%rbx)
	movl	%ecx, 16(%rbx)
	movq	%rcx, %rax
	movq	%rcx, 24(%rbx)
	movq	(%rsp), %rcx
	movq	%r15, 8(%rbx)
	movw	%dx, 38(%rbx)
	movl	%eax, (%rcx)
.Lhrdbf_833:
	addq	$24, %rsp
	movl	%r9d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_843:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r13, %rdi
	movq	%r15, %rsi
	syscall
	movl	$7, %r9d
	jmp	.Lhrdbf_833
	.p2align 4,,10
	.p2align 3
.Lhrdbf_879:
	movb	$0, 28(%r13)
	jmp	.Lhrdbf_844
	.p2align 4,,10
	.p2align 3
.Lhrdbf_878:
	cmpw	$0, 36(%rbx)
	je	.Lhrdbf_839
	leaq	75(%rbx), %rax
	xorl	%edx, %edx
	jmp	.Lhrdbf_842
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_840:
	movzwl	36(%rbx), %ecx
	addl	$1, %edx
	addq	$16, %rax
	cmpl	%ecx, %edx
	jnb	.Lhrdbf_839
.Lhrdbf_842:
	cmpb	$77, (%rax)
	jne	.Lhrdbf_840
	cmpb	$4, 1(%rax)
	jne	.Lhrdbf_840
	xorl	%ecx, %ecx
.Lhrdbf_841:
	movzwl	3(%rax), %esi
	addl	%ecx, %esi
	addl	$1, %ecx
	movl	%esi, %esi
	movb	$0, (%r8,%rsi)
	cmpl	$4, %ecx
	jne	.Lhrdbf_841
	jmp	.Lhrdbf_840
	.size	hrdbf_file_append_ex.part.0, .-hrdbf_file_append_ex.part.0
	.p2align 4
	.type	hrdbf_refresh_bytes.constprop.0, @function
hrdbf_refresh_bytes.constprop.0:
.Lhrdbf_entry_hrdbf_refresh_bytes.constprop.0:
	pushq	%r14
	movl	$8, %r8d
	xorl	%r14d, %r14d
	movq	%rsi, %r9
	pushq	%r13
	movq	%r8, %rax
	movq	%rdx, %r13
	movq	%r14, %rsi
	pushq	%r12
	movl	$2, %edx
	pushq	%rbp
	pushq	%rbx
	syscall
	cmpq	%r9, %rax
	jl	.Lhrdbf_883
	movq	%rax, %rbx
	cmpq	$1073741824, %rax
	jg	.Lhrdbf_883
	movq	%r8, %rax
	movq	%r14, %rdx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_883
	movq	%rdi, %rbp
	movl	$34, %r10d
	xorl	%r9d, %r9d
	movq	%r14, %rdi
	movq	$-1, %r8
	movl	$9, %eax
	movq	%rbx, %rsi
	movl	$3, %edx
	syscall
	movq	%rax, %r12
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_883
	movq	%r12, %r9
	testq	%r12, %r12
	je	.Lhrdbf_883
	xorl	%r8d, %r8d
	.p2align 4
	.p2align 3
.Lhrdbf_888:
	movq	%rbx, %rdx
	leaq	(%r12,%r8), %rsi
	xorl	%eax, %eax
	movq	%rbp, %rdi
	subq	%r8, %rdx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_885
	testq	%rax, %rax
	jle	.Lhrdbf_897
	addq	%rax, %r8
.Lhrdbf_885:
	cmpq	%rbx, %r8
	jb	.Lhrdbf_888
	movq	%rbx, 0(%r13)
	movq	%r9, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_897:
	movl	$11, %eax
	movq	%r12, %rdi
	movq	%rbx, %rsi
	xorl	%edx, %edx
	syscall
.Lhrdbf_883:
	xorl	%r9d, %r9d
	popq	%rbx
	popq	%rbp
	movq	%r9, %rax
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.size	hrdbf_refresh_bytes.constprop.0, .-hrdbf_refresh_bytes.constprop.0
	.p2align 4
	.type	hrcdx_options.isra.0, @function
hrcdx_options.isra.0:
.Lhrdbf_entry_hrcdx_options.isra.0:
	movq	%rsi, %rcx
	cmpl	$1, 36(%rsi)
	movl	$96, %esi
	movl	44(%rcx), %r8d
	movl	40(%rcx), %r9d
	sbbb	$-1, %sil
	testl	%r8d, %r8d
	setne	%al
	sall	$3, %eax
	testl	%r9d, %r9d
	setne	%r8b
	sall	$2, %r8d
	orl	%r8d, %eax
	orl	%esi, %eax
	movb	%al, 14(%rdi)
	movl	44(%rcx), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_904
	movl	56(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbf_904
	xorl	%eax, %eax
	leaq	(%rdi,%rdx), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_901:
	movq	48(%rcx), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, 513(%rsi,%rax)
	movl	56(%rcx), %edx
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.Lhrdbf_901
	addl	$1, %eax
	movl	%eax, %edx
	movzbl	%ah, %eax
	movb	%dl, 506(%rdi)
	movb	%al, 507(%rdi)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_904:
	xorl	%eax, %eax
	movl	$1, %edx
	movb	%dl, 506(%rdi)
	movb	%al, 507(%rdi)
	ret
	.size	hrcdx_options.isra.0, .-hrcdx_options.isra.0
	.p2align 4
	.type	hrdbf_local_put_number.isra.0, @function
hrdbf_local_put_number.isra.0:
.Lhrdbf_entry_hrdbf_local_put_number.isra.0:
	movzwl	%cx, %ecx
	andl	$-9, %esi
	leaq	(%rdi,%rcx), %rax
	movl	$3, %ecx
	cmpb	$70, %sil
	jne	.Lhrdbf_906
	movzbl	%dl, %ecx
	cmpl	%r9d, %ecx
	jb	.Lhrdbf_938
	subl	%r9d, %ecx
	je	.Lhrdbf_912
	movl	%ecx, %edi
	movq	%rax, %rdx
	leaq	(%rdi,%rax), %rsi
	andl	$1, %edi
	je	.Lhrdbf_913
	leaq	1(%rax), %rdx
	movb	$32, (%rax)
	cmpq	%rsi, %rdx
	je	.Lhrdbf_912
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_913:
	movb	$32, (%rdx)
	addq	$2, %rdx
	movb	$32, -1(%rdx)
	cmpq	%rsi, %rdx
	jne	.Lhrdbf_913
.Lhrdbf_912:
	testl	%r9d, %r9d
	je	.Lhrdbf_911
	movl	%r9d, %r9d
	subl	%r8d, %ecx
	leaq	(%r8,%r9), %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_914:
	movzbl	(%r8), %edi
	leal	(%rcx,%r8), %esi
	addq	$1, %r8
	movb	%dil, (%rax,%rsi)
	cmpq	%rdx, %r8
	jne	.Lhrdbf_914
.Lhrdbf_911:
	xorl	%ecx, %ecx
.Lhrdbf_906:
	movl	%ecx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_938:
	movzbl	%dl, %edx
	addq	%rax, %rdx
	testl	%ecx, %ecx
	je	.Lhrdbf_911
	movq	%rdx, %rcx
	subq	%rax, %rcx
	andl	$1, %ecx
	je	.Lhrdbf_910
	movb	$42, (%rax)
	addq	$1, %rax
	cmpq	%rdx, %rax
	je	.Lhrdbf_911
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_910:
	movb	$42, (%rax)
	addq	$2, %rax
	movb	$42, -1(%rax)
	cmpq	%rdx, %rax
	je	.Lhrdbf_911
	movb	$42, (%rax)
	addq	$2, %rax
	movb	$42, -1(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbf_910
	jmp	.Lhrdbf_911
	.size	hrdbf_local_put_number.isra.0, .-hrdbf_local_put_number.isra.0
	.p2align 4
	.type	hrdbf_local_cxsort_sift, @function
hrdbf_local_cxsort_sift:
.Lhrdbf_entry_hrdbf_local_cxsort_sift:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movq	%rdx, %rbp
	shrq $1, %rbp
	pushq	%rbx
	cmpq	%rbp, %rsi
	jnb	.Lhrdbf_939
	movq	%rdi, %r10
	movq	%rdx, %rbx
	movq	%rsi, %rdi
	movl	%ecx, %ecx
	.p2align 4
	.p2align 3
.Lhrdbf_948:
	leaq	(%rdi,%rdi), %rax
	leaq	1(%rax), %r9
	leaq	2(%rax), %r13
	movq	%r9, %r8
	salq	$4, %r8
	addq	%r10, %r8
	movl	(%r8), %r11d
	movq	8(%r8), %rdx
	cmpq	%rbx, %r13
	jnb	.Lhrdbf_941
	leaq	1(%rdi), %r12
	xorl	%eax, %eax
	salq	$5, %r12
	addq	%r10, %r12
	movl	(%r12), %r14d
	movq	8(%r12), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_943:
	movzbl	(%rsi,%rax), %r15d
	cmpb	%r15b, (%rdx,%rax)
	jne	.Lhrdbf_958
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.Lhrdbf_943
	cmpl	%r14d, %r11d
.Lhrdbf_958:
	jnb	.Lhrdbf_941
	movq	%rsi, %rdx
	movl	%r14d, %r11d
	movq	%r12, %r8
	movq	%r13, %r9
.Lhrdbf_941:
	salq	$4, %rdi
	xorl	%eax, %eax
	addq	%r10, %rdi
	movl	(%rdi), %r12d
	movq	8(%rdi), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_947:
	movzbl	(%rdx,%rax), %r14d
	cmpb	%r14b, (%rsi,%rax)
	jne	.Lhrdbf_957
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_947
	cmpl	%r11d, %r12d
.Lhrdbf_957:
	jnb	.Lhrdbf_939
	movdqu	(%r8), %xmm0
	movups	%xmm0, (%rdi)
	movl	%r12d, (%r8)
	movq	%rsi, 8(%r8)
	cmpq	%rbp, %r9
	jnb	.Lhrdbf_939
	movq	%r9, %rdi
	jmp	.Lhrdbf_948
	.p2align 4,,10
	.p2align 3
.Lhrdbf_939:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.size	hrdbf_local_cxsort_sift, .-hrdbf_local_cxsort_sift
	.p2align 4
	.type	hrdbf_local_nxsort_sift, @function
hrdbf_local_nxsort_sift:
.Lhrdbf_entry_hrdbf_local_nxsort_sift:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	movq	%rdx, %r13
	pushq	%r12
	shrq $1, %r13
	pushq	%rbp
	pushq	%rbx
	subq	$24, %rsp
	cmpq	%r13, %rsi
	jnb	.Lhrdbf_959
	movq	%rdi, %rbx
	movq	%rsi, %r11
	movq	%rdx, %r12
	movl	%ecx, %ecx
	.p2align 4
	.p2align 3
.Lhrdbf_960:
	leaq	(%r11,%r11), %rdi
	leaq	1(%rdi), %r10
	addq	$2, %rdi
	movq	%r10, %rsi
	salq	$4, %rsi
	addq	%rbx, %rsi
	cmpq	%r12, %rdi
	jnb	.Lhrdbf_961
	leaq	1(%r11), %r14
	movl	(%rsi), %eax
	movq	8(%rsi), %r9
	salq	$5, %r14
	addq	%rbx, %r14
	movl	%eax, 12(%rsp)
	xorl	%eax, %eax
	movl	(%r14), %ebp
	movq	8(%r14), %rdx
	testl	%r8d, %r8d
	je	.Lhrdbf_962
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_965:
	movzbl	(%rdx,%rax), %r15d
	cmpb	%r15b, (%r9,%rax)
	jne	.Lhrdbf_997
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.Lhrdbf_965
	movl	12(%rsp), %eax
	cmpl	%ebp, %eax
	jb	.Lhrdbf_977
	movq	%r9, %rdx
	movl	%eax, %ebp
	.p2align 4
	.p2align 3
.Lhrdbf_964:
	movq	%r11, %rdi
	xorl	%eax, %eax
	salq	$4, %rdi
	addq	%rbx, %rdi
	movq	8(%rdi), %r9
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_972:
	movzbl	(%rdx,%rax), %r15d
	cmpb	%r15b, (%r9,%rax)
	jne	.Lhrdbf_998
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.Lhrdbf_972
	cmpl	%ebp, (%rdi)
.Lhrdbf_995:
	jnb	.Lhrdbf_959
.Lhrdbf_980:
	movl	(%rdi), %edx
	movq	8(%rdi), %rax
	movq	%r10, %r11
	movdqu	(%rsi), %xmm0
	movups	%xmm0, (%rdi)
	movl	%edx, (%rsi)
	movq	%rax, 8(%rsi)
	cmpq	%r13, %r10
	jb	.Lhrdbf_960
.Lhrdbf_959:
	addq	$24, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_962:
	movzbl	(%rdx,%rax), %r15d
	cmpb	%r15b, (%r9,%rax)
	jne	.Lhrdbf_999
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.Lhrdbf_962
	movl	12(%rsp), %eax
	cmpl	%ebp, %eax
	jb	.Lhrdbf_979
	movq	%r9, %rdx
	movl	%eax, %ebp
	.p2align 4
	.p2align 3
.Lhrdbf_967:
	movq	%r11, %rdi
	xorl	%eax, %eax
	salq	$4, %rdi
	addq	%rbx, %rdi
	movq	8(%rdi), %r9
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_974:
	movzbl	(%rdx,%rax), %r11d
	cmpb	%r11b, (%r9,%rax)
	jne	.Lhrdbf_995
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_974
	cmpl	%ebp, (%rdi)
	jmp	.Lhrdbf_995
	.p2align 4,,10
	.p2align 3
.Lhrdbf_961:
	movl	(%rsi), %ebp
	movq	8(%rsi), %rdx
	testl	%r8d, %r8d
	jne	.Lhrdbf_964
	jmp	.Lhrdbf_967
	.p2align 4,,10
	.p2align 3
.Lhrdbf_998:
	jnb	.Lhrdbf_980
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
.Lhrdbf_997:
	jnb	.Lhrdbf_977
	movl	12(%rsp), %ebp
	movq	%r9, %rdx
	jmp	.Lhrdbf_964
	.p2align 4,,10
	.p2align 3
.Lhrdbf_999:
	jb	.Lhrdbf_979
	movl	12(%rsp), %ebp
	movq	%r9, %rdx
	jmp	.Lhrdbf_967
	.p2align 4,,10
	.p2align 3
.Lhrdbf_977:
	movq	%r14, %rsi
	movq	%rdi, %r10
	jmp	.Lhrdbf_964
	.p2align 4,,10
	.p2align 3
.Lhrdbf_979:
	movq	%r14, %rsi
	movq	%rdi, %r10
	jmp	.Lhrdbf_967
	.size	hrdbf_local_nxsort_sift, .-hrdbf_local_nxsort_sift
	.p2align 4
	.type	hrdbf_local_bn_shr_round, @function
hrdbf_local_bn_shr_round:
.Lhrdbf_entry_hrdbf_local_bn_shr_round:
	pushq	%r13
	movq	%rdi, %rdx
	movl	%esi, %r8d
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movl	288(%rdi), %ebx
	movl	%ebx, %edi
	sall	$5, %edi
	cmpl	%edi, %esi
	jnb	.Lhrdbf_1043
	leal	-1(%rsi), %r10d
	movl	%r10d, %eax
	shrl	$5, %eax
	movl	(%rdx,%rax,4), %r11d
	xorl	%eax, %eax
.Lhrdbf_1007:
	cmpl	%eax, %r10d
	je	.Lhrdbf_1044
.Lhrdbf_1011:
	cmpl	%edi, %eax
	jb	.Lhrdbf_1008
	addl	$1, %eax
	cmpl	%eax, %r10d
	jne	.Lhrdbf_1011
.Lhrdbf_1044:
	xorl	%esi, %esi
	cmpl	$31, %r8d
	jbe	.Lhrdbf_1013
.Lhrdbf_1012:
	movl	%r8d, %ebp
	shrl	$5, %ebp
	cmpl	%ebx, %ebp
	jnb	.Lhrdbf_1018
	leal	-1(%rbx), %ecx
	movq	%rdx, %rax
	movl	%ebp, %edi
	subl	%ebp, %ecx
	leaq	4(%rdx,%rcx,4), %r9
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_1017:
	movl	(%rax,%rdi,4), %ecx
	addq	$4, %rax
	movl	%ecx, -4(%rax)
	cmpq	%r9, %rax
	jne	.Lhrdbf_1017
.Lhrdbf_1018:
	movl	%ebx, %eax
	subl	%ebp, %eax
	movl	%eax, 288(%rdx)
	cmpl	%ebx, %eax
	jnb	.Lhrdbf_1016
	movl	%eax, %ecx
	leal	-1(%rbp), %edi
	leaq	(%rdx,%rcx,4), %rax
	addq	%rdi, %rcx
	leaq	4(%rdx,%rcx,4), %rcx
	movq	%rcx, %rdi
	subq	%rax, %rdi
	andl	$4, %edi
	je	.Lhrdbf_1019
	movl	$0, (%rax)
	addq	$4, %rax
	cmpq	%rcx, %rax
	je	.Lhrdbf_1016
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_1019:
	movl	$0, (%rax)
	addq	$8, %rax
	movl	$0, -4(%rax)
	cmpq	%rcx, %rax
	jne	.Lhrdbf_1019
.Lhrdbf_1016:
	andl	$31, %r8d
	jne	.Lhrdbf_1045
.Lhrdbf_1023:
	xorl	%eax, %eax
	btl	%r10d, %r11d
	popq	%rbx
	popq	%rbp
	setc	%al
	popq	%r12
	popq	%r13
	leal	(%rsi,%rax,2), %r9d
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1008:
	movl	%eax, %esi
	shrl	$5, %esi
	movl	(%rdx,%rsi,4), %ecx
	xorl	%esi, %esi
	btl	%eax, %ecx
	setc	%sil
	addl	$1, %eax
	testl	%esi, %esi
	je	.Lhrdbf_1007
	cmpl	$31, %r8d
	ja	.Lhrdbf_1012
	jmp	.Lhrdbf_1013
.Lhrdbf_1045:
	movl	288(%rdx), %ebx
	.p2align 4
	.p2align 3
.Lhrdbf_1013:
	leal	-1(%rbx), %r13d
	cmpl	$1, %ebx
	jbe	.Lhrdbf_1020
	movl	$32, %ebp
	leal	-2(%rbx), %ecx
	movl	(%rdx), %r9d
	movq	%rdx, %rax
	subl	%r8d, %ebp
	leaq	4(%rdx,%rcx,4), %r12
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_1021:
	movl	%r9d, %ebx
	movl	4(%rax), %r9d
	movl	%r8d, %ecx
	addq	$4, %rax
	shrl	%cl, %ebx
	movl	%ebp, %ecx
	movl	%r9d, %edi
	sall	%cl, %edi
	orl	%ebx, %edi
	movl	%edi, -4(%rax)
	cmpq	%rax, %r12
	jne	.Lhrdbf_1021
	movl	%r13d, %edi
	movl	%r8d, %ecx
	movl	(%rdx,%rdi,4), %eax
	shrl	%cl, %eax
	movl	%eax, (%rdx,%rdi,4)
	testl	%eax, %eax
	jne	.Lhrdbf_1023
	movl	%r13d, 288(%rdx)
	jmp	.Lhrdbf_1023
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1043:
	xorl	%r9d, %r9d
	testl	%edi, %edi
	je	.Lhrdbf_1002
	xorl	%r10d, %r10d
	xorl	%eax, %eax
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_1004:
	movl	%eax, %esi
	shrl	$5, %esi
	movl	(%rdx,%rsi,4), %ecx
	xorl	%esi, %esi
	btl	%eax, %ecx
	setc	%sil
	testl	%esi, %esi
	je	.Lhrdbf_1003
	movl	%esi, %r9d
	movl	%eax, %r10d
.Lhrdbf_1003:
	addl	$1, %eax
	cmpl	%eax, %edi
	jne	.Lhrdbf_1004
	testl	%r9d, %r9d
	je	.Lhrdbf_1002
	xorl	%esi, %esi
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_1005:
	movl	%eax, %ecx
	shrl	$5, %ecx
	movl	(%rdx,%rcx,4), %ecx
	btl	%eax, %ecx
	setc	%cl
	addl	$1, %eax
	movzbl	%cl, %ecx
	addl	%ecx, %esi
	cmpl	%eax, %edi
	jne	.Lhrdbf_1005
	subl	$1, %r8d
	cmpl	%r8d, %r10d
	jb	.Lhrdbf_1002
	cmpl	%r10d, %r8d
	movl	$3, %r9d
	sete	%cl
	xorl	%eax, %eax
	cmpl	$1, %esi
	sete	%al
	andl	%ecx, %eax
	subl	%eax, %r9d
.Lhrdbf_1002:
	popq	%rbx
	movl	%r9d, %eax
	popq	%rbp
	movl	$0, (%rdx)
	movl	$1, 288(%rdx)
	popq	%r12
	popq	%r13
	ret
.Lhrdbf_1020:
	movl	%r8d, %ecx
	shrl	%cl, (%rdx,%r13,4)
	jmp	.Lhrdbf_1023
	.size	hrdbf_local_bn_shr_round, .-hrdbf_local_bn_shr_round
	.p2align 4
	.type	hrdbf_sort_field, @function
hrdbf_sort_field:
.Lhrdbf_entry_hrdbf_sort_field:
	movq	%rdi, %r11
	movq	(%rcx), %rdi
	movq	%rsi, %r10
	cmpq	%rdx, %rdi
	jb	.Lhrdbf_1047
	jmp	.Lhrdbf_1071
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1049:
	addq	$1, %rdi
	movq	%rdi, (%rcx)
	cmpq	%rdi, %rdx
	je	.Lhrdbf_1071
.Lhrdbf_1047:
	movzbl	(%r10,%rdi), %eax
	cmpb	$32, %al
	je	.Lhrdbf_1049
	cmpb	$9, %al
	je	.Lhrdbf_1049
	movq	(%rcx), %rax
	cmpq	%rdx, %rax
	jnb	.Lhrdbf_1051
	.p2align 4
	.p2align 3
.Lhrdbf_1050:
	movzbl	(%r10,%rax), %esi
	leal	-97(%rsi), %r8d
	cmpb	$25, %r8b
	jbe	.Lhrdbf_1052
	cmpb	$64, %sil
	ja	.Lhrdbf_1053
	subl	$48, %esi
	cmpb	$9, %sil
	jbe	.Lhrdbf_1052
.Lhrdbf_1051:
	cmpq	%rdi, %rax
	je	.Lhrdbf_1071
	.p2align 4
	.p2align 3
.Lhrdbf_1077:
	subq	%rdi, %rax
	movq	%rax, %r9
	cmpq	$10, %rax
	ja	.Lhrdbf_1071
	pushq	%rbp
	movzwl	36(%r11), %ebp
	pushq	%rbx
	testw	%bp, %bp
	je	.Lhrdbf_1048
	movq	%r11, %r8
	xorl	%ebx, %ebx
	addq	%rdi, %r10
	.p2align 4
	.p2align 3
.Lhrdbf_1054:
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_1058
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1076:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.Lhrdbf_1059
.Lhrdbf_1058:
	movzbl	64(%r8,%rcx), %eax
	leal	-97(%rax), %esi
	leal	-32(%rax), %edx
	cmpb	$26, %sil
	cmovb	%edx, %eax
	movzbl	(%r10,%rcx), %edx
	leal	-97(%rdx), %edi
	leal	-32(%rdx), %esi
	cmpb	$26, %dil
	cmovb	%esi, %edx
	cmpb	%al, %dl
	je	.Lhrdbf_1076
	cmpq	%rcx, %r9
	je	.Lhrdbf_1059
.Lhrdbf_1060:
	addq	$1, %rbx
	addq	$16, %r8
	cmpq	%rbx, %rbp
	jne	.Lhrdbf_1054
.Lhrdbf_1048:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1053:
	cmpb	$90, %sil
	jbe	.Lhrdbf_1052
	cmpb	$95, %sil
	jne	.Lhrdbf_1051
	.p2align 4
	.p2align 3
.Lhrdbf_1052:
	addq	$1, %rax
	movq	%rax, (%rcx)
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1050
	cmpq	%rdi, %rax
	jne	.Lhrdbf_1077
.Lhrdbf_1071:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1059:
	movq	%rbx, %rax
	salq	$4, %rax
	addq	%r11, %rax
	cmpb	$0, 64(%rcx,%rax)
	jne	.Lhrdbf_1060
	leal	1(%rbx), %eax
	popq	%rbx
	popq	%rbp
	ret
	.size	hrdbf_sort_field, .-hrdbf_sort_field
	.p2align 4
	.type	hrdbf_local_fdec, @function
hrdbf_local_fdec:
.Lhrdbf_entry_hrdbf_local_fdec:
	movq	%rdi, %r8
	subq	$56, %rsp
	xorl	%edi, %edi
	movabs	$-3689348814741910323, %r9
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_1079:
	movq	%rsi, %rax
	mulq	%r9
	movq	%rsi, %rax
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rcx
	addq	%rcx, %rcx
	subq	%rcx, %rax
	movl	%edi, %ecx
	addl	$1, %edi
	addl	$48, %eax
	movb	%al, 16(%rsp,%rcx)
	movq	%rsi, %rcx
	movq	%rdx, %rsi
	cmpq	$9, %rcx
	jbe	.Lhrdbf_1090
	cmpl	$20, %edi
	jne	.Lhrdbf_1079
.Lhrdbf_1090:
	leaq	34216(%r8), %rsi
	leaq	34057(%r8), %r9
	.p2align 4
	.p2align 3
.Lhrdbf_1088:
	movb	%al, 14(%rsp)
	leal	-1(%rdi), %r8d
	movq	%r9, %rax
	movb	$0, 15(%rsp)
	cmpq	%rsi, %r9
	jb	.Lhrdbf_1081
	jmp	.Lhrdbf_1082
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1084:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_1082
.Lhrdbf_1081:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_1084
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_1082
	leaq	14(%rsp), %rdx
	jmp	.Lhrdbf_1083
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1086:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_1082
.Lhrdbf_1083:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.Lhrdbf_1086
.Lhrdbf_1082:
	movb	$0, (%rax)
	testl	%r8d, %r8d
	je	.Lhrdbf_1078
	leal	-2(%rdi), %eax
	movl	%r8d, %edi
	movzbl	16(%rsp,%rax), %eax
	jmp	.Lhrdbf_1088
.Lhrdbf_1078:
	addq	$56, %rsp
	ret
	.size	hrdbf_local_fdec, .-hrdbf_local_fdec
	.p2align 4
	.type	hrdbf_local_nxkchar, @function
hrdbf_local_nxkchar:
.Lhrdbf_entry_hrdbf_local_nxkchar:
	movq	16(%rdi), %rax
	movq	8(%rdi), %rcx
	cmpq	%rcx, %rax
	jnb	.Lhrdbf_1103
	movq	(%rdi), %r8
	jmp	.Lhrdbf_1102
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1104:
	addq	$1, %rax
	movq	%rax, 16(%rdi)
	cmpq	%rax, %rcx
	je	.Lhrdbf_1103
.Lhrdbf_1102:
	movzbl	(%r8,%rax), %edx
	cmpb	$32, %dl
	je	.Lhrdbf_1104
	cmpb	$9, %dl
	je	.Lhrdbf_1104
	cmpq	%rcx, %rax
	jnb	.Lhrdbf_1103
	cmpl	%esi, %edx
	je	.Lhrdbf_1105
.Lhrdbf_1103:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1105:
	addq	$1, %rax
	movq	%rax, 16(%rdi)
	movl	$1, %eax
	ret
	.size	hrdbf_local_nxkchar, .-hrdbf_local_nxkchar
	.p2align 4
	.type	hrdbf_local_nxknum, @function
hrdbf_local_nxknum:
.Lhrdbf_entry_hrdbf_local_nxknum:
	movq	16(%rdi), %rdx
	movq	8(%rdi), %r10
	cmpq	%r10, %rdx
	jnb	.Lhrdbf_1116
	movq	(%rdi), %rcx
	jmp	.Lhrdbf_1108
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1109:
	addq	$1, %rdx
	movq	%rdx, 16(%rdi)
	cmpq	%r10, %rdx
	je	.Lhrdbf_1116
.Lhrdbf_1108:
	movzbl	(%rcx,%rdx), %eax
	cmpb	$32, %al
	je	.Lhrdbf_1109
	cmpb	$9, %al
	je	.Lhrdbf_1109
	movq	16(%rdi), %rax
	jmp	.Lhrdbf_1107
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1116:
	movq	%rdx, %rax
.Lhrdbf_1107:
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_1110
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1113:
	addq	$1, %rax
	leal	(%r8,%r8,4), %r8d
	movq	%rax, 16(%rdi)
	movzbl	(%r9), %ecx
	leal	-48(%rcx,%r8,2), %r8d
	cmpl	$255, %r8d
	ja	.Lhrdbf_1114
.Lhrdbf_1110:
	cmpq	%r10, %rax
	jnb	.Lhrdbf_1112
	movq	(%rdi), %r9
	addq	%rax, %r9
	movzbl	(%r9), %ecx
	subl	$48, %ecx
	cmpb	$9, %cl
	jbe	.Lhrdbf_1113
.Lhrdbf_1112:
	cmpq	%rax, %rdx
	je	.Lhrdbf_1114
	testl	%r8d, %r8d
	je	.Lhrdbf_1114
	movl	%r8d, (%rsi)
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1114:
	xorl	%eax, %eax
	ret
	.size	hrdbf_local_nxknum, .-hrdbf_local_nxknum
	.p2align 4
	.type	hrntx_file_close, @function
hrntx_file_close:
.Lhrdbf_entry_hrntx_file_close:
	xorl	%eax, %eax
	movq	$0, (%rdi)
	movq	%rdi, %r8
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movw	%ax, 32(%rdi)
	movq	$0, 200(%rdi)
	movl	$0, 128(%rdi)
	movl	$0, 44(%rdi)
	movq	$0, 36(%rdi)
	movq	$0, 48(%rdi)
	movq	$0, 56(%rdi)
	movq	$0, 144(%rdi)
	movq	$0, 136(%rdi)
	movl	$0, 1912(%rdi)
	movq	$0, 1872(%rdi)
	movq	1880(%rdi), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1119
	movq	1896(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	movl	$7, %r9d
	testq	%rax, %rax
	js	.Lhrdbf_1120
	movq	$0, 1880(%r8)
	movq	$0, 1896(%r8)
.Lhrdbf_1119:
	xorl	%r9d, %r9d
.Lhrdbf_1120:
	movq	1888(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_1118
	movq	1904(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1124
	movq	$0, 1888(%r8)
	movq	$0, 1904(%r8)
.Lhrdbf_1118:
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1124:
	movl	$7, %r9d
	movl	%r9d, %eax
	ret
	.size	hrntx_file_close, .-hrntx_file_close
	.p2align 4
	.type	hrdbf_local_cxtok, @function
hrdbf_local_cxtok:
.Lhrdbf_entry_hrdbf_local_cxtok:
	movq	16(%rdi), %rdx
	movq	8(%rdi), %r10
	cmpq	%r10, %rdx
	jnb	.Lhrdbf_1132
	movq	(%rdi), %r11
	jmp	.Lhrdbf_1133
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1135:
	addq	$1, %rdx
	movq	%rdx, 16(%rdi)
	cmpq	%r10, %rdx
	je	.Lhrdbf_1134
.Lhrdbf_1133:
	movzbl	(%r11,%rdx), %eax
	cmpb	$32, %al
	je	.Lhrdbf_1135
	cmpb	$9, %al
	je	.Lhrdbf_1135
	movzbl	(%rsi), %r8d
	testb	%r8b, %r8b
	je	.Lhrdbf_1153
	movq	%rdx, %rcx
	xorl	%r9d, %r9d
	cmpq	%r10, %rdx
	jnb	.Lhrdbf_1147
	pushq	%rbp
	pushq	%rbx
	jmp	.Lhrdbf_1148
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1139:
	addq	$1, %r9
	addq	$1, %rcx
	movzbl	(%rsi,%r9), %r8d
	testb	%r8b, %r8b
	je	.Lhrdbf_1154
	cmpq	%r10, %rcx
	jnb	.Lhrdbf_1142
.Lhrdbf_1148:
	movzbl	(%r11,%rcx), %eax
	leal	-97(%rax), %ebp
	leal	-32(%rax), %ebx
	cmpb	$26, %bpl
	cmovb	%ebx, %eax
	cmpb	%al, %r8b
	je	.Lhrdbf_1139
.Lhrdbf_1142:
	xorl	%eax, %eax
	jmp	.Lhrdbf_1131
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1134:
	cmpb	$0, (%rsi)
	je	.Lhrdbf_1150
.Lhrdbf_1147:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1154:
	leaq	(%r9,%rdx), %r10
	movl	$1, %eax
	movq	%r10, 16(%rdi)
.Lhrdbf_1131:
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_1132:
	cmpb	$0, (%rsi)
	jne	.Lhrdbf_1147
.Lhrdbf_1153:
	movq	%rdx, %r10
.Lhrdbf_1150:
	movq	%r10, 16(%rdi)
	movl	$1, %eax
	ret
	.size	hrdbf_local_cxtok, .-hrdbf_local_cxtok
	.section	.rodata
.Lhrdbf_C20:
	.string	"cdx"
.Lhrdbf_C21:
	.string	"ntx"
	.text
	.p2align 4
	.type	hrdbf_app_has_unopened_sibling, @function
hrdbf_app_has_unopened_sibling:
.Lhrdbf_entry_hrdbf_app_has_unopened_sibling:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$4120, %rsp
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$160912, %rcx, %rax
	movq	hrdbf_wa_tab+123568(%rax), %rbp
	leaq	4(%rbp), %rdi
	cmpq	$4095, %rdi
	ja	.Lhrdbf_1168
	salq	$12, %rcx
	xorl	%eax, %eax
	leaq	16(%rsp), %r14
	testq	%rbp, %rbp
	je	.Lhrdbf_1160
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_1159:
	movzbl	hrdbf_app_data_stem(%rcx,%rax), %edx
	movb	%dl, (%r14,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbp
	jne	.Lhrdbf_1159
.Lhrdbf_1160:
	movb	$46, 16(%rsp,%rbp)
	movl	$257, %r13d
	addq	%r14, %rbp
	movq	$-100, %r12
	movb	$0, 16(%rsp,%rdi)
	movl	$0, 12(%rsp)
.Lhrdbf_1158:
	movl	12(%rsp), %eax
	movl	$.Lhrdbf_C21, %r15d
	testl	%eax, %eax
	movl	$.Lhrdbf_C20, %eax
	cmovne	%rax, %r15
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.Lhrdbf_1167:
	xorl	%eax, %eax
.Lhrdbf_1163:
	btl	%eax, %ebx
	movzbl	(%r15,%rax), %ecx
	jnc	.Lhrdbf_1161
	leal	-97(%rcx), %r8d
	leal	-32(%rcx), %edi
	cmpb	$26, %r8b
	cmovb	%edi, %ecx
.Lhrdbf_1161:
	movb	%cl, 1(%rbp,%rax)
	addq	$1, %rax
	cmpq	$3, %rax
	jne	.Lhrdbf_1163
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_app_find_bag
	movl	$524288, %edx
	testl	%eax, %eax
	js	.Lhrdbf_1180
.Lhrdbf_1164:
	addl	$1, %ebx
	cmpl	$8, %ebx
	jne	.Lhrdbf_1167
	movl	12(%rsp), %eax
	movl	$1, 12(%rsp)
	addl	$1, %eax
	cmpl	$2, %eax
	jne	.Lhrdbf_1158
	xorl	%eax, %eax
.Lhrdbf_1155:
	addq	$4120, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1180:
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.Lhrdbf_1165:
	movq	%r13, %rax
	movq	%r12, %rdi
	movq	%r14, %rsi
	syscall
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.Lhrdbf_1165
	cmpq	$-2, %rax
	je	.Lhrdbf_1164
	cmpq	$-20, %rax
	je	.Lhrdbf_1164
	testq	%rax, %rax
	js	.Lhrdbf_1168
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
	syscall
.Lhrdbf_1168:
	movl	$1, %eax
	jmp	.Lhrdbf_1155
	.size	hrdbf_app_has_unopened_sibling, .-hrdbf_app_has_unopened_sibling
	.section	.rodata
.Lhrdbf_C22:
	.string	" (errno "
.Lhrdbf_C23:
	.string	")"
	.text
	.p2align 4
	.type	hrdbf_local_ferr, @function
hrdbf_local_ferr:
.Lhrdbf_entry_hrdbf_local_ferr:
	leaq	34057(%rdi), %r10
	leaq	34216(%rdi), %r11
	subq	$8, %rsp
	cmpq	%r11, %r10
	jnb	.Lhrdbf_1208
	movq	%r10, %rax
	jmp	.Lhrdbf_1182
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1185:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rsi
	cmpq	%r11, %rax
	jnb	.Lhrdbf_1184
.Lhrdbf_1182:
	movzbl	(%rsi), %ecx
	testb	%cl, %cl
	jne	.Lhrdbf_1185
.Lhrdbf_1184:
	movb	$0, (%rax)
	movq	%r10, %rax
	jmp	.Lhrdbf_1186
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1189:
	addq	$1, %rax
	cmpq	%r11, %rax
	jnb	.Lhrdbf_1187
.Lhrdbf_1186:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_1189
	cmpq	%r11, %rax
	jnb	.Lhrdbf_1187
	movl	$.Lhrdbf_C22, %ecx
	jmp	.Lhrdbf_1188
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1191:
	movb	%sil, (%rax)
	addq	$1, %rax
	addq	$1, %rcx
	cmpq	%r11, %rax
	jnb	.Lhrdbf_1187
.Lhrdbf_1188:
	movzbl	(%rcx), %esi
	testb	%sil, %sil
	jne	.Lhrdbf_1191
.Lhrdbf_1187:
	movq	%rdx, %rsi
	movb	$0, (%rax)
	negq	%rsi
	cmovs	%rdx, %rsi
	call .Lhrdbf_entry_hrdbf_local_fdec
	jmp	.Lhrdbf_1192
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1195:
	addq	$1, %r10
	cmpq	%r11, %r10
	jnb	.Lhrdbf_1193
.Lhrdbf_1192:
	cmpb	$0, (%r10)
	jne	.Lhrdbf_1195
	cmpq	%r11, %r10
	jnb	.Lhrdbf_1193
	movl	$.Lhrdbf_C23, %eax
	jmp	.Lhrdbf_1194
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1197:
	movb	%dl, (%r10)
	addq	$1, %r10
	addq	$1, %rax
	cmpq	%r11, %r10
	jnb	.Lhrdbf_1193
.Lhrdbf_1194:
	movzbl	(%rax), %edx
	testb	%dl, %dl
	jne	.Lhrdbf_1197
.Lhrdbf_1193:
	movb	$0, (%r10)
	addq	$8, %rsp
	ret
.Lhrdbf_1208:
	movq	%rdx, %rsi
	movb	$0, 34057(%rdi)
	negq	%rsi
	cmovs	%rdx, %rsi
	call .Lhrdbf_entry_hrdbf_local_fdec
	jmp	.Lhrdbf_1193
	.size	hrdbf_local_ferr, .-hrdbf_local_ferr
	.section	.rodata
.Lhrdbf_C24:
	.string	"memo file path too long"
	.section	.rodata
	.align 8
.Lhrdbf_C25:
	.string	"memo table: the auxiliary file next to the table cannot be opened"
	.section	.rodata
.Lhrdbf_C26:
	.string	"OS seek failed on the .dbt"
	.section	.rodata
	.align 8
.Lhrdbf_C27:
	.string	"the .dbt exceeds the 1 GiB limit"
	.align 8
.Lhrdbf_C28:
	.string	"out of memory snapshotting the .dbt"
	.section	.rodata
.Lhrdbf_C29:
	.string	"OS read failed on the .dbt"
	.text
	.p2align 4
	.type	hrdbf_local_load_memo, @function
hrdbf_local_load_memo:
.Lhrdbf_entry_hrdbf_local_load_memo:
	pushq	%r14
	movq	%rsi, %r8
	movq	$-1, %r9
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movl	%edx, %ebp
	xorl	%edx, %edx
	pushq	%rbx
	movq	%rdi, %rbx
	movq	$-1, %rdi
	subq	$4096, %rsp
	movzbl	(%rsi), %eax
	movq	%rsp, %rsi
	testb	%al, %al
	jne	.Lhrdbf_1210
	jmp	.Lhrdbf_1259
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1262:
	cmpb	$47, %al
	movzbl	1(%r8,%rdx), %eax
	leaq	1(%rdx), %rcx
	cmove	%r9, %rdi
	testb	%al, %al
	je	.Lhrdbf_1260
.Lhrdbf_1214:
	cmpq	$4091, %rcx
	je	.Lhrdbf_1261
	movq	%rcx, %rdx
.Lhrdbf_1210:
	movb	%al, (%rsi,%rdx)
	cmpb	$46, %al
	jne	.Lhrdbf_1262
	movzbl	1(%r8,%rdx), %eax
	movq	%rdx, %rdi
	leaq	1(%rdx), %rcx
	testb	%al, %al
	jne	.Lhrdbf_1214
.Lhrdbf_1260:
	cmpq	$-1, %rdi
	je	.Lhrdbf_1263
	leaq	1(%rdi), %r8
	leaq	2(%rdi), %r10
	leaq	3(%rdi), %r9
	leaq	4(%rdi), %rdx
.Lhrdbf_1211:
	movq	32960(%rbx), %rax
	movb	$46, (%rsp,%rdi)
	movb	$100, (%rsp,%r8)
	movzbl	(%rax), %ecx
	leal	-48(%rcx), %edi
	cmpb	$2, %dil
	jbe	.Lhrdbf_1243
	movl	$98, %edi
	cmpb	$-11, %cl
	je	.Lhrdbf_1243
.Lhrdbf_1216:
	movb	%dil, (%rsp,%r10)
	movzbl	(%rax), %eax
	leal	-48(%rax), %ecx
	cmpb	$2, %cl
	jbe	.Lhrdbf_1244
	movl	$100, %ecx
	cmpb	$-11, %al
	je	.Lhrdbf_1244
.Lhrdbf_1218:
	xorl	%r10d, %r10d
	cmpl	$1, %ebp
	movb	%cl, (%rsp,%r8)
	movq	$-100, %rdi
	movb	$116, (%rsp,%r9)
	movl	$257, %r8d
	movb	$0, (%rsp,%rdx)
	sbbq	%rdx, %rdx
	andq	$-2, %rdx
	addq	$524290, %rdx
	.p2align 4
	.p2align 3
.Lhrdbf_1220:
	movq	%r8, %rax
	syscall
	movq	%rax, %r12
	cmpq	$-4, %rax
	je	.Lhrdbf_1220
	testq	%rax, %rax
	js	.Lhrdbf_1264
	movl	$8, %r8d
	xorl	%r14d, %r14d
	movq	%r12, %rdi
	movl	$2, %edx
	movq	%r8, %rax
	movq	%r14, %rsi
	syscall
	movq	%rax, %r13
	testq	%rax, %rax
	js	.Lhrdbf_1224
	movq	%r8, %rax
	movq	%r14, %rdx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_1224
	testq	%r13, %r13
	je	.Lhrdbf_1265
	cmpq	$1073741824, %r13
	jg	.Lhrdbf_1266
	movq	%r13, 32984(%rbx)
	xorl	%r9d, %r9d
	movq	%r14, %rdi
	movq	%r13, %rsi
	movl	$34, %r10d
	movl	$9, %eax
	movl	$3, %edx
	movq	$-1, %r8
	syscall
	cmpq	$-4095, %rax
	jnb	.Lhrdbf_1267
	movq	%rax, 32976(%rbx)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.Lhrdbf_1230
	movq	32984(%rbx), %rdx
	xorl	%r8d, %r8d
	testq	%rdx, %rdx
	jne	.Lhrdbf_1231
	jmp	.Lhrdbf_1232
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1269:
	movq	32976(%rbx), %rsi
.Lhrdbf_1231:
	addq	%r8, %rsi
	subq	%r8, %rdx
	xorl	%eax, %eax
	movq	%r12, %rdi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_1233
	testq	%rax, %rax
	jle	.Lhrdbf_1268
	addq	%rax, %r8
.Lhrdbf_1233:
	movq	32984(%rbx), %rdx
	cmpq	%rdx, %r8
	jb	.Lhrdbf_1269
.Lhrdbf_1232:
	testl	%ebp, %ebp
	jne	.Lhrdbf_1235
	cmpl	$2, 34020(%rbx)
	je	.Lhrdbf_1235
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
	syscall
.Lhrdbf_1226:
	xorl	%eax, %eax
.Lhrdbf_1209:
	addq	$4096, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1244:
	movl	$102, %ecx
	jmp	.Lhrdbf_1218
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1243:
	movl	$112, %edi
	jmp	.Lhrdbf_1216
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1265:
	movl	$3, %eax
	movq	%r13, %rsi
	movq	%r13, %rdx
	syscall
	jmp	.Lhrdbf_1226
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1263:
	leaq	2(%rdx), %r8
	leaq	3(%rdx), %r10
	movq	%rcx, %rdi
	leaq	4(%rdx), %r9
	addq	$5, %rdx
	jmp	.Lhrdbf_1211
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1267:
	movq	$0, 32976(%rbx)
.Lhrdbf_1230:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	$0, 32984(%rbx)
	movq	%rdx, %rsi
	syscall
	movl	$.Lhrdbf_C28, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_fset
	movl	$8, %eax
	jmp	.Lhrdbf_1209
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1224:
	movq	%r13, %rdx
	movq	%rbx, %rdi
	movl	$.Lhrdbf_C26, %esi
	call .Lhrdbf_entry_hrdbf_local_ferr
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
	syscall
.Lhrdbf_1222:
	addq	$4096, %rsp
	movl	$7, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbf_1261:
	movl	$.Lhrdbf_C24, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_fset
.Lhrdbf_1212:
	addq	$4096, %rsp
	movl	$4, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbf_1268:
	movq	%rax, %rdx
	movq	%rbx, %rdi
	movl	$.Lhrdbf_C29, %esi
	call .Lhrdbf_entry_hrdbf_local_ferr
	xorl	%esi, %esi
	movl	$3, %eax
	movq	%r12, %rdi
	movq	%rsi, %rdx
	syscall
	jmp	.Lhrdbf_1222
.Lhrdbf_1235:
	movq	%r12, 34048(%rbx)
	movb	$1, 34056(%rbx)
	jmp	.Lhrdbf_1226
.Lhrdbf_1264:
	movq	%rax, %rdx
	movl	$.Lhrdbf_C25, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_ferr
	jmp	.Lhrdbf_1222
.Lhrdbf_1259:
	movl	$4, %edx
	movl	$3, %r9d
	movl	$2, %r10d
	xorl	%edi, %edi
	movl	$1, %r8d
	jmp	.Lhrdbf_1211
.Lhrdbf_1266:
	movl	$3, %eax
	syscall
	movl	$.Lhrdbf_C27, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_fset
	jmp	.Lhrdbf_1212
	.size	hrdbf_local_load_memo, .-hrdbf_local_load_memo
	.p2align 4
	.type	hrdbf_local_ddec, @function
hrdbf_local_ddec:
.Lhrdbf_entry_hrdbf_local_ddec:
	movq	%rdi, %r8
	subq	$56, %rsp
	xorl	%edi, %edi
	movabs	$-3689348814741910323, %r9
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_1271:
	movq	%rsi, %rax
	mulq	%r9
	movq	%rsi, %rax
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rcx
	addq	%rcx, %rcx
	subq	%rcx, %rax
	movl	%edi, %ecx
	addl	$1, %edi
	addl	$48, %eax
	movb	%al, 16(%rsp,%rcx)
	movq	%rsi, %rcx
	movq	%rdx, %rsi
	cmpq	$9, %rcx
	jbe	.Lhrdbf_1282
	cmpl	$20, %edi
	jne	.Lhrdbf_1271
.Lhrdbf_1282:
	leaq	32959(%r8), %rsi
	leaq	32800(%r8), %r9
	.p2align 4
	.p2align 3
.Lhrdbf_1280:
	movb	%al, 14(%rsp)
	leal	-1(%rdi), %r8d
	movq	%r9, %rax
	movb	$0, 15(%rsp)
	cmpq	%rsi, %r9
	jb	.Lhrdbf_1273
	jmp	.Lhrdbf_1274
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1276:
	addq	$1, %rax
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_1274
.Lhrdbf_1273:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_1276
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_1274
	leaq	14(%rsp), %rdx
	jmp	.Lhrdbf_1275
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1278:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_1274
.Lhrdbf_1275:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.Lhrdbf_1278
.Lhrdbf_1274:
	movb	$0, (%rax)
	testl	%r8d, %r8d
	je	.Lhrdbf_1270
	leal	-2(%rdi), %eax
	movl	%r8d, %edi
	movzbl	16(%rsp,%rax), %eax
	jmp	.Lhrdbf_1280
.Lhrdbf_1270:
	addq	$56, %rsp
	ret
	.size	hrdbf_local_ddec, .-hrdbf_local_ddec
	.p2align 4
	.type	hrdbf_local_dname, @function
hrdbf_local_dname:
.Lhrdbf_entry_hrdbf_local_dname:
	xorl	%r9d, %r9d
	movl	$63, %r10d
	leaq	32959(%rdi), %r8
	movl	%r9d, %eax
	movzbl	(%rsi,%rax), %eax
	testb	%al, %al
	je	.Lhrdbf_1311
	subq	$16, %rsp
	.p2align 4
	.p2align 3
.Lhrdbf_1300:
	leal	-32(%rax), %edx
	movb	$0, 15(%rsp)
	cmpb	$95, %dl
	cmovnb	%r10d, %eax
	movb	%al, 14(%rsp)
	leaq	32800(%rdi), %rax
	cmpq	%r8, %rax
	jb	.Lhrdbf_1294
	jmp	.Lhrdbf_1295
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1297:
	addq	$1, %rax
	cmpq	%r8, %rax
	jnb	.Lhrdbf_1295
.Lhrdbf_1294:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_1297
	cmpq	%r8, %rax
	jnb	.Lhrdbf_1295
	leaq	14(%rsp), %rdx
	jmp	.Lhrdbf_1296
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1299:
	movb	%cl, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%r8, %rax
	jnb	.Lhrdbf_1295
.Lhrdbf_1296:
	movzbl	(%rdx), %ecx
	testb	%cl, %cl
	jne	.Lhrdbf_1299
.Lhrdbf_1295:
	addl	$1, %r9d
	movb	$0, (%rax)
	cmpl	$11, %r9d
	je	.Lhrdbf_1291
	movl	%r9d, %eax
	movzbl	(%rsi,%rax), %eax
	testb	%al, %al
	jne	.Lhrdbf_1300
.Lhrdbf_1291:
	addq	$16, %rsp
	ret
.Lhrdbf_1311:
	ret
	.size	hrdbf_local_dname, .-hrdbf_local_dname
	.p2align 4
	.type	hrdbf_app_view_count, @function
hrdbf_app_view_count:
.Lhrdbf_entry_hrdbf_app_view_count:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rdx
	movl	hrdbf_wa_tab+119236(%rdx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_1313
	movl	hrdbf_wa_tab+119216(%rdx), %esi
	movq	%rsi, %rcx
	salq	$4, %rcx
	subq	%rsi, %rcx
	salq	$7, %rcx
	leaq	hrdbf_wa_tab(%rdx,%rcx), %rdx
	cmpq	$0, 34224(%rdx)
	je	.Lhrdbf_1313
	movl	34248(%rdx), %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1313:
	imulq	$160912, %rax, %rax
	movl	hrdbf_wa_tab+16(%rax), %eax
	ret
	.size	hrdbf_app_view_count, .-hrdbf_app_view_count
	.p2align 4
	.type	hrdbf_app_view_rec, @function
hrdbf_app_view_rec:
.Lhrdbf_entry_hrdbf_app_view_rec:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	movl	hrdbf_wa_tab+119236(%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbf_1316
	movl	hrdbf_wa_tab+119216(%rax), %ecx
	movq	%rcx, %rdx
	salq	$4, %rdx
	subq	%rcx, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	cmpq	$0, 34224(%rax)
	je	.Lhrdbf_1316
	movq	34240(%rax), %rax
	movl	(%rax,%rdi,8), %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1316:
	leaq	1(%rdi), %rax
	ret
	.size	hrdbf_app_view_rec, .-hrdbf_app_view_rec
	.p2align 4
	.type	hrdbf_app_view_place, @function
hrdbf_app_view_place:
.Lhrdbf_entry_hrdbf_app_view_place:
	movl	hrdbf_wa_cur(%rip), %r9d
	movl	%esi, %r10d
	movq	%rdi, %rax
	imulq	$160912, %r9, %rdx
	movl	hrdbf_wa_tab+119236(%rdx), %ecx
	leaq	hrdbf_wa_tab(%rdx), %rsi
	testl	%ecx, %ecx
	je	.Lhrdbf_1319
	movl	119216(%rsi), %edi
	movq	%rdi, %rcx
	salq	$4, %rcx
	subq	%rdi, %rcx
	salq	$7, %rcx
	cmpq	$0, hrdbf_wa_tab+34224(%rdx,%rcx)
	je	.Lhrdbf_1319
	imulq	$160912, %r9, %r9
	movq	%rax, 119224(%rsi)
	call .Lhrdbf_entry_hrdbf_app_order_sync
	movb	%r10b, hrdbf_wa_tab+38(%r9)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1319:
	movl	16(%rsi), %esi
	leaq	1(%rax), %rdx
	cmpq	%rsi, %rax
	leaq	1(%rsi), %rcx
	cmovb	%rdx, %rcx
	imulq	$160912, %r9, %rdx
	movq	%rcx, hrdbf_wa_tab+24(%rdx)
	addq	$hrdbf_wa_tab, %rdx
	cmpq	%rsi, %rax
	setnb	39(%rdx)
	imulq	$160912, %r9, %r9
	movb	%r10b, hrdbf_wa_tab+38(%r9)
	ret
	.size	hrdbf_app_view_place, .-hrdbf_app_view_place
	.section	.rodata
.Lhrdbf_C30:
	.string	"0123456789ABCDEF"
	.text
	.p2align 4
	.type	hrdbf_local_dhex, @function
hrdbf_local_dhex:
.Lhrdbf_entry_hrdbf_local_dhex:
	movl	%esi, %eax
	subq	$16, %rsp
	leaq	32959(%rdi), %rcx
	shrl	$4, %eax
	movb	$0, 15(%rsp)
	movzbl	.Lhrdbf_C30(%rax), %eax
	movb	%al, 14(%rsp)
	leaq	32800(%rdi), %rax
	cmpq	%rcx, %rax
	jnb	.Lhrdbf_1349
	movq	%rax, %rdx
	jmp	.Lhrdbf_1326
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1330:
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jnb	.Lhrdbf_1328
.Lhrdbf_1326:
	cmpb	$0, (%rdx)
	jne	.Lhrdbf_1330
	cmpq	%rcx, %rdx
	jnb	.Lhrdbf_1328
	leaq	14(%rsp), %rdi
	jmp	.Lhrdbf_1329
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1332:
	movb	%r8b, (%rdx)
	addq	$1, %rdx
	addq	$1, %rdi
	cmpq	%rcx, %rdx
	jnb	.Lhrdbf_1328
.Lhrdbf_1329:
	movzbl	(%rdi), %r8d
	testb	%r8b, %r8b
	jne	.Lhrdbf_1332
.Lhrdbf_1328:
	andl	$15, %esi
	movb	$0, (%rdx)
	movzbl	.Lhrdbf_C30(%rsi), %edx
	movb	%dl, 14(%rsp)
	jmp	.Lhrdbf_1333
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1336:
	addq	$1, %rax
	cmpq	%rcx, %rax
	jnb	.Lhrdbf_1334
.Lhrdbf_1333:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_1336
	cmpq	%rcx, %rax
	jnb	.Lhrdbf_1334
	leaq	14(%rsp), %rdx
	jmp	.Lhrdbf_1335
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1338:
	movb	%sil, (%rax)
	addq	$1, %rax
	addq	$1, %rdx
	cmpq	%rcx, %rax
	jnb	.Lhrdbf_1334
.Lhrdbf_1335:
	movzbl	(%rdx), %esi
	testb	%sil, %sil
	jne	.Lhrdbf_1338
.Lhrdbf_1334:
	movb	$0, (%rax)
	addq	$16, %rsp
	ret
.Lhrdbf_1349:
	movb	$0, 32800(%rdi)
	jmp	.Lhrdbf_1334
	.size	hrdbf_local_dhex, .-hrdbf_local_dhex
	.p2align 4
	.type	hrdbf_app_view_active, @function
hrdbf_app_view_active:
.Lhrdbf_entry_hrdbf_app_view_active:
	movl	hrdbf_wa_cur(%rip), %ecx
	movl	$1, %edx
	imulq	$160912, %rcx, %rax
	cmpq	$0, hrdbf_wa_tab+156800(%rax)
	jne	.Lhrdbf_1350
	movl	hrdbf_wa_tab+156476(%rax), %edi
	testl	%edi, %edi
	je	.Lhrdbf_1368
.Lhrdbf_1350:
	movl	%edx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1368:
	movl	hrdbf_app_set_del(%rip), %edx
	movl	hrdbf_wa_tab+119236(%rax), %r9d
	movl	hrdbf_wa_tab+119216(%rax), %esi
	testl	%edx, %edx
	jne	.Lhrdbf_1369
	movq	%rsi, %r8
	salq	$4, %r8
	subq	%rsi, %r8
	salq	$7, %r8
	leaq	hrdbf_wa_tab(%rax,%r8), %rax
	movl	36140(%rax), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_1354
	movl	36100(%rax), %edi
.Lhrdbf_1354:
	testl	%r9d, %r9d
	je	.Lhrdbf_1350
.Lhrdbf_1353:
	movq	%rsi, %r8
	imulq	$160912, %rcx, %rcx
	xorl	%edx, %edx
	salq	$4, %r8
	movq	%r8, %rax
	subq	%rsi, %rax
	salq	$7, %rax
	cmpq	$0, hrdbf_wa_tab+34224(%rax,%rcx)
	je	.Lhrdbf_1350
	movq	%rdi, %rax
	addq	%rsi, %r8
	movl	$1, %edx
	salq	$4, %rax
	salq	$9, %r8
	addq	%rdi, %rax
	salq	$6, %rax
	addq	%rcx, %rax
	leaq	hrdbf_wa_tab(%rax,%r8), %rax
	movl	49600(%rax), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_1350
	movl	50144(%rax), %eax
	xorl	%edx, %edx
	testl	%eax, %eax
	setne	%dl
	jmp	.Lhrdbf_1350
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1369:
	xorl	%edx, %edx
	testl	%r9d, %r9d
	je	.Lhrdbf_1350
	movq	%rsi, %rdx
	salq	$4, %rdx
	subq	%rsi, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	movl	$1, %edx
	cmpq	$0, 34224(%rax)
	jne	.Lhrdbf_1350
	movl	36140(%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbf_1350
	movl	36100(%rax), %edi
	jmp	.Lhrdbf_1353
	.size	hrdbf_app_view_active, .-hrdbf_app_view_active
	.p2align 4
	.globl	hrdbf_close
	.type	hrdbf_close, @function
hrdbf_close:
.Lhrdbf_entry_hrdbf_close:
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
	.globl	hrdbf_number
	.type	hrdbf_number, @function
hrdbf_number:
.Lhrdbf_entry_hrdbf_number:
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%rdx, %r12
	pushq	%rbp
	pushq	%rbx
	movzbl	12(%rsi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_1394
	movq	%rsi, %rbp
	movq	%rdi, %rcx
	xorl	%edx, %edx
	jmp	.Lhrdbf_1373
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1374:
	addl	$1, %edx
	addq	$1, %rcx
	cmpl	%edx, %eax
	je	.Lhrdbf_1394
.Lhrdbf_1373:
	cmpb	$32, (%rcx)
	je	.Lhrdbf_1374
	jmp	.Lhrdbf_1376
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1393:
	movl	%ecx, %eax
.Lhrdbf_1376:
	cmpl	%eax, %edx
	jnb	.Lhrdbf_1375
	leal	-1(%rax), %esi
	cmpb	$32, (%rdi,%rsi)
	movq	%rsi, %rcx
	je	.Lhrdbf_1393
.Lhrdbf_1377:
	movabs	$9223372036854775807, %r11
	movl	%edx, %ecx
	xorl	%r13d, %r13d
	movzbl	(%rdi,%rcx), %ecx
	leal	-43(%rcx), %esi
	andl	$253, %esi
	je	.Lhrdbf_1417
.Lhrdbf_1378:
	cmpl	%eax, %edx
	jnb	.Lhrdbf_1399
	movl	%edx, %ecx
	subl	$1, %eax
	xorl	%r8d, %r8d
	xorl	%r10d, %r10d
	leaq	1(%rdi,%rcx), %r9
	subl	%edx, %eax
	leaq	(%rdi,%rcx), %rsi
	xorl	%edx, %edx
	movabs	$-3689348814741910323, %rbx
	addq	%rax, %r9
	xorl	%edi, %edi
	jmp	.Lhrdbf_1384
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1419:
	testl	%r8d, %r8d
	jne	.Lhrdbf_1383
	addq	$1, %rsi
	movl	$1, %r8d
	cmpq	%r9, %rsi
	je	.Lhrdbf_1418
.Lhrdbf_1384:
	movzbl	(%rsi), %eax
	movq	%rax, %rcx
	cmpb	$46, %al
	je	.Lhrdbf_1419
.Lhrdbf_1383:
	subl	$48, %eax
	cmpl	$9, %eax
	ja	.Lhrdbf_1399
.Lhrdbf_1420:
	movl	%eax, %r14d
	movq	%r11, %rdx
	subq	%r14, %rdx
	movq	%rdx, %rax
	mulq	%rbx
	shrq	$3, %rdx
	cmpq	%rdi, %rdx
	jb	.Lhrdbf_1404
	leaq	(%rdi,%rdi,4), %rax
	leaq	-48(%rcx,%rax,2), %rdi
	testl	%r8d, %r8d
	je	.Lhrdbf_1401
	addq	$1, %rsi
	addl	$1, %r10d
	cmpq	%r9, %rsi
	je	.Lhrdbf_1382
	movzbl	(%rsi), %ecx
	movzbl	%cl, %eax
	subl	$48, %eax
	cmpl	$9, %eax
	jbe	.Lhrdbf_1420
.Lhrdbf_1399:
	movl	$5, %eax
.Lhrdbf_1371:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1401:
	addq	$1, %rsi
	movl	$1, %edx
	cmpq	%r9, %rsi
	jne	.Lhrdbf_1384
.Lhrdbf_1418:
	movl	$5, %eax
	testl	%edx, %edx
	je	.Lhrdbf_1371
.Lhrdbf_1382:
	movzbl	13(%rbp), %ecx
	movl	$5, %eax
	cmpl	%r10d, %ecx
	jb	.Lhrdbf_1371
	movabs	$922337203685477580, %rsi
	leal	1(%r10), %eax
	cmpl	%ecx, %r10d
	jb	.Lhrdbf_1386
	jmp	.Lhrdbf_1421
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1423:
	leaq	(%rdi,%rdi,4), %rdi
	leal	1(%rax), %edx
	addq	%rdi, %rdi
	cmpl	%eax, %ecx
	je	.Lhrdbf_1422
	movl	%edx, %eax
.Lhrdbf_1386:
	cmpq	%rdi, %rsi
	jnb	.Lhrdbf_1423
.Lhrdbf_1404:
	popq	%rbx
	movl	$4, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1375:
	cmpl	%edx, %eax
	jne	.Lhrdbf_1377
	.p2align 4
	.p2align 3
.Lhrdbf_1394:
	xorl	%edi, %edi
.Lhrdbf_1372:
	movq	%rdi, (%r12)
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1417:
	addl	$1, %edx
	cmpb	$45, %cl
	jne	.Lhrdbf_1378
	movl	$1, %r13d
	addq	$1, %r11
	jmp	.Lhrdbf_1378
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1422:
	testl	%r13d, %r13d
	je	.Lhrdbf_1372
.Lhrdbf_1390:
	negq	%rdi
	jmp	.Lhrdbf_1372
.Lhrdbf_1421:
	testl	%r13d, %r13d
	je	.Lhrdbf_1372
	movabs	$-9223372036854775808, %rax
	cmpq	%rax, %rdi
	je	.Lhrdbf_1372
	jmp	.Lhrdbf_1390
	.size	hrdbf_number, .-hrdbf_number
	.p2align 4
	.type	hrdbf_local_nxnum_record, @function
hrdbf_local_nxnum_record:
.Lhrdbf_entry_hrdbf_local_nxnum_record:
	pushq	%r12
	pushq	%rbp
	movq	%rdi, %rbp
	movq	%rsi, %rdi
	pushq	%rbx
	movq	%rbp, %rsi
	movq	%rdx, %rbx
	subq	$16, %rsp
	leaq	8(%rsp), %rdx
	call .Lhrdbf_entry_hrdbf_number
	testl	%eax, %eax
	je	.Lhrdbf_1425
.Lhrdbf_1427:
	addq	$16, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1425:
	movzbl	12(%rbp), %ecx
	leal	-1(%rcx), %r10d
	cmpl	$15, %r10d
	ja	.Lhrdbf_1427
	movzbl	13(%rbp), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbf_1450
.Lhrdbf_1428:
	movq	8(%rsp), %rbp
	movl	%ecx, %r11d
	leaq	(%rbx,%r10), %rdi
	movabs	$-3689348814741910323, %r9
	movq	%rbp, %r12
	negq	%r12
	cmovs	%rbp, %r12
	subl	%r8d, %r11d
	jmp	.Lhrdbf_1432
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1429:
	movq	%r12, %rax
	movq	%r12, %rsi
	subq	$1, %rdi
	mulq	%r9
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rax
	movq	%rdx, %r12
	addq	%rax, %rax
	subq	%rax, %rsi
	addl	$48, %esi
	movb	%sil, 1(%rdi)
	subl	$1, %ecx
	je	.Lhrdbf_1431
.Lhrdbf_1432:
	testl	%r8d, %r8d
	je	.Lhrdbf_1429
.Lhrdbf_1430:
	cmpl	%r11d, %ecx
	jne	.Lhrdbf_1429
	movb	$46, (%rdi)
	subq	$1, %rdi
	subl	$1, %ecx
	jne	.Lhrdbf_1430
	.p2align 4
	.p2align 3
.Lhrdbf_1431:
	testq	%r12, %r12
	jne	.Lhrdbf_1427
	testq	%rbp, %rbp
	js	.Lhrdbf_1433
.Lhrdbf_1436:
	addq	$16, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1450:
	leal	2(%r8), %eax
	cmpl	%eax, %ecx
	jnb	.Lhrdbf_1428
	jmp	.Lhrdbf_1427
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1433:
	leaq	1(%rbx,%r10), %rcx
	movl	$92, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_1435:
	movzbl	(%rbx), %eax
	cmpb	$46, %al
	je	.Lhrdbf_1434
	movl	%esi, %edx
	subl	%eax, %edx
	movb	%dl, (%rbx)
.Lhrdbf_1434:
	addq	$1, %rbx
	cmpq	%rbx, %rcx
	jne	.Lhrdbf_1435
	jmp	.Lhrdbf_1436
	.size	hrdbf_local_nxnum_record, .-hrdbf_local_nxnum_record
	.p2align 4
	.globl	hrdbf_top
	.type	hrdbf_top, @function
hrdbf_top:
.Lhrdbf_entry_hrdbf_top:
	cmpb	$0, 40(%rdi)
	movl	$6, %eax
	je	.Lhrdbf_1451
	movl	16(%rdi), %eax
	movq	$1, 24(%rdi)
	testl	%eax, %eax
	sete	%dl
	movzbl	%dl, %eax
	movb	%dl, %ah
	movw	%ax, 38(%rdi)
	xorl	%eax, %eax
.Lhrdbf_1451:
	ret
	.size	hrdbf_top, .-hrdbf_top
	.p2align 4
	.globl	hrdbf_skip
	.type	hrdbf_skip, @function
hrdbf_skip:
.Lhrdbf_entry_hrdbf_skip:
	cmpb	$0, 40(%rdi)
	movq	%rdi, %rax
	movl	$6, %edx
	je	.Lhrdbf_1454
	testq	%rsi, %rsi
	je	.Lhrdbf_1456
	movb	$0, 38(%rdi)
	movq	24(%rdi), %rcx
	jle	.Lhrdbf_1457
	movl	16(%rdi), %edx
	movq	%rdx, %r8
	movq	%rdx, %rdi
	addq	$1, %rdx
	subq	%rcx, %r8
	addq	%rsi, %rcx
	addq	$1, %r8
	cmpq	%rsi, %r8
	cmovnb	%rcx, %rdx
	movq	%rdx, 24(%rax)
.Lhrdbf_1462:
	movl	$1, %edx
	testl	%edi, %edi
	jne	.Lhrdbf_1471
	movb	%dl, 39(%rax)
.Lhrdbf_1456:
	xorl	%edx, %edx
.Lhrdbf_1454:
	movl	%edx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1457:
	movq	%rsi, %rdx
	negq	%rdx
	cmpq	%rcx, %rdx
	jb	.Lhrdbf_1460
	xorl	%edx, %edx
	movq	$1, 24(%rdi)
	movb	$1, 38(%rdi)
	movb	%dl, 39(%rax)
	jmp	.Lhrdbf_1456
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1471:
	cmpq	24(%rax), %rdi
	setb	%dl
	movb	%dl, 39(%rax)
	jmp	.Lhrdbf_1456
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1460:
	addq	%rcx, %rsi
	movq	%rsi, 24(%rdi)
	movl	16(%rdi), %edi
	jmp	.Lhrdbf_1462
	.size	hrdbf_skip, .-hrdbf_skip
	.p2align 4
	.globl	hrdbf_get
	.type	hrdbf_get, @function
hrdbf_get:
.Lhrdbf_entry_hrdbf_get:
	movb	$0, 56(%rdx)
	movq	%rdi, %rax
	movq	%rdx, %rdi
	movb	$0, 2(%rdx)
	movl	$85, %edx
	movw	%dx, (%rdi)
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movl	$0, 40(%rdi)
	movq	$0, 64(%rdi)
	movb	$0, 24(%rdi)
	movq	$0x000000000, 32(%rdi)
	movq	$0, 48(%rdi)
	cmpb	$0, 40(%rax)
	je	.Lhrdbf_1513
	testl	%esi, %esi
	je	.Lhrdbf_1475
	movzwl	36(%rax), %edx
	cmpl	%esi, %edx
	jb	.Lhrdbf_1475
	leal	-1(%rsi), %edx
	leaq	4(%rdx), %rsi
	salq	$4, %rdx
	salq	$4, %rsi
	addq	%rax, %rdx
	movzwl	11(%rax,%rsi), %ecx
	movw	%cx, (%rdi)
	movzbl	77(%rdx), %r9d
	movb	%r9b, 2(%rdi)
	movq	24(%rax), %r8
	movl	16(%rax), %r10d
	cmpq	%r8, %r10
	jb	.Lhrdbf_1475
	movzwl	34(%rax), %r10d
	subq	$1, %r8
	movzwl	78(%rdx), %edx
	movq	(%rax), %r11
	imulq	%r10, %r8
	movzwl	32(%rax), %r10d
	addq	%r10, %rdx
	addq	%rdx, %r8
	addq	%r11, %r8
	cmpb	$67, %cl
	je	.Lhrdbf_1565
	movl	%ecx, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	je	.Lhrdbf_1566
	movzbl	%ch, %esi
	cmpb	$77, %cl
	je	.Lhrdbf_1567
	cmpb	$68, %cl
	je	.Lhrdbf_1568
	cmpb	$73, %cl
	je	.Lhrdbf_1569
	subl	$61, %ecx
	cmpb	$28, %cl
	ja	.Lhrdbf_1499
	movl	$1, %eax
	salq	%cl, %rax
	testl	$8388617, %eax
	jne	.Lhrdbf_1500
	testl	$268439552, %eax
	jne	.Lhrdbf_1497
	cmpb	$5, %cl
	jne	.Lhrdbf_1499
	movsd	(%r8), %xmm2
	movzbl	%r9b, %edx
	movapd	%xmm2, %xmm0
	testb	%r9b, %r9b
	je	.Lhrdbf_1503
	movsd	.Lhrdbf_C0(%rip), %xmm1
	xorl	%eax, %eax
	testb	$1, %dl
	je	.Lhrdbf_1504
	mulsd	%xmm1, %xmm0
	movl	$1, %eax
	cmpl	$1, %edx
	je	.Lhrdbf_1503
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_1504:
	mulsd	%xmm1, %xmm0
	addl	$2, %eax
	mulsd	%xmm1, %xmm0
	cmpl	%eax, %edx
	jne	.Lhrdbf_1504
.Lhrdbf_1503:
	comisd	.Lhrdbf_C33(%rip), %xmm0
	movb	$20, 1(%rdi)
	ja	.Lhrdbf_1505
	movsd	.Lhrdbf_C34(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_1505
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_1570
	addsd	.Lhrdbf_C35(%rip), %xmm0
.Lhrdbf_1510:
	cvttsd2siq	%xmm0, %rax
	movq	%rax, 16(%rdi)
	.p2align 4
	.p2align 3
.Lhrdbf_1475:
	xorl	%ecx, %ecx
.Lhrdbf_1472:
	movl	%ecx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1513:
	movl	$6, %ecx
	movl	%ecx, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1565:
	movq	%r8, 8(%rdi)
	jmp	.Lhrdbf_1475
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1500:
	movl	(%r8), %eax
	movl	4(%r8), %edx
	salq	$32, %rax
	orq	%rdx, %rax
	movq	%rax, 48(%rdi)
	jmp	.Lhrdbf_1475
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1569:
	cmpb	$4, %sil
	je	.Lhrdbf_1571
.Lhrdbf_1497:
	movq	(%r8), %rax
	testb	%r9b, %r9b
	movl	$20, %edx
	movq	%rax, 16(%rdi)
	leal	21(%r9), %eax
	cmove	%edx, %eax
	movb	%al, 1(%rdi)
	jmp	.Lhrdbf_1475
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1566:
	leaq	16(%rdi), %rdx
	addq	%rax, %rsi
	movq	%r8, %rdi
	jmp .Lhrdbf_entry_hrdbf_number
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1499:
	movzbl	(%r8), %eax
	leal	-84(%rax), %edx
	cmpb	$37, %dl
	ja	.Lhrdbf_1511
	movabs	$141733920801, %rcx
	btq	%rdx, %rcx
	jnc	.Lhrdbf_1512
	movb	$1, 56(%rdi)
	jmp	.Lhrdbf_1475
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1505:
	movb	$1, 24(%rdi)
	movsd	%xmm2, 32(%rdi)
	jmp	.Lhrdbf_1475
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1567:
	xorl	%edx, %edx
	cmpb	$4, %sil
	je	.Lhrdbf_1572
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_1480:
	cmpb	$32, (%r8,%rdx)
	jne	.Lhrdbf_1573
	addq	$1, %rdx
	cmpq	$10, %rdx
	jne	.Lhrdbf_1480
	jmp	.Lhrdbf_1475
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1568:
	leaq	8(%r8), %rdx
	movq	%r8, %rax
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_1493:
	cmpb	$32, (%rax)
	jne	.Lhrdbf_1526
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1493
	jmp	.Lhrdbf_1475
.Lhrdbf_1573:
	movl	$9, %esi
	leaq	1(%r8,%rdx), %r9
	leaq	(%r8,%rdx), %rcx
	subl	%edx, %esi
	addq	%rsi, %r9
	xorl	%esi, %esi
	jmp	.Lhrdbf_1482
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1574:
	subl	$48, %edx
	leaq	(%rsi,%rsi,4), %rsi
	addq	$1, %rcx
	movslq	%edx, %rdx
	leaq	(%rdx,%rsi,2), %rsi
	cmpq	%r9, %rcx
	je	.Lhrdbf_1481
.Lhrdbf_1482:
	movzbl	(%rcx), %edx
	leal	-48(%rdx), %r8d
	cmpb	$9, %r8b
	jbe	.Lhrdbf_1574
.Lhrdbf_1534:
	movl	$5, %ecx
	jmp	.Lhrdbf_1472
.Lhrdbf_1572:
	movl	(%r8), %esi
.Lhrdbf_1481:
	testq	%rsi, %rsi
	je	.Lhrdbf_1475
	movzbl	(%r11), %edx
	movq	56(%rax), %r8
	leal	-48(%rdx), %ecx
	cmpb	$2, %cl
	jbe	.Lhrdbf_1535
	cmpb	$-11, %dl
	je	.Lhrdbf_1535
	movq	%r8, %rdx
	shrq	$9, %rdx
	cmpq	%rsi, %rdx
	jb	.Lhrdbf_1475
	salq	$9, %rsi
	cmpq	%r8, %rsi
	jnb	.Lhrdbf_1475
	movq	48(%rax), %rdx
	movq	%rsi, %rax
	jmp	.Lhrdbf_1488
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1490:
	addq	$1, %rax
	cmpq	%r8, %rax
	jnb	.Lhrdbf_1489
.Lhrdbf_1488:
	cmpb	$26, (%rdx,%rax)
	jne	.Lhrdbf_1490
.Lhrdbf_1489:
	addq	%rsi, %rdx
	subq	%rsi, %rax
	movq	%rdx, 8(%rdi)
	movq	%rax, 64(%rdi)
	jmp	.Lhrdbf_1475
.Lhrdbf_1571:
	movslq	(%r8), %rax
	testb	%r9b, %r9b
	movl	$10, %edx
	movq	%rax, 16(%rdi)
	leal	11(%r9), %eax
	cmove	%edx, %eax
	movb	%al, 1(%rdi)
	jmp	.Lhrdbf_1475
.Lhrdbf_1526:
	xorl	%esi, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_1492:
	movzbl	(%r8), %eax
	leal	-48(%rax), %ecx
	cmpb	$9, %cl
	ja	.Lhrdbf_1534
	leal	(%rsi,%rsi,4), %ecx
	addq	$1, %r8
	leal	-48(%rax,%rcx,2), %esi
	cmpq	%rdx, %r8
	jne	.Lhrdbf_1492
	movl	%esi, %r8d
	movl	%esi, %r9d
	imulq	$1374389535, %r8, %rdx
	shrq	$37, %rdx
	movl	%edx, %eax
	imulq	$1374389535, %rax, %rax
	shrq	$37, %rax
	imull	$100, %eax, %ecx
	movl	%edx, %eax
	imull	$100, %edx, %edx
	subl	%ecx, %eax
	movl	$5, %ecx
	subl	%edx, %r9d
	leal	-1(%rax), %edx
	cmpl	$11, %edx
	ja	.Lhrdbf_1472
	cmpl	$9999, %esi
	jbe	.Lhrdbf_1472
	testl	%r9d, %r9d
	je	.Lhrdbf_1472
	movzbl	hrdbf_local_days.2(%rdx), %r10d
	cmpl	$2, %eax
	je	.Lhrdbf_1575
.Lhrdbf_1494:
	movl	$5, %ecx
	cmpl	%r9d, %r10d
	jb	.Lhrdbf_1472
	movl	%esi, 40(%rdi)
	jmp	.Lhrdbf_1475
.Lhrdbf_1512:
	andl	$-41, %eax
	cmpb	$70, %al
	je	.Lhrdbf_1475
	jmp	.Lhrdbf_1534
.Lhrdbf_1511:
	movl	%eax, %edx
	andl	$-41, %edx
	cmpb	$70, %dl
	je	.Lhrdbf_1475
	movzbl	%al, %edx
	cmpb	$63, %al
	je	.Lhrdbf_1475
	cmpl	$32, %edx
	je	.Lhrdbf_1475
	jmp	.Lhrdbf_1534
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1535:
	movl	$1, %ecx
	cmpq	$511, %r8
	jbe	.Lhrdbf_1472
	movq	48(%rax), %r10
	movl	$5, %ecx
	movzwl	6(%r10), %r9d
	rolw	$8, %r9w
	movzwl	%r9w, %r9d
	testq	%r9, %r9
	je	.Lhrdbf_1472
	movq	%r8, %rax
	xorl	%edx, %edx
	divq	%r9
	cmpq	%rsi, %rax
	jb	.Lhrdbf_1472
	imulq	%rsi, %r9
	cmpq	$511, %r9
	jbe	.Lhrdbf_1534
	cmpq	%r9, %r8
	jb	.Lhrdbf_1534
	subq	%r9, %r8
	cmpq	$7, %r8
	jbe	.Lhrdbf_1472
	leaq	(%r10,%r9), %rax
	cmpb	$0, (%rax)
	jne	.Lhrdbf_1524
	cmpb	$0, 1(%rax)
	jne	.Lhrdbf_1524
	cmpb	$0, 2(%rax)
	jne	.Lhrdbf_1524
	cmpb	$1, 3(%rax)
	jne	.Lhrdbf_1524
	movl	4(%rax), %edx
	subq	$8, %r8
	bswap	%edx
	movl	%edx, %edx
	cmpq	%rdx, %r8
	jb	.Lhrdbf_1534
	addq	$8, %rax
	movq	%rdx, 64(%rdi)
	movq	%rax, 8(%rdi)
	jmp	.Lhrdbf_1475
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1570:
	subsd	.Lhrdbf_C35(%rip), %xmm0
	jmp	.Lhrdbf_1510
.Lhrdbf_1575:
	movl	$3518437209, %eax
	movq	%r8, %rcx
	imulq	%rax, %rcx
	shrq	$45, %rcx
	testb	$3, %cl
	jne	.Lhrdbf_1494
	movl	$100, %r8d
	movl	%ecx, %eax
	xorl	%edx, %edx
	divl	%r8d
	testl	%edx, %edx
	jne	.Lhrdbf_1495
	movl	$400, %r8d
	movl	%ecx, %eax
	xorl	%edx, %edx
	divl	%r8d
	testl	%edx, %edx
	jne	.Lhrdbf_1494
.Lhrdbf_1495:
	addl	$1, %r10d
	jmp	.Lhrdbf_1494
.Lhrdbf_1524:
	movl	$3, %ecx
	jmp	.Lhrdbf_1472
	.size	hrdbf_get, .-hrdbf_get
	.p2align 4
	.type	hrdbf_sort_compare, @function
hrdbf_sort_compare:
.Lhrdbf_entry_hrdbf_sort_compare:
	testl	%r8d, %r8d
	je	.Lhrdbf_1617
	pushq	%r15
	movl	%r8d, %r8d
	movd	%esi, %xmm3
	movq	%rdi, %r15
	pushq	%r14
	leaq	(%rcx,%r8,4), %rax
	movl	%edx, %r14d
	pushq	%r13
	movq	%rcx, %r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$184, %rsp
	movq	24(%rdi), %rbp
	movq	%rax, (%rsp)
	movq	%r9, 8(%rsp)
	jmp	.Lhrdbf_1596
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1620:
	movq	112(%rsp), %rax
	cmpq	%rax, 32(%rsp)
	jl	.Lhrdbf_1603
	jg	.Lhrdbf_1602
.Lhrdbf_1585:
	movq	(%rsp), %rax
	addq	$4, %r13
	cmpq	%rax, %r13
	je	.Lhrdbf_1616
.Lhrdbf_1596:
	movzwl	0(%r13), %r12d
	leaq	16(%rsp), %rdx
	movq	%r15, %rdi
	movq	%xmm3, 24(%r15)
	movl	%r12d, %esi
	call .Lhrdbf_entry_hrdbf_get
	movzbl	17(%rsp), %ebx
	testl	%eax, %eax
	jne	.Lhrdbf_1618
	movl	%r14d, %eax
	leaq	96(%rsp), %rdx
	movl	%r12d, %esi
	movq	%r15, %rdi
	movq	%rax, 24(%r15)
	call .Lhrdbf_entry_hrdbf_get
	movq	%rbp, 24(%r15)
	testl	%eax, %eax
	jne	.Lhrdbf_1612
	movzbl	16(%rsp), %eax
	cmpb	$67, %al
	je	.Lhrdbf_1619
	movl	%eax, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	je	.Lhrdbf_1620
	cmpb	$68, %al
	je	.Lhrdbf_1621
	cmpb	$76, %al
	jne	.Lhrdbf_1612
	movzbl	72(%rsp), %eax
	movzbl	152(%rsp), %edx
	cmpb	%dl, %al
	jb	.Lhrdbf_1603
	cmpb	%al, %dl
	jnb	.Lhrdbf_1585
.Lhrdbf_1602:
	movl	$1, %eax
	jmp	.Lhrdbf_1592
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1619:
	movzbl	%bl, %r10d
	testb	%bl, %bl
	je	.Lhrdbf_1585
	movq	24(%rsp), %r11
	movq	104(%rsp), %r9
	xorl	%esi, %esi
	movzbl	3(%r13), %ebx
	jmp	.Lhrdbf_1593
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1586:
	cmpl	%ecx, %edi
	jne	.Lhrdbf_1589
	addq	$1, %rsi
	cmpl	%r10d, %esi
	jnb	.Lhrdbf_1585
.Lhrdbf_1593:
	movzbl	(%r11,%rsi), %edi
	movzbl	(%r9,%rsi), %ecx
	movl	%edi, %edx
	movl	%ecx, %eax
	testb	%bl, %bl
	je	.Lhrdbf_1586
	jmp	.Lhrdbf_1590
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1622:
	addq	$1, %rsi
	cmpl	%r10d, %esi
	jnb	.Lhrdbf_1585
	movzbl	(%r11,%rsi), %edi
	movzbl	(%r9,%rsi), %ecx
	movl	%edi, %edx
	movl	%ecx, %eax
.Lhrdbf_1590:
	leal	-97(%rdx), %r8d
	subl	$32, %edx
	movzbl	%dl, %edx
	cmpb	$26, %r8b
	cmovb	%edx, %edi
	leal	-97(%rax), %edx
	subl	$32, %eax
	movzbl	%al, %eax
	cmpb	$26, %dl
	cmovb	%eax, %ecx
	cmpl	%ecx, %edi
	je	.Lhrdbf_1622
.Lhrdbf_1589:
	cmpl	%ecx, %edi
	sbbl	%eax, %eax
	orl	$1, %eax
.Lhrdbf_1592:
	cmpb	$0, 2(%r13)
	je	.Lhrdbf_1576
	negl	%eax
.Lhrdbf_1576:
	addq	$184, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1621:
	movl	56(%rsp), %eax
	movl	136(%rsp), %edx
	cmpl	%edx, %eax
	jb	.Lhrdbf_1603
	cmpl	%eax, %edx
	jnb	.Lhrdbf_1585
	jmp	.Lhrdbf_1602
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1612:
	movq	8(%rsp), %r15
.Lhrdbf_1580:
	movl	$0, (%r15)
.Lhrdbf_1616:
	xorl	%eax, %eax
	jmp	.Lhrdbf_1576
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1618:
	movq	%r15, %rbx
	movq	8(%rsp), %r15
	movq	%rbp, 24(%rbx)
	jmp	.Lhrdbf_1580
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1603:
	movl	$-1, %eax
	jmp	.Lhrdbf_1592
.Lhrdbf_1617:
	xorl	%eax, %eax
	ret
	.size	hrdbf_sort_compare, .-hrdbf_sort_compare
	.p2align 4
	.globl	hrdbf_deleted
	.type	hrdbf_deleted, @function
hrdbf_deleted:
.Lhrdbf_entry_hrdbf_deleted:
	cmpb	$0, 40(%rdi)
	movl	$6, %eax
	je	.Lhrdbf_1623
	movq	24(%rdi), %rax
	movl	16(%rdi), %ecx
	xorl	%edx, %edx
	cmpq	%rax, %rcx
	jb	.Lhrdbf_1625
	movzwl	34(%rdi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rdi), %edx
	addq	(%rdi), %rax
	cmpb	$42, (%rax,%rdx)
	sete	%dl
.Lhrdbf_1625:
	movb	%dl, (%rsi)
	xorl	%eax, %eax
.Lhrdbf_1623:
	ret
	.size	hrdbf_deleted, .-hrdbf_deleted
	.section	.rodata
	.align 8
.Lhrdbf_C36:
	.string	"' numeric content overflows int64"
	.align 8
.Lhrdbf_C37:
	.string	"' content is not valid for its type"
	.align 8
.Lhrdbf_C38:
	.string	"file has fewer than the 33 header bytes"
	.section	.rodata
.Lhrdbf_C39:
	.string	"version byte 0x"
	.section	.rodata
	.align 8
.Lhrdbf_C40:
	.string	" is not 0x03 (dBASE III table without memo; 0x83/0xF5 carry a memo file)"
	.section	.rodata
.Lhrdbf_C41:
	.string	"invalid FPT header"
	.section	.rodata
	.align 8
.Lhrdbf_C42:
	.string	"unsupported VFP table flags (DBC or other)"
	.section	.rodata
.Lhrdbf_C43:
	.string	"implausible header length "
.Lhrdbf_C44:
	.string	" or record length "
.Lhrdbf_C45:
	.string	" for file size "
.Lhrdbf_C46:
	.string	"field descriptor "
	.section	.rodata
	.align 8
.Lhrdbf_C47:
	.string	" truncated before end of header"
	.align 8
.Lhrdbf_C48:
	.string	"more than 2046 field descriptors"
	.section	.rodata
.Lhrdbf_C49:
	.string	" has an empty name"
.Lhrdbf_C50:
	.string	"duplicate field name '"
.Lhrdbf_C51:
	.string	"'"
	.section	.rodata
	.align 8
.Lhrdbf_C52:
	.string	"unsupported VFP field flags or offset"
	.align 8
.Lhrdbf_C53:
	.string	"VFP memo requires FPT and four-byte pointer"
	.align 8
.Lhrdbf_C54:
	.string	"unsupported VFP integer layout"
	.section	.rodata
.Lhrdbf_C55:
	.string	"unsupported VFP field type"
.Lhrdbf_C56:
	.string	"field '"
.Lhrdbf_C57:
	.string	"' has zero width"
.Lhrdbf_C58:
	.string	"C field '"
.Lhrdbf_C59:
	.string	"' declares decimals"
.Lhrdbf_C60:
	.string	"N field '"
.Lhrdbf_C61:
	.string	"' width "
.Lhrdbf_C62:
	.string	" / decimals "
.Lhrdbf_C63:
	.string	" outside supported range"
.Lhrdbf_C64:
	.string	"F field '"
.Lhrdbf_C65:
	.string	"L field '"
	.section	.rodata
	.align 8
.Lhrdbf_C66:
	.string	"' width must be 1 with no decimals"
	.section	.rodata
.Lhrdbf_C67:
	.string	"D field '"
	.section	.rodata
	.align 8
.Lhrdbf_C68:
	.string	"' width must be 8 with no decimals"
	.section	.rodata
.Lhrdbf_C69:
	.string	"M field '"
	.section	.rodata
	.align 8
.Lhrdbf_C70:
	.string	"' width must be 4 or 10 with no decimals"
	.align 8
.Lhrdbf_C71:
	.string	"unsupported VFP currency layout"
	.section	.rodata
.Lhrdbf_C72:
	.string	"I field '"
	.section	.rodata
	.align 8
.Lhrdbf_C73:
	.string	"' width must be 4 or 8 with no more than 17 decimals (binary integer)"
	.section	.rodata
.Lhrdbf_C74:
	.string	"B field '"
	.section	.rodata
	.align 8
.Lhrdbf_C75:
	.string	"' width must be 8 with no more than 17 decimals (IEEE double)"
	.section	.rodata
.Lhrdbf_C76:
	.string	"timestamp field '"
	.section	.rodata
	.align 8
.Lhrdbf_C77:
	.string	"' width must be 8 (Julian day plus milliseconds)"
	.align 8
.Lhrdbf_C78:
	.string	"modification stamp must have width 8, decimals 0 and flag 4"
	.section	.rodata
.Lhrdbf_C79:
	.string	"' has unsupported type '"
	.section	.rodata
	.align 8
.Lhrdbf_C80:
	.string	"' (only C/N/D/L/F/I/B/@/T/=, no memo)"
	.align 8
.Lhrdbf_C81:
	.string	"field widths exceed the 65535 record limit"
	.align 8
.Lhrdbf_C82:
	.string	"field descriptors not terminated by 0x0D"
	.section	.rodata
.Lhrdbf_C83:
	.string	"table declares no fields"
	.section	.rodata
	.align 8
.Lhrdbf_C84:
	.string	"field widths plus delete flag sum to "
	.section	.rodata
.Lhrdbf_C85:
	.string	" but header record length is "
	.section	.rodata
	.align 8
.Lhrdbf_C86:
	.string	"VFP requires 263-byte backlink area"
	.align 8
.Lhrdbf_C87:
	.string	"nonzero byte between field descriptors and header end"
	.section	.rodata
.Lhrdbf_C88:
	.string	"header record count "
.Lhrdbf_C89:
	.string	" exceeds the "
.Lhrdbf_C90:
	.string	" records physically present"
	.section	.rodata
	.align 8
.Lhrdbf_C91:
	.string	"unexpected trailing bytes after the last record (no 0x1A terminator)"
	.section	.rodata
.Lhrdbf_C92:
	.string	"record "
.Lhrdbf_C93:
	.string	" has delete flag 0x"
.Lhrdbf_C94:
	.string	" (expected space or '*')"
.Lhrdbf_C95:
	.string	" field '"
	.section	.rodata
	.align 8
.Lhrdbf_C96:
	.string	" (logical byte must be T/F/Y/N/?/space)"
	.section	.rodata
.Lhrdbf_C97:
	.string	" inside a deleted record"
	.text
	.p2align 4
	.globl	hrdbf_open_memo
	.type	hrdbf_open_memo, @function
hrdbf_open_memo:
.Lhrdbf_entry_hrdbf_open_memo:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$168, %rsp
	movb	$0, 32800(%rdi)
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
	jbe	.Lhrdbf_1803
	movzbl	(%rsi), %eax
	movq	%rdx, %r12
	movq	%rsi, %rbp
	movq	%rcx, %r13
	leal	-48(%rax), %edx
	cmpb	$2, %dl
	jbe	.Lhrdbf_1635
	cmpb	$3, %al
	je	.Lhrdbf_1631
	cmpb	$-125, %al
	setne	%sil
	cmpb	$-11, %al
	setne	%cl
	testb	%cl, %sil
	jne	.Lhrdbf_1719
	testq	%r13, %r13
	je	.Lhrdbf_1719
	cmpb	$-11, %al
	je	.Lhrdbf_1804
.Lhrdbf_1636:
	movq	%r13, hrdbf_open_tmp+48(%rip)
	movq	%r8, hrdbf_open_tmp+56(%rip)
	movzwl	8(%rbp), %r14d
	movw	%r14w, hrdbf_open_tmp+32(%rip)
	movzwl	10(%rbp), %edi
	movw	%di, hrdbf_open_tmp+34(%rip)
	movl	4(%rbp), %esi
	movl	%esi, hrdbf_open_tmp+16(%rip)
	cmpw	$32, %r14w
	jbe	.Lhrdbf_1643
	movzwl	%r14w, %r11d
	cmpq	%r11, %r12
	jb	.Lhrdbf_1643
	testl	%edi, %edi
	je	.Lhrdbf_1643
	movq	%r11, %rdx
	movl	%esi, 24(%rsp)
	movl	$1, %ecx
	leaq	32(%rbp), %rax
	andl	$65504, %edx
	movw	%di, 16(%rsp)
	movl	%ecx, %r15d
	movl	%edi, 28(%rsp)
	movw	%r14w, 32(%rsp)
	movq	%r12, 40(%rsp)
	movq	%rdx, (%rsp)
	movl	$32, %edx
	movq	%r8, 48(%rsp)
	movq	%rdx, %r8
.Lhrdbf_1695:
	cmpb	$13, (%rax)
	je	.Lhrdbf_1805
	movq	(%rsp), %rdx
	cmpq	%rdx, %r8
	je	.Lhrdbf_1806
	movzwl	hrdbf_open_tmp+36(%rip), %ecx
	cmpw	$2046, %cx
	je	.Lhrdbf_1807
	leal	1(%rcx), %r10d
	movq	%rcx, 8(%rsp)
	movzwl	%cx, %edx
	xorl	%esi, %esi
	movw	%r10w, hrdbf_open_tmp+36(%rip)
	salq	$4, %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_1652:
	movzbl	(%rax,%rsi), %edi
	movb	%dil, hrdbf_open_tmp+64(%rcx,%rsi)
	addq	$1, %rsi
	cmpq	$11, %rsi
	jne	.Lhrdbf_1652
	movq	%rdx, %rsi
	salq	$4, %rsi
	cmpb	$0, hrdbf_open_tmp+64(%rsi)
	je	.Lhrdbf_1808
	xorl	%r9d, %r9d
	movzwl	%r10w, %r10d
	xorl	%edi, %edi
	addl	$1, %r9d
	cmpl	%r10d, %r9d
	jnb	.Lhrdbf_1809
	.p2align 4
	.p2align 3
.Lhrdbf_1717:
	xorl	%esi, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_1657:
	movzbl	hrdbf_open_tmp+64(%rsi,%rcx), %r14d
	cmpb	%r14b, hrdbf_open_tmp+64(%rsi,%rdi)
	jne	.Lhrdbf_1810
	addq	$1, %rsi
	cmpq	$11, %rsi
	jne	.Lhrdbf_1657
	movq	%rbx, %rdi
	movl	$.Lhrdbf_C50, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	8(%rsp), %rax
	movq	%rbx, %rdi
	salq	$4, %rax
	leaq	hrdbf_open_tmp+64(%rax), %rsi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C51, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	jmp	.Lhrdbf_1630
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1810:
	addl	$1, %r9d
	addq	$16, %rdi
	cmpl	%r10d, %r9d
	jb	.Lhrdbf_1717
.Lhrdbf_1809:
	movq	%rdx, %rsi
	movzbl	11(%rax), %edi
	salq	$4, %rsi
	leaq	hrdbf_open_tmp+64(%rsi), %r9
	movb	%dil, 11(%r9)
	movzbl	16(%rax), %esi
	movb	%sil, 12(%r9)
	movzbl	17(%rax), %r10d
	movw	%r15w, 14(%r9)
	movb	%r10b, 13(%r9)
	movzbl	0(%rbp), %r14d
	leal	-48(%r14), %r12d
	movb	%r12b, 56(%rsp)
	cmpb	$2, %r12b
	ja	.Lhrdbf_1658
	subl	$49, %r14d
	movzbl	18(%rax), %r12d
	cmpb	$1, %r14b
	ja	.Lhrdbf_1659
	cmpb	$73, %dil
	jne	.Lhrdbf_1659
	cmpb	$12, %r12b
	je	.Lhrdbf_1660
	testb	%r12b, %r12b
	jne	.Lhrdbf_1661
	cmpl	%r15d, 12(%rax)
	jne	.Lhrdbf_1661
.Lhrdbf_1662:
	salq	$4, %rdx
	cmpw	$4, hrdbf_open_tmp+76(%rdx)
	jne	.Lhrdbf_1669
.Lhrdbf_1801:
	testb	%sil, %sil
	je	.Lhrdbf_1670
.Lhrdbf_1671:
	leal	-4(%rsi), %edx
	andl	$251, %edx
	jne	.Lhrdbf_1725
	cmpb	$17, %r10b
	jbe	.Lhrdbf_1675
.Lhrdbf_1725:
	movq	%rbx, %rdi
	movl	$.Lhrdbf_C72, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%rcx), %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C73, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	jmp	.Lhrdbf_1630
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1643:
	movl	$.Lhrdbf_C43, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movzwl	hrdbf_open_tmp+32(%rip), %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C44, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzwl	hrdbf_open_tmp+34(%rip), %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C45, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movq	%r12, %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
.Lhrdbf_1630:
	movl	$1, %eax
.Lhrdbf_1628:
	addq	$168, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_1803:
	movl	$.Lhrdbf_C38, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	jmp	.Lhrdbf_1630
.Lhrdbf_1631:
	cmpb	$2, %dl
	ja	.Lhrdbf_1636
.Lhrdbf_1635:
	movzbl	28(%rbp), %eax
	testb	$2, %al
	je	.Lhrdbf_1639
	cmpq	$511, %r8
	jbe	.Lhrdbf_1637
	testq	%r13, %r13
	je	.Lhrdbf_1637
	cmpb	$0, 6(%r13)
	jne	.Lhrdbf_1639
	jmp	.Lhrdbf_1638
.Lhrdbf_1804:
	cmpq	$511, %r8
	jbe	.Lhrdbf_1637
	cmpb	$0, 6(%r13)
	jne	.Lhrdbf_1636
.Lhrdbf_1638:
	cmpb	$0, 7(%r13)
	je	.Lhrdbf_1637
	cmpb	$2, %dl
	ja	.Lhrdbf_1636
	movzbl	28(%rbp), %eax
.Lhrdbf_1639:
	cmpb	$3, %al
	jbe	.Lhrdbf_1636
	movl	$.Lhrdbf_C42, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
.Lhrdbf_1642:
	movl	$3, %eax
	jmp	.Lhrdbf_1628
.Lhrdbf_1658:
	testb	%sil, %sil
	je	.Lhrdbf_1670
	cmpb	$67, %dil
	jne	.Lhrdbf_1674
	testb	%r10b, %r10b
	jne	.Lhrdbf_1811
.Lhrdbf_1675:
	addl	%esi, %r15d
	cmpl	$65535, %r15d
	ja	.Lhrdbf_1812
	addq	$32, %r8
	addq	$32, %rax
	cmpq	%r11, %r8
	jb	.Lhrdbf_1695
	movl	$.Lhrdbf_C82, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	jmp	.Lhrdbf_1630
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1719:
	movl	$.Lhrdbf_C39, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movzbl	0(%rbp), %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dhex
	movl	$.Lhrdbf_C40, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$2, %eax
	jmp	.Lhrdbf_1628
.Lhrdbf_1674:
	cmpb	$78, %dil
	je	.Lhrdbf_1813
	cmpb	$70, %dil
	je	.Lhrdbf_1814
	cmpb	$76, %dil
	je	.Lhrdbf_1815
	cmpb	$68, %dil
	jne	.Lhrdbf_1681
	salq	$4, %rdx
	cmpw	$8, hrdbf_open_tmp+76(%rdx)
	je	.Lhrdbf_1675
	movq	%rbx, %rdi
	movl	$.Lhrdbf_C67, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%rcx), %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C68, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	jmp	.Lhrdbf_1630
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1637:
	movl	$.Lhrdbf_C41, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	jmp	.Lhrdbf_1630
.Lhrdbf_1659:
	testb	%r12b, %r12b
	jne	.Lhrdbf_1661
	cmpl	%r15d, 12(%rax)
	jne	.Lhrdbf_1661
	cmpb	$77, %dil
	je	.Lhrdbf_1816
	cmpb	$73, %dil
	je	.Lhrdbf_1662
	cmpb	$64, %dil
	je	.Lhrdbf_1721
	cmpb	$61, %dil
	jne	.Lhrdbf_1658
.Lhrdbf_1721:
	movl	$.Lhrdbf_C55, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	jmp	.Lhrdbf_1642
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1814:
	cmpb	$17, %r10b
	ja	.Lhrdbf_1723
	cmpb	%sil, %r10b
	jb	.Lhrdbf_1675
.Lhrdbf_1723:
	movq	%rdx, %r11
	movl	$.Lhrdbf_C64, %esi
.Lhrdbf_1802:
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%rcx), %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C61, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movq	%r11, %rax
	movq	%rbx, %rdi
	salq	$4, %rax
	movzbl	hrdbf_open_tmp+76(%rax), %esi
	leaq	hrdbf_open_tmp+64(%rax), %r10
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C62, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzbl	13(%r10), %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C63, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
.Lhrdbf_1651:
	movl	$4, %eax
	jmp	.Lhrdbf_1628
.Lhrdbf_1813:
	cmpb	$17, %r10b
	ja	.Lhrdbf_1722
	cmpb	%sil, %r10b
	jb	.Lhrdbf_1675
.Lhrdbf_1722:
	movq	%rdx, %r11
	movl	$.Lhrdbf_C60, %esi
	jmp	.Lhrdbf_1802
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1816:
	testb	$2, 28(%rbp)
	je	.Lhrdbf_1720
	cmpb	$4, %sil
	jne	.Lhrdbf_1720
.Lhrdbf_1666:
	testq	%r13, %r13
	je	.Lhrdbf_1683
	cmpb	$4, %sil
	setne	%dil
	cmpb	$10, %sil
	setne	%dl
	testb	%dl, %dil
	jne	.Lhrdbf_1724
	testb	%r10b, %r10b
	je	.Lhrdbf_1675
.Lhrdbf_1724:
	movq	%rbx, %rdi
	movl	$.Lhrdbf_C69, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%rcx), %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C70, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	jmp	.Lhrdbf_1630
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1815:
	salq	$4, %rdx
	cmpw	$1, hrdbf_open_tmp+76(%rdx)
	je	.Lhrdbf_1675
	movq	%rbx, %rdi
	movl	$.Lhrdbf_C65, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%rcx), %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C66, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	jmp	.Lhrdbf_1630
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1660:
	cmpb	$0, 23(%rax)
	jne	.Lhrdbf_1663
.Lhrdbf_1661:
	movl	$.Lhrdbf_C52, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	jmp	.Lhrdbf_1642
.Lhrdbf_1663:
	cmpl	12(%rax), %r15d
	jne	.Lhrdbf_1661
	cmpw	$4, 12(%r9)
	je	.Lhrdbf_1801
.Lhrdbf_1669:
	movl	$.Lhrdbf_C54, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	jmp	.Lhrdbf_1642
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1805:
	movl	%r15d, %ecx
	movq	%r8, %rdx
	movzwl	16(%rsp), %r15d
	movl	24(%rsp), %esi
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	movl	28(%rsp), %edi
	movzwl	32(%rsp), %r14d
	movq	40(%rsp), %r12
	movw	%ax, 8(%rsp)
	movq	48(%rsp), %r8
	testw	%ax, %ax
	je	.Lhrdbf_1817
	cmpl	%ecx, %edi
	jne	.Lhrdbf_1818
	movq	%rdx, %rax
	movzbl	0(%rbp), %edx
	addq	$1, %rax
	subl	$48, %edx
	cmpb	$2, %dl
	ja	.Lhrdbf_1699
	movq	%r11, %rdx
	subq	%rax, %rdx
	cmpq	$263, %rdx
	je	.Lhrdbf_1699
	jmp	.Lhrdbf_1819
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1700:
	addq	$1, %rax
	cmpb	$0, -1(%rbp,%rax)
	jne	.Lhrdbf_1820
.Lhrdbf_1699:
	cmpq	%r11, %rax
	jb	.Lhrdbf_1700
	movq	%r12, %rax
	movl	%ecx, %r10d
	xorl	%edx, %edx
	movl	%esi, %edi
	subq	%r11, %rax
	divq	%r10
	cmpq	%rdi, %rax
	jb	.Lhrdbf_1821
	movq	%rdi, %rax
	imulq	%r10, %rax
	addq	%r11, %rax
	cmpq	%rax, %r12
	je	.Lhrdbf_1702
	movq	%r12, %rdx
	subq	%rax, %rdx
	subq	$1, %rdx
	jne	.Lhrdbf_1703
	cmpb	$26, 0(%rbp,%rax)
	je	.Lhrdbf_1702
.Lhrdbf_1703:
	movl	$.Lhrdbf_C91, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	jmp	.Lhrdbf_1630
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1808:
	movq	%rbx, %rdi
	movl	$.Lhrdbf_C46, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	movzwl	hrdbf_open_tmp+36(%rip), %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C49, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	jmp	.Lhrdbf_1630
.Lhrdbf_1806:
	movq	%rbx, %rdi
	movl	$.Lhrdbf_C46, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	movzwl	hrdbf_open_tmp+36(%rip), %eax
	movq	%rbx, %rdi
	leaq	1(%rax), %rsi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C47, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	jmp	.Lhrdbf_1630
.Lhrdbf_1807:
	movl	$.Lhrdbf_C48, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	jmp	.Lhrdbf_1651
.Lhrdbf_1670:
	movq	%rbx, %rdi
	movl	$.Lhrdbf_C56, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	8(%rsp), %rax
	movq	%rbx, %rdi
	salq	$4, %rax
	leaq	hrdbf_open_tmp+64(%rax), %rsi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C57, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	jmp	.Lhrdbf_1630
.Lhrdbf_1811:
	movq	%rbx, %rdi
	movl	$.Lhrdbf_C58, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%rcx), %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C59, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	jmp	.Lhrdbf_1642
.Lhrdbf_1720:
	movl	$.Lhrdbf_C53, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	jmp	.Lhrdbf_1630
.Lhrdbf_1817:
	movl	$.Lhrdbf_C83, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	jmp	.Lhrdbf_1630
.Lhrdbf_1818:
	movq	%rbx, %rdi
	movl	$.Lhrdbf_C84, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	%ecx, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movq	%rbx, %rdi
	movl	$.Lhrdbf_C85, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzwl	hrdbf_open_tmp+34(%rip), %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	jmp	.Lhrdbf_1630
.Lhrdbf_1820:
	movl	$.Lhrdbf_C87, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	jmp	.Lhrdbf_1630
.Lhrdbf_1812:
	movl	$.Lhrdbf_C81, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	jmp	.Lhrdbf_1651
.Lhrdbf_1681:
	cmpb	$77, %dil
	je	.Lhrdbf_1666
	cmpb	$89, %dil
	je	.Lhrdbf_1822
	cmpb	$73, %dil
	je	.Lhrdbf_1671
	cmpb	$66, %dil
	je	.Lhrdbf_1823
	cmpb	$64, %dil
	je	.Lhrdbf_1727
	cmpb	$84, %dil
	je	.Lhrdbf_1727
	cmpb	$61, %dil
	jne	.Lhrdbf_1683
	salq	$4, %rdx
	cmpw	$8, hrdbf_open_tmp+76(%rdx)
	jne	.Lhrdbf_1692
	cmpb	$4, 18(%rax)
	je	.Lhrdbf_1675
.Lhrdbf_1692:
	movl	$.Lhrdbf_C78, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	jmp	.Lhrdbf_1630
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1727:
	cmpb	$8, %sil
	je	.Lhrdbf_1675
	movq	%rbx, %rdi
	movl	$.Lhrdbf_C76, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%rcx), %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C77, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	jmp	.Lhrdbf_1630
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1823:
	cmpb	$8, %sil
	jne	.Lhrdbf_1726
	cmpb	$17, %r10b
	jbe	.Lhrdbf_1675
.Lhrdbf_1726:
	movq	%rbx, %rdi
	movl	$.Lhrdbf_C74, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	leaq	hrdbf_open_tmp+64(%rcx), %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C75, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	jmp	.Lhrdbf_1630
.Lhrdbf_1822:
	cmpb	$2, 56(%rsp)
	jbe	.Lhrdbf_1824
.Lhrdbf_1683:
	movl	$.Lhrdbf_C56, %esi
	movq	%rbx, %rdi
	movq	%rdx, %r11
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	8(%rsp), %rax
	movq	%rbx, %rdi
	salq	$4, %rax
	leaq	hrdbf_open_tmp+64(%rax), %rsi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	$.Lhrdbf_C79, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movq	%r11, %rax
	movb	$0, 81(%rsp)
	salq	$4, %rax
	movzbl	hrdbf_open_tmp+75(%rax), %eax
	leal	-32(%rax), %edx
	cmpb	$94, %dl
	jbe	.Lhrdbf_1693
	movl	$63, %eax
.Lhrdbf_1693:
	leaq	80(%rsp), %rsi
	movq	%rbx, %rdi
	movb	%al, 80(%rsp)
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$.Lhrdbf_C80, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	jmp	.Lhrdbf_1642
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1824:
	salq	$4, %rdx
	cmpw	$1032, hrdbf_open_tmp+76(%rdx)
	je	.Lhrdbf_1675
	movl	$.Lhrdbf_C71, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	jmp	.Lhrdbf_1642
.Lhrdbf_1819:
	movl	$.Lhrdbf_C86, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	jmp	.Lhrdbf_1630
.Lhrdbf_1702:
	testl	%esi, %esi
	movq	%rbp, hrdbf_open_tmp(%rip)
	sete	%al
	xorl	%r9d, %r9d
	movq	%r12, hrdbf_open_tmp+8(%rip)
	movzbl	%al, %edx
	movb	$1, hrdbf_open_tmp+40(%rip)
	movq	$1, hrdbf_open_tmp+24(%rip)
	movb	%al, %dh
	leaq	0(%rbp,%r11), %rax
	movq	%rax, 16(%rsp)
	movzwl	8(%rsp), %eax
	movw	%dx, hrdbf_open_tmp+38(%rip)
	movl	%eax, 24(%rsp)
	testq	%rdi, %rdi
	je	.Lhrdbf_1713
	movq	%rbx, (%rsp)
	movq	%r13, %r11
	movq	%rdi, %r13
	movw	%r14w, 28(%rsp)
	movq	%r10, %r14
	movq	%r12, %r10
	movq	%rbp, 32(%rsp)
	movq	%r9, %rbp
.Lhrdbf_1712:
	movq	16(%rsp), %rax
	addq	$1, %rbp
	movzbl	(%rax), %r12d
	cmpb	$32, %r12b
	je	.Lhrdbf_1706
	cmpb	$42, %r12b
	jne	.Lhrdbf_1825
.Lhrdbf_1706:
	movq	%rbp, hrdbf_open_tmp+24(%rip)
	movl	$1, %ebx
	movl	%esi, %eax
	movw	%dx, 40(%rsp)
	movl	%ebx, %esi
	movl	%eax, %ebx
.Lhrdbf_1711:
	leaq	80(%rsp), %rdx
	movl	$hrdbf_open_tmp, %edi
	movq	%r8, 72(%rsp)
	movq	%r11, 64(%rsp)
	movq	%r10, 56(%rsp)
	movl	%esi, 48(%rsp)
	call .Lhrdbf_entry_hrdbf_get
	movl	48(%rsp), %esi
	movq	56(%rsp), %r10
	testl	%eax, %eax
	movq	64(%rsp), %r11
	movq	72(%rsp), %r8
	jne	.Lhrdbf_1826
	addl	$1, %esi
	cmpl	%esi, 24(%rsp)
	jnb	.Lhrdbf_1711
	addq	%r14, 16(%rsp)
	movzwl	40(%rsp), %edx
	movl	%ebx, %esi
	cmpq	%rbp, %r13
	jne	.Lhrdbf_1712
	movzwl	28(%rsp), %r14d
	movq	(%rsp), %rbx
	movq	%r10, %r12
	movq	%r11, %r13
	movq	32(%rsp), %rbp
.Lhrdbf_1713:
	movzwl	8(%rsp), %eax
	movw	%r14w, 32(%rbx)
	xorl	%ecx, %ecx
	movq	$1, hrdbf_open_tmp+24(%rip)
	movw	%r15w, 34(%rbx)
	movq	%rbp, (%rbx)
	movq	%r12, 8(%rbx)
	movq	$1, 24(%rbx)
	movw	%dx, 38(%rbx)
	movq	%r13, 48(%rbx)
	movq	%r8, 56(%rbx)
	movw	%ax, 36(%rbx)
	movl	$75, %eax
	movl	%esi, 16(%rbx)
	movzwl	hrdbf_open_tmp+36(%rip), %esi
.Lhrdbf_1705:
	cmpl	%esi, %ecx
	jnb	.Lhrdbf_1827
	leaq	-11(%rax), %rdx
.Lhrdbf_1714:
	movzbl	hrdbf_open_tmp(%rdx), %edi
	movb	%dil, (%rbx,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.Lhrdbf_1714
	movzwl	hrdbf_open_tmp(%rax), %edx
	addl	$1, %ecx
	movw	%dx, (%rbx,%rax)
	movzbl	hrdbf_open_tmp+2(%rax), %edx
	movb	%dl, 2(%rbx,%rax)
	movzwl	hrdbf_open_tmp+3(%rax), %edx
	movw	%dx, 3(%rbx,%rax)
	addq	$16, %rax
	jmp	.Lhrdbf_1705
.Lhrdbf_1826:
	movq	(%rsp), %rbx
	movl	%esi, 16(%rsp)
	movl	$.Lhrdbf_C92, %esi
	movl	%r12d, %r11d
	movl	%eax, 8(%rsp)
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	%rbp, %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C95, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	16(%rsp), %ecx
	movq	%rbx, %rdi
	leal	3(%rcx), %esi
	leal	-1(%rcx), %ebp
	salq	$4, %rsi
	addq	$hrdbf_open_tmp, %rsi
	call .Lhrdbf_entry_hrdbf_local_dname
	movl	8(%rsp), %eax
	movl	$.Lhrdbf_C37, %esi
	cmpl	$4, %eax
	jne	.Lhrdbf_1708
	movl	$.Lhrdbf_C36, %esi
.Lhrdbf_1708:
	movq	%rbx, %rdi
	movl	%eax, (%rsp)
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	%ebp, %edx
	movl	(%rsp), %eax
	salq	$4, %rdx
	cmpb	$76, hrdbf_open_tmp+75(%rdx)
	je	.Lhrdbf_1828
.Lhrdbf_1709:
	cmpb	$42, %r11b
	jne	.Lhrdbf_1628
	movl	$.Lhrdbf_C97, %esi
	movq	%rbx, %rdi
	movl	%eax, (%rsp)
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	(%rsp), %eax
	jmp	.Lhrdbf_1628
.Lhrdbf_1821:
	movq	%rbx, %rdi
	movl	$.Lhrdbf_C88, %esi
	call .Lhrdbf_entry_hrdbf_local_dset
	movl	hrdbf_open_tmp+16(%rip), %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movq	%rbx, %rdi
	movl	$.Lhrdbf_C89, %esi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzwl	hrdbf_open_tmp+32(%rip), %edx
	movq	%r12, %rax
	movq	%rbx, %rdi
	movzwl	hrdbf_open_tmp+34(%rip), %ecx
	subq	%rdx, %rax
	xorl	%edx, %edx
	divq	%rcx
	movq	%rax, %rsi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C90, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	jmp	.Lhrdbf_1630
.Lhrdbf_1827:
	movb	$1, 40(%rbx)
	xorl	%eax, %eax
	jmp	.Lhrdbf_1628
.Lhrdbf_1825:
	movq	(%rsp), %rbx
	movl	$.Lhrdbf_C92, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dset
	movq	%rbp, %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_ddec
	movl	$.Lhrdbf_C93, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movzbl	%r12b, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dhex
	movl	$.Lhrdbf_C94, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	$5, %eax
	jmp	.Lhrdbf_1628
.Lhrdbf_1828:
	movl	$.Lhrdbf_C96, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_dcat
	movl	(%rsp), %eax
	jmp	.Lhrdbf_1709
	.size	hrdbf_open_memo, .-hrdbf_open_memo
	.p2align 4
	.globl	hrdbf_open
	.type	hrdbf_open, @function
hrdbf_open:
.Lhrdbf_entry_hrdbf_open:
	xorl	%r8d, %r8d
	xorl	%ecx, %ecx
	jmp .Lhrdbf_entry_hrdbf_open_memo
	.size	hrdbf_open, .-hrdbf_open
	.p2align 4
	.type	hrdbf_file_refresh_locked, @function
hrdbf_file_refresh_locked:
.Lhrdbf_entry_hrdbf_file_refresh_locked:
	pushq	%r15
	movl	$33, %esi
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movq	%rdi, %rbp
	pushq	%rbx
	subq	$24, %rsp
	movq	24(%rdi), %r14
	movzwl	38(%rdi), %r13d
	movq	34032(%rdi), %rdi
	movq	%rsp, %rdx
	movq	$0, (%rsp)
	movq	$0, 8(%rsp)
	call .Lhrdbf_entry_hrdbf_refresh_bytes.constprop.0
	testq	%rax, %rax
	je	.Lhrdbf_1832
	movq	32960(%rbp), %rdx
	movzbl	(%rax), %esi
	movq	%rax, %rbx
	movq	(%rsp), %r12
	cmpb	(%rdx), %sil
	jne	.Lhrdbf_1836
	movzbl	28(%rax), %edi
	cmpb	28(%rdx), %dil
	jne	.Lhrdbf_1836
	leal	-48(%rsi), %r8d
	movzbl	%dil, %ecx
	cmpb	$3, %r8b
	sbbl	%eax, %eax
	andl	$-2, %eax
	subl	$2, %eax
	testl	%eax, %ecx
	jne	.Lhrdbf_1836
	movzwl	32(%rbp), %ecx
	cmpq	%rcx, %r12
	jb	.Lhrdbf_1836
	movl	$8, %eax
.Lhrdbf_1839:
	movzbl	(%rdx,%rax), %r11d
	cmpb	%r11b, (%rbx,%rax)
	jne	.Lhrdbf_1836
	addq	$1, %rax
	cmpq	$12, %rax
	jne	.Lhrdbf_1839
	cmpq	$32, %rcx
	jbe	.Lhrdbf_1840
	movl	$32, %eax
	jmp	.Lhrdbf_1843
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1841:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbf_1840
.Lhrdbf_1843:
	movzbl	(%rdx,%rax), %r10d
	cmpb	%r10b, (%rbx,%rax)
	je	.Lhrdbf_1841
	.p2align 4
	.p2align 3
.Lhrdbf_1836:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%rbx, %rdi
	movq	%r12, %rsi
	syscall
.Lhrdbf_1832:
	movl	$7, %r8d
.Lhrdbf_1830:
	addq	$24, %rsp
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
.Lhrdbf_1840:
	movl	16(%rbp), %eax
	cmpl	%eax, 4(%rbx)
	jb	.Lhrdbf_1836
	cmpb	$-125, %sil
	je	.Lhrdbf_1845
	cmpb	$-11, %sil
	je	.Lhrdbf_1845
	cmpb	$2, %r8b
	ja	.Lhrdbf_1857
	andl	$2, %edi
	jne	.Lhrdbf_1845
.Lhrdbf_1857:
	xorl	%r8d, %r8d
	xorl	%r15d, %r15d
.Lhrdbf_1846:
	movq	%rbx, %rsi
	movq	%rbp, %rdi
	movq	%r15, %rcx
	movq	%r12, %rdx
	call .Lhrdbf_entry_hrdbf_open_memo
	movq	32968(%rbp), %rsi
	movq	32960(%rbp), %rdi
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.Lhrdbf_1864
	movl	$11, %r9d
	xorl	%edx, %edx
	movq	%r9, %rax
	syscall
	movq	(%rsp), %rax
	movq	32976(%rbp), %rdi
	movq	%rbx, 32960(%rbp)
	movq	%rax, 32968(%rbp)
	testq	%rdi, %rdi
	je	.Lhrdbf_1851
	movq	32984(%rbp), %rsi
	movq	%r9, %rax
	syscall
.Lhrdbf_1851:
	movq	8(%rsp), %rax
	movl	16(%rbp), %esi
	movq	%r15, 32976(%rbp)
	movq	%rax, 32984(%rbp)
	movl	%r13d, %eax
	movq	%rsi, %rdx
	movzbl	%ah, %ecx
	testb	%ah, %ah
	jne	.Lhrdbf_1852
	cmpq	%r14, %rsi
	jnb	.Lhrdbf_1853
.Lhrdbf_1852:
	leaq	1(%rsi), %r14
	movl	$1, %ecx
.Lhrdbf_1853:
	testb	%r13b, %r13b
	movq	%r14, 24(%rbp)
	setne	%al
	testl	%edx, %edx
	movb	%cl, 39(%rbp)
	sete	%dl
	orl	%edx, %eax
	movb	%al, 38(%rbp)
	jmp	.Lhrdbf_1830
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1845:
	cmpb	$0, 34056(%rbp)
	je	.Lhrdbf_1836
	movq	34048(%rbp), %rdi
	leaq	8(%rsp), %rdx
	movl	$512, %esi
	call .Lhrdbf_entry_hrdbf_refresh_bytes.constprop.0
	movq	%rax, %r15
	testq	%rax, %rax
	je	.Lhrdbf_1848
	movq	8(%rsp), %r8
	jmp	.Lhrdbf_1846
.Lhrdbf_1864:
	movq	32984(%rbp), %r8
	movq	32976(%rbp), %rcx
	movq	%rsi, %rdx
	movq	%rdi, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_open_memo
	movl	$11, %r8d
	xorl	%edx, %edx
	movq	%rbx, %rdi
	movq	%r14, 24(%rbp)
	movq	%r8, %rax
	movq	%r12, %rsi
	movw	%r13w, 38(%rbp)
	syscall
	testq	%r15, %r15
	je	.Lhrdbf_1832
	movq	8(%rsp), %rsi
	movq	%r8, %rax
	movq	%r15, %rdi
	syscall
	jmp	.Lhrdbf_1832
.Lhrdbf_1848:
	movl	$11, %eax
	movq	%rbx, %rdi
	movq	%r12, %rsi
	movq	%r15, %rdx
	syscall
	jmp	.Lhrdbf_1832
	.size	hrdbf_file_refresh_locked, .-hrdbf_file_refresh_locked
	.p2align 4
	.globl	hrv_date
	.type	hrv_date, @function
hrv_date:
.Lhrdbf_entry_hrv_date:
	movl	%edi, %edi
	movl	$11, %eax
	movq	%rdi, %rdx
	ret
	.size	hrv_date, .-hrv_date
	.p2align 4
	.globl	hrv_number
	.type	hrv_number, @function
hrv_number:
.Lhrdbf_entry_hrv_number:
	movl	%edx, %edx
	movl	%esi, %esi
	salq	$8, %rdx
	salq	$16, %rsi
	orq	%rsi, %rdx
	orq	$12, %rdx
	movq	%rdx, %rax
	movq	%rdi, %rdx
	ret
	.size	hrv_number, .-hrv_number
	.p2align 4
	.globl	hrv_validate
	.type	hrv_validate, @function
hrv_validate:
.Lhrdbf_entry_hrv_validate:
	movzbl	%dil, %edx
	cmpb	$12, %dil
	jbe	.Lhrdbf_1885
	movl	$4, %eax
	cmpl	$17, %edx
	jne	.Lhrdbf_1867
.Lhrdbf_1885:
	cmpl	$12, %edx
	je	.Lhrdbf_1892
	cmpl	$5, %edx
	je	.Lhrdbf_1871
	shrq	$8, %rdi
	movl	$4, %eax
	jne	.Lhrdbf_1893
	xorl	%eax, %eax
	cmpl	$11, %edx
	jne	.Lhrdbf_1867
	movl	$4, %eax
	cmpq	$99991231, %rsi
	ja	.Lhrdbf_1867
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_1867
	movabs	$3777893186295716171, %rax
	mulq	%rsi
	movl	$4, %eax
	movq	%rdx, %rcx
	shrq	$11, %rcx
	leal	-1(%rcx), %edx
	cmpl	$9998, %edx
	ja	.Lhrdbf_1867
	movabs	$2951479051793528259, %rdi
	movq	%rsi, %rax
	shrq	$2, %rax
	mulq	%rdi
	movq	%rdx, %r8
	shrq	$4, %rdx
	movq	%rdx, %rax
	shrq	$2, %r8
	mulq	%rdi
	movq	%rdx, %rdi
	andq	$-4, %rdx
	shrq	$2, %rdi
	leaq	(%rdx,%rdi), %rax
	movq	%r8, %rdi
	leaq	(%rax,%rax,4), %rax
	salq	$2, %rax
	subq	%rax, %rdi
	leaq	(%r8,%r8,4), %rax
	leaq	(%rax,%rax,4), %rax
	leal	-1(%rdi), %edx
	salq	$2, %rax
	subq	%rax, %rsi
	je	.Lhrdbf_1884
	cmpl	$11, %edx
	ja	.Lhrdbf_1884
	movl	hrdbf_local_days.1(,%rdx,4), %eax
	cmpq	$2, %rdi
	je	.Lhrdbf_1894
.Lhrdbf_1873:
	cmpl	%esi, %eax
	setb	%al
	movzbl	%al, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1892:
	movq	%rdi, %rcx
	movl	$4, %eax
	shrq	$32, %rcx
	jne	.Lhrdbf_1867
	movq	%rdi, %rdx
	shrq	$16, %rdx
	jne	.Lhrdbf_1895
.Lhrdbf_1867:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1871:
	movabs	$-9223372036854775803, %rax
	cmpq	%rax, %rdi
	setne	%al
	shrq	$63, %rdi
	andl	%edi, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1895:
	testb	$-1, %dh
	jne	.Lhrdbf_1867
	movl	%edi, %eax
	movzbl	%ah, %edi
	cmpl	%edx, %edi
	setnb	%al
	cmpl	$17, %edi
	seta	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	sall	$2, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1893:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1884:
	movl	$4, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1894:
	testb	$3, %cl
	jne	.Lhrdbf_1873
	imull	$-1030792151, %ecx, %ecx
	movl	%ecx, %edx
	rorl	$2, %edx
	cmpl	$42949672, %edx
	jbe	.Lhrdbf_1874
	addl	$1, %eax
	jmp	.Lhrdbf_1873
.Lhrdbf_1874:
	rorl	$4, %ecx
	xorl	%edx, %edx
	cmpl	$10737418, %ecx
	setbe	%dl
	addl	%edx, %eax
	jmp	.Lhrdbf_1873
	.size	hrv_validate, .-hrv_validate
	.p2align 4
	.globl	hrv_valtype
	.type	hrv_valtype, @function
hrv_valtype:
.Lhrdbf_entry_hrv_valtype:
	movzbl	%dil, %eax
	movl	$63, %edx
	cmpb	$17, %dil
	ja	.Lhrdbf_1896
	movzbl	hrdbf_local_CSWTCH.2021(%rax), %edx
.Lhrdbf_1896:
	movl	%edx, %eax
	ret
	.size	hrv_valtype, .-hrv_valtype
	.p2align 4
	.globl	hrv_i64
	.type	hrv_i64, @function
hrv_i64:
.Lhrdbf_entry_hrv_i64:
	pushq	%rbx
	movq	%rdi, %r9
	movq	%rsi, %r10
	movq	%rdx, %r11
	movzbl	%dil, %ebx
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1904
	cmpl	$12, %ebx
	je	.Lhrdbf_1911
	testl	%ebx, %ebx
	je	.Lhrdbf_1902
	cmpl	$9, %ebx
	je	.Lhrdbf_1902
	movl	$1, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1911:
	testl	$65280, %r9d
	jne	.Lhrdbf_1912
.Lhrdbf_1902:
	movq	%r10, (%r11)
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1904:
	movl	$4, %eax
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1912:
	movl	$2, %eax
	popq	%rbx
	ret
	.size	hrv_i64, .-hrv_i64
	.p2align 4
	.globl	hrv_equal
	.type	hrv_equal, @function
hrv_equal:
.Lhrdbf_entry_hrv_equal:
	pushq	%r14
	movq	%rdi, %r9
	movq	%rsi, %r11
	movl	$4, %r10d
	pushq	%r13
	pushq	%r12
	movq	%r8, %r12
	pushq	%rbp
	movq	%rcx, %rbp
	pushq	%rbx
	movq	%rdx, %rbx
	subq	$32, %rsp
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1913
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1932
	movzbl	%r9b, %r14d
	movzbl	%bl, %r13d
	cmpb	$11, %r9b
	jne	.Lhrdbf_1915
	cmpl	$11, %r13d
	jne	.Lhrdbf_1915
.Lhrdbf_1928:
	xorl	%eax, %eax
	cmpq	%r11, %rbp
	sete	%al
	movl	%eax, (%r12)
.Lhrdbf_1913:
	addq	$32, %rsp
	movl	%r10d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1915:
	cmpl	$1, %r14d
	je	.Lhrdbf_1933
	cmpl	$1, %r13d
	je	.Lhrdbf_1933
	cmpl	$3, %r14d
	jne	.Lhrdbf_1919
	cmpl	$3, %r13d
	jne	.Lhrdbf_1919
	testq	%r11, %r11
	sete	%al
	testq	%rbp, %rbp
	setne	%dl
	xorl	%edx, %eax
	movzbl	%al, %eax
	movl	%eax, (%r12)
	addq	$32, %rsp
	movl	%r10d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1919:
	movq	%r9, %rdi
	movq	%r11, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1921
	cmpl	$12, %r14d
	je	.Lhrdbf_1953
	testl	%r14d, %r14d
	je	.Lhrdbf_1924
	cmpl	$9, %r14d
	je	.Lhrdbf_1924
.Lhrdbf_1921:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r11, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	je	.Lhrdbf_1954
.Lhrdbf_1930:
	movl	$1, %r10d
	jmp	.Lhrdbf_1913
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1953:
	testl	$65280, %r9d
	jne	.Lhrdbf_1921
.Lhrdbf_1924:
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1921
	cmpl	$12, %r13d
	je	.Lhrdbf_1955
	testl	%r13d, %r13d
	je	.Lhrdbf_1928
	cmpl	$9, %r13d
	jne	.Lhrdbf_1921
	jmp	.Lhrdbf_1928
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1932:
	addq	$32, %rsp
	movl	$4, %r10d
	popq	%rbx
	movl	%r10d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1933:
	xorl	%eax, %eax
	cmpl	%r14d, %r13d
	sete	%al
	movl	%eax, (%r12)
	addq	$32, %rsp
	movl	%r10d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1955:
	testb	$-1, %bh
	je	.Lhrdbf_1928
	jmp	.Lhrdbf_1921
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1954:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbf_1930
	xorl	%edx, %edx
	movsd	16(%rsp), %xmm0
	ucomisd	24(%rsp), %xmm0
	setnp	%dl
	cmove	%edx, %eax
	movl	%eax, (%r12)
	jmp	.Lhrdbf_1913
	.size	hrv_equal, .-hrv_equal
	.p2align 4
	.globl	hrv_compare
	.type	hrv_compare, @function
hrv_compare:
.Lhrdbf_entry_hrv_compare:
	pushq	%r13
	movq	%rdi, %r9
	movq	%rsi, %r11
	movl	$4, %r10d
	pushq	%r12
	movq	%r8, %r12
	pushq	%rbp
	movq	%rcx, %rbp
	pushq	%rbx
	movq	%rdx, %rbx
	subq	$40, %rsp
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1956
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_1970
	movq	%r9, %rdi
	movq	%r11, %rsi
	movzbl	%r9b, %r13d
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1958
	cmpl	$12, %r13d
	je	.Lhrdbf_1980
	testl	%r13d, %r13d
	je	.Lhrdbf_1960
	cmpl	$9, %r13d
	je	.Lhrdbf_1960
.Lhrdbf_1958:
	leaq	8(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%r9, %rdi
	movq	%r11, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	je	.Lhrdbf_1981
.Lhrdbf_1966:
	movl	$1, %r10d
.Lhrdbf_1956:
	addq	$40, %rsp
	movl	%r10d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1980:
	testl	$65280, %r9d
	jne	.Lhrdbf_1958
.Lhrdbf_1960:
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1958
	movzbl	%bl, %eax
	cmpb	$12, %bl
	je	.Lhrdbf_1982
	testl	%eax, %eax
	je	.Lhrdbf_1963
	cmpl	$9, %eax
	jne	.Lhrdbf_1958
	jmp	.Lhrdbf_1963
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1970:
	addq	$40, %rsp
	movl	$4, %r10d
	popq	%rbx
	movl	%r10d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1982:
	testb	$-1, %bh
	jne	.Lhrdbf_1958
.Lhrdbf_1963:
	xorl	%eax, %eax
	cmpq	%rbp, %r11
	movq	$-1, %rdx
	setg	%al
	cmovl	%rdx, %rax
	movq	%rax, (%r12)
	addq	$40, %rsp
	movl	%r10d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1981:
	leaq	12(%rsp), %rcx
	leaq	24(%rsp), %rdx
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbf_1966
	movsd	16(%rsp), %xmm1
	movsd	24(%rsp), %xmm0
	movq	$-1, %rax
	comisd	%xmm1, %xmm0
	ja	.Lhrdbf_1967
	xorl	%eax, %eax
	comisd	%xmm0, %xmm1
	seta	%al
.Lhrdbf_1967:
	movq	%rax, (%r12)
	jmp	.Lhrdbf_1956
	.size	hrv_compare, .-hrv_compare
	.p2align 4
	.globl	hrv_empty
	.type	hrv_empty, @function
hrv_empty:
.Lhrdbf_entry_hrv_empty:
	movq	%rdi, %r9
	movq	%rsi, %r10
	movq	%rdx, %r11
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_1987
	movzbl	%r9b, %ecx
	cmpb	$17, %r9b
	ja	.Lhrdbf_1989
	movl	$1, %edx
	salq	%cl, %rdx
	testl	$137737, %edx
	jne	.Lhrdbf_1985
	cmpl	$1, %ecx
	jne	.Lhrdbf_1989
	movl	$1, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1985:
	xorl	%edx, %edx
	testq	%r10, %r10
	sete	%dl
	movl	%edx, (%r11)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1989:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1987:
	movl	$4, %eax
	ret
	.size	hrv_empty, .-hrv_empty
	.p2align 4
	.globl	hrv_render
	.type	hrv_render, @function
hrv_render:
.Lhrdbf_entry_hrv_render:
	pushq	%r14
	movq	%rsi, %r10
	movq	%rdx, %r9
	movq	%rcx, %r11
	pushq	%r13
	pushq	%r12
	movzbl	%dil, %r12d
	pushq	%rbp
	movq	%r8, %rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$32, %rsp
	call .Lhrdbf_entry_hrv_validate
	movl	$4, %r8d
	testl	%eax, %eax
	jne	.Lhrdbf_1990
	movl	%eax, %r8d
	movq	%r10, %rcx
	cmpl	$11, %r12d
	je	.Lhrdbf_2048
	cmpl	$12, %r12d
	jne	.Lhrdbf_2017
	movl	%ebx, %r14d
	movl	$1, %esi
	movzbl	%bh, %ebx
	movabs	$-3689348814741910323, %r12
	shrl	$16, %r14d
	negq	%rcx
	leaq	-1(%rsp), %r13
	cmovs	%r10, %rcx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_1998:
	movq	%rcx, %rax
	movq	%rcx, %rdi
	mulq	%r12
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %rdi
	movq	%rcx, %rax
	movq	%rdx, %rcx
	movq	%rsi, %rdx
	addl	$48, %edi
	movb	%dil, 0(%r13,%rsi)
	addq	$1, %rsi
	cmpq	$9, %rax
	ja	.Lhrdbf_1998
	movl	%edx, %r12d
	cmpl	%edx, %ebx
	jb	.Lhrdbf_2049
	movl	$1, %ecx
.Lhrdbf_1999:
	leal	1(%rcx,%rbx), %eax
.Lhrdbf_2000:
	movq	%r10, %rdx
	shrq	$63, %rdx
	addl	%edx, %eax
	movl	%r14d, %edx
	cmpq	%rdx, %r11
	jb	.Lhrdbf_2001
	movq	%rdx, 0(%rbp)
	cmpl	%eax, %r14d
	jb	.Lhrdbf_2050
	subl	%eax, %r14d
	movq	%r9, %rax
	movl	%r14d, %edx
	addq	%r9, %rdx
	testl	%r14d, %r14d
	je	.Lhrdbf_2009
	movq	%rdx, %rsi
	subq	%r9, %rsi
	andl	$1, %esi
	je	.Lhrdbf_2008
	leaq	1(%r9), %rax
	movb	$32, (%r9)
	cmpq	%rax, %rdx
	je	.Lhrdbf_2009
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_2008:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rax, %rdx
	jne	.Lhrdbf_2008
.Lhrdbf_2009:
	testq	%r10, %r10
	jns	.Lhrdbf_2007
	movl	%r14d, %eax
	addl	$1, %r14d
	movb	$45, (%r9,%rax)
.Lhrdbf_2007:
	leal	-1(%rbx), %esi
	leal	(%rcx,%rsi), %eax
	leal	(%r14,%rax), %r10d
	jmp	.Lhrdbf_2011
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2021:
	movl	%edx, %eax
.Lhrdbf_2011:
	movl	%r10d, %edx
	movl	$48, %edi
	subl	%eax, %edx
	cmpl	%r12d, %eax
	jnb	.Lhrdbf_2010
	movl	%eax, %edi
	movzbl	(%rsp,%rdi), %edi
.Lhrdbf_2010:
	movb	%dil, (%r9,%rdx)
	leal	-1(%rax), %edx
	cmpl	%eax, %ebx
	jne	.Lhrdbf_2021
	testl	%ebx, %ebx
	je	.Lhrdbf_1990
	leal	(%r14,%rcx), %eax
	movb	$46, (%r9,%rax)
	leal	(%rbx,%rax), %edx
.Lhrdbf_2014:
	movl	%edx, %eax
	subl	%esi, %eax
	cmpl	%r12d, %esi
	jb	.Lhrdbf_2012
.Lhrdbf_2051:
	movb	$48, (%r9,%rax)
	subl	$1, %esi
	movl	%edx, %eax
	subl	%esi, %eax
	cmpl	%r12d, %esi
	jnb	.Lhrdbf_2051
.Lhrdbf_2012:
	movl	%esi, %ecx
	movzbl	(%rsp,%rcx), %ecx
	movb	%cl, (%r9,%rax)
	subl	$1, %esi
	jnb	.Lhrdbf_2014
.Lhrdbf_1990:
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
.Lhrdbf_2017:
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
.Lhrdbf_2048:
	cmpq	$7, %r11
	jbe	.Lhrdbf_2001
	movq	$8, 0(%rbp)
	testq	%r10, %r10
	jne	.Lhrdbf_1994
	movl	$36, %edx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_1996:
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
	jne	.Lhrdbf_1996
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
.Lhrdbf_2049:
	movl	%edx, %ecx
	subl	%ebx, %ecx
	testl	%ebx, %ebx
	jne	.Lhrdbf_1999
	movl	%ecx, %eax
	jmp	.Lhrdbf_2000
	.p2align 4,,10
	.p2align 3
.Lhrdbf_1994:
	movabs	$3777893186295716171, %rax
	movb	$47, 2(%r9)
	movabs	$2951479051793528259, %rdi
	mulq	%r10
	movq	%r10, %rax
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
	subq	%rax, %r10
	movl	%edx, %eax
	imulq	%rsi, %rax
	shrq	$35, %rax
	leal	48(%rax), %edi
	leal	(%rax,%rax,4), %eax
	addl	%eax, %eax
	movb	%dil, (%r9)
	subl	%eax, %edx
	movl	%r10d, %eax
	imulq	%rsi, %rax
	addl	$48, %edx
	movb	%dl, 1(%r9)
	shrq	$35, %rax
	leal	48(%rax), %edx
	leal	(%rax,%rax,4), %eax
	addl	%eax, %eax
	movb	%dl, 3(%r9)
	subl	%eax, %r10d
	movl	%ecx, %eax
	imulq	%rsi, %rax
	addl	$48, %r10d
	movb	%r10b, 4(%r9)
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
	movl	%r8d, %eax
	addl	$48, %ecx
	movb	%dl, 6(%r9)
	movb	%cl, 7(%r9)
	addq	$32, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2001:
	addq	$32, %rsp
	movl	$3, %r8d
	popq	%rbx
	movl	%r8d, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2050:
	testl	%r14d, %r14d
	je	.Lhrdbf_1990
	leaq	(%r9,%rdx), %rax
	andl	$1, %edx
	je	.Lhrdbf_2004
	movb	$42, (%r9)
	addq	$1, %r9
	cmpq	%r9, %rax
	je	.Lhrdbf_1990
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2004:
	movb	$42, (%r9)
	addq	$2, %r9
	movb	$42, -1(%r9)
	cmpq	%r9, %rax
	jne	.Lhrdbf_2004
	jmp	.Lhrdbf_1990
	.size	hrv_render, .-hrv_render
	.p2align 4
	.globl	hrv_arith
	.type	hrv_arith, @function
hrv_arith:
.Lhrdbf_entry_hrv_arith:
	pushq	%r15
	movq	%rsi, %r10
	movq	%rdx, %r11
	pushq	%r14
	pushq	%r13
	movq	%r9, %r13
	movl	$4, %r9d
	pushq	%r12
	movq	%r8, %r12
	pushq	%rbp
	movq	%rcx, %rbp
	pushq	%rbx
	movl	%edi, %ebx
	movq	%rsi, %rdi
	movq	%rdx, %rsi
	subq	$56, %rsp
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_2052
	movq	%rbp, %rdi
	movq	%r12, %rsi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_2052
	leal	-43(%rbx), %r14d
	andl	$-3, %r14d
	je	.Lhrdbf_2098
	cmpl	$42, %ebx
	je	.Lhrdbf_2098
	leal	-37(%rbx), %ecx
	movl	$1, %r9d
	cmpl	$57, %ecx
	ja	.Lhrdbf_2052
	movl	$1, %eax
	salq	%cl, %rax
	movq	%rax, %r15
	andl	$1376, %r15d
	jne	.Lhrdbf_2066
	movabs	$144115188075855873, %rdx
	testq	%rdx, %rax
	je	.Lhrdbf_2052
	movq	%rsp, %rcx
	leaq	8(%rsp), %rdx
	movq	%r10, %rdi
	movq	%r11, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbf_2078
	leaq	4(%rsp), %rcx
	leaq	16(%rsp), %rdx
	movq	%rbp, %rdi
	movq	%r12, %rsi
	call .Lhrdbf_entry_hrv_to_double
	movl	%eax, %r9d
	testl	%eax, %eax
	jne	.Lhrdbf_2078
	movsd	16(%rsp), %xmm0
	cmpl	$37, %ebx
	je	.Lhrdbf_2113
	movsd	8(%rsp), %xmm1
	movq	%xmm0, %rcx
	movabs	$9223372036854775807, %rsi
	movabs	$9223372036854775807, %rax
	andq	%rcx, %rax
	movq	%xmm1, %rdx
	andq	%rdx, %rsi
	testq	%rdx, %rdx
	js	.Lhrdbf_2114
	testq	%rsi, %rsi
	jne	.Lhrdbf_2089
.Lhrdbf_2084:
	testq	%rax, %rax
	je	.Lhrdbf_2096
	movabs	$9218868437227405312, %rax
	testq	%rcx, %rcx
	cmovs	%rax, %r15
.Lhrdbf_2082:
	movq	$517, 0(%r13)
	movq	%r15, 8(%r13)
.Lhrdbf_2052:
	addq	$56, %rsp
	movl	%r9d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2098:
	movq	%r10, %rdi
	movq	%r11, %rsi
	movzbl	%r10b, %r9d
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_2066
	cmpl	$12, %r9d
	je	.Lhrdbf_2115
	testl	%r9d, %r9d
	je	.Lhrdbf_2058
	cmpl	$9, %r9d
	jne	.Lhrdbf_2066
.Lhrdbf_2058:
	movq	%rbp, %rdi
	movq	%r12, %rsi
	call .Lhrdbf_entry_hrv_validate
	movl	%eax, %r9d
	testl	%eax, %eax
	jne	.Lhrdbf_2066
	movzbl	%bpl, %eax
	cmpb	$12, %bpl
	je	.Lhrdbf_2116
	testl	%eax, %eax
	je	.Lhrdbf_2061
	cmpl	$9, %eax
	je	.Lhrdbf_2061
	.p2align 4
	.p2align 3
.Lhrdbf_2066:
	leaq	16(%rsp), %rcx
	leaq	32(%rsp), %rdx
	movq	%r10, %rdi
	movq	%r11, %rsi
	call .Lhrdbf_entry_hrv_to_double
	testl	%eax, %eax
	jne	.Lhrdbf_2078
	leaq	24(%rsp), %rcx
	leaq	40(%rsp), %rdx
	movq	%rbp, %rdi
	movq	%r12, %rsi
	call .Lhrdbf_entry_hrv_to_double
	movl	%eax, %r9d
	testl	%eax, %eax
	jne	.Lhrdbf_2078
	movsd	40(%rsp), %xmm1
	cmpl	$43, %ebx
	je	.Lhrdbf_2117
	testl	%r14d, %r14d
	je	.Lhrdbf_2118
	cmpl	$42, %ebx
	je	.Lhrdbf_2119
	pxor	%xmm0, %xmm0
	ucomisd	%xmm0, %xmm1
	jp	.Lhrdbf_2099
	je	.Lhrdbf_2094
.Lhrdbf_2099:
	movsd	32(%rsp), %xmm0
	movl	$517, %eax
	divsd	%xmm1, %xmm0
.Lhrdbf_2072:
	movq	%rax, 0(%r13)
	movsd	%xmm0, 8(%r13)
	jmp	.Lhrdbf_2052
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2115:
	testl	$65280, %r10d
	je	.Lhrdbf_2058
	jmp	.Lhrdbf_2066
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2116:
	testl	$65280, %ebp
	jne	.Lhrdbf_2066
.Lhrdbf_2061:
	movq	$0, 0(%r13)
	cmpl	$43, %ebx
	je	.Lhrdbf_2120
	testl	%r14d, %r14d
	je	.Lhrdbf_2121
	imulq	%r11, %r12
	movq	%r12, 8(%r13)
	jmp	.Lhrdbf_2052
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2078:
	movl	$1, %r9d
	jmp	.Lhrdbf_2052
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2113:
	pxor	%xmm1, %xmm1
	ucomisd	%xmm1, %xmm0
	jp	.Lhrdbf_2080
	jne	.Lhrdbf_2080
	pxor	%xmm0, %xmm0
	movups	%xmm0, 0(%r13)
	jmp	.Lhrdbf_2052
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2120:
	addq	%r11, %r12
	movq	%r12, 8(%r13)
	jmp	.Lhrdbf_2052
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2117:
	addsd	32(%rsp), %xmm1
	movapd	%xmm1, %xmm0
.Lhrdbf_2111:
	movl	24(%rsp), %eax
	movl	16(%rsp), %edx
	cmpl	%edx, %eax
	cmovb	%rdx, %rax
	salq	$8, %rax
	orq	$5, %rax
	jmp	.Lhrdbf_2072
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2080:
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
	movq	40(%rsp), %r15
	jmp	.Lhrdbf_2082
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2094:
	movl	$5, %r9d
	jmp	.Lhrdbf_2052
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2114:
	testq	%rsi, %rsi
	je	.Lhrdbf_2084
	movabs	$4841369599423283199, %rdx
	movq	%rax, %xmm1
	cmpq	%rax, %rdx
	jb	.Lhrdbf_2085
	cvttsd2siq	%xmm1, %rdx
	pxor	%xmm2, %xmm2
	cvtsi2sdq	%rdx, %xmm2
	ucomisd	%xmm1, %xmm2
	jp	.Lhrdbf_2095
	je	.Lhrdbf_2085
.Lhrdbf_2095:
	movabs	$9221120237041090560, %r15
	jmp	.Lhrdbf_2082
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2118:
	movsd	32(%rsp), %xmm0
	subsd	%xmm1, %xmm0
	jmp	.Lhrdbf_2111
.Lhrdbf_2096:
	movabs	$4607182418800017408, %r15
	jmp	.Lhrdbf_2082
.Lhrdbf_2121:
	subq	%r12, %r11
	movq	%r11, 8(%r13)
	jmp	.Lhrdbf_2052
.Lhrdbf_2119:
	mulsd	32(%rsp), %xmm1
	movl	$255, %edx
	movl	24(%rsp), %eax
	addl	16(%rsp), %eax
	cmpl	%edx, %eax
	cmova	%rdx, %rax
	salq	$8, %rax
	movapd	%xmm1, %xmm0
	orq	$5, %rax
	jmp	.Lhrdbf_2072
.Lhrdbf_2089:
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
	movq	40(%rsp), %r15
	jmp	.Lhrdbf_2082
.Lhrdbf_2085:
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
	movsd	40(%rsp), %xmm2
	cmpq	%rax, %rdx
	jb	.Lhrdbf_2112
	cvttsd2siq	%xmm1, %rax
	testb	$1, %al
	je	.Lhrdbf_2112
	pxor	%xmm0, %xmm0
	subsd	%xmm2, %xmm0
	movq	%xmm0, %r15
	jmp	.Lhrdbf_2082
.Lhrdbf_2112:
	movq	%xmm2, %r15
	jmp	.Lhrdbf_2082
	.size	hrv_arith, .-hrv_arith
	.section	.rodata
.Lhrdbf_C100:
	.string	"DBF unknown value error"
	.text
	.p2align 4
	.globl	hrv_error_name
	.type	hrv_error_name, @function
hrv_error_name:
.Lhrdbf_entry_hrv_error_name:
	movl	$.Lhrdbf_C100, %eax
	cmpl	$5, %edi
	ja	.Lhrdbf_2122
	movl	%edi, %edi
	movq	hrdbf_local_CSWTCH.2048(,%rdi,8), %rax
.Lhrdbf_2122:
	ret
	.size	hrv_error_name, .-hrv_error_name
	.p2align 4
	.globl	hrdbf_fmt_fixed
	.type	hrdbf_fmt_fixed, @function
hrdbf_fmt_fixed:
.Lhrdbf_entry_hrdbf_fmt_fixed:
	cmpl	$32, %edx
	ja	.Lhrdbf_2248
	pushq	%r15
	movq	%xmm0, %rax
	pushq	%r14
	movq	%rax, %rcx
	movq	%rax, %r14
	pushq	%r13
	shrq	$63, %r14
	pushq	%r12
	movl	%edx, %r12d
	movabs	$9218868437227405312, %rdx
	pushq	%rbp
	andq	%rdx, %rcx
	pushq	%rbx
	subq	$888, %rsp
	cmpq	%rdx, %rcx
	je	.Lhrdbf_2128
	movabs	$4503599627370495, %rdx
	movq	%rdi, %rbx
	movl	%esi, %ebp
	andq	%rax, %rdx
	testq	%rcx, %rcx
	je	.Lhrdbf_2249
	btsq	$52, %rdx
	shrq	$52, %rax
	movl	$2, 512(%rsp)
	movl	$2, %edi
	movq	%rdx, 224(%rsp)
	movq	%rax, %rdx
	leaq	224(%rsp), %r13
	andl	$2047, %edx
	subl	$1075, %edx
	movslq	%edx, %rdx
	testl	%r12d, %r12d
	je	.Lhrdbf_2133
.Lhrdbf_2132:
	xorl	%r10d, %r10d
	xorl	%r8d, %r8d
	leaq	224(%rsp), %r13
	.p2align 4
	.p2align 3
.Lhrdbf_2140:
	testl	%edi, %edi
	je	.Lhrdbf_2143
	movl	%edi, %r11d
	movq	%r13, %rcx
	xorl	%eax, %eax
	leaq	0(%r13,%r11,4), %r9
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2141:
	movl	(%rcx), %esi
	addq	$4, %rcx
	leaq	(%rsi,%rsi,4), %rsi
	addq	%rsi, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %r9
	jne	.Lhrdbf_2141
	testq	%rax, %rax
	je	.Lhrdbf_2143
	movl	%eax, 224(%rsp,%r11,4)
	addl	$1, %edi
	movl	$1, %r10d
.Lhrdbf_2143:
	addl	$1, %r8d
	cmpl	%r12d, %r8d
	jb	.Lhrdbf_2140
	testb	%r10b, %r10b
	je	.Lhrdbf_2133
	movl	%edi, 512(%rsp)
.Lhrdbf_2133:
	movl	%r12d, %eax
	addq	%rdx, %rax
	movl	%eax, %esi
	js	.Lhrdbf_2250
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	movl	512(%rsp), %r9d
.Lhrdbf_2150:
	movabs	$19342813113834067, %r8
	xorl	%r10d, %r10d
	movl	%r10d, %edx
	cmpl	$1, %r9d
	je	.Lhrdbf_2162
	.p2align 4
	.p2align 3
.Lhrdbf_2166:
	cmpl	$48, %r10d
	je	.Lhrdbf_2159
	leal	-1(%r9), %eax
	testl	%r9d, %r9d
	je	.Lhrdbf_2251
.Lhrdbf_2157:
	leaq	0(%r13,%rax,4), %rsi
	xorl	%ecx, %ecx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_2160:
	movl	(%rsi), %eax
	salq	$32, %rcx
	movq	%rsi, %rdi
	subq	$4, %rsi
	orq	%rax, %rcx
	movq	%rcx, %rdx
	shrq	$9, %rdx
	movq	%rdx, %rax
	mulq	%r8
	shrq	$11, %rdx
	movl	%edx, 4(%rsi)
	imulq	$1000000000, %rdx, %rdx
	subq	%rdx, %rcx
	cmpq	%rdi, %r13
	jne	.Lhrdbf_2160
	movl	%ecx, %esi
	cmpl	$1, %r9d
	je	.Lhrdbf_2252
	leal	-1(%r9), %edx
	movq	%rdx, %rax
	leaq	0(%r13,%rdx,4), %rdx
	jmp	.Lhrdbf_2163
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2165:
	subq	$4, %rdx
	cmpl	$1, %eax
	je	.Lhrdbf_2192
	subl	$1, %eax
.Lhrdbf_2163:
	movl	(%rdx), %edi
	movl	%r9d, %ecx
	movl	%eax, %r9d
	testl	%edi, %edi
	je	.Lhrdbf_2165
	movl	%esi, 32(%rsp,%r10,4)
	movl	%ecx, %r9d
	addq	$1, %r10
.Lhrdbf_2255:
	movl	%r10d, %edx
	cmpl	$1, %r9d
	jne	.Lhrdbf_2166
.Lhrdbf_2162:
	movl	224(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_2167
	xorl	%eax, %eax
	movl	$1, %r9d
	cmpl	$48, %edx
	jne	.Lhrdbf_2157
.Lhrdbf_2159:
	movl	$48, %r13d
.Lhrdbf_2187:
	movl	32(%rsp), %edx
	subl	$1, %r13d
.Lhrdbf_2169:
	movl	%r13d, %eax
	movl	%edx, 32(%rsp)
	movl	$1, %edi
	leaq	22(%rsp), %r9
	movl	32(%rsp,%rax,4), %edx
	leaq	21(%rsp), %r11
	movl	$3435973837, %r10d
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_2170:
	movl	%edx, %eax
	movl	%edx, %ecx
	movq	%rdi, %r8
	imulq	%r10, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %esi
	addl	%esi, %esi
	subl	%esi, %ecx
	addl	$48, %ecx
	movb	%cl, (%r11,%rdi)
	movl	%edx, %ecx
	leaq	1(%rdi), %rdi
	movl	%eax, %edx
	cmpl	$9, %ecx
	ja	.Lhrdbf_2170
	leal	-1(%r8), %eax
	leaq	528(%rsp), %r15
	movl	%r8d, %esi
	movq	%rax, %rdi
	movq	%r15, %rdx
	addq	%r9, %rax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2171:
	movzbl	(%rax), %ecx
	addq	$1, %rdx
	movb	%cl, -1(%rdx)
	movq	%rax, %rcx
	subq	$1, %rax
	cmpq	%rcx, %r9
	jne	.Lhrdbf_2171
	testl	%r13d, %r13d
	je	.Lhrdbf_2172
	movq	%r14, (%rsp)
	leaq	32(%rsp), %r11
	leal	-1(%r13), %eax
	movl	$3435973837, %r9d
	movq	%r8, 8(%rsp)
	leaq	(%r11,%rax,4), %r10
	.p2align 4
	.p2align 3
.Lhrdbf_2174:
	movl	%edi, %r14d
	movl	(%r10), %edx
	addl	$9, %edi
	movl	%edi, %ecx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_2173:
	movl	%edx, %eax
	movl	%ecx, %r8d
	subl	$1, %ecx
	imulq	%r9, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %esi
	addl	%esi, %esi
	subl	%esi, %edx
	addl	$48, %edx
	movb	%dl, 528(%rsp,%r8)
	movl	%eax, %edx
	cmpl	%ecx, %r14d
	jne	.Lhrdbf_2173
	leaq	-4(%r10), %rdx
	cmpq	%r10, %r11
	je	.Lhrdbf_2253
	movq	%rdx, %r10
	jmp	.Lhrdbf_2174
.Lhrdbf_2249:
	testq	%rdx, %rdx
	jne	.Lhrdbf_2254
	testq	%r14, %r14
	je	.Lhrdbf_2189
	testl	%esi, %esi
	je	.Lhrdbf_2128
	movb	$45, (%rdi)
	movl	$1, %edx
	jmp	.Lhrdbf_2134
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2192:
	movl	$1, %ecx
	movl	%esi, 32(%rsp,%r10,4)
	addq	$1, %r10
	movl	%ecx, %r9d
	jmp	.Lhrdbf_2255
.Lhrdbf_2189:
	xorl	%edx, %edx
.Lhrdbf_2134:
	testl	%r12d, %r12d
	je	.Lhrdbf_2135
	leal	2(%rdx,%r12), %esi
	cmpl	%esi, %ebp
	jnb	.Lhrdbf_2256
.Lhrdbf_2128:
	xorl	%eax, %eax
.Lhrdbf_2125:
	addq	$888, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_2248:
	xorl	%eax, %eax
	ret
.Lhrdbf_2254:
	movq	%rdx, 224(%rsp)
	shrq	$32, %rdx
	jne	.Lhrdbf_2138
	movl	$1, 512(%rsp)
	movq	$-1074, %rdx
	movl	$1, %edi
	testl	%r12d, %r12d
	jne	.Lhrdbf_2132
.Lhrdbf_2139:
	movl	$1074, %esi
	leaq	224(%rsp), %r13
	jmp	.Lhrdbf_2149
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2253:
	movq	8(%rsp), %r8
	leal	0(%r13,%r13,8), %esi
	movq	(%rsp), %r14
	addl	%r8d, %esi
	cmpl	%esi, %r12d
	jnb	.Lhrdbf_2239
.Lhrdbf_2175:
	movl	%esi, %ecx
	subl	%r12d, %ecx
	testl	%r12d, %r12d
	jne	.Lhrdbf_2178
	leal	(%rcx,%r14), %eax
	cmpl	%eax, %ebp
	jb	.Lhrdbf_2128
	xorl	%r9d, %r9d
	testq	%r14, %r14
	je	.Lhrdbf_2179
	movb	$45, (%rbx)
	movl	$1, %r9d
.Lhrdbf_2179:
	movl	%ecx, %edi
	movl	%r9d, %r8d
	movq	%r15, %rax
	addq	%r15, %rdi
	subl	%r15d, %r8d
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2181:
	movzbl	(%rax), %r10d
	leal	(%r8,%rax), %edx
	addq	$1, %rax
	movb	%r10b, (%rbx,%rdx)
	cmpq	%rax, %rdi
	jne	.Lhrdbf_2181
	leal	(%r9,%rcx), %eax
	testl	%r12d, %r12d
	je	.Lhrdbf_2125
	jmp	.Lhrdbf_2182
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2172:
	cmpl	%r8d, %r12d
	jb	.Lhrdbf_2175
.Lhrdbf_2239:
	leal	2(%r12,%r14), %eax
	cmpl	%eax, %ebp
	jb	.Lhrdbf_2128
	testq	%r14, %r14
	jne	.Lhrdbf_2197
	movq	%rbx, %rdx
	movl	$1, %eax
.Lhrdbf_2177:
	movb	$48, (%rdx)
.Lhrdbf_2182:
	cmpl	%r12d, %esi
	movl	%r12d, %edi
	leal	1(%rax), %r8d
	movl	%eax, %edx
	cmovbe	%esi, %edi
	movb	$46, (%rbx,%rdx)
	subl	%edi, %r12d
	je	.Lhrdbf_2183
	leal	1(%r12,%rax), %ecx
	movl	%r8d, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_2184:
	movl	%eax, %edx
	addl	$1, %eax
	movb	$48, (%rbx,%rdx)
	cmpl	%eax, %ecx
	jne	.Lhrdbf_2184
	addl	%r12d, %r8d
.Lhrdbf_2183:
	subl	%edi, %esi
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2185:
	leal	(%rax,%rsi), %ecx
	leal	(%r8,%rax), %edx
	addl	$1, %eax
	movzbl	528(%rsp,%rcx), %ecx
	movb	%cl, (%rbx,%rdx)
	cmpl	%edi, %eax
	jb	.Lhrdbf_2185
	leal	(%r8,%rdi), %eax
	jmp	.Lhrdbf_2125
.Lhrdbf_2167:
	testl	%edx, %edx
	jne	.Lhrdbf_2257
	xorl	%r13d, %r13d
	jmp	.Lhrdbf_2169
.Lhrdbf_2250:
	negl	%esi
.Lhrdbf_2149:
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shr_round
	movl	512(%rsp), %r9d
	cmpl	$3, %eax
	je	.Lhrdbf_2151
	cmpl	$2, %eax
	jne	.Lhrdbf_2150
	testb	$1, 224(%rsp)
	je	.Lhrdbf_2150
.Lhrdbf_2151:
	testl	%r9d, %r9d
	je	.Lhrdbf_2191
	movl	%r9d, %edx
	movq	%r13, %rcx
	movl	$1, %eax
	leaq	0(%r13,%rdx,4), %rsi
.Lhrdbf_2155:
	movl	(%rcx), %edi
	addq	$4, %rcx
	addq	%rdi, %rax
	movl	%eax, -4(%rcx)
	shrq	$32, %rax
	cmpq	%rcx, %rsi
	jne	.Lhrdbf_2155
	testq	%rax, %rax
	je	.Lhrdbf_2150
	addl	$1, %r9d
.Lhrdbf_2154:
	movl	%r9d, 512(%rsp)
	movl	$1, 224(%rsp,%rdx,4)
	jmp	.Lhrdbf_2150
.Lhrdbf_2197:
	movl	$1, %ecx
.Lhrdbf_2176:
	movb	$45, (%rbx)
	leaq	1(%rbx), %rdx
	movl	$2, %eax
	movl	$1, %r9d
.Lhrdbf_2180:
	cmpl	%esi, %r12d
	jnb	.Lhrdbf_2177
	jmp	.Lhrdbf_2179
.Lhrdbf_2135:
	leal	1(%rdx), %eax
	cmpl	%eax, %ebp
	jb	.Lhrdbf_2128
	movb	$48, (%rbx,%rdx)
	jmp	.Lhrdbf_2125
.Lhrdbf_2256:
	leal	2(%rdx), %eax
	movl	$11824, %r8d
	movw	%r8w, (%rbx,%rdx)
	movl	%eax, %edx
.Lhrdbf_2136:
	movl	%edx, %ecx
	addl	$1, %edx
	movb	$48, (%rbx,%rcx)
	cmpl	%esi, %edx
	jne	.Lhrdbf_2136
	addl	%r12d, %eax
	jmp	.Lhrdbf_2125
.Lhrdbf_2191:
	movl	$1, %r9d
	xorl	%edx, %edx
	jmp	.Lhrdbf_2154
.Lhrdbf_2138:
	movl	$2, 512(%rsp)
	testl	%r12d, %r12d
	je	.Lhrdbf_2139
	movq	$-1074, %rdx
	movl	$2, %edi
	jmp	.Lhrdbf_2132
.Lhrdbf_2251:
	leaq	32(%rsp), %rax
	testb	$1, %r10b
	je	.Lhrdbf_2158
	movl	$0, (%rax,%r10,4)
	addq	$1, %r10
	cmpl	$48, %r10d
	je	.Lhrdbf_2159
.Lhrdbf_2158:
	movl	$0, (%rax,%r10,4)
	movl	$0, 4(%rax,%r10,4)
	addq	$2, %r10
	cmpl	$48, %r10d
	jne	.Lhrdbf_2158
	jmp	.Lhrdbf_2159
.Lhrdbf_2252:
	movl	%ecx, 32(%rsp,%r10,4)
	addq	$1, %r10
	movl	%r10d, %edx
	jmp	.Lhrdbf_2162
.Lhrdbf_2257:
	movl	%edx, %r13d
	jmp	.Lhrdbf_2187
.Lhrdbf_2178:
	leal	1(%rsi,%r14), %eax
	cmpl	%eax, %ebp
	jb	.Lhrdbf_2128
	testq	%r14, %r14
	jne	.Lhrdbf_2176
	movq	%rbx, %rdx
	movl	$1, %eax
	xorl	%r9d, %r9d
	jmp	.Lhrdbf_2180
	.size	hrdbf_fmt_fixed, .-hrdbf_fmt_fixed
	.p2align 4
	.globl	hrdbf_fmt_harbour
	.type	hrdbf_fmt_harbour, @function
hrdbf_fmt_harbour:
.Lhrdbf_entry_hrdbf_fmt_harbour:
	pushq	%r15
	movl	%edx, %ecx
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$2328, %rsp
	movl	%esi, 24(%rsp)
	cmpl	$32, %ecx
	ja	.Lhrdbf_2261
	movq	%xmm0, %rbx
	movq	%xmm0, 56(%rsp)
	movabs	$9218868437227405312, %rdx
	movq	%rbx, %rax
	andq	%rdx, %rax
	cmpq	%rdx, %rax
	je	.Lhrdbf_2261
	movabs	$4503599627370495, %rdx
	movq	%rdi, %r11
	andq	%rbx, %rdx
	movq	%rdx, 16(%rsp)
	testq	%rax, %rax
	je	.Lhrdbf_2549
	movq	56(%rsp), %rsi
	btsq	$52, 16(%rsp)
	movl	$2, %r9d
	shrq	$52, %rsi
	andl	$2047, %esi
	leal	-1075(%rsi), %eax
	subl	$735, %esi
	movl	%eax, 28(%rsp)
	movq	16(%rsp), %rax
	movl	%esi, %edi
	movl	%eax, %edx
	shrq	$32, %rax
.Lhrdbf_2265:
	movl	%edx, 64(%rsp)
	movl	$340, %r8d
	xorl	%ebp, %ebp
	leaq	64(%rsp), %rbx
	movl	%eax, 68(%rsp)
	movl	%r9d, 352(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_2268:
	testl	%r9d, %r9d
	je	.Lhrdbf_2271
	movl	%r9d, %edx
	movq	%rbx, %r10
	xorl	%eax, %eax
	leaq	(%rbx,%rdx,4), %r12
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2269:
	movl	(%r10), %r13d
	addq	$4, %r10
	leaq	0(%r13,%r13,4), %r13
	addq	%r13, %rax
	movl	%eax, -4(%r10)
	shrq	$32, %rax
	cmpq	%r12, %r10
	jne	.Lhrdbf_2269
	testq	%rax, %rax
	je	.Lhrdbf_2271
	movl	%eax, 64(%rsp,%rdx,4)
	addl	$1, %r9d
	movl	$1, %ebp
.Lhrdbf_2271:
	subl	$1, %r8d
	jne	.Lhrdbf_2268
	testb	%bpl, %bpl
	je	.Lhrdbf_2275
	movl	%r9d, 352(%rsp)
.Lhrdbf_2275:
	movl	%ecx, 32(%rsp)
	movq	%r11, 8(%rsp)
	testl	%esi, %esi
	js	.Lhrdbf_2276
	movl	%edi, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	movq	8(%rsp), %r11
	movl	32(%rsp), %ecx
	movl	352(%rsp), %r9d
.Lhrdbf_2277:
	movabs	$19342813113834067, %rbp
	xorl	%r12d, %r12d
	xorl	%r10d, %r10d
	movl	%r12d, %r8d
	cmpl	$1, %r9d
	je	.Lhrdbf_2288
	.p2align 4
	.p2align 3
.Lhrdbf_2292:
	cmpl	$80, %r12d
	je	.Lhrdbf_2285
	leal	-1(%r9), %eax
	testl	%r9d, %r9d
	je	.Lhrdbf_2550
.Lhrdbf_2283:
	leaq	(%rbx,%rax,4), %rdi
	xorl	%esi, %esi
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_2286:
	movl	(%rdi), %eax
	salq	$32, %rsi
	movq	%rdi, %r8
	subq	$4, %rdi
	orq	%rax, %rsi
	movq	%rsi, %rdx
	shrq	$9, %rdx
	movq	%rdx, %rax
	mulq	%rbp
	shrq	$11, %rdx
	movl	%edx, 4(%rdi)
	imulq	$1000000000, %rdx, %rdx
	subq	%rdx, %rsi
	cmpq	%r8, %rbx
	jne	.Lhrdbf_2286
	movl	%esi, %edi
	cmpl	$1, %r9d
	je	.Lhrdbf_2551
	leal	-1(%r9), %edx
	movq	%rdx, %rax
	leaq	(%rbx,%rdx,4), %rdx
	jmp	.Lhrdbf_2289
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2291:
	subq	$4, %rdx
	movl	$1, %r10d
	cmpl	$1, %eax
	je	.Lhrdbf_2408
	subl	$1, %eax
.Lhrdbf_2289:
	movl	(%rdx), %r8d
	movl	%r9d, %esi
	movl	%eax, %r9d
	testl	%r8d, %r8d
	je	.Lhrdbf_2291
	movl	%edi, 1280(%rsp,%r12,4)
	movl	%esi, %r9d
	addq	$1, %r12
.Lhrdbf_2557:
	movl	%r12d, %r8d
	cmpl	$1, %r9d
	jne	.Lhrdbf_2292
.Lhrdbf_2288:
	movl	64(%rsp), %edx
	testl	%edx, %edx
	je	.Lhrdbf_2552
	movl	$1, %r9d
	cmpl	$80, %r8d
	je	.Lhrdbf_2553
	xorl	%eax, %eax
	jmp	.Lhrdbf_2283
.Lhrdbf_2420:
	movl	%eax, %esi
.Lhrdbf_2388:
	cmpl	$1, %esi
	je	.Lhrdbf_2377
	leal	-1(%rsi), %edi
	cmpb	$48, 1600(%rsp,%rdi)
	movq	%rdi, %rax
	je	.Lhrdbf_2420
.Lhrdbf_2380:
	leal	1(%r15), %eax
	testl	%r15d, %r15d
	movl	$1, %edi
	movl	$400, %r8d
	cltq
	cmovs	%rdi, %rax
	testl	%ecx, %ecx
	leaq	1(%rax,%rdx), %rdi
	cmovne	%rdi, %rax
	movl	24(%rsp), %edi
	cmpq	%r8, %rdi
	cmovg	%r8, %rdi
	cmpq	$0, 56(%rsp)
	jns	.Lhrdbf_2554
	cmpq	%rdi, %rax
	jl	.Lhrdbf_2555
.Lhrdbf_2261:
	xorl	%edi, %edi
.Lhrdbf_2258:
	addq	$2328, %rsp
	movl	%edi, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_2549:
	testq	%rdx, %rdx
	jne	.Lhrdbf_2556
	testl	%ecx, %ecx
	je	.Lhrdbf_2266
	leal	2(%rcx), %edi
	cmpl	%edi, 24(%rsp)
	jb	.Lhrdbf_2261
	leaq	2(%r11), %rax
	movl	$11824, %r10d
	leaq	(%rax,%rcx), %rdx
	andl	$1, %ecx
	movw	%r10w, (%r11)
	je	.Lhrdbf_2267
	movb	$48, (%rax)
	leaq	3(%r11), %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_2258
.Lhrdbf_2267:
	movb	$48, (%rax)
	addq	$2, %rax
	movb	$48, -1(%rax)
	cmpq	%rax, %rdx
	jne	.Lhrdbf_2267
	jmp	.Lhrdbf_2258
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2408:
	movl	$1, %esi
	movl	%edi, 1280(%rsp,%r12,4)
	addq	$1, %r12
	movl	%esi, %r9d
	jmp	.Lhrdbf_2557
.Lhrdbf_2552:
	testb	%r10b, %r10b
	je	.Lhrdbf_2294
	movl	$1, 352(%rsp)
.Lhrdbf_2294:
	testl	%r8d, %r8d
	jne	.Lhrdbf_2296
	testl	%ecx, %ecx
	je	.Lhrdbf_2266
	leal	2(%rcx), %edi
	cmpl	%edi, 24(%rsp)
	jb	.Lhrdbf_2261
	movl	$11824, %eax
	movw	%ax, (%r11)
	leaq	2(%r11), %rax
	leaq	(%rax,%rcx), %rdx
	andl	$1, %ecx
	je	.Lhrdbf_2299
	movb	$48, (%rax)
	leaq	3(%r11), %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_2258
.Lhrdbf_2299:
	movb	$48, (%rax)
	addq	$2, %rax
	movb	$48, -1(%rax)
	cmpq	%rax, %rdx
	jne	.Lhrdbf_2299
	jmp	.Lhrdbf_2258
.Lhrdbf_2556:
	movq	16(%rsp), %rax
	movl	%eax, %edx
	shrq	$32, %rax
	jne	.Lhrdbf_2558
	movl	$-1074, 28(%rsp)
	xorl	%eax, %eax
	movl	$-734, %edi
	movl	$-734, %esi
	movl	$1, %r9d
	jmp	.Lhrdbf_2265
.Lhrdbf_2550:
	leaq	1280(%rsp), %rax
	testb	$1, %r12b
	je	.Lhrdbf_2284
	movl	$0, (%rax,%r12,4)
	addq	$1, %r12
	cmpl	$80, %r12d
	je	.Lhrdbf_2285
.Lhrdbf_2284:
	movl	$0, (%rax,%r12,4)
	movl	$0, 4(%rax,%r12,4)
	addq	$2, %r12
	cmpl	$80, %r12d
	jne	.Lhrdbf_2284
.Lhrdbf_2285:
	testb	%r10b, %r10b
	je	.Lhrdbf_2297
	movl	%r9d, 352(%rsp)
.Lhrdbf_2297:
	movl	$80, %r8d
.Lhrdbf_2296:
	leal	-1(%r8), %eax
	movl	$1, %r10d
	leaq	976(%rsp), %rbp
	movl	$3435973837, %ebx
	movl	1280(%rsp,%rax,4), %edx
	movq	%rax, %rdi
	leaq	975(%rsp), %r12
.Lhrdbf_2300:
	movl	%edx, %eax
	movl	%edx, %esi
	imulq	%rbx, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %r9d
	addl	%r9d, %r9d
	subl	%r9d, %esi
	movq	%r10, %r9
	addl	$48, %esi
	movb	%sil, (%r12,%r10)
	movl	%edx, %esi
	leaq	1(%r10), %r10
	movl	%eax, %edx
	cmpl	$9, %esi
	ja	.Lhrdbf_2300
	leal	-1(%r9), %eax
	leaq	1600(%rsp), %r12
	movl	%r9d, %r15d
	movq	%rax, %rbx
	movq	%r12, %rdx
	addq	%rbp, %rax
.Lhrdbf_2301:
	movzbl	(%rax), %esi
	addq	$1, %rdx
	movb	%sil, -1(%rdx)
	movq	%rax, %rsi
	subq	$1, %rax
	cmpq	%rbp, %rsi
	jne	.Lhrdbf_2301
	testl	%edi, %edi
	je	.Lhrdbf_2302
	leaq	1280(%rsp), %r14
	leal	-2(%r8), %eax
	movl	$3435973837, %r10d
	leaq	(%r14,%rax,4), %r13
.Lhrdbf_2304:
	movq	%r13, 8(%rsp)
	movl	%ebx, %r15d
	movl	0(%r13), %edx
	addl	$9, %ebx
	movl	%ebx, %esi
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_2303:
	movl	%edx, %eax
	movl	%esi, %r13d
	subl	$1, %esi
	imulq	%r10, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %edi
	addl	%edi, %edi
	subl	%edi, %edx
	addl	$48, %edx
	movb	%dl, 1600(%rsp,%r13)
	movl	%eax, %edx
	cmpl	%r15d, %esi
	jne	.Lhrdbf_2303
	movq	8(%rsp), %r13
	leaq	-4(%r13), %rax
	cmpq	%r13, %r14
	je	.Lhrdbf_2559
	movq	%rax, %r13
	jmp	.Lhrdbf_2304
.Lhrdbf_2559:
	leal	-9(%r8,%r8,8), %r15d
	addl	%r9d, %r15d
.Lhrdbf_2302:
	movq	16(%rsp), %rax
	xorl	%r8d, %r8d
	movl	$340, %ebx
	leaq	368(%rsp), %r10
	leaq	(%rax,%rax), %r14
	leaq	1(%r14), %rax
	movq	%rax, 368(%rsp)
	shrq	$32, %rax
	setne	%r8b
	xorl	%r13d, %r13d
	addl	$1, %r8d
	movl	%r8d, 656(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_2306:
	testl	%r8d, %r8d
	je	.Lhrdbf_2309
	movl	%r8d, %edi
	movq	%r10, %rdx
	xorl	%eax, %eax
	leaq	(%r10,%rdi,4), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2307:
	movl	(%rdx), %r9d
	addq	$4, %rdx
	leaq	(%r9,%r9,4), %r9
	addq	%r9, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rsi, %rdx
	jne	.Lhrdbf_2307
	testq	%rax, %rax
	je	.Lhrdbf_2309
	movl	%eax, 368(%rsp,%rdi,4)
	addl	$1, %r8d
	movl	$1, %r13d
.Lhrdbf_2309:
	subl	$1, %ebx
	jne	.Lhrdbf_2306
	testb	%r13b, %r13b
	je	.Lhrdbf_2313
	movl	%r8d, 656(%rsp)
.Lhrdbf_2313:
	movl	28(%rsp), %r13d
	movq	%r10, %rdi
	movl	%ecx, 48(%rsp)
	movq	%r11, 32(%rsp)
	leal	339(%r13), %esi
	movl	%esi, 8(%rsp)
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	cmpl	$-1074, %r13d
	movl	8(%rsp), %esi
	movabs	$4503599627370496, %rax
	setne	%r13b
	cmpq	%rax, 16(%rsp)
	movq	32(%rsp), %r11
	sete	%al
	movl	48(%rsp), %ecx
	andb	%al, %r13b
	je	.Lhrdbf_2314
	movq	.Lhrdbf_C102(%rip), %rax
	movl	$340, %r9d
	xorl	%r14d, %r14d
	movl	%ebx, %edx
	movl	$2, %r10d
	leaq	672(%rsp), %r8
	movl	$2, 960(%rsp)
	movq	%rax, 672(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_2315:
	testl	%r10d, %r10d
	je	.Lhrdbf_2318
	movl	%r10d, 8(%rsp)
	movl	%r10d, %ebx
	movq	%r8, %rsi
	xorl	%eax, %eax
	leaq	(%r8,%rbx,4), %rdi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2316:
	movl	(%rsi), %r10d
	addq	$4, %rsi
	leaq	(%r10,%r10,4), %r10
	addq	%rax, %r10
	movq	%r10, %rax
	movl	%r10d, -4(%rsi)
	shrq	$32, %rax
	cmpq	%rsi, %rdi
	jne	.Lhrdbf_2316
	movl	8(%rsp), %r10d
	testq	%rax, %rax
	je	.Lhrdbf_2318
	movl	%eax, 672(%rsp,%rbx,4)
	movl	%r13d, %r14d
	addl	$1, %r10d
.Lhrdbf_2318:
	subl	$1, %r9d
	jne	.Lhrdbf_2315
	movl	%edx, %ebx
	testb	%r14b, %r14b
	je	.Lhrdbf_2322
	movl	%r10d, 960(%rsp)
.Lhrdbf_2322:
	movl	28(%rsp), %esi
	movq	%r8, %rdi
	movl	%ecx, 32(%rsp)
	movq	%r11, 8(%rsp)
	addl	$338, %esi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	movl	32(%rsp), %ecx
	movq	8(%rsp), %r11
.Lhrdbf_2334:
	cmpl	$1, %r15d
	je	.Lhrdbf_2324
	movl	656(%rsp), %eax
	leal	1(%r15), %edi
	movq	%r11, 40(%rsp)
	movl	$1, %r13d
	movl	%edi, 28(%rsp)
	movl	$2, %r14d
	movl	%eax, 32(%rsp)
	movl	960(%rsp), %eax
	movl	%ecx, 52(%rsp)
	movl	%ebx, 48(%rsp)
	movl	%eax, %ebx
.Lhrdbf_2363:
	movl	%r13d, 8(%rsp)
	movq	%r12, %rcx
	xorl	%esi, %esi
	leaq	(%r12,%r13), %rdi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2335:
	movzbl	(%rcx), %eax
	leaq	(%rsi,%rsi,4), %rdx
	addq	$1, %rcx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rdx,2), %rsi
	cmpq	%rdi, %rcx
	jne	.Lhrdbf_2335
	cmpb	$53, (%r12,%r13)
	ja	.Lhrdbf_2336
	je	.Lhrdbf_2560
.Lhrdbf_2337:
	movl	28(%rsp), %r8d
	movq	%r8, %rcx
	subq	%r14, %rcx
	cmpq	$9, %rsi
	ja	.Lhrdbf_2413
	movl	%esi, %edx
	xorl	%eax, %eax
	movl	$1, %edi
.Lhrdbf_2340:
	movl	%edx, 976(%rsp)
	movl	%ecx, %r10d
	xorl	%r8d, %r8d
	xorl	%r11d, %r11d
	movl	%eax, 980(%rsp)
	movl	%edi, 1264(%rsp)
	testl	%ecx, %ecx
	je	.Lhrdbf_2343
	.p2align 4
	.p2align 3
.Lhrdbf_2342:
	testl	%edi, %edi
	je	.Lhrdbf_2346
	movl	%edi, %esi
	movq	%rbp, %rdx
	xorl	%eax, %eax
	leaq	0(%rbp,%rsi,4), %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2344:
	movl	(%rdx), %r9d
	addq	$4, %rdx
	leaq	(%r9,%r9,4), %r9
	addq	%r9, %rax
	movl	%eax, -4(%rdx)
	shrq	$32, %rax
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_2344
	testq	%rax, %rax
	je	.Lhrdbf_2346
	movl	%eax, 976(%rsp,%rsi,4)
	addl	$1, %edi
	movl	$1, %r11d
.Lhrdbf_2346:
	addl	$1, %r8d
	cmpl	%r8d, %r10d
	jne	.Lhrdbf_2342
	testb	%r11b, %r11b
	je	.Lhrdbf_2343
	movl	%edi, 1264(%rsp)
.Lhrdbf_2343:
	movl	%r10d, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	movl	1264(%rsp), %eax
	cmpl	%ebx, %eax
	jne	.Lhrdbf_2548
	leal	-1(%rbx), %edx
	jmp	.Lhrdbf_2354
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2356:
	movl	%edx, %ecx
	subl	$1, %edx
	movl	672(%rsp,%rcx,4), %edi
	cmpl	%edi, 976(%rsp,%rcx,4)
	jne	.Lhrdbf_2548
.Lhrdbf_2354:
	cmpl	$-1, %edx
	jne	.Lhrdbf_2356
	movl	32(%rsp), %ecx
	cmpl	%ecx, %eax
	jne	.Lhrdbf_2357
	xorl	%ecx, %ecx
.Lhrdbf_2353:
	subl	$1, %eax
	jmp	.Lhrdbf_2358
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2361:
	movl	%eax, %edx
	subl	$1, %eax
	movl	368(%rsp,%rdx,4), %edi
	cmpl	%edi, 976(%rsp,%rdx,4)
	jne	.Lhrdbf_2561
.Lhrdbf_2358:
	cmpl	$-1, %eax
	jne	.Lhrdbf_2361
	xorl	%eax, %eax
.Lhrdbf_2360:
	testl	%eax, %eax
	sete	%al
.Lhrdbf_2359:
	testl	%ecx, %ecx
	je	.Lhrdbf_2357
	testb	%al, %al
	jne	.Lhrdbf_2357
.Lhrdbf_2352:
	cmpq	$18, %r14
	setne	%dl
	cmpl	%r15d, %r14d
	setb	%al
	addq	$1, %r14
	addq	$1, %r13
	testb	%al, %dl
	jne	.Lhrdbf_2363
	movl	48(%rsp), %ebx
	movq	40(%rsp), %r11
	movl	52(%rsp), %ecx
.Lhrdbf_2324:
	movl	$17, %eax
	cmpl	%eax, %r15d
	cmovbe	%r15d, %eax
	movl	%eax, 8(%rsp)
.Lhrdbf_2364:
	movl	8(%rsp), %r8d
	movq	%r12, %rdx
	xorl	%edi, %edi
	leaq	(%r12,%r8), %rsi
.Lhrdbf_2365:
	movzbl	(%rdx), %eax
	leaq	(%rdi,%rdi,4), %rdi
	addq	$1, %rdx
	subl	$48, %eax
	cltq
	leaq	(%rax,%rdi,2), %rdi
	cmpq	%rdx, %rsi
	jne	.Lhrdbf_2365
	cmpl	%r15d, 8(%rsp)
	jnb	.Lhrdbf_2366
	cmpb	$53, 1600(%rsp,%r8)
	ja	.Lhrdbf_2367
	jne	.Lhrdbf_2366
	testb	$1, %dil
	jne	.Lhrdbf_2367
	movl	8(%rsp), %eax
	addl	$1, %eax
	cmpl	%r15d, %eax
	jb	.Lhrdbf_2368
	jmp	.Lhrdbf_2366
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2562:
	addq	$1, %rax
	cmpl	%r15d, %eax
	jnb	.Lhrdbf_2366
.Lhrdbf_2368:
	cmpb	$48, (%r12,%rax)
	je	.Lhrdbf_2562
.Lhrdbf_2367:
	addq	$1, %rdi
.Lhrdbf_2366:
	movabs	$-3689348814741910323, %r8
	xorl	%esi, %esi
.Lhrdbf_2369:
	movq	%rdi, %rax
	movl	%esi, %r9d
	addq	$1, %rbp
	addl	$1, %esi
	mulq	%r8
	movq	%rdi, %rax
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %r10
	addq	%r10, %r10
	subq	%r10, %rax
	addl	$48, %eax
	movb	%al, -1(%rbp)
	movq	%rdi, %rax
	movq	%rdx, %rdi
	cmpq	$9, %rax
	ja	.Lhrdbf_2369
	cmpl	%esi, 8(%rsp)
	jb	.Lhrdbf_2370
	subl	$341, %r15d
	movl	%r9d, %edx
.Lhrdbf_2371:
	movl	%esi, %edi
	movq	%r12, %rax
	leal	(%rdx,%r12), %r8d
	addq	%r12, %rdi
.Lhrdbf_2372:
	movl	%r8d, %edx
	subl	%eax, %edx
	addq	$1, %rax
	movzbl	976(%rsp,%rdx), %edx
	movb	%dl, -1(%rax)
	cmpq	%rdi, %rax
	jne	.Lhrdbf_2372
	cmpl	$1, %esi
	je	.Lhrdbf_2373
.Lhrdbf_2564:
	leal	-1(%rsi), %edx
	cmpb	$48, 1600(%rsp,%rdx)
	movq	%rdx, %rax
	jne	.Lhrdbf_2563
	movl	%eax, %esi
	cmpl	$1, %esi
	jne	.Lhrdbf_2564
.Lhrdbf_2373:
	leal	1(%r15), %eax
	movl	%ecx, %edx
	cltq
	addq	%rdx, %rax
	testq	%rax, %rax
	jle	.Lhrdbf_2376
.Lhrdbf_2377:
	cmpb	$48, 1600(%rsp)
	movl	$1, %esi
	jne	.Lhrdbf_2380
	testl	%r15d, %r15d
	jns	.Lhrdbf_2565
	testl	%ecx, %ecx
	je	.Lhrdbf_2266
	movl	24(%rsp), %eax
	movl	$400, %esi
	cmpq	%rsi, %rax
	cmovg	%rsi, %rax
	leaq	2(%rdx), %rsi
	cmpq	%rsi, %rax
	jl	.Lhrdbf_2261
	movb	$48, (%r11)
	movl	$1, %esi
	movl	$1, %edi
	jmp	.Lhrdbf_2393
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2560:
	testb	$1, %sil
	jne	.Lhrdbf_2336
	cmpl	%r15d, %r14d
	jnb	.Lhrdbf_2337
	movq	%r14, %rax
	jmp	.Lhrdbf_2338
.Lhrdbf_2566:
	addq	$1, %rax
	cmpl	%r15d, %eax
	jnb	.Lhrdbf_2337
.Lhrdbf_2338:
	cmpb	$48, (%r12,%rax)
	je	.Lhrdbf_2566
.Lhrdbf_2336:
	addq	$1, %rsi
	jmp	.Lhrdbf_2337
.Lhrdbf_2548:
	movl	32(%rsp), %ecx
	jb	.Lhrdbf_2567
	cmpl	%ecx, %eax
	je	.Lhrdbf_2416
	jnb	.Lhrdbf_2352
.Lhrdbf_2535:
	movl	48(%rsp), %ebx
	movq	40(%rsp), %r11
	movl	52(%rsp), %ecx
	jmp	.Lhrdbf_2364
.Lhrdbf_2357:
	testb	$1, 16(%rsp)
	jne	.Lhrdbf_2352
	jmp	.Lhrdbf_2535
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2567:
	cmpl	%ecx, %eax
	jne	.Lhrdbf_2352
	movl	$-1, %ecx
	jmp	.Lhrdbf_2353
.Lhrdbf_2413:
	movq	%rsi, %rdx
	movl	$1, %r9d
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2339:
	movabs	$-3689348814741910323, %rax
	movq	%rdx, %rdi
	addl	$1, %r9d
	mulq	%rdx
	shrq	$3, %rdx
	cmpq	$99, %rdi
	ja	.Lhrdbf_2339
	cmpl	%r9d, 8(%rsp)
	jnb	.Lhrdbf_2341
	movabs	$-3689348814741910323, %rax
	movq	%r8, %rcx
	mulq	%rsi
	subq	%r13, %rcx
	movq	%rdx, %rsi
	shrq	$3, %rsi
.Lhrdbf_2341:
	movl	%esi, %edx
	shrq	$32, %rsi
	movl	%esi, %eax
	je	.Lhrdbf_2414
	movl	$2, %edi
	jmp	.Lhrdbf_2340
.Lhrdbf_2561:
	jnb	.Lhrdbf_2417
	cmpl	$1, %ecx
	je	.Lhrdbf_2535
	movl	$-1, %eax
	jmp	.Lhrdbf_2360
.Lhrdbf_2416:
	movl	$1, %ecx
	jmp	.Lhrdbf_2353
.Lhrdbf_2417:
	xorl	%eax, %eax
	jmp	.Lhrdbf_2359
.Lhrdbf_2266:
	movl	24(%rsp), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbf_2261
	movb	$48, (%r11)
	movl	$1, %edi
	jmp	.Lhrdbf_2258
.Lhrdbf_2276:
	negl	%edi
	movl	%edi, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_bn_shr_round
	movq	8(%rsp), %r11
	movl	32(%rsp), %ecx
	cmpl	$1, %eax
	movl	352(%rsp), %r9d
	jbe	.Lhrdbf_2277
	testl	%r9d, %r9d
	je	.Lhrdbf_2407
	movl	%r9d, %edx
	movq	%rbx, %rsi
	movl	$1, %eax
	leaq	(%rbx,%rdx,4), %rdi
.Lhrdbf_2280:
	movl	(%rsi), %r8d
	addq	$4, %rsi
	addq	%r8, %rax
	movl	%eax, -4(%rsi)
	shrq	$32, %rax
	cmpq	%rdi, %rsi
	jne	.Lhrdbf_2280
	testq	%rax, %rax
	je	.Lhrdbf_2277
	addl	$1, %r9d
.Lhrdbf_2279:
	movl	%r9d, 352(%rsp)
	movl	$1, 64(%rsp,%rdx,4)
	jmp	.Lhrdbf_2277
.Lhrdbf_2370:
	subl	$340, %r15d
	leal	-1(%r9), %edx
	movl	%r9d, %esi
	jmp	.Lhrdbf_2371
.Lhrdbf_2314:
	subq	$1, %r14
	xorl	%r9d, %r9d
	movl	%esi, 8(%rsp)
	movl	$340, %r10d
	movq	%r14, 672(%rsp)
	shrq	$32, %r14
	leaq	672(%rsp), %r8
	setne	%r9b
	addl	$1, %r9d
	movl	%r9d, 960(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_2326:
	testl	%r9d, %r9d
	je	.Lhrdbf_2329
	movl	%r9d, %r14d
	movq	%r8, %rsi
	xorl	%eax, %eax
	leaq	(%r8,%r14,4), %rdi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2327:
	movl	(%rsi), %edx
	addq	$4, %rsi
	leaq	(%rdx,%rdx,4), %rdx
	addq	%rax, %rdx
	movq	%rdx, %rax
	movl	%edx, -4(%rsi)
	shrq	$32, %rax
	cmpq	%rsi, %rdi
	jne	.Lhrdbf_2327
	testq	%rax, %rax
	je	.Lhrdbf_2329
	movl	%eax, 672(%rsp,%r14,4)
	addl	$1, %r9d
	movl	$1, %r13d
.Lhrdbf_2329:
	subl	$1, %r10d
	jne	.Lhrdbf_2326
	movl	8(%rsp), %esi
	testb	%r13b, %r13b
	je	.Lhrdbf_2333
	movl	%r9d, 960(%rsp)
.Lhrdbf_2333:
	movq	%r8, %rdi
	movl	%ecx, 28(%rsp)
	movq	%r11, 8(%rsp)
	call .Lhrdbf_entry_hrdbf_local_bn_shl
	movq	8(%rsp), %r11
	movl	28(%rsp), %ecx
	jmp	.Lhrdbf_2334
.Lhrdbf_2414:
	xorl	%eax, %eax
	movl	$1, %edi
	jmp	.Lhrdbf_2340
.Lhrdbf_2563:
	leal	1(%r15), %r9d
	movl	%ecx, %edx
	movslq	%r9d, %rax
	addq	%rdx, %rax
	testq	%rax, %rax
	jle	.Lhrdbf_2376
	movl	%esi, %edi
	cmpq	%rax, %rdi
	jle	.Lhrdbf_2380
	cmpb	$52, 1600(%rsp,%rax)
	movl	%eax, %esi
	jbe	.Lhrdbf_2388
	leal	-1(%rax), %r10d
	movq	%r10, %rax
	addq	%r12, %r10
	movq	%r10, %rdi
	jmp	.Lhrdbf_2387
.Lhrdbf_2419:
	movq	%r8, %rdi
.Lhrdbf_2387:
	movzbl	(%rdi), %r8d
	cmpb	$57, %r8b
	jne	.Lhrdbf_2568
	movb	$48, (%rdi)
	leaq	-1(%rdi), %r8
	cmpq	%rdi, %r12
	jne	.Lhrdbf_2419
	movb	$49, 1600(%rsp)
	movl	%r9d, %r15d
	jmp	.Lhrdbf_2388
.Lhrdbf_2376:
	testq	%rax, %rax
	jne	.Lhrdbf_2379
	cmpb	$52, 1600(%rsp)
	jbe	.Lhrdbf_2379
	movl	%ecx, %r15d
	movb	$49, 1600(%rsp)
	movl	$1, %esi
	negl	%r15d
	jmp	.Lhrdbf_2380
.Lhrdbf_2379:
	movb	$48, 1600(%rsp)
	movl	$1, %eax
	xorl	%r15d, %r15d
.Lhrdbf_2381:
	leaq	1(%rax,%rdx), %rsi
	testl	%ecx, %ecx
	movl	$400, %edi
	cmovne	%rsi, %rax
	movl	24(%rsp), %esi
	cmpq	%rdi, %rsi
	cmovg	%rdi, %rsi
	cmpq	%rsi, %rax
	jg	.Lhrdbf_2261
	movl	$1, %esi
.Lhrdbf_2404:
	xorl	%eax, %eax
	jmp	.Lhrdbf_2400
.Lhrdbf_2423:
	movl	%edi, %ebx
.Lhrdbf_2400:
	movl	$48, %r8d
	cmpl	%esi, %eax
	jnb	.Lhrdbf_2399
	movzbl	(%r12,%rax), %r8d
.Lhrdbf_2399:
	leal	1(%rbx), %edi
	addq	$1, %rax
	movl	%ebx, %ebx
	movb	%r8b, (%r11,%rbx)
	cmpl	%eax, %r15d
	jnb	.Lhrdbf_2423
	jmp	.Lhrdbf_2401
.Lhrdbf_2554:
	cmpq	%rdi, %rax
	jg	.Lhrdbf_2261
	movq	%r11, %rax
	movl	$1, %edi
.Lhrdbf_2397:
	testl	%r15d, %r15d
	jns	.Lhrdbf_2404
	movb	$48, (%rax)
.Lhrdbf_2401:
	testl	%ecx, %ecx
	je	.Lhrdbf_2258
.Lhrdbf_2393:
	movl	%edi, %eax
	leal	1(%rcx), %r8d
	movl	%edi, %r9d
	movslq	%r15d, %rcx
	movb	$46, (%r11,%rax)
	leal	1(%r15), %eax
	leaq	1(%rcx,%rdx), %r10
	subl	%r15d, %r9d
	cltq
.Lhrdbf_2403:
	leal	(%r9,%rax), %edx
	movl	$48, %ecx
	testq	%rax, %rax
	js	.Lhrdbf_2402
	cmpl	%esi, %eax
	jnb	.Lhrdbf_2402
	movzbl	(%r12,%rax), %ecx
.Lhrdbf_2402:
	addq	$1, %rax
	movb	%cl, (%r11,%rdx)
	cmpq	%rax, %r10
	jne	.Lhrdbf_2403
	addl	%r8d, %edi
	jmp	.Lhrdbf_2258
.Lhrdbf_2553:
	testb	%r10b, %r10b
	je	.Lhrdbf_2297
	movl	$1, 352(%rsp)
	jmp	.Lhrdbf_2297
.Lhrdbf_2555:
	movb	$45, (%r11)
	leaq	1(%r11), %rax
	movl	$2, %edi
	movl	$1, %ebx
	jmp	.Lhrdbf_2397
.Lhrdbf_2558:
	movl	$-734, %edi
	movl	$-1074, 28(%rsp)
	movl	$-734, %esi
	movl	$2, %r9d
	jmp	.Lhrdbf_2265
.Lhrdbf_2565:
	leal	1(%r15), %eax
	cltq
	jmp	.Lhrdbf_2381
.Lhrdbf_2551:
	movl	%esi, 1280(%rsp,%r12,4)
	addq	$1, %r12
	movl	%r12d, %r8d
	jmp	.Lhrdbf_2288
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2407:
	movl	$1, %r9d
	xorl	%edx, %edx
	jmp	.Lhrdbf_2279
.Lhrdbf_2568:
	subl	%r10d, %eax
	addl	%eax, %edi
	leal	1(%r8), %eax
	movl	%edi, %edi
	movb	%al, 1600(%rsp,%rdi)
	jmp	.Lhrdbf_2388
	.size	hrdbf_fmt_harbour, .-hrdbf_fmt_harbour
	.p2align 4
	.globl	hrdbf_write_char
	.type	hrdbf_write_char, @function
hrdbf_write_char:
.Lhrdbf_entry_hrdbf_write_char:
	cmpb	$67, 11(%rsi)
	movl	$3, %eax
	jne	.Lhrdbf_2569
	movzwl	14(%rsi), %eax
	addq	%rax, %rdi
	movzbl	12(%rsi), %eax
	cmpq	%rcx, %rax
	cmovbe	%rax, %rcx
	testq	%rcx, %rcx
	je	.Lhrdbf_2571
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2572:
	movzbl	(%rdx,%rax), %r8d
	movb	%r8b, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_2572
	movzbl	12(%rsi), %eax
.Lhrdbf_2571:
	cmpq	%rax, %rcx
	jnb	.Lhrdbf_2574
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2573:
	movb	$32, (%rdi,%rcx)
	movzbl	12(%rsi), %eax
	addq	$1, %rcx
	cmpq	%rax, %rcx
	jb	.Lhrdbf_2573
.Lhrdbf_2574:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2569:
	ret
	.size	hrdbf_write_char, .-hrdbf_write_char
	.p2align 4
	.globl	hrdbf_write_number_scaled
	.type	hrdbf_write_number_scaled, @function
hrdbf_write_number_scaled:
.Lhrdbf_entry_hrdbf_write_number_scaled:
	pushq	%r15
	movq	%rsi, %r10
	movl	$3, %eax
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$120, %rsp
	movzbl	11(%rsi), %ebx
	movl	%ebx, %esi
	andl	$-9, %esi
	cmpb	$70, %sil
	jne	.Lhrdbf_2582
	movzbl	13(%r10), %r13d
	movl	$4, %eax
	cmpb	$17, %r13b
	ja	.Lhrdbf_2582
	movzbl	12(%r10), %ebp
	cmpb	%bpl, %r13b
	jnb	.Lhrdbf_2610
	cmpl	$17, %ecx
	ja	.Lhrdbf_2610
	movq	%rdi, %r11
	movq	%rdx, %rsi
	xorl	%r8d, %r8d
	testq	%rdx, %rdx
	jns	.Lhrdbf_2584
	negq	%rsi
	movl	$1, %r8d
.Lhrdbf_2584:
	movzbl	%r13b, %r14d
	cmpl	%ecx, %r14d
	jb	.Lhrdbf_2644
	cmpl	%r14d, %ecx
	jnb	.Lhrdbf_2587
	movabs	$1844674407370955161, %rdx
	movl	%r14d, %edi
	xorl	%eax, %eax
	subl	%ecx, %edi
	jmp	.Lhrdbf_2590
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2588:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%eax, %edi
	je	.Lhrdbf_2587
.Lhrdbf_2590:
	cmpq	%rsi, %rdx
	jnb	.Lhrdbf_2588
	movzwl	14(%r10), %eax
	leaq	(%r11,%rax), %rdx
	leal	-1(%rbp), %eax
	andl	$1, %eax
	movb	$42, (%rdx)
	movl	%eax, %ecx
	movl	$1, %eax
	cmpl	%ebp, %eax
	jnb	.Lhrdbf_2599
	testl	%ecx, %ecx
	je	.Lhrdbf_2589
	movl	$2, %eax
	movb	$42, 1(%rdx)
	cmpl	%ebp, %eax
	jnb	.Lhrdbf_2599
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2589:
	movb	$42, (%rdx,%rax)
	addq	$2, %rax
	movb	$42, -1(%rax,%rdx)
	cmpl	%ebp, %eax
	jb	.Lhrdbf_2589
	.p2align 4
	.p2align 3
.Lhrdbf_2599:
	xorl	%eax, %eax
.Lhrdbf_2582:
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
.Lhrdbf_2610:
	addq	$120, %rsp
	movl	$4, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2644:
	subl	%r14d, %ecx
	movl	$1, %edi
	xorl	%eax, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_2586:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%eax, %ecx
	jne	.Lhrdbf_2586
	movq	%rsi, %rax
	xorl	%edx, %edx
	divq	%rdi
	shrq $1, %rdi
	movq	%rax, %rsi
	cmpq	%rdi, %rdx
	sbbq	$-1, %rsi
.Lhrdbf_2587:
	movabs	$-3689348814741910323, %r9
	movq	%rsp, %rdi
	xorl	%ecx, %ecx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_2591:
	movq	%rsi, %rax
	movl	%ecx, %r12d
	addq	$1, %rdi
	addl	$1, %ecx
	mulq	%r9
	movq	%rsi, %rax
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %r15
	addq	%r15, %r15
	subq	%r15, %rax
	addl	$48, %eax
	movb	%al, -1(%rdi)
	movq	%rsi, %rax
	movq	%rdx, %rsi
	cmpq	$9, %rax
	ja	.Lhrdbf_2591
	cmpl	%ecx, %r14d
	jb	.Lhrdbf_2592
	movzbl	%bpl, %edx
	leal	2(%r8,%r14), %eax
	cmpl	%eax, %edx
	jb	.Lhrdbf_2593
	movl	$1, %r9d
	testl	%r8d, %r8d
	je	.Lhrdbf_2595
	movl	%r8d, %esi
.Lhrdbf_2594:
	movb	$45, 48(%rsp)
	movl	$2, %r9d
	movl	$1, %r8d
.Lhrdbf_2600:
	cmpl	%ecx, %r14d
	jnb	.Lhrdbf_2595
	leal	(%r8,%rsi), %r9d
	leal	(%r12,%r8), %esi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2601:
	movl	%esi, %edx
	movl	%r8d, %eax
	subl	%r8d, %edx
	addl	$1, %r8d
	movzbl	(%rsp,%rdx), %edx
	movb	%dl, 48(%rsp,%rax)
	cmpl	%r8d, %r9d
	jne	.Lhrdbf_2601
	testb	%r13b, %r13b
	jne	.Lhrdbf_2603
.Lhrdbf_2604:
	movzwl	14(%r10), %ecx
	leaq	48(%rsp), %r8
	movl	%ebp, %edx
	movl	%ebx, %esi
	movq	%r11, %rdi
	call .Lhrdbf_entry_hrdbf_local_put_number.isra.0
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
.Lhrdbf_2592:
	movl	%ecx, %esi
	subl	%r14d, %esi
	testb	%r13b, %r13b
	jne	.Lhrdbf_2645
	xorl	%eax, %eax
.Lhrdbf_2596:
	addl	%esi, %eax
	movzbl	%bpl, %edx
	addl	%r8d, %eax
	cmpl	%eax, %edx
	jb	.Lhrdbf_2593
	movl	$1, %r9d
	testl	%r8d, %r8d
	je	.Lhrdbf_2600
	jmp	.Lhrdbf_2594
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2593:
	movzwl	14(%r10), %eax
	leaq	(%r11,%rax), %rcx
	leal	-1(%rdx), %eax
	andl	$1, %eax
	movb	$42, (%rcx)
	movl	%eax, %esi
	movl	$1, %eax
	cmpl	%edx, %eax
	jnb	.Lhrdbf_2599
	testl	%esi, %esi
	je	.Lhrdbf_2598
	movl	$2, %eax
	movb	$42, 1(%rcx)
	cmpl	%edx, %eax
	jnb	.Lhrdbf_2599
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2598:
	movb	$42, (%rcx,%rax)
	addq	$2, %rax
	movb	$42, -1(%rax,%rcx)
	cmpl	%edx, %eax
	jb	.Lhrdbf_2598
	jmp	.Lhrdbf_2599
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2595:
	movl	%r8d, %r8d
	movb	$48, 48(%rsp,%r8)
.Lhrdbf_2603:
	cmpl	%ecx, %r14d
	movl	%r9d, %edx
	leal	1(%r9), %eax
	cmovbe	%r14d, %ecx
	movb	$46, 48(%rsp,%rdx)
	subl	%ecx, %r14d
	je	.Lhrdbf_2605
	leal	1(%r9,%r14), %edi
	movl	%eax, %edx
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_2606:
	movl	%edx, %esi
	addl	$1, %edx
	movb	$48, 48(%rsp,%rsi)
	cmpl	%edx, %edi
	jne	.Lhrdbf_2606
	addl	%r14d, %eax
.Lhrdbf_2605:
	leal	(%rcx,%rax), %r9d
	leal	-1(%rcx,%rax), %esi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2607:
	movl	%esi, %ecx
	movl	%eax, %edx
	subl	%eax, %ecx
	addl	$1, %eax
	movzbl	(%rsp,%rcx), %ecx
	movb	%cl, 48(%rsp,%rdx)
	cmpl	%eax, %r9d
	jne	.Lhrdbf_2607
	jmp	.Lhrdbf_2604
.Lhrdbf_2645:
	leal	1(%r14), %eax
	jmp	.Lhrdbf_2596
	.size	hrdbf_write_number_scaled, .-hrdbf_write_number_scaled
	.p2align 4
	.type	hrdbf_total_store, @function
hrdbf_total_store:
.Lhrdbf_entry_hrdbf_total_store:
	testl	%ecx, %ecx
	je	.Lhrdbf_2657
	pushq	%r15
	movl	%ecx, %ecx
	movq	%r8, %r15
	pushq	%r14
	movq	%rsi, %r14
	pushq	%r13
	movq	%rdx, %r13
	pushq	%r12
	pushq	%rbp
	leaq	(%rdx,%rcx,2), %rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$8, %rsp
	jmp	.Lhrdbf_2649
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2661:
	movzwl	62(%r12), %eax
	cmpb	$42, (%rbx,%rax)
	je	.Lhrdbf_2651
	addq	$2, %r13
	addq	$8, %r15
	cmpq	%r13, %rbp
	je	.Lhrdbf_2660
.Lhrdbf_2649:
	movzwl	0(%r13), %esi
	movq	(%r15), %rdx
	movq	%rbx, %rdi
	movq	%rsi, %r12
	addq	$3, %rsi
	salq	$4, %r12
	salq	$4, %rsi
	addq	%r14, %r12
	addq	%r14, %rsi
	movzbl	61(%r12), %ecx
	call .Lhrdbf_entry_hrdbf_write_number_scaled
	testl	%eax, %eax
	je	.Lhrdbf_2661
.Lhrdbf_2651:
	addq	$8, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2660:
	addq	$8, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_2657:
	movl	$1, %eax
	ret
	.size	hrdbf_total_store, .-hrdbf_total_store
	.p2align 4
	.globl	hrdbf_write_number_double
	.type	hrdbf_write_number_double, @function
hrdbf_write_number_double:
.Lhrdbf_entry_hrdbf_write_number_double:
	movzbl	11(%rsi), %edx
	movl	$3, %eax
	andl	$-9, %edx
	cmpb	$70, %dl
	jne	.Lhrdbf_2670
	pushq	%r12
	movl	$4, %eax
	pushq	%rbp
	pushq	%rbx
	movq	%rsi, %rbx
	subq	$400, %rsp
	movzbl	13(%rsi), %edx
	cmpb	$17, %dl
	ja	.Lhrdbf_2662
	cmpb	12(%rsi), %dl
	jnb	.Lhrdbf_2662
	movq	%rdi, %rbp
	movl	$400, %esi
	movq	%rsp, %rdi
	call .Lhrdbf_entry_hrdbf_fmt_harbour
	movl	%eax, %r9d
	movl	$5, %eax
	testl	%r9d, %r9d
	je	.Lhrdbf_2662
	movzwl	14(%rbx), %ecx
	movzbl	12(%rbx), %edx
	movq	%rsp, %r8
	movq	%rbp, %rdi
	movzbl	11(%rbx), %esi
	call .Lhrdbf_entry_hrdbf_local_put_number.isra.0
.Lhrdbf_2662:
	addq	$400, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2670:
	ret
	.size	hrdbf_write_number_double, .-hrdbf_write_number_double
	.p2align 4
	.globl	hrdbf_write_date
	.type	hrdbf_write_date, @function
hrdbf_write_date:
.Lhrdbf_entry_hrdbf_write_date:
	cmpb	$68, 11(%rsi)
	movl	$3, %r8d
	jne	.Lhrdbf_2690
	movzwl	14(%rsi), %esi
	testl	%edx, %edx
	je	.Lhrdbf_2678
	movl	%edx, %r9d
	imulq	$1374389535, %r9, %rax
	shrq	$37, %rax
	movl	%eax, %ecx
	imulq	$1374389535, %rcx, %rcx
	shrq	$37, %rcx
	imull	$100, %ecx, %r8d
	movl	%eax, %ecx
	subl	%r8d, %ecx
	imull	$100, %eax, %r8d
	movl	%edx, %eax
	subl	%r8d, %eax
	leal	-1(%rcx), %r8d
	cmpl	$11, %r8d
	movl	$5, %r8d
	ja	.Lhrdbf_2690
	cmpl	$9999, %edx
	jbe	.Lhrdbf_2690
	testl	%eax, %eax
	je	.Lhrdbf_2690
	movl	$3518437209, %r10d
	imulq	%r9, %r10
	shrq	$45, %r10
	cmpl	$12, %ecx
	je	.Lhrdbf_2681
	movl	$1, %edx
	movl	$30, %r11d
	salq	%cl, %rdx
	testl	$2640, %edx
	jne	.Lhrdbf_2676
	movl	$31, %r11d
	cmpl	$2, %ecx
	jne	.Lhrdbf_2676
	movl	$28, %r11d
	testb	$3, %r10b
	jne	.Lhrdbf_2676
	imull	$-1030792151, %r10d, %edx
	movl	$29, %r11d
	rorl	$2, %edx
	cmpl	$42949672, %edx
	ja	.Lhrdbf_2676
	imull	$-1030792151, %r10d, %edx
	xorl	%r11d, %r11d
	rorl	$4, %edx
	cmpl	$10737419, %edx
	setb	%r11b
	addl	$28, %r11d
	.p2align 4
	.p2align 3
.Lhrdbf_2676:
	movl	$5, %r8d
	cmpl	%eax, %r11d
	jb	.Lhrdbf_2690
	imulq	$1801439851, %r9, %rdx
	pushq	%rbp
	movl	$3435973837, %ebp
	movl	%r10d, %r11d
	movq	.Lhrdbf_C104(%rip), %xmm0
	pushq	%rbx
	shrq	$54, %rdx
	movl	%edx, %r8d
	imulq	%rbp, %r8
	shrq	$35, %r8
	leal	(%r8,%r8,4), %r8d
	addl	%r8d, %r8d
	subl	%r8d, %edx
	imulq	$1374389535, %r11, %r8
	imulq	%rbp, %r11
	movzbl	%dl, %edx
	shrq	$37, %r8
	movl	%r8d, %r9d
	shrq	$35, %r11
	imulq	%rbp, %r9
	shrq	$35, %r9
	leal	(%r9,%r9,4), %r9d
	addl	%r9d, %r9d
	subl	%r9d, %r8d
	movl	%r11d, %r9d
	imulq	%rbp, %r9
	movzbl	%r8b, %r8d
	shrq	$35, %r9
	leal	(%r9,%r9,4), %ebx
	movl	%r11d, %r9d
	leal	(%r11,%r11,4), %r11d
	addl	%r11d, %r11d
	addl	%ebx, %ebx
	subl	%r11d, %r10d
	movl	%ecx, %r11d
	subl	%ebx, %r9d
	imulq	%rbp, %r11
	movzbl	%r10b, %r10d
	movzbl	%r9b, %r9d
	shrq	$35, %r11
	leal	(%r11,%r11,4), %ebx
	movzbl	%r11b, %r11d
	addl	%ebx, %ebx
	subl	%ebx, %ecx
	movl	%eax, %ebx
	imulq	%rbp, %rbx
	movzbl	%cl, %ecx
	shrq	$35, %rbx
	leal	(%rbx,%rbx,4), %ebp
	movzbl	%bl, %ebx
	addl	%ebp, %ebp
	subl	%ebp, %eax
	movzbl	%al, %eax
	salq	$8, %rax
	orq	%rbx, %rax
	salq	$8, %rax
	orq	%rcx, %rax
	salq	$8, %rax
	orq	%r11, %rax
	salq	$8, %rax
	orq	%r10, %rax
	salq	$8, %rax
	orq	%r9, %rax
	salq	$8, %rax
	orq	%r8, %rax
	salq	$8, %rax
	orq	%rdx, %rax
	movq	%rax, %xmm1
	xorl	%eax, %eax
	paddb	%xmm1, %xmm0
	movq	%xmm0, (%rdi,%rsi)
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2678:
	movq	.Lhrdbf_C103(%rip), %xmm0
	xorl	%r8d, %r8d
	movq	%xmm0, (%rdi,%rsi)
.Lhrdbf_2690:
	movl	%r8d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2681:
	movl	$31, %r11d
	jmp	.Lhrdbf_2676
	.size	hrdbf_write_date, .-hrdbf_write_date
	.p2align 4
	.globl	hrdbf_write_logical
	.type	hrdbf_write_logical, @function
hrdbf_write_logical:
.Lhrdbf_entry_hrdbf_write_logical:
	cmpb	$76, 11(%rsi)
	movl	$3, %eax
	jne	.Lhrdbf_2694
	cmpb	$1, %dl
	movzwl	14(%rsi), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%rdi,%rdx)
	xorl	%eax, %eax
.Lhrdbf_2694:
	ret
	.size	hrdbf_write_logical, .-hrdbf_write_logical
	.p2align 4
	.globl	hrdbf_write_blank
	.type	hrdbf_write_blank, @function
hrdbf_write_blank:
.Lhrdbf_entry_hrdbf_write_blank:
	movzbl	11(%rsi), %eax
	movzwl	14(%rsi), %ecx
	cmpb	$67, %al
	je	.Lhrdbf_2705
	cmpb	$78, %al
	je	.Lhrdbf_2705
	subl	$64, %eax
	cmpb	$20, %al
	ja	.Lhrdbf_2707
	movl	$1053269, %edx
	btq	%rax, %rdx
	jnc	.Lhrdbf_2707
	movl	$1049093, %edx
	btq	%rax, %rdx
	setnc	%dl
	sall	$5, %edx
	jmp	.Lhrdbf_2700
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2705:
	movl	$32, %edx
.Lhrdbf_2700:
	movzbl	12(%rsi), %esi
	testl	%esi, %esi
	je	.Lhrdbf_2704
	subl	$1, %esi
	leaq	(%rdi,%rcx), %rax
	leaq	1(%rdi,%rcx), %rcx
	addq	%rsi, %rcx
	movq	%rcx, %rsi
	subq	%rax, %rsi
	andl	$1, %esi
	je	.Lhrdbf_2703
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rcx, %rax
	je	.Lhrdbf_2704
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_2703:
	movb	%dl, (%rax)
	addq	$2, %rax
	movb	%dl, -1(%rax)
	cmpq	%rcx, %rax
	jne	.Lhrdbf_2703
.Lhrdbf_2704:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2707:
	movl	$3, %eax
	ret
	.size	hrdbf_write_blank, .-hrdbf_write_blank
	.p2align 4
	.globl	hrdbf_write_ts
	.type	hrdbf_write_ts, @function
hrdbf_write_ts:
.Lhrdbf_entry_hrdbf_write_ts:
	movzwl	14(%rsi), %eax
	movq	%rdx, %rcx
	shrq	$32, %rcx
	addq	%rax, %rdi
	movzbl	11(%rsi), %eax
	cmpb	$64, %al
	je	.Lhrdbf_2725
	movl	$3, %esi
	cmpb	$84, %al
	jne	.Lhrdbf_2720
.Lhrdbf_2725:
	movq	%rdi, %rax
	leaq	4(%rdi), %rsi
.Lhrdbf_2723:
	movb	%cl, (%rax)
	addq	$1, %rax
	shrq	$8, %rcx
	cmpq	%rsi, %rax
	jne	.Lhrdbf_2723
	movl	%edx, 4(%rdi)
	xorl	%esi, %esi
.Lhrdbf_2720:
	movl	%esi, %eax
	ret
	.size	hrdbf_write_ts, .-hrdbf_write_ts
	.p2align 4
	.globl	hrdbf_write_double_raw
	.type	hrdbf_write_double_raw, @function
hrdbf_write_double_raw:
.Lhrdbf_entry_hrdbf_write_double_raw:
	cmpb	$66, 11(%rsi)
	movl	$3, %eax
	jne	.Lhrdbf_2730
	cmpb	$8, 12(%rsi)
	jne	.Lhrdbf_2730
	movzwl	14(%rsi), %ecx
	movq	%xmm0, %rdx
	xorl	%eax, %eax
	leaq	(%rdi,%rcx), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2732:
	leal	0(,%rax,8), %ecx
	movq	%rdx, %rdi
	shrq	%cl, %rdi
	movb	%dil, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbf_2732
	xorl	%eax, %eax
.Lhrdbf_2730:
	ret
	.size	hrdbf_write_double_raw, .-hrdbf_write_double_raw
	.p2align 4
	.globl	hrdbf_write_int64_scaled
	.type	hrdbf_write_int64_scaled, @function
hrdbf_write_int64_scaled:
.Lhrdbf_entry_hrdbf_write_int64_scaled:
	movq	%rsi, %r9
	movq	%rdi, %r8
	movq	%rdx, %rsi
	movl	$3, %eax
	cmpb	$73, 11(%r9)
	jne	.Lhrdbf_2736
	cmpb	$8, 12(%r9)
	jne	.Lhrdbf_2736
	movl	$4, %eax
	cmpl	$17, %ecx
	ja	.Lhrdbf_2736
	movzbl	13(%r9), %edx
	cmpl	%ecx, %edx
	jb	.Lhrdbf_2738
	movabs	$922337203685477580, %r10
	movl	%edx, %r11d
	xorl	%eax, %eax
	movabs	$1844674407370955160, %rdi
	subl	%ecx, %r11d
	cmpl	%edx, %ecx
	jne	.Lhrdbf_2739
	jmp	.Lhrdbf_2740
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2758:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%r11d, %eax
	jnb	.Lhrdbf_2740
.Lhrdbf_2739:
	leaq	(%rsi,%r10), %rdx
	cmpq	%rdx, %rdi
	jnb	.Lhrdbf_2758
	movl	$4, %eax
.Lhrdbf_2736:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2738:
	subl	%edx, %ecx
	xorl	%eax, %eax
	movl	$1, %edi
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_2741:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%eax, %ecx
	jne	.Lhrdbf_2741
	movq	%rsi, %rax
	cqto
	idivq	%rdi
	movq	%rdx, %rcx
	negq	%rcx
	cmovs	%rdx, %rcx
	addq	%rcx, %rcx
	cmpq	%rcx, %rdi
	jg	.Lhrdbf_2742
	sarq	$63, %rsi
	orq	$1, %rsi
	addq	%rsi, %rax
.Lhrdbf_2742:
	movzwl	14(%r9), %ecx
	leaq	(%r8,%rcx), %rdx
	leaq	8(%r8,%rcx), %rcx
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_2744:
	movb	%al, (%rdx)
	addq	$1, %rdx
	shrq	$8, %rax
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_2744
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2740:
	movzwl	14(%r9), %edx
	leaq	(%r8,%rdx), %rax
	leaq	8(%r8,%rdx), %rdx
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_2745:
	movb	%sil, (%rax)
	addq	$1, %rax
	shrq	$8, %rsi
	cmpq	%rdx, %rax
	jne	.Lhrdbf_2745
	xorl	%eax, %eax
	ret
	.size	hrdbf_write_int64_scaled, .-hrdbf_write_int64_scaled
	.p2align 4
	.globl	hrdbf_write_int64_double
	.type	hrdbf_write_int64_double, @function
hrdbf_write_int64_double:
.Lhrdbf_entry_hrdbf_write_int64_double:
	cmpb	$73, 11(%rsi)
	movl	$3, %eax
	jne	.Lhrdbf_2759
	cmpb	$8, 12(%rsi)
	jne	.Lhrdbf_2759
	movzbl	13(%rsi), %edx
	testb	%dl, %dl
	je	.Lhrdbf_2761
	movsd	.Lhrdbf_C0(%rip), %xmm1
	xorl	%eax, %eax
	testb	$1, %dl
	je	.Lhrdbf_2762
	mulsd	%xmm1, %xmm0
	movl	$1, %eax
	cmpl	$1, %edx
	je	.Lhrdbf_2761
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_2762:
	mulsd	%xmm1, %xmm0
	addl	$2, %eax
	mulsd	%xmm1, %xmm0
	cmpl	%eax, %edx
	jne	.Lhrdbf_2762
.Lhrdbf_2761:
	comisd	.Lhrdbf_C105(%rip), %xmm0
	movl	$4, %eax
	ja	.Lhrdbf_2759
	movsd	.Lhrdbf_C106(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_2759
	cvttsd2siq	%xmm0, %rdx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rdx, %xmm1
	subsd	%xmm1, %xmm0
	comisd	.Lhrdbf_C35(%rip), %xmm0
	jnb	.Lhrdbf_2785
	movsd	.Lhrdbf_C107(%rip), %xmm1
	comisd	%xmm0, %xmm1
	adcq	$-1, %rdx
.Lhrdbf_2765:
	movzwl	14(%rsi), %ecx
	leaq	(%rdi,%rcx), %rax
	leaq	8(%rdi,%rcx), %rcx
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_2767:
	movb	%dl, (%rax)
	addq	$1, %rax
	shrq	$8, %rdx
	cmpq	%rcx, %rax
	jne	.Lhrdbf_2767
	xorl	%eax, %eax
.Lhrdbf_2759:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2785:
	addq	$1, %rdx
	jmp	.Lhrdbf_2765
	.size	hrdbf_write_int64_double, .-hrdbf_write_int64_double
	.p2align 4
	.globl	hrdbf_write_int32_scaled
	.type	hrdbf_write_int32_scaled, @function
hrdbf_write_int32_scaled:
.Lhrdbf_entry_hrdbf_write_int32_scaled:
	movq	%rsi, %r9
	movq	%rdi, %r8
	movq	%rdx, %rsi
	movl	$3, %eax
	cmpb	$73, 11(%r9)
	jne	.Lhrdbf_2786
	cmpb	$4, 12(%r9)
	jne	.Lhrdbf_2786
	movzbl	13(%r9), %r10d
	cmpb	$17, %r10b
	ja	.Lhrdbf_2803
	cmpl	$17, %ecx
	ja	.Lhrdbf_2803
	movzbl	%r10b, %edx
	cmpl	%ecx, %edx
	jb	.Lhrdbf_2788
	movabs	$922337203685477580, %r10
	movl	%edx, %r11d
	xorl	%eax, %eax
	movabs	$1844674407370955160, %rdi
	subl	%ecx, %r11d
	cmpl	%edx, %ecx
	jne	.Lhrdbf_2789
	jmp	.Lhrdbf_2790
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2808:
	leaq	(%rsi,%rsi,4), %rsi
	addl	$1, %eax
	addq	%rsi, %rsi
	cmpl	%r11d, %eax
	jnb	.Lhrdbf_2790
.Lhrdbf_2789:
	leaq	(%rsi,%r10), %rdx
	cmpq	%rdx, %rdi
	jnb	.Lhrdbf_2808
.Lhrdbf_2803:
	movl	$4, %eax
.Lhrdbf_2786:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2788:
	subl	%edx, %ecx
	xorl	%eax, %eax
	movl	$1, %edi
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_2791:
	leaq	(%rdi,%rdi,4), %rdi
	addl	$1, %eax
	addq	%rdi, %rdi
	cmpl	%ecx, %eax
	jne	.Lhrdbf_2791
	movq	%rsi, %rax
	cqto
	idivq	%rdi
	movq	%rax, %r11
	movq	%rax, %rcx
	movzwl	14(%r9), %eax
	addq	%rax, %r8
	testb	%r10b, %r10b
	je	.Lhrdbf_2792
	movq	%rdx, %rax
	negq	%rax
	cmovs	%rdx, %rax
	addq	%rax, %rax
	cmpq	%rdi, %rax
	jge	.Lhrdbf_2809
.Lhrdbf_2793:
	movl	$2147483648, %edx
	movl	$4, %eax
	addq	%rcx, %rdx
	shrq	$32, %rdx
	jne	.Lhrdbf_2786
	movl	%ecx, (%r8)
.Lhrdbf_2795:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2790:
	movzwl	14(%r9), %eax
	movl	$2147483648, %edx
	addq	%rsi, %rdx
	addq	%rax, %r8
	shrq	$32, %rdx
	movl	$4, %eax
	jne	.Lhrdbf_2786
	movl	%esi, (%r8)
	jmp	.Lhrdbf_2795
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2809:
	sarq	$63, %rsi
	orq	$1, %rsi
	addq	%rsi, %rcx
	jmp	.Lhrdbf_2793
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2792:
	movl	$2147483648, %edx
	movl	$4, %eax
	addq	%r11, %rdx
	shrq	$32, %rdx
	jne	.Lhrdbf_2786
	movl	%r11d, (%r8)
	jmp	.Lhrdbf_2795
	.size	hrdbf_write_int32_scaled, .-hrdbf_write_int32_scaled
	.p2align 4
	.globl	hrdbf_write_int32_double
	.type	hrdbf_write_int32_double, @function
hrdbf_write_int32_double:
.Lhrdbf_entry_hrdbf_write_int32_double:
	cmpb	$73, 11(%rsi)
	movl	$3, %eax
	jne	.Lhrdbf_2810
	cmpb	$4, 12(%rsi)
	jne	.Lhrdbf_2810
	movzbl	13(%rsi), %edx
	testb	%dl, %dl
	je	.Lhrdbf_2812
	movsd	.Lhrdbf_C0(%rip), %xmm1
	xorl	%eax, %eax
	testb	$1, %dl
	je	.Lhrdbf_2813
	mulsd	%xmm1, %xmm0
	movl	$1, %eax
	cmpl	%edx, %eax
	je	.Lhrdbf_2834
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_2813:
	mulsd	%xmm1, %xmm0
	addl	$2, %eax
	mulsd	%xmm1, %xmm0
	cmpl	%edx, %eax
	jne	.Lhrdbf_2813
.Lhrdbf_2834:
	comisd	.Lhrdbf_C108(%rip), %xmm0
	movl	$4, %eax
	ja	.Lhrdbf_2810
	movsd	.Lhrdbf_C109(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_2810
	cvttsd2siq	%xmm0, %rcx
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rcx, %xmm1
	subsd	%xmm1, %xmm0
	comisd	.Lhrdbf_C35(%rip), %xmm0
	jnb	.Lhrdbf_2836
	movsd	.Lhrdbf_C107(%rip), %xmm1
	comisd	%xmm0, %xmm1
	adcq	$-1, %rcx
.Lhrdbf_2815:
	movzwl	14(%rsi), %eax
	movl	$2147483648, %edx
	addq	%rcx, %rdx
	addq	%rax, %rdi
	shrq	$32, %rdx
	movl	$4, %eax
	jne	.Lhrdbf_2810
	movl	%ecx, (%rdi)
	xorl	%eax, %eax
.Lhrdbf_2810:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2836:
	addq	$1, %rcx
	jmp	.Lhrdbf_2815
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2812:
	comisd	.Lhrdbf_C108(%rip), %xmm0
	movl	$4, %eax
	ja	.Lhrdbf_2810
	movsd	.Lhrdbf_C109(%rip), %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_2810
	cvttsd2siq	%xmm0, %rcx
	jmp	.Lhrdbf_2815
	.size	hrdbf_write_int32_double, .-hrdbf_write_int32_double
	.p2align 4
	.globl	hrdbf_write_memo_ptr
	.type	hrdbf_write_memo_ptr, @function
hrdbf_write_memo_ptr:
.Lhrdbf_entry_hrdbf_write_memo_ptr:
	cmpb	$77, 11(%rsi)
	movl	$3, %eax
	jne	.Lhrdbf_2837
	movzwl	14(%rsi), %ecx
	addq	%rcx, %rdi
	movzbl	12(%rsi), %ecx
	cmpb	$4, %cl
	je	.Lhrdbf_2857
	cmpb	$10, %cl
	jne	.Lhrdbf_2837
	movq	%rdi, %rax
	leaq	10(%rdi), %rcx
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_2841:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rax, %rcx
	jne	.Lhrdbf_2841
	testl	%edx, %edx
	je	.Lhrdbf_2842
	movl	$10, %ecx
	movl	$3435973837, %r10d
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_2843:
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
	jbe	.Lhrdbf_2842
	testl	%r9d, %r9d
	jne	.Lhrdbf_2843
.Lhrdbf_2842:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2837:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2857:
	leaq	4(%rdi), %rax
.Lhrdbf_2840:
	movb	%dl, (%rdi)
	addq	$1, %rdi
	shrl	$8, %edx
	cmpq	%rax, %rdi
	jne	.Lhrdbf_2840
	xorl	%eax, %eax
	ret
	.size	hrdbf_write_memo_ptr, .-hrdbf_write_memo_ptr
	.p2align 4
	.globl	hrdbf_write_deleted
	.type	hrdbf_write_deleted, @function
hrdbf_write_deleted:
.Lhrdbf_entry_hrdbf_write_deleted:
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
	cmpb	$0, 34040(%rdi)
	movq	$0, (%rdi)
	movq	%rdi, %r8
	movq	$0, 8(%rdi)
	movl	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movq	$0, 48(%rdi)
	movq	$0, 56(%rdi)
	movl	$16842752, 36(%rdi)
	movb	$0, 40(%rdi)
	movq	$0, 34020(%rdi)
	movl	$0, 34028(%rdi)
	movl	$0, 32992(%rdi)
	je	.Lhrdbf_2864
	xorl	%esi, %esi
	movq	34032(%rdi), %rdi
	movl	$3, %eax
	movq	%rsi, %rdx
	syscall
	movb	$0, 34040(%r8)
	movq	$0, 34032(%r8)
	testq	%rax, %rax
	js	.Lhrdbf_2877
.Lhrdbf_2864:
	xorl	%r9d, %r9d
.Lhrdbf_2863:
	cmpb	$0, 34056(%r8)
	je	.Lhrdbf_2866
	xorl	%esi, %esi
	movq	34048(%r8), %rdi
	movl	$3, %eax
	movq	%rsi, %rdx
	syscall
	testq	%rax, %rax
	movl	$7, %eax
	movb	$0, 34056(%r8)
	movq	$0, 34048(%r8)
	cmovs	%eax, %r9d
.Lhrdbf_2866:
	movq	32976(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2867
	movq	32984(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2871
	movq	$0, 32976(%r8)
	movq	$0, 32984(%r8)
.Lhrdbf_2867:
	movq	32960(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2861
	movq	32968(%r8), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2871
	movq	$0, 32960(%r8)
	movq	$0, 32968(%r8)
.Lhrdbf_2861:
	movl	%r9d, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2877:
	movl	$7, %r9d
	jmp	.Lhrdbf_2863
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2871:
	movl	$7, %r9d
	movl	%r9d, %eax
	ret
	.size	hrdbf_file_close, .-hrdbf_file_close
	.p2align 4
	.type	hrdbf_app_exit, @function
hrdbf_app_exit:
.Lhrdbf_entry_hrdbf_app_exit:
	pushq	%rbp
	movl	$hrdbf_wa_tab+15360, %r8d
	xorl	%ebp, %ebp
	xorl	%edx, %edx
	pushq	%rbx
	movl	$11, %ebx
	.p2align 4
	.p2align 3
.Lhrdbf_2879:
	leaq	-15360(%r8), %r9
	movq	%r9, %r10
	.p2align 4
	.p2align 3
.Lhrdbf_2886:
	movq	36104(%r10), %rdi
	xorl	%eax, %eax
	movq	$0, 34224(%r10)
	movq	$0, 34232(%r10)
	movq	$0, 34240(%r10)
	movl	$0, 34248(%r10)
	movw	%ax, 34256(%r10)
	movl	$0, 34252(%r10)
	movl	$0, 34428(%r10)
	movl	$0, 34424(%r10)
	movl	$0, 34352(%r10)
	movl	$0, 34268(%r10)
	movq	$0, 34260(%r10)
	movq	$0, 34272(%r10)
	movq	$0, 34280(%r10)
	movq	$0, 34368(%r10)
	movq	$0, 34360(%r10)
	movl	$0, 36136(%r10)
	movq	$0, 36096(%r10)
	testq	%rdi, %rdi
	je	.Lhrdbf_2881
	movq	36120(%r10), %rsi
	movq	%rbx, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2881
	movq	$0, 36104(%r10)
	movq	$0, 36120(%r10)
.Lhrdbf_2881:
	movq	36112(%r10), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_2884
	movq	36128(%r10), %rsi
	movq	%rbx, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_2884
	movq	$0, 36112(%r10)
	movq	$0, 36128(%r10)
.Lhrdbf_2884:
	addq	$1920, %r10
	cmpq	%r8, %r10
	jne	.Lhrdbf_2886
	movq	%r9, %rdi
	addl	$1, %ebp
	call .Lhrdbf_entry_hrdbf_file_close
	leaq	160912(%r10), %r8
	xorl	%edx, %edx
	cmpl	$8, %ebp
	jne	.Lhrdbf_2879
	xorl	%esi, %esi
	movl	$60, %eax
	movl	$1, %edi
	movq	%rsi, %rdx
	syscall
	.size	hrdbf_app_exit, .-hrdbf_app_exit
	.p2align 4
	.type	hrdbf_app_fail, @function
hrdbf_app_fail:
.Lhrdbf_entry_hrdbf_app_fail:
	xorl	%edx, %edx
	cmpb	$0, (%rdi)
	movq	%rdi, %rsi
	je	.Lhrdbf_2891
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_2892:
	addq	$1, %rdx
	cmpb	$0, (%rsi,%rdx)
	jne	.Lhrdbf_2892
.Lhrdbf_2891:
	movl	$1, %eax
	movl	$2, %edi
	syscall
	call .Lhrdbf_entry_hrdbf_app_exit
	.size	hrdbf_app_fail, .-hrdbf_app_fail
	.section	.rodata
	.align 8
.Lhrdbf_C110:
	.byte 104,98,99,58,32,68,66,70,32,110,97,118,105,103,97,116,105,111,110,44,32,97,114,101,97,47,108,111,99,107,32,111,114,32,111,114,100,101,114,32,99,104,97,110,103,101,115,32,105,110,115,105,100,101,32,99,97,108,108,98,97,99,107,32,97,114,101,32,117,110,115,117,112,112,111,114,116,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_app_no_callback.part.0, @function
hrdbf_app_no_callback.part.0:
.Lhrdbf_entry_hrdbf_app_no_callback.part.0:
	movl	$.Lhrdbf_C110, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_no_callback.part.0, .-hrdbf_app_no_callback.part.0
	.section	.rodata
	.align 8
.Lhrdbf_C111:
	.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,111,114,32,110,101,115,116,101,100,32,68,66,70,32,99,97,108,108,98,97,99,107,10,0
	.align 8
.Lhrdbf_C112:
	.byte 104,98,99,58,32,68,66,70,32,99,97,108,108,98,97,99,107,32,99,104,97,110,103,101,100,32,105,116,115,32,99,117,114,114,101,110,116,32,114,101,99,111,114,100,32,111,114,32,97,114,101,97,10,0
	.text
	.p2align 4
	.type	hrdbf_app_call_block, @function
hrdbf_app_call_block:
.Lhrdbf_entry_hrdbf_app_call_block:
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movl	hrdbf_wa_cur(%rip), %ebx
	movq	%rbx, %rbp
	imulq	$160912, %rbx, %rbx
	addq	$hrdbf_wa_tab, %rbx
	movq	24(%rbx), %r12
	testq	%rdi, %rdi
	je	.Lhrdbf_2897
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_2897
	movl	%esi, hrdbf_callback_mode(%rip)
	call	*%rdi
	cmpl	%ebp, hrdbf_wa_cur(%rip)
	movl	$0, hrdbf_callback_mode(%rip)
	jne	.Lhrdbf_2899
	cmpb	$0, 40(%rbx)
	je	.Lhrdbf_2899
	cmpq	%r12, 24(%rbx)
	jne	.Lhrdbf_2899
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
.Lhrdbf_2899:
	movl	$.Lhrdbf_C112, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2897:
	movl	$.Lhrdbf_C111, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_call_block, .-hrdbf_app_call_block
	.section	.rodata
	.align 8
.Lhrdbf_C113:
	.byte 104,98,99,58,32,68,66,70,32,109,97,120,105,109,117,109,32,56,32,105,110,100,101,120,32,98,97,103,115,32,112,101,114,32,97,114,101,97,10,0
	.text
	.p2align 4
	.type	hrdbf_app_new_order, @function
hrdbf_app_new_order:
.Lhrdbf_entry_hrdbf_app_new_order:
	movl	hrdbf_wa_cur(%rip), %ecx
	imulq	$160912, %rcx, %rcx
	movl	hrdbf_wa_tab+119220(%rcx), %eax
	cmpl	$8, %eax
	je	.Lhrdbf_2909
	leal	1(%rax), %edx
	movd	%eax, %xmm0
	movd	%edx, %xmm1
	movq	%rax, %rdx
	salq	$4, %rdx
	punpckldq	%xmm1, %xmm0
	movq	%xmm0, hrdbf_wa_tab+119216(%rcx)
	addq	%rax, %rdx
	salq	$9, %rdx
	leaq	(%rdx,%rcx), %rax
	leaq	8704(%rcx,%rdx), %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2907:
	movl	$0, hrdbf_wa_tab+49600(%rax)
	addq	$1088, %rax
	movl	$0, hrdbf_wa_tab+49056(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbf_2907
	ret
.Lhrdbf_2909:
	movl	$.Lhrdbf_C113, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_new_order, .-hrdbf_app_new_order
	.section	.rodata
	.align 8
.Lhrdbf_C114:
	.byte 104,98,99,58,32,79,114,100,83,99,111,112,101,32,99,104,97,114,97,99,116,101,114,32,98,111,117,110,100,32,114,101,113,117,105,114,101,115,32,99,104,97,114,97,99,116,101,114,32,107,101,121,32,97,110,100,32,97,116,32,109,111,115,116,32,50,53,53,32,98,121,116,101,115,10,0
	.align 8
.Lhrdbf_C115:
	.byte 104,98,99,58,32,79,114,100,83,99,111,112,101,32,99,111,100,101,112,97,103,101,32,99,111,110,118,101,114,115,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C116:
	.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,83,112,97,110,105,115,104,32,115,99,111,112,101,32,107,101,121,10,0
	.align 8
.Lhrdbf_C118:
	.byte 104,98,99,58,32,79,114,100,83,99,111,112,101,32,110,117,109,101,114,105,99,32,105,110,100,101,120,32,114,101,113,117,105,114,101,115,32,110,117,109,101,114,105,99,32,98,111,117,110,100,10,0
	.align 8
.Lhrdbf_C121:
	.byte 104,98,99,58,32,79,114,100,83,99,111,112,101,32,110,111,110,102,105,110,105,116,101,32,110,117,109,101,114,105,99,32,98,111,117,110,100,10,0
	.align 8
.Lhrdbf_C122:
	.byte 104,98,99,58,32,79,114,100,83,99,111,112,101,32,110,117,109,101,114,105,99,32,98,111,117,110,100,32,111,117,116,115,105,100,101,32,78,84,88,32,119,105,100,116,104,10,0
	.align 8
.Lhrdbf_C123:
	.byte 104,98,99,58,32,79,114,100,83,99,111,112,101,32,98,111,117,110,100,32,116,121,112,101,32,105,110,99,111,109,112,97,116,105,98,108,101,32,119,105,116,104,32,99,117,114,114,101,110,116,32,105,110,100,101,120,10,0
	.text
	.p2align 4
	.type	hrdbf_app_scope_encode, @function
hrdbf_app_scope_encode:
.Lhrdbf_entry_hrdbf_app_scope_encode:
	pushq	%r13
	movq	%rsi, %rcx
	pushq	%r12
	movzbl	%cl, %r9d
	pushq	%rbp
	leal	-2(%r9), %r10d
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$40, %rsp
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$160912, %rdi, %rsi
	movl	hrdbf_wa_tab+119216(%rsi), %r8d
	leaq	hrdbf_wa_tab(%rsi), %rbp
	movq	%r8, %rax
	salq	$4, %rax
	subq	%r8, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rsi,%rax), %rsi
	movzwl	34252(%rsi), %eax
	movzwl	34254(%rsi), %r12d
	movq	%rcx, (%rbx)
	movq	%rdx, 8(%rbx)
	movl	34352(%rsi), %r11d
	movl	%eax, 20(%rbx)
	movl	$0, 24(%rbx)
	andl	$-3, %r10d
	jne	.Lhrdbf_2911
	movq	%rax, %r13
	testq	%rdx, %rdx
	je	.Lhrdbf_3057
	movq	-8(%rdx), %r9
	cmpl	$8, %r11d
	je	.Lhrdbf_2918
	testl	%r11d, %r11d
	jne	.Lhrdbf_2914
	imulq	$10057, %rdi, %rcx
	leaq	4(%r12,%rcx), %rcx
	salq	$4, %rcx
	cmpb	$67, hrdbf_wa_tab+11(%rcx)
	jne	.Lhrdbf_2914
.Lhrdbf_2918:
	cmpq	$255, %r9
	ja	.Lhrdbf_2914
	cmpq	%r13, %r9
	movl	%r9d, 24(%rbx)
	cmovb	%r9d, %eax
	movl	%eax, 20(%rbx)
	movl	%eax, %esi
	testq	%r9, %r9
	je	.Lhrdbf_2923
	movq	%rbx, %rbp
	addq	%rdx, %r9
	movq	%rdx, %rax
	subq	%rdx, %rbp
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2924:
	movzbl	(%rax), %ecx
	movb	%cl, 283(%rbp,%rax)
	addq	$1, %rax
	cmpq	%r9, %rax
	jne	.Lhrdbf_2924
.Lhrdbf_2923:
	imulq	$160912, %rdi, %rax
	movl	hrdbf_wa_tab+156352(%rax), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_2985
	testl	%esi, %esi
	je	.Lhrdbf_2946
	movl	%esi, %eax
	movq	%rbx, %rsi
	leaq	(%rax,%rdx), %rcx
	subq	%rdx, %rsi
	movq	%rdx, %rax
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_2947:
	movzbl	(%rax), %edx
	movb	%dl, 28(%rsi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_2947
.Lhrdbf_2946:
	cmpl	$8, %r11d
	je	.Lhrdbf_2921
.Lhrdbf_2917:
	movdqa	.Lhrdbf_C117(%rip), %xmm0
	movups	%xmm0, (%rbx)
.Lhrdbf_2951:
	movl	$1, 16(%rbx)
	addq	$40, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2911:
	cmpl	$7, %r11d
	je	.Lhrdbf_3000
	cmpl	$2, %r11d
	je	.Lhrdbf_3000
	cmpl	$11, %r9d
	jne	.Lhrdbf_2975
	cmpl	$3, %r11d
	je	.Lhrdbf_2976
	testl	%r11d, %r11d
	jne	.Lhrdbf_2975
	imulq	$10057, %rdi, %rdi
	leaq	4(%r12,%rdi), %rax
	salq	$4, %rax
	cmpb	$68, hrdbf_wa_tab+11(%rax)
	jne	.Lhrdbf_2975
	testq	%rdx, %rdx
	jne	.Lhrdbf_2982
	movq	.Lhrdbf_C103(%rip), %rax
	movq	%rax, 28(%rbx)
	jmp	.Lhrdbf_2951
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3057:
	cmpl	$8, %r11d
	je	.Lhrdbf_2913
	testl	%r11d, %r11d
	jne	.Lhrdbf_2914
	imulq	$10057, %rdi, %rax
	leaq	4(%r12,%rax), %rax
	salq	$4, %rax
	cmpb	$67, hrdbf_wa_tab+11(%rax)
	jne	.Lhrdbf_2914
	movl	$0, 20(%rbx)
	movl	156352(%rbp), %eax
	testw	%r13w, %r13w
	jne	.Lhrdbf_2915
	testl	%eax, %eax
	je	.Lhrdbf_2917
.Lhrdbf_2916:
	movl	%r11d, %esi
.Lhrdbf_2920:
	imulq	$160912, %rdi, %rcx
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	leaq	hrdbf_wa_tab(%rcx), %r9
	jne	.Lhrdbf_3058
.Lhrdbf_2931:
	movl	$.Lhrdbf_C115, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3000:
	testl	%r9d, %r9d
	sete	%sil
	cmpl	$9, %r9d
	sete	%al
	orb	%al, %sil
	je	.Lhrdbf_2954
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rdx, %xmm0
.Lhrdbf_2955:
	movsd	.Lhrdbf_C119(%rip), %xmm1
	comisd	%xmm0, %xmm1
	jb	.Lhrdbf_2960
	comisd	.Lhrdbf_C120(%rip), %xmm0
	jb	.Lhrdbf_2960
	cmpl	$2, %r11d
	je	.Lhrdbf_3059
	imulq	$10057, %rdi, %rdi
	leaq	4(%r12,%rdi), %rax
	salq	$4, %rax
	movdqa	hrdbf_wa_tab(%rax), %xmm1
	xorl	%eax, %eax
	movaps	%xmm1, (%rsp)
	movw	%ax, 14(%rsp)
	testb	%sil, %sil
	jne	.Lhrdbf_3060
	cmpl	$12, %r9d
	je	.Lhrdbf_3061
	leaq	16(%rsp), %r12
	movq	%rsp, %rsi
	movq	%rsp, %rbp
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_write_number_double
.Lhrdbf_2971:
	testl	%eax, %eax
	jne	.Lhrdbf_2974
	leaq	28(%rbx), %rdx
	movq	%r12, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_nxnum_record
	testl	%eax, %eax
	jne	.Lhrdbf_2951
.Lhrdbf_2974:
	movl	$.Lhrdbf_C122, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2954:
	cmpl	$12, %r9d
	je	.Lhrdbf_3062
	cmpl	$5, %r9d
	jne	.Lhrdbf_2958
	movq	%rdx, %rax
	testq	%rcx, %rcx
	js	.Lhrdbf_3063
.Lhrdbf_2959:
	movq	%rcx, %r8
	movq	%rax, 8(%rbx)
	movq	%rax, %xmm0
	btrq	$63, %r8
	movq	%r8, (%rbx)
	jmp	.Lhrdbf_2955
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2913:
	movl	156352(%rbp), %eax
	movl	$0, 20(%rbx)
	xorl	%esi, %esi
	xorl	%r11d, %r11d
	testl	%eax, %eax
	jne	.Lhrdbf_2920
.Lhrdbf_2921:
	movq	%r8, %rax
	imulq	$160912, %rdi, %rdi
	salq	$4, %rax
	subq	%r8, %rax
	salq	$7, %rax
	addq	%rdi, %rax
	cmpl	$1, hrdbf_wa_tab+34372(%rax)
	jne	.Lhrdbf_2917
	movzbl	hrdbf_wa_tab+34380(%rax), %edx
	cmpb	$2, %dl
	jbe	.Lhrdbf_2917
	subl	$3, %edx
	cmpl	$2, %edx
	ja	.Lhrdbf_2949
	movl	20(%rbx), %esi
	testq	%rsi, %rsi
	je	.Lhrdbf_2917
	leaq	28(%rbx), %rax
	salq	$8, %rdx
	addq	%rax, %rsi
	leaq	hrdbf_es1_ranks(%rdx), %rcx
	jmp	.Lhrdbf_2950
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3064:
	movb	%dl, (%rax)
	addq	$1, %rax
	cmpq	%rsi, %rax
	je	.Lhrdbf_2917
.Lhrdbf_2950:
	movzbl	(%rax), %edx
	movzbl	(%rcx,%rdx), %edx
	cmpb	$-1, %dl
	jne	.Lhrdbf_3064
.Lhrdbf_2949:
	movl	$.Lhrdbf_C116, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2976:
	movl	%edx, %edi
	call .Lhrdbf_entry_hrdbf_local_cxjulian
	movabs	$-9223372036854775808, %rsi
	testl	%eax, %eax
	je	.Lhrdbf_2980
	pxor	%xmm2, %xmm2
	cvtsi2sdl	%eax, %xmm2
	movq	%xmm2, %rax
	movq	%rax, %rsi
	notq	%rsi
	testq	%rax, %rax
	js	.Lhrdbf_2980
	btcq	$63, %rax
	movq	%rax, %rsi
	.p2align 4
	.p2align 3
.Lhrdbf_2980:
	leaq	28(%rbx), %rax
	movl	$56, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2981:
	movq	%rsi, %rdx
	addq	$1, %rax
	shrq	%cl, %rdx
	subl	$8, %ecx
	movb	%dl, -1(%rax)
	cmpl	$-8, %ecx
	jne	.Lhrdbf_2981
	jmp	.Lhrdbf_2951
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2982:
	movl	%edx, %eax
	leaq	27(%rbx), %r8
	leaq	35(%rbx), %rdx
	movl	$3435973837, %edi
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_2983:
	movl	%eax, %ecx
	subq	$1, %rdx
	imulq	%rdi, %rcx
	shrq	$35, %rcx
	leal	(%rcx,%rcx,4), %esi
	addl	%esi, %esi
	subl	%esi, %eax
	addl	$48, %eax
	movb	%al, 1(%rdx)
	movl	%ecx, %eax
	cmpq	%rdx, %r8
	jne	.Lhrdbf_2983
	jmp	.Lhrdbf_2951
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3060:
	leaq	16(%rsp), %r12
	xorl	%ecx, %ecx
	movq	%rsp, %rsi
	movq	%rsp, %rbp
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_write_number_scaled
	jmp	.Lhrdbf_2971
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3058:
	movq	hrdbf_wa_tab(%rcx), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbf_2931
	cmpq	$31, 8(%r9)
	jbe	.Lhrdbf_2931
	movzbl	29(%rcx), %ecx
	subl	$1, %ecx
	cmpl	$2, %ecx
	ja	.Lhrdbf_2931
	movl	hrdbf_local_CSWTCH.1849(,%rcx,4), %ecx
	cmpl	$437, %eax
	je	.Lhrdbf_2928
	cmpl	$850, %eax
	je	.Lhrdbf_2929
	cmpl	$1252, %eax
	jne	.Lhrdbf_2931
	movl	$hrdbf_cp437, %r9d
	movl	$hrdbf_cp1252, %ebp
	cmpl	$437, %ecx
	jne	.Lhrdbf_3065
.Lhrdbf_2932:
	testq	%rdx, %rdx
	jne	.Lhrdbf_2934
	testl	%r11d, %r11d
	jne	.Lhrdbf_2931
.Lhrdbf_2934:
	leaq	28(%rbx), %r12
	leaq	(%rdx,%rsi), %r11
	subq	%rdx, %r12
	testq	%rsi, %rsi
	je	.Lhrdbf_2942
.Lhrdbf_2943:
	movzbl	(%rdx), %eax
	testb	%al, %al
	js	.Lhrdbf_2994
	movzbl	%al, %ecx
	movq	%rdx, %rsi
.Lhrdbf_2936:
	movzwl	%cx, %eax
	testl	%r10d, %r10d
	je	.Lhrdbf_2940
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2944:
	movb	%al, (%r12,%rsi)
	addq	$1, %rsi
	cmpq	%r11, %rsi
	je	.Lhrdbf_2942
	movzbl	(%rsi), %eax
	testb	%al, %al
	jns	.Lhrdbf_2944
.Lhrdbf_2935:
	movzwl	-256(%rbp,%rax,2), %ecx
	cmpw	$-1, %cx
	je	.Lhrdbf_2931
	movl	$128, %eax
	cmpw	$127, %cx
	ja	.Lhrdbf_2937
	jmp	.Lhrdbf_2936
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2939:
	addq	$1, %rax
	cmpq	$256, %rax
	je	.Lhrdbf_2931
.Lhrdbf_2937:
	cmpw	-256(%r9,%rax,2), %cx
	jne	.Lhrdbf_2939
	testl	%r10d, %r10d
	jne	.Lhrdbf_2944
.Lhrdbf_2940:
	addq	$1, %rsi
	cmpq	%r11, %rsi
	je	.Lhrdbf_2996
	movzbl	(%rsi), %eax
	testb	%al, %al
	jns	.Lhrdbf_2940
	jmp	.Lhrdbf_2935
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3059:
	pxor	%xmm1, %xmm1
	ucomisd	%xmm1, %xmm0
	jp	.Lhrdbf_3002
	movabs	$-9223372036854775808, %rsi
	jne	.Lhrdbf_3002
.Lhrdbf_2967:
	leaq	28(%rbx), %rax
	movl	$56, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_2968:
	movq	%rsi, %rdx
	addq	$1, %rax
	shrq	%cl, %rdx
	subl	$8, %ecx
	movb	%dl, -1(%rax)
	cmpl	$-8, %ecx
	jne	.Lhrdbf_2968
	jmp	.Lhrdbf_2951
.Lhrdbf_3063:
	movq	(%rdx), %rax
	jmp	.Lhrdbf_2959
.Lhrdbf_3002:
	movq	%xmm0, %rax
	movq	%rax, %rsi
	notq	%rsi
	testq	%rax, %rax
	js	.Lhrdbf_2967
	btcq	$63, %rax
	movq	%rax, %rsi
	jmp	.Lhrdbf_2967
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2942:
	movq	%r8, %rax
	imulq	$160912, %rdi, %rdx
	salq	$4, %rax
	subq	%r8, %rax
	salq	$7, %rax
	movl	hrdbf_wa_tab+34352(%rax,%rdx), %r11d
	jmp	.Lhrdbf_2946
.Lhrdbf_3061:
	leaq	16(%rsp), %r12
	movzbl	%ch, %ecx
	movq	%rsp, %rsi
	movq	%rsp, %rbp
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_write_number_scaled
	jmp	.Lhrdbf_2971
.Lhrdbf_3062:
	movzbl	%ch, %ebp
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rdx, %xmm0
	leal	-1(%rbp), %eax
	testl	%ebp, %ebp
	je	.Lhrdbf_2955
	movsd	.Lhrdbf_C0(%rip), %xmm1
	testb	$1, %bpl
	je	.Lhrdbf_2957
	divsd	%xmm1, %xmm0
	leal	-2(%rbp), %eax
	cmpl	$1, %ebp
	je	.Lhrdbf_2955
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_2957:
	subl	$2, %eax
	divsd	%xmm1, %xmm0
	divsd	%xmm1, %xmm0
	cmpl	$-1, %eax
	jne	.Lhrdbf_2957
	jmp	.Lhrdbf_2955
.Lhrdbf_2994:
	movq	%rdx, %rsi
	jmp	.Lhrdbf_2935
.Lhrdbf_2928:
	cmpl	$437, %ecx
	je	.Lhrdbf_2992
	movl	$hrdbf_cp850, %r9d
	movl	$hrdbf_cp437, %ebp
	cmpl	$850, %ecx
	je	.Lhrdbf_2932
	cmpl	$1252, %ecx
	jne	.Lhrdbf_2931
	movl	$hrdbf_cp1252, %r9d
	jmp	.Lhrdbf_2932
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2929:
	cmpl	$437, %ecx
	je	.Lhrdbf_2986
	movl	$hrdbf_cp850, %r9d
	movq	%r9, %rbp
	cmpl	$850, %ecx
	je	.Lhrdbf_2932
	movl	$hrdbf_cp1252, %r9d
	cmpl	$1252, %ecx
	je	.Lhrdbf_2932
	jmp	.Lhrdbf_2931
	.p2align 4,,10
	.p2align 3
.Lhrdbf_2996:
	movl	$1, %r10d
	jmp	.Lhrdbf_2943
.Lhrdbf_3065:
	cmpl	$850, %ecx
	jne	.Lhrdbf_3066
	movl	$hrdbf_cp850, %r9d
	jmp	.Lhrdbf_2932
.Lhrdbf_2992:
	movl	$hrdbf_cp437, %r9d
	movq	%r9, %rbp
	jmp	.Lhrdbf_2932
.Lhrdbf_2986:
	movl	$hrdbf_cp437, %r9d
	movl	$hrdbf_cp850, %ebp
	jmp	.Lhrdbf_2932
.Lhrdbf_2915:
	testl	%eax, %eax
	je	.Lhrdbf_2917
	jmp	.Lhrdbf_2916
.Lhrdbf_2975:
	movl	$.Lhrdbf_C123, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2914:
	movl	$.Lhrdbf_C114, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2985:
	movl	%esi, %r11d
	jmp	.Lhrdbf_2916
.Lhrdbf_2960:
	movl	$.Lhrdbf_C121, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_2958:
	movl	$.Lhrdbf_C118, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3066:
	cmpl	$1252, %ecx
	jne	.Lhrdbf_2931
	movl	$hrdbf_cp1252, %r9d
	movq	%r9, %rbp
	jmp	.Lhrdbf_2932
	.size	hrdbf_app_scope_encode, .-hrdbf_app_scope_encode
	.section	.rodata
	.align 8
.Lhrdbf_C124:
	.byte 104,98,99,58,32,68,66,70,32,114,101,99,111,114,100,32,109,117,116,97,116,105,111,110,47,109,97,105,110,116,101,110,97,110,99,101,32,119,105,116,104,32,99,117,115,116,111,109,32,116,97,103,115,32,105,115,32,110,111,116,32,121,101,116,32,115,117,112,112,111,114,116,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_app_guard_custom_write, @function
hrdbf_app_guard_custom_write:
.Lhrdbf_entry_hrdbf_app_guard_custom_write:
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$160912, %rsi, %rsi
	addq	$hrdbf_wa_tab, %rsi
	movl	119220(%rsi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_3067
	movq	%rax, %rdi
	salq	$4, %rdi
	subq	%rax, %rdi
	salq	$7, %rdi
	addq	%rsi, %rdi
	.p2align 4
	.p2align 3
.Lhrdbf_3073:
	movl	36140(%rsi), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_3069
	movl	36096(%rsi), %ecx
	cmpl	$1, %ecx
	je	.Lhrdbf_3070
	movq	%rsi, %rax
	xorl	%edx, %edx
	testl	%ecx, %ecx
	jne	.Lhrdbf_3071
	jmp	.Lhrdbf_3069
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3081:
	addl	$1, %edx
	addq	$208, %rax
	cmpl	%edx, %ecx
	je	.Lhrdbf_3069
.Lhrdbf_3071:
	movl	34472(%rax), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_3081
.Lhrdbf_3072:
	movl	$.Lhrdbf_C124, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3070:
	movl	34264(%rsi), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_3072
	.p2align 4
	.p2align 3
.Lhrdbf_3069:
	addq	$1920, %rsi
	cmpq	%rdi, %rsi
	jne	.Lhrdbf_3073
.Lhrdbf_3067:
	ret
	.size	hrdbf_app_guard_custom_write, .-hrdbf_app_guard_custom_write
	.section	.rodata
	.align 8
.Lhrdbf_C125:
	.byte 104,98,99,58,32,68,66,70,32,114,101,99,111,114,100,32,109,117,116,97,116,105,111,110,32,111,110,32,97,32,116,97,98,108,101,32,119,105,116,104,32,97,32,109,111,100,105,102,105,99,97,116,105,111,110,32,115,116,97,109,112,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,10,0
	.align 8
.Lhrdbf_C126:
	.byte 104,98,99,58,32,68,66,70,32,114,101,99,111,114,100,32,109,117,116,97,116,105,111,110,32,111,110,32,97,32,116,97,98,108,101,32,119,105,116,104,32,97,32,102,111,117,114,45,98,121,116,101,32,109,101,109,111,32,112,111,105,110,116,101,114,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,10,0
	.text
	.p2align 4
	.type	hrdbf_app_guard_record_layout, @function
hrdbf_app_guard_record_layout:
.Lhrdbf_entry_hrdbf_app_guard_record_layout:
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$160912, %rsi, %rax
	movzwl	hrdbf_wa_tab+36(%rax), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_3082
	imulq	$10057, %rsi, %r8
	leal	-1(%rcx), %edi
	leaq	hrdbf_wa_tab+75(%rax), %rdx
	leaq	(%r8,%rdi), %rcx
	salq	$4, %rcx
	addq	$hrdbf_wa_tab+91, %rcx
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_3085:
	cmpb	$61, (%rdx)
	je	.Lhrdbf_3093
	addq	$16, %rdx
	cmpq	%rcx, %rdx
	jne	.Lhrdbf_3085
	imulq	$160912, %rsi, %rsi
	leaq	1(%r8,%rdi), %rdx
	salq	$4, %rdx
	jmp	.Lhrdbf_3087
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3086:
	addq	$16, %rax
	cmpq	%rdx, %rax
	je	.Lhrdbf_3082
.Lhrdbf_3087:
	cmpb	$77, hrdbf_wa_tab+75(%rax)
	jne	.Lhrdbf_3086
	cmpb	$4, hrdbf_wa_tab+76(%rax)
	jne	.Lhrdbf_3086
	movq	hrdbf_wa_tab(%rsi), %rcx
	cmpb	$-11, (%rcx)
	je	.Lhrdbf_3086
	movl	$.Lhrdbf_C126, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3082:
	ret
.Lhrdbf_3093:
	movl	$.Lhrdbf_C125, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_guard_record_layout, .-hrdbf_app_guard_record_layout
	.section	.rodata
	.align 8
.Lhrdbf_C127:
	.byte 104,98,99,58,32,68,66,70,32,105,109,112,111,114,116,32,115,110,97,112,115,104,111,116,32,114,101,108,101,97,115,101,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_transfer_release.part.0, @function
hrdbf_transfer_release.part.0:
.Lhrdbf_entry_hrdbf_transfer_release.part.0:
	movl	$.Lhrdbf_C127, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_transfer_release.part.0, .-hrdbf_transfer_release.part.0
	.p2align 4
	.type	hrdbf_csv_reserve, @function
hrdbf_csv_reserve:
.Lhrdbf_entry_hrdbf_csv_reserve:
	movq	8(%rdi), %rax
	movl	$1073741824, %edx
	subq	%rax, %rdx
	cmpq	%rsi, %rdx
	jb	.Lhrdbf_3118
	pushq	%r12
	addq	%rsi, %rax
	pushq	%rbp
	movq	%rdi, %rbp
	pushq	%rbx
	movq	16(%rdi), %rbx
	cmpq	%rax, %rbx
	jnb	.Lhrdbf_3098
	testq	%rbx, %rbx
	jne	.Lhrdbf_3101
	movl	$4096, %ebx
	cmpq	$4096, %rax
	jbe	.Lhrdbf_3100
	.p2align 3
	.p2align 4
	.p2align 3
.Lhrdbf_3101:
	addq	%rbx, %rbx
	cmpq	%rax, %rbx
	jb	.Lhrdbf_3101
.Lhrdbf_3100:
	movl	$9, %r12d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$3, %edx
	movl	$34, %r10d
	movq	$-1, %r8
	movq	%r12, %rax
	movq	%rbx, %rsi
	syscall
	movq	%rax, %r12
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_3102
	testq	%r12, %r12
	je	.Lhrdbf_3102
	cmpq	$0, 8(%rbp)
	je	.Lhrdbf_3103
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_3104:
	movq	0(%rbp), %rdx
	movzbl	(%rdx,%rax), %edx
	movb	%dl, (%r12,%rax)
	addq	$1, %rax
	cmpq	8(%rbp), %rax
	jb	.Lhrdbf_3104
.Lhrdbf_3103:
	movq	0(%rbp), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_3105
	movq	16(%rbp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_3119
.Lhrdbf_3105:
	movq	%r12, 0(%rbp)
	movq	%rbx, 16(%rbp)
.Lhrdbf_3098:
	popq	%rbx
	movl	$1, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3102:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3118:
	xorl	%eax, %eax
	ret
.Lhrdbf_3119:
	call .Lhrdbf_entry_hrdbf_transfer_release.part.0
	.size	hrdbf_csv_reserve, .-hrdbf_csv_reserve
	.section	.rodata
.Lhrdbf_C129:
	.byte 104,98,99,58,32,68,66,70,32,99,111,109,109,105,116,32,103,117,97,114,100,32,102,97,105,108,101,100,10,0
.Lhrdbf_C130:
	.byte 104,98,99,58,32,68,66,70,32,99,111,109,109,105,116,32,102,108,117,115,104,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_app_commit_current, @function
hrdbf_app_commit_current:
.Lhrdbf_entry_hrdbf_app_commit_current:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$56, %rsp
	movl	hrdbf_wa_cur(%rip), %r14d
	imulq	$160912, %r14, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.Lhrdbf_3120
	leaq	hrdbf_wa_tab(%rdx), %r10
	movq	%r14, %rax
	movl	34028(%r10), %ecx
	movl	34020(%r10), %edx
	movl	%ecx, 4(%rsp)
	testl	%ecx, %ecx
	jne	.Lhrdbf_3122
	cmpl	$4, %edx
	jne	.Lhrdbf_3120
.Lhrdbf_3123:
	movl	%eax, %ebx
	imulq	$160912, %rbx, %rbx
	movl	hrdbf_wa_tab+119220(%rbx), %esi
	leaq	hrdbf_wa_tab(%rbx), %r15
	testl	%esi, %esi
	je	.Lhrdbf_3142
	movq	%r10, 8(%rsp)
	leaq	hrdbf_wa_tab+34224(%rbx), %r12
	movl	$1, %r13d
	xorl	%ebp, %ebp
	addq	$hrdbf_wa_tab+123576, %rbx
	.p2align 4
	.p2align 3
.Lhrdbf_3127:
	movq	%rbx, %rsi
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrntx_file_flush
	testl	%eax, %eax
	sete	%al
	addl	$1, %ebp
	addq	$1920, %r12
	addq	$4096, %rbx
	movzbl	%al, %eax
	andl	%eax, %r13d
	cmpl	119220(%r15), %ebp
	jb	.Lhrdbf_3127
	movq	8(%rsp), %r10
.Lhrdbf_3126:
	imulq	$160912, %r14, %rax
	cmpb	$0, hrdbf_wa_tab+34056(%rax)
	leaq	hrdbf_wa_tab(%rax), %r8
	je	.Lhrdbf_3128
	movl	$74, %r9d
	.p2align 4
	.p2align 3
.Lhrdbf_3129:
	xorl	%esi, %esi
	movq	34048(%r8), %rdi
	movq	%r9, %rax
	movq	%rsi, %rdx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3129
	notq	%rax
	shrq	$63, %rax
	andl	%eax, %r13d
.Lhrdbf_3128:
	imulq	$160912, %r14, %r8
	movl	$74, %r9d
	addq	$hrdbf_wa_tab, %r8
	.p2align 4
	.p2align 3
.Lhrdbf_3130:
	xorl	%esi, %esi
	movq	34032(%r8), %rdi
	movq	%r9, %rax
	movq	%rsi, %rdx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3130
	notq	%rax
	shrq	$63, %rax
	andl	%eax, %r13d
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rcx
	movq	%rax, %rdx
	movl	hrdbf_wa_tab+119220(%rcx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_3131
	xorl	%r14d, %r14d
	xorl	%r12d, %r12d
	movl	$257, %ebx
	movl	$74, %ebp
	movq	$-100, %r9
	movq	%r10, %r15
	.p2align 4
	.p2align 3
.Lhrdbf_3135:
	imulq	$160912, %rax, %rax
	movq	%r12, %rcx
	salq	$12, %rcx
	cmpq	$0, hrdbf_wa_tab+36104(%rax,%r14)
	leaq	hrdbf_wa_tab+123576(%rax,%rcx), %rsi
	je	.Lhrdbf_3132
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.Lhrdbf_3133:
	movq	%rbx, %rax
	movq	%r9, %rdi
	movl	$524290, %edx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3133
	testq	%rax, %rax
	js	.Lhrdbf_3143
	xorl	%edx, %edx
	movq	%rax, %rdi
	.p2align 4
	.p2align 3
.Lhrdbf_3134:
	movq	%rbp, %rax
	movq	%rdx, %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3134
	movq	%rax, %r10
	movl	$3, %eax
	syscall
	orq	%rax, %r10
	movl	hrdbf_wa_cur(%rip), %edx
	notq	%r10
	shrq	$63, %r10
	andl	%r10d, %r13d
.Lhrdbf_3132:
	movl	%edx, %eax
	addq	$1, %r12
	addq	$1920, %r14
	imulq	$160912, %rax, %rcx
	cmpl	%r12d, hrdbf_wa_tab+119220(%rcx)
	ja	.Lhrdbf_3135
	movq	%r15, %r10
.Lhrdbf_3131:
	movl	4(%rsp), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_3136
.Lhrdbf_3139:
	testl	%r13d, %r13d
	je	.Lhrdbf_3137
.Lhrdbf_3120:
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
.Lhrdbf_3122:
	movl	$0, 4(%rsp)
	cmpl	$3, %edx
	jne	.Lhrdbf_3123
	movl	34024(%r10), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_3123
	pxor	%xmm0, %xmm0
	movq	34032(%r10), %r9
	leal	37(%rdi), %esi
	leaq	16(%rsp), %rdx
	movaps	%xmm0, 16(%rsp)
	movl	$1, %r8d
	movslq	%esi, %rsi
	movaps	%xmm0, 32(%rsp)
	movdqa	.Lhrdbf_C128(%rip), %xmm0
	movq	%r9, %rdi
	movw	%r8w, 16(%rsp)
	movl	$72, %r8d
	movups	%xmm0, 24(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3124:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3124
	testq	%rax, %rax
	js	.Lhrdbf_3125
	movl	$1, 4(%rsp)
	movl	hrdbf_wa_cur(%rip), %eax
	jmp	.Lhrdbf_3123
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3143:
	movl	hrdbf_wa_cur(%rip), %edx
	xorl	%r13d, %r13d
	jmp	.Lhrdbf_3132
.Lhrdbf_3136:
	pxor	%xmm0, %xmm0
	movl	$2, %eax
	leaq	16(%rsp), %rdx
	movq	34032(%r10), %rdi
	movaps	%xmm0, 16(%rsp)
	movl	$72, %r8d
	movl	$37, %esi
	movaps	%xmm0, 32(%rsp)
	movdqa	.Lhrdbf_C128(%rip), %xmm0
	movw	%ax, 16(%rsp)
	movups	%xmm0, 24(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3138:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3138
	testq	%rax, %rax
	jns	.Lhrdbf_3139
.Lhrdbf_3137:
	movl	$.Lhrdbf_C130, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3142:
	movl	$1, %r13d
	jmp	.Lhrdbf_3126
.Lhrdbf_3125:
	movl	$.Lhrdbf_C129, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_commit_current, .-hrdbf_app_commit_current
	.section	.rodata
.Lhrdbf_C132:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,108,117,115,104,32,102,97,105,108,101,100,10,0
.Lhrdbf_C133:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_app_close_orders, @function
hrdbf_app_close_orders:
.Lhrdbf_entry_hrdbf_app_close_orders:
	pushq	%r15
	movl	%edi, %r15d
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %r13
	movq	%rax, (%rsp)
	cmpl	hrdbf_wa_tab+119220(%r13), %edi
	jnb	.Lhrdbf_3168
	leaq	hrdbf_wa_tab(%r13), %rax
	movl	%edi, %edx
	movl	%edi, %ebx
	movl	$1, 156348(%rax)
	movq	%rdx, %rax
	salq	$12, %rdx
	negq	%rax
	leaq	hrdbf_wa_tab+123576(%r13,%rdx), %r12
	movq	%rax, %rcx
	andl	$8704, %eax
	andl	$1920, %ecx
	leaq	8704(%r13,%rax), %r14
	leaq	hrdbf_wa_tab+34224(%r13,%rcx), %rbp
	.p2align 4
	.p2align 3
.Lhrdbf_3167:
	movq	%r12, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_flush
	testl	%eax, %eax
	jne	.Lhrdbf_3173
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbf_3174
	movl	%ebx, %eax
	salq	$12, %rax
	movb	$0, hrdbf_wa_tab+123576(%r13,%rax)
	leaq	-8704(%r14), %rax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_3166:
	movl	$0, hrdbf_wa_tab+49600(%rax)
	addq	$1088, %rax
	movl	$0, hrdbf_wa_tab+49056(%rax)
	cmpq	%r14, %rax
	jne	.Lhrdbf_3166
	addl	$1, %ebx
	addq	$1920, %rbp
	addq	$4096, %r12
	addq	$8704, %r14
	cmpl	hrdbf_wa_tab+119220(%r13), %ebx
	jb	.Lhrdbf_3167
.Lhrdbf_3168:
	imulq	$160912, (%rsp), %rax
	movl	%r15d, hrdbf_wa_tab+119220(%rax)
	movl	$0, hrdbf_wa_tab+119216(%rax)
	movl	$0, hrdbf_wa_tab+119236(%rax)
	movq	$0, hrdbf_wa_tab+119224(%rax)
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_3173:
	movl	$.Lhrdbf_C132, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3174:
	movl	$.Lhrdbf_C133, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_close_orders, .-hrdbf_app_close_orders
	.section	.rodata
	.align 8
.Lhrdbf_C134:
	.byte 104,98,99,58,32,68,66,70,32,105,109,112,111,114,116,32,119,114,105,116,101,32,102,97,105,108,101,100,59,32,114,101,115,116,111,114,101,32,98,97,99,107,117,112,10,0
	.text
	.p2align 4
	.type	hrdbf_transfer_publish.isra.0, @function
hrdbf_transfer_publish.isra.0:
.Lhrdbf_entry_hrdbf_transfer_publish.isra.0:
	pushq	%r13
	movl	%ecx, %r13d
	pushq	%r12
	movq	%rsi, %r12
	pushq	%rbp
	movq	%rdx, %rbp
	pushq	%rbx
	movq	%rdi, %rbx
	call .Lhrdbf_entry_hrdbf_file_replace_image
	testl	%eax, %eax
	je	.Lhrdbf_3176
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r12, %rdi
	movq	%rbp, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_3178
	movl	$.Lhrdbf_C134, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3176:
	movq	32960(%rbx), %rdi
	movq	32968(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_3178
	movl	%r13d, %eax
	movq	%r12, 32960(%rbx)
	movq	%rax, 24(%rbx)
	xorl	%eax, %eax
	movw	%ax, 38(%rbx)
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rbp, 32968(%rbx)
	imulq	$160912, %rax, %rax
	movq	%r12, (%rbx)
	movq	%rbp, 8(%rbx)
	movl	%r13d, 16(%rbx)
	movl	$0, hrdbf_wa_tab+119232(%rax)
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
.Lhrdbf_3178:
	call .Lhrdbf_entry_hrdbf_transfer_release.part.0
	.size	hrdbf_transfer_publish.isra.0, .-hrdbf_transfer_publish.isra.0
	.p2align 4
	.type	hrdbf_app_import_text_impl, @function
hrdbf_app_import_text_impl:
.Lhrdbf_entry_hrdbf_app_import_text_impl:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$5384, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	movl	%ecx, 20(%rsp)
	movq	%r8, 8(%rsp)
	testl	%eax, %eax
	jne	.Lhrdbf_3205
	movl	hrdbf_wa_cur(%rip), %r15d
	movq	%rdi, %rbx
	movq	%rsi, %rbp
	xorl	%esi, %esi
	movl	%edx, %r12d
	imulq	$160912, %r15, %rax
	leaq	hrdbf_wa_tab(%rax), %r13
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrdbf_transfer_plain_profile
	testl	%eax, %eax
	je	.Lhrdbf_3205
	movl	34028(%r13), %eax
	testl	%eax, %eax
	je	.Lhrdbf_3205
	cmpl	$1, 34020(%r13)
	jne	.Lhrdbf_3205
	movl	156344(%r13), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_3205
	movl	119220(%r13), %r14d
	testl	%r14d, %r14d
	jne	.Lhrdbf_3205
	movl	156348(%r13), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbf_3205
	movq	156800(%r13), %rax
	movq	%rax, 80(%rsp)
	testq	%rax, %rax
	jne	.Lhrdbf_3205
	movl	156476(%r13), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbf_3205
	call .Lhrdbf_entry_hrdbf_app_has_unopened_sibling
	movl	%eax, 88(%rsp)
	testl	%eax, %eax
	jne	.Lhrdbf_3205
	leaq	0(,%r15,4), %rcx
	movq	%r13, %rdx
	leaq	hrdbf_wa_tab(%rcx), %rax
	addq	$hrdbf_wa_tab+1287296, %rcx
	.p2align 4
	.p2align 3
.Lhrdbf_3184:
	movl	156640(%rdx), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_3205
	movl	156640(%rax), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_3205
	addq	$160912, %rax
	addq	$4, %rdx
	cmpq	%rcx, %rax
	jne	.Lhrdbf_3184
	movq	8(%rsp), %rdi
	movl	%esi, 168(%rsp)
	call .Lhrdbf_entry_hrdbf_transfer_options_ok
	testl	%eax, %eax
	je	.Lhrdbf_3205
	movq	8(%rsp), %rdi
	leaq	752(%rsp), %rdx
	movq	%r13, %rsi
	call .Lhrdbf_entry_hrdbf_transfer_project
	testl	%eax, %eax
	je	.Lhrdbf_3205
	movl	20(%rsp), %r8d
	movq	%rbp, %rsi
	movl	%r12d, %edx
	movq	%rbx, %rdi
	leaq	1280(%rsp), %r14
	movq	%r14, %rcx
	call .Lhrdbf_entry_hrdbf_text_path
	movl	%eax, %ebp
	testl	%eax, %eax
	je	.Lhrdbf_3205
	movl	1264(%rsp), %eax
	movl	%eax, 40(%rsp)
	movl	%eax, 44(%rsp)
	testl	%eax, %eax
	jne	.Lhrdbf_3186
	imulq	$160912, %r15, %rax
	movzwl	hrdbf_wa_tab+36(%rax), %eax
	movl	%eax, 44(%rsp)
.Lhrdbf_3186:
	movl	$526336, %esi
	.p2align 4
	.p2align 3
.Lhrdbf_3187:
	movl	$2, %eax
	movq	%r14, %rdi
	xorl	%edx, %edx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3187
	movq	%rax, %rbx
	testq	%rax, %rax
	js	.Lhrdbf_3205
	movl	$5, %eax
	movq	%rbx, %rdi
	leaq	496(%rsp), %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_3518
	movq	520(%rsp), %rax
	andl	$61440, %eax
	cmpq	$32768, %rax
	je	.Lhrdbf_3190
	xorl	%esi, %esi
	movl	$3, %eax
	movq	%rsi, %rdx
	syscall
	.p2align 4
	.p2align 3
.Lhrdbf_3205:
	xorl	%eax, %eax
.Lhrdbf_3180:
	addq	$5384, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3190:
	movl	$73, %eax
	movl	$6, %esi
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_3518
	movl	$8, %r8d
	xorl	%esi, %esi
	movl	$2, %edx
	movq	%r8, %rax
	syscall
	movq	%rax, 72(%rsp)
	movq	%rax, %r12
	movq	%rax, %r14
	cmpq	$1073741824, %rax
	ja	.Lhrdbf_3522
	xorl	%esi, %esi
	movq	%r8, %rax
	movq	%rsi, %rdx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_3523
	testq	%r12, %r12
	je	.Lhrdbf_3317
	movl	$34, %r10d
	xorl	%r9d, %r9d
	movl	$9, %eax
	xorl	%edi, %edi
	movq	$-1, %r8
	movq	%r12, %rsi
	movl	$3, %edx
	syscall
	movq	%rax, %rsi
	movq	%rax, %r8
	addq	$4095, %rax
	cmpq	$4094, %rax
	ja	.Lhrdbf_3524
.Lhrdbf_3196:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
	syscall
	jmp	.Lhrdbf_3205
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3518:
	movl	$3, %eax
	xorl	%esi, %esi
	syscall
	jmp	.Lhrdbf_3205
.Lhrdbf_3522:
	movl	$3, %eax
	movq	%rsi, %rdx
	syscall
	jmp	.Lhrdbf_3205
.Lhrdbf_3317:
	movq	$0, 24(%rsp)
.Lhrdbf_3195:
	movq	%rbx, %rdi
	.p2align 4
	.p2align 3
.Lhrdbf_3200:
	xorl	%eax, %eax
	leaq	200(%rsp), %rsi
	movl	$1, %edx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3200
	movq	%rdi, %rbx
	movq	%rax, %r8
	testq	%rax, %rax
	je	.Lhrdbf_3201
	xorl	%esi, %esi
	movl	$3, %eax
	movq	%rsi, %rdx
	syscall
.Lhrdbf_3191:
	movq	24(%rsp), %r8
	testq	%r8, %r8
	je	.Lhrdbf_3205
	movq	72(%rsp), %r14
.Lhrdbf_3204:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r8, %rdi
	movq	%r14, %rsi
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_3205
.Lhrdbf_3304:
	call .Lhrdbf_entry_hrdbf_transfer_release.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3523:
	movl	$3, %eax
	syscall
	jmp	.Lhrdbf_3205
.Lhrdbf_3201:
	movl	$8, %eax
	movl	$2, %edx
	movq	%r8, %rsi
	syscall
	cmpq	%rax, %r12
	movl	$3, %eax
	je	.Lhrdbf_3525
	movq	%rbx, %rdi
	movq	%r8, %rsi
	movq	%r8, %rdx
	syscall
	jmp	.Lhrdbf_3191
.Lhrdbf_3524:
	movq	%rsi, 24(%rsp)
	xorl	%r10d, %r10d
	testq	%rsi, %rsi
	je	.Lhrdbf_3196
	movq	%rbx, %rdi
	movq	%rsi, %rbx
	.p2align 4
	.p2align 3
.Lhrdbf_3197:
	movq	%r12, %rdx
	leaq	(%r8,%r10), %rsi
	movq	%r9, %rax
	subq	%r10, %rdx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3198
	testq	%rax, %rax
	jle	.Lhrdbf_3199
	cmpq	%rax, %rdx
	jb	.Lhrdbf_3199
	addq	%rax, %r10
.Lhrdbf_3198:
	cmpq	%r12, %r10
	jb	.Lhrdbf_3197
	movq	%rdi, %rbx
	jmp	.Lhrdbf_3195
.Lhrdbf_3199:
	xorl	%edx, %edx
	movq	%rbx, %r8
	movl	$3, %eax
	movq	%rdx, %rsi
	syscall
	jmp	.Lhrdbf_3204
.Lhrdbf_3525:
	movq	%r8, %rdx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_3191
	cmpq	$2, 72(%rsp)
	jbe	.Lhrdbf_3206
	movq	24(%rsp), %rax
	cmpb	$-17, (%rax)
	je	.Lhrdbf_3526
.Lhrdbf_3208:
	movq	72(%rsp), %rax
	movq	24(%rsp), %rbx
	leaq	-1(%rax), %r12
	cmpb	$26, -1(%rbx,%rax)
	cmovne	%rax, %r12
.Lhrdbf_3210:
	imulq	$160912, %r15, %rax
	movzwl	hrdbf_wa_tab+34(%rax), %edx
	movl	hrdbf_wa_tab+16(%rax), %ebx
	imulq	%rdx, %rbx
	movzwl	hrdbf_wa_tab+32(%rax), %edx
	addq	%rdx, %rbx
	cmpq	%rbx, hrdbf_wa_tab+32968(%rax)
	jb	.Lhrdbf_3323
	movq	%rbx, %rsi
	pxor	%xmm0, %xmm0
	leaq	208(%rsp), %rdi
	movq	$0, 208(%rsp)
	movq	hrdbf_wa_tab+32960(%rax), %rbp
	movups	%xmm0, 216(%rsp)
	call .Lhrdbf_entry_hrdbf_csv_reserve
	movq	208(%rsp), %rsi
	movq	224(%rsp), %rcx
	movq	%rsi, 48(%rsp)
	movq	%rcx, 64(%rsp)
	testl	%eax, %eax
	je	.Lhrdbf_3324
	movq	216(%rsp), %rcx
	movq	%rcx, %rdi
	testq	%rbx, %rbx
	je	.Lhrdbf_3211
	xorl	%eax, %eax
	addq	%rsi, %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_3212:
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, (%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.Lhrdbf_3212
	movq	%rdi, %rax
	addq	%rbx, %rax
	movq	%rax, %rdi
.Lhrdbf_3211:
	imulq	$10057, %r15, %r8
	xorl	%ecx, %ecx
	movl	$0, 172(%rsp)
	movabs	$17592186053632, %rbp
	imulq	$160912, %r15, %rax
	movl	$0, 92(%rsp)
	movq	%rdi, %r9
	movq	$0, 160(%rsp)
	movq	%r15, 128(%rsp)
	movq	%r8, %r14
	leaq	hrdbf_wa_tab(%rax), %rbx
.Lhrdbf_3300:
	movl	16(%rbx), %eax
	movl	92(%rsp), %esi
	movq	%rcx, 32(%rsp)
	notl	%eax
	cmpl	%esi, %eax
	je	.Lhrdbf_3521
	movzwl	34(%rbx), %eax
	leaq	208(%rsp), %rdi
	movq	%r9, 216(%rsp)
	leaq	1(%rax), %rsi
	movq	48(%rsp), %rax
	movq	%rax, 208(%rsp)
	movq	64(%rsp), %rax
	movq	%rax, 224(%rsp)
	call .Lhrdbf_entry_hrdbf_csv_reserve
	movq	224(%rsp), %rsi
	movq	216(%rsp), %r9
	movl	%eax, %r15d
	movq	208(%rsp), %rax
	movq	%rsi, 64(%rsp)
	movq	%rax, 48(%rsp)
	testl	%r15d, %r15d
	je	.Lhrdbf_3521
	addq	%r9, %rax
	movq	32(%rsp), %rcx
	movq	%rax, 104(%rsp)
	xorl	%eax, %eax
	cmpw	$0, 34(%rbx)
	movq	104(%rsp), %rsi
	je	.Lhrdbf_3216
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_3214:
	movb	$32, (%rsi,%rax)
	movzwl	34(%rbx), %edx
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.Lhrdbf_3214
.Lhrdbf_3216:
	leaq	752(%rsp), %rax
	movq	%r9, 144(%rsp)
	xorl	%r8d, %r8d
	movl	44(%rsp), %r11d
	movq	%rax, 56(%rsp)
	leaq	4(%r14), %rax
	movq	%rax, 32(%rsp)
	movq	%rbx, 152(%rsp)
	movl	%r15d, 136(%rsp)
	movl	%r8d, %r15d
.Lhrdbf_3215:
	cmpl	%r11d, %r15d
	je	.Lhrdbf_3527
	movl	40(%rsp), %r8d
	leal	1(%r15), %ebx
	testl	%r8d, %r8d
	je	.Lhrdbf_3217
	movq	56(%rsp), %rax
	movzwl	(%rax), %r15d
	subl	$1, %r15d
.Lhrdbf_3217:
	movq	32(%rsp), %rax
	movl	20(%rsp), %edi
	leaq	(%rax,%r15), %rsi
	salq	$4, %rsi
	addq	$hrdbf_wa_tab, %rsi
	testl	%edi, %edi
	je	.Lhrdbf_3218
	leaq	4(%r14,%r15), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+12(%rax), %edi
	leaq	hrdbf_wa_tab(%rax), %rdx
	movq	%r12, %rax
	subq	%rcx, %rax
	cmpq	%rdi, %rax
	jb	.Lhrdbf_3521
	testq	%rdi, %rdi
	je	.Lhrdbf_3220
	movq	24(%rsp), %rdx
	xorl	%eax, %eax
	leaq	(%rdx,%rcx), %r9
	.p2align 4
	.p2align 3
.Lhrdbf_3223:
	movzbl	(%r9,%rax), %r8d
	movl	%r8d, %edx
	cmpb	$31, %r8b
	ja	.Lhrdbf_3343
	cmpl	$9, %r8d
	je	.Lhrdbf_3343
.Lhrdbf_3521:
	xorl	%r12d, %r12d
.Lhrdbf_3209:
	movq	24(%rsp), %rdi
	movq	$0, hrdbf_maintenance_view(%rip)
	movq	$0, hrdbf_maintenance_view+8(%rip)
	movl	$0, hrdbf_maintenance_view+16(%rip)
	movq	$0, hrdbf_maintenance_view+24(%rip)
	movq	$0, hrdbf_maintenance_view+48(%rip)
	movq	$0, hrdbf_maintenance_view+56(%rip)
	movl	$16842752, hrdbf_maintenance_view+36(%rip)
	movb	$0, hrdbf_maintenance_view+40(%rip)
	testq	%rdi, %rdi
	je	.Lhrdbf_3303
	movq	72(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_3304
.Lhrdbf_3303:
	movq	48(%rsp), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_3305
	movq	64(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_3304
.Lhrdbf_3305:
	testb	$1, 88(%rsp)
	je	.Lhrdbf_3344
	movl	92(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_3344
	movl	168(%rsp), %ecx
	movq	80(%rsp), %rdx
	movq	%r12, %rsi
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrdbf_transfer_publish.isra.0
	movl	$1, %eax
	jmp	.Lhrdbf_3180
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3343:
	cmpl	$127, %r8d
	je	.Lhrdbf_3521
	movb	%dl, 240(%rsp,%rax)
	addq	$1, %rax
	leaq	240(%rsp), %r8
	cmpq	%rax, %rdi
	jne	.Lhrdbf_3223
	leaq	4(%r14,%r15), %rdx
	addq	%rax, %rcx
	salq	$4, %rdx
	movq	%rcx, 96(%rsp)
	addq	$hrdbf_wa_tab, %rdx
	movzbl	11(%rdx), %r9d
	cmpb	$67, %r9b
	je	.Lhrdbf_3528
	.p2align 4
	.p2align 3
.Lhrdbf_3228:
	movq	%r8, %rcx
	xorl	%edx, %edx
	jmp	.Lhrdbf_3255
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3258:
	addq	$1, %rdx
	leaq	1(%rdi), %rcx
	cmpq	%rax, %rdx
	je	.Lhrdbf_3529
.Lhrdbf_3255:
	cmpb	$32, (%rcx)
	movq	%rcx, %rdi
	je	.Lhrdbf_3258
	jmp	.Lhrdbf_3260
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3332:
	movq	%r10, %rax
.Lhrdbf_3260:
	cmpq	%rax, %rdx
	jnb	.Lhrdbf_3259
	cmpb	$32, -1(%r8,%rax)
	leaq	-1(%rax), %r10
	je	.Lhrdbf_3332
.Lhrdbf_3259:
	subq	%rdx, %rax
	movl	%r9d, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	jne	.Lhrdbf_3261
	leaq	4(%r14,%r15), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+12(%rdx), %ecx
	cmpq	%rax, %rcx
	jb	.Lhrdbf_3521
.Lhrdbf_3312:
	xorl	%edx, %edx
	testq	%rcx, %rcx
	je	.Lhrdbf_3267
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_3263:
	movl	$32, %r8d
	cmpq	%rax, %rdx
	jnb	.Lhrdbf_3266
	movzbl	(%rdi,%rdx), %r8d
.Lhrdbf_3266:
	movb	%r8b, 496(%rsp,%rdx)
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.Lhrdbf_3263
.Lhrdbf_3267:
	leaq	200(%rsp), %rdx
	leaq	496(%rsp), %rdi
	movl	%r11d, 120(%rsp)
	movq	%rsi, 112(%rsp)
	call .Lhrdbf_entry_hrdbf_number
	testl	%eax, %eax
	jne	.Lhrdbf_3521
	leaq	4(%r14,%r15), %rax
	movq	112(%rsp), %rsi
	movl	120(%rsp), %r11d
	salq	$4, %rax
	movq	200(%rsp), %rdx
	movq	104(%rsp), %rdi
	movzbl	hrdbf_wa_tab+13(%rax), %ecx
	movl	%r11d, 112(%rsp)
	leaq	hrdbf_wa_tab(%rax), %r15
	call .Lhrdbf_entry_hrdbf_write_number_scaled
	testl	%eax, %eax
	jne	.Lhrdbf_3521
	movzwl	14(%r15), %eax
	movq	104(%rsp), %rsi
	movq	96(%rsp), %rcx
	movl	112(%rsp), %r11d
	cmpb	$42, (%rsi,%rax)
	setne	%al
	movzbl	%al, %eax
.Lhrdbf_3269:
	addq	$2, 56(%rsp)
	testl	%eax, %eax
	je	.Lhrdbf_3521
.Lhrdbf_3253:
	movl	%ebx, %r15d
	jmp	.Lhrdbf_3215
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3218:
	cmpq	%r12, %rcx
	jb	.Lhrdbf_3530
	movl	$0, %eax
	je	.Lhrdbf_3531
	.p2align 4
	.p2align 3
.Lhrdbf_3234:
	leaq	1(%rcx), %rdi
	movq	%rdi, 96(%rsp)
	movq	24(%rsp), %rdi
	movzbl	(%rdi,%rcx), %edx
	cmpl	$44, %edx
	je	.Lhrdbf_3242
	cmpl	$13, %edx
	je	.Lhrdbf_3532
	cmpl	$10, %edx
	jne	.Lhrdbf_3521
	cmpl	%r11d, %ebx
	jne	.Lhrdbf_3521
.Lhrdbf_3244:
	leaq	4(%r14,%r15), %rdx
	salq	$4, %rdx
	addq	$hrdbf_wa_tab, %rdx
	movzbl	11(%rdx), %r9d
	cmpb	$67, %r9b
	je	.Lhrdbf_3245
	leaq	240(%rsp), %r8
	testq	%rax, %rax
	jne	.Lhrdbf_3228
	movl	%r9d, %ecx
	andl	$-9, %ecx
	cmpb	$70, %cl
	jne	.Lhrdbf_3313
	movzbl	12(%rdx), %ecx
	movq	%r8, %rdi
	jmp	.Lhrdbf_3312
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3529:
	leaq	(%r8,%rax), %rdi
	movl	%r9d, %eax
	andl	$-9, %eax
	cmpb	$70, %al
	jne	.Lhrdbf_3533
	leaq	4(%r14,%r15), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+12(%rax), %ecx
	xorl	%eax, %eax
	jmp	.Lhrdbf_3312
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3344:
	testq	%r12, %r12
	je	.Lhrdbf_3308
	movq	80(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r12, %rdi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_3304
.Lhrdbf_3308:
	movslq	88(%rsp), %rax
	jmp	.Lhrdbf_3180
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3530:
	movq	24(%rsp), %rdi
	movq	%r12, %r10
	xorl	%eax, %eax
	leaq	239(%rsp), %r9
	subq	%rcx, %r10
	cmpb	$34, (%rdi,%rcx)
	je	.Lhrdbf_3534
	movq	%rsi, 112(%rsp)
	movq	24(%rsp), %rsi
	movl	%ebx, 96(%rsp)
	jmp	.Lhrdbf_3237
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3240:
	addq	$1, %rcx
	movzbl	%dl, %edi
	cmpb	$34, %dl
	je	.Lhrdbf_3521
	cmpq	$255, %rax
	je	.Lhrdbf_3521
	cmpl	$31, %edi
	seta	%bl
	cmpl	$9, %edi
	sete	%r8b
	orb	%bl, %r8b
	je	.Lhrdbf_3521
	cmpl	$127, %edi
	je	.Lhrdbf_3521
	addq	$1, %rax
	movb	%dl, (%r9,%rax)
	cmpq	%r10, %rax
	je	.Lhrdbf_3519
.Lhrdbf_3237:
	movzbl	(%rsi,%rcx), %edx
	cmpb	$44, %dl
	ja	.Lhrdbf_3240
	btq	%rdx, %rbp
	jnc	.Lhrdbf_3240
.Lhrdbf_3519:
	movl	96(%rsp), %ebx
	movq	112(%rsp), %rsi
.Lhrdbf_3233:
	cmpq	%r12, %rcx
	jne	.Lhrdbf_3234
	cmpl	%r11d, %ebx
	jne	.Lhrdbf_3521
	movq	%r12, 96(%rsp)
	jmp	.Lhrdbf_3244
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3261:
	cmpb	$68, %r9b
	je	.Lhrdbf_3535
.Lhrdbf_3271:
	cmpb	$76, %r9b
	jne	.Lhrdbf_3521
	testq	%rax, %rax
	jne	.Lhrdbf_3536
.Lhrdbf_3520:
	movq	104(%rsp), %rsi
	movl	$70, %edx
	imulq	$10057, 128(%rsp), %rax
	leaq	4(%rax,%r15), %rax
	salq	$4, %rax
	movzwl	hrdbf_wa_tab+14(%rax), %eax
	addq	%rsi, %rax
.Lhrdbf_3285:
	addq	$2, 56(%rsp)
	movq	96(%rsp), %rcx
	movb	%dl, (%rax)
	jmp	.Lhrdbf_3253
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3245:
	movzbl	12(%rdx), %ecx
	cmpq	%rax, %rcx
	jb	.Lhrdbf_3521
	movzwl	14(%rdx), %ecx
	movq	104(%rsp), %rsi
	addq	%rsi, %rcx
	testq	%rax, %rax
	je	.Lhrdbf_3250
	leaq	240(%rsp), %r8
.Lhrdbf_3249:
	xorl	%edx, %edx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_3251:
	movzbl	(%r8,%rdx), %esi
	movb	%sil, (%rcx,%rdx)
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jne	.Lhrdbf_3251
.Lhrdbf_3250:
	imulq	$10057, 128(%rsp), %rdx
	leaq	4(%rdx,%r15), %rdx
	salq	$4, %rdx
	leaq	hrdbf_wa_tab(%rdx), %rsi
	movzbl	hrdbf_wa_tab+12(%rdx), %edx
	cmpq	%rdx, %rax
	jnb	.Lhrdbf_3254
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_3252:
	movb	$32, (%rcx,%rax)
	movzbl	12(%rsi), %edx
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.Lhrdbf_3252
.Lhrdbf_3254:
	movq	96(%rsp), %rcx
.Lhrdbf_3225:
	addq	$2, 56(%rsp)
	jmp	.Lhrdbf_3253
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3533:
	xorl	%eax, %eax
	cmpb	$68, %r9b
	jne	.Lhrdbf_3271
.Lhrdbf_3412:
	xorl	%edx, %edx
.Lhrdbf_3274:
	movq	104(%rsp), %rdi
	movl	%r11d, 112(%rsp)
	call .Lhrdbf_entry_hrdbf_write_date
	movq	96(%rsp), %rcx
	movl	112(%rsp), %r11d
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	jmp	.Lhrdbf_3269
.Lhrdbf_3206:
	movq	72(%rsp), %rax
	testq	%rax, %rax
	je	.Lhrdbf_3320
	movq	24(%rsp), %rsi
	leaq	-1(%rax), %rbx
	movq	%rax, %r12
	movq	%rbx, 64(%rsp)
	cmpb	$26, -1(%rsi,%rax)
	jne	.Lhrdbf_3210
	testq	%rbx, %rbx
	jne	.Lhrdbf_3537
	movl	%ebp, 88(%rsp)
	xorl	%r12d, %r12d
	movl	$0, 92(%rsp)
	movq	$0, 80(%rsp)
	movq	$0, 48(%rsp)
	movq	$1, 72(%rsp)
	jmp	.Lhrdbf_3209
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3323:
	movq	$0, 64(%rsp)
	xorl	%r12d, %r12d
	movl	$0, 92(%rsp)
	movq	$0, 48(%rsp)
	jmp	.Lhrdbf_3209
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3534:
	leaq	1(%rcx), %rdx
	cmpq	%r12, %rdx
	jnb	.Lhrdbf_3521
	movq	24(%rsp), %r10
	leaq	239(%rsp), %r9
	jmp	.Lhrdbf_3231
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3232:
	cmpq	$255, %rax
	je	.Lhrdbf_3328
	cmpl	$31, %r8d
	ja	.Lhrdbf_3236
	cmpl	$9, %r8d
	je	.Lhrdbf_3236
	cmpl	$13, %r8d
	je	.Lhrdbf_3329
	cmpl	$10, %r8d
	jne	.Lhrdbf_3521
.Lhrdbf_3329:
	movq	%rcx, %rdx
.Lhrdbf_3235:
	addq	$1, %rax
	movb	%dil, (%r9,%rax)
	cmpq	%r12, %rdx
	jnb	.Lhrdbf_3521
.Lhrdbf_3231:
	movzbl	(%r10,%rdx), %r8d
	leaq	1(%rdx), %rcx
	movl	%r8d, %edi
	cmpb	$34, %r8b
	jne	.Lhrdbf_3232
	cmpq	%r12, %rcx
	jnb	.Lhrdbf_3233
	cmpb	$34, (%r10,%rcx)
	jne	.Lhrdbf_3234
	addq	$2, %rdx
	cmpq	$255, %rax
	jne	.Lhrdbf_3235
	jmp	.Lhrdbf_3521
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3236:
	cmpl	$127, %r8d
	je	.Lhrdbf_3521
	jmp	.Lhrdbf_3329
.Lhrdbf_3526:
	cmpb	$-69, 1(%rax)
	jne	.Lhrdbf_3208
	cmpb	$-65, 2(%rax)
	je	.Lhrdbf_3323
	movq	72(%rsp), %rbx
	leaq	-1(%rbx), %r12
	cmpb	$26, -1(%rax,%rbx)
	cmovne	%rbx, %r12
	jmp	.Lhrdbf_3210
.Lhrdbf_3535:
	testq	$-9, %rax
	jne	.Lhrdbf_3521
	leaq	8(%rcx), %rdi
	xorl	%edx, %edx
	testq	%rax, %rax
	je	.Lhrdbf_3412
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_3276:
	movzbl	(%rcx), %eax
	leal	-48(%rax), %r8d
	cmpb	$9, %r8b
	ja	.Lhrdbf_3521
	leal	(%rdx,%rdx,4), %edx
	addq	$1, %rcx
	leal	-48(%rax,%rdx,2), %edx
	cmpq	%rcx, %rdi
	jne	.Lhrdbf_3276
	testl	%edx, %edx
	je	.Lhrdbf_3521
	jmp	.Lhrdbf_3274
.Lhrdbf_3532:
	movq	96(%rsp), %rdi
	cmpq	%r12, %rdi
	je	.Lhrdbf_3521
	movq	24(%rsp), %rdx
	cmpb	$10, (%rdx,%rdi)
	jne	.Lhrdbf_3521
	cmpl	%r11d, %ebx
	jne	.Lhrdbf_3521
	addq	$2, %rcx
	movq	%rcx, 96(%rsp)
	jmp	.Lhrdbf_3244
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3242:
	cmpl	%r11d, %ebx
	jne	.Lhrdbf_3244
	jmp	.Lhrdbf_3521
.Lhrdbf_3536:
	movzbl	(%rdi), %edx
	leal	-97(%rdx), %ecx
	cmpb	$25, %cl
	ja	.Lhrdbf_3279
	cmpq	$1, %rax
	jne	.Lhrdbf_3521
	leal	-32(%rdx), %ecx
	cmpb	$102, %dl
	je	.Lhrdbf_3283
	cmpb	$84, %cl
	jne	.Lhrdbf_3521
.Lhrdbf_3283:
	movzbl	%cl, %ecx
.Lhrdbf_3286:
	movq	104(%rsp), %rsi
	movl	$70, %edx
	imulq	$10057, 128(%rsp), %rax
	leaq	4(%rax,%r15), %rax
	salq	$4, %rax
	movzwl	hrdbf_wa_tab+14(%rax), %eax
	addq	%rsi, %rax
	cmpl	$84, %ecx
	movl	$84, %ecx
	cmove	%ecx, %edx
	jmp	.Lhrdbf_3285
.Lhrdbf_3324:
	movl	$0, 88(%rsp)
	xorl	%r12d, %r12d
	movl	$0, 92(%rsp)
	jmp	.Lhrdbf_3209
.Lhrdbf_3527:
	movl	136(%rsp), %r15d
	movq	144(%rsp), %r9
	movq	152(%rsp), %rbx
	cmpq	%r12, %rcx
	je	.Lhrdbf_3289
	movl	20(%rsp), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_3538
.Lhrdbf_3289:
	addq	$1, 160(%rsp)
	movq	8(%rsp), %rax
	testq	%rax, %rax
	je	.Lhrdbf_3292
	movq	32(%rax), %rax
	cmpq	$1, %rax
	je	.Lhrdbf_3539
	cmpq	$2, %rax
	je	.Lhrdbf_3540
.Lhrdbf_3295:
	cmpl	$1, 172(%rsp)
	je	.Lhrdbf_3296
	imulq	$160912, 128(%rsp), %r10
	movq	hrdbf_wa_tab(%r10), %rax
	leaq	hrdbf_wa_tab(%r10), %rdx
	leaq	hrdbf_wa_tab+32(%r10), %r8
	movl	16(%rdx), %r11d
	movq	%rax, 32(%rsp)
	movq	8(%rdx), %rax
	movq	%rax, 56(%rsp)
	movq	24(%rdx), %rax
	movq	%rax, 96(%rsp)
	movzwl	6(%r8), %eax
	movw	%ax, 104(%rsp)
	movq	8(%rsp), %rax
	movq	24(%rax), %rdi
	testq	%rdi, %rdi
	jne	.Lhrdbf_3297
	cmpq	$0, 16(%rax)
	je	.Lhrdbf_3292
	movq	48(%rsp), %rax
	movq	%rax, hrdbf_wa_tab(%r10)
	movzwl	34(%rdx), %eax
	addq	%r9, %rax
	movq	%rax, 8(%rdx)
	movl	92(%rsp), %eax
	leal	1(%rax,%r11), %eax
	movl	%eax, 16(%rdx)
	movq	%rax, 24(%rdx)
	movw	$0, 6(%r8)
.Lhrdbf_3310:
	movq	8(%rsp), %rax
	movq	16(%rax), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_3299
	movzwl	6(%r8), %esi
	movq	%rcx, 184(%rsp)
	imulq	$160912, 128(%rsp), %rdx
	movq	%r9, 176(%rsp)
	movw	%si, 112(%rsp)
	movl	$1, %esi
	movl	%r11d, 152(%rsp)
	movq	hrdbf_wa_tab+24(%rdx), %r10
	movw	$0, 6(%r8)
	leaq	hrdbf_wa_tab(%rdx), %r15
	movq	%r8, 120(%rsp)
	movq	%r10, 136(%rsp)
	movq	%rdx, 144(%rsp)
	call .Lhrdbf_entry_hrdbf_app_call_block
	movzwl	112(%rsp), %esi
	movq	136(%rsp), %r10
	movq	120(%rsp), %r8
	testq	%rax, %rax
	movl	152(%rsp), %r11d
	movq	%r10, 24(%r15)
	movq	176(%rsp), %r9
	movw	%si, 6(%r8)
	movq	184(%rsp), %rcx
	jne	.Lhrdbf_3299
	movq	32(%rsp), %rax
	movq	144(%rsp), %rdx
	movl	%r11d, 16(%r15)
	movq	%rax, hrdbf_wa_tab(%rdx)
	movq	56(%rsp), %rax
	movq	%rax, 8(%r15)
	movq	96(%rsp), %rax
	movq	%rax, 24(%r15)
	movzwl	104(%rsp), %eax
	movw	%ax, 6(%r8)
.Lhrdbf_3296:
	cmpq	%r12, %rcx
	jb	.Lhrdbf_3300
	movl	92(%rsp), %ebx
	movq	48(%rsp), %r14
	leaq	1(%r9), %rbp
	xorl	%edi, %edi
	movq	128(%rsp), %r15
	movl	$34, %r10d
	orq	$-1, %r8
	movq	%rbp, %rsi
	movl	$3, %edx
	imulq	$160912, %r15, %rax
	addl	hrdbf_wa_tab+16(%rax), %ebx
	movb	$26, (%r14,%r9)
	xorl	%r9d, %r9d
	movl	%ebx, 168(%rsp)
	movl	$9, %ebx
	movq	%rbx, %rax
	syscall
	movq	%rax, %rbx
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_3338
	testq	%rbx, %rbx
	je	.Lhrdbf_3338
	movq	80(%rsp), %rax
	movq	%rbx, %r12
	movq	%r14, %rcx
	jmp	.Lhrdbf_3301
.Lhrdbf_3302:
	movzbl	(%rcx,%rax), %edx
	addq	$1, %rax
	movb	%dl, -1(%rax,%rbx)
.Lhrdbf_3301:
	cmpq	%rbp, %rax
	jb	.Lhrdbf_3302
	movl	168(%rsp), %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_file_stamp
	movq	%rbp, 80(%rsp)
	movq	%rbp, %rdx
	testl	%eax, %eax
	jne	.Lhrdbf_3209
	movq	%rbx, %rsi
	movl	$hrdbf_maintenance_view, %edi
	call .Lhrdbf_entry_hrdbf_open
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	movl	%eax, 88(%rsp)
	jmp	.Lhrdbf_3209
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3279:
	cmpq	$1, %rax
	jne	.Lhrdbf_3521
	movzbl	%dl, %ecx
	cmpb	$84, %dl
	je	.Lhrdbf_3286
	cmpl	$70, %ecx
	je	.Lhrdbf_3286
	cmpl	$63, %ecx
	jne	.Lhrdbf_3521
	jmp	.Lhrdbf_3520
.Lhrdbf_3528:
	movzwl	14(%rdx), %ecx
	movq	104(%rsp), %rsi
	addq	%rsi, %rcx
	jmp	.Lhrdbf_3249
.Lhrdbf_3313:
	movq	%r8, %rdi
	cmpb	$68, %r9b
	jne	.Lhrdbf_3271
	jmp	.Lhrdbf_3412
.Lhrdbf_3299:
	movq	32(%rsp), %rsi
	movzwl	104(%rsp), %eax
	imulq	$160912, 128(%rsp), %rdx
	movq	%rsi, hrdbf_wa_tab(%rdx)
	movq	56(%rsp), %rsi
	movl	%r11d, hrdbf_wa_tab+16(%rdx)
	movq	%rsi, hrdbf_wa_tab+8(%rdx)
	movq	96(%rsp), %rsi
	movq	%rsi, hrdbf_wa_tab+24(%rdx)
	movw	%ax, 6(%r8)
.Lhrdbf_3292:
	imulq	$160912, 128(%rsp), %rax
	addl	$1, 92(%rsp)
	movzwl	hrdbf_wa_tab+34(%rax), %eax
	addq	%rax, %r9
	jmp	.Lhrdbf_3296
.Lhrdbf_3220:
	movzbl	11(%rdx), %r9d
	cmpb	$67, %r9b
	je	.Lhrdbf_3225
	movl	%r9d, %eax
	andl	$-9, %eax
	cmpb	$70, %al
	jne	.Lhrdbf_3311
	movq	%rcx, 96(%rsp)
	jmp	.Lhrdbf_3267
.Lhrdbf_3320:
	movq	$0, 64(%rsp)
	xorl	%r12d, %r12d
	movl	%ebp, 88(%rsp)
	movl	$0, 92(%rsp)
	movq	$0, 80(%rsp)
	movq	$0, 48(%rsp)
	jmp	.Lhrdbf_3209
.Lhrdbf_3328:
	movl	$0, 88(%rsp)
	xorl	%r12d, %r12d
	jmp	.Lhrdbf_3209
.Lhrdbf_3538:
	movq	24(%rsp), %rax
	cmpb	$13, (%rax,%rcx)
	je	.Lhrdbf_3541
.Lhrdbf_3290:
	movq	24(%rsp), %rax
	cmpb	$10, (%rax,%rcx)
	jne	.Lhrdbf_3521
	addq	$1, %rcx
	jmp	.Lhrdbf_3289
.Lhrdbf_3539:
	movq	8(%rsp), %rax
	movq	160(%rsp), %rsi
	cmpq	%rsi, 40(%rax)
	jb	.Lhrdbf_3296
	jmp	.Lhrdbf_3295
.Lhrdbf_3540:
	movq	8(%rsp), %rax
	movq	160(%rsp), %rsi
	cmpq	%rsi, 40(%rax)
	je	.Lhrdbf_3295
	jmp	.Lhrdbf_3296
.Lhrdbf_3311:
	cmpb	$68, %r9b
	je	.Lhrdbf_3335
	movq	%rcx, 96(%rsp)
	xorl	%eax, %eax
	leaq	240(%rsp), %rdi
	jmp	.Lhrdbf_3271
.Lhrdbf_3297:
	movq	48(%rsp), %rax
	movl	$1, %esi
	movq	%rcx, 184(%rsp)
	movq	%r10, 176(%rsp)
	movq	%rax, hrdbf_wa_tab(%r10)
	movzwl	34(%rdx), %eax
	movq	%r9, 152(%rsp)
	addq	%r9, %rax
	movl	%r11d, 144(%rsp)
	movq	%rax, 8(%rdx)
	movl	92(%rsp), %eax
	movq	%rdx, 120(%rsp)
	leal	1(%rax,%r11), %eax
	movq	%r8, 112(%rsp)
	movd	%eax, %xmm0
	movl	%eax, 16(%rdx)
	movq	%xmm0, 24(%rdx)
	movw	$0, 6(%r8)
	movq	%xmm0, 136(%rsp)
	call .Lhrdbf_entry_hrdbf_app_call_block
	movq	120(%rsp), %rdx
	movq	136(%rsp), %xmm0
	movq	112(%rsp), %r8
	testq	%rax, %rax
	movl	144(%rsp), %r11d
	movq	%xmm0, 24(%rdx)
	movq	152(%rsp), %r9
	movq	176(%rsp), %r10
	movw	$0, 6(%r8)
	movq	184(%rsp), %rcx
	jne	.Lhrdbf_3310
	movq	32(%rsp), %rax
	movl	%r11d, 16(%rdx)
	movl	%r15d, 172(%rsp)
	movq	%rax, hrdbf_wa_tab(%r10)
	movq	56(%rsp), %rax
	movq	%rax, 8(%rdx)
	movq	96(%rsp), %rax
	movq	%rax, 24(%rdx)
	movzwl	104(%rsp), %eax
	movw	%ax, 6(%r8)
	jmp	.Lhrdbf_3296
.Lhrdbf_3541:
	addq	$1, %rcx
	cmpq	%r12, %rcx
	je	.Lhrdbf_3521
	jmp	.Lhrdbf_3290
.Lhrdbf_3531:
	cmpl	%r11d, %ebx
	jne	.Lhrdbf_3521
	imulq	$10057, 128(%rsp), %rdx
	leaq	4(%rdx,%r15), %rdx
	salq	$4, %rdx
	addq	$hrdbf_wa_tab, %rdx
	movzbl	11(%rdx), %r9d
	cmpb	$67, %r9b
	je	.Lhrdbf_3542
	movl	%r9d, %ecx
	andl	$-9, %ecx
	cmpb	$70, %cl
	jne	.Lhrdbf_3314
	movq	%r12, 96(%rsp)
	movzbl	12(%rdx), %ecx
	leaq	240(%rsp), %rdi
	jmp	.Lhrdbf_3312
.Lhrdbf_3338:
	movq	%rbp, 80(%rsp)
	jmp	.Lhrdbf_3521
.Lhrdbf_3335:
	movq	%rcx, 96(%rsp)
	jmp	.Lhrdbf_3412
.Lhrdbf_3537:
	movq	%rbx, %r12
	jmp	.Lhrdbf_3210
.Lhrdbf_3314:
	movq	%r12, 96(%rsp)
	cmpb	$68, %r9b
	je	.Lhrdbf_3412
	leaq	240(%rsp), %rdi
	jmp	.Lhrdbf_3271
.Lhrdbf_3542:
	movzwl	14(%rdx), %ecx
	movq	104(%rsp), %rsi
	movq	%r12, 96(%rsp)
	addq	%rsi, %rcx
	jmp	.Lhrdbf_3250
	.size	hrdbf_app_import_text_impl, .-hrdbf_app_import_text_impl
	.section	.rodata
	.align 8
.Lhrdbf_C135:
	.byte 104,98,99,58,32,68,66,70,32,112,114,101,100,105,99,97,116,101,32,99,97,110,110,111,116,32,119,114,105,116,101,32,97,32,114,101,99,111,114,100,10,0
	.section	.rodata
.Lhrdbf_C136:
	.byte 104,98,99,58,32,68,66,70,32,110,111,32,119,111,114,107,97,114,101,97,32,105,115,32,111,112,101,110,10,0
	.section	.rodata
	.align 8
.Lhrdbf_C137:
	.byte 104,98,99,58,32,68,66,70,32,100,101,108,101,116,101,47,114,101,99,97,108,108,32,114,101,113,117,105,114,101,115,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,10,0
	.align 8
.Lhrdbf_C138:
	.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,111,110,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,109,97,105,110,116,101,110,97,110,99,101,41,10,0
	.align 8
.Lhrdbf_C139:
	.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,112,114,101,115,101,110,116,32,98,117,116,32,110,111,116,32,97,100,109,105,116,116,101,100,32,40,111,110,101,32,116,97,103,44,32,115,117,98,115,101,116,44,32,115,105,122,101,32,111,114,32,102,111,114,109,97,116,41,10,0
	.align 8
.Lhrdbf_C140:
	.byte 104,98,99,58,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
	.align 8
.Lhrdbf_C141:
	.byte 104,98,99,58,32,68,66,70,32,112,114,111,100,117,99,116,105,111,110,32,105,110,100,101,120,32,109,105,115,115,105,110,103,10,0
	.align 8
.Lhrdbf_C142:
	.byte 104,98,99,58,32,115,104,97,114,101,100,32,112,114,111,100,117,99,116,105,111,110,32,67,68,88,32,119,114,105,116,101,115,32,114,101,113,117,105,114,101,32,70,76,111,99,107,10,0
	.align 8
.Lhrdbf_C143:
	.byte 104,98,99,58,32,115,104,97,114,101,100,32,68,66,70,32,119,114,105,116,101,32,114,101,113,117,105,114,101,115,32,82,76,111,99,107,47,70,76,111,99,107,10,0
	.text
	.p2align 4
	.type	hrdbf_app_require_flag_writable, @function
hrdbf_app_require_flag_writable:
.Lhrdbf_entry_hrdbf_app_require_flag_writable:
	cmpl	$1, hrdbf_callback_mode(%rip)
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	je	.Lhrdbf_3562
	movl	hrdbf_wa_cur(%rip), %r12d
	imulq	$160912, %r12, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rbx
	je	.Lhrdbf_3563
	movl	34028(%rbx), %edx
	testl	%edx, %edx
	je	.Lhrdbf_3564
	movl	156344(%rbx), %ebp
	cmpl	$2, %ebp
	je	.Lhrdbf_3565
	cmpl	$3, %ebp
	je	.Lhrdbf_3566
	cmpl	$4, %ebp
	je	.Lhrdbf_3567
	call .Lhrdbf_entry_hrdbf_app_guard_custom_write
	movq	32960(%rbx), %rax
	testb	$1, 28(%rax)
	je	.Lhrdbf_3550
	cmpl	$1, %ebp
	jne	.Lhrdbf_3568
	cmpl	$3, 34020(%rbx)
	jne	.Lhrdbf_3543
.Lhrdbf_3552:
	imulq	$160912, %r12, %r12
	movl	hrdbf_wa_tab+34024(%r12), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_3543
	movl	$.Lhrdbf_C142, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3550:
	cmpl	$3, 34020(%rbx)
	je	.Lhrdbf_3569
.Lhrdbf_3543:
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3569:
	movl	34024(%rbx), %eax
	cmpl	$1, %ebp
	je	.Lhrdbf_3552
	testl	%eax, %eax
	jne	.Lhrdbf_3543
	imulq	$160912, %r12, %rax
	movl	hrdbf_wa_tab+32992(%rax), %edx
	movq	hrdbf_wa_tab+24(%rax), %rcx
	addq	$hrdbf_wa_tab, %rax
	testl	%edx, %edx
	je	.Lhrdbf_3555
	imulq	$40228, %r12, %r12
	addq	%rdx, %r12
	leaq	hrdbf_wa_tab(,%r12,4), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_3556:
	movl	32996(%rax), %edx
	cmpq	%rdx, %rcx
	je	.Lhrdbf_3543
	addq	$4, %rax
	cmpq	%rsi, %rax
	jne	.Lhrdbf_3556
.Lhrdbf_3555:
	movl	$.Lhrdbf_C143, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3567:
	movl	$.Lhrdbf_C140, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3566:
	movl	$.Lhrdbf_C139, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3565:
	movl	$.Lhrdbf_C138, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3564:
	movl	$.Lhrdbf_C137, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3563:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3562:
	movl	$.Lhrdbf_C135, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3568:
	movl	$.Lhrdbf_C141, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_require_flag_writable, .-hrdbf_app_require_flag_writable
	.section	.rodata
	.align 8
.Lhrdbf_C144:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,114,101,113,117,105,114,101,115,32,97,32,114,101,97,100,111,110,108,121,61,46,70,46,32,111,112,101,110,10,0
	.text
	.p2align 4
	.type	hrdbf_app_require_writable, @function
hrdbf_app_require_writable:
.Lhrdbf_entry_hrdbf_app_require_writable:
	cmpl	$1, hrdbf_callback_mode(%rip)
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	je	.Lhrdbf_3589
	movl	hrdbf_wa_cur(%rip), %r12d
	imulq	$160912, %r12, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rbx
	je	.Lhrdbf_3590
	movl	34028(%rbx), %edx
	testl	%edx, %edx
	je	.Lhrdbf_3591
	movl	156344(%rbx), %ebp
	cmpl	$2, %ebp
	je	.Lhrdbf_3592
	cmpl	$3, %ebp
	je	.Lhrdbf_3593
	cmpl	$4, %ebp
	je	.Lhrdbf_3594
	call .Lhrdbf_entry_hrdbf_app_guard_custom_write
	movq	32960(%rbx), %rax
	testb	$1, 28(%rax)
	je	.Lhrdbf_3577
	cmpl	$1, %ebp
	jne	.Lhrdbf_3595
	cmpl	$3, 34020(%rbx)
	jne	.Lhrdbf_3580
.Lhrdbf_3579:
	imulq	$160912, %r12, %r12
	movl	hrdbf_wa_tab+34024(%r12), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_3580
	movl	$.Lhrdbf_C142, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3577:
	cmpl	$3, 34020(%rbx)
	je	.Lhrdbf_3596
.Lhrdbf_3580:
	popq	%rbx
	popq	%rbp
	popq	%r12
	jmp .Lhrdbf_entry_hrdbf_app_guard_record_layout
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3596:
	movl	34024(%rbx), %eax
	cmpl	$1, %ebp
	je	.Lhrdbf_3579
	testl	%eax, %eax
	jne	.Lhrdbf_3580
	imulq	$160912, %r12, %rax
	movl	hrdbf_wa_tab+32992(%rax), %edx
	movq	hrdbf_wa_tab+24(%rax), %rcx
	addq	$hrdbf_wa_tab, %rax
	testl	%edx, %edx
	je	.Lhrdbf_3582
	imulq	$40228, %r12, %r12
	addq	%rdx, %r12
	leaq	hrdbf_wa_tab(,%r12,4), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_3583:
	movl	32996(%rax), %edx
	cmpq	%rdx, %rcx
	je	.Lhrdbf_3580
	addq	$4, %rax
	cmpq	%rsi, %rax
	jne	.Lhrdbf_3583
.Lhrdbf_3582:
	movl	$.Lhrdbf_C143, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3594:
	movl	$.Lhrdbf_C140, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3593:
	movl	$.Lhrdbf_C139, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3592:
	movl	$.Lhrdbf_C138, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3591:
	movl	$.Lhrdbf_C144, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3590:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3589:
	movl	$.Lhrdbf_C135, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3595:
	movl	$.Lhrdbf_C141, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_require_writable, .-hrdbf_app_require_writable
	.section	.rodata
	.align 8
.Lhrdbf_C145:
	.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,114,101,113,117,105,114,101,115,32,101,120,99,108,117,115,105,118,101,32,119,114,105,116,97,98,108,101,32,111,112,101,110,10,0
	.align 8
.Lhrdbf_C146:
	.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,99,97,110,110,111,116,32,117,115,101,32,112,114,101,118,105,111,117,115,108,121,32,99,108,111,115,101,100,32,105,110,100,101,120,32,98,97,103,115,59,32,114,101,111,112,101,110,32,97,110,100,32,97,116,116,97,99,104,32,97,108,108,32,105,110,100,101,120,101,115,10,0
	.align 8
.Lhrdbf_C147:
	.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,114,101,113,117,105,114,101,115,32,99,108,101,97,114,105,110,103,32,97,99,116,105,118,101,32,114,101,108,97,116,105,111,110,115,32,102,105,114,115,116,10,0
	.align 8
.Lhrdbf_C148:
	.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,105,110,100,101,120,32,115,105,98,108,105,110,103,32,112,97,116,104,32,116,111,111,32,108,111,110,103,10,0
	.align 8
.Lhrdbf_C149:
	.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,102,111,117,110,100,32,117,110,111,112,101,110,101,100,32,115,105,98,108,105,110,103,32,105,110,100,101,120,10,0
	.text
	.p2align 4
	.type	hrdbf_app_maintenance_guard, @function
hrdbf_app_maintenance_guard:
.Lhrdbf_entry_hrdbf_app_maintenance_guard:
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbf_3610
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$160912, %rbp, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rbx
	je	.Lhrdbf_3611
	movl	34028(%rbx), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbf_3600
	cmpl	$1, 34020(%rbx)
	jne	.Lhrdbf_3600
	call .Lhrdbf_entry_hrdbf_app_require_writable
	movl	156348(%rbx), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbf_3612
	leaq	0(,%rbp,4), %rcx
	movq	%rbx, %rdx
	leaq	hrdbf_wa_tab(%rcx), %rax
	addq	$hrdbf_wa_tab+1287296, %rcx
	.p2align 4
	.p2align 3
.Lhrdbf_3605:
	movl	156640(%rdx), %edi
	testl	%edi, %edi
	jne	.Lhrdbf_3603
	movl	156640(%rax), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_3603
	addq	$160912, %rax
	addq	$4, %rdx
	cmpq	%rcx, %rax
	jne	.Lhrdbf_3605
	imulq	$160912, %rbp, %rbp
	movq	hrdbf_wa_tab+123568(%rbp), %rax
	addq	$4, %rax
	cmpq	$4095, %rax
	ja	.Lhrdbf_3613
	call .Lhrdbf_entry_hrdbf_app_has_unopened_sibling
	testl	%eax, %eax
	jne	.Lhrdbf_3614
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_3603:
	movl	$.Lhrdbf_C147, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3600:
	movl	$.Lhrdbf_C145, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3612:
	movl	$.Lhrdbf_C146, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3611:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3610:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_3614:
	movl	$.Lhrdbf_C149, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3613:
	movl	$.Lhrdbf_C148, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_maintenance_guard, .-hrdbf_app_maintenance_guard
	.section	.rodata
	.align 8
.Lhrdbf_C150:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,100,101,99,111,100,105,110,103,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C151:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C152:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C153:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,99,111,100,101,112,97,103,101,32,114,101,97,100,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_app_get_ord, @function
hrdbf_app_get_ord:
.Lhrdbf_entry_hrdbf_app_get_ord:
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$336, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_3696
	movq	%rdi, %rbx
	testq	%rdi, %rdi
	jle	.Lhrdbf_3617
	leaq	hrdbf_wa_tab(%rax), %rdi
	movzwl	36(%rdi), %eax
	cmpq	%rbx, %rax
	jge	.Lhrdbf_3618
.Lhrdbf_3617:
	movl	$1, %eax
	xorl	%edx, %edx
.Lhrdbf_3619:
	addq	$336, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3618:
	movq	%rsp, %rdx
	movq	%rsi, %rbp
	movl	%ebx, %esi
	call .Lhrdbf_entry_hrdbf_get
	movzbl	1(%rsp), %edx
	movq	8(%rsp), %r13
	movl	%eax, %r12d
	testl	%eax, %eax
	jne	.Lhrdbf_3697
	movzbl	(%rsp), %ecx
	cmpb	$67, %cl
	je	.Lhrdbf_3698
	cmpb	$77, %cl
	je	.Lhrdbf_3699
	movzbl	2(%rsp), %eax
	cmpb	$66, %cl
	je	.Lhrdbf_3700
	subl	$61, %ecx
	cmpb	$28, %cl
	ja	.Lhrdbf_3651
	movl	$1, %esi
	salq	%cl, %rsi
	testl	$268571136, %esi
	jne	.Lhrdbf_3650
	testl	$8388617, %esi
	jne	.Lhrdbf_3652
	cmpb	$7, %cl
	jne	.Lhrdbf_3651
	movl	40(%rsp), %ecx
	movl	$11, %eax
	movq	%rcx, %rdx
	jmp	.Lhrdbf_3619
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3699:
	movq	64(%rsp), %r14
	testq	%r13, %r13
	leaq	80(%rsp), %rdi
	movb	$0, 80(%rsp)
	cmovne	%r13, %rdi
	movq	%r14, %rsi
	call	*%rbp
	movq	%rax, %rcx
	testq	%rax, %rax
	je	.Lhrdbf_3701
	cmpl	$1, hrdbf_callback_mode(%rip)
	je	.Lhrdbf_3630
	movl	hrdbf_wa_cur(%rip), %eax
	sall	$5, %ebx
	imulq	$160912, %rax, %rax
	movq	hrdbf_wa_tab(%rax), %rdx
	leaq	hrdbf_wa_tab(%rax), %rsi
	leal	18(%rbx), %eax
	testb	$4, (%rdx,%rax)
	jne	.Lhrdbf_3630
	movl	156352(%rsi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_3630
	testq	%r14, %r14
	je	.Lhrdbf_3630
	cmpb	$0, 40(%rsi)
	je	.Lhrdbf_3632
	testq	%rdx, %rdx
	je	.Lhrdbf_3632
	cmpq	$31, 8(%rsi)
	jbe	.Lhrdbf_3632
	movzbl	29(%rdx), %edx
	subl	$1, %edx
	cmpl	$2, %edx
	ja	.Lhrdbf_3632
	movl	hrdbf_local_CSWTCH.1849(,%rdx,4), %edx
	cmpl	$437, %edx
	je	.Lhrdbf_3633
	cmpl	$850, %edx
	jne	.Lhrdbf_3702
	cmpl	$437, %eax
	je	.Lhrdbf_3655
	cmpl	$850, %eax
	je	.Lhrdbf_3656
	movl	$hrdbf_cp1252, %edi
	movl	$hrdbf_cp850, %r8d
	cmpl	$1252, %eax
	jne	.Lhrdbf_3632
	.p2align 4
	.p2align 3
.Lhrdbf_3636:
	testq	%r13, %r13
	je	.Lhrdbf_3632
.Lhrdbf_3638:
	movzbl	0(%r13), %eax
	xorl	%esi, %esi
	movzbl	%al, %edx
	testb	%al, %al
	js	.Lhrdbf_3640
.Lhrdbf_3642:
	movzwl	%dx, %eax
.Lhrdbf_3644:
	testl	%r12d, %r12d
	je	.Lhrdbf_3639
.Lhrdbf_3641:
	movb	%al, (%rcx,%rsi)
	addq	$1, %rsi
	cmpq	%r14, %rsi
	jnb	.Lhrdbf_3630
	movzbl	0(%r13,%rsi), %eax
	testb	%al, %al
	jns	.Lhrdbf_3641
.Lhrdbf_3640:
	movzwl	-256(%r8,%rax,2), %edx
	cmpw	$-1, %dx
	je	.Lhrdbf_3632
	movl	$128, %eax
	cmpw	$127, %dx
	jbe	.Lhrdbf_3642
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_3643:
	cmpw	-256(%rdi,%rax,2), %dx
	je	.Lhrdbf_3644
	addq	$1, %rax
	cmpq	$256, %rax
	jne	.Lhrdbf_3643
	.p2align 4
	.p2align 3
.Lhrdbf_3632:
	movl	$.Lhrdbf_C153, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3698:
	movzbl	%dl, %esi
	testq	%r13, %r13
	je	.Lhrdbf_3703
.Lhrdbf_3622:
	movq	%r13, %rdi
	call	*%rbp
	movq	%rax, %rcx
	testq	%rax, %rax
	je	.Lhrdbf_3704
.Lhrdbf_3630:
	addq	$336, %rsp
	movl	$4, %eax
	movq	%rcx, %rdx
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3700:
	cmpb	$0, 24(%rsp)
	jne	.Lhrdbf_3705
.Lhrdbf_3650:
	salq	$16, %rdx
	salq	$8, %rax
	orq	%rdx, %rax
	movq	16(%rsp), %rdx
	orq	$12, %rax
	jmp	.Lhrdbf_3619
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3652:
	movq	48(%rsp), %rdx
	movl	$17, %eax
	jmp	.Lhrdbf_3619
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3639:
	addq	$1, %rsi
	cmpq	%r14, %rsi
	jnb	.Lhrdbf_3706
	movzbl	0(%r13,%rsi), %eax
	testb	%al, %al
	jns	.Lhrdbf_3639
	jmp	.Lhrdbf_3640
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3705:
	salq	$8, %rax
	movq	32(%rsp), %rdx
	orq	$5, %rax
	jmp	.Lhrdbf_3619
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3703:
	leaq	80(%rsp), %r13
	movq	%r13, %rax
	leaq	0(%r13,%rsi), %rcx
	testb	%dl, %dl
	je	.Lhrdbf_3622
	testb	$1, %cl
	je	.Lhrdbf_3624
	leaq	81(%rsp), %rax
	movb	$32, 0(%r13)
	cmpq	%rcx, %rax
	je	.Lhrdbf_3622
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_3624:
	movb	$32, (%rax)
	addq	$2, %rax
	movb	$32, -1(%rax)
	cmpq	%rcx, %rax
	jne	.Lhrdbf_3624
	jmp	.Lhrdbf_3622
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3651:
	movzbl	56(%rsp), %ecx
	movl	$3, %eax
	movq	%rcx, %rdx
	jmp	.Lhrdbf_3619
.Lhrdbf_3633:
	cmpl	$437, %eax
	je	.Lhrdbf_3659
	cmpl	$850, %eax
	je	.Lhrdbf_3660
	movl	$hrdbf_cp1252, %edi
	movl	$hrdbf_cp437, %r8d
	cmpl	$1252, %eax
	je	.Lhrdbf_3636
	jmp	.Lhrdbf_3632
.Lhrdbf_3659:
	movl	$hrdbf_cp437, %edi
	movq	%rdi, %r8
	jmp	.Lhrdbf_3636
.Lhrdbf_3660:
	movl	$hrdbf_cp850, %edi
	movl	$hrdbf_cp437, %r8d
	jmp	.Lhrdbf_3636
.Lhrdbf_3655:
	movl	$hrdbf_cp437, %edi
	movl	$hrdbf_cp850, %r8d
	jmp	.Lhrdbf_3636
.Lhrdbf_3706:
	movl	$1, %r12d
	jmp	.Lhrdbf_3638
.Lhrdbf_3656:
	movl	$hrdbf_cp850, %edi
	movq	%rdi, %r8
	jmp	.Lhrdbf_3636
.Lhrdbf_3696:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3697:
	movl	$.Lhrdbf_C150, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3701:
	movl	$.Lhrdbf_C152, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_3702:
	cmpl	$1252, %edx
	jne	.Lhrdbf_3632
	cmpl	$437, %eax
	je	.Lhrdbf_3658
	movl	$hrdbf_cp850, %edi
	movl	$hrdbf_cp1252, %r8d
	cmpl	$850, %eax
	je	.Lhrdbf_3636
	cmpl	$1252, %eax
	jne	.Lhrdbf_3632
	movl	$hrdbf_cp1252, %edi
	movq	%rdi, %r8
	jmp	.Lhrdbf_3636
.Lhrdbf_3658:
	movl	$hrdbf_cp437, %edi
	movl	$hrdbf_cp1252, %r8d
	jmp	.Lhrdbf_3636
.Lhrdbf_3704:
	movl	$.Lhrdbf_C151, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_get_ord, .-hrdbf_app_get_ord
	.section	.rodata
.Lhrdbf_C154:
	.byte 10,0
	.text
	.p2align 4
	.type	hrdbf_app_field_missing, @function
hrdbf_app_field_missing:
.Lhrdbf_entry_hrdbf_app_field_missing:
	movl	$1, %r10d
	movq	%rdi, %r8
	movq	%rsi, %r9
	pushq	%rbx
	movl	$2, %edi
	movq	%r10, %rax
	movl	$hrdbf_app_pre_field, %esi
	movl	$43, %edx
	syscall
	movq	%r10, %rax
	movq	%r8, %rsi
	movq	%r9, %rdx
	syscall
	movl	$.Lhrdbf_C154, %esi
	movq	%r10, %rax
	movq	%r10, %rdx
	syscall
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$160912, %rdx, %rdx
	movl	hrdbf_wa_tab+119216(%rdx), %ecx
	leaq	hrdbf_wa_tab(%rdx), %rbx
	movq	%rcx, %rax
	salq	$4, %rax
	subq	%rcx, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab+34224(%rdx,%rax), %rdi
	call .Lhrdbf_entry_hrntx_file_close
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_file_close
	xorl	%esi, %esi
	movl	$60, %eax
	movq	%r10, %rdi
	movq	%rsi, %rdx
	syscall
	.size	hrdbf_app_field_missing, .-hrdbf_app_field_missing
	.section	.rodata
	.align 8
.Lhrdbf_C155:
	.string	"OS open failed (missing file, permission or sharing conflict)"
	.section	.rodata
.Lhrdbf_C156:
	.string	"DBF sharing/lock conflict"
.Lhrdbf_C157:
	.string	"DBF snapshot lock conflict"
.Lhrdbf_C158:
	.string	"OS seek failed"
.Lhrdbf_C159:
	.string	"file size "
.Lhrdbf_C160:
	.string	" exceeds the 1 GiB limit"
	.section	.rodata
	.align 8
.Lhrdbf_C161:
	.string	"out of memory snapshotting the file"
	.section	.rodata
.Lhrdbf_C162:
	.string	"OS read failed"
	.section	.rodata
	.align 8
.Lhrdbf_C163:
	.string	"file changed size while being read"
	.align 8
.Lhrdbf_C164:
	.string	"HRVFP requires a free 0x30 table without indexes or memos"
	.align 8
.Lhrdbf_C165:
	.string	"Visual FoxPro is read-only in V0061B"
	.align 8
.Lhrdbf_C166:
	.string	"shared write rejects unsupported DBF header flags"
	.text
	.p2align 4
	.globl	hrdbf_file_open
	.type	hrdbf_file_open, @function
hrdbf_file_open:
.Lhrdbf_entry_hrdbf_file_open:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	movl	%edx, %r13d
	pushq	%r12
	movq	%rsi, %r12
	pushq	%rbp
	movq	%rdi, %rbp
	pushq	%rbx
	subq	$72, %rsp
	movb	$0, 34057(%rdi)
	movl	$0, hrdbf_open_conflict(%rip)
	call .Lhrdbf_entry_hrdbf_file_close
	testl	%eax, %eax
	jne	.Lhrdbf_3711
	movb	$0, 34057(%rbp)
	cmpl	$4, %r13d
	je	.Lhrdbf_3752
	movl	%r13d, %eax
	movl	%r13d, %r15d
	andl	$-3, %eax
	cmpl	$1, %eax
	sete	%dl
	sete	%al
	movzbl	%dl, %edx
.Lhrdbf_3712:
	xorl	%r10d, %r10d
	cmpb	$1, %al
	movl	%edx, 34028(%rbp)
	movl	$257, %r8d
	sbbq	%rdx, %rdx
	movl	%r15d, 34020(%rbp)
	movq	$-100, %rdi
	andq	$-2, %rdx
	addq	$524290, %rdx
	.p2align 4
	.p2align 3
.Lhrdbf_3713:
	movq	%r8, %rax
	movq	%r12, %rsi
	syscall
	movq	%rax, %rbx
	cmpq	$-4, %rax
	je	.Lhrdbf_3713
	testq	%rax, %rax
	js	.Lhrdbf_3777
	movl	$73, %eax
	cmpl	$1, %r15d
	jle	.Lhrdbf_3778
	movl	$5, %esi
	movq	%rbx, %rdi
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_3717
	pxor	%xmm0, %xmm0
	movl	$72, %r8d
	movl	$37, %esi
	movaps	%xmm0, 32(%rsp)
	movaps	%xmm0, 48(%rsp)
	movdqa	.Lhrdbf_C128(%rip), %xmm0
	movups	%xmm0, 40(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3721:
	movq	%r8, %rax
	movq	%rbx, %rdi
	leaq	32(%rsp), %rdx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3721
	testq	%rax, %rax
	js	.Lhrdbf_3779
.Lhrdbf_3718:
	movl	$8, %r8d
	movq	%rbx, %rdi
	xorl	%esi, %esi
	movl	$2, %edx
	movq	%r8, %rax
	syscall
	movq	%rax, %r14
	testq	%rax, %rax
	js	.Lhrdbf_3780
	cmpq	$32, %rax
	jle	.Lhrdbf_3781
	cmpq	$1073741824, %rax
	jg	.Lhrdbf_3782
	xorl	%esi, %esi
	movq	%r8, %rax
	movq	%rsi, %rdx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_3783
	movq	%r14, 32968(%rbp)
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movq	%r14, %rsi
	movl	$34, %r10d
	movl	$9, %eax
	movl	$3, %edx
	movq	$-1, %r8
	syscall
	cmpq	$-4095, %rax
	jnb	.Lhrdbf_3784
	movq	%rax, 32960(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.Lhrdbf_3728
	movq	32968(%rbp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	testq	%rdx, %rdx
	jne	.Lhrdbf_3729
	jmp	.Lhrdbf_3730
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3786:
	movq	32960(%rbp), %rsi
.Lhrdbf_3729:
	addq	%r8, %rsi
	subq	%r8, %rdx
	movq	%r9, %rax
	movq	%rbx, %rdi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3731
	testq	%rax, %rax
	jle	.Lhrdbf_3785
	addq	%rax, %r8
.Lhrdbf_3731:
	movq	32968(%rbp), %rdx
	cmpq	%rdx, %r8
	jb	.Lhrdbf_3786
.Lhrdbf_3730:
	leaq	31(%rsp), %rsi
	xorl	%r8d, %r8d
	.p2align 4
	.p2align 3
.Lhrdbf_3733:
	movq	%r8, %rax
	movq	%rbx, %rdi
	movl	$1, %edx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3733
	testq	%rax, %rax
	jne	.Lhrdbf_3787
	movq	32960(%rbp), %rsi
	cmpl	$4, %r13d
	je	.Lhrdbf_3788
	movl	34028(%rbp), %edx
	testl	%edx, %edx
	je	.Lhrdbf_3739
	movzbl	(%rsi), %eax
	subl	$48, %eax
	cmpb	$2, %al
	ja	.Lhrdbf_3739
	movl	$.Lhrdbf_C165, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fset
.Lhrdbf_3738:
	xorl	%r12d, %r12d
	movl	$3, %r10d
	jmp	.Lhrdbf_3720
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3778:
	movl	$6, %esi
	movq	%rbx, %rdi
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_3718
.Lhrdbf_3717:
	movq	%rax, 8(%rsp)
	movq	%rax, %rdx
	movl	$.Lhrdbf_C156, %esi
.Lhrdbf_3776:
	movq	%rbp, %rdi
	xorl	%r12d, %r12d
	call .Lhrdbf_entry_hrdbf_local_ferr
	movq	8(%rsp), %rax
	movl	$7, %r10d
	addq	$13, %rax
	testq	$-3, %rax
	sete	%r12b
	jmp	.Lhrdbf_3720
.Lhrdbf_3777:
	movq	%rax, %rdx
	movl	$.Lhrdbf_C155, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ferr
	.p2align 4
	.p2align 3
.Lhrdbf_3711:
	movl	$7, %r10d
.Lhrdbf_3709:
	addq	$72, %rsp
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
.Lhrdbf_3752:
	movl	$1, %edx
	movl	$1, %eax
	movl	$1, %r15d
	jmp	.Lhrdbf_3712
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3784:
	movq	$0, 32960(%rbp)
.Lhrdbf_3728:
	movl	$.Lhrdbf_C161, %esi
	movq	%rbp, %rdi
	xorl	%r12d, %r12d
	movl	$8, %r10d
	movq	$0, 32968(%rbp)
	call .Lhrdbf_entry_hrdbf_local_fset
	.p2align 4
	.p2align 3
.Lhrdbf_3720:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_3750
	xorl	%r12d, %r12d
	movl	$7, %r10d
.Lhrdbf_3750:
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_file_close
	testl	%eax, %eax
	jne	.Lhrdbf_3711
	movl	%r12d, hrdbf_open_conflict(%rip)
	jmp	.Lhrdbf_3709
.Lhrdbf_3739:
	cmpl	$3, %r15d
	je	.Lhrdbf_3740
.Lhrdbf_3775:
	movzbl	(%rsi), %eax
	cmpb	$-125, %al
	je	.Lhrdbf_3743
	cmpb	$-11, %al
	je	.Lhrdbf_3743
	subl	$48, %eax
	cmpb	$2, %al
	jbe	.Lhrdbf_3737
.Lhrdbf_3744:
	movq	32976(%rbp), %rcx
	movq	32968(%rbp), %rdx
	movq	%rbp, %rdi
	movq	32984(%rbp), %r8
	call .Lhrdbf_entry_hrdbf_open_memo
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_3755
	cmpl	$1, %r15d
	jle	.Lhrdbf_3749
	pxor	%xmm0, %xmm0
	movl	$2, %eax
	movl	$72, %r8d
	movl	$37, %esi
	movaps	%xmm0, 32(%rsp)
	movaps	%xmm0, 48(%rsp)
	movdqa	.Lhrdbf_C128(%rip), %xmm0
	movw	%ax, 32(%rsp)
	movups	%xmm0, 40(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3748:
	movq	%r8, %rax
	movq	%rbx, %rdi
	leaq	32(%rsp), %rdx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3748
	testq	%rax, %rax
	js	.Lhrdbf_3723
.Lhrdbf_3749:
	cmpl	$4, %r13d
	jne	.Lhrdbf_3747
	movl	$4, 34020(%rbp)
	movl	$0, 34028(%rbp)
.Lhrdbf_3747:
	movq	%rbx, 34032(%rbp)
	movb	$1, 34040(%rbp)
	jmp	.Lhrdbf_3709
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3781:
	movl	$.Lhrdbf_C38, %esi
	movq	%rbp, %rdi
	xorl	%r12d, %r12d
	movl	$1, %r10d
	call .Lhrdbf_entry_hrdbf_local_fset
	jmp	.Lhrdbf_3720
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3785:
	movq	%rax, %rdx
	movl	$.Lhrdbf_C162, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ferr
.Lhrdbf_3723:
	xorl	%r12d, %r12d
	movl	$7, %r10d
	jmp	.Lhrdbf_3720
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3780:
	movq	%rax, %rdx
	movl	$.Lhrdbf_C158, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_ferr
	jmp	.Lhrdbf_3723
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3782:
	movl	$.Lhrdbf_C159, %esi
	movq	%rbp, %rdi
	xorl	%r12d, %r12d
	movl	$4, %r10d
	call .Lhrdbf_entry_hrdbf_local_fset
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fdec
	movl	$.Lhrdbf_C160, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fcat
	jmp	.Lhrdbf_3720
.Lhrdbf_3779:
	movq	%rax, 8(%rsp)
	movq	%rax, %rdx
	movl	$.Lhrdbf_C157, %esi
	jmp	.Lhrdbf_3776
.Lhrdbf_3740:
	cmpb	$1, 28(%rsi)
	jbe	.Lhrdbf_3775
	movl	$.Lhrdbf_C166, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fset
	jmp	.Lhrdbf_3738
.Lhrdbf_3783:
	movl	$.Lhrdbf_C158, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fset
	jmp	.Lhrdbf_3723
.Lhrdbf_3755:
	xorl	%r12d, %r12d
	jmp	.Lhrdbf_3720
.Lhrdbf_3788:
	cmpb	$48, (%rsi)
	jne	.Lhrdbf_3736
	cmpb	$0, 28(%rsi)
	jne	.Lhrdbf_3736
.Lhrdbf_3737:
	testb	$2, 28(%rsi)
	je	.Lhrdbf_3744
.Lhrdbf_3743:
	movl	34028(%rbp), %edx
	movq	%r12, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_load_memo
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	.Lhrdbf_3755
	movq	32960(%rbp), %rsi
	jmp	.Lhrdbf_3744
.Lhrdbf_3787:
	movl	$.Lhrdbf_C163, %esi
	movq	%rbp, %rdi
	xorl	%r12d, %r12d
	movl	$7, %r10d
	call .Lhrdbf_entry_hrdbf_local_fset
	jmp	.Lhrdbf_3720
.Lhrdbf_3736:
	movl	$.Lhrdbf_C164, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_local_fset
	jmp	.Lhrdbf_3738
	.size	hrdbf_file_open, .-hrdbf_file_open
	.p2align 4
	.globl	hrdbf_file_lock
	.type	hrdbf_file_lock, @function
hrdbf_file_lock:
.Lhrdbf_entry_hrdbf_file_lock:
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_3818
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$32, %rsp
	movl	34028(%rdi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_3798
	movl	34020(%rdi), %eax
	cmpl	$1, %eax
	je	.Lhrdbf_3793
	movl	34024(%rdi), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbf_3793
	cmpl	$3, %eax
	jne	.Lhrdbf_3798
	movl	32992(%rdi), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbf_3798
	pxor	%xmm0, %xmm0
	movl	$1, %r9d
	movq	%rsp, %rdx
	movdqa	.Lhrdbf_C167(%rip), %xmm3
	movaps	%xmm0, (%rsp)
	movq	34032(%rdi), %rdi
	movl	$37, %esi
	movl	$72, %r8d
	movw	%r9w, (%rsp)
	movaps	%xmm0, 16(%rsp)
	movups	%xmm3, 8(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3794:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3794
	testq	%rax, %rax
	js	.Lhrdbf_3798
	pxor	%xmm0, %xmm0
	movdqa	.Lhrdbf_C128(%rip), %xmm4
	movl	$1, %r8d
	movq	34032(%rbx), %rdi
	movaps	%xmm0, (%rsp)
	movl	$37, %esi
	movw	%r8w, (%rsp)
	movl	$72, %r8d
	movaps	%xmm0, 16(%rsp)
	movups	%xmm4, 8(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3795:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3795
	testq	%rax, %rax
	js	.Lhrdbf_3819
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_file_refresh_locked
	movq	%rsp, %rdx
	testl	%eax, %eax
	jne	.Lhrdbf_3820
	movl	$1, 34024(%rbx)
	.p2align 4
	.p2align 3
.Lhrdbf_3793:
	movl	$1, %eax
.Lhrdbf_3789:
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3819:
	pxor	%xmm0, %xmm0
	movl	$2, %esi
	movq	34032(%rbx), %rdi
	movl	$72, %r8d
	movaps	%xmm0, (%rsp)
	movaps	%xmm0, 16(%rsp)
	movw	%si, (%rsp)
	movl	$37, %esi
	movups	%xmm3, 8(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3797:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3797
	.p2align 4
	.p2align 3
.Lhrdbf_3798:
	xorl	%eax, %eax
	jmp	.Lhrdbf_3789
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3818:
	xorl	%eax, %eax
	ret
.Lhrdbf_3820:
	pxor	%xmm0, %xmm0
	movl	$2, %ecx
	movl	$37, %esi
	movq	34032(%rbx), %rdi
	movaps	%xmm0, (%rsp)
	movl	$72, %r8d
	movw	%cx, (%rsp)
	movaps	%xmm0, 16(%rsp)
	movups	%xmm4, 8(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3800:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3800
	pxor	%xmm0, %xmm0
	movl	$2, %eax
	movl	$37, %esi
	movq	34032(%rbx), %rdi
	movaps	%xmm0, (%rsp)
	movl	$72, %r8d
	movw	%ax, (%rsp)
	movaps	%xmm0, 16(%rsp)
	movups	%xmm3, 8(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3801:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3801
	xorl	%eax, %eax
	jmp	.Lhrdbf_3789
	.size	hrdbf_file_lock, .-hrdbf_file_lock
	.p2align 4
	.globl	hrdbf_file_rlock_at
	.type	hrdbf_file_rlock_at, @function
hrdbf_file_rlock_at:
.Lhrdbf_entry_hrdbf_file_rlock_at:
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_3859
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$32, %rsp
	movl	34028(%rdi), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_3823
	leaq	-1(%rsi), %rax
	movl	$4294967294, %edx
	movq	%rsi, %rbp
	cmpq	%rax, %rdx
	jb	.Lhrdbf_3823
	movl	34020(%rdi), %eax
	cmpl	$1, %eax
	je	.Lhrdbf_3825
	movl	34024(%rdi), %edi
	testl	%edi, %edi
	jne	.Lhrdbf_3825
	cmpl	$3, %eax
	jne	.Lhrdbf_3823
	movl	32992(%rbx), %esi
	testl	%esi, %esi
	je	.Lhrdbf_3828
	movl	%esi, %edx
	movq	%rbx, %rax
	leaq	(%rbx,%rdx,4), %rcx
	jmp	.Lhrdbf_3830
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3863:
	addq	$4, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbf_3862
.Lhrdbf_3830:
	movl	32996(%rax), %edx
	cmpq	%rdx, %rbp
	jne	.Lhrdbf_3863
.Lhrdbf_3829:
	movl	$1, %eax
	jmp	.Lhrdbf_3821
.Lhrdbf_3837:
	pxor	%xmm0, %xmm0
	movl	$2, %eax
	movl	$37, %esi
	movq	34032(%rbx), %rdi
	movaps	%xmm0, (%rsp)
	movl	$72, %r8d
	movaps	%xmm0, 16(%rsp)
	movw	%ax, (%rsp)
	movq	%r12, 8(%rsp)
	movq	$1, 16(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3839:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3839
	.p2align 4
	.p2align 3
.Lhrdbf_3823:
	xorl	%eax, %eax
.Lhrdbf_3821:
	addq	$32, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3859:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3825:
	movl	16(%rbx), %eax
	cmpq	%rbp, %rax
	setnb	%al
	addq	$32, %rsp
	popq	%rbx
	movzbl	%al, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3862:
	cmpl	$255, %esi
	ja	.Lhrdbf_3823
.Lhrdbf_3828:
	pxor	%xmm0, %xmm0
	movl	$1, %esi
	movq	%rsp, %rdx
	movabs	$9223372028264841216, %r12
	addq	%rbp, %r12
	movaps	%xmm0, (%rsp)
	movq	34032(%rbx), %rdi
	movl	$72, %r8d
	movaps	%xmm0, 16(%rsp)
	movq	%r12, 8(%rsp)
	movq	$1, 16(%rsp)
	movw	%si, (%rsp)
	movl	$37, %esi
	.p2align 4
	.p2align 3
.Lhrdbf_3832:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3832
	testq	%rax, %rax
	js	.Lhrdbf_3823
	pxor	%xmm0, %xmm0
	movdqa	.Lhrdbf_C128(%rip), %xmm3
	movl	$38, %esi
	movq	34032(%rbx), %rdi
	movaps	%xmm0, (%rsp)
	movl	$72, %r8d
	movaps	%xmm0, 16(%rsp)
	movups	%xmm3, 8(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3833:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3833
	testq	%rax, %rax
	js	.Lhrdbf_3864
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_file_refresh_locked
	pxor	%xmm0, %xmm0
	movl	$2, %edx
	movq	34032(%rbx), %rdi
	movaps	%xmm0, (%rsp)
	movl	%eax, %r9d
	movl	$37, %esi
	movl	$72, %r8d
	movw	%dx, (%rsp)
	movq	%rsp, %rdx
	movaps	%xmm0, 16(%rsp)
	movups	%xmm3, 8(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3836:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3836
	testl	%r9d, %r9d
	jne	.Lhrdbf_3837
	testq	%rax, %rax
	js	.Lhrdbf_3837
	cmpl	%ebp, 16(%rbx)
	jb	.Lhrdbf_3837
	movl	32992(%rbx), %eax
	leal	1(%rax), %edx
	movl	%edx, 32992(%rbx)
	movl	%ebp, 32996(%rbx,%rax,4)
	jmp	.Lhrdbf_3829
.Lhrdbf_3864:
	pxor	%xmm0, %xmm0
	movl	$2, %ecx
	movl	$37, %esi
	movq	34032(%rbx), %rdi
	movaps	%xmm0, (%rsp)
	movl	$72, %r8d
	movaps	%xmm0, 16(%rsp)
	movw	%cx, (%rsp)
	movq	%r12, 8(%rsp)
	movq	$1, 16(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3835:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3835
	jmp	.Lhrdbf_3823
	.size	hrdbf_file_rlock_at, .-hrdbf_file_rlock_at
	.p2align 4
	.globl	hrdbf_file_rlock
	.type	hrdbf_file_rlock, @function
hrdbf_file_rlock:
.Lhrdbf_entry_hrdbf_file_rlock:
	cmpb	$0, 39(%rdi)
	jne	.Lhrdbf_3865
	movq	24(%rdi), %rsi
	testq	%rsi, %rsi
	je	.Lhrdbf_3865
	movl	16(%rdi), %eax
	cmpq	%rsi, %rax
	jb	.Lhrdbf_3865
	jmp .Lhrdbf_entry_hrdbf_file_rlock_at
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3865:
	xorl	%eax, %eax
	ret
	.size	hrdbf_file_rlock, .-hrdbf_file_rlock
	.p2align 4
	.globl	hrdbf_file_runlock_at
	.type	hrdbf_file_runlock_at, @function
hrdbf_file_runlock_at:
.Lhrdbf_entry_hrdbf_file_runlock_at:
	cmpl	$3, 34020(%rdi)
	jne	.Lhrdbf_3890
	movl	34024(%rdi), %edx
	movq	%rdi, %r8
	testl	%edx, %edx
	jne	.Lhrdbf_3890
	leaq	-1(%rsi), %rax
	movl	$4294967294, %edx
	cmpq	%rax, %rdx
	jb	.Lhrdbf_3890
	movl	32992(%rdi), %edx
	testl	%edx, %edx
	je	.Lhrdbf_3890
	xorl	%r9d, %r9d
	jmp	.Lhrdbf_3879
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3873:
	addq	$1, %r9
	cmpq	%rdx, %r9
	je	.Lhrdbf_3890
.Lhrdbf_3879:
	movl	32996(%r8,%r9,4), %eax
	cmpq	%rsi, %rax
	jne	.Lhrdbf_3873
	subq	$40, %rsp
	pxor	%xmm0, %xmm0
	movl	$2, %eax
	movq	34032(%r8), %rdi
	movaps	%xmm0, (%rsp)
	movq	%rsp, %rdx
	movl	$72, %r10d
	movw	%ax, (%rsp)
	movabs	$9223372028264841216, %rax
	movaps	%xmm0, 16(%rsp)
	addq	%rax, %rsi
	movq	$1, 16(%rsp)
	movq	%rsi, 8(%rsp)
	movl	$37, %esi
	.p2align 4
	.p2align 3
.Lhrdbf_3874:
	movq	%r10, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3874
	movl	$7, %edx
	testq	%rax, %rax
	js	.Lhrdbf_3871
	movl	32992(%r8), %esi
	leal	1(%r9), %eax
	cmpl	%esi, %eax
	jnb	.Lhrdbf_3878
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_3877:
	movl	32996(%r8,%rax,4), %ecx
	leal	-1(%rax), %edx
	addq	$1, %rax
	movl	%ecx, 32996(%r8,%rdx,4)
	cmpl	%esi, %eax
	jb	.Lhrdbf_3877
.Lhrdbf_3878:
	subl	$1, %esi
	xorl	%edx, %edx
	movl	%esi, 32992(%r8)
.Lhrdbf_3871:
	movl	%edx, %eax
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3890:
	xorl	%eax, %eax
	ret
	.size	hrdbf_file_runlock_at, .-hrdbf_file_runlock_at
	.p2align 4
	.globl	hrdbf_file_unlock
	.type	hrdbf_file_unlock, @function
hrdbf_file_unlock:
.Lhrdbf_entry_hrdbf_file_unlock:
	cmpl	$3, 34020(%rdi)
	je	.Lhrdbf_3894
	xorl	%eax, %eax
	ret
.Lhrdbf_3894:
	pushq	%rbx
	movq	%rdi, %r9
	subq	$32, %rsp
	movl	34024(%rdi), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_3916
.Lhrdbf_3896:
	movl	32992(%r9), %eax
	movl	$1, %ebx
	pxor	%xmm0, %xmm0
	movabs	$9223372028264841216, %r10
	movq	%rsp, %rdx
	movl	$72, %r8d
	movl	$37, %esi
	.p2align 4
	.p2align 3
.Lhrdbf_3902:
	testl	%eax, %eax
	je	.Lhrdbf_3901
	subl	$1, %eax
	movl	$2, %r11d
	movaps	%xmm0, (%rsp)
	movabs	$4294967296, %rcx
	movl	32996(%r9,%rax,4), %eax
	movaps	%xmm0, 16(%rsp)
	movq	34032(%r9), %rdi
	movw	%r11w, (%rsp)
	testl	%eax, %eax
	cmovne	%rbx, %rcx
	addq	%r10, %rax
	movq	%rax, 8(%rsp)
	movq	%rcx, 16(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3904:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3904
	testq	%rax, %rax
	js	.Lhrdbf_3900
	movl	32992(%r9), %eax
	subl	$1, %eax
	cmpl	$3, 34020(%r9)
	movl	%eax, 32992(%r9)
	je	.Lhrdbf_3902
.Lhrdbf_3901:
	addq	$32, %rsp
	xorl	%eax, %eax
	popq	%rbx
	ret
.Lhrdbf_3900:
	addq	$32, %rsp
	movl	$7, %eax
	popq	%rbx
	ret
.Lhrdbf_3916:
	pxor	%xmm0, %xmm0
	movl	$2, %eax
	movq	%rsp, %rdx
	movl	$37, %esi
	movaps	%xmm0, (%rsp)
	movq	34032(%rdi), %rdi
	movl	$72, %r8d
	movaps	%xmm0, 16(%rsp)
	movdqa	.Lhrdbf_C128(%rip), %xmm0
	movw	%ax, (%rsp)
	movups	%xmm0, 8(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3897:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3897
	testq	%rax, %rax
	js	.Lhrdbf_3900
	pxor	%xmm0, %xmm0
	movl	$2, %ebx
	movl	$37, %esi
	movq	34032(%r9), %rdi
	movaps	%xmm0, (%rsp)
	movl	$72, %r8d
	movaps	%xmm0, 16(%rsp)
	movdqa	.Lhrdbf_C167(%rip), %xmm0
	movw	%bx, (%rsp)
	movups	%xmm0, 8(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3899:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3899
	testq	%rax, %rax
	js	.Lhrdbf_3900
	cmpl	$3, 34020(%r9)
	movl	$0, 34024(%r9)
	je	.Lhrdbf_3896
	jmp	.Lhrdbf_3901
	.size	hrdbf_file_unlock, .-hrdbf_file_unlock
	.p2align 4
	.globl	hrdbf_file_write_record
	.type	hrdbf_file_write_record, @function
hrdbf_file_write_record:
.Lhrdbf_entry_hrdbf_file_write_record:
	movl	34028(%rdi), %r11d
	movq	%rdi, %r8
	movq	%rsi, %r10
	testl	%r11d, %r11d
	jne	.Lhrdbf_3918
	cmpl	$4, 34020(%rdi)
	movl	$6, %eax
	jne	.Lhrdbf_3970
.Lhrdbf_3918:
	cmpb	$0, 34040(%r8)
	movl	$6, %eax
	je	.Lhrdbf_3970
	cmpb	$0, 40(%r8)
	je	.Lhrdbf_3970
	subq	$40, %rsp
	cmpl	$3, 34020(%r8)
	je	.Lhrdbf_3920
.Lhrdbf_3973:
	movl	$1, %eax
	testq	%r10, %r10
	je	.Lhrdbf_3917
	movl	16(%r8), %edx
	movl	$1, %eax
	cmpq	%r10, %rdx
	jb	.Lhrdbf_3917
.Lhrdbf_3929:
	movzwl	34(%r8), %edx
	subq	$1, %r10
	movzwl	32(%r8), %eax
	movl	$18, %r9d
	movq	32960(%r8), %rsi
	imulq	%rdx, %r10
	addq	%rax, %r10
	addq	%r10, %rsi
	testq	%rdx, %rdx
	je	.Lhrdbf_3922
	.p2align 4
	.p2align 3
.Lhrdbf_3921:
	movq	34032(%r8), %rdi
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3921
	testq	%rax, %rax
	jle	.Lhrdbf_3949
	cmpq	%rax, %rdx
	jb	.Lhrdbf_3949
	addq	%rax, %rsi
	addq	%rax, %r10
	subq	%rax, %rdx
	jne	.Lhrdbf_3921
.Lhrdbf_3922:
	cmpl	$3, 34020(%r8)
	je	.Lhrdbf_3974
.Lhrdbf_3931:
	xorl	%eax, %eax
.Lhrdbf_3917:
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3970:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3920:
	movl	34024(%r8), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_3973
	movl	32992(%r8), %edx
	testl	%edx, %edx
	je	.Lhrdbf_3917
	movq	%r8, %rax
	leaq	(%r8,%rdx,4), %rcx
	jmp	.Lhrdbf_3925
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3976:
	addq	$4, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbf_3975
.Lhrdbf_3925:
	movl	32996(%rax), %edx
	cmpq	%rdx, %r10
	jne	.Lhrdbf_3976
	movl	$1, %eax
	testq	%r10, %r10
	je	.Lhrdbf_3917
	movl	16(%r8), %edx
	cmpq	%r10, %rdx
	jb	.Lhrdbf_3917
	pxor	%xmm0, %xmm0
	movl	$1, %eax
	movq	%rsp, %rdx
	movl	$38, %esi
	movaps	%xmm0, (%rsp)
	movq	34032(%r8), %rdi
	movl	$72, %r9d
	movaps	%xmm0, 16(%rsp)
	movdqa	.Lhrdbf_C128(%rip), %xmm0
	movw	%ax, (%rsp)
	movups	%xmm0, 8(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3928:
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3928
	testq	%rax, %rax
	jns	.Lhrdbf_3929
	jmp	.Lhrdbf_3937
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3949:
	cmpl	$3, 34020(%r8)
	je	.Lhrdbf_3977
.Lhrdbf_3937:
	movl	$7, %eax
	jmp	.Lhrdbf_3917
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3974:
	movl	34024(%r8), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_3931
	pxor	%xmm0, %xmm0
	movl	$2, %edx
	movl	$37, %esi
	movq	34032(%r8), %rdi
	movaps	%xmm0, (%rsp)
	movl	$72, %r8d
	movaps	%xmm0, 16(%rsp)
	movdqa	.Lhrdbf_C128(%rip), %xmm0
	movw	%dx, (%rsp)
	movq	%rsp, %rdx
	movups	%xmm0, 8(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3938:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3938
	testq	%rax, %rax
	js	.Lhrdbf_3937
	xorl	%eax, %eax
	jmp	.Lhrdbf_3917
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3975:
	movl	$6, %eax
	jmp	.Lhrdbf_3917
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3977:
	movl	34024(%r8), %edi
	testl	%edi, %edi
	jne	.Lhrdbf_3937
	pxor	%xmm0, %xmm0
	movl	$2, %esi
	movq	34032(%r8), %rdi
	movq	%rsp, %rdx
	movaps	%xmm0, (%rsp)
	movl	$72, %r8d
	movaps	%xmm0, 16(%rsp)
	movdqa	.Lhrdbf_C128(%rip), %xmm0
	movw	%si, (%rsp)
	movl	$37, %esi
	movups	%xmm0, 8(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_3936:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_3936
	jmp	.Lhrdbf_3937
	.size	hrdbf_file_write_record, .-hrdbf_file_write_record
	.p2align 4
	.globl	hrdbf_file_append_ex
	.type	hrdbf_file_append_ex, @function
hrdbf_file_append_ex:
.Lhrdbf_entry_hrdbf_file_append_ex:
	movl	34028(%rdi), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_3978
	cmpb	$0, 34040(%rdi)
	je	.Lhrdbf_3978
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_3978
	cmpl	$3, 34020(%rdi)
	je	.Lhrdbf_3985
.Lhrdbf_3980:
	jmp .Lhrdbf_entry_hrdbf_file_append_ex.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3985:
	movl	34024(%rdi), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_3980
.Lhrdbf_3978:
	movl	$6, %eax
	ret
	.size	hrdbf_file_append_ex, .-hrdbf_file_append_ex
	.p2align 4
	.globl	hrdbf_file_append
	.type	hrdbf_file_append, @function
hrdbf_file_append:
.Lhrdbf_entry_hrdbf_file_append:
	movl	34028(%rdi), %edx
	testl	%edx, %edx
	je	.Lhrdbf_3986
	cmpb	$0, 34040(%rdi)
	je	.Lhrdbf_3986
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_3986
	cmpl	$3, 34020(%rdi)
	je	.Lhrdbf_3993
.Lhrdbf_3988:
	xorl	%edx, %edx
	jmp .Lhrdbf_entry_hrdbf_file_append_ex.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_3993:
	movl	34024(%rdi), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_3988
.Lhrdbf_3986:
	movl	$6, %eax
	ret
	.size	hrdbf_file_append, .-hrdbf_file_append
	.p2align 4
	.globl	hrdbf_file_write_memo
	.type	hrdbf_file_write_memo, @function
hrdbf_file_write_memo:
.Lhrdbf_entry_hrdbf_file_write_memo:
	movl	34028(%rdi), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_4010
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$56, %rsp
	cmpb	$0, 34056(%rdi)
	je	.Lhrdbf_4013
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_4013
	cmpl	$3, 34020(%rdi)
	movq	%rsi, %rbp
	movq	%rdx, %r13
	movq	%rcx, %r12
	jne	.Lhrdbf_3996
	movl	34024(%rdi), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_3996
	movl	32992(%rdi), %edx
	movq	24(%rdi), %rcx
	testl	%edx, %edx
	je	.Lhrdbf_4013
	movq	%rdi, %rax
	leaq	(%rdi,%rdx,4), %rsi
	jmp	.Lhrdbf_3999
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4031:
	addq	$4, %rax
	cmpq	%rax, %rsi
	je	.Lhrdbf_4013
.Lhrdbf_3999:
	movl	32996(%rax), %edx
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_4031
	pxor	%xmm0, %xmm0
	movl	$1, %eax
	movl	$38, %esi
	movq	34032(%rbx), %rdi
	movaps	%xmm0, 16(%rsp)
	movl	$72, %r8d
	movaps	%xmm0, 32(%rsp)
	movdqa	.Lhrdbf_C128(%rip), %xmm0
	movw	%ax, 16(%rsp)
	movups	%xmm0, 24(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_4000:
	movq	%r8, %rax
	leaq	16(%rsp), %rdx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_4000
	movl	$7, %r8d
	testq	%rax, %rax
	js	.Lhrdbf_3994
	movq	34048(%rbx), %rdi
	leaq	8(%rsp), %rdx
	movl	$512, %esi
	movq	$0, 8(%rsp)
	movq	32976(%rbx), %r14
	movq	32984(%rbx), %r15
	call .Lhrdbf_entry_hrdbf_refresh_bytes.constprop.0
	movq	%rax, %rdi
	testq	%rax, %rax
	je	.Lhrdbf_4002
	movq	8(%rsp), %rsi
	cmpq	32984(%rbx), %rsi
	jnb	.Lhrdbf_4003
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_4002:
	movl	$7, %r8d
.Lhrdbf_4004:
	pxor	%xmm1, %xmm1
	movl	$2, %edx
	movl	$37, %esi
	movq	34032(%rbx), %rdi
	movaps	%xmm1, 16(%rsp)
	movl	$72, %r9d
	movw	%dx, 16(%rsp)
	movaps	%xmm1, 32(%rsp)
	movups	%xmm0, 24(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_4008:
	movq	%r9, %rax
	leaq	16(%rsp), %rdx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_4008
	testq	%rax, %rax
	movl	$7, %eax
	cmovs	%eax, %r8d
	jmp	.Lhrdbf_3994
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4013:
	movl	$6, %r8d
.Lhrdbf_3994:
	addq	$56, %rsp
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
.Lhrdbf_3996:
	addq	$56, %rsp
	movq	%r12, %rcx
	movq	%r13, %rdx
	movq	%rbp, %rsi
	movq	%rbx, %rdi
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp .Lhrdbf_entry_hrdbf_file_write_memo_locked.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4010:
	movl	$6, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4003:
	movl	34028(%rbx), %ecx
	movq	%rax, 48(%rbx)
	movl	$6, %r8d
	movq	%rax, 32976(%rbx)
	movq	%rsi, 32984(%rbx)
	movq	%rsi, 56(%rbx)
	testl	%ecx, %ecx
	je	.Lhrdbf_4005
	cmpb	$0, 34056(%rbx)
	je	.Lhrdbf_4005
	cmpb	$0, 40(%rbx)
	je	.Lhrdbf_4005
	movq	%r12, %rcx
	movq	%r13, %rdx
	movq	%rbp, %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_file_write_memo_locked.part.0
	movl	%eax, %r8d
.Lhrdbf_4005:
	testq	%r14, %r14
	je	.Lhrdbf_4004
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r14, %rdi
	movq	%r15, %rsi
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_4004
	jmp	.Lhrdbf_4002
	.size	hrdbf_file_write_memo, .-hrdbf_file_write_memo
	.p2align 4
	.globl	hrntx_find_field
	.type	hrntx_find_field, @function
hrntx_find_field:
.Lhrdbf_entry_hrntx_find_field:
	movq	%rdx, %r9
	subq	$1, %rdx
	pushq	%rbp
	pushq	%rbx
	movzwl	36(%rdi), %ebp
	cmpq	$10, %rdx
	ja	.Lhrdbf_4032
	testw	%bp, %bp
	je	.Lhrdbf_4042
	movq	%rdi, %rbx
	movq	%rsi, %r10
	movq	%rdi, %r8
	xorl	%r11d, %r11d
	.p2align 4
	.p2align 3
.Lhrdbf_4034:
	xorl	%ecx, %ecx
	.p2align 4
	.p2align 3
.Lhrdbf_4041:
	movzbl	64(%r8,%rcx), %eax
	testb	%al, %al
	je	.Lhrdbf_4036
	movzbl	(%r10,%rcx), %edx
	leal	-97(%rdx), %edi
	leal	-32(%rdx), %esi
	cmpb	$26, %dil
	leal	-97(%rax), %edi
	cmovb	%esi, %edx
	leal	-32(%rax), %esi
	cmpb	$26, %dil
	cmovb	%esi, %eax
	cmpb	%dl, %al
	jne	.Lhrdbf_4036
	addq	$1, %rcx
	cmpq	%rcx, %r9
	jne	.Lhrdbf_4041
.Lhrdbf_4035:
	cmpq	$11, %rcx
	je	.Lhrdbf_4045
	movl	%r11d, %eax
	salq	$4, %rax
	addq	%rbx, %rax
	cmpb	$0, 64(%rcx,%rax)
	je	.Lhrdbf_4045
.Lhrdbf_4040:
	addl	$1, %r11d
	addq	$16, %r8
	cmpl	%ebp, %r11d
	jne	.Lhrdbf_4034
.Lhrdbf_4032:
	movl	%ebp, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4036:
	cmpq	%rcx, %r9
	jne	.Lhrdbf_4040
	jmp	.Lhrdbf_4035
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4045:
	movl	%r11d, %ebp
	popq	%rbx
	movl	%ebp, %eax
	popq	%rbp
	ret
.Lhrdbf_4042:
	xorl	%ebp, %ebp
	jmp	.Lhrdbf_4032
	.size	hrntx_find_field, .-hrntx_find_field
	.section	.rodata
.Lhrdbf_C168:
	.string	".NOT."
.Lhrdbf_C169:
	.string	"!"
.Lhrdbf_C170:
	.string	"("
.Lhrdbf_C171:
	.string	".T."
.Lhrdbf_C172:
	.string	".F."
.Lhrdbf_C173:
	.string	"=="
.Lhrdbf_C174:
	.string	"<>"
.Lhrdbf_C175:
	.string	"!="
.Lhrdbf_C176:
	.string	"<="
.Lhrdbf_C177:
	.string	">="
.Lhrdbf_C178:
	.string	"="
.Lhrdbf_C179:
	.string	"<"
.Lhrdbf_C180:
	.string	">"
	.text
	.p2align 4
	.type	hrdbf_local_cxprimary, @function
hrdbf_local_cxprimary:
.Lhrdbf_entry_hrdbf_local_cxprimary:
	pushq	%r15
	pushq	%r14
	xorl	%r14d, %r14d
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$40, %rsp
	movl	24(%rdi), %ebp
	cmpl	$15, %ebp
	jbe	.Lhrdbf_4237
.Lhrdbf_4050:
	addq	$40, %rsp
	movl	%r14d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4237:
	leal	1(%rbp), %eax
	movl	$.Lhrdbf_C168, %esi
	movq	%rdi, %rbx
	movl	%eax, 24(%rdi)
	call .Lhrdbf_entry_hrdbf_local_cxtok
	testl	%eax, %eax
	jne	.Lhrdbf_4055
	movl	$.Lhrdbf_C169, %esi
	call .Lhrdbf_entry_hrdbf_local_cxtok
	testl	%eax, %eax
	je	.Lhrdbf_4238
.Lhrdbf_4055:
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_cxprimary
	movl	%eax, %r14d
	movl	24(%rbx), %eax
	leal	-1(%rax), %ebp
	testl	%r14d, %r14d
	je	.Lhrdbf_4054
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.Lhrdbf_4127
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-128, 64(%rdx,%rax)
.Lhrdbf_4054:
	movl	%ebp, 24(%rbx)
	jmp	.Lhrdbf_4050
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4238:
	movl	$.Lhrdbf_C170, %esi
	call .Lhrdbf_entry_hrdbf_local_cxtok
	movl	%eax, %r14d
	testl	%eax, %eax
	jne	.Lhrdbf_4239
	movl	$.Lhrdbf_C171, %esi
	call .Lhrdbf_entry_hrdbf_local_cxtok
	testl	%eax, %eax
	je	.Lhrdbf_4059
	movq	32(%rdi), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.Lhrdbf_4054
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-125, 64(%rdx,%rax)
.Lhrdbf_4236:
	movl	$1, %r14d
	jmp	.Lhrdbf_4054
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4127:
	xorl	%r14d, %r14d
	jmp	.Lhrdbf_4054
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4239:
	call .Lhrdbf_entry_hrdbf_local_cxor
	movl	%eax, %r14d
	testl	%eax, %eax
	jne	.Lhrdbf_4058
.Lhrdbf_4235:
	movl	24(%rbx), %eax
	leal	-1(%rax), %ebp
	jmp	.Lhrdbf_4054
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4059:
	movl	$.Lhrdbf_C172, %esi
	call .Lhrdbf_entry_hrdbf_local_cxtok
	testl	%eax, %eax
	je	.Lhrdbf_4240
	movq	32(%rdi), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.Lhrdbf_4054
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-124, 64(%rdx,%rax)
	jmp	.Lhrdbf_4236
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4058:
	movl	$.Lhrdbf_C23, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_cxtok
	movl	%eax, %r14d
	jmp	.Lhrdbf_4235
.Lhrdbf_4240:
	movq	16(%rdi), %r15
	movq	8(%rdi), %r13
	movq	%r15, %r12
	cmpq	%r13, %r15
	jnb	.Lhrdbf_4064
	movq	(%rdi), %rdx
	jmp	.Lhrdbf_4065
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4067:
	addq	$1, %r15
	movq	%r15, 16(%rbx)
	cmpq	%r13, %r15
	je	.Lhrdbf_4241
.Lhrdbf_4065:
	movzbl	(%rdx,%r15), %eax
	cmpb	$32, %al
	je	.Lhrdbf_4067
	cmpb	$9, %al
	je	.Lhrdbf_4067
	movq	16(%rbx), %r12
	cmpq	%r13, %r12
	jnb	.Lhrdbf_4068
	movabs	$288230372997595135, %rsi
	jmp	.Lhrdbf_4072
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4069:
	subl	$65, %eax
	cmpb	$57, %al
	ja	.Lhrdbf_4068
	btq	%rax, %rsi
	jnc	.Lhrdbf_4068
.Lhrdbf_4070:
	addq	$1, %r12
	movq	%r12, 16(%rbx)
	cmpq	%r13, %r12
	je	.Lhrdbf_4068
.Lhrdbf_4072:
	movzbl	(%rdx,%r12), %eax
	cmpb	$57, %al
	ja	.Lhrdbf_4069
	cmpb	$47, %al
	ja	.Lhrdbf_4070
.Lhrdbf_4068:
	movq	%r12, %rax
	subq	%r15, %rax
	cmpq	$7, %rax
	je	.Lhrdbf_4213
.Lhrdbf_4234:
	movq	16(%rbx), %r12
.Lhrdbf_4064:
	cmpq	%r12, %r15
	jnb	.Lhrdbf_4054
	movq	40(%rbx), %rax
	movq	(%rbx), %rcx
	movq	%r12, %rdx
	subq	%r15, %rdx
	leaq	(%rcx,%r15), %rsi
	movq	%rax, %rdi
	movq	%rax, %r15
	movq	%rcx, 8(%rsp)
	movq	%rax, 16(%rsp)
	call .Lhrdbf_entry_hrntx_find_field
	movzwl	36(%r15), %r15d
	movl	%eax, %r12d
	cmpl	%r15d, %eax
	jnb	.Lhrdbf_4054
	cmpl	$126, %r12d
	ja	.Lhrdbf_4054
	movl	$.Lhrdbf_C173, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_cxtok
	testl	%eax, %eax
	jne	.Lhrdbf_4084
	movl	$.Lhrdbf_C174, %esi
	call .Lhrdbf_entry_hrdbf_local_cxtok
	testl	%eax, %eax
	jne	.Lhrdbf_4085
	movl	$.Lhrdbf_C175, %esi
	call .Lhrdbf_entry_hrdbf_local_cxtok
	testl	%eax, %eax
	jne	.Lhrdbf_4085
	movl	$.Lhrdbf_C176, %esi
	call .Lhrdbf_entry_hrdbf_local_cxtok
	testl	%eax, %eax
	jne	.Lhrdbf_4130
	movl	$.Lhrdbf_C177, %esi
	call .Lhrdbf_entry_hrdbf_local_cxtok
	testl	%eax, %eax
	movl	%eax, 28(%rsp)
	jne	.Lhrdbf_4131
	movl	$.Lhrdbf_C178, %esi
	call .Lhrdbf_entry_hrdbf_local_cxtok
	movl	28(%rsp), %r9d
	movl	%eax, %edx
	movl	%r12d, %eax
	testl	%edx, %edx
	jne	.Lhrdbf_4086
	movl	$.Lhrdbf_C179, %esi
	call .Lhrdbf_entry_hrdbf_local_cxtok
	testl	%eax, %eax
	jne	.Lhrdbf_4132
	movl	$.Lhrdbf_C180, %esi
	call .Lhrdbf_entry_hrdbf_local_cxtok
	movq	16(%rsp), %rcx
	movl	$4, %r9d
	movl	%eax, %esi
	movl	%r12d, %eax
	movq	%rax, %rdx
	salq	$4, %rdx
	movzbl	75(%rdx,%rcx), %edx
	testl	%esi, %esi
	je	.Lhrdbf_4242
.Lhrdbf_4086:
	movq	16(%rsp), %rcx
	movq	%rax, %rdx
	salq	$4, %rdx
	cmpb	$78, 75(%rdx,%rcx)
	jne	.Lhrdbf_4054
.Lhrdbf_4125:
	movq	16(%rsp), %rcx
	salq	$4, %rax
	addq	%rcx, %rax
	cmpb	$16, 76(%rax)
	ja	.Lhrdbf_4054
	movzbl	77(%rax), %ecx
	cmpb	$16, %cl
	ja	.Lhrdbf_4054
	jmp	.Lhrdbf_4090
.Lhrdbf_4244:
	movq	8(%rsp), %rsi
	movzbl	(%rsi,%rax), %edx
	cmpb	$32, %dl
	je	.Lhrdbf_4092
	cmpb	$9, %dl
	jne	.Lhrdbf_4243
.Lhrdbf_4092:
	addq	$1, %rax
	movq	%rax, 16(%rbx)
.Lhrdbf_4090:
	movq	16(%rbx), %rax
	cmpq	%r13, %rax
	jb	.Lhrdbf_4244
	jmp	.Lhrdbf_4098
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4241:
	movq	%r15, %r12
	jmp	.Lhrdbf_4064
.Lhrdbf_4213:
	movzbl	(%rdx,%r15), %eax
	leal	-97(%rax), %edi
	leal	-32(%rax), %esi
	cmpb	$26, %dil
	cmovb	%esi, %eax
	cmpb	$68, %al
	jne	.Lhrdbf_4234
	movzbl	1(%rdx,%r15), %eax
	leal	-97(%rax), %esi
	cmpb	$25, %sil
	ja	.Lhrdbf_4076
	subl	$32, %eax
.Lhrdbf_4076:
	cmpb	$69, %al
	jne	.Lhrdbf_4234
	movzbl	2(%rdx,%r15), %eax
	leal	-97(%rax), %esi
	cmpb	$25, %sil
	ja	.Lhrdbf_4077
	subl	$32, %eax
.Lhrdbf_4077:
	cmpb	$76, %al
	jne	.Lhrdbf_4234
	movzbl	3(%rdx,%r15), %eax
	leal	-97(%rax), %esi
	cmpb	$25, %sil
	ja	.Lhrdbf_4078
	subl	$32, %eax
.Lhrdbf_4078:
	cmpb	$69, %al
	jne	.Lhrdbf_4234
	movzbl	4(%rdx,%r15), %eax
	leal	-97(%rax), %esi
	cmpb	$25, %sil
	ja	.Lhrdbf_4079
	subl	$32, %eax
.Lhrdbf_4079:
	cmpb	$84, %al
	jne	.Lhrdbf_4234
	movzbl	5(%rdx,%r15), %eax
	leal	-97(%rax), %esi
	cmpb	$25, %sil
	ja	.Lhrdbf_4080
	subl	$32, %eax
.Lhrdbf_4080:
	cmpb	$69, %al
	jne	.Lhrdbf_4234
	movzbl	6(%rdx,%r15), %eax
	leal	-97(%rax), %edx
	cmpb	$25, %dl
	ja	.Lhrdbf_4081
	subl	$32, %eax
.Lhrdbf_4081:
	cmpb	$68, %al
	jne	.Lhrdbf_4234
	movl	$.Lhrdbf_C170, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_cxtok
	testl	%eax, %eax
	jne	.Lhrdbf_4245
	movq	%r12, 16(%rbx)
	jmp	.Lhrdbf_4064
.Lhrdbf_4242:
	cmpb	$76, %dl
	jne	.Lhrdbf_4054
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.Lhrdbf_4054
	leal	1(%rax), %ecx
	addl	$1, %r12d
	movl	%ecx, 60(%rdx)
	movb	%r12b, 64(%rdx,%rax)
	jmp	.Lhrdbf_4236
.Lhrdbf_4085:
	movl	$1, %r9d
	movl	%r12d, %eax
	jmp	.Lhrdbf_4086
.Lhrdbf_4084:
	movl	%r12d, %eax
	movq	16(%rsp), %rcx
	movq	%rax, %rdx
	salq	$4, %rdx
	movzbl	75(%rdx,%rcx), %edx
	cmpb	$78, %dl
	je	.Lhrdbf_4246
	cmpb	$67, %dl
	je	.Lhrdbf_4114
	jmp	.Lhrdbf_4054
.Lhrdbf_4247:
	movq	8(%rsp), %rcx
	movzbl	(%rcx,%rax), %edx
	cmpb	$32, %dl
	je	.Lhrdbf_4116
	cmpb	$9, %dl
	jne	.Lhrdbf_4117
.Lhrdbf_4116:
	addq	$1, %rax
	movq	%rax, 16(%rbx)
.Lhrdbf_4114:
	movq	16(%rbx), %rax
	cmpq	%r13, %rax
	jb	.Lhrdbf_4247
	cmpq	%rax, %r13
	je	.Lhrdbf_4054
.Lhrdbf_4117:
	movq	8(%rsp), %rcx
	leaq	(%rcx,%rax), %r9
	movzbl	(%r9), %edx
	cmpb	$39, %dl
	je	.Lhrdbf_4138
	cmpb	$34, %dl
	jne	.Lhrdbf_4054
.Lhrdbf_4138:
	leaq	1(%rax), %rsi
	movq	%rsi, 16(%rbx)
	movq	%rsi, %rax
	movzbl	(%r9), %edi
	jmp	.Lhrdbf_4119
.Lhrdbf_4248:
	movq	8(%rsp), %rcx
	movzbl	(%rcx,%rax), %edx
	cmpb	%dl, %dil
	je	.Lhrdbf_4122
	subl	$32, %edx
	addq	$1, %rax
	cmpb	$94, %dl
	ja	.Lhrdbf_4054
	movq	%rax, 16(%rbx)
.Lhrdbf_4119:
	cmpq	%r13, %rax
	jb	.Lhrdbf_4248
	cmpq	%rax, %r13
	je	.Lhrdbf_4054
.Lhrdbf_4122:
	movq	%rax, %r11
	subq	%rsi, %r11
	cmpq	$63, %r11
	ja	.Lhrdbf_4054
	movq	32(%rbx), %rdx
	movl	60(%rdx), %ecx
	cmpl	$63, %ecx
	ja	.Lhrdbf_4054
	leal	1(%rcx), %r10d
	movl	%ecx, %edi
	movl	%r10d, 60(%rdx)
	movb	$-120, 64(%rdx,%rdi)
	cmpl	$64, %r10d
	je	.Lhrdbf_4054
	leal	2(%rcx), %edi
	addl	$1, %r12d
	movl	%edi, 60(%rdx)
	movb	%r12b, 64(%rdx,%r10)
	cmpl	$64, %edi
	je	.Lhrdbf_4054
	addl	$3, %ecx
	movl	%ecx, 60(%rdx)
	movl	%eax, %ecx
	subl	%esi, %ecx
	xorl	%esi, %esi
	movb	%cl, 64(%rdx,%rdi)
.Lhrdbf_4123:
	cmpq	%rsi, %r11
	je	.Lhrdbf_4249
	movl	60(%rdx), %ecx
	cmpl	$63, %ecx
	ja	.Lhrdbf_4054
	addq	$1, %rsi
	leal	1(%rcx), %r8d
	movzbl	(%r9,%rsi), %edi
	movl	%r8d, 60(%rdx)
	movb	%dil, 64(%rdx,%rcx)
	jmp	.Lhrdbf_4123
.Lhrdbf_4246:
	movl	$6, %r9d
	jmp	.Lhrdbf_4125
.Lhrdbf_4131:
	movl	$5, %r9d
	movl	%r12d, %eax
	jmp	.Lhrdbf_4086
.Lhrdbf_4130:
	movl	$3, %r9d
	movl	%r12d, %eax
	jmp	.Lhrdbf_4086
.Lhrdbf_4249:
	addq	$1, %rax
	movq	%rax, 16(%rbx)
	jmp	.Lhrdbf_4236
.Lhrdbf_4251:
	movq	8(%rsp), %rsi
	movzbl	(%rsi,%rax), %edx
	leaq	1(%rax), %rsi
	cmpb	$32, %dl
	je	.Lhrdbf_4100
	cmpb	$9, %dl
	jne	.Lhrdbf_4250
.Lhrdbf_4100:
	movq	%rsi, 16(%rbx)
	movq	%rsi, %rax
.Lhrdbf_4098:
	cmpq	%r13, %rax
	jb	.Lhrdbf_4251
	xorl	%r15d, %r15d
	leaq	1(%rax), %rsi
.Lhrdbf_4099:
	movl	%r9d, 28(%rsp)
	xorl	%r11d, %r11d
	xorl	%eax, %eax
	xorl	%r10d, %r10d
	xorl	%edi, %edi
.Lhrdbf_4107:
	leaq	-1(%rsi), %rdx
	cmpq	%r13, %rdx
	jnb	.Lhrdbf_4104
	movq	8(%rsp), %r8
	movzbl	-1(%r8,%rsi), %edx
	cmpl	$46, %edx
	jne	.Lhrdbf_4103
	testl	%r11d, %r11d
	jne	.Lhrdbf_4103
	cmpq	%r13, %rsi
	jb	.Lhrdbf_4252
.Lhrdbf_4104:
	movl	28(%rsp), %r9d
	testl	%eax, %eax
	je	.Lhrdbf_4054
	movabs	$922337203685477580, %rax
	jmp	.Lhrdbf_4109
.Lhrdbf_4111:
	cmpq	%rdi, %rax
	jb	.Lhrdbf_4054
	imulq	$10, %rdi, %rdi
	addl	$1, %r10d
.Lhrdbf_4109:
	cmpl	%ecx, %r10d
	jb	.Lhrdbf_4111
	testl	%r15d, %r15d
	je	.Lhrdbf_4112
	negq	%rdi
.Lhrdbf_4112:
	movq	32(%rbx), %rsi
	movl	60(%rsi), %eax
	cmpl	$63, %eax
	ja	.Lhrdbf_4054
	leal	1(%rax), %ecx
	movl	%eax, %edx
	movl	%ecx, 60(%rsi)
	movb	$-122, 64(%rsi,%rdx)
	cmpl	$64, %ecx
	je	.Lhrdbf_4054
	leal	2(%rax), %edx
	addl	$1, %r12d
	movl	%edx, 60(%rsi)
	movb	%r12b, 64(%rsi,%rcx)
	cmpl	$64, %edx
	je	.Lhrdbf_4054
	addl	$3, %eax
	xorl	%ecx, %ecx
	movl	%eax, 60(%rsi)
	movb	%r9b, 64(%rsi,%rdx)
.Lhrdbf_4113:
	cmpl	$63, %eax
	ja	.Lhrdbf_4054
	leal	1(%rax), %edx
	movl	%edx, 60(%rsi)
	movq	%rdi, %rdx
	shrq	%cl, %rdx
	addl	$8, %ecx
	movb	%dl, 64(%rsi,%rax)
	addq	$1, %rax
	cmpl	$64, %ecx
	jne	.Lhrdbf_4113
	jmp	.Lhrdbf_4236
.Lhrdbf_4252:
	movzbl	(%r8,%rsi), %edx
	movb	%dl, 16(%rsp)
	subl	$48, %edx
	cmpb	$9, %dl
	ja	.Lhrdbf_4104
	movq	%rsi, 16(%rbx)
	movl	$1, %r11d
.Lhrdbf_4105:
	addq	$1, %rsi
	jmp	.Lhrdbf_4107
.Lhrdbf_4103:
	leal	-48(%rdx), %r8d
	cmpl	$9, %r8d
	ja	.Lhrdbf_4104
	movq	%rsi, 16(%rbx)
	cmpl	%ecx, %r10d
	jb	.Lhrdbf_4106
	testl	%r11d, %r11d
	je	.Lhrdbf_4106
	cmpl	$48, %edx
	jne	.Lhrdbf_4054
	movl	$1, %r11d
	movl	$1, %eax
	jmp	.Lhrdbf_4105
.Lhrdbf_4106:
	movabs	$9223372036854775807, %rax
	movl	$10, %r9d
	xorl	%edx, %edx
	subq	%r8, %rax
	divq	%r9
	cmpq	%rdi, %rax
	jb	.Lhrdbf_4054
	imulq	$10, %rdi, %rdi
	movl	$1, %eax
	addq	%r8, %rdi
	testl	%r11d, %r11d
	je	.Lhrdbf_4105
	addl	$1, %r10d
	movl	%r11d, %eax
	jmp	.Lhrdbf_4105
.Lhrdbf_4132:
	movl	$2, %r9d
	movl	%r12d, %eax
	jmp	.Lhrdbf_4086
.Lhrdbf_4245:
	movl	$.Lhrdbf_C23, %esi
	call .Lhrdbf_entry_hrdbf_local_cxtok
	movl	%eax, %r14d
	testl	%eax, %eax
	je	.Lhrdbf_4054
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.Lhrdbf_4127
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-123, 64(%rdx,%rax)
	jmp	.Lhrdbf_4054
.Lhrdbf_4243:
	subl	$65, %edx
	addq	%rax, %rsi
	cmpb	$57, %dl
	ja	.Lhrdbf_4098
	movabs	$288230372997595135, %r11
	btq	%rdx, %r11
	jnc	.Lhrdbf_4098
	movq	%rax, %rdx
	jmp	.Lhrdbf_4097
.Lhrdbf_4093:
	subl	$65, %edi
	cmpb	$57, %dil
	ja	.Lhrdbf_4095
	btq	%rdi, %r11
	jnc	.Lhrdbf_4095
.Lhrdbf_4094:
	addq	$1, %rdx
	movq	%rdx, 16(%rbx)
	cmpq	%r13, %rdx
	je	.Lhrdbf_4095
.Lhrdbf_4097:
	movq	8(%rsp), %rdi
	movzbl	(%rdi,%rdx), %edi
	cmpb	$57, %dil
	ja	.Lhrdbf_4093
	cmpb	$47, %dil
	ja	.Lhrdbf_4094
.Lhrdbf_4095:
	movq	16(%rsp), %r13
	subq	%rax, %rdx
	movb	%cl, 28(%rsp)
	movl	%r9d, 8(%rsp)
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrntx_find_field
	movl	%eax, %edx
	cmpl	%r15d, %eax
	jnb	.Lhrdbf_4054
	cmpl	$126, %eax
	ja	.Lhrdbf_4054
	movl	%eax, %eax
	salq	$4, %rax
	addq	%rax, %r13
	cmpb	$78, 75(%r13)
	jne	.Lhrdbf_4054
	cmpb	$16, 76(%r13)
	ja	.Lhrdbf_4054
	movzbl	28(%rsp), %ecx
	cmpb	77(%r13), %cl
	movl	8(%rsp), %r9d
	jne	.Lhrdbf_4054
	movq	32(%rbx), %rax
	movl	60(%rax), %ecx
	cmpl	$63, %ecx
	ja	.Lhrdbf_4054
	leal	1(%rcx), %esi
	movl	%ecx, %edi
	movl	%esi, 60(%rax)
	movb	$-121, 64(%rax,%rdi)
	cmpl	$64, %esi
	je	.Lhrdbf_4054
	leal	2(%rcx), %edi
	addl	$1, %r12d
	movl	%edi, 60(%rax)
	movb	%r12b, 64(%rax,%rsi)
	cmpl	$64, %edi
	je	.Lhrdbf_4054
	leal	3(%rcx), %esi
	movl	%esi, 60(%rax)
	movb	%r9b, 64(%rax,%rdi)
	cmpl	$64, %esi
	je	.Lhrdbf_4054
	addl	$4, %ecx
	addl	$1, %edx
	movl	%ecx, 60(%rax)
	movb	%dl, 64(%rax,%rsi)
	jmp	.Lhrdbf_4236
.Lhrdbf_4250:
	movq	8(%rsp), %rdx
	xorl	%r15d, %r15d
	addq	%rdx, %rax
	movzbl	(%rax), %edx
	subl	$43, %edx
	andb	$-3, %dl
	jne	.Lhrdbf_4099
	xorl	%r15d, %r15d
	movq	%rsi, 16(%rbx)
	cmpb	$45, (%rax)
	sete	%r15b
	jmp	.Lhrdbf_4101
.Lhrdbf_4221:
	movq	8(%rsp), %rax
	movzbl	(%rax,%rsi), %eax
	addq	$1, %rsi
	cmpb	$32, %al
	je	.Lhrdbf_4102
	cmpb	$9, %al
	jne	.Lhrdbf_4099
.Lhrdbf_4102:
	movq	%rsi, 16(%rbx)
.Lhrdbf_4101:
	cmpq	%rsi, %r13
	jne	.Lhrdbf_4221
	leaq	1(%r13), %rsi
	jmp	.Lhrdbf_4099
	.size	hrdbf_local_cxprimary, .-hrdbf_local_cxprimary
	.section	.rodata
.Lhrdbf_C181:
	.string	".AND."
	.text
	.p2align 4
	.type	hrdbf_local_cxand, @function
hrdbf_local_cxand:
.Lhrdbf_entry_hrdbf_local_cxand:
	pushq	%rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$8, %rsp
	call .Lhrdbf_entry_hrdbf_local_cxprimary
	movl	%eax, %ebp
	testl	%eax, %eax
	je	.Lhrdbf_4256
	.p2align 4
	.p2align 3
.Lhrdbf_4254:
	movl	$.Lhrdbf_C181, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_cxtok
	testl	%eax, %eax
	je	.Lhrdbf_4253
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_cxprimary
	testl	%eax, %eax
	je	.Lhrdbf_4256
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.Lhrdbf_4256
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-127, 64(%rdx,%rax)
	jmp	.Lhrdbf_4254
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4256:
	xorl	%ebp, %ebp
.Lhrdbf_4253:
	addq	$8, %rsp
	movl	%ebp, %eax
	popq	%rbx
	popq	%rbp
	ret
	.size	hrdbf_local_cxand, .-hrdbf_local_cxand
	.section	.rodata
.Lhrdbf_C182:
	.string	".OR."
	.text
	.p2align 4
	.type	hrdbf_local_cxor, @function
hrdbf_local_cxor:
.Lhrdbf_entry_hrdbf_local_cxor:
	pushq	%rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$8, %rsp
	call .Lhrdbf_entry_hrdbf_local_cxand
	movl	%eax, %ebp
	testl	%eax, %eax
	je	.Lhrdbf_4267
	.p2align 4
	.p2align 3
.Lhrdbf_4265:
	movl	$.Lhrdbf_C182, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_cxtok
	testl	%eax, %eax
	je	.Lhrdbf_4264
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_cxand
	testl	%eax, %eax
	je	.Lhrdbf_4267
	movq	32(%rbx), %rdx
	movl	60(%rdx), %eax
	cmpl	$63, %eax
	ja	.Lhrdbf_4267
	leal	1(%rax), %ecx
	movl	%ecx, 60(%rdx)
	movb	$-126, 64(%rdx,%rax)
	jmp	.Lhrdbf_4265
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4267:
	xorl	%ebp, %ebp
.Lhrdbf_4264:
	addq	$8, %rsp
	movl	%ebp, %eax
	popq	%rbx
	popq	%rbp
	ret
	.size	hrdbf_local_cxor, .-hrdbf_local_cxor
	.section	.rodata
.Lhrdbf_C183:
	.string	"UPPER"
.Lhrdbf_C184:
	.string	"LOWER"
.Lhrdbf_C185:
	.string	"DTOS"
.Lhrdbf_C186:
	.string	"LEFT"
.Lhrdbf_C187:
	.string	"RIGHT"
.Lhrdbf_C188:
	.string	"SUBSTR"
.Lhrdbf_C189:
	.string	"HRES1_437"
.Lhrdbf_C190:
	.string	"HRES1_850"
.Lhrdbf_C191:
	.string	"HRES1_1252"
	.text
	.p2align 4
	.type	hrdbf_local_nxkcomponent, @function
hrdbf_local_nxkcomponent:
.Lhrdbf_entry_hrdbf_local_nxkcomponent:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%rdi, %r12
	pushq	%rbp
	pushq	%rbx
	subq	$16, %rsp
	movq	16(%rdi), %r10
	movq	8(%rdi), %r11
	movq	%r10, %rdx
	cmpq	%r11, %r10
	jnb	.Lhrdbf_4277
	movq	(%rdi), %rcx
	jmp	.Lhrdbf_4278
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4279:
	addq	$1, %r10
	movq	%r10, 16(%r12)
	cmpq	%r10, %r11
	je	.Lhrdbf_4413
.Lhrdbf_4278:
	movzbl	(%rcx,%r10), %eax
	cmpb	$32, %al
	je	.Lhrdbf_4279
	cmpb	$9, %al
	je	.Lhrdbf_4279
	movq	16(%r12), %rdx
	cmpq	%r11, %rdx
	jnb	.Lhrdbf_4277
	movabs	$288230372997595135, %rsi
	jmp	.Lhrdbf_4283
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4280:
	subl	$65, %eax
	cmpb	$57, %al
	ja	.Lhrdbf_4277
	btq	%rax, %rsi
	jnc	.Lhrdbf_4277
.Lhrdbf_4281:
	addq	$1, %rdx
	movq	%rdx, 16(%r12)
	cmpq	%r11, %rdx
	je	.Lhrdbf_4277
.Lhrdbf_4283:
	movzbl	(%rcx,%rdx), %eax
	cmpb	$57, %al
	ja	.Lhrdbf_4280
	cmpb	$47, %al
	ja	.Lhrdbf_4281
.Lhrdbf_4277:
	movl	%edx, %r9d
	subl	%r10d, %r9d
	je	.Lhrdbf_4286
	movq	32(%r12), %r13
	movl	148(%r13), %ebx
	cmpl	$7, %ebx
	jbe	.Lhrdbf_4414
.Lhrdbf_4286:
	xorl	%eax, %eax
.Lhrdbf_4275:
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4414:
	movl	$40, %esi
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_local_nxkchar
	movq	(%r12), %rdi
	leaq	(%rdi,%r10), %rsi
	testl	%eax, %eax
	je	.Lhrdbf_4343
	movl	%r9d, %edx
	movl	$85, %r8d
	xorl	%ecx, %ecx
	.p2align 4
	.p2align 3
.Lhrdbf_4288:
	movzbl	(%rsi,%rcx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %r8b
	jne	.Lhrdbf_4403
	movzbl	.Lhrdbf_C183+1(%rcx), %r8d
	addq	$1, %rcx
	testb	%r8b, %r8b
	je	.Lhrdbf_4415
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_4288
.Lhrdbf_4403:
	movl	$76, %r8d
	xorl	%ecx, %ecx
	.p2align 4
	.p2align 3
.Lhrdbf_4289:
	movzbl	(%rsi,%rcx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %r8b
	jne	.Lhrdbf_4404
	movzbl	.Lhrdbf_C184+1(%rcx), %r8d
	addq	$1, %rcx
	testb	%r8b, %r8b
	je	.Lhrdbf_4416
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_4289
.Lhrdbf_4404:
	movl	$68, %r8d
	xorl	%ecx, %ecx
	.p2align 4
	.p2align 3
.Lhrdbf_4294:
	movzbl	(%rsi,%rcx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %r8b
	jne	.Lhrdbf_4405
	movzbl	.Lhrdbf_C185+1(%rcx), %r8d
	addq	$1, %rcx
	testb	%r8b, %r8b
	je	.Lhrdbf_4417
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_4294
.Lhrdbf_4405:
	movl	$76, %r8d
	xorl	%ecx, %ecx
	.p2align 4
	.p2align 3
.Lhrdbf_4298:
	movzbl	(%rsi,%rcx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %r8b
	jne	.Lhrdbf_4406
	movzbl	.Lhrdbf_C186+1(%rcx), %r8d
	addq	$1, %rcx
	testb	%r8b, %r8b
	je	.Lhrdbf_4418
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_4298
.Lhrdbf_4406:
	movl	$82, %r8d
	xorl	%ecx, %ecx
	.p2align 4
	.p2align 3
.Lhrdbf_4302:
	movzbl	(%rsi,%rcx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %r8b
	jne	.Lhrdbf_4407
	movzbl	.Lhrdbf_C187+1(%rcx), %r8d
	addq	$1, %rcx
	testb	%r8b, %r8b
	je	.Lhrdbf_4419
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_4302
.Lhrdbf_4407:
	movl	$83, %r8d
	xorl	%ecx, %ecx
.Lhrdbf_4306:
	movzbl	(%rsi,%rcx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, %r8b
	jne	.Lhrdbf_4408
	movzbl	.Lhrdbf_C188+1(%rcx), %r8d
	addq	$1, %rcx
	testb	%r8b, %r8b
	je	.Lhrdbf_4420
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_4306
.Lhrdbf_4408:
	movl	$72, %r8d
	xorl	%eax, %eax
.Lhrdbf_4310:
	movzbl	(%rsi,%rax), %ecx
	leal	-97(%rcx), %r10d
	leal	-32(%rcx), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %ecx
	cmpb	%cl, %r8b
	jne	.Lhrdbf_4409
	movzbl	.Lhrdbf_C189+1(%rax), %r8d
	addq	$1, %rax
	testb	%r8b, %r8b
	je	.Lhrdbf_4421
	cmpq	%rdx, %rax
	jne	.Lhrdbf_4310
.Lhrdbf_4409:
	movl	$72, %r8d
	xorl	%eax, %eax
.Lhrdbf_4314:
	movzbl	(%rsi,%rax), %ecx
	leal	-97(%rcx), %r10d
	leal	-32(%rcx), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %ecx
	cmpb	%cl, %r8b
	jne	.Lhrdbf_4410
	movzbl	.Lhrdbf_C190+1(%rax), %r8d
	addq	$1, %rax
	testb	%r8b, %r8b
	je	.Lhrdbf_4422
	cmpq	%rdx, %rax
	jne	.Lhrdbf_4314
.Lhrdbf_4410:
	movl	$72, %ecx
	xorl	%eax, %eax
.Lhrdbf_4318:
	movzbl	(%rsi,%rax), %r8d
	leal	-97(%r8), %r10d
	leal	-32(%r8), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %r8d
	cmpb	%r8b, %cl
	jne	.Lhrdbf_4286
	movzbl	.Lhrdbf_C191+1(%rax), %ecx
	addq	$1, %rax
	testb	%cl, %cl
	je	.Lhrdbf_4423
	cmpq	%rdx, %rax
	jne	.Lhrdbf_4318
	jmp	.Lhrdbf_4286
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4413:
	movq	%r11, %rdx
	jmp	.Lhrdbf_4277
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4343:
	xorl	%ebp, %ebp
.Lhrdbf_4287:
	movq	24(%r12), %r14
	movl	%r9d, %edx
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrntx_find_field
	movl	%eax, %r11d
	movzwl	36(%r14), %eax
	cmpl	%eax, %r11d
	jnb	.Lhrdbf_4286
	movl	%r11d, %eax
	salq	$4, %rax
	addq	%r14, %rax
	movzbl	76(%rax), %r15d
	movq	%r15, %rdx
	testl	%r15d, %r15d
	je	.Lhrdbf_4286
	movzbl	75(%rax), %ecx
	cmpl	$3, %ebp
	je	.Lhrdbf_4424
	cmpb	$67, %cl
	jne	.Lhrdbf_4286
	leal	-1(%rbp), %ecx
	movl	%r15d, 8(%rsp)
	cmpl	$1, %ecx
	jbe	.Lhrdbf_4411
	cmpl	$6, %ebp
	ja	.Lhrdbf_4334
	leal	-4(%rbp), %eax
	cmpl	$2, %eax
	jbe	.Lhrdbf_4335
	xorl	%ebp, %ebp
	xorl	%r9d, %r9d
.Lhrdbf_4336:
	movzwl	28(%r13), %edx
	movl	%edx, %eax
	addl	%r15d, %edx
	cmpl	%edx, 40(%r12)
	jb	.Lhrdbf_4286
	leaq	(%rbx,%rbx,2), %rdx
	leal	1(%rbx), %ecx
	leaq	0(%r13,%rdx,2), %rdx
	movl	%ecx, 148(%r13)
	movw	%r11w, 152(%rdx)
	movb	%r9b, 154(%rdx)
	movb	%r15b, 155(%rdx)
	movb	%bpl, 156(%rdx)
	cmpl	$1, %ecx
	jne	.Lhrdbf_4342
	movw	%r11w, 30(%r13)
.Lhrdbf_4342:
	addl	%r15d, %eax
	movw	%ax, 28(%r13)
	movl	$1, %eax
	jmp	.Lhrdbf_4275
.Lhrdbf_4415:
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_4403
	movl	$1, %ebp
	jmp	.Lhrdbf_4293
.Lhrdbf_4416:
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_4404
	movl	$2, %ebp
.Lhrdbf_4293:
	movq	16(%r12), %rax
	cmpq	%r11, %rax
	jb	.Lhrdbf_4324
	jmp	.Lhrdbf_4400
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4327:
	addq	$1, %rax
	movq	%rax, 16(%r12)
	cmpq	%rax, %r11
	je	.Lhrdbf_4400
.Lhrdbf_4324:
	movzbl	(%rdi,%rax), %edx
	leaq	(%rdi,%rax), %rsi
	cmpb	$32, %dl
	je	.Lhrdbf_4327
	cmpb	$9, %dl
	je	.Lhrdbf_4327
	movq	16(%r12), %rdx
	cmpq	%r11, %rdx
	jnb	.Lhrdbf_4326
	movabs	$288230372997595135, %r8
	jmp	.Lhrdbf_4331
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4328:
	subl	$65, %ecx
	cmpb	$57, %cl
	ja	.Lhrdbf_4326
	btq	%rcx, %r8
	jnc	.Lhrdbf_4326
.Lhrdbf_4329:
	addq	$1, %rdx
	movq	%rdx, 16(%r12)
	cmpq	%rdx, %r11
	je	.Lhrdbf_4326
.Lhrdbf_4331:
	movzbl	(%rdi,%rdx), %ecx
	cmpb	$57, %cl
	ja	.Lhrdbf_4328
	cmpb	$47, %cl
	ja	.Lhrdbf_4329
.Lhrdbf_4326:
	movl	%edx, %r9d
	subl	%eax, %r9d
	jmp	.Lhrdbf_4287
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4400:
	leaq	(%rdi,%rax), %rsi
	movq	%rax, %rdx
	jmp	.Lhrdbf_4326
.Lhrdbf_4424:
	cmpb	$68, %cl
	jne	.Lhrdbf_4286
	cmpl	$8, %r15d
	jne	.Lhrdbf_4286
	movl	$8, 8(%rsp)
	xorl	%ebp, %ebp
	xorl	%r9d, %r9d
.Lhrdbf_4333:
	movl	$41, %esi
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_local_nxkchar
	testl	%eax, %eax
	je	.Lhrdbf_4286
	movl	8(%rsp), %r15d
	jmp	.Lhrdbf_4336
.Lhrdbf_4417:
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_4405
	movl	$3, %ebp
	jmp	.Lhrdbf_4293
.Lhrdbf_4335:
	movl	$44, %esi
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_local_nxkchar
	testl	%eax, %eax
	je	.Lhrdbf_4286
	leaq	12(%rsp), %rsi
	call .Lhrdbf_entry_hrdbf_local_nxknum
	testl	%eax, %eax
	je	.Lhrdbf_4286
	movl	12(%rsp), %r14d
	cmpl	$6, %ebp
	je	.Lhrdbf_4425
	cmpl	%r15d, %r14d
	cmova	%r15d, %r14d
	movl	%r14d, 8(%rsp)
	cmpl	$5, %ebp
	je	.Lhrdbf_4426
	xorl	%ebp, %ebp
.Lhrdbf_4411:
	xorl	%r9d, %r9d
	jmp	.Lhrdbf_4333
.Lhrdbf_4334:
	cmpb	$0, 40(%r14)
	leal	-6(%rbp), %esi
	je	.Lhrdbf_4286
	movq	(%r14), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_4286
	cmpq	$31, 8(%r14)
	jbe	.Lhrdbf_4286
	movzbl	29(%rdi), %r8d
	leal	-1(%r8), %ecx
	cmpl	$2, %ecx
	ja	.Lhrdbf_4286
	movl	hrdbf_local_CSWTCH.1849(,%rcx,4), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_4286
	cmpl	%r8d, %esi
	jne	.Lhrdbf_4286
	testl	%ebx, %ebx
	jne	.Lhrdbf_4286
	cmpl	$3, %esi
	je	.Lhrdbf_4337
	subl	$4, %ebp
	xorl	%r9d, %r9d
	jmp	.Lhrdbf_4333
.Lhrdbf_4418:
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_4406
	movl	$4, %ebp
	jmp	.Lhrdbf_4293
.Lhrdbf_4419:
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_4407
	movl	$5, %ebp
	jmp	.Lhrdbf_4293
.Lhrdbf_4420:
	movl	$6, %ebp
	cmpq	%rdx, %rcx
	je	.Lhrdbf_4293
	jmp	.Lhrdbf_4408
.Lhrdbf_4421:
	cmpq	%rdx, %rax
	jne	.Lhrdbf_4409
	movl	$7, %ebp
	jmp	.Lhrdbf_4293
.Lhrdbf_4425:
	cmpl	%r14d, %r15d
	jb	.Lhrdbf_4286
	movl	$44, %esi
	call .Lhrdbf_entry_hrdbf_local_nxkchar
	testl	%eax, %eax
	je	.Lhrdbf_4286
	leaq	8(%rsp), %rsi
	call .Lhrdbf_entry_hrdbf_local_nxknum
	testl	%eax, %eax
	je	.Lhrdbf_4286
	leal	-1(%r14), %r9d
	subl	%r9d, %r15d
	cmpl	8(%rsp), %r15d
	jnb	.Lhrdbf_4412
	movl	%r15d, 8(%rsp)
.Lhrdbf_4412:
	xorl	%ebp, %ebp
	jmp	.Lhrdbf_4333
.Lhrdbf_4426:
	subl	%r14d, %r15d
	xorl	%ebp, %ebp
	movl	%r15d, %r9d
	jmp	.Lhrdbf_4333
.Lhrdbf_4422:
	cmpq	%rdx, %rax
	jne	.Lhrdbf_4410
	movl	$8, %ebp
	jmp	.Lhrdbf_4293
.Lhrdbf_4337:
	movzwl	32(%r14), %ecx
	movl	16(%r14), %r10d
	addq	%rcx, %rdi
	movq	%r10, %r9
	testl	%r10d, %r10d
	je	.Lhrdbf_4361
	movzwl	78(%rax), %r9d
	xorl	%r8d, %r8d
.Lhrdbf_4339:
	xorl	%eax, %eax
	leaq	(%rdi,%r9), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_4338:
	movzbl	(%rsi,%rax), %ecx
	cmpb	$-1, hrdbf_es1_ranks+512(%rcx)
	je	.Lhrdbf_4286
	addq	$1, %rax
	cmpq	%rdx, %rax
	jb	.Lhrdbf_4338
	movzwl	34(%r14), %eax
	addq	$1, %r8
	addq	%rax, %rdi
	cmpq	%r10, %r8
	jne	.Lhrdbf_4339
	movl	$5, %ebp
	xorl	%r9d, %r9d
	jmp	.Lhrdbf_4333
.Lhrdbf_4361:
	movl	$5, %ebp
	jmp	.Lhrdbf_4333
.Lhrdbf_4423:
	cmpq	%rdx, %rax
	jne	.Lhrdbf_4286
	movl	$9, %ebp
	jmp	.Lhrdbf_4293
	.size	hrdbf_local_nxkcomponent, .-hrdbf_local_nxkcomponent
	.p2align 4
	.globl	hrntx_filter_uses
	.type	hrntx_filter_uses, @function
hrntx_filter_uses:
.Lhrdbf_entry_hrntx_filter_uses:
	movl	60(%rdi), %r8d
	xorl	%eax, %eax
	testl	%r8d, %r8d
	jne	.Lhrdbf_4433
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4429:
	cmpl	$135, %ecx
	je	.Lhrdbf_4441
	cmpl	$136, %ecx
	je	.Lhrdbf_4442
	cmpl	%esi, %ecx
	je	.Lhrdbf_4439
	movl	%edx, %eax
.Lhrdbf_4430:
	cmpl	%r8d, %eax
	jnb	.Lhrdbf_4443
.Lhrdbf_4433:
	movl	%eax, %ecx
	leal	1(%rax), %edx
	movzbl	64(%rdi,%rcx), %ecx
	cmpl	$134, %ecx
	jne	.Lhrdbf_4429
	movzbl	64(%rdi,%rdx), %edx
	cmpl	%esi, %edx
	je	.Lhrdbf_4439
	addl	$11, %eax
	cmpl	%r8d, %eax
	jb	.Lhrdbf_4433
.Lhrdbf_4443:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4441:
	movzbl	64(%rdi,%rdx), %edx
	cmpl	%esi, %edx
	je	.Lhrdbf_4439
	leal	3(%rax), %edx
	movzbl	64(%rdi,%rdx), %edx
	cmpl	%esi, %edx
	je	.Lhrdbf_4439
	addl	$4, %eax
	jmp	.Lhrdbf_4430
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4442:
	movzbl	64(%rdi,%rdx), %edx
	cmpl	%esi, %edx
	je	.Lhrdbf_4439
	leal	2(%rax), %edx
	movzbl	64(%rdi,%rdx), %edx
	leal	3(%rdx,%rax), %eax
	jmp	.Lhrdbf_4430
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4439:
	movl	$1, %eax
	ret
	.size	hrntx_filter_uses, .-hrntx_filter_uses
	.p2align 4
	.type	hrdbf_app_deleted_filter, @function
hrdbf_app_deleted_filter:
.Lhrdbf_entry_hrdbf_app_deleted_filter:
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$160912, %r10, %r10
	movl	hrdbf_wa_tab+119220(%r10), %eax
	testl	%eax, %eax
	je	.Lhrdbf_4450
	pushq	%rbx
	movq	%rax, %rbx
	addq	$hrdbf_wa_tab+34224, %r10
	xorl	%r11d, %r11d
	salq	$4, %rbx
	subq	%rax, %rbx
	salq	$7, %rbx
.Lhrdbf_4449:
	movl	1872(%r10), %eax
	cmpl	$1, %eax
	jbe	.Lhrdbf_4446
	leaq	(%rax,%rax,2), %rdx
	leaq	208(%r10), %rdi
	leaq	(%rax,%rdx,4), %r9
	salq	$4, %r9
	addq	%rdi, %r9
	.p2align 4
	.p2align 3
.Lhrdbf_4447:
	movl	$133, %esi
	call .Lhrdbf_entry_hrntx_filter_uses
	testl	%eax, %eax
	jne	.Lhrdbf_4444
	addq	$208, %rdi
	cmpq	%r9, %rdi
	jne	.Lhrdbf_4447
.Lhrdbf_4448:
	addq	$1920, %r11
	addq	$1920, %r10
	cmpq	%rbx, %r11
	jne	.Lhrdbf_4449
	xorl	%eax, %eax
.Lhrdbf_4444:
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4446:
	movl	$133, %esi
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrntx_filter_uses
	testl	%eax, %eax
	je	.Lhrdbf_4448
	jmp	.Lhrdbf_4444
.Lhrdbf_4450:
	xorl	%eax, %eax
	ret
	.size	hrdbf_app_deleted_filter, .-hrdbf_app_deleted_filter
	.p2align 4
	.globl	hrntx_filter_match
	.type	hrntx_filter_match, @function
hrntx_filter_match:
.Lhrdbf_entry_hrntx_filter_match:
	movl	44(%rdi), %ecx
	movl	$1, %eax
	testl	%ecx, %ecx
	je	.Lhrdbf_4496
	pushq	%r15
	pushq	%r14
	pushq	%r13
	movq	%rdi, %r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$104, %rsp
	movl	60(%rdi), %r14d
	testl	%r14d, %r14d
	je	.Lhrdbf_4483
	movzwl	34(%rsi), %eax
	leal	-1(%rdx), %r8d
	movq	%rsi, %r15
	xorl	%r12d, %r12d
	movabs	$141733920801, %r9
	xorl	%ebx, %ebx
	imulq	%rax, %r8
	movzwl	32(%rsi), %eax
	addq	%rax, %r8
	addq	(%rsi), %r8
	jmp	.Lhrdbf_4482
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4500:
	leal	-1(%rbp), %eax
	xorl	%ecx, %ecx
	salq	$4, %rax
	movzwl	78(%rax,%r15), %eax
	movzbl	(%r8,%rax), %eax
	subl	$84, %eax
	cmpb	$37, %al
	ja	.Lhrdbf_4461
	btq	%rax, %r9
	setc	%cl
.Lhrdbf_4461:
	movl	%r12d, %eax
	movl	%edx, %ebx
	addl	$1, %r12d
	movb	%cl, 32(%rsp,%rax)
.Lhrdbf_4462:
	cmpl	%r14d, %ebx
	jnb	.Lhrdbf_4499
.Lhrdbf_4482:
	movl	%ebx, %eax
	leal	1(%rbx), %edx
	movzbl	64(%r13,%rax), %ebp
	cmpl	$127, %ebp
	jbe	.Lhrdbf_4500
	leal	-131(%rbp), %eax
	cmpl	$1, %eax
	jbe	.Lhrdbf_4501
	cmpl	$133, %ebp
	je	.Lhrdbf_4502
	cmpl	$128, %ebp
	je	.Lhrdbf_4503
	leal	-134(%rbp), %eax
	cmpl	$1, %eax
	jbe	.Lhrdbf_4504
	cmpl	$136, %ebp
	je	.Lhrdbf_4505
	leal	-1(%r12), %ecx
	movzbl	32(%rsp,%rcx), %edi
	movq	%rcx, %rax
	leal	-2(%r12), %ecx
	movzbl	32(%rsp,%rcx), %r10d
	movl	%edi, %esi
	orb	%r10b, %sil
	setne	%sil
	cmpl	$129, %ebp
	jne	.Lhrdbf_4481
	testb	%r10b, %r10b
	setne	%sil
	testb	%dil, %dil
	setne	%dil
	andl	%edi, %esi
.Lhrdbf_4481:
	movl	%edx, %ebx
	movb	%sil, 32(%rsp,%rcx)
	movl	%eax, %r12d
	cmpl	%r14d, %ebx
	jb	.Lhrdbf_4482
	.p2align 4
	.p2align 3
.Lhrdbf_4499:
	cmpl	$1, %r12d
	je	.Lhrdbf_4506
.Lhrdbf_4483:
	xorl	%eax, %eax
.Lhrdbf_4457:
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
.Lhrdbf_4501:
	movl	%r12d, %eax
	cmpl	$131, %ebp
	movl	%edx, %ebx
	sete	32(%rsp,%rax)
	addl	$1, %r12d
	jmp	.Lhrdbf_4462
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4502:
	movl	%r12d, %eax
	cmpb	$42, (%r8)
	movl	%edx, %ebx
	sete	32(%rsp,%rax)
	addl	$1, %r12d
	jmp	.Lhrdbf_4462
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4503:
	leal	-1(%r12), %eax
	movl	%edx, %ebx
	cmpb	$0, 32(%rsp,%rax)
	sete	32(%rsp,%rax)
	jmp	.Lhrdbf_4462
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4504:
	movzbl	64(%r13,%rdx), %eax
	leal	2(%rbx), %edx
	leal	3(%rbx), %r10d
	movq	%r8, (%rsp)
	movzbl	64(%r13,%rdx), %r11d
	leaq	16(%rsp), %rdx
	movl	%r10d, 12(%rsp)
	leal	3(%rax), %esi
	subl	$1, %eax
	cltq
	movslq	%esi, %rsi
	movl	%r11d, 8(%rsp)
	salq	$4, %rax
	salq	$4, %rsi
	movzwl	78(%rax,%r15), %edi
	addq	%r15, %rsi
	addq	%r8, %rdi
	call .Lhrdbf_entry_hrdbf_number
	movl	%eax, %ecx
	testl	%eax, %eax
	jne	.Lhrdbf_4467
	xorl	%edx, %edx
	cmpl	$135, %ebp
	movq	(%rsp), %r8
	movl	8(%rsp), %r11d
	movabs	$141733920801, %r9
	movl	12(%rsp), %r10d
	je	.Lhrdbf_4507
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_4468:
	movl	%r10d, %eax
	addl	$1, %r10d
	movzbl	64(%r13,%rax), %eax
	salq	%cl, %rax
	addl	$8, %ecx
	orq	%rax, %rdx
	cmpl	$64, %ecx
	jne	.Lhrdbf_4468
	addl	$11, %ebx
.Lhrdbf_4469:
	movq	16(%rsp), %rax
	testl	%r11d, %r11d
	je	.Lhrdbf_4490
	cmpl	$6, %r11d
	je	.Lhrdbf_4490
	cmpl	$1, %r11d
	je	.Lhrdbf_4508
	cmpl	$2, %r11d
	je	.Lhrdbf_4509
	cmpl	$3, %r11d
	je	.Lhrdbf_4510
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setge	%cl
	cmpl	$4, %r11d
	je	.Lhrdbf_4511
.Lhrdbf_4472:
	movl	%r12d, %eax
	addl	$1, %r12d
	movb	%cl, 32(%rsp,%rax)
	jmp	.Lhrdbf_4462
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4505:
	leal	2(%rbx), %eax
	leal	3(%rbx), %esi
	movzbl	64(%r13,%rax), %ebx
	movzbl	64(%r13,%rdx), %eax
	xorl	%edx, %edx
	salq	$4, %rax
	movq	%rbx, %rcx
	addq	%r15, %rax
	cmpb	60(%rax), %bl
	je	.Lhrdbf_4512
.Lhrdbf_4478:
	movl	%r12d, %eax
	addl	%esi, %ebx
	addl	$1, %r12d
	movb	%dl, 32(%rsp,%rax)
	jmp	.Lhrdbf_4462
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4507:
	movzbl	64(%r13,%r10), %eax
	leaq	24(%rsp), %rdx
	addl	$4, %ebx
	leal	3(%rax), %esi
	subl	$1, %eax
	cltq
	movslq	%esi, %rsi
	salq	$4, %rax
	salq	$4, %rsi
	movzwl	78(%rax,%r15), %edi
	addq	%r15, %rsi
	addq	%r8, %rdi
	call .Lhrdbf_entry_hrdbf_number
	testl	%eax, %eax
	jne	.Lhrdbf_4467
	movq	24(%rsp), %rdx
	movq	(%rsp), %r8
	movabs	$141733920801, %r9
	movl	8(%rsp), %r11d
	jmp	.Lhrdbf_4469
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4506:
	xorl	%eax, %eax
	cmpb	$0, 32(%rsp)
	setne	%al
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
.Lhrdbf_4496:
	ret
.Lhrdbf_4512:
	movzwl	62(%rax), %edi
	movl	%esi, %edx
	testq	%rbx, %rbx
	je	.Lhrdbf_4488
	xorl	%eax, %eax
	addq	%r8, %rdi
	addq	%r13, %rdx
	jmp	.Lhrdbf_4479
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4513:
	addq	$1, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbf_4488
.Lhrdbf_4479:
	movzbl	64(%rax,%rdx), %r11d
	cmpb	%r11b, (%rdi,%rax)
	je	.Lhrdbf_4513
	xorl	%edx, %edx
	jmp	.Lhrdbf_4478
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4490:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	sete	%cl
	jmp	.Lhrdbf_4472
.Lhrdbf_4508:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setne	%cl
	jmp	.Lhrdbf_4472
.Lhrdbf_4509:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setl	%cl
	jmp	.Lhrdbf_4472
.Lhrdbf_4510:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setle	%cl
	jmp	.Lhrdbf_4472
.Lhrdbf_4488:
	movl	$1, %edx
	jmp	.Lhrdbf_4478
.Lhrdbf_4511:
	xorl	%ecx, %ecx
	cmpq	%rdx, %rax
	setg	%cl
	jmp	.Lhrdbf_4472
.Lhrdbf_4467:
	movl	$-1, %eax
	jmp	.Lhrdbf_4457
	.size	hrntx_filter_match, .-hrntx_filter_match
	.section	.rodata
	.align 8
.Lhrdbf_C192:
	.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,110,117,109,101,114,105,99,32,100,97,116,97,32,105,110,32,68,66,70,32,102,105,108,116,101,114,10,0
	.text
	.p2align 4
	.type	hrdbf_app_visible, @function
hrdbf_app_visible:
.Lhrdbf_entry_hrdbf_app_visible:
	testq	%rdi, %rdi
	je	.Lhrdbf_4520
	movq	%rdi, %rdx
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$160912, %rdi, %rax
	movl	hrdbf_wa_tab+16(%rax), %ecx
	cmpq	%rdx, %rcx
	jb	.Lhrdbf_4520
	movl	hrdbf_app_set_del(%rip), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_4516
	movzwl	hrdbf_wa_tab+34(%rax), %r8d
	movzwl	hrdbf_wa_tab+32(%rax), %esi
	leaq	-1(%rdx), %rcx
	imulq	%r8, %rcx
	addq	hrdbf_wa_tab(%rax), %rcx
	cmpb	$42, (%rcx,%rsi)
	je	.Lhrdbf_4520
.Lhrdbf_4516:
	imulq	$160912, %rdi, %rdi
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	leaq	hrdbf_wa_tab(%rdi), %rbp
	subq	$8, %rsp
	movq	156800(%rbp), %rax
	testq	%rax, %rax
	jne	.Lhrdbf_4524
	addq	$hrdbf_wa_tab+156432, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrntx_filter_match
	cmpl	$-1, %eax
	je	.Lhrdbf_4525
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4520:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4524:
	movq	24(%rbp), %r13
	movzwl	hrdbf_wa_tab+38(%rdi), %r12d
	movq	%rdx, 24(%rbp)
	xorl	%edx, %edx
	movw	%dx, hrdbf_wa_tab+38(%rdi)
	leaq	hrdbf_wa_tab+32(%rdi), %rbx
	movl	$1, %esi
	movq	%rax, %rdi
	call .Lhrdbf_entry_hrdbf_app_call_block
	movq	%r13, 24(%rbp)
	testq	%rax, %rax
	movw	%r12w, 6(%rbx)
	setne	%al
	addq	$8, %rsp
	popq	%rbx
	movzbl	%al, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
.Lhrdbf_4525:
	movl	$.Lhrdbf_C192, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_visible, .-hrdbf_app_visible
	.p2align 4
	.type	hrdbf_app_view_visible, @function
hrdbf_app_view_visible:
.Lhrdbf_entry_hrdbf_app_view_visible:
	movl	hrdbf_wa_cur(%rip), %ecx
	pushq	%r12
	pushq	%rbp
	imulq	$160912, %rcx, %rax
	pushq	%rbx
	movq	%rdi, %rbx
	movl	hrdbf_wa_tab+119236(%rax), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbf_4533
.Lhrdbf_4527:
	leaq	1(%rbx), %rdi
	popq	%rbx
	popq	%rbp
	popq	%r12
	jmp .Lhrdbf_entry_hrdbf_app_visible
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4533:
	movl	hrdbf_wa_tab+119216(%rax), %esi
	movq	%rsi, %rdx
	salq	$4, %rdx
	subq	%rsi, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	cmpq	$0, 34224(%rax)
	je	.Lhrdbf_4527
	movl	36140(%rax), %edi
	xorl	%edx, %edx
	testl	%edi, %edi
	je	.Lhrdbf_4528
	movl	36100(%rax), %eax
	movq	%rax, %rdx
	salq	$4, %rdx
	addq	%rax, %rdx
	salq	$6, %rdx
.Lhrdbf_4528:
	movq	%rsi, %rax
	imulq	$160912, %rcx, %r12
	salq	$4, %rax
	leaq	(%rax,%rsi), %rcx
	subq	%rsi, %rax
	salq	$9, %rcx
	salq	$7, %rax
	leaq	49584(%r12,%rcx), %rcx
	leaq	hrdbf_wa_tab+34224(%r12,%rax), %rdi
	movq	%rax, %rbp
	leaq	hrdbf_wa_tab(%rdx,%rcx), %rcx
	movq	%rbx, %rdx
	movq	%rcx, %rsi
	call .Lhrdbf_entry_hrdbf_app_scope_match
	testl	%eax, %eax
	je	.Lhrdbf_4526
	movq	hrdbf_wa_tab+34240(%r12,%rbp), %rax
	movl	(%rax,%rbx,8), %edi
	popq	%rbx
	popq	%rbp
	popq	%r12
	jmp .Lhrdbf_entry_hrdbf_app_visible
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4526:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rbp
	popq	%r12
	ret
	.size	hrdbf_app_view_visible, .-hrdbf_app_view_visible
	.p2align 4
	.type	hrdbf_app_view_edge, @function
hrdbf_app_view_edge:
.Lhrdbf_entry_hrdbf_app_view_edge:
	movl	hrdbf_wa_cur(%rip), %eax
	pushq	%r14
	pushq	%r13
	imulq	$160912, %rax, %rdx
	pushq	%r12
	movl	%edi, %r12d
	pushq	%rbp
	pushq	%rbx
	movl	hrdbf_wa_tab+119236(%rdx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_4535
	movl	hrdbf_wa_tab+119216(%rdx), %esi
	movq	%rsi, %rcx
	salq	$4, %rcx
	subq	%rsi, %rcx
	salq	$7, %rcx
	leaq	hrdbf_wa_tab(%rdx,%rcx), %rdx
	cmpq	$0, 34224(%rdx)
	je	.Lhrdbf_4535
	movl	34248(%rdx), %r14d
.Lhrdbf_4536:
	testq	%r14, %r14
	je	.Lhrdbf_4537
	leaq	-1(%r14), %r13
	movq	%r13, %rbx
	jmp	.Lhrdbf_4540
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4539:
	subq	$1, %rbx
	jb	.Lhrdbf_4537
.Lhrdbf_4540:
	movq	%r13, %rbp
	subq	%rbx, %rbp
	testl	%r12d, %r12d
	cmovne	%rbx, %rbp
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_app_view_visible
	testl	%eax, %eax
	je	.Lhrdbf_4539
	popq	%rbx
	movq	%rbp, %rdi
	xorl	%esi, %esi
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	jmp .Lhrdbf_entry_hrdbf_app_view_place
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4535:
	imulq	$160912, %rax, %rax
	movl	hrdbf_wa_tab+16(%rax), %r14d
	jmp	.Lhrdbf_4536
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4537:
	popq	%rbx
	movq	%r14, %rdi
	popq	%rbp
	movl	$1, %esi
	popq	%r12
	popq	%r13
	popq	%r14
	jmp .Lhrdbf_entry_hrdbf_app_view_place
	.size	hrdbf_app_view_edge, .-hrdbf_app_view_edge
	.p2align 4
	.type	hrdbf_app_raw_top, @function
hrdbf_app_raw_top:
.Lhrdbf_entry_hrdbf_app_raw_top:
	movl	hrdbf_wa_cur(%rip), %r11d
	pushq	%rbx
	imulq	$160912, %r11, %rbx
	cmpb	$0, hrdbf_wa_tab+40(%rbx)
	je	.Lhrdbf_4561
	leaq	hrdbf_wa_tab(%rbx), %r10
	movl	$0, 119232(%r10)
	call .Lhrdbf_entry_hrdbf_app_view_active
	testl	%eax, %eax
	jne	.Lhrdbf_4562
	movl	hrdbf_app_set_del(%rip), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_4563
	movl	119216(%r10), %edx
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	salq	$7, %rax
	cmpq	$0, hrdbf_wa_tab+34224(%rbx,%rax)
	je	.Lhrdbf_4556
	movl	119236(%r10), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_4557
.Lhrdbf_4556:
	imulq	$160912, %r11, %r11
	movl	hrdbf_wa_tab+16(%r11), %edx
	movq	$1, hrdbf_wa_tab+24(%r11)
	testl	%edx, %edx
	sete	%dl
	movzbl	%dl, %eax
	movb	%dl, %ah
	movw	%ax, hrdbf_wa_tab+38(%r11)
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4557:
	movq	$0, 119224(%r10)
	call .Lhrdbf_entry_hrdbf_app_order_sync
	movl	119216(%r10), %edx
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	salq	$7, %rax
	movl	hrdbf_wa_tab+34248(%rbx,%rax), %eax
	testl	%eax, %eax
	sete	38(%r10)
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4562:
	xorl	%edi, %edi
	popq	%rbx
	jmp .Lhrdbf_entry_hrdbf_app_view_edge
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4563:
	movl	16(%r10), %esi
	testq	%rsi, %rsi
	je	.Lhrdbf_4558
	movzwl	32(%r10), %eax
	movzwl	34(%r10), %edi
	movl	$1, %edx
	addq	hrdbf_wa_tab(%rbx), %rax
	jmp	.Lhrdbf_4553
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4554:
	leaq	1(%rdx), %rcx
	addq	%rdi, %rax
	cmpq	%rdx, %rsi
	je	.Lhrdbf_4559
	movq	%rcx, %rdx
.Lhrdbf_4553:
	cmpb	$42, (%rax)
	je	.Lhrdbf_4554
	cmpq	%rdx, %rsi
	movq	%rdx, %rcx
	setb	%bl
.Lhrdbf_4552:
	imulq	$160912, %r11, %r11
	movzbl	%bl, %eax
	movb	%bl, %ah
	movq	%rcx, hrdbf_wa_tab+24(%r11)
	movw	%ax, hrdbf_wa_tab+38(%r11)
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4559:
	movl	$1, %ebx
	jmp	.Lhrdbf_4552
.Lhrdbf_4558:
	movl	$1, %ebx
	movl	$1, %ecx
	jmp	.Lhrdbf_4552
.Lhrdbf_4561:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_raw_top, .-hrdbf_app_raw_top
	.section	.rodata
	.align 8
.Lhrdbf_C193:
	.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,105,110,100,101,120,32,112,117,98,108,105,99,97,116,105,111,110,32,102,97,105,108,101,100,59,32,114,101,115,116,111,114,101,32,98,97,99,107,117,112,10,0
	.text
	.p2align 4
	.type	hrdbf_app_maintenance_publish, @function
hrdbf_app_maintenance_publish:
.Lhrdbf_entry_hrdbf_app_maintenance_publish:
	pushq	%r14
	movl	hrdbf_wa_cur(%rip), %r14d
	pushq	%r13
	imulq	$160912, %r14, %r13
	pushq	%r12
	xorl	%r12d, %r12d
	pushq	%rbp
	pushq	%rbx
	movl	hrdbf_wa_tab+119220(%r13), %eax
	leaq	hrdbf_wa_tab+34224(%r13), %rbp
	leaq	hrdbf_wa_tab+123576(%r13), %rbx
	testl	%eax, %eax
	je	.Lhrdbf_4568
	.p2align 4
	.p2align 3
.Lhrdbf_4567:
	movq	%rbx, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_flush
	testl	%eax, %eax
	jne	.Lhrdbf_4572
	addl	$1, %r12d
	addq	$1920, %rbp
	addq	$4096, %rbx
	cmpl	hrdbf_wa_tab+119220(%r13), %r12d
	jb	.Lhrdbf_4567
.Lhrdbf_4568:
	imulq	$160912, %r14, %r14
	xorl	%edi, %edi
	call .Lhrdbf_entry_hrdbf_app_commit_current
	movl	$0, hrdbf_wa_tab+119240(%r14)
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	jmp .Lhrdbf_entry_hrdbf_app_raw_top
.Lhrdbf_4572:
	movl	$.Lhrdbf_C193, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_maintenance_publish, .-hrdbf_app_maintenance_publish
	.section	.rodata
	.align 8
.Lhrdbf_C195:
	.byte 104,98,99,58,32,116,101,120,116,32,101,120,112,111,114,116,32,102,97,105,108,101,100,32,97,110,100,32,116,104,101,32,105,110,99,111,109,112,108,101,116,101,32,110,101,119,32,112,97,116,104,32,99,111,117,108,100,32,110,111,116,32,98,101,32,114,101,109,111,118,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_app_export_text_impl, @function
hrdbf_app_export_text_impl:
.Lhrdbf_entry_hrdbf_app_export_text_impl:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$5144, %rsp
	movl	hrdbf_callback_mode(%rip), %r10d
	movl	%ecx, 24(%rsp)
	movq	%r8, 8(%rsp)
	testl	%r10d, %r10d
	jne	.Lhrdbf_4586
	movl	hrdbf_wa_cur(%rip), %r15d
	imulq	$160912, %r15, %r9
	movq	%r15, %r13
	leaq	hrdbf_wa_tab(%r9), %rbx
	movl	156356(%rbx), %eax
	movl	%eax, 28(%rsp)
	testl	%eax, %eax
	jne	.Lhrdbf_4586
	movq	%rdi, %r14
	movq	%rsi, %rbp
	movq	%rbx, %rdi
	movl	$1, %esi
	movl	%edx, %r12d
	call .Lhrdbf_entry_hrdbf_transfer_plain_profile
	testl	%eax, %eax
	je	.Lhrdbf_4586
	cmpl	$1, 156344(%rbx)
	ja	.Lhrdbf_4586
	leaq	0(,%r15,4), %rcx
	movq	%rbx, %rdx
	leaq	hrdbf_wa_tab(%rcx), %rax
	addq	$hrdbf_wa_tab+1287296, %rcx
	.p2align 4
	.p2align 3
.Lhrdbf_4577:
	movl	156640(%rdx), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_4586
	movl	156640(%rax), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbf_4586
	addq	$160912, %rax
	addq	$4, %rdx
	cmpq	%rcx, %rax
	jne	.Lhrdbf_4577
	movq	8(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_transfer_options_ok
	testl	%eax, %eax
	je	.Lhrdbf_4586
	leaq	512(%rsp), %rdx
	movq	%rbx, %rsi
	call .Lhrdbf_entry_hrdbf_transfer_project
	testl	%eax, %eax
	jne	.Lhrdbf_4863
	.p2align 4
	.p2align 3
.Lhrdbf_4586:
	xorl	%eax, %eax
.Lhrdbf_4573:
	addq	$5144, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4863:
	movl	24(%rsp), %r8d
	movl	%r12d, %edx
	movq	%rbp, %rsi
	movq	%r14, %rdi
	leaq	1040(%rsp), %rcx
	call .Lhrdbf_entry_hrdbf_text_path
	testl	%eax, %eax
	je	.Lhrdbf_4586
	leaq	144(%rsp), %rax
	pxor	%xmm0, %xmm0
	movl	$1, %esi
	movq	$0, 144(%rsp)
	movq	%rax, %rdi
	movups	%xmm0, 152(%rsp)
	call .Lhrdbf_entry_hrdbf_csv_reserve
	testl	%eax, %eax
	je	.Lhrdbf_4586
	movq	160(%rsp), %rax
	movq	144(%rsp), %r12
	movq	152(%rsp), %r8
	movq	%rax, 16(%rsp)
	call .Lhrdbf_entry_hrdbf_app_view_count
	movq	8(%rsp), %rdi
	movq	%rax, %r11
	testq	%rdi, %rdi
	je	.Lhrdbf_4687
	movq	32(%rdi), %rax
	movq	%rax, %rdx
	andq	$-3, %rdx
	cmpq	$1, %rdx
	je	.Lhrdbf_4579
	cmpq	$0, 24(%rdi)
	je	.Lhrdbf_4687
	testq	%rax, %rax
	je	.Lhrdbf_4579
.Lhrdbf_4687:
	xorl	%edi, %edi
.Lhrdbf_4578:
	cmpq	%r11, %rdi
	jnb	.Lhrdbf_4580
.Lhrdbf_4589:
	imulq	$160912, %r15, %r10
	movq	%rbx, 40(%rsp)
	movq	%rdi, %r14
	movq	%r12, %rbx
	imulq	$10057, %r15, %rax
	movq	%r11, 72(%rsp)
	movq	$0, 104(%rsp)
	movq	%r8, 32(%rsp)
	movq	%rax, 80(%rsp)
	leaq	hrdbf_wa_tab+32(%r10), %rax
	movq	%rax, 88(%rsp)
	movl	%r13d, %eax
	movq	8(%rsp), %r13
	movq	%r10, 48(%rsp)
	jmp	.Lhrdbf_4682
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4865:
	movl	hrdbf_wa_tab+119216(%rax), %ecx
	movq	%rcx, %rdx
	salq	$4, %rdx
	subq	%rcx, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	cmpq	$0, 34224(%rax)
	je	.Lhrdbf_4590
	movq	34240(%rax), %rax
	movl	(%rax,%r14,8), %r12d
	testq	%r13, %r13
	je	.Lhrdbf_4595
.Lhrdbf_4592:
	movq	32(%r13), %rax
	cmpq	$1, %rax
	je	.Lhrdbf_4864
	cmpq	$2, %rax
	jne	.Lhrdbf_4597
	cmpq	%r12, 40(%r13)
	jne	.Lhrdbf_4856
.Lhrdbf_4597:
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_app_view_visible
	testl	%eax, %eax
	je	.Lhrdbf_4856
	movq	48(%rsp), %rax
	movq	24(%r13), %rdi
	leaq	hrdbf_wa_tab(%rax), %rbp
	movq	24(%rbp), %rax
	movzbl	39(%rbp), %edx
	movq	%rax, 8(%rsp)
	movq	88(%rsp), %rax
	movzwl	6(%rax), %ecx
	testq	%rdi, %rdi
	je	.Lhrdbf_4602
	movq	88(%rsp), %rax
	movw	%cx, 56(%rsp)
	xorl	%ecx, %ecx
	movl	$1, %esi
	movq	%r12, 24(%rbp)
	movw	%cx, 6(%rax)
	movb	%dl, 120(%rsp)
	call .Lhrdbf_entry_hrdbf_app_call_block
	movq	8(%rsp), %rcx
	movq	88(%rsp), %rdi
	movq	%rcx, 24(%rbp)
	movzwl	56(%rsp), %ecx
	movw	%cx, 6(%rdi)
	testq	%rax, %rax
	je	.Lhrdbf_4816
	movq	24(%rbp), %rax
	movzbl	38(%rbp), %ecx
	movzbl	120(%rsp), %edx
	movq	%rax, 8(%rsp)
.Lhrdbf_4602:
	movq	16(%r13), %rdi
	addq	$1, 104(%rsp)
	movb	%cl, 120(%rsp)
	movb	%dl, 56(%rsp)
	testq	%rdi, %rdi
	je	.Lhrdbf_4604
	movq	48(%rsp), %rax
	xorl	%edx, %edx
	movl	$1, %esi
	leaq	hrdbf_wa_tab(%rax), %rbp
	movq	%r12, hrdbf_wa_tab+24(%rax)
	movq	88(%rsp), %rax
	movw	%dx, 6(%rax)
	call .Lhrdbf_entry_hrdbf_app_call_block
	movq	8(%rsp), %rdi
	movzbl	120(%rsp), %ecx
	movzbl	56(%rsp), %edx
	movq	%rdi, 24(%rbp)
	movb	%cl, 38(%rbp)
	movb	%dl, 39(%rbp)
	testq	%rax, %rax
	jne	.Lhrdbf_4604
.Lhrdbf_4605:
	cmpq	$2, 32(%r13)
	je	.Lhrdbf_4816
.Lhrdbf_4856:
	leaq	1(%r14), %rbp
.Lhrdbf_4600:
	movq	%rbp, %r14
	cmpq	%rbp, 72(%rsp)
	je	.Lhrdbf_4816
	movl	hrdbf_wa_cur(%rip), %eax
.Lhrdbf_4682:
	imulq	$160912, %rax, %rax
	movl	hrdbf_wa_tab+119236(%rax), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_4865
.Lhrdbf_4590:
	leaq	1(%r14), %rbp
	movq	%rbp, %r12
	testq	%r13, %r13
	jne	.Lhrdbf_4592
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_app_view_visible
	testl	%eax, %eax
	je	.Lhrdbf_4600
.Lhrdbf_4594:
	movq	48(%rsp), %rax
	addq	$1, 104(%rsp)
	movq	hrdbf_wa_tab+24(%rax), %rax
	movq	%rax, 8(%rsp)
.Lhrdbf_4607:
	movq	48(%rsp), %rdi
	movl	hrdbf_wa_tab+16(%rdi), %edx
	leaq	hrdbf_wa_tab(%rdi), %rax
	cmpq	%r12, %rdx
	jb	.Lhrdbf_4801
	movl	1024(%rsp), %ecx
	movq	%r12, 24(%rax)
	movl	%ecx, 120(%rsp)
	testl	%ecx, %ecx
	je	.Lhrdbf_4610
	movzwl	512(%rsp), %ebp
.Lhrdbf_4681:
	movl	24(%rsp), %r12d
	testl	%r12d, %r12d
	jne	.Lhrdbf_4688
	movl	$1, %r12d
.Lhrdbf_4612:
	cmpl	$1, %r12d
	jbe	.Lhrdbf_4639
	movq	32(%rsp), %rax
	leaq	144(%rsp), %rdi
	movl	$1, %esi
	movq	%rbx, 144(%rsp)
	movq	%rax, 152(%rsp)
	movq	16(%rsp), %rax
	movq	%rax, 160(%rsp)
	call .Lhrdbf_entry_hrdbf_csv_reserve
	movq	160(%rsp), %rdi
	movq	144(%rsp), %rbx
	movq	%rdi, 16(%rsp)
	testl	%eax, %eax
	je	.Lhrdbf_4809
	movq	152(%rsp), %rax
	leaq	1(%rax), %rcx
	movb	$44, (%rbx,%rax)
	movq	%rcx, 32(%rsp)
.Lhrdbf_4639:
	movq	40(%rsp), %rdi
	leaq	256(%rsp), %rdx
	movl	%ebp, %esi
	call .Lhrdbf_entry_hrdbf_get
	testl	%eax, %eax
	jne	.Lhrdbf_4809
	movzbl	256(%rsp), %eax
	cmpb	$67, %al
	je	.Lhrdbf_4866
	movl	%eax, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	je	.Lhrdbf_4867
	cmpb	$68, %al
	je	.Lhrdbf_4868
	cmpb	$76, %al
	je	.Lhrdbf_4676
	.p2align 4
	.p2align 3
.Lhrdbf_4809:
	imulq	$160912, %r15, %rax
	movq	%rbx, %r12
	movq	8(%rsp), %rbx
	movq	16(%rsp), %rsi
	xorl	%edx, %edx
	movq	%r12, %rdi
	movq	%rbx, hrdbf_wa_tab+24(%rax)
	movl	$11, %eax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_4585
.Lhrdbf_4654:
	movslq	28(%rsp), %rax
	jmp	.Lhrdbf_4573
.Lhrdbf_4579:
	imulq	$160912, %r15, %rax
	cmpb	$0, hrdbf_wa_tab+39(%rax)
	leaq	hrdbf_wa_tab(%rax), %rsi
	jne	.Lhrdbf_4580
	movl	119236(%rsi), %edi
	testl	%edi, %edi
	je	.Lhrdbf_4581
	movl	119216(%rsi), %edx
	imulq	$1920, %rdx, %rdx
	cmpq	$0, hrdbf_wa_tab+34224(%rax,%rdx)
	je	.Lhrdbf_4581
	cmpl	$0, 119240(%rsi)
	jne	.Lhrdbf_4582
	movq	119224(%rsi), %rax
	movq	%rax, %rdi
	cmpq	%r11, %rax
	jnb	.Lhrdbf_4582
	call .Lhrdbf_entry_hrdbf_app_view_rec
	cmpq	24(%rsi), %rax
	je	.Lhrdbf_4589
.Lhrdbf_4582:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r12, %rdi
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_4586
.Lhrdbf_4585:
	call .Lhrdbf_entry_hrdbf_transfer_release.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4610:
	cmpw	$0, 36(%rax)
	movl	$1, %ebp
	jne	.Lhrdbf_4681
.Lhrdbf_4637:
	movq	48(%rsp), %rax
	movq	8(%rsp), %rcx
	movl	$2, %esi
	leaq	144(%rsp), %rdi
	movq	%rbx, 144(%rsp)
	movq	%rcx, hrdbf_wa_tab+24(%rax)
	movq	32(%rsp), %rax
	movq	%rax, 152(%rsp)
	movq	16(%rsp), %rax
	movq	%rax, 160(%rsp)
	call .Lhrdbf_entry_hrdbf_csv_reserve
	movq	160(%rsp), %rsi
	movq	144(%rsp), %rbx
	movl	%eax, %edx
	movq	152(%rsp), %rax
	movq	%rsi, 16(%rsp)
	testl	%edx, %edx
	je	.Lhrdbf_4703
	leaq	2(%rax), %rdi
	movl	$2573, %ecx
	movq	%rdi, 32(%rsp)
	movw	%cx, (%rbx,%rax)
	testq	%r13, %r13
	jne	.Lhrdbf_4605
	jmp	.Lhrdbf_4856
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4688:
	leaq	176(%rsp), %rax
	movl	$1, 64(%rsp)
	movl	%ebp, %esi
	movq	%rax, 56(%rsp)
.Lhrdbf_4611:
	movq	80(%rsp), %rdi
	leal	-1(%rsi), %eax
	movq	56(%rsp), %rdx
	xorl	%r11d, %r11d
	leaq	4(%rax,%rdi), %rax
	movq	40(%rsp), %rdi
	salq	$4, %rax
	movdqa	hrdbf_wa_tab(%rax), %xmm0
	movzbl	hrdbf_wa_tab+11(%rax), %ebp
	movzbl	hrdbf_wa_tab+12(%rax), %r12d
	movaps	%xmm0, 128(%rsp)
	movw	%r11w, 142(%rsp)
	call .Lhrdbf_entry_hrdbf_get
	testl	%eax, %eax
	jne	.Lhrdbf_4809
	movzbl	176(%rsp), %eax
	cmpb	$67, %al
	je	.Lhrdbf_4869
	movl	%eax, %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	je	.Lhrdbf_4870
	cmpb	$68, %al
	je	.Lhrdbf_4871
	cmpb	$76, %al
	jne	.Lhrdbf_4809
	cmpb	$76, %bpl
	jne	.Lhrdbf_4809
	cmpb	$0, 232(%rsp)
	movl	$70, %eax
	je	.Lhrdbf_4630
	movl	$84, %eax
.Lhrdbf_4630:
	movb	%al, 256(%rsp)
.Lhrdbf_4625:
	movq	32(%rsp), %rax
	leaq	144(%rsp), %rdi
	movq	%r12, %rsi
	movq	%rbx, 144(%rsp)
	movq	%rax, 152(%rsp)
	movq	16(%rsp), %rax
	movq	%rax, 160(%rsp)
	call .Lhrdbf_entry_hrdbf_csv_reserve
	movq	160(%rsp), %rdi
	movq	144(%rsp), %rbx
	movq	%rdi, 16(%rsp)
	testl	%eax, %eax
	je	.Lhrdbf_4809
	movq	152(%rsp), %rcx
	xorl	%eax, %eax
	leaq	256(%rsp), %rdi
	movq	%rcx, 32(%rsp)
	addq	%rbx, %rcx
	testq	%r12, %r12
	je	.Lhrdbf_4862
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_4632:
	movzbl	(%rdi,%rax), %edx
	movb	%dl, (%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %r12
	jne	.Lhrdbf_4632
	addq	%r12, 32(%rsp)
.Lhrdbf_4634:
	movl	64(%rsp), %eax
	movl	120(%rsp), %r10d
	addl	$1, %eax
	testl	%r10d, %r10d
	jne	.Lhrdbf_4685
	movq	48(%rsp), %rdi
	movzwl	hrdbf_wa_tab+36(%rdi), %edx
	cmpl	%eax, %edx
	jb	.Lhrdbf_4637
.Lhrdbf_4705:
	movl	%eax, %esi
.Lhrdbf_4636:
	movl	%eax, 64(%rsp)
	jmp	.Lhrdbf_4611
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4866:
	movzbl	257(%rsp), %eax
	movq	264(%rsp), %rcx
	xorl	%edx, %edx
	movq	96(%rsp), %rsi
	movq	%rax, 128(%rsp)
	testq	%rax, %rax
	jne	.Lhrdbf_4643
	jmp	.Lhrdbf_4645
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4646:
	movl	$1, %edx
	testq	%rax, %rax
	je	.Lhrdbf_4872
	movq	%rax, %rsi
.Lhrdbf_4643:
	movq	%rax, %rbp
	leaq	-1(%rax), %rax
	cmpb	$32, -1(%rcx,%rbp)
	je	.Lhrdbf_4646
	movq	%rsi, 96(%rsp)
	testb	%dl, %dl
	je	.Lhrdbf_4652
	movq	%rsi, 128(%rsp)
.Lhrdbf_4652:
	movq	%rcx, %rdx
	leaq	0(%rbp,%rcx), %rsi
	xorl	%edi, %edi
	jmp	.Lhrdbf_4651
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4874:
	cmpl	$13, %eax
	je	.Lhrdbf_4649
	cmpl	$10, %eax
	jne	.Lhrdbf_4809
.Lhrdbf_4649:
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	je	.Lhrdbf_4873
.Lhrdbf_4651:
	movzbl	(%rdx), %eax
	cmpl	$31, %eax
	ja	.Lhrdbf_4648
	cmpl	$9, %eax
	jne	.Lhrdbf_4874
.Lhrdbf_4648:
	cmpl	$127, %eax
	je	.Lhrdbf_4809
	cmpl	$34, %eax
	sete	%al
	movzbl	%al, %eax
	addq	%rax, %rdi
	jmp	.Lhrdbf_4649
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4864:
	movq	104(%rsp), %rax
	cmpq	40(%r13), %rax
	jb	.Lhrdbf_4597
.Lhrdbf_4816:
	movq	32(%rsp), %r8
	movq	%rbx, %r12
.Lhrdbf_4580:
	movq	%r8, %rdx
	movq	%r12, %rsi
	leaq	1040(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_app_create_new
	movl	%eax, 28(%rsp)
.Lhrdbf_4609:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r12, %rdi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_4585
	cmpl	$-1, 28(%rsp)
	jne	.Lhrdbf_4654
	xorl	%edx, %edx
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_4683:
	addq	$1, %rdx
	cmpb	$0, .Lhrdbf_C195(%rdx)
	jne	.Lhrdbf_4683
	movl	$1, %eax
	movl	$2, %edi
	movl	$.Lhrdbf_C195, %esi
	syscall
	jmp	.Lhrdbf_4586
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4867:
	movzbl	258(%rsp), %esi
	movq	272(%rsp), %rdi
	leaq	176(%rsp), %rdx
	leaq	128(%rsp), %r8
	movl	$32, %ecx
	movq	%rdx, 56(%rsp)
	salq	$8, %rsi
	orq	$2097164, %rsi
	movq	%rsi, %rax
	movq	%rdi, %rsi
	movq	%rax, %rdi
	call .Lhrdbf_entry_hrv_render
	testl	%eax, %eax
	jne	.Lhrdbf_4809
	movq	128(%rsp), %rax
	movq	56(%rsp), %rdx
	testq	%rax, %rax
	je	.Lhrdbf_4809
	xorl	%ebp, %ebp
	jmp	.Lhrdbf_4662
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4664:
	addq	$1, %rbp
	cmpq	%rax, %rbp
	je	.Lhrdbf_4809
.Lhrdbf_4662:
	cmpb	$32, (%rdx,%rbp)
	je	.Lhrdbf_4664
	cmpq	%rax, %rbp
	je	.Lhrdbf_4809
	cmpb	$42, 176(%rsp,%rbp)
	je	.Lhrdbf_4809
	subq	%rbp, %rax
	leaq	144(%rsp), %rdi
	movq	%rdx, 56(%rsp)
	movq	%rax, %rcx
	movq	32(%rsp), %rax
	movq	%rbx, 144(%rsp)
	movq	%rcx, %rsi
	movq	%rcx, 32(%rsp)
	movq	%rax, 152(%rsp)
	movq	16(%rsp), %rax
	movq	%rax, 160(%rsp)
	call .Lhrdbf_entry_hrdbf_csv_reserve
	movq	32(%rsp), %rcx
	movq	56(%rsp), %rdx
	movq	160(%rsp), %rdi
	testl	%eax, %eax
	movq	144(%rsp), %rbx
	movq	%rdi, 16(%rsp)
	je	.Lhrdbf_4809
	movq	152(%rsp), %r8
	xorl	%eax, %eax
	addq	%rbp, %rdx
	leaq	(%rbx,%r8), %rdi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_4668:
	movzbl	(%rdx,%rax), %esi
	movb	%sil, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_4668
	leaq	(%rcx,%r8), %rax
	movq	%rax, 32(%rsp)
.Lhrdbf_4675:
	movl	120(%rsp), %esi
	leal	1(%r12), %ebp
	testl	%esi, %esi
	jne	.Lhrdbf_4680
	movq	48(%rsp), %rax
	movzwl	hrdbf_wa_tab+36(%rax), %eax
	cmpl	%ebp, %eax
	jb	.Lhrdbf_4637
.Lhrdbf_4701:
	movl	%ebp, %r12d
	jmp	.Lhrdbf_4612
.Lhrdbf_4676:
	cmpb	$0, 312(%rsp)
	movl	$70, %ebp
	je	.Lhrdbf_4677
	movl	$84, %ebp
.Lhrdbf_4677:
	movq	32(%rsp), %rax
	movl	$1, %esi
	leaq	144(%rsp), %rdi
	movq	%rbx, 144(%rsp)
	movb	%bpl, 176(%rsp)
	movq	%rax, 152(%rsp)
	movq	16(%rsp), %rax
	movq	%rax, 160(%rsp)
	call .Lhrdbf_entry_hrdbf_csv_reserve
	movq	160(%rsp), %rcx
	movq	144(%rsp), %rbx
	movq	%rcx, 16(%rsp)
	testl	%eax, %eax
	je	.Lhrdbf_4809
	movq	152(%rsp), %rax
	movl	120(%rsp), %edi
	leaq	1(%rax), %rsi
	movb	%bpl, (%rbx,%rax)
	leal	1(%r12), %ebp
	movq	%rsi, 32(%rsp)
	testl	%edi, %edi
	je	.Lhrdbf_4851
	.p2align 4
	.p2align 3
.Lhrdbf_4680:
	cmpl	%ebp, 120(%rsp)
	jb	.Lhrdbf_4637
	movl	%r12d, %eax
	movl	%ebp, %r12d
	movzwl	512(%rsp,%rax,2), %ebp
	jmp	.Lhrdbf_4612
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4595:
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_app_view_visible
	testl	%eax, %eax
	je	.Lhrdbf_4856
	testq	%r12, %r12
	jne	.Lhrdbf_4594
.Lhrdbf_4801:
	movq	%rbx, %r12
	jmp	.Lhrdbf_4609
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4869:
	movzbl	177(%rsp), %edx
	movl	%edx, %ecx
	testb	%dl, %dl
	je	.Lhrdbf_4616
	movq	184(%rsp), %rbp
	subl	$1, %edx
	movq	%rbp, %rax
	leaq	1(%rbp,%rdx), %rdi
	.p2align 4
	.p2align 3
.Lhrdbf_4618:
	movzbl	(%rax), %edx
	cmpl	$31, %edx
	seta	%sil
	cmpl	$9, %edx
	sete	%r8b
	orb	%r8b, %sil
	je	.Lhrdbf_4809
	cmpl	$127, %edx
	je	.Lhrdbf_4809
	addq	$1, %rax
	cmpq	%rdi, %rax
	jne	.Lhrdbf_4618
	movq	32(%rsp), %rax
	movzbl	%cl, %r12d
	leaq	144(%rsp), %rdi
	movq	%rbx, 144(%rsp)
	movq	%r12, %rsi
	movq	%rax, 152(%rsp)
	movq	16(%rsp), %rax
	movq	%rax, 160(%rsp)
	call .Lhrdbf_entry_hrdbf_csv_reserve
	movq	160(%rsp), %rcx
	movq	144(%rsp), %rbx
	movq	%rcx, 16(%rsp)
	testl	%eax, %eax
	je	.Lhrdbf_4809
	movq	152(%rsp), %rsi
	xorl	%eax, %eax
	leaq	(%rbx,%rsi), %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_4620:
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, (%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %r12
	jne	.Lhrdbf_4620
	leaq	(%rsi,%r12), %rax
	movq	%rax, 32(%rsp)
	jmp	.Lhrdbf_4634
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4872:
	movq	%rsi, 96(%rsp)
	movq	$0, 128(%rsp)
.Lhrdbf_4645:
	movl	$2, %esi
	xorl	%ebp, %ebp
	.p2align 4
	.p2align 3
.Lhrdbf_4644:
	movq	32(%rsp), %rax
	leaq	144(%rsp), %rdi
	movq	%rcx, 56(%rsp)
	movq	%rbx, 144(%rsp)
	movq	%rax, 152(%rsp)
	movq	16(%rsp), %rax
	movq	%rax, 160(%rsp)
	call .Lhrdbf_entry_hrdbf_csv_reserve
	movq	160(%rsp), %rsi
	movq	56(%rsp), %rcx
	testl	%eax, %eax
	movq	144(%rsp), %rbx
	movq	%rsi, 16(%rsp)
	jne	.Lhrdbf_4653
	imulq	$160912, %r15, %rax
	movq	%rbx, %r12
	movq	8(%rsp), %rbx
	movq	%rbx, hrdbf_wa_tab+24(%rax)
.Lhrdbf_4824:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r12, %rdi
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_4654
	jmp	.Lhrdbf_4585
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4873:
	leaq	2(%rdi,%rbp), %rsi
	jmp	.Lhrdbf_4644
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4868:
	movl	296(%rsp), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_4675
	movq	48(%rsp), %rax
	movq	80(%rsp), %rcx
	movl	$8, %esi
	leaq	144(%rsp), %rdi
	movq	%rbx, 144(%rsp)
	leaq	hrdbf_wa_tab(%rax), %rdx
	movq	hrdbf_wa_tab(%rax), %rax
	movq	%rdx, 56(%rsp)
	movq	%rax, 64(%rsp)
	movzwl	32(%rdx), %eax
	movw	%ax, 124(%rsp)
	movq	24(%rdx), %rax
	movq	%rax, 112(%rsp)
	movzwl	34(%rdx), %eax
	movw	%ax, 126(%rsp)
	leal	-1(%rbp), %eax
	leaq	4(%rax,%rcx), %rax
	salq	$4, %rax
	movzwl	hrdbf_wa_tab+14(%rax), %ebp
	movq	32(%rsp), %rax
	movq	%rax, 152(%rsp)
	movq	16(%rsp), %rax
	movq	%rax, 160(%rsp)
	call .Lhrdbf_entry_hrdbf_csv_reserve
	movq	160(%rsp), %rsi
	movq	56(%rsp), %rdx
	testl	%eax, %eax
	movq	144(%rsp), %rbx
	movq	%rsi, 16(%rsp)
	je	.Lhrdbf_4875
	movq	112(%rsp), %rdx
	movzwl	126(%rsp), %eax
	movq	64(%rsp), %rcx
	movq	152(%rsp), %rdi
	subq	$1, %rdx
	imulq	%rax, %rdx
	movzwl	124(%rsp), %eax
	addq	%rax, %rdx
	xorl	%eax, %eax
	addq	%rbp, %rdx
	leaq	(%rcx,%rdx), %rsi
	leaq	(%rbx,%rdi), %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_4674:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, (%rcx,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbf_4674
	leaq	8(%rdi), %rax
	movq	%rax, 32(%rsp)
	jmp	.Lhrdbf_4675
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4604:
	testq	%r12, %r12
	jne	.Lhrdbf_4607
	jmp	.Lhrdbf_4801
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4685:
	cmpl	%eax, 120(%rsp)
	jb	.Lhrdbf_4637
	movl	64(%rsp), %edx
	movzwl	512(%rsp,%rdx,2), %esi
	jmp	.Lhrdbf_4636
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4870:
	movzbl	178(%rsp), %ecx
	movq	192(%rsp), %rdx
	leaq	128(%rsp), %rsi
	leaq	256(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_write_number_scaled
	testl	%eax, %eax
	jne	.Lhrdbf_4809
	cmpb	$42, 256(%rsp)
	jne	.Lhrdbf_4625
	jmp	.Lhrdbf_4809
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4653:
	movq	152(%rsp), %rdx
	movb	$34, (%rbx,%rdx)
	leaq	1(%rdx), %rax
	testq	%rbp, %rbp
	je	.Lhrdbf_4655
	addq	%rcx, %rbp
	jmp	.Lhrdbf_4657
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4695:
	movq	%rsi, %rax
.Lhrdbf_4656:
	addq	$1, %rcx
	cmpq	%rbp, %rcx
	je	.Lhrdbf_4655
.Lhrdbf_4657:
	movzbl	(%rcx), %edx
	leaq	1(%rax), %rsi
	movb	%dl, (%rbx,%rax)
	cmpb	$34, %dl
	jne	.Lhrdbf_4695
	movb	$34, (%rbx,%rsi)
	addq	$2, %rax
	jmp	.Lhrdbf_4656
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4655:
	movl	120(%rsp), %r9d
	leaq	1(%rax), %rcx
	movb	$34, (%rbx,%rax)
	leal	1(%r12), %ebp
	movq	%rcx, 32(%rsp)
	testl	%r9d, %r9d
	jne	.Lhrdbf_4680
.Lhrdbf_4851:
	imulq	$160912, %r15, %rax
	movzwl	hrdbf_wa_tab+36(%rax), %eax
	cmpl	%ebp, %eax
	jnb	.Lhrdbf_4701
	jmp	.Lhrdbf_4637
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4871:
	movl	216(%rsp), %edx
	leaq	128(%rsp), %rsi
	leaq	256(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_write_date
	testl	%eax, %eax
	je	.Lhrdbf_4625
	jmp	.Lhrdbf_4809
.Lhrdbf_4703:
	movl	$0, 28(%rsp)
	movq	%rbx, %r12
	jmp	.Lhrdbf_4609
.Lhrdbf_4875:
	movq	8(%rsp), %rax
	movq	%rbx, %r12
	movq	%rax, 24(%rdx)
	jmp	.Lhrdbf_4824
.Lhrdbf_4616:
	movq	32(%rsp), %rax
	xorl	%esi, %esi
	leaq	144(%rsp), %rdi
	movq	%rbx, 144(%rsp)
	movq	%rax, 152(%rsp)
	movq	16(%rsp), %rax
	movq	%rax, 160(%rsp)
	call .Lhrdbf_entry_hrdbf_csv_reserve
	movq	160(%rsp), %rcx
	movq	144(%rsp), %rbx
	movq	%rcx, 16(%rsp)
	testl	%eax, %eax
	je	.Lhrdbf_4809
	movq	152(%rsp), %rax
	movq	%rax, 32(%rsp)
.Lhrdbf_4862:
	movl	64(%rsp), %eax
	movl	120(%rsp), %edx
	addl	$1, %eax
	testl	%edx, %edx
	jne	.Lhrdbf_4685
	imulq	$160912, %r15, %rdx
	movzwl	hrdbf_wa_tab+36(%rdx), %edx
	cmpl	%eax, %edx
	jnb	.Lhrdbf_4705
	jmp	.Lhrdbf_4637
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4581:
	imulq	$160912, %r15, %rax
	movq	hrdbf_wa_tab+24(%rax), %rax
	testq	%rax, %rax
	je	.Lhrdbf_4580
	subq	$1, %rax
	movq	%rax, %rdi
	jmp	.Lhrdbf_4578
	.size	hrdbf_app_export_text_impl, .-hrdbf_app_export_text_impl
	.section	.rodata
	.align 8
.Lhrdbf_C197:
	.byte 104,98,99,58,32,83,79,82,84,47,84,79,84,65,76,32,102,97,105,108,101,100,59,32,105,110,99,111,109,112,108,101,116,101,32,110,101,119,32,112,97,116,104,32,99,111,117,108,100,32,110,111,116,32,98,101,32,114,101,109,111,118,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_sort_total_impl, @function
hrdbf_sort_total_impl:
.Lhrdbf_entry_hrdbf_sort_total_impl:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$5224, %rsp
	movl	hrdbf_callback_mode(%rip), %ebp
	movl	hrdbf_wa_cur(%rip), %eax
	movl	%r8d, (%rsp)
	movl	$1, 140(%rsp)
	testl	%ebp, %ebp
	jne	.Lhrdbf_4929
	movl	%eax, %r11d
	imulq	$160912, %r11, %rax
	movq	%r11, 8(%rsp)
	movl	hrdbf_wa_tab+156356(%rax), %ebx
	leaq	hrdbf_wa_tab(%rax), %r12
	testl	%ebx, %ebx
	jne	.Lhrdbf_4929
	movq	%rdi, %r10
	movq	%rsi, %r9
	movq	%r12, %rdi
	movl	$1, %esi
	movq	%rdx, %rbp
	movq	%rcx, %rbx
	call .Lhrdbf_entry_hrdbf_transfer_plain_profile
	movl	%eax, %r13d
	testl	%eax, %eax
	je	.Lhrdbf_4929
	cmpl	$1, 156344(%r12)
	ja	.Lhrdbf_4929
	leaq	0(,%r11,4), %rcx
	movq	%r12, %rdx
	leaq	hrdbf_wa_tab(%rcx), %rax
	addq	$hrdbf_wa_tab+1287296, %rcx
	.p2align 4
	.p2align 3
.Lhrdbf_4880:
	movl	156640(%rdx), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbf_4929
	movl	156640(%rax), %r14d
	testl	%r14d, %r14d
	jne	.Lhrdbf_4929
	addq	$160912, %rax
	addq	$4, %rdx
	cmpq	%rax, %rcx
	jne	.Lhrdbf_4880
	leaq	-1(%r9), %rax
	cmpq	$4094, %rax
	ja	.Lhrdbf_4929
	movq	%r9, %rsi
	xorl	%eax, %eax
	jmp	.Lhrdbf_4882
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5130:
	cmpl	$46, %edx
	cmove	%rax, %rsi
.Lhrdbf_4881:
	leaq	1(%rax), %rdx
	cmpq	%rdx, %r9
	je	.Lhrdbf_5129
	movq	%rdx, %rax
.Lhrdbf_4882:
	movzbl	(%r10,%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbf_4929
	movb	%dl, 1120(%rsp,%rax)
	cmpl	$47, %edx
	je	.Lhrdbf_4986
	cmpl	$92, %edx
	jne	.Lhrdbf_5130
.Lhrdbf_4986:
	movq	%r9, %rsi
	jmp	.Lhrdbf_4881
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5129:
	movzbl	-1(%r10,%r9), %ecx
	cmpb	$47, %cl
	sete	%dl
	cmpb	$92, %cl
	sete	%cl
	orb	%cl, %dl
	jne	.Lhrdbf_4929
	cmpq	%rsi, %r9
	je	.Lhrdbf_5131
	movq	%r9, %rax
	subq	%rsi, %rax
	cmpq	$4, %rax
	jne	.Lhrdbf_4929
	movzbl	1(%r10,%rsi), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$68, %al
	jne	.Lhrdbf_4929
	movzbl	2(%r10,%rsi), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$66, %al
	jne	.Lhrdbf_4929
	movzbl	3(%r10,%rsi), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$70, %al
	jne	.Lhrdbf_4929
	movq	%r9, %rax
.Lhrdbf_4884:
	movb	$0, 1120(%rsp,%rax)
	leaq	-1(%rbx), %rax
	cmpq	$4095, %rax
	ja	.Lhrdbf_4929
	leaq	352(%rsp), %r9
	xorl	%r11d, %r11d
	movl	%r13d, 16(%rsp)
	movq	$0, 608(%rsp)
	movq	%r9, %r13
	movl	%r14d, 28(%rsp)
	movl	%r11d, %r14d
.Lhrdbf_4912:
	movq	%rbp, %rsi
	leaq	608(%rsp), %rcx
	movq	%rbx, %rdx
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_sort_field
	movl	%eax, %esi
	testl	%eax, %eax
	je	.Lhrdbf_4929
	cmpl	$64, %r14d
	je	.Lhrdbf_4929
	testl	%r14d, %r14d
	je	.Lhrdbf_4889
	leaq	352(%rsp), %rax
	jmp	.Lhrdbf_4890
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5132:
	addq	$4, %rax
	cmpq	%rax, %r13
	je	.Lhrdbf_4889
.Lhrdbf_4890:
	movzwl	(%rax), %edx
	cmpl	%edx, %esi
	jne	.Lhrdbf_5132
	.p2align 4
	.p2align 3
.Lhrdbf_4929:
	xorl	%eax, %eax
.Lhrdbf_4876:
	addq	$5224, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4889:
	movq	608(%rsp), %r8
	xorl	%ecx, %ecx
	movl	%ecx, %edx
	movq	%r8, %rax
	cmpq	%rbx, %r8
	jb	.Lhrdbf_4891
	jmp	.Lhrdbf_5133
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4895:
	addq	$1, %rax
	cmpq	%rax, %rbx
	je	.Lhrdbf_5134
	movq	%rax, %r15
.Lhrdbf_4891:
	movzbl	0(%rbp,%rax), %ecx
	movl	%edx, %edi
	cmpb	$32, %cl
	sete	%dl
	cmpb	$9, %cl
	sete	%cl
	orb	%cl, %dl
	jne	.Lhrdbf_4895
	movl	%edx, %ecx
	testb	%dil, %dil
	je	.Lhrdbf_4896
	movl	(%rsp), %edi
	movq	%r15, 608(%rsp)
	testl	%edi, %edi
	je	.Lhrdbf_5135
	movl	%r14d, %r11d
	movl	28(%rsp), %r14d
	movq	%r15, %rax
.Lhrdbf_4894:
	movl	%r11d, %edx
	leal	1(%r11), %edi
	xorl	%ecx, %ecx
	leaq	352(%rsp,%rdx,4), %rdx
	movl	%edi, 28(%rsp)
	movw	%si, (%rdx)
	movw	%cx, 2(%rdx)
	cmpq	%rax, %rbx
	je	.Lhrdbf_4929
	leaq	1(%rax), %rdx
	cmpb	$124, 0(%rbp,%rax)
	movq	%rdx, 608(%rsp)
	jne	.Lhrdbf_4929
	xorl	%eax, %eax
	leaq	224(%rsp), %r8
	movq	%r12, %rdi
	movq	%rbp, %r12
	movl	%eax, 64(%rsp)
	movq	%rbx, %rbp
	movq	%r8, %r13
	movl	%r14d, %ebx
	imulq	$10057, 8(%rsp), %r15
	movq	%r8, %r14
.Lhrdbf_4918:
	leaq	608(%rsp), %rcx
	movq	%rbp, %rdx
	movq	%r12, %rsi
	movq	%rdi, 16(%rsp)
	call .Lhrdbf_entry_hrdbf_sort_field
	testl	%eax, %eax
	je	.Lhrdbf_4929
	movl	64(%rsp), %edi
	cmpl	$64, %edi
	je	.Lhrdbf_4929
	movzwl	352(%rsp), %edx
	cmpl	%edx, %eax
	je	.Lhrdbf_4929
	leal	-1(%rax), %edx
	leaq	4(%rdx,%r15), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+11(%rdx), %edx
	andl	$-9, %edx
	cmpb	$70, %dl
	jne	.Lhrdbf_4929
	testl	%edi, %edi
	movq	16(%rsp), %rdi
	je	.Lhrdbf_4913
	movq	%r14, %rdx
	jmp	.Lhrdbf_4914
.Lhrdbf_5136:
	addq	$2, %rdx
	cmpq	%rdx, %r13
	je	.Lhrdbf_4913
.Lhrdbf_4914:
	movzwl	(%rdx), %ecx
	cmpl	%ecx, %eax
	jne	.Lhrdbf_5136
	jmp	.Lhrdbf_4929
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5134:
	movl	(%rsp), %r8d
	movq	%rbx, 608(%rsp)
	testl	%r8d, %r8d
	je	.Lhrdbf_5001
.Lhrdbf_5119:
	movl	%r14d, %r11d
	movl	28(%rsp), %r14d
	jmp	.Lhrdbf_4894
.Lhrdbf_5131:
	addq	$5, %rax
	cmpq	$4095, %rax
	ja	.Lhrdbf_4929
	movl	$1717724206, 1120(%rsp,%r9)
	jmp	.Lhrdbf_4884
.Lhrdbf_4896:
	movl	(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_5002
	movl	%r14d, %r11d
	movq	%r8, %rax
	movl	28(%rsp), %r14d
	jmp	.Lhrdbf_4894
.Lhrdbf_5133:
	movl	(%rsp), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_5119
.Lhrdbf_5001:
	xorl	%r11d, %r11d
	xorl	%edi, %edi
	.p2align 4
	.p2align 3
.Lhrdbf_4893:
	movw	%si, 0(%r13)
	addl	$1, %r14d
	movb	%r11b, 2(%r13)
	movb	%dil, 3(%r13)
	cmpq	%rax, %rbx
	je	.Lhrdbf_5137
.Lhrdbf_4910:
	leaq	1(%rax), %rdx
	addq	$4, %r13
	cmpb	$44, 0(%rbp,%rax)
	movq	%rdx, 608(%rsp)
	je	.Lhrdbf_4912
	jmp	.Lhrdbf_4929
.Lhrdbf_5135:
	cmpq	%rbx, %r15
	jnb	.Lhrdbf_5138
.Lhrdbf_4985:
	leal	-1(%rsi), %r9d
	movzbl	0(%rbp,%r15), %edx
	xorl	%r8d, %r8d
	movq	%r15, %rax
	imulq	$10057, 8(%rsp), %r10
	xorl	%r11d, %r11d
	xorl	%edi, %edi
	leaq	4(%r9,%r10), %r9
	salq	$4, %r9
	leaq	hrdbf_wa_tab(%r9), %r10
	.p2align 4
	.p2align 3
.Lhrdbf_4897:
	cmpb	$47, %dl
	jne	.Lhrdbf_5139
	leaq	1(%rax), %rdx
	cmpq	%rdx, %rbx
	je	.Lhrdbf_4929
	movzbl	0(%rbp,%rdx), %edx
	addq	$2, %rax
	leal	-97(%rdx), %r9d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r9b
	cmovb	%ecx, %edx
	cmpb	$68, %dl
	sete	%cl
	cmpb	$65, %dl
	je	.Lhrdbf_5003
	testb	%cl, %cl
	jne	.Lhrdbf_5003
	cmpb	$67, %dl
	jne	.Lhrdbf_4929
	testb	%dil, %dil
	jne	.Lhrdbf_4929
	cmpb	$67, 11(%r10)
	jne	.Lhrdbf_4929
	movl	$1, %edi
	jmp	.Lhrdbf_5123
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4906:
	addq	$1, %rax
.Lhrdbf_5123:
	cmpq	%rbx, %rax
	jnb	.Lhrdbf_4893
	movzbl	0(%rbp,%rax), %edx
	cmpb	$32, %dl
	je	.Lhrdbf_4906
	cmpb	$9, %dl
	je	.Lhrdbf_4906
	movl	$1, %ecx
	cmpq	%rbx, %rax
	jb	.Lhrdbf_4897
	jmp	.Lhrdbf_4893
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5003:
	testl	%r8d, %r8d
	jne	.Lhrdbf_4929
	movl	16(%rsp), %r8d
	movl	%ecx, %r11d
	jmp	.Lhrdbf_5123
.Lhrdbf_5139:
	testb	%cl, %cl
	jne	.Lhrdbf_4893
	movw	%si, 0(%r13)
	addl	$1, %r14d
	movq	%r15, %rax
	movb	%r11b, 2(%r13)
	movb	%dil, 3(%r13)
	jmp	.Lhrdbf_4910
.Lhrdbf_5002:
	movq	%r8, %r15
	jmp	.Lhrdbf_4985
.Lhrdbf_5137:
	movl	%r14d, %r11d
	xorl	%eax, %eax
	movl	28(%rsp), %r14d
	movl	%eax, 64(%rsp)
	movl	%r11d, 28(%rsp)
.Lhrdbf_4909:
	call .Lhrdbf_entry_hrdbf_app_view_count
	movq	%rax, %rbx
	cmpq	$268435456, %rax
	ja	.Lhrdbf_4929
	testq	%rbx, %rbx
	movl	$4, %esi
	movl	$9, %ebp
	movl	$34, %r10d
	leaq	0(,%rbx,4), %rdx
	movq	$-1, %r8
	movq	%rbp, %rax
	cmovne	%rdx, %rsi
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$3, %edx
	movq	%rsi, 16(%rsp)
	syscall
	movq	%rax, 48(%rsp)
	movq	%rax, %rbp
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_4929
	testq	%rbp, %rbp
	je	.Lhrdbf_4929
	movq	%rbp, 72(%rsp)
	testq	%rbx, %rbx
	je	.Lhrdbf_4921
	xorl	%r15d, %r15d
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.Lhrdbf_4923:
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrdbf_app_view_visible
	testl	%eax, %eax
	je	.Lhrdbf_4922
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrdbf_app_view_rec
	movl	%eax, 0(%rbp,%r15,4)
	addq	$1, %r15
.Lhrdbf_4922:
	addq	$1, %r13
	cmpq	%r13, %rbx
	jne	.Lhrdbf_4923
	imulq	$160912, 8(%rsp), %rax
	movq	%r15, 32(%rsp)
	movzwl	hrdbf_wa_tab+32(%rax), %edx
	movzwl	hrdbf_wa_tab+34(%rax), %ecx
	movl	$1073741823, %eax
	subl	%edx, %eax
	movq	%rdx, %rsi
	xorl	%edx, %edx
	divq	%rcx
	cmpq	%r15, %rax
	jb	.Lhrdbf_4926
.Lhrdbf_4925:
	movq	32(%rsp), %rax
	xorl	%ebx, %ebx
	movl	$34, %r10d
	xorl	%r9d, %r9d
	movq	$-1, %r8
	movl	$3, %edx
	movq	%rbx, %rdi
	imulq	%rax, %rcx
	movl	$9, %eax
	leaq	1(%rcx,%rsi), %rsi
	movq	%rsi, 80(%rsp)
	syscall
	movq	%rax, 40(%rsp)
	cmpq	$-4095, %rax
	jb	.Lhrdbf_4927
	movl	$11, %eax
.Lhrdbf_5126:
	movq	16(%rsp), %rsi
	movq	%rbp, %rdi
	movq	%rbx, %rdx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_4929
.Lhrdbf_4930:
	call .Lhrdbf_entry_hrdbf_transfer_release.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4926:
	movl	$11, %eax
	xorl	%edx, %edx
.Lhrdbf_5128:
	movq	16(%rsp), %rsi
	movq	%rbp, %rdi
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_4929
	jmp	.Lhrdbf_4930
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4927:
	cmpq	$0, 40(%rsp)
	je	.Lhrdbf_4931
	imulq	$160912, 8(%rsp), %rcx
	xorl	%eax, %eax
	movq	40(%rsp), %rsi
	cmpw	$0, hrdbf_wa_tab+32(%rcx)
	leaq	hrdbf_wa_tab(%rcx), %rdx
	je	.Lhrdbf_4936
.Lhrdbf_4932:
	movq	32960(%rdx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%rsi,%rax)
	movzwl	32(%rdx), %ecx
	addq	$1, %rax
	cmpq	%rcx, %rax
	jb	.Lhrdbf_4932
.Lhrdbf_4936:
	imulq	$160912, 8(%rsp), %r9
	movq	40(%rsp), %rax
	movb	$0, 28(%rax)
	movzwl	hrdbf_wa_tab+32(%r9), %eax
	movq	%rax, 56(%rsp)
	movl	(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_5140
	cmpq	$0, 32(%rsp)
	je	.Lhrdbf_4937
	movl	64(%rsp), %r13d
	xorl	%r15d, %r15d
	movl	%r14d, 88(%rsp)
	xorl	%ebx, %ebx
	movq	%r15, (%rsp)
	movq	48(%rsp), %r11
	movq	%rbp, 72(%rsp)
	leaq	608(%rsp,%r13,8), %r10
	movq	%r9, 48(%rsp)
	movq	%r10, %r9
.Lhrdbf_4956:
	movl	(%r11), %r10d
	testl	%ebx, %ebx
	jne	.Lhrdbf_5141
	movl	140(%rsp), %ebx
	testl	%ebx, %ebx
	je	.Lhrdbf_5115
	movq	48(%rsp), %rax
	movzwl	hrdbf_wa_tab+34(%rax), %eax
.Lhrdbf_4942:
	movq	40(%rsp), %rbx
	movq	56(%rsp), %rdi
	leal	-1(%r10), %edx
	imulq	%rax, %rdx
	leaq	(%rbx,%rdi), %rsi
	movq	48(%rsp), %rbx
	movzwl	hrdbf_wa_tab+32(%rbx), %eax
	movq	hrdbf_wa_tab(%rbx), %rcx
	movb	$32, (%rsi)
	leaq	hrdbf_wa_tab(%rbx), %r8
	addq	%rax, %rdx
	xorl	%eax, %eax
	cmpw	$1, hrdbf_wa_tab+34(%rbx)
	leaq	(%rcx,%rdx), %rdi
	jbe	.Lhrdbf_4946
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_4943:
	movzbl	1(%rdi,%rax), %edx
	movb	%dl, 1(%rsi,%rax)
	addq	$1, %rax
	movzwl	34(%r8), %edx
	leal	1(%rax), %ecx
	cmpl	%edx, %ecx
	jb	.Lhrdbf_4943
.Lhrdbf_4946:
	movl	64(%rsp), %r8d
	leaq	608(%rsp), %rax
	testl	%r8d, %r8d
	je	.Lhrdbf_5124
	movq	%r9, %rdx
	subq	%rax, %rdx
	andl	$8, %edx
	je	.Lhrdbf_4944
	leaq	616(%rsp), %rax
	movq	$0, 608(%rsp)
	cmpq	%rax, %r9
	je	.Lhrdbf_5100
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_4944:
	movq	$0, (%rax)
	addq	$16, %rax
	movq	$0, -8(%rax)
	cmpq	%rax, %r9
	jne	.Lhrdbf_4944
.Lhrdbf_5100:
	movl	%r10d, %eax
.Lhrdbf_4947:
	movq	48(%rsp), %rbx
	xorl	%r14d, %r14d
	movd	%eax, %xmm3
	movl	%r10d, 96(%rsp)
	movq	%r11, 104(%rsp)
	leaq	224(%rsp), %r15
	movq	hrdbf_wa_tab+24(%rbx), %rbp
	addq	$hrdbf_wa_tab, %rbx
	movq	%r9, 112(%rsp)
	movq	%rbx, %rax
	movq	%r14, %rbx
	movq	%rax, %r14
	jmp	.Lhrdbf_4952
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5143:
	movabs	$9223372036854775807, %rsi
	subq	%rax, %rsi
	cmpq	%rdx, %rsi
	jl	.Lhrdbf_5115
.Lhrdbf_4951:
	addq	%rdx, %rax
	movq	%rax, 608(%rsp,%rbx,8)
	addq	$1, %rbx
	cmpq	%rbx, %r13
	je	.Lhrdbf_5142
.Lhrdbf_4952:
	movzwl	(%r15,%rbx,2), %esi
	movq	%r12, %rdi
	leaq	144(%rsp), %rdx
	movq	%xmm3, 24(%r14)
	call .Lhrdbf_entry_hrdbf_get
	movq	%rbp, 24(%r14)
	testl	%eax, %eax
	jne	.Lhrdbf_5115
	movq	160(%rsp), %rax
	movq	608(%rsp,%rbx,8), %rdx
	testq	%rax, %rax
	jg	.Lhrdbf_5143
	je	.Lhrdbf_4951
	movabs	$-9223372036854775808, %rsi
	subq	%rax, %rsi
	cmpq	%rdx, %rsi
	jle	.Lhrdbf_4951
.Lhrdbf_5115:
	movq	72(%rsp), %rbp
.Lhrdbf_4953:
	movl	$11, %r8d
	movq	40(%rsp), %rdi
	movq	80(%rsp), %rsi
	xorl	%edx, %edx
	movq	%r8, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_4930
	movq	%r8, %rax
	jmp	.Lhrdbf_5128
.Lhrdbf_5142:
	movl	96(%rsp), %r10d
	movq	104(%rsp), %r11
	movq	112(%rsp), %r9
.Lhrdbf_5124:
	addq	$1, (%rsp)
	movq	32(%rsp), %rdi
	movl	%r10d, %ebx
	addq	$4, %r11
	movq	(%rsp), %rax
	cmpq	%rdi, %rax
	jne	.Lhrdbf_4956
	movl	88(%rsp), %r14d
	movq	72(%rsp), %rbp
.Lhrdbf_4954:
	testl	%ebx, %ebx
	jne	.Lhrdbf_5144
.Lhrdbf_4937:
	xorl	%r13d, %r13d
.Lhrdbf_4957:
	movq	40(%rsp), %r15
	movq	56(%rsp), %rbx
	movl	%r14d, %esi
	movb	$26, (%r15,%rbx)
	movq	%r15, %rdi
	call .Lhrdbf_entry_hrdbf_file_stamp
	testl	%eax, %eax
	jne	.Lhrdbf_4978
	addq	$1, %rbx
	movq	%r15, %rsi
	movl	$hrdbf_maintenance_view, %edi
	movq	%rbx, %rdx
	call .Lhrdbf_entry_hrdbf_open
	testl	%eax, %eax
	jne	.Lhrdbf_4978
	xorl	%esi, %esi
	xorl	%edi, %edi
	xorl	%ecx, %ecx
	movq	%rbx, %rdx
	movl	%esi, hrdbf_maintenance_view+16(%rip)
	movq	40(%rsp), %rsi
	movq	%rdi, hrdbf_maintenance_view+24(%rip)
	movq	%rdi, hrdbf_maintenance_view+48(%rip)
	movq	%rdi, hrdbf_maintenance_view+56(%rip)
	leaq	1120(%rsp), %rdi
	movq	%rcx, hrdbf_maintenance_view(%rip)
	movq	%rcx, hrdbf_maintenance_view+8(%rip)
	movl	$16842752, hrdbf_maintenance_view+36(%rip)
	movb	$0, hrdbf_maintenance_view+40(%rip)
	call .Lhrdbf_entry_hrdbf_app_create_new
	movl	%eax, %r8d
.Lhrdbf_4970:
	movl	$11, %r9d
	movq	40(%rsp), %rdi
	movq	80(%rsp), %rsi
	xorl	%edx, %edx
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_4930
	testq	%r13, %r13
	je	.Lhrdbf_4981
	movq	16(%rsp), %rsi
	movq	%r9, %rax
	movq	%r13, %rdi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_4930
.Lhrdbf_4981:
	movq	16(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%rbp, %rdi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_4930
	movslq	%r8d, %rax
	cmpl	$-1, %r8d
	jne	.Lhrdbf_4876
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_4982:
	addq	$1, %rdx
	cmpb	$0, .Lhrdbf_C197(%rdx)
	jne	.Lhrdbf_4982
	movl	$1, %eax
	movl	$2, %edi
	movl	$.Lhrdbf_C197, %esi
	syscall
	jmp	.Lhrdbf_4929
.Lhrdbf_5141:
	movq	%r12, %rbp
	movl	%r10d, %r15d
	movq	%r11, %r14
	movq	%r9, %r12
.Lhrdbf_4955:
	movl	28(%rsp), %r8d
	movl	%r15d, %edx
	movl	%ebx, %esi
	movq	%rbp, %rdi
	leaq	140(%rsp), %r9
	leaq	352(%rsp), %rcx
	call .Lhrdbf_entry_hrdbf_sort_compare
	movl	%eax, %edx
	movl	140(%rsp), %eax
	testl	%edx, %edx
	je	.Lhrdbf_4939
	movq	%r12, %r9
	movq	%rbp, %r12
	testl	%eax, %eax
	je	.Lhrdbf_5115
	movq	40(%rsp), %rax
	movl	64(%rsp), %ecx
	movl	%r15d, 96(%rsp)
	movq	%rbp, %rsi
	movq	56(%rsp), %rbx
	leaq	224(%rsp), %r15
	movq	%r9, 112(%rsp)
	leaq	608(%rsp), %r8
	movq	%r15, %rdx
	movq	%r14, 104(%rsp)
	leaq	(%rax,%rbx), %rdi
	call .Lhrdbf_entry_hrdbf_total_store
	testl	%eax, %eax
	je	.Lhrdbf_5115
	movq	48(%rsp), %rax
	addl	$1, 88(%rsp)
	movq	112(%rsp), %r9
	movq	104(%rsp), %r11
	movzwl	hrdbf_wa_tab+34(%rax), %eax
	movl	96(%rsp), %r10d
	addq	%rax, %rbx
	movq	%rbx, 56(%rsp)
	jmp	.Lhrdbf_4942
.Lhrdbf_4939:
	testl	%eax, %eax
	je	.Lhrdbf_5115
	cmpl	$0, 64(%rsp)
	je	.Lhrdbf_5145
	movq	%r12, %r9
	movq	%r14, %r11
	movq	%rbp, %r12
	movl	%r15d, %eax
	movl	%ebx, %r10d
	jmp	.Lhrdbf_4947
.Lhrdbf_5140:
	cmpq	$1, 32(%rsp)
	jbe	.Lhrdbf_4999
	xorl	%r13d, %r13d
	movq	16(%rsp), %rsi
	orq	$-1, %r8
	xorl	%r9d, %r9d
	movl	$34, %r10d
	movl	$9, %eax
	movq	%r13, %rdi
	movl	$3, %edx
	syscall
	movq	%rax, %rbx
	cmpq	$-4095, %rax
	jb	.Lhrdbf_4960
	movl	$11, %r8d
	movq	40(%rsp), %rdi
	movq	80(%rsp), %rsi
	movq	%r13, %rdx
	movq	%r8, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_4930
	movq	16(%rsp), %rsi
	movq	%r8, %rax
	movq	%rbp, %rdi
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_4929
	jmp	.Lhrdbf_4930
.Lhrdbf_4931:
	movq	16(%rsp), %rsi
	movq	40(%rsp), %rdx
	movl	$11, %eax
	movq	%rbp, %rdi
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_4929
	jmp	.Lhrdbf_4930
.Lhrdbf_4921:
	imulq	$160912, 8(%rsp), %rax
	movzwl	hrdbf_wa_tab+32(%rax), %esi
	movzwl	hrdbf_wa_tab+34(%rax), %ecx
	xorl	%eax, %eax
	movq	%rax, 32(%rsp)
	jmp	.Lhrdbf_4925
.Lhrdbf_4913:
	movw	%ax, 0(%r13)
	movq	608(%rsp), %rax
	addl	$1, 64(%rsp)
	cmpq	%rbp, %rax
	jb	.Lhrdbf_4915
	jmp	.Lhrdbf_4916
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_4917:
	addq	$1, %rax
	cmpq	%rax, %rbp
	je	.Lhrdbf_5108
.Lhrdbf_4915:
	movzbl	(%r12,%rax), %edx
	cmpb	$32, %dl
	je	.Lhrdbf_4917
	cmpb	$9, %dl
	je	.Lhrdbf_4917
.Lhrdbf_4916:
	cmpq	%rax, %rbp
	je	.Lhrdbf_5108
	leaq	1(%rax), %rdx
	addq	$2, %r13
	cmpb	$44, (%r12,%rax)
	movq	%rdx, 608(%rsp)
	je	.Lhrdbf_4918
	jmp	.Lhrdbf_4929
.Lhrdbf_4960:
	testq	%rax, %rax
	je	.Lhrdbf_4962
	movq	%rax, (%rsp)
	movq	32(%rsp), %rcx
	movq	%rax, %r10
	movq	%r12, %rdi
	movq	72(%rsp), %r13
	movl	$1, %edx
.Lhrdbf_4963:
	cmpq	%rcx, %rdx
	jnb	.Lhrdbf_5146
	leaq	(%rdx,%rdx), %rbx
	xorl	%eax, %eax
	movq	%r13, %r11
	movq	%rbx, 64(%rsp)
.Lhrdbf_4972:
	leaq	(%rdx,%rax), %r13
	movq	%rax, %r15
	movq	%r10, %rsi
	movq	%rcx, %rbx
	cmpq	%rcx, %r13
	leaq	(%rdx,%r13), %rax
	movq	%rbp, 48(%rsp)
	leaq	1(%r15), %r12
	cmova	%rcx, %r13
	cmpq	%rcx, %rax
	movq	%rcx, 72(%rsp)
	movq	%r11, %rbp
	movq	%rdx, 88(%rsp)
	cmovbe	%rax, %rbx
	movq	%r13, %r14
	movq	%r13, %r10
	movq	%rax, 96(%rsp)
	movq	%rsi, %r13
	jmp	.Lhrdbf_4965
.Lhrdbf_4966:
	movl	0(%rbp,%r14,4), %edx
	cmpq	%r10, %r15
	jb	.Lhrdbf_5147
.Lhrdbf_4968:
	addq	$1, %r14
.Lhrdbf_4967:
	movl	140(%rsp), %r8d
	movl	%edx, -4(%r13,%r12,4)
	addq	$1, %r12
	testl	%r8d, %r8d
	je	.Lhrdbf_5117
.Lhrdbf_4965:
	leaq	-1(%r12), %rax
	cmpq	%rbx, %rax
	jnb	.Lhrdbf_5148
	cmpq	%rbx, %r14
	jne	.Lhrdbf_4966
.Lhrdbf_4969:
	movl	0(%rbp,%r15,4), %edx
	addq	$1, %r15
	jmp	.Lhrdbf_4967
.Lhrdbf_5147:
	movl	0(%rbp,%r15,4), %esi
	movl	28(%rsp), %r8d
	leaq	140(%rsp), %r9
	leaq	352(%rsp), %rcx
	movq	%r10, 120(%rsp)
	movl	%edx, 112(%rsp)
	movq	%rdi, 104(%rsp)
	call .Lhrdbf_entry_hrdbf_sort_compare
	movq	104(%rsp), %rdi
	movl	112(%rsp), %edx
	cmpl	$1, %eax
	movq	120(%rsp), %r10
	jne	.Lhrdbf_4969
	jmp	.Lhrdbf_4968
.Lhrdbf_5148:
	movq	72(%rsp), %rcx
	movq	96(%rsp), %rax
	movq	%rbp, %r11
	movq	%r13, %r10
	movq	88(%rsp), %rdx
	movq	48(%rsp), %rbp
	cmpq	%rcx, %rax
	jb	.Lhrdbf_4972
	movq	64(%rsp), %rbx
	movq	%r11, %r13
	xchgq	%r10, %r13
	movq	%rbx, %rdx
	jmp	.Lhrdbf_4963
.Lhrdbf_5117:
	movq	(%rsp), %r13
	movq	48(%rsp), %rbp
	jmp	.Lhrdbf_4970
.Lhrdbf_4999:
	xorl	%r13d, %r13d
.Lhrdbf_4959:
	movq	56(%rsp), %rdi
	movq	72(%rsp), %r10
	xorl	%r14d, %r14d
	imulq	$160912, 8(%rsp), %rax
	addq	$hrdbf_wa_tab, %rax
.Lhrdbf_4976:
	movq	40(%rsp), %rbx
	leaq	(%rbx,%rdi), %r8
	movq	32(%rsp), %rbx
	cmpq	%rbx, %r14
	je	.Lhrdbf_5149
	movl	(%r10,%r14,4), %edx
	movq	(%rax), %r9
	leal	-1(%rdx), %ecx
	movzwl	34(%rax), %edx
	imulq	%rdx, %rcx
	movzwl	32(%rax), %edx
	movb	$32, (%r8)
	addq	%rdx, %rcx
	movzwl	34(%rax), %edx
	cmpw	$1, %dx
	jbe	.Lhrdbf_4974
	xorl	%esi, %esi
	addq	%r9, %rcx
.Lhrdbf_4975:
	movzbl	1(%rcx,%rsi), %edx
	movb	%dl, 1(%r8,%rsi)
	addq	$1, %rsi
	movzwl	34(%rax), %r9d
	leal	1(%rsi), %r11d
	movq	%r9, %rdx
	cmpl	%r9d, %r11d
	jb	.Lhrdbf_4975
.Lhrdbf_4974:
	addq	%rdx, %rdi
	addq	$1, %r14
	jmp	.Lhrdbf_4976
.Lhrdbf_5108:
	movl	%ebx, %r14d
	movq	%rdi, %r12
	jmp	.Lhrdbf_4909
.Lhrdbf_4962:
	movl	$11, %r8d
	movq	40(%rsp), %rdi
	movq	80(%rsp), %rsi
	movq	%rbx, %rdx
	movq	%r8, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_4930
	movq	%r8, %rax
	jmp	.Lhrdbf_5126
.Lhrdbf_4978:
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_4970
.Lhrdbf_5144:
	movq	40(%rsp), %rax
	movq	56(%rsp), %rbx
	leaq	224(%rsp), %rdx
	leaq	608(%rsp), %r8
	movl	64(%rsp), %ecx
	movq	%r12, %rsi
	leaq	(%rax,%rbx), %rdi
	call .Lhrdbf_entry_hrdbf_total_store
	testl	%eax, %eax
	je	.Lhrdbf_4953
	imulq	$160912, 8(%rsp), %rax
	addl	$1, %r14d
	movzwl	hrdbf_wa_tab+34(%rax), %eax
	addq	%rax, %rbx
	movq	%rbx, 56(%rsp)
	jmp	.Lhrdbf_4937
.Lhrdbf_5145:
	addq	$1, (%rsp)
	addq	$4, %r14
	movq	(%rsp), %rax
	cmpq	%rax, 32(%rsp)
	je	.Lhrdbf_5116
	movl	(%r14), %r15d
	jmp	.Lhrdbf_4955
.Lhrdbf_5138:
	movq	%r15, %rax
	xorl	%r11d, %r11d
	xorl	%edi, %edi
	jmp	.Lhrdbf_4893
.Lhrdbf_5116:
	movq	%rbp, %r12
	movl	88(%rsp), %r14d
	movq	72(%rsp), %rbp
	jmp	.Lhrdbf_4954
.Lhrdbf_5149:
	movq	%rdi, 56(%rsp)
	jmp	.Lhrdbf_4957
.Lhrdbf_5146:
	movq	%r13, 72(%rsp)
	movq	(%rsp), %r13
	jmp	.Lhrdbf_4959
	.size	hrdbf_sort_total_impl, .-hrdbf_sort_total_impl
	.p2align 4
	.globl	hrntx_filter_compile
	.type	hrntx_filter_compile, @function
hrntx_filter_compile:
.Lhrdbf_entry_hrntx_filter_compile:
	movq	$0, 56(%rdi)
	movl	$0, 44(%rdi)
	movq	$0, 48(%rdi)
	testq	%rcx, %rcx
	je	.Lhrdbf_5167
	pushq	%r12
	pushq	%rbp
	movq	%rcx, %rbp
	pushq	%rbx
	subq	$48, %rsp
	cmpq	$200, %rcx
	ja	.Lhrdbf_5155
	movq	%rdx, %r12
	testq	%rdx, %rdx
	je	.Lhrdbf_5155
	movq	%rdi, 32(%rsp)
	movq	%rdi, %rbx
	movq	%rsp, %rdi
	movq	%rdx, (%rsp)
	movq	%rcx, 8(%rsp)
	movq	$0, 16(%rsp)
	movl	$0, 24(%rsp)
	movq	%rsi, 40(%rsp)
	call .Lhrdbf_entry_hrdbf_local_cxor
	testl	%eax, %eax
	jne	.Lhrdbf_5171
.Lhrdbf_5155:
	xorl	%eax, %eax
.Lhrdbf_5150:
	addq	$48, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5171:
	movq	16(%rsp), %rax
	movq	8(%rsp), %rcx
	cmpq	%rcx, %rax
	jnb	.Lhrdbf_5156
	movq	(%rsp), %rsi
	jmp	.Lhrdbf_5157
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5158:
	addq	$1, %rax
	movq	%rax, 16(%rsp)
	cmpq	%rax, %rcx
	je	.Lhrdbf_5156
.Lhrdbf_5157:
	movzbl	(%rsi,%rax), %edx
	cmpb	$32, %dl
	je	.Lhrdbf_5158
	cmpb	$9, %dl
	je	.Lhrdbf_5158
.Lhrdbf_5156:
	cmpq	%rax, %rbp
	jne	.Lhrdbf_5155
	movl	$1, 44(%rbx)
	movl	$1, %eax
	movq	%r12, 48(%rbx)
	movl	%ebp, 56(%rbx)
	jmp	.Lhrdbf_5150
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5167:
	movl	$1, %eax
	ret
	.size	hrntx_filter_compile, .-hrntx_filter_compile
	.p2align 4
	.globl	hrntx_key_compile
	.type	hrntx_key_compile, @function
hrntx_key_compile:
.Lhrdbf_entry_hrntx_key_compile:
	pushq	%r14
	xorl	%eax, %eax
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$48, %rsp
	movw	%ax, 28(%rdi)
	leaq	-1(%rcx), %rax
	movq	$0, 144(%rdi)
	movq	$0, 136(%rdi)
	cmpq	$199, %rax
	ja	.Lhrdbf_5176
	movq	%rdx, %r13
	testq	%rdx, %rdx
	jne	.Lhrdbf_5173
.Lhrdbf_5176:
	xorl	%ebp, %ebp
.Lhrdbf_5172:
	addq	$48, %rsp
	movl	%ebp, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5173:
	movq	%rdi, 32(%rsp)
	movq	%rdi, %r14
	movq	%rsp, %rdi
	movq	%rcx, %rbx
	movq	%rdx, (%rsp)
	movq	%rsp, %r12
	movq	%rcx, 8(%rsp)
	movq	%rsi, 24(%rsp)
	movl	%r8d, 40(%rsp)
	movq	$0, 16(%rsp)
	call .Lhrdbf_entry_hrdbf_local_nxkcomponent
	movl	%eax, %ebp
	testl	%eax, %eax
	je	.Lhrdbf_5176
	movq	16(%rsp), %rax
	.p2align 4
	.p2align 3
.Lhrdbf_5177:
	cmpq	%rbx, %rax
	jb	.Lhrdbf_5178
	jmp	.Lhrdbf_5181
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5180:
	addq	$1, %rax
	cmpq	%rax, %rbx
	je	.Lhrdbf_5184
.Lhrdbf_5178:
	movzbl	0(%r13,%rax), %edx
	cmpb	$32, %dl
	je	.Lhrdbf_5180
	cmpb	$9, %dl
	je	.Lhrdbf_5180
	cmpq	%rbx, %rax
	jnb	.Lhrdbf_5181
	cmpb	$43, %dl
	jne	.Lhrdbf_5182
	jmp	.Lhrdbf_5197
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5185:
	addq	$1, %rax
	cmpq	%rax, %rbx
	je	.Lhrdbf_5184
.Lhrdbf_5182:
	movzbl	0(%r13,%rax), %edx
	cmpb	$32, %dl
	je	.Lhrdbf_5185
	cmpb	$9, %dl
	je	.Lhrdbf_5185
.Lhrdbf_5181:
	cmpq	%rax, %rbx
	jne	.Lhrdbf_5176
	.p2align 4
	.p2align 3
.Lhrdbf_5184:
	cmpw	$0, 28(%r14)
	je	.Lhrdbf_5176
	movq	%r13, 136(%r14)
	movl	%ebx, 144(%r14)
	movl	$8, 128(%r14)
	jmp	.Lhrdbf_5172
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5197:
	addq	$1, %rax
	cmpb	$2, 156(%r14)
	ja	.Lhrdbf_5176
	movq	%r12, %rdi
	movq	%rax, 16(%rsp)
	call .Lhrdbf_entry_hrdbf_local_nxkcomponent
	movl	%eax, %edx
	movq	16(%rsp), %rax
	testl	%edx, %edx
	jne	.Lhrdbf_5177
	jmp	.Lhrdbf_5176
	.size	hrntx_key_compile, .-hrntx_key_compile
	.p2align 4
	.type	hrdbf_local_nxshape, @function
hrdbf_local_nxshape:
.Lhrdbf_entry_hrdbf_local_nxshape:
	pushq	%r13
	movq	%rcx, %r13
	pushq	%r12
	movq	%rdx, %r12
	movq	%rcx, %rdx
	pushq	%rbp
	movq	%rdi, %rbp
	pushq	%rbx
	movq	%rsi, %rbx
	movq	%r12, %rsi
	movq	%rbx, %rdi
	subq	$8, %rsp
	call .Lhrdbf_entry_hrntx_find_field
	movzwl	36(%rbx), %edx
	movq	$0, 144(%rbp)
	movq	$0, 136(%rbp)
	movl	$0, 128(%rbp)
	cmpl	%edx, %eax
	jnb	.Lhrdbf_5214
	movl	%eax, %edx
	salq	$4, %rdx
	addq	%rdx, %rbx
	movzbl	76(%rbx), %edi
	movzbl	75(%rbx), %edx
	movl	%edi, %ecx
	cmpl	$78, %edx
	je	.Lhrdbf_5215
	cmpl	$64, %edx
	je	.Lhrdbf_5207
	cmpl	$84, %edx
	je	.Lhrdbf_5207
	xorl	%esi, %esi
	cmpl	$68, %edx
	je	.Lhrdbf_5216
	cmpl	$67, %edx
	jne	.Lhrdbf_5198
	xorl	%esi, %esi
	testl	%edi, %edi
	setne	%sil
	jmp	.Lhrdbf_5203
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5207:
	movl	$1, %esi
	movl	$17, %ecx
.Lhrdbf_5203:
	movw	%ax, 30(%rbp)
	movw	%cx, 28(%rbp)
.Lhrdbf_5198:
	addq	$8, %rsp
	movl	%esi, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5215:
	xorl	%esi, %esi
	cmpl	$16, %edi
	ja	.Lhrdbf_5198
	movzbl	77(%rbx), %edx
	testb	%dl, %dl
	je	.Lhrdbf_5202
	addl	$2, %edx
	cmpl	%edx, %edi
	jb	.Lhrdbf_5198
.Lhrdbf_5202:
	movl	$7, 128(%rbp)
	xorl	%esi, %esi
	testl	%edi, %edi
	setne	%sil
	jmp	.Lhrdbf_5203
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5214:
	addq	$8, %rsp
	movq	%r13, %rcx
	movq	%r12, %rdx
	movq	%rbx, %rsi
	movq	%rbp, %rdi
	popq	%rbx
	movl	$255, %r8d
	popq	%rbp
	popq	%r12
	popq	%r13
	jmp .Lhrdbf_entry_hrntx_key_compile
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5216:
	cmpl	$8, %edi
	jne	.Lhrdbf_5198
	movl	$1, %esi
	movl	$8, %ecx
	jmp	.Lhrdbf_5203
	.size	hrdbf_local_nxshape, .-hrdbf_local_nxshape
	.p2align 4
	.type	hrdbf_local_cxshape, @function
hrdbf_local_cxshape:
.Lhrdbf_entry_hrdbf_local_cxshape:
	pushq	%r13
	movq	%rcx, %r13
	pushq	%r12
	movq	%rdx, %r12
	movq	%rcx, %rdx
	pushq	%rbp
	movq	%rdi, %rbp
	pushq	%rbx
	movq	%rsi, %rbx
	movq	%r12, %rsi
	movq	%rbx, %rdi
	subq	$8, %rsp
	call .Lhrdbf_entry_hrntx_find_field
	movzwl	36(%rbx), %edx
	movq	$0, 144(%rbp)
	movq	$0, 136(%rbp)
	movl	$0, 128(%rbp)
	cmpl	%edx, %eax
	jnb	.Lhrdbf_5226
	movw	%ax, 30(%rbp)
	movl	%eax, %eax
	salq	$4, %rax
	addq	%rax, %rbx
	movzbl	75(%rbx), %eax
	cmpb	$67, %al
	je	.Lhrdbf_5227
	xorl	%edx, %edx
	cmpb	$78, %al
	je	.Lhrdbf_5228
	cmpb	$68, %al
	je	.Lhrdbf_5229
.Lhrdbf_5217:
	addq	$8, %rsp
	movl	%edx, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5228:
	cmpb	$16, 76(%rbx)
	ja	.Lhrdbf_5217
	movl	$2, 128(%rbp)
	movl	$8, %edx
	movw	%dx, 28(%rbp)
.Lhrdbf_5222:
	movl	$1, %edx
	jmp	.Lhrdbf_5217
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5226:
	addq	$8, %rsp
	movq	%r13, %rcx
	movq	%r12, %rdx
	movq	%rbx, %rsi
	movq	%rbp, %rdi
	popq	%rbx
	movl	$240, %r8d
	popq	%rbp
	popq	%r12
	popq	%r13
	jmp .Lhrdbf_entry_hrntx_key_compile
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5227:
	movzbl	76(%rbx), %eax
	xorl	%edx, %edx
	movw	%ax, 28(%rbp)
	subl	$1, %eax
	cmpw	$239, %ax
	setbe	%dl
	addq	$8, %rsp
	popq	%rbx
	movl	%edx, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5229:
	movl	$3, 128(%rbp)
	movl	$8, %eax
	movw	%ax, 28(%rbp)
	jmp	.Lhrdbf_5222
	.size	hrdbf_local_cxshape, .-hrdbf_local_cxshape
	.p2align 4
	.globl	hrntx_key_encode
	.type	hrntx_key_encode, @function
hrntx_key_encode:
.Lhrdbf_entry_hrntx_key_encode:
	pushq	%r13
	pushq	%r12
	leal	-1(%rdx), %r12d
	pushq	%rbp
	pushq	%rbx
	movzwl	34(%rsi), %eax
	movq	%rdi, %rbx
	movq	(%rsi), %r13
	imulq	%rax, %r12
	movzwl	32(%rsi), %eax
	addq	%rax, %r12
	movl	148(%rdi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_5230
	movq	%rsi, %rbp
	movq	%rcx, %r10
	addq	$152, %rdi
	xorl	%eax, %eax
	xorl	%r11d, %r11d
	.p2align 4
	.p2align 3
.Lhrdbf_5240:
	movzwl	(%rdi), %edx
	movzbl	3(%rdi), %ecx
	salq	$4, %rdx
	movzwl	78(%rdx,%rbp), %r9d
	movzbl	2(%rdi), %edx
	addq	%r12, %rdx
	addq	%rdx, %r9
	movzbl	4(%rdi), %edx
	addq	%r13, %r9
	cmpb	$2, %dl
	ja	.Lhrdbf_5232
	xorl	%esi, %esi
	testb	%cl, %cl
	jne	.Lhrdbf_5233
	jmp	.Lhrdbf_5234
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5237:
	cmpb	$2, %dl
	jne	.Lhrdbf_5239
	movzbl	%cl, %edx
	leal	32(%rcx), %r8d
	subl	$65, %edx
	cmpl	$26, %edx
	cmovb	%r8d, %ecx
.Lhrdbf_5239:
	movb	%cl, (%r10,%rax)
	leal	1(%rax), %r8d
	movzbl	3(%rdi), %eax
	addq	$1, %rsi
	cmpl	%eax, %esi
	jnb	.Lhrdbf_5242
	movzbl	4(%rdi), %edx
	movl	%r8d, %eax
.Lhrdbf_5233:
	movzbl	(%r9,%rsi), %ecx
	cmpb	$1, %dl
	jne	.Lhrdbf_5237
	leal	-97(%rcx), %r8d
	leal	-32(%rcx), %edx
	cmpb	$26, %r8b
	cmovb	%edx, %ecx
	jmp	.Lhrdbf_5239
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5242:
	movl	%r8d, %eax
.Lhrdbf_5234:
	addl	$1, %r11d
	addq	$6, %rdi
	cmpl	148(%rbx), %r11d
	jb	.Lhrdbf_5240
.Lhrdbf_5230:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
.Lhrdbf_5232:
	movzbl	%dl, %eax
	subl	$3, %eax
	cmpl	$2, %eax
	ja	.Lhrdbf_5230
	testq	%rcx, %rcx
	je	.Lhrdbf_5230
	movzbl	(%r9), %edx
	salq	$8, %rax
	addq	$hrdbf_es1_ranks, %rax
	movzbl	(%rax,%rdx), %esi
	cmpb	$-1, %sil
	je	.Lhrdbf_5230
	testq	%r10, %r10
	je	.Lhrdbf_5230
	xorl	%edx, %edx
	jmp	.Lhrdbf_5236
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5260:
	movzbl	(%r9,%rdx), %esi
	movzbl	(%rax,%rsi), %esi
	cmpb	$-1, %sil
	je	.Lhrdbf_5230
.Lhrdbf_5236:
	movb	%sil, (%r10,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_5260
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.size	hrntx_key_encode, .-hrntx_key_encode
	.p2align 4
	.type	hrdbf_local_nxrecord_key, @function
hrdbf_local_nxrecord_key:
.Lhrdbf_entry_hrdbf_local_nxrecord_key:
	subq	$8, %rsp
	movzwl	30(%rdi), %r9d
	movq	%rsi, %rax
	movl	%edx, %r8d
	movzwl	34(%rax), %r10d
	movq	%r9, %rdx
	salq	$4, %rdx
	addq	%rsi, %rdx
	leal	-1(%r8), %esi
	imulq	%r10, %rsi
	movzwl	32(%rax), %r10d
	addq	%r10, %rsi
	movzwl	78(%rdx), %r10d
	addq	%r10, %rsi
	addq	(%rax), %rsi
	cmpl	$8, 128(%rdi)
	je	.Lhrdbf_5278
	movzbl	75(%rdx), %edx
	cmpb	$78, %dl
	je	.Lhrdbf_5279
	cmpb	$64, %dl
	je	.Lhrdbf_5265
	cmpb	$84, %dl
	je	.Lhrdbf_5265
	xorl	%eax, %eax
	cmpw	$0, 28(%rdi)
	je	.Lhrdbf_5270
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_5266:
	movzbl	(%rsi,%rax), %edx
	movb	%dl, (%rcx,%rax)
	movzwl	28(%rdi), %edx
	addq	$1, %rax
	cmpl	%edx, %eax
	jb	.Lhrdbf_5266
.Lhrdbf_5270:
	movl	$1, %eax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5265:
	movl	(%rsi), %edi
	movl	4(%rsi), %eax
	movl	%edi, %esi
	orl	%eax, %esi
	je	.Lhrdbf_5280
	movl	%eax, %esi
	movq	%rcx, %rdx
	call .Lhrdbf_entry_hrntx_ts_key.part.0
	movl	$1, %eax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5278:
	movq	%rax, %rsi
	movl	%r8d, %edx
	call .Lhrdbf_entry_hrntx_key_encode
	movl	$1, %eax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5279:
	addq	$4, %r9
	movq	%rcx, %rdx
	addq	$8, %rsp
	salq	$4, %r9
	leaq	(%rax,%r9), %rdi
	jmp .Lhrdbf_entry_hrdbf_local_nxnum_record
.Lhrdbf_5280:
	movb	$48, (%rcx)
	leaq	17(%rcx), %rax
	addq	$1, %rcx
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_5269:
	movb	$48, (%rcx)
	addq	$2, %rcx
	movb	$48, -1(%rcx)
	cmpq	%rax, %rcx
	jne	.Lhrdbf_5269
	jmp	.Lhrdbf_5270
	.size	hrdbf_local_nxrecord_key, .-hrdbf_local_nxrecord_key
	.p2align 4
	.type	hrdbf_local_nxvisit, @function
hrdbf_local_nxvisit:
.Lhrdbf_entry_hrdbf_local_nxvisit:
	cmpl	$64, %edx
	je	.Lhrdbf_5353
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movl	%esi, %ebx
	subq	$328, %rsp
	testl	%esi, %esi
	je	.Lhrdbf_5285
	testl	$1023, %esi
	jne	.Lhrdbf_5285
	movq	(%rdi), %rsi
	movl	%ebx, %r13d
	movq	%rdi, %rbp
	movq	8(%rsi), %rax
	subq	$1024, %rax
	cmpq	%r13, %rax
	jb	.Lhrdbf_5285
	movl	%ebx, %ecx
	movl	%ebx, %eax
	movl	%edx, %r12d
	movl	$1, %edx
	shrl	$10, %ecx
	shrl	$13, %eax
	addq	16(%rdi), %rax
	andl	$7, %ecx
	sall	%cl, %edx
	movzbl	(%rax), %ecx
	testb	%dl, %cl
	jne	.Lhrdbf_5285
	movq	(%rsi), %r15
	orl	%edx, %ecx
	movb	%cl, (%rax)
	movzwl	32(%rdi), %eax
	addq	%r15, %r13
	movzwl	0(%r13), %r9d
	cmpw	%r9w, %ax
	jb	.Lhrdbf_5285
	testw	%r9w, %r9w
	jne	.Lhrdbf_5323
	testl	%r12d, %r12d
	je	.Lhrdbf_5323
	.p2align 4
	.p2align 3
.Lhrdbf_5285:
	movl	$1, %eax
.Lhrdbf_5281:
	addq	$328, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5323:
	leal	4(%rax,%rax), %r11d
	xorl	%r10d, %r10d
.Lhrdbf_5290:
	movzwl	%r10w, %eax
	leal	2(%rax,%rax), %eax
	cltq
	movzwl	0(%r13,%rax), %edi
	movq	%rdi, %rax
	cmpl	%r11d, %edi
	jl	.Lhrdbf_5285
	movzwl	34(%rbp), %edx
	addq	%rdx, %rax
	movq	%rdx, %rsi
	cmpq	$1024, %rax
	ja	.Lhrdbf_5285
	testw	%r10w, %r10w
	je	.Lhrdbf_5287
	movzwl	%r10w, %edx
	movq	%r13, %rax
	leal	(%rdi,%rsi), %r14d
	leaq	0(%r13,%rdx,2), %r8
	.p2align 4
	.p2align 3
.Lhrdbf_5289:
	movzwl	2(%rax), %edx
	leal	(%rdx,%rsi), %ecx
	cmpl	%ecx, %edi
	jge	.Lhrdbf_5288
	cmpl	%r14d, %edx
	jl	.Lhrdbf_5285
.Lhrdbf_5288:
	addq	$2, %rax
	cmpq	%r8, %rax
	jne	.Lhrdbf_5289
.Lhrdbf_5287:
	addl	$1, %r10d
	cmpw	%r10w, %r9w
	jnb	.Lhrdbf_5290
	movzwl	2(%r13), %eax
	movl	0(%r13,%rax), %eax
	movl	%eax, 16(%rsp)
	testl	%eax, %eax
	jne	.Lhrdbf_5291
	movl	40(%rbp), %eax
	testl	%eax, %eax
	js	.Lhrdbf_5356
	cmpl	%r12d, %eax
	jne	.Lhrdbf_5285
.Lhrdbf_5291:
	movl	16(%rsp), %edx
	movzwl	%r9w, %eax
	movq	%r13, 8(%rsp)
	movl	%ebx, 40(%rsp)
	testl	%edx, %edx
	movl	%r12d, 44(%rsp)
	movq	%r15, %r12
	setne	23(%rsp)
	addq	%rax, %rax
	leaq	2(%r13,%rax), %rdi
	addq	%r13, %rax
	movq	%rdi, 32(%rsp)
	movq	%rax, 24(%rsp)
.Lhrdbf_5293:
	movq	8(%rsp), %rax
	movzwl	2(%rax), %ebx
	movl	0(%r13,%rbx), %esi
	movq	%rbx, %r15
	testl	%esi, %esi
	setne	%al
	cmpb	23(%rsp), %al
	jne	.Lhrdbf_5285
	movl	16(%rsp), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_5294
.Lhrdbf_5296:
	movq	8(%rsp), %rdi
	cmpq	%rdi, 24(%rsp)
	je	.Lhrdbf_5316
	movl	4(%r13,%rbx), %ebx
	testl	%ebx, %ebx
	je	.Lhrdbf_5298
	movq	8(%rbp), %rax
	movl	16(%rax), %eax
	cmpl	%ebx, %eax
	jb	.Lhrdbf_5298
	cmpl	%eax, 36(%rbp)
	jnb	.Lhrdbf_5298
	leal	-1(%rbx), %eax
	movl	$1, %edi
	movl	%eax, %ecx
	shrl	$3, %eax
	addq	24(%rbp), %rax
	andl	$7, %ecx
	movzbl	(%rax), %edx
	sall	%cl, %edi
	testb	%dil, %dl
	jne	.Lhrdbf_5298
	orl	%edi, %edx
	movb	%dl, (%rax)
	movq	8(%rbp), %rsi
	movl	%ebx, %edx
	movq	0(%rbp), %rdi
	movq	%rsi, 56(%rsp)
	movq	%rdi, 48(%rsp)
	call .Lhrdbf_entry_hrntx_filter_match
	cmpl	$1, %eax
	jne	.Lhrdbf_5298
	movq	56(%rsp), %rsi
	movq	48(%rsp), %rdi
	leaq	64(%rsp), %r14
	movl	%ebx, %edx
	movq	%r14, %rcx
	call .Lhrdbf_entry_hrdbf_local_nxrecord_key
	movl	%eax, %esi
	testl	%eax, %eax
	je	.Lhrdbf_5298
	movl	40(%rsp), %eax
	movq	48(%rsp), %rdi
	leal	8(%rax,%r15), %eax
	movl	%eax, %r15d
	movzwl	28(%rdi), %eax
	movq	%r15, %xmm0
	testq	%rax, %rax
	je	.Lhrdbf_5301
	xorl	%edx, %edx
	leaq	(%r12,%r15), %rcx
	jmp	.Lhrdbf_5302
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5358:
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.Lhrdbf_5357
.Lhrdbf_5302:
	movzbl	(%r14,%rdx), %r11d
	cmpb	%r11b, (%rcx,%rdx)
	je	.Lhrdbf_5358
.Lhrdbf_5298:
	movl	$4, %eax
	jmp	.Lhrdbf_5281
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5353:
	movl	$1, %eax
	ret
.Lhrdbf_5294:
	movl	44(%rsp), %eax
	movq	%rbp, %rdi
	leal	1(%rax), %edx
	call .Lhrdbf_entry_hrdbf_local_nxvisit
	testl	%eax, %eax
	je	.Lhrdbf_5296
	jmp	.Lhrdbf_5281
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5357:
	movl	36(%rbp), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_5304
.Lhrdbf_5319:
	movq	16(%rdi), %r10
	xorl	%edx, %edx
.Lhrdbf_5305:
	movd	%ebx, %xmm1
	movl	%edx, %eax
	addq	$2, 8(%rsp)
	addl	$1, %edx
	punpckldq	%xmm0, %xmm1
	movq	32(%rsp), %rbx
	movq	%xmm1, (%r10,%rax,8)
	movq	8(%rsp), %rax
	movl	%edx, 36(%rbp)
	cmpq	%rbx, %rax
	jne	.Lhrdbf_5293
.Lhrdbf_5316:
	xorl	%eax, %eax
	jmp	.Lhrdbf_5281
.Lhrdbf_5356:
	movl	%r12d, 40(%rbp)
	jmp	.Lhrdbf_5291
.Lhrdbf_5304:
	movq	16(%rdi), %r10
	leal	-1(%rdx), %ecx
	addq	%r12, %rax
	leaq	(%r10,%rcx,8), %rcx
	movl	4(%rcx), %r11d
	movl	(%rcx), %r14d
	leaq	(%rax,%r11), %r8
	leaq	(%r12,%r11), %rcx
	jmp	.Lhrdbf_5309
.Lhrdbf_5306:
	addq	$1, %rcx
	cmpq	%rcx, %r8
	je	.Lhrdbf_5317
.Lhrdbf_5309:
	movq	%rcx, %rax
	subq	%r11, %rax
	movzbl	(%rax,%r15), %eax
	cmpb	%al, (%rcx)
	je	.Lhrdbf_5306
	movl	$-1, %eax
	cmovnb	%esi, %eax
	cmpl	$0, 44(%rbp)
	jns	.Lhrdbf_5311
	xorl	%ecx, %ecx
	cmpl	$1, %eax
	sete	%cl
	movl	%ecx, 44(%rbp)
.Lhrdbf_5311:
	cmpl	$0, 44(%rbp)
	jle	.Lhrdbf_5312
	addl	$1, %eax
	je	.Lhrdbf_5285
.Lhrdbf_5320:
	cmpl	%ebx, %r14d
	jb	.Lhrdbf_5305
	andb	$1, %sil
	jne	.Lhrdbf_5305
	jmp	.Lhrdbf_5285
.Lhrdbf_5301:
	movl	36(%rbp), %edx
	testl	%edx, %edx
	je	.Lhrdbf_5319
	movq	16(%rdi), %r10
	leal	-1(%rdx), %eax
	movl	(%r10,%rax,8), %r14d
.Lhrdbf_5317:
	cmpl	$0, 36(%rdi)
	jne	.Lhrdbf_5298
	xorl	%esi, %esi
	xorl	%eax, %eax
	cmpl	$0, 44(%rbp)
	jg	.Lhrdbf_5320
.Lhrdbf_5321:
	testl	%eax, %eax
	jne	.Lhrdbf_5305
	cmpl	%ebx, %r14d
	jb	.Lhrdbf_5305
	jmp	.Lhrdbf_5285
.Lhrdbf_5312:
	subl	$1, %eax
	je	.Lhrdbf_5285
	orl	$-1, %eax
	jmp	.Lhrdbf_5321
	.size	hrdbf_local_nxvisit, .-hrdbf_local_nxvisit
	.p2align 4
	.type	hrdbf_local_cxencode, @function
hrdbf_local_cxencode:
.Lhrdbf_entry_hrdbf_local_cxencode:
	movl	%edx, %r8d
	movq	%rcx, %r11
	movzwl	34(%rsi), %ecx
	movzwl	30(%rdi), %edx
	leal	-1(%r8), %eax
	imulq	%rcx, %rax
	salq	$4, %rdx
	movzwl	32(%rsi), %ecx
	addq	%rsi, %rdx
	addq	%rcx, %rax
	movzwl	78(%rdx), %ecx
	addq	%rcx, %rax
	movl	128(%rdi), %ecx
	addq	(%rsi), %rax
	cmpl	$8, %ecx
	je	.Lhrdbf_5401
	cmpl	$2, %ecx
	je	.Lhrdbf_5402
	cmpl	$3, %ecx
	je	.Lhrdbf_5371
	xorl	%edx, %edx
	cmpw	$0, 28(%rdi)
	je	.Lhrdbf_5403
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_5372:
	movzbl	(%rax,%rdx), %ecx
	movb	%cl, (%r11,%rdx)
	movzwl	28(%rdi), %ecx
	addq	$1, %rdx
	cmpl	%ecx, %edx
	jb	.Lhrdbf_5372
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5403:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5402:
	movzbl	76(%rdx), %ecx
	movabs	$-9223372036854775808, %rdx
	testb	%cl, %cl
	je	.Lhrdbf_5368
	movsd	.Lhrdbf_C198(%rip), %xmm3
	addq	%rax, %rcx
	xorl	%edi, %edi
	xorl	%esi, %esi
	movsd	.Lhrdbf_C0(%rip), %xmm2
	pxor	%xmm0, %xmm0
	jmp	.Lhrdbf_5364
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5405:
	cmpl	$46, %edx
	je	.Lhrdbf_5382
	subl	$48, %edx
	cmpl	$9, %edx
	ja	.Lhrdbf_5363
	mulsd	%xmm2, %xmm0
	pxor	%xmm1, %xmm1
	cvtsi2sdl	%edx, %xmm1
	addsd	%xmm1, %xmm0
	testl	%edi, %edi
	je	.Lhrdbf_5363
	mulsd	%xmm2, %xmm3
	.p2align 4
	.p2align 3
.Lhrdbf_5363:
	addq	$1, %rax
	cmpq	%rcx, %rax
	je	.Lhrdbf_5404
.Lhrdbf_5364:
	movzbl	(%rax), %edx
	cmpl	$45, %edx
	jne	.Lhrdbf_5405
	addq	$1, %rax
	movl	$1, %esi
	cmpq	%rcx, %rax
	jne	.Lhrdbf_5364
.Lhrdbf_5404:
	testl	%esi, %esi
	je	.Lhrdbf_5365
	xorpd	.Lhrdbf_C199(%rip), %xmm0
.Lhrdbf_5365:
	divsd	%xmm3, %xmm0
	pxor	%xmm1, %xmm1
	ucomisd	%xmm1, %xmm0
	jp	.Lhrdbf_5386
	movabs	$-9223372036854775808, %rdx
	je	.Lhrdbf_5368
.Lhrdbf_5386:
	movq	%xmm0, %rax
	movq	%rax, %rdx
	notq	%rdx
	testq	%rax, %rax
	jns	.Lhrdbf_5406
.Lhrdbf_5368:
	movl	$56, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_5369:
	movq	%rdx, %rax
	addq	$1, %r11
	shrq	%cl, %rax
	subl	$8, %ecx
	movb	%al, -1(%r11)
	cmpl	$-8, %ecx
	jne	.Lhrdbf_5369
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5382:
	movl	$1, %edi
	jmp	.Lhrdbf_5363
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5371:
	leaq	8(%rax), %rsi
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_5375:
	movzbl	(%rax), %edx
	leal	-48(%rdx), %ecx
	cmpb	$9, %cl
	ja	.Lhrdbf_5374
	leal	(%rdi,%rdi,4), %ecx
	leal	-48(%rdx,%rcx,2), %edi
.Lhrdbf_5374:
	addq	$1, %rax
	cmpq	%rax, %rsi
	jne	.Lhrdbf_5375
	call .Lhrdbf_entry_hrdbf_local_cxjulian
	movabs	$-9223372036854775808, %rdx
	testl	%eax, %eax
	je	.Lhrdbf_5378
	pxor	%xmm4, %xmm4
	cvtsi2sdl	%eax, %xmm4
	movq	%xmm4, %rax
	movq	%rax, %rdx
	notq	%rdx
	testq	%rax, %rax
	jns	.Lhrdbf_5407
.Lhrdbf_5378:
	movl	$56, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_5379:
	movq	%rdx, %rax
	addq	$1, %r11
	shrq	%cl, %rax
	subl	$8, %ecx
	movb	%al, -1(%r11)
	cmpl	$-8, %ecx
	jne	.Lhrdbf_5379
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5401:
	movq	%r11, %rcx
	movl	%r8d, %edx
	jmp .Lhrdbf_entry_hrntx_key_encode
.Lhrdbf_5406:
	btcq	$63, %rax
	movq	%rax, %rdx
	jmp	.Lhrdbf_5368
.Lhrdbf_5407:
	btcq	$63, %rax
	movq	%rax, %rdx
	jmp	.Lhrdbf_5378
	.size	hrdbf_local_cxencode, .-hrdbf_local_cxencode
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
	subq	$600, %rsp
	movq	$512, 40(%rsp)
	cmpl	$64, %edx
	je	.Lhrdbf_5411
	movl	%esi, %eax
	cmpl	$1023, %esi
	ja	.Lhrdbf_5473
.Lhrdbf_5411:
	movl	$1, %eax
.Lhrdbf_5408:
	addq	$600, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5473:
	movl	%esi, %ebp
	andl	$511, %ebp
	jne	.Lhrdbf_5411
	movq	8(%rdi), %rcx
	movl	%edx, %esi
	movl	%eax, %r8d
	movq	%rdi, %rbx
	leaq	-512(%rcx), %rdx
	cmpq	%r8, %rdx
	jb	.Lhrdbf_5411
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
	jne	.Lhrdbf_5411
	orl	%ecx, %edi
	xorl	%ecx, %ecx
	movb	%dil, (%rdx)
	addq	(%rbx), %r8
	testl	%esi, %esi
	movzwl	(%r8), %edx
	sete	%cl
	movl	%edx, %edi
	cmpl	%edx, %ecx
	je	.Lhrdbf_5412
	cmpl	$1, %esi
	movl	$2, %ecx
	adcl	$0, %ecx
	cmpl	%edx, %ecx
	jne	.Lhrdbf_5411
.Lhrdbf_5412:
	movl	%esi, %edx
	movl	4(%r8), %r9d
	leaq	(%rbx,%rdx,4), %rdx
	movl	64(%rdx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_5414
	cmpl	%r9d, %ecx
	jne	.Lhrdbf_5411
	cmpl	%eax, 320(%rdx)
	jne	.Lhrdbf_5411
.Lhrdbf_5416:
	movl	8(%r8), %ecx
	cmpl	$-1, %ecx
	je	.Lhrdbf_5417
	cmpl	$1023, %ecx
	jbe	.Lhrdbf_5411
	testl	$511, %ecx
	jne	.Lhrdbf_5411
	movq	8(%rbx), %r14
	movl	%ecx, %r9d
	leaq	-512(%r14), %r10
	cmpq	%r9, %r10
	jb	.Lhrdbf_5411
.Lhrdbf_5417:
	movzwl	2(%r8), %r12d
	andl	$2, %edi
	movl	%eax, 64(%rdx)
	movl	%ecx, 320(%rdx)
	movq	%r12, %r15
	je	.Lhrdbf_5418
	movl	60(%rbx), %eax
	testl	%eax, %eax
	js	.Lhrdbf_5474
	cmpl	%esi, %eax
	jne	.Lhrdbf_5411
.Lhrdbf_5420:
	movq	24(%rbx), %rax
	leaq	48(%rsp), %rdx
	movq	%r8, %rdi
	movzwl	28(%rax), %ebp
	movl	%ebp, %esi
	call .Lhrdbf_entry_hrdbf_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbf_5411
	testl	%r12d, %r12d
	je	.Lhrdbf_5421
	movq	%r8, 16(%rsp)
	movl	%ebp, %ecx
	movl	%r12d, 24(%rsp)
	movw	%r15w, 30(%rsp)
	movl	%eax, %r15d
.Lhrdbf_5434:
	leaq	36(%rsp), %rax
	movl	%r15d, %edx
	pushq	%rax
	movq	24(%rsp), %rdi
	leaq	48(%rsp), %r9
	leaq	88(%rsp), %r8
	leaq	56(%rsp), %rsi
	call .Lhrdbf_entry_hrdbf_local_cxkey
	popq	%rdx
	testl	%eax, %eax
	jne	.Lhrdbf_5411
	movl	36(%rsp), %r12d
	testl	%r12d, %r12d
	je	.Lhrdbf_5423
	movq	16(%rbx), %rax
	movl	16(%rax), %eax
	cmpl	%r12d, %eax
	jb	.Lhrdbf_5423
	cmpl	%eax, 56(%rbx)
	jnb	.Lhrdbf_5423
	leal	-1(%r12), %r14d
	movl	$1, %esi
	movl	%r14d, %ecx
	movl	%r14d, %eax
	andl	$7, %ecx
	shrl	$3, %eax
	addq	40(%rbx), %rax
	sall	%cl, %esi
	movzbl	(%rax), %ecx
	testb	%sil, %cl
	jne	.Lhrdbf_5423
	orl	%esi, %ecx
	movl	%r12d, %edx
	movb	%cl, (%rax)
	movq	24(%rbx), %r13
	movq	16(%rbx), %rsi
	movq	%r13, %rdi
	movq	%rsi, (%rsp)
	call .Lhrdbf_entry_hrntx_filter_match
	cmpl	$1, %eax
	jne	.Lhrdbf_5423
	movq	(%rsp), %rsi
	leaq	336(%rsp), %rbp
	movq	%r13, %rdi
	movl	%r12d, %edx
	movq	%rbp, %rcx
	movzwl	32(%rsi), %eax
	movw	%ax, (%rsp)
	movzwl	34(%rsi), %eax
	movw	%ax, 12(%rsp)
	movzwl	30(%r13), %eax
	salq	$4, %rax
	movzwl	78(%rax,%rsi), %eax
	movw	%ax, 28(%rsp)
	call .Lhrdbf_entry_hrdbf_local_cxencode
	movzwl	28(%r13), %esi
	movq	%rsi, %rdi
	testq	%rsi, %rsi
	je	.Lhrdbf_5424
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_5425
.Lhrdbf_5475:
	addq	$1, %rcx
	cmpq	%rcx, %rsi
	je	.Lhrdbf_5424
.Lhrdbf_5425:
	movzbl	0(%rbp,%rcx), %eax
	cmpb	%al, 80(%rsp,%rcx)
	je	.Lhrdbf_5475
.Lhrdbf_5423:
	movl	$4, %eax
	jmp	.Lhrdbf_5408
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5414:
	cmpl	$-1, %r9d
	jne	.Lhrdbf_5411
	jmp	.Lhrdbf_5416
.Lhrdbf_5418:
	testl	%r12d, %r12d
	je	.Lhrdbf_5411
	movq	24(%rbx), %rax
	xorl	%edx, %edx
	movzwl	28(%rax), %edi
	movl	$500, %eax
	leal	8(%rdi), %r10d
	movq	%rdi, %rcx
	divl	%r10d
	cmpl	%r12d, %eax
	jb	.Lhrdbf_5411
	leal	1(%rsi), %eax
	movl	%r12d, 12(%rsp)
	movl	56(%rbx), %r10d
	movq	%r8, %r14
	movl	%eax, (%rsp)
.Lhrdbf_5437:
	leal	8(%rdi), %eax
	movl	(%rsp), %edx
	movq	%rbx, %rdi
	movl	%r10d, %r12d
	imull	%ebp, %eax
	leal	12(%rax), %r15d
	movl	%eax, %r13d
	addq	%r14, %r15
	movl	4(%r15,%rcx), %esi
	bswap	%esi
	call .Lhrdbf_entry_hrdbf_local_cxvisit
	testl	%eax, %eax
	jne	.Lhrdbf_5408
	movl	56(%rbx), %r10d
	cmpl	%r12d, %r10d
	je	.Lhrdbf_5411
	movq	24(%rbx), %rdx
	leal	-1(%r10), %ecx
	movq	16(%rdx), %rsi
	leaq	(%rsi,%rcx,8), %r9
	movzwl	28(%rdx), %ecx
	movl	4(%r9), %edi
	movl	(%r15,%rcx), %esi
	movq	%rcx, %r8
	bswap	%esi
	cmpl	%esi, (%r9)
	jne	.Lhrdbf_5411
	movq	(%rdx), %r9
	testq	%rcx, %rcx
	je	.Lhrdbf_5435
	movl	%r13d, %esi
	xorl	%edx, %edx
	addq	%r9, %rdi
	addq	%r14, %rsi
	jmp	.Lhrdbf_5436
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5476:
	addq	$1, %rdx
	cmpq	%rdx, %rcx
	je	.Lhrdbf_5435
.Lhrdbf_5436:
	movzbl	(%rdi,%rdx), %r11d
	cmpb	%r11b, 12(%rdx,%rsi)
	je	.Lhrdbf_5476
	jmp	.Lhrdbf_5411
.Lhrdbf_5474:
	movl	%esi, 60(%rbx)
	jmp	.Lhrdbf_5420
.Lhrdbf_5435:
	addl	$1, %ebp
	cmpl	%ebp, 12(%rsp)
	je	.Lhrdbf_5408
	movzwl	%r8w, %edi
	jmp	.Lhrdbf_5437
.Lhrdbf_5424:
	cmpq	$0, 48(%rbx)
	jne	.Lhrdbf_5477
	movzwl	12(%rsp), %eax
	movzwl	(%rsp), %r13d
	movzwl	28(%rsp), %ecx
	movq	24(%rbx), %rsi
	imull	%r14d, %eax
	addl	%r13d, %eax
	addl	%ecx, %eax
.Lhrdbf_5429:
	movl	56(%rbx), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_5478
.Lhrdbf_5430:
	movd	%eax, %xmm1
	movd	%r12d, %xmm0
	movq	16(%rsi), %rax
	movl	%ecx, %edi
	punpckldq	%xmm1, %xmm0
	addl	$1, %ecx
	addl	$1, %r15d
	movq	%xmm0, (%rax,%rdi,8)
	movl	%ecx, 56(%rbx)
	cmpl	%r15d, 24(%rsp)
	je	.Lhrdbf_5467
	movzwl	28(%rsi), %ecx
	jmp	.Lhrdbf_5434
.Lhrdbf_5477:
	movl	56(%rbx), %ecx
	movq	24(%rbx), %rsi
	movl	%edi, %eax
	imull	%ecx, %eax
	cmpw	$0, 28(%rsi)
	je	.Lhrdbf_5427
	xorl	%ecx, %ecx
.Lhrdbf_5428:
	movq	48(%rbx), %rsi
	movzbl	80(%rsp,%rcx), %edi
	leal	(%rax,%rcx), %edx
	addq	$1, %rcx
	movb	%dil, (%rsi,%rdx)
	movq	24(%rbx), %rsi
	movzwl	28(%rsi), %edx
	cmpl	%edx, %ecx
	jb	.Lhrdbf_5428
	jmp	.Lhrdbf_5429
.Lhrdbf_5478:
	movq	16(%rsi), %r8
	leal	-1(%rcx), %edi
	movzwl	28(%rsi), %r9d
	movq	(%rsi), %r13
	leaq	(%r8,%rdi,8), %rdi
	movl	(%rdi), %r8d
	movl	4(%rdi), %ebp
	testq	%r9, %r9
	je	.Lhrdbf_5431
	xorl	%edi, %edi
	addq	%r13, %rbp
	jmp	.Lhrdbf_5433
.Lhrdbf_5432:
	addq	$1, %rdi
	cmpq	%rdi, %r9
	je	.Lhrdbf_5431
.Lhrdbf_5433:
	movzbl	80(%rsp,%rdi), %edx
	cmpb	%dl, 0(%rbp,%rdi)
	je	.Lhrdbf_5432
	jb	.Lhrdbf_5430
	jmp	.Lhrdbf_5411
.Lhrdbf_5438:
	movq	16(%rsi), %r8
	leal	-1(%rcx), %edi
	movl	(%r8,%rdi,8), %r8d
.Lhrdbf_5431:
	cmpl	$0, 36(%rsi)
	jne	.Lhrdbf_5411
	cmpl	%r12d, %r8d
	jb	.Lhrdbf_5430
	jmp	.Lhrdbf_5411
.Lhrdbf_5467:
	movzwl	30(%rsp), %r15d
.Lhrdbf_5421:
	movl	64(%rsp), %edx
	movq	40(%rsp), %rax
	imulq	%r15, %rdx
	subq	$24, %rax
	subq	%rdx, %rax
	movzwl	50(%rsp), %edx
	cmpq	%rdx, %rax
	setne	%al
	movzbl	%al, %eax
	jmp	.Lhrdbf_5408
.Lhrdbf_5427:
	testl	%ecx, %ecx
	jne	.Lhrdbf_5438
	xorl	%eax, %eax
	jmp	.Lhrdbf_5430
	.size	hrdbf_local_cxvisit, .-hrdbf_local_cxvisit
	.p2align 4
	.type	hrcdx_build_tree, @function
hrcdx_build_tree:
.Lhrdbf_entry_hrcdx_build_tree:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	movq	%rdi, %r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$232, %rsp
	movq	%rsi, 40(%rsp)
	movq	%r9, (%rsp)
	testq	%rdi, %rdi
	je	.Lhrdbf_5482
	cmpb	$0, 40(%r8)
	je	.Lhrdbf_5482
	movzwl	28(%rcx), %r9d
	movq	%rcx, %rbp
	testw	%r9w, %r9w
	je	.Lhrdbf_5482
	cmpq	$0, (%rsp)
	je	.Lhrdbf_5482
	movl	16(%r8), %ebx
	movl	128(%rcx), %ecx
	movq	%rdx, %rdi
	movq	%rbx, %r15
	movq	%rbx, 8(%rsp)
	movq	%rbx, %r10
	salq	$4, %r15
	movq	%r15, %rax
	testl	%ecx, %ecx
	jne	.Lhrdbf_5630
.Lhrdbf_5483:
	cmpq	%rax, 288(%rsp)
	jb	.Lhrdbf_5482
	testl	%r10d, %r10d
	movl	$1, %edx
	movl	$1, %ecx
	movl	$1, %esi
	cmovne	%r10d, %edx
	jmp	.Lhrdbf_5484
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5486:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.Lhrdbf_5485
.Lhrdbf_5484:
	movl	%esi, %eax
	sall	%cl, %eax
	subl	$1, %eax
	cmpl	%edx, %eax
	jb	.Lhrdbf_5486
	movl	$16, %eax
	cmpl	%eax, %ecx
	cmovb	%eax, %ecx
.Lhrdbf_5485:
	movl	%r10d, 16(%rsp)
	movzwl	%r9w, %r14d
	movl	$1, %eax
	movl	%ecx, %r10d
	movl	$3, %r12d
.Lhrdbf_5491:
	movl	$1, %ecx
	jmp	.Lhrdbf_5487
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5489:
	addl	$1, %ecx
	cmpl	$32, %ecx
	je	.Lhrdbf_5488
.Lhrdbf_5487:
	movl	%eax, %edx
	sall	%cl, %edx
	subl	$1, %edx
	cmpl	%r14d, %edx
	jb	.Lhrdbf_5489
	movl	%ecx, %ebx
	leal	0(,%r12,4), %ecx
	subl	%ebx, %ecx
	addl	%ecx, %ecx
	cmpl	$32, %ecx
	setbe	%r11b
	cmpl	%r10d, %ecx
	setnb	%dl
	andb	%dl, %r11b
	movb	%r11b, 32(%rsp)
	je	.Lhrdbf_5488
	movl	$1, %edx
	movq	8(%rsp), %rsi
	salq	%cl, %rdx
	leaq	-1(%rdx), %r11
	cmpq	%rsi, %r11
	jnb	.Lhrdbf_5490
.Lhrdbf_5488:
	cmpl	$6, %r12d
	je	.Lhrdbf_5482
	addl	$1, %r12d
	jmp	.Lhrdbf_5491
.Lhrdbf_5490:
	movzwl	%r9w, %eax
	movl	%r12d, %esi
	movl	%ecx, %r11d
	movl	16(%rsp), %r10d
	leaq	(%rax,%rsi), %rcx
	movq	%rdx, 136(%rsp)
	xorl	%edx, %edx
	movq	%rax, 48(%rsp)
	movq	%rsi, 144(%rsp)
	leaq	8(%rax), %rsi
	movl	$500, %eax
	divq	%rsi
	movq	%rcx, 64(%rsp)
	movq	%rsi, 16(%rsp)
	cmpq	$500, %rsi
	seta	%dl
	cmpq	$1, %rax
	movq	%rax, 184(%rsp)
	sete	%al
	orb	%dl, %al
	jne	.Lhrdbf_5482
	cmpq	$488, %rcx
	jbe	.Lhrdbf_5631
	.p2align 4
	.p2align 3
.Lhrdbf_5482:
	xorl	%esi, %esi
.Lhrdbf_5479:
	addq	$232, %rsp
	movq	%rsi, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_5630:
	movzwl	%r9w, %eax
	imulq	%rbx, %rax
	addq	%r15, %rax
	jmp	.Lhrdbf_5483
.Lhrdbf_5631:
	movl	40(%rbp), %esi
	testl	%esi, %esi
	je	.Lhrdbf_5494
	movl	24(%rbp), %eax
	cmpl	%eax, %r10d
	jb	.Lhrdbf_5482
	testl	%eax, %eax
	je	.Lhrdbf_5494
	cmpq	$0, 16(%rbp)
	je	.Lhrdbf_5482
.Lhrdbf_5494:
	movq	(%rsp), %rax
	xorl	%ecx, %ecx
	movl	%ebx, 104(%rsp)
	movl	%r12d, 96(%rsp)
	movl	%esi, %r12d
	leaq	(%rax,%r15), %rdx
	movzwl	30(%rbp), %eax
	movl	%r14d, 176(%rsp)
	movq	%r8, %r14
	movq	%r13, 112(%rsp)
	movq	%rdx, %rbx
	movq	%rcx, %r13
	addq	$4, %rax
	movl	%r10d, 56(%rsp)
	salq	$4, %rax
	movw	%r9w, 80(%rsp)
	movq	$0, 24(%rsp)
	movq	%rax, 72(%rsp)
	movl	%r11d, 88(%rsp)
	movq	%rdi, 120(%rsp)
	jmp	.Lhrdbf_5493
.Lhrdbf_5633:
	movl	24(%rbp), %eax
	cmpq	%rax, %r13
	jnb	.Lhrdbf_5629
	movq	16(%rbp), %rax
	movl	(%rax,%r13,8), %r15d
	testl	%r15d, %r15d
	je	.Lhrdbf_5482
.Lhrdbf_5495:
	cmpl	%r15d, 56(%rsp)
	jb	.Lhrdbf_5482
	movl	%r15d, %edx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_filter_match
	cmpl	$-1, %eax
	je	.Lhrdbf_5482
	testl	%eax, %eax
	je	.Lhrdbf_5496
	movq	24(%rsp), %rax
	movq	(%rsp), %rsi
	movl	128(%rbp), %edx
	salq	$4, %rax
	addq	%rsi, %rax
	movl	%r15d, (%rax)
	testl	%edx, %edx
	jne	.Lhrdbf_5632
	movzwl	34(%r14), %ecx
	movq	72(%rsp), %rsi
	leal	-1(%r15), %edx
	imulq	%rcx, %rdx
	movzwl	14(%r14,%rsi), %esi
	movzwl	32(%r14), %ecx
	addq	%rsi, %rcx
	addq	%rcx, %rdx
	addq	(%r14), %rdx
	movq	%rdx, 8(%rax)
.Lhrdbf_5498:
	addq	$1, 24(%rsp)
.Lhrdbf_5496:
	movq	48(%rsp), %rax
	addq	$1, %r13
	addq	%rax, %rbx
.Lhrdbf_5493:
	testl	%r12d, %r12d
	jne	.Lhrdbf_5633
	movq	8(%rsp), %rax
	cmpq	%rax, %r13
	jnb	.Lhrdbf_5629
	leal	1(%r13), %r15d
	jmp	.Lhrdbf_5495
.Lhrdbf_5632:
	movq	%rbx, %rcx
	movl	%r15d, %edx
	movq	%r14, %rsi
	movq	%rbp, %rdi
	movq	%rax, 128(%rsp)
	call .Lhrdbf_entry_hrdbf_local_cxencode
	movq	128(%rsp), %rax
	movl	40(%rbp), %r12d
	movq	%rbx, 8(%rax)
	jmp	.Lhrdbf_5498
.Lhrdbf_5629:
	movq	24(%rsp), %rax
	movzwl	80(%rsp), %r9d
	movl	88(%rsp), %r11d
	movl	96(%rsp), %r12d
	shrq $1, %rax
	movl	104(%rsp), %ebx
	movq	112(%rsp), %r13
	movl	176(%rsp), %r14d
	movq	120(%rsp), %rdi
	je	.Lhrdbf_5634
	movq	%rdi, 56(%rsp)
	movq	%rax, %r15
	movq	%r13, 8(%rsp)
	movl	%ebx, %r13d
	movl	%r9d, %ebx
	movq	%rbp, 72(%rsp)
	movl	%r11d, %ebp
.Lhrdbf_5503:
	subq	$1, %r15
	movq	24(%rsp), %rdx
	movq	(%rsp), %rdi
	movl	%r14d, %ecx
	movq	%r15, %rsi
	call .Lhrdbf_entry_hrdbf_local_cxsort_sift
	testq	%r15, %r15
	jne	.Lhrdbf_5503
	movq	24(%rsp), %r10
	movq	(%rsp), %rsi
	movl	%ebx, %r9d
	movl	%r13d, %ebx
	movl	%r14d, %ecx
	movl	%ebp, %r13d
	movl	%r12d, %r14d
	movl	%ebx, %ebp
	movq	%r10, %rax
	movl	%r9d, %r12d
	movq	%r10, %rbx
	salq	$4, %rax
	leaq	(%rsi,%rax), %r8
	movq	%r8, %r15
.Lhrdbf_5506:
	movq	(%rsp), %rdi
	movdqu	-16(%r15), %xmm0
	subq	$1, %rbx
	xorl	%esi, %esi
	movl	%ecx, 80(%rsp)
	subq	$16, %r15
	movl	(%rdi), %edx
	movq	8(%rdi), %rax
	movups	%xmm0, (%rdi)
	movl	%edx, (%r15)
	movq	%rbx, %rdx
	movq	%rax, 8(%r15)
	call .Lhrdbf_entry_hrdbf_local_cxsort_sift
	cmpq	$1, %rbx
	movl	80(%rsp), %ecx
	jne	.Lhrdbf_5506
	movl	$488, %eax
	xorl	%edx, %edx
	movl	%ebp, %ebx
	movq	72(%rsp), %rbp
	divq	64(%rsp)
	movq	56(%rsp), %rdi
	movl	%r12d, %r9d
	movl	%r13d, %r11d
	movl	%r14d, %r12d
	movq	8(%rsp), %r13
	movl	%ecx, %r14d
	movq	%rax, 56(%rsp)
	movl	36(%rbp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_5541
.Lhrdbf_5508:
	movq	24(%rsp), %rax
	movq	(%rsp), %rsi
	xorl	%ecx, %ecx
	salq	$4, %rax
	movq	%rsi, %r8
	leaq	(%rax,%rsi), %r10
	jmp	.Lhrdbf_5513
.Lhrdbf_5510:
	movl	(%r8), %edx
	addq	%rsi, %rax
	addq	$1, %rcx
	movl	%edx, (%rax)
	movq	8(%r8), %rdx
	movq	%rdx, 8(%rax)
.Lhrdbf_5512:
	addq	$16, %r8
	cmpq	%r10, %r8
	je	.Lhrdbf_5635
.Lhrdbf_5513:
	movq	%rcx, %rax
	salq	$4, %rax
	testq	%rcx, %rcx
	je	.Lhrdbf_5510
	movq	8(%r8), %r15
	movq	-8(%rsi,%rax), %rbp
	movq	%rax, 8(%rsp)
	xorl	%edx, %edx
	jmp	.Lhrdbf_5511
.Lhrdbf_5636:
	movq	48(%rsp), %rax
	addq	$1, %rdx
	cmpq	%rax, %rdx
	jnb	.Lhrdbf_5512
.Lhrdbf_5511:
	movzbl	(%r15,%rdx), %eax
	cmpb	%al, 0(%rbp,%rdx)
	je	.Lhrdbf_5636
	movq	8(%rsp), %rax
	jmp	.Lhrdbf_5510
.Lhrdbf_5541:
	movq	24(%rsp), %rax
	movq	56(%rsp), %r15
	xorl	%edx, %edx
	movq	%rdi, %rsi
	leaq	-1(%rax,%r15), %rcx
	movq	%rcx, %rax
	divq	%r15
	movq	%rax, 128(%rsp)
	cmpq	%r15, %rcx
	jb	.Lhrdbf_5515
	cmpq	$1, %rax
	leaq	-1(%rax), %rsi
	sete	32(%rsp)
	salq	$9, %rax
	movq	%rsi, 72(%rsp)
	movq	%rax, %rsi
.Lhrdbf_5509:
	movl	136(%rsp), %eax
	movl	%ebx, %ecx
	xorl	%r10d, %r10d
	pxor	%xmm0, %xmm0
	movq	%r13, 208(%rsp)
	leal	512(%rdi), %ebp
	subl	$1, %eax
	movq	%rdi, 216(%rsp)
	movzbl	%ah, %edx
	movb	%al, 112(%rsp)
	movl	%edx, 120(%rsp)
	movl	%eax, %edx
	shrl	$24, %eax
	movl	%eax, 152(%rsp)
	movl	$1, %eax
	shrl	$16, %edx
	sall	%cl, %eax
	movb	%dl, 136(%rsp)
	movq	48(%rsp), %rdx
	subl	$1, %eax
	movb	%bl, 168(%rsp)
	movb	%al, 176(%rsp)
	leal	(%r9,%r12), %eax
	leaq	0(%r13,%rdi), %r9
	movw	%ax, 182(%rsp)
	movq	24(%rsp), %rax
	leaq	512(%r9), %rbx
	movb	%r11b, 160(%rsp)
	movq	%rbx, %r11
	movq	%rax, 104(%rsp)
	movl	$512, %eax
	subq	%rdx, %rax
	movb	%r12b, 181(%rsp)
	xorl	%r12d, %r12d
	movq	%rax, 192(%rsp)
	movq	144(%rsp), %rax
	movq	%rsi, 200(%rsp)
	movq	%rdx, %rsi
.Lhrdbf_5522:
	movq	72(%rsp), %rdi
	movq	104(%rsp), %rdx
	movq	%r9, %rcx
	cmpq	%rdi, %r12
	movq	%r11, %rdi
	cmovne	56(%rsp), %rdx
	subq	%r9, %rdi
	andl	$16, %edi
	je	.Lhrdbf_5517
	leaq	16(%r9), %rcx
	movups	%xmm0, (%r9)
	cmpq	%rcx, %r11
	je	.Lhrdbf_5619
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_5517:
	movups	%xmm0, (%rcx)
	addq	$32, %rcx
	movups	%xmm0, -16(%rcx)
	cmpq	%rcx, %r11
	jne	.Lhrdbf_5517
.Lhrdbf_5619:
	movl	%edx, %edi
	movw	%dx, 8(%rsp)
	shrw	$8, %di
	movb	%dl, 8(%rsp)
	movw	%di, 144(%rsp)
	testq	%r12, %r12
	jne	.Lhrdbf_5612
	cmpb	$0, 32(%rsp)
	je	.Lhrdbf_5637
	movb	$-1, 8(%rsp)
	movl	$3, %r8d
	movl	$-1, %edi
	movl	$-1, %r13d
	movb	$-1, 64(%rsp)
	movl	$-1, %r15d
	movb	$-1, 96(%rsp)
	movb	$-1, 88(%rsp)
	movb	$-1, 80(%rsp)
.Lhrdbf_5518:
	movzbl	144(%rsp), %ecx
	movb	%dil, 7(%r9)
	movzbl	80(%rsp), %edi
	movb	%r8b, (%r9)
	movb	%cl, 3(%r9)
	movzbl	8(%rsp), %ecx
	movb	%dil, 8(%r9)
	movzbl	88(%rsp), %edi
	movb	%cl, 5(%r9)
	movzbl	64(%rsp), %ecx
	movb	%dil, 9(%r9)
	movzbl	96(%rsp), %edi
	movb	%cl, 6(%r9)
	movzwl	182(%rsp), %ecx
	movb	%dil, 11(%r9)
	movl	$488, %edi
	imull	%edx, %ecx
	movb	$0, 1(%r9)
	movb	%dl, 2(%r9)
	movb	%r13b, 4(%r9)
	subl	%ecx, %edi
	movb	%r15b, 10(%r9)
	movb	%dil, 12(%r9)
	movl	%edi, %ecx
	movq	%r9, %rdi
	movb	%ch, 13(%rdi)
	movzbl	112(%rsp), %edi
	movb	%dil, 14(%r9)
	movzbl	120(%rsp), %edi
	movb	%dil, 15(%r9)
	movzbl	136(%rsp), %edi
	movb	%dil, 16(%r9)
	movzbl	152(%rsp), %edi
	movb	%dil, 17(%r9)
	movzbl	176(%rsp), %edi
	movb	%dil, 18(%r9)
	movb	%dil, 19(%r9)
	movzbl	160(%rsp), %edi
	movb	%dil, 20(%r9)
	movzbl	168(%rsp), %edi
	movb	%dil, 21(%r9)
	movb	%dil, 22(%r9)
	movzbl	181(%rsp), %edi
	movb	%dil, 23(%r9)
	testq	%rdx, %rdx
	je	.Lhrdbf_5527
	movq	(%rsp), %rdi
	movq	192(%rsp), %rcx
	movq	%r10, %r8
	leaq	(%r10,%rdx), %r15
	salq	$4, %r8
	salq	$4, %r15
	addq	%rdi, %r8
	leaq	(%rcx,%r9), %r13
	addq	%rdi, %r15
.Lhrdbf_5526:
	movq	%rsi, 8(%rsp)
	movl	(%r8), %edx
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_5524:
	leal	0(,%rdi,8), %ecx
	movq	%rdx, %rsi
	shrq	%cl, %rsi
	movb	%sil, 24(%r9,%rdi)
	addq	$1, %rdi
	cmpq	%rdi, %rax
	jne	.Lhrdbf_5524
	movq	8(%rsp), %rsi
	xorl	%edx, %edx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_5525:
	movq	8(%r8), %rcx
	movzbl	(%rcx,%rdx), %ecx
	movb	%cl, 0(%r13,%rdx)
	addq	$1, %rdx
	cmpl	%r14d, %edx
	jb	.Lhrdbf_5525
	addq	$16, %r8
	subq	%rsi, %r13
	addq	%rdi, %r9
	cmpq	%r8, %r15
	jne	.Lhrdbf_5526
.Lhrdbf_5527:
	movq	56(%rsp), %rdi
	subq	%rdi, 104(%rsp)
	addq	$1, %r12
	movq	%rbx, %r9
	addl	$512, %ebp
	addq	$512, %r11
	addq	%rdi, %r10
	movq	128(%rsp), %rdi
	cmpq	%rdi, %r12
	je	.Lhrdbf_5615
	addq	$512, %rbx
	jmp	.Lhrdbf_5522
.Lhrdbf_5612:
	leal	-1024(%rbp), %edi
	movl	%edi, %ecx
	movl	%edi, %r13d
	movzbl	%ch, %ecx
	movl	%ecx, 8(%rsp)
	movl	%edi, %ecx
	shrl	$24, %edi
	shrl	$16, %ecx
	movb	%cl, 64(%rsp)
.Lhrdbf_5520:
	movq	72(%rsp), %rcx
	cmpq	%rcx, %r12
	je	.Lhrdbf_5547
	movl	%ebp, %ecx
	movl	%ebp, %r15d
	movb	%bpl, 80(%rsp)
	movl	$2, %r8d
	movzbl	%ch, %ecx
	shrl	$16, %r15d
	movl	%ecx, 88(%rsp)
	movl	%ebp, %ecx
	shrl	$24, %ecx
	movl	%ecx, 96(%rsp)
	jmp	.Lhrdbf_5518
.Lhrdbf_5637:
	testq	%r12, %r12
	jne	.Lhrdbf_5612
	movb	$-1, 64(%rsp)
	movl	$-1, %edi
	movl	$-1, %r13d
	movb	$-1, 8(%rsp)
	jmp	.Lhrdbf_5520
.Lhrdbf_5639:
	movq	136(%rsp), %r13
.Lhrdbf_5515:
	movq	40(%rsp), %rax
	movl	%edi, 0(%r13,%rax)
	jmp	.Lhrdbf_5479
.Lhrdbf_5615:
	movq	200(%rsp), %rsi
	movq	216(%rsp), %rdi
	movq	208(%rsp), %r13
	addq	%rdi, %rsi
	cmpq	$1, 128(%rsp)
	je	.Lhrdbf_5515
	movq	24(%rsp), %rax
	xorl	%edx, %edx
	movq	24(%rsp), %r15
	pxor	%xmm0, %xmm0
	movq	184(%rsp), %r9
	movq	%r13, 136(%rsp)
	movd	.Lhrdbf_C8(%rip), %xmm1
	movq	%rdi, 120(%rsp)
	movq	%rsi, %rdi
	divq	%r9
	leaq	-1(%r9), %r12
	movq	%r12, %r13
	movq	56(%rsp), %r12
	movq	%rax, 144(%rsp)
.Lhrdbf_5540:
	movq	128(%rsp), %r10
	xorl	%edx, %edx
	leaq	(%r10,%r13), %rcx
	movq	%rcx, %rax
	divq	%r9
	movq	%rax, 24(%rsp)
	movq	%rax, 128(%rsp)
	cmpq	%r9, %rcx
	jb	.Lhrdbf_5536
	movq	136(%rsp), %rax
	movq	%r12, 32(%rsp)
	cmpq	$1, 128(%rsp)
	movq	%r13, 152(%rsp)
	leaq	(%rax,%rsi), %rbp
	movq	%r9, %rax
	sete	176(%rsp)
	xorl	%r11d, %r11d
	imulq	%r12, %rax
	leaq	512(%rbp), %r8
	xorl	%ecx, %ecx
	movq	%rsi, 160(%rsp)
	movq	%rdi, 168(%rsp)
	movq	%r8, %rbx
	movq	%rax, 112(%rsp)
	leal	512(%rsi), %eax
.Lhrdbf_5535:
	cmpq	%r10, %r9
	movq	%r10, %rsi
	movq	%rbx, %rdi
	movq	%rbp, %rdx
	cmovbe	%r9, %rsi
	subq	%rbp, %rdi
	andl	$16, %edi
	je	.Lhrdbf_5531
	leaq	16(%rbp), %rdx
	movups	%xmm0, 0(%rbp)
	cmpq	%rdx, %rbx
	je	.Lhrdbf_5618
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_5531:
	movups	%xmm0, (%rdx)
	addq	$32, %rdx
	movups	%xmm0, -16(%rdx)
	cmpq	%rdx, %rbx
	jne	.Lhrdbf_5531
.Lhrdbf_5618:
	movzbl	176(%rsp), %edi
	testq	%rcx, %rcx
	movd	%xmm1, %edx
	movb	$0, 1(%rbp)
	movb	%sil, 2(%rbp)
	movb	%dil, 0(%rbp)
	leal	-1024(%rax), %edi
	cmovne	%edi, %edx
	movq	24(%rsp), %rdi
	addq	$1, %rcx
	movb	$0, 3(%rbp)
	movl	%edx, 4(%rbp)
	movd	%xmm1, %edx
	cmpq	%rdi, %rcx
	jnb	.Lhrdbf_5533
	movl	%eax, %edx
.Lhrdbf_5533:
	movl	%edx, 8(%rbp)
	testq	%rsi, %rsi
	je	.Lhrdbf_5539
	movq	120(%rsp), %rdi
	movl	%r11d, %edx
	addl	%r11d, %esi
	movq	48(%rsp), %r13
	sall	$9, %edx
	sall	$9, %esi
	movq	%rcx, 56(%rsp)
	movq	%rbx, 64(%rsp)
	addl	%edi, %esi
	addl	%edi, %edx
	movq	32(%rsp), %rdi
	movl	%eax, 72(%rsp)
	addq	%rbp, %r13
	movq	%r11, 80(%rsp)
	movq	%r10, 88(%rsp)
	movq	%r9, 96(%rsp)
	movq	%r8, 104(%rsp)
	movl	%esi, 8(%rsp)
	xorl	%esi, %esi
	.p2align 4
	.p2align 3
.Lhrdbf_5538:
	cmpq	%rdi, %r15
	movq	%rdi, %rax
	movq	(%rsp), %rbx
	leaq	(%rsi,%rbp), %r9
	cmovbe	%r15, %rax
	salq	$4, %rax
	leaq	-16(%rbx,%rax), %r8
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_5537:
	movq	8(%r8), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, 12(%r9,%rax)
	addq	$1, %rax
	cmpl	%r14d, %eax
	jb	.Lhrdbf_5537
	movzbl	%dl, %eax
	movl	%edx, %r11d
	movzbl	%dh, %ebx
	movl	%edx, %r10d
	salq	$8, %rax
	shrl	$16, %r11d
	movl	(%r8), %ecx
	addq	%r12, %rdi
	orq	%rbx, %rax
	movzbl	%r11b, %r11d
	shrl	$24, %r10d
	addl	$512, %edx
	salq	$8, %rax
	movzbl	%r10b, %r10d
	movl	%ecx, %r8d
	movl	%ecx, %r9d
	shrl	$16, %r9d
	orq	%r11, %rax
	movzbl	%cl, %r11d
	movzbl	%ch, %ecx
	salq	$8, %rax
	movzbl	%r9b, %r9d
	shrl	$24, %r8d
	orq	%r10, %rax
	movzbl	%r8b, %r8d
	salq	$8, %rax
	orq	%r11, %rax
	salq	$8, %rax
	orq	%rcx, %rax
	salq	$8, %rax
	orq	%r9, %rax
	salq	$8, %rax
	orq	%r8, %rax
	movq	%rax, 12(%r13,%rsi)
	movq	16(%rsp), %rax
	addq	%rax, %rsi
	cmpl	%edx, 8(%rsp)
	jne	.Lhrdbf_5538
	movq	56(%rsp), %rcx
	movq	64(%rsp), %rbx
	movl	72(%rsp), %eax
	movq	80(%rsp), %r11
	movq	88(%rsp), %r10
	movq	96(%rsp), %r9
	movq	104(%rsp), %r8
.Lhrdbf_5539:
	movq	24(%rsp), %rsi
	movq	112(%rsp), %rdi
	subq	%r9, %r10
	movq	%r8, %rbp
	addq	%rdi, 32(%rsp)
	addq	%r9, %r11
	addl	$512, %eax
	addq	$512, %rbx
	cmpq	%rsi, %rcx
	jnb	.Lhrdbf_5624
	addq	$512, %r8
	jmp	.Lhrdbf_5535
.Lhrdbf_5624:
	movq	152(%rsp), %r13
	movq	160(%rsp), %rsi
	movq	168(%rsp), %rdi
.Lhrdbf_5536:
	movq	24(%rsp), %rax
	salq	$9, %rax
	addq	%rax, %rsi
	cmpq	%r12, 144(%rsp)
	jnb	.Lhrdbf_5638
	movq	%r15, %r12
.Lhrdbf_5529:
	cmpq	$1, 24(%rsp)
	movq	%rdi, 120(%rsp)
	jbe	.Lhrdbf_5639
	movq	%rsi, %rdi
	jmp	.Lhrdbf_5540
.Lhrdbf_5638:
	imulq	%r9, %r12
	jmp	.Lhrdbf_5529
.Lhrdbf_5635:
	movq	%rcx, 24(%rsp)
.Lhrdbf_5505:
	cmpq	$0, 24(%rsp)
	jne	.Lhrdbf_5541
.Lhrdbf_5514:
	movq	$0, 72(%rsp)
	movl	$512, %esi
	movq	$1, 128(%rsp)
	movq	$0, 24(%rsp)
	jmp	.Lhrdbf_5509
.Lhrdbf_5547:
	movb	$-1, 96(%rsp)
	movl	$2, %r8d
	movl	$-1, %r15d
	movb	$-1, 88(%rsp)
	movb	$-1, 80(%rsp)
	jmp	.Lhrdbf_5518
.Lhrdbf_5634:
	xorl	%edx, %edx
	movl	$488, %eax
	divq	64(%rsp)
	cmpl	$0, 36(%rbp)
	movq	%rax, 56(%rsp)
	je	.Lhrdbf_5505
	cmpq	$0, 24(%rsp)
	je	.Lhrdbf_5514
	jmp	.Lhrdbf_5508
	.size	hrcdx_build_tree, .-hrcdx_build_tree
	.p2align 4
	.type	hrdbf_app_cursor_replant, @function
hrdbf_app_cursor_replant:
.Lhrdbf_entry_hrdbf_app_cursor_replant:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$280, %rsp
	movl	hrdbf_wa_cur(%rip), %r13d
	imulq	$160912, %r13, %rdx
	movl	hrdbf_wa_tab+119216(%rdx), %r15d
	movl	$0, hrdbf_wa_tab+119240(%rdx)
	movq	%r15, %rax
	salq	$4, %rax
	subq	%r15, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rdx,%rax), %rax
	movl	34248(%rax), %r12d
	testl	%r12d, %r12d
	je	.Lhrdbf_5662
	movq	34240(%rax), %rsi
	movl	%r12d, %ecx
	xorl	%eax, %eax
	jmp	.Lhrdbf_5644
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5642:
	addq	$1, %rax
	cmpq	%rcx, %rax
	je	.Lhrdbf_5641
.Lhrdbf_5644:
	movl	(%rsi,%rax,8), %edx
	cmpq	%rbx, %rdx
	jne	.Lhrdbf_5642
	imulq	$160912, %r13, %r13
	movq	%rax, hrdbf_wa_tab+119224(%r13)
.Lhrdbf_5640:
	addq	$280, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_5662:
	xorl	%ecx, %ecx
	.p2align 4
	.p2align 3
.Lhrdbf_5641:
	movq	%r15, %rax
	imulq	$160912, %r13, %rdx
	salq	$4, %rax
	subq	%r15, %rax
	salq	$7, %rax
	movq	%rcx, hrdbf_wa_tab+119224(%rdx)
	leaq	hrdbf_wa_tab(%rdx,%rax), %rax
	movl	34268(%rax), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_5679
.Lhrdbf_5645:
	testq	%rbx, %rbx
	je	.Lhrdbf_5640
	imulq	$160912, %r13, %rax
	movl	hrdbf_wa_tab+16(%rax), %edx
	leaq	hrdbf_wa_tab(%rax), %rsi
	cmpq	%rbx, %rdx
	jb	.Lhrdbf_5640
	movq	%r15, %rdx
	leaq	16(%rsp), %rbp
	salq	$4, %rdx
	movq	%rbp, %rcx
	subq	%r15, %rdx
	salq	$7, %rdx
	movl	hrdbf_wa_tab+36140(%rax,%rdx), %r14d
	leaq	hrdbf_wa_tab+34224(%rax,%rdx), %rdi
	movl	%ebx, %edx
	testl	%r14d, %r14d
	je	.Lhrdbf_5646
	call .Lhrdbf_entry_hrdbf_local_cxencode
.Lhrdbf_5649:
	xorl	%r9d, %r9d
	testl	%r12d, %r12d
	je	.Lhrdbf_5648
	movq	%r15, %rax
	imulq	$160912, %r13, %rdx
	movq	%r13, 8(%rsp)
	xorl	%r9d, %r9d
	salq	$4, %rax
	subq	%r15, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rax,%rdx), %r11
	movq	34224(%r11), %rax
	movzwl	34252(%r11), %edi
	movq	34240(%r11), %r15
	movq	%rax, %r13
	.p2align 4
	.p2align 3
.Lhrdbf_5661:
	movl	%r12d, %r8d
	subl	%r9d, %r8d
	shrl $1, %r8d
	leal	(%r8,%r9), %eax
	leaq	(%r15,%rax,8), %r10
	movq	%rax, %r8
	movl	4(%r10), %edx
	testq	%rdi, %rdi
	je	.Lhrdbf_5650
	xorl	%eax, %eax
	leaq	0(%r13,%rdx), %rsi
	jmp	.Lhrdbf_5658
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5651:
	addq	$1, %rax
	cmpq	%rax, %rdi
	je	.Lhrdbf_5650
.Lhrdbf_5658:
	movzbl	(%rsi,%rax), %ecx
	movzbl	0(%rbp,%rax), %edx
	cmpb	%dl, %cl
	je	.Lhrdbf_5651
	movl	34428(%r11), %eax
	jnb	.Lhrdbf_5676
	testl	%eax, %eax
	jne	.Lhrdbf_5666
	.p2align 4
	.p2align 3
.Lhrdbf_5655:
	leal	1(%r8), %r9d
.Lhrdbf_5654:
	cmpl	%r12d, %r9d
	jb	.Lhrdbf_5661
	movq	8(%rsp), %r13
.Lhrdbf_5648:
	imulq	$160912, %r13, %rax
	movq	%r9, hrdbf_wa_tab+119224(%rax)
	movl	$1, hrdbf_wa_tab+119240(%rax)
	jmp	.Lhrdbf_5640
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5679:
	movl	34260(%rax), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_5645
	movl	34264(%rax), %eax
	testl	%eax, %eax
	je	.Lhrdbf_5640
	jmp	.Lhrdbf_5645
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5650:
	movl	(%r10), %eax
	testl	%r14d, %r14d
	je	.Lhrdbf_5659
	movl	34428(%r11), %edx
	cmpq	%rbx, %rax
	jb	.Lhrdbf_5660
	testl	%edx, %edx
	jne	.Lhrdbf_5655
	.p2align 4
	.p2align 3
.Lhrdbf_5666:
	movl	%r8d, %r12d
	jmp	.Lhrdbf_5654
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5676:
	testl	%eax, %eax
	jne	.Lhrdbf_5655
	movl	%r8d, %r12d
	jmp	.Lhrdbf_5654
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5659:
	cmpq	%rbx, %rax
	jnb	.Lhrdbf_5666
	jmp	.Lhrdbf_5655
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5660:
	testl	%edx, %edx
	jne	.Lhrdbf_5666
	jmp	.Lhrdbf_5655
.Lhrdbf_5646:
	call .Lhrdbf_entry_hrdbf_local_nxrecord_key
	testl	%eax, %eax
	jne	.Lhrdbf_5649
	jmp	.Lhrdbf_5640
	.size	hrdbf_app_cursor_replant, .-hrdbf_app_cursor_replant
	.p2align 4
	.globl	hrntx_key_uses
	.type	hrntx_key_uses, @function
hrntx_key_uses:
.Lhrdbf_entry_hrntx_key_uses:
	cmpl	$8, 128(%rdi)
	jne	.Lhrdbf_5681
	movl	148(%rdi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_5687
	leaq	(%rax,%rax,2), %rax
	leaq	(%rdi,%rax,2), %rdx
	jmp	.Lhrdbf_5684
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5689:
	addq	$6, %rdi
	cmpq	%rdx, %rdi
	je	.Lhrdbf_5688
.Lhrdbf_5684:
	movzwl	152(%rdi), %eax
	cmpl	%eax, %esi
	jne	.Lhrdbf_5689
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5681:
	movzwl	30(%rdi), %eax
	cmpl	%esi, %eax
	sete	%al
	movzbl	%al, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5688:
	xorl	%eax, %eax
	ret
.Lhrdbf_5687:
	ret
	.size	hrntx_key_uses, .-hrntx_key_uses
	.p2align 4
	.globl	hrntx_close
	.type	hrntx_close, @function
hrntx_close:
.Lhrdbf_entry_hrntx_close:
	xorl	%eax, %eax
	movq	$0, (%rdi)
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movw	%ax, 32(%rdi)
	movq	$0, 200(%rdi)
	movl	$0, 128(%rdi)
	movl	$0, 44(%rdi)
	movq	$0, 36(%rdi)
	movq	$0, 48(%rdi)
	movq	$0, 56(%rdi)
	movq	$0, 144(%rdi)
	movq	$0, 136(%rdi)
	ret
	.size	hrntx_close, .-hrntx_close
	.p2align 4
	.globl	hrntx_open
	.type	hrntx_open, @function
hrntx_open:
.Lhrdbf_entry_hrntx_open:
	xorl	%r10d, %r10d
	leaq	-2048(%rdx), %rax
	movq	$0, (%rdi)
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movw	%r10w, 32(%rdi)
	movq	$0, 200(%rdi)
	movl	$0, 128(%rdi)
	movl	$0, 44(%rdi)
	movq	$0, 36(%rdi)
	movq	$0, 48(%rdi)
	movq	$0, 56(%rdi)
	movq	$0, 144(%rdi)
	movq	$0, 136(%rdi)
	cmpq	$67106816, %rax
	ja	.Lhrdbf_5795
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%rsi, %r12
	pushq	%rbp
	pushq	%rbx
	subq	$344, %rsp
	testq	%rsi, %rsi
	je	.Lhrdbf_5695
	movq	%rdx, %r13
	testl	$1023, %edx
	jne	.Lhrdbf_5695
	movq	%rcx, %rbp
	testq	%rcx, %rcx
	je	.Lhrdbf_5695
	cmpb	$0, 40(%rcx)
	je	.Lhrdbf_5695
	movzwl	(%rsi), %eax
	subl	$6, %eax
	cmpw	$1, %ax
	ja	.Lhrdbf_5697
	movzwl	278(%rsi), %eax
	cmpw	$1, %ax
	ja	.Lhrdbf_5697
	cmpw	$1, 280(%rsi)
	ja	.Lhrdbf_5697
	movl	%eax, 36(%rdi)
	cmpw	$7, (%rsi)
	movq	%rdi, %rbx
	leaq	282(%rsi), %rax
	leaq	538(%rsi), %rdx
	jne	.Lhrdbf_5704
	xorl	%r14d, %r14d
	jmp	.Lhrdbf_5698
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5700:
	addq	$1, %r14
	cmpq	$256, %r14
	je	.Lhrdbf_5697
.Lhrdbf_5698:
	cmpb	$0, 282(%r12,%r14)
	jne	.Lhrdbf_5700
	movq	%r8, 16(%rsp)
	movq	%r9, 8(%rsp)
	testq	%r14, %r14
	je	.Lhrdbf_5697
	leaq	282(%r12), %rdx
	movq	%r14, %rcx
	movq	%rbp, %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrntx_filter_compile
	testl	%eax, %eax
	je	.Lhrdbf_5697
	cmpq	$255, %r14
	movq	8(%rsp), %r9
	movq	16(%rsp), %r8
	leaq	283(%r14), %rax
	jne	.Lhrdbf_5701
	jmp	.Lhrdbf_5703
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5798:
	addq	$1, %rax
	cmpq	$538, %rax
	je	.Lhrdbf_5703
.Lhrdbf_5701:
	cmpb	$0, (%r12,%rax)
	je	.Lhrdbf_5798
	.p2align 4
	.p2align 3
.Lhrdbf_5697:
	movl	$2, %eax
	jmp	.Lhrdbf_5691
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5695:
	movl	$1, %eax
.Lhrdbf_5691:
	addq	$344, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5795:
	movl	$1, %eax
	ret
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5799:
	addq	$1, %rax
	cmpq	%rdx, %rax
	je	.Lhrdbf_5703
.Lhrdbf_5704:
	cmpb	$0, (%rax)
	je	.Lhrdbf_5799
	jmp	.Lhrdbf_5697
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5703:
	leaq	550(%r12), %rax
	leaq	1024(%r12), %rdx
	jmp	.Lhrdbf_5702
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5801:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_5800
.Lhrdbf_5702:
	cmpb	$0, (%rax)
	je	.Lhrdbf_5801
	jmp	.Lhrdbf_5697
.Lhrdbf_5800:
	movzwl	14(%r12), %r14d
	leal	-1(%r14), %eax
	cmpw	$254, %ax
	ja	.Lhrdbf_5695
	movzwl	%r14w, %r10d
	movzwl	12(%r12), %edx
	leal	8(%r10), %eax
	cmpl	%eax, %edx
	jne	.Lhrdbf_5695
	movzwl	18(%r12), %r15d
	leal	-1(%r15), %eax
	cmpw	$509, %ax
	ja	.Lhrdbf_5695
	movl	%r15d, %eax
	shrw $1, %ax
	cmpw	%ax, 20(%r12)
	jne	.Lhrdbf_5695
	leal	1(%r15), %eax
	cltq
	imulq	%rdx, %rax
	leal	4(%r15,%r15), %edx
	movslq	%edx, %rdx
	addq	%rdx, %rax
	cmpq	$1024, %rax
	ja	.Lhrdbf_5695
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_5705
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5706:
	addq	$1, %rcx
	cmpq	$256, %rcx
	je	.Lhrdbf_5697
.Lhrdbf_5705:
	cmpb	$0, 22(%r12,%rcx)
	jne	.Lhrdbf_5706
	movq	%r8, 24(%rsp)
	movq	%r9, 16(%rsp)
	movl	%r10d, 8(%rsp)
	testq	%rcx, %rcx
	je	.Lhrdbf_5697
	leaq	22(%r12), %rdx
	movq	%rbp, %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_local_nxshape
	testl	%eax, %eax
	je	.Lhrdbf_5697
	cmpw	28(%rbx), %r14w
	jne	.Lhrdbf_5697
	xorl	%eax, %eax
	cmpl	$7, 128(%rbx)
	movzwl	30(%rbx), %ecx
	movzwl	16(%r12), %edx
	movl	8(%rsp), %r10d
	movq	16(%rsp), %r9
	movq	24(%rsp), %r8
	jne	.Lhrdbf_5707
	movzwl	%cx, %eax
	salq	$4, %rax
	movzbl	77(%rax,%rbp), %eax
.Lhrdbf_5707:
	cmpl	%eax, %edx
	jne	.Lhrdbf_5697
	movl	16(%rbp), %eax
	cmpq	%rax, %r9
	jb	.Lhrdbf_5739
	testq	%r8, %r8
	jne	.Lhrdbf_5746
	testl	%eax, %eax
	jne	.Lhrdbf_5739
.Lhrdbf_5746:
	movq	%r13, %rdx
	addq	$7, %rax
	shrq	$10, %rdx
	shrq	$3, %rax
	addq	$7, %rdx
	shrq	$3, %rdx
	cmpq	$0, 400(%rsp)
	je	.Lhrdbf_5739
	addq	%rdx, %rax
	cmpq	%rax, 408(%rsp)
	jb	.Lhrdbf_5739
	xorl	%esi, %esi
.Lhrdbf_5709:
	movq	400(%rsp), %rdi
	movb	$0, (%rdi,%rsi)
	addq	$1, %rsi
	cmpq	%rsi, %rax
	jne	.Lhrdbf_5709
	movl	%ecx, %eax
	movq	%r8, 16(%rbx)
	sall	$16, %eax
	movq	%r12, (%rbx)
	orl	%r10d, %eax
	movq	%r13, 8(%rbx)
	movl	%eax, 28(%rbx)
	movq	%rdx, %rax
	movl	4(%r12), %esi
	xorl	%edx, %edx
	addq	%rdi, %rax
	movq	%rdi, 48(%rsp)
	leaq	32(%rsp), %rdi
	movq	%rax, 56(%rsp)
	leal	8(%r14), %eax
	sall	$16, %eax
	movq	%r8, 8(%rsp)
	orl	%r15d, %eax
	movq	%rbx, 32(%rsp)
	movl	%eax, 64(%rsp)
	xorl	%eax, %eax
	movq	%rbp, 40(%rsp)
	movl	%eax, 68(%rsp)
	movq	$-1, 72(%rsp)
	call .Lhrdbf_entry_hrdbf_local_nxvisit
	movl	68(%rsp), %r15d
	cmpl	$0, 76(%rsp)
	movq	8(%rsp), %r8
	movl	%r15d, 24(%rbx)
	js	.Lhrdbf_5802
	setne	%r12b
.Lhrdbf_5711:
	movzbl	%r12b, %edx
	movl	%edx, 204(%rbx)
	testl	%eax, %eax
	je	.Lhrdbf_5803
.Lhrdbf_5719:
	movq	%rbx, %rdi
	movl	%eax, 8(%rsp)
	call .Lhrdbf_entry_hrntx_close
	movl	8(%rsp), %eax
	jmp	.Lhrdbf_5691
.Lhrdbf_5739:
	movl	$3, %eax
	jmp	.Lhrdbf_5691
.Lhrdbf_5802:
	cmpw	$0, 280(%r12)
	setne	%r12b
	jmp	.Lhrdbf_5711
.Lhrdbf_5803:
	cmpl	$0, 44(%rbx)
	jne	.Lhrdbf_5713
	cmpl	$0, 36(%rbx)
	jne	.Lhrdbf_5713
	xorl	%eax, %eax
	cmpl	%r15d, 16(%rbp)
	setne	%al
	sall	$2, %eax
.Lhrdbf_5713:
	movb	%r12b, 8(%rsp)
	movl	$1, %r13d
	movq	%rbp, %r12
	movq	%r8, %rbp
.Lhrdbf_5731:
	testl	%eax, %eax
	jne	.Lhrdbf_5714
.Lhrdbf_5717:
	cmpl	$0, 44(%rbx)
	jne	.Lhrdbf_5732
	movl	36(%rbx), %eax
	testl	%eax, %eax
	je	.Lhrdbf_5691
.Lhrdbf_5732:
	movl	16(%r12), %eax
	cmpq	%r13, %rax
	jb	.Lhrdbf_5804
	movl	%r13d, %edx
	movq	%r12, %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrntx_filter_match
	cmpl	$-1, %eax
	je	.Lhrdbf_5714
	testl	%eax, %eax
	je	.Lhrdbf_5715
	movq	56(%rsp), %rdx
	leaq	-1(%r13), %rax
	leal	-1(%r13), %ecx
	shrq	$3, %rax
	andl	$7, %ecx
	movzbl	(%rdx,%rax), %r9d
	shrl	%cl, %r9d
	andl	$1, %r9d
	jne	.Lhrdbf_5715
	cmpl	$0, 36(%rbx)
	movl	%r13d, %edx
	jne	.Lhrdbf_5805
.Lhrdbf_5714:
	movl	$4, %eax
	jmp	.Lhrdbf_5719
.Lhrdbf_5715:
	addq	$1, %r13
	jmp	.Lhrdbf_5717
.Lhrdbf_5805:
	leaq	80(%rsp), %r14
	movq	%rbx, %rdi
	movq	%r12, %rsi
	movl	%r9d, 16(%rsp)
	movq	%r14, %rcx
	call .Lhrdbf_entry_hrdbf_local_nxrecord_key
	movl	16(%rsp), %r9d
	testl	%eax, %eax
	movl	%eax, %edi
	je	.Lhrdbf_5714
	movl	%r15d, %esi
	xorl	%eax, %eax
.Lhrdbf_5787:
	cmpl	%esi, %eax
	jnb	.Lhrdbf_5806
	movl	%esi, %edx
	movzwl	28(%rbx), %r11d
	movq	(%rbx), %r8
	subl	%eax, %edx
	shrl $1, %edx
	addl	%eax, %edx
	movl	%edx, %ecx
	movl	4(%rbp,%rcx,8), %r10d
	testq	%r11, %r11
	je	.Lhrdbf_5742
	xorl	%ecx, %ecx
	addq	%r8, %r10
	jmp	.Lhrdbf_5722
.Lhrdbf_5721:
	addq	$1, %rcx
	cmpq	%r11, %rcx
	jnb	.Lhrdbf_5742
.Lhrdbf_5722:
	movzbl	(%r14,%rcx), %r8d
	cmpb	%r8b, (%r10,%rcx)
	je	.Lhrdbf_5721
	movl	$-1, %ecx
	cmovnb	%edi, %ecx
.Lhrdbf_5720:
	cmpb	$0, 8(%rsp)
	je	.Lhrdbf_5723
	subl	$1, %ecx
	je	.Lhrdbf_5724
.Lhrdbf_5744:
	movl	%edx, %esi
	jmp	.Lhrdbf_5787
.Lhrdbf_5723:
	addl	$1, %ecx
	jne	.Lhrdbf_5744
.Lhrdbf_5724:
	leal	1(%rdx), %eax
	jmp	.Lhrdbf_5787
.Lhrdbf_5742:
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_5720
.Lhrdbf_5806:
	cmpl	%eax, %r15d
	je	.Lhrdbf_5714
	movl	4(%rbp,%rax,8), %edx
	movzwl	28(%rbx), %ecx
	xorl	%eax, %eax
	addq	(%rbx), %rdx
	jmp	.Lhrdbf_5728
.Lhrdbf_5730:
	movzbl	(%r14,%rax), %edi
	cmpb	%dil, (%rdx,%rax)
	jne	.Lhrdbf_5745
	addq	$1, %rax
.Lhrdbf_5728:
	cmpq	%rcx, %rax
	jb	.Lhrdbf_5730
	jmp	.Lhrdbf_5729
.Lhrdbf_5804:
	xorl	%eax, %eax
	jmp	.Lhrdbf_5691
.Lhrdbf_5745:
	movl	$4, %r9d
.Lhrdbf_5729:
	addq	$1, %r13
	movl	%r9d, %eax
	jmp	.Lhrdbf_5731
	.size	hrntx_open, .-hrntx_open
	.p2align 4
	.globl	hrntx_seek
	.type	hrntx_seek, @function
hrntx_seek:
.Lhrdbf_entry_hrntx_seek:
	pushq	%r14
	movq	%rdi, %r10
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movl	%r8d, %ebp
	pushq	%rbx
	movzwl	28(%rdi), %eax
	movl	%ecx, %ebx
	movl	24(%rdi), %r11d
	movl	$0, (%r9)
	cmpq	%rdx, %rax
	cmovbe	%rax, %rdx
	movl	204(%rdi), %eax
	testl	%eax, %eax
	jle	.Lhrdbf_5904
	testl	%r11d, %r11d
	je	.Lhrdbf_5811
	movq	(%rdi), %r13
	movq	16(%rdi), %r12
	xorl	%r8d, %r8d
	.p2align 4
	.p2align 3
.Lhrdbf_5816:
	movl	%r11d, %edi
	subl	%r8d, %edi
	shrl $1, %edi
	leal	(%rdi,%r8), %eax
	movl	4(%r12,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.Lhrdbf_5846
	xorl	%eax, %eax
	addq	%r13, %rcx
	jmp	.Lhrdbf_5815
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5813:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_5846
.Lhrdbf_5815:
	movzbl	(%rsi,%rax), %r14d
	cmpb	%r14b, (%rcx,%rax)
	je	.Lhrdbf_5813
	jb	.Lhrdbf_5846
	leal	1(%rdi), %r8d
.Lhrdbf_5812:
	cmpl	%r11d, %r8d
	jb	.Lhrdbf_5816
	movl	24(%r10), %ecx
	cmpl	%ecx, %r8d
	jnb	.Lhrdbf_5836
	movl	%r8d, %eax
	leaq	(%r12,%rax,8), %rax
.Lhrdbf_5819:
	movl	4(%rax), %edi
	testq	%rdx, %rdx
	je	.Lhrdbf_5821
	xorl	%eax, %eax
	addq	%r13, %rdi
	jmp	.Lhrdbf_5822
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5905:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_5821
.Lhrdbf_5822:
	movzbl	(%rsi,%rax), %r11d
	cmpb	%r11b, (%rdi,%rax)
	je	.Lhrdbf_5905
.Lhrdbf_5836:
	testl	%ebx, %ebx
	je	.Lhrdbf_5807
	testl	%ebp, %ebp
	jne	.Lhrdbf_5906
	movl	%r8d, %ecx
.Lhrdbf_5807:
	popq	%rbx
	movl	%ecx, %eax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5846:
	movl	%edi, %r11d
	jmp	.Lhrdbf_5812
.Lhrdbf_5904:
	testl	%r11d, %r11d
	je	.Lhrdbf_5907
	movq	(%rdi), %r13
	movq	16(%rdi), %r12
	xorl	%r8d, %r8d
	.p2align 4
	.p2align 3
.Lhrdbf_5833:
	movl	%r11d, %edi
	subl	%r8d, %edi
	shrl $1, %edi
	leal	(%rdi,%r8), %eax
	movl	4(%r12,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.Lhrdbf_5850
	xorl	%eax, %eax
	addq	%r13, %rcx
	jmp	.Lhrdbf_5832
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5830:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_5850
.Lhrdbf_5832:
	movzbl	(%rsi,%rax), %r14d
	cmpb	%r14b, (%rcx,%rax)
	je	.Lhrdbf_5830
	jnb	.Lhrdbf_5850
	leal	1(%rdi), %r8d
.Lhrdbf_5829:
	cmpl	%r11d, %r8d
	jb	.Lhrdbf_5833
	movl	24(%r10), %ecx
	cmpl	%ecx, %r8d
	jnb	.Lhrdbf_5836
	movl	%r8d, %eax
	leaq	(%r12,%rax,8), %rax
.Lhrdbf_5835:
	movl	4(%rax), %edi
	testq	%rdx, %rdx
	je	.Lhrdbf_5837
	xorl	%eax, %eax
	addq	%r13, %rdi
	jmp	.Lhrdbf_5838
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5908:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_5837
.Lhrdbf_5838:
	movzbl	(%rsi,%rax), %r11d
	cmpb	%r11b, (%rdi,%rax)
	je	.Lhrdbf_5908
	jmp	.Lhrdbf_5836
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5850:
	movl	%edi, %r11d
	jmp	.Lhrdbf_5829
.Lhrdbf_5906:
	subl	$1, %r8d
	popq	%rbx
	popq	%rbp
	cmovc	%ecx, %r8d
	popq	%r12
	popq	%r13
	popq	%r14
	movl	%r8d, %ecx
	movl	%ecx, %eax
	ret
.Lhrdbf_5821:
	movl	$1, (%r9)
	movl	%r8d, %ecx
	testl	%ebp, %ebp
	je	.Lhrdbf_5807
	movl	24(%r10), %r9d
	.p2align 4
	.p2align 3
.Lhrdbf_5898:
	cmpl	%r9d, %r8d
	jnb	.Lhrdbf_5839
	movl	%r9d, %edi
	subl	%r8d, %edi
	shrl $1, %edi
	leal	(%rdi,%r8), %eax
	movl	4(%r12,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.Lhrdbf_5824
	xorl	%eax, %eax
	addq	%r13, %rcx
	jmp	.Lhrdbf_5827
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5825:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_5824
.Lhrdbf_5827:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, (%rcx,%rax)
	je	.Lhrdbf_5825
	jnb	.Lhrdbf_5824
	movl	%edi, %r9d
	jmp	.Lhrdbf_5898
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5824:
	leal	1(%rdi), %r8d
	jmp	.Lhrdbf_5898
.Lhrdbf_5839:
	leal	-1(%r8), %ecx
	popq	%rbx
	popq	%rbp
	movl	%ecx, %eax
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbf_5837:
	movl	$1, (%r9)
	movl	%r8d, %ecx
	testl	%ebp, %ebp
	je	.Lhrdbf_5807
	movl	24(%r10), %r9d
.Lhrdbf_5899:
	cmpl	%r9d, %r8d
	jnb	.Lhrdbf_5839
	movl	%r9d, %edi
	subl	%r8d, %edi
	shrl $1, %edi
	leal	(%rdi,%r8), %eax
	movl	4(%r12,%rax,8), %ecx
	movq	%rax, %rdi
	testq	%rdx, %rdx
	je	.Lhrdbf_5840
	xorl	%eax, %eax
	addq	%r13, %rcx
	jmp	.Lhrdbf_5843
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5841:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_5840
.Lhrdbf_5843:
	movzbl	(%rsi,%rax), %ebx
	cmpb	%bl, (%rcx,%rax)
	je	.Lhrdbf_5841
	jb	.Lhrdbf_5840
	movl	%edi, %r9d
	jmp	.Lhrdbf_5899
.Lhrdbf_5840:
	leal	1(%rdi), %r8d
	jmp	.Lhrdbf_5899
.Lhrdbf_5811:
	movl	24(%rdi), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_5807
	movq	16(%rdi), %r12
	movq	(%rdi), %r13
	xorl	%r8d, %r8d
	movq	%r12, %rax
	jmp	.Lhrdbf_5819
.Lhrdbf_5907:
	movl	24(%rdi), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_5807
	movq	16(%rdi), %r12
	movq	(%rdi), %r13
	xorl	%r8d, %r8d
	movq	%r12, %rax
	jmp	.Lhrdbf_5835
	.size	hrntx_seek, .-hrntx_seek
	.p2align 4
	.globl	hrntx_build
	.type	hrntx_build, @function
hrntx_build:
.Lhrdbf_entry_hrntx_build:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$136, %rsp
	movzwl	28(%rdx), %r15d
	movzwl	30(%rdx), %r10d
	movq	$1, 112(%rsp)
	movl	16(%rcx), %eax
	testq	%rdi, %rdi
	je	.Lhrdbf_5912
	movq	%rsi, %r13
	testq	%rsi, %rsi
	je	.Lhrdbf_5912
	cmpb	$0, 40(%rcx)
	movq	%rcx, %rbx
	je	.Lhrdbf_5912
	testw	%r15w, %r15w
	je	.Lhrdbf_5912
	movq	%r8, %r14
	testq	%r8, %r8
	je	.Lhrdbf_5912
	movl	%eax, %r11d
	movq	%r11, %rax
	salq	$4, %rax
	cmpq	%rax, %r9
	jb	.Lhrdbf_5912
	movl	128(%rdx), %eax
	movq	%rdi, %r12
	movq	%rdx, %rbp
	movl	%eax, 36(%rsp)
	cmpl	$8, %eax
	je	.Lhrdbf_5950
	movzwl	%r10w, %eax
	salq	$4, %rax
	movzbl	75(%rax,%rcx), %eax
	cmpb	$64, %al
	je	.Lhrdbf_5951
	cmpb	$84, %al
	je	.Lhrdbf_5951
	cmpb	$78, %al
	jne	.Lhrdbf_5952
	movl	$1, 60(%rsp)
	movl	$0, 56(%rsp)
	jmp	.Lhrdbf_5914
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5950:
	movl	$0, 60(%rsp)
	movl	$0, 56(%rsp)
.Lhrdbf_5914:
	testq	%r11, %r11
	je	.Lhrdbf_5915
	cmpq	$0, 192(%rsp)
	je	.Lhrdbf_5912
.Lhrdbf_5915:
	movzwl	18(%r13), %esi
	movzwl	%r15w, %edi
	movl	%r10d, 8(%rsp)
	leal	8(%rdi), %edx
	movl	%edi, 64(%rsp)
	leal	1(%rsi), %eax
	movslq	%edx, %rdx
	movl	%esi, 68(%rsp)
	cltq
	imulq	%rdx, %rax
	leal	4(%rsi,%rsi), %edx
	movslq	%edx, %rdx
	addq	%rdx, %rax
	cmpq	$1024, %rax
	ja	.Lhrdbf_5912
	movq	$1, 120(%rsp)
	cmpl	$1, %esi
	ja	.Lhrdbf_6009
	.p2align 4
	.p2align 3
.Lhrdbf_5912:
	xorl	%ebx, %ebx
.Lhrdbf_5909:
	addq	$136, %rsp
	movq	%rbx, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5951:
	movl	$0, 60(%rsp)
	movl	$1, 56(%rsp)
	jmp	.Lhrdbf_5914
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6009:
	xorl	%r8d, %r8d
	movl	%esi, %ecx
	xorl	%edi, %edi
	xorl	%esi, %esi
	leaq	120(%rsp), %r9
	movq	%r11, %rdx
	movq	%r11, 16(%rsp)
	call .Lhrdbf_entry_hrdbf_local_nxlayout
	testl	%eax, %eax
	je	.Lhrdbf_5912
	movq	120(%rsp), %rax
	salq	$10, %rax
	je	.Lhrdbf_5912
	movq	16(%rsp), %r11
	testq	%r11, %r11
	je	.Lhrdbf_5919
	movl	8(%rsp), %r10d
	movq	192(%rsp), %rcx
	xorl	%edx, %edx
	movq	%r12, 96(%rsp)
	movq	%r13, 104(%rsp)
	movzwl	%r10w, %r10d
	movq	%rbp, 8(%rsp)
	movq	%rcx, %r12
	movq	%rcx, %r13
	leal	4(%r10), %eax
	movq	%r14, 40(%rsp)
	movq	%rdx, %r14
	cltq
	movq	%r11, 24(%rsp)
	salq	$4, %rax
	addq	%rbx, %rax
	movq	%rax, 88(%rsp)
	movzwl	%r15w, %eax
	xorl	%r15d, %r15d
	movq	%rax, 16(%rsp)
	movslq	%r10d, %rax
	movq	%r15, %rbp
	addq	$4, %rax
	salq	$4, %rax
	addq	%rbx, %rax
	movq	%rax, 48(%rsp)
	jmp	.Lhrdbf_5927
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5923:
	movl	60(%rsp), %esi
	leaq	17(%r13), %rcx
	testl	%esi, %esi
	jne	.Lhrdbf_6010
.Lhrdbf_5922:
	movq	%rax, 8(%r10)
	addq	$1, %r14
.Lhrdbf_5920:
	movq	16(%rsp), %rax
	addq	$1, %rbp
	movq	%rcx, %r13
	addq	%rax, %r12
	cmpq	%rbp, 24(%rsp)
	je	.Lhrdbf_6011
.Lhrdbf_5927:
	leal	1(%rbp), %r15d
	movq	8(%rsp), %rdi
	movq	%rbx, %rsi
	movl	%r15d, %edx
	call .Lhrdbf_entry_hrntx_filter_match
	cmpl	$-1, %eax
	je	.Lhrdbf_5912
	leaq	17(%r13), %rcx
	testl	%eax, %eax
	je	.Lhrdbf_5920
	movq	40(%rsp), %rdx
	movq	%r14, %r10
	movq	48(%rsp), %rdi
	salq	$4, %r10
	movq	(%rbx), %rsi
	movzwl	32(%rbx), %ecx
	addq	%rdx, %r10
	cmpl	$8, 36(%rsp)
	movzwl	34(%rbx), %eax
	movzwl	14(%rdi), %edi
	movl	%r15d, (%r10)
	je	.Lhrdbf_6012
	imulq	%rbp, %rax
	addq	%rdi, %rcx
	movl	56(%rsp), %edi
	addq	%rcx, %rax
	addq	%rsi, %rax
	testl	%edi, %edi
	je	.Lhrdbf_5923
	movl	(%rax), %edi
	movl	4(%rax), %esi
	movl	%edi, %eax
	orl	%esi, %eax
	je	.Lhrdbf_6013
	movq	%r13, %rdx
	movq	%r10, 72(%rsp)
	call .Lhrdbf_entry_hrntx_ts_key.part.0
	movq	72(%rsp), %r10
	leaq	17(%r13), %rcx
.Lhrdbf_5926:
	movq	%r13, %rax
	jmp	.Lhrdbf_5922
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5952:
	movl	$0, 60(%rsp)
	movl	$0, 56(%rsp)
	jmp	.Lhrdbf_5915
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6012:
	movq	8(%rsp), %rdi
	movq	%r12, %rcx
	movl	%r15d, %edx
	movq	%rbx, %rsi
	movq	%r10, 80(%rsp)
	movq	%r12, 72(%rsp)
	call .Lhrdbf_entry_hrntx_key_encode
	movq	72(%rsp), %rax
	movq	80(%rsp), %r10
	leaq	17(%r13), %rcx
	jmp	.Lhrdbf_5922
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6010:
	movq	88(%rsp), %rdi
	movq	%r12, %rdx
	movq	%rax, %rsi
	movq	%rcx, 80(%rsp)
	movq	%r10, 72(%rsp)
	call .Lhrdbf_entry_hrdbf_local_nxnum_record
	testl	%eax, %eax
	je	.Lhrdbf_5912
	movq	80(%rsp), %rcx
	movq	72(%rsp), %r10
	movq	%r12, %rax
	jmp	.Lhrdbf_5922
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6013:
	movb	$48, 0(%r13)
	leaq	17(%r13), %rcx
	leaq	1(%r13), %rax
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_5925:
	movb	$48, (%rax)
	addq	$2, %rax
	movb	$48, -1(%rax)
	cmpq	%rax, %rcx
	jne	.Lhrdbf_5925
	jmp	.Lhrdbf_5926
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6011:
	movq	%r14, %rdx
	movq	96(%rsp), %r12
	movq	104(%rsp), %r13
	movq	%rdx, %rbx
	movq	8(%rsp), %rbp
	movq	40(%rsp), %r14
	shrq $1, %rbx
	je	.Lhrdbf_5928
	movl	204(%rbp), %r8d
	movq	%rbx, %rbp
	movl	64(%rsp), %ebx
	movq	%rdx, %r15
	.p2align 4
	.p2align 3
.Lhrdbf_5929:
	subq	$1, %rbp
	movl	%ebx, %ecx
	movq	%r15, %rdx
	movq	%r14, %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrdbf_local_nxsort_sift
	testq	%rbp, %rbp
	jne	.Lhrdbf_5929
	movq	8(%rsp), %rbp
	movq	%r15, %rbx
	movq	%r15, 8(%rsp)
	salq	$4, %rbx
	movq	%r12, 24(%rsp)
	movq	%r14, %r12
	addq	%r14, %rbx
	movq	%rbp, %r14
	movq	%r15, %rbp
	movl	64(%rsp), %r15d
	.p2align 4
	.p2align 3
.Lhrdbf_5934:
	movl	(%r12), %ecx
	movq	8(%r12), %rdx
	subq	$1, %rbp
	xorl	%esi, %esi
	movdqu	-16(%rbx), %xmm0
	movq	%r12, %rdi
	subq	$16, %rbx
	movups	%xmm0, (%r12)
	movl	%ecx, (%rbx)
	movl	%r15d, %ecx
	movq	%rdx, 8(%rbx)
	movq	%rbp, %rdx
	call .Lhrdbf_entry_hrdbf_local_nxsort_sift
	cmpq	$1, %rbp
	jne	.Lhrdbf_5934
	movq	%r14, %rbp
	movq	8(%rsp), %rdx
	movq	%r12, %r14
	movq	24(%rsp), %r12
	movl	36(%rbp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_5938
.Lhrdbf_5937:
	salq	$4, %rdx
	movq	16(%rsp), %r10
	movq	%r14, %rcx
	movq	%rdx, %r9
	xorl	%edx, %edx
	addq	%r14, %r9
	jmp	.Lhrdbf_5942
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5939:
	leaq	(%r14,%rsi), %rax
	movl	(%rcx), %esi
	addq	$1, %rdx
	movl	%esi, (%rax)
	movq	8(%rcx), %rsi
	movq	%rsi, 8(%rax)
.Lhrdbf_5941:
	addq	$16, %rcx
	cmpq	%r9, %rcx
	je	.Lhrdbf_5938
.Lhrdbf_5942:
	movq	%rdx, %rsi
	salq	$4, %rsi
	testq	%rdx, %rdx
	je	.Lhrdbf_5939
	movq	8(%rcx), %r8
	movq	-8(%r14,%rsi), %rdi
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_5940:
	movzbl	(%r8,%rax), %ebx
	cmpb	%bl, (%rdi,%rax)
	jne	.Lhrdbf_5939
	addq	$1, %rax
	cmpq	%r10, %rax
	jb	.Lhrdbf_5940
	jmp	.Lhrdbf_5941
	.p2align 4,,10
	.p2align 3
.Lhrdbf_5938:
	movq	$1, 120(%rsp)
	movq	%rdx, %rax
	shrq	$32, %rax
	jne	.Lhrdbf_5912
.Lhrdbf_5936:
	movl	68(%rsp), %ecx
	xorl	%r8d, %r8d
	xorl	%esi, %esi
	xorl	%edi, %edi
	leaq	120(%rsp), %r9
	movq	%rdx, 8(%rsp)
	call .Lhrdbf_entry_hrdbf_local_nxlayout
	testl	%eax, %eax
	je	.Lhrdbf_5912
	movq	120(%rsp), %rbx
	salq	$10, %rbx
	je	.Lhrdbf_5912
	movq	8(%rsp), %rdx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_5945:
	movzbl	0(%r13,%rax), %ecx
	movb	%cl, (%r12,%rax)
	addq	$1, %rax
	cmpq	$1024, %rax
	jne	.Lhrdbf_5945
	movl	$0, 8(%r12)
	cmpq	$1024, %rbx
	je	.Lhrdbf_5949
	movq	%r12, %rax
	leaq	-1024(%r12,%rbx), %rcx
	pxor	%xmm0, %xmm0
.Lhrdbf_5948:
	movups	%xmm0, 1024(%rax)
	addq	$32, %rax
	movups	%xmm0, 1008(%rax)
	cmpq	%rcx, %rax
	jne	.Lhrdbf_5948
.Lhrdbf_5949:
	movl	64(%rsp), %r8d
	movl	68(%rsp), %ecx
	movq	%r14, %rsi
	movq	%r12, %rdi
	leaq	112(%rsp), %r9
	call .Lhrdbf_entry_hrdbf_local_nxlayout
	testl	%eax, %eax
	je	.Lhrdbf_5912
	movq	112(%rsp), %rdx
	salq	$10, %rdx
	cmpq	%rbx, %rdx
	jne	.Lhrdbf_5912
	movl	%eax, %edx
	movq	%r12, %rsi
	movb	$0, 4(%r12)
	shrl	$16, %edx
	movb	%ah, 5(%rsi)
	shrl	$24, %eax
	movb	%dl, 6(%r12)
	movb	%al, 7(%r12)
	jmp	.Lhrdbf_5909
.Lhrdbf_5928:
	movl	36(%rbp), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_5932
	testq	%rdx, %rdx
	jne	.Lhrdbf_5937
.Lhrdbf_5931:
	movq	$1, 120(%rsp)
	xorl	%edx, %edx
	jmp	.Lhrdbf_5936
.Lhrdbf_5919:
	xorl	%edx, %edx
	cmpl	$0, 36(%rbp)
	jne	.Lhrdbf_5931
.Lhrdbf_5932:
	movq	$1, 120(%rsp)
	jmp	.Lhrdbf_5936
	.size	hrntx_build, .-hrntx_build
	.p2align 4
	.type	hrntx_file_create, @function
hrntx_file_create:
.Lhrdbf_entry_hrntx_file_create:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$312, %rsp
	cmpb	$0, 40(%rdx)
	movq	%rsi, (%rsp)
	je	.Lhrdbf_6015
	movzwl	30(%rcx), %eax
	movq	%rdx, %rbx
	movq	%rcx, %rbp
	cmpw	36(%rdx), %ax
	jnb	.Lhrdbf_6015
	leaq	-1(%r9), %rdx
	movq	%r9, %r12
	cmpq	$254, %rdx
	ja	.Lhrdbf_6015
	cmpq	$200, 392(%rsp)
	jbe	.Lhrdbf_6115
	.p2align 4
	.p2align 3
.Lhrdbf_6015:
	movl	$1, %r8d
.Lhrdbf_6014:
	addq	$312, %rsp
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
.Lhrdbf_6115:
	movq	$1, 96(%rsp)
	salq	$4, %rax
	xorl	%edx, %edx
	movzbl	75(%rax,%rbx), %r15d
	movzwl	28(%rcx), %eax
	movw	%ax, 34(%rsp)
	addl	$8, %eax
	movzwl	%ax, %ecx
	movw	%ax, 36(%rsp)
	movl	$1022, %eax
	addl	$2, %ecx
	divl	%ecx
	movl	16(%rbx), %edx
	subl	$1, %eax
	andl	$-2, %eax
	movw	%ax, 38(%rsp)
	cmpw	$1, %ax
	jbe	.Lhrdbf_6017
	movq	%rdi, %r14
	movq	%r8, %r13
	leaq	96(%rsp), %r9
	xorl	%r8d, %r8d
	xorl	%esi, %esi
	xorl	%edi, %edi
	movzwl	%ax, %ecx
	movq	%r9, 40(%rsp)
	call .Lhrdbf_entry_hrdbf_local_nxlayout
	testl	%eax, %eax
	je	.Lhrdbf_6017
	movq	96(%rsp), %rax
	salq	$10, %rax
	movq	%rax, 16(%rsp)
	je	.Lhrdbf_6017
	movl	16(%rbx), %eax
	cmpl	$8, 128(%rbp)
	movq	%rax, 8(%rsp)
	je	.Lhrdbf_6109
	movzbl	%r15b, %eax
	cmpb	$64, %r15b
	je	.Lhrdbf_6063
	cmpl	$84, %eax
	je	.Lhrdbf_6063
	movq	$0, 24(%rsp)
	cmpl	$78, %eax
	je	.Lhrdbf_6109
.Lhrdbf_6022:
	movq	16(%rsp), %rsi
	movl	$34, %r10d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movq	$-1, %r8
	movl	$3, %edx
	movl	$9, %eax
	syscall
	movq	%rax, %r15
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_6025
	testq	%r15, %r15
	je	.Lhrdbf_6025
	movq	8(%rsp), %r11
	leaq	1(%r11), %rax
	salq	$4, %rax
	movq	%rax, %rcx
	movq	%rax, 72(%rsp)
	movq	%rsi, %rax
	shrq	$10, %rax
	addq	$7, %rax
	shrq	$3, %rax
	movq	%rax, %rsi
	movq	%rax, 80(%rsp)
	leaq	7(%r11), %rax
	shrq	$3, %rax
	movq	%rax, 88(%rsp)
	addq	%rcx, %rax
	addq	%rsi, %rax
	movq	24(%rsp), %rsi
	movq	%rax, 64(%rsp)
	addq	%rax, %rsi
	movl	$9, %eax
	movq	%rsi, 56(%rsp)
	syscall
	movq	%rax, 48(%rsp)
	movq	%rax, %rdi
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_6026
	testq	%rdi, %rdi
	je	.Lhrdbf_6026
	movq	16(%rsp), %rax
	pxor	%xmm0, %xmm0
	leaq	(%rax,%r15), %rdx
	movq	%r15, %rax
.Lhrdbf_6028:
	movups	%xmm0, (%rax)
	addq	$32, %rax
	movups	%xmm0, -16(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbf_6028
	movl	376(%rsp), %edi
	shrl $1, %edi
	andl	$1, %edi
	cmpq	$0, 392(%rsp)
	je	.Lhrdbf_6029
	movq	392(%rsp), %rsi
	movb	$7, (%r15)
	leaq	282(%r15), %rax
	movq	384(%rsp), %rcx
	movb	$1, 2(%r15)
	movb	%dil, 278(%r15)
	leaq	282(%rsi,%r15), %rsi
	subq	%r15, %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6030:
	movzbl	-282(%rcx,%rax), %edx
	addq	$1, %rax
	movb	%dl, -1(%rax)
	cmpq	%rsi, %rax
	jne	.Lhrdbf_6030
.Lhrdbf_6031:
	movzwl	36(%rsp), %eax
	movw	%ax, 12(%r15)
	movzbl	34(%rsp), %eax
	movb	%al, 14(%r15)
	xorl	%eax, %eax
	cmpl	$7, 128(%rbp)
	jne	.Lhrdbf_6032
	movzwl	30(%rbp), %eax
	salq	$4, %rax
	movzbl	77(%rax,%rbx), %eax
.Lhrdbf_6032:
	movzwl	38(%rsp), %ecx
	movb	%al, 16(%r15)
	movl	%ecx, %eax
	movl	%ecx, %edx
	shrw	$9, %ax
	shrw $1, %dx
	movzbl	%al, %eax
	movzbl	%dl, %edx
	sall	$8, %eax
	orl	%edx, %eax
	movzbl	%ch, %edx
	sall	$8, %eax
	orl	%edx, %eax
	movzbl	%cl, %edx
	sall	$8, %eax
	orl	%edx, %eax
	movl	%eax, 18(%r15)
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6033:
	movzbl	0(%r13,%rax), %edx
	addq	$1, %rax
	movb	%dl, 21(%rax,%r15)
	cmpq	%r12, %rax
	jb	.Lhrdbf_6033
	movl	368(%rsp), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_6034
	movb	$1, 280(%r15)
.Lhrdbf_6034:
	movzwl	38(%rsp), %ecx
	movzwl	36(%rsp), %esi
	leaq	1026(%r15), %rax
	leaq	4(%rcx,%rcx), %rdx
	leaq	1028(%r15,%rcx,2), %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6035:
	movb	%dl, (%rax)
	addq	$2, %rax
	movb	%dh, -1(%rax)
	addq	%rsi, %rdx
	cmpq	%rcx, %rax
	jne	.Lhrdbf_6035
	movl	368(%rsp), %r9d
	xorl	%eax, %eax
	movzbl	%dil, %edi
	movq	392(%rsp), %rcx
	movl	%edi, 36(%rbp)
	movq	384(%rsp), %rdx
	movq	%rbx, %rsi
	movq	%rbp, %rdi
	testl	%r9d, %r9d
	setne	%al
	movl	%eax, 204(%rbp)
	call .Lhrdbf_entry_hrntx_filter_compile
	testl	%eax, %eax
	je	.Lhrdbf_6038
	movq	48(%rsp), %r13
	movq	64(%rsp), %rax
	xorl	%r12d, %r12d
	movq	%rbp, %rdx
	movq	%r15, %rdi
	movq	%rbx, %rcx
	movq	%r15, %rsi
	addq	%r13, %rax
	cmpq	$0, 24(%rsp)
	movq	%r13, %r8
	cmove	%r12, %rax
	subq	$8, %rsp
	pushq	%rax
	movq	88(%rsp), %r9
	call .Lhrdbf_entry_hrntx_build
	popq	%rdi
	popq	%r8
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.Lhrdbf_6038
	movq	40(%rsp), %rdi
	movq	%r12, %rax
	movl	$26, %ecx
	movq	%r13, %r8
	movq	88(%rsp), %rsi
	movl	16(%rbx), %r9d
	movq	%rbp, %rdx
	rep stosq
	movq	80(%rsp), %rax
	leaq	96(%rsp), %rdi
	movq	%rbx, %rcx
	movq	%rdi, 40(%rsp)
	addq	%rsi, %rax
	movq	%r15, %rsi
	pushq	%rax
	movq	16(%rsp), %rax
	leaq	0(%r13,%rax,8), %rax
	pushq	%rax
	call .Lhrdbf_entry_hrntx_open
	popq	%rcx
	popq	%rsi
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.Lhrdbf_6116
	movl	400(%rsp), %edx
	testl	%edx, %edx
	je	.Lhrdbf_6040
	movl	$2, %eax
	movl	$524481, %esi
	movq	(%rsp), %rdi
	movl	$438, %edx
	syscall
	movq	%rax, %r9
.Lhrdbf_6041:
	xorl	%r10d, %r10d
	movl	$18, %ebx
	movq	%r9, %rdi
	testq	%r9, %r9
	js	.Lhrdbf_6117
	.p2align 4
	.p2align 3
.Lhrdbf_6043:
	movq	%rbp, %rdx
	leaq	(%r15,%r10), %rsi
	movq	%rbx, %rax
	subq	%r10, %rdx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6045
	testq	%rax, %rax
	jle	.Lhrdbf_6118
	addq	%rax, %r10
.Lhrdbf_6045:
	cmpq	%rbp, %r10
	jb	.Lhrdbf_6043
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_6114
	movq	1880(%r14), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_6050
	movq	1896(%r14), %rsi
	movl	$11, %eax
	syscall
.Lhrdbf_6050:
	movq	1888(%r14), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_6051
	movq	1904(%r14), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_6051:
	movq	16(%rsp), %rsi
	leaq	4095(%rbp), %rax
	andq	$-4096, %rax
	addq	$4095, %rsi
	andq	$-4096, %rsi
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_6052
	leaq	(%r15,%rax), %rdi
	subq	%rax, %rsi
	xorl	%edx, %edx
	movl	$11, %eax
	syscall
.Lhrdbf_6052:
	movq	48(%rsp), %rax
	movq	%r15, 1880(%r14)
	movq	152(%rsp), %xmm0
	movq	%rbp, 1896(%r14)
	movq	%rax, 1888(%r14)
	movq	56(%rsp), %rax
	pshufd	$0xe5, %xmm0, %xmm1
	movd	%xmm1, %ecx
	movq	$0, 1912(%r14)
	movq	40(%rsp), %rsi
	movq	%rax, 1904(%r14)
	movq	96(%rsp), %rax
	movq	%rcx, %rdx
	addq	$64, %rcx
	movq	%xmm0, 56(%r14)
	movq	%rax, (%r14)
	movq	104(%rsp), %rax
	movq	%rax, 8(%r14)
	movq	112(%rsp), %rax
	movq	%rax, 16(%r14)
	movq	120(%rsp), %rax
	movq	%rax, 24(%r14)
	movzwl	128(%rsp), %eax
	movw	%ax, 32(%r14)
	movq	296(%rsp), %rax
	movq	%rax, 200(%r14)
	movl	224(%rsp), %eax
	movl	%eax, 128(%r14)
	movq	132(%rsp), %rax
	movq	%rax, 36(%r14)
	movl	140(%rsp), %eax
	movl	%eax, 44(%r14)
	movq	144(%rsp), %rax
	movq	%rax, 48(%r14)
	movl	$64, %eax
	testl	%edx, %edx
	je	.Lhrdbf_6057
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6056:
	movzbl	(%rax,%rsi), %edx
	movb	%dl, (%r14,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_6056
.Lhrdbf_6057:
	movq	240(%rsp), %xmm0
	movq	232(%rsp), %rax
	pshufd	$0xe5, %xmm0, %xmm2
	movd	%xmm2, %edx
	movq	%rax, 136(%r14)
	movq	%xmm0, 144(%r14)
	testl	%edx, %edx
	je	.Lhrdbf_6014
	movq	40(%rsp), %rax
	leaq	(%rdx,%rdx,2), %rdx
	addq	$152, %r14
	leaq	(%rax,%rdx,2), %rcx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_6058:
	movzwl	152(%rax), %edx
	addq	$6, %rax
	addq	$6, %r14
	movw	%dx, -6(%r14)
	movzwl	148(%rax), %edx
	movw	%dx, -4(%r14)
	movzbl	150(%rax), %edx
	movb	%dl, -2(%r14)
	cmpq	%rcx, %rax
	jne	.Lhrdbf_6058
	jmp	.Lhrdbf_6014
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6017:
	movl	$4, %r8d
	jmp	.Lhrdbf_6014
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6026:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r15, %rdi
	movq	16(%rsp), %rsi
	syscall
.Lhrdbf_6025:
	movl	$8, %r8d
	jmp	.Lhrdbf_6014
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6109:
	movzwl	34(%rsp), %eax
	movq	8(%rsp), %rdi
	imulq	%rdi, %rax
	movq	%rax, 24(%rsp)
	jmp	.Lhrdbf_6022
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6063:
	movq	8(%rsp), %rdi
	movq	%rdi, %rax
	salq	$4, %rax
	addq	%rdi, %rax
	movq	%rax, 24(%rsp)
	jmp	.Lhrdbf_6022
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6038:
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	xorl	%edx, %edx
	movq	%r15, %rdi
	movq	%r8, %rax
.Lhrdbf_6110:
	syscall
	movq	48(%rsp), %rdi
	movq	56(%rsp), %rsi
	movq	%r8, %rax
	syscall
	jmp	.Lhrdbf_6015
.Lhrdbf_6029:
	movb	$6, (%r15)
	movb	$1, 2(%r15)
	movb	%dil, 278(%r15)
	jmp	.Lhrdbf_6031
.Lhrdbf_6040:
	movq	(%rsp), %rsi
	movl	$438, %r10d
	movl	$257, %ebx
	movq	$-100, %rdi
	movl	$524865, %edx
	.p2align 4
	.p2align 3
.Lhrdbf_6042:
	movq	%rbx, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6042
	movq	%rax, %r9
	jmp	.Lhrdbf_6041
.Lhrdbf_6116:
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r15, %rdi
	movq	%r12, %rdx
	movq	%r8, %rax
	jmp	.Lhrdbf_6110
.Lhrdbf_6118:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rdx, %rsi
	syscall
.Lhrdbf_6114:
	movl	400(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_6047
	movl	$87, %eax
	movq	(%rsp), %rdi
	syscall
.Lhrdbf_6047:
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	xorl	%edx, %edx
	movq	%r15, %rdi
	movq	%r8, %rax
.Lhrdbf_6111:
	syscall
	movq	48(%rsp), %rdi
	movq	56(%rsp), %rsi
	movq	%r8, %rax
	syscall
	movl	$7, %r8d
	jmp	.Lhrdbf_6014
.Lhrdbf_6117:
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r15, %rdi
	movq	%r10, %rdx
	movq	%r8, %rax
	jmp	.Lhrdbf_6111
	.size	hrntx_file_create, .-hrntx_file_create
	.p2align 4
	.globl	hrcdx_directory
	.type	hrcdx_directory, @function
hrcdx_directory:
.Lhrdbf_entry_hrcdx_directory:
	pushq	%r15
	leaq	-2048(%rsi), %rax
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$328, %rsp
	movq	$512, 24(%rsp)
	cmpq	$67106816, %rax
	ja	.Lhrdbf_6123
	movq	%rdi, %r10
	testq	%rdi, %rdi
	je	.Lhrdbf_6123
	movq	%rsi, %rbx
	testl	$511, %esi
	jne	.Lhrdbf_6123
	xorl	%ecx, %ecx
	cmpw	$0, 16(%rdi)
	movq	%rdx, %rbp
	jne	.Lhrdbf_6124
	xorl	%ecx, %ecx
	cmpw	$0, 18(%rdi)
	sete	%cl
.Lhrdbf_6124:
	movl	$1, %edx
	movl	$224, %esi
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrdbf_local_cxheader
	testl	%eax, %eax
	jne	.Lhrdbf_6123
	cmpw	$10, 12(%r10)
	jne	.Lhrdbf_6123
	cmpw	$1, 510(%r10)
	jne	.Lhrdbf_6123
	cmpb	$0, 512(%r10)
	jne	.Lhrdbf_6123
	movl	(%r10), %r13d
	cmpl	$1023, %r13d
	jbe	.Lhrdbf_6123
	testl	$511, %r13d
	jne	.Lhrdbf_6123
	movl	%r13d, %eax
	leaq	-512(%rbx), %r14
	cmpq	%rax, %r14
	jb	.Lhrdbf_6123
	leaq	(%r10,%rax), %r15
	cmpw	$3, (%r15)
	jne	.Lhrdbf_6123
	movzwl	2(%r10,%rax), %r12d
	leal	-1(%r12), %edx
	cmpl	$7, %edx
	ja	.Lhrdbf_6123
	cmpl	$-1, 4(%r10,%rax)
	jne	.Lhrdbf_6123
	cmpl	$-1, 8(%r10,%rax)
	jne	.Lhrdbf_6123
	leaq	32(%rsp), %rdx
	movl	$10, %esi
	movq	%r15, %rdi
	call .Lhrdbf_entry_hrdbf_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbf_6123
	xorl	%r10d, %r10d
	movq	%rbx, 8(%rsp)
	movq	%r15, %rdi
	movl	%r12d, %r15d
	movq	%r10, %rbx
.Lhrdbf_6131:
	leaq	20(%rsp), %rax
	movl	%ebx, %edx
	movl	$10, %ecx
	movl	%ebx, %r12d
	pushq	%rax
	leaq	32(%rsp), %r9
	leaq	72(%rsp), %r8
	leaq	40(%rsp), %rsi
	call .Lhrdbf_entry_hrdbf_local_cxkey
	popq	%rdx
	testl	%eax, %eax
	jne	.Lhrdbf_6123
	movl	20(%rsp), %eax
	cmpl	$1023, %eax
	jbe	.Lhrdbf_6123
	testl	$511, %eax
	jne	.Lhrdbf_6123
	movl	%eax, %edx
	cmpq	%rdx, %r14
	jb	.Lhrdbf_6123
	movq	8(%rsp), %rcx
	subq	$1024, %rcx
	cmpq	%rdx, %rcx
	jb	.Lhrdbf_6123
	cmpl	%r13d, %eax
	je	.Lhrdbf_6123
	leal	512(%rax), %r8d
	cmpl	%r13d, %r8d
	je	.Lhrdbf_6123
	cmpb	$32, 64(%rsp)
	je	.Lhrdbf_6123
	testq	%rbx, %rbx
	jne	.Lhrdbf_6140
.Lhrdbf_6125:
	movabs	$-8646911293074243583, %r10
	movq	%rbx, %rsi
	xorl	%ecx, %ecx
	salq	$4, %rsi
	leaq	0(%rbp,%rsi), %r11
	jmp	.Lhrdbf_6128
.Lhrdbf_6141:
	btq	%rdx, %r10
	setnc	%dl
	movzbl	%dl, %edx
	testq	%rdx, %rdx
	jne	.Lhrdbf_6123
	movb	%r9b, (%r11,%rcx)
	addq	$1, %rcx
	cmpq	$10, %rcx
	je	.Lhrdbf_6129
.Lhrdbf_6128:
	movzbl	64(%rsp,%rcx), %r9d
	leal	-32(%r9), %edx
	cmpb	$63, %dl
	jbe	.Lhrdbf_6141
	.p2align 4
	.p2align 3
.Lhrdbf_6123:
	xorl	%r12d, %r12d
.Lhrdbf_6119:
	addq	$328, %rsp
	movl	%r12d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_6130:
	movq	%rdx, %rcx
	salq	$4, %rcx
	movl	12(%rbp,%rcx), %ecx
	cmpl	%ecx, %eax
	je	.Lhrdbf_6123
	leal	512(%rcx), %r9d
	addq	$1, %rdx
	cmpl	%eax, %r9d
	je	.Lhrdbf_6123
	cmpl	%ecx, %r8d
	je	.Lhrdbf_6123
.Lhrdbf_6129:
	cmpl	%r12d, %edx
	jb	.Lhrdbf_6130
	addq	$1, %rbx
	movl	%eax, 12(%rbp,%rsi)
	cmpl	%r15d, %ebx
	jb	.Lhrdbf_6131
	movl	48(%rsp), %eax
	movl	%r15d, %r12d
	imull	%r15d, %eax
	leal	24(%rax), %edx
	movq	24(%rsp), %rax
	subq	%rdx, %rax
	movzwl	34(%rsp), %edx
	cmpq	%rdx, %rax
	jne	.Lhrdbf_6123
	jmp	.Lhrdbf_6119
.Lhrdbf_6140:
	leal	-1(%rbx), %ecx
	xorl	%edx, %edx
	salq	$4, %rcx
	addq	%rbp, %rcx
.Lhrdbf_6127:
	movzbl	64(%rsp,%rdx), %esi
	cmpb	%sil, (%rcx,%rdx)
	jne	.Lhrdbf_6142
	addq	$1, %rdx
	cmpq	$10, %rdx
	jne	.Lhrdbf_6127
	jmp	.Lhrdbf_6123
.Lhrdbf_6142:
	jb	.Lhrdbf_6125
	jmp	.Lhrdbf_6123
	.size	hrcdx_directory, .-hrcdx_directory
	.p2align 4
	.type	hrdbf_app_order_name, @function
hrdbf_app_order_name:
.Lhrdbf_entry_hrdbf_app_order_name:
	pushq	%r12
	movl	%edi, %edi
	pushq	%rbp
	movq	%rdi, %rax
	pushq	%rbx
	movq	%rdx, %rbx
	salq	$4, %rax
	subq	%rdi, %rax
	salq	$7, %rax
	addq	$-128, %rsp
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$160912, %rdx, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	movl	36140(%rax), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_6144
	salq	$12, %rdi
	xorl	%ecx, %ecx
	xorl	%r10d, %r10d
	leaq	123576(%rdx,%rdi), %rax
	movzbl	hrdbf_wa_tab(%rax), %edx
	leaq	hrdbf_wa_tab(%rax), %rsi
	xorl	%eax, %eax
	testb	%dl, %dl
	jne	.Lhrdbf_6145
	jmp	.Lhrdbf_6143
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6172:
	cmpb	$46, %dl
	movzbl	(%rsi,%rax), %edx
	cmove	%rdi, %rcx
	testb	%dl, %dl
	je	.Lhrdbf_6171
.Lhrdbf_6145:
	movq	%rax, %rdi
	addq	$1, %rax
	cmpb	$47, %dl
	je	.Lhrdbf_6157
	cmpb	$92, %dl
	jne	.Lhrdbf_6172
.Lhrdbf_6157:
	movzbl	(%rsi,%rax), %edx
	movq	%rax, %r10
	xorl	%ecx, %ecx
	testb	%dl, %dl
	jne	.Lhrdbf_6145
.Lhrdbf_6171:
	testq	%rcx, %rcx
	cmovne	%rcx, %rax
	cmpq	%rax, %r10
	jnb	.Lhrdbf_6173
	subq	%r10, %rbx
	movq	%r10, %rcx
	movq	%rbx, %r9
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6152:
	movzbl	(%rsi,%rcx), %edx
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %edi
	cmpb	$26, %r8b
	cmovb	%edi, %edx
	movb	%dl, (%r9,%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rax
	jne	.Lhrdbf_6152
	subq	%r10, %rax
.Lhrdbf_6143:
	subq	$-128, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6144:
	movq	36104(%rax), %rdi
	movl	%esi, %ebp
	movq	36120(%rax), %rsi
	movq	%rsp, %rdx
	call .Lhrdbf_entry_hrcdx_directory
	movl	%eax, %edx
	xorl	%eax, %eax
	cmpl	%edx, %ebp
	jnb	.Lhrdbf_6143
	salq	$4, %rbp
	leaq	(%rsp,%rbp), %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6148:
	movzbl	(%rcx,%rax), %edx
	cmpb	$32, %dl
	je	.Lhrdbf_6143
	movb	%dl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	$10, %rax
	jne	.Lhrdbf_6148
	subq	$-128, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
.Lhrdbf_6173:
	xorl	%eax, %eax
	jmp	.Lhrdbf_6143
	.size	hrdbf_app_order_name, .-hrdbf_app_order_name
	.p2align 4
	.type	hrcdx_open_tag.part.0, @function
hrcdx_open_tag.part.0:
.Lhrdbf_entry_hrcdx_open_tag.part.0:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	movq	%rdx, %r13
	pushq	%r12
	movq	%rdi, %r12
	pushq	%rbp
	pushq	%rbx
	movq	%rsi, %rbx
	movq	%r13, %rsi
	movq	%rbx, %rdi
	subq	$1016, %rsp
	leaq	48(%rsp), %rdx
	movq	%rcx, (%rsp)
	movq	%r8, 8(%rsp)
	movq	%r9, 16(%rsp)
	call .Lhrdbf_entry_hrcdx_directory
	cmpl	%eax, 1088(%rsp)
	jnb	.Lhrdbf_6178
	xorl	%ecx, %ecx
	cmpw	$0, 16(%rbx)
	movl	%eax, %r14d
	je	.Lhrdbf_6301
.Lhrdbf_6177:
	movl	1088(%rsp), %eax
	xorl	%edx, %edx
	movl	$96, %esi
	salq	$4, %rax
	movl	60(%rsp,%rax), %r15d
	leaq	(%rbx,%r15), %rax
	movq	%rax, %rdi
	movq	%rax, 24(%rsp)
	call .Lhrdbf_entry_hrdbf_local_cxheader
	testl	%eax, %eax
	jne	.Lhrdbf_6178
	movzwl	510(%rbx,%r15), %r11d
	leaq	-2(%r11), %rax
	cmpq	$254, %rax
	ja	.Lhrdbf_6178
	leal	512(%r15), %ebp
	leaq	(%r11,%rbp), %rcx
	cmpb	$0, -1(%rbx,%rcx)
	jne	.Lhrdbf_6178
	movzwl	506(%rbx,%r15), %edi
	leal	14(%r15), %eax
	movl	(%rbx), %r8d
	addq	%rbx, %rax
	movzbl	(%rax), %edx
	movl	%edx, %r10d
	andl	$1, %edx
	movl	%edx, 36(%r12)
	movzbl	(%rax), %edx
	andl	$1, %r10d
	andl	$4, %edx
	movl	%edx, %esi
	shrb	$2, %sil
	andl	$1, %esi
	movl	%esi, 40(%r12)
	testb	%dl, %dl
	je	.Lhrdbf_6179
	testb	%r10b, %r10b
	jne	.Lhrdbf_6178
	testb	$8, (%rax)
	jne	.Lhrdbf_6178
.Lhrdbf_6179:
	testq	%rdi, %rdi
	je	.Lhrdbf_6178
	leaq	(%r11,%rdi), %rdx
	cmpq	$512, %rdx
	ja	.Lhrdbf_6178
	addq	%rbx, %rcx
	leaq	-1(%rdi), %rsi
	cmpb	$0, -1(%rcx,%rdi)
	jne	.Lhrdbf_6178
	testb	$8, (%rax)
	je	.Lhrdbf_6180
	movl	%r8d, 36(%rsp)
	cmpq	$1, %rdi
	je	.Lhrdbf_6178
	leaq	512(%r15,%r11), %rdx
	movq	%rsi, %rcx
	movq	(%rsp), %rsi
	movq	%r12, %rdi
	addq	%rbx, %rdx
	movq	%r11, 40(%rsp)
	call .Lhrdbf_entry_hrntx_filter_compile
	movq	40(%rsp), %r11
	movl	36(%rsp), %r8d
	testl	%eax, %eax
	je	.Lhrdbf_6178
.Lhrdbf_6182:
	addq	%rbx, %rbp
	leaq	-1(%rbp,%r11), %rax
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_6181:
	cmpb	$0, 0(%rbp)
	je	.Lhrdbf_6178
	addq	$1, %rbp
	cmpq	%rax, %rbp
	jne	.Lhrdbf_6181
	movq	(%rsp), %rbp
	leaq	-1(%r11), %rcx
	movq	%r12, %rdi
	movl	%r8d, 36(%rsp)
	leaq	512(%rbx,%r15), %rdx
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrdbf_local_cxshape
	testl	%eax, %eax
	je	.Lhrdbf_6178
	movzwl	28(%r12), %ecx
	cmpw	12(%rbx,%r15), %cx
	jne	.Lhrdbf_6178
	movl	16(%rbp), %esi
	movl	$3, %eax
	cmpq	%rsi, 16(%rsp)
	jb	.Lhrdbf_6174
	cmpq	$0, 8(%rsp)
	movl	36(%rsp), %r8d
	jne	.Lhrdbf_6238
	testl	%esi, %esi
	jne	.Lhrdbf_6174
.Lhrdbf_6238:
	movq	%r13, %rax
	leaq	7(%rsi), %rdi
	shrq	$9, %rax
	shrq	$3, %rdi
	addq	$7, %rax
	shrq	$3, %rax
	cmpq	$0, 1072(%rsp)
	movq	%rax, %r11
	je	.Lhrdbf_6229
	leaq	(%rax,%rdi), %rbp
	movl	$3, %eax
	cmpq	%rbp, 1080(%rsp)
	jb	.Lhrdbf_6174
	movl	128(%r12), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbf_6184
	movq	1080(%rsp), %rdx
	imulq	%rsi, %rcx
	subq	%rdi, %rdx
	subq	%r11, %rdx
	cmpq	%rcx, %rdx
	jb	.Lhrdbf_6174
.Lhrdbf_6184:
	movq	1072(%rsp), %rax
	movq	%rbp, %rdx
	addq	%rax, %rdx
	testq	%rbp, %rbp
	je	.Lhrdbf_6189
	movq	%rdx, %rcx
	subq	%rax, %rcx
	andl	$1, %ecx
	je	.Lhrdbf_6185
	movq	1072(%rsp), %rax
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_6189
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_6185:
	movb	$0, (%rax)
	addq	$2, %rax
	movb	$0, -1(%rax)
	cmpq	%rax, %rdx
	jne	.Lhrdbf_6185
.Lhrdbf_6189:
	movq	1072(%rsp), %rax
	movzbl	(%rax), %eax
	testb	$1, %al
	jne	.Lhrdbf_6186
	movq	1072(%rsp), %rdi
	orl	$1, %eax
	movb	%al, (%rdi)
.Lhrdbf_6186:
	testb	$2, %al
	jne	.Lhrdbf_6190
	movq	1072(%rsp), %rdi
	orl	$2, %eax
	movb	%al, (%rdi)
.Lhrdbf_6190:
	movl	%r8d, %ecx
	movl	%r8d, %eax
	movl	$1, %edx
	shrl	$9, %ecx
	shrl	$12, %eax
	addq	1072(%rsp), %rax
	andl	$7, %ecx
	sall	%cl, %edx
	movzbl	(%rax), %ecx
	testb	%dl, %cl
	jne	.Lhrdbf_6191
	orl	%edx, %ecx
	movb	%cl, (%rax)
.Lhrdbf_6191:
	movl	%r14d, %r14d
	xorl	%esi, %esi
	leaq	60(%rsp), %r10
	movl	$1, %edi
	.p2align 4
	.p2align 3
.Lhrdbf_6194:
	movq	%rsi, %rax
	movl	%edi, %r9d
	salq	$4, %rax
	movl	(%r10,%rax), %edx
	movl	%edx, %eax
	shrl	$12, %edx
	addq	1072(%rsp), %rdx
	shrl	$9, %eax
	movzbl	(%rdx), %r8d
	movl	%eax, %ecx
	andl	$7, %ecx
	sall	%cl, %r9d
	testb	%r9b, %r8b
	jne	.Lhrdbf_6192
	orl	%r9d, %r8d
	movb	%r8b, (%rdx)
.Lhrdbf_6192:
	addl	$1, %eax
	movl	%edi, %edx
	movl	%eax, %ecx
	shrl	$3, %eax
	addq	1072(%rsp), %rax
	andl	$7, %ecx
	sall	%cl, %edx
	movzbl	(%rax), %ecx
	testb	%dl, %cl
	jne	.Lhrdbf_6193
	orl	%edx, %ecx
	movb	%cl, (%rax)
.Lhrdbf_6193:
	addq	$1, %rsi
	cmpq	%r14, %rsi
	jb	.Lhrdbf_6194
	movq	1072(%rsp), %rcx
	movl	128(%r12), %esi
	addq	%r11, %rcx
	testl	%esi, %esi
	je	.Lhrdbf_6196
	movq	(%rsp), %rax
	movq	1072(%rsp), %rdx
	movzwl	28(%r12), %esi
	movl	16(%rax), %eax
	addq	%rbp, %rdx
	imulq	%rsi, %rax
	movq	%rdx, %rsi
.Lhrdbf_6197:
	movq	%rax, 8(%r12)
	movq	8(%rsp), %rax
	pxor	%xmm0, %xmm0
	movq	%rsi, (%r12)
	movq	%rax, 16(%r12)
	movq	(%rsp), %rax
	movl	$0, 24(%r12)
	movq	%rax, 448(%rsp)
	movq	1072(%rsp), %rax
	movq	%rbx, 432(%rsp)
	movq	%r13, 440(%rsp)
	movq	%r12, 456(%rsp)
	movq	%rcx, 472(%rsp)
	movq	%rax, 464(%rsp)
	movabs	$-4294967296, %rax
	movq	%rdx, 480(%rsp)
	leaq	752(%rsp), %rdx
	movq	%rax, 488(%rsp)
	leaq	496(%rsp), %rax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6198:
	movaps	%xmm0, 256(%rax)
	addq	$16, %rax
	movaps	%xmm0, -16(%rax)
	cmpq	%rax, %rdx
	jne	.Lhrdbf_6198
	movq	24(%rsp), %rax
	xorl	%edx, %edx
	leaq	432(%rsp), %rdi
	movl	$1, %r13d
	movl	(%rax), %esi
	call .Lhrdbf_entry_hrdbf_local_cxvisit
	movl	%eax, %edi
	orl	40(%r12), %edi
	jne	.Lhrdbf_6200
	movq	%r15, 16(%rsp)
	movq	(%rsp), %r14
	movq	%rbx, 24(%rsp)
	movq	%r12, %rbx
	.p2align 4
	.p2align 3
.Lhrdbf_6199:
	movl	16(%r14), %eax
	cmpq	%r13, %rax
	jb	.Lhrdbf_6302
	movl	%r13d, %edx
	movq	%r14, %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrntx_filter_match
	cmpl	$-1, %eax
	je	.Lhrdbf_6225
	testl	%eax, %eax
	je	.Lhrdbf_6234
	movq	472(%rsp), %rdx
	leaq	-1(%r13), %rax
	leal	-1(%r13), %ecx
	shrq	$3, %rax
	andl	$7, %ecx
	movzbl	(%rdx,%rax), %ebp
	shrl	%cl, %ebp
	andl	$1, %ebp
	jne	.Lhrdbf_6234
	movl	36(%rbx), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_6303
.Lhrdbf_6225:
	movq	%rbx, %r12
	movl	$4, %eax
.Lhrdbf_6224:
	xorl	%edx, %edx
	movq	$0, (%r12)
	movq	$0, 8(%r12)
	movq	$0, 16(%r12)
	movq	$0, 24(%r12)
	movw	%dx, 32(%r12)
	movq	$0, 200(%r12)
	movl	$0, 128(%r12)
	movl	$0, 44(%r12)
	movq	$0, 36(%r12)
	movq	$0, 48(%r12)
	movq	$0, 56(%r12)
	movq	$0, 144(%r12)
	movq	$0, 136(%r12)
	jmp	.Lhrdbf_6174
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6180:
	cmpq	$1, %rdi
	je	.Lhrdbf_6182
	.p2align 4
	.p2align 3
.Lhrdbf_6178:
	movl	$2, %eax
.Lhrdbf_6174:
	addq	$1016, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6301:
	xorl	%ecx, %ecx
	cmpw	$0, 18(%rbx)
	sete	%cl
	jmp	.Lhrdbf_6177
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6234:
	xorl	%ebp, %ebp
.Lhrdbf_6202:
	addq	$1, %r13
	movl	%ebp, %eax
	orl	40(%rbx), %eax
	je	.Lhrdbf_6199
	movq	%rbx, %r12
	movq	16(%rsp), %r15
	movq	24(%rsp), %rbx
	movl	%ebp, %eax
.Lhrdbf_6200:
	testl	%eax, %eax
	jne	.Lhrdbf_6224
.Lhrdbf_6218:
	xorl	%edx, %edx
	jmp	.Lhrdbf_6215
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6304:
	testb	%cl, %cl
	je	.Lhrdbf_6217
.Lhrdbf_6215:
	movl	496(%rsp,%rdx,4), %eax
	movl	$1, %ecx
	testl	%eax, %eax
	je	.Lhrdbf_6214
	xorl	%eax, %eax
	cmpl	$-1, 752(%rsp,%rdx,4)
	setne	%al
	sete	%cl
.Lhrdbf_6214:
	addq	$1, %rdx
	cmpq	$64, %rdx
	jne	.Lhrdbf_6304
.Lhrdbf_6217:
	testl	%eax, %eax
	jne	.Lhrdbf_6224
	movl	488(%rsp), %ecx
	xorl	%edx, %edx
	movl	%ecx, 24(%r12)
	cmpw	$0, 502(%rbx,%r15)
	setne	%dl
	movl	%edx, 204(%r12)
	je	.Lhrdbf_6174
	movl	%ecx, %edx
	shrl $1, %edx
	movl	%edx, %esi
	je	.Lhrdbf_6174
	movq	16(%r12), %rdx
	subl	$1, %ecx
	leaq	(%rdx,%rcx,8), %rcx
	leaq	(%rdx,%rsi,8), %r8
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6223:
	movq	(%rcx), %rdi
	movq	(%rdx), %rsi
	addq	$8, %rdx
	subq	$8, %rcx
	movq	%rdi, -8(%rdx)
	movq	%rsi, 8(%rcx)
	cmpq	%r8, %rdx
	jne	.Lhrdbf_6223
	jmp	.Lhrdbf_6174
.Lhrdbf_6196:
	movq	(%rsp), %rax
	xorl	%edx, %edx
	movq	(%rax), %rsi
	movq	8(%rax), %rax
	jmp	.Lhrdbf_6197
.Lhrdbf_6303:
	movl	488(%rsp), %r8d
	movl	%r13d, %edx
	movq	%r14, %rsi
	movq	%rbx, %rdi
	leaq	176(%rsp), %r9
	movq	%r9, %rcx
	movl	%r8d, (%rsp)
	call .Lhrdbf_entry_hrdbf_local_cxencode
	movl	(%rsp), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_6225
	movzwl	28(%rbx), %eax
	movq	(%rbx), %r12
	xorl	%r10d, %r10d
	movl	%r8d, %r11d
	movq	8(%rsp), %r15
	leaq	176(%rsp), %r9
	.p2align 4
	.p2align 3
.Lhrdbf_6209:
	movl	%r11d, %esi
	subl	%r10d, %esi
	shrl $1, %esi
	leal	(%rsi,%r10), %edx
	movl	4(%r15,%rdx,8), %ecx
	movq	%rdx, %rsi
	testq	%rax, %rax
	je	.Lhrdbf_6235
	xorl	%edx, %edx
	addq	%r12, %rcx
	jmp	.Lhrdbf_6208
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6206:
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.Lhrdbf_6235
.Lhrdbf_6208:
	movzbl	(%r9,%rdx), %edi
	cmpb	%dil, (%rcx,%rdx)
	je	.Lhrdbf_6206
	jnb	.Lhrdbf_6235
	leal	1(%rsi), %r10d
.Lhrdbf_6205:
	cmpl	%r11d, %r10d
	jb	.Lhrdbf_6209
	cmpl	%r10d, %r8d
	je	.Lhrdbf_6225
	movq	8(%rsp), %rdi
	movl	4(%rdi,%r10,8), %ecx
	testq	%rax, %rax
	je	.Lhrdbf_6202
	xorl	%edx, %edx
	addq	%r12, %rcx
	jmp	.Lhrdbf_6212
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6305:
	addq	$1, %rdx
	cmpq	%rdx, %rax
	je	.Lhrdbf_6202
.Lhrdbf_6212:
	movzbl	(%r9,%rdx), %edi
	cmpb	%dil, (%rcx,%rdx)
	je	.Lhrdbf_6305
	movl	$4, %ebp
	jmp	.Lhrdbf_6202
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6235:
	movl	%esi, %r11d
	jmp	.Lhrdbf_6205
.Lhrdbf_6302:
	movq	%rbx, %r12
	movq	16(%rsp), %r15
	movq	24(%rsp), %rbx
	jmp	.Lhrdbf_6218
.Lhrdbf_6229:
	movl	$3, %eax
	jmp	.Lhrdbf_6174
	.size	hrcdx_open_tag.part.0, .-hrcdx_open_tag.part.0
	.p2align 4
	.type	hrntx_file_read_cdx, @function
hrntx_file_read_cdx:
.Lhrdbf_entry_hrntx_file_read_cdx:
	pushq	%r15
	movq	%rdi, %r11
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$168, %rsp
	movq	1896(%rdi), %r15
	movl	16(%rsi), %ebx
	movl	1872(%rdi), %r14d
	movq	1880(%rdi), %rdi
	movq	%rsi, 8(%rsp)
	leaq	32(%rsp), %rdx
	movq	%r15, %rsi
	movq	%r11, (%rsp)
	call .Lhrdbf_entry_hrcdx_directory
	movq	(%rsp), %r11
	movq	8(%rsp), %rcx
	cmpl	%eax, %r14d
	jne	.Lhrdbf_6312
	movl	1872(%r11), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbf_6314
	leaq	0(,%rbx,8), %r10
	shrq	$9, %r15
	addq	$7, %rbx
	xorl	%r13d, %r13d
	imulq	%r10, %r14
	addq	$7, %r15
	shrq	$3, %rbx
	xorl	%ebp, %ebp
	shrq	$3, %r15
	leaq	(%r15,%rbx), %rax
	leaq	208(%r11), %rbx
	movq	%rbx, %rdi
	movq	%rax, 24(%rsp)
	movq	%r11, %rbx
	leaq	44(%rsp), %r15
	movq	%r14, %r11
	movq	%r10, %r14
	jmp	.Lhrdbf_6313
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6327:
	imulq	%r9, %r12
	movq	24(%rsp), %r10
	subq	$8, %rsp
	leaq	(%rax,%r11), %r8
	pushq	%rbp
	addq	%r10, %r12
	pushq	%r12
	movq	%r11, 40(%rsp)
	pushq	%r8
	leaq	(%rax,%r13), %r8
	movq	%rcx, 40(%rsp)
	movq	%rdi, 32(%rsp)
	call .Lhrdbf_entry_hrcdx_open_tag.part.0
	movq	48(%rsp), %r11
	addq	$32, %rsp
	addq	%r12, %r11
	testl	%eax, %eax
	jne	.Lhrdbf_6306
	movq	(%rsp), %rdi
	addq	$1, %rbp
	addq	%r14, %r13
	movq	8(%rsp), %rcx
	addq	$208, %rdi
	cmpl	1872(%rbx), %ebp
	jnb	.Lhrdbf_6326
.Lhrdbf_6313:
	movq	%rbp, %rax
	movq	1880(%rbx), %rsi
	xorl	%r8d, %r8d
	movl	16(%rcx), %r9d
	salq	$4, %rax
	movq	1896(%rbx), %rdx
	movl	(%r15,%rax), %eax
	movzwl	12(%rsi,%rax), %r12d
	movq	1888(%rbx), %rax
	movq	$0, (%rdi)
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movl	$0, 24(%rdi)
	movw	%r8w, 32(%rdi)
	movl	$0, 28(%rdi)
	movl	$0, 204(%rdi)
	movl	$0, 200(%rdi)
	movl	$0, 128(%rdi)
	movl	$0, 44(%rdi)
	movq	$0, 36(%rdi)
	movq	$0, 48(%rdi)
	movq	$0, 56(%rdi)
	movq	$0, 144(%rdi)
	movq	$0, 136(%rdi)
	cmpb	$0, 40(%rcx)
	jne	.Lhrdbf_6327
.Lhrdbf_6312:
	movl	$1, %eax
.Lhrdbf_6306:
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
.Lhrdbf_6326:
	movq	%rbx, %r11
.Lhrdbf_6314:
	movl	1876(%r11), %edi
	leaq	(%rdi,%rdi,2), %rax
	leaq	(%rdi,%rax,4), %rcx
	salq	$4, %rcx
	leaq	(%r11,%rcx), %rax
	movq	208(%rax), %rdx
	movq	%rdx, (%r11)
	movq	216(%rax), %rdx
	movq	%rdx, 8(%r11)
	movq	224(%rax), %rdx
	movq	%rdx, 16(%r11)
	movl	232(%rax), %edx
	movl	%edx, 24(%r11)
	movl	236(%r11,%rcx), %edx
	movl	%edx, 28(%r11)
	movzwl	240(%rax), %edx
	movw	%dx, 32(%r11)
	movq	408(%rax), %rdx
	movq	%rdx, 200(%r11)
	movl	336(%rax), %edx
	movl	%edx, 128(%r11)
	movq	244(%r11,%rcx), %rdx
	movq	%rdx, 36(%r11)
	movl	252(%rax), %edx
	movq	256(%rax), %rax
	movl	%edx, 44(%r11)
	movq	264(%r11,%rcx), %xmm0
	movq	%rax, 48(%r11)
	leaq	64(%r11), %rax
	pshufd	$0xe5, %xmm0, %xmm1
	movd	%xmm1, %esi
	movq	%xmm0, 56(%r11)
	movq	%rsi, %rdx
	addq	%rax, %rsi
	testl	%edx, %edx
	je	.Lhrdbf_6311
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6317:
	movzbl	208(%rax,%rcx), %edx
	addq	$1, %rax
	movb	%dl, -1(%rax)
	cmpq	%rsi, %rax
	jne	.Lhrdbf_6317
.Lhrdbf_6311:
	leaq	(%rdi,%rdi,2), %rax
	leaq	(%rdi,%rax,4), %rax
	salq	$4, %rax
	movq	344(%r11,%rax), %rdx
	movq	352(%r11,%rax), %xmm0
	movq	%rdx, 136(%r11)
	pshufd	$0xe5, %xmm0, %xmm2
	movd	%xmm2, %edx
	movq	%xmm0, 144(%r11)
	testl	%edx, %edx
	je	.Lhrdbf_6316
	leaq	(%rdx,%rdx,2), %rdx
	leaq	360(%r11,%rcx), %rax
	movq	%r11, %r8
	leaq	(%r11,%rdx,2), %rcx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_6318:
	movzwl	(%rax), %edx
	addq	$6, %r8
	addq	$6, %rax
	movw	%dx, 146(%r8)
	movzwl	-4(%rax), %edx
	movw	%dx, 148(%r8)
	movzbl	-2(%rax), %edx
	movb	%dl, 150(%r8)
	cmpq	%r8, %rcx
	jne	.Lhrdbf_6318
.Lhrdbf_6316:
	xorl	%eax, %eax
	jmp	.Lhrdbf_6306
	.size	hrntx_file_read_cdx, .-hrntx_file_read_cdx
	.p2align 4
	.type	hrntx_file_cdx_replace, @function
hrntx_file_cdx_replace:
.Lhrdbf_entry_hrntx_file_cdx_replace:
	pushq	%r15
	pushq	%r14
	movq	%rcx, %r14
	movl	$240, %ecx
	pushq	%r13
	movl	%r8d, %r13d
	pushq	%r12
	movl	%r13d, %eax
	movq	%rsi, %r12
	pushq	%rbp
	sall	$10, %eax
	pushq	%rbx
	leal	1536(%rax), %r15d
	xorl	%eax, %eax
	subq	$2168, %rsp
	movl	16(%rsi), %r10d
	movq	%rdi, 16(%rsp)
	leaq	240(%rsp), %rdi
	rep stosq
	movq	%rdx, 24(%rsp)
	movl	%r13d, 12(%rsp)
	movl	%r9d, 72(%rsp)
	testl	%r13d, %r13d
	je	.Lhrdbf_6381
	leaq	28(%r14), %r8
	movq	%r15, %rbp
	xorl	%r9d, %r9d
	movl	$67108864, %r11d
.Lhrdbf_6335:
	movzwl	(%r8), %esi
	leal	-1(%rsi), %eax
	cmpl	$239, %eax
	ja	.Lhrdbf_6330
	testq	%r10, %r10
	je	.Lhrdbf_6382
	leal	6(%rsi), %ecx
	movl	$488, %eax
	xorl	%edx, %edx
	divl	%ecx
	xorl	%edx, %edx
	movl	%eax, %ecx
	leaq	-1(%r10,%rcx), %rax
	divq	%rcx
	movq	%rax, %rcx
	cmpq	$1, %rax
	jbe	.Lhrdbf_6445
	addl	$8, %esi
	movl	$500, %eax
	xorl	%edx, %edx
	divl	%esi
	movq	%rcx, %rsi
	movl	%eax, %ebx
	movq	%rcx, %rax
	leaq	-1(%rbx), %rdi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6334:
	addq	%rdi, %rax
	xorl	%edx, %edx
	divq	%rbx
	addq	%rax, %rsi
	cmpq	$1, %rax
	ja	.Lhrdbf_6334
	cmpq	$131072, %rsi
	jbe	.Lhrdbf_6446
.Lhrdbf_6330:
	movl	$4, %r8d
.Lhrdbf_6328:
	addq	$2168, %rsp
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
.Lhrdbf_6382:
	movl	$512, %esi
.Lhrdbf_6331:
	movq	%r11, %rax
	subq	%rsi, %rax
	cmpq	%rbp, %rax
	jb	.Lhrdbf_6330
	addq	$1, %r9
	addq	%rsi, %rbp
	addq	$208, %r8
	cmpq	%r13, %r9
	jne	.Lhrdbf_6335
.Lhrdbf_6329:
	addq	$1, %r10
	salq	$8, %r10
	cmpq	$67108864, %rbp
	ja	.Lhrdbf_6330
	movq	%r10, 32(%rsp)
	cmpq	$67108864, %r10
	ja	.Lhrdbf_6330
	movl	$9, %ebx
	movl	$34, %r10d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movq	$-1, %r8
	movq	%rbx, %rax
	movq	%rbp, %rsi
	movl	$3, %edx
	syscall
	movq	%rax, 48(%rsp)
	movq	%rax, %rcx
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_6336
	testq	%rcx, %rcx
	je	.Lhrdbf_6336
	movq	32(%rsp), %rsi
	movq	%rbx, %rax
	syscall
	movq	%rax, 56(%rsp)
	movq	%rax, %rcx
	addq	$4095, %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_6337
	testq	%rcx, %rcx
	je	.Lhrdbf_6337
	movl	12(%rsp), %eax
	subl	$1, %eax
	cmpl	$7, %eax
	ja	.Lhrdbf_6342
	cmpq	%r15, %rbp
	jb	.Lhrdbf_6342
	movq	16(%rsp), %rax
	leaq	-1(%r15), %rdx
	andl	$1, %edx
	movq	1880(%rax), %rax
	movzwl	16(%rax), %eax
	movw	%ax, 78(%rsp)
	movq	48(%rsp), %rax
	movb	$0, (%rax)
	movl	$1, %eax
	cmpq	%r15, %rax
	jnb	.Lhrdbf_6434
	testq	%rdx, %rdx
	je	.Lhrdbf_6443
	movq	48(%rsp), %rax
	movb	$0, 1(%rax)
	movl	$2, %eax
	cmpq	%r15, %rax
	jnb	.Lhrdbf_6434
.Lhrdbf_6443:
	movq	48(%rsp), %rdx
.Lhrdbf_6343:
	movb	$0, (%rdx,%rax)
	addq	$2, %rax
	movb	$0, -1(%rax,%rdx)
	cmpq	%r15, %rax
	jb	.Lhrdbf_6343
.Lhrdbf_6434:
	movzwl	30(%r14), %ecx
	xorl	%eax, %eax
	movzwl	28(%r14), %r9d
	pxor	%xmm0, %xmm0
	movl	$10, %edx
	movl	$1, %r8d
	addq	$4, %rcx
	salq	$4, %rcx
	addq	%r12, %rcx
	cmpw	$0, 78(%rsp)
	sete	%al
	pushq	%rax
	movq	56(%rsp), %rdi
	movq	32(%rsp), %rsi
	call .Lhrdbf_entry_hrcdx_seed_first
	leaq	1536(%rdi), %rdx
	leaq	1024(%rdi), %rax
	popq	%rbx
	movq	%rdx, %rdi
.Lhrdbf_6344:
	movups	%xmm0, (%rax)
	addq	$32, %rax
	movups	%xmm0, -16(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbf_6344
	movq	48(%rsp), %rdx
	movzbl	12(%rsp), %eax
	movq	%r14, 104(%rsp)
	movl	$3, %r10d
	movl	$1284, %r11d
	movd	.Lhrdbf_C4(%rip), %xmm5
	movq	%r13, 96(%rsp)
	movb	%al, 1026(%rdx)
	movq	.Lhrdbf_C202(%rip), %rax
	movw	%r10w, 1024(%rdx)
	movq	%rax, 1038(%rdx)
	movq	24(%rsp), %rax
	movw	%r11w, 1046(%rdx)
	subq	%rdx, %rax
	movb	$-1, 1035(%rdx)
	movq	$1536, 64(%rsp)
	leaq	-512(%rax), %r10
	movq	%rdx, %rax
	leaq	1048(%rdx), %rdx
	leaq	2560(%rax), %r11
	movq	$-256, -21(%rdx)
	movq	%rdx, 24(%rsp)
	movq	%rax, %rdx
	leaq	1048(%r13,%r13,4), %rax
	movq	%r11, %rbx
	addq	%rdx, %rax
	movq	%rbp, %r13
	movq	%r15, %r11
	movq	%r10, %rbp
	movq	%rax, 88(%rsp)
	movq	%rdi, %r15
.Lhrdbf_6359:
	leaq	-1024(%rbx), %rax
	movzwl	30(%r14), %esi
	pxor	%xmm0, %xmm0
	movq	%rax, %rdi
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_6345:
	movups	%xmm0, (%rax)
	addq	$32, %rax
	movups	%xmm0, -16(%rax)
	cmpq	%rbx, %rax
	jne	.Lhrdbf_6345
	movq	24(%rsp), %rcx
	movq	64(%rsp), %rax
	xorl	%r9d, %r9d
	movb	%ah, 1(%rcx)
	leaq	-10(%r15), %rax
	movb	$0, (%rcx)
	movw	%r9w, 2(%rcx)
	movq	%rax, 80(%rsp)
.Lhrdbf_6346:
	movzbl	-1014(%rbp,%rax), %edx
	addq	$1, %rax
	movb	%dl, -1(%rax)
	cmpq	%r15, %rax
	jne	.Lhrdbf_6346
	movzwl	%si, %eax
	xorl	%edx, %edx
	salq	$4, %rax
	addq	%r12, %rax
.Lhrdbf_6347:
	cmpb	$0, 64(%rax,%rdx)
	je	.Lhrdbf_6348
	addq	$1, %rdx
	cmpq	$11, %rdx
	jne	.Lhrdbf_6347
.Lhrdbf_6348:
	movzwl	28(%r14), %esi
	movzwl	.Lhrdbf_C10(%rip), %ecx
	movw	%si, 12(%rdi)
	movl	204(%r14), %esi
	movl	200(%r14), %r8d
	movb	$0, 503(%rdi)
	testl	%esi, %esi
	setne	%sil
	testl	%r8d, %r8d
	setne	%r9b
	xorl	%r9d, %esi
	cmpw	$0, 78(%rsp)
	movb	%sil, 502(%rdi)
	movw	%cx, -1010(%rbx)
	je	.Lhrdbf_6350
	movd	%xmm5, -1008(%rbx)
.Lhrdbf_6350:
	cmpl	$8, 128(%r14)
	je	.Lhrdbf_6351
	xorl	%esi, %esi
	testq	%rdx, %rdx
	je	.Lhrdbf_6353
.Lhrdbf_6352:
	movzbl	64(%rax,%rsi), %ecx
	movb	%cl, 512(%rdi,%rsi)
	addq	$1, %rsi
	cmpq	%rdx, %rsi
	jne	.Lhrdbf_6352
.Lhrdbf_6353:
	movzwl	.Lhrdbf_C6(%rip), %ecx
	leal	1(%rdx), %eax
	movq	%r14, %rsi
	movw	%ax, 504(%rdi)
	movw	%ax, -514(%rbx)
	movw	%cx, -518(%rbx)
	call .Lhrdbf_entry_hrcdx_options.isra.0
	movzwl	28(%r14), %r9d
	leal	-1(%r9), %eax
	cmpl	$239, %eax
	ja	.Lhrdbf_6440
	movl	16(%r12), %esi
	testq	%rsi, %rsi
	je	.Lhrdbf_6385
	leal	6(%r9), %edi
	movl	$488, %eax
	xorl	%edx, %edx
	divl	%edi
	xorl	%edx, %edx
	movl	%eax, %edi
	leaq	-1(%rsi,%rdi), %rax
	divq	%rdi
	movq	%rax, %rsi
	cmpq	$1, %rax
	jbe	.Lhrdbf_6357
	leal	8(%r9), %edi
	movl	$500, %eax
	xorl	%edx, %edx
	movq	%rsi, %rcx
	divl	%edi
	movl	%eax, %edi
	movq	%rsi, %rax
	leaq	-1(%rdi), %r9
.Lhrdbf_6358:
	addq	%r9, %rax
	xorl	%edx, %edx
	divq	%rdi
	addq	%rax, %rcx
	cmpq	$1, %rax
	ja	.Lhrdbf_6358
	cmpq	$131072, %rcx
	jbe	.Lhrdbf_6447
.Lhrdbf_6440:
	movq	%r13, %rbp
	movl	$11, %eax
	xorl	%edx, %edx
	movq	56(%rsp), %rdi
	movq	32(%rsp), %rsi
	syscall
.Lhrdbf_6341:
	movq	48(%rsp), %rdi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%rbp, %rsi
	syscall
	jmp	.Lhrdbf_6330
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6337:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	48(%rsp), %rdi
	movq	%rbp, %rsi
	syscall
.Lhrdbf_6336:
	movl	$8, %r8d
	jmp	.Lhrdbf_6328
.Lhrdbf_6381:
	movl	$1536, %ebp
	jmp	.Lhrdbf_6329
.Lhrdbf_6445:
	salq	$9, %rax
	movq	%rax, %rsi
.Lhrdbf_6333:
	testq	%rsi, %rsi
	jne	.Lhrdbf_6331
	jmp	.Lhrdbf_6330
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6342:
	movq	56(%rsp), %rdi
	movq	32(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	jmp	.Lhrdbf_6341
.Lhrdbf_6351:
	movl	144(%r14), %eax
	xorl	%edx, %edx
	testq	%rax, %rax
	je	.Lhrdbf_6353
.Lhrdbf_6354:
	movq	136(%r14), %rcx
	movzbl	(%rcx,%rdx), %ecx
	movb	%cl, 512(%rdi,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %rax
	jne	.Lhrdbf_6354
	jmp	.Lhrdbf_6353
.Lhrdbf_6385:
	movl	$512, %esi
.Lhrdbf_6356:
	movq	%r13, %rax
	subq	%r11, %rax
	cmpq	%rsi, %rax
	jb	.Lhrdbf_6440
	subq	$8, %rsp
	movq	%r11, %rdx
	movq	%r14, %rcx
	movq	%r12, %r8
	pushq	40(%rsp)
	movq	72(%rsp), %r9
	movq	80(%rsp), %rsi
	movq	64(%rsp), %rdi
	call .Lhrdbf_entry_hrcdx_build_tree
	popq	%rdx
	popq	%rcx
	movq	%rax, %r11
	leaq	-1(%rax), %rax
	cmpq	%r13, %rax
	jnb	.Lhrdbf_6440
	addq	$5, 24(%rsp)
	movq	88(%rsp), %rcx
	addq	$26, %rbp
	addq	$208, %r14
	movq	24(%rsp), %rax
	addq	$1024, %rbx
	addq	$1024, 64(%rsp)
	cmpq	%rcx, %rax
	je	.Lhrdbf_6448
	movq	80(%rsp), %r15
	jmp	.Lhrdbf_6359
.Lhrdbf_6448:
	movq	48(%rsp), %rcx
	movzbl	12(%rsp), %edx
	movq	%r15, %rax
	xorl	%ebx, %ebx
	movq	%r13, %rbp
	movq	104(%rsp), %r14
	movq	96(%rsp), %r13
	movq	%r11, %r15
	subq	%rcx, %rax
	leal	(%rdx,%rdx,4), %edx
	movq	56(%rsp), %rdi
	movq	32(%rsp), %rsi
	subl	%edx, %eax
	movq	%rbx, %rdx
	subw	$1058, %ax
	movw	%ax, 1036(%rcx)
	movl	$11, %eax
	syscall
	movl	$34, %r10d
	xorl	%r9d, %r9d
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movq	$-1, %r8
	movl	$9, %eax
	movl	$3, %edx
	syscall
	movq	%rax, 24(%rsp)
	cmpq	$-4095, %rax
	jnb	.Lhrdbf_6337
	xorl	%eax, %eax
	cmpq	$0, 24(%rsp)
	movq	48(%rsp), %rcx
	je	.Lhrdbf_6337
.Lhrdbf_6362:
	movzbl	(%rcx,%rax), %edx
	movq	24(%rsp), %rdi
	movb	%dl, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%r15, %rax
	jb	.Lhrdbf_6362
	movq	48(%rsp), %rdi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%rbp, %rsi
	syscall
	movl	16(%r12), %ebx
	movq	24(%rsp), %rdi
	leaq	112(%rsp), %rdx
	movq	%r15, %rsi
	leaq	7(%rbx), %rax
	shrq	$3, %rax
	leaq	(%rax,%rbx,8), %rbp
	movq	%r15, %rax
	shrq	$9, %rax
	addq	$7, %rax
	shrq	$3, %rax
	addq	%rax, %rbp
	imulq	%r13, %rbp
	call .Lhrdbf_entry_hrcdx_directory
	cmpl	%eax, 12(%rsp)
	jne	.Lhrdbf_6363
	leaq	124(%rsp), %rcx
	xorl	%eax, %eax
	xorl	%edx, %edx
.Lhrdbf_6364:
	movl	(%rcx), %esi
	movq	24(%rsp), %rdi
	addl	$1, %edx
	addq	$16, %rcx
	movzwl	12(%rdi,%rsi), %esi
	movl	12(%rsp), %edi
	imulq	%rbx, %rsi
	addq	%rsi, %rax
	cmpl	%edi, %edx
	jb	.Lhrdbf_6364
	addq	%rax, %rbp
.Lhrdbf_6363:
	cmpq	$67108864, %rbp
	ja	.Lhrdbf_6449
	xorl	%ebx, %ebx
	movl	$34, %r10d
	xorl	%r9d, %r9d
	movl	$9, %eax
	movq	$-1, %r8
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	movl	$3, %edx
	syscall
	movq	%rax, 48(%rsp)
	movq	%rax, %rcx
	addq	$4095, %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_6366
	testq	%rcx, %rcx
	je	.Lhrdbf_6366
	movl	12(%rsp), %eax
	movq	24(%rsp), %xmm1
	movq	%r12, %rsi
	leaq	240(%rsp), %rdi
	movq	%r15, 2136(%rsp)
	movl	%eax, 2112(%rsp)
	movl	72(%rsp), %eax
	movhps	48(%rsp), %xmm1
	movq	%rbp, 2144(%rsp)
	movl	%eax, 2116(%rsp)
	movaps	%xmm1, 32(%rsp)
	movups	%xmm1, 2120(%rsp)
	call .Lhrdbf_entry_hrntx_file_read_cdx
	movl	%eax, %r8d
	testl	%eax, %eax
	jne	.Lhrdbf_6450
	leaq	200(%r14), %rbx
	xorl	%r12d, %r12d
	leaq	448(%rsp), %r14
	jmp	.Lhrdbf_6370
.Lhrdbf_6369:
	addq	$208, %rbx
	addq	$208, %r14
	cmpq	%r13, %r12
	jnb	.Lhrdbf_6451
.Lhrdbf_6370:
	movl	(%rbx), %eax
	addq	$1, %r12
	testl	%eax, %eax
	je	.Lhrdbf_6369
	movl	$1, %esi
	movq	%r14, %rdi
	movl	%r8d, 24(%rsp)
	call .Lhrdbf_entry_hrntx_reverse_view
	movl	24(%rsp), %r8d
	jmp	.Lhrdbf_6369
.Lhrdbf_6366:
	movq	24(%rsp), %rdi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r15, %rsi
	syscall
	jmp	.Lhrdbf_6336
.Lhrdbf_6447:
	movq	%rcx, %rsi
.Lhrdbf_6357:
	salq	$9, %rsi
	jne	.Lhrdbf_6356
	jmp	.Lhrdbf_6440
.Lhrdbf_6446:
	salq	$9, %rsi
	jmp	.Lhrdbf_6333
.Lhrdbf_6451:
	movl	72(%rsp), %esi
	leaq	240(%rsp), %rax
	movq	%rax, %rdi
	addq	$1, %rsi
	imulq	$208, %rsi, %rsi
	addq	%rax, %rsi
	call .Lhrdbf_entry_hrntx_index_move
	movq	16(%rsp), %rax
	movq	1880(%rax), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_6371
	movq	1896(%rax), %rsi
	xorl	%edx, %edx
	movl	$11, %eax
	syscall
.Lhrdbf_6371:
	movq	16(%rsp), %rax
	movq	1888(%rax), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_6372
	movq	1904(%rax), %rsi
	xorl	%edx, %edx
	movl	$11, %eax
	syscall
.Lhrdbf_6372:
	movq	16(%rsp), %rax
	movl	12(%rsp), %ecx
	xorl	%esi, %esi
	xorl	%r9d, %r9d
	movdqa	32(%rsp), %xmm2
	leaq	600(%rsp), %r10
	leaq	512(%rsp), %r11
	movl	%ecx, 1872(%rax)
	movl	72(%rsp), %ecx
	movq	%r10, %rdx
	addq	$360, %rax
	movq	%r15, 1536(%rax)
	movq	%rbp, 1544(%rax)
	movl	%ecx, 1516(%rax)
	movl	$1, 1552(%rax)
	movups	%xmm2, 1520(%rax)
.Lhrdbf_6378:
	movq	-152(%rdx), %rcx
	movq	-96(%rdx), %xmm0
	movq	%rcx, -152(%rax)
	movq	-144(%rdx), %rcx
	pshufd	$0xe5, %xmm0, %xmm3
	movd	%xmm3, %edi
	movq	%rdi, %rbx
	movq	%xmm0, -96(%rax)
	addq	%rsi, %rdi
	movq	%rcx, -144(%rax)
	movq	-136(%rdx), %rcx
	movq	%rcx, -136(%rax)
	movl	-128(%rdx), %ecx
	movl	%ecx, -128(%rax)
	movl	-124(%rdx), %ecx
	movl	%ecx, -124(%rax)
	movzwl	-120(%rdx), %ecx
	movw	%cx, -120(%rax)
	movl	52(%rdx), %ecx
	movl	%ecx, 52(%rax)
	movl	48(%rdx), %ecx
	movl	%ecx, 48(%rax)
	movl	-24(%rdx), %ecx
	movl	%ecx, -24(%rax)
	movq	-116(%rdx), %rcx
	movq	%rcx, -116(%rax)
	movl	-108(%rdx), %ecx
	movl	%ecx, -108(%rax)
	movq	-104(%rdx), %rcx
	movq	%rcx, -104(%rax)
	movq	%rsi, %rcx
	testl	%ebx, %ebx
	je	.Lhrdbf_6377
.Lhrdbf_6376:
	movzbl	(%r11,%rcx), %ebx
	movq	16(%rsp), %r14
	movb	%bl, 272(%r14,%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rdi
	jne	.Lhrdbf_6376
.Lhrdbf_6377:
	movq	-16(%rdx), %rcx
	movq	-8(%rdx), %xmm0
	movq	%rcx, -16(%rax)
	pshufd	$0xe5, %xmm0, %xmm4
	movd	%xmm4, %ecx
	movq	%xmm0, -8(%rax)
	testl	%ecx, %ecx
	je	.Lhrdbf_6375
	leaq	(%r10,%rsi), %rdi
	leaq	(%rcx,%rcx,2), %rcx
	leaq	(%rdi,%rcx,2), %rbx
	movq	%rax, %rdi
	movq	%rdx, %rcx
.Lhrdbf_6380:
	movzwl	(%rcx), %ebp
	addq	$6, %rcx
	addq	$6, %rdi
	movw	%bp, -6(%rdi)
	movzwl	-4(%rcx), %ebp
	movw	%bp, -4(%rdi)
	movzbl	-2(%rcx), %ebp
	movb	%bpl, -2(%rdi)
	cmpq	%rbx, %rcx
	jne	.Lhrdbf_6380
.Lhrdbf_6375:
	addq	$1, %r9
	addq	$208, %rdx
	addq	$208, %rax
	addq	$208, %rsi
	cmpq	%r13, %r9
	jb	.Lhrdbf_6378
	movq	16(%rsp), %rdi
	leaq	240(%rsp), %rsi
	call .Lhrdbf_entry_hrntx_index_move
	jmp	.Lhrdbf_6328
.Lhrdbf_6450:
	movl	$11, %r8d
	movq	24(%rsp), %rdi
	movq	%r15, %rsi
	movq	%rbx, %rdx
	movq	%r8, %rax
	syscall
	movq	48(%rsp), %rdi
	movq	%r8, %rax
	movq	%rbp, %rsi
	syscall
	movl	$1, %r8d
	jmp	.Lhrdbf_6328
.Lhrdbf_6449:
	movq	24(%rsp), %rdi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r15, %rsi
	syscall
	jmp	.Lhrdbf_6330
	.size	hrntx_file_cdx_replace, .-hrntx_file_cdx_replace
	.section	.rodata
.Lhrdbf_C204:
	.string	".hr-last"
	.section	.rodata
	.align 8
.Lhrdbf_C205:
	.byte 104,98,99,58,32,67,68,88,32,114,101,116,105,114,101,109,101,110,116,32,99,108,101,97,110,117,112,32,102,97,105,108,101,100,59,32,98,97,99,107,117,112,32,114,101,116,97,105,110,101,100,10,0
	.align 8
.Lhrdbf_C206:
	.byte 104,98,99,58,32,67,68,88,32,114,101,116,105,114,101,109,101,110,116,32,114,111,108,108,98,97,99,107,32,102,97,105,108,101,100,59,32,98,97,99,107,117,112,32,114,101,116,97,105,110,101,100,10,0
	.align 8
.Lhrdbf_C207:
	.byte 104,98,99,58,32,67,68,88,32,114,101,116,105,114,101,109,101,110,116,32,114,111,108,108,98,97,99,107,32,99,108,101,97,110,117,112,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C208:
	.byte 104,98,99,58,32,67,68,88,32,114,101,116,105,114,101,109,101,110,116,32,104,101,97,100,101,114,32,114,111,108,108,98,97,99,107,32,102,97,105,108,101,100,59,32,105,110,100,101,120,32,114,101,115,116,111,114,101,100,10,0
	.align 8
.Lhrdbf_C209:
	.byte 104,98,99,58,32,114,101,116,105,114,101,100,32,67,68,88,32,115,110,97,112,115,104,111,116,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C210:
	.byte 104,98,99,58,32,105,110,100,101,120,32,114,101,116,105,114,101,109,101,110,116,32,99,108,101,97,110,117,112,32,102,97,105,108,101,100,59,32,98,97,99,107,117,112,32,114,101,116,97,105,110,101,100,10,0
	.align 8
.Lhrdbf_C211:
	.byte 104,98,99,58,32,114,101,116,105,114,101,100,32,105,110,100,101,120,32,115,110,97,112,115,104,111,116,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_app_orddestroy_internal, @function
hrdbf_app_orddestroy_internal:
.Lhrdbf_entry_hrdbf_app_orddestroy_internal:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$12488, %rsp
	movl	hrdbf_callback_mode(%rip), %r13d
	movl	hrdbf_wa_cur(%rip), %r12d
	movl	%r8d, 4(%rsp)
	testl	%r13d, %r13d
	jne	.Lhrdbf_6614
	imulq	$160912, %r12, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_6455
	movl	hrdbf_wa_tab+34028(%rax), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbf_6455
	movl	hrdbf_wa_tab+156356(%rax), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbf_6455
	movq	%rdi, %rbp
	movl	hrdbf_wa_tab+119464(%rax), %edi
	movq	%rsi, %rbx
	movq	%rdx, %rsi
	testl	%edi, %edi
	je	.Lhrdbf_6457
	leaq	-1(%rbx), %rax
	cmpq	$9, %rax
	ja	.Lhrdbf_6455
.Lhrdbf_6458:
	cmpq	$4091, %rcx
	ja	.Lhrdbf_6455
	xorl	%eax, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_6459:
	cmpb	$0, 0(%rbp,%rax)
	je	.Lhrdbf_6455
	addq	$1, %rax
	cmpq	%rbx, %rax
	jb	.Lhrdbf_6459
	testq	%rcx, %rcx
	je	.Lhrdbf_6545
	xorl	%eax, %eax
	jmp	.Lhrdbf_6461
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6616:
	leaq	1(%rax), %r14
	movb	%dl, 4288(%rsp,%rax)
	leaq	4288(%rsp), %r8
	cmpq	%r14, %rcx
	je	.Lhrdbf_6615
	movq	%r14, %rax
.Lhrdbf_6461:
	movzbl	(%rsi,%rax), %edx
	testb	%dl, %dl
	jne	.Lhrdbf_6616
	.p2align 4
	.p2align 3
.Lhrdbf_6455:
	xorl	%eax, %eax
.Lhrdbf_6452:
	addq	$12488, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6457:
	movl	4(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_6455
	leaq	-1(%rbx), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_6458
	jmp	.Lhrdbf_6455
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6615:
	movq	%r14, %r9
	xorl	%r10d, %r10d
	xorl	%edx, %edx
	jmp	.Lhrdbf_6463
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6618:
	cmpb	$47, %cl
	je	.Lhrdbf_6547
	cmpb	$46, %cl
	cmove	%rsi, %r9
.Lhrdbf_6462:
	cmpq	%rsi, %rax
	je	.Lhrdbf_6617
.Lhrdbf_6463:
	movzbl	(%r8,%rdx), %ecx
	movq	%rdx, %rsi
	addq	$1, %rdx
	cmpb	$92, %cl
	jne	.Lhrdbf_6618
.Lhrdbf_6547:
	movq	%r14, %r9
	movq	%rdx, %r10
	jmp	.Lhrdbf_6462
.Lhrdbf_6617:
	cmpq	%r10, %r14
	je	.Lhrdbf_6455
	cmpq	%r10, %r9
	je	.Lhrdbf_6455
	cmpq	%r9, %r14
	je	.Lhrdbf_6619
.Lhrdbf_6460:
	movb	$0, 4288(%rsp,%r14)
	imulq	$160912, %r12, %r11
	movl	hrdbf_wa_tab+119220(%r11), %eax
	testl	%eax, %eax
	je	.Lhrdbf_6455
	xorl	%r10d, %r10d
	movl	%r13d, 52(%rsp)
	movl	4(%rsp), %r15d
	movq	%r12, 56(%rsp)
	movl	%r10d, %r13d
	movq	%rbp, %r12
	movq	%r14, %r10
	movl	$0, 40(%rsp)
	movq	%rbx, %rbp
	movl	$0, 44(%rsp)
	movl	$0, 48(%rsp)
	jmp	.Lhrdbf_6477
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6468:
	movl	hrdbf_wa_tab+119220(%r11), %eax
	addl	$1, %r13d
	cmpl	%eax, %r13d
	jnb	.Lhrdbf_6613
.Lhrdbf_6477:
	testq	%r10, %r10
	jne	.Lhrdbf_6620
.Lhrdbf_6465:
	movl	%r13d, %eax
	movq	%rax, %rcx
	salq	$4, %rcx
	subq	%rax, %rcx
	salq	$7, %rcx
	movl	hrdbf_wa_tab+36140(%r11,%rcx), %r14d
	movl	%r14d, %eax
	orl	%r15d, %eax
	je	.Lhrdbf_6468
	xorl	%ebx, %ebx
	movl	%r15d, 32(%rsp)
	movq	%r12, %r15
	movq	%r10, 24(%rsp)
	movl	%ebx, %r12d
	movq	%r11, 8(%rsp)
	movq	%rcx, 16(%rsp)
	jmp	.Lhrdbf_6469
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6470:
	addl	$1, %r12d
.Lhrdbf_6469:
	movl	$1, %eax
	testl	%r14d, %r14d
	je	.Lhrdbf_6475
	movq	8(%rsp), %rax
	movq	16(%rsp), %rdi
	movl	hrdbf_wa_tab+36096(%rax,%rdi), %eax
.Lhrdbf_6475:
	cmpl	%eax, %r12d
	jnb	.Lhrdbf_6621
	leaq	192(%rsp), %rbx
	movl	%r12d, %esi
	movl	%r13d, %edi
	movq	%rbx, %rdx
	call .Lhrdbf_entry_hrdbf_app_order_name
	xorl	%edx, %edx
	cmpq	%rax, %rbp
	jne	.Lhrdbf_6470
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6471:
	movzbl	(%r15,%rdx), %eax
	leal	-97(%rax), %esi
	leal	-32(%rax), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %eax
	cmpb	%al, (%rbx,%rdx)
	jne	.Lhrdbf_6472
	addq	$1, %rdx
	cmpq	%rbp, %rdx
	jb	.Lhrdbf_6471
.Lhrdbf_6472:
	cmpq	%rbp, %rdx
	jne	.Lhrdbf_6470
	addl	$1, 40(%rsp)
	movl	%r12d, 44(%rsp)
	movl	%r13d, 48(%rsp)
	jmp	.Lhrdbf_6470
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6621:
	movq	%r15, %r12
	movq	24(%rsp), %r10
	movl	32(%rsp), %r15d
	movq	8(%rsp), %r11
	jmp	.Lhrdbf_6468
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6620:
	leaq	4288(%rsp), %rbx
.Lhrdbf_6466:
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_app_find_bag
	cmpl	%r13d, %eax
	je	.Lhrdbf_6465
	movl	hrdbf_wa_tab+119220(%r11), %eax
	addl	$1, %r13d
	cmpl	%eax, %r13d
	jb	.Lhrdbf_6466
.Lhrdbf_6613:
	cmpl	$1, 40(%rsp)
	movl	52(%rsp), %r13d
	movq	56(%rsp), %r12
	jne	.Lhrdbf_6455
	movl	48(%rsp), %ebp
	imulq	$160912, %r12, %rbx
	movl	4(%rsp), %r15d
	movq	%rbp, %rdx
	salq	$4, %rdx
	subq	%rbp, %rdx
	movq	%rdx, %rcx
	salq	$7, %rcx
	leaq	hrdbf_wa_tab+34224(%rbx,%rcx), %r14
	testl	%r15d, %r15d
	je	.Lhrdbf_6478
	leaq	hrdbf_wa_tab(%rbx,%rcx), %rdx
	movl	36140(%rdx), %ebp
	testl	%ebp, %ebp
	je	.Lhrdbf_6479
	cmpl	$1, 36096(%rdx)
	jne	.Lhrdbf_6455
.Lhrdbf_6479:
	movl	48(%rsp), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbf_6455
	imulq	$160912, %r12, %rdx
	leaq	123576(%rbx), %rcx
	leaq	hrdbf_wa_tab+123576(%rbx), %r8
	addq	$hrdbf_wa_tab, %rdx
	movl	156344(%rdx), %esi
	testl	%esi, %esi
	je	.Lhrdbf_6480
	subl	$1, %eax
	jne	.Lhrdbf_6455
	subl	$1, %esi
	jne	.Lhrdbf_6455
	movq	32960(%rdx), %rax
	movzbl	28(%rax), %ebx
	testb	$1, %bl
	je	.Lhrdbf_6455
	cmpl	$0, 36136(%rdx)
	jne	.Lhrdbf_6455
	movzbl	hrdbf_wa_tab(%rcx), %edx
	xorl	%eax, %eax
	testb	%dl, %dl
	je	.Lhrdbf_6485
	leaq	8384(%rsp), %r10
	jmp	.Lhrdbf_6487
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6622:
	cmpq	$4095, %rax
	je	.Lhrdbf_6455
.Lhrdbf_6487:
	movb	%dl, (%r10,%rax)
	movq	%rax, %rcx
	addq	$1, %rax
	movzbl	(%r8,%rax), %edx
	testb	%dl, %dl
	jne	.Lhrdbf_6622
	addq	$10, %rcx
	cmpq	$4096, %rcx
	ja	.Lhrdbf_6455
.Lhrdbf_6485:
	movl	$.Lhrdbf_C204, %edx
	subq	%rax, %rdx
	jmp	.Lhrdbf_6488
.Lhrdbf_6489:
	movb	%cl, 8384(%rsp,%rax)
	addq	$1, %rax
.Lhrdbf_6488:
	movzbl	(%rdx,%rax), %ecx
	testb	%cl, %cl
	jne	.Lhrdbf_6489
	cmpq	$0, 1880(%r14)
	movb	$0, 8384(%rsp,%rax)
	je	.Lhrdbf_6494
	xorl	%r10d, %r10d
	movl	$257, %ebp
	movq	$-100, %rdi
	movq	%r8, %rsi
.Lhrdbf_6492:
	movq	%rbp, %rax
	movl	$524290, %edx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6492
	movq	%rsi, %r8
	testq	%rax, %rax
	js	.Lhrdbf_6455
	movl	$74, %ebp
	xorl	%edx, %edx
	movq	%rax, %rdi
.Lhrdbf_6493:
	movq	%rbp, %rax
	movq	%rdx, %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6493
	movq	%rax, %r10
	movl	$3, %eax
	syscall
	orq	%rax, %r10
	js	.Lhrdbf_6455
.Lhrdbf_6494:
	leaq	8384(%rsp), %r9
	xorl	%edx, %edx
	movl	$86, %eax
	movq	%r8, %rdi
	movq	%r9, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_6455
	movl	$87, %r10d
	movq	%rdx, %rsi
	movq	%r10, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_6623
	movl	%ebx, %ebp
	leaq	64(%rsp), %rax
	movl	$18, %r12d
	movl	$1, %edx
	andl	$-2, %ebp
	movq	%rax, 8(%rsp)
	movb	%bpl, 64(%rsp)
.Lhrdbf_6496:
	movl	hrdbf_wa_cur(%rip), %eax
	movq	8(%rsp), %rsi
	movl	$28, %r10d
	imulq	$160912, %rax, %rax
	movq	hrdbf_wa_tab+34032(%rax), %rdi
	movq	%r12, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6496
	subq	$1, %rax
	je	.Lhrdbf_6624
.Lhrdbf_6500:
	movl	$86, %eax
	movq	%r9, %rdi
	movq	%r8, %rsi
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_6625
	xorl	%esi, %esi
	movl	$87, %eax
	movq	%rsi, %rdx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_6626
	movb	%bl, 64(%rsp)
	movl	$18, %r8d
	movl	$1, %edx
.Lhrdbf_6503:
	movl	hrdbf_wa_cur(%rip), %eax
	movq	8(%rsp), %rsi
	movl	$28, %r10d
	imulq	$160912, %rax, %rax
	movq	hrdbf_wa_tab+34032(%rax), %rdi
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6503
	xorl	%edx, %edx
	subq	$1, %rax
	movl	$74, %r8d
	jne	.Lhrdbf_6505
.Lhrdbf_6504:
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rdx, %rsi
	imulq	$160912, %rax, %rax
	movq	hrdbf_wa_tab+34032(%rax), %rdi
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6504
	testq	%rax, %rax
	je	.Lhrdbf_6455
.Lhrdbf_6505:
	movl	$.Lhrdbf_C208, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6478:
	leaq	hrdbf_wa_tab(%rbx,%rcx), %rax
	cmpl	$1, 36096(%rax)
	jbe	.Lhrdbf_6455
	movl	48(%rsp), %edi
	leaq	hrdbf_wa_tab(%rbx), %r11
	cmpl	%edi, hrdbf_wa_tab+119216(%rbx)
	je	.Lhrdbf_6627
.Lhrdbf_6525:
	movq	%rbp, %rax
	imulq	$160912, %r12, %rdx
	movq	%rcx, 24(%rsp)
	leaq	64(%rsp), %rcx
	salq	$4, %rax
	movq	%r11, 32(%rsp)
	subq	%rbp, %rax
	movq	%rcx, 8(%rsp)
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rax,%rdx), %r8
	movq	%rcx, %rdx
	movq	36120(%r8), %rsi
	movq	36104(%r8), %rdi
	movq	%r8, 16(%rsp)
	call .Lhrdbf_entry_hrcdx_directory
	movq	16(%rsp), %r8
	movq	24(%rsp), %rcx
	movq	32(%rsp), %r11
	movl	%eax, %r15d
	cmpl	36096(%r8), %eax
	jne	.Lhrdbf_6455
	movl	44(%rsp), %edi
	movl	$1, %eax
	testl	%edi, %edi
	cmovne	%edi, %eax
	cmpl	%r15d, %eax
	jnb	.Lhrdbf_6455
	movl	36100(%r8), %edx
	xorl	%eax, %eax
	cmpl	%edi, %edx
	je	.Lhrdbf_6528
	cmpl	%edx, %edi
	movl	%edx, %eax
	sbbl	$0, %eax
.Lhrdbf_6528:
	movq	%r14, 16(%rsp)
	leaq	(%rbx,%rcx), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	movl	%eax, 24(%rsp)
	leaq	74(%rsp), %rdi
	leaq	8384(%rsp), %r10
	movq	%rbx, 32(%rsp)
.Lhrdbf_6539:
	cmpl	%r8d, 44(%rsp)
	je	.Lhrdbf_6529
	cmpl	%r13d, %r8d
	jne	.Lhrdbf_6530
	movl	%r8d, %ebx
.Lhrdbf_6534:
	leaq	(%rbx,%rbx,2), %rax
	leaq	(%rbx,%rax,4), %rcx
	movq	hrdbf_wa_tab+34432(%rdx), %rax
	salq	$4, %rcx
	movq	%rax, 8384(%rsp,%rcx)
	movq	hrdbf_wa_tab+34440(%rdx), %rax
	movq	%rax, 8392(%rsp,%rcx)
	movq	hrdbf_wa_tab+34448(%rdx), %rax
	movq	%rax, 8400(%rsp,%rcx)
	movl	hrdbf_wa_tab+34456(%rdx), %eax
	movl	%eax, 8408(%rsp,%rcx)
	movl	hrdbf_wa_tab+34460(%rdx), %eax
	movl	%eax, 28(%r10,%rcx)
	movzwl	hrdbf_wa_tab+34464(%rdx), %eax
	movw	%ax, 8416(%rsp,%rcx)
	movl	hrdbf_wa_tab+34636(%rdx), %eax
	movl	%eax, 8588(%rsp,%rcx)
	movl	hrdbf_wa_tab+34632(%rdx), %eax
	movl	%eax, 8584(%rsp,%rcx)
	movl	hrdbf_wa_tab+34560(%rdx), %eax
	movl	%eax, 8512(%rsp,%rcx)
	movq	hrdbf_wa_tab+34468(%rdx), %rax
	movq	%rax, 36(%r10,%rcx)
	movl	hrdbf_wa_tab+34476(%rdx), %eax
	movq	hrdbf_wa_tab+34488(%rdx), %xmm0
	movl	%eax, 8428(%rsp,%rcx)
	movq	hrdbf_wa_tab+34480(%rdx), %rax
	pshufd	$0xe5, %xmm0, %xmm1
	movd	%xmm1, %esi
	movq	%rax, 8432(%rsp,%rcx)
	xorl	%eax, %eax
	movq	%xmm0, 56(%r10,%rcx)
	addq	%r10, %rcx
	testl	%esi, %esi
	je	.Lhrdbf_6532
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6537:
	movzbl	hrdbf_wa_tab+34496(%rdx,%rax), %r14d
	movb	%r14b, 64(%rcx,%rax)
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.Lhrdbf_6537
.Lhrdbf_6532:
	movq	hrdbf_wa_tab+34576(%rdx), %xmm0
	leaq	(%rbx,%rbx,2), %rax
	movq	hrdbf_wa_tab+34568(%rdx), %rcx
	leaq	(%rbx,%rax,4), %rax
	salq	$4, %rax
	pshufd	$0xe5, %xmm0, %xmm2
	movd	%xmm2, %esi
	movq	%rcx, 8520(%rsp,%rax)
	movq	%xmm0, 144(%r10,%rax)
	testl	%esi, %esi
	je	.Lhrdbf_6536
	addq	%r10, %rax
	leaq	(%rsi,%rsi,2), %rsi
	leaq	hrdbf_wa_tab+34584(%rdx), %rcx
	leaq	(%rax,%rsi,2), %rsi
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_6538:
	movzwl	(%rcx), %ebx
	addq	$6, %rax
	addq	$6, %rcx
	movw	%bx, 146(%rax)
	movzwl	-4(%rcx), %ebx
	movw	%bx, 148(%rax)
	movzbl	-2(%rcx), %ebx
	movb	%bl, 150(%rax)
	cmpq	%rsi, %rax
	jne	.Lhrdbf_6538
.Lhrdbf_6536:
	addl	$1, %r13d
.Lhrdbf_6529:
	leal	1(%r8), %eax
	addq	$208, %rdx
	subq	$16, %r9
	addq	$16, %rdi
	cmpl	%eax, %r15d
	je	.Lhrdbf_6628
	movl	%eax, %r8d
	jmp	.Lhrdbf_6539
.Lhrdbf_6530:
	movl	%r13d, %ebx
	leaq	-10(%rdi), %rax
	movq	%rbx, %rsi
	salq	$4, %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6533:
	movzbl	(%rax), %r14d
	leaq	(%rax,%r9), %rcx
	addq	$1, %rax
	movb	%r14b, (%rcx,%rsi)
	cmpq	%rdi, %rax
	jne	.Lhrdbf_6533
	jmp	.Lhrdbf_6534
.Lhrdbf_6619:
	movb	$46, 4288(%rsp,%r14)
	leaq	2(%rax), %r8
	leaq	3(%rax), %rsi
	testl	%edi, %edi
	je	.Lhrdbf_6549
	movl	$99, %ecx
	movl	$100, %edx
.Lhrdbf_6464:
	movb	%cl, 4288(%rsp,%r8)
	leaq	5(%rax), %r14
	movb	%dl, 4288(%rsp,%rsi)
	movb	$120, 4292(%rsp,%rax)
	jmp	.Lhrdbf_6460
.Lhrdbf_6545:
	xorl	%r14d, %r14d
	jmp	.Lhrdbf_6460
.Lhrdbf_6549:
	movl	$110, %ecx
	movl	$116, %edx
	jmp	.Lhrdbf_6464
.Lhrdbf_6627:
	movl	119236(%r11), %edx
	testl	%edx, %edx
	je	.Lhrdbf_6525
	movl	44(%rsp), %edi
	cmpl	%edi, 36100(%rax)
	sete	%al
	movzbl	%al, %eax
	movl	%eax, 4(%rsp)
	jmp	.Lhrdbf_6525
.Lhrdbf_6628:
	movq	16(%rsp), %r14
	movl	24(%rsp), %eax
	movq	%r10, %rcx
	movq	%r11, %rsi
	movq	8(%rsp), %rdx
	movq	32(%rsp), %rbx
	movl	%eax, %r9d
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrntx_file_cdx_replace
	testl	%eax, %eax
	jne	.Lhrdbf_6455
	movq	%rbp, %rax
	imulq	$160912, %r12, %rdx
	movl	44(%rsp), %r10d
	salq	$4, %rax
	subq	%rbp, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rax,%rdx), %r8
	movl	36096(%r8), %eax
	cmpl	%eax, %r10d
	jnb	.Lhrdbf_6540
	imulq	$8704, %rbp, %rax
	movl	%r10d, %edi
	leaq	49584(%rax,%rbx), %r9
.Lhrdbf_6542:
	movq	%rdi, %rdx
	salq	$4, %rdx
	addq	%rdi, %rdx
	leal	1(%r10), %edi
	movq	%rdi, %rax
	salq	$6, %rdx
	movq	%rdi, %r10
	salq	$4, %rax
	leaq	hrdbf_wa_tab(%r9,%rdx), %rdx
	addq	%rdi, %rax
	salq	$6, %rax
	leaq	hrdbf_wa_tab(%r9,%rax), %rax
	leaq	1088(%rax), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6541:
	movzbl	(%rax), %ecx
	addq	$1, %rax
	addq	$1, %rdx
	movb	%cl, -1(%rdx)
	cmpq	%rax, %rsi
	jne	.Lhrdbf_6541
	movl	36096(%r8), %eax
	cmpl	%eax, %r10d
	jb	.Lhrdbf_6542
.Lhrdbf_6540:
	movq	%rax, %rdx
	imulq	$160912, %r12, %r12
	salq	$4, %rdx
	addq	%rdx, %rax
	movq	%rbp, %rdx
	salq	$4, %rdx
	salq	$6, %rax
	addq	%rbp, %rdx
	addq	%r12, %rax
	salq	$9, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	movl	$0, 49600(%rax)
	movl	$0, 50144(%rax)
	movl	4(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_6543
	movq	$0, hrdbf_wa_tab+119236(%r12)
.Lhrdbf_6544:
	movl	$1, %eax
	jmp	.Lhrdbf_6452
.Lhrdbf_6543:
	movl	48(%rsp), %ebx
	cmpl	%ebx, hrdbf_wa_tab+119216(%r12)
	jne	.Lhrdbf_6544
	cmpl	$0, hrdbf_wa_tab+119236(%r12)
	je	.Lhrdbf_6544
	movq	hrdbf_wa_tab+24(%r12), %rdi
	call .Lhrdbf_entry_hrdbf_app_cursor_replant
	jmp	.Lhrdbf_6544
.Lhrdbf_6480:
	subl	$1, %eax
	jne	.Lhrdbf_6455
	cmpl	$0, 36136(%rdx)
	jne	.Lhrdbf_6455
	cmpq	$0, 36104(%rdx)
	je	.Lhrdbf_6455
	movzbl	hrdbf_wa_tab(%rcx), %edx
	xorl	%eax, %eax
	testb	%dl, %dl
	je	.Lhrdbf_6512
	leaq	8384(%rsp), %r10
	jmp	.Lhrdbf_6514
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6629:
	cmpq	$4095, %rax
	je	.Lhrdbf_6455
.Lhrdbf_6514:
	movb	%dl, (%r10,%rax)
	movq	%rax, %rcx
	addq	$1, %rax
	movzbl	(%r8,%rax), %edx
	testb	%dl, %dl
	jne	.Lhrdbf_6629
	addq	$10, %rcx
	cmpq	$4096, %rcx
	ja	.Lhrdbf_6455
.Lhrdbf_6512:
	movl	$.Lhrdbf_C204, %edx
	subq	%rax, %rdx
	jmp	.Lhrdbf_6515
.Lhrdbf_6516:
	movb	%cl, 8384(%rsp,%rax)
	addq	$1, %rax
.Lhrdbf_6515:
	movzbl	(%rdx,%rax), %ecx
	testb	%cl, %cl
	jne	.Lhrdbf_6516
	cmpq	$0, 1880(%r14)
	movb	$0, 8384(%rsp,%rax)
	je	.Lhrdbf_6521
	xorl	%r10d, %r10d
	movl	$257, %ebx
	movq	$-100, %rdi
	movq	%r8, %rsi
.Lhrdbf_6519:
	movq	%rbx, %rax
	movl	$524290, %edx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6519
	movq	%rsi, %r8
	testq	%rax, %rax
	js	.Lhrdbf_6455
	movl	$74, %ebx
	xorl	%edx, %edx
	movq	%rax, %rdi
.Lhrdbf_6520:
	movq	%rbx, %rax
	movq	%rdx, %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6520
	movq	%rax, %r10
	movl	$3, %eax
	syscall
	orq	%rax, %r10
	js	.Lhrdbf_6455
.Lhrdbf_6521:
	leaq	8384(%rsp), %r10
	xorl	%edx, %edx
	movl	$86, %eax
	movq	%r8, %rdi
	movq	%r10, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_6455
	movl	$87, %r9d
	movq	%rdx, %rsi
	movq	%r9, %rax
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_6522
	movq	%r9, %rax
	movq	%r10, %rdi
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_6455
	movl	$.Lhrdbf_C210, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_6614:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_6522:
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbf_6630
	movl	hrdbf_wa_cur(%rip), %eax
	movl	$8, %ecx
	imulq	$160912, %rax, %rdx
.Lhrdbf_6524:
	xorl	%esi, %esi
	addq	$1088, %rdx
	movl	%esi, hrdbf_wa_tab+48512(%rdx)
	movl	%esi, hrdbf_wa_tab+49056(%rdx)
	subl	$1, %ecx
	jne	.Lhrdbf_6524
	imulq	$160912, %rax, %rax
	xorl	%ecx, %ecx
	movb	$0, hrdbf_wa_tab+123576(%rax)
	movq	%rcx, hrdbf_wa_tab+119216(%rax)
	movq	%rcx, hrdbf_wa_tab+119224(%rax)
	movq	%rcx, hrdbf_wa_tab+119236(%rax)
	movl	$1, %eax
	jmp	.Lhrdbf_6452
.Lhrdbf_6623:
	movq	%r10, %rax
	movq	%r9, %rdi
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_6455
	movl	$.Lhrdbf_C205, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_6626:
	movl	$.Lhrdbf_C207, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_6625:
	movl	$.Lhrdbf_C206, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_6624:
	movl	$74, %r10d
	xorl	%edx, %edx
.Lhrdbf_6497:
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rdx, %rsi
	imulq	$160912, %rax, %rax
	movq	hrdbf_wa_tab+34032(%rax), %rdi
	movq	%r10, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6497
	testq	%rax, %rax
	jne	.Lhrdbf_6500
	movl	hrdbf_wa_cur(%rip), %ebx
	movq	%r14, %rdi
	imulq	$160912, %rbx, %r10
	movq	hrdbf_wa_tab+32960(%r10), %rax
	movb	%bpl, 28(%rax)
	call .Lhrdbf_entry_hrntx_file_close
	movl	$8, %edx
	movl	%eax, %ecx
	movq	%r10, %rax
	testl	%ecx, %ecx
	jne	.Lhrdbf_6631
.Lhrdbf_6507:
	xorl	%r10d, %r10d
	addq	$1088, %rax
	movl	%r10d, hrdbf_wa_tab+48512(%rax)
	movl	%r10d, hrdbf_wa_tab+49056(%rax)
	subl	$1, %edx
	jne	.Lhrdbf_6507
	imulq	$160912, %rbx, %rax
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	xorl	%r8d, %r8d
	movb	$0, hrdbf_wa_tab+123576(%rax)
	movq	%rdi, hrdbf_wa_tab+119216(%rax)
	movl	%r8d, hrdbf_wa_tab+156344(%rax)
	movq	%r9, hrdbf_wa_tab+119224(%rax)
	movq	%r9, hrdbf_wa_tab+119236(%rax)
	movl	$1, %eax
	jmp	.Lhrdbf_6452
.Lhrdbf_6630:
	movl	$.Lhrdbf_C211, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_6631:
	movl	$.Lhrdbf_C209, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_orddestroy_internal, .-hrdbf_app_orddestroy_internal
	.p2align 4
	.type	hrntx_file_cdx_membership, @function
hrntx_file_cdx_membership:
.Lhrdbf_entry_hrntx_file_cdx_membership:
	pushq	%r15
	pushq	%r14
	movq	%rsi, %r14
	pushq	%r13
	movl	%edx, %r13d
	pushq	%r12
	pushq	%rbp
	movl	%ecx, %ebp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$1816, %rsp
	movq	1896(%rdi), %rsi
	movq	1880(%rdi), %rdi
	leaq	16(%rsp), %r15
	movl	%r8d, 4(%rsp)
	movq	%r15, %rdx
	call .Lhrdbf_entry_hrcdx_directory
	testl	%eax, %eax
	je	.Lhrdbf_6635
	movl	%eax, %edi
	cmpl	%eax, 1872(%rbx)
	jne	.Lhrdbf_6635
	cmpl	%eax, %r13d
	jnb	.Lhrdbf_6635
	cmpl	%ebp, 16(%r14)
	jb	.Lhrdbf_6635
	leaq	144(%rsp), %rcx
	leaq	208(%rbx), %r8
	xorl	%r12d, %r12d
	.p2align 4
	.p2align 3
.Lhrdbf_6643:
	cmpl	$1, %edi
	movq	%r8, %rax
	cmove	%rbx, %rax
	movq	(%rax), %rdx
	movq	56(%rax), %xmm0
	movq	%rdx, (%rcx)
	movq	8(%rax), %rdx
	pshufd	$0xe5, %xmm0, %xmm1
	movd	%xmm1, %r9d
	movq	%xmm0, 56(%rcx)
	movq	%rdx, 8(%rcx)
	movq	16(%rax), %rdx
	movq	%rdx, 16(%rcx)
	movl	24(%rax), %edx
	movl	%edx, 24(%rcx)
	movl	28(%rax), %edx
	movl	%edx, 28(%rcx)
	movzwl	32(%rax), %edx
	movw	%dx, 32(%rcx)
	movl	204(%rax), %edx
	movl	%edx, 204(%rcx)
	movl	200(%rax), %edx
	movl	%edx, 200(%rcx)
	movl	128(%rax), %edx
	movl	%edx, 128(%rcx)
	movq	36(%rax), %rdx
	movq	%rdx, 36(%rcx)
	movl	44(%rax), %edx
	movl	%edx, 44(%rcx)
	movq	48(%rax), %rdx
	movq	%rdx, 48(%rcx)
	xorl	%edx, %edx
	testl	%r9d, %r9d
	je	.Lhrdbf_6642
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6641:
	movzbl	64(%rax,%rdx), %esi
	movb	%sil, 64(%rcx,%rdx)
	addq	$1, %rdx
	cmpq	%r9, %rdx
	jne	.Lhrdbf_6641
.Lhrdbf_6642:
	movq	144(%rax), %xmm0
	movq	136(%rax), %rdx
	pshufd	$0xe5, %xmm0, %xmm2
	movq	%rdx, 136(%rcx)
	movd	%xmm2, %edx
	movq	%xmm0, 144(%rcx)
	testl	%edx, %edx
	je	.Lhrdbf_6640
	leaq	(%rdx,%rdx,2), %rdx
	leaq	(%rax,%rdx,2), %r9
	movq	%rcx, %rdx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_6645:
	movzwl	152(%rax), %esi
	addq	$6, %rax
	addq	$6, %rdx
	movw	%si, 146(%rdx)
	movzwl	148(%rax), %esi
	movw	%si, 148(%rdx)
	movzbl	150(%rax), %esi
	movb	%sil, 150(%rdx)
	cmpq	%r9, %rax
	jne	.Lhrdbf_6645
.Lhrdbf_6640:
	addl	$1, %r12d
	addq	$208, %rcx
	addq	$208, %r8
	cmpl	%r12d, %edi
	jne	.Lhrdbf_6643
	leaq	0(%r13,%r13,2), %rax
	leaq	0(%r13,%rax,4), %rax
	salq	$4, %rax
	movl	184(%rsp,%rax), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_6635
	movzbl	4(%rsp), %edi
	movl	168(%rsp,%rax), %edx
	andl	$1, %edi
	testl	%edx, %edx
	je	.Lhrdbf_6646
	movq	160(%rsp,%rax), %rax
	movl	%edx, %r8d
	xorl	%edx, %edx
	leaq	(%rax,%r8,8), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6647:
	xorl	%ecx, %ecx
	cmpl	%ebp, (%rax)
	sete	%cl
	addq	$8, %rax
	orl	%ecx, %edx
	cmpq	%rax, %rsi
	jne	.Lhrdbf_6647
	xorl	$1, %edx
	andl	$1, %edx
	cmpb	%dil, %dl
	jne	.Lhrdbf_6635
	leaq	8(,%r8,8), %rax
	movq	%rax, 8(%rsp)
	cmpq	$67108864, %rax
	ja	.Lhrdbf_6635
.Lhrdbf_6649:
	movq	8(%rsp), %rsi
	movl	$34, %r10d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movq	$-1, %r8
	movl	$9, %eax
	movl	$3, %edx
	syscall
	movq	%rax, %r11
	movq	%rax, %r8
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_6635
	testq	%r11, %r11
	je	.Lhrdbf_6635
	leaq	0(%r13,%r13,2), %rax
	leaq	0(%r13,%rax,4), %rax
	salq	$4, %rax
	movl	168(%rsp,%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbf_6650
	movq	160(%rsp,%rax), %rax
	leaq	(%rax,%rdx,8), %rdi
	xorl	%edx, %edx
.Lhrdbf_6652:
	movl	(%rax), %ecx
	cmpl	%ebp, %ecx
	je	.Lhrdbf_6651
	movl	%edx, %esi
	addl	$1, %edx
	leaq	(%r8,%rsi,8), %rsi
	movl	%ecx, (%rsi)
	movl	$0, 4(%rsi)
.Lhrdbf_6651:
	addq	$8, %rax
	cmpq	%rdi, %rax
	jne	.Lhrdbf_6652
.Lhrdbf_6650:
	movl	4(%rsp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_6653
	movl	%edx, %eax
	addl	$1, %edx
	leaq	(%r11,%rax,8), %rax
	movl	%ebp, (%rax)
	movl	$0, 4(%rax)
.Lhrdbf_6653:
	leaq	0(%r13,%r13,2), %rax
	movl	%r12d, %r8d
	movq	%r14, %rsi
	movq	%rbx, %rdi
	leaq	0(%r13,%rax,4), %rax
	movl	1876(%rbx), %r9d
	leaq	144(%rsp), %rcx
	movq	%r11, %rbp
	salq	$4, %rax
	movl	%edx, 168(%rsp,%rax)
	movq	%r15, %rdx
	movq	%r11, 160(%rsp,%rax)
	call .Lhrdbf_entry_hrntx_file_cdx_replace
	movq	8(%rsp), %rsi
	xorl	%edx, %edx
	movq	%rbp, %rdi
	movl	%eax, %r8d
	movl	$11, %eax
	syscall
	xorl	%eax, %eax
	testl	%r8d, %r8d
	sete	%al
	jmp	.Lhrdbf_6632
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6635:
	xorl	%eax, %eax
.Lhrdbf_6632:
	addq	$1816, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_6646:
	movl	4(%rsp), %edx
	testl	%edx, %edx
	je	.Lhrdbf_6635
	movq	$8, 8(%rsp)
	jmp	.Lhrdbf_6649
	.size	hrntx_file_cdx_membership, .-hrntx_file_cdx_membership
	.p2align 4
	.type	hrntx_file_open, @function
hrntx_file_open:
.Lhrdbf_entry_hrntx_file_open:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	movq	%rdx, %r13
	pushq	%r12
	movl	%ecx, %r12d
	pushq	%rbp
	movq	%rdi, %rbp
	pushq	%rbx
	subq	$200, %rsp
	movq	%rsi, 8(%rsp)
	call .Lhrdbf_entry_hrntx_file_close
	movq	8(%rsp), %rsi
	testl	%eax, %eax
	jne	.Lhrdbf_6677
	movl	%r12d, 1916(%rbp)
	xorl	%r10d, %r10d
	movl	$257, %r8d
	movq	$-100, %rdi
	movl	$524288, %edx
	.p2align 4
	.p2align 3
.Lhrdbf_6676:
	movq	%r8, %rax
	syscall
	movq	%rax, %rbx
	cmpq	$-4, %rax
	je	.Lhrdbf_6676
	testq	%rax, %rax
	js	.Lhrdbf_6677
	movl	$8, %r8d
	xorl	%esi, %esi
	movq	%rbx, %rdi
	movl	$2, %edx
	movq	%r8, %rax
	syscall
	movq	%rax, %r14
	testq	%rax, %rax
	js	.Lhrdbf_6736
	leaq	-2048(%rax), %rax
	cmpq	$67106816, %rax
	ja	.Lhrdbf_6729
	cmpl	$1, %r12d
	movq	%r14, %rax
	sbbq	%rcx, %rcx
	cqto
	andl	$512, %ecx
	addq	$512, %rcx
	idivq	%rcx
	movq	%rdx, %r15
	testq	%rdx, %rdx
	jne	.Lhrdbf_6729
	movq	%r8, %rax
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_6686
	movq	%r14, 1896(%rbp)
	xorl	%r9d, %r9d
	movq	%r15, %rdi
	movq	%r14, %rsi
	movl	$34, %r10d
	movl	$9, %eax
	movl	$3, %edx
	movq	$-1, %r8
	syscall
	cmpq	$-4095, %rax
	jb	.Lhrdbf_6687
	movq	$0, 1880(%rbp)
.Lhrdbf_6688:
	movq	$0, 1896(%rbp)
.Lhrdbf_6730:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
	syscall
	movl	$8, %r10d
	testq	%rax, %rax
	jns	.Lhrdbf_6682
	.p2align 4
	.p2align 3
.Lhrdbf_6679:
	movl	$7, %r10d
	jmp	.Lhrdbf_6682
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6729:
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%rsi, %rdx
.Lhrdbf_6735:
	syscall
	movl	$1, %r10d
	testq	%rax, %rax
	js	.Lhrdbf_6679
.Lhrdbf_6682:
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_close
	testl	%eax, %eax
	je	.Lhrdbf_6673
.Lhrdbf_6677:
	movl	$7, %r10d
.Lhrdbf_6673:
	addq	$200, %rsp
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
.Lhrdbf_6736:
	movl	$3, %eax
	movq	%rsi, %rdx
	syscall
	movl	$7, %r10d
	jmp	.Lhrdbf_6682
.Lhrdbf_6686:
	movl	$3, %eax
	syscall
	jmp	.Lhrdbf_6679
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6687:
	movq	%rax, 1880(%rbp)
	movq	%rax, %rsi
	testq	%rax, %rax
	je	.Lhrdbf_6688
	movq	1896(%rbp), %rdx
	xorl	%r8d, %r8d
	testq	%rdx, %rdx
	jne	.Lhrdbf_6689
	jmp	.Lhrdbf_6690
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6737:
	movq	1880(%rbp), %rsi
.Lhrdbf_6689:
	addq	%r8, %rsi
	subq	%r8, %rdx
	xorl	%eax, %eax
	movq	%rbx, %rdi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6691
	testq	%rax, %rax
	jle	.Lhrdbf_6692
	addq	%rax, %r8
.Lhrdbf_6691:
	movq	1896(%rbp), %rdx
	cmpq	%rdx, %r8
	jb	.Lhrdbf_6737
.Lhrdbf_6690:
	leaq	63(%rsp), %rsi
	.p2align 4
	.p2align 3
.Lhrdbf_6693:
	xorl	%eax, %eax
	movq	%rbx, %rdi
	movl	$1, %edx
	syscall
	movq	%rax, %r14
	cmpq	$-4, %rax
	je	.Lhrdbf_6693
	testq	%rax, %rax
	jne	.Lhrdbf_6738
	movq	1896(%rbp), %rsi
	testl	%r12d, %r12d
	jne	.Lhrdbf_6739
	movl	16(%r13), %eax
	leaq	0(,%rax,8), %r14
	cmpq	$8388608, %rax
	ja	.Lhrdbf_6734
	shrq	$10, %rsi
	addq	$7, %rax
	leaq	7(%rsi), %r15
	shrq	$3, %rax
	shrq	$3, %r15
	addq	%rax, %r15
	movq	%r15, %r10
.Lhrdbf_6703:
	leaq	(%r10,%r14), %rsi
	movq	%rsi, 1904(%rbp)
	cmpq	$67108864, %rsi
	ja	.Lhrdbf_6734
	movl	$34, %r10d
	xorl	%r9d, %r9d
	movl	$9, %eax
	xorl	%edi, %edi
	movq	$-1, %r8
	movl	$3, %edx
	syscall
	cmpq	$-4095, %rax
	jb	.Lhrdbf_6705
	movq	$0, 1888(%rbp)
.Lhrdbf_6706:
	movq	$0, 1904(%rbp)
	jmp	.Lhrdbf_6730
.Lhrdbf_6738:
	xorl	%esi, %esi
	movl	$3, %eax
	movq	%rsi, %rdx
	syscall
	jmp	.Lhrdbf_6679
.Lhrdbf_6692:
	xorl	%esi, %esi
	movl	$3, %eax
	movq	%rsi, %rdx
	syscall
	jmp	.Lhrdbf_6679
.Lhrdbf_6734:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
	syscall
	movl	$4, %r10d
	testq	%rax, %rax
	jns	.Lhrdbf_6682
	jmp	.Lhrdbf_6679
.Lhrdbf_6739:
	movq	1880(%rbp), %rdi
	leaq	64(%rsp), %rdx
	call .Lhrdbf_entry_hrcdx_directory
	leaq	64(%rsp), %rdx
	testl	%eax, %eax
	movl	%eax, 1872(%rbp)
	je	.Lhrdbf_6740
	movl	16(%r13), %r9d
	movl	%eax, %ecx
	movq	%rcx, %r14
	imulq	%r9, %r14
	salq	$3, %r14
	cmpq	$67108864, %r14
	ja	.Lhrdbf_6734
	movq	1896(%rbp), %rsi
	movq	1880(%rbp), %rdi
	movl	%eax, 44(%rsp)
	leaq	7(%r9), %rax
	shrq	$3, %rax
	movq	%r9, 32(%rsp)
	movq	%rsi, %r15
	movq	%rcx, 24(%rsp)
	shrq	$9, %r15
	movq	%rdi, 8(%rsp)
	addq	$7, %r15
	shrq	$3, %r15
	addq	%rax, %r15
	movq	%r15, %r10
	imulq	%rcx, %r10
	movq	%r10, 16(%rsp)
	call .Lhrdbf_entry_hrcdx_directory
	movl	44(%rsp), %r8d
	movq	16(%rsp), %r10
	cmpl	%eax, %r8d
	jne	.Lhrdbf_6703
	movq	24(%rsp), %rcx
	leaq	76(%rsp), %rax
	movq	32(%rsp), %r9
	xorl	%esi, %esi
	movq	8(%rsp), %rdi
	salq	$4, %rcx
	addq	%rax, %rcx
.Lhrdbf_6702:
	movl	(%rax), %edx
	addq	$16, %rax
	movzwl	12(%rdi,%rdx), %edx
	imulq	%r9, %rdx
	addq	%rdx, %rsi
	cmpq	%rax, %rcx
	jne	.Lhrdbf_6702
	addq	%rsi, %r10
	jmp	.Lhrdbf_6703
.Lhrdbf_6705:
	movq	%rax, 1888(%rbp)
	testq	%rax, %rax
	je	.Lhrdbf_6706
	testl	%r12d, %r12d
	je	.Lhrdbf_6709
	movq	%r13, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrntx_file_read_cdx
	movl	%eax, %r10d
.Lhrdbf_6710:
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
	testl	%r10d, %r10d
	jne	.Lhrdbf_6711
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_6673
	jmp	.Lhrdbf_6679
.Lhrdbf_6709:
	addq	%rax, %r14
	movq	1896(%rbp), %rdx
	movq	%rax, %r8
	movq	%r13, %rcx
	movq	1880(%rbp), %rsi
	movl	16(%r13), %r9d
	pushq	%r15
	movq	%rbp, %rdi
	pushq	%r14
	call .Lhrdbf_entry_hrntx_open
	movl	%eax, %r10d
	popq	%rax
	popq	%rdx
	jmp	.Lhrdbf_6710
.Lhrdbf_6711:
	cmpl	$5, %r10d
	jne	.Lhrdbf_6735
	syscall
	movl	$3, %r10d
	testq	%rax, %rax
	jns	.Lhrdbf_6682
	jmp	.Lhrdbf_6679
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6740:
	movl	$3, %eax
	movq	%rbx, %rdi
	movq	%r14, %rsi
	movq	%r14, %rdx
	jmp	.Lhrdbf_6735
	.size	hrntx_file_open, .-hrntx_file_open
	.section	.rodata
.Lhrdbf_C212:
	.string	"table format not supported"
	.section	.rodata
	.align 8
.Lhrdbf_C213:
	.byte 104,98,99,58,32,68,66,70,32,102,105,108,101,110,97,109,101,32,108,101,110,103,116,104,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbf_C214:
	.byte 104,98,99,58,32,68,66,70,32,102,105,108,101,110,97,109,101,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.align 8
.Lhrdbf_C215:
	.byte 104,98,99,58,32,68,66,70,32,111,112,101,110,32,109,111,100,101,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbf_C216:
	.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,108,111,110,103,101,114,32,116,104,97,110,32,54,51,32,99,104,97,114,97,99,116,101,114,115,10,0
	.align 8
.Lhrdbf_C217:
	.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,97,108,114,101,97,100,121,32,105,110,32,117,115,101,32,98,121,32,97,110,111,116,104,101,114,32,111,112,101,110,32,119,111,114,107,97,114,101,97,10,0
	.section	.rodata
.Lhrdbf_C218:
	.string	"hbc: DBF open rejected: "
.Lhrdbf_C219:
	.byte 104,98,99,58,32,72,82,86,70,80,32,112,97,116,104,32,116,111,111,32,108,111,110,103,10,0
.Lhrdbf_C220:
	.string	"cdxntxidx"
	.section	.rodata
	.align 8
.Lhrdbf_C221:
	.byte 104,98,99,58,32,72,82,86,70,80,32,115,105,98,108,105,110,103,32,105,110,100,101,120,32,102,111,117,110,100,10,0
	.align 8
.Lhrdbf_C222:
	.byte 104,98,99,58,32,115,104,97,114,101,100,32,112,114,111,100,117,99,116,105,111,110,32,67,68,88,32,114,101,113,117,105,114,101,115,32,68,66,70,67,68,88,32,97,110,100,32,97,32,115,105,98,108,105,110,103,32,112,97,116,104,10,0
	.align 8
.Lhrdbf_C223:
	.byte 104,98,99,58,32,115,104,97,114,101,100,32,112,114,111,100,117,99,116,105,111,110,32,67,68,88,32,115,110,97,112,115,104,111,116,32,108,111,99,107,32,99,111,110,102,108,105,99,116,10,0
	.align 8
.Lhrdbf_C224:
	.byte 104,98,99,58,32,115,104,97,114,101,100,32,112,114,111,100,117,99,116,105,111,110,32,67,68,88,32,68,66,70,32,114,101,102,114,101,115,104,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C226:
	.byte 104,98,99,58,32,115,104,97,114,101,100,32,119,114,105,116,101,32,119,105,116,104,32,115,105,98,108,105,110,103,32,78,84,88,32,105,115,32,110,111,116,32,115,117,112,112,111,114,116,101,100,10,0
	.align 8
.Lhrdbf_C227:
	.byte 104,98,99,58,32,115,104,97,114,101,100,32,112,114,111,100,117,99,116,105,111,110,32,67,68,88,32,105,110,118,97,108,105,100,32,111,114,32,109,105,115,115,105,110,103,10,0
	.align 8
.Lhrdbf_C228:
	.byte 104,98,99,58,32,115,104,97,114,101,100,32,112,114,111,100,117,99,116,105,111,110,32,67,68,88,32,115,110,97,112,115,104,111,116,32,117,110,108,111,99,107,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C230:
	.byte 104,98,99,58,32,115,104,97,114,101,100,32,119,114,105,116,101,32,119,105,116,104,32,117,110,109,97,114,107,101,100,32,115,105,98,108,105,110,103,32,67,68,88,32,105,115,32,110,111,116,32,115,117,112,112,111,114,116,101,100,10,0
	.align 8
.Lhrdbf_C231:
	.byte 104,98,99,58,32,68,66,70,32,111,110,108,121,32,56,32,119,111,114,107,97,114,101,97,115,32,97,114,101,32,115,117,112,112,111,114,116,101,100,32,40,85,83,69,32,78,69,87,32,119,105,116,104,32,97,108,108,32,111,102,32,116,104,101,109,32,111,112,101,110,41,10,0
	.text
	.p2align 4
	.type	hrdbf_app_open_impl, @function
hrdbf_app_open_impl:
.Lhrdbf_entry_hrdbf_app_open_impl:
	pushq	%r15
	movq	%r8, %r15
	pushq	%r14
	pushq	%r13
	movq	%rdx, %r13
	pushq	%r12
	pushq	%rbp
	movq	%rdi, %rbp
	movq	%rsi, %rdi
	movq	%rcx, %rsi
	pushq	%rbx
	subq	$4200, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	movl	$0, hrdbf_neterr(%rip)
	movq	4256(%rsp), %r12
	movl	%eax, 28(%rsp)
	testq	%rdx, %rdx
	je	.Lhrdbf_6742
	movl	$hrdbf_wa_tab+40, %edx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6744:
	cmpb	$0, (%rdx)
	je	.Lhrdbf_6743
	addl	$1, %eax
	addq	$160912, %rdx
	cmpl	$8, %eax
	jne	.Lhrdbf_6744
	movl	$.Lhrdbf_C231, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6743:
	movl	%eax, hrdbf_wa_cur(%rip)
.Lhrdbf_6742:
	leaq	-1(%rdi), %rax
	cmpq	$4094, %rax
	ja	.Lhrdbf_6912
	xorl	%eax, %eax
	jmp	.Lhrdbf_6746
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6842:
	movq	%rbx, %rax
.Lhrdbf_6746:
	movzbl	0(%rbp,%rax), %edx
	testb	%dl, %dl
	je	.Lhrdbf_6913
	leaq	1(%rax), %rbx
	movb	%dl, 96(%rsp,%rax)
	cmpq	%rbx, %rdi
	jne	.Lhrdbf_6842
	movq	%rax, 16(%rsp)
	movq	%rsi, 8(%rsp)
	movq	%r9, (%rsp)
	movb	$0, 96(%rsp,%rdi)
	call .Lhrdbf_entry_hrdbf_app_clear_view
	xorl	%edi, %edi
	call .Lhrdbf_entry_hrdbf_app_close_orders
	movl	hrdbf_wa_cur(%rip), %r14d
	movq	8(%rsp), %rsi
	movq	(%rsp), %r9
	movq	16(%rsp), %rax
	imulq	$160912, %r14, %rdi
	leaq	hrdbf_wa_tab(%rdi), %rdx
	movq	$0, hrdbf_wa_tab+119232(%rdi)
	movl	$0, 156344(%rdx)
	movl	119216(%rdx), %ecx
	movq	$0, 119224(%rdx)
	salq	$12, %rcx
	movb	$0, hrdbf_wa_tab+123576(%rdi,%rcx)
	xorl	%ecx, %ecx
	testq	%rsi, %rsi
	setne	%cl
	cmpq	$3, %r15
	movl	%ecx, 119464(%rdx)
	ja	.Lhrdbf_6914
	xorl	%ecx, %ecx
	cmpq	$1, %r15
	seta	%cl
	movl	%ecx, 156356(%rdx)
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6750:
	movzbl	0(%rbp,%rdx), %r8d
	movq	%rdx, %rdi
	addq	$1, %rdx
	cmpb	$47, %r8b
	cmove	%rdx, %rcx
	cmpq	%rax, %rdi
	jne	.Lhrdbf_6750
	cmpq	%rbx, %rcx
	jnb	.Lhrdbf_6751
	movq	%rcx, %rdx
	jmp	.Lhrdbf_6753
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6845:
	movq	%rdi, %rdx
.Lhrdbf_6753:
	cmpb	$46, 0(%rbp,%rdx)
	leaq	1(%rdx), %rdi
	cmove	%rdx, %rbx
	cmpq	%rax, %rdx
	jne	.Lhrdbf_6845
	imulq	$160912, %r14, %rax
	movq	%rbx, hrdbf_wa_tab+123568(%rax)
	movl	$0, hrdbf_wa_tab+156348(%rax)
	testq	%rbx, %rbx
	je	.Lhrdbf_6754
.Lhrdbf_6840:
	imulq	$160912, %r14, %r10
	movq	%r14, %r8
	xorl	%eax, %eax
	salq	$12, %r8
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_6756:
	movzbl	0(%rbp,%rax), %edx
	leal	-97(%rdx), %r11d
	leal	-32(%rdx), %edi
	cmpb	$26, %r11b
	cmovb	%edi, %edx
	movb	%dl, hrdbf_wa_tab+119468(%r10,%rax)
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, hrdbf_app_data_stem(%r8,%rax)
	addq	$1, %rax
	cmpq	%rbx, %rax
	jne	.Lhrdbf_6756
	movq	%r14, %rax
	salq	$12, %rax
	movb	$0, hrdbf_app_data_stem(%rbx,%rax)
	testq	%r9, %r9
	je	.Lhrdbf_6915
.Lhrdbf_6758:
	xorl	%eax, %eax
	leaq	31(%rsp), %rdi
	testq	%r12, %r12
	jne	.Lhrdbf_6762
	jmp	.Lhrdbf_6760
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6764:
	cmpq	$63, %rax
	je	.Lhrdbf_6765
.Lhrdbf_6762:
	movzbl	(%r9,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r8b
	cmovb	%ecx, %edx
	movb	%dl, (%rdi,%rax)
	cmpq	%rax, %r12
	jne	.Lhrdbf_6764
.Lhrdbf_6759:
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_6772
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6768:
	addq	$1, %rcx
	addq	$160912, %rdx
	cmpq	$8, %rcx
	je	.Lhrdbf_6916
.Lhrdbf_6772:
	cmpq	%r14, %rcx
	je	.Lhrdbf_6768
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.Lhrdbf_6768
	cmpq	%r12, hrdbf_wa_tab+156424(%rdx)
	jne	.Lhrdbf_6768
	testq	%r12, %r12
	je	.Lhrdbf_6769
	xorl	%eax, %eax
	leaq	32(%rsp), %rdi
	jmp	.Lhrdbf_6771
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6917:
	addq	$1, %rax
	cmpq	%rax, %r12
	je	.Lhrdbf_6769
.Lhrdbf_6771:
	movzbl	(%rdi,%rax), %r11d
	cmpb	%r11b, hrdbf_wa_tab+156360(%rdx,%rax)
	je	.Lhrdbf_6917
	cmpq	%r12, %rax
	jne	.Lhrdbf_6768
.Lhrdbf_6769:
	movl	$.Lhrdbf_C217, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6916:
	testq	%r12, %r12
	je	.Lhrdbf_6777
	imulq	$160912, %r14, %rcx
	xorl	%eax, %eax
	leaq	32(%rsp), %rbp
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6776:
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+156360(%rcx,%rax)
	addq	$1, %rax
	cmpq	%rax, %r12
	jne	.Lhrdbf_6776
.Lhrdbf_6777:
	imulq	$160912, %r14, %rbp
	leaq	hrdbf_wa_tab(%rbp), %rdi
	movq	%r12, 156424(%rdi)
	cmpq	$3, %rsi
	je	.Lhrdbf_6918
	movl	%r15d, %edx
	leaq	96(%rsp), %rsi
	movq	%rdi, (%rsp)
	call .Lhrdbf_entry_hrdbf_file_open
	movq	(%rsp), %rdi
	testl	%eax, %eax
	jne	.Lhrdbf_6835
	movq	%r14, %rax
	salq	$12, %rax
	movb	$0, hrdbf_app_struct_path(%rax)
	cmpq	$1, %r15
	jbe	.Lhrdbf_6817
	movq	32960(%rdi), %rax
	testb	$1, 28(%rax)
	je	.Lhrdbf_6800
	movl	119464(%rdi), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbf_6801
	leaq	4(%rbx), %r8
	cmpq	$4095, %r8
	ja	.Lhrdbf_6801
	pxor	%xmm0, %xmm0
	movdqa	.Lhrdbf_C128(%rip), %xmm1
	leaq	32(%rsp), %rbp
	movq	34032(%rdi), %rdi
	movaps	%xmm0, 32(%rsp)
	movl	$72, %r9d
	movl	$37, %esi
	movq	%rbp, %rdx
	movaps	%xmm0, 48(%rsp)
	movups	%xmm1, 40(%rsp)
.Lhrdbf_6804:
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6804
	movq	%rdx, %rbp
	testq	%rax, %rax
	js	.Lhrdbf_6919
	movl	hrdbf_wa_cur(%rip), %r12d
	movq	%r8, (%rsp)
	imulq	$160912, %r12, %r14
	leaq	hrdbf_wa_tab(%r14), %r13
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrdbf_file_refresh_locked
	movq	(%rsp), %r8
	testl	%eax, %eax
	jne	.Lhrdbf_6920
	movl	$2020896302, 96(%rsp,%rbx)
	leaq	1(%rbx), %rax
	movb	$0, 96(%rsp,%r8)
	cmpq	$3, %r15
	je	.Lhrdbf_6921
	movl	$25699, %eax
	movl	$1, %ecx
	leaq	96(%rsp), %rsi
	movw	%ax, 97(%rsp,%rbx)
	movl	119216(%r13), %edx
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	movq	%r13, %rdx
	salq	$7, %rax
	leaq	hrdbf_wa_tab+34224(%r14,%rax), %rdi
	call .Lhrdbf_entry_hrntx_file_open
	testl	%eax, %eax
	je	.Lhrdbf_6832
	pxor	%xmm0, %xmm0
	movl	$37, %esi
	movl	$2, %r10d
	movdqa	.Lhrdbf_C128(%rip), %xmm2
	movaps	%xmm0, 32(%rsp)
	movq	34032(%r13), %rdi
	movl	$72, %r8d
	movq	%rbp, %rdx
	movl	$4, 156344(%r13)
	movw	%r10w, 32(%rsp)
	movaps	%xmm0, 48(%rsp)
	movups	%xmm2, 40(%rsp)
.Lhrdbf_6813:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6813
.Lhrdbf_6908:
	testq	%rax, %rax
	jns	.Lhrdbf_6798
	movl	$.Lhrdbf_C228, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6918:
	movl	$4, %edx
	leaq	96(%rsp), %rsi
	call .Lhrdbf_entry_hrdbf_file_open
	testl	%eax, %eax
	je	.Lhrdbf_6922
.Lhrdbf_6835:
	testq	%r13, %r13
	je	.Lhrdbf_6778
	testb	$1, 4264(%rsp)
	je	.Lhrdbf_6778
	movl	hrdbf_open_conflict(%rip), %ebx
	testl	%ebx, %ebx
	je	.Lhrdbf_6778
	imulq	$160912, %r14, %rax
	movl	$1, hrdbf_neterr(%rip)
	movl	$0, hrdbf_wa_tab+156356(%rax)
	movq	$0, hrdbf_wa_tab+156424(%rax)
	movl	28(%rsp), %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	xorl	%eax, %eax
.Lhrdbf_6741:
	addq	$4200, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_6915:
	cmpq	%rbx, %rcx
	jnb	.Lhrdbf_6760
	movq	%rbx, %r12
	leaq	31(%rsp), %rdi
	leaq	0(%rbp,%rcx), %r9
	xorl	%eax, %eax
	subq	%rcx, %r12
	jmp	.Lhrdbf_6761
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6767:
	cmpq	$63, %rax
	je	.Lhrdbf_6765
.Lhrdbf_6761:
	movzbl	(%r9,%rax), %edx
	addq	$1, %rax
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %ecx
	cmpb	$26, %r8b
	cmovb	%ecx, %edx
	movb	%dl, (%rdi,%rax)
	cmpq	%r12, %rax
	jne	.Lhrdbf_6767
	jmp	.Lhrdbf_6759
.Lhrdbf_6765:
	movl	$.Lhrdbf_C216, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_6922:
	salq	$12, %r14
	leaq	4(%rbx), %rax
	movb	$0, hrdbf_app_struct_path(%r14)
	cmpq	$4095, %rax
	ja	.Lhrdbf_6923
	movb	$46, 96(%rsp,%rbx)
	xorl	%r12d, %r12d
	movl	$99, %ecx
	movl	$257, %r9d
	movb	$0, 96(%rsp,%rax)
	leaq	96(%rsp), %rax
	movl	$524288, %edx
	movq	$-100, %rdi
	addq	%rax, %rbx
.Lhrdbf_6786:
	movl	%r12d, %ebp
	xorl	%r8d, %r8d
	.p2align 4
	.p2align 3
.Lhrdbf_6799:
	xorl	%eax, %eax
	btl	%eax, %r8d
	jnc	.Lhrdbf_6787
.Lhrdbf_6925:
	leal	-97(%rcx), %r10d
	leal	-32(%rcx), %esi
	cmpb	$26, %r10b
	cmovb	%esi, %ecx
.Lhrdbf_6787:
	movb	%cl, 1(%rbx,%rax)
	addq	$1, %rax
	cmpq	$3, %rax
	je	.Lhrdbf_6924
.Lhrdbf_6789:
	leal	0(%rbp,%rax), %ecx
	btl	%eax, %r8d
	movzbl	.Lhrdbf_C220(%rcx), %ecx
	jc	.Lhrdbf_6925
	movb	%cl, 1(%rbx,%rax)
	addq	$1, %rax
	cmpq	$3, %rax
	jne	.Lhrdbf_6789
.Lhrdbf_6924:
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.Lhrdbf_6790:
	movq	%r9, %rax
	leaq	96(%rsp), %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6790
	cmpq	$-2, %rax
	je	.Lhrdbf_6849
	cmpq	$-20, %rax
	je	.Lhrdbf_6849
	movq	%rax, %r8
	testq	%rax, %rax
	js	.Lhrdbf_6795
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
	syscall
.Lhrdbf_6795:
	movl	$.Lhrdbf_C221, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6800:
	cmpq	$3, %r15
	je	.Lhrdbf_6926
.Lhrdbf_6817:
	imulq	$160912, %r14, %rax
	movl	hrdbf_wa_tab+119464(%rax), %esi
	testl	%esi, %esi
	je	.Lhrdbf_6798
	leaq	4(%rbx), %rbp
	cmpq	$4095, %rbp
	ja	.Lhrdbf_6798
	leaq	2(%rbx), %rdx
	leaq	3(%rbx), %rax
	leaq	1(%rbx), %r9
.Lhrdbf_6824:
	movb	$46, 96(%rsp,%rbx)
	salq	$12, %r14
	movb	$99, 96(%rsp,%r9)
	movb	$100, 96(%rsp,%rdx)
	movb	$120, 96(%rsp,%rax)
	xorl	%eax, %eax
	movb	$0, 96(%rsp,%rbp)
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6825:
	movzbl	96(%rsp,%rax), %edx
	movb	%dl, hrdbf_app_struct_path(%r14,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %rbp
	jne	.Lhrdbf_6825
	xorl	%r10d, %r10d
	movl	$257, %r9d
	movl	$524288, %edx
	movq	$-100, %rdi
	.p2align 4
	.p2align 3
.Lhrdbf_6826:
	movq	%r9, %rax
	leaq	96(%rsp), %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6826
	movq	%rax, %r8
	cmpq	$-2, %rax
	je	.Lhrdbf_6798
	cmpq	$-20, %rax
	je	.Lhrdbf_6798
	testq	%rax, %rax
	js	.Lhrdbf_6827
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
	syscall
.Lhrdbf_6827:
	movl	hrdbf_wa_cur(%rip), %r12d
	imulq	$160912, %r12, %r12
	movl	hrdbf_wa_tab+156356(%r12), %ecx
	leaq	hrdbf_wa_tab(%r12), %rbx
	testl	%ecx, %ecx
	je	.Lhrdbf_6828
	movl	$4, 156344(%rbx)
	.p2align 4
	.p2align 3
.Lhrdbf_6798:
	movl	$1, %eax
	jmp	.Lhrdbf_6741
.Lhrdbf_6801:
	cmpq	$2, %r15
	jne	.Lhrdbf_6803
	imulq	$160912, %r14, %r14
	movl	$4, hrdbf_wa_tab+156344(%r14)
	jmp	.Lhrdbf_6798
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6849:
	addl	$1, %r8d
	cmpl	$8, %r8d
	je	.Lhrdbf_6927
	movzbl	.Lhrdbf_C220(%r12), %ecx
	jmp	.Lhrdbf_6799
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6927:
	addq	$3, %r12
	cmpq	$9, %r12
	je	.Lhrdbf_6798
	movzbl	.Lhrdbf_C220(%r12), %ecx
	jmp	.Lhrdbf_6786
.Lhrdbf_6751:
	imulq	$160912, %r14, %rax
	movq	%rbx, hrdbf_wa_tab+123568(%rax)
	movl	$0, hrdbf_wa_tab+156348(%rax)
	jmp	.Lhrdbf_6840
.Lhrdbf_6754:
	movq	%r14, %rax
	salq	$12, %rax
	movb	$0, hrdbf_app_data_stem(%rax)
	testq	%r9, %r9
	jne	.Lhrdbf_6758
.Lhrdbf_6760:
	xorl	%r12d, %r12d
	jmp	.Lhrdbf_6759
.Lhrdbf_6926:
	leaq	4(%rbx), %rbp
	cmpq	$4095, %rbp
	ja	.Lhrdbf_6798
	movl	$2020896302, 96(%rsp,%rbx)
	leaq	1(%rbx), %r9
	xorl	%r10d, %r10d
	movl	$257, %r12d
	movb	$0, 96(%rsp,%rbp)
	movq	$-100, %rdi
	movl	$524288, %edx
.Lhrdbf_6818:
	movq	%r12, %rax
	leaq	96(%rsp), %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6818
	movq	%rax, %r8
	cmpq	$-2, %rax
	je	.Lhrdbf_6819
	cmpq	$-20, %rax
	je	.Lhrdbf_6819
.Lhrdbf_6910:
	testq	%r8, %r8
	js	.Lhrdbf_6811
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
	syscall
.Lhrdbf_6811:
	movl	$.Lhrdbf_C226, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6819:
	movl	$25699, %r8d
	xorl	%r10d, %r10d
	movl	$257, %r12d
	movq	$-100, %rdi
	movw	%r8w, 96(%rsp,%r9)
	movl	$524288, %edx
.Lhrdbf_6821:
	movq	%r12, %rax
	leaq	96(%rsp), %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6821
	movq	%rax, %r8
	cmpq	$-2, %rax
	je	.Lhrdbf_6822
	cmpq	$-20, %rax
	je	.Lhrdbf_6822
	testq	%rax, %rax
	js	.Lhrdbf_6823
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
	syscall
.Lhrdbf_6823:
	movl	$.Lhrdbf_C230, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6822:
	movl	hrdbf_wa_cur(%rip), %r14d
	imulq	$160912, %r14, %rax
	movl	hrdbf_wa_tab+119464(%rax), %edi
	testl	%edi, %edi
	je	.Lhrdbf_6798
	leaq	2(%rbx), %rdx
	leaq	3(%rbx), %rax
	jmp	.Lhrdbf_6824
.Lhrdbf_6832:
	imulq	$160912, %r12, %rax
	movq	%r12, %rsi
	addq	$5, %rbx
	salq	$12, %rsi
	movl	hrdbf_wa_tab+119216(%rax), %edx
	salq	$12, %rdx
	addq	%rax, %rdx
	xorl	%eax, %eax
.Lhrdbf_6812:
	movzbl	96(%rsp,%rax), %ecx
	movb	%cl, hrdbf_app_struct_path(%rsi,%rax)
	movb	%cl, hrdbf_wa_tab+123576(%rdx,%rax)
	addq	$1, %rax
	cmpq	%rbx, %rax
	jne	.Lhrdbf_6812
	imulq	$160912, %r12, %rax
	pxor	%xmm0, %xmm0
	movl	$2, %r9d
	movdqa	.Lhrdbf_C128(%rip), %xmm3
	movaps	%xmm0, 32(%rsp)
	movq	34032(%r13), %rdi
	movl	$72, %r8d
	movq	%rbp, %rdx
	movw	%r9w, 32(%rsp)
	movl	$37, %esi
	movl	$1, hrdbf_wa_tab+156344(%rax)
	movl	$1, hrdbf_wa_tab+119220(%rax)
	movaps	%xmm0, 48(%rsp)
	movups	%xmm3, 40(%rsp)
.Lhrdbf_6815:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6815
	jmp	.Lhrdbf_6908
.Lhrdbf_6828:
	movl	119216(%rbx), %edx
	movl	$1, %ecx
	leaq	96(%rsp), %rsi
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	movq	%rbx, %rdx
	salq	$7, %rax
	leaq	hrdbf_wa_tab+34224(%r12,%rax), %rdi
	call .Lhrdbf_entry_hrntx_file_open
	testl	%eax, %eax
	jne	.Lhrdbf_6829
	movl	119216(%rbx), %edx
	xorl	%eax, %eax
	movl	$1, 156344(%rbx)
	movl	$1, 119220(%rbx)
	salq	$12, %rdx
	addq	%r12, %rdx
.Lhrdbf_6830:
	movzbl	96(%rsp,%rax), %ecx
	movb	%cl, hrdbf_wa_tab+123576(%rdx,%rax)
	movq	%rax, %rcx
	addq	$1, %rax
	cmpq	%rcx, %rbp
	jne	.Lhrdbf_6830
	jmp	.Lhrdbf_6798
.Lhrdbf_6913:
	movl	$.Lhrdbf_C214, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_6921:
	xorl	%r10d, %r10d
	movl	$257, %r9d
	movl	$524288, %edx
	movq	%rax, %r8
	movq	$-100, %rdi
.Lhrdbf_6808:
	movq	%r9, %rax
	leaq	96(%rsp), %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_6808
	movq	%rax, %rsi
	movq	%r8, %rax
	movq	%rsi, %r8
	cmpq	$-2, %rsi
	je	.Lhrdbf_6809
	cmpq	$-20, %rsi
	jne	.Lhrdbf_6910
.Lhrdbf_6809:
	movl	hrdbf_wa_cur(%rip), %r12d
	movl	$25699, %edx
	leaq	96(%rsp), %rsi
	movw	%dx, 96(%rsp,%rax)
	imulq	$160912, %r12, %rdx
	movl	hrdbf_wa_tab+119216(%rdx), %ecx
	leaq	hrdbf_wa_tab(%rdx), %r13
	movq	%rcx, %rax
	salq	$4, %rax
	subq	%rcx, %rax
	movl	$1, %ecx
	salq	$7, %rax
	leaq	hrdbf_wa_tab+34224(%rdx,%rax), %rdi
	movq	%r13, %rdx
	call .Lhrdbf_entry_hrntx_file_open
	testl	%eax, %eax
	je	.Lhrdbf_6832
	movl	$.Lhrdbf_C227, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6829:
	movl	$3, 156344(%rbx)
	jmp	.Lhrdbf_6798
.Lhrdbf_6920:
	movl	$.Lhrdbf_C224, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_6923:
	movl	$.Lhrdbf_C219, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_6778:
	imulq	$160912, %r14, %r14
	leaq	hrdbf_wa_tab+32800(%rbp), %r8
	cmpb	$0, hrdbf_wa_tab+34057(%r14)
	je	.Lhrdbf_6781
	leaq	hrdbf_wa_tab+34057(%rbp), %r8
.Lhrdbf_6781:
	cmpb	$0, (%r8)
	jne	.Lhrdbf_6782
	subl	$2, %eax
	movl	$.Lhrdbf_C212, %r8d
	cmpl	$6, %eax
	ja	.Lhrdbf_6782
	movq	hrdbf_local_CSWTCH.2194(,%rax,8), %r8
.Lhrdbf_6782:
	xorl	%edx, %edx
.Lhrdbf_6783:
	addq	$1, %rdx
	cmpb	$0, .Lhrdbf_C218(%rdx)
	jne	.Lhrdbf_6783
	movl	$1, %eax
	movl	$2, %edi
	movl	$.Lhrdbf_C218, %esi
	syscall
	xorl	%edx, %edx
	cmpb	$0, (%r8)
	je	.Lhrdbf_6784
.Lhrdbf_6785:
	addq	$1, %rdx
	cmpb	$0, (%r8,%rdx)
	jne	.Lhrdbf_6785
.Lhrdbf_6784:
	movl	$1, %r9d
	movl	$2, %edi
	movq	%r8, %rsi
	movq	%r9, %rax
	syscall
	movl	$.Lhrdbf_C154, %esi
	movq	%r9, %rax
	movq	%r9, %rdx
	syscall
	call .Lhrdbf_entry_hrdbf_app_exit
.Lhrdbf_6912:
	movl	$.Lhrdbf_C213, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_6919:
	movl	$.Lhrdbf_C223, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_6803:
	movl	$.Lhrdbf_C222, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_6914:
	movl	$.Lhrdbf_C215, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_open_impl, .-hrdbf_app_open_impl
	.section	.rodata
	.align 8
.Lhrdbf_C232:
	.byte 104,98,99,58,32,68,66,70,32,100,114,105,118,101,114,32,109,111,100,101,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbf_C233:
	.byte 104,98,99,58,32,72,114,68,98,84,114,121,85,115,101,65,114,101,97,32,114,101,113,117,105,114,101,115,32,78,69,87,10,0
	.text
	.p2align 4
	.type	hrdbf_app_open_staged, @function
hrdbf_app_open_staged:
.Lhrdbf_entry_hrdbf_app_open_staged:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbf_6945
	movq	%rsi, %r10
	movq	%rdx, %rsi
	movl	hrdbf_app_stage_set(%rip), %edx
	movl	%r9d, %eax
	movl	$0, hrdbf_app_stage_set(%rip)
	xorl	%r9d, %r9d
	testl	%edx, %edx
	movl	$hrdbf_app_stage, %edx
	cmovne	%rdx, %r9
	movq	hrdbf_app_stage_len(%rip), %rdx
	movq	$0, hrdbf_app_stage_len(%rip)
	cmpq	$3, %rcx
	ja	.Lhrdbf_6931
	movl	%eax, %r11d
	andl	$1, %r11d
	cmpq	$3, %rcx
	je	.Lhrdbf_6946
	testq	%rsi, %rsi
	jne	.Lhrdbf_6934
	testb	%r11b, %r11b
	jne	.Lhrdbf_6947
.Lhrdbf_6934:
	xorl	%r11d, %r11d
	testq	%rdx, %rdx
	cmove	%r11, %r9
	movl	hrdbf_default_cdx(%rip), %r11d
	cmpq	$2, %rcx
	cmove	%r11, %rcx
.Lhrdbf_6933:
	pushq	%rax
	pushq	%rdx
	movq	%rsi, %rdx
	movq	%r10, %rsi
	call .Lhrdbf_entry_hrdbf_app_open_impl
	addq	$24, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6946:
	cmpq	$1, %r8
	jne	.Lhrdbf_6931
	testb	%r11b, %r11b
	jne	.Lhrdbf_6931
	xorl	%r11d, %r11d
	testq	%rdx, %rdx
	cmove	%r11, %r9
	jmp	.Lhrdbf_6933
.Lhrdbf_6947:
	movl	$.Lhrdbf_C233, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_6931:
	movl	$.Lhrdbf_C232, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_6945:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_open_staged, .-hrdbf_app_open_staged
	.section	.rodata
	.align 8
.Lhrdbf_C234:
	.byte 104,98,99,58,32,115,104,97,114,101,100,32,67,68,88,32,114,101,108,111,97,100,32,119,105,116,104,32,117,110,112,117,98,108,105,115,104,101,100,32,99,104,97,110,103,101,115,10,0
	.align 8
.Lhrdbf_C235:
	.byte 104,98,99,58,32,115,104,97,114,101,100,32,112,114,111,100,117,99,116,105,111,110,32,67,68,88,32,114,101,108,111,97,100,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_app_reload_production, @function
hrdbf_app_reload_production:
.Lhrdbf_entry_hrdbf_app_reload_production:
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movl	hrdbf_wa_cur(%rip), %r12d
	pushq	%rbp
	imulq	$160912, %r12, %rbp
	pushq	%rbx
	cmpl	$1, hrdbf_wa_tab+156344(%rbp)
	jne	.Lhrdbf_6948
	leaq	hrdbf_wa_tab(%rbp), %rbx
	movl	119216(%rbx), %edx
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rbp,%rax), %rcx
	movl	36136(%rcx), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_6972
	salq	$12, %rdx
	movl	36100(%rcx), %r13d
	movl	36096(%rcx), %r14d
	leaq	hrdbf_wa_tab+34224(%rbp,%rax), %rdi
	leaq	hrdbf_wa_tab+123576(%rbp,%rdx), %rsi
	movl	$1, %ecx
	movq	%rbx, %rdx
	call .Lhrdbf_entry_hrntx_file_open
	testl	%eax, %eax
	jne	.Lhrdbf_6952
	movl	119216(%rbx), %ecx
	movq	%rcx, %rax
	salq	$4, %rax
	subq	%rcx, %rax
	salq	$7, %rax
	leaq	(%rax,%rbp), %rdi
	leaq	hrdbf_wa_tab(%rdi), %rdx
	movl	36096(%rdx), %esi
	cmpl	%r14d, %esi
	jne	.Lhrdbf_6952
	cmpl	%r14d, %r13d
	jnb	.Lhrdbf_6952
	movl	36140(%rdx), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_6955
	cmpl	$1, %esi
	jne	.Lhrdbf_6973
.Lhrdbf_6955:
	imulq	$160912, %r12, %r12
	movl	hrdbf_wa_tab+119236(%r12), %edx
	leaq	hrdbf_wa_tab(%r12), %rax
	testl	%edx, %edx
	jne	.Lhrdbf_6974
.Lhrdbf_6948:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6974:
	movq	24(%rax), %rdi
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	jmp .Lhrdbf_entry_hrdbf_app_cursor_replant
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6973:
	movl	%r13d, %r8d
	leaq	1(%r8), %rsi
	leaq	(%rsi,%rsi,2), %r9
	leaq	(%rsi,%r9,4), %rsi
	salq	$4, %rsi
	addq	%rbp, %rsi
	leaq	hrdbf_wa_tab(%rax,%rsi), %rsi
	movq	34224(%rsi), %r9
	movq	34232(%rsi), %rsi
	movq	%rsi, 34232(%rdx)
	leaq	(%r8,%r8,2), %rsi
	leaq	(%r8,%rsi,4), %rsi
	movq	%r9, 34224(%rdx)
	salq	$4, %rsi
	leaq	(%rsi,%rbp), %r9
	leaq	hrdbf_wa_tab(%rax,%r9), %r9
	movq	34448(%r9), %r10
	movq	%r10, 34240(%rdx)
	movl	34456(%r9), %r10d
	movl	%r10d, 34248(%rdx)
	leaq	(%rsi,%rax), %r10
	addq	%rbx, %rax
	addq	%rbp, %r10
	movl	hrdbf_wa_tab+34460(%r10), %r11d
	movl	%r11d, hrdbf_wa_tab+34252(%rdi)
	movzwl	34464(%r9), %r11d
	movw	%r11w, 34256(%rdx)
	movq	34632(%r9), %r11
	movq	%r11, 34424(%rdx)
	movl	34560(%r9), %r11d
	movl	%r11d, 34352(%rdx)
	movq	hrdbf_wa_tab+34468(%r10), %r11
	movq	%r11, hrdbf_wa_tab+34260(%rdi)
	movl	34476(%r9), %r11d
	movq	34480(%r9), %r9
	movl	%r11d, 34268(%rdx)
	movq	hrdbf_wa_tab+34488(%r10), %xmm0
	movq	%r9, 34272(%rdx)
	movq	%xmm0, hrdbf_wa_tab+34280(%rdi)
	pshufd	$0xe5, %xmm0, %xmm1
	movd	%xmm1, %edx
	movl	%edx, %edi
	addq	%rax, %rdi
	testl	%edx, %edx
	je	.Lhrdbf_6960
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6959:
	movzbl	34496(%rax,%rsi), %edx
	addq	$1, %rax
	movb	%dl, 34287(%rax)
	cmpq	%rdi, %rax
	jne	.Lhrdbf_6959
.Lhrdbf_6960:
	imulq	$160912, %r12, %rsi
	leaq	(%r8,%r8,2), %rdx
	movq	%rcx, %rax
	leaq	(%r8,%rdx,4), %rdx
	salq	$4, %rax
	salq	$4, %rdx
	subq	%rcx, %rax
	salq	$7, %rax
	leaq	(%rdx,%rsi), %r8
	movq	hrdbf_wa_tab+34568(%rax,%r8), %r8
	leaq	(%rax,%rsi), %rdi
	movq	%r8, hrdbf_wa_tab+34360(%rdi)
	leaq	(%rdx,%rax), %r8
	movq	hrdbf_wa_tab+34576(%rsi,%r8), %xmm0
	movq	%xmm0, hrdbf_wa_tab+34368(%rdi)
	pshufd	$0xe5, %xmm0, %xmm2
	movd	%xmm2, %esi
	testl	%esi, %esi
	je	.Lhrdbf_6958
	leaq	34584(%rbp,%rax), %rdi
	leaq	(%rsi,%rsi,2), %rsi
	addq	%rbx, %rax
	leaq	hrdbf_wa_tab(%rdx,%rdi), %rdx
	leaq	(%rax,%rsi,2), %rdi
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_6961:
	movzwl	(%rdx), %esi
	addq	$6, %rax
	addq	$6, %rdx
	movw	%si, 34370(%rax)
	movzwl	-4(%rdx), %esi
	movw	%si, 34372(%rax)
	movzbl	-2(%rdx), %esi
	movb	%sil, 34374(%rax)
	cmpq	%rdi, %rax
	jne	.Lhrdbf_6961
.Lhrdbf_6958:
	movq	%rcx, %rax
	imulq	$160912, %r12, %rdx
	salq	$4, %rax
	subq	%rcx, %rax
	salq	$7, %rax
	movl	%r13d, hrdbf_wa_tab+36100(%rax,%rdx)
	jmp	.Lhrdbf_6955
.Lhrdbf_6972:
	movl	$.Lhrdbf_C234, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_6952:
	movl	$.Lhrdbf_C235, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_reload_production, .-hrdbf_app_reload_production
	.p2align 4
	.globl	hrcdx_open_tag
	.type	hrcdx_open_tag, @function
hrcdx_open_tag:
.Lhrdbf_entry_hrcdx_open_tag:
	movq	$0, (%rdi)
	movq	8(%rsp), %rax
	movq	$0, 8(%rdi)
	movq	16(%rsp), %r10
	movq	$0, 16(%rdi)
	movl	24(%rsp), %r11d
	movq	$0, 24(%rdi)
	movw	$0, 32(%rdi)
	movq	$0, 200(%rdi)
	movl	$0, 128(%rdi)
	movl	$0, 44(%rdi)
	movq	$0, 36(%rdi)
	movq	$0, 48(%rdi)
	movq	$0, 56(%rdi)
	movq	$0, 144(%rdi)
	movq	$0, 136(%rdi)
	testq	%rcx, %rcx
	je	.Lhrdbf_6975
	cmpb	$0, 40(%rcx)
	jne	.Lhrdbf_6980
.Lhrdbf_6975:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6980:
	movl	%r11d, 24(%rsp)
	movq	%r10, 16(%rsp)
	movq	%rax, 8(%rsp)
	jmp .Lhrdbf_entry_hrcdx_open_tag.part.0
	.size	hrcdx_open_tag, .-hrcdx_open_tag
	.p2align 4
	.globl	hrcdx_open
	.type	hrcdx_open, @function
hrcdx_open:
.Lhrdbf_entry_hrcdx_open:
	xorl	%eax, %eax
	movq	$0, (%rdi)
	movw	%ax, 32(%rdi)
	movl	$1, %eax
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movq	$0, 200(%rdi)
	movl	$0, 128(%rdi)
	movl	$0, 44(%rdi)
	movq	$0, 36(%rdi)
	movq	$0, 48(%rdi)
	movq	$0, 56(%rdi)
	movq	$0, 144(%rdi)
	movq	$0, 136(%rdi)
	testq	%rcx, %rcx
	je	.Lhrdbf_6983
	cmpb	$0, 40(%rcx)
	jne	.Lhrdbf_6989
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6989:
	subq	$16, %rsp
	pushq	$0
	pushq	40(%rsp)
	pushq	40(%rsp)
	call .Lhrdbf_entry_hrcdx_open_tag.part.0
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6983:
	ret
	.size	hrcdx_open, .-hrcdx_open
	.p2align 4
	.globl	hrcdx_build
	.type	hrcdx_build, @function
hrcdx_build:
.Lhrdbf_entry_hrcdx_build:
	pushq	%r15
	movq	%rdi, %r15
	pushq	%r14
	movq	%rsi, %r14
	movq	%rdx, %rsi
	pushq	%r13
	movq	%r14, %rdi
	pushq	%r12
	movq	%r9, %r12
	pushq	%rbp
	movq	%r8, %rbp
	pushq	%rbx
	movq	%rcx, %rbx
	subq	$136, %rsp
	movq	%rsp, %rdx
	movq	192(%rsp), %r13
	call .Lhrdbf_entry_hrcdx_directory
	cmpl	$1, %eax
	jne	.Lhrdbf_6991
	movl	12(%rsp), %esi
	xorl	%edx, %edx
	leaq	1024(%rsi), %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_6992:
	movzbl	(%r14,%rdx), %eax
	movb	%al, (%r15,%rdx)
	addq	$1, %rdx
	cmpq	%rcx, %rdx
	jne	.Lhrdbf_6992
	movq	%r12, %r9
	movq	%rbp, %r8
	movq	%rbx, %rcx
	movq	%r15, %rdi
	movq	%r13, 192(%rsp)
	addq	$136, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp .Lhrdbf_entry_hrcdx_build_tree
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6991:
	addq	$136, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.size	hrcdx_build, .-hrcdx_build
	.p2align 4
	.type	hrntx_file_rebuild, @function
hrntx_file_rebuild:
.Lhrdbf_entry_hrntx_file_rebuild:
	movq	(%rdi), %rax
	testq	%rax, %rax
	je	.Lhrdbf_7049
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movq	%rsi, %rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$552, %rsp
	movl	16(%rsi), %r12d
	movl	1916(%rdi), %r11d
	movq	%r12, %rdx
	leaq	0(,%r12,8), %r14
	salq	$4, %rdx
	movq	%rdx, 8(%rsp)
	testl	%r11d, %r11d
	jne	.Lhrdbf_7098
	movzwl	18(%rax), %ecx
	movq	$1, 288(%rsp)
	cmpl	$1, %ecx
	jbe	.Lhrdbf_7020
	leaq	288(%rsp), %r13
	xorl	%r8d, %r8d
	xorl	%esi, %esi
	xorl	%edi, %edi
	movq	%r13, %r9
	movq	%r12, %rdx
	call .Lhrdbf_entry_hrdbf_local_nxlayout
	testl	%eax, %eax
	je	.Lhrdbf_7020
	movq	288(%rsp), %rax
	salq	$10, %rax
	movq	%rax, 16(%rsp)
	je	.Lhrdbf_7020
	cmpl	$8, 128(%rbx)
	movl	16(%rbp), %r15d
	je	.Lhrdbf_7095
	movzwl	30(%rbx), %eax
	salq	$4, %rax
	movzbl	75(%rax,%rbp), %eax
	cmpb	$64, %al
	je	.Lhrdbf_7053
	cmpb	$84, %al
	je	.Lhrdbf_7053
	movq	$0, 24(%rsp)
	cmpb	$78, %al
	jne	.Lhrdbf_7023
.Lhrdbf_7095:
	movzwl	28(%rbx), %eax
	imulq	%r15, %rax
	movq	%rax, 24(%rsp)
.Lhrdbf_7023:
	movq	16(%rsp), %rsi
	movl	$34, %r10d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movq	$-1, %r8
	movl	$3, %edx
	movl	$9, %eax
	syscall
	movq	%rax, %r12
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_7011
	testq	%r12, %r12
	je	.Lhrdbf_7011
	movq	%rsi, %rax
	shrq	$10, %rax
	addq	$7, %rax
	shrq	$3, %rax
	movq	%rax, %rcx
	movq	%rax, 48(%rsp)
	leaq	7(%r15), %rax
	shrq	$3, %rax
	movq	%rax, %rsi
	movq	%rax, 56(%rsp)
	movq	8(%rsp), %rax
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	addq	%rsi, %rax
	leaq	(%rax,%rcx), %rsi
	movq	%rax, 32(%rsp)
	movl	$9, %eax
	movq	%rsi, 40(%rsp)
	syscall
	movq	%rax, %r15
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_7026
	testq	%r15, %r15
	je	.Lhrdbf_7026
	movzwl	32(%rbx), %eax
	movq	16(%rbx), %rdx
	movq	8(%rbx), %rcx
	movq	56(%rbx), %xmm0
	movw	%ax, 320(%rsp)
	movl	128(%rbx), %eax
	movq	%rdx, 304(%rsp)
	movq	24(%rbx), %rdx
	pshufd	$0xe5, %xmm0, %xmm1
	movq	(%rbx), %rsi
	movl	%eax, 416(%rsp)
	movq	36(%rbx), %rax
	movq	%rcx, 296(%rsp)
	movd	%xmm1, %ecx
	movl	200(%rbx), %edi
	movq	%rdx, 312(%rsp)
	movq	%rcx, %rdx
	addq	$64, %rcx
	movq	%rax, 324(%rsp)
	movl	44(%rbx), %eax
	movq	%rsi, 288(%rsp)
	movl	204(%rbx), %r8d
	movl	%eax, 332(%rsp)
	movq	48(%rbx), %rax
	movl	%edi, 488(%rsp)
	movq	%rax, 336(%rsp)
	movl	$64, %eax
	movq	%xmm0, 344(%rsp)
	testl	%edx, %edx
	je	.Lhrdbf_7032
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_7031:
	movzbl	(%rbx,%rax), %edx
	movb	%dl, 0(%r13,%rax)
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.Lhrdbf_7031
.Lhrdbf_7032:
	movq	144(%rbx), %xmm0
	movq	136(%rbx), %rax
	pshufd	$0xe5, %xmm0, %xmm2
	movd	%xmm2, %ecx
	movq	%rax, 424(%rsp)
	movq	%xmm0, 432(%rsp)
	testl	%ecx, %ecx
	je	.Lhrdbf_7030
	leaq	(%rcx,%rcx,2), %rcx
	movq	%rbx, %rax
	leaq	440(%rsp), %rdx
	leaq	(%rbx,%rcx,2), %r9
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_7035:
	movzwl	152(%rax), %ecx
	addq	$6, %rax
	addq	$6, %rdx
	movw	%cx, -6(%rdx)
	movzwl	148(%rax), %ecx
	movw	%cx, -4(%rdx)
	movzbl	150(%rax), %ecx
	movb	%cl, -2(%rdx)
	cmpq	%r9, %rax
	jne	.Lhrdbf_7035
.Lhrdbf_7030:
	movl	$0, 488(%rsp)
	testl	%r8d, %r8d
	movq	%r15, %r8
	setne	%al
	testl	%edi, %edi
	movq	%r12, %rdi
	setne	%dl
	xorl	%ecx, %ecx
	xorl	%edx, %eax
	movq	%r13, %rdx
	movzbl	%al, %eax
	movl	%eax, 492(%rsp)
	movq	32(%rsp), %rax
	addq	%r15, %rax
	cmpq	$0, 24(%rsp)
	cmove	%rcx, %rax
	subq	$8, %rsp
	movq	%rbp, %rcx
	pushq	%rax
	movq	24(%rsp), %r9
	call .Lhrdbf_entry_hrntx_build
	popq	%rsi
	popq	%rdi
	movq	%rax, %r10
	testq	%rax, %rax
	jne	.Lhrdbf_7099
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r12, %rdi
	movq	%r10, %rdx
	movq	%r8, %rax
.Lhrdbf_7097:
	syscall
	movq	%r8, %rax
	movq	%r15, %rdi
	movq	40(%rsp), %rsi
	syscall
	.p2align 4
	.p2align 3
.Lhrdbf_7009:
	movl	$1, %eax
.Lhrdbf_6995:
	addq	$552, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7098:
	cmpl	$1, 1872(%rbx)
	movq	1896(%rdi), %r15
	movq	1880(%rdi), %rdi
	ja	.Lhrdbf_6998
	movl	128(%rbx), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbf_6998
	movl	36(%rbx), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_6998
	movl	44(%rbx), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbf_6998
	movl	200(%rbx), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_6998
	movq	$512, 72(%rsp)
	cmpq	$2047, %r15
	jbe	.Lhrdbf_7009
	testl	$511, %r15d
	jne	.Lhrdbf_7009
	movl	(%rdi), %eax
	cmpl	$1023, %eax
	jbe	.Lhrdbf_7009
	testl	$511, %eax
	jne	.Lhrdbf_7009
	leaq	-512(%r15), %rdx
	cmpq	%rax, %rdx
	jb	.Lhrdbf_7009
	leaq	80(%rsp), %r13
	addq	%rax, %rdi
	movl	$10, %esi
	movq	%r13, %rdx
	movq	%rdi, 16(%rsp)
	call .Lhrdbf_entry_hrdbf_local_cxleaf_header
	testl	%eax, %eax
	jne	.Lhrdbf_7009
	subq	$8, %rsp
	movl	$10, %ecx
	xorl	%edx, %edx
	movq	%r13, %rsi
	leaq	76(%rsp), %rax
	pushq	%rax
	movq	32(%rsp), %rdi
	leaq	88(%rsp), %r9
	leaq	304(%rsp), %r8
	call .Lhrdbf_entry_hrdbf_local_cxkey
	popq	%rdx
	popq	%rcx
	testl	%eax, %eax
	jne	.Lhrdbf_7009
	movl	68(%rsp), %edi
	movq	%rdi, %rax
	cmpl	$1023, %edi
	jbe	.Lhrdbf_7009
	testl	$511, %eax
	jne	.Lhrdbf_7009
	subq	$1024, %r15
	cmpq	%rdi, %r15
	jb	.Lhrdbf_7009
	movzwl	28(%rbx), %r8d
	leal	-1(%r8), %eax
	cmpl	$239, %eax
	ja	.Lhrdbf_7020
	testq	%r12, %r12
	je	.Lhrdbf_7051
	leal	6(%r8), %ecx
	movl	$488, %eax
	xorl	%edx, %edx
	divl	%ecx
	xorl	%edx, %edx
	movl	%eax, %esi
	leaq	-1(%r12,%rsi), %rax
	divq	%rsi
	movq	%rax, %rcx
	movq	%rax, %rsi
	cmpq	$1, %rax
	jbe	.Lhrdbf_7006
	addl	$8, %r8d
	movl	$500, %eax
	xorl	%edx, %edx
	divl	%r8d
	movl	%eax, %r8d
	movq	%rcx, %rax
	leaq	-1(%r8), %r9
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_7007:
	addq	%r9, %rax
	xorl	%edx, %edx
	divq	%r8
	addq	%rax, %rsi
	cmpq	$1, %rax
	ja	.Lhrdbf_7007
	cmpq	$131072, %rsi
	ja	.Lhrdbf_7020
.Lhrdbf_7006:
	salq	$9, %rsi
	je	.Lhrdbf_7020
.Lhrdbf_7005:
	movl	$67107840, %eax
	subq	%rdi, %rax
	cmpq	%rsi, %rax
	jb	.Lhrdbf_7020
	leaq	1024(%rdi,%rsi), %rsi
	movl	$9, %r15d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movq	%rsi, 24(%rsp)
	movl	$34, %r10d
	movq	%r15, %rax
	movl	$3, %edx
	movq	$-1, %r8
	syscall
	movq	%rax, 16(%rsp)
	cmpq	$-4095, %rax
	jnb	.Lhrdbf_7011
	testq	%rax, %rax
	je	.Lhrdbf_7011
	movq	%rsi, %rax
	addq	$7, %r12
	shrq	$9, %rax
	shrq	$3, %r12
	addq	$7, %rax
	movq	%r12, 40(%rsp)
	shrq	$3, %rax
	movq	%rax, %rcx
	movq	%rax, 32(%rsp)
	movq	8(%rsp), %rax
	addq	%r12, %rax
	leaq	(%rax,%rcx), %r12
	movq	%r15, %rax
	movq	%r12, %rsi
	syscall
	movq	%rax, %r15
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_7013
	testq	%r15, %r15
	je	.Lhrdbf_7013
	movq	1896(%rbx), %rdx
	movq	1880(%rbx), %rsi
	pushq	%r9
	movq	%rbp, %r8
	pushq	16(%rsp)
	movq	32(%rsp), %rdi
	movq	%r15, %r9
	movq	%rbx, %rcx
	call .Lhrdbf_entry_hrcdx_build
	popq	%r11
	movq	%rax, %r10
	popq	%rax
	testq	%r10, %r10
	jne	.Lhrdbf_7015
	movl	$11, %r8d
	movq	16(%rsp), %rdi
	movq	24(%rsp), %rsi
	movq	%r10, %rdx
	movq	%r8, %rax
.Lhrdbf_7096:
	syscall
	movq	%r8, %rax
	movq	%r15, %rdi
	movq	%r12, %rsi
	syscall
	jmp	.Lhrdbf_7009
	.p2align 4,,10
	.p2align 3
.Lhrdbf_6998:
	leaq	288(%rsp), %r13
	movq	%r15, %rsi
	movq	%r13, %rdx
	call .Lhrdbf_entry_hrcdx_directory
	movl	%eax, %r8d
	movl	$1, %eax
	cmpl	1872(%rbx), %r8d
	jne	.Lhrdbf_6995
	leaq	208(%rbx), %rcx
	movq	%r13, %rdx
	movq	%rbp, %rsi
	movq	%rbx, %rdi
	cmpl	$1, %r8d
	movl	1876(%rbx), %r9d
	cmove	%rbx, %rcx
	call .Lhrdbf_entry_hrntx_file_cdx_replace
	jmp	.Lhrdbf_6995
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7020:
	movl	$4, %eax
	jmp	.Lhrdbf_6995
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7049:
	movl	$6, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7026:
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r12, %rdi
	movq	16(%rsp), %rsi
	syscall
.Lhrdbf_7011:
	movl	$8, %eax
	jmp	.Lhrdbf_6995
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7053:
	movq	%r15, %rax
	salq	$4, %rax
	addq	%r15, %rax
	movq	%rax, 24(%rsp)
	jmp	.Lhrdbf_7023
.Lhrdbf_7099:
	leaq	80(%rsp), %rdi
	xorl	%eax, %eax
	movl	$26, %ecx
	addq	%r15, %r14
	rep stosq
	movq	56(%rsp), %rcx
	movq	48(%rsp), %rax
	movq	%r10, %rdx
	leaq	80(%rsp), %r13
	movl	16(%rbp), %r9d
	movq	%r15, %r8
	movq	%r12, %rsi
	addq	%rcx, %rax
	movq	%r13, %rdi
	movq	%rbp, %rcx
	pushq	%rax
	pushq	%r14
	movq	%r10, 24(%rsp)
	call .Lhrdbf_entry_hrntx_open
	popq	%rdx
	popq	%rcx
	testl	%eax, %eax
	movq	8(%rsp), %r10
	jne	.Lhrdbf_7100
	movq	1880(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_7038
	movq	1896(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_7038:
	movq	1888(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_7039
	movq	1904(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_7039:
	movq	16(%rsp), %rsi
	leaq	4095(%r10), %rax
	andq	$-4096, %rax
	addq	$4095, %rsi
	andq	$-4096, %rsi
	cmpq	%rsi, %rax
	jnb	.Lhrdbf_7040
	leaq	(%r12,%rax), %rdi
	subq	%rax, %rsi
	xorl	%edx, %edx
	movl	$11, %eax
	syscall
.Lhrdbf_7040:
	movl	200(%rbx), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_7101
.Lhrdbf_7041:
	movq	40(%rsp), %rax
	movq	%r12, 1880(%rbx)
	movq	136(%rsp), %xmm0
	movq	%r10, 1896(%rbx)
	movq	%rax, 1904(%rbx)
	movq	80(%rsp), %rax
	pshufd	$0xe5, %xmm0, %xmm3
	movd	%xmm3, %ecx
	movq	%r15, 1888(%rbx)
	movq	%rax, (%rbx)
	movq	88(%rsp), %rax
	movq	%rcx, %rdx
	addq	$64, %rcx
	movq	%xmm0, 56(%rbx)
	movq	%rax, 8(%rbx)
	movq	96(%rsp), %rax
	movq	%rax, 16(%rbx)
	movq	104(%rsp), %rax
	movq	%rax, 24(%rbx)
	movzwl	112(%rsp), %eax
	movw	%ax, 32(%rbx)
	movq	280(%rsp), %rax
	movq	%rax, 200(%rbx)
	movl	208(%rsp), %eax
	movl	%eax, 128(%rbx)
	movq	116(%rsp), %rax
	movq	%rax, 36(%rbx)
	movl	124(%rsp), %eax
	movl	%eax, 44(%rbx)
	movq	128(%rsp), %rax
	movq	%rax, 48(%rbx)
	movl	$64, %eax
	testl	%edx, %edx
	je	.Lhrdbf_7046
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_7045:
	movzbl	(%rax,%r13), %edx
	movb	%dl, (%rbx,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_7045
.Lhrdbf_7046:
	movq	224(%rsp), %xmm0
	movq	216(%rsp), %rax
	pshufd	$0xe5, %xmm0, %xmm4
	movd	%xmm4, %edx
	movq	%rax, 136(%rbx)
	movq	%xmm0, 144(%rbx)
	testl	%edx, %edx
	je	.Lhrdbf_7047
	leaq	(%rdx,%rdx,2), %rdx
	leaq	152(%rbx), %rax
	leaq	0(%r13,%rdx,2), %rcx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_7048:
	movzwl	152(%r13), %edx
	addq	$6, %r13
	addq	$6, %rax
	movw	%dx, -6(%rax)
	movzwl	148(%r13), %edx
	movw	%dx, -4(%rax)
	movzbl	150(%r13), %edx
	movb	%dl, -2(%rax)
	cmpq	%rcx, %r13
	jne	.Lhrdbf_7048
.Lhrdbf_7047:
	movl	$1, 1912(%rbx)
	xorl	%eax, %eax
	jmp	.Lhrdbf_6995
.Lhrdbf_7100:
	movl	$11, %r8d
	movq	16(%rsp), %rsi
	movq	%r12, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.Lhrdbf_7097
.Lhrdbf_7101:
	xorl	%esi, %esi
	movq	%r13, %rdi
	movq	%r10, 8(%rsp)
	call .Lhrdbf_entry_hrntx_reverse_view
	movq	8(%rsp), %r10
	jmp	.Lhrdbf_7041
.Lhrdbf_7051:
	movl	$512, %esi
	jmp	.Lhrdbf_7005
.Lhrdbf_7013:
	movq	16(%rsp), %rdi
	movq	24(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	jmp	.Lhrdbf_7011
.Lhrdbf_7015:
	xorl	%eax, %eax
	movq	%r13, %rdi
	movl	$52, %ecx
	addq	%r15, %r14
	rep stosl
	leaq	80(%rsp), %r13
	pushq	%r8
	movq	%r10, %rdx
	pushq	$0
	movq	56(%rsp), %rcx
	movq	%r15, %r8
	movq	%r13, %rdi
	movq	48(%rsp), %rax
	movl	16(%rbp), %r9d
	addq	%rcx, %rax
	movq	%rbp, %rcx
	pushq	%rax
	pushq	%r14
	movq	48(%rsp), %r14
	movq	%r14, %rsi
	movq	%r10, 40(%rsp)
	call .Lhrdbf_entry_hrcdx_open_tag
	addq	$32, %rsp
	movq	8(%rsp), %r10
	testl	%eax, %eax
	je	.Lhrdbf_7016
	movl	$11, %r8d
	movq	24(%rsp), %rsi
	movq	%r14, %rdi
	xorl	%edx, %edx
	movq	%r8, %rax
	jmp	.Lhrdbf_7096
.Lhrdbf_7016:
	movq	1880(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_7017
	movq	1896(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_7017:
	movq	1888(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lhrdbf_7018
	movq	1904(%rbx), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
.Lhrdbf_7018:
	movq	16(%rsp), %rax
	movq	%r13, %rsi
	movq	%rbx, %rdi
	movq	%r10, 1896(%rbx)
	movq	%r15, 1888(%rbx)
	movq	%rax, 1880(%rbx)
	movq	%r12, 1904(%rbx)
	call .Lhrdbf_entry_hrntx_index_move
	jmp	.Lhrdbf_7047
	.size	hrntx_file_rebuild, .-hrntx_file_rebuild
	.section	.rodata
	.align 8
.Lhrdbf_C236:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,114,101,98,117,105,108,100,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C237:
	.byte 104,98,99,58,32,115,104,97,114,101,100,32,68,66,70,32,105,110,100,101,120,32,102,108,117,115,104,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_app_rebuild_index, @function
hrdbf_app_rebuild_index:
.Lhrdbf_entry_hrdbf_app_rebuild_index:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %r15d
	imulq	$160912, %r15, %r13
	movl	hrdbf_wa_tab+119220(%r13), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_7109
	leaq	hrdbf_wa_tab(%r13), %r14
	leaq	hrdbf_wa_tab+34224(%r13), %rbx
	xorl	%ebp, %ebp
	leaq	hrdbf_wa_tab+123576(%r13), %r12
	jmp	.Lhrdbf_7108
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7107:
	addl	$1, %ebp
	addq	$1920, %rbx
	addq	$4096, %r12
	cmpl	hrdbf_wa_tab+119220(%r13), %ebp
	jnb	.Lhrdbf_7109
.Lhrdbf_7108:
	movq	%r14, %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrntx_file_rebuild
	testl	%eax, %eax
	jne	.Lhrdbf_7117
	cmpl	$3, hrdbf_wa_tab+34020(%r13)
	jne	.Lhrdbf_7107
	movq	%r12, %rsi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrntx_file_flush
	testl	%eax, %eax
	je	.Lhrdbf_7107
	movl	$.Lhrdbf_C237, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7109:
	imulq	$160912, %r15, %r15
	movl	hrdbf_wa_tab+119236(%r15), %edx
	leaq	hrdbf_wa_tab(%r15), %rax
	testl	%edx, %edx
	jne	.Lhrdbf_7118
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7118:
	movq	24(%rax), %rdi
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp .Lhrdbf_entry_hrdbf_app_cursor_replant
.Lhrdbf_7117:
	movl	$.Lhrdbf_C236, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_rebuild_index, .-hrdbf_app_rebuild_index
	.section	.rodata
	.align 8
.Lhrdbf_C238:
	.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,105,110,100,101,120,32,114,101,98,117,105,108,100,32,102,97,105,108,101,100,32,98,101,102,111,114,101,32,68,66,70,32,119,114,105,116,101,10,0
	.align 8
.Lhrdbf_C239:
	.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,105,110,100,101,120,32,110,111,116,32,119,114,105,116,97,98,108,101,10,0
	.text
	.p2align 4
	.type	hrdbf_app_maintenance_rebuild, @function
hrdbf_app_maintenance_rebuild:
.Lhrdbf_entry_hrdbf_app_maintenance_rebuild:
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movl	hrdbf_wa_cur(%rip), %ebp
	pushq	%rbx
	imulq	$160912, %rbp, %r13
	movl	hrdbf_wa_tab+119220(%r13), %eax
	testl	%eax, %eax
	je	.Lhrdbf_7119
	movq	%rdi, %r14
	leaq	hrdbf_wa_tab+34224(%r13), %r12
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.Lhrdbf_7122:
	movq	%r14, %rsi
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrntx_file_rebuild
	testl	%eax, %eax
	jne	.Lhrdbf_7137
	movl	hrdbf_wa_tab+119220(%r13), %eax
	addl	$1, %ebx
	addq	$1920, %r12
	cmpl	%eax, %ebx
	jb	.Lhrdbf_7122
	testl	%eax, %eax
	je	.Lhrdbf_7119
	xorl	%r12d, %r12d
	movl	$257, %ebx
	movq	$-100, %r9
	movl	$3, %r13d
	.p2align 4
	.p2align 3
.Lhrdbf_7127:
	imulq	$160912, %rbp, %rbp
	movq	%r12, %rax
	xorl	%r10d, %r10d
	salq	$12, %rax
	leaq	hrdbf_wa_tab+123576(%rbp,%rax), %rsi
	.p2align 4
	.p2align 3
.Lhrdbf_7124:
	movq	%rbx, %rax
	movq	%r9, %rdi
	movl	$524290, %edx
	syscall
	movq	%rax, %r8
	cmpq	$-4, %rax
	je	.Lhrdbf_7124
	testq	%rax, %rax
	js	.Lhrdbf_7126
	xorl	%edx, %edx
	movq	%r13, %rax
	movq	%r8, %rdi
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_7126
	movl	hrdbf_wa_cur(%rip), %ebp
	addq	$1, %r12
	imulq	$160912, %rbp, %rax
	cmpl	%r12d, hrdbf_wa_tab+119220(%rax)
	ja	.Lhrdbf_7127
.Lhrdbf_7119:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbf_7126:
	movl	$.Lhrdbf_C239, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_7137:
	movl	$.Lhrdbf_C238, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_maintenance_rebuild, .-hrdbf_app_maintenance_rebuild
	.section	.rodata
	.align 8
.Lhrdbf_C240:
	.byte 104,98,99,58,32,68,66,70,32,105,109,112,111,114,116,32,109,101,109,111,32,102,105,108,101,32,104,97,110,100,108,101,32,105,110,118,97,108,105,100,10,0
	.align 8
.Lhrdbf_C241:
	.byte 104,98,99,58,32,68,66,70,32,105,109,112,111,114,116,32,109,101,109,111,32,112,117,98,108,105,99,97,116,105,111,110,32,102,97,105,108,101,100,59,32,114,101,115,116,111,114,101,32,98,97,99,107,117,112,10,0
	.text
	.p2align 4
	.type	hrdbf_app_append_from_impl, @function
hrdbf_app_append_from_impl:
.Lhrdbf_entry_hrdbf_app_append_from_impl:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_7375
	pushq	%r15
	movq	%rdi, %r15
	pushq	%r14
	pushq	%r13
	movq	%rsi, %r13
	movl	$1, %esi
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8632, %rsp
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$160912, %rbx, %r14
	leaq	hrdbf_wa_tab(%r14), %rbp
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_transfer_plain_profile
	testl	%eax, %eax
	je	.Lhrdbf_7376
.Lhrdbf_7141:
	imulq	$160912, %rbx, %rax
	movl	hrdbf_wa_tab+34028(%rax), %r12d
	leaq	hrdbf_wa_tab(%rax), %rdx
	testl	%r12d, %r12d
	je	.Lhrdbf_7142
	movl	hrdbf_wa_tab+34020(%rax), %r8d
	cmpl	$1, %r8d
	jne	.Lhrdbf_7142
	movl	hrdbf_wa_tab+156344(%rax), %eax
	cmpl	$1, %eax
	ja	.Lhrdbf_7142
	movq	32960(%rdx), %rdx
	testb	$1, 28(%rdx)
	je	.Lhrdbf_7278
	testb	$1, %al
	je	.Lhrdbf_7142
.Lhrdbf_7278:
	imulq	$160912, %rbx, %rax
	movl	%r8d, 8(%rsp)
	movl	hrdbf_wa_tab+156348(%rax), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbf_7142
	movq	hrdbf_wa_tab+156800(%rax), %r12
	testq	%r12, %r12
	jne	.Lhrdbf_7142
	movl	hrdbf_wa_tab+156476(%rax), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbf_7142
	call .Lhrdbf_entry_hrdbf_app_has_unopened_sibling
	movl	%eax, 68(%rsp)
	testl	%eax, %eax
	jne	.Lhrdbf_7142
	leaq	0(,%rbx,4), %rcx
	movl	8(%rsp), %r8d
	movq	%rbp, %rsi
	movq	%rbp, %rdx
	leaq	hrdbf_wa_tab(%rcx), %rax
	addq	$hrdbf_wa_tab+1287296, %rcx
	.p2align 4
	.p2align 3
.Lhrdbf_7144:
	movl	156640(%rdx), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_7142
	movl	156640(%rax), %edi
	testl	%edi, %edi
	jne	.Lhrdbf_7142
	addq	$160912, %rax
	addq	$4, %rdx
	cmpq	%rcx, %rax
	jne	.Lhrdbf_7144
	imulq	$160912, %rbx, %rax
	movl	hrdbf_wa_tab+119220(%rax), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbf_7145
	xorl	%edi, %edi
	.p2align 4
	.p2align 3
.Lhrdbf_7149:
	movl	36140(%rsi), %eax
	testl	%eax, %eax
	je	.Lhrdbf_7146
	movl	36096(%rsi), %ecx
	cmpl	$1, %ecx
	je	.Lhrdbf_7147
	movq	%rsi, %rax
	xorl	%edx, %edx
	testl	%ecx, %ecx
	jne	.Lhrdbf_7148
	jmp	.Lhrdbf_7146
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7377:
	addl	$1, %edx
	addq	$208, %rax
	cmpl	%edx, %ecx
	je	.Lhrdbf_7146
.Lhrdbf_7148:
	movl	34472(%rax), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_7377
	.p2align 4
	.p2align 3
.Lhrdbf_7142:
	xorl	%eax, %eax
.Lhrdbf_7138:
	addq	$8632, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7375:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7376:
	call .Lhrdbf_entry_hrdbf_transfer_memo_profile
	testl	%eax, %eax
	jne	.Lhrdbf_7141
	jmp	.Lhrdbf_7142
.Lhrdbf_7147:
	movl	34264(%rsi), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbf_7142
	.p2align 4
	.p2align 3
.Lhrdbf_7146:
	addq	$1, %rdi
	addq	$1920, %rsi
	cmpq	%r9, %rdi
	jne	.Lhrdbf_7149
.Lhrdbf_7145:
	leaq	-1(%r13), %rax
	cmpq	$4094, %rax
	ja	.Lhrdbf_7142
	movq	%r13, %rcx
	xorl	%edx, %edx
	jmp	.Lhrdbf_7151
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7379:
	cmpb	$46, %al
	leaq	1(%rdx), %rax
	cmove	%rdx, %rcx
	cmpq	%rax, %r13
	je	.Lhrdbf_7378
.Lhrdbf_7261:
	movq	%rax, %rdx
.Lhrdbf_7151:
	movzbl	(%r15,%rdx), %eax
	testb	%al, %al
	je	.Lhrdbf_7142
	movb	%al, 432(%rsp,%rdx)
	cmpb	$47, %al
	je	.Lhrdbf_7260
	cmpb	$92, %al
	jne	.Lhrdbf_7379
.Lhrdbf_7260:
	leaq	1(%rdx), %rax
	movq	%r13, %rcx
	cmpq	%rax, %r13
	jne	.Lhrdbf_7261
.Lhrdbf_7378:
	movzbl	-1(%r15,%r13), %eax
	cmpb	$47, %al
	je	.Lhrdbf_7142
	cmpb	$92, %al
	je	.Lhrdbf_7142
	cmpq	%r13, %rcx
	je	.Lhrdbf_7380
	movq	%r13, %rax
	subq	%rcx, %rax
	cmpq	$4, %rax
	jne	.Lhrdbf_7142
	movzbl	1(%r15,%rcx), %eax
	leal	-97(%rax), %esi
	leal	-32(%rax), %edx
	cmpb	$26, %sil
	cmovb	%edx, %eax
	cmpb	$68, %al
	jne	.Lhrdbf_7142
	movzbl	2(%r15,%rcx), %eax
	leal	-97(%rax), %esi
	leal	-32(%rax), %edx
	cmpb	$26, %sil
	cmovb	%edx, %eax
	cmpb	$66, %al
	jne	.Lhrdbf_7142
	movzbl	3(%r15,%rcx), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$70, %al
	jne	.Lhrdbf_7142
	movq	%r13, %r15
.Lhrdbf_7153:
	xorl	%edx, %edx
	movl	$hrdbf_import_source, %edi
	movl	%r8d, 8(%rsp)
	leaq	432(%rsp), %rsi
	movb	$0, 432(%rsp,%r15)
	call .Lhrdbf_entry_hrdbf_file_open
	movl	%eax, 64(%rsp)
	testl	%eax, %eax
	jne	.Lhrdbf_7157
	movl	$1, %esi
	movl	$hrdbf_import_source, %edi
	call .Lhrdbf_entry_hrdbf_transfer_plain_profile
	movl	8(%rsp), %r8d
	testl	%eax, %eax
	je	.Lhrdbf_7381
.Lhrdbf_7158:
	imulq	$160912, %rbx, %rax
	movq	hrdbf_wa_tab+32960(%rax), %rdi
	movq	hrdbf_import_source+32960(%rip), %rax
	movzbl	(%rax), %esi
	cmpb	%sil, (%rdi)
	jne	.Lhrdbf_7157
	movabs	$281474976645120, %rcx
	movq	32(%rbp), %rdx
	xorq	hrdbf_import_source+32(%rip), %rdx
	testq	%rcx, %rdx
	jne	.Lhrdbf_7157
	movzbl	29(%rax), %eax
	cmpb	%al, 29(%rdi)
	jne	.Lhrdbf_7157
	movzwl	36(%rbp), %esi
	testw	%si, %si
	je	.Lhrdbf_7160
	xorl	%ecx, %ecx
	movl	$75, %edx
.Lhrdbf_7162:
	movzbl	hrdbf_import_source(%rdx), %eax
	cmpb	%al, 0(%rbp,%rdx)
	jne	.Lhrdbf_7159
	movl	%ecx, %eax
	addq	$4, %rax
	salq	$4, %rax
	movzwl	hrdbf_import_source+12(%rax), %r11d
	cmpw	%r11w, 12(%rbp,%rax)
	jne	.Lhrdbf_7159
	movzwl	hrdbf_import_source+3(%rdx), %eax
	cmpw	%ax, 3(%rbp,%rdx)
	jne	.Lhrdbf_7159
	leaq	-11(%rdx), %rax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_7161:
	movzbl	hrdbf_import_source(%rax), %r11d
	cmpb	%r11b, 0(%rbp,%rax)
	jne	.Lhrdbf_7159
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_7161
	addl	$1, %ecx
	addq	$16, %rdx
	cmpl	%ecx, %esi
	jne	.Lhrdbf_7162
.Lhrdbf_7160:
	movq	hrdbf_import_source+48(%rip), %r13
	testq	%r13, %r13
	je	.Lhrdbf_7262
	leaq	-4(%r15), %rcx
	cmpq	$4, %r15
	je	.Lhrdbf_7263
	xorl	%eax, %eax
	leaq	4528(%rsp), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_7165:
	movzbl	432(%rsp,%rax), %edx
	movb	%dl, (%rsi,%rax)
	addq	$1, %rax
	cmpq	%rcx, %rax
	jne	.Lhrdbf_7165
.Lhrdbf_7164:
	movb	$46, 4528(%rsp,%rcx)
	cmpb	$-11, (%rdi)
	movl	$112, %edx
	sete	%al
	leal	100(%rax,%rax), %eax
	movb	%al, 4529(%rsp,%rcx)
	movl	$98, %eax
	cmpb	$-11, (%rdi)
	cmove	%edx, %eax
	movb	$116, 4531(%rsp,%rcx)
	movb	$0, 4532(%rsp,%rcx)
	movb	%al, 4530(%rsp,%rcx)
	imulq	$160912, %rbx, %rax
	cmpb	$0, hrdbf_wa_tab+34056(%rax)
	je	.Lhrdbf_7157
	xorl	%r10d, %r10d
	leaq	4528(%rsp), %rsi
	movl	$257, %r13d
	movq	$-100, %rdi
	movl	$524288, %edx
.Lhrdbf_7169:
	movq	%r13, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_7169
	movq	%rax, %r9
	testq	%rax, %rax
	js	.Lhrdbf_7157
	movl	$5, %r10d
	leaq	144(%rsp), %rsi
	xorl	%edx, %edx
	movq	%r9, %rdi
	movq	%r10, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_7172
	imulq	$160912, %rbx, %rax
	leaq	288(%rsp), %r12
	movq	%r12, %rsi
	movq	hrdbf_wa_tab+34048(%rax), %rdi
	movq	%r10, %rax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_7172
	movq	288(%rsp), %rax
	cmpq	%rax, 144(%rsp)
	je	.Lhrdbf_7382
	movl	$3, %eax
	movq	%r9, %rdi
	movq	%rdx, %rsi
.Lhrdbf_7374:
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_7159
	imulq	$160912, %rbx, %rax
	pxor	%xmm0, %xmm0
	movq	%r12, %rdi
	movl	%r8d, 16(%rsp)
	movq	$0, 288(%rsp)
	movups	%xmm0, 296(%rsp)
	movq	hrdbf_wa_tab+32984(%rax), %r15
	movq	hrdbf_wa_tab+32976(%rax), %rcx
	movq	%r15, %rsi
	movq	%rcx, 8(%rsp)
	call .Lhrdbf_entry_hrdbf_csv_reserve
	movq	8(%rsp), %rcx
	movl	16(%rsp), %r8d
	movq	304(%rsp), %rsi
	testl	%eax, %eax
	movq	288(%rsp), %r13
	movq	%rsi, 24(%rsp)
	je	.Lhrdbf_7383
	movq	296(%rsp), %r12
	testq	%r15, %r15
	je	.Lhrdbf_7163
	xorl	%eax, %eax
	leaq	0(%r13,%r12), %rsi
.Lhrdbf_7180:
	movzbl	(%rcx,%rax), %edx
	movb	%dl, (%rsi,%rax)
	addq	$1, %rax
	cmpq	%rax, %r15
	jne	.Lhrdbf_7180
	addq	%r15, %r12
.Lhrdbf_7163:
	movl	hrdbf_import_source+16(%rip), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_7267
	movl	hrdbf_app_set_del(%rip), %edi
	movzwl	hrdbf_import_source+32(%rip), %edx
	xorl	%r15d, %r15d
	xorl	%eax, %eax
	movzwl	hrdbf_import_source+34(%rip), %esi
	addq	hrdbf_import_source+32960(%rip), %rdx
	testl	%edi, %edi
	jne	.Lhrdbf_7182
.Lhrdbf_7181:
	addl	$1, %eax
	addl	$1, %r15d
	cmpl	%ecx, %eax
	jne	.Lhrdbf_7181
.Lhrdbf_7185:
	testl	%r15d, %r15d
	je	.Lhrdbf_7268
	imulq	$160912, %rbx, %rax
	leaq	hrdbf_wa_tab(%rax), %rdi
	movl	hrdbf_wa_tab+16(%rax), %eax
	movq	%rdi, 32(%rsp)
	movl	%eax, %edx
	addl	%r15d, %edx
	movl	%edx, 104(%rsp)
	jc	.Lhrdbf_7270
	movzwl	34(%rdi), %esi
	movzwl	32(%rdi), %ecx
	movl	%edx, 64(%rsp)
	movl	%edx, %edx
	imulq	%rsi, %rdx
	leaq	(%rdx,%rcx), %rdi
	movq	%rdi, 80(%rsp)
	addq	$1, %rdi
	movq	%rdi, 8(%rsp)
	cmpq	$1073741824, %rdi
	ja	.Lhrdbf_7270
	imulq	%rsi, %rax
	movq	32(%rsp), %rdi
	addq	%rcx, %rax
	movq	%rax, 56(%rsp)
	cmpq	%rax, 32968(%rdi)
	jb	.Lhrdbf_7190
	movq	8(%rsp), %rsi
	movl	$34, %r10d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movq	$-1, %r8
	movl	$9, %eax
	movl	$3, %edx
	syscall
	movq	%rax, 72(%rsp)
	movq	%rax, %rdi
	addq	$4095, %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_7190
	testq	%rdi, %rdi
	je	.Lhrdbf_7190
	xorl	%eax, %eax
	cmpq	$0, 56(%rsp)
	movq	%rdi, 16(%rsp)
	movq	32(%rsp), %rcx
	je	.Lhrdbf_7195
.Lhrdbf_7192:
	movq	32960(%rcx), %rdx
	movq	72(%rsp), %rdi
	movzbl	(%rdx,%rax), %edx
	movb	%dl, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%rax, 56(%rsp)
	jne	.Lhrdbf_7192
.Lhrdbf_7195:
	cmpl	$0, hrdbf_import_source+16(%rip)
	je	.Lhrdbf_7194
	imulq	$160912, %rbx, %r10
	movl	%r15d, 32(%rsp)
	movq	%rbp, %rcx
	movq	%r12, %r15
	leaq	hrdbf_wa_tab+64(%r14), %rax
	movl	hrdbf_app_set_del(%rip), %edx
	movq	%rbx, %rsi
	movq	%rax, 96(%rsp)
	xorl	%eax, %eax
	movq	%r10, %rbp
.Lhrdbf_7223:
	movzwl	hrdbf_import_source+34(%rip), %r8d
	movzwl	hrdbf_import_source+32(%rip), %edi
	imulq	%rax, %r8
	addq	%rdi, %r8
	addq	hrdbf_import_source+32960(%rip), %r8
	testl	%edx, %edx
	je	.Lhrdbf_7196
	cmpb	$42, (%r8)
	leaq	1(%rax), %r12
	je	.Lhrdbf_7197
.Lhrdbf_7196:
	xorl	%edi, %edi
	cmpw	$0, hrdbf_wa_tab+34(%rbp)
	leaq	hrdbf_wa_tab(%rbp), %r12
	je	.Lhrdbf_7201
	movq	56(%rsp), %r11
	movq	72(%rsp), %rbx
.Lhrdbf_7198:
	movzbl	(%r8,%rdi), %r10d
	leaq	(%r11,%rdi), %r9
	addq	$1, %rdi
	movb	%r10b, (%r9,%rbx)
	movzwl	34(%r12), %r9d
	cmpq	%r9, %rdi
	jb	.Lhrdbf_7198
.Lhrdbf_7201:
	cmpq	$0, hrdbf_import_source+48(%rip)
	leaq	1(%rax), %r12
	jne	.Lhrdbf_7199
.Lhrdbf_7222:
	movzwl	hrdbf_wa_tab+34(%rbp), %eax
	addq	%rax, 56(%rsp)
.Lhrdbf_7197:
	cmpl	hrdbf_import_source+16(%rip), %r12d
	movq	%r12, %rax
	jb	.Lhrdbf_7223
	movq	%r15, %r12
	movl	32(%rsp), %r15d
	movq	%rcx, %rbp
	movq	%rsi, %rbx
.Lhrdbf_7194:
	movq	72(%rsp), %rax
	movq	56(%rsp), %rsi
	movb	$26, (%rax,%rsi)
	imulq	$160912, %rbx, %rax
	leaq	hrdbf_wa_tab(%rax), %r14
	cmpq	%r12, hrdbf_wa_tab+32984(%rax)
	jnb	.Lhrdbf_7224
	movl	$34, %r10d
	orq	$-1, %r8
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$9, %eax
	movl	$3, %edx
	movq	%r12, %rsi
	syscall
	movq	%rax, 32(%rsp)
	movq	%rax, %rdi
	addq	$4095, %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_7274
	testq	%rdi, %rdi
	je	.Lhrdbf_7274
	movq	%rdi, %r14
	xorl	%eax, %eax
.Lhrdbf_7225:
	movzbl	0(%r13,%rax), %edx
	movq	32(%rsp), %rdi
	movb	%dl, (%rdi,%rax)
	addq	$1, %rax
	cmpq	%r12, %rax
	jne	.Lhrdbf_7225
	movq	56(%rsp), %rsi
	cmpq	%rsi, 80(%rsp)
	je	.Lhrdbf_7226
	movl	$hrdbf_import_source, %edi
	call .Lhrdbf_entry_hrdbf_file_close
	jmp	.Lhrdbf_7356
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7183:
	addl	$1, %eax
	addl	$1, %r15d
	addq	%rsi, %rdx
	cmpl	%eax, %ecx
	je	.Lhrdbf_7185
.Lhrdbf_7182:
	cmpb	$32, (%rdx)
	je	.Lhrdbf_7183
	addl	$1, %eax
	addq	%rsi, %rdx
	cmpl	%ecx, %eax
	jne	.Lhrdbf_7182
	jmp	.Lhrdbf_7185
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7380:
	leaq	5(%rdx), %r15
	cmpq	$4095, %r15
	ja	.Lhrdbf_7142
	movl	$1717724206, 432(%rsp,%rcx)
	jmp	.Lhrdbf_7153
.Lhrdbf_7157:
	movl	$hrdbf_import_source, %edi
	call .Lhrdbf_entry_hrdbf_file_close
	testl	%eax, %eax
	je	.Lhrdbf_7255
	movq	$0, 8(%rsp)
	xorl	%r14d, %r14d
	movq	$0, 16(%rsp)
.Lhrdbf_7231:
	movq	16(%rsp), %rdi
	movq	$0, hrdbf_maintenance_view(%rip)
	movq	$0, hrdbf_maintenance_view+8(%rip)
	movl	$0, hrdbf_maintenance_view+16(%rip)
	movq	$0, hrdbf_maintenance_view+24(%rip)
	movq	$0, hrdbf_maintenance_view+48(%rip)
	movq	$0, hrdbf_maintenance_view+56(%rip)
	movl	$16842752, hrdbf_maintenance_view+36(%rip)
	movb	$0, hrdbf_maintenance_view+40(%rip)
	testq	%rdi, %rdi
	je	.Lhrdbf_7237
	movq	8(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_7238
.Lhrdbf_7237:
	testq	%r14, %r14
	je	.Lhrdbf_7240
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r14, %rdi
	movq	%r12, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_7238
.Lhrdbf_7240:
	movslq	68(%rsp), %rax
	jmp	.Lhrdbf_7138
.Lhrdbf_7381:
	call .Lhrdbf_entry_hrdbf_transfer_memo_profile
	movl	8(%rsp), %r8d
	testl	%eax, %eax
	jne	.Lhrdbf_7158
.Lhrdbf_7159:
	movl	$hrdbf_import_source, %edi
	call .Lhrdbf_entry_hrdbf_file_close
.Lhrdbf_7255:
	movq	$0, hrdbf_maintenance_view(%rip)
	movq	$0, hrdbf_maintenance_view+8(%rip)
	movl	$0, hrdbf_maintenance_view+16(%rip)
	movq	$0, hrdbf_maintenance_view+24(%rip)
	movq	$0, hrdbf_maintenance_view+48(%rip)
	movq	$0, hrdbf_maintenance_view+56(%rip)
	movl	$16842752, hrdbf_maintenance_view+36(%rip)
	movb	$0, hrdbf_maintenance_view+40(%rip)
	jmp	.Lhrdbf_7240
.Lhrdbf_7262:
	movq	$0, 24(%rsp)
	xorl	%r12d, %r12d
	jmp	.Lhrdbf_7163
.Lhrdbf_7172:
	movl	$3, %eax
	movq	%r9, %rdi
	movq	%rdx, %rsi
.Lhrdbf_7373:
	syscall
	jmp	.Lhrdbf_7159
.Lhrdbf_7268:
	movl	$0, 64(%rsp)
	xorl	%r12d, %r12d
	xorl	%r14d, %r14d
	movq	$0, 8(%rsp)
	movq	$0, 16(%rsp)
.Lhrdbf_7177:
	movl	$hrdbf_import_source, %edi
	movl	%r8d, 32(%rsp)
	call .Lhrdbf_entry_hrdbf_file_close
	movl	32(%rsp), %r8d
	testl	%eax, %eax
	je	.Lhrdbf_7230
	testq	%r13, %r13
	je	.Lhrdbf_7231
.Lhrdbf_7356:
	movq	24(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r13, %rdi
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_7231
.Lhrdbf_7238:
	call .Lhrdbf_entry_hrdbf_transfer_release.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7230:
	testq	%r13, %r13
	je	.Lhrdbf_7234
	movq	24(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r13, %rdi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_7238
.Lhrdbf_7234:
	testl	%r15d, %r15d
	movl	%r8d, %edx
	sete	%al
	xorl	$1, %edx
	andl	$1, %edx
	orl	%edx, %eax
	testb	%al, %al
	jne	.Lhrdbf_7384
	movl	hrdbf_wa_cur(%rip), %r13d
	imulq	$160912, %r13, %rax
	movl	hrdbf_wa_tab+119220(%rax), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_7385
.Lhrdbf_7242:
	movq	$0, hrdbf_maintenance_view(%rip)
	movq	$0, hrdbf_maintenance_view+8(%rip)
	movl	$0, hrdbf_maintenance_view+16(%rip)
	movq	$0, hrdbf_maintenance_view+24(%rip)
	movq	$0, hrdbf_maintenance_view+48(%rip)
	movq	$0, hrdbf_maintenance_view+56(%rip)
	movl	$16842752, hrdbf_maintenance_view+36(%rip)
	movb	$0, hrdbf_maintenance_view+40(%rip)
	testq	%r14, %r14
	je	.Lhrdbf_7243
	imulq	$160912, %rbx, %rax
	addq	$hrdbf_wa_tab, %rax
	cmpb	$0, 34056(%rax)
	movq	32984(%rax), %r10
	je	.Lhrdbf_7386
	movq	%r12, %r8
	movl	$2, %r15d
	cmpq	%r12, %r10
	jnb	.Lhrdbf_7387
.Lhrdbf_7250:
	imulq	$160912, %rbx, %r9
	movl	$18, %r13d
	addq	$hrdbf_wa_tab, %r9
	.p2align 4
	.p2align 3
.Lhrdbf_7248:
	movq	%r8, %rdx
	movq	34048(%r9), %rdi
	leaq	(%r14,%r10), %rsi
	movq	%r13, %rax
	subq	%r10, %rdx
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_7245
	testq	%rax, %rax
	jle	.Lhrdbf_7246
	cmpq	%rax, %rdx
	jb	.Lhrdbf_7246
	addq	%rax, %r10
.Lhrdbf_7245:
	cmpq	%r8, %r10
	jb	.Lhrdbf_7248
	subl	$1, %r15d
	jne	.Lhrdbf_7251
	imulq	$160912, %rbx, %r8
	movl	$11, %eax
	xorl	%edx, %edx
	addq	$hrdbf_wa_tab, %r8
	movq	32976(%r8), %rdi
	movq	32984(%r8), %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_7238
	movq	%r14, 32976(%r8)
	movl	hrdbf_wa_cur(%rip), %r13d
	movq	%r12, 32984(%r8)
	movq	%r14, 48(%r8)
	movq	%r12, 56(%r8)
.Lhrdbf_7243:
	imulq	$160912, %r13, %r13
	movl	64(%rsp), %ecx
	movq	8(%rsp), %rdx
	movq	%rbp, %rdi
	movq	16(%rsp), %rsi
	call .Lhrdbf_entry_hrdbf_transfer_publish.isra.0
	movl	hrdbf_wa_tab+119220(%r13), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_7252
.Lhrdbf_7254:
	movl	$1, %eax
	jmp	.Lhrdbf_7138
.Lhrdbf_7387:
	movl	$1, %r15d
.Lhrdbf_7251:
	xorl	%r10d, %r10d
	movl	$4, %r8d
	jmp	.Lhrdbf_7250
.Lhrdbf_7385:
	movl	$hrdbf_maintenance_view, %edi
	call .Lhrdbf_entry_hrdbf_app_maintenance_rebuild
	jmp	.Lhrdbf_7242
.Lhrdbf_7252:
	call .Lhrdbf_entry_hrdbf_app_maintenance_publish
	imulq	$160912, %rbx, %rbx
	xorl	%eax, %eax
	movl	64(%rsp), %edi
	movw	%ax, hrdbf_wa_tab+38(%rbx)
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rdi, hrdbf_wa_tab+24(%rbx)
	imulq	$160912, %rax, %rax
	movl	$0, hrdbf_wa_tab+119232(%rax)
	addq	$hrdbf_wa_tab, %rax
	movl	119236(%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbf_7254
	call .Lhrdbf_entry_hrdbf_app_cursor_replant
	jmp	.Lhrdbf_7254
.Lhrdbf_7199:
	cmpw	$0, hrdbf_wa_tab+36(%rbp)
	movq	%r12, hrdbf_import_source+24(%rip)
	je	.Lhrdbf_7222
	movq	%r12, 112(%rsp)
	movq	96(%rsp), %rbx
	movq	%r15, %r12
	xorl	%r14d, %r14d
	movl	%edx, 108(%rsp)
	movq	%rbp, %r15
	movq	%rcx, 40(%rsp)
	movq	%rsi, 48(%rsp)
	jmp	.Lhrdbf_7221
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7202:
	movzwl	hrdbf_wa_tab+36(%r15), %eax
	addq	$1, %r14
	addq	$16, %rbx
	cmpq	%rax, %r14
	jnb	.Lhrdbf_7388
.Lhrdbf_7221:
	cmpb	$77, 11(%rbx)
	jne	.Lhrdbf_7202
	leaq	4528(%rsp), %rdx
	leal	1(%r14), %esi
	movl	$hrdbf_import_source, %edi
	call .Lhrdbf_entry_hrdbf_get
	testl	%eax, %eax
	jne	.Lhrdbf_7366
	movq	4592(%rsp), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbf_7205
	movq	4536(%rsp), %rax
	movq	%rax, 88(%rsp)
	movq	hrdbf_wa_tab+32960(%r15), %rax
	cmpb	$-11, (%rax)
	je	.Lhrdbf_7389
	movl	0(%r13), %ecx
	leal	-1(%rcx), %eax
	movl	%ecx, 128(%rsp)
	cmpl	$2097151, %eax
	ja	.Lhrdbf_7366
	movl	%ecx, %eax
	salq	$9, %rax
	movq	%rax, 136(%rsp)
	cmpq	%r12, %rax
	jb	.Lhrdbf_7366
	cmpq	$1073741822, %rax
	ja	.Lhrdbf_7366
	movl	$1073741822, %esi
	subq	%rax, %rsi
	cmpq	%rdx, %rsi
	jb	.Lhrdbf_7366
	leaq	2(%rdx,%rax), %rax
	movq	%rax, 144(%rsp)
	leaq	513(%rdx), %rax
	shrq	$9, %rax
	addl	%eax, %ecx
	movl	%ecx, 132(%rsp)
.Lhrdbf_7207:
	movq	144(%rsp), %rbp
	movq	24(%rsp), %rax
	leaq	288(%rsp), %rdi
	movq	%r13, 288(%rsp)
	movq	%rdx, 120(%rsp)
	movq	%rbp, %rsi
	movq	%r12, 296(%rsp)
	subq	%r12, %rsi
	movq	%rax, 304(%rsp)
	call .Lhrdbf_entry_hrdbf_csv_reserve
	movq	304(%rsp), %rdi
	movq	288(%rsp), %r13
	movq	%rdi, 24(%rsp)
	testl	%eax, %eax
	je	.Lhrdbf_7366
	movq	296(%rsp), %rsi
	movq	120(%rsp), %rdx
	leaq	0(%r13,%rbp), %rcx
	cmpq	%rbp, %rsi
	leaq	0(%r13,%rsi), %rax
	jnb	.Lhrdbf_7218
	movq	%rcx, %rsi
	subq	%rax, %rsi
	andb	$1, %sil
	je	.Lhrdbf_7217
	movb	$0, (%rax)
	addq	$1, %rax
	cmpq	%rcx, %rax
	je	.Lhrdbf_7218
.Lhrdbf_7217:
	movb	$0, (%rax)
	addq	$2, %rax
	movb	$0, -1(%rax)
	cmpq	%rcx, %rax
	jne	.Lhrdbf_7217
.Lhrdbf_7218:
	movq	hrdbf_wa_tab+32960(%r15), %rax
	movl	132(%rsp), %r8d
	movq	136(%rsp), %rsi
	cmpb	$-11, (%rax)
	movl	%r8d, %ecx
	je	.Lhrdbf_7215
	movq	88(%rsp), %r8
	xorl	%eax, %eax
	addq	%r13, %rsi
.Lhrdbf_7216:
	movzbl	(%r8,%rax), %edi
	movb	%dil, (%rsi,%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_7216
	movw	$6682, -2(%r13,%rbp)
	movl	%ecx, 0(%r13)
.Lhrdbf_7219:
	movl	128(%rsp), %eax
	movq	%rbp, %r12
.Lhrdbf_7205:
	movq	72(%rsp), %rsi
	movq	56(%rsp), %rdi
	movl	%eax, %edx
	addq	%rsi, %rdi
	movq	%rbx, %rsi
	call .Lhrdbf_entry_hrdbf_write_memo_ptr
	testl	%eax, %eax
	je	.Lhrdbf_7202
.Lhrdbf_7366:
	movl	32(%rsp), %r15d
	movq	40(%rsp), %rbp
	movq	48(%rsp), %rbx
.Lhrdbf_7256:
	xorl	%r8d, %r8d
	xorl	%r12d, %r12d
	xorl	%r14d, %r14d
	jmp	.Lhrdbf_7177
.Lhrdbf_7270:
	movq	$0, 8(%rsp)
	xorl	%r8d, %r8d
	xorl	%r12d, %r12d
	xorl	%r14d, %r14d
	movq	$0, 16(%rsp)
	jmp	.Lhrdbf_7177
.Lhrdbf_7383:
	xorl	%r8d, %r8d
	xorl	%r12d, %r12d
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
	movq	$0, 8(%rsp)
	movq	$0, 16(%rsp)
	jmp	.Lhrdbf_7177
.Lhrdbf_7267:
	xorl	%edi, %edi
	xorl	%r9d, %r9d
	xorl	%r10d, %r10d
	xorl	%r12d, %r12d
	movl	%edi, 64(%rsp)
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
	movq	%r9, 8(%rsp)
	movq	%r10, 16(%rsp)
	jmp	.Lhrdbf_7177
.Lhrdbf_7190:
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r12d, %r12d
	xorl	%r14d, %r14d
	movq	%rcx, 16(%rsp)
	jmp	.Lhrdbf_7177
.Lhrdbf_7263:
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_7164
.Lhrdbf_7389:
	leaq	128(%rsp), %rcx
	pushq	%r11
	movq	%r12, %rsi
	movq	%r13, %rdi
	leaq	152(%rsp), %rax
	pushq	%rax
	leaq	152(%rsp), %r9
	leaq	148(%rsp), %r8
	movq	%rdx, 136(%rsp)
	call .Lhrdbf_entry_hrdbf_local_fpt_plan
	popq	%rbp
	popq	%rdx
	testl	%eax, %eax
	movq	120(%rsp), %rdx
	je	.Lhrdbf_7207
	jmp	.Lhrdbf_7366
.Lhrdbf_7388:
	movq	%r15, %rbp
	movl	108(%rsp), %edx
	movq	%r12, %r15
	movq	40(%rsp), %rcx
	movq	48(%rsp), %rsi
	movq	112(%rsp), %r12
	jmp	.Lhrdbf_7222
.Lhrdbf_7246:
	movl	$.Lhrdbf_C241, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_7382:
	movq	296(%rsp), %rax
	movq	%r9, %rdi
	movq	%rdx, %rsi
	cmpq	%rax, 152(%rsp)
	movl	$3, %eax
	jne	.Lhrdbf_7374
	jmp	.Lhrdbf_7373
.Lhrdbf_7215:
	movq	88(%rsp), %rcx
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrdbf_local_fpt_fill
	jmp	.Lhrdbf_7219
.Lhrdbf_7226:
	movl	104(%rsp), %esi
	movq	72(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_file_stamp
	testl	%eax, %eax
	jne	.Lhrdbf_7277
	movq	32(%rsp), %r9
	movq	%r12, %r8
.Lhrdbf_7258:
	movq	8(%rsp), %rdx
	movq	72(%rsp), %rsi
	movq	%r14, %rcx
	movl	$hrdbf_maintenance_view, %edi
	movq	%r9, 32(%rsp)
	call .Lhrdbf_entry_hrdbf_open_memo
	xorl	%r8d, %r8d
	movq	32(%rsp), %r14
	testl	%eax, %eax
	sete	%r8b
	jmp	.Lhrdbf_7177
.Lhrdbf_7386:
	movl	$.Lhrdbf_C240, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_7274:
	xorl	%r8d, %r8d
	xorl	%r14d, %r14d
	jmp	.Lhrdbf_7177
.Lhrdbf_7224:
	movq	56(%rsp), %rdi
	cmpq	%rdi, 80(%rsp)
	jne	.Lhrdbf_7256
	movl	104(%rsp), %esi
	movq	72(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_file_stamp
	testl	%eax, %eax
	jne	.Lhrdbf_7256
	movq	32984(%r14), %r8
	xorl	%r12d, %r12d
	movq	32976(%r14), %r14
	xorl	%r9d, %r9d
	jmp	.Lhrdbf_7258
.Lhrdbf_7384:
	movl	%r8d, 68(%rsp)
	jmp	.Lhrdbf_7231
.Lhrdbf_7277:
	xorl	%r8d, %r8d
	jmp	.Lhrdbf_7177
	.size	hrdbf_app_append_from_impl, .-hrdbf_app_append_from_impl
	.section	.rodata
	.align 8
.Lhrdbf_C242:
	.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,105,109,97,103,101,32,116,111,111,32,108,97,114,103,101,10,0
	.align 8
.Lhrdbf_C243:
	.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C244:
	.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,112,114,111,115,112,101,99,116,105,118,101,32,105,109,97,103,101,32,105,110,118,97,108,105,100,10,0
	.align 8
.Lhrdbf_C245:
	.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,119,114,105,116,101,32,102,97,105,108,101,100,59,32,114,101,115,116,111,114,101,32,98,97,99,107,117,112,10,0
	.align 8
.Lhrdbf_C246:
	.byte 104,98,99,58,32,68,66,70,32,109,97,105,110,116,101,110,97,110,99,101,32,115,110,97,112,115,104,111,116,32,114,101,108,101,97,115,101,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_app_compact, @function
hrdbf_app_compact:
.Lhrdbf_entry_hrdbf_app_compact:
	pushq	%r15
	movl	%edi, %r15d
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %r12d
	call .Lhrdbf_entry_hrdbf_app_maintenance_guard
	imulq	$160912, %r12, %rax
	movzwl	hrdbf_wa_tab+32(%rax), %r14d
	testl	%r15d, %r15d
	jne	.Lhrdbf_7428
	leaq	hrdbf_wa_tab(%rax), %rdx
	movl	16(%rdx), %esi
	testl	%esi, %esi
	je	.Lhrdbf_7428
	movq	32960(%rdx), %rax
	movzwl	34(%rdx), %edi
	xorl	%ebp, %ebp
	addq	%r14, %rax
	movq	%rax, %rdx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_7396:
	xorl	%ecx, %ecx
	cmpb	$32, (%rdx)
	sete	%cl
	addl	$1, %eax
	addq	%rdi, %rdx
	addl	%ecx, %ebp
	cmpl	%esi, %eax
	jne	.Lhrdbf_7396
	movl	%ebp, %eax
	imulq	%rdi, %rax
	addq	%rax, %r14
	leaq	1(%r14), %r13
	cmpq	$1073741824, %r13
	jbe	.Lhrdbf_7394
	movl	$.Lhrdbf_C242, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7428:
	leaq	1(%r14), %r13
	xorl	%ebp, %ebp
.Lhrdbf_7394:
	movl	$9, %ebx
	movl	$34, %r10d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movq	$-1, %r8
	movl	$3, %edx
	movq	%rbx, %rax
	movq	%r13, %rsi
	syscall
	movq	%rax, %rbx
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_7398
	testq	%rbx, %rbx
	je	.Lhrdbf_7398
	imulq	$160912, %r12, %rcx
	xorl	%eax, %eax
	xorl	%esi, %esi
	cmpw	$0, hrdbf_wa_tab+32(%rcx)
	leaq	hrdbf_wa_tab(%rcx), %rdx
	je	.Lhrdbf_7400
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_7399:
	movq	32960(%rdx), %rcx
	movzbl	(%rcx,%rax), %ecx
	movb	%cl, (%rbx,%rax)
	movzwl	32(%rdx), %esi
	addq	$1, %rax
	cmpq	%rsi, %rax
	jb	.Lhrdbf_7399
.Lhrdbf_7400:
	testl	%r15d, %r15d
	jne	.Lhrdbf_7401
	imulq	$160912, %r12, %rax
	leaq	hrdbf_wa_tab(%rax), %rdx
	movl	hrdbf_wa_tab+16(%rax), %eax
	testl	%eax, %eax
	je	.Lhrdbf_7401
	xorl	%r9d, %r9d
	.p2align 4
	.p2align 3
.Lhrdbf_7406:
	movzwl	34(%rdx), %ecx
	movzwl	32(%rdx), %r8d
	movq	%rcx, %rax
	imulq	%r9, %rax
	addq	%rax, %r8
	movq	32960(%rdx), %rax
	movzbl	(%rax,%r8), %eax
	cmpb	$42, %al
	je	.Lhrdbf_7402
	testq	%rcx, %rcx
	je	.Lhrdbf_7403
	movb	%al, (%rbx,%rsi)
	movzwl	34(%rdx), %ecx
	movl	$1, %eax
	cmpq	$1, %rcx
	jbe	.Lhrdbf_7403
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_7404:
	movq	32960(%rdx), %rcx
	addq	%r8, %rcx
	movzbl	(%rcx,%rax), %edi
	leaq	(%rsi,%rax), %rcx
	addq	$1, %rax
	movb	%dil, (%rcx,%rbx)
	movzwl	34(%rdx), %ecx
	cmpq	%rcx, %rax
	jb	.Lhrdbf_7404
.Lhrdbf_7403:
	addq	%rcx, %rsi
.Lhrdbf_7402:
	addq	$1, %r9
	cmpl	16(%rdx), %r9d
	jb	.Lhrdbf_7406
.Lhrdbf_7401:
	movb	$26, (%rbx,%rsi)
	cmpq	%r14, %rsi
	jne	.Lhrdbf_7408
	movl	%ebp, %esi
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_file_stamp
	testl	%eax, %eax
	jne	.Lhrdbf_7408
	imulq	$160912, %r12, %r12
	movq	%r13, %rdx
	movq	%rbx, %rsi
	movl	$hrdbf_maintenance_view, %edi
	leaq	hrdbf_wa_tab(%r12), %r14
	movq	32976(%r14), %rcx
	movq	32984(%r14), %r8
	call .Lhrdbf_entry_hrdbf_open_memo
	testl	%eax, %eax
	jne	.Lhrdbf_7408
	movl	$hrdbf_maintenance_view, %edi
	call .Lhrdbf_entry_hrdbf_app_maintenance_rebuild
	movq	%r13, %rdx
	movq	%rbx, %rsi
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_file_replace_image
	testl	%eax, %eax
	jne	.Lhrdbf_7431
	movq	32960(%r14), %rdi
	movq	32968(%r14), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_7432
	testl	%ebp, %ebp
	movq	%rbx, 32960(%r14)
	sete	%dl
	movq	%r13, 32968(%r14)
	movzbl	%dl, %eax
	movq	%r13, 8(%r14)
	movb	%dl, %ah
	movl	%ebp, 16(%r14)
	movq	$1, 24(%r14)
	movw	%ax, hrdbf_wa_tab+38(%r12)
	movq	%rbx, hrdbf_wa_tab(%r12)
	movq	$0, hrdbf_maintenance_view(%rip)
	movq	$0, hrdbf_maintenance_view+8(%rip)
	movl	$0, hrdbf_maintenance_view+16(%rip)
	movq	$0, hrdbf_maintenance_view+24(%rip)
	movq	$0, hrdbf_maintenance_view+48(%rip)
	movq	$0, hrdbf_maintenance_view+56(%rip)
	movl	$16842752, hrdbf_maintenance_view+36(%rip)
	movb	$0, hrdbf_maintenance_view+40(%rip)
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp .Lhrdbf_entry_hrdbf_app_maintenance_publish
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7398:
	movl	$.Lhrdbf_C243, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_7408:
	movl	$.Lhrdbf_C244, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_7431:
	movl	$.Lhrdbf_C245, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_7432:
	movl	$.Lhrdbf_C246, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_compact, .-hrdbf_app_compact
	.section	.rodata
	.align 8
.Lhrdbf_C247:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,99,114,101,97,116,105,111,110,32,112,97,116,104,32,105,115,32,105,110,118,97,108,105,100,10,0
	.align 8
.Lhrdbf_C248:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,99,114,101,97,116,105,111,110,32,112,97,116,104,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.align 8
.Lhrdbf_C249:
	.byte 104,98,99,58,32,68,66,70,32,97,110,100,32,109,101,109,111,32,112,97,116,104,115,32,109,117,115,116,32,100,105,102,102,101,114,10,0
	.align 8
.Lhrdbf_C250:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,97,117,120,105,108,105,97,114,121,32,99,114,101,97,116,105,111,110,32,102,97,105,108,101,100,32,97,110,100,32,105,116,115,32,105,110,99,111,109,112,108,101,116,101,32,102,105,108,101,32,99,111,117,108,100,32,110,111,116,32,98,101,32,114,101,109,111,118,101,100,10,0
	.align 8
.Lhrdbf_C251:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,97,117,120,105,108,105,97,114,121,32,99,114,101,97,116,105,111,110,32,102,97,105,108,101,100,32,40,110,101,119,32,102,105,108,101,115,32,111,110,108,121,41,10,0
	.align 8
.Lhrdbf_C252:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,116,97,98,108,101,32,99,114,101,97,116,105,111,110,32,102,97,105,108,101,100,32,97,110,100,32,114,111,108,108,98,97,99,107,32,99,111,117,108,100,32,110,111,116,32,114,101,109,111,118,101,32,97,108,108,32,110,101,119,32,102,105,108,101,115,10,0
	.align 8
.Lhrdbf_C253:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,116,97,98,108,101,32,99,114,101,97,116,105,111,110,32,102,97,105,108,101,100,32,40,110,101,119,32,102,105,108,101,115,32,111,110,108,121,41,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_creatememo
	.type	hrdbf_app_creatememo, @function
hrdbf_app_creatememo:
.Lhrdbf_entry_hrdbf_app_creatememo:
	pushq	%r12
	pushq	%rbp
	movq	%rcx, %rbp
	pushq	%rbx
	movq	%rdx, %rbx
	subq	$8192, %rsp
	testq	%rcx, %rcx
	je	.Lhrdbf_7454
	cmpb	$-11, (%rdx)
	je	.Lhrdbf_7455
.Lhrdbf_7454:
	movl	$100, %r8d
	xorl	%r10d, %r10d
	movl	$98, %r9d
.Lhrdbf_7434:
	leaq	-1(%rsi), %rax
	cmpq	$4090, %rax
	ja	.Lhrdbf_7435
	cmpb	$47, -1(%rdi,%rsi)
	je	.Lhrdbf_7435
	xorl	%eax, %eax
	jmp	.Lhrdbf_7436
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7457:
	movq	%rdx, %rax
.Lhrdbf_7436:
	movzbl	(%rdi,%rax), %edx
	testb	%dl, %dl
	je	.Lhrdbf_7465
	movb	%dl, (%rsp,%rax)
	leaq	1(%rax), %rdx
	cmpq	%rdx, %rsi
	jne	.Lhrdbf_7457
	movb	$0, (%rsp,%rdx)
	movq	%rdx, %rcx
	.p2align 4
	.p2align 3
.Lhrdbf_7442:
	movq	%rcx, %rdi
	subq	$1, %rcx
	movzbl	(%rsp,%rcx), %esi
	cmpb	$47, %sil
	je	.Lhrdbf_7438
	cmpb	$46, %sil
	je	.Lhrdbf_7466
	testq	%rcx, %rcx
	jne	.Lhrdbf_7442
.Lhrdbf_7438:
	leaq	2(%rax), %rdi
	leaq	3(%rax), %r11
	addq	$4, %rax
.Lhrdbf_7445:
	xorl	%ecx, %ecx
	leaq	4096(%rsp), %r12
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_7447:
	movzbl	(%rsp,%rcx), %esi
	movb	%sil, (%r12,%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rdx
	jne	.Lhrdbf_7447
.Lhrdbf_7448:
	movb	$46, 4096(%rsp,%rdx)
	testl	%r10d, %r10d
	movl	$hrdbf_app_empty_memo, %esi
	movb	%r8b, 4096(%rsp,%rdi)
	movq	%r12, %rdi
	movb	%r9b, 4096(%rsp,%r11)
	movb	$116, 4096(%rsp,%rax)
	movl	$hrdbf_app_empty_fpt, %eax
	cmovne	%rax, %rsi
	movb	$0, 4100(%rsp,%rdx)
	movl	$512, %edx
	call .Lhrdbf_entry_hrdbf_app_create_new
	cmpl	$-1, %eax
	je	.Lhrdbf_7467
	testl	%eax, %eax
	je	.Lhrdbf_7468
	movq	%rbp, %rdx
	movq	%rbx, %rsi
	movq	%rsp, %rdi
	call .Lhrdbf_entry_hrdbf_app_create_new
	movl	%eax, %r8d
	cmpl	$1, %eax
	je	.Lhrdbf_7451
	xorl	%edx, %edx
	movl	$87, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
	syscall
	cmpl	$-1, %r8d
	je	.Lhrdbf_7460
	testq	%rax, %rax
	js	.Lhrdbf_7460
	movl	$.Lhrdbf_C253, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7460:
	movl	$.Lhrdbf_C252, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7451:
	addq	$8192, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7466:
	subq	%rcx, %rdx
	leaq	1(%rdi), %r11
	leaq	2(%rdi), %rax
	cmpq	$4, %rdx
	jne	.Lhrdbf_7441
	cmpb	%r8b, (%rsp,%rdi)
	je	.Lhrdbf_7469
.Lhrdbf_7441:
	movq	%rcx, %rdx
	testq	%rcx, %rcx
	jne	.Lhrdbf_7445
	leaq	4096(%rsp), %r12
	jmp	.Lhrdbf_7448
.Lhrdbf_7455:
	movl	$102, %r8d
	movl	$1, %r10d
	movl	$112, %r9d
	jmp	.Lhrdbf_7434
.Lhrdbf_7469:
	cmpb	%r9b, (%rsp,%r11)
	jne	.Lhrdbf_7441
	cmpb	$116, (%rsp,%rax)
	jne	.Lhrdbf_7441
	movl	$.Lhrdbf_C249, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7465:
	movl	$.Lhrdbf_C248, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_7435:
	movl	$.Lhrdbf_C247, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_7468:
	movl	$.Lhrdbf_C251, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_7467:
	movl	$.Lhrdbf_C250, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_creatememo, .-hrdbf_app_creatememo
	.section	.rodata
.Lhrdbf_C254:
	.byte 104,98,99,58,32,68,66,70,47,78,84,88,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_close
	.type	hrdbf_app_close, @function
hrdbf_app_close:
.Lhrdbf_entry_hrdbf_app_close:
	movl	hrdbf_callback_mode(%rip), %eax
	pushq	%rbp
	pushq	%rbx
	testl	%eax, %eax
	jne	.Lhrdbf_7474
	call .Lhrdbf_entry_hrdbf_app_clear_view
	movl	hrdbf_wa_cur(%rip), %ebp
	xorl	%edi, %edi
	imulq	$160912, %rbp, %rbp
	leaq	hrdbf_wa_tab(%rbp), %rbx
	movl	$0, hrdbf_wa_tab+156352(%rbp)
	call .Lhrdbf_entry_hrdbf_app_close_orders
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_file_close
	movq	$0, hrdbf_wa_tab+119232(%rbp)
	movq	$0, hrdbf_wa_tab+119224(%rbp)
	movl	%eax, %edx
	movl	hrdbf_wa_tab+119216(%rbp), %eax
	movl	$0, hrdbf_wa_tab+156344(%rbp)
	movl	$0, hrdbf_wa_tab+156356(%rbp)
	salq	$12, %rax
	movb	$0, hrdbf_wa_tab+123576(%rbp,%rax)
	movq	$0, hrdbf_wa_tab+156424(%rbp)
	testl	%edx, %edx
	jne	.Lhrdbf_7475
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_7474:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_7475:
	movl	$.Lhrdbf_C254, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_close, .-hrdbf_app_close
	.p2align 4
	.globl	hrdbf_app_close_all
	.type	hrdbf_app_close_all, @function
hrdbf_app_close_all:
.Lhrdbf_entry_hrdbf_app_close_all:
	pushq	%rbx
	movl	hrdbf_callback_mode(%rip), %ebx
	testl	%ebx, %ebx
	jne	.Lhrdbf_7483
	.p2align 4
	.p2align 3
.Lhrdbf_7477:
	movl	%ebx, hrdbf_wa_cur(%rip)
	addl	$1, %ebx
	call .Lhrdbf_entry_hrdbf_app_close
	cmpl	$8, %ebx
	jne	.Lhrdbf_7477
	movl	$0, hrdbf_wa_cur(%rip)
	popq	%rbx
	ret
.Lhrdbf_7483:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_close_all, .-hrdbf_app_close_all
	.p2align 4
	.globl	hrdbf_app_neterr
	.type	hrdbf_app_neterr, @function
hrdbf_app_neterr:
.Lhrdbf_entry_hrdbf_app_neterr:
	movl	hrdbf_neterr(%rip), %eax
	testq	%rdi, %rdi
	js	.Lhrdbf_7485
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_7487
	xorl	%edx, %edx
	testq	%rdi, %rdi
	setne	%dl
	movl	%edx, hrdbf_neterr(%rip)
.Lhrdbf_7485:
	ret
.Lhrdbf_7487:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_neterr, .-hrdbf_app_neterr
	.p2align 4
	.globl	hrdbf_app_alias_stage
	.type	hrdbf_app_alias_stage, @function
hrdbf_app_alias_stage:
.Lhrdbf_entry_hrdbf_app_alias_stage:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_7496
	cmpq	$63, %rsi
	ja	.Lhrdbf_7490
	xorl	%eax, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_7492
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_7491:
	movzbl	(%rdi,%rax), %edx
	addq	$1, %rax
	movb	%dl, hrdbf_app_stage-1(%rax)
	cmpq	%rax, %rsi
	jne	.Lhrdbf_7491
.Lhrdbf_7492:
	movq	%rsi, hrdbf_app_stage_len(%rip)
	movl	$1, hrdbf_app_stage_set(%rip)
	ret
.Lhrdbf_7496:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_7490:
	movl	$.Lhrdbf_C216, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_alias_stage, .-hrdbf_app_alias_stage
	.section	.rodata
	.align 8
.Lhrdbf_C255:
	.byte 104,98,99,58,32,68,66,70,32,100,114,105,118,101,114,32,109,117,115,116,32,98,101,32,68,66,70,78,84,88,32,111,114,32,68,66,70,67,68,88,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_driver_mode
	.type	hrdbf_app_driver_mode, @function
hrdbf_app_driver_mode:
.Lhrdbf_entry_hrdbf_app_driver_mode:
	call .Lhrdbf_entry_hrdbf_driver_mode
	cmpl	$-1, %eax
	je	.Lhrdbf_7499
	cltq
	ret
.Lhrdbf_7499:
	movl	$.Lhrdbf_C255, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_driver_mode, .-hrdbf_app_driver_mode
	.section	.rodata
	.align 8
.Lhrdbf_C256:
	.byte 104,98,99,58,32,82,100,100,83,101,116,68,101,102,97,117,108,116,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_rdddefault
	.type	hrdbf_app_rdddefault, @function
hrdbf_app_rdddefault:
.Lhrdbf_entry_hrdbf_app_rdddefault:
	pushq	%rbx
	movq	%rdx, %r10
	call .Lhrdbf_entry_hrdbf_driver_mode
	movl	%eax, %ebx
	cmpl	$1, %eax
	jbe	.Lhrdbf_7507
.Lhrdbf_7501:
	movl	hrdbf_default_cdx(%rip), %eax
	movl	$.Lhrdbf_C12, %edi
	movl	$6, %esi
	testl	%eax, %eax
	movl	$.Lhrdbf_C13, %eax
	cmovne	%rax, %rdi
	call	*%r10
	testq	%rax, %rax
	je	.Lhrdbf_7508
	cmpl	$1, %ebx
	jbe	.Lhrdbf_7509
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7509:
	movl	%ebx, hrdbf_default_cdx(%rip)
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7507:
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	je	.Lhrdbf_7501
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_7508:
	movl	$.Lhrdbf_C256, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_rdddefault, .-hrdbf_app_rdddefault
	.p2align 4
	.globl	hrdbf_app_open
	.type	hrdbf_app_open, @function
hrdbf_app_open:
.Lhrdbf_entry_hrdbf_app_open:
	xorl	%r9d, %r9d
	jmp .Lhrdbf_entry_hrdbf_app_open_staged
	.size	hrdbf_app_open, .-hrdbf_app_open
	.p2align 4
	.globl	hrdbf_app_try_open
	.type	hrdbf_app_try_open, @function
hrdbf_app_try_open:
.Lhrdbf_entry_hrdbf_app_try_open:
	movl	$1, %r9d
	jmp .Lhrdbf_entry_hrdbf_app_open_staged
	.size	hrdbf_app_try_open, .-hrdbf_app_try_open
	.section	.rodata
	.align 8
.Lhrdbf_C257:
	.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,32,111,117,116,115,105,100,101,32,116,104,101,32,56,32,115,117,112,112,111,114,116,101,100,32,119,111,114,107,97,114,101,97,115,10,0
	.align 8
.Lhrdbf_C258:
	.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,32,48,32,119,105,116,104,32,97,108,108,32,56,32,115,117,112,112,111,114,116,101,100,32,119,111,114,107,97,114,101,97,115,32,111,112,101,110,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_select
	.type	hrdbf_app_select, @function
hrdbf_app_select:
.Lhrdbf_entry_hrdbf_app_select:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_7522
	testq	%rdi, %rdi
	jne	.Lhrdbf_7514
	movl	$hrdbf_wa_tab+40, %edx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_7516:
	cmpb	$0, (%rdx)
	je	.Lhrdbf_7515
	addl	$1, %eax
	addq	$160912, %rdx
	cmpl	$8, %eax
	jne	.Lhrdbf_7516
	movl	$.Lhrdbf_C258, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7514:
	leaq	-1(%rdi), %rax
	cmpq	$7, %rax
	ja	.Lhrdbf_7523
	leal	-1(%rdi), %eax
.Lhrdbf_7515:
	movl	%eax, hrdbf_wa_cur(%rip)
	ret
.Lhrdbf_7522:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_7523:
	movl	$.Lhrdbf_C257, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_select, .-hrdbf_app_select
	.p2align 4
	.globl	hrdbf_app_alias_area
	.type	hrdbf_app_alias_area, @function
hrdbf_app_alias_area:
.Lhrdbf_entry_hrdbf_app_alias_area:
	xorl	%ecx, %ecx
	xorl	%r10d, %r10d
	jmp	.Lhrdbf_7531
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7525:
	addl	$1, %r10d
	addq	$160912, %rcx
	cmpl	$8, %r10d
	je	.Lhrdbf_7537
.Lhrdbf_7531:
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	je	.Lhrdbf_7525
	cmpq	%rsi, hrdbf_wa_tab+156424(%rcx)
	jne	.Lhrdbf_7525
	testq	%rsi, %rsi
	je	.Lhrdbf_7526
	xorl	%edx, %edx
	jmp	.Lhrdbf_7529
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7538:
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	je	.Lhrdbf_7526
.Lhrdbf_7529:
	movzbl	(%rdi,%rdx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	cmpb	%al, hrdbf_wa_tab+156360(%rdx,%rcx)
	je	.Lhrdbf_7538
	cmpq	%rdx, %rsi
	jne	.Lhrdbf_7525
.Lhrdbf_7526:
	leal	1(%r10), %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7537:
	xorl	%eax, %eax
	ret
	.size	hrdbf_app_alias_area, .-hrdbf_app_alias_area
	.section	.rodata
	.align 8
.Lhrdbf_C259:
	.byte 104,98,99,58,32,68,66,70,32,83,69,76,69,67,84,58,32,97,108,105,97,115,32,105,115,32,110,111,116,32,111,112,101,110,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_select_alias
	.type	hrdbf_app_select_alias, @function
hrdbf_app_select_alias:
.Lhrdbf_entry_hrdbf_app_select_alias:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_7542
	call .Lhrdbf_entry_hrdbf_app_alias_area
	testq	%rax, %rax
	je	.Lhrdbf_7543
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	ret
.Lhrdbf_7542:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_7543:
	movl	$.Lhrdbf_C259, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_select_alias, .-hrdbf_app_select_alias
	.p2align 4
	.globl	hrdbf_app_alias_enter
	.type	hrdbf_app_alias_enter, @function
hrdbf_app_alias_enter:
.Lhrdbf_entry_hrdbf_app_alias_enter:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_7550
	call .Lhrdbf_entry_hrdbf_app_alias_area
	testq	%rax, %rax
	je	.Lhrdbf_7544
	movl	hrdbf_wa_cur(%rip), %edx
	subl	$1, %eax
	movl	%eax, hrdbf_wa_cur(%rip)
	leaq	1(%rdx), %rax
.Lhrdbf_7544:
	ret
.Lhrdbf_7550:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_alias_enter, .-hrdbf_app_alias_enter
	.p2align 4
	.globl	hrdbf_app_selected
	.type	hrdbf_app_selected, @function
hrdbf_app_selected:
.Lhrdbf_entry_hrdbf_app_selected:
	movl	hrdbf_wa_cur(%rip), %eax
	addq	$1, %rax
	ret
	.size	hrdbf_app_selected, .-hrdbf_app_selected
	.p2align 4
	.globl	hrdbf_app_used
	.type	hrdbf_app_used, @function
hrdbf_app_used:
.Lhrdbf_entry_hrdbf_app_used:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	setne	%al
	movzbl	%al, %eax
	ret
	.size	hrdbf_app_used, .-hrdbf_app_used
	.section	.rodata
.Lhrdbf_C260:
	.string	""
	.section	.rodata
	.align 8
.Lhrdbf_C261:
	.byte 104,98,99,58,32,68,66,70,32,97,108,105,97,115,32,115,116,114,105,110,103,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_alias
	.type	hrdbf_app_alias, @function
hrdbf_app_alias:
.Lhrdbf_entry_hrdbf_app_alias:
	subq	$8, %rsp
	movq	%rsi, %rax
	testq	%rdi, %rdi
	jne	.Lhrdbf_7554
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$160912, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	jne	.Lhrdbf_7561
.Lhrdbf_7559:
	xorl	%esi, %esi
	movl	$.Lhrdbf_C260, %edi
.Lhrdbf_7556:
	call	*%rax
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.Lhrdbf_7562
	movl	$4, %esi
	addq	$8, %rsp
	movq	%rsi, %rax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7554:
	subq	$1, %rdi
	cmpq	$7, %rdi
	ja	.Lhrdbf_7559
	imulq	$160912, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	cmpb	$0, 40(%rdi)
	je	.Lhrdbf_7559
.Lhrdbf_7561:
	movq	156424(%rdi), %rsi
	addq	$156360, %rdi
	jmp	.Lhrdbf_7556
.Lhrdbf_7562:
	movl	$.Lhrdbf_C261, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_alias, .-hrdbf_app_alias
	.p2align 4
	.globl	hrdbf_app_setdel
	.type	hrdbf_app_setdel, @function
hrdbf_app_setdel:
.Lhrdbf_entry_hrdbf_app_setdel:
	movslq	hrdbf_app_set_del(%rip), %rax
	testq	%rdi, %rdi
	js	.Lhrdbf_7563
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_7566
	xorl	%edx, %edx
	testq	%rdi, %rdi
	setne	%dl
	movl	%edx, hrdbf_app_set_del(%rip)
.Lhrdbf_7563:
	ret
.Lhrdbf_7566:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_setdel, .-hrdbf_app_setdel
	.section	.rodata
	.align 8
.Lhrdbf_C262:
	.byte 104,98,99,58,32,117,110,115,117,112,112,111,114,116,101,100,32,68,66,70,32,102,105,108,116,101,114,32,101,120,112,114,101,115,115,105,111,110,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_filter
	.type	hrdbf_app_filter, @function
hrdbf_app_filter:
.Lhrdbf_entry_hrdbf_app_filter:
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_7578
	movl	hrdbf_wa_cur(%rip), %r13d
	movq	%rsi, %rbx
	imulq	$160912, %r13, %r12
	cmpb	$0, hrdbf_wa_tab+40(%r12)
	leaq	hrdbf_wa_tab(%r12), %rsi
	je	.Lhrdbf_7579
	movq	%rdi, %rbp
	movq	%rbx, %rcx
	leaq	hrdbf_wa_tab+156432(%r12), %rdi
	movq	%rbp, %rdx
	call .Lhrdbf_entry_hrntx_filter_compile
	testl	%eax, %eax
	je	.Lhrdbf_7570
	xorl	%eax, %eax
	testq	%rbx, %rbx
	je	.Lhrdbf_7572
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_7571:
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+156808(%r12,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.Lhrdbf_7571
.Lhrdbf_7572:
	imulq	$160912, %r13, %rax
	movq	%rbx, hrdbf_wa_tab+160904(%rax)
	movq	$0, hrdbf_wa_tab+156480(%rax)
	movq	$0, hrdbf_wa_tab+156800(%rax)
	addq	$8, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
.Lhrdbf_7578:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_7570:
	movl	$.Lhrdbf_C262, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_7579:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_filter, .-hrdbf_app_filter
	.section	.rodata
	.align 8
.Lhrdbf_C263:
	.byte 104,98,99,58,32,68,66,70,32,102,105,108,116,101,114,32,114,101,113,117,105,114,101,115,32,97,32,110,111,110,45,110,117,108,108,32,99,111,100,101,32,112,111,105,110,116,101,114,10,0
	.align 8
.Lhrdbf_C264:
	.byte 104,98,99,58,32,68,66,70,32,102,105,108,116,101,114,32,116,101,120,116,32,101,120,99,101,101,100,115,32,115,116,111,114,97,103,101,32,108,105,109,105,116,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_filter_block_text
	.type	hrdbf_app_filter_block_text, @function
hrdbf_app_filter_block_text:
.Lhrdbf_entry_hrdbf_app_filter_block_text:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_7594
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$160912, %r8, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_7595
	testq	%rdi, %rdi
	je	.Lhrdbf_7596
	cmpq	$4096, %rdx
	ja	.Lhrdbf_7584
	testq	%rsi, %rsi
	jne	.Lhrdbf_7589
	testq	%rdx, %rdx
	jne	.Lhrdbf_7584
.Lhrdbf_7587:
	imulq	$160912, %r8, %rax
	movq	%rdx, hrdbf_wa_tab+160904(%rax)
	movl	$0, hrdbf_wa_tab+156476(%rax)
	movq	%rdi, hrdbf_wa_tab+156800(%rax)
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7589:
	testq	%rdx, %rdx
	je	.Lhrdbf_7587
	imulq	$160912, %r8, %r9
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_7588:
	movzbl	(%rsi,%rax), %ecx
	movb	%cl, hrdbf_wa_tab+156808(%r9,%rax)
	addq	$1, %rax
	cmpq	%rax, %rdx
	jne	.Lhrdbf_7588
	jmp	.Lhrdbf_7587
.Lhrdbf_7584:
	movl	$.Lhrdbf_C264, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_7596:
	movl	$.Lhrdbf_C263, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_7595:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_7594:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_filter_block_text, .-hrdbf_app_filter_block_text
	.p2align 4
	.globl	hrdbf_app_filter_block
	.type	hrdbf_app_filter_block, @function
hrdbf_app_filter_block:
.Lhrdbf_entry_hrdbf_app_filter_block:
	xorl	%edx, %edx
	xorl	%esi, %esi
	call .Lhrdbf_entry_hrdbf_app_filter_block_text
	movl	$1, %eax
	ret
	.size	hrdbf_app_filter_block, .-hrdbf_app_filter_block
	.p2align 4
	.globl	hrdbf_app_ordcondset
	.type	hrdbf_app_ordcondset, @function
hrdbf_app_ordcondset:
.Lhrdbf_entry_hrdbf_app_ordcondset:
	pushq	%r15
	xorl	%eax, %eax
	pushq	%r14
	pushq	%r13
	movq	%rcx, %r13
	movl	$26, %ecx
	pushq	%r12
	pushq	%rbp
	movq	%rdi, %rbp
	pushq	%rbx
	subq	$216, %rsp
	movl	hrdbf_callback_mode(%rip), %r10d
	movq	%rsp, %rdi
	rep stosq
	testl	%r10d, %r10d
	jne	.Lhrdbf_7621
	movl	hrdbf_wa_cur(%rip), %r12d
	movq	%rdx, %r14
	imulq	$160912, %r12, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_7604
	movq	%rsi, %rbx
	cmpq	$200, %rsi
	ja	.Lhrdbf_7604
	movq	%rsp, %r8
	testq	%r13, %r13
	je	.Lhrdbf_7603
	movl	119464(%rdx), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbf_7604
	testq	%rsi, %rsi
	jne	.Lhrdbf_7604
	movl	34028(%rdx), %edi
	testl	%edi, %edi
	je	.Lhrdbf_7604
	movl	156356(%rdx), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_7604
.Lhrdbf_7605:
	imulq	$160912, %r12, %rsi
	xorl	%ecx, %ecx
	movq	%rbp, %rdx
	movq	%r8, %rdi
	addq	$hrdbf_wa_tab, %rsi
	call .Lhrdbf_entry_hrntx_filter_compile
	testl	%eax, %eax
	je	.Lhrdbf_7604
	.p2align 4
	.p2align 3
.Lhrdbf_7608:
	imulq	$160912, %r12, %r12
	xorl	%eax, %eax
	movq	%rbx, hrdbf_wa_tab+119256(%r12)
	addq	$hrdbf_wa_tab, %r12
	testq	%r14, %r14
	setne	%al
	movl	%eax, 119244(%r12)
	xorl	%eax, %eax
	testq	%r13, %r13
	setne	%al
	movl	%eax, 119248(%r12)
	movl	$1, %eax
	jmp	.Lhrdbf_7598
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7603:
	movl	34028(%rdx), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_7622
	.p2align 4
	.p2align 3
.Lhrdbf_7604:
	xorl	%eax, %eax
.Lhrdbf_7598:
	addq	$216, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7622:
	movl	156356(%rdx), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_7604
	testq	%rsi, %rsi
	je	.Lhrdbf_7605
	movq	%rbp, %rax
	leaq	(%rsi,%rbp), %rdx
	jmp	.Lhrdbf_7606
	.p2align 4
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7624:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_7623
.Lhrdbf_7606:
	cmpb	$0, (%rax)
	jne	.Lhrdbf_7624
	jmp	.Lhrdbf_7604
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7623:
	imulq	$160912, %r12, %r15
	movq	%rbx, %rcx
	movq	%rbp, %rdx
	movq	%r8, %rdi
	leaq	hrdbf_wa_tab(%r15), %rsi
	call .Lhrdbf_entry_hrntx_filter_compile
	testl	%eax, %eax
	je	.Lhrdbf_7604
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_7607:
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+119264(%r15,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.Lhrdbf_7607
	jmp	.Lhrdbf_7608
.Lhrdbf_7621:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_ordcondset, .-hrdbf_app_ordcondset
	.p2align 4
	.globl	hrdbf_app_order_clear
	.type	hrdbf_app_order_clear, @function
hrdbf_app_order_clear:
.Lhrdbf_entry_hrdbf_app_order_clear:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_7628
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_7629
	xorl	%edi, %edi
	cmpl	$1, 156344(%rdx)
	sete	%dil
	jmp .Lhrdbf_entry_hrdbf_app_close_orders
.Lhrdbf_7628:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_7629:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_order_clear, .-hrdbf_app_order_clear
	.p2align 4
	.globl	hrdbf_app_set_found
	.type	hrdbf_app_set_found, @function
hrdbf_app_set_found:
.Lhrdbf_entry_hrdbf_app_set_found:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_7633
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_7634
	xorl	%eax, %eax
	testq	%rdi, %rdi
	setne	%al
	movl	%eax, 119232(%rdx)
	ret
.Lhrdbf_7633:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_7634:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_set_found, .-hrdbf_app_set_found
	.p2align 4
	.globl	hrdbf_app_found
	.type	hrdbf_app_found, @function
hrdbf_app_found:
.Lhrdbf_entry_hrdbf_app_found:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_7637
	movl	119232(%rdx), %eax
	ret
.Lhrdbf_7637:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_found, .-hrdbf_app_found
	.p2align 4
	.globl	hrdbf_app_recno
	.type	hrdbf_app_recno, @function
hrdbf_app_recno:
.Lhrdbf_entry_hrdbf_app_recno:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_7640
	movq	24(%rdx), %rax
	ret
.Lhrdbf_7640:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_recno, .-hrdbf_app_recno
	.p2align 4
	.globl	hrdbf_app_valtype_pos
	.type	hrdbf_app_valtype_pos, @function
hrdbf_app_valtype_pos:
.Lhrdbf_entry_hrdbf_app_valtype_pos:
	movl	hrdbf_wa_cur(%rip), %ecx
	leaq	-1(%rdi), %r8
	imulq	$10057, %rcx, %rax
	leaq	3(%rax,%rdi), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+11(%rax), %eax
	leal	-66(%rax), %edx
	cmpb	$7, %dl
	ja	.Lhrdbf_7642
	movl	$145, %esi
	movl	$hrdbf_app_vt_n, %eax
	btq	%rdx, %rsi
	jnc	.Lhrdbf_7644
.Lhrdbf_7643:
	movl	$1, %edx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7642:
	cmpb	$64, %al
	jne	.Lhrdbf_7647
.Lhrdbf_7646:
	movl	$hrdbf_app_vt_t, %eax
	movl	$1, %edx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7647:
	cmpb	$61, %al
	je	.Lhrdbf_7646
.Lhrdbf_7644:
	imulq	$10057, %rcx, %rax
	addq	%r8, %rax
	salq	$4, %rax
	addq	$hrdbf_wa_tab+75, %rax
	jmp	.Lhrdbf_7643
	.size	hrdbf_app_valtype_pos, .-hrdbf_app_valtype_pos
	.p2align 4
	.globl	hrdbf_app_lastrec
	.type	hrdbf_app_lastrec, @function
hrdbf_app_lastrec:
.Lhrdbf_entry_hrdbf_app_lastrec:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_7650
	movl	16(%rdx), %eax
	ret
.Lhrdbf_7650:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_lastrec, .-hrdbf_app_lastrec
	.p2align 4
	.globl	hrdbf_app_reccount
	.type	hrdbf_app_reccount, @function
hrdbf_app_reccount:
.Lhrdbf_entry_hrdbf_app_reccount:
	movl	hrdbf_wa_cur(%rip), %eax
	xorl	%edx, %edx
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_7651
	movl	hrdbf_wa_tab+16(%rax), %edx
.Lhrdbf_7651:
	movq	%rdx, %rax
	ret
	.size	hrdbf_app_reccount, .-hrdbf_app_reccount
	.p2align 4
	.globl	hrdbf_app_fcount
	.type	hrdbf_app_fcount, @function
hrdbf_app_fcount:
.Lhrdbf_entry_hrdbf_app_fcount:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_7656
	movzwl	36(%rdx), %eax
	ret
.Lhrdbf_7656:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_fcount, .-hrdbf_app_fcount
	.p2align 4
	.globl	hrdbf_app_goto
	.type	hrdbf_app_goto, @function
hrdbf_app_goto:
.Lhrdbf_entry_hrdbf_app_goto:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_7665
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$160912, %rdx, %rax
	addq	$hrdbf_wa_tab, %rax
	cmpb	$0, 40(%rax)
	movl	119216(%rax), %ecx
	je	.Lhrdbf_7666
	movl	$0, 119232(%rax)
	movl	16(%rax), %esi
	testq	%rdi, %rdi
	jle	.Lhrdbf_7660
	xorl	%eax, %eax
	cmpq	%rdi, %rsi
	jb	.Lhrdbf_7660
.Lhrdbf_7661:
	imulq	$160912, %rdx, %rdx
	movb	%al, hrdbf_wa_tab+39(%rdx)
	movb	%al, hrdbf_wa_tab+38(%rdx)
	movq	%rcx, %rax
	salq	$4, %rax
	movq	%rdi, hrdbf_wa_tab+24(%rdx)
	subq	%rcx, %rax
	salq	$7, %rax
	cmpq	$0, hrdbf_wa_tab+34224(%rdx,%rax)
	je	.Lhrdbf_7662
	movl	hrdbf_wa_tab+119236(%rdx), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_7667
.Lhrdbf_7662:
	addq	$8, %rsp
	jmp .Lhrdbf_entry_hrdbf_app_sync_relation
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7660:
	leaq	1(%rsi), %rdi
	movl	$1, %eax
	jmp	.Lhrdbf_7661
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7667:
	call .Lhrdbf_entry_hrdbf_app_cursor_replant
	addq	$8, %rsp
	jmp .Lhrdbf_entry_hrdbf_app_sync_relation
.Lhrdbf_7666:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_7665:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_goto, .-hrdbf_app_goto
	.section	.rodata
	.align 8
.Lhrdbf_C265:
	.byte 104,98,99,58,32,68,66,70,32,114,101,108,97,116,105,111,110,32,99,104,105,108,100,32,111,114,100,101,114,32,99,104,97,110,103,101,100,32,111,114,32,117,110,115,117,112,112,111,114,116,101,100,10,0
	.align 8
.Lhrdbf_C266:
	.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,110,117,109,101,114,105,99,32,114,101,108,97,116,105,111,110,32,107,101,121,10,0
	.text
	.p2align 4
	.type	hrdbf_app_sync_relation, @function
hrdbf_app_sync_relation:
.Lhrdbf_entry_hrdbf_app_sync_relation:
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_7693
	pushq	%r15
	movl	$hrdbf_wa_tab, %r15d
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	xorl	%ebx, %ebx
	subq	$56, %rsp
	movl	hrdbf_wa_cur(%rip), %r14d
	imulq	$10057, %r14, %rax
	movq	%r14, %r12
	imulq	$160912, %r14, %rbp
	movq	%rax, 8(%rsp)
	leaq	hrdbf_wa_tab(%rbp), %r13
	.p2align 4
	.p2align 3
.Lhrdbf_7680:
	movl	hrdbf_wa_tab+156640(%rbp,%rbx,4), %r9d
	movq	$0, 40(%rsp)
	testl	%r9d, %r9d
	je	.Lhrdbf_7670
	cmpb	$0, 40(%r15)
	je	.Lhrdbf_7671
	movq	%r15, %rdx
	movl	%r9d, %esi
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrdbf_app_relation_shape
	testl	%eax, %eax
	je	.Lhrdbf_7671
	movq	hrdbf_wa_tab+24(%rbp), %rax
	movl	%ebx, %ecx
	testq	%rax, %rax
	je	.Lhrdbf_7673
	movl	hrdbf_wa_tab+16(%rbp), %esi
	cmpq	%rax, %rsi
	jb	.Lhrdbf_7673
	cmpb	$0, hrdbf_wa_tab+39(%rbp)
	jne	.Lhrdbf_7673
	movzwl	hrdbf_wa_tab+34(%rbp), %esi
	subq	$1, %rax
	movzwl	hrdbf_wa_tab+32(%rbp), %edx
	subl	$1, %r9d
	imulq	%rsi, %rax
	addq	%rdx, %rax
	imulq	$10057, %r14, %rdx
	leaq	4(%rdx,%r9), %rdx
	salq	$4, %rdx
	leaq	hrdbf_wa_tab(%rdx), %rsi
	movzwl	hrdbf_wa_tab+14(%rdx), %edx
	addq	%rdx, %rax
	addq	hrdbf_wa_tab(%rbp), %rax
	movq	%rax, %rdi
	je	.Lhrdbf_7673
	cmpb	$78, 11(%rsi)
	je	.Lhrdbf_7696
	movzbl	12(%rsi), %esi
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	movl	%ebx, hrdbf_wa_cur(%rip)
	call .Lhrdbf_entry_hrdbf_app_seek_encoded
	jmp	.Lhrdbf_7676
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7673:
	xorl	%edi, %edi
	movl	%ecx, hrdbf_wa_cur(%rip)
	call .Lhrdbf_entry_hrdbf_app_goto
.Lhrdbf_7676:
	movl	%r12d, hrdbf_wa_cur(%rip)
.Lhrdbf_7670:
	addq	$1, %rbx
	addq	$160912, %r15
	cmpq	$8, %rbx
	jne	.Lhrdbf_7680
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
.Lhrdbf_7693:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7696:
	movq	8(%rsp), %rax
	leaq	40(%rsp), %rdx
	movq	%r9, 16(%rsp)
	movl	%ebx, 28(%rsp)
	leaq	4(%rax,%r9), %rsi
	salq	$4, %rsi
	addq	$hrdbf_wa_tab, %rsi
	call .Lhrdbf_entry_hrdbf_number
	movq	16(%rsp), %r9
	movl	28(%rsp), %ecx
	testl	%eax, %eax
	jne	.Lhrdbf_7697
	movl	119236(%r15), %eax
	movq	40(%rsp), %rsi
	movl	%ebx, hrdbf_wa_cur(%rip)
	testl	%eax, %eax
	je	.Lhrdbf_7678
	movl	119216(%r15), %edx
	imulq	$160912, %rcx, %rcx
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	salq	$7, %rax
	cmpq	$0, hrdbf_wa_tab+34224(%rax,%rcx)
	je	.Lhrdbf_7678
	imulq	$10057, %r14, %rax
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	leaq	4(%rax,%r9), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+13(%rax), %edi
	salq	$8, %rdi
	orq	$12, %rdi
	call .Lhrdbf_entry_hrdbf_app_seek_dyn
	jmp	.Lhrdbf_7676
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7678:
	movq	%rsi, %rdi
	call .Lhrdbf_entry_hrdbf_app_goto
	jmp	.Lhrdbf_7676
.Lhrdbf_7671:
	movl	$.Lhrdbf_C265, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_7697:
	movl	$.Lhrdbf_C266, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_sync_relation, .-hrdbf_app_sync_relation
	.p2align 4
	.globl	hrdbf_app_top
	.type	hrdbf_app_top, @function
hrdbf_app_top:
.Lhrdbf_entry_hrdbf_app_top:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_7701
	call .Lhrdbf_entry_hrdbf_app_raw_top
	addq	$8, %rsp
	jmp .Lhrdbf_entry_hrdbf_app_sync_relation
.Lhrdbf_7701:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_top, .-hrdbf_app_top
	.section	.rodata
	.align 8
.Lhrdbf_C267:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,115,101,101,107,32,114,101,113,117,105,114,101,115,32,97,110,32,111,112,101,110,32,105,110,100,101,120,10,0
	.text
	.p2align 4
	.type	hrdbf_app_seek_encoded, @function
hrdbf_app_seek_encoded:
.Lhrdbf_entry_hrdbf_app_seek_encoded:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	movq	%rdx, %r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$56, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rdx
	movl	%eax, 28(%rsp)
	movq	%rax, (%rsp)
	movl	hrdbf_wa_tab+119216(%rdx), %edi
	movq	%rdi, %rax
	movq	%rdi, 16(%rsp)
	salq	$4, %rax
	subq	%rdi, %rax
	salq	$7, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab+34224(%rdx,%rax), %rdi
	je	.Lhrdbf_7736
	leaq	hrdbf_wa_tab(%rdx,%rax), %rbp
	cmpq	$0, 34224(%rbp)
	je	.Lhrdbf_7704
	leaq	hrdbf_wa_tab(%rdx), %r11
	movl	119236(%r11), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_7704
	xorl	%r8d, %r8d
	testq	%rcx, %rcx
	movq	%rcx, %r12
	movq	%rsi, %rdx
	setne	%r8b
	xorl	%ecx, %ecx
	testq	%r13, %r13
	movq	%rsi, %r15
	setne	%cl
	leaq	44(%rsp), %r9
	movq	%rbx, %rsi
	movq	%r11, 8(%rsp)
	call .Lhrdbf_entry_hrntx_seek
	movq	8(%rsp), %r11
	movl	%eax, %r14d
	movq	%r14, 119224(%r11)
	call .Lhrdbf_entry_hrdbf_app_view_active
	testl	%eax, %eax
	je	.Lhrdbf_7737
	movzwl	34252(%rbp), %edx
	movl	34248(%rbp), %edi
	cmpq	%r15, %rdx
	cmovbe	%rdx, %r15
	cmpq	%rdi, %r14
	jnb	.Lhrdbf_7724
	.p2align 4
	.p2align 3
.Lhrdbf_7719:
	movq	34240(%rbp), %rax
	movq	34224(%rbp), %r8
	movl	4(%rax,%r14,8), %ecx
	testq	%r15, %r15
	je	.Lhrdbf_7709
	xorl	%eax, %eax
	addq	%r8, %rcx
	jmp	.Lhrdbf_7711
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7738:
	addq	$1, %rax
	cmpq	%rax, %r15
	je	.Lhrdbf_7709
.Lhrdbf_7711:
	movzbl	(%rbx,%rax), %esi
	cmpb	%sil, (%rcx,%rax)
	je	.Lhrdbf_7738
	testq	%r13, %r13
	je	.Lhrdbf_7739
.Lhrdbf_7709:
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_app_view_visible
	testl	%eax, %eax
	jne	.Lhrdbf_7740
	testq	%r12, %r12
	je	.Lhrdbf_7716
	testq	%r14, %r14
	je	.Lhrdbf_7741
	subq	$1, %r14
.Lhrdbf_7718:
	movl	34248(%rbp), %edi
	cmpq	%rdi, %r14
	jb	.Lhrdbf_7719
	movl	hrdbf_wa_cur(%rip), %r9d
.Lhrdbf_7708:
	imulq	$160912, %r9, %rax
	xorl	%ebx, %ebx
	movq	%r14, hrdbf_wa_tab+119224(%rax)
	xorl	%eax, %eax
	jmp	.Lhrdbf_7707
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7737:
	movslq	44(%rsp), %rbx
	movq	(%rsp), %r9
	movq	%rbx, %rax
.Lhrdbf_7707:
	imulq	$160912, %r9, %r10
	movl	%eax, hrdbf_wa_tab+119232(%r10)
	addq	$hrdbf_wa_tab, %r10
	call .Lhrdbf_entry_hrdbf_app_order_sync
	movl	119464(%r10), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.Lhrdbf_7721
	movq	16(%rsp), %rdx
	imulq	$160912, (%rsp), %r15
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	salq	$7, %rax
	movl	hrdbf_wa_tab+34248(%rax,%r15), %eax
	testl	%eax, %eax
	sete	%al
.Lhrdbf_7721:
	imulq	$160912, %r9, %r9
	movb	%al, hrdbf_wa_tab+38(%r9)
	call .Lhrdbf_entry_hrdbf_app_sync_relation
	addq	$56, %rsp
	movq	%rbx, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7716:
	addq	$1, %r14
	jmp	.Lhrdbf_7718
.Lhrdbf_7740:
	movq	16(%rsp), %rdx
	imulq	$160912, (%rsp), %rcx
	movl	hrdbf_wa_cur(%rip), %r9d
	movq	%rdx, %rax
	salq	$4, %rax
	imulq	$160912, %r9, %rdi
	subq	%rdx, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rax,%rcx), %rax
	movq	%r14, hrdbf_wa_tab+119224(%rdi)
	movl	34248(%rax), %ecx
	cmpq	%rcx, %r14
	jnb	.Lhrdbf_7726
	movq	34224(%rax), %r8
	movq	34240(%rax), %rax
	movl	4(%rax,%r14,8), %ecx
	testq	%r15, %r15
	je	.Lhrdbf_7725
.Lhrdbf_7722:
	xorl	%eax, %eax
	addq	%r8, %rcx
	jmp	.Lhrdbf_7720
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7742:
	addq	$1, %rax
	cmpq	%rax, %r15
	je	.Lhrdbf_7725
.Lhrdbf_7720:
	movzbl	(%rbx,%rax), %edx
	cmpb	%dl, (%rcx,%rax)
	je	.Lhrdbf_7742
.Lhrdbf_7726:
	xorl	%ebx, %ebx
	xorl	%eax, %eax
	jmp	.Lhrdbf_7707
.Lhrdbf_7739:
	movq	16(%rsp), %rdx
	imulq	$160912, (%rsp), %rcx
	movl	hrdbf_wa_cur(%rip), %r9d
	movq	%rdx, %rax
	salq	$4, %rax
	imulq	$160912, %r9, %rsi
	subq	%rdx, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rax,%rcx), %rax
	movq	%rdi, hrdbf_wa_tab+119224(%rsi)
	movl	34248(%rax), %ecx
	cmpq	%rcx, %rdi
	jnb	.Lhrdbf_7726
	movq	34224(%rax), %r8
	movq	34240(%rax), %rax
	movl	4(%rax,%rdi,8), %ecx
	jmp	.Lhrdbf_7722
.Lhrdbf_7725:
	movl	$1, %ebx
	movl	$1, %eax
	jmp	.Lhrdbf_7707
.Lhrdbf_7741:
	movq	16(%rsp), %rdx
	movl	hrdbf_wa_cur(%rip), %r9d
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	imulq	$160912, (%rsp), %rdx
	salq	$7, %rax
	movl	hrdbf_wa_tab+34248(%rax,%rdx), %r14d
	jmp	.Lhrdbf_7708
.Lhrdbf_7724:
	movl	28(%rsp), %r9d
	jmp	.Lhrdbf_7708
.Lhrdbf_7704:
	movl	$.Lhrdbf_C267, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_7736:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_seek_encoded, .-hrdbf_app_seek_encoded
	.p2align 4
	.globl	hrdbf_app_bottom
	.type	hrdbf_app_bottom, @function
hrdbf_app_bottom:
.Lhrdbf_entry_hrdbf_app_bottom:
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbf_7757
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$160912, %rbx, %rbp
	leaq	hrdbf_wa_tab(%rbp), %r10
	cmpb	$0, 40(%r10)
	movl	119216(%r10), %r11d
	je	.Lhrdbf_7758
	movl	$0, 119232(%r10)
	call .Lhrdbf_entry_hrdbf_app_view_active
	testl	%eax, %eax
	jne	.Lhrdbf_7759
	movl	hrdbf_app_set_del(%rip), %edi
	testl	%edi, %edi
	jne	.Lhrdbf_7760
	movl	%r11d, %edx
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rbp,%rax), %r9
	cmpq	$0, 34224(%r9)
	je	.Lhrdbf_7751
	movl	119236(%r10), %edx
	testl	%edx, %edx
	je	.Lhrdbf_7751
	movl	34248(%r9), %edx
	testl	%edx, %edx
	leal	-1(%rdx), %eax
	movl	$0, %edx
	cmove	%rdx, %rax
	movq	%rax, 119224(%r10)
	call .Lhrdbf_entry_hrdbf_app_order_sync
	movl	34248(%r9), %eax
	testl	%eax, %eax
	sete	38(%r10)
.Lhrdbf_7747:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	jmp .Lhrdbf_entry_hrdbf_app_sync_relation
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7751:
	imulq	$160912, %rbx, %rbx
	movl	$1, %edx
	movl	hrdbf_wa_tab+16(%rbx), %eax
	testl	%eax, %eax
	cmovne	%eax, %edx
	movl	%edx, %edi
	sete	%dl
	movzbl	%dl, %eax
	movq	%rdi, hrdbf_wa_tab+24(%rbx)
	movb	%dl, %ah
	movw	%ax, hrdbf_wa_tab+38(%rbx)
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	jmp .Lhrdbf_entry_hrdbf_app_sync_relation
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7759:
	movl	$1, %edi
	call .Lhrdbf_entry_hrdbf_app_view_edge
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	jmp .Lhrdbf_entry_hrdbf_app_sync_relation
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7760:
	movl	16(%r10), %edi
	movq	%rdi, %rdx
	jmp	.Lhrdbf_7750
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7762:
	movzwl	34(%r10), %eax
	movzwl	32(%r10), %esi
	leaq	-1(%rdx), %rcx
	imulq	%rcx, %rax
	addq	(%r10), %rax
	cmpb	$42, (%rax,%rsi)
	jne	.Lhrdbf_7761
	movq	%rcx, %rdx
.Lhrdbf_7750:
	testq	%rdx, %rdx
	jne	.Lhrdbf_7762
	imulq	$160912, %rbx, %rbx
	addq	$1, %rdi
	movl	$257, %ecx
	movq	%rdi, hrdbf_wa_tab+24(%rbx)
	movw	%cx, hrdbf_wa_tab+38(%rbx)
	jmp	.Lhrdbf_7747
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7761:
	xorl	%esi, %esi
	movq	%rdx, 24(%r10)
	movw	%si, hrdbf_wa_tab+38(%rbp)
	jmp	.Lhrdbf_7747
.Lhrdbf_7757:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_7758:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_bottom, .-hrdbf_app_bottom
	.p2align 4
	.globl	hrdbf_app_ordskipunique
	.type	hrdbf_app_ordskipunique, @function
hrdbf_app_ordskipunique:
.Lhrdbf_entry_hrdbf_app_ordskipunique:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$280, %rsp
	movl	hrdbf_callback_mode(%rip), %r9d
	movl	hrdbf_wa_cur(%rip), %r12d
	testl	%r9d, %r9d
	jne	.Lhrdbf_7823
	movl	%r12d, %r14d
	imulq	$160912, %r14, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rsi
	je	.Lhrdbf_7765
	movl	119236(%rsi), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_7765
	movl	119216(%rsi), %r12d
	movq	%r12, %rdx
	salq	$4, %rdx
	subq	%r12, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rcx
	movq	34224(%rcx), %rbx
	testq	%rbx, %rbx
	je	.Lhrdbf_7765
	movq	%rdi, %r13
	testq	%rdi, %rdi
	je	.Lhrdbf_7765
	movl	34248(%rcx), %r15d
	movq	119224(%rsi), %r8
	cmpq	%r8, %r15
	movq	%r8, %rbp
	cmovbe	%r15, %rbp
	cmpb	$0, 39(%rsi)
	je	.Lhrdbf_7824
.Lhrdbf_7766:
	xorl	%ebx, %ebx
.Lhrdbf_7769:
	imulq	$160912, %r14, %rax
	addq	$hrdbf_wa_tab, %rax
	movl	$0, 119232(%rax)
	testq	%r13, %r13
	jle	.Lhrdbf_7773
	cmpq	%r15, %r8
	jnb	.Lhrdbf_7772
	movl	119240(%rax), %eax
	testl	%eax, %eax
	je	.Lhrdbf_7774
.Lhrdbf_7772:
	cmpq	%r15, %rbp
	jnb	.Lhrdbf_7787
	movq	%r12, %r13
	imulq	$160912, %r14, %r14
	salq	$4, %r13
	subq	%r12, %r13
	salq	$7, %r13
	.p2align 4
	.p2align 3
.Lhrdbf_7778:
	testq	%rbx, %rbx
	je	.Lhrdbf_7779
	leaq	hrdbf_wa_tab(%r13,%r14), %rsi
.Lhrdbf_7780:
	movq	34240(%rsi), %rax
	movzwl	34252(%rsi), %edx
	movq	34224(%rsi), %rdi
	movl	4(%rax,%rbp,8), %ecx
	testq	%rdx, %rdx
	je	.Lhrdbf_7816
	xorl	%eax, %eax
	addq	%rdi, %rcx
	jmp	.Lhrdbf_7782
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7825:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_7816
.Lhrdbf_7782:
	movzbl	(%rcx,%rax), %edi
	cmpb	%dil, (%rbx,%rax)
	je	.Lhrdbf_7825
.Lhrdbf_7779:
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_app_view_visible
	testl	%eax, %eax
	jne	.Lhrdbf_7821
	addq	$1, %rbp
	cmpq	%rbp, %r15
	jne	.Lhrdbf_7778
.Lhrdbf_7787:
	xorl	%esi, %esi
	movq	%r15, %rdi
	call .Lhrdbf_entry_hrdbf_app_view_place
.Lhrdbf_7777:
	call .Lhrdbf_entry_hrdbf_app_sync_relation
	.p2align 4
	.p2align 3
.Lhrdbf_7765:
	xorl	%eax, %eax
.Lhrdbf_7763:
	addq	$280, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7824:
	movl	119240(%rsi), %edi
	testl	%edi, %edi
	je	.Lhrdbf_7767
	movl	36140(%rcx), %ecx
	leaq	16(%rsp), %rbx
	movq	%r8, 8(%rsp)
	leaq	hrdbf_wa_tab+34224(%rax,%rdx), %rdi
	movl	24(%rsi), %edx
	testl	%ecx, %ecx
	movq	%rbx, %rcx
	je	.Lhrdbf_7768
	call .Lhrdbf_entry_hrdbf_local_cxencode
	movq	8(%rsp), %r8
	jmp	.Lhrdbf_7769
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7816:
	addq	$1, %rbp
	cmpq	%rbp, %r15
	jne	.Lhrdbf_7780
	jmp	.Lhrdbf_7787
.Lhrdbf_7767:
	cmpq	%r15, %r8
	jb	.Lhrdbf_7771
	movl	$0, 119232(%rsi)
	xorl	%ebx, %ebx
	testq	%r13, %r13
	jg	.Lhrdbf_7772
	.p2align 4
	.p2align 3
.Lhrdbf_7773:
	testq	%rbp, %rbp
	je	.Lhrdbf_7795
	movq	%r12, %r13
	salq	$4, %r13
	subq	%r12, %r13
	imulq	$160912, %r14, %r12
	salq	$7, %r13
	.p2align 4
	.p2align 3
.Lhrdbf_7776:
	subq	$1, %rbp
	testq	%rbx, %rbx
	je	.Lhrdbf_7788
	leaq	hrdbf_wa_tab(%r13,%r12), %rsi
.Lhrdbf_7789:
	movq	34240(%rsi), %rax
	movzwl	34252(%rsi), %edx
	movq	34224(%rsi), %rdi
	movl	4(%rax,%rbp,8), %ecx
	testq	%rdx, %rdx
	je	.Lhrdbf_7790
	xorl	%eax, %eax
	addq	%rdi, %rcx
	jmp	.Lhrdbf_7791
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7826:
	addq	$1, %rax
	cmpq	%rax, %rdx
	je	.Lhrdbf_7790
.Lhrdbf_7791:
	movzbl	(%rcx,%rax), %edi
	cmpb	%dil, (%rbx,%rax)
	je	.Lhrdbf_7826
.Lhrdbf_7788:
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_app_view_visible
	testl	%eax, %eax
	jne	.Lhrdbf_7821
	testq	%rbp, %rbp
	jne	.Lhrdbf_7776
.Lhrdbf_7795:
	imulq	$160912, %r14, %r12
	xorl	%edi, %edi
	call .Lhrdbf_entry_hrdbf_app_view_edge
	movb	$1, hrdbf_wa_tab+38(%r12)
	jmp	.Lhrdbf_7777
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7790:
	testq	%rbp, %rbp
	je	.Lhrdbf_7795
	subq	$1, %rbp
	jmp	.Lhrdbf_7789
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7821:
	xorl	%esi, %esi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_app_view_place
	call .Lhrdbf_entry_hrdbf_app_sync_relation
	movl	$1, %eax
	jmp	.Lhrdbf_7763
.Lhrdbf_7771:
	movq	34240(%rcx), %rax
	movl	4(%rax,%rbp,8), %eax
	movl	$0, 119232(%rsi)
	addq	%rax, %rbx
	testq	%r13, %r13
	jle	.Lhrdbf_7773
.Lhrdbf_7774:
	addq	$1, %rbp
	jmp	.Lhrdbf_7772
.Lhrdbf_7768:
	call .Lhrdbf_entry_hrdbf_local_nxrecord_key
	movq	8(%rsp), %r8
	testl	%eax, %eax
	jne	.Lhrdbf_7769
	jmp	.Lhrdbf_7766
.Lhrdbf_7823:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_ordskipunique, .-hrdbf_app_ordskipunique
	.p2align 4
	.type	hrdbf_app_seek_miss_end, @function
hrdbf_app_seek_miss_end:
.Lhrdbf_entry_hrdbf_app_seek_miss_end:
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %r9d
	movl	24(%rdi), %edx
	movq	%rdi, %r10
	imulq	$160912, %r9, %rax
	leaq	hrdbf_wa_tab(%rax), %r11
	movq	%rdx, hrdbf_wa_tab+119224(%rax)
	movl	$0, hrdbf_wa_tab+119232(%rax)
	call .Lhrdbf_entry_hrdbf_app_order_sync
	movl	119464(%r11), %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	jne	.Lhrdbf_7828
	movl	24(%r10), %eax
	testl	%eax, %eax
	sete	%al
.Lhrdbf_7828:
	imulq	$160912, %r9, %r9
	movb	%al, hrdbf_wa_tab+38(%r9)
	addq	$8, %rsp
	jmp .Lhrdbf_entry_hrdbf_app_sync_relation
	.size	hrdbf_app_seek_miss_end, .-hrdbf_app_seek_miss_end
	.section	.rodata
	.align 8
.Lhrdbf_C269:
	.byte 104,98,99,58,32,68,66,70,32,99,111,100,101,112,97,103,101,32,115,101,101,107,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_seek
	.type	hrdbf_app_seek, @function
hrdbf_app_seek:
.Lhrdbf_entry_hrdbf_app_seek:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$264, %rsp
	movl	hrdbf_callback_mode(%rip), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbf_7907
	movl	hrdbf_wa_cur(%rip), %r9d
	imulq	$160912, %r9, %r11
	movl	hrdbf_wa_tab+119216(%r11), %r8d
	leaq	hrdbf_wa_tab(%r11), %r12
	movq	%r8, %rax
	salq	$4, %rax
	subq	%r8, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%r11,%rax), %rbp
	cmpq	$0, 34224(%rbp)
	je	.Lhrdbf_7834
	movl	119236(%r12), %ebx
	testl	%ebx, %ebx
	je	.Lhrdbf_7834
	movl	34352(%rbp), %ebx
	leaq	hrdbf_wa_tab+34224(%r11,%rax), %r13
	cmpl	$7, %ebx
	je	.Lhrdbf_7908
	movl	156352(%r12), %eax
	testl	%eax, %eax
	je	.Lhrdbf_7909
	cmpl	$8, %ebx
	je	.Lhrdbf_7906
	testl	%ebx, %ebx
	jne	.Lhrdbf_7834
	movzwl	34254(%rbp), %r11d
	cmpw	36(%r12), %r11w
	jnb	.Lhrdbf_7834
	imulq	$10057, %r9, %r12
	leaq	4(%r11,%r12), %r11
	salq	$4, %r11
	cmpb	$67, hrdbf_wa_tab+11(%r11)
	je	.Lhrdbf_7906
.Lhrdbf_7834:
	addq	$264, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp .Lhrdbf_entry_hrdbf_app_seek_encoded
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7909:
	cmpl	$8, %ebx
	jne	.Lhrdbf_7834
	cmpl	$1, 34372(%rbp)
	jne	.Lhrdbf_7834
	cmpb	$2, 156(%r13)
	jbe	.Lhrdbf_7834
	movzwl	34252(%rbp), %eax
	movzbl	156(%r13), %r8d
	cmpq	%rsi, %rax
	cmovbe	%rax, %rsi
.Lhrdbf_7839:
	subl	$3, %r8d
	cmpl	$2, %r8d
	ja	.Lhrdbf_7841
	salq	$8, %r8
	xorl	%eax, %eax
	movq	%rsp, %r12
	leaq	hrdbf_es1_ranks(%r8), %r9
	testq	%rsi, %rsi
	jne	.Lhrdbf_7859
	jmp	.Lhrdbf_7860
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7910:
	movb	%r8b, (%rsp,%rax)
	addq	$1, %rax
	movq	%rsp, %r12
	cmpq	%rax, %rsi
	je	.Lhrdbf_7860
.Lhrdbf_7859:
	movzbl	(%rdi,%rax), %r8d
	movzbl	(%r9,%r8), %r8d
	cmpb	$-1, %r8b
	jne	.Lhrdbf_7910
	.p2align 4
	.p2align 3
.Lhrdbf_7841:
	movl	$.Lhrdbf_C269, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7906:
	movzwl	34252(%rbp), %r11d
	cmpq	%rsi, %r11
	cmovbe	%r11, %rsi
	imulq	$160912, %r9, %r11
	cmpb	$0, hrdbf_wa_tab+40(%r11)
	leaq	hrdbf_wa_tab(%r11), %rbp
	je	.Lhrdbf_7841
	movq	hrdbf_wa_tab(%r11), %r11
	testq	%r11, %r11
	je	.Lhrdbf_7841
	cmpq	$31, 8(%rbp)
	jbe	.Lhrdbf_7841
	movzbl	29(%r11), %r11d
	subl	$1, %r11d
	cmpl	$2, %r11d
	ja	.Lhrdbf_7841
	movl	hrdbf_local_CSWTCH.1849(,%r11,4), %r11d
	cmpl	$437, %eax
	je	.Lhrdbf_7842
	cmpl	$850, %eax
	je	.Lhrdbf_7843
	cmpl	$1252, %eax
	jne	.Lhrdbf_7841
	movl	$hrdbf_cp437, %ebp
	movl	$hrdbf_cp1252, %r14d
	cmpl	$437, %r11d
	jne	.Lhrdbf_7911
.Lhrdbf_7845:
	testq	%rdi, %rdi
	jne	.Lhrdbf_7847
	testq	%rsi, %rsi
	jne	.Lhrdbf_7841
.Lhrdbf_7903:
	movq	%rsp, %r12
.Lhrdbf_7855:
	cmpl	$8, %ebx
	je	.Lhrdbf_7912
.Lhrdbf_7860:
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_app_seek_encoded
.Lhrdbf_7832:
	addq	$264, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7908:
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrdbf_app_seek_miss_end
	xorl	%eax, %eax
	jmp	.Lhrdbf_7832
.Lhrdbf_7912:
	movq	%r8, %rax
	imulq	$160912, %r9, %r9
	salq	$4, %rax
	subq	%r8, %rax
	salq	$7, %rax
	cmpl	$1, hrdbf_wa_tab+34372(%rax,%r9)
	jne	.Lhrdbf_7860
	movzbl	156(%r13), %r8d
	cmpb	$2, %r8b
	jbe	.Lhrdbf_7860
	movq	%r12, %rdi
	jmp	.Lhrdbf_7839
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7847:
	testq	%rsi, %rsi
	je	.Lhrdbf_7903
	movzbl	(%rdi), %r15d
.Lhrdbf_7856:
	movzbl	%r15b, %eax
	testb	%r15b, %r15b
	js	.Lhrdbf_7872
	movzbl	%r15b, %r12d
	xorl	%r11d, %r11d
.Lhrdbf_7849:
	movzwl	%r12w, %eax
.Lhrdbf_7851:
	testl	%r10d, %r10d
	je	.Lhrdbf_7853
	movq	%rsp, %r12
.Lhrdbf_7857:
	movb	%al, (%r12,%r11)
	addq	$1, %r11
	cmpq	%rsi, %r11
	je	.Lhrdbf_7855
	movzbl	(%rdi,%r11), %eax
	testb	%al, %al
	jns	.Lhrdbf_7857
.Lhrdbf_7848:
	movzwl	-256(%r14,%rax,2), %r12d
	cmpw	$-1, %r12w
	je	.Lhrdbf_7841
	movl	$128, %eax
	cmpw	$127, %r12w
	jbe	.Lhrdbf_7849
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_7850:
	cmpw	-256(%rbp,%rax,2), %r12w
	je	.Lhrdbf_7851
	addq	$1, %rax
	cmpq	$256, %rax
	jne	.Lhrdbf_7850
	jmp	.Lhrdbf_7841
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7853:
	addq	$1, %r11
	cmpq	%rsi, %r11
	je	.Lhrdbf_7874
	movzbl	(%rdi,%r11), %eax
	testb	%al, %al
	jns	.Lhrdbf_7853
	jmp	.Lhrdbf_7848
.Lhrdbf_7872:
	xorl	%r11d, %r11d
	jmp	.Lhrdbf_7848
.Lhrdbf_7842:
	cmpl	$437, %r11d
	je	.Lhrdbf_7870
	movl	$hrdbf_cp850, %ebp
	movl	$hrdbf_cp437, %r14d
	cmpl	$850, %r11d
	je	.Lhrdbf_7845
	cmpl	$1252, %r11d
	jne	.Lhrdbf_7841
	movl	$hrdbf_cp1252, %ebp
	jmp	.Lhrdbf_7845
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7874:
	movl	$1, %r10d
	jmp	.Lhrdbf_7856
.Lhrdbf_7843:
	cmpl	$437, %r11d
	je	.Lhrdbf_7864
	movl	$hrdbf_cp850, %ebp
	movq	%rbp, %r14
	cmpl	$850, %r11d
	je	.Lhrdbf_7845
	movl	$hrdbf_cp1252, %ebp
	cmpl	$1252, %r11d
	je	.Lhrdbf_7845
	jmp	.Lhrdbf_7841
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7911:
	cmpl	$850, %r11d
	jne	.Lhrdbf_7913
	movl	$hrdbf_cp850, %ebp
	jmp	.Lhrdbf_7845
.Lhrdbf_7870:
	movl	$hrdbf_cp437, %ebp
	movq	%rbp, %r14
	jmp	.Lhrdbf_7845
.Lhrdbf_7864:
	movl	$hrdbf_cp437, %ebp
	movl	$hrdbf_cp850, %r14d
	jmp	.Lhrdbf_7845
.Lhrdbf_7907:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_7913:
	movq	%r14, %rbp
	cmpl	$1252, %r11d
	je	.Lhrdbf_7845
	jmp	.Lhrdbf_7841
	.size	hrdbf_app_seek, .-hrdbf_app_seek
	.section	.rodata
	.align 8
.Lhrdbf_C270:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,115,101,101,107,32,101,120,112,101,99,116,115,32,97,32,99,104,97,114,97,99,116,101,114,32,107,101,121,32,118,97,108,117,101,10,0
	.align 8
.Lhrdbf_C271:
	.byte 104,98,99,58,32,68,66,70,32,100,97,116,101,32,115,101,101,107,32,111,110,32,97,32,100,101,115,99,101,110,100,105,110,103,32,116,105,109,101,115,116,97,109,112,32,105,110,100,101,120,32,105,115,32,117,110,109,101,97,115,117,114,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_seek_dyn
	.type	hrdbf_app_seek_dyn, @function
hrdbf_app_seek_dyn:
.Lhrdbf_entry_hrdbf_app_seek_dyn:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$344, %rsp
	movl	hrdbf_callback_mode(%rip), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbf_8040
	movl	hrdbf_wa_cur(%rip), %r13d
	movq	%rdx, %rbx
	movq	%rdi, %r8
	movq	%rcx, %rbp
	movq	%rsi, %rdi
	movzbl	%r8b, %ecx
	imulq	$160912, %r13, %rdx
	movl	hrdbf_wa_tab+119216(%rdx), %r12d
	leaq	hrdbf_wa_tab(%rdx), %rsi
	movq	%r12, %rax
	salq	$4, %rax
	subq	%r12, %rax
	salq	$7, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab+34224(%rdx,%rax), %r15
	je	.Lhrdbf_8041
	leaq	hrdbf_wa_tab(%rdx,%rax), %rax
	cmpq	$0, 34224(%rax)
	je	.Lhrdbf_7917
	movl	119236(%rsi), %esi
	testl	%esi, %esi
	je	.Lhrdbf_7917
	movl	34352(%rax), %edx
	cmpl	$7, %edx
	je	.Lhrdbf_8042
	leal	-2(%rdx), %eax
	cmpl	$1, %eax
	jbe	.Lhrdbf_8043
	leal	-2(%rcx), %eax
	andl	$-3, %eax
	je	.Lhrdbf_8044
	testl	%ecx, %ecx
	je	.Lhrdbf_7962
	cmpl	$9, %ecx
	je	.Lhrdbf_7962
	cmpl	$5, %ecx
	je	.Lhrdbf_8045
	cmpl	$12, %ecx
	je	.Lhrdbf_8046
	cmpl	$17, %ecx
	je	.Lhrdbf_7992
	cmpl	$11, %ecx
	je	.Lhrdbf_7992
	.p2align 4
	.p2align 3
.Lhrdbf_7965:
	movq	%r15, %rdi
	call .Lhrdbf_entry_hrdbf_app_seek_miss_end
	xorl	%eax, %eax
.Lhrdbf_7914:
	addq	$344, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8043:
	cmpl	$3, %edx
	je	.Lhrdbf_8047
	testl	%ecx, %ecx
	je	.Lhrdbf_7987
	cmpl	$9, %ecx
	je	.Lhrdbf_7987
	cmpl	$12, %ecx
	je	.Lhrdbf_8048
	cmpl	$5, %ecx
	jne	.Lhrdbf_7965
	testq	%r8, %r8
	jns	.Lhrdbf_7943
	movq	(%rdi), %rdi
.Lhrdbf_7943:
	movq	%rdi, %xmm0
	jmp	.Lhrdbf_7937
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8042:
	movzwl	34254(%rax), %edx
	imulq	$10057, %r13, %rax
	leaq	4(%rdx,%rax), %rax
	xorl	%edx, %edx
	salq	$4, %rax
	movdqa	hrdbf_wa_tab(%rax), %xmm0
	movaps	%xmm0, 16(%rsp)
	movw	%dx, 30(%rsp)
	testl	%ecx, %ecx
	je	.Lhrdbf_7986
	cmpl	$9, %ecx
	je	.Lhrdbf_7986
	cmpl	$12, %ecx
	je	.Lhrdbf_8049
	cmpl	$5, %ecx
	jne	.Lhrdbf_7965
	testq	%r8, %r8
	jns	.Lhrdbf_7925
	movq	(%rdi), %rdi
.Lhrdbf_7925:
	movq	%rdi, %xmm0
	pxor	%xmm1, %xmm1
	leaq	32(%rsp), %r10
	xorl	%eax, %eax
	comisd	%xmm0, %xmm1
	leaq	16(%rsp), %r14
	movq	%r10, %rdi
	movq	%r10, 8(%rsp)
	movq	%r14, %rsi
	seta	%al
	movl	%eax, (%rsp)
	call .Lhrdbf_entry_hrdbf_write_number_double
	movq	8(%rsp), %r10
.Lhrdbf_7922:
	testl	%eax, %eax
	jne	.Lhrdbf_7965
	leaq	48(%rsp), %r15
	movq	%r10, %rsi
	movq	%r14, %rdi
	movq	%r15, %rdx
	imulq	$160912, %r13, %r13
	call .Lhrdbf_entry_hrdbf_local_nxnum_record
	movl	%eax, %edx
	movq	%r12, %rax
	salq	$4, %rax
	subq	%r12, %rax
	salq	$7, %rax
	movzwl	hrdbf_wa_tab+34252(%rax,%r13), %esi
	testl	%edx, %edx
	jne	.Lhrdbf_7930
	movzwl	%si, %edx
	testw	%si, %si
	je	.Lhrdbf_7930
	movzbl	(%rsp), %r14d
	leal	-1(%rdx), %ecx
	movq	%r15, %rax
	leaq	49(%rsp,%rcx), %rdx
	subl	$1, %r14d
	andl	$1, %ecx
	jne	.Lhrdbf_7931
	leaq	49(%rsp), %rax
	movb	%r14b, (%r15)
	cmpq	%rax, %rdx
	je	.Lhrdbf_7930
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_7931:
	movb	%r14b, (%rax)
	addq	$2, %rax
	movb	%r14b, -1(%rax)
	cmpq	%rax, %rdx
	jne	.Lhrdbf_7931
.Lhrdbf_7930:
	movzwl	%si, %esi
	movq	%rbp, %rcx
	movq	%rbx, %rdx
	movq	%r15, %rdi
	call .Lhrdbf_entry_hrdbf_app_seek_encoded
	jmp	.Lhrdbf_7914
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8044:
	testq	%rdi, %rdi
	je	.Lhrdbf_8050
	movq	-8(%rdi), %rsi
	addq	$344, %rsp
	movq	%rbp, %rcx
	movq	%rbx, %rdx
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp .Lhrdbf_entry_hrdbf_app_seek
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8047:
	cmpl	$11, %ecx
	jne	.Lhrdbf_7965
	call .Lhrdbf_entry_hrdbf_local_cxjulian
	pxor	%xmm0, %xmm0
	cvtsi2sdl	%eax, %xmm0
	jmp	.Lhrdbf_7937
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7986:
	movq	%rdi, %rax
	leaq	16(%rsp), %r14
	leaq	32(%rsp), %r10
	xorl	%ecx, %ecx
	shrq	$63, %rax
	movq	%rax, (%rsp)
.Lhrdbf_8033:
	movq	%rdi, %rdx
	movq	%r14, %rsi
	movq	%r10, %rdi
	movq	%r10, 8(%rsp)
	call .Lhrdbf_entry_hrdbf_write_number_scaled
	movq	8(%rsp), %r10
	jmp	.Lhrdbf_7922
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8046:
	movl	%r8d, %eax
	pxor	%xmm0, %xmm0
	movzbl	%ah, %eax
	cvtsi2sdq	%rdi, %xmm0
	leal	-1(%rax), %edx
	testl	%eax, %eax
	je	.Lhrdbf_7960
	movsd	.Lhrdbf_C0(%rip), %xmm1
	testb	$1, %al
	je	.Lhrdbf_7961
	divsd	%xmm1, %xmm0
	leal	-2(%rax), %edx
	cmpl	$1, %eax
	je	.Lhrdbf_7960
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_7961:
	subl	$2, %edx
	divsd	%xmm1, %xmm0
	divsd	%xmm1, %xmm0
	cmpl	$-1, %edx
	jne	.Lhrdbf_7961
.Lhrdbf_7960:
	comisd	.Lhrdbf_C33(%rip), %xmm0
	movabs	$9223372036854775807, %rdi
	jbe	.Lhrdbf_8039
	.p2align 4
	.p2align 3
.Lhrdbf_7962:
	movq	%r12, %rax
	imulq	$160912, %r13, %r13
	leaq	48(%rsp), %r14
	salq	$4, %rax
	movq	%r14, %rdx
	subq	%r12, %rax
	salq	$7, %rax
	movzwl	hrdbf_wa_tab+34252(%rax,%r13), %esi
	call .Lhrdbf_entry_hrdbf_app_pad_ll
	movq	%rbp, %rcx
	movq	%rbx, %rdx
	movq	%r14, %rdi
	movq	%rax, %rsi
	call .Lhrdbf_entry_hrdbf_app_seek
	jmp	.Lhrdbf_7914
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7987:
	pxor	%xmm0, %xmm0
	cvtsi2sdq	%rdi, %xmm0
.Lhrdbf_7937:
	pxor	%xmm1, %xmm1
	ucomisd	%xmm1, %xmm0
	jp	.Lhrdbf_7988
	movabs	$-9223372036854775808, %rsi
	je	.Lhrdbf_7948
.Lhrdbf_7988:
	movq	%xmm0, %rdi
	movq	%rdi, %rsi
	notq	%rsi
	testq	%rdi, %rdi
	jns	.Lhrdbf_8051
.Lhrdbf_7948:
	leaq	48(%rsp), %r15
	movl	$56, %ecx
	movq	%r15, %rax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_7949:
	movq	%rsi, %rdx
	addq	$1, %rax
	shrq	%cl, %rdx
	subl	$8, %ecx
	movb	%dl, -1(%rax)
	cmpl	$-8, %ecx
	jne	.Lhrdbf_7949
.Lhrdbf_7969:
	movq	%rbp, %rcx
	movq	%rbx, %rdx
	movl	$8, %esi
	movq	%r15, %rdi
	call .Lhrdbf_entry_hrdbf_app_seek
	jmp	.Lhrdbf_7914
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8049:
	movq	%rdi, %rax
	leaq	16(%rsp), %r14
	leaq	32(%rsp), %r10
	shrq	$63, %rax
	movq	%rax, (%rsp)
	movl	%r8d, %eax
	movzbl	%ah, %ecx
	jmp	.Lhrdbf_8033
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7992:
	testq	%rdi, %rdi
	jne	.Lhrdbf_7967
	cmpl	$11, %ecx
	jne	.Lhrdbf_7965
	movq	%r12, %rax
	imulq	$160912, %r13, %rdx
	salq	$4, %rax
	subq	%r12, %rax
	salq	$7, %rax
	movzwl	hrdbf_wa_tab+34254(%rax,%rdx), %eax
	cmpw	$2045, %ax
	ja	.Lhrdbf_7965
	imulq	$10057, %r13, %r13
	leaq	4(%rax,%r13), %rax
	salq	$4, %rax
	cmpb	$68, hrdbf_wa_tab+11(%rax)
	jne	.Lhrdbf_7965
	movq	.Lhrdbf_C103(%rip), %rax
	leaq	48(%rsp), %r15
	movq	%rax, 48(%rsp)
	jmp	.Lhrdbf_7969
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8045:
	testq	%r8, %r8
	jns	.Lhrdbf_7955
	movq	(%rdi), %rdi
.Lhrdbf_7955:
	movq	%rdi, %xmm0
	comisd	.Lhrdbf_C33(%rip), %xmm0
	movabs	$9223372036854775807, %rdi
	ja	.Lhrdbf_7962
.Lhrdbf_8039:
	movsd	.Lhrdbf_C34(%rip), %xmm1
	addq	$1, %rdi
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_7962
	pxor	%xmm1, %xmm1
	comisd	%xmm0, %xmm1
	ja	.Lhrdbf_8052
	addsd	.Lhrdbf_C35(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.Lhrdbf_7962
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8048:
	movl	%r8d, %eax
	pxor	%xmm0, %xmm0
	movzbl	%ah, %eax
	cvtsi2sdq	%rdi, %xmm0
	leal	-1(%rax), %edx
	testl	%eax, %eax
	je	.Lhrdbf_7937
	movsd	.Lhrdbf_C0(%rip), %xmm1
	testb	$1, %al
	je	.Lhrdbf_7941
	divsd	%xmm1, %xmm0
	leal	-2(%rax), %edx
	cmpl	$1, %eax
	je	.Lhrdbf_7937
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_7941:
	subl	$2, %edx
	divsd	%xmm1, %xmm0
	divsd	%xmm1, %xmm0
	cmpl	$-1, %edx
	jne	.Lhrdbf_7941
	jmp	.Lhrdbf_7937
	.p2align 4,,10
	.p2align 3
.Lhrdbf_7967:
	cmpl	$17, %ecx
	je	.Lhrdbf_8053
	movq	%r12, %rax
	imulq	$160912, %r13, %rdx
	salq	$4, %rax
	subq	%r12, %rax
	salq	$7, %rax
	movzwl	hrdbf_wa_tab+34254(%rax,%rdx), %eax
	cmpw	$2045, %ax
	ja	.Lhrdbf_7965
	imulq	$10057, %r13, %rdx
	leaq	4(%rax,%rdx), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+11(%rax), %eax
	cmpb	$64, %al
	je	.Lhrdbf_7993
	cmpb	$84, %al
	jne	.Lhrdbf_7975
.Lhrdbf_7993:
	movq	%r12, %rax
	imulq	$160912, %r13, %r13
	salq	$4, %rax
	subq	%r12, %rax
	salq	$7, %rax
	movl	hrdbf_wa_tab+34428(%rax,%r13), %eax
	testl	%eax, %eax
	jg	.Lhrdbf_8054
	leaq	48(%rsp), %r15
	leaq	55(%rsp), %rdx
	movl	$3435973837, %esi
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_7978:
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
	cmpq	%rax, %r15
	jne	.Lhrdbf_7978
	jmp	.Lhrdbf_7969
.Lhrdbf_8051:
	btcq	$63, %rdi
	movq	%rdi, %rsi
	jmp	.Lhrdbf_7948
.Lhrdbf_8052:
	subsd	.Lhrdbf_C35(%rip), %xmm0
	cvttsd2siq	%xmm0, %rdi
	jmp	.Lhrdbf_7962
.Lhrdbf_7975:
	cmpb	$68, %al
	jne	.Lhrdbf_7965
	leaq	48(%rsp), %r15
	leaq	55(%rsp), %rcx
	movl	$3435973837, %esi
.Lhrdbf_7979:
	movl	%edi, %eax
	imulq	%rsi, %rax
	shrq	$35, %rax
	leal	(%rax,%rax,4), %edx
	addl	%edx, %edx
	subl	%edx, %edi
	leal	48(%rdi), %edx
	movl	%eax, %edi
	movq	%rcx, %rax
	subq	$1, %rcx
	movb	%dl, 1(%rcx)
	cmpq	%r15, %rax
	jne	.Lhrdbf_7979
	jmp	.Lhrdbf_7969
.Lhrdbf_8053:
	movq	%rdi, %rax
	movl	%edi, %esi
	leaq	48(%rsp), %r15
	shrq	$32, %rax
	movl	%eax, %ecx
	orl	%edi, %eax
	je	.Lhrdbf_8055
	movq	%r15, %rdx
	movl	%ecx, %edi
	call .Lhrdbf_entry_hrntx_ts_key.part.0
.Lhrdbf_7974:
	movq	%rbp, %rcx
	movq	%rbx, %rdx
	movl	$17, %esi
	movq	%r15, %rdi
	call .Lhrdbf_entry_hrdbf_app_seek
	jmp	.Lhrdbf_7914
.Lhrdbf_8055:
	movb	$48, (%r15)
	leaq	65(%rsp), %rdx
	leaq	49(%rsp), %rax
.Lhrdbf_7973:
	movb	$48, (%rax)
	addq	$2, %rax
	movb	$48, -1(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbf_7973
	jmp	.Lhrdbf_7974
.Lhrdbf_7917:
	movl	$.Lhrdbf_C267, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8041:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8040:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_8050:
	movl	$.Lhrdbf_C270, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8054:
	movl	$.Lhrdbf_C271, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_seek_dyn, .-hrdbf_app_seek_dyn
	.section	.rodata
	.align 8
.Lhrdbf_C272:
	.byte 104,98,99,58,32,115,104,97,114,101,100,32,68,66,70,32,97,112,112,101,110,100,32,114,101,113,117,105,114,101,115,32,70,76,111,99,107,10,0
	.align 8
.Lhrdbf_C273:
	.byte 104,98,99,58,32,78,84,88,32,97,112,112,101,110,100,32,101,120,99,101,101,100,115,32,99,97,112,97,99,105,116,121,10,0
	.align 8
.Lhrdbf_C274:
	.byte 104,98,99,58,32,67,68,88,32,97,112,112,101,110,100,32,101,120,99,101,101,100,115,32,99,97,112,97,99,105,116,121,10,0
	.section	.rodata
.Lhrdbf_C275:
	.byte 104,98,99,58,32,68,66,70,32,97,112,112,101,110,100,32,102,97,105,108,101,100,10,0
	.section	.rodata
	.align 8
.Lhrdbf_C276:
	.byte 104,98,99,58,32,68,66,70,32,97,112,112,101,110,100,32,98,108,97,110,107,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_app_append_impl, @function
hrdbf_app_append_impl:
.Lhrdbf_entry_hrdbf_app_append_impl:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbf_8113
	movl	$0, hrdbf_neterr(%rip)
	movl	hrdbf_wa_cur(%rip), %r13d
	testl	%edi, %edi
	je	.Lhrdbf_8058
	imulq	$160912, %r13, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_8058
	movl	hrdbf_wa_tab+34028(%rax), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbf_8058
	cmpl	$3, hrdbf_wa_tab+34020(%rax)
	je	.Lhrdbf_8114
.Lhrdbf_8059:
	call .Lhrdbf_entry_hrdbf_app_require_writable
	.p2align 4
	.p2align 3
.Lhrdbf_8062:
	imulq	$160912, %r13, %r15
	movl	hrdbf_wa_tab+16(%r15), %r12d
	movl	hrdbf_wa_tab+119220(%r15), %esi
	leaq	1(%r12), %rbx
	movq	%rbx, 8(%rsp)
	testl	%esi, %esi
	je	.Lhrdbf_8087
	movabs	$4294967296, %rax
	cmpq	%rax, %rbx
	leaq	hrdbf_wa_tab+34460(%r15), %rbx
	sete	7(%rsp)
	xorl	%ebp, %ebp
.Lhrdbf_8069:
	movl	1680(%rbx), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_8064
	movq	1644(%rbx), %rax
	movzwl	18(%rax), %ecx
	movq	$1, 24(%rsp)
	cmpl	$1, %ecx
	jbe	.Lhrdbf_8067
	cmpb	$0, 7(%rsp)
	jne	.Lhrdbf_8067
	movq	8(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%esi, %esi
	xorl	%edi, %edi
	leaq	24(%rsp), %r9
	call .Lhrdbf_entry_hrdbf_local_nxlayout
	testl	%eax, %eax
	je	.Lhrdbf_8067
	movq	24(%rsp), %rax
	salq	$10, %rax
	je	.Lhrdbf_8067
.Lhrdbf_8071:
	movl	hrdbf_wa_tab+119220(%r15), %eax
	addl	$1, %ebp
	addq	$1920, %rbx
	cmpl	%eax, %ebp
	jb	.Lhrdbf_8069
	testl	%eax, %eax
	setne	%cl
.Lhrdbf_8063:
	imulq	$160912, %r13, %rdx
	leaq	hrdbf_wa_tab(%rdx), %rax
	movl	hrdbf_wa_tab+34028(%rdx), %edx
	testl	%edx, %edx
	je	.Lhrdbf_8080
	cmpb	$0, 34040(%rax)
	je	.Lhrdbf_8080
	cmpb	$0, 40(%rax)
	je	.Lhrdbf_8080
	cmpl	$3, 34020(%rax)
	je	.Lhrdbf_8115
.Lhrdbf_8081:
	imulq	$160912, %r13, %rbx
	xorl	%edx, %edx
	leaq	24(%rsp), %rsi
	cmpl	$1, hrdbf_wa_tab+156344(%rbx)
	leaq	hrdbf_wa_tab(%rbx), %rbp
	sete	%dl
	movq	%rbp, %rdi
	andl	%ecx, %edx
	call .Lhrdbf_entry_hrdbf_file_append_ex.part.0
	movl	%eax, %r9d
	testl	%eax, %eax
	jne	.Lhrdbf_8080
	movl	24(%rsp), %r10d
	movzwl	34(%rbp), %eax
	addq	$hrdbf_wa_tab+64, %rbx
	leal	-1(%r10), %edi
	imulq	%rax, %rdi
	movzwl	32(%rbp), %eax
	addq	%rax, %rdi
	addq	32960(%rbp), %rdi
	cmpw	$0, 36(%rbp)
	je	.Lhrdbf_8086
	.p2align 4
	.p2align 3
.Lhrdbf_8085:
	movq	%rbx, %rsi
	addl	$1, %r9d
	addq	$16, %rbx
	call .Lhrdbf_entry_hrdbf_write_blank
	movzwl	36(%rbp), %eax
	cmpl	%eax, %r9d
	jb	.Lhrdbf_8085
.Lhrdbf_8086:
	movl	%r10d, %ebx
	movq	%rbp, %rdi
	movq	%rbx, %rsi
	call .Lhrdbf_entry_hrdbf_file_write_record
	testl	%eax, %eax
	jne	.Lhrdbf_8116
	imulq	$160912, %r13, %r13
	movl	$0, hrdbf_wa_tab+119232(%r13)
	call .Lhrdbf_entry_hrdbf_app_rebuild_index
	call .Lhrdbf_entry_hrdbf_app_sync_relation
.Lhrdbf_8056:
	addq	$40, %rsp
	movq	%rbx, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8058:
	call .Lhrdbf_entry_hrdbf_app_require_writable
	imulq	$160912, %r13, %rax
	cmpl	$3, hrdbf_wa_tab+34020(%rax)
	jne	.Lhrdbf_8062
	movl	hrdbf_wa_tab+34024(%rax), %edi
	testl	%edi, %edi
	jne	.Lhrdbf_8062
	movl	$.Lhrdbf_C272, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8064:
	movl	1636(%rbx), %r14d
	movl	%r14d, %r11d
	sall	$10, %r11d
	addl	$1536, %r11d
	testl	%r14d, %r14d
	je	.Lhrdbf_8071
	movq	%rbx, %r9
	xorl	%r8d, %r8d
	movl	$67108864, %r10d
.Lhrdbf_8078:
	cmpl	$1, %r14d
	je	.Lhrdbf_8117
	movzwl	(%r9), %ecx
.Lhrdbf_8073:
	leal	-1(%rcx), %eax
	cmpl	$239, %eax
	ja	.Lhrdbf_8074
	leal	6(%rcx), %esi
	movl	$488, %eax
	xorl	%edx, %edx
	addl	$8, %ecx
	divl	%esi
	xorl	%edx, %edx
	movl	%eax, %esi
	movl	$500, %eax
	divl	%ecx
	xorl	%edx, %edx
	movl	%eax, %ecx
	leaq	(%r12,%rsi), %rax
	divq	%rsi
	movq	%rax, %rdi
	cmpq	$1, %rax
	jbe	.Lhrdbf_8075
	leaq	-1(%rcx), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8076:
	addq	%rsi, %rax
	xorl	%edx, %edx
	divq	%rcx
	addq	%rax, %rdi
	cmpq	$1, %rax
	ja	.Lhrdbf_8076
	cmpq	$131072, %rdi
	jbe	.Lhrdbf_8075
.Lhrdbf_8074:
	movl	$.Lhrdbf_C274, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8117:
	movzwl	-208(%rbx), %ecx
	jmp	.Lhrdbf_8073
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8075:
	salq	$9, %rdi
	je	.Lhrdbf_8074
	movq	%r10, %rax
	subq	%rdi, %rax
	cmpq	%r11, %rax
	jb	.Lhrdbf_8074
	addl	$1, %r8d
	addq	%rdi, %r11
	addq	$208, %r9
	cmpl	%r8d, %r14d
	jne	.Lhrdbf_8078
	jmp	.Lhrdbf_8071
.Lhrdbf_8114:
	movl	hrdbf_wa_tab+34024(%rax), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbf_8059
	movl	$1, hrdbf_neterr(%rip)
	xorl	%ebx, %ebx
	jmp	.Lhrdbf_8056
.Lhrdbf_8067:
	movl	$.Lhrdbf_C273, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8115:
	movl	34024(%rax), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_8081
.Lhrdbf_8080:
	movl	$.Lhrdbf_C275, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8087:
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_8063
.Lhrdbf_8113:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_8116:
	movl	$.Lhrdbf_C276, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_append_impl, .-hrdbf_app_append_impl
	.section	.rodata
	.align 8
.Lhrdbf_C277:
	.byte 104,98,99,58,32,68,66,70,32,114,101,108,97,116,105,111,110,32,114,101,113,117,105,114,101,115,32,97,32,100,105,114,101,99,116,32,109,97,116,99,104,105,110,103,32,67,47,78,32,105,110,100,101,120,32,111,114,32,105,110,116,101,103,101,114,32,78,32,114,101,99,111,114,100,32,110,117,109,98,101,114,10,0
	.align 8
.Lhrdbf_C278:
	.byte 104,98,99,58,32,68,66,70,32,99,104,105,108,100,32,97,108,114,101,97,100,121,32,104,97,115,32,97,110,111,116,104,101,114,32,112,97,114,101,110,116,10,0
	.section	.rodata
.Lhrdbf_C279:
	.byte 104,98,99,58,32,99,121,99,108,105,99,32,68,66,70,32,114,101,108,97,116,105,111,110,10,0
	.text
	.p2align 4
	.type	hrdbf_app_relation_set.isra.0, @function
hrdbf_app_relation_set.isra.0:
.Lhrdbf_entry_hrdbf_app_relation_set.isra.0:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %ebx
	movl	%r8d, 12(%rsp)
	testl	%ebx, %ebx
	jne	.Lhrdbf_8148
	movl	hrdbf_wa_cur(%rip), %r14d
	imulq	$160912, %r14, %rax
	movq	%r14, %r13
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_8149
	movq	%rsi, %rbp
	movq	%rcx, %rsi
	movq	%rdi, %r12
	movq	%rdx, %rdi
	movq	%rbp, %rcx
	orq	%rsi, %rcx
	jne	.Lhrdbf_8121
	testb	$1, 12(%rsp)
	je	.Lhrdbf_8150
.Lhrdbf_8121:
	call .Lhrdbf_entry_hrdbf_app_alias_area
	imulq	$160912, %r14, %r15
	movq	%rbp, %rdx
	movq	%r12, %rsi
	movq	%rax, 24(%rsp)
	leaq	hrdbf_wa_tab(%r15), %rdi
	movq	%rdi, 16(%rsp)
	call .Lhrdbf_entry_hrntx_find_field
	movq	24(%rsp), %rcx
	testq	%rcx, %rcx
	je	.Lhrdbf_8123
	leal	1(%r13), %edx
	cmpq	%rdx, %rcx
	je	.Lhrdbf_8123
	movq	16(%rsp), %rdi
	movzwl	36(%rdi), %edx
	cmpl	%edx, %eax
	jnb	.Lhrdbf_8123
	leaq	-1(%rcx), %r10
	leal	1(%rax), %r9d
	movq	%rcx, 16(%rsp)
	imulq	$160912, %r10, %rdx
	movl	%r9d, %esi
	addq	$hrdbf_wa_tab, %rdx
	call .Lhrdbf_entry_hrdbf_app_relation_shape
	movq	16(%rsp), %rcx
	testl	%eax, %eax
	je	.Lhrdbf_8123
	leaq	0(,%r10,4), %r11
	xorl	%eax, %eax
	leaq	hrdbf_wa_tab(%r11), %rdx
	.p2align 4
	.p2align 3
.Lhrdbf_8126:
	cmpl	%eax, %r13d
	je	.Lhrdbf_8125
	movl	156640(%rdx), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_8151
.Lhrdbf_8125:
	addl	$1, %eax
	addq	$160912, %rdx
	cmpl	$8, %eax
	jne	.Lhrdbf_8126
	xorl	%edx, %edx
	leal	-1(%rcx), %edi
	movl	%r13d, %esi
	call .Lhrdbf_entry_hrdbf_app_relation_reaches
	testl	%eax, %eax
	jne	.Lhrdbf_8152
	cmpl	$1, 12(%rsp)
	je	.Lhrdbf_8131
	movq	$0, hrdbf_wa_tab+156640(%r15)
	movq	$0, hrdbf_wa_tab+156648(%r15)
	movq	$0, hrdbf_wa_tab+156656(%r15)
	movq	$0, hrdbf_wa_tab+156664(%r15)
	movq	$0, hrdbf_wa_tab+156672(%r15)
	movq	$0, hrdbf_wa_tab+156680(%r15)
	movq	$0, hrdbf_wa_tab+156688(%r15)
	movq	$0, hrdbf_wa_tab+156696(%r15)
	movq	$0, hrdbf_wa_tab+156704(%r15)
.Lhrdbf_8131:
	imulq	$40228, %r14, %rax
	leaq	39168(%r10,%rax), %rdx
	movl	hrdbf_wa_tab(,%rdx,4), %eax
	testl	%eax, %eax
	je	.Lhrdbf_8129
.Lhrdbf_8130:
	imulq	$160912, %r14, %rax
	movb	%bpl, hrdbf_wa_tab+156704(%r10,%rax)
	testq	%rbp, %rbp
	je	.Lhrdbf_8134
	addq	%r10, %r11
	leaq	(%r10,%r11,2), %rax
	leaq	156712(%r15,%rax), %rcx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8133:
	leaq	(%rcx,%rax), %rdx
	movzbl	(%r12,%rax), %eax
	movb	%al, hrdbf_wa_tab(%rdx)
	leal	1(%rbx), %eax
	movq	%rax, %rbx
	cmpq	%rbp, %rax
	jb	.Lhrdbf_8133
.Lhrdbf_8134:
	imulq	$40228, %r14, %r14
	leaq	39160(%r10,%r14), %rax
	movl	%r9d, hrdbf_wa_tab(,%rax,4)
	addq	$40, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp .Lhrdbf_entry_hrdbf_app_sync_relation
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8129:
	pxor	%xmm2, %xmm2
	movl	$1, %eax
	movdqa	%xmm2, %xmm0
	movd	%eax, %xmm1
	pcmpeqd	hrdbf_wa_tab+156672(%r15), %xmm0
	pshufd	$0, %xmm1, %xmm1
	pandn	%xmm1, %xmm0
	movdqa	%xmm2, %xmm1
	pcmpeqd	hrdbf_wa_tab+156688(%r15), %xmm1
	pcmpeqd	%xmm2, %xmm1
	psubd	%xmm1, %xmm0
	movdqa	%xmm0, %xmm1
	psrldq	$8, %xmm1
	paddd	%xmm1, %xmm0
	movdqa	%xmm0, %xmm1
	psrldq	$4, %xmm1
	paddd	%xmm1, %xmm0
	movd	%xmm0, %eax
	addl	$1, %eax
	movl	%eax, hrdbf_wa_tab(,%rdx,4)
	jmp	.Lhrdbf_8130
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8150:
	movq	$0, hrdbf_wa_tab+156640(%rax)
	movq	$0, hrdbf_wa_tab+156648(%rax)
	movq	$0, hrdbf_wa_tab+156656(%rax)
	movq	$0, hrdbf_wa_tab+156664(%rax)
	movq	$0, hrdbf_wa_tab+156672(%rax)
	movq	$0, hrdbf_wa_tab+156680(%rax)
	movq	$0, hrdbf_wa_tab+156688(%rax)
	movq	$0, hrdbf_wa_tab+156696(%rax)
	movq	$0, hrdbf_wa_tab+156704(%rax)
	addq	$40, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_8151:
	movl	$.Lhrdbf_C278, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8123:
	movl	$.Lhrdbf_C277, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8149:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8148:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_8152:
	movl	$.Lhrdbf_C279, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_relation_set.isra.0, .-hrdbf_app_relation_set.isra.0
	.section	.rodata
	.align 8
.Lhrdbf_C281:
	.byte 104,98,99,58,32,68,66,70,32,78,84,88,32,101,120,99,101,101,100,115,32,99,97,112,97,99,105,116,121,10,0
	.align 8
.Lhrdbf_C282:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,99,114,101,97,116,105,111,110,32,102,97,105,108,101,100,32,40,102,111,114,109,97,116,32,111,114,32,73,47,79,41,10,0
	.align 8
.Lhrdbf_C283:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,105,108,101,110,97,109,101,32,108,101,110,103,116,104,32,111,117,116,115,105,100,101,32,115,117,112,112,111,114,116,101,100,32,114,97,110,103,101,10,0
	.align 8
.Lhrdbf_C284:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,102,105,108,101,110,97,109,101,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.section	.rodata
.Lhrdbf_C285:
	.byte 104,98,99,58,32,72,82,86,70,80,32,100,105,115,97,108,108,111,119,115,32,105,110,100,101,120,101,115,10,0
	.section	.rodata
	.align 8
.Lhrdbf_C286:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,107,101,121,32,102,105,101,108,100,32,110,111,116,32,102,111,117,110,100,32,111,114,32,117,110,115,117,112,112,111,114,116,101,100,32,102,105,120,101,100,45,119,105,100,116,104,32,101,120,112,114,101,115,115,105,111,110,10,0
	.align 8
.Lhrdbf_C287:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,99,114,101,97,116,105,111,110,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
	.section	.rodata
.Lhrdbf_C288:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,97,108,114,101,97,100,121,32,111,112,101,110,10,0
	.text
	.p2align 4
	.type	hrdbf_app_indexon_internal.isra.0, @function
hrdbf_app_indexon_internal.isra.0:
.Lhrdbf_entry_hrdbf_app_indexon_internal.isra.0:
	pushq	%r15
	xorl	%eax, %eax
	pushq	%r14
	movq	%rsi, %r14
	movq	%rcx, %rsi
	movl	$26, %ecx
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$4360, %rsp
	movl	hrdbf_wa_cur(%rip), %ebp
	leaq	48(%rsp), %r12
	movq	%rdi, 8(%rsp)
	movq	%r12, %rdi
	movq	%r8, 16(%rsp)
	rep stosq
	imulq	$160912, %rbp, %rax
	movl	%r9d, 28(%rsp)
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_8184
	leaq	-1(%rsi), %rax
	cmpq	$4090, %rax
	ja	.Lhrdbf_8185
	xorl	%eax, %eax
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_8155
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8175:
	movq	%r13, %rcx
.Lhrdbf_8155:
	movzbl	(%rdx,%rcx), %edi
	testb	%dil, %dil
	je	.Lhrdbf_8186
	leaq	1(%rcx), %r13
	cmpb	$47, %dil
	movb	%dil, 256(%rsp,%rcx)
	cmove	%r13, %rax
	cmpq	%r13, %rsi
	jne	.Lhrdbf_8175
	cmpq	%r13, %rax
	jnb	.Lhrdbf_8158
	addq	%rdx, %rax
	xorl	%esi, %esi
	addq	%r13, %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8159:
	xorl	%edi, %edi
	cmpb	$46, (%rax)
	sete	%dil
	addq	$1, %rax
	orq	%rdi, %rsi
	cmpq	%rdx, %rax
	jne	.Lhrdbf_8159
	testq	%rsi, %rsi
	je	.Lhrdbf_8158
.Lhrdbf_8160:
	movb	$0, 256(%rsp,%r13)
	imulq	$160912, %rbp, %r15
	cmpl	$4, hrdbf_wa_tab+34020(%r15)
	leaq	hrdbf_wa_tab(%r15), %rbx
	je	.Lhrdbf_8187
	movq	8(%rsp), %rdx
	movq	%r14, %rcx
	movq	%rbx, %rsi
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_local_nxshape
	testl	%eax, %eax
	je	.Lhrdbf_8188
	movl	156356(%rbx), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_8189
	movzwl	76(%rsp), %ecx
	movl	$1022, %eax
	xorl	%edx, %edx
	movq	$1, 40(%rsp)
	addl	$10, %ecx
	idivl	%ecx
	movl	16(%rbx), %edx
	leal	-1(%rax), %ecx
	andl	$-2, %ecx
	cmpl	$1, %ecx
	ja	.Lhrdbf_8190
.Lhrdbf_8183:
	movl	$.Lhrdbf_C281, %edi
.Lhrdbf_8170:
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8158:
	movl	$2020896302, 256(%rsp,%r13)
	leaq	5(%rcx), %r13
	jmp	.Lhrdbf_8160
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8190:
	xorl	%r8d, %r8d
	xorl	%esi, %esi
	leaq	40(%rsp), %r9
	xorl	%edi, %edi
	call .Lhrdbf_entry_hrdbf_local_nxlayout
	testl	%eax, %eax
	je	.Lhrdbf_8183
	movq	40(%rsp), %rax
	salq	$10, %rax
	je	.Lhrdbf_8183
	leaq	256(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_app_find_bag
	testl	%eax, %eax
	jns	.Lhrdbf_8191
	call .Lhrdbf_entry_hrdbf_app_new_order
	subq	$8, %rsp
	movq	%r14, %r9
	movq	%r12, %rcx
	movl	119216(%rbx), %edx
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	movq	%rbx, %rdx
	salq	$7, %rax
	leaq	hrdbf_wa_tab+34224(%r15,%rax), %rdi
	movl	4440(%rsp), %eax
	pushq	%rax
	pushq	4440(%rsp)
	pushq	4440(%rsp)
	movl	60(%rsp), %eax
	pushq	%rax
	xorl	%eax, %eax
	cmpq	$0, 56(%rsp)
	setne	%al
	pushq	%rax
	movq	56(%rsp), %r8
	leaq	304(%rsp), %rsi
	call .Lhrdbf_entry_hrntx_file_create
	addq	$48, %rsp
	testl	%eax, %eax
	jne	.Lhrdbf_8192
	movl	119216(%rbx), %ecx
	xorl	%eax, %eax
	salq	$12, %rcx
	addq	%r15, %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8171:
	movzbl	256(%rsp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+123576(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %r13
	jne	.Lhrdbf_8171
	imulq	$160912, %rbp, %rbp
	movl	hrdbf_callback_mode(%rip), %eax
	movl	$1, hrdbf_wa_tab+119236(%rbp)
	testl	%eax, %eax
	jne	.Lhrdbf_8193
	call .Lhrdbf_entry_hrdbf_app_raw_top
	call .Lhrdbf_entry_hrdbf_app_sync_relation
	addq	$4360, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_8186:
	movl	$.Lhrdbf_C284, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8188:
	movl	$.Lhrdbf_C286, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8187:
	movl	$.Lhrdbf_C285, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8189:
	movl	$.Lhrdbf_C287, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8185:
	movl	$.Lhrdbf_C283, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8184:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8191:
	movl	$.Lhrdbf_C288, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8192:
	movl	$.Lhrdbf_C282, %edi
	cmpl	$4, %eax
	jne	.Lhrdbf_8170
	jmp	.Lhrdbf_8183
.Lhrdbf_8193:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_indexon_internal.isra.0, .-hrdbf_app_indexon_internal.isra.0
	.section	.rodata
	.align 8
.Lhrdbf_C289:
	.byte 104,98,99,58,32,78,84,88,32,105,110,100,101,120,32,111,112,116,105,111,110,115,32,114,101,113,117,105,114,101,32,97,32,68,66,70,78,84,88,32,119,111,114,107,32,97,114,101,97,10,0
	.align 8
.Lhrdbf_C290:
	.byte 104,98,99,58,32,78,84,88,32,70,79,82,32,114,101,113,117,105,114,101,115,32,97,32,108,111,103,105,99,97,108,32,102,105,101,108,100,32,111,114,32,115,117,112,112,111,114,116,101,100,32,98,111,111,108,101,97,110,32,101,120,112,114,101,115,115,105,111,110,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_indexon_opts
	.type	hrdbf_app_indexon_opts, @function
hrdbf_app_indexon_opts:
.Lhrdbf_entry_hrdbf_app_indexon_opts:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$232, %rsp
	movq	%rdi, 8(%rsp)
	movl	hrdbf_callback_mode(%rip), %edi
	testl	%edi, %edi
	jne	.Lhrdbf_8204
	movq	%r8, %r15
	leaq	16(%rsp), %r8
	xorl	%eax, %eax
	movq	%rcx, %r14
	movq	%r8, %rdi
	movl	$26, %ecx
	movq	%rsi, %r12
	rep stosq
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rsi
	je	.Lhrdbf_8205
	movl	119464(%rsi), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_8206
	testq	%r9, %r9
	je	.Lhrdbf_8199
	movzbl	(%r15), %eax
	subl	$48, %eax
	cmpb	$3, %al
	ja	.Lhrdbf_8199
	leaq	-1(%r9), %rbx
	leaq	1(%r15), %rbp
	movq	%rdx, %r13
	movq	%r8, %rdi
	movq	%rbx, %rcx
	movq	%rbp, %rdx
	call .Lhrdbf_entry_hrntx_filter_compile
	testl	%eax, %eax
	je	.Lhrdbf_8199
	movzbl	(%r15), %r8d
	subq	$8, %rsp
	movq	%r14, %rcx
	movq	%r13, %rdx
	pushq	$0
	movq	%r12, %rsi
	pushq	%rbx
	movl	%r8d, %r9d
	andl	$1, %r8d
	pushq	%rbp
	movq	40(%rsp), %rdi
	andl	$2, %r9d
	call .Lhrdbf_entry_hrdbf_app_indexon_internal.isra.0
	addq	$264, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_8199:
	movl	$.Lhrdbf_C290, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8206:
	movl	$.Lhrdbf_C289, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8205:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8204:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_indexon_opts, .-hrdbf_app_indexon_opts
	.p2align 4
	.globl	hrdbf_app_indexon
	.type	hrdbf_app_indexon, @function
hrdbf_app_indexon:
.Lhrdbf_entry_hrdbf_app_indexon:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_8210
	subq	$8, %rsp
	xorl	%r9d, %r9d
	pushq	$0
	pushq	$0
	pushq	$0
	call .Lhrdbf_entry_hrdbf_app_indexon_internal.isra.0
	movl	$1, %eax
	addq	$40, %rsp
	ret
.Lhrdbf_8210:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_indexon, .-hrdbf_app_indexon
	.section	.rodata
	.align 8
.Lhrdbf_C291:
	.byte 104,98,99,58,32,67,68,88,32,102,105,101,108,100,32,97,110,100,32,116,97,103,32,110,97,109,101,115,32,109,117,115,116,32,98,101,32,49,32,116,111,32,49,48,32,99,104,97,114,97,99,116,101,114,115,10,0
	.align 8
.Lhrdbf_C292:
	.byte 104,98,99,58,32,67,68,88,32,116,97,103,32,114,101,113,117,105,114,101,115,32,97,110,32,111,114,100,105,110,97,114,121,32,105,100,101,110,116,105,102,105,101,114,10,0
	.align 8
.Lhrdbf_C293:
	.byte 104,98,99,58,32,110,97,116,105,118,101,32,67,68,88,32,99,114,101,97,116,105,111,110,32,114,101,113,117,105,114,101,115,32,97,32,99,104,97,114,97,99,116,101,114,32,102,105,101,108,100,32,111,114,32,115,117,112,112,111,114,116,101,100,32,102,105,120,101,100,45,119,105,100,116,104,32,101,120,112,114,101,115,115,105,111,110,44,32,110,117,109,101,114,105,99,32,78,32,60,61,49,54,32,111,114,32,100,97,116,101,32,102,105,101,108,100,10,0
	.align 8
.Lhrdbf_C294:
	.byte 104,98,99,58,32,99,117,115,116,111,109,32,116,97,103,32,114,101,113,117,105,114,101,115,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,32,119,105,116,104,111,117,116,32,70,79,82,32,111,114,32,85,78,73,81,85,69,10,0
	.align 8
.Lhrdbf_C295:
	.byte 104,98,99,58,32,67,68,88,32,70,79,82,32,114,101,113,117,105,114,101,115,32,97,32,108,111,103,105,99,97,108,32,102,105,101,108,100,32,111,114,32,115,117,112,112,111,114,116,101,100,32,98,111,111,108,101,97,110,32,101,120,112,114,101,115,115,105,111,110,10,0
	.align 8
.Lhrdbf_C296:
	.byte 104,98,99,58,32,67,68,88,32,114,101,112,108,97,99,101,109,101,110,116,32,114,101,113,117,105,114,101,115,32,97,110,32,101,120,105,115,116,105,110,103,32,110,111,110,45,99,117,115,116,111,109,32,116,97,103,10,0
	.align 8
.Lhrdbf_C297:
	.byte 104,98,99,58,32,67,68,88,32,100,117,112,108,105,99,97,116,101,32,116,97,103,32,111,114,32,117,110,115,117,112,112,111,114,116,101,100,32,98,97,103,32,99,97,112,97,99,105,116,121,10,0
	.align 8
.Lhrdbf_C298:
	.byte 104,98,99,58,32,67,68,88,32,114,101,112,108,97,99,101,109,101,110,116,32,114,101,113,117,105,114,101,115,32,97,110,32,111,112,101,110,32,101,120,105,115,116,105,110,103,32,98,97,103,10,0
	.align 8
.Lhrdbf_C299:
	.byte 104,98,99,58,32,67,68,88,32,99,114,101,97,116,105,111,110,32,114,101,113,117,105,114,101,115,32,110,111,32,101,120,105,115,116,105,110,103,32,111,112,101,110,32,111,114,100,101,114,10,0
	.section	.rodata
.Lhrdbf_C300:
	.byte 104,98,99,58,32,67,68,88,32,105,110,100,101,120,32,97,108,114,101,97,100,121,32,111,112,101,110,10,0
	.section	.rodata
	.align 8
.Lhrdbf_C301:
	.byte 104,98,99,58,32,68,66,70,32,97,108,114,101,97,100,121,32,100,101,99,108,97,114,101,115,32,97,32,115,116,114,117,99,116,117,114,97,108,32,105,110,100,101,120,10,0
	.align 8
.Lhrdbf_C302:
	.byte 104,98,99,58,32,67,68,88,32,99,114,101,97,116,105,111,110,32,101,120,99,101,101,100,115,32,99,97,112,97,99,105,116,121,10,0
	.align 8
.Lhrdbf_C303:
	.byte 104,98,99,58,32,67,68,88,32,99,114,101,97,116,105,111,110,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C304:
	.byte 104,98,99,58,32,67,68,88,32,99,114,101,97,116,105,111,110,32,105,109,97,103,101,32,118,97,108,105,100,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C305:
	.byte 104,98,99,58,32,67,68,88,32,99,114,101,97,116,105,111,110,32,102,97,105,108,101,100,32,97,110,100,32,116,104,101,32,105,110,99,111,109,112,108,101,116,101,32,102,105,108,101,32,99,111,117,108,100,32,110,111,116,32,98,101,32,114,101,109,111,118,101,100,10,0
	.align 8
.Lhrdbf_C306:
	.byte 104,98,99,58,32,67,68,88,32,101,120,99,108,117,115,105,118,101,32,99,114,101,97,116,105,111,110,32,102,97,105,108,101,100,59,32,101,120,105,115,116,105,110,103,32,102,105,108,101,115,32,97,114,101,32,110,111,116,32,114,101,112,108,97,99,101,100,10,0
	.align 8
.Lhrdbf_C307:
	.byte 104,98,99,58,32,67,68,88,32,114,101,111,112,101,110,32,102,97,105,108,101,100,32,97,110,100,32,116,104,101,32,110,101,119,32,102,105,108,101,32,99,111,117,108,100,32,110,111,116,32,98,101,32,114,101,109,111,118,101,100,10,0
	.align 8
.Lhrdbf_C308:
	.byte 104,98,99,58,32,67,68,88,32,99,114,101,97,116,105,111,110,32,99,111,117,108,100,32,110,111,116,32,114,101,111,112,101,110,32,116,104,101,32,110,101,119,32,105,110,100,101,120,10,0
	.align 8
.Lhrdbf_C309:
	.byte 104,98,99,58,32,67,68,88,32,104,101,97,100,101,114,32,119,114,105,116,101,32,97,110,100,32,114,111,108,108,98,97,99,107,32,102,97,105,108,101,100,59,32,110,101,119,32,105,110,100,101,120,32,114,101,116,97,105,110,101,100,10,0
	.align 8
.Lhrdbf_C310:
	.byte 104,98,99,58,32,67,68,88,32,104,101,97,100,101,114,32,119,114,105,116,101,32,102,97,105,108,101,100,59,32,105,110,100,101,120,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C311:
	.byte 104,98,99,58,32,67,68,88,32,104,101,97,100,101,114,32,119,114,105,116,101,32,102,97,105,108,101,100,59,32,110,101,119,32,105,110,100,101,120,32,99,111,117,108,100,32,110,111,116,32,98,101,32,114,101,109,111,118,101,100,10,0
	.align 8
.Lhrdbf_C312:
	.byte 104,98,99,58,32,67,68,88,32,99,114,101,97,116,105,111,110,32,99,111,117,108,100,32,110,111,116,32,109,97,114,107,32,116,104,101,32,68,66,70,32,104,101,97,100,101,114,10,0
	.text
	.p2align 4
	.type	hrdbf_app_create_cdx_file, @function
hrdbf_app_create_cdx_file:
.Lhrdbf_entry_hrdbf_app_create_cdx_file:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movq	%rdi, %rbp
	pushq	%rbx
	subq	$2312, %rsp
	movl	hrdbf_wa_cur(%rip), %r12d
	movq	%rcx, 8(%rsp)
	leaq	224(%rsp), %rdi
	movl	$26, %ecx
	imulq	$160912, %r12, %rax
	movq	%r8, 16(%rsp)
	movl	%r9d, (%rsp)
	leaq	hrdbf_wa_tab(%rax), %r15
	movq	%rax, 24(%rsp)
	movq	32960(%r15), %rax
	movzbl	28(%rax), %eax
	movb	%al, 48(%rsp)
	xorl	%eax, %eax
	cmpb	$0, 0(%rbp)
	rep stosq
	movl	$26, %ecx
	leaq	432(%rsp), %rdi
	rep stosq
	je	.Lhrdbf_8212
	leaq	-1(%rdx), %rax
	movq	%rdx, %r13
	cmpq	$9, %rax
	ja	.Lhrdbf_8212
	leaq	-1(%r8), %rax
	cmpq	$199, %rax
	ja	.Lhrdbf_8212
	movq	%rsi, %r14
	movq	%rsi, %rax
	leaq	(%rdx,%rsi), %rdx
	movabs	$-149533581247488, %rsi
	.p2align 4
	.p2align 3
.Lhrdbf_8216:
	movzbl	(%rax), %ebx
	leal	-48(%rbx), %ecx
	cmpb	$47, %cl
	jbe	.Lhrdbf_8404
.Lhrdbf_8214:
	movl	$.Lhrdbf_C292, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8404:
	movq	%rsi, %rbx
	sarq	%cl, %rbx
	andl	$1, %ebx
	jne	.Lhrdbf_8214
	addq	$1, %rax
	cmpq	%rdx, %rax
	jne	.Lhrdbf_8216
	movq	16(%rsp), %rcx
	movq	8(%rsp), %rdx
	movq	%r15, %rsi
	leaq	224(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_local_cxshape
	testl	%eax, %eax
	je	.Lhrdbf_8405
	movl	2376(%rsp), %edi
	movl	2408(%rsp), %r8d
	testl	%edi, %edi
	setne	%al
	setne	55(%rsp)
	movzbl	%al, %eax
	movl	%eax, 428(%rsp)
	movl	2384(%rsp), %eax
	shrl $1, %eax
	movl	%eax, %edx
	andl	$1, %eax
	movl	%eax, 260(%rsp)
	andl	$1, %edx
	xorl	%eax, %eax
	testl	%r8d, %r8d
	setne	%al
	movl	%eax, 264(%rsp)
	je	.Lhrdbf_8218
	movl	(%rsp), %eax
	xorl	$1, %eax
	andl	$1, %eax
	cmpq	$0, 2400(%rsp)
	setne	%cl
	orb	%cl, %al
	jne	.Lhrdbf_8337
	testb	%dl, %dl
	jne	.Lhrdbf_8337
.Lhrdbf_8218:
	movq	2400(%rsp), %rcx
	movq	2392(%rsp), %rdx
	movq	%r15, %rsi
	leaq	224(%rsp), %rdi
	call .Lhrdbf_entry_hrntx_filter_compile
	testl	%eax, %eax
	je	.Lhrdbf_8406
	movl	(%rsp), %esi
	testl	%esi, %esi
	je	.Lhrdbf_8221
	imulq	$160912, %r12, %rax
	addq	$hrdbf_wa_tab, %rax
	movl	156344(%rax), %edx
	cmpl	$1, %edx
	je	.Lhrdbf_8407
	movl	2416(%rsp), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbf_8294
	orl	119220(%rax), %edx
	jne	.Lhrdbf_8408
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_app_find_bag
	testl	%eax, %eax
	jns	.Lhrdbf_8409
	testb	$1, 48(%rsp)
	jne	.Lhrdbf_8410
.Lhrdbf_8298:
	movzwl	252(%rsp), %edi
	leal	-1(%rdi), %eax
	movl	%edi, 40(%rsp)
	cmpl	$239, %eax
	ja	.Lhrdbf_8299
	imulq	$160912, %r12, %rax
	movl	hrdbf_wa_tab+16(%rax), %r8d
	testq	%r8, %r8
	jne	.Lhrdbf_8411
	movq	$512, 64(%rsp)
.Lhrdbf_8300:
	movq	64(%rsp), %rax
	addq	$7, %r8
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	shrq	$3, %r8
	movl	$34, %r10d
	movl	$3, %edx
	leaq	2560(%rax), %rsi
	shrq	$9, %rax
	movq	%r8, 72(%rsp)
	movq	$-1, %r8
	addq	$12, %rax
	movq	%rsi, 56(%rsp)
	shrq	$3, %rax
	movq	%rax, 32(%rsp)
	movl	$9, %eax
	syscall
	movq	$0, 24(%rsp)
	leaq	4095(%rax), %rdx
	cmpq	$4094, %rdx
	jbe	.Lhrdbf_8304
	movq	%rax, 24(%rsp)
	movq	%rax, %rbx
.Lhrdbf_8304:
	imulq	$160912, %r12, %rax
	movl	40(%rsp), %edi
	xorl	%r9d, %r9d
	movq	32(%rsp), %rsi
	movl	$34, %r10d
	movq	$-1, %r8
	leal	16(%rdi), %edx
	movq	72(%rsp), %rdi
	movl	hrdbf_wa_tab+16(%rax), %eax
	addl	$1, %eax
	imulq	%rdx, %rax
	movl	$3, %edx
	addq	%rdi, %rax
	xorl	%edi, %edi
	addq	%rax, %rsi
	movl	$9, %eax
	movq	%rsi, 72(%rsp)
	syscall
	movq	%rax, 32(%rsp)
	movq	%rax, %rdi
	addq	$4095, %rax
	cmpq	$4094, %rax
	ja	.Lhrdbf_8412
.Lhrdbf_8305:
	movl	$.Lhrdbf_C303, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8407:
	movq	24(%rsp), %rdx
	xorl	%ebp, %ebp
	xorl	%eax, %eax
.Lhrdbf_8222:
	imulq	$160912, %r12, %rcx
	leaq	hrdbf_wa_tab+34224(%rdx), %rdi
	movq	%rdi, 8(%rsp)
	leaq	hrdbf_wa_tab(%rcx), %r8
	movl	%eax, 119216(%r8)
	movl	%eax, %eax
	movq	%rax, %rdx
	salq	$4, %rdx
	subq	%rax, %rdx
	movq	%rdx, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rcx,%rax), %rcx
	movq	%rcx, (%rsp)
	movq	36120(%rcx), %rsi
	movq	36104(%rcx), %rdi
	movl	2416(%rsp), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_8225
	leaq	96(%rsp), %rbx
	movq	%rbx, %rdx
	call .Lhrdbf_entry_hrcdx_directory
	testl	%eax, %eax
	je	.Lhrdbf_8227
	movq	(%rsp), %rcx
	cmpl	36096(%rcx), %eax
	je	.Lhrdbf_8413
.Lhrdbf_8227:
	movl	$.Lhrdbf_C296, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8221:
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_app_find_bag
	testl	%eax, %eax
	js	.Lhrdbf_8224
	movslq	%eax, %rdx
	movq	24(%rsp), %rdi
	movq	%rdx, %rbp
	salq	$4, %rbp
	subq	%rdx, %rbp
	salq	$7, %rbp
	leaq	(%rdi,%rbp), %rdx
	jmp	.Lhrdbf_8222
.Lhrdbf_8225:
	leaq	96(%rsp), %rbx
	movq	%r8, (%rsp)
	movq	%rbx, %rdx
	call .Lhrdbf_entry_hrcdx_directory
	leal	-1(%rax), %r9d
	cmpl	$6, %r9d
	ja	.Lhrdbf_8252
	movzwl	254(%rsp), %edi
	movq	(%rsp), %r8
	movw	%di, 16(%rsp)
	cmpw	36(%r8), %di
	jnb	.Lhrdbf_8252
	xorl	%ecx, %ecx
	leaq	80(%rsp), %rdx
.Lhrdbf_8255:
	movl	$32, %esi
	cmpq	%r13, %rcx
	jnb	.Lhrdbf_8254
	movzbl	(%r14,%rcx), %esi
	leal	-97(%rsi), %r8d
	leal	-32(%rsi), %edi
	cmpb	$26, %r8b
	cmovb	%edi, %esi
.Lhrdbf_8254:
	movb	%sil, (%rdx,%rcx)
	addq	$1, %rcx
	cmpq	$10, %rcx
	jne	.Lhrdbf_8255
	movq	%rbx, %rsi
	xorl	%edi, %edi
.Lhrdbf_8259:
	xorl	%ecx, %ecx
.Lhrdbf_8261:
	movzbl	(%rdx,%rcx), %r14d
	cmpb	%r14b, (%rsi,%rcx)
	jne	.Lhrdbf_8414
	addq	$1, %rcx
	cmpq	$10, %rcx
	jne	.Lhrdbf_8261
.Lhrdbf_8252:
	movl	$.Lhrdbf_C297, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8411:
	leal	6(%rdi), %ecx
	movl	$488, %eax
	xorl	%edx, %edx
	divl	%ecx
	xorl	%edx, %edx
	movl	%eax, %ecx
	leaq	-1(%r8,%rcx), %rax
	divq	%rcx
	movq	%rax, %rcx
	cmpq	$1, %rax
	jbe	.Lhrdbf_8415
	movl	40(%rsp), %eax
	xorl	%edx, %edx
	movq	%rcx, %rdi
	leal	8(%rax), %esi
	movl	$500, %eax
	divl	%esi
	movl	%eax, %esi
	movq	%rcx, %rax
	leaq	-1(%rsi), %r9
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8303:
	addq	%r9, %rax
	xorl	%edx, %edx
	divq	%rsi
	addq	%rax, %rdi
	cmpq	$1, %rax
	ja	.Lhrdbf_8303
	cmpq	$131072, %rdi
	jbe	.Lhrdbf_8416
.Lhrdbf_8299:
	movl	$.Lhrdbf_C302, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8224:
	movl	2416(%rsp), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_8294
	imulq	$160912, %r12, %rax
	cmpl	$8, hrdbf_wa_tab+119220(%rax)
	jne	.Lhrdbf_8298
	movl	$.Lhrdbf_C113, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8412:
	testq	%rbx, %rbx
	je	.Lhrdbf_8305
	testq	%rdi, %rdi
	je	.Lhrdbf_8305
	movq	24(%rsp), %rdi
	movq	64(%rsp), %rdx
	pxor	%xmm0, %xmm0
	movq	%rdi, %rax
	leaq	2560(%rdi,%rdx), %rdx
.Lhrdbf_8308:
	movups	%xmm0, (%rax)
	addq	$32, %rax
	movups	%xmm0, -16(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbf_8308
	subq	$8, %rsp
	movq	%r14, %rsi
	movq	%r13, %rdx
	movl	2376(%rsp), %eax
	pushq	%rax
	movq	40(%rsp), %r14
	movq	32(%rsp), %r8
	movl	56(%rsp), %r9d
	movq	24(%rsp), %rcx
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrcdx_seed_first
	movzbl	71(%rsp), %eax
	movb	$0, 2039(%r14)
	leaq	240(%rsp), %rsi
	movq	%r8, %rdx
	leaq	1536(%r14), %rdi
	movb	%al, 2038(%r14)
	call .Lhrdbf_entry_hrcdx_options.isra.0
	popq	%rdi
	pushq	80(%rsp)
	movq	%r15, %r8
	movq	48(%rsp), %r9
	movl	$3072, %edx
	movq	%r14, %rdi
	movq	%r14, %rsi
	leaq	240(%rsp), %rcx
	call .Lhrdbf_entry_hrcdx_build
	popq	%r8
	popq	%r10
	movq	%rax, %r13
	imulq	$160912, %r12, %rax
	movq	56(%rsp), %rdi
	leaq	-1(%r13), %rdx
	addq	$hrdbf_wa_tab, %rax
	movl	16(%rax), %r9d
	cmpq	%rdi, %rdx
	jnb	.Lhrdbf_8310
	movq	$0, 432(%rsp)
	xorl	%esi, %esi
	cmpb	$0, 40(%rax)
	movq	$0, 440(%rsp)
	movq	$0, 448(%rsp)
	movq	$0, 456(%rsp)
	movw	%si, 464(%rsp)
	movq	$0, 632(%rsp)
	movl	$0, 560(%rsp)
	movl	$0, 476(%rsp)
	movq	$0, 468(%rsp)
	movq	$0, 480(%rsp)
	movq	$0, 488(%rsp)
	movq	$0, 576(%rsp)
	movq	$0, 568(%rsp)
	je	.Lhrdbf_8310
	subq	$8, %rsp
	leaq	0(,%r9,8), %rax
	movq	%r15, %rcx
	pushq	$0
	movq	88(%rsp), %r14
	movq	%r14, %rdx
	subq	%rax, %rdx
	pushq	%rdx
	movq	56(%rsp), %rdi
	movq	%r13, %rdx
	addq	%rdi, %rax
	movq	%rdi, %r8
	pushq	%rax
	movq	56(%rsp), %rsi
	leaq	464(%rsp), %rax
	movq	%rdi, 64(%rsp)
	movq	%rax, %rdi
	call .Lhrdbf_entry_hrcdx_open_tag.part.0
	addq	$32, %rsp
	testl	%eax, %eax
	jne	.Lhrdbf_8310
	movq	24(%rsp), %rsi
	xorl	%ecx, %ecx
	movq	%r13, %rdx
	movq	%rbp, %rdi
	movq	$0, 432(%rsp)
	xorl	%r13d, %r13d
	movq	$0, 440(%rsp)
	movq	$0, 448(%rsp)
	movq	$0, 456(%rsp)
	movw	%cx, 464(%rsp)
	movq	$0, 632(%rsp)
	movl	$0, 560(%rsp)
	movl	$0, 476(%rsp)
	movq	$0, 468(%rsp)
	movq	$0, 480(%rsp)
	movq	$0, 488(%rsp)
	movq	$0, 576(%rsp)
	movq	$0, 568(%rsp)
	call .Lhrdbf_entry_hrdbf_app_create_new
	movq	56(%rsp), %rsi
	movq	%rbx, %rdi
	movq	%r13, %rdx
	movl	$11, %r8d
	movl	%eax, %r9d
	movq	%r8, %rax
	syscall
	movq	32(%rsp), %rdi
	movq	%r8, %rax
	movq	%r14, %rsi
	syscall
	cmpl	$-1, %r9d
	je	.Lhrdbf_8417
	testl	%r9d, %r9d
	je	.Lhrdbf_8418
	call .Lhrdbf_entry_hrdbf_app_new_order
	movl	hrdbf_wa_cur(%rip), %ebx
	movq	%rbp, %rsi
	imulq	$160912, %rbx, %rdx
	movl	hrdbf_wa_tab+119216(%rdx), %ecx
	movq	%rcx, %rax
	salq	$4, %rax
	subq	%rcx, %rax
	movl	$1, %ecx
	salq	$7, %rax
	leaq	hrdbf_wa_tab+34224(%rdx,%rax), %rdi
	movq	%r15, %rdx
	call .Lhrdbf_entry_hrntx_file_open
	testl	%eax, %eax
	je	.Lhrdbf_8313
	movl	$87, %eax
	movq	%rbp, %rdi
	movq	%r13, %rsi
	movq	%r13, %rdx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_8419
	movl	$.Lhrdbf_C308, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8310:
	movl	$.Lhrdbf_C304, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8313:
	movl	(%rsp), %edx
	testl	%edx, %edx
	je	.Lhrdbf_8315
	movzbl	48(%rsp), %r9d
	movl	$18, %r8d
	movl	$1, %edx
	leaq	640(%rsp), %rsi
	orl	$1, %r9d
	movb	%r9b, 640(%rsp)
.Lhrdbf_8316:
	imulq	$160912, %rbx, %rax
	movl	$28, %r10d
	movq	hrdbf_wa_tab+34032(%rax), %rdi
	movq	%r8, %rax
	syscall
	movl	hrdbf_wa_cur(%rip), %ebx
	cmpq	$-4, %rax
	je	.Lhrdbf_8316
	cmpq	$1, %rax
	je	.Lhrdbf_8317
	movzbl	48(%rsp), %eax
	movl	$18, %r8d
	movl	$1, %edx
	movb	%al, 640(%rsp)
.Lhrdbf_8318:
	movl	hrdbf_wa_cur(%rip), %eax
	movl	$28, %r10d
	imulq	$160912, %rax, %rax
	movq	hrdbf_wa_tab+34032(%rax), %rdi
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_8318
	cmpq	$1, %rax
	jne	.Lhrdbf_8420
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$160912, %rdx, %rdx
	movl	hrdbf_wa_tab+119216(%rdx), %ecx
	movq	%rcx, %rax
	salq	$4, %rax
	subq	%rcx, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab+34224(%rdx,%rax), %rdi
	call .Lhrdbf_entry_hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbf_8421
	xorl	%edx, %edx
	movl	$87, %eax
	movq	%rbp, %rdi
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_8422
	movl	$.Lhrdbf_C312, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8317:
	imulq	$160912, %r12, %r12
	movq	hrdbf_wa_tab+32960(%r12), %rax
	movb	%r9b, 28(%rax)
	imulq	$160912, %rbx, %rax
	movl	$1, hrdbf_wa_tab+156344(%rax)
.Lhrdbf_8315:
	imulq	$160912, %rbx, %rax
	movzbl	0(%rbp), %edx
	movl	hrdbf_wa_tab+119216(%rax), %ecx
	salq	$12, %rcx
	addq	%rax, %rcx
	xorl	%eax, %eax
	movb	%dl, hrdbf_wa_tab+123576(%rcx)
	testb	%dl, %dl
	je	.Lhrdbf_8324
.Lhrdbf_8325:
	addq	$1, %rax
	movzbl	0(%rbp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+123576(%rcx,%rax)
	testb	%dl, %dl
	jne	.Lhrdbf_8325
.Lhrdbf_8324:
	imulq	$160912, %rbx, %rbx
	movl	hrdbf_callback_mode(%rip), %eax
	movl	$1, hrdbf_wa_tab+119236(%rbx)
	testl	%eax, %eax
	jne	.Lhrdbf_8323
.Lhrdbf_8293:
	call .Lhrdbf_entry_hrdbf_app_raw_top
	call .Lhrdbf_entry_hrdbf_app_sync_relation
	addq	$2312, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_8419:
	movl	$.Lhrdbf_C307, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8414:
	jb	.Lhrdbf_8257
.Lhrdbf_8402:
	movl	%edi, (%rsp)
	movq	24(%rsp), %rdi
	leaq	640(%rsp), %rsi
	leaq	hrdbf_wa_tab+34432(%rdi,%rbp), %r13
	movq	%rsi, %rdi
	xorl	%ebp, %ebp
.Lhrdbf_8258:
	movq	8(%rsp), %rcx
	cmpl	$1, %eax
	cmovne	%r13, %rcx
	movq	(%rcx), %r8
	movq	56(%rcx), %xmm0
	movq	%r8, (%rdi)
	movq	8(%rcx), %r8
	pshufd	$0xe5, %xmm0, %xmm5
	movd	%xmm5, %r11d
	movq	%xmm0, 56(%rdi)
	movq	%r8, 8(%rdi)
	movq	16(%rcx), %r8
	movq	%r8, 16(%rdi)
	movl	24(%rcx), %r8d
	movl	%r8d, 24(%rdi)
	movl	28(%rcx), %r8d
	movl	%r8d, 28(%rdi)
	movzwl	32(%rcx), %r8d
	movw	%r8w, 32(%rdi)
	movl	204(%rcx), %r8d
	movl	%r8d, 204(%rdi)
	movl	200(%rcx), %r8d
	movl	%r8d, 200(%rdi)
	movl	128(%rcx), %r8d
	movl	%r8d, 128(%rdi)
	movq	36(%rcx), %r8
	movq	%r8, 36(%rdi)
	movl	44(%rcx), %r8d
	movl	%r8d, 44(%rdi)
	movq	48(%rcx), %r8
	movq	%r8, 48(%rdi)
	xorl	%r8d, %r8d
	testl	%r11d, %r11d
	je	.Lhrdbf_8268
.Lhrdbf_8267:
	movzbl	64(%rcx,%r8), %r10d
	movb	%r10b, 64(%rdi,%r8)
	addq	$1, %r8
	cmpq	%r11, %r8
	jne	.Lhrdbf_8267
.Lhrdbf_8268:
	movq	144(%rcx), %xmm0
	movq	136(%rcx), %r8
	pshufd	$0xe5, %xmm0, %xmm6
	movq	%r8, 136(%rdi)
	movd	%xmm6, %r8d
	movq	%xmm0, 144(%rdi)
	testl	%r8d, %r8d
	je	.Lhrdbf_8266
	leaq	(%r8,%r8,2), %r8
	leaq	(%rcx,%r8,2), %r11
	movq	%rdi, %r8
.Lhrdbf_8270:
	movzwl	152(%rcx), %r10d
	addq	$6, %rcx
	addq	$6, %r8
	movw	%r10w, 146(%r8)
	movzwl	148(%rcx), %r10d
	movw	%r10w, 148(%r8)
	movzbl	150(%rcx), %r10d
	movb	%r10b, 150(%r8)
	cmpq	%r11, %rcx
	jne	.Lhrdbf_8270
.Lhrdbf_8266:
	leal	1(%rbp), %r11d
	addq	$208, %rdi
	addq	$208, %r13
	cmpl	%r11d, %eax
	je	.Lhrdbf_8423
	movl	%r11d, %ebp
	jmp	.Lhrdbf_8258
.Lhrdbf_8257:
	addl	$1, %edi
	addq	$16, %rsi
	cmpl	%edi, %eax
	jne	.Lhrdbf_8259
	jmp	.Lhrdbf_8402
.Lhrdbf_8422:
	movl	$.Lhrdbf_C311, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8413:
	movl	264(%rsp), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbf_8227
	xorl	%ecx, %ecx
	leaq	80(%rsp), %rdx
.Lhrdbf_8230:
	movl	$32, %esi
	cmpq	%r13, %rcx
	jnb	.Lhrdbf_8229
	movzbl	(%r14,%rcx), %esi
	leal	-97(%rsi), %r9d
	leal	-32(%rsi), %edi
	cmpb	$26, %r9b
	cmovb	%edi, %esi
.Lhrdbf_8229:
	movb	%sil, (%rdx,%rcx)
	addq	$1, %rcx
	cmpq	$10, %rcx
	jne	.Lhrdbf_8230
	movq	%rbx, %rsi
	xorl	%r9d, %r9d
.Lhrdbf_8232:
	xorl	%ecx, %ecx
.Lhrdbf_8233:
	movzbl	(%rdx,%rcx), %edi
	cmpb	%dil, (%rsi,%rcx)
	jne	.Lhrdbf_8424
	addq	$1, %rcx
	cmpq	$10, %rcx
	jne	.Lhrdbf_8233
	cmpl	%r9d, %eax
	je	.Lhrdbf_8227
	movq	24(%rsp), %rdi
	leaq	640(%rsp), %rsi
	leaq	hrdbf_wa_tab+34432(%rdi,%rbp), %r10
	movq	%rsi, %rdi
.Lhrdbf_8240:
	movq	8(%rsp), %rdx
	cmpl	$1, %eax
	cmovne	%r10, %rdx
	movq	(%rdx), %rcx
	movq	56(%rdx), %xmm0
	movq	%rcx, (%rdi)
	movq	8(%rdx), %rcx
	pshufd	$0xe5, %xmm0, %xmm1
	movd	%xmm1, %ebp
	movq	%xmm0, 56(%rdi)
	movq	%rcx, 8(%rdi)
	movq	16(%rdx), %rcx
	movq	%rcx, 16(%rdi)
	movl	24(%rdx), %ecx
	movl	%ecx, 24(%rdi)
	movl	28(%rdx), %ecx
	movl	%ecx, 28(%rdi)
	movzwl	32(%rdx), %ecx
	movw	%cx, 32(%rdi)
	movl	204(%rdx), %ecx
	movl	%ecx, 204(%rdi)
	movl	200(%rdx), %ecx
	movl	%ecx, 200(%rdi)
	movl	128(%rdx), %ecx
	movl	%ecx, 128(%rdi)
	movq	36(%rdx), %rcx
	movq	%rcx, 36(%rdi)
	movl	44(%rdx), %ecx
	movl	%ecx, 44(%rdi)
	movq	48(%rdx), %rcx
	movq	%rcx, 48(%rdi)
	xorl	%ecx, %ecx
	testl	%ebp, %ebp
	je	.Lhrdbf_8239
.Lhrdbf_8238:
	movzbl	64(%rdx,%rcx), %r11d
	movb	%r11b, 64(%rdi,%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rbp
	jne	.Lhrdbf_8238
.Lhrdbf_8239:
	movq	144(%rdx), %xmm0
	movq	136(%rdx), %rcx
	pshufd	$0xe5, %xmm0, %xmm2
	movq	%rcx, 136(%rdi)
	movd	%xmm2, %ecx
	movq	%xmm0, 144(%rdi)
	testl	%ecx, %ecx
	je	.Lhrdbf_8237
	leaq	(%rcx,%rcx,2), %rcx
	leaq	(%rdx,%rcx,2), %rbp
	movq	%rdi, %rcx
.Lhrdbf_8242:
	movzwl	152(%rdx), %r11d
	addq	$6, %rdx
	addq	$6, %rcx
	movw	%r11w, 146(%rcx)
	movzwl	148(%rdx), %r11d
	movw	%r11w, 148(%rcx)
	movzbl	150(%rdx), %r11d
	movb	%r11b, 150(%rcx)
	cmpq	%rbp, %rdx
	jne	.Lhrdbf_8242
.Lhrdbf_8237:
	addl	$1, %r8d
	addq	$208, %rdi
	addq	$208, %r10
	cmpl	%r8d, %eax
	jne	.Lhrdbf_8240
	movl	%r9d, %ecx
	leaq	(%rcx,%rcx,2), %rax
	leaq	(%rcx,%rax,4), %rax
	salq	$4, %rax
	movl	680(%rsp,%rax), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_8227
	movq	224(%rsp), %rdx
	movq	280(%rsp), %xmm0
	movl	$0, 680(%rsp,%rax)
	movq	%rdx, 640(%rsp,%rax)
	movq	232(%rsp), %rdx
	pshufd	$0xe5, %xmm0, %xmm3
	movq	%rdx, 648(%rsp,%rax)
	movq	240(%rsp), %rdx
	movq	%rdx, 656(%rsp,%rax)
	movl	248(%rsp), %edx
	movl	%edx, 664(%rsp,%rax)
	movl	252(%rsp), %edx
	movl	%edx, 668(%rsp,%rax)
	movzwl	256(%rsp), %edx
	movw	%dx, 672(%rsp,%rax)
	movq	424(%rsp), %rdx
	movq	%rdx, 840(%rsp,%rax)
	movl	352(%rsp), %edx
	movl	%edx, 768(%rsp,%rax)
	movl	260(%rsp), %edx
	movl	%edx, 676(%rsp,%rax)
	movl	268(%rsp), %edx
	movl	%edx, 684(%rsp,%rax)
	movq	272(%rsp), %rdx
	movq	%xmm0, 696(%rsp,%rax)
	movq	%rdx, 688(%rsp,%rax)
	movd	%xmm3, %edx
	testl	%edx, %edx
	je	.Lhrdbf_8247
	movl	%edx, %r10d
	addq	%rsi, %rax
	leaq	288(%rsp), %rdx
	xorl	%edi, %edi
.Lhrdbf_8246:
	movzbl	(%rdx,%rdi), %r11d
	movb	%r11b, 64(%rax,%rdi)
	addq	$1, %rdi
	cmpq	%rdi, %r10
	jne	.Lhrdbf_8246
.Lhrdbf_8247:
	leaq	(%rcx,%rcx,2), %rax
	movq	360(%rsp), %rdx
	movq	368(%rsp), %xmm0
	leaq	(%rcx,%rax,4), %rax
	salq	$4, %rax
	pshufd	$0xe5, %xmm0, %xmm4
	movq	%rdx, 776(%rsp,%rax)
	movd	%xmm4, %edx
	movq	%xmm0, 784(%rsp,%rax)
	testl	%edx, %edx
	je	.Lhrdbf_8245
	leaq	224(%rsp), %rcx
	leaq	(%rdx,%rdx,2), %rdx
	addq	%rsi, %rax
	leaq	(%rcx,%rdx,2), %rdx
.Lhrdbf_8249:
	movzwl	152(%rcx), %edi
	addq	$6, %rcx
	addq	$6, %rax
	movw	%di, 146(%rax)
	movzwl	148(%rcx), %edi
	movw	%di, 148(%rax)
	movzbl	150(%rcx), %edi
	movb	%dil, 150(%rax)
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_8249
.Lhrdbf_8245:
	movq	8(%rsp), %rdi
	movq	%rsi, %rcx
	movq	%rbx, %rdx
	movq	%r15, %rsi
	call .Lhrdbf_entry_hrntx_file_cdx_replace
	testl	%eax, %eax
	jne	.Lhrdbf_8227
	imulq	$160912, %r12, %rsi
	movl	hrdbf_wa_tab+119216(%rsi), %ecx
	movq	%rcx, %rdx
	salq	$4, %rdx
	movq	%rdx, %rax
	subq	%rcx, %rax
	salq	$7, %rax
	movl	hrdbf_wa_tab+36100(%rsi,%rax), %edi
	movq	%rdi, %rax
	salq	$4, %rax
	addq	%rdi, %rax
	salq	$6, %rax
	addq	%rsi, %rax
.Lhrdbf_8403:
	addq	%rcx, %rdx
	imulq	$160912, %r12, %r12
	salq	$9, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	movl	$0, 49600(%rax)
	movl	$0, 50144(%rax)
	movl	hrdbf_callback_mode(%rip), %eax
	movl	$1, hrdbf_wa_tab+119236(%r12)
	testl	%eax, %eax
	je	.Lhrdbf_8293
.Lhrdbf_8323:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8424:
	addl	$1, %r9d
	addq	$16, %rsi
	cmpl	%r9d, %eax
	jne	.Lhrdbf_8232
	jmp	.Lhrdbf_8227
.Lhrdbf_8423:
	cmpl	%r11d, (%rsp)
	jnb	.Lhrdbf_8272
	movl	%r9d, %r10d
	movq	%r15, 32(%rsp)
	leaq	(%r10,%r10,2), %rax
	movl	%ebp, 48(%rsp)
	leaq	(%r10,%rax,4), %r8
	movl	%r11d, %eax
	salq	$4, %r10
	leaq	(%rax,%rax,2), %rcx
	salq	$4, %r8
	leaq	(%rax,%rcx,4), %r9
	negq	%rax
	leaq	(%rsi,%r8), %rdi
	salq	$4, %rax
	salq	$4, %r9
	movq	%rax, %r13
	leaq	10(%rbx), %rax
	leaq	(%rsi,%r9), %rcx
	negq	%r9
	subq	%r13, %rax
	movq	%rax, %r14
.Lhrdbf_8279:
	subl	$1, %r11d
	leaq	-10(%r14), %rax
.Lhrdbf_8273:
	leaq	(%rax,%r13), %rbp
	addq	$1, %rax
	movzbl	0(%rbp,%r10), %ebp
	movb	%bpl, -1(%rax)
	cmpq	%r14, %rax
	jne	.Lhrdbf_8273
	movq	(%rdi), %rax
	movq	%rax, (%rcx)
	movq	8(%rdi), %rax
	movq	%rax, 8(%rcx)
	movq	16(%rdi), %rax
	movq	%rax, 16(%rcx)
	movl	24(%rdi), %eax
	movl	%eax, 24(%rcx)
	movl	28(%rdi), %eax
	movl	%eax, 28(%rcx)
	movzwl	32(%rdi), %eax
	movw	%ax, 32(%rcx)
	movl	204(%rdi), %eax
	movl	%eax, 204(%rcx)
	movl	200(%rdi), %eax
	movl	%eax, 200(%rcx)
	movl	128(%rdi), %eax
	movl	%eax, 128(%rcx)
	movq	36(%rdi), %rax
	movq	%rax, 36(%rcx)
	movl	44(%rdi), %eax
	movl	%eax, 44(%rcx)
	movq	56(%rdi), %xmm0
	movq	48(%rdi), %rax
	pshufd	$0xe5, %xmm0, %xmm7
	movd	%xmm7, %ebp
	movq	%xmm0, 56(%rcx)
	movq	%rax, 48(%rcx)
	movq	%rbp, %r15
	leaq	64(%rcx), %rax
	addq	%rax, %rbp
	testl	%r15d, %r15d
	je	.Lhrdbf_8278
.Lhrdbf_8277:
	leaq	(%rax,%r9), %r15
	addq	$1, %rax
	movzbl	(%r15,%r8), %r15d
	movb	%r15b, -1(%rax)
	cmpq	%rbp, %rax
	jne	.Lhrdbf_8277
.Lhrdbf_8278:
	movq	144(%rdi), %xmm0
	movq	136(%rdi), %rax
	pshufd	$0xe5, %xmm0, %xmm1
	movq	%rax, 136(%rcx)
	movd	%xmm1, %eax
	movq	%xmm0, 144(%rcx)
	testl	%eax, %eax
	je	.Lhrdbf_8276
	movq	%rsi, %rbp
	movq	%rdx, 40(%rsp)
	leaq	(%rax,%rax,2), %rax
	subq	%r9, %rbp
	leaq	0(%rbp,%rax,2), %r15
	movq	%rcx, %rax
.Lhrdbf_8280:
	leaq	(%rax,%r9), %rbp
	addq	$6, %rax
	movzwl	152(%rbp,%r8), %edx
	movw	%dx, 146(%rax)
	movzwl	154(%rbp,%r8), %edx
	movw	%dx, 148(%rax)
	movzbl	156(%rbp,%r8), %ebp
	movb	%bpl, 150(%rax)
	cmpq	%r15, %rax
	jne	.Lhrdbf_8280
	movq	40(%rsp), %rdx
.Lhrdbf_8276:
	subq	$208, %rdi
	addq	$16, %r13
	subq	$16, %r10
	subq	$208, %rcx
	addq	$208, %r9
	subq	$208, %r8
	subq	$16, %r14
	cmpl	%r11d, (%rsp)
	jne	.Lhrdbf_8279
	movq	32(%rsp), %r15
	movl	48(%rsp), %ebp
.Lhrdbf_8272:
	movl	(%rsp), %ecx
	xorl	%eax, %eax
	movq	%rcx, %rdi
	salq	$4, %rdi
	addq	%rbx, %rdi
.Lhrdbf_8281:
	movzbl	(%rdx,%rax), %r8d
	movb	%r8b, (%rdi,%rax)
	addq	$1, %rax
	cmpq	$10, %rax
	jne	.Lhrdbf_8281
	leaq	(%rcx,%rcx,2), %rax
	movq	224(%rsp), %rdx
	movzwl	252(%rsp), %edi
	leaq	(%rcx,%rax,4), %rax
	salq	$4, %rax
	movq	%rdx, 640(%rsp,%rax)
	movq	232(%rsp), %rdx
	movq	%rdx, 648(%rsp,%rax)
	movq	240(%rsp), %rdx
	movq	%rdx, 656(%rsp,%rax)
	movl	248(%rsp), %edx
	movl	%edx, 664(%rsp,%rax)
	movl	16(%rsp), %edx
	sall	$16, %edx
	orl	%edi, %edx
	movl	%edx, 668(%rsp,%rax)
	movzwl	256(%rsp), %edx
	movw	%dx, 672(%rsp,%rax)
	movq	424(%rsp), %rdx
	movq	%rdx, 840(%rsp,%rax)
	movl	352(%rsp), %edx
	movl	%edx, 768(%rsp,%rax)
	movq	260(%rsp), %rdx
	movq	%rdx, 676(%rsp,%rax)
	movl	268(%rsp), %edx
	movq	280(%rsp), %xmm0
	movl	%edx, 684(%rsp,%rax)
	movq	272(%rsp), %rdx
	movq	%xmm0, 696(%rsp,%rax)
	pshufd	$0xe5, %xmm0, %xmm2
	movq	%rdx, 688(%rsp,%rax)
	movd	%xmm2, %edx
	testl	%edx, %edx
	je	.Lhrdbf_8286
	movl	%edx, %r8d
	addq	%rsi, %rax
	leaq	288(%rsp), %rdx
	xorl	%edi, %edi
.Lhrdbf_8285:
	movzbl	(%rdx,%rdi), %r9d
	movb	%r9b, 64(%rax,%rdi)
	addq	$1, %rdi
	cmpq	%r8, %rdi
	jne	.Lhrdbf_8285
.Lhrdbf_8286:
	leaq	(%rcx,%rcx,2), %rax
	movq	360(%rsp), %rdx
	movq	368(%rsp), %xmm0
	leaq	(%rcx,%rax,4), %rax
	salq	$4, %rax
	pshufd	$0xe5, %xmm0, %xmm3
	movq	%rdx, 776(%rsp,%rax)
	movd	%xmm3, %edx
	movq	%xmm0, 784(%rsp,%rax)
	testl	%edx, %edx
	je	.Lhrdbf_8284
	leaq	224(%rsp), %rcx
	leaq	(%rdx,%rdx,2), %rdx
	addq	%rsi, %rax
	leaq	(%rcx,%rdx,2), %rdx
.Lhrdbf_8288:
	movzwl	152(%rcx), %edi
	addq	$6, %rcx
	addq	$6, %rax
	movw	%di, 146(%rax)
	movzwl	148(%rcx), %edi
	movw	%di, 148(%rax)
	movzbl	150(%rcx), %edi
	movb	%dil, 150(%rax)
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_8288
.Lhrdbf_8284:
	movl	(%rsp), %r9d
	movq	8(%rsp), %rdi
	movq	%rsi, %rcx
	leal	2(%rbp), %r8d
	movq	%rbx, %rdx
	movq	%r15, %rsi
	call .Lhrdbf_entry_hrntx_file_cdx_replace
	testl	%eax, %eax
	jne	.Lhrdbf_8252
	imulq	$160912, %r12, %rsi
	movl	hrdbf_wa_tab+119216(%rsi), %edx
	movq	%rdx, %rax
	salq	$4, %rax
	movq	%rax, %rcx
	subq	%rdx, %rcx
	salq	$7, %rcx
	leaq	hrdbf_wa_tab(%rsi,%rcx), %rsi
	movl	36096(%rsi), %ecx
	movl	36100(%rsi), %r9d
	leal	-1(%rcx), %r8d
	cmpl	%r8d, %r9d
	jnb	.Lhrdbf_8292
	leal	-2(%rcx), %esi
	movq	24(%rsp), %rdi
	addq	%rdx, %rax
	movq	%rsi, %rcx
	salq	$9, %rax
	salq	$4, %rcx
	leaq	hrdbf_wa_tab+50672(%rdi,%rax), %rdi
	addq	%rsi, %rcx
	movl	%r8d, %esi
	movq	%rsi, %rax
	salq	$6, %rcx
	salq	$4, %rax
	addq	%rcx, %rdi
	addq	%rsi, %rax
	salq	$6, %rax
	subq	%rcx, %rax
	leaq	-1088(%rax), %r10
.Lhrdbf_8291:
	movq	%rdi, %r11
	subq	$1088, %rdi
	subl	$1, %r8d
	leaq	(%r10,%r11), %rcx
	movq	%rdi, %rax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8290:
	movzbl	(%rax), %esi
	addq	$1, %rax
	addq	$1, %rcx
	movb	%sil, -1(%rcx)
	cmpq	%r11, %rax
	jne	.Lhrdbf_8290
	cmpl	%r8d, %r9d
	jne	.Lhrdbf_8291
.Lhrdbf_8292:
	movq	%r9, %rax
	imulq	$160912, %r12, %rcx
	salq	$4, %rax
	addq	%r9, %rax
	salq	$6, %rax
	addq	%rcx, %rax
	movq	%rdx, %rcx
	salq	$4, %rcx
	jmp	.Lhrdbf_8403
.Lhrdbf_8420:
	movl	$.Lhrdbf_C309, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8418:
	movl	$.Lhrdbf_C306, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8417:
	movl	$.Lhrdbf_C305, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8416:
	salq	$9, %rdi
	movq	%rdi, 64(%rsp)
	leaq	-1(%rdi), %rax
.Lhrdbf_8302:
	cmpq	$67106303, %rax
	jbe	.Lhrdbf_8300
	jmp	.Lhrdbf_8299
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8415:
	salq	$9, %rax
	movq	%rax, 64(%rsp)
	subq	$1, %rax
	jmp	.Lhrdbf_8302
.Lhrdbf_8337:
	movl	$.Lhrdbf_C294, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8405:
	movl	$.Lhrdbf_C293, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8421:
	movl	$.Lhrdbf_C310, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8406:
	movl	$.Lhrdbf_C295, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8410:
	movl	$.Lhrdbf_C301, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8212:
	movl	$.Lhrdbf_C291, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8294:
	movl	$.Lhrdbf_C298, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8408:
	movl	$.Lhrdbf_C299, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8409:
	movl	$.Lhrdbf_C300, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_create_cdx_file, .-hrdbf_app_create_cdx_file
	.section	.rodata
	.align 8
.Lhrdbf_C313:
	.byte 104,98,99,58,32,67,68,88,32,102,105,108,101,110,97,109,101,32,115,116,101,109,32,109,117,115,116,32,98,101,32,49,32,116,111,32,49,48,32,105,100,101,110,116,105,102,105,101,114,32,99,104,97,114,97,99,116,101,114,115,10,0
	.align 8
.Lhrdbf_C314:
	.byte 104,98,99,58,32,105,110,100,101,112,101,110,100,101,110,116,32,67,68,88,32,109,117,115,116,32,104,97,118,101,32,97,32,100,105,102,102,101,114,101,110,116,32,115,116,101,109,32,102,114,111,109,32,116,104,101,32,68,66,70,10,0
	.text
	.p2align 4
	.type	hrdbf_app_create_cdx, @function
hrdbf_app_create_cdx:
.Lhrdbf_entry_hrdbf_app_create_cdx:
	pushq	%r15
	movq	%rcx, %r10
	movq	%rdx, %rax
	pushq	%r14
	subq	%rdx, %r10
	pushq	%r13
	leaq	-1(%r10), %rdx
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$4120, %rsp
	movl	hrdbf_wa_cur(%rip), %r13d
	movq	%r13, %r15
	salq	$12, %r15
	cmpq	$9, %rdx
	ja	.Lhrdbf_8459
	movq	%r8, %rbx
	movq	%r9, %rbp
	leaq	hrdbf_app_struct_path(%r15), %r12
	xorl	%edx, %edx
	leaq	(%rdi,%rax), %r14
	movq	%rsp, %r11
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_8426:
	movzbl	(%r14,%rdx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %r8d
	cmpb	$26, %r9b
	cmovb	%r8d, %eax
	movb	%al, (%r11,%rdx)
	addq	$1, %rdx
	cmpq	%rdx, %r10
	jne	.Lhrdbf_8426
	imulq	$160912, %r13, %rax
	cmpb	$0, hrdbf_app_struct_path(%r15)
	movq	hrdbf_wa_tab+123568(%rax), %r14
	jne	.Lhrdbf_8460
.Lhrdbf_8428:
	testq	%r14, %r14
	je	.Lhrdbf_8433
.Lhrdbf_8432:
	imulq	$160912, %r13, %r8
	xorl	%edx, %edx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8437:
	movzbl	hrdbf_wa_tab+119468(%r8,%rax), %r9d
	addq	$1, %rax
	cmpb	$47, %r9b
	cmove	%rax, %rdx
	cmpq	%r14, %rax
	jne	.Lhrdbf_8437
	subq	%rdx, %rax
	cmpq	%r10, %rax
	je	.Lhrdbf_8461
.Lhrdbf_8433:
	xorl	%eax, %eax
	leaq	16(%rsp), %r12
	testq	%rsi, %rsi
	je	.Lhrdbf_8444
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8441:
	movzbl	(%rdi,%rax), %edx
	movb	%dl, (%r12,%rax)
	addq	$1, %rax
	cmpq	%rax, %rsi
	jne	.Lhrdbf_8441
.Lhrdbf_8444:
	cmpq	%rsi, %rcx
	jne	.Lhrdbf_8443
	movl	$2019844910, 16(%rsp,%rsi)
	addq	$4, %rsi
.Lhrdbf_8443:
	movq	%r12, %rdi
	movb	$0, 16(%rsp,%rsi)
	call .Lhrdbf_entry_hrdbf_app_find_bag
	testl	%eax, %eax
	jns	.Lhrdbf_8462
	subq	$8, %rsp
	xorl	%r9d, %r9d
	pushq	$0
	pushq	$0
	pushq	$0
	pushq	$0
	pushq	$0
	pushq	$0
	pushq	$1
.Lhrdbf_8458:
	movq	%rbp, %r8
	movq	%rbx, %rcx
	movq	%r12, %rdi
	movq	%r10, %rdx
	movq	%r11, %rsi
	call .Lhrdbf_entry_hrdbf_app_create_cdx_file
	addq	$64, %rsp
	addq	$4120, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8460:
	cmpq	%r14, %rcx
	jne	.Lhrdbf_8428
	testq	%rcx, %rcx
	je	.Lhrdbf_8429
	xorl	%eax, %eax
	jmp	.Lhrdbf_8431
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8463:
	addq	$1, %rax
	cmpq	%rax, %r14
	je	.Lhrdbf_8429
.Lhrdbf_8431:
	movzbl	(%r12,%rax), %edx
	cmpb	%dl, (%rdi,%rax)
	je	.Lhrdbf_8463
	cmpq	%rax, %r14
	jne	.Lhrdbf_8432
.Lhrdbf_8429:
	imulq	$160912, %r13, %r8
	cmpl	$1, hrdbf_wa_tab+156344(%r8)
	je	.Lhrdbf_8464
	subq	$8, %rsp
	movl	$1, %r9d
	pushq	$0
	pushq	$0
	pushq	$0
	pushq	$0
	pushq	$0
	pushq	$0
	pushq	$1
	jmp	.Lhrdbf_8458
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8461:
	addq	%r8, %rdx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8438:
	movzbl	hrdbf_wa_tab+119468(%rax,%rdx), %r15d
	cmpb	%r15b, (%r11,%rax)
	jne	.Lhrdbf_8465
	addq	$1, %rax
	cmpq	%rax, %r10
	jne	.Lhrdbf_8438
.Lhrdbf_8439:
	movl	$.Lhrdbf_C314, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8465:
	cmpq	%rax, %r10
	jne	.Lhrdbf_8433
	jmp	.Lhrdbf_8439
.Lhrdbf_8464:
	movl	$.Lhrdbf_C299, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8462:
	movl	$.Lhrdbf_C300, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8459:
	movl	$.Lhrdbf_C313, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_create_cdx, .-hrdbf_app_create_cdx
	.section	.rodata
	.align 8
.Lhrdbf_C316:
	.byte 104,98,99,58,32,100,98,67,114,101,97,116,101,73,110,100,101,120,32,114,101,113,117,105,114,101,115,32,97,32,67,68,88,32,102,105,108,101,110,97,109,101,10,0
	.align 8
.Lhrdbf_C317:
	.byte 104,98,99,58,32,100,98,67,114,101,97,116,101,73,110,100,101,120,32,114,101,113,117,105,114,101,115,32,97,110,32,78,84,88,32,102,105,108,101,110,97,109,101,10,0
	.align 8
.Lhrdbf_C318:
	.byte 104,98,99,58,32,100,98,67,114,101,97,116,101,73,110,100,101,120,32,114,101,113,117,105,114,101,115,32,97,32,119,114,105,116,97,98,108,101,32,101,120,99,108,117,115,105,118,101,32,97,114,101,97,10,0
	.align 8
.Lhrdbf_C319:
	.byte 104,98,99,58,32,100,98,67,114,101,97,116,101,73,110,100,101,120,32,101,120,112,101,99,116,115,32,97,110,32,105,110,100,101,120,32,112,97,116,104,32,97,110,100,32,97,32,115,105,110,103,108,101,32,102,105,101,108,100,32,110,97,109,101,10,0
	.align 8
.Lhrdbf_C320:
	.byte 104,98,99,58,32,100,98,67,114,101,97,116,101,73,110,100,101,120,32,112,97,116,104,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.align 8
.Lhrdbf_C321:
	.byte 104,98,99,58,32,110,97,116,105,118,101,32,100,98,67,114,101,97,116,101,73,110,100,101,120,32,114,101,113,117,105,114,101,115,32,97,32,115,105,110,103,108,101,32,102,105,101,108,100,32,110,97,109,101,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_createindex
	.type	hrdbf_app_createindex, @function
hrdbf_app_createindex:
.Lhrdbf_entry_hrdbf_app_createindex:
	movl	hrdbf_callback_mode(%rip), %r9d
	pushq	%rbx
	testl	%r9d, %r9d
	jne	.Lhrdbf_8527
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rdx, %r10
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_8528
	movl	34028(%rdx), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_8469
	movl	156356(%rdx), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_8469
	leaq	-1(%rsi), %rax
	cmpq	$4090, %rax
	ja	.Lhrdbf_8471
	movq	%rcx, %r11
	testq	%rcx, %rcx
	je	.Lhrdbf_8471
	movl	119464(%rdx), %r8d
	cmpl	$1, %r8d
	sbbq	%rax, %rax
	andq	$-13, %rax
	addq	$23, %rax
	cmpq	%rcx, %rax
	jb	.Lhrdbf_8471
	xorl	%ebx, %ebx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8473:
	movzbl	(%rdi,%rax), %edx
	testb	%dl, %dl
	je	.Lhrdbf_8529
	addq	$1, %rax
	cmpb	$47, %dl
	cmove	%rax, %rbx
	cmpq	%rsi, %rax
	jb	.Lhrdbf_8473
	cmpq	%rsi, %rbx
	jnb	.Lhrdbf_8476
	movq	%rsi, %rcx
	movq	%rbx, %rax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8478:
	cmpb	$46, (%rdi,%rax)
	cmove	%rax, %rcx
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.Lhrdbf_8478
	cmpq	%rbx, %rcx
	je	.Lhrdbf_8479
	cmpq	%rax, %rcx
	je	.Lhrdbf_8480
	subq	%rcx, %rax
	cmpq	$4, %rax
	jne	.Lhrdbf_8479
	movzbl	1(%rdi,%rcx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %edx
	cmpb	$26, %r9b
	cmovb	%edx, %eax
	testl	%r8d, %r8d
	jne	.Lhrdbf_8530
	cmpb	$78, %al
	jne	.Lhrdbf_8504
	movzbl	2(%rdi,%rcx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %edx
	cmpb	$26, %r9b
	cmovb	%edx, %eax
	cmpb	$84, %al
	jne	.Lhrdbf_8504
.Lhrdbf_8486:
	movzbl	3(%rdi,%rcx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %edx
	cmpb	$26, %r9b
	cmovb	%edx, %eax
	cmpb	$88, %al
	jne	.Lhrdbf_8479
.Lhrdbf_8480:
	xorl	%eax, %eax
	testl	%r8d, %r8d
	jne	.Lhrdbf_8531
	.p2align 4
	.p2align 3
.Lhrdbf_8488:
	movzbl	(%r10,%rax), %ecx
	movl	%ecx, %edx
	andl	$-33, %edx
	subl	$65, %edx
	cmpb	$25, %dl
	jbe	.Lhrdbf_8490
	cmpb	$95, %cl
	je	.Lhrdbf_8490
	subl	$48, %ecx
	cmpb	$9, %cl
	ja	.Lhrdbf_8508
	testq	%rax, %rax
	je	.Lhrdbf_8508
.Lhrdbf_8490:
	addq	$1, %rax
	cmpq	%r11, %rax
	jb	.Lhrdbf_8488
	subq	$8, %rsp
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	xorl	%r9d, %r9d
	pushq	$0
	xorl	%r8d, %r8d
	movq	%r11, %rsi
	movq	%r10, %rdi
	pushq	$0
	pushq	$0
	call .Lhrdbf_entry_hrdbf_app_indexon_internal.isra.0
	addq	$32, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8530:
	cmpb	$67, %al
	jne	.Lhrdbf_8505
	movzbl	2(%rdi,%rcx), %eax
	leal	-97(%rax), %r9d
	leal	-32(%rax), %edx
	cmpb	$26, %r9b
	cmovb	%edx, %eax
	cmpb	$68, %al
	je	.Lhrdbf_8486
.Lhrdbf_8505:
	movl	$.Lhrdbf_C316, %edi
	jmp	.Lhrdbf_8526
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8531:
	movq	%rbx, %rdx
	movq	%r11, %r9
	movq	%r10, %r8
	popq	%rbx
	jmp .Lhrdbf_entry_hrdbf_app_create_cdx
.Lhrdbf_8476:
	je	.Lhrdbf_8479
	movq	%rsi, %rcx
	jmp	.Lhrdbf_8480
.Lhrdbf_8508:
	movl	$.Lhrdbf_C321, %edi
.Lhrdbf_8526:
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8529:
	movl	$.Lhrdbf_C320, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8471:
	movl	$.Lhrdbf_C319, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8479:
	movl	$.Lhrdbf_C316, %edi
	testl	%r8d, %r8d
	jne	.Lhrdbf_8526
.Lhrdbf_8504:
	movl	$.Lhrdbf_C317, %edi
	jmp	.Lhrdbf_8526
.Lhrdbf_8469:
	movl	$.Lhrdbf_C318, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8527:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_8528:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_createindex, .-hrdbf_app_createindex
	.section	.rodata
	.align 8
.Lhrdbf_C322:
	.byte 104,98,99,58,32,73,78,68,69,88,32,79,78,32,84,65,71,32,114,101,113,117,105,114,101,115,32,97,32,68,66,70,67,68,88,32,119,111,114,107,97,114,101,97,10,0
	.align 8
.Lhrdbf_C323:
	.byte 104,98,99,58,32,73,78,68,69,88,32,79,78,32,84,65,71,32,114,101,113,117,105,114,101,115,32,97,32,119,114,105,116,97,98,108,101,32,101,120,99,108,117,115,105,118,101,32,68,66,70,67,68,88,32,119,111,114,107,97,114,101,97,10,0
	.text
	.p2align 4
	.type	hrdbf_app_indextag_internal.isra.0, @function
hrdbf_app_indextag_internal.isra.0:
.Lhrdbf_entry_hrdbf_app_indextag_internal.isra.0:
	movl	hrdbf_wa_cur(%rip), %eax
	pushq	%rbx
	movq	%rax, %rbx
	imulq	$160912, %rax, %rax
	salq	$12, %rbx
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_8538
	movq	%rsi, %r10
	movq	%rdx, %rsi
	movq	%rcx, %rdx
	leaq	hrdbf_wa_tab(%rax), %rcx
	movl	119464(%rcx), %eax
	testl	%eax, %eax
	je	.Lhrdbf_8539
	movl	34028(%rcx), %r11d
	testl	%r11d, %r11d
	je	.Lhrdbf_8535
	movl	156356(%rcx), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_8535
	cmpb	$0, hrdbf_app_struct_path(%rbx)
	je	.Lhrdbf_8535
	subq	$8, %rsp
	leaq	hrdbf_app_struct_path(%rbx), %r11
	movq	%rdi, %rcx
	movl	48(%rsp), %eax
	movq	%r11, %rdi
	pushq	%rax
	movl	48(%rsp), %eax
	pushq	%rax
	pushq	48(%rsp)
	pushq	48(%rsp)
	pushq	%r9
	movl	$1, %r9d
	pushq	%r8
	movq	%r10, %r8
	pushq	$0
	call .Lhrdbf_entry_hrdbf_app_create_cdx_file
	addq	$64, %rsp
	popq	%rbx
	ret
.Lhrdbf_8535:
	movl	$.Lhrdbf_C323, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8539:
	movl	$.Lhrdbf_C322, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8538:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_indextag_internal.isra.0, .-hrdbf_app_indextag_internal.isra.0
	.section	.rodata
.Lhrdbf_C324:
	.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,67,68,88,32,116,97,103,32,111,112,116,105,111,110,115,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_indextag_opts
	.type	hrdbf_app_indextag_opts, @function
hrdbf_app_indextag_opts:
.Lhrdbf_entry_hrdbf_app_indextag_opts:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_8548
	testq	%r9, %r9
	je	.Lhrdbf_8542
	movq	%r8, %rax
	movzbl	(%r8), %r8d
	leal	-48(%r8), %r10d
	cmpb	$3, %r10b
	ja	.Lhrdbf_8542
	addq	$1, %rax
	subq	$1, %r9
	pushq	$0
	pushq	$0
	pushq	%r9
	movl	%r8d, %r9d
	andl	$1, %r8d
	pushq	%rax
	andl	$2, %r9d
	call .Lhrdbf_entry_hrdbf_app_indextag_internal.isra.0
	movl	$1, %eax
	addq	$40, %rsp
	ret
.Lhrdbf_8542:
	movl	$.Lhrdbf_C324, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8548:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_indextag_opts, .-hrdbf_app_indextag_opts
	.p2align 4
	.globl	hrdbf_app_indextag_ex
	.type	hrdbf_app_indextag_ex, @function
hrdbf_app_indextag_ex:
.Lhrdbf_entry_hrdbf_app_indextag_ex:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_8552
	pushq	$0
	testq	%r8, %r8
	movl	$0, %r9d
	pushq	$0
	setne	%r8b
	pushq	$0
	movzbl	%r8b, %r8d
	pushq	$0
	call .Lhrdbf_entry_hrdbf_app_indextag_internal.isra.0
	movl	$1, %eax
	addq	$40, %rsp
	ret
.Lhrdbf_8552:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_indextag_ex, .-hrdbf_app_indextag_ex
	.p2align 4
	.globl	hrdbf_app_indextag
	.type	hrdbf_app_indextag, @function
hrdbf_app_indextag:
.Lhrdbf_entry_hrdbf_app_indextag:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_8556
	pushq	$0
	xorl	%r9d, %r9d
	xorl	%r8d, %r8d
	pushq	$0
	pushq	$0
	pushq	$0
	call .Lhrdbf_entry_hrdbf_app_indextag_internal.isra.0
	movl	$1, %eax
	addq	$40, %rsp
	ret
.Lhrdbf_8556:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_indextag, .-hrdbf_app_indextag
	.section	.rodata
	.align 8
.Lhrdbf_C325:
	.byte 104,98,99,58,32,67,68,88,32,100,105,114,101,99,116,32,99,104,97,114,97,99,116,101,114,32,107,101,121,32,102,105,101,108,100,32,119,105,100,116,104,32,109,117,115,116,32,98,101,32,60,61,50,52,48,10,0
	.align 8
.Lhrdbf_C326:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,114,101,97,100,45,111,110,108,121,32,111,112,101,110,32,114,101,106,101,99,116,101,100,32,40,115,117,98,115,101,116,44,32,102,111,114,109,97,116,44,32,68,66,70,32,109,105,115,109,97,116,99,104,44,32,115,105,122,101,32,111,114,32,73,47,79,41,10,0
	.align 8
.Lhrdbf_C329:
	.byte 104,98,99,58,32,68,66,70,32,105,110,100,101,120,32,111,110,32,97,32,115,104,97,114,101,100,61,46,84,46,32,111,112,101,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,32,40,105,110,100,101,120,32,108,111,99,107,32,112,114,111,116,111,99,111,108,41,10,0
	.align 8
.Lhrdbf_C330:
	.byte 104,98,99,58,32,99,117,115,116,111,109,32,116,97,103,115,32,114,101,113,117,105,114,101,32,115,116,114,117,99,116,117,114,97,108,32,67,68,88,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_order_add
	.type	hrdbf_app_order_add, @function
hrdbf_app_order_add:
.Lhrdbf_entry_hrdbf_app_order_add:
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$4104, %rsp
	movl	hrdbf_callback_mode(%rip), %ebx
	testl	%ebx, %ebx
	jne	.Lhrdbf_8639
	movl	hrdbf_wa_cur(%rip), %r12d
	imulq	$160912, %r12, %rax
	cmpl	$4, hrdbf_wa_tab+34020(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_8640
	cmpb	$0, 40(%rdx)
	je	.Lhrdbf_8641
	leaq	-1(%rsi), %rax
	movq	%rsi, %rbx
	cmpq	$4090, %rax
	ja	.Lhrdbf_8642
	xorl	%edx, %edx
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8561:
	movzbl	(%rdi,%rax), %ecx
	testb	%cl, %cl
	je	.Lhrdbf_8643
	movb	%cl, (%rsp,%rax)
	addq	$1, %rax
	cmpb	$47, %cl
	cmove	%rax, %rdx
	cmpq	%rbx, %rax
	jne	.Lhrdbf_8561
	cmpq	%rbx, %rdx
	jnb	.Lhrdbf_8564
	movq	%rbx, %rcx
	xorl	%esi, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8566:
	cmpb	$46, (%rdi,%rdx)
	jne	.Lhrdbf_8565
	movq	%rdx, %rcx
	movl	$1, %esi
.Lhrdbf_8565:
	addq	$1, %rdx
	cmpq	%rdx, %rbx
	jne	.Lhrdbf_8566
	imulq	$160912, %r12, %rax
	movl	hrdbf_wa_tab+119464(%rax), %r8d
	leaq	hrdbf_wa_tab(%rax), %rdx
	testl	%r8d, %r8d
	jne	.Lhrdbf_8644
	movl	156356(%rdx), %ebp
	testl	%ebp, %ebp
	jne	.Lhrdbf_8570
	testl	%esi, %esi
	je	.Lhrdbf_8572
.Lhrdbf_8592:
	movq	%rsp, %rdi
	movb	$0, (%rsp,%rbx)
	call .Lhrdbf_entry_hrdbf_app_find_bag
	testl	%eax, %eax
	jns	.Lhrdbf_8645
.Lhrdbf_8594:
	call .Lhrdbf_entry_hrdbf_app_new_order
	imulq	$160912, %r12, %r13
	movq	%rsp, %rsi
	leaq	hrdbf_wa_tab(%r13), %rbp
	movl	119216(%rbp), %edx
	movl	119464(%rbp), %ecx
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	movq	%rbp, %rdx
	salq	$7, %rax
	leaq	hrdbf_wa_tab+34224(%r13,%rax), %rdi
	call .Lhrdbf_entry_hrntx_file_open
	testl	%eax, %eax
	jne	.Lhrdbf_8646
	movl	119216(%rbp), %ecx
	movq	%rcx, %rdx
	salq	$4, %rdx
	subq	%rcx, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%r13,%rdx), %rdi
	movl	36140(%rdi), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbf_8597
	movl	36096(%rdi), %esi
	cmpl	$1, %esi
	je	.Lhrdbf_8598
	addq	%rbp, %rdx
	testl	%esi, %esi
	jne	.Lhrdbf_8601
	jmp	.Lhrdbf_8597
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8647:
	addl	$1, %eax
	addq	$208, %rdx
	cmpl	%eax, %esi
	je	.Lhrdbf_8597
.Lhrdbf_8601:
	movl	34472(%rdx), %edi
	testl	%edi, %edi
	je	.Lhrdbf_8647
.Lhrdbf_8600:
	movl	$.Lhrdbf_C330, %edi
.Lhrdbf_8638:
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8644:
	cmpq	%rcx, 123568(%rdx)
	je	.Lhrdbf_8648
	movl	156356(%rdx), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_8570
.Lhrdbf_8635:
	testl	%esi, %esi
	jne	.Lhrdbf_8592
.Lhrdbf_8571:
	movl	$25390, %r13d
	leaq	2(%rbx), %rdx
	movl	$100, %ecx
	movw	%r13w, (%rsp,%rbx)
.Lhrdbf_8593:
	leaq	3(%rbx), %rax
	movq	%rsp, %rdi
	addq	$4, %rbx
	movb	%cl, (%rsp,%rdx)
	movb	$120, (%rsp,%rax)
	movb	$0, (%rsp,%rbx)
	call .Lhrdbf_entry_hrdbf_app_find_bag
	testl	%eax, %eax
	js	.Lhrdbf_8594
.Lhrdbf_8645:
	imulq	$160912, %r12, %r12
	movl	%eax, hrdbf_wa_tab+119216(%r12)
	movl	$1, hrdbf_wa_tab+119236(%r12)
	call .Lhrdbf_entry_hrdbf_app_raw_top
	call .Lhrdbf_entry_hrdbf_app_sync_relation
	jmp	.Lhrdbf_8587
.Lhrdbf_8598:
	movl	34264(%rdi), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbf_8600
	.p2align 4
	.p2align 3
.Lhrdbf_8597:
	salq	$12, %rcx
	xorl	%eax, %eax
	addq	%r13, %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8602:
	movzbl	(%rsp,%rax), %edx
	movb	%dl, hrdbf_wa_tab+123576(%rcx,%rax)
	movq	%rax, %rdx
	addq	$1, %rax
	cmpq	%rdx, %rbx
	jne	.Lhrdbf_8602
.Lhrdbf_8637:
	imulq	$160912, %r12, %r12
	movl	$1, hrdbf_wa_tab+119236(%r12)
	call .Lhrdbf_entry_hrdbf_app_raw_top
	call .Lhrdbf_entry_hrdbf_app_sync_relation
.Lhrdbf_8587:
	addq	$4104, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
.Lhrdbf_8568:
	movl	156356(%rdx), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_8570
.Lhrdbf_8572:
	movl	$28206, %r11d
	leaq	2(%rbx), %rdx
	movl	$116, %ecx
	movw	%r11w, (%rsp,%rbx)
	jmp	.Lhrdbf_8593
.Lhrdbf_8648:
	testq	%rcx, %rcx
	je	.Lhrdbf_8575
.Lhrdbf_8569:
	imulq	$160912, %r12, %r11
	movl	$1, %r8d
	xorl	%edx, %edx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_8577:
	movzbl	(%rdi,%rdx), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %r9d
	cmpb	$26, %r10b
	cmovb	%r9d, %eax
	cmpb	%al, hrdbf_wa_tab+119468(%r11,%rdx)
	sete	%al
	addq	$1, %rdx
	movzbl	%al, %eax
	andl	%eax, %r8d
	cmpq	%rdx, %rcx
	jne	.Lhrdbf_8577
	testl	%r8d, %r8d
	jne	.Lhrdbf_8575
	imulq	$160912, %r12, %rax
	movl	hrdbf_wa_tab+156356(%rax), %eax
	testl	%eax, %eax
	je	.Lhrdbf_8635
	jmp	.Lhrdbf_8570
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8564:
	imulq	$160912, %r12, %rax
	movl	hrdbf_wa_tab+119464(%rax), %r11d
	leaq	hrdbf_wa_tab(%rax), %rdx
	testl	%r11d, %r11d
	je	.Lhrdbf_8568
	cmpq	123568(%rdx), %rbx
	je	.Lhrdbf_8606
	movl	156356(%rdx), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_8571
.Lhrdbf_8570:
	movl	$.Lhrdbf_C329, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8575:
	imulq	$160912, %r12, %rcx
	leaq	hrdbf_wa_tab(%rcx), %rax
	movl	156344(%rax), %edx
	cmpl	$1, %edx
	je	.Lhrdbf_8649
	cmpl	$2, %edx
	je	.Lhrdbf_8650
	cmpl	$3, %edx
	je	.Lhrdbf_8651
	cmpl	$4, %edx
	je	.Lhrdbf_8652
	movl	156356(%rax), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_8635
	jmp	.Lhrdbf_8570
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8606:
	movq	%rbx, %rcx
	xorl	%esi, %esi
	jmp	.Lhrdbf_8569
.Lhrdbf_8649:
	movl	$0, 119216(%rax)
	movl	36140(%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbf_8637
	cmpl	$1, 36096(%rax)
	jbe	.Lhrdbf_8637
	movq	34432(%rax), %rdx
	movq	%rdx, 34224(%rax)
	movq	34440(%rax), %rdx
	movq	%rdx, 34232(%rax)
	movq	34448(%rax), %rdx
	movq	%rdx, 34240(%rax)
	movl	34456(%rax), %edx
	movl	%edx, 34248(%rax)
	movl	hrdbf_wa_tab+34460(%rcx), %edx
	movl	%edx, hrdbf_wa_tab+34252(%rcx)
	movzwl	34464(%rax), %edx
	movw	%dx, 34256(%rax)
	movq	34632(%rax), %rdx
	movq	%rdx, 34424(%rax)
	movl	34560(%rax), %edx
	movl	%edx, 34352(%rax)
	movq	hrdbf_wa_tab+34468(%rcx), %rdx
	movq	%rdx, hrdbf_wa_tab+34260(%rcx)
	movl	34476(%rax), %edx
	movl	%edx, 34268(%rax)
	movq	34480(%rax), %rdx
	movq	hrdbf_wa_tab+34488(%rcx), %xmm0
	movq	%rdx, 34272(%rax)
	movq	%xmm0, hrdbf_wa_tab+34280(%rcx)
	pshufd	$0xe5, %xmm0, %xmm1
	movd	%xmm1, %eax
	movq	%rax, %rdx
	addq	%rcx, %rax
	testl	%edx, %edx
	je	.Lhrdbf_8585
.Lhrdbf_8584:
	movzbl	hrdbf_wa_tab+34496(%rcx), %edx
	addq	$1, %rcx
	movb	%dl, hrdbf_wa_tab+34287(%rcx)
	cmpq	%rcx, %rax
	jne	.Lhrdbf_8584
.Lhrdbf_8585:
	imulq	$160912, %r12, %rcx
	movq	hrdbf_wa_tab+34576(%rcx), %xmm0
	leaq	hrdbf_wa_tab(%rcx), %rax
	movq	34568(%rax), %rdx
	pshufd	$0xe5, %xmm0, %xmm2
	movq	%rdx, 34360(%rax)
	movd	%xmm2, %edx
	movq	%xmm0, hrdbf_wa_tab+34368(%rcx)
	testl	%edx, %edx
	je	.Lhrdbf_8583
	leaq	(%rdx,%rdx,2), %rdx
	leaq	(%rax,%rdx,2), %rdx
.Lhrdbf_8586:
	movzwl	34584(%rax), %ecx
	addq	$6, %rax
	movw	%cx, 34370(%rax)
	movzwl	34580(%rax), %ecx
	movw	%cx, 34372(%rax)
	movzbl	34582(%rax), %ecx
	movb	%cl, 34374(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbf_8586
.Lhrdbf_8583:
	imulq	$160912, %r12, %rax
	movl	$0, hrdbf_wa_tab+36100(%rax)
	jmp	.Lhrdbf_8637
.Lhrdbf_8643:
	movl	$.Lhrdbf_C284, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8650:
	movl	$.Lhrdbf_C138, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8646:
	cmpl	$0, 119464(%rbp)
	je	.Lhrdbf_8607
	movl	$.Lhrdbf_C325, %edi
	cmpl	$3, %eax
	je	.Lhrdbf_8638
.Lhrdbf_8607:
	movl	$.Lhrdbf_C326, %edi
	jmp	.Lhrdbf_8638
.Lhrdbf_8652:
	movl	$.Lhrdbf_C140, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8651:
	movl	$.Lhrdbf_C139, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8640:
	movl	$.Lhrdbf_C285, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8639:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_8642:
	movl	$.Lhrdbf_C283, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8641:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_order_add, .-hrdbf_app_order_add
	.section	.rodata
	.align 8
.Lhrdbf_C331:
	.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,114,101,113,117,105,114,101,115,32,97,110,32,111,112,101,110,32,98,97,103,10,0
	.align 8
.Lhrdbf_C332:
	.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,114,101,113,117,105,114,101,115,32,97,32,99,108,101,97,110,32,78,84,88,32,98,97,103,10,0
	.align 8
.Lhrdbf_C333:
	.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,105,110,118,97,108,105,100,32,107,101,121,10,0
	.align 8
.Lhrdbf_C334:
	.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,112,97,116,104,32,116,111,111,32,108,111,110,103,10,0
	.section	.rodata
.Lhrdbf_C335:
	.string	".hr-new"
	.section	.rodata
	.align 8
.Lhrdbf_C336:
	.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,98,97,99,107,117,112,32,111,114,32,115,116,97,103,105,110,103,32,101,120,105,115,116,115,10,0
	.align 8
.Lhrdbf_C337:
	.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C338:
	.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,115,116,97,103,105,110,103,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C339:
	.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,99,108,101,97,110,117,112,32,102,97,105,108,101,100,59,32,98,97,99,107,117,112,32,114,101,116,97,105,110,101,100,10,0
	.align 8
.Lhrdbf_C340:
	.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,111,108,100,32,115,110,97,112,115,104,111,116,32,99,108,111,115,101,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C341:
	.byte 104,98,99,58,32,78,84,88,32,114,101,112,108,97,99,101,109,101,110,116,32,102,97,105,108,101,100,59,32,111,114,105,103,105,110,97,108,32,114,101,116,97,105,110,101,100,10,0
	.text
	.p2align 4
	.type	hrdbf_app_replace_ntx, @function
hrdbf_app_replace_ntx:
.Lhrdbf_entry_hrdbf_app_replace_ntx:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movq	%rdi, %rbp
	pushq	%rbx
	subq	$8488, %rsp
	movq	%rsi, 16(%rsp)
	leaq	80(%rsp), %r14
	movl	%ecx, 44(%rsp)
	movq	%rdx, 24(%rsp)
	movq	%r8, 48(%rsp)
	movq	%r9, 56(%rsp)
	call .Lhrdbf_entry_hrdbf_app_find_bag
	movl	hrdbf_wa_cur(%rip), %ebx
	movl	$26, %ecx
	movq	%r14, %rdi
	movl	%eax, 40(%rsp)
	movl	%eax, %esi
	xorl	%eax, %eax
	rep stosq
	movq	%rbx, 64(%rsp)
	imulq	$160912, %rbx, %rbx
	movq	%rbx, 8(%rsp)
	addq	$hrdbf_wa_tab, %rbx
	movq	24(%rbx), %rax
	movq	%rbx, 32(%rsp)
	movq	%rax, 72(%rsp)
	testl	%esi, %esi
	js	.Lhrdbf_8731
	movslq	40(%rsp), %r15
	movq	8(%rsp), %rbx
	movq	%r15, %rax
	salq	$4, %rax
	subq	%r15, %rax
	salq	$7, %rax
	addq	%rbx, %rax
	cmpq	$0, hrdbf_wa_tab+36136(%rax)
	jne	.Lhrdbf_8655
	cmpq	$0, hrdbf_wa_tab+36104(%rax)
	je	.Lhrdbf_8655
	movq	24(%rsp), %rcx
	movq	16(%rsp), %rdx
	movq	%r14, %rdi
	movq	32(%rsp), %rsi
	call .Lhrdbf_entry_hrdbf_local_nxshape
	testl	%eax, %eax
	je	.Lhrdbf_8657
	movzbl	0(%rbp), %edx
	xorl	%eax, %eax
	leaq	288(%rsp), %rbx
	testb	%dl, %dl
	jne	.Lhrdbf_8658
	jmp	.Lhrdbf_8659
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8732:
	cmpq	$4095, %rax
	je	.Lhrdbf_8661
.Lhrdbf_8658:
	movb	%dl, 4384(%rsp,%rax)
	movq	%rax, %rcx
	addq	$1, %rax
	movb	%dl, -1(%rax,%rbx)
	movzbl	0(%rbp,%rax), %edx
	testb	%dl, %dl
	jne	.Lhrdbf_8732
	addq	$10, %rcx
	cmpq	$4096, %rcx
	ja	.Lhrdbf_8661
.Lhrdbf_8659:
	xorl	%edx, %edx
	movl	$46, %ecx
	leaq	(%rbx,%rax), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8662:
	movb	%cl, (%rsi,%rdx)
	movzbl	.Lhrdbf_C335+1(%rdx), %ecx
	addq	$1, %rdx
	testb	%cl, %cl
	jne	.Lhrdbf_8662
	leaq	8480(%rax), %rdi
	leaq	(%rsp,%rdi), %rcx
	leaq	4384(%rsp), %rdi
	movb	$0, -8192(%rdx,%rcx)
	leaq	(%rdi,%rax), %rsi
	xorl	%edx, %edx
	movl	$46, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8663:
	movb	%cl, (%rsi,%rdx)
	movzbl	.Lhrdbf_C204+1(%rdx), %ecx
	addq	$1, %rdx
	testb	%cl, %cl
	jne	.Lhrdbf_8663
	leaq	8480(%rdx), %rdi
	xorl	%r10d, %r10d
	movl	$257, %r9d
	leaq	(%rsp,%rdi), %rdx
	movq	$-100, %rdi
	movb	$0, -4096(%rax,%rdx)
	movl	$524288, %edx
	.p2align 4
	.p2align 3
.Lhrdbf_8664:
	movq	%r9, %rax
	leaq	4384(%rsp), %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_8664
	movq	%rax, %r8
	cmpq	$-2, %rax
	je	.Lhrdbf_8699
	cmpq	$-20, %rax
	je	.Lhrdbf_8699
.Lhrdbf_8730:
	testq	%r8, %r8
	js	.Lhrdbf_8669
	xorl	%edx, %edx
	movl	$3, %eax
	movq	%r8, %rdi
	movq	%rdx, %rsi
	syscall
.Lhrdbf_8669:
	movl	$.Lhrdbf_C336, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8699:
	xorl	%r10d, %r10d
	movl	$257, %r9d
	movl	$524288, %edx
	movq	$-100, %rdi
	.p2align 4
	.p2align 3
.Lhrdbf_8667:
	movq	%r9, %rax
	movq	%rbx, %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_8667
	movq	%rax, %r8
	cmpq	$-2, %rax
	je	.Lhrdbf_8670
	cmpq	$-20, %rax
	jne	.Lhrdbf_8730
.Lhrdbf_8670:
	movl	$9, %r12d
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$1920, %esi
	movl	$34, %r10d
	movq	$-1, %r8
	movl	$3, %edx
	movq	%r12, %rax
	syscall
	movq	%rax, %r12
	movq	%rax, %r13
	cmpq	$-4095, %rax
	jnb	.Lhrdbf_8672
	testq	%rax, %rax
	je	.Lhrdbf_8672
	leaq	1920(%rax), %rdx
	pxor	%xmm0, %xmm0
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_8674:
	movups	%xmm0, (%rax)
	addq	$32, %rax
	movups	%xmm0, -16(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbf_8674
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %edx
	movq	%r14, %rcx
	movq	%rbx, %rsi
	pushq	$1
	movq	%r12, %rdi
	pushq	72(%rsp)
	imulq	$160912, %rdx, %rdx
	pushq	72(%rsp)
	pushq	$0
	movl	84(%rsp), %eax
	addq	$hrdbf_wa_tab, %rdx
	pushq	%rax
	movq	72(%rsp), %r9
	movq	64(%rsp), %r8
	call .Lhrdbf_entry_hrntx_file_create
	addq	$48, %rsp
	testl	%eax, %eax
	jne	.Lhrdbf_8733
	cmpq	$0, 1880(%r12)
	je	.Lhrdbf_8682
	xorl	%r10d, %r10d
	movl	$257, %r9d
	movl	$524290, %edx
	movq	$-100, %rdi
	.p2align 4
	.p2align 3
.Lhrdbf_8679:
	movq	%r9, %rax
	movq	%rbx, %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_8679
	testq	%rax, %rax
	js	.Lhrdbf_8684
	movl	$74, %r10d
	xorl	%edx, %edx
	movq	%rax, %rdi
	.p2align 4
	.p2align 3
.Lhrdbf_8681:
	movq	%r10, %rax
	movq	%rdx, %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_8681
	movq	%rax, %r9
	movl	$3, %eax
	syscall
	orq	%r9, %rax
	js	.Lhrdbf_8684
.Lhrdbf_8682:
	movq	%r15, %r14
	movq	8(%rsp), %rax
	salq	$4, %r14
	subq	%r15, %r14
	salq	$7, %r14
	leaq	hrdbf_wa_tab+34224(%rax,%r14), %rax
	cmpq	$0, 1880(%rax)
	movq	%rax, 16(%rsp)
	je	.Lhrdbf_8677
	xorl	%r10d, %r10d
	movl	$257, %r9d
	movl	$524290, %edx
	movq	%rbp, %rsi
	movq	$-100, %rdi
	.p2align 4
	.p2align 3
.Lhrdbf_8685:
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_8685
	movq	%rsi, %rbp
	movl	$74, %r10d
	xorl	%edx, %edx
	testq	%rax, %rax
	js	.Lhrdbf_8684
	movq	%rax, %rdi
	.p2align 4
	.p2align 3
.Lhrdbf_8686:
	movq	%r10, %rax
	movq	%rdx, %rsi
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_8686
	movq	%rax, %r9
	movl	$3, %eax
	syscall
	orq	%r9, %rax
	js	.Lhrdbf_8684
.Lhrdbf_8677:
	movl	$86, %eax
	movq	%rbp, %rdi
	leaq	4384(%rsp), %rsi
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_8684
	movl	$82, %eax
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	xorl	%edx, %edx
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_8688
	movl	$87, %eax
	leaq	4384(%rsp), %rdi
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_8734
.Lhrdbf_8684:
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrntx_file_close
	movl	$11, %eax
	movq	%r12, %rdi
	xorl	%edx, %edx
	movl	$1920, %esi
	syscall
	movl	$87, %eax
	movq	%rbx, %rdi
	movq	%rdx, %rsi
	syscall
	movl	$.Lhrdbf_C341, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8672:
	movl	$.Lhrdbf_C337, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8688:
	movq	16(%rsp), %rdi
	call .Lhrdbf_entry_hrntx_file_close
	testl	%eax, %eax
	jne	.Lhrdbf_8735
	movq	%r15, %rdx
	movq	1880(%r12), %rcx
	imulq	$160912, 64(%rsp), %rax
	salq	$4, %rdx
	subq	%r15, %rdx
	salq	$7, %rdx
	addq	%rax, %rdx
	leaq	hrdbf_wa_tab(%rdx), %rax
	movq	%rcx, 36104(%rax)
	movq	1896(%r12), %rcx
	movq	%rcx, 36120(%rax)
	movq	1888(%r12), %rcx
	movq	%rcx, 36112(%rax)
	movq	1904(%r12), %rcx
	movq	%rcx, 36128(%rax)
	movq	$0, hrdbf_wa_tab+36136(%rdx)
	movq	(%r12), %rdx
	movq	%rdx, 34224(%rax)
	movq	8(%r12), %rdx
	movq	%rdx, 34232(%rax)
	movq	16(%r12), %rdx
	movq	%rdx, 34240(%rax)
	movl	24(%r12), %edx
	movl	%edx, 34248(%rax)
	movzwl	28(%r12), %edx
	movw	%dx, 34252(%rax)
	movzwl	30(%r12), %edx
	movw	%dx, 34254(%rax)
	movzwl	32(%r12), %edx
	movw	%dx, 34256(%rax)
	movl	204(%r12), %edx
	movl	%edx, 34428(%rax)
	movl	200(%r12), %edx
	movl	%edx, 34424(%rax)
	movl	128(%r12), %edx
	movl	%edx, 34352(%rax)
	movl	36(%r12), %edx
	movl	%edx, 34260(%rax)
	movl	40(%r12), %edx
	movl	%edx, 34264(%rax)
	movl	44(%r12), %edx
	movl	%edx, 34268(%rax)
	movq	48(%r12), %rdx
	movq	%rdx, 34272(%rax)
	movl	56(%r12), %edx
	movl	%edx, 34280(%rax)
	movq	8(%rsp), %rdx
	movl	60(%r12), %esi
	addq	%r14, %rdx
	movl	%esi, 34284(%rax)
	xorl	%eax, %eax
	testl	%esi, %esi
	je	.Lhrdbf_8695
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8694:
	movzbl	64(%r12,%rax), %ecx
	movb	%cl, hrdbf_wa_tab+34288(%rdx,%rax)
	addq	$1, %rax
	cmpq	%rsi, %rax
	jne	.Lhrdbf_8694
.Lhrdbf_8695:
	movq	%r15, %rax
	movq	136(%r12), %rdx
	imulq	$160912, 64(%rsp), %rcx
	salq	$4, %rax
	subq	%r15, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rax,%rcx), %rax
	movq	%rdx, 34360(%rax)
	movl	144(%r12), %edx
	movl	%edx, 34368(%rax)
	movl	148(%r12), %edx
	movl	%edx, 34372(%rax)
	testl	%edx, %edx
	je	.Lhrdbf_8693
	movq	32(%rsp), %rax
	leaq	(%rdx,%rdx,2), %rdx
	leaq	(%r12,%rdx,2), %rcx
	addq	%r14, %rax
	.p2align 4
	.p2align 3
.Lhrdbf_8697:
	movzwl	152(%r13), %edx
	addq	$6, %r13
	addq	$6, %rax
	movw	%dx, 34370(%rax)
	movzbl	148(%r13), %edx
	movb	%dl, 34372(%rax)
	movzbl	149(%r13), %edx
	movb	%dl, 34373(%rax)
	movzbl	150(%r13), %edx
	movb	%dl, 34374(%rax)
	cmpq	%rcx, %r13
	jne	.Lhrdbf_8697
.Lhrdbf_8693:
	movl	$11, %eax
	movl	$1920, %esi
	movq	%r12, %rdi
	xorl	%edx, %edx
	syscall
	movl	hrdbf_wa_cur(%rip), %ecx
	movq	%r15, %rdx
	movl	40(%rsp), %eax
	salq	$4, %rdx
	imulq	$160912, %rcx, %rsi
	addq	%r15, %rdx
	salq	$9, %rdx
	movl	%eax, hrdbf_wa_tab+119216(%rsi)
	leaq	(%rdx,%rsi), %rax
	leaq	8704(%rsi,%rdx), %rdx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8696:
	movl	$0, hrdbf_wa_tab+49600(%rax)
	addq	$1088, %rax
	movl	$0, hrdbf_wa_tab+49056(%rax)
	cmpq	%rdx, %rax
	jne	.Lhrdbf_8696
	imulq	$160912, %rcx, %rcx
	movq	72(%rsp), %rdi
	movl	$1, hrdbf_wa_tab+119236(%rcx)
	call .Lhrdbf_entry_hrdbf_app_goto
	addq	$8488, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
.Lhrdbf_8734:
	movl	$.Lhrdbf_C339, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8733:
	movl	$11, %eax
	movl	$1920, %esi
	movq	%r12, %rdi
	xorl	%edx, %edx
	syscall
	movl	$.Lhrdbf_C338, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8661:
	movl	$.Lhrdbf_C334, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8657:
	movl	$.Lhrdbf_C333, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8655:
	movl	$.Lhrdbf_C332, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8731:
	movl	$.Lhrdbf_C331, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8735:
	movl	$.Lhrdbf_C340, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_replace_ntx, .-hrdbf_app_replace_ntx
	.section	.rodata
	.align 8
.Lhrdbf_C342:
	.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,114,101,113,117,105,114,101,115,32,97,32,119,114,105,116,97,98,108,101,32,101,120,99,108,117,115,105,118,101,32,97,114,101,97,10,0
	.align 8
.Lhrdbf_C343:
	.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,105,110,118,97,108,105,100,32,98,97,103,44,32,116,97,103,32,111,114,32,107,101,121,32,108,101,110,103,116,104,10,0
	.align 8
.Lhrdbf_C344:
	.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,107,101,121,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.align 8
.Lhrdbf_C345:
	.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,98,97,103,32,99,111,110,116,97,105,110,115,32,78,85,76,10,0
	.align 8
.Lhrdbf_C346:
	.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,98,97,103,32,101,120,116,101,110,115,105,111,110,32,100,111,101,115,32,110,111,116,32,109,97,116,99,104,32,82,68,68,10,0
	.align 8
.Lhrdbf_C347:
	.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,67,85,83,84,79,77,32,114,101,113,117,105,114,101,115,32,67,68,88,10,0
	.align 8
.Lhrdbf_C348:
	.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,78,84,88,32,114,101,113,117,105,114,101,115,32,97,32,98,97,103,32,102,105,108,101,110,97,109,101,10,0
	.align 8
.Lhrdbf_C349:
	.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,78,84,88,32,116,97,103,32,109,117,115,116,32,109,97,116,99,104,32,98,97,103,32,115,116,101,109,32,111,114,32,98,101,32,101,109,112,116,121,10,0
	.align 8
.Lhrdbf_C350:
	.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,67,68,88,32,114,101,113,117,105,114,101,115,32,97,32,116,97,103,32,110,97,109,101,10,0
	.align 8
.Lhrdbf_C351:
	.byte 104,98,99,58,32,79,114,100,67,114,101,97,116,101,32,105,110,100,101,112,101,110,100,101,110,116,32,67,68,88,32,109,117,115,116,32,100,105,102,102,101,114,32,102,114,111,109,32,68,66,70,32,115,116,101,109,10,0
	.text
	.p2align 4
	.type	hrdbf_app_ordcreate_internal, @function
hrdbf_app_ordcreate_internal:
.Lhrdbf_entry_hrdbf_app_ordcreate_internal:
	pushq	%r15
	movq	%r9, %r11
	movq	%rdi, %rax
	movq	%rsi, %rdi
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%rdx, %r12
	pushq	%rbp
	pushq	%rbx
	subq	$4152, %rsp
	movl	hrdbf_wa_cur(%rip), %r13d
	movl	hrdbf_callback_mode(%rip), %r14d
	imulq	$160912, %r13, %r9
	leaq	hrdbf_wa_tab(%r9), %rdx
	movq	119256(%rdx), %rsi
	movl	119248(%rdx), %r15d
	movq	%rsi, 8(%rsp)
	movl	119244(%rdx), %esi
	movl	%esi, 20(%rsp)
	testl	%r14d, %r14d
	jne	.Lhrdbf_8836
	cmpb	$0, 40(%rdx)
	je	.Lhrdbf_8837
	movq	$0, hrdbf_wa_tab+119244(%r9)
	movl	34028(%rdx), %ebp
	movq	$0, 119256(%rdx)
	testl	%ebp, %ebp
	je	.Lhrdbf_8739
	movl	156356(%rdx), %ebx
	testl	%ebx, %ebx
	jne	.Lhrdbf_8739
	leaq	-1(%r11), %rdx
	cmpq	$199, %rdx
	ja	.Lhrdbf_8741
	cmpq	$4091, %rdi
	ja	.Lhrdbf_8741
	movq	%rcx, %rbp
	cmpq	$10, %rcx
	ja	.Lhrdbf_8741
	movq	%r8, %rbx
	xorl	%edx, %edx
	leaq	hrdbf_wa_tab+119264(%r9), %r8
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_8742:
	cmpb	$0, (%rbx,%rdx)
	je	.Lhrdbf_8838
	addq	$1, %rdx
	cmpq	%r11, %rdx
	jb	.Lhrdbf_8742
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	.Lhrdbf_8792
	xorl	%esi, %esi
	jmp	.Lhrdbf_8747
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8794:
	movq	%rcx, %rsi
.Lhrdbf_8747:
	movzbl	(%rax,%rsi), %r10d
	testb	%r10b, %r10b
	je	.Lhrdbf_8839
	leaq	1(%rsi), %rcx
	cmpb	$47, %r10b
	movb	%r10b, 48(%rsp,%rsi)
	cmove	%rcx, %rdx
	cmpq	%rcx, %rdi
	jne	.Lhrdbf_8794
	cmpq	%rdi, %rdx
	jnb	.Lhrdbf_8748
	movq	%rdx, %r10
	jmp	.Lhrdbf_8750
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8796:
	movq	%r14, %r10
.Lhrdbf_8750:
	cmpb	$46, (%rax,%r10)
	leaq	1(%r10), %r14
	cmove	%r10, %rdi
	cmpq	%r10, %rsi
	jne	.Lhrdbf_8796
	cmpq	%rdx, %rdi
	je	.Lhrdbf_8751
	cmpq	%rcx, %rdi
	je	.Lhrdbf_8752
	movq	%rcx, %rsi
	subq	%rdi, %rsi
	cmpq	$4, %rsi
	jne	.Lhrdbf_8751
	movzbl	1(%rax,%rdi), %esi
	leal	-97(%rsi), %r14d
	leal	-32(%rsi), %r10d
	cmpb	$26, %r14b
	cmovb	%r10d, %esi
	imulq	$160912, %r13, %r10
	movzbl	%sil, %esi
	movl	hrdbf_wa_tab+119464(%r10), %r10d
	cmpl	$1, %r10d
	sbbl	%r14d, %r14d
	andl	$11, %r14d
	addl	$67, %r14d
	cmpl	%r14d, %esi
	jne	.Lhrdbf_8751
	movzbl	2(%rax,%rdi), %esi
	leal	-97(%rsi), %r14d
	movb	%r14b, 24(%rsp)
	leal	-32(%rsi), %r14d
	cmpb	$26, 24(%rsp)
	cmovb	%r14d, %esi
	cmpl	$1, %r10d
	sbbl	%r10d, %r10d
	andl	$16, %r10d
	movzbl	%sil, %esi
	addl	$68, %r10d
	cmpl	%r10d, %esi
	jne	.Lhrdbf_8751
	movzbl	3(%rax,%rdi), %eax
	leal	-97(%rax), %r10d
	leal	-32(%rax), %esi
	cmpb	$26, %r10b
	cmovb	%esi, %eax
	cmpb	$88, %al
	jne	.Lhrdbf_8751
.Lhrdbf_8744:
	movb	$0, 48(%rsp,%rcx)
	testq	%rbp, %rbp
	je	.Lhrdbf_8759
.Lhrdbf_8843:
	movq	%rcx, 24(%rsp)
	xorl	%r10d, %r10d
	leaq	32(%rsp), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8761:
	movzbl	(%r12,%r10), %eax
	leal	-97(%rax), %r14d
	leal	-32(%rax), %ecx
	cmpb	$26, %r14b
	cmovb	%ecx, %eax
	movb	%al, (%rsi,%r10)
	addq	$1, %r10
	cmpq	%rbp, %r10
	jne	.Lhrdbf_8761
	imulq	$160912, %r13, %rax
	movq	24(%rsp), %rcx
	movl	hrdbf_wa_tab+119464(%rax), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_8768
	testl	%r15d, %r15d
	jne	.Lhrdbf_8769
	testq	%rcx, %rcx
	je	.Lhrdbf_8765
	subq	%rdx, %rdi
	cmpq	%rbp, %rdi
	jne	.Lhrdbf_8772
	leaq	48(%rsp), %rdi
	xorl	%r9d, %r9d
	addq	%rdi, %rdx
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_8770:
	movzbl	(%rdx,%r9), %eax
	leal	-97(%rax), %r12d
	leal	-32(%rax), %r10d
	cmpb	$26, %r12b
	cmovb	%r10d, %eax
	cmpb	%al, (%rsi,%r9)
	jne	.Lhrdbf_8772
	addq	$1, %r9
	cmpq	%r9, %rbp
	jne	.Lhrdbf_8770
.Lhrdbf_8773:
	movl	4208(%rsp), %edx
	testl	%edx, %edx
	je	.Lhrdbf_8840
	movq	8(%rsp), %r9
	movl	20(%rsp), %ecx
	movq	%r11, %rdx
	movq	%rbx, %rsi
	call .Lhrdbf_entry_hrdbf_app_replace_ntx
.Lhrdbf_8736:
	addq	$4152, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8768:
	testq	%rcx, %rcx
	je	.Lhrdbf_8775
	movq	%r13, %r14
	salq	$12, %r14
	cmpb	$0, hrdbf_app_struct_path(%r14)
	leaq	hrdbf_app_struct_path(%r14), %r12
	je	.Lhrdbf_8776
	movzbl	48(%rsp), %ecx
	xorl	%eax, %eax
	testb	%cl, %cl
	jne	.Lhrdbf_8777
	jmp	.Lhrdbf_8776
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8841:
	cmpb	%cl, %r10b
	jne	.Lhrdbf_8776
	addq	$1, %rax
	movzbl	48(%rsp,%rax), %ecx
	testb	%cl, %cl
	je	.Lhrdbf_8778
.Lhrdbf_8777:
	movzbl	(%r12,%rax), %r10d
	testb	%r10b, %r10b
	jne	.Lhrdbf_8841
	.p2align 4
	.p2align 3
.Lhrdbf_8776:
	imulq	$160912, %r13, %r13
	xorl	%ecx, %ecx
	xorl	%eax, %eax
	movq	hrdbf_wa_tab+123568(%r13), %r10
	testq	%r10, %r10
	je	.Lhrdbf_8842
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8781:
	movzbl	hrdbf_wa_tab+119468(%r9,%rax), %r12d
	addq	$1, %rax
	cmpb	$47, %r12b
	cmove	%rax, %rcx
	cmpq	%rax, %r10
	jne	.Lhrdbf_8781
	subq	%rdx, %rdi
	subq	%rcx, %r10
	movq	%rdi, %r13
	cmpq	%rdi, %r10
	jne	.Lhrdbf_8835
	testq	%rdi, %rdi
	je	.Lhrdbf_8785
	leaq	48(%rsp), %rdi
	addq	%rcx, %r9
	xorl	%r10d, %r10d
	addq	%rdi, %rdx
	jmp	.Lhrdbf_8786
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8789:
	addq	$1, %r10
	cmpq	%r10, %r13
	je	.Lhrdbf_8785
.Lhrdbf_8786:
	movzbl	(%rdx,%r10), %eax
	leal	-97(%rax), %r12d
	leal	-32(%rax), %ecx
	cmpb	$26, %r12b
	cmovb	%ecx, %eax
	movzbl	hrdbf_wa_tab+119468(%r9,%r10), %ecx
	leal	-97(%rcx), %r14d
	leal	-32(%rcx), %r12d
	cmpb	$26, %r14b
	cmovb	%r12d, %ecx
	cmpb	%al, %cl
	je	.Lhrdbf_8789
	cmpq	%r10, %r13
	jne	.Lhrdbf_8784
	jmp	.Lhrdbf_8785
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8748:
	cmpq	%rcx, %rdx
	je	.Lhrdbf_8751
.Lhrdbf_8752:
	imulq	$160912, %r13, %r10
	movb	$46, 48(%rsp,%rcx)
	leaq	2(%rsi), %rdi
	leaq	3(%rsi), %rax
	movl	hrdbf_wa_tab+119464(%r10), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_8799
	movl	$99, %r14d
	movl	$100, %r10d
.Lhrdbf_8758:
	movb	%r14b, 48(%rsp,%rdi)
	movq	%rcx, %rdi
	leaq	5(%rsi), %rcx
	movb	%r10b, 48(%rsp,%rax)
	movb	$120, 52(%rsp,%rsi)
	movb	$0, 48(%rsp,%rcx)
	testq	%rbp, %rbp
	jne	.Lhrdbf_8843
.Lhrdbf_8759:
	imulq	$160912, %r13, %r13
	movl	hrdbf_wa_tab+119464(%r13), %esi
	testl	%esi, %esi
	je	.Lhrdbf_8844
	movl	$.Lhrdbf_C350, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8840:
	subq	$8, %rsp
	movq	%rdi, %rdx
	xorl	%r9d, %r9d
	movq	%r11, %rsi
	pushq	$1
	movq	%rbx, %rdi
	pushq	24(%rsp)
	pushq	%r8
	movl	52(%rsp), %r8d
	call .Lhrdbf_entry_hrdbf_app_indexon_internal.isra.0
	addq	$32, %rsp
	jmp	.Lhrdbf_8736
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8799:
	movl	$110, %r14d
	movl	$116, %r10d
	jmp	.Lhrdbf_8758
.Lhrdbf_8835:
	leaq	48(%rsp), %rdi
.Lhrdbf_8784:
	subq	$8, %rsp
	xorl	%r9d, %r9d
	movq	%rbx, %rcx
	movq	%rbp, %rdx
	movl	4216(%rsp), %eax
	pushq	%rax
	pushq	%r15
	pushq	32(%rsp)
	pushq	%r8
	movq	%r11, %r8
	pushq	$0
	movl	68(%rsp), %eax
	pushq	%rax
	pushq	$1
	call .Lhrdbf_entry_hrdbf_app_create_cdx_file
	addq	$64, %rsp
	jmp	.Lhrdbf_8736
.Lhrdbf_8778:
	cmpb	$0, hrdbf_app_struct_path(%rax,%r14)
	jne	.Lhrdbf_8776
.Lhrdbf_8775:
	movl	4208(%rsp), %eax
	movq	%rsi, %rdx
	xorl	%r9d, %r9d
	movq	%rbp, %rcx
	movq	%r11, %rsi
	movq	%rbx, %rdi
	pushq	%rax
	pushq	%r15
	pushq	24(%rsp)
	pushq	%r8
	movl	52(%rsp), %r8d
	call .Lhrdbf_entry_hrdbf_app_indextag_internal.isra.0
	addq	$32, %rsp
	jmp	.Lhrdbf_8736
.Lhrdbf_8844:
	testl	%r15d, %r15d
	jne	.Lhrdbf_8769
	testq	%rcx, %rcx
	je	.Lhrdbf_8765
	leaq	48(%rsp), %rdi
	jmp	.Lhrdbf_8773
.Lhrdbf_8792:
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_8744
.Lhrdbf_8842:
	cmpq	%rdi, %rdx
	jne	.Lhrdbf_8835
.Lhrdbf_8785:
	movl	$.Lhrdbf_C351, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8838:
	movl	$.Lhrdbf_C344, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8839:
	movl	$.Lhrdbf_C345, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8772:
	movl	$.Lhrdbf_C349, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8765:
	movl	$.Lhrdbf_C348, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8739:
	movl	$.Lhrdbf_C342, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8837:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8836:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_8751:
	movl	$.Lhrdbf_C346, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8741:
	movl	$.Lhrdbf_C343, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8769:
	movl	$.Lhrdbf_C347, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_ordcreate_internal, .-hrdbf_app_ordcreate_internal
	.p2align 4
	.globl	hrdbf_app_ordcreate
	.type	hrdbf_app_ordcreate, @function
hrdbf_app_ordcreate:
.Lhrdbf_entry_hrdbf_app_ordcreate:
	subq	$16, %rsp
	pushq	$0
	call .Lhrdbf_entry_hrdbf_app_ordcreate_internal
	addq	$24, %rsp
	ret
	.size	hrdbf_app_ordcreate, .-hrdbf_app_ordcreate
	.p2align 4
	.globl	hrdbf_app_ordcreate_replace
	.type	hrdbf_app_ordcreate_replace, @function
hrdbf_app_ordcreate_replace:
.Lhrdbf_entry_hrdbf_app_ordcreate_replace:
	subq	$16, %rsp
	pushq	$1
	call .Lhrdbf_entry_hrdbf_app_ordcreate_internal
	addq	$24, %rsp
	ret
	.size	hrdbf_app_ordcreate_replace, .-hrdbf_app_ordcreate_replace
	.p2align 4
	.globl	hrdbf_app_relation
	.type	hrdbf_app_relation, @function
hrdbf_app_relation:
.Lhrdbf_entry_hrdbf_app_relation:
	subq	$8, %rsp
	xorl	%r8d, %r8d
	call .Lhrdbf_entry_hrdbf_app_relation_set.isra.0
	movl	$1, %eax
	addq	$8, %rsp
	ret
	.size	hrdbf_app_relation, .-hrdbf_app_relation
	.p2align 4
	.globl	hrdbf_app_relation_add
	.type	hrdbf_app_relation_add, @function
hrdbf_app_relation_add:
.Lhrdbf_entry_hrdbf_app_relation_add:
	subq	$8, %rsp
	movl	$1, %r8d
	call .Lhrdbf_entry_hrdbf_app_relation_set.isra.0
	movl	$1, %eax
	addq	$8, %rsp
	ret
	.size	hrdbf_app_relation_add, .-hrdbf_app_relation_add
	.p2align 4
	.globl	hrdbf_app_ordselect
	.type	hrdbf_app_ordselect, @function
hrdbf_app_ordselect:
.Lhrdbf_entry_hrdbf_app_ordselect:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_8887
	movl	hrdbf_wa_cur(%rip), %r9d
	imulq	$160912, %r9, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %r8
	je	.Lhrdbf_8888
	movq	%rdi, %rdx
	testq	%rdi, %rdi
	jle	.Lhrdbf_8863
	movl	119216(%r8), %edi
	movq	%rdi, %rcx
	salq	$4, %rcx
	subq	%rdi, %rcx
	salq	$7, %rcx
	cmpq	$0, hrdbf_wa_tab+34224(%rax,%rcx)
	je	.Lhrdbf_8889
.Lhrdbf_8858:
	imulq	$160912, %r9, %r11
	addq	$hrdbf_wa_tab, %r11
	movl	119220(%r11), %r10d
	movq	%r11, %rcx
	testl	%r10d, %r10d
	jne	.Lhrdbf_8875
	jmp	.Lhrdbf_8863
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8891:
	movl	36096(%rcx), %r8d
	movq	%r8, %rax
	cmpq	%rdx, %r8
	jnb	.Lhrdbf_8890
.Lhrdbf_8865:
	addl	$1, %esi
	subq	%rax, %rdx
	addq	$1920, %rcx
	cmpl	%r10d, %esi
	je	.Lhrdbf_8863
.Lhrdbf_8875:
	movl	36140(%rcx), %edi
	testl	%edi, %edi
	jne	.Lhrdbf_8891
	movl	$1, %r8d
	movl	$1, %eax
	cmpq	%rdx, %r8
	jb	.Lhrdbf_8865
.Lhrdbf_8890:
	imulq	$160912, %r9, %rcx
	movl	%esi, hrdbf_wa_tab+119216(%rcx)
	testl	%edi, %edi
	je	.Lhrdbf_8866
	movl	%esi, %r8d
	movq	%r8, %rax
	salq	$4, %rax
	subq	%r8, %rax
	salq	$7, %rax
	leaq	(%rax,%rcx), %r13
	cmpl	$1, hrdbf_wa_tab+36096(%r13)
	leaq	hrdbf_wa_tab(%r13), %rdi
	jbe	.Lhrdbf_8866
	leal	-1(%rdx), %ebp
	leaq	1(%rbp), %r12
	movq	%rbp, %rbx
	leaq	(%r12,%r12,2), %r14
	leaq	(%r12,%r14,4), %r12
	salq	$4, %r12
	addq	%rcx, %r12
	leaq	hrdbf_wa_tab(%rax,%r12), %r12
	movq	34224(%r12), %r14
	movq	34232(%r12), %r12
	movq	%r12, 34232(%rdi)
	leaq	0(%rbp,%rbp,2), %r12
	leaq	0(%rbp,%r12,4), %r12
	movq	%r14, 34224(%rdi)
	salq	$4, %r12
	leaq	(%r12,%rcx), %r14
	leaq	hrdbf_wa_tab(%rax,%r14), %r14
	movq	34448(%r14), %r15
	movq	%r15, 34240(%rdi)
	movl	34456(%r14), %r15d
	movl	%r15d, 34248(%rdi)
	leaq	(%r12,%rax), %r15
	addq	%r11, %rax
	addq	%r15, %rcx
	movd	hrdbf_wa_tab+34460(%rcx), %xmm0
	movd	%xmm0, hrdbf_wa_tab+34252(%r13)
	movzwl	34464(%r14), %r15d
	movw	%r15w, 34256(%rdi)
	movq	34632(%r14), %r15
	movq	%r15, 34424(%rdi)
	movl	34560(%r14), %r15d
	movl	%r15d, 34352(%rdi)
	movq	hrdbf_wa_tab+34468(%rcx), %xmm0
	movq	%xmm0, hrdbf_wa_tab+34260(%r13)
	movl	34476(%r14), %r15d
	movq	34480(%r14), %r14
	movl	%r15d, 34268(%rdi)
	movq	hrdbf_wa_tab+34488(%rcx), %xmm0
	movq	%r14, 34272(%rdi)
	movq	%xmm0, hrdbf_wa_tab+34280(%r13)
	pshufd	$0xe5, %xmm0, %xmm1
	movd	%xmm1, %edi
	movq	%rdi, %rcx
	addq	%rax, %rdi
	testl	%ecx, %ecx
	je	.Lhrdbf_8873
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8872:
	movzbl	34496(%rax,%r12), %ecx
	addq	$1, %rax
	movb	%cl, 34287(%rax)
	cmpq	%rdi, %rax
	jne	.Lhrdbf_8872
.Lhrdbf_8873:
	imulq	$160912, %r9, %rdi
	leaq	0(%rbp,%rbp,2), %rcx
	movq	%r8, %rax
	leaq	0(%rbp,%rcx,4), %rcx
	salq	$4, %rax
	salq	$4, %rcx
	subq	%r8, %rax
	salq	$7, %rax
	leaq	(%rcx,%rdi), %rbp
	movq	hrdbf_wa_tab+34568(%rax,%rbp), %rbp
	leaq	(%rax,%rdi), %r12
	movq	%rbp, hrdbf_wa_tab+34360(%r12)
	leaq	(%rcx,%rax), %rbp
	movq	hrdbf_wa_tab+34576(%rdi,%rbp), %xmm0
	movq	%xmm0, hrdbf_wa_tab+34368(%r12)
	pshufd	$0xe5, %xmm0, %xmm2
	movd	%xmm2, %edi
	testl	%edi, %edi
	je	.Lhrdbf_8871
	addq	%r11, %rax
	leaq	(%rdi,%rdi,2), %rdi
	leaq	(%rax,%rdi,2), %r11
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_8874:
	movzwl	34584(%rax,%rcx), %edi
	addq	$6, %rax
	movw	%di, 34370(%rax)
	movzwl	34580(%rax,%rcx), %edi
	movw	%di, 34372(%rax)
	movzbl	34582(%rax,%rcx), %edi
	movb	%dil, 34374(%rax)
	cmpq	%r11, %rax
	jne	.Lhrdbf_8874
.Lhrdbf_8871:
	movq	%r8, %rax
	imulq	$160912, %r9, %rcx
	salq	$4, %rax
	subq	%r8, %rax
	salq	$7, %rax
	movl	%ebx, hrdbf_wa_tab+36100(%rax,%rcx)
.Lhrdbf_8866:
	cmpl	%r10d, %esi
	je	.Lhrdbf_8863
	testq	%rdx, %rdx
	je	.Lhrdbf_8863
	imulq	$160912, %r9, %r9
	addq	$hrdbf_wa_tab, %r9
	movl	$1, 119236(%r9)
	movq	24(%r9), %rdi
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp .Lhrdbf_entry_hrdbf_app_cursor_replant
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8863:
	imulq	$160912, %r9, %r9
	movl	$0, hrdbf_wa_tab+119236(%r9)
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8889:
	movl	156344(%r8), %eax
	cmpl	$2, %eax
	je	.Lhrdbf_8892
	cmpl	$3, %eax
	je	.Lhrdbf_8893
	cmpl	$4, %eax
	jne	.Lhrdbf_8858
	movl	$.Lhrdbf_C140, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8887:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_8888:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8892:
	movl	$.Lhrdbf_C138, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8893:
	movl	$.Lhrdbf_C139, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_ordselect, .-hrdbf_app_ordselect
	.p2align 4
	.globl	hrdbf_app_orddestroy
	.type	hrdbf_app_orddestroy, @function
hrdbf_app_orddestroy:
.Lhrdbf_entry_hrdbf_app_orddestroy:
	xorl	%r8d, %r8d
	jmp .Lhrdbf_entry_hrdbf_app_orddestroy_internal
	.size	hrdbf_app_orddestroy, .-hrdbf_app_orddestroy
	.p2align 4
	.globl	hrdbf_app_orddestroy_last
	.type	hrdbf_app_orddestroy_last, @function
hrdbf_app_orddestroy_last:
.Lhrdbf_entry_hrdbf_app_orddestroy_last:
	movl	$1, %r8d
	jmp .Lhrdbf_entry_hrdbf_app_orddestroy_internal
	.size	hrdbf_app_orddestroy_last, .-hrdbf_app_orddestroy_last
	.p2align 4
	.globl	hrdbf_app_orddescend_set
	.type	hrdbf_app_orddescend_set, @function
hrdbf_app_orddescend_set:
.Lhrdbf_entry_hrdbf_app_orddescend_set:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$24, %rsp
	movl	hrdbf_callback_mode(%rip), %edx
	movl	hrdbf_wa_cur(%rip), %ebx
	testl	%edx, %edx
	jne	.Lhrdbf_8920
	imulq	$160912, %rbx, %rax
	xorl	%ecx, %ecx
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rsi
	je	.Lhrdbf_8896
	movl	hrdbf_wa_tab+119236(%rax), %ebp
	testl	%ebp, %ebp
	je	.Lhrdbf_8896
	movl	hrdbf_wa_tab+119216(%rax), %ebp
	movq	%rbp, %r8
	salq	$4, %r8
	subq	%rbp, %r8
	salq	$7, %r8
	leaq	hrdbf_wa_tab(%rax,%r8), %rax
	movq	34224(%rax), %r12
	testq	%r12, %r12
	je	.Lhrdbf_8896
	movl	156356(%rsi), %r11d
	testl	%r11d, %r11d
	jne	.Lhrdbf_8899
	movl	36140(%rax), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_8900
	movl	36100(%rax), %edx
.Lhrdbf_8900:
	movq	%rdx, %rax
	imulq	$160912, %rbx, %r13
	movq	%rbp, %rsi
	salq	$4, %rax
	salq	$4, %rsi
	addq	%rdx, %rax
	leaq	(%rsi,%rbp), %rdx
	salq	$6, %rax
	salq	$9, %rdx
	addq	%r13, %rax
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	movl	49600(%rax), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_8921
.Lhrdbf_8899:
	movq	%rbp, %rax
	imulq	$160912, %rbx, %rbx
	xorl	%ecx, %ecx
	salq	$4, %rax
	subq	%rbp, %rax
	salq	$7, %rax
	movl	hrdbf_wa_tab+34428(%rax,%rbx), %esi
	testl	%esi, %esi
	setne	%cl
.Lhrdbf_8896:
	addq	$24, %rsp
	movq	%rcx, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8921:
	movl	50144(%rax), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_8899
	testq	%rdi, %rdi
	setne	%cl
	subq	%rbp, %rsi
	salq	$7, %rsi
	leaq	(%rsi,%r13), %r15
	movq	%rsi, %r14
	movl	hrdbf_wa_tab+34428(%r15), %edx
	leaq	hrdbf_wa_tab(%r15), %rax
	movq	%rax, 8(%rsp)
	testl	%edx, %edx
	setne	%dl
	cmpb	%cl, %dl
	je	.Lhrdbf_8902
	leaq	hrdbf_wa_tab+34224(%r13,%rsi), %rdi
	movl	%r8d, %esi
	call .Lhrdbf_entry_hrntx_reverse_view
	movq	8(%rsp), %rax
	cmpl	$1, 36096(%rax)
	ja	.Lhrdbf_8903
.Lhrdbf_8906:
	imulq	$160912, %rbx, %rbx
	movq	hrdbf_wa_tab+24(%rbx), %rdi
	call .Lhrdbf_entry_hrdbf_app_cursor_replant
	movq	%rbp, %rax
	salq	$4, %rax
	subq	%rbp, %rax
	salq	$7, %rax
	movl	hrdbf_wa_tab+34428(%rbx,%rax), %eax
	testl	%eax, %eax
	setne	%cl
.Lhrdbf_8902:
	movzbl	%cl, %ecx
	jmp	.Lhrdbf_8896
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8903:
	movl	36100(%rax), %edi
	movq	34240(%rax), %rsi
	movl	hrdbf_wa_tab+34252(%r15), %r8d
	leaq	1(%rdi), %rdx
	leaq	(%rdx,%rdx,2), %rcx
	leaq	(%rdx,%rcx,4), %rdx
	movq	34232(%rax), %rcx
	salq	$4, %rdx
	addq	%r13, %rdx
	leaq	hrdbf_wa_tab(%r14,%rdx), %rdx
	movq	%rcx, 34232(%rdx)
	movq	%r12, 34224(%rdx)
	leaq	(%rdi,%rdi,2), %rdx
	leaq	(%rdi,%rdx,4), %rcx
	salq	$4, %rcx
	leaq	(%rcx,%r13), %rdx
	leaq	hrdbf_wa_tab(%r14,%rdx), %rdx
	movq	%rsi, 34448(%rdx)
	movl	34248(%rax), %esi
	movl	%esi, 34456(%rdx)
	leaq	(%rcx,%r14), %rsi
	addq	%r13, %rsi
	movl	%r8d, hrdbf_wa_tab+34460(%rsi)
	movzwl	34256(%rax), %r8d
	movw	%r8w, 34464(%rdx)
	movq	34424(%rax), %r8
	movq	%r8, hrdbf_wa_tab+34632(%r15,%rcx)
	movl	34352(%rax), %r8d
	movl	%r8d, 34560(%rdx)
	movq	hrdbf_wa_tab+34260(%r15), %r8
	movq	%r8, hrdbf_wa_tab+34468(%rsi)
	movl	34268(%rax), %r8d
	movq	34272(%rax), %rax
	movl	%r8d, 34476(%rdx)
	movq	hrdbf_wa_tab+34280(%r15), %xmm0
	movq	%rax, 34480(%rdx)
	leaq	hrdbf_wa_tab(%r13,%r14), %rax
	movq	%xmm0, hrdbf_wa_tab+34488(%rsi)
	pshufd	$0xe5, %xmm0, %xmm1
	movd	%xmm1, %edx
	movl	%edx, %esi
	addq	%rax, %rsi
	testl	%edx, %edx
	je	.Lhrdbf_8908
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8907:
	movzbl	34288(%rax), %edx
	addq	$1, %rax
	movb	%dl, 34495(%rax,%rcx)
	cmpq	%rsi, %rax
	jne	.Lhrdbf_8907
.Lhrdbf_8908:
	imulq	$160912, %rbx, %rsi
	leaq	(%rdi,%rdi,2), %rax
	leaq	(%rdi,%rax,4), %rdx
	movq	%rbp, %rax
	salq	$4, %rax
	salq	$4, %rdx
	subq	%rbp, %rax
	leaq	(%rdx,%rsi), %rdi
	salq	$7, %rax
	leaq	(%rax,%rsi), %rcx
	movq	hrdbf_wa_tab+34368(%rcx), %xmm0
	movq	hrdbf_wa_tab+34360(%rcx), %r8
	pshufd	$0xe5, %xmm0, %xmm2
	movq	%r8, hrdbf_wa_tab+34568(%rdi,%rax)
	movd	%xmm2, %ecx
	addq	%rdx, %rax
	movq	%xmm0, hrdbf_wa_tab+34576(%rsi,%rax)
	testl	%ecx, %ecx
	je	.Lhrdbf_8906
	leaq	hrdbf_wa_tab(%r13,%r14), %rax
	leaq	(%rcx,%rcx,2), %rcx
	leaq	(%rax,%rcx,2), %rsi
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_8909:
	movzwl	34376(%rax), %ecx
	addq	$6, %rax
	movw	%cx, 34578(%rax,%rdx)
	movzwl	34372(%rax), %ecx
	movw	%cx, 34580(%rax,%rdx)
	movzbl	34374(%rax), %ecx
	movb	%cl, 34582(%rax,%rdx)
	cmpq	%rsi, %rax
	jne	.Lhrdbf_8909
	jmp	.Lhrdbf_8906
.Lhrdbf_8920:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_orddescend_set, .-hrdbf_app_orddescend_set
	.section	.rodata
	.align 8
.Lhrdbf_C352:
	.byte 104,98,99,58,32,68,66,70,32,111,114,100,101,114,32,110,97,109,101,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_ordsetfocus
	.type	hrdbf_app_ordsetfocus, @function
hrdbf_app_ordsetfocus:
.Lhrdbf_entry_hrdbf_app_ordsetfocus:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8232, %rsp
	movl	hrdbf_callback_mode(%rip), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbf_8942
	movq	%rdx, %rbx
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$160912, %rdx, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.Lhrdbf_8943
	movq	%rdi, %r15
	movl	119236(%rax), %edi
	movq	%rsi, %r13
	leaq	32(%rsp), %rbp
	xorl	%esi, %esi
	testl	%edi, %edi
	jne	.Lhrdbf_8944
.Lhrdbf_8925:
	movq	%rbp, %rdi
	call	*%rbx
	movq	%rax, 24(%rsp)
	testq	%rax, %rax
	je	.Lhrdbf_8945
	testq	%r13, %r13
	je	.Lhrdbf_8927
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	movl	hrdbf_wa_tab+119220(%rax), %ecx
	leaq	hrdbf_wa_tab(%rax), %rbp
	testl	%ecx, %ecx
	je	.Lhrdbf_8930
	movq	%rbp, 16(%rsp)
	xorl	%ebx, %ebx
	leaq	4128(%rsp), %r14
	movl	$0, 12(%rsp)
.Lhrdbf_8929:
	xorl	%r12d, %r12d
	jmp	.Lhrdbf_8937
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8931:
	addl	$1, %r12d
.Lhrdbf_8937:
	movl	36140(%rbp), %edx
	movl	$1, %eax
	testl	%edx, %edx
	je	.Lhrdbf_8935
	movl	36096(%rbp), %eax
.Lhrdbf_8935:
	cmpl	%eax, %r12d
	jnb	.Lhrdbf_8946
	movl	12(%rsp), %edi
	movq	%r14, %rdx
	movl	%r12d, %esi
	addl	$1, %ebx
	call .Lhrdbf_entry_hrdbf_app_order_name
	cmpq	%rax, %r13
	jne	.Lhrdbf_8931
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_8934
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8947:
	addq	$1, %rcx
	cmpq	%rax, %rcx
	jnb	.Lhrdbf_8933
.Lhrdbf_8934:
	movzbl	(%r15,%rcx), %edx
	leal	-97(%rdx), %r10d
	leal	-32(%rdx), %edi
	cmpb	$26, %r10b
	cmovb	%edi, %edx
	cmpb	%dl, (%r14,%rcx)
	je	.Lhrdbf_8947
.Lhrdbf_8933:
	cmpq	%rcx, %rax
	jne	.Lhrdbf_8931
	movl	%ebx, %edi
	call .Lhrdbf_entry_hrdbf_app_ordselect
.Lhrdbf_8930:
	movq	24(%rsp), %rdx
	addq	$8232, %rsp
	movl	$4, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8946:
	movq	16(%rsp), %rsi
	addl	$1, 12(%rsp)
	addq	$1920, %rbp
	movl	12(%rsp), %eax
	cmpl	119220(%rsi), %eax
	jb	.Lhrdbf_8929
	jmp	.Lhrdbf_8930
.Lhrdbf_8944:
	movl	119216(%rax), %ecx
	movq	%rcx, %rax
	movq	%rcx, %rdi
	salq	$4, %rax
	subq	%rcx, %rax
	salq	$7, %rax
	movl	hrdbf_wa_tab+36100(%rdx,%rax), %esi
	movq	%rbp, %rdx
	call .Lhrdbf_entry_hrdbf_app_order_name
	movq	%rax, %rsi
	jmp	.Lhrdbf_8925
.Lhrdbf_8927:
	xorl	%edi, %edi
	call .Lhrdbf_entry_hrdbf_app_ordselect
	jmp	.Lhrdbf_8930
.Lhrdbf_8945:
	movl	$.Lhrdbf_C352, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8943:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8942:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_ordsetfocus, .-hrdbf_app_ordsetfocus
	.section	.rodata
	.align 8
.Lhrdbf_C353:
	.byte 104,98,99,58,32,79,114,100,83,99,111,112,101,32,101,120,112,101,99,116,115,32,48,32,40,116,111,112,41,44,32,49,32,40,98,111,116,116,111,109,41,44,32,111,114,32,50,32,119,105,116,104,32,98,111,117,110,100,47,78,73,76,32,40,98,111,116,104,41,10,0
	.align 8
.Lhrdbf_C354:
	.byte 104,98,99,58,32,79,114,100,83,99,111,112,101,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_ordscope
	.type	hrdbf_app_ordscope, @function
hrdbf_app_ordscope:
.Lhrdbf_entry_hrdbf_app_ordscope:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$584, %rsp
	cmpq	$2, %rdi
	ja	.Lhrdbf_8949
	movq	%rsi, %r14
	cmpq	$1, %rsi
	ja	.Lhrdbf_8949
	movq	%rdi, %rbx
	movq	%rdx, %r12
	movq	%rcx, %r13
	cmpq	$2, %rdi
	jne	.Lhrdbf_8950
	testb	$1, %sil
	je	.Lhrdbf_8949
.Lhrdbf_8950:
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_8982
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$160912, %rbp, %rax
	movl	hrdbf_wa_tab+119236(%rax), %edi
	testl	%edi, %edi
	je	.Lhrdbf_8952
	movl	hrdbf_wa_tab+119216(%rax), %r15d
	movq	%r15, %rcx
	salq	$4, %rcx
	subq	%r15, %rcx
	salq	$7, %rcx
	leaq	hrdbf_wa_tab(%rax,%rcx), %rax
	cmpq	$0, 34224(%rax)
	je	.Lhrdbf_8952
	movl	36140(%rax), %ecx
	cmpq	$2, %rbx
	je	.Lhrdbf_8983
	xorl	%r9d, %r9d
	xorl	%edx, %edx
	testl	%ecx, %ecx
	je	.Lhrdbf_8959
	movl	36100(%rax), %edx
	movq	%rdx, %r9
	salq	$4, %r9
	addq	%rdx, %r9
	salq	$6, %r9
.Lhrdbf_8959:
	movq	%r15, %rsi
	imulq	$160912, %rbp, %r10
	movq	%rbx, %rax
	movq	%rdx, %rdi
	salq	$4, %rsi
	salq	$4, %rax
	addq	%r15, %rsi
	addq	%rbx, %rax
	salq	$4, %rdi
	salq	$9, %rsi
	salq	$5, %rax
	addq	%rdx, %rdi
	leaq	(%rsi,%r10), %rcx
	salq	$6, %rdi
	addq	%rax, %rcx
	addq	%r10, %rax
	addq	%rdi, %rax
	addq	%r9, %rcx
	leaq	hrdbf_wa_tab(%rsi,%rax), %rax
	movl	49600(%rax), %esi
	testl	%esi, %esi
	je	.Lhrdbf_8965
	movq	49584(%rax), %r9
	cmpq	$4, %r9
	je	.Lhrdbf_8961
	movq	49592(%rax), %rax
	jmp	.Lhrdbf_8960
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8983:
	testl	%ecx, %ecx
	je	.Lhrdbf_8956
	movl	36100(%rax), %edx
.Lhrdbf_8956:
	cmpb	$1, %r12b
	jne	.Lhrdbf_8957
	movq	%rdx, %rax
	imulq	$160912, %rbp, %rbp
	salq	$4, %rax
	addq	%rdx, %rax
	movq	%r15, %rdx
	salq	$4, %rdx
	salq	$6, %rax
	addq	%r15, %rdx
	addq	%rbp, %rax
	salq	$9, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	movl	$0, 49600(%rax)
	movl	$0, 50144(%rax)
	.p2align 4
	.p2align 3
.Lhrdbf_8952:
	movl	$1, %r9d
	xorl	%eax, %eax
.Lhrdbf_8955:
	addq	$584, %rsp
	movq	%rax, %rdx
	movq	%r9, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8965:
	xorl	%eax, %eax
	movl	$1, %r9d
.Lhrdbf_8960:
	testq	%r14, %r14
	je	.Lhrdbf_8955
	cmpb	$1, %r12b
	jne	.Lhrdbf_8963
	movq	%rbx, %rcx
	imulq	$160912, %rbp, %rbp
	movq	%rdx, %rsi
	salq	$4, %rcx
	salq	$4, %rsi
	addq	%rbx, %rcx
	addq	%rsi, %rdx
	salq	$5, %rcx
	salq	$6, %rdx
	addq	%rbp, %rcx
	addq	%rcx, %rdx
	movq	%r15, %rcx
	salq	$4, %rcx
	addq	%r15, %rcx
	salq	$9, %rcx
	movl	$0, hrdbf_wa_tab+49600(%rdx,%rcx)
	jmp	.Lhrdbf_8955
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8963:
	leaq	hrdbf_wa_tab+49584(%rcx), %rdi
	movq	%r13, %rdx
	movq	%r12, %rsi
	movq	%r9, 16(%rsp)
	movq	%rax, 8(%rsp)
	call .Lhrdbf_entry_hrdbf_app_scope_encode
	movq	16(%rsp), %r9
	movq	8(%rsp), %rax
	jmp	.Lhrdbf_8955
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8961:
	movq	%rdx, 24(%rsp)
	leaq	hrdbf_wa_tab+49867(%rcx), %rdi
	movl	49608(%rax), %esi
	movq	%r9, 16(%rsp)
	movq	%rcx, 8(%rsp)
	call	*%r8
	movq	8(%rsp), %rcx
	movq	16(%rsp), %r9
	testq	%rax, %rax
	movq	24(%rsp), %rdx
	jne	.Lhrdbf_8960
	movl	$.Lhrdbf_C354, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_8957:
	xorl	%eax, %eax
	leaq	32(%rsp), %rdi
	movl	$68, %ecx
	movq	%r15, %rbx
	rep stosq
	imulq	$160912, %rbp, %rbp
	movq	%rdx, %rax
	movq	%r12, %rsi
	salq	$4, %rbx
	salq	$4, %rax
	addq	%r15, %rbx
	addq	%rdx, %rax
	movq	%r13, %rdx
	salq	$9, %rbx
	salq	$6, %rax
	addq	%rbp, %rbx
	leaq	32(%rsp), %rbp
	addq	%rax, %rbx
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_app_scope_encode
	leaq	hrdbf_wa_tab+49584(%rbx), %r14
	xorl	%eax, %eax
	addq	$hrdbf_wa_tab+50128, %rbx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_8958:
	leaq	0(%rbp,%rax), %rdx
	leaq	(%r14,%rax), %rcx
	movzbl	(%rdx), %edx
	movb	%dl, (%rcx)
	leaq	(%rbx,%rax), %rcx
	addq	$1, %rax
	movb	%dl, (%rcx)
	cmpq	$544, %rax
	jne	.Lhrdbf_8958
	jmp	.Lhrdbf_8952
.Lhrdbf_8949:
	movl	$.Lhrdbf_C353, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_8982:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_ordscope, .-hrdbf_app_ordscope
	.p2align 4
	.globl	hrdbf_app_ordkeycount
	.type	hrdbf_app_ordkeycount, @function
hrdbf_app_ordkeycount:
.Lhrdbf_entry_hrdbf_app_ordkeycount:
	movl	hrdbf_callback_mode(%rip), %esi
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	testl	%esi, %esi
	jne	.Lhrdbf_8999
	movl	hrdbf_wa_cur(%rip), %edx
	xorl	%ebp, %ebp
	imulq	$160912, %rdx, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_8984
	movl	hrdbf_wa_tab+119236(%rax), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_9000
.Lhrdbf_8987:
	imulq	$160912, %rdx, %rdx
	movl	hrdbf_wa_tab+16(%rdx), %r12d
.Lhrdbf_8988:
	call .Lhrdbf_entry_hrdbf_app_view_active
	orl	hrdbf_app_set_del(%rip), %eax
	movq	%r12, %rbp
	je	.Lhrdbf_8984
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	testq	%r12, %r12
	je	.Lhrdbf_8984
	.p2align 4
	.p2align 3
.Lhrdbf_8990:
	movq	%rbx, %rdi
	addq	$1, %rbx
	call .Lhrdbf_entry_hrdbf_app_view_visible
	cltq
	addq	%rax, %rbp
	cmpq	%r12, %rbx
	jne	.Lhrdbf_8990
.Lhrdbf_8984:
	movq	%rbp, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9000:
	movl	hrdbf_wa_tab+119216(%rax), %esi
	movq	%rsi, %rcx
	salq	$4, %rcx
	subq	%rsi, %rcx
	salq	$7, %rcx
	leaq	hrdbf_wa_tab(%rax,%rcx), %rax
	cmpq	$0, 34224(%rax)
	je	.Lhrdbf_8987
	movl	34248(%rax), %r12d
	jmp	.Lhrdbf_8988
.Lhrdbf_8999:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_ordkeycount, .-hrdbf_app_ordkeycount
	.p2align 4
	.globl	hrdbf_app_ordkeyno
	.type	hrdbf_app_ordkeyno, @function
hrdbf_app_ordkeyno:
.Lhrdbf_entry_hrdbf_app_ordkeyno:
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %edi
	testl	%edi, %edi
	jne	.Lhrdbf_9020
	movl	hrdbf_wa_cur(%rip), %r10d
	imulq	$160912, %r10, %r10
	cmpb	$0, hrdbf_wa_tab+40(%r10)
	leaq	hrdbf_wa_tab(%r10), %r11
	je	.Lhrdbf_9003
	cmpb	$0, 39(%r11)
	jne	.Lhrdbf_9003
	call .Lhrdbf_entry_hrdbf_app_view_count
	movq	24(%r11), %r13
	movq	%rax, %r12
	call .Lhrdbf_entry_hrdbf_app_view_active
	orl	hrdbf_app_set_del(%rip), %eax
	jne	.Lhrdbf_9021
	movl	119236(%r11), %esi
	movq	%r13, %rbp
	testl	%esi, %esi
	je	.Lhrdbf_9001
	movl	119216(%r11), %edx
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	salq	$7, %rax
	cmpq	$0, hrdbf_wa_tab+34224(%r10,%rax)
	je	.Lhrdbf_9001
	movl	119240(%r11), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_9003
	movq	119224(%r11), %rsi
	cmpq	%r12, %rsi
	jnb	.Lhrdbf_9003
	movq	%rsi, %rdi
	call .Lhrdbf_entry_hrdbf_app_view_rec
	cmpq	%r13, %rax
	jne	.Lhrdbf_9003
	leaq	1(%rsi), %rbp
	jmp	.Lhrdbf_9001
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9003:
	xorl	%ebp, %ebp
.Lhrdbf_9001:
	addq	$8, %rsp
	movq	%rbp, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9021:
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	testq	%r12, %r12
	jne	.Lhrdbf_9005
	jmp	.Lhrdbf_9003
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9022:
	movl	hrdbf_wa_tab+119216(%rax), %ecx
	movq	%rcx, %rdx
	salq	$4, %rdx
	subq	%rcx, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	cmpq	$0, 34224(%rax)
	je	.Lhrdbf_9008
	movq	34240(%rax), %rax
	movl	(%rax,%rbx,8), %eax
.Lhrdbf_9010:
	cmpq	%rax, %r13
	je	.Lhrdbf_9001
.Lhrdbf_9007:
	addq	$1, %rbx
	cmpq	%rbx, %r12
	je	.Lhrdbf_9003
.Lhrdbf_9005:
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_app_view_visible
	testl	%eax, %eax
	je	.Lhrdbf_9007
	movl	hrdbf_wa_cur(%rip), %eax
	addq	$1, %rbp
	imulq	$160912, %rax, %rax
	movl	hrdbf_wa_tab+119236(%rax), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_9022
.Lhrdbf_9008:
	leaq	1(%rbx), %rax
	jmp	.Lhrdbf_9010
.Lhrdbf_9020:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_ordkeyno, .-hrdbf_app_ordkeyno
	.p2align 4
	.globl	hrdbf_app_ordkeygoto
	.type	hrdbf_app_ordkeygoto, @function
hrdbf_app_ordkeygoto:
.Lhrdbf_entry_hrdbf_app_ordkeygoto:
	movl	hrdbf_callback_mode(%rip), %eax
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	testl	%eax, %eax
	jne	.Lhrdbf_9041
	movl	hrdbf_wa_cur(%rip), %r11d
	imulq	$160912, %r11, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_9030
	movq	%rdi, %rbx
	testq	%rdi, %rdi
	jle	.Lhrdbf_9030
	call .Lhrdbf_entry_hrdbf_app_view_count
	movq	%rdi, %rbp
	movq	%rax, %r12
	call .Lhrdbf_entry_hrdbf_app_view_active
	orl	hrdbf_app_set_del(%rip), %eax
	jne	.Lhrdbf_9042
	cmpq	%rbx, %r12
	jb	.Lhrdbf_9030
	subq	$1, %rbx
	jmp	.Lhrdbf_9031
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9042:
	xorl	%ebx, %ebx
	testq	%r12, %r12
	je	.Lhrdbf_9030
	.p2align 4
	.p2align 3
.Lhrdbf_9029:
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_app_view_visible
	testl	%eax, %eax
	je	.Lhrdbf_9032
	subq	$1, %rbp
	je	.Lhrdbf_9033
.Lhrdbf_9032:
	addq	$1, %rbx
	cmpq	%rbx, %r12
	jne	.Lhrdbf_9029
.Lhrdbf_9030:
	popq	%rbx
	xorl	%eax, %eax
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9033:
	cmpq	%rbx, %r12
	je	.Lhrdbf_9030
	movl	hrdbf_wa_cur(%rip), %r11d
.Lhrdbf_9031:
	imulq	$160912, %r11, %r11
	movq	%rbx, %rdi
	xorl	%esi, %esi
	call .Lhrdbf_entry_hrdbf_app_view_place
	movl	$0, hrdbf_wa_tab+119232(%r11)
	call .Lhrdbf_entry_hrdbf_app_sync_relation
	popq	%rbx
	movl	$1, %eax
	popq	%rbp
	popq	%r12
	ret
.Lhrdbf_9041:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_ordkeygoto, .-hrdbf_app_ordkeygoto
	.p2align 4
	.globl	hrdbf_app_ordnumber
	.type	hrdbf_app_ordnumber, @function
hrdbf_app_ordnumber:
.Lhrdbf_entry_hrdbf_app_ordnumber:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$4120, %rsp
	movl	hrdbf_wa_cur(%rip), %r12d
	imulq	$160912, %r12, %r12
	cmpb	$0, hrdbf_wa_tab+40(%r12)
	je	.Lhrdbf_9044
	leaq	hrdbf_wa_tab(%r12), %r13
	movl	119220(%r13), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_9044
	movl	$0, 12(%rsp)
	movq	%rdi, %rbp
	movq	%rsi, %r15
	xorl	%r14d, %r14d
	jmp	.Lhrdbf_9045
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9062:
	addl	$1, 12(%rsp)
	addq	$1920, %r13
	movl	12(%rsp), %eax
	cmpl	hrdbf_wa_tab+119220(%r12), %eax
	jnb	.Lhrdbf_9044
.Lhrdbf_9045:
	movl	36140(%r13), %eax
	xorl	%ebx, %ebx
	testl	%eax, %eax
	jne	.Lhrdbf_9055
	movl	$1, %eax
	.p2align 4
	.p2align 3
.Lhrdbf_9064:
	cmpl	%eax, %ebx
	jnb	.Lhrdbf_9062
	addq	$1, %r14
	testq	%r15, %r15
	jne	.Lhrdbf_9046
	movl	hrdbf_wa_tab+119236(%r12), %esi
	testl	%esi, %esi
	je	.Lhrdbf_9047
	movl	hrdbf_wa_tab+119216(%r12), %ecx
	movq	%rcx, %rax
	salq	$4, %rax
	subq	%rcx, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%r12,%rax), %rax
	cmpq	$0, 34224(%rax)
	je	.Lhrdbf_9047
	cmpl	%ecx, 12(%rsp)
	je	.Lhrdbf_9075
.Lhrdbf_9047:
	movl	36140(%r13), %edx
	testl	%edx, %edx
	je	.Lhrdbf_9062
	addl	$1, %ebx
.Lhrdbf_9055:
	movl	36096(%r13), %eax
	jmp	.Lhrdbf_9064
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9046:
	leaq	16(%rsp), %r9
	movl	12(%rsp), %edi
	movl	%ebx, %esi
	movq	%r9, %rdx
	call .Lhrdbf_entry_hrdbf_app_order_name
	leaq	16(%rsp), %r9
	cmpq	%rax, %r15
	jne	.Lhrdbf_9047
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_9053
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9058:
	addq	$1, %rcx
	cmpq	%rax, %rcx
	jnb	.Lhrdbf_9056
.Lhrdbf_9053:
	movzbl	0(%rbp,%rcx), %edx
	leal	-97(%rdx), %edi
	leal	-32(%rdx), %esi
	cmpb	$26, %dil
	cmovb	%esi, %edx
	cmpb	%dl, (%r9,%rcx)
	je	.Lhrdbf_9058
.Lhrdbf_9056:
	cmpq	%rcx, %rax
	jne	.Lhrdbf_9047
.Lhrdbf_9043:
	addq	$4120, %rsp
	movq	%r14, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9075:
	movl	36140(%rax), %ecx
	xorl	%edx, %edx
	testl	%ecx, %ecx
	je	.Lhrdbf_9050
	movl	36100(%rax), %edx
.Lhrdbf_9050:
	cmpl	%ebx, %edx
	jne	.Lhrdbf_9047
	jmp	.Lhrdbf_9043
.Lhrdbf_9044:
	xorl	%r14d, %r14d
	jmp	.Lhrdbf_9043
	.size	hrdbf_app_ordnumber, .-hrdbf_app_ordnumber
	.section	.rodata
	.align 8
.Lhrdbf_C355:
	.byte 104,98,99,58,32,111,114,100,101,114,32,115,101,108,101,99,116,111,114,32,109,117,115,116,32,98,101,32,105,110,116,101,103,101,114,32,111,114,32,115,116,114,105,110,103,10,0
	.text
	.p2align 4
	.type	hrdbf_app_meta_order, @function
hrdbf_app_meta_order:
.Lhrdbf_entry_hrdbf_app_meta_order:
	pushq	%rbp
	movq	%rdi, %rax
	movq	%rcx, %rbp
	movq	%rsi, %rdi
	pushq	%rbx
	movzbl	%al, %eax
	movq	%rdx, %rbx
	subq	$8, %rsp
	cmpl	$2, %eax
	je	.Lhrdbf_9077
	ja	.Lhrdbf_9078
	testl	%eax, %eax
	je	.Lhrdbf_9079
.Lhrdbf_9080:
	movl	hrdbf_wa_cur(%rip), %eax
	xorl	%ecx, %ecx
	imulq	$160912, %rax, %rax
	movl	hrdbf_wa_tab+119236(%rax), %esi
	testl	%esi, %esi
	je	.Lhrdbf_9076
	movl	hrdbf_wa_tab+119216(%rax), %edi
	movq	%rdi, %rdx
	salq	$4, %rdx
	subq	%rdi, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	cmpq	$0, 34224(%rax)
	je	.Lhrdbf_9076
	movl	%edi, (%rbx)
	movl	36140(%rax), %edx
	xorl	%edi, %edi
	testl	%edx, %edx
	jne	.Lhrdbf_9111
.Lhrdbf_9085:
	movl	%edi, 0(%rbp)
	movl	$1, %ecx
.Lhrdbf_9076:
	addq	$8, %rsp
	movl	%ecx, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9078:
	cmpl	$4, %eax
	je	.Lhrdbf_9077
	cmpl	$9, %eax
	jne	.Lhrdbf_9081
.Lhrdbf_9079:
	testq	%rdi, %rdi
	je	.Lhrdbf_9080
	jmp	.Lhrdbf_9082
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9077:
	movq	-8(%rdi), %rsi
	call .Lhrdbf_entry_hrdbf_app_ordnumber
	xorl	%ecx, %ecx
	movq	%rax, %rdi
	testq	%rax, %rax
	je	.Lhrdbf_9076
.Lhrdbf_9082:
	xorl	%ecx, %ecx
	testq	%rdi, %rdi
	js	.Lhrdbf_9076
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$160912, %rdx, %rdx
	addq	$hrdbf_wa_tab, %rdx
	movl	119220(%rdx), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbf_9088
	jmp	.Lhrdbf_9076
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9114:
	movl	36096(%rdx), %esi
	movq	%rsi, %rax
	cmpq	%rdi, %rsi
	jnb	.Lhrdbf_9112
.Lhrdbf_9087:
	addl	$1, %ecx
	subq	%rax, %rdi
	addq	$1920, %rdx
	cmpl	%ecx, %r8d
	je	.Lhrdbf_9113
.Lhrdbf_9088:
	movl	36140(%rdx), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_9114
	movl	$1, %esi
	movl	$1, %eax
	cmpq	%rdi, %rsi
	jb	.Lhrdbf_9087
.Lhrdbf_9112:
	movl	%ecx, (%rbx)
	subl	$1, %edi
	jmp	.Lhrdbf_9085
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9111:
	movl	36100(%rax), %edi
	jmp	.Lhrdbf_9085
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9113:
	addq	$8, %rsp
	xorl	%ecx, %ecx
	movl	%ecx, %eax
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_9081:
	movl	$.Lhrdbf_C355, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_meta_order, .-hrdbf_app_meta_order
	.p2align 4
	.type	hrdbf_app_meta_keypos, @function
hrdbf_app_meta_keypos:
.Lhrdbf_entry_hrdbf_app_meta_keypos:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$24, %rsp
	movl	hrdbf_callback_mode(%rip), %ebp
	testl	%ebp, %ebp
	jne	.Lhrdbf_9163
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$160912, %rbx, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_9117
	movq	%rdi, %r12
	movzbl	%sil, %eax
	movq	%rsi, %rdi
	cmpb	$1, %sil
	je	.Lhrdbf_9162
	movq	%rdx, %rsi
	testl	%eax, %eax
	je	.Lhrdbf_9141
	cmpl	$9, %eax
	jne	.Lhrdbf_9121
.Lhrdbf_9141:
	testq	%rsi, %rsi
	je	.Lhrdbf_9162
.Lhrdbf_9121:
	leaq	12(%rsp), %rcx
	leaq	8(%rsp), %rdx
	call .Lhrdbf_entry_hrdbf_app_meta_order
	testl	%eax, %eax
	je	.Lhrdbf_9117
	imulq	$160912, %rbx, %rax
	movl	hrdbf_wa_tab+119236(%rax), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_9124
	movl	hrdbf_wa_tab+119216(%rax), %esi
	movq	%rsi, %rdx
	salq	$4, %rdx
	subq	%rsi, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	cmpq	$0, 34224(%rax)
	je	.Lhrdbf_9124
	cmpl	%esi, 8(%rsp)
	je	.Lhrdbf_9164
.Lhrdbf_9124:
	cmpq	$-11, %r12
	je	.Lhrdbf_9165
	movl	8(%rsp), %eax
	imulq	$160912, %rbx, %rcx
	movq	%rax, %rdx
	salq	$4, %rdx
	subq	%rax, %rdx
	salq	$7, %rdx
	movl	hrdbf_wa_tab+36140(%rdx,%rcx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_9131
.Lhrdbf_9128:
	movq	%rax, %rdx
	imulq	$160912, %rbx, %rcx
	salq	$4, %rdx
	subq	%rax, %rdx
	salq	$7, %rdx
	cmpl	$1, hrdbf_wa_tab+36096(%rdx,%rcx)
	jbe	.Lhrdbf_9131
	movl	12(%rsp), %esi
	leaq	1(%rsi), %rdi
	leaq	(%rdi,%rdi,2), %r8
	leaq	(%rdi,%r8,4), %rdi
	salq	$4, %rdi
	leaq	34224(%rcx,%rdi), %rdi
	leaq	hrdbf_wa_tab(%rdx,%rdi), %rbp
.Lhrdbf_9132:
	movq	%rsi, %rdx
	imulq	$160912, %rbx, %rbx
	movl	24(%rbp), %r14d
	salq	$4, %rdx
	addq	%rsi, %rdx
	salq	$6, %rdx
	leaq	49584(%rcx,%rdx), %rsi
	movq	%rax, %rcx
	salq	$4, %rcx
	addq	%rcx, %rax
	leaq	hrdbf_wa_tab(%rbx), %rcx
	salq	$9, %rax
	movq	24(%rcx), %r15
	leaq	hrdbf_wa_tab(%rsi,%rax), %r13
	cmpq	$-10, %r12
	je	.Lhrdbf_9133
.Lhrdbf_9136:
	testl	%r14d, %r14d
	je	.Lhrdbf_9117
.Lhrdbf_9134:
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	jmp	.Lhrdbf_9140
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9139:
	movl	24(%rbp), %eax
	addq	$1, %rbx
	cmpq	%rax, %rbx
	jnb	.Lhrdbf_9166
.Lhrdbf_9140:
	movq	%rbx, %rdx
	movq	%r13, %rsi
	movq	%rbp, %rdi
	call .Lhrdbf_entry_hrdbf_app_scope_match
	testl	%eax, %eax
	je	.Lhrdbf_9139
	movq	16(%rbp), %rax
	movl	(%rax,%rbx,8), %edi
	call .Lhrdbf_entry_hrdbf_app_visible
	testl	%eax, %eax
	je	.Lhrdbf_9139
	addq	$1, %r14
	cmpq	$-11, %r12
	jne	.Lhrdbf_9139
	movq	16(%rbp), %rax
	movl	(%rax,%rbx,8), %eax
	cmpq	%r15, %rax
	je	.Lhrdbf_9115
	movl	24(%rbp), %eax
	addq	$1, %rbx
	cmpq	%rax, %rbx
	jb	.Lhrdbf_9140
	.p2align 4
	.p2align 3
.Lhrdbf_9166:
	cmpq	$-10, %r12
	je	.Lhrdbf_9115
.Lhrdbf_9117:
	xorl	%r14d, %r14d
.Lhrdbf_9115:
	addq	$24, %rsp
	movq	%r14, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9164:
	movl	36140(%rax), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbf_9125
	movl	36100(%rax), %ebp
.Lhrdbf_9125:
	cmpl	%ebp, 12(%rsp)
	jne	.Lhrdbf_9124
	.p2align 4
	.p2align 3
.Lhrdbf_9162:
	cmpq	$-10, %r12
	je	.Lhrdbf_9167
	addq	$24, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp .Lhrdbf_entry_hrdbf_app_ordkeyno
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9167:
	addq	$24, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp .Lhrdbf_entry_hrdbf_app_ordkeycount
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9165:
	imulq	$160912, %rbx, %rdx
	cmpb	$0, hrdbf_wa_tab+39(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rsi
	jne	.Lhrdbf_9117
	movl	8(%rsp), %eax
	movq	%rax, %rcx
	salq	$4, %rcx
	movq	%rcx, %rbp
	subq	%rax, %rbp
	salq	$7, %rbp
	addq	%rdx, %rbp
	movl	hrdbf_wa_tab+36140(%rbp), %r8d
	leaq	hrdbf_wa_tab(%rbp), %rdi
	testl	%r8d, %r8d
	jne	.Lhrdbf_9128
	movl	34248(%rdi), %edi
	addq	$hrdbf_wa_tab+34224, %rbp
	testl	%edi, %edi
	je	.Lhrdbf_9117
	movl	12(%rsp), %edi
	movq	24(%rsi), %r15
	addq	%rax, %rcx
	salq	$9, %rcx
	movq	%rdi, %rsi
	salq	$4, %rsi
	addq	%rdi, %rsi
	salq	$6, %rsi
	leaq	49584(%rdx,%rsi), %rdx
	leaq	hrdbf_wa_tab(%rdx,%rcx), %r13
	jmp	.Lhrdbf_9134
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9131:
	movq	%rax, %rdx
	imulq	$160912, %rbx, %rcx
	movl	12(%rsp), %esi
	salq	$4, %rdx
	subq	%rax, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab+34224(%rcx,%rdx), %rbp
	jmp	.Lhrdbf_9132
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9133:
	addq	%rbx, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	movl	49600(%rax), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_9136
	movl	hrdbf_app_set_del(%rip), %edx
	orl	50144(%rax), %edx
	jne	.Lhrdbf_9136
	cmpq	$0, 156800(%rcx)
	jne	.Lhrdbf_9136
	movl	156476(%rcx), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_9136
	jmp	.Lhrdbf_9115
.Lhrdbf_9163:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_meta_keypos, .-hrdbf_app_meta_keypos
	.section	.rodata
	.align 8
.Lhrdbf_C356:
	.byte 104,98,99,58,32,79,114,100,78,97,109,101,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_ordname
	.type	hrdbf_app_ordname, @function
hrdbf_app_ordname:
.Lhrdbf_entry_hrdbf_app_ordname:
	pushq	%rbp
	pushq	%rbx
	movq	%rsi, %rbx
	subq	$4104, %rsp
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$160912, %rdx, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.Lhrdbf_9181
	leaq	hrdbf_wa_tab(%rdx), %rax
	testq	%rdi, %rdi
	jne	.Lhrdbf_9170
	movl	119236(%rax), %esi
	testl	%esi, %esi
	je	.Lhrdbf_9181
	movl	119216(%rax), %ecx
	movq	%rcx, %rax
	movq	%rcx, %rdi
	salq	$4, %rax
	subq	%rcx, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rdx,%rax), %rax
	cmpq	$0, 34224(%rax)
	je	.Lhrdbf_9181
	movl	36140(%rax), %ecx
	xorl	%esi, %esi
	testl	%ecx, %ecx
	je	.Lhrdbf_9171
	movl	36100(%rax), %esi
.Lhrdbf_9171:
	movq	%rsp, %rdx
	movq	%rsp, %rbp
	call .Lhrdbf_entry_hrdbf_app_order_name
	movq	%rax, %rsi
	jmp	.Lhrdbf_9169
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9170:
	jg	.Lhrdbf_9185
	.p2align 4
	.p2align 3
.Lhrdbf_9181:
	xorl	%esi, %esi
	movq	%rsp, %rbp
.Lhrdbf_9169:
	movq	%rbp, %rdi
	call	*%rbx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.Lhrdbf_9186
	addq	$4104, %rsp
	movl	$4, %esi
	movq	%rsi, %rax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9185:
	movl	119220(%rax), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_9181
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_9174
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9188:
	movl	36096(%rax), %esi
	movq	%rsi, %rdx
.Lhrdbf_9172:
	cmpq	%rdi, %rsi
	jnb	.Lhrdbf_9187
	addl	$1, %ecx
	subq	%rdx, %rdi
	addq	$1920, %rax
	cmpl	%r8d, %ecx
	je	.Lhrdbf_9181
.Lhrdbf_9174:
	movl	36140(%rax), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_9188
	movl	$1, %esi
	movl	$1, %edx
	jmp	.Lhrdbf_9172
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9187:
	leal	-1(%rdi), %esi
	movq	%rsp, %rdx
	movl	%ecx, %edi
	movq	%rsp, %rbp
	call .Lhrdbf_entry_hrdbf_app_order_name
	movq	%rax, %rsi
	jmp	.Lhrdbf_9169
.Lhrdbf_9186:
	movl	$.Lhrdbf_C356, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_ordname, .-hrdbf_app_ordname
	.p2align 4
	.globl	hrdbf_app_ordkeychange
	.type	hrdbf_app_ordkeychange, @function
hrdbf_app_ordkeychange:
.Lhrdbf_entry_hrdbf_app_ordkeychange:
	pushq	%r12
	xchgq	%rdi, %rsi
	pushq	%rbp
	pushq	%rbx
	subq	$16, %rsp
	movl	hrdbf_callback_mode(%rip), %r9d
	movl	hrdbf_wa_cur(%rip), %ebx
	testl	%r9d, %r9d
	jne	.Lhrdbf_9206
	imulq	$160912, %rbx, %rax
	movq	%rdx, %rbp
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_9193
	movl	34028(%rdx), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_9193
	movl	156356(%rdx), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_9193
	cmpl	$1, 156344(%rdx)
	jne	.Lhrdbf_9193
	cmpb	$0, 39(%rdx)
	jne	.Lhrdbf_9193
	movq	24(%rdx), %r12
	testq	%r12, %r12
	je	.Lhrdbf_9193
	movl	16(%rdx), %eax
	cmpq	%r12, %rax
	jnb	.Lhrdbf_9207
	.p2align 4
	.p2align 3
.Lhrdbf_9193:
	xorl	%eax, %eax
.Lhrdbf_9192:
	addq	$16, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9207:
	movq	%rsi, %rax
	leaq	12(%rsp), %rcx
	leaq	8(%rsp), %rdx
	movq	%rdi, %rsi
	movq	%rax, %rdi
	call .Lhrdbf_entry_hrdbf_app_meta_order
	testl	%eax, %eax
	je	.Lhrdbf_9193
	movl	8(%rsp), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_9193
	imulq	$160912, %rbx, %rbx
	xorl	%r8d, %r8d
	movl	12(%rsp), %edx
	testq	%rbp, %rbp
	setne	%r8b
	movl	%r12d, %ecx
	leaq	hrdbf_wa_tab(%rbx), %rbp
	leaq	hrdbf_wa_tab+34224(%rbx), %rdi
	movq	%rbp, %rsi
	call .Lhrdbf_entry_hrntx_file_cdx_membership
	testl	%eax, %eax
	je	.Lhrdbf_9193
	movl	119236(%rbp), %eax
	testl	%eax, %eax
	je	.Lhrdbf_9194
	movl	119216(%rbp), %ecx
	movq	%rcx, %rax
	salq	$4, %rax
	subq	%rcx, %rax
	salq	$7, %rax
	cmpq	$0, hrdbf_wa_tab+34224(%rbx,%rax)
	je	.Lhrdbf_9194
	testl	%ecx, %ecx
	je	.Lhrdbf_9208
.Lhrdbf_9194:
	movl	$1, %eax
	jmp	.Lhrdbf_9192
.Lhrdbf_9208:
	movq	24(%rbp), %rdi
	call .Lhrdbf_entry_hrdbf_app_cursor_replant
	jmp	.Lhrdbf_9194
.Lhrdbf_9206:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_ordkeychange, .-hrdbf_app_ordkeychange
	.p2align 4
	.globl	hrdbf_app_ordkeycount_raw
	.type	hrdbf_app_ordkeycount_raw, @function
hrdbf_app_ordkeycount_raw:
.Lhrdbf_entry_hrdbf_app_ordkeycount_raw:
	testq	%rdx, %rdx
	je	.Lhrdbf_9232
	pushq	%rbx
	subq	$16, %rsp
	movl	hrdbf_callback_mode(%rip), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_9233
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$160912, %rbx, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_9218
	movzbl	%dil, %eax
	cmpb	$1, %dil
	je	.Lhrdbf_9214
	testl	%eax, %eax
	je	.Lhrdbf_9220
	cmpl	$9, %eax
	jne	.Lhrdbf_9215
.Lhrdbf_9220:
	testq	%rsi, %rsi
	je	.Lhrdbf_9214
.Lhrdbf_9215:
	leaq	12(%rsp), %rcx
	leaq	8(%rsp), %rdx
	call .Lhrdbf_entry_hrdbf_app_meta_order
	testl	%eax, %eax
	je	.Lhrdbf_9218
	movl	8(%rsp), %edx
	imulq	$160912, %rbx, %rsi
	movq	%rdx, %rax
	salq	$4, %rax
	subq	%rdx, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rax,%rsi), %rcx
	movl	36140(%rcx), %edi
	testl	%edi, %edi
	je	.Lhrdbf_9219
	cmpl	$1, 36096(%rcx)
	jbe	.Lhrdbf_9219
	movl	12(%rsp), %edx
	leaq	(%rdx,%rdx,2), %rcx
	leaq	(%rdx,%rcx,4), %rdx
	salq	$4, %rdx
	addq	%rsi, %rdx
	movl	hrdbf_wa_tab+34456(%rax,%rdx), %eax
	jmp	.Lhrdbf_9209
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9214:
	imulq	$160912, %rbx, %rax
	movl	hrdbf_wa_tab+119236(%rax), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_9217
	movl	hrdbf_wa_tab+119216(%rax), %ecx
	movq	%rcx, %rdx
	salq	$4, %rdx
	subq	%rcx, %rdx
	salq	$7, %rdx
	cmpq	$0, hrdbf_wa_tab+34224(%rax,%rdx)
	jne	.Lhrdbf_9215
.Lhrdbf_9217:
	imulq	$160912, %rbx, %rbx
	movl	hrdbf_wa_tab+16(%rbx), %eax
	addq	$16, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9218:
	xorl	%eax, %eax
.Lhrdbf_9209:
	addq	$16, %rsp
	popq	%rbx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9232:
	movq	%rsi, %r9
	movq	%rdi, %rsi
	movq	$-10, %rdi
	movq	%r9, %rdx
	jmp .Lhrdbf_entry_hrdbf_app_meta_keypos
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9219:
	movq	%rdx, %rax
	imulq	$160912, %rbx, %rbx
	salq	$4, %rax
	subq	%rdx, %rax
	salq	$7, %rax
	movl	hrdbf_wa_tab+34248(%rax,%rbx), %eax
	addq	$16, %rsp
	popq	%rbx
	ret
.Lhrdbf_9233:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_ordkeycount_raw, .-hrdbf_app_ordkeycount_raw
	.section	.rodata
.Lhrdbf_C357:
	.string	".cdx"
.Lhrdbf_C358:
	.string	".ntx"
	.section	.rodata
	.align 8
.Lhrdbf_C359:
	.byte 104,98,99,58,32,68,98,79,114,100,101,114,73,110,102,111,32,117,110,115,117,112,112,111,114,116,101,100,32,114,101,97,100,45,111,110,108,121,32,115,101,108,101,99,116,111,114,10,0
	.align 8
.Lhrdbf_C360:
	.byte 104,98,99,58,32,68,66,67,77,68,47,50,48,48,49,32,79,82,68,75,69,89,58,32,87,111,114,107,97,114,101,97,32,110,111,116,32,105,110,32,117,115,101,10,0
	.align 8
.Lhrdbf_C361:
	.byte 104,98,99,58,32,111,114,100,101,114,32,109,101,116,97,100,97,116,97,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C362:
	.byte 104,98,99,58,32,79,114,100,67,111,117,110,116,32,101,120,112,101,99,116,115,32,98,97,103,32,110,97,109,101,10,0
	.align 8
.Lhrdbf_C363:
	.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,67,68,88,32,109,101,116,97,100,97,116,97,32,100,105,114,101,99,116,111,114,121,10,0
	.align 8
.Lhrdbf_C364:
	.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,78,84,88,32,107,101,121,32,101,120,112,114,101,115,115,105,111,110,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_ordmeta
	.type	hrdbf_app_ordmeta, @function
hrdbf_app_ordmeta:
.Lhrdbf_entry_hrdbf_app_ordmeta:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movq	%rdi, %rbp
	pushq	%rbx
	subq	$4392, %rsp
	movl	$0, 24(%rsp)
	movl	$0, 28(%rsp)
	cmpq	$40, %rdi
	jg	.Lhrdbf_9235
	movq	%rcx, %r12
	testq	%rdi, %rdi
	jle	.Lhrdbf_9236
	movabs	$1649384897518, %rax
	btq	%rdi, %rax
	jnc	.Lhrdbf_9238
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$160912, %rbx, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_9242
.Lhrdbf_9245:
	cmpq	$-2, %rbp
	je	.Lhrdbf_9337
	cmpq	$8, %rbp
	je	.Lhrdbf_9337
	cmpq	$-3, %rbp
	je	.Lhrdbf_9324
	cmpq	$9, %rbp
	je	.Lhrdbf_9324
	cmpq	$3, %rbp
	je	.Lhrdbf_9428
	cmpq	$26, %rbp
	je	.Lhrdbf_9429
	leaq	-39(%rbp), %rdi
	cmpq	$1, %rdi
	jbe	.Lhrdbf_9430
	leaq	24(%rsp), %r8
	movq	%rsi, %rdi
	leaq	28(%rsp), %rcx
	movq	%rdx, %rsi
	movq	%r8, %rdx
	call .Lhrdbf_entry_hrdbf_app_meta_order
	testl	%eax, %eax
	jne	.Lhrdbf_9288
	cmpq	$-9, %rbp
	je	.Lhrdbf_9242
	leaq	8(%rbp), %rax
	cmpq	$1, %rax
	jbe	.Lhrdbf_9289
	testq	%rbp, %rbp
	js	.Lhrdbf_9413
	cmpq	$1, %rbp
	je	.Lhrdbf_9413
	cmpq	$25, %rbp
	je	.Lhrdbf_9291
	movl	$1, %eax
	movl	%ebp, %ecx
	salq	%cl, %rax
	testl	$16777380, %eax
	jne	.Lhrdbf_9413
	movl	$3, %r14d
	xorl	%r15d, %r15d
	testb	$56, %ah
	jne	.Lhrdbf_9378
.Lhrdbf_9291:
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
	jmp	.Lhrdbf_9378
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9236:
	leaq	11(%rdi), %rax
	cmpq	$10, %rax
	ja	.Lhrdbf_9238
	cmpq	$1, %rax
	jbe	.Lhrdbf_9431
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$160912, %rbx, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	jne	.Lhrdbf_9245
	cmpq	$-4, %rdi
	je	.Lhrdbf_9432
	cmpq	$-3, %rdi
	je	.Lhrdbf_9291
	cmpq	$-9, %rdi
	jne	.Lhrdbf_9249
.Lhrdbf_9242:
	movl	$1, %r14d
	xorl	%r15d, %r15d
.Lhrdbf_9378:
	addq	$4392, %rsp
	movq	%r14, %rax
	movq	%r15, %rdx
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9235:
	cmpq	$52, %rdi
	je	.Lhrdbf_9239
	cmpq	$111, %rdi
	je	.Lhrdbf_9433
.Lhrdbf_9238:
	movl	$.Lhrdbf_C359, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9433:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_9242
	movl	119220(%rdx), %eax
	xorl	%r14d, %r14d
	movq	%rax, %r15
	jmp	.Lhrdbf_9378
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9324:
	movzbl	%sil, %esi
	leal	-2(%rsi), %eax
	andl	$-3, %eax
	je	.Lhrdbf_9434
	cmpl	$1, %esi
	jne	.Lhrdbf_9435
	xorl	%ebp, %ebp
	xorl	%r9d, %r9d
.Lhrdbf_9256:
	imulq	$160912, %rbx, %r12
	movl	hrdbf_wa_tab+119220(%r12), %r15d
	testl	%r15d, %r15d
	je	.Lhrdbf_9328
	leaq	hrdbf_wa_tab+123576(%r12), %rcx
	xorl	%r13d, %r13d
	xorl	%r11d, %r11d
	movq	%rbx, %r14
	.p2align 4
	.p2align 3
.Lhrdbf_9284:
	movzbl	(%rcx), %esi
	testb	%sil, %sil
	je	.Lhrdbf_9258
	xorl	%edx, %edx
	xorl	%r10d, %r10d
	xorl	%eax, %eax
	jmp	.Lhrdbf_9260
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9437:
	cmpb	$46, %sil
	movzbl	(%rcx,%rax), %esi
	cmove	%rdi, %rdx
	testb	%sil, %sil
	je	.Lhrdbf_9436
.Lhrdbf_9260:
	movq	%rax, %rdi
	addq	$1, %rax
	cmpb	$92, %sil
	je	.Lhrdbf_9329
	cmpb	$47, %sil
	jne	.Lhrdbf_9437
.Lhrdbf_9329:
	movzbl	(%rcx,%rax), %esi
	movq	%rax, %r10
	xorl	%edx, %edx
	testb	%sil, %sil
	jne	.Lhrdbf_9260
.Lhrdbf_9436:
	testq	%rdx, %rdx
	cmove	%rax, %rdx
	testq	%rbp, %rbp
	je	.Lhrdbf_9262
	cmpq	%rax, %rbp
	jne	.Lhrdbf_9265
	movq	%rbp, 8(%rsp)
	xorl	%r8d, %r8d
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_9268:
	movzbl	(%r9,%r8), %esi
	leal	-97(%rsi), %ebx
	leal	-32(%rsi), %edi
	cmpb	$26, %bl
	cmovb	%edi, %esi
	movzbl	(%rcx,%r8), %edi
	leal	-97(%rdi), %ebp
	leal	-32(%rdi), %ebx
	cmpb	$26, %bpl
	cmovb	%ebx, %edi
	cmpb	%sil, %dil
	jne	.Lhrdbf_9415
	addq	$1, %r8
	cmpq	%rax, %r8
	jb	.Lhrdbf_9268
.Lhrdbf_9418:
	movq	%r11, %rax
	imulq	$160912, %r14, %rbx
	salq	$4, %rax
	subq	%r11, %rax
	salq	$7, %rax
	leaq	hrdbf_wa_tab(%rax,%rbx), %rax
	movl	36140(%rax), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_9282
	addq	$1, %r13
.Lhrdbf_9257:
	xorl	%r14d, %r14d
	movq	%r13, %r15
	jmp	.Lhrdbf_9378
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9258:
	testq	%rbp, %rbp
	jne	.Lhrdbf_9263
	.p2align 4
	.p2align 3
.Lhrdbf_9262:
	movl	hrdbf_wa_tab+36140(%r12), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbf_9283
	addq	$1, %r13
.Lhrdbf_9263:
	addl	$1, %r11d
	addq	$4096, %rcx
	addq	$1920, %r12
	cmpl	%r15d, %r11d
	jne	.Lhrdbf_9284
	jmp	.Lhrdbf_9257
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9283:
	movl	hrdbf_wa_tab+36096(%r12), %eax
	addq	%rax, %r13
	jmp	.Lhrdbf_9263
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9415:
	movq	8(%rsp), %rbp
.Lhrdbf_9265:
	subq	%r10, %rax
	leaq	(%rcx,%r10), %rbx
	cmpq	%rbp, %rax
	jne	.Lhrdbf_9270
	movq	%rcx, 8(%rsp)
	xorl	%edi, %edi
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_9275:
	movzbl	(%r9,%rdi), %eax
	leal	-97(%rax), %esi
	leal	-32(%rax), %ecx
	cmpb	$26, %sil
	cmovb	%ecx, %eax
	movzbl	(%rbx,%rdi), %ecx
	leal	-97(%rcx), %r8d
	leal	-32(%rcx), %esi
	cmpb	$26, %r8b
	cmovb	%esi, %ecx
	cmpb	%al, %cl
	jne	.Lhrdbf_9438
	addq	$1, %rdi
	cmpq	%rdi, %rbp
	jne	.Lhrdbf_9275
	jmp	.Lhrdbf_9418
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9282:
	movl	36096(%rax), %eax
	addq	%rax, %r13
	jmp	.Lhrdbf_9257
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9431:
	call .Lhrdbf_entry_hrdbf_app_meta_keypos
	xorl	%r14d, %r14d
	movq	%rax, %r15
	jmp	.Lhrdbf_9378
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9337:
	imulq	$160912, %rbx, %rbx
	movl	$.Lhrdbf_C358, %edi
	movl	hrdbf_wa_tab+119464(%rbx), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_9253
	movl	$.Lhrdbf_C357, %edi
.Lhrdbf_9253:
	movl	$4, %esi
	call	*%r12
	testq	%rax, %rax
	je	.Lhrdbf_9254
.Lhrdbf_9423:
	movl	$4, %r14d
	movq	%rax, %r15
	jmp	.Lhrdbf_9378
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9270:
	subq	%r10, %rdx
.Lhrdbf_9274:
	cmpq	%rdx, %rbp
	jne	.Lhrdbf_9263
	xorl	%esi, %esi
	.p2align 6
	.p2align 4
	.p2align 3
.Lhrdbf_9279:
	movzbl	(%r9,%rsi), %eax
	leal	-97(%rax), %edi
	leal	-32(%rax), %edx
	cmpb	$26, %dil
	cmovb	%edx, %eax
	movzbl	(%rbx,%rsi), %edx
	leal	-97(%rdx), %r8d
	leal	-32(%rdx), %edi
	cmpb	$26, %r8b
	cmovb	%edi, %edx
	cmpb	%al, %dl
	jne	.Lhrdbf_9263
	addq	$1, %rsi
	cmpq	%rbp, %rsi
	jb	.Lhrdbf_9279
	jmp	.Lhrdbf_9418
.Lhrdbf_9438:
	movq	8(%rsp), %rcx
	subq	%r10, %rdx
	jmp	.Lhrdbf_9274
.Lhrdbf_9239:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_9242
	call .Lhrdbf_entry_hrdbf_app_view_count
	xorl	%r14d, %r14d
	movq	%rax, %r15
	jmp	.Lhrdbf_9378
.Lhrdbf_9434:
	movq	-8(%rdx), %rbp
	movq	%rdx, %r9
	jmp	.Lhrdbf_9256
.Lhrdbf_9249:
	addq	$8, %rbp
	cmpq	$1, %rbp
	jbe	.Lhrdbf_9289
.Lhrdbf_9413:
	xorl	%esi, %esi
	movl	$.Lhrdbf_C260, %edi
.Lhrdbf_9427:
	call	*%r12
	testq	%rax, %rax
	jne	.Lhrdbf_9423
.Lhrdbf_9254:
	movl	$.Lhrdbf_C361, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9430:
	addq	$4392, %rsp
	movq	%r12, %r8
	xorl	%ecx, %ecx
	xorl	%esi, %esi
	popq	%rbx
	movl	$1, %edx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp .Lhrdbf_entry_hrdbf_app_ordscope
.Lhrdbf_9289:
	movl	$3, %r14d
	xorl	%r15d, %r15d
	jmp	.Lhrdbf_9378
.Lhrdbf_9288:
	movl	24(%rsp), %eax
	imulq	$160912, %rbx, %rcx
	movq	%rax, %rdx
	movq	%rax, %r8
	salq	$4, %rdx
	subq	%rax, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rdx,%rcx), %rsi
	movl	36140(%rsi), %edi
	testl	%edi, %edi
	je	.Lhrdbf_9293
	cmpl	$1, 36096(%rsi)
	jbe	.Lhrdbf_9293
	movl	28(%rsp), %esi
	addq	$1, %rsi
	leaq	(%rsi,%rsi,2), %r9
	leaq	(%rsi,%r9,4), %rsi
	salq	$4, %rsi
	leaq	34224(%rdx,%rsi), %rdx
	leaq	hrdbf_wa_tab(%rcx,%rdx), %r13
.Lhrdbf_9294:
	cmpq	$5, %rbp
	je	.Lhrdbf_9295
	jle	.Lhrdbf_9439
	cmpq	$12, %rbp
	je	.Lhrdbf_9299
	jg	.Lhrdbf_9304
	cmpq	$7, %rbp
	je	.Lhrdbf_9303
	cmpq	$11, %rbp
	je	.Lhrdbf_9440
	xorl	%esi, %esi
	xorl	%edi, %edi
	xorl	%r14d, %r14d
	call .Lhrdbf_entry_hrdbf_app_ordnumber
	movq	%rax, %r15
	jmp	.Lhrdbf_9378
.Lhrdbf_9293:
	leaq	hrdbf_wa_tab+34224(%rdx,%rcx), %r13
	jmp	.Lhrdbf_9294
.Lhrdbf_9428:
	call .Lhrdbf_entry_hrdbf_app_ordkeyno
	xorl	%r14d, %r14d
	movq	%rax, %r15
	jmp	.Lhrdbf_9378
.Lhrdbf_9429:
	call .Lhrdbf_entry_hrdbf_app_ordkeycount
	xorl	%r14d, %r14d
	movq	%rax, %r15
	jmp	.Lhrdbf_9378
.Lhrdbf_9439:
	cmpq	$-6, %rbp
	je	.Lhrdbf_9297
	cmpq	$-5, %rbp
	jge	.Lhrdbf_9298
	cmpq	$-8, %rbp
	je	.Lhrdbf_9299
	cmpq	$-7, %rbp
	je	.Lhrdbf_9300
	imulq	$160912, %rbx, %rbx
	cmpb	$0, hrdbf_wa_tab+39(%rbx)
	jne	.Lhrdbf_9242
	movq	hrdbf_wa_tab+24(%rbx), %rax
	testq	%rax, %rax
	je	.Lhrdbf_9242
	movl	hrdbf_wa_tab+16(%rbx), %edx
	cmpq	%rax, %rdx
	jb	.Lhrdbf_9242
	cmpl	$8, 128(%r13)
	jne	.Lhrdbf_9320
	cmpl	$1, 148(%r13)
	je	.Lhrdbf_9441
.Lhrdbf_9321:
	leaq	32(%rsp), %rbx
	leaq	hrdbf_wa_tab(%rcx), %rsi
	movq	%r13, %rdi
	movl	%eax, %edx
	movq	%rbx, %rcx
	call .Lhrdbf_entry_hrntx_key_encode
	movzwl	28(%r13), %esi
	movq	%rbx, %rdi
	call	*%r12
	testq	%rax, %rax
	jne	.Lhrdbf_9423
	jmp	.Lhrdbf_9254
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9328:
	xorl	%r13d, %r13d
	jmp	.Lhrdbf_9257
.Lhrdbf_9304:
	cmpq	$24, %rbp
	je	.Lhrdbf_9307
	cmpq	$25, %rbp
	jne	.Lhrdbf_9300
	movzwl	28(%r13), %eax
	xorl	%r14d, %r14d
	movq	%rax, %r15
	jmp	.Lhrdbf_9378
.Lhrdbf_9298:
	cmpq	$1, %rbp
	je	.Lhrdbf_9297
	jg	.Lhrdbf_9302
	cmpq	$-3, %rbp
	jge	.Lhrdbf_9303
.Lhrdbf_9302:
	movq	%rax, %rdx
	imulq	$160912, %rbx, %rbx
	xorl	%esi, %esi
	salq	$4, %rdx
	subq	%rax, %rdx
	salq	$7, %rdx
	movq	hrdbf_wa_tab+36104(%rdx,%rbx), %rbp
	leaq	22(%rbp), %rdx
	testl	%edi, %edi
	je	.Lhrdbf_9316
	jmp	.Lhrdbf_9442
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9318:
	addq	$1, %rsi
	cmpq	$256, %rsi
	je	.Lhrdbf_9317
.Lhrdbf_9316:
	cmpb	$0, 22(%rbp,%rsi)
	jne	.Lhrdbf_9318
.Lhrdbf_9315:
	movq	%rdx, %rdi
	call	*%r12
	testq	%rax, %rax
	jne	.Lhrdbf_9423
	jmp	.Lhrdbf_9254
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9295:
	movl	28(%rsp), %esi
	leaq	288(%rsp), %rbx
	movl	%r8d, %edi
	movq	%rbx, %rdx
	call .Lhrdbf_entry_hrdbf_app_order_name
	movq	%rbx, %rdi
	movq	%rax, %rsi
	call	*%r12
	testq	%rax, %rax
	jne	.Lhrdbf_9423
	jmp	.Lhrdbf_9254
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9299:
	movl	204(%r13), %ecx
	xorl	%eax, %eax
	movl	$3, %r14d
	testl	%ecx, %ecx
	setne	%al
	movq	%rax, %r15
	jmp	.Lhrdbf_9378
.Lhrdbf_9440:
	movl	44(%r13), %esi
	xorl	%eax, %eax
	movl	$3, %r14d
	testl	%esi, %esi
	setne	%al
	movq	%rax, %r15
	jmp	.Lhrdbf_9378
.Lhrdbf_9303:
	salq	$12, %rax
	leaq	123576(%rcx,%rax), %rax
	movzbl	hrdbf_wa_tab(%rax), %ecx
	leaq	hrdbf_wa_tab(%rax), %rdi
	testb	%cl, %cl
	je	.Lhrdbf_9332
	xorl	%eax, %eax
	xorl	%r8d, %r8d
	xorl	%edx, %edx
	jmp	.Lhrdbf_9311
.Lhrdbf_9444:
	cmpb	$47, %cl
	je	.Lhrdbf_9333
	cmpb	$46, %cl
	cmove	%rsi, %rax
.Lhrdbf_9310:
	movzbl	(%rdi,%rdx), %ecx
	testb	%cl, %cl
	je	.Lhrdbf_9443
.Lhrdbf_9311:
	movq	%rdx, %rsi
	addq	$1, %rdx
	cmpb	$92, %cl
	jne	.Lhrdbf_9444
.Lhrdbf_9333:
	movq	%rdx, %r8
	xorl	%eax, %eax
	jmp	.Lhrdbf_9310
.Lhrdbf_9443:
	testq	%rax, %rax
	je	.Lhrdbf_9309
.Lhrdbf_9312:
	subq	%r8, %rax
	addq	%r8, %rdi
	movq	%rax, %rsi
	call	*%r12
	testq	%rax, %rax
	jne	.Lhrdbf_9423
	jmp	.Lhrdbf_9254
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9300:
	movl	36(%r13), %edx
	xorl	%eax, %eax
	movl	$3, %r14d
	testl	%edx, %edx
	setne	%al
	movq	%rax, %r15
	jmp	.Lhrdbf_9378
.Lhrdbf_9297:
	movl	44(%r13), %edi
	testl	%edi, %edi
	je	.Lhrdbf_9413
	movl	56(%r13), %esi
	movq	48(%r13), %rdi
	jmp	.Lhrdbf_9427
.Lhrdbf_9307:
	cmpl	$8, 128(%r13)
	movl	$67, %eax
	je	.Lhrdbf_9322
	imulq	$10057, %rbx, %rbx
	movzwl	30(%r13), %eax
	leaq	4(%rax,%rbx), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+11(%rax), %eax
.Lhrdbf_9322:
	movb	%al, 23(%rsp)
	leaq	23(%rsp), %rdi
	movl	$1, %esi
	jmp	.Lhrdbf_9427
.Lhrdbf_9332:
	xorl	%edx, %edx
	xorl	%r8d, %r8d
.Lhrdbf_9309:
	movq	%rdx, %rax
	jmp	.Lhrdbf_9312
.Lhrdbf_9442:
	imulq	$1920, %rax, %rax
	leaq	288(%rsp), %rdx
	movq	%rbp, %rdi
	movq	hrdbf_wa_tab+36120(%rbx,%rax), %rsi
	call .Lhrdbf_entry_hrcdx_directory
	movl	%eax, %edx
	movl	28(%rsp), %eax
	cmpl	%edx, %eax
	jnb	.Lhrdbf_9445
	salq	$4, %rax
	movl	300(%rsp,%rax), %eax
	movzwl	510(%rbp,%rax), %esi
	leaq	512(%rbp,%rax), %rdx
	subl	$1, %esi
	movslq	%esi, %rsi
	jmp	.Lhrdbf_9315
.Lhrdbf_9317:
	movl	$.Lhrdbf_C364, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_9445:
	movl	$.Lhrdbf_C363, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_9441:
	cmpb	$2, 156(%r13)
	jbe	.Lhrdbf_9321
.Lhrdbf_9320:
	movzwl	30(%r13), %edi
	addq	$4392, %rsp
	movq	%r12, %rsi
	popq	%rbx
	popq	%rbp
	addq	$1, %rdi
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp .Lhrdbf_entry_hrdbf_app_get_ord
.Lhrdbf_9435:
	movl	$.Lhrdbf_C362, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_9432:
	movl	$.Lhrdbf_C360, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_ordmeta, .-hrdbf_app_ordmeta
	.section	.rodata
	.align 8
.Lhrdbf_C365:
	.byte 104,98,99,58,32,68,98,83,116,114,117,99,116,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C366:
	.byte 104,98,99,58,32,68,98,83,116,114,117,99,116,32,114,111,119,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_dbstruct
	.type	hrdbf_app_dbstruct, @function
hrdbf_app_dbstruct:
.Lhrdbf_entry_hrdbf_app_dbstruct:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$56, %rsp
	movl	hrdbf_wa_cur(%rip), %ecx
	movq	%rdi, 24(%rsp)
	imulq	$160912, %rcx, %r14
	movq	%rsi, 16(%rsp)
	cmpb	$0, hrdbf_wa_tab+40(%r14)
	je	.Lhrdbf_9447
	movzwl	hrdbf_wa_tab+36(%r14), %r12d
	movq	%rdi, %rdx
	movq	%r12, %rdi
	salq	$4, %rdi
	addq	$8, %rdi
	call	*%rdx
	testq	%rax, %rax
	je	.Lhrdbf_9457
	leaq	8(%rax), %rcx
	movq	%r12, (%rax)
	movq	%rcx, 40(%rsp)
	testl	%r12d, %r12d
	je	.Lhrdbf_9446
	leal	-1(%r12), %edx
	movq	40(%rsp), %rbp
	leaq	hrdbf_wa_tab+75(%r14), %rbx
	salq	$4, %rdx
	leaq	24(%rax,%rdx), %rax
	movq	%rax, 32(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_9454:
	xorl	%esi, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_9456:
	cmpb	$0, hrdbf_wa_tab+64(%r14,%rsi)
	je	.Lhrdbf_9451
	addq	$1, %rsi
	cmpq	$11, %rsi
	jne	.Lhrdbf_9456
.Lhrdbf_9451:
	leaq	-11(%rbx), %rax
	movq	%rsi, 8(%rsp)
	movzbl	2(%rbx), %r12d
	movl	$72, %edi
	movq	%rax, (%rsp)
	movzbl	1(%rbx), %r13d
	movq	24(%rsp), %rax
	call	*%rax
	movq	%rax, %r15
	testq	%rax, %rax
	je	.Lhrdbf_9453
	movq	$4, (%rax)
	leaq	8(%rax), %rax
	movq	8(%rsp), %rsi
	movq	%rax, 0(%rbp)
	movq	(%rsp), %rdi
	movq	$4, 8(%rbp)
	movq	16(%rsp), %rax
	movq	$4, 8(%r15)
	call	*%rax
	movq	%rax, 16(%r15)
	testq	%rax, %rax
	je	.Lhrdbf_9453
	movq	$4, 24(%r15)
	movq	16(%rsp), %rax
	movl	$1, %esi
	movq	%rbx, %rdi
	call	*%rax
	movq	%rax, 32(%r15)
	testq	%rax, %rax
	je	.Lhrdbf_9453
	addq	$16, %rbp
	movq	%r13, 48(%r15)
	addq	$16, %rbx
	addq	$16, %r14
	movq	32(%rsp), %rax
	movq	$9, 40(%r15)
	movq	$9, 56(%r15)
	movq	%r12, 64(%r15)
	cmpq	%rax, %rbp
	jne	.Lhrdbf_9454
.Lhrdbf_9446:
	movq	40(%rsp), %rax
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
.Lhrdbf_9453:
	movl	$.Lhrdbf_C366, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_9447:
	movq	24(%rsp), %rax
	movl	$8, %edi
	call	*%rax
	testq	%rax, %rax
	jne	.Lhrdbf_9477
.Lhrdbf_9457:
	movl	$.Lhrdbf_C365, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_9477:
	movq	$0, (%rax)
	addq	$8, %rax
	movq	%rax, 40(%rsp)
	jmp	.Lhrdbf_9446
	.size	hrdbf_app_dbstruct, .-hrdbf_app_dbstruct
	.section	.rodata
	.align 8
.Lhrdbf_C367:
	.byte 104,98,99,58,32,82,100,100,76,105,115,116,32,101,120,112,101,99,116,115,32,82,68,84,95,70,85,76,76,32,111,114,32,82,68,84,95,84,82,65,78,83,70,69,82,10,0
	.align 8
.Lhrdbf_C368:
	.byte 104,98,99,58,32,82,100,100,76,105,115,116,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_rddlist
	.type	hrdbf_app_rddlist, @function
hrdbf_app_rddlist:
.Lhrdbf_entry_hrdbf_app_rddlist:
	pushq	%r13
	leaq	1(%rdi), %rax
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	cmpq	$3, %rax
	ja	.Lhrdbf_9493
	movq	%rdi, %r12
	xorl	%edi, %edi
	movq	%rdx, %rbp
	cmpq	$2, %r12
	setne	%dil
	leaq	(%rdi,%rdi), %r13
	salq	$5, %rdi
	addq	$8, %rdi
	call	*%rsi
	movq	%rax, %rbx
	testq	%rax, %rax
	je	.Lhrdbf_9482
	movq	%r13, (%rax)
	leaq	8(%rax), %r13
	cmpq	$2, %r12
	je	.Lhrdbf_9478
	movq	$2, 8(%rax)
	movl	$6, %esi
	movl	$.Lhrdbf_C12, %edi
	call	*%rbp
	movq	%rax, 16(%rbx)
	testq	%rax, %rax
	je	.Lhrdbf_9482
	movq	$2, 24(%rbx)
	movl	$6, %esi
	movl	$.Lhrdbf_C13, %edi
	call	*%rbp
	movq	%rax, 32(%rbx)
	testq	%rax, %rax
	je	.Lhrdbf_9482
.Lhrdbf_9478:
	addq	$8, %rsp
	movq	%r13, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9482:
	movl	$.Lhrdbf_C368, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_9493:
	movl	$.Lhrdbf_C367, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_rddlist, .-hrdbf_app_rddlist
	.section	.rodata
	.align 8
.Lhrdbf_C369:
	.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,114,101,108,97,116,105,111,110,32,109,101,116,97,100,97,116,97,32,111,112,101,114,97,116,105,111,110,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_relmeta
	.type	hrdbf_app_relmeta, @function
hrdbf_app_relmeta:
.Lhrdbf_entry_hrdbf_app_relmeta:
	subq	$8, %rsp
	cmpq	$1, %rdi
	ja	.Lhrdbf_9509
	leaq	-1(%rsi), %rax
	movq	%rdx, %rcx
	cmpq	$7, %rax
	ja	.Lhrdbf_9496
	movl	hrdbf_wa_cur(%rip), %r9d
	imulq	$160912, %r9, %r8
	cmpb	$0, hrdbf_wa_tab+40(%r8)
	leaq	hrdbf_wa_tab(%r8), %rax
	je	.Lhrdbf_9496
	xorl	%edx, %edx
	jmp	.Lhrdbf_9500
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9497:
	addl	$1, %edx
	addq	$4, %rax
	cmpl	$8, %edx
	je	.Lhrdbf_9496
.Lhrdbf_9500:
	cmpl	%esi, 156672(%rax)
	jne	.Lhrdbf_9497
	movl	156640(%rax), %r10d
	testl	%r10d, %r10d
	je	.Lhrdbf_9497
	cmpq	$1, %rdi
	jne	.Lhrdbf_9498
	leal	1(%rdx), %eax
	xorl	%edx, %edx
	jmp	.Lhrdbf_9499
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9496:
	cmpq	$1, %rdi
	je	.Lhrdbf_9503
	xorl	%esi, %esi
	movl	$.Lhrdbf_C260, %edi
	call	*%rcx
	testq	%rax, %rax
	je	.Lhrdbf_9501
.Lhrdbf_9502:
	movl	$4, %edx
.Lhrdbf_9499:
	xchgq	%rdx, %rax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9503:
	xorl	%edx, %edx
	xorl	%eax, %eax
	addq	$8, %rsp
	xchgq	%rdx, %rax
	ret
.Lhrdbf_9498:
	imulq	$160912, %r9, %r9
	leaq	(%rdx,%rdx,4), %rax
	leaq	(%rdx,%rax,2), %rax
	leaq	hrdbf_wa_tab+156712(%r8,%rax), %rdi
	movzbl	hrdbf_wa_tab+156704(%rdx,%r9), %esi
	call	*%rcx
	testq	%rax, %rax
	jne	.Lhrdbf_9502
.Lhrdbf_9501:
	movl	$.Lhrdbf_C361, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_9509:
	movl	$.Lhrdbf_C369, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_relmeta, .-hrdbf_app_relmeta
	.section	.rodata
	.align 8
.Lhrdbf_C370:
	.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,82,100,100,73,110,102,111,32,100,114,105,118,101,114,32,109,111,100,101,10,0
	.section	.rodata
.Lhrdbf_C371:
	.string	".dbf"
	.section	.rodata
	.align 8
.Lhrdbf_C372:
	.byte 104,98,99,58,32,82,100,100,73,110,102,111,32,117,110,115,117,112,112,111,114,116,101,100,32,114,101,97,100,45,111,110,108,121,32,115,101,108,101,99,116,111,114,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_rddinfo
	.type	hrdbf_app_rddinfo, @function
hrdbf_app_rddinfo:
.Lhrdbf_entry_hrdbf_app_rddinfo:
	subq	$8, %rsp
	cmpq	$2, %rsi
	ja	.Lhrdbf_9529
	movl	hrdbf_default_cdx(%rip), %eax
	cmove	%rax, %rsi
	cmpq	$7, %rdi
	je	.Lhrdbf_9513
	jle	.Lhrdbf_9530
	movq	%rdi, %rax
	andq	$-5, %rax
	cmpq	$11, %rax
	je	.Lhrdbf_9521
	cmpq	$10, %rdi
	jne	.Lhrdbf_9517
.Lhrdbf_9522:
	movl	$3, %edx
	movl	$1, %eax
	addq	$8, %rsp
	xchgq	%rdx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9530:
	cmpq	$1, %rdi
	je	.Lhrdbf_9522
	cmpq	$5, %rdi
	jne	.Lhrdbf_9517
	movl	$4, %esi
	movl	$.Lhrdbf_C371, %edi
	call	*%rdx
	testq	%rax, %rax
	je	.Lhrdbf_9519
.Lhrdbf_9523:
	movl	$4, %edx
	addq	$8, %rsp
	xchgq	%rdx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9513:
	testq	%rsi, %rsi
	movl	$.Lhrdbf_C358, %edi
	movl	$.Lhrdbf_C357, %eax
	movl	$4, %esi
	cmovne	%rax, %rdi
	call	*%rdx
	testq	%rax, %rax
	jne	.Lhrdbf_9523
.Lhrdbf_9519:
	movl	$.Lhrdbf_C361, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9521:
	movl	$3, %edx
	xorl	%eax, %eax
	addq	$8, %rsp
	xchgq	%rdx, %rax
	ret
.Lhrdbf_9517:
	movl	$.Lhrdbf_C372, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_9529:
	movl	$.Lhrdbf_C370, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_rddinfo, .-hrdbf_app_rddinfo
	.section	.rodata
	.align 8
.Lhrdbf_C373:
	.byte 104,98,99,58,32,68,98,70,105,101,108,100,73,110,102,111,32,117,110,115,117,112,112,111,114,116,101,100,32,114,101,97,100,45,111,110,108,121,32,115,101,108,101,99,116,111,114,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_fieldinfo
	.type	hrdbf_app_fieldinfo, @function
hrdbf_app_fieldinfo:
.Lhrdbf_entry_hrdbf_app_fieldinfo:
	leaq	-1(%rdi), %rax
	subq	$8, %rsp
	movq	%rdi, %r9
	cmpq	$3, %rax
	ja	.Lhrdbf_9539
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rdx, %r10
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_9535
	movq	%rsi, %rdi
	testq	%rsi, %rsi
	jle	.Lhrdbf_9535
	movzwl	hrdbf_wa_tab+36(%rax), %eax
	cmpq	%rsi, %rax
	jl	.Lhrdbf_9535
	leal	-1(%r9), %esi
	call .Lhrdbf_entry_hrdbf_app_fieldmeta
	xorl	%ecx, %ecx
	movq	%rax, %rdi
	cmpq	$2, %r9
	jg	.Lhrdbf_9533
	movq	%rdx, %rsi
	call	*%r10
	testq	%rax, %rax
	je	.Lhrdbf_9540
	movl	$4, %ecx
	jmp	.Lhrdbf_9533
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9535:
	movl	$1, %ecx
	xorl	%eax, %eax
.Lhrdbf_9533:
	movq	%rax, %rdx
	addq	$8, %rsp
	movq	%rcx, %rax
	ret
.Lhrdbf_9539:
	movl	$.Lhrdbf_C373, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_9540:
	movl	$.Lhrdbf_C361, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_fieldinfo, .-hrdbf_app_fieldinfo
	.section	.rodata
	.align 8
.Lhrdbf_C374:
	.byte 104,98,99,58,32,68,98,82,101,99,111,114,100,73,110,102,111,32,117,110,115,117,112,112,111,114,116,101,100,32,114,101,97,100,45,111,110,108,121,32,115,101,108,101,99,116,111,114,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_recordinfo
	.type	hrdbf_app_recordinfo, @function
hrdbf_app_recordinfo:
.Lhrdbf_entry_hrdbf_app_recordinfo:
	movq	%rsi, %rax
	leaq	-1(%rdi), %rsi
	subq	$8, %rsp
	movq	%rdx, %r9
	movl	hrdbf_wa_cur(%rip), %edx
	cmpq	$6, %rsi
	ja	.Lhrdbf_9583
	imulq	$160912, %rdx, %rsi
	movq	%rdi, %rcx
	cmpb	$0, hrdbf_wa_tab+40(%rsi)
	leaq	hrdbf_wa_tab(%rsi), %rdi
	je	.Lhrdbf_9559
	testq	%rax, %rax
	js	.Lhrdbf_9559
	jne	.Lhrdbf_9544
	cmpq	$3, %rcx
	je	.Lhrdbf_9545
	movq	24(%rdi), %rax
	cmpq	$4, %rcx
	je	.Lhrdbf_9547
	testq	%rax, %rax
	jne	.Lhrdbf_9548
	xorl	%edx, %edx
	jmp	.Lhrdbf_9550
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9544:
	cmpq	$3, %rcx
	je	.Lhrdbf_9545
	cmpq	$4, %rcx
	je	.Lhrdbf_9547
.Lhrdbf_9548:
	imulq	$160912, %rdx, %r8
	movl	hrdbf_wa_tab+16(%r8), %edi
	leaq	hrdbf_wa_tab(%r8), %rsi
	cmpq	%rax, %rdi
	jnb	.Lhrdbf_9551
	movq	24(%rsi), %rdx
.Lhrdbf_9550:
	cmpq	$1, %rcx
	jne	.Lhrdbf_9559
	cmpq	%rdx, %rax
	je	.Lhrdbf_9562
	.p2align 4
	.p2align 3
.Lhrdbf_9559:
	movl	$1, %edx
	xorl	%eax, %eax
.Lhrdbf_9543:
	xchgq	%rdx, %rax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9545:
	imulq	$160912, %rdx, %rdx
	movzwl	hrdbf_wa_tab+34(%rdx), %eax
	xorl	%edx, %edx
	addq	$8, %rsp
	xchgq	%rdx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9551:
	cmpq	$7, %rcx
	je	.Lhrdbf_9553
	cmpq	$4, %rcx
	jle	.Lhrdbf_9584
.Lhrdbf_9562:
	movl	$3, %edx
	xorl	%eax, %eax
	jmp	.Lhrdbf_9543
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9547:
	xorl	%edx, %edx
	jmp	.Lhrdbf_9543
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9584:
	cmpq	$1, %rcx
	je	.Lhrdbf_9554
	cmpq	$2, %rcx
	jne	.Lhrdbf_9559
	movl	156356(%rsi), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_9563
	movl	32992(%rsi), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_9564
	imulq	$40228, %rdx, %rdx
	addq	%rcx, %rdx
	leaq	hrdbf_wa_tab(,%rdx,4), %rcx
	jmp	.Lhrdbf_9558
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9585:
	addq	$4, %rsi
	cmpq	%rsi, %rcx
	je	.Lhrdbf_9564
.Lhrdbf_9558:
	movl	32996(%rsi), %edx
	cmpq	%rax, %rdx
	jne	.Lhrdbf_9585
.Lhrdbf_9563:
	movl	$1, %eax
.Lhrdbf_9556:
	movl	$3, %edx
	jmp	.Lhrdbf_9543
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9554:
	movzwl	34(%rsi), %edx
	subq	$1, %rax
	imulq	%rdx, %rax
	movzwl	32(%rsi), %edx
	addq	hrdbf_wa_tab(%r8), %rax
	cmpb	$42, (%rax,%rdx)
	movl	$3, %edx
	sete	%al
	movzbl	%al, %eax
	jmp	.Lhrdbf_9543
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9553:
	movzwl	34(%rsi), %edx
	leaq	-1(%rax), %rdi
	movzwl	32(%rsi), %ecx
	movq	%rdi, %rax
	imulq	%rdx, %rax
	movq	%rdx, %rsi
	leaq	(%rax,%rcx), %rdi
	addq	hrdbf_wa_tab(%r8), %rdi
	call	*%r9
	testq	%rax, %rax
	je	.Lhrdbf_9586
	movl	$4, %edx
	jmp	.Lhrdbf_9543
.Lhrdbf_9564:
	xorl	%eax, %eax
	jmp	.Lhrdbf_9556
.Lhrdbf_9583:
	movl	$.Lhrdbf_C374, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_9586:
	movl	$.Lhrdbf_C361, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_recordinfo, .-hrdbf_app_recordinfo
	.section	.rodata
	.align 8
.Lhrdbf_C375:
	.byte 104,98,99,58,32,68,98,73,110,102,111,32,117,110,115,117,112,112,111,114,116,101,100,32,114,101,97,100,45,111,110,108,121,32,115,101,108,101,99,116,111,114,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_dbinfo
	.type	hrdbf_app_dbinfo, @function
hrdbf_app_dbinfo:
.Lhrdbf_entry_hrdbf_app_dbinfo:
	subq	$8, %rsp
	movq	%rsi, %rax
	movl	hrdbf_wa_cur(%rip), %edx
	cmpq	$-1, %rdi
	je	.Lhrdbf_9648
	cmpq	$-2, %rdi
	je	.Lhrdbf_9649
	cmpq	$36, %rdi
	jg	.Lhrdbf_9595
	testq	%rdi, %rdi
	jle	.Lhrdbf_9596
	movabs	$81542513306, %rcx
	btq	%rdi, %rcx
	jnc	.Lhrdbf_9596
	imulq	$160912, %rdx, %rcx
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	leaq	hrdbf_wa_tab(%rcx), %rsi
	je	.Lhrdbf_9610
	cmpq	$27, %rdi
	je	.Lhrdbf_9602
	jg	.Lhrdbf_9603
	cmpq	$9, %rdi
	je	.Lhrdbf_9604
	jg	.Lhrdbf_9605
	cmpq	$4, %rdi
	je	.Lhrdbf_9606
	jg	.Lhrdbf_9607
	movl	$3, %r8d
	movl	$1, %r9d
	cmpq	$1, %rdi
	je	.Lhrdbf_9591
	cmpq	$3, %rdi
	jne	.Lhrdbf_9610
	imulq	$160912, %rdx, %rdx
	xorl	%r8d, %r8d
	movzwl	hrdbf_wa_tab+32(%rdx), %eax
	movq	%rax, %r9
	jmp	.Lhrdbf_9591
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9595:
	cmpq	$129, %rdi
	je	.Lhrdbf_9598
.Lhrdbf_9596:
	movl	$.Lhrdbf_C375, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9610:
	movl	$1, %r8d
.Lhrdbf_9643:
	xorl	%r9d, %r9d
.Lhrdbf_9591:
	movq	%r8, %rax
	movq	%r9, %rdx
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9648:
	imulq	$160912, %rdx, %rcx
	xorl	%esi, %esi
	cmpb	$0, hrdbf_wa_tab+40(%rcx)
	jne	.Lhrdbf_9650
.Lhrdbf_9589:
	imulq	$160912, %rdx, %rdi
	addq	$hrdbf_wa_tab+156808, %rdi
.Lhrdbf_9647:
	call	*%rax
	testq	%rax, %rax
	je	.Lhrdbf_9594
.Lhrdbf_9645:
	movq	%rax, %r9
	movl	$4, %r8d
	addq	$8, %rsp
	movq	%r8, %rax
	movq	%r9, %rdx
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9650:
	movq	hrdbf_wa_tab+160904(%rcx), %rsi
	jmp	.Lhrdbf_9589
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9649:
	imulq	$160912, %rdx, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.Lhrdbf_9625
	movl	hrdbf_wa_tab+119464(%rdx), %r9d
	movl	$6, %esi
	movl	$.Lhrdbf_C13, %edi
	testl	%r9d, %r9d
	jne	.Lhrdbf_9647
	movl	$.Lhrdbf_C12, %edi
	jmp	.Lhrdbf_9647
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9603:
	cmpq	$31, %rdi
	je	.Lhrdbf_9615
	jg	.Lhrdbf_9616
	cmpq	$29, %rdi
	je	.Lhrdbf_9617
	cmpq	$30, %rdi
	je	.Lhrdbf_9651
	imulq	$160912, %rdx, %rdx
	movq	hrdbf_wa_tab+160904(%rdx), %rsi
	leaq	hrdbf_wa_tab+156808(%rdx), %rdi
	call	*%rax
	testq	%rax, %rax
	jne	.Lhrdbf_9645
.Lhrdbf_9594:
	movl	$.Lhrdbf_C361, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9625:
	xorl	%esi, %esi
	movl	$.Lhrdbf_C260, %edi
	jmp	.Lhrdbf_9647
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9605:
	cmpq	$22, %rdi
	je	.Lhrdbf_9612
	cmpq	$26, %rdi
	je	.Lhrdbf_9613
	cmpq	$20, %rdi
	jne	.Lhrdbf_9610
	imulq	$160912, %rdx, %rdx
	xorl	%eax, %eax
	movl	hrdbf_wa_tab+34024(%rdx), %r8d
	testl	%r8d, %r8d
	movl	$3, %r8d
	setne	%al
	movq	%rax, %r9
	jmp	.Lhrdbf_9591
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9616:
	cmpq	$36, %rdi
	je	.Lhrdbf_9620
	cmpq	$33, %rdi
	jne	.Lhrdbf_9610
	imulq	$160912, %rdx, %rdx
	movq	hrdbf_wa_tab+156424(%rdx), %rsi
	leaq	hrdbf_wa_tab+156360(%rdx), %rdi
	jmp	.Lhrdbf_9647
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9598:
	imulq	$160912, %rdx, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rax
	je	.Lhrdbf_9610
	movl	34028(%rax), %ecx
	xorl	%edx, %edx
	testl	%ecx, %ecx
	jne	.Lhrdbf_9623
	xorl	%edx, %edx
	cmpl	$4, 34020(%rax)
	setne	%dl
.Lhrdbf_9623:
	movl	$3, %r8d
	movq	%rdx, %r9
	jmp	.Lhrdbf_9591
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9613:
	imulq	$160912, %rdx, %rdx
	xorl	%eax, %eax
	movl	$3, %r8d
	cmpb	$0, hrdbf_wa_tab+38(%rdx)
	setne	%al
	movq	%rax, %r9
	jmp	.Lhrdbf_9591
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9604:
	movl	$4, %esi
	movl	$.Lhrdbf_C371, %edi
	call	*%rax
	testq	%rax, %rax
	jne	.Lhrdbf_9645
	jmp	.Lhrdbf_9594
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9651:
	imulq	$160912, %rdx, %rdx
	xorl	%r8d, %r8d
	movzwl	hrdbf_wa_tab+36(%rdx), %eax
	movq	%rax, %r9
	jmp	.Lhrdbf_9591
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9620:
	imulq	$160912, %rdx, %rdx
	xorl	%eax, %eax
	movl	$3, %r8d
	movl	hrdbf_wa_tab+156356(%rdx), %esi
	testl	%esi, %esi
	setne	%al
	movq	%rax, %r9
	jmp	.Lhrdbf_9591
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9607:
	cmpq	$7, %rdi
	jne	.Lhrdbf_9610
	imulq	$160912, %rdx, %rdx
	xorl	%r8d, %r8d
	movzwl	hrdbf_wa_tab+34(%rdx), %eax
	movq	%rax, %r9
	jmp	.Lhrdbf_9591
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9612:
	imulq	$160912, %rdx, %rdx
	pxor	%xmm2, %xmm2
	movl	$1, %eax
	xorl	%r8d, %r8d
	movdqa	%xmm2, %xmm0
	movd	%eax, %xmm1
	pshufd	$0, %xmm1, %xmm1
	pcmpeqd	hrdbf_wa_tab+156640(%rdx), %xmm0
	pandn	%xmm1, %xmm0
	movdqa	%xmm2, %xmm1
	pcmpeqd	hrdbf_wa_tab+156656(%rdx), %xmm1
	pcmpeqd	%xmm2, %xmm1
	psubd	%xmm1, %xmm0
	movdqa	%xmm0, %xmm1
	psrldq	$8, %xmm1
	paddd	%xmm1, %xmm0
	movdqa	%xmm0, %xmm1
	psrldq	$4, %xmm1
	paddd	%xmm1, %xmm0
	movd	%xmm0, %eax
	movq	%rax, %r9
	jmp	.Lhrdbf_9591
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9606:
	imulq	$160912, %rdx, %rdx
	movq	hrdbf_wa_tab+32960(%rdx), %rax
	movzbl	1(%rax), %edx
	movzbl	3(%rax), %ecx
	movzbl	2(%rax), %eax
	imull	$10000, %edx, %edx
	imull	$100, %eax, %eax
	leal	19000000(%rdx,%rcx), %r10d
	addl	%eax, %r10d
	movl	$11, %eax
	movq	%rax, %rdi
	movq	%r10, %rsi
	movq	%r10, %r9
	call .Lhrdbf_entry_hrv_validate
	movl	$11, %r8d
	testl	%eax, %eax
	je	.Lhrdbf_9591
	jmp	.Lhrdbf_9643
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9602:
	xorl	%eax, %eax
	cmpb	$0, 39(%rsi)
	movl	$3, %r8d
	setne	%al
	movq	%rax, %r9
	jmp	.Lhrdbf_9591
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9617:
	imulq	$160912, %rdx, %rdx
	xorl	%eax, %eax
	movl	$3, %r8d
	movl	hrdbf_wa_tab+119232(%rdx), %edi
	testl	%edi, %edi
	setne	%al
	movq	%rax, %r9
	jmp	.Lhrdbf_9591
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9615:
	movl	32992(%rsi), %eax
	xorl	%r8d, %r8d
	movq	%rax, %r9
	jmp	.Lhrdbf_9591
	.size	hrdbf_app_dbinfo, .-hrdbf_app_dbinfo
	.section	.rodata
	.align 8
.Lhrdbf_C376:
	.byte 104,98,99,58,32,73,110,100,101,120,75,101,121,40,41,32,114,101,113,117,105,114,101,115,32,97,110,32,97,99,116,105,118,101,32,78,84,88,32,111,114,100,101,114,44,32,110,111,116,32,67,68,88,10,0
	.align 8
.Lhrdbf_C377:
	.byte 104,98,99,58,32,73,110,100,101,120,75,101,121,40,41,32,101,110,99,111,117,110,116,101,114,101,100,32,97,110,32,105,110,118,97,108,105,100,32,78,84,88,32,101,120,112,114,101,115,115,105,111,110,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_indexkey
	.type	hrdbf_app_indexkey, @function
hrdbf_app_indexkey:
.Lhrdbf_entry_hrdbf_app_indexkey:
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	je	.Lhrdbf_9663
	leaq	hrdbf_wa_tab(%rax), %rdx
	movl	119236(%rdx), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_9660
	movl	119216(%rdx), %ecx
	movq	%rcx, %rdx
	salq	$4, %rdx
	subq	%rcx, %rdx
	salq	$7, %rdx
	leaq	hrdbf_wa_tab(%rax,%rdx), %rax
	movq	34224(%rax), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbf_9660
	movl	36140(%rax), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_9664
	leaq	22(%rdx), %rcx
	xorl	%eax, %eax
	jmp	.Lhrdbf_9656
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9658:
	addq	$1, %rax
	cmpq	$256, %rax
	je	.Lhrdbf_9657
.Lhrdbf_9656:
	cmpb	$0, 22(%rdx,%rax)
	jne	.Lhrdbf_9658
	movq	%rax, %rdx
	addq	$8, %rsp
	movq	%rcx, %rax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9660:
	xorl	%eax, %eax
	movl	$.Lhrdbf_C260, %ecx
	addq	$8, %rsp
	movq	%rax, %rdx
	movq	%rcx, %rax
	ret
.Lhrdbf_9663:
	movl	$.Lhrdbf_C360, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_9657:
	movl	$.Lhrdbf_C377, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_9664:
	movl	$.Lhrdbf_C376, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_indexkey, .-hrdbf_app_indexkey
	.p2align 4
	.globl	hrdbf_app_bof
	.type	hrdbf_app_bof, @function
hrdbf_app_bof:
.Lhrdbf_entry_hrdbf_app_bof:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_9667
	movzbl	38(%rdx), %eax
	ret
.Lhrdbf_9667:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_bof, .-hrdbf_app_bof
	.p2align 4
	.globl	hrdbf_app_eof
	.type	hrdbf_app_eof, @function
hrdbf_app_eof:
.Lhrdbf_entry_hrdbf_app_eof:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_9670
	movzbl	39(%rdx), %eax
	ret
.Lhrdbf_9670:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_eof, .-hrdbf_app_eof
	.p2align 4
	.globl	hrdbf_app_deleted
	.type	hrdbf_app_deleted, @function
hrdbf_app_deleted:
.Lhrdbf_entry_hrdbf_app_deleted:
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rcx
	je	.Lhrdbf_9675
	movq	24(%rcx), %rdx
	movl	16(%rcx), %edi
	xorl	%esi, %esi
	cmpq	%rdx, %rdi
	jb	.Lhrdbf_9671
	movzwl	34(%rcx), %esi
	subq	$1, %rdx
	movzwl	32(%rcx), %ecx
	imulq	%rsi, %rdx
	addq	hrdbf_wa_tab(%rax), %rdx
	xorl	%esi, %esi
	cmpb	$42, (%rdx,%rcx)
	sete	%sil
.Lhrdbf_9671:
	movq	%rsi, %rax
	ret
.Lhrdbf_9675:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_deleted, .-hrdbf_app_deleted
	.p2align 4
	.globl	hrdbf_app_codepage
	.type	hrdbf_app_codepage, @function
hrdbf_app_codepage:
.Lhrdbf_entry_hrdbf_app_codepage:
	movl	hrdbf_wa_cur(%rip), %esi
	movq	%rdi, %rax
	imulq	$160912, %rsi, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rcx
	je	.Lhrdbf_9697
	movq	hrdbf_wa_tab(%rdx), %rdi
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	.Lhrdbf_9678
	cmpq	$31, 8(%rcx)
	ja	.Lhrdbf_9706
.Lhrdbf_9678:
	cmpq	$-1, %rax
	je	.Lhrdbf_9707
	cmpq	$-2, %rax
	je	.Lhrdbf_9708
	movl	hrdbf_callback_mode(%rip), %r10d
	testl	%r10d, %r10d
	jne	.Lhrdbf_9709
	testq	%rax, %rax
	je	.Lhrdbf_9682
	cmpq	$437, %rax
	setne	%dil
	cmpq	$850, %rax
	setne	%cl
	testb	%cl, %dil
	je	.Lhrdbf_9698
	cmpq	$1252, %rax
	jne	.Lhrdbf_9697
.Lhrdbf_9698:
	testl	%edx, %edx
	je	.Lhrdbf_9697
.Lhrdbf_9682:
	imulq	$160912, %rsi, %rdx
	cmpl	%eax, hrdbf_wa_tab+156352(%rdx)
	je	.Lhrdbf_9684
	leaq	hrdbf_wa_tab+8704(%rdx), %rcx
	leaq	hrdbf_wa_tab+78336(%rdx), %rdi
.Lhrdbf_9685:
	leaq	-8704(%rcx), %rdx
	.p2align 4
	.p2align 3
.Lhrdbf_9689:
	movl	49600(%rdx), %r9d
	testl	%r9d, %r9d
	je	.Lhrdbf_9687
	cmpq	$4, 49584(%rdx)
	je	.Lhrdbf_9697
.Lhrdbf_9687:
	movl	50144(%rdx), %r8d
	testl	%r8d, %r8d
	je	.Lhrdbf_9688
	cmpq	$4, 50128(%rdx)
	je	.Lhrdbf_9697
.Lhrdbf_9688:
	addq	$1088, %rdx
	cmpq	%rcx, %rdx
	jne	.Lhrdbf_9689
	addq	$8704, %rcx
	cmpq	%rdi, %rcx
	jne	.Lhrdbf_9685
.Lhrdbf_9684:
	imulq	$160912, %rsi, %rsi
	movl	%eax, hrdbf_wa_tab+156352(%rsi)
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9697:
	movq	$-1, %rax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9707:
	movl	%edx, %eax
	ret
.Lhrdbf_9706:
	movzbl	29(%rdi), %ecx
	subl	$1, %ecx
	cmpl	$2, %ecx
	ja	.Lhrdbf_9678
	movl	hrdbf_local_CSWTCH.1849(,%rcx,4), %edx
	jmp	.Lhrdbf_9678
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9708:
	imulq	$160912, %rsi, %rsi
	movl	hrdbf_wa_tab+156352(%rsi), %eax
	ret
.Lhrdbf_9709:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_codepage, .-hrdbf_app_codepage
	.section	.rodata
	.align 8
.Lhrdbf_C378:
	.byte 104,98,99,58,32,68,66,70,32,99,111,100,101,112,97,103,101,32,114,101,97,100,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_get
	.type	hrdbf_app_get, @function
hrdbf_app_get:
.Lhrdbf_entry_hrdbf_app_get:
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movq	%rsi, %rbx
	subq	$336, %rsp
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$160912, %rbp, %rdx
	movl	hrdbf_wa_tab+156352(%rdx), %r12d
	testl	%r12d, %r12d
	je	.Lhrdbf_9711
	cmpl	$1, hrdbf_callback_mode(%rip)
	je	.Lhrdbf_9711
	testq	%rdi, %rdi
	jle	.Lhrdbf_9711
	movzwl	hrdbf_wa_tab+36(%rdx), %ecx
	cmpq	%rdi, %rcx
	jl	.Lhrdbf_9711
	imulq	$10057, %rbp, %rcx
	leaq	-1(%rdi), %r14
	leaq	3(%rdi,%rcx), %rcx
	salq	$4, %rcx
	cmpb	$67, hrdbf_wa_tab+11(%rcx)
	je	.Lhrdbf_9775
.Lhrdbf_9711:
	addq	$336, %rsp
	movq	%rbx, %rsi
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	jmp .Lhrdbf_entry_hrdbf_app_get_ord
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9775:
	movl	hrdbf_wa_tab+16(%rdx), %ecx
	cmpq	hrdbf_wa_tab+24(%rdx), %rcx
	jb	.Lhrdbf_9711
	cmpb	$0, hrdbf_wa_tab+39(%rdx)
	jne	.Lhrdbf_9711
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.Lhrdbf_9712
	leaq	hrdbf_wa_tab(%rdx), %rax
	movq	hrdbf_wa_tab(%rdx), %rdx
	xorl	%r13d, %r13d
	testq	%rdx, %rdx
	je	.Lhrdbf_9713
	cmpq	$31, 8(%rax)
	jbe	.Lhrdbf_9713
	movzbl	29(%rdx), %eax
	subl	$1, %eax
	cmpl	$2, %eax
	ja	.Lhrdbf_9713
	movl	hrdbf_local_CSWTCH.1849(,%rax,4), %r13d
.Lhrdbf_9713:
	imulq	$160912, %rbp, %rax
	movl	%edi, %esi
	movq	%rsp, %rdx
	addq	$hrdbf_wa_tab, %rax
	movq	%rax, %rdi
	call .Lhrdbf_entry_hrdbf_get
	movl	%eax, %edi
	testl	%eax, %eax
	jne	.Lhrdbf_9712
	cmpb	$67, (%rsp)
	jne	.Lhrdbf_9712
	cmpl	$437, %r13d
	je	.Lhrdbf_9714
	cmpl	$850, %r13d
	je	.Lhrdbf_9715
	cmpl	$1252, %r13d
	jne	.Lhrdbf_9712
	cmpl	$437, %r12d
	je	.Lhrdbf_9740
	movl	$hrdbf_cp1252, %r10d
	cmpl	$850, %r12d
	je	.Lhrdbf_9774
.Lhrdbf_9719:
	movl	$hrdbf_cp1252, %ecx
	cmpl	$1252, %r12d
	jne	.Lhrdbf_9712
.Lhrdbf_9718:
	movq	8(%rsp), %r9
	movzbl	1(%rsp), %r8d
	testq	%r9, %r9
	jne	.Lhrdbf_9721
	testq	%r8, %r8
	jne	.Lhrdbf_9712
.Lhrdbf_9721:
	xorl	%esi, %esi
	testq	%r8, %r8
	jne	.Lhrdbf_9730
	jmp	.Lhrdbf_9728
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9727:
	addq	$1, %rsi
	cmpq	%rsi, %r8
	je	.Lhrdbf_9728
.Lhrdbf_9730:
	movzbl	(%r9,%rsi), %eax
	movzbl	%al, %edx
	testb	%al, %al
	js	.Lhrdbf_9722
.Lhrdbf_9723:
	movzwl	%dx, %eax
.Lhrdbf_9725:
	testl	%edi, %edi
	je	.Lhrdbf_9727
	leaq	80(%rsp), %rdx
.Lhrdbf_9729:
	movb	%al, (%rdx,%rsi)
	addq	$1, %rsi
	cmpq	%rsi, %r8
	je	.Lhrdbf_9728
	movzbl	(%r9,%rsi), %eax
	testb	%al, %al
	jns	.Lhrdbf_9729
.Lhrdbf_9722:
	movzwl	-256(%r10,%rax,2), %edx
	cmpw	$-1, %dx
	je	.Lhrdbf_9712
	movl	$128, %eax
	cmpw	$127, %dx
	jbe	.Lhrdbf_9723
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_9724:
	cmpw	-256(%rcx,%rax,2), %dx
	je	.Lhrdbf_9725
	addq	$1, %rax
	cmpq	$256, %rax
	jne	.Lhrdbf_9724
.Lhrdbf_9712:
	movl	$.Lhrdbf_C378, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_9714:
	cmpl	$437, %r12d
	je	.Lhrdbf_9742
	movl	$hrdbf_cp437, %r10d
	cmpl	$850, %r12d
	jne	.Lhrdbf_9719
.Lhrdbf_9774:
	movl	$hrdbf_cp850, %ecx
	jmp	.Lhrdbf_9718
.Lhrdbf_9728:
	leal	1(%rdi), %eax
	movl	$1, %edi
	cmpl	$2, %eax
	jne	.Lhrdbf_9721
	imulq	$10057, %rbp, %rax
	leaq	80(%rsp), %rdi
	leaq	4(%r14,%rax), %rax
	salq	$4, %rax
	movzbl	hrdbf_wa_tab+12(%rax), %esi
	call	*%rbx
	movq	%rax, %rdx
	testq	%rax, %rax
	je	.Lhrdbf_9733
	addq	$336, %rsp
	movl	$4, %ecx
	popq	%rbx
	movq	%rcx, %rax
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
.Lhrdbf_9715:
	cmpl	$437, %r12d
	je	.Lhrdbf_9738
	movl	$hrdbf_cp850, %r10d
	movq	%r10, %rcx
	cmpl	$850, %r12d
	jne	.Lhrdbf_9719
	jmp	.Lhrdbf_9718
.Lhrdbf_9742:
	movl	$hrdbf_cp437, %ecx
	movq	%rcx, %r10
	jmp	.Lhrdbf_9718
.Lhrdbf_9738:
	movl	$hrdbf_cp437, %ecx
	movl	$hrdbf_cp850, %r10d
	jmp	.Lhrdbf_9718
.Lhrdbf_9740:
	movl	$hrdbf_cp437, %ecx
	movl	$hrdbf_cp1252, %r10d
	jmp	.Lhrdbf_9718
.Lhrdbf_9733:
	movl	$.Lhrdbf_C151, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_get, .-hrdbf_app_get
	.p2align 4
	.globl	hrdbf_app_get_name
	.type	hrdbf_app_get_name, @function
hrdbf_app_get_name:
.Lhrdbf_entry_hrdbf_app_get_name:
	pushq	%rbp
	movq	%rsi, %r9
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$160912, %rsi, %rsi
	cmpb	$0, hrdbf_wa_tab+40(%rsi)
	je	.Lhrdbf_9777
	movzwl	hrdbf_wa_tab+36(%rsi), %ebp
	movq	%rdi, %r10
	testw	%bp, %bp
	je	.Lhrdbf_9779
	movq	%rdx, %rbx
	addq	$hrdbf_wa_tab+64, %rsi
	xorl	%r11d, %r11d
	.p2align 4
	.p2align 3
.Lhrdbf_9789:
	xorl	%eax, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_9780:
	cmpb	$0, (%rsi,%rax)
	je	.Lhrdbf_9798
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_9780
	cmpq	$11, %r9
	je	.Lhrdbf_9797
.Lhrdbf_9781:
	addl	$1, %r11d
	addq	$16, %rsi
	cmpl	%ebp, %r11d
	jne	.Lhrdbf_9789
.Lhrdbf_9779:
	movq	%r9, %rsi
	movq	%r10, %rdi
	call .Lhrdbf_entry_hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9798:
	cmpq	%rax, %r9
	jne	.Lhrdbf_9781
	testq	%r9, %r9
	je	.Lhrdbf_9784
.Lhrdbf_9797:
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_9788
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9799:
	addq	$1, %rcx
	cmpq	%rcx, %r9
	je	.Lhrdbf_9784
.Lhrdbf_9788:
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
	je	.Lhrdbf_9799
	cmpq	%rcx, %r9
	jne	.Lhrdbf_9781
.Lhrdbf_9784:
	addq	$8, %rsp
	movq	%rbx, %rsi
	leal	1(%r11), %edi
	popq	%rbx
	popq	%rbp
	jmp .Lhrdbf_entry_hrdbf_app_get
.Lhrdbf_9777:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_get_name, .-hrdbf_app_get_name
	.section	.rodata
	.align 8
.Lhrdbf_C379:
	.byte 104,98,99,58,32,68,66,70,32,114,101,102,114,101,115,104,32,117,110,108,111,99,107,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_refresh
	.type	hrdbf_app_refresh, @function
hrdbf_app_refresh:
.Lhrdbf_entry_hrdbf_app_refresh:
	pushq	%rbp
	pushq	%rbx
	subq	$40, %rsp
	movl	hrdbf_callback_mode(%rip), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_9817
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$160912, %r8, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_9804
	cmpl	$1, 34020(%rdx)
	jle	.Lhrdbf_9811
	movl	34024(%rdx), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_9811
	cmpl	$4, 156344(%rdx)
	je	.Lhrdbf_9804
	pxor	%xmm0, %xmm0
	movl	$72, %r9d
	movl	$37, %esi
	movq	34032(%rdx), %rdi
	movaps	%xmm0, (%rsp)
	movq	%rsp, %rdx
	movaps	%xmm0, 16(%rsp)
	movdqa	.Lhrdbf_C128(%rip), %xmm0
	movups	%xmm0, 8(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_9805:
	movq	%r9, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_9805
	testq	%rax, %rax
	js	.Lhrdbf_9804
	imulq	$160912, %r8, %r8
	leaq	hrdbf_wa_tab(%r8), %rbx
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_file_refresh_locked
	movdqa	.Lhrdbf_C128(%rip), %xmm0
	movq	%rsp, %rdx
	testl	%eax, %eax
	movl	%eax, %ebp
	je	.Lhrdbf_9818
.Lhrdbf_9806:
	pxor	%xmm1, %xmm1
	movl	$2, %eax
	movl	$37, %esi
	movq	34032(%rbx), %rdi
	movaps	%xmm1, (%rsp)
	movl	$72, %r8d
	movw	%ax, (%rsp)
	movaps	%xmm1, 16(%rsp)
	movups	%xmm0, 8(%rsp)
	.p2align 4
	.p2align 3
.Lhrdbf_9807:
	movq	%r8, %rax
	syscall
	cmpq	$-4, %rax
	je	.Lhrdbf_9807
	testq	%rax, %rax
	js	.Lhrdbf_9819
	testl	%ebp, %ebp
	je	.Lhrdbf_9820
.Lhrdbf_9809:
	xorl	%eax, %eax
	testl	%ebp, %ebp
	sete	%al
	addq	$40, %rsp
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9804:
	addq	$40, %rsp
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9811:
	addq	$40, %rsp
	movl	$1, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9818:
	call .Lhrdbf_entry_hrdbf_app_reload_production
	movdqa	.Lhrdbf_C128(%rip), %xmm0
	movq	%rsp, %rdx
	jmp	.Lhrdbf_9806
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9820:
	call .Lhrdbf_entry_hrdbf_app_sync_relation
	jmp	.Lhrdbf_9809
.Lhrdbf_9817:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_9819:
	movl	$.Lhrdbf_C379, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_refresh, .-hrdbf_app_refresh
	.p2align 4
	.type	hrdbf_app_raw_skip, @function
hrdbf_app_raw_skip:
.Lhrdbf_entry_hrdbf_app_raw_skip:
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$160912, %rbx, %r12
	leaq	hrdbf_wa_tab(%r12), %r10
	cmpb	$0, 40(%r10)
	movl	119216(%r10), %ebp
	je	.Lhrdbf_9885
	movl	$0, 119232(%r10)
	movq	%rdi, %r11
	testq	%rdi, %rdi
	jne	.Lhrdbf_9823
	movl	156356(%r10), %r13d
	testl	%r13d, %r13d
	jne	.Lhrdbf_9886
	call .Lhrdbf_entry_hrdbf_app_view_active
	testl	%eax, %eax
	jne	.Lhrdbf_9821
	movl	hrdbf_app_set_del(%rip), %r9d
	testl	%r9d, %r9d
	jne	.Lhrdbf_9821
	movq	%rbp, %rax
	salq	$4, %rax
	subq	%rbp, %rax
	salq	$7, %rax
	cmpq	$0, hrdbf_wa_tab+34224(%r12,%rax)
	je	.Lhrdbf_9852
	movl	119236(%r10), %ecx
	testl	%ecx, %ecx
	je	.Lhrdbf_9852
.Lhrdbf_9821:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9823:
	call .Lhrdbf_entry_hrdbf_app_view_active
	testl	%eax, %eax
	jne	.Lhrdbf_9827
	movl	hrdbf_app_set_del(%rip), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbf_9887
	movq	%rbp, %rax
	salq	$4, %rax
	subq	%rbp, %rax
	salq	$7, %rax
	cmpq	$0, hrdbf_wa_tab+34224(%r12,%rax)
	je	.Lhrdbf_9852
	movl	119236(%r10), %edx
	testl	%edx, %edx
	je	.Lhrdbf_9852
	movb	$0, 38(%r10)
	movq	119224(%r10), %rdx
	movq	%r11, %rax
	testq	%r11, %r11
	jle	.Lhrdbf_9854
	cmpl	$1, 119240(%r10)
	movq	%rbp, %rcx
	adcq	$-1, %rax
	imulq	$160912, %rbx, %rbx
	salq	$4, %rcx
	subq	%rbp, %rcx
	salq	$7, %rcx
	movl	hrdbf_wa_tab+34248(%rcx,%rbx), %ecx
	movq	%rcx, %rsi
	subq	%rdx, %rsi
	addq	%rax, %rdx
	cmpq	%rax, %rsi
	cmovnb	%rdx, %rcx
	movq	%rcx, hrdbf_wa_tab+119224(%rbx)
.Lhrdbf_9857:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	jmp .Lhrdbf_entry_hrdbf_app_order_sync
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9852:
	imulq	$160912, %rbx, %rdi
	addq	$8, %rsp
	movq	%r11, %rsi
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	addq	$hrdbf_wa_tab, %rdi
	jmp .Lhrdbf_entry_hrdbf_skip
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9886:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	jmp .Lhrdbf_entry_hrdbf_app_refresh
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9827:
	movl	119236(%r10), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_9859
	call .Lhrdbf_entry_hrdbf_app_view_count
	movq	%rax, %rbp
.Lhrdbf_9860:
	imulq	$160912, %rbx, %rax
	movq	hrdbf_wa_tab+24(%rax), %r13
	testq	%r13, %r13
	jne	.Lhrdbf_9831
	movq	%r11, %r12
	movl	$1, %eax
	negq	%r12
	cmovs	%r11, %r12
	testq	%r11, %r11
	jg	.Lhrdbf_9834
.Lhrdbf_9836:
	imulq	$160912, %rbx, %rbx
	xorl	%edi, %edi
	call .Lhrdbf_entry_hrdbf_app_view_edge
	movb	$1, hrdbf_wa_tab+38(%rbx)
	jmp	.Lhrdbf_9821
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9854:
	negq	%rax
	cmpq	%rax, %rdx
	jnb	.Lhrdbf_9858
	movq	$0, 119224(%r10)
	movb	$1, 38(%r10)
	jmp	.Lhrdbf_9857
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9887:
	movl	16(%r10), %esi
	movq	24(%r10), %rdx
	movb	$0, 38(%r10)
	movq	%r11, %rdi
	testq	%r11, %r11
	jle	.Lhrdbf_9841
	.p2align 4
	.p2align 3
.Lhrdbf_9845:
	cmpq	%rdx, %rsi
	jnb	.Lhrdbf_9842
	jmp	.Lhrdbf_9888
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9890:
	movzwl	34(%r10), %eax
	imulq	%rcx, %rax
	movzwl	32(%r10), %ecx
	addq	(%r10), %rax
	cmpb	$42, (%rax,%rcx)
	jne	.Lhrdbf_9889
.Lhrdbf_9842:
	movq	%rdx, %rcx
	addq	$1, %rdx
	cmpq	%rdx, %rsi
	jnb	.Lhrdbf_9890
	imulq	$160912, %rbx, %rbx
	movq	%rdx, hrdbf_wa_tab+24(%rbx)
	movb	$1, hrdbf_wa_tab+39(%rbx)
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9889:
	movq	%rdx, 24(%r10)
	subq	$1, %rdi
	jne	.Lhrdbf_9845
.Lhrdbf_9883:
	movb	$0, 39(%r10)
	jmp	.Lhrdbf_9821
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9859:
	movq	%rbp, %rax
	salq	$4, %rax
	subq	%rbp, %rax
	salq	$7, %rax
	movq	hrdbf_wa_tab+34224(%r12,%rax), %rdi
	call .Lhrdbf_entry_hrdbf_app_view_count
	movq	%rax, %rbp
	testq	%rdi, %rdi
	je	.Lhrdbf_9860
	movl	119240(%r10), %edi
	xorl	%eax, %eax
	movq	119224(%r10), %r13
	testl	%edi, %edi
	setne	%al
.Lhrdbf_9830:
	cmpq	%rbp, %r13
	movq	%r11, %r12
	cmova	%rbp, %r13
	negq	%r12
	cmovs	%r11, %r12
	testq	%r11, %r11
	jle	.Lhrdbf_9840
	xorl	$1, %eax
.Lhrdbf_9834:
	xorl	%ebx, %ebx
	cmpq	%rbp, %r13
	setb	%bl
	andq	%rax, %rbx
	addq	%r13, %rbx
	cmpq	%rbp, %rbx
	jnb	.Lhrdbf_9839
	.p2align 4
	.p2align 3
.Lhrdbf_9837:
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_app_view_visible
	testl	%eax, %eax
	je	.Lhrdbf_9838
	subq	$1, %r12
	je	.Lhrdbf_9891
.Lhrdbf_9838:
	addq	$1, %rbx
	cmpq	%rbp, %rbx
	jne	.Lhrdbf_9837
.Lhrdbf_9839:
	xorl	%esi, %esi
	movq	%rbp, %rdi
.Lhrdbf_9884:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	jmp .Lhrdbf_entry_hrdbf_app_view_place
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9840:
	testq	%r13, %r13
	je	.Lhrdbf_9836
	subq	$1, %r13
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrdbf_app_view_visible
	testl	%eax, %eax
	je	.Lhrdbf_9840
	subq	$1, %r12
	jne	.Lhrdbf_9840
	xorl	%esi, %esi
	movq	%r13, %rdi
	jmp	.Lhrdbf_9884
.Lhrdbf_9858:
	addq	%r11, %rdx
	movq	%rdx, 119224(%r10)
	jmp	.Lhrdbf_9857
.Lhrdbf_9831:
	subq	$1, %r13
	xorl	%eax, %eax
	jmp	.Lhrdbf_9830
.Lhrdbf_9841:
	negq	%r11
	leal	1(%rsi), %edi
.Lhrdbf_9851:
	cmpq	%rdi, %rdx
	cmova	%rdi, %rdx
	jmp	.Lhrdbf_9850
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9846:
	movzwl	34(%r10), %ecx
	subq	$2, %rax
	imulq	%rcx, %rax
	movzwl	32(%r10), %ecx
	addq	(%r10), %rax
	cmpb	$42, (%rax,%rcx)
	jne	.Lhrdbf_9892
.Lhrdbf_9850:
	movq	%rdx, %rax
	subq	$1, %rdx
	jne	.Lhrdbf_9846
	movl	%esi, %edi
	testl	%esi, %esi
	je	.Lhrdbf_9862
	imulq	$160912, %rbx, %rdx
	movzwl	hrdbf_wa_tab+32(%rdx), %eax
	movzwl	hrdbf_wa_tab+34(%rdx), %ecx
	addq	hrdbf_wa_tab(%rdx), %rax
	movl	$1, %edx
	jmp	.Lhrdbf_9848
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9849:
	addq	$1, %rdx
	addq	%rcx, %rax
	cmpq	%rdx, %rdi
	jb	.Lhrdbf_9847
.Lhrdbf_9848:
	cmpb	$42, (%rax)
	je	.Lhrdbf_9849
.Lhrdbf_9847:
	imulq	$160912, %rbx, %rbx
	movl	$1, %esi
	movq	%rdx, hrdbf_wa_tab+24(%rbx)
	movw	%si, hrdbf_wa_tab+38(%rbx)
	jmp	.Lhrdbf_9821
.Lhrdbf_9892:
	movq	%rdx, 24(%r10)
	subq	$1, %r11
	jne	.Lhrdbf_9851
	jmp	.Lhrdbf_9883
.Lhrdbf_9891:
	xorl	%esi, %esi
	movq	%rbx, %rdi
	jmp	.Lhrdbf_9884
.Lhrdbf_9888:
	imulq	$160912, %rbx, %rbx
	movb	$1, hrdbf_wa_tab+39(%rbx)
	jmp	.Lhrdbf_9821
.Lhrdbf_9862:
	movl	$1, %edx
	jmp	.Lhrdbf_9847
.Lhrdbf_9885:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_raw_skip, .-hrdbf_app_raw_skip
	.p2align 4
	.globl	hrdbf_app_skip
	.type	hrdbf_app_skip, @function
hrdbf_app_skip:
.Lhrdbf_entry_hrdbf_app_skip:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_9896
	call .Lhrdbf_entry_hrdbf_app_raw_skip
	addq	$8, %rsp
	jmp .Lhrdbf_entry_hrdbf_app_sync_relation
.Lhrdbf_9896:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_skip, .-hrdbf_app_skip
	.section	.rodata
.Lhrdbf_C380:
	.byte 104,98,99,58,32,105,110,118,97,108,105,100,32,68,66,69,118,97,108,32,115,99,111,112,101,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_eval
	.type	hrdbf_app_eval, @function
hrdbf_app_eval:
.Lhrdbf_entry_hrdbf_app_eval:
	movl	hrdbf_callback_mode(%rip), %r10d
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	testl	%r10d, %r10d
	jne	.Lhrdbf_9935
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rdx, %r13
	imulq	$160912, %rax, %rdx
	cmpb	$0, hrdbf_wa_tab+40(%rdx)
	je	.Lhrdbf_9936
	cmpq	$-1, %rcx
	movq	%rcx, %rbx
	movq	%r8, %rbp
	setl	%dl
	cmpq	$-1, %r8
	setl	%cl
	orb	%cl, %dl
	jne	.Lhrdbf_9900
	movq	%rdi, %r14
	testq	%rdi, %rdi
	je	.Lhrdbf_9900
	cmpq	$-1, %rbx
	setne	%cl
	cmpq	$-1, %r8
	setne	%dl
	testb	%dl, %cl
	jne	.Lhrdbf_9900
	testq	%r8, %r8
	je	.Lhrdbf_9900
	testq	%rbx, %rbx
	je	.Lhrdbf_9897
	movq	%rsi, %r12
	cmpq	$-1, %r8
	jne	.Lhrdbf_9937
	cmpq	$-1, %rbx
	jne	.Lhrdbf_9905
	testq	%r9, %r9
	jne	.Lhrdbf_9905
	testq	%r13, %r13
	jne	.Lhrdbf_9905
	call .Lhrdbf_entry_hrdbf_app_raw_top
	jmp	.Lhrdbf_9934
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9910:
	testq	%r12, %r12
	je	.Lhrdbf_9908
	movl	$1, %esi
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_app_call_block
	testq	%rax, %rax
	je	.Lhrdbf_9911
.Lhrdbf_9908:
	movl	$2, %esi
	movq	%r14, %rdi
	call .Lhrdbf_entry_hrdbf_app_call_block
	call .Lhrdbf_entry_hrdbf_app_sync_relation
.Lhrdbf_9911:
	cmpq	$-1, %rbp
	jne	.Lhrdbf_9897
	testq	%rbx, %rbx
	jle	.Lhrdbf_9912
	subq	$1, %rbx
	je	.Lhrdbf_9897
.Lhrdbf_9912:
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_9938
	movl	$1, %edi
	call .Lhrdbf_entry_hrdbf_app_raw_skip
.Lhrdbf_9934:
	call .Lhrdbf_entry_hrdbf_app_sync_relation
	movl	hrdbf_wa_cur(%rip), %eax
.Lhrdbf_9905:
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+39(%rax)
	jne	.Lhrdbf_9897
	testq	%r13, %r13
	je	.Lhrdbf_9910
	movl	$1, %esi
	movq	%r13, %rdi
	call .Lhrdbf_entry_hrdbf_app_call_block
	testq	%rax, %rax
	jne	.Lhrdbf_9910
.Lhrdbf_9897:
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9937:
	movq	%r8, %rdi
	call .Lhrdbf_entry_hrdbf_app_goto
	movl	hrdbf_wa_cur(%rip), %eax
	jmp	.Lhrdbf_9905
.Lhrdbf_9938:
	movl	$.Lhrdbf_C110, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_9900:
	movl	$.Lhrdbf_C380, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_9936:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_9935:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_eval, .-hrdbf_app_eval
	.p2align 4
	.globl	hrdbf_app_flock
	.type	hrdbf_app_flock, @function
hrdbf_app_flock:
.Lhrdbf_entry_hrdbf_app_flock:
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_9953
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rbx
	je	.Lhrdbf_9954
	movq	%rbx, %rdi
	movl	34024(%rbx), %ebp
	call .Lhrdbf_entry_hrdbf_file_lock
	movl	%eax, %edx
	xorl	%eax, %eax
	testl	%edx, %edx
	je	.Lhrdbf_9939
	cmpl	$3, 34020(%rbx)
	jne	.Lhrdbf_9943
	testl	%ebp, %ebp
	je	.Lhrdbf_9955
.Lhrdbf_9943:
	movl	$1, %eax
.Lhrdbf_9939:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9955:
	call .Lhrdbf_entry_hrdbf_app_reload_production
	jmp	.Lhrdbf_9943
.Lhrdbf_9953:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_9954:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_flock, .-hrdbf_app_flock
	.p2align 4
	.globl	hrdbf_app_rlock
	.type	hrdbf_app_rlock, @function
hrdbf_app_rlock:
.Lhrdbf_entry_hrdbf_app_rlock:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_9969
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$160912, %rdx, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rcx
	je	.Lhrdbf_9970
	cmpl	$3, 34020(%rcx)
	jne	.Lhrdbf_9959
	cmpl	$1, 156344(%rcx)
	je	.Lhrdbf_9971
.Lhrdbf_9959:
	imulq	$160912, %rdx, %rdx
	xorl	%eax, %eax
	cmpb	$0, hrdbf_wa_tab+39(%rdx)
	leaq	hrdbf_wa_tab(%rdx), %rdi
	jne	.Lhrdbf_9956
	movq	24(%rdi), %rax
	testq	%rax, %rax
	je	.Lhrdbf_9956
	movl	16(%rdi), %edx
	cmpq	%rax, %rdx
	jb	.Lhrdbf_9964
	movq	%rax, %rsi
	call .Lhrdbf_entry_hrdbf_file_rlock_at
	cltq
.Lhrdbf_9956:
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9964:
	xorl	%eax, %eax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9971:
	movl	34024(%rcx), %ecx
	xorl	%eax, %eax
	testl	%ecx, %ecx
	jne	.Lhrdbf_9959
	jmp	.Lhrdbf_9956
.Lhrdbf_9969:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_9970:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_rlock, .-hrdbf_app_rlock
	.p2align 4
	.globl	hrdbf_app_rlock_at
	.type	hrdbf_app_rlock_at, @function
hrdbf_app_rlock_at:
.Lhrdbf_entry_hrdbf_app_rlock_at:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_9980
	movl	hrdbf_wa_cur(%rip), %edx
	imulq	$160912, %rdx, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rcx
	je	.Lhrdbf_9981
	cmpl	$3, 34020(%rcx)
	movq	%rdi, %rsi
	je	.Lhrdbf_9982
.Lhrdbf_9975:
	xorl	%eax, %eax
	testq	%rsi, %rsi
	jle	.Lhrdbf_9972
	imulq	$160912, %rdx, %rdx
	leaq	hrdbf_wa_tab(%rdx), %rdi
	call .Lhrdbf_entry_hrdbf_file_rlock_at
	cltq
.Lhrdbf_9972:
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9982:
	cmpl	$1, 156344(%rcx)
	jne	.Lhrdbf_9975
	movl	34024(%rcx), %ecx
	xorl	%eax, %eax
	testl	%ecx, %ecx
	jne	.Lhrdbf_9975
	jmp	.Lhrdbf_9972
.Lhrdbf_9980:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_9981:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_rlock_at, .-hrdbf_app_rlock_at
	.section	.rodata
	.align 8
.Lhrdbf_C381:
	.byte 104,98,99,58,32,68,66,70,32,114,101,99,111,114,100,32,117,110,108,111,99,107,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_runlock_at
	.type	hrdbf_app_runlock_at, @function
hrdbf_app_runlock_at:
.Lhrdbf_entry_hrdbf_app_runlock_at:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_9991
	movl	hrdbf_wa_cur(%rip), %eax
	movq	%rdi, %rsi
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdi
	je	.Lhrdbf_9992
	testq	%rsi, %rsi
	jg	.Lhrdbf_9993
.Lhrdbf_9983:
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_9993:
	call .Lhrdbf_entry_hrdbf_file_runlock_at
	testl	%eax, %eax
	je	.Lhrdbf_9983
	movl	$.Lhrdbf_C381, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_9992:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_9991:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_runlock_at, .-hrdbf_app_runlock_at
	.section	.rodata
	.align 8
.Lhrdbf_C382:
	.byte 104,98,99,58,32,68,66,70,32,108,111,99,107,32,108,105,115,116,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_rlock_list
	.type	hrdbf_app_rlock_list, @function
hrdbf_app_rlock_list:
.Lhrdbf_entry_hrdbf_app_rlock_list:
	movl	hrdbf_wa_cur(%rip), %eax
	pushq	%r12
	movq	%rdi, %rdx
	pushq	%rbp
	imulq	$160912, %rax, %rax
	pushq	%rbx
	movl	hrdbf_wa_tab+32992(%rax), %r12d
	movq	%r12, %rbx
	salq	$4, %rbx
	leaq	8(%rbx), %rdi
	call	*%rdx
	testq	%rax, %rax
	je	.Lhrdbf_10003
	movq	%r12, (%rax)
	testl	%r12d, %r12d
	je	.Lhrdbf_9996
	movl	hrdbf_wa_cur(%rip), %ecx
	movq	%rax, %rdx
	leaq	(%rbx,%rax), %rsi
	imulq	$160912, %rcx, %rcx
	addq	$hrdbf_wa_tab+32996, %rcx
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_9997:
	movl	(%rcx), %ebx
	movq	$9, 8(%rdx)
	addq	$16, %rdx
	addq	$4, %rcx
	movq	%rbx, (%rdx)
	cmpq	%rsi, %rdx
	jne	.Lhrdbf_9997
.Lhrdbf_9996:
	popq	%rbx
	addq	$8, %rax
	popq	%rbp
	popq	%r12
	ret
.Lhrdbf_10003:
	movl	$.Lhrdbf_C382, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_rlock_list, .-hrdbf_app_rlock_list
	.section	.rodata
.Lhrdbf_C383:
	.byte 104,98,99,58,32,68,66,70,32,117,110,108,111,99,107,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_unlock
	.type	hrdbf_app_unlock, @function
hrdbf_app_unlock:
.Lhrdbf_entry_hrdbf_app_unlock:
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %eax
	testl	%eax, %eax
	jne	.Lhrdbf_10009
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdi
	je	.Lhrdbf_10010
	call .Lhrdbf_entry_hrdbf_file_unlock
	testl	%eax, %eax
	jne	.Lhrdbf_10011
	addq	$8, %rsp
	ret
.Lhrdbf_10009:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_10011:
	movl	$.Lhrdbf_C383, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_10010:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_unlock, .-hrdbf_app_unlock
	.p2align 4
	.globl	hrdbf_app_unlock_all
	.type	hrdbf_app_unlock_all, @function
hrdbf_app_unlock_all:
.Lhrdbf_entry_hrdbf_app_unlock_all:
	movl	hrdbf_callback_mode(%rip), %eax
	pushq	%rbx
	testl	%eax, %eax
	jne	.Lhrdbf_10018
	movl	$hrdbf_wa_tab, %ebx
	.p2align 4
	.p2align 3
.Lhrdbf_10015:
	movq	%rbx, %rdi
	call .Lhrdbf_entry_hrdbf_file_unlock
	testl	%eax, %eax
	jne	.Lhrdbf_10019
	addq	$160912, %rbx
	cmpq	$hrdbf_wa_tab+1287296, %rbx
	jne	.Lhrdbf_10015
	popq	%rbx
	ret
.Lhrdbf_10019:
	movl	$.Lhrdbf_C383, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_10018:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_unlock_all, .-hrdbf_app_unlock_all
	.section	.rodata
	.align 8
.Lhrdbf_C384:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,114,101,113,117,105,114,101,115,32,97,32,112,111,115,105,116,105,111,110,101,100,32,114,101,99,111,114,100,10,0
	.align 8
.Lhrdbf_C385:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,111,114,100,105,110,97,108,32,111,117,116,115,105,100,101,32,116,104,101,32,111,112,101,110,32,97,114,101,97,10,0
	.align 8
.Lhrdbf_C386:
	.byte 104,98,99,58,32,72,82,86,70,80,32,102,105,101,108,100,32,105,115,32,114,101,97,100,45,111,110,108,121,10,0
	.align 8
.Lhrdbf_C387:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,99,111,110,118,101,114,115,105,111,110,32,97,108,108,111,99,97,116,105,111,110,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C388:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,99,111,100,101,112,97,103,101,32,119,114,105,116,101,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C389:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,119,114,105,116,101,32,114,101,113,117,105,114,101,115,32,97,32,119,114,105,116,97,98,108,101,32,109,101,109,111,32,116,97,98,108,101,32,111,112,101,110,10,0
	.align 8
.Lhrdbf_C390:
	.byte 104,98,99,58,32,68,66,70,32,109,101,109,111,32,119,114,105,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.align 8
.Lhrdbf_C391:
	.byte 104,98,99,58,32,105,110,100,101,120,101,100,32,111,114,32,115,104,97,114,101,100,32,110,117,109,101,114,105,99,32,102,105,101,108,100,32,117,112,100,97,116,101,32,101,120,99,101,101,100,115,32,115,116,111,114,101,100,32,112,114,101,99,105,115,105,111,110,10,0
	.align 8
.Lhrdbf_C392:
	.byte 104,98,99,58,32,117,110,100,101,102,105,110,101,100,32,67,80,49,50,53,50,32,98,121,116,101,32,105,110,32,83,112,97,110,105,115,104,32,107,101,121,10,0
	.align 8
.Lhrdbf_C393:
	.byte 104,98,99,58,32,68,66,70,32,110,117,109,101,114,105,99,32,78,84,88,32,107,101,121,32,99,97,110,110,111,116,32,114,101,112,114,101,115,101,110,116,32,102,105,101,108,100,32,117,112,100,97,116,101,10,0
	.align 8
.Lhrdbf_C394:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,116,121,112,101,32,109,105,115,109,97,116,99,104,10,0
	.align 8
.Lhrdbf_C395:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,101,110,99,111,100,105,110,103,32,114,101,106,101,99,116,101,100,10,0
	.align 8
.Lhrdbf_C396:
	.byte 104,98,99,58,32,68,66,70,32,102,105,101,108,100,32,119,114,105,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_fieldput
	.type	hrdbf_app_fieldput, @function
hrdbf_app_fieldput:
.Lhrdbf_entry_hrdbf_app_fieldput:
	pushq	%r15
	pushq	%r14
	movq	%rsi, %r14
	pushq	%r13
	movq	%rdx, %r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$312, %rsp
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$160912, %rbp, %r12
	addq	$hrdbf_wa_tab, %r12
	movl	34020(%r12), %r15d
	cmpl	$4, %r15d
	jne	.Lhrdbf_10021
	movl	hrdbf_callback_mode(%rip), %esi
	testl	%esi, %esi
	jne	.Lhrdbf_10359
	cmpb	$0, 40(%r12)
	je	.Lhrdbf_10360
	movl	119220(%r12), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_10361
.Lhrdbf_10024:
	imulq	$160912, %rbp, %rax
	cmpb	$0, hrdbf_wa_tab+39(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	jne	.Lhrdbf_10025
	movq	24(%rdx), %rax
	testq	%rax, %rax
	je	.Lhrdbf_10025
	movl	16(%rdx), %ecx
	cmpq	%rax, %rcx
	jb	.Lhrdbf_10025
	testq	%rbx, %rbx
	jle	.Lhrdbf_10027
	movzwl	36(%rdx), %edx
	movq	%rdx, %rcx
	cmpq	%rbx, %rdx
	jl	.Lhrdbf_10027
	leaq	-1(%rbx), %rsi
	movq	%rsi, 16(%rsp)
	imulq	$10057, %rbp, %rsi
	leaq	3(%rbx,%rsi), %rdx
	salq	$4, %rdx
	leaq	hrdbf_wa_tab(%rdx), %rdi
	leaq	3(%rbx,%rsi), %rdx
	salq	$4, %rdx
	movq	%rdi, 8(%rsp)
	movzbl	hrdbf_wa_tab+11(%rdx), %edi
	cmpl	$4, %r15d
	je	.Lhrdbf_10362
.Lhrdbf_10029:
	imulq	$160912, %rbp, %rdx
	subq	$1, %rax
	movzwl	hrdbf_wa_tab+34(%rdx), %r8d
	leaq	hrdbf_wa_tab(%rdx), %rsi
	imulq	%r8, %rax
	movzwl	hrdbf_wa_tab+32(%rdx), %r8d
	addq	%r8, %rax
	addq	hrdbf_wa_tab+32960(%rdx), %rax
	movq	%rax, %r15
	movzbl	%r14b, %eax
	cmpb	$73, %dil
	je	.Lhrdbf_10031
	ja	.Lhrdbf_10032
	cmpb	$67, %dil
	je	.Lhrdbf_10033
	jbe	.Lhrdbf_10363
	cmpb	$68, %dil
	jne	.Lhrdbf_10364
	cmpl	$11, %eax
	je	.Lhrdbf_10365
.Lhrdbf_10088:
	cmpl	$1, %eax
	je	.Lhrdbf_10366
.Lhrdbf_10037:
	movl	$.Lhrdbf_C394, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10032:
	cmpb	$77, %dil
	je	.Lhrdbf_10040
	jbe	.Lhrdbf_10367
	cmpb	$78, %dil
	je	.Lhrdbf_10039
	cmpb	$84, %dil
	jne	.Lhrdbf_10037
.Lhrdbf_10035:
	movq	%r13, %rdx
	cmpl	$17, %eax
	je	.Lhrdbf_10085
	cmpl	$11, %eax
	jne	.Lhrdbf_10037
	movl	%r13d, %r8d
	xorl	%edx, %edx
	testl	%r13d, %r13d
	je	.Lhrdbf_10085
	movl	%r13d, %r13d
	movl	$3518437209, %ecx
	imulq	%r13, %rcx
	imulq	$1374389535, %r13, %r13
	shrq	$45, %rcx
	shrq	$37, %r13
	movl	%r13d, %eax
	imulq	$1374389535, %rax, %rax
	shrq	$37, %rax
	imull	$100, %eax, %esi
	movl	%r13d, %eax
	subl	%esi, %eax
	movl	%eax, %edx
	leaq	(%rdx,%rdx,8), %rsi
	movq	%rsi, %rdx
	salq	$4, %rdx
	addq	%rdx, %rsi
	cmpl	$2, %eax
	ja	.Lhrdbf_10086
	movabs	$737869762948382065, %rax
	subq	$1, %rcx
	movq	%rcx, %rdi
	shrq	$4, %rdi
	mulq	%rdi
	leaq	(%rdx,%rdx,4), %rax
	movq	%rdx, %rdi
	movabs	$-3689348814741910323, %rdx
	leaq	(%rax,%rax,4), %rax
	salq	$4, %rax
	subq	%rax, %rcx
	leaq	1379(%rsi), %rax
	mulq	%rdx
	movq	%rdx, %rax
	shrq	$2, %rax
.Lhrdbf_10087:
	movl	%r8d, %edx
	imulq	$146097, %rdi, %rdi
	imulq	$1374389535, %rdx, %rdx
	shrq	$37, %rdx
	imull	$100, %edx, %edx
	subl	%edx, %r8d
	leal	1721119(%r8), %esi
	addq	%rax, %rsi
	leaq	(%rcx,%rcx,8), %rax
	leaq	(%rcx,%rax,8), %rax
	shrq	$2, %rcx
	leaq	(%rax,%rax,4), %rax
	addq	%rax, %rsi
	movabs	$2951479051793528259, %rax
	mulq	%rcx
	addq	%rcx, %rsi
	addq	%rdi, %rsi
	movq	%rdx, %rcx
	shrq	$2, %rcx
	subq	%rcx, %rsi
	movq	%rsi, %rdx
	salq	$32, %rdx
.Lhrdbf_10085:
	movq	8(%rsp), %rsi
	movq	%r15, %rdi
	call .Lhrdbf_entry_hrdbf_write_ts
	testl	%eax, %eax
	jne	.Lhrdbf_10037
.Lhrdbf_10074:
	imulq	$10057, %rbp, %rax
	movq	16(%rsp), %rsi
	leaq	4(%rsi,%rax), %r13
	salq	$4, %r13
	addq	$hrdbf_wa_tab, %r13
	movzbl	11(%r13), %r14d
	movl	%r14d, %eax
	andl	$-9, %eax
	cmpb	$70, %al
	je	.Lhrdbf_10137
	cmpb	$67, %r14b
	je	.Lhrdbf_10368
.Lhrdbf_10154:
	imulq	$160912, %rbp, %rbp
	movq	%r12, %rdi
	movq	hrdbf_wa_tab+24(%rbp), %rsi
	call .Lhrdbf_entry_hrdbf_file_write_record
	testl	%eax, %eax
	jne	.Lhrdbf_10159
	movl	hrdbf_wa_cur(%rip), %ebp
	imulq	$160912, %rbp, %r9
	addq	$hrdbf_wa_tab, %r9
	movl	119220(%r9), %eax
	testl	%eax, %eax
	je	.Lhrdbf_10161
	movq	%rax, %r11
	leal	-1(%rbx), %r10d
	salq	$4, %r11
	subq	%rax, %r11
	salq	$7, %r11
	addq	%r9, %r11
	.p2align 4
	.p2align 3
.Lhrdbf_10167:
	cmpl	$1, 36096(%r9)
	ja	.Lhrdbf_10162
	leaq	34224(%r9), %rdi
	movl	%ebx, %esi
	call .Lhrdbf_entry_hrntx_filter_uses
	testl	%eax, %eax
	jne	.Lhrdbf_10162
	cmpl	$8, 34352(%r9)
	jne	.Lhrdbf_10163
	movl	34372(%r9), %eax
	testl	%eax, %eax
	je	.Lhrdbf_10165
	leaq	(%rax,%rax,2), %rax
	leaq	(%r9,%rax,2), %rcx
	movq	%r9, %rax
	jmp	.Lhrdbf_10166
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10369:
	addq	$6, %rax
	cmpq	%rax, %rcx
	je	.Lhrdbf_10165
.Lhrdbf_10166:
	movzwl	34376(%rax), %edx
	cmpl	%edx, %r10d
	jne	.Lhrdbf_10369
.Lhrdbf_10162:
	call .Lhrdbf_entry_hrdbf_app_rebuild_index
.Lhrdbf_10161:
	imulq	$160912, %rbp, %rbp
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_10169:
	cmpl	%ebx, hrdbf_wa_tab+156640(%rbp,%rax,4)
	je	.Lhrdbf_10370
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbf_10169
	addq	$312, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10021:
	call .Lhrdbf_entry_hrdbf_app_require_writable
	jmp	.Lhrdbf_10024
.Lhrdbf_10362:
	leal	-67(%rdi), %edx
	cmpb	$11, %dl
	ja	.Lhrdbf_10030
	movl	$2627, %esi
	btq	%rdx, %rsi
	jc	.Lhrdbf_10029
.Lhrdbf_10030:
	movl	$.Lhrdbf_C386, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10363:
	cmpb	$64, %dil
	je	.Lhrdbf_10035
	cmpb	$66, %dil
	jne	.Lhrdbf_10037
	cmpl	$12, %eax
	je	.Lhrdbf_10371
	testl	%eax, %eax
	je	.Lhrdbf_10201
	cmpl	$9, %eax
	je	.Lhrdbf_10201
	cmpl	$5, %eax
	jne	.Lhrdbf_10037
	testq	%r14, %r14
	jns	.Lhrdbf_10098
	movq	0(%r13), %r13
.Lhrdbf_10098:
	imulq	$10057, %rbp, %rax
	leaq	-1(%rbx), %rsi
	leaq	4(%rsi,%rax), %rax
	salq	$4, %rax
	cmpb	$8, hrdbf_wa_tab+12(%rax)
	jne	.Lhrdbf_10037
	movzwl	hrdbf_wa_tab+14(%rax), %edx
	xorl	%eax, %eax
	addq	%r15, %rdx
.Lhrdbf_10099:
	leal	0(,%rax,8), %ecx
	movq	%r13, %rsi
	shrq	%cl, %rsi
	movb	%sil, (%rdx,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbf_10099
	jmp	.Lhrdbf_10074
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10367:
	cmpb	$76, %dil
	jne	.Lhrdbf_10037
	cmpl	$3, %eax
	jne	.Lhrdbf_10088
	imulq	$10057, %rbp, %rax
	leaq	-1(%rbx), %rsi
	leaq	4(%rsi,%rax), %rax
	salq	$4, %rax
	cmpq	$1, %r13
	movzwl	hrdbf_wa_tab+14(%rax), %edx
	sbbl	%eax, %eax
	andl	$-14, %eax
	addl	$84, %eax
	movb	%al, (%r15,%rdx)
	jmp	.Lhrdbf_10074
.Lhrdbf_10033:
	leal	-2(%rax), %edi
	andl	$-3, %edi
	jne	.Lhrdbf_10088
	movl	156352(%rsi), %edi
	movq	-8(%r13), %rax
	testl	%edi, %edi
	je	.Lhrdbf_10044
	cmpb	$0, 40(%rsi)
	je	.Lhrdbf_10266
	movq	hrdbf_wa_tab(%rdx), %r8
	xorl	%edx, %edx
	testq	%r8, %r8
	je	.Lhrdbf_10046
	cmpq	$31, 8(%rsi)
	jbe	.Lhrdbf_10046
	movzbl	29(%r8), %esi
	subl	$1, %esi
	cmpl	$2, %esi
	ja	.Lhrdbf_10046
	movl	hrdbf_local_CSWTCH.1849(,%rsi,4), %edx
.Lhrdbf_10046:
	cmpl	%ebx, %ecx
	jb	.Lhrdbf_10037
	imulq	$10057, %rbp, %rsi
	leal	-1(%rbx), %ecx
	leaq	4(%rcx,%rsi), %rcx
	salq	$4, %rcx
	cmpb	$67, hrdbf_wa_tab+11(%rcx)
	jne	.Lhrdbf_10037
	movzbl	hrdbf_wa_tab+12(%rcx), %ecx
	cmpq	%rax, %rcx
	jb	.Lhrdbf_10266
	cmpl	$437, %edi
	je	.Lhrdbf_10047
	cmpl	$850, %edi
	je	.Lhrdbf_10048
	cmpl	$1252, %edi
	jne	.Lhrdbf_10266
	cmpl	$437, %edx
	je	.Lhrdbf_10180
	cmpl	$850, %edx
	je	.Lhrdbf_10372
	cmpl	$1252, %edx
	jne	.Lhrdbf_10266
	movl	$hrdbf_cp1252, %ecx
	movq	%rcx, %rdi
.Lhrdbf_10050:
	testq	%r13, %r13
	jne	.Lhrdbf_10055
	testq	%rax, %rax
	jne	.Lhrdbf_10266
.Lhrdbf_10063:
	imulq	$10057, %rbp, %rdx
	movq	16(%rsp), %rsi
	leaq	4(%rsi,%rdx), %rdx
	salq	$4, %rdx
	movzwl	hrdbf_wa_tab+14(%rdx), %esi
	movzbl	hrdbf_wa_tab+12(%rdx), %edx
	addq	%r15, %rsi
	cmpq	%rdx, %rax
	cmova	%rdx, %rax
	testq	%rax, %rax
	je	.Lhrdbf_10066
	xorl	%ecx, %ecx
	leaq	48(%rsp), %rdx
.Lhrdbf_10067:
	movzbl	(%rdx,%rcx), %edi
	movb	%dil, (%rsi,%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rax
	jne	.Lhrdbf_10067
	imulq	$10057, %rbp, %rdx
	movq	16(%rsp), %rdi
	leaq	4(%rdi,%rdx), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+12(%rdx), %edx
.Lhrdbf_10066:
	cmpq	%rdx, %rax
	jnb	.Lhrdbf_10074
	imulq	$10057, %rbp, %rdx
	movq	16(%rsp), %rdi
	leaq	4(%rdi,%rdx), %rdx
	salq	$4, %rdx
	addq	$hrdbf_wa_tab, %rdx
.Lhrdbf_10068:
	movb	$32, (%rsi,%rax)
	movzbl	12(%rdx), %ecx
	addq	$1, %rax
	cmpq	%rcx, %rax
	jb	.Lhrdbf_10068
	jmp	.Lhrdbf_10074
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10364:
	cmpb	$70, %dil
	jne	.Lhrdbf_10037
.Lhrdbf_10039:
	cmpl	$12, %eax
	je	.Lhrdbf_10373
	testl	%eax, %eax
	je	.Lhrdbf_10200
	cmpl	$9, %eax
	je	.Lhrdbf_10200
	cmpl	$5, %eax
	jne	.Lhrdbf_10088
	testq	%r14, %r14
	jns	.Lhrdbf_10082
	movq	0(%r13), %r13
.Lhrdbf_10082:
	movq	8(%rsp), %rsi
	movq	%r13, %xmm0
	movq	%r15, %rdi
	call .Lhrdbf_entry_hrdbf_write_number_double
	jmp	.Lhrdbf_10070
.Lhrdbf_10040:
	leal	-2(%rax), %ecx
	andl	$-3, %ecx
	movl	%ecx, 32(%rsp)
	jne	.Lhrdbf_10109
	movq	-8(%r13), %rax
	movq	%rax, 24(%rsp)
	testq	%rax, %rax
	je	.Lhrdbf_10353
	cmpl	$1, hrdbf_callback_mode(%rip)
	je	.Lhrdbf_10111
	movl	%ebx, %eax
	movq	hrdbf_wa_tab(%rdx), %rdx
	sall	$5, %eax
	addl	$18, %eax
	testb	$4, (%rdx,%rax)
	jne	.Lhrdbf_10111
	movl	156352(%rsi), %eax
	movl	%eax, 44(%rsp)
	testl	%eax, %eax
	je	.Lhrdbf_10111
	cmpq	$1073741824, 24(%rsp)
	ja	.Lhrdbf_10113
	movl	$9, %r14d
	movq	24(%rsp), %rsi
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$34, %r10d
	movq	$-1, %r8
	movl	$3, %edx
	movq	%r14, %rax
	syscall
	movq	%rax, %r14
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_10113
	testq	%r14, %r14
	je	.Lhrdbf_10113
	imulq	$160912, %rbp, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %rdx
	je	.Lhrdbf_10115
	movq	hrdbf_wa_tab(%rax), %rax
	testq	%rax, %rax
	je	.Lhrdbf_10115
	cmpq	$31, 8(%rdx)
	jbe	.Lhrdbf_10115
	movzbl	29(%rax), %eax
	subl	$1, %eax
	cmpl	$2, %eax
	ja	.Lhrdbf_10115
	movl	44(%rsp), %esi
	movl	hrdbf_local_CSWTCH.1849(,%rax,4), %eax
	cmpl	$437, %esi
	je	.Lhrdbf_10117
	cmpl	$850, %esi
	je	.Lhrdbf_10118
	cmpl	$1252, %esi
	jne	.Lhrdbf_10115
	movl	$hrdbf_cp437, %edx
	movl	$hrdbf_cp1252, %esi
	cmpl	$437, %eax
	jne	.Lhrdbf_10374
.Lhrdbf_10120:
	testq	%r13, %r13
	je	.Lhrdbf_10115
	movq	24(%rsp), %rax
	movq	%r14, %r8
	movl	32(%rsp), %r9d
	subq	%r13, %r8
	leaq	0(%r13,%rax), %rdi
.Lhrdbf_10121:
	movzbl	0(%r13), %eax
	movq	%r13, %rcx
	movzbl	%al, %r10d
	testb	%al, %al
	js	.Lhrdbf_10122
.Lhrdbf_10125:
	movzwl	%r10w, %eax
.Lhrdbf_10127:
	testl	%r9d, %r9d
	je	.Lhrdbf_10124
.Lhrdbf_10123:
	movb	%al, (%r8,%rcx)
	addq	$1, %rcx
	cmpq	%rcx, %rdi
	je	.Lhrdbf_10375
	movzbl	(%rcx), %eax
	testb	%al, %al
	jns	.Lhrdbf_10123
.Lhrdbf_10122:
	movzwl	-256(%rsi,%rax,2), %r10d
	cmpw	$-1, %r10w
	je	.Lhrdbf_10115
	movl	$128, %eax
	cmpw	$127, %r10w
	jbe	.Lhrdbf_10125
.Lhrdbf_10126:
	cmpw	-256(%rdx,%rax,2), %r10w
	je	.Lhrdbf_10127
	addq	$1, %rax
	cmpq	$256, %rax
	jne	.Lhrdbf_10126
.Lhrdbf_10115:
	movq	24(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r14, %rdi
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_10170
	movl	$.Lhrdbf_C388, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10031:
	imulq	$10057, %rbp, %rdx
	leaq	-1(%rbx), %rsi
	leaq	4(%rsi,%rdx), %rdx
	salq	$4, %rdx
	cmpb	$8, hrdbf_wa_tab+12(%rdx)
	je	.Lhrdbf_10376
	cmpl	$12, %eax
	je	.Lhrdbf_10377
	testl	%eax, %eax
	je	.Lhrdbf_10203
	cmpl	$9, %eax
	je	.Lhrdbf_10203
	cmpl	$5, %eax
	jne	.Lhrdbf_10037
	testq	%r14, %r14
	jns	.Lhrdbf_10108
	movq	0(%r13), %r13
.Lhrdbf_10108:
	movq	8(%rsp), %rsi
	movq	%r13, %xmm0
	movq	%r15, %rdi
	call .Lhrdbf_entry_hrdbf_write_int32_double
.Lhrdbf_10070:
	testl	%eax, %eax
	je	.Lhrdbf_10074
	cmpl	$3, %eax
	je	.Lhrdbf_10037
.Lhrdbf_10266:
	movl	$.Lhrdbf_C395, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10109:
	cmpl	$1, %eax
	jne	.Lhrdbf_10037
.Lhrdbf_10353:
	xorl	%edx, %edx
.Lhrdbf_10354:
	movq	8(%rsp), %rsi
	movq	%r15, %rdi
	call .Lhrdbf_entry_hrdbf_write_memo_ptr
	testl	%eax, %eax
	je	.Lhrdbf_10074
	jmp	.Lhrdbf_10037
.Lhrdbf_10366:
	movq	8(%rsp), %rsi
	movq	%r15, %rdi
	call .Lhrdbf_entry_hrdbf_write_blank
	testl	%eax, %eax
	je	.Lhrdbf_10074
	jmp	.Lhrdbf_10037
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10163:
	movzwl	34254(%r9), %eax
	cmpl	%eax, %r10d
	je	.Lhrdbf_10162
.Lhrdbf_10165:
	addq	$1920, %r9
	cmpq	%r9, %r11
	jne	.Lhrdbf_10167
	jmp	.Lhrdbf_10161
.Lhrdbf_10370:
	addq	$312, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	jmp .Lhrdbf_entry_hrdbf_app_sync_relation
.Lhrdbf_10137:
	imulq	$160912, %rbp, %rax
	cmpl	$3, hrdbf_wa_tab+34020(%rax)
	je	.Lhrdbf_10140
	movl	hrdbf_wa_cur(%rip), %eax
	imulq	$160912, %rax, %rax
	movl	hrdbf_wa_tab+119220(%rax), %edx
	testl	%edx, %edx
	je	.Lhrdbf_10154
.Lhrdbf_10140:
	imulq	$10057, %rbp, %rax
	movq	16(%rsp), %rsi
	leaq	48(%rsp), %rdx
	movq	%rdx, 16(%rsp)
	leaq	4(%rsi,%rax), %r13
	movq	8(%rsp), %rsi
	salq	$4, %r13
	movzwl	hrdbf_wa_tab+14(%r13), %edi
	addq	%r15, %rdi
	call .Lhrdbf_entry_hrdbf_number
	movq	16(%rsp), %rdx
	testl	%eax, %eax
	movl	%eax, %ecx
	jne	.Lhrdbf_10378
	cmpb	$78, %r14b
	jne	.Lhrdbf_10154
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$160912, %r8, %rax
	leaq	hrdbf_wa_tab(%rax), %r14
	movl	hrdbf_wa_tab+119220(%rax), %eax
	testl	%eax, %eax
	je	.Lhrdbf_10154
	movq	%r12, 16(%rsp)
	movq	%r13, %r12
	movl	%ecx, %r13d
	movq	%rbp, 24(%rsp)
	movq	%r15, %rbp
	movq	%r8, %r15
	jmp	.Lhrdbf_10156
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10155:
	imulq	$160912, %r15, %rax
	addl	$1, %r13d
	addq	$1920, %r14
	cmpl	hrdbf_wa_tab+119220(%rax), %r13d
	jnb	.Lhrdbf_10379
.Lhrdbf_10156:
	cmpl	$7, 34352(%r14)
	jne	.Lhrdbf_10155
	movzwl	34254(%r14), %ecx
	leal	-1(%rbx), %eax
	cmpl	%eax, %ecx
	jne	.Lhrdbf_10155
	movzwl	hrdbf_wa_tab+14(%r12), %esi
	movq	8(%rsp), %rdi
	movq	%rdx, 32(%rsp)
	addq	%rbp, %rsi
	call .Lhrdbf_entry_hrdbf_local_nxnum_record
	movq	32(%rsp), %rdx
	testl	%eax, %eax
	jne	.Lhrdbf_10155
	movl	$.Lhrdbf_C393, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10368:
	imulq	$160912, %rbp, %rax
	movq	hrdbf_wa_tab(%rax), %rax
	cmpb	$3, 29(%rax)
	jne	.Lhrdbf_10154
	movl	hrdbf_wa_cur(%rip), %r8d
	imulq	$160912, %r8, %r8
	movl	hrdbf_wa_tab+119220(%r8), %eax
	testl	%eax, %eax
	je	.Lhrdbf_10154
	movq	%rax, %rdi
	addq	$hrdbf_wa_tab+34224, %r8
	xorl	%ecx, %ecx
	movq	%r12, %rsi
	salq	$4, %rdi
	leal	-1(%rbx), %r11d
	subq	%rax, %rdi
	salq	$7, %rdi
	.p2align 4
	.p2align 3
.Lhrdbf_10144:
	movl	1872(%r8), %r12d
	movl	$1, %r9d
	movq	%rcx, 8(%rsp)
	leaq	208(%r8), %rax
	testl	%r12d, %r12d
	cmovne	%r12d, %r9d
	xorl	%edx, %edx
	jmp	.Lhrdbf_10152
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10145:
	cmpl	$8, 128(%r8)
	je	.Lhrdbf_10380
.Lhrdbf_10149:
	addl	$1, %edx
	addq	$208, %rax
	cmpl	%r9d, %edx
	je	.Lhrdbf_10355
.Lhrdbf_10152:
	cmpl	$1, %r12d
	jbe	.Lhrdbf_10145
.Lhrdbf_10147:
	cmpl	$8, 128(%rax)
	movq	%rax, %rcx
	je	.Lhrdbf_10146
	addl	$1, %edx
	addq	$208, %rax
	cmpl	%r9d, %edx
	jne	.Lhrdbf_10147
.Lhrdbf_10355:
	movq	8(%rsp), %rcx
	addq	$1920, %r8
	addq	$1920, %rcx
	cmpq	%rdi, %rcx
	jne	.Lhrdbf_10144
	movq	%rsi, %r12
	jmp	.Lhrdbf_10154
.Lhrdbf_10379:
	movq	16(%rsp), %r12
	movq	24(%rsp), %rbp
	jmp	.Lhrdbf_10154
.Lhrdbf_10044:
	imulq	$10057, %rbp, %rdx
	leaq	-1(%rbx), %rsi
	leaq	4(%rsi,%rdx), %rdx
	salq	$4, %rdx
	movzwl	hrdbf_wa_tab+14(%rdx), %ecx
	movzbl	hrdbf_wa_tab+12(%rdx), %edx
	addq	%r15, %rcx
	cmpq	%rdx, %rax
	cmova	%rdx, %rax
	testq	%rax, %rax
	je	.Lhrdbf_10071
	movq	%rcx, %rsi
	leaq	0(%r13,%rax), %rdi
	subq	%r13, %rsi
.Lhrdbf_10072:
	movzbl	0(%r13), %edx
	movb	%dl, (%rsi,%r13)
	addq	$1, %r13
	cmpq	%r13, %rdi
	jne	.Lhrdbf_10072
	imulq	$10057, %rbp, %rdx
	movq	16(%rsp), %rsi
	leaq	4(%rsi,%rdx), %rdx
	salq	$4, %rdx
	movzbl	hrdbf_wa_tab+12(%rdx), %edx
.Lhrdbf_10071:
	cmpq	%rdx, %rax
	jnb	.Lhrdbf_10074
	imulq	$10057, %rbp, %rdx
	movq	16(%rsp), %rsi
	leaq	4(%rsi,%rdx), %rdx
	salq	$4, %rdx
	addq	$hrdbf_wa_tab, %rdx
.Lhrdbf_10073:
	movb	$32, (%rcx,%rax)
	movzbl	12(%rdx), %esi
	addq	$1, %rax
	cmpq	%rsi, %rax
	jb	.Lhrdbf_10073
	jmp	.Lhrdbf_10074
.Lhrdbf_10201:
	imulq	$10057, %rbp, %rax
	leaq	-1(%rbx), %rsi
	leaq	4(%rsi,%rax), %rax
	salq	$4, %rax
	cmpb	$8, hrdbf_wa_tab+12(%rax)
	jne	.Lhrdbf_10037
	pxor	%xmm2, %xmm2
	movzwl	hrdbf_wa_tab+14(%rax), %edx
	xorl	%eax, %eax
	cvtsi2sdq	%r13, %xmm2
	leaq	(%r15,%rdx), %rsi
	movq	%xmm2, %rdi
.Lhrdbf_10097:
	leal	0(,%rax,8), %ecx
	movq	%rdi, %rdx
	shrq	%cl, %rdx
	movb	%dl, (%rsi,%rax)
	addq	$1, %rax
	cmpq	$8, %rax
	jne	.Lhrdbf_10097
	jmp	.Lhrdbf_10074
.Lhrdbf_10124:
	addq	$1, %rcx
	cmpq	%rcx, %rdi
	je	.Lhrdbf_10381
	movzbl	(%rcx), %eax
	testb	%al, %al
	jns	.Lhrdbf_10124
	jmp	.Lhrdbf_10122
.Lhrdbf_10203:
	movq	8(%rsp), %rsi
	xorl	%ecx, %ecx
	movq	%r13, %rdx
	movq	%r15, %rdi
	call .Lhrdbf_entry_hrdbf_write_int32_scaled
	jmp	.Lhrdbf_10070
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10380:
	movq	%r8, %rcx
.Lhrdbf_10146:
	cmpl	$1, 148(%rcx)
	jne	.Lhrdbf_10149
	cmpb	$5, 156(%rcx)
	jne	.Lhrdbf_10149
	movzwl	30(%rcx), %ecx
	cmpl	%r11d, %ecx
	jne	.Lhrdbf_10149
	movzbl	12(%r13), %r10d
	movzwl	14(%r13), %r14d
	testq	%r10, %r10
	je	.Lhrdbf_10149
	addq	%r14, %r10
	leaq	(%r15,%r14), %rcx
	leaq	(%r15,%r10), %r14
	jmp	.Lhrdbf_10151
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10382:
	addq	$1, %rcx
	cmpq	%rcx, %r14
	je	.Lhrdbf_10149
.Lhrdbf_10151:
	movzbl	(%rcx), %r10d
	cmpb	$-1, hrdbf_es1_ranks+512(%r10)
	jne	.Lhrdbf_10382
	movl	$.Lhrdbf_C392, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10371:
	movl	%r14d, %eax
	pxor	%xmm0, %xmm0
	movzbl	%ah, %eax
	cvtsi2sdq	%r13, %xmm0
	leal	-1(%rax), %edx
	testl	%eax, %eax
	je	.Lhrdbf_10091
	movsd	.Lhrdbf_C0(%rip), %xmm1
	testb	$1, %al
	je	.Lhrdbf_10092
	divsd	%xmm1, %xmm0
	leal	-2(%rax), %edx
	cmpl	$1, %eax
	je	.Lhrdbf_10091
.Lhrdbf_10092:
	subl	$2, %edx
	divsd	%xmm1, %xmm0
	divsd	%xmm1, %xmm0
	cmpl	$-1, %edx
	jne	.Lhrdbf_10092
.Lhrdbf_10091:
	imulq	$10057, %rbp, %rax
	movq	16(%rsp), %rsi
	leaq	4(%rsi,%rax), %rax
	salq	$4, %rax
	cmpb	$8, hrdbf_wa_tab+12(%rax)
	jne	.Lhrdbf_10037
	movzwl	hrdbf_wa_tab+14(%rax), %ecx
	xorl	%edx, %edx
	movq	%xmm0, %rax
	leaq	(%r15,%rcx), %rsi
.Lhrdbf_10093:
	leal	0(,%rdx,8), %ecx
	movq	%rax, %rdi
	shrq	%cl, %rdi
	movb	%dil, (%rsi,%rdx)
	addq	$1, %rdx
	cmpq	$8, %rdx
	jne	.Lhrdbf_10093
	jmp	.Lhrdbf_10074
.Lhrdbf_10376:
	cmpl	$12, %eax
	je	.Lhrdbf_10383
	testl	%eax, %eax
	je	.Lhrdbf_10202
	cmpl	$9, %eax
	je	.Lhrdbf_10202
	cmpl	$5, %eax
	jne	.Lhrdbf_10037
	testq	%r14, %r14
	jns	.Lhrdbf_10104
	movq	0(%r13), %r13
.Lhrdbf_10104:
	movq	8(%rsp), %rsi
	movq	%r13, %xmm0
	movq	%r15, %rdi
	call .Lhrdbf_entry_hrdbf_write_int64_double
	jmp	.Lhrdbf_10070
.Lhrdbf_10200:
	movq	8(%rsp), %rsi
	xorl	%ecx, %ecx
	movq	%r13, %rdx
	movq	%r15, %rdi
	call .Lhrdbf_entry_hrdbf_write_number_scaled
	jmp	.Lhrdbf_10070
.Lhrdbf_10373:
	movl	%r14d, %eax
	movq	8(%rsp), %rsi
	movq	%r13, %rdx
	movq	%r15, %rdi
	movzbl	%ah, %ecx
	call .Lhrdbf_entry_hrdbf_write_number_scaled
	jmp	.Lhrdbf_10070
.Lhrdbf_10365:
	movq	8(%rsp), %rsi
	movl	%r13d, %edx
	movq	%r15, %rdi
	call .Lhrdbf_entry_hrdbf_write_date
	jmp	.Lhrdbf_10070
.Lhrdbf_10377:
	movl	%r14d, %eax
	movq	8(%rsp), %rsi
	movq	%r13, %rdx
	movq	%r15, %rdi
	movzbl	%ah, %ecx
	call .Lhrdbf_entry_hrdbf_write_int32_scaled
	jmp	.Lhrdbf_10070
.Lhrdbf_10202:
	movq	8(%rsp), %rsi
	xorl	%ecx, %ecx
	movq	%r13, %rdx
	movq	%r15, %rdi
	call .Lhrdbf_entry_hrdbf_write_int64_scaled
	jmp	.Lhrdbf_10070
.Lhrdbf_10375:
	movq	24(%rsp), %r13
	movq	%r14, %rsi
	movq	%r12, %rdi
	leaq	48(%rsp), %rcx
	movq	%r13, %rdx
	call .Lhrdbf_entry_hrdbf_file_write_memo
	xorl	%edx, %edx
	movq	%r14, %rdi
	movq	%r13, %rsi
	movl	%eax, %r8d
	movl	$11, %eax
	syscall
	testq	%rax, %rax
	js	.Lhrdbf_10170
.Lhrdbf_10171:
	cmpl	$6, %r8d
	je	.Lhrdbf_10384
	testl	%r8d, %r8d
	jne	.Lhrdbf_10385
	movl	48(%rsp), %edx
	jmp	.Lhrdbf_10354
.Lhrdbf_10113:
	movl	$.Lhrdbf_C387, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_10111:
	movq	24(%rsp), %rdx
	leaq	48(%rsp), %rcx
	movq	%r13, %rsi
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_file_write_memo
	movl	%eax, %r8d
	jmp	.Lhrdbf_10171
.Lhrdbf_10383:
	movl	%r14d, %eax
	movq	8(%rsp), %rsi
	movq	%r13, %rdx
	movq	%r15, %rdi
	movzbl	%ah, %ecx
	call .Lhrdbf_entry_hrdbf_write_int64_scaled
	jmp	.Lhrdbf_10070
.Lhrdbf_10086:
	movabs	$737869762948382065, %rax
	movq	%rcx, %rdi
	shrq	$4, %rdi
	mulq	%rdi
	leaq	(%rdx,%rdx,4), %rax
	movq	%rdx, %rdi
	movabs	$-3689348814741910323, %rdx
	leaq	(%rax,%rax,4), %rax
	salq	$4, %rax
	subq	%rax, %rcx
	leaq	-457(%rsi), %rax
	mulq	%rdx
	movq	%rdx, %rax
	shrq	$2, %rax
	jmp	.Lhrdbf_10087
.Lhrdbf_10381:
	movl	$1, %r9d
	jmp	.Lhrdbf_10121
.Lhrdbf_10027:
	movl	$.Lhrdbf_C385, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_10360:
	movl	$.Lhrdbf_C136, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_10359:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
.Lhrdbf_10025:
	movl	$.Lhrdbf_C384, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_10361:
	movl	$.Lhrdbf_C285, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_10378:
	movl	$.Lhrdbf_C391, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_10159:
	movl	$.Lhrdbf_C396, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_10374:
	movl	$hrdbf_cp850, %edx
	cmpl	$850, %eax
	je	.Lhrdbf_10120
	movq	%rsi, %rdx
	cmpl	$1252, %eax
	je	.Lhrdbf_10120
	jmp	.Lhrdbf_10115
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10118:
	cmpl	$437, %eax
	je	.Lhrdbf_10191
	movl	$hrdbf_cp850, %edx
	movq	%rdx, %rsi
	cmpl	$850, %eax
	je	.Lhrdbf_10120
	movl	$hrdbf_cp1252, %edx
	cmpl	$1252, %eax
	je	.Lhrdbf_10120
	jmp	.Lhrdbf_10115
.Lhrdbf_10385:
	movl	$.Lhrdbf_C390, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_10384:
	movl	$.Lhrdbf_C389, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_10191:
	movl	$hrdbf_cp437, %edx
	movl	$hrdbf_cp850, %esi
	jmp	.Lhrdbf_10120
.Lhrdbf_10117:
	cmpl	$437, %eax
	je	.Lhrdbf_10197
	movl	$hrdbf_cp850, %edx
	movl	$hrdbf_cp437, %esi
	cmpl	$850, %eax
	je	.Lhrdbf_10120
	cmpl	$1252, %eax
	jne	.Lhrdbf_10115
	movl	$hrdbf_cp1252, %edx
	jmp	.Lhrdbf_10120
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10055:
	testq	%rax, %rax
	je	.Lhrdbf_10063
	leaq	48(%rsp), %rdx
	movzbl	0(%r13), %r9d
	xorl	%r11d, %r11d
	leaq	0(%r13,%rax), %r10
	subq	%r13, %rdx
	movq	%rdx, %r14
.Lhrdbf_10064:
	movzbl	%r9b, %edx
	testb	%r9b, %r9b
	js	.Lhrdbf_10185
	movzbl	%r9b, %r8d
	movq	%r13, %rsi
.Lhrdbf_10057:
	movzwl	%r8w, %edx
.Lhrdbf_10059:
	testl	%r11d, %r11d
	je	.Lhrdbf_10061
.Lhrdbf_10065:
	movb	%dl, (%r14,%rsi)
	addq	$1, %rsi
	cmpq	%r10, %rsi
	je	.Lhrdbf_10063
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jns	.Lhrdbf_10065
.Lhrdbf_10056:
	movzwl	-256(%rdi,%rdx,2), %r8d
	cmpw	$-1, %r8w
	je	.Lhrdbf_10266
	movl	$128, %edx
	cmpw	$127, %r8w
	ja	.Lhrdbf_10058
	jmp	.Lhrdbf_10057
	.p2align 5
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10060:
	addq	$1, %rdx
	cmpq	$256, %rdx
	je	.Lhrdbf_10266
.Lhrdbf_10058:
	cmpw	-256(%rcx,%rdx,2), %r8w
	jne	.Lhrdbf_10060
	jmp	.Lhrdbf_10059
.Lhrdbf_10061:
	addq	$1, %rsi
	cmpq	%r10, %rsi
	je	.Lhrdbf_10187
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jns	.Lhrdbf_10061
	jmp	.Lhrdbf_10056
.Lhrdbf_10185:
	movq	%r13, %rsi
	jmp	.Lhrdbf_10056
.Lhrdbf_10372:
	movl	$hrdbf_cp850, %ecx
	movl	$hrdbf_cp1252, %edi
	jmp	.Lhrdbf_10050
.Lhrdbf_10180:
	movl	$hrdbf_cp437, %ecx
	movl	$hrdbf_cp1252, %edi
	jmp	.Lhrdbf_10050
.Lhrdbf_10048:
	cmpl	$437, %edx
	je	.Lhrdbf_10179
	cmpl	$850, %edx
	je	.Lhrdbf_10386
	cmpl	$1252, %edx
	jne	.Lhrdbf_10266
	movl	$hrdbf_cp1252, %ecx
	movl	$hrdbf_cp850, %edi
	jmp	.Lhrdbf_10050
.Lhrdbf_10047:
	cmpl	$437, %edx
	je	.Lhrdbf_10181
	cmpl	$850, %edx
	je	.Lhrdbf_10182
	cmpl	$1252, %edx
	jne	.Lhrdbf_10266
	movl	$hrdbf_cp1252, %ecx
	movl	$hrdbf_cp437, %edi
	jmp	.Lhrdbf_10050
.Lhrdbf_10386:
	movl	$hrdbf_cp850, %ecx
	movq	%rcx, %rdi
	jmp	.Lhrdbf_10050
.Lhrdbf_10179:
	movl	$hrdbf_cp437, %ecx
	movl	$hrdbf_cp850, %edi
	jmp	.Lhrdbf_10050
.Lhrdbf_10182:
	movl	$hrdbf_cp850, %ecx
	movl	$hrdbf_cp437, %edi
	jmp	.Lhrdbf_10050
.Lhrdbf_10181:
	movl	$hrdbf_cp437, %ecx
	movq	%rcx, %rdi
	jmp	.Lhrdbf_10050
.Lhrdbf_10170:
	call .Lhrdbf_entry_hrdbf_transfer_release.part.0
.Lhrdbf_10197:
	movl	$hrdbf_cp437, %edx
	movq	%rdx, %rsi
	jmp	.Lhrdbf_10120
.Lhrdbf_10187:
	movl	$1, %r11d
	jmp	.Lhrdbf_10064
	.size	hrdbf_app_fieldput, .-hrdbf_app_fieldput
	.section	.rodata
	.align 8
.Lhrdbf_C397:
	.byte 104,98,99,58,32,68,66,70,32,100,101,108,101,116,101,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_delete
	.type	hrdbf_app_delete, @function
hrdbf_app_delete:
.Lhrdbf_entry_hrdbf_app_delete:
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	call .Lhrdbf_entry_hrdbf_app_require_flag_writable
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$160912, %rbx, %rbx
	movq	hrdbf_wa_tab+24(%rbx), %rbp
	movl	hrdbf_wa_tab+16(%rbx), %eax
	addq	$hrdbf_wa_tab, %rbx
	cmpq	%rbp, %rax
	jnb	.Lhrdbf_10396
.Lhrdbf_10387:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10396:
	call .Lhrdbf_entry_hrdbf_app_guard_record_layout
	movzwl	34(%rbx), %eax
	subq	$1, %rbp
	movq	%rbx, %rdi
	imulq	%rax, %rbp
	movzwl	32(%rbx), %eax
	addq	32960(%rbx), %rbp
	movb	$42, 0(%rbp,%rax)
	movq	24(%rbx), %rsi
	call .Lhrdbf_entry_hrdbf_file_write_record
	testl	%eax, %eax
	jne	.Lhrdbf_10397
	call .Lhrdbf_entry_hrdbf_app_deleted_filter
	testl	%eax, %eax
	je	.Lhrdbf_10387
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	jmp .Lhrdbf_entry_hrdbf_app_rebuild_index
.Lhrdbf_10397:
	movl	$.Lhrdbf_C397, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_delete, .-hrdbf_app_delete
	.section	.rodata
	.align 8
.Lhrdbf_C398:
	.byte 104,98,99,58,32,68,66,70,32,114,101,99,97,108,108,32,99,111,109,109,105,116,32,102,97,105,108,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_recall
	.type	hrdbf_app_recall, @function
hrdbf_app_recall:
.Lhrdbf_entry_hrdbf_app_recall:
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	call .Lhrdbf_entry_hrdbf_app_require_flag_writable
	movl	hrdbf_wa_cur(%rip), %ebx
	imulq	$160912, %rbx, %rbx
	movq	hrdbf_wa_tab+24(%rbx), %rbp
	movl	hrdbf_wa_tab+16(%rbx), %eax
	addq	$hrdbf_wa_tab, %rbx
	cmpq	%rbp, %rax
	jnb	.Lhrdbf_10407
.Lhrdbf_10398:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10407:
	call .Lhrdbf_entry_hrdbf_app_guard_record_layout
	movzwl	34(%rbx), %eax
	subq	$1, %rbp
	movq	%rbx, %rdi
	imulq	%rax, %rbp
	movzwl	32(%rbx), %eax
	addq	32960(%rbx), %rbp
	movb	$32, 0(%rbp,%rax)
	movq	24(%rbx), %rsi
	call .Lhrdbf_entry_hrdbf_file_write_record
	testl	%eax, %eax
	jne	.Lhrdbf_10408
	call .Lhrdbf_entry_hrdbf_app_deleted_filter
	testl	%eax, %eax
	je	.Lhrdbf_10398
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	jmp .Lhrdbf_entry_hrdbf_app_rebuild_index
.Lhrdbf_10408:
	movl	$.Lhrdbf_C398, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_recall, .-hrdbf_app_recall
	.p2align 4
	.globl	hrdbf_app_commit
	.type	hrdbf_app_commit, @function
hrdbf_app_commit:
.Lhrdbf_entry_hrdbf_app_commit:
	movl	hrdbf_callback_mode(%rip), %edx
	testl	%edx, %edx
	jne	.Lhrdbf_10414
	movl	$1, %edi
	jmp .Lhrdbf_entry_hrdbf_app_commit_current
.Lhrdbf_10414:
	pushq	%rax
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_commit, .-hrdbf_app_commit
	.p2align 4
	.globl	hrdbf_app_commit_all
	.type	hrdbf_app_commit_all, @function
hrdbf_app_commit_all:
.Lhrdbf_entry_hrdbf_app_commit_all:
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movl	hrdbf_callback_mode(%rip), %ebx
	movl	hrdbf_wa_cur(%rip), %ebp
	testl	%ebx, %ebx
	jne	.Lhrdbf_10422
	.p2align 4
	.p2align 3
.Lhrdbf_10416:
	movl	%ebx, hrdbf_wa_cur(%rip)
	xorl	%edi, %edi
	addl	$1, %ebx
	call .Lhrdbf_entry_hrdbf_app_commit_current
	cmpl	$8, %ebx
	jne	.Lhrdbf_10416
	movl	%ebp, hrdbf_wa_cur(%rip)
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_10422:
	call .Lhrdbf_entry_hrdbf_app_no_callback.part.0
	.size	hrdbf_app_commit_all, .-hrdbf_app_commit_all
	.section	.rodata
	.align 8
.Lhrdbf_C399:
	.byte 104,98,99,58,32,68,66,70,32,101,120,112,111,114,116,32,102,97,105,108,101,100,32,97,110,100,32,116,104,101,32,105,110,99,111,109,112,108,101,116,101,32,110,101,119,32,112,97,116,104,32,99,111,117,108,100,32,110,111,116,32,98,101,32,114,101,109,111,118,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_copy_snapshot
	.type	hrdbf_app_copy_snapshot, @function
hrdbf_app_copy_snapshot:
.Lhrdbf_entry_hrdbf_app_copy_snapshot:
	movl	hrdbf_callback_mode(%rip), %r8d
	testl	%r8d, %r8d
	jne	.Lhrdbf_10477
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8728, %rsp
	movl	hrdbf_wa_cur(%rip), %r13d
	imulq	$160912, %r13, %rax
	cmpb	$0, hrdbf_wa_tab+40(%rax)
	leaq	hrdbf_wa_tab(%rax), %r12
	je	.Lhrdbf_10426
	movq	32960(%r12), %rax
	testq	%rax, %rax
	je	.Lhrdbf_10426
	movl	156356(%r12), %ecx
	testl	%ecx, %ecx
	jne	.Lhrdbf_10426
	cmpb	$3, (%rax)
	movq	%rdi, %r15
	movq	%rsi, %rbx
	movl	%edx, %ebp
	jne	.Lhrdbf_10427
	cmpb	$1, 28(%rax)
	jbe	.Lhrdbf_10478
.Lhrdbf_10427:
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_transfer_memo_profile
	testl	%eax, %eax
	je	.Lhrdbf_10426
.Lhrdbf_10428:
	leaq	-5(%rbx), %rax
	cmpq	$4090, %rax
	ja	.Lhrdbf_10426
	cmpb	$46, -4(%r15,%rbx)
	leaq	-4(%rbx), %r14
	jne	.Lhrdbf_10426
	movzbl	-3(%r15,%rbx), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$68, %al
	jne	.Lhrdbf_10426
	movzbl	-2(%r15,%rbx), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$66, %al
	jne	.Lhrdbf_10426
	movzbl	-1(%r15,%rbx), %eax
	leal	-97(%rax), %ecx
	leal	-32(%rax), %edx
	cmpb	$26, %cl
	cmovb	%edx, %eax
	cmpb	$70, %al
	jne	.Lhrdbf_10426
	xorl	%eax, %eax
	.p2align 5
	.p2align 4
	.p2align 3
.Lhrdbf_10432:
	movzbl	(%r15,%rax), %edx
	testb	%dl, %dl
	je	.Lhrdbf_10426
	movb	%dl, 528(%rsp,%rax)
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.Lhrdbf_10432
	imulq	$160912, %r13, %rax
	movb	$0, 528(%rsp,%rbx)
	movzwl	hrdbf_wa_tab+34(%rax), %ecx
	movl	hrdbf_wa_tab+16(%rax), %edx
	movzwl	hrdbf_wa_tab+32(%rax), %edi
	addq	$hrdbf_wa_tab, %rax
	imulq	%rcx, %rdx
	movq	32968(%rax), %rax
	movl	$1073741823, %ecx
	addq	%rdi, %rdx
	cmpq	%rcx, %rax
	cmova	%rcx, %rax
	cmpq	%rdx, %rax
	jb	.Lhrdbf_10426
	cmpw	$32, %di
	jbe	.Lhrdbf_10426
	leaq	1(%rdx), %rax
	movq	%rax, 8(%rsp)
	testl	%ebp, %ebp
	je	.Lhrdbf_10434
	leaq	1(%rdi), %rax
	movq	%rax, 8(%rsp)
.Lhrdbf_10434:
	movl	$9, %r15d
	movq	8(%rsp), %rsi
	xorl	%r9d, %r9d
	xorl	%edi, %edi
	movl	$34, %r10d
	orq	$-1, %r8
	movq	%r15, %rax
	movl	$3, %edx
	syscall
	movq	%rax, %r15
	leaq	4095(%rax), %rax
	cmpq	$4094, %rax
	jbe	.Lhrdbf_10426
	testq	%r15, %r15
	je	.Lhrdbf_10426
	movq	%rsi, %rcx
	xorl	%eax, %eax
	subq	$1, %rcx
	je	.Lhrdbf_10438
	imulq	$160912, %r13, %rdx
	addq	$hrdbf_wa_tab, %rdx
.Lhrdbf_10435:
	movq	32960(%rdx), %rsi
	movzbl	(%rsi,%rax), %esi
	movb	%sil, (%r15,%rax)
	addq	$1, %rax
	cmpq	%rax, %rcx
	jne	.Lhrdbf_10435
.Lhrdbf_10438:
	testl	%ebp, %ebp
	je	.Lhrdbf_10437
	xorl	%eax, %eax
	movl	%eax, 4(%r15)
.Lhrdbf_10437:
	imulq	$160912, %r13, %r13
	movb	$0, 28(%r15)
	movb	$26, (%r15,%rcx)
	cmpq	$0, hrdbf_wa_tab+48(%r13)
	je	.Lhrdbf_10439
	leaq	16(%rsp), %rdx
	movl	$64, %ecx
	xorl	%eax, %eax
	movq	32976(%r12), %rsi
	movq	%rdx, %rdi
	movq	32984(%r12), %r8
	leaq	4624(%rsp), %r12
	rep stosq
.Lhrdbf_10440:
	movzbl	528(%rsp,%rax), %ecx
	movb	%cl, (%r12,%rax)
	addq	$1, %rax
	cmpq	%r14, %rax
	jb	.Lhrdbf_10440
	movb	$46, 4624(%rsp,%r14)
	cmpb	$-11, (%r15)
	je	.Lhrdbf_10479
	movl	$7627364, 4621(%rsp,%rbx)
	testl	%ebp, %ebp
	je	.Lhrdbf_10454
	movb	$1, 16(%rsp)
	movb	$2, 21(%rsp)
.Lhrdbf_10443:
	movl	$512, %r8d
	movq	%rdx, %rsi
.Lhrdbf_10454:
	movq	%r8, %rdx
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_app_create_new
	movl	%eax, %r8d
	cmpl	$1, %eax
	je	.Lhrdbf_10480
.Lhrdbf_10448:
	movq	8(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r15, %rdi
	syscall
	cmpl	$-1, %r8d
	je	.Lhrdbf_10447
.Lhrdbf_10446:
	xorl	%eax, %eax
	subl	$1, %r8d
	sete	%al
	jmp	.Lhrdbf_10423
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10426:
	xorl	%eax, %eax
.Lhrdbf_10423:
	addq	$8728, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10477:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10478:
	cmpq	$0, 48(%r12)
	jne	.Lhrdbf_10427
	jmp	.Lhrdbf_10428
.Lhrdbf_10479:
	movl	$7630950, 4621(%rsp,%rbx)
	testl	%ebp, %ebp
	je	.Lhrdbf_10454
	movb	$8, 19(%rsp)
	movb	$64, 23(%rsp)
	jmp	.Lhrdbf_10443
.Lhrdbf_10439:
	movq	8(%rsp), %rdx
	movq	%r15, %rsi
	leaq	528(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_app_create_new
	movl	%eax, %r8d
	jmp	.Lhrdbf_10448
.Lhrdbf_10480:
	movq	8(%rsp), %rdx
	movq	%r15, %rsi
	leaq	528(%rsp), %rdi
	call .Lhrdbf_entry_hrdbf_app_create_new
	movl	%eax, %r8d
	cmpl	$1, %eax
	je	.Lhrdbf_10481
	xorl	%edx, %edx
	movl	$87, %eax
	movq	%r12, %rdi
	movq	%rdx, %rsi
	syscall
	testq	%rax, %rax
	jns	.Lhrdbf_10448
	movl	$11, %eax
	movq	%r15, %rdi
	movq	8(%rsp), %rsi
	syscall
.Lhrdbf_10447:
	xorl	%edx, %edx
	jmp	.Lhrdbf_10449
.Lhrdbf_10450:
	addq	$1, %rdx
.Lhrdbf_10449:
	cmpb	$0, .Lhrdbf_C399(%rdx)
	jne	.Lhrdbf_10450
	movl	$1, %eax
	movl	$2, %edi
	movl	$.Lhrdbf_C399, %esi
	syscall
	orl	$-1, %r8d
	jmp	.Lhrdbf_10446
.Lhrdbf_10481:
	movq	8(%rsp), %rsi
	movl	$11, %eax
	xorl	%edx, %edx
	movq	%r15, %rdi
	syscall
	jmp	.Lhrdbf_10446
	.size	hrdbf_app_copy_snapshot, .-hrdbf_app_copy_snapshot
	.section	.rodata
	.align 8
.Lhrdbf_C402:
	.byte 104,98,99,58,32,67,79,80,89,32,84,79,32,68,69,76,73,77,73,84,69,68,32,114,101,106,101,99,116,101,100,32,40,114,101,113,117,105,114,101,115,32,115,117,112,112,111,114,116,101,100,32,101,120,99,108,117,115,105,118,101,32,68,66,70,32,118,105,101,119,32,97,110,100,32,110,101,119,32,67,83,86,47,84,88,84,32,112,97,116,104,41,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_export_csv
	.type	hrdbf_app_export_csv, @function
hrdbf_app_export_csv:
.Lhrdbf_entry_hrdbf_app_export_csv:
	pushq	%rbx
	xorl	%r8d, %r8d
	xorl	%ecx, %ecx
	movl	%edx, %ebx
	call .Lhrdbf_entry_hrdbf_app_export_text_impl
	testb	$1, %al
	jne	.Lhrdbf_10482
	testl	%ebx, %ebx
	jne	.Lhrdbf_10491
.Lhrdbf_10482:
	popq	%rbx
	ret
.Lhrdbf_10491:
	movl	$.Lhrdbf_C402, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_export_csv, .-hrdbf_app_export_csv
	.section	.rodata
	.align 8
.Lhrdbf_C403:
	.byte 104,98,99,58,32,67,79,80,89,32,84,79,32,83,68,70,32,114,101,106,101,99,116,101,100,32,40,114,101,113,117,105,114,101,115,32,115,117,112,112,111,114,116,101,100,32,101,120,99,108,117,115,105,118,101,32,68,66,70,32,118,105,101,119,32,97,110,100,32,110,101,119,32,83,68,70,47,84,88,84,32,112,97,116,104,41,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_export_sdf
	.type	hrdbf_app_export_sdf, @function
hrdbf_app_export_sdf:
.Lhrdbf_entry_hrdbf_app_export_sdf:
	pushq	%rbx
	xorl	%r8d, %r8d
	movl	$1, %ecx
	movl	%edx, %ebx
	call .Lhrdbf_entry_hrdbf_app_export_text_impl
	testb	$1, %al
	jne	.Lhrdbf_10492
	testl	%ebx, %ebx
	jne	.Lhrdbf_10501
.Lhrdbf_10492:
	popq	%rbx
	ret
.Lhrdbf_10501:
	movl	$.Lhrdbf_C403, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_export_sdf, .-hrdbf_app_export_sdf
	.section	.rodata
	.align 8
.Lhrdbf_C404:
	.byte 104,98,99,58,32,115,99,111,112,101,100,32,67,79,80,89,32,84,79,32,114,101,106,101,99,116,101,100,32,40,105,110,118,97,108,105,100,32,102,105,101,108,100,115,44,32,115,99,111,112,101,44,32,112,97,116,104,32,111,114,32,118,105,101,119,41,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_export_text_scope
	.type	hrdbf_app_export_text_scope, @function
hrdbf_app_export_text_scope:
.Lhrdbf_entry_hrdbf_app_export_text_scope:
	subq	$8, %rsp
	testq	%rdx, %rdx
	je	.Lhrdbf_10503
	movl	48(%rdx), %ecx
	movq	%rdx, %r8
	movl	$1, %edx
	call .Lhrdbf_entry_hrdbf_app_export_text_impl
	testq	%rax, %rax
	je	.Lhrdbf_10503
	movl	$1, %eax
	addq	$8, %rsp
	ret
.Lhrdbf_10503:
	movl	$.Lhrdbf_C404, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_export_text_scope, .-hrdbf_app_export_text_scope
	.section	.rodata
	.align 8
.Lhrdbf_C405:
	.byte 104,98,99,58,32,65,80,80,69,78,68,32,70,82,79,77,32,114,101,106,101,99,116,101,100,32,40,114,101,113,117,105,114,101,115,32,99,111,109,112,97,116,105,98,108,101,32,68,66,70,32,119,105,116,104,32,101,120,99,108,117,115,105,118,101,32,100,101,115,116,105,110,97,116,105,111,110,32,97,110,100,32,109,97,105,110,116,97,105,110,101,100,32,105,110,100,101,120,101,115,41,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_append_from
	.type	hrdbf_app_append_from, @function
hrdbf_app_append_from:
.Lhrdbf_entry_hrdbf_app_append_from:
	pushq	%rbx
	movl	%edx, %ebx
	call .Lhrdbf_entry_hrdbf_app_append_from_impl
	testb	$1, %al
	jne	.Lhrdbf_10512
	testl	%ebx, %ebx
	jne	.Lhrdbf_10521
.Lhrdbf_10512:
	popq	%rbx
	ret
.Lhrdbf_10521:
	movl	$.Lhrdbf_C405, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_append_from, .-hrdbf_app_append_from
	.section	.rodata
	.align 8
.Lhrdbf_C406:
	.byte 104,98,99,58,32,65,80,80,69,78,68,32,70,82,79,77,32,68,69,76,73,77,73,84,69,68,32,114,101,106,101,99,116,101,100,32,40,114,101,113,117,105,114,101,115,32,118,97,108,105,100,32,67,83,86,47,84,88,84,32,97,110,100,32,115,117,112,112,111,114,116,101,100,32,101,120,99,108,117,115,105,118,101,32,117,110,105,110,100,101,120,101,100,32,68,66,70,41,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_import_csv
	.type	hrdbf_app_import_csv, @function
hrdbf_app_import_csv:
.Lhrdbf_entry_hrdbf_app_import_csv:
	pushq	%rbx
	xorl	%r8d, %r8d
	xorl	%ecx, %ecx
	movl	%edx, %ebx
	call .Lhrdbf_entry_hrdbf_app_import_text_impl
	testb	$1, %al
	jne	.Lhrdbf_10522
	testl	%ebx, %ebx
	jne	.Lhrdbf_10531
.Lhrdbf_10522:
	popq	%rbx
	ret
.Lhrdbf_10531:
	movl	$.Lhrdbf_C406, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_import_csv, .-hrdbf_app_import_csv
	.section	.rodata
	.align 8
.Lhrdbf_C407:
	.byte 104,98,99,58,32,65,80,80,69,78,68,32,70,82,79,77,32,83,68,70,32,114,101,106,101,99,116,101,100,32,40,114,101,113,117,105,114,101,115,32,118,97,108,105,100,32,83,68,70,47,84,88,84,32,97,110,100,32,115,117,112,112,111,114,116,101,100,32,101,120,99,108,117,115,105,118,101,32,117,110,105,110,100,101,120,101,100,32,68,66,70,41,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_import_sdf
	.type	hrdbf_app_import_sdf, @function
hrdbf_app_import_sdf:
.Lhrdbf_entry_hrdbf_app_import_sdf:
	pushq	%rbx
	xorl	%r8d, %r8d
	movl	$1, %ecx
	movl	%edx, %ebx
	call .Lhrdbf_entry_hrdbf_app_import_text_impl
	testb	$1, %al
	jne	.Lhrdbf_10532
	testl	%ebx, %ebx
	jne	.Lhrdbf_10541
.Lhrdbf_10532:
	popq	%rbx
	ret
.Lhrdbf_10541:
	movl	$.Lhrdbf_C407, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_import_sdf, .-hrdbf_app_import_sdf
	.section	.rodata
	.align 8
.Lhrdbf_C408:
	.byte 104,98,99,58,32,115,99,111,112,101,100,32,65,80,80,69,78,68,32,70,82,79,77,32,114,101,106,101,99,116,101,100,32,40,105,110,118,97,108,105,100,32,102,105,101,108,100,115,44,32,115,99,111,112,101,44,32,105,110,112,117,116,32,111,114,32,100,101,115,116,105,110,97,116,105,111,110,41,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_import_text_scope
	.type	hrdbf_app_import_text_scope, @function
hrdbf_app_import_text_scope:
.Lhrdbf_entry_hrdbf_app_import_text_scope:
	subq	$8, %rsp
	testq	%rdx, %rdx
	je	.Lhrdbf_10543
	movl	48(%rdx), %ecx
	movq	%rdx, %r8
	movl	$1, %edx
	call .Lhrdbf_entry_hrdbf_app_import_text_impl
	testq	%rax, %rax
	je	.Lhrdbf_10543
	movl	$1, %eax
	addq	$8, %rsp
	ret
.Lhrdbf_10543:
	movl	$.Lhrdbf_C408, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_import_text_scope, .-hrdbf_app_import_text_scope
	.section	.rodata
	.align 8
.Lhrdbf_C409:
	.byte 104,98,99,58,32,83,79,82,84,32,84,79,32,114,101,106,101,99,116,101,100,32,40,115,117,112,112,111,114,116,101,100,32,101,120,99,108,117,115,105,118,101,32,68,66,70,32,118,105,101,119,44,32,102,105,101,108,100,32,107,101,121,115,32,97,110,100,32,110,101,119,32,68,66,70,32,112,97,116,104,32,114,101,113,117,105,114,101,100,41,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_sort_to
	.type	hrdbf_app_sort_to, @function
hrdbf_app_sort_to:
.Lhrdbf_entry_hrdbf_app_sort_to:
	pushq	%rbx
	movl	%r8d, %ebx
	xorl	%r8d, %r8d
	call .Lhrdbf_entry_hrdbf_sort_total_impl
	testb	$1, %al
	jne	.Lhrdbf_10552
	testl	%ebx, %ebx
	jne	.Lhrdbf_10561
.Lhrdbf_10552:
	popq	%rbx
	ret
.Lhrdbf_10561:
	movl	$.Lhrdbf_C409, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_sort_to, .-hrdbf_app_sort_to
	.section	.rodata
	.align 8
.Lhrdbf_C410:
	.byte 104,98,99,58,32,84,79,84,65,76,32,84,79,32,114,101,106,101,99,116,101,100,32,40,115,117,112,112,111,114,116,101,100,32,101,120,99,108,117,115,105,118,101,32,68,66,70,32,118,105,101,119,44,32,107,101,121,32,97,110,100,32,110,117,109,101,114,105,99,32,70,73,69,76,68,83,44,32,110,111,110,45,111,118,101,114,102,108,111,119,105,110,103,32,115,117,109,32,97,110,100,32,110,101,119,32,68,66,70,32,112,97,116,104,32,114,101,113,117,105,114,101,100,41,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_total_to
	.type	hrdbf_app_total_to, @function
hrdbf_app_total_to:
.Lhrdbf_entry_hrdbf_app_total_to:
	pushq	%rbx
	movl	%r8d, %ebx
	movl	$1, %r8d
	call .Lhrdbf_entry_hrdbf_sort_total_impl
	testb	$1, %al
	jne	.Lhrdbf_10562
	testl	%ebx, %ebx
	jne	.Lhrdbf_10571
.Lhrdbf_10562:
	popq	%rbx
	ret
.Lhrdbf_10571:
	movl	$.Lhrdbf_C410, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_total_to, .-hrdbf_app_total_to
	.p2align 4
	.globl	hrdbf_app_pack
	.type	hrdbf_app_pack, @function
hrdbf_app_pack:
.Lhrdbf_entry_hrdbf_app_pack:
	xorl	%edi, %edi
	jmp .Lhrdbf_entry_hrdbf_app_compact
	.size	hrdbf_app_pack, .-hrdbf_app_pack
	.p2align 4
	.globl	hrdbf_app_zap
	.type	hrdbf_app_zap, @function
hrdbf_app_zap:
.Lhrdbf_entry_hrdbf_app_zap:
	movl	$1, %edi
	jmp .Lhrdbf_entry_hrdbf_app_compact
	.size	hrdbf_app_zap, .-hrdbf_app_zap
	.p2align 4
	.globl	hrdbf_app_reindex
	.type	hrdbf_app_reindex, @function
hrdbf_app_reindex:
.Lhrdbf_entry_hrdbf_app_reindex:
	subq	$8, %rsp
	call .Lhrdbf_entry_hrdbf_app_maintenance_guard
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$160912, %rdi, %rdi
	addq	$hrdbf_wa_tab, %rdi
	call .Lhrdbf_entry_hrdbf_app_maintenance_rebuild
	addq	$8, %rsp
	jmp .Lhrdbf_entry_hrdbf_app_maintenance_publish
	.size	hrdbf_app_reindex, .-hrdbf_app_reindex
	.p2align 4
	.globl	hrdbf_app_set_name
	.type	hrdbf_app_set_name, @function
hrdbf_app_set_name:
.Lhrdbf_entry_hrdbf_app_set_name:
	pushq	%r13
	movq	%rsi, %r13
	pushq	%r12
	movq	%rdi, %r12
	pushq	%rbp
	movq	%rcx, %rbp
	pushq	%rbx
	movq	%rdx, %rbx
	subq	$8, %rsp
	call .Lhrdbf_entry_hrdbf_app_require_writable
	movl	hrdbf_wa_cur(%rip), %esi
	imulq	$160912, %rsi, %rsi
	movzwl	hrdbf_wa_tab+36(%rsi), %r9d
	testw	%r9w, %r9w
	je	.Lhrdbf_10577
	addq	$hrdbf_wa_tab+64, %rsi
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.Lhrdbf_10587:
	xorl	%eax, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_10578:
	cmpb	$0, (%rsi,%rax)
	je	.Lhrdbf_10599
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_10578
	cmpq	$11, %r13
	je	.Lhrdbf_10598
.Lhrdbf_10579:
	addl	$1, %r10d
	addq	$16, %rsi
	cmpl	%r9d, %r10d
	jne	.Lhrdbf_10587
.Lhrdbf_10577:
	movq	%r13, %rsi
	movq	%r12, %rdi
	call .Lhrdbf_entry_hrdbf_app_field_missing
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10599:
	cmpq	%rax, %r13
	jne	.Lhrdbf_10579
	testq	%r13, %r13
	je	.Lhrdbf_10582
.Lhrdbf_10598:
	xorl	%ecx, %ecx
	jmp	.Lhrdbf_10586
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10600:
	addq	$1, %rcx
	cmpq	%rcx, %r13
	je	.Lhrdbf_10582
.Lhrdbf_10586:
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
	je	.Lhrdbf_10600
	cmpq	%rcx, %r13
	jne	.Lhrdbf_10579
.Lhrdbf_10582:
	addq	$8, %rsp
	movq	%rbp, %rdx
	leal	1(%r10), %edi
	movq	%rbx, %rsi
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	jmp .Lhrdbf_entry_hrdbf_app_fieldput
	.size	hrdbf_app_set_name, .-hrdbf_app_set_name
	.p2align 4
	.globl	hrdbf_app_append
	.type	hrdbf_app_append, @function
hrdbf_app_append:
.Lhrdbf_entry_hrdbf_app_append:
	xorl	%edi, %edi
	jmp .Lhrdbf_entry_hrdbf_app_append_impl
	.size	hrdbf_app_append, .-hrdbf_app_append
	.p2align 4
	.globl	hrdbf_app_try_append
	.type	hrdbf_app_try_append, @function
hrdbf_app_try_append:
.Lhrdbf_entry_hrdbf_app_try_append:
	subq	$8, %rsp
	movl	$1, %edi
	call .Lhrdbf_entry_hrdbf_app_append_impl
	testq	%rax, %rax
	setne	%al
	addq	$8, %rsp
	movzbl	%al, %eax
	ret
	.size	hrdbf_app_try_append, .-hrdbf_app_try_append
	.section	.rodata
	.align 8
.Lhrdbf_C411:
	.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,114,101,110,100,101,114,32,114,101,106,101,99,116,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_render
	.type	hrdbf_app_render, @function
hrdbf_app_render:
.Lhrdbf_entry_hrdbf_app_render:
	xchgq	%rdi, %rsi
	subq	$24, %rsp
	movl	$256, %ecx
	movq	%rsi, %rax
	leaq	8(%rsp), %r8
	movq	%rdi, %rsi
	movq	$0, 8(%rsp)
	movq	%rax, %rdi
	call .Lhrdbf_entry_hrv_render
	testl	%eax, %eax
	jne	.Lhrdbf_10607
	movq	8(%rsp), %rax
	addq	$24, %rsp
	ret
.Lhrdbf_10607:
	movl	$.Lhrdbf_C411, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_render, .-hrdbf_app_render
	.section	.rodata
	.align 8
.Lhrdbf_C412:
	.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,99,97,110,110,111,116,32,101,110,116,101,114,32,73,54,52,32,111,112,101,114,97,116,105,111,110,10,0
	.align 8
.Lhrdbf_C413:
	.byte 104,98,99,58,32,68,66,70,32,100,101,99,105,109,97,108,32,110,117,109,101,114,105,99,32,99,97,110,110,111,116,32,101,110,116,101,114,32,73,54,52,32,111,112,101,114,97,116,105,111,110,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_integer
	.type	hrdbf_app_integer, @function
hrdbf_app_integer:
.Lhrdbf_entry_hrdbf_app_integer:
	subq	$8, %rsp
	movq	%rdi, %r9
	movq	%rsi, %r10
	movzbl	%dil, %r11d
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_10613
	cmpl	$12, %r11d
	je	.Lhrdbf_10620
	testl	%r11d, %r11d
	je	.Lhrdbf_10616
	cmpl	$9, %r11d
	je	.Lhrdbf_10616
.Lhrdbf_10613:
	movl	$.Lhrdbf_C412, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10620:
	testl	$65280, %r9d
	jne	.Lhrdbf_10621
.Lhrdbf_10616:
	movq	%r10, %rax
	addq	$8, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10621:
	movl	$.Lhrdbf_C413, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_integer, .-hrdbf_app_integer
	.section	.rodata
	.align 8
.Lhrdbf_C414:
	.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,99,111,109,112,97,114,105,115,111,110,32,105,115,32,111,117,116,115,105,100,101,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_equal
	.type	hrdbf_app_equal, @function
hrdbf_app_equal:
.Lhrdbf_entry_hrdbf_app_equal:
	pushq	%rbx
	xchgq	%rdi, %rsi
	movq	%rsi, %rax
	movq	%rdi, %rsi
	movq	%rax, %rdi
	subq	$16, %rsp
	leaq	12(%rsp), %r8
	call .Lhrdbf_entry_hrv_equal
	testl	%eax, %eax
	jne	.Lhrdbf_10625
	movslq	12(%rsp), %rax
	addq	$16, %rsp
	popq	%rbx
	ret
.Lhrdbf_10625:
	movl	$.Lhrdbf_C414, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_equal, .-hrdbf_app_equal
	.section	.rodata
	.align 8
.Lhrdbf_C415:
	.byte 104,98,99,58,32,68,66,70,32,105,110,118,97,108,105,100,32,68,97,116,101,32,99,111,109,112,97,114,105,115,111,110,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_compare
	.type	hrdbf_app_compare, @function
hrdbf_app_compare:
.Lhrdbf_entry_hrdbf_app_compare:
	movq	%rdx, %r9
	subq	$24, %rsp
	movq	%rsi, %r11
	movq	%rcx, %r10
	movq	%rdi, %rax
	movq	%rsi, %rdx
	cmpb	$11, %dil
	jne	.Lhrdbf_10627
	cmpb	$11, %r9b
	je	.Lhrdbf_10634
.Lhrdbf_10627:
	movq	%r9, %rsi
	movq	%rax, %r9
	movq	%rdx, %rax
	movq	%r10, %rcx
	movq	%rsi, %rdx
	leaq	8(%rsp), %r8
	movq	%r9, %rdi
	movq	%rax, %rsi
	call .Lhrdbf_entry_hrv_compare
	testl	%eax, %eax
	jne	.Lhrdbf_10635
	movq	8(%rsp), %rax
.Lhrdbf_10626:
	addq	$24, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10634:
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_10629
	movq	%r10, %rsi
	movq	%r9, %rdi
	call .Lhrdbf_entry_hrv_validate
	testl	%eax, %eax
	jne	.Lhrdbf_10629
	movq	$-1, %rax
	cmpq	%r10, %r11
	jb	.Lhrdbf_10626
	xorl	%eax, %eax
	cmpq	%r11, %r10
	setb	%al
	jmp	.Lhrdbf_10626
.Lhrdbf_10635:
	movl	$.Lhrdbf_C414, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_10629:
	movl	$.Lhrdbf_C415, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_compare, .-hrdbf_app_compare
	.section	.rodata
	.align 8
.Lhrdbf_C416:
	.byte 104,98,99,58,32,68,66,70,32,115,99,97,108,97,114,32,69,109,112,116,121,32,114,101,106,101,99,116,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_empty
	.type	hrdbf_app_empty, @function
hrdbf_app_empty:
.Lhrdbf_entry_hrdbf_app_empty:
	movzbl	%dil, %eax
	leal	-2(%rax), %edx
	andl	$-3, %edx
	jne	.Lhrdbf_10637
	movq	-8(%rsi), %rdx
	testq	%rdx, %rdx
	je	.Lhrdbf_10645
	movabs	$-4294977025, %rcx
	addq	%rsi, %rdx
	jmp	.Lhrdbf_10639
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10656:
	btq	%rax, %rcx
	jc	.Lhrdbf_10649
	addq	$1, %rsi
	cmpq	%rsi, %rdx
	je	.Lhrdbf_10645
.Lhrdbf_10639:
	movzbl	(%rsi), %eax
	cmpb	$32, %al
	jbe	.Lhrdbf_10656
.Lhrdbf_10649:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10637:
	cmpl	$8, %eax
	je	.Lhrdbf_10657
	cmpl	$5, %eax
	je	.Lhrdbf_10658
	cmpl	$7, %eax
	je	.Lhrdbf_10649
	subq	$24, %rsp
	leaq	12(%rsp), %rcx
	movq	%rcx, %rdx
	call .Lhrdbf_entry_hrv_empty
	testl	%eax, %eax
	jne	.Lhrdbf_10659
	movslq	12(%rsp), %rax
	addq	$24, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10645:
	movl	$1, %eax
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10657:
	movl	$1, %eax
	testq	%rsi, %rsi
	je	.Lhrdbf_10653
	xorl	%eax, %eax
	cmpq	$0, -8(%rsi)
	sete	%al
	ret
.Lhrdbf_10653:
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10658:
	testq	%rdi, %rdi
	js	.Lhrdbf_10660
.Lhrdbf_10643:
	movq	%rsi, %xmm1
	pxor	%xmm0, %xmm0
	xorl	%eax, %eax
	movl	$0, %edx
	ucomisd	%xmm0, %xmm1
	setnp	%al
	cmovne	%rdx, %rax
	ret
.Lhrdbf_10660:
	movq	(%rsi), %rsi
	jmp	.Lhrdbf_10643
.Lhrdbf_10659:
	movl	$.Lhrdbf_C416, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_empty, .-hrdbf_app_empty
	.section	.rodata
	.align 8
.Lhrdbf_C417:
	.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,100,105,118,105,115,105,111,110,32,98,121,32,122,101,114,111,10,0
	.align 8
.Lhrdbf_C418:
	.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,111,110,32,97,32,78,73,76,32,111,114,32,110,111,110,45,110,117,109,101,114,105,99,32,111,112,101,114,97,110,100,10,0
	.section	.rodata
.Lhrdbf_C419:
	.byte 104,98,99,58,32,68,66,70,32,97,114,105,116,104,109,101,116,105,99,32,114,101,106,101,99,116,101,100,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_arith
	.type	hrdbf_app_arith, @function
hrdbf_app_arith:
.Lhrdbf_entry_hrdbf_app_arith:
	subq	$24, %rsp
	movq	%rsp, %r9
	call .Lhrdbf_entry_hrv_arith
	cmpl	$5, %eax
	je	.Lhrdbf_10666
	cmpl	$1, %eax
	je	.Lhrdbf_10667
	testl	%eax, %eax
	jne	.Lhrdbf_10668
	movq	(%rsp), %rax
	movq	8(%rsp), %rdx
	addq	$24, %rsp
	ret
.Lhrdbf_10666:
	movl	$.Lhrdbf_C417, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_10668:
	movl	$.Lhrdbf_C419, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
.Lhrdbf_10667:
	movl	$.Lhrdbf_C418, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_arith, .-hrdbf_app_arith
	.section	.rodata
	.align 8
.Lhrdbf_C420:
	.byte 104,98,99,58,32,68,66,70,45,97,99,116,105,118,101,32,100,121,110,97,109,105,99,32,115,99,97,108,97,114,32,99,111,110,115,117,109,101,114,32,105,115,32,111,117,116,115,105,100,101,32,116,104,101,32,97,100,109,105,116,116,101,100,32,115,117,98,115,101,116,10,0
	.text
	.p2align 4
	.globl	hrdbf_app_unsupported
	.type	hrdbf_app_unsupported, @function
hrdbf_app_unsupported:
.Lhrdbf_entry_hrdbf_app_unsupported:
	movl	$.Lhrdbf_C420, %edi
	call .Lhrdbf_entry_hrdbf_app_fail
	.size	hrdbf_app_unsupported, .-hrdbf_app_unsupported
	.p2align 4
	.globl	hrdbf_app_fieldpos
	.type	hrdbf_app_fieldpos, @function
hrdbf_app_fieldpos:
.Lhrdbf_entry_hrdbf_app_fieldpos:
	movq	%rdi, %r11
	movl	hrdbf_wa_cur(%rip), %edi
	imulq	$160912, %rdi, %rdi
	cmpb	$0, hrdbf_wa_tab+40(%rdi)
	je	.Lhrdbf_10683
	pushq	%rbp
	pushq	%rbx
	movzwl	hrdbf_wa_tab+36(%rdi), %ebp
	testw	%bp, %bp
	je	.Lhrdbf_10684
	movq	%rsi, %rbx
	addq	$hrdbf_wa_tab+64, %rdi
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.Lhrdbf_10682:
	xorl	%eax, %eax
	.p2align 4
	.p2align 4
	.p2align 3
.Lhrdbf_10672:
	cmpb	$0, (%rdi,%rax)
	je	.Lhrdbf_10691
	addq	$1, %rax
	cmpq	$11, %rax
	jne	.Lhrdbf_10672
	cmpq	$11, %rbx
	je	.Lhrdbf_10676
.Lhrdbf_10675:
	addl	$1, %r10d
	addq	$16, %rdi
	cmpl	%r10d, %ebp
	jne	.Lhrdbf_10682
.Lhrdbf_10684:
	xorl	%eax, %eax
	popq	%rbx
	popq	%rbp
	ret
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10691:
	cmpq	%rax, %rbx
	jne	.Lhrdbf_10675
	testq	%rbx, %rbx
	je	.Lhrdbf_10678
.Lhrdbf_10676:
	xorl	%esi, %esi
	jmp	.Lhrdbf_10677
	.p2align 6
	.p2align 4,,10
	.p2align 3
.Lhrdbf_10681:
	addq	$1, %rsi
	cmpq	%rax, %rsi
	je	.Lhrdbf_10678
.Lhrdbf_10677:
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
	je	.Lhrdbf_10681
	cmpq	%rax, %rsi
	jne	.Lhrdbf_10675
.Lhrdbf_10678:
	leal	1(%r10), %eax
	popq	%rbx
	popq	%rbp
	ret
.Lhrdbf_10683:
	movq	$-1, %rax
	ret
	.size	hrdbf_app_fieldpos, .-hrdbf_app_fieldpos
	.p2align 4
	.globl	hrdbf_app_metadata
	.type	hrdbf_app_metadata, @function
hrdbf_app_metadata:
.Lhrdbf_entry_hrdbf_app_metadata:
	jmp .Lhrdbf_entry_hrdbf_app_fieldmeta
	.size	hrdbf_app_metadata, .-hrdbf_app_metadata
	.section	.rodata
	.align 8
.Lhrdbf_C421:
	.string	"unsupported table version or header flags"
	.section	.rodata
.Lhrdbf_C422:
	.string	"unsupported field type"
	.section	.rodata
	.align 8
.Lhrdbf_C423:
	.string	"size or field-count limit exceeded"
	.section	.rodata
.Lhrdbf_C424:
	.string	"record content invalid"
.Lhrdbf_C425:
	.string	"I/O error"
.Lhrdbf_C426:
	.string	"out of memory"
	.section	.rodata
	.align 32
	.type	hrdbf_local_CSWTCH.2194, @object
	.size	hrdbf_local_CSWTCH.2194, 56
hrdbf_local_CSWTCH.2194:
.Lhrdbf_entry_hrdbf_local_CSWTCH.2194:
	.quad	.Lhrdbf_C421
	.quad	.Lhrdbf_C422
	.quad	.Lhrdbf_C423
	.quad	.Lhrdbf_C424
	.quad	.Lhrdbf_C212
	.quad	.Lhrdbf_C425
	.quad	.Lhrdbf_C426
	.section	.rodata
.Lhrdbf_C427:
	.string	"ok"
	.section	.rodata
	.align 8
.Lhrdbf_C428:
	.string	"DBF value type outside admitted operation"
	.align 8
.Lhrdbf_C429:
	.string	"DBF decimal numeric cannot enter I64 operation"
	.align 8
.Lhrdbf_C430:
	.string	"DBF value output buffer too short"
	.align 8
.Lhrdbf_C431:
	.string	"DBF value tag or metadata invalid"
	.align 8
.Lhrdbf_C432:
	.string	"DBF arithmetic division by zero"
	.section	.rodata
	.align 32
	.type	hrdbf_local_CSWTCH.2048, @object
	.size	hrdbf_local_CSWTCH.2048, 48
hrdbf_local_CSWTCH.2048:
.Lhrdbf_entry_hrdbf_local_CSWTCH.2048:
	.quad	.Lhrdbf_C427
	.quad	.Lhrdbf_C428
	.quad	.Lhrdbf_C429
	.quad	.Lhrdbf_C430
	.quad	.Lhrdbf_C431
	.quad	.Lhrdbf_C432
	.align 16
	.type	hrdbf_local_CSWTCH.2021, @object
	.size	hrdbf_local_CSWTCH.2021, 18
hrdbf_local_CSWTCH.2021:
.Lhrdbf_entry_hrdbf_local_CSWTCH.2021:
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
	.align 8
	.type	hrdbf_local_CSWTCH.1849, @object
	.size	hrdbf_local_CSWTCH.1849, 12
hrdbf_local_CSWTCH.1849:
.Lhrdbf_entry_hrdbf_local_CSWTCH.1849:
	.long	437
	.long	850
	.long	1252
	.type	hrdbf_metadata_empty.0, @object
	.size	hrdbf_metadata_empty.0, 1
hrdbf_metadata_empty.0:
.Lhrdbf_entry_hrdbf_metadata_empty.0:
	.zero	1
	.align 32
	.type	hrdbf_local_days.1, @object
	.size	hrdbf_local_days.1, 48
hrdbf_local_days.1:
.Lhrdbf_entry_hrdbf_local_days.1:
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
	.type	hrdbf_local_days.2, @object
	.size	hrdbf_local_days.2, 12
hrdbf_local_days.2:
.Lhrdbf_entry_hrdbf_local_days.2:
	.byte 31,28,31,30,31,30,31,31,30,31,30,31
.bss
.balign 32
hrdbf_import_source:
.Lhrdbf_entry_hrdbf_import_source:
.zero 34224
.text

.bss
.balign 32
hrdbf_maintenance_view:
.Lhrdbf_entry_hrdbf_maintenance_view:
.zero 32960
.text
	.align 32
	.type	hrdbf_app_pre_field, @object
	.size	hrdbf_app_pre_field, 44
hrdbf_app_pre_field:
.Lhrdbf_entry_hrdbf_app_pre_field:
	.string	"hbc: DBF field not found in the open area: "
	.type	hrdbf_app_vt_t, @object
	.size	hrdbf_app_vt_t, 1
hrdbf_app_vt_t:
.Lhrdbf_entry_hrdbf_app_vt_t:
	.byte	84
	.type	hrdbf_app_vt_n, @object
	.size	hrdbf_app_vt_n, 1
hrdbf_app_vt_n:
.Lhrdbf_entry_hrdbf_app_vt_n:
	.byte	78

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
hrdbf_neterr:
.Lhrdbf_entry_hrdbf_neterr:
.zero 4
.text
	.align 32
	.type	hrdbf_app_empty_fpt, @object
	.size	hrdbf_app_empty_fpt, 512
hrdbf_app_empty_fpt:
.Lhrdbf_entry_hrdbf_app_empty_fpt:
	.string	""
	.string	""
	.string	""
	.byte 8,0
	.string	""
	.string	""
	.string	"@"
	.zero	503
	.align 32
	.type	hrdbf_app_empty_memo, @object
	.size	hrdbf_app_empty_memo, 512
hrdbf_app_empty_memo:
.Lhrdbf_entry_hrdbf_app_empty_memo:
	.byte 1,0
	.string	""
	.string	""
	.string	""
	.byte 2,0
	.string	""
	.string	"Harbour"
	.zero	496

.bss
.balign 32
hrdbf_app_data_stem:
.Lhrdbf_entry_hrdbf_app_data_stem:
.zero 32768
.text

.bss
.balign 32
hrdbf_app_struct_path:
.Lhrdbf_entry_hrdbf_app_struct_path:
.zero 32768
.text

.bss
.balign 4
hrdbf_callback_mode:
.Lhrdbf_entry_hrdbf_callback_mode:
.zero 4
.text

.bss
.balign 4
hrdbf_default_cdx:
.Lhrdbf_entry_hrdbf_default_cdx:
.zero 4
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
.zero 1287296
.text
	.align 32
	.type	hrdbf_es1_ranks, @object
	.size	hrdbf_es1_ranks, 768
hrdbf_es1_ranks:
.Lhrdbf_entry_hrdbf_es1_ranks:
	.string	""
	.byte 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18
	.byte 19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38
	.byte 39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,71,72,73,74,75,76,77,78,79,80,81,82,83,84,86,87,88,89,90,91,92,93,94,95,96,97,65,66,67,68,69,70,71
	.byte 72,73,74,75,76,77,78,79,80,81,82,83,84,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,124,92,75,128,129,127,130,132,134,135
	.byte 133,138,137,136,121,122,75,131,123,140,141,139,144,143,145,125,92,105,106,107,160,146
	.byte 71,79,86,92,85,85,108,116,120,169,110,119,118,104,109,117,217,218,219,173,179,200,201,189,188,202
	.byte 184,190,196,195,194,175,176,181,180,178,172,182,197,198,193
	.byte 187,208,205,199,183,211,206,207,203,204,192,191,185,186,210
	.byte 209,177,174,214,213,215,216,212,152,126,147,155,149,156,114,157,150
	.byte 148,151,153,163,158,154,164,166,112,168,167,170,171,142,165,111,161
	.byte 115,162,159,113,220,103
	.string	""
	.byte 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18
	.byte 19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38
	.byte 39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,71,72,73,74,75,76,77,78,79,80,81,82,83,84,86,87,88,89,90,91,92,93,94,95,96,97,65,66,67,68,69,70,71
	.byte 72,73,74,75,76,77,78,79,80,81,82,83,84,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,141,92,75,161,163,160,164,166,168
	.byte 169,167,172,171,170,138,139,75,165,140,175,177,174,181,180,184
	.byte 152,92,179,106,154,153,186,71,79,86,92,85,85,113,129,134,117,115,132,131,104,114,130,213,214
	.byte 215,189,195,71,136,135,112,206,200,202,204,105,108,191,192,197,196,194
	.byte 188,198,162,137,203,201,208,207,205,199,209,107,173,148,143,144
	.byte 142,185,79,146,147,193,190,212,211,109,145,210,86,159,150,149,176,151
	.byte 124,183,158,92,156,155,182,157,118,123,116,120,187,133,125,110,178,127,119,111,126,128,122,121,216
	.ascii	"g"
	.string	""
	.byte 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18
	.byte 19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38
	.byte 39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,71,72,73,74,75,76,77,78,79,80,81,82,83,84,86,87,88,89,90,91,92,93,94,95,96,97,65,66,67,68,69,70,71
	.byte 72,73,74,75,76,77,78,79,80,81,82,83,84,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,210,255,199,192,202,206,203,204
	.byte 193,207,187,208,185,255,190,255,255,197,198,200,201,205,195
	.byte 196,194,211,188,209,186,255,191,189,103,104,105,106,107,108,109,110,111,112,113,114,115,116,117,118,119,120,121,122,123,124,125,126
	.byte 127,128,129,130,131,132,133,134,135,71,136,137,138,139,140,141
	.byte 142,75,143,144,145,79,146,147,148,85,149,86,150,151,152,153,154,155
	.byte 92,156,92,157,158,159,160,71,161,162,163,164,165,166,167,75,168,169
	.byte 170,79,171,172,173,85,174,86,175,176,177,178,179,180,92,181,92,182,183
	.byte 184
	.align 32
	.type	hrdbf_cp1252, @object
	.size	hrdbf_cp1252, 256
hrdbf_cp1252:
.Lhrdbf_entry_hrdbf_cp1252:
	.value	8364
	.value	-1
	.value	8218
	.value	402
	.value	8222
	.value	8230
	.value	8224
	.value	8225
	.value	710
	.value	8240
	.value	352
	.value	8249
	.value	338
	.value	-1
	.value	381
	.value	-1
	.value	-1
	.value	8216
	.value	8217
	.value	8220
	.value	8221
	.value	8226
	.value	8211
	.value	8212
	.value	732
	.value	8482
	.value	353
	.value	8250
	.value	339
	.value	-1
	.value	382
	.value	376
	.value	160
	.value	161
	.value	162
	.value	163
	.value	164
	.value	165
	.value	166
	.value	167
	.value	168
	.value	169
	.value	170
	.value	171
	.value	172
	.value	173
	.value	174
	.value	175
	.value	176
	.value	177
	.value	178
	.value	179
	.value	180
	.value	181
	.value	182
	.value	183
	.value	184
	.value	185
	.value	186
	.value	187
	.value	188
	.value	189
	.value	190
	.value	191
	.value	192
	.value	193
	.value	194
	.value	195
	.value	196
	.value	197
	.value	198
	.value	199
	.value	200
	.value	201
	.value	202
	.value	203
	.value	204
	.value	205
	.value	206
	.value	207
	.value	208
	.value	209
	.value	210
	.value	211
	.value	212
	.value	213
	.value	214
	.value	215
	.value	216
	.value	217
	.value	218
	.value	219
	.value	220
	.value	221
	.value	222
	.value	223
	.value	224
	.value	225
	.value	226
	.value	227
	.value	228
	.value	229
	.value	230
	.value	231
	.value	232
	.value	233
	.value	234
	.value	235
	.value	236
	.value	237
	.value	238
	.value	239
	.value	240
	.value	241
	.value	242
	.value	243
	.value	244
	.value	245
	.value	246
	.value	247
	.value	248
	.value	249
	.value	250
	.value	251
	.value	252
	.value	253
	.value	254
	.value	255
	.align 32
	.type	hrdbf_cp850, @object
	.size	hrdbf_cp850, 256
hrdbf_cp850:
.Lhrdbf_entry_hrdbf_cp850:
	.value	199
	.value	252
	.value	233
	.value	226
	.value	228
	.value	224
	.value	229
	.value	231
	.value	234
	.value	235
	.value	232
	.value	239
	.value	238
	.value	236
	.value	196
	.value	197
	.value	201
	.value	230
	.value	198
	.value	244
	.value	246
	.value	242
	.value	251
	.value	249
	.value	255
	.value	214
	.value	220
	.value	248
	.value	163
	.value	216
	.value	215
	.value	402
	.value	225
	.value	237
	.value	243
	.value	250
	.value	241
	.value	209
	.value	170
	.value	186
	.value	191
	.value	174
	.value	172
	.value	189
	.value	188
	.value	161
	.value	171
	.value	187
	.value	9617
	.value	9618
	.value	9619
	.value	9474
	.value	9508
	.value	193
	.value	194
	.value	192
	.value	169
	.value	9571
	.value	9553
	.value	9559
	.value	9565
	.value	162
	.value	165
	.value	9488
	.value	9492
	.value	9524
	.value	9516
	.value	9500
	.value	9472
	.value	9532
	.value	227
	.value	195
	.value	9562
	.value	9556
	.value	9577
	.value	9574
	.value	9568
	.value	9552
	.value	9580
	.value	164
	.value	240
	.value	208
	.value	202
	.value	203
	.value	200
	.value	305
	.value	205
	.value	206
	.value	207
	.value	9496
	.value	9484
	.value	9608
	.value	9604
	.value	166
	.value	204
	.value	9600
	.value	211
	.value	223
	.value	212
	.value	210
	.value	245
	.value	213
	.value	181
	.value	254
	.value	222
	.value	218
	.value	219
	.value	217
	.value	253
	.value	221
	.value	175
	.value	180
	.value	173
	.value	177
	.value	8215
	.value	190
	.value	182
	.value	167
	.value	247
	.value	184
	.value	176
	.value	168
	.value	183
	.value	185
	.value	179
	.value	178
	.value	9632
	.value	160
	.align 32
	.type	hrdbf_cp437, @object
	.size	hrdbf_cp437, 256
hrdbf_cp437:
.Lhrdbf_entry_hrdbf_cp437:
	.value	199
	.value	252
	.value	233
	.value	226
	.value	228
	.value	224
	.value	229
	.value	231
	.value	234
	.value	235
	.value	232
	.value	239
	.value	238
	.value	236
	.value	196
	.value	197
	.value	201
	.value	230
	.value	198
	.value	244
	.value	246
	.value	242
	.value	251
	.value	249
	.value	255
	.value	214
	.value	220
	.value	162
	.value	163
	.value	165
	.value	8359
	.value	402
	.value	225
	.value	237
	.value	243
	.value	250
	.value	241
	.value	209
	.value	170
	.value	186
	.value	191
	.value	8976
	.value	172
	.value	189
	.value	188
	.value	161
	.value	171
	.value	187
	.value	9617
	.value	9618
	.value	9619
	.value	9474
	.value	9508
	.value	9569
	.value	9570
	.value	9558
	.value	9557
	.value	9571
	.value	9553
	.value	9559
	.value	9565
	.value	9564
	.value	9563
	.value	9488
	.value	9492
	.value	9524
	.value	9516
	.value	9500
	.value	9472
	.value	9532
	.value	9566
	.value	9567
	.value	9562
	.value	9556
	.value	9577
	.value	9574
	.value	9568
	.value	9552
	.value	9580
	.value	9575
	.value	9576
	.value	9572
	.value	9573
	.value	9561
	.value	9560
	.value	9554
	.value	9555
	.value	9579
	.value	9578
	.value	9496
	.value	9484
	.value	9608
	.value	9604
	.value	9612
	.value	9616
	.value	9600
	.value	945
	.value	223
	.value	915
	.value	960
	.value	931
	.value	963
	.value	181
	.value	964
	.value	934
	.value	920
	.value	937
	.value	948
	.value	8734
	.value	966
	.value	949
	.value	8745
	.value	8801
	.value	177
	.value	8805
	.value	8804
	.value	8992
	.value	8993
	.value	247
	.value	8776
	.value	176
	.value	8729
	.value	183
	.value	8730
	.value	8319
	.value	178
	.value	9632
	.value	160

.bss
.balign 4
hrdbf_open_conflict:
.Lhrdbf_entry_hrdbf_open_conflict:
.zero 4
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
.Lhrdbf_C4:
	.byte	0
	.byte	4
	.byte	0
	.byte	2
	.byte	82
	.byte	67
	.byte	72
	.byte	66

	.align 8
.Lhrdbf_C7:
	.byte	3
	.byte	0
	.byte	1
	.byte	0
.Lhrdbf_C8:
	.byte	-1
	.byte	-1
	.byte	-1
	.byte	-1

	.section	.rodata
	.align 2
.Lhrdbf_C10:
	.byte	96
	.byte	1

	.section	.rodata
	.align 8
.Lhrdbf_C33:
	.long	-798530048
	.long	1138748221
	.align 8
.Lhrdbf_C34:
	.long	-798530048
	.long	-1008735427
	.align 8
.Lhrdbf_C35:
	.long	0
	.long	1071644672
	.align 8
.Lhrdbf_C102:
	.long	-1
	.long	4194303
	.align 8
.Lhrdbf_C103:
	.byte	32
	.byte	32
	.byte	32
	.byte	32
	.byte	32
	.byte	32
	.byte	32
	.byte	32
	.align 8
.Lhrdbf_C104:
	.byte	48
	.byte	48
	.byte	48
	.byte	48
	.byte	48
	.byte	48
	.byte	48
	.byte	48
	.align 8
.Lhrdbf_C105:
	.long	0
	.long	1138753536
	.align 8
.Lhrdbf_C106:
	.long	0
	.long	-1008730112
	.align 8
.Lhrdbf_C107:
	.long	0
	.long	-1075838976
	.align 8
.Lhrdbf_C108:
	.long	-4194304
	.long	1105199103
	.align 8
.Lhrdbf_C109:
	.long	0
	.long	-1042284544
	.section	.rodata
	.align 16
.Lhrdbf_C117:
	.quad	4
	.quad	0
	.section	.rodata
	.align 8
.Lhrdbf_C119:
	.long	-1
	.long	2146435071
	.align 8
.Lhrdbf_C120:
	.long	-1
	.long	-1048577
	.section	.rodata
	.align 16
.Lhrdbf_C128:
	.quad	9223372036854775792
.Lhrdbf_C6:
	.quad	1
	.align 16
.Lhrdbf_C167:
	.quad	9223372028264841216
	.quad	4294967296
	.section	.rodata
	.align 8
.Lhrdbf_C198:
	.long	0
	.long	1072693248
	.section	.rodata
	.align 16
.Lhrdbf_C199:
	.long	0
	.long	-2147483648
	.long	0
	.long	0
	.section	.rodata
	.align 8
.Lhrdbf_C202:
	.byte	-1
	.byte	-1
	.byte	-1
	.byte	-1
	.byte	15
	.byte	15
	.byte	32
	.byte	4
	.section	.note.GNU-stack,"",@progbits
